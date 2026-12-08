#define FK_WAVE 1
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

static __device__ bool all_0(bool2  x_2)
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
            result_0 = (bool((_slang_vector_get_element(x_2, i_0))));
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
    uint2  _S155 = (fcptEnvironmentMapSize());
    bool _S156 = all_0(_S155 > make_uint2 (1U));
    if(_S156)
    {
        float3  _S157 = (fcptEnvMapSample((dir_3), (depth_0), (lobe_0)));
        return _S157;
    }
    float3  _S158 = (fcptAmbient());
    return _S158;
}

static __device__ bool environmentMapped_0()
{
    uint2  _S159 = (fcptEnvironmentCdfSize());
    bool _S160 = !all_0(_S159 > make_uint2 (1U));
    if(_S160)
    {
        return false;
    }
    uint2  _S161 = (fcptEnvironmentMapSize());
    return all_0(_S161 > make_uint2 (1U));
}

static __device__ float clamp_0(float x_3, float minBound_0, float maxBound_0)
{
    return (F32_min(((F32_max((x_3), (minBound_0)))), (maxBound_0)));
}

static __device__ uint2  min_0(uint2  x_4, uint2  y_1)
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
        *_slang_vector_get_element_ptr(&result_1, i_1) = (U32_min((_slang_vector_get_element(x_4, i_1)), (_slang_vector_get_element(y_1, i_1))));
        i_1 = i_1 + int(1);
    }
    return result_1;
}

static __device__ float dot_1(float2  x_5, float2  y_2)
{
    return x_5.x * y_2.x + x_5.y * y_2.y;
}

static __device__ float length_1(float2  x_6)
{
    return (F32_sqrt((dot_1(x_6, x_6))));
}

static __device__ float environmentPdf_0(float3  dir_4)
{
    uint2  _S162 = (fcptEnvironmentCdfSize());
    uint2  _S163 = _S162 - make_uint2 (1U, 0U);
    float3  _S164 = skyFrame_0(dir_4);
    float2  _S165 = make_float2 ((F32_atan2((- _S164.z), (- _S164.x))) / 6.28318548202514648f + 0.5f, (F32_acos((clamp_0(_S164.y, -1.0f, 1.0f)))) / 3.14159274101257324f);
    float2  _S166 = make_float2 ((float)_S163.x, (float)_S163.y);
    float2  _S167 = _S165 * _S166;
    uint2  _S168 = make_uint2 ((uint)_S167.x, (uint)_S167.y);
    uint2  _S169 = min_0(_S168, _S163 - make_uint2 (1U));
    float4  _S170 = (fcptEnvironmentCdf((_S169)));
    float _S171 = _S170.y;
    uint _S172 = _S163.x;
    float4  _S173 = (fcptEnvironmentCdf((make_uint2 (_S172, _S169.y))));
    float _S174 = _S171 * _S173.y;
    return _S174 * float(_S172 * _S163.y) / (19.73921012878417969f * length_1(float2 {_S164.x, _S164.z}));
}

static __device__ float escapeWeight_0(float pdf_0, float3  dir_5)
{
    bool _S175 = pdf_0 <= 0.0f;
    bool _S176;
    if(_S175)
    {
        _S176 = true;
    }
    else
    {
        bool _S177 = environmentMapped_0();
        _S176 = !_S177;
    }
    if(_S176)
    {
        return 1.0f;
    }
    float _S178 = environmentPdf_0(dir_5);
    return pdf_0 / (pdf_0 + _S178);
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

__device__ uint hash(uint x_7)
{
    uint _S179 = x_7 * 747796405U + 2891336453U;
    uint _S180 = ((_S179 >> ((_S179 >> 28U) + 4U)) ^ _S179) * 277803737U;
    return (_S180 >> 22U) ^ _S180;
}

__device__ uint stream(uint seed_0, uint index_0)
{
    uint _S181 = hash(index_0);
    uint _S182 = hash(seed_0 ^ _S181);
    return _S182;
}

__device__ uint2  noiseOffset(uint k_0, uint size_0)
{
    return ((make_uint2 (k_0 * 3242174889U, k_0 * 2447445414U) >> make_uint2 (16U)) * make_uint2 (size_0)) >> make_uint2 (16U);
}

static __device__ uint noiseTexel_0(uint address_0, uint variable_0)
{
    uint _S183 = address_0 >> 22U;
    uint _S184 = _S183 / 32U;
    uint _S185 = (fkBlueNoiseSize());
    uint _S186 = variable_0 & 2147483647U;
    uint _S187 = stream(_S184, _S186);
    uint2  _S188 = make_uint2 (address_0 & 2047U, (address_0 >> 11U) & 2047U);
    uint2  _S189 = noiseOffset(_S186, _S185);
    uint2  _S190 = _S188 + _S189;
    uint2  _S191 = noiseOffset(4096U + _S184, _S185);
    uint2  _S192 = (_S190 + _S191 + make_uint2 (_S187, _S187 >> 16U)) & make_uint2 (_S185 - 1U);
    uint _S193 = (fkBlueNoise((_S192.x), (_S192.y), ((_S183 + ((_S184 * 2654435769U) >> 27U)) % 32U)));
    return _S193;
}

struct Random
{
    uint state;
    float value;
};

static __device__ Random Random_x24init_0(uint state_0, float value_0)
{
    Random _S194;
    (&_S194)->state = state_0;
    (&_S194)->value = value_0;
    return _S194;
}

__device__ Random pcg(uint state_1)
{
    uint _S195 = hash(state_1);
    float value_1 = float(_S195 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S195, value_1);
}

static __device__ float noiseValue_0(uint rank_0)
{
    return (float(rank_0 & 65535U) + 0.5f) / 6.5536e+04f;
}

__device__ __noinline__ float2  drawPair(uint address_1, uint variable_1)
{
    uint _S196 = noiseTexel_0(address_1, variable_1);
    bool _S197 = _S196 == 4294967295U;
    if(_S197)
    {
        uint _S198 = stream(address_1, variable_1);
        Random _S199 = pcg(_S198);
        Random _S200 = pcg(_S199.state);
        return make_float2 (_S199.value, _S200.value);
    }
    float _S201 = noiseValue_0(_S196);
    float _S202 = noiseValue_0(_S196 >> 16U);
    return make_float2 (_S201, _S202);
}

static __device__ SkySample SkySample_x24init_0(float3  dir_6, float3  radiance_0, float3  color_0, uint random_state_2)
{
    SkySample _S203;
    (&_S203)->dir = dir_6;
    (&_S203)->radiance = radiance_0;
    (&_S203)->color = color_0;
    (&_S203)->random_state = random_state_2;
    return _S203;
}

__device__ static const FixedArray<float, 243>  SPECTRAL_PRIMARIES_0 = { {
    0.028201999142766f, 9.99999997475242708e-07f, 0.97179698944091797f, 0.02820000052452087f, 0.0f, 0.97180002927780151f, 0.02819300070405006f, 0.0f, 0.97180700302124023f, 0.0281750001013279f, 0.0f, 0.9718250036239624f, 0.02813299931585789f, 0.0f, 0.97186702489852905f, 0.02804199978709221f, 0.0f, 0.9719579815864563f, 0.02786399982869625f, 0.0f, 0.97213602066040039f, 0.0275299996137619f, 0.0f, 0.9724699854850769f, 0.02692800015211105f, 0.0f, 0.97307199239730835f, 0.02592499926686287f, 0.0f, 0.97407501935958862f, 0.02444599941372871f, 0.0f, 0.97555398941040039f, 0.02258899994194508f, 0.0f, 0.97741097211837769f, 0.02068600058555603f, 0.0f, 0.97931402921676636f, 0.01939599961042404f, 0.0f, 0.98060399293899536f, 0.01972600072622299f, 0.0f, 0.9802740216255188f, 0.02305700071156025f, 0.0f, 0.97694301605224609f, 0.0282990001142025f, 0.00548999989405274f, 0.96621102094650269f, 0.02276800014078617f, 0.04560500010848045f, 0.93162697553634644f, 0.0118180001154542f, 0.11352799832820892f, 0.87465399503707886f, 0.00192399998195469f, 0.20037899911403656f, 0.79769700765609741f, 0.0f, 0.29692500829696655f, 0.70307499170303345f, 0.0f, 0.40064999461174011f, 0.5993499755859375f, 0.0f, 0.50742298364639282f, 0.49257698655128479f, 0.0f, 0.61289197206497192f, 0.38710799813270569f, 0.0f, 0.71311402320861816f, 0.28688600659370422f, 0.0f, 0.8042140007019043f, 0.1957859992980957f, 0.0f, 0.88220900297164917f, 0.11779099702835083f, 0.0f, 0.94313102960586548f, 0.05686900019645691f, 0.0f, 0.98336499929428101f, 0.01663500070571899f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99855601787567139f, 0.00144400005228817f, 0.0f, 0.97892600297927856f, 0.02107400074601173f, 0.03028500080108643f, 0.92923498153686523f, 0.04047999903559685f, 0.10447199642658234f, 0.84615302085876465f, 0.04937500134110451f, 0.21104000508785248f, 0.73897498846054077f, 0.04998499900102615f, 0.33820000290870667f, 0.61719298362731934f, 0.04460699856281281f, 0.47420701384544373f, 0.49019300937652588f, 0.03559999912977219f, 0.60847699642181396f, 0.3664110004901886f, 0.02511199936270714f, 0.73185497522354126f, 0.25317299365997314f, 0.01497200038284063f, 0.83687901496887207f, 0.15642799437046051f, 0.00669299997389317f, 0.91802400350570679f, 0.08053100109100342f, 0.00144499994348735f, 0.97194302082061768f, 0.02805699966847897f, 0.0f, 0.99879997968673706f, 0.00120000005699694f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999701976776123f, 9.99999997475242708e-07f, 1.99999999495048542e-06f, 0.99999499320983887f, 1.99999999495048542e-06f, 3.00000010611256585e-06f, 0.99999302625656128f, 1.99999999495048542e-06f, 4.99999987368937582e-06f, 0.99998897314071655f, 3.99999998990097083e-06f, 7.00000009601353668e-06f, 0.9999840259552002f, 6.00000021222513169e-06f, 0.00000999999974738f, 0.99997901916503906f, 0.0000079999999798f, 0.00001299999985349f, 0.99997401237487793f, 0.00000999999974738f, 0.0000159999999596f, 0.99997299909591675f, 0.00001200000042445f, 0.00001499999962107f, 0.99996697902679443f, 0.00001499999962107f, 0.00001800000063668f, 0.9999690055847168f, 0.00001499999962107f, 0.0000159999999596f, 0.9999619722366333f, 0.00001700000029814f, 0.00002099999983329f
} };
__device__ float upsample(float3  rgb_0, float wavelength_0)
{
    float _S204 = clamp_0((wavelength_0 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S205 = (U32_min((uint(_S204)), (79U)));
    uint _S206 = 3U * _S205;
    float3  _S207 = make_float3 (SPECTRAL_PRIMARIES_0[_S206], SPECTRAL_PRIMARIES_0[_S206 + 1U], SPECTRAL_PRIMARIES_0[_S206 + 2U]);
    float3  _S208 = make_float3 (SPECTRAL_PRIMARIES_0[_S206 + 3U], SPECTRAL_PRIMARIES_0[_S206 + 4U], SPECTRAL_PRIMARIES_0[_S206 + 5U]);
    return dot_0(rgb_0, _S207 + (_S208 - _S207) * make_float3 (_S204 - float(_S205)));
}

__device__ BSDFMaterial atWavelength(BSDFMaterial material_0, float wavelength_1)
{
    BSDFMaterial at_0 = material_0;
    float _S209 = upsample(material_0.albedo, wavelength_1);
    float3  _S210 = make_float3 (_S209);
    (&at_0)->albedo = _S210;
    float _S211 = upsample(material_0.emissive, wavelength_1);
    float3  _S212 = make_float3 (_S211);
    (&at_0)->emissive = _S212;
    float _S213 = upsample(material_0.absorption, wavelength_1);
    float3  _S214 = make_float3 (_S213);
    (&at_0)->absorption = _S214;
    float _S215 = upsample(material_0.specular_tint, wavelength_1);
    float3  _S216 = make_float3 (_S215);
    (&at_0)->specular_tint = _S216;
    float _S217 = upsample(material_0.translucent, wavelength_1);
    float3  _S218 = make_float3 (_S217);
    (&at_0)->translucent = _S218;
    float _S219 = upsample(material_0.sheen, wavelength_1);
    float3  _S220 = make_float3 (_S219);
    (&at_0)->sheen = _S220;
    float _S221 = upsample(material_0.coat_tint, wavelength_1);
    float3  _S222 = make_float3 (_S221);
    (&at_0)->coat_tint = _S222;
    return at_0;
}

__device__ BSDFMaterial pathMaterial(BSDFMaterial material_1, float wavelength_2)
{
    bool _S223 = wavelength_2 > 0.0f;
    BSDFMaterial at_1;
    if(_S223)
    {
        BSDFMaterial _S224 = atWavelength(material_1, wavelength_2);
        at_1 = _S224;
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

static __device__ float sign_0(float e_0)
{
    bool _S225 = e_0 < 0.0f;
    float _S226 = _slang_select(_S225, -1.0f,0.0f);
    bool _S227 = e_0 > 0.0f;
    float _S228 = _slang_select(_S227, 1.0f,_S226);
    return _S228;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S229;
    (&_S229)->tangent = tangent_0;
    (&_S229)->alphas = alphas_0;
    return _S229;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_2, float3  n_i_0)
{
    float3  _S230;
    float _S231 = material_2.roughness;
    float _S232 = _S231 * _S231;
    bool _S233 = (material_2.anisotropy) == 0.0f;
    bool _S234;
    if(_S233)
    {
        _S234 = true;
    }
    else
    {
        _S234 = !(_S232 > 0.0f);
    }
    if(_S234)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    for(;;)
    {
        float3  _S235 = material_2.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_2.tangent));
        bool _S236 = (dot_0(_S235, _S235)) > 0.0f;
        if(_S236)
        {
            float3  _S237 = ((((_S235)) * make_float3(rnorm3df(((_S235)).x, ((_S235)).y, ((_S235)).z))));
            _S230 = _S237;
            break;
        }
        float3  _S238 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
        float3  _S239 = ((((_S238)) * make_float3(rnorm3df(((_S238)).x, ((_S238)).y, ((_S238)).z))));
        _S230 = _S239;
        break;
    }
    float _S240 = 6.28318548202514648f * material_2.anisotropic_rotation;
    float _S241 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_2.anisotropy))))));
    float _S242 = 1.0f / _S241;
    bool _S243 = (material_2.anisotropy) < 0.0f;
    float _S244 = _slang_select(_S243, _S242,_S241);
    return AnisotropicFrame_x24init_0(_S230 * make_float3 ((F32_cos((_S240)))) + cross_0(n_i_0, _S230) * make_float3 ((F32_sin((_S240)))), make_float2 (_S232 / _S244, _S232 * _S244));
}

__device__ float3  anisotropicLocal(float3  w_0, float3  t_0, float3  n_2)
{
    return make_float3 (dot_0(w_0, t_0), dot_0(w_0, cross_0(n_2, t_0)), dot_0(w_0, n_2));
}

static __device__ float unshared_0(float x_9)
{
    return x_9;
}

__device__ float3  sampleGGXVNDF(float3  Ve_0, float alpha_0, float U1_0, float U2_0)
{
    float3  _S245 = make_float3 (alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z);
    float3  _S246 = ((((_S245)) * make_float3(rnorm3df(((_S245)).x, ((_S245)).y, ((_S245)).z))));
    float _S247 = _S246.x;
    float _S248 = _S246.y;
    float _S249 = _S247 * _S247 + _S248 * _S248;
    float3  _S250 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S251 = make_float3 (- _S248, _S247, 0.0f);
    float _S252 = (rsqrtf((_S249)));
    float3  _S253 = _S251 * make_float3 (_S252);
    bool _S254 = _S249 > 0.0f;
    float3  _S255 = _slang_select(_S254, _S253,_S250);
    float3  _S256 = cross_0(_S246, _S255);
    float _S257 = (F32_sqrt((U1_0)));
    float _S258 = 6.28318548202514648f * U2_0;
    float _S259 = _S257 * (F32_cos((_S258)));
    float t2_0 = _S257 * (F32_sin((_S258)));
    float _S260 = 0.5f * (1.0f + _S246.z);
    float t2_1 = (1.0f - _S260) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S259 * _S259)))))) + _S260 * t2_0;
    float3  _S261 = make_float3 (_S259) * _S255 + make_float3 (t2_1) * _S256;
    float _S262 = unshared_0(_S259);
    float _S263 = unshared_0(_S259);
    float3  _S264 = _S261 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S262 * _S263 - t2_1 * t2_1))))))) * _S246;
    float3  _S265 = make_float3 (alpha_0 * _S264.x, alpha_0 * _S264.y, (F32_max((0.0f), (_S264.z))));
    float3  _S266 = ((((_S265)) * make_float3(rnorm3df(((_S265)).x, ((_S265)).y, ((_S265)).z))));
    return _S266;
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_1, float3  n_i_1, float alpha_1, AnisotropicFrame frame_0, uint * random_state_3, uint first_1)
{
    float2  _S267 = drawPair(*random_state_3, first_1);
    bool _S268 = !((frame_0.alphas.x) > 0.0f);
    float3  tangent_1;
    float2  alphas_1;
    if(_S268)
    {
        float3  a_2 = make_float3 (0.0f, 1.0f, 0.0f);
        bool _S269 = (F32_abs((dot_0(n_i_1, a_2)))) > 0.9999847412109375f;
        if(_S269)
        {
            float3  _S270 = make_float3 (1.0f, 0.0f, 0.0f);
            tangent_1 = _S270;
        }
        else
        {
            tangent_1 = a_2;
        }
        float3  _S271 = cross_0(n_i_1, tangent_1);
        float3  _S272 = ((((_S271)) * make_float3(rnorm3df(((_S271)).x, ((_S271)).y, ((_S271)).z))));
        float2  _S273 = make_float2 (alpha_1);
        tangent_1 = _S272;
        alphas_1 = _S273;
    }
    else
    {
        tangent_1 = frame_0.tangent;
        alphas_1 = frame_0.alphas;
    }
    float3  _S274 = anisotropicLocal(v_1, tangent_1, n_i_1);
    float _S275 = alphas_1.x;
    float _S276 = alphas_1.y;
    float3  _S277 = sampleGGXVNDF(make_float3 (_S275 * _S274.x, _S276 * _S274.y, _S274.z), 1.0f, _S267.x, _S267.y);
    float3  _S278 = make_float3 (_S275 * _S277.x, _S276 * _S277.y, _S277.z);
    float3  _S279 = ((((_S278)) * make_float3(rnorm3df(((_S278)).x, ((_S278)).y, ((_S278)).z))));
    return make_float3 (_S279.x) * tangent_1 + make_float3 (_S279.y) * cross_0(n_i_1, tangent_1) + make_float3 (_S279.z) * n_i_1;
}

struct CoatFrame
{
    float3  normal;
    float alpha;
    float ior;
};

static __device__ CoatFrame CoatFrame_x24init_0(float3  normal_3, float alpha_2, float ior_0)
{
    CoatFrame _S280;
    (&_S280)->normal = normal_3;
    (&_S280)->alpha = alpha_2;
    (&_S280)->ior = ior_0;
    return _S280;
}

__device__ __forceinline__ CoatFrame coatFrame(BSDFMaterial material_3, float3  n_3)
{
    CoatFrame _S281 = CoatFrame_x24init_0(make_float3 (0.0f), 0.0f, 0.0f);
    bool _S282 = (material_3.coat) > 0.0f;
    CoatFrame frame_1;
    if(_S282)
    {
        float3  _S283 = material_3.coat_normal;
        bool _S284 = (dot_0(_S283, _S283)) > 0.0f;
        float3  n_c_0;
        if(_S284)
        {
            float3  _S285 = material_3.coat_normal;
            float3  _S286 = ((((_S285)) * make_float3(rnorm3df(((_S285)).x, ((_S285)).y, ((_S285)).z))));
            n_c_0 = _S286;
        }
        else
        {
            n_c_0 = n_3;
        }
        float _S287 = sign_0(dot_0(n_c_0, n_3));
        float _S288 = material_3.coat_roughness;
        CoatFrame _S289 = CoatFrame_x24init_0(n_c_0 * make_float3 (_S287), _S288 * _S288, (F32_max((material_3.coat_ior), (1.00999999046325684f))));
        frame_1 = _S289;
    }
    else
    {
        frame_1 = _S281;
    }
    return frame_1;
}

__device__ __forceinline__ float3  coatHalf(float3  v_2, CoatFrame coat_frame_0, uint random_state_4)
{
    bool _S290 = !((dot_0(coat_frame_0.normal, v_2)) > 0.0f);
    if(_S290)
    {
        return make_float3 (0.0f);
    }
    uint state_2 = random_state_4;
    float3  _S291 = sampleHalfVector(v_2, coat_frame_0.normal, coat_frame_0.alpha, AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f)), &state_2, 1U);
    return _S291;
}

static __device__ Facets Facets_x24init_0(float3  h_0, float3  coat_h_0)
{
    Facets _S292;
    (&_S292)->h = h_0;
    (&_S292)->coat_h = coat_h_0;
    return _S292;
}

