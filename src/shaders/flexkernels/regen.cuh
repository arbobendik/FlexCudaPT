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
    uint _S157 = 8192U + (k_1 >> 10U) + (_S156 << 20U);
    uint _S158 = (fkBlueNoiseSize());
    uint2  _S159 = noiseOffset(_S157, _S158);
    uint2  _S160 = (p_6 + _S159) & make_uint2 (2047U);
    return ((_S160.x) | ((_S160.y) << 11U)) | ((k_1 & 1023U) << 22U);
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

static __device__ uint noiseTexel_0(uint address_0, uint variable_0)
{
    uint _S200 = address_0 >> 22U;
    uint _S201 = _S200 / 32U;
    uint _S202 = (fkBlueNoiseSize());
    uint _S203 = variable_0 & 2147483647U;
    uint _S204 = stream(_S201, _S203);
    uint2  _S205 = make_uint2 (address_0 & 2047U, (address_0 >> 11U) & 2047U);
    uint2  _S206 = noiseOffset(_S203, _S202);
    uint2  _S207 = _S205 + _S206;
    uint2  _S208 = noiseOffset(4096U + _S201, _S202);
    uint2  _S209 = (_S207 + _S208 + make_uint2 (_S204, _S204 >> 16U)) & make_uint2 (_S202 - 1U);
    uint _S210 = (fkBlueNoise((_S209.x), (_S209.y), ((_S200 + ((_S201 * 2654435769U) >> 27U)) % 32U)));
    return _S210;
}

struct Random
{
    uint state;
    float value;
};

static __device__ Random Random_x24init_0(uint state_0, float value_0)
{
    Random _S211;
    (&_S211)->state = state_0;
    (&_S211)->value = value_0;
    return _S211;
}

__device__ Random pcg(uint state_1)
{
    uint _S212 = hash(state_1);
    float value_1 = float(_S212 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S212, value_1);
}

static __device__ float noiseValue_0(uint rank_0)
{
    return (float(rank_0 & 65535U) + 0.5f) / 6.5536e+04f;
}

__device__ __noinline__ float2  drawPair(uint address_1, uint variable_1)
{
    uint _S213 = noiseTexel_0(address_1, variable_1);
    bool _S214 = _S213 == 4294967295U;
    if(_S214)
    {
        uint _S215 = stream(address_1, variable_1);
        Random _S216 = pcg(_S215);
        Random _S217 = pcg(_S216.state);
        return make_float2 (_S216.value, _S217.value);
    }
    float _S218 = noiseValue_0(_S213);
    float _S219 = noiseValue_0(_S213 >> 16U);
    return make_float2 (_S218, _S219);
}

static __device__ SkySample SkySample_x24init_0(float3  dir_6, float3  radiance_0, float3  color_0, uint random_state_2)
{
    SkySample _S220;
    (&_S220)->dir = dir_6;
    (&_S220)->radiance = radiance_0;
    (&_S220)->color = color_0;
    (&_S220)->random_state = random_state_2;
    return _S220;
}

__device__ static const FixedArray<float, 243>  SPECTRAL_PRIMARIES_0 = { {
    0.028201999142766f, 9.99999997475242708e-07f, 0.97179698944091797f, 0.02820000052452087f, 0.0f, 0.97180002927780151f, 0.02819300070405006f, 0.0f, 0.97180700302124023f, 0.0281750001013279f, 0.0f, 0.9718250036239624f, 0.02813299931585789f, 0.0f, 0.97186702489852905f, 0.02804199978709221f, 0.0f, 0.9719579815864563f, 0.02786399982869625f, 0.0f, 0.97213602066040039f, 0.0275299996137619f, 0.0f, 0.9724699854850769f, 0.02692800015211105f, 0.0f, 0.97307199239730835f, 0.02592499926686287f, 0.0f, 0.97407501935958862f, 0.02444599941372871f, 0.0f, 0.97555398941040039f, 0.02258899994194508f, 0.0f, 0.97741097211837769f, 0.02068600058555603f, 0.0f, 0.97931402921676636f, 0.01939599961042404f, 0.0f, 0.98060399293899536f, 0.01972600072622299f, 0.0f, 0.9802740216255188f, 0.02305700071156025f, 0.0f, 0.97694301605224609f, 0.0282990001142025f, 0.00548999989405274f, 0.96621102094650269f, 0.02276800014078617f, 0.04560500010848045f, 0.93162697553634644f, 0.0118180001154542f, 0.11352799832820892f, 0.87465399503707886f, 0.00192399998195469f, 0.20037899911403656f, 0.79769700765609741f, 0.0f, 0.29692500829696655f, 0.70307499170303345f, 0.0f, 0.40064999461174011f, 0.5993499755859375f, 0.0f, 0.50742298364639282f, 0.49257698655128479f, 0.0f, 0.61289197206497192f, 0.38710799813270569f, 0.0f, 0.71311402320861816f, 0.28688600659370422f, 0.0f, 0.8042140007019043f, 0.1957859992980957f, 0.0f, 0.88220900297164917f, 0.11779099702835083f, 0.0f, 0.94313102960586548f, 0.05686900019645691f, 0.0f, 0.98336499929428101f, 0.01663500070571899f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99855601787567139f, 0.00144400005228817f, 0.0f, 0.97892600297927856f, 0.02107400074601173f, 0.03028500080108643f, 0.92923498153686523f, 0.04047999903559685f, 0.10447199642658234f, 0.84615302085876465f, 0.04937500134110451f, 0.21104000508785248f, 0.73897498846054077f, 0.04998499900102615f, 0.33820000290870667f, 0.61719298362731934f, 0.04460699856281281f, 0.47420701384544373f, 0.49019300937652588f, 0.03559999912977219f, 0.60847699642181396f, 0.3664110004901886f, 0.02511199936270714f, 0.73185497522354126f, 0.25317299365997314f, 0.01497200038284063f, 0.83687901496887207f, 0.15642799437046051f, 0.00669299997389317f, 0.91802400350570679f, 0.08053100109100342f, 0.00144499994348735f, 0.97194302082061768f, 0.02805699966847897f, 0.0f, 0.99879997968673706f, 0.00120000005699694f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999701976776123f, 9.99999997475242708e-07f, 1.99999999495048542e-06f, 0.99999499320983887f, 1.99999999495048542e-06f, 3.00000010611256585e-06f, 0.99999302625656128f, 1.99999999495048542e-06f, 4.99999987368937582e-06f, 0.99998897314071655f, 3.99999998990097083e-06f, 7.00000009601353668e-06f, 0.9999840259552002f, 6.00000021222513169e-06f, 0.00000999999974738f, 0.99997901916503906f, 0.0000079999999798f, 0.00001299999985349f, 0.99997401237487793f, 0.00000999999974738f, 0.0000159999999596f, 0.99997299909591675f, 0.00001200000042445f, 0.00001499999962107f, 0.99996697902679443f, 0.00001499999962107f, 0.00001800000063668f, 0.9999690055847168f, 0.00001499999962107f, 0.0000159999999596f, 0.9999619722366333f, 0.00001700000029814f, 0.00002099999983329f
} };
__device__ float upsample(float3  rgb_0, float wavelength_0)
{
    float _S221 = clamp_0((wavelength_0 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S222 = (U32_min((uint(_S221)), (79U)));
    uint _S223 = 3U * _S222;
    float3  _S224 = make_float3 (SPECTRAL_PRIMARIES_0[_S223], SPECTRAL_PRIMARIES_0[_S223 + 1U], SPECTRAL_PRIMARIES_0[_S223 + 2U]);
    float3  _S225 = make_float3 (SPECTRAL_PRIMARIES_0[_S223 + 3U], SPECTRAL_PRIMARIES_0[_S223 + 4U], SPECTRAL_PRIMARIES_0[_S223 + 5U]);
    return dot_0(rgb_0, _S224 + (_S225 - _S224) * make_float3 (_S221 - float(_S222)));
}

__device__ BSDFMaterial atWavelength(BSDFMaterial material_0, float wavelength_1)
{
    BSDFMaterial at_0 = material_0;
    float _S226 = upsample(material_0.albedo, wavelength_1);
    float3  _S227 = make_float3 (_S226);
    (&at_0)->albedo = _S227;
    float _S228 = upsample(material_0.emissive, wavelength_1);
    float3  _S229 = make_float3 (_S228);
    (&at_0)->emissive = _S229;
    float _S230 = upsample(material_0.absorption, wavelength_1);
    float3  _S231 = make_float3 (_S230);
    (&at_0)->absorption = _S231;
    float _S232 = upsample(material_0.specular_tint, wavelength_1);
    float3  _S233 = make_float3 (_S232);
    (&at_0)->specular_tint = _S233;
    float _S234 = upsample(material_0.translucent, wavelength_1);
    float3  _S235 = make_float3 (_S234);
    (&at_0)->translucent = _S235;
    float _S236 = upsample(material_0.sheen, wavelength_1);
    float3  _S237 = make_float3 (_S236);
    (&at_0)->sheen = _S237;
    float _S238 = upsample(material_0.coat_tint, wavelength_1);
    float3  _S239 = make_float3 (_S238);
    (&at_0)->coat_tint = _S239;
    return at_0;
}

__device__ BSDFMaterial pathMaterial(BSDFMaterial material_1, float wavelength_2)
{
    bool _S240 = wavelength_2 > 0.0f;
    BSDFMaterial at_1;
    if(_S240)
    {
        BSDFMaterial _S241 = atWavelength(material_1, wavelength_2);
        at_1 = _S241;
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
    float _S242 = (F32_max((material_2.roughness), (blur_0)));
    (&rough_0)->roughness = _S242;
    float _S243 = (F32_max((material_2.coat_roughness), (blur_0)));
    (&rough_0)->coat_roughness = _S243;
    return rough_0;
}

static __device__ float3  negate_0(float3  x_8)
{
    return - x_8;
}

static __device__ float sign_0(float e_1)
{
    bool _S244 = e_1 < 0.0f;
    float _S245 = _slang_select(_S244, -1.0f,0.0f);
    bool _S246 = e_1 > 0.0f;
    float _S247 = _slang_select(_S246, 1.0f,_S245);
    return _S247;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S248;
    (&_S248)->tangent = tangent_0;
    (&_S248)->alphas = alphas_0;
    return _S248;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_3, float3  n_i_0)
{
    float3  _S249;
    float _S250 = material_3.roughness;
    float _S251 = _S250 * _S250;
    bool _S252 = (material_3.anisotropy) == 0.0f;
    bool _S253;
    if(_S252)
    {
        _S253 = true;
    }
    else
    {
        _S253 = !(_S251 > 0.0f);
    }
    if(_S253)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    for(;;)
    {
        float3  _S254 = material_3.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_3.tangent));
        bool _S255 = (dot_0(_S254, _S254)) > 0.0f;
        if(_S255)
        {
            float3  _S256 = ((((_S254)) * make_float3(rnorm3df(((_S254)).x, ((_S254)).y, ((_S254)).z))));
            _S249 = _S256;
            break;
        }
        float3  _S257 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
        float3  _S258 = ((((_S257)) * make_float3(rnorm3df(((_S257)).x, ((_S257)).y, ((_S257)).z))));
        _S249 = _S258;
        break;
    }
    float _S259 = 6.28318548202514648f * material_3.anisotropic_rotation;
    float _S260 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_3.anisotropy))))));
    float _S261 = 1.0f / _S260;
    bool _S262 = (material_3.anisotropy) < 0.0f;
    float _S263 = _slang_select(_S262, _S261,_S260);
    return AnisotropicFrame_x24init_0(_S249 * make_float3 ((F32_cos((_S259)))) + cross_0(n_i_0, _S249) * make_float3 ((F32_sin((_S259)))), make_float2 (_S251 / _S263, _S251 * _S263));
}

__device__ float3  anisotropicLocal(float3  w_0, float3  t_0, float3  n_3)
{
    return make_float3 (dot_0(w_0, t_0), dot_0(w_0, cross_0(n_3, t_0)), dot_0(w_0, n_3));
}

static __device__ float unshared_0(float x_9)
{
    return x_9;
}

__device__ float3  sampleGGXVNDF(float3  Ve_0, float alpha_0, float U1_0, float U2_0)
{
    float3  _S264 = make_float3 (alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z);
    float3  _S265 = ((((_S264)) * make_float3(rnorm3df(((_S264)).x, ((_S264)).y, ((_S264)).z))));
    float _S266 = _S265.x;
    float _S267 = _S265.y;
    float _S268 = _S266 * _S266 + _S267 * _S267;
    float3  _S269 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S270 = make_float3 (- _S267, _S266, 0.0f);
    float _S271 = (rsqrtf((_S268)));
    float3  _S272 = _S270 * make_float3 (_S271);
    bool _S273 = _S268 > 0.0f;
    float3  _S274 = _slang_select(_S273, _S272,_S269);
    float3  _S275 = cross_0(_S265, _S274);
    float _S276 = (F32_sqrt((U1_0)));
    float _S277 = 6.28318548202514648f * U2_0;
    float _S278 = _S276 * (F32_cos((_S277)));
    float t2_0 = _S276 * (F32_sin((_S277)));
    float _S279 = 0.5f * (1.0f + _S265.z);
    float t2_1 = (1.0f - _S279) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S278 * _S278)))))) + _S279 * t2_0;
    float3  _S280 = make_float3 (_S278) * _S274 + make_float3 (t2_1) * _S275;
    float _S281 = unshared_0(_S278);
    float _S282 = unshared_0(_S278);
    float3  _S283 = _S280 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S281 * _S282 - t2_1 * t2_1))))))) * _S265;
    float3  _S284 = make_float3 (alpha_0 * _S283.x, alpha_0 * _S283.y, (F32_max((0.0f), (_S283.z))));
    float3  _S285 = ((((_S284)) * make_float3(rnorm3df(((_S284)).x, ((_S284)).y, ((_S284)).z))));
    return _S285;
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_1, float3  n_i_1, float alpha_1, AnisotropicFrame frame_0, uint * random_state_3, uint first_1)
{
    float2  _S286 = drawPair(*random_state_3, first_1);
    bool _S287 = !((frame_0.alphas.x) > 0.0f);
    float3  tangent_1;
    float2  alphas_1;
    if(_S287)
    {
        float3  a_2 = make_float3 (0.0f, 1.0f, 0.0f);
        bool _S288 = (F32_abs((dot_0(n_i_1, a_2)))) > 0.9999847412109375f;
        if(_S288)
        {
            float3  _S289 = make_float3 (1.0f, 0.0f, 0.0f);
            tangent_1 = _S289;
        }
        else
        {
            tangent_1 = a_2;
        }
        float3  _S290 = cross_0(n_i_1, tangent_1);
        float3  _S291 = ((((_S290)) * make_float3(rnorm3df(((_S290)).x, ((_S290)).y, ((_S290)).z))));
        float2  _S292 = make_float2 (alpha_1);
        tangent_1 = _S291;
        alphas_1 = _S292;
    }
    else
    {
        tangent_1 = frame_0.tangent;
        alphas_1 = frame_0.alphas;
    }
    float3  _S293 = anisotropicLocal(v_1, tangent_1, n_i_1);
    float _S294 = alphas_1.x;
    float _S295 = alphas_1.y;
    float3  _S296 = sampleGGXVNDF(make_float3 (_S294 * _S293.x, _S295 * _S293.y, _S293.z), 1.0f, _S286.x, _S286.y);
    float3  _S297 = make_float3 (_S294 * _S296.x, _S295 * _S296.y, _S296.z);
    float3  _S298 = ((((_S297)) * make_float3(rnorm3df(((_S297)).x, ((_S297)).y, ((_S297)).z))));
    return make_float3 (_S298.x) * tangent_1 + make_float3 (_S298.y) * cross_0(n_i_1, tangent_1) + make_float3 (_S298.z) * n_i_1;
}

struct CoatFrame
{
    float3  normal;
    float alpha;
    float ior;
};

static __device__ CoatFrame CoatFrame_x24init_0(float3  normal_3, float alpha_2, float ior_0)
{
    CoatFrame _S299;
    (&_S299)->normal = normal_3;
    (&_S299)->alpha = alpha_2;
    (&_S299)->ior = ior_0;
    return _S299;
}

__device__ __forceinline__ CoatFrame coatFrame(BSDFMaterial material_4, float3  n_4)
{
    CoatFrame _S300 = CoatFrame_x24init_0(make_float3 (0.0f), 0.0f, 0.0f);
    bool _S301 = (material_4.coat) > 0.0f;
    CoatFrame frame_1;
    if(_S301)
    {
        float3  _S302 = material_4.coat_normal;
        bool _S303 = (dot_0(_S302, _S302)) > 0.0f;
        float3  n_c_0;
        if(_S303)
        {
            float3  _S304 = material_4.coat_normal;
            float3  _S305 = ((((_S304)) * make_float3(rnorm3df(((_S304)).x, ((_S304)).y, ((_S304)).z))));
            n_c_0 = _S305;
        }
        else
        {
            n_c_0 = n_4;
        }
        float _S306 = sign_0(dot_0(n_c_0, n_4));
        float _S307 = material_4.coat_roughness;
        CoatFrame _S308 = CoatFrame_x24init_0(n_c_0 * make_float3 (_S306), _S307 * _S307, (F32_max((material_4.coat_ior), (1.00999999046325684f))));
        frame_1 = _S308;
    }
    else
    {
        frame_1 = _S300;
    }
    return frame_1;
}

__device__ __forceinline__ float3  coatHalf(float3  v_2, CoatFrame coat_frame_0, uint random_state_4)
{
    bool _S309 = !((dot_0(coat_frame_0.normal, v_2)) > 0.0f);
    if(_S309)
    {
        return make_float3 (0.0f);
    }
    uint state_2 = random_state_4;
    float3  _S310 = sampleHalfVector(v_2, coat_frame_0.normal, coat_frame_0.alpha, AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f)), &state_2, 1U);
    return _S310;
}

static __device__ Facets Facets_x24init_0(float3  h_0, float3  coat_h_0)
{
    Facets _S311;
    (&_S311)->h = h_0;
    (&_S311)->coat_h = coat_h_0;
    return _S311;
}

__device__ __forceinline__ Facets drawFacets(float3  in_dir_0, float3  n_5, BSDFMaterial material_5, uint random_state_5)
{
    float3  _S312 = negate_0(in_dir_0);
    float _S313 = sign_0(dot_0(n_5, _S312));
    float3  _S314 = n_5 * make_float3 (_S313);
    uint state_3 = random_state_5;
    float _S315 = material_5.roughness;
    float _S316 = _S315 * _S315;
    AnisotropicFrame _S317 = anisotropicFrame(material_5, _S314);
    float3  _S318 = sampleHalfVector(_S312, _S314, _S316, _S317, &state_3, 0U);
    CoatFrame _S319 = coatFrame(material_5, _S314);
    float3  _S320 = coatHalf(_S312, _S319, random_state_5);
    return Facets_x24init_0(_S318, _S320);
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S321;
    (&_S321)->on = on_0;
    (&_S321)->albedo = albedo_0;
    return _S321;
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
__device__ __forceinline__ SheenProfile sheenProfile(float3  v_3, float3  n_i_2, BSDFMaterial material_6)
{
    SheenProfile _S322 = SheenProfile_x24init_0(false, 0.0f);
    float _S323 = rgb_to_greyscale(material_6.sheen);
    bool _S324 = _S323 > 0.0f;
    SheenProfile profile_0;
    if(_S324)
    {
        float _S325 = clamp_0((F32_sqrt(((F32_max((dot_0(n_i_2, v_3)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S326 = (U32_min((uint(_S325)), (22U)));
        float _S327 = (F32_sqrt((0.05000000074505806f)));
        float _S328 = (F32_sqrt((0.00999999977648258f)));
        bool _S329 = (material_6.velvet) > 0.0f;
        float _S330 = _slang_select(_S329, _S328,_S327);
        float _S331 = (clamp_0((F32_sqrt(((F32_max((material_6.sheen_roughness), (0.0f)))))), _S330, 1.0f) - _S330) / (1.0f - _S330) * 23.0f;
        uint _S332 = (U32_min((uint(_S331)), (22U)));
        uint _S333 = _S326 * 24U + _S332;
        float _S334 = _S325 - float(_S326);
        float _S335 = _S331 - float(_S332);
        if(_S329)
        {
            uint _S336 = _S333 + 24U;
            float _S337 = VELVET_ALBEDO_0[_S333] + (VELVET_ALBEDO_0[_S336] - VELVET_ALBEDO_0[_S333]) * _S334;
            uint _S338 = _S333 + 1U;
            float _S339 = VELVET_ALBEDO_0[_S338] + (VELVET_ALBEDO_0[_S336 + 1U] - VELVET_ALBEDO_0[_S338]) * _S334;
            SheenProfile _S340 = SheenProfile_x24init_0(true, _S337 + (_S339 - _S337) * _S335);
            profile_0 = _S340;
        }
        else
        {
            uint _S341 = _S333 + 24U;
            float _S342 = SHEEN_ALBEDO_0[_S333] + (SHEEN_ALBEDO_0[_S341] - SHEEN_ALBEDO_0[_S333]) * _S334;
            uint _S343 = _S333 + 1U;
            float _S344 = SHEEN_ALBEDO_0[_S343] + (SHEEN_ALBEDO_0[_S341 + 1U] - SHEEN_ALBEDO_0[_S343]) * _S334;
            SheenProfile _S345 = SheenProfile_x24init_0(true, (F32_exp((_S342 + (_S344 - _S342) * _S335))));
            profile_0 = _S345;
        }
    }
    else
    {
        profile_0 = _S322;
    }
    return profile_0;
}

static __device__ float3  max_0(float3  x_10, float3  y_3)
{
    float3  result_2;
    int i_2 = int(0);
    for(;;)
    {
        if(i_2 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_2, i_2) = (F32_max((_slang_vector_get_element(x_10, i_2)), (_slang_vector_get_element(y_3, i_2))));
        i_2 = i_2 + int(1);
    }
    return result_2;
}

static __device__ float3  min_1(float3  x_11, float3  y_4)
{
    float3  result_3;
    int i_3 = int(0);
    for(;;)
    {
        if(i_3 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_3, i_3) = (F32_min((_slang_vector_get_element(x_11, i_3)), (_slang_vector_get_element(y_4, i_3))));
        i_3 = i_3 + int(1);
    }
    return result_3;
}

static __device__ float3  clamp_1(float3  x_12, float3  minBound_1, float3  maxBound_1)
{
    return min_1(max_0(x_12, minBound_1), maxBound_1);
}

static __device__ float3  mix_0(float3  e1_0, float3  e2_0, float e3_0)
{
    return e1_0 * make_float3 (1.0f - e3_0) + e2_0 * make_float3 (e3_0);
}

__device__ __forceinline__ float3  coatSeries(CoatFrame coat_frame_1, BSDFMaterial material_7)
{
    float3  _S346 = make_float3 (0.0f);
    bool _S347 = (coat_frame_1.ior) > 0.0f;
    float3  series_0;
    if(_S347)
    {
        float _S348 = coat_frame_1.ior * coat_frame_1.ior;
        float _S349 = _S348 * _S348;
        float _S350 = coat_frame_1.ior - 1.0f;
        float _S351 = coat_frame_1.ior + 1.0f;
        float _S352 = _S348 - 1.0f;
        float _S353 = _S348 + 1.0f;
        float _S354 = _S349 - 1.0f;
        float _S355 = _S353 * _S354;
        float _S356 = 0.5f + _S350 * (3.0f * coat_frame_1.ior + 1.0f) / (6.0f * _S351 * _S351) + _S348 * _S352 * _S352 / (_S353 * _S353 * _S353) * (F32_log((_S350 / _S351))) - 2.0f * _S348 * coat_frame_1.ior * (_S348 + 2.0f * coat_frame_1.ior - 1.0f) / _S355 + 8.0f * _S349 * (_S349 + 1.0f) / (_S355 * _S354) * (F32_log((coat_frame_1.ior)));
        float _S357 = 1.0f - (1.0f - _S356) / _S348;
        float3  _S358 = make_float3 (1.0f) - material_7.albedo;
        float3  _S359 = clamp_1(material_7.albedo + _S358 / make_float3 (21.0f) - (make_float3 (1.0f) - material_7.specular_tint) * (material_7.albedo + _S358 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S346, make_float3 (1.0f));
        float3  _S360 = mix_0(material_7.albedo, _S359, material_7.metallic);
        float3  _S361 = material_7.coat_tint;
        float3  _S362 = _S361 * _S361 * make_float3 (1.0f - _S357) / (make_float3 (1.0f) - _S360 * make_float3 (_S357));
        series_0 = _S362;
    }
    else
    {
        series_0 = _S346;
    }
    return series_0;
}

__device__ __forceinline__ float3  reflectedHalf(float3  in_dir_1, float3  out_dir_0)
{
    float3  _S363 = negate_0(in_dir_1);
    float3  _S364 = _S363 + out_dir_0;
    float3  _S365 = ((((_S364)) * make_float3(rnorm3df(((_S364)).x, ((_S364)).y, ((_S364)).z))));
    return _S365;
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
    float _S366 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S367 = eta_i_0 / eta_o_0 * _S366;
    bool _S368 = _S367 < 1.0f;
    float kr_0;
    if(_S368)
    {
        float _S369 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S367 * _S367))))));
        bool _S370 = eta_i_0 == eta_o_0;
        float _S371 = _slang_select(_S370, cos_theta_0,_S369);
        float _S372 = eta_o_0 * cos_theta_0;
        float _S373 = eta_i_0 * _S371;
        float _S374 = (_S372 - _S373) / (_S372 + _S373);
        float _S375 = eta_i_0 * cos_theta_0;
        float _S376 = eta_o_0 * _S371;
        float _S377 = (_S375 - _S376) / (_S375 + _S376);
        float _S378 = (_S374 * _S374 + _S377 * _S377) / 2.0f;
        kr_0 = _S378;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

static __device__ float3  refract_0(float3  i_4, float3  n_6, float eta_0)
{
    float _S379 = dot_0(n_6, i_4);
    float _S380 = 1.0f - eta_0 * eta_0 * (1.0f - _S379 * _S379);
    if(_S380 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_4 - make_float3 (eta_0 * _S379 + (F32_sqrt((_S380)))) * n_6;
}

static __device__ float3  reflect_0(float3  i_5, float3  n_7)
{
    return i_5 - make_float3 (2.0f * dot_0(n_7, i_5)) * n_7;
}

__device__ float anisotropicG1(float3  w_1, float2  alphas_2)
{
    float _S381 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S381 / (_S381 + length_0(make_float3 (alphas_2.x * w_1.x, alphas_2.y * w_1.y, _S381)));
}

__device__ float smithG1(float alpha_3, float n_dot_x_0)
{
    bool _S382 = !(alpha_3 > 0.0f);
    if(_S382)
    {
        return 1.0f;
    }
    float _S383 = alpha_3 * alpha_3;
    return 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S383 + (1.0f - _S383) * n_dot_x_0 * n_dot_x_0))));
}

__device__ float maskingG1(float3  l_0, float3  n_i_3, float side_0, float alpha_4, AnisotropicFrame frame_2)
{
    bool _S384 = (frame_2.alphas.x) > 0.0f;
    if(_S384)
    {
        float3  _S385 = anisotropicLocal(l_0, frame_2.tangent, n_i_3 * make_float3 (side_0));
        float _S386 = anisotropicG1(_S385, frame_2.alphas);
        return _S386;
    }
    float _S387 = smithG1(alpha_4, (F32_max((side_0 * dot_0(n_i_3, l_0)), (0.0f))));
    return _S387;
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
    HalfTerms_0 _S388;
    (&_S388)->v_dot_h_0 = v_dot_h_1;
    (&_S388)->refracted_1 = refracted_2;
    (&_S388)->F_dielectric_0 = F_dielectric_1;
    (&_S388)->G1_l_0 = G1_l_1;
    return _S388;
}

struct CoatLayer_0
{
    float3  coat_0;
    float3  up_0;
    float3  through_0;
};

static __device__ CoatLayer_0 CoatLayer_x24init_0(float3  coat_1, float3  up_1, float3  through_1)
{
    CoatLayer_0 _S389;
    (&_S389)->coat_0 = coat_1;
    (&_S389)->up_0 = up_1;
    (&_S389)->through_0 = through_1;
    return _S389;
}

__device__ __forceinline__ float coatFresnel(float3  in_dir_2, float3  v_4, float3  coat_h_1, CoatFrame coat_frame_2, float eta_i_1, bool behind_0)
{
    float _S390 = dot_0(coat_frame_2.normal, reflect_0(in_dir_2, coat_h_1));
    float _S391 = (F32_abs((dot_0(v_4, coat_h_1))));
    float _S392 = eta_i_1 / coat_frame_2.ior * (F32_sqrt(((F32_max((1.0f - _S391 * _S391), (0.0f))))));
    float _S393 = (F32_sqrt(((F32_max((1.0f - _S392 * _S392), (0.0f))))));
    float _S394 = _slang_select(behind_0, _S393,_S391);
    float _S395 = _slang_select(behind_0, coat_frame_2.ior,1.0f);
    float _S396 = _slang_select(behind_0, 1.0f,coat_frame_2.ior);
    float _S397 = fresnel(_S394, _S395, _S396);
    float _S398 = smithG1(coat_frame_2.alpha, _S390);
    float _S399 = _S397 * _S398;
    bool _S400 = _S390 > 0.0f;
    float _S401 = _slang_select(_S400, _S399,0.0f);
    return _S401;
}

static __device__ Weights Weights_x24init_0(float v_dot_h_2, float3  refracted_3, float3  F_0, float reflect_weight_0, float3  diffuse_weight_0, float3  refract_weight_0, float p_diffuse_0, float p_reflect_0, float p_refract_0, float p_sheen_velvet_0, float p_toon_0, float3  sheen_0, float3  toon_0, float3  coat_2, float p_coat_0, float translucent_share_0)
{
    Weights _S402;
    (&_S402)->v_dot_h = v_dot_h_2;
    (&_S402)->refracted = refracted_3;
    (&_S402)->F = F_0;
    (&_S402)->reflect_weight = reflect_weight_0;
    (&_S402)->diffuse_weight = diffuse_weight_0;
    (&_S402)->refract_weight = refract_weight_0;
    (&_S402)->p_diffuse = p_diffuse_0;
    (&_S402)->p_reflect = p_reflect_0;
    (&_S402)->p_refract = p_refract_0;
    (&_S402)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S402)->p_toon = p_toon_0;
    (&_S402)->sheen = sheen_0;
    (&_S402)->toon = toon_0;
    (&_S402)->coat = coat_2;
    (&_S402)->p_coat = p_coat_0;
    (&_S402)->translucent_share = translucent_share_0;
    return _S402;
}

static __device__ bool any_0(bool3  x_13)
{
    bool result_4 = false;
    int i_6 = int(0);
    for(;;)
    {
        if(i_6 < int(3))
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
            result_4 = (bool((_slang_vector_get_element(x_13, i_6))));
        }
        i_6 = i_6 + int(1);
    }
    return result_4;
}

