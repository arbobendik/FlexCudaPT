// The scene's readers: what CUDA's renderer.cu and Vulkan's renderer.slang both read of it, in the words shared.h uses
// v from object to world or back, or from world to camera or back, by mode: point, direction or normal
__device__ __forceinline__ float3 transform(SCENE scene, float3 v, int mode, IN(Info) info) {
    const float3 x = make_float3(info.axes[0], info.axes[1], info.axes[2]);
    const float3 y = make_float3(info.axes[3], info.axes[4], info.axes[5]);
    const float3 z = make_float3(info.axes[6], info.axes[7], info.axes[8]);
    const float3 t = make_float3(info.location[0], info.location[1], info.location[2]);
    IN(Camera) c = scene.camera;
    const float3 r = normalize(c.x), u = normalize(c.y), f = normalize(cross(c.y, c.x));
    const float3 i = cross(y, z) / dot(x, cross(y, z)), j = cross(z, x) / dot(x, cross(y, z));
    const float3 k = cross(x, y) / dot(x, cross(y, z)); // The rows of the axes' inverse
    if (mode == 3) v = v - t;
    if (mode == 6) v = v - c.origin;
    switch (mode) {
        case 0: return x * v.x + y * v.y + z * v.z + t;
        case 1: return x * v.x + y * v.y + z * v.z;
        case 2: return normalize(i * v.x + j * v.y + k * v.z);
        case 3: case 4: return make_float3(dot(i, v), dot(j, v), dot(k, v));
        case 5: return normalize(make_float3(dot(x, v), dot(y, v), dot(z, v)));
        case 6: case 7: return make_float3(dot(r, v), dot(u, v), dot(f, v));
        case 8: return c.origin + r * v.x + u * v.y + f * v.z;
        default: return r * v.x + u * v.y + f * v.z;
    }
}
// Point shaded: UV, generated and object points, color, position, barycentrics, triangle and instance
struct Point {
    float u, v; float3 generated, object; float4 color; float3 position; float s, t; unsigned triangle, instance;
};
#ifdef EXTENDED
// A fisheye's frame, in its circle's radii (equidistant) or millimetres, and the angle off forward at a radius on it:
// equidistant in proportion, equisolid 2 asin(radius / 2f), lens polynomial -(k0 + k1 r + ... + k4 r^4) (its field of
// view last)
__device__ float2 fisheyeFrame(IN(Projection) p) {
    return p.type == 6 ? make_float2(p.range[5], p.range[6]) : make_float2(p.range[2], p.range[3]);
}
__device__ float fisheyeAngle(IN(Projection) p, float radius) {
    const float ROW(r, 8) = p.range;
    if (p.type == 6) return -(r[0] + radius * (r[1] + radius * (r[2] + radius * (r[3] + radius * r[4]))));
    return p.type == 4 ? radius * r[0] / 2 : 2 * asinf(fminf(radius / (2 * r[1]), 1.0f));
}
// A panorama's direction at u, v of its window and back: x forward, y left, z up
__device__ float3 panorama(IN(Projection) p, float u, float v) {
    const float ROW(r, 8) = p.range;
    if (p.type == 7) { // Central cylindrical: its angle about z over u, its height over v
        const float theta = r[0] + (r[1] - r[0]) * u;
        return make_float3(cosf(theta), sinf(theta), r[2] + (r[3] - r[2]) * v);
    }
    if (p.type == 2) { // Equiangular cubemap face: the forward face, a right angle over u and over v, evenly in angle
        return make_float3(1, -tanf((u - 0.5f) * PI / 2), tanf((v - 0.5f) * PI / 2));
    }
    if (p.type == 3) { // Mirror ball: backward reflected off the ball whose normal at x, y of its disc is (c, -x, y),
        // the centre seeing forward and the rim straight back
        const float x = (u - 0.5f) * r[2], y = (v - 0.5f) * r[3], c = sqrtf(fmaxf(1 - x * x - y * y, 0.0f));
        return make_float3(2 * c * c - 1, -2 * c * x, 2 * c * y);
    }
    if (p.type >= 4 && p.type <= 6) { // Fisheye: off forward by the angle its radius on the frame maps to, toward it
        const float2 f = fisheyeFrame(p);
        const float x = (u - 0.5f) * f.x, y = (v - 0.5f) * f.y, radius = sqrtf(x * x + y * y);
        const float theta = fisheyeAngle(p, radius), s = radius > 0 ? sinf(theta) / radius : 0;
        return make_float3(cosf(theta), -x * s, y * s);
    }
    const float phi = r[0] * u + r[1], theta = r[2] * v + r[3]; // Equirectangular: longitude and polar angle
    return make_float3(sinf(theta) * cosf(phi), sinf(theta) * sinf(phi), cosf(theta));
}
// Whether a panorama sees anything at u, v: a fisheye only inside its circle and its field of view, a mirror ball
// inside its disc
__device__ bool panoramaSees(IN(Projection) p, float u, float v) {
    const float ROW(r, 8) = p.range;
    if (p.type == 3) return (u - 0.5f) * (u - 0.5f) * r[2] * r[2] + (v - 0.5f) * (v - 0.5f) * r[3] * r[3] <= 1;
    if (p.type < 4 || p.type > 6) return true;
    const float2 f = fisheyeFrame(p);
    const float x = (u - 0.5f) * f.x, y = (v - 0.5f) * f.y, radius = sqrtf(x * x + y * y);
    if (p.type == 6) return fisheyeAngle(p, radius) <= r[7] / 2;
    return p.type == 4 ? radius <= 1 : radius <= 2 * r[1] && 2 * asinf(radius / (2 * r[1])) <= r[0] / 2;
}
__device__ float2 unpanorama(IN(Projection) p, float3 d) {
    const float ROW(r, 8) = p.range;
    if (p.type == 2) { // Equiangular cubemap face: behind it none
        if (d.x <= 0) return make_float2(-1, -1);
        return make_float2(0.5f - atanf(d.y / d.x) * 2 / PI, 0.5f + atanf(d.z / d.x) * 2 / PI);
    }
    if (p.type == 3) { // Mirror ball: the disc's point whose normal halves backward and the direction; none straight
        // back
        const float3 n = normalize(d) + make_float3(1, 0, 0);
        const float l = length(n);
        if (l == 0) return make_float2(-1, -1);
        return make_float2(0.5f - n.y / l / r[2], 0.5f + n.z / l / r[3]);
    }
    if (p.type >= 4 && p.type <= 6) { // Fisheye: off the image past its field of view
        const float theta = acosf(fminf(fmaxf(d.x / length(d), -1.0f), 1.0f)), side = sqrtf(d.y * d.y + d.z * d.z);
        if (theta > (p.type == 6 ? r[7] : r[0]) / 2) return make_float2(-1, -1);
        float radius = p.type == 4 ? 2 * theta / r[0] : p.type == 5 ? 2 * r[1] * sinf(theta / 2)
            : r[1] != 0 ? -theta / r[1] : 0;
        if (p.type == 6) { // The polynomial's radius at the angle: Newton's from its slope at the centre
            for (int i = 0; i < 8; ++i) {
                const float slope = -(r[1] + radius * (2 * r[2] + radius * (3 * r[3] + radius * 4 * r[4])));
                if (slope == 0) break;
                radius -= (fisheyeAngle(p, radius) - theta) / slope;
            }
        }
        const float2 f = fisheyeFrame(p);
        const float s = side > 0 ? radius / side : 0;
        return make_float2(0.5f - d.y * s / f.x, 0.5f + d.z * s / f.y);
    }
    const float phi = atan2f(d.y, d.x);
    if (p.type == 7) return make_float2((phi - r[0]) / (r[1] - r[0]),
        (d.z / sqrtf(d.x * d.x + d.y * d.y) - r[2]) / (r[3] - r[2]));
    return make_float2((phi - r[1]) / r[0], (acosf(d.z / length(d)) - r[3]) / r[2]);
}
// From the camera's panorama frame to the world and back
__device__ float3 world(IN(Camera) c, float3 d) {
    return normalize(cross(c.y, c.x)) * d.x - normalize(c.x) * d.y + normalize(c.y) * d.z;
}
__device__ float3 local(IN(Camera) c, float3 d) {
    return make_float3(dot(d, normalize(cross(c.y, c.x))), -dot(d, normalize(c.x)), dot(d, normalize(c.y)));
}
// The angle a pixel at u, v spans: the chord to the farther of its next pixels' directions, du and dv on
__device__ float spread(IN(Projection) p, float u, float v, float du, float dv) {
    const float3 d = normalize(panorama(p, u, v));
    return fmaxf(length(normalize(panorama(p, u + du, v)) - d), length(normalize(panorama(p, u, v + dv)) - d));
}
#endif
__device__ float3 place(IN(Instance) instance, float3 p) { // Through the instance's transform
    return make_float3(
        instance.matrix[0] * p.x + instance.matrix[1] * p.y + instance.matrix[2] * p.z + instance.matrix[3],
        instance.matrix[4] * p.x + instance.matrix[5] * p.y + instance.matrix[6] * p.z + instance.matrix[7],
        instance.matrix[8] * p.x + instance.matrix[9] * p.y + instance.matrix[10] * p.z + instance.matrix[11]);
}
__device__ float3 turn(IN(Instance) instance, float3 n) { // Through the instance's adjugate, normalized
    return normalize(make_float3(
        n.x * instance.adjugate[0] + n.y * instance.adjugate[3] + n.z * instance.adjugate[6],
        n.x * instance.adjugate[1] + n.y * instance.adjugate[4] + n.z * instance.adjugate[7],
        n.x * instance.adjugate[2] + n.y * instance.adjugate[5] + n.z * instance.adjugate[8]));
}
// Corner normal in its object's space, mirrored where the transform mirrors faces
__device__ float3 objectNormal(SCENE scene, IN(Instance) instance, float3 n) {
    return instance.world ? transform(scene, n, 5, instance.info) : n * sign(instance.matrix[0]
        * instance.adjugate[0] + instance.matrix[1] * instance.adjugate[3] + instance.matrix[2] * instance.adjugate[6]);
}
// A triangle's corners and normals in the world, placed and turned by the instance
struct Corners {
    float3_p p; IN(Instance) instance; bool normal;
    SUBSCRIPT { return normal ? turn(instance, p[k]) : place(instance, p[k]); } END_SUBSCRIPT
    __device__ float3 at(float s, float t) READS {
        return place(instance, p[0] + (p[1] - p[0]) * s + (p[2] - p[0]) * t);
    }
    __device__ float3 face() READS { return turn(instance, cross(p[1] - p[0], p[2] - p[0])); }
};
__device__ Corners corners(float3_p vertices, IN(Instance) instance, unsigned triangle) {
    return MAKE(Corners, vertices + 3 * triangle, instance, false);
}
__device__ Corners cornerNormals(float3_p normals, IN(Instance) instance, unsigned triangle) {
    return MAKE(Corners, normals + 3 * triangle, instance, true);
}
// Instance of a triangle by its number in the scene's order
__device__ unsigned owner(SCENE scene, unsigned number) { return scene.materials[number].hidden >> 1; }
// Number of an instance's triangle in the scene's order, and the triangle a number names
__device__ unsigned key(SCENE scene, unsigned instance, unsigned triangle) {
    return scene.instances[instance].key + triangle - scene.instances[instance].first;
}
__device__ unsigned key(SCENE scene, Hit hit) { return key(scene, hit.instance, hit.triangle); }
__device__ Hit owned(SCENE scene, unsigned key) {
    const unsigned instance = owner(scene, key);
    return MAKE(Hit, scene.instances[instance].first + key - scene.instances[instance].key, instance, make_float2(0, 0));
}
// Of a triangle of an instance at its barycentrics
__device__ Point at(SCENE scene, unsigned instance, unsigned triangle, float s, float t) {
    float2_p uv = scene.uvs + 3 * triangle;
    const Corners vertex = corners(scene.vertices, scene.instances[instance], triangle);
    float3_p generated = scene.generated + 3 * triangle;
    float3_p object = scene.objects + 3 * triangle;
    float4_p color = scene.colors + 3 * triangle;
    return MAKE(Point, uv[0].x + (uv[1].x - uv[0].x) * s + (uv[2].x - uv[0].x) * t,
        uv[0].y + (uv[1].y - uv[0].y) * s + (uv[2].y - uv[0].y) * t,
        generated[0] + (generated[1] - generated[0]) * s + (generated[2] - generated[0]) * t,
        object[0] + (object[1] - object[0]) * s + (object[2] - object[0]) * t,
        color[0] + (color[1] - color[0]) * s + (color[2] - color[0]) * t,
        vertex.at(s, t), s, t, triangle, instance);
}
#ifdef EXTENDED
// A strand segment's point, normal and axis direction in its object, at its uv as hit
__device__ float3 strandPoint(SCENE scene, unsigned segment, float2 uv, OUT_(float3) n, OUT_(float3) along) {
    const unsigned code = __float_as_uint(uv.y), p = scene.segments[2 * segment];
    const float theta = (code >> 16) * (PI / 65535), phi = ((code & 65535) / 65535.0f - 0.5f) * (2 * PI);
    const float4 a = scene.points[p], b = scene.points[p + 1];
    n = make_float3(sinf(theta) * cosf(phi), sinf(theta) * sinf(phi), cosf(theta));
    along = normalize(make_float3(b.x - a.x, b.y - a.y, b.z - a.z));
    return make_float3(a.x + (b.x - a.x) * uv.x, a.y + (b.y - a.y) * uv.x, a.z + (b.z - a.z) * uv.x)
        + n * (a.w + (b.w - a.w) * uv.x);
}
#endif
// Along an edge only when a bump program asks for its height or position; the world's point stays fixed
__device__ Point shifted(SCENE scene, IN(Point) point, IN(Ray) ray, int axis) {
    if (point.triangle == NONE) return point;
    if (STRAND(scene, point.instance)) return point; // No bump along a strand
    const Corners vertex = corners(scene.vertices, scene.instances[point.instance], point.triangle);
    const float step = 1e-4f * fmaxf(ray.length, 1e-3f);
    return at(scene, point.instance, point.triangle,
        axis == 1 ? point.s + step / length(vertex[1] - vertex[0]) : point.s,
        axis == 2 ? point.t + step / length(vertex[2] - vertex[0]) : point.t);
}
__device__ float3 hitPosition(SCENE scene, float3_p vertices, Hit hit) { // Of those vertices
#ifdef EXTENDED
    float3 n, along;
    if (STRAND(scene, hit.instance))
        return place(scene.instances[hit.instance], strandPoint(scene, hit.triangle, hit.uv, n, along));
#endif
    return corners(vertices, scene.instances[hit.instance], hit.triangle).at(hit.uv.x, hit.uv.y);
}