__device__ __forceinline__ Facets drawFacets(float3  in_dir_0, float3  n_4, BSDFMaterial material_4, uint random_state_5)
{
    float3  _S293 = negate_0(in_dir_0);
    float _S294 = sign_0(dot_0(n_4, _S293));
    float3  _S295 = n_4 * make_float3 (_S294);
    uint state_3 = random_state_5;
    float _S296 = material_4.roughness;
    float _S297 = _S296 * _S296;
    AnisotropicFrame _S298 = anisotropicFrame(material_4, _S295);
    float3  _S299 = sampleHalfVector(_S293, _S295, _S297, _S298, &state_3, 0U);
    CoatFrame _S300 = coatFrame(material_4, _S295);
    float3  _S301 = coatHalf(_S293, _S300, random_state_5);
    return Facets_x24init_0(_S299, _S301);
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S302;
    (&_S302)->on = on_0;
    (&_S302)->albedo = albedo_0;
    return _S302;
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
    SheenProfile _S303 = SheenProfile_x24init_0(false, 0.0f);
    float _S304 = rgb_to_greyscale(material_5.sheen);
    bool _S305 = _S304 > 0.0f;
    SheenProfile profile_0;
    if(_S305)
    {
        float _S306 = clamp_0((F32_sqrt(((F32_max((dot_0(n_i_2, v_3)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S307 = (U32_min((uint(_S306)), (22U)));
        float _S308 = (F32_sqrt((0.05000000074505806f)));
        float _S309 = (F32_sqrt((0.00999999977648258f)));
        bool _S310 = (material_5.velvet) > 0.0f;
        float _S311 = _slang_select(_S310, _S309,_S308);
        float _S312 = (clamp_0((F32_sqrt(((F32_max((material_5.sheen_roughness), (0.0f)))))), _S311, 1.0f) - _S311) / (1.0f - _S311) * 23.0f;
        uint _S313 = (U32_min((uint(_S312)), (22U)));
        uint _S314 = _S307 * 24U + _S313;
        float _S315 = _S306 - float(_S307);
        float _S316 = _S312 - float(_S313);
        if(_S310)
        {
            uint _S317 = _S314 + 24U;
            float _S318 = VELVET_ALBEDO_0[_S314] + (VELVET_ALBEDO_0[_S317] - VELVET_ALBEDO_0[_S314]) * _S315;
            uint _S319 = _S314 + 1U;
            float _S320 = VELVET_ALBEDO_0[_S319] + (VELVET_ALBEDO_0[_S317 + 1U] - VELVET_ALBEDO_0[_S319]) * _S315;
            SheenProfile _S321 = SheenProfile_x24init_0(true, _S318 + (_S320 - _S318) * _S316);
            profile_0 = _S321;
        }
        else
        {
            uint _S322 = _S314 + 24U;
            float _S323 = SHEEN_ALBEDO_0[_S314] + (SHEEN_ALBEDO_0[_S322] - SHEEN_ALBEDO_0[_S314]) * _S315;
            uint _S324 = _S314 + 1U;
            float _S325 = SHEEN_ALBEDO_0[_S324] + (SHEEN_ALBEDO_0[_S322 + 1U] - SHEEN_ALBEDO_0[_S324]) * _S315;
            SheenProfile _S326 = SheenProfile_x24init_0(true, (F32_exp((_S323 + (_S325 - _S323) * _S316))));
            profile_0 = _S326;
        }
    }
    else
    {
        profile_0 = _S303;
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
    float3  _S327 = make_float3 (0.0f);
    bool _S328 = (coat_frame_1.ior) > 0.0f;
    float3  series_0;
    if(_S328)
    {
        float _S329 = coat_frame_1.ior * coat_frame_1.ior;
        float _S330 = _S329 * _S329;
        float _S331 = coat_frame_1.ior - 1.0f;
        float _S332 = coat_frame_1.ior + 1.0f;
        float _S333 = _S329 - 1.0f;
        float _S334 = _S329 + 1.0f;
        float _S335 = _S330 - 1.0f;
        float _S336 = _S334 * _S335;
        float _S337 = 0.5f + _S331 * (3.0f * coat_frame_1.ior + 1.0f) / (6.0f * _S332 * _S332) + _S329 * _S333 * _S333 / (_S334 * _S334 * _S334) * (F32_log((_S331 / _S332))) - 2.0f * _S329 * coat_frame_1.ior * (_S329 + 2.0f * coat_frame_1.ior - 1.0f) / _S336 + 8.0f * _S330 * (_S330 + 1.0f) / (_S336 * _S335) * (F32_log((coat_frame_1.ior)));
        float _S338 = 1.0f - (1.0f - _S337) / _S329;
        float3  _S339 = make_float3 (1.0f) - material_6.albedo;
        float3  _S340 = clamp_1(material_6.albedo + _S339 / make_float3 (21.0f) - (make_float3 (1.0f) - material_6.specular_tint) * (material_6.albedo + _S339 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S327, make_float3 (1.0f));
        float3  _S341 = mix_0(material_6.albedo, _S340, material_6.metallic);
        float3  _S342 = material_6.coat_tint;
        float3  _S343 = _S342 * _S342 * make_float3 (1.0f - _S338) / (make_float3 (1.0f) - _S341 * make_float3 (_S338));
        series_0 = _S343;
    }
    else
    {
        series_0 = _S327;
    }
    return series_0;
}

__device__ __forceinline__ float3  reflectedHalf(float3  in_dir_1, float3  out_dir_0)
{
    float3  _S344 = negate_0(in_dir_1);
    float3  _S345 = _S344 + out_dir_0;
    float3  _S346 = ((((_S345)) * make_float3(rnorm3df(((_S345)).x, ((_S345)).y, ((_S345)).z))));
    return _S346;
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
    float _S347 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S348 = eta_i_0 / eta_o_0 * _S347;
    bool _S349 = _S348 < 1.0f;
    float kr_0;
    if(_S349)
    {
        float _S350 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S348 * _S348))))));
        bool _S351 = eta_i_0 == eta_o_0;
        float _S352 = _slang_select(_S351, cos_theta_0,_S350);
        float _S353 = eta_o_0 * cos_theta_0;
        float _S354 = eta_i_0 * _S352;
        float _S355 = (_S353 - _S354) / (_S353 + _S354);
        float _S356 = eta_i_0 * cos_theta_0;
        float _S357 = eta_o_0 * _S352;
        float _S358 = (_S356 - _S357) / (_S356 + _S357);
        float _S359 = (_S355 * _S355 + _S358 * _S358) / 2.0f;
        kr_0 = _S359;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

static __device__ float3  refract_0(float3  i_4, float3  n_5, float eta_0)
{
    float _S360 = dot_0(n_5, i_4);
    float _S361 = 1.0f - eta_0 * eta_0 * (1.0f - _S360 * _S360);
    if(_S361 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_4 - make_float3 (eta_0 * _S360 + (F32_sqrt((_S361)))) * n_5;
}

static __device__ float3  reflect_0(float3  i_5, float3  n_6)
{
    return i_5 - make_float3 (2.0f * dot_0(n_6, i_5)) * n_6;
}

__device__ float anisotropicG1(float3  w_1, float2  alphas_2)
{
    float _S362 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S362 / (_S362 + length_0(make_float3 (alphas_2.x * w_1.x, alphas_2.y * w_1.y, _S362)));
}

__device__ float smithG1(float alpha_3, float n_dot_x_0)
{
    bool _S363 = !(alpha_3 > 0.0f);
    if(_S363)
    {
        return 1.0f;
    }
    float _S364 = alpha_3 * alpha_3;
    return 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S364 + (1.0f - _S364) * n_dot_x_0 * n_dot_x_0))));
}

__device__ float maskingG1(float3  l_0, float3  n_i_3, float side_0, float alpha_4, AnisotropicFrame frame_2)
{
    bool _S365 = (frame_2.alphas.x) > 0.0f;
    if(_S365)
    {
        float3  _S366 = anisotropicLocal(l_0, frame_2.tangent, n_i_3 * make_float3 (side_0));
        float _S367 = anisotropicG1(_S366, frame_2.alphas);
        return _S367;
    }
    float _S368 = smithG1(alpha_4, (F32_max((side_0 * dot_0(n_i_3, l_0)), (0.0f))));
    return _S368;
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
    HalfTerms_0 _S369;
    (&_S369)->v_dot_h_0 = v_dot_h_1;
    (&_S369)->refracted_1 = refracted_2;
    (&_S369)->F_dielectric_0 = F_dielectric_1;
    (&_S369)->G1_l_0 = G1_l_1;
    return _S369;
}

struct CoatLayer_0
{
    float3  coat_0;
    float3  up_0;
    float3  through_0;
};

static __device__ CoatLayer_0 CoatLayer_x24init_0(float3  coat_1, float3  up_1, float3  through_1)
{
    CoatLayer_0 _S370;
    (&_S370)->coat_0 = coat_1;
    (&_S370)->up_0 = up_1;
    (&_S370)->through_0 = through_1;
    return _S370;
}

__device__ __forceinline__ float coatFresnel(float3  in_dir_2, float3  v_4, float3  coat_h_1, CoatFrame coat_frame_2, float eta_i_1, bool behind_0)
{
    float _S371 = dot_0(coat_frame_2.normal, reflect_0(in_dir_2, coat_h_1));
    float _S372 = (F32_abs((dot_0(v_4, coat_h_1))));
    float _S373 = eta_i_1 / coat_frame_2.ior * (F32_sqrt(((F32_max((1.0f - _S372 * _S372), (0.0f))))));
    float _S374 = (F32_sqrt(((F32_max((1.0f - _S373 * _S373), (0.0f))))));
    float _S375 = _slang_select(behind_0, _S374,_S372);
    float _S376 = _slang_select(behind_0, coat_frame_2.ior,1.0f);
    float _S377 = _slang_select(behind_0, 1.0f,coat_frame_2.ior);
    float _S378 = fresnel(_S375, _S376, _S377);
    float _S379 = smithG1(coat_frame_2.alpha, _S371);
    float _S380 = _S378 * _S379;
    bool _S381 = _S371 > 0.0f;
    float _S382 = _slang_select(_S381, _S380,0.0f);
    return _S382;
}

static __device__ Weights Weights_x24init_0(float v_dot_h_2, float3  refracted_3, float3  F_0, float reflect_weight_0, float3  diffuse_weight_0, float3  refract_weight_0, float p_diffuse_0, float p_reflect_0, float p_refract_0, float p_sheen_velvet_0, float p_toon_0, float3  sheen_0, float3  toon_0, float3  coat_2, float p_coat_0, float translucent_share_0)
{
    Weights _S383;
    (&_S383)->v_dot_h = v_dot_h_2;
    (&_S383)->refracted = refracted_3;
    (&_S383)->F = F_0;
    (&_S383)->reflect_weight = reflect_weight_0;
    (&_S383)->diffuse_weight = diffuse_weight_0;
    (&_S383)->refract_weight = refract_weight_0;
    (&_S383)->p_diffuse = p_diffuse_0;
    (&_S383)->p_reflect = p_reflect_0;
    (&_S383)->p_refract = p_refract_0;
    (&_S383)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S383)->p_toon = p_toon_0;
    (&_S383)->sheen = sheen_0;
    (&_S383)->toon = toon_0;
    (&_S383)->coat = coat_2;
    (&_S383)->p_coat = p_coat_0;
    (&_S383)->translucent_share = translucent_share_0;
    return _S383;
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
    float _S384 = rgb_to_greyscale(material_7.translucent);
    float _S385 = rgb_to_greyscale(material_7.albedo);
    float _S386 = _S384 / (_S385 + _S384);
    bool _S387 = _S384 > 0.0f;
    float _S388 = _slang_select(_S387, _S386,0.0f);
    return _S388;
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_3, float3  v_5, float3  n_i_4, float3  h_1, float3  coat_h_2, float3  ggx_n_0, float3  coat_n_0, AnisotropicFrame frame_3, SheenProfile sheen_profile_0, CoatFrame coat_frame_3, float3  coat_series_0, BSDFMaterial material_8, float eta_i_2, float eta_o_1)
{
    float _S389 = (F32_min(((F32_sqrt((material_8.specular_level))) * (F32_abs((eta_i_2 - eta_o_1))) / (eta_i_2 + eta_o_1)), (0.9999847412109375f)));
    float _S390 = _S389 * _S389;
    float _S391 = (1.0f + _S389) / (1.0f - _S389);
    float3  _S392 = make_float3 (1.0f);
    float3  _S393 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  scale_0;
    if(sheen_profile_0.on)
    {
        float _S394 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S395 = make_float3 (1.0f) - material_8.sheen * make_float3 (_S394);
        float _S396 = rgb_to_greyscale(material_8.sheen);
        float _S397 = _S396 * _S394;
        float3  _S398 = material_8.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S397;
        sheen_1 = _S398;
        scale_0 = _S395;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S393;
        scale_0 = _S392;
    }
    float _S399 = (F32_abs((material_8.toon.x)));
    bool _S400 = _S399 > 0.0f;
    float toon_component_0;
    float3  toon_1;
    if(_S400)
    {
        float _S401 = (F32_min((_S399), (1.0f)));
        float3  scale_1 = scale_0 * make_float3 (1.0f - _S401);
        float _S402 = rgb_to_greyscale(material_8.albedo);
        float _S403 = _S401 * _S402;
        float3  _S404 = make_float3 (_S401) * material_8.albedo;
        toon_component_0 = _S403;
        toon_1 = _S404;
        scale_0 = scale_1;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S393;
    }
    bool _S405 = (material_8.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S405)
    {
        float _S406 = frame_3.alphas.x;
        float _S407 = (F32_sqrt(((F32_min((_S406), (frame_3.alphas.y))))));
        bool _S408 = _S406 > 0.0f;
        float _S409 = _slang_select(_S408, _S407,material_8.roughness);
        float _S410 = _S409 * _S409;
        float _S411 = (F32_pow((_S410), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S410) / (1.0f + 1.28094995021820068f * _S410);
        bool _S412 = _S410 > 0.0f;
        float _S413 = _slang_select(_S412, _S411,0.0f);
        float _S414 = clamp_0(dot_0(n_i_4, v_5), 0.0f, 1.0f);
        float _S415 = _S410 * _S409;
        float _S416 = (F32_min((1.00064504146575928f - _S409 * (0.00375499995425344f + _S414 * (-0.04133399948477745f + _S414 * (-0.90938502550125122f + _S414 * 0.35275399684906006f))) - _S410 * (0.27602800726890564f + _S414 * (1.27023398876190186f + _S414 * 0.04740000143647194f)) - _S415 * (0.31452900171279907f - _S414 * 0.34830701351165771f) + _S415 * _S409 * 0.27229699492454529f), (1.0f)));
        float3  _S417 = make_float3 (1.0f) - material_8.albedo;
        float3  _S418 = clamp_1(material_8.albedo + _S417 / make_float3 (21.0f) - (make_float3 (1.0f) - material_8.specular_tint) * (material_8.albedo + _S417 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S393, _S392);
        float3  _S419 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - _S418 * make_float3 (_S413)), make_float3 (1.0f / (F32_max((_S416), (0.0000152587890625f)))));
        rebounce_0 = _S419;
    }
    else
    {
        rebounce_0 = _S392;
    }
    float _S420 = dot_0(h_1, v_5);
    float _S421 = (F32_abs((_S420)));
    bool _S422 = eta_i_2 > eta_o_1;
    float _S423 = _slang_select(_S422, _S391,1.0f);
    float _S424 = _slang_select(_S422, 1.0f,_S391);
    float _S425 = fresnel(_S421, _S423, _S424);
    float _S426 = eta_i_2 * eta_i_2;
    float _S427 = eta_o_1 * eta_o_1;
    bool _S428 = (_S426 * (1.0f - _S420 * _S420)) >= _S427;
    float3  _S429 = material_8.specular_tint * make_float3 (_S390);
    float3  _S430 = make_float3 (1.0f) - _S429;
    float _S431 = 1.0f - _S390;
    float3  _S432 = _S429 + _S430 * make_float3 (_S425 - _S390) / make_float3 (_S431);
    float3  _S433 = _slang_select(_S428, _S392,_S432);
    bool _S434 = (material_8.transmission) > 0.0f;
    bool _S435;
    if(_S434)
    {
        _S435 = !_S428;
    }
    else
    {
        _S435 = false;
    }
    float3  refracted_4;
    if(_S435)
    {
        float _S436 = eta_i_2 / eta_o_1;
        float3  _S437 = refract_0(in_dir_3, h_1, _S436);
        float3  _S438 = ((((_S437)) * make_float3(rnorm3df(((_S437)).x, ((_S437)).y, ((_S437)).z))));
        refracted_4 = _S438;
    }
    else
    {
        refracted_4 = _S393;
    }
    float _S439 = 1.0f - material_8.metallic;
    float _S440 = (1.0f - material_8.transmission) * _S439;
    bool _S441 = _S440 > 0.0f;
    float G1_l_2;
    if(_S441)
    {
        float _S442 = material_8.roughness;
        float _S443 = maskingG1(reflect_0(in_dir_3, h_1), n_i_4, 1.0f, _S442 * _S442, frame_3);
        G1_l_2 = _S443;
    }
    else
    {
        G1_l_2 = 0.0f;
    }
    HalfTerms_0 _S444 = HalfTerms_x24init_0(_S420, refracted_4, _S433, G1_l_2);
    CoatLayer_0 _S445 = CoatLayer_x24init_0(_S393, _S392, _S392);
    bool _S446 = (dot_0(coat_h_2, coat_h_2)) > 0.0f;
    CoatLayer_0 layer_0;
    if(_S446)
    {
        float _S447 = coatFresnel(in_dir_3, v_5, coat_h_2, coat_frame_3, eta_i_2, _S422);
        float _S448 = material_8.coat * _S447;
        float3  _S449 = material_8.coat_tint;
        float3  _S450 = _S449 * _S449;
        float3  _S451 = _slang_select(_S422, _S450,_S392);
        float3  _S452 = make_float3 (_S448) * _S451;
        float _S453 = 1.0f - _S447;
        bool _S454 = !_S422;
        float3  _S455 = _slang_select(_S454, coat_series_0,_S392);
        float3  _S456 = mix_0(_S392, make_float3 (_S453) * _S455, material_8.coat);
        float3  _S457 = mix_0(_S392, make_float3 (_S453) * material_8.coat_tint, material_8.coat);
        CoatLayer_0 _S458 = CoatLayer_x24init_0(_S452, _S456, _S457);
        layer_0 = _S458;
    }
    else
    {
        layer_0 = _S445;
    }
    float3  _S459 = scale_0 * layer_0.coat_0;
    float _S460 = rgb_to_greyscale(_S459);
    float3  F_metal_0;
    if(_S405)
    {
        float _S461 = (F32_min(((F32_abs((_S444.v_dot_h_0)))), (1.0f)));
        float _S462 = 1.0f - _S461;
        float _S463 = _S462 * _S462;
        float3  _S464 = make_float3 (1.0f) - material_8.albedo;
        float3  _S465 = material_8.albedo + _S464 * make_float3 (0.46266436576843262f);
        float3  _S466 = clamp_1(material_8.albedo + _S464 * make_float3 (_S463) * make_float3 (_S463) * make_float3 (_S462) - (make_float3 (1.0f) - material_8.specular_tint) * _S465 * make_float3 (_S461) * make_float3 (_S463) * make_float3 (_S463) * make_float3 (_S463) * make_float3 (17.65138435363769531f), _S393, _S392);
        F_metal_0 = _S466;
    }
    else
    {
        F_metal_0 = _S393;
    }
    float3  _S467 = mix_0(_S444.F_dielectric_0, F_metal_0 * rebounce_0, material_8.metallic);
    CoatLayer_0 _S468 = layer_0;
    float3  F_1 = _S467 * scale_0 * layer_0.up_0;
    float _S469 = rgb_to_greyscale(F_1);
    float3  _S470 = make_float3 (_S440) * (make_float3 (1.0f) - _S444.F_dielectric_0 * make_float3 (_S444.G1_l_0)) * scale_0;
    float3  _S471 = _S470 * _S468.up_0;
    float _S472 = material_8.transmission * _S439;
    float3  _S473 = make_float3 (_S472) * (make_float3 (1.0f) - _S444.F_dielectric_0) * scale_0;
    CoatLayer_0 _S474 = layer_0;
    float3  _S475 = _S473 * layer_0.through_0;
    float _S476 = (F32_max((_S469), (0.0f)));
    float _S477 = rgb_to_greyscale(_S471);
    float _S478 = (F32_max((_S477), (0.0f)));
    float _S479 = rgb_to_greyscale(_S475);
    float _S480 = length_0(_S444.refracted_1);
    float _S481 = sign_0(_S480);
    float _S482 = (F32_max((_S479 * _S481), (0.0f)));
    float _S483 = _S476 + _S478 + _S482 + toon_component_0 + _S460;
    float _S484 = (F32_min((sheen_component_0), (1.0f)));
    bool _S485 = sheen_component_0 > 0.0f;
    if(_S485)
    {
        _S435 = !(_S483 > 0.0f);
    }
    else
    {
        _S435 = false;
    }
    float _S486 = _slang_select(_S435, 1.0f,_S484);
    float _S487 = (1.0f - _S486) / (F32_max((_S483), (0.0000152587890625f)));
    float _S488 = _S478 * _S487;
    float _S489 = _S476 * _S487;
    float _S490 = _S482 * _S487;
    Weights _S491 = Weights_x24init_0(_S444.v_dot_h_0, _S444.refracted_1, F_1, 1.0f, _S471, _S475, _S488, _S489, _S490, _S486, toon_component_0 * _S487, sheen_1, toon_1, _S459, _S460 * _S487, 0.0f);
    bool _S492 = any_0(ggx_n_0 != h_1);
    Weights leaving_0;
    if(_S492)
    {
        float _S493 = dot_0(ggx_n_0, v_5);
        float _S494 = (F32_abs((_S493)));
        float _S495 = _slang_select(_S422, _S391,1.0f);
        float _S496 = _slang_select(_S422, 1.0f,_S391);
        float _S497 = fresnel(_S494, _S495, _S496);
        bool _S498 = (_S426 * (1.0f - _S493 * _S493)) >= _S427;
        float3  _S499 = _S429 + _S430 * make_float3 (_S497 - _S390) / make_float3 (_S431);
        float3  _S500 = _slang_select(_S498, _S392,_S499);
        if(_S434)
        {
            _S435 = !_S498;
        }
        else
        {
            _S435 = false;
        }
        if(_S435)
        {
            float _S501 = eta_i_2 / eta_o_1;
            float3  _S502 = refract_0(in_dir_3, ggx_n_0, _S501);
            float3  _S503 = ((((_S502)) * make_float3(rnorm3df(((_S502)).x, ((_S502)).y, ((_S502)).z))));
            refracted_4 = _S503;
        }
        else
        {
            refracted_4 = _S393;
        }
        if(_S441)
        {
            float _S504 = material_8.roughness;
            float _S505 = maskingG1(reflect_0(in_dir_3, ggx_n_0), n_i_4, 1.0f, _S504 * _S504, frame_3);
            G1_l_2 = _S505;
        }
        else
        {
            G1_l_2 = 0.0f;
        }
        HalfTerms_0 _S506 = HalfTerms_x24init_0(_S493, refracted_4, _S500, G1_l_2);
        float _S507 = rgb_to_greyscale(_S459);
        if(_S405)
        {
            float _S508 = (F32_min(((F32_abs((_S506.v_dot_h_0)))), (1.0f)));
            float _S509 = 1.0f - _S508;
            float _S510 = _S509 * _S509;
            float3  _S511 = make_float3 (1.0f) - material_8.albedo;
            float3  _S512 = material_8.albedo + _S511 * make_float3 (0.46266436576843262f);
            float3  _S513 = clamp_1(material_8.albedo + _S511 * make_float3 (_S510) * make_float3 (_S510) * make_float3 (_S509) - (make_float3 (1.0f) - material_8.specular_tint) * _S512 * make_float3 (_S508) * make_float3 (_S510) * make_float3 (_S510) * make_float3 (_S510) * make_float3 (17.65138435363769531f), _S393, _S392);
            F_metal_0 = _S513;
        }
        else
        {
            F_metal_0 = _S393;
        }
        float3  _S514 = mix_0(_S506.F_dielectric_0, F_metal_0 * rebounce_0, material_8.metallic);
        float3  F_2 = _S514 * scale_0 * _S468.up_0;
        float _S515 = rgb_to_greyscale(F_2);
        float3  _S516 = make_float3 (_S440) * (make_float3 (1.0f) - _S506.F_dielectric_0 * make_float3 (_S506.G1_l_0)) * scale_0 * _S468.up_0;
        float3  _S517 = make_float3 (_S472) * (make_float3 (1.0f) - _S506.F_dielectric_0) * scale_0 * _S474.through_0;
        float _S518 = (F32_max((_S515), (0.0f)));
        float _S519 = rgb_to_greyscale(_S516);
        float _S520 = (F32_max((_S519), (0.0f)));
        float _S521 = rgb_to_greyscale(_S517);
        float _S522 = sign_0(length_0(_S506.refracted_1));
        float _S523 = (F32_max((_S521 * _S522), (0.0f)));
        float _S524 = _S518 + _S520 + _S523 + toon_component_0 + _S507;
        if(_S485)
        {
            _S435 = !(_S524 > 0.0f);
        }
        else
        {
            _S435 = false;
        }
        float _S525 = _slang_select(_S435, 1.0f,_S484);
        float _S526 = (1.0f - _S525) / (F32_max((_S524), (0.0000152587890625f)));
        float _S527 = _S520 * _S526;
        float _S528 = _S518 * _S526;
        float _S529 = _S523 * _S526;
        Weights _S530 = Weights_x24init_0(_S506.v_dot_h_0, _S506.refracted_1, F_2, 1.0f, _S516, _S517, _S527, _S528, _S529, _S525, toon_component_0 * _S526, sheen_1, toon_1, _S459, _S507 * _S526, 0.0f);
        leaving_0 = _S530;
    }
    else
    {
        leaving_0 = _S491;
    }
    bool _S531 = any_0(coat_n_0 != coat_h_2);
    if(_S531)
    {
        _S435 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
    }
    else
    {
        _S435 = false;
    }
    Weights coated_0;
    if(_S435)
    {
        bool _S532 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
        if(_S532)
        {
            float _S533 = coatFresnel(in_dir_3, v_5, coat_n_0, coat_frame_3, eta_i_2, _S422);
            float _S534 = material_8.coat * _S533;
            float3  _S535 = material_8.coat_tint;
            float3  _S536 = _S535 * _S535;
            float3  _S537 = _slang_select(_S422, _S536,_S392);
            float3  _S538 = make_float3 (_S534) * _S537;
            float _S539 = 1.0f - _S533;
            bool _S540 = !_S422;
            float3  _S541 = _slang_select(_S540, coat_series_0,_S392);
            float3  _S542 = mix_0(_S392, make_float3 (_S539) * _S541, material_8.coat);
            float3  _S543 = mix_0(_S392, make_float3 (_S539) * material_8.coat_tint, material_8.coat);
            CoatLayer_0 _S544 = CoatLayer_x24init_0(_S538, _S542, _S543);
            layer_0 = _S544;
        }
        else
        {
            layer_0 = _S445;
        }
        float3  _S545 = scale_0 * layer_0.coat_0;
        float _S546 = rgb_to_greyscale(_S545);
        if(_S405)
        {
            float _S547 = (F32_min(((F32_abs((_S444.v_dot_h_0)))), (1.0f)));
            float _S548 = 1.0f - _S547;
            float _S549 = _S548 * _S548;
            float3  _S550 = make_float3 (1.0f) - material_8.albedo;
            float3  _S551 = material_8.albedo + _S550 * make_float3 (0.46266436576843262f);
            float3  _S552 = clamp_1(material_8.albedo + _S550 * make_float3 (_S549) * make_float3 (_S549) * make_float3 (_S548) - (make_float3 (1.0f) - material_8.specular_tint) * _S551 * make_float3 (_S547) * make_float3 (_S549) * make_float3 (_S549) * make_float3 (_S549) * make_float3 (17.65138435363769531f), _S393, _S392);
            F_metal_0 = _S552;
        }
        else
        {
            F_metal_0 = _S393;
        }
        float3  _S553 = mix_0(_S444.F_dielectric_0, F_metal_0 * rebounce_0, material_8.metallic);
        CoatLayer_0 _S554 = layer_0;
        float3  F_3 = _S553 * scale_0 * layer_0.up_0;
        float _S555 = rgb_to_greyscale(F_3);
        float3  _S556 = _S470 * _S554.up_0;
        float3  _S557 = _S473 * layer_0.through_0;
        float _S558 = (F32_max((_S555), (0.0f)));
        float _S559 = rgb_to_greyscale(_S556);
        float _S560 = (F32_max((_S559), (0.0f)));
        float _S561 = rgb_to_greyscale(_S557);
        float _S562 = sign_0(_S480);
        float _S563 = (F32_max((_S561 * _S562), (0.0f)));
        float _S564 = _S558 + _S560 + _S563 + toon_component_0 + _S546;
        if(_S485)
        {
            _S435 = !(_S564 > 0.0f);
        }
        else
        {
            _S435 = false;
        }
        float _S565 = _slang_select(_S435, 1.0f,_S484);
        float _S566 = (1.0f - _S565) / (F32_max((_S564), (0.0000152587890625f)));
        float _S567 = _S560 * _S566;
        float _S568 = _S558 * _S566;
        float _S569 = _S563 * _S566;
        Weights _S570 = Weights_x24init_0(_S444.v_dot_h_0, _S444.refracted_1, F_3, 1.0f, _S556, _S557, _S567, _S568, _S569, _S565, toon_component_0 * _S566, sheen_1, toon_1, _S545, _S546 * _S566, 0.0f);
        coated_0 = _S570;
    }
    else
    {
        coated_0 = _S491;
    }
    float _S571 = translucentShare(material_8);
    return Weights_x24init_0(leaving_0.v_dot_h, leaving_0.refracted, leaving_0.F, leaving_0.reflect_weight, _S491.diffuse_weight, leaving_0.refract_weight, _S491.p_diffuse, leaving_0.p_reflect, leaving_0.p_refract, _S491.p_sheen_velvet, _S491.p_toon, sheen_1, toon_1, coated_0.coat, coated_0.p_coat, _S571);
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_9, Weights w_2)
{
    float _S572 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S573 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S574 = 1.0f - w_2.translucent_share;
    bool _S575 = n_i_dot_l_0 < 0.0f;
    float _S576 = _slang_select(_S575, w_2.translucent_share,_S574);
    float _S577 = _S573 * _S576;
    bool _S578 = (w_2.translucent_share) > 0.0f;
    float _S579 = _slang_select(_S578, _S577,_S572);
    bool _S580 = n_i_dot_v_0 > 0.0f;
    float _S581 = _slang_select(_S580, _S579,0.0f);
    return _S581;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_1, float3  n_i_5, BSDFMaterial material_10, Weights w_3)
{
    bool _S582 = (dot_0(n_i_5, l_1)) < 0.0f;
    float3  _S583 = _slang_select(_S582, material_10.translucent,material_10.albedo);
    float _S584 = 1.0f - w_3.translucent_share;
    float _S585 = _slang_select(_S582, w_3.translucent_share,_S584);
    float3  _S586 = _S583 / make_float3 (_S585);
    bool _S587 = (w_3.translucent_share) > 0.0f;
    float3  _S588 = _slang_select(_S587, _S586,material_10.albedo);
    return w_3.diffuse_weight * _S588 / make_float3 (w_3.p_diffuse);
}

__device__ float anisotropicD(float3  h_2, float2  alphas_3)
{
    float _S589 = alphas_3.x;
    float _S590 = h_2.x / _S589;
    float _S591 = alphas_3.y;
    float _S592 = h_2.y / _S591;
    float _S593 = h_2.z;
    float _S594 = _S590 * _S590 + _S592 * _S592 + _S593 * _S593;
    return 1.0f / (F32_max((3.14159274101257324f * _S589 * _S591 * _S594 * _S594), (1.17549435082228751e-38f)));
}

__device__ float trowbridgeReitz(float alpha_5, float n_dot_h_0)
{
    float _S595 = alpha_5 * alpha_5;
    float _S596 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S595 * n_dot_h_0 * n_dot_h_0;
    return _S595 / (F32_max((3.14159274101257324f * _S596 * _S596), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_6, float3  h_3, float3  n_i_6, float n_i_dot_v_1, float alpha_6, AnisotropicFrame frame_4, float v_dot_h_3)
{
    float _S597 = dot_0(n_i_6, h_3);
    bool _S598 = (frame_4.alphas.x) > 0.0f;
    bool _S599;
    if(_S598)
    {
        float3  _S600 = anisotropicLocal(v_6, frame_4.tangent, n_i_6);
        float _S601 = anisotropicG1(_S600, frame_4.alphas);
        float3  _S602 = anisotropicLocal(h_3, frame_4.tangent, n_i_6);
        float _S603 = anisotropicD(_S602, frame_4.alphas);
        float _S604 = _S601 * _S603;
        float _S605 = _S604 * v_dot_h_3 / n_i_dot_v_1;
        bool _S606 = v_dot_h_3 > 0.0f;
        if(_S606)
        {
            _S599 = _S597 > 0.0f;
        }
        else
        {
            _S599 = false;
        }
        if(_S599)
        {
            _S599 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S599 = false;
        }
        float _S607 = _slang_select(_S599, _S605,0.0f);
        return _S607;
    }
    float _S608 = smithG1(alpha_6, n_i_dot_v_1);
    float _S609 = _S608 * v_dot_h_3;
    float _S610 = trowbridgeReitz(alpha_6, _S597);
    float _S611 = _S609 * _S610 / n_i_dot_v_1;
    bool _S612 = alpha_6 > 0.0f;
    if(_S612)
    {
        _S599 = v_dot_h_3 > 0.0f;
    }
    else
    {
        _S599 = false;
    }
    if(_S599)
    {
        _S599 = _S597 > 0.0f;
    }
    else
    {
        _S599 = false;
    }
    if(_S599)
    {
        _S599 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S599 = false;
    }
    float _S613 = _slang_select(_S599, _S611,0.0f);
    return _S613;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_0, Weights w_4, float eta_i_3, float eta_o_2)
{
    float _S614 = eta_i_3 * w_4.v_dot_h + eta_o_2 * l_dot_h_0;
    float _S615 = w_4.p_refract * pdf_h_0 * eta_o_2 * eta_o_2 * (F32_abs((l_dot_h_0))) / (_S614 * _S614);
    bool _S616 = eta_i_3 != eta_o_2;
    bool _S617;
    if(_S616)
    {
        _S617 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S617 = false;
    }
    float _S618 = _slang_select(_S617, _S615,0.0f);
    return _S618;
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
    bool _S619 = (material_11.ior) == 1.0f;
    float _S620 = _slang_select(_S619, 1.0f,G1_l_3);
    return w_5.refract_weight * make_float3 (_S620) * sqrt_0(material_11.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_1, Weights w_6)
{
    float _S621 = w_6.p_reflect * pdf_h_1 / (4.0f * w_6.v_dot_h);
    bool _S622 = pdf_h_1 > 0.0f;
    float _S623 = _slang_select(_S622, _S621,0.0f);
    return _S623;
}

__device__ __forceinline__ float3  reflectBSDF(float G1_l_4, Weights w_7)
{
    float3  _S624 = make_float3 (0.0f);
    float3  _S625 = make_float3 (w_7.reflect_weight * G1_l_4) * w_7.F / make_float3 (w_7.p_reflect);
    bool _S626 = (w_7.p_reflect) > 0.0f;
    float3  _S627 = _slang_select(_S626, _S625,_S624);
    return _S627;
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_8)
{
    float _S628 = w_8.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S629 = n_i_dot_l_1 > 0.0f;
    bool _S630;
    if(_S629)
    {
        _S630 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S630 = false;
    }
    float _S631 = _slang_select(_S630, _S628,0.0f);
    return _S631;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_7, float3  h_4, float3  n_i_7, BSDFMaterial material_12, Weights w_9)
{
    float _S632 = dot_0(n_i_7, h_4);
    float _S633 = (F32_max((dot_0(n_i_7, l_2)), (0.0f)));
    float _S634 = (F32_max((dot_0(n_i_7, v_7)), (0.0f)));
    bool _S635 = (material_12.velvet) > 0.0f;
    float f_0;
    if(_S635)
    {
        float _S636 = (F32_max((material_12.sheen_roughness), (0.00999999977648258f)));
        float _S637 = _S636 * _S636;
        float _S638 = (F32_max((1.0f - _S632 * _S632), (0.0000152587890625f)));
        float _S639 = (F32_exp((- _S632 * _S632 / (_S638 * _S637)))) / (3.14159274101257324f * _S637 * _S638 * _S638) * (F32_min((1.0f), (2.0f * _S632 * (F32_min((_S633), (_S634))) / (F32_max(((F32_abs((dot_0(h_4, v_7))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S633 * _S634), (0.0000152587890625f)));
        f_0 = _S639;
    }
    else
    {
        float _S640 = 1.0f / (F32_max((material_12.sheen_roughness), (0.05000000074505806f)));
        float _S641 = (2.0f + _S640) * (F32_pow(((F32_max((1.0f - _S632 * _S632), (0.0f)))), (0.5f * _S640))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S633 + _S634 - _S633 * _S634)), (0.0000152587890625f)));
        f_0 = _S641;
    }
    return w_9.sheen * make_float3 (f_0 * _S633 * 2.0f * 3.14159274101257324f / w_9.p_sheen_velvet);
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
    float _S642 = (F32_max((1.0f - (t_1 - a_3) / (F32_max((s_0), (0.0000152587890625f)))), (0.0f)));
    bool _S643 = t_1 < a_3;
    float _S644 = _slang_select(_S643, 1.0f,_S642);
    return _S644;
}

__device__ __forceinline__ float toonIntegral(float t_2, float a_4, float s_1, bool glossy_0)
{
    float _S645 = (F32_min((t_2), (a_4)));
    float _S646 = (F32_sin((_S645)));
    float _S647 = _S646 * _S646 / 2.0f;
    float _S648 = 1.0f - (F32_cos((_S645)));
    float _S649 = _slang_select(glossy_0, _S648,_S647);
    bool _S650 = t_2 > a_4;
    bool _S651;
    if(_S650)
    {
        _S651 = s_1 > 0.0f;
    }
    else
    {
        _S651 = false;
    }
    float integral_0;
    if(_S651)
    {
        if(glossy_0)
        {
            float _S652 = (F32_cos((a_4)));
            float _S653 = (F32_cos((t_2)));
            float integral_1 = _S649 + ((1.0f + a_4 / s_1) * (_S652 - _S653) - ((F32_sin((t_2))) - t_2 * _S653 - ((F32_sin((a_4))) - a_4 * _S652)) / s_1);
            integral_0 = integral_1;
        }
        else
        {
            float _S654 = 2.0f * a_4;
            float _S655 = (F32_cos((_S654)));
            float _S656 = 2.0f * t_2;
            float _S657 = (F32_cos((_S656)));
            float integral_2 = _S649 + ((1.0f + a_4 / s_1) * (_S655 - _S657) / 4.0f - ((F32_sin((_S656))) / 8.0f - t_2 * _S657 / 4.0f - ((F32_sin((_S654))) / 8.0f - a_4 * _S655 / 4.0f)) / s_1);
            integral_0 = integral_2;
        }
    }
    else
    {
        integral_0 = _S649;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_5, float s_2, float b_0, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S658;
    (&_S658)->glossy = glossy_1;
    (&_S658)->a = a_5;
    (&_S658)->s = s_2;
    (&_S658)->b = b_0;
    (&_S658)->norm = norm_0;
    (&_S658)->view = view_0;
    (&_S658)->axis = axis_0;
    return _S658;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_8, float3  n_i_8, BSDFMaterial material_13)
{
    float _S659 = material_13.toon.x;
    bool _S660 = _S659 < 0.0f;
    float _S661 = clamp_0(material_13.toon.y / _S659, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S662 = clamp_0(material_13.toon.z / _S659, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S663 = (F32_min((_S661 + _S662), (1.57079637050628662f)));
    float _S664 = dot_0(n_i_8, v_8);
    float _S665 = toonP((F32_acos(((F32_min((_S664), (1.0f)))))), _S661, _S662);
    float3  axis_1;
    if(_S660)
    {
        float3  _S666 = make_float3 (2.0f * _S664) * n_i_8 - v_8;
        float3  _S667 = ((((_S666)) * make_float3(rnorm3df(((_S666)).x, ((_S666)).y, ((_S666)).z))));
        axis_1 = _S667;
    }
    else
    {
        axis_1 = n_i_8;
    }
    float _S668 = toonIntegral(_S663, _S661, _S662, _S660);
    return ToonProfile_x24init_0(_S660, _S661, _S662, _S663, 6.28318548202514648f * _S668, _S665, axis_1);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_9, ToonProfile profile_1, Weights w_10)
{
    float _S669 = dot_0(n_i_9, l_3);
    float _S670 = dot_0(l_3, profile_1.axis);
    float _S671 = _slang_select(profile_1.glossy, _S670,_S669);
    float _S672 = (F32_acos((clamp_0(_S671, -1.0f, 1.0f))));
    float _S673 = toonP(_S672, profile_1.a, profile_1.s);
    float _S674 = w_10.p_toon * _S673;
    float _S675 = _slang_select(profile_1.glossy, 1.0f,_S669);
    float _S676 = _S674 * _S675 / profile_1.norm;
    bool _S677;
    if(profile_1.glossy)
    {
        _S677 = true;
    }
    else
    {
        _S677 = _S669 > 0.0f;
    }
    float _S678 = _slang_select(_S677, _S676,0.0f);
    return _S678;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_10, ToonProfile profile_2, Weights w_11)
{
    float _S679 = (F32_max((dot_0(n_i_10, l_4)), (0.0f)));
    float _S680 = _slang_select(profile_2.glossy, _S679,profile_2.view);
    return w_11.toon * make_float3 (_S680) / make_float3 (w_11.p_toon);
}

__device__ __forceinline__ float coatPDF(float3  v_9, float3  coat_h_3, CoatFrame coat_frame_4, Weights w_12)
{
    bool _S681 = !((coat_frame_4.alpha) > 0.0f);
    if(_S681)
    {
        return 0.0f;
    }
    float _S682 = dot_0(coat_frame_4.normal, v_9);
    float _S683 = smithG1(coat_frame_4.alpha, _S682);
    float _S684 = trowbridgeReitz(coat_frame_4.alpha, dot_0(coat_frame_4.normal, coat_h_3));
    return w_12.p_coat * (_S683 * _S684 / (4.0f * _S682));
}

__device__ __forceinline__ float3  coatBSDF(Weights w_13)
{
    return w_13.coat / make_float3 (w_13.p_coat);
}

__device__ __forceinline__ void BSDF(float3  in_dir_4, float3  out_dir_1, float3  n_7, BSDFMaterial material_14, float eta_i_4, float eta_o_3, bool refracted_5, Facets facets_0, FixedArray<float3 , 6>  * throughputs_0, FixedArray<float, 6>  * pdfs_0)
{
    float3  _S685 = negate_0(in_dir_4);
    float _S686 = dot_0(n_7, _S685);
    float _S687 = sign_0(_S686);
    float3  _S688 = n_7 * make_float3 (_S687);
    float _S689 = dot_0(_S688, out_dir_1);
    float _S690 = material_14.roughness;
    float _S691 = _S690 * _S690;
    AnisotropicFrame _S692 = anisotropicFrame(material_14, _S688);
    SheenProfile _S693 = sheenProfile(_S685, _S688, material_14);
    CoatFrame _S694 = coatFrame(material_14, _S688);
    float3  _S695 = coatSeries(_S694, material_14);
    float _S696 = rgb_to_greyscale(material_14.translucent);
    bool _S697 = _S696 > 0.0f;
    bool _S698 = (dot_0(n_7, out_dir_1) * _S686) < 0.0f;
    bool _S699 = (F32_abs((material_14.toon.x))) > 0.0f;
    float3  _S700 = facets_0.coat_h;
    bool _S701 = (dot_0(_S700, _S700)) > 0.0f;
    bool _S702;
    if(_S697)
    {
        _S702 = _S698;
    }
    else
    {
        _S702 = false;
    }
    bool _S703 = _S702 == refracted_5;
    bool _S704 = !refracted_5;
    if(_S704)
    {
        _S702 = _S699;
    }
    else
    {
        _S702 = false;
    }
    bool _S705;
    if(_S704)
    {
        _S705 = _S701;
    }
    else
    {
        _S705 = false;
    }
    float3  _S706 = make_float3 (0.0f);
    float3  ggx_n_1;
    if(refracted_5)
    {
        float3  _S707 = negate_0(make_float3 (eta_i_4) * _S685 + make_float3 (eta_o_3) * out_dir_1);
        float3  _S708 = ((((_S707)) * make_float3(rnorm3df(((_S707)).x, ((_S707)).y, ((_S707)).z))));
        float _S709 = sign_0(dot_0(_S708, _S688));
        float3  _S710 = _S708 * make_float3 (_S709);
        ggx_n_1 = _S710;
    }
    else
    {
        float3  _S711 = reflectedHalf(in_dir_4, out_dir_1);
        ggx_n_1 = _S711;
    }
    float3  _S712 = _slang_select(_S705, ggx_n_1,_S706);
    Weights _S713 = lobeWeights(in_dir_4, _S685, _S688, facets_0.h, facets_0.coat_h, ggx_n_1, _S712, _S692, _S693, _S694, _S695, material_14, eta_i_4, eta_o_3);
    FixedArray<float3 , 6>  _S714 = { { _S706, _S706, _S706, _S706, _S706, _S706 } };
    (*throughputs_0)[int(0)] = _S706;
    (*throughputs_0)[int(1)] = _S706;
    (*throughputs_0)[int(2)] = _S706;
    (*throughputs_0)[int(3)] = _S706;
    (*throughputs_0)[int(4)] = _S706;
    (*throughputs_0)[int(5)] = _S706;
    FixedArray<float, 6>  _S715 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
    (*pdfs_0)[int(0)] = 0.0f;
    (*pdfs_0)[int(1)] = 0.0f;
    (*pdfs_0)[int(2)] = 0.0f;
    (*pdfs_0)[int(3)] = 0.0f;
    (*pdfs_0)[int(4)] = 0.0f;
    (*pdfs_0)[int(5)] = 0.0f;
    bool _S716;
    if(_S703)
    {
        _S716 = (_S713.p_diffuse) > 0.0f;
    }
    else
    {
        _S716 = false;
    }
    if(_S716)
    {
        float _S717 = diffusePDF(_S689, (F32_abs((_S686))), material_14, _S713);
        (*pdfs_0)[int(0)] = _S717;
        float3  _S718 = diffuseBSDF(out_dir_1, _S688, material_14, _S713);
        (*throughputs_0)[int(0)] = _S718;
    }
    float _S719 = _slang_select(refracted_5, _S713.p_refract,_S713.p_reflect);
    bool _S720 = _S719 > 0.0f;
    if(_S720)
    {
        float _S721 = vndfPDF(_S685, ggx_n_1, _S688, (F32_abs((_S686))), _S691, _S692, _S713.v_dot_h);
        if(refracted_5)
        {
            float _S722 = refractPDF(dot_0(out_dir_1, ggx_n_1), _S721, _S713, eta_i_4, eta_o_3);
            (*pdfs_0)[int(1)] = _S722;
            float _S723 = maskingG1(out_dir_1, _S688, -1.0f, _S691, _S692);
            float3  _S724 = refractBSDF(_S723, material_14, _S713);
            (*throughputs_0)[int(1)] = _S724;
        }
        else
        {
            float _S725 = reflectPDF(_S721, _S713);
            (*pdfs_0)[int(2)] = _S725;
            float _S726 = maskingG1(out_dir_1, _S688, 1.0f, _S691, _S692);
            float3  _S727 = reflectBSDF(_S726, _S713);
            (*throughputs_0)[int(2)] = _S727;
        }
    }
    if(_S704)
    {
        _S716 = (_S713.p_sheen_velvet) > 0.0f;
    }
    else
    {
        _S716 = false;
    }
    if(_S716)
    {
        float _S728 = sheenVelvetPDF(_S689, (F32_abs((_S686))), _S713);
        (*pdfs_0)[int(3)] = _S728;
        float3  _S729 = sheenVelvetBSDF(out_dir_1, _S685, ggx_n_1, _S688, material_14, _S713);
        (*throughputs_0)[int(3)] = _S729;
    }
    if(_S702)
    {
        _S702 = (_S713.p_toon) > 0.0f;
    }
    else
    {
        _S702 = false;
    }
    if(_S702)
    {
        ToonProfile _S730 = toonProfile(_S685, _S688, material_14);
        float _S731 = toonPDF(out_dir_1, _S688, _S730, _S713);
        (*pdfs_0)[int(4)] = _S731;
        float3  _S732 = toonBSDF(out_dir_1, _S688, _S730, _S713);
        (*throughputs_0)[int(4)] = _S732;
    }
    if(_S705)
    {
        _S702 = (_S713.p_coat) > 0.0f;
    }
    else
    {
        _S702 = false;
    }
    if(_S702)
    {
        float _S733 = coatPDF(_S685, _S712, _S694, _S713);
        (*pdfs_0)[int(5)] = _S733;
        float3  _S734 = coatBSDF(_S713);
        (*throughputs_0)[int(5)] = _S734;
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
    float3  _S735 = make_float3 (0.0f);
    bool shaded_0 = false;
    float3  world_1 = _S735;
    uint i_9 = 0U;
    float3  color_1 = _S735;
    for(;;)
    {
        if(i_9 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S736 = ((*pdfs_1)[i_9]) > 0.0f;
        if(_S736)
        {
            bool _S737 = (fcptWorldReadsPath());
            bool _S738;
            if(_S737)
            {
                _S738 = true;
            }
            else
            {
                _S738 = !shaded_0;
            }
            bool shaded_1;
            float3  world_2;
            if(_S738)
            {
                bool _S739 = i_9 == 5U;
                uint _S740 = _slang_select(_S739, 5U,i_9);
                bool _S741 = i_9 == 4U;
                uint _S742 = _slang_select(_S741, 6U,_S740);
                bool _S743 = i_9 == 3U;
                uint _S744 = _slang_select(_S743, 4U,_S742);
                float3  _S745 = (fcptEnvMapSample((dir_7), (depth_1), (_S744)));
                world_2 = _S745;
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

static __device__ __noinline__ float3  closuresSky_0(float3  in_dir_5, float3  dir_8, float3  smooth_n_2, float3  geometry_n_1, uint offset_0, uint count_1, float wavelength_3, float eta_i_5, float eta_o_4, bool is_inside_2, uint random_state_6, float pdf_1, bool competing_0, uint depth_2)
{
    float3  _S746;
    uint i_11;
    float density_0;
    FixedArray<float3 , 6>  terms_1;
    FixedArray<float, 6>  pdfs_2;
    bool _S747 = wrongSide_0(is_inside_2, false, dir_8, geometry_n_1);
    for(;;)
    {
        float3  _S748 = make_float3 (0.0f);
        _S746 = _S748;
        FixedArray<float3 , 6>  _S749 = { { _S748, _S748, _S748, _S748, _S748, _S748 } };
        terms_1[int(0)] = _S748;
        terms_1[int(1)] = _S748;
        terms_1[int(2)] = _S748;
        terms_1[int(3)] = _S748;
        terms_1[int(4)] = _S748;
        terms_1[int(5)] = _S748;
        FixedArray<float, 6>  _S750 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
        pdfs_2[int(0)] = 0.0f;
        pdfs_2[int(1)] = 0.0f;
        pdfs_2[int(2)] = 0.0f;
        pdfs_2[int(3)] = 0.0f;
        pdfs_2[int(4)] = 0.0f;
        pdfs_2[int(5)] = 0.0f;
        uint k_1 = 0U;
        float total_0 = 0.0f;
        for(;;)
        {
            if(k_1 < count_1)
            {
            }
            else
            {
                break;
            }
            float _S751 = (fkClosureWeight((offset_0), (k_1)));
            float total_1 = total_0 + _S751;
            uint k_2 = k_1 + 1U;
            k_1 = k_2;
            total_0 = total_1;
        }
        bool _S752 = !(total_0 > 0.0f);
        if(_S752)
        {
            density_0 = 0.0f;
            break;
        }
        k_1 = 0U;
        float density_1 = 0.0f;
        for(;;)
        {
            if(k_1 < count_1)
            {
            }
            else
            {
                break;
            }
            BSDFMaterial _S753 = (fkClosureMaterial((offset_0), (k_1)));
            BSDFMaterial _S754 = pathMaterial(_S753, wavelength_3);
            Facets _S755 = drawFacets(in_dir_5, smooth_n_2, _S754, random_state_6);
            FixedArray<float3 , 6>  throughputs_1;
            FixedArray<float, 6>  lp_0;
            BSDF(in_dir_5, dir_8, smooth_n_2, _S754, eta_i_5, eta_o_4, _S747, _S755, &throughputs_1, &lp_0);
            float _S756 = (fkClosureWeight((offset_0), (k_1)));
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
                bool _S757 = (lp_0[i_11]) > 0.0f;
                if(_S757)
                {
                    float3  _S758 = terms_1[i_11] + make_float3 (_S756) * throughputs_1[i_11] * make_float3 (lp_0[i_11]);
                    terms_1[i_11] = _S758;
                    float _S759 = _S756 / total_0 * lp_0[i_11];
                    float _S760 = pdfs_2[i_11] + _S759;
                    pdfs_2[i_11] = _S760;
                    float density_2 = density_0 + _S759;
                    density_0 = density_2;
                }
                else
                {
                }
                uint i_12 = i_11 + 1U;
                i_11 = i_12;
            }
            uint k_3 = k_1 + 1U;
            k_1 = k_3;
            density_1 = density_0;
        }
        density_0 = density_1;
        break;
    }
    i_11 = 0U;
    float3  f_1 = _S746;
    for(;;)
    {
        if(i_11 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S761 = (pdfs_2[i_11]) > 0.0f;
        if(_S761)
        {
            float _S762 = _slang_select(competing_0, density_0,0.0f);
            float3  _S763 = terms_1[i_11] / make_float3 (_S762 + pdf_1);
            terms_1[i_11] = _S763;
            float3  f_2 = f_1 + terms_1[i_11];
            f_1 = f_2;
        }
        uint i_13 = i_11 + 1U;
        i_11 = i_13;
    }
    bool _S764 = (fcptWorldReadsPath());
    bool _S765;
    if(_S764)
    {
        _S765 = !all_1(f_1 == _S746);
    }
    else
    {
        _S765 = false;
    }
    if(_S765)
    {
        FixedArray<float3 , 6>  _S766 = terms_1;
        FixedArray<float, 6>  _S767 = pdfs_2;
        float3  _S768 = skyColor_0(dir_8, &_S766, &_S767, depth_2);
        return _S768;
    }
    return f_1;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_6, float3  dir_9, FKSurface * surface_1, BSDFMaterial * material_15, float2  eta_1, bool is_inside_3, Facets * facets_1, float pdf_2, bool competing_1, FixedArray<float3 , 6>  * terms_2, FixedArray<float, 6>  * pdfs_3)
{
    bool _S769 = wrongSide_0(is_inside_3, false, dir_9, surface_1->geometry_n);
    BSDF(in_dir_6, dir_9, surface_1->smooth_n, *material_15, eta_1.x, eta_1.y, _S769, *facets_1, terms_2, pdfs_3);
    float3  _S770 = make_float3 (0.0f);
    uint i_14 = 0U;
    float3  f_3 = _S770;
    for(;;)
    {
        if(i_14 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S771 = ((*pdfs_3)[i_14]) > 0.0f;
        if(_S771)
        {
            float3  _S772 = (*terms_2)[i_14] * make_float3 ((*pdfs_3)[i_14]);
            float _S773 = (*pdfs_3)[i_14];
            float _S774 = _slang_select(competing_1, _S773,0.0f);
            float3  _S775 = _S772 / make_float3 (_S774 + pdf_2);
            (*terms_2)[i_14] = _S775;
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
    uint2  _S776 = (fcptEnvironmentCdfSize());
    uint2  _S777 = make_uint2 (1U, 0U);
    uint2  _S778 = _S776 - _S777;
    float2  _S779 = drawPair(init_random_state_0, 6U);
    float2  _S780 = drawPair(init_random_state_0, 7U);
    uint _S781 = _S778.x;
    uint _S782 = searchCDF_0(make_uint2 (_S781, 0U), make_uint2 (0U, 1U), _S778.y, _S779.x);
    uint _S783 = searchCDF_0(make_uint2 (0U, _S782), _S777, _S781, _S779.y);
    float2  _S784 = make_float2 ((float)_S778.x, (float)_S778.y);
    float2  _S785 = (make_float2 (float(_S783), float(_S782)) + _S780) / _S784 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S786 = _S785.y;
    float _S787 = (F32_sin((_S786)));
    float _S788 = _S785.x;
    float3  _S789 = skyFrame_0(make_float3 (_S787 * (F32_cos((_S788))), (F32_cos((_S786))), _S787 * (F32_sin((_S788)))));
    float _S790 = environmentPdf_0(_S789);
    bool _S791 = !(_S790 > 0.0f);
    if(_S791)
    {
        float3  _S792 = make_float3 (0.0f);
        return SkySample_x24init_0(_S789, _S792, _S792, init_random_state_0);
    }
    uint _S793 = surface_2->closure_count;
    bool _S794 = (surface_2->closure_count) >= 2U;
    float3  seen_0;
    if(_S794)
    {
        float3  _S795 = closuresSky_0(ray_0->unit_direction, _S789, surface_2->smooth_n, surface_2->geometry_n, surface_2->closure_offset, _S793, wavelength_4, eta_2.x, eta_2.y, is_inside_4, surface_2->random_state, _S790, competing_2, context_2->depth + 1U);
        seen_0 = _S795;
    }
    else
    {
        BSDFMaterial _S796 = pathMaterial(surface_2->material, wavelength_4);
        BSDFMaterial _S797 = _S796;
        FixedArray<float3 , 6>  terms_3;
        FixedArray<float, 6>  pdfs_4;
        float3  _S798 = skyLobes_0(ray_0->unit_direction, _S789, surface_2, &_S797, eta_2, is_inside_4, facets_2, _S790, competing_2, &terms_3, &pdfs_4);
        bool _S799 = (fcptWorldReadsPath());
        bool _S800;
        if(_S799)
        {
            _S800 = !all_1(_S798 == make_float3 (0.0f));
        }
        else
        {
            _S800 = false;
        }
        if(_S800)
        {
            uint _S801 = context_2->depth + 1U;
            FixedArray<float3 , 6>  _S802 = terms_3;
            FixedArray<float, 6>  _S803 = pdfs_4;
            float3  _S804 = skyColor_0(_S789, &_S802, &_S803, _S801);
            seen_0 = _S804;
        }
        else
        {
            seen_0 = _S798;
        }
    }
    float3  _S805 = make_float3 (0.0f);
    bool _S806 = all_1(seen_0 == _S805);
    if(_S806)
    {
        return SkySample_x24init_0(_S789, _S805, _S805, init_random_state_0);
    }
    float3  _S807 = skyRadiance_0(ray_0->origin, surface_2, is_inside_4, _S789, context_2, init_random_state_0);
    return SkySample_x24init_0(_S789, _S807, seen_0 * _S807, init_random_state_0);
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
    SampleBSDF _S808 = (fcptConnectHair((surface_3->hair), ((&surface_3->material)->albedo), ((&surface_3->material)->specular_tint), (in_dir_7), (light_1->dir)));
    float3  _S809 = _S808.throughput * make_float3 (_S808.pdf);
    float _S810 = light_1->density;
    float _S811 = 1.0f + _S808.pdf * _S808.pdf / (light_1->density * light_1->density);
    bool _S812;
    if(competing_3)
    {
        _S812 = _S810 > 0.0f;
    }
    else
    {
        _S812 = false;
    }
    float _S813 = _slang_select(_S812, _S811,1.0f);
    return _S809 / make_float3 (_S813) * light_1->radiance;
}

__device__ __noinline__ Random draw(uint address_2, uint variable_2)
{
    uint _S814 = noiseTexel_0(address_2, variable_2);
    bool _S815 = (variable_2 & 2147483648U) != 0U;
    bool _S816 = _S814 == 4294967295U;
    if(_S816)
    {
        uint _S817 = stream(address_2, variable_2 & 2147483647U);
        Random _S818 = pcg(_S817);
        if(_S815)
        {
            Random _S819 = pcg(_S818.state);
            return Random_x24init_0(address_2, _S819.value);
        }
        return Random_x24init_0(address_2, _S818.value);
    }
    uint _S820 = _slang_select(_S815, 16U,0U);
    float _S821 = noiseValue_0(_S814 >> _S820);
    return Random_x24init_0(address_2, _S821);
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_10, float3  radiance_1, float density_3, uint random_state_7)
{
    TreeSample _S822;
    (&_S822)->dir = dir_10;
    (&_S822)->radiance = radiance_1;
    (&_S822)->density = density_3;
    (&_S822)->random_state = random_state_7;
    return _S822;
}

__device__ uint pickChild(LightNode first_2, LightNode second_1, float3  p_5, float3  normal_4, float * pick_0, float * probability_3)
{
    float _S823 = importance(first_2, p_5, normal_4);
    float _S824 = importance(second_1, p_5, normal_4);
    float2  _S825 = make_float2 (_S823, _S824);
    bool _S826 = _S823 == 0.0f;
    bool _S827;
    if(_S826)
    {
        _S827 = _S824 == 0.0f;
    }
    else
    {
        _S827 = false;
    }
    if(_S827)
    {
        return 2U;
    }
    float _S828 = _S823 + _S824;
    bool _S829 = _S824 > 0.0f;
    if(_S829)
    {
        _S827 = (*pick_0 * _S828) >= _S823;
    }
    else
    {
        _S827 = false;
    }
    uint _S830 = uint(_S827);
    float _S831 = (F32_min(((*pick_0 * _S828 - float(_S830) * _S823) / _slang_vector_get_element(_S825, _S830)), (0.99999994039535522f)));
    *pick_0 = _S831;
    float _S832 = *probability_3 * (_slang_vector_get_element(_S825, _S830) / _S828);
    *probability_3 = _S832;
    return _S830;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_6, float u1_0, float u2_0)
{
    float3  _S833 = center_1 - p_6;
    float _S834 = radius_1 * radius_1 / dot_0(_S833, _S833);
    float _S835 = u1_0 * _S834 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S834), (0.0f)))))));
    float _S836 = 2.0f * u1_0;
    bool _S837 = _S834 >= 1.0f;
    float _S838 = _slang_select(_S837, _S836,_S835);
    float _S839 = (F32_sqrt(((F32_max((_S838 * (2.0f - _S838)), (0.0f))))));
    float _S840 = 6.28318548202514648f * u2_0;
    float3  _S841 = make_float3 (_S839 * (F32_cos((_S840))), 1.0f - _S838, _S839 * (F32_sin((_S840))));
    float3  _S842 = ((((_S833)) * make_float3(rnorm3df(((_S833)).x, ((_S833)).y, ((_S833)).z))));
    float3  _S843 = tangentToWorld(_S841, _S842);
    return _S843;
}

__device__ float3  pointLightRadiance(float3  color_3, float intensity_0, float radius_2)
{
    return color_3 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S844 = center_2 - ray_1->origin;
    float3  _S845 = ray_1->unit_direction;
    float _S846 = dot_0(_S844, ray_1->unit_direction);
    float3  _S847 = _S844 - make_float3 (_S846) * _S845;
    float _S848 = dot_0(_S847, _S847);
    float _S849 = radius_3 * radius_3;
    bool _S850 = _S848 > _S849;
    if(_S850)
    {
        return 4.294967296e+09f;
    }
    float _S851 = (F32_sqrt((_S849 - _S848)));
    float _S852 = _S846 - _S851;
    float _S853 = _S846 + _S851;
    bool _S854 = _S852 > 0.0000152587890625f;
    bool _S855;
    if(_S854)
    {
        _S855 = _S852 < max_len_0;
    }
    else
    {
        _S855 = false;
    }
    if(_S855)
    {
        return _S852;
    }
    bool _S856 = _S853 > 0.0000152587890625f;
    if(_S856)
    {
        _S855 = _S853 < max_len_0;
    }
    else
    {
        _S855 = false;
    }
    if(_S855)
    {
        return _S853;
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

static __device__ float3  emitted_0(float3  emissive_0, float3  dir_11, float3  n_8)
{
    float _S857 = sign_0(dot_0(- dir_11, n_8));
    float3  _S858 = emissive_0 * make_float3 ((F32_max((_S857), (0.0f))));
    bool _S859 = ((true));
    float3  _S860 = _slang_select(_S859, emissive_0,_S858);
    return _S860;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_3, float3  geometry_n_2, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S861 = draw(init_random_state_1, 4U);
    float3  _S862 = make_float3 (0.0f);
    TreeSample _S863 = TreeSample_x24init_0(_S862, _S862, 0.0f, init_random_state_1);
    TreeSample sample_0 = _S863;
    float3  _S864 = _slang_select(sided_0, _S862,smooth_n_3);
    float3  _S865 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_3;
    float pick_1 = _S861.value;
    float probability_4 = 1.0f;
    uint n_9 = 0U;
    for(;;)
    {
        uint4  _S866 = (fcptLightNode((n_9)));
        if((_S866.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S867 = (fcptLightSecond((n_9)));
        uint _S868 = n_9 + 1U;
        LightNode _S869 = (fcptLightBounds((_S868)));
        LightNode _S870 = (fcptLightBounds((_S867)));
        uint _S871 = pickChild(_S869, _S870, origin_4, _S864, &pick_1, &probability_4);
        bool _S872 = _S871 > 1U;
        if(_S872)
        {
            return sample_0;
        }
        bool _S873 = _S871 == 1U;
        uint _S874 = _slang_select(_S873, _S867,_S868);
        n_9 = _S874;
    }
    bool _S875 = n_9 == 0U;
    bool _S876;
    if(_S875)
    {
        LightNode _S877 = (fcptLightBounds((0U)));
        float _S878 = importance(_S877, origin_4, _S864);
        _S876 = !(_S878 > 0.0f);
    }
    else
    {
        _S876 = false;
    }
    if(_S876)
    {
        return sample_0;
    }
    uint4  _S879 = (fcptLightNode((n_9)));
    bool _S880 = (fcptLampsUsed());
    if(_S880)
    {
        _S876 = (_S879.x) == 2U;
    }
    else
    {
        _S876 = false;
    }
    uint _S881 = _S879.w;
    bool _S882 = (fcptLampsUsed());
    uint _S883 = _slang_select(_S882, _S881,0U);
    float2  _S884 = make_float2 (0.0f);
    FKHit _S885 = Hit_x24init_0(_S884, 4294967295U, 0U, 0U, 0.0f);
    bool _S886;
    if(_S876)
    {
        _S886 = _S883 == 0U;
    }
    else
    {
        _S886 = false;
    }
    float3  start_2;
    float3  lift_n_0;
    float3  shadow_1;
    float3  emitter_point_0;
    FKHit emitter_0;
    if(_S886)
    {
        uint _S887 = _S879.y;
        FKLight _S888 = (fcptLight((_S887)));
        if(sided_0)
        {
            float _S889 = sign_0(dot_0(geometry_n_2, _S888.position - origin_4));
            float3  lift_n_1 = smooth_n_3 * make_float3 (_S889);
            float3  _S890 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            start_2 = _S890;
            lift_n_0 = lift_n_1;
        }
        else
        {
            start_2 = _S865;
            lift_n_0 = smooth_n_3;
        }
        bool _S891 = (_S888.variance) == 0.0f;
        if(_S891)
        {
            float3  _S892 = _S888.position - start_2;
            float3  _S893 = ((((_S892)) * make_float3(rnorm3df(((_S892)).x, ((_S892)).y, ((_S892)).z))));
            (&sample_0)->dir = _S893;
            float3  _S894 = _S888.color * make_float3 (_S888.intensity) / make_float3 (dot_0(_S892, _S892) * probability_4);
            (&sample_0)->radiance = _S894;
            shadow_1 = _S892;
            emitter_0 = _S885;
            emitter_point_0 = _S862;
        }
        else
        {
            float2  _S895 = drawPair(init_random_state_1, 5U);
            float3  _S896 = sampleSphere(_S888.position, _S888.variance, start_2, _S895.x, _S895.y);
            (&sample_0)->dir = _S896;
            float _S897 = sphereDensity(_S888.position, _S888.variance, start_2);
            float _S898 = probability_4 * _S897;
            (&sample_0)->density = _S898;
            float3  _S899 = pointLightRadiance(_S888.color, _S888.intensity, _S888.variance);
            float3  _S900 = _S899 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S900;
            FKRay _S901 = Ray_x24init_0(start_2, (&sample_0)->dir);
            float _S902 = raySphere_0(_S888.position, _S888.variance, &_S901, 4.294967296e+09f);
            float3  shadow_2 = (&sample_0)->dir * make_float3 (_S902);
            FKHit _S903 = Hit_x24init_0(_S884, _S887, 0U, 1U, 0.0f);
            float3  _S904 = start_2 + shadow_2;
            shadow_1 = shadow_2;
            emitter_0 = _S903;
            emitter_point_0 = _S904;
        }
    }
    else
    {
        bool _S905 = !_S876;
        uint triangle_index_3;
        if(_S905)
        {
            uint _S906 = (fcptTriangleOffset((_S879.y)));
            uint _S907 = _S906 + _S879.z;
            triangle_index_3 = _S907;
        }
        else
        {
            triangle_index_3 = 4294967295U;
        }
        bool _S908 = _S883 == 3U;
        if(_S908)
        {
            _S886 = sided_0;
        }
        else
        {
            _S886 = false;
        }
        if(_S886)
        {
            FKLight _S909 = (fcptLight((_S879.y)));
            float _S910 = sign_0(dot_0(geometry_n_2, _S909.position - origin_4));
            float3  lift_n_2 = smooth_n_3 * make_float3 (_S910);
            float3  _S911 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            start_2 = _S911;
            lift_n_0 = lift_n_2;
        }
        else
        {
            start_2 = _S865;
            lift_n_0 = smooth_n_3;
        }
        Matrix<float, 3, 3>  _S912 = lightShape_0(_S879, triangle_index_3, _S883, start_2);
        float2  _S913 = drawPair(init_random_state_1, 5U);
        float _S914 = (F32_sqrt((_S913.x)));
        float _S915 = _S913.y;
        float2  _S916 = make_float2 (_S914 * (1.0f - _S915), _S914 * _S915);
        bool _S917 = _S883 == 1U;
        float2  uv_1;
        if(_S917)
        {
            float2  _S918 = make_float2 (2.0f) * _S913 - make_float2 (1.0f);
            uv_1 = _S918;
        }
        else
        {
            bool _S919 = _S883 >= 2U;
            if(_S919)
            {
                float _S920 = 6.28318548202514648f * _S915;
                float2  _S921 = make_float2 (_S914) * make_float2 ((F32_cos((_S920))), (F32_sin((_S920))));
                uv_1 = _S921;
            }
            else
            {
                uv_1 = _S916;
            }
        }
        float _S922 = 1.0f - uv_1.x - uv_1.y;
        float _S923 = 1.0f - _S914;
        bool _S924 = _S883 == 0U;
        float _S925 = _slang_select(_S924, _S923,_S922);
        float3  _S926 = mul_0(make_float3 (_S925, uv_1.x, uv_1.y), _S912);
        float3  _S927 = cross_0(_S912.rows[int(1)] - _S912.rows[int(0)], _S912.rows[int(2)] - _S912.rows[int(0)]);
        if(_S876)
        {
            _S886 = !((dot_0(_S927, _S926 - origin_4)) > 0.0f);
        }
        else
        {
            _S886 = false;
        }
        if(_S886)
        {
            return sample_0;
        }
        if(sided_0)
        {
            float _S928 = sign_0(dot_0(geometry_n_2, _S926 - origin_4));
            float3  _S929 = smooth_n_3 * make_float3 (_S928);
            float3  _S930 = _slang_select(_S908, lift_n_0,_S929);
            float3  _S931 = origin_4 + make_float3 (geometry_offset_1) * _S930;
            start_2 = _S931;
            lift_n_0 = _S930;
        }
        else
        {
            bool _S932 = !((dot_0(smooth_n_3, _S926 - origin_4)) > 0.0f);
            if(_S932)
            {
                return sample_0;
            }
        }
        FKHit _S933 = Hit_x24init_0(uv_1, _S879.y, triangle_index_3, uint(_S876), 0.0f);
        float3  _S934 = _S926 - start_2;
        float3  _S935 = ((((_S934)) * make_float3(rnorm3df(((_S934)).x, ((_S934)).y, ((_S934)).z))));
        (&sample_0)->dir = _S935;
        float _S936 = probability_4;
        float _S937 = _slang_select(_S917, 8.0f,1.0f);
        bool _S938 = _S883 >= 2U;
        float _S939 = _slang_select(_S938, 6.28318548202514648f,_S937);
        float _S940 = solidAngle(_S936, _S927 * make_float3 (_S939), _S934);
        (&sample_0)->density = _S940;
        shadow_1 = _S934;
        emitter_0 = _S933;
        emitter_point_0 = _S926;
    }
    FKHit _S941 = emitter_0;
    float3  _S942 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, init_random_state_1, &_S941);
    bool _S943 = (emitter_0.instance_index) != 4294967295U;
    if(_S943)
    {
        bool _S944 = (fcptShadowFirst());
        bool _S945 = !_S944;
        if(_S945)
        {
            _S876 = true;
        }
        else
        {
            _S876 = !all_1(_S942 == _S862);
        }
    }
    else
    {
        _S876 = false;
    }
    if(_S876)
    {
        FKSurface _S946 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (init_random_state_1), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S946.random_state;
        float3  _S947 = emitted_0(_S946.material.emissive, (&sample_0)->dir, _S946.smooth_n);
        float3  _S948 = _slang_select(_S946.skip, _S862,_S947);
        float3  _S949 = _S948 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S949;
    }
    float3  _S950 = (&sample_0)->radiance * _S942;
    bool _S951 = all_1(_S942 == _S862);
    float3  _S952 = _slang_select(_S951, _S862,_S950);
    (&sample_0)->radiance = _S952;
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
    float _S953 = 1.0f / (1.0f + b_1 / a_6 * (b_1 / a_6));
    bool _S954 = b_1 > 0.0f;
    float _S955 = _slang_select(_S954, _S953,1.0f);
    return _S955;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_0, float3  light_point_1)
{
    bool _S956 = vertex_0->none;
    if(_S956)
    {
        return 1.0f;
    }
    uint _S957 = (fcptLightSlot((*hit_0)));
    float _S958 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S957, light_point_1);
    float _S959 = powerHeuristic(vertex_0->pdf, _S958);
    return _S959;
}

struct Vertex
{
    bool rough;
    uint lobe;
    float pdf;
    float cos;
    bool inside;
};

struct Selection
{
    Reservoir r;
    float w_sum;
    float3  color;
    uint random_state;
    float3  glow;
    bool sums;
};

static __device__ Shift Shift_x24init_0(float3  f_5, float jac_0)
{
    Shift _S960;
    (&_S960)->f = f_5;
    (&_S960)->jac = jac_0;
    return _S960;
}

__device__ float3  pathColor(float3  f_6, float3  weight_0, float wavelength_5)
{
    bool _S961 = wavelength_5 > 0.0f;
    if(_S961)
    {
        float _S962 = upsample(f_6, wavelength_5);
        return weight_0 * make_float3 (_S962);
    }
    return f_6;
}

static __device__ uint extractBits_0(uint e_1, uint offset_1, uint count_2)
{
    return (e_1 >> offset_1) & ((1U << count_2) - 1U);
}

__device__ float3  safeDivide(float3  a_7, float3  b_2)
{
    float3  _S963 = a_7 / b_2;
    float3  _S964 = make_float3 (0.0f);
    bool3  _S965 = b_2 == _S964;
    float3  _S966 = _slang_select(_S965, _S964,_S963);
    return _S966;
}

static __device__ uint insertBits_0(uint e_2, uint newbits_0, uint offset_2, uint count_3)
{
    uint _S967 = (1U << count_3) - 1U;
    return (e_2 & (~(_S967 << offset_2))) | ((newbits_0 & _S967) << offset_2);
}

__device__ Reservoir withEnd(Reservoir r_1, uint end_type_0, uint end_0, float3  f_7)
{
    Reservoir candidate_0 = r_1;
    uint _S968 = insertBits_0(r_1.path, end_0, 0U, 5U);
    uint _S969 = insertBits_0(_S968, end_type_0, 12U, 3U);
    (&candidate_0)->path = _S969;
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
    float _S970 = rgb_to_greyscale(abs_0(f_8));
    return _S970;
}

__device__ void offer(Selection * sel_0, Reservoir candidate_1, float3  weight_1)
{
    float _S971 = resamplingTarget(weight_1);
    bool _S972 = _S971 > 0.0f;
    bool _S973;
    if(_S972)
    {
        _S973 = _S971 < 3.00000000549775576e+38f;
    }
    else
    {
        _S973 = false;
    }
    bool _S974 = !_S973;
    if(_S974)
    {
        return;
    }
    bool _S975 = sel_0->sums;
    if(_S975)
    {
        float3  _S976 = sel_0->color + weight_1;
        sel_0->color = _S976;
        return;
    }
    float _S977 = sel_0->w_sum + _S971;
    sel_0->w_sum = _S977;
    float3  _S978 = sel_0->color + weight_1;
    sel_0->color = _S978;
    Random _S979 = pcg(sel_0->random_state);
    sel_0->random_state = _S979.state;
    bool _S980 = (_S979.value * sel_0->w_sum) <= _S971;
    if(_S980)
    {
        sel_0->r = candidate_1;
    }
    return;
}

static __device__ Shift escape_0(Reservoir * r_2, bool replay_0, uint stop_0, uint rc_0, uint end_1, uint end_type_1, float scale_2, uint strata_0, Reservoir * chain_0, float3  chain_throughput_0, uint b_3, FKRay * ray_2, float3  throughput_0, float density_4, Vertex * prev_0, NEEVertex * nee_vertex_0, float sky_pdf_0, float3  spectral_weight_0, float wavelength_6, Selection * sel_1)
{
    Shift _S981 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
    bool _S982 = !nee_vertex_0->none;
    float _S983 = _slang_select(_S982, sky_pdf_0,0.0f);
    float3  _S984 = ray_2->unit_direction;
    float _S985 = escapeWeight_0(_S983, ray_2->unit_direction);
    uint _S986 = prev_0->lobe;
    bool _S987 = (fcptFlagsEscapes());
    float3  _S988 = environment_0(_S984, b_3, (prev_0->lobe) | _slang_select(_S987, 8U,0U));
    float3  _S989 = pathColor(throughput_0 * _S988, spectral_weight_0, wavelength_6);
    if(replay_0)
    {
        bool _S990 = b_3 == stop_0;
        bool _S991;
        if(_S990)
        {
            _S991 = rc_0 == 3U;
        }
        else
        {
            _S991 = false;
        }
        if(_S991)
        {
            return Shift_x24init_0(_S989 * make_float3 (_S985) / make_float3 (r_2->jac), density_4 / r_2->jac);
        }
        bool _S992 = rc_0 == 0U;
        if(_S992)
        {
            _S991 = end_type_1 == 3U;
        }
        else
        {
            _S991 = false;
        }
        if(_S991)
        {
            _S991 = b_3 == end_1;
        }
        else
        {
            _S991 = false;
        }
        if(_S991)
        {
            _S991 = !prev_0->rough;
        }
        else
        {
            _S991 = false;
        }
        if(_S991)
        {
            return Shift_x24init_0(_S989 * make_float3 (_S985), 1.0f);
        }
        return _S981;
    }
    Reservoir candidate_2 = *chain_0;
    uint _S993 = chain_0->path;
    uint _S994 = extractBits_0(chain_0->path, 10U, 2U);
    bool _S995 = _S994 == 1U;
    if(_S995)
    {
        uint _S996 = extractBits_0(_S993, 5U, 5U);
        bool _S997 = _S996 == b_3;
        float _S998 = _slang_select(_S997, 1.0f,_S985);
        float3  _S999 = safeDivide(_S989 * make_float3 (_S998), chain_throughput_0);
        (&candidate_2)->radiance = _S999;
    }
    else
    {
        bool _S1000 = prev_0->rough;
        if(_S1000)
        {
            uint _S1001 = insertBits_0(strata_0, b_3 + 1U, 5U, 5U);
            uint _S1002 = insertBits_0(_S1001, 3U, 10U, 2U);
            uint _S1003 = insertBits_0(_S1002, _S986, 15U, 3U);
            bool _S1004 = prev_0->inside;
            uint _S1005 = _slang_select(_S1004, 1U,0U);
            uint _S1006 = insertBits_0(_S1003, _S1005, 22U, 1U);
            (&candidate_2)->path = _S1006;
            (&candidate_2)->jac = prev_0->pdf;
            (&candidate_2)->dir = _S984;
        }
    }
    float3  _S1007 = _S989 * make_float3 (_S985);
    Reservoir _S1008 = withEnd(candidate_2, 3U, b_3, _S1007);
    offer(sel_1, _S1008, _S1007 * make_float3 (scale_2) / make_float3 (density_4));
    return _S981;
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

struct WaveState_0
{
    FKRay ray_3;
    FKHit hit_1;
    float spread_0;
    float width_0;
    uint layer_1;
    bool passed_0;
    bool passes_0;
    float3  scatter_in_0;
    float3  weight_2;
    float3  glowed_0;
    float3  extinction_in_0;
    float g_in_0;
    uint filling_0;
    bool turned_0;
    float3  throughput_1;
    float density_5;
    bool is_inside_5;
    float wavelength_7;
    float3  spectral_weight_1;
    NEEVertex nee_vertex_1;
    float threshold_0;
    float3  reconnection_0;
    Vertex prev_1;
    float sky_pdf_1;
    Reservoir chain_1;
    uint strata_1;
    float3  chain_throughput_1;
    bool viewed_0;
    uint camera_b_0;
    float2  raster_0;
    uint b_4;
    float3  color_4;
    float3  glow_0;
    uint seed_1;
    uint rpath_0;
    uint stop_1;
    bool resume_0;
    bool suspended_0;
};

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_3, float3  origin_5, float3  smooth_n_4, float3  start_3)
{
    NEEVertex _S1009;
    (&_S1009)->none = none_0;
    (&_S1009)->pdf = pdf_3;
    (&_S1009)->origin = origin_5;
    (&_S1009)->smooth_n = smooth_n_4;
    (&_S1009)->start = start_3;
    return _S1009;
}

static __device__ Vertex Vertex_x24init_0(bool rough_0, uint lobe_1, float pdf_4, float cos_0, bool inside_0)
{
    Vertex _S1010;
    (&_S1010)->rough = rough_0;
    (&_S1010)->lobe = lobe_1;
    (&_S1010)->pdf = pdf_4;
    (&_S1010)->cos = cos_0;
    (&_S1010)->inside = inside_0;
    return _S1010;
}

__device__ uint noiseAddress(uint origin_6, uint bounce_0)
{
    uint2  _S1011 = make_uint2 (origin_6 & 2047U, (origin_6 >> 11U) & 2047U);
    uint _S1012 = 64U + bounce_0 * 17U;
    uint _S1013 = (fkBlueNoiseSize());
    uint2  _S1014 = noiseOffset(_S1012, _S1013);
    uint2  _S1015 = (_S1011 + _S1014) & make_uint2 (2047U);
    return ((_S1015.x) | ((_S1015.y) << 11U)) | ((origin_6 >> 22U) << 22U);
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
    float3  _S1016 = exp_0(- scatter_0 * make_float3 (distance_1));
    float3  _S1017 = make_float3 (3.0f) * exp_0(- extinction_0 * make_float3 (distance_1));
    float3  _S1018 = _S1017 / make_float3 (_S1016.x + _S1016.y + _S1016.z);
    float3  _S1019 = scatter_0 * _S1017 / make_float3 (dot_0(scatter_0, _S1016));
    float3  _S1020 = _slang_select(scatters_0, _S1019,_S1018);
    return _S1020;
}

static __device__ uint arrivalLobe_0(uint b_5, uint prev_lobe_0)
{
    bool _S1021 = b_5 > 0U;
    uint _S1022 = _slang_select(_S1021, prev_lobe_0,3U);
    return _S1022;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_1, uint depth_3, uint lobe_2, bool surface_4, float length_2, float width_1, FKHit * own_0, bool fiber_0)
{
    ShadowContext _S1023;
    (&_S1023)->extinction_behind = extinction_behind_0;
    (&_S1023)->extinction_front = extinction_front_0;
    (&_S1023)->fillings = fillings_0;
    (&_S1023)->side = side_1;
    (&_S1023)->depth = depth_3;
    (&_S1023)->lobe = lobe_2;
    (&_S1023)->surface = surface_4;
    (&_S1023)->length = length_2;
    (&_S1023)->width = width_1;
    (&_S1023)->own = *own_0;
    (&_S1023)->fiber = fiber_0;
    return _S1023;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1024 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1024)
    {
        return 0.07957746833562851f;
    }
    float _S1025 = g_0 * g_0;
    float _S1026 = 1.0f + _S1025 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1025) * 0.25f * 0.31830987334251404f / (_S1026 * (F32_sqrt((_S1026))));
}

__device__ float survivalProbability(float3  throughput_2, float density_6)
{
    return (F32_min(((F32_max(((F32_max((throughput_2.x), ((F32_max((throughput_2.y), (throughput_2.z)))))) / density_6), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_8)
{
    float2  _S1027 = drawPair(random_state_8, 11U);
    float _S1028 = 1.0f - 2.0f * _S1027.x;
    float _S1029 = (F32_sqrt(((F32_max((1.0f - _S1028 * _S1028), (0.0f))))));
    float _S1030 = 6.28318548202514648f * _S1027.y;
    return make_float3 (_S1029 * (F32_cos((_S1030))), _S1029 * (F32_sin((_S1030))), _S1028);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_12, uint random_state_9, float * pdf_5)
{
    bool _S1031 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1031)
    {
        *pdf_5 = 0.07957746833562851f;
        float3  _S1032 = isotropic_0(random_state_9);
        return _S1032;
    }
    float2  _S1033 = drawPair(random_state_9, 11U);
    float _S1034 = g_1 * g_1;
    float _S1035 = 2.0f * g_1;
    float _S1036 = (1.0f - _S1034) / (1.0f - g_1 + _S1035 * _S1033.x);
    float _S1037 = clamp_0((1.0f + _S1034 - _S1036 * _S1036) / _S1035, -1.0f, 1.0f);
    float _S1038 = (F32_sqrt(((F32_max((1.0f - _S1037 * _S1037), (0.0f))))));
    float _S1039 = 6.28318548202514648f * _S1033.y;
    float _S1040 = phaseHG_0(g_1, _S1037);
    *pdf_5 = _S1040;
    float3  _S1041 = tangentToWorld(make_float3 (_S1038 * (F32_cos((_S1039))), _S1037, _S1038 * (F32_sin((_S1039)))), dir_12);
    float3  _S1042 = ((((_S1041)) * make_float3(rnorm3df(((_S1041)).x, ((_S1041)).y, ((_S1041)).z))));
    return _S1042;
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_1, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_2, float velvet_0, float3  toon_2, float dispersion_0, float coat_3, float coat_roughness_0, float coat_ior_0, float3  coat_tint_0, float3  coat_normal_0)
{
    BSDFMaterial _S1043;
    (&_S1043)->albedo = albedo_1;
    (&_S1043)->emissive = emissive_1;
    (&_S1043)->roughness = roughness_0;
    (&_S1043)->metallic = metallic_0;
    (&_S1043)->transmission = transmission_0;
    (&_S1043)->ior = ior_1;
    (&_S1043)->absorption = absorption_0;
    (&_S1043)->specular_tint = specular_tint_0;
    (&_S1043)->specular_level = specular_level_0;
    (&_S1043)->translucent = translucent_0;
    (&_S1043)->sheen = sheen_2;
    (&_S1043)->sheen_roughness = sheen_roughness_0;
    (&_S1043)->anisotropy = anisotropy_0;
    (&_S1043)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1043)->tangent = tangent_2;
    (&_S1043)->velvet = velvet_0;
    (&_S1043)->toon = toon_2;
    (&_S1043)->dispersion = dispersion_0;
    (&_S1043)->coat = coat_3;
    (&_S1043)->coat_roughness = coat_roughness_0;
    (&_S1043)->coat_ior = coat_ior_0;
    (&_S1043)->coat_tint = coat_tint_0;
    (&_S1043)->coat_normal = coat_normal_0;
    return _S1043;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1044;
    (&_S1044)->scatter = scatter_1;
    (&_S1044)->extinction = extinction_1;
    (&_S1044)->g = g_2;
    return _S1044;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_5, float3  geometry_n_3, float geometry_offset_2, BSDFMaterial * material_16, bool skip_0, uint random_state_10, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0, uint closure_offset_0, uint closure_count_0)
{
    FKSurface _S1045;
    (&_S1045)->smooth_n = smooth_n_5;
    (&_S1045)->geometry_n = geometry_n_3;
    (&_S1045)->geometry_offset = geometry_offset_2;
    (&_S1045)->material = *material_16;
    (&_S1045)->skip = skip_0;
    (&_S1045)->random_state = random_state_10;
    (&_S1045)->coverage = coverage_0;
    (&_S1045)->encloses = encloses_0;
    (&_S1045)->volume = *volume_0;
    (&_S1045)->fills = fills_0;
    (&_S1045)->hair = hair_0;
    (&_S1045)->closure_offset = closure_offset_0;
    (&_S1045)->closure_count = closure_count_0;
    return _S1045;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_5, float u_1)
{
    float _S1046 = surface_5->coverage;
    bool _S1047 = u_1 < _S1046;
    if(_S1047)
    {
        return *surface_5;
    }
    float3  _S1048 = make_float3 (0.0f);
    float3  _S1049 = make_float3 (1.0f);
    BSDFMaterial _S1050 = Material_x24init_0(_S1048, _S1048, 0.0f, 0.0f, 0.0f, 0.0f, _S1048, _S1049, 1.0f, _S1048, _S1048, 0.5f, 0.0f, 0.0f, _S1048, 0.0f, _S1048, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1049, _S1048);
    BSDFMaterial material_17 = _S1050;
    (&material_17)->albedo = _S1049;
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
    bool _S1051 = transmission_1 > 0.0f;
    bool _S1052;
    if(_S1051)
    {
        _S1052 = true;
    }
    else
    {
        _S1052 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1053 = _slang_select(_S1052, 1.0f,-1.0f);
    return _S1053;
}

static __device__ bool arrivesBehind_0(float3  dir_13, float3  n_10)
{
    return (dot_0(dir_13, n_10)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_6, float3  dir_14)
{
    float3  _S1054 = surface_6->geometry_n;
    float _S1055 = facingSign((&surface_6->material)->transmission, surface_6->geometry_n, dir_14);
    FKSurface faced_0 = *surface_6;
    float3  _S1056 = surface_6->smooth_n * make_float3 (_S1055);
    (&faced_0)->smooth_n = _S1056;
    float3  _S1057 = _S1054 * make_float3 (_S1055);
    (&faced_0)->geometry_n = _S1057;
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
    float3  _S1058 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_2) * log_0(_S1058));
}

__device__ bool dispersive(BSDFMaterial material_18)
{
    bool _S1059 = (material_18.dispersion) > 0.0f;
    bool _S1060;
    if(_S1059)
    {
        _S1060 = (material_18.ior) != 1.0f;
    }
    else
    {
        _S1060 = false;
    }
    return _S1060;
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
        uint _S1061 = (low_1 + high_1 + 1U) / 2U;
        bool _S1062 = (WAVELENGTH_CDF_0[_S1061]) <= u_2;
        if(_S1062)
        {
            low_1 = _S1061;
        }
        else
        {
            uint _S1063 = _S1061 - 1U;
            high_1 = _S1063;
        }
    }
    uint _S1064 = low_1;
    float _S1065 = WAVELENGTH_CDF_0[low_1 + 1U] - WAVELENGTH_CDF_0[low_1];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_1) + (u_2 - WAVELENGTH_CDF_0[_S1064]) / _S1065), _S1065 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_8)
{
    float _S1066 = clamp_0((wavelength_8 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1067 = (U32_min((uint(_S1066)), (79U)));
    uint _S1068 = 3U * _S1067;
    float3  _S1069 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1068], WAVELENGTH_WEIGHTS_0[_S1068 + 1U], WAVELENGTH_WEIGHTS_0[_S1068 + 2U]);
    float3  _S1070 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1068 + 3U], WAVELENGTH_WEIGHTS_0[_S1068 + 4U], WAVELENGTH_WEIGHTS_0[_S1068 + 5U]);
    return _S1069 + (_S1070 - _S1069) * make_float3 (_S1066 - float(_S1067));
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_19)
{
    float _S1071 = rgb_to_greyscale(material_19->translucent);
    return _S1071 > 0.0f;
}

__device__ float dispersedIor(float ior_2, float dispersion_1, float wavelength_9)
{
    bool _S1072 = !(dispersion_1 > 0.0f);
    if(_S1072)
    {
        return ior_2;
    }
    float _S1073 = (ior_2 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    return ior_2 + _S1073 * (1.0f / (wavelength_9 * wavelength_9) - 2.89662933349609375f);
}

__device__ float2  vertexEta(BSDFMaterial material_20, float n_dot_v_0)
{
    bool _S1074 = n_dot_v_0 < 0.0f;
    float _S1075 = _slang_select(_S1074, material_20.ior,1.0f);
    float _S1076 = _slang_select(_S1074, 1.0f,material_20.ior);
    return make_float2 (_S1075, _S1076);
}

__device__ float2  wavelengthEta(BSDFMaterial material_21, float n_dot_v_1, float wavelength_10)
{
    BSDFMaterial refractive_0 = material_21;
    bool _S1077 = wavelength_10 > 0.0f;
    if(_S1077)
    {
        float _S1078 = dispersedIor(material_21.ior, material_21.dispersion, wavelength_10);
        (&refractive_0)->ior = _S1078;
    }
    float2  _S1079 = vertexEta(refractive_0, n_dot_v_1);
    return _S1079;
}

__device__ bool neeDecision(BSDFMaterial material_22, float n_dot_v_2, float eta_i_6, float eta_o_5)
{
    float _S1080 = fresnel((F32_abs((n_dot_v_2))), eta_i_6, eta_o_5);
    float3  _S1081 = mix_0(make_float3 (_S1080), material_22.albedo, material_22.metallic);
    float _S1082 = rgb_to_greyscale(_S1081);
    float _S1083 = (F32_max(((1.0f - _S1082) * (1.0f - material_22.metallic) * (1.0f - material_22.transmission)), (0.0f)));
    bool _S1084 = _S1083 > 0.03999999910593033f;
    bool _S1085;
    if(_S1084)
    {
        _S1085 = true;
    }
    else
    {
        _S1085 = (material_22.roughness) > 0.10000000149011612f;
    }
    return _S1085;
}

__device__ bool closuresNEE(uint offset_3, uint count_4, float wavelength_11, float n_dot_v_3, float eta_i_7, float eta_o_6)
{
    bool nee_0 = false;
    uint k_4 = 0U;
    for(;;)
    {
        if(k_4 < count_4)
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
            BSDFMaterial _S1086 = (fkClosureMaterial((offset_3), (k_4)));
            BSDFMaterial _S1087 = pathMaterial(_S1086, wavelength_11);
            bool _S1088 = neeDecision(_S1087, n_dot_v_3, eta_i_7, eta_o_6);
            nee_0 = _S1088;
        }
        uint k_5 = k_4 + 1U;
        k_4 = k_5;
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
    MediumSides _S1089;
    (&_S1089)->behind = *behind_1;
    (&_S1089)->front = *front_0;
    (&_S1089)->fillings = fillings_1;
    (&_S1089)->face = face_1;
    return _S1089;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_7, FKMedium * medium_0, uint filling_1, float3  dir_15, FKMedium * outside_0)
{
    float3  _S1090 = surface_7->geometry_n;
    MediumSides _S1091 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_1), surface_7->geometry_n);
    MediumSides sides_0 = _S1091;
    bool _S1092 = surface_7->encloses;
    if(_S1092)
    {
        (&sides_0)->behind = surface_7->volume;
        *&((&(&sides_0)->fillings)->x) = surface_7->fills;
        bool _S1093 = (dot_0(dir_15, _S1090)) > 0.0f;
        if(_S1093)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_8, bool turned_1, float3  extinction_2, uint filling_2, float3  dir_16, uint depth_4, uint lobe_3, float length_3, float width_2, FKHit * own_1, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1094 = surface_8->geometry_n;
    ShadowContext _S1095 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_2), surface_8->geometry_n, depth_4, lobe_3, true, length_3, width_2, own_1, fiber_1);
    bool _S1096 = surface_8->encloses;
    ShadowContext context_4;
    if(_S1096)
    {
        FKSurface faced_1 = *surface_8;
        float3  _S1097 = - _S1094;
        float3  _S1098 = _slang_select(turned_1, _S1097,_S1094);
        (&faced_1)->geometry_n = _S1098;
        FKMedium _S1099 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1100 = faced_1;
        FKMedium _S1101 = _S1099;
        MediumSides _S1102 = mediumSides_0(&_S1100, &_S1101, filling_2, dir_16, outside_1);
        ShadowContext _S1103 = ShadowContext_x24init_0(_S1102.behind.extinction, _S1102.front.extinction, _S1102.fillings, _S1094, depth_4, lobe_3, true, length_3, width_2, own_1, fiber_1);
        if(turned_1)
        {
            uint2  _S1104 = _S1102.fillings;
            ShadowContext _S1105 = ShadowContext_x24init_0(_S1102.front.extinction, _S1102.behind.extinction, uint2 {_S1104.y, _S1104.x}, _S1094, depth_4, lobe_3, true, length_3, width_2, own_1, fiber_1);
            context_4 = _S1105;
        }
        else
        {
            context_4 = _S1103;
        }
    }
    else
    {
        context_4 = _S1095;
    }
    return context_4;
}

__device__ __noinline__ float3  closuresBSDF(float3  in_dir_8, float3  out_dir_2, float3  n_11, uint offset_4, uint count_5, float wavelength_12, float eta_i_8, float eta_o_7, bool refracted_6, uint random_state_11, float * density_7)
{
    float3  _S1106;
    uint i_20;
    FixedArray<float3 , 6>  terms_4;
    FixedArray<float, 6>  pdfs_5;
    for(;;)
    {
        float3  _S1107 = make_float3 (0.0f);
        _S1106 = _S1107;
        FixedArray<float3 , 6>  _S1108 = { { _S1107, _S1107, _S1107, _S1107, _S1107, _S1107 } };
        terms_4[int(0)] = _S1107;
        terms_4[int(1)] = _S1107;
        terms_4[int(2)] = _S1107;
        terms_4[int(3)] = _S1107;
        terms_4[int(4)] = _S1107;
        terms_4[int(5)] = _S1107;
        FixedArray<float, 6>  _S1109 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
        pdfs_5[int(0)] = 0.0f;
        pdfs_5[int(1)] = 0.0f;
        pdfs_5[int(2)] = 0.0f;
        pdfs_5[int(3)] = 0.0f;
        pdfs_5[int(4)] = 0.0f;
        pdfs_5[int(5)] = 0.0f;
        *density_7 = 0.0f;
        uint k_6 = 0U;
        float total_2 = 0.0f;
        for(;;)
        {
            if(k_6 < count_5)
            {
            }
            else
            {
                break;
            }
            float _S1110 = (fkClosureWeight((offset_4), (k_6)));
            float total_3 = total_2 + _S1110;
            uint k_7 = k_6 + 1U;
            k_6 = k_7;
            total_2 = total_3;
        }
        bool _S1111 = !(total_2 > 0.0f);
        if(_S1111)
        {
            break;
        }
        k_6 = 0U;
        for(;;)
        {
            if(k_6 < count_5)
            {
            }
            else
            {
                break;
            }
            BSDFMaterial _S1112 = (fkClosureMaterial((offset_4), (k_6)));
            BSDFMaterial _S1113 = pathMaterial(_S1112, wavelength_12);
            Facets _S1114 = drawFacets(in_dir_8, n_11, _S1113, random_state_11);
            FixedArray<float3 , 6>  throughputs_2;
            FixedArray<float, 6>  lp_1;
            BSDF(in_dir_8, out_dir_2, n_11, _S1113, eta_i_8, eta_o_7, refracted_6, _S1114, &throughputs_2, &lp_1);
            float _S1115 = (fkClosureWeight((offset_4), (k_6)));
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
                bool _S1116 = (lp_1[i_20]) > 0.0f;
                if(_S1116)
                {
                    float3  _S1117 = terms_4[i_20] + make_float3 (_S1115) * throughputs_2[i_20] * make_float3 (lp_1[i_20]);
                    terms_4[i_20] = _S1117;
                    float _S1118 = _S1115 / total_2 * lp_1[i_20];
                    float _S1119 = pdfs_5[i_20] + _S1118;
                    pdfs_5[i_20] = _S1119;
                    float _S1120 = *density_7 + _S1118;
                    *density_7 = _S1120;
                }
                else
                {
                }
                uint i_21 = i_20 + 1U;
                i_20 = i_21;
            }
            uint k_8 = k_6 + 1U;
            k_6 = k_8;
        }
        break;
    }
    i_20 = 0U;
    float3  f_9 = _S1106;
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

static __device__ float3  closuresLight_0(float3  in_dir_9, TreeSample * light_2, FKSurface * surface_9, float wavelength_13, float2  eta_3, bool competing_4)
{
    float3  _S1121 = light_2->dir;
    bool _S1122 = (dot_0(surface_9->geometry_n, - in_dir_9) * dot_0(surface_9->geometry_n, light_2->dir)) <= 0.0f;
    float density_8;
    float3  _S1123 = closuresBSDF(in_dir_9, _S1121, surface_9->smooth_n, surface_9->closure_offset, surface_9->closure_count, wavelength_13, eta_3.x, eta_3.y, _S1122, surface_9->random_state, &density_8);
    bool _S1124;
    if(competing_4)
    {
        _S1124 = (light_2->density) != 0.0f;
    }
    else
    {
        _S1124 = false;
    }
    float3  _S1125 = _S1123 * light_2->radiance;
    float _S1126 = light_2->density * light_2->density;
    float _S1127 = _S1126 / (_S1126 + density_8 * density_8);
    float _S1128 = _slang_select(_S1124, _S1127,1.0f);
    return _S1125 * make_float3 (_S1128);
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_10, TreeSample * light_3, float3  smooth_n_6, float3  geometry_n_4, BSDFMaterial * material_23, float eta_i_9, float eta_o_8, bool competing_5, Facets * facets_3)
{
    float3  _S1129 = light_3->dir;
    bool _S1130 = (dot_0(geometry_n_4, - in_dir_10) * dot_0(geometry_n_4, light_3->dir)) <= 0.0f;
    FixedArray<float3 , 6>  throughputs_3;
    FixedArray<float, 6>  pdfs_6;
    BSDF(in_dir_10, _S1129, smooth_n_6, *material_23, eta_i_9, eta_o_8, _S1130, *facets_3, &throughputs_3, &pdfs_6);
    bool _S1131;
    if(competing_5)
    {
        _S1131 = (light_3->density) != 0.0f;
    }
    else
    {
        _S1131 = false;
    }
    float3  _S1132 = make_float3 (0.0f);
    uint i_23 = 0U;
    float3  f_11 = _S1132;
    for(;;)
    {
        if(i_23 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1133 = (pdfs_6[i_23]) > 0.0f;
        if(_S1133)
        {
            float3  f_12;
            if(_S1131)
            {
                float _S1134 = light_3->density;
                float _S1135 = pdfs_6[i_23] / light_3->density;
                float3  f_13 = f_11 + throughputs_3[i_23] * make_float3 (pdfs_6[i_23]) / make_float3 (_S1134 * (1.0f + _S1135 * _S1135));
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
    float3  _S1136 = f_11 * light_3->radiance;
    float3  _S1137 = _S1136 * make_float3 (light_3->density);
    float3  _S1138 = _slang_select(_S1131, _S1137,_S1136);
    return _S1138;
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_3, uint random_state_12, bool refracted_7, uint lobe_4, float pdf_6)
{
    SampleBSDF _S1139;
    (&_S1139)->unit_direction = unit_direction_1;
    (&_S1139)->throughput = throughput_3;
    (&_S1139)->random_state = random_state_12;
    (&_S1139)->refracted = refracted_7;
    (&_S1139)->lobe = lobe_4;
    (&_S1139)->pdf = pdf_6;
    return _S1139;
}

struct ClosurePick_0
{
    BSDFMaterial material_24;
    Facets facets_4;
    float total_4;
};

static __device__ ClosurePick_0 ClosurePick_x24init_0(BSDFMaterial * material_25, Facets * facets_5, float total_5)
{
    ClosurePick_0 _S1140;
    (&_S1140)->material_24 = *material_25;
    (&_S1140)->facets_4 = *facets_5;
    (&_S1140)->total_4 = total_5;
    return _S1140;
}

static __device__ __noinline__ ClosurePick_0 closuresPick_0(float3  in_dir_11, float3  smooth_n_7, uint offset_5, uint count_6, float wavelength_14, uint random_state_13)
{
    uint k_9 = 0U;
    float total_6 = 0.0f;
    for(;;)
    {
        if(k_9 < count_6)
        {
        }
        else
        {
            break;
        }
        float _S1141 = (fkClosureWeight((offset_5), (k_9)));
        float total_7 = total_6 + _S1141;
        uint k_10 = k_9 + 1U;
        k_9 = k_10;
        total_6 = total_7;
    }
    float3  _S1142 = make_float3 (0.0f);
    float3  _S1143 = make_float3 (1.0f);
    Facets _S1144 = Facets_x24init_0(_S1142, _S1142);
    BSDFMaterial _S1145 = Material_x24init_0(_S1142, _S1142, 0.0f, 0.0f, 0.0f, 0.0f, _S1142, _S1143, 1.0f, _S1142, _S1142, 0.5f, 0.0f, 0.0f, _S1142, 0.0f, _S1142, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1143, _S1142);
    Facets _S1146 = _S1144;
    ClosurePick_0 _S1147 = ClosurePick_x24init_0(&_S1145, &_S1146, 0.0f);
    ClosurePick_0 picked_0 = _S1147;
    (&picked_0)->total_4 = total_6;
    bool _S1148 = !(total_6 > 0.0f);
    if(_S1148)
    {
        return picked_0;
    }
    Random _S1149 = draw(random_state_13, 2147483650U);
    float _S1150 = _S1149.value * total_6;
    uint pick_2 = 0U;
    float u_3 = _S1150;
    for(;;)
    {
        uint _S1151 = pick_2 + 1U;
        if(_S1151 < count_6)
        {
        }
        else
        {
            break;
        }
        float _S1152 = (fkClosureWeight((offset_5), (pick_2)));
        bool _S1153 = !(u_3 >= _S1152);
        if(_S1153)
        {
            break;
        }
        float u_4 = u_3 - _S1152;
        pick_2 = _S1151;
        u_3 = u_4;
    }
    BSDFMaterial _S1154 = (fkClosureMaterial((offset_5), (pick_2)));
    BSDFMaterial _S1155 = pathMaterial(_S1154, wavelength_14);
    (&picked_0)->material_24 = _S1155;
    Facets _S1156 = drawFacets(in_dir_11, smooth_n_7, (&picked_0)->material_24, random_state_13);
    (&picked_0)->facets_4 = _S1156;
    return picked_0;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_10, float3  n_i_11, float n_i_dot_v_3, BSDFMaterial material_26, Weights w_14, uint random_state_14)
{
    float2  _S1157 = drawPair(random_state_14, 3U);
    float _S1158 = _S1157.x;
    float _S1159 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1158 * _S1158))))));
    float _S1160 = 6.28318548202514648f * _S1157.y;
    float3  _S1161 = tangentToWorld(make_float3 (_S1159 * (F32_cos((_S1160))), _S1158, _S1159 * (F32_sin((_S1160)))), n_i_11);
    float3  _S1162 = _S1161 + v_10;
    float3  _S1163 = ((((_S1162)) * make_float3(rnorm3df(((_S1162)).x, ((_S1162)).y, ((_S1162)).z))));
    float3  _S1164 = sheenVelvetBSDF(_S1161, v_10, _S1163, n_i_11, material_26, w_14);
    float _S1165 = sheenVelvetPDF(_S1158, n_i_dot_v_3, w_14);
    return SampleBSDF_x24init_0(_S1161, _S1164, random_state_14, false, 4U, _S1165);
}

__device__ __forceinline__ SampleBSDF coatSample(float3  in_dir_12, float3  v_11, float3  coat_h_4, CoatFrame coat_frame_5, Weights w_15, uint random_state_15)
{
    float3  _S1166 = reflect_0(in_dir_12, coat_h_4);
    float3  _S1167 = ((((_S1166)) * make_float3(rnorm3df(((_S1166)).x, ((_S1166)).y, ((_S1166)).z))));
    float3  _S1168 = coatBSDF(w_15);
    float _S1169 = coatPDF(v_11, coat_h_4, coat_frame_5, w_15);
    return SampleBSDF_x24init_0(_S1167, _S1168, random_state_15, false, 5U, _S1169);
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1170 = (F32_sqrt((random_1_0)));
    float _S1171 = 6.28318548202514648f * random_2_0;
    float _S1172 = _S1170 * (F32_cos((_S1171)));
    float _S1173 = _S1170 * (F32_sin((_S1171)));
    float _S1174 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1172 * _S1172 - _S1173 * _S1173))))));
    return make_float3 (_S1172, _S1174, _S1173);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_5, float3  n_i_12, float n_i_dot_v_4, BSDFMaterial material_27, Weights w_16, uint random_state_16)
{
    float2  _S1175 = drawPair(random_state_16, 3U);
    float3  _S1176 = sampleCosWeightedHemisphere(_S1175.x, _S1175.y);
    bool _S1177 = u_5 < (w_16.p_diffuse * w_16.translucent_share);
    float _S1178 = _S1176.y;
    float _S1179 = - _S1178;
    float _S1180 = _slang_select(_S1177, _S1179,_S1178);
    float3  _S1181 = tangentToWorld(make_float3 (_S1176.x, _S1180, _S1176.z), n_i_12);
    float3  _S1182 = diffuseBSDF(_S1181, n_i_12, material_27, w_16);
    float _S1183 = diffusePDF(_S1180, n_i_dot_v_4, material_27, w_16);
    return SampleBSDF_x24init_0(_S1181, _S1182, random_state_16, _S1177, 0U, _S1183);
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_13, ToonProfile profile_3, Weights w_17, uint random_state_17)
{
    float2  _S1184 = drawPair(random_state_17, 3U);
    float _S1185 = _S1184.x * profile_3.norm / 6.28318548202514648f;
    float core_0;
    if(profile_3.glossy)
    {
        float _S1186 = (F32_acos((clamp_0(1.0f - _S1185, -1.0f, 1.0f))));
        core_0 = _S1186;
    }
    else
    {
        float _S1187 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1185)))), (1.0f))))));
        core_0 = _S1187;
    }
    float _S1188 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1189 = core_0 < (profile_3.a);
    float _S1190 = _slang_select(_S1189, core_0,_S1188);
    float t_3 = _S1190;
    int k_11 = int(0);
    for(;;)
    {
        if(k_11 < int(8))
        {
        }
        else
        {
            break;
        }
        float _S1191 = toonP(t_3, profile_3.a, profile_3.s);
        float _S1192 = _S1191 * (F32_sin((t_3)));
        float _S1193 = (F32_cos((t_3)));
        float _S1194 = _slang_select(profile_3.glossy, 1.0f,_S1193);
        float _S1195 = _S1192 * _S1194;
        float _S1196 = toonIntegral(t_3, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1197 = (_S1196 - _S1185) / _S1195;
        bool _S1198 = _S1195 > 0.0f;
        float _S1199 = _slang_select(_S1198, _S1197,0.0f);
        float _S1200 = clamp_0(t_3 - _S1199, 0.0f, profile_3.b);
        int k_12 = k_11 + int(1);
        t_3 = _S1200;
        k_11 = k_12;
    }
    float _S1201 = 6.28318548202514648f * _S1184.y;
    float _S1202 = (F32_sin((t_3)));
    float3  _S1203 = tangentToWorld(make_float3 (_S1202 * (F32_cos((_S1201))), (F32_cos((t_3))), _S1202 * (F32_sin((_S1201)))), profile_3.axis);
    float3  _S1204 = toonBSDF(_S1203, n_i_13, profile_3, w_17);
    bool _S1205 = (dot_0(n_i_13, _S1203)) < 0.0f;
    float _S1206 = toonPDF(_S1203, n_i_13, profile_3, w_17);
    return SampleBSDF_x24init_0(_S1203, _S1204, random_state_17, _S1205, 6U, _S1206);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_2, float3  n_i_14, float alpha_7, AnisotropicFrame frame_5, BSDFMaterial material_28, Weights w_18, float pdf_h_2, float eta_i_10, float eta_o_9, uint random_state_18)
{
    float _S1207 = maskingG1(w_18.refracted, n_i_14, -1.0f, alpha_7, frame_5);
    float3  _S1208 = refractBSDF(_S1207, material_28, w_18);
    float _S1209 = refractPDF(dot_0(w_18.refracted, ggx_n_2), pdf_h_2, w_18, eta_i_10, eta_o_9);
    return SampleBSDF_x24init_0(w_18.refracted, _S1208, random_state_18, true, 1U, _S1209);
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_13, float3  ggx_n_3, float3  n_i_15, float alpha_8, AnisotropicFrame frame_6, Weights w_19, float pdf_h_3, uint random_state_19)
{
    float3  _S1210 = reflect_0(in_dir_13, ggx_n_3);
    float3  _S1211 = ((((_S1210)) * make_float3(rnorm3df(((_S1210)).x, ((_S1210)).y, ((_S1210)).z))));
    float _S1212 = maskingG1(_S1211, n_i_15, 1.0f, alpha_8, frame_6);
    float3  _S1213 = reflectBSDF(_S1212, w_19);
    float _S1214 = reflectPDF(pdf_h_3, w_19);
    return SampleBSDF_x24init_0(_S1211, _S1213, random_state_19, false, 2U, _S1214);
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_14, float3  n_12, BSDFMaterial material_29, float eta_i_11, float eta_o_10, Facets facets_6, uint random_init_0, float2  screen_space_0)
{
    float3  _S1215 = negate_0(in_dir_14);
    float _S1216 = dot_0(n_12, _S1215);
    float _S1217 = sign_0(_S1216);
    float3  n_i_16 = n_12 * make_float3 (_S1217);
    float _S1218 = (F32_abs((_S1216)));
    float _S1219 = material_29.roughness;
    float _S1220 = _S1219 * _S1219;
    AnisotropicFrame _S1221 = anisotropicFrame(material_29, n_i_16);
    SheenProfile _S1222 = sheenProfile(_S1215, n_i_16, material_29);
    CoatFrame _S1223 = coatFrame(material_29, n_i_16);
    float3  _S1224 = coatSeries(_S1223, material_29);
    Weights _S1225 = lobeWeights(in_dir_14, _S1215, n_i_16, facets_6.h, facets_6.coat_h, facets_6.h, facets_6.coat_h, _S1221, _S1222, _S1223, _S1224, material_29, eta_i_11, eta_o_10);
    Random _S1226 = draw(random_init_0, 2U);
    bool _S1227 = (_S1226.value) < (_S1225.p_sheen_velvet);
    if(_S1227)
    {
        SampleBSDF _S1228 = sheenVelvetSample(_S1215, n_i_16, _S1218, material_29, _S1225, _S1226.state);
        return _S1228;
    }
    float _S1229 = _S1226.value - _S1225.p_sheen_velvet;
    bool _S1230 = _S1229 < (_S1225.p_coat);
    if(_S1230)
    {
        SampleBSDF _S1231 = coatSample(in_dir_14, _S1215, facets_6.coat_h, _S1223, _S1225, _S1226.state);
        return _S1231;
    }
    float _S1232 = _S1229 - _S1225.p_coat;
    bool _S1233 = _S1232 < (_S1225.p_diffuse);
    if(_S1233)
    {
        SampleBSDF _S1234 = diffuseSample(_S1232, n_i_16, _S1218, material_29, _S1225, _S1226.state);
        return _S1234;
    }
    bool _S1235 = _S1232 < (_S1225.p_diffuse + _S1225.p_toon);
    if(_S1235)
    {
        ToonProfile _S1236 = toonProfile(_S1215, n_i_16, material_29);
        SampleBSDF _S1237 = toonSample(n_i_16, _S1236, _S1225, _S1226.state);
        return _S1237;
    }
    float _S1238 = vndfPDF(_S1215, facets_6.h, n_i_16, _S1218, _S1220, _S1221, _S1225.v_dot_h);
    bool _S1239 = (_S1232 - _S1225.p_toon) < (_S1225.p_diffuse + _S1225.p_refract);
    if(_S1239)
    {
        SampleBSDF _S1240 = refractSample(facets_6.h, n_i_16, _S1220, _S1221, material_29, _S1225, _S1238, eta_i_11, eta_o_10, _S1226.state);
        return _S1240;
    }
    SampleBSDF _S1241 = reflectSample(in_dir_14, facets_6.h, n_i_16, _S1220, _S1221, _S1225, _S1238, _S1226.state);
    return _S1241;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_15, float3  out_dir_3, float3  n_13, float eta_i_12, float eta_o_11)
{
    float3  _S1242 = negate_0(in_dir_15);
    float3  _S1243 = negate_0(make_float3 (eta_i_12) * _S1242 + make_float3 (eta_o_11) * out_dir_3);
    float3  _S1244 = ((((_S1243)) * make_float3(rnorm3df(((_S1243)).x, ((_S1243)).y, ((_S1243)).z))));
    float _S1245 = sign_0(dot_0(n_13, _S1242));
    float _S1246 = sign_0(dot_0(_S1243, n_13 * make_float3 (_S1245)));
    return _S1244 * make_float3 (_S1246);
}