__device__ float translucentShare(BSDFMaterial material_8)
{
    float _S403 = rgb_to_greyscale(material_8.translucent);
    float _S404 = rgb_to_greyscale(material_8.albedo);
    float _S405 = _S403 / (_S404 + _S403);
    bool _S406 = _S403 > 0.0f;
    float _S407 = _slang_select(_S406, _S405,0.0f);
    return _S407;
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_3, float3  v_5, float3  n_i_4, float3  h_1, float3  coat_h_2, float3  ggx_n_0, float3  coat_n_0, AnisotropicFrame frame_3, SheenProfile sheen_profile_0, CoatFrame coat_frame_3, float3  coat_series_0, BSDFMaterial material_9, float eta_i_2, float eta_o_1)
{
    float _S408 = (F32_min(((F32_sqrt((material_9.specular_level))) * (F32_abs((eta_i_2 - eta_o_1))) / (eta_i_2 + eta_o_1)), (0.9999847412109375f)));
    float _S409 = _S408 * _S408;
    float _S410 = (1.0f + _S408) / (1.0f - _S408);
    float3  _S411 = make_float3 (1.0f);
    float3  _S412 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  scale_1;
    if(sheen_profile_0.on)
    {
        float _S413 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S414 = make_float3 (1.0f) - material_9.sheen * make_float3 (_S413);
        float _S415 = rgb_to_greyscale(material_9.sheen);
        float _S416 = _S415 * _S413;
        float3  _S417 = material_9.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S416;
        sheen_1 = _S417;
        scale_1 = _S414;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S412;
        scale_1 = _S411;
    }
    float _S418 = (F32_abs((material_9.toon.x)));
    bool _S419 = _S418 > 0.0f;
    float toon_component_0;
    float3  toon_1;
    if(_S419)
    {
        float _S420 = (F32_min((_S418), (1.0f)));
        float3  scale_2 = scale_1 * make_float3 (1.0f - _S420);
        float _S421 = rgb_to_greyscale(material_9.albedo);
        float _S422 = _S420 * _S421;
        float3  _S423 = make_float3 (_S420) * material_9.albedo;
        toon_component_0 = _S422;
        toon_1 = _S423;
        scale_1 = scale_2;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S412;
    }
    bool _S424 = (material_9.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S424)
    {
        float _S425 = frame_3.alphas.x;
        float _S426 = (F32_sqrt(((F32_min((_S425), (frame_3.alphas.y))))));
        bool _S427 = _S425 > 0.0f;
        float _S428 = _slang_select(_S427, _S426,material_9.roughness);
        float _S429 = _S428 * _S428;
        float _S430 = (F32_pow((_S429), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S429) / (1.0f + 1.28094995021820068f * _S429);
        bool _S431 = _S429 > 0.0f;
        float _S432 = _slang_select(_S431, _S430,0.0f);
        float _S433 = clamp_0(dot_0(n_i_4, v_5), 0.0f, 1.0f);
        float _S434 = _S429 * _S428;
        float _S435 = (F32_min((1.00064504146575928f - _S428 * (0.00375499995425344f + _S433 * (-0.04133399948477745f + _S433 * (-0.90938502550125122f + _S433 * 0.35275399684906006f))) - _S429 * (0.27602800726890564f + _S433 * (1.27023398876190186f + _S433 * 0.04740000143647194f)) - _S434 * (0.31452900171279907f - _S433 * 0.34830701351165771f) + _S434 * _S428 * 0.27229699492454529f), (1.0f)));
        float3  _S436 = make_float3 (1.0f) - material_9.albedo;
        float3  _S437 = clamp_1(material_9.albedo + _S436 / make_float3 (21.0f) - (make_float3 (1.0f) - material_9.specular_tint) * (material_9.albedo + _S436 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S412, _S411);
        float3  _S438 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - _S437 * make_float3 (_S432)), make_float3 (1.0f / (F32_max((_S435), (0.0000152587890625f)))));
        rebounce_0 = _S438;
    }
    else
    {
        rebounce_0 = _S411;
    }
    float _S439 = dot_0(h_1, v_5);
    float _S440 = (F32_abs((_S439)));
    bool _S441 = eta_i_2 > eta_o_1;
    float _S442 = _slang_select(_S441, _S410,1.0f);
    float _S443 = _slang_select(_S441, 1.0f,_S410);
    float _S444 = fresnel(_S440, _S442, _S443);
    float _S445 = eta_i_2 * eta_i_2;
    float _S446 = eta_o_1 * eta_o_1;
    bool _S447 = (_S445 * (1.0f - _S439 * _S439)) >= _S446;
    float3  _S448 = material_9.specular_tint * make_float3 (_S409);
    float3  _S449 = make_float3 (1.0f) - _S448;
    float _S450 = 1.0f - _S409;
    float3  _S451 = _S448 + _S449 * make_float3 (_S444 - _S409) / make_float3 (_S450);
    float3  _S452 = _slang_select(_S447, _S411,_S451);
    bool _S453 = (material_9.transmission) > 0.0f;
    bool _S454;
    if(_S453)
    {
        _S454 = !_S447;
    }
    else
    {
        _S454 = false;
    }
    float3  refracted_4;
    if(_S454)
    {
        float _S455 = eta_i_2 / eta_o_1;
        float3  _S456 = refract_0(in_dir_3, h_1, _S455);
        float3  _S457 = ((((_S456)) * make_float3(rnorm3df(((_S456)).x, ((_S456)).y, ((_S456)).z))));
        refracted_4 = _S457;
    }
    else
    {
        refracted_4 = _S412;
    }
    float _S458 = 1.0f - material_9.metallic;
    float _S459 = (1.0f - material_9.transmission) * _S458;
    bool _S460 = _S459 > 0.0f;
    float G1_l_2;
    if(_S460)
    {
        float _S461 = material_9.roughness;
        float _S462 = maskingG1(reflect_0(in_dir_3, h_1), n_i_4, 1.0f, _S461 * _S461, frame_3);
        G1_l_2 = _S462;
    }
    else
    {
        G1_l_2 = 0.0f;
    }
    HalfTerms_0 _S463 = HalfTerms_x24init_0(_S439, refracted_4, _S452, G1_l_2);
    CoatLayer_0 _S464 = CoatLayer_x24init_0(_S412, _S411, _S411);
    bool _S465 = (dot_0(coat_h_2, coat_h_2)) > 0.0f;
    CoatLayer_0 layer_0;
    if(_S465)
    {
        float _S466 = coatFresnel(in_dir_3, v_5, coat_h_2, coat_frame_3, eta_i_2, _S441);
        float _S467 = material_9.coat * _S466;
        float3  _S468 = material_9.coat_tint;
        float3  _S469 = _S468 * _S468;
        float3  _S470 = _slang_select(_S441, _S469,_S411);
        float3  _S471 = make_float3 (_S467) * _S470;
        float _S472 = 1.0f - _S466;
        bool _S473 = !_S441;
        float3  _S474 = _slang_select(_S473, coat_series_0,_S411);
        float3  _S475 = mix_0(_S411, make_float3 (_S472) * _S474, material_9.coat);
        float3  _S476 = mix_0(_S411, make_float3 (_S472) * material_9.coat_tint, material_9.coat);
        CoatLayer_0 _S477 = CoatLayer_x24init_0(_S471, _S475, _S476);
        layer_0 = _S477;
    }
    else
    {
        layer_0 = _S464;
    }
    float3  _S478 = scale_1 * layer_0.coat_0;
    float _S479 = rgb_to_greyscale(_S478);
    float3  F_metal_0;
    if(_S424)
    {
        float _S480 = (F32_min(((F32_abs((_S463.v_dot_h_0)))), (1.0f)));
        float _S481 = 1.0f - _S480;
        float _S482 = _S481 * _S481;
        float3  _S483 = make_float3 (1.0f) - material_9.albedo;
        float3  _S484 = material_9.albedo + _S483 * make_float3 (0.46266436576843262f);
        float3  _S485 = clamp_1(material_9.albedo + _S483 * make_float3 (_S482) * make_float3 (_S482) * make_float3 (_S481) - (make_float3 (1.0f) - material_9.specular_tint) * _S484 * make_float3 (_S480) * make_float3 (_S482) * make_float3 (_S482) * make_float3 (_S482) * make_float3 (17.65138435363769531f), _S412, _S411);
        F_metal_0 = _S485;
    }
    else
    {
        F_metal_0 = _S412;
    }
    float3  _S486 = mix_0(_S463.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
    CoatLayer_0 _S487 = layer_0;
    float3  F_1 = _S486 * scale_1 * layer_0.up_0;
    float _S488 = rgb_to_greyscale(F_1);
    float3  _S489 = make_float3 (_S459) * (make_float3 (1.0f) - _S463.F_dielectric_0 * make_float3 (_S463.G1_l_0)) * scale_1;
    float3  _S490 = _S489 * _S487.up_0;
    float _S491 = material_9.transmission * _S458;
    float3  _S492 = make_float3 (_S491) * (make_float3 (1.0f) - _S463.F_dielectric_0) * scale_1;
    CoatLayer_0 _S493 = layer_0;
    float3  _S494 = _S492 * layer_0.through_0;
    float _S495 = (F32_max((_S488), (0.0f)));
    float _S496 = rgb_to_greyscale(_S490);
    float _S497 = (F32_max((_S496), (0.0f)));
    float _S498 = rgb_to_greyscale(_S494);
    float _S499 = length_0(_S463.refracted_1);
    float _S500 = sign_0(_S499);
    float _S501 = (F32_max((_S498 * _S500), (0.0f)));
    float _S502 = _S495 + _S497 + _S501 + toon_component_0 + _S479;
    float _S503 = (F32_min((sheen_component_0), (1.0f)));
    bool _S504 = sheen_component_0 > 0.0f;
    if(_S504)
    {
        _S454 = !(_S502 > 0.0f);
    }
    else
    {
        _S454 = false;
    }
    float _S505 = _slang_select(_S454, 1.0f,_S503);
    float _S506 = (1.0f - _S505) / (F32_max((_S502), (0.0000152587890625f)));
    float _S507 = _S497 * _S506;
    float _S508 = _S495 * _S506;
    float _S509 = _S501 * _S506;
    Weights _S510 = Weights_x24init_0(_S463.v_dot_h_0, _S463.refracted_1, F_1, 1.0f, _S490, _S494, _S507, _S508, _S509, _S505, toon_component_0 * _S506, sheen_1, toon_1, _S478, _S479 * _S506, 0.0f);
    bool _S511 = any_0(ggx_n_0 != h_1);
    Weights leaving_0;
    if(_S511)
    {
        float _S512 = dot_0(ggx_n_0, v_5);
        float _S513 = (F32_abs((_S512)));
        float _S514 = _slang_select(_S441, _S410,1.0f);
        float _S515 = _slang_select(_S441, 1.0f,_S410);
        float _S516 = fresnel(_S513, _S514, _S515);
        bool _S517 = (_S445 * (1.0f - _S512 * _S512)) >= _S446;
        float3  _S518 = _S448 + _S449 * make_float3 (_S516 - _S409) / make_float3 (_S450);
        float3  _S519 = _slang_select(_S517, _S411,_S518);
        if(_S453)
        {
            _S454 = !_S517;
        }
        else
        {
            _S454 = false;
        }
        if(_S454)
        {
            float _S520 = eta_i_2 / eta_o_1;
            float3  _S521 = refract_0(in_dir_3, ggx_n_0, _S520);
            float3  _S522 = ((((_S521)) * make_float3(rnorm3df(((_S521)).x, ((_S521)).y, ((_S521)).z))));
            refracted_4 = _S522;
        }
        else
        {
            refracted_4 = _S412;
        }
        if(_S460)
        {
            float _S523 = material_9.roughness;
            float _S524 = maskingG1(reflect_0(in_dir_3, ggx_n_0), n_i_4, 1.0f, _S523 * _S523, frame_3);
            G1_l_2 = _S524;
        }
        else
        {
            G1_l_2 = 0.0f;
        }
        HalfTerms_0 _S525 = HalfTerms_x24init_0(_S512, refracted_4, _S519, G1_l_2);
        float _S526 = rgb_to_greyscale(_S478);
        if(_S424)
        {
            float _S527 = (F32_min(((F32_abs((_S525.v_dot_h_0)))), (1.0f)));
            float _S528 = 1.0f - _S527;
            float _S529 = _S528 * _S528;
            float3  _S530 = make_float3 (1.0f) - material_9.albedo;
            float3  _S531 = material_9.albedo + _S530 * make_float3 (0.46266436576843262f);
            float3  _S532 = clamp_1(material_9.albedo + _S530 * make_float3 (_S529) * make_float3 (_S529) * make_float3 (_S528) - (make_float3 (1.0f) - material_9.specular_tint) * _S531 * make_float3 (_S527) * make_float3 (_S529) * make_float3 (_S529) * make_float3 (_S529) * make_float3 (17.65138435363769531f), _S412, _S411);
            F_metal_0 = _S532;
        }
        else
        {
            F_metal_0 = _S412;
        }
        float3  _S533 = mix_0(_S525.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
        float3  F_2 = _S533 * scale_1 * _S487.up_0;
        float _S534 = rgb_to_greyscale(F_2);
        float3  _S535 = make_float3 (_S459) * (make_float3 (1.0f) - _S525.F_dielectric_0 * make_float3 (_S525.G1_l_0)) * scale_1 * _S487.up_0;
        float3  _S536 = make_float3 (_S491) * (make_float3 (1.0f) - _S525.F_dielectric_0) * scale_1 * _S493.through_0;
        float _S537 = (F32_max((_S534), (0.0f)));
        float _S538 = rgb_to_greyscale(_S535);
        float _S539 = (F32_max((_S538), (0.0f)));
        float _S540 = rgb_to_greyscale(_S536);
        float _S541 = sign_0(length_0(_S525.refracted_1));
        float _S542 = (F32_max((_S540 * _S541), (0.0f)));
        float _S543 = _S537 + _S539 + _S542 + toon_component_0 + _S526;
        if(_S504)
        {
            _S454 = !(_S543 > 0.0f);
        }
        else
        {
            _S454 = false;
        }
        float _S544 = _slang_select(_S454, 1.0f,_S503);
        float _S545 = (1.0f - _S544) / (F32_max((_S543), (0.0000152587890625f)));
        float _S546 = _S539 * _S545;
        float _S547 = _S537 * _S545;
        float _S548 = _S542 * _S545;
        Weights _S549 = Weights_x24init_0(_S525.v_dot_h_0, _S525.refracted_1, F_2, 1.0f, _S535, _S536, _S546, _S547, _S548, _S544, toon_component_0 * _S545, sheen_1, toon_1, _S478, _S526 * _S545, 0.0f);
        leaving_0 = _S549;
    }
    else
    {
        leaving_0 = _S510;
    }
    bool _S550 = any_0(coat_n_0 != coat_h_2);
    if(_S550)
    {
        _S454 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
    }
    else
    {
        _S454 = false;
    }
    Weights coated_0;
    if(_S454)
    {
        bool _S551 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
        if(_S551)
        {
            float _S552 = coatFresnel(in_dir_3, v_5, coat_n_0, coat_frame_3, eta_i_2, _S441);
            float _S553 = material_9.coat * _S552;
            float3  _S554 = material_9.coat_tint;
            float3  _S555 = _S554 * _S554;
            float3  _S556 = _slang_select(_S441, _S555,_S411);
            float3  _S557 = make_float3 (_S553) * _S556;
            float _S558 = 1.0f - _S552;
            bool _S559 = !_S441;
            float3  _S560 = _slang_select(_S559, coat_series_0,_S411);
            float3  _S561 = mix_0(_S411, make_float3 (_S558) * _S560, material_9.coat);
            float3  _S562 = mix_0(_S411, make_float3 (_S558) * material_9.coat_tint, material_9.coat);
            CoatLayer_0 _S563 = CoatLayer_x24init_0(_S557, _S561, _S562);
            layer_0 = _S563;
        }
        else
        {
            layer_0 = _S464;
        }
        float3  _S564 = scale_1 * layer_0.coat_0;
        float _S565 = rgb_to_greyscale(_S564);
        if(_S424)
        {
            float _S566 = (F32_min(((F32_abs((_S463.v_dot_h_0)))), (1.0f)));
            float _S567 = 1.0f - _S566;
            float _S568 = _S567 * _S567;
            float3  _S569 = make_float3 (1.0f) - material_9.albedo;
            float3  _S570 = material_9.albedo + _S569 * make_float3 (0.46266436576843262f);
            float3  _S571 = clamp_1(material_9.albedo + _S569 * make_float3 (_S568) * make_float3 (_S568) * make_float3 (_S567) - (make_float3 (1.0f) - material_9.specular_tint) * _S570 * make_float3 (_S566) * make_float3 (_S568) * make_float3 (_S568) * make_float3 (_S568) * make_float3 (17.65138435363769531f), _S412, _S411);
            F_metal_0 = _S571;
        }
        else
        {
            F_metal_0 = _S412;
        }
        float3  _S572 = mix_0(_S463.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
        CoatLayer_0 _S573 = layer_0;
        float3  F_3 = _S572 * scale_1 * layer_0.up_0;
        float _S574 = rgb_to_greyscale(F_3);
        float3  _S575 = _S489 * _S573.up_0;
        float3  _S576 = _S492 * layer_0.through_0;
        float _S577 = (F32_max((_S574), (0.0f)));
        float _S578 = rgb_to_greyscale(_S575);
        float _S579 = (F32_max((_S578), (0.0f)));
        float _S580 = rgb_to_greyscale(_S576);
        float _S581 = sign_0(_S499);
        float _S582 = (F32_max((_S580 * _S581), (0.0f)));
        float _S583 = _S577 + _S579 + _S582 + toon_component_0 + _S565;
        if(_S504)
        {
            _S454 = !(_S583 > 0.0f);
        }
        else
        {
            _S454 = false;
        }
        float _S584 = _slang_select(_S454, 1.0f,_S503);
        float _S585 = (1.0f - _S584) / (F32_max((_S583), (0.0000152587890625f)));
        float _S586 = _S579 * _S585;
        float _S587 = _S577 * _S585;
        float _S588 = _S582 * _S585;
        Weights _S589 = Weights_x24init_0(_S463.v_dot_h_0, _S463.refracted_1, F_3, 1.0f, _S575, _S576, _S586, _S587, _S588, _S584, toon_component_0 * _S585, sheen_1, toon_1, _S564, _S565 * _S585, 0.0f);
        coated_0 = _S589;
    }
    else
    {
        coated_0 = _S510;
    }
    float _S590 = translucentShare(material_9);
    return Weights_x24init_0(leaving_0.v_dot_h, leaving_0.refracted, leaving_0.F, leaving_0.reflect_weight, _S510.diffuse_weight, leaving_0.refract_weight, _S510.p_diffuse, leaving_0.p_reflect, leaving_0.p_refract, _S510.p_sheen_velvet, _S510.p_toon, sheen_1, toon_1, coated_0.coat, coated_0.p_coat, _S590);
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_10, Weights w_2)
{
    float _S591 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S592 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S593 = 1.0f - w_2.translucent_share;
    bool _S594 = n_i_dot_l_0 < 0.0f;
    float _S595 = _slang_select(_S594, w_2.translucent_share,_S593);
    float _S596 = _S592 * _S595;
    bool _S597 = (w_2.translucent_share) > 0.0f;
    float _S598 = _slang_select(_S597, _S596,_S591);
    bool _S599 = n_i_dot_v_0 > 0.0f;
    float _S600 = _slang_select(_S599, _S598,0.0f);
    return _S600;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_1, float3  n_i_5, BSDFMaterial material_11, Weights w_3)
{
    bool _S601 = (dot_0(n_i_5, l_1)) < 0.0f;
    float3  _S602 = _slang_select(_S601, material_11.translucent,material_11.albedo);
    float _S603 = 1.0f - w_3.translucent_share;
    float _S604 = _slang_select(_S601, w_3.translucent_share,_S603);
    float3  _S605 = _S602 / make_float3 (_S604);
    bool _S606 = (w_3.translucent_share) > 0.0f;
    float3  _S607 = _slang_select(_S606, _S605,material_11.albedo);
    return w_3.diffuse_weight * _S607 / make_float3 (w_3.p_diffuse);
}

__device__ float anisotropicD(float3  h_2, float2  alphas_3)
{
    float _S608 = alphas_3.x;
    float _S609 = h_2.x / _S608;
    float _S610 = alphas_3.y;
    float _S611 = h_2.y / _S610;
    float _S612 = h_2.z;
    float _S613 = _S609 * _S609 + _S611 * _S611 + _S612 * _S612;
    return 1.0f / (F32_max((3.14159274101257324f * _S608 * _S610 * _S613 * _S613), (1.17549435082228751e-38f)));
}

__device__ float trowbridgeReitz(float alpha_5, float n_dot_h_0)
{
    float _S614 = alpha_5 * alpha_5;
    float _S615 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S614 * n_dot_h_0 * n_dot_h_0;
    return _S614 / (F32_max((3.14159274101257324f * _S615 * _S615), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_6, float3  h_3, float3  n_i_6, float n_i_dot_v_1, float alpha_6, AnisotropicFrame frame_4, float v_dot_h_3)
{
    float _S616 = dot_0(n_i_6, h_3);
    bool _S617 = (frame_4.alphas.x) > 0.0f;
    bool _S618;
    if(_S617)
    {
        float3  _S619 = anisotropicLocal(v_6, frame_4.tangent, n_i_6);
        float _S620 = anisotropicG1(_S619, frame_4.alphas);
        float3  _S621 = anisotropicLocal(h_3, frame_4.tangent, n_i_6);
        float _S622 = anisotropicD(_S621, frame_4.alphas);
        float _S623 = _S620 * _S622;
        float _S624 = _S623 * v_dot_h_3 / n_i_dot_v_1;
        bool _S625 = v_dot_h_3 > 0.0f;
        if(_S625)
        {
            _S618 = _S616 > 0.0f;
        }
        else
        {
            _S618 = false;
        }
        if(_S618)
        {
            _S618 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S618 = false;
        }
        float _S626 = _slang_select(_S618, _S624,0.0f);
        return _S626;
    }
    float _S627 = smithG1(alpha_6, n_i_dot_v_1);
    float _S628 = _S627 * v_dot_h_3;
    float _S629 = trowbridgeReitz(alpha_6, _S616);
    float _S630 = _S628 * _S629 / n_i_dot_v_1;
    bool _S631 = alpha_6 > 0.0f;
    if(_S631)
    {
        _S618 = v_dot_h_3 > 0.0f;
    }
    else
    {
        _S618 = false;
    }
    if(_S618)
    {
        _S618 = _S616 > 0.0f;
    }
    else
    {
        _S618 = false;
    }
    if(_S618)
    {
        _S618 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S618 = false;
    }
    float _S632 = _slang_select(_S618, _S630,0.0f);
    return _S632;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_0, Weights w_4, float eta_i_3, float eta_o_2)
{
    float _S633 = eta_i_3 * w_4.v_dot_h + eta_o_2 * l_dot_h_0;
    float _S634 = w_4.p_refract * pdf_h_0 * eta_o_2 * eta_o_2 * (F32_abs((l_dot_h_0))) / (_S633 * _S633);
    bool _S635 = eta_i_3 != eta_o_2;
    bool _S636;
    if(_S635)
    {
        _S636 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S636 = false;
    }
    float _S637 = _slang_select(_S636, _S634,0.0f);
    return _S637;
}

static __device__ float3  sqrt_0(float3  x_14)
{
    float3  result_5;
    int i_7 = int(0);
    for(;;)
    {
        if(i_7 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_5, i_7) = (F32_sqrt((_slang_vector_get_element(x_14, i_7))));
        i_7 = i_7 + int(1);
    }
    return result_5;
}

__device__ __forceinline__ float3  refractBSDF(float G1_l_3, BSDFMaterial material_12, Weights w_5)
{
    bool _S638 = (material_12.ior) == 1.0f;
    float _S639 = _slang_select(_S638, 1.0f,G1_l_3);
    return w_5.refract_weight * make_float3 (_S639) * sqrt_0(material_12.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_1, Weights w_6)
{
    float _S640 = w_6.p_reflect * pdf_h_1 / (4.0f * w_6.v_dot_h);
    bool _S641 = pdf_h_1 > 0.0f;
    float _S642 = _slang_select(_S641, _S640,0.0f);
    return _S642;
}

__device__ __forceinline__ float3  reflectBSDF(float G1_l_4, Weights w_7)
{
    float3  _S643 = make_float3 (0.0f);
    float3  _S644 = make_float3 (w_7.reflect_weight * G1_l_4) * w_7.F / make_float3 (w_7.p_reflect);
    bool _S645 = (w_7.p_reflect) > 0.0f;
    float3  _S646 = _slang_select(_S645, _S644,_S643);
    return _S646;
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_8)
{
    float _S647 = w_8.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S648 = n_i_dot_l_1 > 0.0f;
    bool _S649;
    if(_S648)
    {
        _S649 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S649 = false;
    }
    float _S650 = _slang_select(_S649, _S647,0.0f);
    return _S650;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_7, float3  h_4, float3  n_i_7, BSDFMaterial material_13, Weights w_9)
{
    float _S651 = dot_0(n_i_7, h_4);
    float _S652 = (F32_max((dot_0(n_i_7, l_2)), (0.0f)));
    float _S653 = (F32_max((dot_0(n_i_7, v_7)), (0.0f)));
    bool _S654 = (material_13.velvet) > 0.0f;
    float f_0;
    if(_S654)
    {
        float _S655 = (F32_max((material_13.sheen_roughness), (0.00999999977648258f)));
        float _S656 = _S655 * _S655;
        float _S657 = (F32_max((1.0f - _S651 * _S651), (0.0000152587890625f)));
        float _S658 = (F32_exp((- _S651 * _S651 / (_S657 * _S656)))) / (3.14159274101257324f * _S656 * _S657 * _S657) * (F32_min((1.0f), (2.0f * _S651 * (F32_min((_S652), (_S653))) / (F32_max(((F32_abs((dot_0(h_4, v_7))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S652 * _S653), (0.0000152587890625f)));
        f_0 = _S658;
    }
    else
    {
        float _S659 = 1.0f / (F32_max((material_13.sheen_roughness), (0.05000000074505806f)));
        float _S660 = (2.0f + _S659) * (F32_pow(((F32_max((1.0f - _S651 * _S651), (0.0f)))), (0.5f * _S659))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S652 + _S653 - _S652 * _S653)), (0.0000152587890625f)));
        f_0 = _S660;
    }
    return w_9.sheen * make_float3 (f_0 * _S652 * 2.0f * 3.14159274101257324f / w_9.p_sheen_velvet);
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
    float _S661 = (F32_max((1.0f - (t_1 - a_3) / (F32_max((s_0), (0.0000152587890625f)))), (0.0f)));
    bool _S662 = t_1 < a_3;
    float _S663 = _slang_select(_S662, 1.0f,_S661);
    return _S663;
}

__device__ __forceinline__ float toonIntegral(float t_2, float a_4, float s_1, bool glossy_0)
{
    float _S664 = (F32_min((t_2), (a_4)));
    float _S665 = (F32_sin((_S664)));
    float _S666 = _S665 * _S665 / 2.0f;
    float _S667 = 1.0f - (F32_cos((_S664)));
    float _S668 = _slang_select(glossy_0, _S667,_S666);
    bool _S669 = t_2 > a_4;
    bool _S670;
    if(_S669)
    {
        _S670 = s_1 > 0.0f;
    }
    else
    {
        _S670 = false;
    }
    float integral_0;
    if(_S670)
    {
        if(glossy_0)
        {
            float _S671 = (F32_cos((a_4)));
            float _S672 = (F32_cos((t_2)));
            float integral_1 = _S668 + ((1.0f + a_4 / s_1) * (_S671 - _S672) - ((F32_sin((t_2))) - t_2 * _S672 - ((F32_sin((a_4))) - a_4 * _S671)) / s_1);
            integral_0 = integral_1;
        }
        else
        {
            float _S673 = 2.0f * a_4;
            float _S674 = (F32_cos((_S673)));
            float _S675 = 2.0f * t_2;
            float _S676 = (F32_cos((_S675)));
            float integral_2 = _S668 + ((1.0f + a_4 / s_1) * (_S674 - _S676) / 4.0f - ((F32_sin((_S675))) / 8.0f - t_2 * _S676 / 4.0f - ((F32_sin((_S673))) / 8.0f - a_4 * _S674 / 4.0f)) / s_1);
            integral_0 = integral_2;
        }
    }
    else
    {
        integral_0 = _S668;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_5, float s_2, float b_0, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S677;
    (&_S677)->glossy = glossy_1;
    (&_S677)->a = a_5;
    (&_S677)->s = s_2;
    (&_S677)->b = b_0;
    (&_S677)->norm = norm_0;
    (&_S677)->view = view_0;
    (&_S677)->axis = axis_0;
    return _S677;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_8, float3  n_i_8, BSDFMaterial material_14)
{
    float _S678 = material_14.toon.x;
    bool _S679 = _S678 < 0.0f;
    float _S680 = clamp_0(material_14.toon.y / _S678, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S681 = clamp_0(material_14.toon.z / _S678, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S682 = (F32_min((_S680 + _S681), (1.57079637050628662f)));
    float _S683 = dot_0(n_i_8, v_8);
    float _S684 = toonP((F32_acos(((F32_min((_S683), (1.0f)))))), _S680, _S681);
    float3  axis_1;
    if(_S679)
    {
        float3  _S685 = make_float3 (2.0f * _S683) * n_i_8 - v_8;
        float3  _S686 = ((((_S685)) * make_float3(rnorm3df(((_S685)).x, ((_S685)).y, ((_S685)).z))));
        axis_1 = _S686;
    }
    else
    {
        axis_1 = n_i_8;
    }
    float _S687 = toonIntegral(_S682, _S680, _S681, _S679);
    return ToonProfile_x24init_0(_S679, _S680, _S681, _S682, 6.28318548202514648f * _S687, _S684, axis_1);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_9, ToonProfile profile_1, Weights w_10)
{
    float _S688 = dot_0(n_i_9, l_3);
    float _S689 = dot_0(l_3, profile_1.axis);
    float _S690 = _slang_select(profile_1.glossy, _S689,_S688);
    float _S691 = (F32_acos((clamp_0(_S690, -1.0f, 1.0f))));
    float _S692 = toonP(_S691, profile_1.a, profile_1.s);
    float _S693 = w_10.p_toon * _S692;
    float _S694 = _slang_select(profile_1.glossy, 1.0f,_S688);
    float _S695 = _S693 * _S694 / profile_1.norm;
    bool _S696;
    if(profile_1.glossy)
    {
        _S696 = true;
    }
    else
    {
        _S696 = _S688 > 0.0f;
    }
    float _S697 = _slang_select(_S696, _S695,0.0f);
    return _S697;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_10, ToonProfile profile_2, Weights w_11)
{
    float _S698 = (F32_max((dot_0(n_i_10, l_4)), (0.0f)));
    float _S699 = _slang_select(profile_2.glossy, _S698,profile_2.view);
    return w_11.toon * make_float3 (_S699) / make_float3 (w_11.p_toon);
}

__device__ __forceinline__ float coatPDF(float3  v_9, float3  coat_h_3, CoatFrame coat_frame_4, Weights w_12)
{
    bool _S700 = !((coat_frame_4.alpha) > 0.0f);
    if(_S700)
    {
        return 0.0f;
    }
    float _S701 = dot_0(coat_frame_4.normal, v_9);
    float _S702 = smithG1(coat_frame_4.alpha, _S701);
    float _S703 = trowbridgeReitz(coat_frame_4.alpha, dot_0(coat_frame_4.normal, coat_h_3));
    return w_12.p_coat * (_S702 * _S703 / (4.0f * _S701));
}

__device__ __forceinline__ float3  coatBSDF(Weights w_13)
{
    return w_13.coat / make_float3 (w_13.p_coat);
}

__device__ __forceinline__ void BSDF(float3  in_dir_4, float3  out_dir_1, float3  n_8, BSDFMaterial material_15, float eta_i_4, float eta_o_3, bool refracted_5, Facets facets_0, FixedArray<float3 , 6>  * throughputs_0, FixedArray<float, 6>  * pdfs_0)
{
    float3  _S704 = negate_0(in_dir_4);
    float _S705 = dot_0(n_8, _S704);
    float _S706 = sign_0(_S705);
    float3  _S707 = n_8 * make_float3 (_S706);
    float _S708 = dot_0(_S707, out_dir_1);
    float _S709 = material_15.roughness;
    float _S710 = _S709 * _S709;
    AnisotropicFrame _S711 = anisotropicFrame(material_15, _S707);
    SheenProfile _S712 = sheenProfile(_S704, _S707, material_15);
    CoatFrame _S713 = coatFrame(material_15, _S707);
    float3  _S714 = coatSeries(_S713, material_15);
    float _S715 = rgb_to_greyscale(material_15.translucent);
    bool _S716 = _S715 > 0.0f;
    bool _S717 = (dot_0(n_8, out_dir_1) * _S705) < 0.0f;
    bool _S718 = (F32_abs((material_15.toon.x))) > 0.0f;
    float3  _S719 = facets_0.coat_h;
    bool _S720 = (dot_0(_S719, _S719)) > 0.0f;
    bool _S721;
    if(_S716)
    {
        _S721 = _S717;
    }
    else
    {
        _S721 = false;
    }
    bool _S722 = _S721 == refracted_5;
    bool _S723 = !refracted_5;
    if(_S723)
    {
        _S721 = _S718;
    }
    else
    {
        _S721 = false;
    }
    bool _S724;
    if(_S723)
    {
        _S724 = _S720;
    }
    else
    {
        _S724 = false;
    }
    float3  _S725 = make_float3 (0.0f);
    float3  ggx_n_1;
    if(refracted_5)
    {
        float3  _S726 = negate_0(make_float3 (eta_i_4) * _S704 + make_float3 (eta_o_3) * out_dir_1);
        float3  _S727 = ((((_S726)) * make_float3(rnorm3df(((_S726)).x, ((_S726)).y, ((_S726)).z))));
        float _S728 = sign_0(dot_0(_S727, _S707));
        float3  _S729 = _S727 * make_float3 (_S728);
        ggx_n_1 = _S729;
    }
    else
    {
        float3  _S730 = reflectedHalf(in_dir_4, out_dir_1);
        ggx_n_1 = _S730;
    }
    float3  _S731 = _slang_select(_S724, ggx_n_1,_S725);
    Weights _S732 = lobeWeights(in_dir_4, _S704, _S707, facets_0.h, facets_0.coat_h, ggx_n_1, _S731, _S711, _S712, _S713, _S714, material_15, eta_i_4, eta_o_3);
    FixedArray<float3 , 6>  _S733 = { { _S725, _S725, _S725, _S725, _S725, _S725 } };
    (*throughputs_0)[int(0)] = _S725;
    (*throughputs_0)[int(1)] = _S725;
    (*throughputs_0)[int(2)] = _S725;
    (*throughputs_0)[int(3)] = _S725;
    (*throughputs_0)[int(4)] = _S725;
    (*throughputs_0)[int(5)] = _S725;
    FixedArray<float, 6>  _S734 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
    (*pdfs_0)[int(0)] = 0.0f;
    (*pdfs_0)[int(1)] = 0.0f;
    (*pdfs_0)[int(2)] = 0.0f;
    (*pdfs_0)[int(3)] = 0.0f;
    (*pdfs_0)[int(4)] = 0.0f;
    (*pdfs_0)[int(5)] = 0.0f;
    bool _S735;
    if(_S722)
    {
        _S735 = (_S732.p_diffuse) > 0.0f;
    }
    else
    {
        _S735 = false;
    }
    if(_S735)
    {
        float _S736 = diffusePDF(_S708, (F32_abs((_S705))), material_15, _S732);
        (*pdfs_0)[int(0)] = _S736;
        float3  _S737 = diffuseBSDF(out_dir_1, _S707, material_15, _S732);
        (*throughputs_0)[int(0)] = _S737;
    }
    float _S738 = _slang_select(refracted_5, _S732.p_refract,_S732.p_reflect);
    bool _S739 = _S738 > 0.0f;
    if(_S739)
    {
        float _S740 = vndfPDF(_S704, ggx_n_1, _S707, (F32_abs((_S705))), _S710, _S711, _S732.v_dot_h);
        if(refracted_5)
        {
            float _S741 = refractPDF(dot_0(out_dir_1, ggx_n_1), _S740, _S732, eta_i_4, eta_o_3);
            (*pdfs_0)[int(1)] = _S741;
            float _S742 = maskingG1(out_dir_1, _S707, -1.0f, _S710, _S711);
            float3  _S743 = refractBSDF(_S742, material_15, _S732);
            (*throughputs_0)[int(1)] = _S743;
        }
        else
        {
            float _S744 = reflectPDF(_S740, _S732);
            (*pdfs_0)[int(2)] = _S744;
            float _S745 = maskingG1(out_dir_1, _S707, 1.0f, _S710, _S711);
            float3  _S746 = reflectBSDF(_S745, _S732);
            (*throughputs_0)[int(2)] = _S746;
        }
    }
    if(_S723)
    {
        _S735 = (_S732.p_sheen_velvet) > 0.0f;
    }
    else
    {
        _S735 = false;
    }
    if(_S735)
    {
        float _S747 = sheenVelvetPDF(_S708, (F32_abs((_S705))), _S732);
        (*pdfs_0)[int(3)] = _S747;
        float3  _S748 = sheenVelvetBSDF(out_dir_1, _S704, ggx_n_1, _S707, material_15, _S732);
        (*throughputs_0)[int(3)] = _S748;
    }
    if(_S721)
    {
        _S721 = (_S732.p_toon) > 0.0f;
    }
    else
    {
        _S721 = false;
    }
    if(_S721)
    {
        ToonProfile _S749 = toonProfile(_S704, _S707, material_15);
        float _S750 = toonPDF(out_dir_1, _S707, _S749, _S732);
        (*pdfs_0)[int(4)] = _S750;
        float3  _S751 = toonBSDF(out_dir_1, _S707, _S749, _S732);
        (*throughputs_0)[int(4)] = _S751;
    }
    if(_S724)
    {
        _S721 = (_S732.p_coat) > 0.0f;
    }
    else
    {
        _S721 = false;
    }
    if(_S721)
    {
        float _S752 = coatPDF(_S704, _S731, _S713, _S732);
        (*pdfs_0)[int(5)] = _S752;
        float3  _S753 = coatBSDF(_S732);
        (*throughputs_0)[int(5)] = _S753;
    }
    return;
}

__device__ uint droppedLobes(uint mask_0, BSDFMaterial material_16)
{
    uint _S754 = mask_0 & 4294967293U;
    bool _S755 = (material_16.ior) == 1.0f;
    uint _S756 = _slang_select(_S755, _S754,mask_0);
    return _S756;
}

static __device__ bool all_1(bool3  x_15)
{
    bool result_6 = true;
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
        if(result_6)
        {
            result_6 = (bool((_slang_vector_get_element(x_15, i_8))));
        }
        else
        {
            result_6 = false;
        }
        i_8 = i_8 + int(1);
    }
    return result_6;
}

static __device__ __noinline__ float3  skyColor_0(float3  dir_7, FixedArray<float3 , 6>  * terms_0, FixedArray<float, 6>  * pdfs_1, uint depth_1)
{
    float3  _S757 = make_float3 (0.0f);
    bool shaded_0 = false;
    float3  world_1 = _S757;
    uint i_9 = 0U;
    float3  color_1 = _S757;
    for(;;)
    {
        if(i_9 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S758 = ((*pdfs_1)[i_9]) > 0.0f;
        if(_S758)
        {
            bool _S759 = (fcptWorldReadsPath());
            bool _S760;
            if(_S759)
            {
                _S760 = true;
            }
            else
            {
                _S760 = !shaded_0;
            }
            bool shaded_1;
            float3  world_2;
            if(_S760)
            {
                bool _S761 = i_9 == 5U;
                uint _S762 = _slang_select(_S761, 5U,i_9);
                bool _S763 = i_9 == 4U;
                uint _S764 = _slang_select(_S763, 6U,_S762);
                bool _S765 = i_9 == 3U;
                uint _S766 = _slang_select(_S765, 4U,_S764);
                float3  _S767 = (fcptEnvMapSample((dir_7), (depth_1), (_S766)));
                world_2 = _S767;
                shaded_1 = true;
            }
            else
            {
                world_2 = world_1;
                shaded_1 = shaded_0;
            }
            float3  color_2 = color_1 + (*terms_0)[i_9] * world_2;
            shaded_0 = shaded_1;
            world_1 = world_2;
            color_1 = color_2;
        }
        uint i_10 = i_9 + 1U;
        i_9 = i_10;
    }
    return color_1;
}

static __device__ __noinline__ float3  closuresSky_0(float3  in_dir_5, float3  dir_8, float3  smooth_n_2, float3  geometry_n_1, uint offset_1, uint count_2, float wavelength_3, float blur_1, uint mask_1, float eta_i_5, float eta_o_4, bool is_inside_2, uint random_state_6, float pdf_1, uint depth_2)
{
    float3  _S768;
    uint i_11;
    float density_0;
    FixedArray<float3 , 6>  terms_1;
    FixedArray<float, 6>  pdfs_2;
    bool _S769 = wrongSide_0(is_inside_2, false, dir_8, geometry_n_1);
    for(;;)
    {
        float3  _S770 = make_float3 (0.0f);
        _S768 = _S770;
        FixedArray<float3 , 6>  _S771 = { { _S770, _S770, _S770, _S770, _S770, _S770 } };
        terms_1[int(0)] = _S770;
        terms_1[int(1)] = _S770;
        terms_1[int(2)] = _S770;
        terms_1[int(3)] = _S770;
        terms_1[int(4)] = _S770;
        terms_1[int(5)] = _S770;
        FixedArray<float, 6>  _S772 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S773 = (fkClosureWeight((offset_1), (k_3)));
            float total_1 = total_0 + _S773;
            uint k_4 = k_3 + 1U;
            k_3 = k_4;
            total_0 = total_1;
        }
        bool _S774 = !(total_0 > 0.0f);
        if(_S774)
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
            BSDFMaterial _S775 = (fkClosureMaterial((offset_1), (k_3)));
            BSDFMaterial _S776 = pathMaterial(_S775, wavelength_3);
            BSDFMaterial _S777 = blurred(_S776, blur_1);
            Facets _S778 = drawFacets(in_dir_5, smooth_n_2, _S777, random_state_6);
            FixedArray<float3 , 6>  throughputs_1;
            FixedArray<float, 6>  lp_0;
            BSDF(in_dir_5, dir_8, smooth_n_2, _S777, eta_i_5, eta_o_4, _S769, _S778, &throughputs_1, &lp_0);
            float _S779 = (fkClosureWeight((offset_1), (k_3)));
            uint _S780 = droppedLobes(mask_1, _S777);
            i_11 = 0U;
            density_0 = density_1;
            for(;;)
            {
                if(i_11 < 6U)
                {
                }
                else
                {
                    break;
                }
                bool _S781 = (lp_0[i_11]) > 0.0f;
                if(_S781)
                {
                    float3  _S782 = make_float3 (_S779) * throughputs_1[i_11] * make_float3 (lp_0[i_11]);
                    bool _S783 = ((_S780 >> i_11) & 1U) == 1U;
                    float3  _S784 = _slang_select(_S783, _S770,_S782);
                    float3  _S785 = terms_1[i_11] + _S784;
                    terms_1[i_11] = _S785;
                    float _S786 = _S779 / total_0 * lp_0[i_11];
                    float _S787 = pdfs_2[i_11] + _S786;
                    pdfs_2[i_11] = _S787;
                    float density_2 = density_0 + _S786;
                    density_0 = density_2;
                }
                else
                {
                }
                uint i_12 = i_11 + 1U;
                i_11 = i_12;
            }
            uint k_5 = k_3 + 1U;
            k_3 = k_5;
            density_1 = density_0;
        }
        density_0 = density_1;
        break;
    }
    i_11 = 0U;
    float3  f_1 = _S768;
    for(;;)
    {
        if(i_11 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S788 = (pdfs_2[i_11]) > 0.0f;
        if(_S788)
        {
            float3  _S789 = terms_1[i_11] / make_float3 (density_0 + pdf_1);
            terms_1[i_11] = _S789;
            float3  f_2 = f_1 + terms_1[i_11];
            f_1 = f_2;
        }
        uint i_13 = i_11 + 1U;
        i_11 = i_13;
    }
    bool _S790 = (fcptWorldReadsPath());
    bool _S791;
    if(_S790)
    {
        _S791 = !all_1(f_1 == _S768);
    }
    else
    {
        _S791 = false;
    }
    if(_S791)
    {
        FixedArray<float3 , 6>  _S792 = terms_1;
        FixedArray<float, 6>  _S793 = pdfs_2;
        float3  _S794 = skyColor_0(dir_8, &_S792, &_S793, depth_2);
        return _S794;
    }
    return f_1;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_6, float3  dir_9, FKSurface * surface_1, BSDFMaterial * material_17, float2  eta_1, bool is_inside_3, Facets * facets_1, float pdf_2, uint mask_2, FixedArray<float3 , 6>  * terms_2, FixedArray<float, 6>  * pdfs_3)
{
    bool _S795 = wrongSide_0(is_inside_3, false, dir_9, surface_1->geometry_n);
    BSDF(in_dir_6, dir_9, surface_1->smooth_n, *material_17, eta_1.x, eta_1.y, _S795, *facets_1, terms_2, pdfs_3);
    float3  _S796 = make_float3 (0.0f);
    uint _S797 = droppedLobes(mask_2, *material_17);
    uint i_14 = 0U;
    float3  f_3 = _S796;
    for(;;)
    {
        if(i_14 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S798 = ((*pdfs_3)[i_14]) > 0.0f;
        if(_S798)
        {
            float3  _S799 = (*terms_2)[i_14] * make_float3 ((*pdfs_3)[i_14]) / make_float3 ((*pdfs_3)[i_14] + pdf_2);
            bool _S800 = ((_S797 >> i_14) & 1U) == 1U;
            float3  _S801 = _slang_select(_S800, _S796,_S799);
            (*terms_2)[i_14] = _S801;
            float3  f_4 = f_3 + (*terms_2)[i_14];
            f_3 = f_4;
        }
        uint i_15 = i_14 + 1U;
        i_14 = i_15;
    }
    return f_3;
}

static __device__ __forceinline__ SkySample sampleSky_0(FKRay * ray_0, FKSurface * surface_2, float wavelength_4, float blur_2, uint mask_3, float2  eta_2, bool is_inside_4, uint init_random_state_0, Facets * facets_2, ShadowContext * context_2)
{
    uint2  _S802 = (fcptEnvironmentCdfSize());
    uint2  _S803 = make_uint2 (1U, 0U);
    uint2  _S804 = _S802 - _S803;
    float2  _S805 = drawPair(init_random_state_0, 6U);
    float2  _S806 = drawPair(init_random_state_0, 7U);
    uint _S807 = _S804.x;
    uint _S808 = searchCDF_0(make_uint2 (_S807, 0U), make_uint2 (0U, 1U), _S804.y, _S805.x);
    uint _S809 = searchCDF_0(make_uint2 (0U, _S808), _S803, _S807, _S805.y);
    float2  _S810 = make_float2 ((float)_S804.x, (float)_S804.y);
    float2  _S811 = (make_float2 (float(_S809), float(_S808)) + _S806) / _S810 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S812 = _S811.y;
    float _S813 = (F32_sin((_S812)));
    float _S814 = _S811.x;
    float3  _S815 = skyFrame_0(make_float3 (_S813 * (F32_cos((_S814))), (F32_cos((_S812))), _S813 * (F32_sin((_S814)))));
    float _S816 = environmentPdf_0(_S815);
    bool _S817 = !(_S816 > 0.0f);
    if(_S817)
    {
        float3  _S818 = make_float3 (0.0f);
        return SkySample_x24init_0(_S815, _S818, _S818, init_random_state_0);
    }
    uint _S819 = surface_2->closure_count;
    bool _S820 = (surface_2->closure_count) >= 2U;
    float3  seen_1;
    if(_S820)
    {
        float3  _S821 = closuresSky_0(ray_0->unit_direction, _S815, surface_2->smooth_n, surface_2->geometry_n, surface_2->closure_offset, _S819, wavelength_4, blur_2, mask_3, eta_2.x, eta_2.y, is_inside_4, surface_2->random_state, _S816, context_2->depth + 1U);
        seen_1 = _S821;
    }
    else
    {
        BSDFMaterial _S822 = pathMaterial(surface_2->material, wavelength_4);
        BSDFMaterial _S823 = _S822;
        FixedArray<float3 , 6>  terms_3;
        FixedArray<float, 6>  pdfs_4;
        float3  _S824 = skyLobes_0(ray_0->unit_direction, _S815, surface_2, &_S823, eta_2, is_inside_4, facets_2, _S816, mask_3, &terms_3, &pdfs_4);
        bool _S825 = (fcptWorldReadsPath());
        bool _S826;
        if(_S825)
        {
            _S826 = !all_1(_S824 == make_float3 (0.0f));
        }
        else
        {
            _S826 = false;
        }
        if(_S826)
        {
            uint _S827 = context_2->depth + 1U;
            FixedArray<float3 , 6>  _S828 = terms_3;
            FixedArray<float, 6>  _S829 = pdfs_4;
            float3  _S830 = skyColor_0(_S815, &_S828, &_S829, _S827);
            seen_1 = _S830;
        }
        else
        {
            seen_1 = _S824;
        }
    }
    float3  _S831 = make_float3 (0.0f);
    bool _S832 = all_1(seen_1 == _S831);
    if(_S832)
    {
        return SkySample_x24init_0(_S815, _S831, _S831, init_random_state_0);
    }
    float3  _S833 = skyRadiance_0(ray_0->origin, surface_2, is_inside_4, _S815, context_2, init_random_state_0);
    return SkySample_x24init_0(_S815, _S833, seen_1 * _S833, init_random_state_0);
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

static __device__ float3  hairLight_0(FKSurface * surface_3, float3  in_dir_7, TreeSample * light_1, bool competing_0)
{
    SampleBSDF _S834 = (fcptConnectHair((surface_3->hair), ((&surface_3->material)->albedo), ((&surface_3->material)->specular_tint), (in_dir_7), (light_1->dir)));
    float3  _S835 = _S834.throughput * make_float3 (_S834.pdf);
    float _S836 = light_1->density;
    float _S837 = 1.0f + _S834.pdf * _S834.pdf / (light_1->density * light_1->density);
    bool _S838;
    if(competing_0)
    {
        _S838 = _S836 > 0.0f;
    }
    else
    {
        _S838 = false;
    }
    float _S839 = _slang_select(_S838, _S837,1.0f);
    return _S835 / make_float3 (_S839) * light_1->radiance;
}

__device__ __noinline__ Random draw(uint address_2, uint variable_2)
{
    uint _S840 = noiseTexel_0(address_2, variable_2);
    bool _S841 = (variable_2 & 2147483648U) != 0U;
    bool _S842 = _S840 == 4294967295U;
    if(_S842)
    {
        uint _S843 = stream(address_2, variable_2 & 2147483647U);
        Random _S844 = pcg(_S843);
        if(_S841)
        {
            Random _S845 = pcg(_S844.state);
            return Random_x24init_0(address_2, _S845.value);
        }
        return Random_x24init_0(address_2, _S844.value);
    }
    uint _S846 = _slang_select(_S841, 16U,0U);
    float _S847 = noiseValue_0(_S840 >> _S846);
    return Random_x24init_0(address_2, _S847);
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_10, float3  radiance_1, float density_3, uint random_state_7)
{
    TreeSample _S848;
    (&_S848)->dir = dir_10;
    (&_S848)->radiance = radiance_1;
    (&_S848)->density = density_3;
    (&_S848)->random_state = random_state_7;
    return _S848;
}

__device__ uint pickChild(LightNode first_2, LightNode second_1, float3  p_8, float3  normal_4, float * pick_0, float * probability_3)
{
    float _S849 = importance(first_2, p_8, normal_4);
    float _S850 = importance(second_1, p_8, normal_4);
    float2  _S851 = make_float2 (_S849, _S850);
    bool _S852 = _S849 == 0.0f;
    bool _S853;
    if(_S852)
    {
        _S853 = _S850 == 0.0f;
    }
    else
    {
        _S853 = false;
    }
    if(_S853)
    {
        return 2U;
    }
    float _S854 = _S849 + _S850;
    bool _S855 = _S850 > 0.0f;
    if(_S855)
    {
        _S853 = (*pick_0 * _S854) >= _S849;
    }
    else
    {
        _S853 = false;
    }
    uint _S856 = uint(_S853);
    float _S857 = (F32_min(((*pick_0 * _S854 - float(_S856) * _S849) / _slang_vector_get_element(_S851, _S856)), (0.99999994039535522f)));
    *pick_0 = _S857;
    float _S858 = *probability_3 * (_slang_vector_get_element(_S851, _S856) / _S854);
    *probability_3 = _S858;
    return _S856;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_9, float u1_0, float u2_0)
{
    float3  _S859 = center_1 - p_9;
    float _S860 = radius_1 * radius_1 / dot_0(_S859, _S859);
    float _S861 = u1_0 * _S860 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S860), (0.0f)))))));
    float _S862 = 2.0f * u1_0;
    bool _S863 = _S860 >= 1.0f;
    float _S864 = _slang_select(_S863, _S862,_S861);
    float _S865 = (F32_sqrt(((F32_max((_S864 * (2.0f - _S864)), (0.0f))))));
    float _S866 = 6.28318548202514648f * u2_0;
    float3  _S867 = make_float3 (_S865 * (F32_cos((_S866))), 1.0f - _S864, _S865 * (F32_sin((_S866))));
    float3  _S868 = ((((_S859)) * make_float3(rnorm3df(((_S859)).x, ((_S859)).y, ((_S859)).z))));
    float3  _S869 = tangentToWorld(_S867, _S868);
    return _S869;
}

__device__ float3  pointLightRadiance(float3  color_3, float intensity_0, float radius_2)
{
    return color_3 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S870 = center_2 - ray_1->origin;
    float3  _S871 = ray_1->unit_direction;
    float _S872 = dot_0(_S870, ray_1->unit_direction);
    float3  _S873 = _S870 - make_float3 (_S872) * _S871;
    float _S874 = dot_0(_S873, _S873);
    float _S875 = radius_3 * radius_3;
    bool _S876 = _S874 > _S875;
    if(_S876)
    {
        return 4.294967296e+09f;
    }
    float _S877 = (F32_sqrt((_S875 - _S874)));
    float _S878 = _S872 - _S877;
    float _S879 = _S872 + _S877;
    bool _S880 = _S878 > 0.0000152587890625f;
    bool _S881;
    if(_S880)
    {
        _S881 = _S878 < max_len_0;
    }
    else
    {
        _S881 = false;
    }
    if(_S881)
    {
        return _S878;
    }
    bool _S882 = _S879 > 0.0000152587890625f;
    if(_S882)
    {
        _S881 = _S879 < max_len_0;
    }
    else
    {
        _S881 = false;
    }
    if(_S881)
    {
        return _S879;
    }
    return 4.294967296e+09f;
}

static __device__ float3  mul_0(float3  left_2, Matrix<float, 3, 3>  right_1)
{
    float3  result_7;
    int j_1 = int(0);
    for(;;)
    {
        if(j_1 < int(3))
        {
        }
        else
        {
            break;
        }
        int i_16 = int(0);
        float sum_0 = 0.0f;
        for(;;)
        {
            if(i_16 < int(3))
            {
            }
            else
            {
                break;
            }
            float sum_1 = sum_0 + _slang_vector_get_element(left_2, i_16) * _slang_vector_get_element(right_1.rows[i_16], j_1);
            i_16 = i_16 + int(1);
            sum_0 = sum_1;
        }
        *_slang_vector_get_element_ptr(&result_7, j_1) = sum_0;
        j_1 = j_1 + int(1);
    }
    return result_7;
}

static __device__ float3  emitted_0(float3  emissive_0, float3  dir_11, float3  n_9)
{
    float _S883 = sign_0(dot_0(- dir_11, n_9));
    float3  _S884 = emissive_0 * make_float3 ((F32_max((_S883), (0.0f))));
    bool _S885 = ((true));
    float3  _S886 = _slang_select(_S885, emissive_0,_S884);
    return _S886;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_3, float3  geometry_n_2, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S887 = draw(init_random_state_1, 4U);
    float3  _S888 = make_float3 (0.0f);
    TreeSample _S889 = TreeSample_x24init_0(_S888, _S888, 0.0f, init_random_state_1);
    TreeSample sample_0 = _S889;
    float3  _S890 = _slang_select(sided_0, _S888,smooth_n_3);
    float3  _S891 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_3;
    float pick_1 = _S887.value;
    float probability_4 = 1.0f;
    uint n_10 = 0U;
    for(;;)
    {
        uint4  _S892 = (fcptLightNode((n_10)));
        if((_S892.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S893 = (fcptLightSecond((n_10)));
        uint _S894 = n_10 + 1U;
        LightNode _S895 = (fcptLightBounds((_S894)));
        LightNode _S896 = (fcptLightBounds((_S893)));
        uint _S897 = pickChild(_S895, _S896, origin_4, _S890, &pick_1, &probability_4);
        bool _S898 = _S897 > 1U;
        if(_S898)
        {
            return sample_0;
        }
        bool _S899 = _S897 == 1U;
        uint _S900 = _slang_select(_S899, _S893,_S894);
        n_10 = _S900;
    }
    bool _S901 = n_10 == 0U;
    bool _S902;
    if(_S901)
    {
        LightNode _S903 = (fcptLightBounds((0U)));
        float _S904 = importance(_S903, origin_4, _S890);
        _S902 = !(_S904 > 0.0f);
    }
    else
    {
        _S902 = false;
    }
    if(_S902)
    {
        return sample_0;
    }
    uint4  _S905 = (fcptLightNode((n_10)));
    bool _S906 = (fcptLampsUsed());
    if(_S906)
    {
        _S902 = (_S905.x) == 2U;
    }
    else
    {
        _S902 = false;
    }
    uint _S907 = _S905.w;
    bool _S908 = (fcptLampsUsed());
    uint _S909 = _slang_select(_S908, _S907,0U);
    float2  _S910 = make_float2 (0.0f);
    FKHit _S911 = Hit_x24init_0(_S910, 4294967295U, 0U, 0U, 0.0f);
    bool _S912;
    if(_S902)
    {
        _S912 = _S909 == 0U;
    }
    else
    {
        _S912 = false;
    }
    float3  start_2;
    float3  lift_n_0;
    float3  shadow_1;
    float3  emitter_point_0;
    FKHit emitter_0;
    if(_S912)
    {
        uint _S913 = _S905.y;
        FKLight _S914 = (fcptLight((_S913)));
        if(sided_0)
        {
            float _S915 = sign_0(dot_0(geometry_n_2, _S914.position - origin_4));
            float3  lift_n_1 = smooth_n_3 * make_float3 (_S915);
            float3  _S916 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            start_2 = _S916;
            lift_n_0 = lift_n_1;
        }
        else
        {
            start_2 = _S891;
            lift_n_0 = smooth_n_3;
        }
        bool _S917 = (_S914.variance) == 0.0f;
        if(_S917)
        {
            float3  _S918 = _S914.position - start_2;
            float3  _S919 = ((((_S918)) * make_float3(rnorm3df(((_S918)).x, ((_S918)).y, ((_S918)).z))));
            (&sample_0)->dir = _S919;
            float3  _S920 = _S914.color * make_float3 (_S914.intensity) / make_float3 (dot_0(_S918, _S918) * probability_4);
            (&sample_0)->radiance = _S920;
            shadow_1 = _S918;
            emitter_0 = _S911;
            emitter_point_0 = _S888;
        }
        else
        {
            float2  _S921 = drawPair(init_random_state_1, 5U);
            float3  _S922 = sampleSphere(_S914.position, _S914.variance, start_2, _S921.x, _S921.y);
            (&sample_0)->dir = _S922;
            float _S923 = sphereDensity(_S914.position, _S914.variance, start_2);
            float _S924 = probability_4 * _S923;
            (&sample_0)->density = _S924;
            float3  _S925 = pointLightRadiance(_S914.color, _S914.intensity, _S914.variance);
            float3  _S926 = _S925 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S926;
            FKRay _S927 = Ray_x24init_0(start_2, (&sample_0)->dir);
            float _S928 = raySphere_0(_S914.position, _S914.variance, &_S927, 4.294967296e+09f);
            float3  shadow_2 = (&sample_0)->dir * make_float3 (_S928);
            FKHit _S929 = Hit_x24init_0(_S910, _S913, 0U, 1U, 0.0f);
            float3  _S930 = start_2 + shadow_2;
            shadow_1 = shadow_2;
            emitter_0 = _S929;
            emitter_point_0 = _S930;
        }
    }
    else
    {
        bool _S931 = !_S902;
        uint triangle_index_3;
        if(_S931)
        {
            uint _S932 = (fcptTriangleOffset((_S905.y)));
            uint _S933 = _S932 + _S905.z;
            triangle_index_3 = _S933;
        }
        else
        {
            triangle_index_3 = 4294967295U;
        }
        bool _S934 = _S909 == 3U;
        if(_S934)
        {
            _S912 = sided_0;
        }
        else
        {
            _S912 = false;
        }
        if(_S912)
        {
            FKLight _S935 = (fcptLight((_S905.y)));
            float _S936 = sign_0(dot_0(geometry_n_2, _S935.position - origin_4));
            float3  lift_n_2 = smooth_n_3 * make_float3 (_S936);
            float3  _S937 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            start_2 = _S937;
            lift_n_0 = lift_n_2;
        }
        else
        {
            start_2 = _S891;
            lift_n_0 = smooth_n_3;
        }
        Matrix<float, 3, 3>  _S938 = lightShape_0(_S905, triangle_index_3, _S909, start_2);
        float2  _S939 = drawPair(init_random_state_1, 5U);
        float _S940 = (F32_sqrt((_S939.x)));
        float _S941 = _S939.y;
        float2  _S942 = make_float2 (_S940 * (1.0f - _S941), _S940 * _S941);
        bool _S943 = _S909 == 1U;
        float2  uv_1;
        if(_S943)
        {
            float2  _S944 = make_float2 (2.0f) * _S939 - make_float2 (1.0f);
            uv_1 = _S944;
        }
        else
        {
            bool _S945 = _S909 >= 2U;
            if(_S945)
            {
                float _S946 = 6.28318548202514648f * _S941;
                float2  _S947 = make_float2 (_S940) * make_float2 ((F32_cos((_S946))), (F32_sin((_S946))));
                uv_1 = _S947;
            }
            else
            {
                uv_1 = _S942;
            }
        }
        float _S948 = 1.0f - uv_1.x - uv_1.y;
        float _S949 = 1.0f - _S940;
        bool _S950 = _S909 == 0U;
        float _S951 = _slang_select(_S950, _S949,_S948);
        float3  _S952 = mul_0(make_float3 (_S951, uv_1.x, uv_1.y), _S938);
        float3  _S953 = cross_0(_S938.rows[int(1)] - _S938.rows[int(0)], _S938.rows[int(2)] - _S938.rows[int(0)]);
        if(_S902)
        {
            _S912 = !((dot_0(_S953, _S952 - origin_4)) > 0.0f);
        }
        else
        {
            _S912 = false;
        }
        if(_S912)
        {
            return sample_0;
        }
        if(sided_0)
        {
            float _S954 = sign_0(dot_0(geometry_n_2, _S952 - origin_4));
            float3  _S955 = smooth_n_3 * make_float3 (_S954);
            float3  _S956 = _slang_select(_S934, lift_n_0,_S955);
            float3  _S957 = origin_4 + make_float3 (geometry_offset_1) * _S956;
            start_2 = _S957;
            lift_n_0 = _S956;
        }
        else
        {
            bool _S958 = !((dot_0(smooth_n_3, _S952 - origin_4)) > 0.0f);
            if(_S958)
            {
                return sample_0;
            }
        }
        FKHit _S959 = Hit_x24init_0(uv_1, _S905.y, triangle_index_3, uint(_S902), 0.0f);
        float3  _S960 = _S952 - start_2;
        float3  _S961 = ((((_S960)) * make_float3(rnorm3df(((_S960)).x, ((_S960)).y, ((_S960)).z))));
        (&sample_0)->dir = _S961;
        float _S962 = probability_4;
        float _S963 = _slang_select(_S943, 8.0f,1.0f);
        bool _S964 = _S909 >= 2U;
        float _S965 = _slang_select(_S964, 6.28318548202514648f,_S963);
        float _S966 = solidAngle(_S962, _S953 * make_float3 (_S965), _S960);
        (&sample_0)->density = _S966;
        shadow_1 = _S960;
        emitter_0 = _S959;
        emitter_point_0 = _S952;
    }
    FKHit _S967 = emitter_0;
    float3  _S968 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, init_random_state_1, &_S967);
    bool _S969 = (emitter_0.instance_index) != 4294967295U;
    if(_S969)
    {
        bool _S970 = (fcptShadowFirst());
        bool _S971 = !_S970;
        if(_S971)
        {
            _S902 = true;
        }
        else
        {
            _S902 = !all_1(_S968 == _S888);
        }
    }
    else
    {
        _S902 = false;
    }
    if(_S902)
    {
        FKSurface _S972 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (init_random_state_1), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S972.random_state;
        float3  _S973 = emitted_0(_S972.material.emissive, (&sample_0)->dir, _S972.smooth_n);
        float3  _S974 = _slang_select(_S972.skip, _S888,_S973);
        float3  _S975 = _S974 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S975;
    }
    float3  _S976 = (&sample_0)->radiance * _S968;
    bool _S977 = all_1(_S968 == _S888);
    float3  _S978 = _slang_select(_S977, _S888,_S976);
    (&sample_0)->radiance = _S978;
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
    float _S979 = 1.0f / (1.0f + b_1 / a_6 * (b_1 / a_6));
    bool _S980 = b_1 > 0.0f;
    float _S981 = _slang_select(_S980, _S979,1.0f);
    return _S981;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_0, float3  light_point_1)
{
    bool _S982 = vertex_0->none;
    if(_S982)
    {
        return 1.0f;
    }
    uint _S983 = (fcptLightSlot((*hit_0)));
    float _S984 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S983, light_point_1);
    float _S985 = powerHeuristic(vertex_0->pdf, _S984);
    return _S985;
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
    Domain _S986;
    (&_S986)->x0 = x0_0;
    (&_S986)->x1 = x1_0;
    (&_S986)->hit = *hit_1;
    (&_S986)->width = width_0;
    (&_S986)->spread = spread_0;
    (&_S986)->raster = raster_0;
    return _S986;
}

static __device__ bool nextPath_0(Selection * sel_0, float scale_3, float3  seen_2, Reservoir * r_2, Domain * path_1)
{
    Reservoir _S987 = (Reservoir{});
    *r_2 = _S987;
    float3  _S988 = make_float3 (0.0f);
    float2  _S989 = make_float2 (0.0f);
    FKHit _S990 = Hit_x24init_0(_S989, 0U, 0U, 0U, 0.0f);
    Domain _S991 = Domain_x24init_0(_S988, _S988, &_S990, 0.0f, 0.0f, _S989);
    *path_1 = _S991;
    float3  color_4 = seen_2;
    float w_14 = 1.0f;
    for(;;)
    {
        uint _S992 = (fcptSamples());
        float3  _S993 = color_4 + sel_0->glow / make_float3 (float(_S992));
        color_4 = _S993;
        fcptStorePathColor((sel_0->random_state), (make_float4 ((color_4 + sel_0->color).x, (color_4 + sel_0->color).y, (color_4 + sel_0->color).z, w_14)));
        sel_0->color = _S988;
        sel_0->glow = _S988;
        color_4 = _S988;
        uint _S994 = (fcptTakeItem());
        sel_0->random_state = _S994;
        bool _S995 = (sel_0->random_state) == 4294967295U;
        if(_S995)
        {
            return false;
        }
        uint2  _S996 = (fcptRenderSize());
        uint _S997 = _S996.x;
        uint _S998 = _S997 * _S996.y;
        uint _S999 = sel_0->random_state % _S998;
        uint _S1000 = _S999 % _S997;
        int _S1001 = int(_S1000);
        uint _S1002 = _S999 / _S997;
        int2  _S1003 = make_int2 (_S1001, int(_S1002));
        Domain dom_2 = _S991;
        bool _S1004 = (fcptCurrentDomain((_S1003), (&dom_2)));
        float _S1005 = _slang_select(_S1004, 1.0f,0.0f);
        uint _S1006 = (fcptFrame());
        uint _S1007 = sel_0->random_state / _S998;
        uint _S1008 = _S1006 + _S1007;
        bool _S1009 = _S1005 > 0.0f;
        bool _S1010;
        if(_S1009)
        {
            Domain _S1011 = dom_2;
            bool _S1012 = beginPath_0(_S1003, _S999, _S1008, &_S1011, scale_3, r_2, path_1, &color_4);
            _S1010 = _S1012;
        }
        else
        {
            _S1010 = false;
        }
        if(_S1010)
        {
            return true;
        }
        w_14 = _S1005;
    }
}

static __device__ bool regenerating_0(bool sums_0)
{
    bool _S1013;
    if(sums_0)
    {
        bool _S1014 = (fcptRegenerates());
        _S1013 = _S1014;
    }
    else
    {
        _S1013 = false;
    }
    if(_S1013)
    {
        uint _S1015 = (fcptSamples());
        _S1013 = _S1015 == 1U;
    }
    else
    {
        _S1013 = false;
    }
    return _S1013;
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
    Shift _S1016;
    (&_S1016)->f = f_5;
    (&_S1016)->jac = jac_0;
    return _S1016;
}

__device__ float3  pathColor(float3  f_6, float3  weight_0, float wavelength_5)
{
    bool _S1017 = wavelength_5 > 0.0f;
    if(_S1017)
    {
        float _S1018 = upsample(f_6, wavelength_5);
        return weight_0 * make_float3 (_S1018);
    }
    return f_6;
}

static __device__ uint extractBits_0(uint e_2, uint offset_2, uint count_3)
{
    return (e_2 >> offset_2) & ((1U << count_3) - 1U);
}

__device__ float3  safeDivide(float3  a_7, float3  b_2)
{
    float3  _S1019 = a_7 / b_2;
    float3  _S1020 = make_float3 (0.0f);
    bool3  _S1021 = b_2 == _S1020;
    float3  _S1022 = _slang_select(_S1021, _S1020,_S1019);
    return _S1022;
}

__device__ uint suffixBounces(uint counts_0, uint before_0, bool escaped_0, bool blurs_0)
{
    uint _S1023 = (counts_0 & 545392672U) >> 5U;
    uint _S1024 = _slang_select(escaped_0, _S1023,0U);
    uint _S1025 = (counts_0 & 3749574623U) - _S1024 - before_0;
    uint _S1026 = extractBits_0(before_0, 24U, 5U);
    uint _S1027 = insertBits_0(_S1025, _S1026, 24U, 5U);
    uint _S1028 = _slang_select(blurs_0, 1U,0U);
    uint _S1029 = insertBits_0(_S1027, _S1028, 31U, 1U);
    return _S1029;
}

__device__ Reservoir withEnd(Reservoir r_3, uint end_type_0, uint end_0, float3  f_7, uint counts_1)
{
    Reservoir candidate_0 = r_3;
    uint _S1030 = insertBits_0(r_3.path, end_0, 0U, 5U);
    uint _S1031 = insertBits_0(_S1030, end_type_0, 12U, 3U);
    (&candidate_0)->path = _S1031;
    (&candidate_0)->f = f_7;
    uint _S1032 = counts_1 & 8255455U;
    bool _S1033 = end_type_0 == 1U;
    bool _S1034;
    if(_S1033)
    {
        _S1034 = true;
    }
    else
    {
        _S1034 = end_type_0 == 2U;
    }
    if(_S1034)
    {
        _S1034 = true;
    }
    else
    {
        _S1034 = end_type_0 == 3U;
    }
    bool _S1035 = _S1032 == 0U;
    if(_S1035)
    {
        _S1034 = true;
    }
    else
    {
        if(_S1034)
        {
            _S1034 = (_S1032 & 4294700990U) == 0U;
        }
        else
        {
            _S1034 = false;
        }
        if(_S1034)
        {
            _S1034 = (_S1032 & (_S1032 - 1U)) == 0U;
        }
        else
        {
            _S1034 = false;
        }
    }
    uint _S1036 = _slang_select(_S1034, 1U,0U);
    uint _S1037 = insertBits_0(r_3.bounces, _S1036, 30U, 1U);
    (&candidate_0)->bounces = _S1037;
    return candidate_0;
}

static __device__ float3  abs_0(float3  x_16)
{
    float3  result_8;
    int i_17 = int(0);
    for(;;)
    {
        if(i_17 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_8, i_17) = (F32_abs((_slang_vector_get_element(x_16, i_17))));
        i_17 = i_17 + int(1);
    }
    return result_8;
}

__device__ float resamplingTarget(float3  f_8)
{
    float _S1038 = rgb_to_greyscale(abs_0(f_8));
    return _S1038;
}

static __device__ bool3  isfinite_0(float3  x_17)
{
    bool3  result_9;
    int i_18 = int(0);
    for(;;)
    {
        if(i_18 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_9, i_18) = (F32_isfinite((_slang_vector_get_element(x_17, i_18))));
        i_18 = i_18 + int(1);
    }
    return result_9;
}

__device__ float3  clampContribution(float3  color_5, float clamp_2)
{
    float3  _S1039 = make_float3 (0.0f);
    bool3  _S1040 = isfinite_0(color_5);
    float3  _S1041 = _slang_select(_S1040, color_5,_S1039);
    float _S1042 = (F32_abs((_S1041.x))) + (F32_abs((_S1041.y))) + (F32_abs((_S1041.z)));
    float _S1043 = 3.0f * clamp_2;
    float _S1044 = _S1043 / _S1042;
    bool _S1045 = clamp_2 > 0.0f;
    bool _S1046;
    if(_S1045)
    {
        _S1046 = _S1042 > _S1043;
    }
    else
    {
        _S1046 = false;
    }
    float _S1047 = _slang_select(_S1046, _S1044,1.0f);
    return _S1041 * make_float3 (_S1047);
}

__device__ void offer(Selection * sel_1, Reservoir candidate_1, float3  weight_1)
{
    float _S1048 = resamplingTarget(weight_1);
    bool _S1049 = _S1048 > 0.0f;
    bool _S1050;
    if(_S1049)
    {
        _S1050 = _S1048 < 3.00000000549775576e+38f;
    }
    else
    {
        _S1050 = false;
    }
    bool _S1051 = !_S1050;
    if(_S1051)
    {
        return;
    }
    uint _S1052 = extractBits_0(candidate_1.bounces, 30U, 1U);
    bool _S1053 = _S1052 == 1U;
    float _S1054 = sel_1->clamps.y;
    float _S1055 = sel_1->clamps.x;
    float _S1056 = _slang_select(_S1053, _S1055,_S1054);
    float3  clamped_0 = clampContribution(weight_1, _S1056);
    bool _S1057 = sel_1->sums;
    if(_S1057)
    {
        float3  _S1058 = sel_1->color + clamped_0;
        sel_1->color = _S1058;
        return;
    }
    float _S1059 = sel_1->w_sum + _S1048;
    sel_1->w_sum = _S1059;
    float3  _S1060 = sel_1->color + clamped_0;
    sel_1->color = _S1060;
    Random _S1061 = pcg(sel_1->random_state);
    sel_1->random_state = _S1061.state;
    bool _S1062 = (_S1061.value * sel_1->w_sum) <= _S1048;
    if(_S1062)
    {
        sel_1->r = candidate_1;
    }
    return;
}

static __device__ Shift escape_0(Reservoir * r_4, bool replay_0, uint stop_0, uint rc_0, uint end_1, uint end_type_1, float scale_4, uint strata_0, Reservoir * chain_0, float3  chain_throughput_0, uint b_3, FKRay * ray_2, float3  throughput_0, float density_4, Vertex * prev_0, NEEVertex * nee_vertex_0, float sky_pdf_0, float3  spectral_weight_0, float wavelength_6, uint counts_2, bool blurs_1, Selection * sel_2)
{
    Shift _S1063 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
    bool _S1064 = !nee_vertex_0->none;
    float _S1065 = _slang_select(_S1064, sky_pdf_0,0.0f);
    float3  _S1066 = ray_2->unit_direction;
    float _S1067 = escapeWeight_0(_S1065, ray_2->unit_direction);
    uint _S1068 = prev_0->lobe;
    bool _S1069 = (fcptFlagsEscapes());
    float3  _S1070 = environment_0(_S1066, b_3, (prev_0->lobe) | _slang_select(_S1069, 8U,0U));
    float3  _S1071 = pathColor(throughput_0 * _S1070, spectral_weight_0, wavelength_6);
    if(replay_0)
    {
        bool _S1072 = b_3 == stop_0;
        bool _S1073;
        if(_S1072)
        {
            _S1073 = rc_0 == 3U;
        }
        else
        {
            _S1073 = false;
        }
        if(_S1073)
        {
            return Shift_x24init_0(_S1071 * make_float3 (_S1067) / make_float3 (r_4->jac), density_4 / r_4->jac);
        }
        bool _S1074 = rc_0 == 0U;
        if(_S1074)
        {
            _S1073 = end_type_1 == 3U;
        }
        else
        {
            _S1073 = false;
        }
        if(_S1073)
        {
            _S1073 = b_3 == end_1;
        }
        else
        {
            _S1073 = false;
        }
        if(_S1073)
        {
            _S1073 = !prev_0->rough;
        }
        else
        {
            _S1073 = false;
        }
        if(_S1073)
        {
            return Shift_x24init_0(_S1071 * make_float3 (_S1067), 1.0f);
        }
        return _S1063;
    }
    Reservoir candidate_2 = *chain_0;
    uint _S1075 = chain_0->path;
    uint _S1076 = extractBits_0(chain_0->path, 10U, 2U);
    bool _S1077 = _S1076 == 1U;
    if(_S1077)
    {
        uint _S1078 = extractBits_0(_S1075, 5U, 5U);
        bool _S1079 = _S1078 == b_3;
        float _S1080 = _slang_select(_S1079, 1.0f,_S1067);
        float3  _S1081 = safeDivide(_S1071 * make_float3 (_S1080), chain_throughput_0);
        (&candidate_2)->radiance = _S1081;
        uint _S1082 = suffixBounces(counts_2, chain_0->bounces, true, blurs_1);
        (&candidate_2)->bounces = _S1082;
    }
    else
    {
        bool _S1083 = prev_0->rough;
        if(_S1083)
        {
            uint _S1084 = insertBits_0(strata_0, b_3 + 1U, 5U, 5U);
            uint _S1085 = insertBits_0(_S1084, 3U, 10U, 2U);
            uint _S1086 = insertBits_0(_S1085, _S1068, 15U, 3U);
            bool _S1087 = prev_0->inside;
            uint _S1088 = _slang_select(_S1087, 1U,0U);
            uint _S1089 = insertBits_0(_S1086, _S1088, 22U, 1U);
            (&candidate_2)->path = _S1089;
            (&candidate_2)->jac = prev_0->pdf;
            (&candidate_2)->dir = _S1066;
        }
    }
    float3  _S1090 = _S1071 * make_float3 (_S1067);
    Reservoir _S1091 = withEnd(candidate_2, 3U, b_3, _S1090, counts_2);
    offer(sel_2, _S1091, _S1090 * make_float3 (scale_4) / make_float3 (density_4));
    return _S1063;
}

__device__ Reservoir finalize(Selection sel_3, float c_2)
{
    Reservoir r_5 = sel_3.r;
    float _S1092 = resamplingTarget((&r_5)->f);
    float _S1093 = sel_3.w_sum / _S1092;
    bool _S1094 = _S1092 > 0.0f;
    float _S1095 = _slang_select(_S1094, _S1093,0.0f);
    (&r_5)->w = _S1095;
    (&r_5)->c = c_2;
    return r_5;
}

static __device__ void restir_initial_regen_0(uint3  global_invocation_id_0)
{
    uint2  _S1096 = uint2 {global_invocation_id_0.x, global_invocation_id_0.y};
    int2  _S1097 = make_int2 ((int)_S1096.x, (int)_S1096.y);
    float3  _S1098 = make_float3 (0.0f);
    float2  _S1099 = make_float2 (0.0f);
    FKHit _S1100 = Hit_x24init_0(_S1099, 0U, 0U, 0U, 0.0f);
    Domain _S1101 = Domain_x24init_0(_S1098, _S1098, &_S1100, 0.0f, 0.0f, _S1099);
    Domain dom_3 = _S1101;
    uint _S1102 = global_invocation_id_0.x;
    uint2  _S1103 = (fcptRenderSize());
    uint _S1104 = _S1102 + _S1103.x * global_invocation_id_0.y;
    bool _S1105 = (fcptCurrentDomain((_S1097), (&dom_3)));
    bool _S1106 = !_S1105;
    if(_S1106)
    {
        Reservoir _S1107 = (Reservoir{});
        fcptStoreReservoirInitial((_S1097), (_S1107), ((&dom_3)->hit));
        fcptStorePathColor((_S1104), (make_float4 (0.0f)));
        return;
    }
    uint _S1108 = (fcptFrame());
    uint _S1109 = hash(_S1108);
    uint _S1110 = stream(_S1109, _S1104);
    Selection _S1111 = (Selection{});
    Selection initial_0 = _S1111;
    (&initial_0)->random_state = _S1104;
    (&initial_0)->sums = true;
    float _S1112 = (fcptClampDirect());
    float _S1113 = (fcptClampIndirect());
    float2  _S1114 = make_float2 (_S1112, _S1113);
    uint _S1115 = (fcptSamples());
    float2  _S1116 = _S1114 / make_float2 (float(_S1115));
    (&initial_0)->clamps = _S1116;
    uint _S1117 = stream(_S1110, 0U);
    (&(&initial_0)->r)->seed = _S1117;
    FKHit _S1118 = (&dom_3)->hit;
    uint _S1119 = (fcptSamples());
    float _S1120 = 1.0f / float(_S1119);
    float3  seen_3 = _S1098;
    uint _S1121 = (fcptFrame());
    Domain _S1122 = dom_3;
    Reservoir r_6;
    Domain path_2;
    bool _S1123 = beginPath_0(_S1097, _S1104, _S1121, &_S1122, _S1120, &r_6, &path_2, &seen_3);
    bool _S1124;
    if(_S1123)
    {
        _S1124 = ((&(&initial_0)->r)->seed) == ((&r_6)->seed);
    }
    else
    {
        _S1124 = false;
    }
    FKHit hit_2;
    if(_S1124)
    {
        FKHit _S1125 = (&path_2)->hit;
        hit_2 = _S1125;
    }
    else
    {
        hit_2 = _S1118;
    }
    if(_S1123)
    {
        _S1124 = true;
    }
    else
    {
        bool _S1126 = nextPath_0(&initial_0, _S1120, seen_3, &r_6, &path_2);
        _S1124 = _S1126;
    }
    if(_S1124)
    {
        Shift _S1127 = (fcptWalkRegen((path_2), (r_6), (_S1120), (&initial_0)));
    }
    Reservoir _S1128 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S1097), (_S1128), (hit_2));
    return;
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_3, float3  origin_5, float3  smooth_n_4, float3  start_3)
{
    NEEVertex _S1129;
    (&_S1129)->none = none_0;
    (&_S1129)->pdf = pdf_3;
    (&_S1129)->origin = origin_5;
    (&_S1129)->smooth_n = smooth_n_4;
    (&_S1129)->start = start_3;
    return _S1129;
}

static __device__ Vertex Vertex_x24init_0(bool rough_1, uint lobe_1, float pdf_4, float cos_0, bool inside_0)
{
    Vertex _S1130;
    (&_S1130)->rough = rough_1;
    (&_S1130)->lobe = lobe_1;
    (&_S1130)->pdf = pdf_4;
    (&_S1130)->cos = cos_0;
    (&_S1130)->inside = inside_0;
    return _S1130;
}

__device__ uint noiseAddress(uint origin_6, uint bounce_0)
{
    uint2  _S1131 = make_uint2 (origin_6 & 2047U, (origin_6 >> 11U) & 2047U);
    uint _S1132 = 64U + bounce_0 * 17U;
    uint _S1133 = (fkBlueNoiseSize());
    uint2  _S1134 = noiseOffset(_S1132, _S1133);
    uint2  _S1135 = (_S1131 + _S1134) & make_uint2 (2047U);
    return ((_S1135.x) | ((_S1135.y) << 11U)) | ((origin_6 >> 22U) << 22U);
}

__device__ bool withinLimits(uint counts_3, uint limits_0)
{
    return (((limits_0 | 545392672U) - (counts_3 & 3749574623U)) & 545392672U) == 545392672U;
}

static __device__ float3  exp_0(float3  x_18)
{
    float3  result_10;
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
        *_slang_vector_get_element_ptr(&result_10, i_19) = (F32_exp((_slang_vector_get_element(x_18, i_19))));
        i_19 = i_19 + int(1);
    }
    return result_10;
}

static __device__ float3  flightWeight_0(float3  scatter_0, float3  extinction_0, float distance_1, bool scatters_0)
{
    float3  _S1136 = exp_0(- scatter_0 * make_float3 (distance_1));
    float3  _S1137 = make_float3 (3.0f) * exp_0(- extinction_0 * make_float3 (distance_1));
    float3  _S1138 = _S1137 / make_float3 (_S1136.x + _S1136.y + _S1136.z);
    float3  _S1139 = scatter_0 * _S1137 / make_float3 (dot_0(scatter_0, _S1136));
    float3  _S1140 = _slang_select(scatters_0, _S1139,_S1138);
    return _S1140;
}

static __device__ uint arrivalLobe_0(uint b_4, uint prev_lobe_0)
{
    bool _S1141 = b_4 > 0U;
    uint _S1142 = _slang_select(_S1141, prev_lobe_0,3U);
    return _S1142;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_1, uint depth_3, uint lobe_2, bool surface_4, float length_2, float width_1, FKHit * own_0, bool fiber_0)
{
    ShadowContext _S1143;
    (&_S1143)->extinction_behind = extinction_behind_0;
    (&_S1143)->extinction_front = extinction_front_0;
    (&_S1143)->fillings = fillings_0;
    (&_S1143)->side = side_1;
    (&_S1143)->depth = depth_3;
    (&_S1143)->lobe = lobe_2;
    (&_S1143)->surface = surface_4;
    (&_S1143)->length = length_2;
    (&_S1143)->width = width_1;
    (&_S1143)->own = *own_0;
    (&_S1143)->fiber = fiber_0;
    return _S1143;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1144 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1144)
    {
        return 0.07957746833562851f;
    }
    float _S1145 = g_0 * g_0;
    float _S1146 = 1.0f + _S1145 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1145) * 0.25f * 0.31830987334251404f / (_S1146 * (F32_sqrt((_S1146))));
}