__device__ float3 faceNormal(SCENE scene, unsigned instance, unsigned triangle) {
    return corners(scene.vertices, scene.instances[instance], triangle).face();
}

// Of a hit, a strand's as smooth
__device__ float3 faceNormal(SCENE scene, Hit hit) {
#ifdef EXTENDED
    float3 n, along;
    if (STRAND(scene, hit.instance))
        return strandPoint(scene, hit.triangle, hit.uv, n, along), turn(scene.instances[hit.instance], n);
#endif
    return faceNormal(scene, hit.instance, hit.triangle);
}

__device__ float3 smoothNormal(SCENE scene, Hit hit) {
    if (STRAND(scene, hit.instance)) return faceNormal(scene, hit);
    const Corners normals = cornerNormals(scene.normals, scene.instances[hit.instance], hit.triangle);
    return normalize(normals[0] * (1 - hit.uv.x - hit.uv.y) + normals[1] * hit.uv.x + normals[2] * hit.uv.y);
}

// Uniform point of the aperture, squeezed horizontally by ratio
// Disk: CDF(radius) = radius^2 / aperture^2 = u => radius = aperture * sqrt(u)
// Polygon: a blade's triangle of height aperture * cos(half), its width 2 * x * tan(half) growing with x
// CDF(x) = x^2 / (aperture * cos(half))^2 = u => x = radius * cos(half), y uniform across the width
// => y = radius * (2 * (sector - floor(sector)) - 1) * sin(half)
LOCAL __forceinline__ float2 aperture(IN(Lens) lens, float2 lens_uv) {
    float angle = 2 * PI * lens_uv.x;
    float radius = lens.aperture * sqrtf(lens_uv.y), x = radius, y = 0;
    if (lens.blades >= 3) {
        const float sector = angle * lens.blades / (2 * PI), half = PI / lens.blades;
        x = radius * cosf(half), y = radius * (2 * (sector - floorf(sector)) - 1) * sinf(half);
        angle = 2 * half * floorf(sector) + lens.rotation;
    }
    return make_float2((x * cosf(angle) - y * sinf(angle)) / lens.ratio, x * sinf(angle) + y * cosf(angle));
}
// Pixel coordinates a camera sees a position at
__device__ float2 project(VIEWING(camera), float3 position, uint3 size) {
    const float3 d = position - camera.origin;
#ifdef EXTENDED
    if (PANORAMIC(camera) && cameraProjection.type == CUSTOM_CAMERA) return make_float2(-1, -1); // None to reproject
    if (PANORAMIC(camera)) {
        const float2 uv = unpanorama(cameraProjection, local(camera, d));
        return make_float2((uv.x - cameraProjection.shift[0]) * size.x,
            (1 - uv.y + cameraProjection.shift[1]) * size.y);
    }
#endif
    if (camera.lens.ortho)
        return make_float2((1 + dot(d - camera.z, camera.x) / dot(camera.x, camera.x)) * 0.5f * size.x,
            (1 - dot(d - camera.z, camera.y) / dot(camera.y, camera.y)) * 0.5f * size.y);
    // d = (x * u + y * v + z) * s, det = dot(cross(x, y), z)
    // depth = dot(cross(x, y), d) = s * det, dot(cross(d, y), z) = u * s * det, dot(cross(x, d), z) = v * s * det
    // => u = dot(cross(d, y), z) / depth, v = dot(cross(x, d), z) / depth
    const float depth = dot(cross(camera.x, camera.y), d);
    return make_float2((1 + dot(cross(d, camera.y), camera.z) / depth) * 0.5f * size.x,
        (1 - dot(cross(camera.x, d), camera.z) / depth) * 0.5f * size.y);
}

