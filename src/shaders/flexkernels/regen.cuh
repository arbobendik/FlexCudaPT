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

static __device__ float3  negate_0(float3  x_8)
{
    return - x_8;
}

static __device__ float sign_0(float e_1)
{
    bool _S242 = e_1 < 0.0f;
    float _S243 = _slang_select(_S242, -1.0f,0.0f);
    bool _S244 = e_1 > 0.0f;
    float _S245 = _slang_select(_S244, 1.0f,_S243);
    return _S245;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S246;
    (&_S246)->tangent = tangent_0;
    (&_S246)->alphas = alphas_0;
    return _S246;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_2, float3  n_i_0)
{
    float3  _S247;
    float _S248 = material_2.roughness;
    float _S249 = _S248 * _S248;
    bool _S250 = (material_2.anisotropy) == 0.0f;
    bool _S251;
    if(_S250)
    {
        _S251 = true;
    }
    else
    {
        _S251 = !(_S249 > 0.0f);
    }
    if(_S251)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    for(;;)
    {
        float3  _S252 = material_2.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_2.tangent));
        bool _S253 = (dot_0(_S252, _S252)) > 0.0f;
        if(_S253)
        {
            float3  _S254 = ((((_S252)) * make_float3(rnorm3df(((_S252)).x, ((_S252)).y, ((_S252)).z))));
            _S247 = _S254;
            break;
        }
        float3  _S255 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
        float3  _S256 = ((((_S255)) * make_float3(rnorm3df(((_S255)).x, ((_S255)).y, ((_S255)).z))));
        _S247 = _S256;
        break;
    }
    float _S257 = 6.28318548202514648f * material_2.anisotropic_rotation;
    float _S258 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_2.anisotropy))))));
    float _S259 = 1.0f / _S258;
    bool _S260 = (material_2.anisotropy) < 0.0f;
    float _S261 = _slang_select(_S260, _S259,_S258);
    return AnisotropicFrame_x24init_0(_S247 * make_float3 ((F32_cos((_S257)))) + cross_0(n_i_0, _S247) * make_float3 ((F32_sin((_S257)))), make_float2 (_S249 / _S261, _S249 * _S261));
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
    float3  _S262 = make_float3 (alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z);
    float3  _S263 = ((((_S262)) * make_float3(rnorm3df(((_S262)).x, ((_S262)).y, ((_S262)).z))));
    float _S264 = _S263.x;
    float _S265 = _S263.y;
    float _S266 = _S264 * _S264 + _S265 * _S265;
    float3  _S267 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S268 = make_float3 (- _S265, _S264, 0.0f);
    float _S269 = (rsqrtf((_S266)));
    float3  _S270 = _S268 * make_float3 (_S269);
    bool _S271 = _S266 > 0.0f;
    float3  _S272 = _slang_select(_S271, _S270,_S267);
    float3  _S273 = cross_0(_S263, _S272);
    float _S274 = (F32_sqrt((U1_0)));
    float _S275 = 6.28318548202514648f * U2_0;
    float _S276 = _S274 * (F32_cos((_S275)));
    float t2_0 = _S274 * (F32_sin((_S275)));
    float _S277 = 0.5f * (1.0f + _S263.z);
    float t2_1 = (1.0f - _S277) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S276 * _S276)))))) + _S277 * t2_0;
    float3  _S278 = make_float3 (_S276) * _S272 + make_float3 (t2_1) * _S273;
    float _S279 = unshared_0(_S276);
    float _S280 = unshared_0(_S276);
    float3  _S281 = _S278 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S279 * _S280 - t2_1 * t2_1))))))) * _S263;
    float3  _S282 = make_float3 (alpha_0 * _S281.x, alpha_0 * _S281.y, (F32_max((0.0f), (_S281.z))));
    float3  _S283 = ((((_S282)) * make_float3(rnorm3df(((_S282)).x, ((_S282)).y, ((_S282)).z))));
    return _S283;
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_1, float3  n_i_1, float alpha_1, AnisotropicFrame frame_0, uint * random_state_3, uint first_1)
{
    float2  _S284 = drawPair(*random_state_3, first_1);
    bool _S285 = !((frame_0.alphas.x) > 0.0f);
    float3  tangent_1;
    float2  alphas_1;
    if(_S285)
    {
        float3  a_2 = make_float3 (0.0f, 1.0f, 0.0f);
        bool _S286 = (F32_abs((dot_0(n_i_1, a_2)))) > 0.9999847412109375f;
        if(_S286)
        {
            float3  _S287 = make_float3 (1.0f, 0.0f, 0.0f);
            tangent_1 = _S287;
        }
        else
        {
            tangent_1 = a_2;
        }
        float3  _S288 = cross_0(n_i_1, tangent_1);
        float3  _S289 = ((((_S288)) * make_float3(rnorm3df(((_S288)).x, ((_S288)).y, ((_S288)).z))));
        float2  _S290 = make_float2 (alpha_1);
        tangent_1 = _S289;
        alphas_1 = _S290;
    }
    else
    {
        tangent_1 = frame_0.tangent;
        alphas_1 = frame_0.alphas;
    }
    float3  _S291 = anisotropicLocal(v_1, tangent_1, n_i_1);
    float _S292 = alphas_1.x;
    float _S293 = alphas_1.y;
    float3  _S294 = sampleGGXVNDF(make_float3 (_S292 * _S291.x, _S293 * _S291.y, _S291.z), 1.0f, _S284.x, _S284.y);
    float3  _S295 = make_float3 (_S292 * _S294.x, _S293 * _S294.y, _S294.z);
    float3  _S296 = ((((_S295)) * make_float3(rnorm3df(((_S295)).x, ((_S295)).y, ((_S295)).z))));
    return make_float3 (_S296.x) * tangent_1 + make_float3 (_S296.y) * cross_0(n_i_1, tangent_1) + make_float3 (_S296.z) * n_i_1;
}

struct CoatFrame
{
    float3  normal;
    float alpha;
    float ior;
};

static __device__ CoatFrame CoatFrame_x24init_0(float3  normal_3, float alpha_2, float ior_0)
{
    CoatFrame _S297;
    (&_S297)->normal = normal_3;
    (&_S297)->alpha = alpha_2;
    (&_S297)->ior = ior_0;
    return _S297;
}

__device__ __forceinline__ CoatFrame coatFrame(BSDFMaterial material_3, float3  n_4)
{
    CoatFrame _S298 = CoatFrame_x24init_0(make_float3 (0.0f), 0.0f, 0.0f);
    bool _S299 = (material_3.coat) > 0.0f;
    CoatFrame frame_1;
    if(_S299)
    {
        float3  _S300 = material_3.coat_normal;
        bool _S301 = (dot_0(_S300, _S300)) > 0.0f;
        float3  n_c_0;
        if(_S301)
        {
            float3  _S302 = material_3.coat_normal;
            float3  _S303 = ((((_S302)) * make_float3(rnorm3df(((_S302)).x, ((_S302)).y, ((_S302)).z))));
            n_c_0 = _S303;
        }
        else
        {
            n_c_0 = n_4;
        }
        float _S304 = sign_0(dot_0(n_c_0, n_4));
        float _S305 = material_3.coat_roughness;
        CoatFrame _S306 = CoatFrame_x24init_0(n_c_0 * make_float3 (_S304), _S305 * _S305, (F32_max((material_3.coat_ior), (1.00999999046325684f))));
        frame_1 = _S306;
    }
    else
    {
        frame_1 = _S298;
    }
    return frame_1;
}

__device__ __forceinline__ float3  coatHalf(float3  v_2, CoatFrame coat_frame_0, uint random_state_4)
{
    bool _S307 = !((dot_0(coat_frame_0.normal, v_2)) > 0.0f);
    if(_S307)
    {
        return make_float3 (0.0f);
    }
    uint state_2 = random_state_4;
    float3  _S308 = sampleHalfVector(v_2, coat_frame_0.normal, coat_frame_0.alpha, AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f)), &state_2, 1U);
    return _S308;
}

static __device__ Facets Facets_x24init_0(float3  h_0, float3  coat_h_0)
{
    Facets _S309;
    (&_S309)->h = h_0;
    (&_S309)->coat_h = coat_h_0;
    return _S309;
}