__device__ bool blurs(float filter_0, float min_pdf_0)
{
    bool _S1147 = filter_0 < 4.294967296e+09f;
    bool _S1148;
    if(_S1147)
    {
        _S1148 = (filter_0 * min_pdf_0) < 1.0f;
    }
    else
    {
        _S1148 = false;
    }
    return _S1148;
}

__device__ float survivalProbability(float3  throughput_1, float density_5)
{
    return (F32_min(((F32_max(((F32_max((throughput_1.x), ((F32_max((throughput_1.y), (throughput_1.z)))))) / density_5), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_8)
{
    float2  _S1149 = drawPair(random_state_8, 11U);
    float _S1150 = 1.0f - 2.0f * _S1149.x;
    float _S1151 = (F32_sqrt(((F32_max((1.0f - _S1150 * _S1150), (0.0f))))));
    float _S1152 = 6.28318548202514648f * _S1149.y;
    return make_float3 (_S1151 * (F32_cos((_S1152))), _S1151 * (F32_sin((_S1152))), _S1150);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_12, uint random_state_9, float * pdf_5)
{
    bool _S1153 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1153)
    {
        *pdf_5 = 0.07957746833562851f;
        float3  _S1154 = isotropic_0(random_state_9);
        return _S1154;
    }
    float2  _S1155 = drawPair(random_state_9, 11U);
    float _S1156 = g_1 * g_1;
    float _S1157 = 2.0f * g_1;
    float _S1158 = (1.0f - _S1156) / (1.0f - g_1 + _S1157 * _S1155.x);
    float _S1159 = clamp_0((1.0f + _S1156 - _S1158 * _S1158) / _S1157, -1.0f, 1.0f);
    float _S1160 = (F32_sqrt(((F32_max((1.0f - _S1159 * _S1159), (0.0f))))));
    float _S1161 = 6.28318548202514648f * _S1155.y;
    float _S1162 = phaseHG_0(g_1, _S1159);
    *pdf_5 = _S1162;
    float3  _S1163 = tangentToWorld(make_float3 (_S1160 * (F32_cos((_S1161))), _S1159, _S1160 * (F32_sin((_S1161)))), dir_12);
    float3  _S1164 = ((((_S1163)) * make_float3(rnorm3df(((_S1163)).x, ((_S1163)).y, ((_S1163)).z))));
    return _S1164;
}

__device__ uint counted(uint counts_4, uint kind_0)
{
    uint _S1165 = 1U << kind_0;
    uint _S1166 = extractBits_0(counts_4, kind_0, 5U);
    bool _S1167 = _S1166 < 31U;
    uint _S1168 = _slang_select(_S1167, _S1165,0U);
    return counts_4 + _S1168;
}

__device__ uint taken(uint counts_5, uint kind_1)
{
    uint _S1169 = counted(counts_5 & 3749574623U, kind_1);
    return _S1169 | (32U << kind_1);
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_1, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_2, float velvet_0, float3  toon_2, float dispersion_0, float coat_3, float coat_roughness_0, float coat_ior_0, float3  coat_tint_0, float3  coat_normal_0)
{
    BSDFMaterial _S1170;
    (&_S1170)->albedo = albedo_1;
    (&_S1170)->emissive = emissive_1;
    (&_S1170)->roughness = roughness_0;
    (&_S1170)->metallic = metallic_0;
    (&_S1170)->transmission = transmission_0;
    (&_S1170)->ior = ior_1;
    (&_S1170)->absorption = absorption_0;
    (&_S1170)->specular_tint = specular_tint_0;
    (&_S1170)->specular_level = specular_level_0;
    (&_S1170)->translucent = translucent_0;
    (&_S1170)->sheen = sheen_2;
    (&_S1170)->sheen_roughness = sheen_roughness_0;
    (&_S1170)->anisotropy = anisotropy_0;
    (&_S1170)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1170)->tangent = tangent_2;
    (&_S1170)->velvet = velvet_0;
    (&_S1170)->toon = toon_2;
    (&_S1170)->dispersion = dispersion_0;
    (&_S1170)->coat = coat_3;
    (&_S1170)->coat_roughness = coat_roughness_0;
    (&_S1170)->coat_ior = coat_ior_0;
    (&_S1170)->coat_tint = coat_tint_0;
    (&_S1170)->coat_normal = coat_normal_0;
    return _S1170;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1171;
    (&_S1171)->scatter = scatter_1;
    (&_S1171)->extinction = extinction_1;
    (&_S1171)->g = g_2;
    return _S1171;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_5, float3  geometry_n_3, float geometry_offset_2, BSDFMaterial * material_18, bool skip_0, uint random_state_10, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0, uint closure_offset_0, uint closure_count_0)
{
    FKSurface _S1172;
    (&_S1172)->smooth_n = smooth_n_5;
    (&_S1172)->geometry_n = geometry_n_3;
    (&_S1172)->geometry_offset = geometry_offset_2;
    (&_S1172)->material = *material_18;
    (&_S1172)->skip = skip_0;
    (&_S1172)->random_state = random_state_10;
    (&_S1172)->coverage = coverage_0;
    (&_S1172)->encloses = encloses_0;
    (&_S1172)->volume = *volume_0;
    (&_S1172)->fills = fills_0;
    (&_S1172)->hair = hair_0;
    (&_S1172)->closure_offset = closure_offset_0;
    (&_S1172)->closure_count = closure_count_0;
    return _S1172;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_5, float u_1)
{
    float _S1173 = surface_5->coverage;
    bool _S1174 = u_1 < _S1173;
    if(_S1174)
    {
        return *surface_5;
    }
    float3  _S1175 = make_float3 (0.0f);
    float3  _S1176 = make_float3 (1.0f);
    BSDFMaterial _S1177 = Material_x24init_0(_S1175, _S1175, 0.0f, 0.0f, 0.0f, 0.0f, _S1175, _S1176, 1.0f, _S1175, _S1175, 0.5f, 0.0f, 0.0f, _S1175, 0.0f, _S1175, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1176, _S1175);
    BSDFMaterial material_19 = _S1177;
    (&material_19)->albedo = _S1176;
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
    bool _S1178 = transmission_1 > 0.0f;
    bool _S1179;
    if(_S1178)
    {
        _S1179 = true;
    }
    else
    {
        _S1179 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1180 = _slang_select(_S1179, 1.0f,-1.0f);
    return _S1180;
}

static __device__ bool arrivesBehind_0(float3  dir_13, float3  n_11)
{
    return (dot_0(dir_13, n_11)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_6, float3  dir_14)
{
    float3  _S1181 = surface_6->geometry_n;
    float _S1182 = facingSign((&surface_6->material)->transmission, surface_6->geometry_n, dir_14);
    FKSurface faced_0 = *surface_6;
    float3  _S1183 = surface_6->smooth_n * make_float3 (_S1182);
    (&faced_0)->smooth_n = _S1183;
    float3  _S1184 = _S1181 * make_float3 (_S1182);
    (&faced_0)->geometry_n = _S1184;
    return faced_0;
}

static __device__ float3  log_0(float3  x_19)
{
    float3  result_11;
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
        *_slang_vector_get_element_ptr(&result_11, i_20) = (F32_log((_slang_vector_get_element(x_19, i_20))));
        i_20 = i_20 + int(1);
    }
    return result_11;
}

__device__ float3  beerLambert(float distance_2, float3  absorption_1)
{
    float3  _S1185 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_2) * log_0(_S1185));
}

__device__ bool dispersive(BSDFMaterial material_20)
{
    bool _S1186 = (material_20.dispersion) > 0.0f;
    bool _S1187;
    if(_S1186)
    {
        _S1187 = (material_20.ior) != 1.0f;
    }
    else
    {
        _S1187 = false;
    }
    return _S1187;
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
        uint _S1188 = (low_1 + high_1 + 1U) / 2U;
        bool _S1189 = (WAVELENGTH_CDF_0[_S1188]) <= u_2;
        if(_S1189)
        {
            low_1 = _S1188;
        }
        else
        {
            uint _S1190 = _S1188 - 1U;
            high_1 = _S1190;
        }
    }
    uint _S1191 = low_1;
    float _S1192 = WAVELENGTH_CDF_0[low_1 + 1U] - WAVELENGTH_CDF_0[low_1];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_1) + (u_2 - WAVELENGTH_CDF_0[_S1191]) / _S1192), _S1192 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_7)
{
    float _S1193 = clamp_0((wavelength_7 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1194 = (U32_min((uint(_S1193)), (79U)));
    uint _S1195 = 3U * _S1194;
    float3  _S1196 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1195], WAVELENGTH_WEIGHTS_0[_S1195 + 1U], WAVELENGTH_WEIGHTS_0[_S1195 + 2U]);
    float3  _S1197 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1195 + 3U], WAVELENGTH_WEIGHTS_0[_S1195 + 4U], WAVELENGTH_WEIGHTS_0[_S1195 + 5U]);
    return _S1196 + (_S1197 - _S1196) * make_float3 (_S1193 - float(_S1194));
}