static __device__ __noinline__ float closuresDensity_0(float3  in_dir_16, float3  out_dir_4, float3  n_14, uint offset_6, uint count_7, float wavelength_15, float eta_i_13, float eta_o_12, bool refracted_8, uint random_state_20)
{
    float density_9;
    FixedArray<float3 , 6>  terms_5;
    FixedArray<float, 6>  pdfs_7;
    for(;;)
    {
        float3  _S1247 = make_float3 (0.0f);
        FixedArray<float3 , 6>  _S1248 = { { _S1247, _S1247, _S1247, _S1247, _S1247, _S1247 } };
        terms_5[int(0)] = _S1247;
        terms_5[int(1)] = _S1247;
        terms_5[int(2)] = _S1247;
        terms_5[int(3)] = _S1247;
        terms_5[int(4)] = _S1247;
        terms_5[int(5)] = _S1247;
        FixedArray<float, 6>  _S1249 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
        pdfs_7[int(0)] = 0.0f;
        pdfs_7[int(1)] = 0.0f;
        pdfs_7[int(2)] = 0.0f;
        pdfs_7[int(3)] = 0.0f;
        pdfs_7[int(4)] = 0.0f;
        pdfs_7[int(5)] = 0.0f;
        uint k_13 = 0U;
        float total_8 = 0.0f;
        for(;;)
        {
            if(k_13 < count_7)
            {
            }
            else
            {
                break;
            }
            float _S1250 = (fkClosureWeight((offset_6), (k_13)));
            float total_9 = total_8 + _S1250;
            uint k_14 = k_13 + 1U;
            k_13 = k_14;
            total_8 = total_9;
        }
        bool _S1251 = !(total_8 > 0.0f);
        if(_S1251)
        {
            density_9 = 0.0f;
            break;
        }
        k_13 = 0U;
        float density_10 = 0.0f;
        for(;;)
        {
            if(k_13 < count_7)
            {
            }
            else
            {
                break;
            }
            BSDFMaterial _S1252 = (fkClosureMaterial((offset_6), (k_13)));
            BSDFMaterial _S1253 = pathMaterial(_S1252, wavelength_15);
            Facets _S1254 = drawFacets(in_dir_16, n_14, _S1253, random_state_20);
            FixedArray<float3 , 6>  throughputs_4;
            FixedArray<float, 6>  lp_2;
            BSDF(in_dir_16, out_dir_4, n_14, _S1253, eta_i_13, eta_o_12, refracted_8, _S1254, &throughputs_4, &lp_2);
            float _S1255 = (fkClosureWeight((offset_6), (k_13)));
            uint i_25 = 0U;
            density_9 = density_10;
            for(;;)
            {
                if(i_25 < 6U)
                {
                }
                else
                {
                    break;
                }
                bool _S1256 = (lp_2[i_25]) > 0.0f;
                if(_S1256)
                {
                    float3  _S1257 = terms_5[i_25] + make_float3 (_S1255) * throughputs_4[i_25] * make_float3 (lp_2[i_25]);
                    terms_5[i_25] = _S1257;
                    float _S1258 = _S1255 / total_8 * lp_2[i_25];
                    float _S1259 = pdfs_7[i_25] + _S1258;
                    pdfs_7[i_25] = _S1259;
                    float density_11 = density_9 + _S1258;
                    density_9 = density_11;
                }
                else
                {
                }
                uint i_26 = i_25 + 1U;
                i_25 = i_26;
            }
            uint k_15 = k_13 + 1U;
            k_13 = k_15;
            density_10 = density_9;
        }
        density_9 = density_10;
        break;
    }
    return density_9;
}