__device__ __forceinline__ Facets drawFacets(float3  in_dir_0, float3  n_5, BSDFMaterial material_4, uint random_state_5)
{
    float3  _S310 = negate_0(in_dir_0);
    float _S311 = sign_0(dot_0(n_5, _S310));
    float3  _S312 = n_5 * make_float3 (_S311);
    uint state_3 = random_state_5;
    float _S313 = material_4.roughness;
    float _S314 = _S313 * _S313;
    AnisotropicFrame _S315 = anisotropicFrame(material_4, _S312);
    float3  _S316 = sampleHalfVector(_S310, _S312, _S314, _S315, &state_3, 0U);
    CoatFrame _S317 = coatFrame(material_4, _S312);
    float3  _S318 = coatHalf(_S310, _S317, random_state_5);
    return Facets_x24init_0(_S316, _S318);
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S319;
    (&_S319)->on = on_0;
    (&_S319)->albedo = albedo_0;
    return _S319;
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
__device__ __forceinline__ SheenProfile sheenProfile(float3  v_3, float3  n_i_2, BSDFMaterial material_5)
{
    SheenProfile _S320 = SheenProfile_x24init_0(false, 0.0f);
    float _S321 = rgb_to_greyscale(material_5.sheen);
    bool _S322 = _S321 > 0.0f;
    SheenProfile profile_0;
    if(_S322)
    {
        float _S323 = clamp_0((F32_sqrt(((F32_max((dot_0(n_i_2, v_3)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S324 = (U32_min((uint(_S323)), (22U)));
        float _S325 = (F32_sqrt((0.05000000074505806f)));
        float _S326 = (F32_sqrt((0.00999999977648258f)));
        bool _S327 = (material_5.velvet) > 0.0f;
        float _S328 = _slang_select(_S327, _S326,_S325);
        float _S329 = (clamp_0((F32_sqrt(((F32_max((material_5.sheen_roughness), (0.0f)))))), _S328, 1.0f) - _S328) / (1.0f - _S328) * 23.0f;
        uint _S330 = (U32_min((uint(_S329)), (22U)));
        uint _S331 = _S324 * 24U + _S330;
        float _S332 = _S323 - float(_S324);
        float _S333 = _S329 - float(_S330);
        if(_S327)
        {
            uint _S334 = _S331 + 24U;
            float _S335 = VELVET_ALBEDO_0[_S331] + (VELVET_ALBEDO_0[_S334] - VELVET_ALBEDO_0[_S331]) * _S332;
            uint _S336 = _S331 + 1U;
            float _S337 = VELVET_ALBEDO_0[_S336] + (VELVET_ALBEDO_0[_S334 + 1U] - VELVET_ALBEDO_0[_S336]) * _S332;
            SheenProfile _S338 = SheenProfile_x24init_0(true, _S335 + (_S337 - _S335) * _S333);
            profile_0 = _S338;
        }
        else
        {
            uint _S339 = _S331 + 24U;
            float _S340 = SHEEN_ALBEDO_0[_S331] + (SHEEN_ALBEDO_0[_S339] - SHEEN_ALBEDO_0[_S331]) * _S332;
            uint _S341 = _S331 + 1U;
            float _S342 = SHEEN_ALBEDO_0[_S341] + (SHEEN_ALBEDO_0[_S339 + 1U] - SHEEN_ALBEDO_0[_S341]) * _S332;
            SheenProfile _S343 = SheenProfile_x24init_0(true, (F32_exp((_S340 + (_S342 - _S340) * _S333))));
            profile_0 = _S343;
        }
    }
    else
    {
        profile_0 = _S320;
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

__device__ __forceinline__ float3  coatSeries(CoatFrame coat_frame_1, BSDFMaterial material_6)
{
    float3  _S344 = make_float3 (0.0f);
    bool _S345 = (coat_frame_1.ior) > 0.0f;
    float3  series_0;
    if(_S345)
    {
        float _S346 = coat_frame_1.ior * coat_frame_1.ior;
        float _S347 = _S346 * _S346;
        float _S348 = coat_frame_1.ior - 1.0f;
        float _S349 = coat_frame_1.ior + 1.0f;
        float _S350 = _S346 - 1.0f;
        float _S351 = _S346 + 1.0f;
        float _S352 = _S347 - 1.0f;
        float _S353 = _S351 * _S352;
        float _S354 = 0.5f + _S348 * (3.0f * coat_frame_1.ior + 1.0f) / (6.0f * _S349 * _S349) + _S346 * _S350 * _S350 / (_S351 * _S351 * _S351) * (F32_log((_S348 / _S349))) - 2.0f * _S346 * coat_frame_1.ior * (_S346 + 2.0f * coat_frame_1.ior - 1.0f) / _S353 + 8.0f * _S347 * (_S347 + 1.0f) / (_S353 * _S352) * (F32_log((coat_frame_1.ior)));
        float _S355 = 1.0f - (1.0f - _S354) / _S346;
        float3  _S356 = make_float3 (1.0f) - material_6.albedo;
        float3  _S357 = clamp_1(material_6.albedo + _S356 / make_float3 (21.0f) - (make_float3 (1.0f) - material_6.specular_tint) * (material_6.albedo + _S356 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S344, make_float3 (1.0f));
        float3  _S358 = mix_0(material_6.albedo, _S357, material_6.metallic);
        float3  _S359 = material_6.coat_tint;
        float3  _S360 = _S359 * _S359 * make_float3 (1.0f - _S355) / (make_float3 (1.0f) - _S358 * make_float3 (_S355));
        series_0 = _S360;
    }
    else
    {
        series_0 = _S344;
    }
    return series_0;
}

__device__ __forceinline__ float3  reflectedHalf(float3  in_dir_1, float3  out_dir_0)
{
    float3  _S361 = negate_0(in_dir_1);
    float3  _S362 = _S361 + out_dir_0;
    float3  _S363 = ((((_S362)) * make_float3(rnorm3df(((_S362)).x, ((_S362)).y, ((_S362)).z))));
    return _S363;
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
    float _S364 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S365 = eta_i_0 / eta_o_0 * _S364;
    bool _S366 = _S365 < 1.0f;
    float kr_0;
    if(_S366)
    {
        float _S367 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S365 * _S365))))));
        bool _S368 = eta_i_0 == eta_o_0;
        float _S369 = _slang_select(_S368, cos_theta_0,_S367);
        float _S370 = eta_o_0 * cos_theta_0;
        float _S371 = eta_i_0 * _S369;
        float _S372 = (_S370 - _S371) / (_S370 + _S371);
        float _S373 = eta_i_0 * cos_theta_0;
        float _S374 = eta_o_0 * _S369;
        float _S375 = (_S373 - _S374) / (_S373 + _S374);
        float _S376 = (_S372 * _S372 + _S375 * _S375) / 2.0f;
        kr_0 = _S376;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

static __device__ float3  refract_0(float3  i_4, float3  n_6, float eta_0)
{
    float _S377 = dot_0(n_6, i_4);
    float _S378 = 1.0f - eta_0 * eta_0 * (1.0f - _S377 * _S377);
    if(_S378 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_4 - make_float3 (eta_0 * _S377 + (F32_sqrt((_S378)))) * n_6;
}

static __device__ float3  reflect_0(float3  i_5, float3  n_7)
{
    return i_5 - make_float3 (2.0f * dot_0(n_7, i_5)) * n_7;
}

__device__ float anisotropicG1(float3  w_1, float2  alphas_2)
{
    float _S379 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S379 / (_S379 + length_0(make_float3 (alphas_2.x * w_1.x, alphas_2.y * w_1.y, _S379)));
}

__device__ float smithG1(float alpha_3, float n_dot_x_0)
{
    bool _S380 = !(alpha_3 > 0.0f);
    if(_S380)
    {
        return 1.0f;
    }
    float _S381 = alpha_3 * alpha_3;
    return 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S381 + (1.0f - _S381) * n_dot_x_0 * n_dot_x_0))));
}

__device__ float maskingG1(float3  l_0, float3  n_i_3, float side_0, float alpha_4, AnisotropicFrame frame_2)
{
    bool _S382 = (frame_2.alphas.x) > 0.0f;
    if(_S382)
    {
        float3  _S383 = anisotropicLocal(l_0, frame_2.tangent, n_i_3 * make_float3 (side_0));
        float _S384 = anisotropicG1(_S383, frame_2.alphas);
        return _S384;
    }
    float _S385 = smithG1(alpha_4, (F32_max((side_0 * dot_0(n_i_3, l_0)), (0.0f))));
    return _S385;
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
    HalfTerms_0 _S386;
    (&_S386)->v_dot_h_0 = v_dot_h_1;
    (&_S386)->refracted_1 = refracted_2;
    (&_S386)->F_dielectric_0 = F_dielectric_1;
    (&_S386)->G1_l_0 = G1_l_1;
    return _S386;
}

struct CoatLayer_0
{
    float3  coat_0;
    float3  up_0;
    float3  through_0;
};

static __device__ CoatLayer_0 CoatLayer_x24init_0(float3  coat_1, float3  up_1, float3  through_1)
{
    CoatLayer_0 _S387;
    (&_S387)->coat_0 = coat_1;
    (&_S387)->up_0 = up_1;
    (&_S387)->through_0 = through_1;
    return _S387;
}

__device__ __forceinline__ float coatFresnel(float3  in_dir_2, float3  v_4, float3  coat_h_1, CoatFrame coat_frame_2, float eta_i_1, bool behind_0)
{
    float _S388 = dot_0(coat_frame_2.normal, reflect_0(in_dir_2, coat_h_1));
    float _S389 = (F32_abs((dot_0(v_4, coat_h_1))));
    float _S390 = eta_i_1 / coat_frame_2.ior * (F32_sqrt(((F32_max((1.0f - _S389 * _S389), (0.0f))))));
    float _S391 = (F32_sqrt(((F32_max((1.0f - _S390 * _S390), (0.0f))))));
    float _S392 = _slang_select(behind_0, _S391,_S389);
    float _S393 = _slang_select(behind_0, coat_frame_2.ior,1.0f);
    float _S394 = _slang_select(behind_0, 1.0f,coat_frame_2.ior);
    float _S395 = fresnel(_S392, _S393, _S394);
    float _S396 = smithG1(coat_frame_2.alpha, _S388);
    float _S397 = _S395 * _S396;
    bool _S398 = _S388 > 0.0f;
    float _S399 = _slang_select(_S398, _S397,0.0f);
    return _S399;
}

static __device__ Weights Weights_x24init_0(float v_dot_h_2, float3  refracted_3, float3  F_0, float reflect_weight_0, float3  diffuse_weight_0, float3  refract_weight_0, float p_diffuse_0, float p_reflect_0, float p_refract_0, float p_sheen_velvet_0, float p_toon_0, float3  sheen_0, float3  toon_0, float3  coat_2, float p_coat_0, float translucent_share_0)
{
    Weights _S400;
    (&_S400)->v_dot_h = v_dot_h_2;
    (&_S400)->refracted = refracted_3;
    (&_S400)->F = F_0;
    (&_S400)->reflect_weight = reflect_weight_0;
    (&_S400)->diffuse_weight = diffuse_weight_0;
    (&_S400)->refract_weight = refract_weight_0;
    (&_S400)->p_diffuse = p_diffuse_0;
    (&_S400)->p_reflect = p_reflect_0;
    (&_S400)->p_refract = p_refract_0;
    (&_S400)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S400)->p_toon = p_toon_0;
    (&_S400)->sheen = sheen_0;
    (&_S400)->toon = toon_0;
    (&_S400)->coat = coat_2;
    (&_S400)->p_coat = p_coat_0;
    (&_S400)->translucent_share = translucent_share_0;
    return _S400;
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

__device__ float translucentShare(BSDFMaterial material_7)
{
    float _S401 = rgb_to_greyscale(material_7.translucent);
    float _S402 = rgb_to_greyscale(material_7.albedo);
    float _S403 = _S401 / (_S402 + _S401);
    bool _S404 = _S401 > 0.0f;
    float _S405 = _slang_select(_S404, _S403,0.0f);
    return _S405;
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_3, float3  v_5, float3  n_i_4, float3  h_1, float3  coat_h_2, float3  ggx_n_0, float3  coat_n_0, AnisotropicFrame frame_3, SheenProfile sheen_profile_0, CoatFrame coat_frame_3, float3  coat_series_0, BSDFMaterial material_8, float eta_i_2, float eta_o_1)
{
    float _S406 = (F32_min(((F32_sqrt((material_8.specular_level))) * (F32_abs((eta_i_2 - eta_o_1))) / (eta_i_2 + eta_o_1)), (0.9999847412109375f)));
    float _S407 = _S406 * _S406;
    float _S408 = (1.0f + _S406) / (1.0f - _S406);
    float3  _S409 = make_float3 (1.0f);
    float3  _S410 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  scale_1;
    if(sheen_profile_0.on)
    {
        float _S411 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S412 = make_float3 (1.0f) - material_8.sheen * make_float3 (_S411);
        float _S413 = rgb_to_greyscale(material_8.sheen);
        float _S414 = _S413 * _S411;
        float3  _S415 = material_8.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S414;
        sheen_1 = _S415;
        scale_1 = _S412;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S410;
        scale_1 = _S409;
    }
    float _S416 = (F32_abs((material_8.toon.x)));
    bool _S417 = _S416 > 0.0f;
    float toon_component_0;
    float3  toon_1;
    if(_S417)
    {
        float _S418 = (F32_min((_S416), (1.0f)));
        float3  scale_2 = scale_1 * make_float3 (1.0f - _S418);
        float _S419 = rgb_to_greyscale(material_8.albedo);
        float _S420 = _S418 * _S419;
        float3  _S421 = make_float3 (_S418) * material_8.albedo;
        toon_component_0 = _S420;
        toon_1 = _S421;
        scale_1 = scale_2;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S410;
    }
    bool _S422 = (material_8.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S422)
    {
        float _S423 = frame_3.alphas.x;
        float _S424 = (F32_sqrt(((F32_min((_S423), (frame_3.alphas.y))))));
        bool _S425 = _S423 > 0.0f;
        float _S426 = _slang_select(_S425, _S424,material_8.roughness);
        float _S427 = _S426 * _S426;
        float _S428 = (F32_pow((_S427), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S427) / (1.0f + 1.28094995021820068f * _S427);
        bool _S429 = _S427 > 0.0f;
        float _S430 = _slang_select(_S429, _S428,0.0f);
        float _S431 = clamp_0(dot_0(n_i_4, v_5), 0.0f, 1.0f);
        float _S432 = _S427 * _S426;
        float _S433 = (F32_min((1.00064504146575928f - _S426 * (0.00375499995425344f + _S431 * (-0.04133399948477745f + _S431 * (-0.90938502550125122f + _S431 * 0.35275399684906006f))) - _S427 * (0.27602800726890564f + _S431 * (1.27023398876190186f + _S431 * 0.04740000143647194f)) - _S432 * (0.31452900171279907f - _S431 * 0.34830701351165771f) + _S432 * _S426 * 0.27229699492454529f), (1.0f)));
        float3  _S434 = make_float3 (1.0f) - material_8.albedo;
        float3  _S435 = clamp_1(material_8.albedo + _S434 / make_float3 (21.0f) - (make_float3 (1.0f) - material_8.specular_tint) * (material_8.albedo + _S434 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S410, _S409);
        float3  _S436 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - _S435 * make_float3 (_S430)), make_float3 (1.0f / (F32_max((_S433), (0.0000152587890625f)))));
        rebounce_0 = _S436;
    }
    else
    {
        rebounce_0 = _S409;
    }
    float _S437 = dot_0(h_1, v_5);
    float _S438 = (F32_abs((_S437)));
    bool _S439 = eta_i_2 > eta_o_1;
    float _S440 = _slang_select(_S439, _S408,1.0f);
    float _S441 = _slang_select(_S439, 1.0f,_S408);
    float _S442 = fresnel(_S438, _S440, _S441);
    float _S443 = eta_i_2 * eta_i_2;
    float _S444 = eta_o_1 * eta_o_1;
    bool _S445 = (_S443 * (1.0f - _S437 * _S437)) >= _S444;
    float3  _S446 = material_8.specular_tint * make_float3 (_S407);
    float3  _S447 = make_float3 (1.0f) - _S446;
    float _S448 = 1.0f - _S407;
    float3  _S449 = _S446 + _S447 * make_float3 (_S442 - _S407) / make_float3 (_S448);
    float3  _S450 = _slang_select(_S445, _S409,_S449);
    bool _S451 = (material_8.transmission) > 0.0f;
    bool _S452;
    if(_S451)
    {
        _S452 = !_S445;
    }
    else
    {
        _S452 = false;
    }
    float3  refracted_4;
    if(_S452)
    {
        float _S453 = eta_i_2 / eta_o_1;
        float3  _S454 = refract_0(in_dir_3, h_1, _S453);
        float3  _S455 = ((((_S454)) * make_float3(rnorm3df(((_S454)).x, ((_S454)).y, ((_S454)).z))));
        refracted_4 = _S455;
    }
    else
    {
        refracted_4 = _S410;
    }
    float _S456 = 1.0f - material_8.metallic;
    float _S457 = (1.0f - material_8.transmission) * _S456;
    bool _S458 = _S457 > 0.0f;
    float G1_l_2;
    if(_S458)
    {
        float _S459 = material_8.roughness;
        float _S460 = maskingG1(reflect_0(in_dir_3, h_1), n_i_4, 1.0f, _S459 * _S459, frame_3);
        G1_l_2 = _S460;
    }
    else
    {
        G1_l_2 = 0.0f;
    }
    HalfTerms_0 _S461 = HalfTerms_x24init_0(_S437, refracted_4, _S450, G1_l_2);
    CoatLayer_0 _S462 = CoatLayer_x24init_0(_S410, _S409, _S409);
    bool _S463 = (dot_0(coat_h_2, coat_h_2)) > 0.0f;
    CoatLayer_0 layer_0;
    if(_S463)
    {
        float _S464 = coatFresnel(in_dir_3, v_5, coat_h_2, coat_frame_3, eta_i_2, _S439);
        float _S465 = material_8.coat * _S464;
        float3  _S466 = material_8.coat_tint;
        float3  _S467 = _S466 * _S466;
        float3  _S468 = _slang_select(_S439, _S467,_S409);
        float3  _S469 = make_float3 (_S465) * _S468;
        float _S470 = 1.0f - _S464;
        bool _S471 = !_S439;
        float3  _S472 = _slang_select(_S471, coat_series_0,_S409);
        float3  _S473 = mix_0(_S409, make_float3 (_S470) * _S472, material_8.coat);
        float3  _S474 = mix_0(_S409, make_float3 (_S470) * material_8.coat_tint, material_8.coat);
        CoatLayer_0 _S475 = CoatLayer_x24init_0(_S469, _S473, _S474);
        layer_0 = _S475;
    }
    else
    {
        layer_0 = _S462;
    }
    float3  _S476 = scale_1 * layer_0.coat_0;
    float _S477 = rgb_to_greyscale(_S476);
    float3  F_metal_0;
    if(_S422)
    {
        float _S478 = (F32_min(((F32_abs((_S461.v_dot_h_0)))), (1.0f)));
        float _S479 = 1.0f - _S478;
        float _S480 = _S479 * _S479;
        float3  _S481 = make_float3 (1.0f) - material_8.albedo;
        float3  _S482 = material_8.albedo + _S481 * make_float3 (0.46266436576843262f);
        float3  _S483 = clamp_1(material_8.albedo + _S481 * make_float3 (_S480) * make_float3 (_S480) * make_float3 (_S479) - (make_float3 (1.0f) - material_8.specular_tint) * _S482 * make_float3 (_S478) * make_float3 (_S480) * make_float3 (_S480) * make_float3 (_S480) * make_float3 (17.65138435363769531f), _S410, _S409);
        F_metal_0 = _S483;
    }
    else
    {
        F_metal_0 = _S410;
    }
    float3  _S484 = mix_0(_S461.F_dielectric_0, F_metal_0 * rebounce_0, material_8.metallic);
    CoatLayer_0 _S485 = layer_0;
    float3  F_1 = _S484 * scale_1 * layer_0.up_0;
    float _S486 = rgb_to_greyscale(F_1);
    float3  _S487 = make_float3 (_S457) * (make_float3 (1.0f) - _S461.F_dielectric_0 * make_float3 (_S461.G1_l_0)) * scale_1;
    float3  _S488 = _S487 * _S485.up_0;
    float _S489 = material_8.transmission * _S456;
    float3  _S490 = make_float3 (_S489) * (make_float3 (1.0f) - _S461.F_dielectric_0) * scale_1;
    CoatLayer_0 _S491 = layer_0;
    float3  _S492 = _S490 * layer_0.through_0;
    float _S493 = (F32_max((_S486), (0.0f)));
    float _S494 = rgb_to_greyscale(_S488);
    float _S495 = (F32_max((_S494), (0.0f)));
    float _S496 = rgb_to_greyscale(_S492);
    float _S497 = length_0(_S461.refracted_1);
    float _S498 = sign_0(_S497);
    float _S499 = (F32_max((_S496 * _S498), (0.0f)));
    float _S500 = _S493 + _S495 + _S499 + toon_component_0 + _S477;
    float _S501 = (F32_min((sheen_component_0), (1.0f)));
    bool _S502 = sheen_component_0 > 0.0f;
    if(_S502)
    {
        _S452 = !(_S500 > 0.0f);
    }
    else
    {
        _S452 = false;
    }
    float _S503 = _slang_select(_S452, 1.0f,_S501);
    float _S504 = (1.0f - _S503) / (F32_max((_S500), (0.0000152587890625f)));
    float _S505 = _S495 * _S504;
    float _S506 = _S493 * _S504;
    float _S507 = _S499 * _S504;
    Weights _S508 = Weights_x24init_0(_S461.v_dot_h_0, _S461.refracted_1, F_1, 1.0f, _S488, _S492, _S505, _S506, _S507, _S503, toon_component_0 * _S504, sheen_1, toon_1, _S476, _S477 * _S504, 0.0f);
    bool _S509 = any_0(ggx_n_0 != h_1);
    Weights leaving_0;
    if(_S509)
    {
        float _S510 = dot_0(ggx_n_0, v_5);
        float _S511 = (F32_abs((_S510)));
        float _S512 = _slang_select(_S439, _S408,1.0f);
        float _S513 = _slang_select(_S439, 1.0f,_S408);
        float _S514 = fresnel(_S511, _S512, _S513);
        bool _S515 = (_S443 * (1.0f - _S510 * _S510)) >= _S444;
        float3  _S516 = _S446 + _S447 * make_float3 (_S514 - _S407) / make_float3 (_S448);
        float3  _S517 = _slang_select(_S515, _S409,_S516);
        if(_S451)
        {
            _S452 = !_S515;
        }
        else
        {
            _S452 = false;
        }
        if(_S452)
        {
            float _S518 = eta_i_2 / eta_o_1;
            float3  _S519 = refract_0(in_dir_3, ggx_n_0, _S518);
            float3  _S520 = ((((_S519)) * make_float3(rnorm3df(((_S519)).x, ((_S519)).y, ((_S519)).z))));
            refracted_4 = _S520;
        }
        else
        {
            refracted_4 = _S410;
        }
        if(_S458)
        {
            float _S521 = material_8.roughness;
            float _S522 = maskingG1(reflect_0(in_dir_3, ggx_n_0), n_i_4, 1.0f, _S521 * _S521, frame_3);
            G1_l_2 = _S522;
        }
        else
        {
            G1_l_2 = 0.0f;
        }
        HalfTerms_0 _S523 = HalfTerms_x24init_0(_S510, refracted_4, _S517, G1_l_2);
        float _S524 = rgb_to_greyscale(_S476);
        if(_S422)
        {
            float _S525 = (F32_min(((F32_abs((_S523.v_dot_h_0)))), (1.0f)));
            float _S526 = 1.0f - _S525;
            float _S527 = _S526 * _S526;
            float3  _S528 = make_float3 (1.0f) - material_8.albedo;
            float3  _S529 = material_8.albedo + _S528 * make_float3 (0.46266436576843262f);
            float3  _S530 = clamp_1(material_8.albedo + _S528 * make_float3 (_S527) * make_float3 (_S527) * make_float3 (_S526) - (make_float3 (1.0f) - material_8.specular_tint) * _S529 * make_float3 (_S525) * make_float3 (_S527) * make_float3 (_S527) * make_float3 (_S527) * make_float3 (17.65138435363769531f), _S410, _S409);
            F_metal_0 = _S530;
        }
        else
        {
            F_metal_0 = _S410;
        }
        float3  _S531 = mix_0(_S523.F_dielectric_0, F_metal_0 * rebounce_0, material_8.metallic);
        float3  F_2 = _S531 * scale_1 * _S485.up_0;
        float _S532 = rgb_to_greyscale(F_2);
        float3  _S533 = make_float3 (_S457) * (make_float3 (1.0f) - _S523.F_dielectric_0 * make_float3 (_S523.G1_l_0)) * scale_1 * _S485.up_0;
        float3  _S534 = make_float3 (_S489) * (make_float3 (1.0f) - _S523.F_dielectric_0) * scale_1 * _S491.through_0;
        float _S535 = (F32_max((_S532), (0.0f)));
        float _S536 = rgb_to_greyscale(_S533);
        float _S537 = (F32_max((_S536), (0.0f)));
        float _S538 = rgb_to_greyscale(_S534);
        float _S539 = sign_0(length_0(_S523.refracted_1));
        float _S540 = (F32_max((_S538 * _S539), (0.0f)));
        float _S541 = _S535 + _S537 + _S540 + toon_component_0 + _S524;
        if(_S502)
        {
            _S452 = !(_S541 > 0.0f);
        }
        else
        {
            _S452 = false;
        }
        float _S542 = _slang_select(_S452, 1.0f,_S501);
        float _S543 = (1.0f - _S542) / (F32_max((_S541), (0.0000152587890625f)));
        float _S544 = _S537 * _S543;
        float _S545 = _S535 * _S543;
        float _S546 = _S540 * _S543;
        Weights _S547 = Weights_x24init_0(_S523.v_dot_h_0, _S523.refracted_1, F_2, 1.0f, _S533, _S534, _S544, _S545, _S546, _S542, toon_component_0 * _S543, sheen_1, toon_1, _S476, _S524 * _S543, 0.0f);
        leaving_0 = _S547;
    }
    else
    {
        leaving_0 = _S508;
    }
    bool _S548 = any_0(coat_n_0 != coat_h_2);
    if(_S548)
    {
        _S452 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
    }
    else
    {
        _S452 = false;
    }
    Weights coated_0;
    if(_S452)
    {
        bool _S549 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
        if(_S549)
        {
            float _S550 = coatFresnel(in_dir_3, v_5, coat_n_0, coat_frame_3, eta_i_2, _S439);
            float _S551 = material_8.coat * _S550;
            float3  _S552 = material_8.coat_tint;
            float3  _S553 = _S552 * _S552;
            float3  _S554 = _slang_select(_S439, _S553,_S409);
            float3  _S555 = make_float3 (_S551) * _S554;
            float _S556 = 1.0f - _S550;
            bool _S557 = !_S439;
            float3  _S558 = _slang_select(_S557, coat_series_0,_S409);
            float3  _S559 = mix_0(_S409, make_float3 (_S556) * _S558, material_8.coat);
            float3  _S560 = mix_0(_S409, make_float3 (_S556) * material_8.coat_tint, material_8.coat);
            CoatLayer_0 _S561 = CoatLayer_x24init_0(_S555, _S559, _S560);
            layer_0 = _S561;
        }
        else
        {
            layer_0 = _S462;
        }
        float3  _S562 = scale_1 * layer_0.coat_0;
        float _S563 = rgb_to_greyscale(_S562);
        if(_S422)
        {
            float _S564 = (F32_min(((F32_abs((_S461.v_dot_h_0)))), (1.0f)));
            float _S565 = 1.0f - _S564;
            float _S566 = _S565 * _S565;
            float3  _S567 = make_float3 (1.0f) - material_8.albedo;
            float3  _S568 = material_8.albedo + _S567 * make_float3 (0.46266436576843262f);
            float3  _S569 = clamp_1(material_8.albedo + _S567 * make_float3 (_S566) * make_float3 (_S566) * make_float3 (_S565) - (make_float3 (1.0f) - material_8.specular_tint) * _S568 * make_float3 (_S564) * make_float3 (_S566) * make_float3 (_S566) * make_float3 (_S566) * make_float3 (17.65138435363769531f), _S410, _S409);
            F_metal_0 = _S569;
        }
        else
        {
            F_metal_0 = _S410;
        }
        float3  _S570 = mix_0(_S461.F_dielectric_0, F_metal_0 * rebounce_0, material_8.metallic);
        CoatLayer_0 _S571 = layer_0;
        float3  F_3 = _S570 * scale_1 * layer_0.up_0;
        float _S572 = rgb_to_greyscale(F_3);
        float3  _S573 = _S487 * _S571.up_0;
        float3  _S574 = _S490 * layer_0.through_0;
        float _S575 = (F32_max((_S572), (0.0f)));
        float _S576 = rgb_to_greyscale(_S573);
        float _S577 = (F32_max((_S576), (0.0f)));
        float _S578 = rgb_to_greyscale(_S574);
        float _S579 = sign_0(_S497);
        float _S580 = (F32_max((_S578 * _S579), (0.0f)));
        float _S581 = _S575 + _S577 + _S580 + toon_component_0 + _S563;
        if(_S502)
        {
            _S452 = !(_S581 > 0.0f);
        }
        else
        {
            _S452 = false;
        }
        float _S582 = _slang_select(_S452, 1.0f,_S501);
        float _S583 = (1.0f - _S582) / (F32_max((_S581), (0.0000152587890625f)));
        float _S584 = _S577 * _S583;
        float _S585 = _S575 * _S583;
        float _S586 = _S580 * _S583;
        Weights _S587 = Weights_x24init_0(_S461.v_dot_h_0, _S461.refracted_1, F_3, 1.0f, _S573, _S574, _S584, _S585, _S586, _S582, toon_component_0 * _S583, sheen_1, toon_1, _S562, _S563 * _S583, 0.0f);
        coated_0 = _S587;
    }
    else
    {
        coated_0 = _S508;
    }
    float _S588 = translucentShare(material_8);
    return Weights_x24init_0(leaving_0.v_dot_h, leaving_0.refracted, leaving_0.F, leaving_0.reflect_weight, _S508.diffuse_weight, leaving_0.refract_weight, _S508.p_diffuse, leaving_0.p_reflect, leaving_0.p_refract, _S508.p_sheen_velvet, _S508.p_toon, sheen_1, toon_1, coated_0.coat, coated_0.p_coat, _S588);
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_9, Weights w_2)
{
    float _S589 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S590 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S591 = 1.0f - w_2.translucent_share;
    bool _S592 = n_i_dot_l_0 < 0.0f;
    float _S593 = _slang_select(_S592, w_2.translucent_share,_S591);
    float _S594 = _S590 * _S593;
    bool _S595 = (w_2.translucent_share) > 0.0f;
    float _S596 = _slang_select(_S595, _S594,_S589);
    bool _S597 = n_i_dot_v_0 > 0.0f;
    float _S598 = _slang_select(_S597, _S596,0.0f);
    return _S598;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_1, float3  n_i_5, BSDFMaterial material_10, Weights w_3)
{
    bool _S599 = (dot_0(n_i_5, l_1)) < 0.0f;
    float3  _S600 = _slang_select(_S599, material_10.translucent,material_10.albedo);
    float _S601 = 1.0f - w_3.translucent_share;
    float _S602 = _slang_select(_S599, w_3.translucent_share,_S601);
    float3  _S603 = _S600 / make_float3 (_S602);
    bool _S604 = (w_3.translucent_share) > 0.0f;
    float3  _S605 = _slang_select(_S604, _S603,material_10.albedo);
    return w_3.diffuse_weight * _S605 / make_float3 (w_3.p_diffuse);
}

__device__ float anisotropicD(float3  h_2, float2  alphas_3)
{
    float _S606 = alphas_3.x;
    float _S607 = h_2.x / _S606;
    float _S608 = alphas_3.y;
    float _S609 = h_2.y / _S608;
    float _S610 = h_2.z;
    float _S611 = _S607 * _S607 + _S609 * _S609 + _S610 * _S610;
    return 1.0f / (F32_max((3.14159274101257324f * _S606 * _S608 * _S611 * _S611), (1.17549435082228751e-38f)));
}

__device__ float trowbridgeReitz(float alpha_5, float n_dot_h_0)
{
    float _S612 = alpha_5 * alpha_5;
    float _S613 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S612 * n_dot_h_0 * n_dot_h_0;
    return _S612 / (F32_max((3.14159274101257324f * _S613 * _S613), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_6, float3  h_3, float3  n_i_6, float n_i_dot_v_1, float alpha_6, AnisotropicFrame frame_4, float v_dot_h_3)
{
    float _S614 = dot_0(n_i_6, h_3);
    bool _S615 = (frame_4.alphas.x) > 0.0f;
    bool _S616;
    if(_S615)
    {
        float3  _S617 = anisotropicLocal(v_6, frame_4.tangent, n_i_6);
        float _S618 = anisotropicG1(_S617, frame_4.alphas);
        float3  _S619 = anisotropicLocal(h_3, frame_4.tangent, n_i_6);
        float _S620 = anisotropicD(_S619, frame_4.alphas);
        float _S621 = _S618 * _S620;
        float _S622 = _S621 * v_dot_h_3 / n_i_dot_v_1;
        bool _S623 = v_dot_h_3 > 0.0f;
        if(_S623)
        {
            _S616 = _S614 > 0.0f;
        }
        else
        {
            _S616 = false;
        }
        if(_S616)
        {
            _S616 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S616 = false;
        }
        float _S624 = _slang_select(_S616, _S622,0.0f);
        return _S624;
    }
    float _S625 = smithG1(alpha_6, n_i_dot_v_1);
    float _S626 = _S625 * v_dot_h_3;
    float _S627 = trowbridgeReitz(alpha_6, _S614);
    float _S628 = _S626 * _S627 / n_i_dot_v_1;
    bool _S629 = alpha_6 > 0.0f;
    if(_S629)
    {
        _S616 = v_dot_h_3 > 0.0f;
    }
    else
    {
        _S616 = false;
    }
    if(_S616)
    {
        _S616 = _S614 > 0.0f;
    }
    else
    {
        _S616 = false;
    }
    if(_S616)
    {
        _S616 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S616 = false;
    }
    float _S630 = _slang_select(_S616, _S628,0.0f);
    return _S630;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_0, Weights w_4, float eta_i_3, float eta_o_2)
{
    float _S631 = eta_i_3 * w_4.v_dot_h + eta_o_2 * l_dot_h_0;
    float _S632 = w_4.p_refract * pdf_h_0 * eta_o_2 * eta_o_2 * (F32_abs((l_dot_h_0))) / (_S631 * _S631);
    bool _S633 = eta_i_3 != eta_o_2;
    bool _S634;
    if(_S633)
    {
        _S634 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S634 = false;
    }
    float _S635 = _slang_select(_S634, _S632,0.0f);
    return _S635;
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

__device__ __forceinline__ float3  refractBSDF(float G1_l_3, BSDFMaterial material_11, Weights w_5)
{
    bool _S636 = (material_11.ior) == 1.0f;
    float _S637 = _slang_select(_S636, 1.0f,G1_l_3);
    return w_5.refract_weight * make_float3 (_S637) * sqrt_0(material_11.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_1, Weights w_6)
{
    float _S638 = w_6.p_reflect * pdf_h_1 / (4.0f * w_6.v_dot_h);
    bool _S639 = pdf_h_1 > 0.0f;
    float _S640 = _slang_select(_S639, _S638,0.0f);
    return _S640;
}

__device__ __forceinline__ float3  reflectBSDF(float G1_l_4, Weights w_7)
{
    float3  _S641 = make_float3 (0.0f);
    float3  _S642 = make_float3 (w_7.reflect_weight * G1_l_4) * w_7.F / make_float3 (w_7.p_reflect);
    bool _S643 = (w_7.p_reflect) > 0.0f;
    float3  _S644 = _slang_select(_S643, _S642,_S641);
    return _S644;
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_8)
{
    float _S645 = w_8.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S646 = n_i_dot_l_1 > 0.0f;
    bool _S647;
    if(_S646)
    {
        _S647 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S647 = false;
    }
    float _S648 = _slang_select(_S647, _S645,0.0f);
    return _S648;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_7, float3  h_4, float3  n_i_7, BSDFMaterial material_12, Weights w_9)
{
    float _S649 = dot_0(n_i_7, h_4);
    float _S650 = (F32_max((dot_0(n_i_7, l_2)), (0.0f)));
    float _S651 = (F32_max((dot_0(n_i_7, v_7)), (0.0f)));
    bool _S652 = (material_12.velvet) > 0.0f;
    float f_0;
    if(_S652)
    {
        float _S653 = (F32_max((material_12.sheen_roughness), (0.00999999977648258f)));
        float _S654 = _S653 * _S653;
        float _S655 = (F32_max((1.0f - _S649 * _S649), (0.0000152587890625f)));
        float _S656 = (F32_exp((- _S649 * _S649 / (_S655 * _S654)))) / (3.14159274101257324f * _S654 * _S655 * _S655) * (F32_min((1.0f), (2.0f * _S649 * (F32_min((_S650), (_S651))) / (F32_max(((F32_abs((dot_0(h_4, v_7))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S650 * _S651), (0.0000152587890625f)));
        f_0 = _S656;
    }
    else
    {
        float _S657 = 1.0f / (F32_max((material_12.sheen_roughness), (0.05000000074505806f)));
        float _S658 = (2.0f + _S657) * (F32_pow(((F32_max((1.0f - _S649 * _S649), (0.0f)))), (0.5f * _S657))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S650 + _S651 - _S650 * _S651)), (0.0000152587890625f)));
        f_0 = _S658;
    }
    return w_9.sheen * make_float3 (f_0 * _S650 * 2.0f * 3.14159274101257324f / w_9.p_sheen_velvet);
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
    float _S659 = (F32_max((1.0f - (t_1 - a_3) / (F32_max((s_0), (0.0000152587890625f)))), (0.0f)));
    bool _S660 = t_1 < a_3;
    float _S661 = _slang_select(_S660, 1.0f,_S659);
    return _S661;
}

__device__ __forceinline__ float toonIntegral(float t_2, float a_4, float s_1, bool glossy_0)
{
    float _S662 = (F32_min((t_2), (a_4)));
    float _S663 = (F32_sin((_S662)));
    float _S664 = _S663 * _S663 / 2.0f;
    float _S665 = 1.0f - (F32_cos((_S662)));
    float _S666 = _slang_select(glossy_0, _S665,_S664);
    bool _S667 = t_2 > a_4;
    bool _S668;
    if(_S667)
    {
        _S668 = s_1 > 0.0f;
    }
    else
    {
        _S668 = false;
    }
    float integral_0;
    if(_S668)
    {
        if(glossy_0)
        {
            float _S669 = (F32_cos((a_4)));
            float _S670 = (F32_cos((t_2)));
            float integral_1 = _S666 + ((1.0f + a_4 / s_1) * (_S669 - _S670) - ((F32_sin((t_2))) - t_2 * _S670 - ((F32_sin((a_4))) - a_4 * _S669)) / s_1);
            integral_0 = integral_1;
        }
        else
        {
            float _S671 = 2.0f * a_4;
            float _S672 = (F32_cos((_S671)));
            float _S673 = 2.0f * t_2;
            float _S674 = (F32_cos((_S673)));
            float integral_2 = _S666 + ((1.0f + a_4 / s_1) * (_S672 - _S674) / 4.0f - ((F32_sin((_S673))) / 8.0f - t_2 * _S674 / 4.0f - ((F32_sin((_S671))) / 8.0f - a_4 * _S672 / 4.0f)) / s_1);
            integral_0 = integral_2;
        }
    }
    else
    {
        integral_0 = _S666;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_5, float s_2, float b_0, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S675;
    (&_S675)->glossy = glossy_1;
    (&_S675)->a = a_5;
    (&_S675)->s = s_2;
    (&_S675)->b = b_0;
    (&_S675)->norm = norm_0;
    (&_S675)->view = view_0;
    (&_S675)->axis = axis_0;
    return _S675;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_8, float3  n_i_8, BSDFMaterial material_13)
{
    float _S676 = material_13.toon.x;
    bool _S677 = _S676 < 0.0f;
    float _S678 = clamp_0(material_13.toon.y / _S676, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S679 = clamp_0(material_13.toon.z / _S676, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S680 = (F32_min((_S678 + _S679), (1.57079637050628662f)));
    float _S681 = dot_0(n_i_8, v_8);
    float _S682 = toonP((F32_acos(((F32_min((_S681), (1.0f)))))), _S678, _S679);
    float3  axis_1;
    if(_S677)
    {
        float3  _S683 = make_float3 (2.0f * _S681) * n_i_8 - v_8;
        float3  _S684 = ((((_S683)) * make_float3(rnorm3df(((_S683)).x, ((_S683)).y, ((_S683)).z))));
        axis_1 = _S684;
    }
    else
    {
        axis_1 = n_i_8;
    }
    float _S685 = toonIntegral(_S680, _S678, _S679, _S677);
    return ToonProfile_x24init_0(_S677, _S678, _S679, _S680, 6.28318548202514648f * _S685, _S682, axis_1);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_9, ToonProfile profile_1, Weights w_10)
{
    float _S686 = dot_0(n_i_9, l_3);
    float _S687 = dot_0(l_3, profile_1.axis);
    float _S688 = _slang_select(profile_1.glossy, _S687,_S686);
    float _S689 = (F32_acos((clamp_0(_S688, -1.0f, 1.0f))));
    float _S690 = toonP(_S689, profile_1.a, profile_1.s);
    float _S691 = w_10.p_toon * _S690;
    float _S692 = _slang_select(profile_1.glossy, 1.0f,_S686);
    float _S693 = _S691 * _S692 / profile_1.norm;
    bool _S694;
    if(profile_1.glossy)
    {
        _S694 = true;
    }
    else
    {
        _S694 = _S686 > 0.0f;
    }
    float _S695 = _slang_select(_S694, _S693,0.0f);
    return _S695;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_10, ToonProfile profile_2, Weights w_11)
{
    float _S696 = (F32_max((dot_0(n_i_10, l_4)), (0.0f)));
    float _S697 = _slang_select(profile_2.glossy, _S696,profile_2.view);
    return w_11.toon * make_float3 (_S697) / make_float3 (w_11.p_toon);
}

__device__ __forceinline__ float coatPDF(float3  v_9, float3  coat_h_3, CoatFrame coat_frame_4, Weights w_12)
{
    bool _S698 = !((coat_frame_4.alpha) > 0.0f);
    if(_S698)
    {
        return 0.0f;
    }
    float _S699 = dot_0(coat_frame_4.normal, v_9);
    float _S700 = smithG1(coat_frame_4.alpha, _S699);
    float _S701 = trowbridgeReitz(coat_frame_4.alpha, dot_0(coat_frame_4.normal, coat_h_3));
    return w_12.p_coat * (_S700 * _S701 / (4.0f * _S699));
}

__device__ __forceinline__ float3  coatBSDF(Weights w_13)
{
    return w_13.coat / make_float3 (w_13.p_coat);
}

__device__ __forceinline__ void BSDF(float3  in_dir_4, float3  out_dir_1, float3  n_8, BSDFMaterial material_14, float eta_i_4, float eta_o_3, bool refracted_5, Facets facets_0, FixedArray<float3 , 6>  * throughputs_0, FixedArray<float, 6>  * pdfs_0)
{
    float3  _S702 = negate_0(in_dir_4);
    float _S703 = dot_0(n_8, _S702);
    float _S704 = sign_0(_S703);
    float3  _S705 = n_8 * make_float3 (_S704);
    float _S706 = dot_0(_S705, out_dir_1);
    float _S707 = material_14.roughness;
    float _S708 = _S707 * _S707;
    AnisotropicFrame _S709 = anisotropicFrame(material_14, _S705);
    SheenProfile _S710 = sheenProfile(_S702, _S705, material_14);
    CoatFrame _S711 = coatFrame(material_14, _S705);
    float3  _S712 = coatSeries(_S711, material_14);
    float _S713 = rgb_to_greyscale(material_14.translucent);
    bool _S714 = _S713 > 0.0f;
    bool _S715 = (dot_0(n_8, out_dir_1) * _S703) < 0.0f;
    bool _S716 = (F32_abs((material_14.toon.x))) > 0.0f;
    float3  _S717 = facets_0.coat_h;
    bool _S718 = (dot_0(_S717, _S717)) > 0.0f;
    bool _S719;
    if(_S714)
    {
        _S719 = _S715;
    }
    else
    {
        _S719 = false;
    }
    bool _S720 = _S719 == refracted_5;
    bool _S721 = !refracted_5;
    if(_S721)
    {
        _S719 = _S716;
    }
    else
    {
        _S719 = false;
    }
    bool _S722;
    if(_S721)
    {
        _S722 = _S718;
    }
    else
    {
        _S722 = false;
    }
    float3  _S723 = make_float3 (0.0f);
    float3  ggx_n_1;
    if(refracted_5)
    {
        float3  _S724 = negate_0(make_float3 (eta_i_4) * _S702 + make_float3 (eta_o_3) * out_dir_1);
        float3  _S725 = ((((_S724)) * make_float3(rnorm3df(((_S724)).x, ((_S724)).y, ((_S724)).z))));
        float _S726 = sign_0(dot_0(_S725, _S705));
        float3  _S727 = _S725 * make_float3 (_S726);
        ggx_n_1 = _S727;
    }
    else
    {
        float3  _S728 = reflectedHalf(in_dir_4, out_dir_1);
        ggx_n_1 = _S728;
    }
    float3  _S729 = _slang_select(_S722, ggx_n_1,_S723);
    Weights _S730 = lobeWeights(in_dir_4, _S702, _S705, facets_0.h, facets_0.coat_h, ggx_n_1, _S729, _S709, _S710, _S711, _S712, material_14, eta_i_4, eta_o_3);
    FixedArray<float3 , 6>  _S731 = { { _S723, _S723, _S723, _S723, _S723, _S723 } };
    (*throughputs_0)[int(0)] = _S723;
    (*throughputs_0)[int(1)] = _S723;
    (*throughputs_0)[int(2)] = _S723;
    (*throughputs_0)[int(3)] = _S723;
    (*throughputs_0)[int(4)] = _S723;
    (*throughputs_0)[int(5)] = _S723;
    FixedArray<float, 6>  _S732 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
    (*pdfs_0)[int(0)] = 0.0f;
    (*pdfs_0)[int(1)] = 0.0f;
    (*pdfs_0)[int(2)] = 0.0f;
    (*pdfs_0)[int(3)] = 0.0f;
    (*pdfs_0)[int(4)] = 0.0f;
    (*pdfs_0)[int(5)] = 0.0f;
    bool _S733;
    if(_S720)
    {
        _S733 = (_S730.p_diffuse) > 0.0f;
    }
    else
    {
        _S733 = false;
    }
    if(_S733)
    {
        float _S734 = diffusePDF(_S706, (F32_abs((_S703))), material_14, _S730);
        (*pdfs_0)[int(0)] = _S734;
        float3  _S735 = diffuseBSDF(out_dir_1, _S705, material_14, _S730);
        (*throughputs_0)[int(0)] = _S735;
    }
    float _S736 = _slang_select(refracted_5, _S730.p_refract,_S730.p_reflect);
    bool _S737 = _S736 > 0.0f;
    if(_S737)
    {
        float _S738 = vndfPDF(_S702, ggx_n_1, _S705, (F32_abs((_S703))), _S708, _S709, _S730.v_dot_h);
        if(refracted_5)
        {
            float _S739 = refractPDF(dot_0(out_dir_1, ggx_n_1), _S738, _S730, eta_i_4, eta_o_3);
            (*pdfs_0)[int(1)] = _S739;
            float _S740 = maskingG1(out_dir_1, _S705, -1.0f, _S708, _S709);
            float3  _S741 = refractBSDF(_S740, material_14, _S730);
            (*throughputs_0)[int(1)] = _S741;
        }
        else
        {
            float _S742 = reflectPDF(_S738, _S730);
            (*pdfs_0)[int(2)] = _S742;
            float _S743 = maskingG1(out_dir_1, _S705, 1.0f, _S708, _S709);
            float3  _S744 = reflectBSDF(_S743, _S730);
            (*throughputs_0)[int(2)] = _S744;
        }
    }
    if(_S721)
    {
        _S733 = (_S730.p_sheen_velvet) > 0.0f;
    }
    else
    {
        _S733 = false;
    }
    if(_S733)
    {
        float _S745 = sheenVelvetPDF(_S706, (F32_abs((_S703))), _S730);
        (*pdfs_0)[int(3)] = _S745;
        float3  _S746 = sheenVelvetBSDF(out_dir_1, _S702, ggx_n_1, _S705, material_14, _S730);
        (*throughputs_0)[int(3)] = _S746;
    }
    if(_S719)
    {
        _S719 = (_S730.p_toon) > 0.0f;
    }
    else
    {
        _S719 = false;
    }
    if(_S719)
    {
        ToonProfile _S747 = toonProfile(_S702, _S705, material_14);
        float _S748 = toonPDF(out_dir_1, _S705, _S747, _S730);
        (*pdfs_0)[int(4)] = _S748;
        float3  _S749 = toonBSDF(out_dir_1, _S705, _S747, _S730);
        (*throughputs_0)[int(4)] = _S749;
    }
    if(_S722)
    {
        _S719 = (_S730.p_coat) > 0.0f;
    }
    else
    {
        _S719 = false;
    }
    if(_S719)
    {
        float _S750 = coatPDF(_S702, _S729, _S711, _S730);
        (*pdfs_0)[int(5)] = _S750;
        float3  _S751 = coatBSDF(_S730);
        (*throughputs_0)[int(5)] = _S751;
    }
    return;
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
    float3  _S752 = make_float3 (0.0f);
    bool shaded_0 = false;
    float3  world_1 = _S752;
    uint i_9 = 0U;
    float3  color_1 = _S752;
    for(;;)
    {
        if(i_9 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S753 = ((*pdfs_1)[i_9]) > 0.0f;
        if(_S753)
        {
            bool _S754 = (fcptWorldReadsPath());
            bool _S755;
            if(_S754)
            {
                _S755 = true;
            }
            else
            {
                _S755 = !shaded_0;
            }
            bool shaded_1;
            float3  world_2;
            if(_S755)
            {
                bool _S756 = i_9 == 5U;
                uint _S757 = _slang_select(_S756, 5U,i_9);
                bool _S758 = i_9 == 4U;
                uint _S759 = _slang_select(_S758, 6U,_S757);
                bool _S760 = i_9 == 3U;
                uint _S761 = _slang_select(_S760, 4U,_S759);
                float3  _S762 = (fcptEnvMapSample((dir_7), (depth_1), (_S761)));
                world_2 = _S762;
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

static __device__ __noinline__ float3  closuresSky_0(float3  in_dir_5, float3  dir_8, float3  smooth_n_2, float3  geometry_n_1, uint offset_1, uint count_2, float wavelength_3, float eta_i_5, float eta_o_4, bool is_inside_2, uint random_state_6, float pdf_1, bool competing_0, uint depth_2)
{
    float3  _S763;
    uint i_11;
    float density_0;
    FixedArray<float3 , 6>  terms_1;
    FixedArray<float, 6>  pdfs_2;
    bool _S764 = wrongSide_0(is_inside_2, false, dir_8, geometry_n_1);
    for(;;)
    {
        float3  _S765 = make_float3 (0.0f);
        _S763 = _S765;
        FixedArray<float3 , 6>  _S766 = { { _S765, _S765, _S765, _S765, _S765, _S765 } };
        terms_1[int(0)] = _S765;
        terms_1[int(1)] = _S765;
        terms_1[int(2)] = _S765;
        terms_1[int(3)] = _S765;
        terms_1[int(4)] = _S765;
        terms_1[int(5)] = _S765;
        FixedArray<float, 6>  _S767 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S768 = (fkClosureWeight((offset_1), (k_3)));
            float total_1 = total_0 + _S768;
            uint k_4 = k_3 + 1U;
            k_3 = k_4;
            total_0 = total_1;
        }
        bool _S769 = !(total_0 > 0.0f);
        if(_S769)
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
            BSDFMaterial _S770 = (fkClosureMaterial((offset_1), (k_3)));
            BSDFMaterial _S771 = pathMaterial(_S770, wavelength_3);
            Facets _S772 = drawFacets(in_dir_5, smooth_n_2, _S771, random_state_6);
            FixedArray<float3 , 6>  throughputs_1;
            FixedArray<float, 6>  lp_0;
            BSDF(in_dir_5, dir_8, smooth_n_2, _S771, eta_i_5, eta_o_4, _S764, _S772, &throughputs_1, &lp_0);
            float _S773 = (fkClosureWeight((offset_1), (k_3)));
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
                bool _S774 = (lp_0[i_11]) > 0.0f;
                if(_S774)
                {
                    float3  _S775 = terms_1[i_11] + make_float3 (_S773) * throughputs_1[i_11] * make_float3 (lp_0[i_11]);
                    terms_1[i_11] = _S775;
                    float _S776 = _S773 / total_0 * lp_0[i_11];
                    float _S777 = pdfs_2[i_11] + _S776;
                    pdfs_2[i_11] = _S777;
                    float density_2 = density_0 + _S776;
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
    float3  f_1 = _S763;
    for(;;)
    {
        if(i_11 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S778 = (pdfs_2[i_11]) > 0.0f;
        if(_S778)
        {
            float _S779 = _slang_select(competing_0, density_0,0.0f);
            float3  _S780 = terms_1[i_11] / make_float3 (_S779 + pdf_1);
            terms_1[i_11] = _S780;
            float3  f_2 = f_1 + terms_1[i_11];
            f_1 = f_2;
        }
        uint i_13 = i_11 + 1U;
        i_11 = i_13;
    }
    bool _S781 = (fcptWorldReadsPath());
    bool _S782;
    if(_S781)
    {
        _S782 = !all_1(f_1 == _S763);
    }
    else
    {
        _S782 = false;
    }
    if(_S782)
    {
        FixedArray<float3 , 6>  _S783 = terms_1;
        FixedArray<float, 6>  _S784 = pdfs_2;
        float3  _S785 = skyColor_0(dir_8, &_S783, &_S784, depth_2);
        return _S785;
    }
    return f_1;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_6, float3  dir_9, FKSurface * surface_1, BSDFMaterial * material_15, float2  eta_1, bool is_inside_3, Facets * facets_1, float pdf_2, bool competing_1, FixedArray<float3 , 6>  * terms_2, FixedArray<float, 6>  * pdfs_3)
{
    bool _S786 = wrongSide_0(is_inside_3, false, dir_9, surface_1->geometry_n);
    BSDF(in_dir_6, dir_9, surface_1->smooth_n, *material_15, eta_1.x, eta_1.y, _S786, *facets_1, terms_2, pdfs_3);
    float3  _S787 = make_float3 (0.0f);
    uint i_14 = 0U;
    float3  f_3 = _S787;
    for(;;)
    {
        if(i_14 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S788 = ((*pdfs_3)[i_14]) > 0.0f;
        if(_S788)
        {
            float3  _S789 = (*terms_2)[i_14] * make_float3 ((*pdfs_3)[i_14]);
            float _S790 = (*pdfs_3)[i_14];
            float _S791 = _slang_select(competing_1, _S790,0.0f);
            float3  _S792 = _S789 / make_float3 (_S791 + pdf_2);
            (*terms_2)[i_14] = _S792;
            float3  f_4 = f_3 + (*terms_2)[i_14];
            f_3 = f_4;
        }
        uint i_15 = i_14 + 1U;
        i_14 = i_15;
    }
    return f_3;
}

static __device__ __forceinline__ SkySample sampleSky_0(FKRay * ray_0, FKSurface * surface_2, float wavelength_4, float2  eta_2, bool is_inside_4, uint init_random_state_0, Facets * facets_2, bool competing_2, ShadowContext * context_2)
{
    uint2  _S793 = (fcptEnvironmentCdfSize());
    uint2  _S794 = make_uint2 (1U, 0U);
    uint2  _S795 = _S793 - _S794;
    float2  _S796 = drawPair(init_random_state_0, 6U);
    float2  _S797 = drawPair(init_random_state_0, 7U);
    uint _S798 = _S795.x;
    uint _S799 = searchCDF_0(make_uint2 (_S798, 0U), make_uint2 (0U, 1U), _S795.y, _S796.x);
    uint _S800 = searchCDF_0(make_uint2 (0U, _S799), _S794, _S798, _S796.y);
    float2  _S801 = make_float2 ((float)_S795.x, (float)_S795.y);
    float2  _S802 = (make_float2 (float(_S800), float(_S799)) + _S797) / _S801 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S803 = _S802.y;
    float _S804 = (F32_sin((_S803)));
    float _S805 = _S802.x;
    float3  _S806 = skyFrame_0(make_float3 (_S804 * (F32_cos((_S805))), (F32_cos((_S803))), _S804 * (F32_sin((_S805)))));
    float _S807 = environmentPdf_0(_S806);
    bool _S808 = !(_S807 > 0.0f);
    if(_S808)
    {
        float3  _S809 = make_float3 (0.0f);
        return SkySample_x24init_0(_S806, _S809, _S809, init_random_state_0);
    }
    uint _S810 = surface_2->closure_count;
    bool _S811 = (surface_2->closure_count) >= 2U;
    float3  seen_1;
    if(_S811)
    {
        float3  _S812 = closuresSky_0(ray_0->unit_direction, _S806, surface_2->smooth_n, surface_2->geometry_n, surface_2->closure_offset, _S810, wavelength_4, eta_2.x, eta_2.y, is_inside_4, surface_2->random_state, _S807, competing_2, context_2->depth + 1U);
        seen_1 = _S812;
    }
    else
    {
        BSDFMaterial _S813 = pathMaterial(surface_2->material, wavelength_4);
        BSDFMaterial _S814 = _S813;
        FixedArray<float3 , 6>  terms_3;
        FixedArray<float, 6>  pdfs_4;
        float3  _S815 = skyLobes_0(ray_0->unit_direction, _S806, surface_2, &_S814, eta_2, is_inside_4, facets_2, _S807, competing_2, &terms_3, &pdfs_4);
        bool _S816 = (fcptWorldReadsPath());
        bool _S817;
        if(_S816)
        {
            _S817 = !all_1(_S815 == make_float3 (0.0f));
        }
        else
        {
            _S817 = false;
        }
        if(_S817)
        {
            uint _S818 = context_2->depth + 1U;
            FixedArray<float3 , 6>  _S819 = terms_3;
            FixedArray<float, 6>  _S820 = pdfs_4;
            float3  _S821 = skyColor_0(_S806, &_S819, &_S820, _S818);
            seen_1 = _S821;
        }
        else
        {
            seen_1 = _S815;
        }
    }
    float3  _S822 = make_float3 (0.0f);
    bool _S823 = all_1(seen_1 == _S822);
    if(_S823)
    {
        return SkySample_x24init_0(_S806, _S822, _S822, init_random_state_0);
    }
    float3  _S824 = skyRadiance_0(ray_0->origin, surface_2, is_inside_4, _S806, context_2, init_random_state_0);
    return SkySample_x24init_0(_S806, _S824, seen_1 * _S824, init_random_state_0);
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
    SampleBSDF _S825 = (fcptConnectHair((surface_3->hair), ((&surface_3->material)->albedo), ((&surface_3->material)->specular_tint), (in_dir_7), (light_1->dir)));
    float3  _S826 = _S825.throughput * make_float3 (_S825.pdf);
    float _S827 = light_1->density;
    float _S828 = 1.0f + _S825.pdf * _S825.pdf / (light_1->density * light_1->density);
    bool _S829;
    if(competing_3)
    {
        _S829 = _S827 > 0.0f;
    }
    else
    {
        _S829 = false;
    }
    float _S830 = _slang_select(_S829, _S828,1.0f);
    return _S826 / make_float3 (_S830) * light_1->radiance;
}

__device__ __noinline__ Random draw(uint address_2, uint variable_2)
{
    uint _S831 = noiseTexel_0(address_2, variable_2);
    bool _S832 = (variable_2 & 2147483648U) != 0U;
    bool _S833 = _S831 == 4294967295U;
    if(_S833)
    {
        uint _S834 = stream(address_2, variable_2 & 2147483647U);
        Random _S835 = pcg(_S834);
        if(_S832)
        {
            Random _S836 = pcg(_S835.state);
            return Random_x24init_0(address_2, _S836.value);
        }
        return Random_x24init_0(address_2, _S835.value);
    }
    uint _S837 = _slang_select(_S832, 16U,0U);
    float _S838 = noiseValue_0(_S831 >> _S837);
    return Random_x24init_0(address_2, _S838);
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_10, float3  radiance_1, float density_3, uint random_state_7)
{
    TreeSample _S839;
    (&_S839)->dir = dir_10;
    (&_S839)->radiance = radiance_1;
    (&_S839)->density = density_3;
    (&_S839)->random_state = random_state_7;
    return _S839;
}

__device__ uint pickChild(LightNode first_2, LightNode second_1, float3  p_8, float3  normal_4, float * pick_0, float * probability_3)
{
    float _S840 = importance(first_2, p_8, normal_4);
    float _S841 = importance(second_1, p_8, normal_4);
    float2  _S842 = make_float2 (_S840, _S841);
    bool _S843 = _S840 == 0.0f;
    bool _S844;
    if(_S843)
    {
        _S844 = _S841 == 0.0f;
    }
    else
    {
        _S844 = false;
    }
    if(_S844)
    {
        return 2U;
    }
    float _S845 = _S840 + _S841;
    bool _S846 = _S841 > 0.0f;
    if(_S846)
    {
        _S844 = (*pick_0 * _S845) >= _S840;
    }
    else
    {
        _S844 = false;
    }
    uint _S847 = uint(_S844);
    float _S848 = (F32_min(((*pick_0 * _S845 - float(_S847) * _S840) / _slang_vector_get_element(_S842, _S847)), (0.99999994039535522f)));
    *pick_0 = _S848;
    float _S849 = *probability_3 * (_slang_vector_get_element(_S842, _S847) / _S845);
    *probability_3 = _S849;
    return _S847;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_9, float u1_0, float u2_0)
{
    float3  _S850 = center_1 - p_9;
    float _S851 = radius_1 * radius_1 / dot_0(_S850, _S850);
    float _S852 = u1_0 * _S851 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S851), (0.0f)))))));
    float _S853 = 2.0f * u1_0;
    bool _S854 = _S851 >= 1.0f;
    float _S855 = _slang_select(_S854, _S853,_S852);
    float _S856 = (F32_sqrt(((F32_max((_S855 * (2.0f - _S855)), (0.0f))))));
    float _S857 = 6.28318548202514648f * u2_0;
    float3  _S858 = make_float3 (_S856 * (F32_cos((_S857))), 1.0f - _S855, _S856 * (F32_sin((_S857))));
    float3  _S859 = ((((_S850)) * make_float3(rnorm3df(((_S850)).x, ((_S850)).y, ((_S850)).z))));
    float3  _S860 = tangentToWorld(_S858, _S859);
    return _S860;
}

__device__ float3  pointLightRadiance(float3  color_3, float intensity_0, float radius_2)
{
    return color_3 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S861 = center_2 - ray_1->origin;
    float3  _S862 = ray_1->unit_direction;
    float _S863 = dot_0(_S861, ray_1->unit_direction);
    float3  _S864 = _S861 - make_float3 (_S863) * _S862;
    float _S865 = dot_0(_S864, _S864);
    float _S866 = radius_3 * radius_3;
    bool _S867 = _S865 > _S866;
    if(_S867)
    {
        return 4.294967296e+09f;
    }
    float _S868 = (F32_sqrt((_S866 - _S865)));
    float _S869 = _S863 - _S868;
    float _S870 = _S863 + _S868;
    bool _S871 = _S869 > 0.0000152587890625f;
    bool _S872;
    if(_S871)
    {
        _S872 = _S869 < max_len_0;
    }
    else
    {
        _S872 = false;
    }
    if(_S872)
    {
        return _S869;
    }
    bool _S873 = _S870 > 0.0000152587890625f;
    if(_S873)
    {
        _S872 = _S870 < max_len_0;
    }
    else
    {
        _S872 = false;
    }
    if(_S872)
    {
        return _S870;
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
    float _S874 = sign_0(dot_0(- dir_11, n_9));
    float3  _S875 = emissive_0 * make_float3 ((F32_max((_S874), (0.0f))));
    bool _S876 = ((true));
    float3  _S877 = _slang_select(_S876, emissive_0,_S875);
    return _S877;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_3, float3  geometry_n_2, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S878 = draw(init_random_state_1, 4U);
    float3  _S879 = make_float3 (0.0f);
    TreeSample _S880 = TreeSample_x24init_0(_S879, _S879, 0.0f, init_random_state_1);
    TreeSample sample_0 = _S880;
    float3  _S881 = _slang_select(sided_0, _S879,smooth_n_3);
    float3  _S882 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_3;
    float pick_1 = _S878.value;
    float probability_4 = 1.0f;
    uint n_10 = 0U;
    for(;;)
    {
        uint4  _S883 = (fcptLightNode((n_10)));
        if((_S883.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S884 = (fcptLightSecond((n_10)));
        uint _S885 = n_10 + 1U;
        LightNode _S886 = (fcptLightBounds((_S885)));
        LightNode _S887 = (fcptLightBounds((_S884)));
        uint _S888 = pickChild(_S886, _S887, origin_4, _S881, &pick_1, &probability_4);
        bool _S889 = _S888 > 1U;
        if(_S889)
        {
            return sample_0;
        }
        bool _S890 = _S888 == 1U;
        uint _S891 = _slang_select(_S890, _S884,_S885);
        n_10 = _S891;
    }
    bool _S892 = n_10 == 0U;
    bool _S893;
    if(_S892)
    {
        LightNode _S894 = (fcptLightBounds((0U)));
        float _S895 = importance(_S894, origin_4, _S881);
        _S893 = !(_S895 > 0.0f);
    }
    else
    {
        _S893 = false;
    }
    if(_S893)
    {
        return sample_0;
    }
    uint4  _S896 = (fcptLightNode((n_10)));
    bool _S897 = (fcptLampsUsed());
    if(_S897)
    {
        _S893 = (_S896.x) == 2U;
    }
    else
    {
        _S893 = false;
    }
    uint _S898 = _S896.w;
    bool _S899 = (fcptLampsUsed());
    uint _S900 = _slang_select(_S899, _S898,0U);
    float2  _S901 = make_float2 (0.0f);
    FKHit _S902 = Hit_x24init_0(_S901, 4294967295U, 0U, 0U, 0.0f);
    bool _S903;
    if(_S893)
    {
        _S903 = _S900 == 0U;
    }
    else
    {
        _S903 = false;
    }
    float3  start_2;
    float3  lift_n_0;
    float3  shadow_1;
    float3  emitter_point_0;
    FKHit emitter_0;
    if(_S903)
    {
        uint _S904 = _S896.y;
        FKLight _S905 = (fcptLight((_S904)));
        if(sided_0)
        {
            float _S906 = sign_0(dot_0(geometry_n_2, _S905.position - origin_4));
            float3  lift_n_1 = smooth_n_3 * make_float3 (_S906);
            float3  _S907 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            start_2 = _S907;
            lift_n_0 = lift_n_1;
        }
        else
        {
            start_2 = _S882;
            lift_n_0 = smooth_n_3;
        }
        bool _S908 = (_S905.variance) == 0.0f;
        if(_S908)
        {
            float3  _S909 = _S905.position - start_2;
            float3  _S910 = ((((_S909)) * make_float3(rnorm3df(((_S909)).x, ((_S909)).y, ((_S909)).z))));
            (&sample_0)->dir = _S910;
            float3  _S911 = _S905.color * make_float3 (_S905.intensity) / make_float3 (dot_0(_S909, _S909) * probability_4);
            (&sample_0)->radiance = _S911;
            shadow_1 = _S909;
            emitter_0 = _S902;
            emitter_point_0 = _S879;
        }
        else
        {
            float2  _S912 = drawPair(init_random_state_1, 5U);
            float3  _S913 = sampleSphere(_S905.position, _S905.variance, start_2, _S912.x, _S912.y);
            (&sample_0)->dir = _S913;
            float _S914 = sphereDensity(_S905.position, _S905.variance, start_2);
            float _S915 = probability_4 * _S914;
            (&sample_0)->density = _S915;
            float3  _S916 = pointLightRadiance(_S905.color, _S905.intensity, _S905.variance);
            float3  _S917 = _S916 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S917;
            FKRay _S918 = Ray_x24init_0(start_2, (&sample_0)->dir);
            float _S919 = raySphere_0(_S905.position, _S905.variance, &_S918, 4.294967296e+09f);
            float3  shadow_2 = (&sample_0)->dir * make_float3 (_S919);
            FKHit _S920 = Hit_x24init_0(_S901, _S904, 0U, 1U, 0.0f);
            float3  _S921 = start_2 + shadow_2;
            shadow_1 = shadow_2;
            emitter_0 = _S920;
            emitter_point_0 = _S921;
        }
    }
    else
    {
        bool _S922 = !_S893;
        uint triangle_index_3;
        if(_S922)
        {
            uint _S923 = (fcptTriangleOffset((_S896.y)));
            uint _S924 = _S923 + _S896.z;
            triangle_index_3 = _S924;
        }
        else
        {
            triangle_index_3 = 4294967295U;
        }
        bool _S925 = _S900 == 3U;
        if(_S925)
        {
            _S903 = sided_0;
        }
        else
        {
            _S903 = false;
        }
        if(_S903)
        {
            FKLight _S926 = (fcptLight((_S896.y)));
            float _S927 = sign_0(dot_0(geometry_n_2, _S926.position - origin_4));
            float3  lift_n_2 = smooth_n_3 * make_float3 (_S927);
            float3  _S928 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            start_2 = _S928;
            lift_n_0 = lift_n_2;
        }
        else
        {
            start_2 = _S882;
            lift_n_0 = smooth_n_3;
        }
        Matrix<float, 3, 3>  _S929 = lightShape_0(_S896, triangle_index_3, _S900, start_2);
        float2  _S930 = drawPair(init_random_state_1, 5U);
        float _S931 = (F32_sqrt((_S930.x)));
        float _S932 = _S930.y;
        float2  _S933 = make_float2 (_S931 * (1.0f - _S932), _S931 * _S932);
        bool _S934 = _S900 == 1U;
        float2  uv_1;
        if(_S934)
        {
            float2  _S935 = make_float2 (2.0f) * _S930 - make_float2 (1.0f);
            uv_1 = _S935;
        }
        else
        {
            bool _S936 = _S900 >= 2U;
            if(_S936)
            {
                float _S937 = 6.28318548202514648f * _S932;
                float2  _S938 = make_float2 (_S931) * make_float2 ((F32_cos((_S937))), (F32_sin((_S937))));
                uv_1 = _S938;
            }
            else
            {
                uv_1 = _S933;
            }
        }
        float _S939 = 1.0f - uv_1.x - uv_1.y;
        float _S940 = 1.0f - _S931;
        bool _S941 = _S900 == 0U;
        float _S942 = _slang_select(_S941, _S940,_S939);
        float3  _S943 = mul_0(make_float3 (_S942, uv_1.x, uv_1.y), _S929);
        float3  _S944 = cross_0(_S929.rows[int(1)] - _S929.rows[int(0)], _S929.rows[int(2)] - _S929.rows[int(0)]);
        if(_S893)
        {
            _S903 = !((dot_0(_S944, _S943 - origin_4)) > 0.0f);
        }
        else
        {
            _S903 = false;
        }
        if(_S903)
        {
            return sample_0;
        }
        if(sided_0)
        {
            float _S945 = sign_0(dot_0(geometry_n_2, _S943 - origin_4));
            float3  _S946 = smooth_n_3 * make_float3 (_S945);
            float3  _S947 = _slang_select(_S925, lift_n_0,_S946);
            float3  _S948 = origin_4 + make_float3 (geometry_offset_1) * _S947;
            start_2 = _S948;
            lift_n_0 = _S947;
        }
        else
        {
            bool _S949 = !((dot_0(smooth_n_3, _S943 - origin_4)) > 0.0f);
            if(_S949)
            {
                return sample_0;
            }
        }
        FKHit _S950 = Hit_x24init_0(uv_1, _S896.y, triangle_index_3, uint(_S893), 0.0f);
        float3  _S951 = _S943 - start_2;
        float3  _S952 = ((((_S951)) * make_float3(rnorm3df(((_S951)).x, ((_S951)).y, ((_S951)).z))));
        (&sample_0)->dir = _S952;
        float _S953 = probability_4;
        float _S954 = _slang_select(_S934, 8.0f,1.0f);
        bool _S955 = _S900 >= 2U;
        float _S956 = _slang_select(_S955, 6.28318548202514648f,_S954);
        float _S957 = solidAngle(_S953, _S944 * make_float3 (_S956), _S951);
        (&sample_0)->density = _S957;
        shadow_1 = _S951;
        emitter_0 = _S950;
        emitter_point_0 = _S943;
    }
    FKHit _S958 = emitter_0;
    float3  _S959 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, init_random_state_1, &_S958);
    bool _S960 = (emitter_0.instance_index) != 4294967295U;
    if(_S960)
    {
        bool _S961 = (fcptShadowFirst());
        bool _S962 = !_S961;
        if(_S962)
        {
            _S893 = true;
        }
        else
        {
            _S893 = !all_1(_S959 == _S879);
        }
    }
    else
    {
        _S893 = false;
    }
    if(_S893)
    {
        FKSurface _S963 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (init_random_state_1), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S963.random_state;
        float3  _S964 = emitted_0(_S963.material.emissive, (&sample_0)->dir, _S963.smooth_n);
        float3  _S965 = _slang_select(_S963.skip, _S879,_S964);
        float3  _S966 = _S965 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S966;
    }
    float3  _S967 = (&sample_0)->radiance * _S959;
    bool _S968 = all_1(_S959 == _S879);
    float3  _S969 = _slang_select(_S968, _S879,_S967);
    (&sample_0)->radiance = _S969;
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
    float _S970 = 1.0f / (1.0f + b_1 / a_6 * (b_1 / a_6));
    bool _S971 = b_1 > 0.0f;
    float _S972 = _slang_select(_S971, _S970,1.0f);
    return _S972;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_0, float3  light_point_1)
{
    bool _S973 = vertex_0->none;
    if(_S973)
    {
        return 1.0f;
    }
    uint _S974 = (fcptLightSlot((*hit_0)));
    float _S975 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S974, light_point_1);
    float _S976 = powerHeuristic(vertex_0->pdf, _S975);
    return _S976;
}

struct Selection
{
    Reservoir r;
    float w_sum;
    float3  color;
    uint random_state;
    float3  glow;
    bool sums;
};

static __device__ Domain Domain_x24init_0(float3  x0_0, float3  x1_0, FKHit * hit_1, float width_0, float spread_0, float2  raster_0)
{
    Domain _S977;
    (&_S977)->x0 = x0_0;
    (&_S977)->x1 = x1_0;
    (&_S977)->hit = *hit_1;
    (&_S977)->width = width_0;
    (&_S977)->spread = spread_0;
    (&_S977)->raster = raster_0;
    return _S977;
}

static __device__ bool nextPath_0(Selection * sel_0, float scale_3, float3  seen_2, Reservoir * r_2, Domain * path_1)
{
    Reservoir _S978 = (Reservoir{});
    *r_2 = _S978;
    float3  _S979 = make_float3 (0.0f);
    float2  _S980 = make_float2 (0.0f);
    FKHit _S981 = Hit_x24init_0(_S980, 0U, 0U, 0U, 0.0f);
    Domain _S982 = Domain_x24init_0(_S979, _S979, &_S981, 0.0f, 0.0f, _S980);
    *path_1 = _S982;
    float3  color_4 = seen_2;
    float w_14 = 1.0f;
    for(;;)
    {
        uint _S983 = (fcptSamples());
        float3  _S984 = color_4 + sel_0->glow / make_float3 (float(_S983));
        color_4 = _S984;
        fcptStorePathColor((sel_0->random_state), (make_float4 ((color_4 + sel_0->color).x, (color_4 + sel_0->color).y, (color_4 + sel_0->color).z, w_14)));
        sel_0->color = _S979;
        sel_0->glow = _S979;
        color_4 = _S979;
        uint _S985 = (fcptTakeItem());
        sel_0->random_state = _S985;
        bool _S986 = (sel_0->random_state) == 4294967295U;
        if(_S986)
        {
            return false;
        }
        uint2  _S987 = (fcptRenderSize());
        uint _S988 = _S987.x;
        uint _S989 = _S988 * _S987.y;
        uint _S990 = sel_0->random_state % _S989;
        uint _S991 = _S990 % _S988;
        int _S992 = int(_S991);
        uint _S993 = _S990 / _S988;
        int2  _S994 = make_int2 (_S992, int(_S993));
        Domain dom_2 = _S982;
        bool _S995 = (fcptCurrentDomain((_S994), (&dom_2)));
        float _S996 = _slang_select(_S995, 1.0f,0.0f);
        uint _S997 = (fcptFrame());
        uint _S998 = sel_0->random_state / _S989;
        uint _S999 = _S997 + _S998;
        bool _S1000 = _S996 > 0.0f;
        bool _S1001;
        if(_S1000)
        {
            Domain _S1002 = dom_2;
            bool _S1003 = beginPath_0(_S994, _S990, _S999, &_S1002, scale_3, r_2, path_1, &color_4);
            _S1001 = _S1003;
        }
        else
        {
            _S1001 = false;
        }
        if(_S1001)
        {
            return true;
        }
        w_14 = _S996;
    }
}

static __device__ bool regenerating_0(bool sums_0)
{
    bool _S1004;
    if(sums_0)
    {
        bool _S1005 = (fcptRegenerates());
        _S1004 = _S1005;
    }
    else
    {
        _S1004 = false;
    }
    if(_S1004)
    {
        uint _S1006 = (fcptSamples());
        _S1004 = _S1006 == 1U;
    }
    else
    {
        _S1004 = false;
    }
    return _S1004;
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
    Shift _S1007;
    (&_S1007)->f = f_5;
    (&_S1007)->jac = jac_0;
    return _S1007;
}

__device__ float3  pathColor(float3  f_6, float3  weight_0, float wavelength_5)
{
    bool _S1008 = wavelength_5 > 0.0f;
    if(_S1008)
    {
        float _S1009 = upsample(f_6, wavelength_5);
        return weight_0 * make_float3 (_S1009);
    }
    return f_6;
}

static __device__ uint extractBits_0(uint e_2, uint offset_2, uint count_3)
{
    return (e_2 >> offset_2) & ((1U << count_3) - 1U);
}

__device__ float3  safeDivide(float3  a_7, float3  b_2)
{
    float3  _S1010 = a_7 / b_2;
    float3  _S1011 = make_float3 (0.0f);
    bool3  _S1012 = b_2 == _S1011;
    float3  _S1013 = _slang_select(_S1012, _S1011,_S1010);
    return _S1013;
}

__device__ Reservoir withEnd(Reservoir r_3, uint end_type_0, uint end_0, float3  f_7)
{
    Reservoir candidate_0 = r_3;
    uint _S1014 = insertBits_0(r_3.path, end_0, 0U, 5U);
    uint _S1015 = insertBits_0(_S1014, end_type_0, 12U, 3U);
    (&candidate_0)->path = _S1015;
    (&candidate_0)->f = f_7;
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
    float _S1016 = rgb_to_greyscale(abs_0(f_8));
    return _S1016;
}

__device__ void offer(Selection * sel_1, Reservoir candidate_1, float3  weight_1)
{
    float _S1017 = resamplingTarget(weight_1);
    bool _S1018 = _S1017 > 0.0f;
    bool _S1019;
    if(_S1018)
    {
        _S1019 = _S1017 < 3.00000000549775576e+38f;
    }
    else
    {
        _S1019 = false;
    }
    bool _S1020 = !_S1019;
    if(_S1020)
    {
        return;
    }
    bool _S1021 = sel_1->sums;
    if(_S1021)
    {
        float3  _S1022 = sel_1->color + weight_1;
        sel_1->color = _S1022;
        return;
    }
    float _S1023 = sel_1->w_sum + _S1017;
    sel_1->w_sum = _S1023;
    float3  _S1024 = sel_1->color + weight_1;
    sel_1->color = _S1024;
    Random _S1025 = pcg(sel_1->random_state);
    sel_1->random_state = _S1025.state;
    bool _S1026 = (_S1025.value * sel_1->w_sum) <= _S1017;
    if(_S1026)
    {
        sel_1->r = candidate_1;
    }
    return;
}

static __device__ Shift escape_0(Reservoir * r_4, bool replay_0, uint stop_0, uint rc_0, uint end_1, uint end_type_1, float scale_4, uint strata_0, Reservoir * chain_0, float3  chain_throughput_0, uint b_3, FKRay * ray_2, float3  throughput_0, float density_4, Vertex * prev_0, NEEVertex * nee_vertex_0, float sky_pdf_0, float3  spectral_weight_0, float wavelength_6, Selection * sel_2)
{
    Shift _S1027 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
    bool _S1028 = !nee_vertex_0->none;
    float _S1029 = _slang_select(_S1028, sky_pdf_0,0.0f);
    float3  _S1030 = ray_2->unit_direction;
    float _S1031 = escapeWeight_0(_S1029, ray_2->unit_direction);
    uint _S1032 = prev_0->lobe;
    bool _S1033 = (fcptFlagsEscapes());
    float3  _S1034 = environment_0(_S1030, b_3, (prev_0->lobe) | _slang_select(_S1033, 8U,0U));
    float3  _S1035 = pathColor(throughput_0 * _S1034, spectral_weight_0, wavelength_6);
    if(replay_0)
    {
        bool _S1036 = b_3 == stop_0;
        bool _S1037;
        if(_S1036)
        {
            _S1037 = rc_0 == 3U;
        }
        else
        {
            _S1037 = false;
        }
        if(_S1037)
        {
            return Shift_x24init_0(_S1035 * make_float3 (_S1031) / make_float3 (r_4->jac), density_4 / r_4->jac);
        }
        bool _S1038 = rc_0 == 0U;
        if(_S1038)
        {
            _S1037 = end_type_1 == 3U;
        }
        else
        {
            _S1037 = false;
        }
        if(_S1037)
        {
            _S1037 = b_3 == end_1;
        }
        else
        {
            _S1037 = false;
        }
        if(_S1037)
        {
            _S1037 = !prev_0->rough;
        }
        else
        {
            _S1037 = false;
        }
        if(_S1037)
        {
            return Shift_x24init_0(_S1035 * make_float3 (_S1031), 1.0f);
        }
        return _S1027;
    }
    Reservoir candidate_2 = *chain_0;
    uint _S1039 = chain_0->path;
    uint _S1040 = extractBits_0(chain_0->path, 10U, 2U);
    bool _S1041 = _S1040 == 1U;
    if(_S1041)
    {
        uint _S1042 = extractBits_0(_S1039, 5U, 5U);
        bool _S1043 = _S1042 == b_3;
        float _S1044 = _slang_select(_S1043, 1.0f,_S1031);
        float3  _S1045 = safeDivide(_S1035 * make_float3 (_S1044), chain_throughput_0);
        (&candidate_2)->radiance = _S1045;
    }
    else
    {
        bool _S1046 = prev_0->rough;
        if(_S1046)
        {
            uint _S1047 = insertBits_0(strata_0, b_3 + 1U, 5U, 5U);
            uint _S1048 = insertBits_0(_S1047, 3U, 10U, 2U);
            uint _S1049 = insertBits_0(_S1048, _S1032, 15U, 3U);
            bool _S1050 = prev_0->inside;
            uint _S1051 = _slang_select(_S1050, 1U,0U);
            uint _S1052 = insertBits_0(_S1049, _S1051, 22U, 1U);
            (&candidate_2)->path = _S1052;
            (&candidate_2)->jac = prev_0->pdf;
            (&candidate_2)->dir = _S1030;
        }
    }
    float3  _S1053 = _S1035 * make_float3 (_S1031);
    Reservoir _S1054 = withEnd(candidate_2, 3U, b_3, _S1053);
    offer(sel_2, _S1054, _S1053 * make_float3 (scale_4) / make_float3 (density_4));
    return _S1027;
}

__device__ Reservoir finalize(Selection sel_3, float c_2)
{
    Reservoir r_5 = sel_3.r;
    float _S1055 = resamplingTarget((&r_5)->f);
    float _S1056 = sel_3.w_sum / _S1055;
    bool _S1057 = _S1055 > 0.0f;
    float _S1058 = _slang_select(_S1057, _S1056,0.0f);
    (&r_5)->w = _S1058;
    (&r_5)->c = c_2;
    return r_5;
}

static __device__ void restir_initial_regen_0(uint3  global_invocation_id_0)
{
    uint2  _S1059 = uint2 {global_invocation_id_0.x, global_invocation_id_0.y};
    int2  _S1060 = make_int2 ((int)_S1059.x, (int)_S1059.y);
    float3  _S1061 = make_float3 (0.0f);
    float2  _S1062 = make_float2 (0.0f);
    FKHit _S1063 = Hit_x24init_0(_S1062, 0U, 0U, 0U, 0.0f);
    Domain _S1064 = Domain_x24init_0(_S1061, _S1061, &_S1063, 0.0f, 0.0f, _S1062);
    Domain dom_3 = _S1064;
    uint _S1065 = global_invocation_id_0.x;
    uint2  _S1066 = (fcptRenderSize());
    uint _S1067 = _S1065 + _S1066.x * global_invocation_id_0.y;
    bool _S1068 = (fcptCurrentDomain((_S1060), (&dom_3)));
    bool _S1069 = !_S1068;
    if(_S1069)
    {
        Reservoir _S1070 = (Reservoir{});
        fcptStoreReservoirInitial((_S1060), (_S1070), ((&dom_3)->hit));
        fcptStorePathColor((_S1067), (make_float4 (0.0f)));
        return;
    }
    uint _S1071 = (fcptFrame());
    uint _S1072 = hash(_S1071);
    uint _S1073 = stream(_S1072, _S1067);
    Selection _S1074 = (Selection{});
    Selection initial_0 = _S1074;
    (&initial_0)->random_state = _S1067;
    (&initial_0)->sums = true;
    uint _S1075 = stream(_S1073, 0U);
    (&(&initial_0)->r)->seed = _S1075;
    FKHit _S1076 = (&dom_3)->hit;
    uint _S1077 = (fcptSamples());
    float _S1078 = 1.0f / float(_S1077);
    float3  seen_3 = _S1061;
    uint _S1079 = (fcptFrame());
    Domain _S1080 = dom_3;
    Reservoir r_6;
    Domain path_2;
    bool _S1081 = beginPath_0(_S1060, _S1067, _S1079, &_S1080, _S1078, &r_6, &path_2, &seen_3);
    bool _S1082;
    if(_S1081)
    {
        _S1082 = ((&(&initial_0)->r)->seed) == ((&r_6)->seed);
    }
    else
    {
        _S1082 = false;
    }
    FKHit hit_2;
    if(_S1082)
    {
        FKHit _S1083 = (&path_2)->hit;
        hit_2 = _S1083;
    }
    else
    {
        hit_2 = _S1076;
    }
    if(_S1081)
    {
        _S1082 = true;
    }
    else
    {
        bool _S1084 = nextPath_0(&initial_0, _S1078, seen_3, &r_6, &path_2);
        _S1082 = _S1084;
    }
    if(_S1082)
    {
        Shift _S1085 = (fcptWalkRegen((path_2), (r_6), (_S1078), (&initial_0)));
    }
    Reservoir _S1086 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S1060), (_S1086), (hit_2));
    return;
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_3, float3  origin_5, float3  smooth_n_4, float3  start_3)
{
    NEEVertex _S1087;
    (&_S1087)->none = none_0;
    (&_S1087)->pdf = pdf_3;
    (&_S1087)->origin = origin_5;
    (&_S1087)->smooth_n = smooth_n_4;
    (&_S1087)->start = start_3;
    return _S1087;
}

static __device__ Vertex Vertex_x24init_0(bool rough_0, uint lobe_1, float pdf_4, float cos_0, bool inside_0)
{
    Vertex _S1088;
    (&_S1088)->rough = rough_0;
    (&_S1088)->lobe = lobe_1;
    (&_S1088)->pdf = pdf_4;
    (&_S1088)->cos = cos_0;
    (&_S1088)->inside = inside_0;
    return _S1088;
}

__device__ uint noiseAddress(uint origin_6, uint bounce_0)
{
    uint2  _S1089 = make_uint2 (origin_6 & 2047U, (origin_6 >> 11U) & 2047U);
    uint _S1090 = 64U + bounce_0 * 17U;
    uint _S1091 = (fkBlueNoiseSize());
    uint2  _S1092 = noiseOffset(_S1090, _S1091);
    uint2  _S1093 = (_S1089 + _S1092) & make_uint2 (2047U);
    return ((_S1093.x) | ((_S1093.y) << 11U)) | ((origin_6 >> 22U) << 22U);
}

static __device__ float3  exp_0(float3  x_17)
{
    float3  result_9;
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
        *_slang_vector_get_element_ptr(&result_9, i_18) = (F32_exp((_slang_vector_get_element(x_17, i_18))));
        i_18 = i_18 + int(1);
    }
    return result_9;
}

static __device__ float3  flightWeight_0(float3  scatter_0, float3  extinction_0, float distance_1, bool scatters_0)
{
    float3  _S1094 = exp_0(- scatter_0 * make_float3 (distance_1));
    float3  _S1095 = make_float3 (3.0f) * exp_0(- extinction_0 * make_float3 (distance_1));
    float3  _S1096 = _S1095 / make_float3 (_S1094.x + _S1094.y + _S1094.z);
    float3  _S1097 = scatter_0 * _S1095 / make_float3 (dot_0(scatter_0, _S1094));
    float3  _S1098 = _slang_select(scatters_0, _S1097,_S1096);
    return _S1098;
}

static __device__ uint arrivalLobe_0(uint b_4, uint prev_lobe_0)
{
    bool _S1099 = b_4 > 0U;
    uint _S1100 = _slang_select(_S1099, prev_lobe_0,3U);
    return _S1100;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_1, uint depth_3, uint lobe_2, bool surface_4, float length_2, float width_1, FKHit * own_0, bool fiber_0)
{
    ShadowContext _S1101;
    (&_S1101)->extinction_behind = extinction_behind_0;
    (&_S1101)->extinction_front = extinction_front_0;
    (&_S1101)->fillings = fillings_0;
    (&_S1101)->side = side_1;
    (&_S1101)->depth = depth_3;
    (&_S1101)->lobe = lobe_2;
    (&_S1101)->surface = surface_4;
    (&_S1101)->length = length_2;
    (&_S1101)->width = width_1;
    (&_S1101)->own = *own_0;
    (&_S1101)->fiber = fiber_0;
    return _S1101;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1102 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1102)
    {
        return 0.07957746833562851f;
    }
    float _S1103 = g_0 * g_0;
    float _S1104 = 1.0f + _S1103 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1103) * 0.25f * 0.31830987334251404f / (_S1104 * (F32_sqrt((_S1104))));
}

__device__ float survivalProbability(float3  throughput_1, float density_5)
{
    return (F32_min(((F32_max(((F32_max((throughput_1.x), ((F32_max((throughput_1.y), (throughput_1.z)))))) / density_5), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_8)
{
    float2  _S1105 = drawPair(random_state_8, 11U);
    float _S1106 = 1.0f - 2.0f * _S1105.x;
    float _S1107 = (F32_sqrt(((F32_max((1.0f - _S1106 * _S1106), (0.0f))))));
    float _S1108 = 6.28318548202514648f * _S1105.y;
    return make_float3 (_S1107 * (F32_cos((_S1108))), _S1107 * (F32_sin((_S1108))), _S1106);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_12, uint random_state_9, float * pdf_5)
{
    bool _S1109 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1109)
    {
        *pdf_5 = 0.07957746833562851f;
        float3  _S1110 = isotropic_0(random_state_9);
        return _S1110;
    }
    float2  _S1111 = drawPair(random_state_9, 11U);
    float _S1112 = g_1 * g_1;
    float _S1113 = 2.0f * g_1;
    float _S1114 = (1.0f - _S1112) / (1.0f - g_1 + _S1113 * _S1111.x);
    float _S1115 = clamp_0((1.0f + _S1112 - _S1114 * _S1114) / _S1113, -1.0f, 1.0f);
    float _S1116 = (F32_sqrt(((F32_max((1.0f - _S1115 * _S1115), (0.0f))))));
    float _S1117 = 6.28318548202514648f * _S1111.y;
    float _S1118 = phaseHG_0(g_1, _S1115);
    *pdf_5 = _S1118;
    float3  _S1119 = tangentToWorld(make_float3 (_S1116 * (F32_cos((_S1117))), _S1115, _S1116 * (F32_sin((_S1117)))), dir_12);
    float3  _S1120 = ((((_S1119)) * make_float3(rnorm3df(((_S1119)).x, ((_S1119)).y, ((_S1119)).z))));
    return _S1120;
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_1, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_2, float velvet_0, float3  toon_2, float dispersion_0, float coat_3, float coat_roughness_0, float coat_ior_0, float3  coat_tint_0, float3  coat_normal_0)
{
    BSDFMaterial _S1121;
    (&_S1121)->albedo = albedo_1;
    (&_S1121)->emissive = emissive_1;
    (&_S1121)->roughness = roughness_0;
    (&_S1121)->metallic = metallic_0;
    (&_S1121)->transmission = transmission_0;
    (&_S1121)->ior = ior_1;
    (&_S1121)->absorption = absorption_0;
    (&_S1121)->specular_tint = specular_tint_0;
    (&_S1121)->specular_level = specular_level_0;
    (&_S1121)->translucent = translucent_0;
    (&_S1121)->sheen = sheen_2;
    (&_S1121)->sheen_roughness = sheen_roughness_0;
    (&_S1121)->anisotropy = anisotropy_0;
    (&_S1121)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1121)->tangent = tangent_2;
    (&_S1121)->velvet = velvet_0;
    (&_S1121)->toon = toon_2;
    (&_S1121)->dispersion = dispersion_0;
    (&_S1121)->coat = coat_3;
    (&_S1121)->coat_roughness = coat_roughness_0;
    (&_S1121)->coat_ior = coat_ior_0;
    (&_S1121)->coat_tint = coat_tint_0;
    (&_S1121)->coat_normal = coat_normal_0;
    return _S1121;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1122;
    (&_S1122)->scatter = scatter_1;
    (&_S1122)->extinction = extinction_1;
    (&_S1122)->g = g_2;
    return _S1122;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_5, float3  geometry_n_3, float geometry_offset_2, BSDFMaterial * material_16, bool skip_0, uint random_state_10, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0, uint closure_offset_0, uint closure_count_0)
{
    FKSurface _S1123;
    (&_S1123)->smooth_n = smooth_n_5;
    (&_S1123)->geometry_n = geometry_n_3;
    (&_S1123)->geometry_offset = geometry_offset_2;
    (&_S1123)->material = *material_16;
    (&_S1123)->skip = skip_0;
    (&_S1123)->random_state = random_state_10;
    (&_S1123)->coverage = coverage_0;
    (&_S1123)->encloses = encloses_0;
    (&_S1123)->volume = *volume_0;
    (&_S1123)->fills = fills_0;
    (&_S1123)->hair = hair_0;
    (&_S1123)->closure_offset = closure_offset_0;
    (&_S1123)->closure_count = closure_count_0;
    return _S1123;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_5, float u_1)
{
    float _S1124 = surface_5->coverage;
    bool _S1125 = u_1 < _S1124;
    if(_S1125)
    {
        return *surface_5;
    }
    float3  _S1126 = make_float3 (0.0f);
    float3  _S1127 = make_float3 (1.0f);
    BSDFMaterial _S1128 = Material_x24init_0(_S1126, _S1126, 0.0f, 0.0f, 0.0f, 0.0f, _S1126, _S1127, 1.0f, _S1126, _S1126, 0.5f, 0.0f, 0.0f, _S1126, 0.0f, _S1126, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1127, _S1126);
    BSDFMaterial material_17 = _S1128;
    (&material_17)->albedo = _S1127;
    (&material_17)->emissive = (&surface_5->material)->emissive;
    (&material_17)->transmission = 1.0f;
    (&material_17)->ior = 1.0f;
    (&material_17)->absorption = (&surface_5->material)->absorption;
    FKSurface through_2 = *surface_5;
    (&through_2)->material = material_17;
    return through_2;
}

__device__ float facingSign(float transmission_1, float3  face_0, float3  direction_0)
{
    bool _S1129 = transmission_1 > 0.0f;
    bool _S1130;
    if(_S1129)
    {
        _S1130 = true;
    }
    else
    {
        _S1130 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1131 = _slang_select(_S1130, 1.0f,-1.0f);
    return _S1131;
}

static __device__ bool arrivesBehind_0(float3  dir_13, float3  n_11)
{
    return (dot_0(dir_13, n_11)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_6, float3  dir_14)
{
    float3  _S1132 = surface_6->geometry_n;
    float _S1133 = facingSign((&surface_6->material)->transmission, surface_6->geometry_n, dir_14);
    FKSurface faced_0 = *surface_6;
    float3  _S1134 = surface_6->smooth_n * make_float3 (_S1133);
    (&faced_0)->smooth_n = _S1134;
    float3  _S1135 = _S1132 * make_float3 (_S1133);
    (&faced_0)->geometry_n = _S1135;
    return faced_0;
}

static __device__ float3  log_0(float3  x_18)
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
        *_slang_vector_get_element_ptr(&result_10, i_19) = (F32_log((_slang_vector_get_element(x_18, i_19))));
        i_19 = i_19 + int(1);
    }
    return result_10;
}

__device__ float3  beerLambert(float distance_2, float3  absorption_1)
{
    float3  _S1136 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_2) * log_0(_S1136));
}

__device__ bool dispersive(BSDFMaterial material_18)
{
    bool _S1137 = (material_18.dispersion) > 0.0f;
    bool _S1138;
    if(_S1137)
    {
        _S1138 = (material_18.ior) != 1.0f;
    }
    else
    {
        _S1138 = false;
    }
    return _S1138;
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
        uint _S1139 = (low_1 + high_1 + 1U) / 2U;
        bool _S1140 = (WAVELENGTH_CDF_0[_S1139]) <= u_2;
        if(_S1140)
        {
            low_1 = _S1139;
        }
        else
        {
            uint _S1141 = _S1139 - 1U;
            high_1 = _S1141;
        }
    }
    uint _S1142 = low_1;
    float _S1143 = WAVELENGTH_CDF_0[low_1 + 1U] - WAVELENGTH_CDF_0[low_1];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_1) + (u_2 - WAVELENGTH_CDF_0[_S1142]) / _S1143), _S1143 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_7)
{
    float _S1144 = clamp_0((wavelength_7 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1145 = (U32_min((uint(_S1144)), (79U)));
    uint _S1146 = 3U * _S1145;
    float3  _S1147 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1146], WAVELENGTH_WEIGHTS_0[_S1146 + 1U], WAVELENGTH_WEIGHTS_0[_S1146 + 2U]);
    float3  _S1148 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1146 + 3U], WAVELENGTH_WEIGHTS_0[_S1146 + 4U], WAVELENGTH_WEIGHTS_0[_S1146 + 5U]);
    return _S1147 + (_S1148 - _S1147) * make_float3 (_S1144 - float(_S1145));
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_19)
{
    float _S1149 = rgb_to_greyscale(material_19->translucent);
    return _S1149 > 0.0f;
}

__device__ float dispersedIor(float ior_2, float dispersion_1, float wavelength_8)
{
    bool _S1150 = !(dispersion_1 > 0.0f);
    if(_S1150)
    {
        return ior_2;
    }
    float _S1151 = (ior_2 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    return ior_2 + _S1151 * (1.0f / (wavelength_8 * wavelength_8) - 2.89662933349609375f);
}

__device__ float2  vertexEta(BSDFMaterial material_20, float n_dot_v_0)
{
    bool _S1152 = n_dot_v_0 < 0.0f;
    float _S1153 = _slang_select(_S1152, material_20.ior,1.0f);
    float _S1154 = _slang_select(_S1152, 1.0f,material_20.ior);
    return make_float2 (_S1153, _S1154);
}

__device__ float2  wavelengthEta(BSDFMaterial material_21, float n_dot_v_1, float wavelength_9)
{
    BSDFMaterial refractive_0 = material_21;
    bool _S1155 = wavelength_9 > 0.0f;
    if(_S1155)
    {
        float _S1156 = dispersedIor(material_21.ior, material_21.dispersion, wavelength_9);
        (&refractive_0)->ior = _S1156;
    }
    float2  _S1157 = vertexEta(refractive_0, n_dot_v_1);
    return _S1157;
}

__device__ bool neeDecision(BSDFMaterial material_22, float n_dot_v_2, float eta_i_6, float eta_o_5)
{
    float _S1158 = fresnel((F32_abs((n_dot_v_2))), eta_i_6, eta_o_5);
    float3  _S1159 = mix_0(make_float3 (_S1158), material_22.albedo, material_22.metallic);
    float _S1160 = rgb_to_greyscale(_S1159);
    float _S1161 = (F32_max(((1.0f - _S1160) * (1.0f - material_22.metallic) * (1.0f - material_22.transmission)), (0.0f)));
    bool _S1162 = _S1161 > 0.03999999910593033f;
    bool _S1163;
    if(_S1162)
    {
        _S1163 = true;
    }
    else
    {
        _S1163 = (material_22.roughness) > 0.10000000149011612f;
    }
    return _S1163;
}

__device__ bool closuresNEE(uint offset_3, uint count_4, float wavelength_10, float n_dot_v_3, float eta_i_7, float eta_o_6)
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
            BSDFMaterial _S1164 = (fkClosureMaterial((offset_3), (k_6)));
            BSDFMaterial _S1165 = pathMaterial(_S1164, wavelength_10);
            bool _S1166 = neeDecision(_S1165, n_dot_v_3, eta_i_7, eta_o_6);
            nee_0 = _S1166;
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
    MediumSides _S1167;
    (&_S1167)->behind = *behind_1;
    (&_S1167)->front = *front_0;
    (&_S1167)->fillings = fillings_1;
    (&_S1167)->face = face_1;
    return _S1167;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_7, FKMedium * medium_0, uint filling_0, float3  dir_15, FKMedium * outside_0)
{
    float3  _S1168 = surface_7->geometry_n;
    MediumSides _S1169 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_7->geometry_n);
    MediumSides sides_0 = _S1169;
    bool _S1170 = surface_7->encloses;
    if(_S1170)
    {
        (&sides_0)->behind = surface_7->volume;
        *&((&(&sides_0)->fillings)->x) = surface_7->fills;
        bool _S1171 = (dot_0(dir_15, _S1168)) > 0.0f;
        if(_S1171)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_8, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_16, uint depth_4, uint lobe_3, float length_3, float width_2, FKHit * own_1, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1172 = surface_8->geometry_n;
    ShadowContext _S1173 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_8->geometry_n, depth_4, lobe_3, true, length_3, width_2, own_1, fiber_1);
    bool _S1174 = surface_8->encloses;
    ShadowContext context_4;
    if(_S1174)
    {
        FKSurface faced_1 = *surface_8;
        float3  _S1175 = - _S1172;
        float3  _S1176 = _slang_select(turned_0, _S1175,_S1172);
        (&faced_1)->geometry_n = _S1176;
        FKMedium _S1177 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1178 = faced_1;
        FKMedium _S1179 = _S1177;
        MediumSides _S1180 = mediumSides_0(&_S1178, &_S1179, filling_1, dir_16, outside_1);
        ShadowContext _S1181 = ShadowContext_x24init_0(_S1180.behind.extinction, _S1180.front.extinction, _S1180.fillings, _S1172, depth_4, lobe_3, true, length_3, width_2, own_1, fiber_1);
        if(turned_0)
        {
            uint2  _S1182 = _S1180.fillings;
            ShadowContext _S1183 = ShadowContext_x24init_0(_S1180.front.extinction, _S1180.behind.extinction, uint2 {_S1182.y, _S1182.x}, _S1172, depth_4, lobe_3, true, length_3, width_2, own_1, fiber_1);
            context_4 = _S1183;
        }
        else
        {
            context_4 = _S1181;
        }
    }
    else
    {
        context_4 = _S1173;
    }
    return context_4;
}

__device__ __noinline__ float3  closuresBSDF(float3  in_dir_8, float3  out_dir_2, float3  n_12, uint offset_4, uint count_5, float wavelength_11, float eta_i_8, float eta_o_7, bool refracted_6, uint random_state_11, float * density_6)
{
    float3  _S1184;
    uint i_20;
    FixedArray<float3 , 6>  terms_4;
    FixedArray<float, 6>  pdfs_5;
    for(;;)
    {
        float3  _S1185 = make_float3 (0.0f);
        _S1184 = _S1185;
        FixedArray<float3 , 6>  _S1186 = { { _S1185, _S1185, _S1185, _S1185, _S1185, _S1185 } };
        terms_4[int(0)] = _S1185;
        terms_4[int(1)] = _S1185;
        terms_4[int(2)] = _S1185;
        terms_4[int(3)] = _S1185;
        terms_4[int(4)] = _S1185;
        terms_4[int(5)] = _S1185;
        FixedArray<float, 6>  _S1187 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S1188 = (fkClosureWeight((offset_4), (k_8)));
            float total_3 = total_2 + _S1188;
            uint k_9 = k_8 + 1U;
            k_8 = k_9;
            total_2 = total_3;
        }
        bool _S1189 = !(total_2 > 0.0f);
        if(_S1189)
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
            BSDFMaterial _S1190 = (fkClosureMaterial((offset_4), (k_8)));
            BSDFMaterial _S1191 = pathMaterial(_S1190, wavelength_11);
            Facets _S1192 = drawFacets(in_dir_8, n_12, _S1191, random_state_11);
            FixedArray<float3 , 6>  throughputs_2;
            FixedArray<float, 6>  lp_1;
            BSDF(in_dir_8, out_dir_2, n_12, _S1191, eta_i_8, eta_o_7, refracted_6, _S1192, &throughputs_2, &lp_1);
            float _S1193 = (fkClosureWeight((offset_4), (k_8)));
            i_20 = 0U;
            for(;;)
            {
                if(i_20 < 6U)
                {
                }
                else
                {
                    break;
                }
                bool _S1194 = (lp_1[i_20]) > 0.0f;
                if(_S1194)
                {
                    float3  _S1195 = terms_4[i_20] + make_float3 (_S1193) * throughputs_2[i_20] * make_float3 (lp_1[i_20]);
                    terms_4[i_20] = _S1195;
                    float _S1196 = _S1193 / total_2 * lp_1[i_20];
                    float _S1197 = pdfs_5[i_20] + _S1196;
                    pdfs_5[i_20] = _S1197;
                    float _S1198 = *density_6 + _S1196;
                    *density_6 = _S1198;
                }
                else
                {
                }
                uint i_21 = i_20 + 1U;
                i_20 = i_21;
            }
            uint k_10 = k_8 + 1U;
            k_8 = k_10;
        }
        break;
    }
    i_20 = 0U;
    float3  f_9 = _S1184;
    for(;;)
    {
        if(i_20 < 6U)
        {
        }
        else
        {
            break;
        }
        float3  f_10 = f_9 + terms_4[i_20];
        uint i_22 = i_20 + 1U;
        i_20 = i_22;
        f_9 = f_10;
    }
    return f_9;
}

static __device__ float3  closuresLight_0(float3  in_dir_9, TreeSample * light_2, FKSurface * surface_9, float wavelength_12, float2  eta_3, bool competing_4)
{
    float3  _S1199 = light_2->dir;
    bool _S1200 = (dot_0(surface_9->geometry_n, - in_dir_9) * dot_0(surface_9->geometry_n, light_2->dir)) <= 0.0f;
    float density_7;
    float3  _S1201 = closuresBSDF(in_dir_9, _S1199, surface_9->smooth_n, surface_9->closure_offset, surface_9->closure_count, wavelength_12, eta_3.x, eta_3.y, _S1200, surface_9->random_state, &density_7);
    bool _S1202;
    if(competing_4)
    {
        _S1202 = (light_2->density) != 0.0f;
    }
    else
    {
        _S1202 = false;
    }
    float3  _S1203 = _S1201 * light_2->radiance;
    float _S1204 = light_2->density * light_2->density;
    float _S1205 = _S1204 / (_S1204 + density_7 * density_7);
    float _S1206 = _slang_select(_S1202, _S1205,1.0f);
    return _S1203 * make_float3 (_S1206);
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_10, TreeSample * light_3, float3  smooth_n_6, float3  geometry_n_4, BSDFMaterial * material_23, float eta_i_9, float eta_o_8, bool competing_5, Facets * facets_3)
{
    float3  _S1207 = light_3->dir;
    bool _S1208 = (dot_0(geometry_n_4, - in_dir_10) * dot_0(geometry_n_4, light_3->dir)) <= 0.0f;
    FixedArray<float3 , 6>  throughputs_3;
    FixedArray<float, 6>  pdfs_6;
    BSDF(in_dir_10, _S1207, smooth_n_6, *material_23, eta_i_9, eta_o_8, _S1208, *facets_3, &throughputs_3, &pdfs_6);
    bool _S1209;
    if(competing_5)
    {
        _S1209 = (light_3->density) != 0.0f;
    }
    else
    {
        _S1209 = false;
    }
    float3  _S1210 = make_float3 (0.0f);
    uint i_23 = 0U;
    float3  f_11 = _S1210;
    for(;;)
    {
        if(i_23 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1211 = (pdfs_6[i_23]) > 0.0f;
        if(_S1211)
        {
            float3  f_12;
            if(_S1209)
            {
                float _S1212 = light_3->density;
                float _S1213 = pdfs_6[i_23] / light_3->density;
                float3  f_13 = f_11 + throughputs_3[i_23] * make_float3 (pdfs_6[i_23]) / make_float3 (_S1212 * (1.0f + _S1213 * _S1213));
                f_12 = f_13;
            }
            else
            {
                float3  f_14 = f_11 + throughputs_3[i_23] * make_float3 (pdfs_6[i_23]);
                f_12 = f_14;
            }
            f_11 = f_12;
        }
        uint i_24 = i_23 + 1U;
        i_23 = i_24;
    }
    float3  _S1214 = f_11 * light_3->radiance;
    float3  _S1215 = _S1214 * make_float3 (light_3->density);
    float3  _S1216 = _slang_select(_S1209, _S1215,_S1214);
    return _S1216;
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_2, uint random_state_12, bool refracted_7, uint lobe_4, float pdf_6)
{
    SampleBSDF _S1217;
    (&_S1217)->unit_direction = unit_direction_1;
    (&_S1217)->throughput = throughput_2;
    (&_S1217)->random_state = random_state_12;
    (&_S1217)->refracted = refracted_7;
    (&_S1217)->lobe = lobe_4;
    (&_S1217)->pdf = pdf_6;
    return _S1217;
}

struct ClosurePick_0
{
    BSDFMaterial material_24;
    Facets facets_4;
    float total_4;
};

static __device__ ClosurePick_0 ClosurePick_x24init_0(BSDFMaterial * material_25, Facets * facets_5, float total_5)
{
    ClosurePick_0 _S1218;
    (&_S1218)->material_24 = *material_25;
    (&_S1218)->facets_4 = *facets_5;
    (&_S1218)->total_4 = total_5;
    return _S1218;
}

static __device__ __noinline__ ClosurePick_0 closuresPick_0(float3  in_dir_11, float3  smooth_n_7, uint offset_5, uint count_6, float wavelength_13, uint random_state_13)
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
        float _S1219 = (fkClosureWeight((offset_5), (k_11)));
        float total_7 = total_6 + _S1219;
        uint k_12 = k_11 + 1U;
        k_11 = k_12;
        total_6 = total_7;
    }
    float3  _S1220 = make_float3 (0.0f);
    float3  _S1221 = make_float3 (1.0f);
    Facets _S1222 = Facets_x24init_0(_S1220, _S1220);
    BSDFMaterial _S1223 = Material_x24init_0(_S1220, _S1220, 0.0f, 0.0f, 0.0f, 0.0f, _S1220, _S1221, 1.0f, _S1220, _S1220, 0.5f, 0.0f, 0.0f, _S1220, 0.0f, _S1220, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1221, _S1220);
    Facets _S1224 = _S1222;
    ClosurePick_0 _S1225 = ClosurePick_x24init_0(&_S1223, &_S1224, 0.0f);
    ClosurePick_0 picked_0 = _S1225;
    (&picked_0)->total_4 = total_6;
    bool _S1226 = !(total_6 > 0.0f);
    if(_S1226)
    {
        return picked_0;
    }
    Random _S1227 = draw(random_state_13, 2147483650U);
    float _S1228 = _S1227.value * total_6;
    uint pick_2 = 0U;
    float u_3 = _S1228;
    for(;;)
    {
        uint _S1229 = pick_2 + 1U;
        if(_S1229 < count_6)
        {
        }
        else
        {
            break;
        }
        float _S1230 = (fkClosureWeight((offset_5), (pick_2)));
        bool _S1231 = !(u_3 >= _S1230);
        if(_S1231)
        {
            break;
        }
        float u_4 = u_3 - _S1230;
        pick_2 = _S1229;
        u_3 = u_4;
    }
    BSDFMaterial _S1232 = (fkClosureMaterial((offset_5), (pick_2)));
    BSDFMaterial _S1233 = pathMaterial(_S1232, wavelength_13);
    (&picked_0)->material_24 = _S1233;
    Facets _S1234 = drawFacets(in_dir_11, smooth_n_7, (&picked_0)->material_24, random_state_13);
    (&picked_0)->facets_4 = _S1234;
    return picked_0;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_10, float3  n_i_11, float n_i_dot_v_3, BSDFMaterial material_26, Weights w_15, uint random_state_14)
{
    float2  _S1235 = drawPair(random_state_14, 3U);
    float _S1236 = _S1235.x;
    float _S1237 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1236 * _S1236))))));
    float _S1238 = 6.28318548202514648f * _S1235.y;
    float3  _S1239 = tangentToWorld(make_float3 (_S1237 * (F32_cos((_S1238))), _S1236, _S1237 * (F32_sin((_S1238)))), n_i_11);
    float3  _S1240 = _S1239 + v_10;
    float3  _S1241 = ((((_S1240)) * make_float3(rnorm3df(((_S1240)).x, ((_S1240)).y, ((_S1240)).z))));
    float3  _S1242 = sheenVelvetBSDF(_S1239, v_10, _S1241, n_i_11, material_26, w_15);
    float _S1243 = sheenVelvetPDF(_S1236, n_i_dot_v_3, w_15);
    return SampleBSDF_x24init_0(_S1239, _S1242, random_state_14, false, 4U, _S1243);
}