__device__ float blurOf(float filter_1, float min_pdf_1)
{
    float _S1198 = (F32_sqrt(((F32_sqrt((1.0f - filter_1 * min_pdf_1))) * 0.5f)));
    bool _S1199 = blurs(filter_1, min_pdf_1);
    float _S1200 = _slang_select(_S1199, _S1198,0.0f);
    return _S1200;
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_21)
{
    float _S1201 = rgb_to_greyscale(material_21->translucent);
    return _S1201 > 0.0f;
}

__device__ float dispersedIor(float ior_2, float dispersion_1, float wavelength_8)
{
    bool _S1202 = !(dispersion_1 > 0.0f);
    if(_S1202)
    {
        return ior_2;
    }
    float _S1203 = (ior_2 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    return ior_2 + _S1203 * (1.0f / (wavelength_8 * wavelength_8) - 2.89662933349609375f);
}

__device__ float2  vertexEta(BSDFMaterial material_22, float n_dot_v_0)
{
    bool _S1204 = n_dot_v_0 < 0.0f;
    float _S1205 = _slang_select(_S1204, material_22.ior,1.0f);
    float _S1206 = _slang_select(_S1204, 1.0f,material_22.ior);
    return make_float2 (_S1205, _S1206);
}

__device__ float2  wavelengthEta(BSDFMaterial material_23, float n_dot_v_1, float wavelength_9)
{
    BSDFMaterial refractive_0 = material_23;
    bool _S1207 = wavelength_9 > 0.0f;
    if(_S1207)
    {
        float _S1208 = dispersedIor(material_23.ior, material_23.dispersion, wavelength_9);
        (&refractive_0)->ior = _S1208;
    }
    float2  _S1209 = vertexEta(refractive_0, n_dot_v_1);
    return _S1209;
}

__device__ bool neeDecision(BSDFMaterial material_24, float n_dot_v_2, float eta_i_6, float eta_o_5)
{
    float _S1210 = fresnel((F32_abs((n_dot_v_2))), eta_i_6, eta_o_5);
    float3  _S1211 = mix_0(make_float3 (_S1210), material_24.albedo, material_24.metallic);
    float _S1212 = rgb_to_greyscale(_S1211);
    float _S1213 = (F32_max(((1.0f - _S1212) * (1.0f - material_24.metallic) * (1.0f - material_24.transmission)), (0.0f)));
    bool _S1214 = _S1213 > 0.03999999910593033f;
    bool _S1215;
    if(_S1214)
    {
        _S1215 = true;
    }
    else
    {
        _S1215 = (material_24.roughness) > 0.10000000149011612f;
    }
    return _S1215;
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
            BSDFMaterial _S1216 = (fkClosureMaterial((offset_3), (k_6)));
            BSDFMaterial _S1217 = pathMaterial(_S1216, wavelength_10);
            BSDFMaterial _S1218 = blurred(_S1217, blur_3);
            bool _S1219 = neeDecision(_S1218, n_dot_v_3, eta_i_7, eta_o_6);
            nee_0 = _S1219;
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
    MediumSides _S1220;
    (&_S1220)->behind = *behind_1;
    (&_S1220)->front = *front_0;
    (&_S1220)->fillings = fillings_1;
    (&_S1220)->face = face_1;
    return _S1220;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_7, FKMedium * medium_0, uint filling_0, float3  dir_15, FKMedium * outside_0)
{
    float3  _S1221 = surface_7->geometry_n;
    MediumSides _S1222 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_7->geometry_n);
    MediumSides sides_0 = _S1222;
    bool _S1223 = surface_7->encloses;
    if(_S1223)
    {
        (&sides_0)->behind = surface_7->volume;
        *&((&(&sides_0)->fillings)->x) = surface_7->fills;
        bool _S1224 = (dot_0(dir_15, _S1221)) > 0.0f;
        if(_S1224)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_8, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_16, uint depth_4, uint lobe_3, float length_3, float width_2, FKHit * own_1, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1225 = surface_8->geometry_n;
    ShadowContext _S1226 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_8->geometry_n, depth_4, lobe_3, true, length_3, width_2, own_1, fiber_1);
    bool _S1227 = surface_8->encloses;
    ShadowContext context_4;
    if(_S1227)
    {
        FKSurface faced_1 = *surface_8;
        float3  _S1228 = - _S1225;
        float3  _S1229 = _slang_select(turned_0, _S1228,_S1225);
        (&faced_1)->geometry_n = _S1229;
        FKMedium _S1230 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1231 = faced_1;
        FKMedium _S1232 = _S1230;
        MediumSides _S1233 = mediumSides_0(&_S1231, &_S1232, filling_1, dir_16, outside_1);
        ShadowContext _S1234 = ShadowContext_x24init_0(_S1233.behind.extinction, _S1233.front.extinction, _S1233.fillings, _S1225, depth_4, lobe_3, true, length_3, width_2, own_1, fiber_1);
        if(turned_0)
        {
            uint2  _S1235 = _S1233.fillings;
            ShadowContext _S1236 = ShadowContext_x24init_0(_S1233.front.extinction, _S1233.behind.extinction, uint2 {_S1235.y, _S1235.x}, _S1225, depth_4, lobe_3, true, length_3, width_2, own_1, fiber_1);
            context_4 = _S1236;
        }
        else
        {
            context_4 = _S1234;
        }
    }
    else
    {
        context_4 = _S1226;
    }
    return context_4;
}

__device__ __noinline__ float3  closuresBSDF(float3  in_dir_8, float3  out_dir_2, float3  n_12, uint offset_4, uint count_5, float wavelength_11, float blur_4, uint mask_4, float eta_i_8, float eta_o_7, bool refracted_6, uint random_state_11, float * density_6)
{
    float3  _S1237;
    uint i_21;
    FixedArray<float3 , 6>  terms_4;
    FixedArray<float, 6>  pdfs_5;
    for(;;)
    {
        float3  _S1238 = make_float3 (0.0f);
        _S1237 = _S1238;
        FixedArray<float3 , 6>  _S1239 = { { _S1238, _S1238, _S1238, _S1238, _S1238, _S1238 } };
        terms_4[int(0)] = _S1238;
        terms_4[int(1)] = _S1238;
        terms_4[int(2)] = _S1238;
        terms_4[int(3)] = _S1238;
        terms_4[int(4)] = _S1238;
        terms_4[int(5)] = _S1238;
        FixedArray<float, 6>  _S1240 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S1241 = (fkClosureWeight((offset_4), (k_8)));
            float total_3 = total_2 + _S1241;
            uint k_9 = k_8 + 1U;
            k_8 = k_9;
            total_2 = total_3;
        }
        bool _S1242 = !(total_2 > 0.0f);
        if(_S1242)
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
            BSDFMaterial _S1243 = (fkClosureMaterial((offset_4), (k_8)));
            BSDFMaterial _S1244 = pathMaterial(_S1243, wavelength_11);
            BSDFMaterial _S1245 = blurred(_S1244, blur_4);
            Facets _S1246 = drawFacets(in_dir_8, n_12, _S1245, random_state_11);
            FixedArray<float3 , 6>  throughputs_2;
            FixedArray<float, 6>  lp_1;
            BSDF(in_dir_8, out_dir_2, n_12, _S1245, eta_i_8, eta_o_7, refracted_6, _S1246, &throughputs_2, &lp_1);
            float _S1247 = (fkClosureWeight((offset_4), (k_8)));
            uint _S1248 = droppedLobes(mask_4, _S1245);
            i_21 = 0U;
            for(;;)
            {
                if(i_21 < 6U)
                {
                }
                else
                {
                    break;
                }
                bool _S1249 = (lp_1[i_21]) > 0.0f;
                if(_S1249)
                {
                    float3  _S1250 = make_float3 (_S1247) * throughputs_2[i_21] * make_float3 (lp_1[i_21]);
                    bool _S1251 = ((_S1248 >> i_21) & 1U) == 1U;
                    float3  _S1252 = _slang_select(_S1251, _S1238,_S1250);
                    float3  _S1253 = terms_4[i_21] + _S1252;
                    terms_4[i_21] = _S1253;
                    float _S1254 = _S1247 / total_2 * lp_1[i_21];
                    float _S1255 = pdfs_5[i_21] + _S1254;
                    pdfs_5[i_21] = _S1255;
                    float _S1256 = *density_6 + _S1254;
                    *density_6 = _S1256;
                }
                else
                {
                }
                uint i_22 = i_21 + 1U;
                i_21 = i_22;
            }
            uint k_10 = k_8 + 1U;
            k_8 = k_10;
        }
        break;
    }
    i_21 = 0U;
    float3  f_9 = _S1237;
    for(;;)
    {
        if(i_21 < 6U)
        {
        }
        else
        {
            break;
        }
        float3  f_10 = f_9 + terms_4[i_21];
        uint i_23 = i_21 + 1U;
        i_21 = i_23;
        f_9 = f_10;
    }
    return f_9;
}

static __device__ float3  closuresLight_0(float3  in_dir_9, TreeSample * light_2, FKSurface * surface_9, float wavelength_12, float blur_5, uint mask_5, float2  eta_3, bool competing_1)
{
    float3  _S1257 = light_2->dir;
    bool _S1258 = (dot_0(surface_9->geometry_n, - in_dir_9) * dot_0(surface_9->geometry_n, light_2->dir)) <= 0.0f;
    float density_7;
    float3  _S1259 = closuresBSDF(in_dir_9, _S1257, surface_9->smooth_n, surface_9->closure_offset, surface_9->closure_count, wavelength_12, blur_5, mask_5, eta_3.x, eta_3.y, _S1258, surface_9->random_state, &density_7);
    bool _S1260;
    if(competing_1)
    {
        _S1260 = (light_2->density) != 0.0f;
    }
    else
    {
        _S1260 = false;
    }
    float3  _S1261 = _S1259 * light_2->radiance;
    float _S1262 = light_2->density * light_2->density;
    float _S1263 = _S1262 / (_S1262 + density_7 * density_7);
    float _S1264 = _slang_select(_S1260, _S1263,1.0f);
    return _S1261 * make_float3 (_S1264);
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_10, TreeSample * light_3, float3  smooth_n_6, float3  geometry_n_4, BSDFMaterial * material_25, float eta_i_9, float eta_o_8, bool competing_2, Facets * facets_3, uint mask_6)
{
    float3  _S1265 = light_3->dir;
    bool _S1266 = (dot_0(geometry_n_4, - in_dir_10) * dot_0(geometry_n_4, light_3->dir)) <= 0.0f;
    FixedArray<float3 , 6>  throughputs_3;
    FixedArray<float, 6>  pdfs_6;
    BSDF(in_dir_10, _S1265, smooth_n_6, *material_25, eta_i_9, eta_o_8, _S1266, *facets_3, &throughputs_3, &pdfs_6);
    bool _S1267;
    if(competing_2)
    {
        _S1267 = (light_3->density) != 0.0f;
    }
    else
    {
        _S1267 = false;
    }
    float3  _S1268 = make_float3 (0.0f);
    uint _S1269 = droppedLobes(mask_6, *material_25);
    uint i_24 = 0U;
    float3  f_11 = _S1268;
    for(;;)
    {
        if(i_24 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1270 = (pdfs_6[i_24]) > 0.0f;
        bool _S1271;
        if(_S1270)
        {
            _S1271 = ((_S1269 >> i_24) & 1U) == 0U;
        }
        else
        {
            _S1271 = false;
        }
        if(_S1271)
        {
            float3  f_12;
            if(_S1267)
            {
                float _S1272 = light_3->density;
                float _S1273 = pdfs_6[i_24] / light_3->density;
                float3  f_13 = f_11 + throughputs_3[i_24] * make_float3 (pdfs_6[i_24]) / make_float3 (_S1272 * (1.0f + _S1273 * _S1273));
                f_12 = f_13;
            }
            else
            {
                float3  f_14 = f_11 + throughputs_3[i_24] * make_float3 (pdfs_6[i_24]);
                f_12 = f_14;
            }
            f_11 = f_12;
        }
        uint i_25 = i_24 + 1U;
        i_24 = i_25;
    }
    float3  _S1274 = f_11 * light_3->radiance;
    float3  _S1275 = _S1274 * make_float3 (light_3->density);
    float3  _S1276 = _slang_select(_S1267, _S1275,_S1274);
    return _S1276;
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_2, uint random_state_12, bool refracted_7, uint lobe_4, float pdf_6)
{
    SampleBSDF _S1277;
    (&_S1277)->unit_direction = unit_direction_1;
    (&_S1277)->throughput = throughput_2;
    (&_S1277)->random_state = random_state_12;
    (&_S1277)->refracted = refracted_7;
    (&_S1277)->lobe = lobe_4;
    (&_S1277)->pdf = pdf_6;
    return _S1277;
}

struct ClosurePick_0
{
    BSDFMaterial material_26;
    Facets facets_4;
    float total_4;
};

static __device__ ClosurePick_0 ClosurePick_x24init_0(BSDFMaterial * material_27, Facets * facets_5, float total_5)
{
    ClosurePick_0 _S1278;
    (&_S1278)->material_26 = *material_27;
    (&_S1278)->facets_4 = *facets_5;
    (&_S1278)->total_4 = total_5;
    return _S1278;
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
        float _S1279 = (fkClosureWeight((offset_5), (k_11)));
        float total_7 = total_6 + _S1279;
        uint k_12 = k_11 + 1U;
        k_11 = k_12;
        total_6 = total_7;
    }
    float3  _S1280 = make_float3 (0.0f);
    float3  _S1281 = make_float3 (1.0f);
    Facets _S1282 = Facets_x24init_0(_S1280, _S1280);
    BSDFMaterial _S1283 = Material_x24init_0(_S1280, _S1280, 0.0f, 0.0f, 0.0f, 0.0f, _S1280, _S1281, 1.0f, _S1280, _S1280, 0.5f, 0.0f, 0.0f, _S1280, 0.0f, _S1280, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1281, _S1280);
    Facets _S1284 = _S1282;
    ClosurePick_0 _S1285 = ClosurePick_x24init_0(&_S1283, &_S1284, 0.0f);
    ClosurePick_0 picked_0 = _S1285;
    (&picked_0)->total_4 = total_6;
    bool _S1286 = !(total_6 > 0.0f);
    if(_S1286)
    {
        return picked_0;
    }
    Random _S1287 = draw(random_state_13, 2147483650U);
    float _S1288 = _S1287.value * total_6;
    uint pick_2 = 0U;
    float u_3 = _S1288;
    for(;;)
    {
        uint _S1289 = pick_2 + 1U;
        if(_S1289 < count_6)
        {
        }
        else
        {
            break;
        }
        float _S1290 = (fkClosureWeight((offset_5), (pick_2)));
        bool _S1291 = !(u_3 >= _S1290);
        if(_S1291)
        {
            break;
        }
        float u_4 = u_3 - _S1290;
        pick_2 = _S1289;
        u_3 = u_4;
    }
    BSDFMaterial _S1292 = (fkClosureMaterial((offset_5), (pick_2)));
    BSDFMaterial _S1293 = pathMaterial(_S1292, wavelength_13);
    BSDFMaterial _S1294 = blurred(_S1293, blur_6);
    (&picked_0)->material_26 = _S1294;
    Facets _S1295 = drawFacets(in_dir_11, smooth_n_7, (&picked_0)->material_26, random_state_13);
    (&picked_0)->facets_4 = _S1295;
    return picked_0;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_10, float3  n_i_11, float n_i_dot_v_3, BSDFMaterial material_28, Weights w_15, uint random_state_14)
{
    float2  _S1296 = drawPair(random_state_14, 3U);
    float _S1297 = _S1296.x;
    float _S1298 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1297 * _S1297))))));
    float _S1299 = 6.28318548202514648f * _S1296.y;
    float3  _S1300 = tangentToWorld(make_float3 (_S1298 * (F32_cos((_S1299))), _S1297, _S1298 * (F32_sin((_S1299)))), n_i_11);
    float3  _S1301 = _S1300 + v_10;
    float3  _S1302 = ((((_S1301)) * make_float3(rnorm3df(((_S1301)).x, ((_S1301)).y, ((_S1301)).z))));
    float3  _S1303 = sheenVelvetBSDF(_S1300, v_10, _S1302, n_i_11, material_28, w_15);
    float _S1304 = sheenVelvetPDF(_S1297, n_i_dot_v_3, w_15);
    return SampleBSDF_x24init_0(_S1300, _S1303, random_state_14, false, 4U, _S1304);
}

