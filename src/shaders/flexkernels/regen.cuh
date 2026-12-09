#pragma once
#define Matrix SlangMatrix
#include "slang-cuda-prelude.h"

struct ShadowContext
{
    float3  extinction_behind;
    float3  extinction_front;
    uint2  fillings;
    float3  side;
    uint depth;
    uint lobe;
    bool surface;
    float length;
    float width;
    FKHit own;
    bool fiber;
};

static __device__ float dot_0(float3  x_0, float3  y_0)
{
    return x_0.x * y_0.x + x_0.y * y_0.y + x_0.z * y_0.z;
}

static __device__ bool wrongSide_0(bool is_inside_0, bool refracted_0, float3  dir_0, float3  geometry_n_0)
{
    return (is_inside_0 == refracted_0) != ((dot_0(dir_0, geometry_n_0)) > 0.0f);
}

static __device__ FKRay Ray_x24init_0(float3  origin_0, float3  unit_direction_0)
{
    FKRay _S1;
    (&_S1)->origin = origin_0;
    (&_S1)->unit_direction = unit_direction_0;
    return _S1;
}

static __device__ FKHit Hit_x24init_0(float2  uv_0, uint instance_index_0, uint triangle_index_0, uint is_point_light_0, float distance_0)
{
    FKHit _S2;
    (&_S2)->uv = uv_0;
    (&_S2)->instance_index = instance_index_0;
    (&_S2)->triangle_index = triangle_index_0;
    (&_S2)->is_point_light = is_point_light_0;
    (&_S2)->distance = distance_0;
    return _S2;
}

static __device__ float3  skyRadiance_0(float3  origin_1, FKSurface * surface_0, bool is_inside_1, float3  dir_1, ShadowContext * context_0, uint random_state_0)
{
    bool _S3 = wrongSide_0(is_inside_1, false, dir_1, surface_0->geometry_n);
    bool _S4 = is_inside_1 != _S3;
    float _S5 = surface_0->geometry_offset;
    float3  _S6 = surface_0->smooth_n;
    float3  _S7 = - surface_0->smooth_n;
    float3  _S8 = _slang_select(_S4, _S7,_S6);
    FKRay _S9 = Ray_x24init_0(origin_1 + make_float3 (_S5) * _S8, dir_1);
    bool _S10 = (dot_0(context_0->side, dir_1)) > 0.0f;
    bool _S11 = (fcptWorldReadsPath());
    float3  world_0;
    if(_S11)
    {
        float3  _S12 = make_float3 (1.0f);
        world_0 = _S12;
    }
    else
    {
        float3  _S13 = (fcptEnvMapSample((dir_1), (0U), (3U)));
        world_0 = _S13;
    }
    float3  _S14 = context_0->extinction_behind;
    float3  _S15 = context_0->extinction_front;
    float3  _S16 = _slang_select(_S10, _S15,_S14);
    uint _S17 = context_0->fillings.x;
    uint _S18 = context_0->fillings.y;
    uint _S19 = _slang_select(_S10, _S18,_S17);
    uint _S20 = context_0->depth;
    uint _S21 = context_0->lobe;
    bool _S22 = context_0->surface;
    bool _S23;
    if(_S22)
    {
        _S23 = !context_0->fiber;
    }
    else
    {
        _S23 = false;
    }
    float _S24 = context_0->length;
    float _S25 = context_0->width;
    FKHit _S26 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    float3  _S27 = (fcptShadowTransmittanceIn((_S9), (4.294967296e+09f), (_S16), (_S19), (random_state_0), (_S20), (_S21), (_S23), (_S24), (_S25), (_S26), (_S26)));
    return world_0 * _S27;
}

static __device__ uint searchCDF_0(uint2  start_0, uint2  step_0, uint count_0, float u_0)
{
    uint _S28 = count_0 - 1U;
    uint low_0 = 0U;
    uint high_0 = _S28;
    for(;;)
    {
        if(low_0 < high_0)
        {
        }
        else
        {
            break;
        }
        uint _S29 = (low_0 + high_0) / 2U;
        float4  _S30 = (fcptEnvironmentCdf((start_0 + step_0 * make_uint2 (_S29))));
        bool _S31 = (_S30.x) > u_0;
        if(_S31)
        {
            high_0 = _S29;
        }
        else
        {
            uint _S32 = _S29 + 1U;
            low_0 = _S32;
        }
    }
    return low_0;
}

static __device__ float3  skyFrame_0(float3  dir_2)
{
    float3  _S33 = make_float3 (- dir_2.x, dir_2.z, dir_2.y);
    bool _S34 = ((true));
    float3  _S35 = _slang_select(_S34, _S33,dir_2);
    return _S35;
}

static __device__ float length_0(float3  x_1)
{
    return (F32_sqrt((dot_0(x_1, x_1))));
}

__device__ float shadowLength(float3  shadow_0)
{
    return length_0(shadow_0) * 0.99989998340606689f;
}

static __device__ float3  lightTransmittance_0(float3  origin_2, float3  smooth_n_0, float geometry_offset_0, float3  light_dir_0, ShadowContext * context_1, uint random_state_1, FKHit * light_0)
{
    float3  _S36 = ((((light_dir_0)) * make_float3(rnorm3df(((light_dir_0)).x, ((light_dir_0)).y, ((light_dir_0)).z))));
    bool _S37 = (dot_0(smooth_n_0, _S36)) < 0.0f;
    if(_S37)
    {
        return make_float3 (0.0f);
    }
    float3  _S38 = make_float3 (geometry_offset_0) * smooth_n_0;
    float3  _S39 = origin_2 + _S38;
    FKRay _S40 = Ray_x24init_0(_S39, _S36);
    bool _S41 = (dot_0(context_1->side, light_dir_0 + _S38)) > 0.0f;
    bool _S42 = context_1->fiber;
    FKHit left_0;
    if(_S42)
    {
        FKHit _S43 = context_1->own;
        left_0 = _S43;
    }
    else
    {
        FKHit _S44 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
        left_0 = _S44;
    }
    float _S45 = shadowLength(light_dir_0);
    float3  _S46 = context_1->extinction_behind;
    float3  _S47 = context_1->extinction_front;
    float3  _S48 = _slang_select(_S41, _S47,_S46);
    uint _S49 = context_1->fillings.x;
    uint _S50 = context_1->fillings.y;
    uint _S51 = _slang_select(_S41, _S50,_S49);
    uint _S52 = context_1->depth;
    uint _S53 = context_1->lobe;
    bool _S54 = context_1->surface;
    bool _S55;
    if(_S54)
    {
        _S55 = !_S42;
    }
    else
    {
        _S55 = false;
    }
    float3  _S56 = (fcptShadowTransmittanceIn((_S40), (_S45), (_S48), (_S51), (random_state_1), (_S52), (_S53), (_S55), (context_1->length), (context_1->width), (left_0), (*light_0)));
    return _S56;
}

static __device__ float3  cross_0(float3  left_1, float3  right_0)
{
    float _S57 = left_1.y;
    float _S58 = right_0.z;
    float _S59 = left_1.z;
    float _S60 = right_0.y;
    float _S61 = right_0.x;
    float _S62 = left_1.x;
    return make_float3 (_S57 * _S58 - _S59 * _S60, _S59 * _S61 - _S62 * _S58, _S62 * _S60 - _S57 * _S61);
}

__device__ float3  tangentToWorld(float3  v_0, float3  n_0)
{
    float3  a_0 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S63 = (F32_abs((dot_0(n_0, a_0)))) > 0.9999847412109375f;
    float3  a_1;
    if(_S63)
    {
        float3  _S64 = make_float3 (1.0f, 0.0f, 0.0f);
        a_1 = _S64;
    }
    else
    {
        a_1 = a_0;
    }
    float3  _S65 = cross_0(n_0, a_1);
    float3  _S66 = ((((_S65)) * make_float3(rnorm3df(((_S65)).x, ((_S65)).y, ((_S65)).z))));
    float3  _S67 = cross_0(n_0, _S66);
    return make_float3 (v_0.x) * _S66 + make_float3 (v_0.y) * n_0 + make_float3 (v_0.z) * _S67;
}

__device__ Matrix<float, 3, 3>  softDisk(float3  c_0, float r_0, float3  p_0)
{
    float3  _S68 = c_0 - p_0;
    float3  _S69 = ((((_S68)) * make_float3(rnorm3df(((_S68)).x, ((_S68)).y, ((_S68)).z))));
    float3  _S70 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), _S69);
    float3  _S71 = c_0 + make_float3 (r_0) * _S70;
    float3  _S72 = tangentToWorld(make_float3 (0.0f, 0.0f, 1.0f), _S69);
    return makeMatrix<float, 3, 3> (c_0, _S71, c_0 + make_float3 (r_0) * _S72);
}

static __device__ Matrix<float, 3, 3>  lightShape_0(uint4  leaf_0, uint triangle_index_1, uint shape_0, float3  p_1)
{
    bool _S73 = shape_0 == 3U;
    if(_S73)
    {
        FKLight _S74 = (fcptLight((leaf_0.y)));
        Matrix<float, 3, 3>  _S75 = softDisk(_S74.position, _S74.variance, p_1);
        return _S75;
    }
    Matrix<float, 3, 3>  _S76 = (fcptWorldTriangle((leaf_0.y), (triangle_index_1)));
    return _S76;
}

__device__ float sine(float c_1)
{
    return (F32_sqrt(((F32_max((1.0f - c_1 * c_1), (0.0f))))));
}

__device__ float cosSubClamped(float sin_a_0, float cos_a_0, float sin_b_0, float cos_b_0)
{
    float _S77 = cos_a_0 * cos_b_0 + sin_a_0 * sin_b_0;
    bool _S78 = cos_a_0 > cos_b_0;
    float _S79 = _slang_select(_S78, 1.0f,_S77);
    return _S79;
}

__device__ float importance(LightNode node_0, float3  p_2, float3  normal_0)
{
    float3  _S80 = (node_0.low + node_0.high) * make_float3 (0.5f);
    float3  _S81 = node_0.high - node_0.low;
    float3  _S82 = p_2 - _S80;
    float3  _S83 = ((((_S82)) * make_float3(rnorm3df(((_S82)).x, ((_S82)).y, ((_S82)).z))));
    float _S84 = dot_0(_S82, _S82);
    float _S85 = dot_0(_S81, _S81) / 4.0f;
    float _S86 = (F32_abs((dot_0(node_0.w, _S83))));
    float _S87 = sine(node_0.cos_theta_o);
    float _S88 = (F32_sqrt(((F32_max((1.0f - _S85 / _S84), (0.0f))))));
    bool _S89 = _S84 < _S85;
    float _S90 = _slang_select(_S89, -1.0f,_S88);
    float _S91 = sine(_S90);
    float _S92 = sine(_S86);
    float _S93 = cosSubClamped(_S92, _S86, _S87, node_0.cos_theta_o);
    float _S94 = sine(_S86);
    float _S95 = _S94 * node_0.cos_theta_o - _S86 * _S87;
    bool _S96 = _S86 > (node_0.cos_theta_o);
    float _S97 = _slang_select(_S96, 0.0f,_S95);
    float _S98 = cosSubClamped(_S97, _S93, _S91, _S90);
    bool _S99 = _S98 <= 0.0f;
    if(_S99)
    {
        return 0.0f;
    }
    float _S100 = - dot_0(_S83, normal_0);
    float _S101 = node_0.phi * _S98 / (F32_max((_S84), (_S85)));
    float _S102 = sine(_S100);
    float _S103 = cosSubClamped(_S102, _S100, _S91, _S90);
    bool _S104 = (dot_0(normal_0, normal_0)) == 0.0f;
    float _S105 = _slang_select(_S104, 1.0f,_S103);
    return (F32_max((_S101 * _S105), (0.0f)));
}

__device__ __forceinline__ float childShare(LightNode first_0, LightNode second_0, float3  p_3, float3  normal_1, uint child_0)
{
    float _S106 = importance(first_0, p_3, normal_1);
    float _S107 = importance(second_0, p_3, normal_1);
    float2  _S108 = make_float2 (_S106, _S107);
    float _S109 = _slang_vector_get_element(_S108, child_0) / (_S106 + _S107);
    bool _S110 = _slang_vector_get_element(_S108, child_0) > 0.0f;
    float _S111 = _slang_select(_S110, _S109,0.0f);
    return _S111;
}

__device__ float sphereDensity(float3  center_0, float radius_0, float3  p_4)
{
    float3  _S112 = center_0 - p_4;
    float _S113 = radius_0 * radius_0 / dot_0(_S112, _S112);
    bool _S114 = _S113 >= 1.0f;
    if(_S114)
    {
        return 0.07957746833562851f;
    }
    return (1.0f + (F32_sqrt((1.0f - _S113)))) / (6.28318548202514648f * _S113);
}

__device__ float solidAngle(float probability_0, float3  normal_2, float3  toward_0)
{
    float _S115 = dot_0(toward_0, toward_0);
    return 2.0f * probability_0 * _S115 * (F32_sqrt((_S115))) / (F32_abs((dot_0(normal_2, toward_0))));
}

static __device__ float lightPdf_0(float3  origin_3, float3  smooth_n_1, float3  start_1, uint j_0, float3  light_point_0)
{
    bool _S116 = j_0 == 4294967295U;
    if(_S116)
    {
        return 0.0f;
    }
    uint4  _S117 = (fcptLightTrail((j_0)));
    uint2  _S118 = uint2 {_S117.x, _S117.y};
    uint n_1 = 0U;
    uint2  trail_0 = _S118;
    float probability_1 = 1.0f;
    for(;;)
    {
        uint4  _S119 = (fcptLightNode((n_1)));
        if((_S119.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S120 = (fcptLightSecond((n_1)));
        uint _S121 = n_1 + 1U;
        LightNode _S122 = (fcptLightBounds((_S121)));
        LightNode _S123 = (fcptLightBounds((_S120)));
        uint _S124 = trail_0.x;
        uint _S125 = _S124 & 1U;
        float _S126 = childShare(_S122, _S123, origin_3, smooth_n_1, _S125);
        float probability_2 = probability_1 * _S126;
        bool _S127 = _S125 == 1U;
        uint _S128 = _slang_select(_S127, _S120,_S121);
        uint _S129 = trail_0.y;
        uint2  _S130 = make_uint2 ((_S124 >> 1U) | (_S129 << 31U), _S129 >> 1U);
        n_1 = _S128;
        trail_0 = _S130;
        probability_1 = probability_2;
    }
    bool _S131 = (fcptSlotLeaf((n_1), (j_0)));
    bool _S132 = !_S131;
    bool _S133;
    if(_S132)
    {
        _S133 = true;
    }
    else
    {
        LightNode _S134 = (fcptLightBounds((n_1)));
        float _S135 = importance(_S134, origin_3, smooth_n_1);
        _S133 = !(_S135 > 0.0f);
    }
    if(_S133)
    {
        _S133 = true;
    }
    else
    {
        bool _S136 = (dot_0(smooth_n_1, smooth_n_1)) > 0.0f;
        if(_S136)
        {
            _S133 = !((dot_0(smooth_n_1, light_point_0 - origin_3)) > 0.0f);
        }
        else
        {
            _S133 = false;
        }
    }
    if(_S133)
    {
        return 0.0f;
    }
    uint4  _S137 = (fcptLightNode((n_1)));
    bool _S138 = (fcptLampsUsed());
    if(_S138)
    {
        _S133 = (_S137.x) == 2U;
    }
    else
    {
        _S133 = false;
    }
    uint _S139 = _S137.w;
    bool _S140 = (fcptLampsUsed());
    uint _S141 = _slang_select(_S140, _S139,0U);
    bool _S142;
    if(_S133)
    {
        _S142 = _S141 == 0U;
    }
    else
    {
        _S142 = false;
    }
    if(_S142)
    {
        FKLight _S143 = (fcptLight((_S137.y)));
        float _S144 = sphereDensity(_S143.position, _S143.variance, start_1);
        return probability_1 * _S144;
    }
    bool _S145 = !_S133;
    uint triangle_index_2;
    if(_S145)
    {
        uint _S146 = (fcptTriangleOffset((_S137.y)));
        uint _S147 = _S146 + _S137.z;
        triangle_index_2 = _S147;
    }
    else
    {
        triangle_index_2 = 4294967295U;
    }
    Matrix<float, 3, 3>  _S148 = lightShape_0(_S137, triangle_index_2, _S141, start_1);
    float3  _S149 = cross_0(_S148.rows[int(1)] - _S148.rows[int(0)], _S148.rows[int(2)] - _S148.rows[int(0)]);
    bool _S150 = _S141 == 1U;
    float _S151 = _slang_select(_S150, 8.0f,1.0f);
    bool _S152 = _S141 >= 2U;
    float _S153 = _slang_select(_S152, 6.28318548202514648f,_S151);
    float _S154 = solidAngle(probability_1, _S149 * make_float3 (_S153), light_point_0 - start_1);
    return _S154;
}

struct Domain
{
    float3  x0;
    float3  x1;
    FKHit hit;
    float width;
    float spread;
    float2  raster;
};

static __device__ bool seedDomain_0(int2  p_5, uint seed_0, Domain * dom_0)
{
    bool _S155 = (fcptStoredDomainInitial((p_5), (seed_0), (dom_0)));
    return _S155;
}

__device__ uint2  noiseOffset(uint k_0, uint size_0)
{
    return ((make_uint2 (k_0 * 3242174889U, k_0 * 2447445414U) >> make_uint2 (16U)) * make_uint2 (size_0)) >> make_uint2 (16U);
}

__device__ uint noiseOrigin(uint2  p_6, uint k_1)
{
    uint _S156 = ((p_6.x) >> 11U) | (((p_6.y) >> 11U) << 4U);
    uint _S157 = 8192U + (k_1 >> 9U) + (_S156 << 20U);
    uint _S158 = (fkBlueNoiseSize());
    uint2  _S159 = noiseOffset(_S157, _S158);
    uint2  _S160 = (p_6 + _S159) & make_uint2 (2047U);
    return ((_S160.x) | ((_S160.y) << 11U)) | ((k_1 & 511U) << 23U);
}

static __device__ uint insertBits_0(uint e_0, uint newbits_0, uint offset_0, uint count_1)
{
    uint _S161 = (1U << count_1) - 1U;
    return (e_0 & (~(_S161 << offset_0))) | ((newbits_0 & _S161) << offset_0);
}

__device__ uint hash(uint x_2)
{
    uint _S162 = x_2 * 747796405U + 2891336453U;
    uint _S163 = ((_S162 >> ((_S162 >> 28U) + 4U)) ^ _S162) * 277803737U;
    return (_S163 >> 22U) ^ _S163;
}

__device__ uint stream(uint seed_1, uint index_0)
{
    uint _S164 = hash(index_0);
    uint _S165 = hash(seed_1 ^ _S164);
    return _S165;
}

__device__ uint wavelengthStratum(uint pixel_0, uint n_2)
{
    uint _S166 = stream(pixel_0, 512U);
    return (_S166 + n_2 * 2654435769U) >> 25U;
}

static __device__ bool beginPath_0(int2  p_7, uint pixel_1, uint k_2, Domain * dom_1, float scale_0, Reservoir * r_1, Domain * path_0, float3  * seen_0)
{
    Reservoir _S167 = (Reservoir{});
    *r_1 = _S167;
    uint2  _S168 = make_uint2 ((uint)p_7.x, (uint)p_7.y);
    uint _S169 = noiseOrigin(_S168, k_2);
    r_1->seed = _S169;
    uint _S170 = insertBits_0(0U, 1U, 24U, 1U);
    uint _S171 = wavelengthStratum(pixel_1, k_2);
    uint _S172 = insertBits_0(_S170, _S171, 25U, 7U);
    r_1->path = _S172;
    *path_0 = *dom_1;
    bool _S173 = seedDomain_0(p_7, r_1->seed, path_0);
    if(_S173)
    {
        return true;
    }
    float3  _S174 = (fcptMissed((p_7), (*path_0), (scale_0)));
    float3  _S175 = *seen_0 + _S174;
    *seen_0 = _S175;
    return false;
}

static __device__ bool all_0(bool2  x_3)
{
    bool result_0 = true;
    int i_0 = int(0);
    for(;;)
    {
        if(i_0 < int(2))
        {
        }
        else
        {
            break;
        }
        if(result_0)
        {
            result_0 = (bool((_slang_vector_get_element(x_3, i_0))));
        }
        else
        {
            result_0 = false;
        }
        i_0 = i_0 + int(1);
    }
    return result_0;
}

static __device__ float3  environment_0(float3  dir_3, uint depth_0, uint lobe_0)
{
    uint2  _S176 = (fcptEnvironmentMapSize());
    bool _S177 = all_0(_S176 > make_uint2 (1U));
    if(_S177)
    {
        float3  _S178 = (fcptEnvMapSample((dir_3), (depth_0), (lobe_0)));
        return _S178;
    }
    float3  _S179 = (fcptAmbient());
    return _S179;
}

static __device__ bool environmentMapped_0()
{
    uint2  _S180 = (fcptEnvironmentCdfSize());
    bool _S181 = !all_0(_S180 > make_uint2 (1U));
    if(_S181)
    {
        return false;
    }
    uint2  _S182 = (fcptEnvironmentMapSize());
    return all_0(_S182 > make_uint2 (1U));
}

static __device__ float clamp_0(float x_4, float minBound_0, float maxBound_0)
{
    return (F32_min(((F32_max((x_4), (minBound_0)))), (maxBound_0)));
}

static __device__ uint2  min_0(uint2  x_5, uint2  y_1)
{
    uint2  result_1;
    int i_1 = int(0);
    for(;;)
    {
        if(i_1 < int(2))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_1, i_1) = (U32_min((_slang_vector_get_element(x_5, i_1)), (_slang_vector_get_element(y_1, i_1))));
        i_1 = i_1 + int(1);
    }
    return result_1;
}

static __device__ float dot_1(float2  x_6, float2  y_2)
{
    return x_6.x * y_2.x + x_6.y * y_2.y;
}

static __device__ float length_1(float2  x_7)
{
    return (F32_sqrt((dot_1(x_7, x_7))));
}

static __device__ float environmentPdf_0(float3  dir_4)
{
    uint2  _S183 = (fcptEnvironmentCdfSize());
    uint2  _S184 = _S183 - make_uint2 (1U, 0U);
    float3  _S185 = skyFrame_0(dir_4);
    float2  _S186 = make_float2 ((F32_atan2((- _S185.z), (- _S185.x))) / 6.28318548202514648f + 0.5f, (F32_acos((clamp_0(_S185.y, -1.0f, 1.0f)))) / 3.14159274101257324f);
    float2  _S187 = make_float2 ((float)_S184.x, (float)_S184.y);
    float2  _S188 = _S186 * _S187;
    uint2  _S189 = make_uint2 ((uint)_S188.x, (uint)_S188.y);
    uint2  _S190 = min_0(_S189, _S184 - make_uint2 (1U));
    float4  _S191 = (fcptEnvironmentCdf((_S190)));
    float _S192 = _S191.y;
    uint _S193 = _S184.x;
    float4  _S194 = (fcptEnvironmentCdf((make_uint2 (_S193, _S190.y))));
    float _S195 = _S192 * _S194.y;
    return _S195 * float(_S193 * _S184.y) / (19.73921012878417969f * length_1(float2 {_S185.x, _S185.z}));
}

static __device__ float escapeWeight_0(float pdf_0, float3  dir_5)
{
    bool _S196 = pdf_0 <= 0.0f;
    bool _S197;
    if(_S196)
    {
        _S197 = true;
    }
    else
    {
        bool _S198 = environmentMapped_0();
        _S197 = !_S198;
    }
    if(_S197)
    {
        return 1.0f;
    }
    float _S199 = environmentPdf_0(dir_5);
    return pdf_0 / (pdf_0 + _S199);
}

struct SkySample
{
    float3  dir;
    float3  radiance;
    float3  color;
    uint random_state;
};

struct Facets
{
    float3  h;
    float3  coat_h;
};

static __device__ uint2  sobolSeed_0(uint address_0, uint variable_0)
{
    uint _S200 = variable_0 & 2147483647U;
    bool _S201 = _S200 == 4U;
    bool _S202;
    if(_S201)
    {
        _S202 = true;
    }
    else
    {
        _S202 = _S200 == 8U;
    }
    uint _S203 = address_0 & 4194303U;
    uint _S204 = _slang_select(_S201, 5U,3U);
    uint _S205 = _slang_select(_S202, _S204,_S200);
    uint _S206 = stream(_S203, _S205);
    bool _S207 = (variable_0 & 2147483648U) != 0U;
    uint _S208 = _slang_select(_S207, 1U,0U);
    uint _S209 = _slang_select(_S202, 2U,_S208);
    return make_uint2 (_S206, _S209);
}

static __device__ uint reversed_0(uint x_8)
{
    return (U32_reversebits((x_8)));
}

static __device__ uint owen_0(uint x_9, uint seed_2)
{
    uint _S210 = reversed_0(x_9);
    uint v_1 = _S210 + seed_2;
    uint v_2 = v_1 ^ (v_1 * 1817228412U);
    uint v_3 = v_2 ^ (v_2 * 3090095698U);
    uint v_4 = v_3 ^ (v_3 * 3350193720U);
    uint v_5 = v_4 ^ (v_4 * 2367878886U);
    uint _S211 = reversed_0(v_5);
    return _S211;
}

__device__ static const FixedArray<uint, 9>  SOBOL_1_0 = { {
    2147483648U, 3221225472U, 2684354560U, 4026531840U, 2281701376U, 3422552064U, 2852126720U, 4278190080U, 2155872256U
} };
__device__ static const FixedArray<uint, 9>  SOBOL_2_0 = { {
    2147483648U, 3221225472U, 1610612736U, 2415919104U, 3892314112U, 1543503872U, 2382364672U, 3305111552U, 1753219072U
} };
static __device__ uint sobol_0(uint i_2, uint d_0)
{
    bool _S212 = d_0 == 0U;
    if(_S212)
    {
        uint _S213 = reversed_0(i_2);
        return _S213;
    }
    uint j_1 = 0U;
    uint r_2 = 0U;
    for(;;)
    {
        if(j_1 < 9U)
        {
        }
        else
        {
            break;
        }
        uint _S214 = j_1;
        uint _S215 = j_1;
        bool _S216 = d_0 == 2U;
        uint _S217 = _slang_select(_S216, SOBOL_2_0[_S215],SOBOL_1_0[_S214]);
        bool _S218 = ((i_2 >> j_1) & 1U) != 0U;
        uint _S219 = _slang_select(_S218, _S217,0U);
        uint r_3 = r_2 ^ _S219;
        uint j_2 = j_1 + 1U;
        j_1 = j_2;
        r_2 = r_3;
    }
    return r_2;
}

static __device__ float sobolValue_0(uint seed_3, uint i_3, uint d_1)
{
    uint _S220 = sobol_0(i_3, d_1);
    uint _S221 = hash(seed_3 + d_1);
    uint _S222 = owen_0(_S220, _S221);
    return (float(_S222 >> 8U) + 0.5f) / 1.6777216e+07f;
}

static __device__ uint noiseTexel_0(uint address_1, uint variable_1)
{
    uint _S223 = address_1 >> 23U;
    uint _S224 = _S223 / 32U;
    uint _S225 = (fkBlueNoiseSize());
    uint _S226 = variable_1 & 2147483647U;
    uint _S227 = stream(_S224, _S226);
    uint2  _S228 = make_uint2 (address_1 & 2047U, (address_1 >> 11U) & 2047U);
    uint2  _S229 = noiseOffset(_S226, _S225);
    uint2  _S230 = _S228 + _S229;
    uint2  _S231 = noiseOffset(4096U + _S224, _S225);
    uint2  _S232 = (_S230 + _S231 + make_uint2 (_S227, _S227 >> 16U)) & make_uint2 (_S225 - 1U);
    uint _S233 = (fkBlueNoise((_S232.x), (_S232.y), ((_S223 + ((_S224 * 2654435769U) >> 27U)) % 32U)));
    return _S233;
}

struct Random
{
    uint state;
    float value;
};

static __device__ Random Random_x24init_0(uint state_0, float value_0)
{
    Random _S234;
    (&_S234)->state = state_0;
    (&_S234)->value = value_0;
    return _S234;
}

__device__ Random pcg(uint state_1)
{
    uint _S235 = hash(state_1);
    float value_1 = float(_S235 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S235, value_1);
}

static __device__ float noiseValue_0(uint rank_0)
{
    return (float(rank_0 & 65535U) + 0.5f) / 6.5536e+04f;
}

__device__ __noinline__ float2  drawPair(uint address_2, uint variable_2)
{
    bool _S236 = (address_2 & 4194304U) != 0U;
    if(_S236)
    {
        uint2  _S237 = sobolSeed_0(address_2, variable_2);
        uint _S238 = _S237.x;
        uint _S239 = owen_0(address_2 >> 23U, _S238);
        uint _S240 = _S239 & 511U;
        float _S241 = sobolValue_0(_S238, _S240, 0U);
        float _S242 = sobolValue_0(_S238, _S240, 1U);
        return make_float2 (_S241, _S242);
    }
    uint _S243 = noiseTexel_0(address_2, variable_2);
    bool _S244 = _S243 == 4294967295U;
    if(_S244)
    {
        uint _S245 = stream(address_2, variable_2);
        Random _S246 = pcg(_S245);
        Random _S247 = pcg(_S246.state);
        return make_float2 (_S246.value, _S247.value);
    }
    float _S248 = noiseValue_0(_S243);
    float _S249 = noiseValue_0(_S243 >> 16U);
    return make_float2 (_S248, _S249);
}

static __device__ SkySample SkySample_x24init_0(float3  dir_6, float3  radiance_0, float3  color_0, uint random_state_2)
{
    SkySample _S250;
    (&_S250)->dir = dir_6;
    (&_S250)->radiance = radiance_0;
    (&_S250)->color = color_0;
    (&_S250)->random_state = random_state_2;
    return _S250;
}

__device__ static const FixedArray<float, 243>  SPECTRAL_PRIMARIES_0 = { {
    0.028201999142766f, 9.99999997475242708e-07f, 0.97179698944091797f, 0.02820000052452087f, 0.0f, 0.97180002927780151f, 0.02819300070405006f, 0.0f, 0.97180700302124023f, 0.0281750001013279f, 0.0f, 0.9718250036239624f, 0.02813299931585789f, 0.0f, 0.97186702489852905f, 0.02804199978709221f, 0.0f, 0.9719579815864563f, 0.02786399982869625f, 0.0f, 0.97213602066040039f, 0.0275299996137619f, 0.0f, 0.9724699854850769f, 0.02692800015211105f, 0.0f, 0.97307199239730835f, 0.02592499926686287f, 0.0f, 0.97407501935958862f, 0.02444599941372871f, 0.0f, 0.97555398941040039f, 0.02258899994194508f, 0.0f, 0.97741097211837769f, 0.02068600058555603f, 0.0f, 0.97931402921676636f, 0.01939599961042404f, 0.0f, 0.98060399293899536f, 0.01972600072622299f, 0.0f, 0.9802740216255188f, 0.02305700071156025f, 0.0f, 0.97694301605224609f, 0.0282990001142025f, 0.00548999989405274f, 0.96621102094650269f, 0.02276800014078617f, 0.04560500010848045f, 0.93162697553634644f, 0.0118180001154542f, 0.11352799832820892f, 0.87465399503707886f, 0.00192399998195469f, 0.20037899911403656f, 0.79769700765609741f, 0.0f, 0.29692500829696655f, 0.70307499170303345f, 0.0f, 0.40064999461174011f, 0.5993499755859375f, 0.0f, 0.50742298364639282f, 0.49257698655128479f, 0.0f, 0.61289197206497192f, 0.38710799813270569f, 0.0f, 0.71311402320861816f, 0.28688600659370422f, 0.0f, 0.8042140007019043f, 0.1957859992980957f, 0.0f, 0.88220900297164917f, 0.11779099702835083f, 0.0f, 0.94313102960586548f, 0.05686900019645691f, 0.0f, 0.98336499929428101f, 0.01663500070571899f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99855601787567139f, 0.00144400005228817f, 0.0f, 0.97892600297927856f, 0.02107400074601173f, 0.03028500080108643f, 0.92923498153686523f, 0.04047999903559685f, 0.10447199642658234f, 0.84615302085876465f, 0.04937500134110451f, 0.21104000508785248f, 0.73897498846054077f, 0.04998499900102615f, 0.33820000290870667f, 0.61719298362731934f, 0.04460699856281281f, 0.47420701384544373f, 0.49019300937652588f, 0.03559999912977219f, 0.60847699642181396f, 0.3664110004901886f, 0.02511199936270714f, 0.73185497522354126f, 0.25317299365997314f, 0.01497200038284063f, 0.83687901496887207f, 0.15642799437046051f, 0.00669299997389317f, 0.91802400350570679f, 0.08053100109100342f, 0.00144499994348735f, 0.97194302082061768f, 0.02805699966847897f, 0.0f, 0.99879997968673706f, 0.00120000005699694f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999701976776123f, 9.99999997475242708e-07f, 1.99999999495048542e-06f, 0.99999499320983887f, 1.99999999495048542e-06f, 3.00000010611256585e-06f, 0.99999302625656128f, 1.99999999495048542e-06f, 4.99999987368937582e-06f, 0.99998897314071655f, 3.99999998990097083e-06f, 7.00000009601353668e-06f, 0.9999840259552002f, 6.00000021222513169e-06f, 0.00000999999974738f, 0.99997901916503906f, 0.0000079999999798f, 0.00001299999985349f, 0.99997401237487793f, 0.00000999999974738f, 0.0000159999999596f, 0.99997299909591675f, 0.00001200000042445f, 0.00001499999962107f, 0.99996697902679443f, 0.00001499999962107f, 0.00001800000063668f, 0.9999690055847168f, 0.00001499999962107f, 0.0000159999999596f, 0.9999619722366333f, 0.00001700000029814f, 0.00002099999983329f
} };
__device__ float upsample(float3  rgb_0, float wavelength_0)
{
    float _S251 = clamp_0((wavelength_0 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S252 = (U32_min((uint(_S251)), (79U)));
    uint _S253 = 3U * _S252;
    float3  _S254 = make_float3 (SPECTRAL_PRIMARIES_0[_S253], SPECTRAL_PRIMARIES_0[_S253 + 1U], SPECTRAL_PRIMARIES_0[_S253 + 2U]);
    float3  _S255 = make_float3 (SPECTRAL_PRIMARIES_0[_S253 + 3U], SPECTRAL_PRIMARIES_0[_S253 + 4U], SPECTRAL_PRIMARIES_0[_S253 + 5U]);
    return dot_0(rgb_0, _S254 + (_S255 - _S254) * make_float3 (_S251 - float(_S252)));
}

__device__ BSDFMaterial atWavelength(BSDFMaterial material_0, float wavelength_1)
{
    BSDFMaterial at_0 = material_0;
    float _S256 = upsample(material_0.albedo, wavelength_1);
    float3  _S257 = make_float3 (_S256);
    (&at_0)->albedo = _S257;
    float _S258 = upsample(material_0.emissive, wavelength_1);
    float3  _S259 = make_float3 (_S258);
    (&at_0)->emissive = _S259;
    float _S260 = upsample(material_0.absorption, wavelength_1);
    float3  _S261 = make_float3 (_S260);
    (&at_0)->absorption = _S261;
    float _S262 = upsample(material_0.specular_tint, wavelength_1);
    float3  _S263 = make_float3 (_S262);
    (&at_0)->specular_tint = _S263;
    float _S264 = upsample(material_0.translucent, wavelength_1);
    float3  _S265 = make_float3 (_S264);
    (&at_0)->translucent = _S265;
    float _S266 = upsample(material_0.sheen, wavelength_1);
    float3  _S267 = make_float3 (_S266);
    (&at_0)->sheen = _S267;
    float _S268 = upsample(material_0.coat_tint, wavelength_1);
    float3  _S269 = make_float3 (_S268);
    (&at_0)->coat_tint = _S269;
    return at_0;
}

__device__ BSDFMaterial pathMaterial(BSDFMaterial material_1, float wavelength_2)
{
    bool _S270 = wavelength_2 > 0.0f;
    BSDFMaterial at_1;
    if(_S270)
    {
        BSDFMaterial _S271 = atWavelength(material_1, wavelength_2);
        at_1 = _S271;
    }
    else
    {
        at_1 = material_1;
    }
    return at_1;
}

__device__ BSDFMaterial blurred(BSDFMaterial material_2, float blur_0)
{
    BSDFMaterial rough_0 = material_2;
    float _S272 = (F32_max((material_2.roughness), (blur_0)));
    (&rough_0)->roughness = _S272;
    float _S273 = (F32_max((material_2.coat_roughness), (blur_0)));
    (&rough_0)->coat_roughness = _S273;
    return rough_0;
}

static __device__ float3  negate_0(float3  x_10)
{
    return - x_10;
}

static __device__ float sign_0(float e_1)
{
    bool _S274 = e_1 < 0.0f;
    float _S275 = _slang_select(_S274, -1.0f,0.0f);
    bool _S276 = e_1 > 0.0f;
    float _S277 = _slang_select(_S276, 1.0f,_S275);
    return _S277;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S278;
    (&_S278)->tangent = tangent_0;
    (&_S278)->alphas = alphas_0;
    return _S278;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_3, float3  n_i_0)
{
    float3  _S279;
    float _S280 = material_3.roughness;
    float _S281 = _S280 * _S280;
    bool _S282 = (material_3.anisotropy) == 0.0f;
    bool _S283;
    if(_S282)
    {
        _S283 = true;
    }
    else
    {
        _S283 = !(_S281 > 0.0f);
    }
    if(_S283)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    for(;;)
    {
        float3  _S284 = material_3.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_3.tangent));
        bool _S285 = (dot_0(_S284, _S284)) > 0.0f;
        if(_S285)
        {
            float3  _S286 = ((((_S284)) * make_float3(rnorm3df(((_S284)).x, ((_S284)).y, ((_S284)).z))));
            _S279 = _S286;
            break;
        }
        float3  _S287 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
        float3  _S288 = ((((_S287)) * make_float3(rnorm3df(((_S287)).x, ((_S287)).y, ((_S287)).z))));
        _S279 = _S288;
        break;
    }
    float _S289 = 6.28318548202514648f * material_3.anisotropic_rotation;
    float _S290 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_3.anisotropy))))));
    float _S291 = 1.0f / _S290;
    bool _S292 = (material_3.anisotropy) < 0.0f;
    float _S293 = _slang_select(_S292, _S291,_S290);
    return AnisotropicFrame_x24init_0(_S279 * make_float3 ((F32_cos((_S289)))) + cross_0(n_i_0, _S279) * make_float3 ((F32_sin((_S289)))), make_float2 (_S281 / _S293, _S281 * _S293));
}

__device__ float3  anisotropicLocal(float3  w_0, float3  t_0, float3  n_3)
{
    return make_float3 (dot_0(w_0, t_0), dot_0(w_0, cross_0(n_3, t_0)), dot_0(w_0, n_3));
}

static __device__ float unshared_0(float x_11)
{
    return x_11;
}

__device__ float3  sampleGGXVNDF(float3  Ve_0, float alpha_0, float U1_0, float U2_0)
{
    float3  _S294 = make_float3 (alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z);
    float3  _S295 = ((((_S294)) * make_float3(rnorm3df(((_S294)).x, ((_S294)).y, ((_S294)).z))));
    float _S296 = _S295.x;
    float _S297 = _S295.y;
    float _S298 = _S296 * _S296 + _S297 * _S297;
    float3  _S299 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S300 = make_float3 (- _S297, _S296, 0.0f);
    float _S301 = (rsqrtf((_S298)));
    float3  _S302 = _S300 * make_float3 (_S301);
    bool _S303 = _S298 > 0.0f;
    float3  _S304 = _slang_select(_S303, _S302,_S299);
    float3  _S305 = cross_0(_S295, _S304);
    float _S306 = (F32_sqrt((U1_0)));
    float _S307 = 6.28318548202514648f * U2_0;
    float _S308 = _S306 * (F32_cos((_S307)));
    float t2_0 = _S306 * (F32_sin((_S307)));
    float _S309 = 0.5f * (1.0f + _S295.z);
    float t2_1 = (1.0f - _S309) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S308 * _S308)))))) + _S309 * t2_0;
    float3  _S310 = make_float3 (_S308) * _S304 + make_float3 (t2_1) * _S305;
    float _S311 = unshared_0(_S308);
    float _S312 = unshared_0(_S308);
    float3  _S313 = _S310 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S311 * _S312 - t2_1 * t2_1))))))) * _S295;
    float3  _S314 = make_float3 (alpha_0 * _S313.x, alpha_0 * _S313.y, (F32_max((0.0f), (_S313.z))));
    float3  _S315 = ((((_S314)) * make_float3(rnorm3df(((_S314)).x, ((_S314)).y, ((_S314)).z))));
    return _S315;
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_6, float3  n_i_1, float alpha_1, AnisotropicFrame frame_0, uint * random_state_3, uint first_1)
{
    float2  _S316 = drawPair(*random_state_3, first_1);
    bool _S317 = !((frame_0.alphas.x) > 0.0f);
    float3  tangent_1;
    float2  alphas_1;
    if(_S317)
    {
        float3  a_2 = make_float3 (0.0f, 1.0f, 0.0f);
        bool _S318 = (F32_abs((dot_0(n_i_1, a_2)))) > 0.9999847412109375f;
        if(_S318)
        {
            float3  _S319 = make_float3 (1.0f, 0.0f, 0.0f);
            tangent_1 = _S319;
        }
        else
        {
            tangent_1 = a_2;
        }
        float3  _S320 = cross_0(n_i_1, tangent_1);
        float3  _S321 = ((((_S320)) * make_float3(rnorm3df(((_S320)).x, ((_S320)).y, ((_S320)).z))));
        float2  _S322 = make_float2 (alpha_1);
        tangent_1 = _S321;
        alphas_1 = _S322;
    }
    else
    {
        tangent_1 = frame_0.tangent;
        alphas_1 = frame_0.alphas;
    }
    float3  _S323 = anisotropicLocal(v_6, tangent_1, n_i_1);
    float _S324 = alphas_1.x;
    float _S325 = alphas_1.y;
    float3  _S326 = sampleGGXVNDF(make_float3 (_S324 * _S323.x, _S325 * _S323.y, _S323.z), 1.0f, _S316.x, _S316.y);
    float3  _S327 = make_float3 (_S324 * _S326.x, _S325 * _S326.y, _S326.z);
    float3  _S328 = ((((_S327)) * make_float3(rnorm3df(((_S327)).x, ((_S327)).y, ((_S327)).z))));
    return make_float3 (_S328.x) * tangent_1 + make_float3 (_S328.y) * cross_0(n_i_1, tangent_1) + make_float3 (_S328.z) * n_i_1;
}

struct CoatFrame
{
    float3  normal;
    float alpha;
    float ior;
};

static __device__ CoatFrame CoatFrame_x24init_0(float3  normal_3, float alpha_2, float ior_0)
{
    CoatFrame _S329;
    (&_S329)->normal = normal_3;
    (&_S329)->alpha = alpha_2;
    (&_S329)->ior = ior_0;
    return _S329;
}

__device__ __forceinline__ CoatFrame coatFrame(BSDFMaterial material_4, float3  n_4)
{
    CoatFrame _S330 = CoatFrame_x24init_0(make_float3 (0.0f), 0.0f, 0.0f);
    bool _S331 = (material_4.coat) > 0.0f;
    CoatFrame frame_1;
    if(_S331)
    {
        float3  _S332 = material_4.coat_normal;
        bool _S333 = (dot_0(_S332, _S332)) > 0.0f;
        float3  n_c_0;
        if(_S333)
        {
            float3  _S334 = material_4.coat_normal;
            float3  _S335 = ((((_S334)) * make_float3(rnorm3df(((_S334)).x, ((_S334)).y, ((_S334)).z))));
            n_c_0 = _S335;
        }
        else
        {
            n_c_0 = n_4;
        }
        float _S336 = sign_0(dot_0(n_c_0, n_4));
        float _S337 = material_4.coat_roughness;
        CoatFrame _S338 = CoatFrame_x24init_0(n_c_0 * make_float3 (_S336), _S337 * _S337, (F32_max((material_4.coat_ior), (1.00999999046325684f))));
        frame_1 = _S338;
    }
    else
    {
        frame_1 = _S330;
    }
    return frame_1;
}

__device__ __forceinline__ float3  coatHalf(float3  v_7, CoatFrame coat_frame_0, uint random_state_4)
{
    bool _S339 = !((dot_0(coat_frame_0.normal, v_7)) > 0.0f);
    if(_S339)
    {
        return make_float3 (0.0f);
    }
    uint state_2 = random_state_4;
    float3  _S340 = sampleHalfVector(v_7, coat_frame_0.normal, coat_frame_0.alpha, AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f)), &state_2, 1U);
    return _S340;
}

static __device__ Facets Facets_x24init_0(float3  h_0, float3  coat_h_0)
{
    Facets _S341;
    (&_S341)->h = h_0;
    (&_S341)->coat_h = coat_h_0;
    return _S341;
}

__device__ __forceinline__ Facets drawFacets(float3  in_dir_0, float3  n_5, BSDFMaterial material_5, uint random_state_5)
{
    float3  _S342 = negate_0(in_dir_0);
    float _S343 = sign_0(dot_0(n_5, _S342));
    float3  _S344 = n_5 * make_float3 (_S343);
    uint state_3 = random_state_5;
    float _S345 = material_5.roughness;
    float _S346 = _S345 * _S345;
    AnisotropicFrame _S347 = anisotropicFrame(material_5, _S344);
    float3  _S348 = sampleHalfVector(_S342, _S344, _S346, _S347, &state_3, 0U);
    CoatFrame _S349 = coatFrame(material_5, _S344);
    float3  _S350 = coatHalf(_S342, _S349, random_state_5);
    return Facets_x24init_0(_S348, _S350);
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S351;
    (&_S351)->on = on_0;
    (&_S351)->albedo = albedo_0;
    return _S351;
}

__device__ float rgb_to_greyscale(float3  rgb_1)
{
    return dot_0(rgb_1, make_float3 (0.29899999499320984f, 0.58700001239776611f, 0.11400000005960464f));
}

__device__ static const FixedArray<float, 576>  VELVET_ALBEDO_0 = { {
    1.03603994846343994f, 1.04969000816345215f, 1.02470004558563232f, 1.01461005210876465f, 1.00961005687713623f, 1.00680005550384521f, 1.0050499439239502f, 1.00390005111694336f, 1.00312995910644531f, 1.00258004665374756f, 1.00213003158569336f, 1.0017399787902832f, 1.00138998031616211f, 1.00112998485565186f, 1.00097000598907471f, 1.00092995166778564f, 1.00098001956939697f, 1.00108003616333008f, 1.0011899471282959f, 1.00127995014190674f, 1.0013200044631958f, 1.00134003162384033f, 1.00133001804351807f, 1.00130999088287354f, 0.90734100341796875f, 0.98275798559188843f, 0.98386698961257935f, 0.98714500665664673f, 0.98988902568817139f, 0.99194902181625366f, 0.99348098039627075f, 0.99463999271392822f, 0.99551397562026978f, 0.99620199203491211f, 0.99678301811218262f, 0.99725902080535889f, 0.99762099981307983f, 0.99788099527359009f, 0.99806898832321167f, 0.99822998046875f, 0.9984009861946106f, 0.99860197305679321f, 0.99882900714874268f, 0.99905097484588623f, 0.99924802780151367f, 0.99941599369049072f, 0.99955397844314575f, 0.99966597557067871f, 0.47049999237060547f, 0.72047901153564453f, 0.82541298866271973f, 0.88024801015853882f, 0.91317099332809448f, 0.93422400951385498f, 0.94845300912857056f, 0.9585450291633606f, 0.96597200632095337f, 0.97161900997161865f, 0.97599798440933228f, 0.97946298122406006f, 0.98225301504135132f, 0.98453700542449951f, 0.98643702268600464f, 0.98803901672363281f, 0.98940402269363403f, 0.99057799577713013f, 0.99159497022628784f, 0.9924740195274353f, 0.99323201179504395f, 0.99394601583480835f, 0.9946179986000061f, 0.99514299631118774f, 0.10339099913835526f, 0.37652701139450073f, 0.58990597724914551f, 0.7168310284614563f, 0.79374098777770996f, 0.8438420295715332f, 0.87787497043609619f, 0.90189200639724731f, 0.919514000415802f, 0.93284100294113159f, 0.94317400455474854f, 0.95135498046875f, 0.95794999599456787f, 0.9633520245552063f, 0.96783697605133057f, 0.97160798311233521f, 0.97481298446655273f, 0.97755998373031616f, 0.97992998361587524f, 0.98198497295379639f, 0.98377299308776855f, 0.98532998561859131f, 0.98668897151947021f, 0.98788100481033325f, 0.00549574987962842f, 0.12130799889564514f, 0.33038300275802612f, 0.50957399606704712f, 0.63582301139831543f, 0.72130399942398071f, 0.78063100576400757f, 0.82337701320648193f, 0.85500001907348633f, 0.87895798683166504f, 0.89755398035049438f, 0.91228801012039185f, 0.92417001724243164f, 0.93390399217605591f, 0.94199001789093018f, 0.94878798723220825f, 0.95456397533416748f, 0.95951497554779053f, 0.96378600597381592f, 0.96749001741409302f, 0.97071200609207153f, 0.97352099418640137f, 0.97597402334213257f, 0.97811698913574219f, 0.00006616840255447f, 0.01978570036590099f, 0.13480900228023529f, 0.30441498756408691f, 0.4568449854850769f, 0.57461702823638916f, 0.66137099266052246f, 0.72547799348831177f, 0.77361601591110229f, 0.81061500310897827f, 0.83951497077941895f, 0.86248302459716797f, 0.88104599714279175f, 0.89627498388290405f, 0.90893799066543579f, 0.91959297657012939f, 0.92865198850631714f, 0.93641901016235352f, 0.94312202930450439f, 0.94893598556518555f, 0.95399397611618042f, 0.95840400457382202f, 0.96225601434707642f, 0.96562099456787109f, 6.08604011631541653e-08f, 0.00167625001631677f, 0.03686590120196342f, 0.14405199885368347f, 0.28643798828125f, 0.41852200031280518f, 0.5268089771270752f, 0.61179697513580322f, 0.67761099338531494f, 0.72897201776504517f, 0.76956802606582642f, 0.80211901664733887f, 0.82861298322677612f, 0.85041999816894531f, 0.86859399080276489f, 0.88391202688217163f, 0.89695101976394653f, 0.90814197063446045f, 0.91780698299407959f, 0.9261929988861084f, 0.933493971824646f, 0.93986201286315918f, 0.94542300701141357f, 0.95028501749038696f, 1.25722999719246609e-12f, 0.00005344190140022f, 0.00689807021990418f, 0.05298750102519989f, 0.15135200321674347f, 0.27379500865936279f, 0.38978201150894165f, 0.48924699425697327f, 0.57068902254104614f, 0.6363450288772583f, 0.68930798768997192f, 0.73230600357055664f, 0.7675589919090271f, 0.79679697751998901f, 0.82128000259399414f, 0.84197902679443359f, 0.85963702201843262f, 0.87481701374053955f, 0.88794499635696411f, 0.89934700727462769f, 0.90928000211715698f, 0.91794902086257935f, 0.92552399635314941f, 0.93214702606201172f, 1.32430000482605838e-19f, 4.34398998550022952e-07f, 0.00078319699969143f, 0.01505979988723993f, 0.06700140237808228f, 0.15685500204563141f, 0.26414799690246582f, 0.36752399802207947f, 0.45892399549484253f, 0.53633898496627808f, 0.60086798667907715f, 0.65432101488113403f, 0.69876497983932495f, 0.73594701290130615f, 0.76730400323867798f, 0.79397499561309814f, 0.8168100118637085f, 0.83649301528930664f, 0.85354900360107422f, 0.86838698387145996f, 0.88132798671722412f, 0.89263200759887695f, 0.90251702070236206f, 0.91116297245025635f, 1.21214998864702984e-29f, 5.61858004566317959e-10f, 0.00004580340100802f, 0.00315008009783924f, 0.02455909922719002f, 0.07877019792795181f, 0.16104799509048462f, 0.25635600090026855f, 0.34949898719787598f, 0.43382999300956726f, 0.50729697942733765f, 0.57010501623153687f, 0.62341398000717163f, 0.66865599155426025f, 0.70718997716903687f, 0.74018502235412598f, 0.76862901449203491f, 0.79324597120285034f, 0.8146439790725708f, 0.83329999446868896f, 0.84960097074508667f, 0.86386102437973022f, 0.87634098529815674f, 0.88726699352264404f, 1.17709071003284634e-43f, 6.58941014274917747e-14f, 1.12094994619837962e-06f, 0.00044787500519305f, 0.00728174997493625f, 0.03418119996786118f, 0.08846849948167801f, 0.16411800682544708f, 0.24980400502681732f, 0.33453500270843506f, 0.41271701455116272f, 0.48244500160217285f, 0.54331201314926147f, 0.59608602523803711f, 0.64167797565460205f, 0.68114197254180908f, 0.71539402008056641f, 0.7452319860458374f, 0.77129900455474854f, 0.79410398006439209f, 0.81407999992370605f, 0.83158797025680542f, 0.846934974193573f, 0.86038398742675781f, 0.0f, 3.5722200588590534e-19f, 8.93677043478646738e-09f, 0.00003873859895975f, 0.00167270004749298f, 0.01264849957078695f, 0.04320650175213814f, 0.09630840271711349f, 0.16610400378704071f, 0.24392600357532501f, 0.32165700197219849f, 0.394569993019104f, 0.46081000566482544f, 0.51976299285888672f, 0.57175701856613159f, 0.61742901802062988f, 0.65750598907470703f, 0.69269400835037231f, 0.72362500429153442f, 0.75082802772521973f, 0.77473902702331543f, 0.79575198888778687f, 0.81420797109603882f, 0.83040601015090942f, 0.0f, 3.95292991891679393e-26f, 1.71184993263961971e-11f, 1.77651998001238098e-06f, 0.0002783710078802f, 0.00388711993582547f, 0.01858510076999664f, 0.05124599859118462f, 0.10246899724006653f, 0.16709500551223755f, 0.23837999999523163f, 0.31022000312805176f, 0.37857699394226074f, 0.44168499112129211f, 0.4988040030002594f, 0.54993897676467896f, 0.59550100564956665f, 0.63594001531600952f, 0.67177599668502808f, 0.70349597930908203f, 0.73152798414230347f, 0.75625097751617432f, 0.77802300453186035f, 0.79716801643371582f, 0.0f, 3.2483199352805935e-35f, 5.40527002565222188e-15f, 3.64182994871953269e-08f, 0.00003074659980484f, 0.00094859098317102f, 0.00691073015332222f, 0.02452139928936958f, 0.05809320136904716f, 0.10707399994134903f, 0.16711099445819855f, 0.23287899792194366f, 0.29971298575401306f, 0.36412099003791809f, 0.42443698644638062f, 0.47984799742698669f, 0.53011900186538696f, 0.57539498805999756f, 0.61597698926925659f, 0.65218400955200195f, 0.6844019889831543f, 0.71295899152755737f, 0.73819798231124878f, 0.7604449987411499f, 0.0f, 0.0f, 1.7447100275121598e-19f, 2.68698008287771017e-10f, 2.01520992959558498e-06f, 0.00017266000213567f, 0.00214895000681281f, 0.01039279997348785f, 0.03002390079200268f, 0.06362999975681305f, 0.11018999665975571f, 0.16611799597740173f, 0.22714599967002869f, 0.2896830141544342f, 0.35065999627113342f, 0.40850698947906494f, 0.46232399344444275f, 0.51169002056121826f, 0.55654400587081909f, 0.59701400995254517f, 0.63333100080490112f, 0.66571998596191406f, 0.69448697566986084f, 0.71991300582885742f, 0.0f, 0.0f, 3.08185990824019565e-25f, 5.37352009676722586e-13f, 6.76860025805581245e-08f, 0.00002156710070267f, 0.00053187098819762f, 0.00379640003666282f, 0.01394980028271675f, 0.03477099910378456f, 0.06777119636535645f, 0.11182600259780884f, 0.16402900218963623f, 0.22092700004577637f, 0.27971801161766052f, 0.33767500519752502f, 0.3932889997959137f, 0.44556498527526855f, 0.493927001953125f, 0.53815799951553345f, 0.57827800512313843f, 0.61434602737426758f, 0.64652997255325317f, 0.67506802082061768f, 0.0f, 0.0f, 1.27565998769738086e-32f, 1.98236004320260421e-16f, 9.54645029693779179e-10f, 1.650769945626962e-06f, 0.00009778440289665f, 0.00114505004603416f, 0.00568277994170785f, 0.01722680032253265f, 0.03851649910211563f, 0.0704336017370224f, 0.11193899810314178f, 0.16071000695228577f, 0.21397699415683746f, 0.2693760097026825f, 0.32457900047302246f, 0.37806499004364014f, 0.42872300744056702f, 0.4758630096912384f, 0.51915699243545532f, 0.55846899747848511f, 0.59376901388168335f, 0.62519502639770508f, 0.0f, 0.0f, 3.7106383335321156e-42f, 7.81385018096993734e-21f, 4.26179013954253172e-12f, 6.59224994592477742e-08f, 0.00001210350001202f, 0.00026765500660986f, 0.00194808002561331f, 0.00754345022141933f, 0.01991299912333488f, 0.04105570167303085f, 0.0715148001909256f, 0.11042399704456329f, 0.15595099329948425f, 0.20584699511528015f, 0.25806799530982971f, 0.31055599451065063f, 0.36178100109100342f, 0.41049200296401978f, 0.45592901110649109f, 0.49765899777412415f, 0.53551197052001953f, 0.56948697566986084f, 0.0f, 0.0f, 0.0f, 1.4501699354155858e-26f, 3.9408500097373126e-15f, 1.07906994450956972e-09f, 8.70304006639344152e-07f, 0.0000440725016233f, 0.0005269440007396f, 0.00279516004957259f, 0.00910075008869171f, 0.02173379994928837f, 0.04219720140099525f, 0.07087449729442596f, 0.10709299892187119f, 0.14939899742603302f, 0.19591200351715088f, 0.24481700360774994f, 0.29424700140953064f, 0.34261700510978699f, 0.38869300484657288f, 0.43174698948860168f, 0.47139298915863037f, 0.50751799345016479f, 0.0f, 0.0f, 0.0f, 3.37722993781223165e-34f, 3.80885988849822355e-19f, 4.90656994200922014e-12f, 2.86603007992880521e-08f, 4.38328015661682002e-06f, 0.00010134100011783f, 0.00081476598279551f, 0.00349242007359862f, 0.01008209958672523f, 0.02243220061063766f, 0.04172819852828979f, 0.06827779859304428f, 0.10154099762439728f, 0.14030000567436218f, 0.18292999267578125f, 0.22785000503063202f, 0.27340999245643616f, 0.31820300221443176f, 0.36118099093437195f, 0.40175101161003113f, 0.43962100148200989f, 0.0f, 0.0f, 0.0f, 9.8090892502737195e-45f, 1.13511000171572082e-24f, 3.09601003078345365e-15f, 2.82900008974351636e-10f, 2.00208006617685896e-07f, 0.00001151220021711f, 0.00016400900494773f, 0.00102415005676448f, 0.00382522004656494f, 0.01021770015358925f, 0.02173330076038837f, 0.03936100006103516f, 0.06336659938097f, 0.09330789744853973f, 0.12818600237369537f, 0.16668100655078888f, 0.20739200711250305f, 0.24903899431228638f, 0.29063498973846436f, 0.33134400844573975f, 0.37064099311828613f, 0.0f, 0.0f, 0.0f, 0.0f, 8.14998004479130106e-33f, 6.36954985683458947e-20f, 3.45817992297714483e-13f, 2.37365993527305363e-09f, 5.25424979969102424e-07f, 0.00001739979961712f, 0.00018874299712479f, 0.00102673994842917f, 0.00357491988688707f, 0.00922095961868763f, 0.01929700002074242f, 0.03473329916596413f, 0.05588230118155479f, 0.08250939846038818f, 0.1139099970459938f, 0.14910100400447845f, 0.18701300024986267f, 0.22664099931716919f, 0.26713100075721741f, 0.3078019917011261f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 7.3832999238063224e-28f, 4.4141699295504271e-18f, 1.48473995684877957e-12f, 3.29401994569877843e-09f, 4.59630996374471579e-07f, 0.00001273939960811f, 0.00013086199760437f, 0.00071139499777928f, 0.00253174011595547f, 0.00673073995858431f, 0.01454710029065609f, 0.02702569961547852f, 0.04481859877705574f, 0.06811539828777313f, 0.09668000042438507f, 0.12994599342346191f, 0.1671299934387207f, 0.2073339968919754f, 0.24963200092315674f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 3.35172992357784324e-37f, 1.16603995591046571e-24f, 3.39939997419364372e-17f, 1.64230001126197678e-12f, 1.9398800343850553e-09f, 2.402420022917795e-07f, 7.1422400651499629e-06f, 0.00008337580220541f, 0.0005176099948585f, 0.00207298994064331f, 0.00607771007344127f, 0.01419879961758852f, 0.0280108992010355f, 0.04858930036425591f, 0.07628270238637924f, 0.11069700121879578f, 0.15084299445152283f, 0.19536399841308594f
} };
__device__ static const FixedArray<float, 576>  SHEEN_ALBEDO_0 = { {
    0.62089997529983521f, 0.49450001120567322f, 0.38080000877380371f, 0.28439998626708984f, 0.20010000467300415f, 0.1257999986410141f, 0.05990000069141388f, 0.00109999999403954f, -0.05160000175237656f, -0.09889999777078629f, -0.14159999787807465f, -0.18009999394416809f, -0.2151000052690506f, -0.24690000712871552f, -0.27590000629425049f, -0.30230000615119934f, -0.32649999856948853f, -0.34860000014305115f, -0.36890000104904175f, -0.38760000467300415f, -0.40479999780654907f, -0.42070001363754272f, -0.43439999222755432f, -0.44929999113082886f, 0.59240001440048218f, 0.47049999237060547f, 0.35899999737739563f, 0.26440000534057617f, 0.18150000274181366f, 0.10830000042915344f, 0.04329999908804893f, -0.01470000017434359f, -0.066600002348423f, -0.11339999735355377f, -0.15549999475479126f, -0.19370000064373016f, -0.22820000350475311f, -0.25970000028610229f, -0.28830000758171082f, -0.31450000405311584f, -0.33840000629425049f, -0.36039999127388f, -0.38049998879432678f, -0.39899998903274536f, -0.41609999537467957f, -0.43180000782012939f, -0.44539999961853027f, -0.46070000529289246f, 0.5228000283241272f, 0.40599998831748962f, 0.30259999632835388f, 0.21250000596046448f, 0.13330000638961792f, 0.06319999694824219f, 0.00069999997504056f, -0.05510000139474869f, -0.10520000010728836f, -0.15039999783039093f, -0.19120000302791595f, -0.2281000018119812f, -0.26170000433921814f, -0.2921999990940094f, -0.31999999284744263f, -0.34549999237060547f, -0.36869999766349792f, -0.39010000228881836f, -0.40970000624656677f, -0.42770001292228699f, -0.44440001249313354f, -0.45969998836517334f, -0.47389999032020569f, -0.48800000548362732f, 0.43569999933242798f, 0.32769998908042908f, 0.23160000145435333f, 0.14730000495910645f, 0.07280000299215317f, 0.00659999996423721f, -0.05260000005364418f, -0.10559999942779541f, -0.1534000039100647f, -0.19650000333786011f, -0.23549999296665192f, -0.27090001106262207f, -0.30309998989105225f, -0.33239999413490295f, -0.35920000076293945f, -0.38359999656677246f, -0.40599998831748962f, -0.42660000920295715f, -0.44549998641014099f, -0.46290001273155212f, -0.47900000214576721f, -0.49380001425743103f, -0.50749999284744263f, -0.52090001106262207f, 0.33129999041557312f, 0.23459999263286591f, 0.14740000665187836f, 0.07010000199079514f, 0.00139999995008111f, -0.0601000003516674f, -0.11519999802112579f, -0.16490000486373901f, -0.20970000326633453f, -0.25029999017715454f, -0.28720000386238098f, -0.3206000030040741f, -0.35109999775886536f, -0.37900000810623169f, -0.40439999103546143f, -0.42770001292228699f, -0.44900000095367432f, -0.46869999170303345f, -0.48669999837875366f, -0.5033000111579895f, -0.5187000036239624f, -0.53289997577667236f, -0.54600000381469727f, -0.55860000848770142f, 0.21109999716281891f, 0.12790000438690186f, 0.0511000007390976f, -0.01769999973475933f, -0.07970000058412552f, -0.13549999892711639f, -0.18600000441074371f, -0.23160000145435333f, -0.27300000190734863f, -0.31069999933242798f, -0.34490001201629639f, -0.37619999051094055f, -0.40470001101493835f, -0.43070000410079956f, -0.4546000063419342f, -0.476500004529953f, -0.49660000205039978f, -0.51510000228881836f, -0.53210002183914185f, -0.54780000448226929f, -0.56230002641677856f, -0.57580000162124634f, -0.58819997310638428f, -0.60009998083114624f, 0.0754999965429306f, 0.00800000037997961f, -0.05649999901652336f, -0.11569999903440475f, -0.16979999840259552f, -0.21920000016689301f, -0.26420000195503235f, -0.3052000105381012f, -0.34270000457763672f, -0.37689998745918274f, -0.40819999575614929f, -0.43680000305175781f, -0.46299999952316284f, -0.48710000514984131f, -0.50910001993179321f, -0.52939999103546143f, -0.54809999465942383f, -0.56529998779296875f, -0.5810999870300293f, -0.59570002555847168f, -0.60930001735687256f, -0.6218000054359436f, -0.63340002298355103f, -0.6445000171661377f, -0.07569999992847443f, -0.12489999830722809f, -0.17569999396800995f, -0.22380000352859497f, -0.26890000700950623f, -0.3107999861240387f, -0.34959998726844788f, -0.38539999723434448f, -0.41839998960494995f, -0.44870001077651978f, -0.47659999132156372f, -0.50230002403259277f, -0.52590000629425049f, -0.54759997129440308f, -0.56760001182556152f, -0.58600002527236938f, -0.6029999852180481f, -0.61870002746582031f, -0.63330000638961792f, -0.64670002460479736f, -0.6590999960899353f, -0.67059999704360962f, -0.68129998445510864f, -0.69160002470016479f, -0.24320000410079956f, -0.27120000123977661f, -0.30640000104904175f, -0.34209999442100525f, -0.37700000405311584f, -0.41060000658035278f, -0.44229999184608459f, -0.47220000624656677f, -0.50010001659393311f, -0.52600002288818359f, -0.55010002851486206f, -0.57239997386932373f, -0.59310001134872437f, -0.61220002174377441f, -0.62989997863769531f, -0.64620000123977661f, -0.66140002012252808f, -0.6754000186920166f, -0.68839997053146362f, -0.70039999485015869f, -0.71160000562667847f, -0.72200000286102295f, -0.73159998655319214f, -0.74089998006820679f, -0.42809998989105225f, -0.43149998784065247f, -0.44920000433921814f, -0.47099998593330383f, -0.49459999799728394f, -0.51880002021789551f, -0.54269999265670776f, -0.5658000111579895f, -0.58799999952316284f, -0.60900002717971802f, -0.62870001792907715f, -0.64730000495910645f, -0.6646999716758728f, -0.68080002069473267f, -0.69590002298355103f, -0.70999997854232788f, -0.72299998998641968f, -0.73509997129440308f, -0.74639999866485596f, -0.75690001249313354f, -0.76670002937316895f, -0.77579998970031738f, -0.78430002927780151f, -0.79250001907348633f, -0.63230001926422119f, -0.60759997367858887f, -0.60519999265670776f, -0.61119997501373291f, -0.62209999561309814f, -0.63580000400543213f, -0.65090000629425049f, -0.66659998893737793f, -0.68239998817443848f, -0.69789999723434448f, -0.71289998292922974f, -0.7271999716758728f, -0.74089998006820679f, -0.75379997491836548f, -0.76590001583099365f, -0.77740001678466797f, -0.78810000419616699f, -0.79809999465942383f, -0.80750000476837158f, -0.81629997491836548f, -0.82450002431869507f, -0.83209997415542603f, -0.83929997682571411f, -0.84630000591278076f, -0.85790002346038818f, -0.80119997262954712f, -0.77600002288818359f, -0.76410001516342163f, -0.76059997081756592f, -0.76239997148513794f, -0.76770001649856567f, -0.7750999927520752f, -0.78380000591278076f, -0.79309999942779541f, -0.80279999971389771f, -0.8125f, -0.82200002670288086f, -0.8312000036239624f, -0.8400999903678894f, -0.84859997034072876f, -0.85670000314712524f, -0.86440002918243408f, -0.8716999888420105f, -0.87849998474121094f, -0.88499999046325684f, -0.89099997282028198f, -0.89670002460479736f, -0.90240001678466797f, -1.10769999027252197f, -1.01429998874664307f, -0.96329998970031738f, -0.93110001087188721f, -0.91140002012252808f, -0.89990001916885376f, -0.89410001039505005f, -0.89219999313354492f, -0.89289999008178711f, -0.89539998769760132f, -0.89910000562667847f, -0.9035000205039978f, -0.90850001573562622f, -0.91360002756118774f, -0.9189000129699707f, -0.92419999837875366f, -0.92940002679824829f, -0.93440002202987671f, -0.93930000066757202f, -0.9440000057220459f, -0.94849997758865356f, -0.95270001888275146f, -0.95679998397827148f, -0.96100002527236938f, -1.38499999046325684f, -1.24950003623962402f, -1.16919994354248047f, -1.11409997940063477f, -1.07599997520446777f, -1.0494999885559082f, -1.03129994869232178f, -1.01880002021789551f, -1.01059997081756592f, -1.00539994239807129f, -1.00240004062652588f, -1.00109994411468506f, -1.0009000301361084f, -1.00150001049041748f, -1.00279998779296875f, -1.00440001487731934f, -1.00639998912811279f, -1.00849997997283936f, -1.01069998741149902f, -1.0130000114440918f, -1.01530003547668457f, -1.01750004291534424f, -1.01979994773864746f, -1.02230000495910645f, -1.69420003890991211f, -1.51020002365112305f, -1.39649999141693115f, -1.31540000438690186f, -1.2565000057220459f, -1.21309995651245117f, -1.18079996109008789f, -1.15649998188018799f, -1.13820004463195801f, -1.12440001964569092f, -1.11389994621276855f, -1.10599994659423828f, -1.10010004043579102f, -1.09560000896453857f, -1.09230005741119385f, -1.09000003337860107f, -1.08829998970031738f, -1.08710002899169922f, -1.08640003204345703f, -1.08599996566772461f, -1.08580005168914795f, -1.08580005168914795f, -1.08599996566772461f, -1.0866999626159668f, -2.04089999198913574f, -1.80079996585845947f, -1.64869999885559082f, -1.53789997100830078f, -1.45539999008178711f, -1.392799973487854f, -1.34459996223449707f, -1.30700004100799561f, -1.27730000019073486f, -1.25380003452301025f, -1.23489999771118164f, -1.21959996223449707f, -1.20720005035400391f, -1.19700002670288086f, -1.18859994411468506f, -1.18169999122619629f, -1.17589998245239258f, -1.17100000381469727f, -1.16690003871917725f, -1.16349995136260986f, -1.16059994697570801f, -1.15810000896453857f, -1.15600001811981201f, -1.15470004081726074f, -2.43269991874694824f, -2.12700009346008301f, -1.93060004711151123f, -1.78569996356964111f, -1.67610001564025879f, -1.59159994125366211f, -1.52530002593994141f, -1.47249996662139893f, -1.4299999475479126f, -1.39540004730224609f, -1.36689996719360352f, -1.3432999849319458f, -1.32350003719329834f, -1.30680000782012939f, -1.29270005226135254f, -1.28059995174407959f, -1.27009999752044678f, -1.26110005378723145f, -1.25329995155334473f, -1.24639999866485596f, -1.24039995670318604f, -1.23500001430511475f, -1.23029994964599609f, -1.22669994831085205f, -2.87989997863769531f, -2.49659991264343262f, -2.24860000610351562f, -2.06410002708435059f, -1.92330002784729004f, -1.8135000467300415f, -1.72640001773834229f, -1.65620005130767822f, -1.59899997711181641f, -1.55169999599456787f, -1.51230001449584961f, -1.47909998893737793f, -1.45099997520446777f, -1.42690002918243408f, -1.40610003471374512f, -1.3881000280380249f, -1.37240004539489746f, -1.35860002040863037f, -1.34640002250671387f, -1.33570003509521484f, -1.32609999179840088f, -1.31749999523162842f, -1.30980002880096436f, -1.30359995365142822f, -3.39750003814697266f, -2.92090010643005371f, -2.6119999885559082f, -2.38100004196166992f, -2.20359992980957031f, -2.0643000602722168f, -1.95290005207061768f, -1.86249995231628418f, -1.7882000207901001f, -1.72619998455047607f, -1.67410004138946533f, -1.62989997863769531f, -1.59200000762939453f, -1.55929994583129883f, -1.53090000152587891f, -1.50610005855560303f, -1.48430001735687256f, -1.46500003337860107f, -1.44790005683898926f, -1.43260002136230469f, -1.4189000129699707f, -1.40649998188018799f, -1.39540004730224609f, -1.38629996776580811f, -4.00810003280639648f, -3.41639995574951172f, -3.03419995307922363f, -2.74749994277954102f, -2.52649998664855957f, -2.35209989547729492f, -2.21210002899169922f, -2.09780001640319824f, -2.00309991836547852f, -1.92390000820159912f, -1.85679996013641357f, -1.7994999885559082f, -1.75020003318786621f, -1.70739996433258057f, -1.66999995708465576f, -1.6371999979019165f, -1.60819995403289795f, -1.58239996433258057f, -1.55949997901916504f, -1.53890001773834229f, -1.52040004730224609f, -1.50370001792907715f, -1.48860001564025879f, -1.47609996795654297f, -4.7491002082824707f, -4.00920009613037109f, -3.53640007972717285f, -3.18140006065368652f, -2.90700006484985352f, -2.69000005722045898f, -2.5150001049041748f, -2.37150001525878906f, -2.25230002403259277f, -2.15199995040893555f, -2.06680011749267578f, -1.99370002746582031f, -1.93060004711151123f, -1.87559998035430908f, -1.82739996910095215f, -1.78489995002746582f, -1.74730002880096436f, -1.71379995346069336f, -1.68389999866485596f, -1.65699994564056396f, -1.63279998302459717f, -1.6109999418258667f, -1.59109997749328613f, -1.5746999979019165f, -5.68760013580322266f, -4.74030017852783203f, -4.15259981155395508f, -3.71110010147094727f, -3.36949992179870605f, -3.09859991073608398f, -2.87960004806518555f, -2.69939994812011719f, -2.54920005798339844f, -2.42239999771118164f, -2.31439995765686035f, -2.22140002250671387f, -2.1408998966217041f, -2.07069993019104004f, -2.00900006294250488f, -1.95459997653961182f, -1.90629994869232178f, -1.86329996585845947f, -1.82480001449584961f, -1.79030001163482666f, -1.75919997692108154f, -1.73099994659423828f, -1.70550000667572021f, -1.68429994583129883f, -6.68940019607543945f, -5.34350013732910156f, -4.86259984970092773f, -4.34409999847412109f, -3.93390011787414551f, -3.60269999504089355f, -3.33100008964538574f, -3.10509991645812988f, -2.91510009765625f, -2.75390005111694336f, -2.61590003967285156f, -2.49690008163452148f, -2.3935999870300293f, -2.30340003967285156f, -2.22420001029968262f, -2.15440011024475098f, -2.09240007400512695f, -2.03730010986328125f, -1.98800003528594971f, -1.94369995594024658f, -1.90390002727508545f, -1.86790001392364502f, -1.83480000495910645f, -1.8078000545501709f, -9.69550037384033203f, -7.62489986419677734f, -6.61070013046264648f, -5.72329998016357422f, -5.04829978942871094f, -4.52129983901977539f, -4.10120010375976562f, -3.76049995422363281f, -3.48009991645812988f, -3.24640011787414551f, -3.04959988594055176f, -2.88229990005493164f, -2.738800048828125f, -2.61479997634887695f, -2.50699996948242188f, -2.41269993782043457f, -2.32960009574890137f, -2.25620007514953613f, -2.19090008735656738f, -2.13269996643066406f, -2.08049988746643066f, -2.03349995613098145f, -1.99049997329711914f, -1.95369994640350342f
} };
__device__ __forceinline__ SheenProfile sheenProfile(float3  v_8, float3  n_i_2, BSDFMaterial material_6)
{
    SheenProfile _S352 = SheenProfile_x24init_0(false, 0.0f);
    float _S353 = rgb_to_greyscale(material_6.sheen);
    bool _S354 = _S353 > 0.0f;
    SheenProfile profile_0;
    if(_S354)
    {
        float _S355 = clamp_0((F32_sqrt(((F32_max((dot_0(n_i_2, v_8)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S356 = (U32_min((uint(_S355)), (22U)));
        float _S357 = (F32_sqrt((0.05000000074505806f)));
        float _S358 = (F32_sqrt((0.00999999977648258f)));
        bool _S359 = (material_6.velvet) > 0.0f;
        float _S360 = _slang_select(_S359, _S358,_S357);
        float _S361 = (clamp_0((F32_sqrt(((F32_max((material_6.sheen_roughness), (0.0f)))))), _S360, 1.0f) - _S360) / (1.0f - _S360) * 23.0f;
        uint _S362 = (U32_min((uint(_S361)), (22U)));
        uint _S363 = _S356 * 24U + _S362;
        float _S364 = _S355 - float(_S356);
        float _S365 = _S361 - float(_S362);
        if(_S359)
        {
            uint _S366 = _S363 + 24U;
            float _S367 = VELVET_ALBEDO_0[_S363] + (VELVET_ALBEDO_0[_S366] - VELVET_ALBEDO_0[_S363]) * _S364;
            uint _S368 = _S363 + 1U;
            float _S369 = VELVET_ALBEDO_0[_S368] + (VELVET_ALBEDO_0[_S366 + 1U] - VELVET_ALBEDO_0[_S368]) * _S364;
            SheenProfile _S370 = SheenProfile_x24init_0(true, _S367 + (_S369 - _S367) * _S365);
            profile_0 = _S370;
        }
        else
        {
            uint _S371 = _S363 + 24U;
            float _S372 = SHEEN_ALBEDO_0[_S363] + (SHEEN_ALBEDO_0[_S371] - SHEEN_ALBEDO_0[_S363]) * _S364;
            uint _S373 = _S363 + 1U;
            float _S374 = SHEEN_ALBEDO_0[_S373] + (SHEEN_ALBEDO_0[_S371 + 1U] - SHEEN_ALBEDO_0[_S373]) * _S364;
            SheenProfile _S375 = SheenProfile_x24init_0(true, (F32_exp((_S372 + (_S374 - _S372) * _S365))));
            profile_0 = _S375;
        }
    }
    else
    {
        profile_0 = _S352;
    }
    return profile_0;
}

static __device__ float3  max_0(float3  x_12, float3  y_3)
{
    float3  result_2;
    int i_4 = int(0);
    for(;;)
    {
        if(i_4 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_2, i_4) = (F32_max((_slang_vector_get_element(x_12, i_4)), (_slang_vector_get_element(y_3, i_4))));
        i_4 = i_4 + int(1);
    }
    return result_2;
}

static __device__ float3  min_1(float3  x_13, float3  y_4)
{
    float3  result_3;
    int i_5 = int(0);
    for(;;)
    {
        if(i_5 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_3, i_5) = (F32_min((_slang_vector_get_element(x_13, i_5)), (_slang_vector_get_element(y_4, i_5))));
        i_5 = i_5 + int(1);
    }
    return result_3;
}

static __device__ float3  clamp_1(float3  x_14, float3  minBound_1, float3  maxBound_1)
{
    return min_1(max_0(x_14, minBound_1), maxBound_1);
}

static __device__ float3  mix_0(float3  e1_0, float3  e2_0, float e3_0)
{
    return e1_0 * make_float3 (1.0f - e3_0) + e2_0 * make_float3 (e3_0);
}

__device__ __forceinline__ float3  coatSeries(CoatFrame coat_frame_1, BSDFMaterial material_7)
{
    float3  _S376 = make_float3 (0.0f);
    bool _S377 = (coat_frame_1.ior) > 0.0f;
    float3  series_0;
    if(_S377)
    {
        float _S378 = coat_frame_1.ior * coat_frame_1.ior;
        float _S379 = _S378 * _S378;
        float _S380 = coat_frame_1.ior - 1.0f;
        float _S381 = coat_frame_1.ior + 1.0f;
        float _S382 = _S378 - 1.0f;
        float _S383 = _S378 + 1.0f;
        float _S384 = _S379 - 1.0f;
        float _S385 = _S383 * _S384;
        float _S386 = 0.5f + _S380 * (3.0f * coat_frame_1.ior + 1.0f) / (6.0f * _S381 * _S381) + _S378 * _S382 * _S382 / (_S383 * _S383 * _S383) * (F32_log((_S380 / _S381))) - 2.0f * _S378 * coat_frame_1.ior * (_S378 + 2.0f * coat_frame_1.ior - 1.0f) / _S385 + 8.0f * _S379 * (_S379 + 1.0f) / (_S385 * _S384) * (F32_log((coat_frame_1.ior)));
        float _S387 = 1.0f - (1.0f - _S386) / _S378;
        float3  _S388 = make_float3 (1.0f) - material_7.albedo;
        float3  _S389 = clamp_1(material_7.albedo + _S388 / make_float3 (21.0f) - (make_float3 (1.0f) - material_7.specular_tint) * (material_7.albedo + _S388 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S376, make_float3 (1.0f));
        float3  _S390 = mix_0(material_7.albedo, _S389, material_7.metallic);
        float3  _S391 = material_7.coat_tint;
        float3  _S392 = _S391 * _S391 * make_float3 (1.0f - _S387) / (make_float3 (1.0f) - _S390 * make_float3 (_S387));
        series_0 = _S392;
    }
    else
    {
        series_0 = _S376;
    }
    return series_0;
}

__device__ __forceinline__ float3  reflectedHalf(float3  in_dir_1, float3  out_dir_0)
{
    float3  _S393 = negate_0(in_dir_1);
    float3  _S394 = _S393 + out_dir_0;
    float3  _S395 = ((((_S394)) * make_float3(rnorm3df(((_S394)).x, ((_S394)).y, ((_S394)).z))));
    return _S395;
}

struct Weights
{
    float v_dot_h;
    float3  refracted;
    float3  F;
    float reflect_weight;
    float3  diffuse_weight;
    float3  refract_weight;
    float p_diffuse;
    float p_reflect;
    float p_refract;
    float p_sheen_velvet;
    float p_toon;
    float3  sheen;
    float3  toon;
    float3  coat;
    float p_coat;
    float translucent_share;
};

__device__ float fresnel(float cos_theta_0, float eta_i_0, float eta_o_0)
{
    float _S396 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S397 = eta_i_0 / eta_o_0 * _S396;
    bool _S398 = _S397 < 1.0f;
    float kr_0;
    if(_S398)
    {
        float _S399 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S397 * _S397))))));
        bool _S400 = eta_i_0 == eta_o_0;
        float _S401 = _slang_select(_S400, cos_theta_0,_S399);
        float _S402 = eta_o_0 * cos_theta_0;
        float _S403 = eta_i_0 * _S401;
        float _S404 = (_S402 - _S403) / (_S402 + _S403);
        float _S405 = eta_i_0 * cos_theta_0;
        float _S406 = eta_o_0 * _S401;
        float _S407 = (_S405 - _S406) / (_S405 + _S406);
        float _S408 = (_S404 * _S404 + _S407 * _S407) / 2.0f;
        kr_0 = _S408;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

static __device__ float3  refract_0(float3  i_6, float3  n_6, float eta_0)
{
    float _S409 = dot_0(n_6, i_6);
    float _S410 = 1.0f - eta_0 * eta_0 * (1.0f - _S409 * _S409);
    if(_S410 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_6 - make_float3 (eta_0 * _S409 + (F32_sqrt((_S410)))) * n_6;
}

static __device__ float3  reflect_0(float3  i_7, float3  n_7)
{
    return i_7 - make_float3 (2.0f * dot_0(n_7, i_7)) * n_7;
}

__device__ float anisotropicG1(float3  w_1, float2  alphas_2)
{
    float _S411 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S411 / (_S411 + length_0(make_float3 (alphas_2.x * w_1.x, alphas_2.y * w_1.y, _S411)));
}

__device__ float smithG1(float alpha_3, float n_dot_x_0)
{
    bool _S412 = !(alpha_3 > 0.0f);
    if(_S412)
    {
        return 1.0f;
    }
    float _S413 = alpha_3 * alpha_3;
    return 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S413 + (1.0f - _S413) * n_dot_x_0 * n_dot_x_0))));
}

__device__ float maskingG1(float3  l_0, float3  n_i_3, float side_0, float alpha_4, AnisotropicFrame frame_2)
{
    bool _S414 = (frame_2.alphas.x) > 0.0f;
    if(_S414)
    {
        float3  _S415 = anisotropicLocal(l_0, frame_2.tangent, n_i_3 * make_float3 (side_0));
        float _S416 = anisotropicG1(_S415, frame_2.alphas);
        return _S416;
    }
    float _S417 = smithG1(alpha_4, (F32_max((side_0 * dot_0(n_i_3, l_0)), (0.0f))));
    return _S417;
}

struct HalfTerms_0
{
    float v_dot_h_0;
    float3  refracted_1;
    float3  F_dielectric_0;
    float G1_l_0;
};

static __device__ HalfTerms_0 HalfTerms_x24init_0(float v_dot_h_1, float3  refracted_2, float3  F_dielectric_1, float G1_l_1)
{
    HalfTerms_0 _S418;
    (&_S418)->v_dot_h_0 = v_dot_h_1;
    (&_S418)->refracted_1 = refracted_2;
    (&_S418)->F_dielectric_0 = F_dielectric_1;
    (&_S418)->G1_l_0 = G1_l_1;
    return _S418;
}

struct CoatLayer_0
{
    float3  coat_0;
    float3  up_0;
    float3  through_0;
};

static __device__ CoatLayer_0 CoatLayer_x24init_0(float3  coat_1, float3  up_1, float3  through_1)
{
    CoatLayer_0 _S419;
    (&_S419)->coat_0 = coat_1;
    (&_S419)->up_0 = up_1;
    (&_S419)->through_0 = through_1;
    return _S419;
}

__device__ __forceinline__ float coatFresnel(float3  in_dir_2, float3  v_9, float3  coat_h_1, CoatFrame coat_frame_2, float eta_i_1, bool behind_0)
{
    float _S420 = dot_0(coat_frame_2.normal, reflect_0(in_dir_2, coat_h_1));
    float _S421 = (F32_abs((dot_0(v_9, coat_h_1))));
    float _S422 = eta_i_1 / coat_frame_2.ior * (F32_sqrt(((F32_max((1.0f - _S421 * _S421), (0.0f))))));
    float _S423 = (F32_sqrt(((F32_max((1.0f - _S422 * _S422), (0.0f))))));
    float _S424 = _slang_select(behind_0, _S423,_S421);
    float _S425 = _slang_select(behind_0, coat_frame_2.ior,1.0f);
    float _S426 = _slang_select(behind_0, 1.0f,coat_frame_2.ior);
    float _S427 = fresnel(_S424, _S425, _S426);
    float _S428 = smithG1(coat_frame_2.alpha, _S420);
    float _S429 = _S427 * _S428;
    bool _S430 = _S420 > 0.0f;
    float _S431 = _slang_select(_S430, _S429,0.0f);
    return _S431;
}

static __device__ Weights Weights_x24init_0(float v_dot_h_2, float3  refracted_3, float3  F_0, float reflect_weight_0, float3  diffuse_weight_0, float3  refract_weight_0, float p_diffuse_0, float p_reflect_0, float p_refract_0, float p_sheen_velvet_0, float p_toon_0, float3  sheen_0, float3  toon_0, float3  coat_2, float p_coat_0, float translucent_share_0)
{
    Weights _S432;
    (&_S432)->v_dot_h = v_dot_h_2;
    (&_S432)->refracted = refracted_3;
    (&_S432)->F = F_0;
    (&_S432)->reflect_weight = reflect_weight_0;
    (&_S432)->diffuse_weight = diffuse_weight_0;
    (&_S432)->refract_weight = refract_weight_0;
    (&_S432)->p_diffuse = p_diffuse_0;
    (&_S432)->p_reflect = p_reflect_0;
    (&_S432)->p_refract = p_refract_0;
    (&_S432)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S432)->p_toon = p_toon_0;
    (&_S432)->sheen = sheen_0;
    (&_S432)->toon = toon_0;
    (&_S432)->coat = coat_2;
    (&_S432)->p_coat = p_coat_0;
    (&_S432)->translucent_share = translucent_share_0;
    return _S432;
}

static __device__ bool any_0(bool3  x_15)
{
    bool result_4 = false;
    int i_8 = int(0);
    for(;;)
    {
        if(i_8 < int(3))
        {
        }
        else
        {
            break;
        }
        if(result_4)
        {
            result_4 = true;
        }
        else
        {
            result_4 = (bool((_slang_vector_get_element(x_15, i_8))));
        }
        i_8 = i_8 + int(1);
    }
    return result_4;
}

__device__ float translucentShare(BSDFMaterial material_8)
{
    float _S433 = rgb_to_greyscale(material_8.translucent);
    float _S434 = rgb_to_greyscale(material_8.albedo);
    float _S435 = _S433 / (_S434 + _S433);
    bool _S436 = _S433 > 0.0f;
    float _S437 = _slang_select(_S436, _S435,0.0f);
    return _S437;
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_3, float3  v_10, float3  n_i_4, float3  h_1, float3  coat_h_2, float3  ggx_n_0, float3  coat_n_0, AnisotropicFrame frame_3, SheenProfile sheen_profile_0, CoatFrame coat_frame_3, float3  coat_series_0, BSDFMaterial material_9, float eta_i_2, float eta_o_1)
{
    float _S438 = (F32_min(((F32_sqrt((material_9.specular_level))) * (F32_abs((eta_i_2 - eta_o_1))) / (eta_i_2 + eta_o_1)), (0.9999847412109375f)));
    float _S439 = _S438 * _S438;
    float _S440 = (1.0f + _S438) / (1.0f - _S438);
    float3  _S441 = make_float3 (1.0f);
    float3  _S442 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  scale_1;
    if(sheen_profile_0.on)
    {
        float _S443 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S444 = make_float3 (1.0f) - material_9.sheen * make_float3 (_S443);
        float _S445 = rgb_to_greyscale(material_9.sheen);
        float _S446 = _S445 * _S443;
        float3  _S447 = material_9.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S446;
        sheen_1 = _S447;
        scale_1 = _S444;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S442;
        scale_1 = _S441;
    }
    float _S448 = (F32_abs((material_9.toon.x)));
    bool _S449 = _S448 > 0.0f;
    float toon_component_0;
    float3  toon_1;
    if(_S449)
    {
        float _S450 = (F32_min((_S448), (1.0f)));
        float3  scale_2 = scale_1 * make_float3 (1.0f - _S450);
        float _S451 = rgb_to_greyscale(material_9.albedo);
        float _S452 = _S450 * _S451;
        float3  _S453 = make_float3 (_S450) * material_9.albedo;
        toon_component_0 = _S452;
        toon_1 = _S453;
        scale_1 = scale_2;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S442;
    }
    bool _S454 = (material_9.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S454)
    {
        float _S455 = frame_3.alphas.x;
        float _S456 = (F32_sqrt(((F32_min((_S455), (frame_3.alphas.y))))));
        bool _S457 = _S455 > 0.0f;
        float _S458 = _slang_select(_S457, _S456,material_9.roughness);
        float _S459 = _S458 * _S458;
        float _S460 = (F32_pow((_S459), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S459) / (1.0f + 1.28094995021820068f * _S459);
        bool _S461 = _S459 > 0.0f;
        float _S462 = _slang_select(_S461, _S460,0.0f);
        float _S463 = clamp_0(dot_0(n_i_4, v_10), 0.0f, 1.0f);
        float _S464 = _S459 * _S458;
        float _S465 = (F32_min((1.00064504146575928f - _S458 * (0.00375499995425344f + _S463 * (-0.04133399948477745f + _S463 * (-0.90938502550125122f + _S463 * 0.35275399684906006f))) - _S459 * (0.27602800726890564f + _S463 * (1.27023398876190186f + _S463 * 0.04740000143647194f)) - _S464 * (0.31452900171279907f - _S463 * 0.34830701351165771f) + _S464 * _S458 * 0.27229699492454529f), (1.0f)));
        float3  _S466 = make_float3 (1.0f) - material_9.albedo;
        float3  _S467 = clamp_1(material_9.albedo + _S466 / make_float3 (21.0f) - (make_float3 (1.0f) - material_9.specular_tint) * (material_9.albedo + _S466 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S442, _S441);
        float3  _S468 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - _S467 * make_float3 (_S462)), make_float3 (1.0f / (F32_max((_S465), (0.0000152587890625f)))));
        rebounce_0 = _S468;
    }
    else
    {
        rebounce_0 = _S441;
    }
    float _S469 = dot_0(h_1, v_10);
    float _S470 = (F32_abs((_S469)));
    bool _S471 = eta_i_2 > eta_o_1;
    float _S472 = _slang_select(_S471, _S440,1.0f);
    float _S473 = _slang_select(_S471, 1.0f,_S440);
    float _S474 = fresnel(_S470, _S472, _S473);
    float _S475 = eta_i_2 * eta_i_2;
    float _S476 = eta_o_1 * eta_o_1;
    bool _S477 = (_S475 * (1.0f - _S469 * _S469)) >= _S476;
    float3  _S478 = material_9.specular_tint * make_float3 (_S439);
    float3  _S479 = make_float3 (1.0f) - _S478;
    float _S480 = 1.0f - _S439;
    float3  _S481 = _S478 + _S479 * make_float3 (_S474 - _S439) / make_float3 (_S480);
    float3  _S482 = _slang_select(_S477, _S441,_S481);
    bool _S483 = (material_9.transmission) > 0.0f;
    bool _S484;
    if(_S483)
    {
        _S484 = !_S477;
    }
    else
    {
        _S484 = false;
    }
    float3  refracted_4;
    if(_S484)
    {
        float _S485 = eta_i_2 / eta_o_1;
        float3  _S486 = refract_0(in_dir_3, h_1, _S485);
        float3  _S487 = ((((_S486)) * make_float3(rnorm3df(((_S486)).x, ((_S486)).y, ((_S486)).z))));
        refracted_4 = _S487;
    }
    else
    {
        refracted_4 = _S442;
    }
    float _S488 = 1.0f - material_9.metallic;
    float _S489 = (1.0f - material_9.transmission) * _S488;
    bool _S490 = _S489 > 0.0f;
    float G1_l_2;
    if(_S490)
    {
        float _S491 = material_9.roughness;
        float _S492 = maskingG1(reflect_0(in_dir_3, h_1), n_i_4, 1.0f, _S491 * _S491, frame_3);
        G1_l_2 = _S492;
    }
    else
    {
        G1_l_2 = 0.0f;
    }
    HalfTerms_0 _S493 = HalfTerms_x24init_0(_S469, refracted_4, _S482, G1_l_2);
    CoatLayer_0 _S494 = CoatLayer_x24init_0(_S442, _S441, _S441);
    bool _S495 = (dot_0(coat_h_2, coat_h_2)) > 0.0f;
    CoatLayer_0 layer_0;
    if(_S495)
    {
        float _S496 = coatFresnel(in_dir_3, v_10, coat_h_2, coat_frame_3, eta_i_2, _S471);
        float _S497 = material_9.coat * _S496;
        float3  _S498 = material_9.coat_tint;
        float3  _S499 = _S498 * _S498;
        float3  _S500 = _slang_select(_S471, _S499,_S441);
        float3  _S501 = make_float3 (_S497) * _S500;
        float _S502 = 1.0f - _S496;
        bool _S503 = !_S471;
        float3  _S504 = _slang_select(_S503, coat_series_0,_S441);
        float3  _S505 = mix_0(_S441, make_float3 (_S502) * _S504, material_9.coat);
        float3  _S506 = mix_0(_S441, make_float3 (_S502) * material_9.coat_tint, material_9.coat);
        CoatLayer_0 _S507 = CoatLayer_x24init_0(_S501, _S505, _S506);
        layer_0 = _S507;
    }
    else
    {
        layer_0 = _S494;
    }
    float3  _S508 = scale_1 * layer_0.coat_0;
    float _S509 = rgb_to_greyscale(_S508);
    float3  F_metal_0;
    if(_S454)
    {
        float _S510 = (F32_min(((F32_abs((_S493.v_dot_h_0)))), (1.0f)));
        float _S511 = 1.0f - _S510;
        float _S512 = _S511 * _S511;
        float3  _S513 = make_float3 (1.0f) - material_9.albedo;
        float3  _S514 = material_9.albedo + _S513 * make_float3 (0.46266436576843262f);
        float3  _S515 = clamp_1(material_9.albedo + _S513 * make_float3 (_S512) * make_float3 (_S512) * make_float3 (_S511) - (make_float3 (1.0f) - material_9.specular_tint) * _S514 * make_float3 (_S510) * make_float3 (_S512) * make_float3 (_S512) * make_float3 (_S512) * make_float3 (17.65138435363769531f), _S442, _S441);
        F_metal_0 = _S515;
    }
    else
    {
        F_metal_0 = _S442;
    }
    float3  _S516 = mix_0(_S493.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
    CoatLayer_0 _S517 = layer_0;
    float3  F_1 = _S516 * scale_1 * layer_0.up_0;
    float _S518 = rgb_to_greyscale(F_1);
    float3  _S519 = make_float3 (_S489) * (make_float3 (1.0f) - _S493.F_dielectric_0 * make_float3 (_S493.G1_l_0)) * scale_1;
    float3  _S520 = _S519 * _S517.up_0;
    float _S521 = material_9.transmission * _S488;
    float3  _S522 = make_float3 (_S521) * (make_float3 (1.0f) - _S493.F_dielectric_0) * scale_1;
    CoatLayer_0 _S523 = layer_0;
    float3  _S524 = _S522 * layer_0.through_0;
    float _S525 = (F32_max((_S518), (0.0f)));
    float _S526 = rgb_to_greyscale(_S520);
    float _S527 = (F32_max((_S526), (0.0f)));
    float _S528 = rgb_to_greyscale(_S524);
    float _S529 = length_0(_S493.refracted_1);
    float _S530 = sign_0(_S529);
    float _S531 = (F32_max((_S528 * _S530), (0.0f)));
    float _S532 = _S525 + _S527 + _S531 + toon_component_0 + _S509;
    float _S533 = (F32_min((sheen_component_0), (1.0f)));
    bool _S534 = sheen_component_0 > 0.0f;
    if(_S534)
    {
        _S484 = !(_S532 > 0.0f);
    }
    else
    {
        _S484 = false;
    }
    float _S535 = _slang_select(_S484, 1.0f,_S533);
    float _S536 = (1.0f - _S535) / (F32_max((_S532), (0.0000152587890625f)));
    float _S537 = _S527 * _S536;
    float _S538 = _S525 * _S536;
    float _S539 = _S531 * _S536;
    Weights _S540 = Weights_x24init_0(_S493.v_dot_h_0, _S493.refracted_1, F_1, 1.0f, _S520, _S524, _S537, _S538, _S539, _S535, toon_component_0 * _S536, sheen_1, toon_1, _S508, _S509 * _S536, 0.0f);
    bool _S541 = any_0(ggx_n_0 != h_1);
    Weights leaving_0;
    if(_S541)
    {
        float _S542 = dot_0(ggx_n_0, v_10);
        float _S543 = (F32_abs((_S542)));
        float _S544 = _slang_select(_S471, _S440,1.0f);
        float _S545 = _slang_select(_S471, 1.0f,_S440);
        float _S546 = fresnel(_S543, _S544, _S545);
        bool _S547 = (_S475 * (1.0f - _S542 * _S542)) >= _S476;
        float3  _S548 = _S478 + _S479 * make_float3 (_S546 - _S439) / make_float3 (_S480);
        float3  _S549 = _slang_select(_S547, _S441,_S548);
        if(_S483)
        {
            _S484 = !_S547;
        }
        else
        {
            _S484 = false;
        }
        if(_S484)
        {
            float _S550 = eta_i_2 / eta_o_1;
            float3  _S551 = refract_0(in_dir_3, ggx_n_0, _S550);
            float3  _S552 = ((((_S551)) * make_float3(rnorm3df(((_S551)).x, ((_S551)).y, ((_S551)).z))));
            refracted_4 = _S552;
        }
        else
        {
            refracted_4 = _S442;
        }
        if(_S490)
        {
            float _S553 = material_9.roughness;
            float _S554 = maskingG1(reflect_0(in_dir_3, ggx_n_0), n_i_4, 1.0f, _S553 * _S553, frame_3);
            G1_l_2 = _S554;
        }
        else
        {
            G1_l_2 = 0.0f;
        }
        HalfTerms_0 _S555 = HalfTerms_x24init_0(_S542, refracted_4, _S549, G1_l_2);
        float _S556 = rgb_to_greyscale(_S508);
        if(_S454)
        {
            float _S557 = (F32_min(((F32_abs((_S555.v_dot_h_0)))), (1.0f)));
            float _S558 = 1.0f - _S557;
            float _S559 = _S558 * _S558;
            float3  _S560 = make_float3 (1.0f) - material_9.albedo;
            float3  _S561 = material_9.albedo + _S560 * make_float3 (0.46266436576843262f);
            float3  _S562 = clamp_1(material_9.albedo + _S560 * make_float3 (_S559) * make_float3 (_S559) * make_float3 (_S558) - (make_float3 (1.0f) - material_9.specular_tint) * _S561 * make_float3 (_S557) * make_float3 (_S559) * make_float3 (_S559) * make_float3 (_S559) * make_float3 (17.65138435363769531f), _S442, _S441);
            F_metal_0 = _S562;
        }
        else
        {
            F_metal_0 = _S442;
        }
        float3  _S563 = mix_0(_S555.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
        float3  F_2 = _S563 * scale_1 * _S517.up_0;
        float _S564 = rgb_to_greyscale(F_2);
        float3  _S565 = make_float3 (_S489) * (make_float3 (1.0f) - _S555.F_dielectric_0 * make_float3 (_S555.G1_l_0)) * scale_1 * _S517.up_0;
        float3  _S566 = make_float3 (_S521) * (make_float3 (1.0f) - _S555.F_dielectric_0) * scale_1 * _S523.through_0;
        float _S567 = (F32_max((_S564), (0.0f)));
        float _S568 = rgb_to_greyscale(_S565);
        float _S569 = (F32_max((_S568), (0.0f)));
        float _S570 = rgb_to_greyscale(_S566);
        float _S571 = sign_0(length_0(_S555.refracted_1));
        float _S572 = (F32_max((_S570 * _S571), (0.0f)));
        float _S573 = _S567 + _S569 + _S572 + toon_component_0 + _S556;
        if(_S534)
        {
            _S484 = !(_S573 > 0.0f);
        }
        else
        {
            _S484 = false;
        }
        float _S574 = _slang_select(_S484, 1.0f,_S533);
        float _S575 = (1.0f - _S574) / (F32_max((_S573), (0.0000152587890625f)));
        float _S576 = _S569 * _S575;
        float _S577 = _S567 * _S575;
        float _S578 = _S572 * _S575;
        Weights _S579 = Weights_x24init_0(_S555.v_dot_h_0, _S555.refracted_1, F_2, 1.0f, _S565, _S566, _S576, _S577, _S578, _S574, toon_component_0 * _S575, sheen_1, toon_1, _S508, _S556 * _S575, 0.0f);
        leaving_0 = _S579;
    }
    else
    {
        leaving_0 = _S540;
    }
    bool _S580 = any_0(coat_n_0 != coat_h_2);
    if(_S580)
    {
        _S484 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
    }
    else
    {
        _S484 = false;
    }
    Weights coated_0;
    if(_S484)
    {
        bool _S581 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
        if(_S581)
        {
            float _S582 = coatFresnel(in_dir_3, v_10, coat_n_0, coat_frame_3, eta_i_2, _S471);
            float _S583 = material_9.coat * _S582;
            float3  _S584 = material_9.coat_tint;
            float3  _S585 = _S584 * _S584;
            float3  _S586 = _slang_select(_S471, _S585,_S441);
            float3  _S587 = make_float3 (_S583) * _S586;
            float _S588 = 1.0f - _S582;
            bool _S589 = !_S471;
            float3  _S590 = _slang_select(_S589, coat_series_0,_S441);
            float3  _S591 = mix_0(_S441, make_float3 (_S588) * _S590, material_9.coat);
            float3  _S592 = mix_0(_S441, make_float3 (_S588) * material_9.coat_tint, material_9.coat);
            CoatLayer_0 _S593 = CoatLayer_x24init_0(_S587, _S591, _S592);
            layer_0 = _S593;
        }
        else
        {
            layer_0 = _S494;
        }
        float3  _S594 = scale_1 * layer_0.coat_0;
        float _S595 = rgb_to_greyscale(_S594);
        if(_S454)
        {
            float _S596 = (F32_min(((F32_abs((_S493.v_dot_h_0)))), (1.0f)));
            float _S597 = 1.0f - _S596;
            float _S598 = _S597 * _S597;
            float3  _S599 = make_float3 (1.0f) - material_9.albedo;
            float3  _S600 = material_9.albedo + _S599 * make_float3 (0.46266436576843262f);
            float3  _S601 = clamp_1(material_9.albedo + _S599 * make_float3 (_S598) * make_float3 (_S598) * make_float3 (_S597) - (make_float3 (1.0f) - material_9.specular_tint) * _S600 * make_float3 (_S596) * make_float3 (_S598) * make_float3 (_S598) * make_float3 (_S598) * make_float3 (17.65138435363769531f), _S442, _S441);
            F_metal_0 = _S601;
        }
        else
        {
            F_metal_0 = _S442;
        }
        float3  _S602 = mix_0(_S493.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
        CoatLayer_0 _S603 = layer_0;
        float3  F_3 = _S602 * scale_1 * layer_0.up_0;
        float _S604 = rgb_to_greyscale(F_3);
        float3  _S605 = _S519 * _S603.up_0;
        float3  _S606 = _S522 * layer_0.through_0;
        float _S607 = (F32_max((_S604), (0.0f)));
        float _S608 = rgb_to_greyscale(_S605);
        float _S609 = (F32_max((_S608), (0.0f)));
        float _S610 = rgb_to_greyscale(_S606);
        float _S611 = sign_0(_S529);
        float _S612 = (F32_max((_S610 * _S611), (0.0f)));
        float _S613 = _S607 + _S609 + _S612 + toon_component_0 + _S595;
        if(_S534)
        {
            _S484 = !(_S613 > 0.0f);
        }
        else
        {
            _S484 = false;
        }
        float _S614 = _slang_select(_S484, 1.0f,_S533);
        float _S615 = (1.0f - _S614) / (F32_max((_S613), (0.0000152587890625f)));
        float _S616 = _S609 * _S615;
        float _S617 = _S607 * _S615;
        float _S618 = _S612 * _S615;
        Weights _S619 = Weights_x24init_0(_S493.v_dot_h_0, _S493.refracted_1, F_3, 1.0f, _S605, _S606, _S616, _S617, _S618, _S614, toon_component_0 * _S615, sheen_1, toon_1, _S594, _S595 * _S615, 0.0f);
        coated_0 = _S619;
    }
    else
    {
        coated_0 = _S540;
    }
    float _S620 = translucentShare(material_9);
    return Weights_x24init_0(leaving_0.v_dot_h, leaving_0.refracted, leaving_0.F, leaving_0.reflect_weight, _S540.diffuse_weight, leaving_0.refract_weight, _S540.p_diffuse, leaving_0.p_reflect, leaving_0.p_refract, _S540.p_sheen_velvet, _S540.p_toon, sheen_1, toon_1, coated_0.coat, coated_0.p_coat, _S620);
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_10, Weights w_2)
{
    float _S621 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S622 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S623 = 1.0f - w_2.translucent_share;
    bool _S624 = n_i_dot_l_0 < 0.0f;
    float _S625 = _slang_select(_S624, w_2.translucent_share,_S623);
    float _S626 = _S622 * _S625;
    bool _S627 = (w_2.translucent_share) > 0.0f;
    float _S628 = _slang_select(_S627, _S626,_S621);
    bool _S629 = n_i_dot_v_0 > 0.0f;
    float _S630 = _slang_select(_S629, _S628,0.0f);
    return _S630;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_1, float3  n_i_5, BSDFMaterial material_11, Weights w_3)
{
    bool _S631 = (dot_0(n_i_5, l_1)) < 0.0f;
    float3  _S632 = _slang_select(_S631, material_11.translucent,material_11.albedo);
    float _S633 = 1.0f - w_3.translucent_share;
    float _S634 = _slang_select(_S631, w_3.translucent_share,_S633);
    float3  _S635 = _S632 / make_float3 (_S634);
    bool _S636 = (w_3.translucent_share) > 0.0f;
    float3  _S637 = _slang_select(_S636, _S635,material_11.albedo);
    return w_3.diffuse_weight * _S637 / make_float3 (w_3.p_diffuse);
}

__device__ float anisotropicD(float3  h_2, float2  alphas_3)
{
    float _S638 = alphas_3.x;
    float _S639 = h_2.x / _S638;
    float _S640 = alphas_3.y;
    float _S641 = h_2.y / _S640;
    float _S642 = h_2.z;
    float _S643 = _S639 * _S639 + _S641 * _S641 + _S642 * _S642;
    return 1.0f / (F32_max((3.14159274101257324f * _S638 * _S640 * _S643 * _S643), (1.17549435082228751e-38f)));
}

__device__ float trowbridgeReitz(float alpha_5, float n_dot_h_0)
{
    float _S644 = alpha_5 * alpha_5;
    float _S645 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S644 * n_dot_h_0 * n_dot_h_0;
    return _S644 / (F32_max((3.14159274101257324f * _S645 * _S645), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_11, float3  h_3, float3  n_i_6, float n_i_dot_v_1, float alpha_6, AnisotropicFrame frame_4, float v_dot_h_3)
{
    float _S646 = dot_0(n_i_6, h_3);
    bool _S647 = (frame_4.alphas.x) > 0.0f;
    bool _S648;
    if(_S647)
    {
        float3  _S649 = anisotropicLocal(v_11, frame_4.tangent, n_i_6);
        float _S650 = anisotropicG1(_S649, frame_4.alphas);
        float3  _S651 = anisotropicLocal(h_3, frame_4.tangent, n_i_6);
        float _S652 = anisotropicD(_S651, frame_4.alphas);
        float _S653 = _S650 * _S652;
        float _S654 = _S653 * v_dot_h_3 / n_i_dot_v_1;
        bool _S655 = v_dot_h_3 > 0.0f;
        if(_S655)
        {
            _S648 = _S646 > 0.0f;
        }
        else
        {
            _S648 = false;
        }
        if(_S648)
        {
            _S648 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S648 = false;
        }
        float _S656 = _slang_select(_S648, _S654,0.0f);
        return _S656;
    }
    float _S657 = smithG1(alpha_6, n_i_dot_v_1);
    float _S658 = _S657 * v_dot_h_3;
    float _S659 = trowbridgeReitz(alpha_6, _S646);
    float _S660 = _S658 * _S659 / n_i_dot_v_1;
    bool _S661 = alpha_6 > 0.0f;
    if(_S661)
    {
        _S648 = v_dot_h_3 > 0.0f;
    }
    else
    {
        _S648 = false;
    }
    if(_S648)
    {
        _S648 = _S646 > 0.0f;
    }
    else
    {
        _S648 = false;
    }
    if(_S648)
    {
        _S648 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S648 = false;
    }
    float _S662 = _slang_select(_S648, _S660,0.0f);
    return _S662;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_0, Weights w_4, float eta_i_3, float eta_o_2)
{
    float _S663 = eta_i_3 * w_4.v_dot_h + eta_o_2 * l_dot_h_0;
    float _S664 = w_4.p_refract * pdf_h_0 * eta_o_2 * eta_o_2 * (F32_abs((l_dot_h_0))) / (_S663 * _S663);
    bool _S665 = eta_i_3 != eta_o_2;
    bool _S666;
    if(_S665)
    {
        _S666 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S666 = false;
    }
    float _S667 = _slang_select(_S666, _S664,0.0f);
    return _S667;
}

static __device__ float3  sqrt_0(float3  x_16)
{
    float3  result_5;
    int i_9 = int(0);
    for(;;)
    {
        if(i_9 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_5, i_9) = (F32_sqrt((_slang_vector_get_element(x_16, i_9))));
        i_9 = i_9 + int(1);
    }
    return result_5;
}

__device__ __forceinline__ float3  refractBSDF(float G1_l_3, BSDFMaterial material_12, Weights w_5)
{
    bool _S668 = (material_12.ior) == 1.0f;
    float _S669 = _slang_select(_S668, 1.0f,G1_l_3);
    return w_5.refract_weight * make_float3 (_S669) * sqrt_0(material_12.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_1, Weights w_6)
{
    float _S670 = w_6.p_reflect * pdf_h_1 / (4.0f * w_6.v_dot_h);
    bool _S671 = pdf_h_1 > 0.0f;
    float _S672 = _slang_select(_S671, _S670,0.0f);
    return _S672;
}

__device__ __forceinline__ float3  reflectBSDF(float G1_l_4, Weights w_7)
{
    float3  _S673 = make_float3 (0.0f);
    float3  _S674 = make_float3 (w_7.reflect_weight * G1_l_4) * w_7.F / make_float3 (w_7.p_reflect);
    bool _S675 = (w_7.p_reflect) > 0.0f;
    float3  _S676 = _slang_select(_S675, _S674,_S673);
    return _S676;
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_8)
{
    float _S677 = w_8.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S678 = n_i_dot_l_1 > 0.0f;
    bool _S679;
    if(_S678)
    {
        _S679 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S679 = false;
    }
    float _S680 = _slang_select(_S679, _S677,0.0f);
    return _S680;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_12, float3  h_4, float3  n_i_7, BSDFMaterial material_13, Weights w_9)
{
    float _S681 = dot_0(n_i_7, h_4);
    float _S682 = (F32_max((dot_0(n_i_7, l_2)), (0.0f)));
    float _S683 = (F32_max((dot_0(n_i_7, v_12)), (0.0f)));
    bool _S684 = (material_13.velvet) > 0.0f;
    float f_0;
    if(_S684)
    {
        float _S685 = (F32_max((material_13.sheen_roughness), (0.00999999977648258f)));
        float _S686 = _S685 * _S685;
        float _S687 = (F32_max((1.0f - _S681 * _S681), (0.0000152587890625f)));
        float _S688 = (F32_exp((- _S681 * _S681 / (_S687 * _S686)))) / (3.14159274101257324f * _S686 * _S687 * _S687) * (F32_min((1.0f), (2.0f * _S681 * (F32_min((_S682), (_S683))) / (F32_max(((F32_abs((dot_0(h_4, v_12))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S682 * _S683), (0.0000152587890625f)));
        f_0 = _S688;
    }
    else
    {
        float _S689 = 1.0f / (F32_max((material_13.sheen_roughness), (0.05000000074505806f)));
        float _S690 = (2.0f + _S689) * (F32_pow(((F32_max((1.0f - _S681 * _S681), (0.0f)))), (0.5f * _S689))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S682 + _S683 - _S682 * _S683)), (0.0000152587890625f)));
        f_0 = _S690;
    }
    return w_9.sheen * make_float3 (f_0 * _S682 * 2.0f * 3.14159274101257324f / w_9.p_sheen_velvet);
}

struct ToonProfile
{
    bool glossy;
    float a;
    float s;
    float b;
    float norm;
    float view;
    float3  axis;
};

__device__ __forceinline__ float toonP(float t_1, float a_3, float s_0)
{
    float _S691 = (F32_max((1.0f - (t_1 - a_3) / (F32_max((s_0), (0.0000152587890625f)))), (0.0f)));
    bool _S692 = t_1 < a_3;
    float _S693 = _slang_select(_S692, 1.0f,_S691);
    return _S693;
}

__device__ __forceinline__ float toonIntegral(float t_2, float a_4, float s_1, bool glossy_0)
{
    float _S694 = (F32_min((t_2), (a_4)));
    float _S695 = (F32_sin((_S694)));
    float _S696 = _S695 * _S695 / 2.0f;
    float _S697 = 1.0f - (F32_cos((_S694)));
    float _S698 = _slang_select(glossy_0, _S697,_S696);
    bool _S699 = t_2 > a_4;
    bool _S700;
    if(_S699)
    {
        _S700 = s_1 > 0.0f;
    }
    else
    {
        _S700 = false;
    }
    float integral_0;
    if(_S700)
    {
        if(glossy_0)
        {
            float _S701 = (F32_cos((a_4)));
            float _S702 = (F32_cos((t_2)));
            float integral_1 = _S698 + ((1.0f + a_4 / s_1) * (_S701 - _S702) - ((F32_sin((t_2))) - t_2 * _S702 - ((F32_sin((a_4))) - a_4 * _S701)) / s_1);
            integral_0 = integral_1;
        }
        else
        {
            float _S703 = 2.0f * a_4;
            float _S704 = (F32_cos((_S703)));
            float _S705 = 2.0f * t_2;
            float _S706 = (F32_cos((_S705)));
            float integral_2 = _S698 + ((1.0f + a_4 / s_1) * (_S704 - _S706) / 4.0f - ((F32_sin((_S705))) / 8.0f - t_2 * _S706 / 4.0f - ((F32_sin((_S703))) / 8.0f - a_4 * _S704 / 4.0f)) / s_1);
            integral_0 = integral_2;
        }
    }
    else
    {
        integral_0 = _S698;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_5, float s_2, float b_0, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S707;
    (&_S707)->glossy = glossy_1;
    (&_S707)->a = a_5;
    (&_S707)->s = s_2;
    (&_S707)->b = b_0;
    (&_S707)->norm = norm_0;
    (&_S707)->view = view_0;
    (&_S707)->axis = axis_0;
    return _S707;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_13, float3  n_i_8, BSDFMaterial material_14)
{
    float _S708 = material_14.toon.x;
    bool _S709 = _S708 < 0.0f;
    float _S710 = clamp_0(material_14.toon.y / _S708, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S711 = clamp_0(material_14.toon.z / _S708, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S712 = (F32_min((_S710 + _S711), (1.57079637050628662f)));
    float _S713 = dot_0(n_i_8, v_13);
    float _S714 = toonP((F32_acos(((F32_min((_S713), (1.0f)))))), _S710, _S711);
    float3  axis_1;
    if(_S709)
    {
        float3  _S715 = make_float3 (2.0f * _S713) * n_i_8 - v_13;
        float3  _S716 = ((((_S715)) * make_float3(rnorm3df(((_S715)).x, ((_S715)).y, ((_S715)).z))));
        axis_1 = _S716;
    }
    else
    {
        axis_1 = n_i_8;
    }
    float _S717 = toonIntegral(_S712, _S710, _S711, _S709);
    return ToonProfile_x24init_0(_S709, _S710, _S711, _S712, 6.28318548202514648f * _S717, _S714, axis_1);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_9, ToonProfile profile_1, Weights w_10)
{
    float _S718 = dot_0(n_i_9, l_3);
    float _S719 = dot_0(l_3, profile_1.axis);
    float _S720 = _slang_select(profile_1.glossy, _S719,_S718);
    float _S721 = (F32_acos((clamp_0(_S720, -1.0f, 1.0f))));
    float _S722 = toonP(_S721, profile_1.a, profile_1.s);
    float _S723 = w_10.p_toon * _S722;
    float _S724 = _slang_select(profile_1.glossy, 1.0f,_S718);
    float _S725 = _S723 * _S724 / profile_1.norm;
    bool _S726;
    if(profile_1.glossy)
    {
        _S726 = true;
    }
    else
    {
        _S726 = _S718 > 0.0f;
    }
    float _S727 = _slang_select(_S726, _S725,0.0f);
    return _S727;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_10, ToonProfile profile_2, Weights w_11)
{
    float _S728 = (F32_max((dot_0(n_i_10, l_4)), (0.0f)));
    float _S729 = _slang_select(profile_2.glossy, _S728,profile_2.view);
    return w_11.toon * make_float3 (_S729) / make_float3 (w_11.p_toon);
}

__device__ __forceinline__ float coatPDF(float3  v_14, float3  coat_h_3, CoatFrame coat_frame_4, Weights w_12)
{
    bool _S730 = !((coat_frame_4.alpha) > 0.0f);
    if(_S730)
    {
        return 0.0f;
    }
    float _S731 = dot_0(coat_frame_4.normal, v_14);
    float _S732 = smithG1(coat_frame_4.alpha, _S731);
    float _S733 = trowbridgeReitz(coat_frame_4.alpha, dot_0(coat_frame_4.normal, coat_h_3));
    return w_12.p_coat * (_S732 * _S733 / (4.0f * _S731));
}

__device__ __forceinline__ float3  coatBSDF(Weights w_13)
{
    return w_13.coat / make_float3 (w_13.p_coat);
}

__device__ __forceinline__ void BSDF(float3  in_dir_4, float3  out_dir_1, float3  n_8, BSDFMaterial material_15, float eta_i_4, float eta_o_3, bool refracted_5, Facets facets_0, FixedArray<float3 , 6>  * throughputs_0, FixedArray<float, 6>  * pdfs_0)
{
    float3  _S734 = negate_0(in_dir_4);
    float _S735 = dot_0(n_8, _S734);
    float _S736 = sign_0(_S735);
    float3  _S737 = n_8 * make_float3 (_S736);
    float _S738 = dot_0(_S737, out_dir_1);
    float _S739 = material_15.roughness;
    float _S740 = _S739 * _S739;
    AnisotropicFrame _S741 = anisotropicFrame(material_15, _S737);
    SheenProfile _S742 = sheenProfile(_S734, _S737, material_15);
    CoatFrame _S743 = coatFrame(material_15, _S737);
    float3  _S744 = coatSeries(_S743, material_15);
    float _S745 = rgb_to_greyscale(material_15.translucent);
    bool _S746 = _S745 > 0.0f;
    bool _S747 = (dot_0(n_8, out_dir_1) * _S735) < 0.0f;
    bool _S748 = (F32_abs((material_15.toon.x))) > 0.0f;
    float3  _S749 = facets_0.coat_h;
    bool _S750 = (dot_0(_S749, _S749)) > 0.0f;
    bool _S751;
    if(_S746)
    {
        _S751 = _S747;
    }
    else
    {
        _S751 = false;
    }
    bool _S752 = _S751 == refracted_5;
    bool _S753 = !refracted_5;
    if(_S753)
    {
        _S751 = _S748;
    }
    else
    {
        _S751 = false;
    }
    bool _S754;
    if(_S753)
    {
        _S754 = _S750;
    }
    else
    {
        _S754 = false;
    }
    float3  _S755 = make_float3 (0.0f);
    float3  ggx_n_1;
    if(refracted_5)
    {
        float3  _S756 = negate_0(make_float3 (eta_i_4) * _S734 + make_float3 (eta_o_3) * out_dir_1);
        float3  _S757 = ((((_S756)) * make_float3(rnorm3df(((_S756)).x, ((_S756)).y, ((_S756)).z))));
        float _S758 = sign_0(dot_0(_S757, _S737));
        float3  _S759 = _S757 * make_float3 (_S758);
        ggx_n_1 = _S759;
    }
    else
    {
        float3  _S760 = reflectedHalf(in_dir_4, out_dir_1);
        ggx_n_1 = _S760;
    }
    float3  _S761 = _slang_select(_S754, ggx_n_1,_S755);
    Weights _S762 = lobeWeights(in_dir_4, _S734, _S737, facets_0.h, facets_0.coat_h, ggx_n_1, _S761, _S741, _S742, _S743, _S744, material_15, eta_i_4, eta_o_3);
    FixedArray<float3 , 6>  _S763 = { { _S755, _S755, _S755, _S755, _S755, _S755 } };
    (*throughputs_0)[int(0)] = _S755;
    (*throughputs_0)[int(1)] = _S755;
    (*throughputs_0)[int(2)] = _S755;
    (*throughputs_0)[int(3)] = _S755;
    (*throughputs_0)[int(4)] = _S755;
    (*throughputs_0)[int(5)] = _S755;
    FixedArray<float, 6>  _S764 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
    (*pdfs_0)[int(0)] = 0.0f;
    (*pdfs_0)[int(1)] = 0.0f;
    (*pdfs_0)[int(2)] = 0.0f;
    (*pdfs_0)[int(3)] = 0.0f;
    (*pdfs_0)[int(4)] = 0.0f;
    (*pdfs_0)[int(5)] = 0.0f;
    bool _S765;
    if(_S752)
    {
        _S765 = (_S762.p_diffuse) > 0.0f;
    }
    else
    {
        _S765 = false;
    }
    if(_S765)
    {
        float _S766 = diffusePDF(_S738, (F32_abs((_S735))), material_15, _S762);
        (*pdfs_0)[int(0)] = _S766;
        float3  _S767 = diffuseBSDF(out_dir_1, _S737, material_15, _S762);
        (*throughputs_0)[int(0)] = _S767;
    }
    float _S768 = _slang_select(refracted_5, _S762.p_refract,_S762.p_reflect);
    bool _S769 = _S768 > 0.0f;
    if(_S769)
    {
        float _S770 = vndfPDF(_S734, ggx_n_1, _S737, (F32_abs((_S735))), _S740, _S741, _S762.v_dot_h);
        if(refracted_5)
        {
            float _S771 = refractPDF(dot_0(out_dir_1, ggx_n_1), _S770, _S762, eta_i_4, eta_o_3);
            (*pdfs_0)[int(1)] = _S771;
            float _S772 = maskingG1(out_dir_1, _S737, -1.0f, _S740, _S741);
            float3  _S773 = refractBSDF(_S772, material_15, _S762);
            (*throughputs_0)[int(1)] = _S773;
        }
        else
        {
            float _S774 = reflectPDF(_S770, _S762);
            (*pdfs_0)[int(2)] = _S774;
            float _S775 = maskingG1(out_dir_1, _S737, 1.0f, _S740, _S741);
            float3  _S776 = reflectBSDF(_S775, _S762);
            (*throughputs_0)[int(2)] = _S776;
        }
    }
    if(_S753)
    {
        _S765 = (_S762.p_sheen_velvet) > 0.0f;
    }
    else
    {
        _S765 = false;
    }
    if(_S765)
    {
        float _S777 = sheenVelvetPDF(_S738, (F32_abs((_S735))), _S762);
        (*pdfs_0)[int(3)] = _S777;
        float3  _S778 = sheenVelvetBSDF(out_dir_1, _S734, ggx_n_1, _S737, material_15, _S762);
        (*throughputs_0)[int(3)] = _S778;
    }
    if(_S751)
    {
        _S751 = (_S762.p_toon) > 0.0f;
    }
    else
    {
        _S751 = false;
    }
    if(_S751)
    {
        ToonProfile _S779 = toonProfile(_S734, _S737, material_15);
        float _S780 = toonPDF(out_dir_1, _S737, _S779, _S762);
        (*pdfs_0)[int(4)] = _S780;
        float3  _S781 = toonBSDF(out_dir_1, _S737, _S779, _S762);
        (*throughputs_0)[int(4)] = _S781;
    }
    if(_S754)
    {
        _S751 = (_S762.p_coat) > 0.0f;
    }
    else
    {
        _S751 = false;
    }
    if(_S751)
    {
        float _S782 = coatPDF(_S734, _S761, _S743, _S762);
        (*pdfs_0)[int(5)] = _S782;
        float3  _S783 = coatBSDF(_S762);
        (*throughputs_0)[int(5)] = _S783;
    }
    return;
}

__device__ uint droppedLobes(uint mask_0, BSDFMaterial material_16)
{
    uint _S784 = mask_0 & 4294967293U;
    bool _S785 = (material_16.ior) == 1.0f;
    uint _S786 = _slang_select(_S785, _S784,mask_0);
    return _S786;
}

static __device__ bool all_1(bool3  x_17)
{
    bool result_6 = true;
    int i_10 = int(0);
    for(;;)
    {
        if(i_10 < int(3))
        {
        }
        else
        {
            break;
        }
        if(result_6)
        {
            result_6 = (bool((_slang_vector_get_element(x_17, i_10))));
        }
        else
        {
            result_6 = false;
        }
        i_10 = i_10 + int(1);
    }
    return result_6;
}

static __device__ __noinline__ float3  skyColor_0(float3  dir_7, FixedArray<float3 , 6>  * terms_0, FixedArray<float, 6>  * pdfs_1, uint depth_1)
{
    float3  _S787 = make_float3 (0.0f);
    bool shaded_0 = false;
    float3  world_1 = _S787;
    uint i_11 = 0U;
    float3  color_1 = _S787;
    for(;;)
    {
        if(i_11 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S788 = ((*pdfs_1)[i_11]) > 0.0f;
        if(_S788)
        {
            bool _S789 = (fcptWorldReadsPath());
            bool _S790;
            if(_S789)
            {
                _S790 = true;
            }
            else
            {
                _S790 = !shaded_0;
            }
            bool shaded_1;
            float3  world_2;
            if(_S790)
            {
                bool _S791 = i_11 == 5U;
                uint _S792 = _slang_select(_S791, 5U,i_11);
                bool _S793 = i_11 == 4U;
                uint _S794 = _slang_select(_S793, 6U,_S792);
                bool _S795 = i_11 == 3U;
                uint _S796 = _slang_select(_S795, 4U,_S794);
                float3  _S797 = (fcptEnvMapSample((dir_7), (depth_1), (_S796)));
                world_2 = _S797;
                shaded_1 = true;
            }
            else
            {
                world_2 = world_1;
                shaded_1 = shaded_0;
            }
            float3  color_2 = color_1 + (*terms_0)[i_11] * world_2;
            shaded_0 = shaded_1;
            world_1 = world_2;
            color_1 = color_2;
        }
        uint i_12 = i_11 + 1U;
        i_11 = i_12;
    }
    return color_1;
}

static __device__ __noinline__ float3  closuresSky_0(float3  in_dir_5, float3  dir_8, float3  smooth_n_2, float3  geometry_n_1, uint offset_1, uint count_2, float wavelength_3, float blur_1, uint mask_1, float eta_i_5, float eta_o_4, bool is_inside_2, uint random_state_6, float pdf_1, bool competing_0, uint depth_2)
{
    float3  _S798;
    uint i_13;
    float density_0;
    FixedArray<float3 , 6>  terms_1;
    FixedArray<float, 6>  pdfs_2;
    bool _S799 = wrongSide_0(is_inside_2, false, dir_8, geometry_n_1);
    for(;;)
    {
        float3  _S800 = make_float3 (0.0f);
        _S798 = _S800;
        FixedArray<float3 , 6>  _S801 = { { _S800, _S800, _S800, _S800, _S800, _S800 } };
        terms_1[int(0)] = _S800;
        terms_1[int(1)] = _S800;
        terms_1[int(2)] = _S800;
        terms_1[int(3)] = _S800;
        terms_1[int(4)] = _S800;
        terms_1[int(5)] = _S800;
        FixedArray<float, 6>  _S802 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
        pdfs_2[int(0)] = 0.0f;
        pdfs_2[int(1)] = 0.0f;
        pdfs_2[int(2)] = 0.0f;
        pdfs_2[int(3)] = 0.0f;
        pdfs_2[int(4)] = 0.0f;
        pdfs_2[int(5)] = 0.0f;
        uint k_3 = 0U;
        float total_0 = 0.0f;
        for(;;)
        {
            if(k_3 < count_2)
            {
            }
            else
            {
                break;
            }
            float _S803 = (fkClosureWeight((offset_1), (k_3)));
            float total_1 = total_0 + _S803;
            uint k_4 = k_3 + 1U;
            k_3 = k_4;
            total_0 = total_1;
        }
        bool _S804 = !(total_0 > 0.0f);
        if(_S804)
        {
            density_0 = 0.0f;
            break;
        }
        k_3 = 0U;
        float density_1 = 0.0f;
        for(;;)
        {
            if(k_3 < count_2)
            {
            }
            else
            {
                break;
            }
            BSDFMaterial _S805 = (fkClosureMaterial((offset_1), (k_3)));
            BSDFMaterial _S806 = pathMaterial(_S805, wavelength_3);
            BSDFMaterial _S807 = blurred(_S806, blur_1);
            Facets _S808 = drawFacets(in_dir_5, smooth_n_2, _S807, random_state_6);
            FixedArray<float3 , 6>  throughputs_1;
            FixedArray<float, 6>  lp_0;
            BSDF(in_dir_5, dir_8, smooth_n_2, _S807, eta_i_5, eta_o_4, _S799, _S808, &throughputs_1, &lp_0);
            float _S809 = (fkClosureWeight((offset_1), (k_3)));
            uint _S810 = droppedLobes(mask_1, _S807);
            i_13 = 0U;
            density_0 = density_1;
            for(;;)
            {
                if(i_13 < 6U)
                {
                }
                else
                {
                    break;
                }
                bool _S811 = (lp_0[i_13]) > 0.0f;
                if(_S811)
                {
                    float3  _S812 = make_float3 (_S809) * throughputs_1[i_13] * make_float3 (lp_0[i_13]);
                    bool _S813 = ((_S810 >> i_13) & 1U) == 1U;
                    float3  _S814 = _slang_select(_S813, _S800,_S812);
                    float3  _S815 = terms_1[i_13] + _S814;
                    terms_1[i_13] = _S815;
                    float _S816 = _S809 / total_0 * lp_0[i_13];
                    float _S817 = pdfs_2[i_13] + _S816;
                    pdfs_2[i_13] = _S817;
                    float density_2 = density_0 + _S816;
                    density_0 = density_2;
                }
                else
                {
                }
                uint i_14 = i_13 + 1U;
                i_13 = i_14;
            }
            uint k_5 = k_3 + 1U;
            k_3 = k_5;
            density_1 = density_0;
        }
        density_0 = density_1;
        break;
    }
    i_13 = 0U;
    float3  f_1 = _S798;
    for(;;)
    {
        if(i_13 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S818 = (pdfs_2[i_13]) > 0.0f;
        if(_S818)
        {
            float _S819 = _slang_select(competing_0, density_0,0.0f);
            float3  _S820 = terms_1[i_13] / make_float3 (_S819 + pdf_1);
            terms_1[i_13] = _S820;
            float3  f_2 = f_1 + terms_1[i_13];
            f_1 = f_2;
        }
        uint i_15 = i_13 + 1U;
        i_13 = i_15;
    }
    bool _S821 = (fcptWorldReadsPath());
    bool _S822;
    if(_S821)
    {
        _S822 = !all_1(f_1 == _S798);
    }
    else
    {
        _S822 = false;
    }
    if(_S822)
    {
        FixedArray<float3 , 6>  _S823 = terms_1;
        FixedArray<float, 6>  _S824 = pdfs_2;
        float3  _S825 = skyColor_0(dir_8, &_S823, &_S824, depth_2);
        return _S825;
    }
    return f_1;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_6, float3  dir_9, FKSurface * surface_1, BSDFMaterial * material_17, float2  eta_1, bool is_inside_3, Facets * facets_1, float pdf_2, uint mask_2, bool competing_1, FixedArray<float3 , 6>  * terms_2, FixedArray<float, 6>  * pdfs_3)
{
    bool _S826 = wrongSide_0(is_inside_3, false, dir_9, surface_1->geometry_n);
    BSDF(in_dir_6, dir_9, surface_1->smooth_n, *material_17, eta_1.x, eta_1.y, _S826, *facets_1, terms_2, pdfs_3);
    float3  _S827 = make_float3 (0.0f);
    uint _S828 = droppedLobes(mask_2, *material_17);
    uint i_16 = 0U;
    float3  f_3 = _S827;
    for(;;)
    {
        if(i_16 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S829 = ((*pdfs_3)[i_16]) > 0.0f;
        if(_S829)
        {
            float3  _S830 = (*terms_2)[i_16] * make_float3 ((*pdfs_3)[i_16]);
            float _S831 = (*pdfs_3)[i_16];
            float _S832 = _slang_select(competing_1, _S831,0.0f);
            float3  _S833 = _S830 / make_float3 (_S832 + pdf_2);
            bool _S834 = ((_S828 >> i_16) & 1U) == 1U;
            float3  _S835 = _slang_select(_S834, _S827,_S833);
            (*terms_2)[i_16] = _S835;
            float3  f_4 = f_3 + (*terms_2)[i_16];
            f_3 = f_4;
        }
        uint i_17 = i_16 + 1U;
        i_16 = i_17;
    }
    return f_3;
}

static __device__ __forceinline__ SkySample sampleSky_0(FKRay * ray_0, FKSurface * surface_2, float wavelength_4, float blur_2, uint mask_3, float2  eta_2, bool is_inside_4, uint init_random_state_0, Facets * facets_2, bool competing_2, ShadowContext * context_2)
{
    uint2  _S836 = (fcptEnvironmentCdfSize());
    uint2  _S837 = make_uint2 (1U, 0U);
    uint2  _S838 = _S836 - _S837;
    float2  _S839 = drawPair(init_random_state_0, 6U);
    float2  _S840 = drawPair(init_random_state_0, 7U);
    uint _S841 = _S838.x;
    uint _S842 = searchCDF_0(make_uint2 (_S841, 0U), make_uint2 (0U, 1U), _S838.y, _S839.x);
    uint _S843 = searchCDF_0(make_uint2 (0U, _S842), _S837, _S841, _S839.y);
    float2  _S844 = make_float2 ((float)_S838.x, (float)_S838.y);
    float2  _S845 = (make_float2 (float(_S843), float(_S842)) + _S840) / _S844 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S846 = _S845.y;
    float _S847 = (F32_sin((_S846)));
    float _S848 = _S845.x;
    float3  _S849 = skyFrame_0(make_float3 (_S847 * (F32_cos((_S848))), (F32_cos((_S846))), _S847 * (F32_sin((_S848)))));
    float _S850 = environmentPdf_0(_S849);
    bool _S851 = !(_S850 > 0.0f);
    if(_S851)
    {
        float3  _S852 = make_float3 (0.0f);
        return SkySample_x24init_0(_S849, _S852, _S852, init_random_state_0);
    }
    uint _S853 = surface_2->closure_count;
    bool _S854 = (surface_2->closure_count) >= 2U;
    float3  seen_1;
    if(_S854)
    {
        float3  _S855 = closuresSky_0(ray_0->unit_direction, _S849, surface_2->smooth_n, surface_2->geometry_n, surface_2->closure_offset, _S853, wavelength_4, blur_2, mask_3, eta_2.x, eta_2.y, is_inside_4, surface_2->random_state, _S850, competing_2, context_2->depth + 1U);
        seen_1 = _S855;
    }
    else
    {
        BSDFMaterial _S856 = pathMaterial(surface_2->material, wavelength_4);
        BSDFMaterial _S857 = _S856;
        FixedArray<float3 , 6>  terms_3;
        FixedArray<float, 6>  pdfs_4;
        float3  _S858 = skyLobes_0(ray_0->unit_direction, _S849, surface_2, &_S857, eta_2, is_inside_4, facets_2, _S850, mask_3, competing_2, &terms_3, &pdfs_4);
        bool _S859 = (fcptWorldReadsPath());
        bool _S860;
        if(_S859)
        {
            _S860 = !all_1(_S858 == make_float3 (0.0f));
        }
        else
        {
            _S860 = false;
        }
        if(_S860)
        {
            uint _S861 = context_2->depth + 1U;
            FixedArray<float3 , 6>  _S862 = terms_3;
            FixedArray<float, 6>  _S863 = pdfs_4;
            float3  _S864 = skyColor_0(_S849, &_S862, &_S863, _S861);
            seen_1 = _S864;
        }
        else
        {
            seen_1 = _S858;
        }
    }
    float3  _S865 = make_float3 (0.0f);
    bool _S866 = all_1(seen_1 == _S865);
    if(_S866)
    {
        return SkySample_x24init_0(_S849, _S865, _S865, init_random_state_0);
    }
    float3  _S867 = skyRadiance_0(ray_0->origin, surface_2, is_inside_4, _S849, context_2, init_random_state_0);
    return SkySample_x24init_0(_S849, _S867, seen_1 * _S867, init_random_state_0);
}

struct TreeSample
{
    float3  dir;
    float3  radiance;
    float density;
    uint random_state;
};

struct SampleBSDF
{
    float3  unit_direction;
    float3  throughput;
    uint random_state;
    bool refracted;
    uint lobe;
    float pdf;
};

static __device__ float3  hairLight_0(FKSurface * surface_3, float3  in_dir_7, TreeSample * light_1, bool competing_3)
{
    SampleBSDF _S868 = (fcptConnectHair((surface_3->hair), ((&surface_3->material)->albedo), ((&surface_3->material)->specular_tint), (in_dir_7), (light_1->dir)));
    float3  _S869 = _S868.throughput * make_float3 (_S868.pdf);
    float _S870 = light_1->density;
    float _S871 = 1.0f + _S868.pdf * _S868.pdf / (light_1->density * light_1->density);
    bool _S872;
    if(competing_3)
    {
        _S872 = _S870 > 0.0f;
    }
    else
    {
        _S872 = false;
    }
    float _S873 = _slang_select(_S872, _S871,1.0f);
    return _S869 / make_float3 (_S873) * light_1->radiance;
}

static __device__ float sobolDraw_0(uint address_3, uint variable_3)
{
    uint2  _S874 = sobolSeed_0(address_3, variable_3);
    uint _S875 = _S874.x;
    uint _S876 = owen_0(address_3 >> 23U, _S875);
    float _S877 = sobolValue_0(_S875, _S876 & 511U, _S874.y);
    return _S877;
}

__device__ __noinline__ Random draw(uint address_4, uint variable_4)
{
    bool _S878 = (address_4 & 4194304U) != 0U;
    if(_S878)
    {
        float _S879 = sobolDraw_0(address_4, variable_4);
        return Random_x24init_0(address_4, _S879);
    }
    uint _S880 = noiseTexel_0(address_4, variable_4);
    bool _S881 = (variable_4 & 2147483648U) != 0U;
    bool _S882 = _S880 == 4294967295U;
    if(_S882)
    {
        uint _S883 = stream(address_4, variable_4 & 2147483647U);
        Random _S884 = pcg(_S883);
        if(_S881)
        {
            Random _S885 = pcg(_S884.state);
            return Random_x24init_0(address_4, _S885.value);
        }
        return Random_x24init_0(address_4, _S884.value);
    }
    uint _S886 = _slang_select(_S881, 16U,0U);
    float _S887 = noiseValue_0(_S880 >> _S886);
    return Random_x24init_0(address_4, _S887);
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_10, float3  radiance_1, float density_3, uint random_state_7)
{
    TreeSample _S888;
    (&_S888)->dir = dir_10;
    (&_S888)->radiance = radiance_1;
    (&_S888)->density = density_3;
    (&_S888)->random_state = random_state_7;
    return _S888;
}

__device__ uint pickChild(LightNode first_2, LightNode second_1, float3  p_8, float3  normal_4, float * pick_0, float * probability_3)
{
    float _S889 = importance(first_2, p_8, normal_4);
    float _S890 = importance(second_1, p_8, normal_4);
    float2  _S891 = make_float2 (_S889, _S890);
    bool _S892 = _S889 == 0.0f;
    bool _S893;
    if(_S892)
    {
        _S893 = _S890 == 0.0f;
    }
    else
    {
        _S893 = false;
    }
    if(_S893)
    {
        return 2U;
    }
    float _S894 = _S889 + _S890;
    bool _S895 = _S890 > 0.0f;
    if(_S895)
    {
        _S893 = (*pick_0 * _S894) >= _S889;
    }
    else
    {
        _S893 = false;
    }
    uint _S896 = uint(_S893);
    float _S897 = (F32_min(((*pick_0 * _S894 - float(_S896) * _S889) / _slang_vector_get_element(_S891, _S896)), (0.99999994039535522f)));
    *pick_0 = _S897;
    float _S898 = *probability_3 * (_slang_vector_get_element(_S891, _S896) / _S894);
    *probability_3 = _S898;
    return _S896;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_9, float u1_0, float u2_0)
{
    float3  _S899 = center_1 - p_9;
    float _S900 = radius_1 * radius_1 / dot_0(_S899, _S899);
    float _S901 = u1_0 * _S900 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S900), (0.0f)))))));
    float _S902 = 2.0f * u1_0;
    bool _S903 = _S900 >= 1.0f;
    float _S904 = _slang_select(_S903, _S902,_S901);
    float _S905 = (F32_sqrt(((F32_max((_S904 * (2.0f - _S904)), (0.0f))))));
    float _S906 = 6.28318548202514648f * u2_0;
    float3  _S907 = make_float3 (_S905 * (F32_cos((_S906))), 1.0f - _S904, _S905 * (F32_sin((_S906))));
    float3  _S908 = ((((_S899)) * make_float3(rnorm3df(((_S899)).x, ((_S899)).y, ((_S899)).z))));
    float3  _S909 = tangentToWorld(_S907, _S908);
    return _S909;
}

__device__ float3  pointLightRadiance(float3  color_3, float intensity_0, float radius_2)
{
    return color_3 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S910 = center_2 - ray_1->origin;
    float3  _S911 = ray_1->unit_direction;
    float _S912 = dot_0(_S910, ray_1->unit_direction);
    float3  _S913 = _S910 - make_float3 (_S912) * _S911;
    float _S914 = dot_0(_S913, _S913);
    float _S915 = radius_3 * radius_3;
    bool _S916 = _S914 > _S915;
    if(_S916)
    {
        return 4.294967296e+09f;
    }
    float _S917 = (F32_sqrt((_S915 - _S914)));
    float _S918 = _S912 - _S917;
    float _S919 = _S912 + _S917;
    bool _S920 = _S918 > 0.0000152587890625f;
    bool _S921;
    if(_S920)
    {
        _S921 = _S918 < max_len_0;
    }
    else
    {
        _S921 = false;
    }
    if(_S921)
    {
        return _S918;
    }
    bool _S922 = _S919 > 0.0000152587890625f;
    if(_S922)
    {
        _S921 = _S919 < max_len_0;
    }
    else
    {
        _S921 = false;
    }
    if(_S921)
    {
        return _S919;
    }
    return 4.294967296e+09f;
}

static __device__ float3  mul_0(float3  left_2, Matrix<float, 3, 3>  right_1)
{
    float3  result_7;
    int j_3 = int(0);
    for(;;)
    {
        if(j_3 < int(3))
        {
        }
        else
        {
            break;
        }
        int i_18 = int(0);
        float sum_0 = 0.0f;
        for(;;)
        {
            if(i_18 < int(3))
            {
            }
            else
            {
                break;
            }
            float sum_1 = sum_0 + _slang_vector_get_element(left_2, i_18) * _slang_vector_get_element(right_1.rows[i_18], j_3);
            i_18 = i_18 + int(1);
            sum_0 = sum_1;
        }
        *_slang_vector_get_element_ptr(&result_7, j_3) = sum_0;
        j_3 = j_3 + int(1);
    }
    return result_7;
}

static __device__ float3  emitted_0(float3  emissive_0, float3  dir_11, float3  n_9)
{
    float _S923 = sign_0(dot_0(- dir_11, n_9));
    float3  _S924 = emissive_0 * make_float3 ((F32_max((_S923), (0.0f))));
    bool _S925 = ((true));
    float3  _S926 = _slang_select(_S925, emissive_0,_S924);
    return _S926;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_3, float3  geometry_n_2, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S927 = draw(init_random_state_1, 4U);
    float3  _S928 = make_float3 (0.0f);
    TreeSample _S929 = TreeSample_x24init_0(_S928, _S928, 0.0f, init_random_state_1);
    TreeSample sample_0 = _S929;
    float3  _S930 = _slang_select(sided_0, _S928,smooth_n_3);
    float3  _S931 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_3;
    float pick_1 = _S927.value;
    float probability_4 = 1.0f;
    uint n_10 = 0U;
    for(;;)
    {
        uint4  _S932 = (fcptLightNode((n_10)));
        if((_S932.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S933 = (fcptLightSecond((n_10)));
        uint _S934 = n_10 + 1U;
        LightNode _S935 = (fcptLightBounds((_S934)));
        LightNode _S936 = (fcptLightBounds((_S933)));
        uint _S937 = pickChild(_S935, _S936, origin_4, _S930, &pick_1, &probability_4);
        bool _S938 = _S937 > 1U;
        if(_S938)
        {
            return sample_0;
        }
        bool _S939 = _S937 == 1U;
        uint _S940 = _slang_select(_S939, _S933,_S934);
        n_10 = _S940;
    }
    bool _S941 = n_10 == 0U;
    bool _S942;
    if(_S941)
    {
        LightNode _S943 = (fcptLightBounds((0U)));
        float _S944 = importance(_S943, origin_4, _S930);
        _S942 = !(_S944 > 0.0f);
    }
    else
    {
        _S942 = false;
    }
    if(_S942)
    {
        return sample_0;
    }
    uint4  _S945 = (fcptLightNode((n_10)));
    bool _S946 = (fcptLampsUsed());
    if(_S946)
    {
        _S942 = (_S945.x) == 2U;
    }
    else
    {
        _S942 = false;
    }
    uint _S947 = _S945.w;
    bool _S948 = (fcptLampsUsed());
    uint _S949 = _slang_select(_S948, _S947,0U);
    float2  _S950 = make_float2 (0.0f);
    FKHit _S951 = Hit_x24init_0(_S950, 4294967295U, 0U, 0U, 0.0f);
    bool _S952;
    if(_S942)
    {
        _S952 = _S949 == 0U;
    }
    else
    {
        _S952 = false;
    }
    float3  start_2;
    float3  lift_n_0;
    float3  shadow_1;
    float3  emitter_point_0;
    FKHit emitter_0;
    if(_S952)
    {
        uint _S953 = _S945.y;
        FKLight _S954 = (fcptLight((_S953)));
        if(sided_0)
        {
            float _S955 = sign_0(dot_0(geometry_n_2, _S954.position - origin_4));
            float3  lift_n_1 = smooth_n_3 * make_float3 (_S955);
            float3  _S956 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            start_2 = _S956;
            lift_n_0 = lift_n_1;
        }
        else
        {
            start_2 = _S931;
            lift_n_0 = smooth_n_3;
        }
        bool _S957 = (_S954.variance) == 0.0f;
        if(_S957)
        {
            float3  _S958 = _S954.position - start_2;
            float3  _S959 = ((((_S958)) * make_float3(rnorm3df(((_S958)).x, ((_S958)).y, ((_S958)).z))));
            (&sample_0)->dir = _S959;
            float3  _S960 = _S954.color * make_float3 (_S954.intensity) / make_float3 (dot_0(_S958, _S958) * probability_4);
            (&sample_0)->radiance = _S960;
            shadow_1 = _S958;
            emitter_0 = _S951;
            emitter_point_0 = _S928;
        }
        else
        {
            float2  _S961 = drawPair(init_random_state_1, 5U);
            float3  _S962 = sampleSphere(_S954.position, _S954.variance, start_2, _S961.x, _S961.y);
            (&sample_0)->dir = _S962;
            float _S963 = sphereDensity(_S954.position, _S954.variance, start_2);
            float _S964 = probability_4 * _S963;
            (&sample_0)->density = _S964;
            float3  _S965 = pointLightRadiance(_S954.color, _S954.intensity, _S954.variance);
            float3  _S966 = _S965 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S966;
            FKRay _S967 = Ray_x24init_0(start_2, (&sample_0)->dir);
            float _S968 = raySphere_0(_S954.position, _S954.variance, &_S967, 4.294967296e+09f);
            float3  shadow_2 = (&sample_0)->dir * make_float3 (_S968);
            FKHit _S969 = Hit_x24init_0(_S950, _S953, 0U, 1U, 0.0f);
            float3  _S970 = start_2 + shadow_2;
            shadow_1 = shadow_2;
            emitter_0 = _S969;
            emitter_point_0 = _S970;
        }
    }
    else
    {
        bool _S971 = !_S942;
        uint triangle_index_3;
        if(_S971)
        {
            uint _S972 = (fcptTriangleOffset((_S945.y)));
            uint _S973 = _S972 + _S945.z;
            triangle_index_3 = _S973;
        }
        else
        {
            triangle_index_3 = 4294967295U;
        }
        bool _S974 = _S949 == 3U;
        if(_S974)
        {
            _S952 = sided_0;
        }
        else
        {
            _S952 = false;
        }
        if(_S952)
        {
            FKLight _S975 = (fcptLight((_S945.y)));
            float _S976 = sign_0(dot_0(geometry_n_2, _S975.position - origin_4));
            float3  lift_n_2 = smooth_n_3 * make_float3 (_S976);
            float3  _S977 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            start_2 = _S977;
            lift_n_0 = lift_n_2;
        }
        else
        {
            start_2 = _S931;
            lift_n_0 = smooth_n_3;
        }
        Matrix<float, 3, 3>  _S978 = lightShape_0(_S945, triangle_index_3, _S949, start_2);
        float2  _S979 = drawPair(init_random_state_1, 5U);
        float _S980 = (F32_sqrt((_S979.x)));
        float _S981 = _S979.y;
        float2  _S982 = make_float2 (_S980 * (1.0f - _S981), _S980 * _S981);
        bool _S983 = _S949 == 1U;
        float2  uv_1;
        if(_S983)
        {
            float2  _S984 = make_float2 (2.0f) * _S979 - make_float2 (1.0f);
            uv_1 = _S984;
        }
        else
        {
            bool _S985 = _S949 >= 2U;
            if(_S985)
            {
                float _S986 = 6.28318548202514648f * _S981;
                float2  _S987 = make_float2 (_S980) * make_float2 ((F32_cos((_S986))), (F32_sin((_S986))));
                uv_1 = _S987;
            }
            else
            {
                uv_1 = _S982;
            }
        }
        float _S988 = 1.0f - uv_1.x - uv_1.y;
        float _S989 = 1.0f - _S980;
        bool _S990 = _S949 == 0U;
        float _S991 = _slang_select(_S990, _S989,_S988);
        float3  _S992 = mul_0(make_float3 (_S991, uv_1.x, uv_1.y), _S978);
        float3  _S993 = cross_0(_S978.rows[int(1)] - _S978.rows[int(0)], _S978.rows[int(2)] - _S978.rows[int(0)]);
        if(_S942)
        {
            _S952 = !((dot_0(_S993, _S992 - origin_4)) > 0.0f);
        }
        else
        {
            _S952 = false;
        }
        if(_S952)
        {
            return sample_0;
        }
        if(sided_0)
        {
            float _S994 = sign_0(dot_0(geometry_n_2, _S992 - origin_4));
            float3  _S995 = smooth_n_3 * make_float3 (_S994);
            float3  _S996 = _slang_select(_S974, lift_n_0,_S995);
            float3  _S997 = origin_4 + make_float3 (geometry_offset_1) * _S996;
            start_2 = _S997;
            lift_n_0 = _S996;
        }
        else
        {
            bool _S998 = !((dot_0(smooth_n_3, _S992 - origin_4)) > 0.0f);
            if(_S998)
            {
                return sample_0;
            }
        }
        FKHit _S999 = Hit_x24init_0(uv_1, _S945.y, triangle_index_3, uint(_S942), 0.0f);
        float3  _S1000 = _S992 - start_2;
        float3  _S1001 = ((((_S1000)) * make_float3(rnorm3df(((_S1000)).x, ((_S1000)).y, ((_S1000)).z))));
        (&sample_0)->dir = _S1001;
        float _S1002 = probability_4;
        float _S1003 = _slang_select(_S983, 8.0f,1.0f);
        bool _S1004 = _S949 >= 2U;
        float _S1005 = _slang_select(_S1004, 6.28318548202514648f,_S1003);
        float _S1006 = solidAngle(_S1002, _S993 * make_float3 (_S1005), _S1000);
        (&sample_0)->density = _S1006;
        shadow_1 = _S1000;
        emitter_0 = _S999;
        emitter_point_0 = _S992;
    }
    FKHit _S1007 = emitter_0;
    float3  _S1008 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, init_random_state_1, &_S1007);
    bool _S1009 = (emitter_0.instance_index) != 4294967295U;
    if(_S1009)
    {
        bool _S1010 = (fcptShadowFirst());
        bool _S1011 = !_S1010;
        if(_S1011)
        {
            _S942 = true;
        }
        else
        {
            _S942 = !all_1(_S1008 == _S928);
        }
    }
    else
    {
        _S942 = false;
    }
    if(_S942)
    {
        FKSurface _S1012 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (init_random_state_1), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S1012.random_state;
        float3  _S1013 = emitted_0(_S1012.material.emissive, (&sample_0)->dir, _S1012.smooth_n);
        float3  _S1014 = _slang_select(_S1012.skip, _S928,_S1013);
        float3  _S1015 = _S1014 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S1015;
    }
    float3  _S1016 = (&sample_0)->radiance * _S1008;
    bool _S1017 = all_1(_S1008 == _S928);
    float3  _S1018 = _slang_select(_S1017, _S928,_S1016);
    (&sample_0)->radiance = _S1018;
    return sample_0;
}

struct NEEVertex
{
    bool none;
    float pdf;
    float3  origin;
    float3  smooth_n;
    float3  start;
};

__device__ float powerHeuristic(float a_6, float b_1)
{
    float _S1019 = 1.0f / (1.0f + b_1 / a_6 * (b_1 / a_6));
    bool _S1020 = b_1 > 0.0f;
    float _S1021 = _slang_select(_S1020, _S1019,1.0f);
    return _S1021;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_0, float3  light_point_1)
{
    bool _S1022 = vertex_0->none;
    if(_S1022)
    {
        return 1.0f;
    }
    uint _S1023 = (fcptLightSlot((*hit_0)));
    float _S1024 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S1023, light_point_1);
    float _S1025 = powerHeuristic(vertex_0->pdf, _S1024);
    return _S1025;
}

struct Selection
{
    Reservoir r;
    float w_sum;
    float3  color;
    uint random_state;
    float3  glow;
    bool sums;
    float2  clamps;
};

static __device__ Domain Domain_x24init_0(float3  x0_0, float3  x1_0, FKHit * hit_1, float width_0, float spread_0, float2  raster_0)
{
    Domain _S1026;
    (&_S1026)->x0 = x0_0;
    (&_S1026)->x1 = x1_0;
    (&_S1026)->hit = *hit_1;
    (&_S1026)->width = width_0;
    (&_S1026)->spread = spread_0;
    (&_S1026)->raster = raster_0;
    return _S1026;
}

static __device__ bool nextPath_0(Selection * sel_0, float scale_3, float3  seen_2, Reservoir * r_4, Domain * path_1)
{
    Reservoir _S1027 = (Reservoir{});
    *r_4 = _S1027;
    float3  _S1028 = make_float3 (0.0f);
    float2  _S1029 = make_float2 (0.0f);
    FKHit _S1030 = Hit_x24init_0(_S1029, 0U, 0U, 0U, 0.0f);
    Domain _S1031 = Domain_x24init_0(_S1028, _S1028, &_S1030, 0.0f, 0.0f, _S1029);
    *path_1 = _S1031;
    float3  color_4 = seen_2;
    float w_14 = 1.0f;
    for(;;)
    {
        uint _S1032 = (fcptSamples());
        float3  _S1033 = color_4 + sel_0->glow / make_float3 (float(_S1032));
        color_4 = _S1033;
        fcptStorePathColor((sel_0->random_state), (make_float4 ((color_4 + sel_0->color).x, (color_4 + sel_0->color).y, (color_4 + sel_0->color).z, w_14)));
        sel_0->color = _S1028;
        sel_0->glow = _S1028;
        color_4 = _S1028;
        uint _S1034 = (fcptTakeItem());
        sel_0->random_state = _S1034;
        bool _S1035 = (sel_0->random_state) == 4294967295U;
        if(_S1035)
        {
            return false;
        }
        uint2  _S1036 = (fcptRenderSize());
        uint _S1037 = _S1036.x;
        uint _S1038 = _S1037 * _S1036.y;
        uint _S1039 = sel_0->random_state % _S1038;
        uint _S1040 = _S1039 % _S1037;
        int _S1041 = int(_S1040);
        uint _S1042 = _S1039 / _S1037;
        int2  _S1043 = make_int2 (_S1041, int(_S1042));
        Domain dom_2 = _S1031;
        bool _S1044 = (fcptCurrentDomain((_S1043), (&dom_2)));
        float _S1045 = _slang_select(_S1044, 1.0f,0.0f);
        uint _S1046 = (fcptFrame());
        uint _S1047 = sel_0->random_state / _S1038;
        uint _S1048 = _S1046 + _S1047;
        bool _S1049 = _S1045 > 0.0f;
        bool _S1050;
        if(_S1049)
        {
            Domain _S1051 = dom_2;
            bool _S1052 = beginPath_0(_S1043, _S1039, _S1048, &_S1051, scale_3, r_4, path_1, &color_4);
            _S1050 = _S1052;
        }
        else
        {
            _S1050 = false;
        }
        if(_S1050)
        {
            return true;
        }
        w_14 = _S1045;
    }
}

static __device__ bool regenerating_0(bool sums_0)
{
    bool _S1053;
    if(sums_0)
    {
        bool _S1054 = (fcptRegenerates());
        _S1053 = _S1054;
    }
    else
    {
        _S1053 = false;
    }
    if(_S1053)
    {
        uint _S1055 = (fcptSamples());
        _S1053 = _S1055 == 1U;
    }
    else
    {
        _S1053 = false;
    }
    return _S1053;
}

struct Vertex
{
    bool rough;
    uint lobe;
    float pdf;
    float cos;
    bool inside;
};

static __device__ Shift Shift_x24init_0(float3  f_5, float jac_0)
{
    Shift _S1056;
    (&_S1056)->f = f_5;
    (&_S1056)->jac = jac_0;
    return _S1056;
}

__device__ float3  pathColor(float3  f_6, float3  weight_0, float wavelength_5)
{
    bool _S1057 = wavelength_5 > 0.0f;
    if(_S1057)
    {
        float _S1058 = upsample(f_6, wavelength_5);
        return weight_0 * make_float3 (_S1058);
    }
    return f_6;
}

static __device__ uint extractBits_0(uint e_2, uint offset_2, uint count_3)
{
    return (e_2 >> offset_2) & ((1U << count_3) - 1U);
}

__device__ float3  safeDivide(float3  a_7, float3  b_2)
{
    float3  _S1059 = a_7 / b_2;
    float3  _S1060 = make_float3 (0.0f);
    bool3  _S1061 = b_2 == _S1060;
    float3  _S1062 = _slang_select(_S1061, _S1060,_S1059);
    return _S1062;
}

__device__ uint suffixBounces(uint counts_0, uint before_0, bool escaped_0, bool blurs_0)
{
    uint _S1063 = (counts_0 & 545392672U) >> 5U;
    uint _S1064 = _slang_select(escaped_0, _S1063,0U);
    uint _S1065 = (counts_0 & 3749574623U) - _S1064 - before_0;
    uint _S1066 = extractBits_0(before_0, 24U, 5U);
    uint _S1067 = insertBits_0(_S1065, _S1066, 24U, 5U);
    uint _S1068 = _slang_select(blurs_0, 1U,0U);
    uint _S1069 = insertBits_0(_S1067, _S1068, 31U, 1U);
    return _S1069;
}

__device__ Reservoir withEnd(Reservoir r_5, uint end_type_0, uint end_0, float3  f_7, uint counts_1)
{
    Reservoir candidate_0 = r_5;
    uint _S1070 = insertBits_0(r_5.path, end_0, 0U, 5U);
    uint _S1071 = insertBits_0(_S1070, end_type_0, 12U, 3U);
    (&candidate_0)->path = _S1071;
    (&candidate_0)->f = f_7;
    uint _S1072 = counts_1 & 8255455U;
    bool _S1073 = end_type_0 == 1U;
    bool _S1074;
    if(_S1073)
    {
        _S1074 = true;
    }
    else
    {
        _S1074 = end_type_0 == 2U;
    }
    if(_S1074)
    {
        _S1074 = true;
    }
    else
    {
        _S1074 = end_type_0 == 3U;
    }
    bool _S1075 = _S1072 == 0U;
    if(_S1075)
    {
        _S1074 = true;
    }
    else
    {
        if(_S1074)
        {
            _S1074 = (_S1072 & 4294700990U) == 0U;
        }
        else
        {
            _S1074 = false;
        }
        if(_S1074)
        {
            _S1074 = (_S1072 & (_S1072 - 1U)) == 0U;
        }
        else
        {
            _S1074 = false;
        }
    }
    uint _S1076 = _slang_select(_S1074, 1U,0U);
    uint _S1077 = insertBits_0(r_5.bounces, _S1076, 30U, 1U);
    (&candidate_0)->bounces = _S1077;
    return candidate_0;
}

static __device__ float3  abs_0(float3  x_18)
{
    float3  result_8;
    int i_19 = int(0);
    for(;;)
    {
        if(i_19 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_8, i_19) = (F32_abs((_slang_vector_get_element(x_18, i_19))));
        i_19 = i_19 + int(1);
    }
    return result_8;
}

__device__ float resamplingTarget(float3  f_8)
{
    float _S1078 = rgb_to_greyscale(abs_0(f_8));
    return _S1078;
}

static __device__ bool3  isfinite_0(float3  x_19)
{
    bool3  result_9;
    int i_20 = int(0);
    for(;;)
    {
        if(i_20 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_9, i_20) = (F32_isfinite((_slang_vector_get_element(x_19, i_20))));
        i_20 = i_20 + int(1);
    }
    return result_9;
}

__device__ float3  clampContribution(float3  color_5, float clamp_2)
{
    float3  _S1079 = make_float3 (0.0f);
    bool3  _S1080 = isfinite_0(color_5);
    float3  _S1081 = _slang_select(_S1080, color_5,_S1079);
    float _S1082 = (F32_abs((_S1081.x))) + (F32_abs((_S1081.y))) + (F32_abs((_S1081.z)));
    float _S1083 = 3.0f * clamp_2;
    float _S1084 = _S1083 / _S1082;
    bool _S1085 = clamp_2 > 0.0f;
    bool _S1086;
    if(_S1085)
    {
        _S1086 = _S1082 > _S1083;
    }
    else
    {
        _S1086 = false;
    }
    float _S1087 = _slang_select(_S1086, _S1084,1.0f);
    return _S1081 * make_float3 (_S1087);
}

__device__ void offer(Selection * sel_1, Reservoir candidate_1, float3  weight_1)
{
    float _S1088 = resamplingTarget(weight_1);
    bool _S1089 = _S1088 > 0.0f;
    bool _S1090;
    if(_S1089)
    {
        _S1090 = _S1088 < 3.00000000549775576e+38f;
    }
    else
    {
        _S1090 = false;
    }
    bool _S1091 = !_S1090;
    if(_S1091)
    {
        return;
    }
    uint _S1092 = extractBits_0(candidate_1.bounces, 30U, 1U);
    bool _S1093 = _S1092 == 1U;
    float _S1094 = sel_1->clamps.y;
    float _S1095 = sel_1->clamps.x;
    float _S1096 = _slang_select(_S1093, _S1095,_S1094);
    float3  clamped_0 = clampContribution(weight_1, _S1096);
    bool _S1097 = sel_1->sums;
    if(_S1097)
    {
        float3  _S1098 = sel_1->color + clamped_0;
        sel_1->color = _S1098;
        return;
    }
    float _S1099 = sel_1->w_sum + _S1088;
    sel_1->w_sum = _S1099;
    float3  _S1100 = sel_1->color + clamped_0;
    sel_1->color = _S1100;
    Random _S1101 = pcg(sel_1->random_state);
    sel_1->random_state = _S1101.state;
    bool _S1102 = (_S1101.value * sel_1->w_sum) <= _S1088;
    if(_S1102)
    {
        sel_1->r = candidate_1;
    }
    return;
}

static __device__ Shift escape_0(Reservoir * r_6, bool replay_0, uint stop_0, uint rc_0, uint end_1, uint end_type_1, float scale_4, uint strata_0, Reservoir * chain_0, float3  chain_throughput_0, uint b_3, FKRay * ray_2, float3  throughput_0, float density_4, Vertex * prev_0, NEEVertex * nee_vertex_0, float sky_pdf_0, float3  spectral_weight_0, float wavelength_6, uint counts_2, bool blurs_1, Selection * sel_2)
{
    Shift _S1103 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
    bool _S1104 = !nee_vertex_0->none;
    float _S1105 = _slang_select(_S1104, sky_pdf_0,0.0f);
    float3  _S1106 = ray_2->unit_direction;
    float _S1107 = escapeWeight_0(_S1105, ray_2->unit_direction);
    uint _S1108 = prev_0->lobe;
    bool _S1109 = (fcptFlagsEscapes());
    float3  _S1110 = environment_0(_S1106, b_3, (prev_0->lobe) | _slang_select(_S1109, 8U,0U));
    float3  _S1111 = pathColor(throughput_0 * _S1110, spectral_weight_0, wavelength_6);
    if(replay_0)
    {
        bool _S1112 = b_3 == stop_0;
        bool _S1113;
        if(_S1112)
        {
            _S1113 = rc_0 == 3U;
        }
        else
        {
            _S1113 = false;
        }
        if(_S1113)
        {
            return Shift_x24init_0(_S1111 * make_float3 (_S1107) / make_float3 (r_6->jac), density_4 / r_6->jac);
        }
        bool _S1114 = rc_0 == 0U;
        if(_S1114)
        {
            _S1113 = end_type_1 == 3U;
        }
        else
        {
            _S1113 = false;
        }
        if(_S1113)
        {
            _S1113 = b_3 == end_1;
        }
        else
        {
            _S1113 = false;
        }
        if(_S1113)
        {
            _S1113 = !prev_0->rough;
        }
        else
        {
            _S1113 = false;
        }
        if(_S1113)
        {
            return Shift_x24init_0(_S1111 * make_float3 (_S1107), 1.0f);
        }
        return _S1103;
    }
    Reservoir candidate_2 = *chain_0;
    uint _S1115 = chain_0->path;
    uint _S1116 = extractBits_0(chain_0->path, 10U, 2U);
    bool _S1117 = _S1116 == 1U;
    if(_S1117)
    {
        uint _S1118 = extractBits_0(_S1115, 5U, 5U);
        bool _S1119 = _S1118 == b_3;
        float _S1120 = _slang_select(_S1119, 1.0f,_S1107);
        float3  _S1121 = safeDivide(_S1111 * make_float3 (_S1120), chain_throughput_0);
        (&candidate_2)->radiance = _S1121;
        uint _S1122 = suffixBounces(counts_2, chain_0->bounces, true, blurs_1);
        (&candidate_2)->bounces = _S1122;
    }
    else
    {
        bool _S1123 = prev_0->rough;
        if(_S1123)
        {
            uint _S1124 = insertBits_0(strata_0, b_3 + 1U, 5U, 5U);
            uint _S1125 = insertBits_0(_S1124, 3U, 10U, 2U);
            uint _S1126 = insertBits_0(_S1125, _S1108, 15U, 3U);
            bool _S1127 = prev_0->inside;
            uint _S1128 = _slang_select(_S1127, 1U,0U);
            uint _S1129 = insertBits_0(_S1126, _S1128, 22U, 1U);
            (&candidate_2)->path = _S1129;
            (&candidate_2)->jac = prev_0->pdf;
            (&candidate_2)->dir = _S1106;
        }
    }
    float3  _S1130 = _S1111 * make_float3 (_S1107);
    Reservoir _S1131 = withEnd(candidate_2, 3U, b_3, _S1130, counts_2);
    offer(sel_2, _S1131, _S1130 * make_float3 (scale_4) / make_float3 (density_4));
    return _S1103;
}

__device__ Reservoir finalize(Selection sel_3, float c_2)
{
    Reservoir r_7 = sel_3.r;
    float _S1132 = resamplingTarget((&r_7)->f);
    float _S1133 = sel_3.w_sum / _S1132;
    bool _S1134 = _S1132 > 0.0f;
    float _S1135 = _slang_select(_S1134, _S1133,0.0f);
    (&r_7)->w = _S1135;
    (&r_7)->c = c_2;
    return r_7;
}

static __device__ void restir_initial_regen_0(uint3  global_invocation_id_0)
{
    uint2  _S1136 = uint2 {global_invocation_id_0.x, global_invocation_id_0.y};
    int2  _S1137 = make_int2 ((int)_S1136.x, (int)_S1136.y);
    float3  _S1138 = make_float3 (0.0f);
    float2  _S1139 = make_float2 (0.0f);
    FKHit _S1140 = Hit_x24init_0(_S1139, 0U, 0U, 0U, 0.0f);
    Domain _S1141 = Domain_x24init_0(_S1138, _S1138, &_S1140, 0.0f, 0.0f, _S1139);
    Domain dom_3 = _S1141;
    uint _S1142 = global_invocation_id_0.x;
    uint2  _S1143 = (fcptRenderSize());
    uint _S1144 = _S1142 + _S1143.x * global_invocation_id_0.y;
    bool _S1145 = (fcptCurrentDomain((_S1137), (&dom_3)));
    bool _S1146 = !_S1145;
    if(_S1146)
    {
        Reservoir _S1147 = (Reservoir{});
        fcptStoreReservoirInitial((_S1137), (_S1147), ((&dom_3)->hit));
        fcptStorePathColor((_S1144), (make_float4 (0.0f)));
        return;
    }
    uint _S1148 = (fcptFrame());
    uint _S1149 = hash(_S1148);
    uint _S1150 = stream(_S1149, _S1144);
    Selection _S1151 = (Selection{});
    Selection initial_0 = _S1151;
    (&initial_0)->random_state = _S1144;
    (&initial_0)->sums = true;
    float _S1152 = (fcptClampDirect());
    float _S1153 = (fcptClampIndirect());
    float2  _S1154 = make_float2 (_S1152, _S1153);
    uint _S1155 = (fcptSamples());
    float2  _S1156 = _S1154 / make_float2 (float(_S1155));
    (&initial_0)->clamps = _S1156;
    uint _S1157 = stream(_S1150, 0U);
    (&(&initial_0)->r)->seed = _S1157;
    FKHit _S1158 = (&dom_3)->hit;
    uint _S1159 = (fcptSamples());
    float _S1160 = 1.0f / float(_S1159);
    float3  seen_3 = _S1138;
    uint _S1161 = (fcptFrame());
    Domain _S1162 = dom_3;
    Reservoir r_8;
    Domain path_2;
    bool _S1163 = beginPath_0(_S1137, _S1144, _S1161, &_S1162, _S1160, &r_8, &path_2, &seen_3);
    bool _S1164;
    if(_S1163)
    {
        _S1164 = ((&(&initial_0)->r)->seed) == ((&r_8)->seed);
    }
    else
    {
        _S1164 = false;
    }
    FKHit hit_2;
    if(_S1164)
    {
        FKHit _S1165 = (&path_2)->hit;
        hit_2 = _S1165;
    }
    else
    {
        hit_2 = _S1158;
    }
    if(_S1163)
    {
        _S1164 = true;
    }
    else
    {
        bool _S1166 = nextPath_0(&initial_0, _S1160, seen_3, &r_8, &path_2);
        _S1164 = _S1166;
    }
    if(_S1164)
    {
        Shift _S1167 = (fcptWalkRegen((path_2), (r_8), (_S1160), (&initial_0)));
    }
    Reservoir _S1168 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S1137), (_S1168), (hit_2));
    return;
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_3, float3  origin_5, float3  smooth_n_4, float3  start_3)
{
    NEEVertex _S1169;
    (&_S1169)->none = none_0;
    (&_S1169)->pdf = pdf_3;
    (&_S1169)->origin = origin_5;
    (&_S1169)->smooth_n = smooth_n_4;
    (&_S1169)->start = start_3;
    return _S1169;
}

static __device__ Vertex Vertex_x24init_0(bool rough_1, uint lobe_1, float pdf_4, float cos_0, bool inside_0)
{
    Vertex _S1170;
    (&_S1170)->rough = rough_1;
    (&_S1170)->lobe = lobe_1;
    (&_S1170)->pdf = pdf_4;
    (&_S1170)->cos = cos_0;
    (&_S1170)->inside = inside_0;
    return _S1170;
}

__device__ uint noiseAddress(uint origin_6, uint bounce_0)
{
    uint2  _S1171 = make_uint2 (origin_6 & 2047U, (origin_6 >> 11U) & 2047U);
    uint _S1172 = 64U + bounce_0 * 17U;
    uint _S1173 = (fkBlueNoiseSize());
    uint2  _S1174 = noiseOffset(_S1172, _S1173);
    uint2  _S1175 = (_S1171 + _S1174) & make_uint2 (2047U);
    uint _S1176 = ((_S1175.x) | ((_S1175.y) << 11U)) | ((origin_6 >> 23U) << 23U);
    bool _S1177 = bounce_0 == 0U;
    uint _S1178 = _slang_select(_S1177, 4194304U,0U);
    return _S1176 | _S1178;
}

__device__ bool withinLimits(uint counts_3, uint limits_0)
{
    return (((limits_0 | 545392672U) - (counts_3 & 3749574623U)) & 545392672U) == 545392672U;
}

static __device__ float3  exp_0(float3  x_20)
{
    float3  result_10;
    int i_21 = int(0);
    for(;;)
    {
        if(i_21 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_10, i_21) = (F32_exp((_slang_vector_get_element(x_20, i_21))));
        i_21 = i_21 + int(1);
    }
    return result_10;
}

static __device__ float3  flightWeight_0(float3  scatter_0, float3  extinction_0, float distance_1, bool scatters_0)
{
    float3  _S1179 = exp_0(- scatter_0 * make_float3 (distance_1));
    float3  _S1180 = make_float3 (3.0f) * exp_0(- extinction_0 * make_float3 (distance_1));
    float3  _S1181 = _S1180 / make_float3 (_S1179.x + _S1179.y + _S1179.z);
    float3  _S1182 = scatter_0 * _S1180 / make_float3 (dot_0(scatter_0, _S1179));
    float3  _S1183 = _slang_select(scatters_0, _S1182,_S1181);
    return _S1183;
}

static __device__ uint arrivalLobe_0(uint b_4, uint prev_lobe_0)
{
    bool _S1184 = b_4 > 0U;
    uint _S1185 = _slang_select(_S1184, prev_lobe_0,3U);
    return _S1185;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_1, uint depth_3, uint lobe_2, bool surface_4, float length_2, float width_1, FKHit * own_0, bool fiber_0)
{
    ShadowContext _S1186;
    (&_S1186)->extinction_behind = extinction_behind_0;
    (&_S1186)->extinction_front = extinction_front_0;
    (&_S1186)->fillings = fillings_0;
    (&_S1186)->side = side_1;
    (&_S1186)->depth = depth_3;
    (&_S1186)->lobe = lobe_2;
    (&_S1186)->surface = surface_4;
    (&_S1186)->length = length_2;
    (&_S1186)->width = width_1;
    (&_S1186)->own = *own_0;
    (&_S1186)->fiber = fiber_0;
    return _S1186;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1187 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1187)
    {
        return 0.07957746833562851f;
    }
    float _S1188 = g_0 * g_0;
    float _S1189 = 1.0f + _S1188 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1188) * 0.25f * 0.31830987334251404f / (_S1189 * (F32_sqrt((_S1189))));
}

__device__ bool blurs(float filter_0, float min_pdf_0)
{
    bool _S1190 = filter_0 < 4.294967296e+09f;
    bool _S1191;
    if(_S1190)
    {
        _S1191 = (filter_0 * min_pdf_0) < 1.0f;
    }
    else
    {
        _S1191 = false;
    }
    return _S1191;
}

__device__ float survivalProbability(float3  throughput_1, float density_5)
{
    return (F32_min(((F32_max(((F32_max((throughput_1.x), ((F32_max((throughput_1.y), (throughput_1.z)))))) / density_5), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_8)
{
    float2  _S1192 = drawPair(random_state_8, 11U);
    float _S1193 = 1.0f - 2.0f * _S1192.x;
    float _S1194 = (F32_sqrt(((F32_max((1.0f - _S1193 * _S1193), (0.0f))))));
    float _S1195 = 6.28318548202514648f * _S1192.y;
    return make_float3 (_S1194 * (F32_cos((_S1195))), _S1194 * (F32_sin((_S1195))), _S1193);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_12, uint random_state_9, float * pdf_5)
{
    bool _S1196 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1196)
    {
        *pdf_5 = 0.07957746833562851f;
        float3  _S1197 = isotropic_0(random_state_9);
        return _S1197;
    }
    float2  _S1198 = drawPair(random_state_9, 11U);
    float _S1199 = g_1 * g_1;
    float _S1200 = 2.0f * g_1;
    float _S1201 = (1.0f - _S1199) / (1.0f - g_1 + _S1200 * _S1198.x);
    float _S1202 = clamp_0((1.0f + _S1199 - _S1201 * _S1201) / _S1200, -1.0f, 1.0f);
    float _S1203 = (F32_sqrt(((F32_max((1.0f - _S1202 * _S1202), (0.0f))))));
    float _S1204 = 6.28318548202514648f * _S1198.y;
    float _S1205 = phaseHG_0(g_1, _S1202);
    *pdf_5 = _S1205;
    float3  _S1206 = tangentToWorld(make_float3 (_S1203 * (F32_cos((_S1204))), _S1202, _S1203 * (F32_sin((_S1204)))), dir_12);
    float3  _S1207 = ((((_S1206)) * make_float3(rnorm3df(((_S1206)).x, ((_S1206)).y, ((_S1206)).z))));
    return _S1207;
}

__device__ uint counted(uint counts_4, uint kind_0)
{
    uint _S1208 = 1U << kind_0;
    uint _S1209 = extractBits_0(counts_4, kind_0, 5U);
    bool _S1210 = _S1209 < 31U;
    uint _S1211 = _slang_select(_S1210, _S1208,0U);
    return counts_4 + _S1211;
}

__device__ uint taken(uint counts_5, uint kind_1)
{
    uint _S1212 = counted(counts_5 & 3749574623U, kind_1);
    return _S1212 | (32U << kind_1);
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_1, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_2, float velvet_0, float3  toon_2, float dispersion_0, float coat_3, float coat_roughness_0, float coat_ior_0, float3  coat_tint_0, float3  coat_normal_0)
{
    BSDFMaterial _S1213;
    (&_S1213)->albedo = albedo_1;
    (&_S1213)->emissive = emissive_1;
    (&_S1213)->roughness = roughness_0;
    (&_S1213)->metallic = metallic_0;
    (&_S1213)->transmission = transmission_0;
    (&_S1213)->ior = ior_1;
    (&_S1213)->absorption = absorption_0;
    (&_S1213)->specular_tint = specular_tint_0;
    (&_S1213)->specular_level = specular_level_0;
    (&_S1213)->translucent = translucent_0;
    (&_S1213)->sheen = sheen_2;
    (&_S1213)->sheen_roughness = sheen_roughness_0;
    (&_S1213)->anisotropy = anisotropy_0;
    (&_S1213)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1213)->tangent = tangent_2;
    (&_S1213)->velvet = velvet_0;
    (&_S1213)->toon = toon_2;
    (&_S1213)->dispersion = dispersion_0;
    (&_S1213)->coat = coat_3;
    (&_S1213)->coat_roughness = coat_roughness_0;
    (&_S1213)->coat_ior = coat_ior_0;
    (&_S1213)->coat_tint = coat_tint_0;
    (&_S1213)->coat_normal = coat_normal_0;
    return _S1213;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1214;
    (&_S1214)->scatter = scatter_1;
    (&_S1214)->extinction = extinction_1;
    (&_S1214)->g = g_2;
    return _S1214;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_5, float3  geometry_n_3, float geometry_offset_2, BSDFMaterial * material_18, bool skip_0, uint random_state_10, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0, uint closure_offset_0, uint closure_count_0)
{
    FKSurface _S1215;
    (&_S1215)->smooth_n = smooth_n_5;
    (&_S1215)->geometry_n = geometry_n_3;
    (&_S1215)->geometry_offset = geometry_offset_2;
    (&_S1215)->material = *material_18;
    (&_S1215)->skip = skip_0;
    (&_S1215)->random_state = random_state_10;
    (&_S1215)->coverage = coverage_0;
    (&_S1215)->encloses = encloses_0;
    (&_S1215)->volume = *volume_0;
    (&_S1215)->fills = fills_0;
    (&_S1215)->hair = hair_0;
    (&_S1215)->closure_offset = closure_offset_0;
    (&_S1215)->closure_count = closure_count_0;
    return _S1215;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_5, float u_1)
{
    float _S1216 = surface_5->coverage;
    bool _S1217 = u_1 < _S1216;
    if(_S1217)
    {
        return *surface_5;
    }
    float3  _S1218 = make_float3 (0.0f);
    float3  _S1219 = make_float3 (1.0f);
    BSDFMaterial _S1220 = Material_x24init_0(_S1218, _S1218, 0.0f, 0.0f, 0.0f, 0.0f, _S1218, _S1219, 1.0f, _S1218, _S1218, 0.5f, 0.0f, 0.0f, _S1218, 0.0f, _S1218, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1219, _S1218);
    BSDFMaterial material_19 = _S1220;
    (&material_19)->albedo = _S1219;
    (&material_19)->emissive = (&surface_5->material)->emissive;
    (&material_19)->transmission = 1.0f;
    (&material_19)->ior = 1.0f;
    (&material_19)->absorption = (&surface_5->material)->absorption;
    FKSurface through_2 = *surface_5;
    (&through_2)->material = material_19;
    return through_2;
}

__device__ float facingSign(float transmission_1, float3  face_0, float3  direction_0)
{
    bool _S1221 = transmission_1 > 0.0f;
    bool _S1222;
    if(_S1221)
    {
        _S1222 = true;
    }
    else
    {
        _S1222 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1223 = _slang_select(_S1222, 1.0f,-1.0f);
    return _S1223;
}

static __device__ bool arrivesBehind_0(float3  dir_13, float3  n_11)
{
    return (dot_0(dir_13, n_11)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_6, float3  dir_14)
{
    float3  _S1224 = surface_6->geometry_n;
    float _S1225 = facingSign((&surface_6->material)->transmission, surface_6->geometry_n, dir_14);
    FKSurface faced_0 = *surface_6;
    float3  _S1226 = surface_6->smooth_n * make_float3 (_S1225);
    (&faced_0)->smooth_n = _S1226;
    float3  _S1227 = _S1224 * make_float3 (_S1225);
    (&faced_0)->geometry_n = _S1227;
    return faced_0;
}

static __device__ float3  log_0(float3  x_21)
{
    float3  result_11;
    int i_22 = int(0);
    for(;;)
    {
        if(i_22 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_11, i_22) = (F32_log((_slang_vector_get_element(x_21, i_22))));
        i_22 = i_22 + int(1);
    }
    return result_11;
}

__device__ float3  beerLambert(float distance_2, float3  absorption_1)
{
    float3  _S1228 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_2) * log_0(_S1228));
}

__device__ bool dispersive(BSDFMaterial material_20)
{
    bool _S1229 = (material_20.dispersion) > 0.0f;
    bool _S1230;
    if(_S1229)
    {
        _S1230 = (material_20.ior) != 1.0f;
    }
    else
    {
        _S1230 = false;
    }
    return _S1230;
}

__device__ static const FixedArray<float, 81>  WAVELENGTH_CDF_0 = { {
    0.0f, 0.00006510900129797f, 0.00018772999465f, 0.00045414001215249f, 0.00105610000900924f, 0.00218509999103844f, 0.00430169980973005f, 0.00824129953980446f, 0.01521500013768673f, 0.02649199962615967f, 0.04202799871563911f, 0.06183499842882156f, 0.08581099659204483f, 0.11225000023841858f, 0.1395999938249588f, 0.16642999649047852f, 0.19130000472068787f, 0.21376000344753265f, 0.23378999531269073f, 0.25200000405311584f, 0.26912999153137207f, 0.28512999415397644f, 0.3002299964427948f, 0.31536000967025757f, 0.33153998851776123f, 0.34944000840187073f, 0.36937999725341797f, 0.39127999544143677f, 0.41528999805450439f, 0.4412899911403656f, 0.46840000152587891f, 0.49524000287055969f, 0.52063000202178955f, 0.54398000240325928f, 0.56476002931594849f, 0.58348000049591064f, 0.60238999128341675f, 0.62285000085830688f, 0.64474999904632568f, 0.66809999942779541f, 0.69291001558303833f, 0.71846002340316772f, 0.74393999576568604f, 0.76951998472213745f, 0.79534000158309937f, 0.82078999280929565f, 0.8454899787902832f, 0.86935001611709595f, 0.89191997051239014f, 0.91228997707366943f, 0.92987000942230225f, 0.94483000040054321f, 0.95753002166748047f, 0.96790999174118042f, 0.97605997323989868f, 0.98237001895904541f, 0.98721998929977417f, 0.9908599853515625f, 0.99356001615524292f, 0.99550998210906982f, 0.9969099760055542f, 0.99787998199462891f, 0.99852001667022705f, 0.99895000457763672f, 0.99924999475479126f, 0.99948000907897949f, 0.99963998794555664f, 0.99975001811981201f, 0.99983000755310059f, 0.99988001585006714f, 0.99990999698638916f, 0.99993997812271118f, 0.99996238946914673f, 0.99997591972351074f, 0.9999845027923584f, 0.99998998641967773f, 0.99999326467514038f, 0.99999552965164185f, 0.99999749660491943f, 0.99999898672103882f, 1.0f
} };
__device__ float2  sampleWavelength(float u_2)
{
    uint low_1 = 0U;
    uint high_1 = 79U;
    for(;;)
    {
        if(low_1 < high_1)
        {
        }
        else
        {
            break;
        }
        uint _S1231 = (low_1 + high_1 + 1U) / 2U;
        bool _S1232 = (WAVELENGTH_CDF_0[_S1231]) <= u_2;
        if(_S1232)
        {
            low_1 = _S1231;
        }
        else
        {
            uint _S1233 = _S1231 - 1U;
            high_1 = _S1233;
        }
    }
    uint _S1234 = low_1;
    float _S1235 = WAVELENGTH_CDF_0[low_1 + 1U] - WAVELENGTH_CDF_0[low_1];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_1) + (u_2 - WAVELENGTH_CDF_0[_S1234]) / _S1235), _S1235 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_7)
{
    float _S1236 = clamp_0((wavelength_7 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1237 = (U32_min((uint(_S1236)), (79U)));
    uint _S1238 = 3U * _S1237;
    float3  _S1239 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1238], WAVELENGTH_WEIGHTS_0[_S1238 + 1U], WAVELENGTH_WEIGHTS_0[_S1238 + 2U]);
    float3  _S1240 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1238 + 3U], WAVELENGTH_WEIGHTS_0[_S1238 + 4U], WAVELENGTH_WEIGHTS_0[_S1238 + 5U]);
    return _S1239 + (_S1240 - _S1239) * make_float3 (_S1236 - float(_S1237));
}

__device__ float blurOf(float filter_1, float min_pdf_1)
{
    float _S1241 = (F32_sqrt(((F32_sqrt((1.0f - filter_1 * min_pdf_1))) * 0.5f)));
    bool _S1242 = blurs(filter_1, min_pdf_1);
    float _S1243 = _slang_select(_S1242, _S1241,0.0f);
    return _S1243;
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_21)
{
    float _S1244 = rgb_to_greyscale(material_21->translucent);
    return _S1244 > 0.0f;
}

__device__ float dispersedIor(float ior_2, float dispersion_1, float wavelength_8)
{
    bool _S1245 = !(dispersion_1 > 0.0f);
    if(_S1245)
    {
        return ior_2;
    }
    float _S1246 = (ior_2 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    return ior_2 + _S1246 * (1.0f / (wavelength_8 * wavelength_8) - 2.89662933349609375f);
}

__device__ float2  vertexEta(BSDFMaterial material_22, float n_dot_v_0)
{
    bool _S1247 = n_dot_v_0 < 0.0f;
    float _S1248 = _slang_select(_S1247, material_22.ior,1.0f);
    float _S1249 = _slang_select(_S1247, 1.0f,material_22.ior);
    return make_float2 (_S1248, _S1249);
}

__device__ float2  wavelengthEta(BSDFMaterial material_23, float n_dot_v_1, float wavelength_9)
{
    BSDFMaterial refractive_0 = material_23;
    bool _S1250 = wavelength_9 > 0.0f;
    if(_S1250)
    {
        float _S1251 = dispersedIor(material_23.ior, material_23.dispersion, wavelength_9);
        (&refractive_0)->ior = _S1251;
    }
    float2  _S1252 = vertexEta(refractive_0, n_dot_v_1);
    return _S1252;
}

__device__ bool neeDecision(BSDFMaterial material_24, float n_dot_v_2, float eta_i_6, float eta_o_5)
{
    float _S1253 = fresnel((F32_abs((n_dot_v_2))), eta_i_6, eta_o_5);
    float3  _S1254 = mix_0(make_float3 (_S1253), material_24.albedo, material_24.metallic);
    float _S1255 = rgb_to_greyscale(_S1254);
    float _S1256 = (F32_max(((1.0f - _S1255) * (1.0f - material_24.metallic) * (1.0f - material_24.transmission)), (0.0f)));
    bool _S1257 = _S1256 > 0.03999999910593033f;
    bool _S1258;
    if(_S1257)
    {
        _S1258 = true;
    }
    else
    {
        _S1258 = (material_24.roughness) > 0.10000000149011612f;
    }
    return _S1258;
}

__device__ bool closuresNEE(uint offset_3, uint count_4, float wavelength_10, float blur_3, float n_dot_v_3, float eta_i_7, float eta_o_6)
{
    bool nee_0 = false;
    uint k_6 = 0U;
    for(;;)
    {
        if(k_6 < count_4)
        {
        }
        else
        {
            break;
        }
        if(nee_0)
        {
            nee_0 = true;
        }
        else
        {
            BSDFMaterial _S1259 = (fkClosureMaterial((offset_3), (k_6)));
            BSDFMaterial _S1260 = pathMaterial(_S1259, wavelength_10);
            BSDFMaterial _S1261 = blurred(_S1260, blur_3);
            bool _S1262 = neeDecision(_S1261, n_dot_v_3, eta_i_7, eta_o_6);
            nee_0 = _S1262;
        }
        uint k_7 = k_6 + 1U;
        k_6 = k_7;
    }
    return nee_0;
}

struct MediumSides
{
    FKMedium behind;
    FKMedium front;
    uint2  fillings;
    float3  face;
};

static __device__ MediumSides MediumSides_x24init_0(FKMedium * behind_1, FKMedium * front_0, uint2  fillings_1, float3  face_1)
{
    MediumSides _S1263;
    (&_S1263)->behind = *behind_1;
    (&_S1263)->front = *front_0;
    (&_S1263)->fillings = fillings_1;
    (&_S1263)->face = face_1;
    return _S1263;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_7, FKMedium * medium_0, uint filling_0, float3  dir_15, FKMedium * outside_0)
{
    float3  _S1264 = surface_7->geometry_n;
    MediumSides _S1265 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_7->geometry_n);
    MediumSides sides_0 = _S1265;
    bool _S1266 = surface_7->encloses;
    if(_S1266)
    {
        (&sides_0)->behind = surface_7->volume;
        *&((&(&sides_0)->fillings)->x) = surface_7->fills;
        bool _S1267 = (dot_0(dir_15, _S1264)) > 0.0f;
        if(_S1267)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_8, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_16, uint depth_4, uint lobe_3, float length_3, float width_2, FKHit * own_1, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1268 = surface_8->geometry_n;
    ShadowContext _S1269 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_8->geometry_n, depth_4, lobe_3, true, length_3, width_2, own_1, fiber_1);
    bool _S1270 = surface_8->encloses;
    ShadowContext context_4;
    if(_S1270)
    {
        FKSurface faced_1 = *surface_8;
        float3  _S1271 = - _S1268;
        float3  _S1272 = _slang_select(turned_0, _S1271,_S1268);
        (&faced_1)->geometry_n = _S1272;
        FKMedium _S1273 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1274 = faced_1;
        FKMedium _S1275 = _S1273;
        MediumSides _S1276 = mediumSides_0(&_S1274, &_S1275, filling_1, dir_16, outside_1);
        ShadowContext _S1277 = ShadowContext_x24init_0(_S1276.behind.extinction, _S1276.front.extinction, _S1276.fillings, _S1268, depth_4, lobe_3, true, length_3, width_2, own_1, fiber_1);
        if(turned_0)
        {
            uint2  _S1278 = _S1276.fillings;
            ShadowContext _S1279 = ShadowContext_x24init_0(_S1276.front.extinction, _S1276.behind.extinction, uint2 {_S1278.y, _S1278.x}, _S1268, depth_4, lobe_3, true, length_3, width_2, own_1, fiber_1);
            context_4 = _S1279;
        }
        else
        {
            context_4 = _S1277;
        }
    }
    else
    {
        context_4 = _S1269;
    }
    return context_4;
}

__device__ __noinline__ float3  closuresBSDF(float3  in_dir_8, float3  out_dir_2, float3  n_12, uint offset_4, uint count_5, float wavelength_11, float blur_4, uint mask_4, float eta_i_8, float eta_o_7, bool refracted_6, uint random_state_11, float * density_6)
{
    float3  _S1280;
    uint i_23;
    FixedArray<float3 , 6>  terms_4;
    FixedArray<float, 6>  pdfs_5;
    for(;;)
    {
        float3  _S1281 = make_float3 (0.0f);
        _S1280 = _S1281;
        FixedArray<float3 , 6>  _S1282 = { { _S1281, _S1281, _S1281, _S1281, _S1281, _S1281 } };
        terms_4[int(0)] = _S1281;
        terms_4[int(1)] = _S1281;
        terms_4[int(2)] = _S1281;
        terms_4[int(3)] = _S1281;
        terms_4[int(4)] = _S1281;
        terms_4[int(5)] = _S1281;
        FixedArray<float, 6>  _S1283 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
        pdfs_5[int(0)] = 0.0f;
        pdfs_5[int(1)] = 0.0f;
        pdfs_5[int(2)] = 0.0f;
        pdfs_5[int(3)] = 0.0f;
        pdfs_5[int(4)] = 0.0f;
        pdfs_5[int(5)] = 0.0f;
        *density_6 = 0.0f;
        uint k_8 = 0U;
        float total_2 = 0.0f;
        for(;;)
        {
            if(k_8 < count_5)
            {
            }
            else
            {
                break;
            }
            float _S1284 = (fkClosureWeight((offset_4), (k_8)));
            float total_3 = total_2 + _S1284;
            uint k_9 = k_8 + 1U;
            k_8 = k_9;
            total_2 = total_3;
        }
        bool _S1285 = !(total_2 > 0.0f);
        if(_S1285)
        {
            break;
        }
        k_8 = 0U;
        for(;;)
        {
            if(k_8 < count_5)
            {
            }
            else
            {
                break;
            }
            BSDFMaterial _S1286 = (fkClosureMaterial((offset_4), (k_8)));
            BSDFMaterial _S1287 = pathMaterial(_S1286, wavelength_11);
            BSDFMaterial _S1288 = blurred(_S1287, blur_4);
            Facets _S1289 = drawFacets(in_dir_8, n_12, _S1288, random_state_11);
            FixedArray<float3 , 6>  throughputs_2;
            FixedArray<float, 6>  lp_1;
            BSDF(in_dir_8, out_dir_2, n_12, _S1288, eta_i_8, eta_o_7, refracted_6, _S1289, &throughputs_2, &lp_1);
            float _S1290 = (fkClosureWeight((offset_4), (k_8)));
            uint _S1291 = droppedLobes(mask_4, _S1288);
            i_23 = 0U;
            for(;;)
            {
                if(i_23 < 6U)
                {
                }
                else
                {
                    break;
                }
                bool _S1292 = (lp_1[i_23]) > 0.0f;
                if(_S1292)
                {
                    float3  _S1293 = make_float3 (_S1290) * throughputs_2[i_23] * make_float3 (lp_1[i_23]);
                    bool _S1294 = ((_S1291 >> i_23) & 1U) == 1U;
                    float3  _S1295 = _slang_select(_S1294, _S1281,_S1293);
                    float3  _S1296 = terms_4[i_23] + _S1295;
                    terms_4[i_23] = _S1296;
                    float _S1297 = _S1290 / total_2 * lp_1[i_23];
                    float _S1298 = pdfs_5[i_23] + _S1297;
                    pdfs_5[i_23] = _S1298;
                    float _S1299 = *density_6 + _S1297;
                    *density_6 = _S1299;
                }
                else
                {
                }
                uint i_24 = i_23 + 1U;
                i_23 = i_24;
            }
            uint k_10 = k_8 + 1U;
            k_8 = k_10;
        }
        break;
    }
    i_23 = 0U;
    float3  f_9 = _S1280;
    for(;;)
    {
        if(i_23 < 6U)
        {
        }
        else
        {
            break;
        }
        float3  f_10 = f_9 + terms_4[i_23];
        uint i_25 = i_23 + 1U;
        i_23 = i_25;
        f_9 = f_10;
    }
    return f_9;
}

static __device__ float3  closuresLight_0(float3  in_dir_9, TreeSample * light_2, FKSurface * surface_9, float wavelength_12, float blur_5, uint mask_5, float2  eta_3, bool competing_4)
{
    float3  _S1300 = light_2->dir;
    bool _S1301 = (dot_0(surface_9->geometry_n, - in_dir_9) * dot_0(surface_9->geometry_n, light_2->dir)) <= 0.0f;
    float density_7;
    float3  _S1302 = closuresBSDF(in_dir_9, _S1300, surface_9->smooth_n, surface_9->closure_offset, surface_9->closure_count, wavelength_12, blur_5, mask_5, eta_3.x, eta_3.y, _S1301, surface_9->random_state, &density_7);
    bool _S1303;
    if(competing_4)
    {
        _S1303 = (light_2->density) != 0.0f;
    }
    else
    {
        _S1303 = false;
    }
    float3  _S1304 = _S1302 * light_2->radiance;
    float _S1305 = light_2->density * light_2->density;
    float _S1306 = _S1305 / (_S1305 + density_7 * density_7);
    float _S1307 = _slang_select(_S1303, _S1306,1.0f);
    return _S1304 * make_float3 (_S1307);
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_10, TreeSample * light_3, float3  smooth_n_6, float3  geometry_n_4, BSDFMaterial * material_25, float eta_i_9, float eta_o_8, bool competing_5, Facets * facets_3, uint mask_6)
{
    float3  _S1308 = light_3->dir;
    bool _S1309 = (dot_0(geometry_n_4, - in_dir_10) * dot_0(geometry_n_4, light_3->dir)) <= 0.0f;
    FixedArray<float3 , 6>  throughputs_3;
    FixedArray<float, 6>  pdfs_6;
    BSDF(in_dir_10, _S1308, smooth_n_6, *material_25, eta_i_9, eta_o_8, _S1309, *facets_3, &throughputs_3, &pdfs_6);
    bool _S1310;
    if(competing_5)
    {
        _S1310 = (light_3->density) != 0.0f;
    }
    else
    {
        _S1310 = false;
    }
    float3  _S1311 = make_float3 (0.0f);
    uint _S1312 = droppedLobes(mask_6, *material_25);
    uint i_26 = 0U;
    float3  f_11 = _S1311;
    for(;;)
    {
        if(i_26 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1313 = (pdfs_6[i_26]) > 0.0f;
        bool _S1314;
        if(_S1313)
        {
            _S1314 = ((_S1312 >> i_26) & 1U) == 0U;
        }
        else
        {
            _S1314 = false;
        }
        if(_S1314)
        {
            float3  f_12;
            if(_S1310)
            {
                float _S1315 = light_3->density;
                float _S1316 = pdfs_6[i_26] / light_3->density;
                float3  f_13 = f_11 + throughputs_3[i_26] * make_float3 (pdfs_6[i_26]) / make_float3 (_S1315 * (1.0f + _S1316 * _S1316));
                f_12 = f_13;
            }
            else
            {
                float3  f_14 = f_11 + throughputs_3[i_26] * make_float3 (pdfs_6[i_26]);
                f_12 = f_14;
            }
            f_11 = f_12;
        }
        uint i_27 = i_26 + 1U;
        i_26 = i_27;
    }
    float3  _S1317 = f_11 * light_3->radiance;
    float3  _S1318 = _S1317 * make_float3 (light_3->density);
    float3  _S1319 = _slang_select(_S1310, _S1318,_S1317);
    return _S1319;
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_2, uint random_state_12, bool refracted_7, uint lobe_4, float pdf_6)
{
    SampleBSDF _S1320;
    (&_S1320)->unit_direction = unit_direction_1;
    (&_S1320)->throughput = throughput_2;
    (&_S1320)->random_state = random_state_12;
    (&_S1320)->refracted = refracted_7;
    (&_S1320)->lobe = lobe_4;
    (&_S1320)->pdf = pdf_6;
    return _S1320;
}

struct ClosurePick_0
{
    BSDFMaterial material_26;
    Facets facets_4;
    float total_4;
};

static __device__ ClosurePick_0 ClosurePick_x24init_0(BSDFMaterial * material_27, Facets * facets_5, float total_5)
{
    ClosurePick_0 _S1321;
    (&_S1321)->material_26 = *material_27;
    (&_S1321)->facets_4 = *facets_5;
    (&_S1321)->total_4 = total_5;
    return _S1321;
}

static __device__ __noinline__ ClosurePick_0 closuresPick_0(float3  in_dir_11, float3  smooth_n_7, uint offset_5, uint count_6, float wavelength_13, float blur_6, uint random_state_13)
{
    uint k_11 = 0U;
    float total_6 = 0.0f;
    for(;;)
    {
        if(k_11 < count_6)
        {
        }
        else
        {
            break;
        }
        float _S1322 = (fkClosureWeight((offset_5), (k_11)));
        float total_7 = total_6 + _S1322;
        uint k_12 = k_11 + 1U;
        k_11 = k_12;
        total_6 = total_7;
    }
    float3  _S1323 = make_float3 (0.0f);
    float3  _S1324 = make_float3 (1.0f);
    Facets _S1325 = Facets_x24init_0(_S1323, _S1323);
    BSDFMaterial _S1326 = Material_x24init_0(_S1323, _S1323, 0.0f, 0.0f, 0.0f, 0.0f, _S1323, _S1324, 1.0f, _S1323, _S1323, 0.5f, 0.0f, 0.0f, _S1323, 0.0f, _S1323, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1324, _S1323);
    Facets _S1327 = _S1325;
    ClosurePick_0 _S1328 = ClosurePick_x24init_0(&_S1326, &_S1327, 0.0f);
    ClosurePick_0 picked_0 = _S1328;
    (&picked_0)->total_4 = total_6;
    bool _S1329 = !(total_6 > 0.0f);
    if(_S1329)
    {
        return picked_0;
    }
    Random _S1330 = draw(random_state_13, 2147483650U);
    float _S1331 = _S1330.value * total_6;
    uint pick_2 = 0U;
    float u_3 = _S1331;
    for(;;)
    {
        uint _S1332 = pick_2 + 1U;
        if(_S1332 < count_6)
        {
        }
        else
        {
            break;
        }
        float _S1333 = (fkClosureWeight((offset_5), (pick_2)));
        bool _S1334 = !(u_3 >= _S1333);
        if(_S1334)
        {
            break;
        }
        float u_4 = u_3 - _S1333;
        pick_2 = _S1332;
        u_3 = u_4;
    }
    BSDFMaterial _S1335 = (fkClosureMaterial((offset_5), (pick_2)));
    BSDFMaterial _S1336 = pathMaterial(_S1335, wavelength_13);
    BSDFMaterial _S1337 = blurred(_S1336, blur_6);
    (&picked_0)->material_26 = _S1337;
    Facets _S1338 = drawFacets(in_dir_11, smooth_n_7, (&picked_0)->material_26, random_state_13);
    (&picked_0)->facets_4 = _S1338;
    return picked_0;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_15, float3  n_i_11, float n_i_dot_v_3, BSDFMaterial material_28, Weights w_15, uint random_state_14)
{
    float2  _S1339 = drawPair(random_state_14, 3U);
    float _S1340 = _S1339.x;
    float _S1341 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1340 * _S1340))))));
    float _S1342 = 6.28318548202514648f * _S1339.y;
    float3  _S1343 = tangentToWorld(make_float3 (_S1341 * (F32_cos((_S1342))), _S1340, _S1341 * (F32_sin((_S1342)))), n_i_11);
    float3  _S1344 = _S1343 + v_15;
    float3  _S1345 = ((((_S1344)) * make_float3(rnorm3df(((_S1344)).x, ((_S1344)).y, ((_S1344)).z))));
    float3  _S1346 = sheenVelvetBSDF(_S1343, v_15, _S1345, n_i_11, material_28, w_15);
    float _S1347 = sheenVelvetPDF(_S1340, n_i_dot_v_3, w_15);
    return SampleBSDF_x24init_0(_S1343, _S1346, random_state_14, false, 4U, _S1347);
}

__device__ __forceinline__ SampleBSDF coatSample(float3  in_dir_12, float3  v_16, float3  coat_h_4, CoatFrame coat_frame_5, Weights w_16, uint random_state_15)
{
    float3  _S1348 = reflect_0(in_dir_12, coat_h_4);
    float3  _S1349 = ((((_S1348)) * make_float3(rnorm3df(((_S1348)).x, ((_S1348)).y, ((_S1348)).z))));
    float3  _S1350 = coatBSDF(w_16);
    float _S1351 = coatPDF(v_16, coat_h_4, coat_frame_5, w_16);
    return SampleBSDF_x24init_0(_S1349, _S1350, random_state_15, false, 5U, _S1351);
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1352 = (F32_sqrt((random_1_0)));
    float _S1353 = 6.28318548202514648f * random_2_0;
    float _S1354 = _S1352 * (F32_cos((_S1353)));
    float _S1355 = _S1352 * (F32_sin((_S1353)));
    float _S1356 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1354 * _S1354 - _S1355 * _S1355))))));
    return make_float3 (_S1354, _S1356, _S1355);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_5, float3  n_i_12, float n_i_dot_v_4, BSDFMaterial material_29, Weights w_17, uint random_state_16)
{
    float2  _S1357 = drawPair(random_state_16, 3U);
    float3  _S1358 = sampleCosWeightedHemisphere(_S1357.x, _S1357.y);
    bool _S1359 = u_5 < (w_17.p_diffuse * w_17.translucent_share);
    float _S1360 = _S1358.y;
    float _S1361 = - _S1360;
    float _S1362 = _slang_select(_S1359, _S1361,_S1360);
    float3  _S1363 = tangentToWorld(make_float3 (_S1358.x, _S1362, _S1358.z), n_i_12);
    float3  _S1364 = diffuseBSDF(_S1363, n_i_12, material_29, w_17);
    float _S1365 = diffusePDF(_S1362, n_i_dot_v_4, material_29, w_17);
    return SampleBSDF_x24init_0(_S1363, _S1364, random_state_16, _S1359, 0U, _S1365);
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_13, ToonProfile profile_3, Weights w_18, uint random_state_17)
{
    float2  _S1366 = drawPair(random_state_17, 3U);
    float _S1367 = _S1366.x * profile_3.norm / 6.28318548202514648f;
    float core_0;
    if(profile_3.glossy)
    {
        float _S1368 = (F32_acos((clamp_0(1.0f - _S1367, -1.0f, 1.0f))));
        core_0 = _S1368;
    }
    else
    {
        float _S1369 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1367)))), (1.0f))))));
        core_0 = _S1369;
    }
    float _S1370 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1371 = core_0 < (profile_3.a);
    float _S1372 = _slang_select(_S1371, core_0,_S1370);
    float t_3 = _S1372;
    int k_13 = int(0);
    for(;;)
    {
        if(k_13 < int(8))
        {
        }
        else
        {
            break;
        }
        float _S1373 = toonP(t_3, profile_3.a, profile_3.s);
        float _S1374 = _S1373 * (F32_sin((t_3)));
        float _S1375 = (F32_cos((t_3)));
        float _S1376 = _slang_select(profile_3.glossy, 1.0f,_S1375);
        float _S1377 = _S1374 * _S1376;
        float _S1378 = toonIntegral(t_3, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1379 = (_S1378 - _S1367) / _S1377;
        bool _S1380 = _S1377 > 0.0f;
        float _S1381 = _slang_select(_S1380, _S1379,0.0f);
        float _S1382 = clamp_0(t_3 - _S1381, 0.0f, profile_3.b);
        int k_14 = k_13 + int(1);
        t_3 = _S1382;
        k_13 = k_14;
    }
    float _S1383 = 6.28318548202514648f * _S1366.y;
    float _S1384 = (F32_sin((t_3)));
    float3  _S1385 = tangentToWorld(make_float3 (_S1384 * (F32_cos((_S1383))), (F32_cos((t_3))), _S1384 * (F32_sin((_S1383)))), profile_3.axis);
    float3  _S1386 = toonBSDF(_S1385, n_i_13, profile_3, w_18);
    bool _S1387 = (dot_0(n_i_13, _S1385)) < 0.0f;
    float _S1388 = toonPDF(_S1385, n_i_13, profile_3, w_18);
    return SampleBSDF_x24init_0(_S1385, _S1386, random_state_17, _S1387, 6U, _S1388);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_2, float3  n_i_14, float alpha_7, AnisotropicFrame frame_5, BSDFMaterial material_30, Weights w_19, float pdf_h_2, float eta_i_10, float eta_o_9, uint random_state_18)
{
    float _S1389 = maskingG1(w_19.refracted, n_i_14, -1.0f, alpha_7, frame_5);
    float3  _S1390 = refractBSDF(_S1389, material_30, w_19);
    float _S1391 = refractPDF(dot_0(w_19.refracted, ggx_n_2), pdf_h_2, w_19, eta_i_10, eta_o_9);
    return SampleBSDF_x24init_0(w_19.refracted, _S1390, random_state_18, true, 1U, _S1391);
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_13, float3  ggx_n_3, float3  n_i_15, float alpha_8, AnisotropicFrame frame_6, Weights w_20, float pdf_h_3, uint random_state_19)
{
    float3  _S1392 = reflect_0(in_dir_13, ggx_n_3);
    float3  _S1393 = ((((_S1392)) * make_float3(rnorm3df(((_S1392)).x, ((_S1392)).y, ((_S1392)).z))));
    float _S1394 = maskingG1(_S1393, n_i_15, 1.0f, alpha_8, frame_6);
    float3  _S1395 = reflectBSDF(_S1394, w_20);
    float _S1396 = reflectPDF(pdf_h_3, w_20);
    return SampleBSDF_x24init_0(_S1393, _S1395, random_state_19, false, 2U, _S1396);
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_14, float3  n_13, BSDFMaterial material_31, float eta_i_11, float eta_o_10, Facets facets_6, uint random_init_0, float2  screen_space_0)
{
    float3  _S1397 = negate_0(in_dir_14);
    float _S1398 = dot_0(n_13, _S1397);
    float _S1399 = sign_0(_S1398);
    float3  n_i_16 = n_13 * make_float3 (_S1399);
    float _S1400 = (F32_abs((_S1398)));
    float _S1401 = material_31.roughness;
    float _S1402 = _S1401 * _S1401;
    AnisotropicFrame _S1403 = anisotropicFrame(material_31, n_i_16);
    SheenProfile _S1404 = sheenProfile(_S1397, n_i_16, material_31);
    CoatFrame _S1405 = coatFrame(material_31, n_i_16);
    float3  _S1406 = coatSeries(_S1405, material_31);
    Weights _S1407 = lobeWeights(in_dir_14, _S1397, n_i_16, facets_6.h, facets_6.coat_h, facets_6.h, facets_6.coat_h, _S1403, _S1404, _S1405, _S1406, material_31, eta_i_11, eta_o_10);
    Random _S1408 = draw(random_init_0, 2U);
    bool _S1409 = (_S1408.value) < (_S1407.p_sheen_velvet);
    if(_S1409)
    {
        SampleBSDF _S1410 = sheenVelvetSample(_S1397, n_i_16, _S1400, material_31, _S1407, _S1408.state);
        return _S1410;
    }
    float _S1411 = _S1408.value - _S1407.p_sheen_velvet;
    bool _S1412 = _S1411 < (_S1407.p_coat);
    if(_S1412)
    {
        SampleBSDF _S1413 = coatSample(in_dir_14, _S1397, facets_6.coat_h, _S1405, _S1407, _S1408.state);
        return _S1413;
    }
    float _S1414 = _S1411 - _S1407.p_coat;
    bool _S1415 = _S1414 < (_S1407.p_diffuse);
    if(_S1415)
    {
        SampleBSDF _S1416 = diffuseSample(_S1414, n_i_16, _S1400, material_31, _S1407, _S1408.state);
        return _S1416;
    }
    bool _S1417 = _S1414 < (_S1407.p_diffuse + _S1407.p_toon);
    if(_S1417)
    {
        ToonProfile _S1418 = toonProfile(_S1397, n_i_16, material_31);
        SampleBSDF _S1419 = toonSample(n_i_16, _S1418, _S1407, _S1408.state);
        return _S1419;
    }
    float _S1420 = vndfPDF(_S1397, facets_6.h, n_i_16, _S1400, _S1402, _S1403, _S1407.v_dot_h);
    bool _S1421 = (_S1414 - _S1407.p_toon) < (_S1407.p_diffuse + _S1407.p_refract);
    if(_S1421)
    {
        SampleBSDF _S1422 = refractSample(facets_6.h, n_i_16, _S1402, _S1403, material_31, _S1407, _S1420, eta_i_11, eta_o_10, _S1408.state);
        return _S1422;
    }
    SampleBSDF _S1423 = reflectSample(in_dir_14, facets_6.h, n_i_16, _S1402, _S1403, _S1407, _S1420, _S1408.state);
    return _S1423;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_15, float3  out_dir_3, float3  n_14, float eta_i_12, float eta_o_11)
{
    float3  _S1424 = negate_0(in_dir_15);
    float3  _S1425 = negate_0(make_float3 (eta_i_12) * _S1424 + make_float3 (eta_o_11) * out_dir_3);
    float3  _S1426 = ((((_S1425)) * make_float3(rnorm3df(((_S1425)).x, ((_S1425)).y, ((_S1425)).z))));
    float _S1427 = sign_0(dot_0(n_14, _S1424));
    float _S1428 = sign_0(dot_0(_S1425, n_14 * make_float3 (_S1427)));
    return _S1426 * make_float3 (_S1428);
}

static __device__ __noinline__ float closuresDensity_0(float3  in_dir_16, float3  out_dir_4, float3  n_15, uint offset_6, uint count_7, float wavelength_14, float blur_7, float eta_i_13, float eta_o_12, bool refracted_8, uint random_state_20)
{
    float density_8;
    FixedArray<float3 , 6>  terms_5;
    FixedArray<float, 6>  pdfs_7;
    for(;;)
    {
        float3  _S1429 = make_float3 (0.0f);
        FixedArray<float3 , 6>  _S1430 = { { _S1429, _S1429, _S1429, _S1429, _S1429, _S1429 } };
        terms_5[int(0)] = _S1429;
        terms_5[int(1)] = _S1429;
        terms_5[int(2)] = _S1429;
        terms_5[int(3)] = _S1429;
        terms_5[int(4)] = _S1429;
        terms_5[int(5)] = _S1429;
        FixedArray<float, 6>  _S1431 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
        pdfs_7[int(0)] = 0.0f;
        pdfs_7[int(1)] = 0.0f;
        pdfs_7[int(2)] = 0.0f;
        pdfs_7[int(3)] = 0.0f;
        pdfs_7[int(4)] = 0.0f;
        pdfs_7[int(5)] = 0.0f;
        uint k_15 = 0U;
        float total_8 = 0.0f;
        for(;;)
        {
            if(k_15 < count_7)
            {
            }
            else
            {
                break;
            }
            float _S1432 = (fkClosureWeight((offset_6), (k_15)));
            float total_9 = total_8 + _S1432;
            uint k_16 = k_15 + 1U;
            k_15 = k_16;
            total_8 = total_9;
        }
        bool _S1433 = !(total_8 > 0.0f);
        if(_S1433)
        {
            density_8 = 0.0f;
            break;
        }
        k_15 = 0U;
        float density_9 = 0.0f;
        for(;;)
        {
            if(k_15 < count_7)
            {
            }
            else
            {
                break;
            }
            BSDFMaterial _S1434 = (fkClosureMaterial((offset_6), (k_15)));
            BSDFMaterial _S1435 = pathMaterial(_S1434, wavelength_14);
            BSDFMaterial _S1436 = blurred(_S1435, blur_7);
            Facets _S1437 = drawFacets(in_dir_16, n_15, _S1436, random_state_20);
            FixedArray<float3 , 6>  throughputs_4;
            FixedArray<float, 6>  lp_2;
            BSDF(in_dir_16, out_dir_4, n_15, _S1436, eta_i_13, eta_o_12, refracted_8, _S1437, &throughputs_4, &lp_2);
            float _S1438 = (fkClosureWeight((offset_6), (k_15)));
            uint _S1439 = droppedLobes(0U, _S1436);
            uint i_28 = 0U;
            density_8 = density_9;
            for(;;)
            {
                if(i_28 < 6U)
                {
                }
                else
                {
                    break;
                }
                bool _S1440 = (lp_2[i_28]) > 0.0f;
                if(_S1440)
                {
                    float3  _S1441 = make_float3 (_S1438) * throughputs_4[i_28] * make_float3 (lp_2[i_28]);
                    bool _S1442 = ((_S1439 >> i_28) & 1U) == 1U;
                    float3  _S1443 = _slang_select(_S1442, _S1429,_S1441);
                    float3  _S1444 = terms_5[i_28] + _S1443;
                    terms_5[i_28] = _S1444;
                    float _S1445 = _S1438 / total_8 * lp_2[i_28];
                    float _S1446 = pdfs_7[i_28] + _S1445;
                    pdfs_7[i_28] = _S1446;
                    float density_10 = density_8 + _S1445;
                    density_8 = density_10;
                }
                else
                {
                }
                uint i_29 = i_28 + 1U;
                i_28 = i_29;
            }
            uint k_17 = k_15 + 1U;
            k_15 = k_17;
            density_9 = density_8;
        }
        density_8 = density_9;
        break;
    }
    return density_8;
}

__device__ bool suffixWithin(uint counts_6, uint suffix_0, uint limits_1)
{
    uint _S1447 = insertBits_0(suffix_0, 0U, 24U, 5U);
    uint _S1448 = (limits_1 | 545392672U) - (counts_6 & 3749574623U) - _S1447;
    uint _S1449 = extractBits_0(counts_6, 24U, 5U);
    uint _S1450 = extractBits_0(suffix_0, 24U, 5U);
    bool _S1451 = _S1449 == _S1450;
    bool _S1452;
    if(_S1451)
    {
        _S1452 = (_S1448 & 545392672U) == 545392672U;
    }
    else
    {
        _S1452 = false;
    }
    return _S1452;
}

__device__ uint bounceKind(uint lobe_5, bool through_3)
{
    bool _S1453 = lobe_5 == 0U;
    bool _S1454;
    if(_S1453)
    {
        _S1454 = true;
    }
    else
    {
        _S1454 = lobe_5 == 4U;
    }
    if(_S1454)
    {
        _S1454 = true;
    }
    else
    {
        _S1454 = lobe_5 == 6U;
    }
    uint _S1455 = _slang_select(_S1454, 0U,6U);
    bool _S1456 = lobe_5 == 1U;
    if(_S1456)
    {
        _S1454 = true;
    }
    else
    {
        _S1454 = through_3;
    }
    uint _S1457 = _slang_select(_S1454, 12U,_S1455);
    return _S1457;
}

static __device__ bool boundsVolume_0(FKSurface * surface_10)
{
    return surface_10->encloses;
}

static __device__ float distance_3(float3  x_22, float3  y_5)
{
    return length_0(x_22 - y_5);
}

static __device__ Shift walkPaths_0(Domain * first_3, Reservoir * first_r_0, bool replay_1, float scale_5, Selection * sel_4)
{
    bool path_done_0;
    bool collides_0;
    bool layered_0;
    uint b_5;
    uint counts_7;
    uint layer_1;
    bool viewed_0;
    bool passed_0;
    bool diffused_0;
    bool turned_1;
    bool is_inside_5;
    bool passes_0;
    float3  spectral_weight_1;
    float3  throughput_3;
    float3  chain_throughput_1;
    float density_11;
    float spread_1;
    float width_3;
    float min_pdf_2;
    float sky_pdf_1;
    float wavelength_15;
    float threshold_0;
    int _S1458;
    Shift ended_0;
    uint counts_8;
    float density_12;
    float spread_2;
    float width_4;
    float min_pdf_3;
    float sky_pdf_2;
    uint b_6;
    float spread_3;
    float width_5;
    Domain dom_4 = *first_3;
    Reservoir r_9 = *first_r_0;
    float3  _S1459 = make_float3 (0.0f);
    Shift _S1460 = Shift_x24init_0(_S1459, 0.0f);
    uint _S1461 = extractBits_0((&r_9)->path, 0U, 5U);
    uint _S1462 = extractBits_0((&r_9)->path, 5U, 5U);
    uint _S1463 = extractBits_0((&r_9)->path, 10U, 2U);
    uint _S1464 = extractBits_0((&r_9)->path, 12U, 3U);
    uint _S1465 = _S1462 - 1U;
    bool _S1466 = _S1464 == 3U;
    uint _S1467 = _slang_select(_S1466, 1U,0U);
    uint _S1468 = _S1461 + _S1467;
    bool _S1469 = _S1463 == 0U;
    uint _S1470 = _slang_select(_S1469, _S1468,_S1465);
    FKHit _S1471 = (fcptReservoirHit((r_9)));
    Domain _S1472 = dom_4;
    Reservoir _S1473 = r_9;
    float3  _S1474 = _S1472.x1 - _S1472.x0;
    float3  _S1475 = ((((_S1474)) * make_float3(rnorm3df(((_S1474)).x, ((_S1474)).y, ((_S1474)).z))));
    FKRay _S1476 = Ray_x24init_0(_S1472.x1, _S1475);
    FKRay ray_3 = _S1476;
    FKHit hit_3 = _S1472.hit;
    float3  scatter_in_0 = _S1459;
    float3  _S1477 = make_float3 (1.0f);
    float3  weight_2 = _S1477;
    float3  glowed_0 = _S1459;
    float3  extinction_in_0 = _S1459;
    float g_in_0 = 0.0f;
    uint filling_2 = 4294967295U;
    float width_6 = _S1472.width + _S1472.spread * length_0(_S1474);
    NEEVertex _S1478 = NEEVertex_x24init_0(true, 0.0f, _S1459, _S1459, _S1459);
    NEEVertex nee_vertex_1 = _S1478;
    Vertex _S1479 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    Vertex prev_1 = _S1479;
    Reservoir _S1480 = (Reservoir{});
    Reservoir chain_1 = _S1480;
    (&chain_1)->seed = _S1473.seed;
    uint _S1481 = extractBits_0(_S1473.path, 24U, 8U);
    uint strata_1 = insertBits_0(0U, _S1481, 24U, 8U);
    (&chain_1)->path = strata_1;
    uint _S1482 = (fcptMaxBounces());
    bool _S1483 = !sel_4->sums;
    uint last_b_0;
    if(_S1483)
    {
        uint _S1484 = (U32_min((_S1482), (30U)));
        last_b_0 = _S1484;
    }
    else
    {
        last_b_0 = _S1482;
    }
    float _S1485 = (fcptFilterGlossy());
    float _S1486 = 1.0f / _S1485;
    float _S1487 = (fcptFilterGlossy());
    bool _S1488 = _S1487 > 0.0f;
    float _S1489 = _slang_select(_S1488, _S1486,4.294967296e+09f);
    uint _S1490 = (fcptCaustics());
    bool _S1491 = (_S1490 & 1U) != 0U;
    uint _S1492 = _slang_select(_S1491, 0U,36U);
    bool _S1493 = (_S1490 & 2U) != 0U;
    uint _S1494 = _slang_select(_S1493, 0U,2U);
    uint _S1495 = _S1492 | _S1494;
    uint _S1496 = (fcptBounceLimits());
    uint _S1497 = extractBits_0(_S1496, 24U, 5U);
    bool _S1498 = _S1497 > 0U;
    uint limits_2;
    if(_S1498)
    {
        uint limits_3 = _S1496 - 16777216U;
        limits_2 = limits_3;
    }
    else
    {
        limits_2 = _S1496;
    }
    (&ray_3)->origin = (&dom_4)->x0;
    float _S1499 = length_0((&dom_4)->x1 - (&dom_4)->x0);
    (&hit_3)->distance = _S1499;
    FKMedium _S1500 = (fcptCameraMedium(((&ray_3)->unit_direction), ((&hit_3)->distance), (&filling_2)));
    uint _S1501 = filling_2;
    bool _S1502 = (fcptVaryingUsed());
    uint _S1503 = _slang_select(_S1502, _S1501,4294967295U);
    filling_2 = _S1503;
    scatter_in_0 = _S1500.scatter;
    extinction_in_0 = _S1500.extinction;
    g_in_0 = _S1500.g;
    Domain _S1504 = dom_4;
    Reservoir _S1505 = r_9;
    Reservoir _S1506 = chain_1;
    uint _S1507 = filling_2;
    for(;;)
    {
        bool _S1508 = (fcptVaryingUsed());
        if(_S1508)
        {
            path_done_0 = _S1507 != 4294967295U;
        }
        else
        {
            path_done_0 = false;
        }
        if(path_done_0)
        {
            float _S1509 = (fcptMajorant((_S1507)));
            bool _S1510 = _S1509 > 0.0f;
            collides_0 = _S1510;
        }
        else
        {
            bool _S1511 = any_0(scatter_in_0 > make_float3 (0.0f));
            collides_0 = _S1511;
        }
        if(replay_1)
        {
            layered_0 = 4294967295U == _S1470;
        }
        else
        {
            layered_0 = false;
        }
        if(layered_0)
        {
            layered_0 = _S1463 == 1U;
        }
        else
        {
            layered_0 = false;
        }
        if(layered_0)
        {
            layered_0 = collides_0;
        }
        else
        {
            layered_0 = false;
        }
        if(layered_0)
        {
            ended_0 = _S1460;
            min_pdf_2 = 4.294967296e+09f;
            counts_7 = 0U;
            sky_pdf_1 = 0.0f;
            spread_1 = _S1472.spread;
            width_3 = _S1504.width;
            density_11 = 1.0f;
            throughput_3 = _S1477;
            b_5 = 4294967295U;
            path_done_0 = true;
            break;
        }
        bool _S1512 = (&prev_1)->rough;
        if(_S1512)
        {
            layered_0 = !collides_0;
        }
        else
        {
            layered_0 = false;
        }
        (&prev_1)->rough = layered_0;
        uint _S1513 = stream(_S1505.seed, 384U);
        uint tracking_0 = _S1513;
        weight_2 = _S1477;
        glowed_0 = _S1459;
        b_5 = 4294967295U;
        spectral_weight_1 = _S1477;
        density_11 = 1.0f;
        counts_7 = 0U;
        spread_1 = _S1472.spread;
        width_3 = _S1504.width;
        min_pdf_2 = 4.294967296e+09f;
        sky_pdf_1 = 0.0f;
        for(;;)
        {
            if(((&hit_3)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S1458 = int(1);
                break;
            }
            float _S1514 = (&hit_3)->distance;
            if(path_done_0)
            {
                float3  _S1515 = (&ray_3)->origin;
                float3  _S1516 = (&ray_3)->unit_direction;
                float _S1517 = (&hit_3)->distance;
                bool _S1518 = b_5 == 4294967295U;
                uint _S1519 = _slang_select(_S1518, 0U,b_5);
                uint _S1520 = (&prev_1)->lobe;
                uint _S1521 = _slang_select(_S1518, 3U,_S1520);
                float _S1522 = (fcptTrackMedium((_S1507), (_S1515), (_S1516), (_S1517), (&tracking_0), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1519), (_S1521), (_S1518)));
                wavelength_15 = _S1522;
            }
            else
            {
                if(collides_0)
                {
                    uint _S1523 = noiseAddress(_S1505.seed, b_5);
                    Random _S1524 = draw(_S1523, 10U);
                    float _S1525 = 3.0f * _S1524.value;
                    uint _S1526 = (U32_min((uint(_S1525)), (2U)));
                    float _S1527 = - (F32_log((1.0f - (_S1525 - float(_S1526))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S1526);
                    wavelength_15 = _S1527;
                }
                else
                {
                    wavelength_15 = _S1514;
                }
            }
            bool _S1528 = !(wavelength_15 < ((&hit_3)->distance));
            if(_S1528)
            {
                _S1458 = int(1);
                break;
            }
            fcptScattered((scatter_in_0), (extinction_in_0));
            if(path_done_0)
            {
                layered_0 = !replay_1;
            }
            else
            {
                layered_0 = false;
            }
            if(layered_0)
            {
                viewed_0 = (b_5 + 1U) <= last_b_0;
            }
            else
            {
                viewed_0 = false;
            }
            if(viewed_0)
            {
                float3  _S1529 = pathColor(spectral_weight_1 * glowed_0, _S1477, 0.0f);
                float3  _S1530 = _S1529 / make_float3 (density_11);
                float3  _S1531 = sel_4->glow + _S1530;
                sel_4->glow = _S1531;
            }
            else
            {
            }
            glowed_0 = _S1459;
            uint b_7 = b_5 + 1U;
            bool _S1532 = b_7 > last_b_0;
            if(_S1532)
            {
                passed_0 = true;
            }
            else
            {
                bool _S1533 = withinLimits(counts_7, limits_2);
                passed_0 = !_S1533;
            }
            if(passed_0)
            {
                _S1458 = int(0);
                ended_0 = _S1460;
                wavelength_15 = spread_1;
                threshold_0 = width_3;
                throughput_3 = spectral_weight_1;
                layer_1 = b_7;
                break;
            }
            float3  _S1534 = (&ray_3)->origin + make_float3 (wavelength_15) * (&ray_3)->unit_direction;
            (&ray_3)->origin = _S1534;
            bool _S1535 = !path_done_0;
            if(_S1535)
            {
                float3  _S1536 = flightWeight_0(scatter_in_0, extinction_in_0, wavelength_15, true);
                float3  _S1537 = spectral_weight_1 * _S1536;
                throughput_3 = _S1537;
            }
            else
            {
                float3  _S1538 = spectral_weight_1 * weight_2;
                throughput_3 = _S1538;
            }
            uint _S1539 = stream(_S1505.seed, b_7 + 320U);
            tracking_0 = _S1539;
            weight_2 = _S1477;
            float width_7 = width_3 + spread_1 * wavelength_15;
            float _S1540 = spread_1 + 3.14159274101257324f;
            bool _S1541 = !replay_1;
            if(_S1541)
            {
                diffused_0 = true;
            }
            else
            {
                bool _S1542 = b_7 == _S1470;
                if(_S1542)
                {
                    diffused_0 = _S1535;
                }
                else
                {
                    diffused_0 = false;
                }
            }
            if(diffused_0)
            {
                float3  _S1543 = (&ray_3)->origin;
                float3  _S1544 = (&ray_3)->unit_direction;
                float3  _S1545 = (&ray_3)->unit_direction;
                uint _S1546 = noiseAddress(_S1505.seed, b_7);
                float3  _S1547 = extinction_in_0;
                float3  _S1548 = extinction_in_0;
                uint2  _S1549 = make_uint2 (_S1507);
                float3  _S1550 = (&ray_3)->unit_direction;
                uint _S1551 = arrivalLobe_0(b_7, (&prev_1)->lobe);
                FKHit _S1552 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1553 = _S1552;
                ShadowContext _S1554 = ShadowContext_x24init_0(_S1547, _S1548, _S1549, _S1550, b_7, _S1551, false, wavelength_15, width_7, &_S1553, false);
                ShadowContext _S1555 = _S1554;
                TreeSample _S1556 = sampleLightTree_0(_S1543, _S1544, _S1545, 0.0f, true, _S1546, &_S1555);
                float _S1557 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S1556.dir));
                bool _S1558 = b_7 < last_b_0;
                if(_S1558)
                {
                    turned_1 = (_S1556.density) > 0.0f;
                }
                else
                {
                    turned_1 = false;
                }
                float _S1559 = _slang_select(turned_1, _S1557,0.0f);
                float3  _S1560 = throughput_3 * _S1556.radiance;
                float _S1561 = powerHeuristic(_S1556.density, _S1559);
                float3  _S1562 = pathColor(_S1560 * make_float3 (_S1557 * _S1561), _S1477, 0.0f);
                chain_throughput_1 = _S1562;
            }
            else
            {
                chain_throughput_1 = _S1459;
            }
            if(replay_1)
            {
                turned_1 = b_7 == _S1470;
            }
            else
            {
                turned_1 = false;
            }
            if(turned_1)
            {
                bool _S1563 = _S1463 == 2U;
                if(_S1563)
                {
                    float _S1564 = resamplingTarget(chain_throughput_1);
                    path_done_0 = _S1564 > 0.0f;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    Shift _S1565 = Shift_x24init_0(chain_throughput_1, 1.0f);
                    _S1458 = int(0);
                    ended_0 = _S1565;
                    wavelength_15 = _S1540;
                    threshold_0 = width_7;
                    layer_1 = b_7;
                    break;
                }
                _S1458 = int(0);
                ended_0 = _S1460;
                wavelength_15 = _S1540;
                threshold_0 = width_7;
                layer_1 = b_7;
                break;
            }
            if(replay_1)
            {
                is_inside_5 = b_7 >= last_b_0;
            }
            else
            {
                is_inside_5 = false;
            }
            if(is_inside_5)
            {
                _S1458 = int(0);
                ended_0 = _S1460;
                wavelength_15 = _S1540;
                threshold_0 = width_7;
                layer_1 = b_7;
                break;
            }
            if(_S1541)
            {
                Reservoir candidate_3 = _S1506;
                uint _S1566 = extractBits_0(_S1506.path, 24U, 8U);
                uint _S1567 = insertBits_0(0U, _S1566, 24U, 8U);
                uint _S1568 = extractBits_0(_S1506.path, 10U, 2U);
                bool _S1569 = _S1568 == 1U;
                if(_S1569)
                {
                    float3  _S1570 = safeDivide(chain_throughput_1, _S1459);
                    (&candidate_3)->radiance = _S1570;
                    bool _S1571 = blurs(_S1489, min_pdf_2);
                    uint _S1572 = suffixBounces(counts_7, _S1506.bounces, false, _S1571);
                    (&candidate_3)->bounces = _S1572;
                }
                else
                {
                    uint _S1573 = insertBits_0(_S1567, b_7 + 1U, 5U, 5U);
                    uint _S1574 = insertBits_0(_S1573, 2U, 10U, 2U);
                    (&candidate_3)->path = _S1574;
                }
                Reservoir _S1575 = withEnd(candidate_3, 0U, b_7, chain_throughput_1, counts_7);
                offer(sel_4, _S1575, chain_throughput_1 * make_float3 (scale_5) / make_float3 (density_11));
                float _S1576 = survivalProbability(abs_0(throughput_3), density_11);
                bool _S1577 = b_7 >= last_b_0;
                if(_S1577)
                {
                    passes_0 = true;
                }
                else
                {
                    bool _S1578 = _S1576 < 1.0f;
                    if(_S1578)
                    {
                        uint _S1579 = noiseAddress(_S1505.seed, b_7);
                        Random _S1580 = draw(_S1579, 8U);
                        passes_0 = _S1576 < (_S1580.value);
                    }
                    else
                    {
                        passes_0 = false;
                    }
                }
                if(passes_0)
                {
                    _S1458 = int(0);
                    ended_0 = _S1460;
                    wavelength_15 = _S1540;
                    threshold_0 = width_7;
                    layer_1 = b_7;
                    break;
                }
                float _S1581 = density_11 * _S1576;
                density_11 = _S1581;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S1582 = noiseAddress(_S1505.seed, b_7);
            float3  _S1583 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S1582, &phase_pdf_0);
            (&ray_3)->unit_direction = _S1583;
            uint _S1584 = taken(counts_7, 18U);
            float _S1585 = (F32_min((min_pdf_2), (phase_pdf_0)));
            NEEVertex _S1586 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_3)->origin, _S1459, (&ray_3)->origin);
            nee_vertex_1 = _S1586;
            Vertex _S1587 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_1 = _S1587;
            float _S1588 = (&prev_1)->pdf;
            FKRay _S1589 = ray_3;
            FKHit _S1590 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S1591 = (fcptTraverseInstanceBVH((_S1589), (true), (4.294967296e+09f), (false), (_S1590), (false)));
            hit_3 = _S1591;
            b_5 = b_7;
            spectral_weight_1 = throughput_3;
            counts_7 = _S1584;
            spread_1 = _S1540;
            width_3 = width_7;
            min_pdf_2 = _S1585;
            sky_pdf_1 = _S1588;
        }
        if(_S1458 != int(1))
        {
            spread_1 = wavelength_15;
            width_3 = threshold_0;
            b_5 = layer_1;
            path_done_0 = true;
            break;
        }
        ended_0 = _S1460;
        throughput_3 = spectral_weight_1;
        path_done_0 = false;
        break;
    }
    if(path_done_0)
    {
        return ended_0;
    }
    bool _S1592 = b_5 == 4294967295U;
    bool _S1593 = ((&hit_3)->instance_index) == 4294967295U;
    if(_S1593)
    {
        bool _S1594 = blurs(_S1489, min_pdf_2);
        Reservoir _S1595 = r_9;
        Reservoir _S1596 = chain_1;
        FKRay _S1597 = ray_3;
        Vertex _S1598 = prev_1;
        NEEVertex _S1599 = nee_vertex_1;
        Shift _S1600 = escape_0(&_S1595, replay_1, _S1470, _S1463, _S1461, _S1464, scale_5, strata_1, &_S1596, _S1459, b_5, &_S1597, throughput_3, density_11, &_S1598, &_S1599, sky_pdf_1, _S1477, 0.0f, counts_7, _S1594, sel_4);
        return _S1600;
    }
    FKHit _S1601 = hit_3;
    uint _S1602 = filling_2;
    float3  _S1603 = scatter_in_0;
    float3  _S1604 = extinction_in_0;
    float3  _S1605 = weight_2;
    float3  _S1606 = glowed_0;
    float3  _S1607 = (&ray_3)->origin + make_float3 (_S1601.distance) * (&ray_3)->unit_direction;
    (&ray_3)->origin = _S1607;
    bool _S1608 = (fcptVaryingUsed());
    if(_S1608)
    {
        path_done_0 = _S1602 != 4294967295U;
    }
    else
    {
        path_done_0 = false;
    }
    if(path_done_0)
    {
        bool _S1609 = !replay_1;
        if(_S1609)
        {
            float3  _S1610 = pathColor(throughput_3 * _S1606, _S1477, 0.0f);
            float3  _S1611 = _S1610 / make_float3 (density_11);
            float3  _S1612 = sel_4->glow + _S1611;
            sel_4->glow = _S1612;
        }
        else
        {
        }
        float3  _S1613 = throughput_3 * _S1605;
        throughput_3 = _S1613;
    }
    else
    {
        bool _S1614 = any_0(_S1604 > _S1459);
        if(_S1614)
        {
            float3  _S1615 = flightWeight_0(_S1603, _S1604, _S1601.distance, false);
            float3  _S1616 = throughput_3 * _S1615;
            throughput_3 = _S1616;
        }
        else
        {
        }
    }
    float width_8 = width_3 + spread_1 * _S1601.distance;
    float2  _S1617 = (&dom_4)->raster;
    uint _S1618 = b_5 + 1U;
    path_done_0 = false;
    float2  raster_1 = _S1617;
    layered_0 = false;
    viewed_0 = _S1592;
    b_5 = _S1618;
    width_3 = width_8;
    layer_1 = 0U;
    passed_0 = false;
    wavelength_15 = 0.0f;
    threshold_0 = 0.0f;
    diffused_0 = false;
    spectral_weight_1 = _S1477;
    uint strata_2 = strata_1;
    turned_1 = false;
    is_inside_5 = false;
    chain_throughput_1 = _S1459;
    float3  reconnection_0 = _S1459;
    passes_0 = false;
    for(;;)
    {
        uint b_8;
        uint last_b_1;
        uint layer_2;
        uint counts_9;
        bool passed_1;
        bool turned_2;
        bool is_inside_6;
        bool layered_1;
        bool diffused_1;
        bool viewed_1;
        bool passes_1;
        bool path_done_1;
        float3  throughput_4;
        float3  spectral_weight_2;
        float3  chain_throughput_2;
        float3  reconnection_1;
        float width_9;
        float wavelength_16;
        float threshold_1;
        float min_pdf_4;
        float density_13;
        float sky_pdf_3;
        float spread_4;
        float2  raster_2;
        if(path_done_0)
        {
            if(replay_1)
            {
                collides_0 = true;
            }
            else
            {
                bool _S1619 = regenerating_0(sel_4->sums);
                collides_0 = !_S1619;
            }
            if(collides_0)
            {
                passed_1 = true;
            }
            else
            {
                bool _S1620 = nextPath_0(sel_4, scale_5, _S1459, &r_9, &dom_4);
                passed_1 = !_S1620;
            }
            if(passed_1)
            {
                break;
            }
            Domain _S1621 = dom_4;
            Reservoir _S1622 = r_9;
            float3  _S1623 = _S1621.x1 - _S1621.x0;
            float3  _S1624 = ((((_S1623)) * make_float3(rnorm3df(((_S1623)).x, ((_S1623)).y, ((_S1623)).z))));
            FKRay _S1625 = Ray_x24init_0(_S1621.x1, _S1624);
            ray_3 = _S1625;
            hit_3 = _S1621.hit;
            scatter_in_0 = _S1459;
            weight_2 = _S1477;
            glowed_0 = _S1459;
            extinction_in_0 = _S1459;
            g_in_0 = 0.0f;
            filling_2 = 4294967295U;
            float width_10 = _S1621.width + _S1621.spread * length_0(_S1623);
            nee_vertex_1 = _S1478;
            prev_1 = _S1479;
            Reservoir _S1626 = (Reservoir{});
            chain_1 = _S1626;
            (&chain_1)->seed = _S1622.seed;
            uint _S1627 = extractBits_0(_S1622.path, 24U, 8U);
            uint strata_3 = insertBits_0(0U, _S1627, 24U, 8U);
            (&chain_1)->path = strata_3;
            (&ray_3)->origin = (&dom_4)->x0;
            float _S1628 = length_0((&dom_4)->x1 - (&dom_4)->x0);
            (&hit_3)->distance = _S1628;
            Domain _S1629 = dom_4;
            FKHit _S1630 = hit_3;
            uint _S1631 = filling_2;
            float3  _S1632 = scatter_in_0;
            float3  _S1633 = extinction_in_0;
            float3  _S1634 = weight_2;
            float3  _S1635 = glowed_0;
            float3  _S1636 = (&ray_3)->origin + make_float3 (_S1630.distance) * (&ray_3)->unit_direction;
            (&ray_3)->origin = _S1636;
            bool _S1637 = (fcptVaryingUsed());
            if(_S1637)
            {
                turned_2 = _S1631 != 4294967295U;
            }
            else
            {
                turned_2 = false;
            }
            if(turned_2)
            {
                bool _S1638 = !replay_1;
                if(_S1638)
                {
                    float3  _S1639 = pathColor(_S1635, _S1477, 0.0f);
                    float3  _S1640 = sel_4->glow + _S1639;
                    sel_4->glow = _S1640;
                }
                else
                {
                }
                throughput_4 = _S1634;
            }
            else
            {
                bool _S1641 = any_0(_S1633 > _S1459);
                if(_S1641)
                {
                    float3  _S1642 = flightWeight_0(_S1632, _S1633, _S1630.distance, false);
                    throughput_4 = _S1642;
                }
                else
                {
                    throughput_4 = _S1477;
                }
            }
            float width_11 = _S1629.width + _S1621.spread * _S1630.distance;
            float2  _S1643 = (&dom_4)->raster;
            uint _S1644 = (fcptMaxBounces());
            bool _S1645 = !sel_4->sums;
            if(_S1645)
            {
                uint _S1646 = (U32_min((_S1644), (30U)));
                b_8 = _S1646;
            }
            else
            {
                b_8 = _S1644;
            }
            uint _S1647 = b_8;
            raster_2 = _S1643;
            b_8 = 0U;
            last_b_1 = _S1647;
            width_9 = width_11;
            layer_2 = 0U;
            passed_1 = false;
            wavelength_16 = 0.0f;
            threshold_1 = 0.0f;
            turned_2 = false;
            is_inside_6 = false;
            layered_1 = false;
            spectral_weight_2 = _S1477;
            min_pdf_4 = 4.294967296e+09f;
            diffused_1 = false;
            counts_9 = 0U;
            density_13 = 1.0f;
            strata_2 = strata_3;
            chain_throughput_2 = _S1459;
            reconnection_1 = _S1459;
            viewed_1 = true;
            sky_pdf_3 = 0.0f;
            spread_4 = _S1621.spread;
            passes_1 = false;
            path_done_1 = false;
        }
        else
        {
            raster_2 = raster_1;
            b_8 = b_5;
            last_b_1 = last_b_0;
            width_9 = width_3;
            layer_2 = layer_1;
            passed_1 = passed_0;
            wavelength_16 = wavelength_15;
            throughput_4 = throughput_3;
            threshold_1 = threshold_0;
            turned_2 = turned_1;
            is_inside_6 = is_inside_5;
            layered_1 = layered_0;
            spectral_weight_2 = spectral_weight_1;
            min_pdf_4 = min_pdf_2;
            diffused_1 = diffused_0;
            counts_9 = counts_7;
            density_13 = density_11;
            chain_throughput_2 = chain_throughput_1;
            reconnection_1 = reconnection_0;
            viewed_1 = viewed_0;
            sky_pdf_3 = sky_pdf_1;
            spread_4 = spread_1;
            passes_1 = passes_0;
            path_done_1 = path_done_0;
        }
        float2  _S1648 = make_float2 (-1.0f);
        bool _S1649 = (fcptLampsUsed());
        if(_S1649)
        {
            collides_0 = ((&hit_3)->is_point_light) == 1U;
        }
        else
        {
            collides_0 = false;
        }
        bool _S1650;
        if(replay_1)
        {
            _S1650 = b_8 == _S1461;
        }
        else
        {
            _S1650 = false;
        }
        bool _S1651;
        if(_S1650)
        {
            bool _S1652 = _S1464 == 1U;
            if(_S1652)
            {
                _S1651 = true;
            }
            else
            {
                _S1651 = _S1464 == 2U;
            }
            uint _S1653 = _slang_select(_S1651, 1U,0U);
            _S1651 = _S1461 > (last_b_1 + _S1653);
        }
        else
        {
            _S1651 = false;
        }
        if(_S1651)
        {
            return _S1460;
        }
        bool _S1654;
        if(replay_1)
        {
            _S1654 = _S1463 == 1U;
        }
        else
        {
            _S1654 = false;
        }
        bool _S1655;
        if(_S1654)
        {
            _S1655 = b_8 == _S1462;
        }
        else
        {
            _S1655 = false;
        }
        bool _S1656;
        if(_S1655)
        {
            bool _S1657 = ((&hit_3)->instance_index) != (_S1471.instance_index);
            if(_S1657)
            {
                _S1656 = true;
            }
            else
            {
                _S1656 = ((&hit_3)->triangle_index) != (_S1471.triangle_index);
            }
        }
        else
        {
            _S1656 = false;
        }
        if(_S1656)
        {
            return _S1460;
        }
        FKMedium _S1658 = Medium_x24init_0(_S1459, _S1459, 0.0f);
        BSDFMaterial _S1659 = Material_x24init_0(_S1459, _S1459, 0.0f, 0.0f, 0.0f, 0.0f, _S1459, _S1477, 1.0f, _S1459, _S1459, 0.5f, 0.0f, 0.0f, _S1459, 0.0f, _S1459, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1477, _S1459);
        FKMedium _S1660 = _S1658;
        FKSurface _S1661 = Surface_x24init_0(_S1459, _S1459, 0.0f, &_S1659, false, 0U, 1.0f, false, &_S1660, 4294967295U, _S1459, 0U, 0U);
        FKSurface surface_11 = _S1661;
        bool _S1662 = !collides_0;
        bool scatter_2;
        bool is_inside_7;
        float3  throughput_5;
        float3  front_n_0;
        float geometry_density_0;
        if(_S1662)
        {
            uint _S1663 = noiseAddress((&r_9)->seed, b_8);
            uint _S1664 = arrivalLobe_0(b_8, (&prev_1)->lobe);
            FKSurface _S1665 = (fcptSurfaceAtPath((hit_3), ((&ray_3)->origin), (_S1663), (width_9), (layer_2), (b_8), (_S1664), ((&ray_3)->unit_direction), (raster_2)));
            surface_11 = _S1665;
            float3  _S1666 = (&(&surface_11)->material)->emissive;
            float3  _S1667 = _slang_select(passed_1, _S1459,_S1666);
            (&(&surface_11)->material)->emissive = _S1667;
            uint _S1668 = noiseAddress((&r_9)->seed, b_8);
            Random _S1669 = draw(_S1668, 9U);
            FKSurface _S1670 = surface_11;
            FKSurface _S1671 = uncovered_0(&_S1670, _S1669.value);
            surface_11 = _S1671;
            float3  _S1672 = (&surface_11)->smooth_n;
            float _S1673 = facingSign((&(&surface_11)->material)->transmission, (&surface_11)->geometry_n, (&ray_3)->unit_direction);
            bool _S1674 = _S1673 < 0.0f;
            bool _S1675 = ((&(&surface_11)->material)->transmission) > 0.0f;
            if(_S1675)
            {
                bool _S1676 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                scatter_2 = _S1676;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1677 = surface_11;
            FKSurface _S1678 = facingRay_0(&_S1677, (&ray_3)->unit_direction);
            surface_11 = _S1678;
            if(passed_1)
            {
                bool _S1679 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                is_inside_7 = _S1679;
            }
            else
            {
                is_inside_7 = scatter_2;
            }
            if(is_inside_7)
            {
                float _S1680 = (&hit_3)->distance;
                float3  _S1681 = (&(&surface_11)->material)->absorption;
                float _S1682 = upsample((&(&surface_11)->material)->absorption, wavelength_16);
                float3  _S1683 = make_float3 (_S1682);
                bool _S1684 = wavelength_16 > 0.0f;
                float3  _S1685 = _slang_select(_S1684, _S1683,_S1681);
                float3  _S1686 = beerLambert(_S1680, _S1685);
                float3  _S1687 = throughput_4 * _S1686;
                throughput_5 = _S1687;
            }
            else
            {
                throughput_5 = throughput_4;
            }
            bool _S1688 = !(&surface_11)->skip;
            float geometry_density_1 = (F32_abs((dot_0((&surface_11)->geometry_n, (&ray_3)->unit_direction)))) / ((&hit_3)->distance * (&hit_3)->distance);
            bool _S1689 = b_8 == _S1618;
            if(_S1689)
            {
                float _S1690 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1690;
            }
            else
            {
                geometry_density_0 = threshold_1;
            }
            float _S1691 = geometry_density_0;
            scatter_2 = _S1688;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S1691;
            front_n_0 = _S1672;
            turned_1 = _S1674;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            threshold_0 = threshold_1;
            throughput_5 = throughput_4;
            front_n_0 = _S1459;
            turned_1 = turned_2;
            is_inside_7 = is_inside_6;
        }
        bool _S1692;
        if(scatter_2)
        {
            _S1692 = (&prev_1)->rough;
        }
        else
        {
            _S1692 = false;
        }
        bool _S1693;
        if(_S1692)
        {
            _S1693 = ((&prev_1)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S1693 = false;
        }
        bool _S1694;
        if(_S1693)
        {
            _S1694 = !layered_1;
        }
        else
        {
            _S1694 = false;
        }
        float _S1695 = dot_0((&surface_11)->smooth_n, - (&ray_3)->unit_direction);
        bool _S1696 = (fcptDispersionUsed());
        bool _S1697;
        if(_S1696)
        {
            _S1697 = wavelength_16 == 0.0f;
        }
        else
        {
            _S1697 = false;
        }
        bool _S1698;
        if(_S1697)
        {
            _S1698 = scatter_2;
        }
        else
        {
            _S1698 = false;
        }
        bool _S1699;
        if(_S1698)
        {
            bool _S1700 = dispersive((&surface_11)->material);
            _S1699 = _S1700;
        }
        else
        {
            _S1699 = false;
        }
        float3  throughput_6;
        if(_S1699)
        {
            uint _S1701 = stream((&r_9)->seed, 512U);
            Random _S1702 = pcg(_S1701);
            uint _S1703 = extractBits_0((&r_9)->path, 25U, 7U);
            float _S1704 = (float(_S1703) + _S1702.value) / 128.0f;
            uint _S1705 = extractBits_0((&r_9)->path, 24U, 1U);
            bool _S1706 = _S1705 == 1U;
            float _S1707 = _slang_select(_S1706, _S1704,_S1702.value);
            float2  _S1708 = sampleWavelength(_S1707);
            float wavelength_17 = _S1708.x;
            float3  _S1709 = wavelengthWeights(wavelength_17);
            float3  _S1710 = _S1709 / make_float3 (_S1708.y);
            float _S1711 = upsample(throughput_5, wavelength_17);
            float3  _S1712 = make_float3 (_S1711);
            float _S1713 = upsample(scatter_in_0, wavelength_17);
            float3  _S1714 = make_float3 (_S1713);
            scatter_in_0 = _S1714;
            float _S1715 = upsample(extinction_in_0, wavelength_17);
            float3  _S1716 = make_float3 (_S1715);
            extinction_in_0 = _S1716;
            wavelength_15 = wavelength_17;
            throughput_6 = _S1712;
            spectral_weight_1 = _S1710;
        }
        else
        {
            wavelength_15 = wavelength_16;
            throughput_6 = throughput_5;
            spectral_weight_1 = spectral_weight_2;
        }
        float _S1717 = blurOf(_S1489, min_pdf_4);
        BSDFMaterial _S1718 = blurred((&surface_11)->material, _S1717);
        (&surface_11)->material = _S1718;
        uint _S1719 = _slang_select(diffused_1, _S1495,0U);
        BSDFMaterial material_32 = pathMaterial((&surface_11)->material, wavelength_15);
        bool _S1720 = (fcptHairUsed());
        bool _S1721;
        if(_S1720)
        {
            _S1721 = (dot_0((&surface_11)->hair, (&surface_11)->hair)) > 0.0f;
        }
        else
        {
            _S1721 = false;
        }
        bool _S1722;
        if(_S1721)
        {
            _S1722 = true;
        }
        else
        {
            BSDFMaterial _S1723 = material_32;
            bool _S1724 = isTranslucent_0(&_S1723);
            _S1722 = _S1724;
        }
        bool _S1725;
        if(_S1722)
        {
            _S1725 = true;
        }
        else
        {
            bool _S1726 = (material_32.transmission) > 0.0f;
            if(_S1726)
            {
                uint _S1727 = (fcptLayers((hit_3)));
                _S1725 = _S1727 == 1U;
            }
            else
            {
                _S1725 = false;
            }
        }
        float2  _S1728 = wavelengthEta(material_32, _S1695, wavelength_15);
        Facets facets_7;
        if(_S1721)
        {
            Facets _S1729 = Facets_x24init_0(_S1459, _S1459);
            facets_7 = _S1729;
        }
        else
        {
            Facets _S1730 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_32, (&surface_11)->random_state);
            facets_7 = _S1730;
        }
        bool _S1731 = ((&surface_11)->closure_count) >= 2U;
        bool _S1732 = b_8 <= last_b_1;
        bool _S1733;
        if(_S1732)
        {
            bool _S1734 = withinLimits(counts_9, limits_2);
            _S1733 = _S1734;
        }
        else
        {
            _S1733 = false;
        }
        bool _S1735 = !_S1733;
        bool _S1736;
        if(_S1735)
        {
            _S1736 = b_8 < 30U;
        }
        else
        {
            _S1736 = false;
        }
        bool _S1737;
        if(_S1736)
        {
            uint _S1738 = extractBits_0(counts_9, 24U, 5U);
            uint _S1739 = extractBits_0(limits_2, 24U, 5U);
            _S1737 = _S1738 <= _S1739;
        }
        else
        {
            _S1737 = false;
        }
        bool nee_1;
        if(scatter_2)
        {
            nee_1 = _S1733;
        }
        else
        {
            nee_1 = false;
        }
        bool _S1740;
        if(nee_1)
        {
            _S1740 = _S1731;
        }
        else
        {
            _S1740 = false;
        }
        bool nee_2;
        if(_S1740)
        {
            bool _S1741 = closuresNEE((&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1717, _S1695, _S1728.x, _S1728.y);
            nee_2 = _S1741;
        }
        else
        {
            if(nee_1)
            {
                bool _S1742 = neeDecision(material_32, _S1695, _S1728.x, _S1728.y);
                nee_2 = _S1742;
            }
            else
            {
                nee_2 = nee_1;
            }
        }
        bool _S1743;
        if(passed_1)
        {
            _S1743 = true;
        }
        else
        {
            _S1743 = layer_2 != 0U;
        }
        bool nee_3;
        if(_S1743)
        {
            nee_3 = false;
        }
        else
        {
            nee_3 = nee_2;
        }
        float3  _S1744 = emitted_0(material_32.emissive, (&ray_3)->unit_direction, front_n_0);
        float3  emission_0;
        if(collides_0)
        {
            uint _S1745 = arrivalLobe_0(b_8, (&prev_1)->lobe);
            float3  _S1746 = (fcptCalculatePointLightContrib(((&hit_3)->instance_index), ((&ray_3)->unit_direction), (b_8), (_S1745), ((&hit_3)->distance)));
            emission_0 = _S1746;
        }
        else
        {
            emission_0 = _S1744;
        }
        bool _S1747 = !replay_1;
        bool _S1748;
        if(_S1747)
        {
            _S1748 = true;
        }
        else
        {
            _S1748 = b_8 >= _S1470;
        }
        bool _S1749;
        if(_S1748)
        {
            float _S1750 = rgb_to_greyscale(emission_0);
            _S1749 = _S1750 > 0.0f;
        }
        else
        {
            _S1749 = false;
        }
        float3  emission_1;
        if(_S1749)
        {
            NEEVertex _S1751 = nee_vertex_1;
            FKHit _S1752 = hit_3;
            float _S1753 = emissionWeight_0(&_S1751, &_S1752, (&ray_3)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1753);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1754;
        if(replay_1)
        {
            _S1754 = _S1463 == 1U;
        }
        else
        {
            _S1754 = false;
        }
        bool _S1755;
        if(_S1754)
        {
            _S1755 = b_8 > _S1462;
        }
        else
        {
            _S1755 = false;
        }
        bool _S1756;
        if(_S1755)
        {
            _S1756 = b_8 == _S1461;
        }
        else
        {
            _S1756 = false;
        }
        bool _S1757;
        if(_S1756)
        {
            bool _S1758 = _S1464 == 1U;
            if(_S1758)
            {
                _S1757 = true;
            }
            else
            {
                _S1757 = _S1464 == 2U;
            }
        }
        else
        {
            _S1757 = false;
        }
        if(_S1757)
        {
            bool _S1759 = collides_0 != (_S1464 == 2U);
            if(_S1759)
            {
                return _S1460;
            }
            float3  _S1760 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
            return Shift_x24init_0(_S1760 / make_float3 ((&r_9)->jac), density_13 / (&r_9)->jac);
        }
        uint _S1761 = extractBits_0((&chain_1)->path, 10U, 2U);
        bool _S1762 = _S1761 == 1U;
        Reservoir here_0 = chain_1;
        uint _S1763 = insertBits_0(strata_2, b_8, 5U, 5U);
        uint _S1764 = insertBits_0(_S1763, 1U, 10U, 2U);
        uint _S1765 = insertBits_0(_S1764, (&prev_1)->lobe, 15U, 3U);
        bool _S1766 = (&prev_1)->inside;
        uint _S1767 = _slang_select(_S1766, 1U,0U);
        uint _S1768 = insertBits_0(_S1765, _S1767, 22U, 1U);
        (&here_0)->path = _S1768;
        uint _S1769 = (&here_0)->path;
        bool _S1770 = wavelength_15 > 0.0f;
        uint _S1771 = _slang_select(_S1770, 1U,0U);
        uint _S1772 = insertBits_0(_S1769, _S1771, 23U, 1U);
        (&here_0)->path = _S1772;
        float _S1773 = (&prev_1)->pdf * geometry_density_0;
        (&here_0)->jac = _S1773;
        fcptWithReservoirHit((&here_0), (&hit_3));
        bool _S1774;
        if(replay_1)
        {
            _S1774 = _S1463 == 1U;
        }
        else
        {
            _S1774 = false;
        }
        bool _S1775;
        if(_S1774)
        {
            _S1775 = b_8 == _S1462;
        }
        else
        {
            _S1775 = false;
        }
        bool _S1776 = b_8 == _S1470;
        bool _S1777;
        if(_S1776)
        {
            bool _S1778 = !scatter_2;
            if(_S1778)
            {
                _S1777 = true;
            }
            else
            {
                bool _S1779 = _S1463 != 1U;
                if(_S1779)
                {
                    _S1777 = _S1463 != 3U;
                }
                else
                {
                    _S1777 = false;
                }
            }
        }
        else
        {
            _S1777 = false;
        }
        bool _S1780;
        if(_S1777)
        {
            _S1780 = _S1463 == 2U;
        }
        else
        {
            _S1780 = false;
        }
        bool _S1781;
        if(_S1780)
        {
            _S1781 = !_S1694;
        }
        else
        {
            _S1781 = false;
        }
        bool _S1782;
        if(_S1781)
        {
            _S1782 = _S1464 != 4U;
        }
        else
        {
            _S1782 = false;
        }
        bool _S1783 = _S1462 == _S1461;
        bool _S1784;
        if(_S1783)
        {
            _S1784 = _S1464 == 0U;
        }
        else
        {
            _S1784 = false;
        }
        bool _S1785;
        if(_S1784)
        {
            _S1785 = ((&hit_3)->instance_index) == (_S1471.instance_index);
        }
        else
        {
            _S1785 = false;
        }
        bool _S1786;
        if(_S1785)
        {
            _S1786 = ((&hit_3)->triangle_index) == (_S1471.triangle_index);
        }
        else
        {
            _S1786 = false;
        }
        bool _S1787;
        if(_S1786)
        {
            _S1787 = _S1694;
        }
        else
        {
            _S1787 = false;
        }
        bool _S1788 = _slang_select(_S1775, _S1787,_S1782);
        bool _S1789;
        if(nee_3)
        {
            _S1789 = _slang_select(replay_1, _S1788,scatter_2);
        }
        else
        {
            _S1789 = false;
        }
        TreeSample _S1790 = TreeSample_x24init_0(_S1459, _S1459, 0.0f, 0U);
        uint2  _S1791 = make_uint2 (0U);
        float2  _S1792 = make_float2 (0.0f);
        FKHit _S1793 = Hit_x24init_0(_S1792, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1794 = _S1793;
        ShadowContext _S1795 = ShadowContext_x24init_0(_S1459, _S1459, _S1791, _S1459, 0U, 0U, false, 0.0f, 0.0f, &_S1794, false);
        bool _S1796;
        if(nee_3)
        {
            _S1796 = _S1748;
        }
        else
        {
            _S1796 = false;
        }
        ShadowContext context_5;
        if(_S1796)
        {
            uint _S1797 = arrivalLobe_0(b_8, (&prev_1)->lobe);
            FKMedium _S1798 = (fcptOutsideMedium((hit_3)));
            FKSurface _S1799 = surface_11;
            FKHit _S1800 = hit_3;
            FKMedium _S1801 = _S1798;
            ShadowContext _S1802 = shadowContext_0(&_S1799, turned_1, extinction_in_0, filling_2, (&ray_3)->unit_direction, b_8, _S1797, (&hit_3)->distance, width_9, &_S1800, _S1721, &_S1801);
            context_5 = _S1802;
        }
        else
        {
            context_5 = _S1795;
        }
        float3  lit_0;
        TreeSample light_4;
        if(_S1789)
        {
            float3  light_n_0 = (&surface_11)->smooth_n;
            float3  _S1803 = _slang_select(_S1721, _S1459,light_n_0);
            uint _S1804 = noiseAddress((&r_9)->seed, b_8);
            ShadowContext _S1805 = context_5;
            TreeSample _S1806 = sampleLightTree_0((&ray_3)->origin, _S1803, (&surface_11)->geometry_n, (&surface_11)->geometry_offset, _S1725, _S1804, &_S1805);
            bool _S1807 = any_0((_S1806.radiance) != _S1459);
            if(_S1807)
            {
                bool _S1808 = b_8 < last_b_1;
                if(_S1721)
                {
                    FKSurface _S1809 = surface_11;
                    TreeSample _S1810 = _S1806;
                    float3  _S1811 = hairLight_0(&_S1809, (&ray_3)->unit_direction, &_S1810, _S1808);
                    lit_0 = _S1811;
                }
                else
                {
                    if(_S1731)
                    {
                        TreeSample _S1812 = _S1806;
                        FKSurface _S1813 = surface_11;
                        float3  _S1814 = closuresLight_0((&ray_3)->unit_direction, &_S1812, &_S1813, wavelength_15, _S1717, _S1719, _S1728, _S1808);
                        lit_0 = _S1814;
                    }
                    else
                    {
                        float _S1815 = _S1728.x;
                        float _S1816 = _S1728.y;
                        TreeSample _S1817 = _S1806;
                        BSDFMaterial _S1818 = material_32;
                        Facets _S1819 = facets_7;
                        float3  _S1820 = lightBSDF_0((&ray_3)->unit_direction, &_S1817, (&surface_11)->smooth_n, (&surface_11)->geometry_n, &_S1818, _S1815, _S1816, _S1808, &_S1819, _S1719);
                        lit_0 = _S1820;
                    }
                }
            }
            else
            {
                lit_0 = _S1459;
            }
            light_4 = _S1806;
        }
        else
        {
            light_4 = _S1790;
            lit_0 = _S1459;
        }
        bool _S1821;
        bool viewed_2;
        bool _S1822;
        bool refracted_9;
        bool _S1823;
        float3  throughput_7;
        float density_14;
        if(_S1775)
        {
            bool _S1824 = !_S1694;
            if(_S1824)
            {
                return _S1460;
            }
            uint _S1825 = extractBits_0((&r_9)->path, 23U, 1U);
            bool _S1826 = _S1770 != (_S1825 == 1U);
            if(_S1826)
            {
                return _S1460;
            }
            float3  throughput_8 = throughput_6 * make_float3 (geometry_density_0);
            float density_15 = density_13 * geometry_density_0;
            if(_S1783)
            {
                _S1821 = _S1464 == 1U;
            }
            else
            {
                _S1821 = false;
            }
            if(_S1821)
            {
                float3  _S1827 = pathColor(throughput_8 * emission_1, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S1827 / make_float3 ((&r_9)->jac), density_15 / (&r_9)->jac);
            }
            if(_S1783)
            {
                viewed_2 = _S1464 == 0U;
            }
            else
            {
                viewed_2 = false;
            }
            if(viewed_2)
            {
                bool _S1828 = !nee_3;
                if(_S1828)
                {
                    path_done_0 = true;
                }
                else
                {
                    float _S1829 = rgb_to_greyscale(light_4.radiance);
                    path_done_0 = !(_S1829 > 0.0f);
                }
                if(path_done_0)
                {
                    return _S1460;
                }
                float3  _S1830 = pathColor(throughput_8 * lit_0, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S1830 / make_float3 ((&r_9)->jac), density_15 / (&r_9)->jac);
            }
            if(_S1783)
            {
                _S1822 = _S1464 == 4U;
            }
            else
            {
                _S1822 = false;
            }
            if(_S1822)
            {
                bool _S1831 = !nee_3;
                if(_S1831)
                {
                    return _S1460;
                }
                if(_S1721)
                {
                    Facets _S1832 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_32, (&surface_11)->random_state);
                    facets_7 = _S1832;
                }
                if(_S1731)
                {
                    float _S1833 = _S1728.x;
                    float _S1834 = _S1728.y;
                    float _S1835 = environmentPdf_0((&r_9)->dir);
                    float3  _S1836 = closuresSky_0((&ray_3)->unit_direction, (&r_9)->dir, (&surface_11)->smooth_n, (&surface_11)->geometry_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1717, _S1719, _S1833, _S1834, is_inside_7, (&surface_11)->random_state, _S1835, b_8 < last_b_1, b_8 + 1U);
                    float3  _S1837 = pathColor(throughput_8 * (_S1836 * (&r_9)->radiance), spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1837 / make_float3 ((&r_9)->jac), density_15 / (&r_9)->jac);
                }
                bool _S1838 = (fcptWorldReadsPath());
                if(_S1838)
                {
                    float _S1839 = environmentPdf_0((&r_9)->dir);
                    bool _S1840 = b_8 < last_b_1;
                    FKSurface _S1841 = surface_11;
                    BSDFMaterial _S1842 = material_32;
                    Facets _S1843 = facets_7;
                    FixedArray<float3 , 6>  terms_6;
                    FixedArray<float, 6>  pdfs_8;
                    float3  _S1844 = skyLobes_0((&ray_3)->unit_direction, (&r_9)->dir, &_S1841, &_S1842, _S1728, is_inside_7, &_S1843, _S1839, _S1719, _S1840, &terms_6, &pdfs_8);
                    uint _S1845 = b_8 + 1U;
                    FixedArray<float3 , 6>  _S1846 = terms_6;
                    FixedArray<float, 6>  _S1847 = pdfs_8;
                    float3  _S1848 = skyColor_0((&r_9)->dir, &_S1846, &_S1847, _S1845);
                    float3  _S1849 = pathColor(throughput_8 * (_S1848 * (&r_9)->radiance), spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1849 / make_float3 ((&r_9)->jac), density_15 / (&r_9)->jac);
                }
                float _S1850 = environmentPdf_0((&r_9)->dir);
                bool _S1851 = b_8 < last_b_1;
                FKSurface _S1852 = surface_11;
                BSDFMaterial _S1853 = material_32;
                Facets _S1854 = facets_7;
                FixedArray<float3 , 6>  terms_7;
                FixedArray<float, 6>  pdfs_9;
                float3  _S1855 = skyLobes_0((&ray_3)->unit_direction, (&r_9)->dir, &_S1852, &_S1853, _S1728, is_inside_7, &_S1854, _S1850, _S1719, _S1851, &terms_7, &pdfs_9);
                float3  _S1856 = pathColor(throughput_8 * _S1855 * (&r_9)->radiance, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S1856 / make_float3 ((&r_9)->jac), density_15 / (&r_9)->jac);
            }
            uint _S1857 = extractBits_0((&r_9)->path, 21U, 1U);
            bool _S1858 = nee_3 != (_S1857 == 1U);
            if(_S1858)
            {
                return _S1460;
            }
            throughput_7 = throughput_8;
            density_14 = density_15;
        }
        else
        {
            if(replay_1)
            {
                _S1821 = _S1776;
            }
            else
            {
                _S1821 = false;
            }
            if(_S1821)
            {
                bool _S1859 = !scatter_2;
                if(_S1859)
                {
                    viewed_2 = true;
                }
                else
                {
                    bool _S1860 = _S1463 != 1U;
                    if(_S1860)
                    {
                        viewed_2 = _S1463 != 3U;
                    }
                    else
                    {
                        viewed_2 = false;
                    }
                }
            }
            else
            {
                viewed_2 = false;
            }
            if(viewed_2)
            {
                bool _S1861 = _S1463 == 2U;
                if(_S1861)
                {
                    path_done_0 = nee_3;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    path_done_0 = !_S1694;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    path_done_0 = _S1464 == 4U;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    if(_S1721)
                    {
                        return _S1460;
                    }
                    uint _S1862 = noiseAddress((&r_9)->seed, b_8);
                    bool _S1863 = b_8 < last_b_1;
                    FKRay _S1864 = ray_3;
                    FKSurface _S1865 = surface_11;
                    Facets _S1866 = facets_7;
                    ShadowContext _S1867 = context_5;
                    SkySample _S1868 = sampleSky_0(&_S1864, &_S1865, wavelength_15, _S1717, _S1719, _S1728, is_inside_7, _S1862, &_S1866, _S1863, &_S1867);
                    float3  _S1869 = pathColor(throughput_6 * _S1868.color, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1869, 1.0f);
                }
                if(_S1861)
                {
                    path_done_0 = nee_3;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    path_done_0 = !_S1694;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    float _S1870 = rgb_to_greyscale(light_4.radiance);
                    bool _S1871 = !(_S1870 > 0.0f);
                    if(_S1871)
                    {
                        return _S1460;
                    }
                    float3  _S1872 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1872, 1.0f);
                }
                if(_S1469)
                {
                    path_done_0 = _S1464 == 2U;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    path_done_0 = collides_0;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    float3  _S1873 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1873, 1.0f);
                }
                if(_S1469)
                {
                    path_done_0 = _S1464 == 1U;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    path_done_0 = scatter_2;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    path_done_0 = !_S1694;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    float3  _S1874 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1874, 1.0f);
                }
                return _S1460;
            }
            else
            {
                if(_S1747)
                {
                    _S1822 = scatter_2;
                }
                else
                {
                    _S1822 = false;
                }
                if(_S1822)
                {
                    bool _S1875 = b_8 > 0U;
                    if(_S1875)
                    {
                        Reservoir candidate_4 = chain_1;
                        if(_S1762)
                        {
                            float3  _S1876 = safeDivide(throughput_6 * emission_1, chain_throughput_2);
                            (&candidate_4)->radiance = _S1876;
                        }
                        else
                        {
                            if(_S1694)
                            {
                                candidate_4 = here_0;
                            }
                        }
                        float3  _S1877 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                        Reservoir _S1878 = withEnd(candidate_4, 1U, b_8, _S1877, counts_9);
                        offer(sel_4, _S1878, _S1877 * make_float3 (scale_5) / make_float3 (density_13));
                    }
                    else
                    {
                        float3  _S1879 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                        float3  _S1880 = clampContribution(_S1879, sel_4->clamps.x / scale_5);
                        float3  _S1881 = sel_4->glow + _S1880;
                        sel_4->glow = _S1881;
                    }
                    if(nee_3)
                    {
                        float3  _S1882 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_15);
                        Reservoir candidate_5 = chain_1;
                        if(_S1762)
                        {
                            float3  _S1883 = safeDivide(_S1882, chain_throughput_2);
                            (&candidate_5)->radiance = _S1883;
                            bool _S1884 = blurs(_S1489, min_pdf_4);
                            uint _S1885 = suffixBounces(counts_9, (&chain_1)->bounces, false, _S1884);
                            (&candidate_5)->bounces = _S1885;
                        }
                        else
                        {
                            if(_S1694)
                            {
                                candidate_5 = here_0;
                                uint _S1886 = insertBits_0((&candidate_5)->path, 1U, 21U, 1U);
                                (&candidate_5)->path = _S1886;
                                (&candidate_5)->dir = light_4.dir;
                                (&candidate_5)->radiance = light_4.radiance;
                            }
                            else
                            {
                                uint _S1887 = insertBits_0(strata_2, b_8 + 1U, 5U, 5U);
                                uint _S1888 = insertBits_0(_S1887, 2U, 10U, 2U);
                                (&candidate_5)->path = _S1888;
                            }
                        }
                        Reservoir _S1889 = withEnd(candidate_5, 0U, b_8, _S1882, counts_9);
                        offer(sel_4, _S1889, _S1882 * make_float3 (scale_5) / make_float3 (density_13));
                    }
                    if(nee_3)
                    {
                        refracted_9 = !_S1721;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        bool _S1890 = environmentMapped_0();
                        _S1823 = _S1890;
                    }
                    else
                    {
                        _S1823 = false;
                    }
                    if(_S1823)
                    {
                        uint _S1891 = noiseAddress((&r_9)->seed, b_8);
                        bool _S1892 = b_8 < last_b_1;
                        FKRay _S1893 = ray_3;
                        FKSurface _S1894 = surface_11;
                        Facets _S1895 = facets_7;
                        ShadowContext _S1896 = context_5;
                        SkySample _S1897 = sampleSky_0(&_S1893, &_S1894, wavelength_15, _S1717, _S1719, _S1728, is_inside_7, _S1891, &_S1895, _S1892, &_S1896);
                        float3  _S1898 = pathColor(throughput_6 * _S1897.color, spectral_weight_1, wavelength_15);
                        Reservoir candidate_6 = chain_1;
                        if(_S1762)
                        {
                            float3  _S1899 = safeDivide(_S1898, chain_throughput_2);
                            (&candidate_6)->radiance = _S1899;
                            bool _S1900 = blurs(_S1489, min_pdf_4);
                            uint _S1901 = suffixBounces(counts_9, (&chain_1)->bounces, false, _S1900);
                            (&candidate_6)->bounces = _S1901;
                        }
                        else
                        {
                            if(_S1694)
                            {
                                candidate_6 = here_0;
                                uint _S1902 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S1902;
                                (&candidate_6)->dir = _S1897.dir;
                                (&candidate_6)->radiance = _S1897.radiance;
                            }
                            else
                            {
                                uint _S1903 = insertBits_0(strata_2, b_8 + 1U, 5U, 5U);
                                uint _S1904 = insertBits_0(_S1903, 2U, 10U, 2U);
                                (&candidate_6)->path = _S1904;
                            }
                        }
                        Reservoir _S1905 = withEnd(candidate_6, 4U, b_8, _S1898, counts_9);
                        offer(sel_4, _S1905, _S1898 * make_float3 (scale_5) / make_float3 (density_13));
                    }
                }
            }
            throughput_7 = throughput_6;
            density_14 = density_13;
        }
        if(scatter_2)
        {
            if(_S1733)
            {
                _S1821 = true;
            }
            else
            {
                _S1821 = _S1737;
            }
        }
        else
        {
            _S1821 = false;
        }
        uint last_b_2;
        uint counts_10;
        uint b_9;
        bool _S1906;
        bool wrong_side_0;
        bool _S1907;
        bool last_0;
        bool _S1908;
        bool _S1909;
        bool straight_0;
        bool _S1910;
        bool _S1911;
        bool _S1912;
        bool _S1913;
        bool _S1914;
        bool _S1915;
        bool _S1916;
        bool _S1917;
        bool _S1918;
        bool _S1919;
        bool _S1920;
        bool collides_1;
        bool _S1921;
        bool _S1922;
        bool _S1923;
        bool _S1924;
        bool diffused_2;
        bool _S1925;
        bool passes_2;
        bool _S1926;
        bool _S1927;
        bool _S1928;
        bool _S1929;
        bool _S1930;
        bool _S1931;
        bool diffused_3;
        bool is_inside_8;
        float3  reconnection_2;
        float3  throughput_9;
        float3  throughput_10;
        float3  throughput_11;
        float3  chain_throughput_3;
        float sky_pdf_4;
        float spread_5;
        float density_16;
        float density_17;
        float min_pdf_5;
        if(_S1821)
        {
            if(replay_1)
            {
                viewed_2 = _S1776;
            }
            else
            {
                viewed_2 = false;
            }
            uint _S1932 = extractBits_0((&r_9)->path, 15U, 3U);
            uint _S1933 = extractBits_0((&r_9)->path, 18U, 3U);
            uint _S1934 = _slang_select(_S1775, _S1933,_S1932);
            float3  _S1935 = (&r_9)->dir;
            bool refracted_10 = _S1934 == 1U;
            SampleBSDF _S1936 = SampleBSDF_x24init_0(_S1459, _S1459, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_6 = _S1936;
            if(_S1731)
            {
                _S1822 = !_S1721;
            }
            else
            {
                _S1822 = false;
            }
            Facets facets_8;
            BSDFMaterial material_33;
            if(_S1822)
            {
                ClosurePick_0 _S1937 = closuresPick_0((&ray_3)->unit_direction, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1717, (&surface_11)->random_state);
                bool _S1938 = (_S1937.total_4) > 0.0f;
                if(_S1938)
                {
                    material_33 = _S1937.material_26;
                    facets_8 = _S1937.facets_4;
                }
                else
                {
                    material_33 = material_32;
                    facets_8 = facets_7;
                }
                sky_pdf_4 = _S1937.total_4;
            }
            else
            {
                material_33 = material_32;
                sky_pdf_4 = 1.0f;
                facets_8 = facets_7;
            }
            if(viewed_2)
            {
                uint _S1939 = extractBits_0((&r_9)->path, 22U, 1U);
                bool _S1940 = is_inside_7 != (_S1939 == 1U);
                if(_S1940)
                {
                    return _S1460;
                }
                bool _S1941 = _S1463 == 1U;
                if(_S1941)
                {
                    float3  _S1942 = (fcptHitPosition((_S1471)));
                    reconnection_2 = _S1942;
                }
                else
                {
                    reconnection_2 = reconnection_1;
                }
                if(refracted_10)
                {
                    refracted_9 = true;
                }
                else
                {
                    BSDFMaterial _S1943 = material_33;
                    bool _S1944 = isTranslucent_0(&_S1943);
                    if(_S1944)
                    {
                        refracted_9 = _S1934 == 0U;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        float3  _S1945 = (&surface_11)->smooth_n;
                        float3  _S1946 = (&r_9)->dir;
                        float3  _S1947 = reconnection_2 - (&ray_3)->origin;
                        float3  _S1948 = _slang_select(_S1941, _S1947,_S1946);
                        _S1823 = (dot_0(_S1945, _S1948) * _S1695) < 0.0f;
                    }
                    else
                    {
                        _S1823 = false;
                    }
                    refracted_9 = _S1823;
                }
                if(_S1941)
                {
                    float3  _S1949 = (&ray_3)->origin;
                    float _S1950 = (&surface_11)->geometry_offset;
                    float3  _S1951 = (&surface_11)->smooth_n;
                    float3  _S1952 = - (&surface_11)->smooth_n;
                    bool _S1953 = is_inside_7 != refracted_9;
                    float3  _S1954 = _slang_select(_S1953, _S1952,_S1951);
                    float3  _S1955 = reconnection_2 - (_S1949 + make_float3 (_S1950) * _S1954);
                    float3  _S1956 = ((((_S1955)) * make_float3(rnorm3df(((_S1955)).x, ((_S1955)).y, ((_S1955)).z))));
                    throughput_9 = _S1956;
                }
                else
                {
                    throughput_9 = _S1935;
                }
                bool _S1957 = !_S1721;
                if(_S1957)
                {
                    bool _S1958 = wrongSide_0(is_inside_7, refracted_9, throughput_9, (&surface_11)->geometry_n);
                    _S1823 = _S1958;
                }
                else
                {
                    _S1823 = false;
                }
                if(_S1823)
                {
                    return _S1460;
                }
                float3  _S1959 = reconnection_2;
                reconnection_2 = throughput_9;
                last_b_2 = _S1934;
                throughput_9 = _S1959;
                wrong_side_0 = false;
            }
            else
            {
                bool _S1960 = !_S1775;
                if(_S1960)
                {
                    if(_S1731)
                    {
                        refracted_9 = !_S1721;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        _S1823 = !(sky_pdf_4 > 0.0f);
                    }
                    else
                    {
                        _S1823 = false;
                    }
                    if(_S1823)
                    {
                        if(replay_1)
                        {
                            return _S1460;
                        }
                        b_9 = b_8;
                        path_done_0 = true;
                        layered_0 = layered_1;
                        viewed_0 = viewed_1;
                        last_b_0 = last_b_1;
                        width_3 = width_9;
                        layer_1 = layer_2;
                        passed_0 = passed_1;
                        throughput_3 = throughput_7;
                        min_pdf_2 = min_pdf_4;
                        diffused_2 = diffused_1;
                        counts_7 = counts_9;
                        density_11 = density_14;
                        is_inside_8 = is_inside_7;
                        chain_throughput_3 = chain_throughput_2;
                        reconnection_2 = reconnection_1;
                        sky_pdf_1 = sky_pdf_3;
                        spread_1 = spread_4;
                        passes_2 = passes_1;
                        uint _S1961 = b_9 + 1U;
                        raster_1 = _S1648;
                        b_5 = _S1961;
                        diffused_0 = diffused_2;
                        is_inside_5 = is_inside_8;
                        chain_throughput_1 = chain_throughput_3;
                        reconnection_0 = reconnection_2;
                        passes_0 = passes_2;
                        continue;
                    }
                    SampleBSDF bsdf_sampled_0;
                    if(_S1721)
                    {
                        SampleBSDF _S1962 = (fcptSampleHair(((&surface_11)->hair), (material_33.albedo), (material_33.specular_tint), ((&ray_3)->unit_direction), ((&surface_11)->random_state)));
                        bsdf_sampled_0 = _S1962;
                    }
                    else
                    {
                        SampleBSDF _S1963 = sampleBSDF((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_33, _S1728.x, _S1728.y, facets_8, (&surface_11)->random_state, _S1792);
                        bsdf_sampled_0 = _S1963;
                    }
                    if(_S1721)
                    {
                        _S1906 = !(((&bsdf_sampled_0)->pdf) > 0.0f);
                    }
                    else
                    {
                        _S1906 = false;
                    }
                    if(_S1906)
                    {
                        if(replay_1)
                        {
                            return _S1460;
                        }
                        b_9 = b_8;
                        path_done_0 = true;
                        layered_0 = layered_1;
                        viewed_0 = viewed_1;
                        last_b_0 = last_b_1;
                        width_3 = width_9;
                        layer_1 = layer_2;
                        passed_0 = passed_1;
                        throughput_3 = throughput_7;
                        min_pdf_2 = min_pdf_4;
                        diffused_2 = diffused_1;
                        counts_7 = counts_9;
                        density_11 = density_14;
                        is_inside_8 = is_inside_7;
                        chain_throughput_3 = chain_throughput_2;
                        reconnection_2 = reconnection_1;
                        sky_pdf_1 = sky_pdf_3;
                        spread_1 = spread_4;
                        passes_2 = passes_1;
                        uint _S1961 = b_9 + 1U;
                        raster_1 = _S1648;
                        b_5 = _S1961;
                        diffused_0 = diffused_2;
                        is_inside_5 = is_inside_8;
                        chain_throughput_1 = chain_throughput_3;
                        reconnection_0 = reconnection_2;
                        passes_0 = passes_2;
                        continue;
                    }
                    bool _S1964 = !_S1721;
                    if(_S1964)
                    {
                        bool _S1965 = wrongSide_0(is_inside_7, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n);
                        wrong_side_0 = _S1965;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        _S1907 = (material_33.transmission) > 0.0f;
                    }
                    else
                    {
                        _S1907 = false;
                    }
                    if(_S1907)
                    {
                        last_0 = (material_33.roughness) > 0.0f;
                    }
                    else
                    {
                        last_0 = false;
                    }
                    if(last_0)
                    {
                        float _S1966 = _S1728.x;
                        float _S1967 = _S1728.y;
                        Facets _S1968 = drawFacets((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_33, (&bsdf_sampled_0)->random_state);
                        SampleBSDF _S1969 = sampleBSDF((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_33, _S1966, _S1967, _S1968, (&bsdf_sampled_0)->random_state, _S1792);
                        (&bsdf_sampled_0)->unit_direction = _S1969.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S1969.refracted;
                        (&bsdf_sampled_0)->throughput = _S1969.throughput;
                        (&bsdf_sampled_0)->lobe = _S1969.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S1970 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n)) * (&surface_11)->geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S1970;
                        }
                    }
                    if(_S1731)
                    {
                        _S1908 = _S1964;
                    }
                    else
                    {
                        _S1908 = false;
                    }
                    if(_S1908)
                    {
                        float3  _S1971 = (&bsdf_sampled_0)->throughput * make_float3 (sky_pdf_4);
                        (&bsdf_sampled_0)->throughput = _S1971;
                    }
                    uint _S1972 = (&bsdf_sampled_0)->lobe;
                    float3  _S1973 = (&bsdf_sampled_0)->unit_direction;
                    bool _S1974 = (&bsdf_sampled_0)->refracted;
                    lobe_6 = bsdf_sampled_0;
                    float _S1975 = (&bsdf_sampled_0)->pdf;
                    float _S1976 = _slang_select(wrong_side_0, 0.0f,_S1975);
                    (&lobe_6)->pdf = _S1976;
                    reconnection_2 = _S1973;
                    last_b_2 = _S1972;
                    refracted_9 = _S1974;
                }
                else
                {
                    reconnection_2 = _S1935;
                    last_b_2 = _S1934;
                    wrong_side_0 = false;
                    refracted_9 = refracted_10;
                }
                throughput_9 = reconnection_1;
            }
            if(viewed_2)
            {
                _S1823 = true;
            }
            else
            {
                _S1823 = _S1775;
            }
            if(_S1823)
            {
                if(_S1721)
                {
                    SampleBSDF _S1977 = (fcptConnectHair(((&surface_11)->hair), (material_33.albedo), (material_33.specular_tint), ((&ray_3)->unit_direction), (reconnection_2)));
                    lobe_6 = _S1977;
                }
                else
                {
                    bool _S1978 = !_S1731;
                    if(_S1978)
                    {
                        _S1906 = true;
                    }
                    else
                    {
                        _S1906 = sky_pdf_4 > 0.0f;
                    }
                    if(_S1906)
                    {
                        float3  _S1979 = (&ray_3)->unit_direction;
                        float3  _S1980 = negate_0(_S1979);
                        float _S1981 = sign_0(_S1695);
                        float3  _S1982 = (&surface_11)->smooth_n * make_float3 (_S1981);
                        float _S1983 = dot_0(_S1982, reconnection_2);
                        float _S1984 = material_33.roughness;
                        float _S1985 = _S1984 * _S1984;
                        AnisotropicFrame _S1986 = anisotropicFrame(material_33, _S1982);
                        SheenProfile _S1987 = sheenProfile(_S1980, _S1982, material_33);
                        CoatFrame _S1988 = coatFrame(material_33, _S1982);
                        float3  _S1989 = coatSeries(_S1988, material_33);
                        float3  _S1990 = reflectedHalf(_S1979, reconnection_2);
                        bool _S1991 = last_b_2 == 1U;
                        if(_S1991)
                        {
                            float3  _S1992 = refractedHalf(_S1979, reconnection_2, (&surface_11)->smooth_n, _S1728.x, _S1728.y);
                            throughput_10 = _S1992;
                        }
                        else
                        {
                            throughput_10 = _S1990;
                        }
                        Facets _S1993 = facets_8;
                        float3  _S1994 = facets_8.coat_h;
                        bool _S1995 = (dot_0(_S1994, _S1994)) > 0.0f;
                        float3  _S1996 = _slang_select(_S1995, _S1990,_S1459);
                        float _S1997 = _S1728.x;
                        float _S1998 = _S1728.y;
                        Weights _S1999 = lobeWeights(_S1979, _S1980, _S1982, facets_8.h, _S1993.coat_h, throughput_10, _S1996, _S1986, _S1987, _S1988, _S1989, material_33, _S1997, _S1998);
                        switch(last_b_2)
                        {
                        case 0U:
                            {
                                float _S2000 = diffusePDF(_S1983, (F32_abs((_S1695))), material_33, _S1999);
                                float3  _S2001 = diffuseBSDF(reconnection_2, _S1982, material_33, _S1999);
                                spread_5 = _S2000;
                                throughput_11 = _S2001;
                                break;
                            }
                        case 1U:
                            {
                                float _S2002 = dot_0(reconnection_2, throughput_10);
                                float _S2003 = vndfPDF(_S1980, throughput_10, _S1982, (F32_abs((_S1695))), _S1985, _S1986, _S1999.v_dot_h);
                                float _S2004 = refractPDF(_S2002, _S2003, _S1999, _S1997, _S1998);
                                float _S2005 = maskingG1(reconnection_2, _S1982, -1.0f, _S1985, _S1986);
                                float3  _S2006 = refractBSDF(_S2005, material_33, _S1999);
                                spread_5 = _S2004;
                                throughput_11 = _S2006;
                                break;
                            }
                        case 4U:
                            {
                                float _S2007 = sheenVelvetPDF(_S1983, (F32_abs((_S1695))), _S1999);
                                float3  _S2008 = sheenVelvetBSDF(reconnection_2, _S1980, _S1990, _S1982, material_33, _S1999);
                                spread_5 = _S2007;
                                throughput_11 = _S2008;
                                break;
                            }
                        case 5U:
                            {
                                float _S2009 = coatPDF(_S1980, _S1996, _S1988, _S1999);
                                float3  _S2010 = coatBSDF(_S1999);
                                spread_5 = _S2009;
                                throughput_11 = _S2010;
                                break;
                            }
                        case 6U:
                            {
                                ToonProfile _S2011 = toonProfile(_S1980, _S1982, material_33);
                                float _S2012 = toonPDF(reconnection_2, _S1982, _S2011, _S1999);
                                float3  _S2013 = toonBSDF(reconnection_2, _S1982, _S2011, _S1999);
                                spread_5 = _S2012;
                                throughput_11 = _S2013;
                                break;
                            }
                        default:
                            {
                                float _S2014 = vndfPDF(_S1980, throughput_10, _S1982, (F32_abs((_S1695))), _S1985, _S1986, _S1999.v_dot_h);
                                float _S2015 = reflectPDF(_S2014, _S1999);
                                float _S2016 = maskingG1(reconnection_2, _S1982, 1.0f, _S1985, _S1986);
                                float3  _S2017 = reflectBSDF(_S2016, _S1999);
                                spread_5 = _S2015;
                                throughput_11 = _S2017;
                                break;
                            }
                        }
                        bool _S2018 = spread_5 > 0.0f;
                        if(_S2018)
                        {
                            if(_S1731)
                            {
                                float3  lobe_throughput_0 = throughput_11 * make_float3 (sky_pdf_4);
                                chain_throughput_3 = lobe_throughput_0;
                            }
                            else
                            {
                                chain_throughput_3 = throughput_11;
                            }
                            SampleBSDF _S2019 = SampleBSDF_x24init_0(reconnection_2, chain_throughput_3, (&surface_11)->random_state, _S1991, last_b_2, spread_5);
                            lobe_6 = _S2019;
                        }
                    }
                }
            }
            bool _S2020 = last_b_2 == 0U;
            if(_S2020)
            {
                _S1906 = true;
            }
            else
            {
                _S1906 = last_b_2 == 4U;
            }
            if(_S1906)
            {
                _S1907 = true;
            }
            else
            {
                _S1907 = last_b_2 == 6U;
            }
            BSDFMaterial _S2021 = material_33;
            BSDFMaterial _S2022 = material_33;
            bool _S2023 = last_b_2 == 5U;
            float _S2024 = _slang_select(_S2023, _S2022.coat_roughness,_S2021.roughness);
            bool _S2025 = !_S1721;
            if(_S2025)
            {
                last_0 = !_S1907;
            }
            else
            {
                last_0 = false;
            }
            if(last_0)
            {
                bool _S2026 = _S2024 == 0.0f;
                if(_S2026)
                {
                    _S1908 = true;
                }
                else
                {
                    bool _S2027 = last_b_2 == 1U;
                    if(_S2027)
                    {
                        _S1908 = (_S1728.x) == (_S1728.y);
                    }
                    else
                    {
                        _S1908 = false;
                    }
                }
            }
            else
            {
                _S1908 = false;
            }
            if(_S2025)
            {
                _S1909 = last_b_2 == 1U;
            }
            else
            {
                _S1909 = false;
            }
            if(_S1909)
            {
                straight_0 = (material_33.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_1)
            {
                _S1910 = _S2025;
            }
            else
            {
                _S1910 = false;
            }
            if(_S1910)
            {
                _S1911 = last_b_2 == 1U;
            }
            else
            {
                _S1911 = false;
            }
            if(_S1911)
            {
                _S1912 = (_S1728.x) == (_S1728.y);
            }
            else
            {
                _S1912 = false;
            }
            if(_S1735)
            {
                _S1913 = !straight_0;
            }
            else
            {
                _S1913 = false;
            }
            if(_S1913)
            {
                _S1914 = true;
            }
            else
            {
                if(_S2025)
                {
                    uint _S2028 = droppedLobes(_S1719, material_33);
                    _S1914 = ((_S2028 >> last_b_2) & 1U) == 1U;
                }
                else
                {
                    _S1914 = false;
                }
            }
            if(_S1914)
            {
                if(replay_1)
                {
                    return _S1460;
                }
                b_9 = b_8;
                path_done_0 = true;
                layered_0 = layered_1;
                viewed_0 = _S1912;
                last_b_0 = last_b_1;
                width_3 = width_9;
                layer_1 = layer_2;
                passed_0 = passed_1;
                throughput_3 = throughput_7;
                min_pdf_2 = min_pdf_4;
                diffused_2 = diffused_1;
                counts_7 = counts_9;
                density_11 = density_14;
                is_inside_8 = is_inside_7;
                chain_throughput_3 = chain_throughput_2;
                reconnection_2 = throughput_9;
                sky_pdf_1 = sky_pdf_3;
                spread_1 = spread_4;
                passes_2 = passes_1;
                uint _S1961 = b_9 + 1U;
                raster_1 = _S1648;
                b_5 = _S1961;
                diffused_0 = diffused_2;
                is_inside_5 = is_inside_8;
                chain_throughput_1 = chain_throughput_3;
                reconnection_0 = reconnection_2;
                passes_0 = passes_2;
                continue;
            }
            BSDFMaterial _S2029 = material_33;
            bool _S2030 = isTranslucent_0(&_S2029);
            if(_S2030)
            {
                _S1915 = _S2020;
            }
            else
            {
                _S1915 = false;
            }
            if(_S1915)
            {
                _S1916 = (dot_0(reconnection_2, (&surface_11)->geometry_n)) < 0.0f;
            }
            else
            {
                _S1916 = false;
            }
            bool _S2031 = ((&lobe_6)->pdf) > 0.0f;
            if(_S2031)
            {
                if(_S1907)
                {
                    _S1917 = true;
                }
                else
                {
                    _S1917 = ((&lobe_6)->pdf * (&prev_1)->cos / ((&hit_3)->distance * (&hit_3)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S1917 = false;
            }
            bool _S2032 = ((&lobe_6)->pdf) > 0.0f;
            if(_S2032)
            {
                if(_S1907)
                {
                    _S1918 = true;
                }
                else
                {
                    _S1918 = _S2024 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1918 = false;
            }
            bool _S2033 = _S1464 == 1U;
            if(_S2033)
            {
                _S1919 = true;
            }
            else
            {
                _S1919 = _S1464 == 2U;
            }
            bool _S2034 = environmentMapped_0();
            if(nee_3)
            {
                _S1920 = !_S1908;
            }
            else
            {
                _S1920 = false;
            }
            if(_S1920)
            {
                collides_1 = !wrong_side_0;
            }
            else
            {
                collides_1 = false;
            }
            if(collides_1)
            {
                _S1921 = ((&lobe_6)->pdf) > 0.0f;
            }
            else
            {
                _S1921 = false;
            }
            if(_S1921)
            {
                if(_S1775)
                {
                    _S1922 = _S1917;
                }
                else
                {
                    _S1922 = false;
                }
                if(_S1922)
                {
                    if(_S1919)
                    {
                        _S1923 = true;
                    }
                    else
                    {
                        if(_S1783)
                        {
                            _S1923 = _S1466;
                        }
                        else
                        {
                            _S1923 = false;
                        }
                        if(_S1923)
                        {
                            _S1924 = _S2034;
                        }
                        else
                        {
                            _S1924 = false;
                        }
                        _S1923 = _S1924;
                    }
                }
                else
                {
                    _S1923 = false;
                }
                if(_S1923)
                {
                    _S1924 = true;
                }
                else
                {
                    bool _S2035 = !_S1775;
                    if(_S2035)
                    {
                        _S1924 = b_8 < last_b_1;
                    }
                    else
                    {
                        _S1924 = false;
                    }
                    if(_S1924)
                    {
                        bool _S2036 = !viewed_2;
                        if(_S2036)
                        {
                            diffused_2 = true;
                        }
                        else
                        {
                            if(_S1918)
                            {
                                if(_S1919)
                                {
                                    diffused_2 = true;
                                }
                                else
                                {
                                    bool _S2037 = _S1463 == 3U;
                                    if(_S2037)
                                    {
                                        diffused_2 = _S2034;
                                    }
                                    else
                                    {
                                        diffused_2 = false;
                                    }
                                }
                            }
                            else
                            {
                                diffused_2 = false;
                            }
                        }
                    }
                    else
                    {
                        diffused_2 = false;
                    }
                    _S1924 = diffused_2;
                }
                _S1922 = _S1924;
            }
            else
            {
                _S1922 = false;
            }
            float _S2038 = (&lobe_6)->pdf;
            if(_S1731)
            {
                _S1923 = _S2025;
            }
            else
            {
                _S1923 = false;
            }
            if(_S1923)
            {
                if(_S1922)
                {
                    _S1924 = true;
                }
                else
                {
                    _S1924 = _S1489 < 4.294967296e+09f;
                }
            }
            else
            {
                _S1924 = false;
            }
            if(_S1924)
            {
                if(refracted_9)
                {
                    diffused_2 = true;
                }
                else
                {
                    BSDFMaterial _S2039 = material_33;
                    bool _S2040 = isTranslucent_0(&_S2039);
                    if(_S2040)
                    {
                        diffused_2 = _S2020;
                    }
                    else
                    {
                        diffused_2 = false;
                    }
                    if(diffused_2)
                    {
                        _S1925 = (dot_0((&surface_11)->smooth_n, reconnection_2) * _S1695) < 0.0f;
                    }
                    else
                    {
                        _S1925 = false;
                    }
                    diffused_2 = _S1925;
                }
                float _S2041 = closuresDensity_0((&ray_3)->unit_direction, reconnection_2, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1717, _S1728.x, _S1728.y, diffused_2, (&surface_11)->random_state);
                spread_5 = _S2041;
            }
            else
            {
                spread_5 = _S2038;
            }
            if(nee_3)
            {
                diffused_2 = !_S1908;
            }
            else
            {
                diffused_2 = false;
            }
            if(diffused_2)
            {
                _S1925 = !wrong_side_0;
            }
            else
            {
                _S1925 = false;
            }
            if(_S1925)
            {
                float3  _S2042 = (&surface_11)->smooth_n;
                float3  _S2043 = - (&surface_11)->smooth_n;
                float3  _S2044 = _slang_select(_S1916, _S2043,_S2042);
                float3  _S2045 = (&ray_3)->origin;
                float3  _S2046 = (&surface_11)->smooth_n;
                float3  _S2047 = _slang_select(_S1725, _S1459,_S2046);
                NEEVertex _S2048 = NEEVertex_x24init_0(false, spread_5, _S2045, _S2047, (&ray_3)->origin + make_float3 ((&surface_11)->geometry_offset) * _S2044);
                nee_vertex_1 = _S2048;
            }
            else
            {
                if(_S1721)
                {
                    passes_2 = true;
                }
                else
                {
                    passes_2 = last_b_2 != 1U;
                }
                if(passes_2)
                {
                    _S1926 = true;
                }
                else
                {
                    _S1926 = (_S1728.x) != (_S1728.y);
                }
                if(_S1926)
                {
                    (&nee_vertex_1)->none = true;
                }
            }
            if(_S1775)
            {
                bool _S2049 = !_S1917;
                if(_S2049)
                {
                    return _S1460;
                }
                bool _S2050 = _S1464 != 1U;
                if(_S2050)
                {
                    passes_2 = _S1464 != 2U;
                }
                else
                {
                    passes_2 = false;
                }
                if(passes_2)
                {
                    if(_S1783)
                    {
                        path_done_0 = _S1466;
                    }
                    else
                    {
                        path_done_0 = false;
                    }
                    if(path_done_0)
                    {
                        float _S2051 = _slang_select(nee_3, spread_5,0.0f);
                        float _S2052 = escapeWeight_0(_S2051, (&r_9)->dir);
                        density_16 = _S2052;
                    }
                    else
                    {
                        density_16 = 1.0f;
                    }
                    bool _S2053 = _S1462 < _S1461;
                    if(_S2053)
                    {
                        bool _S2054 = suffixWithin(counts_9, (&r_9)->bounces, limits_2);
                        path_done_0 = !_S2054;
                    }
                    else
                    {
                        path_done_0 = false;
                    }
                    if(path_done_0)
                    {
                        return _S1460;
                    }
                    bool _S2055 = blurs(_S1489, (F32_min((min_pdf_4), (spread_5))));
                    if(_S2053)
                    {
                        if(_S2055)
                        {
                            path_done_0 = true;
                        }
                        else
                        {
                            uint _S2056 = extractBits_0((&r_9)->bounces, 31U, 1U);
                            path_done_0 = _S2056 == 1U;
                        }
                    }
                    else
                    {
                        path_done_0 = false;
                    }
                    if(path_done_0)
                    {
                        return _S1460;
                    }
                    return Shift_x24init_0(throughput_7 * ((&lobe_6)->throughput * make_float3 ((&lobe_6)->pdf)) * (&r_9)->radiance * make_float3 (density_16) / make_float3 ((&r_9)->jac), density_14 * (&lobe_6)->pdf / (&r_9)->jac);
                }
                float3  _S2057 = throughput_7 * make_float3 ((&lobe_6)->pdf);
                float _S2058 = density_14 * (&lobe_6)->pdf;
                throughput_10 = _S2057;
                density_16 = _S2058;
            }
            else
            {
                throughput_10 = throughput_7;
                density_16 = density_14;
            }
            uint _S2059 = (fcptLayers((hit_3)));
            bool _S2060 = _S2059 > 1U;
            if(_S2060)
            {
                passes_2 = (last_b_2 == 1U) != passed_1;
            }
            else
            {
                passes_2 = false;
            }
            if(viewed_2)
            {
                _S1926 = passes_2;
            }
            else
            {
                _S1926 = false;
            }
            if(_S1926)
            {
                return _S1460;
            }
            if(replay_1)
            {
                _S1927 = b_8 <= _S1470;
            }
            else
            {
                _S1927 = false;
            }
            if(_S1927)
            {
                _S1928 = _S1694;
            }
            else
            {
                _S1928 = false;
            }
            if(_S1928)
            {
                _S1929 = _S1917;
            }
            else
            {
                _S1929 = false;
            }
            if(_S1929)
            {
                _S1930 = true;
            }
            else
            {
                if(viewed_2)
                {
                    _S1930 = !_S1918;
                }
                else
                {
                    _S1930 = false;
                }
            }
            if(_S1930)
            {
                return _S1460;
            }
            if(viewed_2)
            {
                float3  _S2061 = throughput_10 * ((&lobe_6)->throughput * make_float3 ((&lobe_6)->pdf));
                float _S2062 = (&lobe_6)->pdf;
                throughput_11 = _S2061;
                density_17 = _S2062;
            }
            else
            {
                float3  _S2063 = throughput_10 * max_0((&lobe_6)->throughput, _S1459);
                throughput_11 = _S2063;
                density_17 = density_16;
            }
            if(_S1747)
            {
                _S1931 = !_S1762;
            }
            else
            {
                _S1931 = false;
            }
            bool _S2064;
            if(_S1931)
            {
                _S2064 = _S1694;
            }
            else
            {
                _S2064 = false;
            }
            bool _S2065;
            if(_S2064)
            {
                _S2065 = _S1917;
            }
            else
            {
                _S2065 = false;
            }
            if(_S2065)
            {
                chain_1 = here_0;
                uint _S2066 = insertBits_0((&chain_1)->path, last_b_2, 18U, 3U);
                uint _S2067 = _slang_select(nee_3, 1U,0U);
                uint _S2068 = insertBits_0(_S2066, _S2067, 21U, 1U);
                (&chain_1)->path = _S2068;
                float _S2069 = (&chain_1)->jac * (&lobe_6)->pdf;
                (&chain_1)->jac = _S2069;
                (&chain_1)->dir = reconnection_2;
                uint _S2070 = counts_9 & 3749574623U;
                (&chain_1)->bounces = _S2070;
                chain_throughput_3 = throughput_11;
            }
            else
            {
                chain_throughput_3 = chain_throughput_2;
            }
            Vertex _S2071 = Vertex_x24init_0(_S1918, last_b_2, (&lobe_6)->pdf, (F32_abs((dot_0((&surface_11)->geometry_n, reconnection_2)))), is_inside_7);
            prev_1 = _S2071;
            bool _S2072 = !_S1908;
            bool _S2073;
            if(_S2072)
            {
                _S2073 = !straight_0;
            }
            else
            {
                _S2073 = false;
            }
            bool _S2074;
            if(_S2073)
            {
                _S2074 = !passes_2;
            }
            else
            {
                _S2074 = false;
            }
            if(_S2074)
            {
                float _S2075 = (F32_min((min_pdf_4), (spread_5)));
                min_pdf_5 = _S2075;
            }
            else
            {
                min_pdf_5 = min_pdf_4;
            }
            bool _S2076 = !straight_0;
            bool _S2077;
            if(_S2076)
            {
                _S2077 = !passes_2;
            }
            else
            {
                _S2077 = false;
            }
            if(_S2077)
            {
                uint _S2078 = bounceKind(last_b_2, _S1916);
                uint _S2079 = taken(counts_9, _S2078);
                counts_10 = _S2079;
                diffused_3 = _S1907;
            }
            else
            {
                counts_10 = counts_9;
                diffused_3 = diffused_1;
            }
            bool _S2080 = last_b_2 == 1U;
            bool _S2081;
            if(_S2080)
            {
                _S2081 = (_S1728.x) == (_S1728.y);
            }
            else
            {
                _S2081 = false;
            }
            float sky_pdf_5 = _slang_select(_S2081, sky_pdf_3,spread_5);
            float _S2082 = _slang_select(_S1721, 0.0f,sky_pdf_5);
            float _S2083 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_6)->pdf))))), (3.14159274101257324f)));
            float _S2084 = _slang_select(_S2072, _S2083,0.0f);
            float _S2085 = spread_4 + _S2084;
            bool _S2086;
            if(refracted_9)
            {
                _S2086 = !_S1916;
            }
            else
            {
                _S2086 = false;
            }
            if(_S2086)
            {
                bool _S2087 = !is_inside_7;
                is_inside_8 = _S2087;
            }
            else
            {
                is_inside_8 = is_inside_7;
            }
            FKSurface _S2088 = surface_11;
            bool _S2089 = boundsVolume_0(&_S2088);
            bool _S2090;
            if(_S2089)
            {
                _S2090 = !passes_2;
            }
            else
            {
                _S2090 = false;
            }
            if(_S2090)
            {
                FKSurface faced_2 = surface_11;
                float3  _S2091 = (&surface_11)->geometry_n;
                float3  _S2092 = - (&surface_11)->geometry_n;
                float3  _S2093 = _slang_select(turned_1, _S2092,_S2091);
                (&faced_2)->geometry_n = _S2093;
                FKMedium _S2094 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S2095 = (fcptOutsideMedium((hit_3)));
                FKSurface _S2096 = faced_2;
                FKMedium _S2097 = _S2094;
                FKMedium _S2098 = _S2095;
                MediumSides _S2099 = mediumSides_0(&_S2096, &_S2097, filling_2, (&ray_3)->unit_direction, &_S2098);
                bool _S2100 = ((dot_0(reconnection_2, (&surface_11)->geometry_n)) > 0.0f) == ((dot_0((&surface_11)->geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S2101 = _slang_select(_S2100, _S2099.front.scatter,_S2099.behind.scatter);
                scatter_in_0 = _S2101;
                float3  _S2102 = scatter_in_0;
                float _S2103 = upsample(scatter_in_0, wavelength_15);
                float3  _S2104 = make_float3 (_S2103);
                float3  _S2105 = _slang_select(_S1770, _S2104,_S2102);
                scatter_in_0 = _S2105;
                float3  _S2106 = _slang_select(_S2100, _S2099.front.extinction,_S2099.behind.extinction);
                extinction_in_0 = _S2106;
                float3  _S2107 = extinction_in_0;
                float _S2108 = upsample(extinction_in_0, wavelength_15);
                float3  _S2109 = make_float3 (_S2108);
                float3  _S2110 = _slang_select(_S1770, _S2109,_S2107);
                extinction_in_0 = _S2110;
                float _S2111 = _slang_select(_S2100, _S2099.front.g,_S2099.behind.g);
                g_in_0 = _S2111;
                uint _S2112 = _S2099.fillings.x;
                uint _S2113 = _S2099.fillings.y;
                uint _S2114 = _slang_select(_S2100, _S2113,_S2112);
                bool _S2115 = (fcptVaryingUsed());
                uint _S2116 = _slang_select(_S2115, _S2114,4294967295U);
                filling_2 = _S2116;
            }
            (&ray_3)->unit_direction = reconnection_2;
            bool _S2117 = !passes_2;
            if(_S2117)
            {
                float _S2118 = (&surface_11)->geometry_offset;
                float _S2119 = _slang_select(straight_0, 0.0f,_S2118);
                float3  _S2120 = (&surface_11)->smooth_n;
                float3  _S2121 = - (&surface_11)->smooth_n;
                bool _S2122 = is_inside_8 != _S1916;
                float3  _S2123 = _slang_select(_S2122, _S2121,_S2120);
                float3  _S2124 = (&ray_3)->origin + make_float3 (_S2119) * _S2123;
                (&ray_3)->origin = _S2124;
            }
            throughput_10 = throughput_11;
            density_16 = density_17;
            viewed_2 = _S1912;
            reconnection_2 = throughput_9;
            sky_pdf_4 = _S2082;
            spread_5 = _S2085;
        }
        else
        {
            (&prev_1)->rough = false;
            (&prev_1)->pdf = 0.0f;
            straight_0 = false;
            passes_2 = passes_1;
            counts_10 = counts_9;
            throughput_10 = throughput_7;
            chain_throughput_3 = chain_throughput_2;
            density_16 = density_14;
            viewed_2 = viewed_1;
            reconnection_2 = reconnection_1;
            is_inside_8 = is_inside_7;
            diffused_3 = diffused_1;
            min_pdf_5 = min_pdf_4;
            sky_pdf_4 = 0.0f;
            spread_5 = spread_4;
        }
        bool _S2125 = !scatter_2;
        if(_S2125)
        {
            _S1822 = true;
        }
        else
        {
            _S1822 = straight_0;
        }
        if(_S1822)
        {
            refracted_9 = true;
        }
        else
        {
            refracted_9 = passes_2;
        }
        if(refracted_9)
        {
            _S1823 = last_b_1 < 30U;
        }
        else
        {
            _S1823 = false;
        }
        if(_S1823)
        {
            uint last_b_3 = last_b_1 + 1U;
            last_b_2 = last_b_3;
        }
        else
        {
            last_b_2 = last_b_1;
        }
        if(_S2125)
        {
            _S1906 = true;
        }
        else
        {
            _S1906 = straight_0;
        }
        uint counts_11;
        if(_S1906)
        {
            uint _S2126 = counted(counts_10, 24U);
            counts_11 = _S2126;
        }
        else
        {
            counts_11 = counts_10;
        }
        if(layered_1)
        {
            wrong_side_0 = true;
        }
        else
        {
            wrong_side_0 = passes_2;
        }
        bool _S2127 = b_8 >= last_b_2;
        if(_S2127)
        {
            if(nee_3)
            {
                _S1907 = true;
            }
            else
            {
                _S1907 = _S2125;
            }
        }
        else
        {
            _S1907 = false;
        }
        if(_S1735)
        {
            bool _S2128 = !_S1737;
            last_0 = _S2128;
        }
        else
        {
            last_0 = _S1907;
        }
        if(replay_1)
        {
            _S1908 = last_0;
        }
        else
        {
            _S1908 = false;
        }
        if(_S1908)
        {
            return _S1460;
        }
        if(_S1747)
        {
            if(collides_0)
            {
                float3  _S2129 = pathColor(throughput_10 * emission_1, spectral_weight_1, wavelength_15);
                Reservoir candidate_7 = chain_1;
                uint _S2130 = extractBits_0((&chain_1)->path, 10U, 2U);
                bool _S2131 = _S2130 == 1U;
                if(_S2131)
                {
                    float3  _S2132 = safeDivide(_S2129, chain_throughput_3);
                    (&candidate_7)->radiance = _S2132;
                }
                Reservoir _S2133 = withEnd(candidate_7, 2U, b_8, _S2129, counts_11);
                offer(sel_4, _S2133, _S2129 * make_float3 (scale_5) / make_float3 (density_16));
            }
            if(collides_0)
            {
                _S1909 = true;
            }
            else
            {
                _S1909 = scatter_2;
            }
            if(_S1909)
            {
                float _S2134 = survivalProbability(abs_0(throughput_10), density_16);
                density_17 = _S2134;
            }
            else
            {
                density_17 = 1.0f;
            }
            if(last_0)
            {
                _S1910 = true;
            }
            else
            {
                bool _S2135 = density_17 < 1.0f;
                if(_S2135)
                {
                    uint _S2136 = noiseAddress((&r_9)->seed, b_8);
                    Random _S2137 = draw(_S2136, 8U);
                    _S1910 = density_17 < (_S2137.value);
                }
                else
                {
                    _S1910 = false;
                }
            }
            if(_S1910)
            {
                b_9 = b_8;
                path_done_0 = true;
                layered_0 = wrong_side_0;
                viewed_0 = viewed_2;
                last_b_0 = last_b_2;
                width_3 = width_9;
                layer_1 = layer_2;
                passed_0 = passed_1;
                throughput_3 = throughput_10;
                min_pdf_2 = min_pdf_5;
                diffused_2 = diffused_3;
                counts_7 = counts_11;
                density_11 = density_16;
                sky_pdf_1 = sky_pdf_4;
                spread_1 = spread_5;
                uint _S1961 = b_9 + 1U;
                raster_1 = _S1648;
                b_5 = _S1961;
                diffused_0 = diffused_2;
                is_inside_5 = is_inside_8;
                chain_throughput_1 = chain_throughput_3;
                reconnection_0 = reconnection_2;
                passes_0 = passes_2;
                continue;
            }
            float _S2138 = density_16 * density_17;
            density_17 = _S2138;
        }
        else
        {
            density_17 = density_16;
        }
        uint _S2139 = layer_2 ^ 1U;
        uint _S2140 = _slang_select(passes_2, _S2139,0U);
        if(passes_2)
        {
            (&prev_1)->rough = false;
            (&hit_3)->distance = 0.0f;
            b_9 = b_8;
            path_done_0 = path_done_1;
            layered_0 = wrong_side_0;
            viewed_0 = viewed_2;
            last_b_0 = last_b_2;
            width_3 = width_9;
            layer_1 = _S2140;
            passed_0 = passes_2;
            throughput_3 = throughput_10;
            min_pdf_2 = min_pdf_5;
            diffused_2 = diffused_3;
            counts_7 = counts_11;
            density_11 = density_17;
            sky_pdf_1 = sky_pdf_4;
            spread_1 = spread_5;
            passes_2 = false;
            uint _S1961 = b_9 + 1U;
            raster_1 = _S1648;
            b_5 = _S1961;
            diffused_0 = diffused_2;
            is_inside_5 = is_inside_8;
            chain_throughput_1 = chain_throughput_3;
            reconnection_0 = reconnection_2;
            passes_0 = passes_2;
            continue;
        }
        if(straight_0)
        {
            _S1909 = true;
        }
        else
        {
            _S1909 = _S1721;
        }
        if(_S1909)
        {
            _S1910 = true;
        }
        else
        {
            _S1910 = collides_0;
        }
        bool _S2141 = !_S1910;
        if(_S2141)
        {
            hit_3 = _S1793;
        }
        FKRay _S2142 = ray_3;
        float _S2143 = distance_3(reconnection_2, (&ray_3)->origin) * 1.0010000467300415f;
        if(replay_1)
        {
            _S1911 = _S1776;
        }
        else
        {
            _S1911 = false;
        }
        if(_S1911)
        {
            _S1912 = _S1463 == 1U;
        }
        else
        {
            _S1912 = false;
        }
        float _S2144 = _slang_select(_S1912, _S2143,4.294967296e+09f);
        FKHit _S2145 = (fcptTraverseInstanceBVH((_S2142), (_S1662), (_S2144), (!_S1721), (hit_3), (viewed_2)));
        hit_3 = _S2145;
        if(replay_1)
        {
            _S1913 = _S1776;
        }
        else
        {
            _S1913 = false;
        }
        if(_S1913)
        {
            _S1914 = _S1463 == 1U;
        }
        else
        {
            _S1914 = false;
        }
        if(_S1914)
        {
            _S1915 = ((&hit_3)->instance_index) == (_S1471.instance_index);
        }
        else
        {
            _S1915 = false;
        }
        if(_S1915)
        {
            _S1916 = ((&hit_3)->triangle_index) == (_S1471.triangle_index);
        }
        else
        {
            _S1916 = false;
        }
        if(_S1916)
        {
            (&hit_3)->uv = _S1471.uv;
            float _S2146 = distance_3(reconnection_2, (&ray_3)->origin);
            (&hit_3)->distance = _S2146;
        }
        if(replay_1)
        {
            _S1917 = _S1776;
        }
        else
        {
            _S1917 = false;
        }
        if(_S1917)
        {
            _S1918 = _S1463 == 3U;
        }
        else
        {
            _S1918 = false;
        }
        if(_S1918)
        {
            _S1919 = ((&hit_3)->instance_index) != 4294967295U;
        }
        else
        {
            _S1919 = false;
        }
        if(_S1919)
        {
            return _S1460;
        }
        Reservoir _S2147 = r_9;
        Reservoir _S2148 = chain_1;
        uint _S2149 = filling_2;
        for(;;)
        {
            bool _S2150 = (fcptVaryingUsed());
            if(_S2150)
            {
                _S1920 = _S2149 != 4294967295U;
            }
            else
            {
                _S1920 = false;
            }
            if(_S1920)
            {
                float _S2151 = (fcptMajorant((_S2149)));
                bool _S2152 = _S2151 > 0.0f;
                collides_1 = _S2152;
            }
            else
            {
                bool _S2153 = any_0(scatter_in_0 > make_float3 (0.0f));
                collides_1 = _S2153;
            }
            if(replay_1)
            {
                _S1921 = _S1776;
            }
            else
            {
                _S1921 = false;
            }
            if(_S1921)
            {
                _S1922 = _S1463 == 1U;
            }
            else
            {
                _S1922 = false;
            }
            if(_S1922)
            {
                _S1923 = collides_1;
            }
            else
            {
                _S1923 = false;
            }
            if(_S1923)
            {
                ended_0 = _S1460;
                diffused_2 = diffused_3;
                min_pdf_3 = min_pdf_5;
                counts_8 = counts_11;
                sky_pdf_2 = sky_pdf_4;
                spread_2 = spread_5;
                width_4 = width_9;
                density_12 = density_17;
                throughput_9 = throughput_10;
                b_9 = b_8;
                _S1924 = true;
                break;
            }
            bool _S2154 = (&prev_1)->rough;
            if(_S2154)
            {
                _S1924 = !collides_1;
            }
            else
            {
                _S1924 = false;
            }
            (&prev_1)->rough = _S1924;
            uint _S2155 = b_8 + 320U;
            bool _S2156 = b_8 == 4294967295U;
            uint _S2157 = _slang_select(_S2156, 384U,_S2155);
            uint _S2158 = stream(_S2147.seed, _S2157);
            uint tracking_1 = _S2158;
            weight_2 = _S1477;
            glowed_0 = _S1459;
            b_9 = b_8;
            throughput_11 = throughput_10;
            density_12 = density_17;
            counts_8 = counts_11;
            spread_2 = spread_5;
            width_4 = width_9;
            min_pdf_3 = min_pdf_5;
            diffused_2 = diffused_3;
            sky_pdf_2 = sky_pdf_4;
            for(;;)
            {
                if(((&hit_3)->instance_index) != 4294967295U)
                {
                }
                else
                {
                    _S1458 = int(2);
                    break;
                }
                float _S2159 = (&hit_3)->distance;
                if(_S1920)
                {
                    float3  _S2160 = (&ray_3)->origin;
                    float3  _S2161 = (&ray_3)->unit_direction;
                    float _S2162 = (&hit_3)->distance;
                    bool _S2163 = b_9 == 4294967295U;
                    uint _S2164 = _slang_select(_S2163, 0U,b_9);
                    uint _S2165 = (&prev_1)->lobe;
                    uint _S2166 = _slang_select(_S2163, 3U,_S2165);
                    float _S2167 = (fcptTrackMedium((_S2149), (_S2160), (_S2161), (_S2162), (&tracking_1), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S2164), (_S2166), (_S2163)));
                    spread_3 = _S2167;
                }
                else
                {
                    if(collides_1)
                    {
                        uint _S2168 = noiseAddress(_S2147.seed, b_9);
                        Random _S2169 = draw(_S2168, 10U);
                        float _S2170 = 3.0f * _S2169.value;
                        uint _S2171 = (U32_min((uint(_S2170)), (2U)));
                        float _S2172 = - (F32_log((1.0f - (_S2170 - float(_S2171))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S2171);
                        spread_3 = _S2172;
                    }
                    else
                    {
                        spread_3 = _S2159;
                    }
                }
                bool _S2173 = !(spread_3 < ((&hit_3)->distance));
                if(_S2173)
                {
                    _S1458 = int(2);
                    break;
                }
                fcptScattered((scatter_in_0), (extinction_in_0));
                if(_S1920)
                {
                    _S1925 = _S1747;
                }
                else
                {
                    _S1925 = false;
                }
                if(_S1925)
                {
                    _S1926 = (b_9 + 1U) <= last_b_2;
                }
                else
                {
                    _S1926 = false;
                }
                if(_S1926)
                {
                    float3  _S2174 = pathColor(throughput_11 * glowed_0, spectral_weight_1, wavelength_15);
                    float3  _S2175 = _S2174 / make_float3 (density_12);
                    float3  _S2176 = sel_4->glow + _S2175;
                    sel_4->glow = _S2176;
                }
                else
                {
                }
                glowed_0 = _S1459;
                uint b_10 = b_9 + 1U;
                bool _S2177 = b_10 > last_b_2;
                if(_S2177)
                {
                    _S1927 = true;
                }
                else
                {
                    bool _S2178 = withinLimits(counts_8, limits_2);
                    _S1927 = !_S2178;
                }
                if(_S1927)
                {
                    _S1458 = int(1);
                    ended_0 = _S1460;
                    spread_3 = spread_2;
                    width_5 = width_4;
                    throughput_9 = throughput_11;
                    b_6 = b_10;
                    break;
                }
                float3  _S2179 = (&ray_3)->origin + make_float3 (spread_3) * (&ray_3)->unit_direction;
                (&ray_3)->origin = _S2179;
                bool _S2180 = !_S1920;
                if(_S2180)
                {
                    float3  _S2181 = flightWeight_0(scatter_in_0, extinction_in_0, spread_3, true);
                    float3  _S2182 = throughput_11 * _S2181;
                    throughput_9 = _S2182;
                }
                else
                {
                    if(_S1770)
                    {
                        float _S2183 = upsample(weight_2, wavelength_15);
                        float3  _S2184 = throughput_11 * make_float3 (_S2183);
                        throughput_9 = _S2184;
                    }
                    else
                    {
                        float3  _S2185 = throughput_11 * weight_2;
                        throughput_9 = _S2185;
                    }
                }
                uint _S2186 = stream(_S2147.seed, b_10 + 320U);
                tracking_1 = _S2186;
                weight_2 = _S1477;
                float width_12 = width_4 + spread_2 * spread_3;
                float _S2187 = spread_2 + 3.14159274101257324f;
                if(_S1747)
                {
                    _S1928 = true;
                }
                else
                {
                    bool _S2188 = b_10 == _S1470;
                    if(_S2188)
                    {
                        _S1928 = _S2180;
                    }
                    else
                    {
                        _S1928 = false;
                    }
                }
                float3  f_15;
                if(_S1928)
                {
                    float3  _S2189 = (&ray_3)->origin;
                    float3  _S2190 = (&ray_3)->unit_direction;
                    float3  _S2191 = (&ray_3)->unit_direction;
                    uint _S2192 = noiseAddress(_S2147.seed, b_10);
                    float3  _S2193 = extinction_in_0;
                    float3  _S2194 = extinction_in_0;
                    uint2  _S2195 = make_uint2 (_S2149);
                    float3  _S2196 = (&ray_3)->unit_direction;
                    uint _S2197 = arrivalLobe_0(b_10, (&prev_1)->lobe);
                    FKHit _S2198 = _S1793;
                    ShadowContext _S2199 = ShadowContext_x24init_0(_S2193, _S2194, _S2195, _S2196, b_10, _S2197, false, spread_3, width_12, &_S2198, false);
                    ShadowContext _S2200 = _S2199;
                    TreeSample _S2201 = sampleLightTree_0(_S2189, _S2190, _S2191, 0.0f, true, _S2192, &_S2200);
                    float _S2202 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S2201.dir));
                    bool _S2203 = b_10 < last_b_2;
                    if(_S2203)
                    {
                        _S1929 = (_S2201.density) > 0.0f;
                    }
                    else
                    {
                        _S1929 = false;
                    }
                    float _S2204 = _slang_select(_S1929, _S2202,0.0f);
                    float3  _S2205 = throughput_9 * _S2201.radiance;
                    float _S2206 = powerHeuristic(_S2201.density, _S2204);
                    float3  _S2207 = pathColor(_S2205 * make_float3 (_S2202 * _S2206), spectral_weight_1, wavelength_15);
                    f_15 = _S2207;
                }
                else
                {
                    f_15 = _S1459;
                }
                if(replay_1)
                {
                    _S1929 = b_10 == _S1470;
                }
                else
                {
                    _S1929 = false;
                }
                if(_S1929)
                {
                    bool _S2208 = _S1463 == 2U;
                    if(_S2208)
                    {
                        float _S2209 = resamplingTarget(f_15);
                        _S1930 = _S2209 > 0.0f;
                    }
                    else
                    {
                        _S1930 = false;
                    }
                    if(_S1930)
                    {
                        Shift _S2210 = Shift_x24init_0(f_15, 1.0f);
                        _S1458 = int(1);
                        ended_0 = _S2210;
                        spread_3 = _S2187;
                        width_5 = width_12;
                        b_6 = b_10;
                        break;
                    }
                    _S1458 = int(1);
                    ended_0 = _S1460;
                    spread_3 = _S2187;
                    width_5 = width_12;
                    b_6 = b_10;
                    break;
                }
                if(replay_1)
                {
                    _S1930 = b_10 >= last_b_2;
                }
                else
                {
                    _S1930 = false;
                }
                if(_S1930)
                {
                    _S1458 = int(1);
                    ended_0 = _S1460;
                    spread_3 = _S2187;
                    width_5 = width_12;
                    b_6 = b_10;
                    break;
                }
                if(_S1747)
                {
                    Reservoir candidate_8 = _S2148;
                    uint _S2211 = extractBits_0(_S2148.path, 24U, 8U);
                    uint _S2212 = insertBits_0(0U, _S2211, 24U, 8U);
                    uint _S2213 = extractBits_0(_S2148.path, 10U, 2U);
                    bool _S2214 = _S2213 == 1U;
                    if(_S2214)
                    {
                        float3  _S2215 = safeDivide(f_15, chain_throughput_3);
                        (&candidate_8)->radiance = _S2215;
                        bool _S2216 = blurs(_S1489, min_pdf_3);
                        uint _S2217 = suffixBounces(counts_8, _S2148.bounces, false, _S2216);
                        (&candidate_8)->bounces = _S2217;
                    }
                    else
                    {
                        uint _S2218 = insertBits_0(_S2212, b_10 + 1U, 5U, 5U);
                        uint _S2219 = insertBits_0(_S2218, 2U, 10U, 2U);
                        (&candidate_8)->path = _S2219;
                    }
                    Reservoir _S2220 = withEnd(candidate_8, 0U, b_10, f_15, counts_8);
                    offer(sel_4, _S2220, f_15 * make_float3 (scale_5) / make_float3 (density_12));
                    float _S2221 = survivalProbability(abs_0(throughput_9), density_12);
                    bool _S2222 = b_10 >= last_b_2;
                    if(_S2222)
                    {
                        _S1931 = true;
                    }
                    else
                    {
                        bool _S2223 = _S2221 < 1.0f;
                        if(_S2223)
                        {
                            uint _S2224 = noiseAddress(_S2147.seed, b_10);
                            Random _S2225 = draw(_S2224, 8U);
                            _S1931 = _S2221 < (_S2225.value);
                        }
                        else
                        {
                            _S1931 = false;
                        }
                    }
                    if(_S1931)
                    {
                        _S1458 = int(1);
                        ended_0 = _S1460;
                        spread_3 = _S2187;
                        width_5 = width_12;
                        b_6 = b_10;
                        break;
                    }
                    float _S2226 = density_12 * _S2221;
                    density_12 = _S2226;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S2227 = noiseAddress(_S2147.seed, b_10);
                float3  _S2228 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S2227, &phase_pdf_1);
                (&ray_3)->unit_direction = _S2228;
                uint _S2229 = taken(counts_8, 18U);
                float _S2230 = (F32_min((min_pdf_3), (phase_pdf_1)));
                NEEVertex _S2231 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_3)->origin, _S1459, (&ray_3)->origin);
                nee_vertex_1 = _S2231;
                Vertex _S2232 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_8);
                prev_1 = _S2232;
                float _S2233 = (&prev_1)->pdf;
                FKRay _S2234 = ray_3;
                FKHit _S2235 = (fcptTraverseInstanceBVH((_S2234), (true), (4.294967296e+09f), (false), (_S1793), (false)));
                hit_3 = _S2235;
                b_9 = b_10;
                throughput_11 = throughput_9;
                counts_8 = _S2229;
                spread_2 = _S2187;
                width_4 = width_12;
                min_pdf_3 = _S2230;
                diffused_2 = false;
                sky_pdf_2 = _S2233;
            }
            if(_S1458 != int(2))
            {
                spread_2 = spread_3;
                width_4 = width_5;
                b_9 = b_6;
                _S1924 = true;
                break;
            }
            ended_0 = _S1460;
            throughput_9 = throughput_11;
            _S1924 = false;
            break;
        }
        if(_S1924)
        {
            if(replay_1)
            {
                return ended_0;
            }
            path_done_0 = true;
            layered_0 = wrong_side_0;
            viewed_0 = viewed_2;
            last_b_0 = last_b_2;
            width_3 = width_4;
            layer_1 = _S2140;
            passed_0 = passes_2;
            throughput_3 = throughput_9;
            min_pdf_2 = min_pdf_3;
            counts_7 = counts_8;
            density_11 = density_12;
            sky_pdf_1 = sky_pdf_2;
            spread_1 = spread_2;
            passes_2 = false;
            uint _S1961 = b_9 + 1U;
            raster_1 = _S1648;
            b_5 = _S1961;
            diffused_0 = diffused_2;
            is_inside_5 = is_inside_8;
            chain_throughput_1 = chain_throughput_3;
            reconnection_0 = reconnection_2;
            passes_0 = passes_2;
            continue;
        }
        if(viewed_2)
        {
            _S1925 = b_9 == b_8;
        }
        else
        {
            _S1925 = false;
        }
        bool _S2236 = ((&hit_3)->instance_index) == 4294967295U;
        if(_S2236)
        {
            if(replay_1)
            {
                _S1926 = b_9 > last_b_2;
            }
            else
            {
                _S1926 = false;
            }
            if(_S1926)
            {
                _S1927 = !straight_0;
            }
            else
            {
                _S1927 = false;
            }
            if(_S1927)
            {
                return _S1460;
            }
            if(replay_1)
            {
                bool _S2237 = blurs(_S1489, min_pdf_3);
                Reservoir _S2238 = r_9;
                Reservoir _S2239 = chain_1;
                FKRay _S2240 = ray_3;
                Vertex _S2241 = prev_1;
                NEEVertex _S2242 = nee_vertex_1;
                Shift _S2243 = escape_0(&_S2238, replay_1, _S1470, _S1463, _S1461, _S1464, scale_5, strata_2, &_S2239, chain_throughput_3, b_9, &_S2240, throughput_9, density_12, &_S2241, &_S2242, sky_pdf_2, spectral_weight_1, wavelength_15, counts_8, _S2237, sel_4);
                return _S2243;
            }
            bool _S2244 = b_9 <= last_b_2;
            if(_S2244)
            {
                _S1928 = true;
            }
            else
            {
                _S1928 = straight_0;
            }
            if(_S1928)
            {
                bool _S2245 = blurs(_S1489, min_pdf_3);
                Reservoir _S2246 = r_9;
                Reservoir _S2247 = chain_1;
                FKRay _S2248 = ray_3;
                Vertex _S2249 = prev_1;
                NEEVertex _S2250 = nee_vertex_1;
                Shift _S2251 = escape_0(&_S2246, replay_1, _S1470, _S1463, _S1461, _S1464, scale_5, strata_2, &_S2247, chain_throughput_3, b_9, &_S2248, throughput_9, density_12, &_S2249, &_S2250, sky_pdf_2, spectral_weight_1, wavelength_15, counts_8, _S2245, sel_4);
            }
            path_done_0 = true;
            layered_0 = wrong_side_0;
            viewed_0 = _S1925;
            last_b_0 = last_b_2;
            width_3 = width_4;
            layer_1 = _S2140;
            passed_0 = passes_2;
            throughput_3 = throughput_9;
            min_pdf_2 = min_pdf_3;
            counts_7 = counts_8;
            density_11 = density_12;
            sky_pdf_1 = sky_pdf_2;
            spread_1 = spread_2;
            passes_2 = false;
            uint _S1961 = b_9 + 1U;
            raster_1 = _S1648;
            b_5 = _S1961;
            diffused_0 = diffused_2;
            is_inside_5 = is_inside_8;
            chain_throughput_1 = chain_throughput_3;
            reconnection_0 = reconnection_2;
            passes_0 = passes_2;
            continue;
        }
        FKHit _S2252 = hit_3;
        uint _S2253 = filling_2;
        float3  _S2254 = scatter_in_0;
        float3  _S2255 = extinction_in_0;
        float3  _S2256 = weight_2;
        float3  _S2257 = glowed_0;
        bool _S2258 = b_9 >= last_b_2;
        float3  _S2259 = _slang_select(_S2258, _S1459,_S2257);
        float3  _S2260 = (&ray_3)->origin + make_float3 (_S2252.distance) * (&ray_3)->unit_direction;
        (&ray_3)->origin = _S2260;
        bool _S2261 = (fcptVaryingUsed());
        if(_S2261)
        {
            _S1926 = _S2253 != 4294967295U;
        }
        else
        {
            _S1926 = false;
        }
        if(_S1926)
        {
            if(_S1747)
            {
                float3  _S2262 = pathColor(throughput_9 * _S2259, spectral_weight_1, wavelength_15);
                float3  _S2263 = _S2262 / make_float3 (density_12);
                float3  _S2264 = sel_4->glow + _S2263;
                sel_4->glow = _S2264;
            }
            else
            {
            }
            float3  _S2265 = throughput_9 * _S2256;
            throughput_11 = _S2265;
        }
        else
        {
            bool _S2266 = any_0(_S2255 > _S1459);
            if(_S2266)
            {
                float3  _S2267 = flightWeight_0(_S2254, _S2255, _S2252.distance, false);
                float3  _S2268 = throughput_9 * _S2267;
                throughput_11 = _S2268;
            }
            else
            {
                throughput_11 = throughput_9;
            }
        }
        float width_13 = width_4 + spread_2 * _S2252.distance;
        path_done_0 = path_done_1;
        layered_0 = wrong_side_0;
        viewed_0 = _S1925;
        last_b_0 = last_b_2;
        width_3 = width_13;
        layer_1 = _S2140;
        passed_0 = passes_2;
        throughput_3 = throughput_11;
        min_pdf_2 = min_pdf_3;
        counts_7 = counts_8;
        density_11 = density_12;
        sky_pdf_1 = sky_pdf_2;
        spread_1 = spread_2;
        passes_2 = false;
        uint _S1961 = b_9 + 1U;
        raster_1 = _S1648;
        b_5 = _S1961;
        diffused_0 = diffused_2;
        is_inside_5 = is_inside_8;
        chain_throughput_1 = chain_throughput_3;
        reconnection_0 = reconnection_2;
        passes_0 = passes_2;
    }
    return _S1460;
}

__device__ static const FixedArray<float, 4>  HAIR_TILTS_0 = { {
    -2.0f, 1.0f, 4.0f, 0.0f
} };
__device__ static const FixedArray<float, 4>  HAIR_WIDTHS_0 = { {
    1.0f, 0.5f, 2.0f, 2.0f
} };
static __device__ float3  tan_0(float3  x_23)
{
    float3  result_12;
    int i_30 = int(0);
    for(;;)
    {
        if(i_30 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_12, i_30) = (F32_tan((_slang_vector_get_element(x_23, i_30))));
        i_30 = i_30 + int(1);
    }
    return result_12;
}

static __device__ float3  acos_0(float3  x_24)
{
    float3  result_13;
    int i_31 = int(0);
    for(;;)
    {
        if(i_31 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_13, i_31) = (F32_acos((_slang_vector_get_element(x_24, i_31))));
        i_31 = i_31 + int(1);
    }
    return result_13;
}

__device__ Random normal_distribution(uint state_4)
{
    Random _S2269 = pcg(state_4);
    Random _S2270 = pcg(_S2269.state);
    float _S2271 = 6.28318548202514648f * _S2269.value;
    float _S2272 = (F32_sqrt((-2.0f * clamp_0((F32_log((_S2270.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S2270.state, _S2272 * (F32_cos((_S2271))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_5, float3  value_2)
{
    RandomSphere _S2273;
    (&_S2273)->state = state_5;
    (&_S2273)->value = value_2;
    return _S2273;
}

__device__ RandomSphere random_sphere(uint state_6)
{
    Random _S2274 = normal_distribution(state_6);
    Random _S2275 = normal_distribution(_S2274.state);
    Random _S2276 = normal_distribution(_S2275.state);
    float3  _S2277 = make_float3 (_S2274.value, _S2275.value, _S2276.value);
    float3  _S2278 = ((((_S2277)) * make_float3(rnorm3df(((_S2277)).x, ((_S2277)).y, ((_S2277)).z))));
    return RandomSphere_x24init_0(_S2276.state, _S2278);
}

__device__ float3  worldToTangent(float3  v_17, float3  n_16)
{
    float3  a_8 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S2279 = (F32_abs((dot_0(n_16, a_8)))) > 0.9999847412109375f;
    float3  a_9;
    if(_S2279)
    {
        float3  _S2280 = make_float3 (1.0f, 0.0f, 0.0f);
        a_9 = _S2280;
    }
    else
    {
        a_9 = a_8;
    }
    float3  _S2281 = cross_0(n_16, a_9);
    float3  _S2282 = ((((_S2281)) * make_float3(rnorm3df(((_S2281)).x, ((_S2281)).y, ((_S2281)).z))));
    float3  _S2283 = cross_0(n_16, _S2282);
    return make_float3 (dot_0(v_17, _S2282), dot_0(v_17, n_16), dot_0(v_17, _S2283));
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_17)
{
    float3  t_4;
    float3  _S2284 = p1_0 - p0_0;
    float3  _S2285 = p2_0 - p0_0;
    float2  _S2286 = uv1_0 - uv0_0;
    float2  _S2287 = uv2_0 - uv0_0;
    float _S2288 = _S2286.x;
    float _S2289 = _S2287.y;
    float _S2290 = _S2286.y;
    float _S2291 = _S2287.x;
    float _S2292 = _S2288 * _S2289 - _S2290 * _S2291;
    float _S2293 = 1.0f / _S2292;
    float3  t_5 = (_S2284 * make_float3 (_S2289) - _S2285 * make_float3 (_S2290)) * make_float3 (_S2293);
    float3  _S2294 = (_S2285 * make_float3 (_S2288) - _S2284 * make_float3 (_S2291)) * make_float3 (_S2293);
    for(;;)
    {
        float3  _S2295 = t_5 - n_17 * make_float3 (dot_0(n_17, t_5));
        bool _S2296 = (dot_0(_S2295, _S2295)) > 0.0f;
        if(_S2296)
        {
            float3  _S2297 = ((((_S2295)) * make_float3(rnorm3df(((_S2295)).x, ((_S2295)).y, ((_S2295)).z))));
            t_4 = _S2297;
            break;
        }
        float3  _S2298 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_17);
        float3  _S2299 = ((((_S2298)) * make_float3(rnorm3df(((_S2298)).x, ((_S2298)).y, ((_S2298)).z))));
        t_4 = _S2299;
        break;
    }
    bool _S2300 = (dot_0(cross_0(n_17, t_4), _S2294)) > 0.0f;
    if(_S2300)
    {
        float3  _S2301 = negate_0(t_4);
        t_4 = _S2301;
    }
    float3  _S2302 = cross_0(n_17, t_4);
    return makeMatrix<float, 3, 3> (t_4, _S2302, n_17);
}

__device__ float3  tangentToWorldNormalMap(float3  v_18, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_18, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_5, float3  uvw_0, float3  position_0)
{
    float3  _S2303 = t1_0 - t0_0;
    float3  _S2304 = t2_2 - t0_0;
    float3  _S2305 = t2_2 - t1_0;
    float _S2306 = (F32_min((length_0(_S2303)), ((F32_min((length_0(_S2304)), (length_0(_S2305)))))));
    float3  _S2307 = make_float3 (distance_3(position_0, t0_0), distance_3(position_0, t1_0), distance_3(position_0, t2_2));
    float3  _S2308 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S2309 = dot_0(geometry_n_5, _S2308);
    float3  _S2310 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S2311 = dot_0(geometry_n_5, _S2310);
    float3  _S2312 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S2313 = acos_0(min_1(abs_0(make_float3 (_S2309, _S2311, dot_0(geometry_n_5, _S2312))), make_float3 (1.0f)));
    float3  _S2314 = clamp_1(tan_0(_S2313), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_0(dot_0(_S2307 * _S2314, uvw_0), 0.0f, _S2306 * 0.125f);
}

__device__ bool passesLight(float transmission_2, float3  translucent_1)
{
    bool _S2315 = transmission_2 > 0.0f;
    bool _S2316;
    if(_S2315)
    {
        _S2316 = true;
    }
    else
    {
        float _S2317 = rgb_to_greyscale(translucent_1);
        _S2316 = _S2317 > 0.0f;
    }
    return _S2316;
}

__device__ Weights normalWeights(float3  in_dir_17, float3  n_18, BSDFMaterial material_34, float eta_i_14, float eta_o_13)
{
    float3  _S2318 = negate_0(in_dir_17);
    float _S2319 = sign_0(dot_0(n_18, _S2318));
    float3  _S2320 = n_18 * make_float3 (_S2319);
    CoatFrame _S2321 = coatFrame(material_34, _S2320);
    float3  _S2322 = make_float3 (0.0f);
    bool _S2323 = (material_34.coat) > 0.0f;
    float3  _S2324 = _slang_select(_S2323, _S2321.normal,_S2322);
    AnisotropicFrame _S2325 = anisotropicFrame(material_34, _S2320);
    SheenProfile _S2326 = sheenProfile(_S2318, _S2320, material_34);
    float3  _S2327 = coatSeries(_S2321, material_34);
    Weights _S2328 = lobeWeights(in_dir_17, _S2318, _S2320, _S2320, _S2324, _S2320, _S2324, _S2325, _S2326, _S2321, _S2327, material_34, eta_i_14, eta_o_13);
    return _S2328;
}

__device__ float stratifiedWavelengthU(uint pixel_2, uint n_19, float u_6)
{
    uint _S2329 = wavelengthStratum(pixel_2, n_19);
    return (float(_S2329) + u_6) / 128.0f;
}

__device__ float3  straightThrough(BSDFMaterial material_35)
{
    return make_float3 (material_35.transmission * (1.0f - material_35.metallic)) * sqrt_0(material_35.albedo);
}

__device__ float hairRow(float3  in_dir_18, float3  t_6, float3  out_dir_5, uint p_10, float w_21, float alpha_9, uint nt_0)
{
    uint _S2330 = p_10 % 4U;
    float _S2331 = w_21 * HAIR_WIDTHS_0[_S2330];
    float _S2332 = (F32_asin((clamp_0(dot_0(out_dir_5, t_6), -1.0f, 1.0f)))) - (F32_asin((clamp_0(dot_0(in_dir_18, t_6), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S2330] * alpha_9;
    return ((F32_asinh((_S2332 / _S2331))) / (F32_asinh((3.14159274101257324f / _S2331))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_19, float3  t_7, float3  out_dir_6, uint np_0)
{
    float3  _S2333 = worldToTangent(out_dir_6, t_7);
    float3  _S2334 = worldToTangent(in_dir_19, t_7);
    return (F32_frac((((F32_atan2((_S2333.z), (_S2333.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S2334.z), (1.17549435082228751e-38f - _S2334.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_20, float3  t_8, uint p_11, float row_0, float column_0, float w_22, float alpha_10, uint nt_1, uint np_1)
{
    float3  _S2335 = worldToTangent(in_dir_20, t_8);
    uint _S2336 = p_11 % 4U;
    float _S2337 = w_22 * HAIR_WIDTHS_0[_S2336];
    float _S2338 = (F32_asin((clamp_0(dot_0(in_dir_20, t_8), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S2336] * alpha_10 + _S2337 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S2337))))));
    float _S2339 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S2335.z), (1.17549435082228751e-38f - _S2335.x)));
    float _S2340 = (F32_cos((_S2338)));
    float3  _S2341 = tangentToWorld(make_float3 (_S2340 * (F32_cos((_S2339))), (F32_sin((_S2338))), _S2340 * (F32_sin((_S2339)))), t_8);
    return _S2341;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_20, BSDFMaterial material_36, float coverage_1)
{
    float3  _S2342 = make_float3 (0.0f);
    bool _S2343 = (material_36.ior) == 1.0f;
    float3  through_4;
    if(_S2343)
    {
        float3  _S2344 = straightThrough(material_36);
        through_4 = _S2344;
    }
    else
    {
        through_4 = _S2342;
    }
    CoatFrame _S2345 = coatFrame(material_36, n_20);
    bool _S2346 = (_S2345.ior) > 0.0f;
    if(_S2346)
    {
        float _S2347 = fresnel((F32_abs((dot_0(_S2345.normal, toward_1)))), 1.0f, _S2345.ior);
        float3  _S2348 = mix_0(make_float3 (1.0f), make_float3 (1.0f - _S2347) * material_36.coat_tint, material_36.coat);
        float3  through_5 = through_4 * _S2348;
        through_4 = through_5;
    }
    return through_4 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ SampleBSDF sampleClosures(float3  in_dir_21, float3  n_21, uint offset_7, uint count_8, float wavelength_18, float eta_i_15, float eta_o_14, uint random_init_1)
{
    ClosurePick_0 _S2349 = closuresPick_0(in_dir_21, n_21, offset_7, count_8, wavelength_18, 0.0f, random_init_1);
    float3  _S2350 = make_float3 (0.0f);
    SampleBSDF _S2351 = SampleBSDF_x24init_0(_S2350, _S2350, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S2351;
    bool _S2352 = !((_S2349.total_4) > 0.0f);
    if(_S2352)
    {
        return sample_1;
    }
    SampleBSDF _S2353 = sampleBSDF(in_dir_21, n_21, _S2349.material_26, eta_i_15, eta_o_14, _S2349.facets_4, random_init_1, make_float2 (0.0f));
    sample_1 = _S2353;
    float3  _S2354 = (&sample_1)->throughput * make_float3 (_S2349.total_4);
    (&sample_1)->throughput = _S2354;
    bool _S2355 = count_8 > 1U;
    bool _S2356;
    if(_S2355)
    {
        _S2356 = ((&sample_1)->pdf) > 0.0f;
    }
    else
    {
        _S2356 = false;
    }
    if(_S2356)
    {
        float density_18;
        float3  _S2357 = closuresBSDF(in_dir_21, (&sample_1)->unit_direction, n_21, offset_7, count_8, wavelength_18, 0.0f, 0U, eta_i_15, eta_o_14, (&sample_1)->refracted, random_init_1, &density_18);
        (&sample_1)->pdf = density_18;
    }
    return sample_1;
}

__device__ void offerShifted(Selection * sel_5, Reservoir r_10, Shift shifted_0, float mis_0)
{
    Reservoir candidate_9 = r_10;
    float3  _S2358 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_9)->f = _S2358;
    float _S2359 = r_10.jac * shifted_0.jac;
    (&candidate_9)->jac = _S2359;
    float2  _S2360 = sel_5->clamps;
    float2  _S2361 = _S2360 * make_float2 (mis_0);
    sel_5->clamps = _S2361;
    offer(sel_5, candidate_9, make_float3 (mis_0) * shifted_0.f * make_float3 (r_10.w));
    sel_5->clamps = _S2360;
    return;
}

__device__ float rayLight(FKLight light_5, float4  a_row_0, float4  b_row_0, FKRay ray_4, float max_len_1)
{
    float3  a_10 = float3 {a_row_0.x, a_row_0.y, a_row_0.z};
    float3  _S2362 = float3 {b_row_0.x, b_row_0.y, b_row_0.z};
    bool _S2363 = !((dot_0(a_10, a_10)) > 0.0f);
    bool _S2364;
    if(_S2363)
    {
        _S2364 = (a_row_0.w) > 0.0f;
    }
    else
    {
        _S2364 = false;
    }
    float3  a_11;
    float3  b_11;
    if(_S2364)
    {
        Matrix<float, 3, 3>  _S2365 = softDisk(light_5.position, light_5.variance, ray_4.origin);
        float3  _S2366 = _S2365.rows[int(1)] - _S2365.rows[int(0)];
        float3  _S2367 = _S2365.rows[int(2)] - _S2365.rows[int(0)];
        a_11 = _S2366;
        b_11 = _S2367;
    }
    else
    {
        a_11 = a_10;
        b_11 = _S2362;
    }
    float _S2368 = dot_0(a_11, a_11);
    bool _S2369 = !(_S2368 > 0.0f);
    if(_S2369)
    {
        FKRay _S2370 = ray_4;
        float _S2371 = raySphere_0(light_5.position, light_5.variance, &_S2370, max_len_1);
        return _S2371;
    }
    float3  _S2372 = cross_0(a_11, b_11);
    float _S2373 = dot_0(ray_4.unit_direction, _S2372);
    bool _S2374 = !(_S2373 > 0.0f);
    if(_S2374)
    {
        return 4.294967296e+09f;
    }
    float _S2375 = dot_0(light_5.position - ray_4.origin, _S2372) / _S2373;
    bool _S2376 = _S2375 > 0.0000152587890625f;
    if(_S2376)
    {
        _S2364 = _S2375 < max_len_1;
    }
    else
    {
        _S2364 = false;
    }
    bool _S2377 = !_S2364;
    if(_S2377)
    {
        return 4.294967296e+09f;
    }
    float3  _S2378 = ray_4.origin + make_float3 (_S2375) * ray_4.unit_direction - light_5.position;
    float _S2379 = dot_0(_S2378, a_11) / _S2368;
    float _S2380 = dot_0(_S2378, b_11) / dot_0(b_11, b_11);
    float2  _S2381 = make_float2 (_S2379, _S2380);
    float _S2382 = (F32_max((_S2379 * _S2379), (_S2380 * _S2380)));
    float _S2383 = dot_1(_S2381, _S2381);
    bool _S2384 = (a_row_0.w) > 0.0f;
    float _S2385 = _slang_select(_S2384, _S2383,_S2382);
    bool _S2386 = _S2385 <= 1.0f;
    float _S2387 = _slang_select(_S2386, _S2375,4.294967296e+09f);
    return _S2387;
}

__device__ float3  skyBSDF(float3  in_dir_22, float3  dir_17, FKSurface surface_12, BSDFMaterial material_37, float2  eta_4, bool is_inside_9, Facets facets_9, float pdf_7)
{
    FKSurface _S2388 = surface_12;
    BSDFMaterial _S2389 = material_37;
    Facets _S2390 = facets_9;
    FixedArray<float3 , 6>  terms_8;
    FixedArray<float, 6>  pdfs_10;
    float3  _S2391 = skyLobes_0(in_dir_22, dir_17, &_S2388, &_S2389, eta_4, is_inside_9, &_S2390, pdf_7, 0U, true, &terms_8, &pdfs_10);
    return _S2391;
}

__device__ Shift walk_regen_hook(Domain dom_5, Reservoir r_11, float scale_6, Selection * sel_6)
{
    Domain _S2392 = dom_5;
    Reservoir _S2393 = r_11;
    Shift _S2394 = walkPaths_0(&_S2392, &_S2393, false, scale_6, sel_6);
    return _S2394;
}

__device__ void restir_initial_regen_hook(uint3  global_invocation_id_1)
{
    restir_initial_regen_0(global_invocation_id_1);
    return;
}

__device__ uint noiseWhite(uint x_25, uint y_6, uint t_9, uint size_1)
{
    FixedArray<uint, 4>  ranks_0;
    uint i_32 = 0U;
    for(;;)
    {
        if(i_32 < 4U)
        {
        }
        else
        {
            break;
        }
        uint _S2395 = size_1 - 1U;
        uint _S2396 = (x_25 + size_1 / 2U) & _S2395;
        bool _S2397 = i_32 < 2U;
        uint _S2398 = _slang_select(_S2397, x_25,_S2396);
        uint l_5 = _S2398;
        uint r_12 = y_6;
        uint k_18 = 0U;
        for(;;)
        {
            if(k_18 < 4U)
            {
            }
            else
            {
                break;
            }
            uint _S2399 = hash(((r_12 ^ (t_9 << 16U)) ^ (k_18 << 28U)) ^ ((i_32 & 1U) << 31U));
            uint _S2400 = l_5 ^ (_S2399 & _S2395);
            uint k_19 = k_18 + 1U;
            l_5 = r_12;
            r_12 = _S2400;
            k_18 = k_19;
        }
        uint _S2401 = l_5 + r_12 * size_1;
        uint _S2402 = size_1 * size_1;
        bool _S2403 = _S2402 >= 65536U;
        if(_S2403)
        {
            uint _S2404 = _S2401 / (_S2402 / 65536U);
            ranks_0[i_32] = _S2404;
        }
        else
        {
            uint _S2405 = 65536U / _S2402;
            uint _S2406 = _S2401 * _S2405;
            ranks_0[i_32] = _S2406;
        }
        uint i_33 = i_32 + 1U;
        i_32 = i_33;
    }
    bool _S2407 = (ranks_0[int(0)]) == 65535U;
    bool _S2408;
    if(_S2407)
    {
        _S2408 = (ranks_0[int(1)]) == 65535U;
    }
    else
    {
        _S2408 = false;
    }
    bool _S2409 = (ranks_0[int(2)]) == 65535U;
    bool _S2410;
    if(_S2409)
    {
        _S2410 = (ranks_0[int(3)]) == 65535U;
    }
    else
    {
        _S2410 = false;
    }
    if(_S2408)
    {
        _S2408 = (ranks_0[int(3)]) != 65535U;
    }
    else
    {
        _S2408 = false;
    }
    if(_S2408)
    {
        _S2408 = true;
    }
    else
    {
        if(_S2410)
        {
            _S2408 = (ranks_0[int(1)]) != 65535U;
        }
        else
        {
            _S2408 = false;
        }
    }
    uint _S2411 = ranks_0[int(0)];
    uint _S2412 = ranks_0[int(1)];
    uint _S2413 = ranks_0[int(3)];
    uint _S2414 = _slang_select(_S2408, _S2413,_S2412);
    return _S2411 | (_S2414 << 16U);
}

__device__ uint3  noiseBlock(uint sweep_0, uint colour_0, uint block_0, uint size_2)
{
    uint _S2415 = hash(sweep_0 * 7919U + 1U);
    uint _S2416 = size_2 / 16U;
    uint _S2417 = block_0 % _S2416;
    uint _S2418 = block_0 / _S2416;
    uint _S2419 = _S2418 % _S2416;
    uint _S2420 = block_0 / (_S2416 * _S2416);
    uint3  _S2421 = make_uint3 (_S2417, _S2419, _S2420);
    uint3  _S2422 = make_uint3 (colour_0 & 1U, (colour_0 >> 1U) & 1U, colour_0 >> 2U);
    return _S2421 * make_uint3 (16U) + _S2422 * make_uint3 (8U) + make_uint3 (_S2415 & 7U, (_S2415 >> 3U) & 7U, (_S2415 >> 6U) & 7U);
}

#undef Matrix