__device__ __forceinline__ SampleBSDF coatSample(float3  in_dir_12, float3  v_11, float3  coat_h_4, CoatFrame coat_frame_5, Weights w_16, uint random_state_15)
{
    float3  _S1244 = reflect_0(in_dir_12, coat_h_4);
    float3  _S1245 = ((((_S1244)) * make_float3(rnorm3df(((_S1244)).x, ((_S1244)).y, ((_S1244)).z))));
    float3  _S1246 = coatBSDF(w_16);
    float _S1247 = coatPDF(v_11, coat_h_4, coat_frame_5, w_16);
    return SampleBSDF_x24init_0(_S1245, _S1246, random_state_15, false, 5U, _S1247);
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1248 = (F32_sqrt((random_1_0)));
    float _S1249 = 6.28318548202514648f * random_2_0;
    float _S1250 = _S1248 * (F32_cos((_S1249)));
    float _S1251 = _S1248 * (F32_sin((_S1249)));
    float _S1252 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1250 * _S1250 - _S1251 * _S1251))))));
    return make_float3 (_S1250, _S1252, _S1251);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_5, float3  n_i_12, float n_i_dot_v_4, BSDFMaterial material_27, Weights w_17, uint random_state_16)
{
    float2  _S1253 = drawPair(random_state_16, 3U);
    float3  _S1254 = sampleCosWeightedHemisphere(_S1253.x, _S1253.y);
    bool _S1255 = u_5 < (w_17.p_diffuse * w_17.translucent_share);
    float _S1256 = _S1254.y;
    float _S1257 = - _S1256;
    float _S1258 = _slang_select(_S1255, _S1257,_S1256);
    float3  _S1259 = tangentToWorld(make_float3 (_S1254.x, _S1258, _S1254.z), n_i_12);
    float3  _S1260 = diffuseBSDF(_S1259, n_i_12, material_27, w_17);
    float _S1261 = diffusePDF(_S1258, n_i_dot_v_4, material_27, w_17);
    return SampleBSDF_x24init_0(_S1259, _S1260, random_state_16, _S1255, 0U, _S1261);
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_13, ToonProfile profile_3, Weights w_18, uint random_state_17)
{
    float2  _S1262 = drawPair(random_state_17, 3U);
    float _S1263 = _S1262.x * profile_3.norm / 6.28318548202514648f;
    float core_0;
    if(profile_3.glossy)
    {
        float _S1264 = (F32_acos((clamp_0(1.0f - _S1263, -1.0f, 1.0f))));
        core_0 = _S1264;
    }
    else
    {
        float _S1265 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1263)))), (1.0f))))));
        core_0 = _S1265;
    }
    float _S1266 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1267 = core_0 < (profile_3.a);
    float _S1268 = _slang_select(_S1267, core_0,_S1266);
    float t_3 = _S1268;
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
        float _S1269 = toonP(t_3, profile_3.a, profile_3.s);
        float _S1270 = _S1269 * (F32_sin((t_3)));
        float _S1271 = (F32_cos((t_3)));
        float _S1272 = _slang_select(profile_3.glossy, 1.0f,_S1271);
        float _S1273 = _S1270 * _S1272;
        float _S1274 = toonIntegral(t_3, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1275 = (_S1274 - _S1263) / _S1273;
        bool _S1276 = _S1273 > 0.0f;
        float _S1277 = _slang_select(_S1276, _S1275,0.0f);
        float _S1278 = clamp_0(t_3 - _S1277, 0.0f, profile_3.b);
        int k_14 = k_13 + int(1);
        t_3 = _S1278;
        k_13 = k_14;
    }
    float _S1279 = 6.28318548202514648f * _S1262.y;
    float _S1280 = (F32_sin((t_3)));
    float3  _S1281 = tangentToWorld(make_float3 (_S1280 * (F32_cos((_S1279))), (F32_cos((t_3))), _S1280 * (F32_sin((_S1279)))), profile_3.axis);
    float3  _S1282 = toonBSDF(_S1281, n_i_13, profile_3, w_18);
    bool _S1283 = (dot_0(n_i_13, _S1281)) < 0.0f;
    float _S1284 = toonPDF(_S1281, n_i_13, profile_3, w_18);
    return SampleBSDF_x24init_0(_S1281, _S1282, random_state_17, _S1283, 6U, _S1284);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_2, float3  n_i_14, float alpha_7, AnisotropicFrame frame_5, BSDFMaterial material_28, Weights w_19, float pdf_h_2, float eta_i_10, float eta_o_9, uint random_state_18)
{
    float _S1285 = maskingG1(w_19.refracted, n_i_14, -1.0f, alpha_7, frame_5);
    float3  _S1286 = refractBSDF(_S1285, material_28, w_19);
    float _S1287 = refractPDF(dot_0(w_19.refracted, ggx_n_2), pdf_h_2, w_19, eta_i_10, eta_o_9);
    return SampleBSDF_x24init_0(w_19.refracted, _S1286, random_state_18, true, 1U, _S1287);
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_13, float3  ggx_n_3, float3  n_i_15, float alpha_8, AnisotropicFrame frame_6, Weights w_20, float pdf_h_3, uint random_state_19)
{
    float3  _S1288 = reflect_0(in_dir_13, ggx_n_3);
    float3  _S1289 = ((((_S1288)) * make_float3(rnorm3df(((_S1288)).x, ((_S1288)).y, ((_S1288)).z))));
    float _S1290 = maskingG1(_S1289, n_i_15, 1.0f, alpha_8, frame_6);
    float3  _S1291 = reflectBSDF(_S1290, w_20);
    float _S1292 = reflectPDF(pdf_h_3, w_20);
    return SampleBSDF_x24init_0(_S1289, _S1291, random_state_19, false, 2U, _S1292);
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_14, float3  n_13, BSDFMaterial material_29, float eta_i_11, float eta_o_10, Facets facets_6, uint random_init_0, float2  screen_space_0)
{
    float3  _S1293 = negate_0(in_dir_14);
    float _S1294 = dot_0(n_13, _S1293);
    float _S1295 = sign_0(_S1294);
    float3  n_i_16 = n_13 * make_float3 (_S1295);
    float _S1296 = (F32_abs((_S1294)));
    float _S1297 = material_29.roughness;
    float _S1298 = _S1297 * _S1297;
    AnisotropicFrame _S1299 = anisotropicFrame(material_29, n_i_16);
    SheenProfile _S1300 = sheenProfile(_S1293, n_i_16, material_29);
    CoatFrame _S1301 = coatFrame(material_29, n_i_16);
    float3  _S1302 = coatSeries(_S1301, material_29);
    Weights _S1303 = lobeWeights(in_dir_14, _S1293, n_i_16, facets_6.h, facets_6.coat_h, facets_6.h, facets_6.coat_h, _S1299, _S1300, _S1301, _S1302, material_29, eta_i_11, eta_o_10);
    Random _S1304 = draw(random_init_0, 2U);
    bool _S1305 = (_S1304.value) < (_S1303.p_sheen_velvet);
    if(_S1305)
    {
        SampleBSDF _S1306 = sheenVelvetSample(_S1293, n_i_16, _S1296, material_29, _S1303, _S1304.state);
        return _S1306;
    }
    float _S1307 = _S1304.value - _S1303.p_sheen_velvet;
    bool _S1308 = _S1307 < (_S1303.p_coat);
    if(_S1308)
    {
        SampleBSDF _S1309 = coatSample(in_dir_14, _S1293, facets_6.coat_h, _S1301, _S1303, _S1304.state);
        return _S1309;
    }
    float _S1310 = _S1307 - _S1303.p_coat;
    bool _S1311 = _S1310 < (_S1303.p_diffuse);
    if(_S1311)
    {
        SampleBSDF _S1312 = diffuseSample(_S1310, n_i_16, _S1296, material_29, _S1303, _S1304.state);
        return _S1312;
    }
    bool _S1313 = _S1310 < (_S1303.p_diffuse + _S1303.p_toon);
    if(_S1313)
    {
        ToonProfile _S1314 = toonProfile(_S1293, n_i_16, material_29);
        SampleBSDF _S1315 = toonSample(n_i_16, _S1314, _S1303, _S1304.state);
        return _S1315;
    }
    float _S1316 = vndfPDF(_S1293, facets_6.h, n_i_16, _S1296, _S1298, _S1299, _S1303.v_dot_h);
    bool _S1317 = (_S1310 - _S1303.p_toon) < (_S1303.p_diffuse + _S1303.p_refract);
    if(_S1317)
    {
        SampleBSDF _S1318 = refractSample(facets_6.h, n_i_16, _S1298, _S1299, material_29, _S1303, _S1316, eta_i_11, eta_o_10, _S1304.state);
        return _S1318;
    }
    SampleBSDF _S1319 = reflectSample(in_dir_14, facets_6.h, n_i_16, _S1298, _S1299, _S1303, _S1316, _S1304.state);
    return _S1319;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_15, float3  out_dir_3, float3  n_14, float eta_i_12, float eta_o_11)
{
    float3  _S1320 = negate_0(in_dir_15);
    float3  _S1321 = negate_0(make_float3 (eta_i_12) * _S1320 + make_float3 (eta_o_11) * out_dir_3);
    float3  _S1322 = ((((_S1321)) * make_float3(rnorm3df(((_S1321)).x, ((_S1321)).y, ((_S1321)).z))));
    float _S1323 = sign_0(dot_0(n_14, _S1320));
    float _S1324 = sign_0(dot_0(_S1321, n_14 * make_float3 (_S1323)));
    return _S1322 * make_float3 (_S1324);
}