__device__ __forceinline__ SampleBSDF coatSample(float3  in_dir_12, float3  v_11, float3  coat_h_4, CoatFrame coat_frame_5, Weights w_16, uint random_state_15)
{
    float3  _S1305 = reflect_0(in_dir_12, coat_h_4);
    float3  _S1306 = ((((_S1305)) * make_float3(rnorm3df(((_S1305)).x, ((_S1305)).y, ((_S1305)).z))));
    float3  _S1307 = coatBSDF(w_16);
    float _S1308 = coatPDF(v_11, coat_h_4, coat_frame_5, w_16);
    return SampleBSDF_x24init_0(_S1306, _S1307, random_state_15, false, 5U, _S1308);
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1309 = (F32_sqrt((random_1_0)));
    float _S1310 = 6.28318548202514648f * random_2_0;
    float _S1311 = _S1309 * (F32_cos((_S1310)));
    float _S1312 = _S1309 * (F32_sin((_S1310)));
    float _S1313 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1311 * _S1311 - _S1312 * _S1312))))));
    return make_float3 (_S1311, _S1313, _S1312);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_5, float3  n_i_12, float n_i_dot_v_4, BSDFMaterial material_29, Weights w_17, uint random_state_16)
{
    float2  _S1314 = drawPair(random_state_16, 3U);
    float3  _S1315 = sampleCosWeightedHemisphere(_S1314.x, _S1314.y);
    bool _S1316 = u_5 < (w_17.p_diffuse * w_17.translucent_share);
    float _S1317 = _S1315.y;
    float _S1318 = - _S1317;
    float _S1319 = _slang_select(_S1316, _S1318,_S1317);
    float3  _S1320 = tangentToWorld(make_float3 (_S1315.x, _S1319, _S1315.z), n_i_12);
    float3  _S1321 = diffuseBSDF(_S1320, n_i_12, material_29, w_17);
    float _S1322 = diffusePDF(_S1319, n_i_dot_v_4, material_29, w_17);
    return SampleBSDF_x24init_0(_S1320, _S1321, random_state_16, _S1316, 0U, _S1322);
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_13, ToonProfile profile_3, Weights w_18, uint random_state_17)
{
    float2  _S1323 = drawPair(random_state_17, 3U);
    float _S1324 = _S1323.x * profile_3.norm / 6.28318548202514648f;
    float core_0;
    if(profile_3.glossy)
    {
        float _S1325 = (F32_acos((clamp_0(1.0f - _S1324, -1.0f, 1.0f))));
        core_0 = _S1325;
    }
    else
    {
        float _S1326 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1324)))), (1.0f))))));
        core_0 = _S1326;
    }
    float _S1327 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1328 = core_0 < (profile_3.a);
    float _S1329 = _slang_select(_S1328, core_0,_S1327);
    float t_3 = _S1329;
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
        float _S1330 = toonP(t_3, profile_3.a, profile_3.s);
        float _S1331 = _S1330 * (F32_sin((t_3)));
        float _S1332 = (F32_cos((t_3)));
        float _S1333 = _slang_select(profile_3.glossy, 1.0f,_S1332);
        float _S1334 = _S1331 * _S1333;
        float _S1335 = toonIntegral(t_3, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1336 = (_S1335 - _S1324) / _S1334;
        bool _S1337 = _S1334 > 0.0f;
        float _S1338 = _slang_select(_S1337, _S1336,0.0f);
        float _S1339 = clamp_0(t_3 - _S1338, 0.0f, profile_3.b);
        int k_14 = k_13 + int(1);
        t_3 = _S1339;
        k_13 = k_14;
    }
    float _S1340 = 6.28318548202514648f * _S1323.y;
    float _S1341 = (F32_sin((t_3)));
    float3  _S1342 = tangentToWorld(make_float3 (_S1341 * (F32_cos((_S1340))), (F32_cos((t_3))), _S1341 * (F32_sin((_S1340)))), profile_3.axis);
    float3  _S1343 = toonBSDF(_S1342, n_i_13, profile_3, w_18);
    bool _S1344 = (dot_0(n_i_13, _S1342)) < 0.0f;
    float _S1345 = toonPDF(_S1342, n_i_13, profile_3, w_18);
    return SampleBSDF_x24init_0(_S1342, _S1343, random_state_17, _S1344, 6U, _S1345);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_2, float3  n_i_14, float alpha_7, AnisotropicFrame frame_5, BSDFMaterial material_30, Weights w_19, float pdf_h_2, float eta_i_10, float eta_o_9, uint random_state_18)
{
    float _S1346 = maskingG1(w_19.refracted, n_i_14, -1.0f, alpha_7, frame_5);
    float3  _S1347 = refractBSDF(_S1346, material_30, w_19);
    float _S1348 = refractPDF(dot_0(w_19.refracted, ggx_n_2), pdf_h_2, w_19, eta_i_10, eta_o_9);
    return SampleBSDF_x24init_0(w_19.refracted, _S1347, random_state_18, true, 1U, _S1348);
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_13, float3  ggx_n_3, float3  n_i_15, float alpha_8, AnisotropicFrame frame_6, Weights w_20, float pdf_h_3, uint random_state_19)
{
    float3  _S1349 = reflect_0(in_dir_13, ggx_n_3);
    float3  _S1350 = ((((_S1349)) * make_float3(rnorm3df(((_S1349)).x, ((_S1349)).y, ((_S1349)).z))));
    float _S1351 = maskingG1(_S1350, n_i_15, 1.0f, alpha_8, frame_6);
    float3  _S1352 = reflectBSDF(_S1351, w_20);
    float _S1353 = reflectPDF(pdf_h_3, w_20);
    return SampleBSDF_x24init_0(_S1350, _S1352, random_state_19, false, 2U, _S1353);
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_14, float3  n_13, BSDFMaterial material_31, float eta_i_11, float eta_o_10, Facets facets_6, uint random_init_0, float2  screen_space_0)
{
    float3  _S1354 = negate_0(in_dir_14);
    float _S1355 = dot_0(n_13, _S1354);
    float _S1356 = sign_0(_S1355);
    float3  n_i_16 = n_13 * make_float3 (_S1356);
    float _S1357 = (F32_abs((_S1355)));
    float _S1358 = material_31.roughness;
    float _S1359 = _S1358 * _S1358;
    AnisotropicFrame _S1360 = anisotropicFrame(material_31, n_i_16);
    SheenProfile _S1361 = sheenProfile(_S1354, n_i_16, material_31);
    CoatFrame _S1362 = coatFrame(material_31, n_i_16);
    float3  _S1363 = coatSeries(_S1362, material_31);
    Weights _S1364 = lobeWeights(in_dir_14, _S1354, n_i_16, facets_6.h, facets_6.coat_h, facets_6.h, facets_6.coat_h, _S1360, _S1361, _S1362, _S1363, material_31, eta_i_11, eta_o_10);
    Random _S1365 = draw(random_init_0, 2U);
    bool _S1366 = (_S1365.value) < (_S1364.p_sheen_velvet);
    if(_S1366)
    {
        SampleBSDF _S1367 = sheenVelvetSample(_S1354, n_i_16, _S1357, material_31, _S1364, _S1365.state);
        return _S1367;
    }
    float _S1368 = _S1365.value - _S1364.p_sheen_velvet;
    bool _S1369 = _S1368 < (_S1364.p_coat);
    if(_S1369)
    {
        SampleBSDF _S1370 = coatSample(in_dir_14, _S1354, facets_6.coat_h, _S1362, _S1364, _S1365.state);
        return _S1370;
    }
    float _S1371 = _S1368 - _S1364.p_coat;
    bool _S1372 = _S1371 < (_S1364.p_diffuse);
    if(_S1372)
    {
        SampleBSDF _S1373 = diffuseSample(_S1371, n_i_16, _S1357, material_31, _S1364, _S1365.state);
        return _S1373;
    }
    bool _S1374 = _S1371 < (_S1364.p_diffuse + _S1364.p_toon);
    if(_S1374)
    {
        ToonProfile _S1375 = toonProfile(_S1354, n_i_16, material_31);
        SampleBSDF _S1376 = toonSample(n_i_16, _S1375, _S1364, _S1365.state);
        return _S1376;
    }
    float _S1377 = vndfPDF(_S1354, facets_6.h, n_i_16, _S1357, _S1359, _S1360, _S1364.v_dot_h);
    bool _S1378 = (_S1371 - _S1364.p_toon) < (_S1364.p_diffuse + _S1364.p_refract);
    if(_S1378)
    {
        SampleBSDF _S1379 = refractSample(facets_6.h, n_i_16, _S1359, _S1360, material_31, _S1364, _S1377, eta_i_11, eta_o_10, _S1365.state);
        return _S1379;
    }
    SampleBSDF _S1380 = reflectSample(in_dir_14, facets_6.h, n_i_16, _S1359, _S1360, _S1364, _S1377, _S1365.state);
    return _S1380;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_15, float3  out_dir_3, float3  n_14, float eta_i_12, float eta_o_11)
{
    float3  _S1381 = negate_0(in_dir_15);
    float3  _S1382 = negate_0(make_float3 (eta_i_12) * _S1381 + make_float3 (eta_o_11) * out_dir_3);
    float3  _S1383 = ((((_S1382)) * make_float3(rnorm3df(((_S1382)).x, ((_S1382)).y, ((_S1382)).z))));
    float _S1384 = sign_0(dot_0(n_14, _S1381));
    float _S1385 = sign_0(dot_0(_S1382, n_14 * make_float3 (_S1384)));
    return _S1383 * make_float3 (_S1385);
}

