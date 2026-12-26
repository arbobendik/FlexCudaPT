// The world's luminance distribution over an equirectangular map of halves, in cells of scale x scale texels, at
// most 1024 a row
// cells[y / scale][x / scale] = sum over its texels (x, y) of MEAN * sine
// MEAN = LUMINANCE's over the texel, linear between the texels' centers as the world's images are read: 3 / 4 of its
// own and 1 / 8 of each neighbour's, along x and along y; by the center alone, rays met a sun's light past its texel
// by chance only
// LUMINANCE = 0.299 * r + 0.587 * g + 0.114 * b, sine = sin(PI * (y + 0.5) / height)
// Per cell (x, y): rows[y] = sum over x of cells[y][x], total = sum over y of rows[y]
// => data[y][x] = (sum over x' <= x of cells[y][x'] / rows[y], cells[y][x] / rows[y])
// => data[y][w] = (sum over y' <= y of rows[y'] / total, rows[y] / total)
// Sums in double in texel order, each value then a float; a sum of 0 taken as 1, so an empty row reads 0
#pragma once
#include <algorithm>
#include <cmath>
#include <vector>

struct LuminanceCDF {
    unsigned width, height, scale = (width + 1023) / 1024, w = width ? (width + scale - 1) / scale : 0,
        h = width ? (height + scale - 1) / scale : 0;
    std::vector<double> cells = std::vector<double>(size_t(w) * h);
    void add(const float4* rows, unsigned first, unsigned count) { // The map's rows from first on
        std::vector<double> line(w); // A row's light by cell, linear along it
        for (unsigned y = first; y < first + count; ++y) {
            const float4* const row = rows + size_t(y - first) * width;
            const auto at = [row](unsigned x) {
                return 0.299 * double(row[x].x) + 0.587 * double(row[x].y) + 0.114 * double(row[x].z); };
            std::ranges::fill(line, 0);
            double before = at(width - 1), here = at(0);
            for (unsigned x = 0; x < width; ++x) {
                const double after = at(x + 1 < width ? x + 1 : 0);
                line[x / scale] += 0.75 * here + 0.125 * (before + after), before = here, here = after;
            }
            for (int near = -1; near < 2; ++near) { // The rows it reaches, past a pole its own
                const unsigned v = std::clamp(int(y) + near, 0, int(height) - 1);
                const double share = (near ? 0.125 : 0.75) * std::sin(M_PI * (v + 0.5) / height);
                for (unsigned x = 0; x < w; ++x) cells[size_t(v / scale) * w + x] += share * line[x];
            }
        }
    }
    double total() const { // Of every cell, of which the luminance's mean over the sphere follows
        double sum = 0;
        for (const double cell : cells) sum = sum + cell;
        return sum;
    }
    // The brightest cell's surroundings within a degree: their light's mean direction, the map's y up, its mean squared
    // distance from it, doubled (a disc's radius squared), and its share of all light; a cell's own size told as light's
    struct Sun { double x = 0, y = 0, z = 0, width = 0, share = 0; };
    Sun sun() const {
        const auto toward = [&](unsigned x, unsigned y) {
            const double a = (x + 0.5) / w * 2 * M_PI, b = (y + 0.5) / h * M_PI;
            return Sun{std::sin(b) * std::cos(a), std::cos(b), std::sin(b) * std::sin(a)}; };
        const auto apart = [](const Sun& a, const Sun& b) {
            return (a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y) + (a.z - b.z) * (a.z - b.z); };
        const double all = total();
        size_t brightest = 0;
        double most = 0;
        for (size_t k = 0; k < cells.size(); ++k)
            if (const double light = cells[k] / std::sin((k / w + 0.5) / h * M_PI); light > most) most = light, brightest = k;
        if (!(most > 0)) return {};
        const Sun peak = toward(brightest % w, brightest / w);
        constexpr double DEGREE = M_PI / 180;
        const double reach = std::max(DEGREE * DEGREE, 2 * (M_PI / h) * (M_PI / h)); // Or the cells beside it, of a coarse map
        Sun mean;
        const auto near = [&](const auto& take) {
            for (unsigned y = 0; y < h; ++y) {
                if (std::abs((y + 0.5) / h * M_PI - std::acos(peak.y)) > 2 * std::sqrt(reach)) continue;
                for (unsigned x = 0; x < w; ++x)
                    if (const Sun at = toward(x, y); apart(at, peak) <= reach) take(at, cells[size_t(y) * w + x]);
            }
        };
        near([&](const Sun& at, double light) {
            mean.x += light * at.x, mean.y += light * at.y, mean.z += light * at.z, mean.share += light; });
        const double length = std::sqrt(mean.x * mean.x + mean.y * mean.y + mean.z * mean.z);
        mean.x /= length, mean.y /= length, mean.z /= length;
        near([&](const Sun& at, double light) { mean.width += 2 * light / mean.share * apart(at, mean); });
        mean.width += (M_PI / h) * (M_PI / h) / 3, mean.share /= all;
        return mean;
    }
    std::vector<float2> finish() const { // (w + 1) x h, its last column the marginal
        const auto or1 = [](double value) { return value != 0 ? value : 1; };
        std::vector<double> rows(h);
        double total = 0;
        for (unsigned y = 0; y < h; ++y) {
            for (unsigned x = 0; x < w; ++x) rows[y] = rows[y] + cells[size_t(y) * w + x];
            total = total + rows[y];
        }
        total = or1(total);
        std::vector<float2> data(size_t(w + 1) * h);
        double row = 0;
        for (unsigned y = 0; y < h; ++y) {
            const double mass = or1(rows[y]);
            double cell = 0;
            for (unsigned x = 0; x < w; ++x)
                cell += cells[size_t(y) * w + x], data[size_t(y) * (w + 1) + x] = {float(cell / mass),
                    float(cells[size_t(y) * w + x] / mass)};
            row += rows[y], data[size_t(y) * (w + 1) + w] = {float(row / total), float(rows[y] / total)};
        }
        return data;
    }
};