static __device__ __noinline__ float closuresDensity_0(float3  in_dir_16, float3  out_dir_4, float3  n_15, uint offset_6, uint count_7, float wavelength_14, float eta_i_13, float eta_o_12, bool refracted_8, uint random_state_20)
{
    float density_8;
    FixedArray<float3 , 6>  terms_5;
    FixedArray<float, 6>  pdfs_7;
    for(;;)
    {
        float3  _S1325 = make_float3 (0.0f);
        FixedArray<float3 , 6>  _S1326 = { { _S1325, _S1325, _S1325, _S1325, _S1325, _S1325 } };
        terms_5[int(0)] = _S1325;
        terms_5[int(1)] = _S1325;
        terms_5[int(2)] = _S1325;
        terms_5[int(3)] = _S1325;
        terms_5[int(4)] = _S1325;
        terms_5[int(5)] = _S1325;
        FixedArray<float, 6>  _S1327 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S1328 = (fkClosureWeight((offset_6), (k_15)));
            float total_9 = total_8 + _S1328;
            uint k_16 = k_15 + 1U;
            k_15 = k_16;
            total_8 = total_9;
        }
        bool _S1329 = !(total_8 > 0.0f);
        if(_S1329)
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
            BSDFMaterial _S1330 = (fkClosureMaterial((offset_6), (k_15)));
            BSDFMaterial _S1331 = pathMaterial(_S1330, wavelength_14);
            Facets _S1332 = drawFacets(in_dir_16, n_15, _S1331, random_state_20);
            FixedArray<float3 , 6>  throughputs_4;
            FixedArray<float, 6>  lp_2;
            BSDF(in_dir_16, out_dir_4, n_15, _S1331, eta_i_13, eta_o_12, refracted_8, _S1332, &throughputs_4, &lp_2);
            float _S1333 = (fkClosureWeight((offset_6), (k_15)));
            uint i_25 = 0U;
            density_8 = density_9;
            for(;;)
            {
                if(i_25 < 6U)
                {
                }
                else
                {
                    break;
                }
                bool _S1334 = (lp_2[i_25]) > 0.0f;
                if(_S1334)
                {
                    float3  _S1335 = terms_5[i_25] + make_float3 (_S1333) * throughputs_4[i_25] * make_float3 (lp_2[i_25]);
                    terms_5[i_25] = _S1335;
                    float _S1336 = _S1333 / total_8 * lp_2[i_25];
                    float _S1337 = pdfs_7[i_25] + _S1336;
                    pdfs_7[i_25] = _S1337;
                    float density_10 = density_8 + _S1336;
                    density_8 = density_10;
                }
                else
                {
                }
                uint i_26 = i_25 + 1U;
                i_25 = i_26;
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

static __device__ bool boundsVolume_0(FKSurface * surface_10)
{
    return surface_10->encloses;
}

static __device__ float distance_3(float3  x_19, float3  y_5)
{
    return length_0(x_19 - y_5);
}

static __device__ Shift walkPaths_0(Domain * first_3, Reservoir * first_r_0, bool replay_1, float scale_5, Selection * sel_4)
{
    bool collides_0;
    bool viewed_0;
    bool passed_0;
    bool turned_1;
    bool is_inside_5;
    bool passes_0;
    bool passed_1;
    uint b_5;
    uint layer_1;
    float3  spectral_weight_1;
    float3  throughput_3;
    float3  chain_throughput_1;
    float density_11;
    float spread_1;
    float width_3;
    float sky_pdf_1;
    float wavelength_15;
    float threshold_0;
    int _S1338;
    Shift ended_0;
    float density_12;
    float spread_2;
    float width_4;
    float sky_pdf_2;
    uint b_6;
    float spread_3;
    float width_5;
    Domain dom_4 = *first_3;
    Reservoir r_7 = *first_r_0;
    float3  _S1339 = make_float3 (0.0f);
    Shift _S1340 = Shift_x24init_0(_S1339, 0.0f);
    uint _S1341 = extractBits_0((&r_7)->path, 0U, 5U);
    uint _S1342 = extractBits_0((&r_7)->path, 5U, 5U);
    uint _S1343 = extractBits_0((&r_7)->path, 10U, 2U);
    uint _S1344 = extractBits_0((&r_7)->path, 12U, 3U);
    bool path_done_0;
    if(replay_1)
    {
        uint _S1345 = (fcptMaxBounces());
        bool _S1346 = _S1344 == 1U;
        if(_S1346)
        {
            path_done_0 = true;
        }
        else
        {
            path_done_0 = _S1344 == 2U;
        }
        uint _S1347 = _slang_select(path_done_0, 1U,0U);
        path_done_0 = _S1341 > (_S1345 + _S1347);
    }
    else
    {
        path_done_0 = false;
    }
    if(path_done_0)
    {
        return _S1340;
    }
    uint _S1348 = _S1342 - 1U;
    bool _S1349 = _S1344 == 3U;
    uint _S1350 = _slang_select(_S1349, 1U,0U);
    uint _S1351 = _S1341 + _S1350;
    bool _S1352 = _S1343 == 0U;
    uint _S1353 = _slang_select(_S1352, _S1351,_S1348);
    FKHit _S1354 = (fcptReservoirHit((r_7)));
    FKRay ray_3;
    FKHit hit_3;
    float3  scatter_in_0;
    float3  weight_2;
    float3  glowed_0;
    float3  extinction_in_0;
    float g_in_0;
    uint filling_2;
    NEEVertex nee_vertex_1;
    Vertex prev_1;
    Reservoir chain_1;
    Domain _S1355 = dom_4;
    Reservoir _S1356 = r_7;
    float3  _S1357 = _S1355.x1 - _S1355.x0;
    float3  _S1358 = ((((_S1357)) * make_float3(rnorm3df(((_S1357)).x, ((_S1357)).y, ((_S1357)).z))));
    FKRay _S1359 = Ray_x24init_0(_S1355.x1, _S1358);
    ray_3 = _S1359;
    hit_3 = _S1355.hit;
    scatter_in_0 = _S1339;
    float3  _S1360 = make_float3 (1.0f);
    weight_2 = _S1360;
    glowed_0 = _S1339;
    extinction_in_0 = _S1339;
    g_in_0 = 0.0f;
    filling_2 = 4294967295U;
    float width_6 = _S1355.width + _S1355.spread * length_0(_S1357);
    NEEVertex _S1361 = NEEVertex_x24init_0(true, 0.0f, _S1339, _S1339, _S1339);
    nee_vertex_1 = _S1361;
    Vertex _S1362 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    prev_1 = _S1362;
    Reservoir _S1363 = (Reservoir{});
    chain_1 = _S1363;
    (&chain_1)->seed = _S1356.seed;
    uint _S1364 = extractBits_0(_S1356.path, 24U, 8U);
    uint strata_1 = insertBits_0(0U, _S1364, 24U, 8U);
    (&chain_1)->path = strata_1;
    (&ray_3)->origin = (&dom_4)->x0;
    float _S1365 = length_0((&dom_4)->x1 - (&dom_4)->x0);
    (&hit_3)->distance = _S1365;
    FKMedium _S1366 = (fcptCameraMedium(((&ray_3)->unit_direction), ((&hit_3)->distance), (&filling_2)));
    uint _S1367 = filling_2;
    bool _S1368 = (fcptVaryingUsed());
    uint _S1369 = _slang_select(_S1368, _S1367,4294967295U);
    filling_2 = _S1369;
    scatter_in_0 = _S1366.scatter;
    extinction_in_0 = _S1366.extinction;
    g_in_0 = _S1366.g;
    Domain _S1370 = dom_4;
    Reservoir _S1371 = r_7;
    Reservoir _S1372 = chain_1;
    uint _S1373 = filling_2;
    for(;;)
    {
        bool _S1374 = (fcptVaryingUsed());
        if(_S1374)
        {
            path_done_0 = _S1373 != 4294967295U;
        }
        else
        {
            path_done_0 = false;
        }
        if(path_done_0)
        {
            float _S1375 = (fcptMajorant((_S1373)));
            bool _S1376 = _S1375 > 0.0f;
            collides_0 = _S1376;
        }
        else
        {
            bool _S1377 = any_0(scatter_in_0 > make_float3 (0.0f));
            collides_0 = _S1377;
        }
        if(replay_1)
        {
            viewed_0 = 4294967295U == _S1353;
        }
        else
        {
            viewed_0 = false;
        }
        if(viewed_0)
        {
            viewed_0 = _S1343 == 1U;
        }
        else
        {
            viewed_0 = false;
        }
        if(viewed_0)
        {
            viewed_0 = collides_0;
        }
        else
        {
            viewed_0 = false;
        }
        if(viewed_0)
        {
            ended_0 = _S1340;
            sky_pdf_1 = 0.0f;
            spread_1 = _S1355.spread;
            width_3 = _S1370.width;
            density_11 = 1.0f;
            throughput_3 = _S1360;
            b_5 = 4294967295U;
            path_done_0 = true;
            break;
        }
        bool _S1378 = (&prev_1)->rough;
        if(_S1378)
        {
            viewed_0 = !collides_0;
        }
        else
        {
            viewed_0 = false;
        }
        (&prev_1)->rough = viewed_0;
        uint _S1379 = stream(_S1371.seed, 384U);
        uint tracking_0 = _S1379;
        weight_2 = _S1360;
        glowed_0 = _S1339;
        b_5 = 4294967295U;
        spectral_weight_1 = _S1360;
        density_11 = 1.0f;
        spread_1 = _S1355.spread;
        width_3 = _S1370.width;
        sky_pdf_1 = 0.0f;
        for(;;)
        {
            if(((&hit_3)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S1338 = int(1);
                break;
            }
            float _S1380 = (&hit_3)->distance;
            if(path_done_0)
            {
                float3  _S1381 = (&ray_3)->origin;
                float3  _S1382 = (&ray_3)->unit_direction;
                float _S1383 = (&hit_3)->distance;
                bool _S1384 = b_5 == 4294967295U;
                uint _S1385 = _slang_select(_S1384, 0U,b_5);
                uint _S1386 = (&prev_1)->lobe;
                uint _S1387 = _slang_select(_S1384, 3U,_S1386);
                float _S1388 = (fcptTrackMedium((_S1373), (_S1381), (_S1382), (_S1383), (&tracking_0), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1385), (_S1387), (_S1384)));
                wavelength_15 = _S1388;
            }
            else
            {
                if(collides_0)
                {
                    uint _S1389 = noiseAddress(_S1371.seed, b_5);
                    Random _S1390 = draw(_S1389, 10U);
                    float _S1391 = 3.0f * _S1390.value;
                    uint _S1392 = (U32_min((uint(_S1391)), (2U)));
                    float _S1393 = - (F32_log((1.0f - (_S1391 - float(_S1392))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S1392);
                    wavelength_15 = _S1393;
                }
                else
                {
                    wavelength_15 = _S1380;
                }
            }
            bool _S1394 = !(wavelength_15 < ((&hit_3)->distance));
            if(_S1394)
            {
                _S1338 = int(1);
                break;
            }
            fcptScattered((scatter_in_0), (extinction_in_0));
            if(path_done_0)
            {
                viewed_0 = !replay_1;
            }
            else
            {
                viewed_0 = false;
            }
            if(viewed_0)
            {
                uint _S1395 = b_5 + 1U;
                uint _S1396 = (fcptMaxBounces());
                passed_0 = _S1395 <= _S1396;
            }
            else
            {
                passed_0 = false;
            }
            if(passed_0)
            {
                float3  _S1397 = pathColor(spectral_weight_1 * glowed_0, _S1360, 0.0f);
                float3  _S1398 = _S1397 / make_float3 (density_11);
                float3  _S1399 = sel_4->glow + _S1398;
                sel_4->glow = _S1399;
            }
            else
            {
            }
            glowed_0 = _S1339;
            uint b_7 = b_5 + 1U;
            uint _S1400 = (fcptMaxBounces());
            bool _S1401 = b_7 > _S1400;
            if(_S1401)
            {
                _S1338 = int(0);
                ended_0 = _S1340;
                wavelength_15 = spread_1;
                threshold_0 = width_3;
                throughput_3 = spectral_weight_1;
                layer_1 = b_7;
                break;
            }
            float3  _S1402 = (&ray_3)->origin + make_float3 (wavelength_15) * (&ray_3)->unit_direction;
            (&ray_3)->origin = _S1402;
            bool _S1403 = !path_done_0;
            if(_S1403)
            {
                float3  _S1404 = flightWeight_0(scatter_in_0, extinction_in_0, wavelength_15, true);
                float3  _S1405 = spectral_weight_1 * _S1404;
                throughput_3 = _S1405;
            }
            else
            {
                float3  _S1406 = spectral_weight_1 * weight_2;
                throughput_3 = _S1406;
            }
            uint _S1407 = stream(_S1371.seed, b_7 + 320U);
            tracking_0 = _S1407;
            weight_2 = _S1360;
            float width_7 = width_3 + spread_1 * wavelength_15;
            float _S1408 = spread_1 + 3.14159274101257324f;
            bool _S1409 = !replay_1;
            if(_S1409)
            {
                turned_1 = true;
            }
            else
            {
                bool _S1410 = b_7 == _S1353;
                if(_S1410)
                {
                    turned_1 = _S1403;
                }
                else
                {
                    turned_1 = false;
                }
            }
            if(turned_1)
            {
                float3  _S1411 = (&ray_3)->origin;
                float3  _S1412 = (&ray_3)->unit_direction;
                float3  _S1413 = (&ray_3)->unit_direction;
                uint _S1414 = noiseAddress(_S1371.seed, b_7);
                float3  _S1415 = extinction_in_0;
                float3  _S1416 = extinction_in_0;
                uint2  _S1417 = make_uint2 (_S1373);
                float3  _S1418 = (&ray_3)->unit_direction;
                uint _S1419 = arrivalLobe_0(b_7, (&prev_1)->lobe);
                FKHit _S1420 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1421 = _S1420;
                ShadowContext _S1422 = ShadowContext_x24init_0(_S1415, _S1416, _S1417, _S1418, b_7, _S1419, false, wavelength_15, width_7, &_S1421, false);
                ShadowContext _S1423 = _S1422;
                TreeSample _S1424 = sampleLightTree_0(_S1411, _S1412, _S1413, 0.0f, true, _S1414, &_S1423);
                float _S1425 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S1424.dir));
                uint _S1426 = (fcptMaxBounces());
                bool _S1427 = b_7 < _S1426;
                if(_S1427)
                {
                    is_inside_5 = (_S1424.density) > 0.0f;
                }
                else
                {
                    is_inside_5 = false;
                }
                float _S1428 = _slang_select(is_inside_5, _S1425,0.0f);
                float3  _S1429 = throughput_3 * _S1424.radiance;
                float _S1430 = powerHeuristic(_S1424.density, _S1428);
                float3  _S1431 = pathColor(_S1429 * make_float3 (_S1425 * _S1430), _S1360, 0.0f);
                chain_throughput_1 = _S1431;
            }
            else
            {
                chain_throughput_1 = _S1339;
            }
            if(replay_1)
            {
                is_inside_5 = b_7 == _S1353;
            }
            else
            {
                is_inside_5 = false;
            }
            if(is_inside_5)
            {
                bool _S1432 = _S1343 == 2U;
                if(_S1432)
                {
                    float _S1433 = resamplingTarget(chain_throughput_1);
                    path_done_0 = _S1433 > 0.0f;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    Shift _S1434 = Shift_x24init_0(chain_throughput_1, 1.0f);
                    _S1338 = int(0);
                    ended_0 = _S1434;
                    wavelength_15 = _S1408;
                    threshold_0 = width_7;
                    layer_1 = b_7;
                    break;
                }
                _S1338 = int(0);
                ended_0 = _S1340;
                wavelength_15 = _S1408;
                threshold_0 = width_7;
                layer_1 = b_7;
                break;
            }
            if(replay_1)
            {
                uint _S1435 = (fcptMaxBounces());
                passes_0 = b_7 >= _S1435;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                _S1338 = int(0);
                ended_0 = _S1340;
                wavelength_15 = _S1408;
                threshold_0 = width_7;
                layer_1 = b_7;
                break;
            }
            if(_S1409)
            {
                Reservoir candidate_3 = _S1372;
                uint _S1436 = extractBits_0(_S1372.path, 24U, 8U);
                uint _S1437 = insertBits_0(0U, _S1436, 24U, 8U);
                uint _S1438 = extractBits_0(_S1372.path, 10U, 2U);
                bool _S1439 = _S1438 == 1U;
                if(_S1439)
                {
                    float3  _S1440 = safeDivide(chain_throughput_1, _S1339);
                    (&candidate_3)->radiance = _S1440;
                }
                else
                {
                    uint _S1441 = insertBits_0(_S1437, b_7 + 1U, 5U, 5U);
                    uint _S1442 = insertBits_0(_S1441, 2U, 10U, 2U);
                    (&candidate_3)->path = _S1442;
                }
                Reservoir _S1443 = withEnd(candidate_3, 0U, b_7, chain_throughput_1);
                offer(sel_4, _S1443, chain_throughput_1 * make_float3 (scale_5) / make_float3 (density_11));
                float _S1444 = survivalProbability(abs_0(throughput_3), density_11);
                uint _S1445 = (fcptMaxBounces());
                bool _S1446 = b_7 >= _S1445;
                if(_S1446)
                {
                    passed_1 = true;
                }
                else
                {
                    bool _S1447 = _S1444 < 1.0f;
                    if(_S1447)
                    {
                        uint _S1448 = noiseAddress(_S1371.seed, b_7);
                        Random _S1449 = draw(_S1448, 8U);
                        passed_1 = _S1444 < (_S1449.value);
                    }
                    else
                    {
                        passed_1 = false;
                    }
                }
                if(passed_1)
                {
                    _S1338 = int(0);
                    ended_0 = _S1340;
                    wavelength_15 = _S1408;
                    threshold_0 = width_7;
                    layer_1 = b_7;
                    break;
                }
                float _S1450 = density_11 * _S1444;
                density_11 = _S1450;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S1451 = noiseAddress(_S1371.seed, b_7);
            float3  _S1452 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S1451, &phase_pdf_0);
            (&ray_3)->unit_direction = _S1452;
            NEEVertex _S1453 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_3)->origin, _S1339, (&ray_3)->origin);
            nee_vertex_1 = _S1453;
            Vertex _S1454 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_1 = _S1454;
            float _S1455 = (&prev_1)->pdf;
            FKRay _S1456 = ray_3;
            FKHit _S1457 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S1458 = (fcptTraverseInstanceBVH((_S1456), (true), (4.294967296e+09f), (false), (_S1457), (false)));
            hit_3 = _S1458;
            b_5 = b_7;
            spectral_weight_1 = throughput_3;
            spread_1 = _S1408;
            width_3 = width_7;
            sky_pdf_1 = _S1455;
        }
        if(_S1338 != int(1))
        {
            spread_1 = wavelength_15;
            width_3 = threshold_0;
            b_5 = layer_1;
            path_done_0 = true;
            break;
        }
        ended_0 = _S1340;
        throughput_3 = spectral_weight_1;
        path_done_0 = false;
        break;
    }
    if(path_done_0)
    {
        return ended_0;
    }
    bool _S1459 = b_5 == 4294967295U;
    bool _S1460 = ((&hit_3)->instance_index) == 4294967295U;
    if(_S1460)
    {
        Reservoir _S1461 = r_7;
        Reservoir _S1462 = chain_1;
        FKRay _S1463 = ray_3;
        Vertex _S1464 = prev_1;
        NEEVertex _S1465 = nee_vertex_1;
        Shift _S1466 = escape_0(&_S1461, replay_1, _S1353, _S1343, _S1341, _S1344, scale_5, strata_1, &_S1462, _S1339, b_5, &_S1463, throughput_3, density_11, &_S1464, &_S1465, sky_pdf_1, _S1360, 0.0f, sel_4);
        return _S1466;
    }
    FKHit _S1467 = hit_3;
    uint _S1468 = filling_2;
    float3  _S1469 = scatter_in_0;
    float3  _S1470 = extinction_in_0;
    float3  _S1471 = weight_2;
    float3  _S1472 = glowed_0;
    float3  _S1473 = (&ray_3)->origin + make_float3 (_S1467.distance) * (&ray_3)->unit_direction;
    (&ray_3)->origin = _S1473;
    bool _S1474 = (fcptVaryingUsed());
    if(_S1474)
    {
        path_done_0 = _S1468 != 4294967295U;
    }
    else
    {
        path_done_0 = false;
    }
    if(path_done_0)
    {
        bool _S1475 = !replay_1;
        if(_S1475)
        {
            float3  _S1476 = pathColor(throughput_3 * _S1472, _S1360, 0.0f);
            float3  _S1477 = _S1476 / make_float3 (density_11);
            float3  _S1478 = sel_4->glow + _S1477;
            sel_4->glow = _S1478;
        }
        else
        {
        }
        float3  _S1479 = throughput_3 * _S1471;
        throughput_3 = _S1479;
    }
    else
    {
        bool _S1480 = any_0(_S1470 > _S1339);
        if(_S1480)
        {
            float3  _S1481 = flightWeight_0(_S1469, _S1470, _S1467.distance, false);
            float3  _S1482 = throughput_3 * _S1481;
            throughput_3 = _S1482;
        }
        else
        {
        }
    }
    float width_8 = width_3 + spread_1 * _S1467.distance;
    float2  _S1483 = (&dom_4)->raster;
    uint _S1484 = b_5 + 1U;
    path_done_0 = false;
    float2  raster_1 = _S1483;
    viewed_0 = _S1459;
    b_5 = _S1484;
    width_3 = width_8;
    layer_1 = 0U;
    passed_0 = false;
    wavelength_15 = 0.0f;
    threshold_0 = 0.0f;
    spectral_weight_1 = _S1360;
    uint strata_2 = strata_1;
    turned_1 = false;
    is_inside_5 = false;
    chain_throughput_1 = _S1339;
    float3  reconnection_0 = _S1339;
    passes_0 = false;
    for(;;)
    {
        bool turned_2;
        bool is_inside_6;
        bool viewed_1;
        bool passes_1;
        bool path_done_1;
        uint b_8;
        uint layer_2;
        float3  throughput_4;
        float3  spectral_weight_2;
        float3  chain_throughput_2;
        float3  reconnection_1;
        float width_9;
        float wavelength_16;
        float threshold_1;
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
                bool _S1485 = regenerating_0(sel_4->sums);
                collides_0 = !_S1485;
            }
            if(collides_0)
            {
                passed_1 = true;
            }
            else
            {
                bool _S1486 = nextPath_0(sel_4, scale_5, _S1339, &r_7, &dom_4);
                passed_1 = !_S1486;
            }
            if(passed_1)
            {
                break;
            }
            Domain _S1487 = dom_4;
            Reservoir _S1488 = r_7;
            float3  _S1489 = _S1487.x1 - _S1487.x0;
            float3  _S1490 = ((((_S1489)) * make_float3(rnorm3df(((_S1489)).x, ((_S1489)).y, ((_S1489)).z))));
            FKRay _S1491 = Ray_x24init_0(_S1487.x1, _S1490);
            ray_3 = _S1491;
            hit_3 = _S1487.hit;
            scatter_in_0 = _S1339;
            weight_2 = _S1360;
            glowed_0 = _S1339;
            extinction_in_0 = _S1339;
            g_in_0 = 0.0f;
            filling_2 = 4294967295U;
            float width_10 = _S1487.width + _S1487.spread * length_0(_S1489);
            nee_vertex_1 = _S1361;
            prev_1 = _S1362;
            Reservoir _S1492 = (Reservoir{});
            chain_1 = _S1492;
            (&chain_1)->seed = _S1488.seed;
            uint _S1493 = extractBits_0(_S1488.path, 24U, 8U);
            uint strata_3 = insertBits_0(0U, _S1493, 24U, 8U);
            (&chain_1)->path = strata_3;
            (&ray_3)->origin = (&dom_4)->x0;
            float _S1494 = length_0((&dom_4)->x1 - (&dom_4)->x0);
            (&hit_3)->distance = _S1494;
            Domain _S1495 = dom_4;
            FKHit _S1496 = hit_3;
            uint _S1497 = filling_2;
            float3  _S1498 = scatter_in_0;
            float3  _S1499 = extinction_in_0;
            float3  _S1500 = weight_2;
            float3  _S1501 = glowed_0;
            float3  _S1502 = (&ray_3)->origin + make_float3 (_S1496.distance) * (&ray_3)->unit_direction;
            (&ray_3)->origin = _S1502;
            bool _S1503 = (fcptVaryingUsed());
            if(_S1503)
            {
                turned_2 = _S1497 != 4294967295U;
            }
            else
            {
                turned_2 = false;
            }
            if(turned_2)
            {
                bool _S1504 = !replay_1;
                if(_S1504)
                {
                    float3  _S1505 = pathColor(_S1501, _S1360, 0.0f);
                    float3  _S1506 = sel_4->glow + _S1505;
                    sel_4->glow = _S1506;
                }
                else
                {
                }
                throughput_4 = _S1500;
            }
            else
            {
                bool _S1507 = any_0(_S1499 > _S1339);
                if(_S1507)
                {
                    float3  _S1508 = flightWeight_0(_S1498, _S1499, _S1496.distance, false);
                    throughput_4 = _S1508;
                }
                else
                {
                    throughput_4 = _S1360;
                }
            }
            float width_11 = _S1495.width + _S1487.spread * _S1496.distance;
            float2  _S1509 = (&dom_4)->raster;
            raster_2 = _S1509;
            b_8 = 0U;
            width_9 = width_11;
            layer_2 = 0U;
            passed_1 = false;
            wavelength_16 = 0.0f;
            threshold_1 = 0.0f;
            turned_2 = false;
            is_inside_6 = false;
            spectral_weight_2 = _S1360;
            density_13 = 1.0f;
            strata_2 = strata_3;
            chain_throughput_2 = _S1339;
            reconnection_1 = _S1339;
            viewed_1 = true;
            sky_pdf_3 = 0.0f;
            spread_4 = _S1487.spread;
            passes_1 = false;
            path_done_1 = false;
        }
        else
        {
            raster_2 = raster_1;
            b_8 = b_5;
            width_9 = width_3;
            layer_2 = layer_1;
            passed_1 = passed_0;
            wavelength_16 = wavelength_15;
            throughput_4 = throughput_3;
            threshold_1 = threshold_0;
            turned_2 = turned_1;
            is_inside_6 = is_inside_5;
            spectral_weight_2 = spectral_weight_1;
            density_13 = density_11;
            chain_throughput_2 = chain_throughput_1;
            reconnection_1 = reconnection_0;
            viewed_1 = viewed_0;
            sky_pdf_3 = sky_pdf_1;
            spread_4 = spread_1;
            passes_1 = passes_0;
            path_done_1 = path_done_0;
        }
        float2  _S1510 = make_float2 (-1.0f);
        bool _S1511 = (fcptLampsUsed());
        if(_S1511)
        {
            collides_0 = ((&hit_3)->is_point_light) == 1U;
        }
        else
        {
            collides_0 = false;
        }
        bool _S1512;
        if(replay_1)
        {
            _S1512 = _S1343 == 1U;
        }
        else
        {
            _S1512 = false;
        }
        bool _S1513;
        if(_S1512)
        {
            _S1513 = b_8 == _S1342;
        }
        else
        {
            _S1513 = false;
        }
        bool _S1514;
        if(_S1513)
        {
            bool _S1515 = ((&hit_3)->instance_index) != (_S1354.instance_index);
            if(_S1515)
            {
                _S1514 = true;
            }
            else
            {
                _S1514 = ((&hit_3)->triangle_index) != (_S1354.triangle_index);
            }
        }
        else
        {
            _S1514 = false;
        }
        if(_S1514)
        {
            return _S1340;
        }
        FKMedium _S1516 = Medium_x24init_0(_S1339, _S1339, 0.0f);
        BSDFMaterial _S1517 = Material_x24init_0(_S1339, _S1339, 0.0f, 0.0f, 0.0f, 0.0f, _S1339, _S1360, 1.0f, _S1339, _S1339, 0.5f, 0.0f, 0.0f, _S1339, 0.0f, _S1339, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1360, _S1339);
        FKMedium _S1518 = _S1516;
        FKSurface _S1519 = Surface_x24init_0(_S1339, _S1339, 0.0f, &_S1517, false, 0U, 1.0f, false, &_S1518, 4294967295U, _S1339, 0U, 0U);
        FKSurface surface_11 = _S1519;
        bool _S1520 = !collides_0;
        bool scatter_2;
        bool is_inside_7;
        float3  throughput_5;
        float3  front_n_0;
        float geometry_density_0;
        if(_S1520)
        {
            uint _S1521 = noiseAddress((&r_7)->seed, b_8);
            uint _S1522 = arrivalLobe_0(b_8, (&prev_1)->lobe);
            FKSurface _S1523 = (fcptSurfaceAtPath((hit_3), ((&ray_3)->origin), (_S1521), (width_9), (layer_2), (b_8), (_S1522), ((&ray_3)->unit_direction), (raster_2)));
            surface_11 = _S1523;
            float3  _S1524 = (&(&surface_11)->material)->emissive;
            float3  _S1525 = _slang_select(passed_1, _S1339,_S1524);
            (&(&surface_11)->material)->emissive = _S1525;
            uint _S1526 = noiseAddress((&r_7)->seed, b_8);
            Random _S1527 = draw(_S1526, 9U);
            FKSurface _S1528 = surface_11;
            FKSurface _S1529 = uncovered_0(&_S1528, _S1527.value);
            surface_11 = _S1529;
            float3  _S1530 = (&surface_11)->smooth_n;
            float _S1531 = facingSign((&(&surface_11)->material)->transmission, (&surface_11)->geometry_n, (&ray_3)->unit_direction);
            bool _S1532 = _S1531 < 0.0f;
            bool _S1533 = ((&(&surface_11)->material)->transmission) > 0.0f;
            if(_S1533)
            {
                bool _S1534 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                scatter_2 = _S1534;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1535 = surface_11;
            FKSurface _S1536 = facingRay_0(&_S1535, (&ray_3)->unit_direction);
            surface_11 = _S1536;
            if(passed_1)
            {
                bool _S1537 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                is_inside_7 = _S1537;
            }
            else
            {
                is_inside_7 = scatter_2;
            }
            if(is_inside_7)
            {
                float _S1538 = (&hit_3)->distance;
                float3  _S1539 = (&(&surface_11)->material)->absorption;
                float _S1540 = upsample((&(&surface_11)->material)->absorption, wavelength_16);
                float3  _S1541 = make_float3 (_S1540);
                bool _S1542 = wavelength_16 > 0.0f;
                float3  _S1543 = _slang_select(_S1542, _S1541,_S1539);
                float3  _S1544 = beerLambert(_S1538, _S1543);
                float3  _S1545 = throughput_4 * _S1544;
                throughput_5 = _S1545;
            }
            else
            {
                throughput_5 = throughput_4;
            }
            bool _S1546 = !(&surface_11)->skip;
            float geometry_density_1 = (F32_abs((dot_0((&surface_11)->geometry_n, (&ray_3)->unit_direction)))) / ((&hit_3)->distance * (&hit_3)->distance);
            bool _S1547 = b_8 == _S1484;
            if(_S1547)
            {
                float _S1548 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1548;
            }
            else
            {
                geometry_density_0 = threshold_1;
            }
            float _S1549 = geometry_density_0;
            scatter_2 = _S1546;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S1549;
            front_n_0 = _S1530;
            turned_1 = _S1532;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            threshold_0 = threshold_1;
            throughput_5 = throughput_4;
            front_n_0 = _S1339;
            turned_1 = turned_2;
            is_inside_7 = is_inside_6;
        }
        bool _S1550;
        if(scatter_2)
        {
            _S1550 = (&prev_1)->rough;
        }
        else
        {
            _S1550 = false;
        }
        bool _S1551;
        if(_S1550)
        {
            _S1551 = ((&prev_1)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S1551 = false;
        }
        float _S1552 = dot_0((&surface_11)->smooth_n, - (&ray_3)->unit_direction);
        bool _S1553 = (fcptDispersionUsed());
        bool _S1554;
        if(_S1553)
        {
            _S1554 = wavelength_16 == 0.0f;
        }
        else
        {
            _S1554 = false;
        }
        bool _S1555;
        if(_S1554)
        {
            _S1555 = scatter_2;
        }
        else
        {
            _S1555 = false;
        }
        bool _S1556;
        if(_S1555)
        {
            bool _S1557 = dispersive((&surface_11)->material);
            _S1556 = _S1557;
        }
        else
        {
            _S1556 = false;
        }
        float3  throughput_6;
        if(_S1556)
        {
            uint _S1558 = stream((&r_7)->seed, 512U);
            Random _S1559 = pcg(_S1558);
            uint _S1560 = extractBits_0((&r_7)->path, 25U, 7U);
            float _S1561 = (float(_S1560) + _S1559.value) / 128.0f;
            uint _S1562 = extractBits_0((&r_7)->path, 24U, 1U);
            bool _S1563 = _S1562 == 1U;
            float _S1564 = _slang_select(_S1563, _S1561,_S1559.value);
            float2  _S1565 = sampleWavelength(_S1564);
            float wavelength_17 = _S1565.x;
            float3  _S1566 = wavelengthWeights(wavelength_17);
            float3  _S1567 = _S1566 / make_float3 (_S1565.y);
            float _S1568 = upsample(throughput_5, wavelength_17);
            float3  _S1569 = make_float3 (_S1568);
            float _S1570 = upsample(scatter_in_0, wavelength_17);
            float3  _S1571 = make_float3 (_S1570);
            scatter_in_0 = _S1571;
            float _S1572 = upsample(extinction_in_0, wavelength_17);
            float3  _S1573 = make_float3 (_S1572);
            extinction_in_0 = _S1573;
            wavelength_15 = wavelength_17;
            throughput_6 = _S1569;
            spectral_weight_1 = _S1567;
        }
        else
        {
            wavelength_15 = wavelength_16;
            throughput_6 = throughput_5;
            spectral_weight_1 = spectral_weight_2;
        }
        BSDFMaterial material_30 = pathMaterial((&surface_11)->material, wavelength_15);
        bool _S1574 = (fcptHairUsed());
        bool _S1575;
        if(_S1574)
        {
            _S1575 = (dot_0((&surface_11)->hair, (&surface_11)->hair)) > 0.0f;
        }
        else
        {
            _S1575 = false;
        }
        bool _S1576;
        if(_S1575)
        {
            _S1576 = true;
        }
        else
        {
            BSDFMaterial _S1577 = material_30;
            bool _S1578 = isTranslucent_0(&_S1577);
            _S1576 = _S1578;
        }
        bool _S1579;
        if(_S1576)
        {
            _S1579 = true;
        }
        else
        {
            bool _S1580 = (material_30.transmission) > 0.0f;
            if(_S1580)
            {
                uint _S1581 = (fcptLayers((hit_3)));
                _S1579 = _S1581 == 1U;
            }
            else
            {
                _S1579 = false;
            }
        }
        float2  _S1582 = wavelengthEta(material_30, _S1552, wavelength_15);
        Facets facets_7;
        if(_S1575)
        {
            Facets _S1583 = Facets_x24init_0(_S1339, _S1339);
            facets_7 = _S1583;
        }
        else
        {
            Facets _S1584 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_30, (&surface_11)->random_state);
            facets_7 = _S1584;
        }
        bool _S1585 = ((&surface_11)->closure_count) >= 2U;
        bool nee_1;
        if(scatter_2)
        {
            uint _S1586 = (fcptMaxBounces());
            nee_1 = b_8 <= _S1586;
        }
        else
        {
            nee_1 = false;
        }
        bool _S1587;
        if(nee_1)
        {
            _S1587 = _S1585;
        }
        else
        {
            _S1587 = false;
        }
        bool nee_2;
        if(_S1587)
        {
            bool _S1588 = closuresNEE((&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1552, _S1582.x, _S1582.y);
            nee_2 = _S1588;
        }
        else
        {
            if(nee_1)
            {
                bool _S1589 = neeDecision(material_30, _S1552, _S1582.x, _S1582.y);
                nee_2 = _S1589;
            }
            else
            {
                nee_2 = nee_1;
            }
        }
        bool _S1590;
        if(passed_1)
        {
            _S1590 = true;
        }
        else
        {
            _S1590 = layer_2 != 0U;
        }
        bool nee_3;
        if(_S1590)
        {
            nee_3 = false;
        }
        else
        {
            nee_3 = nee_2;
        }
        float3  _S1591 = emitted_0(material_30.emissive, (&ray_3)->unit_direction, front_n_0);
        float3  emission_0;
        if(collides_0)
        {
            uint _S1592 = arrivalLobe_0(b_8, (&prev_1)->lobe);
            float3  _S1593 = (fcptCalculatePointLightContrib(((&hit_3)->instance_index), ((&ray_3)->unit_direction), (b_8), (_S1592), ((&hit_3)->distance)));
            emission_0 = _S1593;
        }
        else
        {
            emission_0 = _S1591;
        }
        bool _S1594 = !replay_1;
        bool _S1595;
        if(_S1594)
        {
            _S1595 = true;
        }
        else
        {
            _S1595 = b_8 >= _S1353;
        }
        bool _S1596;
        if(_S1595)
        {
            float _S1597 = rgb_to_greyscale(emission_0);
            _S1596 = _S1597 > 0.0f;
        }
        else
        {
            _S1596 = false;
        }
        float3  emission_1;
        if(_S1596)
        {
            NEEVertex _S1598 = nee_vertex_1;
            FKHit _S1599 = hit_3;
            float _S1600 = emissionWeight_0(&_S1598, &_S1599, (&ray_3)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1600);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1601;
        if(replay_1)
        {
            _S1601 = _S1343 == 1U;
        }
        else
        {
            _S1601 = false;
        }
        bool _S1602;
        if(_S1601)
        {
            _S1602 = b_8 > _S1342;
        }
        else
        {
            _S1602 = false;
        }
        bool _S1603;
        if(_S1602)
        {
            _S1603 = b_8 == _S1341;
        }
        else
        {
            _S1603 = false;
        }
        bool _S1604;
        if(_S1603)
        {
            bool _S1605 = _S1344 == 1U;
            if(_S1605)
            {
                _S1604 = true;
            }
            else
            {
                _S1604 = _S1344 == 2U;
            }
        }
        else
        {
            _S1604 = false;
        }
        if(_S1604)
        {
            bool _S1606 = collides_0 != (_S1344 == 2U);
            if(_S1606)
            {
                return _S1340;
            }
            float3  _S1607 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
            return Shift_x24init_0(_S1607 / make_float3 ((&r_7)->jac), density_13 / (&r_7)->jac);
        }
        uint _S1608 = extractBits_0((&chain_1)->path, 10U, 2U);
        bool _S1609 = _S1608 == 1U;
        Reservoir here_0 = chain_1;
        uint _S1610 = insertBits_0(strata_2, b_8, 5U, 5U);
        uint _S1611 = insertBits_0(_S1610, 1U, 10U, 2U);
        uint _S1612 = insertBits_0(_S1611, (&prev_1)->lobe, 15U, 3U);
        bool _S1613 = (&prev_1)->inside;
        uint _S1614 = _slang_select(_S1613, 1U,0U);
        uint _S1615 = insertBits_0(_S1612, _S1614, 22U, 1U);
        (&here_0)->path = _S1615;
        uint _S1616 = (&here_0)->path;
        bool _S1617 = wavelength_15 > 0.0f;
        uint _S1618 = _slang_select(_S1617, 1U,0U);
        uint _S1619 = insertBits_0(_S1616, _S1618, 23U, 1U);
        (&here_0)->path = _S1619;
        float _S1620 = (&prev_1)->pdf * geometry_density_0;
        (&here_0)->jac = _S1620;
        fcptWithReservoirHit((&here_0), (&hit_3));
        bool _S1621;
        if(replay_1)
        {
            _S1621 = _S1343 == 1U;
        }
        else
        {
            _S1621 = false;
        }
        bool _S1622;
        if(_S1621)
        {
            _S1622 = b_8 == _S1342;
        }
        else
        {
            _S1622 = false;
        }
        bool _S1623 = b_8 == _S1353;
        bool _S1624;
        if(_S1623)
        {
            bool _S1625 = !scatter_2;
            if(_S1625)
            {
                _S1624 = true;
            }
            else
            {
                bool _S1626 = _S1343 != 1U;
                if(_S1626)
                {
                    _S1624 = _S1343 != 3U;
                }
                else
                {
                    _S1624 = false;
                }
            }
        }
        else
        {
            _S1624 = false;
        }
        bool _S1627;
        if(_S1624)
        {
            _S1627 = _S1343 == 2U;
        }
        else
        {
            _S1627 = false;
        }
        bool _S1628;
        if(_S1627)
        {
            _S1628 = !_S1551;
        }
        else
        {
            _S1628 = false;
        }
        bool _S1629;
        if(_S1628)
        {
            _S1629 = _S1344 != 4U;
        }
        else
        {
            _S1629 = false;
        }
        bool _S1630 = _S1342 == _S1341;
        bool _S1631;
        if(_S1630)
        {
            _S1631 = _S1344 == 0U;
        }
        else
        {
            _S1631 = false;
        }
        bool _S1632;
        if(_S1631)
        {
            _S1632 = ((&hit_3)->instance_index) == (_S1354.instance_index);
        }
        else
        {
            _S1632 = false;
        }
        bool _S1633;
        if(_S1632)
        {
            _S1633 = ((&hit_3)->triangle_index) == (_S1354.triangle_index);
        }
        else
        {
            _S1633 = false;
        }
        bool _S1634;
        if(_S1633)
        {
            _S1634 = _S1551;
        }
        else
        {
            _S1634 = false;
        }
        bool _S1635 = _slang_select(_S1622, _S1634,_S1629);
        bool _S1636;
        if(nee_3)
        {
            _S1636 = _slang_select(replay_1, _S1635,scatter_2);
        }
        else
        {
            _S1636 = false;
        }
        TreeSample _S1637 = TreeSample_x24init_0(_S1339, _S1339, 0.0f, 0U);
        uint2  _S1638 = make_uint2 (0U);
        float2  _S1639 = make_float2 (0.0f);
        FKHit _S1640 = Hit_x24init_0(_S1639, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1641 = _S1640;
        ShadowContext _S1642 = ShadowContext_x24init_0(_S1339, _S1339, _S1638, _S1339, 0U, 0U, false, 0.0f, 0.0f, &_S1641, false);
        bool _S1643;
        if(nee_3)
        {
            _S1643 = _S1595;
        }
        else
        {
            _S1643 = false;
        }
        ShadowContext context_5;
        if(_S1643)
        {
            uint _S1644 = arrivalLobe_0(b_8, (&prev_1)->lobe);
            FKMedium _S1645 = (fcptOutsideMedium((hit_3)));
            FKSurface _S1646 = surface_11;
            FKHit _S1647 = hit_3;
            FKMedium _S1648 = _S1645;
            ShadowContext _S1649 = shadowContext_0(&_S1646, turned_1, extinction_in_0, filling_2, (&ray_3)->unit_direction, b_8, _S1644, (&hit_3)->distance, width_9, &_S1647, _S1575, &_S1648);
            context_5 = _S1649;
        }
        else
        {
            context_5 = _S1642;
        }
        float3  lit_0;
        TreeSample light_4;
        if(_S1636)
        {
            float3  light_n_0 = (&surface_11)->smooth_n;
            float3  _S1650 = _slang_select(_S1575, _S1339,light_n_0);
            uint _S1651 = noiseAddress((&r_7)->seed, b_8);
            ShadowContext _S1652 = context_5;
            TreeSample _S1653 = sampleLightTree_0((&ray_3)->origin, _S1650, (&surface_11)->geometry_n, (&surface_11)->geometry_offset, _S1579, _S1651, &_S1652);
            bool _S1654 = any_0((_S1653.radiance) != _S1339);
            if(_S1654)
            {
                uint _S1655 = (fcptMaxBounces());
                bool _S1656 = b_8 < _S1655;
                if(_S1575)
                {
                    FKSurface _S1657 = surface_11;
                    TreeSample _S1658 = _S1653;
                    float3  _S1659 = hairLight_0(&_S1657, (&ray_3)->unit_direction, &_S1658, _S1656);
                    lit_0 = _S1659;
                }
                else
                {
                    if(_S1585)
                    {
                        TreeSample _S1660 = _S1653;
                        FKSurface _S1661 = surface_11;
                        float3  _S1662 = closuresLight_0((&ray_3)->unit_direction, &_S1660, &_S1661, wavelength_15, _S1582, _S1656);
                        lit_0 = _S1662;
                    }
                    else
                    {
                        float _S1663 = _S1582.x;
                        float _S1664 = _S1582.y;
                        TreeSample _S1665 = _S1653;
                        BSDFMaterial _S1666 = material_30;
                        Facets _S1667 = facets_7;
                        float3  _S1668 = lightBSDF_0((&ray_3)->unit_direction, &_S1665, (&surface_11)->smooth_n, (&surface_11)->geometry_n, &_S1666, _S1663, _S1664, _S1656, &_S1667);
                        lit_0 = _S1668;
                    }
                }
            }
            else
            {
                lit_0 = _S1339;
            }
            light_4 = _S1653;
        }
        else
        {
            light_4 = _S1637;
            lit_0 = _S1339;
        }
        bool _S1669;
        bool viewed_2;
        bool _S1670;
        bool refracted_9;
        bool _S1671;
        float3  throughput_7;
        float density_14;
        if(_S1622)
        {
            bool _S1672 = !_S1551;
            if(_S1672)
            {
                return _S1340;
            }
            uint _S1673 = extractBits_0((&r_7)->path, 23U, 1U);
            bool _S1674 = _S1617 != (_S1673 == 1U);
            if(_S1674)
            {
                return _S1340;
            }
            float3  throughput_8 = throughput_6 * make_float3 (geometry_density_0);
            float density_15 = density_13 * geometry_density_0;
            if(_S1630)
            {
                _S1669 = _S1344 == 1U;
            }
            else
            {
                _S1669 = false;
            }
            if(_S1669)
            {
                float3  _S1675 = pathColor(throughput_8 * emission_1, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S1675 / make_float3 ((&r_7)->jac), density_15 / (&r_7)->jac);
            }
            if(_S1630)
            {
                viewed_2 = _S1344 == 0U;
            }
            else
            {
                viewed_2 = false;
            }
            if(viewed_2)
            {
                bool _S1676 = !nee_3;
                if(_S1676)
                {
                    path_done_0 = true;
                }
                else
                {
                    float _S1677 = rgb_to_greyscale(light_4.radiance);
                    path_done_0 = !(_S1677 > 0.0f);
                }
                if(path_done_0)
                {
                    return _S1340;
                }
                float3  _S1678 = pathColor(throughput_8 * lit_0, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S1678 / make_float3 ((&r_7)->jac), density_15 / (&r_7)->jac);
            }
            if(_S1630)
            {
                _S1670 = _S1344 == 4U;
            }
            else
            {
                _S1670 = false;
            }
            if(_S1670)
            {
                bool _S1679 = !nee_3;
                if(_S1679)
                {
                    return _S1340;
                }
                if(_S1575)
                {
                    Facets _S1680 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_30, (&surface_11)->random_state);
                    facets_7 = _S1680;
                }
                if(_S1585)
                {
                    float _S1681 = _S1582.x;
                    float _S1682 = _S1582.y;
                    float _S1683 = environmentPdf_0((&r_7)->dir);
                    uint _S1684 = (fcptMaxBounces());
                    float3  _S1685 = closuresSky_0((&ray_3)->unit_direction, (&r_7)->dir, (&surface_11)->smooth_n, (&surface_11)->geometry_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1681, _S1682, is_inside_7, (&surface_11)->random_state, _S1683, b_8 < _S1684, b_8 + 1U);
                    float3  _S1686 = pathColor(throughput_8 * (_S1685 * (&r_7)->radiance), spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1686 / make_float3 ((&r_7)->jac), density_15 / (&r_7)->jac);
                }
                bool _S1687 = (fcptWorldReadsPath());
                if(_S1687)
                {
                    float _S1688 = environmentPdf_0((&r_7)->dir);
                    uint _S1689 = (fcptMaxBounces());
                    bool _S1690 = b_8 < _S1689;
                    FKSurface _S1691 = surface_11;
                    BSDFMaterial _S1692 = material_30;
                    Facets _S1693 = facets_7;
                    FixedArray<float3 , 6>  terms_6;
                    FixedArray<float, 6>  pdfs_8;
                    float3  _S1694 = skyLobes_0((&ray_3)->unit_direction, (&r_7)->dir, &_S1691, &_S1692, _S1582, is_inside_7, &_S1693, _S1688, _S1690, &terms_6, &pdfs_8);
                    uint _S1695 = b_8 + 1U;
                    FixedArray<float3 , 6>  _S1696 = terms_6;
                    FixedArray<float, 6>  _S1697 = pdfs_8;
                    float3  _S1698 = skyColor_0((&r_7)->dir, &_S1696, &_S1697, _S1695);
                    float3  _S1699 = pathColor(throughput_8 * (_S1698 * (&r_7)->radiance), spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1699 / make_float3 ((&r_7)->jac), density_15 / (&r_7)->jac);
                }
                float _S1700 = environmentPdf_0((&r_7)->dir);
                uint _S1701 = (fcptMaxBounces());
                bool _S1702 = b_8 < _S1701;
                FKSurface _S1703 = surface_11;
                BSDFMaterial _S1704 = material_30;
                Facets _S1705 = facets_7;
                FixedArray<float3 , 6>  terms_7;
                FixedArray<float, 6>  pdfs_9;
                float3  _S1706 = skyLobes_0((&ray_3)->unit_direction, (&r_7)->dir, &_S1703, &_S1704, _S1582, is_inside_7, &_S1705, _S1700, _S1702, &terms_7, &pdfs_9);
                float3  _S1707 = pathColor(throughput_8 * _S1706 * (&r_7)->radiance, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S1707 / make_float3 ((&r_7)->jac), density_15 / (&r_7)->jac);
            }
            uint _S1708 = extractBits_0((&r_7)->path, 21U, 1U);
            bool _S1709 = nee_3 != (_S1708 == 1U);
            if(_S1709)
            {
                return _S1340;
            }
            throughput_7 = throughput_8;
            density_14 = density_15;
        }
        else
        {
            if(replay_1)
            {
                _S1669 = _S1623;
            }
            else
            {
                _S1669 = false;
            }
            if(_S1669)
            {
                bool _S1710 = !scatter_2;
                if(_S1710)
                {
                    viewed_2 = true;
                }
                else
                {
                    bool _S1711 = _S1343 != 1U;
                    if(_S1711)
                    {
                        viewed_2 = _S1343 != 3U;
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
                bool _S1712 = _S1343 == 2U;
                if(_S1712)
                {
                    path_done_0 = nee_3;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    path_done_0 = !_S1551;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    path_done_0 = _S1344 == 4U;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    if(_S1575)
                    {
                        return _S1340;
                    }
                    uint _S1713 = noiseAddress((&r_7)->seed, b_8);
                    uint _S1714 = (fcptMaxBounces());
                    bool _S1715 = b_8 < _S1714;
                    FKRay _S1716 = ray_3;
                    FKSurface _S1717 = surface_11;
                    Facets _S1718 = facets_7;
                    ShadowContext _S1719 = context_5;
                    SkySample _S1720 = sampleSky_0(&_S1716, &_S1717, wavelength_15, _S1582, is_inside_7, _S1713, &_S1718, _S1715, &_S1719);
                    float3  _S1721 = pathColor(throughput_6 * _S1720.color, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1721, 1.0f);
                }
                if(_S1712)
                {
                    path_done_0 = nee_3;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    path_done_0 = !_S1551;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    float _S1722 = rgb_to_greyscale(light_4.radiance);
                    bool _S1723 = !(_S1722 > 0.0f);
                    if(_S1723)
                    {
                        return _S1340;
                    }
                    float3  _S1724 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1724, 1.0f);
                }
                if(_S1352)
                {
                    path_done_0 = _S1344 == 2U;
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
                    float3  _S1725 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1725, 1.0f);
                }
                if(_S1352)
                {
                    path_done_0 = _S1344 == 1U;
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
                    path_done_0 = !_S1551;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    float3  _S1726 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1726, 1.0f);
                }
                return _S1340;
            }
            else
            {
                if(_S1594)
                {
                    _S1670 = scatter_2;
                }
                else
                {
                    _S1670 = false;
                }
                if(_S1670)
                {
                    bool _S1727 = b_8 > 0U;
                    if(_S1727)
                    {
                        Reservoir candidate_4 = chain_1;
                        if(_S1609)
                        {
                            float3  _S1728 = safeDivide(throughput_6 * emission_1, chain_throughput_2);
                            (&candidate_4)->radiance = _S1728;
                        }
                        else
                        {
                            if(_S1551)
                            {
                                candidate_4 = here_0;
                            }
                        }
                        float3  _S1729 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                        Reservoir _S1730 = withEnd(candidate_4, 1U, b_8, _S1729);
                        offer(sel_4, _S1730, _S1729 * make_float3 (scale_5) / make_float3 (density_13));
                    }
                    else
                    {
                        float3  _S1731 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                        float3  _S1732 = sel_4->glow + _S1731;
                        sel_4->glow = _S1732;
                    }
                    if(nee_3)
                    {
                        float3  _S1733 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_15);
                        Reservoir candidate_5 = chain_1;
                        if(_S1609)
                        {
                            float3  _S1734 = safeDivide(_S1733, chain_throughput_2);
                            (&candidate_5)->radiance = _S1734;
                        }
                        else
                        {
                            if(_S1551)
                            {
                                candidate_5 = here_0;
                                uint _S1735 = insertBits_0((&candidate_5)->path, 1U, 21U, 1U);
                                (&candidate_5)->path = _S1735;
                                (&candidate_5)->dir = light_4.dir;
                                (&candidate_5)->radiance = light_4.radiance;
                            }
                            else
                            {
                                uint _S1736 = insertBits_0(strata_2, b_8 + 1U, 5U, 5U);
                                uint _S1737 = insertBits_0(_S1736, 2U, 10U, 2U);
                                (&candidate_5)->path = _S1737;
                            }
                        }
                        Reservoir _S1738 = withEnd(candidate_5, 0U, b_8, _S1733);
                        offer(sel_4, _S1738, _S1733 * make_float3 (scale_5) / make_float3 (density_13));
                    }
                    if(nee_3)
                    {
                        refracted_9 = !_S1575;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        bool _S1739 = environmentMapped_0();
                        _S1671 = _S1739;
                    }
                    else
                    {
                        _S1671 = false;
                    }
                    if(_S1671)
                    {
                        uint _S1740 = noiseAddress((&r_7)->seed, b_8);
                        uint _S1741 = (fcptMaxBounces());
                        bool _S1742 = b_8 < _S1741;
                        FKRay _S1743 = ray_3;
                        FKSurface _S1744 = surface_11;
                        Facets _S1745 = facets_7;
                        ShadowContext _S1746 = context_5;
                        SkySample _S1747 = sampleSky_0(&_S1743, &_S1744, wavelength_15, _S1582, is_inside_7, _S1740, &_S1745, _S1742, &_S1746);
                        float3  _S1748 = pathColor(throughput_6 * _S1747.color, spectral_weight_1, wavelength_15);
                        Reservoir candidate_6 = chain_1;
                        if(_S1609)
                        {
                            float3  _S1749 = safeDivide(_S1748, chain_throughput_2);
                            (&candidate_6)->radiance = _S1749;
                        }
                        else
                        {
                            if(_S1551)
                            {
                                candidate_6 = here_0;
                                uint _S1750 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S1750;
                                (&candidate_6)->dir = _S1747.dir;
                                (&candidate_6)->radiance = _S1747.radiance;
                            }
                            else
                            {
                                uint _S1751 = insertBits_0(strata_2, b_8 + 1U, 5U, 5U);
                                uint _S1752 = insertBits_0(_S1751, 2U, 10U, 2U);
                                (&candidate_6)->path = _S1752;
                            }
                        }
                        Reservoir _S1753 = withEnd(candidate_6, 4U, b_8, _S1748);
                        offer(sel_4, _S1753, _S1748 * make_float3 (scale_5) / make_float3 (density_13));
                    }
                }
            }
            throughput_7 = throughput_6;
            density_14 = density_13;
        }
        if(scatter_2)
        {
            uint _S1754 = (fcptMaxBounces());
            _S1669 = b_8 <= _S1754;
        }
        else
        {
            _S1669 = false;
        }
        bool _S1755;
        bool wrong_side_0;
        bool _S1756;
        bool _S1757;
        bool _S1758;
        bool _S1759;
        bool straight_0;
        bool _S1760;
        bool _S1761;
        bool _S1762;
        bool _S1763;
        bool _S1764;
        bool collides_1;
        bool _S1765;
        bool _S1766;
        bool _S1767;
        bool _S1768;
        bool _S1769;
        bool _S1770;
        bool _S1771;
        bool _S1772;
        bool _S1773;
        bool _S1774;
        bool passes_2;
        bool is_inside_8;
        uint b_9;
        float3  reconnection_2;
        float3  throughput_9;
        float3  throughput_10;
        float3  throughput_11;
        float3  chain_throughput_3;
        float sky_pdf_4;
        float spread_5;
        float density_16;
        float density_17;
        if(_S1669)
        {
            if(replay_1)
            {
                viewed_2 = _S1623;
            }
            else
            {
                viewed_2 = false;
            }
            uint _S1775 = extractBits_0((&r_7)->path, 15U, 3U);
            uint _S1776 = extractBits_0((&r_7)->path, 18U, 3U);
            uint _S1777 = _slang_select(_S1622, _S1776,_S1775);
            float3  _S1778 = (&r_7)->dir;
            bool refracted_10 = _S1777 == 1U;
            SampleBSDF _S1779 = SampleBSDF_x24init_0(_S1339, _S1339, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_5 = _S1779;
            if(_S1585)
            {
                _S1670 = !_S1575;
            }
            else
            {
                _S1670 = false;
            }
            Facets facets_8;
            BSDFMaterial material_31;
            if(_S1670)
            {
                ClosurePick_0 _S1780 = closuresPick_0((&ray_3)->unit_direction, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, (&surface_11)->random_state);
                bool _S1781 = (_S1780.total_4) > 0.0f;
                if(_S1781)
                {
                    material_31 = _S1780.material_24;
                    facets_8 = _S1780.facets_4;
                }
                else
                {
                    material_31 = material_30;
                    facets_8 = facets_7;
                }
                sky_pdf_4 = _S1780.total_4;
            }
            else
            {
                material_31 = material_30;
                sky_pdf_4 = 1.0f;
                facets_8 = facets_7;
            }
            if(viewed_2)
            {
                uint _S1782 = extractBits_0((&r_7)->path, 22U, 1U);
                bool _S1783 = is_inside_7 != (_S1782 == 1U);
                if(_S1783)
                {
                    return _S1340;
                }
                bool _S1784 = _S1343 == 1U;
                if(_S1784)
                {
                    float3  _S1785 = (fcptHitPosition((_S1354)));
                    reconnection_2 = _S1785;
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
                    BSDFMaterial _S1786 = material_31;
                    bool _S1787 = isTranslucent_0(&_S1786);
                    if(_S1787)
                    {
                        refracted_9 = _S1777 == 0U;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        float3  _S1788 = (&surface_11)->smooth_n;
                        float3  _S1789 = (&r_7)->dir;
                        float3  _S1790 = reconnection_2 - (&ray_3)->origin;
                        float3  _S1791 = _slang_select(_S1784, _S1790,_S1789);
                        _S1671 = (dot_0(_S1788, _S1791) * _S1552) < 0.0f;
                    }
                    else
                    {
                        _S1671 = false;
                    }
                    refracted_9 = _S1671;
                }
                if(_S1784)
                {
                    float3  _S1792 = (&ray_3)->origin;
                    float _S1793 = (&surface_11)->geometry_offset;
                    float3  _S1794 = (&surface_11)->smooth_n;
                    float3  _S1795 = - (&surface_11)->smooth_n;
                    bool _S1796 = is_inside_7 != refracted_9;
                    float3  _S1797 = _slang_select(_S1796, _S1795,_S1794);
                    float3  _S1798 = reconnection_2 - (_S1792 + make_float3 (_S1793) * _S1797);
                    float3  _S1799 = ((((_S1798)) * make_float3(rnorm3df(((_S1798)).x, ((_S1798)).y, ((_S1798)).z))));
                    throughput_9 = _S1799;
                }
                else
                {
                    throughput_9 = _S1778;
                }
                bool _S1800 = !_S1575;
                if(_S1800)
                {
                    bool _S1801 = wrongSide_0(is_inside_7, refracted_9, throughput_9, (&surface_11)->geometry_n);
                    _S1671 = _S1801;
                }
                else
                {
                    _S1671 = false;
                }
                if(_S1671)
                {
                    return _S1340;
                }
                float3  _S1802 = reconnection_2;
                reconnection_2 = throughput_9;
                b_9 = _S1777;
                wrong_side_0 = false;
                throughput_9 = _S1802;
            }
            else
            {
                bool _S1803 = !_S1622;
                if(_S1803)
                {
                    if(_S1585)
                    {
                        refracted_9 = !_S1575;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        _S1671 = !(sky_pdf_4 > 0.0f);
                    }
                    else
                    {
                        _S1671 = false;
                    }
                    if(_S1671)
                    {
                        if(replay_1)
                        {
                            return _S1340;
                        }
                        b_9 = b_8;
                        path_done_0 = true;
                        viewed_0 = viewed_1;
                        width_3 = width_9;
                        layer_1 = layer_2;
                        passed_0 = passed_1;
                        throughput_3 = throughput_7;
                        density_11 = density_14;
                        is_inside_8 = is_inside_7;
                        chain_throughput_3 = chain_throughput_2;
                        reconnection_2 = reconnection_1;
                        sky_pdf_1 = sky_pdf_3;
                        spread_1 = spread_4;
                        passes_2 = passes_1;
                        uint _S1804 = b_9 + 1U;
                        raster_1 = _S1510;
                        b_5 = _S1804;
                        is_inside_5 = is_inside_8;
                        chain_throughput_1 = chain_throughput_3;
                        reconnection_0 = reconnection_2;
                        passes_0 = passes_2;
                        continue;
                    }
                    SampleBSDF bsdf_sampled_0;
                    if(_S1575)
                    {
                        SampleBSDF _S1805 = (fcptSampleHair(((&surface_11)->hair), (material_31.albedo), (material_31.specular_tint), ((&ray_3)->unit_direction), ((&surface_11)->random_state)));
                        bsdf_sampled_0 = _S1805;
                    }
                    else
                    {
                        SampleBSDF _S1806 = sampleBSDF((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_31, _S1582.x, _S1582.y, facets_8, (&surface_11)->random_state, _S1639);
                        bsdf_sampled_0 = _S1806;
                    }
                    if(_S1575)
                    {
                        _S1755 = !(((&bsdf_sampled_0)->pdf) > 0.0f);
                    }
                    else
                    {
                        _S1755 = false;
                    }
                    if(_S1755)
                    {
                        if(replay_1)
                        {
                            return _S1340;
                        }
                        b_9 = b_8;
                        path_done_0 = true;
                        viewed_0 = viewed_1;
                        width_3 = width_9;
                        layer_1 = layer_2;
                        passed_0 = passed_1;
                        throughput_3 = throughput_7;
                        density_11 = density_14;
                        is_inside_8 = is_inside_7;
                        chain_throughput_3 = chain_throughput_2;
                        reconnection_2 = reconnection_1;
                        sky_pdf_1 = sky_pdf_3;
                        spread_1 = spread_4;
                        passes_2 = passes_1;
                        uint _S1804 = b_9 + 1U;
                        raster_1 = _S1510;
                        b_5 = _S1804;
                        is_inside_5 = is_inside_8;
                        chain_throughput_1 = chain_throughput_3;
                        reconnection_0 = reconnection_2;
                        passes_0 = passes_2;
                        continue;
                    }
                    bool _S1807 = !_S1575;
                    if(_S1807)
                    {
                        bool _S1808 = wrongSide_0(is_inside_7, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n);
                        wrong_side_0 = _S1808;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        _S1756 = (material_31.transmission) > 0.0f;
                    }
                    else
                    {
                        _S1756 = false;
                    }
                    if(_S1756)
                    {
                        _S1757 = (material_31.roughness) > 0.0f;
                    }
                    else
                    {
                        _S1757 = false;
                    }
                    if(_S1757)
                    {
                        float _S1809 = _S1582.x;
                        float _S1810 = _S1582.y;
                        Facets _S1811 = drawFacets((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_31, (&bsdf_sampled_0)->random_state);
                        SampleBSDF _S1812 = sampleBSDF((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_31, _S1809, _S1810, _S1811, (&bsdf_sampled_0)->random_state, _S1639);
                        (&bsdf_sampled_0)->unit_direction = _S1812.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S1812.refracted;
                        (&bsdf_sampled_0)->throughput = _S1812.throughput;
                        (&bsdf_sampled_0)->lobe = _S1812.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S1813 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n)) * (&surface_11)->geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S1813;
                        }
                    }
                    if(_S1585)
                    {
                        _S1758 = _S1807;
                    }
                    else
                    {
                        _S1758 = false;
                    }
                    if(_S1758)
                    {
                        float3  _S1814 = (&bsdf_sampled_0)->throughput * make_float3 (sky_pdf_4);
                        (&bsdf_sampled_0)->throughput = _S1814;
                    }
                    uint _S1815 = (&bsdf_sampled_0)->lobe;
                    float3  _S1816 = (&bsdf_sampled_0)->unit_direction;
                    bool _S1817 = (&bsdf_sampled_0)->refracted;
                    lobe_5 = bsdf_sampled_0;
                    float _S1818 = (&bsdf_sampled_0)->pdf;
                    float _S1819 = _slang_select(wrong_side_0, 0.0f,_S1818);
                    (&lobe_5)->pdf = _S1819;
                    reconnection_2 = _S1816;
                    b_9 = _S1815;
                    refracted_9 = _S1817;
                }
                else
                {
                    reconnection_2 = _S1778;
                    b_9 = _S1777;
                    wrong_side_0 = false;
                    refracted_9 = refracted_10;
                }
                throughput_9 = reconnection_1;
            }
            if(viewed_2)
            {
                _S1671 = true;
            }
            else
            {
                _S1671 = _S1622;
            }
            if(_S1671)
            {
                if(_S1575)
                {
                    SampleBSDF _S1820 = (fcptConnectHair(((&surface_11)->hair), (material_31.albedo), (material_31.specular_tint), ((&ray_3)->unit_direction), (reconnection_2)));
                    lobe_5 = _S1820;
                }
                else
                {
                    bool _S1821 = !_S1585;
                    if(_S1821)
                    {
                        _S1755 = true;
                    }
                    else
                    {
                        _S1755 = sky_pdf_4 > 0.0f;
                    }
                    if(_S1755)
                    {
                        float3  _S1822 = (&ray_3)->unit_direction;
                        float3  _S1823 = negate_0(_S1822);
                        float _S1824 = sign_0(_S1552);
                        float3  _S1825 = (&surface_11)->smooth_n * make_float3 (_S1824);
                        float _S1826 = dot_0(_S1825, reconnection_2);
                        float _S1827 = material_31.roughness;
                        float _S1828 = _S1827 * _S1827;
                        AnisotropicFrame _S1829 = anisotropicFrame(material_31, _S1825);
                        SheenProfile _S1830 = sheenProfile(_S1823, _S1825, material_31);
                        CoatFrame _S1831 = coatFrame(material_31, _S1825);
                        float3  _S1832 = coatSeries(_S1831, material_31);
                        float3  _S1833 = reflectedHalf(_S1822, reconnection_2);
                        bool _S1834 = b_9 == 1U;
                        if(_S1834)
                        {
                            float3  _S1835 = refractedHalf(_S1822, reconnection_2, (&surface_11)->smooth_n, _S1582.x, _S1582.y);
                            throughput_10 = _S1835;
                        }
                        else
                        {
                            throughput_10 = _S1833;
                        }
                        Facets _S1836 = facets_8;
                        float3  _S1837 = facets_8.coat_h;
                        bool _S1838 = (dot_0(_S1837, _S1837)) > 0.0f;
                        float3  _S1839 = _slang_select(_S1838, _S1833,_S1339);
                        float _S1840 = _S1582.x;
                        float _S1841 = _S1582.y;
                        Weights _S1842 = lobeWeights(_S1822, _S1823, _S1825, facets_8.h, _S1836.coat_h, throughput_10, _S1839, _S1829, _S1830, _S1831, _S1832, material_31, _S1840, _S1841);
                        switch(b_9)
                        {
                        case 0U:
                            {
                                float _S1843 = diffusePDF(_S1826, (F32_abs((_S1552))), material_31, _S1842);
                                float3  _S1844 = diffuseBSDF(reconnection_2, _S1825, material_31, _S1842);
                                spread_5 = _S1843;
                                throughput_11 = _S1844;
                                break;
                            }
                        case 1U:
                            {
                                float _S1845 = dot_0(reconnection_2, throughput_10);
                                float _S1846 = vndfPDF(_S1823, throughput_10, _S1825, (F32_abs((_S1552))), _S1828, _S1829, _S1842.v_dot_h);
                                float _S1847 = refractPDF(_S1845, _S1846, _S1842, _S1840, _S1841);
                                float _S1848 = maskingG1(reconnection_2, _S1825, -1.0f, _S1828, _S1829);
                                float3  _S1849 = refractBSDF(_S1848, material_31, _S1842);
                                spread_5 = _S1847;
                                throughput_11 = _S1849;
                                break;
                            }
                        case 4U:
                            {
                                float _S1850 = sheenVelvetPDF(_S1826, (F32_abs((_S1552))), _S1842);
                                float3  _S1851 = sheenVelvetBSDF(reconnection_2, _S1823, _S1833, _S1825, material_31, _S1842);
                                spread_5 = _S1850;
                                throughput_11 = _S1851;
                                break;
                            }
                        case 5U:
                            {
                                float _S1852 = coatPDF(_S1823, _S1839, _S1831, _S1842);
                                float3  _S1853 = coatBSDF(_S1842);
                                spread_5 = _S1852;
                                throughput_11 = _S1853;
                                break;
                            }
                        case 6U:
                            {
                                ToonProfile _S1854 = toonProfile(_S1823, _S1825, material_31);
                                float _S1855 = toonPDF(reconnection_2, _S1825, _S1854, _S1842);
                                float3  _S1856 = toonBSDF(reconnection_2, _S1825, _S1854, _S1842);
                                spread_5 = _S1855;
                                throughput_11 = _S1856;
                                break;
                            }
                        default:
                            {
                                float _S1857 = vndfPDF(_S1823, throughput_10, _S1825, (F32_abs((_S1552))), _S1828, _S1829, _S1842.v_dot_h);
                                float _S1858 = reflectPDF(_S1857, _S1842);
                                float _S1859 = maskingG1(reconnection_2, _S1825, 1.0f, _S1828, _S1829);
                                float3  _S1860 = reflectBSDF(_S1859, _S1842);
                                spread_5 = _S1858;
                                throughput_11 = _S1860;
                                break;
                            }
                        }
                        bool _S1861 = spread_5 > 0.0f;
                        if(_S1861)
                        {
                            if(_S1585)
                            {
                                float3  lobe_throughput_0 = throughput_11 * make_float3 (sky_pdf_4);
                                chain_throughput_3 = lobe_throughput_0;
                            }
                            else
                            {
                                chain_throughput_3 = throughput_11;
                            }
                            SampleBSDF _S1862 = SampleBSDF_x24init_0(reconnection_2, chain_throughput_3, (&surface_11)->random_state, _S1834, b_9, spread_5);
                            lobe_5 = _S1862;
                        }
                    }
                }
            }
            bool _S1863 = b_9 == 0U;
            if(_S1863)
            {
                _S1755 = true;
            }
            else
            {
                _S1755 = b_9 == 4U;
            }
            if(_S1755)
            {
                _S1756 = true;
            }
            else
            {
                _S1756 = b_9 == 6U;
            }
            BSDFMaterial _S1864 = material_31;
            BSDFMaterial _S1865 = material_31;
            bool _S1866 = b_9 == 5U;
            float _S1867 = _slang_select(_S1866, _S1865.coat_roughness,_S1864.roughness);
            bool _S1868 = !_S1575;
            if(_S1868)
            {
                _S1757 = !_S1756;
            }
            else
            {
                _S1757 = false;
            }
            if(_S1757)
            {
                bool _S1869 = _S1867 == 0.0f;
                if(_S1869)
                {
                    _S1758 = true;
                }
                else
                {
                    bool _S1870 = b_9 == 1U;
                    if(_S1870)
                    {
                        _S1758 = (_S1582.x) == (_S1582.y);
                    }
                    else
                    {
                        _S1758 = false;
                    }
                }
            }
            else
            {
                _S1758 = false;
            }
            if(_S1868)
            {
                _S1759 = b_9 == 1U;
            }
            else
            {
                _S1759 = false;
            }
            if(_S1759)
            {
                straight_0 = (material_31.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_1)
            {
                _S1760 = _S1868;
            }
            else
            {
                _S1760 = false;
            }
            if(_S1760)
            {
                _S1761 = b_9 == 1U;
            }
            else
            {
                _S1761 = false;
            }
            if(_S1761)
            {
                _S1762 = (_S1582.x) == (_S1582.y);
            }
            else
            {
                _S1762 = false;
            }
            BSDFMaterial _S1871 = material_31;
            bool _S1872 = isTranslucent_0(&_S1871);
            if(_S1872)
            {
                _S1763 = _S1863;
            }
            else
            {
                _S1763 = false;
            }
            if(_S1763)
            {
                _S1764 = (dot_0(reconnection_2, (&surface_11)->geometry_n)) < 0.0f;
            }
            else
            {
                _S1764 = false;
            }
            bool _S1873 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1873)
            {
                if(_S1756)
                {
                    collides_1 = true;
                }
                else
                {
                    collides_1 = ((&lobe_5)->pdf * (&prev_1)->cos / ((&hit_3)->distance * (&hit_3)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                collides_1 = false;
            }
            bool _S1874 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1874)
            {
                if(_S1756)
                {
                    _S1765 = true;
                }
                else
                {
                    _S1765 = _S1867 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1765 = false;
            }
            bool _S1875 = _S1344 == 1U;
            if(_S1875)
            {
                _S1766 = true;
            }
            else
            {
                _S1766 = _S1344 == 2U;
            }
            bool _S1876 = environmentMapped_0();
            if(nee_3)
            {
                _S1767 = !_S1758;
            }
            else
            {
                _S1767 = false;
            }
            if(_S1767)
            {
                _S1768 = !wrong_side_0;
            }
            else
            {
                _S1768 = false;
            }
            if(_S1768)
            {
                _S1769 = ((&lobe_5)->pdf) > 0.0f;
            }
            else
            {
                _S1769 = false;
            }
            if(_S1769)
            {
                if(_S1622)
                {
                    _S1770 = collides_1;
                }
                else
                {
                    _S1770 = false;
                }
                if(_S1770)
                {
                    if(_S1766)
                    {
                        _S1771 = true;
                    }
                    else
                    {
                        if(_S1630)
                        {
                            _S1771 = _S1349;
                        }
                        else
                        {
                            _S1771 = false;
                        }
                        if(_S1771)
                        {
                            _S1772 = _S1876;
                        }
                        else
                        {
                            _S1772 = false;
                        }
                        _S1771 = _S1772;
                    }
                }
                else
                {
                    _S1771 = false;
                }
                if(_S1771)
                {
                    _S1772 = true;
                }
                else
                {
                    bool _S1877 = !_S1622;
                    if(_S1877)
                    {
                        uint _S1878 = (fcptMaxBounces());
                        _S1772 = b_8 < _S1878;
                    }
                    else
                    {
                        _S1772 = false;
                    }
                    if(_S1772)
                    {
                        bool _S1879 = !viewed_2;
                        if(_S1879)
                        {
                            _S1773 = true;
                        }
                        else
                        {
                            if(_S1765)
                            {
                                if(_S1766)
                                {
                                    _S1773 = true;
                                }
                                else
                                {
                                    bool _S1880 = _S1343 == 3U;
                                    if(_S1880)
                                    {
                                        _S1773 = _S1876;
                                    }
                                    else
                                    {
                                        _S1773 = false;
                                    }
                                }
                            }
                            else
                            {
                                _S1773 = false;
                            }
                        }
                    }
                    else
                    {
                        _S1773 = false;
                    }
                    _S1772 = _S1773;
                }
                _S1770 = _S1772;
            }
            else
            {
                _S1770 = false;
            }
            float _S1881 = (&lobe_5)->pdf;
            if(_S1585)
            {
                _S1771 = _S1868;
            }
            else
            {
                _S1771 = false;
            }
            if(_S1771)
            {
                _S1772 = _S1770;
            }
            else
            {
                _S1772 = false;
            }
            if(_S1772)
            {
                if(refracted_9)
                {
                    _S1773 = true;
                }
                else
                {
                    BSDFMaterial _S1882 = material_31;
                    bool _S1883 = isTranslucent_0(&_S1882);
                    if(_S1883)
                    {
                        _S1773 = _S1863;
                    }
                    else
                    {
                        _S1773 = false;
                    }
                    if(_S1773)
                    {
                        _S1774 = (dot_0((&surface_11)->smooth_n, reconnection_2) * _S1552) < 0.0f;
                    }
                    else
                    {
                        _S1774 = false;
                    }
                    _S1773 = _S1774;
                }
                float _S1884 = closuresDensity_0((&ray_3)->unit_direction, reconnection_2, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1582.x, _S1582.y, _S1773, (&surface_11)->random_state);
                spread_5 = _S1884;
            }
            else
            {
                spread_5 = _S1881;
            }
            if(nee_3)
            {
                _S1773 = !_S1758;
            }
            else
            {
                _S1773 = false;
            }
            if(_S1773)
            {
                _S1774 = !wrong_side_0;
            }
            else
            {
                _S1774 = false;
            }
            bool _S1885;
            if(_S1774)
            {
                float3  _S1886 = (&surface_11)->smooth_n;
                float3  _S1887 = - (&surface_11)->smooth_n;
                float3  _S1888 = _slang_select(_S1764, _S1887,_S1886);
                float3  _S1889 = (&ray_3)->origin;
                float3  _S1890 = (&surface_11)->smooth_n;
                float3  _S1891 = _slang_select(_S1579, _S1339,_S1890);
                NEEVertex _S1892 = NEEVertex_x24init_0(false, spread_5, _S1889, _S1891, (&ray_3)->origin + make_float3 ((&surface_11)->geometry_offset) * _S1888);
                nee_vertex_1 = _S1892;
            }
            else
            {
                if(_S1575)
                {
                    passes_2 = true;
                }
                else
                {
                    passes_2 = b_9 != 1U;
                }
                if(passes_2)
                {
                    _S1885 = true;
                }
                else
                {
                    _S1885 = (_S1582.x) != (_S1582.y);
                }
                if(_S1885)
                {
                    (&nee_vertex_1)->none = true;
                }
            }
            if(_S1622)
            {
                bool _S1893 = !collides_1;
                if(_S1893)
                {
                    return _S1340;
                }
                bool _S1894 = _S1344 != 1U;
                if(_S1894)
                {
                    passes_2 = _S1344 != 2U;
                }
                else
                {
                    passes_2 = false;
                }
                if(passes_2)
                {
                    if(_S1630)
                    {
                        path_done_0 = _S1349;
                    }
                    else
                    {
                        path_done_0 = false;
                    }
                    if(path_done_0)
                    {
                        float _S1895 = _slang_select(nee_3, spread_5,0.0f);
                        float _S1896 = escapeWeight_0(_S1895, (&r_7)->dir);
                        density_16 = _S1896;
                    }
                    else
                    {
                        density_16 = 1.0f;
                    }
                    return Shift_x24init_0(throughput_7 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf)) * (&r_7)->radiance * make_float3 (density_16) / make_float3 ((&r_7)->jac), density_14 * (&lobe_5)->pdf / (&r_7)->jac);
                }
                float3  _S1897 = throughput_7 * make_float3 ((&lobe_5)->pdf);
                float _S1898 = density_14 * (&lobe_5)->pdf;
                throughput_10 = _S1897;
                density_16 = _S1898;
            }
            else
            {
                throughput_10 = throughput_7;
                density_16 = density_14;
            }
            uint _S1899 = (fcptLayers((hit_3)));
            bool _S1900 = _S1899 > 1U;
            if(_S1900)
            {
                passes_2 = (b_9 == 1U) != passed_1;
            }
            else
            {
                passes_2 = false;
            }
            if(viewed_2)
            {
                _S1885 = passes_2;
            }
            else
            {
                _S1885 = false;
            }
            if(_S1885)
            {
                return _S1340;
            }
            bool _S1901;
            if(replay_1)
            {
                _S1901 = b_8 <= _S1353;
            }
            else
            {
                _S1901 = false;
            }
            bool _S1902;
            if(_S1901)
            {
                _S1902 = _S1551;
            }
            else
            {
                _S1902 = false;
            }
            bool _S1903;
            if(_S1902)
            {
                _S1903 = collides_1;
            }
            else
            {
                _S1903 = false;
            }
            bool _S1904;
            if(_S1903)
            {
                _S1904 = true;
            }
            else
            {
                if(viewed_2)
                {
                    _S1904 = !_S1765;
                }
                else
                {
                    _S1904 = false;
                }
            }
            if(_S1904)
            {
                return _S1340;
            }
            if(viewed_2)
            {
                float3  _S1905 = throughput_10 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf));
                float _S1906 = (&lobe_5)->pdf;
                throughput_11 = _S1905;
                density_17 = _S1906;
            }
            else
            {
                float3  _S1907 = throughput_10 * max_0((&lobe_5)->throughput, _S1339);
                throughput_11 = _S1907;
                density_17 = density_16;
            }
            bool _S1908;
            if(_S1594)
            {
                _S1908 = !_S1609;
            }
            else
            {
                _S1908 = false;
            }
            bool _S1909;
            if(_S1908)
            {
                _S1909 = _S1551;
            }
            else
            {
                _S1909 = false;
            }
            bool _S1910;
            if(_S1909)
            {
                _S1910 = collides_1;
            }
            else
            {
                _S1910 = false;
            }
            if(_S1910)
            {
                chain_1 = here_0;
                uint _S1911 = insertBits_0((&chain_1)->path, b_9, 18U, 3U);
                uint _S1912 = _slang_select(nee_3, 1U,0U);
                uint _S1913 = insertBits_0(_S1911, _S1912, 21U, 1U);
                (&chain_1)->path = _S1913;
                float _S1914 = (&chain_1)->jac * (&lobe_5)->pdf;
                (&chain_1)->jac = _S1914;
                (&chain_1)->dir = reconnection_2;
                chain_throughput_3 = throughput_11;
            }
            else
            {
                chain_throughput_3 = chain_throughput_2;
            }
            Vertex _S1915 = Vertex_x24init_0(_S1765, b_9, (&lobe_5)->pdf, (F32_abs((dot_0((&surface_11)->geometry_n, reconnection_2)))), is_inside_7);
            prev_1 = _S1915;
            bool _S1916 = b_9 == 1U;
            bool _S1917;
            if(_S1916)
            {
                _S1917 = (_S1582.x) == (_S1582.y);
            }
            else
            {
                _S1917 = false;
            }
            float sky_pdf_5 = _slang_select(_S1917, sky_pdf_3,spread_5);
            float _S1918 = _slang_select(_S1575, 0.0f,sky_pdf_5);
            float _S1919 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_5)->pdf))))), (3.14159274101257324f)));
            bool _S1920 = !_S1758;
            float _S1921 = _slang_select(_S1920, _S1919,0.0f);
            float _S1922 = spread_4 + _S1921;
            bool _S1923;
            if(refracted_9)
            {
                _S1923 = !_S1764;
            }
            else
            {
                _S1923 = false;
            }
            if(_S1923)
            {
                bool _S1924 = !is_inside_7;
                is_inside_8 = _S1924;
            }
            else
            {
                is_inside_8 = is_inside_7;
            }
            FKSurface _S1925 = surface_11;
            bool _S1926 = boundsVolume_0(&_S1925);
            bool _S1927;
            if(_S1926)
            {
                _S1927 = !passes_2;
            }
            else
            {
                _S1927 = false;
            }
            if(_S1927)
            {
                FKSurface faced_2 = surface_11;
                float3  _S1928 = (&surface_11)->geometry_n;
                float3  _S1929 = - (&surface_11)->geometry_n;
                float3  _S1930 = _slang_select(turned_1, _S1929,_S1928);
                (&faced_2)->geometry_n = _S1930;
                FKMedium _S1931 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S1932 = (fcptOutsideMedium((hit_3)));
                FKSurface _S1933 = faced_2;
                FKMedium _S1934 = _S1931;
                FKMedium _S1935 = _S1932;
                MediumSides _S1936 = mediumSides_0(&_S1933, &_S1934, filling_2, (&ray_3)->unit_direction, &_S1935);
                bool _S1937 = ((dot_0(reconnection_2, (&surface_11)->geometry_n)) > 0.0f) == ((dot_0((&surface_11)->geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S1938 = _slang_select(_S1937, _S1936.front.scatter,_S1936.behind.scatter);
                scatter_in_0 = _S1938;
                float3  _S1939 = scatter_in_0;
                float _S1940 = upsample(scatter_in_0, wavelength_15);
                float3  _S1941 = make_float3 (_S1940);
                float3  _S1942 = _slang_select(_S1617, _S1941,_S1939);
                scatter_in_0 = _S1942;
                float3  _S1943 = _slang_select(_S1937, _S1936.front.extinction,_S1936.behind.extinction);
                extinction_in_0 = _S1943;
                float3  _S1944 = extinction_in_0;
                float _S1945 = upsample(extinction_in_0, wavelength_15);
                float3  _S1946 = make_float3 (_S1945);
                float3  _S1947 = _slang_select(_S1617, _S1946,_S1944);
                extinction_in_0 = _S1947;
                float _S1948 = _slang_select(_S1937, _S1936.front.g,_S1936.behind.g);
                g_in_0 = _S1948;
                uint _S1949 = _S1936.fillings.x;
                uint _S1950 = _S1936.fillings.y;
                uint _S1951 = _slang_select(_S1937, _S1950,_S1949);
                bool _S1952 = (fcptVaryingUsed());
                uint _S1953 = _slang_select(_S1952, _S1951,4294967295U);
                filling_2 = _S1953;
            }
            (&ray_3)->unit_direction = reconnection_2;
            bool _S1954 = !passes_2;
            if(_S1954)
            {
                float _S1955 = (&surface_11)->geometry_offset;
                float _S1956 = _slang_select(straight_0, 0.0f,_S1955);
                float3  _S1957 = (&surface_11)->smooth_n;
                float3  _S1958 = - (&surface_11)->smooth_n;
                bool _S1959 = is_inside_8 != _S1764;
                float3  _S1960 = _slang_select(_S1959, _S1958,_S1957);
                float3  _S1961 = (&ray_3)->origin + make_float3 (_S1956) * _S1960;
                (&ray_3)->origin = _S1961;
            }
            throughput_10 = throughput_11;
            density_16 = density_17;
            viewed_2 = _S1762;
            reconnection_2 = throughput_9;
            sky_pdf_4 = _S1918;
            spread_5 = _S1922;
        }
        else
        {
            (&prev_1)->rough = false;
            (&prev_1)->pdf = 0.0f;
            throughput_10 = throughput_7;
            chain_throughput_3 = chain_throughput_2;
            density_16 = density_14;
            viewed_2 = viewed_1;
            passes_2 = passes_1;
            reconnection_2 = reconnection_1;
            is_inside_8 = is_inside_7;
            sky_pdf_4 = 0.0f;
            spread_5 = spread_4;
            straight_0 = false;
        }
        uint _S1962 = (fcptMaxBounces());
        bool _S1963 = b_8 >= _S1962;
        if(_S1963)
        {
            if(nee_3)
            {
                _S1670 = true;
            }
            else
            {
                _S1670 = !scatter_2;
            }
            if(_S1670)
            {
                refracted_9 = true;
            }
            else
            {
                uint _S1964 = (fcptMaxBounces());
                refracted_9 = b_8 > _S1964;
            }
            _S1670 = refracted_9;
        }
        else
        {
            _S1670 = false;
        }
        if(replay_1)
        {
            refracted_9 = _S1670;
        }
        else
        {
            refracted_9 = false;
        }
        if(refracted_9)
        {
            return _S1340;
        }
        if(_S1594)
        {
            if(collides_0)
            {
                float3  _S1965 = pathColor(throughput_10 * emission_1, spectral_weight_1, wavelength_15);
                Reservoir candidate_7 = chain_1;
                uint _S1966 = extractBits_0((&chain_1)->path, 10U, 2U);
                bool _S1967 = _S1966 == 1U;
                if(_S1967)
                {
                    float3  _S1968 = safeDivide(_S1965, chain_throughput_3);
                    (&candidate_7)->radiance = _S1968;
                }
                Reservoir _S1969 = withEnd(candidate_7, 2U, b_8, _S1965);
                offer(sel_4, _S1969, _S1965 * make_float3 (scale_5) / make_float3 (density_16));
            }
            if(collides_0)
            {
                _S1671 = true;
            }
            else
            {
                _S1671 = scatter_2;
            }
            if(_S1671)
            {
                float _S1970 = survivalProbability(abs_0(throughput_10), density_16);
                density_17 = _S1970;
            }
            else
            {
                density_17 = 1.0f;
            }
            if(_S1670)
            {
                _S1755 = true;
            }
            else
            {
                bool _S1971 = density_17 < 1.0f;
                if(_S1971)
                {
                    uint _S1972 = noiseAddress((&r_7)->seed, b_8);
                    Random _S1973 = draw(_S1972, 8U);
                    _S1755 = density_17 < (_S1973.value);
                }
                else
                {
                    _S1755 = false;
                }
            }
            if(_S1755)
            {
                b_9 = b_8;
                path_done_0 = true;
                viewed_0 = viewed_2;
                width_3 = width_9;
                layer_1 = layer_2;
                passed_0 = passed_1;
                throughput_3 = throughput_10;
                density_11 = density_16;
                sky_pdf_1 = sky_pdf_4;
                spread_1 = spread_5;
                uint _S1804 = b_9 + 1U;
                raster_1 = _S1510;
                b_5 = _S1804;
                is_inside_5 = is_inside_8;
                chain_throughput_1 = chain_throughput_3;
                reconnection_0 = reconnection_2;
                passes_0 = passes_2;
                continue;
            }
            float _S1974 = density_16 * density_17;
            density_17 = _S1974;
        }
        else
        {
            density_17 = density_16;
        }
        uint _S1975 = layer_2 ^ 1U;
        uint _S1976 = _slang_select(passes_2, _S1975,0U);
        if(passes_2)
        {
            (&prev_1)->rough = false;
            (&hit_3)->distance = 0.0f;
            b_9 = b_8;
            path_done_0 = path_done_1;
            viewed_0 = viewed_2;
            width_3 = width_9;
            layer_1 = _S1976;
            passed_0 = passes_2;
            throughput_3 = throughput_10;
            density_11 = density_17;
            sky_pdf_1 = sky_pdf_4;
            spread_1 = spread_5;
            passes_2 = false;
            uint _S1804 = b_9 + 1U;
            raster_1 = _S1510;
            b_5 = _S1804;
            is_inside_5 = is_inside_8;
            chain_throughput_1 = chain_throughput_3;
            reconnection_0 = reconnection_2;
            passes_0 = passes_2;
            continue;
        }
        if(straight_0)
        {
            _S1671 = true;
        }
        else
        {
            _S1671 = _S1575;
        }
        if(_S1671)
        {
            _S1755 = true;
        }
        else
        {
            _S1755 = collides_0;
        }
        bool _S1977 = !_S1755;
        if(_S1977)
        {
            hit_3 = _S1640;
        }
        FKRay _S1978 = ray_3;
        float _S1979 = distance_3(reconnection_2, (&ray_3)->origin) * 1.0010000467300415f;
        if(replay_1)
        {
            wrong_side_0 = _S1623;
        }
        else
        {
            wrong_side_0 = false;
        }
        if(wrong_side_0)
        {
            _S1756 = _S1343 == 1U;
        }
        else
        {
            _S1756 = false;
        }
        float _S1980 = _slang_select(_S1756, _S1979,4.294967296e+09f);
        FKHit _S1981 = (fcptTraverseInstanceBVH((_S1978), (_S1520), (_S1980), (!_S1575), (hit_3), (viewed_2)));
        hit_3 = _S1981;
        if(replay_1)
        {
            _S1757 = _S1623;
        }
        else
        {
            _S1757 = false;
        }
        if(_S1757)
        {
            _S1758 = _S1343 == 1U;
        }
        else
        {
            _S1758 = false;
        }
        if(_S1758)
        {
            _S1759 = ((&hit_3)->instance_index) == (_S1354.instance_index);
        }
        else
        {
            _S1759 = false;
        }
        if(_S1759)
        {
            _S1760 = ((&hit_3)->triangle_index) == (_S1354.triangle_index);
        }
        else
        {
            _S1760 = false;
        }
        if(_S1760)
        {
            (&hit_3)->uv = _S1354.uv;
            float _S1982 = distance_3(reconnection_2, (&ray_3)->origin);
            (&hit_3)->distance = _S1982;
        }
        if(replay_1)
        {
            _S1761 = _S1623;
        }
        else
        {
            _S1761 = false;
        }
        if(_S1761)
        {
            _S1762 = _S1343 == 3U;
        }
        else
        {
            _S1762 = false;
        }
        if(_S1762)
        {
            _S1763 = ((&hit_3)->instance_index) != 4294967295U;
        }
        else
        {
            _S1763 = false;
        }
        if(_S1763)
        {
            return _S1340;
        }
        Reservoir _S1983 = r_7;
        Reservoir _S1984 = chain_1;
        uint _S1985 = filling_2;
        for(;;)
        {
            bool _S1986 = (fcptVaryingUsed());
            if(_S1986)
            {
                _S1764 = _S1985 != 4294967295U;
            }
            else
            {
                _S1764 = false;
            }
            if(_S1764)
            {
                float _S1987 = (fcptMajorant((_S1985)));
                bool _S1988 = _S1987 > 0.0f;
                collides_1 = _S1988;
            }
            else
            {
                bool _S1989 = any_0(scatter_in_0 > make_float3 (0.0f));
                collides_1 = _S1989;
            }
            if(replay_1)
            {
                _S1765 = _S1623;
            }
            else
            {
                _S1765 = false;
            }
            if(_S1765)
            {
                _S1766 = _S1343 == 1U;
            }
            else
            {
                _S1766 = false;
            }
            if(_S1766)
            {
                _S1767 = collides_1;
            }
            else
            {
                _S1767 = false;
            }
            if(_S1767)
            {
                ended_0 = _S1340;
                sky_pdf_2 = sky_pdf_4;
                spread_2 = spread_5;
                width_4 = width_9;
                density_12 = density_17;
                throughput_9 = throughput_10;
                b_9 = b_8;
                _S1768 = true;
                break;
            }
            bool _S1990 = (&prev_1)->rough;
            if(_S1990)
            {
                _S1768 = !collides_1;
            }
            else
            {
                _S1768 = false;
            }
            (&prev_1)->rough = _S1768;
            uint _S1991 = b_8 + 320U;
            bool _S1992 = b_8 == 4294967295U;
            uint _S1993 = _slang_select(_S1992, 384U,_S1991);
            uint _S1994 = stream(_S1983.seed, _S1993);
            uint tracking_1 = _S1994;
            weight_2 = _S1360;
            glowed_0 = _S1339;
            b_9 = b_8;
            throughput_11 = throughput_10;
            density_12 = density_17;
            spread_2 = spread_5;
            width_4 = width_9;
            sky_pdf_2 = sky_pdf_4;
            for(;;)
            {
                if(((&hit_3)->instance_index) != 4294967295U)
                {
                }
                else
                {
                    _S1338 = int(2);
                    break;
                }
                float _S1995 = (&hit_3)->distance;
                if(_S1764)
                {
                    float3  _S1996 = (&ray_3)->origin;
                    float3  _S1997 = (&ray_3)->unit_direction;
                    float _S1998 = (&hit_3)->distance;
                    bool _S1999 = b_9 == 4294967295U;
                    uint _S2000 = _slang_select(_S1999, 0U,b_9);
                    uint _S2001 = (&prev_1)->lobe;
                    uint _S2002 = _slang_select(_S1999, 3U,_S2001);
                    float _S2003 = (fcptTrackMedium((_S1985), (_S1996), (_S1997), (_S1998), (&tracking_1), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S2000), (_S2002), (_S1999)));
                    spread_3 = _S2003;
                }
                else
                {
                    if(collides_1)
                    {
                        uint _S2004 = noiseAddress(_S1983.seed, b_9);
                        Random _S2005 = draw(_S2004, 10U);
                        float _S2006 = 3.0f * _S2005.value;
                        uint _S2007 = (U32_min((uint(_S2006)), (2U)));
                        float _S2008 = - (F32_log((1.0f - (_S2006 - float(_S2007))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S2007);
                        spread_3 = _S2008;
                    }
                    else
                    {
                        spread_3 = _S1995;
                    }
                }
                bool _S2009 = !(spread_3 < ((&hit_3)->distance));
                if(_S2009)
                {
                    _S1338 = int(2);
                    break;
                }
                fcptScattered((scatter_in_0), (extinction_in_0));
                if(_S1764)
                {
                    _S1769 = _S1594;
                }
                else
                {
                    _S1769 = false;
                }
                if(_S1769)
                {
                    uint _S2010 = b_9 + 1U;
                    uint _S2011 = (fcptMaxBounces());
                    _S1770 = _S2010 <= _S2011;
                }
                else
                {
                    _S1770 = false;
                }
                if(_S1770)
                {
                    float3  _S2012 = pathColor(throughput_11 * glowed_0, spectral_weight_1, wavelength_15);
                    float3  _S2013 = _S2012 / make_float3 (density_12);
                    float3  _S2014 = sel_4->glow + _S2013;
                    sel_4->glow = _S2014;
                }
                else
                {
                }
                glowed_0 = _S1339;
                uint b_10 = b_9 + 1U;
                uint _S2015 = (fcptMaxBounces());
                bool _S2016 = b_10 > _S2015;
                if(_S2016)
                {
                    _S1338 = int(1);
                    ended_0 = _S1340;
                    spread_3 = spread_2;
                    width_5 = width_4;
                    throughput_9 = throughput_11;
                    b_6 = b_10;
                    break;
                }
                float3  _S2017 = (&ray_3)->origin + make_float3 (spread_3) * (&ray_3)->unit_direction;
                (&ray_3)->origin = _S2017;
                bool _S2018 = !_S1764;
                if(_S2018)
                {
                    float3  _S2019 = flightWeight_0(scatter_in_0, extinction_in_0, spread_3, true);
                    float3  _S2020 = throughput_11 * _S2019;
                    throughput_9 = _S2020;
                }
                else
                {
                    if(_S1617)
                    {
                        float _S2021 = upsample(weight_2, wavelength_15);
                        float3  _S2022 = throughput_11 * make_float3 (_S2021);
                        throughput_9 = _S2022;
                    }
                    else
                    {
                        float3  _S2023 = throughput_11 * weight_2;
                        throughput_9 = _S2023;
                    }
                }
                uint _S2024 = stream(_S1983.seed, b_10 + 320U);
                tracking_1 = _S2024;
                weight_2 = _S1360;
                float width_12 = width_4 + spread_2 * spread_3;
                float _S2025 = spread_2 + 3.14159274101257324f;
                if(_S1594)
                {
                    _S1771 = true;
                }
                else
                {
                    bool _S2026 = b_10 == _S1353;
                    if(_S2026)
                    {
                        _S1771 = _S2018;
                    }
                    else
                    {
                        _S1771 = false;
                    }
                }
                float3  f_15;
                if(_S1771)
                {
                    float3  _S2027 = (&ray_3)->origin;
                    float3  _S2028 = (&ray_3)->unit_direction;
                    float3  _S2029 = (&ray_3)->unit_direction;
                    uint _S2030 = noiseAddress(_S1983.seed, b_10);
                    float3  _S2031 = extinction_in_0;
                    float3  _S2032 = extinction_in_0;
                    uint2  _S2033 = make_uint2 (_S1985);
                    float3  _S2034 = (&ray_3)->unit_direction;
                    uint _S2035 = arrivalLobe_0(b_10, (&prev_1)->lobe);
                    FKHit _S2036 = _S1640;
                    ShadowContext _S2037 = ShadowContext_x24init_0(_S2031, _S2032, _S2033, _S2034, b_10, _S2035, false, spread_3, width_12, &_S2036, false);
                    ShadowContext _S2038 = _S2037;
                    TreeSample _S2039 = sampleLightTree_0(_S2027, _S2028, _S2029, 0.0f, true, _S2030, &_S2038);
                    float _S2040 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S2039.dir));
                    uint _S2041 = (fcptMaxBounces());
                    bool _S2042 = b_10 < _S2041;
                    if(_S2042)
                    {
                        _S1772 = (_S2039.density) > 0.0f;
                    }
                    else
                    {
                        _S1772 = false;
                    }
                    float _S2043 = _slang_select(_S1772, _S2040,0.0f);
                    float3  _S2044 = throughput_9 * _S2039.radiance;
                    float _S2045 = powerHeuristic(_S2039.density, _S2043);
                    float3  _S2046 = pathColor(_S2044 * make_float3 (_S2040 * _S2045), spectral_weight_1, wavelength_15);
                    f_15 = _S2046;
                }
                else
                {
                    f_15 = _S1339;
                }
                if(replay_1)
                {
                    _S1772 = b_10 == _S1353;
                }
                else
                {
                    _S1772 = false;
                }
                if(_S1772)
                {
                    bool _S2047 = _S1343 == 2U;
                    if(_S2047)
                    {
                        float _S2048 = resamplingTarget(f_15);
                        _S1773 = _S2048 > 0.0f;
                    }
                    else
                    {
                        _S1773 = false;
                    }
                    if(_S1773)
                    {
                        Shift _S2049 = Shift_x24init_0(f_15, 1.0f);
                        _S1338 = int(1);
                        ended_0 = _S2049;
                        spread_3 = _S2025;
                        width_5 = width_12;
                        b_6 = b_10;
                        break;
                    }
                    _S1338 = int(1);
                    ended_0 = _S1340;
                    spread_3 = _S2025;
                    width_5 = width_12;
                    b_6 = b_10;
                    break;
                }
                if(replay_1)
                {
                    uint _S2050 = (fcptMaxBounces());
                    _S1773 = b_10 >= _S2050;
                }
                else
                {
                    _S1773 = false;
                }
                if(_S1773)
                {
                    _S1338 = int(1);
                    ended_0 = _S1340;
                    spread_3 = _S2025;
                    width_5 = width_12;
                    b_6 = b_10;
                    break;
                }
                if(_S1594)
                {
                    Reservoir candidate_8 = _S1984;
                    uint _S2051 = extractBits_0(_S1984.path, 24U, 8U);
                    uint _S2052 = insertBits_0(0U, _S2051, 24U, 8U);
                    uint _S2053 = extractBits_0(_S1984.path, 10U, 2U);
                    bool _S2054 = _S2053 == 1U;
                    if(_S2054)
                    {
                        float3  _S2055 = safeDivide(f_15, chain_throughput_3);
                        (&candidate_8)->radiance = _S2055;
                    }
                    else
                    {
                        uint _S2056 = insertBits_0(_S2052, b_10 + 1U, 5U, 5U);
                        uint _S2057 = insertBits_0(_S2056, 2U, 10U, 2U);
                        (&candidate_8)->path = _S2057;
                    }
                    Reservoir _S2058 = withEnd(candidate_8, 0U, b_10, f_15);
                    offer(sel_4, _S2058, f_15 * make_float3 (scale_5) / make_float3 (density_12));
                    float _S2059 = survivalProbability(abs_0(throughput_9), density_12);
                    uint _S2060 = (fcptMaxBounces());
                    bool _S2061 = b_10 >= _S2060;
                    if(_S2061)
                    {
                        _S1774 = true;
                    }
                    else
                    {
                        bool _S2062 = _S2059 < 1.0f;
                        if(_S2062)
                        {
                            uint _S2063 = noiseAddress(_S1983.seed, b_10);
                            Random _S2064 = draw(_S2063, 8U);
                            _S1774 = _S2059 < (_S2064.value);
                        }
                        else
                        {
                            _S1774 = false;
                        }
                    }
                    if(_S1774)
                    {
                        _S1338 = int(1);
                        ended_0 = _S1340;
                        spread_3 = _S2025;
                        width_5 = width_12;
                        b_6 = b_10;
                        break;
                    }
                    float _S2065 = density_12 * _S2059;
                    density_12 = _S2065;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S2066 = noiseAddress(_S1983.seed, b_10);
                float3  _S2067 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S2066, &phase_pdf_1);
                (&ray_3)->unit_direction = _S2067;
                NEEVertex _S2068 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_3)->origin, _S1339, (&ray_3)->origin);
                nee_vertex_1 = _S2068;
                Vertex _S2069 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_8);
                prev_1 = _S2069;
                float _S2070 = (&prev_1)->pdf;
                FKRay _S2071 = ray_3;
                FKHit _S2072 = (fcptTraverseInstanceBVH((_S2071), (true), (4.294967296e+09f), (false), (_S1640), (false)));
                hit_3 = _S2072;
                b_9 = b_10;
                throughput_11 = throughput_9;
                spread_2 = _S2025;
                width_4 = width_12;
                sky_pdf_2 = _S2070;
            }
            if(_S1338 != int(2))
            {
                spread_2 = spread_3;
                width_4 = width_5;
                b_9 = b_6;
                _S1768 = true;
                break;
            }
            ended_0 = _S1340;
            throughput_9 = throughput_11;
            _S1768 = false;
            break;
        }
        if(_S1768)
        {
            if(replay_1)
            {
                return ended_0;
            }
            path_done_0 = true;
            viewed_0 = viewed_2;
            width_3 = width_4;
            layer_1 = _S1976;
            passed_0 = passes_2;
            throughput_3 = throughput_9;
            density_11 = density_12;
            sky_pdf_1 = sky_pdf_2;
            spread_1 = spread_2;
            passes_2 = false;
            uint _S1804 = b_9 + 1U;
            raster_1 = _S1510;
            b_5 = _S1804;
            is_inside_5 = is_inside_8;
            chain_throughput_1 = chain_throughput_3;
            reconnection_0 = reconnection_2;
            passes_0 = passes_2;
            continue;
        }
        if(viewed_2)
        {
            _S1769 = b_9 == b_8;
        }
        else
        {
            _S1769 = false;
        }
        bool _S2073 = ((&hit_3)->instance_index) == 4294967295U;
        if(_S2073)
        {
            if(replay_1)
            {
                uint _S2074 = (fcptMaxBounces());
                _S1770 = b_9 > _S2074;
            }
            else
            {
                _S1770 = false;
            }
            if(_S1770)
            {
                _S1771 = !straight_0;
            }
            else
            {
                _S1771 = false;
            }
            if(_S1771)
            {
                return _S1340;
            }
            if(replay_1)
            {
                Reservoir _S2075 = r_7;
                Reservoir _S2076 = chain_1;
                FKRay _S2077 = ray_3;
                Vertex _S2078 = prev_1;
                NEEVertex _S2079 = nee_vertex_1;
                Shift _S2080 = escape_0(&_S2075, replay_1, _S1353, _S1343, _S1341, _S1344, scale_5, strata_2, &_S2076, chain_throughput_3, b_9, &_S2077, throughput_9, density_12, &_S2078, &_S2079, sky_pdf_2, spectral_weight_1, wavelength_15, sel_4);
                return _S2080;
            }
            uint _S2081 = (fcptMaxBounces());
            bool _S2082 = b_9 <= _S2081;
            if(_S2082)
            {
                _S1772 = true;
            }
            else
            {
                _S1772 = straight_0;
            }
            if(_S1772)
            {
                Reservoir _S2083 = r_7;
                Reservoir _S2084 = chain_1;
                FKRay _S2085 = ray_3;
                Vertex _S2086 = prev_1;
                NEEVertex _S2087 = nee_vertex_1;
                Shift _S2088 = escape_0(&_S2083, replay_1, _S1353, _S1343, _S1341, _S1344, scale_5, strata_2, &_S2084, chain_throughput_3, b_9, &_S2085, throughput_9, density_12, &_S2086, &_S2087, sky_pdf_2, spectral_weight_1, wavelength_15, sel_4);
            }
            path_done_0 = true;
            viewed_0 = _S1769;
            width_3 = width_4;
            layer_1 = _S1976;
            passed_0 = passes_2;
            throughput_3 = throughput_9;
            density_11 = density_12;
            sky_pdf_1 = sky_pdf_2;
            spread_1 = spread_2;
            passes_2 = false;
            uint _S1804 = b_9 + 1U;
            raster_1 = _S1510;
            b_5 = _S1804;
            is_inside_5 = is_inside_8;
            chain_throughput_1 = chain_throughput_3;
            reconnection_0 = reconnection_2;
            passes_0 = passes_2;
            continue;
        }
        FKHit _S2089 = hit_3;
        uint _S2090 = filling_2;
        float3  _S2091 = scatter_in_0;
        float3  _S2092 = extinction_in_0;
        float3  _S2093 = weight_2;
        float3  _S2094 = glowed_0;
        uint _S2095 = (fcptMaxBounces());
        bool _S2096 = b_9 >= _S2095;
        float3  _S2097 = _slang_select(_S2096, _S1339,_S2094);
        float3  _S2098 = (&ray_3)->origin + make_float3 (_S2089.distance) * (&ray_3)->unit_direction;
        (&ray_3)->origin = _S2098;
        bool _S2099 = (fcptVaryingUsed());
        if(_S2099)
        {
            _S1770 = _S2090 != 4294967295U;
        }
        else
        {
            _S1770 = false;
        }
        if(_S1770)
        {
            if(_S1594)
            {
                float3  _S2100 = pathColor(throughput_9 * _S2097, spectral_weight_1, wavelength_15);
                float3  _S2101 = _S2100 / make_float3 (density_12);
                float3  _S2102 = sel_4->glow + _S2101;
                sel_4->glow = _S2102;
            }
            else
            {
            }
            float3  _S2103 = throughput_9 * _S2093;
            throughput_11 = _S2103;
        }
        else
        {
            bool _S2104 = any_0(_S2092 > _S1339);
            if(_S2104)
            {
                float3  _S2105 = flightWeight_0(_S2091, _S2092, _S2089.distance, false);
                float3  _S2106 = throughput_9 * _S2105;
                throughput_11 = _S2106;
            }
            else
            {
                throughput_11 = throughput_9;
            }
        }
        float width_13 = width_4 + spread_2 * _S2089.distance;
        path_done_0 = path_done_1;
        viewed_0 = _S1769;
        width_3 = width_13;
        layer_1 = _S1976;
        passed_0 = passes_2;
        throughput_3 = throughput_11;
        density_11 = density_12;
        sky_pdf_1 = sky_pdf_2;
        spread_1 = spread_2;
        passes_2 = false;
        uint _S1804 = b_9 + 1U;
        raster_1 = _S1510;
        b_5 = _S1804;
        is_inside_5 = is_inside_8;
        chain_throughput_1 = chain_throughput_3;
        reconnection_0 = reconnection_2;
        passes_0 = passes_2;
    }
    return _S1340;
}