static __device__ __noinline__ float closuresDensity_0(float3  in_dir_16, float3  out_dir_4, float3  n_15, uint offset_6, uint count_7, float wavelength_14, float blur_7, float eta_i_13, float eta_o_12, bool refracted_8, uint random_state_20)
{
    float density_8;
    FixedArray<float3 , 6>  terms_5;
    FixedArray<float, 6>  pdfs_7;
    for(;;)
    {
        float3  _S1386 = make_float3 (0.0f);
        FixedArray<float3 , 6>  _S1387 = { { _S1386, _S1386, _S1386, _S1386, _S1386, _S1386 } };
        terms_5[int(0)] = _S1386;
        terms_5[int(1)] = _S1386;
        terms_5[int(2)] = _S1386;
        terms_5[int(3)] = _S1386;
        terms_5[int(4)] = _S1386;
        terms_5[int(5)] = _S1386;
        FixedArray<float, 6>  _S1388 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S1389 = (fkClosureWeight((offset_6), (k_15)));
            float total_9 = total_8 + _S1389;
            uint k_16 = k_15 + 1U;
            k_15 = k_16;
            total_8 = total_9;
        }
        bool _S1390 = !(total_8 > 0.0f);
        if(_S1390)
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
            BSDFMaterial _S1391 = (fkClosureMaterial((offset_6), (k_15)));
            BSDFMaterial _S1392 = pathMaterial(_S1391, wavelength_14);
            BSDFMaterial _S1393 = blurred(_S1392, blur_7);
            Facets _S1394 = drawFacets(in_dir_16, n_15, _S1393, random_state_20);
            FixedArray<float3 , 6>  throughputs_4;
            FixedArray<float, 6>  lp_2;
            BSDF(in_dir_16, out_dir_4, n_15, _S1393, eta_i_13, eta_o_12, refracted_8, _S1394, &throughputs_4, &lp_2);
            float _S1395 = (fkClosureWeight((offset_6), (k_15)));
            uint _S1396 = droppedLobes(0U, _S1393);
            uint i_26 = 0U;
            density_8 = density_9;
            for(;;)
            {
                if(i_26 < 6U)
                {
                }
                else
                {
                    break;
                }
                bool _S1397 = (lp_2[i_26]) > 0.0f;
                if(_S1397)
                {
                    float3  _S1398 = make_float3 (_S1395) * throughputs_4[i_26] * make_float3 (lp_2[i_26]);
                    bool _S1399 = ((_S1396 >> i_26) & 1U) == 1U;
                    float3  _S1400 = _slang_select(_S1399, _S1386,_S1398);
                    float3  _S1401 = terms_5[i_26] + _S1400;
                    terms_5[i_26] = _S1401;
                    float _S1402 = _S1395 / total_8 * lp_2[i_26];
                    float _S1403 = pdfs_7[i_26] + _S1402;
                    pdfs_7[i_26] = _S1403;
                    float density_10 = density_8 + _S1402;
                    density_8 = density_10;
                }
                else
                {
                }
                uint i_27 = i_26 + 1U;
                i_26 = i_27;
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
    uint _S1404 = insertBits_0(suffix_0, 0U, 24U, 5U);
    uint _S1405 = (limits_1 | 545392672U) - (counts_6 & 3749574623U) - _S1404;
    uint _S1406 = extractBits_0(counts_6, 24U, 5U);
    uint _S1407 = extractBits_0(suffix_0, 24U, 5U);
    bool _S1408 = _S1406 == _S1407;
    bool _S1409;
    if(_S1408)
    {
        _S1409 = (_S1405 & 545392672U) == 545392672U;
    }
    else
    {
        _S1409 = false;
    }
    return _S1409;
}

__device__ uint bounceKind(uint lobe_5, bool through_3)
{
    bool _S1410 = lobe_5 == 0U;
    bool _S1411;
    if(_S1410)
    {
        _S1411 = true;
    }
    else
    {
        _S1411 = lobe_5 == 4U;
    }
    if(_S1411)
    {
        _S1411 = true;
    }
    else
    {
        _S1411 = lobe_5 == 6U;
    }
    uint _S1412 = _slang_select(_S1411, 0U,6U);
    bool _S1413 = lobe_5 == 1U;
    if(_S1413)
    {
        _S1411 = true;
    }
    else
    {
        _S1411 = through_3;
    }
    uint _S1414 = _slang_select(_S1411, 12U,_S1412);
    return _S1414;
}

static __device__ bool boundsVolume_0(FKSurface * surface_10)
{
    return surface_10->encloses;
}

static __device__ float distance_3(float3  x_20, float3  y_5)
{
    return length_0(x_20 - y_5);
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
    int _S1415;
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
    Reservoir r_7 = *first_r_0;
    float3  _S1416 = make_float3 (0.0f);
    Shift _S1417 = Shift_x24init_0(_S1416, 0.0f);
    uint _S1418 = extractBits_0((&r_7)->path, 0U, 5U);
    uint _S1419 = extractBits_0((&r_7)->path, 5U, 5U);
    uint _S1420 = extractBits_0((&r_7)->path, 10U, 2U);
    uint _S1421 = extractBits_0((&r_7)->path, 12U, 3U);
    uint _S1422 = _S1419 - 1U;
    bool _S1423 = _S1421 == 3U;
    uint _S1424 = _slang_select(_S1423, 1U,0U);
    uint _S1425 = _S1418 + _S1424;
    bool _S1426 = _S1420 == 0U;
    uint _S1427 = _slang_select(_S1426, _S1425,_S1422);
    FKHit _S1428 = (fcptReservoirHit((r_7)));
    Domain _S1429 = dom_4;
    Reservoir _S1430 = r_7;
    float3  _S1431 = _S1429.x1 - _S1429.x0;
    float3  _S1432 = ((((_S1431)) * make_float3(rnorm3df(((_S1431)).x, ((_S1431)).y, ((_S1431)).z))));
    FKRay _S1433 = Ray_x24init_0(_S1429.x1, _S1432);
    FKRay ray_3 = _S1433;
    FKHit hit_3 = _S1429.hit;
    float3  scatter_in_0 = _S1416;
    float3  _S1434 = make_float3 (1.0f);
    float3  weight_2 = _S1434;
    float3  glowed_0 = _S1416;
    float3  extinction_in_0 = _S1416;
    float g_in_0 = 0.0f;
    uint filling_2 = 4294967295U;
    float width_6 = _S1429.width + _S1429.spread * length_0(_S1431);
    NEEVertex _S1435 = NEEVertex_x24init_0(true, 0.0f, _S1416, _S1416, _S1416);
    NEEVertex nee_vertex_1 = _S1435;
    Vertex _S1436 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    Vertex prev_1 = _S1436;
    Reservoir _S1437 = (Reservoir{});
    Reservoir chain_1 = _S1437;
    (&chain_1)->seed = _S1430.seed;
    uint _S1438 = extractBits_0(_S1430.path, 24U, 8U);
    uint strata_1 = insertBits_0(0U, _S1438, 24U, 8U);
    (&chain_1)->path = strata_1;
    uint _S1439 = (fcptMaxBounces());
    bool _S1440 = !sel_4->sums;
    uint last_b_0;
    if(_S1440)
    {
        uint _S1441 = (U32_min((_S1439), (30U)));
        last_b_0 = _S1441;
    }
    else
    {
        last_b_0 = _S1439;
    }
    float _S1442 = (fcptFilterGlossy());
    float _S1443 = 1.0f / _S1442;
    float _S1444 = (fcptFilterGlossy());
    bool _S1445 = _S1444 > 0.0f;
    float _S1446 = _slang_select(_S1445, _S1443,4.294967296e+09f);
    uint _S1447 = (fcptCaustics());
    bool _S1448 = (_S1447 & 1U) != 0U;
    uint _S1449 = _slang_select(_S1448, 0U,36U);
    bool _S1450 = (_S1447 & 2U) != 0U;
    uint _S1451 = _slang_select(_S1450, 0U,2U);
    uint _S1452 = _S1449 | _S1451;
    uint _S1453 = (fcptBounceLimits());
    uint _S1454 = extractBits_0(_S1453, 24U, 5U);
    bool _S1455 = _S1454 > 0U;
    uint limits_2;
    if(_S1455)
    {
        uint limits_3 = _S1453 - 16777216U;
        limits_2 = limits_3;
    }
    else
    {
        limits_2 = _S1453;
    }
    (&ray_3)->origin = (&dom_4)->x0;
    float _S1456 = length_0((&dom_4)->x1 - (&dom_4)->x0);
    (&hit_3)->distance = _S1456;
    FKMedium _S1457 = (fcptCameraMedium(((&ray_3)->unit_direction), ((&hit_3)->distance), (&filling_2)));
    uint _S1458 = filling_2;
    bool _S1459 = (fcptVaryingUsed());
    uint _S1460 = _slang_select(_S1459, _S1458,4294967295U);
    filling_2 = _S1460;
    scatter_in_0 = _S1457.scatter;
    extinction_in_0 = _S1457.extinction;
    g_in_0 = _S1457.g;
    Domain _S1461 = dom_4;
    Reservoir _S1462 = r_7;
    Reservoir _S1463 = chain_1;
    uint _S1464 = filling_2;
    for(;;)
    {
        bool _S1465 = (fcptVaryingUsed());
        if(_S1465)
        {
            path_done_0 = _S1464 != 4294967295U;
        }
        else
        {
            path_done_0 = false;
        }
        if(path_done_0)
        {
            float _S1466 = (fcptMajorant((_S1464)));
            bool _S1467 = _S1466 > 0.0f;
            collides_0 = _S1467;
        }
        else
        {
            bool _S1468 = any_0(scatter_in_0 > make_float3 (0.0f));
            collides_0 = _S1468;
        }
        if(replay_1)
        {
            layered_0 = 4294967295U == _S1427;
        }
        else
        {
            layered_0 = false;
        }
        if(layered_0)
        {
            layered_0 = _S1420 == 1U;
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
            ended_0 = _S1417;
            min_pdf_2 = 4.294967296e+09f;
            counts_7 = 0U;
            sky_pdf_1 = 0.0f;
            spread_1 = _S1429.spread;
            width_3 = _S1461.width;
            density_11 = 1.0f;
            throughput_3 = _S1434;
            b_5 = 4294967295U;
            path_done_0 = true;
            break;
        }
        bool _S1469 = (&prev_1)->rough;
        if(_S1469)
        {
            layered_0 = !collides_0;
        }
        else
        {
            layered_0 = false;
        }
        (&prev_1)->rough = layered_0;
        uint _S1470 = stream(_S1462.seed, 384U);
        uint tracking_0 = _S1470;
        weight_2 = _S1434;
        glowed_0 = _S1416;
        b_5 = 4294967295U;
        spectral_weight_1 = _S1434;
        density_11 = 1.0f;
        counts_7 = 0U;
        spread_1 = _S1429.spread;
        width_3 = _S1461.width;
        min_pdf_2 = 4.294967296e+09f;
        sky_pdf_1 = 0.0f;
        for(;;)
        {
            if(((&hit_3)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S1415 = int(1);
                break;
            }
            float _S1471 = (&hit_3)->distance;
            if(path_done_0)
            {
                float3  _S1472 = (&ray_3)->origin;
                float3  _S1473 = (&ray_3)->unit_direction;
                float _S1474 = (&hit_3)->distance;
                bool _S1475 = b_5 == 4294967295U;
                uint _S1476 = _slang_select(_S1475, 0U,b_5);
                uint _S1477 = (&prev_1)->lobe;
                uint _S1478 = _slang_select(_S1475, 3U,_S1477);
                float _S1479 = (fcptTrackMedium((_S1464), (_S1472), (_S1473), (_S1474), (&tracking_0), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1476), (_S1478), (_S1475)));
                wavelength_15 = _S1479;
            }
            else
            {
                if(collides_0)
                {
                    uint _S1480 = noiseAddress(_S1462.seed, b_5);
                    Random _S1481 = draw(_S1480, 10U);
                    float _S1482 = 3.0f * _S1481.value;
                    uint _S1483 = (U32_min((uint(_S1482)), (2U)));
                    float _S1484 = - (F32_log((1.0f - (_S1482 - float(_S1483))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S1483);
                    wavelength_15 = _S1484;
                }
                else
                {
                    wavelength_15 = _S1471;
                }
            }
            bool _S1485 = !(wavelength_15 < ((&hit_3)->distance));
            if(_S1485)
            {
                _S1415 = int(1);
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
                float3  _S1486 = pathColor(spectral_weight_1 * glowed_0, _S1434, 0.0f);
                float3  _S1487 = _S1486 / make_float3 (density_11);
                float3  _S1488 = sel_4->glow + _S1487;
                sel_4->glow = _S1488;
            }
            else
            {
            }
            glowed_0 = _S1416;
            uint b_7 = b_5 + 1U;
            bool _S1489 = b_7 > last_b_0;
            if(_S1489)
            {
                passed_0 = true;
            }
            else
            {
                bool _S1490 = withinLimits(counts_7, limits_2);
                passed_0 = !_S1490;
            }
            if(passed_0)
            {
                _S1415 = int(0);
                ended_0 = _S1417;
                wavelength_15 = spread_1;
                threshold_0 = width_3;
                throughput_3 = spectral_weight_1;
                layer_1 = b_7;
                break;
            }
            float3  _S1491 = (&ray_3)->origin + make_float3 (wavelength_15) * (&ray_3)->unit_direction;
            (&ray_3)->origin = _S1491;
            bool _S1492 = !path_done_0;
            if(_S1492)
            {
                float3  _S1493 = flightWeight_0(scatter_in_0, extinction_in_0, wavelength_15, true);
                float3  _S1494 = spectral_weight_1 * _S1493;
                throughput_3 = _S1494;
            }
            else
            {
                float3  _S1495 = spectral_weight_1 * weight_2;
                throughput_3 = _S1495;
            }
            uint _S1496 = stream(_S1462.seed, b_7 + 320U);
            tracking_0 = _S1496;
            weight_2 = _S1434;
            float width_7 = width_3 + spread_1 * wavelength_15;
            float _S1497 = spread_1 + 3.14159274101257324f;
            bool _S1498 = !replay_1;
            if(_S1498)
            {
                diffused_0 = true;
            }
            else
            {
                bool _S1499 = b_7 == _S1427;
                if(_S1499)
                {
                    diffused_0 = _S1492;
                }
                else
                {
                    diffused_0 = false;
                }
            }
            if(diffused_0)
            {
                float3  _S1500 = (&ray_3)->origin;
                float3  _S1501 = (&ray_3)->unit_direction;
                float3  _S1502 = (&ray_3)->unit_direction;
                uint _S1503 = noiseAddress(_S1462.seed, b_7);
                float3  _S1504 = extinction_in_0;
                float3  _S1505 = extinction_in_0;
                uint2  _S1506 = make_uint2 (_S1464);
                float3  _S1507 = (&ray_3)->unit_direction;
                uint _S1508 = arrivalLobe_0(b_7, (&prev_1)->lobe);
                FKHit _S1509 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1510 = _S1509;
                ShadowContext _S1511 = ShadowContext_x24init_0(_S1504, _S1505, _S1506, _S1507, b_7, _S1508, false, wavelength_15, width_7, &_S1510, false);
                ShadowContext _S1512 = _S1511;
                TreeSample _S1513 = sampleLightTree_0(_S1500, _S1501, _S1502, 0.0f, true, _S1503, &_S1512);
                float _S1514 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S1513.dir));
                bool _S1515 = b_7 < last_b_0;
                if(_S1515)
                {
                    turned_1 = (_S1513.density) > 0.0f;
                }
                else
                {
                    turned_1 = false;
                }
                float _S1516 = _slang_select(turned_1, _S1514,0.0f);
                float3  _S1517 = throughput_3 * _S1513.radiance;
                float _S1518 = powerHeuristic(_S1513.density, _S1516);
                float3  _S1519 = pathColor(_S1517 * make_float3 (_S1514 * _S1518), _S1434, 0.0f);
                chain_throughput_1 = _S1519;
            }
            else
            {
                chain_throughput_1 = _S1416;
            }
            if(replay_1)
            {
                turned_1 = b_7 == _S1427;
            }
            else
            {
                turned_1 = false;
            }
            if(turned_1)
            {
                bool _S1520 = _S1420 == 2U;
                if(_S1520)
                {
                    float _S1521 = resamplingTarget(chain_throughput_1);
                    path_done_0 = _S1521 > 0.0f;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    Shift _S1522 = Shift_x24init_0(chain_throughput_1, 1.0f);
                    _S1415 = int(0);
                    ended_0 = _S1522;
                    wavelength_15 = _S1497;
                    threshold_0 = width_7;
                    layer_1 = b_7;
                    break;
                }
                _S1415 = int(0);
                ended_0 = _S1417;
                wavelength_15 = _S1497;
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
                _S1415 = int(0);
                ended_0 = _S1417;
                wavelength_15 = _S1497;
                threshold_0 = width_7;
                layer_1 = b_7;
                break;
            }
            if(_S1498)
            {
                Reservoir candidate_3 = _S1463;
                uint _S1523 = extractBits_0(_S1463.path, 24U, 8U);
                uint _S1524 = insertBits_0(0U, _S1523, 24U, 8U);
                uint _S1525 = extractBits_0(_S1463.path, 10U, 2U);
                bool _S1526 = _S1525 == 1U;
                if(_S1526)
                {
                    float3  _S1527 = safeDivide(chain_throughput_1, _S1416);
                    (&candidate_3)->radiance = _S1527;
                    bool _S1528 = blurs(_S1446, min_pdf_2);
                    uint _S1529 = suffixBounces(counts_7, _S1463.bounces, false, _S1528);
                    (&candidate_3)->bounces = _S1529;
                }
                else
                {
                    uint _S1530 = insertBits_0(_S1524, b_7 + 1U, 5U, 5U);
                    uint _S1531 = insertBits_0(_S1530, 2U, 10U, 2U);
                    (&candidate_3)->path = _S1531;
                }
                Reservoir _S1532 = withEnd(candidate_3, 0U, b_7, chain_throughput_1, counts_7);
                offer(sel_4, _S1532, chain_throughput_1 * make_float3 (scale_5) / make_float3 (density_11));
                float _S1533 = survivalProbability(abs_0(throughput_3), density_11);
                bool _S1534 = b_7 >= last_b_0;
                if(_S1534)
                {
                    passes_0 = true;
                }
                else
                {
                    bool _S1535 = _S1533 < 1.0f;
                    if(_S1535)
                    {
                        uint _S1536 = noiseAddress(_S1462.seed, b_7);
                        Random _S1537 = draw(_S1536, 8U);
                        passes_0 = _S1533 < (_S1537.value);
                    }
                    else
                    {
                        passes_0 = false;
                    }
                }
                if(passes_0)
                {
                    _S1415 = int(0);
                    ended_0 = _S1417;
                    wavelength_15 = _S1497;
                    threshold_0 = width_7;
                    layer_1 = b_7;
                    break;
                }
                float _S1538 = density_11 * _S1533;
                density_11 = _S1538;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S1539 = noiseAddress(_S1462.seed, b_7);
            float3  _S1540 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S1539, &phase_pdf_0);
            (&ray_3)->unit_direction = _S1540;
            uint _S1541 = taken(counts_7, 18U);
            float _S1542 = (F32_min((min_pdf_2), (phase_pdf_0)));
            NEEVertex _S1543 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_3)->origin, _S1416, (&ray_3)->origin);
            nee_vertex_1 = _S1543;
            Vertex _S1544 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_1 = _S1544;
            float _S1545 = (&prev_1)->pdf;
            FKRay _S1546 = ray_3;
            FKHit _S1547 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S1548 = (fcptTraverseInstanceBVH((_S1546), (true), (4.294967296e+09f), (false), (_S1547), (false)));
            hit_3 = _S1548;
            b_5 = b_7;
            spectral_weight_1 = throughput_3;
            counts_7 = _S1541;
            spread_1 = _S1497;
            width_3 = width_7;
            min_pdf_2 = _S1542;
            sky_pdf_1 = _S1545;
        }
        if(_S1415 != int(1))
        {
            spread_1 = wavelength_15;
            width_3 = threshold_0;
            b_5 = layer_1;
            path_done_0 = true;
            break;
        }
        ended_0 = _S1417;
        throughput_3 = spectral_weight_1;
        path_done_0 = false;
        break;
    }
    if(path_done_0)
    {
        return ended_0;
    }
    bool _S1549 = b_5 == 4294967295U;
    bool _S1550 = ((&hit_3)->instance_index) == 4294967295U;
    if(_S1550)
    {
        bool _S1551 = blurs(_S1446, min_pdf_2);
        Reservoir _S1552 = r_7;
        Reservoir _S1553 = chain_1;
        FKRay _S1554 = ray_3;
        Vertex _S1555 = prev_1;
        NEEVertex _S1556 = nee_vertex_1;
        Shift _S1557 = escape_0(&_S1552, replay_1, _S1427, _S1420, _S1418, _S1421, scale_5, strata_1, &_S1553, _S1416, b_5, &_S1554, throughput_3, density_11, &_S1555, &_S1556, sky_pdf_1, _S1434, 0.0f, counts_7, _S1551, sel_4);
        return _S1557;
    }
    FKHit _S1558 = hit_3;
    uint _S1559 = filling_2;
    float3  _S1560 = scatter_in_0;
    float3  _S1561 = extinction_in_0;
    float3  _S1562 = weight_2;
    float3  _S1563 = glowed_0;
    float3  _S1564 = (&ray_3)->origin + make_float3 (_S1558.distance) * (&ray_3)->unit_direction;
    (&ray_3)->origin = _S1564;
    bool _S1565 = (fcptVaryingUsed());
    if(_S1565)
    {
        path_done_0 = _S1559 != 4294967295U;
    }
    else
    {
        path_done_0 = false;
    }
    if(path_done_0)
    {
        bool _S1566 = !replay_1;
        if(_S1566)
        {
            float3  _S1567 = pathColor(throughput_3 * _S1563, _S1434, 0.0f);
            float3  _S1568 = _S1567 / make_float3 (density_11);
            float3  _S1569 = sel_4->glow + _S1568;
            sel_4->glow = _S1569;
        }
        else
        {
        }
        float3  _S1570 = throughput_3 * _S1562;
        throughput_3 = _S1570;
    }
    else
    {
        bool _S1571 = any_0(_S1561 > _S1416);
        if(_S1571)
        {
            float3  _S1572 = flightWeight_0(_S1560, _S1561, _S1558.distance, false);
            float3  _S1573 = throughput_3 * _S1572;
            throughput_3 = _S1573;
        }
        else
        {
        }
    }
    float width_8 = width_3 + spread_1 * _S1558.distance;
    float2  _S1574 = (&dom_4)->raster;
    uint _S1575 = b_5 + 1U;
    path_done_0 = false;
    float2  raster_1 = _S1574;
    layered_0 = false;
    viewed_0 = _S1549;
    b_5 = _S1575;
    width_3 = width_8;
    layer_1 = 0U;
    passed_0 = false;
    wavelength_15 = 0.0f;
    threshold_0 = 0.0f;
    diffused_0 = false;
    spectral_weight_1 = _S1434;
    uint strata_2 = strata_1;
    turned_1 = false;
    is_inside_5 = false;
    chain_throughput_1 = _S1416;
    float3  reconnection_0 = _S1416;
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
                bool _S1576 = regenerating_0(sel_4->sums);
                collides_0 = !_S1576;
            }
            if(collides_0)
            {
                passed_1 = true;
            }
            else
            {
                bool _S1577 = nextPath_0(sel_4, scale_5, _S1416, &r_7, &dom_4);
                passed_1 = !_S1577;
            }
            if(passed_1)
            {
                break;
            }
            Domain _S1578 = dom_4;
            Reservoir _S1579 = r_7;
            float3  _S1580 = _S1578.x1 - _S1578.x0;
            float3  _S1581 = ((((_S1580)) * make_float3(rnorm3df(((_S1580)).x, ((_S1580)).y, ((_S1580)).z))));
            FKRay _S1582 = Ray_x24init_0(_S1578.x1, _S1581);
            ray_3 = _S1582;
            hit_3 = _S1578.hit;
            scatter_in_0 = _S1416;
            weight_2 = _S1434;
            glowed_0 = _S1416;
            extinction_in_0 = _S1416;
            g_in_0 = 0.0f;
            filling_2 = 4294967295U;
            float width_10 = _S1578.width + _S1578.spread * length_0(_S1580);
            nee_vertex_1 = _S1435;
            prev_1 = _S1436;
            Reservoir _S1583 = (Reservoir{});
            chain_1 = _S1583;
            (&chain_1)->seed = _S1579.seed;
            uint _S1584 = extractBits_0(_S1579.path, 24U, 8U);
            uint strata_3 = insertBits_0(0U, _S1584, 24U, 8U);
            (&chain_1)->path = strata_3;
            (&ray_3)->origin = (&dom_4)->x0;
            float _S1585 = length_0((&dom_4)->x1 - (&dom_4)->x0);
            (&hit_3)->distance = _S1585;
            Domain _S1586 = dom_4;
            FKHit _S1587 = hit_3;
            uint _S1588 = filling_2;
            float3  _S1589 = scatter_in_0;
            float3  _S1590 = extinction_in_0;
            float3  _S1591 = weight_2;
            float3  _S1592 = glowed_0;
            float3  _S1593 = (&ray_3)->origin + make_float3 (_S1587.distance) * (&ray_3)->unit_direction;
            (&ray_3)->origin = _S1593;
            bool _S1594 = (fcptVaryingUsed());
            if(_S1594)
            {
                turned_2 = _S1588 != 4294967295U;
            }
            else
            {
                turned_2 = false;
            }
            if(turned_2)
            {
                bool _S1595 = !replay_1;
                if(_S1595)
                {
                    float3  _S1596 = pathColor(_S1592, _S1434, 0.0f);
                    float3  _S1597 = sel_4->glow + _S1596;
                    sel_4->glow = _S1597;
                }
                else
                {
                }
                throughput_4 = _S1591;
            }
            else
            {
                bool _S1598 = any_0(_S1590 > _S1416);
                if(_S1598)
                {
                    float3  _S1599 = flightWeight_0(_S1589, _S1590, _S1587.distance, false);
                    throughput_4 = _S1599;
                }
                else
                {
                    throughput_4 = _S1434;
                }
            }
            float width_11 = _S1586.width + _S1578.spread * _S1587.distance;
            float2  _S1600 = (&dom_4)->raster;
            uint _S1601 = (fcptMaxBounces());
            bool _S1602 = !sel_4->sums;
            if(_S1602)
            {
                uint _S1603 = (U32_min((_S1601), (30U)));
                b_8 = _S1603;
            }
            else
            {
                b_8 = _S1601;
            }
            uint _S1604 = b_8;
            raster_2 = _S1600;
            b_8 = 0U;
            last_b_1 = _S1604;
            width_9 = width_11;
            layer_2 = 0U;
            passed_1 = false;
            wavelength_16 = 0.0f;
            threshold_1 = 0.0f;
            turned_2 = false;
            is_inside_6 = false;
            layered_1 = false;
            spectral_weight_2 = _S1434;
            min_pdf_4 = 4.294967296e+09f;
            diffused_1 = false;
            counts_9 = 0U;
            density_13 = 1.0f;
            strata_2 = strata_3;
            chain_throughput_2 = _S1416;
            reconnection_1 = _S1416;
            viewed_1 = true;
            sky_pdf_3 = 0.0f;
            spread_4 = _S1578.spread;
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
        float2  _S1605 = make_float2 (-1.0f);
        bool _S1606 = (fcptLampsUsed());
        if(_S1606)
        {
            collides_0 = ((&hit_3)->is_point_light) == 1U;
        }
        else
        {
            collides_0 = false;
        }
        bool _S1607;
        if(replay_1)
        {
            _S1607 = b_8 == _S1418;
        }
        else
        {
            _S1607 = false;
        }
        bool _S1608;
        if(_S1607)
        {
            bool _S1609 = _S1421 == 4U;
            uint _S1610 = _slang_select(_S1609, 1U,0U);
            uint _S1611 = _S1418 + _S1610;
            bool _S1612 = _S1421 == 1U;
            if(_S1612)
            {
                _S1608 = true;
            }
            else
            {
                _S1608 = _S1421 == 2U;
            }
            uint _S1613 = _slang_select(_S1608, 1U,0U);
            _S1608 = _S1611 > (last_b_1 + _S1613);
        }
        else
        {
            _S1608 = false;
        }
        if(_S1608)
        {
            return _S1417;
        }
        bool _S1614;
        if(replay_1)
        {
            _S1614 = _S1420 == 1U;
        }
        else
        {
            _S1614 = false;
        }
        bool _S1615;
        if(_S1614)
        {
            _S1615 = b_8 == _S1419;
        }
        else
        {
            _S1615 = false;
        }
        bool _S1616;
        if(_S1615)
        {
            bool _S1617 = ((&hit_3)->instance_index) != (_S1428.instance_index);
            if(_S1617)
            {
                _S1616 = true;
            }
            else
            {
                _S1616 = ((&hit_3)->triangle_index) != (_S1428.triangle_index);
            }
        }
        else
        {
            _S1616 = false;
        }
        if(_S1616)
        {
            return _S1417;
        }
        FKMedium _S1618 = Medium_x24init_0(_S1416, _S1416, 0.0f);
        BSDFMaterial _S1619 = Material_x24init_0(_S1416, _S1416, 0.0f, 0.0f, 0.0f, 0.0f, _S1416, _S1434, 1.0f, _S1416, _S1416, 0.5f, 0.0f, 0.0f, _S1416, 0.0f, _S1416, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1434, _S1416);
        FKMedium _S1620 = _S1618;
        FKSurface _S1621 = Surface_x24init_0(_S1416, _S1416, 0.0f, &_S1619, false, 0U, 1.0f, false, &_S1620, 4294967295U, _S1416, 0U, 0U);
        FKSurface surface_11 = _S1621;
        bool _S1622 = !collides_0;
        bool scatter_2;
        bool is_inside_7;
        float3  throughput_5;
        float3  front_n_0;
        float geometry_density_0;
        if(_S1622)
        {
            uint _S1623 = noiseAddress((&r_7)->seed, b_8);
            uint _S1624 = arrivalLobe_0(b_8, (&prev_1)->lobe);
            FKSurface _S1625 = (fcptSurfaceAtPath((hit_3), ((&ray_3)->origin), (_S1623), (width_9), (layer_2), (b_8), (_S1624), ((&ray_3)->unit_direction), (raster_2)));
            surface_11 = _S1625;
            float3  _S1626 = (&(&surface_11)->material)->emissive;
            float3  _S1627 = _slang_select(passed_1, _S1416,_S1626);
            (&(&surface_11)->material)->emissive = _S1627;
            uint _S1628 = noiseAddress((&r_7)->seed, b_8);
            Random _S1629 = draw(_S1628, 9U);
            FKSurface _S1630 = surface_11;
            FKSurface _S1631 = uncovered_0(&_S1630, _S1629.value);
            surface_11 = _S1631;
            float3  _S1632 = (&surface_11)->smooth_n;
            float _S1633 = facingSign((&(&surface_11)->material)->transmission, (&surface_11)->geometry_n, (&ray_3)->unit_direction);
            bool _S1634 = _S1633 < 0.0f;
            bool _S1635 = ((&(&surface_11)->material)->transmission) > 0.0f;
            if(_S1635)
            {
                bool _S1636 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                scatter_2 = _S1636;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1637 = surface_11;
            FKSurface _S1638 = facingRay_0(&_S1637, (&ray_3)->unit_direction);
            surface_11 = _S1638;
            if(passed_1)
            {
                bool _S1639 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                is_inside_7 = _S1639;
            }
            else
            {
                is_inside_7 = scatter_2;
            }
            if(is_inside_7)
            {
                float _S1640 = (&hit_3)->distance;
                float3  _S1641 = (&(&surface_11)->material)->absorption;
                float _S1642 = upsample((&(&surface_11)->material)->absorption, wavelength_16);
                float3  _S1643 = make_float3 (_S1642);
                bool _S1644 = wavelength_16 > 0.0f;
                float3  _S1645 = _slang_select(_S1644, _S1643,_S1641);
                float3  _S1646 = beerLambert(_S1640, _S1645);
                float3  _S1647 = throughput_4 * _S1646;
                throughput_5 = _S1647;
            }
            else
            {
                throughput_5 = throughput_4;
            }
            bool _S1648 = !(&surface_11)->skip;
            float geometry_density_1 = (F32_abs((dot_0((&surface_11)->geometry_n, (&ray_3)->unit_direction)))) / ((&hit_3)->distance * (&hit_3)->distance);
            bool _S1649 = b_8 == _S1575;
            if(_S1649)
            {
                float _S1650 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1650;
            }
            else
            {
                geometry_density_0 = threshold_1;
            }
            float _S1651 = geometry_density_0;
            scatter_2 = _S1648;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S1651;
            front_n_0 = _S1632;
            turned_1 = _S1634;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            threshold_0 = threshold_1;
            throughput_5 = throughput_4;
            front_n_0 = _S1416;
            turned_1 = turned_2;
            is_inside_7 = is_inside_6;
        }
        bool _S1652;
        if(scatter_2)
        {
            _S1652 = (&prev_1)->rough;
        }
        else
        {
            _S1652 = false;
        }
        bool _S1653;
        if(_S1652)
        {
            _S1653 = ((&prev_1)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S1653 = false;
        }
        bool _S1654;
        if(_S1653)
        {
            _S1654 = !layered_1;
        }
        else
        {
            _S1654 = false;
        }
        float _S1655 = dot_0((&surface_11)->smooth_n, - (&ray_3)->unit_direction);
        bool _S1656 = (fcptDispersionUsed());
        bool _S1657;
        if(_S1656)
        {
            _S1657 = wavelength_16 == 0.0f;
        }
        else
        {
            _S1657 = false;
        }
        bool _S1658;
        if(_S1657)
        {
            _S1658 = scatter_2;
        }
        else
        {
            _S1658 = false;
        }
        bool _S1659;
        if(_S1658)
        {
            bool _S1660 = dispersive((&surface_11)->material);
            _S1659 = _S1660;
        }
        else
        {
            _S1659 = false;
        }
        float3  throughput_6;
        if(_S1659)
        {
            uint _S1661 = stream((&r_7)->seed, 512U);
            Random _S1662 = pcg(_S1661);
            uint _S1663 = extractBits_0((&r_7)->path, 25U, 7U);
            float _S1664 = (float(_S1663) + _S1662.value) / 128.0f;
            uint _S1665 = extractBits_0((&r_7)->path, 24U, 1U);
            bool _S1666 = _S1665 == 1U;
            float _S1667 = _slang_select(_S1666, _S1664,_S1662.value);
            float2  _S1668 = sampleWavelength(_S1667);
            float wavelength_17 = _S1668.x;
            float3  _S1669 = wavelengthWeights(wavelength_17);
            float3  _S1670 = _S1669 / make_float3 (_S1668.y);
            float _S1671 = upsample(throughput_5, wavelength_17);
            float3  _S1672 = make_float3 (_S1671);
            float _S1673 = upsample(scatter_in_0, wavelength_17);
            float3  _S1674 = make_float3 (_S1673);
            scatter_in_0 = _S1674;
            float _S1675 = upsample(extinction_in_0, wavelength_17);
            float3  _S1676 = make_float3 (_S1675);
            extinction_in_0 = _S1676;
            wavelength_15 = wavelength_17;
            throughput_6 = _S1672;
            spectral_weight_1 = _S1670;
        }
        else
        {
            wavelength_15 = wavelength_16;
            throughput_6 = throughput_5;
            spectral_weight_1 = spectral_weight_2;
        }
        float _S1677 = blurOf(_S1446, min_pdf_4);
        BSDFMaterial _S1678 = blurred((&surface_11)->material, _S1677);
        (&surface_11)->material = _S1678;
        uint _S1679 = _slang_select(diffused_1, _S1452,0U);
        BSDFMaterial material_32 = pathMaterial((&surface_11)->material, wavelength_15);
        bool _S1680 = (fcptHairUsed());
        bool _S1681;
        if(_S1680)
        {
            _S1681 = (dot_0((&surface_11)->hair, (&surface_11)->hair)) > 0.0f;
        }
        else
        {
            _S1681 = false;
        }
        bool _S1682;
        if(_S1681)
        {
            _S1682 = true;
        }
        else
        {
            BSDFMaterial _S1683 = material_32;
            bool _S1684 = isTranslucent_0(&_S1683);
            _S1682 = _S1684;
        }
        bool _S1685;
        if(_S1682)
        {
            _S1685 = true;
        }
        else
        {
            bool _S1686 = (material_32.transmission) > 0.0f;
            if(_S1686)
            {
                uint _S1687 = (fcptLayers((hit_3)));
                _S1685 = _S1687 == 1U;
            }
            else
            {
                _S1685 = false;
            }
        }
        float2  _S1688 = wavelengthEta(material_32, _S1655, wavelength_15);
        Facets facets_7;
        if(_S1681)
        {
            Facets _S1689 = Facets_x24init_0(_S1416, _S1416);
            facets_7 = _S1689;
        }
        else
        {
            Facets _S1690 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_32, (&surface_11)->random_state);
            facets_7 = _S1690;
        }
        bool _S1691 = ((&surface_11)->closure_count) >= 2U;
        bool _S1692 = b_8 <= last_b_1;
        bool _S1693;
        if(_S1692)
        {
            bool _S1694 = withinLimits(counts_9, limits_2);
            _S1693 = _S1694;
        }
        else
        {
            _S1693 = false;
        }
        bool _S1695 = !_S1693;
        bool _S1696;
        if(_S1695)
        {
            _S1696 = b_8 < 30U;
        }
        else
        {
            _S1696 = false;
        }
        bool _S1697;
        if(_S1696)
        {
            uint _S1698 = extractBits_0(counts_9, 24U, 5U);
            uint _S1699 = extractBits_0(limits_2, 24U, 5U);
            _S1697 = _S1698 <= _S1699;
        }
        else
        {
            _S1697 = false;
        }
        bool nee_1;
        if(scatter_2)
        {
            nee_1 = _S1693;
        }
        else
        {
            nee_1 = false;
        }
        bool _S1700;
        if(nee_1)
        {
            _S1700 = _S1691;
        }
        else
        {
            _S1700 = false;
        }
        bool nee_2;
        if(_S1700)
        {
            bool _S1701 = closuresNEE((&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1677, _S1655, _S1688.x, _S1688.y);
            nee_2 = _S1701;
        }
        else
        {
            if(nee_1)
            {
                bool _S1702 = neeDecision(material_32, _S1655, _S1688.x, _S1688.y);
                nee_2 = _S1702;
            }
            else
            {
                nee_2 = nee_1;
            }
        }
        bool _S1703;
        if(passed_1)
        {
            _S1703 = true;
        }
        else
        {
            _S1703 = layer_2 != 0U;
        }
        bool nee_3;
        if(_S1703)
        {
            nee_3 = false;
        }
        else
        {
            nee_3 = nee_2;
        }
        float3  _S1704 = emitted_0(material_32.emissive, (&ray_3)->unit_direction, front_n_0);
        float3  emission_0;
        if(collides_0)
        {
            uint _S1705 = arrivalLobe_0(b_8, (&prev_1)->lobe);
            float3  _S1706 = (fcptCalculatePointLightContrib(((&hit_3)->instance_index), ((&ray_3)->unit_direction), (b_8), (_S1705), ((&hit_3)->distance)));
            emission_0 = _S1706;
        }
        else
        {
            emission_0 = _S1704;
        }
        bool _S1707 = !replay_1;
        bool _S1708;
        if(_S1707)
        {
            _S1708 = true;
        }
        else
        {
            _S1708 = b_8 >= _S1427;
        }
        bool _S1709;
        if(_S1708)
        {
            float _S1710 = rgb_to_greyscale(emission_0);
            _S1709 = _S1710 > 0.0f;
        }
        else
        {
            _S1709 = false;
        }
        float3  emission_1;
        if(_S1709)
        {
            NEEVertex _S1711 = nee_vertex_1;
            FKHit _S1712 = hit_3;
            float _S1713 = emissionWeight_0(&_S1711, &_S1712, (&ray_3)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1713);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1714;
        if(replay_1)
        {
            _S1714 = _S1420 == 1U;
        }
        else
        {
            _S1714 = false;
        }
        bool _S1715;
        if(_S1714)
        {
            _S1715 = b_8 > _S1419;
        }
        else
        {
            _S1715 = false;
        }
        bool _S1716;
        if(_S1715)
        {
            _S1716 = b_8 == _S1418;
        }
        else
        {
            _S1716 = false;
        }
        bool _S1717;
        if(_S1716)
        {
            bool _S1718 = _S1421 == 1U;
            if(_S1718)
            {
                _S1717 = true;
            }
            else
            {
                _S1717 = _S1421 == 2U;
            }
        }
        else
        {
            _S1717 = false;
        }
        if(_S1717)
        {
            bool _S1719 = collides_0 != (_S1421 == 2U);
            if(_S1719)
            {
                return _S1417;
            }
            float3  _S1720 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
            return Shift_x24init_0(_S1720 / make_float3 ((&r_7)->jac), density_13 / (&r_7)->jac);
        }
        uint _S1721 = extractBits_0((&chain_1)->path, 10U, 2U);
        bool _S1722 = _S1721 == 1U;
        Reservoir here_0 = chain_1;
        uint _S1723 = insertBits_0(strata_2, b_8, 5U, 5U);
        uint _S1724 = insertBits_0(_S1723, 1U, 10U, 2U);
        uint _S1725 = insertBits_0(_S1724, (&prev_1)->lobe, 15U, 3U);
        bool _S1726 = (&prev_1)->inside;
        uint _S1727 = _slang_select(_S1726, 1U,0U);
        uint _S1728 = insertBits_0(_S1725, _S1727, 22U, 1U);
        (&here_0)->path = _S1728;
        uint _S1729 = (&here_0)->path;
        bool _S1730 = wavelength_15 > 0.0f;
        uint _S1731 = _slang_select(_S1730, 1U,0U);
        uint _S1732 = insertBits_0(_S1729, _S1731, 23U, 1U);
        (&here_0)->path = _S1732;
        float _S1733 = (&prev_1)->pdf * geometry_density_0;
        (&here_0)->jac = _S1733;
        fcptWithReservoirHit((&here_0), (&hit_3));
        bool _S1734;
        if(replay_1)
        {
            _S1734 = _S1420 == 1U;
        }
        else
        {
            _S1734 = false;
        }
        bool _S1735;
        if(_S1734)
        {
            _S1735 = b_8 == _S1419;
        }
        else
        {
            _S1735 = false;
        }
        bool _S1736 = b_8 == _S1427;
        bool _S1737;
        if(_S1736)
        {
            bool _S1738 = !scatter_2;
            if(_S1738)
            {
                _S1737 = true;
            }
            else
            {
                bool _S1739 = _S1420 != 1U;
                if(_S1739)
                {
                    _S1737 = _S1420 != 3U;
                }
                else
                {
                    _S1737 = false;
                }
            }
        }
        else
        {
            _S1737 = false;
        }
        bool _S1740;
        if(_S1737)
        {
            _S1740 = _S1420 == 2U;
        }
        else
        {
            _S1740 = false;
        }
        bool _S1741;
        if(_S1740)
        {
            _S1741 = !_S1654;
        }
        else
        {
            _S1741 = false;
        }
        bool _S1742;
        if(_S1741)
        {
            _S1742 = _S1421 != 4U;
        }
        else
        {
            _S1742 = false;
        }
        bool _S1743 = _S1419 == _S1418;
        bool _S1744;
        if(_S1743)
        {
            _S1744 = _S1421 == 0U;
        }
        else
        {
            _S1744 = false;
        }
        bool _S1745;
        if(_S1744)
        {
            _S1745 = ((&hit_3)->instance_index) == (_S1428.instance_index);
        }
        else
        {
            _S1745 = false;
        }
        bool _S1746;
        if(_S1745)
        {
            _S1746 = ((&hit_3)->triangle_index) == (_S1428.triangle_index);
        }
        else
        {
            _S1746 = false;
        }
        bool _S1747;
        if(_S1746)
        {
            _S1747 = _S1654;
        }
        else
        {
            _S1747 = false;
        }
        bool _S1748 = _slang_select(_S1735, _S1747,_S1742);
        bool _S1749;
        if(nee_3)
        {
            _S1749 = _slang_select(replay_1, _S1748,scatter_2);
        }
        else
        {
            _S1749 = false;
        }
        TreeSample _S1750 = TreeSample_x24init_0(_S1416, _S1416, 0.0f, 0U);
        uint2  _S1751 = make_uint2 (0U);
        float2  _S1752 = make_float2 (0.0f);
        FKHit _S1753 = Hit_x24init_0(_S1752, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1754 = _S1753;
        ShadowContext _S1755 = ShadowContext_x24init_0(_S1416, _S1416, _S1751, _S1416, 0U, 0U, false, 0.0f, 0.0f, &_S1754, false);
        bool _S1756;
        if(nee_3)
        {
            _S1756 = _S1708;
        }
        else
        {
            _S1756 = false;
        }
        ShadowContext context_5;
        if(_S1756)
        {
            uint _S1757 = arrivalLobe_0(b_8, (&prev_1)->lobe);
            FKMedium _S1758 = (fcptOutsideMedium((hit_3)));
            FKSurface _S1759 = surface_11;
            FKHit _S1760 = hit_3;
            FKMedium _S1761 = _S1758;
            ShadowContext _S1762 = shadowContext_0(&_S1759, turned_1, extinction_in_0, filling_2, (&ray_3)->unit_direction, b_8, _S1757, (&hit_3)->distance, width_9, &_S1760, _S1681, &_S1761);
            context_5 = _S1762;
        }
        else
        {
            context_5 = _S1755;
        }
        float3  lit_0;
        TreeSample light_4;
        if(_S1749)
        {
            float3  light_n_0 = (&surface_11)->smooth_n;
            float3  _S1763 = _slang_select(_S1681, _S1416,light_n_0);
            uint _S1764 = noiseAddress((&r_7)->seed, b_8);
            ShadowContext _S1765 = context_5;
            TreeSample _S1766 = sampleLightTree_0((&ray_3)->origin, _S1763, (&surface_11)->geometry_n, (&surface_11)->geometry_offset, _S1685, _S1764, &_S1765);
            bool _S1767 = any_0((_S1766.radiance) != _S1416);
            if(_S1767)
            {
                bool _S1768 = b_8 < last_b_1;
                if(_S1681)
                {
                    FKSurface _S1769 = surface_11;
                    TreeSample _S1770 = _S1766;
                    float3  _S1771 = hairLight_0(&_S1769, (&ray_3)->unit_direction, &_S1770, _S1768);
                    lit_0 = _S1771;
                }
                else
                {
                    if(_S1691)
                    {
                        TreeSample _S1772 = _S1766;
                        FKSurface _S1773 = surface_11;
                        float3  _S1774 = closuresLight_0((&ray_3)->unit_direction, &_S1772, &_S1773, wavelength_15, _S1677, _S1679, _S1688, _S1768);
                        lit_0 = _S1774;
                    }
                    else
                    {
                        float _S1775 = _S1688.x;
                        float _S1776 = _S1688.y;
                        TreeSample _S1777 = _S1766;
                        BSDFMaterial _S1778 = material_32;
                        Facets _S1779 = facets_7;
                        float3  _S1780 = lightBSDF_0((&ray_3)->unit_direction, &_S1777, (&surface_11)->smooth_n, (&surface_11)->geometry_n, &_S1778, _S1775, _S1776, _S1768, &_S1779, _S1679);
                        lit_0 = _S1780;
                    }
                }
            }
            else
            {
                lit_0 = _S1416;
            }
            light_4 = _S1766;
        }
        else
        {
            light_4 = _S1750;
            lit_0 = _S1416;
        }
        bool _S1781;
        bool viewed_2;
        bool _S1782;
        bool refracted_9;
        bool _S1783;
        bool _S1784;
        float3  throughput_7;
        float density_14;
        if(_S1735)
        {
            bool _S1785 = !_S1654;
            if(_S1785)
            {
                return _S1417;
            }
            uint _S1786 = extractBits_0((&r_7)->path, 23U, 1U);
            bool _S1787 = _S1730 != (_S1786 == 1U);
            if(_S1787)
            {
                return _S1417;
            }
            float3  throughput_8 = throughput_6 * make_float3 (geometry_density_0);
            float density_15 = density_13 * geometry_density_0;
            if(_S1743)
            {
                _S1781 = _S1421 == 1U;
            }
            else
            {
                _S1781 = false;
            }
            if(_S1781)
            {
                float3  _S1788 = pathColor(throughput_8 * emission_1, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S1788 / make_float3 ((&r_7)->jac), density_15 / (&r_7)->jac);
            }
            if(_S1743)
            {
                viewed_2 = _S1421 == 0U;
            }
            else
            {
                viewed_2 = false;
            }
            if(viewed_2)
            {
                bool _S1789 = !nee_3;
                if(_S1789)
                {
                    path_done_0 = true;
                }
                else
                {
                    float _S1790 = rgb_to_greyscale(light_4.radiance);
                    path_done_0 = !(_S1790 > 0.0f);
                }
                if(path_done_0)
                {
                    return _S1417;
                }
                float3  _S1791 = pathColor(throughput_8 * lit_0, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S1791 / make_float3 ((&r_7)->jac), density_15 / (&r_7)->jac);
            }
            if(_S1743)
            {
                _S1782 = _S1421 == 4U;
            }
            else
            {
                _S1782 = false;
            }
            if(_S1782)
            {
                bool _S1792 = !nee_3;
                if(_S1792)
                {
                    return _S1417;
                }
                if(_S1681)
                {
                    Facets _S1793 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_32, (&surface_11)->random_state);
                    facets_7 = _S1793;
                }
                if(_S1691)
                {
                    float _S1794 = _S1688.x;
                    float _S1795 = _S1688.y;
                    float _S1796 = environmentPdf_0((&r_7)->dir);
                    float3  _S1797 = closuresSky_0((&ray_3)->unit_direction, (&r_7)->dir, (&surface_11)->smooth_n, (&surface_11)->geometry_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1677, _S1679, _S1794, _S1795, is_inside_7, (&surface_11)->random_state, _S1796, b_8 + 1U);
                    float3  _S1798 = pathColor(throughput_8 * (_S1797 * (&r_7)->radiance), spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1798 / make_float3 ((&r_7)->jac), density_15 / (&r_7)->jac);
                }
                bool _S1799 = (fcptWorldReadsPath());
                if(_S1799)
                {
                    float _S1800 = environmentPdf_0((&r_7)->dir);
                    FKSurface _S1801 = surface_11;
                    BSDFMaterial _S1802 = material_32;
                    Facets _S1803 = facets_7;
                    FixedArray<float3 , 6>  terms_6;
                    FixedArray<float, 6>  pdfs_8;
                    float3  _S1804 = skyLobes_0((&ray_3)->unit_direction, (&r_7)->dir, &_S1801, &_S1802, _S1688, is_inside_7, &_S1803, _S1800, _S1679, &terms_6, &pdfs_8);
                    uint _S1805 = b_8 + 1U;
                    FixedArray<float3 , 6>  _S1806 = terms_6;
                    FixedArray<float, 6>  _S1807 = pdfs_8;
                    float3  _S1808 = skyColor_0((&r_7)->dir, &_S1806, &_S1807, _S1805);
                    float3  _S1809 = pathColor(throughput_8 * (_S1808 * (&r_7)->radiance), spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1809 / make_float3 ((&r_7)->jac), density_15 / (&r_7)->jac);
                }
                float _S1810 = environmentPdf_0((&r_7)->dir);
                FKSurface _S1811 = surface_11;
                BSDFMaterial _S1812 = material_32;
                Facets _S1813 = facets_7;
                FixedArray<float3 , 6>  terms_7;
                FixedArray<float, 6>  pdfs_9;
                float3  _S1814 = skyLobes_0((&ray_3)->unit_direction, (&r_7)->dir, &_S1811, &_S1812, _S1688, is_inside_7, &_S1813, _S1810, _S1679, &terms_7, &pdfs_9);
                float3  _S1815 = pathColor(throughput_8 * _S1814 * (&r_7)->radiance, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S1815 / make_float3 ((&r_7)->jac), density_15 / (&r_7)->jac);
            }
            uint _S1816 = extractBits_0((&r_7)->path, 21U, 1U);
            bool _S1817 = nee_3 != (_S1816 == 1U);
            if(_S1817)
            {
                return _S1417;
            }
            throughput_7 = throughput_8;
            density_14 = density_15;
        }
        else
        {
            if(replay_1)
            {
                _S1781 = _S1736;
            }
            else
            {
                _S1781 = false;
            }
            if(_S1781)
            {
                bool _S1818 = !scatter_2;
                if(_S1818)
                {
                    viewed_2 = true;
                }
                else
                {
                    bool _S1819 = _S1420 != 1U;
                    if(_S1819)
                    {
                        viewed_2 = _S1420 != 3U;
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
                bool _S1820 = _S1420 == 2U;
                if(_S1820)
                {
                    path_done_0 = nee_3;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    path_done_0 = !_S1654;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    path_done_0 = _S1421 == 4U;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    if(_S1681)
                    {
                        return _S1417;
                    }
                    uint _S1821 = noiseAddress((&r_7)->seed, b_8);
                    FKRay _S1822 = ray_3;
                    FKSurface _S1823 = surface_11;
                    Facets _S1824 = facets_7;
                    ShadowContext _S1825 = context_5;
                    SkySample _S1826 = sampleSky_0(&_S1822, &_S1823, wavelength_15, _S1677, _S1679, _S1688, is_inside_7, _S1821, &_S1824, &_S1825);
                    float3  _S1827 = pathColor(throughput_6 * _S1826.color, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1827, 1.0f);
                }
                if(_S1820)
                {
                    path_done_0 = nee_3;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    path_done_0 = !_S1654;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    float _S1828 = rgb_to_greyscale(light_4.radiance);
                    bool _S1829 = !(_S1828 > 0.0f);
                    if(_S1829)
                    {
                        return _S1417;
                    }
                    float3  _S1830 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1830, 1.0f);
                }
                if(_S1426)
                {
                    path_done_0 = _S1421 == 2U;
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
                    float3  _S1831 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1831, 1.0f);
                }
                if(_S1426)
                {
                    path_done_0 = _S1421 == 1U;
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
                    path_done_0 = !_S1654;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    float3  _S1832 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1832, 1.0f);
                }
                return _S1417;
            }
            else
            {
                if(_S1707)
                {
                    _S1782 = scatter_2;
                }
                else
                {
                    _S1782 = false;
                }
                if(_S1782)
                {
                    bool _S1833 = b_8 > 0U;
                    if(_S1833)
                    {
                        Reservoir candidate_4 = chain_1;
                        if(_S1722)
                        {
                            float3  _S1834 = safeDivide(throughput_6 * emission_1, chain_throughput_2);
                            (&candidate_4)->radiance = _S1834;
                        }
                        else
                        {
                            if(_S1654)
                            {
                                candidate_4 = here_0;
                            }
                        }
                        float3  _S1835 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                        Reservoir _S1836 = withEnd(candidate_4, 1U, b_8, _S1835, counts_9);
                        offer(sel_4, _S1836, _S1835 * make_float3 (scale_5) / make_float3 (density_13));
                    }
                    else
                    {
                        float3  _S1837 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                        float3  _S1838 = clampContribution(_S1837, sel_4->clamps.x / scale_5);
                        float3  _S1839 = sel_4->glow + _S1838;
                        sel_4->glow = _S1839;
                    }
                    if(nee_3)
                    {
                        float3  _S1840 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_15);
                        Reservoir candidate_5 = chain_1;
                        if(_S1722)
                        {
                            float3  _S1841 = safeDivide(_S1840, chain_throughput_2);
                            (&candidate_5)->radiance = _S1841;
                            bool _S1842 = blurs(_S1446, min_pdf_4);
                            uint _S1843 = suffixBounces(counts_9, (&chain_1)->bounces, false, _S1842);
                            (&candidate_5)->bounces = _S1843;
                        }
                        else
                        {
                            if(_S1654)
                            {
                                candidate_5 = here_0;
                                uint _S1844 = insertBits_0((&candidate_5)->path, 1U, 21U, 1U);
                                (&candidate_5)->path = _S1844;
                                (&candidate_5)->dir = light_4.dir;
                                (&candidate_5)->radiance = light_4.radiance;
                            }
                            else
                            {
                                uint _S1845 = insertBits_0(strata_2, b_8 + 1U, 5U, 5U);
                                uint _S1846 = insertBits_0(_S1845, 2U, 10U, 2U);
                                (&candidate_5)->path = _S1846;
                            }
                        }
                        Reservoir _S1847 = withEnd(candidate_5, 0U, b_8, _S1840, counts_9);
                        offer(sel_4, _S1847, _S1840 * make_float3 (scale_5) / make_float3 (density_13));
                    }
                    if(nee_3)
                    {
                        refracted_9 = !_S1681;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        bool _S1848 = environmentMapped_0();
                        _S1783 = _S1848;
                    }
                    else
                    {
                        _S1783 = false;
                    }
                    if(_S1783)
                    {
                        _S1784 = b_8 < last_b_1;
                    }
                    else
                    {
                        _S1784 = false;
                    }
                    if(_S1784)
                    {
                        uint _S1849 = noiseAddress((&r_7)->seed, b_8);
                        FKRay _S1850 = ray_3;
                        FKSurface _S1851 = surface_11;
                        Facets _S1852 = facets_7;
                        ShadowContext _S1853 = context_5;
                        SkySample _S1854 = sampleSky_0(&_S1850, &_S1851, wavelength_15, _S1677, _S1679, _S1688, is_inside_7, _S1849, &_S1852, &_S1853);
                        float3  _S1855 = pathColor(throughput_6 * _S1854.color, spectral_weight_1, wavelength_15);
                        Reservoir candidate_6 = chain_1;
                        if(_S1722)
                        {
                            float3  _S1856 = safeDivide(_S1855, chain_throughput_2);
                            (&candidate_6)->radiance = _S1856;
                            bool _S1857 = blurs(_S1446, min_pdf_4);
                            uint _S1858 = suffixBounces(counts_9, (&chain_1)->bounces, false, _S1857);
                            (&candidate_6)->bounces = _S1858;
                        }
                        else
                        {
                            if(_S1654)
                            {
                                candidate_6 = here_0;
                                uint _S1859 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S1859;
                                (&candidate_6)->dir = _S1854.dir;
                                (&candidate_6)->radiance = _S1854.radiance;
                            }
                            else
                            {
                                uint _S1860 = insertBits_0(strata_2, b_8 + 1U, 5U, 5U);
                                uint _S1861 = insertBits_0(_S1860, 2U, 10U, 2U);
                                (&candidate_6)->path = _S1861;
                            }
                        }
                        Reservoir _S1862 = withEnd(candidate_6, 4U, b_8, _S1855, counts_9);
                        offer(sel_4, _S1862, _S1855 * make_float3 (scale_5) / make_float3 (density_13));
                    }
                }
            }
            throughput_7 = throughput_6;
            density_14 = density_13;
        }
        if(scatter_2)
        {
            if(_S1693)
            {
                _S1781 = true;
            }
            else
            {
                _S1781 = _S1697;
            }
        }
        else
        {
            _S1781 = false;
        }
        uint last_b_2;
        uint counts_10;
        uint b_9;
        bool wrong_side_0;
        bool _S1863;
        bool last_0;
        bool _S1864;
        bool _S1865;
        bool straight_0;
        bool _S1866;
        bool _S1867;
        bool _S1868;
        bool _S1869;
        bool _S1870;
        bool _S1871;
        bool _S1872;
        bool _S1873;
        bool _S1874;
        bool _S1875;
        bool _S1876;
        bool collides_1;
        bool _S1877;
        bool _S1878;
        bool _S1879;
        bool _S1880;
        bool diffused_2;
        bool _S1881;
        bool passes_2;
        bool _S1882;
        bool _S1883;
        bool _S1884;
        bool _S1885;
        bool _S1886;
        bool _S1887;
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
        if(_S1781)
        {
            if(replay_1)
            {
                viewed_2 = _S1736;
            }
            else
            {
                viewed_2 = false;
            }
            uint _S1888 = extractBits_0((&r_7)->path, 15U, 3U);
            uint _S1889 = extractBits_0((&r_7)->path, 18U, 3U);
            uint _S1890 = _slang_select(_S1735, _S1889,_S1888);
            float3  _S1891 = (&r_7)->dir;
            bool refracted_10 = _S1890 == 1U;
            SampleBSDF _S1892 = SampleBSDF_x24init_0(_S1416, _S1416, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_6 = _S1892;
            if(_S1691)
            {
                _S1782 = !_S1681;
            }
            else
            {
                _S1782 = false;
            }
            Facets facets_8;
            BSDFMaterial material_33;
            if(_S1782)
            {
                ClosurePick_0 _S1893 = closuresPick_0((&ray_3)->unit_direction, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1677, (&surface_11)->random_state);
                bool _S1894 = (_S1893.total_4) > 0.0f;
                if(_S1894)
                {
                    material_33 = _S1893.material_26;
                    facets_8 = _S1893.facets_4;
                }
                else
                {
                    material_33 = material_32;
                    facets_8 = facets_7;
                }
                sky_pdf_4 = _S1893.total_4;
            }
            else
            {
                material_33 = material_32;
                sky_pdf_4 = 1.0f;
                facets_8 = facets_7;
            }
            if(viewed_2)
            {
                uint _S1895 = extractBits_0((&r_7)->path, 22U, 1U);
                bool _S1896 = is_inside_7 != (_S1895 == 1U);
                if(_S1896)
                {
                    return _S1417;
                }
                bool _S1897 = _S1420 == 1U;
                if(_S1897)
                {
                    float3  _S1898 = (fcptHitPosition((_S1428)));
                    reconnection_2 = _S1898;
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
                    BSDFMaterial _S1899 = material_33;
                    bool _S1900 = isTranslucent_0(&_S1899);
                    if(_S1900)
                    {
                        refracted_9 = _S1890 == 0U;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        float3  _S1901 = (&surface_11)->smooth_n;
                        float3  _S1902 = (&r_7)->dir;
                        float3  _S1903 = reconnection_2 - (&ray_3)->origin;
                        float3  _S1904 = _slang_select(_S1897, _S1903,_S1902);
                        _S1783 = (dot_0(_S1901, _S1904) * _S1655) < 0.0f;
                    }
                    else
                    {
                        _S1783 = false;
                    }
                    refracted_9 = _S1783;
                }
                if(_S1897)
                {
                    float3  _S1905 = (&ray_3)->origin;
                    float _S1906 = (&surface_11)->geometry_offset;
                    float3  _S1907 = (&surface_11)->smooth_n;
                    float3  _S1908 = - (&surface_11)->smooth_n;
                    bool _S1909 = is_inside_7 != refracted_9;
                    float3  _S1910 = _slang_select(_S1909, _S1908,_S1907);
                    float3  _S1911 = reconnection_2 - (_S1905 + make_float3 (_S1906) * _S1910);
                    float3  _S1912 = ((((_S1911)) * make_float3(rnorm3df(((_S1911)).x, ((_S1911)).y, ((_S1911)).z))));
                    throughput_9 = _S1912;
                }
                else
                {
                    throughput_9 = _S1891;
                }
                bool _S1913 = !_S1681;
                if(_S1913)
                {
                    bool _S1914 = wrongSide_0(is_inside_7, refracted_9, throughput_9, (&surface_11)->geometry_n);
                    _S1783 = _S1914;
                }
                else
                {
                    _S1783 = false;
                }
                if(_S1783)
                {
                    return _S1417;
                }
                float3  _S1915 = reconnection_2;
                reconnection_2 = throughput_9;
                last_b_2 = _S1890;
                throughput_9 = _S1915;
                wrong_side_0 = false;
            }
            else
            {
                bool _S1916 = !_S1735;
                if(_S1916)
                {
                    if(_S1691)
                    {
                        refracted_9 = !_S1681;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        _S1783 = !(sky_pdf_4 > 0.0f);
                    }
                    else
                    {
                        _S1783 = false;
                    }
                    if(_S1783)
                    {
                        if(replay_1)
                        {
                            return _S1417;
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
                        uint _S1917 = b_9 + 1U;
                        raster_1 = _S1605;
                        b_5 = _S1917;
                        diffused_0 = diffused_2;
                        is_inside_5 = is_inside_8;
                        chain_throughput_1 = chain_throughput_3;
                        reconnection_0 = reconnection_2;
                        passes_0 = passes_2;
                        continue;
                    }
                    SampleBSDF bsdf_sampled_0;
                    if(_S1681)
                    {
                        SampleBSDF _S1918 = (fcptSampleHair(((&surface_11)->hair), (material_33.albedo), (material_33.specular_tint), ((&ray_3)->unit_direction), ((&surface_11)->random_state)));
                        bsdf_sampled_0 = _S1918;
                    }
                    else
                    {
                        SampleBSDF _S1919 = sampleBSDF((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_33, _S1688.x, _S1688.y, facets_8, (&surface_11)->random_state, _S1752);
                        bsdf_sampled_0 = _S1919;
                    }
                    if(_S1681)
                    {
                        _S1784 = !(((&bsdf_sampled_0)->pdf) > 0.0f);
                    }
                    else
                    {
                        _S1784 = false;
                    }
                    if(_S1784)
                    {
                        if(replay_1)
                        {
                            return _S1417;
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
                        uint _S1917 = b_9 + 1U;
                        raster_1 = _S1605;
                        b_5 = _S1917;
                        diffused_0 = diffused_2;
                        is_inside_5 = is_inside_8;
                        chain_throughput_1 = chain_throughput_3;
                        reconnection_0 = reconnection_2;
                        passes_0 = passes_2;
                        continue;
                    }
                    bool _S1920 = !_S1681;
                    if(_S1920)
                    {
                        bool _S1921 = wrongSide_0(is_inside_7, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n);
                        wrong_side_0 = _S1921;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        _S1863 = (material_33.transmission) > 0.0f;
                    }
                    else
                    {
                        _S1863 = false;
                    }
                    if(_S1863)
                    {
                        last_0 = (material_33.roughness) > 0.0f;
                    }
                    else
                    {
                        last_0 = false;
                    }
                    if(last_0)
                    {
                        float _S1922 = _S1688.x;
                        float _S1923 = _S1688.y;
                        Facets _S1924 = drawFacets((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_33, (&bsdf_sampled_0)->random_state);
                        SampleBSDF _S1925 = sampleBSDF((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_33, _S1922, _S1923, _S1924, (&bsdf_sampled_0)->random_state, _S1752);
                        (&bsdf_sampled_0)->unit_direction = _S1925.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S1925.refracted;
                        (&bsdf_sampled_0)->throughput = _S1925.throughput;
                        (&bsdf_sampled_0)->lobe = _S1925.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S1926 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n)) * (&surface_11)->geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S1926;
                        }
                    }
                    if(_S1691)
                    {
                        _S1864 = _S1920;
                    }
                    else
                    {
                        _S1864 = false;
                    }
                    if(_S1864)
                    {
                        float3  _S1927 = (&bsdf_sampled_0)->throughput * make_float3 (sky_pdf_4);
                        (&bsdf_sampled_0)->throughput = _S1927;
                    }
                    uint _S1928 = (&bsdf_sampled_0)->lobe;
                    float3  _S1929 = (&bsdf_sampled_0)->unit_direction;
                    bool _S1930 = (&bsdf_sampled_0)->refracted;
                    lobe_6 = bsdf_sampled_0;
                    float _S1931 = (&bsdf_sampled_0)->pdf;
                    float _S1932 = _slang_select(wrong_side_0, 0.0f,_S1931);
                    (&lobe_6)->pdf = _S1932;
                    reconnection_2 = _S1929;
                    last_b_2 = _S1928;
                    refracted_9 = _S1930;
                }
                else
                {
                    reconnection_2 = _S1891;
                    last_b_2 = _S1890;
                    wrong_side_0 = false;
                    refracted_9 = refracted_10;
                }
                throughput_9 = reconnection_1;
            }
            if(viewed_2)
            {
                _S1783 = true;
            }
            else
            {
                _S1783 = _S1735;
            }
            if(_S1783)
            {
                if(_S1681)
                {
                    SampleBSDF _S1933 = (fcptConnectHair(((&surface_11)->hair), (material_33.albedo), (material_33.specular_tint), ((&ray_3)->unit_direction), (reconnection_2)));
                    lobe_6 = _S1933;
                }
                else
                {
                    bool _S1934 = !_S1691;
                    if(_S1934)
                    {
                        _S1784 = true;
                    }
                    else
                    {
                        _S1784 = sky_pdf_4 > 0.0f;
                    }
                    if(_S1784)
                    {
                        float3  _S1935 = (&ray_3)->unit_direction;
                        float3  _S1936 = negate_0(_S1935);
                        float _S1937 = sign_0(_S1655);
                        float3  _S1938 = (&surface_11)->smooth_n * make_float3 (_S1937);
                        float _S1939 = dot_0(_S1938, reconnection_2);
                        float _S1940 = material_33.roughness;
                        float _S1941 = _S1940 * _S1940;
                        AnisotropicFrame _S1942 = anisotropicFrame(material_33, _S1938);
                        SheenProfile _S1943 = sheenProfile(_S1936, _S1938, material_33);
                        CoatFrame _S1944 = coatFrame(material_33, _S1938);
                        float3  _S1945 = coatSeries(_S1944, material_33);
                        float3  _S1946 = reflectedHalf(_S1935, reconnection_2);
                        bool _S1947 = last_b_2 == 1U;
                        if(_S1947)
                        {
                            float3  _S1948 = refractedHalf(_S1935, reconnection_2, (&surface_11)->smooth_n, _S1688.x, _S1688.y);
                            throughput_10 = _S1948;
                        }
                        else
                        {
                            throughput_10 = _S1946;
                        }
                        Facets _S1949 = facets_8;
                        float3  _S1950 = facets_8.coat_h;
                        bool _S1951 = (dot_0(_S1950, _S1950)) > 0.0f;
                        float3  _S1952 = _slang_select(_S1951, _S1946,_S1416);
                        float _S1953 = _S1688.x;
                        float _S1954 = _S1688.y;
                        Weights _S1955 = lobeWeights(_S1935, _S1936, _S1938, facets_8.h, _S1949.coat_h, throughput_10, _S1952, _S1942, _S1943, _S1944, _S1945, material_33, _S1953, _S1954);
                        switch(last_b_2)
                        {
                        case 0U:
                            {
                                float _S1956 = diffusePDF(_S1939, (F32_abs((_S1655))), material_33, _S1955);
                                float3  _S1957 = diffuseBSDF(reconnection_2, _S1938, material_33, _S1955);
                                spread_5 = _S1956;
                                throughput_11 = _S1957;
                                break;
                            }
                        case 1U:
                            {
                                float _S1958 = dot_0(reconnection_2, throughput_10);
                                float _S1959 = vndfPDF(_S1936, throughput_10, _S1938, (F32_abs((_S1655))), _S1941, _S1942, _S1955.v_dot_h);
                                float _S1960 = refractPDF(_S1958, _S1959, _S1955, _S1953, _S1954);
                                float _S1961 = maskingG1(reconnection_2, _S1938, -1.0f, _S1941, _S1942);
                                float3  _S1962 = refractBSDF(_S1961, material_33, _S1955);
                                spread_5 = _S1960;
                                throughput_11 = _S1962;
                                break;
                            }
                        case 4U:
                            {
                                float _S1963 = sheenVelvetPDF(_S1939, (F32_abs((_S1655))), _S1955);
                                float3  _S1964 = sheenVelvetBSDF(reconnection_2, _S1936, _S1946, _S1938, material_33, _S1955);
                                spread_5 = _S1963;
                                throughput_11 = _S1964;
                                break;
                            }
                        case 5U:
                            {
                                float _S1965 = coatPDF(_S1936, _S1952, _S1944, _S1955);
                                float3  _S1966 = coatBSDF(_S1955);
                                spread_5 = _S1965;
                                throughput_11 = _S1966;
                                break;
                            }
                        case 6U:
                            {
                                ToonProfile _S1967 = toonProfile(_S1936, _S1938, material_33);
                                float _S1968 = toonPDF(reconnection_2, _S1938, _S1967, _S1955);
                                float3  _S1969 = toonBSDF(reconnection_2, _S1938, _S1967, _S1955);
                                spread_5 = _S1968;
                                throughput_11 = _S1969;
                                break;
                            }
                        default:
                            {
                                float _S1970 = vndfPDF(_S1936, throughput_10, _S1938, (F32_abs((_S1655))), _S1941, _S1942, _S1955.v_dot_h);
                                float _S1971 = reflectPDF(_S1970, _S1955);
                                float _S1972 = maskingG1(reconnection_2, _S1938, 1.0f, _S1941, _S1942);
                                float3  _S1973 = reflectBSDF(_S1972, _S1955);
                                spread_5 = _S1971;
                                throughput_11 = _S1973;
                                break;
                            }
                        }
                        bool _S1974 = spread_5 > 0.0f;
                        if(_S1974)
                        {
                            if(_S1691)
                            {
                                float3  lobe_throughput_0 = throughput_11 * make_float3 (sky_pdf_4);
                                chain_throughput_3 = lobe_throughput_0;
                            }
                            else
                            {
                                chain_throughput_3 = throughput_11;
                            }
                            SampleBSDF _S1975 = SampleBSDF_x24init_0(reconnection_2, chain_throughput_3, (&surface_11)->random_state, _S1947, last_b_2, spread_5);
                            lobe_6 = _S1975;
                        }
                    }
                }
            }
            bool _S1976 = last_b_2 == 0U;
            if(_S1976)
            {
                _S1784 = true;
            }
            else
            {
                _S1784 = last_b_2 == 4U;
            }
            if(_S1784)
            {
                _S1863 = true;
            }
            else
            {
                _S1863 = last_b_2 == 6U;
            }
            BSDFMaterial _S1977 = material_33;
            BSDFMaterial _S1978 = material_33;
            bool _S1979 = last_b_2 == 5U;
            float _S1980 = _slang_select(_S1979, _S1978.coat_roughness,_S1977.roughness);
            bool _S1981 = !_S1681;
            if(_S1981)
            {
                last_0 = !_S1863;
            }
            else
            {
                last_0 = false;
            }
            if(last_0)
            {
                bool _S1982 = _S1980 == 0.0f;
                if(_S1982)
                {
                    _S1864 = true;
                }
                else
                {
                    bool _S1983 = last_b_2 == 1U;
                    if(_S1983)
                    {
                        _S1864 = (_S1688.x) == (_S1688.y);
                    }
                    else
                    {
                        _S1864 = false;
                    }
                }
            }
            else
            {
                _S1864 = false;
            }
            if(_S1981)
            {
                _S1865 = last_b_2 == 1U;
            }
            else
            {
                _S1865 = false;
            }
            if(_S1865)
            {
                straight_0 = (material_33.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_1)
            {
                _S1866 = _S1981;
            }
            else
            {
                _S1866 = false;
            }
            if(_S1866)
            {
                _S1867 = last_b_2 == 1U;
            }
            else
            {
                _S1867 = false;
            }
            if(_S1867)
            {
                _S1868 = (_S1688.x) == (_S1688.y);
            }
            else
            {
                _S1868 = false;
            }
            if(_S1695)
            {
                _S1869 = !straight_0;
            }
            else
            {
                _S1869 = false;
            }
            if(_S1869)
            {
                _S1870 = true;
            }
            else
            {
                if(_S1981)
                {
                    uint _S1984 = droppedLobes(_S1679, material_33);
                    _S1870 = ((_S1984 >> last_b_2) & 1U) == 1U;
                }
                else
                {
                    _S1870 = false;
                }
            }
            if(_S1870)
            {
                if(replay_1)
                {
                    return _S1417;
                }
                b_9 = b_8;
                path_done_0 = true;
                layered_0 = layered_1;
                viewed_0 = _S1868;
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
                uint _S1917 = b_9 + 1U;
                raster_1 = _S1605;
                b_5 = _S1917;
                diffused_0 = diffused_2;
                is_inside_5 = is_inside_8;
                chain_throughput_1 = chain_throughput_3;
                reconnection_0 = reconnection_2;
                passes_0 = passes_2;
                continue;
            }
            BSDFMaterial _S1985 = material_33;
            bool _S1986 = isTranslucent_0(&_S1985);
            if(_S1986)
            {
                _S1871 = _S1976;
            }
            else
            {
                _S1871 = false;
            }
            if(_S1871)
            {
                _S1872 = (dot_0(reconnection_2, (&surface_11)->geometry_n)) < 0.0f;
            }
            else
            {
                _S1872 = false;
            }
            bool _S1987 = ((&lobe_6)->pdf) > 0.0f;
            if(_S1987)
            {
                if(_S1863)
                {
                    _S1873 = true;
                }
                else
                {
                    _S1873 = ((&lobe_6)->pdf * (&prev_1)->cos / ((&hit_3)->distance * (&hit_3)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S1873 = false;
            }
            bool _S1988 = ((&lobe_6)->pdf) > 0.0f;
            if(_S1988)
            {
                if(_S1863)
                {
                    _S1874 = true;
                }
                else
                {
                    _S1874 = _S1980 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1874 = false;
            }
            bool _S1989 = _S1421 == 1U;
            if(_S1989)
            {
                _S1875 = true;
            }
            else
            {
                _S1875 = _S1421 == 2U;
            }
            bool _S1990 = environmentMapped_0();
            if(nee_3)
            {
                _S1876 = !_S1864;
            }
            else
            {
                _S1876 = false;
            }
            if(_S1876)
            {
                collides_1 = !wrong_side_0;
            }
            else
            {
                collides_1 = false;
            }
            if(collides_1)
            {
                _S1877 = ((&lobe_6)->pdf) > 0.0f;
            }
            else
            {
                _S1877 = false;
            }
            if(_S1877)
            {
                if(_S1735)
                {
                    _S1878 = _S1873;
                }
                else
                {
                    _S1878 = false;
                }
                if(_S1878)
                {
                    if(_S1875)
                    {
                        _S1879 = true;
                    }
                    else
                    {
                        if(_S1743)
                        {
                            _S1879 = _S1423;
                        }
                        else
                        {
                            _S1879 = false;
                        }
                        if(_S1879)
                        {
                            _S1880 = _S1990;
                        }
                        else
                        {
                            _S1880 = false;
                        }
                        _S1879 = _S1880;
                    }
                }
                else
                {
                    _S1879 = false;
                }
                if(_S1879)
                {
                    _S1880 = true;
                }
                else
                {
                    bool _S1991 = !_S1735;
                    if(_S1991)
                    {
                        _S1880 = b_8 < last_b_1;
                    }
                    else
                    {
                        _S1880 = false;
                    }
                    if(_S1880)
                    {
                        bool _S1992 = !viewed_2;
                        if(_S1992)
                        {
                            diffused_2 = true;
                        }
                        else
                        {
                            if(_S1874)
                            {
                                if(_S1875)
                                {
                                    diffused_2 = true;
                                }
                                else
                                {
                                    bool _S1993 = _S1420 == 3U;
                                    if(_S1993)
                                    {
                                        diffused_2 = _S1990;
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
                    _S1880 = diffused_2;
                }
                _S1878 = _S1880;
            }
            else
            {
                _S1878 = false;
            }
            float _S1994 = (&lobe_6)->pdf;
            if(_S1691)
            {
                _S1879 = _S1981;
            }
            else
            {
                _S1879 = false;
            }
            if(_S1879)
            {
                if(_S1878)
                {
                    _S1880 = true;
                }
                else
                {
                    _S1880 = _S1446 < 4.294967296e+09f;
                }
            }
            else
            {
                _S1880 = false;
            }
            if(_S1880)
            {
                if(refracted_9)
                {
                    diffused_2 = true;
                }
                else
                {
                    BSDFMaterial _S1995 = material_33;
                    bool _S1996 = isTranslucent_0(&_S1995);
                    if(_S1996)
                    {
                        diffused_2 = _S1976;
                    }
                    else
                    {
                        diffused_2 = false;
                    }
                    if(diffused_2)
                    {
                        _S1881 = (dot_0((&surface_11)->smooth_n, reconnection_2) * _S1655) < 0.0f;
                    }
                    else
                    {
                        _S1881 = false;
                    }
                    diffused_2 = _S1881;
                }
                float _S1997 = closuresDensity_0((&ray_3)->unit_direction, reconnection_2, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1677, _S1688.x, _S1688.y, diffused_2, (&surface_11)->random_state);
                spread_5 = _S1997;
            }
            else
            {
                spread_5 = _S1994;
            }
            if(nee_3)
            {
                diffused_2 = !_S1864;
            }
            else
            {
                diffused_2 = false;
            }
            if(diffused_2)
            {
                _S1881 = !wrong_side_0;
            }
            else
            {
                _S1881 = false;
            }
            if(_S1881)
            {
                float3  _S1998 = (&surface_11)->smooth_n;
                float3  _S1999 = - (&surface_11)->smooth_n;
                float3  _S2000 = _slang_select(_S1872, _S1999,_S1998);
                float3  _S2001 = (&ray_3)->origin;
                float3  _S2002 = (&surface_11)->smooth_n;
                float3  _S2003 = _slang_select(_S1685, _S1416,_S2002);
                NEEVertex _S2004 = NEEVertex_x24init_0(false, spread_5, _S2001, _S2003, (&ray_3)->origin + make_float3 ((&surface_11)->geometry_offset) * _S2000);
                nee_vertex_1 = _S2004;
            }
            else
            {
                if(_S1681)
                {
                    passes_2 = true;
                }
                else
                {
                    passes_2 = last_b_2 != 1U;
                }
                if(passes_2)
                {
                    _S1882 = true;
                }
                else
                {
                    _S1882 = (_S1688.x) != (_S1688.y);
                }
                if(_S1882)
                {
                    (&nee_vertex_1)->none = true;
                }
            }
            if(_S1735)
            {
                bool _S2005 = !_S1873;
                if(_S2005)
                {
                    return _S1417;
                }
                bool _S2006 = _S1421 != 1U;
                if(_S2006)
                {
                    passes_2 = _S1421 != 2U;
                }
                else
                {
                    passes_2 = false;
                }
                if(passes_2)
                {
                    if(_S1743)
                    {
                        path_done_0 = _S1423;
                    }
                    else
                    {
                        path_done_0 = false;
                    }
                    if(path_done_0)
                    {
                        float _S2007 = _slang_select(nee_3, spread_5,0.0f);
                        float _S2008 = escapeWeight_0(_S2007, (&r_7)->dir);
                        density_16 = _S2008;
                    }
                    else
                    {
                        density_16 = 1.0f;
                    }
                    bool _S2009 = _S1419 < _S1418;
                    if(_S2009)
                    {
                        bool _S2010 = suffixWithin(counts_9, (&r_7)->bounces, limits_2);
                        path_done_0 = !_S2010;
                    }
                    else
                    {
                        path_done_0 = false;
                    }
                    if(path_done_0)
                    {
                        return _S1417;
                    }
                    bool _S2011 = blurs(_S1446, (F32_min((min_pdf_4), (spread_5))));
                    if(_S2009)
                    {
                        if(_S2011)
                        {
                            path_done_0 = true;
                        }
                        else
                        {
                            uint _S2012 = extractBits_0((&r_7)->bounces, 31U, 1U);
                            path_done_0 = _S2012 == 1U;
                        }
                    }
                    else
                    {
                        path_done_0 = false;
                    }
                    if(path_done_0)
                    {
                        return _S1417;
                    }
                    return Shift_x24init_0(throughput_7 * ((&lobe_6)->throughput * make_float3 ((&lobe_6)->pdf)) * (&r_7)->radiance * make_float3 (density_16) / make_float3 ((&r_7)->jac), density_14 * (&lobe_6)->pdf / (&r_7)->jac);
                }
                float3  _S2013 = throughput_7 * make_float3 ((&lobe_6)->pdf);
                float _S2014 = density_14 * (&lobe_6)->pdf;
                throughput_10 = _S2013;
                density_16 = _S2014;
            }
            else
            {
                throughput_10 = throughput_7;
                density_16 = density_14;
            }
            uint _S2015 = (fcptLayers((hit_3)));
            bool _S2016 = _S2015 > 1U;
            if(_S2016)
            {
                passes_2 = (last_b_2 == 1U) != passed_1;
            }
            else
            {
                passes_2 = false;
            }
            if(viewed_2)
            {
                _S1882 = passes_2;
            }
            else
            {
                _S1882 = false;
            }
            if(_S1882)
            {
                return _S1417;
            }
            if(replay_1)
            {
                _S1883 = b_8 <= _S1427;
            }
            else
            {
                _S1883 = false;
            }
            if(_S1883)
            {
                _S1884 = _S1654;
            }
            else
            {
                _S1884 = false;
            }
            if(_S1884)
            {
                _S1885 = _S1873;
            }
            else
            {
                _S1885 = false;
            }
            if(_S1885)
            {
                _S1886 = true;
            }
            else
            {
                if(viewed_2)
                {
                    _S1886 = !_S1874;
                }
                else
                {
                    _S1886 = false;
                }
            }
            if(_S1886)
            {
                return _S1417;
            }
            if(viewed_2)
            {
                float3  _S2017 = throughput_10 * ((&lobe_6)->throughput * make_float3 ((&lobe_6)->pdf));
                float _S2018 = (&lobe_6)->pdf;
                throughput_11 = _S2017;
                density_17 = _S2018;
            }
            else
            {
                float3  _S2019 = throughput_10 * max_0((&lobe_6)->throughput, _S1416);
                throughput_11 = _S2019;
                density_17 = density_16;
            }
            if(_S1707)
            {
                _S1887 = !_S1722;
            }
            else
            {
                _S1887 = false;
            }
            bool _S2020;
            if(_S1887)
            {
                _S2020 = _S1654;
            }
            else
            {
                _S2020 = false;
            }
            bool _S2021;
            if(_S2020)
            {
                _S2021 = _S1873;
            }
            else
            {
                _S2021 = false;
            }
            if(_S2021)
            {
                chain_1 = here_0;
                uint _S2022 = insertBits_0((&chain_1)->path, last_b_2, 18U, 3U);
                uint _S2023 = _slang_select(nee_3, 1U,0U);
                uint _S2024 = insertBits_0(_S2022, _S2023, 21U, 1U);
                (&chain_1)->path = _S2024;
                float _S2025 = (&chain_1)->jac * (&lobe_6)->pdf;
                (&chain_1)->jac = _S2025;
                (&chain_1)->dir = reconnection_2;
                uint _S2026 = counts_9 & 3749574623U;
                (&chain_1)->bounces = _S2026;
                chain_throughput_3 = throughput_11;
            }
            else
            {
                chain_throughput_3 = chain_throughput_2;
            }
            Vertex _S2027 = Vertex_x24init_0(_S1874, last_b_2, (&lobe_6)->pdf, (F32_abs((dot_0((&surface_11)->geometry_n, reconnection_2)))), is_inside_7);
            prev_1 = _S2027;
            bool _S2028 = !_S1864;
            bool _S2029;
            if(_S2028)
            {
                _S2029 = !straight_0;
            }
            else
            {
                _S2029 = false;
            }
            bool _S2030;
            if(_S2029)
            {
                _S2030 = !passes_2;
            }
            else
            {
                _S2030 = false;
            }
            if(_S2030)
            {
                float _S2031 = (F32_min((min_pdf_4), (spread_5)));
                min_pdf_5 = _S2031;
            }
            else
            {
                min_pdf_5 = min_pdf_4;
            }
            bool _S2032 = !straight_0;
            bool _S2033;
            if(_S2032)
            {
                _S2033 = !passes_2;
            }
            else
            {
                _S2033 = false;
            }
            if(_S2033)
            {
                uint _S2034 = bounceKind(last_b_2, _S1872);
                uint _S2035 = taken(counts_9, _S2034);
                counts_10 = _S2035;
                diffused_3 = _S1863;
            }
            else
            {
                counts_10 = counts_9;
                diffused_3 = diffused_1;
            }
            bool _S2036 = last_b_2 == 1U;
            bool _S2037;
            if(_S2036)
            {
                _S2037 = (_S1688.x) == (_S1688.y);
            }
            else
            {
                _S2037 = false;
            }
            float sky_pdf_5 = _slang_select(_S2037, sky_pdf_3,spread_5);
            float _S2038 = _slang_select(_S1681, 0.0f,sky_pdf_5);
            float _S2039 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_6)->pdf))))), (3.14159274101257324f)));
            float _S2040 = _slang_select(_S2028, _S2039,0.0f);
            float _S2041 = spread_4 + _S2040;
            bool _S2042;
            if(refracted_9)
            {
                _S2042 = !_S1872;
            }
            else
            {
                _S2042 = false;
            }
            if(_S2042)
            {
                bool _S2043 = !is_inside_7;
                is_inside_8 = _S2043;
            }
            else
            {
                is_inside_8 = is_inside_7;
            }
            FKSurface _S2044 = surface_11;
            bool _S2045 = boundsVolume_0(&_S2044);
            bool _S2046;
            if(_S2045)
            {
                _S2046 = !passes_2;
            }
            else
            {
                _S2046 = false;
            }
            if(_S2046)
            {
                FKSurface faced_2 = surface_11;
                float3  _S2047 = (&surface_11)->geometry_n;
                float3  _S2048 = - (&surface_11)->geometry_n;
                float3  _S2049 = _slang_select(turned_1, _S2048,_S2047);
                (&faced_2)->geometry_n = _S2049;
                FKMedium _S2050 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S2051 = (fcptOutsideMedium((hit_3)));
                FKSurface _S2052 = faced_2;
                FKMedium _S2053 = _S2050;
                FKMedium _S2054 = _S2051;
                MediumSides _S2055 = mediumSides_0(&_S2052, &_S2053, filling_2, (&ray_3)->unit_direction, &_S2054);
                bool _S2056 = ((dot_0(reconnection_2, (&surface_11)->geometry_n)) > 0.0f) == ((dot_0((&surface_11)->geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S2057 = _slang_select(_S2056, _S2055.front.scatter,_S2055.behind.scatter);
                scatter_in_0 = _S2057;
                float3  _S2058 = scatter_in_0;
                float _S2059 = upsample(scatter_in_0, wavelength_15);
                float3  _S2060 = make_float3 (_S2059);
                float3  _S2061 = _slang_select(_S1730, _S2060,_S2058);
                scatter_in_0 = _S2061;
                float3  _S2062 = _slang_select(_S2056, _S2055.front.extinction,_S2055.behind.extinction);
                extinction_in_0 = _S2062;
                float3  _S2063 = extinction_in_0;
                float _S2064 = upsample(extinction_in_0, wavelength_15);
                float3  _S2065 = make_float3 (_S2064);
                float3  _S2066 = _slang_select(_S1730, _S2065,_S2063);
                extinction_in_0 = _S2066;
                float _S2067 = _slang_select(_S2056, _S2055.front.g,_S2055.behind.g);
                g_in_0 = _S2067;
                uint _S2068 = _S2055.fillings.x;
                uint _S2069 = _S2055.fillings.y;
                uint _S2070 = _slang_select(_S2056, _S2069,_S2068);
                bool _S2071 = (fcptVaryingUsed());
                uint _S2072 = _slang_select(_S2071, _S2070,4294967295U);
                filling_2 = _S2072;
            }
            (&ray_3)->unit_direction = reconnection_2;
            bool _S2073 = !passes_2;
            if(_S2073)
            {
                float _S2074 = (&surface_11)->geometry_offset;
                float _S2075 = _slang_select(straight_0, 0.0f,_S2074);
                float3  _S2076 = (&surface_11)->smooth_n;
                float3  _S2077 = - (&surface_11)->smooth_n;
                bool _S2078 = is_inside_8 != _S1872;
                float3  _S2079 = _slang_select(_S2078, _S2077,_S2076);
                float3  _S2080 = (&ray_3)->origin + make_float3 (_S2075) * _S2079;
                (&ray_3)->origin = _S2080;
            }
            throughput_10 = throughput_11;
            density_16 = density_17;
            viewed_2 = _S1868;
            reconnection_2 = throughput_9;
            sky_pdf_4 = _S2038;
            spread_5 = _S2041;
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
        bool _S2081 = !scatter_2;
        if(_S2081)
        {
            _S1782 = true;
        }
        else
        {
            _S1782 = straight_0;
        }
        if(_S1782)
        {
            refracted_9 = true;
        }
        else
        {
            refracted_9 = passes_2;
        }
        if(refracted_9)
        {
            _S1783 = last_b_1 < 30U;
        }
        else
        {
            _S1783 = false;
        }
        if(_S1783)
        {
            uint last_b_3 = last_b_1 + 1U;
            last_b_2 = last_b_3;
        }
        else
        {
            last_b_2 = last_b_1;
        }
        if(_S2081)
        {
            _S1784 = true;
        }
        else
        {
            _S1784 = straight_0;
        }
        uint counts_11;
        if(_S1784)
        {
            uint _S2082 = counted(counts_10, 24U);
            counts_11 = _S2082;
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
        bool _S2083 = b_8 >= last_b_2;
        if(_S2083)
        {
            if(nee_3)
            {
                _S1863 = true;
            }
            else
            {
                _S1863 = _S2081;
            }
        }
        else
        {
            _S1863 = false;
        }
        if(_S1695)
        {
            bool _S2084 = !_S1697;
            last_0 = _S2084;
        }
        else
        {
            last_0 = _S1863;
        }
        if(replay_1)
        {
            _S1864 = last_0;
        }
        else
        {
            _S1864 = false;
        }
        if(_S1864)
        {
            return _S1417;
        }
        if(_S1707)
        {
            if(collides_0)
            {
                float3  _S2085 = pathColor(throughput_10 * emission_1, spectral_weight_1, wavelength_15);
                Reservoir candidate_7 = chain_1;
                uint _S2086 = extractBits_0((&chain_1)->path, 10U, 2U);
                bool _S2087 = _S2086 == 1U;
                if(_S2087)
                {
                    float3  _S2088 = safeDivide(_S2085, chain_throughput_3);
                    (&candidate_7)->radiance = _S2088;
                }
                Reservoir _S2089 = withEnd(candidate_7, 2U, b_8, _S2085, counts_11);
                offer(sel_4, _S2089, _S2085 * make_float3 (scale_5) / make_float3 (density_16));
            }
            if(collides_0)
            {
                _S1865 = true;
            }
            else
            {
                _S1865 = scatter_2;
            }
            if(_S1865)
            {
                float _S2090 = survivalProbability(abs_0(throughput_10), density_16);
                density_17 = _S2090;
            }
            else
            {
                density_17 = 1.0f;
            }
            if(last_0)
            {
                _S1866 = true;
            }
            else
            {
                bool _S2091 = density_17 < 1.0f;
                if(_S2091)
                {
                    uint _S2092 = noiseAddress((&r_7)->seed, b_8);
                    Random _S2093 = draw(_S2092, 8U);
                    _S1866 = density_17 < (_S2093.value);
                }
                else
                {
                    _S1866 = false;
                }
            }
            if(_S1866)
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
                uint _S1917 = b_9 + 1U;
                raster_1 = _S1605;
                b_5 = _S1917;
                diffused_0 = diffused_2;
                is_inside_5 = is_inside_8;
                chain_throughput_1 = chain_throughput_3;
                reconnection_0 = reconnection_2;
                passes_0 = passes_2;
                continue;
            }
            float _S2094 = density_16 * density_17;
            density_17 = _S2094;
        }
        else
        {
            density_17 = density_16;
        }
        uint _S2095 = layer_2 ^ 1U;
        uint _S2096 = _slang_select(passes_2, _S2095,0U);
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
            layer_1 = _S2096;
            passed_0 = passes_2;
            throughput_3 = throughput_10;
            min_pdf_2 = min_pdf_5;
            diffused_2 = diffused_3;
            counts_7 = counts_11;
            density_11 = density_17;
            sky_pdf_1 = sky_pdf_4;
            spread_1 = spread_5;
            passes_2 = false;
            uint _S1917 = b_9 + 1U;
            raster_1 = _S1605;
            b_5 = _S1917;
            diffused_0 = diffused_2;
            is_inside_5 = is_inside_8;
            chain_throughput_1 = chain_throughput_3;
            reconnection_0 = reconnection_2;
            passes_0 = passes_2;
            continue;
        }
        if(straight_0)
        {
            _S1865 = true;
        }
        else
        {
            _S1865 = _S1681;
        }
        if(_S1865)
        {
            _S1866 = true;
        }
        else
        {
            _S1866 = collides_0;
        }
        bool _S2097 = !_S1866;
        if(_S2097)
        {
            hit_3 = _S1753;
        }
        FKRay _S2098 = ray_3;
        float _S2099 = distance_3(reconnection_2, (&ray_3)->origin) * 1.0010000467300415f;
        if(replay_1)
        {
            _S1867 = _S1736;
        }
        else
        {
            _S1867 = false;
        }
        if(_S1867)
        {
            _S1868 = _S1420 == 1U;
        }
        else
        {
            _S1868 = false;
        }
        float _S2100 = _slang_select(_S1868, _S2099,4.294967296e+09f);
        FKHit _S2101 = (fcptTraverseInstanceBVH((_S2098), (_S1622), (_S2100), (!_S1681), (hit_3), (viewed_2)));
        hit_3 = _S2101;
        if(replay_1)
        {
            _S1869 = _S1736;
        }
        else
        {
            _S1869 = false;
        }
        if(_S1869)
        {
            _S1870 = _S1420 == 1U;
        }
        else
        {
            _S1870 = false;
        }
        if(_S1870)
        {
            _S1871 = ((&hit_3)->instance_index) == (_S1428.instance_index);
        }
        else
        {
            _S1871 = false;
        }
        if(_S1871)
        {
            _S1872 = ((&hit_3)->triangle_index) == (_S1428.triangle_index);
        }
        else
        {
            _S1872 = false;
        }
        if(_S1872)
        {
            (&hit_3)->uv = _S1428.uv;
            float _S2102 = distance_3(reconnection_2, (&ray_3)->origin);
            (&hit_3)->distance = _S2102;
        }
        if(replay_1)
        {
            _S1873 = _S1736;
        }
        else
        {
            _S1873 = false;
        }
        if(_S1873)
        {
            _S1874 = _S1420 == 3U;
        }
        else
        {
            _S1874 = false;
        }
        if(_S1874)
        {
            _S1875 = ((&hit_3)->instance_index) != 4294967295U;
        }
        else
        {
            _S1875 = false;
        }
        if(_S1875)
        {
            return _S1417;
        }
        Reservoir _S2103 = r_7;
        Reservoir _S2104 = chain_1;
        uint _S2105 = filling_2;
        for(;;)
        {
            bool _S2106 = (fcptVaryingUsed());
            if(_S2106)
            {
                _S1876 = _S2105 != 4294967295U;
            }
            else
            {
                _S1876 = false;
            }
            if(_S1876)
            {
                float _S2107 = (fcptMajorant((_S2105)));
                bool _S2108 = _S2107 > 0.0f;
                collides_1 = _S2108;
            }
            else
            {
                bool _S2109 = any_0(scatter_in_0 > make_float3 (0.0f));
                collides_1 = _S2109;
            }
            if(replay_1)
            {
                _S1877 = _S1736;
            }
            else
            {
                _S1877 = false;
            }
            if(_S1877)
            {
                _S1878 = _S1420 == 1U;
            }
            else
            {
                _S1878 = false;
            }
            if(_S1878)
            {
                _S1879 = collides_1;
            }
            else
            {
                _S1879 = false;
            }
            if(_S1879)
            {
                ended_0 = _S1417;
                diffused_2 = diffused_3;
                min_pdf_3 = min_pdf_5;
                counts_8 = counts_11;
                sky_pdf_2 = sky_pdf_4;
                spread_2 = spread_5;
                width_4 = width_9;
                density_12 = density_17;
                throughput_9 = throughput_10;
                b_9 = b_8;
                _S1880 = true;
                break;
            }
            bool _S2110 = (&prev_1)->rough;
            if(_S2110)
            {
                _S1880 = !collides_1;
            }
            else
            {
                _S1880 = false;
            }
            (&prev_1)->rough = _S1880;
            uint _S2111 = b_8 + 320U;
            bool _S2112 = b_8 == 4294967295U;
            uint _S2113 = _slang_select(_S2112, 384U,_S2111);
            uint _S2114 = stream(_S2103.seed, _S2113);
            uint tracking_1 = _S2114;
            weight_2 = _S1434;
            glowed_0 = _S1416;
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
                    _S1415 = int(2);
                    break;
                }
                float _S2115 = (&hit_3)->distance;
                if(_S1876)
                {
                    float3  _S2116 = (&ray_3)->origin;
                    float3  _S2117 = (&ray_3)->unit_direction;
                    float _S2118 = (&hit_3)->distance;
                    bool _S2119 = b_9 == 4294967295U;
                    uint _S2120 = _slang_select(_S2119, 0U,b_9);
                    uint _S2121 = (&prev_1)->lobe;
                    uint _S2122 = _slang_select(_S2119, 3U,_S2121);
                    float _S2123 = (fcptTrackMedium((_S2105), (_S2116), (_S2117), (_S2118), (&tracking_1), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S2120), (_S2122), (_S2119)));
                    spread_3 = _S2123;
                }
                else
                {
                    if(collides_1)
                    {
                        uint _S2124 = noiseAddress(_S2103.seed, b_9);
                        Random _S2125 = draw(_S2124, 10U);
                        float _S2126 = 3.0f * _S2125.value;
                        uint _S2127 = (U32_min((uint(_S2126)), (2U)));
                        float _S2128 = - (F32_log((1.0f - (_S2126 - float(_S2127))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S2127);
                        spread_3 = _S2128;
                    }
                    else
                    {
                        spread_3 = _S2115;
                    }
                }
                bool _S2129 = !(spread_3 < ((&hit_3)->distance));
                if(_S2129)
                {
                    _S1415 = int(2);
                    break;
                }
                fcptScattered((scatter_in_0), (extinction_in_0));
                if(_S1876)
                {
                    _S1881 = _S1707;
                }
                else
                {
                    _S1881 = false;
                }
                if(_S1881)
                {
                    _S1882 = (b_9 + 1U) <= last_b_2;
                }
                else
                {
                    _S1882 = false;
                }
                if(_S1882)
                {
                    float3  _S2130 = pathColor(throughput_11 * glowed_0, spectral_weight_1, wavelength_15);
                    float3  _S2131 = _S2130 / make_float3 (density_12);
                    float3  _S2132 = sel_4->glow + _S2131;
                    sel_4->glow = _S2132;
                }
                else
                {
                }
                glowed_0 = _S1416;
                uint b_10 = b_9 + 1U;
                bool _S2133 = b_10 > last_b_2;
                if(_S2133)
                {
                    _S1883 = true;
                }
                else
                {
                    bool _S2134 = withinLimits(counts_8, limits_2);
                    _S1883 = !_S2134;
                }
                if(_S1883)
                {
                    _S1415 = int(1);
                    ended_0 = _S1417;
                    spread_3 = spread_2;
                    width_5 = width_4;
                    throughput_9 = throughput_11;
                    b_6 = b_10;
                    break;
                }
                float3  _S2135 = (&ray_3)->origin + make_float3 (spread_3) * (&ray_3)->unit_direction;
                (&ray_3)->origin = _S2135;
                bool _S2136 = !_S1876;
                if(_S2136)
                {
                    float3  _S2137 = flightWeight_0(scatter_in_0, extinction_in_0, spread_3, true);
                    float3  _S2138 = throughput_11 * _S2137;
                    throughput_9 = _S2138;
                }
                else
                {
                    if(_S1730)
                    {
                        float _S2139 = upsample(weight_2, wavelength_15);
                        float3  _S2140 = throughput_11 * make_float3 (_S2139);
                        throughput_9 = _S2140;
                    }
                    else
                    {
                        float3  _S2141 = throughput_11 * weight_2;
                        throughput_9 = _S2141;
                    }
                }
                uint _S2142 = stream(_S2103.seed, b_10 + 320U);
                tracking_1 = _S2142;
                weight_2 = _S1434;
                float width_12 = width_4 + spread_2 * spread_3;
                float _S2143 = spread_2 + 3.14159274101257324f;
                if(_S1707)
                {
                    _S1884 = true;
                }
                else
                {
                    bool _S2144 = b_10 == _S1427;
                    if(_S2144)
                    {
                        _S1884 = _S2136;
                    }
                    else
                    {
                        _S1884 = false;
                    }
                }
                float3  f_15;
                if(_S1884)
                {
                    float3  _S2145 = (&ray_3)->origin;
                    float3  _S2146 = (&ray_3)->unit_direction;
                    float3  _S2147 = (&ray_3)->unit_direction;
                    uint _S2148 = noiseAddress(_S2103.seed, b_10);
                    float3  _S2149 = extinction_in_0;
                    float3  _S2150 = extinction_in_0;
                    uint2  _S2151 = make_uint2 (_S2105);
                    float3  _S2152 = (&ray_3)->unit_direction;
                    uint _S2153 = arrivalLobe_0(b_10, (&prev_1)->lobe);
                    FKHit _S2154 = _S1753;
                    ShadowContext _S2155 = ShadowContext_x24init_0(_S2149, _S2150, _S2151, _S2152, b_10, _S2153, false, spread_3, width_12, &_S2154, false);
                    ShadowContext _S2156 = _S2155;
                    TreeSample _S2157 = sampleLightTree_0(_S2145, _S2146, _S2147, 0.0f, true, _S2148, &_S2156);
                    float _S2158 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S2157.dir));
                    bool _S2159 = b_10 < last_b_2;
                    if(_S2159)
                    {
                        _S1885 = (_S2157.density) > 0.0f;
                    }
                    else
                    {
                        _S1885 = false;
                    }
                    float _S2160 = _slang_select(_S1885, _S2158,0.0f);
                    float3  _S2161 = throughput_9 * _S2157.radiance;
                    float _S2162 = powerHeuristic(_S2157.density, _S2160);
                    float3  _S2163 = pathColor(_S2161 * make_float3 (_S2158 * _S2162), spectral_weight_1, wavelength_15);
                    f_15 = _S2163;
                }
                else
                {
                    f_15 = _S1416;
                }
                if(replay_1)
                {
                    _S1885 = b_10 == _S1427;
                }
                else
                {
                    _S1885 = false;
                }
                if(_S1885)
                {
                    bool _S2164 = _S1420 == 2U;
                    if(_S2164)
                    {
                        float _S2165 = resamplingTarget(f_15);
                        _S1886 = _S2165 > 0.0f;
                    }
                    else
                    {
                        _S1886 = false;
                    }
                    if(_S1886)
                    {
                        Shift _S2166 = Shift_x24init_0(f_15, 1.0f);
                        _S1415 = int(1);
                        ended_0 = _S2166;
                        spread_3 = _S2143;
                        width_5 = width_12;
                        b_6 = b_10;
                        break;
                    }
                    _S1415 = int(1);
                    ended_0 = _S1417;
                    spread_3 = _S2143;
                    width_5 = width_12;
                    b_6 = b_10;
                    break;
                }
                if(replay_1)
                {
                    _S1886 = b_10 >= last_b_2;
                }
                else
                {
                    _S1886 = false;
                }
                if(_S1886)
                {
                    _S1415 = int(1);
                    ended_0 = _S1417;
                    spread_3 = _S2143;
                    width_5 = width_12;
                    b_6 = b_10;
                    break;
                }
                if(_S1707)
                {
                    Reservoir candidate_8 = _S2104;
                    uint _S2167 = extractBits_0(_S2104.path, 24U, 8U);
                    uint _S2168 = insertBits_0(0U, _S2167, 24U, 8U);
                    uint _S2169 = extractBits_0(_S2104.path, 10U, 2U);
                    bool _S2170 = _S2169 == 1U;
                    if(_S2170)
                    {
                        float3  _S2171 = safeDivide(f_15, chain_throughput_3);
                        (&candidate_8)->radiance = _S2171;
                        bool _S2172 = blurs(_S1446, min_pdf_3);
                        uint _S2173 = suffixBounces(counts_8, _S2104.bounces, false, _S2172);
                        (&candidate_8)->bounces = _S2173;
                    }
                    else
                    {
                        uint _S2174 = insertBits_0(_S2168, b_10 + 1U, 5U, 5U);
                        uint _S2175 = insertBits_0(_S2174, 2U, 10U, 2U);
                        (&candidate_8)->path = _S2175;
                    }
                    Reservoir _S2176 = withEnd(candidate_8, 0U, b_10, f_15, counts_8);
                    offer(sel_4, _S2176, f_15 * make_float3 (scale_5) / make_float3 (density_12));
                    float _S2177 = survivalProbability(abs_0(throughput_9), density_12);
                    bool _S2178 = b_10 >= last_b_2;
                    if(_S2178)
                    {
                        _S1887 = true;
                    }
                    else
                    {
                        bool _S2179 = _S2177 < 1.0f;
                        if(_S2179)
                        {
                            uint _S2180 = noiseAddress(_S2103.seed, b_10);
                            Random _S2181 = draw(_S2180, 8U);
                            _S1887 = _S2177 < (_S2181.value);
                        }
                        else
                        {
                            _S1887 = false;
                        }
                    }
                    if(_S1887)
                    {
                        _S1415 = int(1);
                        ended_0 = _S1417;
                        spread_3 = _S2143;
                        width_5 = width_12;
                        b_6 = b_10;
                        break;
                    }
                    float _S2182 = density_12 * _S2177;
                    density_12 = _S2182;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S2183 = noiseAddress(_S2103.seed, b_10);
                float3  _S2184 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S2183, &phase_pdf_1);
                (&ray_3)->unit_direction = _S2184;
                uint _S2185 = taken(counts_8, 18U);
                float _S2186 = (F32_min((min_pdf_3), (phase_pdf_1)));
                NEEVertex _S2187 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_3)->origin, _S1416, (&ray_3)->origin);
                nee_vertex_1 = _S2187;
                Vertex _S2188 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_8);
                prev_1 = _S2188;
                float _S2189 = (&prev_1)->pdf;
                FKRay _S2190 = ray_3;
                FKHit _S2191 = (fcptTraverseInstanceBVH((_S2190), (true), (4.294967296e+09f), (false), (_S1753), (false)));
                hit_3 = _S2191;
                b_9 = b_10;
                throughput_11 = throughput_9;
                counts_8 = _S2185;
                spread_2 = _S2143;
                width_4 = width_12;
                min_pdf_3 = _S2186;
                diffused_2 = false;
                sky_pdf_2 = _S2189;
            }
            if(_S1415 != int(2))
            {
                spread_2 = spread_3;
                width_4 = width_5;
                b_9 = b_6;
                _S1880 = true;
                break;
            }
            ended_0 = _S1417;
            throughput_9 = throughput_11;
            _S1880 = false;
            break;
        }
        if(_S1880)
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
            layer_1 = _S2096;
            passed_0 = passes_2;
            throughput_3 = throughput_9;
            min_pdf_2 = min_pdf_3;
            counts_7 = counts_8;
            density_11 = density_12;
            sky_pdf_1 = sky_pdf_2;
            spread_1 = spread_2;
            passes_2 = false;
            uint _S1917 = b_9 + 1U;
            raster_1 = _S1605;
            b_5 = _S1917;
            diffused_0 = diffused_2;
            is_inside_5 = is_inside_8;
            chain_throughput_1 = chain_throughput_3;
            reconnection_0 = reconnection_2;
            passes_0 = passes_2;
            continue;
        }
        if(viewed_2)
        {
            _S1881 = b_9 == b_8;
        }
        else
        {
            _S1881 = false;
        }
        bool _S2192 = ((&hit_3)->instance_index) == 4294967295U;
        if(_S2192)
        {
            if(replay_1)
            {
                _S1882 = b_9 >= last_b_2;
            }
            else
            {
                _S1882 = false;
            }
            if(_S1882)
            {
                _S1883 = !straight_0;
            }
            else
            {
                _S1883 = false;
            }
            if(_S1883)
            {
                return _S1417;
            }
            if(replay_1)
            {
                bool _S2193 = blurs(_S1446, min_pdf_3);
                Reservoir _S2194 = r_7;
                Reservoir _S2195 = chain_1;
                FKRay _S2196 = ray_3;
                Vertex _S2197 = prev_1;
                NEEVertex _S2198 = nee_vertex_1;
                Shift _S2199 = escape_0(&_S2194, replay_1, _S1427, _S1420, _S1418, _S1421, scale_5, strata_2, &_S2195, chain_throughput_3, b_9, &_S2196, throughput_9, density_12, &_S2197, &_S2198, sky_pdf_2, spectral_weight_1, wavelength_15, counts_8, _S2193, sel_4);
                return _S2199;
            }
            bool _S2200 = b_9 < last_b_2;
            if(_S2200)
            {
                _S1884 = true;
            }
            else
            {
                _S1884 = straight_0;
            }
            if(_S1884)
            {
                bool _S2201 = blurs(_S1446, min_pdf_3);
                Reservoir _S2202 = r_7;
                Reservoir _S2203 = chain_1;
                FKRay _S2204 = ray_3;
                Vertex _S2205 = prev_1;
                NEEVertex _S2206 = nee_vertex_1;
                Shift _S2207 = escape_0(&_S2202, replay_1, _S1427, _S1420, _S1418, _S1421, scale_5, strata_2, &_S2203, chain_throughput_3, b_9, &_S2204, throughput_9, density_12, &_S2205, &_S2206, sky_pdf_2, spectral_weight_1, wavelength_15, counts_8, _S2201, sel_4);
            }
            path_done_0 = true;
            layered_0 = wrong_side_0;
            viewed_0 = _S1881;
            last_b_0 = last_b_2;
            width_3 = width_4;
            layer_1 = _S2096;
            passed_0 = passes_2;
            throughput_3 = throughput_9;
            min_pdf_2 = min_pdf_3;
            counts_7 = counts_8;
            density_11 = density_12;
            sky_pdf_1 = sky_pdf_2;
            spread_1 = spread_2;
            passes_2 = false;
            uint _S1917 = b_9 + 1U;
            raster_1 = _S1605;
            b_5 = _S1917;
            diffused_0 = diffused_2;
            is_inside_5 = is_inside_8;
            chain_throughput_1 = chain_throughput_3;
            reconnection_0 = reconnection_2;
            passes_0 = passes_2;
            continue;
        }
        FKHit _S2208 = hit_3;
        uint _S2209 = filling_2;
        float3  _S2210 = scatter_in_0;
        float3  _S2211 = extinction_in_0;
        float3  _S2212 = weight_2;
        float3  _S2213 = glowed_0;
        bool _S2214 = b_9 >= last_b_2;
        float3  _S2215 = _slang_select(_S2214, _S1416,_S2213);
        float3  _S2216 = (&ray_3)->origin + make_float3 (_S2208.distance) * (&ray_3)->unit_direction;
        (&ray_3)->origin = _S2216;
        bool _S2217 = (fcptVaryingUsed());
        if(_S2217)
        {
            _S1882 = _S2209 != 4294967295U;
        }
        else
        {
            _S1882 = false;
        }
        if(_S1882)
        {
            if(_S1707)
            {
                float3  _S2218 = pathColor(throughput_9 * _S2215, spectral_weight_1, wavelength_15);
                float3  _S2219 = _S2218 / make_float3 (density_12);
                float3  _S2220 = sel_4->glow + _S2219;
                sel_4->glow = _S2220;
            }
            else
            {
            }
            float3  _S2221 = throughput_9 * _S2212;
            throughput_11 = _S2221;
        }
        else
        {
            bool _S2222 = any_0(_S2211 > _S1416);
            if(_S2222)
            {
                float3  _S2223 = flightWeight_0(_S2210, _S2211, _S2208.distance, false);
                float3  _S2224 = throughput_9 * _S2223;
                throughput_11 = _S2224;
            }
            else
            {
                throughput_11 = throughput_9;
            }
        }
        float width_13 = width_4 + spread_2 * _S2208.distance;
        path_done_0 = path_done_1;
        layered_0 = wrong_side_0;
        viewed_0 = _S1881;
        last_b_0 = last_b_2;
        width_3 = width_13;
        layer_1 = _S2096;
        passed_0 = passes_2;
        throughput_3 = throughput_11;
        min_pdf_2 = min_pdf_3;
        counts_7 = counts_8;
        density_11 = density_12;
        sky_pdf_1 = sky_pdf_2;
        spread_1 = spread_2;
        passes_2 = false;
        uint _S1917 = b_9 + 1U;
        raster_1 = _S1605;
        b_5 = _S1917;
        diffused_0 = diffused_2;
        is_inside_5 = is_inside_8;
        chain_throughput_1 = chain_throughput_3;
        reconnection_0 = reconnection_2;
        passes_0 = passes_2;
    }
    return _S1417;
}

