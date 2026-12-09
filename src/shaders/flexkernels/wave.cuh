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

static __device__ uint2  sobolSeed_0(uint address_0, uint variable_0)
{
    uint _S183 = variable_0 & 2147483647U;
    bool _S184 = _S183 == 4U;
    bool _S185;
    if(_S184)
    {
        _S185 = true;
    }
    else
    {
        _S185 = _S183 == 8U;
    }
    uint _S186 = address_0 & 4194303U;
    uint _S187 = _slang_select(_S184, 5U,3U);
    uint _S188 = _slang_select(_S185, _S187,_S183);
    uint _S189 = stream(_S186, _S188);
    bool _S190 = (variable_0 & 2147483648U) != 0U;
    uint _S191 = _slang_select(_S190, 1U,0U);
    uint _S192 = _slang_select(_S185, 2U,_S191);
    return make_uint2 (_S189, _S192);
}

static __device__ uint reversed_0(uint x_8)
{
    return (U32_reversebits((x_8)));
}

static __device__ uint owen_0(uint x_9, uint seed_1)
{
    uint _S193 = reversed_0(x_9);
    uint v_1 = _S193 + seed_1;
    uint v_2 = v_1 ^ (v_1 * 1817228412U);
    uint v_3 = v_2 ^ (v_2 * 3090095698U);
    uint v_4 = v_3 ^ (v_3 * 3350193720U);
    uint v_5 = v_4 ^ (v_4 * 2367878886U);
    uint _S194 = reversed_0(v_5);
    return _S194;
}

__device__ static const FixedArray<uint, 9>  SOBOL_1_0 = { {
    2147483648U, 3221225472U, 2684354560U, 4026531840U, 2281701376U, 3422552064U, 2852126720U, 4278190080U, 2155872256U
} };
__device__ static const FixedArray<uint, 9>  SOBOL_2_0 = { {
    2147483648U, 3221225472U, 1610612736U, 2415919104U, 3892314112U, 1543503872U, 2382364672U, 3305111552U, 1753219072U
} };
static __device__ uint sobol_0(uint i_2, uint d_0)
{
    bool _S195 = d_0 == 0U;
    if(_S195)
    {
        uint _S196 = reversed_0(i_2);
        return _S196;
    }
    uint j_1 = 0U;
    uint r_1 = 0U;
    for(;;)
    {
        if(j_1 < 9U)
        {
        }
        else
        {
            break;
        }
        uint _S197 = j_1;
        uint _S198 = j_1;
        bool _S199 = d_0 == 2U;
        uint _S200 = _slang_select(_S199, SOBOL_2_0[_S198],SOBOL_1_0[_S197]);
        bool _S201 = ((i_2 >> j_1) & 1U) != 0U;
        uint _S202 = _slang_select(_S201, _S200,0U);
        uint r_2 = r_1 ^ _S202;
        uint j_2 = j_1 + 1U;
        j_1 = j_2;
        r_1 = r_2;
    }
    return r_1;
}

static __device__ float sobolValue_0(uint seed_2, uint i_3, uint d_1)
{
    uint _S203 = sobol_0(i_3, d_1);
    uint _S204 = hash(seed_2 + d_1);
    uint _S205 = owen_0(_S203, _S204);
    return (float(_S205 >> 8U) + 0.5f) / 1.6777216e+07f;
}

__device__ uint2  noiseOffset(uint k_0, uint size_0)
{
    return ((make_uint2 (k_0 * 3242174889U, k_0 * 2447445414U) >> make_uint2 (16U)) * make_uint2 (size_0)) >> make_uint2 (16U);
}

static __device__ uint noiseTexel_0(uint address_1, uint variable_1)
{
    uint _S206 = address_1 >> 23U;
    uint _S207 = _S206 / 32U;
    uint _S208 = (fkBlueNoiseSize());
    uint _S209 = variable_1 & 2147483647U;
    uint _S210 = stream(_S207, _S209);
    uint2  _S211 = make_uint2 (address_1 & 2047U, (address_1 >> 11U) & 2047U);
    uint2  _S212 = noiseOffset(_S209, _S208);
    uint2  _S213 = _S211 + _S212;
    uint2  _S214 = noiseOffset(4096U + _S207, _S208);
    uint2  _S215 = (_S213 + _S214 + make_uint2 (_S210, _S210 >> 16U)) & make_uint2 (_S208 - 1U);
    uint _S216 = (fkBlueNoise((_S215.x), (_S215.y), ((_S206 + ((_S207 * 2654435769U) >> 27U)) % 32U)));
    return _S216;
}

struct Random
{
    uint state;
    float value;
};

static __device__ Random Random_x24init_0(uint state_0, float value_0)
{
    Random _S217;
    (&_S217)->state = state_0;
    (&_S217)->value = value_0;
    return _S217;
}

__device__ Random pcg(uint state_1)
{
    uint _S218 = hash(state_1);
    float value_1 = float(_S218 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S218, value_1);
}

static __device__ float noiseValue_0(uint rank_0)
{
    return (float(rank_0 & 65535U) + 0.5f) / 6.5536e+04f;
}

__device__ __noinline__ float2  drawPair(uint address_2, uint variable_2)
{
    bool _S219 = (address_2 & 4194304U) != 0U;
    if(_S219)
    {
        uint2  _S220 = sobolSeed_0(address_2, variable_2);
        uint _S221 = _S220.x;
        uint _S222 = owen_0(address_2 >> 23U, _S221);
        uint _S223 = _S222 & 511U;
        float _S224 = sobolValue_0(_S221, _S223, 0U);
        float _S225 = sobolValue_0(_S221, _S223, 1U);
        return make_float2 (_S224, _S225);
    }
    uint _S226 = noiseTexel_0(address_2, variable_2);
    bool _S227 = _S226 == 4294967295U;
    if(_S227)
    {
        uint _S228 = stream(address_2, variable_2);
        Random _S229 = pcg(_S228);
        Random _S230 = pcg(_S229.state);
        return make_float2 (_S229.value, _S230.value);
    }
    float _S231 = noiseValue_0(_S226);
    float _S232 = noiseValue_0(_S226 >> 16U);
    return make_float2 (_S231, _S232);
}

static __device__ SkySample SkySample_x24init_0(float3  dir_6, float3  radiance_0, float3  color_0, uint random_state_2)
{
    SkySample _S233;
    (&_S233)->dir = dir_6;
    (&_S233)->radiance = radiance_0;
    (&_S233)->color = color_0;
    (&_S233)->random_state = random_state_2;
    return _S233;
}

__device__ static const FixedArray<float, 243>  SPECTRAL_PRIMARIES_0 = { {
    0.028201999142766f, 9.99999997475242708e-07f, 0.97179698944091797f, 0.02820000052452087f, 0.0f, 0.97180002927780151f, 0.02819300070405006f, 0.0f, 0.97180700302124023f, 0.0281750001013279f, 0.0f, 0.9718250036239624f, 0.02813299931585789f, 0.0f, 0.97186702489852905f, 0.02804199978709221f, 0.0f, 0.9719579815864563f, 0.02786399982869625f, 0.0f, 0.97213602066040039f, 0.0275299996137619f, 0.0f, 0.9724699854850769f, 0.02692800015211105f, 0.0f, 0.97307199239730835f, 0.02592499926686287f, 0.0f, 0.97407501935958862f, 0.02444599941372871f, 0.0f, 0.97555398941040039f, 0.02258899994194508f, 0.0f, 0.97741097211837769f, 0.02068600058555603f, 0.0f, 0.97931402921676636f, 0.01939599961042404f, 0.0f, 0.98060399293899536f, 0.01972600072622299f, 0.0f, 0.9802740216255188f, 0.02305700071156025f, 0.0f, 0.97694301605224609f, 0.0282990001142025f, 0.00548999989405274f, 0.96621102094650269f, 0.02276800014078617f, 0.04560500010848045f, 0.93162697553634644f, 0.0118180001154542f, 0.11352799832820892f, 0.87465399503707886f, 0.00192399998195469f, 0.20037899911403656f, 0.79769700765609741f, 0.0f, 0.29692500829696655f, 0.70307499170303345f, 0.0f, 0.40064999461174011f, 0.5993499755859375f, 0.0f, 0.50742298364639282f, 0.49257698655128479f, 0.0f, 0.61289197206497192f, 0.38710799813270569f, 0.0f, 0.71311402320861816f, 0.28688600659370422f, 0.0f, 0.8042140007019043f, 0.1957859992980957f, 0.0f, 0.88220900297164917f, 0.11779099702835083f, 0.0f, 0.94313102960586548f, 0.05686900019645691f, 0.0f, 0.98336499929428101f, 0.01663500070571899f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99855601787567139f, 0.00144400005228817f, 0.0f, 0.97892600297927856f, 0.02107400074601173f, 0.03028500080108643f, 0.92923498153686523f, 0.04047999903559685f, 0.10447199642658234f, 0.84615302085876465f, 0.04937500134110451f, 0.21104000508785248f, 0.73897498846054077f, 0.04998499900102615f, 0.33820000290870667f, 0.61719298362731934f, 0.04460699856281281f, 0.47420701384544373f, 0.49019300937652588f, 0.03559999912977219f, 0.60847699642181396f, 0.3664110004901886f, 0.02511199936270714f, 0.73185497522354126f, 0.25317299365997314f, 0.01497200038284063f, 0.83687901496887207f, 0.15642799437046051f, 0.00669299997389317f, 0.91802400350570679f, 0.08053100109100342f, 0.00144499994348735f, 0.97194302082061768f, 0.02805699966847897f, 0.0f, 0.99879997968673706f, 0.00120000005699694f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999701976776123f, 9.99999997475242708e-07f, 1.99999999495048542e-06f, 0.99999499320983887f, 1.99999999495048542e-06f, 3.00000010611256585e-06f, 0.99999302625656128f, 1.99999999495048542e-06f, 4.99999987368937582e-06f, 0.99998897314071655f, 3.99999998990097083e-06f, 7.00000009601353668e-06f, 0.9999840259552002f, 6.00000021222513169e-06f, 0.00000999999974738f, 0.99997901916503906f, 0.0000079999999798f, 0.00001299999985349f, 0.99997401237487793f, 0.00000999999974738f, 0.0000159999999596f, 0.99997299909591675f, 0.00001200000042445f, 0.00001499999962107f, 0.99996697902679443f, 0.00001499999962107f, 0.00001800000063668f, 0.9999690055847168f, 0.00001499999962107f, 0.0000159999999596f, 0.9999619722366333f, 0.00001700000029814f, 0.00002099999983329f
} };
__device__ float upsample(float3  rgb_0, float wavelength_0)
{
    float _S234 = clamp_0((wavelength_0 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S235 = (U32_min((uint(_S234)), (79U)));
    uint _S236 = 3U * _S235;
    float3  _S237 = make_float3 (SPECTRAL_PRIMARIES_0[_S236], SPECTRAL_PRIMARIES_0[_S236 + 1U], SPECTRAL_PRIMARIES_0[_S236 + 2U]);
    float3  _S238 = make_float3 (SPECTRAL_PRIMARIES_0[_S236 + 3U], SPECTRAL_PRIMARIES_0[_S236 + 4U], SPECTRAL_PRIMARIES_0[_S236 + 5U]);
    return dot_0(rgb_0, _S237 + (_S238 - _S237) * make_float3 (_S234 - float(_S235)));
}

__device__ BSDFMaterial atWavelength(BSDFMaterial material_0, float wavelength_1)
{
    BSDFMaterial at_0 = material_0;
    float _S239 = upsample(material_0.albedo, wavelength_1);
    float3  _S240 = make_float3 (_S239);
    (&at_0)->albedo = _S240;
    float _S241 = upsample(material_0.emissive, wavelength_1);
    float3  _S242 = make_float3 (_S241);
    (&at_0)->emissive = _S242;
    float _S243 = upsample(material_0.absorption, wavelength_1);
    float3  _S244 = make_float3 (_S243);
    (&at_0)->absorption = _S244;
    float _S245 = upsample(material_0.specular_tint, wavelength_1);
    float3  _S246 = make_float3 (_S245);
    (&at_0)->specular_tint = _S246;
    float _S247 = upsample(material_0.translucent, wavelength_1);
    float3  _S248 = make_float3 (_S247);
    (&at_0)->translucent = _S248;
    float _S249 = upsample(material_0.sheen, wavelength_1);
    float3  _S250 = make_float3 (_S249);
    (&at_0)->sheen = _S250;
    float _S251 = upsample(material_0.coat_tint, wavelength_1);
    float3  _S252 = make_float3 (_S251);
    (&at_0)->coat_tint = _S252;
    return at_0;
}

__device__ BSDFMaterial pathMaterial(BSDFMaterial material_1, float wavelength_2)
{
    bool _S253 = wavelength_2 > 0.0f;
    BSDFMaterial at_1;
    if(_S253)
    {
        BSDFMaterial _S254 = atWavelength(material_1, wavelength_2);
        at_1 = _S254;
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
    float _S255 = (F32_max((material_2.roughness), (blur_0)));
    (&rough_0)->roughness = _S255;
    float _S256 = (F32_max((material_2.coat_roughness), (blur_0)));
    (&rough_0)->coat_roughness = _S256;
    return rough_0;
}

static __device__ float3  negate_0(float3  x_10)
{
    return - x_10;
}

static __device__ float sign_0(float e_0)
{
    bool _S257 = e_0 < 0.0f;
    float _S258 = _slang_select(_S257, -1.0f,0.0f);
    bool _S259 = e_0 > 0.0f;
    float _S260 = _slang_select(_S259, 1.0f,_S258);
    return _S260;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S261;
    (&_S261)->tangent = tangent_0;
    (&_S261)->alphas = alphas_0;
    return _S261;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_3, float3  n_i_0)
{
    float3  _S262;
    float _S263 = material_3.roughness;
    float _S264 = _S263 * _S263;
    bool _S265 = (material_3.anisotropy) == 0.0f;
    bool _S266;
    if(_S265)
    {
        _S266 = true;
    }
    else
    {
        _S266 = !(_S264 > 0.0f);
    }
    if(_S266)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    for(;;)
    {
        float3  _S267 = material_3.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_3.tangent));
        bool _S268 = (dot_0(_S267, _S267)) > 0.0f;
        if(_S268)
        {
            float3  _S269 = ((((_S267)) * make_float3(rnorm3df(((_S267)).x, ((_S267)).y, ((_S267)).z))));
            _S262 = _S269;
            break;
        }
        float3  _S270 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
        float3  _S271 = ((((_S270)) * make_float3(rnorm3df(((_S270)).x, ((_S270)).y, ((_S270)).z))));
        _S262 = _S271;
        break;
    }
    float _S272 = 6.28318548202514648f * material_3.anisotropic_rotation;
    float _S273 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_3.anisotropy))))));
    float _S274 = 1.0f / _S273;
    bool _S275 = (material_3.anisotropy) < 0.0f;
    float _S276 = _slang_select(_S275, _S274,_S273);
    return AnisotropicFrame_x24init_0(_S262 * make_float3 ((F32_cos((_S272)))) + cross_0(n_i_0, _S262) * make_float3 ((F32_sin((_S272)))), make_float2 (_S264 / _S276, _S264 * _S276));
}

__device__ float3  anisotropicLocal(float3  w_0, float3  t_0, float3  n_2)
{
    return make_float3 (dot_0(w_0, t_0), dot_0(w_0, cross_0(n_2, t_0)), dot_0(w_0, n_2));
}

static __device__ float unshared_0(float x_11)
{
    return x_11;
}

__device__ float3  sampleGGXVNDF(float3  Ve_0, float alpha_0, float U1_0, float U2_0)
{
    float3  _S277 = make_float3 (alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z);
    float3  _S278 = ((((_S277)) * make_float3(rnorm3df(((_S277)).x, ((_S277)).y, ((_S277)).z))));
    float _S279 = _S278.x;
    float _S280 = _S278.y;
    float _S281 = _S279 * _S279 + _S280 * _S280;
    float3  _S282 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S283 = make_float3 (- _S280, _S279, 0.0f);
    float _S284 = (rsqrtf((_S281)));
    float3  _S285 = _S283 * make_float3 (_S284);
    bool _S286 = _S281 > 0.0f;
    float3  _S287 = _slang_select(_S286, _S285,_S282);
    float3  _S288 = cross_0(_S278, _S287);
    float _S289 = (F32_sqrt((U1_0)));
    float _S290 = 6.28318548202514648f * U2_0;
    float _S291 = _S289 * (F32_cos((_S290)));
    float t2_0 = _S289 * (F32_sin((_S290)));
    float _S292 = 0.5f * (1.0f + _S278.z);
    float t2_1 = (1.0f - _S292) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S291 * _S291)))))) + _S292 * t2_0;
    float3  _S293 = make_float3 (_S291) * _S287 + make_float3 (t2_1) * _S288;
    float _S294 = unshared_0(_S291);
    float _S295 = unshared_0(_S291);
    float3  _S296 = _S293 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S294 * _S295 - t2_1 * t2_1))))))) * _S278;
    float3  _S297 = make_float3 (alpha_0 * _S296.x, alpha_0 * _S296.y, (F32_max((0.0f), (_S296.z))));
    float3  _S298 = ((((_S297)) * make_float3(rnorm3df(((_S297)).x, ((_S297)).y, ((_S297)).z))));
    return _S298;
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_6, float3  n_i_1, float alpha_1, AnisotropicFrame frame_0, uint * random_state_3, uint first_1)
{
    float2  _S299 = drawPair(*random_state_3, first_1);
    bool _S300 = !((frame_0.alphas.x) > 0.0f);
    float3  tangent_1;
    float2  alphas_1;
    if(_S300)
    {
        float3  a_2 = make_float3 (0.0f, 1.0f, 0.0f);
        bool _S301 = (F32_abs((dot_0(n_i_1, a_2)))) > 0.9999847412109375f;
        if(_S301)
        {
            float3  _S302 = make_float3 (1.0f, 0.0f, 0.0f);
            tangent_1 = _S302;
        }
        else
        {
            tangent_1 = a_2;
        }
        float3  _S303 = cross_0(n_i_1, tangent_1);
        float3  _S304 = ((((_S303)) * make_float3(rnorm3df(((_S303)).x, ((_S303)).y, ((_S303)).z))));
        float2  _S305 = make_float2 (alpha_1);
        tangent_1 = _S304;
        alphas_1 = _S305;
    }
    else
    {
        tangent_1 = frame_0.tangent;
        alphas_1 = frame_0.alphas;
    }
    float3  _S306 = anisotropicLocal(v_6, tangent_1, n_i_1);
    float _S307 = alphas_1.x;
    float _S308 = alphas_1.y;
    float3  _S309 = sampleGGXVNDF(make_float3 (_S307 * _S306.x, _S308 * _S306.y, _S306.z), 1.0f, _S299.x, _S299.y);
    float3  _S310 = make_float3 (_S307 * _S309.x, _S308 * _S309.y, _S309.z);
    float3  _S311 = ((((_S310)) * make_float3(rnorm3df(((_S310)).x, ((_S310)).y, ((_S310)).z))));
    return make_float3 (_S311.x) * tangent_1 + make_float3 (_S311.y) * cross_0(n_i_1, tangent_1) + make_float3 (_S311.z) * n_i_1;
}

struct CoatFrame
{
    float3  normal;
    float alpha;
    float ior;
};

static __device__ CoatFrame CoatFrame_x24init_0(float3  normal_3, float alpha_2, float ior_0)
{
    CoatFrame _S312;
    (&_S312)->normal = normal_3;
    (&_S312)->alpha = alpha_2;
    (&_S312)->ior = ior_0;
    return _S312;
}

__device__ __forceinline__ CoatFrame coatFrame(BSDFMaterial material_4, float3  n_3)
{
    CoatFrame _S313 = CoatFrame_x24init_0(make_float3 (0.0f), 0.0f, 0.0f);
    bool _S314 = (material_4.coat) > 0.0f;
    CoatFrame frame_1;
    if(_S314)
    {
        float3  _S315 = material_4.coat_normal;
        bool _S316 = (dot_0(_S315, _S315)) > 0.0f;
        float3  n_c_0;
        if(_S316)
        {
            float3  _S317 = material_4.coat_normal;
            float3  _S318 = ((((_S317)) * make_float3(rnorm3df(((_S317)).x, ((_S317)).y, ((_S317)).z))));
            n_c_0 = _S318;
        }
        else
        {
            n_c_0 = n_3;
        }
        float _S319 = sign_0(dot_0(n_c_0, n_3));
        float _S320 = material_4.coat_roughness;
        CoatFrame _S321 = CoatFrame_x24init_0(n_c_0 * make_float3 (_S319), _S320 * _S320, (F32_max((material_4.coat_ior), (1.00999999046325684f))));
        frame_1 = _S321;
    }
    else
    {
        frame_1 = _S313;
    }
    return frame_1;
}

__device__ __forceinline__ float3  coatHalf(float3  v_7, CoatFrame coat_frame_0, uint random_state_4)
{
    bool _S322 = !((dot_0(coat_frame_0.normal, v_7)) > 0.0f);
    if(_S322)
    {
        return make_float3 (0.0f);
    }
    uint state_2 = random_state_4;
    float3  _S323 = sampleHalfVector(v_7, coat_frame_0.normal, coat_frame_0.alpha, AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f)), &state_2, 1U);
    return _S323;
}

static __device__ Facets Facets_x24init_0(float3  h_0, float3  coat_h_0)
{
    Facets _S324;
    (&_S324)->h = h_0;
    (&_S324)->coat_h = coat_h_0;
    return _S324;
}