static __device__ bool boundsVolume_0(FKSurface * surface_10)
{
    return surface_10->encloses;
}

static __device__ float distance_3(float3  x_19, float3  y_5)
{
    return length_0(x_19 - y_5);
}

static __device__ Shift walkPaths_0(Domain * first_3, Reservoir * first_r_0, bool replay_1, float scale_3, Selection * sel_2, WaveState_0 * wave_0)
{
    float density_12;
    float spread_1;
    float width_3;
    float sky_pdf_2;
    float spread_2;
    float width_4;
    uint b_6;
    float3  _S1260 = make_float3 (0.0f);
    Shift _S1261 = Shift_x24init_0(_S1260, 0.0f);
    uint _S1262 = first_r_0->path;
    uint _S1263 = extractBits_0(first_r_0->path, 0U, 5U);
    uint _S1264 = extractBits_0(_S1262, 5U, 5U);
    uint _S1265 = extractBits_0(_S1262, 10U, 2U);
    uint _S1266 = extractBits_0(_S1262, 12U, 3U);
    bool is_inside_6;
    if(replay_1)
    {
        uint _S1267 = (fcptMaxBounces());
        bool _S1268 = _S1266 == 1U;
        if(_S1268)
        {
            is_inside_6 = true;
        }
        else
        {
            is_inside_6 = _S1266 == 2U;
        }
        uint _S1269 = _slang_select(is_inside_6, 1U,0U);
        is_inside_6 = _S1263 > (_S1267 + _S1269);
    }
    else
    {
        is_inside_6 = false;
    }
    if(is_inside_6)
    {
        return _S1261;
    }
    uint _S1270 = _S1264 - 1U;
    bool _S1271 = _S1266 == 3U;
    uint _S1272 = _slang_select(_S1271, 1U,0U);
    uint _S1273 = _S1263 + _S1272;
    bool _S1274 = _S1265 == 0U;
    uint _S1275 = _slang_select(_S1274, _S1273,_S1270);
    FKHit _S1276 = (fcptReservoirHit((*first_r_0)));
    FKRay ray_4;
    FKHit hit_2;
    float3  scatter_in_1;
    float3  weight_3;
    float3  glowed_1;
    float3  extinction_in_1;
    float g_in_1;
    uint filling_3;
    NEEVertex nee_vertex_2;
    Vertex prev_2;
    Reservoir chain_2;
    bool _S1277 = wave_0->resume_0;
    bool passed_1;
    bool passes_1;
    bool turned_2;
    float3  spectral_weight_2;
    float3  throughput_4;
    float3  chain_throughput_2;
    float3  reconnection_1;
    float wavelength_16;
    float sky_pdf_3;
    float spread_3;
    float density_13;
    float width_5;
    float threshold_1;
    uint strata_2;
    uint layer_2;
    if(_S1277)
    {
        ray_4 = wave_0->ray_3;
        hit_2 = wave_0->hit_1;
        float _S1278 = wave_0->spread_0;
        float _S1279 = wave_0->width_0;
        uint _S1280 = wave_0->layer_1;
        bool _S1281 = wave_0->passed_0;
        bool _S1282 = wave_0->passes_0;
        scatter_in_1 = wave_0->scatter_in_0;
        weight_3 = wave_0->weight_2;
        glowed_1 = wave_0->glowed_0;
        extinction_in_1 = wave_0->extinction_in_0;
        g_in_1 = wave_0->g_in_0;
        filling_3 = wave_0->filling_0;
        bool _S1283 = wave_0->turned_0;
        float3  _S1284 = wave_0->throughput_1;
        float _S1285 = wave_0->density_5;
        bool _S1286 = wave_0->is_inside_5;
        float _S1287 = wave_0->wavelength_7;
        float3  _S1288 = wave_0->spectral_weight_1;
        nee_vertex_2 = wave_0->nee_vertex_1;
        float _S1289 = wave_0->threshold_0;
        float3  _S1290 = wave_0->reconnection_0;
        prev_2 = wave_0->prev_1;
        float _S1291 = wave_0->sky_pdf_1;
        chain_2 = wave_0->chain_1;
        uint _S1292 = wave_0->strata_1;
        float3  _S1293 = wave_0->chain_throughput_1;
        spectral_weight_2 = _S1288;
        wavelength_16 = _S1287;
        sky_pdf_3 = _S1291;
        spread_3 = _S1278;
        density_13 = _S1285;
        throughput_4 = _S1284;
        is_inside_6 = _S1286;
        chain_throughput_2 = _S1293;
        strata_2 = _S1292;
        width_5 = _S1279;
        layer_2 = _S1280;
        passed_1 = _S1281;
        passes_1 = _S1282;
        turned_2 = _S1283;
        threshold_1 = _S1289;
        reconnection_1 = _S1290;
    }
    else
    {
        float3  _S1294 = first_3->x1 - first_3->x0;
        float3  _S1295 = ((((_S1294)) * make_float3(rnorm3df(((_S1294)).x, ((_S1294)).y, ((_S1294)).z))));
        FKRay _S1296 = Ray_x24init_0(first_3->x1, _S1295);
        ray_4 = _S1296;
        hit_2 = first_3->hit;
        scatter_in_1 = _S1260;
        float3  _S1297 = make_float3 (1.0f);
        weight_3 = _S1297;
        glowed_1 = _S1260;
        extinction_in_1 = _S1260;
        g_in_1 = 0.0f;
        filling_3 = 4294967295U;
        float _S1298 = first_3->spread;
        float _S1299 = first_3->width;
        float width_6 = _S1299 + _S1298 * length_0(_S1294);
        NEEVertex _S1300 = NEEVertex_x24init_0(true, 0.0f, _S1260, _S1260, _S1260);
        nee_vertex_2 = _S1300;
        Vertex _S1301 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
        prev_2 = _S1301;
        Reservoir _S1302 = (Reservoir{});
        chain_2 = _S1302;
        (&chain_2)->seed = first_r_0->seed;
        uint _S1303 = extractBits_0(_S1262, 24U, 8U);
        uint strata_3 = insertBits_0(0U, _S1303, 24U, 8U);
        (&chain_2)->path = strata_3;
        spectral_weight_2 = _S1297;
        wavelength_16 = 0.0f;
        sky_pdf_3 = 0.0f;
        spread_3 = _S1298;
        density_13 = 1.0f;
        throughput_4 = _S1297;
        is_inside_6 = false;
        chain_throughput_2 = _S1260;
        strata_2 = strata_3;
        width_5 = width_6;
        layer_2 = 0U;
        passed_1 = false;
        passes_1 = false;
        turned_2 = false;
        threshold_1 = 0.0f;
        reconnection_1 = _S1260;
    }
    bool _S1304 = !wave_0->resume_0;
    bool viewed_1;
    bool collides_0;
    bool _S1305;
    bool _S1306;
    bool _S1307;
    bool scatter_2;
    bool is_inside_7;
    bool _S1308;
    float3  throughput_5;
    float3  front_n_0;
    float geometry_density_0;
    float density_14;
    uint camera_b_1;
    uint b_7;
    int _S1309;
    Shift ended_0;
    if(_S1304)
    {
        float3  _S1310 = first_3->x0;
        (&ray_4)->origin = first_3->x0;
        float _S1311 = length_0(first_3->x1 - _S1310);
        (&hit_2)->distance = _S1311;
        FKMedium _S1312 = (fcptCameraMedium(((&ray_4)->unit_direction), ((&hit_2)->distance), (&filling_3)));
        uint _S1313 = filling_3;
        bool _S1314 = (fcptVaryingUsed());
        uint _S1315 = _slang_select(_S1314, _S1313,4294967295U);
        filling_3 = _S1315;
        scatter_in_1 = _S1312.scatter;
        extinction_in_1 = _S1312.extinction;
        g_in_1 = _S1312.g;
        float _S1316 = first_3->width;
        Reservoir _S1317 = chain_2;
        uint _S1318 = filling_3;
        for(;;)
        {
            bool _S1319 = (fcptVaryingUsed());
            if(_S1319)
            {
                viewed_1 = _S1318 != 4294967295U;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                float _S1320 = (fcptMajorant((_S1318)));
                bool _S1321 = _S1320 > 0.0f;
                collides_0 = _S1321;
            }
            else
            {
                bool _S1322 = any_0(scatter_in_1 > make_float3 (0.0f));
                collides_0 = _S1322;
            }
            if(replay_1)
            {
                _S1305 = 4294967295U == _S1275;
            }
            else
            {
                _S1305 = false;
            }
            if(_S1305)
            {
                _S1305 = _S1265 == 1U;
            }
            else
            {
                _S1305 = false;
            }
            if(_S1305)
            {
                _S1305 = collides_0;
            }
            else
            {
                _S1305 = false;
            }
            if(_S1305)
            {
                ended_0 = _S1261;
                width_5 = _S1316;
                throughput_5 = throughput_4;
                camera_b_1 = 4294967295U;
                viewed_1 = true;
                break;
            }
            bool _S1323 = (&prev_2)->rough;
            if(_S1323)
            {
                _S1305 = !collides_0;
            }
            else
            {
                _S1305 = false;
            }
            (&prev_2)->rough = _S1305;
            uint _S1324 = first_r_0->seed;
            uint _S1325 = stream(_S1324, 384U);
            uint tracking_0 = _S1325;
            float3  _S1326 = make_float3 (1.0f);
            weight_3 = _S1326;
            glowed_1 = _S1260;
            camera_b_1 = 4294967295U;
            width_5 = _S1316;
            for(;;)
            {
                if(((&hit_2)->instance_index) != 4294967295U)
                {
                }
                else
                {
                    _S1309 = int(1);
                    break;
                }
                float _S1327 = (&hit_2)->distance;
                if(viewed_1)
                {
                    float3  _S1328 = (&ray_4)->origin;
                    float3  _S1329 = (&ray_4)->unit_direction;
                    float _S1330 = (&hit_2)->distance;
                    bool _S1331 = camera_b_1 == 4294967295U;
                    uint _S1332 = _slang_select(_S1331, 0U,camera_b_1);
                    uint _S1333 = (&prev_2)->lobe;
                    uint _S1334 = _slang_select(_S1331, 3U,_S1333);
                    float _S1335 = (fcptTrackMedium((_S1318), (_S1328), (_S1329), (_S1330), (&tracking_0), (&weight_3), (&glowed_1), (&scatter_in_1), (&extinction_in_1), (&g_in_1), (_S1332), (_S1334), (_S1331)));
                    geometry_density_0 = _S1335;
                }
                else
                {
                    if(collides_0)
                    {
                        uint _S1336 = noiseAddress(_S1324, camera_b_1);
                        Random _S1337 = draw(_S1336, 10U);
                        float _S1338 = 3.0f * _S1337.value;
                        uint _S1339 = (U32_min((uint(_S1338)), (2U)));
                        float _S1340 = - (F32_log((1.0f - (_S1338 - float(_S1339))))) / *_slang_vector_get_element_ptr(&scatter_in_1, _S1339);
                        geometry_density_0 = _S1340;
                    }
                    else
                    {
                        geometry_density_0 = _S1327;
                    }
                }
                bool _S1341 = !(geometry_density_0 < ((&hit_2)->distance));
                if(_S1341)
                {
                    _S1309 = int(1);
                    break;
                }
                fcptScattered((scatter_in_1), (extinction_in_1));
                if(viewed_1)
                {
                    _S1305 = !replay_1;
                }
                else
                {
                    _S1305 = false;
                }
                if(_S1305)
                {
                    uint _S1342 = camera_b_1 + 1U;
                    uint _S1343 = (fcptMaxBounces());
                    _S1306 = _S1342 <= _S1343;
                }
                else
                {
                    _S1306 = false;
                }
                if(_S1306)
                {
                    float3  _S1344 = pathColor(throughput_4 * glowed_1, spectral_weight_2, wavelength_16);
                    float3  _S1345 = _S1344 / make_float3 (density_13);
                    float3  _S1346 = sel_2->glow + _S1345;
                    sel_2->glow = _S1346;
                }
                else
                {
                }
                glowed_1 = _S1260;
                uint b_8 = camera_b_1 + 1U;
                uint _S1347 = (fcptMaxBounces());
                bool _S1348 = b_8 > _S1347;
                if(_S1348)
                {
                    _S1309 = int(0);
                    ended_0 = _S1261;
                    geometry_density_0 = spread_3;
                    density_14 = width_5;
                    throughput_5 = throughput_4;
                    b_7 = b_8;
                    break;
                }
                float3  _S1349 = (&ray_4)->origin + make_float3 (geometry_density_0) * (&ray_4)->unit_direction;
                (&ray_4)->origin = _S1349;
                bool _S1350 = !viewed_1;
                if(_S1350)
                {
                    float3  _S1351 = flightWeight_0(scatter_in_1, extinction_in_1, geometry_density_0, true);
                    float3  _S1352 = throughput_4 * _S1351;
                    throughput_5 = _S1352;
                }
                else
                {
                    bool _S1353 = wavelength_16 > 0.0f;
                    if(_S1353)
                    {
                        float _S1354 = upsample(weight_3, wavelength_16);
                        float3  _S1355 = throughput_4 * make_float3 (_S1354);
                        throughput_5 = _S1355;
                    }
                    else
                    {
                        float3  _S1356 = throughput_4 * weight_3;
                        throughput_5 = _S1356;
                    }
                }
                uint _S1357 = stream(_S1324, b_8 + 320U);
                tracking_0 = _S1357;
                weight_3 = _S1326;
                float width_7 = width_5 + spread_3 * geometry_density_0;
                float _S1358 = spread_3 + 3.14159274101257324f;
                bool _S1359 = !replay_1;
                if(_S1359)
                {
                    _S1307 = true;
                }
                else
                {
                    bool _S1360 = b_8 == _S1275;
                    if(_S1360)
                    {
                        _S1307 = _S1350;
                    }
                    else
                    {
                        _S1307 = false;
                    }
                }
                if(_S1307)
                {
                    float3  _S1361 = (&ray_4)->origin;
                    float3  _S1362 = (&ray_4)->unit_direction;
                    float3  _S1363 = (&ray_4)->unit_direction;
                    uint _S1364 = noiseAddress(_S1324, b_8);
                    float3  _S1365 = extinction_in_1;
                    float3  _S1366 = extinction_in_1;
                    uint2  _S1367 = make_uint2 (_S1318);
                    float3  _S1368 = (&ray_4)->unit_direction;
                    uint _S1369 = arrivalLobe_0(b_8, (&prev_2)->lobe);
                    FKHit _S1370 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                    FKHit _S1371 = _S1370;
                    ShadowContext _S1372 = ShadowContext_x24init_0(_S1365, _S1366, _S1367, _S1368, b_8, _S1369, false, geometry_density_0, width_7, &_S1371, false);
                    ShadowContext _S1373 = _S1372;
                    TreeSample _S1374 = sampleLightTree_0(_S1361, _S1362, _S1363, 0.0f, true, _S1364, &_S1373);
                    float _S1375 = phaseHG_0(g_in_1, dot_0((&ray_4)->unit_direction, _S1374.dir));
                    uint _S1376 = (fcptMaxBounces());
                    bool _S1377 = b_8 < _S1376;
                    if(_S1377)
                    {
                        scatter_2 = (_S1374.density) > 0.0f;
                    }
                    else
                    {
                        scatter_2 = false;
                    }
                    float _S1378 = _slang_select(scatter_2, _S1375,0.0f);
                    float3  _S1379 = throughput_5 * _S1374.radiance;
                    float _S1380 = powerHeuristic(_S1374.density, _S1378);
                    float3  _S1381 = pathColor(_S1379 * make_float3 (_S1375 * _S1380), spectral_weight_2, wavelength_16);
                    front_n_0 = _S1381;
                }
                else
                {
                    front_n_0 = _S1260;
                }
                if(replay_1)
                {
                    scatter_2 = b_8 == _S1275;
                }
                else
                {
                    scatter_2 = false;
                }
                if(scatter_2)
                {
                    bool _S1382 = _S1265 == 2U;
                    if(_S1382)
                    {
                        float _S1383 = resamplingTarget(front_n_0);
                        viewed_1 = _S1383 > 0.0f;
                    }
                    else
                    {
                        viewed_1 = false;
                    }
                    if(viewed_1)
                    {
                        Shift _S1384 = Shift_x24init_0(front_n_0, 1.0f);
                        _S1309 = int(0);
                        ended_0 = _S1384;
                        geometry_density_0 = _S1358;
                        density_14 = width_7;
                        b_7 = b_8;
                        break;
                    }
                    _S1309 = int(0);
                    ended_0 = _S1261;
                    geometry_density_0 = _S1358;
                    density_14 = width_7;
                    b_7 = b_8;
                    break;
                }
                if(replay_1)
                {
                    uint _S1385 = (fcptMaxBounces());
                    is_inside_7 = b_8 >= _S1385;
                }
                else
                {
                    is_inside_7 = false;
                }
                if(is_inside_7)
                {
                    _S1309 = int(0);
                    ended_0 = _S1261;
                    geometry_density_0 = _S1358;
                    density_14 = width_7;
                    b_7 = b_8;
                    break;
                }
                if(_S1359)
                {
                    Reservoir candidate_3 = _S1317;
                    uint _S1386 = extractBits_0(_S1317.path, 24U, 8U);
                    uint _S1387 = insertBits_0(0U, _S1386, 24U, 8U);
                    uint _S1388 = extractBits_0(_S1317.path, 10U, 2U);
                    bool _S1389 = _S1388 == 1U;
                    if(_S1389)
                    {
                        float3  _S1390 = safeDivide(front_n_0, chain_throughput_2);
                        (&candidate_3)->radiance = _S1390;
                    }
                    else
                    {
                        uint _S1391 = insertBits_0(_S1387, b_8 + 1U, 5U, 5U);
                        uint _S1392 = insertBits_0(_S1391, 2U, 10U, 2U);
                        (&candidate_3)->path = _S1392;
                    }
                    Reservoir _S1393 = withEnd(candidate_3, 0U, b_8, front_n_0);
                    offer(sel_2, _S1393, front_n_0 * make_float3 (scale_3) / make_float3 (density_13));
                    float _S1394 = survivalProbability(abs_0(throughput_5), density_13);
                    uint _S1395 = (fcptMaxBounces());
                    bool _S1396 = b_8 >= _S1395;
                    if(_S1396)
                    {
                        _S1308 = true;
                    }
                    else
                    {
                        bool _S1397 = _S1394 < 1.0f;
                        if(_S1397)
                        {
                            uint _S1398 = noiseAddress(_S1324, b_8);
                            Random _S1399 = draw(_S1398, 8U);
                            _S1308 = _S1394 < (_S1399.value);
                        }
                        else
                        {
                            _S1308 = false;
                        }
                    }
                    if(_S1308)
                    {
                        _S1309 = int(0);
                        ended_0 = _S1261;
                        geometry_density_0 = _S1358;
                        density_14 = width_7;
                        b_7 = b_8;
                        break;
                    }
                    float _S1400 = density_13 * _S1394;
                    density_13 = _S1400;
                }
                else
                {
                }
                float phase_pdf_0 = 0.0f;
                uint _S1401 = noiseAddress(_S1324, b_8);
                float3  _S1402 = samplePhase_0(g_in_1, (&ray_4)->unit_direction, _S1401, &phase_pdf_0);
                (&ray_4)->unit_direction = _S1402;
                NEEVertex _S1403 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_4)->origin, _S1260, (&ray_4)->origin);
                nee_vertex_2 = _S1403;
                Vertex _S1404 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_6);
                prev_2 = _S1404;
                float _S1405 = (&prev_2)->pdf;
                FKRay _S1406 = ray_4;
                FKHit _S1407 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1408 = (fcptTraverseInstanceBVH((_S1406), (true), (4.294967296e+09f), (false), (_S1407), (false)));
                hit_2 = _S1408;
                camera_b_1 = b_8;
                throughput_4 = throughput_5;
                spread_3 = _S1358;
                width_5 = width_7;
                sky_pdf_3 = _S1405;
            }
            if(_S1309 != int(1))
            {
                spread_3 = geometry_density_0;
                width_5 = density_14;
                camera_b_1 = b_7;
                viewed_1 = true;
                break;
            }
            ended_0 = _S1261;
            throughput_5 = throughput_4;
            viewed_1 = false;
            break;
        }
        if(viewed_1)
        {
            return ended_0;
        }
        bool _S1409 = camera_b_1 == 4294967295U;
        bool _S1410 = ((&hit_2)->instance_index) == 4294967295U;
        if(_S1410)
        {
            Reservoir _S1411 = chain_2;
            FKRay _S1412 = ray_4;
            Vertex _S1413 = prev_2;
            NEEVertex _S1414 = nee_vertex_2;
            Shift _S1415 = escape_0(first_r_0, replay_1, _S1275, _S1265, _S1263, _S1266, scale_3, strata_2, &_S1411, chain_throughput_2, camera_b_1, &_S1412, throughput_5, density_13, &_S1413, &_S1414, sky_pdf_3, spectral_weight_2, wavelength_16, sel_2);
            return _S1415;
        }
        FKHit _S1416 = hit_2;
        uint _S1417 = filling_3;
        float3  _S1418 = scatter_in_1;
        float3  _S1419 = extinction_in_1;
        float3  _S1420 = weight_3;
        float3  _S1421 = glowed_1;
        float3  _S1422 = (&ray_4)->origin + make_float3 (_S1416.distance) * (&ray_4)->unit_direction;
        (&ray_4)->origin = _S1422;
        bool _S1423 = (fcptVaryingUsed());
        if(_S1423)
        {
            viewed_1 = _S1417 != 4294967295U;
        }
        else
        {
            viewed_1 = false;
        }
        if(viewed_1)
        {
            bool _S1424 = !replay_1;
            if(_S1424)
            {
                float3  _S1425 = pathColor(throughput_5 * _S1421, spectral_weight_2, wavelength_16);
                float3  _S1426 = _S1425 / make_float3 (density_13);
                float3  _S1427 = sel_2->glow + _S1426;
                sel_2->glow = _S1427;
            }
            else
            {
            }
            float3  _S1428 = throughput_5 * _S1420;
            throughput_5 = _S1428;
        }
        else
        {
            bool _S1429 = any_0(_S1419 > _S1260);
            if(_S1429)
            {
                float3  _S1430 = flightWeight_0(_S1418, _S1419, _S1416.distance, false);
                float3  _S1431 = throughput_5 * _S1430;
                throughput_5 = _S1431;
            }
            else
            {
            }
        }
        float width_8 = width_5 + spread_3 * _S1416.distance;
        viewed_1 = _S1409;
        width_5 = width_8;
    }
    else
    {
        camera_b_1 = 4294967295U;
        viewed_1 = true;
        throughput_5 = throughput_4;
    }
    float2  _S1432 = first_3->raster;
    bool _S1433 = wave_0->resume_0;
    float2  raster_1;
    if(_S1433)
    {
        bool _S1434 = wave_0->viewed_0;
        uint _S1435 = wave_0->camera_b_0;
        float2  _S1436 = wave_0->raster_0;
        camera_b_1 = _S1435;
        viewed_1 = _S1434;
        raster_1 = _S1436;
    }
    else
    {
        raster_1 = _S1432;
    }
    uint _S1437 = camera_b_1 + 1U;
    uint _S1438 = wave_0->b_4;
    bool _S1439 = wave_0->resume_0;
    uint _S1440 = _slang_select(_S1439, _S1438,_S1437);
    b_7 = _S1440;
    for(;;)
    {
        bool _S1441 = b_7 >= (wave_0->stop_1);
        if(_S1441)
        {
            wave_0->ray_3 = ray_4;
            wave_0->hit_1 = hit_2;
            wave_0->spread_0 = spread_3;
            wave_0->width_0 = width_5;
            wave_0->layer_1 = layer_2;
            wave_0->passed_0 = passed_1;
            wave_0->passes_0 = passes_1;
            wave_0->scatter_in_0 = scatter_in_1;
            wave_0->weight_2 = weight_3;
            wave_0->glowed_0 = glowed_1;
            wave_0->extinction_in_0 = extinction_in_1;
            wave_0->g_in_0 = g_in_1;
            wave_0->filling_0 = filling_3;
            wave_0->turned_0 = turned_2;
            wave_0->throughput_1 = throughput_5;
            wave_0->density_5 = density_13;
            wave_0->is_inside_5 = is_inside_6;
            wave_0->wavelength_7 = wavelength_16;
            wave_0->spectral_weight_1 = spectral_weight_2;
            wave_0->nee_vertex_1 = nee_vertex_2;
            wave_0->threshold_0 = threshold_1;
            wave_0->reconnection_0 = reconnection_1;
            wave_0->prev_1 = prev_2;
            wave_0->sky_pdf_1 = sky_pdf_3;
            wave_0->chain_1 = chain_2;
            wave_0->strata_1 = strata_2;
            wave_0->chain_throughput_1 = chain_throughput_2;
            wave_0->viewed_0 = viewed_1;
            wave_0->camera_b_0 = camera_b_1;
            wave_0->raster_0 = raster_1;
            wave_0->b_4 = b_7;
            wave_0->suspended_0 = true;
            return _S1261;
        }
        float2  _S1442 = make_float2 (-1.0f);
        bool _S1443 = (fcptLampsUsed());
        if(_S1443)
        {
            collides_0 = ((&hit_2)->is_point_light) == 1U;
        }
        else
        {
            collides_0 = false;
        }
        if(replay_1)
        {
            _S1305 = _S1265 == 1U;
        }
        else
        {
            _S1305 = false;
        }
        if(_S1305)
        {
            _S1306 = b_7 == _S1264;
        }
        else
        {
            _S1306 = false;
        }
        if(_S1306)
        {
            bool _S1444 = ((&hit_2)->instance_index) != (_S1276.instance_index);
            if(_S1444)
            {
                _S1307 = true;
            }
            else
            {
                _S1307 = ((&hit_2)->triangle_index) != (_S1276.triangle_index);
            }
        }
        else
        {
            _S1307 = false;
        }
        if(_S1307)
        {
            return _S1261;
        }
        float3  _S1445 = make_float3 (1.0f);
        FKMedium _S1446 = Medium_x24init_0(_S1260, _S1260, 0.0f);
        BSDFMaterial _S1447 = Material_x24init_0(_S1260, _S1260, 0.0f, 0.0f, 0.0f, 0.0f, _S1260, _S1445, 1.0f, _S1260, _S1260, 0.5f, 0.0f, 0.0f, _S1260, 0.0f, _S1260, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1445, _S1260);
        FKMedium _S1448 = _S1446;
        FKSurface _S1449 = Surface_x24init_0(_S1260, _S1260, 0.0f, &_S1447, false, 0U, 1.0f, false, &_S1448, 4294967295U, _S1260, 0U, 0U);
        FKSurface surface_11 = _S1449;
        bool _S1450 = !collides_0;
        if(_S1450)
        {
            uint _S1451 = first_r_0->seed;
            uint _S1452 = noiseAddress(first_r_0->seed, b_7);
            uint _S1453 = arrivalLobe_0(b_7, (&prev_2)->lobe);
            FKSurface _S1454 = (fcptSurfaceAtPath((hit_2), ((&ray_4)->origin), (_S1452), (width_5), (layer_2), (b_7), (_S1453), ((&ray_4)->unit_direction), (raster_1)));
            surface_11 = _S1454;
            float3  _S1455 = (&(&surface_11)->material)->emissive;
            float3  _S1456 = _slang_select(passed_1, _S1260,_S1455);
            (&(&surface_11)->material)->emissive = _S1456;
            uint _S1457 = noiseAddress(_S1451, b_7);
            Random _S1458 = draw(_S1457, 9U);
            FKSurface _S1459 = surface_11;
            FKSurface _S1460 = uncovered_0(&_S1459, _S1458.value);
            surface_11 = _S1460;
            float3  _S1461 = (&surface_11)->smooth_n;
            float _S1462 = facingSign((&(&surface_11)->material)->transmission, (&surface_11)->geometry_n, (&ray_4)->unit_direction);
            bool _S1463 = _S1462 < 0.0f;
            bool _S1464 = ((&(&surface_11)->material)->transmission) > 0.0f;
            if(_S1464)
            {
                bool _S1465 = arrivesBehind_0((&ray_4)->unit_direction, (&surface_11)->geometry_n);
                scatter_2 = _S1465;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1466 = surface_11;
            FKSurface _S1467 = facingRay_0(&_S1466, (&ray_4)->unit_direction);
            surface_11 = _S1467;
            if(passed_1)
            {
                bool _S1468 = arrivesBehind_0((&ray_4)->unit_direction, (&surface_11)->geometry_n);
                is_inside_7 = _S1468;
            }
            else
            {
                is_inside_7 = scatter_2;
            }
            if(is_inside_7)
            {
                float _S1469 = (&hit_2)->distance;
                float3  _S1470 = (&(&surface_11)->material)->absorption;
                float _S1471 = upsample((&(&surface_11)->material)->absorption, wavelength_16);
                float3  _S1472 = make_float3 (_S1471);
                bool _S1473 = wavelength_16 > 0.0f;
                float3  _S1474 = _slang_select(_S1473, _S1472,_S1470);
                float3  _S1475 = beerLambert(_S1469, _S1474);
                float3  _S1476 = throughput_5 * _S1475;
                throughput_4 = _S1476;
            }
            else
            {
                throughput_4 = throughput_5;
            }
            bool _S1477 = !(&surface_11)->skip;
            float geometry_density_1 = (F32_abs((dot_0((&surface_11)->geometry_n, (&ray_4)->unit_direction)))) / ((&hit_2)->distance * (&hit_2)->distance);
            bool _S1478 = b_7 == _S1437;
            if(_S1478)
            {
                float _S1479 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1479;
            }
            else
            {
                geometry_density_0 = threshold_1;
            }
            float _S1480 = geometry_density_0;
            scatter_2 = _S1477;
            geometry_density_0 = geometry_density_1;
            threshold_1 = _S1480;
            front_n_0 = _S1461;
            turned_2 = _S1463;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            throughput_4 = throughput_5;
            front_n_0 = _S1260;
            is_inside_7 = is_inside_6;
        }
        if(scatter_2)
        {
            _S1308 = (&prev_2)->rough;
        }
        else
        {
            _S1308 = false;
        }
        bool _S1481;
        if(_S1308)
        {
            _S1481 = ((&prev_2)->pdf * geometry_density_0 * threshold_1) <= 1.0f;
        }
        else
        {
            _S1481 = false;
        }
        float _S1482 = dot_0((&surface_11)->smooth_n, - (&ray_4)->unit_direction);
        bool _S1483 = (fcptDispersionUsed());
        bool _S1484;
        if(_S1483)
        {
            _S1484 = wavelength_16 == 0.0f;
        }
        else
        {
            _S1484 = false;
        }
        bool _S1485;
        if(_S1484)
        {
            _S1485 = scatter_2;
        }
        else
        {
            _S1485 = false;
        }
        bool _S1486;
        if(_S1485)
        {
            bool _S1487 = dispersive((&surface_11)->material);
            _S1486 = _S1487;
        }
        else
        {
            _S1486 = false;
        }
        float3  throughput_6;
        if(_S1486)
        {
            uint _S1488 = stream(first_r_0->seed, 512U);
            Random _S1489 = pcg(_S1488);
            uint _S1490 = extractBits_0(_S1262, 25U, 7U);
            float _S1491 = (float(_S1490) + _S1489.value) / 128.0f;
            uint _S1492 = extractBits_0(_S1262, 24U, 1U);
            bool _S1493 = _S1492 == 1U;
            float _S1494 = _slang_select(_S1493, _S1491,_S1489.value);
            float2  _S1495 = sampleWavelength(_S1494);
            float wavelength_17 = _S1495.x;
            float3  _S1496 = wavelengthWeights(wavelength_17);
            float3  _S1497 = _S1496 / make_float3 (_S1495.y);
            float _S1498 = upsample(throughput_4, wavelength_17);
            float3  _S1499 = make_float3 (_S1498);
            float _S1500 = upsample(scatter_in_1, wavelength_17);
            float3  _S1501 = make_float3 (_S1500);
            scatter_in_1 = _S1501;
            float _S1502 = upsample(extinction_in_1, wavelength_17);
            float3  _S1503 = make_float3 (_S1502);
            extinction_in_1 = _S1503;
            wavelength_16 = wavelength_17;
            throughput_6 = _S1499;
            spectral_weight_2 = _S1497;
        }
        else
        {
            throughput_6 = throughput_4;
        }
        BSDFMaterial material_30 = pathMaterial((&surface_11)->material, wavelength_16);
        bool _S1504 = (fcptHairUsed());
        bool _S1505;
        if(_S1504)
        {
            _S1505 = (dot_0((&surface_11)->hair, (&surface_11)->hair)) > 0.0f;
        }
        else
        {
            _S1505 = false;
        }
        bool _S1506;
        if(_S1505)
        {
            _S1506 = true;
        }
        else
        {
            BSDFMaterial _S1507 = material_30;
            bool _S1508 = isTranslucent_0(&_S1507);
            _S1506 = _S1508;
        }
        bool _S1509;
        if(_S1506)
        {
            _S1509 = true;
        }
        else
        {
            bool _S1510 = (material_30.transmission) > 0.0f;
            if(_S1510)
            {
                uint _S1511 = (fcptLayers((hit_2)));
                _S1509 = _S1511 == 1U;
            }
            else
            {
                _S1509 = false;
            }
        }
        float2  _S1512 = wavelengthEta(material_30, _S1482, wavelength_16);
        Facets facets_7;
        if(_S1505)
        {
            Facets _S1513 = Facets_x24init_0(_S1260, _S1260);
            facets_7 = _S1513;
        }
        else
        {
            Facets _S1514 = drawFacets((&ray_4)->unit_direction, (&surface_11)->smooth_n, material_30, (&surface_11)->random_state);
            facets_7 = _S1514;
        }
        bool _S1515 = ((&surface_11)->closure_count) >= 2U;
        bool nee_1;
        if(scatter_2)
        {
            uint _S1516 = (fcptMaxBounces());
            nee_1 = b_7 <= _S1516;
        }
        else
        {
            nee_1 = false;
        }
        bool _S1517;
        if(nee_1)
        {
            _S1517 = _S1515;
        }
        else
        {
            _S1517 = false;
        }
        bool nee_2;
        if(_S1517)
        {
            bool _S1518 = closuresNEE((&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_16, _S1482, _S1512.x, _S1512.y);
            nee_2 = _S1518;
        }
        else
        {
            if(nee_1)
            {
                bool _S1519 = neeDecision(material_30, _S1482, _S1512.x, _S1512.y);
                nee_2 = _S1519;
            }
            else
            {
                nee_2 = nee_1;
            }
        }
        bool _S1520;
        if(passed_1)
        {
            _S1520 = true;
        }
        else
        {
            _S1520 = layer_2 != 0U;
        }
        bool nee_3;
        if(_S1520)
        {
            nee_3 = false;
        }
        else
        {
            nee_3 = nee_2;
        }
        float3  _S1521 = emitted_0(material_30.emissive, (&ray_4)->unit_direction, front_n_0);
        float3  emission_0;
        if(collides_0)
        {
            uint _S1522 = arrivalLobe_0(b_7, (&prev_2)->lobe);
            float3  _S1523 = (fcptCalculatePointLightContrib(((&hit_2)->instance_index), ((&ray_4)->unit_direction), (b_7), (_S1522), ((&hit_2)->distance)));
            emission_0 = _S1523;
        }
        else
        {
            emission_0 = _S1521;
        }
        bool _S1524 = !replay_1;
        bool _S1525;
        if(_S1524)
        {
            _S1525 = true;
        }
        else
        {
            _S1525 = b_7 >= _S1275;
        }
        bool _S1526;
        if(_S1525)
        {
            float _S1527 = rgb_to_greyscale(emission_0);
            _S1526 = _S1527 > 0.0f;
        }
        else
        {
            _S1526 = false;
        }
        float3  emission_1;
        if(_S1526)
        {
            NEEVertex _S1528 = nee_vertex_2;
            FKHit _S1529 = hit_2;
            float _S1530 = emissionWeight_0(&_S1528, &_S1529, (&ray_4)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1530);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1531;
        if(replay_1)
        {
            _S1531 = _S1265 == 1U;
        }
        else
        {
            _S1531 = false;
        }
        bool _S1532;
        if(_S1531)
        {
            _S1532 = b_7 > _S1264;
        }
        else
        {
            _S1532 = false;
        }
        bool _S1533;
        if(_S1532)
        {
            _S1533 = b_7 == _S1263;
        }
        else
        {
            _S1533 = false;
        }
        bool _S1534;
        if(_S1533)
        {
            bool _S1535 = _S1266 == 1U;
            if(_S1535)
            {
                _S1534 = true;
            }
            else
            {
                _S1534 = _S1266 == 2U;
            }
        }
        else
        {
            _S1534 = false;
        }
        if(_S1534)
        {
            bool _S1536 = collides_0 != (_S1266 == 2U);
            if(_S1536)
            {
                return _S1261;
            }
            float3  _S1537 = pathColor(throughput_6 * emission_1, spectral_weight_2, wavelength_16);
            return Shift_x24init_0(_S1537 / make_float3 (first_r_0->jac), density_13 / first_r_0->jac);
        }
        uint _S1538 = extractBits_0((&chain_2)->path, 10U, 2U);
        bool _S1539 = _S1538 == 1U;
        Reservoir here_0 = chain_2;
        uint _S1540 = insertBits_0(strata_2, b_7, 5U, 5U);
        uint _S1541 = insertBits_0(_S1540, 1U, 10U, 2U);
        uint _S1542 = insertBits_0(_S1541, (&prev_2)->lobe, 15U, 3U);
        bool _S1543 = (&prev_2)->inside;
        uint _S1544 = _slang_select(_S1543, 1U,0U);
        uint _S1545 = insertBits_0(_S1542, _S1544, 22U, 1U);
        (&here_0)->path = _S1545;
        uint _S1546 = (&here_0)->path;
        bool _S1547 = wavelength_16 > 0.0f;
        uint _S1548 = _slang_select(_S1547, 1U,0U);
        uint _S1549 = insertBits_0(_S1546, _S1548, 23U, 1U);
        (&here_0)->path = _S1549;
        float _S1550 = (&prev_2)->pdf * geometry_density_0;
        (&here_0)->jac = _S1550;
        fcptWithReservoirHit((&here_0), (&hit_2));
        bool _S1551;
        if(replay_1)
        {
            _S1551 = _S1265 == 1U;
        }
        else
        {
            _S1551 = false;
        }
        bool _S1552;
        if(_S1551)
        {
            _S1552 = b_7 == _S1264;
        }
        else
        {
            _S1552 = false;
        }
        bool _S1553 = b_7 == _S1275;
        bool _S1554;
        if(_S1553)
        {
            bool _S1555 = !scatter_2;
            if(_S1555)
            {
                _S1554 = true;
            }
            else
            {
                bool _S1556 = _S1265 != 1U;
                if(_S1556)
                {
                    _S1554 = _S1265 != 3U;
                }
                else
                {
                    _S1554 = false;
                }
            }
        }
        else
        {
            _S1554 = false;
        }
        bool _S1557;
        if(_S1554)
        {
            _S1557 = _S1265 == 2U;
        }
        else
        {
            _S1557 = false;
        }
        bool _S1558;
        if(_S1557)
        {
            _S1558 = !_S1481;
        }
        else
        {
            _S1558 = false;
        }
        bool _S1559;
        if(_S1558)
        {
            _S1559 = _S1266 != 4U;
        }
        else
        {
            _S1559 = false;
        }
        bool _S1560 = _S1264 == _S1263;
        bool _S1561;
        if(_S1560)
        {
            _S1561 = _S1266 == 0U;
        }
        else
        {
            _S1561 = false;
        }
        bool _S1562;
        if(_S1561)
        {
            _S1562 = ((&hit_2)->instance_index) == (_S1276.instance_index);
        }
        else
        {
            _S1562 = false;
        }
        bool _S1563;
        if(_S1562)
        {
            _S1563 = ((&hit_2)->triangle_index) == (_S1276.triangle_index);
        }
        else
        {
            _S1563 = false;
        }
        bool _S1564;
        if(_S1563)
        {
            _S1564 = _S1481;
        }
        else
        {
            _S1564 = false;
        }
        bool _S1565 = _slang_select(_S1552, _S1564,_S1559);
        bool _S1566;
        if(nee_3)
        {
            _S1566 = _slang_select(replay_1, _S1565,scatter_2);
        }
        else
        {
            _S1566 = false;
        }
        TreeSample _S1567 = TreeSample_x24init_0(_S1260, _S1260, 0.0f, 0U);
        uint2  _S1568 = make_uint2 (0U);
        float2  _S1569 = make_float2 (0.0f);
        FKHit _S1570 = Hit_x24init_0(_S1569, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1571 = _S1570;
        ShadowContext _S1572 = ShadowContext_x24init_0(_S1260, _S1260, _S1568, _S1260, 0U, 0U, false, 0.0f, 0.0f, &_S1571, false);
        bool _S1573;
        if(nee_3)
        {
            _S1573 = _S1525;
        }
        else
        {
            _S1573 = false;
        }
        ShadowContext context_5;
        if(_S1573)
        {
            uint _S1574 = arrivalLobe_0(b_7, (&prev_2)->lobe);
            FKMedium _S1575 = (fcptOutsideMedium((hit_2)));
            FKSurface _S1576 = surface_11;
            FKHit _S1577 = hit_2;
            FKMedium _S1578 = _S1575;
            ShadowContext _S1579 = shadowContext_0(&_S1576, turned_2, extinction_in_1, filling_3, (&ray_4)->unit_direction, b_7, _S1574, (&hit_2)->distance, width_5, &_S1577, _S1505, &_S1578);
            context_5 = _S1579;
        }
        else
        {
            context_5 = _S1572;
        }
        float3  lit_0;
        TreeSample light_4;
        if(_S1566)
        {
            float3  light_n_0 = (&surface_11)->smooth_n;
            float3  _S1580 = _slang_select(_S1505, _S1260,light_n_0);
            uint _S1581 = noiseAddress(first_r_0->seed, b_7);
            ShadowContext _S1582 = context_5;
            TreeSample _S1583 = sampleLightTree_0((&ray_4)->origin, _S1580, (&surface_11)->geometry_n, (&surface_11)->geometry_offset, _S1509, _S1581, &_S1582);
            bool _S1584 = any_0((_S1583.radiance) != _S1260);
            if(_S1584)
            {
                uint _S1585 = (fcptMaxBounces());
                bool _S1586 = b_7 < _S1585;
                if(_S1505)
                {
                    FKSurface _S1587 = surface_11;
                    TreeSample _S1588 = _S1583;
                    float3  _S1589 = hairLight_0(&_S1587, (&ray_4)->unit_direction, &_S1588, _S1586);
                    lit_0 = _S1589;
                }
                else
                {
                    if(_S1515)
                    {
                        TreeSample _S1590 = _S1583;
                        FKSurface _S1591 = surface_11;
                        float3  _S1592 = closuresLight_0((&ray_4)->unit_direction, &_S1590, &_S1591, wavelength_16, _S1512, _S1586);
                        lit_0 = _S1592;
                    }
                    else
                    {
                        float _S1593 = _S1512.x;
                        float _S1594 = _S1512.y;
                        TreeSample _S1595 = _S1583;
                        BSDFMaterial _S1596 = material_30;
                        Facets _S1597 = facets_7;
                        float3  _S1598 = lightBSDF_0((&ray_4)->unit_direction, &_S1595, (&surface_11)->smooth_n, (&surface_11)->geometry_n, &_S1596, _S1593, _S1594, _S1586, &_S1597);
                        lit_0 = _S1598;
                    }
                }
            }
            else
            {
                lit_0 = _S1260;
            }
            light_4 = _S1583;
        }
        else
        {
            light_4 = _S1567;
            lit_0 = _S1260;
        }
        bool _S1599;
        bool viewed_2;
        bool _S1600;
        bool refracted_9;
        bool _S1601;
        float3  throughput_7;
        if(_S1552)
        {
            bool _S1602 = !_S1481;
            if(_S1602)
            {
                return _S1261;
            }
            uint _S1603 = extractBits_0(_S1262, 23U, 1U);
            bool _S1604 = _S1547 != (_S1603 == 1U);
            if(_S1604)
            {
                return _S1261;
            }
            float3  throughput_8 = throughput_6 * make_float3 (geometry_density_0);
            float density_15 = density_13 * geometry_density_0;
            if(_S1560)
            {
                _S1599 = _S1266 == 1U;
            }
            else
            {
                _S1599 = false;
            }
            if(_S1599)
            {
                float3  _S1605 = pathColor(throughput_8 * emission_1, spectral_weight_2, wavelength_16);
                return Shift_x24init_0(_S1605 / make_float3 (first_r_0->jac), density_15 / first_r_0->jac);
            }
            if(_S1560)
            {
                viewed_2 = _S1266 == 0U;
            }
            else
            {
                viewed_2 = false;
            }
            if(viewed_2)
            {
                bool _S1606 = !nee_3;
                if(_S1606)
                {
                    is_inside_6 = true;
                }
                else
                {
                    float _S1607 = rgb_to_greyscale(light_4.radiance);
                    is_inside_6 = !(_S1607 > 0.0f);
                }
                if(is_inside_6)
                {
                    return _S1261;
                }
                float3  _S1608 = pathColor(throughput_8 * lit_0, spectral_weight_2, wavelength_16);
                return Shift_x24init_0(_S1608 / make_float3 (first_r_0->jac), density_15 / first_r_0->jac);
            }
            if(_S1560)
            {
                _S1600 = _S1266 == 4U;
            }
            else
            {
                _S1600 = false;
            }
            if(_S1600)
            {
                bool _S1609 = !nee_3;
                if(_S1609)
                {
                    return _S1261;
                }
                if(_S1505)
                {
                    Facets _S1610 = drawFacets((&ray_4)->unit_direction, (&surface_11)->smooth_n, material_30, (&surface_11)->random_state);
                    facets_7 = _S1610;
                }
                if(_S1515)
                {
                    float _S1611 = _S1512.x;
                    float _S1612 = _S1512.y;
                    float _S1613 = environmentPdf_0(first_r_0->dir);
                    uint _S1614 = (fcptMaxBounces());
                    float3  _S1615 = closuresSky_0((&ray_4)->unit_direction, first_r_0->dir, (&surface_11)->smooth_n, (&surface_11)->geometry_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_16, _S1611, _S1612, is_inside_7, (&surface_11)->random_state, _S1613, b_7 < _S1614, b_7 + 1U);
                    float3  _S1616 = pathColor(throughput_8 * (_S1615 * first_r_0->radiance), spectral_weight_2, wavelength_16);
                    return Shift_x24init_0(_S1616 / make_float3 (first_r_0->jac), density_15 / first_r_0->jac);
                }
                bool _S1617 = (fcptWorldReadsPath());
                if(_S1617)
                {
                    float3  _S1618 = first_r_0->dir;
                    float _S1619 = environmentPdf_0(first_r_0->dir);
                    uint _S1620 = (fcptMaxBounces());
                    bool _S1621 = b_7 < _S1620;
                    FKSurface _S1622 = surface_11;
                    BSDFMaterial _S1623 = material_30;
                    Facets _S1624 = facets_7;
                    FixedArray<float3 , 6>  terms_6;
                    FixedArray<float, 6>  pdfs_8;
                    float3  _S1625 = skyLobes_0((&ray_4)->unit_direction, _S1618, &_S1622, &_S1623, _S1512, is_inside_7, &_S1624, _S1619, _S1621, &terms_6, &pdfs_8);
                    uint _S1626 = b_7 + 1U;
                    FixedArray<float3 , 6>  _S1627 = terms_6;
                    FixedArray<float, 6>  _S1628 = pdfs_8;
                    float3  _S1629 = skyColor_0(_S1618, &_S1627, &_S1628, _S1626);
                    float3  _S1630 = pathColor(throughput_8 * (_S1629 * first_r_0->radiance), spectral_weight_2, wavelength_16);
                    return Shift_x24init_0(_S1630 / make_float3 (first_r_0->jac), density_15 / first_r_0->jac);
                }
                float _S1631 = environmentPdf_0(first_r_0->dir);
                uint _S1632 = (fcptMaxBounces());
                bool _S1633 = b_7 < _S1632;
                FKSurface _S1634 = surface_11;
                BSDFMaterial _S1635 = material_30;
                Facets _S1636 = facets_7;
                FixedArray<float3 , 6>  terms_7;
                FixedArray<float, 6>  pdfs_9;
                float3  _S1637 = skyLobes_0((&ray_4)->unit_direction, first_r_0->dir, &_S1634, &_S1635, _S1512, is_inside_7, &_S1636, _S1631, _S1633, &terms_7, &pdfs_9);
                float3  _S1638 = pathColor(throughput_8 * _S1637 * first_r_0->radiance, spectral_weight_2, wavelength_16);
                return Shift_x24init_0(_S1638 / make_float3 (first_r_0->jac), density_15 / first_r_0->jac);
            }
            uint _S1639 = extractBits_0(_S1262, 21U, 1U);
            bool _S1640 = nee_3 != (_S1639 == 1U);
            if(_S1640)
            {
                return _S1261;
            }
            throughput_7 = throughput_8;
            density_14 = density_15;
        }
        else
        {
            if(replay_1)
            {
                _S1599 = _S1553;
            }
            else
            {
                _S1599 = false;
            }
            if(_S1599)
            {
                bool _S1641 = !scatter_2;
                if(_S1641)
                {
                    viewed_2 = true;
                }
                else
                {
                    bool _S1642 = _S1265 != 1U;
                    if(_S1642)
                    {
                        viewed_2 = _S1265 != 3U;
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
                bool _S1643 = _S1265 == 2U;
                if(_S1643)
                {
                    is_inside_6 = nee_3;
                }
                else
                {
                    is_inside_6 = false;
                }
                if(is_inside_6)
                {
                    is_inside_6 = !_S1481;
                }
                else
                {
                    is_inside_6 = false;
                }
                if(is_inside_6)
                {
                    is_inside_6 = _S1266 == 4U;
                }
                else
                {
                    is_inside_6 = false;
                }
                if(is_inside_6)
                {
                    if(_S1505)
                    {
                        return _S1261;
                    }
                    uint _S1644 = noiseAddress(first_r_0->seed, b_7);
                    uint _S1645 = (fcptMaxBounces());
                    bool _S1646 = b_7 < _S1645;
                    FKRay _S1647 = ray_4;
                    FKSurface _S1648 = surface_11;
                    Facets _S1649 = facets_7;
                    ShadowContext _S1650 = context_5;
                    SkySample _S1651 = sampleSky_0(&_S1647, &_S1648, wavelength_16, _S1512, is_inside_7, _S1644, &_S1649, _S1646, &_S1650);
                    float3  _S1652 = pathColor(throughput_6 * _S1651.color, spectral_weight_2, wavelength_16);
                    return Shift_x24init_0(_S1652, 1.0f);
                }
                if(_S1643)
                {
                    is_inside_6 = nee_3;
                }
                else
                {
                    is_inside_6 = false;
                }
                if(is_inside_6)
                {
                    is_inside_6 = !_S1481;
                }
                else
                {
                    is_inside_6 = false;
                }
                if(is_inside_6)
                {
                    float _S1653 = rgb_to_greyscale(light_4.radiance);
                    bool _S1654 = !(_S1653 > 0.0f);
                    if(_S1654)
                    {
                        return _S1261;
                    }
                    float3  _S1655 = pathColor(throughput_6 * lit_0, spectral_weight_2, wavelength_16);
                    return Shift_x24init_0(_S1655, 1.0f);
                }
                if(_S1274)
                {
                    is_inside_6 = _S1266 == 2U;
                }
                else
                {
                    is_inside_6 = false;
                }
                if(is_inside_6)
                {
                    is_inside_6 = collides_0;
                }
                else
                {
                    is_inside_6 = false;
                }
                if(is_inside_6)
                {
                    float3  _S1656 = pathColor(throughput_6 * emission_1, spectral_weight_2, wavelength_16);
                    return Shift_x24init_0(_S1656, 1.0f);
                }
                if(_S1274)
                {
                    is_inside_6 = _S1266 == 1U;
                }
                else
                {
                    is_inside_6 = false;
                }
                if(is_inside_6)
                {
                    is_inside_6 = scatter_2;
                }
                else
                {
                    is_inside_6 = false;
                }
                if(is_inside_6)
                {
                    is_inside_6 = !_S1481;
                }
                else
                {
                    is_inside_6 = false;
                }
                if(is_inside_6)
                {
                    float3  _S1657 = pathColor(throughput_6 * emission_1, spectral_weight_2, wavelength_16);
                    return Shift_x24init_0(_S1657, 1.0f);
                }
                return _S1261;
            }
            else
            {
                if(_S1524)
                {
                    _S1600 = scatter_2;
                }
                else
                {
                    _S1600 = false;
                }
                if(_S1600)
                {
                    bool _S1658 = b_7 > 0U;
                    if(_S1658)
                    {
                        Reservoir candidate_4 = chain_2;
                        if(_S1539)
                        {
                            float3  _S1659 = safeDivide(throughput_6 * emission_1, chain_throughput_2);
                            (&candidate_4)->radiance = _S1659;
                        }
                        else
                        {
                            if(_S1481)
                            {
                                candidate_4 = here_0;
                            }
                        }
                        float3  _S1660 = pathColor(throughput_6 * emission_1, spectral_weight_2, wavelength_16);
                        Reservoir _S1661 = withEnd(candidate_4, 1U, b_7, _S1660);
                        offer(sel_2, _S1661, _S1660 * make_float3 (scale_3) / make_float3 (density_13));
                    }
                    else
                    {
                        float3  _S1662 = pathColor(throughput_6 * emission_1, spectral_weight_2, wavelength_16);
                        float3  _S1663 = sel_2->glow + _S1662;
                        sel_2->glow = _S1663;
                    }
                    if(nee_3)
                    {
                        float3  _S1664 = pathColor(throughput_6 * lit_0, spectral_weight_2, wavelength_16);
                        Reservoir candidate_5 = chain_2;
                        if(_S1539)
                        {
                            float3  _S1665 = safeDivide(_S1664, chain_throughput_2);
                            (&candidate_5)->radiance = _S1665;
                        }
                        else
                        {
                            if(_S1481)
                            {
                                candidate_5 = here_0;
                                uint _S1666 = insertBits_0((&candidate_5)->path, 1U, 21U, 1U);
                                (&candidate_5)->path = _S1666;
                                (&candidate_5)->dir = light_4.dir;
                                (&candidate_5)->radiance = light_4.radiance;
                            }
                            else
                            {
                                uint _S1667 = insertBits_0(strata_2, b_7 + 1U, 5U, 5U);
                                uint _S1668 = insertBits_0(_S1667, 2U, 10U, 2U);
                                (&candidate_5)->path = _S1668;
                            }
                        }
                        Reservoir _S1669 = withEnd(candidate_5, 0U, b_7, _S1664);
                        offer(sel_2, _S1669, _S1664 * make_float3 (scale_3) / make_float3 (density_13));
                    }
                    if(nee_3)
                    {
                        refracted_9 = !_S1505;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        bool _S1670 = environmentMapped_0();
                        _S1601 = _S1670;
                    }
                    else
                    {
                        _S1601 = false;
                    }
                    if(_S1601)
                    {
                        uint _S1671 = noiseAddress(first_r_0->seed, b_7);
                        uint _S1672 = (fcptMaxBounces());
                        bool _S1673 = b_7 < _S1672;
                        FKRay _S1674 = ray_4;
                        FKSurface _S1675 = surface_11;
                        Facets _S1676 = facets_7;
                        ShadowContext _S1677 = context_5;
                        SkySample _S1678 = sampleSky_0(&_S1674, &_S1675, wavelength_16, _S1512, is_inside_7, _S1671, &_S1676, _S1673, &_S1677);
                        float3  _S1679 = pathColor(throughput_6 * _S1678.color, spectral_weight_2, wavelength_16);
                        Reservoir candidate_6 = chain_2;
                        if(_S1539)
                        {
                            float3  _S1680 = safeDivide(_S1679, chain_throughput_2);
                            (&candidate_6)->radiance = _S1680;
                        }
                        else
                        {
                            if(_S1481)
                            {
                                candidate_6 = here_0;
                                uint _S1681 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S1681;
                                (&candidate_6)->dir = _S1678.dir;
                                (&candidate_6)->radiance = _S1678.radiance;
                            }
                            else
                            {
                                uint _S1682 = insertBits_0(strata_2, b_7 + 1U, 5U, 5U);
                                uint _S1683 = insertBits_0(_S1682, 2U, 10U, 2U);
                                (&candidate_6)->path = _S1683;
                            }
                        }
                        Reservoir _S1684 = withEnd(candidate_6, 4U, b_7, _S1679);
                        offer(sel_2, _S1684, _S1679 * make_float3 (scale_3) / make_float3 (density_13));
                    }
                }
            }
            throughput_7 = throughput_6;
            density_14 = density_13;
        }
        if(scatter_2)
        {
            uint _S1685 = (fcptMaxBounces());
            _S1599 = b_7 <= _S1685;
        }
        else
        {
            _S1599 = false;
        }
        bool _S1686;
        bool wrong_side_0;
        bool _S1687;
        bool _S1688;
        bool _S1689;
        bool _S1690;
        bool straight_0;
        bool _S1691;
        bool _S1692;
        bool _S1693;
        bool _S1694;
        bool _S1695;
        bool collides_1;
        bool _S1696;
        bool _S1697;
        bool _S1698;
        bool _S1699;
        bool _S1700;
        bool _S1701;
        bool _S1702;
        bool _S1703;
        bool _S1704;
        bool _S1705;
        bool passes_2;
        float3  throughput_9;
        float3  f_15;
        float3  throughput_10;
        float3  throughput_11;
        float sky_pdf_4;
        float spread_4;
        float density_16;
        float density_17;
        uint b_9;
        if(_S1599)
        {
            if(replay_1)
            {
                viewed_2 = _S1553;
            }
            else
            {
                viewed_2 = false;
            }
            uint _S1706 = extractBits_0(_S1262, 15U, 3U);
            uint _S1707 = extractBits_0(_S1262, 18U, 3U);
            uint _S1708 = _slang_select(_S1552, _S1707,_S1706);
            float3  _S1709 = first_r_0->dir;
            bool refracted_10 = _S1708 == 1U;
            SampleBSDF _S1710 = SampleBSDF_x24init_0(_S1260, _S1260, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_5 = _S1710;
            if(_S1515)
            {
                _S1600 = !_S1505;
            }
            else
            {
                _S1600 = false;
            }
            Facets facets_8;
            BSDFMaterial material_31;
            if(_S1600)
            {
                ClosurePick_0 _S1711 = closuresPick_0((&ray_4)->unit_direction, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_16, (&surface_11)->random_state);
                bool _S1712 = (_S1711.total_4) > 0.0f;
                if(_S1712)
                {
                    material_31 = _S1711.material_24;
                    facets_8 = _S1711.facets_4;
                }
                else
                {
                    material_31 = material_30;
                    facets_8 = facets_7;
                }
                sky_pdf_4 = _S1711.total_4;
            }
            else
            {
                material_31 = material_30;
                sky_pdf_4 = 1.0f;
                facets_8 = facets_7;
            }
            if(viewed_2)
            {
                uint _S1713 = extractBits_0(_S1262, 22U, 1U);
                bool _S1714 = is_inside_7 != (_S1713 == 1U);
                if(_S1714)
                {
                    return _S1261;
                }
                bool _S1715 = _S1265 == 1U;
                if(_S1715)
                {
                    float3  _S1716 = (fcptHitPosition((_S1276)));
                    throughput_9 = _S1716;
                }
                else
                {
                    throughput_9 = reconnection_1;
                }
                if(refracted_10)
                {
                    refracted_9 = true;
                }
                else
                {
                    BSDFMaterial _S1717 = material_31;
                    bool _S1718 = isTranslucent_0(&_S1717);
                    if(_S1718)
                    {
                        refracted_9 = _S1708 == 0U;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        float3  _S1719 = (&surface_11)->smooth_n;
                        float3  _S1720 = throughput_9 - (&ray_4)->origin;
                        float3  _S1721 = _slang_select(_S1715, _S1720,_S1709);
                        _S1601 = (dot_0(_S1719, _S1721) * _S1482) < 0.0f;
                    }
                    else
                    {
                        _S1601 = false;
                    }
                    refracted_9 = _S1601;
                }
                if(_S1715)
                {
                    float3  _S1722 = (&ray_4)->origin;
                    float _S1723 = (&surface_11)->geometry_offset;
                    float3  _S1724 = (&surface_11)->smooth_n;
                    float3  _S1725 = - (&surface_11)->smooth_n;
                    bool _S1726 = is_inside_7 != refracted_9;
                    float3  _S1727 = _slang_select(_S1726, _S1725,_S1724);
                    float3  _S1728 = throughput_9 - (_S1722 + make_float3 (_S1723) * _S1727);
                    float3  _S1729 = ((((_S1728)) * make_float3(rnorm3df(((_S1728)).x, ((_S1728)).y, ((_S1728)).z))));
                    f_15 = _S1729;
                }
                else
                {
                    f_15 = _S1709;
                }
                bool _S1730 = !_S1505;
                if(_S1730)
                {
                    bool _S1731 = wrongSide_0(is_inside_7, refracted_9, f_15, (&surface_11)->geometry_n);
                    _S1601 = _S1731;
                }
                else
                {
                    _S1601 = false;
                }
                if(_S1601)
                {
                    return _S1261;
                }
                float3  _S1732 = throughput_9;
                throughput_9 = f_15;
                b_9 = _S1708;
                wrong_side_0 = false;
                f_15 = _S1732;
            }
            else
            {
                bool _S1733 = !_S1552;
                if(_S1733)
                {
                    if(_S1515)
                    {
                        refracted_9 = !_S1505;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        _S1601 = !(sky_pdf_4 > 0.0f);
                    }
                    else
                    {
                        _S1601 = false;
                    }
                    if(_S1601)
                    {
                        if(replay_1)
                        {
                            return _S1261;
                        }
                        break;
                    }
                    SampleBSDF bsdf_sampled_0;
                    if(_S1505)
                    {
                        SampleBSDF _S1734 = (fcptSampleHair(((&surface_11)->hair), (material_31.albedo), (material_31.specular_tint), ((&ray_4)->unit_direction), ((&surface_11)->random_state)));
                        bsdf_sampled_0 = _S1734;
                    }
                    else
                    {
                        SampleBSDF _S1735 = sampleBSDF((&ray_4)->unit_direction, (&surface_11)->smooth_n, material_31, _S1512.x, _S1512.y, facets_8, (&surface_11)->random_state, _S1569);
                        bsdf_sampled_0 = _S1735;
                    }
                    if(_S1505)
                    {
                        _S1686 = !(((&bsdf_sampled_0)->pdf) > 0.0f);
                    }
                    else
                    {
                        _S1686 = false;
                    }
                    if(_S1686)
                    {
                        if(replay_1)
                        {
                            return _S1261;
                        }
                        break;
                    }
                    bool _S1736 = !_S1505;
                    if(_S1736)
                    {
                        bool _S1737 = wrongSide_0(is_inside_7, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n);
                        wrong_side_0 = _S1737;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        _S1687 = (material_31.transmission) > 0.0f;
                    }
                    else
                    {
                        _S1687 = false;
                    }
                    if(_S1687)
                    {
                        _S1688 = (material_31.roughness) > 0.0f;
                    }
                    else
                    {
                        _S1688 = false;
                    }
                    if(_S1688)
                    {
                        float _S1738 = _S1512.x;
                        float _S1739 = _S1512.y;
                        Facets _S1740 = drawFacets((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_31, (&bsdf_sampled_0)->random_state);
                        SampleBSDF _S1741 = sampleBSDF((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_31, _S1738, _S1739, _S1740, (&bsdf_sampled_0)->random_state, _S1569);
                        (&bsdf_sampled_0)->unit_direction = _S1741.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S1741.refracted;
                        (&bsdf_sampled_0)->throughput = _S1741.throughput;
                        (&bsdf_sampled_0)->lobe = _S1741.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S1742 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n)) * (&surface_11)->geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S1742;
                        }
                    }
                    if(_S1515)
                    {
                        _S1689 = _S1736;
                    }
                    else
                    {
                        _S1689 = false;
                    }
                    if(_S1689)
                    {
                        float3  _S1743 = (&bsdf_sampled_0)->throughput * make_float3 (sky_pdf_4);
                        (&bsdf_sampled_0)->throughput = _S1743;
                    }
                    uint _S1744 = (&bsdf_sampled_0)->lobe;
                    float3  _S1745 = (&bsdf_sampled_0)->unit_direction;
                    bool _S1746 = (&bsdf_sampled_0)->refracted;
                    lobe_5 = bsdf_sampled_0;
                    float _S1747 = (&bsdf_sampled_0)->pdf;
                    float _S1748 = _slang_select(wrong_side_0, 0.0f,_S1747);
                    (&lobe_5)->pdf = _S1748;
                    throughput_9 = _S1745;
                    b_9 = _S1744;
                    refracted_9 = _S1746;
                }
                else
                {
                    throughput_9 = _S1709;
                    b_9 = _S1708;
                    wrong_side_0 = false;
                    refracted_9 = refracted_10;
                }
                f_15 = reconnection_1;
            }
            if(viewed_2)
            {
                _S1601 = true;
            }
            else
            {
                _S1601 = _S1552;
            }
            float3  chain_throughput_3;
            if(_S1601)
            {
                if(_S1505)
                {
                    SampleBSDF _S1749 = (fcptConnectHair(((&surface_11)->hair), (material_31.albedo), (material_31.specular_tint), ((&ray_4)->unit_direction), (throughput_9)));
                    lobe_5 = _S1749;
                }
                else
                {
                    bool _S1750 = !_S1515;
                    if(_S1750)
                    {
                        _S1686 = true;
                    }
                    else
                    {
                        _S1686 = sky_pdf_4 > 0.0f;
                    }
                    if(_S1686)
                    {
                        float3  _S1751 = (&ray_4)->unit_direction;
                        float3  _S1752 = negate_0(_S1751);
                        float _S1753 = sign_0(_S1482);
                        float3  _S1754 = (&surface_11)->smooth_n * make_float3 (_S1753);
                        float _S1755 = dot_0(_S1754, throughput_9);
                        float _S1756 = material_31.roughness;
                        float _S1757 = _S1756 * _S1756;
                        AnisotropicFrame _S1758 = anisotropicFrame(material_31, _S1754);
                        SheenProfile _S1759 = sheenProfile(_S1752, _S1754, material_31);
                        CoatFrame _S1760 = coatFrame(material_31, _S1754);
                        float3  _S1761 = coatSeries(_S1760, material_31);
                        float3  _S1762 = reflectedHalf(_S1751, throughput_9);
                        bool _S1763 = b_9 == 1U;
                        if(_S1763)
                        {
                            float3  _S1764 = refractedHalf(_S1751, throughput_9, (&surface_11)->smooth_n, _S1512.x, _S1512.y);
                            throughput_10 = _S1764;
                        }
                        else
                        {
                            throughput_10 = _S1762;
                        }
                        Facets _S1765 = facets_8;
                        float3  _S1766 = facets_8.coat_h;
                        bool _S1767 = (dot_0(_S1766, _S1766)) > 0.0f;
                        float3  _S1768 = _slang_select(_S1767, _S1762,_S1260);
                        float _S1769 = _S1512.x;
                        float _S1770 = _S1512.y;
                        Weights _S1771 = lobeWeights(_S1751, _S1752, _S1754, facets_8.h, _S1765.coat_h, throughput_10, _S1768, _S1758, _S1759, _S1760, _S1761, material_31, _S1769, _S1770);
                        switch(b_9)
                        {
                        case 0U:
                            {
                                float _S1772 = diffusePDF(_S1755, (F32_abs((_S1482))), material_31, _S1771);
                                float3  _S1773 = diffuseBSDF(throughput_9, _S1754, material_31, _S1771);
                                spread_4 = _S1772;
                                throughput_11 = _S1773;
                                break;
                            }
                        case 1U:
                            {
                                float _S1774 = dot_0(throughput_9, throughput_10);
                                float _S1775 = vndfPDF(_S1752, throughput_10, _S1754, (F32_abs((_S1482))), _S1757, _S1758, _S1771.v_dot_h);
                                float _S1776 = refractPDF(_S1774, _S1775, _S1771, _S1769, _S1770);
                                float _S1777 = maskingG1(throughput_9, _S1754, -1.0f, _S1757, _S1758);
                                float3  _S1778 = refractBSDF(_S1777, material_31, _S1771);
                                spread_4 = _S1776;
                                throughput_11 = _S1778;
                                break;
                            }
                        case 4U:
                            {
                                float _S1779 = sheenVelvetPDF(_S1755, (F32_abs((_S1482))), _S1771);
                                float3  _S1780 = sheenVelvetBSDF(throughput_9, _S1752, _S1762, _S1754, material_31, _S1771);
                                spread_4 = _S1779;
                                throughput_11 = _S1780;
                                break;
                            }
                        case 5U:
                            {
                                float _S1781 = coatPDF(_S1752, _S1768, _S1760, _S1771);
                                float3  _S1782 = coatBSDF(_S1771);
                                spread_4 = _S1781;
                                throughput_11 = _S1782;
                                break;
                            }
                        case 6U:
                            {
                                ToonProfile _S1783 = toonProfile(_S1752, _S1754, material_31);
                                float _S1784 = toonPDF(throughput_9, _S1754, _S1783, _S1771);
                                float3  _S1785 = toonBSDF(throughput_9, _S1754, _S1783, _S1771);
                                spread_4 = _S1784;
                                throughput_11 = _S1785;
                                break;
                            }
                        default:
                            {
                                float _S1786 = vndfPDF(_S1752, throughput_10, _S1754, (F32_abs((_S1482))), _S1757, _S1758, _S1771.v_dot_h);
                                float _S1787 = reflectPDF(_S1786, _S1771);
                                float _S1788 = maskingG1(throughput_9, _S1754, 1.0f, _S1757, _S1758);
                                float3  _S1789 = reflectBSDF(_S1788, _S1771);
                                spread_4 = _S1787;
                                throughput_11 = _S1789;
                                break;
                            }
                        }
                        bool _S1790 = spread_4 > 0.0f;
                        if(_S1790)
                        {
                            if(_S1515)
                            {
                                float3  lobe_throughput_0 = throughput_11 * make_float3 (sky_pdf_4);
                                chain_throughput_3 = lobe_throughput_0;
                            }
                            else
                            {
                                chain_throughput_3 = throughput_11;
                            }
                            SampleBSDF _S1791 = SampleBSDF_x24init_0(throughput_9, chain_throughput_3, (&surface_11)->random_state, _S1763, b_9, spread_4);
                            lobe_5 = _S1791;
                        }
                    }
                }
            }
            bool _S1792 = b_9 == 0U;
            if(_S1792)
            {
                _S1686 = true;
            }
            else
            {
                _S1686 = b_9 == 4U;
            }
            if(_S1686)
            {
                _S1687 = true;
            }
            else
            {
                _S1687 = b_9 == 6U;
            }
            BSDFMaterial _S1793 = material_31;
            BSDFMaterial _S1794 = material_31;
            bool _S1795 = b_9 == 5U;
            float _S1796 = _slang_select(_S1795, _S1794.coat_roughness,_S1793.roughness);
            bool _S1797 = !_S1505;
            if(_S1797)
            {
                _S1688 = !_S1687;
            }
            else
            {
                _S1688 = false;
            }
            if(_S1688)
            {
                bool _S1798 = _S1796 == 0.0f;
                if(_S1798)
                {
                    _S1689 = true;
                }
                else
                {
                    bool _S1799 = b_9 == 1U;
                    if(_S1799)
                    {
                        _S1689 = (_S1512.x) == (_S1512.y);
                    }
                    else
                    {
                        _S1689 = false;
                    }
                }
            }
            else
            {
                _S1689 = false;
            }
            if(_S1797)
            {
                _S1690 = b_9 == 1U;
            }
            else
            {
                _S1690 = false;
            }
            if(_S1690)
            {
                straight_0 = (material_31.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_1)
            {
                _S1691 = _S1797;
            }
            else
            {
                _S1691 = false;
            }
            if(_S1691)
            {
                _S1692 = b_9 == 1U;
            }
            else
            {
                _S1692 = false;
            }
            if(_S1692)
            {
                _S1693 = (_S1512.x) == (_S1512.y);
            }
            else
            {
                _S1693 = false;
            }
            BSDFMaterial _S1800 = material_31;
            bool _S1801 = isTranslucent_0(&_S1800);
            if(_S1801)
            {
                _S1694 = _S1792;
            }
            else
            {
                _S1694 = false;
            }
            if(_S1694)
            {
                _S1695 = (dot_0(throughput_9, (&surface_11)->geometry_n)) < 0.0f;
            }
            else
            {
                _S1695 = false;
            }
            bool _S1802 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1802)
            {
                if(_S1687)
                {
                    collides_1 = true;
                }
                else
                {
                    collides_1 = ((&lobe_5)->pdf * (&prev_2)->cos / ((&hit_2)->distance * (&hit_2)->distance) * threshold_1) <= 1.0f;
                }
            }
            else
            {
                collides_1 = false;
            }
            bool _S1803 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1803)
            {
                if(_S1687)
                {
                    _S1696 = true;
                }
                else
                {
                    _S1696 = _S1796 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1696 = false;
            }
            bool _S1804 = _S1266 == 1U;
            if(_S1804)
            {
                _S1697 = true;
            }
            else
            {
                _S1697 = _S1266 == 2U;
            }
            bool _S1805 = environmentMapped_0();
            if(nee_3)
            {
                _S1698 = !_S1689;
            }
            else
            {
                _S1698 = false;
            }
            if(_S1698)
            {
                _S1699 = !wrong_side_0;
            }
            else
            {
                _S1699 = false;
            }
            if(_S1699)
            {
                _S1700 = ((&lobe_5)->pdf) > 0.0f;
            }
            else
            {
                _S1700 = false;
            }
            if(_S1700)
            {
                if(_S1552)
                {
                    _S1701 = collides_1;
                }
                else
                {
                    _S1701 = false;
                }
                if(_S1701)
                {
                    if(_S1697)
                    {
                        _S1702 = true;
                    }
                    else
                    {
                        if(_S1560)
                        {
                            _S1702 = _S1271;
                        }
                        else
                        {
                            _S1702 = false;
                        }
                        if(_S1702)
                        {
                            _S1703 = _S1805;
                        }
                        else
                        {
                            _S1703 = false;
                        }
                        _S1702 = _S1703;
                    }
                }
                else
                {
                    _S1702 = false;
                }
                if(_S1702)
                {
                    _S1703 = true;
                }
                else
                {
                    bool _S1806 = !_S1552;
                    if(_S1806)
                    {
                        uint _S1807 = (fcptMaxBounces());
                        _S1703 = b_7 < _S1807;
                    }
                    else
                    {
                        _S1703 = false;
                    }
                    if(_S1703)
                    {
                        bool _S1808 = !viewed_2;
                        if(_S1808)
                        {
                            _S1704 = true;
                        }
                        else
                        {
                            if(_S1696)
                            {
                                if(_S1697)
                                {
                                    _S1704 = true;
                                }
                                else
                                {
                                    bool _S1809 = _S1265 == 3U;
                                    if(_S1809)
                                    {
                                        _S1704 = _S1805;
                                    }
                                    else
                                    {
                                        _S1704 = false;
                                    }
                                }
                            }
                            else
                            {
                                _S1704 = false;
                            }
                        }
                    }
                    else
                    {
                        _S1704 = false;
                    }
                    _S1703 = _S1704;
                }
                _S1701 = _S1703;
            }
            else
            {
                _S1701 = false;
            }
            float _S1810 = (&lobe_5)->pdf;
            if(_S1515)
            {
                _S1702 = _S1797;
            }
            else
            {
                _S1702 = false;
            }
            if(_S1702)
            {
                _S1703 = _S1701;
            }
            else
            {
                _S1703 = false;
            }
            if(_S1703)
            {
                if(refracted_9)
                {
                    _S1704 = true;
                }
                else
                {
                    BSDFMaterial _S1811 = material_31;
                    bool _S1812 = isTranslucent_0(&_S1811);
                    if(_S1812)
                    {
                        _S1704 = _S1792;
                    }
                    else
                    {
                        _S1704 = false;
                    }
                    if(_S1704)
                    {
                        _S1705 = (dot_0((&surface_11)->smooth_n, throughput_9) * _S1482) < 0.0f;
                    }
                    else
                    {
                        _S1705 = false;
                    }
                    _S1704 = _S1705;
                }
                float _S1813 = closuresDensity_0((&ray_4)->unit_direction, throughput_9, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_16, _S1512.x, _S1512.y, _S1704, (&surface_11)->random_state);
                spread_4 = _S1813;
            }
            else
            {
                spread_4 = _S1810;
            }
            if(nee_3)
            {
                _S1704 = !_S1689;
            }
            else
            {
                _S1704 = false;
            }
            if(_S1704)
            {
                _S1705 = !wrong_side_0;
            }
            else
            {
                _S1705 = false;
            }
            bool _S1814;
            if(_S1705)
            {
                float3  _S1815 = (&surface_11)->smooth_n;
                float3  _S1816 = - (&surface_11)->smooth_n;
                float3  _S1817 = _slang_select(_S1695, _S1816,_S1815);
                float3  _S1818 = (&ray_4)->origin;
                float3  _S1819 = (&surface_11)->smooth_n;
                float3  _S1820 = _slang_select(_S1509, _S1260,_S1819);
                NEEVertex _S1821 = NEEVertex_x24init_0(false, spread_4, _S1818, _S1820, (&ray_4)->origin + make_float3 ((&surface_11)->geometry_offset) * _S1817);
                nee_vertex_2 = _S1821;
            }
            else
            {
                if(_S1505)
                {
                    passes_2 = true;
                }
                else
                {
                    passes_2 = b_9 != 1U;
                }
                if(passes_2)
                {
                    _S1814 = true;
                }
                else
                {
                    _S1814 = (_S1512.x) != (_S1512.y);
                }
                if(_S1814)
                {
                    (&nee_vertex_2)->none = true;
                }
            }
            if(_S1552)
            {
                bool _S1822 = !collides_1;
                if(_S1822)
                {
                    return _S1261;
                }
                bool _S1823 = _S1266 != 1U;
                if(_S1823)
                {
                    passes_2 = _S1266 != 2U;
                }
                else
                {
                    passes_2 = false;
                }
                if(passes_2)
                {
                    if(_S1560)
                    {
                        is_inside_6 = _S1271;
                    }
                    else
                    {
                        is_inside_6 = false;
                    }
                    if(is_inside_6)
                    {
                        float _S1824 = _slang_select(nee_3, spread_4,0.0f);
                        float _S1825 = escapeWeight_0(_S1824, _S1709);
                        density_16 = _S1825;
                    }
                    else
                    {
                        density_16 = 1.0f;
                    }
                    return Shift_x24init_0(throughput_7 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf)) * first_r_0->radiance * make_float3 (density_16) / make_float3 (first_r_0->jac), density_14 * (&lobe_5)->pdf / first_r_0->jac);
                }
                float3  _S1826 = throughput_7 * make_float3 ((&lobe_5)->pdf);
                float _S1827 = density_14 * (&lobe_5)->pdf;
                throughput_10 = _S1826;
                density_16 = _S1827;
            }
            else
            {
                throughput_10 = throughput_7;
                density_16 = density_14;
            }
            uint _S1828 = (fcptLayers((hit_2)));
            bool _S1829 = _S1828 > 1U;
            if(_S1829)
            {
                passes_2 = (b_9 == 1U) != passed_1;
            }
            else
            {
                passes_2 = false;
            }
            if(viewed_2)
            {
                _S1814 = passes_2;
            }
            else
            {
                _S1814 = false;
            }
            if(_S1814)
            {
                return _S1261;
            }
            bool _S1830;
            if(replay_1)
            {
                _S1830 = b_7 <= _S1275;
            }
            else
            {
                _S1830 = false;
            }
            bool _S1831;
            if(_S1830)
            {
                _S1831 = _S1481;
            }
            else
            {
                _S1831 = false;
            }
            bool _S1832;
            if(_S1831)
            {
                _S1832 = collides_1;
            }
            else
            {
                _S1832 = false;
            }
            bool _S1833;
            if(_S1832)
            {
                _S1833 = true;
            }
            else
            {
                if(viewed_2)
                {
                    _S1833 = !_S1696;
                }
                else
                {
                    _S1833 = false;
                }
            }
            if(_S1833)
            {
                return _S1261;
            }
            if(viewed_2)
            {
                float3  _S1834 = throughput_10 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf));
                float _S1835 = (&lobe_5)->pdf;
                throughput_11 = _S1834;
                density_17 = _S1835;
            }
            else
            {
                float3  _S1836 = throughput_10 * max_0((&lobe_5)->throughput, _S1260);
                throughput_11 = _S1836;
                density_17 = density_16;
            }
            bool _S1837;
            if(_S1524)
            {
                _S1837 = !_S1539;
            }
            else
            {
                _S1837 = false;
            }
            bool _S1838;
            if(_S1837)
            {
                _S1838 = _S1481;
            }
            else
            {
                _S1838 = false;
            }
            bool _S1839;
            if(_S1838)
            {
                _S1839 = collides_1;
            }
            else
            {
                _S1839 = false;
            }
            if(_S1839)
            {
                chain_2 = here_0;
                uint _S1840 = insertBits_0((&chain_2)->path, b_9, 18U, 3U);
                uint _S1841 = _slang_select(nee_3, 1U,0U);
                uint _S1842 = insertBits_0(_S1840, _S1841, 21U, 1U);
                (&chain_2)->path = _S1842;
                float _S1843 = (&chain_2)->jac * (&lobe_5)->pdf;
                (&chain_2)->jac = _S1843;
                (&chain_2)->dir = throughput_9;
                chain_throughput_3 = throughput_11;
            }
            else
            {
                chain_throughput_3 = chain_throughput_2;
            }
            Vertex _S1844 = Vertex_x24init_0(_S1696, b_9, (&lobe_5)->pdf, (F32_abs((dot_0((&surface_11)->geometry_n, throughput_9)))), is_inside_7);
            prev_2 = _S1844;
            bool _S1845 = b_9 == 1U;
            bool _S1846;
            if(_S1845)
            {
                _S1846 = (_S1512.x) == (_S1512.y);
            }
            else
            {
                _S1846 = false;
            }
            float sky_pdf_5 = _slang_select(_S1846, sky_pdf_3,spread_4);
            float _S1847 = _slang_select(_S1505, 0.0f,sky_pdf_5);
            float _S1848 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_5)->pdf))))), (3.14159274101257324f)));
            bool _S1849 = !_S1689;
            float _S1850 = _slang_select(_S1849, _S1848,0.0f);
            float _S1851 = spread_3 + _S1850;
            bool _S1852;
            if(refracted_9)
            {
                _S1852 = !_S1695;
            }
            else
            {
                _S1852 = false;
            }
            bool is_inside_8;
            if(_S1852)
            {
                bool _S1853 = !is_inside_7;
                is_inside_8 = _S1853;
            }
            else
            {
                is_inside_8 = is_inside_7;
            }
            FKSurface _S1854 = surface_11;
            bool _S1855 = boundsVolume_0(&_S1854);
            bool _S1856;
            if(_S1855)
            {
                _S1856 = !passes_2;
            }
            else
            {
                _S1856 = false;
            }
            if(_S1856)
            {
                FKSurface faced_2 = surface_11;
                float3  _S1857 = (&surface_11)->geometry_n;
                float3  _S1858 = - (&surface_11)->geometry_n;
                float3  _S1859 = _slang_select(turned_2, _S1858,_S1857);
                (&faced_2)->geometry_n = _S1859;
                FKMedium _S1860 = Medium_x24init_0(scatter_in_1, extinction_in_1, g_in_1);
                FKMedium _S1861 = (fcptOutsideMedium((hit_2)));
                FKSurface _S1862 = faced_2;
                FKMedium _S1863 = _S1860;
                FKMedium _S1864 = _S1861;
                MediumSides _S1865 = mediumSides_0(&_S1862, &_S1863, filling_3, (&ray_4)->unit_direction, &_S1864);
                bool _S1866 = ((dot_0(throughput_9, (&surface_11)->geometry_n)) > 0.0f) == ((dot_0((&surface_11)->geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S1867 = _slang_select(_S1866, _S1865.front.scatter,_S1865.behind.scatter);
                scatter_in_1 = _S1867;
                float3  _S1868 = scatter_in_1;
                float _S1869 = upsample(scatter_in_1, wavelength_16);
                float3  _S1870 = make_float3 (_S1869);
                float3  _S1871 = _slang_select(_S1547, _S1870,_S1868);
                scatter_in_1 = _S1871;
                float3  _S1872 = _slang_select(_S1866, _S1865.front.extinction,_S1865.behind.extinction);
                extinction_in_1 = _S1872;
                float3  _S1873 = extinction_in_1;
                float _S1874 = upsample(extinction_in_1, wavelength_16);
                float3  _S1875 = make_float3 (_S1874);
                float3  _S1876 = _slang_select(_S1547, _S1875,_S1873);
                extinction_in_1 = _S1876;
                float _S1877 = _slang_select(_S1866, _S1865.front.g,_S1865.behind.g);
                g_in_1 = _S1877;
                uint _S1878 = _S1865.fillings.x;
                uint _S1879 = _S1865.fillings.y;
                uint _S1880 = _slang_select(_S1866, _S1879,_S1878);
                bool _S1881 = (fcptVaryingUsed());
                uint _S1882 = _slang_select(_S1881, _S1880,4294967295U);
                filling_3 = _S1882;
            }
            (&ray_4)->unit_direction = throughput_9;
            bool _S1883 = !passes_2;
            if(_S1883)
            {
                float _S1884 = (&surface_11)->geometry_offset;
                float _S1885 = _slang_select(straight_0, 0.0f,_S1884);
                float3  _S1886 = (&surface_11)->smooth_n;
                float3  _S1887 = - (&surface_11)->smooth_n;
                bool _S1888 = is_inside_8 != _S1695;
                float3  _S1889 = _slang_select(_S1888, _S1887,_S1886);
                float3  _S1890 = (&ray_4)->origin + make_float3 (_S1885) * _S1889;
                (&ray_4)->origin = _S1890;
            }
            throughput_10 = throughput_11;
            chain_throughput_2 = chain_throughput_3;
            density_16 = density_17;
            viewed_2 = _S1693;
            sky_pdf_4 = _S1847;
            spread_4 = _S1851;
            reconnection_1 = f_15;
            is_inside_6 = is_inside_8;
        }
        else
        {
            (&prev_2)->rough = false;
            (&prev_2)->pdf = 0.0f;
            throughput_10 = throughput_7;
            density_16 = density_14;
            passes_2 = passes_1;
            viewed_2 = viewed_1;
            sky_pdf_4 = 0.0f;
            spread_4 = spread_3;
            straight_0 = false;
            is_inside_6 = is_inside_7;
        }
        uint _S1891 = (fcptMaxBounces());
        bool _S1892 = b_7 >= _S1891;
        if(_S1892)
        {
            if(nee_3)
            {
                _S1600 = true;
            }
            else
            {
                _S1600 = !scatter_2;
            }
            if(_S1600)
            {
                refracted_9 = true;
            }
            else
            {
                uint _S1893 = (fcptMaxBounces());
                refracted_9 = b_7 > _S1893;
            }
            _S1600 = refracted_9;
        }
        else
        {
            _S1600 = false;
        }
        if(replay_1)
        {
            refracted_9 = _S1600;
        }
        else
        {
            refracted_9 = false;
        }
        if(refracted_9)
        {
            return _S1261;
        }
        if(_S1524)
        {
            if(collides_0)
            {
                float3  _S1894 = pathColor(throughput_10 * emission_1, spectral_weight_2, wavelength_16);
                Reservoir candidate_7 = chain_2;
                uint _S1895 = extractBits_0((&chain_2)->path, 10U, 2U);
                bool _S1896 = _S1895 == 1U;
                if(_S1896)
                {
                    float3  _S1897 = safeDivide(_S1894, chain_throughput_2);
                    (&candidate_7)->radiance = _S1897;
                }
                Reservoir _S1898 = withEnd(candidate_7, 2U, b_7, _S1894);
                offer(sel_2, _S1898, _S1894 * make_float3 (scale_3) / make_float3 (density_16));
            }
            if(collides_0)
            {
                _S1601 = true;
            }
            else
            {
                _S1601 = scatter_2;
            }
            if(_S1601)
            {
                float _S1899 = survivalProbability(abs_0(throughput_10), density_16);
                density_17 = _S1899;
            }
            else
            {
                density_17 = 1.0f;
            }
            if(_S1600)
            {
                _S1686 = true;
            }
            else
            {
                bool _S1900 = density_17 < 1.0f;
                if(_S1900)
                {
                    uint _S1901 = noiseAddress(first_r_0->seed, b_7);
                    Random _S1902 = draw(_S1901, 8U);
                    _S1686 = density_17 < (_S1902.value);
                }
                else
                {
                    _S1686 = false;
                }
            }
            if(_S1686)
            {
                break;
            }
            float _S1903 = density_16 * density_17;
            density_17 = _S1903;
        }
        else
        {
            density_17 = density_16;
        }
        uint _S1904 = layer_2 ^ 1U;
        uint _S1905 = _slang_select(passes_2, _S1904,0U);
        if(passes_2)
        {
            (&prev_2)->rough = false;
            (&hit_2)->distance = 0.0f;
            b_9 = b_7;
            viewed_1 = viewed_2;
            spread_3 = spread_4;
            throughput_5 = throughput_10;
            density_13 = density_17;
            sky_pdf_3 = sky_pdf_4;
            uint _S1906 = b_9 + 1U;
            b_7 = _S1906;
            layer_2 = _S1905;
            passed_1 = passes_2;
            passes_1 = false;
            raster_1 = _S1442;
            continue;
        }
        if(straight_0)
        {
            _S1601 = true;
        }
        else
        {
            _S1601 = _S1505;
        }
        if(_S1601)
        {
            _S1686 = true;
        }
        else
        {
            _S1686 = collides_0;
        }
        bool _S1907 = !_S1686;
        if(_S1907)
        {
            hit_2 = _S1570;
        }
        FKRay _S1908 = ray_4;
        float _S1909 = distance_3(reconnection_1, (&ray_4)->origin) * 1.0010000467300415f;
        if(replay_1)
        {
            wrong_side_0 = _S1553;
        }
        else
        {
            wrong_side_0 = false;
        }
        if(wrong_side_0)
        {
            _S1687 = _S1265 == 1U;
        }
        else
        {
            _S1687 = false;
        }
        float _S1910 = _slang_select(_S1687, _S1909,4.294967296e+09f);
        FKHit _S1911 = (fcptTraverseInstanceBVH((_S1908), (_S1450), (_S1910), (!_S1505), (hit_2), (viewed_2)));
        hit_2 = _S1911;
        if(replay_1)
        {
            _S1688 = _S1553;
        }
        else
        {
            _S1688 = false;
        }
        if(_S1688)
        {
            _S1689 = _S1265 == 1U;
        }
        else
        {
            _S1689 = false;
        }
        if(_S1689)
        {
            _S1690 = ((&hit_2)->instance_index) == (_S1276.instance_index);
        }
        else
        {
            _S1690 = false;
        }
        if(_S1690)
        {
            _S1691 = ((&hit_2)->triangle_index) == (_S1276.triangle_index);
        }
        else
        {
            _S1691 = false;
        }
        if(_S1691)
        {
            (&hit_2)->uv = _S1276.uv;
            float _S1912 = distance_3(reconnection_1, (&ray_4)->origin);
            (&hit_2)->distance = _S1912;
        }
        if(replay_1)
        {
            _S1692 = _S1553;
        }
        else
        {
            _S1692 = false;
        }
        if(_S1692)
        {
            _S1693 = _S1265 == 3U;
        }
        else
        {
            _S1693 = false;
        }
        if(_S1693)
        {
            _S1694 = ((&hit_2)->instance_index) != 4294967295U;
        }
        else
        {
            _S1694 = false;
        }
        if(_S1694)
        {
            return _S1261;
        }
        Reservoir _S1913 = chain_2;
        uint _S1914 = filling_3;
        for(;;)
        {
            bool _S1915 = (fcptVaryingUsed());
            if(_S1915)
            {
                _S1695 = _S1914 != 4294967295U;
            }
            else
            {
                _S1695 = false;
            }
            if(_S1695)
            {
                float _S1916 = (fcptMajorant((_S1914)));
                bool _S1917 = _S1916 > 0.0f;
                collides_1 = _S1917;
            }
            else
            {
                bool _S1918 = any_0(scatter_in_1 > make_float3 (0.0f));
                collides_1 = _S1918;
            }
            if(replay_1)
            {
                _S1696 = _S1553;
            }
            else
            {
                _S1696 = false;
            }
            if(_S1696)
            {
                _S1697 = _S1265 == 1U;
            }
            else
            {
                _S1697 = false;
            }
            if(_S1697)
            {
                _S1698 = collides_1;
            }
            else
            {
                _S1698 = false;
            }
            if(_S1698)
            {
                ended_0 = _S1261;
                sky_pdf_2 = sky_pdf_4;
                spread_1 = spread_4;
                width_3 = width_5;
                density_12 = density_17;
                throughput_9 = throughput_10;
                b_9 = b_7;
                _S1699 = true;
                break;
            }
            bool _S1919 = (&prev_2)->rough;
            if(_S1919)
            {
                _S1699 = !collides_1;
            }
            else
            {
                _S1699 = false;
            }
            (&prev_2)->rough = _S1699;
            uint _S1920 = first_r_0->seed;
            uint _S1921 = b_7 + 320U;
            bool _S1922 = b_7 == 4294967295U;
            uint _S1923 = _slang_select(_S1922, 384U,_S1921);
            uint _S1924 = stream(_S1920, _S1923);
            uint tracking_1 = _S1924;
            weight_3 = _S1445;
            glowed_1 = _S1260;
            b_9 = b_7;
            throughput_11 = throughput_10;
            density_12 = density_17;
            spread_1 = spread_4;
            width_3 = width_5;
            sky_pdf_2 = sky_pdf_4;
            for(;;)
            {
                if(((&hit_2)->instance_index) != 4294967295U)
                {
                }
                else
                {
                    _S1309 = int(2);
                    break;
                }
                float _S1925 = (&hit_2)->distance;
                if(_S1695)
                {
                    float3  _S1926 = (&ray_4)->origin;
                    float3  _S1927 = (&ray_4)->unit_direction;
                    float _S1928 = (&hit_2)->distance;
                    bool _S1929 = b_9 == 4294967295U;
                    uint _S1930 = _slang_select(_S1929, 0U,b_9);
                    uint _S1931 = (&prev_2)->lobe;
                    uint _S1932 = _slang_select(_S1929, 3U,_S1931);
                    float _S1933 = (fcptTrackMedium((_S1914), (_S1926), (_S1927), (_S1928), (&tracking_1), (&weight_3), (&glowed_1), (&scatter_in_1), (&extinction_in_1), (&g_in_1), (_S1930), (_S1932), (_S1929)));
                    spread_2 = _S1933;
                }
                else
                {
                    if(collides_1)
                    {
                        uint _S1934 = noiseAddress(_S1920, b_9);
                        Random _S1935 = draw(_S1934, 10U);
                        float _S1936 = 3.0f * _S1935.value;
                        uint _S1937 = (U32_min((uint(_S1936)), (2U)));
                        float _S1938 = - (F32_log((1.0f - (_S1936 - float(_S1937))))) / *_slang_vector_get_element_ptr(&scatter_in_1, _S1937);
                        spread_2 = _S1938;
                    }
                    else
                    {
                        spread_2 = _S1925;
                    }
                }
                bool _S1939 = !(spread_2 < ((&hit_2)->distance));
                if(_S1939)
                {
                    _S1309 = int(2);
                    break;
                }
                fcptScattered((scatter_in_1), (extinction_in_1));
                if(_S1695)
                {
                    _S1700 = _S1524;
                }
                else
                {
                    _S1700 = false;
                }
                if(_S1700)
                {
                    uint _S1940 = b_9 + 1U;
                    uint _S1941 = (fcptMaxBounces());
                    _S1701 = _S1940 <= _S1941;
                }
                else
                {
                    _S1701 = false;
                }
                if(_S1701)
                {
                    float3  _S1942 = pathColor(throughput_11 * glowed_1, spectral_weight_2, wavelength_16);
                    float3  _S1943 = _S1942 / make_float3 (density_12);
                    float3  _S1944 = sel_2->glow + _S1943;
                    sel_2->glow = _S1944;
                }
                else
                {
                }
                glowed_1 = _S1260;
                uint b_10 = b_9 + 1U;
                uint _S1945 = (fcptMaxBounces());
                bool _S1946 = b_10 > _S1945;
                if(_S1946)
                {
                    _S1309 = int(1);
                    ended_0 = _S1261;
                    spread_2 = spread_1;
                    width_4 = width_3;
                    throughput_9 = throughput_11;
                    b_6 = b_10;
                    break;
                }
                float3  _S1947 = (&ray_4)->origin + make_float3 (spread_2) * (&ray_4)->unit_direction;
                (&ray_4)->origin = _S1947;
                bool _S1948 = !_S1695;
                if(_S1948)
                {
                    float3  _S1949 = flightWeight_0(scatter_in_1, extinction_in_1, spread_2, true);
                    float3  _S1950 = throughput_11 * _S1949;
                    throughput_9 = _S1950;
                }
                else
                {
                    if(_S1547)
                    {
                        float _S1951 = upsample(weight_3, wavelength_16);
                        float3  _S1952 = throughput_11 * make_float3 (_S1951);
                        throughput_9 = _S1952;
                    }
                    else
                    {
                        float3  _S1953 = throughput_11 * weight_3;
                        throughput_9 = _S1953;
                    }
                }
                uint _S1954 = stream(_S1920, b_10 + 320U);
                tracking_1 = _S1954;
                weight_3 = _S1445;
                float width_9 = width_3 + spread_1 * spread_2;
                float _S1955 = spread_1 + 3.14159274101257324f;
                if(_S1524)
                {
                    _S1702 = true;
                }
                else
                {
                    bool _S1956 = b_10 == _S1275;
                    if(_S1956)
                    {
                        _S1702 = _S1948;
                    }
                    else
                    {
                        _S1702 = false;
                    }
                }
                if(_S1702)
                {
                    float3  _S1957 = (&ray_4)->origin;
                    float3  _S1958 = (&ray_4)->unit_direction;
                    float3  _S1959 = (&ray_4)->unit_direction;
                    uint _S1960 = noiseAddress(_S1920, b_10);
                    float3  _S1961 = extinction_in_1;
                    float3  _S1962 = extinction_in_1;
                    uint2  _S1963 = make_uint2 (_S1914);
                    float3  _S1964 = (&ray_4)->unit_direction;
                    uint _S1965 = arrivalLobe_0(b_10, (&prev_2)->lobe);
                    FKHit _S1966 = _S1570;
                    ShadowContext _S1967 = ShadowContext_x24init_0(_S1961, _S1962, _S1963, _S1964, b_10, _S1965, false, spread_2, width_9, &_S1966, false);
                    ShadowContext _S1968 = _S1967;
                    TreeSample _S1969 = sampleLightTree_0(_S1957, _S1958, _S1959, 0.0f, true, _S1960, &_S1968);
                    float _S1970 = phaseHG_0(g_in_1, dot_0((&ray_4)->unit_direction, _S1969.dir));
                    uint _S1971 = (fcptMaxBounces());
                    bool _S1972 = b_10 < _S1971;
                    if(_S1972)
                    {
                        _S1703 = (_S1969.density) > 0.0f;
                    }
                    else
                    {
                        _S1703 = false;
                    }
                    float _S1973 = _slang_select(_S1703, _S1970,0.0f);
                    float3  _S1974 = throughput_9 * _S1969.radiance;
                    float _S1975 = powerHeuristic(_S1969.density, _S1973);
                    float3  _S1976 = pathColor(_S1974 * make_float3 (_S1970 * _S1975), spectral_weight_2, wavelength_16);
                    f_15 = _S1976;
                }
                else
                {
                    f_15 = _S1260;
                }
                if(replay_1)
                {
                    _S1703 = b_10 == _S1275;
                }
                else
                {
                    _S1703 = false;
                }
                if(_S1703)
                {
                    bool _S1977 = _S1265 == 2U;
                    if(_S1977)
                    {
                        float _S1978 = resamplingTarget(f_15);
                        _S1704 = _S1978 > 0.0f;
                    }
                    else
                    {
                        _S1704 = false;
                    }
                    if(_S1704)
                    {
                        Shift _S1979 = Shift_x24init_0(f_15, 1.0f);
                        _S1309 = int(1);
                        ended_0 = _S1979;
                        spread_2 = _S1955;
                        width_4 = width_9;
                        b_6 = b_10;
                        break;
                    }
                    _S1309 = int(1);
                    ended_0 = _S1261;
                    spread_2 = _S1955;
                    width_4 = width_9;
                    b_6 = b_10;
                    break;
                }
                if(replay_1)
                {
                    uint _S1980 = (fcptMaxBounces());
                    _S1704 = b_10 >= _S1980;
                }
                else
                {
                    _S1704 = false;
                }
                if(_S1704)
                {
                    _S1309 = int(1);
                    ended_0 = _S1261;
                    spread_2 = _S1955;
                    width_4 = width_9;
                    b_6 = b_10;
                    break;
                }
                if(_S1524)
                {
                    Reservoir candidate_8 = _S1913;
                    uint _S1981 = extractBits_0(_S1913.path, 24U, 8U);
                    uint _S1982 = insertBits_0(0U, _S1981, 24U, 8U);
                    uint _S1983 = extractBits_0(_S1913.path, 10U, 2U);
                    bool _S1984 = _S1983 == 1U;
                    if(_S1984)
                    {
                        float3  _S1985 = safeDivide(f_15, chain_throughput_2);
                        (&candidate_8)->radiance = _S1985;
                    }
                    else
                    {
                        uint _S1986 = insertBits_0(_S1982, b_10 + 1U, 5U, 5U);
                        uint _S1987 = insertBits_0(_S1986, 2U, 10U, 2U);
                        (&candidate_8)->path = _S1987;
                    }
                    Reservoir _S1988 = withEnd(candidate_8, 0U, b_10, f_15);
                    offer(sel_2, _S1988, f_15 * make_float3 (scale_3) / make_float3 (density_12));
                    float _S1989 = survivalProbability(abs_0(throughput_9), density_12);
                    uint _S1990 = (fcptMaxBounces());
                    bool _S1991 = b_10 >= _S1990;
                    if(_S1991)
                    {
                        _S1705 = true;
                    }
                    else
                    {
                        bool _S1992 = _S1989 < 1.0f;
                        if(_S1992)
                        {
                            uint _S1993 = noiseAddress(_S1920, b_10);
                            Random _S1994 = draw(_S1993, 8U);
                            _S1705 = _S1989 < (_S1994.value);
                        }
                        else
                        {
                            _S1705 = false;
                        }
                    }
                    if(_S1705)
                    {
                        _S1309 = int(1);
                        ended_0 = _S1261;
                        spread_2 = _S1955;
                        width_4 = width_9;
                        b_6 = b_10;
                        break;
                    }
                    float _S1995 = density_12 * _S1989;
                    density_12 = _S1995;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S1996 = noiseAddress(_S1920, b_10);
                float3  _S1997 = samplePhase_0(g_in_1, (&ray_4)->unit_direction, _S1996, &phase_pdf_1);
                (&ray_4)->unit_direction = _S1997;
                NEEVertex _S1998 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_4)->origin, _S1260, (&ray_4)->origin);
                nee_vertex_2 = _S1998;
                Vertex _S1999 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_6);
                prev_2 = _S1999;
                float _S2000 = (&prev_2)->pdf;
                FKRay _S2001 = ray_4;
                FKHit _S2002 = (fcptTraverseInstanceBVH((_S2001), (true), (4.294967296e+09f), (false), (_S1570), (false)));
                hit_2 = _S2002;
                b_9 = b_10;
                throughput_11 = throughput_9;
                spread_1 = _S1955;
                width_3 = width_9;
                sky_pdf_2 = _S2000;
            }
            if(_S1309 != int(2))
            {
                spread_1 = spread_2;
                width_3 = width_4;
                b_9 = b_6;
                _S1699 = true;
                break;
            }
            ended_0 = _S1261;
            throughput_9 = throughput_11;
            _S1699 = false;
            break;
        }
        if(_S1699)
        {
            return ended_0;
        }
        if(viewed_2)
        {
            _S1700 = b_9 == b_7;
        }
        else
        {
            _S1700 = false;
        }
        bool _S2003 = ((&hit_2)->instance_index) == 4294967295U;
        if(_S2003)
        {
            uint _S2004 = (fcptMaxBounces());
            bool _S2005 = b_9 > _S2004;
            if(_S2005)
            {
                is_inside_6 = !straight_0;
            }
            else
            {
                is_inside_6 = false;
            }
            if(is_inside_6)
            {
                return _S1261;
            }
            Reservoir _S2006 = chain_2;
            FKRay _S2007 = ray_4;
            Vertex _S2008 = prev_2;
            NEEVertex _S2009 = nee_vertex_2;
            Shift _S2010 = escape_0(first_r_0, replay_1, _S1275, _S1265, _S1263, _S1266, scale_3, strata_2, &_S2006, chain_throughput_2, b_9, &_S2007, throughput_9, density_12, &_S2008, &_S2009, sky_pdf_2, spectral_weight_2, wavelength_16, sel_2);
            return _S2010;
        }
        FKHit _S2011 = hit_2;
        uint _S2012 = filling_3;
        float3  _S2013 = scatter_in_1;
        float3  _S2014 = extinction_in_1;
        float3  _S2015 = weight_3;
        float3  _S2016 = glowed_1;
        uint _S2017 = (fcptMaxBounces());
        bool _S2018 = b_9 >= _S2017;
        float3  _S2019 = _slang_select(_S2018, _S1260,_S2016);
        float3  _S2020 = (&ray_4)->origin + make_float3 (_S2011.distance) * (&ray_4)->unit_direction;
        (&ray_4)->origin = _S2020;
        bool _S2021 = (fcptVaryingUsed());
        if(_S2021)
        {
            _S1701 = _S2012 != 4294967295U;
        }
        else
        {
            _S1701 = false;
        }
        if(_S1701)
        {
            if(_S1524)
            {
                float3  _S2022 = pathColor(throughput_9 * _S2019, spectral_weight_2, wavelength_16);
                float3  _S2023 = _S2022 / make_float3 (density_12);
                float3  _S2024 = sel_2->glow + _S2023;
                sel_2->glow = _S2024;
            }
            else
            {
            }
            float3  _S2025 = throughput_9 * _S2015;
            throughput_11 = _S2025;
        }
        else
        {
            bool _S2026 = any_0(_S2014 > _S1260);
            if(_S2026)
            {
                float3  _S2027 = flightWeight_0(_S2013, _S2014, _S2011.distance, false);
                float3  _S2028 = throughput_9 * _S2027;
                throughput_11 = _S2028;
            }
            else
            {
                throughput_11 = throughput_9;
            }
        }
        float width_10 = width_3 + spread_1 * _S2011.distance;
        viewed_1 = _S1700;
        spread_3 = spread_1;
        width_5 = width_10;
        throughput_5 = throughput_11;
        density_13 = density_12;
        sky_pdf_3 = sky_pdf_2;
        uint _S1906 = b_9 + 1U;
        b_7 = _S1906;
        layer_2 = _S1905;
        passed_1 = passes_2;
        passes_1 = false;
        raster_1 = _S1442;
    }
    return _S1261;
}

