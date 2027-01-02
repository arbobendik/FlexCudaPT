#pragma once
// Fixed-capacity sorted (t, key) layer gather buffer shared by OptiX, Vulkan, and CPU tests. No ternary operators.
#define SHADOW_GATHER_K 8u
struct LayerHit {
    float t;
    SH_U32 key;
    SH_U32 instance;
    float u, v;
};
struct LayerGather {
    LayerHit hits[SHADOW_GATHER_K];
    SH_U32 count;
    SH_U32 overflow;
};
SH_INLINE bool layerPast(float t, SH_U32 key, float at, SH_U32 after) {
    return t > at || (t == at && key > after);
}
SH_INLINE void layerGatherInsert(SH_INOUT(LayerGather) g, float t, SH_U32 key, SH_U32 instance, float u, float v) {
    for (SH_U32 i = 0u; i < g.count; ++i) if (g.hits[i].key == key) return;
    if (g.count == SHADOW_GATHER_K) {
        g.overflow = 1u;
        const LayerHit last = g.hits[SHADOW_GATHER_K - 1u];
        if (t > last.t || (t == last.t && key >= last.key)) return;
    }
    SH_U32 pos = g.count;
    if (g.count < SHADOW_GATHER_K) g.count = g.count + 1u;
    else pos = SHADOW_GATHER_K - 1u;
    while (pos > 0u) {
        const LayerHit prev = g.hits[pos - 1u];
        if (t > prev.t || (t == prev.t && key >= prev.key)) break;
        g.hits[pos] = prev;
        pos = pos - 1u;
    }
    g.hits[pos].t = t;
    g.hits[pos].key = key;
    g.hits[pos].instance = instance;
    g.hits[pos].u = u;
    g.hits[pos].v = v;
}