__device__ __forceinline__ Facets drawFacets(float3  in_dir_0, float3  n_4, BSDFMaterial material_5, uint random_state_5)
{
    float3  _S325 = negate_0(in_dir_0);
    float _S326 = sign_0(dot_0(n_4, _S325));
    float3  _S327 = n_4 * make_float3 (_S326);
    uint state_3 = random_state_5;
    float _S328 = material_5.roughness;
    float _S329 = _S328 * _S328;
    AnisotropicFrame _S330 = anisotropicFrame(material_5, _S327);
    float3  _S331 = sampleHalfVector(_S325, _S327, _S329, _S330, &state_3, 0U);
    CoatFrame _S332 = coatFrame(material_5, _S327);
    float3  _S333 = coatHalf(_S325, _S332, random_state_5);
    return Facets_x24init_0(_S331, _S333);
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S334;
    (&_S334)->on = on_0;
    (&_S334)->albedo = albedo_0;
    return _S334;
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
    SheenProfile _S335 = SheenProfile_x24init_0(false, 0.0f);
    float _S336 = rgb_to_greyscale(material_6.sheen);
    bool _S337 = _S336 > 0.0f;
    SheenProfile profile_0;
    if(_S337)
    {
        float _S338 = clamp_0((F32_sqrt(((F32_max((dot_0(n_i_2, v_8)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S339 = (U32_min((uint(_S338)), (22U)));
        float _S340 = (F32_sqrt((0.05000000074505806f)));
        float _S341 = (F32_sqrt((0.00999999977648258f)));
        bool _S342 = (material_6.velvet) > 0.0f;
        float _S343 = _slang_select(_S342, _S341,_S340);
        float _S344 = (clamp_0((F32_sqrt(((F32_max((material_6.sheen_roughness), (0.0f)))))), _S343, 1.0f) - _S343) / (1.0f - _S343) * 23.0f;
        uint _S345 = (U32_min((uint(_S344)), (22U)));
        uint _S346 = _S339 * 24U + _S345;
        float _S347 = _S338 - float(_S339);
        float _S348 = _S344 - float(_S345);
        if(_S342)
        {
            uint _S349 = _S346 + 24U;
            float _S350 = VELVET_ALBEDO_0[_S346] + (VELVET_ALBEDO_0[_S349] - VELVET_ALBEDO_0[_S346]) * _S347;
            uint _S351 = _S346 + 1U;
            float _S352 = VELVET_ALBEDO_0[_S351] + (VELVET_ALBEDO_0[_S349 + 1U] - VELVET_ALBEDO_0[_S351]) * _S347;
            SheenProfile _S353 = SheenProfile_x24init_0(true, _S350 + (_S352 - _S350) * _S348);
            profile_0 = _S353;
        }
        else
        {
            uint _S354 = _S346 + 24U;
            float _S355 = SHEEN_ALBEDO_0[_S346] + (SHEEN_ALBEDO_0[_S354] - SHEEN_ALBEDO_0[_S346]) * _S347;
            uint _S356 = _S346 + 1U;
            float _S357 = SHEEN_ALBEDO_0[_S356] + (SHEEN_ALBEDO_0[_S354 + 1U] - SHEEN_ALBEDO_0[_S356]) * _S347;
            SheenProfile _S358 = SheenProfile_x24init_0(true, (F32_exp((_S355 + (_S357 - _S355) * _S348))));
            profile_0 = _S358;
        }
    }
    else
    {
        profile_0 = _S335;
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
    float3  _S359 = make_float3 (0.0f);
    bool _S360 = (coat_frame_1.ior) > 0.0f;
    float3  series_0;
    if(_S360)
    {
        float _S361 = coat_frame_1.ior * coat_frame_1.ior;
        float _S362 = _S361 * _S361;
        float _S363 = coat_frame_1.ior - 1.0f;
        float _S364 = coat_frame_1.ior + 1.0f;
        float _S365 = _S361 - 1.0f;
        float _S366 = _S361 + 1.0f;
        float _S367 = _S362 - 1.0f;
        float _S368 = _S366 * _S367;
        float _S369 = 0.5f + _S363 * (3.0f * coat_frame_1.ior + 1.0f) / (6.0f * _S364 * _S364) + _S361 * _S365 * _S365 / (_S366 * _S366 * _S366) * (F32_log((_S363 / _S364))) - 2.0f * _S361 * coat_frame_1.ior * (_S361 + 2.0f * coat_frame_1.ior - 1.0f) / _S368 + 8.0f * _S362 * (_S362 + 1.0f) / (_S368 * _S367) * (F32_log((coat_frame_1.ior)));
        float _S370 = 1.0f - (1.0f - _S369) / _S361;
        float3  _S371 = make_float3 (1.0f) - material_7.albedo;
        float3  _S372 = clamp_1(material_7.albedo + _S371 / make_float3 (21.0f) - (make_float3 (1.0f) - material_7.specular_tint) * (material_7.albedo + _S371 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S359, make_float3 (1.0f));
        float3  _S373 = mix_0(material_7.albedo, _S372, material_7.metallic);
        float3  _S374 = material_7.coat_tint;
        float3  _S375 = _S374 * _S374 * make_float3 (1.0f - _S370) / (make_float3 (1.0f) - _S373 * make_float3 (_S370));
        series_0 = _S375;
    }
    else
    {
        series_0 = _S359;
    }
    return series_0;
}

__device__ __forceinline__ float3  reflectedHalf(float3  in_dir_1, float3  out_dir_0)
{
    float3  _S376 = negate_0(in_dir_1);
    float3  _S377 = _S376 + out_dir_0;
    float3  _S378 = ((((_S377)) * make_float3(rnorm3df(((_S377)).x, ((_S377)).y, ((_S377)).z))));
    return _S378;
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
    float _S379 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S380 = eta_i_0 / eta_o_0 * _S379;
    bool _S381 = _S380 < 1.0f;
    float kr_0;
    if(_S381)
    {
        float _S382 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S380 * _S380))))));
        bool _S383 = eta_i_0 == eta_o_0;
        float _S384 = _slang_select(_S383, cos_theta_0,_S382);
        float _S385 = eta_o_0 * cos_theta_0;
        float _S386 = eta_i_0 * _S384;
        float _S387 = (_S385 - _S386) / (_S385 + _S386);
        float _S388 = eta_i_0 * cos_theta_0;
        float _S389 = eta_o_0 * _S384;
        float _S390 = (_S388 - _S389) / (_S388 + _S389);
        float _S391 = (_S387 * _S387 + _S390 * _S390) / 2.0f;
        kr_0 = _S391;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

static __device__ float3  refract_0(float3  i_6, float3  n_5, float eta_0)
{
    float _S392 = dot_0(n_5, i_6);
    float _S393 = 1.0f - eta_0 * eta_0 * (1.0f - _S392 * _S392);
    if(_S393 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_6 - make_float3 (eta_0 * _S392 + (F32_sqrt((_S393)))) * n_5;
}

static __device__ float3  reflect_0(float3  i_7, float3  n_6)
{
    return i_7 - make_float3 (2.0f * dot_0(n_6, i_7)) * n_6;
}

__device__ float anisotropicG1(float3  w_1, float2  alphas_2)
{
    float _S394 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S394 / (_S394 + length_0(make_float3 (alphas_2.x * w_1.x, alphas_2.y * w_1.y, _S394)));
}

__device__ float smithG1(float alpha_3, float n_dot_x_0)
{
    bool _S395 = !(alpha_3 > 0.0f);
    if(_S395)
    {
        return 1.0f;
    }
    float _S396 = alpha_3 * alpha_3;
    return 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S396 + (1.0f - _S396) * n_dot_x_0 * n_dot_x_0))));
}

__device__ float maskingG1(float3  l_0, float3  n_i_3, float side_0, float alpha_4, AnisotropicFrame frame_2)
{
    bool _S397 = (frame_2.alphas.x) > 0.0f;
    if(_S397)
    {
        float3  _S398 = anisotropicLocal(l_0, frame_2.tangent, n_i_3 * make_float3 (side_0));
        float _S399 = anisotropicG1(_S398, frame_2.alphas);
        return _S399;
    }
    float _S400 = smithG1(alpha_4, (F32_max((side_0 * dot_0(n_i_3, l_0)), (0.0f))));
    return _S400;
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
    HalfTerms_0 _S401;
    (&_S401)->v_dot_h_0 = v_dot_h_1;
    (&_S401)->refracted_1 = refracted_2;
    (&_S401)->F_dielectric_0 = F_dielectric_1;
    (&_S401)->G1_l_0 = G1_l_1;
    return _S401;
}

struct CoatLayer_0
{
    float3  coat_0;
    float3  up_0;
    float3  through_0;
};

static __device__ CoatLayer_0 CoatLayer_x24init_0(float3  coat_1, float3  up_1, float3  through_1)
{
    CoatLayer_0 _S402;
    (&_S402)->coat_0 = coat_1;
    (&_S402)->up_0 = up_1;
    (&_S402)->through_0 = through_1;
    return _S402;
}

__device__ __forceinline__ float coatFresnel(float3  in_dir_2, float3  v_9, float3  coat_h_1, CoatFrame coat_frame_2, float eta_i_1, bool behind_0)
{
    float _S403 = dot_0(coat_frame_2.normal, reflect_0(in_dir_2, coat_h_1));
    float _S404 = (F32_abs((dot_0(v_9, coat_h_1))));
    float _S405 = eta_i_1 / coat_frame_2.ior * (F32_sqrt(((F32_max((1.0f - _S404 * _S404), (0.0f))))));
    float _S406 = (F32_sqrt(((F32_max((1.0f - _S405 * _S405), (0.0f))))));
    float _S407 = _slang_select(behind_0, _S406,_S404);
    float _S408 = _slang_select(behind_0, coat_frame_2.ior,1.0f);
    float _S409 = _slang_select(behind_0, 1.0f,coat_frame_2.ior);
    float _S410 = fresnel(_S407, _S408, _S409);
    float _S411 = smithG1(coat_frame_2.alpha, _S403);
    float _S412 = _S410 * _S411;
    bool _S413 = _S403 > 0.0f;
    float _S414 = _slang_select(_S413, _S412,0.0f);
    return _S414;
}

static __device__ Weights Weights_x24init_0(float v_dot_h_2, float3  refracted_3, float3  F_0, float reflect_weight_0, float3  diffuse_weight_0, float3  refract_weight_0, float p_diffuse_0, float p_reflect_0, float p_refract_0, float p_sheen_velvet_0, float p_toon_0, float3  sheen_0, float3  toon_0, float3  coat_2, float p_coat_0, float translucent_share_0)
{
    Weights _S415;
    (&_S415)->v_dot_h = v_dot_h_2;
    (&_S415)->refracted = refracted_3;
    (&_S415)->F = F_0;
    (&_S415)->reflect_weight = reflect_weight_0;
    (&_S415)->diffuse_weight = diffuse_weight_0;
    (&_S415)->refract_weight = refract_weight_0;
    (&_S415)->p_diffuse = p_diffuse_0;
    (&_S415)->p_reflect = p_reflect_0;
    (&_S415)->p_refract = p_refract_0;
    (&_S415)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S415)->p_toon = p_toon_0;
    (&_S415)->sheen = sheen_0;
    (&_S415)->toon = toon_0;
    (&_S415)->coat = coat_2;
    (&_S415)->p_coat = p_coat_0;
    (&_S415)->translucent_share = translucent_share_0;
    return _S415;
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
    float _S416 = rgb_to_greyscale(material_8.translucent);
    float _S417 = rgb_to_greyscale(material_8.albedo);
    float _S418 = _S416 / (_S417 + _S416);
    bool _S419 = _S416 > 0.0f;
    float _S420 = _slang_select(_S419, _S418,0.0f);
    return _S420;
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_3, float3  v_10, float3  n_i_4, float3  h_1, float3  coat_h_2, float3  ggx_n_0, float3  coat_n_0, AnisotropicFrame frame_3, SheenProfile sheen_profile_0, CoatFrame coat_frame_3, float3  coat_series_0, BSDFMaterial material_9, float eta_i_2, float eta_o_1)
{
    float _S421 = (F32_min(((F32_sqrt((material_9.specular_level))) * (F32_abs((eta_i_2 - eta_o_1))) / (eta_i_2 + eta_o_1)), (0.9999847412109375f)));
    float _S422 = _S421 * _S421;
    float _S423 = (1.0f + _S421) / (1.0f - _S421);
    float3  _S424 = make_float3 (1.0f);
    float3  _S425 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  scale_0;
    if(sheen_profile_0.on)
    {
        float _S426 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S427 = make_float3 (1.0f) - material_9.sheen * make_float3 (_S426);
        float _S428 = rgb_to_greyscale(material_9.sheen);
        float _S429 = _S428 * _S426;
        float3  _S430 = material_9.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S429;
        sheen_1 = _S430;
        scale_0 = _S427;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S425;
        scale_0 = _S424;
    }
    float _S431 = (F32_abs((material_9.toon.x)));
    bool _S432 = _S431 > 0.0f;
    float toon_component_0;
    float3  toon_1;
    if(_S432)
    {
        float _S433 = (F32_min((_S431), (1.0f)));
        float3  scale_1 = scale_0 * make_float3 (1.0f - _S433);
        float _S434 = rgb_to_greyscale(material_9.albedo);
        float _S435 = _S433 * _S434;
        float3  _S436 = make_float3 (_S433) * material_9.albedo;
        toon_component_0 = _S435;
        toon_1 = _S436;
        scale_0 = scale_1;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S425;
    }
    bool _S437 = (material_9.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S437)
    {
        float _S438 = frame_3.alphas.x;
        float _S439 = (F32_sqrt(((F32_min((_S438), (frame_3.alphas.y))))));
        bool _S440 = _S438 > 0.0f;
        float _S441 = _slang_select(_S440, _S439,material_9.roughness);
        float _S442 = _S441 * _S441;
        float _S443 = (F32_pow((_S442), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S442) / (1.0f + 1.28094995021820068f * _S442);
        bool _S444 = _S442 > 0.0f;
        float _S445 = _slang_select(_S444, _S443,0.0f);
        float _S446 = clamp_0(dot_0(n_i_4, v_10), 0.0f, 1.0f);
        float _S447 = _S442 * _S441;
        float _S448 = (F32_min((1.00064504146575928f - _S441 * (0.00375499995425344f + _S446 * (-0.04133399948477745f + _S446 * (-0.90938502550125122f + _S446 * 0.35275399684906006f))) - _S442 * (0.27602800726890564f + _S446 * (1.27023398876190186f + _S446 * 0.04740000143647194f)) - _S447 * (0.31452900171279907f - _S446 * 0.34830701351165771f) + _S447 * _S441 * 0.27229699492454529f), (1.0f)));
        float3  _S449 = make_float3 (1.0f) - material_9.albedo;
        float3  _S450 = clamp_1(material_9.albedo + _S449 / make_float3 (21.0f) - (make_float3 (1.0f) - material_9.specular_tint) * (material_9.albedo + _S449 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S425, _S424);
        float3  _S451 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - _S450 * make_float3 (_S445)), make_float3 (1.0f / (F32_max((_S448), (0.0000152587890625f)))));
        rebounce_0 = _S451;
    }
    else
    {
        rebounce_0 = _S424;
    }
    float _S452 = dot_0(h_1, v_10);
    float _S453 = (F32_abs((_S452)));
    bool _S454 = eta_i_2 > eta_o_1;
    float _S455 = _slang_select(_S454, _S423,1.0f);
    float _S456 = _slang_select(_S454, 1.0f,_S423);
    float _S457 = fresnel(_S453, _S455, _S456);
    float _S458 = eta_i_2 * eta_i_2;
    float _S459 = eta_o_1 * eta_o_1;
    bool _S460 = (_S458 * (1.0f - _S452 * _S452)) >= _S459;
    float3  _S461 = material_9.specular_tint * make_float3 (_S422);
    float3  _S462 = make_float3 (1.0f) - _S461;
    float _S463 = 1.0f - _S422;
    float3  _S464 = _S461 + _S462 * make_float3 (_S457 - _S422) / make_float3 (_S463);
    float3  _S465 = _slang_select(_S460, _S424,_S464);
    bool _S466 = (material_9.transmission) > 0.0f;
    bool _S467;
    if(_S466)
    {
        _S467 = !_S460;
    }
    else
    {
        _S467 = false;
    }
    float3  refracted_4;
    if(_S467)
    {
        float _S468 = eta_i_2 / eta_o_1;
        float3  _S469 = refract_0(in_dir_3, h_1, _S468);
        float3  _S470 = ((((_S469)) * make_float3(rnorm3df(((_S469)).x, ((_S469)).y, ((_S469)).z))));
        refracted_4 = _S470;
    }
    else
    {
        refracted_4 = _S425;
    }
    float _S471 = 1.0f - material_9.metallic;
    float _S472 = (1.0f - material_9.transmission) * _S471;
    bool _S473 = _S472 > 0.0f;
    float G1_l_2;
    if(_S473)
    {
        float _S474 = material_9.roughness;
        float _S475 = maskingG1(reflect_0(in_dir_3, h_1), n_i_4, 1.0f, _S474 * _S474, frame_3);
        G1_l_2 = _S475;
    }
    else
    {
        G1_l_2 = 0.0f;
    }
    HalfTerms_0 _S476 = HalfTerms_x24init_0(_S452, refracted_4, _S465, G1_l_2);
    CoatLayer_0 _S477 = CoatLayer_x24init_0(_S425, _S424, _S424);
    bool _S478 = (dot_0(coat_h_2, coat_h_2)) > 0.0f;
    CoatLayer_0 layer_0;
    if(_S478)
    {
        float _S479 = coatFresnel(in_dir_3, v_10, coat_h_2, coat_frame_3, eta_i_2, _S454);
        float _S480 = material_9.coat * _S479;
        float3  _S481 = material_9.coat_tint;
        float3  _S482 = _S481 * _S481;
        float3  _S483 = _slang_select(_S454, _S482,_S424);
        float3  _S484 = make_float3 (_S480) * _S483;
        float _S485 = 1.0f - _S479;
        bool _S486 = !_S454;
        float3  _S487 = _slang_select(_S486, coat_series_0,_S424);
        float3  _S488 = mix_0(_S424, make_float3 (_S485) * _S487, material_9.coat);
        float3  _S489 = mix_0(_S424, make_float3 (_S485) * material_9.coat_tint, material_9.coat);
        CoatLayer_0 _S490 = CoatLayer_x24init_0(_S484, _S488, _S489);
        layer_0 = _S490;
    }
    else
    {
        layer_0 = _S477;
    }
    float3  _S491 = scale_0 * layer_0.coat_0;
    float _S492 = rgb_to_greyscale(_S491);
    float3  F_metal_0;
    if(_S437)
    {
        float _S493 = (F32_min(((F32_abs((_S476.v_dot_h_0)))), (1.0f)));
        float _S494 = 1.0f - _S493;
        float _S495 = _S494 * _S494;
        float3  _S496 = make_float3 (1.0f) - material_9.albedo;
        float3  _S497 = material_9.albedo + _S496 * make_float3 (0.46266436576843262f);
        float3  _S498 = clamp_1(material_9.albedo + _S496 * make_float3 (_S495) * make_float3 (_S495) * make_float3 (_S494) - (make_float3 (1.0f) - material_9.specular_tint) * _S497 * make_float3 (_S493) * make_float3 (_S495) * make_float3 (_S495) * make_float3 (_S495) * make_float3 (17.65138435363769531f), _S425, _S424);
        F_metal_0 = _S498;
    }
    else
    {
        F_metal_0 = _S425;
    }
    float3  _S499 = mix_0(_S476.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
    CoatLayer_0 _S500 = layer_0;
    float3  F_1 = _S499 * scale_0 * layer_0.up_0;
    float _S501 = rgb_to_greyscale(F_1);
    float3  _S502 = make_float3 (_S472) * (make_float3 (1.0f) - _S476.F_dielectric_0 * make_float3 (_S476.G1_l_0)) * scale_0;
    float3  _S503 = _S502 * _S500.up_0;
    float _S504 = material_9.transmission * _S471;
    float3  _S505 = make_float3 (_S504) * (make_float3 (1.0f) - _S476.F_dielectric_0) * scale_0;
    CoatLayer_0 _S506 = layer_0;
    float3  _S507 = _S505 * layer_0.through_0;
    float _S508 = (F32_max((_S501), (0.0f)));
    float _S509 = rgb_to_greyscale(_S503);
    float _S510 = (F32_max((_S509), (0.0f)));
    float _S511 = rgb_to_greyscale(_S507);
    float _S512 = length_0(_S476.refracted_1);
    float _S513 = sign_0(_S512);
    float _S514 = (F32_max((_S511 * _S513), (0.0f)));
    float _S515 = _S508 + _S510 + _S514 + toon_component_0 + _S492;
    float _S516 = (F32_min((sheen_component_0), (1.0f)));
    bool _S517 = sheen_component_0 > 0.0f;
    if(_S517)
    {
        _S467 = !(_S515 > 0.0f);
    }
    else
    {
        _S467 = false;
    }
    float _S518 = _slang_select(_S467, 1.0f,_S516);
    float _S519 = (1.0f - _S518) / (F32_max((_S515), (0.0000152587890625f)));
    float _S520 = _S510 * _S519;
    float _S521 = _S508 * _S519;
    float _S522 = _S514 * _S519;
    Weights _S523 = Weights_x24init_0(_S476.v_dot_h_0, _S476.refracted_1, F_1, 1.0f, _S503, _S507, _S520, _S521, _S522, _S518, toon_component_0 * _S519, sheen_1, toon_1, _S491, _S492 * _S519, 0.0f);
    bool _S524 = any_0(ggx_n_0 != h_1);
    Weights leaving_0;
    if(_S524)
    {
        float _S525 = dot_0(ggx_n_0, v_10);
        float _S526 = (F32_abs((_S525)));
        float _S527 = _slang_select(_S454, _S423,1.0f);
        float _S528 = _slang_select(_S454, 1.0f,_S423);
        float _S529 = fresnel(_S526, _S527, _S528);
        bool _S530 = (_S458 * (1.0f - _S525 * _S525)) >= _S459;
        float3  _S531 = _S461 + _S462 * make_float3 (_S529 - _S422) / make_float3 (_S463);
        float3  _S532 = _slang_select(_S530, _S424,_S531);
        if(_S466)
        {
            _S467 = !_S530;
        }
        else
        {
            _S467 = false;
        }
        if(_S467)
        {
            float _S533 = eta_i_2 / eta_o_1;
            float3  _S534 = refract_0(in_dir_3, ggx_n_0, _S533);
            float3  _S535 = ((((_S534)) * make_float3(rnorm3df(((_S534)).x, ((_S534)).y, ((_S534)).z))));
            refracted_4 = _S535;
        }
        else
        {
            refracted_4 = _S425;
        }
        if(_S473)
        {
            float _S536 = material_9.roughness;
            float _S537 = maskingG1(reflect_0(in_dir_3, ggx_n_0), n_i_4, 1.0f, _S536 * _S536, frame_3);
            G1_l_2 = _S537;
        }
        else
        {
            G1_l_2 = 0.0f;
        }
        HalfTerms_0 _S538 = HalfTerms_x24init_0(_S525, refracted_4, _S532, G1_l_2);
        float _S539 = rgb_to_greyscale(_S491);
        if(_S437)
        {
            float _S540 = (F32_min(((F32_abs((_S538.v_dot_h_0)))), (1.0f)));
            float _S541 = 1.0f - _S540;
            float _S542 = _S541 * _S541;
            float3  _S543 = make_float3 (1.0f) - material_9.albedo;
            float3  _S544 = material_9.albedo + _S543 * make_float3 (0.46266436576843262f);
            float3  _S545 = clamp_1(material_9.albedo + _S543 * make_float3 (_S542) * make_float3 (_S542) * make_float3 (_S541) - (make_float3 (1.0f) - material_9.specular_tint) * _S544 * make_float3 (_S540) * make_float3 (_S542) * make_float3 (_S542) * make_float3 (_S542) * make_float3 (17.65138435363769531f), _S425, _S424);
            F_metal_0 = _S545;
        }
        else
        {
            F_metal_0 = _S425;
        }
        float3  _S546 = mix_0(_S538.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
        float3  F_2 = _S546 * scale_0 * _S500.up_0;
        float _S547 = rgb_to_greyscale(F_2);
        float3  _S548 = make_float3 (_S472) * (make_float3 (1.0f) - _S538.F_dielectric_0 * make_float3 (_S538.G1_l_0)) * scale_0 * _S500.up_0;
        float3  _S549 = make_float3 (_S504) * (make_float3 (1.0f) - _S538.F_dielectric_0) * scale_0 * _S506.through_0;
        float _S550 = (F32_max((_S547), (0.0f)));
        float _S551 = rgb_to_greyscale(_S548);
        float _S552 = (F32_max((_S551), (0.0f)));
        float _S553 = rgb_to_greyscale(_S549);
        float _S554 = sign_0(length_0(_S538.refracted_1));
        float _S555 = (F32_max((_S553 * _S554), (0.0f)));
        float _S556 = _S550 + _S552 + _S555 + toon_component_0 + _S539;
        if(_S517)
        {
            _S467 = !(_S556 > 0.0f);
        }
        else
        {
            _S467 = false;
        }
        float _S557 = _slang_select(_S467, 1.0f,_S516);
        float _S558 = (1.0f - _S557) / (F32_max((_S556), (0.0000152587890625f)));
        float _S559 = _S552 * _S558;
        float _S560 = _S550 * _S558;
        float _S561 = _S555 * _S558;
        Weights _S562 = Weights_x24init_0(_S538.v_dot_h_0, _S538.refracted_1, F_2, 1.0f, _S548, _S549, _S559, _S560, _S561, _S557, toon_component_0 * _S558, sheen_1, toon_1, _S491, _S539 * _S558, 0.0f);
        leaving_0 = _S562;
    }
    else
    {
        leaving_0 = _S523;
    }
    bool _S563 = any_0(coat_n_0 != coat_h_2);
    if(_S563)
    {
        _S467 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
    }
    else
    {
        _S467 = false;
    }
    Weights coated_0;
    if(_S467)
    {
        bool _S564 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
        if(_S564)
        {
            float _S565 = coatFresnel(in_dir_3, v_10, coat_n_0, coat_frame_3, eta_i_2, _S454);
            float _S566 = material_9.coat * _S565;
            float3  _S567 = material_9.coat_tint;
            float3  _S568 = _S567 * _S567;
            float3  _S569 = _slang_select(_S454, _S568,_S424);
            float3  _S570 = make_float3 (_S566) * _S569;
            float _S571 = 1.0f - _S565;
            bool _S572 = !_S454;
            float3  _S573 = _slang_select(_S572, coat_series_0,_S424);
            float3  _S574 = mix_0(_S424, make_float3 (_S571) * _S573, material_9.coat);
            float3  _S575 = mix_0(_S424, make_float3 (_S571) * material_9.coat_tint, material_9.coat);
            CoatLayer_0 _S576 = CoatLayer_x24init_0(_S570, _S574, _S575);
            layer_0 = _S576;
        }
        else
        {
            layer_0 = _S477;
        }
        float3  _S577 = scale_0 * layer_0.coat_0;
        float _S578 = rgb_to_greyscale(_S577);
        if(_S437)
        {
            float _S579 = (F32_min(((F32_abs((_S476.v_dot_h_0)))), (1.0f)));
            float _S580 = 1.0f - _S579;
            float _S581 = _S580 * _S580;
            float3  _S582 = make_float3 (1.0f) - material_9.albedo;
            float3  _S583 = material_9.albedo + _S582 * make_float3 (0.46266436576843262f);
            float3  _S584 = clamp_1(material_9.albedo + _S582 * make_float3 (_S581) * make_float3 (_S581) * make_float3 (_S580) - (make_float3 (1.0f) - material_9.specular_tint) * _S583 * make_float3 (_S579) * make_float3 (_S581) * make_float3 (_S581) * make_float3 (_S581) * make_float3 (17.65138435363769531f), _S425, _S424);
            F_metal_0 = _S584;
        }
        else
        {
            F_metal_0 = _S425;
        }
        float3  _S585 = mix_0(_S476.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
        CoatLayer_0 _S586 = layer_0;
        float3  F_3 = _S585 * scale_0 * layer_0.up_0;
        float _S587 = rgb_to_greyscale(F_3);
        float3  _S588 = _S502 * _S586.up_0;
        float3  _S589 = _S505 * layer_0.through_0;
        float _S590 = (F32_max((_S587), (0.0f)));
        float _S591 = rgb_to_greyscale(_S588);
        float _S592 = (F32_max((_S591), (0.0f)));
        float _S593 = rgb_to_greyscale(_S589);
        float _S594 = sign_0(_S512);
        float _S595 = (F32_max((_S593 * _S594), (0.0f)));
        float _S596 = _S590 + _S592 + _S595 + toon_component_0 + _S578;
        if(_S517)
        {
            _S467 = !(_S596 > 0.0f);
        }
        else
        {
            _S467 = false;
        }
        float _S597 = _slang_select(_S467, 1.0f,_S516);
        float _S598 = (1.0f - _S597) / (F32_max((_S596), (0.0000152587890625f)));
        float _S599 = _S592 * _S598;
        float _S600 = _S590 * _S598;
        float _S601 = _S595 * _S598;
        Weights _S602 = Weights_x24init_0(_S476.v_dot_h_0, _S476.refracted_1, F_3, 1.0f, _S588, _S589, _S599, _S600, _S601, _S597, toon_component_0 * _S598, sheen_1, toon_1, _S577, _S578 * _S598, 0.0f);
        coated_0 = _S602;
    }
    else
    {
        coated_0 = _S523;
    }
    float _S603 = translucentShare(material_9);
    return Weights_x24init_0(leaving_0.v_dot_h, leaving_0.refracted, leaving_0.F, leaving_0.reflect_weight, _S523.diffuse_weight, leaving_0.refract_weight, _S523.p_diffuse, leaving_0.p_reflect, leaving_0.p_refract, _S523.p_sheen_velvet, _S523.p_toon, sheen_1, toon_1, coated_0.coat, coated_0.p_coat, _S603);
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_10, Weights w_2)
{
    float _S604 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S605 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S606 = 1.0f - w_2.translucent_share;
    bool _S607 = n_i_dot_l_0 < 0.0f;
    float _S608 = _slang_select(_S607, w_2.translucent_share,_S606);
    float _S609 = _S605 * _S608;
    bool _S610 = (w_2.translucent_share) > 0.0f;
    float _S611 = _slang_select(_S610, _S609,_S604);
    bool _S612 = n_i_dot_v_0 > 0.0f;
    float _S613 = _slang_select(_S612, _S611,0.0f);
    return _S613;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_1, float3  n_i_5, BSDFMaterial material_11, Weights w_3)
{
    bool _S614 = (dot_0(n_i_5, l_1)) < 0.0f;
    float3  _S615 = _slang_select(_S614, material_11.translucent,material_11.albedo);
    float _S616 = 1.0f - w_3.translucent_share;
    float _S617 = _slang_select(_S614, w_3.translucent_share,_S616);
    float3  _S618 = _S615 / make_float3 (_S617);
    bool _S619 = (w_3.translucent_share) > 0.0f;
    float3  _S620 = _slang_select(_S619, _S618,material_11.albedo);
    return w_3.diffuse_weight * _S620 / make_float3 (w_3.p_diffuse);
}

__device__ float anisotropicD(float3  h_2, float2  alphas_3)
{
    float _S621 = alphas_3.x;
    float _S622 = h_2.x / _S621;
    float _S623 = alphas_3.y;
    float _S624 = h_2.y / _S623;
    float _S625 = h_2.z;
    float _S626 = _S622 * _S622 + _S624 * _S624 + _S625 * _S625;
    return 1.0f / (F32_max((3.14159274101257324f * _S621 * _S623 * _S626 * _S626), (1.17549435082228751e-38f)));
}

__device__ float trowbridgeReitz(float alpha_5, float n_dot_h_0)
{
    float _S627 = alpha_5 * alpha_5;
    float _S628 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S627 * n_dot_h_0 * n_dot_h_0;
    return _S627 / (F32_max((3.14159274101257324f * _S628 * _S628), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_11, float3  h_3, float3  n_i_6, float n_i_dot_v_1, float alpha_6, AnisotropicFrame frame_4, float v_dot_h_3)
{
    float _S629 = dot_0(n_i_6, h_3);
    bool _S630 = (frame_4.alphas.x) > 0.0f;
    bool _S631;
    if(_S630)
    {
        float3  _S632 = anisotropicLocal(v_11, frame_4.tangent, n_i_6);
        float _S633 = anisotropicG1(_S632, frame_4.alphas);
        float3  _S634 = anisotropicLocal(h_3, frame_4.tangent, n_i_6);
        float _S635 = anisotropicD(_S634, frame_4.alphas);
        float _S636 = _S633 * _S635;
        float _S637 = _S636 * v_dot_h_3 / n_i_dot_v_1;
        bool _S638 = v_dot_h_3 > 0.0f;
        if(_S638)
        {
            _S631 = _S629 > 0.0f;
        }
        else
        {
            _S631 = false;
        }
        if(_S631)
        {
            _S631 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S631 = false;
        }
        float _S639 = _slang_select(_S631, _S637,0.0f);
        return _S639;
    }
    float _S640 = smithG1(alpha_6, n_i_dot_v_1);
    float _S641 = _S640 * v_dot_h_3;
    float _S642 = trowbridgeReitz(alpha_6, _S629);
    float _S643 = _S641 * _S642 / n_i_dot_v_1;
    bool _S644 = alpha_6 > 0.0f;
    if(_S644)
    {
        _S631 = v_dot_h_3 > 0.0f;
    }
    else
    {
        _S631 = false;
    }
    if(_S631)
    {
        _S631 = _S629 > 0.0f;
    }
    else
    {
        _S631 = false;
    }
    if(_S631)
    {
        _S631 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S631 = false;
    }
    float _S645 = _slang_select(_S631, _S643,0.0f);
    return _S645;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_0, Weights w_4, float eta_i_3, float eta_o_2)
{
    float _S646 = eta_i_3 * w_4.v_dot_h + eta_o_2 * l_dot_h_0;
    float _S647 = w_4.p_refract * pdf_h_0 * eta_o_2 * eta_o_2 * (F32_abs((l_dot_h_0))) / (_S646 * _S646);
    bool _S648 = eta_i_3 != eta_o_2;
    bool _S649;
    if(_S648)
    {
        _S649 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S649 = false;
    }
    float _S650 = _slang_select(_S649, _S647,0.0f);
    return _S650;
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
    bool _S651 = (material_12.ior) == 1.0f;
    float _S652 = _slang_select(_S651, 1.0f,G1_l_3);
    return w_5.refract_weight * make_float3 (_S652) * sqrt_0(material_12.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_1, Weights w_6)
{
    float _S653 = w_6.p_reflect * pdf_h_1 / (4.0f * w_6.v_dot_h);
    bool _S654 = pdf_h_1 > 0.0f;
    float _S655 = _slang_select(_S654, _S653,0.0f);
    return _S655;
}

__device__ __forceinline__ float3  reflectBSDF(float G1_l_4, Weights w_7)
{
    float3  _S656 = make_float3 (0.0f);
    float3  _S657 = make_float3 (w_7.reflect_weight * G1_l_4) * w_7.F / make_float3 (w_7.p_reflect);
    bool _S658 = (w_7.p_reflect) > 0.0f;
    float3  _S659 = _slang_select(_S658, _S657,_S656);
    return _S659;
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_8)
{
    float _S660 = w_8.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S661 = n_i_dot_l_1 > 0.0f;
    bool _S662;
    if(_S661)
    {
        _S662 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S662 = false;
    }
    float _S663 = _slang_select(_S662, _S660,0.0f);
    return _S663;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_12, float3  h_4, float3  n_i_7, BSDFMaterial material_13, Weights w_9)
{
    float _S664 = dot_0(n_i_7, h_4);
    float _S665 = (F32_max((dot_0(n_i_7, l_2)), (0.0f)));
    float _S666 = (F32_max((dot_0(n_i_7, v_12)), (0.0f)));
    bool _S667 = (material_13.velvet) > 0.0f;
    float f_0;
    if(_S667)
    {
        float _S668 = (F32_max((material_13.sheen_roughness), (0.00999999977648258f)));
        float _S669 = _S668 * _S668;
        float _S670 = (F32_max((1.0f - _S664 * _S664), (0.0000152587890625f)));
        float _S671 = (F32_exp((- _S664 * _S664 / (_S670 * _S669)))) / (3.14159274101257324f * _S669 * _S670 * _S670) * (F32_min((1.0f), (2.0f * _S664 * (F32_min((_S665), (_S666))) / (F32_max(((F32_abs((dot_0(h_4, v_12))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S665 * _S666), (0.0000152587890625f)));
        f_0 = _S671;
    }
    else
    {
        float _S672 = 1.0f / (F32_max((material_13.sheen_roughness), (0.05000000074505806f)));
        float _S673 = (2.0f + _S672) * (F32_pow(((F32_max((1.0f - _S664 * _S664), (0.0f)))), (0.5f * _S672))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S665 + _S666 - _S665 * _S666)), (0.0000152587890625f)));
        f_0 = _S673;
    }
    return w_9.sheen * make_float3 (f_0 * _S665 * 2.0f * 3.14159274101257324f / w_9.p_sheen_velvet);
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
    float _S674 = (F32_max((1.0f - (t_1 - a_3) / (F32_max((s_0), (0.0000152587890625f)))), (0.0f)));
    bool _S675 = t_1 < a_3;
    float _S676 = _slang_select(_S675, 1.0f,_S674);
    return _S676;
}

__device__ __forceinline__ float toonIntegral(float t_2, float a_4, float s_1, bool glossy_0)
{
    float _S677 = (F32_min((t_2), (a_4)));
    float _S678 = (F32_sin((_S677)));
    float _S679 = _S678 * _S678 / 2.0f;
    float _S680 = 1.0f - (F32_cos((_S677)));
    float _S681 = _slang_select(glossy_0, _S680,_S679);
    bool _S682 = t_2 > a_4;
    bool _S683;
    if(_S682)
    {
        _S683 = s_1 > 0.0f;
    }
    else
    {
        _S683 = false;
    }
    float integral_0;
    if(_S683)
    {
        if(glossy_0)
        {
            float _S684 = (F32_cos((a_4)));
            float _S685 = (F32_cos((t_2)));
            float integral_1 = _S681 + ((1.0f + a_4 / s_1) * (_S684 - _S685) - ((F32_sin((t_2))) - t_2 * _S685 - ((F32_sin((a_4))) - a_4 * _S684)) / s_1);
            integral_0 = integral_1;
        }
        else
        {
            float _S686 = 2.0f * a_4;
            float _S687 = (F32_cos((_S686)));
            float _S688 = 2.0f * t_2;
            float _S689 = (F32_cos((_S688)));
            float integral_2 = _S681 + ((1.0f + a_4 / s_1) * (_S687 - _S689) / 4.0f - ((F32_sin((_S688))) / 8.0f - t_2 * _S689 / 4.0f - ((F32_sin((_S686))) / 8.0f - a_4 * _S687 / 4.0f)) / s_1);
            integral_0 = integral_2;
        }
    }
    else
    {
        integral_0 = _S681;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_5, float s_2, float b_0, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S690;
    (&_S690)->glossy = glossy_1;
    (&_S690)->a = a_5;
    (&_S690)->s = s_2;
    (&_S690)->b = b_0;
    (&_S690)->norm = norm_0;
    (&_S690)->view = view_0;
    (&_S690)->axis = axis_0;
    return _S690;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_13, float3  n_i_8, BSDFMaterial material_14)
{
    float _S691 = material_14.toon.x;
    bool _S692 = _S691 < 0.0f;
    float _S693 = clamp_0(material_14.toon.y / _S691, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S694 = clamp_0(material_14.toon.z / _S691, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S695 = (F32_min((_S693 + _S694), (1.57079637050628662f)));
    float _S696 = dot_0(n_i_8, v_13);
    float _S697 = toonP((F32_acos(((F32_min((_S696), (1.0f)))))), _S693, _S694);
    float3  axis_1;
    if(_S692)
    {
        float3  _S698 = make_float3 (2.0f * _S696) * n_i_8 - v_13;
        float3  _S699 = ((((_S698)) * make_float3(rnorm3df(((_S698)).x, ((_S698)).y, ((_S698)).z))));
        axis_1 = _S699;
    }
    else
    {
        axis_1 = n_i_8;
    }
    float _S700 = toonIntegral(_S695, _S693, _S694, _S692);
    return ToonProfile_x24init_0(_S692, _S693, _S694, _S695, 6.28318548202514648f * _S700, _S697, axis_1);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_9, ToonProfile profile_1, Weights w_10)
{
    float _S701 = dot_0(n_i_9, l_3);
    float _S702 = dot_0(l_3, profile_1.axis);
    float _S703 = _slang_select(profile_1.glossy, _S702,_S701);
    float _S704 = (F32_acos((clamp_0(_S703, -1.0f, 1.0f))));
    float _S705 = toonP(_S704, profile_1.a, profile_1.s);
    float _S706 = w_10.p_toon * _S705;
    float _S707 = _slang_select(profile_1.glossy, 1.0f,_S701);
    float _S708 = _S706 * _S707 / profile_1.norm;
    bool _S709;
    if(profile_1.glossy)
    {
        _S709 = true;
    }
    else
    {
        _S709 = _S701 > 0.0f;
    }
    float _S710 = _slang_select(_S709, _S708,0.0f);
    return _S710;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_10, ToonProfile profile_2, Weights w_11)
{
    float _S711 = (F32_max((dot_0(n_i_10, l_4)), (0.0f)));
    float _S712 = _slang_select(profile_2.glossy, _S711,profile_2.view);
    return w_11.toon * make_float3 (_S712) / make_float3 (w_11.p_toon);
}

__device__ __forceinline__ float coatPDF(float3  v_14, float3  coat_h_3, CoatFrame coat_frame_4, Weights w_12)
{
    bool _S713 = !((coat_frame_4.alpha) > 0.0f);
    if(_S713)
    {
        return 0.0f;
    }
    float _S714 = dot_0(coat_frame_4.normal, v_14);
    float _S715 = smithG1(coat_frame_4.alpha, _S714);
    float _S716 = trowbridgeReitz(coat_frame_4.alpha, dot_0(coat_frame_4.normal, coat_h_3));
    return w_12.p_coat * (_S715 * _S716 / (4.0f * _S714));
}

__device__ __forceinline__ float3  coatBSDF(Weights w_13)
{
    return w_13.coat / make_float3 (w_13.p_coat);
}

__device__ __forceinline__ void BSDF(float3  in_dir_4, float3  out_dir_1, float3  n_7, BSDFMaterial material_15, float eta_i_4, float eta_o_3, bool refracted_5, Facets facets_0, FixedArray<float3 , 6>  * throughputs_0, FixedArray<float, 6>  * pdfs_0)
{
    float3  _S717 = negate_0(in_dir_4);
    float _S718 = dot_0(n_7, _S717);
    float _S719 = sign_0(_S718);
    float3  _S720 = n_7 * make_float3 (_S719);
    float _S721 = dot_0(_S720, out_dir_1);
    float _S722 = material_15.roughness;
    float _S723 = _S722 * _S722;
    AnisotropicFrame _S724 = anisotropicFrame(material_15, _S720);
    SheenProfile _S725 = sheenProfile(_S717, _S720, material_15);
    CoatFrame _S726 = coatFrame(material_15, _S720);
    float3  _S727 = coatSeries(_S726, material_15);
    float _S728 = rgb_to_greyscale(material_15.translucent);
    bool _S729 = _S728 > 0.0f;
    bool _S730 = (dot_0(n_7, out_dir_1) * _S718) < 0.0f;
    bool _S731 = (F32_abs((material_15.toon.x))) > 0.0f;
    float3  _S732 = facets_0.coat_h;
    bool _S733 = (dot_0(_S732, _S732)) > 0.0f;
    bool _S734;
    if(_S729)
    {
        _S734 = _S730;
    }
    else
    {
        _S734 = false;
    }
    bool _S735 = _S734 == refracted_5;
    bool _S736 = !refracted_5;
    if(_S736)
    {
        _S734 = _S731;
    }
    else
    {
        _S734 = false;
    }
    bool _S737;
    if(_S736)
    {
        _S737 = _S733;
    }
    else
    {
        _S737 = false;
    }
    float3  _S738 = make_float3 (0.0f);
    float3  ggx_n_1;
    if(refracted_5)
    {
        float3  _S739 = negate_0(make_float3 (eta_i_4) * _S717 + make_float3 (eta_o_3) * out_dir_1);
        float3  _S740 = ((((_S739)) * make_float3(rnorm3df(((_S739)).x, ((_S739)).y, ((_S739)).z))));
        float _S741 = sign_0(dot_0(_S740, _S720));
        float3  _S742 = _S740 * make_float3 (_S741);
        ggx_n_1 = _S742;
    }
    else
    {
        float3  _S743 = reflectedHalf(in_dir_4, out_dir_1);
        ggx_n_1 = _S743;
    }
    float3  _S744 = _slang_select(_S737, ggx_n_1,_S738);
    Weights _S745 = lobeWeights(in_dir_4, _S717, _S720, facets_0.h, facets_0.coat_h, ggx_n_1, _S744, _S724, _S725, _S726, _S727, material_15, eta_i_4, eta_o_3);
    FixedArray<float3 , 6>  _S746 = { { _S738, _S738, _S738, _S738, _S738, _S738 } };
    (*throughputs_0)[int(0)] = _S738;
    (*throughputs_0)[int(1)] = _S738;
    (*throughputs_0)[int(2)] = _S738;
    (*throughputs_0)[int(3)] = _S738;
    (*throughputs_0)[int(4)] = _S738;
    (*throughputs_0)[int(5)] = _S738;
    FixedArray<float, 6>  _S747 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
    (*pdfs_0)[int(0)] = 0.0f;
    (*pdfs_0)[int(1)] = 0.0f;
    (*pdfs_0)[int(2)] = 0.0f;
    (*pdfs_0)[int(3)] = 0.0f;
    (*pdfs_0)[int(4)] = 0.0f;
    (*pdfs_0)[int(5)] = 0.0f;
    bool _S748;
    if(_S735)
    {
        _S748 = (_S745.p_diffuse) > 0.0f;
    }
    else
    {
        _S748 = false;
    }
    if(_S748)
    {
        float _S749 = diffusePDF(_S721, (F32_abs((_S718))), material_15, _S745);
        (*pdfs_0)[int(0)] = _S749;
        float3  _S750 = diffuseBSDF(out_dir_1, _S720, material_15, _S745);
        (*throughputs_0)[int(0)] = _S750;
    }
    float _S751 = _slang_select(refracted_5, _S745.p_refract,_S745.p_reflect);
    bool _S752 = _S751 > 0.0f;
    if(_S752)
    {
        float _S753 = vndfPDF(_S717, ggx_n_1, _S720, (F32_abs((_S718))), _S723, _S724, _S745.v_dot_h);
        if(refracted_5)
        {
            float _S754 = refractPDF(dot_0(out_dir_1, ggx_n_1), _S753, _S745, eta_i_4, eta_o_3);
            (*pdfs_0)[int(1)] = _S754;
            float _S755 = maskingG1(out_dir_1, _S720, -1.0f, _S723, _S724);
            float3  _S756 = refractBSDF(_S755, material_15, _S745);
            (*throughputs_0)[int(1)] = _S756;
        }
        else
        {
            float _S757 = reflectPDF(_S753, _S745);
            (*pdfs_0)[int(2)] = _S757;
            float _S758 = maskingG1(out_dir_1, _S720, 1.0f, _S723, _S724);
            float3  _S759 = reflectBSDF(_S758, _S745);
            (*throughputs_0)[int(2)] = _S759;
        }
    }
    if(_S736)
    {
        _S748 = (_S745.p_sheen_velvet) > 0.0f;
    }
    else
    {
        _S748 = false;
    }
    if(_S748)
    {
        float _S760 = sheenVelvetPDF(_S721, (F32_abs((_S718))), _S745);
        (*pdfs_0)[int(3)] = _S760;
        float3  _S761 = sheenVelvetBSDF(out_dir_1, _S717, ggx_n_1, _S720, material_15, _S745);
        (*throughputs_0)[int(3)] = _S761;
    }
    if(_S734)
    {
        _S734 = (_S745.p_toon) > 0.0f;
    }
    else
    {
        _S734 = false;
    }
    if(_S734)
    {
        ToonProfile _S762 = toonProfile(_S717, _S720, material_15);
        float _S763 = toonPDF(out_dir_1, _S720, _S762, _S745);
        (*pdfs_0)[int(4)] = _S763;
        float3  _S764 = toonBSDF(out_dir_1, _S720, _S762, _S745);
        (*throughputs_0)[int(4)] = _S764;
    }
    if(_S737)
    {
        _S734 = (_S745.p_coat) > 0.0f;
    }
    else
    {
        _S734 = false;
    }
    if(_S734)
    {
        float _S765 = coatPDF(_S717, _S744, _S726, _S745);
        (*pdfs_0)[int(5)] = _S765;
        float3  _S766 = coatBSDF(_S745);
        (*throughputs_0)[int(5)] = _S766;
    }
    return;
}

__device__ uint droppedLobes(uint mask_0, BSDFMaterial material_16)
{
    uint _S767 = mask_0 & 4294967293U;
    bool _S768 = (material_16.ior) == 1.0f;
    uint _S769 = _slang_select(_S768, _S767,mask_0);
    return _S769;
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
    float3  _S770 = make_float3 (0.0f);
    bool shaded_0 = false;
    float3  world_1 = _S770;
    uint i_11 = 0U;
    float3  color_1 = _S770;
    for(;;)
    {
        if(i_11 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S771 = ((*pdfs_1)[i_11]) > 0.0f;
        if(_S771)
        {
            bool _S772 = (fcptWorldReadsPath());
            bool _S773;
            if(_S772)
            {
                _S773 = true;
            }
            else
            {
                _S773 = !shaded_0;
            }
            bool shaded_1;
            float3  world_2;
            if(_S773)
            {
                bool _S774 = i_11 == 5U;
                uint _S775 = _slang_select(_S774, 5U,i_11);
                bool _S776 = i_11 == 4U;
                uint _S777 = _slang_select(_S776, 6U,_S775);
                bool _S778 = i_11 == 3U;
                uint _S779 = _slang_select(_S778, 4U,_S777);
                float3  _S780 = (fcptEnvMapSample((dir_7), (depth_1), (_S779)));
                world_2 = _S780;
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

static __device__ __noinline__ float3  closuresSky_0(float3  in_dir_5, float3  dir_8, float3  smooth_n_2, float3  geometry_n_1, uint offset_0, uint count_1, float wavelength_3, float blur_1, uint mask_1, float eta_i_5, float eta_o_4, bool is_inside_2, uint random_state_6, float pdf_1, bool competing_0, uint depth_2)
{
    float3  _S781;
    uint i_13;
    float density_0;
    FixedArray<float3 , 6>  terms_1;
    FixedArray<float, 6>  pdfs_2;
    bool _S782 = wrongSide_0(is_inside_2, false, dir_8, geometry_n_1);
    for(;;)
    {
        float3  _S783 = make_float3 (0.0f);
        _S781 = _S783;
        FixedArray<float3 , 6>  _S784 = { { _S783, _S783, _S783, _S783, _S783, _S783 } };
        terms_1[int(0)] = _S783;
        terms_1[int(1)] = _S783;
        terms_1[int(2)] = _S783;
        terms_1[int(3)] = _S783;
        terms_1[int(4)] = _S783;
        terms_1[int(5)] = _S783;
        FixedArray<float, 6>  _S785 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S786 = (fkClosureWeight((offset_0), (k_1)));
            float total_1 = total_0 + _S786;
            uint k_2 = k_1 + 1U;
            k_1 = k_2;
            total_0 = total_1;
        }
        bool _S787 = !(total_0 > 0.0f);
        if(_S787)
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
            BSDFMaterial _S788 = (fkClosureMaterial((offset_0), (k_1)));
            BSDFMaterial _S789 = pathMaterial(_S788, wavelength_3);
            BSDFMaterial _S790 = blurred(_S789, blur_1);
            Facets _S791 = drawFacets(in_dir_5, smooth_n_2, _S790, random_state_6);
            FixedArray<float3 , 6>  throughputs_1;
            FixedArray<float, 6>  lp_0;
            BSDF(in_dir_5, dir_8, smooth_n_2, _S790, eta_i_5, eta_o_4, _S782, _S791, &throughputs_1, &lp_0);
            float _S792 = (fkClosureWeight((offset_0), (k_1)));
            uint _S793 = droppedLobes(mask_1, _S790);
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
                bool _S794 = (lp_0[i_13]) > 0.0f;
                if(_S794)
                {
                    float3  _S795 = make_float3 (_S792) * throughputs_1[i_13] * make_float3 (lp_0[i_13]);
                    bool _S796 = ((_S793 >> i_13) & 1U) == 1U;
                    float3  _S797 = _slang_select(_S796, _S783,_S795);
                    float3  _S798 = terms_1[i_13] + _S797;
                    terms_1[i_13] = _S798;
                    float _S799 = _S792 / total_0 * lp_0[i_13];
                    float _S800 = pdfs_2[i_13] + _S799;
                    pdfs_2[i_13] = _S800;
                    float density_2 = density_0 + _S799;
                    density_0 = density_2;
                }
                else
                {
                }
                uint i_14 = i_13 + 1U;
                i_13 = i_14;
            }
            uint k_3 = k_1 + 1U;
            k_1 = k_3;
            density_1 = density_0;
        }
        density_0 = density_1;
        break;
    }
    i_13 = 0U;
    float3  f_1 = _S781;
    for(;;)
    {
        if(i_13 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S801 = (pdfs_2[i_13]) > 0.0f;
        if(_S801)
        {
            float _S802 = _slang_select(competing_0, density_0,0.0f);
            float3  _S803 = terms_1[i_13] / make_float3 (_S802 + pdf_1);
            terms_1[i_13] = _S803;
            float3  f_2 = f_1 + terms_1[i_13];
            f_1 = f_2;
        }
        uint i_15 = i_13 + 1U;
        i_13 = i_15;
    }
    bool _S804 = (fcptWorldReadsPath());
    bool _S805;
    if(_S804)
    {
        _S805 = !all_1(f_1 == _S781);
    }
    else
    {
        _S805 = false;
    }
    if(_S805)
    {
        FixedArray<float3 , 6>  _S806 = terms_1;
        FixedArray<float, 6>  _S807 = pdfs_2;
        float3  _S808 = skyColor_0(dir_8, &_S806, &_S807, depth_2);
        return _S808;
    }
    return f_1;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_6, float3  dir_9, FKSurface * surface_1, BSDFMaterial * material_17, float2  eta_1, bool is_inside_3, Facets * facets_1, float pdf_2, uint mask_2, bool competing_1, FixedArray<float3 , 6>  * terms_2, FixedArray<float, 6>  * pdfs_3)
{
    bool _S809 = wrongSide_0(is_inside_3, false, dir_9, surface_1->geometry_n);
    BSDF(in_dir_6, dir_9, surface_1->smooth_n, *material_17, eta_1.x, eta_1.y, _S809, *facets_1, terms_2, pdfs_3);
    float3  _S810 = make_float3 (0.0f);
    uint _S811 = droppedLobes(mask_2, *material_17);
    uint i_16 = 0U;
    float3  f_3 = _S810;
    for(;;)
    {
        if(i_16 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S812 = ((*pdfs_3)[i_16]) > 0.0f;
        if(_S812)
        {
            float3  _S813 = (*terms_2)[i_16] * make_float3 ((*pdfs_3)[i_16]);
            float _S814 = (*pdfs_3)[i_16];
            float _S815 = _slang_select(competing_1, _S814,0.0f);
            float3  _S816 = _S813 / make_float3 (_S815 + pdf_2);
            bool _S817 = ((_S811 >> i_16) & 1U) == 1U;
            float3  _S818 = _slang_select(_S817, _S810,_S816);
            (*terms_2)[i_16] = _S818;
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
    uint2  _S819 = (fcptEnvironmentCdfSize());
    uint2  _S820 = make_uint2 (1U, 0U);
    uint2  _S821 = _S819 - _S820;
    float2  _S822 = drawPair(init_random_state_0, 6U);
    float2  _S823 = drawPair(init_random_state_0, 7U);
    uint _S824 = _S821.x;
    uint _S825 = searchCDF_0(make_uint2 (_S824, 0U), make_uint2 (0U, 1U), _S821.y, _S822.x);
    uint _S826 = searchCDF_0(make_uint2 (0U, _S825), _S820, _S824, _S822.y);
    float2  _S827 = make_float2 ((float)_S821.x, (float)_S821.y);
    float2  _S828 = (make_float2 (float(_S826), float(_S825)) + _S823) / _S827 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S829 = _S828.y;
    float _S830 = (F32_sin((_S829)));
    float _S831 = _S828.x;
    float3  _S832 = skyFrame_0(make_float3 (_S830 * (F32_cos((_S831))), (F32_cos((_S829))), _S830 * (F32_sin((_S831)))));
    float _S833 = environmentPdf_0(_S832);
    bool _S834 = !(_S833 > 0.0f);
    if(_S834)
    {
        float3  _S835 = make_float3 (0.0f);
        return SkySample_x24init_0(_S832, _S835, _S835, init_random_state_0);
    }
    uint _S836 = surface_2->closure_count;
    bool _S837 = (surface_2->closure_count) >= 2U;
    float3  seen_0;
    if(_S837)
    {
        float3  _S838 = closuresSky_0(ray_0->unit_direction, _S832, surface_2->smooth_n, surface_2->geometry_n, surface_2->closure_offset, _S836, wavelength_4, blur_2, mask_3, eta_2.x, eta_2.y, is_inside_4, surface_2->random_state, _S833, competing_2, context_2->depth + 1U);
        seen_0 = _S838;
    }
    else
    {
        BSDFMaterial _S839 = pathMaterial(surface_2->material, wavelength_4);
        BSDFMaterial _S840 = _S839;
        FixedArray<float3 , 6>  terms_3;
        FixedArray<float, 6>  pdfs_4;
        float3  _S841 = skyLobes_0(ray_0->unit_direction, _S832, surface_2, &_S840, eta_2, is_inside_4, facets_2, _S833, mask_3, competing_2, &terms_3, &pdfs_4);
        bool _S842 = (fcptWorldReadsPath());
        bool _S843;
        if(_S842)
        {
            _S843 = !all_1(_S841 == make_float3 (0.0f));
        }
        else
        {
            _S843 = false;
        }
        if(_S843)
        {
            uint _S844 = context_2->depth + 1U;
            FixedArray<float3 , 6>  _S845 = terms_3;
            FixedArray<float, 6>  _S846 = pdfs_4;
            float3  _S847 = skyColor_0(_S832, &_S845, &_S846, _S844);
            seen_0 = _S847;
        }
        else
        {
            seen_0 = _S841;
        }
    }
    float3  _S848 = make_float3 (0.0f);
    bool _S849 = all_1(seen_0 == _S848);
    if(_S849)
    {
        return SkySample_x24init_0(_S832, _S848, _S848, init_random_state_0);
    }
    float3  _S850 = skyRadiance_0(ray_0->origin, surface_2, is_inside_4, _S832, context_2, init_random_state_0);
    return SkySample_x24init_0(_S832, _S850, seen_0 * _S850, init_random_state_0);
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
    SampleBSDF _S851 = (fcptConnectHair((surface_3->hair), ((&surface_3->material)->albedo), ((&surface_3->material)->specular_tint), (in_dir_7), (light_1->dir)));
    float3  _S852 = _S851.throughput * make_float3 (_S851.pdf);
    float _S853 = light_1->density;
    float _S854 = 1.0f + _S851.pdf * _S851.pdf / (light_1->density * light_1->density);
    bool _S855;
    if(competing_3)
    {
        _S855 = _S853 > 0.0f;
    }
    else
    {
        _S855 = false;
    }
    float _S856 = _slang_select(_S855, _S854,1.0f);
    return _S852 / make_float3 (_S856) * light_1->radiance;
}

static __device__ float sobolDraw_0(uint address_3, uint variable_3)
{
    uint2  _S857 = sobolSeed_0(address_3, variable_3);
    uint _S858 = _S857.x;
    uint _S859 = owen_0(address_3 >> 23U, _S858);
    float _S860 = sobolValue_0(_S858, _S859 & 511U, _S857.y);
    return _S860;
}

__device__ __noinline__ Random draw(uint address_4, uint variable_4)
{
    bool _S861 = (address_4 & 4194304U) != 0U;
    if(_S861)
    {
        float _S862 = sobolDraw_0(address_4, variable_4);
        return Random_x24init_0(address_4, _S862);
    }
    uint _S863 = noiseTexel_0(address_4, variable_4);
    bool _S864 = (variable_4 & 2147483648U) != 0U;
    bool _S865 = _S863 == 4294967295U;
    if(_S865)
    {
        uint _S866 = stream(address_4, variable_4 & 2147483647U);
        Random _S867 = pcg(_S866);
        if(_S864)
        {
            Random _S868 = pcg(_S867.state);
            return Random_x24init_0(address_4, _S868.value);
        }
        return Random_x24init_0(address_4, _S867.value);
    }
    uint _S869 = _slang_select(_S864, 16U,0U);
    float _S870 = noiseValue_0(_S863 >> _S869);
    return Random_x24init_0(address_4, _S870);
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_10, float3  radiance_1, float density_3, uint random_state_7)
{
    TreeSample _S871;
    (&_S871)->dir = dir_10;
    (&_S871)->radiance = radiance_1;
    (&_S871)->density = density_3;
    (&_S871)->random_state = random_state_7;
    return _S871;
}

__device__ uint pickChild(LightNode first_2, LightNode second_1, float3  p_5, float3  normal_4, float * pick_0, float * probability_3)
{
    float _S872 = importance(first_2, p_5, normal_4);
    float _S873 = importance(second_1, p_5, normal_4);
    float2  _S874 = make_float2 (_S872, _S873);
    bool _S875 = _S872 == 0.0f;
    bool _S876;
    if(_S875)
    {
        _S876 = _S873 == 0.0f;
    }
    else
    {
        _S876 = false;
    }
    if(_S876)
    {
        return 2U;
    }
    float _S877 = _S872 + _S873;
    bool _S878 = _S873 > 0.0f;
    if(_S878)
    {
        _S876 = (*pick_0 * _S877) >= _S872;
    }
    else
    {
        _S876 = false;
    }
    uint _S879 = uint(_S876);
    float _S880 = (F32_min(((*pick_0 * _S877 - float(_S879) * _S872) / _slang_vector_get_element(_S874, _S879)), (0.99999994039535522f)));
    *pick_0 = _S880;
    float _S881 = *probability_3 * (_slang_vector_get_element(_S874, _S879) / _S877);
    *probability_3 = _S881;
    return _S879;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_6, float u1_0, float u2_0)
{
    float3  _S882 = center_1 - p_6;
    float _S883 = radius_1 * radius_1 / dot_0(_S882, _S882);
    float _S884 = u1_0 * _S883 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S883), (0.0f)))))));
    float _S885 = 2.0f * u1_0;
    bool _S886 = _S883 >= 1.0f;
    float _S887 = _slang_select(_S886, _S885,_S884);
    float _S888 = (F32_sqrt(((F32_max((_S887 * (2.0f - _S887)), (0.0f))))));
    float _S889 = 6.28318548202514648f * u2_0;
    float3  _S890 = make_float3 (_S888 * (F32_cos((_S889))), 1.0f - _S887, _S888 * (F32_sin((_S889))));
    float3  _S891 = ((((_S882)) * make_float3(rnorm3df(((_S882)).x, ((_S882)).y, ((_S882)).z))));
    float3  _S892 = tangentToWorld(_S890, _S891);
    return _S892;
}

__device__ float3  pointLightRadiance(float3  color_3, float intensity_0, float radius_2)
{
    return color_3 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S893 = center_2 - ray_1->origin;
    float3  _S894 = ray_1->unit_direction;
    float _S895 = dot_0(_S893, ray_1->unit_direction);
    float3  _S896 = _S893 - make_float3 (_S895) * _S894;
    float _S897 = dot_0(_S896, _S896);
    float _S898 = radius_3 * radius_3;
    bool _S899 = _S897 > _S898;
    if(_S899)
    {
        return 4.294967296e+09f;
    }
    float _S900 = (F32_sqrt((_S898 - _S897)));
    float _S901 = _S895 - _S900;
    float _S902 = _S895 + _S900;
    bool _S903 = _S901 > 0.0000152587890625f;
    bool _S904;
    if(_S903)
    {
        _S904 = _S901 < max_len_0;
    }
    else
    {
        _S904 = false;
    }
    if(_S904)
    {
        return _S901;
    }
    bool _S905 = _S902 > 0.0000152587890625f;
    if(_S905)
    {
        _S904 = _S902 < max_len_0;
    }
    else
    {
        _S904 = false;
    }
    if(_S904)
    {
        return _S902;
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

static __device__ float3  emitted_0(float3  emissive_0, float3  dir_11, float3  n_8)
{
    float _S906 = sign_0(dot_0(- dir_11, n_8));
    float3  _S907 = emissive_0 * make_float3 ((F32_max((_S906), (0.0f))));
    bool _S908 = ((true));
    float3  _S909 = _slang_select(_S908, emissive_0,_S907);
    return _S909;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_3, float3  geometry_n_2, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S910 = draw(init_random_state_1, 4U);
    float3  _S911 = make_float3 (0.0f);
    TreeSample _S912 = TreeSample_x24init_0(_S911, _S911, 0.0f, init_random_state_1);
    TreeSample sample_0 = _S912;
    float3  _S913 = _slang_select(sided_0, _S911,smooth_n_3);
    float3  _S914 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_3;
    float pick_1 = _S910.value;
    float probability_4 = 1.0f;
    uint n_9 = 0U;
    for(;;)
    {
        uint4  _S915 = (fcptLightNode((n_9)));
        if((_S915.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S916 = (fcptLightSecond((n_9)));
        uint _S917 = n_9 + 1U;
        LightNode _S918 = (fcptLightBounds((_S917)));
        LightNode _S919 = (fcptLightBounds((_S916)));
        uint _S920 = pickChild(_S918, _S919, origin_4, _S913, &pick_1, &probability_4);
        bool _S921 = _S920 > 1U;
        if(_S921)
        {
            return sample_0;
        }
        bool _S922 = _S920 == 1U;
        uint _S923 = _slang_select(_S922, _S916,_S917);
        n_9 = _S923;
    }
    bool _S924 = n_9 == 0U;
    bool _S925;
    if(_S924)
    {
        LightNode _S926 = (fcptLightBounds((0U)));
        float _S927 = importance(_S926, origin_4, _S913);
        _S925 = !(_S927 > 0.0f);
    }
    else
    {
        _S925 = false;
    }
    if(_S925)
    {
        return sample_0;
    }
    uint4  _S928 = (fcptLightNode((n_9)));
    bool _S929 = (fcptLampsUsed());
    if(_S929)
    {
        _S925 = (_S928.x) == 2U;
    }
    else
    {
        _S925 = false;
    }
    uint _S930 = _S928.w;
    bool _S931 = (fcptLampsUsed());
    uint _S932 = _slang_select(_S931, _S930,0U);
    float2  _S933 = make_float2 (0.0f);
    FKHit _S934 = Hit_x24init_0(_S933, 4294967295U, 0U, 0U, 0.0f);
    bool _S935;
    if(_S925)
    {
        _S935 = _S932 == 0U;
    }
    else
    {
        _S935 = false;
    }
    float3  start_2;
    float3  lift_n_0;
    float3  shadow_1;
    float3  emitter_point_0;
    FKHit emitter_0;
    if(_S935)
    {
        uint _S936 = _S928.y;
        FKLight _S937 = (fcptLight((_S936)));
        if(sided_0)
        {
            float _S938 = sign_0(dot_0(geometry_n_2, _S937.position - origin_4));
            float3  lift_n_1 = smooth_n_3 * make_float3 (_S938);
            float3  _S939 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            start_2 = _S939;
            lift_n_0 = lift_n_1;
        }
        else
        {
            start_2 = _S914;
            lift_n_0 = smooth_n_3;
        }
        bool _S940 = (_S937.variance) == 0.0f;
        if(_S940)
        {
            float3  _S941 = _S937.position - start_2;
            float3  _S942 = ((((_S941)) * make_float3(rnorm3df(((_S941)).x, ((_S941)).y, ((_S941)).z))));
            (&sample_0)->dir = _S942;
            float3  _S943 = _S937.color * make_float3 (_S937.intensity) / make_float3 (dot_0(_S941, _S941) * probability_4);
            (&sample_0)->radiance = _S943;
            shadow_1 = _S941;
            emitter_0 = _S934;
            emitter_point_0 = _S911;
        }
        else
        {
            float2  _S944 = drawPair(init_random_state_1, 5U);
            float3  _S945 = sampleSphere(_S937.position, _S937.variance, start_2, _S944.x, _S944.y);
            (&sample_0)->dir = _S945;
            float _S946 = sphereDensity(_S937.position, _S937.variance, start_2);
            float _S947 = probability_4 * _S946;
            (&sample_0)->density = _S947;
            float3  _S948 = pointLightRadiance(_S937.color, _S937.intensity, _S937.variance);
            float3  _S949 = _S948 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S949;
            FKRay _S950 = Ray_x24init_0(start_2, (&sample_0)->dir);
            float _S951 = raySphere_0(_S937.position, _S937.variance, &_S950, 4.294967296e+09f);
            float3  shadow_2 = (&sample_0)->dir * make_float3 (_S951);
            FKHit _S952 = Hit_x24init_0(_S933, _S936, 0U, 1U, 0.0f);
            float3  _S953 = start_2 + shadow_2;
            shadow_1 = shadow_2;
            emitter_0 = _S952;
            emitter_point_0 = _S953;
        }
    }
    else
    {
        bool _S954 = !_S925;
        uint triangle_index_3;
        if(_S954)
        {
            uint _S955 = (fcptTriangleOffset((_S928.y)));
            uint _S956 = _S955 + _S928.z;
            triangle_index_3 = _S956;
        }
        else
        {
            triangle_index_3 = 4294967295U;
        }
        bool _S957 = _S932 == 3U;
        if(_S957)
        {
            _S935 = sided_0;
        }
        else
        {
            _S935 = false;
        }
        if(_S935)
        {
            FKLight _S958 = (fcptLight((_S928.y)));
            float _S959 = sign_0(dot_0(geometry_n_2, _S958.position - origin_4));
            float3  lift_n_2 = smooth_n_3 * make_float3 (_S959);
            float3  _S960 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            start_2 = _S960;
            lift_n_0 = lift_n_2;
        }
        else
        {
            start_2 = _S914;
            lift_n_0 = smooth_n_3;
        }
        Matrix<float, 3, 3>  _S961 = lightShape_0(_S928, triangle_index_3, _S932, start_2);
        float2  _S962 = drawPair(init_random_state_1, 5U);
        float _S963 = (F32_sqrt((_S962.x)));
        float _S964 = _S962.y;
        float2  _S965 = make_float2 (_S963 * (1.0f - _S964), _S963 * _S964);
        bool _S966 = _S932 == 1U;
        float2  uv_1;
        if(_S966)
        {
            float2  _S967 = make_float2 (2.0f) * _S962 - make_float2 (1.0f);
            uv_1 = _S967;
        }
        else
        {
            bool _S968 = _S932 >= 2U;
            if(_S968)
            {
                float _S969 = 6.28318548202514648f * _S964;
                float2  _S970 = make_float2 (_S963) * make_float2 ((F32_cos((_S969))), (F32_sin((_S969))));
                uv_1 = _S970;
            }
            else
            {
                uv_1 = _S965;
            }
        }
        float _S971 = 1.0f - uv_1.x - uv_1.y;
        float _S972 = 1.0f - _S963;
        bool _S973 = _S932 == 0U;
        float _S974 = _slang_select(_S973, _S972,_S971);
        float3  _S975 = mul_0(make_float3 (_S974, uv_1.x, uv_1.y), _S961);
        float3  _S976 = cross_0(_S961.rows[int(1)] - _S961.rows[int(0)], _S961.rows[int(2)] - _S961.rows[int(0)]);
        if(_S925)
        {
            _S935 = !((dot_0(_S976, _S975 - origin_4)) > 0.0f);
        }
        else
        {
            _S935 = false;
        }
        if(_S935)
        {
            return sample_0;
        }
        if(sided_0)
        {
            float _S977 = sign_0(dot_0(geometry_n_2, _S975 - origin_4));
            float3  _S978 = smooth_n_3 * make_float3 (_S977);
            float3  _S979 = _slang_select(_S957, lift_n_0,_S978);
            float3  _S980 = origin_4 + make_float3 (geometry_offset_1) * _S979;
            start_2 = _S980;
            lift_n_0 = _S979;
        }
        else
        {
            bool _S981 = !((dot_0(smooth_n_3, _S975 - origin_4)) > 0.0f);
            if(_S981)
            {
                return sample_0;
            }
        }
        FKHit _S982 = Hit_x24init_0(uv_1, _S928.y, triangle_index_3, uint(_S925), 0.0f);
        float3  _S983 = _S975 - start_2;
        float3  _S984 = ((((_S983)) * make_float3(rnorm3df(((_S983)).x, ((_S983)).y, ((_S983)).z))));
        (&sample_0)->dir = _S984;
        float _S985 = probability_4;
        float _S986 = _slang_select(_S966, 8.0f,1.0f);
        bool _S987 = _S932 >= 2U;
        float _S988 = _slang_select(_S987, 6.28318548202514648f,_S986);
        float _S989 = solidAngle(_S985, _S976 * make_float3 (_S988), _S983);
        (&sample_0)->density = _S989;
        shadow_1 = _S983;
        emitter_0 = _S982;
        emitter_point_0 = _S975;
    }
    FKHit _S990 = emitter_0;
    float3  _S991 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, init_random_state_1, &_S990);
    bool _S992 = (emitter_0.instance_index) != 4294967295U;
    if(_S992)
    {
        bool _S993 = (fcptShadowFirst());
        bool _S994 = !_S993;
        if(_S994)
        {
            _S925 = true;
        }
        else
        {
            _S925 = !all_1(_S991 == _S911);
        }
    }
    else
    {
        _S925 = false;
    }
    if(_S925)
    {
        FKSurface _S995 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (init_random_state_1), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S995.random_state;
        float3  _S996 = emitted_0(_S995.material.emissive, (&sample_0)->dir, _S995.smooth_n);
        float3  _S997 = _slang_select(_S995.skip, _S911,_S996);
        float3  _S998 = _S997 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S998;
    }
    float3  _S999 = (&sample_0)->radiance * _S991;
    bool _S1000 = all_1(_S991 == _S911);
    float3  _S1001 = _slang_select(_S1000, _S911,_S999);
    (&sample_0)->radiance = _S1001;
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
    float _S1002 = 1.0f / (1.0f + b_1 / a_6 * (b_1 / a_6));
    bool _S1003 = b_1 > 0.0f;
    float _S1004 = _slang_select(_S1003, _S1002,1.0f);
    return _S1004;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_0, float3  light_point_1)
{
    bool _S1005 = vertex_0->none;
    if(_S1005)
    {
        return 1.0f;
    }
    uint _S1006 = (fcptLightSlot((*hit_0)));
    float _S1007 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S1006, light_point_1);
    float _S1008 = powerHeuristic(vertex_0->pdf, _S1007);
    return _S1008;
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
    float2  clamps;
};

static __device__ Shift Shift_x24init_0(float3  f_5, float jac_0)
{
    Shift _S1009;
    (&_S1009)->f = f_5;
    (&_S1009)->jac = jac_0;
    return _S1009;
}

__device__ float3  pathColor(float3  f_6, float3  weight_0, float wavelength_5)
{
    bool _S1010 = wavelength_5 > 0.0f;
    if(_S1010)
    {
        float _S1011 = upsample(f_6, wavelength_5);
        return weight_0 * make_float3 (_S1011);
    }
    return f_6;
}

static __device__ uint extractBits_0(uint e_1, uint offset_1, uint count_2)
{
    return (e_1 >> offset_1) & ((1U << count_2) - 1U);
}

__device__ float3  safeDivide(float3  a_7, float3  b_2)
{
    float3  _S1012 = a_7 / b_2;
    float3  _S1013 = make_float3 (0.0f);
    bool3  _S1014 = b_2 == _S1013;
    float3  _S1015 = _slang_select(_S1014, _S1013,_S1012);
    return _S1015;
}

static __device__ uint insertBits_0(uint e_2, uint newbits_0, uint offset_2, uint count_3)
{
    uint _S1016 = (1U << count_3) - 1U;
    return (e_2 & (~(_S1016 << offset_2))) | ((newbits_0 & _S1016) << offset_2);
}

__device__ uint suffixBounces(uint counts_0, uint before_0, bool escaped_0, bool blurs_0)
{
    uint _S1017 = (counts_0 & 545392672U) >> 5U;
    uint _S1018 = _slang_select(escaped_0, _S1017,0U);
    uint _S1019 = (counts_0 & 3749574623U) - _S1018 - before_0;
    uint _S1020 = extractBits_0(before_0, 24U, 5U);
    uint _S1021 = insertBits_0(_S1019, _S1020, 24U, 5U);
    uint _S1022 = _slang_select(blurs_0, 1U,0U);
    uint _S1023 = insertBits_0(_S1021, _S1022, 31U, 1U);
    return _S1023;
}

__device__ Reservoir withEnd(Reservoir r_3, uint end_type_0, uint end_0, float3  f_7, uint counts_1)
{
    Reservoir candidate_0 = r_3;
    uint _S1024 = insertBits_0(r_3.path, end_0, 0U, 5U);
    uint _S1025 = insertBits_0(_S1024, end_type_0, 12U, 3U);
    (&candidate_0)->path = _S1025;
    (&candidate_0)->f = f_7;
    uint _S1026 = counts_1 & 8255455U;
    bool _S1027 = end_type_0 == 1U;
    bool _S1028;
    if(_S1027)
    {
        _S1028 = true;
    }
    else
    {
        _S1028 = end_type_0 == 2U;
    }
    if(_S1028)
    {
        _S1028 = true;
    }
    else
    {
        _S1028 = end_type_0 == 3U;
    }
    bool _S1029 = _S1026 == 0U;
    if(_S1029)
    {
        _S1028 = true;
    }
    else
    {
        if(_S1028)
        {
            _S1028 = (_S1026 & 4294700990U) == 0U;
        }
        else
        {
            _S1028 = false;
        }
        if(_S1028)
        {
            _S1028 = (_S1026 & (_S1026 - 1U)) == 0U;
        }
        else
        {
            _S1028 = false;
        }
    }
    uint _S1030 = _slang_select(_S1028, 1U,0U);
    uint _S1031 = insertBits_0(r_3.bounces, _S1030, 30U, 1U);
    (&candidate_0)->bounces = _S1031;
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
    float _S1032 = rgb_to_greyscale(abs_0(f_8));
    return _S1032;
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

__device__ float3  clampContribution(float3  color_4, float clamp_2)
{
    float3  _S1033 = make_float3 (0.0f);
    bool3  _S1034 = isfinite_0(color_4);
    float3  _S1035 = _slang_select(_S1034, color_4,_S1033);
    float _S1036 = (F32_abs((_S1035.x))) + (F32_abs((_S1035.y))) + (F32_abs((_S1035.z)));
    float _S1037 = 3.0f * clamp_2;
    float _S1038 = _S1037 / _S1036;
    bool _S1039 = clamp_2 > 0.0f;
    bool _S1040;
    if(_S1039)
    {
        _S1040 = _S1036 > _S1037;
    }
    else
    {
        _S1040 = false;
    }
    float _S1041 = _slang_select(_S1040, _S1038,1.0f);
    return _S1035 * make_float3 (_S1041);
}

__device__ void offer(Selection * sel_0, Reservoir candidate_1, float3  weight_1)
{
    float _S1042 = resamplingTarget(weight_1);
    bool _S1043 = _S1042 > 0.0f;
    bool _S1044;
    if(_S1043)
    {
        _S1044 = _S1042 < 3.00000000549775576e+38f;
    }
    else
    {
        _S1044 = false;
    }
    bool _S1045 = !_S1044;
    if(_S1045)
    {
        return;
    }
    uint _S1046 = extractBits_0(candidate_1.bounces, 30U, 1U);
    bool _S1047 = _S1046 == 1U;
    float _S1048 = sel_0->clamps.y;
    float _S1049 = sel_0->clamps.x;
    float _S1050 = _slang_select(_S1047, _S1049,_S1048);
    float3  clamped_0 = clampContribution(weight_1, _S1050);
    bool _S1051 = sel_0->sums;
    if(_S1051)
    {
        float3  _S1052 = sel_0->color + clamped_0;
        sel_0->color = _S1052;
        return;
    }
    float _S1053 = sel_0->w_sum + _S1042;
    sel_0->w_sum = _S1053;
    float3  _S1054 = sel_0->color + clamped_0;
    sel_0->color = _S1054;
    Random _S1055 = pcg(sel_0->random_state);
    sel_0->random_state = _S1055.state;
    bool _S1056 = (_S1055.value * sel_0->w_sum) <= _S1042;
    if(_S1056)
    {
        sel_0->r = candidate_1;
    }
    return;
}

static __device__ Shift escape_0(Reservoir * r_4, bool replay_0, uint stop_0, uint rc_0, uint end_1, uint end_type_1, float scale_2, uint strata_0, Reservoir * chain_0, float3  chain_throughput_0, uint b_3, FKRay * ray_2, float3  throughput_0, float density_4, Vertex * prev_0, NEEVertex * nee_vertex_0, float sky_pdf_0, float3  spectral_weight_0, float wavelength_6, uint counts_2, bool blurs_1, Selection * sel_1)
{
    Shift _S1057 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
    bool _S1058 = !nee_vertex_0->none;
    float _S1059 = _slang_select(_S1058, sky_pdf_0,0.0f);
    float3  _S1060 = ray_2->unit_direction;
    float _S1061 = escapeWeight_0(_S1059, ray_2->unit_direction);
    uint _S1062 = prev_0->lobe;
    bool _S1063 = (fcptFlagsEscapes());
    float3  _S1064 = environment_0(_S1060, b_3, (prev_0->lobe) | _slang_select(_S1063, 8U,0U));
    float3  _S1065 = pathColor(throughput_0 * _S1064, spectral_weight_0, wavelength_6);
    if(replay_0)
    {
        bool _S1066 = b_3 == stop_0;
        bool _S1067;
        if(_S1066)
        {
            _S1067 = rc_0 == 3U;
        }
        else
        {
            _S1067 = false;
        }
        if(_S1067)
        {
            return Shift_x24init_0(_S1065 * make_float3 (_S1061) / make_float3 (r_4->jac), density_4 / r_4->jac);
        }
        bool _S1068 = rc_0 == 0U;
        if(_S1068)
        {
            _S1067 = end_type_1 == 3U;
        }
        else
        {
            _S1067 = false;
        }
        if(_S1067)
        {
            _S1067 = b_3 == end_1;
        }
        else
        {
            _S1067 = false;
        }
        if(_S1067)
        {
            _S1067 = !prev_0->rough;
        }
        else
        {
            _S1067 = false;
        }
        if(_S1067)
        {
            return Shift_x24init_0(_S1065 * make_float3 (_S1061), 1.0f);
        }
        return _S1057;
    }
    Reservoir candidate_2 = *chain_0;
    uint _S1069 = chain_0->path;
    uint _S1070 = extractBits_0(chain_0->path, 10U, 2U);
    bool _S1071 = _S1070 == 1U;
    if(_S1071)
    {
        uint _S1072 = extractBits_0(_S1069, 5U, 5U);
        bool _S1073 = _S1072 == b_3;
        float _S1074 = _slang_select(_S1073, 1.0f,_S1061);
        float3  _S1075 = safeDivide(_S1065 * make_float3 (_S1074), chain_throughput_0);
        (&candidate_2)->radiance = _S1075;
        uint _S1076 = suffixBounces(counts_2, chain_0->bounces, true, blurs_1);
        (&candidate_2)->bounces = _S1076;
    }
    else
    {
        bool _S1077 = prev_0->rough;
        if(_S1077)
        {
            uint _S1078 = insertBits_0(strata_0, b_3 + 1U, 5U, 5U);
            uint _S1079 = insertBits_0(_S1078, 3U, 10U, 2U);
            uint _S1080 = insertBits_0(_S1079, _S1062, 15U, 3U);
            bool _S1081 = prev_0->inside;
            uint _S1082 = _slang_select(_S1081, 1U,0U);
            uint _S1083 = insertBits_0(_S1080, _S1082, 22U, 1U);
            (&candidate_2)->path = _S1083;
            (&candidate_2)->jac = prev_0->pdf;
            (&candidate_2)->dir = _S1060;
        }
    }
    float3  _S1084 = _S1065 * make_float3 (_S1061);
    Reservoir _S1085 = withEnd(candidate_2, 3U, b_3, _S1084, counts_2);
    offer(sel_1, _S1085, _S1084 * make_float3 (scale_2) / make_float3 (density_4));
    return _S1057;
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
    float3  color_5;
    float3  glow_0;
    uint seed_3;
    uint rpath_0;
    uint last_b_0;
    uint counts_3;
    bool layered_0;
    float min_pdf_0;
    bool diffused_0;
    uint stop_1;
    bool resume_0;
    bool suspended_0;
};

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_3, float3  origin_5, float3  smooth_n_4, float3  start_3)
{
    NEEVertex _S1086;
    (&_S1086)->none = none_0;
    (&_S1086)->pdf = pdf_3;
    (&_S1086)->origin = origin_5;
    (&_S1086)->smooth_n = smooth_n_4;
    (&_S1086)->start = start_3;
    return _S1086;
}

static __device__ Vertex Vertex_x24init_0(bool rough_1, uint lobe_1, float pdf_4, float cos_0, bool inside_0)
{
    Vertex _S1087;
    (&_S1087)->rough = rough_1;
    (&_S1087)->lobe = lobe_1;
    (&_S1087)->pdf = pdf_4;
    (&_S1087)->cos = cos_0;
    (&_S1087)->inside = inside_0;
    return _S1087;
}

__device__ uint noiseAddress(uint origin_6, uint bounce_0)
{
    uint2  _S1088 = make_uint2 (origin_6 & 2047U, (origin_6 >> 11U) & 2047U);
    uint _S1089 = 64U + bounce_0 * 17U;
    uint _S1090 = (fkBlueNoiseSize());
    uint2  _S1091 = noiseOffset(_S1089, _S1090);
    uint2  _S1092 = (_S1088 + _S1091) & make_uint2 (2047U);
    uint _S1093 = ((_S1092.x) | ((_S1092.y) << 11U)) | ((origin_6 >> 23U) << 23U);
    bool _S1094 = bounce_0 == 0U;
    uint _S1095 = _slang_select(_S1094, 4194304U,0U);
    return _S1093 | _S1095;
}

__device__ bool withinLimits(uint counts_4, uint limits_0)
{
    return (((limits_0 | 545392672U) - (counts_4 & 3749574623U)) & 545392672U) == 545392672U;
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
    float3  _S1096 = exp_0(- scatter_0 * make_float3 (distance_1));
    float3  _S1097 = make_float3 (3.0f) * exp_0(- extinction_0 * make_float3 (distance_1));
    float3  _S1098 = _S1097 / make_float3 (_S1096.x + _S1096.y + _S1096.z);
    float3  _S1099 = scatter_0 * _S1097 / make_float3 (dot_0(scatter_0, _S1096));
    float3  _S1100 = _slang_select(scatters_0, _S1099,_S1098);
    return _S1100;
}

static __device__ uint arrivalLobe_0(uint b_5, uint prev_lobe_0)
{
    bool _S1101 = b_5 > 0U;
    uint _S1102 = _slang_select(_S1101, prev_lobe_0,3U);
    return _S1102;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_1, uint depth_3, uint lobe_2, bool surface_4, float length_2, float width_1, FKHit * own_0, bool fiber_0)
{
    ShadowContext _S1103;
    (&_S1103)->extinction_behind = extinction_behind_0;
    (&_S1103)->extinction_front = extinction_front_0;
    (&_S1103)->fillings = fillings_0;
    (&_S1103)->side = side_1;
    (&_S1103)->depth = depth_3;
    (&_S1103)->lobe = lobe_2;
    (&_S1103)->surface = surface_4;
    (&_S1103)->length = length_2;
    (&_S1103)->width = width_1;
    (&_S1103)->own = *own_0;
    (&_S1103)->fiber = fiber_0;
    return _S1103;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1104 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1104)
    {
        return 0.07957746833562851f;
    }
    float _S1105 = g_0 * g_0;
    float _S1106 = 1.0f + _S1105 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1105) * 0.25f * 0.31830987334251404f / (_S1106 * (F32_sqrt((_S1106))));
}

__device__ bool blurs(float filter_0, float min_pdf_1)
{
    bool _S1107 = filter_0 < 4.294967296e+09f;
    bool _S1108;
    if(_S1107)
    {
        _S1108 = (filter_0 * min_pdf_1) < 1.0f;
    }
    else
    {
        _S1108 = false;
    }
    return _S1108;
}

__device__ float survivalProbability(float3  throughput_2, float density_6)
{
    return (F32_min(((F32_max(((F32_max((throughput_2.x), ((F32_max((throughput_2.y), (throughput_2.z)))))) / density_6), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_8)
{
    float2  _S1109 = drawPair(random_state_8, 11U);
    float _S1110 = 1.0f - 2.0f * _S1109.x;
    float _S1111 = (F32_sqrt(((F32_max((1.0f - _S1110 * _S1110), (0.0f))))));
    float _S1112 = 6.28318548202514648f * _S1109.y;
    return make_float3 (_S1111 * (F32_cos((_S1112))), _S1111 * (F32_sin((_S1112))), _S1110);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_12, uint random_state_9, float * pdf_5)
{
    bool _S1113 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1113)
    {
        *pdf_5 = 0.07957746833562851f;
        float3  _S1114 = isotropic_0(random_state_9);
        return _S1114;
    }
    float2  _S1115 = drawPair(random_state_9, 11U);
    float _S1116 = g_1 * g_1;
    float _S1117 = 2.0f * g_1;
    float _S1118 = (1.0f - _S1116) / (1.0f - g_1 + _S1117 * _S1115.x);
    float _S1119 = clamp_0((1.0f + _S1116 - _S1118 * _S1118) / _S1117, -1.0f, 1.0f);
    float _S1120 = (F32_sqrt(((F32_max((1.0f - _S1119 * _S1119), (0.0f))))));
    float _S1121 = 6.28318548202514648f * _S1115.y;
    float _S1122 = phaseHG_0(g_1, _S1119);
    *pdf_5 = _S1122;
    float3  _S1123 = tangentToWorld(make_float3 (_S1120 * (F32_cos((_S1121))), _S1119, _S1120 * (F32_sin((_S1121)))), dir_12);
    float3  _S1124 = ((((_S1123)) * make_float3(rnorm3df(((_S1123)).x, ((_S1123)).y, ((_S1123)).z))));
    return _S1124;
}

__device__ uint counted(uint counts_5, uint kind_0)
{
    uint _S1125 = 1U << kind_0;
    uint _S1126 = extractBits_0(counts_5, kind_0, 5U);
    bool _S1127 = _S1126 < 31U;
    uint _S1128 = _slang_select(_S1127, _S1125,0U);
    return counts_5 + _S1128;
}

__device__ uint taken(uint counts_6, uint kind_1)
{
    uint _S1129 = counted(counts_6 & 3749574623U, kind_1);
    return _S1129 | (32U << kind_1);
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_1, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_2, float velvet_0, float3  toon_2, float dispersion_0, float coat_3, float coat_roughness_0, float coat_ior_0, float3  coat_tint_0, float3  coat_normal_0)
{
    BSDFMaterial _S1130;
    (&_S1130)->albedo = albedo_1;
    (&_S1130)->emissive = emissive_1;
    (&_S1130)->roughness = roughness_0;
    (&_S1130)->metallic = metallic_0;
    (&_S1130)->transmission = transmission_0;
    (&_S1130)->ior = ior_1;
    (&_S1130)->absorption = absorption_0;
    (&_S1130)->specular_tint = specular_tint_0;
    (&_S1130)->specular_level = specular_level_0;
    (&_S1130)->translucent = translucent_0;
    (&_S1130)->sheen = sheen_2;
    (&_S1130)->sheen_roughness = sheen_roughness_0;
    (&_S1130)->anisotropy = anisotropy_0;
    (&_S1130)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1130)->tangent = tangent_2;
    (&_S1130)->velvet = velvet_0;
    (&_S1130)->toon = toon_2;
    (&_S1130)->dispersion = dispersion_0;
    (&_S1130)->coat = coat_3;
    (&_S1130)->coat_roughness = coat_roughness_0;
    (&_S1130)->coat_ior = coat_ior_0;
    (&_S1130)->coat_tint = coat_tint_0;
    (&_S1130)->coat_normal = coat_normal_0;
    return _S1130;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1131;
    (&_S1131)->scatter = scatter_1;
    (&_S1131)->extinction = extinction_1;
    (&_S1131)->g = g_2;
    return _S1131;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_5, float3  geometry_n_3, float geometry_offset_2, BSDFMaterial * material_18, bool skip_0, uint random_state_10, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0, uint closure_offset_0, uint closure_count_0)
{
    FKSurface _S1132;
    (&_S1132)->smooth_n = smooth_n_5;
    (&_S1132)->geometry_n = geometry_n_3;
    (&_S1132)->geometry_offset = geometry_offset_2;
    (&_S1132)->material = *material_18;
    (&_S1132)->skip = skip_0;
    (&_S1132)->random_state = random_state_10;
    (&_S1132)->coverage = coverage_0;
    (&_S1132)->encloses = encloses_0;
    (&_S1132)->volume = *volume_0;
    (&_S1132)->fills = fills_0;
    (&_S1132)->hair = hair_0;
    (&_S1132)->closure_offset = closure_offset_0;
    (&_S1132)->closure_count = closure_count_0;
    return _S1132;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_5, float u_1)
{
    float _S1133 = surface_5->coverage;
    bool _S1134 = u_1 < _S1133;
    if(_S1134)
    {
        return *surface_5;
    }
    float3  _S1135 = make_float3 (0.0f);
    float3  _S1136 = make_float3 (1.0f);
    BSDFMaterial _S1137 = Material_x24init_0(_S1135, _S1135, 0.0f, 0.0f, 0.0f, 0.0f, _S1135, _S1136, 1.0f, _S1135, _S1135, 0.5f, 0.0f, 0.0f, _S1135, 0.0f, _S1135, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1136, _S1135);
    BSDFMaterial material_19 = _S1137;
    (&material_19)->albedo = _S1136;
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
    bool _S1138 = transmission_1 > 0.0f;
    bool _S1139;
    if(_S1138)
    {
        _S1139 = true;
    }
    else
    {
        _S1139 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1140 = _slang_select(_S1139, 1.0f,-1.0f);
    return _S1140;
}

static __device__ bool arrivesBehind_0(float3  dir_13, float3  n_10)
{
    return (dot_0(dir_13, n_10)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_6, float3  dir_14)
{
    float3  _S1141 = surface_6->geometry_n;
    float _S1142 = facingSign((&surface_6->material)->transmission, surface_6->geometry_n, dir_14);
    FKSurface faced_0 = *surface_6;
    float3  _S1143 = surface_6->smooth_n * make_float3 (_S1142);
    (&faced_0)->smooth_n = _S1143;
    float3  _S1144 = _S1141 * make_float3 (_S1142);
    (&faced_0)->geometry_n = _S1144;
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
    float3  _S1145 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_2) * log_0(_S1145));
}

__device__ bool dispersive(BSDFMaterial material_20)
{
    bool _S1146 = (material_20.dispersion) > 0.0f;
    bool _S1147;
    if(_S1146)
    {
        _S1147 = (material_20.ior) != 1.0f;
    }
    else
    {
        _S1147 = false;
    }
    return _S1147;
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
        uint _S1148 = (low_1 + high_1 + 1U) / 2U;
        bool _S1149 = (WAVELENGTH_CDF_0[_S1148]) <= u_2;
        if(_S1149)
        {
            low_1 = _S1148;
        }
        else
        {
            uint _S1150 = _S1148 - 1U;
            high_1 = _S1150;
        }
    }
    uint _S1151 = low_1;
    float _S1152 = WAVELENGTH_CDF_0[low_1 + 1U] - WAVELENGTH_CDF_0[low_1];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_1) + (u_2 - WAVELENGTH_CDF_0[_S1151]) / _S1152), _S1152 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_8)
{
    float _S1153 = clamp_0((wavelength_8 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1154 = (U32_min((uint(_S1153)), (79U)));
    uint _S1155 = 3U * _S1154;
    float3  _S1156 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1155], WAVELENGTH_WEIGHTS_0[_S1155 + 1U], WAVELENGTH_WEIGHTS_0[_S1155 + 2U]);
    float3  _S1157 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1155 + 3U], WAVELENGTH_WEIGHTS_0[_S1155 + 4U], WAVELENGTH_WEIGHTS_0[_S1155 + 5U]);
    return _S1156 + (_S1157 - _S1156) * make_float3 (_S1153 - float(_S1154));
}

__device__ float blurOf(float filter_1, float min_pdf_2)
{
    float _S1158 = (F32_sqrt(((F32_sqrt((1.0f - filter_1 * min_pdf_2))) * 0.5f)));
    bool _S1159 = blurs(filter_1, min_pdf_2);
    float _S1160 = _slang_select(_S1159, _S1158,0.0f);
    return _S1160;
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_21)
{
    float _S1161 = rgb_to_greyscale(material_21->translucent);
    return _S1161 > 0.0f;
}

__device__ float dispersedIor(float ior_2, float dispersion_1, float wavelength_9)
{
    bool _S1162 = !(dispersion_1 > 0.0f);
    if(_S1162)
    {
        return ior_2;
    }
    float _S1163 = (ior_2 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    return ior_2 + _S1163 * (1.0f / (wavelength_9 * wavelength_9) - 2.89662933349609375f);
}

__device__ float2  vertexEta(BSDFMaterial material_22, float n_dot_v_0)
{
    bool _S1164 = n_dot_v_0 < 0.0f;
    float _S1165 = _slang_select(_S1164, material_22.ior,1.0f);
    float _S1166 = _slang_select(_S1164, 1.0f,material_22.ior);
    return make_float2 (_S1165, _S1166);
}

__device__ float2  wavelengthEta(BSDFMaterial material_23, float n_dot_v_1, float wavelength_10)
{
    BSDFMaterial refractive_0 = material_23;
    bool _S1167 = wavelength_10 > 0.0f;
    if(_S1167)
    {
        float _S1168 = dispersedIor(material_23.ior, material_23.dispersion, wavelength_10);
        (&refractive_0)->ior = _S1168;
    }
    float2  _S1169 = vertexEta(refractive_0, n_dot_v_1);
    return _S1169;
}

__device__ bool neeDecision(BSDFMaterial material_24, float n_dot_v_2, float eta_i_6, float eta_o_5)
{
    float _S1170 = fresnel((F32_abs((n_dot_v_2))), eta_i_6, eta_o_5);
    float3  _S1171 = mix_0(make_float3 (_S1170), material_24.albedo, material_24.metallic);
    float _S1172 = rgb_to_greyscale(_S1171);
    float _S1173 = (F32_max(((1.0f - _S1172) * (1.0f - material_24.metallic) * (1.0f - material_24.transmission)), (0.0f)));
    bool _S1174 = _S1173 > 0.03999999910593033f;
    bool _S1175;
    if(_S1174)
    {
        _S1175 = true;
    }
    else
    {
        _S1175 = (material_24.roughness) > 0.10000000149011612f;
    }
    return _S1175;
}

__device__ bool closuresNEE(uint offset_3, uint count_4, float wavelength_11, float blur_3, float n_dot_v_3, float eta_i_7, float eta_o_6)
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
            BSDFMaterial _S1176 = (fkClosureMaterial((offset_3), (k_4)));
            BSDFMaterial _S1177 = pathMaterial(_S1176, wavelength_11);
            BSDFMaterial _S1178 = blurred(_S1177, blur_3);
            bool _S1179 = neeDecision(_S1178, n_dot_v_3, eta_i_7, eta_o_6);
            nee_0 = _S1179;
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
    MediumSides _S1180;
    (&_S1180)->behind = *behind_1;
    (&_S1180)->front = *front_0;
    (&_S1180)->fillings = fillings_1;
    (&_S1180)->face = face_1;
    return _S1180;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_7, FKMedium * medium_0, uint filling_1, float3  dir_15, FKMedium * outside_0)
{
    float3  _S1181 = surface_7->geometry_n;
    MediumSides _S1182 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_1), surface_7->geometry_n);
    MediumSides sides_0 = _S1182;
    bool _S1183 = surface_7->encloses;
    if(_S1183)
    {
        (&sides_0)->behind = surface_7->volume;
        *&((&(&sides_0)->fillings)->x) = surface_7->fills;
        bool _S1184 = (dot_0(dir_15, _S1181)) > 0.0f;
        if(_S1184)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_8, bool turned_1, float3  extinction_2, uint filling_2, float3  dir_16, uint depth_4, uint lobe_3, float length_3, float width_2, FKHit * own_1, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1185 = surface_8->geometry_n;
    ShadowContext _S1186 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_2), surface_8->geometry_n, depth_4, lobe_3, true, length_3, width_2, own_1, fiber_1);
    bool _S1187 = surface_8->encloses;
    ShadowContext context_4;
    if(_S1187)
    {
        FKSurface faced_1 = *surface_8;
        float3  _S1188 = - _S1185;
        float3  _S1189 = _slang_select(turned_1, _S1188,_S1185);
        (&faced_1)->geometry_n = _S1189;
        FKMedium _S1190 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1191 = faced_1;
        FKMedium _S1192 = _S1190;
        MediumSides _S1193 = mediumSides_0(&_S1191, &_S1192, filling_2, dir_16, outside_1);
        ShadowContext _S1194 = ShadowContext_x24init_0(_S1193.behind.extinction, _S1193.front.extinction, _S1193.fillings, _S1185, depth_4, lobe_3, true, length_3, width_2, own_1, fiber_1);
        if(turned_1)
        {
            uint2  _S1195 = _S1193.fillings;
            ShadowContext _S1196 = ShadowContext_x24init_0(_S1193.front.extinction, _S1193.behind.extinction, uint2 {_S1195.y, _S1195.x}, _S1185, depth_4, lobe_3, true, length_3, width_2, own_1, fiber_1);
            context_4 = _S1196;
        }
        else
        {
            context_4 = _S1194;
        }
    }
    else
    {
        context_4 = _S1186;
    }
    return context_4;
}

__device__ __noinline__ float3  closuresBSDF(float3  in_dir_8, float3  out_dir_2, float3  n_11, uint offset_4, uint count_5, float wavelength_12, float blur_4, uint mask_4, float eta_i_8, float eta_o_7, bool refracted_6, uint random_state_11, float * density_7)
{
    float3  _S1197;
    uint i_23;
    FixedArray<float3 , 6>  terms_4;
    FixedArray<float, 6>  pdfs_5;
    for(;;)
    {
        float3  _S1198 = make_float3 (0.0f);
        _S1197 = _S1198;
        FixedArray<float3 , 6>  _S1199 = { { _S1198, _S1198, _S1198, _S1198, _S1198, _S1198 } };
        terms_4[int(0)] = _S1198;
        terms_4[int(1)] = _S1198;
        terms_4[int(2)] = _S1198;
        terms_4[int(3)] = _S1198;
        terms_4[int(4)] = _S1198;
        terms_4[int(5)] = _S1198;
        FixedArray<float, 6>  _S1200 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S1201 = (fkClosureWeight((offset_4), (k_6)));
            float total_3 = total_2 + _S1201;
            uint k_7 = k_6 + 1U;
            k_6 = k_7;
            total_2 = total_3;
        }
        bool _S1202 = !(total_2 > 0.0f);
        if(_S1202)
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
            BSDFMaterial _S1203 = (fkClosureMaterial((offset_4), (k_6)));
            BSDFMaterial _S1204 = pathMaterial(_S1203, wavelength_12);
            BSDFMaterial _S1205 = blurred(_S1204, blur_4);
            Facets _S1206 = drawFacets(in_dir_8, n_11, _S1205, random_state_11);
            FixedArray<float3 , 6>  throughputs_2;
            FixedArray<float, 6>  lp_1;
            BSDF(in_dir_8, out_dir_2, n_11, _S1205, eta_i_8, eta_o_7, refracted_6, _S1206, &throughputs_2, &lp_1);
            float _S1207 = (fkClosureWeight((offset_4), (k_6)));
            uint _S1208 = droppedLobes(mask_4, _S1205);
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
                bool _S1209 = (lp_1[i_23]) > 0.0f;
                if(_S1209)
                {
                    float3  _S1210 = make_float3 (_S1207) * throughputs_2[i_23] * make_float3 (lp_1[i_23]);
                    bool _S1211 = ((_S1208 >> i_23) & 1U) == 1U;
                    float3  _S1212 = _slang_select(_S1211, _S1198,_S1210);
                    float3  _S1213 = terms_4[i_23] + _S1212;
                    terms_4[i_23] = _S1213;
                    float _S1214 = _S1207 / total_2 * lp_1[i_23];
                    float _S1215 = pdfs_5[i_23] + _S1214;
                    pdfs_5[i_23] = _S1215;
                    float _S1216 = *density_7 + _S1214;
                    *density_7 = _S1216;
                }
                else
                {
                }
                uint i_24 = i_23 + 1U;
                i_23 = i_24;
            }
            uint k_8 = k_6 + 1U;
            k_6 = k_8;
        }
        break;
    }
    i_23 = 0U;
    float3  f_9 = _S1197;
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

static __device__ float3  closuresLight_0(float3  in_dir_9, TreeSample * light_2, FKSurface * surface_9, float wavelength_13, float blur_5, uint mask_5, float2  eta_3, bool competing_4)
{
    float3  _S1217 = light_2->dir;
    bool _S1218 = (dot_0(surface_9->geometry_n, - in_dir_9) * dot_0(surface_9->geometry_n, light_2->dir)) <= 0.0f;
    float density_8;
    float3  _S1219 = closuresBSDF(in_dir_9, _S1217, surface_9->smooth_n, surface_9->closure_offset, surface_9->closure_count, wavelength_13, blur_5, mask_5, eta_3.x, eta_3.y, _S1218, surface_9->random_state, &density_8);
    bool _S1220;
    if(competing_4)
    {
        _S1220 = (light_2->density) != 0.0f;
    }
    else
    {
        _S1220 = false;
    }
    float3  _S1221 = _S1219 * light_2->radiance;
    float _S1222 = light_2->density * light_2->density;
    float _S1223 = _S1222 / (_S1222 + density_8 * density_8);
    float _S1224 = _slang_select(_S1220, _S1223,1.0f);
    return _S1221 * make_float3 (_S1224);
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_10, TreeSample * light_3, float3  smooth_n_6, float3  geometry_n_4, BSDFMaterial * material_25, float eta_i_9, float eta_o_8, bool competing_5, Facets * facets_3, uint mask_6)
{
    float3  _S1225 = light_3->dir;
    bool _S1226 = (dot_0(geometry_n_4, - in_dir_10) * dot_0(geometry_n_4, light_3->dir)) <= 0.0f;
    FixedArray<float3 , 6>  throughputs_3;
    FixedArray<float, 6>  pdfs_6;
    BSDF(in_dir_10, _S1225, smooth_n_6, *material_25, eta_i_9, eta_o_8, _S1226, *facets_3, &throughputs_3, &pdfs_6);
    bool _S1227;
    if(competing_5)
    {
        _S1227 = (light_3->density) != 0.0f;
    }
    else
    {
        _S1227 = false;
    }
    float3  _S1228 = make_float3 (0.0f);
    uint _S1229 = droppedLobes(mask_6, *material_25);
    uint i_26 = 0U;
    float3  f_11 = _S1228;
    for(;;)
    {
        if(i_26 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1230 = (pdfs_6[i_26]) > 0.0f;
        bool _S1231;
        if(_S1230)
        {
            _S1231 = ((_S1229 >> i_26) & 1U) == 0U;
        }
        else
        {
            _S1231 = false;
        }
        if(_S1231)
        {
            float3  f_12;
            if(_S1227)
            {
                float _S1232 = light_3->density;
                float _S1233 = pdfs_6[i_26] / light_3->density;
                float3  f_13 = f_11 + throughputs_3[i_26] * make_float3 (pdfs_6[i_26]) / make_float3 (_S1232 * (1.0f + _S1233 * _S1233));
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
    float3  _S1234 = f_11 * light_3->radiance;
    float3  _S1235 = _S1234 * make_float3 (light_3->density);
    float3  _S1236 = _slang_select(_S1227, _S1235,_S1234);
    return _S1236;
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_3, uint random_state_12, bool refracted_7, uint lobe_4, float pdf_6)
{
    SampleBSDF _S1237;
    (&_S1237)->unit_direction = unit_direction_1;
    (&_S1237)->throughput = throughput_3;
    (&_S1237)->random_state = random_state_12;
    (&_S1237)->refracted = refracted_7;
    (&_S1237)->lobe = lobe_4;
    (&_S1237)->pdf = pdf_6;
    return _S1237;
}

struct ClosurePick_0
{
    BSDFMaterial material_26;
    Facets facets_4;
    float total_4;
};

static __device__ ClosurePick_0 ClosurePick_x24init_0(BSDFMaterial * material_27, Facets * facets_5, float total_5)
{
    ClosurePick_0 _S1238;
    (&_S1238)->material_26 = *material_27;
    (&_S1238)->facets_4 = *facets_5;
    (&_S1238)->total_4 = total_5;
    return _S1238;
}

static __device__ __noinline__ ClosurePick_0 closuresPick_0(float3  in_dir_11, float3  smooth_n_7, uint offset_5, uint count_6, float wavelength_14, float blur_6, uint random_state_13)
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
        float _S1239 = (fkClosureWeight((offset_5), (k_9)));
        float total_7 = total_6 + _S1239;
        uint k_10 = k_9 + 1U;
        k_9 = k_10;
        total_6 = total_7;
    }
    float3  _S1240 = make_float3 (0.0f);
    float3  _S1241 = make_float3 (1.0f);
    Facets _S1242 = Facets_x24init_0(_S1240, _S1240);
    BSDFMaterial _S1243 = Material_x24init_0(_S1240, _S1240, 0.0f, 0.0f, 0.0f, 0.0f, _S1240, _S1241, 1.0f, _S1240, _S1240, 0.5f, 0.0f, 0.0f, _S1240, 0.0f, _S1240, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1241, _S1240);
    Facets _S1244 = _S1242;
    ClosurePick_0 _S1245 = ClosurePick_x24init_0(&_S1243, &_S1244, 0.0f);
    ClosurePick_0 picked_0 = _S1245;
    (&picked_0)->total_4 = total_6;
    bool _S1246 = !(total_6 > 0.0f);
    if(_S1246)
    {
        return picked_0;
    }
    Random _S1247 = draw(random_state_13, 2147483650U);
    float _S1248 = _S1247.value * total_6;
    uint pick_2 = 0U;
    float u_3 = _S1248;
    for(;;)
    {
        uint _S1249 = pick_2 + 1U;
        if(_S1249 < count_6)
        {
        }
        else
        {
            break;
        }
        float _S1250 = (fkClosureWeight((offset_5), (pick_2)));
        bool _S1251 = !(u_3 >= _S1250);
        if(_S1251)
        {
            break;
        }
        float u_4 = u_3 - _S1250;
        pick_2 = _S1249;
        u_3 = u_4;
    }
    BSDFMaterial _S1252 = (fkClosureMaterial((offset_5), (pick_2)));
    BSDFMaterial _S1253 = pathMaterial(_S1252, wavelength_14);
    BSDFMaterial _S1254 = blurred(_S1253, blur_6);
    (&picked_0)->material_26 = _S1254;
    Facets _S1255 = drawFacets(in_dir_11, smooth_n_7, (&picked_0)->material_26, random_state_13);
    (&picked_0)->facets_4 = _S1255;
    return picked_0;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_15, float3  n_i_11, float n_i_dot_v_3, BSDFMaterial material_28, Weights w_14, uint random_state_14)
{
    float2  _S1256 = drawPair(random_state_14, 3U);
    float _S1257 = _S1256.x;
    float _S1258 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1257 * _S1257))))));
    float _S1259 = 6.28318548202514648f * _S1256.y;
    float3  _S1260 = tangentToWorld(make_float3 (_S1258 * (F32_cos((_S1259))), _S1257, _S1258 * (F32_sin((_S1259)))), n_i_11);
    float3  _S1261 = _S1260 + v_15;
    float3  _S1262 = ((((_S1261)) * make_float3(rnorm3df(((_S1261)).x, ((_S1261)).y, ((_S1261)).z))));
    float3  _S1263 = sheenVelvetBSDF(_S1260, v_15, _S1262, n_i_11, material_28, w_14);
    float _S1264 = sheenVelvetPDF(_S1257, n_i_dot_v_3, w_14);
    return SampleBSDF_x24init_0(_S1260, _S1263, random_state_14, false, 4U, _S1264);
}