__device__ static const FixedArray<float, 4>  HAIR_TILTS_0 = { {
    -2.0f, 1.0f, 4.0f, 0.0f
} };
__device__ static const FixedArray<float, 4>  HAIR_WIDTHS_0 = { {
    1.0f, 0.5f, 2.0f, 2.0f
} };
static __device__ float3  tan_0(float3  x_21)
{
    float3  result_12;
    int i_28 = int(0);
    for(;;)
    {
        if(i_28 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_12, i_28) = (F32_tan((_slang_vector_get_element(x_21, i_28))));
        i_28 = i_28 + int(1);
    }
    return result_12;
}

static __device__ float3  acos_0(float3  x_22)
{
    float3  result_13;
    int i_29 = int(0);
    for(;;)
    {
        if(i_29 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_13, i_29) = (F32_acos((_slang_vector_get_element(x_22, i_29))));
        i_29 = i_29 + int(1);
    }
    return result_13;
}

__device__ Random normal_distribution(uint state_4)
{
    Random _S2225 = pcg(state_4);
    Random _S2226 = pcg(_S2225.state);
    float _S2227 = 6.28318548202514648f * _S2225.value;
    float _S2228 = (F32_sqrt((-2.0f * clamp_0((F32_log((_S2226.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S2226.state, _S2228 * (F32_cos((_S2227))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_5, float3  value_2)
{
    RandomSphere _S2229;
    (&_S2229)->state = state_5;
    (&_S2229)->value = value_2;
    return _S2229;
}

__device__ RandomSphere random_sphere(uint state_6)
{
    Random _S2230 = normal_distribution(state_6);
    Random _S2231 = normal_distribution(_S2230.state);
    Random _S2232 = normal_distribution(_S2231.state);
    float3  _S2233 = make_float3 (_S2230.value, _S2231.value, _S2232.value);
    float3  _S2234 = ((((_S2233)) * make_float3(rnorm3df(((_S2233)).x, ((_S2233)).y, ((_S2233)).z))));
    return RandomSphere_x24init_0(_S2232.state, _S2234);
}

__device__ float3  worldToTangent(float3  v_12, float3  n_16)
{
    float3  a_8 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S2235 = (F32_abs((dot_0(n_16, a_8)))) > 0.9999847412109375f;
    float3  a_9;
    if(_S2235)
    {
        float3  _S2236 = make_float3 (1.0f, 0.0f, 0.0f);
        a_9 = _S2236;
    }
    else
    {
        a_9 = a_8;
    }
    float3  _S2237 = cross_0(n_16, a_9);
    float3  _S2238 = ((((_S2237)) * make_float3(rnorm3df(((_S2237)).x, ((_S2237)).y, ((_S2237)).z))));
    float3  _S2239 = cross_0(n_16, _S2238);
    return make_float3 (dot_0(v_12, _S2238), dot_0(v_12, n_16), dot_0(v_12, _S2239));
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_17)
{
    float3  t_4;
    float3  _S2240 = p1_0 - p0_0;
    float3  _S2241 = p2_0 - p0_0;
    float2  _S2242 = uv1_0 - uv0_0;
    float2  _S2243 = uv2_0 - uv0_0;
    float _S2244 = _S2242.x;
    float _S2245 = _S2243.y;
    float _S2246 = _S2242.y;
    float _S2247 = _S2243.x;
    float _S2248 = _S2244 * _S2245 - _S2246 * _S2247;
    float _S2249 = 1.0f / _S2248;
    float3  t_5 = (_S2240 * make_float3 (_S2245) - _S2241 * make_float3 (_S2246)) * make_float3 (_S2249);
    float3  _S2250 = (_S2241 * make_float3 (_S2244) - _S2240 * make_float3 (_S2247)) * make_float3 (_S2249);
    for(;;)
    {
        float3  _S2251 = t_5 - n_17 * make_float3 (dot_0(n_17, t_5));
        bool _S2252 = (dot_0(_S2251, _S2251)) > 0.0f;
        if(_S2252)
        {
            float3  _S2253 = ((((_S2251)) * make_float3(rnorm3df(((_S2251)).x, ((_S2251)).y, ((_S2251)).z))));
            t_4 = _S2253;
            break;
        }
        float3  _S2254 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_17);
        float3  _S2255 = ((((_S2254)) * make_float3(rnorm3df(((_S2254)).x, ((_S2254)).y, ((_S2254)).z))));
        t_4 = _S2255;
        break;
    }
    bool _S2256 = (dot_0(cross_0(n_17, t_4), _S2250)) > 0.0f;
    if(_S2256)
    {
        float3  _S2257 = negate_0(t_4);
        t_4 = _S2257;
    }
    float3  _S2258 = cross_0(n_17, t_4);
    return makeMatrix<float, 3, 3> (t_4, _S2258, n_17);
}

__device__ float3  tangentToWorldNormalMap(float3  v_13, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_13, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_5, float3  uvw_0, float3  position_0)
{
    float3  _S2259 = t1_0 - t0_0;
    float3  _S2260 = t2_2 - t0_0;
    float3  _S2261 = t2_2 - t1_0;
    float _S2262 = (F32_min((length_0(_S2259)), ((F32_min((length_0(_S2260)), (length_0(_S2261)))))));
    float3  _S2263 = make_float3 (distance_3(position_0, t0_0), distance_3(position_0, t1_0), distance_3(position_0, t2_2));
    float3  _S2264 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S2265 = dot_0(geometry_n_5, _S2264);
    float3  _S2266 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S2267 = dot_0(geometry_n_5, _S2266);
    float3  _S2268 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S2269 = acos_0(min_1(abs_0(make_float3 (_S2265, _S2267, dot_0(geometry_n_5, _S2268))), make_float3 (1.0f)));
    float3  _S2270 = clamp_1(tan_0(_S2269), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_0(dot_0(_S2263 * _S2270, uvw_0), 0.0f, _S2262 * 0.125f);
}

__device__ bool passesLight(float transmission_2, float3  translucent_1)
{
    bool _S2271 = transmission_2 > 0.0f;
    bool _S2272;
    if(_S2271)
    {
        _S2272 = true;
    }
    else
    {
        float _S2273 = rgb_to_greyscale(translucent_1);
        _S2272 = _S2273 > 0.0f;
    }
    return _S2272;
}

__device__ Weights normalWeights(float3  in_dir_17, float3  n_18, BSDFMaterial material_34, float eta_i_14, float eta_o_13)
{
    float3  _S2274 = negate_0(in_dir_17);
    float _S2275 = sign_0(dot_0(n_18, _S2274));
    float3  _S2276 = n_18 * make_float3 (_S2275);
    CoatFrame _S2277 = coatFrame(material_34, _S2276);
    float3  _S2278 = make_float3 (0.0f);
    bool _S2279 = (material_34.coat) > 0.0f;
    float3  _S2280 = _slang_select(_S2279, _S2277.normal,_S2278);
    AnisotropicFrame _S2281 = anisotropicFrame(material_34, _S2276);
    SheenProfile _S2282 = sheenProfile(_S2274, _S2276, material_34);
    float3  _S2283 = coatSeries(_S2277, material_34);
    Weights _S2284 = lobeWeights(in_dir_17, _S2274, _S2276, _S2276, _S2280, _S2276, _S2280, _S2281, _S2282, _S2277, _S2283, material_34, eta_i_14, eta_o_13);
    return _S2284;
}

__device__ float stratifiedWavelengthU(uint pixel_2, uint n_19, float u_6)
{
    uint _S2285 = wavelengthStratum(pixel_2, n_19);
    return (float(_S2285) + u_6) / 128.0f;
}

__device__ float3  straightThrough(BSDFMaterial material_35)
{
    return make_float3 (material_35.transmission * (1.0f - material_35.metallic)) * sqrt_0(material_35.albedo);
}

__device__ float hairRow(float3  in_dir_18, float3  t_6, float3  out_dir_5, uint p_10, float w_21, float alpha_9, uint nt_0)
{
    uint _S2286 = p_10 % 4U;
    float _S2287 = w_21 * HAIR_WIDTHS_0[_S2286];
    float _S2288 = (F32_asin((clamp_0(dot_0(out_dir_5, t_6), -1.0f, 1.0f)))) - (F32_asin((clamp_0(dot_0(in_dir_18, t_6), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S2286] * alpha_9;
    return ((F32_asinh((_S2288 / _S2287))) / (F32_asinh((3.14159274101257324f / _S2287))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_19, float3  t_7, float3  out_dir_6, uint np_0)
{
    float3  _S2289 = worldToTangent(out_dir_6, t_7);
    float3  _S2290 = worldToTangent(in_dir_19, t_7);
    return (F32_frac((((F32_atan2((_S2289.z), (_S2289.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S2290.z), (1.17549435082228751e-38f - _S2290.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_20, float3  t_8, uint p_11, float row_0, float column_0, float w_22, float alpha_10, uint nt_1, uint np_1)
{
    float3  _S2291 = worldToTangent(in_dir_20, t_8);
    uint _S2292 = p_11 % 4U;
    float _S2293 = w_22 * HAIR_WIDTHS_0[_S2292];
    float _S2294 = (F32_asin((clamp_0(dot_0(in_dir_20, t_8), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S2292] * alpha_10 + _S2293 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S2293))))));
    float _S2295 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S2291.z), (1.17549435082228751e-38f - _S2291.x)));
    float _S2296 = (F32_cos((_S2294)));
    float3  _S2297 = tangentToWorld(make_float3 (_S2296 * (F32_cos((_S2295))), (F32_sin((_S2294))), _S2296 * (F32_sin((_S2295)))), t_8);
    return _S2297;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_20, BSDFMaterial material_36, float coverage_1)
{
    float3  _S2298 = make_float3 (0.0f);
    bool _S2299 = (material_36.ior) == 1.0f;
    float3  through_4;
    if(_S2299)
    {
        float3  _S2300 = straightThrough(material_36);
        through_4 = _S2300;
    }
    else
    {
        through_4 = _S2298;
    }
    CoatFrame _S2301 = coatFrame(material_36, n_20);
    bool _S2302 = (_S2301.ior) > 0.0f;
    if(_S2302)
    {
        float _S2303 = fresnel((F32_abs((dot_0(_S2301.normal, toward_1)))), 1.0f, _S2301.ior);
        float3  _S2304 = mix_0(make_float3 (1.0f), make_float3 (1.0f - _S2303) * material_36.coat_tint, material_36.coat);
        float3  through_5 = through_4 * _S2304;
        through_4 = through_5;
    }
    return through_4 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ SampleBSDF sampleClosures(float3  in_dir_21, float3  n_21, uint offset_7, uint count_8, float wavelength_18, float eta_i_15, float eta_o_14, uint random_init_1)
{
    ClosurePick_0 _S2305 = closuresPick_0(in_dir_21, n_21, offset_7, count_8, wavelength_18, 0.0f, random_init_1);
    float3  _S2306 = make_float3 (0.0f);
    SampleBSDF _S2307 = SampleBSDF_x24init_0(_S2306, _S2306, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S2307;
    bool _S2308 = !((_S2305.total_4) > 0.0f);
    if(_S2308)
    {
        return sample_1;
    }
    SampleBSDF _S2309 = sampleBSDF(in_dir_21, n_21, _S2305.material_26, eta_i_15, eta_o_14, _S2305.facets_4, random_init_1, make_float2 (0.0f));
    sample_1 = _S2309;
    float3  _S2310 = (&sample_1)->throughput * make_float3 (_S2305.total_4);
    (&sample_1)->throughput = _S2310;
    bool _S2311 = count_8 > 1U;
    bool _S2312;
    if(_S2311)
    {
        _S2312 = ((&sample_1)->pdf) > 0.0f;
    }
    else
    {
        _S2312 = false;
    }
    if(_S2312)
    {
        float density_18;
        float3  _S2313 = closuresBSDF(in_dir_21, (&sample_1)->unit_direction, n_21, offset_7, count_8, wavelength_18, 0.0f, 0U, eta_i_15, eta_o_14, (&sample_1)->refracted, random_init_1, &density_18);
        (&sample_1)->pdf = density_18;
    }
    return sample_1;
}

__device__ void offerShifted(Selection * sel_5, Reservoir r_8, Shift shifted_0, float mis_0)
{
    Reservoir candidate_9 = r_8;
    float3  _S2314 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_9)->f = _S2314;
    float _S2315 = r_8.jac * shifted_0.jac;
    (&candidate_9)->jac = _S2315;
    float2  _S2316 = sel_5->clamps;
    float2  _S2317 = _S2316 * make_float2 (mis_0);
    sel_5->clamps = _S2317;
    offer(sel_5, candidate_9, make_float3 (mis_0) * shifted_0.f * make_float3 (r_8.w));
    sel_5->clamps = _S2316;
    return;
}

__device__ float rayLight(FKLight light_5, float4  a_row_0, float4  b_row_0, FKRay ray_4, float max_len_1)
{
    float3  a_10 = float3 {a_row_0.x, a_row_0.y, a_row_0.z};
    float3  _S2318 = float3 {b_row_0.x, b_row_0.y, b_row_0.z};
    bool _S2319 = !((dot_0(a_10, a_10)) > 0.0f);
    bool _S2320;
    if(_S2319)
    {
        _S2320 = (a_row_0.w) > 0.0f;
    }
    else
    {
        _S2320 = false;
    }
    float3  a_11;
    float3  b_11;
    if(_S2320)
    {
        Matrix<float, 3, 3>  _S2321 = softDisk(light_5.position, light_5.variance, ray_4.origin);
        float3  _S2322 = _S2321.rows[int(1)] - _S2321.rows[int(0)];
        float3  _S2323 = _S2321.rows[int(2)] - _S2321.rows[int(0)];
        a_11 = _S2322;
        b_11 = _S2323;
    }
    else
    {
        a_11 = a_10;
        b_11 = _S2318;
    }
    float _S2324 = dot_0(a_11, a_11);
    bool _S2325 = !(_S2324 > 0.0f);
    if(_S2325)
    {
        FKRay _S2326 = ray_4;
        float _S2327 = raySphere_0(light_5.position, light_5.variance, &_S2326, max_len_1);
        return _S2327;
    }
    float3  _S2328 = cross_0(a_11, b_11);
    float _S2329 = dot_0(ray_4.unit_direction, _S2328);
    bool _S2330 = !(_S2329 > 0.0f);
    if(_S2330)
    {
        return 4.294967296e+09f;
    }
    float _S2331 = dot_0(light_5.position - ray_4.origin, _S2328) / _S2329;
    bool _S2332 = _S2331 > 0.0000152587890625f;
    if(_S2332)
    {
        _S2320 = _S2331 < max_len_1;
    }
    else
    {
        _S2320 = false;
    }
    bool _S2333 = !_S2320;
    if(_S2333)
    {
        return 4.294967296e+09f;
    }
    float3  _S2334 = ray_4.origin + make_float3 (_S2331) * ray_4.unit_direction - light_5.position;
    float _S2335 = dot_0(_S2334, a_11) / _S2324;
    float _S2336 = dot_0(_S2334, b_11) / dot_0(b_11, b_11);
    float2  _S2337 = make_float2 (_S2335, _S2336);
    float _S2338 = (F32_max((_S2335 * _S2335), (_S2336 * _S2336)));
    float _S2339 = dot_1(_S2337, _S2337);
    bool _S2340 = (a_row_0.w) > 0.0f;
    float _S2341 = _slang_select(_S2340, _S2339,_S2338);
    bool _S2342 = _S2341 <= 1.0f;
    float _S2343 = _slang_select(_S2342, _S2331,4.294967296e+09f);
    return _S2343;
}

__device__ float3  skyBSDF(float3  in_dir_22, float3  dir_17, FKSurface surface_12, BSDFMaterial material_37, float2  eta_4, bool is_inside_9, Facets facets_9, float pdf_7)
{
    FKSurface _S2344 = surface_12;
    BSDFMaterial _S2345 = material_37;
    Facets _S2346 = facets_9;
    FixedArray<float3 , 6>  terms_8;
    FixedArray<float, 6>  pdfs_10;
    float3  _S2347 = skyLobes_0(in_dir_22, dir_17, &_S2344, &_S2345, eta_4, is_inside_9, &_S2346, pdf_7, 0U, &terms_8, &pdfs_10);
    return _S2347;
}

__device__ Shift walk_regen_hook(Domain dom_5, Reservoir r_9, float scale_6, Selection * sel_6)
{
    Domain _S2348 = dom_5;
    Reservoir _S2349 = r_9;
    Shift _S2350 = walkPaths_0(&_S2348, &_S2349, false, scale_6, sel_6);
    return _S2350;
}

__device__ void restir_initial_regen_hook(uint3  global_invocation_id_1)
{
    restir_initial_regen_0(global_invocation_id_1);
    return;
}

__device__ uint noiseWhite(uint x_23, uint y_6, uint t_9, uint size_1)
{
    FixedArray<uint, 4>  ranks_0;
    uint i_30 = 0U;
    for(;;)
    {
        if(i_30 < 4U)
        {
        }
        else
        {
            break;
        }
        uint _S2351 = size_1 - 1U;
        uint _S2352 = (x_23 + size_1 / 2U) & _S2351;
        bool _S2353 = i_30 < 2U;
        uint _S2354 = _slang_select(_S2353, x_23,_S2352);
        uint l_5 = _S2354;
        uint r_10 = y_6;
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
            uint _S2355 = hash(((r_10 ^ (t_9 << 16U)) ^ (k_18 << 28U)) ^ ((i_30 & 1U) << 31U));
            uint _S2356 = l_5 ^ (_S2355 & _S2351);
            uint k_19 = k_18 + 1U;
            l_5 = r_10;
            r_10 = _S2356;
            k_18 = k_19;
        }
        uint _S2357 = l_5 + r_10 * size_1;
        uint _S2358 = size_1 * size_1;
        bool _S2359 = _S2358 >= 65536U;
        if(_S2359)
        {
            uint _S2360 = _S2357 / (_S2358 / 65536U);
            ranks_0[i_30] = _S2360;
        }
        else
        {
            uint _S2361 = 65536U / _S2358;
            uint _S2362 = _S2357 * _S2361;
            ranks_0[i_30] = _S2362;
        }
        uint i_31 = i_30 + 1U;
        i_30 = i_31;
    }
    bool _S2363 = (ranks_0[int(0)]) == 65535U;
    bool _S2364;
    if(_S2363)
    {
        _S2364 = (ranks_0[int(1)]) == 65535U;
    }
    else
    {
        _S2364 = false;
    }
    bool _S2365 = (ranks_0[int(2)]) == 65535U;
    bool _S2366;
    if(_S2365)
    {
        _S2366 = (ranks_0[int(3)]) == 65535U;
    }
    else
    {
        _S2366 = false;
    }
    if(_S2364)
    {
        _S2364 = (ranks_0[int(3)]) != 65535U;
    }
    else
    {
        _S2364 = false;
    }
    if(_S2364)
    {
        _S2364 = true;
    }
    else
    {
        if(_S2366)
        {
            _S2364 = (ranks_0[int(1)]) != 65535U;
        }
        else
        {
            _S2364 = false;
        }
    }
    uint _S2367 = ranks_0[int(0)];
    uint _S2368 = ranks_0[int(1)];
    uint _S2369 = ranks_0[int(3)];
    uint _S2370 = _slang_select(_S2364, _S2369,_S2368);
    return _S2367 | (_S2370 << 16U);
}

__device__ uint3  noiseBlock(uint sweep_0, uint colour_0, uint block_0, uint size_2)
{
    uint _S2371 = hash(sweep_0 * 7919U + 1U);
    uint _S2372 = size_2 / 16U;
    uint _S2373 = block_0 % _S2372;
    uint _S2374 = block_0 / _S2372;
    uint _S2375 = _S2374 % _S2372;
    uint _S2376 = block_0 / (_S2372 * _S2372);
    uint3  _S2377 = make_uint3 (_S2373, _S2375, _S2376);
    uint3  _S2378 = make_uint3 (colour_0 & 1U, (colour_0 >> 1U) & 1U, colour_0 >> 2U);
    return _S2377 * make_uint3 (16U) + _S2378 * make_uint3 (8U) + make_uint3 (_S2371 & 7U, (_S2371 >> 3U) & 7U, (_S2371 >> 6U) & 7U);
}

#undef Matrix