static __device__ bool seedDomain_0(int2  p_7, uint seed_2, Domain * dom_0)
{
    bool _S2029 = (fcptStoredDomainInitial((p_7), (seed_2), (dom_0)));
    return _S2029;
}

static __device__ Domain Domain_x24init_0(float3  x0_0, float3  x1_0, FKHit * hit_3, float width_11, float spread_5, float2  raster_2)
{
    Domain _S2030;
    (&_S2030)->x0 = x0_0;
    (&_S2030)->x1 = x1_0;
    (&_S2030)->hit = *hit_3;
    (&_S2030)->width = width_11;
    (&_S2030)->spread = spread_5;
    (&_S2030)->raster = raster_2;
    return _S2030;
}

static __device__ WaveState_0 noWave_0()
{
    WaveState_0 w_20;
    (&w_20)->stop_1 = 4294967295U;
    (&w_20)->resume_0 = false;
    (&w_20)->suspended_0 = false;
    return w_20;
}

__device__ uint noiseOrigin(uint2  p_8, uint k_16)
{
    uint _S2031 = ((p_8.x) >> 11U) | (((p_8.y) >> 11U) << 4U);
    uint _S2032 = 8192U + (k_16 >> 10U) + (_S2031 << 20U);
    uint _S2033 = (fkBlueNoiseSize());
    uint2  _S2034 = noiseOffset(_S2032, _S2033);
    uint2  _S2035 = (p_8 + _S2034) & make_uint2 (2047U);
    return ((_S2035.x) | ((_S2035.y) << 11U)) | ((k_16 & 1023U) << 22U);
}