__device__ __forceinline__ SampleBSDF coatSample(float3  in_dir_12, float3  v_16, float3  coat_h_4, CoatFrame coat_frame_5, Weights w_15, uint random_state_15)
{
    float3  _S1265 = reflect_0(in_dir_12, coat_h_4);
    float3  _S1266 = ((((_S1265)) * make_float3(rnorm3df(((_S1265)).x, ((_S1265)).y, ((_S1265)).z))));
    float3  _S1267 = coatBSDF(w_15);
    float _S1268 = coatPDF(v_16, coat_h_4, coat_frame_5, w_15);
    return SampleBSDF_x24init_0(_S1266, _S1267, random_state_15, false, 5U, _S1268);
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1269 = (F32_sqrt((random_1_0)));
    float _S1270 = 6.28318548202514648f * random_2_0;
    float _S1271 = _S1269 * (F32_cos((_S1270)));
    float _S1272 = _S1269 * (F32_sin((_S1270)));
    float _S1273 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1271 * _S1271 - _S1272 * _S1272))))));
    return make_float3 (_S1271, _S1273, _S1272);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_5, float3  n_i_12, float n_i_dot_v_4, BSDFMaterial material_29, Weights w_16, uint random_state_16)
{
    float2  _S1274 = drawPair(random_state_16, 3U);
    float3  _S1275 = sampleCosWeightedHemisphere(_S1274.x, _S1274.y);
    bool _S1276 = u_5 < (w_16.p_diffuse * w_16.translucent_share);
    float _S1277 = _S1275.y;
    float _S1278 = - _S1277;
    float _S1279 = _slang_select(_S1276, _S1278,_S1277);
    float3  _S1280 = tangentToWorld(make_float3 (_S1275.x, _S1279, _S1275.z), n_i_12);
    float3  _S1281 = diffuseBSDF(_S1280, n_i_12, material_29, w_16);
    float _S1282 = diffusePDF(_S1279, n_i_dot_v_4, material_29, w_16);
    return SampleBSDF_x24init_0(_S1280, _S1281, random_state_16, _S1276, 0U, _S1282);
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_13, ToonProfile profile_3, Weights w_17, uint random_state_17)
{
    float2  _S1283 = drawPair(random_state_17, 3U);
    float _S1284 = _S1283.x * profile_3.norm / 6.28318548202514648f;
    float core_0;
    if(profile_3.glossy)
    {
        float _S1285 = (F32_acos((clamp_0(1.0f - _S1284, -1.0f, 1.0f))));
        core_0 = _S1285;
    }
    else
    {
        float _S1286 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1284)))), (1.0f))))));
        core_0 = _S1286;
    }
    float _S1287 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1288 = core_0 < (profile_3.a);
    float _S1289 = _slang_select(_S1288, core_0,_S1287);
    float t_3 = _S1289;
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
        float _S1290 = toonP(t_3, profile_3.a, profile_3.s);
        float _S1291 = _S1290 * (F32_sin((t_3)));
        float _S1292 = (F32_cos((t_3)));
        float _S1293 = _slang_select(profile_3.glossy, 1.0f,_S1292);
        float _S1294 = _S1291 * _S1293;
        float _S1295 = toonIntegral(t_3, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1296 = (_S1295 - _S1284) / _S1294;
        bool _S1297 = _S1294 > 0.0f;
        float _S1298 = _slang_select(_S1297, _S1296,0.0f);
        float _S1299 = clamp_0(t_3 - _S1298, 0.0f, profile_3.b);
        int k_12 = k_11 + int(1);
        t_3 = _S1299;
        k_11 = k_12;
    }
    float _S1300 = 6.28318548202514648f * _S1283.y;
    float _S1301 = (F32_sin((t_3)));
    float3  _S1302 = tangentToWorld(make_float3 (_S1301 * (F32_cos((_S1300))), (F32_cos((t_3))), _S1301 * (F32_sin((_S1300)))), profile_3.axis);
    float3  _S1303 = toonBSDF(_S1302, n_i_13, profile_3, w_17);
    bool _S1304 = (dot_0(n_i_13, _S1302)) < 0.0f;
    float _S1305 = toonPDF(_S1302, n_i_13, profile_3, w_17);
    return SampleBSDF_x24init_0(_S1302, _S1303, random_state_17, _S1304, 6U, _S1305);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_2, float3  n_i_14, float alpha_7, AnisotropicFrame frame_5, BSDFMaterial material_30, Weights w_18, float pdf_h_2, float eta_i_10, float eta_o_9, uint random_state_18)
{
    float _S1306 = maskingG1(w_18.refracted, n_i_14, -1.0f, alpha_7, frame_5);
    float3  _S1307 = refractBSDF(_S1306, material_30, w_18);
    float _S1308 = refractPDF(dot_0(w_18.refracted, ggx_n_2), pdf_h_2, w_18, eta_i_10, eta_o_9);
    return SampleBSDF_x24init_0(w_18.refracted, _S1307, random_state_18, true, 1U, _S1308);
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_13, float3  ggx_n_3, float3  n_i_15, float alpha_8, AnisotropicFrame frame_6, Weights w_19, float pdf_h_3, uint random_state_19)
{
    float3  _S1309 = reflect_0(in_dir_13, ggx_n_3);
    float3  _S1310 = ((((_S1309)) * make_float3(rnorm3df(((_S1309)).x, ((_S1309)).y, ((_S1309)).z))));
    float _S1311 = maskingG1(_S1310, n_i_15, 1.0f, alpha_8, frame_6);
    float3  _S1312 = reflectBSDF(_S1311, w_19);
    float _S1313 = reflectPDF(pdf_h_3, w_19);
    return SampleBSDF_x24init_0(_S1310, _S1312, random_state_19, false, 2U, _S1313);
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_14, float3  n_12, BSDFMaterial material_31, float eta_i_11, float eta_o_10, Facets facets_6, uint random_init_0, float2  screen_space_0)
{
    float3  _S1314 = negate_0(in_dir_14);
    float _S1315 = dot_0(n_12, _S1314);
    float _S1316 = sign_0(_S1315);
    float3  n_i_16 = n_12 * make_float3 (_S1316);
    float _S1317 = (F32_abs((_S1315)));
    float _S1318 = material_31.roughness;
    float _S1319 = _S1318 * _S1318;
    AnisotropicFrame _S1320 = anisotropicFrame(material_31, n_i_16);
    SheenProfile _S1321 = sheenProfile(_S1314, n_i_16, material_31);
    CoatFrame _S1322 = coatFrame(material_31, n_i_16);
    float3  _S1323 = coatSeries(_S1322, material_31);
    Weights _S1324 = lobeWeights(in_dir_14, _S1314, n_i_16, facets_6.h, facets_6.coat_h, facets_6.h, facets_6.coat_h, _S1320, _S1321, _S1322, _S1323, material_31, eta_i_11, eta_o_10);
    Random _S1325 = draw(random_init_0, 2U);
    bool _S1326 = (_S1325.value) < (_S1324.p_sheen_velvet);
    if(_S1326)
    {
        SampleBSDF _S1327 = sheenVelvetSample(_S1314, n_i_16, _S1317, material_31, _S1324, _S1325.state);
        return _S1327;
    }
    float _S1328 = _S1325.value - _S1324.p_sheen_velvet;
    bool _S1329 = _S1328 < (_S1324.p_coat);
    if(_S1329)
    {
        SampleBSDF _S1330 = coatSample(in_dir_14, _S1314, facets_6.coat_h, _S1322, _S1324, _S1325.state);
        return _S1330;
    }
    float _S1331 = _S1328 - _S1324.p_coat;
    bool _S1332 = _S1331 < (_S1324.p_diffuse);
    if(_S1332)
    {
        SampleBSDF _S1333 = diffuseSample(_S1331, n_i_16, _S1317, material_31, _S1324, _S1325.state);
        return _S1333;
    }
    bool _S1334 = _S1331 < (_S1324.p_diffuse + _S1324.p_toon);
    if(_S1334)
    {
        ToonProfile _S1335 = toonProfile(_S1314, n_i_16, material_31);
        SampleBSDF _S1336 = toonSample(n_i_16, _S1335, _S1324, _S1325.state);
        return _S1336;
    }
    float _S1337 = vndfPDF(_S1314, facets_6.h, n_i_16, _S1317, _S1319, _S1320, _S1324.v_dot_h);
    bool _S1338 = (_S1331 - _S1324.p_toon) < (_S1324.p_diffuse + _S1324.p_refract);
    if(_S1338)
    {
        SampleBSDF _S1339 = refractSample(facets_6.h, n_i_16, _S1319, _S1320, material_31, _S1324, _S1337, eta_i_11, eta_o_10, _S1325.state);
        return _S1339;
    }
    SampleBSDF _S1340 = reflectSample(in_dir_14, facets_6.h, n_i_16, _S1319, _S1320, _S1324, _S1337, _S1325.state);
    return _S1340;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_15, float3  out_dir_3, float3  n_13, float eta_i_12, float eta_o_11)
{
    float3  _S1341 = negate_0(in_dir_15);
    float3  _S1342 = negate_0(make_float3 (eta_i_12) * _S1341 + make_float3 (eta_o_11) * out_dir_3);
    float3  _S1343 = ((((_S1342)) * make_float3(rnorm3df(((_S1342)).x, ((_S1342)).y, ((_S1342)).z))));
    float _S1344 = sign_0(dot_0(n_13, _S1341));
    float _S1345 = sign_0(dot_0(_S1342, n_13 * make_float3 (_S1344)));
    return _S1343 * make_float3 (_S1345);
}