__device__ static const FixedArray<float, 4>  HAIR_TILTS_0 = { {
    -2.0f, 1.0f, 4.0f, 0.0f
} };
__device__ static const FixedArray<float, 4>  HAIR_WIDTHS_0 = { {
    1.0f, 0.5f, 2.0f, 2.0f
} };
static __device__ float3  tan_0(float3  x_20)
{
    float3  result_11;
    int i_27 = int(0);
    for(;;)
    {
        if(i_27 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_11, i_27) = (F32_tan((_slang_vector_get_element(x_20, i_27))));
        i_27 = i_27 + int(1);
    }
    return result_11;
}

static __device__ float3  acos_0(float3  x_21)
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
        *_slang_vector_get_element_ptr(&result_12, i_28) = (F32_acos((_slang_vector_get_element(x_21, i_28))));
        i_28 = i_28 + int(1);
    }
    return result_12;
}

__device__ Random normal_distribution(uint state_4)
{
    Random _S2107 = pcg(state_4);
    Random _S2108 = pcg(_S2107.state);
    float _S2109 = 6.28318548202514648f * _S2107.value;
    float _S2110 = (F32_sqrt((-2.0f * clamp_0((F32_log((_S2108.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S2108.state, _S2110 * (F32_cos((_S2109))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_5, float3  value_2)
{
    RandomSphere _S2111;
    (&_S2111)->state = state_5;
    (&_S2111)->value = value_2;
    return _S2111;
}

__device__ RandomSphere random_sphere(uint state_6)
{
    Random _S2112 = normal_distribution(state_6);
    Random _S2113 = normal_distribution(_S2112.state);
    Random _S2114 = normal_distribution(_S2113.state);
    float3  _S2115 = make_float3 (_S2112.value, _S2113.value, _S2114.value);
    float3  _S2116 = ((((_S2115)) * make_float3(rnorm3df(((_S2115)).x, ((_S2115)).y, ((_S2115)).z))));
    return RandomSphere_x24init_0(_S2114.state, _S2116);
}

__device__ float3  worldToTangent(float3  v_12, float3  n_16)
{
    float3  a_8 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S2117 = (F32_abs((dot_0(n_16, a_8)))) > 0.9999847412109375f;
    float3  a_9;
    if(_S2117)
    {
        float3  _S2118 = make_float3 (1.0f, 0.0f, 0.0f);
        a_9 = _S2118;
    }
    else
    {
        a_9 = a_8;
    }
    float3  _S2119 = cross_0(n_16, a_9);
    float3  _S2120 = ((((_S2119)) * make_float3(rnorm3df(((_S2119)).x, ((_S2119)).y, ((_S2119)).z))));
    float3  _S2121 = cross_0(n_16, _S2120);
    return make_float3 (dot_0(v_12, _S2120), dot_0(v_12, n_16), dot_0(v_12, _S2121));
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_17)
{
    float3  t_4;
    float3  _S2122 = p1_0 - p0_0;
    float3  _S2123 = p2_0 - p0_0;
    float2  _S2124 = uv1_0 - uv0_0;
    float2  _S2125 = uv2_0 - uv0_0;
    float _S2126 = _S2124.x;
    float _S2127 = _S2125.y;
    float _S2128 = _S2124.y;
    float _S2129 = _S2125.x;
    float _S2130 = _S2126 * _S2127 - _S2128 * _S2129;
    float _S2131 = 1.0f / _S2130;
    float3  t_5 = (_S2122 * make_float3 (_S2127) - _S2123 * make_float3 (_S2128)) * make_float3 (_S2131);
    float3  _S2132 = (_S2123 * make_float3 (_S2126) - _S2122 * make_float3 (_S2129)) * make_float3 (_S2131);
    for(;;)
    {
        float3  _S2133 = t_5 - n_17 * make_float3 (dot_0(n_17, t_5));
        bool _S2134 = (dot_0(_S2133, _S2133)) > 0.0f;
        if(_S2134)
        {
            float3  _S2135 = ((((_S2133)) * make_float3(rnorm3df(((_S2133)).x, ((_S2133)).y, ((_S2133)).z))));
            t_4 = _S2135;
            break;
        }
        float3  _S2136 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_17);
        float3  _S2137 = ((((_S2136)) * make_float3(rnorm3df(((_S2136)).x, ((_S2136)).y, ((_S2136)).z))));
        t_4 = _S2137;
        break;
    }
    bool _S2138 = (dot_0(cross_0(n_17, t_4), _S2132)) > 0.0f;
    if(_S2138)
    {
        float3  _S2139 = negate_0(t_4);
        t_4 = _S2139;
    }
    float3  _S2140 = cross_0(n_17, t_4);
    return makeMatrix<float, 3, 3> (t_4, _S2140, n_17);
}

__device__ float3  tangentToWorldNormalMap(float3  v_13, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_13, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_5, float3  uvw_0, float3  position_0)
{
    float3  _S2141 = t1_0 - t0_0;
    float3  _S2142 = t2_2 - t0_0;
    float3  _S2143 = t2_2 - t1_0;
    float _S2144 = (F32_min((length_0(_S2141)), ((F32_min((length_0(_S2142)), (length_0(_S2143)))))));
    float3  _S2145 = make_float3 (distance_3(position_0, t0_0), distance_3(position_0, t1_0), distance_3(position_0, t2_2));
    float3  _S2146 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S2147 = dot_0(geometry_n_5, _S2146);
    float3  _S2148 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S2149 = dot_0(geometry_n_5, _S2148);
    float3  _S2150 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S2151 = acos_0(min_1(abs_0(make_float3 (_S2147, _S2149, dot_0(geometry_n_5, _S2150))), make_float3 (1.0f)));
    float3  _S2152 = clamp_1(tan_0(_S2151), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_0(dot_0(_S2145 * _S2152, uvw_0), 0.0f, _S2144 * 0.125f);
}

__device__ bool passesLight(float transmission_2, float3  translucent_1)
{
    bool _S2153 = transmission_2 > 0.0f;
    bool _S2154;
    if(_S2153)
    {
        _S2154 = true;
    }
    else
    {
        float _S2155 = rgb_to_greyscale(translucent_1);
        _S2154 = _S2155 > 0.0f;
    }
    return _S2154;
}

__device__ Weights normalWeights(float3  in_dir_17, float3  n_18, BSDFMaterial material_32, float eta_i_14, float eta_o_13)
{
    float3  _S2156 = negate_0(in_dir_17);
    float _S2157 = sign_0(dot_0(n_18, _S2156));
    float3  _S2158 = n_18 * make_float3 (_S2157);
    CoatFrame _S2159 = coatFrame(material_32, _S2158);
    float3  _S2160 = make_float3 (0.0f);
    bool _S2161 = (material_32.coat) > 0.0f;
    float3  _S2162 = _slang_select(_S2161, _S2159.normal,_S2160);
    AnisotropicFrame _S2163 = anisotropicFrame(material_32, _S2158);
    SheenProfile _S2164 = sheenProfile(_S2156, _S2158, material_32);
    float3  _S2165 = coatSeries(_S2159, material_32);
    Weights _S2166 = lobeWeights(in_dir_17, _S2156, _S2158, _S2158, _S2162, _S2158, _S2162, _S2163, _S2164, _S2159, _S2165, material_32, eta_i_14, eta_o_13);
    return _S2166;
}

__device__ float stratifiedWavelengthU(uint pixel_2, uint n_19, float u_6)
{
    uint _S2167 = wavelengthStratum(pixel_2, n_19);
    return (float(_S2167) + u_6) / 128.0f;
}

__device__ float3  straightThrough(BSDFMaterial material_33)
{
    return make_float3 (material_33.transmission * (1.0f - material_33.metallic)) * sqrt_0(material_33.albedo);
}

__device__ float hairRow(float3  in_dir_18, float3  t_6, float3  out_dir_5, uint p_10, float w_21, float alpha_9, uint nt_0)
{
    uint _S2168 = p_10 % 4U;
    float _S2169 = w_21 * HAIR_WIDTHS_0[_S2168];
    float _S2170 = (F32_asin((clamp_0(dot_0(out_dir_5, t_6), -1.0f, 1.0f)))) - (F32_asin((clamp_0(dot_0(in_dir_18, t_6), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S2168] * alpha_9;
    return ((F32_asinh((_S2170 / _S2169))) / (F32_asinh((3.14159274101257324f / _S2169))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_19, float3  t_7, float3  out_dir_6, uint np_0)
{
    float3  _S2171 = worldToTangent(out_dir_6, t_7);
    float3  _S2172 = worldToTangent(in_dir_19, t_7);
    return (F32_frac((((F32_atan2((_S2171.z), (_S2171.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S2172.z), (1.17549435082228751e-38f - _S2172.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_20, float3  t_8, uint p_11, float row_0, float column_0, float w_22, float alpha_10, uint nt_1, uint np_1)
{
    float3  _S2173 = worldToTangent(in_dir_20, t_8);
    uint _S2174 = p_11 % 4U;
    float _S2175 = w_22 * HAIR_WIDTHS_0[_S2174];
    float _S2176 = (F32_asin((clamp_0(dot_0(in_dir_20, t_8), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S2174] * alpha_10 + _S2175 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S2175))))));
    float _S2177 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S2173.z), (1.17549435082228751e-38f - _S2173.x)));
    float _S2178 = (F32_cos((_S2176)));
    float3  _S2179 = tangentToWorld(make_float3 (_S2178 * (F32_cos((_S2177))), (F32_sin((_S2176))), _S2178 * (F32_sin((_S2177)))), t_8);
    return _S2179;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_20, BSDFMaterial material_34, float coverage_1)
{
    float3  _S2180 = make_float3 (0.0f);
    bool _S2181 = (material_34.ior) == 1.0f;
    float3  through_3;
    if(_S2181)
    {
        float3  _S2182 = straightThrough(material_34);
        through_3 = _S2182;
    }
    else
    {
        through_3 = _S2180;
    }
    CoatFrame _S2183 = coatFrame(material_34, n_20);
    bool _S2184 = (_S2183.ior) > 0.0f;
    if(_S2184)
    {
        float _S2185 = fresnel((F32_abs((dot_0(_S2183.normal, toward_1)))), 1.0f, _S2183.ior);
        float3  _S2186 = mix_0(make_float3 (1.0f), make_float3 (1.0f - _S2185) * material_34.coat_tint, material_34.coat);
        float3  through_4 = through_3 * _S2186;
        through_3 = through_4;
    }
    return through_3 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ SampleBSDF sampleClosures(float3  in_dir_21, float3  n_21, uint offset_7, uint count_8, float wavelength_18, float eta_i_15, float eta_o_14, uint random_init_1)
{
    ClosurePick_0 _S2187 = closuresPick_0(in_dir_21, n_21, offset_7, count_8, wavelength_18, random_init_1);
    float3  _S2188 = make_float3 (0.0f);
    SampleBSDF _S2189 = SampleBSDF_x24init_0(_S2188, _S2188, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S2189;
    bool _S2190 = !((_S2187.total_4) > 0.0f);
    if(_S2190)
    {
        return sample_1;
    }
    SampleBSDF _S2191 = sampleBSDF(in_dir_21, n_21, _S2187.material_24, eta_i_15, eta_o_14, _S2187.facets_4, random_init_1, make_float2 (0.0f));
    sample_1 = _S2191;
    float3  _S2192 = (&sample_1)->throughput * make_float3 (_S2187.total_4);
    (&sample_1)->throughput = _S2192;
    bool _S2193 = count_8 > 1U;
    bool _S2194;
    if(_S2193)
    {
        _S2194 = ((&sample_1)->pdf) > 0.0f;
    }
    else
    {
        _S2194 = false;
    }
    if(_S2194)
    {
        float density_18;
        float3  _S2195 = closuresBSDF(in_dir_21, (&sample_1)->unit_direction, n_21, offset_7, count_8, wavelength_18, eta_i_15, eta_o_14, (&sample_1)->refracted, random_init_1, &density_18);
        (&sample_1)->pdf = density_18;
    }
    return sample_1;
}

__device__ void offerShifted(Selection * sel_5, Reservoir r_8, Shift shifted_0, float mis_0)
{
    Reservoir candidate_9 = r_8;
    float3  _S2196 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_9)->f = _S2196;
    float _S2197 = r_8.jac * shifted_0.jac;
    (&candidate_9)->jac = _S2197;
    offer(sel_5, candidate_9, make_float3 (mis_0) * shifted_0.f * make_float3 (r_8.w));
    return;
}

__device__ float rayLight(FKLight light_5, float4  a_row_0, float4  b_row_0, FKRay ray_4, float max_len_1)
{
    float3  a_10 = float3 {a_row_0.x, a_row_0.y, a_row_0.z};
    float3  _S2198 = float3 {b_row_0.x, b_row_0.y, b_row_0.z};
    bool _S2199 = !((dot_0(a_10, a_10)) > 0.0f);
    bool _S2200;
    if(_S2199)
    {
        _S2200 = (a_row_0.w) > 0.0f;
    }
    else
    {
        _S2200 = false;
    }
    float3  a_11;
    float3  b_11;
    if(_S2200)
    {
        Matrix<float, 3, 3>  _S2201 = softDisk(light_5.position, light_5.variance, ray_4.origin);
        float3  _S2202 = _S2201.rows[int(1)] - _S2201.rows[int(0)];
        float3  _S2203 = _S2201.rows[int(2)] - _S2201.rows[int(0)];
        a_11 = _S2202;
        b_11 = _S2203;
    }
    else
    {
        a_11 = a_10;
        b_11 = _S2198;
    }
    float _S2204 = dot_0(a_11, a_11);
    bool _S2205 = !(_S2204 > 0.0f);
    if(_S2205)
    {
        FKRay _S2206 = ray_4;
        float _S2207 = raySphere_0(light_5.position, light_5.variance, &_S2206, max_len_1);
        return _S2207;
    }
    float3  _S2208 = cross_0(a_11, b_11);
    float _S2209 = dot_0(ray_4.unit_direction, _S2208);
    bool _S2210 = !(_S2209 > 0.0f);
    if(_S2210)
    {
        return 4.294967296e+09f;
    }
    float _S2211 = dot_0(light_5.position - ray_4.origin, _S2208) / _S2209;
    bool _S2212 = _S2211 > 0.0000152587890625f;
    if(_S2212)
    {
        _S2200 = _S2211 < max_len_1;
    }
    else
    {
        _S2200 = false;
    }
    bool _S2213 = !_S2200;
    if(_S2213)
    {
        return 4.294967296e+09f;
    }
    float3  _S2214 = ray_4.origin + make_float3 (_S2211) * ray_4.unit_direction - light_5.position;
    float _S2215 = dot_0(_S2214, a_11) / _S2204;
    float _S2216 = dot_0(_S2214, b_11) / dot_0(b_11, b_11);
    float2  _S2217 = make_float2 (_S2215, _S2216);
    float _S2218 = (F32_max((_S2215 * _S2215), (_S2216 * _S2216)));
    float _S2219 = dot_1(_S2217, _S2217);
    bool _S2220 = (a_row_0.w) > 0.0f;
    float _S2221 = _slang_select(_S2220, _S2219,_S2218);
    bool _S2222 = _S2221 <= 1.0f;
    float _S2223 = _slang_select(_S2222, _S2211,4.294967296e+09f);
    return _S2223;
}

__device__ float3  skyBSDF(float3  in_dir_22, float3  dir_17, FKSurface surface_12, BSDFMaterial material_35, float2  eta_4, bool is_inside_9, Facets facets_9, float pdf_7)
{
    FKSurface _S2224 = surface_12;
    BSDFMaterial _S2225 = material_35;
    Facets _S2226 = facets_9;
    FixedArray<float3 , 6>  terms_8;
    FixedArray<float, 6>  pdfs_10;
    float3  _S2227 = skyLobes_0(in_dir_22, dir_17, &_S2224, &_S2225, eta_4, is_inside_9, &_S2226, pdf_7, true, &terms_8, &pdfs_10);
    return _S2227;
}

__device__ Shift walk_regen_hook(Domain dom_5, Reservoir r_9, float scale_6, Selection * sel_6)
{
    Domain _S2228 = dom_5;
    Reservoir _S2229 = r_9;
    Shift _S2230 = walkPaths_0(&_S2228, &_S2229, false, scale_6, sel_6);
    return _S2230;
}

__device__ void restir_initial_regen_hook(uint3  global_invocation_id_1)
{
    restir_initial_regen_0(global_invocation_id_1);
    return;
}

__device__ uint noiseWhite(uint x_22, uint y_6, uint t_9, uint size_1)
{
    FixedArray<uint, 4>  ranks_0;
    uint i_29 = 0U;
    for(;;)
    {
        if(i_29 < 4U)
        {
        }
        else
        {
            break;
        }
        uint _S2231 = size_1 - 1U;
        uint _S2232 = (x_22 + size_1 / 2U) & _S2231;
        bool _S2233 = i_29 < 2U;
        uint _S2234 = _slang_select(_S2233, x_22,_S2232);
        uint l_5 = _S2234;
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
            uint _S2235 = hash(((r_10 ^ (t_9 << 16U)) ^ (k_18 << 28U)) ^ ((i_29 & 1U) << 31U));
            uint _S2236 = l_5 ^ (_S2235 & _S2231);
            uint k_19 = k_18 + 1U;
            l_5 = r_10;
            r_10 = _S2236;
            k_18 = k_19;
        }
        uint _S2237 = l_5 + r_10 * size_1;
        uint _S2238 = size_1 * size_1;
        bool _S2239 = _S2238 >= 65536U;
        if(_S2239)
        {
            uint _S2240 = _S2237 / (_S2238 / 65536U);
            ranks_0[i_29] = _S2240;
        }
        else
        {
            uint _S2241 = 65536U / _S2238;
            uint _S2242 = _S2237 * _S2241;
            ranks_0[i_29] = _S2242;
        }
        uint i_30 = i_29 + 1U;
        i_29 = i_30;
    }
    bool _S2243 = (ranks_0[int(0)]) == 65535U;
    bool _S2244;
    if(_S2243)
    {
        _S2244 = (ranks_0[int(1)]) == 65535U;
    }
    else
    {
        _S2244 = false;
    }
    bool _S2245 = (ranks_0[int(2)]) == 65535U;
    bool _S2246;
    if(_S2245)
    {
        _S2246 = (ranks_0[int(3)]) == 65535U;
    }
    else
    {
        _S2246 = false;
    }
    if(_S2244)
    {
        _S2244 = (ranks_0[int(3)]) != 65535U;
    }
    else
    {
        _S2244 = false;
    }
    if(_S2244)
    {
        _S2244 = true;
    }
    else
    {
        if(_S2246)
        {
            _S2244 = (ranks_0[int(1)]) != 65535U;
        }
        else
        {
            _S2244 = false;
        }
    }
    uint _S2247 = ranks_0[int(0)];
    uint _S2248 = ranks_0[int(1)];
    uint _S2249 = ranks_0[int(3)];
    uint _S2250 = _slang_select(_S2244, _S2249,_S2248);
    return _S2247 | (_S2250 << 16U);
}

__device__ uint3  noiseBlock(uint sweep_0, uint colour_0, uint block_0, uint size_2)
{
    uint _S2251 = hash(sweep_0 * 7919U + 1U);
    uint _S2252 = size_2 / 16U;
    uint _S2253 = block_0 % _S2252;
    uint _S2254 = block_0 / _S2252;
    uint _S2255 = _S2254 % _S2252;
    uint _S2256 = block_0 / (_S2252 * _S2252);
    uint3  _S2257 = make_uint3 (_S2253, _S2255, _S2256);
    uint3  _S2258 = make_uint3 (colour_0 & 1U, (colour_0 >> 1U) & 1U, colour_0 >> 2U);
    return _S2257 * make_uint3 (16U) + _S2258 * make_uint3 (8U) + make_uint3 (_S2251 & 7U, (_S2251 >> 3U) & 7U, (_S2251 >> 6U) & 7U);
}

#undef Matrix