__device__ uint wavelengthStratum(uint pixel_0, uint n_15)
{
    uint _S2036 = stream(pixel_0, 512U);
    return (_S2036 + n_15 * 2654435769U) >> 25U;
}

static __device__ void wave_1(uint path_0, bool resume_1, uint stop_2)
{
    uint2  _S2037 = (fcptRenderSize());
    uint _S2038 = _S2037.x;
    uint _S2039 = path_0 % _S2038;
    int _S2040 = int(_S2039);
    uint _S2041 = path_0 / _S2038;
    int2  _S2042 = make_int2 (_S2040, int(_S2041));
    uint _S2043 = (fcptSamples());
    float _S2044 = 1.0f / float(_S2043);
    Selection _S2045 = (Selection{});
    Selection sel_3 = _S2045;
    (&sel_3)->sums = true;
    Reservoir _S2046 = (Reservoir{});
    Reservoir r_3 = _S2046;
    float3  _S2047 = make_float3 (0.0f);
    float2  _S2048 = make_float2 (0.0f);
    FKHit _S2049 = Hit_x24init_0(_S2048, 0U, 0U, 0U, 0.0f);
    Domain _S2050 = Domain_x24init_0(_S2047, _S2047, &_S2049, 0.0f, 0.0f, _S2048);
    Domain dom_1 = _S2050;
    WaveState_0 _S2051 = noWave_0();
    WaveState_0 wave_2 = _S2051;
    if(resume_1)
    {
        fcptWaveLoad((path_0), (&wave_2));
        (&sel_3)->color = (&wave_2)->color_4;
        (&sel_3)->glow = (&wave_2)->glow_0;
        (&r_3)->seed = (&wave_2)->seed_1;
        (&r_3)->path = (&wave_2)->rpath_0;
    }
    else
    {
        bool _S2052 = (fcptCurrentDomain((_S2042), (&dom_1)));
        bool _S2053 = !_S2052;
        if(_S2053)
        {
            fcptWaveSave((path_0), (wave_2), (4294967295U));
            return;
        }
        uint _S2054 = (fcptFrame());
        uint _S2055 = (fcptSamples());
        uint _S2056 = _S2054 * _S2055;
        uint2  _S2057 = make_uint2 ((uint)_S2042.x, (uint)_S2042.y);
        uint _S2058 = noiseOrigin(_S2057, _S2056);
        (&r_3)->seed = _S2058;
        uint _S2059 = insertBits_0(0U, 1U, 24U, 1U);
        uint _S2060 = wavelengthStratum(path_0, _S2056);
        uint _S2061 = insertBits_0(_S2059, _S2060, 25U, 7U);
        (&r_3)->path = _S2061;
        bool _S2062 = seedDomain_0(_S2042, (&r_3)->seed, &dom_1);
        bool _S2063 = !_S2062;
        if(_S2063)
        {
            float3  _S2064 = (fcptMissed((_S2042), (dom_1), (_S2044)));
            fcptAddColor((_S2042), (make_float4 (_S2064.x, _S2064.y, _S2064.z, 1.0f)));
            fcptWaveSave((path_0), (wave_2), (4294967295U));
            return;
        }
    }
    uint _S2065;
    if(resume_1)
    {
        _S2065 = (U32_max((stop_2), ((&wave_2)->b_4 + 1U)));
    }
    else
    {
        _S2065 = stop_2;
    }
    (&wave_2)->stop_1 = _S2065;
    (&wave_2)->resume_0 = resume_1;
    (&wave_2)->suspended_0 = false;
    Domain _S2066 = dom_1;
    Reservoir _S2067 = r_3;
    Shift _S2068 = walkPaths_0(&_S2066, &_S2067, false, _S2044, &sel_3, &wave_2);
    bool _S2069 = (&wave_2)->suspended_0;
    if(_S2069)
    {
        (&wave_2)->color_4 = (&sel_3)->color;
        (&wave_2)->glow_0 = (&sel_3)->glow;
        (&wave_2)->seed_1 = (&r_3)->seed;
        (&wave_2)->rpath_0 = (&r_3)->path;
        uint _S2070 = (fcptWaveKey(((&wave_2)->hit_1)));
        fcptWaveSave((path_0), (wave_2), (_S2070));
        return;
    }
    uint _S2071 = (fcptSamples());
    fcptAddColor((_S2042), (make_float4 (((&sel_3)->glow / make_float3 (float(_S2071)) + (&sel_3)->color).x, ((&sel_3)->glow / make_float3 (float(_S2071)) + (&sel_3)->color).y, ((&sel_3)->glow / make_float3 (float(_S2071)) + (&sel_3)->color).z, 1.0f)));
    fcptWaveSave((path_0), (wave_2), (4294967295U));
    return;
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
    Random _S2072 = pcg(state_4);
    Random _S2073 = pcg(_S2072.state);
    float _S2074 = 6.28318548202514648f * _S2072.value;
    float _S2075 = (F32_sqrt((-2.0f * clamp_0((F32_log((_S2073.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S2073.state, _S2075 * (F32_cos((_S2074))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_5, float3  value_2)
{
    RandomSphere _S2076;
    (&_S2076)->state = state_5;
    (&_S2076)->value = value_2;
    return _S2076;
}

__device__ RandomSphere random_sphere(uint state_6)
{
    Random _S2077 = normal_distribution(state_6);
    Random _S2078 = normal_distribution(_S2077.state);
    Random _S2079 = normal_distribution(_S2078.state);
    float3  _S2080 = make_float3 (_S2077.value, _S2078.value, _S2079.value);
    float3  _S2081 = ((((_S2080)) * make_float3(rnorm3df(((_S2080)).x, ((_S2080)).y, ((_S2080)).z))));
    return RandomSphere_x24init_0(_S2079.state, _S2081);
}

__device__ float3  worldToTangent(float3  v_12, float3  n_16)
{
    float3  a_8 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S2082 = (F32_abs((dot_0(n_16, a_8)))) > 0.9999847412109375f;
    float3  a_9;
    if(_S2082)
    {
        float3  _S2083 = make_float3 (1.0f, 0.0f, 0.0f);
        a_9 = _S2083;
    }
    else
    {
        a_9 = a_8;
    }
    float3  _S2084 = cross_0(n_16, a_9);
    float3  _S2085 = ((((_S2084)) * make_float3(rnorm3df(((_S2084)).x, ((_S2084)).y, ((_S2084)).z))));
    float3  _S2086 = cross_0(n_16, _S2085);
    return make_float3 (dot_0(v_12, _S2085), dot_0(v_12, n_16), dot_0(v_12, _S2086));
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_17)
{
    float3  t_4;
    float3  _S2087 = p1_0 - p0_0;
    float3  _S2088 = p2_0 - p0_0;
    float2  _S2089 = uv1_0 - uv0_0;
    float2  _S2090 = uv2_0 - uv0_0;
    float _S2091 = _S2089.x;
    float _S2092 = _S2090.y;
    float _S2093 = _S2089.y;
    float _S2094 = _S2090.x;
    float _S2095 = _S2091 * _S2092 - _S2093 * _S2094;
    float _S2096 = 1.0f / _S2095;
    float3  t_5 = (_S2087 * make_float3 (_S2092) - _S2088 * make_float3 (_S2093)) * make_float3 (_S2096);
    float3  _S2097 = (_S2088 * make_float3 (_S2091) - _S2087 * make_float3 (_S2094)) * make_float3 (_S2096);
    for(;;)
    {
        float3  _S2098 = t_5 - n_17 * make_float3 (dot_0(n_17, t_5));
        bool _S2099 = (dot_0(_S2098, _S2098)) > 0.0f;
        if(_S2099)
        {
            float3  _S2100 = ((((_S2098)) * make_float3(rnorm3df(((_S2098)).x, ((_S2098)).y, ((_S2098)).z))));
            t_4 = _S2100;
            break;
        }
        float3  _S2101 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_17);
        float3  _S2102 = ((((_S2101)) * make_float3(rnorm3df(((_S2101)).x, ((_S2101)).y, ((_S2101)).z))));
        t_4 = _S2102;
        break;
    }
    bool _S2103 = (dot_0(cross_0(n_17, t_4), _S2097)) > 0.0f;
    if(_S2103)
    {
        float3  _S2104 = negate_0(t_4);
        t_4 = _S2104;
    }
    float3  _S2105 = cross_0(n_17, t_4);
    return makeMatrix<float, 3, 3> (t_4, _S2105, n_17);
}

__device__ float3  tangentToWorldNormalMap(float3  v_13, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_13, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_5, float3  uvw_0, float3  position_0)
{
    float3  _S2106 = t1_0 - t0_0;
    float3  _S2107 = t2_2 - t0_0;
    float3  _S2108 = t2_2 - t1_0;
    float _S2109 = (F32_min((length_0(_S2106)), ((F32_min((length_0(_S2107)), (length_0(_S2108)))))));
    float3  _S2110 = make_float3 (distance_3(position_0, t0_0), distance_3(position_0, t1_0), distance_3(position_0, t2_2));
    float3  _S2111 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S2112 = dot_0(geometry_n_5, _S2111);
    float3  _S2113 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S2114 = dot_0(geometry_n_5, _S2113);
    float3  _S2115 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S2116 = acos_0(min_1(abs_0(make_float3 (_S2112, _S2114, dot_0(geometry_n_5, _S2115))), make_float3 (1.0f)));
    float3  _S2117 = clamp_1(tan_0(_S2116), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_0(dot_0(_S2110 * _S2117, uvw_0), 0.0f, _S2109 * 0.125f);
}

__device__ bool passesLight(float transmission_2, float3  translucent_1)
{
    bool _S2118 = transmission_2 > 0.0f;
    bool _S2119;
    if(_S2118)
    {
        _S2119 = true;
    }
    else
    {
        float _S2120 = rgb_to_greyscale(translucent_1);
        _S2119 = _S2120 > 0.0f;
    }
    return _S2119;
}

__device__ Weights normalWeights(float3  in_dir_17, float3  n_18, BSDFMaterial material_32, float eta_i_14, float eta_o_13)
{
    float3  _S2121 = negate_0(in_dir_17);
    float _S2122 = sign_0(dot_0(n_18, _S2121));
    float3  _S2123 = n_18 * make_float3 (_S2122);
    CoatFrame _S2124 = coatFrame(material_32, _S2123);
    float3  _S2125 = make_float3 (0.0f);
    bool _S2126 = (material_32.coat) > 0.0f;
    float3  _S2127 = _slang_select(_S2126, _S2124.normal,_S2125);
    AnisotropicFrame _S2128 = anisotropicFrame(material_32, _S2123);
    SheenProfile _S2129 = sheenProfile(_S2121, _S2123, material_32);
    float3  _S2130 = coatSeries(_S2124, material_32);
    Weights _S2131 = lobeWeights(in_dir_17, _S2121, _S2123, _S2123, _S2127, _S2123, _S2127, _S2128, _S2129, _S2124, _S2130, material_32, eta_i_14, eta_o_13);
    return _S2131;
}

__device__ float stratifiedWavelengthU(uint pixel_1, uint n_19, float u_6)
{
    uint _S2132 = wavelengthStratum(pixel_1, n_19);
    return (float(_S2132) + u_6) / 128.0f;
}

__device__ float3  straightThrough(BSDFMaterial material_33)
{
    return make_float3 (material_33.transmission * (1.0f - material_33.metallic)) * sqrt_0(material_33.albedo);
}

__device__ float hairRow(float3  in_dir_18, float3  t_6, float3  out_dir_5, uint p_9, float w_21, float alpha_9, uint nt_0)
{
    uint _S2133 = p_9 % 4U;
    float _S2134 = w_21 * HAIR_WIDTHS_0[_S2133];
    float _S2135 = (F32_asin((clamp_0(dot_0(out_dir_5, t_6), -1.0f, 1.0f)))) - (F32_asin((clamp_0(dot_0(in_dir_18, t_6), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S2133] * alpha_9;
    return ((F32_asinh((_S2135 / _S2134))) / (F32_asinh((3.14159274101257324f / _S2134))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_19, float3  t_7, float3  out_dir_6, uint np_0)
{
    float3  _S2136 = worldToTangent(out_dir_6, t_7);
    float3  _S2137 = worldToTangent(in_dir_19, t_7);
    return (F32_frac((((F32_atan2((_S2136.z), (_S2136.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S2137.z), (1.17549435082228751e-38f - _S2137.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_20, float3  t_8, uint p_10, float row_0, float column_0, float w_22, float alpha_10, uint nt_1, uint np_1)
{
    float3  _S2138 = worldToTangent(in_dir_20, t_8);
    uint _S2139 = p_10 % 4U;
    float _S2140 = w_22 * HAIR_WIDTHS_0[_S2139];
    float _S2141 = (F32_asin((clamp_0(dot_0(in_dir_20, t_8), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S2139] * alpha_10 + _S2140 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S2140))))));
    float _S2142 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S2138.z), (1.17549435082228751e-38f - _S2138.x)));
    float _S2143 = (F32_cos((_S2141)));
    float3  _S2144 = tangentToWorld(make_float3 (_S2143 * (F32_cos((_S2142))), (F32_sin((_S2141))), _S2143 * (F32_sin((_S2142)))), t_8);
    return _S2144;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_20, BSDFMaterial material_34, float coverage_1)
{
    float3  _S2145 = make_float3 (0.0f);
    bool _S2146 = (material_34.ior) == 1.0f;
    float3  through_3;
    if(_S2146)
    {
        float3  _S2147 = straightThrough(material_34);
        through_3 = _S2147;
    }
    else
    {
        through_3 = _S2145;
    }
    CoatFrame _S2148 = coatFrame(material_34, n_20);
    bool _S2149 = (_S2148.ior) > 0.0f;
    if(_S2149)
    {
        float _S2150 = fresnel((F32_abs((dot_0(_S2148.normal, toward_1)))), 1.0f, _S2148.ior);
        float3  _S2151 = mix_0(make_float3 (1.0f), make_float3 (1.0f - _S2150) * material_34.coat_tint, material_34.coat);
        float3  through_4 = through_3 * _S2151;
        through_3 = through_4;
    }
    return through_3 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ SampleBSDF sampleClosures(float3  in_dir_21, float3  n_21, uint offset_7, uint count_8, float wavelength_18, float eta_i_15, float eta_o_14, uint random_init_1)
{
    ClosurePick_0 _S2152 = closuresPick_0(in_dir_21, n_21, offset_7, count_8, wavelength_18, random_init_1);
    float3  _S2153 = make_float3 (0.0f);
    SampleBSDF _S2154 = SampleBSDF_x24init_0(_S2153, _S2153, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S2154;
    bool _S2155 = !((_S2152.total_4) > 0.0f);
    if(_S2155)
    {
        return sample_1;
    }
    SampleBSDF _S2156 = sampleBSDF(in_dir_21, n_21, _S2152.material_24, eta_i_15, eta_o_14, _S2152.facets_4, random_init_1, make_float2 (0.0f));
    sample_1 = _S2156;
    float3  _S2157 = (&sample_1)->throughput * make_float3 (_S2152.total_4);
    (&sample_1)->throughput = _S2157;
    bool _S2158 = count_8 > 1U;
    bool _S2159;
    if(_S2158)
    {
        _S2159 = ((&sample_1)->pdf) > 0.0f;
    }
    else
    {
        _S2159 = false;
    }
    if(_S2159)
    {
        float density_18;
        float3  _S2160 = closuresBSDF(in_dir_21, (&sample_1)->unit_direction, n_21, offset_7, count_8, wavelength_18, eta_i_15, eta_o_14, (&sample_1)->refracted, random_init_1, &density_18);
        (&sample_1)->pdf = density_18;
    }
    return sample_1;
}

__device__ void offerShifted(Selection * sel_4, Reservoir r_4, Shift shifted_0, float mis_0)
{
    Reservoir candidate_9 = r_4;
    float3  _S2161 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_9)->f = _S2161;
    float _S2162 = r_4.jac * shifted_0.jac;
    (&candidate_9)->jac = _S2162;
    offer(sel_4, candidate_9, make_float3 (mis_0) * shifted_0.f * make_float3 (r_4.w));
    return;
}

__device__ Reservoir finalize(Selection sel_5, float c_2)
{
    Reservoir r_5 = sel_5.r;
    float _S2163 = resamplingTarget((&r_5)->f);
    float _S2164 = sel_5.w_sum / _S2163;
    bool _S2165 = _S2163 > 0.0f;
    float _S2166 = _slang_select(_S2165, _S2164,0.0f);
    (&r_5)->w = _S2166;
    (&r_5)->c = c_2;
    return r_5;
}

__device__ float rayLight(FKLight light_5, float4  a_row_0, float4  b_row_0, FKRay ray_5, float max_len_1)
{
    float3  a_10 = float3 {a_row_0.x, a_row_0.y, a_row_0.z};
    float3  _S2167 = float3 {b_row_0.x, b_row_0.y, b_row_0.z};
    bool _S2168 = !((dot_0(a_10, a_10)) > 0.0f);
    bool _S2169;
    if(_S2168)
    {
        _S2169 = (a_row_0.w) > 0.0f;
    }
    else
    {
        _S2169 = false;
    }
    float3  a_11;
    float3  b_11;
    if(_S2169)
    {
        Matrix<float, 3, 3>  _S2170 = softDisk(light_5.position, light_5.variance, ray_5.origin);
        float3  _S2171 = _S2170.rows[int(1)] - _S2170.rows[int(0)];
        float3  _S2172 = _S2170.rows[int(2)] - _S2170.rows[int(0)];
        a_11 = _S2171;
        b_11 = _S2172;
    }
    else
    {
        a_11 = a_10;
        b_11 = _S2167;
    }
    float _S2173 = dot_0(a_11, a_11);
    bool _S2174 = !(_S2173 > 0.0f);
    if(_S2174)
    {
        FKRay _S2175 = ray_5;
        float _S2176 = raySphere_0(light_5.position, light_5.variance, &_S2175, max_len_1);
        return _S2176;
    }
    float3  _S2177 = cross_0(a_11, b_11);
    float _S2178 = dot_0(ray_5.unit_direction, _S2177);
    bool _S2179 = !(_S2178 > 0.0f);
    if(_S2179)
    {
        return 4.294967296e+09f;
    }
    float _S2180 = dot_0(light_5.position - ray_5.origin, _S2177) / _S2178;
    bool _S2181 = _S2180 > 0.0000152587890625f;
    if(_S2181)
    {
        _S2169 = _S2180 < max_len_1;
    }
    else
    {
        _S2169 = false;
    }
    bool _S2182 = !_S2169;
    if(_S2182)
    {
        return 4.294967296e+09f;
    }
    float3  _S2183 = ray_5.origin + make_float3 (_S2180) * ray_5.unit_direction - light_5.position;
    float _S2184 = dot_0(_S2183, a_11) / _S2173;
    float _S2185 = dot_0(_S2183, b_11) / dot_0(b_11, b_11);
    float2  _S2186 = make_float2 (_S2184, _S2185);
    float _S2187 = (F32_max((_S2184 * _S2184), (_S2185 * _S2185)));
    float _S2188 = dot_1(_S2186, _S2186);
    bool _S2189 = (a_row_0.w) > 0.0f;
    float _S2190 = _slang_select(_S2189, _S2188,_S2187);
    bool _S2191 = _S2190 <= 1.0f;
    float _S2192 = _slang_select(_S2191, _S2180,4.294967296e+09f);
    return _S2192;
}

__device__ float3  skyBSDF(float3  in_dir_22, float3  dir_17, FKSurface surface_12, BSDFMaterial material_35, float2  eta_4, bool is_inside_9, Facets facets_9, float pdf_7)
{
    FKSurface _S2193 = surface_12;
    BSDFMaterial _S2194 = material_35;
    Facets _S2195 = facets_9;
    FixedArray<float3 , 6>  terms_8;
    FixedArray<float, 6>  pdfs_10;
    float3  _S2196 = skyLobes_0(in_dir_22, dir_17, &_S2193, &_S2194, eta_4, is_inside_9, &_S2195, pdf_7, true, &terms_8, &pdfs_10);
    return _S2196;
}

__device__ void wave_hook(uint path_1, bool resume_2, uint stop_3)
{
    wave_1(path_1, resume_2, stop_3);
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
        uint _S2197 = size_1 - 1U;
        uint _S2198 = (x_22 + size_1 / 2U) & _S2197;
        bool _S2199 = i_29 < 2U;
        uint _S2200 = _slang_select(_S2199, x_22,_S2198);
        uint l_5 = _S2200;
        uint r_6 = y_6;
        uint k_17 = 0U;
        for(;;)
        {
            if(k_17 < 4U)
            {
            }
            else
            {
                break;
            }
            uint _S2201 = hash(((r_6 ^ (t_9 << 16U)) ^ (k_17 << 28U)) ^ ((i_29 & 1U) << 31U));
            uint _S2202 = l_5 ^ (_S2201 & _S2197);
            uint k_18 = k_17 + 1U;
            l_5 = r_6;
            r_6 = _S2202;
            k_17 = k_18;
        }
        uint _S2203 = l_5 + r_6 * size_1;
        uint _S2204 = size_1 * size_1;
        bool _S2205 = _S2204 >= 65536U;
        if(_S2205)
        {
            uint _S2206 = _S2203 / (_S2204 / 65536U);
            ranks_0[i_29] = _S2206;
        }
        else
        {
            uint _S2207 = 65536U / _S2204;
            uint _S2208 = _S2203 * _S2207;
            ranks_0[i_29] = _S2208;
        }
        uint i_30 = i_29 + 1U;
        i_29 = i_30;
    }
    bool _S2209 = (ranks_0[int(0)]) == 65535U;
    bool _S2210;
    if(_S2209)
    {
        _S2210 = (ranks_0[int(1)]) == 65535U;
    }
    else
    {
        _S2210 = false;
    }
    bool _S2211 = (ranks_0[int(2)]) == 65535U;
    bool _S2212;
    if(_S2211)
    {
        _S2212 = (ranks_0[int(3)]) == 65535U;
    }
    else
    {
        _S2212 = false;
    }
    if(_S2210)
    {
        _S2210 = (ranks_0[int(3)]) != 65535U;
    }
    else
    {
        _S2210 = false;
    }
    if(_S2210)
    {
        _S2210 = true;
    }
    else
    {
        if(_S2212)
        {
            _S2210 = (ranks_0[int(1)]) != 65535U;
        }
        else
        {
            _S2210 = false;
        }
    }
    uint _S2213 = ranks_0[int(0)];
    uint _S2214 = ranks_0[int(1)];
    uint _S2215 = ranks_0[int(3)];
    uint _S2216 = _slang_select(_S2210, _S2215,_S2214);
    return _S2213 | (_S2216 << 16U);
}

__device__ uint3  noiseBlock(uint sweep_0, uint colour_0, uint block_0, uint size_2)
{
    uint _S2217 = hash(sweep_0 * 7919U + 1U);
    uint _S2218 = size_2 / 16U;
    uint _S2219 = block_0 % _S2218;
    uint _S2220 = block_0 / _S2218;
    uint _S2221 = _S2220 % _S2218;
    uint _S2222 = block_0 / (_S2218 * _S2218);
    uint3  _S2223 = make_uint3 (_S2219, _S2221, _S2222);
    uint3  _S2224 = make_uint3 (colour_0 & 1U, (colour_0 >> 1U) & 1U, colour_0 >> 2U);
    return _S2223 * make_uint3 (16U) + _S2224 * make_uint3 (8U) + make_uint3 (_S2217 & 7U, (_S2217 >> 3U) & 7U, (_S2217 >> 6U) & 7U);
}

#undef Matrix