static __device__ __noinline__ float closuresDensity_0(float3  in_dir_16, float3  out_dir_4, float3  n_14, uint offset_6, uint count_7, float wavelength_15, float blur_7, float eta_i_13, float eta_o_12, bool refracted_8, uint random_state_20)
{
    float density_9;
    FixedArray<float3 , 6>  terms_5;
    FixedArray<float, 6>  pdfs_7;
    for(;;)
    {
        float3  _S1346 = make_float3 (0.0f);
        FixedArray<float3 , 6>  _S1347 = { { _S1346, _S1346, _S1346, _S1346, _S1346, _S1346 } };
        terms_5[int(0)] = _S1346;
        terms_5[int(1)] = _S1346;
        terms_5[int(2)] = _S1346;
        terms_5[int(3)] = _S1346;
        terms_5[int(4)] = _S1346;
        terms_5[int(5)] = _S1346;
        FixedArray<float, 6>  _S1348 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S1349 = (fkClosureWeight((offset_6), (k_13)));
            float total_9 = total_8 + _S1349;
            uint k_14 = k_13 + 1U;
            k_13 = k_14;
            total_8 = total_9;
        }
        bool _S1350 = !(total_8 > 0.0f);
        if(_S1350)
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
            BSDFMaterial _S1351 = (fkClosureMaterial((offset_6), (k_13)));
            BSDFMaterial _S1352 = pathMaterial(_S1351, wavelength_15);
            BSDFMaterial _S1353 = blurred(_S1352, blur_7);
            Facets _S1354 = drawFacets(in_dir_16, n_14, _S1353, random_state_20);
            FixedArray<float3 , 6>  throughputs_4;
            FixedArray<float, 6>  lp_2;
            BSDF(in_dir_16, out_dir_4, n_14, _S1353, eta_i_13, eta_o_12, refracted_8, _S1354, &throughputs_4, &lp_2);
            float _S1355 = (fkClosureWeight((offset_6), (k_13)));
            uint _S1356 = droppedLobes(0U, _S1353);
            uint i_28 = 0U;
            density_9 = density_10;
            for(;;)
            {
                if(i_28 < 6U)
                {
                }
                else
                {
                    break;
                }
                bool _S1357 = (lp_2[i_28]) > 0.0f;
                if(_S1357)
                {
                    float3  _S1358 = make_float3 (_S1355) * throughputs_4[i_28] * make_float3 (lp_2[i_28]);
                    bool _S1359 = ((_S1356 >> i_28) & 1U) == 1U;
                    float3  _S1360 = _slang_select(_S1359, _S1346,_S1358);
                    float3  _S1361 = terms_5[i_28] + _S1360;
                    terms_5[i_28] = _S1361;
                    float _S1362 = _S1355 / total_8 * lp_2[i_28];
                    float _S1363 = pdfs_7[i_28] + _S1362;
                    pdfs_7[i_28] = _S1363;
                    float density_11 = density_9 + _S1362;
                    density_9 = density_11;
                }
                else
                {
                }
                uint i_29 = i_28 + 1U;
                i_28 = i_29;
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

__device__ bool suffixWithin(uint counts_7, uint suffix_0, uint limits_1)
{
    uint _S1364 = insertBits_0(suffix_0, 0U, 24U, 5U);
    uint _S1365 = (limits_1 | 545392672U) - (counts_7 & 3749574623U) - _S1364;
    uint _S1366 = extractBits_0(counts_7, 24U, 5U);
    uint _S1367 = extractBits_0(suffix_0, 24U, 5U);
    bool _S1368 = _S1366 == _S1367;
    bool _S1369;
    if(_S1368)
    {
        _S1369 = (_S1365 & 545392672U) == 545392672U;
    }
    else
    {
        _S1369 = false;
    }
    return _S1369;
}

__device__ uint bounceKind(uint lobe_5, bool through_3)
{
    bool _S1370 = lobe_5 == 0U;
    bool _S1371;
    if(_S1370)
    {
        _S1371 = true;
    }
    else
    {
        _S1371 = lobe_5 == 4U;
    }
    if(_S1371)
    {
        _S1371 = true;
    }
    else
    {
        _S1371 = lobe_5 == 6U;
    }
    uint _S1372 = _slang_select(_S1371, 0U,6U);
    bool _S1373 = lobe_5 == 1U;
    if(_S1373)
    {
        _S1371 = true;
    }
    else
    {
        _S1371 = through_3;
    }
    uint _S1374 = _slang_select(_S1371, 12U,_S1372);
    return _S1374;
}

static __device__ bool boundsVolume_0(FKSurface * surface_10)
{
    return surface_10->encloses;
}

static __device__ float distance_3(float3  x_22, float3  y_5)
{
    return length_0(x_22 - y_5);
}

static __device__ Shift walkPaths_0(Domain * first_3, Reservoir * first_r_0, bool replay_1, float scale_3, Selection * sel_2, WaveState_0 * wave_0)
{
    float density_12;
    float spread_1;
    float width_3;
    float min_pdf_3;
    float sky_pdf_2;
    uint counts_8;
    float spread_2;
    float width_4;
    uint b_6;
    float3  _S1375 = make_float3 (0.0f);
    Shift _S1376 = Shift_x24init_0(_S1375, 0.0f);
    uint _S1377 = first_r_0->path;
    uint _S1378 = extractBits_0(first_r_0->path, 0U, 5U);
    uint _S1379 = extractBits_0(_S1377, 5U, 5U);
    uint _S1380 = extractBits_0(_S1377, 10U, 2U);
    uint _S1381 = extractBits_0(_S1377, 12U, 3U);
    uint _S1382 = _S1379 - 1U;
    bool _S1383 = _S1381 == 3U;
    uint _S1384 = _slang_select(_S1383, 1U,0U);
    uint _S1385 = _S1378 + _S1384;
    bool _S1386 = _S1380 == 0U;
    uint _S1387 = _slang_select(_S1386, _S1385,_S1382);
    FKHit _S1388 = (fcptReservoirHit((*first_r_0)));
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
    bool _S1389 = wave_0->resume_0;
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
    bool is_inside_6;
    bool passed_1;
    bool passes_1;
    bool turned_2;
    uint strata_2;
    uint layer_2;
    if(_S1389)
    {
        ray_4 = wave_0->ray_3;
        hit_2 = wave_0->hit_1;
        float _S1390 = wave_0->spread_0;
        float _S1391 = wave_0->width_0;
        uint _S1392 = wave_0->layer_1;
        bool _S1393 = wave_0->passed_0;
        bool _S1394 = wave_0->passes_0;
        scatter_in_1 = wave_0->scatter_in_0;
        weight_3 = wave_0->weight_2;
        glowed_1 = wave_0->glowed_0;
        extinction_in_1 = wave_0->extinction_in_0;
        g_in_1 = wave_0->g_in_0;
        filling_3 = wave_0->filling_0;
        bool _S1395 = wave_0->turned_0;
        float3  _S1396 = wave_0->throughput_1;
        float _S1397 = wave_0->density_5;
        bool _S1398 = wave_0->is_inside_5;
        float _S1399 = wave_0->wavelength_7;
        float3  _S1400 = wave_0->spectral_weight_1;
        nee_vertex_2 = wave_0->nee_vertex_1;
        float _S1401 = wave_0->threshold_0;
        float3  _S1402 = wave_0->reconnection_0;
        prev_2 = wave_0->prev_1;
        float _S1403 = wave_0->sky_pdf_1;
        chain_2 = wave_0->chain_1;
        uint _S1404 = wave_0->strata_1;
        float3  _S1405 = wave_0->chain_throughput_1;
        spectral_weight_2 = _S1400;
        wavelength_16 = _S1399;
        sky_pdf_3 = _S1403;
        spread_3 = _S1390;
        density_13 = _S1397;
        throughput_4 = _S1396;
        is_inside_6 = _S1398;
        chain_throughput_2 = _S1405;
        strata_2 = _S1404;
        width_5 = _S1391;
        layer_2 = _S1392;
        passed_1 = _S1393;
        passes_1 = _S1394;
        turned_2 = _S1395;
        threshold_1 = _S1401;
        reconnection_1 = _S1402;
    }
    else
    {
        float3  _S1406 = first_3->x1 - first_3->x0;
        float3  _S1407 = ((((_S1406)) * make_float3(rnorm3df(((_S1406)).x, ((_S1406)).y, ((_S1406)).z))));
        FKRay _S1408 = Ray_x24init_0(first_3->x1, _S1407);
        ray_4 = _S1408;
        hit_2 = first_3->hit;
        scatter_in_1 = _S1375;
        float3  _S1409 = make_float3 (1.0f);
        weight_3 = _S1409;
        glowed_1 = _S1375;
        extinction_in_1 = _S1375;
        g_in_1 = 0.0f;
        filling_3 = 4294967295U;
        float _S1410 = first_3->spread;
        float _S1411 = first_3->width;
        float width_6 = _S1411 + _S1410 * length_0(_S1406);
        NEEVertex _S1412 = NEEVertex_x24init_0(true, 0.0f, _S1375, _S1375, _S1375);
        nee_vertex_2 = _S1412;
        Vertex _S1413 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
        prev_2 = _S1413;
        Reservoir _S1414 = (Reservoir{});
        chain_2 = _S1414;
        (&chain_2)->seed = first_r_0->seed;
        uint _S1415 = extractBits_0(_S1377, 24U, 8U);
        uint strata_3 = insertBits_0(0U, _S1415, 24U, 8U);
        (&chain_2)->path = strata_3;
        spectral_weight_2 = _S1409;
        wavelength_16 = 0.0f;
        sky_pdf_3 = 0.0f;
        spread_3 = _S1410;
        density_13 = 1.0f;
        throughput_4 = _S1409;
        is_inside_6 = false;
        chain_throughput_2 = _S1375;
        strata_2 = strata_3;
        width_5 = width_6;
        layer_2 = 0U;
        passed_1 = false;
        passes_1 = false;
        turned_2 = false;
        threshold_1 = 0.0f;
        reconnection_1 = _S1375;
    }
    uint _S1416 = (fcptMaxBounces());
    bool _S1417 = !sel_2->sums;
    uint last_b_1;
    if(_S1417)
    {
        uint _S1418 = (U32_min((_S1416), (30U)));
        last_b_1 = _S1418;
    }
    else
    {
        last_b_1 = _S1416;
    }
    float _S1419 = (fcptFilterGlossy());
    float _S1420 = 1.0f / _S1419;
    float _S1421 = (fcptFilterGlossy());
    bool _S1422 = _S1421 > 0.0f;
    float _S1423 = _slang_select(_S1422, _S1420,4.294967296e+09f);
    uint _S1424 = (fcptCaustics());
    bool _S1425 = (_S1424 & 1U) != 0U;
    uint _S1426 = _slang_select(_S1425, 0U,36U);
    bool _S1427 = (_S1424 & 2U) != 0U;
    uint _S1428 = _slang_select(_S1427, 0U,2U);
    uint _S1429 = _S1426 | _S1428;
    uint _S1430 = (fcptBounceLimits());
    uint _S1431 = extractBits_0(_S1430, 24U, 5U);
    bool _S1432 = _S1431 > 0U;
    uint limits_2;
    if(_S1432)
    {
        uint limits_3 = _S1430 - 16777216U;
        limits_2 = limits_3;
    }
    else
    {
        limits_2 = _S1430;
    }
    bool _S1433 = wave_0->resume_0;
    float min_pdf_4;
    bool diffused_1;
    bool layered_1;
    uint counts_9;
    if(_S1433)
    {
        uint _S1434 = wave_0->last_b_0;
        uint _S1435 = wave_0->counts_3;
        bool _S1436 = wave_0->layered_0;
        float _S1437 = wave_0->min_pdf_0;
        bool _S1438 = wave_0->diffused_0;
        diffused_1 = _S1438;
        min_pdf_4 = _S1437;
        counts_9 = _S1435;
        last_b_1 = _S1434;
        layered_1 = _S1436;
    }
    else
    {
        diffused_1 = false;
        min_pdf_4 = 4.294967296e+09f;
        counts_9 = 0U;
        layered_1 = false;
    }
    bool _S1439 = !wave_0->resume_0;
    float3  throughput_5;
    float3  front_n_0;
    float geometry_density_0;
    float density_14;
    bool viewed_1;
    bool collides_0;
    bool _S1440;
    bool _S1441;
    bool _S1442;
    bool _S1443;
    bool _S1444;
    bool scatter_2;
    bool is_inside_7;
    uint camera_b_1;
    uint b_7;
    int _S1445;
    Shift ended_0;
    if(_S1439)
    {
        float3  _S1446 = first_3->x0;
        (&ray_4)->origin = first_3->x0;
        float _S1447 = length_0(first_3->x1 - _S1446);
        (&hit_2)->distance = _S1447;
        FKMedium _S1448 = (fcptCameraMedium(((&ray_4)->unit_direction), ((&hit_2)->distance), (&filling_3)));
        uint _S1449 = filling_3;
        bool _S1450 = (fcptVaryingUsed());
        uint _S1451 = _slang_select(_S1450, _S1449,4294967295U);
        filling_3 = _S1451;
        scatter_in_1 = _S1448.scatter;
        extinction_in_1 = _S1448.extinction;
        g_in_1 = _S1448.g;
        float _S1452 = first_3->width;
        Reservoir _S1453 = chain_2;
        uint _S1454 = filling_3;
        for(;;)
        {
            bool _S1455 = (fcptVaryingUsed());
            if(_S1455)
            {
                viewed_1 = _S1454 != 4294967295U;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                float _S1456 = (fcptMajorant((_S1454)));
                bool _S1457 = _S1456 > 0.0f;
                collides_0 = _S1457;
            }
            else
            {
                bool _S1458 = any_0(scatter_in_1 > make_float3 (0.0f));
                collides_0 = _S1458;
            }
            if(replay_1)
            {
                _S1440 = 4294967295U == _S1387;
            }
            else
            {
                _S1440 = false;
            }
            if(_S1440)
            {
                _S1440 = _S1380 == 1U;
            }
            else
            {
                _S1440 = false;
            }
            if(_S1440)
            {
                _S1440 = collides_0;
            }
            else
            {
                _S1440 = false;
            }
            if(_S1440)
            {
                ended_0 = _S1376;
                width_5 = _S1452;
                throughput_5 = throughput_4;
                camera_b_1 = 4294967295U;
                viewed_1 = true;
                break;
            }
            bool _S1459 = (&prev_2)->rough;
            if(_S1459)
            {
                _S1440 = !collides_0;
            }
            else
            {
                _S1440 = false;
            }
            (&prev_2)->rough = _S1440;
            uint _S1460 = first_r_0->seed;
            uint _S1461 = stream(_S1460, 384U);
            uint tracking_0 = _S1461;
            float3  _S1462 = make_float3 (1.0f);
            weight_3 = _S1462;
            glowed_1 = _S1375;
            camera_b_1 = 4294967295U;
            width_5 = _S1452;
            for(;;)
            {
                if(((&hit_2)->instance_index) != 4294967295U)
                {
                }
                else
                {
                    _S1445 = int(1);
                    break;
                }
                float _S1463 = (&hit_2)->distance;
                if(viewed_1)
                {
                    float3  _S1464 = (&ray_4)->origin;
                    float3  _S1465 = (&ray_4)->unit_direction;
                    float _S1466 = (&hit_2)->distance;
                    bool _S1467 = camera_b_1 == 4294967295U;
                    uint _S1468 = _slang_select(_S1467, 0U,camera_b_1);
                    uint _S1469 = (&prev_2)->lobe;
                    uint _S1470 = _slang_select(_S1467, 3U,_S1469);
                    float _S1471 = (fcptTrackMedium((_S1454), (_S1464), (_S1465), (_S1466), (&tracking_0), (&weight_3), (&glowed_1), (&scatter_in_1), (&extinction_in_1), (&g_in_1), (_S1468), (_S1470), (_S1467)));
                    geometry_density_0 = _S1471;
                }
                else
                {
                    if(collides_0)
                    {
                        uint _S1472 = noiseAddress(_S1460, camera_b_1);
                        Random _S1473 = draw(_S1472, 10U);
                        float _S1474 = 3.0f * _S1473.value;
                        uint _S1475 = (U32_min((uint(_S1474)), (2U)));
                        float _S1476 = - (F32_log((1.0f - (_S1474 - float(_S1475))))) / *_slang_vector_get_element_ptr(&scatter_in_1, _S1475);
                        geometry_density_0 = _S1476;
                    }
                    else
                    {
                        geometry_density_0 = _S1463;
                    }
                }
                bool _S1477 = !(geometry_density_0 < ((&hit_2)->distance));
                if(_S1477)
                {
                    _S1445 = int(1);
                    break;
                }
                fcptScattered((scatter_in_1), (extinction_in_1));
                if(viewed_1)
                {
                    _S1440 = !replay_1;
                }
                else
                {
                    _S1440 = false;
                }
                if(_S1440)
                {
                    _S1441 = (camera_b_1 + 1U) <= last_b_1;
                }
                else
                {
                    _S1441 = false;
                }
                if(_S1441)
                {
                    float3  _S1478 = pathColor(throughput_4 * glowed_1, spectral_weight_2, wavelength_16);
                    float3  _S1479 = _S1478 / make_float3 (density_13);
                    float3  _S1480 = sel_2->glow + _S1479;
                    sel_2->glow = _S1480;
                }
                else
                {
                }
                glowed_1 = _S1375;
                uint b_8 = camera_b_1 + 1U;
                bool _S1481 = b_8 > last_b_1;
                if(_S1481)
                {
                    _S1442 = true;
                }
                else
                {
                    bool _S1482 = withinLimits(counts_9, limits_2);
                    _S1442 = !_S1482;
                }
                if(_S1442)
                {
                    _S1445 = int(0);
                    ended_0 = _S1376;
                    geometry_density_0 = spread_3;
                    density_14 = width_5;
                    throughput_5 = throughput_4;
                    b_7 = b_8;
                    break;
                }
                float3  _S1483 = (&ray_4)->origin + make_float3 (geometry_density_0) * (&ray_4)->unit_direction;
                (&ray_4)->origin = _S1483;
                bool _S1484 = !viewed_1;
                if(_S1484)
                {
                    float3  _S1485 = flightWeight_0(scatter_in_1, extinction_in_1, geometry_density_0, true);
                    float3  _S1486 = throughput_4 * _S1485;
                    throughput_5 = _S1486;
                }
                else
                {
                    bool _S1487 = wavelength_16 > 0.0f;
                    if(_S1487)
                    {
                        float _S1488 = upsample(weight_3, wavelength_16);
                        float3  _S1489 = throughput_4 * make_float3 (_S1488);
                        throughput_5 = _S1489;
                    }
                    else
                    {
                        float3  _S1490 = throughput_4 * weight_3;
                        throughput_5 = _S1490;
                    }
                }
                uint _S1491 = stream(_S1460, b_8 + 320U);
                tracking_0 = _S1491;
                weight_3 = _S1462;
                float width_7 = width_5 + spread_3 * geometry_density_0;
                float _S1492 = spread_3 + 3.14159274101257324f;
                bool _S1493 = !replay_1;
                if(_S1493)
                {
                    _S1443 = true;
                }
                else
                {
                    bool _S1494 = b_8 == _S1387;
                    if(_S1494)
                    {
                        _S1443 = _S1484;
                    }
                    else
                    {
                        _S1443 = false;
                    }
                }
                if(_S1443)
                {
                    float3  _S1495 = (&ray_4)->origin;
                    float3  _S1496 = (&ray_4)->unit_direction;
                    float3  _S1497 = (&ray_4)->unit_direction;
                    uint _S1498 = noiseAddress(_S1460, b_8);
                    float3  _S1499 = extinction_in_1;
                    float3  _S1500 = extinction_in_1;
                    uint2  _S1501 = make_uint2 (_S1454);
                    float3  _S1502 = (&ray_4)->unit_direction;
                    uint _S1503 = arrivalLobe_0(b_8, (&prev_2)->lobe);
                    FKHit _S1504 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                    FKHit _S1505 = _S1504;
                    ShadowContext _S1506 = ShadowContext_x24init_0(_S1499, _S1500, _S1501, _S1502, b_8, _S1503, false, geometry_density_0, width_7, &_S1505, false);
                    ShadowContext _S1507 = _S1506;
                    TreeSample _S1508 = sampleLightTree_0(_S1495, _S1496, _S1497, 0.0f, true, _S1498, &_S1507);
                    float _S1509 = phaseHG_0(g_in_1, dot_0((&ray_4)->unit_direction, _S1508.dir));
                    bool _S1510 = b_8 < last_b_1;
                    if(_S1510)
                    {
                        _S1444 = (_S1508.density) > 0.0f;
                    }
                    else
                    {
                        _S1444 = false;
                    }
                    float _S1511 = _slang_select(_S1444, _S1509,0.0f);
                    float3  _S1512 = throughput_5 * _S1508.radiance;
                    float _S1513 = powerHeuristic(_S1508.density, _S1511);
                    float3  _S1514 = pathColor(_S1512 * make_float3 (_S1509 * _S1513), spectral_weight_2, wavelength_16);
                    front_n_0 = _S1514;
                }
                else
                {
                    front_n_0 = _S1375;
                }
                if(replay_1)
                {
                    _S1444 = b_8 == _S1387;
                }
                else
                {
                    _S1444 = false;
                }
                if(_S1444)
                {
                    bool _S1515 = _S1380 == 2U;
                    if(_S1515)
                    {
                        float _S1516 = resamplingTarget(front_n_0);
                        viewed_1 = _S1516 > 0.0f;
                    }
                    else
                    {
                        viewed_1 = false;
                    }
                    if(viewed_1)
                    {
                        Shift _S1517 = Shift_x24init_0(front_n_0, 1.0f);
                        _S1445 = int(0);
                        ended_0 = _S1517;
                        geometry_density_0 = _S1492;
                        density_14 = width_7;
                        b_7 = b_8;
                        break;
                    }
                    _S1445 = int(0);
                    ended_0 = _S1376;
                    geometry_density_0 = _S1492;
                    density_14 = width_7;
                    b_7 = b_8;
                    break;
                }
                if(replay_1)
                {
                    scatter_2 = b_8 >= last_b_1;
                }
                else
                {
                    scatter_2 = false;
                }
                if(scatter_2)
                {
                    _S1445 = int(0);
                    ended_0 = _S1376;
                    geometry_density_0 = _S1492;
                    density_14 = width_7;
                    b_7 = b_8;
                    break;
                }
                if(_S1493)
                {
                    Reservoir candidate_3 = _S1453;
                    uint _S1518 = extractBits_0(_S1453.path, 24U, 8U);
                    uint _S1519 = insertBits_0(0U, _S1518, 24U, 8U);
                    uint _S1520 = extractBits_0(_S1453.path, 10U, 2U);
                    bool _S1521 = _S1520 == 1U;
                    if(_S1521)
                    {
                        float3  _S1522 = safeDivide(front_n_0, chain_throughput_2);
                        (&candidate_3)->radiance = _S1522;
                        bool _S1523 = blurs(_S1423, min_pdf_4);
                        uint _S1524 = suffixBounces(counts_9, _S1453.bounces, false, _S1523);
                        (&candidate_3)->bounces = _S1524;
                    }
                    else
                    {
                        uint _S1525 = insertBits_0(_S1519, b_8 + 1U, 5U, 5U);
                        uint _S1526 = insertBits_0(_S1525, 2U, 10U, 2U);
                        (&candidate_3)->path = _S1526;
                    }
                    Reservoir _S1527 = withEnd(candidate_3, 0U, b_8, front_n_0, counts_9);
                    offer(sel_2, _S1527, front_n_0 * make_float3 (scale_3) / make_float3 (density_13));
                    float _S1528 = survivalProbability(abs_0(throughput_5), density_13);
                    bool _S1529 = b_8 >= last_b_1;
                    if(_S1529)
                    {
                        is_inside_7 = true;
                    }
                    else
                    {
                        bool _S1530 = _S1528 < 1.0f;
                        if(_S1530)
                        {
                            uint _S1531 = noiseAddress(_S1460, b_8);
                            Random _S1532 = draw(_S1531, 8U);
                            is_inside_7 = _S1528 < (_S1532.value);
                        }
                        else
                        {
                            is_inside_7 = false;
                        }
                    }
                    if(is_inside_7)
                    {
                        _S1445 = int(0);
                        ended_0 = _S1376;
                        geometry_density_0 = _S1492;
                        density_14 = width_7;
                        b_7 = b_8;
                        break;
                    }
                    float _S1533 = density_13 * _S1528;
                    density_13 = _S1533;
                }
                else
                {
                }
                float phase_pdf_0 = 0.0f;
                uint _S1534 = noiseAddress(_S1460, b_8);
                float3  _S1535 = samplePhase_0(g_in_1, (&ray_4)->unit_direction, _S1534, &phase_pdf_0);
                (&ray_4)->unit_direction = _S1535;
                uint _S1536 = taken(counts_9, 18U);
                float _S1537 = (F32_min((min_pdf_4), (phase_pdf_0)));
                NEEVertex _S1538 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_4)->origin, _S1375, (&ray_4)->origin);
                nee_vertex_2 = _S1538;
                Vertex _S1539 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_6);
                prev_2 = _S1539;
                float _S1540 = (&prev_2)->pdf;
                FKRay _S1541 = ray_4;
                FKHit _S1542 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1543 = (fcptTraverseInstanceBVH((_S1541), (true), (4.294967296e+09f), (false), (_S1542), (false)));
                hit_2 = _S1543;
                camera_b_1 = b_8;
                throughput_4 = throughput_5;
                counts_9 = _S1536;
                spread_3 = _S1492;
                width_5 = width_7;
                min_pdf_4 = _S1537;
                diffused_1 = false;
                sky_pdf_3 = _S1540;
            }
            if(_S1445 != int(1))
            {
                spread_3 = geometry_density_0;
                width_5 = density_14;
                camera_b_1 = b_7;
                viewed_1 = true;
                break;
            }
            ended_0 = _S1376;
            throughput_5 = throughput_4;
            viewed_1 = false;
            break;
        }
        if(viewed_1)
        {
            return ended_0;
        }
        bool _S1544 = camera_b_1 == 4294967295U;
        bool _S1545 = ((&hit_2)->instance_index) == 4294967295U;
        if(_S1545)
        {
            bool _S1546 = blurs(_S1423, min_pdf_4);
            Reservoir _S1547 = chain_2;
            FKRay _S1548 = ray_4;
            Vertex _S1549 = prev_2;
            NEEVertex _S1550 = nee_vertex_2;
            Shift _S1551 = escape_0(first_r_0, replay_1, _S1387, _S1380, _S1378, _S1381, scale_3, strata_2, &_S1547, chain_throughput_2, camera_b_1, &_S1548, throughput_5, density_13, &_S1549, &_S1550, sky_pdf_3, spectral_weight_2, wavelength_16, counts_9, _S1546, sel_2);
            return _S1551;
        }
        FKHit _S1552 = hit_2;
        uint _S1553 = filling_3;
        float3  _S1554 = scatter_in_1;
        float3  _S1555 = extinction_in_1;
        float3  _S1556 = weight_3;
        float3  _S1557 = glowed_1;
        float3  _S1558 = (&ray_4)->origin + make_float3 (_S1552.distance) * (&ray_4)->unit_direction;
        (&ray_4)->origin = _S1558;
        bool _S1559 = (fcptVaryingUsed());
        if(_S1559)
        {
            viewed_1 = _S1553 != 4294967295U;
        }
        else
        {
            viewed_1 = false;
        }
        if(viewed_1)
        {
            bool _S1560 = !replay_1;
            if(_S1560)
            {
                float3  _S1561 = pathColor(throughput_5 * _S1557, spectral_weight_2, wavelength_16);
                float3  _S1562 = _S1561 / make_float3 (density_13);
                float3  _S1563 = sel_2->glow + _S1562;
                sel_2->glow = _S1563;
            }
            else
            {
            }
            float3  _S1564 = throughput_5 * _S1556;
            throughput_5 = _S1564;
        }
        else
        {
            bool _S1565 = any_0(_S1555 > _S1375);
            if(_S1565)
            {
                float3  _S1566 = flightWeight_0(_S1554, _S1555, _S1552.distance, false);
                float3  _S1567 = throughput_5 * _S1566;
                throughput_5 = _S1567;
            }
            else
            {
            }
        }
        float width_8 = width_5 + spread_3 * _S1552.distance;
        viewed_1 = _S1544;
        width_5 = width_8;
    }
    else
    {
        camera_b_1 = 4294967295U;
        viewed_1 = true;
        throughput_5 = throughput_4;
    }
    float2  _S1568 = first_3->raster;
    bool _S1569 = wave_0->resume_0;
    float2  raster_1;
    if(_S1569)
    {
        bool _S1570 = wave_0->viewed_0;
        uint _S1571 = wave_0->camera_b_0;
        float2  _S1572 = wave_0->raster_0;
        camera_b_1 = _S1571;
        viewed_1 = _S1570;
        raster_1 = _S1572;
    }
    else
    {
        raster_1 = _S1568;
    }
    uint _S1573 = camera_b_1 + 1U;
    uint _S1574 = wave_0->b_4;
    bool _S1575 = wave_0->resume_0;
    uint _S1576 = _slang_select(_S1575, _S1574,_S1573);
    b_7 = _S1576;
    for(;;)
    {
        bool _S1577 = b_7 >= (wave_0->stop_1);
        if(_S1577)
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
            wave_0->last_b_0 = last_b_1;
            wave_0->counts_3 = counts_9;
            wave_0->layered_0 = layered_1;
            wave_0->min_pdf_0 = min_pdf_4;
            wave_0->diffused_0 = diffused_1;
            wave_0->suspended_0 = true;
            return _S1376;
        }
        float2  _S1578 = make_float2 (-1.0f);
        bool _S1579 = (fcptLampsUsed());
        if(_S1579)
        {
            collides_0 = ((&hit_2)->is_point_light) == 1U;
        }
        else
        {
            collides_0 = false;
        }
        if(replay_1)
        {
            _S1440 = b_7 == _S1378;
        }
        else
        {
            _S1440 = false;
        }
        if(_S1440)
        {
            bool _S1580 = _S1381 == 1U;
            if(_S1580)
            {
                _S1441 = true;
            }
            else
            {
                _S1441 = _S1381 == 2U;
            }
            uint _S1581 = _slang_select(_S1441, 1U,0U);
            _S1441 = _S1378 > (last_b_1 + _S1581);
        }
        else
        {
            _S1441 = false;
        }
        if(_S1441)
        {
            return _S1376;
        }
        if(replay_1)
        {
            _S1442 = _S1380 == 1U;
        }
        else
        {
            _S1442 = false;
        }
        if(_S1442)
        {
            _S1443 = b_7 == _S1379;
        }
        else
        {
            _S1443 = false;
        }
        if(_S1443)
        {
            bool _S1582 = ((&hit_2)->instance_index) != (_S1388.instance_index);
            if(_S1582)
            {
                _S1444 = true;
            }
            else
            {
                _S1444 = ((&hit_2)->triangle_index) != (_S1388.triangle_index);
            }
        }
        else
        {
            _S1444 = false;
        }
        if(_S1444)
        {
            return _S1376;
        }
        float3  _S1583 = make_float3 (1.0f);
        FKMedium _S1584 = Medium_x24init_0(_S1375, _S1375, 0.0f);
        BSDFMaterial _S1585 = Material_x24init_0(_S1375, _S1375, 0.0f, 0.0f, 0.0f, 0.0f, _S1375, _S1583, 1.0f, _S1375, _S1375, 0.5f, 0.0f, 0.0f, _S1375, 0.0f, _S1375, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1583, _S1375);
        FKMedium _S1586 = _S1584;
        FKSurface _S1587 = Surface_x24init_0(_S1375, _S1375, 0.0f, &_S1585, false, 0U, 1.0f, false, &_S1586, 4294967295U, _S1375, 0U, 0U);
        FKSurface surface_11 = _S1587;
        bool _S1588 = !collides_0;
        if(_S1588)
        {
            uint _S1589 = first_r_0->seed;
            uint _S1590 = noiseAddress(first_r_0->seed, b_7);
            uint _S1591 = arrivalLobe_0(b_7, (&prev_2)->lobe);
            FKSurface _S1592 = (fcptSurfaceAtPath((hit_2), ((&ray_4)->origin), (_S1590), (width_5), (layer_2), (b_7), (_S1591), ((&ray_4)->unit_direction), (raster_1)));
            surface_11 = _S1592;
            float3  _S1593 = (&(&surface_11)->material)->emissive;
            float3  _S1594 = _slang_select(passed_1, _S1375,_S1593);
            (&(&surface_11)->material)->emissive = _S1594;
            uint _S1595 = noiseAddress(_S1589, b_7);
            Random _S1596 = draw(_S1595, 9U);
            FKSurface _S1597 = surface_11;
            FKSurface _S1598 = uncovered_0(&_S1597, _S1596.value);
            surface_11 = _S1598;
            float3  _S1599 = (&surface_11)->smooth_n;
            float _S1600 = facingSign((&(&surface_11)->material)->transmission, (&surface_11)->geometry_n, (&ray_4)->unit_direction);
            bool _S1601 = _S1600 < 0.0f;
            bool _S1602 = ((&(&surface_11)->material)->transmission) > 0.0f;
            if(_S1602)
            {
                bool _S1603 = arrivesBehind_0((&ray_4)->unit_direction, (&surface_11)->geometry_n);
                scatter_2 = _S1603;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1604 = surface_11;
            FKSurface _S1605 = facingRay_0(&_S1604, (&ray_4)->unit_direction);
            surface_11 = _S1605;
            if(passed_1)
            {
                bool _S1606 = arrivesBehind_0((&ray_4)->unit_direction, (&surface_11)->geometry_n);
                is_inside_7 = _S1606;
            }
            else
            {
                is_inside_7 = scatter_2;
            }
            if(is_inside_7)
            {
                float _S1607 = (&hit_2)->distance;
                float3  _S1608 = (&(&surface_11)->material)->absorption;
                float _S1609 = upsample((&(&surface_11)->material)->absorption, wavelength_16);
                float3  _S1610 = make_float3 (_S1609);
                bool _S1611 = wavelength_16 > 0.0f;
                float3  _S1612 = _slang_select(_S1611, _S1610,_S1608);
                float3  _S1613 = beerLambert(_S1607, _S1612);
                float3  _S1614 = throughput_5 * _S1613;
                throughput_4 = _S1614;
            }
            else
            {
                throughput_4 = throughput_5;
            }
            bool _S1615 = !(&surface_11)->skip;
            float geometry_density_1 = (F32_abs((dot_0((&surface_11)->geometry_n, (&ray_4)->unit_direction)))) / ((&hit_2)->distance * (&hit_2)->distance);
            bool _S1616 = b_7 == _S1573;
            if(_S1616)
            {
                float _S1617 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1617;
            }
            else
            {
                geometry_density_0 = threshold_1;
            }
            float _S1618 = geometry_density_0;
            scatter_2 = _S1615;
            geometry_density_0 = geometry_density_1;
            threshold_1 = _S1618;
            front_n_0 = _S1599;
            turned_2 = _S1601;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            throughput_4 = throughput_5;
            front_n_0 = _S1375;
            is_inside_7 = is_inside_6;
        }
        bool _S1619;
        if(scatter_2)
        {
            _S1619 = (&prev_2)->rough;
        }
        else
        {
            _S1619 = false;
        }
        bool _S1620;
        if(_S1619)
        {
            _S1620 = ((&prev_2)->pdf * geometry_density_0 * threshold_1) <= 1.0f;
        }
        else
        {
            _S1620 = false;
        }
        bool _S1621;
        if(_S1620)
        {
            _S1621 = !layered_1;
        }
        else
        {
            _S1621 = false;
        }
        float _S1622 = dot_0((&surface_11)->smooth_n, - (&ray_4)->unit_direction);
        bool _S1623 = (fcptDispersionUsed());
        bool _S1624;
        if(_S1623)
        {
            _S1624 = wavelength_16 == 0.0f;
        }
        else
        {
            _S1624 = false;
        }
        bool _S1625;
        if(_S1624)
        {
            _S1625 = scatter_2;
        }
        else
        {
            _S1625 = false;
        }
        bool _S1626;
        if(_S1625)
        {
            bool _S1627 = dispersive((&surface_11)->material);
            _S1626 = _S1627;
        }
        else
        {
            _S1626 = false;
        }
        float3  throughput_6;
        if(_S1626)
        {
            uint _S1628 = stream(first_r_0->seed, 512U);
            Random _S1629 = pcg(_S1628);
            uint _S1630 = extractBits_0(_S1377, 25U, 7U);
            float _S1631 = (float(_S1630) + _S1629.value) / 128.0f;
            uint _S1632 = extractBits_0(_S1377, 24U, 1U);
            bool _S1633 = _S1632 == 1U;
            float _S1634 = _slang_select(_S1633, _S1631,_S1629.value);
            float2  _S1635 = sampleWavelength(_S1634);
            float wavelength_17 = _S1635.x;
            float3  _S1636 = wavelengthWeights(wavelength_17);
            float3  _S1637 = _S1636 / make_float3 (_S1635.y);
            float _S1638 = upsample(throughput_4, wavelength_17);
            float3  _S1639 = make_float3 (_S1638);
            float _S1640 = upsample(scatter_in_1, wavelength_17);
            float3  _S1641 = make_float3 (_S1640);
            scatter_in_1 = _S1641;
            float _S1642 = upsample(extinction_in_1, wavelength_17);
            float3  _S1643 = make_float3 (_S1642);
            extinction_in_1 = _S1643;
            wavelength_16 = wavelength_17;
            throughput_6 = _S1639;
            spectral_weight_2 = _S1637;
        }
        else
        {
            throughput_6 = throughput_4;
        }
        float _S1644 = blurOf(_S1423, min_pdf_4);
        BSDFMaterial _S1645 = blurred((&surface_11)->material, _S1644);
        (&surface_11)->material = _S1645;
        uint _S1646 = _slang_select(diffused_1, _S1429,0U);
        BSDFMaterial material_32 = pathMaterial((&surface_11)->material, wavelength_16);
        bool _S1647 = (fcptHairUsed());
        bool _S1648;
        if(_S1647)
        {
            _S1648 = (dot_0((&surface_11)->hair, (&surface_11)->hair)) > 0.0f;
        }
        else
        {
            _S1648 = false;
        }
        bool _S1649;
        if(_S1648)
        {
            _S1649 = true;
        }
        else
        {
            BSDFMaterial _S1650 = material_32;
            bool _S1651 = isTranslucent_0(&_S1650);
            _S1649 = _S1651;
        }
        bool _S1652;
        if(_S1649)
        {
            _S1652 = true;
        }
        else
        {
            bool _S1653 = (material_32.transmission) > 0.0f;
            if(_S1653)
            {
                uint _S1654 = (fcptLayers((hit_2)));
                _S1652 = _S1654 == 1U;
            }
            else
            {
                _S1652 = false;
            }
        }
        float2  _S1655 = wavelengthEta(material_32, _S1622, wavelength_16);
        Facets facets_7;
        if(_S1648)
        {
            Facets _S1656 = Facets_x24init_0(_S1375, _S1375);
            facets_7 = _S1656;
        }
        else
        {
            Facets _S1657 = drawFacets((&ray_4)->unit_direction, (&surface_11)->smooth_n, material_32, (&surface_11)->random_state);
            facets_7 = _S1657;
        }
        bool _S1658 = ((&surface_11)->closure_count) >= 2U;
        bool _S1659 = b_7 <= last_b_1;
        bool _S1660;
        if(_S1659)
        {
            bool _S1661 = withinLimits(counts_9, limits_2);
            _S1660 = _S1661;
        }
        else
        {
            _S1660 = false;
        }
        bool _S1662 = !_S1660;
        bool _S1663;
        if(_S1662)
        {
            _S1663 = b_7 < 30U;
        }
        else
        {
            _S1663 = false;
        }
        bool _S1664;
        if(_S1663)
        {
            uint _S1665 = extractBits_0(counts_9, 24U, 5U);
            uint _S1666 = extractBits_0(limits_2, 24U, 5U);
            _S1664 = _S1665 <= _S1666;
        }
        else
        {
            _S1664 = false;
        }
        bool nee_1;
        if(scatter_2)
        {
            nee_1 = _S1660;
        }
        else
        {
            nee_1 = false;
        }
        bool _S1667;
        if(nee_1)
        {
            _S1667 = _S1658;
        }
        else
        {
            _S1667 = false;
        }
        bool nee_2;
        if(_S1667)
        {
            bool _S1668 = closuresNEE((&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_16, _S1644, _S1622, _S1655.x, _S1655.y);
            nee_2 = _S1668;
        }
        else
        {
            if(nee_1)
            {
                bool _S1669 = neeDecision(material_32, _S1622, _S1655.x, _S1655.y);
                nee_2 = _S1669;
            }
            else
            {
                nee_2 = nee_1;
            }
        }
        bool _S1670;
        if(passed_1)
        {
            _S1670 = true;
        }
        else
        {
            _S1670 = layer_2 != 0U;
        }
        bool nee_3;
        if(_S1670)
        {
            nee_3 = false;
        }
        else
        {
            nee_3 = nee_2;
        }
        float3  _S1671 = emitted_0(material_32.emissive, (&ray_4)->unit_direction, front_n_0);
        float3  emission_0;
        if(collides_0)
        {
            uint _S1672 = arrivalLobe_0(b_7, (&prev_2)->lobe);
            float3  _S1673 = (fcptCalculatePointLightContrib(((&hit_2)->instance_index), ((&ray_4)->unit_direction), (b_7), (_S1672), ((&hit_2)->distance)));
            emission_0 = _S1673;
        }
        else
        {
            emission_0 = _S1671;
        }
        bool _S1674 = !replay_1;
        bool _S1675;
        if(_S1674)
        {
            _S1675 = true;
        }
        else
        {
            _S1675 = b_7 >= _S1387;
        }
        bool _S1676;
        if(_S1675)
        {
            float _S1677 = rgb_to_greyscale(emission_0);
            _S1676 = _S1677 > 0.0f;
        }
        else
        {
            _S1676 = false;
        }
        float3  emission_1;
        if(_S1676)
        {
            NEEVertex _S1678 = nee_vertex_2;
            FKHit _S1679 = hit_2;
            float _S1680 = emissionWeight_0(&_S1678, &_S1679, (&ray_4)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1680);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1681;
        if(replay_1)
        {
            _S1681 = _S1380 == 1U;
        }
        else
        {
            _S1681 = false;
        }
        bool _S1682;
        if(_S1681)
        {
            _S1682 = b_7 > _S1379;
        }
        else
        {
            _S1682 = false;
        }
        bool _S1683;
        if(_S1682)
        {
            _S1683 = b_7 == _S1378;
        }
        else
        {
            _S1683 = false;
        }
        bool _S1684;
        if(_S1683)
        {
            bool _S1685 = _S1381 == 1U;
            if(_S1685)
            {
                _S1684 = true;
            }
            else
            {
                _S1684 = _S1381 == 2U;
            }
        }
        else
        {
            _S1684 = false;
        }
        if(_S1684)
        {
            bool _S1686 = collides_0 != (_S1381 == 2U);
            if(_S1686)
            {
                return _S1376;
            }
            float3  _S1687 = pathColor(throughput_6 * emission_1, spectral_weight_2, wavelength_16);
            return Shift_x24init_0(_S1687 / make_float3 (first_r_0->jac), density_13 / first_r_0->jac);
        }
        uint _S1688 = extractBits_0((&chain_2)->path, 10U, 2U);
        bool _S1689 = _S1688 == 1U;
        Reservoir here_0 = chain_2;
        uint _S1690 = insertBits_0(strata_2, b_7, 5U, 5U);
        uint _S1691 = insertBits_0(_S1690, 1U, 10U, 2U);
        uint _S1692 = insertBits_0(_S1691, (&prev_2)->lobe, 15U, 3U);
        bool _S1693 = (&prev_2)->inside;
        uint _S1694 = _slang_select(_S1693, 1U,0U);
        uint _S1695 = insertBits_0(_S1692, _S1694, 22U, 1U);
        (&here_0)->path = _S1695;
        uint _S1696 = (&here_0)->path;
        bool _S1697 = wavelength_16 > 0.0f;
        uint _S1698 = _slang_select(_S1697, 1U,0U);
        uint _S1699 = insertBits_0(_S1696, _S1698, 23U, 1U);
        (&here_0)->path = _S1699;
        float _S1700 = (&prev_2)->pdf * geometry_density_0;
        (&here_0)->jac = _S1700;
        fcptWithReservoirHit((&here_0), (&hit_2));
        bool _S1701;
        if(replay_1)
        {
            _S1701 = _S1380 == 1U;
        }
        else
        {
            _S1701 = false;
        }
        bool _S1702;
        if(_S1701)
        {
            _S1702 = b_7 == _S1379;
        }
        else
        {
            _S1702 = false;
        }
        bool _S1703 = b_7 == _S1387;
        bool _S1704;
        if(_S1703)
        {
            bool _S1705 = !scatter_2;
            if(_S1705)
            {
                _S1704 = true;
            }
            else
            {
                bool _S1706 = _S1380 != 1U;
                if(_S1706)
                {
                    _S1704 = _S1380 != 3U;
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
        bool _S1707;
        if(_S1704)
        {
            _S1707 = _S1380 == 2U;
        }
        else
        {
            _S1707 = false;
        }
        bool _S1708;
        if(_S1707)
        {
            _S1708 = !_S1621;
        }
        else
        {
            _S1708 = false;
        }
        bool _S1709;
        if(_S1708)
        {
            _S1709 = _S1381 != 4U;
        }
        else
        {
            _S1709 = false;
        }
        bool _S1710 = _S1379 == _S1378;
        bool _S1711;
        if(_S1710)
        {
            _S1711 = _S1381 == 0U;
        }
        else
        {
            _S1711 = false;
        }
        bool _S1712;
        if(_S1711)
        {
            _S1712 = ((&hit_2)->instance_index) == (_S1388.instance_index);
        }
        else
        {
            _S1712 = false;
        }
        bool _S1713;
        if(_S1712)
        {
            _S1713 = ((&hit_2)->triangle_index) == (_S1388.triangle_index);
        }
        else
        {
            _S1713 = false;
        }
        bool _S1714;
        if(_S1713)
        {
            _S1714 = _S1621;
        }
        else
        {
            _S1714 = false;
        }
        bool _S1715 = _slang_select(_S1702, _S1714,_S1709);
        bool _S1716;
        if(nee_3)
        {
            _S1716 = _slang_select(replay_1, _S1715,scatter_2);
        }
        else
        {
            _S1716 = false;
        }
        TreeSample _S1717 = TreeSample_x24init_0(_S1375, _S1375, 0.0f, 0U);
        uint2  _S1718 = make_uint2 (0U);
        float2  _S1719 = make_float2 (0.0f);
        FKHit _S1720 = Hit_x24init_0(_S1719, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1721 = _S1720;
        ShadowContext _S1722 = ShadowContext_x24init_0(_S1375, _S1375, _S1718, _S1375, 0U, 0U, false, 0.0f, 0.0f, &_S1721, false);
        bool _S1723;
        if(nee_3)
        {
            _S1723 = _S1675;
        }
        else
        {
            _S1723 = false;
        }
        ShadowContext context_5;
        if(_S1723)
        {
            uint _S1724 = arrivalLobe_0(b_7, (&prev_2)->lobe);
            FKMedium _S1725 = (fcptOutsideMedium((hit_2)));
            FKSurface _S1726 = surface_11;
            FKHit _S1727 = hit_2;
            FKMedium _S1728 = _S1725;
            ShadowContext _S1729 = shadowContext_0(&_S1726, turned_2, extinction_in_1, filling_3, (&ray_4)->unit_direction, b_7, _S1724, (&hit_2)->distance, width_5, &_S1727, _S1648, &_S1728);
            context_5 = _S1729;
        }
        else
        {
            context_5 = _S1722;
        }
        float3  lit_0;
        TreeSample light_4;
        if(_S1716)
        {
            float3  light_n_0 = (&surface_11)->smooth_n;
            float3  _S1730 = _slang_select(_S1648, _S1375,light_n_0);
            uint _S1731 = noiseAddress(first_r_0->seed, b_7);
            ShadowContext _S1732 = context_5;
            TreeSample _S1733 = sampleLightTree_0((&ray_4)->origin, _S1730, (&surface_11)->geometry_n, (&surface_11)->geometry_offset, _S1652, _S1731, &_S1732);
            bool _S1734 = any_0((_S1733.radiance) != _S1375);
            if(_S1734)
            {
                bool _S1735 = b_7 < last_b_1;
                if(_S1648)
                {
                    FKSurface _S1736 = surface_11;
                    TreeSample _S1737 = _S1733;
                    float3  _S1738 = hairLight_0(&_S1736, (&ray_4)->unit_direction, &_S1737, _S1735);
                    lit_0 = _S1738;
                }
                else
                {
                    if(_S1658)
                    {
                        TreeSample _S1739 = _S1733;
                        FKSurface _S1740 = surface_11;
                        float3  _S1741 = closuresLight_0((&ray_4)->unit_direction, &_S1739, &_S1740, wavelength_16, _S1644, _S1646, _S1655, _S1735);
                        lit_0 = _S1741;
                    }
                    else
                    {
                        float _S1742 = _S1655.x;
                        float _S1743 = _S1655.y;
                        TreeSample _S1744 = _S1733;
                        BSDFMaterial _S1745 = material_32;
                        Facets _S1746 = facets_7;
                        float3  _S1747 = lightBSDF_0((&ray_4)->unit_direction, &_S1744, (&surface_11)->smooth_n, (&surface_11)->geometry_n, &_S1745, _S1742, _S1743, _S1735, &_S1746, _S1646);
                        lit_0 = _S1747;
                    }
                }
            }
            else
            {
                lit_0 = _S1375;
            }
            light_4 = _S1733;
        }
        else
        {
            light_4 = _S1717;
            lit_0 = _S1375;
        }
        float3  throughput_7;
        bool _S1748;
        bool viewed_2;
        bool _S1749;
        bool refracted_9;
        bool _S1750;
        if(_S1702)
        {
            bool _S1751 = !_S1621;
            if(_S1751)
            {
                return _S1376;
            }
            uint _S1752 = extractBits_0(_S1377, 23U, 1U);
            bool _S1753 = _S1697 != (_S1752 == 1U);
            if(_S1753)
            {
                return _S1376;
            }
            float3  throughput_8 = throughput_6 * make_float3 (geometry_density_0);
            float density_15 = density_13 * geometry_density_0;
            if(_S1710)
            {
                _S1748 = _S1381 == 1U;
            }
            else
            {
                _S1748 = false;
            }
            if(_S1748)
            {
                float3  _S1754 = pathColor(throughput_8 * emission_1, spectral_weight_2, wavelength_16);
                return Shift_x24init_0(_S1754 / make_float3 (first_r_0->jac), density_15 / first_r_0->jac);
            }
            if(_S1710)
            {
                viewed_2 = _S1381 == 0U;
            }
            else
            {
                viewed_2 = false;
            }
            if(viewed_2)
            {
                bool _S1755 = !nee_3;
                if(_S1755)
                {
                    is_inside_6 = true;
                }
                else
                {
                    float _S1756 = rgb_to_greyscale(light_4.radiance);
                    is_inside_6 = !(_S1756 > 0.0f);
                }
                if(is_inside_6)
                {
                    return _S1376;
                }
                float3  _S1757 = pathColor(throughput_8 * lit_0, spectral_weight_2, wavelength_16);
                return Shift_x24init_0(_S1757 / make_float3 (first_r_0->jac), density_15 / first_r_0->jac);
            }
            if(_S1710)
            {
                _S1749 = _S1381 == 4U;
            }
            else
            {
                _S1749 = false;
            }
            if(_S1749)
            {
                bool _S1758 = !nee_3;
                if(_S1758)
                {
                    return _S1376;
                }
                if(_S1648)
                {
                    Facets _S1759 = drawFacets((&ray_4)->unit_direction, (&surface_11)->smooth_n, material_32, (&surface_11)->random_state);
                    facets_7 = _S1759;
                }
                if(_S1658)
                {
                    float _S1760 = _S1655.x;
                    float _S1761 = _S1655.y;
                    float _S1762 = environmentPdf_0(first_r_0->dir);
                    float3  _S1763 = closuresSky_0((&ray_4)->unit_direction, first_r_0->dir, (&surface_11)->smooth_n, (&surface_11)->geometry_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_16, _S1644, _S1646, _S1760, _S1761, is_inside_7, (&surface_11)->random_state, _S1762, b_7 < last_b_1, b_7 + 1U);
                    float3  _S1764 = pathColor(throughput_8 * (_S1763 * first_r_0->radiance), spectral_weight_2, wavelength_16);
                    return Shift_x24init_0(_S1764 / make_float3 (first_r_0->jac), density_15 / first_r_0->jac);
                }
                bool _S1765 = (fcptWorldReadsPath());
                if(_S1765)
                {
                    float3  _S1766 = first_r_0->dir;
                    float _S1767 = environmentPdf_0(first_r_0->dir);
                    bool _S1768 = b_7 < last_b_1;
                    FKSurface _S1769 = surface_11;
                    BSDFMaterial _S1770 = material_32;
                    Facets _S1771 = facets_7;
                    FixedArray<float3 , 6>  terms_6;
                    FixedArray<float, 6>  pdfs_8;
                    float3  _S1772 = skyLobes_0((&ray_4)->unit_direction, _S1766, &_S1769, &_S1770, _S1655, is_inside_7, &_S1771, _S1767, _S1646, _S1768, &terms_6, &pdfs_8);
                    uint _S1773 = b_7 + 1U;
                    FixedArray<float3 , 6>  _S1774 = terms_6;
                    FixedArray<float, 6>  _S1775 = pdfs_8;
                    float3  _S1776 = skyColor_0(_S1766, &_S1774, &_S1775, _S1773);
                    float3  _S1777 = pathColor(throughput_8 * (_S1776 * first_r_0->radiance), spectral_weight_2, wavelength_16);
                    return Shift_x24init_0(_S1777 / make_float3 (first_r_0->jac), density_15 / first_r_0->jac);
                }
                float _S1778 = environmentPdf_0(first_r_0->dir);
                bool _S1779 = b_7 < last_b_1;
                FKSurface _S1780 = surface_11;
                BSDFMaterial _S1781 = material_32;
                Facets _S1782 = facets_7;
                FixedArray<float3 , 6>  terms_7;
                FixedArray<float, 6>  pdfs_9;
                float3  _S1783 = skyLobes_0((&ray_4)->unit_direction, first_r_0->dir, &_S1780, &_S1781, _S1655, is_inside_7, &_S1782, _S1778, _S1646, _S1779, &terms_7, &pdfs_9);
                float3  _S1784 = pathColor(throughput_8 * _S1783 * first_r_0->radiance, spectral_weight_2, wavelength_16);
                return Shift_x24init_0(_S1784 / make_float3 (first_r_0->jac), density_15 / first_r_0->jac);
            }
            uint _S1785 = extractBits_0(_S1377, 21U, 1U);
            bool _S1786 = nee_3 != (_S1785 == 1U);
            if(_S1786)
            {
                return _S1376;
            }
            throughput_7 = throughput_8;
            density_14 = density_15;
        }
        else
        {
            if(replay_1)
            {
                _S1748 = _S1703;
            }
            else
            {
                _S1748 = false;
            }
            if(_S1748)
            {
                bool _S1787 = !scatter_2;
                if(_S1787)
                {
                    viewed_2 = true;
                }
                else
                {
                    bool _S1788 = _S1380 != 1U;
                    if(_S1788)
                    {
                        viewed_2 = _S1380 != 3U;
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
                bool _S1789 = _S1380 == 2U;
                if(_S1789)
                {
                    is_inside_6 = nee_3;
                }
                else
                {
                    is_inside_6 = false;
                }
                if(is_inside_6)
                {
                    is_inside_6 = !_S1621;
                }
                else
                {
                    is_inside_6 = false;
                }
                if(is_inside_6)
                {
                    is_inside_6 = _S1381 == 4U;
                }
                else
                {
                    is_inside_6 = false;
                }
                if(is_inside_6)
                {
                    if(_S1648)
                    {
                        return _S1376;
                    }
                    uint _S1790 = noiseAddress(first_r_0->seed, b_7);
                    bool _S1791 = b_7 < last_b_1;
                    FKRay _S1792 = ray_4;
                    FKSurface _S1793 = surface_11;
                    Facets _S1794 = facets_7;
                    ShadowContext _S1795 = context_5;
                    SkySample _S1796 = sampleSky_0(&_S1792, &_S1793, wavelength_16, _S1644, _S1646, _S1655, is_inside_7, _S1790, &_S1794, _S1791, &_S1795);
                    float3  _S1797 = pathColor(throughput_6 * _S1796.color, spectral_weight_2, wavelength_16);
                    return Shift_x24init_0(_S1797, 1.0f);
                }
                if(_S1789)
                {
                    is_inside_6 = nee_3;
                }
                else
                {
                    is_inside_6 = false;
                }
                if(is_inside_6)
                {
                    is_inside_6 = !_S1621;
                }
                else
                {
                    is_inside_6 = false;
                }
                if(is_inside_6)
                {
                    float _S1798 = rgb_to_greyscale(light_4.radiance);
                    bool _S1799 = !(_S1798 > 0.0f);
                    if(_S1799)
                    {
                        return _S1376;
                    }
                    float3  _S1800 = pathColor(throughput_6 * lit_0, spectral_weight_2, wavelength_16);
                    return Shift_x24init_0(_S1800, 1.0f);
                }
                if(_S1386)
                {
                    is_inside_6 = _S1381 == 2U;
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
                    float3  _S1801 = pathColor(throughput_6 * emission_1, spectral_weight_2, wavelength_16);
                    return Shift_x24init_0(_S1801, 1.0f);
                }
                if(_S1386)
                {
                    is_inside_6 = _S1381 == 1U;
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
                    is_inside_6 = !_S1621;
                }
                else
                {
                    is_inside_6 = false;
                }
                if(is_inside_6)
                {
                    float3  _S1802 = pathColor(throughput_6 * emission_1, spectral_weight_2, wavelength_16);
                    return Shift_x24init_0(_S1802, 1.0f);
                }
                return _S1376;
            }
            else
            {
                if(_S1674)
                {
                    _S1749 = scatter_2;
                }
                else
                {
                    _S1749 = false;
                }
                if(_S1749)
                {
                    bool _S1803 = b_7 > 0U;
                    if(_S1803)
                    {
                        Reservoir candidate_4 = chain_2;
                        if(_S1689)
                        {
                            float3  _S1804 = safeDivide(throughput_6 * emission_1, chain_throughput_2);
                            (&candidate_4)->radiance = _S1804;
                        }
                        else
                        {
                            if(_S1621)
                            {
                                candidate_4 = here_0;
                            }
                        }
                        float3  _S1805 = pathColor(throughput_6 * emission_1, spectral_weight_2, wavelength_16);
                        Reservoir _S1806 = withEnd(candidate_4, 1U, b_7, _S1805, counts_9);
                        offer(sel_2, _S1806, _S1805 * make_float3 (scale_3) / make_float3 (density_13));
                    }
                    else
                    {
                        float3  _S1807 = pathColor(throughput_6 * emission_1, spectral_weight_2, wavelength_16);
                        float3  _S1808 = clampContribution(_S1807, sel_2->clamps.x / scale_3);
                        float3  _S1809 = sel_2->glow + _S1808;
                        sel_2->glow = _S1809;
                    }
                    if(nee_3)
                    {
                        float3  _S1810 = pathColor(throughput_6 * lit_0, spectral_weight_2, wavelength_16);
                        Reservoir candidate_5 = chain_2;
                        if(_S1689)
                        {
                            float3  _S1811 = safeDivide(_S1810, chain_throughput_2);
                            (&candidate_5)->radiance = _S1811;
                            bool _S1812 = blurs(_S1423, min_pdf_4);
                            uint _S1813 = suffixBounces(counts_9, (&chain_2)->bounces, false, _S1812);
                            (&candidate_5)->bounces = _S1813;
                        }
                        else
                        {
                            if(_S1621)
                            {
                                candidate_5 = here_0;
                                uint _S1814 = insertBits_0((&candidate_5)->path, 1U, 21U, 1U);
                                (&candidate_5)->path = _S1814;
                                (&candidate_5)->dir = light_4.dir;
                                (&candidate_5)->radiance = light_4.radiance;
                            }
                            else
                            {
                                uint _S1815 = insertBits_0(strata_2, b_7 + 1U, 5U, 5U);
                                uint _S1816 = insertBits_0(_S1815, 2U, 10U, 2U);
                                (&candidate_5)->path = _S1816;
                            }
                        }
                        Reservoir _S1817 = withEnd(candidate_5, 0U, b_7, _S1810, counts_9);
                        offer(sel_2, _S1817, _S1810 * make_float3 (scale_3) / make_float3 (density_13));
                    }
                    if(nee_3)
                    {
                        refracted_9 = !_S1648;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        bool _S1818 = environmentMapped_0();
                        _S1750 = _S1818;
                    }
                    else
                    {
                        _S1750 = false;
                    }
                    if(_S1750)
                    {
                        uint _S1819 = noiseAddress(first_r_0->seed, b_7);
                        bool _S1820 = b_7 < last_b_1;
                        FKRay _S1821 = ray_4;
                        FKSurface _S1822 = surface_11;
                        Facets _S1823 = facets_7;
                        ShadowContext _S1824 = context_5;
                        SkySample _S1825 = sampleSky_0(&_S1821, &_S1822, wavelength_16, _S1644, _S1646, _S1655, is_inside_7, _S1819, &_S1823, _S1820, &_S1824);
                        float3  _S1826 = pathColor(throughput_6 * _S1825.color, spectral_weight_2, wavelength_16);
                        Reservoir candidate_6 = chain_2;
                        if(_S1689)
                        {
                            float3  _S1827 = safeDivide(_S1826, chain_throughput_2);
                            (&candidate_6)->radiance = _S1827;
                            bool _S1828 = blurs(_S1423, min_pdf_4);
                            uint _S1829 = suffixBounces(counts_9, (&chain_2)->bounces, false, _S1828);
                            (&candidate_6)->bounces = _S1829;
                        }
                        else
                        {
                            if(_S1621)
                            {
                                candidate_6 = here_0;
                                uint _S1830 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S1830;
                                (&candidate_6)->dir = _S1825.dir;
                                (&candidate_6)->radiance = _S1825.radiance;
                            }
                            else
                            {
                                uint _S1831 = insertBits_0(strata_2, b_7 + 1U, 5U, 5U);
                                uint _S1832 = insertBits_0(_S1831, 2U, 10U, 2U);
                                (&candidate_6)->path = _S1832;
                            }
                        }
                        Reservoir _S1833 = withEnd(candidate_6, 4U, b_7, _S1826, counts_9);
                        offer(sel_2, _S1833, _S1826 * make_float3 (scale_3) / make_float3 (density_13));
                    }
                }
            }
            throughput_7 = throughput_6;
            density_14 = density_13;
        }
        if(scatter_2)
        {
            if(_S1660)
            {
                _S1748 = true;
            }
            else
            {
                _S1748 = _S1664;
            }
        }
        else
        {
            _S1748 = false;
        }
        float3  throughput_9;
        float3  f_15;
        float3  throughput_10;
        float3  throughput_11;
        float sky_pdf_4;
        float spread_4;
        float density_16;
        float density_17;
        float min_pdf_5;
        bool _S1834;
        bool wrong_side_0;
        bool last_0;
        bool _S1835;
        bool _S1836;
        bool _S1837;
        bool straight_0;
        bool _S1838;
        bool _S1839;
        bool _S1840;
        bool _S1841;
        bool _S1842;
        bool _S1843;
        bool _S1844;
        bool _S1845;
        bool _S1846;
        bool _S1847;
        bool collides_1;
        bool _S1848;
        bool _S1849;
        bool _S1850;
        bool _S1851;
        bool diffused_2;
        bool _S1852;
        bool _S1853;
        bool passes_2;
        bool _S1854;
        bool _S1855;
        bool _S1856;
        bool _S1857;
        bool _S1858;
        bool diffused_3;
        uint counts_10;
        uint counts_11;
        if(_S1748)
        {
            if(replay_1)
            {
                viewed_2 = _S1703;
            }
            else
            {
                viewed_2 = false;
            }
            uint _S1859 = extractBits_0(_S1377, 15U, 3U);
            uint _S1860 = extractBits_0(_S1377, 18U, 3U);
            uint _S1861 = _slang_select(_S1702, _S1860,_S1859);
            float3  _S1862 = first_r_0->dir;
            bool refracted_10 = _S1861 == 1U;
            SampleBSDF _S1863 = SampleBSDF_x24init_0(_S1375, _S1375, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_6 = _S1863;
            if(_S1658)
            {
                _S1749 = !_S1648;
            }
            else
            {
                _S1749 = false;
            }
            Facets facets_8;
            BSDFMaterial material_33;
            if(_S1749)
            {
                ClosurePick_0 _S1864 = closuresPick_0((&ray_4)->unit_direction, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_16, _S1644, (&surface_11)->random_state);
                bool _S1865 = (_S1864.total_4) > 0.0f;
                if(_S1865)
                {
                    material_33 = _S1864.material_26;
                    facets_8 = _S1864.facets_4;
                }
                else
                {
                    material_33 = material_32;
                    facets_8 = facets_7;
                }
                sky_pdf_4 = _S1864.total_4;
            }
            else
            {
                material_33 = material_32;
                sky_pdf_4 = 1.0f;
                facets_8 = facets_7;
            }
            if(viewed_2)
            {
                uint _S1866 = extractBits_0(_S1377, 22U, 1U);
                bool _S1867 = is_inside_7 != (_S1866 == 1U);
                if(_S1867)
                {
                    return _S1376;
                }
                bool _S1868 = _S1380 == 1U;
                if(_S1868)
                {
                    float3  _S1869 = (fcptHitPosition((_S1388)));
                    throughput_9 = _S1869;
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
                    BSDFMaterial _S1870 = material_33;
                    bool _S1871 = isTranslucent_0(&_S1870);
                    if(_S1871)
                    {
                        refracted_9 = _S1861 == 0U;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        float3  _S1872 = (&surface_11)->smooth_n;
                        float3  _S1873 = throughput_9 - (&ray_4)->origin;
                        float3  _S1874 = _slang_select(_S1868, _S1873,_S1862);
                        _S1750 = (dot_0(_S1872, _S1874) * _S1622) < 0.0f;
                    }
                    else
                    {
                        _S1750 = false;
                    }
                    refracted_9 = _S1750;
                }
                if(_S1868)
                {
                    float3  _S1875 = (&ray_4)->origin;
                    float _S1876 = (&surface_11)->geometry_offset;
                    float3  _S1877 = (&surface_11)->smooth_n;
                    float3  _S1878 = - (&surface_11)->smooth_n;
                    bool _S1879 = is_inside_7 != refracted_9;
                    float3  _S1880 = _slang_select(_S1879, _S1878,_S1877);
                    float3  _S1881 = throughput_9 - (_S1875 + make_float3 (_S1876) * _S1880);
                    float3  _S1882 = ((((_S1881)) * make_float3(rnorm3df(((_S1881)).x, ((_S1881)).y, ((_S1881)).z))));
                    f_15 = _S1882;
                }
                else
                {
                    f_15 = _S1862;
                }
                bool _S1883 = !_S1648;
                if(_S1883)
                {
                    bool _S1884 = wrongSide_0(is_inside_7, refracted_9, f_15, (&surface_11)->geometry_n);
                    _S1750 = _S1884;
                }
                else
                {
                    _S1750 = false;
                }
                if(_S1750)
                {
                    return _S1376;
                }
                float3  _S1885 = throughput_9;
                throughput_9 = f_15;
                counts_10 = _S1861;
                wrong_side_0 = false;
                f_15 = _S1885;
            }
            else
            {
                bool _S1886 = !_S1702;
                if(_S1886)
                {
                    if(_S1658)
                    {
                        refracted_9 = !_S1648;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        _S1750 = !(sky_pdf_4 > 0.0f);
                    }
                    else
                    {
                        _S1750 = false;
                    }
                    if(_S1750)
                    {
                        if(replay_1)
                        {
                            return _S1376;
                        }
                        break;
                    }
                    SampleBSDF bsdf_sampled_0;
                    if(_S1648)
                    {
                        SampleBSDF _S1887 = (fcptSampleHair(((&surface_11)->hair), (material_33.albedo), (material_33.specular_tint), ((&ray_4)->unit_direction), ((&surface_11)->random_state)));
                        bsdf_sampled_0 = _S1887;
                    }
                    else
                    {
                        SampleBSDF _S1888 = sampleBSDF((&ray_4)->unit_direction, (&surface_11)->smooth_n, material_33, _S1655.x, _S1655.y, facets_8, (&surface_11)->random_state, _S1719);
                        bsdf_sampled_0 = _S1888;
                    }
                    if(_S1648)
                    {
                        _S1834 = !(((&bsdf_sampled_0)->pdf) > 0.0f);
                    }
                    else
                    {
                        _S1834 = false;
                    }
                    if(_S1834)
                    {
                        if(replay_1)
                        {
                            return _S1376;
                        }
                        break;
                    }
                    bool _S1889 = !_S1648;
                    if(_S1889)
                    {
                        bool _S1890 = wrongSide_0(is_inside_7, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n);
                        wrong_side_0 = _S1890;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        last_0 = (material_33.transmission) > 0.0f;
                    }
                    else
                    {
                        last_0 = false;
                    }
                    if(last_0)
                    {
                        _S1835 = (material_33.roughness) > 0.0f;
                    }
                    else
                    {
                        _S1835 = false;
                    }
                    if(_S1835)
                    {
                        float _S1891 = _S1655.x;
                        float _S1892 = _S1655.y;
                        Facets _S1893 = drawFacets((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_33, (&bsdf_sampled_0)->random_state);
                        SampleBSDF _S1894 = sampleBSDF((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_33, _S1891, _S1892, _S1893, (&bsdf_sampled_0)->random_state, _S1719);
                        (&bsdf_sampled_0)->unit_direction = _S1894.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S1894.refracted;
                        (&bsdf_sampled_0)->throughput = _S1894.throughput;
                        (&bsdf_sampled_0)->lobe = _S1894.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S1895 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n)) * (&surface_11)->geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S1895;
                        }
                    }
                    if(_S1658)
                    {
                        _S1836 = _S1889;
                    }
                    else
                    {
                        _S1836 = false;
                    }
                    if(_S1836)
                    {
                        float3  _S1896 = (&bsdf_sampled_0)->throughput * make_float3 (sky_pdf_4);
                        (&bsdf_sampled_0)->throughput = _S1896;
                    }
                    uint _S1897 = (&bsdf_sampled_0)->lobe;
                    float3  _S1898 = (&bsdf_sampled_0)->unit_direction;
                    bool _S1899 = (&bsdf_sampled_0)->refracted;
                    lobe_6 = bsdf_sampled_0;
                    float _S1900 = (&bsdf_sampled_0)->pdf;
                    float _S1901 = _slang_select(wrong_side_0, 0.0f,_S1900);
                    (&lobe_6)->pdf = _S1901;
                    throughput_9 = _S1898;
                    counts_10 = _S1897;
                    refracted_9 = _S1899;
                }
                else
                {
                    throughput_9 = _S1862;
                    counts_10 = _S1861;
                    wrong_side_0 = false;
                    refracted_9 = refracted_10;
                }
                f_15 = reconnection_1;
            }
            if(viewed_2)
            {
                _S1750 = true;
            }
            else
            {
                _S1750 = _S1702;
            }
            float3  chain_throughput_3;
            if(_S1750)
            {
                if(_S1648)
                {
                    SampleBSDF _S1902 = (fcptConnectHair(((&surface_11)->hair), (material_33.albedo), (material_33.specular_tint), ((&ray_4)->unit_direction), (throughput_9)));
                    lobe_6 = _S1902;
                }
                else
                {
                    bool _S1903 = !_S1658;
                    if(_S1903)
                    {
                        _S1834 = true;
                    }
                    else
                    {
                        _S1834 = sky_pdf_4 > 0.0f;
                    }
                    if(_S1834)
                    {
                        float3  _S1904 = (&ray_4)->unit_direction;
                        float3  _S1905 = negate_0(_S1904);
                        float _S1906 = sign_0(_S1622);
                        float3  _S1907 = (&surface_11)->smooth_n * make_float3 (_S1906);
                        float _S1908 = dot_0(_S1907, throughput_9);
                        float _S1909 = material_33.roughness;
                        float _S1910 = _S1909 * _S1909;
                        AnisotropicFrame _S1911 = anisotropicFrame(material_33, _S1907);
                        SheenProfile _S1912 = sheenProfile(_S1905, _S1907, material_33);
                        CoatFrame _S1913 = coatFrame(material_33, _S1907);
                        float3  _S1914 = coatSeries(_S1913, material_33);
                        float3  _S1915 = reflectedHalf(_S1904, throughput_9);
                        bool _S1916 = counts_10 == 1U;
                        if(_S1916)
                        {
                            float3  _S1917 = refractedHalf(_S1904, throughput_9, (&surface_11)->smooth_n, _S1655.x, _S1655.y);
                            throughput_10 = _S1917;
                        }
                        else
                        {
                            throughput_10 = _S1915;
                        }
                        Facets _S1918 = facets_8;
                        float3  _S1919 = facets_8.coat_h;
                        bool _S1920 = (dot_0(_S1919, _S1919)) > 0.0f;
                        float3  _S1921 = _slang_select(_S1920, _S1915,_S1375);
                        float _S1922 = _S1655.x;
                        float _S1923 = _S1655.y;
                        Weights _S1924 = lobeWeights(_S1904, _S1905, _S1907, facets_8.h, _S1918.coat_h, throughput_10, _S1921, _S1911, _S1912, _S1913, _S1914, material_33, _S1922, _S1923);
                        switch(counts_10)
                        {
                        case 0U:
                            {
                                float _S1925 = diffusePDF(_S1908, (F32_abs((_S1622))), material_33, _S1924);
                                float3  _S1926 = diffuseBSDF(throughput_9, _S1907, material_33, _S1924);
                                spread_4 = _S1925;
                                throughput_11 = _S1926;
                                break;
                            }
                        case 1U:
                            {
                                float _S1927 = dot_0(throughput_9, throughput_10);
                                float _S1928 = vndfPDF(_S1905, throughput_10, _S1907, (F32_abs((_S1622))), _S1910, _S1911, _S1924.v_dot_h);
                                float _S1929 = refractPDF(_S1927, _S1928, _S1924, _S1922, _S1923);
                                float _S1930 = maskingG1(throughput_9, _S1907, -1.0f, _S1910, _S1911);
                                float3  _S1931 = refractBSDF(_S1930, material_33, _S1924);
                                spread_4 = _S1929;
                                throughput_11 = _S1931;
                                break;
                            }
                        case 4U:
                            {
                                float _S1932 = sheenVelvetPDF(_S1908, (F32_abs((_S1622))), _S1924);
                                float3  _S1933 = sheenVelvetBSDF(throughput_9, _S1905, _S1915, _S1907, material_33, _S1924);
                                spread_4 = _S1932;
                                throughput_11 = _S1933;
                                break;
                            }
                        case 5U:
                            {
                                float _S1934 = coatPDF(_S1905, _S1921, _S1913, _S1924);
                                float3  _S1935 = coatBSDF(_S1924);
                                spread_4 = _S1934;
                                throughput_11 = _S1935;
                                break;
                            }
                        case 6U:
                            {
                                ToonProfile _S1936 = toonProfile(_S1905, _S1907, material_33);
                                float _S1937 = toonPDF(throughput_9, _S1907, _S1936, _S1924);
                                float3  _S1938 = toonBSDF(throughput_9, _S1907, _S1936, _S1924);
                                spread_4 = _S1937;
                                throughput_11 = _S1938;
                                break;
                            }
                        default:
                            {
                                float _S1939 = vndfPDF(_S1905, throughput_10, _S1907, (F32_abs((_S1622))), _S1910, _S1911, _S1924.v_dot_h);
                                float _S1940 = reflectPDF(_S1939, _S1924);
                                float _S1941 = maskingG1(throughput_9, _S1907, 1.0f, _S1910, _S1911);
                                float3  _S1942 = reflectBSDF(_S1941, _S1924);
                                spread_4 = _S1940;
                                throughput_11 = _S1942;
                                break;
                            }
                        }
                        bool _S1943 = spread_4 > 0.0f;
                        if(_S1943)
                        {
                            if(_S1658)
                            {
                                float3  lobe_throughput_0 = throughput_11 * make_float3 (sky_pdf_4);
                                chain_throughput_3 = lobe_throughput_0;
                            }
                            else
                            {
                                chain_throughput_3 = throughput_11;
                            }
                            SampleBSDF _S1944 = SampleBSDF_x24init_0(throughput_9, chain_throughput_3, (&surface_11)->random_state, _S1916, counts_10, spread_4);
                            lobe_6 = _S1944;
                        }
                    }
                }
            }
            bool _S1945 = counts_10 == 0U;
            if(_S1945)
            {
                _S1834 = true;
            }
            else
            {
                _S1834 = counts_10 == 4U;
            }
            if(_S1834)
            {
                last_0 = true;
            }
            else
            {
                last_0 = counts_10 == 6U;
            }
            BSDFMaterial _S1946 = material_33;
            BSDFMaterial _S1947 = material_33;
            bool _S1948 = counts_10 == 5U;
            float _S1949 = _slang_select(_S1948, _S1947.coat_roughness,_S1946.roughness);
            bool _S1950 = !_S1648;
            if(_S1950)
            {
                _S1835 = !last_0;
            }
            else
            {
                _S1835 = false;
            }
            if(_S1835)
            {
                bool _S1951 = _S1949 == 0.0f;
                if(_S1951)
                {
                    _S1836 = true;
                }
                else
                {
                    bool _S1952 = counts_10 == 1U;
                    if(_S1952)
                    {
                        _S1836 = (_S1655.x) == (_S1655.y);
                    }
                    else
                    {
                        _S1836 = false;
                    }
                }
            }
            else
            {
                _S1836 = false;
            }
            if(_S1950)
            {
                _S1837 = counts_10 == 1U;
            }
            else
            {
                _S1837 = false;
            }
            if(_S1837)
            {
                straight_0 = (material_33.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_1)
            {
                _S1838 = _S1950;
            }
            else
            {
                _S1838 = false;
            }
            if(_S1838)
            {
                _S1839 = counts_10 == 1U;
            }
            else
            {
                _S1839 = false;
            }
            if(_S1839)
            {
                _S1840 = (_S1655.x) == (_S1655.y);
            }
            else
            {
                _S1840 = false;
            }
            if(_S1662)
            {
                _S1841 = !straight_0;
            }
            else
            {
                _S1841 = false;
            }
            if(_S1841)
            {
                _S1842 = true;
            }
            else
            {
                if(_S1950)
                {
                    uint _S1953 = droppedLobes(_S1646, material_33);
                    _S1842 = ((_S1953 >> counts_10) & 1U) == 1U;
                }
                else
                {
                    _S1842 = false;
                }
            }
            if(_S1842)
            {
                if(replay_1)
                {
                    return _S1376;
                }
                break;
            }
            BSDFMaterial _S1954 = material_33;
            bool _S1955 = isTranslucent_0(&_S1954);
            if(_S1955)
            {
                _S1843 = _S1945;
            }
            else
            {
                _S1843 = false;
            }
            if(_S1843)
            {
                _S1844 = (dot_0(throughput_9, (&surface_11)->geometry_n)) < 0.0f;
            }
            else
            {
                _S1844 = false;
            }
            bool _S1956 = ((&lobe_6)->pdf) > 0.0f;
            if(_S1956)
            {
                if(last_0)
                {
                    _S1845 = true;
                }
                else
                {
                    _S1845 = ((&lobe_6)->pdf * (&prev_2)->cos / ((&hit_2)->distance * (&hit_2)->distance) * threshold_1) <= 1.0f;
                }
            }
            else
            {
                _S1845 = false;
            }
            bool _S1957 = ((&lobe_6)->pdf) > 0.0f;
            if(_S1957)
            {
                if(last_0)
                {
                    _S1846 = true;
                }
                else
                {
                    _S1846 = _S1949 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1846 = false;
            }
            bool _S1958 = _S1381 == 1U;
            if(_S1958)
            {
                _S1847 = true;
            }
            else
            {
                _S1847 = _S1381 == 2U;
            }
            bool _S1959 = environmentMapped_0();
            if(nee_3)
            {
                collides_1 = !_S1836;
            }
            else
            {
                collides_1 = false;
            }
            if(collides_1)
            {
                _S1848 = !wrong_side_0;
            }
            else
            {
                _S1848 = false;
            }
            if(_S1848)
            {
                _S1849 = ((&lobe_6)->pdf) > 0.0f;
            }
            else
            {
                _S1849 = false;
            }
            if(_S1849)
            {
                if(_S1702)
                {
                    _S1850 = _S1845;
                }
                else
                {
                    _S1850 = false;
                }
                if(_S1850)
                {
                    if(_S1847)
                    {
                        _S1851 = true;
                    }
                    else
                    {
                        if(_S1710)
                        {
                            _S1851 = _S1383;
                        }
                        else
                        {
                            _S1851 = false;
                        }
                        if(_S1851)
                        {
                            diffused_2 = _S1959;
                        }
                        else
                        {
                            diffused_2 = false;
                        }
                        _S1851 = diffused_2;
                    }
                }
                else
                {
                    _S1851 = false;
                }
                if(_S1851)
                {
                    diffused_2 = true;
                }
                else
                {
                    bool _S1960 = !_S1702;
                    if(_S1960)
                    {
                        diffused_2 = b_7 < last_b_1;
                    }
                    else
                    {
                        diffused_2 = false;
                    }
                    if(diffused_2)
                    {
                        bool _S1961 = !viewed_2;
                        if(_S1961)
                        {
                            _S1852 = true;
                        }
                        else
                        {
                            if(_S1846)
                            {
                                if(_S1847)
                                {
                                    _S1852 = true;
                                }
                                else
                                {
                                    bool _S1962 = _S1380 == 3U;
                                    if(_S1962)
                                    {
                                        _S1852 = _S1959;
                                    }
                                    else
                                    {
                                        _S1852 = false;
                                    }
                                }
                            }
                            else
                            {
                                _S1852 = false;
                            }
                        }
                    }
                    else
                    {
                        _S1852 = false;
                    }
                    diffused_2 = _S1852;
                }
                _S1850 = diffused_2;
            }
            else
            {
                _S1850 = false;
            }
            float _S1963 = (&lobe_6)->pdf;
            if(_S1658)
            {
                _S1851 = _S1950;
            }
            else
            {
                _S1851 = false;
            }
            if(_S1851)
            {
                if(_S1850)
                {
                    diffused_2 = true;
                }
                else
                {
                    diffused_2 = _S1423 < 4.294967296e+09f;
                }
            }
            else
            {
                diffused_2 = false;
            }
            if(diffused_2)
            {
                if(refracted_9)
                {
                    _S1852 = true;
                }
                else
                {
                    BSDFMaterial _S1964 = material_33;
                    bool _S1965 = isTranslucent_0(&_S1964);
                    if(_S1965)
                    {
                        _S1852 = _S1945;
                    }
                    else
                    {
                        _S1852 = false;
                    }
                    if(_S1852)
                    {
                        _S1853 = (dot_0((&surface_11)->smooth_n, throughput_9) * _S1622) < 0.0f;
                    }
                    else
                    {
                        _S1853 = false;
                    }
                    _S1852 = _S1853;
                }
                float _S1966 = closuresDensity_0((&ray_4)->unit_direction, throughput_9, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_16, _S1644, _S1655.x, _S1655.y, _S1852, (&surface_11)->random_state);
                spread_4 = _S1966;
            }
            else
            {
                spread_4 = _S1963;
            }
            if(nee_3)
            {
                _S1852 = !_S1836;
            }
            else
            {
                _S1852 = false;
            }
            if(_S1852)
            {
                _S1853 = !wrong_side_0;
            }
            else
            {
                _S1853 = false;
            }
            if(_S1853)
            {
                float3  _S1967 = (&surface_11)->smooth_n;
                float3  _S1968 = - (&surface_11)->smooth_n;
                float3  _S1969 = _slang_select(_S1844, _S1968,_S1967);
                float3  _S1970 = (&ray_4)->origin;
                float3  _S1971 = (&surface_11)->smooth_n;
                float3  _S1972 = _slang_select(_S1652, _S1375,_S1971);
                NEEVertex _S1973 = NEEVertex_x24init_0(false, spread_4, _S1970, _S1972, (&ray_4)->origin + make_float3 ((&surface_11)->geometry_offset) * _S1969);
                nee_vertex_2 = _S1973;
            }
            else
            {
                if(_S1648)
                {
                    passes_2 = true;
                }
                else
                {
                    passes_2 = counts_10 != 1U;
                }
                if(passes_2)
                {
                    _S1854 = true;
                }
                else
                {
                    _S1854 = (_S1655.x) != (_S1655.y);
                }
                if(_S1854)
                {
                    (&nee_vertex_2)->none = true;
                }
            }
            if(_S1702)
            {
                bool _S1974 = !_S1845;
                if(_S1974)
                {
                    return _S1376;
                }
                bool _S1975 = _S1381 != 1U;
                if(_S1975)
                {
                    passes_2 = _S1381 != 2U;
                }
                else
                {
                    passes_2 = false;
                }
                if(passes_2)
                {
                    if(_S1710)
                    {
                        is_inside_6 = _S1383;
                    }
                    else
                    {
                        is_inside_6 = false;
                    }
                    if(is_inside_6)
                    {
                        float _S1976 = _slang_select(nee_3, spread_4,0.0f);
                        float _S1977 = escapeWeight_0(_S1976, _S1862);
                        density_16 = _S1977;
                    }
                    else
                    {
                        density_16 = 1.0f;
                    }
                    bool _S1978 = _S1379 < _S1378;
                    if(_S1978)
                    {
                        bool _S1979 = suffixWithin(counts_9, first_r_0->bounces, limits_2);
                        is_inside_6 = !_S1979;
                    }
                    else
                    {
                        is_inside_6 = false;
                    }
                    if(is_inside_6)
                    {
                        return _S1376;
                    }
                    bool _S1980 = blurs(_S1423, (F32_min((min_pdf_4), (spread_4))));
                    if(_S1978)
                    {
                        if(_S1980)
                        {
                            is_inside_6 = true;
                        }
                        else
                        {
                            uint _S1981 = extractBits_0(first_r_0->bounces, 31U, 1U);
                            is_inside_6 = _S1981 == 1U;
                        }
                    }
                    else
                    {
                        is_inside_6 = false;
                    }
                    if(is_inside_6)
                    {
                        return _S1376;
                    }
                    return Shift_x24init_0(throughput_7 * ((&lobe_6)->throughput * make_float3 ((&lobe_6)->pdf)) * first_r_0->radiance * make_float3 (density_16) / make_float3 (first_r_0->jac), density_14 * (&lobe_6)->pdf / first_r_0->jac);
                }
                float3  _S1982 = throughput_7 * make_float3 ((&lobe_6)->pdf);
                float _S1983 = density_14 * (&lobe_6)->pdf;
                throughput_10 = _S1982;
                density_16 = _S1983;
            }
            else
            {
                throughput_10 = throughput_7;
                density_16 = density_14;
            }
            uint _S1984 = (fcptLayers((hit_2)));
            bool _S1985 = _S1984 > 1U;
            if(_S1985)
            {
                passes_2 = (counts_10 == 1U) != passed_1;
            }
            else
            {
                passes_2 = false;
            }
            if(viewed_2)
            {
                _S1854 = passes_2;
            }
            else
            {
                _S1854 = false;
            }
            if(_S1854)
            {
                return _S1376;
            }
            if(replay_1)
            {
                _S1855 = b_7 <= _S1387;
            }
            else
            {
                _S1855 = false;
            }
            if(_S1855)
            {
                _S1856 = _S1621;
            }
            else
            {
                _S1856 = false;
            }
            if(_S1856)
            {
                _S1857 = _S1845;
            }
            else
            {
                _S1857 = false;
            }
            if(_S1857)
            {
                _S1858 = true;
            }
            else
            {
                if(viewed_2)
                {
                    _S1858 = !_S1846;
                }
                else
                {
                    _S1858 = false;
                }
            }
            if(_S1858)
            {
                return _S1376;
            }
            if(viewed_2)
            {
                float3  _S1986 = throughput_10 * ((&lobe_6)->throughput * make_float3 ((&lobe_6)->pdf));
                float _S1987 = (&lobe_6)->pdf;
                throughput_11 = _S1986;
                density_17 = _S1987;
            }
            else
            {
                float3  _S1988 = throughput_10 * max_0((&lobe_6)->throughput, _S1375);
                throughput_11 = _S1988;
                density_17 = density_16;
            }
            bool _S1989;
            if(_S1674)
            {
                _S1989 = !_S1689;
            }
            else
            {
                _S1989 = false;
            }
            bool _S1990;
            if(_S1989)
            {
                _S1990 = _S1621;
            }
            else
            {
                _S1990 = false;
            }
            bool _S1991;
            if(_S1990)
            {
                _S1991 = _S1845;
            }
            else
            {
                _S1991 = false;
            }
            if(_S1991)
            {
                chain_2 = here_0;
                uint _S1992 = insertBits_0((&chain_2)->path, counts_10, 18U, 3U);
                uint _S1993 = _slang_select(nee_3, 1U,0U);
                uint _S1994 = insertBits_0(_S1992, _S1993, 21U, 1U);
                (&chain_2)->path = _S1994;
                float _S1995 = (&chain_2)->jac * (&lobe_6)->pdf;
                (&chain_2)->jac = _S1995;
                (&chain_2)->dir = throughput_9;
                uint _S1996 = counts_9 & 3749574623U;
                (&chain_2)->bounces = _S1996;
                chain_throughput_3 = throughput_11;
            }
            else
            {
                chain_throughput_3 = chain_throughput_2;
            }
            Vertex _S1997 = Vertex_x24init_0(_S1846, counts_10, (&lobe_6)->pdf, (F32_abs((dot_0((&surface_11)->geometry_n, throughput_9)))), is_inside_7);
            prev_2 = _S1997;
            bool _S1998 = !_S1836;
            bool _S1999;
            if(_S1998)
            {
                _S1999 = !straight_0;
            }
            else
            {
                _S1999 = false;
            }
            bool _S2000;
            if(_S1999)
            {
                _S2000 = !passes_2;
            }
            else
            {
                _S2000 = false;
            }
            if(_S2000)
            {
                float _S2001 = (F32_min((min_pdf_4), (spread_4)));
                min_pdf_5 = _S2001;
            }
            else
            {
                min_pdf_5 = min_pdf_4;
            }
            bool _S2002 = !straight_0;
            bool _S2003;
            if(_S2002)
            {
                _S2003 = !passes_2;
            }
            else
            {
                _S2003 = false;
            }
            if(_S2003)
            {
                uint _S2004 = bounceKind(counts_10, _S1844);
                uint _S2005 = taken(counts_9, _S2004);
                counts_11 = _S2005;
                diffused_3 = last_0;
            }
            else
            {
                counts_11 = counts_9;
                diffused_3 = diffused_1;
            }
            bool _S2006 = counts_10 == 1U;
            bool _S2007;
            if(_S2006)
            {
                _S2007 = (_S1655.x) == (_S1655.y);
            }
            else
            {
                _S2007 = false;
            }
            float sky_pdf_5 = _slang_select(_S2007, sky_pdf_3,spread_4);
            float _S2008 = _slang_select(_S1648, 0.0f,sky_pdf_5);
            float _S2009 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_6)->pdf))))), (3.14159274101257324f)));
            float _S2010 = _slang_select(_S1998, _S2009,0.0f);
            float _S2011 = spread_3 + _S2010;
            bool _S2012;
            if(refracted_9)
            {
                _S2012 = !_S1844;
            }
            else
            {
                _S2012 = false;
            }
            bool is_inside_8;
            if(_S2012)
            {
                bool _S2013 = !is_inside_7;
                is_inside_8 = _S2013;
            }
            else
            {
                is_inside_8 = is_inside_7;
            }
            FKSurface _S2014 = surface_11;
            bool _S2015 = boundsVolume_0(&_S2014);
            bool _S2016;
            if(_S2015)
            {
                _S2016 = !passes_2;
            }
            else
            {
                _S2016 = false;
            }
            if(_S2016)
            {
                FKSurface faced_2 = surface_11;
                float3  _S2017 = (&surface_11)->geometry_n;
                float3  _S2018 = - (&surface_11)->geometry_n;
                float3  _S2019 = _slang_select(turned_2, _S2018,_S2017);
                (&faced_2)->geometry_n = _S2019;
                FKMedium _S2020 = Medium_x24init_0(scatter_in_1, extinction_in_1, g_in_1);
                FKMedium _S2021 = (fcptOutsideMedium((hit_2)));
                FKSurface _S2022 = faced_2;
                FKMedium _S2023 = _S2020;
                FKMedium _S2024 = _S2021;
                MediumSides _S2025 = mediumSides_0(&_S2022, &_S2023, filling_3, (&ray_4)->unit_direction, &_S2024);
                bool _S2026 = ((dot_0(throughput_9, (&surface_11)->geometry_n)) > 0.0f) == ((dot_0((&surface_11)->geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S2027 = _slang_select(_S2026, _S2025.front.scatter,_S2025.behind.scatter);
                scatter_in_1 = _S2027;
                float3  _S2028 = scatter_in_1;
                float _S2029 = upsample(scatter_in_1, wavelength_16);
                float3  _S2030 = make_float3 (_S2029);
                float3  _S2031 = _slang_select(_S1697, _S2030,_S2028);
                scatter_in_1 = _S2031;
                float3  _S2032 = _slang_select(_S2026, _S2025.front.extinction,_S2025.behind.extinction);
                extinction_in_1 = _S2032;
                float3  _S2033 = extinction_in_1;
                float _S2034 = upsample(extinction_in_1, wavelength_16);
                float3  _S2035 = make_float3 (_S2034);
                float3  _S2036 = _slang_select(_S1697, _S2035,_S2033);
                extinction_in_1 = _S2036;
                float _S2037 = _slang_select(_S2026, _S2025.front.g,_S2025.behind.g);
                g_in_1 = _S2037;
                uint _S2038 = _S2025.fillings.x;
                uint _S2039 = _S2025.fillings.y;
                uint _S2040 = _slang_select(_S2026, _S2039,_S2038);
                bool _S2041 = (fcptVaryingUsed());
                uint _S2042 = _slang_select(_S2041, _S2040,4294967295U);
                filling_3 = _S2042;
            }
            (&ray_4)->unit_direction = throughput_9;
            bool _S2043 = !passes_2;
            if(_S2043)
            {
                float _S2044 = (&surface_11)->geometry_offset;
                float _S2045 = _slang_select(straight_0, 0.0f,_S2044);
                float3  _S2046 = (&surface_11)->smooth_n;
                float3  _S2047 = - (&surface_11)->smooth_n;
                bool _S2048 = is_inside_8 != _S1844;
                float3  _S2049 = _slang_select(_S2048, _S2047,_S2046);
                float3  _S2050 = (&ray_4)->origin + make_float3 (_S2045) * _S2049;
                (&ray_4)->origin = _S2050;
            }
            throughput_10 = throughput_11;
            chain_throughput_2 = chain_throughput_3;
            density_16 = density_17;
            viewed_2 = _S1840;
            sky_pdf_4 = _S2008;
            spread_4 = _S2011;
            reconnection_1 = f_15;
            is_inside_6 = is_inside_8;
        }
        else
        {
            (&prev_2)->rough = false;
            (&prev_2)->pdf = 0.0f;
            straight_0 = false;
            passes_2 = passes_1;
            counts_11 = counts_9;
            throughput_10 = throughput_7;
            density_16 = density_14;
            viewed_2 = viewed_1;
            diffused_3 = diffused_1;
            min_pdf_5 = min_pdf_4;
            sky_pdf_4 = 0.0f;
            spread_4 = spread_3;
            is_inside_6 = is_inside_7;
        }
        bool _S2051 = !scatter_2;
        if(_S2051)
        {
            _S1749 = true;
        }
        else
        {
            _S1749 = straight_0;
        }
        if(_S1749)
        {
            refracted_9 = true;
        }
        else
        {
            refracted_9 = passes_2;
        }
        if(refracted_9)
        {
            _S1750 = last_b_1 < 30U;
        }
        else
        {
            _S1750 = false;
        }
        if(_S1750)
        {
            uint last_b_2 = last_b_1 + 1U;
            last_b_1 = last_b_2;
        }
        if(_S2051)
        {
            _S1834 = true;
        }
        else
        {
            _S1834 = straight_0;
        }
        if(_S1834)
        {
            uint _S2052 = counted(counts_11, 24U);
            counts_10 = _S2052;
        }
        else
        {
            counts_10 = counts_11;
        }
        if(layered_1)
        {
            layered_1 = true;
        }
        else
        {
            layered_1 = passes_2;
        }
        bool _S2053 = b_7 >= last_b_1;
        if(_S2053)
        {
            if(nee_3)
            {
                wrong_side_0 = true;
            }
            else
            {
                wrong_side_0 = _S2051;
            }
        }
        else
        {
            wrong_side_0 = false;
        }
        if(_S1662)
        {
            bool _S2054 = !_S1664;
            last_0 = _S2054;
        }
        else
        {
            last_0 = wrong_side_0;
        }
        if(replay_1)
        {
            _S1835 = last_0;
        }
        else
        {
            _S1835 = false;
        }
        if(_S1835)
        {
            return _S1376;
        }
        if(_S1674)
        {
            if(collides_0)
            {
                float3  _S2055 = pathColor(throughput_10 * emission_1, spectral_weight_2, wavelength_16);
                Reservoir candidate_7 = chain_2;
                uint _S2056 = extractBits_0((&chain_2)->path, 10U, 2U);
                bool _S2057 = _S2056 == 1U;
                if(_S2057)
                {
                    float3  _S2058 = safeDivide(_S2055, chain_throughput_2);
                    (&candidate_7)->radiance = _S2058;
                }
                Reservoir _S2059 = withEnd(candidate_7, 2U, b_7, _S2055, counts_10);
                offer(sel_2, _S2059, _S2055 * make_float3 (scale_3) / make_float3 (density_16));
            }
            if(collides_0)
            {
                _S1836 = true;
            }
            else
            {
                _S1836 = scatter_2;
            }
            if(_S1836)
            {
                float _S2060 = survivalProbability(abs_0(throughput_10), density_16);
                density_17 = _S2060;
            }
            else
            {
                density_17 = 1.0f;
            }
            if(last_0)
            {
                _S1837 = true;
            }
            else
            {
                bool _S2061 = density_17 < 1.0f;
                if(_S2061)
                {
                    uint _S2062 = noiseAddress(first_r_0->seed, b_7);
                    Random _S2063 = draw(_S2062, 8U);
                    _S1837 = density_17 < (_S2063.value);
                }
                else
                {
                    _S1837 = false;
                }
            }
            if(_S1837)
            {
                break;
            }
            float _S2064 = density_16 * density_17;
            density_17 = _S2064;
        }
        else
        {
            density_17 = density_16;
        }
        uint _S2065 = layer_2 ^ 1U;
        uint _S2066 = _slang_select(passes_2, _S2065,0U);
        uint b_9;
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
            counts_9 = counts_10;
            min_pdf_4 = min_pdf_5;
            diffused_1 = diffused_3;
            uint _S2067 = b_9 + 1U;
            b_7 = _S2067;
            layer_2 = _S2066;
            passed_1 = passes_2;
            passes_1 = false;
            raster_1 = _S1578;
            continue;
        }
        if(straight_0)
        {
            _S1836 = true;
        }
        else
        {
            _S1836 = _S1648;
        }
        if(_S1836)
        {
            _S1837 = true;
        }
        else
        {
            _S1837 = collides_0;
        }
        bool _S2068 = !_S1837;
        if(_S2068)
        {
            hit_2 = _S1720;
        }
        FKRay _S2069 = ray_4;
        float _S2070 = distance_3(reconnection_1, (&ray_4)->origin) * 1.0010000467300415f;
        if(replay_1)
        {
            _S1838 = _S1703;
        }
        else
        {
            _S1838 = false;
        }
        if(_S1838)
        {
            _S1839 = _S1380 == 1U;
        }
        else
        {
            _S1839 = false;
        }
        float _S2071 = _slang_select(_S1839, _S2070,4.294967296e+09f);
        FKHit _S2072 = (fcptTraverseInstanceBVH((_S2069), (_S1588), (_S2071), (!_S1648), (hit_2), (viewed_2)));
        hit_2 = _S2072;
        if(replay_1)
        {
            _S1840 = _S1703;
        }
        else
        {
            _S1840 = false;
        }
        if(_S1840)
        {
            _S1841 = _S1380 == 1U;
        }
        else
        {
            _S1841 = false;
        }
        if(_S1841)
        {
            _S1842 = ((&hit_2)->instance_index) == (_S1388.instance_index);
        }
        else
        {
            _S1842 = false;
        }
        if(_S1842)
        {
            _S1843 = ((&hit_2)->triangle_index) == (_S1388.triangle_index);
        }
        else
        {
            _S1843 = false;
        }
        if(_S1843)
        {
            (&hit_2)->uv = _S1388.uv;
            float _S2073 = distance_3(reconnection_1, (&ray_4)->origin);
            (&hit_2)->distance = _S2073;
        }
        if(replay_1)
        {
            _S1844 = _S1703;
        }
        else
        {
            _S1844 = false;
        }
        if(_S1844)
        {
            _S1845 = _S1380 == 3U;
        }
        else
        {
            _S1845 = false;
        }
        if(_S1845)
        {
            _S1846 = ((&hit_2)->instance_index) != 4294967295U;
        }
        else
        {
            _S1846 = false;
        }
        if(_S1846)
        {
            return _S1376;
        }
        Reservoir _S2074 = chain_2;
        uint _S2075 = filling_3;
        for(;;)
        {
            bool _S2076 = (fcptVaryingUsed());
            if(_S2076)
            {
                _S1847 = _S2075 != 4294967295U;
            }
            else
            {
                _S1847 = false;
            }
            if(_S1847)
            {
                float _S2077 = (fcptMajorant((_S2075)));
                bool _S2078 = _S2077 > 0.0f;
                collides_1 = _S2078;
            }
            else
            {
                bool _S2079 = any_0(scatter_in_1 > make_float3 (0.0f));
                collides_1 = _S2079;
            }
            if(replay_1)
            {
                _S1848 = _S1703;
            }
            else
            {
                _S1848 = false;
            }
            if(_S1848)
            {
                _S1849 = _S1380 == 1U;
            }
            else
            {
                _S1849 = false;
            }
            if(_S1849)
            {
                _S1850 = collides_1;
            }
            else
            {
                _S1850 = false;
            }
            if(_S1850)
            {
                ended_0 = _S1376;
                diffused_2 = diffused_3;
                min_pdf_3 = min_pdf_5;
                counts_8 = counts_10;
                sky_pdf_2 = sky_pdf_4;
                spread_1 = spread_4;
                width_3 = width_5;
                density_12 = density_17;
                throughput_9 = throughput_10;
                b_9 = b_7;
                _S1851 = true;
                break;
            }
            bool _S2080 = (&prev_2)->rough;
            if(_S2080)
            {
                _S1851 = !collides_1;
            }
            else
            {
                _S1851 = false;
            }
            (&prev_2)->rough = _S1851;
            uint _S2081 = first_r_0->seed;
            uint _S2082 = b_7 + 320U;
            bool _S2083 = b_7 == 4294967295U;
            uint _S2084 = _slang_select(_S2083, 384U,_S2082);
            uint _S2085 = stream(_S2081, _S2084);
            uint tracking_1 = _S2085;
            weight_3 = _S1583;
            glowed_1 = _S1375;
            b_9 = b_7;
            throughput_11 = throughput_10;
            density_12 = density_17;
            counts_8 = counts_10;
            spread_1 = spread_4;
            width_3 = width_5;
            min_pdf_3 = min_pdf_5;
            diffused_2 = diffused_3;
            sky_pdf_2 = sky_pdf_4;
            for(;;)
            {
                if(((&hit_2)->instance_index) != 4294967295U)
                {
                }
                else
                {
                    _S1445 = int(2);
                    break;
                }
                float _S2086 = (&hit_2)->distance;
                if(_S1847)
                {
                    float3  _S2087 = (&ray_4)->origin;
                    float3  _S2088 = (&ray_4)->unit_direction;
                    float _S2089 = (&hit_2)->distance;
                    bool _S2090 = b_9 == 4294967295U;
                    uint _S2091 = _slang_select(_S2090, 0U,b_9);
                    uint _S2092 = (&prev_2)->lobe;
                    uint _S2093 = _slang_select(_S2090, 3U,_S2092);
                    float _S2094 = (fcptTrackMedium((_S2075), (_S2087), (_S2088), (_S2089), (&tracking_1), (&weight_3), (&glowed_1), (&scatter_in_1), (&extinction_in_1), (&g_in_1), (_S2091), (_S2093), (_S2090)));
                    spread_2 = _S2094;
                }
                else
                {
                    if(collides_1)
                    {
                        uint _S2095 = noiseAddress(_S2081, b_9);
                        Random _S2096 = draw(_S2095, 10U);
                        float _S2097 = 3.0f * _S2096.value;
                        uint _S2098 = (U32_min((uint(_S2097)), (2U)));
                        float _S2099 = - (F32_log((1.0f - (_S2097 - float(_S2098))))) / *_slang_vector_get_element_ptr(&scatter_in_1, _S2098);
                        spread_2 = _S2099;
                    }
                    else
                    {
                        spread_2 = _S2086;
                    }
                }
                bool _S2100 = !(spread_2 < ((&hit_2)->distance));
                if(_S2100)
                {
                    _S1445 = int(2);
                    break;
                }
                fcptScattered((scatter_in_1), (extinction_in_1));
                if(_S1847)
                {
                    _S1852 = _S1674;
                }
                else
                {
                    _S1852 = false;
                }
                if(_S1852)
                {
                    _S1853 = (b_9 + 1U) <= last_b_1;
                }
                else
                {
                    _S1853 = false;
                }
                if(_S1853)
                {
                    float3  _S2101 = pathColor(throughput_11 * glowed_1, spectral_weight_2, wavelength_16);
                    float3  _S2102 = _S2101 / make_float3 (density_12);
                    float3  _S2103 = sel_2->glow + _S2102;
                    sel_2->glow = _S2103;
                }
                else
                {
                }
                glowed_1 = _S1375;
                uint b_10 = b_9 + 1U;
                bool _S2104 = b_10 > last_b_1;
                if(_S2104)
                {
                    _S1854 = true;
                }
                else
                {
                    bool _S2105 = withinLimits(counts_8, limits_2);
                    _S1854 = !_S2105;
                }
                if(_S1854)
                {
                    _S1445 = int(1);
                    ended_0 = _S1376;
                    spread_2 = spread_1;
                    width_4 = width_3;
                    throughput_9 = throughput_11;
                    b_6 = b_10;
                    break;
                }
                float3  _S2106 = (&ray_4)->origin + make_float3 (spread_2) * (&ray_4)->unit_direction;
                (&ray_4)->origin = _S2106;
                bool _S2107 = !_S1847;
                if(_S2107)
                {
                    float3  _S2108 = flightWeight_0(scatter_in_1, extinction_in_1, spread_2, true);
                    float3  _S2109 = throughput_11 * _S2108;
                    throughput_9 = _S2109;
                }
                else
                {
                    if(_S1697)
                    {
                        float _S2110 = upsample(weight_3, wavelength_16);
                        float3  _S2111 = throughput_11 * make_float3 (_S2110);
                        throughput_9 = _S2111;
                    }
                    else
                    {
                        float3  _S2112 = throughput_11 * weight_3;
                        throughput_9 = _S2112;
                    }
                }
                uint _S2113 = stream(_S2081, b_10 + 320U);
                tracking_1 = _S2113;
                weight_3 = _S1583;
                float width_9 = width_3 + spread_1 * spread_2;
                float _S2114 = spread_1 + 3.14159274101257324f;
                if(_S1674)
                {
                    _S1855 = true;
                }
                else
                {
                    bool _S2115 = b_10 == _S1387;
                    if(_S2115)
                    {
                        _S1855 = _S2107;
                    }
                    else
                    {
                        _S1855 = false;
                    }
                }
                if(_S1855)
                {
                    float3  _S2116 = (&ray_4)->origin;
                    float3  _S2117 = (&ray_4)->unit_direction;
                    float3  _S2118 = (&ray_4)->unit_direction;
                    uint _S2119 = noiseAddress(_S2081, b_10);
                    float3  _S2120 = extinction_in_1;
                    float3  _S2121 = extinction_in_1;
                    uint2  _S2122 = make_uint2 (_S2075);
                    float3  _S2123 = (&ray_4)->unit_direction;
                    uint _S2124 = arrivalLobe_0(b_10, (&prev_2)->lobe);
                    FKHit _S2125 = _S1720;
                    ShadowContext _S2126 = ShadowContext_x24init_0(_S2120, _S2121, _S2122, _S2123, b_10, _S2124, false, spread_2, width_9, &_S2125, false);
                    ShadowContext _S2127 = _S2126;
                    TreeSample _S2128 = sampleLightTree_0(_S2116, _S2117, _S2118, 0.0f, true, _S2119, &_S2127);
                    float _S2129 = phaseHG_0(g_in_1, dot_0((&ray_4)->unit_direction, _S2128.dir));
                    bool _S2130 = b_10 < last_b_1;
                    if(_S2130)
                    {
                        _S1856 = (_S2128.density) > 0.0f;
                    }
                    else
                    {
                        _S1856 = false;
                    }
                    float _S2131 = _slang_select(_S1856, _S2129,0.0f);
                    float3  _S2132 = throughput_9 * _S2128.radiance;
                    float _S2133 = powerHeuristic(_S2128.density, _S2131);
                    float3  _S2134 = pathColor(_S2132 * make_float3 (_S2129 * _S2133), spectral_weight_2, wavelength_16);
                    f_15 = _S2134;
                }
                else
                {
                    f_15 = _S1375;
                }
                if(replay_1)
                {
                    _S1856 = b_10 == _S1387;
                }
                else
                {
                    _S1856 = false;
                }
                if(_S1856)
                {
                    bool _S2135 = _S1380 == 2U;
                    if(_S2135)
                    {
                        float _S2136 = resamplingTarget(f_15);
                        _S1857 = _S2136 > 0.0f;
                    }
                    else
                    {
                        _S1857 = false;
                    }
                    if(_S1857)
                    {
                        Shift _S2137 = Shift_x24init_0(f_15, 1.0f);
                        _S1445 = int(1);
                        ended_0 = _S2137;
                        spread_2 = _S2114;
                        width_4 = width_9;
                        b_6 = b_10;
                        break;
                    }
                    _S1445 = int(1);
                    ended_0 = _S1376;
                    spread_2 = _S2114;
                    width_4 = width_9;
                    b_6 = b_10;
                    break;
                }
                if(replay_1)
                {
                    _S1857 = b_10 >= last_b_1;
                }
                else
                {
                    _S1857 = false;
                }
                if(_S1857)
                {
                    _S1445 = int(1);
                    ended_0 = _S1376;
                    spread_2 = _S2114;
                    width_4 = width_9;
                    b_6 = b_10;
                    break;
                }
                if(_S1674)
                {
                    Reservoir candidate_8 = _S2074;
                    uint _S2138 = extractBits_0(_S2074.path, 24U, 8U);
                    uint _S2139 = insertBits_0(0U, _S2138, 24U, 8U);
                    uint _S2140 = extractBits_0(_S2074.path, 10U, 2U);
                    bool _S2141 = _S2140 == 1U;
                    if(_S2141)
                    {
                        float3  _S2142 = safeDivide(f_15, chain_throughput_2);
                        (&candidate_8)->radiance = _S2142;
                        bool _S2143 = blurs(_S1423, min_pdf_3);
                        uint _S2144 = suffixBounces(counts_8, _S2074.bounces, false, _S2143);
                        (&candidate_8)->bounces = _S2144;
                    }
                    else
                    {
                        uint _S2145 = insertBits_0(_S2139, b_10 + 1U, 5U, 5U);
                        uint _S2146 = insertBits_0(_S2145, 2U, 10U, 2U);
                        (&candidate_8)->path = _S2146;
                    }
                    Reservoir _S2147 = withEnd(candidate_8, 0U, b_10, f_15, counts_8);
                    offer(sel_2, _S2147, f_15 * make_float3 (scale_3) / make_float3 (density_12));
                    float _S2148 = survivalProbability(abs_0(throughput_9), density_12);
                    bool _S2149 = b_10 >= last_b_1;
                    if(_S2149)
                    {
                        _S1858 = true;
                    }
                    else
                    {
                        bool _S2150 = _S2148 < 1.0f;
                        if(_S2150)
                        {
                            uint _S2151 = noiseAddress(_S2081, b_10);
                            Random _S2152 = draw(_S2151, 8U);
                            _S1858 = _S2148 < (_S2152.value);
                        }
                        else
                        {
                            _S1858 = false;
                        }
                    }
                    if(_S1858)
                    {
                        _S1445 = int(1);
                        ended_0 = _S1376;
                        spread_2 = _S2114;
                        width_4 = width_9;
                        b_6 = b_10;
                        break;
                    }
                    float _S2153 = density_12 * _S2148;
                    density_12 = _S2153;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S2154 = noiseAddress(_S2081, b_10);
                float3  _S2155 = samplePhase_0(g_in_1, (&ray_4)->unit_direction, _S2154, &phase_pdf_1);
                (&ray_4)->unit_direction = _S2155;
                uint _S2156 = taken(counts_8, 18U);
                float _S2157 = (F32_min((min_pdf_3), (phase_pdf_1)));
                NEEVertex _S2158 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_4)->origin, _S1375, (&ray_4)->origin);
                nee_vertex_2 = _S2158;
                Vertex _S2159 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_6);
                prev_2 = _S2159;
                float _S2160 = (&prev_2)->pdf;
                FKRay _S2161 = ray_4;
                FKHit _S2162 = (fcptTraverseInstanceBVH((_S2161), (true), (4.294967296e+09f), (false), (_S1720), (false)));
                hit_2 = _S2162;
                b_9 = b_10;
                throughput_11 = throughput_9;
                counts_8 = _S2156;
                spread_1 = _S2114;
                width_3 = width_9;
                min_pdf_3 = _S2157;
                diffused_2 = false;
                sky_pdf_2 = _S2160;
            }
            if(_S1445 != int(2))
            {
                spread_1 = spread_2;
                width_3 = width_4;
                b_9 = b_6;
                _S1851 = true;
                break;
            }
            ended_0 = _S1376;
            throughput_9 = throughput_11;
            _S1851 = false;
            break;
        }
        if(_S1851)
        {
            return ended_0;
        }
        if(viewed_2)
        {
            _S1852 = b_9 == b_7;
        }
        else
        {
            _S1852 = false;
        }
        bool _S2163 = ((&hit_2)->instance_index) == 4294967295U;
        if(_S2163)
        {
            bool _S2164 = b_9 > last_b_1;
            if(_S2164)
            {
                is_inside_6 = !straight_0;
            }
            else
            {
                is_inside_6 = false;
            }
            if(is_inside_6)
            {
                return _S1376;
            }
            bool _S2165 = blurs(_S1423, min_pdf_3);
            Reservoir _S2166 = chain_2;
            FKRay _S2167 = ray_4;
            Vertex _S2168 = prev_2;
            NEEVertex _S2169 = nee_vertex_2;
            Shift _S2170 = escape_0(first_r_0, replay_1, _S1387, _S1380, _S1378, _S1381, scale_3, strata_2, &_S2166, chain_throughput_2, b_9, &_S2167, throughput_9, density_12, &_S2168, &_S2169, sky_pdf_2, spectral_weight_2, wavelength_16, counts_8, _S2165, sel_2);
            return _S2170;
        }
        FKHit _S2171 = hit_2;
        uint _S2172 = filling_3;
        float3  _S2173 = scatter_in_1;
        float3  _S2174 = extinction_in_1;
        float3  _S2175 = weight_3;
        float3  _S2176 = glowed_1;
        bool _S2177 = b_9 >= last_b_1;
        float3  _S2178 = _slang_select(_S2177, _S1375,_S2176);
        float3  _S2179 = (&ray_4)->origin + make_float3 (_S2171.distance) * (&ray_4)->unit_direction;
        (&ray_4)->origin = _S2179;
        bool _S2180 = (fcptVaryingUsed());
        if(_S2180)
        {
            _S1853 = _S2172 != 4294967295U;
        }
        else
        {
            _S1853 = false;
        }
        if(_S1853)
        {
            if(_S1674)
            {
                float3  _S2181 = pathColor(throughput_9 * _S2178, spectral_weight_2, wavelength_16);
                float3  _S2182 = _S2181 / make_float3 (density_12);
                float3  _S2183 = sel_2->glow + _S2182;
                sel_2->glow = _S2183;
            }
            else
            {
            }
            float3  _S2184 = throughput_9 * _S2175;
            throughput_11 = _S2184;
        }
        else
        {
            bool _S2185 = any_0(_S2174 > _S1375);
            if(_S2185)
            {
                float3  _S2186 = flightWeight_0(_S2173, _S2174, _S2171.distance, false);
                float3  _S2187 = throughput_9 * _S2186;
                throughput_11 = _S2187;
            }
            else
            {
                throughput_11 = throughput_9;
            }
        }
        float width_10 = width_3 + spread_1 * _S2171.distance;
        viewed_1 = _S1852;
        spread_3 = spread_1;
        width_5 = width_10;
        throughput_5 = throughput_11;
        density_13 = density_12;
        sky_pdf_3 = sky_pdf_2;
        counts_9 = counts_8;
        min_pdf_4 = min_pdf_3;
        diffused_1 = diffused_2;
        uint _S2067 = b_9 + 1U;
        b_7 = _S2067;
        layer_2 = _S2066;
        passed_1 = passes_2;
        passes_1 = false;
        raster_1 = _S1578;
    }
    return _S1376;
}

static __device__ bool seedDomain_0(int2  p_7, uint seed_4, Domain * dom_0)
{
    bool _S2188 = (fcptStoredDomainInitial((p_7), (seed_4), (dom_0)));
    return _S2188;
}

static __device__ Domain Domain_x24init_0(float3  x0_0, float3  x1_0, FKHit * hit_3, float width_11, float spread_5, float2  raster_2)
{
    Domain _S2189;
    (&_S2189)->x0 = x0_0;
    (&_S2189)->x1 = x1_0;
    (&_S2189)->hit = *hit_3;
    (&_S2189)->width = width_11;
    (&_S2189)->spread = spread_5;
    (&_S2189)->raster = raster_2;
    return _S2189;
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
    uint _S2190 = ((p_8.x) >> 11U) | (((p_8.y) >> 11U) << 4U);
    uint _S2191 = 8192U + (k_16 >> 9U) + (_S2190 << 20U);
    uint _S2192 = (fkBlueNoiseSize());
    uint2  _S2193 = noiseOffset(_S2191, _S2192);
    uint2  _S2194 = (p_8 + _S2193) & make_uint2 (2047U);
    return ((_S2194.x) | ((_S2194.y) << 11U)) | ((k_16 & 511U) << 23U);
}

__device__ uint wavelengthStratum(uint pixel_0, uint n_15)
{
    uint _S2195 = stream(pixel_0, 512U);
    return (_S2195 + n_15 * 2654435769U) >> 25U;
}

static __device__ void wave_1(uint path_0, bool resume_1, uint stop_2)
{
    uint2  _S2196 = (fcptRenderSize());
    uint _S2197 = _S2196.x;
    uint _S2198 = path_0 % _S2197;
    int _S2199 = int(_S2198);
    uint _S2200 = path_0 / _S2197;
    int2  _S2201 = make_int2 (_S2199, int(_S2200));
    uint _S2202 = (fcptSamples());
    float _S2203 = 1.0f / float(_S2202);
    Selection _S2204 = (Selection{});
    Selection sel_3 = _S2204;
    (&sel_3)->sums = true;
    float _S2205 = (fcptClampDirect());
    float _S2206 = (fcptClampIndirect());
    float2  _S2207 = make_float2 (_S2205, _S2206);
    uint _S2208 = (fcptSamples());
    float2  _S2209 = _S2207 / make_float2 (float(_S2208));
    (&sel_3)->clamps = _S2209;
    Reservoir _S2210 = (Reservoir{});
    Reservoir r_5 = _S2210;
    float3  _S2211 = make_float3 (0.0f);
    float2  _S2212 = make_float2 (0.0f);
    FKHit _S2213 = Hit_x24init_0(_S2212, 0U, 0U, 0U, 0.0f);
    Domain _S2214 = Domain_x24init_0(_S2211, _S2211, &_S2213, 0.0f, 0.0f, _S2212);
    Domain dom_1 = _S2214;
    WaveState_0 _S2215 = noWave_0();
    WaveState_0 wave_2 = _S2215;
    if(resume_1)
    {
        fcptWaveLoad((path_0), (&wave_2));
        (&sel_3)->color = (&wave_2)->color_5;
        (&sel_3)->glow = (&wave_2)->glow_0;
        (&r_5)->seed = (&wave_2)->seed_3;
        (&r_5)->path = (&wave_2)->rpath_0;
    }
    else
    {
        bool _S2216 = (fcptCurrentDomain((_S2201), (&dom_1)));
        bool _S2217 = !_S2216;
        if(_S2217)
        {
            fcptWaveSave((path_0), (wave_2), (4294967295U));
            return;
        }
        uint _S2218 = (fcptFrame());
        uint _S2219 = (fcptSamples());
        uint _S2220 = _S2218 * _S2219;
        uint2  _S2221 = make_uint2 ((uint)_S2201.x, (uint)_S2201.y);
        uint _S2222 = noiseOrigin(_S2221, _S2220);
        (&r_5)->seed = _S2222;
        uint _S2223 = insertBits_0(0U, 1U, 24U, 1U);
        uint _S2224 = wavelengthStratum(path_0, _S2220);
        uint _S2225 = insertBits_0(_S2223, _S2224, 25U, 7U);
        (&r_5)->path = _S2225;
        bool _S2226 = seedDomain_0(_S2201, (&r_5)->seed, &dom_1);
        bool _S2227 = !_S2226;
        if(_S2227)
        {
            float3  _S2228 = (fcptMissed((_S2201), (dom_1), (_S2203)));
            fcptAddColor((_S2201), (make_float4 (_S2228.x, _S2228.y, _S2228.z, 1.0f)));
            fcptWaveSave((path_0), (wave_2), (4294967295U));
            return;
        }
    }
    uint _S2229 = _slang_select(resume_1, (U32_max((stop_2), ((&wave_2)->b_4 + 1U))),stop_2);
    (&wave_2)->stop_1 = _S2229;
    (&wave_2)->resume_0 = resume_1;
    (&wave_2)->suspended_0 = false;
    Domain _S2230 = dom_1;
    Reservoir _S2231 = r_5;
    Shift _S2232 = walkPaths_0(&_S2230, &_S2231, false, _S2203, &sel_3, &wave_2);
    bool _S2233 = (&wave_2)->suspended_0;
    if(_S2233)
    {
        (&wave_2)->color_5 = (&sel_3)->color;
        (&wave_2)->glow_0 = (&sel_3)->glow;
        (&wave_2)->seed_3 = (&r_5)->seed;
        (&wave_2)->rpath_0 = (&r_5)->path;
        uint _S2234 = (fcptWaveKey(((&wave_2)->hit_1)));
        fcptWaveSave((path_0), (wave_2), (_S2234));
        return;
    }
    uint _S2235 = (fcptSamples());
    fcptAddColor((_S2201), (make_float4 (((&sel_3)->glow / make_float3 (float(_S2235)) + (&sel_3)->color).x, ((&sel_3)->glow / make_float3 (float(_S2235)) + (&sel_3)->color).y, ((&sel_3)->glow / make_float3 (float(_S2235)) + (&sel_3)->color).z, 1.0f)));
    fcptWaveSave((path_0), (wave_2), (4294967295U));
    return;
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
    Random _S2236 = pcg(state_4);
    Random _S2237 = pcg(_S2236.state);
    float _S2238 = 6.28318548202514648f * _S2236.value;
    float _S2239 = (F32_sqrt((-2.0f * clamp_0((F32_log((_S2237.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S2237.state, _S2239 * (F32_cos((_S2238))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_5, float3  value_2)
{
    RandomSphere _S2240;
    (&_S2240)->state = state_5;
    (&_S2240)->value = value_2;
    return _S2240;
}

__device__ RandomSphere random_sphere(uint state_6)
{
    Random _S2241 = normal_distribution(state_6);
    Random _S2242 = normal_distribution(_S2241.state);
    Random _S2243 = normal_distribution(_S2242.state);
    float3  _S2244 = make_float3 (_S2241.value, _S2242.value, _S2243.value);
    float3  _S2245 = ((((_S2244)) * make_float3(rnorm3df(((_S2244)).x, ((_S2244)).y, ((_S2244)).z))));
    return RandomSphere_x24init_0(_S2243.state, _S2245);
}

__device__ float3  worldToTangent(float3  v_17, float3  n_16)
{
    float3  a_8 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S2246 = (F32_abs((dot_0(n_16, a_8)))) > 0.9999847412109375f;
    float3  a_9;
    if(_S2246)
    {
        float3  _S2247 = make_float3 (1.0f, 0.0f, 0.0f);
        a_9 = _S2247;
    }
    else
    {
        a_9 = a_8;
    }
    float3  _S2248 = cross_0(n_16, a_9);
    float3  _S2249 = ((((_S2248)) * make_float3(rnorm3df(((_S2248)).x, ((_S2248)).y, ((_S2248)).z))));
    float3  _S2250 = cross_0(n_16, _S2249);
    return make_float3 (dot_0(v_17, _S2249), dot_0(v_17, n_16), dot_0(v_17, _S2250));
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_17)
{
    float3  t_4;
    float3  _S2251 = p1_0 - p0_0;
    float3  _S2252 = p2_0 - p0_0;
    float2  _S2253 = uv1_0 - uv0_0;
    float2  _S2254 = uv2_0 - uv0_0;
    float _S2255 = _S2253.x;
    float _S2256 = _S2254.y;
    float _S2257 = _S2253.y;
    float _S2258 = _S2254.x;
    float _S2259 = _S2255 * _S2256 - _S2257 * _S2258;
    float _S2260 = 1.0f / _S2259;
    float3  t_5 = (_S2251 * make_float3 (_S2256) - _S2252 * make_float3 (_S2257)) * make_float3 (_S2260);
    float3  _S2261 = (_S2252 * make_float3 (_S2255) - _S2251 * make_float3 (_S2258)) * make_float3 (_S2260);
    for(;;)
    {
        float3  _S2262 = t_5 - n_17 * make_float3 (dot_0(n_17, t_5));
        bool _S2263 = (dot_0(_S2262, _S2262)) > 0.0f;
        if(_S2263)
        {
            float3  _S2264 = ((((_S2262)) * make_float3(rnorm3df(((_S2262)).x, ((_S2262)).y, ((_S2262)).z))));
            t_4 = _S2264;
            break;
        }
        float3  _S2265 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_17);
        float3  _S2266 = ((((_S2265)) * make_float3(rnorm3df(((_S2265)).x, ((_S2265)).y, ((_S2265)).z))));
        t_4 = _S2266;
        break;
    }
    bool _S2267 = (dot_0(cross_0(n_17, t_4), _S2261)) > 0.0f;
    if(_S2267)
    {
        float3  _S2268 = negate_0(t_4);
        t_4 = _S2268;
    }
    float3  _S2269 = cross_0(n_17, t_4);
    return makeMatrix<float, 3, 3> (t_4, _S2269, n_17);
}

__device__ float3  tangentToWorldNormalMap(float3  v_18, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_18, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_5, float3  uvw_0, float3  position_0)
{
    float3  _S2270 = t1_0 - t0_0;
    float3  _S2271 = t2_2 - t0_0;
    float3  _S2272 = t2_2 - t1_0;
    float _S2273 = (F32_min((length_0(_S2270)), ((F32_min((length_0(_S2271)), (length_0(_S2272)))))));
    float3  _S2274 = make_float3 (distance_3(position_0, t0_0), distance_3(position_0, t1_0), distance_3(position_0, t2_2));
    float3  _S2275 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S2276 = dot_0(geometry_n_5, _S2275);
    float3  _S2277 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S2278 = dot_0(geometry_n_5, _S2277);
    float3  _S2279 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S2280 = acos_0(min_1(abs_0(make_float3 (_S2276, _S2278, dot_0(geometry_n_5, _S2279))), make_float3 (1.0f)));
    float3  _S2281 = clamp_1(tan_0(_S2280), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_0(dot_0(_S2274 * _S2281, uvw_0), 0.0f, _S2273 * 0.125f);
}

__device__ bool passesLight(float transmission_2, float3  translucent_1)
{
    bool _S2282 = transmission_2 > 0.0f;
    bool _S2283;
    if(_S2282)
    {
        _S2283 = true;
    }
    else
    {
        float _S2284 = rgb_to_greyscale(translucent_1);
        _S2283 = _S2284 > 0.0f;
    }
    return _S2283;
}

__device__ Weights normalWeights(float3  in_dir_17, float3  n_18, BSDFMaterial material_34, float eta_i_14, float eta_o_13)
{
    float3  _S2285 = negate_0(in_dir_17);
    float _S2286 = sign_0(dot_0(n_18, _S2285));
    float3  _S2287 = n_18 * make_float3 (_S2286);
    CoatFrame _S2288 = coatFrame(material_34, _S2287);
    float3  _S2289 = make_float3 (0.0f);
    bool _S2290 = (material_34.coat) > 0.0f;
    float3  _S2291 = _slang_select(_S2290, _S2288.normal,_S2289);
    AnisotropicFrame _S2292 = anisotropicFrame(material_34, _S2287);
    SheenProfile _S2293 = sheenProfile(_S2285, _S2287, material_34);
    float3  _S2294 = coatSeries(_S2288, material_34);
    Weights _S2295 = lobeWeights(in_dir_17, _S2285, _S2287, _S2287, _S2291, _S2287, _S2291, _S2292, _S2293, _S2288, _S2294, material_34, eta_i_14, eta_o_13);
    return _S2295;
}

__device__ float stratifiedWavelengthU(uint pixel_1, uint n_19, float u_6)
{
    uint _S2296 = wavelengthStratum(pixel_1, n_19);
    return (float(_S2296) + u_6) / 128.0f;
}

__device__ float3  straightThrough(BSDFMaterial material_35)
{
    return make_float3 (material_35.transmission * (1.0f - material_35.metallic)) * sqrt_0(material_35.albedo);
}

__device__ float hairRow(float3  in_dir_18, float3  t_6, float3  out_dir_5, uint p_9, float w_21, float alpha_9, uint nt_0)
{
    uint _S2297 = p_9 % 4U;
    float _S2298 = w_21 * HAIR_WIDTHS_0[_S2297];
    float _S2299 = (F32_asin((clamp_0(dot_0(out_dir_5, t_6), -1.0f, 1.0f)))) - (F32_asin((clamp_0(dot_0(in_dir_18, t_6), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S2297] * alpha_9;
    return ((F32_asinh((_S2299 / _S2298))) / (F32_asinh((3.14159274101257324f / _S2298))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_19, float3  t_7, float3  out_dir_6, uint np_0)
{
    float3  _S2300 = worldToTangent(out_dir_6, t_7);
    float3  _S2301 = worldToTangent(in_dir_19, t_7);
    return (F32_frac((((F32_atan2((_S2300.z), (_S2300.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S2301.z), (1.17549435082228751e-38f - _S2301.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_20, float3  t_8, uint p_10, float row_0, float column_0, float w_22, float alpha_10, uint nt_1, uint np_1)
{
    float3  _S2302 = worldToTangent(in_dir_20, t_8);
    uint _S2303 = p_10 % 4U;
    float _S2304 = w_22 * HAIR_WIDTHS_0[_S2303];
    float _S2305 = (F32_asin((clamp_0(dot_0(in_dir_20, t_8), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S2303] * alpha_10 + _S2304 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S2304))))));
    float _S2306 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S2302.z), (1.17549435082228751e-38f - _S2302.x)));
    float _S2307 = (F32_cos((_S2305)));
    float3  _S2308 = tangentToWorld(make_float3 (_S2307 * (F32_cos((_S2306))), (F32_sin((_S2305))), _S2307 * (F32_sin((_S2306)))), t_8);
    return _S2308;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_20, BSDFMaterial material_36, float coverage_1)
{
    float3  _S2309 = make_float3 (0.0f);
    bool _S2310 = (material_36.ior) == 1.0f;
    float3  through_4;
    if(_S2310)
    {
        float3  _S2311 = straightThrough(material_36);
        through_4 = _S2311;
    }
    else
    {
        through_4 = _S2309;
    }
    CoatFrame _S2312 = coatFrame(material_36, n_20);
    bool _S2313 = (_S2312.ior) > 0.0f;
    if(_S2313)
    {
        float _S2314 = fresnel((F32_abs((dot_0(_S2312.normal, toward_1)))), 1.0f, _S2312.ior);
        float3  _S2315 = mix_0(make_float3 (1.0f), make_float3 (1.0f - _S2314) * material_36.coat_tint, material_36.coat);
        float3  through_5 = through_4 * _S2315;
        through_4 = through_5;
    }
    return through_4 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ SampleBSDF sampleClosures(float3  in_dir_21, float3  n_21, uint offset_7, uint count_8, float wavelength_18, float eta_i_15, float eta_o_14, uint random_init_1)
{
    ClosurePick_0 _S2316 = closuresPick_0(in_dir_21, n_21, offset_7, count_8, wavelength_18, 0.0f, random_init_1);
    float3  _S2317 = make_float3 (0.0f);
    SampleBSDF _S2318 = SampleBSDF_x24init_0(_S2317, _S2317, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S2318;
    bool _S2319 = !((_S2316.total_4) > 0.0f);
    if(_S2319)
    {
        return sample_1;
    }
    SampleBSDF _S2320 = sampleBSDF(in_dir_21, n_21, _S2316.material_26, eta_i_15, eta_o_14, _S2316.facets_4, random_init_1, make_float2 (0.0f));
    sample_1 = _S2320;
    float3  _S2321 = (&sample_1)->throughput * make_float3 (_S2316.total_4);
    (&sample_1)->throughput = _S2321;
    bool _S2322 = count_8 > 1U;
    bool _S2323;
    if(_S2322)
    {
        _S2323 = ((&sample_1)->pdf) > 0.0f;
    }
    else
    {
        _S2323 = false;
    }
    if(_S2323)
    {
        float density_18;
        float3  _S2324 = closuresBSDF(in_dir_21, (&sample_1)->unit_direction, n_21, offset_7, count_8, wavelength_18, 0.0f, 0U, eta_i_15, eta_o_14, (&sample_1)->refracted, random_init_1, &density_18);
        (&sample_1)->pdf = density_18;
    }
    return sample_1;
}

__device__ void offerShifted(Selection * sel_4, Reservoir r_6, Shift shifted_0, float mis_0)
{
    Reservoir candidate_9 = r_6;
    float3  _S2325 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_9)->f = _S2325;
    float _S2326 = r_6.jac * shifted_0.jac;
    (&candidate_9)->jac = _S2326;
    float2  _S2327 = sel_4->clamps;
    float2  _S2328 = _S2327 * make_float2 (mis_0);
    sel_4->clamps = _S2328;
    offer(sel_4, candidate_9, make_float3 (mis_0) * shifted_0.f * make_float3 (r_6.w));
    sel_4->clamps = _S2327;
    return;
}

__device__ Reservoir finalize(Selection sel_5, float c_2)
{
    Reservoir r_7 = sel_5.r;
    float _S2329 = resamplingTarget((&r_7)->f);
    float _S2330 = sel_5.w_sum / _S2329;
    bool _S2331 = _S2329 > 0.0f;
    float _S2332 = _slang_select(_S2331, _S2330,0.0f);
    (&r_7)->w = _S2332;
    (&r_7)->c = c_2;
    return r_7;
}

__device__ float rayLight(FKLight light_5, float4  a_row_0, float4  b_row_0, FKRay ray_5, float max_len_1)
{
    float3  a_10 = float3 {a_row_0.x, a_row_0.y, a_row_0.z};
    float3  _S2333 = float3 {b_row_0.x, b_row_0.y, b_row_0.z};
    bool _S2334 = !((dot_0(a_10, a_10)) > 0.0f);
    bool _S2335;
    if(_S2334)
    {
        _S2335 = (a_row_0.w) > 0.0f;
    }
    else
    {
        _S2335 = false;
    }
    float3  a_11;
    float3  b_11;
    if(_S2335)
    {
        Matrix<float, 3, 3>  _S2336 = softDisk(light_5.position, light_5.variance, ray_5.origin);
        float3  _S2337 = _S2336.rows[int(1)] - _S2336.rows[int(0)];
        float3  _S2338 = _S2336.rows[int(2)] - _S2336.rows[int(0)];
        a_11 = _S2337;
        b_11 = _S2338;
    }
    else
    {
        a_11 = a_10;
        b_11 = _S2333;
    }
    float _S2339 = dot_0(a_11, a_11);
    bool _S2340 = !(_S2339 > 0.0f);
    if(_S2340)
    {
        FKRay _S2341 = ray_5;
        float _S2342 = raySphere_0(light_5.position, light_5.variance, &_S2341, max_len_1);
        return _S2342;
    }
    float3  _S2343 = cross_0(a_11, b_11);
    float _S2344 = dot_0(ray_5.unit_direction, _S2343);
    bool _S2345 = !(_S2344 > 0.0f);
    if(_S2345)
    {
        return 4.294967296e+09f;
    }
    float _S2346 = dot_0(light_5.position - ray_5.origin, _S2343) / _S2344;
    bool _S2347 = _S2346 > 0.0000152587890625f;
    if(_S2347)
    {
        _S2335 = _S2346 < max_len_1;
    }
    else
    {
        _S2335 = false;
    }
    bool _S2348 = !_S2335;
    if(_S2348)
    {
        return 4.294967296e+09f;
    }
    float3  _S2349 = ray_5.origin + make_float3 (_S2346) * ray_5.unit_direction - light_5.position;
    float _S2350 = dot_0(_S2349, a_11) / _S2339;
    float _S2351 = dot_0(_S2349, b_11) / dot_0(b_11, b_11);
    float2  _S2352 = make_float2 (_S2350, _S2351);
    float _S2353 = (F32_max((_S2350 * _S2350), (_S2351 * _S2351)));
    float _S2354 = dot_1(_S2352, _S2352);
    bool _S2355 = (a_row_0.w) > 0.0f;
    float _S2356 = _slang_select(_S2355, _S2354,_S2353);
    bool _S2357 = _S2356 <= 1.0f;
    float _S2358 = _slang_select(_S2357, _S2346,4.294967296e+09f);
    return _S2358;
}

__device__ float3  skyBSDF(float3  in_dir_22, float3  dir_17, FKSurface surface_12, BSDFMaterial material_37, float2  eta_4, bool is_inside_9, Facets facets_9, float pdf_7)
{
    FKSurface _S2359 = surface_12;
    BSDFMaterial _S2360 = material_37;
    Facets _S2361 = facets_9;
    FixedArray<float3 , 6>  terms_8;
    FixedArray<float, 6>  pdfs_10;
    float3  _S2362 = skyLobes_0(in_dir_22, dir_17, &_S2359, &_S2360, eta_4, is_inside_9, &_S2361, pdf_7, 0U, true, &terms_8, &pdfs_10);
    return _S2362;
}

__device__ void wave_hook(uint path_1, bool resume_2, uint stop_3)
{
    wave_1(path_1, resume_2, stop_3);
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
        uint _S2363 = size_1 - 1U;
        uint _S2364 = (x_25 + size_1 / 2U) & _S2363;
        bool _S2365 = i_32 < 2U;
        uint _S2366 = _slang_select(_S2365, x_25,_S2364);
        uint l_5 = _S2366;
        uint r_8 = y_6;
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
            uint _S2367 = hash(((r_8 ^ (t_9 << 16U)) ^ (k_17 << 28U)) ^ ((i_32 & 1U) << 31U));
            uint _S2368 = l_5 ^ (_S2367 & _S2363);
            uint k_18 = k_17 + 1U;
            l_5 = r_8;
            r_8 = _S2368;
            k_17 = k_18;
        }
        uint _S2369 = l_5 + r_8 * size_1;
        uint _S2370 = size_1 * size_1;
        bool _S2371 = _S2370 >= 65536U;
        if(_S2371)
        {
            uint _S2372 = _S2369 / (_S2370 / 65536U);
            ranks_0[i_32] = _S2372;
        }
        else
        {
            uint _S2373 = 65536U / _S2370;
            uint _S2374 = _S2369 * _S2373;
            ranks_0[i_32] = _S2374;
        }
        uint i_33 = i_32 + 1U;
        i_32 = i_33;
    }
    bool _S2375 = (ranks_0[int(0)]) == 65535U;
    bool _S2376;
    if(_S2375)
    {
        _S2376 = (ranks_0[int(1)]) == 65535U;
    }
    else
    {
        _S2376 = false;
    }
    bool _S2377 = (ranks_0[int(2)]) == 65535U;
    bool _S2378;
    if(_S2377)
    {
        _S2378 = (ranks_0[int(3)]) == 65535U;
    }
    else
    {
        _S2378 = false;
    }
    if(_S2376)
    {
        _S2376 = (ranks_0[int(3)]) != 65535U;
    }
    else
    {
        _S2376 = false;
    }
    if(_S2376)
    {
        _S2376 = true;
    }
    else
    {
        if(_S2378)
        {
            _S2376 = (ranks_0[int(1)]) != 65535U;
        }
        else
        {
            _S2376 = false;
        }
    }
    uint _S2379 = ranks_0[int(0)];
    uint _S2380 = ranks_0[int(1)];
    uint _S2381 = ranks_0[int(3)];
    uint _S2382 = _slang_select(_S2376, _S2381,_S2380);
    return _S2379 | (_S2382 << 16U);
}

__device__ uint3  noiseBlock(uint sweep_0, uint colour_0, uint block_0, uint size_2)
{
    uint _S2383 = hash(sweep_0 * 7919U + 1U);
    uint _S2384 = size_2 / 16U;
    uint _S2385 = block_0 % _S2384;
    uint _S2386 = block_0 / _S2384;
    uint _S2387 = _S2386 % _S2384;
    uint _S2388 = block_0 / (_S2384 * _S2384);
    uint3  _S2389 = make_uint3 (_S2385, _S2387, _S2388);
    uint3  _S2390 = make_uint3 (colour_0 & 1U, (colour_0 >> 1U) & 1U, colour_0 >> 2U);
    return _S2389 * make_uint3 (16U) + _S2390 * make_uint3 (8U) + make_uint3 (_S2383 & 7U, (_S2383 >> 3U) & 7U, (_S2383 >> 6U) & 7U);
}

#undef Matrix
