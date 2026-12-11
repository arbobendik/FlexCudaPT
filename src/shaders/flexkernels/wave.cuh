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

__device__ BSDFMaterial blurred(BSDFMaterial material_2, float blur_0)
{
    BSDFMaterial rough_0 = material_2;
    float _S225 = (F32_max((material_2.roughness), (blur_0)));
    (&rough_0)->roughness = _S225;
    float _S226 = (F32_max((material_2.coat_roughness), (blur_0)));
    (&rough_0)->coat_roughness = _S226;
    return rough_0;
}

static __device__ float3  negate_0(float3  x_8)
{
    return - x_8;
}

static __device__ float sign_0(float e_0)
{
    bool _S227 = e_0 < 0.0f;
    float _S228 = _slang_select(_S227, -1.0f,0.0f);
    bool _S229 = e_0 > 0.0f;
    float _S230 = _slang_select(_S229, 1.0f,_S228);
    return _S230;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S231;
    (&_S231)->tangent = tangent_0;
    (&_S231)->alphas = alphas_0;
    return _S231;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_3, float3  n_i_0)
{
    float3  _S232;
    float _S233 = material_3.roughness;
    float _S234 = _S233 * _S233;
    bool _S235 = (material_3.anisotropy) == 0.0f;
    bool _S236;
    if(_S235)
    {
        _S236 = true;
    }
    else
    {
        _S236 = !(_S234 > 0.0f);
    }
    if(_S236)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    for(;;)
    {
        float3  _S237 = material_3.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_3.tangent));
        bool _S238 = (dot_0(_S237, _S237)) > 0.0f;
        if(_S238)
        {
            float3  _S239 = ((((_S237)) * make_float3(rnorm3df(((_S237)).x, ((_S237)).y, ((_S237)).z))));
            _S232 = _S239;
            break;
        }
        float3  _S240 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
        float3  _S241 = ((((_S240)) * make_float3(rnorm3df(((_S240)).x, ((_S240)).y, ((_S240)).z))));
        _S232 = _S241;
        break;
    }
    float _S242 = 6.28318548202514648f * material_3.anisotropic_rotation;
    float _S243 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_3.anisotropy))))));
    float _S244 = 1.0f / _S243;
    bool _S245 = (material_3.anisotropy) < 0.0f;
    float _S246 = _slang_select(_S245, _S244,_S243);
    return AnisotropicFrame_x24init_0(_S232 * make_float3 ((F32_cos((_S242)))) + cross_0(n_i_0, _S232) * make_float3 ((F32_sin((_S242)))), make_float2 (_S234 / _S246, _S234 * _S246));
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
    float3  _S247 = make_float3 (alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z);
    float3  _S248 = ((((_S247)) * make_float3(rnorm3df(((_S247)).x, ((_S247)).y, ((_S247)).z))));
    float _S249 = _S248.x;
    float _S250 = _S248.y;
    float _S251 = _S249 * _S249 + _S250 * _S250;
    float3  _S252 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S253 = make_float3 (- _S250, _S249, 0.0f);
    float _S254 = (rsqrtf((_S251)));
    float3  _S255 = _S253 * make_float3 (_S254);
    bool _S256 = _S251 > 0.0f;
    float3  _S257 = _slang_select(_S256, _S255,_S252);
    float3  _S258 = cross_0(_S248, _S257);
    float _S259 = (F32_sqrt((U1_0)));
    float _S260 = 6.28318548202514648f * U2_0;
    float _S261 = _S259 * (F32_cos((_S260)));
    float t2_0 = _S259 * (F32_sin((_S260)));
    float _S262 = 0.5f * (1.0f + _S248.z);
    float t2_1 = (1.0f - _S262) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S261 * _S261)))))) + _S262 * t2_0;
    float3  _S263 = make_float3 (_S261) * _S257 + make_float3 (t2_1) * _S258;
    float _S264 = unshared_0(_S261);
    float _S265 = unshared_0(_S261);
    float3  _S266 = _S263 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S264 * _S265 - t2_1 * t2_1))))))) * _S248;
    float3  _S267 = make_float3 (alpha_0 * _S266.x, alpha_0 * _S266.y, (F32_max((0.0f), (_S266.z))));
    float3  _S268 = ((((_S267)) * make_float3(rnorm3df(((_S267)).x, ((_S267)).y, ((_S267)).z))));
    return _S268;
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_1, float3  n_i_1, float alpha_1, AnisotropicFrame frame_0, uint * random_state_3, uint first_1)
{
    float2  _S269 = drawPair(*random_state_3, first_1);
    bool _S270 = !((frame_0.alphas.x) > 0.0f);
    float3  tangent_1;
    float2  alphas_1;
    if(_S270)
    {
        float3  a_2 = make_float3 (0.0f, 1.0f, 0.0f);
        bool _S271 = (F32_abs((dot_0(n_i_1, a_2)))) > 0.9999847412109375f;
        if(_S271)
        {
            float3  _S272 = make_float3 (1.0f, 0.0f, 0.0f);
            tangent_1 = _S272;
        }
        else
        {
            tangent_1 = a_2;
        }
        float3  _S273 = cross_0(n_i_1, tangent_1);
        float3  _S274 = ((((_S273)) * make_float3(rnorm3df(((_S273)).x, ((_S273)).y, ((_S273)).z))));
        float2  _S275 = make_float2 (alpha_1);
        tangent_1 = _S274;
        alphas_1 = _S275;
    }
    else
    {
        tangent_1 = frame_0.tangent;
        alphas_1 = frame_0.alphas;
    }
    float3  _S276 = anisotropicLocal(v_1, tangent_1, n_i_1);
    float _S277 = alphas_1.x;
    float _S278 = alphas_1.y;
    float3  _S279 = sampleGGXVNDF(make_float3 (_S277 * _S276.x, _S278 * _S276.y, _S276.z), 1.0f, _S269.x, _S269.y);
    float3  _S280 = make_float3 (_S277 * _S279.x, _S278 * _S279.y, _S279.z);
    float3  _S281 = ((((_S280)) * make_float3(rnorm3df(((_S280)).x, ((_S280)).y, ((_S280)).z))));
    return make_float3 (_S281.x) * tangent_1 + make_float3 (_S281.y) * cross_0(n_i_1, tangent_1) + make_float3 (_S281.z) * n_i_1;
}

struct CoatFrame
{
    float3  normal;
    float alpha;
    float ior;
};

static __device__ CoatFrame CoatFrame_x24init_0(float3  normal_3, float alpha_2, float ior_0)
{
    CoatFrame _S282;
    (&_S282)->normal = normal_3;
    (&_S282)->alpha = alpha_2;
    (&_S282)->ior = ior_0;
    return _S282;
}

__device__ __forceinline__ CoatFrame coatFrame(BSDFMaterial material_4, float3  n_3)
{
    CoatFrame _S283 = CoatFrame_x24init_0(make_float3 (0.0f), 0.0f, 0.0f);
    bool _S284 = (material_4.coat) > 0.0f;
    CoatFrame frame_1;
    if(_S284)
    {
        float3  _S285 = material_4.coat_normal;
        bool _S286 = (dot_0(_S285, _S285)) > 0.0f;
        float3  n_c_0;
        if(_S286)
        {
            float3  _S287 = material_4.coat_normal;
            float3  _S288 = ((((_S287)) * make_float3(rnorm3df(((_S287)).x, ((_S287)).y, ((_S287)).z))));
            n_c_0 = _S288;
        }
        else
        {
            n_c_0 = n_3;
        }
        float _S289 = sign_0(dot_0(n_c_0, n_3));
        float _S290 = material_4.coat_roughness;
        CoatFrame _S291 = CoatFrame_x24init_0(n_c_0 * make_float3 (_S289), _S290 * _S290, (F32_max((material_4.coat_ior), (1.00999999046325684f))));
        frame_1 = _S291;
    }
    else
    {
        frame_1 = _S283;
    }
    return frame_1;
}

__device__ __forceinline__ float3  coatHalf(float3  v_2, CoatFrame coat_frame_0, uint random_state_4)
{
    bool _S292 = !((dot_0(coat_frame_0.normal, v_2)) > 0.0f);
    if(_S292)
    {
        return make_float3 (0.0f);
    }
    uint state_2 = random_state_4;
    float3  _S293 = sampleHalfVector(v_2, coat_frame_0.normal, coat_frame_0.alpha, AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f)), &state_2, 1U);
    return _S293;
}

static __device__ Facets Facets_x24init_0(float3  h_0, float3  coat_h_0)
{
    Facets _S294;
    (&_S294)->h = h_0;
    (&_S294)->coat_h = coat_h_0;
    return _S294;
}

__device__ __forceinline__ Facets drawFacets(float3  in_dir_0, float3  n_4, BSDFMaterial material_5, uint random_state_5)
{
    float3  _S295 = negate_0(in_dir_0);
    float _S296 = sign_0(dot_0(n_4, _S295));
    float3  _S297 = n_4 * make_float3 (_S296);
    uint state_3 = random_state_5;
    float _S298 = material_5.roughness;
    float _S299 = _S298 * _S298;
    AnisotropicFrame _S300 = anisotropicFrame(material_5, _S297);
    float3  _S301 = sampleHalfVector(_S295, _S297, _S299, _S300, &state_3, 0U);
    CoatFrame _S302 = coatFrame(material_5, _S297);
    float3  _S303 = coatHalf(_S295, _S302, random_state_5);
    return Facets_x24init_0(_S301, _S303);
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S304;
    (&_S304)->on = on_0;
    (&_S304)->albedo = albedo_0;
    return _S304;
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
    SheenProfile _S305 = SheenProfile_x24init_0(false, 0.0f);
    float _S306 = rgb_to_greyscale(material_6.sheen);
    bool _S307 = _S306 > 0.0f;
    SheenProfile profile_0;
    if(_S307)
    {
        float _S308 = clamp_0((F32_sqrt(((F32_max((dot_0(n_i_2, v_3)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S309 = (U32_min((uint(_S308)), (22U)));
        float _S310 = (F32_sqrt((0.05000000074505806f)));
        float _S311 = (F32_sqrt((0.00999999977648258f)));
        bool _S312 = (material_6.velvet) > 0.0f;
        float _S313 = _slang_select(_S312, _S311,_S310);
        float _S314 = (clamp_0((F32_sqrt(((F32_max((material_6.sheen_roughness), (0.0f)))))), _S313, 1.0f) - _S313) / (1.0f - _S313) * 23.0f;
        uint _S315 = (U32_min((uint(_S314)), (22U)));
        uint _S316 = _S309 * 24U + _S315;
        float _S317 = _S308 - float(_S309);
        float _S318 = _S314 - float(_S315);
        if(_S312)
        {
            uint _S319 = _S316 + 24U;
            float _S320 = VELVET_ALBEDO_0[_S316] + (VELVET_ALBEDO_0[_S319] - VELVET_ALBEDO_0[_S316]) * _S317;
            uint _S321 = _S316 + 1U;
            float _S322 = VELVET_ALBEDO_0[_S321] + (VELVET_ALBEDO_0[_S319 + 1U] - VELVET_ALBEDO_0[_S321]) * _S317;
            SheenProfile _S323 = SheenProfile_x24init_0(true, _S320 + (_S322 - _S320) * _S318);
            profile_0 = _S323;
        }
        else
        {
            uint _S324 = _S316 + 24U;
            float _S325 = SHEEN_ALBEDO_0[_S316] + (SHEEN_ALBEDO_0[_S324] - SHEEN_ALBEDO_0[_S316]) * _S317;
            uint _S326 = _S316 + 1U;
            float _S327 = SHEEN_ALBEDO_0[_S326] + (SHEEN_ALBEDO_0[_S324 + 1U] - SHEEN_ALBEDO_0[_S326]) * _S317;
            SheenProfile _S328 = SheenProfile_x24init_0(true, (F32_exp((_S325 + (_S327 - _S325) * _S318))));
            profile_0 = _S328;
        }
    }
    else
    {
        profile_0 = _S305;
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
    float3  _S329 = make_float3 (0.0f);
    bool _S330 = (coat_frame_1.ior) > 0.0f;
    float3  series_0;
    if(_S330)
    {
        float _S331 = coat_frame_1.ior * coat_frame_1.ior;
        float _S332 = _S331 * _S331;
        float _S333 = coat_frame_1.ior - 1.0f;
        float _S334 = coat_frame_1.ior + 1.0f;
        float _S335 = _S331 - 1.0f;
        float _S336 = _S331 + 1.0f;
        float _S337 = _S332 - 1.0f;
        float _S338 = _S336 * _S337;
        float _S339 = 0.5f + _S333 * (3.0f * coat_frame_1.ior + 1.0f) / (6.0f * _S334 * _S334) + _S331 * _S335 * _S335 / (_S336 * _S336 * _S336) * (F32_log((_S333 / _S334))) - 2.0f * _S331 * coat_frame_1.ior * (_S331 + 2.0f * coat_frame_1.ior - 1.0f) / _S338 + 8.0f * _S332 * (_S332 + 1.0f) / (_S338 * _S337) * (F32_log((coat_frame_1.ior)));
        float _S340 = 1.0f - (1.0f - _S339) / _S331;
        float3  _S341 = make_float3 (1.0f) - material_7.albedo;
        float3  _S342 = clamp_1(material_7.albedo + _S341 / make_float3 (21.0f) - (make_float3 (1.0f) - material_7.specular_tint) * (material_7.albedo + _S341 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S329, make_float3 (1.0f));
        float3  _S343 = mix_0(material_7.albedo, _S342, material_7.metallic);
        float3  _S344 = material_7.coat_tint;
        float3  _S345 = _S344 * _S344 * make_float3 (1.0f - _S340) / (make_float3 (1.0f) - _S343 * make_float3 (_S340));
        series_0 = _S345;
    }
    else
    {
        series_0 = _S329;
    }
    return series_0;
}

__device__ __forceinline__ float3  reflectedHalf(float3  in_dir_1, float3  out_dir_0)
{
    float3  _S346 = negate_0(in_dir_1);
    float3  _S347 = _S346 + out_dir_0;
    float3  _S348 = ((((_S347)) * make_float3(rnorm3df(((_S347)).x, ((_S347)).y, ((_S347)).z))));
    return _S348;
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
    float _S349 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S350 = eta_i_0 / eta_o_0 * _S349;
    bool _S351 = _S350 < 1.0f;
    float kr_0;
    if(_S351)
    {
        float _S352 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S350 * _S350))))));
        bool _S353 = eta_i_0 == eta_o_0;
        float _S354 = _slang_select(_S353, cos_theta_0,_S352);
        float _S355 = eta_o_0 * cos_theta_0;
        float _S356 = eta_i_0 * _S354;
        float _S357 = (_S355 - _S356) / (_S355 + _S356);
        float _S358 = eta_i_0 * cos_theta_0;
        float _S359 = eta_o_0 * _S354;
        float _S360 = (_S358 - _S359) / (_S358 + _S359);
        float _S361 = (_S357 * _S357 + _S360 * _S360) / 2.0f;
        kr_0 = _S361;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

static __device__ float3  refract_0(float3  i_4, float3  n_5, float eta_0)
{
    float _S362 = dot_0(n_5, i_4);
    float _S363 = 1.0f - eta_0 * eta_0 * (1.0f - _S362 * _S362);
    if(_S363 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_4 - make_float3 (eta_0 * _S362 + (F32_sqrt((_S363)))) * n_5;
}

static __device__ float3  reflect_0(float3  i_5, float3  n_6)
{
    return i_5 - make_float3 (2.0f * dot_0(n_6, i_5)) * n_6;
}

__device__ float anisotropicG1(float3  w_1, float2  alphas_2)
{
    float _S364 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S364 / (_S364 + length_0(make_float3 (alphas_2.x * w_1.x, alphas_2.y * w_1.y, _S364)));
}

__device__ float smithG1(float alpha_3, float n_dot_x_0)
{
    bool _S365 = !(alpha_3 > 0.0f);
    if(_S365)
    {
        return 1.0f;
    }
    float _S366 = alpha_3 * alpha_3;
    return 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S366 + (1.0f - _S366) * n_dot_x_0 * n_dot_x_0))));
}

__device__ float maskingG1(float3  l_0, float3  n_i_3, float side_0, float alpha_4, AnisotropicFrame frame_2)
{
    bool _S367 = (frame_2.alphas.x) > 0.0f;
    if(_S367)
    {
        float3  _S368 = anisotropicLocal(l_0, frame_2.tangent, n_i_3 * make_float3 (side_0));
        float _S369 = anisotropicG1(_S368, frame_2.alphas);
        return _S369;
    }
    float _S370 = smithG1(alpha_4, (F32_max((side_0 * dot_0(n_i_3, l_0)), (0.0f))));
    return _S370;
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
    HalfTerms_0 _S371;
    (&_S371)->v_dot_h_0 = v_dot_h_1;
    (&_S371)->refracted_1 = refracted_2;
    (&_S371)->F_dielectric_0 = F_dielectric_1;
    (&_S371)->G1_l_0 = G1_l_1;
    return _S371;
}

struct CoatLayer_0
{
    float3  coat_0;
    float3  up_0;
    float3  through_0;
};

static __device__ CoatLayer_0 CoatLayer_x24init_0(float3  coat_1, float3  up_1, float3  through_1)
{
    CoatLayer_0 _S372;
    (&_S372)->coat_0 = coat_1;
    (&_S372)->up_0 = up_1;
    (&_S372)->through_0 = through_1;
    return _S372;
}

__device__ __forceinline__ float coatFresnel(float3  in_dir_2, float3  v_4, float3  coat_h_1, CoatFrame coat_frame_2, float eta_i_1, bool behind_0)
{
    float _S373 = dot_0(coat_frame_2.normal, reflect_0(in_dir_2, coat_h_1));
    float _S374 = (F32_abs((dot_0(v_4, coat_h_1))));
    float _S375 = eta_i_1 / coat_frame_2.ior * (F32_sqrt(((F32_max((1.0f - _S374 * _S374), (0.0f))))));
    float _S376 = (F32_sqrt(((F32_max((1.0f - _S375 * _S375), (0.0f))))));
    float _S377 = _slang_select(behind_0, _S376,_S374);
    float _S378 = _slang_select(behind_0, coat_frame_2.ior,1.0f);
    float _S379 = _slang_select(behind_0, 1.0f,coat_frame_2.ior);
    float _S380 = fresnel(_S377, _S378, _S379);
    float _S381 = smithG1(coat_frame_2.alpha, _S373);
    float _S382 = _S380 * _S381;
    bool _S383 = _S373 > 0.0f;
    float _S384 = _slang_select(_S383, _S382,0.0f);
    return _S384;
}

static __device__ Weights Weights_x24init_0(float v_dot_h_2, float3  refracted_3, float3  F_0, float reflect_weight_0, float3  diffuse_weight_0, float3  refract_weight_0, float p_diffuse_0, float p_reflect_0, float p_refract_0, float p_sheen_velvet_0, float p_toon_0, float3  sheen_0, float3  toon_0, float3  coat_2, float p_coat_0, float translucent_share_0)
{
    Weights _S385;
    (&_S385)->v_dot_h = v_dot_h_2;
    (&_S385)->refracted = refracted_3;
    (&_S385)->F = F_0;
    (&_S385)->reflect_weight = reflect_weight_0;
    (&_S385)->diffuse_weight = diffuse_weight_0;
    (&_S385)->refract_weight = refract_weight_0;
    (&_S385)->p_diffuse = p_diffuse_0;
    (&_S385)->p_reflect = p_reflect_0;
    (&_S385)->p_refract = p_refract_0;
    (&_S385)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S385)->p_toon = p_toon_0;
    (&_S385)->sheen = sheen_0;
    (&_S385)->toon = toon_0;
    (&_S385)->coat = coat_2;
    (&_S385)->p_coat = p_coat_0;
    (&_S385)->translucent_share = translucent_share_0;
    return _S385;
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
    float _S386 = rgb_to_greyscale(material_8.translucent);
    float _S387 = rgb_to_greyscale(material_8.albedo);
    float _S388 = _S386 / (_S387 + _S386);
    bool _S389 = _S386 > 0.0f;
    float _S390 = _slang_select(_S389, _S388,0.0f);
    return _S390;
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_3, float3  v_5, float3  n_i_4, float3  h_1, float3  coat_h_2, float3  ggx_n_0, float3  coat_n_0, AnisotropicFrame frame_3, SheenProfile sheen_profile_0, CoatFrame coat_frame_3, float3  coat_series_0, BSDFMaterial material_9, float eta_i_2, float eta_o_1)
{
    float _S391 = (F32_min(((F32_sqrt((material_9.specular_level))) * (F32_abs((eta_i_2 - eta_o_1))) / (eta_i_2 + eta_o_1)), (0.9999847412109375f)));
    float _S392 = _S391 * _S391;
    float _S393 = (1.0f + _S391) / (1.0f - _S391);
    float3  _S394 = make_float3 (1.0f);
    float3  _S395 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  scale_0;
    if(sheen_profile_0.on)
    {
        float _S396 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S397 = make_float3 (1.0f) - material_9.sheen * make_float3 (_S396);
        float _S398 = rgb_to_greyscale(material_9.sheen);
        float _S399 = _S398 * _S396;
        float3  _S400 = material_9.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S399;
        sheen_1 = _S400;
        scale_0 = _S397;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S395;
        scale_0 = _S394;
    }
    float _S401 = (F32_abs((material_9.toon.x)));
    bool _S402 = _S401 > 0.0f;
    float toon_component_0;
    float3  toon_1;
    if(_S402)
    {
        float _S403 = (F32_min((_S401), (1.0f)));
        float3  scale_1 = scale_0 * make_float3 (1.0f - _S403);
        float _S404 = rgb_to_greyscale(material_9.albedo);
        float _S405 = _S403 * _S404;
        float3  _S406 = make_float3 (_S403) * material_9.albedo;
        toon_component_0 = _S405;
        toon_1 = _S406;
        scale_0 = scale_1;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S395;
    }
    bool _S407 = (material_9.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S407)
    {
        float _S408 = frame_3.alphas.x;
        float _S409 = (F32_sqrt(((F32_min((_S408), (frame_3.alphas.y))))));
        bool _S410 = _S408 > 0.0f;
        float _S411 = _slang_select(_S410, _S409,material_9.roughness);
        float _S412 = _S411 * _S411;
        float _S413 = (F32_pow((_S412), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S412) / (1.0f + 1.28094995021820068f * _S412);
        bool _S414 = _S412 > 0.0f;
        float _S415 = _slang_select(_S414, _S413,0.0f);
        float _S416 = clamp_0(dot_0(n_i_4, v_5), 0.0f, 1.0f);
        float _S417 = _S412 * _S411;
        float _S418 = (F32_min((1.00064504146575928f - _S411 * (0.00375499995425344f + _S416 * (-0.04133399948477745f + _S416 * (-0.90938502550125122f + _S416 * 0.35275399684906006f))) - _S412 * (0.27602800726890564f + _S416 * (1.27023398876190186f + _S416 * 0.04740000143647194f)) - _S417 * (0.31452900171279907f - _S416 * 0.34830701351165771f) + _S417 * _S411 * 0.27229699492454529f), (1.0f)));
        float3  _S419 = make_float3 (1.0f) - material_9.albedo;
        float3  _S420 = clamp_1(material_9.albedo + _S419 / make_float3 (21.0f) - (make_float3 (1.0f) - material_9.specular_tint) * (material_9.albedo + _S419 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S395, _S394);
        float3  _S421 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - _S420 * make_float3 (_S415)), make_float3 (1.0f / (F32_max((_S418), (0.0000152587890625f)))));
        rebounce_0 = _S421;
    }
    else
    {
        rebounce_0 = _S394;
    }
    float _S422 = dot_0(h_1, v_5);
    float _S423 = (F32_abs((_S422)));
    bool _S424 = eta_i_2 > eta_o_1;
    float _S425 = _slang_select(_S424, _S393,1.0f);
    float _S426 = _slang_select(_S424, 1.0f,_S393);
    float _S427 = fresnel(_S423, _S425, _S426);
    float _S428 = eta_i_2 * eta_i_2;
    float _S429 = eta_o_1 * eta_o_1;
    bool _S430 = (_S428 * (1.0f - _S422 * _S422)) >= _S429;
    float3  _S431 = material_9.specular_tint * make_float3 (_S392);
    float3  _S432 = make_float3 (1.0f) - _S431;
    float _S433 = 1.0f - _S392;
    float3  _S434 = _S431 + _S432 * make_float3 (_S427 - _S392) / make_float3 (_S433);
    float3  _S435 = _slang_select(_S430, _S394,_S434);
    bool _S436 = (material_9.transmission) > 0.0f;
    bool _S437;
    if(_S436)
    {
        _S437 = !_S430;
    }
    else
    {
        _S437 = false;
    }
    float3  refracted_4;
    if(_S437)
    {
        float _S438 = eta_i_2 / eta_o_1;
        float3  _S439 = refract_0(in_dir_3, h_1, _S438);
        float3  _S440 = ((((_S439)) * make_float3(rnorm3df(((_S439)).x, ((_S439)).y, ((_S439)).z))));
        refracted_4 = _S440;
    }
    else
    {
        refracted_4 = _S395;
    }
    float _S441 = 1.0f - material_9.metallic;
    float _S442 = (1.0f - material_9.transmission) * _S441;
    bool _S443 = _S442 > 0.0f;
    float G1_l_2;
    if(_S443)
    {
        float _S444 = material_9.roughness;
        float _S445 = maskingG1(reflect_0(in_dir_3, h_1), n_i_4, 1.0f, _S444 * _S444, frame_3);
        G1_l_2 = _S445;
    }
    else
    {
        G1_l_2 = 0.0f;
    }
    HalfTerms_0 _S446 = HalfTerms_x24init_0(_S422, refracted_4, _S435, G1_l_2);
    CoatLayer_0 _S447 = CoatLayer_x24init_0(_S395, _S394, _S394);
    bool _S448 = (dot_0(coat_h_2, coat_h_2)) > 0.0f;
    CoatLayer_0 layer_0;
    if(_S448)
    {
        float _S449 = coatFresnel(in_dir_3, v_5, coat_h_2, coat_frame_3, eta_i_2, _S424);
        float _S450 = material_9.coat * _S449;
        float3  _S451 = material_9.coat_tint;
        float3  _S452 = _S451 * _S451;
        float3  _S453 = _slang_select(_S424, _S452,_S394);
        float3  _S454 = make_float3 (_S450) * _S453;
        float _S455 = 1.0f - _S449;
        bool _S456 = !_S424;
        float3  _S457 = _slang_select(_S456, coat_series_0,_S394);
        float3  _S458 = mix_0(_S394, make_float3 (_S455) * _S457, material_9.coat);
        float3  _S459 = mix_0(_S394, make_float3 (_S455) * material_9.coat_tint, material_9.coat);
        CoatLayer_0 _S460 = CoatLayer_x24init_0(_S454, _S458, _S459);
        layer_0 = _S460;
    }
    else
    {
        layer_0 = _S447;
    }
    float3  _S461 = scale_0 * layer_0.coat_0;
    float _S462 = rgb_to_greyscale(_S461);
    float3  F_metal_0;
    if(_S407)
    {
        float _S463 = (F32_min(((F32_abs((_S446.v_dot_h_0)))), (1.0f)));
        float _S464 = 1.0f - _S463;
        float _S465 = _S464 * _S464;
        float3  _S466 = make_float3 (1.0f) - material_9.albedo;
        float3  _S467 = material_9.albedo + _S466 * make_float3 (0.46266436576843262f);
        float3  _S468 = clamp_1(material_9.albedo + _S466 * make_float3 (_S465) * make_float3 (_S465) * make_float3 (_S464) - (make_float3 (1.0f) - material_9.specular_tint) * _S467 * make_float3 (_S463) * make_float3 (_S465) * make_float3 (_S465) * make_float3 (_S465) * make_float3 (17.65138435363769531f), _S395, _S394);
        F_metal_0 = _S468;
    }
    else
    {
        F_metal_0 = _S395;
    }
    float3  _S469 = mix_0(_S446.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
    CoatLayer_0 _S470 = layer_0;
    float3  F_1 = _S469 * scale_0 * layer_0.up_0;
    float _S471 = rgb_to_greyscale(F_1);
    float3  _S472 = make_float3 (_S442) * (make_float3 (1.0f) - _S446.F_dielectric_0 * make_float3 (_S446.G1_l_0)) * scale_0;
    float3  _S473 = _S472 * _S470.up_0;
    float _S474 = material_9.transmission * _S441;
    float3  _S475 = make_float3 (_S474) * (make_float3 (1.0f) - _S446.F_dielectric_0) * scale_0;
    CoatLayer_0 _S476 = layer_0;
    float3  _S477 = _S475 * layer_0.through_0;
    float _S478 = (F32_max((_S471), (0.0f)));
    float _S479 = rgb_to_greyscale(_S473);
    float _S480 = (F32_max((_S479), (0.0f)));
    float _S481 = rgb_to_greyscale(_S477);
    float _S482 = length_0(_S446.refracted_1);
    float _S483 = sign_0(_S482);
    float _S484 = (F32_max((_S481 * _S483), (0.0f)));
    float _S485 = _S478 + _S480 + _S484 + toon_component_0 + _S462;
    float _S486 = (F32_min((sheen_component_0), (1.0f)));
    bool _S487 = sheen_component_0 > 0.0f;
    if(_S487)
    {
        _S437 = !(_S485 > 0.0f);
    }
    else
    {
        _S437 = false;
    }
    float _S488 = _slang_select(_S437, 1.0f,_S486);
    float _S489 = (1.0f - _S488) / (F32_max((_S485), (0.0000152587890625f)));
    float _S490 = _S480 * _S489;
    float _S491 = _S478 * _S489;
    float _S492 = _S484 * _S489;
    Weights _S493 = Weights_x24init_0(_S446.v_dot_h_0, _S446.refracted_1, F_1, 1.0f, _S473, _S477, _S490, _S491, _S492, _S488, toon_component_0 * _S489, sheen_1, toon_1, _S461, _S462 * _S489, 0.0f);
    bool _S494 = any_0(ggx_n_0 != h_1);
    Weights leaving_0;
    if(_S494)
    {
        float _S495 = dot_0(ggx_n_0, v_5);
        float _S496 = (F32_abs((_S495)));
        float _S497 = _slang_select(_S424, _S393,1.0f);
        float _S498 = _slang_select(_S424, 1.0f,_S393);
        float _S499 = fresnel(_S496, _S497, _S498);
        bool _S500 = (_S428 * (1.0f - _S495 * _S495)) >= _S429;
        float3  _S501 = _S431 + _S432 * make_float3 (_S499 - _S392) / make_float3 (_S433);
        float3  _S502 = _slang_select(_S500, _S394,_S501);
        if(_S436)
        {
            _S437 = !_S500;
        }
        else
        {
            _S437 = false;
        }
        if(_S437)
        {
            float _S503 = eta_i_2 / eta_o_1;
            float3  _S504 = refract_0(in_dir_3, ggx_n_0, _S503);
            float3  _S505 = ((((_S504)) * make_float3(rnorm3df(((_S504)).x, ((_S504)).y, ((_S504)).z))));
            refracted_4 = _S505;
        }
        else
        {
            refracted_4 = _S395;
        }
        if(_S443)
        {
            float _S506 = material_9.roughness;
            float _S507 = maskingG1(reflect_0(in_dir_3, ggx_n_0), n_i_4, 1.0f, _S506 * _S506, frame_3);
            G1_l_2 = _S507;
        }
        else
        {
            G1_l_2 = 0.0f;
        }
        HalfTerms_0 _S508 = HalfTerms_x24init_0(_S495, refracted_4, _S502, G1_l_2);
        float _S509 = rgb_to_greyscale(_S461);
        if(_S407)
        {
            float _S510 = (F32_min(((F32_abs((_S508.v_dot_h_0)))), (1.0f)));
            float _S511 = 1.0f - _S510;
            float _S512 = _S511 * _S511;
            float3  _S513 = make_float3 (1.0f) - material_9.albedo;
            float3  _S514 = material_9.albedo + _S513 * make_float3 (0.46266436576843262f);
            float3  _S515 = clamp_1(material_9.albedo + _S513 * make_float3 (_S512) * make_float3 (_S512) * make_float3 (_S511) - (make_float3 (1.0f) - material_9.specular_tint) * _S514 * make_float3 (_S510) * make_float3 (_S512) * make_float3 (_S512) * make_float3 (_S512) * make_float3 (17.65138435363769531f), _S395, _S394);
            F_metal_0 = _S515;
        }
        else
        {
            F_metal_0 = _S395;
        }
        float3  _S516 = mix_0(_S508.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
        float3  F_2 = _S516 * scale_0 * _S470.up_0;
        float _S517 = rgb_to_greyscale(F_2);
        float3  _S518 = make_float3 (_S442) * (make_float3 (1.0f) - _S508.F_dielectric_0 * make_float3 (_S508.G1_l_0)) * scale_0 * _S470.up_0;
        float3  _S519 = make_float3 (_S474) * (make_float3 (1.0f) - _S508.F_dielectric_0) * scale_0 * _S476.through_0;
        float _S520 = (F32_max((_S517), (0.0f)));
        float _S521 = rgb_to_greyscale(_S518);
        float _S522 = (F32_max((_S521), (0.0f)));
        float _S523 = rgb_to_greyscale(_S519);
        float _S524 = sign_0(length_0(_S508.refracted_1));
        float _S525 = (F32_max((_S523 * _S524), (0.0f)));
        float _S526 = _S520 + _S522 + _S525 + toon_component_0 + _S509;
        if(_S487)
        {
            _S437 = !(_S526 > 0.0f);
        }
        else
        {
            _S437 = false;
        }
        float _S527 = _slang_select(_S437, 1.0f,_S486);
        float _S528 = (1.0f - _S527) / (F32_max((_S526), (0.0000152587890625f)));
        float _S529 = _S522 * _S528;
        float _S530 = _S520 * _S528;
        float _S531 = _S525 * _S528;
        Weights _S532 = Weights_x24init_0(_S508.v_dot_h_0, _S508.refracted_1, F_2, 1.0f, _S518, _S519, _S529, _S530, _S531, _S527, toon_component_0 * _S528, sheen_1, toon_1, _S461, _S509 * _S528, 0.0f);
        leaving_0 = _S532;
    }
    else
    {
        leaving_0 = _S493;
    }
    bool _S533 = any_0(coat_n_0 != coat_h_2);
    if(_S533)
    {
        _S437 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
    }
    else
    {
        _S437 = false;
    }
    Weights coated_0;
    if(_S437)
    {
        bool _S534 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
        if(_S534)
        {
            float _S535 = coatFresnel(in_dir_3, v_5, coat_n_0, coat_frame_3, eta_i_2, _S424);
            float _S536 = material_9.coat * _S535;
            float3  _S537 = material_9.coat_tint;
            float3  _S538 = _S537 * _S537;
            float3  _S539 = _slang_select(_S424, _S538,_S394);
            float3  _S540 = make_float3 (_S536) * _S539;
            float _S541 = 1.0f - _S535;
            bool _S542 = !_S424;
            float3  _S543 = _slang_select(_S542, coat_series_0,_S394);
            float3  _S544 = mix_0(_S394, make_float3 (_S541) * _S543, material_9.coat);
            float3  _S545 = mix_0(_S394, make_float3 (_S541) * material_9.coat_tint, material_9.coat);
            CoatLayer_0 _S546 = CoatLayer_x24init_0(_S540, _S544, _S545);
            layer_0 = _S546;
        }
        else
        {
            layer_0 = _S447;
        }
        float3  _S547 = scale_0 * layer_0.coat_0;
        float _S548 = rgb_to_greyscale(_S547);
        if(_S407)
        {
            float _S549 = (F32_min(((F32_abs((_S446.v_dot_h_0)))), (1.0f)));
            float _S550 = 1.0f - _S549;
            float _S551 = _S550 * _S550;
            float3  _S552 = make_float3 (1.0f) - material_9.albedo;
            float3  _S553 = material_9.albedo + _S552 * make_float3 (0.46266436576843262f);
            float3  _S554 = clamp_1(material_9.albedo + _S552 * make_float3 (_S551) * make_float3 (_S551) * make_float3 (_S550) - (make_float3 (1.0f) - material_9.specular_tint) * _S553 * make_float3 (_S549) * make_float3 (_S551) * make_float3 (_S551) * make_float3 (_S551) * make_float3 (17.65138435363769531f), _S395, _S394);
            F_metal_0 = _S554;
        }
        else
        {
            F_metal_0 = _S395;
        }
        float3  _S555 = mix_0(_S446.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
        CoatLayer_0 _S556 = layer_0;
        float3  F_3 = _S555 * scale_0 * layer_0.up_0;
        float _S557 = rgb_to_greyscale(F_3);
        float3  _S558 = _S472 * _S556.up_0;
        float3  _S559 = _S475 * layer_0.through_0;
        float _S560 = (F32_max((_S557), (0.0f)));
        float _S561 = rgb_to_greyscale(_S558);
        float _S562 = (F32_max((_S561), (0.0f)));
        float _S563 = rgb_to_greyscale(_S559);
        float _S564 = sign_0(_S482);
        float _S565 = (F32_max((_S563 * _S564), (0.0f)));
        float _S566 = _S560 + _S562 + _S565 + toon_component_0 + _S548;
        if(_S487)
        {
            _S437 = !(_S566 > 0.0f);
        }
        else
        {
            _S437 = false;
        }
        float _S567 = _slang_select(_S437, 1.0f,_S486);
        float _S568 = (1.0f - _S567) / (F32_max((_S566), (0.0000152587890625f)));
        float _S569 = _S562 * _S568;
        float _S570 = _S560 * _S568;
        float _S571 = _S565 * _S568;
        Weights _S572 = Weights_x24init_0(_S446.v_dot_h_0, _S446.refracted_1, F_3, 1.0f, _S558, _S559, _S569, _S570, _S571, _S567, toon_component_0 * _S568, sheen_1, toon_1, _S547, _S548 * _S568, 0.0f);
        coated_0 = _S572;
    }
    else
    {
        coated_0 = _S493;
    }
    float _S573 = translucentShare(material_9);
    return Weights_x24init_0(leaving_0.v_dot_h, leaving_0.refracted, leaving_0.F, leaving_0.reflect_weight, _S493.diffuse_weight, leaving_0.refract_weight, _S493.p_diffuse, leaving_0.p_reflect, leaving_0.p_refract, _S493.p_sheen_velvet, _S493.p_toon, sheen_1, toon_1, coated_0.coat, coated_0.p_coat, _S573);
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_10, Weights w_2)
{
    float _S574 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S575 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S576 = 1.0f - w_2.translucent_share;
    bool _S577 = n_i_dot_l_0 < 0.0f;
    float _S578 = _slang_select(_S577, w_2.translucent_share,_S576);
    float _S579 = _S575 * _S578;
    bool _S580 = (w_2.translucent_share) > 0.0f;
    float _S581 = _slang_select(_S580, _S579,_S574);
    bool _S582 = n_i_dot_v_0 > 0.0f;
    float _S583 = _slang_select(_S582, _S581,0.0f);
    return _S583;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_1, float3  n_i_5, BSDFMaterial material_11, Weights w_3)
{
    bool _S584 = (dot_0(n_i_5, l_1)) < 0.0f;
    float3  _S585 = _slang_select(_S584, material_11.translucent,material_11.albedo);
    float _S586 = 1.0f - w_3.translucent_share;
    float _S587 = _slang_select(_S584, w_3.translucent_share,_S586);
    float3  _S588 = _S585 / make_float3 (_S587);
    bool _S589 = (w_3.translucent_share) > 0.0f;
    float3  _S590 = _slang_select(_S589, _S588,material_11.albedo);
    return w_3.diffuse_weight * _S590 / make_float3 (w_3.p_diffuse);
}

__device__ float anisotropicD(float3  h_2, float2  alphas_3)
{
    float _S591 = alphas_3.x;
    float _S592 = h_2.x / _S591;
    float _S593 = alphas_3.y;
    float _S594 = h_2.y / _S593;
    float _S595 = h_2.z;
    float _S596 = _S592 * _S592 + _S594 * _S594 + _S595 * _S595;
    return 1.0f / (F32_max((3.14159274101257324f * _S591 * _S593 * _S596 * _S596), (1.17549435082228751e-38f)));
}

__device__ float trowbridgeReitz(float alpha_5, float n_dot_h_0)
{
    float _S597 = alpha_5 * alpha_5;
    float _S598 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S597 * n_dot_h_0 * n_dot_h_0;
    return _S597 / (F32_max((3.14159274101257324f * _S598 * _S598), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_6, float3  h_3, float3  n_i_6, float n_i_dot_v_1, float alpha_6, AnisotropicFrame frame_4, float v_dot_h_3)
{
    float _S599 = dot_0(n_i_6, h_3);
    bool _S600 = (frame_4.alphas.x) > 0.0f;
    bool _S601;
    if(_S600)
    {
        float3  _S602 = anisotropicLocal(v_6, frame_4.tangent, n_i_6);
        float _S603 = anisotropicG1(_S602, frame_4.alphas);
        float3  _S604 = anisotropicLocal(h_3, frame_4.tangent, n_i_6);
        float _S605 = anisotropicD(_S604, frame_4.alphas);
        float _S606 = _S603 * _S605;
        float _S607 = _S606 * v_dot_h_3 / n_i_dot_v_1;
        bool _S608 = v_dot_h_3 > 0.0f;
        if(_S608)
        {
            _S601 = _S599 > 0.0f;
        }
        else
        {
            _S601 = false;
        }
        if(_S601)
        {
            _S601 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S601 = false;
        }
        float _S609 = _slang_select(_S601, _S607,0.0f);
        return _S609;
    }
    float _S610 = smithG1(alpha_6, n_i_dot_v_1);
    float _S611 = _S610 * v_dot_h_3;
    float _S612 = trowbridgeReitz(alpha_6, _S599);
    float _S613 = _S611 * _S612 / n_i_dot_v_1;
    bool _S614 = alpha_6 > 0.0f;
    if(_S614)
    {
        _S601 = v_dot_h_3 > 0.0f;
    }
    else
    {
        _S601 = false;
    }
    if(_S601)
    {
        _S601 = _S599 > 0.0f;
    }
    else
    {
        _S601 = false;
    }
    if(_S601)
    {
        _S601 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S601 = false;
    }
    float _S615 = _slang_select(_S601, _S613,0.0f);
    return _S615;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_0, Weights w_4, float eta_i_3, float eta_o_2)
{
    float _S616 = eta_i_3 * w_4.v_dot_h + eta_o_2 * l_dot_h_0;
    float _S617 = w_4.p_refract * pdf_h_0 * eta_o_2 * eta_o_2 * (F32_abs((l_dot_h_0))) / (_S616 * _S616);
    bool _S618 = eta_i_3 != eta_o_2;
    bool _S619;
    if(_S618)
    {
        _S619 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S619 = false;
    }
    float _S620 = _slang_select(_S619, _S617,0.0f);
    return _S620;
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
    bool _S621 = (material_12.ior) == 1.0f;
    float _S622 = _slang_select(_S621, 1.0f,G1_l_3);
    return w_5.refract_weight * make_float3 (_S622) * sqrt_0(material_12.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_1, Weights w_6)
{
    float _S623 = w_6.p_reflect * pdf_h_1 / (4.0f * w_6.v_dot_h);
    bool _S624 = pdf_h_1 > 0.0f;
    float _S625 = _slang_select(_S624, _S623,0.0f);
    return _S625;
}

__device__ __forceinline__ float3  reflectBSDF(float G1_l_4, Weights w_7)
{
    float3  _S626 = make_float3 (0.0f);
    float3  _S627 = make_float3 (w_7.reflect_weight * G1_l_4) * w_7.F / make_float3 (w_7.p_reflect);
    bool _S628 = (w_7.p_reflect) > 0.0f;
    float3  _S629 = _slang_select(_S628, _S627,_S626);
    return _S629;
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_8)
{
    float _S630 = w_8.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S631 = n_i_dot_l_1 > 0.0f;
    bool _S632;
    if(_S631)
    {
        _S632 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S632 = false;
    }
    float _S633 = _slang_select(_S632, _S630,0.0f);
    return _S633;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_7, float3  h_4, float3  n_i_7, BSDFMaterial material_13, Weights w_9)
{
    float _S634 = dot_0(n_i_7, h_4);
    float _S635 = (F32_max((dot_0(n_i_7, l_2)), (0.0f)));
    float _S636 = (F32_max((dot_0(n_i_7, v_7)), (0.0f)));
    bool _S637 = (material_13.velvet) > 0.0f;
    float f_0;
    if(_S637)
    {
        float _S638 = (F32_max((material_13.sheen_roughness), (0.00999999977648258f)));
        float _S639 = _S638 * _S638;
        float _S640 = (F32_max((1.0f - _S634 * _S634), (0.0000152587890625f)));
        float _S641 = (F32_exp((- _S634 * _S634 / (_S640 * _S639)))) / (3.14159274101257324f * _S639 * _S640 * _S640) * (F32_min((1.0f), (2.0f * _S634 * (F32_min((_S635), (_S636))) / (F32_max(((F32_abs((dot_0(h_4, v_7))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S635 * _S636), (0.0000152587890625f)));
        f_0 = _S641;
    }
    else
    {
        float _S642 = 1.0f / (F32_max((material_13.sheen_roughness), (0.05000000074505806f)));
        float _S643 = (2.0f + _S642) * (F32_pow(((F32_max((1.0f - _S634 * _S634), (0.0f)))), (0.5f * _S642))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S635 + _S636 - _S635 * _S636)), (0.0000152587890625f)));
        f_0 = _S643;
    }
    return w_9.sheen * make_float3 (f_0 * _S635 * 2.0f * 3.14159274101257324f / w_9.p_sheen_velvet);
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
    float _S644 = (F32_max((1.0f - (t_1 - a_3) / (F32_max((s_0), (0.0000152587890625f)))), (0.0f)));
    bool _S645 = t_1 < a_3;
    float _S646 = _slang_select(_S645, 1.0f,_S644);
    return _S646;
}

__device__ __forceinline__ float toonIntegral(float t_2, float a_4, float s_1, bool glossy_0)
{
    float _S647 = (F32_min((t_2), (a_4)));
    float _S648 = (F32_sin((_S647)));
    float _S649 = _S648 * _S648 / 2.0f;
    float _S650 = 1.0f - (F32_cos((_S647)));
    float _S651 = _slang_select(glossy_0, _S650,_S649);
    bool _S652 = t_2 > a_4;
    bool _S653;
    if(_S652)
    {
        _S653 = s_1 > 0.0f;
    }
    else
    {
        _S653 = false;
    }
    float integral_0;
    if(_S653)
    {
        if(glossy_0)
        {
            float _S654 = (F32_cos((a_4)));
            float _S655 = (F32_cos((t_2)));
            float integral_1 = _S651 + ((1.0f + a_4 / s_1) * (_S654 - _S655) - ((F32_sin((t_2))) - t_2 * _S655 - ((F32_sin((a_4))) - a_4 * _S654)) / s_1);
            integral_0 = integral_1;
        }
        else
        {
            float _S656 = 2.0f * a_4;
            float _S657 = (F32_cos((_S656)));
            float _S658 = 2.0f * t_2;
            float _S659 = (F32_cos((_S658)));
            float integral_2 = _S651 + ((1.0f + a_4 / s_1) * (_S657 - _S659) / 4.0f - ((F32_sin((_S658))) / 8.0f - t_2 * _S659 / 4.0f - ((F32_sin((_S656))) / 8.0f - a_4 * _S657 / 4.0f)) / s_1);
            integral_0 = integral_2;
        }
    }
    else
    {
        integral_0 = _S651;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_5, float s_2, float b_0, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S660;
    (&_S660)->glossy = glossy_1;
    (&_S660)->a = a_5;
    (&_S660)->s = s_2;
    (&_S660)->b = b_0;
    (&_S660)->norm = norm_0;
    (&_S660)->view = view_0;
    (&_S660)->axis = axis_0;
    return _S660;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_8, float3  n_i_8, BSDFMaterial material_14)
{
    float _S661 = material_14.toon.x;
    bool _S662 = _S661 < 0.0f;
    float _S663 = clamp_0(material_14.toon.y / _S661, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S664 = clamp_0(material_14.toon.z / _S661, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S665 = (F32_min((_S663 + _S664), (1.57079637050628662f)));
    float _S666 = dot_0(n_i_8, v_8);
    float _S667 = toonP((F32_acos(((F32_min((_S666), (1.0f)))))), _S663, _S664);
    float3  axis_1;
    if(_S662)
    {
        float3  _S668 = make_float3 (2.0f * _S666) * n_i_8 - v_8;
        float3  _S669 = ((((_S668)) * make_float3(rnorm3df(((_S668)).x, ((_S668)).y, ((_S668)).z))));
        axis_1 = _S669;
    }
    else
    {
        axis_1 = n_i_8;
    }
    float _S670 = toonIntegral(_S665, _S663, _S664, _S662);
    return ToonProfile_x24init_0(_S662, _S663, _S664, _S665, 6.28318548202514648f * _S670, _S667, axis_1);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_9, ToonProfile profile_1, Weights w_10)
{
    float _S671 = dot_0(n_i_9, l_3);
    float _S672 = dot_0(l_3, profile_1.axis);
    float _S673 = _slang_select(profile_1.glossy, _S672,_S671);
    float _S674 = (F32_acos((clamp_0(_S673, -1.0f, 1.0f))));
    float _S675 = toonP(_S674, profile_1.a, profile_1.s);
    float _S676 = w_10.p_toon * _S675;
    float _S677 = _slang_select(profile_1.glossy, 1.0f,_S671);
    float _S678 = _S676 * _S677 / profile_1.norm;
    bool _S679;
    if(profile_1.glossy)
    {
        _S679 = true;
    }
    else
    {
        _S679 = _S671 > 0.0f;
    }
    float _S680 = _slang_select(_S679, _S678,0.0f);
    return _S680;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_10, ToonProfile profile_2, Weights w_11)
{
    float _S681 = (F32_max((dot_0(n_i_10, l_4)), (0.0f)));
    float _S682 = _slang_select(profile_2.glossy, _S681,profile_2.view);
    return w_11.toon * make_float3 (_S682) / make_float3 (w_11.p_toon);
}

__device__ __forceinline__ float coatPDF(float3  v_9, float3  coat_h_3, CoatFrame coat_frame_4, Weights w_12)
{
    bool _S683 = !((coat_frame_4.alpha) > 0.0f);
    if(_S683)
    {
        return 0.0f;
    }
    float _S684 = dot_0(coat_frame_4.normal, v_9);
    float _S685 = smithG1(coat_frame_4.alpha, _S684);
    float _S686 = trowbridgeReitz(coat_frame_4.alpha, dot_0(coat_frame_4.normal, coat_h_3));
    return w_12.p_coat * (_S685 * _S686 / (4.0f * _S684));
}

__device__ __forceinline__ float3  coatBSDF(Weights w_13)
{
    return w_13.coat / make_float3 (w_13.p_coat);
}

__device__ __forceinline__ void BSDF(float3  in_dir_4, float3  out_dir_1, float3  n_7, BSDFMaterial material_15, float eta_i_4, float eta_o_3, bool refracted_5, Facets facets_0, FixedArray<float3 , 6>  * throughputs_0, FixedArray<float, 6>  * pdfs_0)
{
    float3  _S687 = negate_0(in_dir_4);
    float _S688 = dot_0(n_7, _S687);
    float _S689 = sign_0(_S688);
    float3  _S690 = n_7 * make_float3 (_S689);
    float _S691 = dot_0(_S690, out_dir_1);
    float _S692 = material_15.roughness;
    float _S693 = _S692 * _S692;
    AnisotropicFrame _S694 = anisotropicFrame(material_15, _S690);
    SheenProfile _S695 = sheenProfile(_S687, _S690, material_15);
    CoatFrame _S696 = coatFrame(material_15, _S690);
    float3  _S697 = coatSeries(_S696, material_15);
    float _S698 = rgb_to_greyscale(material_15.translucent);
    bool _S699 = _S698 > 0.0f;
    bool _S700 = (dot_0(n_7, out_dir_1) * _S688) < 0.0f;
    bool _S701 = (F32_abs((material_15.toon.x))) > 0.0f;
    float3  _S702 = facets_0.coat_h;
    bool _S703 = (dot_0(_S702, _S702)) > 0.0f;
    bool _S704;
    if(_S699)
    {
        _S704 = _S700;
    }
    else
    {
        _S704 = false;
    }
    bool _S705 = _S704 == refracted_5;
    bool _S706 = !refracted_5;
    if(_S706)
    {
        _S704 = _S701;
    }
    else
    {
        _S704 = false;
    }
    bool _S707;
    if(_S706)
    {
        _S707 = _S703;
    }
    else
    {
        _S707 = false;
    }
    float3  _S708 = make_float3 (0.0f);
    float3  ggx_n_1;
    if(refracted_5)
    {
        float3  _S709 = negate_0(make_float3 (eta_i_4) * _S687 + make_float3 (eta_o_3) * out_dir_1);
        float3  _S710 = ((((_S709)) * make_float3(rnorm3df(((_S709)).x, ((_S709)).y, ((_S709)).z))));
        float _S711 = sign_0(dot_0(_S710, _S690));
        float3  _S712 = _S710 * make_float3 (_S711);
        ggx_n_1 = _S712;
    }
    else
    {
        float3  _S713 = reflectedHalf(in_dir_4, out_dir_1);
        ggx_n_1 = _S713;
    }
    float3  _S714 = _slang_select(_S707, ggx_n_1,_S708);
    Weights _S715 = lobeWeights(in_dir_4, _S687, _S690, facets_0.h, facets_0.coat_h, ggx_n_1, _S714, _S694, _S695, _S696, _S697, material_15, eta_i_4, eta_o_3);
    FixedArray<float3 , 6>  _S716 = { { _S708, _S708, _S708, _S708, _S708, _S708 } };
    (*throughputs_0)[int(0)] = _S708;
    (*throughputs_0)[int(1)] = _S708;
    (*throughputs_0)[int(2)] = _S708;
    (*throughputs_0)[int(3)] = _S708;
    (*throughputs_0)[int(4)] = _S708;
    (*throughputs_0)[int(5)] = _S708;
    FixedArray<float, 6>  _S717 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
    (*pdfs_0)[int(0)] = 0.0f;
    (*pdfs_0)[int(1)] = 0.0f;
    (*pdfs_0)[int(2)] = 0.0f;
    (*pdfs_0)[int(3)] = 0.0f;
    (*pdfs_0)[int(4)] = 0.0f;
    (*pdfs_0)[int(5)] = 0.0f;
    bool _S718;
    if(_S705)
    {
        _S718 = (_S715.p_diffuse) > 0.0f;
    }
    else
    {
        _S718 = false;
    }
    if(_S718)
    {
        float _S719 = diffusePDF(_S691, (F32_abs((_S688))), material_15, _S715);
        (*pdfs_0)[int(0)] = _S719;
        float3  _S720 = diffuseBSDF(out_dir_1, _S690, material_15, _S715);
        (*throughputs_0)[int(0)] = _S720;
    }
    float _S721 = _slang_select(refracted_5, _S715.p_refract,_S715.p_reflect);
    bool _S722 = _S721 > 0.0f;
    if(_S722)
    {
        float _S723 = vndfPDF(_S687, ggx_n_1, _S690, (F32_abs((_S688))), _S693, _S694, _S715.v_dot_h);
        if(refracted_5)
        {
            float _S724 = refractPDF(dot_0(out_dir_1, ggx_n_1), _S723, _S715, eta_i_4, eta_o_3);
            (*pdfs_0)[int(1)] = _S724;
            float _S725 = maskingG1(out_dir_1, _S690, -1.0f, _S693, _S694);
            float3  _S726 = refractBSDF(_S725, material_15, _S715);
            (*throughputs_0)[int(1)] = _S726;
        }
        else
        {
            float _S727 = reflectPDF(_S723, _S715);
            (*pdfs_0)[int(2)] = _S727;
            float _S728 = maskingG1(out_dir_1, _S690, 1.0f, _S693, _S694);
            float3  _S729 = reflectBSDF(_S728, _S715);
            (*throughputs_0)[int(2)] = _S729;
        }
    }
    if(_S706)
    {
        _S718 = (_S715.p_sheen_velvet) > 0.0f;
    }
    else
    {
        _S718 = false;
    }
    if(_S718)
    {
        float _S730 = sheenVelvetPDF(_S691, (F32_abs((_S688))), _S715);
        (*pdfs_0)[int(3)] = _S730;
        float3  _S731 = sheenVelvetBSDF(out_dir_1, _S687, ggx_n_1, _S690, material_15, _S715);
        (*throughputs_0)[int(3)] = _S731;
    }
    if(_S704)
    {
        _S704 = (_S715.p_toon) > 0.0f;
    }
    else
    {
        _S704 = false;
    }
    if(_S704)
    {
        ToonProfile _S732 = toonProfile(_S687, _S690, material_15);
        float _S733 = toonPDF(out_dir_1, _S690, _S732, _S715);
        (*pdfs_0)[int(4)] = _S733;
        float3  _S734 = toonBSDF(out_dir_1, _S690, _S732, _S715);
        (*throughputs_0)[int(4)] = _S734;
    }
    if(_S707)
    {
        _S704 = (_S715.p_coat) > 0.0f;
    }
    else
    {
        _S704 = false;
    }
    if(_S704)
    {
        float _S735 = coatPDF(_S687, _S714, _S696, _S715);
        (*pdfs_0)[int(5)] = _S735;
        float3  _S736 = coatBSDF(_S715);
        (*throughputs_0)[int(5)] = _S736;
    }
    return;
}

__device__ uint droppedLobes(uint mask_0, BSDFMaterial material_16)
{
    uint _S737 = mask_0 & 4294967293U;
    bool _S738 = (material_16.ior) == 1.0f;
    uint _S739 = _slang_select(_S738, _S737,mask_0);
    return _S739;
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
    float3  _S740 = make_float3 (0.0f);
    bool shaded_0 = false;
    float3  world_1 = _S740;
    uint i_9 = 0U;
    float3  color_1 = _S740;
    for(;;)
    {
        if(i_9 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S741 = ((*pdfs_1)[i_9]) > 0.0f;
        if(_S741)
        {
            bool _S742 = (fcptWorldReadsPath());
            bool _S743;
            if(_S742)
            {
                _S743 = true;
            }
            else
            {
                _S743 = !shaded_0;
            }
            bool shaded_1;
            float3  world_2;
            if(_S743)
            {
                bool _S744 = i_9 == 5U;
                uint _S745 = _slang_select(_S744, 5U,i_9);
                bool _S746 = i_9 == 4U;
                uint _S747 = _slang_select(_S746, 6U,_S745);
                bool _S748 = i_9 == 3U;
                uint _S749 = _slang_select(_S748, 4U,_S747);
                float3  _S750 = (fcptEnvMapSample((dir_7), (depth_1), (_S749)));
                world_2 = _S750;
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

static __device__ __noinline__ float3  closuresSky_0(float3  in_dir_5, float3  dir_8, float3  smooth_n_2, float3  geometry_n_1, uint offset_0, uint count_1, float wavelength_3, float blur_1, uint mask_1, float eta_i_5, float eta_o_4, bool is_inside_2, uint random_state_6, float pdf_1, bool competing_0, uint depth_2)
{
    float3  _S751;
    uint i_11;
    float density_0;
    FixedArray<float3 , 6>  terms_1;
    FixedArray<float, 6>  pdfs_2;
    bool _S752 = wrongSide_0(is_inside_2, false, dir_8, geometry_n_1);
    for(;;)
    {
        float3  _S753 = make_float3 (0.0f);
        _S751 = _S753;
        FixedArray<float3 , 6>  _S754 = { { _S753, _S753, _S753, _S753, _S753, _S753 } };
        terms_1[int(0)] = _S753;
        terms_1[int(1)] = _S753;
        terms_1[int(2)] = _S753;
        terms_1[int(3)] = _S753;
        terms_1[int(4)] = _S753;
        terms_1[int(5)] = _S753;
        FixedArray<float, 6>  _S755 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S756 = (fkClosureWeight((offset_0), (k_1)));
            float total_1 = total_0 + _S756;
            uint k_2 = k_1 + 1U;
            k_1 = k_2;
            total_0 = total_1;
        }
        bool _S757 = !(total_0 > 0.0f);
        if(_S757)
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
            BSDFMaterial _S758 = (fkClosureMaterial((offset_0), (k_1)));
            BSDFMaterial _S759 = pathMaterial(_S758, wavelength_3);
            BSDFMaterial _S760 = blurred(_S759, blur_1);
            Facets _S761 = drawFacets(in_dir_5, smooth_n_2, _S760, random_state_6);
            FixedArray<float3 , 6>  throughputs_1;
            FixedArray<float, 6>  lp_0;
            BSDF(in_dir_5, dir_8, smooth_n_2, _S760, eta_i_5, eta_o_4, _S752, _S761, &throughputs_1, &lp_0);
            float _S762 = (fkClosureWeight((offset_0), (k_1)));
            uint _S763 = droppedLobes(mask_1, _S760);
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
                bool _S764 = (lp_0[i_11]) > 0.0f;
                if(_S764)
                {
                    float3  _S765 = make_float3 (_S762) * throughputs_1[i_11] * make_float3 (lp_0[i_11]);
                    bool _S766 = ((_S763 >> i_11) & 1U) == 1U;
                    float3  _S767 = _slang_select(_S766, _S753,_S765);
                    float3  _S768 = terms_1[i_11] + _S767;
                    terms_1[i_11] = _S768;
                    float _S769 = _S762 / total_0 * lp_0[i_11];
                    float _S770 = pdfs_2[i_11] + _S769;
                    pdfs_2[i_11] = _S770;
                    float density_2 = density_0 + _S769;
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
    float3  f_1 = _S751;
    for(;;)
    {
        if(i_11 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S771 = (pdfs_2[i_11]) > 0.0f;
        if(_S771)
        {
            float _S772 = _slang_select(competing_0, density_0,0.0f);
            float3  _S773 = terms_1[i_11] / make_float3 (_S772 + pdf_1);
            terms_1[i_11] = _S773;
            float3  f_2 = f_1 + terms_1[i_11];
            f_1 = f_2;
        }
        uint i_13 = i_11 + 1U;
        i_11 = i_13;
    }
    bool _S774 = (fcptWorldReadsPath());
    bool _S775;
    if(_S774)
    {
        _S775 = !all_1(f_1 == _S751);
    }
    else
    {
        _S775 = false;
    }
    if(_S775)
    {
        FixedArray<float3 , 6>  _S776 = terms_1;
        FixedArray<float, 6>  _S777 = pdfs_2;
        float3  _S778 = skyColor_0(dir_8, &_S776, &_S777, depth_2);
        return _S778;
    }
    return f_1;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_6, float3  dir_9, FKSurface * surface_1, BSDFMaterial * material_17, float2  eta_1, bool is_inside_3, Facets * facets_1, float pdf_2, uint mask_2, bool competing_1, FixedArray<float3 , 6>  * terms_2, FixedArray<float, 6>  * pdfs_3)
{
    bool _S779 = wrongSide_0(is_inside_3, false, dir_9, surface_1->geometry_n);
    BSDF(in_dir_6, dir_9, surface_1->smooth_n, *material_17, eta_1.x, eta_1.y, _S779, *facets_1, terms_2, pdfs_3);
    float3  _S780 = make_float3 (0.0f);
    uint _S781 = droppedLobes(mask_2, *material_17);
    uint i_14 = 0U;
    float3  f_3 = _S780;
    for(;;)
    {
        if(i_14 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S782 = ((*pdfs_3)[i_14]) > 0.0f;
        if(_S782)
        {
            float3  _S783 = (*terms_2)[i_14] * make_float3 ((*pdfs_3)[i_14]);
            float _S784 = (*pdfs_3)[i_14];
            float _S785 = _slang_select(competing_1, _S784,0.0f);
            float3  _S786 = _S783 / make_float3 (_S785 + pdf_2);
            bool _S787 = ((_S781 >> i_14) & 1U) == 1U;
            float3  _S788 = _slang_select(_S787, _S780,_S786);
            (*terms_2)[i_14] = _S788;
            float3  f_4 = f_3 + (*terms_2)[i_14];
            f_3 = f_4;
        }
        uint i_15 = i_14 + 1U;
        i_14 = i_15;
    }
    return f_3;
}

static __device__ __forceinline__ SkySample sampleSky_0(FKRay * ray_0, FKSurface * surface_2, float wavelength_4, float blur_2, uint mask_3, float2  eta_2, bool is_inside_4, uint init_random_state_0, Facets * facets_2, bool competing_2, ShadowContext * context_2)
{
    uint2  _S789 = (fcptEnvironmentCdfSize());
    uint2  _S790 = make_uint2 (1U, 0U);
    uint2  _S791 = _S789 - _S790;
    float2  _S792 = drawPair(init_random_state_0, 6U);
    float2  _S793 = drawPair(init_random_state_0, 7U);
    uint _S794 = _S791.x;
    uint _S795 = searchCDF_0(make_uint2 (_S794, 0U), make_uint2 (0U, 1U), _S791.y, _S792.x);
    uint _S796 = searchCDF_0(make_uint2 (0U, _S795), _S790, _S794, _S792.y);
    float2  _S797 = make_float2 ((float)_S791.x, (float)_S791.y);
    float2  _S798 = (make_float2 (float(_S796), float(_S795)) + _S793) / _S797 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S799 = _S798.y;
    float _S800 = (F32_sin((_S799)));
    float _S801 = _S798.x;
    float3  _S802 = skyFrame_0(make_float3 (_S800 * (F32_cos((_S801))), (F32_cos((_S799))), _S800 * (F32_sin((_S801)))));
    float _S803 = environmentPdf_0(_S802);
    bool _S804 = !(_S803 > 0.0f);
    if(_S804)
    {
        float3  _S805 = make_float3 (0.0f);
        return SkySample_x24init_0(_S802, _S805, _S805, init_random_state_0);
    }
    uint _S806 = surface_2->closure_count;
    bool _S807 = (surface_2->closure_count) >= 2U;
    float3  seen_0;
    if(_S807)
    {
        float3  _S808 = closuresSky_0(ray_0->unit_direction, _S802, surface_2->smooth_n, surface_2->geometry_n, surface_2->closure_offset, _S806, wavelength_4, blur_2, mask_3, eta_2.x, eta_2.y, is_inside_4, surface_2->random_state, _S803, competing_2, context_2->depth + 1U);
        seen_0 = _S808;
    }
    else
    {
        BSDFMaterial _S809 = pathMaterial(surface_2->material, wavelength_4);
        BSDFMaterial _S810 = _S809;
        FixedArray<float3 , 6>  terms_3;
        FixedArray<float, 6>  pdfs_4;
        float3  _S811 = skyLobes_0(ray_0->unit_direction, _S802, surface_2, &_S810, eta_2, is_inside_4, facets_2, _S803, mask_3, competing_2, &terms_3, &pdfs_4);
        bool _S812 = (fcptWorldReadsPath());
        bool _S813;
        if(_S812)
        {
            _S813 = !all_1(_S811 == make_float3 (0.0f));
        }
        else
        {
            _S813 = false;
        }
        if(_S813)
        {
            uint _S814 = context_2->depth + 1U;
            FixedArray<float3 , 6>  _S815 = terms_3;
            FixedArray<float, 6>  _S816 = pdfs_4;
            float3  _S817 = skyColor_0(_S802, &_S815, &_S816, _S814);
            seen_0 = _S817;
        }
        else
        {
            seen_0 = _S811;
        }
    }
    float3  _S818 = make_float3 (0.0f);
    bool _S819 = all_1(seen_0 == _S818);
    if(_S819)
    {
        return SkySample_x24init_0(_S802, _S818, _S818, init_random_state_0);
    }
    float3  _S820 = skyRadiance_0(ray_0->origin, surface_2, is_inside_4, _S802, context_2, init_random_state_0);
    return SkySample_x24init_0(_S802, _S820, seen_0 * _S820, init_random_state_0);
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
    SampleBSDF _S821 = (fcptConnectHair((surface_3->hair), ((&surface_3->material)->albedo), ((&surface_3->material)->specular_tint), (in_dir_7), (light_1->dir)));
    float3  _S822 = _S821.throughput * make_float3 (_S821.pdf);
    float _S823 = light_1->density;
    float _S824 = 1.0f + _S821.pdf * _S821.pdf / (light_1->density * light_1->density);
    bool _S825;
    if(competing_3)
    {
        _S825 = _S823 > 0.0f;
    }
    else
    {
        _S825 = false;
    }
    float _S826 = _slang_select(_S825, _S824,1.0f);
    return _S822 / make_float3 (_S826) * light_1->radiance;
}

__device__ __noinline__ Random draw(uint address_2, uint variable_2)
{
    uint _S827 = noiseTexel_0(address_2, variable_2);
    bool _S828 = (variable_2 & 2147483648U) != 0U;
    bool _S829 = _S827 == 4294967295U;
    if(_S829)
    {
        uint _S830 = stream(address_2, variable_2 & 2147483647U);
        Random _S831 = pcg(_S830);
        if(_S828)
        {
            Random _S832 = pcg(_S831.state);
            return Random_x24init_0(address_2, _S832.value);
        }
        return Random_x24init_0(address_2, _S831.value);
    }
    uint _S833 = _slang_select(_S828, 16U,0U);
    float _S834 = noiseValue_0(_S827 >> _S833);
    return Random_x24init_0(address_2, _S834);
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_10, float3  radiance_1, float density_3, uint random_state_7)
{
    TreeSample _S835;
    (&_S835)->dir = dir_10;
    (&_S835)->radiance = radiance_1;
    (&_S835)->density = density_3;
    (&_S835)->random_state = random_state_7;
    return _S835;
}

__device__ uint pickChild(LightNode first_2, LightNode second_1, float3  p_5, float3  normal_4, float * pick_0, float * probability_3)
{
    float _S836 = importance(first_2, p_5, normal_4);
    float _S837 = importance(second_1, p_5, normal_4);
    float2  _S838 = make_float2 (_S836, _S837);
    bool _S839 = _S836 == 0.0f;
    bool _S840;
    if(_S839)
    {
        _S840 = _S837 == 0.0f;
    }
    else
    {
        _S840 = false;
    }
    if(_S840)
    {
        return 2U;
    }
    float _S841 = _S836 + _S837;
    bool _S842 = _S837 > 0.0f;
    if(_S842)
    {
        _S840 = (*pick_0 * _S841) >= _S836;
    }
    else
    {
        _S840 = false;
    }
    uint _S843 = uint(_S840);
    float _S844 = (F32_min(((*pick_0 * _S841 - float(_S843) * _S836) / _slang_vector_get_element(_S838, _S843)), (0.99999994039535522f)));
    *pick_0 = _S844;
    float _S845 = *probability_3 * (_slang_vector_get_element(_S838, _S843) / _S841);
    *probability_3 = _S845;
    return _S843;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_6, float u1_0, float u2_0)
{
    float3  _S846 = center_1 - p_6;
    float _S847 = radius_1 * radius_1 / dot_0(_S846, _S846);
    float _S848 = u1_0 * _S847 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S847), (0.0f)))))));
    float _S849 = 2.0f * u1_0;
    bool _S850 = _S847 >= 1.0f;
    float _S851 = _slang_select(_S850, _S849,_S848);
    float _S852 = (F32_sqrt(((F32_max((_S851 * (2.0f - _S851)), (0.0f))))));
    float _S853 = 6.28318548202514648f * u2_0;
    float3  _S854 = make_float3 (_S852 * (F32_cos((_S853))), 1.0f - _S851, _S852 * (F32_sin((_S853))));
    float3  _S855 = ((((_S846)) * make_float3(rnorm3df(((_S846)).x, ((_S846)).y, ((_S846)).z))));
    float3  _S856 = tangentToWorld(_S854, _S855);
    return _S856;
}

__device__ float3  pointLightRadiance(float3  color_3, float intensity_0, float radius_2)
{
    return color_3 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S857 = center_2 - ray_1->origin;
    float3  _S858 = ray_1->unit_direction;
    float _S859 = dot_0(_S857, ray_1->unit_direction);
    float3  _S860 = _S857 - make_float3 (_S859) * _S858;
    float _S861 = dot_0(_S860, _S860);
    float _S862 = radius_3 * radius_3;
    bool _S863 = _S861 > _S862;
    if(_S863)
    {
        return 4.294967296e+09f;
    }
    float _S864 = (F32_sqrt((_S862 - _S861)));
    float _S865 = _S859 - _S864;
    float _S866 = _S859 + _S864;
    bool _S867 = _S865 > 0.0000152587890625f;
    bool _S868;
    if(_S867)
    {
        _S868 = _S865 < max_len_0;
    }
    else
    {
        _S868 = false;
    }
    if(_S868)
    {
        return _S865;
    }
    bool _S869 = _S866 > 0.0000152587890625f;
    if(_S869)
    {
        _S868 = _S866 < max_len_0;
    }
    else
    {
        _S868 = false;
    }
    if(_S868)
    {
        return _S866;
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
    float _S870 = sign_0(dot_0(- dir_11, n_8));
    float3  _S871 = emissive_0 * make_float3 ((F32_max((_S870), (0.0f))));
    bool _S872 = ((true));
    float3  _S873 = _slang_select(_S872, emissive_0,_S871);
    return _S873;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_3, float3  geometry_n_2, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S874 = draw(init_random_state_1, 4U);
    float3  _S875 = make_float3 (0.0f);
    TreeSample _S876 = TreeSample_x24init_0(_S875, _S875, 0.0f, init_random_state_1);
    TreeSample sample_0 = _S876;
    float3  _S877 = _slang_select(sided_0, _S875,smooth_n_3);
    float3  _S878 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_3;
    float pick_1 = _S874.value;
    float probability_4 = 1.0f;
    uint n_9 = 0U;
    for(;;)
    {
        uint4  _S879 = (fcptLightNode((n_9)));
        if((_S879.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S880 = (fcptLightSecond((n_9)));
        uint _S881 = n_9 + 1U;
        LightNode _S882 = (fcptLightBounds((_S881)));
        LightNode _S883 = (fcptLightBounds((_S880)));
        uint _S884 = pickChild(_S882, _S883, origin_4, _S877, &pick_1, &probability_4);
        bool _S885 = _S884 > 1U;
        if(_S885)
        {
            return sample_0;
        }
        bool _S886 = _S884 == 1U;
        uint _S887 = _slang_select(_S886, _S880,_S881);
        n_9 = _S887;
    }
    bool _S888 = n_9 == 0U;
    bool _S889;
    if(_S888)
    {
        LightNode _S890 = (fcptLightBounds((0U)));
        float _S891 = importance(_S890, origin_4, _S877);
        _S889 = !(_S891 > 0.0f);
    }
    else
    {
        _S889 = false;
    }
    if(_S889)
    {
        return sample_0;
    }
    uint4  _S892 = (fcptLightNode((n_9)));
    bool _S893 = (fcptLampsUsed());
    if(_S893)
    {
        _S889 = (_S892.x) == 2U;
    }
    else
    {
        _S889 = false;
    }
    uint _S894 = _S892.w;
    bool _S895 = (fcptLampsUsed());
    uint _S896 = _slang_select(_S895, _S894,0U);
    float2  _S897 = make_float2 (0.0f);
    FKHit _S898 = Hit_x24init_0(_S897, 4294967295U, 0U, 0U, 0.0f);
    bool _S899;
    if(_S889)
    {
        _S899 = _S896 == 0U;
    }
    else
    {
        _S899 = false;
    }
    float3  start_2;
    float3  lift_n_0;
    float3  shadow_1;
    float3  emitter_point_0;
    FKHit emitter_0;
    if(_S899)
    {
        uint _S900 = _S892.y;
        FKLight _S901 = (fcptLight((_S900)));
        if(sided_0)
        {
            float _S902 = sign_0(dot_0(geometry_n_2, _S901.position - origin_4));
            float3  lift_n_1 = smooth_n_3 * make_float3 (_S902);
            float3  _S903 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            start_2 = _S903;
            lift_n_0 = lift_n_1;
        }
        else
        {
            start_2 = _S878;
            lift_n_0 = smooth_n_3;
        }
        bool _S904 = (_S901.variance) == 0.0f;
        if(_S904)
        {
            float3  _S905 = _S901.position - start_2;
            float3  _S906 = ((((_S905)) * make_float3(rnorm3df(((_S905)).x, ((_S905)).y, ((_S905)).z))));
            (&sample_0)->dir = _S906;
            float3  _S907 = _S901.color * make_float3 (_S901.intensity) / make_float3 (dot_0(_S905, _S905) * probability_4);
            (&sample_0)->radiance = _S907;
            shadow_1 = _S905;
            emitter_0 = _S898;
            emitter_point_0 = _S875;
        }
        else
        {
            float2  _S908 = drawPair(init_random_state_1, 5U);
            float3  _S909 = sampleSphere(_S901.position, _S901.variance, start_2, _S908.x, _S908.y);
            (&sample_0)->dir = _S909;
            float _S910 = sphereDensity(_S901.position, _S901.variance, start_2);
            float _S911 = probability_4 * _S910;
            (&sample_0)->density = _S911;
            float3  _S912 = pointLightRadiance(_S901.color, _S901.intensity, _S901.variance);
            float3  _S913 = _S912 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S913;
            FKRay _S914 = Ray_x24init_0(start_2, (&sample_0)->dir);
            float _S915 = raySphere_0(_S901.position, _S901.variance, &_S914, 4.294967296e+09f);
            float3  shadow_2 = (&sample_0)->dir * make_float3 (_S915);
            FKHit _S916 = Hit_x24init_0(_S897, _S900, 0U, 1U, 0.0f);
            float3  _S917 = start_2 + shadow_2;
            shadow_1 = shadow_2;
            emitter_0 = _S916;
            emitter_point_0 = _S917;
        }
    }
    else
    {
        bool _S918 = !_S889;
        uint triangle_index_3;
        if(_S918)
        {
            uint _S919 = (fcptTriangleOffset((_S892.y)));
            uint _S920 = _S919 + _S892.z;
            triangle_index_3 = _S920;
        }
        else
        {
            triangle_index_3 = 4294967295U;
        }
        bool _S921 = _S896 == 3U;
        if(_S921)
        {
            _S899 = sided_0;
        }
        else
        {
            _S899 = false;
        }
        if(_S899)
        {
            FKLight _S922 = (fcptLight((_S892.y)));
            float _S923 = sign_0(dot_0(geometry_n_2, _S922.position - origin_4));
            float3  lift_n_2 = smooth_n_3 * make_float3 (_S923);
            float3  _S924 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            start_2 = _S924;
            lift_n_0 = lift_n_2;
        }
        else
        {
            start_2 = _S878;
            lift_n_0 = smooth_n_3;
        }
        Matrix<float, 3, 3>  _S925 = lightShape_0(_S892, triangle_index_3, _S896, start_2);
        float2  _S926 = drawPair(init_random_state_1, 5U);
        float _S927 = (F32_sqrt((_S926.x)));
        float _S928 = _S926.y;
        float2  _S929 = make_float2 (_S927 * (1.0f - _S928), _S927 * _S928);
        bool _S930 = _S896 == 1U;
        float2  uv_1;
        if(_S930)
        {
            float2  _S931 = make_float2 (2.0f) * _S926 - make_float2 (1.0f);
            uv_1 = _S931;
        }
        else
        {
            bool _S932 = _S896 >= 2U;
            if(_S932)
            {
                float _S933 = 6.28318548202514648f * _S928;
                float2  _S934 = make_float2 (_S927) * make_float2 ((F32_cos((_S933))), (F32_sin((_S933))));
                uv_1 = _S934;
            }
            else
            {
                uv_1 = _S929;
            }
        }
        float _S935 = 1.0f - uv_1.x - uv_1.y;
        float _S936 = 1.0f - _S927;
        bool _S937 = _S896 == 0U;
        float _S938 = _slang_select(_S937, _S936,_S935);
        float3  _S939 = mul_0(make_float3 (_S938, uv_1.x, uv_1.y), _S925);
        float3  _S940 = cross_0(_S925.rows[int(1)] - _S925.rows[int(0)], _S925.rows[int(2)] - _S925.rows[int(0)]);
        if(_S889)
        {
            _S899 = !((dot_0(_S940, _S939 - origin_4)) > 0.0f);
        }
        else
        {
            _S899 = false;
        }
        if(_S899)
        {
            return sample_0;
        }
        if(sided_0)
        {
            float _S941 = sign_0(dot_0(geometry_n_2, _S939 - origin_4));
            float3  _S942 = smooth_n_3 * make_float3 (_S941);
            float3  _S943 = _slang_select(_S921, lift_n_0,_S942);
            float3  _S944 = origin_4 + make_float3 (geometry_offset_1) * _S943;
            start_2 = _S944;
            lift_n_0 = _S943;
        }
        else
        {
            bool _S945 = !((dot_0(smooth_n_3, _S939 - origin_4)) > 0.0f);
            if(_S945)
            {
                return sample_0;
            }
        }
        FKHit _S946 = Hit_x24init_0(uv_1, _S892.y, triangle_index_3, uint(_S889), 0.0f);
        float3  _S947 = _S939 - start_2;
        float3  _S948 = ((((_S947)) * make_float3(rnorm3df(((_S947)).x, ((_S947)).y, ((_S947)).z))));
        (&sample_0)->dir = _S948;
        float _S949 = probability_4;
        float _S950 = _slang_select(_S930, 8.0f,1.0f);
        bool _S951 = _S896 >= 2U;
        float _S952 = _slang_select(_S951, 6.28318548202514648f,_S950);
        float _S953 = solidAngle(_S949, _S940 * make_float3 (_S952), _S947);
        (&sample_0)->density = _S953;
        shadow_1 = _S947;
        emitter_0 = _S946;
        emitter_point_0 = _S939;
    }
    FKHit _S954 = emitter_0;
    float3  _S955 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, init_random_state_1, &_S954);
    bool _S956 = (emitter_0.instance_index) != 4294967295U;
    if(_S956)
    {
        bool _S957 = (fcptShadowFirst());
        bool _S958 = !_S957;
        if(_S958)
        {
            _S889 = true;
        }
        else
        {
            _S889 = !all_1(_S955 == _S875);
        }
    }
    else
    {
        _S889 = false;
    }
    if(_S889)
    {
        FKSurface _S959 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (init_random_state_1), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S959.random_state;
        float3  _S960 = emitted_0(_S959.material.emissive, (&sample_0)->dir, _S959.smooth_n);
        float3  _S961 = _slang_select(_S959.skip, _S875,_S960);
        float3  _S962 = _S961 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S962;
    }
    float3  _S963 = (&sample_0)->radiance * _S955;
    bool _S964 = all_1(_S955 == _S875);
    float3  _S965 = _slang_select(_S964, _S875,_S963);
    (&sample_0)->radiance = _S965;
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
    float _S966 = 1.0f / (1.0f + b_1 / a_6 * (b_1 / a_6));
    bool _S967 = b_1 > 0.0f;
    float _S968 = _slang_select(_S967, _S966,1.0f);
    return _S968;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_0, float3  light_point_1)
{
    bool _S969 = vertex_0->none;
    if(_S969)
    {
        return 1.0f;
    }
    uint _S970 = (fcptLightSlot((*hit_0)));
    float _S971 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S970, light_point_1);
    float _S972 = powerHeuristic(vertex_0->pdf, _S971);
    return _S972;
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
    Shift _S973;
    (&_S973)->f = f_5;
    (&_S973)->jac = jac_0;
    return _S973;
}

__device__ float3  pathColor(float3  f_6, float3  weight_0, float wavelength_5)
{
    bool _S974 = wavelength_5 > 0.0f;
    if(_S974)
    {
        float _S975 = upsample(f_6, wavelength_5);
        return weight_0 * make_float3 (_S975);
    }
    return f_6;
}

static __device__ uint extractBits_0(uint e_1, uint offset_1, uint count_2)
{
    return (e_1 >> offset_1) & ((1U << count_2) - 1U);
}

__device__ float3  safeDivide(float3  a_7, float3  b_2)
{
    float3  _S976 = a_7 / b_2;
    float3  _S977 = make_float3 (0.0f);
    bool3  _S978 = b_2 == _S977;
    float3  _S979 = _slang_select(_S978, _S977,_S976);
    return _S979;
}

static __device__ uint insertBits_0(uint e_2, uint newbits_0, uint offset_2, uint count_3)
{
    uint _S980 = (1U << count_3) - 1U;
    return (e_2 & (~(_S980 << offset_2))) | ((newbits_0 & _S980) << offset_2);
}

__device__ uint suffixBounces(uint counts_0, uint before_0, bool escaped_0, bool blurs_0)
{
    uint _S981 = (counts_0 & 545392672U) >> 5U;
    uint _S982 = _slang_select(escaped_0, _S981,0U);
    uint _S983 = (counts_0 & 3749574623U) - _S982 - before_0;
    uint _S984 = extractBits_0(before_0, 24U, 5U);
    uint _S985 = insertBits_0(_S983, _S984, 24U, 5U);
    uint _S986 = _slang_select(blurs_0, 1U,0U);
    uint _S987 = insertBits_0(_S985, _S986, 31U, 1U);
    return _S987;
}

__device__ Reservoir withEnd(Reservoir r_1, uint end_type_0, uint end_0, float3  f_7, uint counts_1)
{
    Reservoir candidate_0 = r_1;
    uint _S988 = insertBits_0(r_1.path, end_0, 0U, 5U);
    uint _S989 = insertBits_0(_S988, end_type_0, 12U, 3U);
    (&candidate_0)->path = _S989;
    (&candidate_0)->f = f_7;
    uint _S990 = counts_1 & 8255455U;
    bool _S991 = end_type_0 == 1U;
    bool _S992;
    if(_S991)
    {
        _S992 = true;
    }
    else
    {
        _S992 = end_type_0 == 2U;
    }
    if(_S992)
    {
        _S992 = true;
    }
    else
    {
        _S992 = end_type_0 == 3U;
    }
    bool _S993 = _S990 == 0U;
    if(_S993)
    {
        _S992 = true;
    }
    else
    {
        if(_S992)
        {
            _S992 = (_S990 & 4294700990U) == 0U;
        }
        else
        {
            _S992 = false;
        }
        if(_S992)
        {
            _S992 = (_S990 & (_S990 - 1U)) == 0U;
        }
        else
        {
            _S992 = false;
        }
    }
    uint _S994 = _slang_select(_S992, 1U,0U);
    uint _S995 = insertBits_0(r_1.bounces, _S994, 30U, 1U);
    (&candidate_0)->bounces = _S995;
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
    float _S996 = rgb_to_greyscale(abs_0(f_8));
    return _S996;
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

__device__ float3  clampContribution(float3  color_4, float clamp_2)
{
    float3  _S997 = make_float3 (0.0f);
    bool3  _S998 = isfinite_0(color_4);
    float3  _S999 = _slang_select(_S998, color_4,_S997);
    float _S1000 = (F32_abs((_S999.x))) + (F32_abs((_S999.y))) + (F32_abs((_S999.z)));
    float _S1001 = 3.0f * clamp_2;
    float _S1002 = _S1001 / _S1000;
    bool _S1003 = clamp_2 > 0.0f;
    bool _S1004;
    if(_S1003)
    {
        _S1004 = _S1000 > _S1001;
    }
    else
    {
        _S1004 = false;
    }
    float _S1005 = _slang_select(_S1004, _S1002,1.0f);
    return _S999 * make_float3 (_S1005);
}

__device__ void offer(Selection * sel_0, Reservoir candidate_1, float3  weight_1)
{
    float _S1006 = resamplingTarget(weight_1);
    bool _S1007 = _S1006 > 0.0f;
    bool _S1008;
    if(_S1007)
    {
        _S1008 = _S1006 < 3.00000000549775576e+38f;
    }
    else
    {
        _S1008 = false;
    }
    bool _S1009 = !_S1008;
    if(_S1009)
    {
        return;
    }
    uint _S1010 = extractBits_0(candidate_1.bounces, 30U, 1U);
    bool _S1011 = _S1010 == 1U;
    float _S1012 = sel_0->clamps.y;
    float _S1013 = sel_0->clamps.x;
    float _S1014 = _slang_select(_S1011, _S1013,_S1012);
    float3  clamped_0 = clampContribution(weight_1, _S1014);
    bool _S1015 = sel_0->sums;
    if(_S1015)
    {
        float3  _S1016 = sel_0->color + clamped_0;
        sel_0->color = _S1016;
        return;
    }
    float _S1017 = sel_0->w_sum + _S1006;
    sel_0->w_sum = _S1017;
    float3  _S1018 = sel_0->color + clamped_0;
    sel_0->color = _S1018;
    Random _S1019 = pcg(sel_0->random_state);
    sel_0->random_state = _S1019.state;
    bool _S1020 = (_S1019.value * sel_0->w_sum) <= _S1006;
    if(_S1020)
    {
        sel_0->r = candidate_1;
    }
    return;
}

static __device__ Shift escape_0(Reservoir * r_2, bool replay_0, uint stop_0, uint rc_0, uint end_1, uint end_type_1, float scale_2, uint strata_0, Reservoir * chain_0, float3  chain_throughput_0, uint b_3, FKRay * ray_2, float3  throughput_0, float density_4, Vertex * prev_0, NEEVertex * nee_vertex_0, float sky_pdf_0, float3  spectral_weight_0, float wavelength_6, uint counts_2, bool blurs_1, Selection * sel_1)
{
    Shift _S1021 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
    bool _S1022 = !nee_vertex_0->none;
    float _S1023 = _slang_select(_S1022, sky_pdf_0,0.0f);
    float3  _S1024 = ray_2->unit_direction;
    float _S1025 = escapeWeight_0(_S1023, ray_2->unit_direction);
    uint _S1026 = prev_0->lobe;
    bool _S1027 = (fcptFlagsEscapes());
    float3  _S1028 = environment_0(_S1024, b_3, (prev_0->lobe) | _slang_select(_S1027, 8U,0U));
    float3  _S1029 = pathColor(throughput_0 * _S1028, spectral_weight_0, wavelength_6);
    if(replay_0)
    {
        bool _S1030 = b_3 == stop_0;
        bool _S1031;
        if(_S1030)
        {
            _S1031 = rc_0 == 3U;
        }
        else
        {
            _S1031 = false;
        }
        if(_S1031)
        {
            return Shift_x24init_0(_S1029 * make_float3 (_S1025) / make_float3 (r_2->jac), density_4 / r_2->jac);
        }
        bool _S1032 = rc_0 == 0U;
        if(_S1032)
        {
            _S1031 = end_type_1 == 3U;
        }
        else
        {
            _S1031 = false;
        }
        if(_S1031)
        {
            _S1031 = b_3 == end_1;
        }
        else
        {
            _S1031 = false;
        }
        if(_S1031)
        {
            _S1031 = !prev_0->rough;
        }
        else
        {
            _S1031 = false;
        }
        if(_S1031)
        {
            return Shift_x24init_0(_S1029 * make_float3 (_S1025), 1.0f);
        }
        return _S1021;
    }
    Reservoir candidate_2 = *chain_0;
    uint _S1033 = chain_0->path;
    uint _S1034 = extractBits_0(chain_0->path, 10U, 2U);
    bool _S1035 = _S1034 == 1U;
    if(_S1035)
    {
        uint _S1036 = extractBits_0(_S1033, 5U, 5U);
        bool _S1037 = _S1036 == b_3;
        float _S1038 = _slang_select(_S1037, 1.0f,_S1025);
        float3  _S1039 = safeDivide(_S1029 * make_float3 (_S1038), chain_throughput_0);
        (&candidate_2)->radiance = _S1039;
        uint _S1040 = suffixBounces(counts_2, chain_0->bounces, true, blurs_1);
        (&candidate_2)->bounces = _S1040;
    }
    else
    {
        bool _S1041 = prev_0->rough;
        if(_S1041)
        {
            uint _S1042 = insertBits_0(strata_0, b_3 + 1U, 5U, 5U);
            uint _S1043 = insertBits_0(_S1042, 3U, 10U, 2U);
            uint _S1044 = insertBits_0(_S1043, _S1026, 15U, 3U);
            bool _S1045 = prev_0->inside;
            uint _S1046 = _slang_select(_S1045, 1U,0U);
            uint _S1047 = insertBits_0(_S1044, _S1046, 22U, 1U);
            (&candidate_2)->path = _S1047;
            (&candidate_2)->jac = prev_0->pdf;
            (&candidate_2)->dir = _S1024;
        }
    }
    float3  _S1048 = _S1029 * make_float3 (_S1025);
    Reservoir _S1049 = withEnd(candidate_2, 3U, b_3, _S1048, counts_2);
    offer(sel_1, _S1049, _S1048 * make_float3 (scale_2) / make_float3 (density_4));
    return _S1021;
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
    uint seed_1;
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
    NEEVertex _S1050;
    (&_S1050)->none = none_0;
    (&_S1050)->pdf = pdf_3;
    (&_S1050)->origin = origin_5;
    (&_S1050)->smooth_n = smooth_n_4;
    (&_S1050)->start = start_3;
    return _S1050;
}

static __device__ Vertex Vertex_x24init_0(bool rough_1, uint lobe_1, float pdf_4, float cos_0, bool inside_0)
{
    Vertex _S1051;
    (&_S1051)->rough = rough_1;
    (&_S1051)->lobe = lobe_1;
    (&_S1051)->pdf = pdf_4;
    (&_S1051)->cos = cos_0;
    (&_S1051)->inside = inside_0;
    return _S1051;
}

__device__ uint noiseAddress(uint origin_6, uint bounce_0)
{
    uint2  _S1052 = make_uint2 (origin_6 & 2047U, (origin_6 >> 11U) & 2047U);
    uint _S1053 = 64U + bounce_0 * 17U;
    uint _S1054 = (fkBlueNoiseSize());
    uint2  _S1055 = noiseOffset(_S1053, _S1054);
    uint2  _S1056 = (_S1052 + _S1055) & make_uint2 (2047U);
    return ((_S1056.x) | ((_S1056.y) << 11U)) | ((origin_6 >> 22U) << 22U);
}

__device__ bool withinLimits(uint counts_4, uint limits_0)
{
    return (((limits_0 | 545392672U) - (counts_4 & 3749574623U)) & 545392672U) == 545392672U;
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
    float3  _S1057 = exp_0(- scatter_0 * make_float3 (distance_1));
    float3  _S1058 = make_float3 (3.0f) * exp_0(- extinction_0 * make_float3 (distance_1));
    float3  _S1059 = _S1058 / make_float3 (_S1057.x + _S1057.y + _S1057.z);
    float3  _S1060 = scatter_0 * _S1058 / make_float3 (dot_0(scatter_0, _S1057));
    float3  _S1061 = _slang_select(scatters_0, _S1060,_S1059);
    return _S1061;
}

static __device__ uint arrivalLobe_0(uint b_5, uint prev_lobe_0)
{
    bool _S1062 = b_5 > 0U;
    uint _S1063 = _slang_select(_S1062, prev_lobe_0,3U);
    return _S1063;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_1, uint depth_3, uint lobe_2, bool surface_4, float length_2, float width_1, FKHit * own_0, bool fiber_0)
{
    ShadowContext _S1064;
    (&_S1064)->extinction_behind = extinction_behind_0;
    (&_S1064)->extinction_front = extinction_front_0;
    (&_S1064)->fillings = fillings_0;
    (&_S1064)->side = side_1;
    (&_S1064)->depth = depth_3;
    (&_S1064)->lobe = lobe_2;
    (&_S1064)->surface = surface_4;
    (&_S1064)->length = length_2;
    (&_S1064)->width = width_1;
    (&_S1064)->own = *own_0;
    (&_S1064)->fiber = fiber_0;
    return _S1064;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1065 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1065)
    {
        return 0.07957746833562851f;
    }
    float _S1066 = g_0 * g_0;
    float _S1067 = 1.0f + _S1066 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1066) * 0.25f * 0.31830987334251404f / (_S1067 * (F32_sqrt((_S1067))));
}

__device__ bool blurs(float filter_0, float min_pdf_1)
{
    bool _S1068 = filter_0 < 4.294967296e+09f;
    bool _S1069;
    if(_S1068)
    {
        _S1069 = (filter_0 * min_pdf_1) < 1.0f;
    }
    else
    {
        _S1069 = false;
    }
    return _S1069;
}

__device__ float survivalProbability(float3  throughput_2, float density_6)
{
    return (F32_min(((F32_max(((F32_max((throughput_2.x), ((F32_max((throughput_2.y), (throughput_2.z)))))) / density_6), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_8)
{
    float2  _S1070 = drawPair(random_state_8, 11U);
    float _S1071 = 1.0f - 2.0f * _S1070.x;
    float _S1072 = (F32_sqrt(((F32_max((1.0f - _S1071 * _S1071), (0.0f))))));
    float _S1073 = 6.28318548202514648f * _S1070.y;
    return make_float3 (_S1072 * (F32_cos((_S1073))), _S1072 * (F32_sin((_S1073))), _S1071);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_12, uint random_state_9, float * pdf_5)
{
    bool _S1074 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1074)
    {
        *pdf_5 = 0.07957746833562851f;
        float3  _S1075 = isotropic_0(random_state_9);
        return _S1075;
    }
    float2  _S1076 = drawPair(random_state_9, 11U);
    float _S1077 = g_1 * g_1;
    float _S1078 = 2.0f * g_1;
    float _S1079 = (1.0f - _S1077) / (1.0f - g_1 + _S1078 * _S1076.x);
    float _S1080 = clamp_0((1.0f + _S1077 - _S1079 * _S1079) / _S1078, -1.0f, 1.0f);
    float _S1081 = (F32_sqrt(((F32_max((1.0f - _S1080 * _S1080), (0.0f))))));
    float _S1082 = 6.28318548202514648f * _S1076.y;
    float _S1083 = phaseHG_0(g_1, _S1080);
    *pdf_5 = _S1083;
    float3  _S1084 = tangentToWorld(make_float3 (_S1081 * (F32_cos((_S1082))), _S1080, _S1081 * (F32_sin((_S1082)))), dir_12);
    float3  _S1085 = ((((_S1084)) * make_float3(rnorm3df(((_S1084)).x, ((_S1084)).y, ((_S1084)).z))));
    return _S1085;
}

__device__ uint counted(uint counts_5, uint kind_0)
{
    uint _S1086 = 1U << kind_0;
    uint _S1087 = extractBits_0(counts_5, kind_0, 5U);
    bool _S1088 = _S1087 < 31U;
    uint _S1089 = _slang_select(_S1088, _S1086,0U);
    return counts_5 + _S1089;
}

__device__ uint taken(uint counts_6, uint kind_1)
{
    uint _S1090 = counted(counts_6 & 3749574623U, kind_1);
    return _S1090 | (32U << kind_1);
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_1, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_2, float velvet_0, float3  toon_2, float dispersion_0, float coat_3, float coat_roughness_0, float coat_ior_0, float3  coat_tint_0, float3  coat_normal_0)
{
    BSDFMaterial _S1091;
    (&_S1091)->albedo = albedo_1;
    (&_S1091)->emissive = emissive_1;
    (&_S1091)->roughness = roughness_0;
    (&_S1091)->metallic = metallic_0;
    (&_S1091)->transmission = transmission_0;
    (&_S1091)->ior = ior_1;
    (&_S1091)->absorption = absorption_0;
    (&_S1091)->specular_tint = specular_tint_0;
    (&_S1091)->specular_level = specular_level_0;
    (&_S1091)->translucent = translucent_0;
    (&_S1091)->sheen = sheen_2;
    (&_S1091)->sheen_roughness = sheen_roughness_0;
    (&_S1091)->anisotropy = anisotropy_0;
    (&_S1091)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1091)->tangent = tangent_2;
    (&_S1091)->velvet = velvet_0;
    (&_S1091)->toon = toon_2;
    (&_S1091)->dispersion = dispersion_0;
    (&_S1091)->coat = coat_3;
    (&_S1091)->coat_roughness = coat_roughness_0;
    (&_S1091)->coat_ior = coat_ior_0;
    (&_S1091)->coat_tint = coat_tint_0;
    (&_S1091)->coat_normal = coat_normal_0;
    return _S1091;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1092;
    (&_S1092)->scatter = scatter_1;
    (&_S1092)->extinction = extinction_1;
    (&_S1092)->g = g_2;
    return _S1092;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_5, float3  geometry_n_3, float geometry_offset_2, BSDFMaterial * material_18, bool skip_0, uint random_state_10, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0, uint closure_offset_0, uint closure_count_0)
{
    FKSurface _S1093;
    (&_S1093)->smooth_n = smooth_n_5;
    (&_S1093)->geometry_n = geometry_n_3;
    (&_S1093)->geometry_offset = geometry_offset_2;
    (&_S1093)->material = *material_18;
    (&_S1093)->skip = skip_0;
    (&_S1093)->random_state = random_state_10;
    (&_S1093)->coverage = coverage_0;
    (&_S1093)->encloses = encloses_0;
    (&_S1093)->volume = *volume_0;
    (&_S1093)->fills = fills_0;
    (&_S1093)->hair = hair_0;
    (&_S1093)->closure_offset = closure_offset_0;
    (&_S1093)->closure_count = closure_count_0;
    return _S1093;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_5, float u_1)
{
    float _S1094 = surface_5->coverage;
    bool _S1095 = u_1 < _S1094;
    if(_S1095)
    {
        return *surface_5;
    }
    float3  _S1096 = make_float3 (0.0f);
    float3  _S1097 = make_float3 (1.0f);
    BSDFMaterial _S1098 = Material_x24init_0(_S1096, _S1096, 0.0f, 0.0f, 0.0f, 0.0f, _S1096, _S1097, 1.0f, _S1096, _S1096, 0.5f, 0.0f, 0.0f, _S1096, 0.0f, _S1096, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1097, _S1096);
    BSDFMaterial material_19 = _S1098;
    (&material_19)->albedo = _S1097;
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
    bool _S1099 = transmission_1 > 0.0f;
    bool _S1100;
    if(_S1099)
    {
        _S1100 = true;
    }
    else
    {
        _S1100 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1101 = _slang_select(_S1100, 1.0f,-1.0f);
    return _S1101;
}

static __device__ bool arrivesBehind_0(float3  dir_13, float3  n_10)
{
    return (dot_0(dir_13, n_10)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_6, float3  dir_14)
{
    float3  _S1102 = surface_6->geometry_n;
    float _S1103 = facingSign((&surface_6->material)->transmission, surface_6->geometry_n, dir_14);
    FKSurface faced_0 = *surface_6;
    float3  _S1104 = surface_6->smooth_n * make_float3 (_S1103);
    (&faced_0)->smooth_n = _S1104;
    float3  _S1105 = _S1102 * make_float3 (_S1103);
    (&faced_0)->geometry_n = _S1105;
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
    float3  _S1106 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_2) * log_0(_S1106));
}

__device__ bool dispersive(BSDFMaterial material_20)
{
    bool _S1107 = (material_20.dispersion) > 0.0f;
    bool _S1108;
    if(_S1107)
    {
        _S1108 = (material_20.ior) != 1.0f;
    }
    else
    {
        _S1108 = false;
    }
    return _S1108;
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
        uint _S1109 = (low_1 + high_1 + 1U) / 2U;
        bool _S1110 = (WAVELENGTH_CDF_0[_S1109]) <= u_2;
        if(_S1110)
        {
            low_1 = _S1109;
        }
        else
        {
            uint _S1111 = _S1109 - 1U;
            high_1 = _S1111;
        }
    }
    uint _S1112 = low_1;
    float _S1113 = WAVELENGTH_CDF_0[low_1 + 1U] - WAVELENGTH_CDF_0[low_1];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_1) + (u_2 - WAVELENGTH_CDF_0[_S1112]) / _S1113), _S1113 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_8)
{
    float _S1114 = clamp_0((wavelength_8 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1115 = (U32_min((uint(_S1114)), (79U)));
    uint _S1116 = 3U * _S1115;
    float3  _S1117 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1116], WAVELENGTH_WEIGHTS_0[_S1116 + 1U], WAVELENGTH_WEIGHTS_0[_S1116 + 2U]);
    float3  _S1118 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1116 + 3U], WAVELENGTH_WEIGHTS_0[_S1116 + 4U], WAVELENGTH_WEIGHTS_0[_S1116 + 5U]);
    return _S1117 + (_S1118 - _S1117) * make_float3 (_S1114 - float(_S1115));
}

__device__ float blurOf(float filter_1, float min_pdf_2)
{
    float _S1119 = (F32_sqrt(((F32_sqrt((1.0f - filter_1 * min_pdf_2))) * 0.5f)));
    bool _S1120 = blurs(filter_1, min_pdf_2);
    float _S1121 = _slang_select(_S1120, _S1119,0.0f);
    return _S1121;
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_21)
{
    float _S1122 = rgb_to_greyscale(material_21->translucent);
    return _S1122 > 0.0f;
}

__device__ float dispersedIor(float ior_2, float dispersion_1, float wavelength_9)
{
    bool _S1123 = !(dispersion_1 > 0.0f);
    if(_S1123)
    {
        return ior_2;
    }
    float _S1124 = (ior_2 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    return ior_2 + _S1124 * (1.0f / (wavelength_9 * wavelength_9) - 2.89662933349609375f);
}

__device__ float2  vertexEta(BSDFMaterial material_22, float n_dot_v_0)
{
    bool _S1125 = n_dot_v_0 < 0.0f;
    float _S1126 = _slang_select(_S1125, material_22.ior,1.0f);
    float _S1127 = _slang_select(_S1125, 1.0f,material_22.ior);
    return make_float2 (_S1126, _S1127);
}

__device__ float2  wavelengthEta(BSDFMaterial material_23, float n_dot_v_1, float wavelength_10)
{
    BSDFMaterial refractive_0 = material_23;
    bool _S1128 = wavelength_10 > 0.0f;
    if(_S1128)
    {
        float _S1129 = dispersedIor(material_23.ior, material_23.dispersion, wavelength_10);
        (&refractive_0)->ior = _S1129;
    }
    float2  _S1130 = vertexEta(refractive_0, n_dot_v_1);
    return _S1130;
}

__device__ bool neeDecision(BSDFMaterial material_24, float n_dot_v_2, float eta_i_6, float eta_o_5)
{
    float _S1131 = fresnel((F32_abs((n_dot_v_2))), eta_i_6, eta_o_5);
    float3  _S1132 = mix_0(make_float3 (_S1131), material_24.albedo, material_24.metallic);
    float _S1133 = rgb_to_greyscale(_S1132);
    float _S1134 = (F32_max(((1.0f - _S1133) * (1.0f - material_24.metallic) * (1.0f - material_24.transmission)), (0.0f)));
    bool _S1135 = _S1134 > 0.03999999910593033f;
    bool _S1136;
    if(_S1135)
    {
        _S1136 = true;
    }
    else
    {
        _S1136 = (material_24.roughness) > 0.10000000149011612f;
    }
    return _S1136;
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
            BSDFMaterial _S1137 = (fkClosureMaterial((offset_3), (k_4)));
            BSDFMaterial _S1138 = pathMaterial(_S1137, wavelength_11);
            BSDFMaterial _S1139 = blurred(_S1138, blur_3);
            bool _S1140 = neeDecision(_S1139, n_dot_v_3, eta_i_7, eta_o_6);
            nee_0 = _S1140;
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
    MediumSides _S1141;
    (&_S1141)->behind = *behind_1;
    (&_S1141)->front = *front_0;
    (&_S1141)->fillings = fillings_1;
    (&_S1141)->face = face_1;
    return _S1141;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_7, FKMedium * medium_0, uint filling_1, float3  dir_15, FKMedium * outside_0)
{
    float3  _S1142 = surface_7->geometry_n;
    MediumSides _S1143 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_1), surface_7->geometry_n);
    MediumSides sides_0 = _S1143;
    bool _S1144 = surface_7->encloses;
    if(_S1144)
    {
        (&sides_0)->behind = surface_7->volume;
        *&((&(&sides_0)->fillings)->x) = surface_7->fills;
        bool _S1145 = (dot_0(dir_15, _S1142)) > 0.0f;
        if(_S1145)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_8, bool turned_1, float3  extinction_2, uint filling_2, float3  dir_16, uint depth_4, uint lobe_3, float length_3, float width_2, FKHit * own_1, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1146 = surface_8->geometry_n;
    ShadowContext _S1147 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_2), surface_8->geometry_n, depth_4, lobe_3, true, length_3, width_2, own_1, fiber_1);
    bool _S1148 = surface_8->encloses;
    ShadowContext context_4;
    if(_S1148)
    {
        FKSurface faced_1 = *surface_8;
        float3  _S1149 = - _S1146;
        float3  _S1150 = _slang_select(turned_1, _S1149,_S1146);
        (&faced_1)->geometry_n = _S1150;
        FKMedium _S1151 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1152 = faced_1;
        FKMedium _S1153 = _S1151;
        MediumSides _S1154 = mediumSides_0(&_S1152, &_S1153, filling_2, dir_16, outside_1);
        ShadowContext _S1155 = ShadowContext_x24init_0(_S1154.behind.extinction, _S1154.front.extinction, _S1154.fillings, _S1146, depth_4, lobe_3, true, length_3, width_2, own_1, fiber_1);
        if(turned_1)
        {
            uint2  _S1156 = _S1154.fillings;
            ShadowContext _S1157 = ShadowContext_x24init_0(_S1154.front.extinction, _S1154.behind.extinction, uint2 {_S1156.y, _S1156.x}, _S1146, depth_4, lobe_3, true, length_3, width_2, own_1, fiber_1);
            context_4 = _S1157;
        }
        else
        {
            context_4 = _S1155;
        }
    }
    else
    {
        context_4 = _S1147;
    }
    return context_4;
}

__device__ __noinline__ float3  closuresBSDF(float3  in_dir_8, float3  out_dir_2, float3  n_11, uint offset_4, uint count_5, float wavelength_12, float blur_4, uint mask_4, float eta_i_8, float eta_o_7, bool refracted_6, uint random_state_11, float * density_7)
{
    float3  _S1158;
    uint i_21;
    FixedArray<float3 , 6>  terms_4;
    FixedArray<float, 6>  pdfs_5;
    for(;;)
    {
        float3  _S1159 = make_float3 (0.0f);
        _S1158 = _S1159;
        FixedArray<float3 , 6>  _S1160 = { { _S1159, _S1159, _S1159, _S1159, _S1159, _S1159 } };
        terms_4[int(0)] = _S1159;
        terms_4[int(1)] = _S1159;
        terms_4[int(2)] = _S1159;
        terms_4[int(3)] = _S1159;
        terms_4[int(4)] = _S1159;
        terms_4[int(5)] = _S1159;
        FixedArray<float, 6>  _S1161 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S1162 = (fkClosureWeight((offset_4), (k_6)));
            float total_3 = total_2 + _S1162;
            uint k_7 = k_6 + 1U;
            k_6 = k_7;
            total_2 = total_3;
        }
        bool _S1163 = !(total_2 > 0.0f);
        if(_S1163)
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
            BSDFMaterial _S1164 = (fkClosureMaterial((offset_4), (k_6)));
            BSDFMaterial _S1165 = pathMaterial(_S1164, wavelength_12);
            BSDFMaterial _S1166 = blurred(_S1165, blur_4);
            Facets _S1167 = drawFacets(in_dir_8, n_11, _S1166, random_state_11);
            FixedArray<float3 , 6>  throughputs_2;
            FixedArray<float, 6>  lp_1;
            BSDF(in_dir_8, out_dir_2, n_11, _S1166, eta_i_8, eta_o_7, refracted_6, _S1167, &throughputs_2, &lp_1);
            float _S1168 = (fkClosureWeight((offset_4), (k_6)));
            uint _S1169 = droppedLobes(mask_4, _S1166);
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
                bool _S1170 = (lp_1[i_21]) > 0.0f;
                if(_S1170)
                {
                    float3  _S1171 = make_float3 (_S1168) * throughputs_2[i_21] * make_float3 (lp_1[i_21]);
                    bool _S1172 = ((_S1169 >> i_21) & 1U) == 1U;
                    float3  _S1173 = _slang_select(_S1172, _S1159,_S1171);
                    float3  _S1174 = terms_4[i_21] + _S1173;
                    terms_4[i_21] = _S1174;
                    float _S1175 = _S1168 / total_2 * lp_1[i_21];
                    float _S1176 = pdfs_5[i_21] + _S1175;
                    pdfs_5[i_21] = _S1176;
                    float _S1177 = *density_7 + _S1175;
                    *density_7 = _S1177;
                }
                else
                {
                }
                uint i_22 = i_21 + 1U;
                i_21 = i_22;
            }
            uint k_8 = k_6 + 1U;
            k_6 = k_8;
        }
        break;
    }
    i_21 = 0U;
    float3  f_9 = _S1158;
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

static __device__ float3  closuresLight_0(float3  in_dir_9, TreeSample * light_2, FKSurface * surface_9, float wavelength_13, float blur_5, uint mask_5, float2  eta_3, bool competing_4)
{
    float3  _S1178 = light_2->dir;
    bool _S1179 = (dot_0(surface_9->geometry_n, - in_dir_9) * dot_0(surface_9->geometry_n, light_2->dir)) <= 0.0f;
    float density_8;
    float3  _S1180 = closuresBSDF(in_dir_9, _S1178, surface_9->smooth_n, surface_9->closure_offset, surface_9->closure_count, wavelength_13, blur_5, mask_5, eta_3.x, eta_3.y, _S1179, surface_9->random_state, &density_8);
    bool _S1181;
    if(competing_4)
    {
        _S1181 = (light_2->density) != 0.0f;
    }
    else
    {
        _S1181 = false;
    }
    float3  _S1182 = _S1180 * light_2->radiance;
    float _S1183 = light_2->density * light_2->density;
    float _S1184 = _S1183 / (_S1183 + density_8 * density_8);
    float _S1185 = _slang_select(_S1181, _S1184,1.0f);
    return _S1182 * make_float3 (_S1185);
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_10, TreeSample * light_3, float3  smooth_n_6, float3  geometry_n_4, BSDFMaterial * material_25, float eta_i_9, float eta_o_8, bool competing_5, Facets * facets_3, uint mask_6)
{
    float3  _S1186 = light_3->dir;
    bool _S1187 = (dot_0(geometry_n_4, - in_dir_10) * dot_0(geometry_n_4, light_3->dir)) <= 0.0f;
    FixedArray<float3 , 6>  throughputs_3;
    FixedArray<float, 6>  pdfs_6;
    BSDF(in_dir_10, _S1186, smooth_n_6, *material_25, eta_i_9, eta_o_8, _S1187, *facets_3, &throughputs_3, &pdfs_6);
    bool _S1188;
    if(competing_5)
    {
        _S1188 = (light_3->density) != 0.0f;
    }
    else
    {
        _S1188 = false;
    }
    float3  _S1189 = make_float3 (0.0f);
    uint _S1190 = droppedLobes(mask_6, *material_25);
    uint i_24 = 0U;
    float3  f_11 = _S1189;
    for(;;)
    {
        if(i_24 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1191 = (pdfs_6[i_24]) > 0.0f;
        bool _S1192;
        if(_S1191)
        {
            _S1192 = ((_S1190 >> i_24) & 1U) == 0U;
        }
        else
        {
            _S1192 = false;
        }
        if(_S1192)
        {
            float3  f_12;
            if(_S1188)
            {
                float _S1193 = light_3->density;
                float _S1194 = pdfs_6[i_24] / light_3->density;
                float3  f_13 = f_11 + throughputs_3[i_24] * make_float3 (pdfs_6[i_24]) / make_float3 (_S1193 * (1.0f + _S1194 * _S1194));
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
    float3  _S1195 = f_11 * light_3->radiance;
    float3  _S1196 = _S1195 * make_float3 (light_3->density);
    float3  _S1197 = _slang_select(_S1188, _S1196,_S1195);
    return _S1197;
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_3, uint random_state_12, bool refracted_7, uint lobe_4, float pdf_6)
{
    SampleBSDF _S1198;
    (&_S1198)->unit_direction = unit_direction_1;
    (&_S1198)->throughput = throughput_3;
    (&_S1198)->random_state = random_state_12;
    (&_S1198)->refracted = refracted_7;
    (&_S1198)->lobe = lobe_4;
    (&_S1198)->pdf = pdf_6;
    return _S1198;
}

struct ClosurePick_0
{
    BSDFMaterial material_26;
    Facets facets_4;
    float total_4;
};

static __device__ ClosurePick_0 ClosurePick_x24init_0(BSDFMaterial * material_27, Facets * facets_5, float total_5)
{
    ClosurePick_0 _S1199;
    (&_S1199)->material_26 = *material_27;
    (&_S1199)->facets_4 = *facets_5;
    (&_S1199)->total_4 = total_5;
    return _S1199;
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
        float _S1200 = (fkClosureWeight((offset_5), (k_9)));
        float total_7 = total_6 + _S1200;
        uint k_10 = k_9 + 1U;
        k_9 = k_10;
        total_6 = total_7;
    }
    float3  _S1201 = make_float3 (0.0f);
    float3  _S1202 = make_float3 (1.0f);
    Facets _S1203 = Facets_x24init_0(_S1201, _S1201);
    BSDFMaterial _S1204 = Material_x24init_0(_S1201, _S1201, 0.0f, 0.0f, 0.0f, 0.0f, _S1201, _S1202, 1.0f, _S1201, _S1201, 0.5f, 0.0f, 0.0f, _S1201, 0.0f, _S1201, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1202, _S1201);
    Facets _S1205 = _S1203;
    ClosurePick_0 _S1206 = ClosurePick_x24init_0(&_S1204, &_S1205, 0.0f);
    ClosurePick_0 picked_0 = _S1206;
    (&picked_0)->total_4 = total_6;
    bool _S1207 = !(total_6 > 0.0f);
    if(_S1207)
    {
        return picked_0;
    }
    Random _S1208 = draw(random_state_13, 2147483650U);
    float _S1209 = _S1208.value * total_6;
    uint pick_2 = 0U;
    float u_3 = _S1209;
    for(;;)
    {
        uint _S1210 = pick_2 + 1U;
        if(_S1210 < count_6)
        {
        }
        else
        {
            break;
        }
        float _S1211 = (fkClosureWeight((offset_5), (pick_2)));
        bool _S1212 = !(u_3 >= _S1211);
        if(_S1212)
        {
            break;
        }
        float u_4 = u_3 - _S1211;
        pick_2 = _S1210;
        u_3 = u_4;
    }
    BSDFMaterial _S1213 = (fkClosureMaterial((offset_5), (pick_2)));
    BSDFMaterial _S1214 = pathMaterial(_S1213, wavelength_14);
    BSDFMaterial _S1215 = blurred(_S1214, blur_6);
    (&picked_0)->material_26 = _S1215;
    Facets _S1216 = drawFacets(in_dir_11, smooth_n_7, (&picked_0)->material_26, random_state_13);
    (&picked_0)->facets_4 = _S1216;
    return picked_0;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_10, float3  n_i_11, float n_i_dot_v_3, BSDFMaterial material_28, Weights w_14, uint random_state_14)
{
    float2  _S1217 = drawPair(random_state_14, 3U);
    float _S1218 = _S1217.x;
    float _S1219 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1218 * _S1218))))));
    float _S1220 = 6.28318548202514648f * _S1217.y;
    float3  _S1221 = tangentToWorld(make_float3 (_S1219 * (F32_cos((_S1220))), _S1218, _S1219 * (F32_sin((_S1220)))), n_i_11);
    float3  _S1222 = _S1221 + v_10;
    float3  _S1223 = ((((_S1222)) * make_float3(rnorm3df(((_S1222)).x, ((_S1222)).y, ((_S1222)).z))));
    float3  _S1224 = sheenVelvetBSDF(_S1221, v_10, _S1223, n_i_11, material_28, w_14);
    float _S1225 = sheenVelvetPDF(_S1218, n_i_dot_v_3, w_14);
    return SampleBSDF_x24init_0(_S1221, _S1224, random_state_14, false, 4U, _S1225);
}

__device__ __forceinline__ SampleBSDF coatSample(float3  in_dir_12, float3  v_11, float3  coat_h_4, CoatFrame coat_frame_5, Weights w_15, uint random_state_15)
{
    float3  _S1226 = reflect_0(in_dir_12, coat_h_4);
    float3  _S1227 = ((((_S1226)) * make_float3(rnorm3df(((_S1226)).x, ((_S1226)).y, ((_S1226)).z))));
    float3  _S1228 = coatBSDF(w_15);
    float _S1229 = coatPDF(v_11, coat_h_4, coat_frame_5, w_15);
    return SampleBSDF_x24init_0(_S1227, _S1228, random_state_15, false, 5U, _S1229);
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1230 = (F32_sqrt((random_1_0)));
    float _S1231 = 6.28318548202514648f * random_2_0;
    float _S1232 = _S1230 * (F32_cos((_S1231)));
    float _S1233 = _S1230 * (F32_sin((_S1231)));
    float _S1234 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1232 * _S1232 - _S1233 * _S1233))))));
    return make_float3 (_S1232, _S1234, _S1233);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_5, float3  n_i_12, float n_i_dot_v_4, BSDFMaterial material_29, Weights w_16, uint random_state_16)
{
    float2  _S1235 = drawPair(random_state_16, 3U);
    float3  _S1236 = sampleCosWeightedHemisphere(_S1235.x, _S1235.y);
    bool _S1237 = u_5 < (w_16.p_diffuse * w_16.translucent_share);
    float _S1238 = _S1236.y;
    float _S1239 = - _S1238;
    float _S1240 = _slang_select(_S1237, _S1239,_S1238);
    float3  _S1241 = tangentToWorld(make_float3 (_S1236.x, _S1240, _S1236.z), n_i_12);
    float3  _S1242 = diffuseBSDF(_S1241, n_i_12, material_29, w_16);
    float _S1243 = diffusePDF(_S1240, n_i_dot_v_4, material_29, w_16);
    return SampleBSDF_x24init_0(_S1241, _S1242, random_state_16, _S1237, 0U, _S1243);
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_13, ToonProfile profile_3, Weights w_17, uint random_state_17)
{
    float2  _S1244 = drawPair(random_state_17, 3U);
    float _S1245 = _S1244.x * profile_3.norm / 6.28318548202514648f;
    float core_0;
    if(profile_3.glossy)
    {
        float _S1246 = (F32_acos((clamp_0(1.0f - _S1245, -1.0f, 1.0f))));
        core_0 = _S1246;
    }
    else
    {
        float _S1247 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1245)))), (1.0f))))));
        core_0 = _S1247;
    }
    float _S1248 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1249 = core_0 < (profile_3.a);
    float _S1250 = _slang_select(_S1249, core_0,_S1248);
    float t_3 = _S1250;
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
        float _S1251 = toonP(t_3, profile_3.a, profile_3.s);
        float _S1252 = _S1251 * (F32_sin((t_3)));
        float _S1253 = (F32_cos((t_3)));
        float _S1254 = _slang_select(profile_3.glossy, 1.0f,_S1253);
        float _S1255 = _S1252 * _S1254;
        float _S1256 = toonIntegral(t_3, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1257 = (_S1256 - _S1245) / _S1255;
        bool _S1258 = _S1255 > 0.0f;
        float _S1259 = _slang_select(_S1258, _S1257,0.0f);
        float _S1260 = clamp_0(t_3 - _S1259, 0.0f, profile_3.b);
        int k_12 = k_11 + int(1);
        t_3 = _S1260;
        k_11 = k_12;
    }
    float _S1261 = 6.28318548202514648f * _S1244.y;
    float _S1262 = (F32_sin((t_3)));
    float3  _S1263 = tangentToWorld(make_float3 (_S1262 * (F32_cos((_S1261))), (F32_cos((t_3))), _S1262 * (F32_sin((_S1261)))), profile_3.axis);
    float3  _S1264 = toonBSDF(_S1263, n_i_13, profile_3, w_17);
    bool _S1265 = (dot_0(n_i_13, _S1263)) < 0.0f;
    float _S1266 = toonPDF(_S1263, n_i_13, profile_3, w_17);
    return SampleBSDF_x24init_0(_S1263, _S1264, random_state_17, _S1265, 6U, _S1266);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_2, float3  n_i_14, float alpha_7, AnisotropicFrame frame_5, BSDFMaterial material_30, Weights w_18, float pdf_h_2, float eta_i_10, float eta_o_9, uint random_state_18)
{
    float _S1267 = maskingG1(w_18.refracted, n_i_14, -1.0f, alpha_7, frame_5);
    float3  _S1268 = refractBSDF(_S1267, material_30, w_18);
    float _S1269 = refractPDF(dot_0(w_18.refracted, ggx_n_2), pdf_h_2, w_18, eta_i_10, eta_o_9);
    return SampleBSDF_x24init_0(w_18.refracted, _S1268, random_state_18, true, 1U, _S1269);
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_13, float3  ggx_n_3, float3  n_i_15, float alpha_8, AnisotropicFrame frame_6, Weights w_19, float pdf_h_3, uint random_state_19)
{
    float3  _S1270 = reflect_0(in_dir_13, ggx_n_3);
    float3  _S1271 = ((((_S1270)) * make_float3(rnorm3df(((_S1270)).x, ((_S1270)).y, ((_S1270)).z))));
    float _S1272 = maskingG1(_S1271, n_i_15, 1.0f, alpha_8, frame_6);
    float3  _S1273 = reflectBSDF(_S1272, w_19);
    float _S1274 = reflectPDF(pdf_h_3, w_19);
    return SampleBSDF_x24init_0(_S1271, _S1273, random_state_19, false, 2U, _S1274);
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_14, float3  n_12, BSDFMaterial material_31, float eta_i_11, float eta_o_10, Facets facets_6, uint random_init_0, float2  screen_space_0)
{
    float3  _S1275 = negate_0(in_dir_14);
    float _S1276 = dot_0(n_12, _S1275);
    float _S1277 = sign_0(_S1276);
    float3  n_i_16 = n_12 * make_float3 (_S1277);
    float _S1278 = (F32_abs((_S1276)));
    float _S1279 = material_31.roughness;
    float _S1280 = _S1279 * _S1279;
    AnisotropicFrame _S1281 = anisotropicFrame(material_31, n_i_16);
    SheenProfile _S1282 = sheenProfile(_S1275, n_i_16, material_31);
    CoatFrame _S1283 = coatFrame(material_31, n_i_16);
    float3  _S1284 = coatSeries(_S1283, material_31);
    Weights _S1285 = lobeWeights(in_dir_14, _S1275, n_i_16, facets_6.h, facets_6.coat_h, facets_6.h, facets_6.coat_h, _S1281, _S1282, _S1283, _S1284, material_31, eta_i_11, eta_o_10);
    Random _S1286 = draw(random_init_0, 2U);
    bool _S1287 = (_S1286.value) < (_S1285.p_sheen_velvet);
    if(_S1287)
    {
        SampleBSDF _S1288 = sheenVelvetSample(_S1275, n_i_16, _S1278, material_31, _S1285, _S1286.state);
        return _S1288;
    }
    float _S1289 = _S1286.value - _S1285.p_sheen_velvet;
    bool _S1290 = _S1289 < (_S1285.p_coat);
    if(_S1290)
    {
        SampleBSDF _S1291 = coatSample(in_dir_14, _S1275, facets_6.coat_h, _S1283, _S1285, _S1286.state);
        return _S1291;
    }
    float _S1292 = _S1289 - _S1285.p_coat;
    bool _S1293 = _S1292 < (_S1285.p_diffuse);
    if(_S1293)
    {
        SampleBSDF _S1294 = diffuseSample(_S1292, n_i_16, _S1278, material_31, _S1285, _S1286.state);
        return _S1294;
    }
    bool _S1295 = _S1292 < (_S1285.p_diffuse + _S1285.p_toon);
    if(_S1295)
    {
        ToonProfile _S1296 = toonProfile(_S1275, n_i_16, material_31);
        SampleBSDF _S1297 = toonSample(n_i_16, _S1296, _S1285, _S1286.state);
        return _S1297;
    }
    float _S1298 = vndfPDF(_S1275, facets_6.h, n_i_16, _S1278, _S1280, _S1281, _S1285.v_dot_h);
    bool _S1299 = (_S1292 - _S1285.p_toon) < (_S1285.p_diffuse + _S1285.p_refract);
    if(_S1299)
    {
        SampleBSDF _S1300 = refractSample(facets_6.h, n_i_16, _S1280, _S1281, material_31, _S1285, _S1298, eta_i_11, eta_o_10, _S1286.state);
        return _S1300;
    }
    SampleBSDF _S1301 = reflectSample(in_dir_14, facets_6.h, n_i_16, _S1280, _S1281, _S1285, _S1298, _S1286.state);
    return _S1301;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_15, float3  out_dir_3, float3  n_13, float eta_i_12, float eta_o_11)
{
    float3  _S1302 = negate_0(in_dir_15);
    float3  _S1303 = negate_0(make_float3 (eta_i_12) * _S1302 + make_float3 (eta_o_11) * out_dir_3);
    float3  _S1304 = ((((_S1303)) * make_float3(rnorm3df(((_S1303)).x, ((_S1303)).y, ((_S1303)).z))));
    float _S1305 = sign_0(dot_0(n_13, _S1302));
    float _S1306 = sign_0(dot_0(_S1303, n_13 * make_float3 (_S1305)));
    return _S1304 * make_float3 (_S1306);
}

static __device__ __noinline__ float closuresDensity_0(float3  in_dir_16, float3  out_dir_4, float3  n_14, uint offset_6, uint count_7, float wavelength_15, float blur_7, float eta_i_13, float eta_o_12, bool refracted_8, uint random_state_20)
{
    float density_9;
    FixedArray<float3 , 6>  terms_5;
    FixedArray<float, 6>  pdfs_7;
    for(;;)
    {
        float3  _S1307 = make_float3 (0.0f);
        FixedArray<float3 , 6>  _S1308 = { { _S1307, _S1307, _S1307, _S1307, _S1307, _S1307 } };
        terms_5[int(0)] = _S1307;
        terms_5[int(1)] = _S1307;
        terms_5[int(2)] = _S1307;
        terms_5[int(3)] = _S1307;
        terms_5[int(4)] = _S1307;
        terms_5[int(5)] = _S1307;
        FixedArray<float, 6>  _S1309 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S1310 = (fkClosureWeight((offset_6), (k_13)));
            float total_9 = total_8 + _S1310;
            uint k_14 = k_13 + 1U;
            k_13 = k_14;
            total_8 = total_9;
        }
        bool _S1311 = !(total_8 > 0.0f);
        if(_S1311)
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
            BSDFMaterial _S1312 = (fkClosureMaterial((offset_6), (k_13)));
            BSDFMaterial _S1313 = pathMaterial(_S1312, wavelength_15);
            BSDFMaterial _S1314 = blurred(_S1313, blur_7);
            Facets _S1315 = drawFacets(in_dir_16, n_14, _S1314, random_state_20);
            FixedArray<float3 , 6>  throughputs_4;
            FixedArray<float, 6>  lp_2;
            BSDF(in_dir_16, out_dir_4, n_14, _S1314, eta_i_13, eta_o_12, refracted_8, _S1315, &throughputs_4, &lp_2);
            float _S1316 = (fkClosureWeight((offset_6), (k_13)));
            uint _S1317 = droppedLobes(0U, _S1314);
            uint i_26 = 0U;
            density_9 = density_10;
            for(;;)
            {
                if(i_26 < 6U)
                {
                }
                else
                {
                    break;
                }
                bool _S1318 = (lp_2[i_26]) > 0.0f;
                if(_S1318)
                {
                    float3  _S1319 = make_float3 (_S1316) * throughputs_4[i_26] * make_float3 (lp_2[i_26]);
                    bool _S1320 = ((_S1317 >> i_26) & 1U) == 1U;
                    float3  _S1321 = _slang_select(_S1320, _S1307,_S1319);
                    float3  _S1322 = terms_5[i_26] + _S1321;
                    terms_5[i_26] = _S1322;
                    float _S1323 = _S1316 / total_8 * lp_2[i_26];
                    float _S1324 = pdfs_7[i_26] + _S1323;
                    pdfs_7[i_26] = _S1324;
                    float density_11 = density_9 + _S1323;
                    density_9 = density_11;
                }
                else
                {
                }
                uint i_27 = i_26 + 1U;
                i_26 = i_27;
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
    uint _S1325 = insertBits_0(suffix_0, 0U, 24U, 5U);
    uint _S1326 = (limits_1 | 545392672U) - (counts_7 & 3749574623U) - _S1325;
    uint _S1327 = extractBits_0(counts_7, 24U, 5U);
    uint _S1328 = extractBits_0(suffix_0, 24U, 5U);
    bool _S1329 = _S1327 == _S1328;
    bool _S1330;
    if(_S1329)
    {
        _S1330 = (_S1326 & 545392672U) == 545392672U;
    }
    else
    {
        _S1330 = false;
    }
    return _S1330;
}

__device__ uint bounceKind(uint lobe_5, bool through_3)
{
    bool _S1331 = lobe_5 == 0U;
    bool _S1332;
    if(_S1331)
    {
        _S1332 = true;
    }
    else
    {
        _S1332 = lobe_5 == 4U;
    }
    if(_S1332)
    {
        _S1332 = true;
    }
    else
    {
        _S1332 = lobe_5 == 6U;
    }
    uint _S1333 = _slang_select(_S1332, 0U,6U);
    bool _S1334 = lobe_5 == 1U;
    if(_S1334)
    {
        _S1332 = true;
    }
    else
    {
        _S1332 = through_3;
    }
    uint _S1335 = _slang_select(_S1332, 12U,_S1333);
    return _S1335;
}

static __device__ bool boundsVolume_0(FKSurface * surface_10)
{
    return surface_10->encloses;
}

static __device__ float distance_3(float3  x_20, float3  y_5)
{
    return length_0(x_20 - y_5);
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
    float3  _S1336 = make_float3 (0.0f);
    Shift _S1337 = Shift_x24init_0(_S1336, 0.0f);
    uint _S1338 = first_r_0->path;
    uint _S1339 = extractBits_0(first_r_0->path, 0U, 5U);
    uint _S1340 = extractBits_0(_S1338, 5U, 5U);
    uint _S1341 = extractBits_0(_S1338, 10U, 2U);
    uint _S1342 = extractBits_0(_S1338, 12U, 3U);
    uint _S1343 = _S1340 - 1U;
    bool _S1344 = _S1342 == 3U;
    uint _S1345 = _slang_select(_S1344, 1U,0U);
    uint _S1346 = _S1339 + _S1345;
    bool _S1347 = _S1341 == 0U;
    uint _S1348 = _slang_select(_S1347, _S1346,_S1343);
    FKHit _S1349 = (fcptReservoirHit((*first_r_0)));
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
    bool _S1350 = wave_0->resume_0;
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
    if(_S1350)
    {
        ray_4 = wave_0->ray_3;
        hit_2 = wave_0->hit_1;
        float _S1351 = wave_0->spread_0;
        float _S1352 = wave_0->width_0;
        uint _S1353 = wave_0->layer_1;
        bool _S1354 = wave_0->passed_0;
        bool _S1355 = wave_0->passes_0;
        scatter_in_1 = wave_0->scatter_in_0;
        weight_3 = wave_0->weight_2;
        glowed_1 = wave_0->glowed_0;
        extinction_in_1 = wave_0->extinction_in_0;
        g_in_1 = wave_0->g_in_0;
        filling_3 = wave_0->filling_0;
        bool _S1356 = wave_0->turned_0;
        float3  _S1357 = wave_0->throughput_1;
        float _S1358 = wave_0->density_5;
        bool _S1359 = wave_0->is_inside_5;
        float _S1360 = wave_0->wavelength_7;
        float3  _S1361 = wave_0->spectral_weight_1;
        nee_vertex_2 = wave_0->nee_vertex_1;
        float _S1362 = wave_0->threshold_0;
        float3  _S1363 = wave_0->reconnection_0;
        prev_2 = wave_0->prev_1;
        float _S1364 = wave_0->sky_pdf_1;
        chain_2 = wave_0->chain_1;
        uint _S1365 = wave_0->strata_1;
        float3  _S1366 = wave_0->chain_throughput_1;
        spectral_weight_2 = _S1361;
        wavelength_16 = _S1360;
        sky_pdf_3 = _S1364;
        spread_3 = _S1351;
        density_13 = _S1358;
        throughput_4 = _S1357;
        is_inside_6 = _S1359;
        chain_throughput_2 = _S1366;
        strata_2 = _S1365;
        width_5 = _S1352;
        layer_2 = _S1353;
        passed_1 = _S1354;
        passes_1 = _S1355;
        turned_2 = _S1356;
        threshold_1 = _S1362;
        reconnection_1 = _S1363;
    }
    else
    {
        float3  _S1367 = first_3->x1 - first_3->x0;
        float3  _S1368 = ((((_S1367)) * make_float3(rnorm3df(((_S1367)).x, ((_S1367)).y, ((_S1367)).z))));
        FKRay _S1369 = Ray_x24init_0(first_3->x1, _S1368);
        ray_4 = _S1369;
        hit_2 = first_3->hit;
        scatter_in_1 = _S1336;
        float3  _S1370 = make_float3 (1.0f);
        weight_3 = _S1370;
        glowed_1 = _S1336;
        extinction_in_1 = _S1336;
        g_in_1 = 0.0f;
        filling_3 = 4294967295U;
        float _S1371 = first_3->spread;
        float _S1372 = first_3->width;
        float width_6 = _S1372 + _S1371 * length_0(_S1367);
        NEEVertex _S1373 = NEEVertex_x24init_0(true, 0.0f, _S1336, _S1336, _S1336);
        nee_vertex_2 = _S1373;
        Vertex _S1374 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
        prev_2 = _S1374;
        Reservoir _S1375 = (Reservoir{});
        chain_2 = _S1375;
        (&chain_2)->seed = first_r_0->seed;
        uint _S1376 = extractBits_0(_S1338, 24U, 8U);
        uint strata_3 = insertBits_0(0U, _S1376, 24U, 8U);
        (&chain_2)->path = strata_3;
        spectral_weight_2 = _S1370;
        wavelength_16 = 0.0f;
        sky_pdf_3 = 0.0f;
        spread_3 = _S1371;
        density_13 = 1.0f;
        throughput_4 = _S1370;
        is_inside_6 = false;
        chain_throughput_2 = _S1336;
        strata_2 = strata_3;
        width_5 = width_6;
        layer_2 = 0U;
        passed_1 = false;
        passes_1 = false;
        turned_2 = false;
        threshold_1 = 0.0f;
        reconnection_1 = _S1336;
    }
    uint _S1377 = (fcptMaxBounces());
    bool _S1378 = !sel_2->sums;
    uint last_b_1;
    if(_S1378)
    {
        uint _S1379 = (U32_min((_S1377), (30U)));
        last_b_1 = _S1379;
    }
    else
    {
        last_b_1 = _S1377;
    }
    float _S1380 = (fcptFilterGlossy());
    float _S1381 = 1.0f / _S1380;
    float _S1382 = (fcptFilterGlossy());
    bool _S1383 = _S1382 > 0.0f;
    float _S1384 = _slang_select(_S1383, _S1381,4.294967296e+09f);
    uint _S1385 = (fcptCaustics());
    bool _S1386 = (_S1385 & 1U) != 0U;
    uint _S1387 = _slang_select(_S1386, 0U,36U);
    bool _S1388 = (_S1385 & 2U) != 0U;
    uint _S1389 = _slang_select(_S1388, 0U,2U);
    uint _S1390 = _S1387 | _S1389;
    uint _S1391 = (fcptBounceLimits());
    uint _S1392 = extractBits_0(_S1391, 24U, 5U);
    bool _S1393 = _S1392 > 0U;
    uint limits_2;
    if(_S1393)
    {
        uint limits_3 = _S1391 - 16777216U;
        limits_2 = limits_3;
    }
    else
    {
        limits_2 = _S1391;
    }
    bool _S1394 = wave_0->resume_0;
    float min_pdf_4;
    bool diffused_1;
    bool layered_1;
    uint counts_9;
    if(_S1394)
    {
        uint _S1395 = wave_0->last_b_0;
        uint _S1396 = wave_0->counts_3;
        bool _S1397 = wave_0->layered_0;
        float _S1398 = wave_0->min_pdf_0;
        bool _S1399 = wave_0->diffused_0;
        diffused_1 = _S1399;
        min_pdf_4 = _S1398;
        counts_9 = _S1396;
        last_b_1 = _S1395;
        layered_1 = _S1397;
    }
    else
    {
        diffused_1 = false;
        min_pdf_4 = 4.294967296e+09f;
        counts_9 = 0U;
        layered_1 = false;
    }
    bool _S1400 = !wave_0->resume_0;
    float3  throughput_5;
    float3  front_n_0;
    float geometry_density_0;
    float density_14;
    bool viewed_1;
    bool collides_0;
    bool _S1401;
    bool _S1402;
    bool _S1403;
    bool _S1404;
    bool _S1405;
    bool scatter_2;
    bool is_inside_7;
    uint camera_b_1;
    uint b_7;
    int _S1406;
    Shift ended_0;
    if(_S1400)
    {
        float3  _S1407 = first_3->x0;
        (&ray_4)->origin = first_3->x0;
        float _S1408 = length_0(first_3->x1 - _S1407);
        (&hit_2)->distance = _S1408;
        FKMedium _S1409 = (fcptCameraMedium(((&ray_4)->unit_direction), ((&hit_2)->distance), (&filling_3)));
        uint _S1410 = filling_3;
        bool _S1411 = (fcptVaryingUsed());
        uint _S1412 = _slang_select(_S1411, _S1410,4294967295U);
        filling_3 = _S1412;
        scatter_in_1 = _S1409.scatter;
        extinction_in_1 = _S1409.extinction;
        g_in_1 = _S1409.g;
        float _S1413 = first_3->width;
        Reservoir _S1414 = chain_2;
        uint _S1415 = filling_3;
        for(;;)
        {
            bool _S1416 = (fcptVaryingUsed());
            if(_S1416)
            {
                viewed_1 = _S1415 != 4294967295U;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                float _S1417 = (fcptMajorant((_S1415)));
                bool _S1418 = _S1417 > 0.0f;
                collides_0 = _S1418;
            }
            else
            {
                bool _S1419 = any_0(scatter_in_1 > make_float3 (0.0f));
                collides_0 = _S1419;
            }
            if(replay_1)
            {
                _S1401 = 4294967295U == _S1348;
            }
            else
            {
                _S1401 = false;
            }
            if(_S1401)
            {
                _S1401 = _S1341 == 1U;
            }
            else
            {
                _S1401 = false;
            }
            if(_S1401)
            {
                _S1401 = collides_0;
            }
            else
            {
                _S1401 = false;
            }
            if(_S1401)
            {
                ended_0 = _S1337;
                width_5 = _S1413;
                throughput_5 = throughput_4;
                camera_b_1 = 4294967295U;
                viewed_1 = true;
                break;
            }
            bool _S1420 = (&prev_2)->rough;
            if(_S1420)
            {
                _S1401 = !collides_0;
            }
            else
            {
                _S1401 = false;
            }
            (&prev_2)->rough = _S1401;
            uint _S1421 = first_r_0->seed;
            uint _S1422 = stream(_S1421, 384U);
            uint tracking_0 = _S1422;
            float3  _S1423 = make_float3 (1.0f);
            weight_3 = _S1423;
            glowed_1 = _S1336;
            camera_b_1 = 4294967295U;
            width_5 = _S1413;
            for(;;)
            {
                if(((&hit_2)->instance_index) != 4294967295U)
                {
                }
                else
                {
                    _S1406 = int(1);
                    break;
                }
                float _S1424 = (&hit_2)->distance;
                if(viewed_1)
                {
                    float3  _S1425 = (&ray_4)->origin;
                    float3  _S1426 = (&ray_4)->unit_direction;
                    float _S1427 = (&hit_2)->distance;
                    bool _S1428 = camera_b_1 == 4294967295U;
                    uint _S1429 = _slang_select(_S1428, 0U,camera_b_1);
                    uint _S1430 = (&prev_2)->lobe;
                    uint _S1431 = _slang_select(_S1428, 3U,_S1430);
                    float _S1432 = (fcptTrackMedium((_S1415), (_S1425), (_S1426), (_S1427), (&tracking_0), (&weight_3), (&glowed_1), (&scatter_in_1), (&extinction_in_1), (&g_in_1), (_S1429), (_S1431), (_S1428)));
                    geometry_density_0 = _S1432;
                }
                else
                {
                    if(collides_0)
                    {
                        uint _S1433 = noiseAddress(_S1421, camera_b_1);
                        Random _S1434 = draw(_S1433, 10U);
                        float _S1435 = 3.0f * _S1434.value;
                        uint _S1436 = (U32_min((uint(_S1435)), (2U)));
                        float _S1437 = - (F32_log((1.0f - (_S1435 - float(_S1436))))) / *_slang_vector_get_element_ptr(&scatter_in_1, _S1436);
                        geometry_density_0 = _S1437;
                    }
                    else
                    {
                        geometry_density_0 = _S1424;
                    }
                }
                bool _S1438 = !(geometry_density_0 < ((&hit_2)->distance));
                if(_S1438)
                {
                    _S1406 = int(1);
                    break;
                }
                fcptScattered((scatter_in_1), (extinction_in_1));
                if(viewed_1)
                {
                    _S1401 = !replay_1;
                }
                else
                {
                    _S1401 = false;
                }
                if(_S1401)
                {
                    _S1402 = (camera_b_1 + 1U) <= last_b_1;
                }
                else
                {
                    _S1402 = false;
                }
                if(_S1402)
                {
                    float3  _S1439 = pathColor(throughput_4 * glowed_1, spectral_weight_2, wavelength_16);
                    float3  _S1440 = _S1439 / make_float3 (density_13);
                    float3  _S1441 = sel_2->glow + _S1440;
                    sel_2->glow = _S1441;
                }
                else
                {
                }
                glowed_1 = _S1336;
                uint b_8 = camera_b_1 + 1U;
                bool _S1442 = b_8 > last_b_1;
                if(_S1442)
                {
                    _S1403 = true;
                }
                else
                {
                    bool _S1443 = withinLimits(counts_9, limits_2);
                    _S1403 = !_S1443;
                }
                if(_S1403)
                {
                    _S1406 = int(0);
                    ended_0 = _S1337;
                    geometry_density_0 = spread_3;
                    density_14 = width_5;
                    throughput_5 = throughput_4;
                    b_7 = b_8;
                    break;
                }
                float3  _S1444 = (&ray_4)->origin + make_float3 (geometry_density_0) * (&ray_4)->unit_direction;
                (&ray_4)->origin = _S1444;
                bool _S1445 = !viewed_1;
                if(_S1445)
                {
                    float3  _S1446 = flightWeight_0(scatter_in_1, extinction_in_1, geometry_density_0, true);
                    float3  _S1447 = throughput_4 * _S1446;
                    throughput_5 = _S1447;
                }
                else
                {
                    bool _S1448 = wavelength_16 > 0.0f;
                    if(_S1448)
                    {
                        float _S1449 = upsample(weight_3, wavelength_16);
                        float3  _S1450 = throughput_4 * make_float3 (_S1449);
                        throughput_5 = _S1450;
                    }
                    else
                    {
                        float3  _S1451 = throughput_4 * weight_3;
                        throughput_5 = _S1451;
                    }
                }
                uint _S1452 = stream(_S1421, b_8 + 320U);
                tracking_0 = _S1452;
                weight_3 = _S1423;
                float width_7 = width_5 + spread_3 * geometry_density_0;
                float _S1453 = spread_3 + 3.14159274101257324f;
                bool _S1454 = !replay_1;
                if(_S1454)
                {
                    _S1404 = true;
                }
                else
                {
                    bool _S1455 = b_8 == _S1348;
                    if(_S1455)
                    {
                        _S1404 = _S1445;
                    }
                    else
                    {
                        _S1404 = false;
                    }
                }
                if(_S1404)
                {
                    float3  _S1456 = (&ray_4)->origin;
                    float3  _S1457 = (&ray_4)->unit_direction;
                    float3  _S1458 = (&ray_4)->unit_direction;
                    uint _S1459 = noiseAddress(_S1421, b_8);
                    float3  _S1460 = extinction_in_1;
                    float3  _S1461 = extinction_in_1;
                    uint2  _S1462 = make_uint2 (_S1415);
                    float3  _S1463 = (&ray_4)->unit_direction;
                    uint _S1464 = arrivalLobe_0(b_8, (&prev_2)->lobe);
                    FKHit _S1465 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                    FKHit _S1466 = _S1465;
                    ShadowContext _S1467 = ShadowContext_x24init_0(_S1460, _S1461, _S1462, _S1463, b_8, _S1464, false, geometry_density_0, width_7, &_S1466, false);
                    ShadowContext _S1468 = _S1467;
                    TreeSample _S1469 = sampleLightTree_0(_S1456, _S1457, _S1458, 0.0f, true, _S1459, &_S1468);
                    float _S1470 = phaseHG_0(g_in_1, dot_0((&ray_4)->unit_direction, _S1469.dir));
                    bool _S1471 = b_8 < last_b_1;
                    if(_S1471)
                    {
                        _S1405 = (_S1469.density) > 0.0f;
                    }
                    else
                    {
                        _S1405 = false;
                    }
                    float _S1472 = _slang_select(_S1405, _S1470,0.0f);
                    float3  _S1473 = throughput_5 * _S1469.radiance;
                    float _S1474 = powerHeuristic(_S1469.density, _S1472);
                    float3  _S1475 = pathColor(_S1473 * make_float3 (_S1470 * _S1474), spectral_weight_2, wavelength_16);
                    front_n_0 = _S1475;
                }
                else
                {
                    front_n_0 = _S1336;
                }
                if(replay_1)
                {
                    _S1405 = b_8 == _S1348;
                }
                else
                {
                    _S1405 = false;
                }
                if(_S1405)
                {
                    bool _S1476 = _S1341 == 2U;
                    if(_S1476)
                    {
                        float _S1477 = resamplingTarget(front_n_0);
                        viewed_1 = _S1477 > 0.0f;
                    }
                    else
                    {
                        viewed_1 = false;
                    }
                    if(viewed_1)
                    {
                        Shift _S1478 = Shift_x24init_0(front_n_0, 1.0f);
                        _S1406 = int(0);
                        ended_0 = _S1478;
                        geometry_density_0 = _S1453;
                        density_14 = width_7;
                        b_7 = b_8;
                        break;
                    }
                    _S1406 = int(0);
                    ended_0 = _S1337;
                    geometry_density_0 = _S1453;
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
                    _S1406 = int(0);
                    ended_0 = _S1337;
                    geometry_density_0 = _S1453;
                    density_14 = width_7;
                    b_7 = b_8;
                    break;
                }
                if(_S1454)
                {
                    Reservoir candidate_3 = _S1414;
                    uint _S1479 = extractBits_0(_S1414.path, 24U, 8U);
                    uint _S1480 = insertBits_0(0U, _S1479, 24U, 8U);
                    uint _S1481 = extractBits_0(_S1414.path, 10U, 2U);
                    bool _S1482 = _S1481 == 1U;
                    if(_S1482)
                    {
                        float3  _S1483 = safeDivide(front_n_0, chain_throughput_2);
                        (&candidate_3)->radiance = _S1483;
                        bool _S1484 = blurs(_S1384, min_pdf_4);
                        uint _S1485 = suffixBounces(counts_9, _S1414.bounces, false, _S1484);
                        (&candidate_3)->bounces = _S1485;
                    }
                    else
                    {
                        uint _S1486 = insertBits_0(_S1480, b_8 + 1U, 5U, 5U);
                        uint _S1487 = insertBits_0(_S1486, 2U, 10U, 2U);
                        (&candidate_3)->path = _S1487;
                    }
                    Reservoir _S1488 = withEnd(candidate_3, 0U, b_8, front_n_0, counts_9);
                    offer(sel_2, _S1488, front_n_0 * make_float3 (scale_3) / make_float3 (density_13));
                    float _S1489 = survivalProbability(abs_0(throughput_5), density_13);
                    bool _S1490 = b_8 >= last_b_1;
                    if(_S1490)
                    {
                        is_inside_7 = true;
                    }
                    else
                    {
                        bool _S1491 = _S1489 < 1.0f;
                        if(_S1491)
                        {
                            uint _S1492 = noiseAddress(_S1421, b_8);
                            Random _S1493 = draw(_S1492, 8U);
                            is_inside_7 = _S1489 < (_S1493.value);
                        }
                        else
                        {
                            is_inside_7 = false;
                        }
                    }
                    if(is_inside_7)
                    {
                        _S1406 = int(0);
                        ended_0 = _S1337;
                        geometry_density_0 = _S1453;
                        density_14 = width_7;
                        b_7 = b_8;
                        break;
                    }
                    float _S1494 = density_13 * _S1489;
                    density_13 = _S1494;
                }
                else
                {
                }
                float phase_pdf_0 = 0.0f;
                uint _S1495 = noiseAddress(_S1421, b_8);
                float3  _S1496 = samplePhase_0(g_in_1, (&ray_4)->unit_direction, _S1495, &phase_pdf_0);
                (&ray_4)->unit_direction = _S1496;
                uint _S1497 = taken(counts_9, 18U);
                float _S1498 = (F32_min((min_pdf_4), (phase_pdf_0)));
                NEEVertex _S1499 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_4)->origin, _S1336, (&ray_4)->origin);
                nee_vertex_2 = _S1499;
                Vertex _S1500 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_6);
                prev_2 = _S1500;
                float _S1501 = (&prev_2)->pdf;
                FKRay _S1502 = ray_4;
                FKHit _S1503 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1504 = (fcptTraverseInstanceBVH((_S1502), (true), (4.294967296e+09f), (false), (_S1503), (false)));
                hit_2 = _S1504;
                camera_b_1 = b_8;
                throughput_4 = throughput_5;
                counts_9 = _S1497;
                spread_3 = _S1453;
                width_5 = width_7;
                min_pdf_4 = _S1498;
                diffused_1 = false;
                sky_pdf_3 = _S1501;
            }
            if(_S1406 != int(1))
            {
                spread_3 = geometry_density_0;
                width_5 = density_14;
                camera_b_1 = b_7;
                viewed_1 = true;
                break;
            }
            ended_0 = _S1337;
            throughput_5 = throughput_4;
            viewed_1 = false;
            break;
        }
        if(viewed_1)
        {
            return ended_0;
        }
        bool _S1505 = camera_b_1 == 4294967295U;
        bool _S1506 = ((&hit_2)->instance_index) == 4294967295U;
        if(_S1506)
        {
            bool _S1507 = blurs(_S1384, min_pdf_4);
            Reservoir _S1508 = chain_2;
            FKRay _S1509 = ray_4;
            Vertex _S1510 = prev_2;
            NEEVertex _S1511 = nee_vertex_2;
            Shift _S1512 = escape_0(first_r_0, replay_1, _S1348, _S1341, _S1339, _S1342, scale_3, strata_2, &_S1508, chain_throughput_2, camera_b_1, &_S1509, throughput_5, density_13, &_S1510, &_S1511, sky_pdf_3, spectral_weight_2, wavelength_16, counts_9, _S1507, sel_2);
            return _S1512;
        }
        FKHit _S1513 = hit_2;
        uint _S1514 = filling_3;
        float3  _S1515 = scatter_in_1;
        float3  _S1516 = extinction_in_1;
        float3  _S1517 = weight_3;
        float3  _S1518 = glowed_1;
        float3  _S1519 = (&ray_4)->origin + make_float3 (_S1513.distance) * (&ray_4)->unit_direction;
        (&ray_4)->origin = _S1519;
        bool _S1520 = (fcptVaryingUsed());
        if(_S1520)
        {
            viewed_1 = _S1514 != 4294967295U;
        }
        else
        {
            viewed_1 = false;
        }
        if(viewed_1)
        {
            bool _S1521 = !replay_1;
            if(_S1521)
            {
                float3  _S1522 = pathColor(throughput_5 * _S1518, spectral_weight_2, wavelength_16);
                float3  _S1523 = _S1522 / make_float3 (density_13);
                float3  _S1524 = sel_2->glow + _S1523;
                sel_2->glow = _S1524;
            }
            else
            {
            }
            float3  _S1525 = throughput_5 * _S1517;
            throughput_5 = _S1525;
        }
        else
        {
            bool _S1526 = any_0(_S1516 > _S1336);
            if(_S1526)
            {
                float3  _S1527 = flightWeight_0(_S1515, _S1516, _S1513.distance, false);
                float3  _S1528 = throughput_5 * _S1527;
                throughput_5 = _S1528;
            }
            else
            {
            }
        }
        float width_8 = width_5 + spread_3 * _S1513.distance;
        viewed_1 = _S1505;
        width_5 = width_8;
    }
    else
    {
        camera_b_1 = 4294967295U;
        viewed_1 = true;
        throughput_5 = throughput_4;
    }
    float2  _S1529 = first_3->raster;
    bool _S1530 = wave_0->resume_0;
    float2  raster_1;
    if(_S1530)
    {
        bool _S1531 = wave_0->viewed_0;
        uint _S1532 = wave_0->camera_b_0;
        float2  _S1533 = wave_0->raster_0;
        camera_b_1 = _S1532;
        viewed_1 = _S1531;
        raster_1 = _S1533;
    }
    else
    {
        raster_1 = _S1529;
    }
    uint _S1534 = camera_b_1 + 1U;
    uint _S1535 = wave_0->b_4;
    bool _S1536 = wave_0->resume_0;
    uint _S1537 = _slang_select(_S1536, _S1535,_S1534);
    b_7 = _S1537;
    for(;;)
    {
        bool _S1538 = b_7 >= (wave_0->stop_1);
        if(_S1538)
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
            return _S1337;
        }
        float2  _S1539 = make_float2 (-1.0f);
        bool _S1540 = (fcptLampsUsed());
        if(_S1540)
        {
            collides_0 = ((&hit_2)->is_point_light) == 1U;
        }
        else
        {
            collides_0 = false;
        }
        if(replay_1)
        {
            _S1401 = b_7 == _S1339;
        }
        else
        {
            _S1401 = false;
        }
        if(_S1401)
        {
            bool _S1541 = _S1342 == 1U;
            if(_S1541)
            {
                _S1402 = true;
            }
            else
            {
                _S1402 = _S1342 == 2U;
            }
            uint _S1542 = _slang_select(_S1402, 1U,0U);
            _S1402 = _S1339 > (last_b_1 + _S1542);
        }
        else
        {
            _S1402 = false;
        }
        if(_S1402)
        {
            return _S1337;
        }
        if(replay_1)
        {
            _S1403 = _S1341 == 1U;
        }
        else
        {
            _S1403 = false;
        }
        if(_S1403)
        {
            _S1404 = b_7 == _S1340;
        }
        else
        {
            _S1404 = false;
        }
        if(_S1404)
        {
            bool _S1543 = ((&hit_2)->instance_index) != (_S1349.instance_index);
            if(_S1543)
            {
                _S1405 = true;
            }
            else
            {
                _S1405 = ((&hit_2)->triangle_index) != (_S1349.triangle_index);
            }
        }
        else
        {
            _S1405 = false;
        }
        if(_S1405)
        {
            return _S1337;
        }
        float3  _S1544 = make_float3 (1.0f);
        FKMedium _S1545 = Medium_x24init_0(_S1336, _S1336, 0.0f);
        BSDFMaterial _S1546 = Material_x24init_0(_S1336, _S1336, 0.0f, 0.0f, 0.0f, 0.0f, _S1336, _S1544, 1.0f, _S1336, _S1336, 0.5f, 0.0f, 0.0f, _S1336, 0.0f, _S1336, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1544, _S1336);
        FKMedium _S1547 = _S1545;
        FKSurface _S1548 = Surface_x24init_0(_S1336, _S1336, 0.0f, &_S1546, false, 0U, 1.0f, false, &_S1547, 4294967295U, _S1336, 0U, 0U);
        FKSurface surface_11 = _S1548;
        bool _S1549 = !collides_0;
        if(_S1549)
        {
            uint _S1550 = first_r_0->seed;
            uint _S1551 = noiseAddress(first_r_0->seed, b_7);
            uint _S1552 = arrivalLobe_0(b_7, (&prev_2)->lobe);
            FKSurface _S1553 = (fcptSurfaceAtPath((hit_2), ((&ray_4)->origin), (_S1551), (width_5), (layer_2), (b_7), (_S1552), ((&ray_4)->unit_direction), (raster_1)));
            surface_11 = _S1553;
            float3  _S1554 = (&(&surface_11)->material)->emissive;
            float3  _S1555 = _slang_select(passed_1, _S1336,_S1554);
            (&(&surface_11)->material)->emissive = _S1555;
            uint _S1556 = noiseAddress(_S1550, b_7);
            Random _S1557 = draw(_S1556, 9U);
            FKSurface _S1558 = surface_11;
            FKSurface _S1559 = uncovered_0(&_S1558, _S1557.value);
            surface_11 = _S1559;
            float3  _S1560 = (&surface_11)->smooth_n;
            float _S1561 = facingSign((&(&surface_11)->material)->transmission, (&surface_11)->geometry_n, (&ray_4)->unit_direction);
            bool _S1562 = _S1561 < 0.0f;
            bool _S1563 = ((&(&surface_11)->material)->transmission) > 0.0f;
            if(_S1563)
            {
                bool _S1564 = arrivesBehind_0((&ray_4)->unit_direction, (&surface_11)->geometry_n);
                scatter_2 = _S1564;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1565 = surface_11;
            FKSurface _S1566 = facingRay_0(&_S1565, (&ray_4)->unit_direction);
            surface_11 = _S1566;
            if(passed_1)
            {
                bool _S1567 = arrivesBehind_0((&ray_4)->unit_direction, (&surface_11)->geometry_n);
                is_inside_7 = _S1567;
            }
            else
            {
                is_inside_7 = scatter_2;
            }
            if(is_inside_7)
            {
                float _S1568 = (&hit_2)->distance;
                float3  _S1569 = (&(&surface_11)->material)->absorption;
                float _S1570 = upsample((&(&surface_11)->material)->absorption, wavelength_16);
                float3  _S1571 = make_float3 (_S1570);
                bool _S1572 = wavelength_16 > 0.0f;
                float3  _S1573 = _slang_select(_S1572, _S1571,_S1569);
                float3  _S1574 = beerLambert(_S1568, _S1573);
                float3  _S1575 = throughput_5 * _S1574;
                throughput_4 = _S1575;
            }
            else
            {
                throughput_4 = throughput_5;
            }
            bool _S1576 = !(&surface_11)->skip;
            float geometry_density_1 = (F32_abs((dot_0((&surface_11)->geometry_n, (&ray_4)->unit_direction)))) / ((&hit_2)->distance * (&hit_2)->distance);
            bool _S1577 = b_7 == _S1534;
            if(_S1577)
            {
                float _S1578 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1578;
            }
            else
            {
                geometry_density_0 = threshold_1;
            }
            float _S1579 = geometry_density_0;
            scatter_2 = _S1576;
            geometry_density_0 = geometry_density_1;
            threshold_1 = _S1579;
            front_n_0 = _S1560;
            turned_2 = _S1562;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            throughput_4 = throughput_5;
            front_n_0 = _S1336;
            is_inside_7 = is_inside_6;
        }
        bool _S1580;
        if(scatter_2)
        {
            _S1580 = (&prev_2)->rough;
        }
        else
        {
            _S1580 = false;
        }
        bool _S1581;
        if(_S1580)
        {
            _S1581 = ((&prev_2)->pdf * geometry_density_0 * threshold_1) <= 1.0f;
        }
        else
        {
            _S1581 = false;
        }
        bool _S1582;
        if(_S1581)
        {
            _S1582 = !layered_1;
        }
        else
        {
            _S1582 = false;
        }
        float _S1583 = dot_0((&surface_11)->smooth_n, - (&ray_4)->unit_direction);
        bool _S1584 = (fcptDispersionUsed());
        bool _S1585;
        if(_S1584)
        {
            _S1585 = wavelength_16 == 0.0f;
        }
        else
        {
            _S1585 = false;
        }
        bool _S1586;
        if(_S1585)
        {
            _S1586 = scatter_2;
        }
        else
        {
            _S1586 = false;
        }
        bool _S1587;
        if(_S1586)
        {
            bool _S1588 = dispersive((&surface_11)->material);
            _S1587 = _S1588;
        }
        else
        {
            _S1587 = false;
        }
        float3  throughput_6;
        if(_S1587)
        {
            uint _S1589 = stream(first_r_0->seed, 512U);
            Random _S1590 = pcg(_S1589);
            uint _S1591 = extractBits_0(_S1338, 25U, 7U);
            float _S1592 = (float(_S1591) + _S1590.value) / 128.0f;
            uint _S1593 = extractBits_0(_S1338, 24U, 1U);
            bool _S1594 = _S1593 == 1U;
            float _S1595 = _slang_select(_S1594, _S1592,_S1590.value);
            float2  _S1596 = sampleWavelength(_S1595);
            float wavelength_17 = _S1596.x;
            float3  _S1597 = wavelengthWeights(wavelength_17);
            float3  _S1598 = _S1597 / make_float3 (_S1596.y);
            float _S1599 = upsample(throughput_4, wavelength_17);
            float3  _S1600 = make_float3 (_S1599);
            float _S1601 = upsample(scatter_in_1, wavelength_17);
            float3  _S1602 = make_float3 (_S1601);
            scatter_in_1 = _S1602;
            float _S1603 = upsample(extinction_in_1, wavelength_17);
            float3  _S1604 = make_float3 (_S1603);
            extinction_in_1 = _S1604;
            wavelength_16 = wavelength_17;
            throughput_6 = _S1600;
            spectral_weight_2 = _S1598;
        }
        else
        {
            throughput_6 = throughput_4;
        }
        float _S1605 = blurOf(_S1384, min_pdf_4);
        BSDFMaterial _S1606 = blurred((&surface_11)->material, _S1605);
        (&surface_11)->material = _S1606;
        uint _S1607 = _slang_select(diffused_1, _S1390,0U);
        BSDFMaterial material_32 = pathMaterial((&surface_11)->material, wavelength_16);
        bool _S1608 = (fcptHairUsed());
        bool _S1609;
        if(_S1608)
        {
            _S1609 = (dot_0((&surface_11)->hair, (&surface_11)->hair)) > 0.0f;
        }
        else
        {
            _S1609 = false;
        }
        bool _S1610;
        if(_S1609)
        {
            _S1610 = true;
        }
        else
        {
            BSDFMaterial _S1611 = material_32;
            bool _S1612 = isTranslucent_0(&_S1611);
            _S1610 = _S1612;
        }
        bool _S1613;
        if(_S1610)
        {
            _S1613 = true;
        }
        else
        {
            bool _S1614 = (material_32.transmission) > 0.0f;
            if(_S1614)
            {
                uint _S1615 = (fcptLayers((hit_2)));
                _S1613 = _S1615 == 1U;
            }
            else
            {
                _S1613 = false;
            }
        }
        float2  _S1616 = wavelengthEta(material_32, _S1583, wavelength_16);
        Facets facets_7;
        if(_S1609)
        {
            Facets _S1617 = Facets_x24init_0(_S1336, _S1336);
            facets_7 = _S1617;
        }
        else
        {
            Facets _S1618 = drawFacets((&ray_4)->unit_direction, (&surface_11)->smooth_n, material_32, (&surface_11)->random_state);
            facets_7 = _S1618;
        }
        bool _S1619 = ((&surface_11)->closure_count) >= 2U;
        bool _S1620 = b_7 <= last_b_1;
        bool _S1621;
        if(_S1620)
        {
            bool _S1622 = withinLimits(counts_9, limits_2);
            _S1621 = _S1622;
        }
        else
        {
            _S1621 = false;
        }
        bool _S1623 = !_S1621;
        bool _S1624;
        if(_S1623)
        {
            _S1624 = b_7 < 30U;
        }
        else
        {
            _S1624 = false;
        }
        bool _S1625;
        if(_S1624)
        {
            uint _S1626 = extractBits_0(counts_9, 24U, 5U);
            uint _S1627 = extractBits_0(limits_2, 24U, 5U);
            _S1625 = _S1626 <= _S1627;
        }
        else
        {
            _S1625 = false;
        }
        bool nee_1;
        if(scatter_2)
        {
            nee_1 = _S1621;
        }
        else
        {
            nee_1 = false;
        }
        bool _S1628;
        if(nee_1)
        {
            _S1628 = _S1619;
        }
        else
        {
            _S1628 = false;
        }
        bool nee_2;
        if(_S1628)
        {
            bool _S1629 = closuresNEE((&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_16, _S1605, _S1583, _S1616.x, _S1616.y);
            nee_2 = _S1629;
        }
        else
        {
            if(nee_1)
            {
                bool _S1630 = neeDecision(material_32, _S1583, _S1616.x, _S1616.y);
                nee_2 = _S1630;
            }
            else
            {
                nee_2 = nee_1;
            }
        }
        bool _S1631;
        if(passed_1)
        {
            _S1631 = true;
        }
        else
        {
            _S1631 = layer_2 != 0U;
        }
        bool nee_3;
        if(_S1631)
        {
            nee_3 = false;
        }
        else
        {
            nee_3 = nee_2;
        }
        float3  _S1632 = emitted_0(material_32.emissive, (&ray_4)->unit_direction, front_n_0);
        float3  emission_0;
        if(collides_0)
        {
            uint _S1633 = arrivalLobe_0(b_7, (&prev_2)->lobe);
            float3  _S1634 = (fcptCalculatePointLightContrib(((&hit_2)->instance_index), ((&ray_4)->unit_direction), (b_7), (_S1633), ((&hit_2)->distance)));
            emission_0 = _S1634;
        }
        else
        {
            emission_0 = _S1632;
        }
        bool _S1635 = !replay_1;
        bool _S1636;
        if(_S1635)
        {
            _S1636 = true;
        }
        else
        {
            _S1636 = b_7 >= _S1348;
        }
        bool _S1637;
        if(_S1636)
        {
            float _S1638 = rgb_to_greyscale(emission_0);
            _S1637 = _S1638 > 0.0f;
        }
        else
        {
            _S1637 = false;
        }
        float3  emission_1;
        if(_S1637)
        {
            NEEVertex _S1639 = nee_vertex_2;
            FKHit _S1640 = hit_2;
            float _S1641 = emissionWeight_0(&_S1639, &_S1640, (&ray_4)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1641);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1642;
        if(replay_1)
        {
            _S1642 = _S1341 == 1U;
        }
        else
        {
            _S1642 = false;
        }
        bool _S1643;
        if(_S1642)
        {
            _S1643 = b_7 > _S1340;
        }
        else
        {
            _S1643 = false;
        }
        bool _S1644;
        if(_S1643)
        {
            _S1644 = b_7 == _S1339;
        }
        else
        {
            _S1644 = false;
        }
        bool _S1645;
        if(_S1644)
        {
            bool _S1646 = _S1342 == 1U;
            if(_S1646)
            {
                _S1645 = true;
            }
            else
            {
                _S1645 = _S1342 == 2U;
            }
        }
        else
        {
            _S1645 = false;
        }
        if(_S1645)
        {
            bool _S1647 = collides_0 != (_S1342 == 2U);
            if(_S1647)
            {
                return _S1337;
            }
            float3  _S1648 = pathColor(throughput_6 * emission_1, spectral_weight_2, wavelength_16);
            return Shift_x24init_0(_S1648 / make_float3 (first_r_0->jac), density_13 / first_r_0->jac);
        }
        uint _S1649 = extractBits_0((&chain_2)->path, 10U, 2U);
        bool _S1650 = _S1649 == 1U;
        Reservoir here_0 = chain_2;
        uint _S1651 = insertBits_0(strata_2, b_7, 5U, 5U);
        uint _S1652 = insertBits_0(_S1651, 1U, 10U, 2U);
        uint _S1653 = insertBits_0(_S1652, (&prev_2)->lobe, 15U, 3U);
        bool _S1654 = (&prev_2)->inside;
        uint _S1655 = _slang_select(_S1654, 1U,0U);
        uint _S1656 = insertBits_0(_S1653, _S1655, 22U, 1U);
        (&here_0)->path = _S1656;
        uint _S1657 = (&here_0)->path;
        bool _S1658 = wavelength_16 > 0.0f;
        uint _S1659 = _slang_select(_S1658, 1U,0U);
        uint _S1660 = insertBits_0(_S1657, _S1659, 23U, 1U);
        (&here_0)->path = _S1660;
        float _S1661 = (&prev_2)->pdf * geometry_density_0;
        (&here_0)->jac = _S1661;
        fcptWithReservoirHit((&here_0), (&hit_2));
        bool _S1662;
        if(replay_1)
        {
            _S1662 = _S1341 == 1U;
        }
        else
        {
            _S1662 = false;
        }
        bool _S1663;
        if(_S1662)
        {
            _S1663 = b_7 == _S1340;
        }
        else
        {
            _S1663 = false;
        }
        bool _S1664 = b_7 == _S1348;
        bool _S1665;
        if(_S1664)
        {
            bool _S1666 = !scatter_2;
            if(_S1666)
            {
                _S1665 = true;
            }
            else
            {
                bool _S1667 = _S1341 != 1U;
                if(_S1667)
                {
                    _S1665 = _S1341 != 3U;
                }
                else
                {
                    _S1665 = false;
                }
            }
        }
        else
        {
            _S1665 = false;
        }
        bool _S1668;
        if(_S1665)
        {
            _S1668 = _S1341 == 2U;
        }
        else
        {
            _S1668 = false;
        }
        bool _S1669;
        if(_S1668)
        {
            _S1669 = !_S1582;
        }
        else
        {
            _S1669 = false;
        }
        bool _S1670;
        if(_S1669)
        {
            _S1670 = _S1342 != 4U;
        }
        else
        {
            _S1670 = false;
        }
        bool _S1671 = _S1340 == _S1339;
        bool _S1672;
        if(_S1671)
        {
            _S1672 = _S1342 == 0U;
        }
        else
        {
            _S1672 = false;
        }
        bool _S1673;
        if(_S1672)
        {
            _S1673 = ((&hit_2)->instance_index) == (_S1349.instance_index);
        }
        else
        {
            _S1673 = false;
        }
        bool _S1674;
        if(_S1673)
        {
            _S1674 = ((&hit_2)->triangle_index) == (_S1349.triangle_index);
        }
        else
        {
            _S1674 = false;
        }
        bool _S1675;
        if(_S1674)
        {
            _S1675 = _S1582;
        }
        else
        {
            _S1675 = false;
        }
        bool _S1676 = _slang_select(_S1663, _S1675,_S1670);
        bool _S1677;
        if(nee_3)
        {
            _S1677 = _slang_select(replay_1, _S1676,scatter_2);
        }
        else
        {
            _S1677 = false;
        }
        TreeSample _S1678 = TreeSample_x24init_0(_S1336, _S1336, 0.0f, 0U);
        uint2  _S1679 = make_uint2 (0U);
        float2  _S1680 = make_float2 (0.0f);
        FKHit _S1681 = Hit_x24init_0(_S1680, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1682 = _S1681;
        ShadowContext _S1683 = ShadowContext_x24init_0(_S1336, _S1336, _S1679, _S1336, 0U, 0U, false, 0.0f, 0.0f, &_S1682, false);
        bool _S1684;
        if(nee_3)
        {
            _S1684 = _S1636;
        }
        else
        {
            _S1684 = false;
        }
        ShadowContext context_5;
        if(_S1684)
        {
            uint _S1685 = arrivalLobe_0(b_7, (&prev_2)->lobe);
            FKMedium _S1686 = (fcptOutsideMedium((hit_2)));
            FKSurface _S1687 = surface_11;
            FKHit _S1688 = hit_2;
            FKMedium _S1689 = _S1686;
            ShadowContext _S1690 = shadowContext_0(&_S1687, turned_2, extinction_in_1, filling_3, (&ray_4)->unit_direction, b_7, _S1685, (&hit_2)->distance, width_5, &_S1688, _S1609, &_S1689);
            context_5 = _S1690;
        }
        else
        {
            context_5 = _S1683;
        }
        float3  lit_0;
        TreeSample light_4;
        if(_S1677)
        {
            float3  light_n_0 = (&surface_11)->smooth_n;
            float3  _S1691 = _slang_select(_S1609, _S1336,light_n_0);
            uint _S1692 = noiseAddress(first_r_0->seed, b_7);
            ShadowContext _S1693 = context_5;
            TreeSample _S1694 = sampleLightTree_0((&ray_4)->origin, _S1691, (&surface_11)->geometry_n, (&surface_11)->geometry_offset, _S1613, _S1692, &_S1693);
            bool _S1695 = any_0((_S1694.radiance) != _S1336);
            if(_S1695)
            {
                bool _S1696 = b_7 < last_b_1;
                if(_S1609)
                {
                    FKSurface _S1697 = surface_11;
                    TreeSample _S1698 = _S1694;
                    float3  _S1699 = hairLight_0(&_S1697, (&ray_4)->unit_direction, &_S1698, _S1696);
                    lit_0 = _S1699;
                }
                else
                {
                    if(_S1619)
                    {
                        TreeSample _S1700 = _S1694;
                        FKSurface _S1701 = surface_11;
                        float3  _S1702 = closuresLight_0((&ray_4)->unit_direction, &_S1700, &_S1701, wavelength_16, _S1605, _S1607, _S1616, _S1696);
                        lit_0 = _S1702;
                    }
                    else
                    {
                        float _S1703 = _S1616.x;
                        float _S1704 = _S1616.y;
                        TreeSample _S1705 = _S1694;
                        BSDFMaterial _S1706 = material_32;
                        Facets _S1707 = facets_7;
                        float3  _S1708 = lightBSDF_0((&ray_4)->unit_direction, &_S1705, (&surface_11)->smooth_n, (&surface_11)->geometry_n, &_S1706, _S1703, _S1704, _S1696, &_S1707, _S1607);
                        lit_0 = _S1708;
                    }
                }
            }
            else
            {
                lit_0 = _S1336;
            }
            light_4 = _S1694;
        }
        else
        {
            light_4 = _S1678;
            lit_0 = _S1336;
        }
        float3  throughput_7;
        bool _S1709;
        bool viewed_2;
        bool _S1710;
        bool refracted_9;
        bool _S1711;
        if(_S1663)
        {
            bool _S1712 = !_S1582;
            if(_S1712)
            {
                return _S1337;
            }
            uint _S1713 = extractBits_0(_S1338, 23U, 1U);
            bool _S1714 = _S1658 != (_S1713 == 1U);
            if(_S1714)
            {
                return _S1337;
            }
            float3  throughput_8 = throughput_6 * make_float3 (geometry_density_0);
            float density_15 = density_13 * geometry_density_0;
            if(_S1671)
            {
                _S1709 = _S1342 == 1U;
            }
            else
            {
                _S1709 = false;
            }
            if(_S1709)
            {
                float3  _S1715 = pathColor(throughput_8 * emission_1, spectral_weight_2, wavelength_16);
                return Shift_x24init_0(_S1715 / make_float3 (first_r_0->jac), density_15 / first_r_0->jac);
            }
            if(_S1671)
            {
                viewed_2 = _S1342 == 0U;
            }
            else
            {
                viewed_2 = false;
            }
            if(viewed_2)
            {
                bool _S1716 = !nee_3;
                if(_S1716)
                {
                    is_inside_6 = true;
                }
                else
                {
                    float _S1717 = rgb_to_greyscale(light_4.radiance);
                    is_inside_6 = !(_S1717 > 0.0f);
                }
                if(is_inside_6)
                {
                    return _S1337;
                }
                float3  _S1718 = pathColor(throughput_8 * lit_0, spectral_weight_2, wavelength_16);
                return Shift_x24init_0(_S1718 / make_float3 (first_r_0->jac), density_15 / first_r_0->jac);
            }
            if(_S1671)
            {
                _S1710 = _S1342 == 4U;
            }
            else
            {
                _S1710 = false;
            }
            if(_S1710)
            {
                bool _S1719 = !nee_3;
                if(_S1719)
                {
                    return _S1337;
                }
                if(_S1609)
                {
                    Facets _S1720 = drawFacets((&ray_4)->unit_direction, (&surface_11)->smooth_n, material_32, (&surface_11)->random_state);
                    facets_7 = _S1720;
                }
                if(_S1619)
                {
                    float _S1721 = _S1616.x;
                    float _S1722 = _S1616.y;
                    float _S1723 = environmentPdf_0(first_r_0->dir);
                    float3  _S1724 = closuresSky_0((&ray_4)->unit_direction, first_r_0->dir, (&surface_11)->smooth_n, (&surface_11)->geometry_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_16, _S1605, _S1607, _S1721, _S1722, is_inside_7, (&surface_11)->random_state, _S1723, b_7 < last_b_1, b_7 + 1U);
                    float3  _S1725 = pathColor(throughput_8 * (_S1724 * first_r_0->radiance), spectral_weight_2, wavelength_16);
                    return Shift_x24init_0(_S1725 / make_float3 (first_r_0->jac), density_15 / first_r_0->jac);
                }
                bool _S1726 = (fcptWorldReadsPath());
                if(_S1726)
                {
                    float3  _S1727 = first_r_0->dir;
                    float _S1728 = environmentPdf_0(first_r_0->dir);
                    bool _S1729 = b_7 < last_b_1;
                    FKSurface _S1730 = surface_11;
                    BSDFMaterial _S1731 = material_32;
                    Facets _S1732 = facets_7;
                    FixedArray<float3 , 6>  terms_6;
                    FixedArray<float, 6>  pdfs_8;
                    float3  _S1733 = skyLobes_0((&ray_4)->unit_direction, _S1727, &_S1730, &_S1731, _S1616, is_inside_7, &_S1732, _S1728, _S1607, _S1729, &terms_6, &pdfs_8);
                    uint _S1734 = b_7 + 1U;
                    FixedArray<float3 , 6>  _S1735 = terms_6;
                    FixedArray<float, 6>  _S1736 = pdfs_8;
                    float3  _S1737 = skyColor_0(_S1727, &_S1735, &_S1736, _S1734);
                    float3  _S1738 = pathColor(throughput_8 * (_S1737 * first_r_0->radiance), spectral_weight_2, wavelength_16);
                    return Shift_x24init_0(_S1738 / make_float3 (first_r_0->jac), density_15 / first_r_0->jac);
                }
                float _S1739 = environmentPdf_0(first_r_0->dir);
                bool _S1740 = b_7 < last_b_1;
                FKSurface _S1741 = surface_11;
                BSDFMaterial _S1742 = material_32;
                Facets _S1743 = facets_7;
                FixedArray<float3 , 6>  terms_7;
                FixedArray<float, 6>  pdfs_9;
                float3  _S1744 = skyLobes_0((&ray_4)->unit_direction, first_r_0->dir, &_S1741, &_S1742, _S1616, is_inside_7, &_S1743, _S1739, _S1607, _S1740, &terms_7, &pdfs_9);
                float3  _S1745 = pathColor(throughput_8 * _S1744 * first_r_0->radiance, spectral_weight_2, wavelength_16);
                return Shift_x24init_0(_S1745 / make_float3 (first_r_0->jac), density_15 / first_r_0->jac);
            }
            uint _S1746 = extractBits_0(_S1338, 21U, 1U);
            bool _S1747 = nee_3 != (_S1746 == 1U);
            if(_S1747)
            {
                return _S1337;
            }
            throughput_7 = throughput_8;
            density_14 = density_15;
        }
        else
        {
            if(replay_1)
            {
                _S1709 = _S1664;
            }
            else
            {
                _S1709 = false;
            }
            if(_S1709)
            {
                bool _S1748 = !scatter_2;
                if(_S1748)
                {
                    viewed_2 = true;
                }
                else
                {
                    bool _S1749 = _S1341 != 1U;
                    if(_S1749)
                    {
                        viewed_2 = _S1341 != 3U;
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
                bool _S1750 = _S1341 == 2U;
                if(_S1750)
                {
                    is_inside_6 = nee_3;
                }
                else
                {
                    is_inside_6 = false;
                }
                if(is_inside_6)
                {
                    is_inside_6 = !_S1582;
                }
                else
                {
                    is_inside_6 = false;
                }
                if(is_inside_6)
                {
                    is_inside_6 = _S1342 == 4U;
                }
                else
                {
                    is_inside_6 = false;
                }
                if(is_inside_6)
                {
                    if(_S1609)
                    {
                        return _S1337;
                    }
                    uint _S1751 = noiseAddress(first_r_0->seed, b_7);
                    bool _S1752 = b_7 < last_b_1;
                    FKRay _S1753 = ray_4;
                    FKSurface _S1754 = surface_11;
                    Facets _S1755 = facets_7;
                    ShadowContext _S1756 = context_5;
                    SkySample _S1757 = sampleSky_0(&_S1753, &_S1754, wavelength_16, _S1605, _S1607, _S1616, is_inside_7, _S1751, &_S1755, _S1752, &_S1756);
                    float3  _S1758 = pathColor(throughput_6 * _S1757.color, spectral_weight_2, wavelength_16);
                    return Shift_x24init_0(_S1758, 1.0f);
                }
                if(_S1750)
                {
                    is_inside_6 = nee_3;
                }
                else
                {
                    is_inside_6 = false;
                }
                if(is_inside_6)
                {
                    is_inside_6 = !_S1582;
                }
                else
                {
                    is_inside_6 = false;
                }
                if(is_inside_6)
                {
                    float _S1759 = rgb_to_greyscale(light_4.radiance);
                    bool _S1760 = !(_S1759 > 0.0f);
                    if(_S1760)
                    {
                        return _S1337;
                    }
                    float3  _S1761 = pathColor(throughput_6 * lit_0, spectral_weight_2, wavelength_16);
                    return Shift_x24init_0(_S1761, 1.0f);
                }
                if(_S1347)
                {
                    is_inside_6 = _S1342 == 2U;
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
                    float3  _S1762 = pathColor(throughput_6 * emission_1, spectral_weight_2, wavelength_16);
                    return Shift_x24init_0(_S1762, 1.0f);
                }
                if(_S1347)
                {
                    is_inside_6 = _S1342 == 1U;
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
                    is_inside_6 = !_S1582;
                }
                else
                {
                    is_inside_6 = false;
                }
                if(is_inside_6)
                {
                    float3  _S1763 = pathColor(throughput_6 * emission_1, spectral_weight_2, wavelength_16);
                    return Shift_x24init_0(_S1763, 1.0f);
                }
                return _S1337;
            }
            else
            {
                if(_S1635)
                {
                    _S1710 = scatter_2;
                }
                else
                {
                    _S1710 = false;
                }
                if(_S1710)
                {
                    bool _S1764 = b_7 > 0U;
                    if(_S1764)
                    {
                        Reservoir candidate_4 = chain_2;
                        if(_S1650)
                        {
                            float3  _S1765 = safeDivide(throughput_6 * emission_1, chain_throughput_2);
                            (&candidate_4)->radiance = _S1765;
                        }
                        else
                        {
                            if(_S1582)
                            {
                                candidate_4 = here_0;
                            }
                        }
                        float3  _S1766 = pathColor(throughput_6 * emission_1, spectral_weight_2, wavelength_16);
                        Reservoir _S1767 = withEnd(candidate_4, 1U, b_7, _S1766, counts_9);
                        offer(sel_2, _S1767, _S1766 * make_float3 (scale_3) / make_float3 (density_13));
                    }
                    else
                    {
                        float3  _S1768 = pathColor(throughput_6 * emission_1, spectral_weight_2, wavelength_16);
                        float3  _S1769 = clampContribution(_S1768, sel_2->clamps.x / scale_3);
                        float3  _S1770 = sel_2->glow + _S1769;
                        sel_2->glow = _S1770;
                    }
                    if(nee_3)
                    {
                        float3  _S1771 = pathColor(throughput_6 * lit_0, spectral_weight_2, wavelength_16);
                        Reservoir candidate_5 = chain_2;
                        if(_S1650)
                        {
                            float3  _S1772 = safeDivide(_S1771, chain_throughput_2);
                            (&candidate_5)->radiance = _S1772;
                            bool _S1773 = blurs(_S1384, min_pdf_4);
                            uint _S1774 = suffixBounces(counts_9, (&chain_2)->bounces, false, _S1773);
                            (&candidate_5)->bounces = _S1774;
                        }
                        else
                        {
                            if(_S1582)
                            {
                                candidate_5 = here_0;
                                uint _S1775 = insertBits_0((&candidate_5)->path, 1U, 21U, 1U);
                                (&candidate_5)->path = _S1775;
                                (&candidate_5)->dir = light_4.dir;
                                (&candidate_5)->radiance = light_4.radiance;
                            }
                            else
                            {
                                uint _S1776 = insertBits_0(strata_2, b_7 + 1U, 5U, 5U);
                                uint _S1777 = insertBits_0(_S1776, 2U, 10U, 2U);
                                (&candidate_5)->path = _S1777;
                            }
                        }
                        Reservoir _S1778 = withEnd(candidate_5, 0U, b_7, _S1771, counts_9);
                        offer(sel_2, _S1778, _S1771 * make_float3 (scale_3) / make_float3 (density_13));
                    }
                    if(nee_3)
                    {
                        refracted_9 = !_S1609;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        bool _S1779 = environmentMapped_0();
                        _S1711 = _S1779;
                    }
                    else
                    {
                        _S1711 = false;
                    }
                    if(_S1711)
                    {
                        uint _S1780 = noiseAddress(first_r_0->seed, b_7);
                        bool _S1781 = b_7 < last_b_1;
                        FKRay _S1782 = ray_4;
                        FKSurface _S1783 = surface_11;
                        Facets _S1784 = facets_7;
                        ShadowContext _S1785 = context_5;
                        SkySample _S1786 = sampleSky_0(&_S1782, &_S1783, wavelength_16, _S1605, _S1607, _S1616, is_inside_7, _S1780, &_S1784, _S1781, &_S1785);
                        float3  _S1787 = pathColor(throughput_6 * _S1786.color, spectral_weight_2, wavelength_16);
                        Reservoir candidate_6 = chain_2;
                        if(_S1650)
                        {
                            float3  _S1788 = safeDivide(_S1787, chain_throughput_2);
                            (&candidate_6)->radiance = _S1788;
                            bool _S1789 = blurs(_S1384, min_pdf_4);
                            uint _S1790 = suffixBounces(counts_9, (&chain_2)->bounces, false, _S1789);
                            (&candidate_6)->bounces = _S1790;
                        }
                        else
                        {
                            if(_S1582)
                            {
                                candidate_6 = here_0;
                                uint _S1791 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S1791;
                                (&candidate_6)->dir = _S1786.dir;
                                (&candidate_6)->radiance = _S1786.radiance;
                            }
                            else
                            {
                                uint _S1792 = insertBits_0(strata_2, b_7 + 1U, 5U, 5U);
                                uint _S1793 = insertBits_0(_S1792, 2U, 10U, 2U);
                                (&candidate_6)->path = _S1793;
                            }
                        }
                        Reservoir _S1794 = withEnd(candidate_6, 4U, b_7, _S1787, counts_9);
                        offer(sel_2, _S1794, _S1787 * make_float3 (scale_3) / make_float3 (density_13));
                    }
                }
            }
            throughput_7 = throughput_6;
            density_14 = density_13;
        }
        if(scatter_2)
        {
            if(_S1621)
            {
                _S1709 = true;
            }
            else
            {
                _S1709 = _S1625;
            }
        }
        else
        {
            _S1709 = false;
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
        bool _S1795;
        bool wrong_side_0;
        bool last_0;
        bool _S1796;
        bool _S1797;
        bool _S1798;
        bool straight_0;
        bool _S1799;
        bool _S1800;
        bool _S1801;
        bool _S1802;
        bool _S1803;
        bool _S1804;
        bool _S1805;
        bool _S1806;
        bool _S1807;
        bool _S1808;
        bool collides_1;
        bool _S1809;
        bool _S1810;
        bool _S1811;
        bool _S1812;
        bool diffused_2;
        bool _S1813;
        bool _S1814;
        bool passes_2;
        bool _S1815;
        bool _S1816;
        bool _S1817;
        bool _S1818;
        bool _S1819;
        bool diffused_3;
        uint counts_10;
        uint counts_11;
        if(_S1709)
        {
            if(replay_1)
            {
                viewed_2 = _S1664;
            }
            else
            {
                viewed_2 = false;
            }
            uint _S1820 = extractBits_0(_S1338, 15U, 3U);
            uint _S1821 = extractBits_0(_S1338, 18U, 3U);
            uint _S1822 = _slang_select(_S1663, _S1821,_S1820);
            float3  _S1823 = first_r_0->dir;
            bool refracted_10 = _S1822 == 1U;
            SampleBSDF _S1824 = SampleBSDF_x24init_0(_S1336, _S1336, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_6 = _S1824;
            if(_S1619)
            {
                _S1710 = !_S1609;
            }
            else
            {
                _S1710 = false;
            }
            Facets facets_8;
            BSDFMaterial material_33;
            if(_S1710)
            {
                ClosurePick_0 _S1825 = closuresPick_0((&ray_4)->unit_direction, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_16, _S1605, (&surface_11)->random_state);
                bool _S1826 = (_S1825.total_4) > 0.0f;
                if(_S1826)
                {
                    material_33 = _S1825.material_26;
                    facets_8 = _S1825.facets_4;
                }
                else
                {
                    material_33 = material_32;
                    facets_8 = facets_7;
                }
                sky_pdf_4 = _S1825.total_4;
            }
            else
            {
                material_33 = material_32;
                sky_pdf_4 = 1.0f;
                facets_8 = facets_7;
            }
            if(viewed_2)
            {
                uint _S1827 = extractBits_0(_S1338, 22U, 1U);
                bool _S1828 = is_inside_7 != (_S1827 == 1U);
                if(_S1828)
                {
                    return _S1337;
                }
                bool _S1829 = _S1341 == 1U;
                if(_S1829)
                {
                    float3  _S1830 = (fcptHitPosition((_S1349)));
                    throughput_9 = _S1830;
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
                    BSDFMaterial _S1831 = material_33;
                    bool _S1832 = isTranslucent_0(&_S1831);
                    if(_S1832)
                    {
                        refracted_9 = _S1822 == 0U;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        float3  _S1833 = (&surface_11)->smooth_n;
                        float3  _S1834 = throughput_9 - (&ray_4)->origin;
                        float3  _S1835 = _slang_select(_S1829, _S1834,_S1823);
                        _S1711 = (dot_0(_S1833, _S1835) * _S1583) < 0.0f;
                    }
                    else
                    {
                        _S1711 = false;
                    }
                    refracted_9 = _S1711;
                }
                if(_S1829)
                {
                    float3  _S1836 = (&ray_4)->origin;
                    float _S1837 = (&surface_11)->geometry_offset;
                    float3  _S1838 = (&surface_11)->smooth_n;
                    float3  _S1839 = - (&surface_11)->smooth_n;
                    bool _S1840 = is_inside_7 != refracted_9;
                    float3  _S1841 = _slang_select(_S1840, _S1839,_S1838);
                    float3  _S1842 = throughput_9 - (_S1836 + make_float3 (_S1837) * _S1841);
                    float3  _S1843 = ((((_S1842)) * make_float3(rnorm3df(((_S1842)).x, ((_S1842)).y, ((_S1842)).z))));
                    f_15 = _S1843;
                }
                else
                {
                    f_15 = _S1823;
                }
                bool _S1844 = !_S1609;
                if(_S1844)
                {
                    bool _S1845 = wrongSide_0(is_inside_7, refracted_9, f_15, (&surface_11)->geometry_n);
                    _S1711 = _S1845;
                }
                else
                {
                    _S1711 = false;
                }
                if(_S1711)
                {
                    return _S1337;
                }
                float3  _S1846 = throughput_9;
                throughput_9 = f_15;
                counts_10 = _S1822;
                wrong_side_0 = false;
                f_15 = _S1846;
            }
            else
            {
                bool _S1847 = !_S1663;
                if(_S1847)
                {
                    if(_S1619)
                    {
                        refracted_9 = !_S1609;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        _S1711 = !(sky_pdf_4 > 0.0f);
                    }
                    else
                    {
                        _S1711 = false;
                    }
                    if(_S1711)
                    {
                        if(replay_1)
                        {
                            return _S1337;
                        }
                        break;
                    }
                    SampleBSDF bsdf_sampled_0;
                    if(_S1609)
                    {
                        SampleBSDF _S1848 = (fcptSampleHair(((&surface_11)->hair), (material_33.albedo), (material_33.specular_tint), ((&ray_4)->unit_direction), ((&surface_11)->random_state)));
                        bsdf_sampled_0 = _S1848;
                    }
                    else
                    {
                        SampleBSDF _S1849 = sampleBSDF((&ray_4)->unit_direction, (&surface_11)->smooth_n, material_33, _S1616.x, _S1616.y, facets_8, (&surface_11)->random_state, _S1680);
                        bsdf_sampled_0 = _S1849;
                    }
                    if(_S1609)
                    {
                        _S1795 = !(((&bsdf_sampled_0)->pdf) > 0.0f);
                    }
                    else
                    {
                        _S1795 = false;
                    }
                    if(_S1795)
                    {
                        if(replay_1)
                        {
                            return _S1337;
                        }
                        break;
                    }
                    bool _S1850 = !_S1609;
                    if(_S1850)
                    {
                        bool _S1851 = wrongSide_0(is_inside_7, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n);
                        wrong_side_0 = _S1851;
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
                        _S1796 = (material_33.roughness) > 0.0f;
                    }
                    else
                    {
                        _S1796 = false;
                    }
                    if(_S1796)
                    {
                        float _S1852 = _S1616.x;
                        float _S1853 = _S1616.y;
                        Facets _S1854 = drawFacets((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_33, (&bsdf_sampled_0)->random_state);
                        SampleBSDF _S1855 = sampleBSDF((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_33, _S1852, _S1853, _S1854, (&bsdf_sampled_0)->random_state, _S1680);
                        (&bsdf_sampled_0)->unit_direction = _S1855.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S1855.refracted;
                        (&bsdf_sampled_0)->throughput = _S1855.throughput;
                        (&bsdf_sampled_0)->lobe = _S1855.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S1856 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n)) * (&surface_11)->geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S1856;
                        }
                    }
                    if(_S1619)
                    {
                        _S1797 = _S1850;
                    }
                    else
                    {
                        _S1797 = false;
                    }
                    if(_S1797)
                    {
                        float3  _S1857 = (&bsdf_sampled_0)->throughput * make_float3 (sky_pdf_4);
                        (&bsdf_sampled_0)->throughput = _S1857;
                    }
                    uint _S1858 = (&bsdf_sampled_0)->lobe;
                    float3  _S1859 = (&bsdf_sampled_0)->unit_direction;
                    bool _S1860 = (&bsdf_sampled_0)->refracted;
                    lobe_6 = bsdf_sampled_0;
                    float _S1861 = (&bsdf_sampled_0)->pdf;
                    float _S1862 = _slang_select(wrong_side_0, 0.0f,_S1861);
                    (&lobe_6)->pdf = _S1862;
                    throughput_9 = _S1859;
                    counts_10 = _S1858;
                    refracted_9 = _S1860;
                }
                else
                {
                    throughput_9 = _S1823;
                    counts_10 = _S1822;
                    wrong_side_0 = false;
                    refracted_9 = refracted_10;
                }
                f_15 = reconnection_1;
            }
            if(viewed_2)
            {
                _S1711 = true;
            }
            else
            {
                _S1711 = _S1663;
            }
            float3  chain_throughput_3;
            if(_S1711)
            {
                if(_S1609)
                {
                    SampleBSDF _S1863 = (fcptConnectHair(((&surface_11)->hair), (material_33.albedo), (material_33.specular_tint), ((&ray_4)->unit_direction), (throughput_9)));
                    lobe_6 = _S1863;
                }
                else
                {
                    bool _S1864 = !_S1619;
                    if(_S1864)
                    {
                        _S1795 = true;
                    }
                    else
                    {
                        _S1795 = sky_pdf_4 > 0.0f;
                    }
                    if(_S1795)
                    {
                        float3  _S1865 = (&ray_4)->unit_direction;
                        float3  _S1866 = negate_0(_S1865);
                        float _S1867 = sign_0(_S1583);
                        float3  _S1868 = (&surface_11)->smooth_n * make_float3 (_S1867);
                        float _S1869 = dot_0(_S1868, throughput_9);
                        float _S1870 = material_33.roughness;
                        float _S1871 = _S1870 * _S1870;
                        AnisotropicFrame _S1872 = anisotropicFrame(material_33, _S1868);
                        SheenProfile _S1873 = sheenProfile(_S1866, _S1868, material_33);
                        CoatFrame _S1874 = coatFrame(material_33, _S1868);
                        float3  _S1875 = coatSeries(_S1874, material_33);
                        float3  _S1876 = reflectedHalf(_S1865, throughput_9);
                        bool _S1877 = counts_10 == 1U;
                        if(_S1877)
                        {
                            float3  _S1878 = refractedHalf(_S1865, throughput_9, (&surface_11)->smooth_n, _S1616.x, _S1616.y);
                            throughput_10 = _S1878;
                        }
                        else
                        {
                            throughput_10 = _S1876;
                        }
                        Facets _S1879 = facets_8;
                        float3  _S1880 = facets_8.coat_h;
                        bool _S1881 = (dot_0(_S1880, _S1880)) > 0.0f;
                        float3  _S1882 = _slang_select(_S1881, _S1876,_S1336);
                        float _S1883 = _S1616.x;
                        float _S1884 = _S1616.y;
                        Weights _S1885 = lobeWeights(_S1865, _S1866, _S1868, facets_8.h, _S1879.coat_h, throughput_10, _S1882, _S1872, _S1873, _S1874, _S1875, material_33, _S1883, _S1884);
                        switch(counts_10)
                        {
                        case 0U:
                            {
                                float _S1886 = diffusePDF(_S1869, (F32_abs((_S1583))), material_33, _S1885);
                                float3  _S1887 = diffuseBSDF(throughput_9, _S1868, material_33, _S1885);
                                spread_4 = _S1886;
                                throughput_11 = _S1887;
                                break;
                            }
                        case 1U:
                            {
                                float _S1888 = dot_0(throughput_9, throughput_10);
                                float _S1889 = vndfPDF(_S1866, throughput_10, _S1868, (F32_abs((_S1583))), _S1871, _S1872, _S1885.v_dot_h);
                                float _S1890 = refractPDF(_S1888, _S1889, _S1885, _S1883, _S1884);
                                float _S1891 = maskingG1(throughput_9, _S1868, -1.0f, _S1871, _S1872);
                                float3  _S1892 = refractBSDF(_S1891, material_33, _S1885);
                                spread_4 = _S1890;
                                throughput_11 = _S1892;
                                break;
                            }
                        case 4U:
                            {
                                float _S1893 = sheenVelvetPDF(_S1869, (F32_abs((_S1583))), _S1885);
                                float3  _S1894 = sheenVelvetBSDF(throughput_9, _S1866, _S1876, _S1868, material_33, _S1885);
                                spread_4 = _S1893;
                                throughput_11 = _S1894;
                                break;
                            }
                        case 5U:
                            {
                                float _S1895 = coatPDF(_S1866, _S1882, _S1874, _S1885);
                                float3  _S1896 = coatBSDF(_S1885);
                                spread_4 = _S1895;
                                throughput_11 = _S1896;
                                break;
                            }
                        case 6U:
                            {
                                ToonProfile _S1897 = toonProfile(_S1866, _S1868, material_33);
                                float _S1898 = toonPDF(throughput_9, _S1868, _S1897, _S1885);
                                float3  _S1899 = toonBSDF(throughput_9, _S1868, _S1897, _S1885);
                                spread_4 = _S1898;
                                throughput_11 = _S1899;
                                break;
                            }
                        default:
                            {
                                float _S1900 = vndfPDF(_S1866, throughput_10, _S1868, (F32_abs((_S1583))), _S1871, _S1872, _S1885.v_dot_h);
                                float _S1901 = reflectPDF(_S1900, _S1885);
                                float _S1902 = maskingG1(throughput_9, _S1868, 1.0f, _S1871, _S1872);
                                float3  _S1903 = reflectBSDF(_S1902, _S1885);
                                spread_4 = _S1901;
                                throughput_11 = _S1903;
                                break;
                            }
                        }
                        bool _S1904 = spread_4 > 0.0f;
                        if(_S1904)
                        {
                            if(_S1619)
                            {
                                float3  lobe_throughput_0 = throughput_11 * make_float3 (sky_pdf_4);
                                chain_throughput_3 = lobe_throughput_0;
                            }
                            else
                            {
                                chain_throughput_3 = throughput_11;
                            }
                            SampleBSDF _S1905 = SampleBSDF_x24init_0(throughput_9, chain_throughput_3, (&surface_11)->random_state, _S1877, counts_10, spread_4);
                            lobe_6 = _S1905;
                        }
                    }
                }
            }
            bool _S1906 = counts_10 == 0U;
            if(_S1906)
            {
                _S1795 = true;
            }
            else
            {
                _S1795 = counts_10 == 4U;
            }
            if(_S1795)
            {
                last_0 = true;
            }
            else
            {
                last_0 = counts_10 == 6U;
            }
            BSDFMaterial _S1907 = material_33;
            BSDFMaterial _S1908 = material_33;
            bool _S1909 = counts_10 == 5U;
            float _S1910 = _slang_select(_S1909, _S1908.coat_roughness,_S1907.roughness);
            bool _S1911 = !_S1609;
            if(_S1911)
            {
                _S1796 = !last_0;
            }
            else
            {
                _S1796 = false;
            }
            if(_S1796)
            {
                bool _S1912 = _S1910 == 0.0f;
                if(_S1912)
                {
                    _S1797 = true;
                }
                else
                {
                    bool _S1913 = counts_10 == 1U;
                    if(_S1913)
                    {
                        _S1797 = (_S1616.x) == (_S1616.y);
                    }
                    else
                    {
                        _S1797 = false;
                    }
                }
            }
            else
            {
                _S1797 = false;
            }
            if(_S1911)
            {
                _S1798 = counts_10 == 1U;
            }
            else
            {
                _S1798 = false;
            }
            if(_S1798)
            {
                straight_0 = (material_33.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_1)
            {
                _S1799 = _S1911;
            }
            else
            {
                _S1799 = false;
            }
            if(_S1799)
            {
                _S1800 = counts_10 == 1U;
            }
            else
            {
                _S1800 = false;
            }
            if(_S1800)
            {
                _S1801 = (_S1616.x) == (_S1616.y);
            }
            else
            {
                _S1801 = false;
            }
            if(_S1623)
            {
                _S1802 = !straight_0;
            }
            else
            {
                _S1802 = false;
            }
            if(_S1802)
            {
                _S1803 = true;
            }
            else
            {
                if(_S1911)
                {
                    uint _S1914 = droppedLobes(_S1607, material_33);
                    _S1803 = ((_S1914 >> counts_10) & 1U) == 1U;
                }
                else
                {
                    _S1803 = false;
                }
            }
            if(_S1803)
            {
                if(replay_1)
                {
                    return _S1337;
                }
                break;
            }
            BSDFMaterial _S1915 = material_33;
            bool _S1916 = isTranslucent_0(&_S1915);
            if(_S1916)
            {
                _S1804 = _S1906;
            }
            else
            {
                _S1804 = false;
            }
            if(_S1804)
            {
                _S1805 = (dot_0(throughput_9, (&surface_11)->geometry_n)) < 0.0f;
            }
            else
            {
                _S1805 = false;
            }
            bool _S1917 = ((&lobe_6)->pdf) > 0.0f;
            if(_S1917)
            {
                if(last_0)
                {
                    _S1806 = true;
                }
                else
                {
                    _S1806 = ((&lobe_6)->pdf * (&prev_2)->cos / ((&hit_2)->distance * (&hit_2)->distance) * threshold_1) <= 1.0f;
                }
            }
            else
            {
                _S1806 = false;
            }
            bool _S1918 = ((&lobe_6)->pdf) > 0.0f;
            if(_S1918)
            {
                if(last_0)
                {
                    _S1807 = true;
                }
                else
                {
                    _S1807 = _S1910 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1807 = false;
            }
            bool _S1919 = _S1342 == 1U;
            if(_S1919)
            {
                _S1808 = true;
            }
            else
            {
                _S1808 = _S1342 == 2U;
            }
            bool _S1920 = environmentMapped_0();
            if(nee_3)
            {
                collides_1 = !_S1797;
            }
            else
            {
                collides_1 = false;
            }
            if(collides_1)
            {
                _S1809 = !wrong_side_0;
            }
            else
            {
                _S1809 = false;
            }
            if(_S1809)
            {
                _S1810 = ((&lobe_6)->pdf) > 0.0f;
            }
            else
            {
                _S1810 = false;
            }
            if(_S1810)
            {
                if(_S1663)
                {
                    _S1811 = _S1806;
                }
                else
                {
                    _S1811 = false;
                }
                if(_S1811)
                {
                    if(_S1808)
                    {
                        _S1812 = true;
                    }
                    else
                    {
                        if(_S1671)
                        {
                            _S1812 = _S1344;
                        }
                        else
                        {
                            _S1812 = false;
                        }
                        if(_S1812)
                        {
                            diffused_2 = _S1920;
                        }
                        else
                        {
                            diffused_2 = false;
                        }
                        _S1812 = diffused_2;
                    }
                }
                else
                {
                    _S1812 = false;
                }
                if(_S1812)
                {
                    diffused_2 = true;
                }
                else
                {
                    bool _S1921 = !_S1663;
                    if(_S1921)
                    {
                        diffused_2 = b_7 < last_b_1;
                    }
                    else
                    {
                        diffused_2 = false;
                    }
                    if(diffused_2)
                    {
                        bool _S1922 = !viewed_2;
                        if(_S1922)
                        {
                            _S1813 = true;
                        }
                        else
                        {
                            if(_S1807)
                            {
                                if(_S1808)
                                {
                                    _S1813 = true;
                                }
                                else
                                {
                                    bool _S1923 = _S1341 == 3U;
                                    if(_S1923)
                                    {
                                        _S1813 = _S1920;
                                    }
                                    else
                                    {
                                        _S1813 = false;
                                    }
                                }
                            }
                            else
                            {
                                _S1813 = false;
                            }
                        }
                    }
                    else
                    {
                        _S1813 = false;
                    }
                    diffused_2 = _S1813;
                }
                _S1811 = diffused_2;
            }
            else
            {
                _S1811 = false;
            }
            float _S1924 = (&lobe_6)->pdf;
            if(_S1619)
            {
                _S1812 = _S1911;
            }
            else
            {
                _S1812 = false;
            }
            if(_S1812)
            {
                if(_S1811)
                {
                    diffused_2 = true;
                }
                else
                {
                    diffused_2 = _S1384 < 4.294967296e+09f;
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
                    _S1813 = true;
                }
                else
                {
                    BSDFMaterial _S1925 = material_33;
                    bool _S1926 = isTranslucent_0(&_S1925);
                    if(_S1926)
                    {
                        _S1813 = _S1906;
                    }
                    else
                    {
                        _S1813 = false;
                    }
                    if(_S1813)
                    {
                        _S1814 = (dot_0((&surface_11)->smooth_n, throughput_9) * _S1583) < 0.0f;
                    }
                    else
                    {
                        _S1814 = false;
                    }
                    _S1813 = _S1814;
                }
                float _S1927 = closuresDensity_0((&ray_4)->unit_direction, throughput_9, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_16, _S1605, _S1616.x, _S1616.y, _S1813, (&surface_11)->random_state);
                spread_4 = _S1927;
            }
            else
            {
                spread_4 = _S1924;
            }
            if(nee_3)
            {
                _S1813 = !_S1797;
            }
            else
            {
                _S1813 = false;
            }
            if(_S1813)
            {
                _S1814 = !wrong_side_0;
            }
            else
            {
                _S1814 = false;
            }
            if(_S1814)
            {
                float3  _S1928 = (&surface_11)->smooth_n;
                float3  _S1929 = - (&surface_11)->smooth_n;
                float3  _S1930 = _slang_select(_S1805, _S1929,_S1928);
                float3  _S1931 = (&ray_4)->origin;
                float3  _S1932 = (&surface_11)->smooth_n;
                float3  _S1933 = _slang_select(_S1613, _S1336,_S1932);
                NEEVertex _S1934 = NEEVertex_x24init_0(false, spread_4, _S1931, _S1933, (&ray_4)->origin + make_float3 ((&surface_11)->geometry_offset) * _S1930);
                nee_vertex_2 = _S1934;
            }
            else
            {
                if(_S1609)
                {
                    passes_2 = true;
                }
                else
                {
                    passes_2 = counts_10 != 1U;
                }
                if(passes_2)
                {
                    _S1815 = true;
                }
                else
                {
                    _S1815 = (_S1616.x) != (_S1616.y);
                }
                if(_S1815)
                {
                    (&nee_vertex_2)->none = true;
                }
            }
            if(_S1663)
            {
                bool _S1935 = !_S1806;
                if(_S1935)
                {
                    return _S1337;
                }
                bool _S1936 = _S1342 != 1U;
                if(_S1936)
                {
                    passes_2 = _S1342 != 2U;
                }
                else
                {
                    passes_2 = false;
                }
                if(passes_2)
                {
                    if(_S1671)
                    {
                        is_inside_6 = _S1344;
                    }
                    else
                    {
                        is_inside_6 = false;
                    }
                    if(is_inside_6)
                    {
                        float _S1937 = _slang_select(nee_3, spread_4,0.0f);
                        float _S1938 = escapeWeight_0(_S1937, _S1823);
                        density_16 = _S1938;
                    }
                    else
                    {
                        density_16 = 1.0f;
                    }
                    bool _S1939 = _S1340 < _S1339;
                    if(_S1939)
                    {
                        bool _S1940 = suffixWithin(counts_9, first_r_0->bounces, limits_2);
                        is_inside_6 = !_S1940;
                    }
                    else
                    {
                        is_inside_6 = false;
                    }
                    if(is_inside_6)
                    {
                        return _S1337;
                    }
                    bool _S1941 = blurs(_S1384, (F32_min((min_pdf_4), (spread_4))));
                    if(_S1939)
                    {
                        if(_S1941)
                        {
                            is_inside_6 = true;
                        }
                        else
                        {
                            uint _S1942 = extractBits_0(first_r_0->bounces, 31U, 1U);
                            is_inside_6 = _S1942 == 1U;
                        }
                    }
                    else
                    {
                        is_inside_6 = false;
                    }
                    if(is_inside_6)
                    {
                        return _S1337;
                    }
                    return Shift_x24init_0(throughput_7 * ((&lobe_6)->throughput * make_float3 ((&lobe_6)->pdf)) * first_r_0->radiance * make_float3 (density_16) / make_float3 (first_r_0->jac), density_14 * (&lobe_6)->pdf / first_r_0->jac);
                }
                float3  _S1943 = throughput_7 * make_float3 ((&lobe_6)->pdf);
                float _S1944 = density_14 * (&lobe_6)->pdf;
                throughput_10 = _S1943;
                density_16 = _S1944;
            }
            else
            {
                throughput_10 = throughput_7;
                density_16 = density_14;
            }
            uint _S1945 = (fcptLayers((hit_2)));
            bool _S1946 = _S1945 > 1U;
            if(_S1946)
            {
                passes_2 = (counts_10 == 1U) != passed_1;
            }
            else
            {
                passes_2 = false;
            }
            if(viewed_2)
            {
                _S1815 = passes_2;
            }
            else
            {
                _S1815 = false;
            }
            if(_S1815)
            {
                return _S1337;
            }
            if(replay_1)
            {
                _S1816 = b_7 <= _S1348;
            }
            else
            {
                _S1816 = false;
            }
            if(_S1816)
            {
                _S1817 = _S1582;
            }
            else
            {
                _S1817 = false;
            }
            if(_S1817)
            {
                _S1818 = _S1806;
            }
            else
            {
                _S1818 = false;
            }
            if(_S1818)
            {
                _S1819 = true;
            }
            else
            {
                if(viewed_2)
                {
                    _S1819 = !_S1807;
                }
                else
                {
                    _S1819 = false;
                }
            }
            if(_S1819)
            {
                return _S1337;
            }
            if(viewed_2)
            {
                float3  _S1947 = throughput_10 * ((&lobe_6)->throughput * make_float3 ((&lobe_6)->pdf));
                float _S1948 = (&lobe_6)->pdf;
                throughput_11 = _S1947;
                density_17 = _S1948;
            }
            else
            {
                float3  _S1949 = throughput_10 * max_0((&lobe_6)->throughput, _S1336);
                throughput_11 = _S1949;
                density_17 = density_16;
            }
            bool _S1950;
            if(_S1635)
            {
                _S1950 = !_S1650;
            }
            else
            {
                _S1950 = false;
            }
            bool _S1951;
            if(_S1950)
            {
                _S1951 = _S1582;
            }
            else
            {
                _S1951 = false;
            }
            bool _S1952;
            if(_S1951)
            {
                _S1952 = _S1806;
            }
            else
            {
                _S1952 = false;
            }
            if(_S1952)
            {
                chain_2 = here_0;
                uint _S1953 = insertBits_0((&chain_2)->path, counts_10, 18U, 3U);
                uint _S1954 = _slang_select(nee_3, 1U,0U);
                uint _S1955 = insertBits_0(_S1953, _S1954, 21U, 1U);
                (&chain_2)->path = _S1955;
                float _S1956 = (&chain_2)->jac * (&lobe_6)->pdf;
                (&chain_2)->jac = _S1956;
                (&chain_2)->dir = throughput_9;
                uint _S1957 = counts_9 & 3749574623U;
                (&chain_2)->bounces = _S1957;
                chain_throughput_3 = throughput_11;
            }
            else
            {
                chain_throughput_3 = chain_throughput_2;
            }
            Vertex _S1958 = Vertex_x24init_0(_S1807, counts_10, (&lobe_6)->pdf, (F32_abs((dot_0((&surface_11)->geometry_n, throughput_9)))), is_inside_7);
            prev_2 = _S1958;
            bool _S1959 = !_S1797;
            bool _S1960;
            if(_S1959)
            {
                _S1960 = !straight_0;
            }
            else
            {
                _S1960 = false;
            }
            bool _S1961;
            if(_S1960)
            {
                _S1961 = !passes_2;
            }
            else
            {
                _S1961 = false;
            }
            if(_S1961)
            {
                float _S1962 = (F32_min((min_pdf_4), (spread_4)));
                min_pdf_5 = _S1962;
            }
            else
            {
                min_pdf_5 = min_pdf_4;
            }
            bool _S1963 = !straight_0;
            bool _S1964;
            if(_S1963)
            {
                _S1964 = !passes_2;
            }
            else
            {
                _S1964 = false;
            }
            if(_S1964)
            {
                uint _S1965 = bounceKind(counts_10, _S1805);
                uint _S1966 = taken(counts_9, _S1965);
                counts_11 = _S1966;
                diffused_3 = last_0;
            }
            else
            {
                counts_11 = counts_9;
                diffused_3 = diffused_1;
            }
            bool _S1967 = counts_10 == 1U;
            bool _S1968;
            if(_S1967)
            {
                _S1968 = (_S1616.x) == (_S1616.y);
            }
            else
            {
                _S1968 = false;
            }
            float sky_pdf_5 = _slang_select(_S1968, sky_pdf_3,spread_4);
            float _S1969 = _slang_select(_S1609, 0.0f,sky_pdf_5);
            float _S1970 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_6)->pdf))))), (3.14159274101257324f)));
            float _S1971 = _slang_select(_S1959, _S1970,0.0f);
            float _S1972 = spread_3 + _S1971;
            bool _S1973;
            if(refracted_9)
            {
                _S1973 = !_S1805;
            }
            else
            {
                _S1973 = false;
            }
            bool is_inside_8;
            if(_S1973)
            {
                bool _S1974 = !is_inside_7;
                is_inside_8 = _S1974;
            }
            else
            {
                is_inside_8 = is_inside_7;
            }
            FKSurface _S1975 = surface_11;
            bool _S1976 = boundsVolume_0(&_S1975);
            bool _S1977;
            if(_S1976)
            {
                _S1977 = !passes_2;
            }
            else
            {
                _S1977 = false;
            }
            if(_S1977)
            {
                FKSurface faced_2 = surface_11;
                float3  _S1978 = (&surface_11)->geometry_n;
                float3  _S1979 = - (&surface_11)->geometry_n;
                float3  _S1980 = _slang_select(turned_2, _S1979,_S1978);
                (&faced_2)->geometry_n = _S1980;
                FKMedium _S1981 = Medium_x24init_0(scatter_in_1, extinction_in_1, g_in_1);
                FKMedium _S1982 = (fcptOutsideMedium((hit_2)));
                FKSurface _S1983 = faced_2;
                FKMedium _S1984 = _S1981;
                FKMedium _S1985 = _S1982;
                MediumSides _S1986 = mediumSides_0(&_S1983, &_S1984, filling_3, (&ray_4)->unit_direction, &_S1985);
                bool _S1987 = ((dot_0(throughput_9, (&surface_11)->geometry_n)) > 0.0f) == ((dot_0((&surface_11)->geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S1988 = _slang_select(_S1987, _S1986.front.scatter,_S1986.behind.scatter);
                scatter_in_1 = _S1988;
                float3  _S1989 = scatter_in_1;
                float _S1990 = upsample(scatter_in_1, wavelength_16);
                float3  _S1991 = make_float3 (_S1990);
                float3  _S1992 = _slang_select(_S1658, _S1991,_S1989);
                scatter_in_1 = _S1992;
                float3  _S1993 = _slang_select(_S1987, _S1986.front.extinction,_S1986.behind.extinction);
                extinction_in_1 = _S1993;
                float3  _S1994 = extinction_in_1;
                float _S1995 = upsample(extinction_in_1, wavelength_16);
                float3  _S1996 = make_float3 (_S1995);
                float3  _S1997 = _slang_select(_S1658, _S1996,_S1994);
                extinction_in_1 = _S1997;
                float _S1998 = _slang_select(_S1987, _S1986.front.g,_S1986.behind.g);
                g_in_1 = _S1998;
                uint _S1999 = _S1986.fillings.x;
                uint _S2000 = _S1986.fillings.y;
                uint _S2001 = _slang_select(_S1987, _S2000,_S1999);
                bool _S2002 = (fcptVaryingUsed());
                uint _S2003 = _slang_select(_S2002, _S2001,4294967295U);
                filling_3 = _S2003;
            }
            (&ray_4)->unit_direction = throughput_9;
            bool _S2004 = !passes_2;
            if(_S2004)
            {
                float _S2005 = (&surface_11)->geometry_offset;
                float _S2006 = _slang_select(straight_0, 0.0f,_S2005);
                float3  _S2007 = (&surface_11)->smooth_n;
                float3  _S2008 = - (&surface_11)->smooth_n;
                bool _S2009 = is_inside_8 != _S1805;
                float3  _S2010 = _slang_select(_S2009, _S2008,_S2007);
                float3  _S2011 = (&ray_4)->origin + make_float3 (_S2006) * _S2010;
                (&ray_4)->origin = _S2011;
            }
            throughput_10 = throughput_11;
            chain_throughput_2 = chain_throughput_3;
            density_16 = density_17;
            viewed_2 = _S1801;
            sky_pdf_4 = _S1969;
            spread_4 = _S1972;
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
        bool _S2012 = !scatter_2;
        if(_S2012)
        {
            _S1710 = true;
        }
        else
        {
            _S1710 = straight_0;
        }
        if(_S1710)
        {
            refracted_9 = true;
        }
        else
        {
            refracted_9 = passes_2;
        }
        if(refracted_9)
        {
            _S1711 = last_b_1 < 30U;
        }
        else
        {
            _S1711 = false;
        }
        if(_S1711)
        {
            uint last_b_2 = last_b_1 + 1U;
            last_b_1 = last_b_2;
        }
        if(_S2012)
        {
            _S1795 = true;
        }
        else
        {
            _S1795 = straight_0;
        }
        if(_S1795)
        {
            uint _S2013 = counted(counts_11, 24U);
            counts_10 = _S2013;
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
        bool _S2014 = b_7 >= last_b_1;
        if(_S2014)
        {
            if(nee_3)
            {
                wrong_side_0 = true;
            }
            else
            {
                wrong_side_0 = _S2012;
            }
        }
        else
        {
            wrong_side_0 = false;
        }
        if(_S1623)
        {
            bool _S2015 = !_S1625;
            last_0 = _S2015;
        }
        else
        {
            last_0 = wrong_side_0;
        }
        if(replay_1)
        {
            _S1796 = last_0;
        }
        else
        {
            _S1796 = false;
        }
        if(_S1796)
        {
            return _S1337;
        }
        if(_S1635)
        {
            if(collides_0)
            {
                float3  _S2016 = pathColor(throughput_10 * emission_1, spectral_weight_2, wavelength_16);
                Reservoir candidate_7 = chain_2;
                uint _S2017 = extractBits_0((&chain_2)->path, 10U, 2U);
                bool _S2018 = _S2017 == 1U;
                if(_S2018)
                {
                    float3  _S2019 = safeDivide(_S2016, chain_throughput_2);
                    (&candidate_7)->radiance = _S2019;
                }
                Reservoir _S2020 = withEnd(candidate_7, 2U, b_7, _S2016, counts_10);
                offer(sel_2, _S2020, _S2016 * make_float3 (scale_3) / make_float3 (density_16));
            }
            if(collides_0)
            {
                _S1797 = true;
            }
            else
            {
                _S1797 = scatter_2;
            }
            if(_S1797)
            {
                float _S2021 = survivalProbability(abs_0(throughput_10), density_16);
                density_17 = _S2021;
            }
            else
            {
                density_17 = 1.0f;
            }
            if(last_0)
            {
                _S1798 = true;
            }
            else
            {
                bool _S2022 = density_17 < 1.0f;
                if(_S2022)
                {
                    uint _S2023 = noiseAddress(first_r_0->seed, b_7);
                    Random _S2024 = draw(_S2023, 8U);
                    _S1798 = density_17 < (_S2024.value);
                }
                else
                {
                    _S1798 = false;
                }
            }
            if(_S1798)
            {
                break;
            }
            float _S2025 = density_16 * density_17;
            density_17 = _S2025;
        }
        else
        {
            density_17 = density_16;
        }
        uint _S2026 = layer_2 ^ 1U;
        uint _S2027 = _slang_select(passes_2, _S2026,0U);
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
            uint _S2028 = b_9 + 1U;
            b_7 = _S2028;
            layer_2 = _S2027;
            passed_1 = passes_2;
            passes_1 = false;
            raster_1 = _S1539;
            continue;
        }
        if(straight_0)
        {
            _S1797 = true;
        }
        else
        {
            _S1797 = _S1609;
        }
        if(_S1797)
        {
            _S1798 = true;
        }
        else
        {
            _S1798 = collides_0;
        }
        bool _S2029 = !_S1798;
        if(_S2029)
        {
            hit_2 = _S1681;
        }
        FKRay _S2030 = ray_4;
        float _S2031 = distance_3(reconnection_1, (&ray_4)->origin) * 1.0010000467300415f;
        if(replay_1)
        {
            _S1799 = _S1664;
        }
        else
        {
            _S1799 = false;
        }
        if(_S1799)
        {
            _S1800 = _S1341 == 1U;
        }
        else
        {
            _S1800 = false;
        }
        float _S2032 = _slang_select(_S1800, _S2031,4.294967296e+09f);
        FKHit _S2033 = (fcptTraverseInstanceBVH((_S2030), (_S1549), (_S2032), (!_S1609), (hit_2), (viewed_2)));
        hit_2 = _S2033;
        if(replay_1)
        {
            _S1801 = _S1664;
        }
        else
        {
            _S1801 = false;
        }
        if(_S1801)
        {
            _S1802 = _S1341 == 1U;
        }
        else
        {
            _S1802 = false;
        }
        if(_S1802)
        {
            _S1803 = ((&hit_2)->instance_index) == (_S1349.instance_index);
        }
        else
        {
            _S1803 = false;
        }
        if(_S1803)
        {
            _S1804 = ((&hit_2)->triangle_index) == (_S1349.triangle_index);
        }
        else
        {
            _S1804 = false;
        }
        if(_S1804)
        {
            (&hit_2)->uv = _S1349.uv;
            float _S2034 = distance_3(reconnection_1, (&ray_4)->origin);
            (&hit_2)->distance = _S2034;
        }
        if(replay_1)
        {
            _S1805 = _S1664;
        }
        else
        {
            _S1805 = false;
        }
        if(_S1805)
        {
            _S1806 = _S1341 == 3U;
        }
        else
        {
            _S1806 = false;
        }
        if(_S1806)
        {
            _S1807 = ((&hit_2)->instance_index) != 4294967295U;
        }
        else
        {
            _S1807 = false;
        }
        if(_S1807)
        {
            return _S1337;
        }
        Reservoir _S2035 = chain_2;
        uint _S2036 = filling_3;
        for(;;)
        {
            bool _S2037 = (fcptVaryingUsed());
            if(_S2037)
            {
                _S1808 = _S2036 != 4294967295U;
            }
            else
            {
                _S1808 = false;
            }
            if(_S1808)
            {
                float _S2038 = (fcptMajorant((_S2036)));
                bool _S2039 = _S2038 > 0.0f;
                collides_1 = _S2039;
            }
            else
            {
                bool _S2040 = any_0(scatter_in_1 > make_float3 (0.0f));
                collides_1 = _S2040;
            }
            if(replay_1)
            {
                _S1809 = _S1664;
            }
            else
            {
                _S1809 = false;
            }
            if(_S1809)
            {
                _S1810 = _S1341 == 1U;
            }
            else
            {
                _S1810 = false;
            }
            if(_S1810)
            {
                _S1811 = collides_1;
            }
            else
            {
                _S1811 = false;
            }
            if(_S1811)
            {
                ended_0 = _S1337;
                diffused_2 = diffused_3;
                min_pdf_3 = min_pdf_5;
                counts_8 = counts_10;
                sky_pdf_2 = sky_pdf_4;
                spread_1 = spread_4;
                width_3 = width_5;
                density_12 = density_17;
                throughput_9 = throughput_10;
                b_9 = b_7;
                _S1812 = true;
                break;
            }
            bool _S2041 = (&prev_2)->rough;
            if(_S2041)
            {
                _S1812 = !collides_1;
            }
            else
            {
                _S1812 = false;
            }
            (&prev_2)->rough = _S1812;
            uint _S2042 = first_r_0->seed;
            uint _S2043 = b_7 + 320U;
            bool _S2044 = b_7 == 4294967295U;
            uint _S2045 = _slang_select(_S2044, 384U,_S2043);
            uint _S2046 = stream(_S2042, _S2045);
            uint tracking_1 = _S2046;
            weight_3 = _S1544;
            glowed_1 = _S1336;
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
                    _S1406 = int(2);
                    break;
                }
                float _S2047 = (&hit_2)->distance;
                if(_S1808)
                {
                    float3  _S2048 = (&ray_4)->origin;
                    float3  _S2049 = (&ray_4)->unit_direction;
                    float _S2050 = (&hit_2)->distance;
                    bool _S2051 = b_9 == 4294967295U;
                    uint _S2052 = _slang_select(_S2051, 0U,b_9);
                    uint _S2053 = (&prev_2)->lobe;
                    uint _S2054 = _slang_select(_S2051, 3U,_S2053);
                    float _S2055 = (fcptTrackMedium((_S2036), (_S2048), (_S2049), (_S2050), (&tracking_1), (&weight_3), (&glowed_1), (&scatter_in_1), (&extinction_in_1), (&g_in_1), (_S2052), (_S2054), (_S2051)));
                    spread_2 = _S2055;
                }
                else
                {
                    if(collides_1)
                    {
                        uint _S2056 = noiseAddress(_S2042, b_9);
                        Random _S2057 = draw(_S2056, 10U);
                        float _S2058 = 3.0f * _S2057.value;
                        uint _S2059 = (U32_min((uint(_S2058)), (2U)));
                        float _S2060 = - (F32_log((1.0f - (_S2058 - float(_S2059))))) / *_slang_vector_get_element_ptr(&scatter_in_1, _S2059);
                        spread_2 = _S2060;
                    }
                    else
                    {
                        spread_2 = _S2047;
                    }
                }
                bool _S2061 = !(spread_2 < ((&hit_2)->distance));
                if(_S2061)
                {
                    _S1406 = int(2);
                    break;
                }
                fcptScattered((scatter_in_1), (extinction_in_1));
                if(_S1808)
                {
                    _S1813 = _S1635;
                }
                else
                {
                    _S1813 = false;
                }
                if(_S1813)
                {
                    _S1814 = (b_9 + 1U) <= last_b_1;
                }
                else
                {
                    _S1814 = false;
                }
                if(_S1814)
                {
                    float3  _S2062 = pathColor(throughput_11 * glowed_1, spectral_weight_2, wavelength_16);
                    float3  _S2063 = _S2062 / make_float3 (density_12);
                    float3  _S2064 = sel_2->glow + _S2063;
                    sel_2->glow = _S2064;
                }
                else
                {
                }
                glowed_1 = _S1336;
                uint b_10 = b_9 + 1U;
                bool _S2065 = b_10 > last_b_1;
                if(_S2065)
                {
                    _S1815 = true;
                }
                else
                {
                    bool _S2066 = withinLimits(counts_8, limits_2);
                    _S1815 = !_S2066;
                }
                if(_S1815)
                {
                    _S1406 = int(1);
                    ended_0 = _S1337;
                    spread_2 = spread_1;
                    width_4 = width_3;
                    throughput_9 = throughput_11;
                    b_6 = b_10;
                    break;
                }
                float3  _S2067 = (&ray_4)->origin + make_float3 (spread_2) * (&ray_4)->unit_direction;
                (&ray_4)->origin = _S2067;
                bool _S2068 = !_S1808;
                if(_S2068)
                {
                    float3  _S2069 = flightWeight_0(scatter_in_1, extinction_in_1, spread_2, true);
                    float3  _S2070 = throughput_11 * _S2069;
                    throughput_9 = _S2070;
                }
                else
                {
                    if(_S1658)
                    {
                        float _S2071 = upsample(weight_3, wavelength_16);
                        float3  _S2072 = throughput_11 * make_float3 (_S2071);
                        throughput_9 = _S2072;
                    }
                    else
                    {
                        float3  _S2073 = throughput_11 * weight_3;
                        throughput_9 = _S2073;
                    }
                }
                uint _S2074 = stream(_S2042, b_10 + 320U);
                tracking_1 = _S2074;
                weight_3 = _S1544;
                float width_9 = width_3 + spread_1 * spread_2;
                float _S2075 = spread_1 + 3.14159274101257324f;
                if(_S1635)
                {
                    _S1816 = true;
                }
                else
                {
                    bool _S2076 = b_10 == _S1348;
                    if(_S2076)
                    {
                        _S1816 = _S2068;
                    }
                    else
                    {
                        _S1816 = false;
                    }
                }
                if(_S1816)
                {
                    float3  _S2077 = (&ray_4)->origin;
                    float3  _S2078 = (&ray_4)->unit_direction;
                    float3  _S2079 = (&ray_4)->unit_direction;
                    uint _S2080 = noiseAddress(_S2042, b_10);
                    float3  _S2081 = extinction_in_1;
                    float3  _S2082 = extinction_in_1;
                    uint2  _S2083 = make_uint2 (_S2036);
                    float3  _S2084 = (&ray_4)->unit_direction;
                    uint _S2085 = arrivalLobe_0(b_10, (&prev_2)->lobe);
                    FKHit _S2086 = _S1681;
                    ShadowContext _S2087 = ShadowContext_x24init_0(_S2081, _S2082, _S2083, _S2084, b_10, _S2085, false, spread_2, width_9, &_S2086, false);
                    ShadowContext _S2088 = _S2087;
                    TreeSample _S2089 = sampleLightTree_0(_S2077, _S2078, _S2079, 0.0f, true, _S2080, &_S2088);
                    float _S2090 = phaseHG_0(g_in_1, dot_0((&ray_4)->unit_direction, _S2089.dir));
                    bool _S2091 = b_10 < last_b_1;
                    if(_S2091)
                    {
                        _S1817 = (_S2089.density) > 0.0f;
                    }
                    else
                    {
                        _S1817 = false;
                    }
                    float _S2092 = _slang_select(_S1817, _S2090,0.0f);
                    float3  _S2093 = throughput_9 * _S2089.radiance;
                    float _S2094 = powerHeuristic(_S2089.density, _S2092);
                    float3  _S2095 = pathColor(_S2093 * make_float3 (_S2090 * _S2094), spectral_weight_2, wavelength_16);
                    f_15 = _S2095;
                }
                else
                {
                    f_15 = _S1336;
                }
                if(replay_1)
                {
                    _S1817 = b_10 == _S1348;
                }
                else
                {
                    _S1817 = false;
                }
                if(_S1817)
                {
                    bool _S2096 = _S1341 == 2U;
                    if(_S2096)
                    {
                        float _S2097 = resamplingTarget(f_15);
                        _S1818 = _S2097 > 0.0f;
                    }
                    else
                    {
                        _S1818 = false;
                    }
                    if(_S1818)
                    {
                        Shift _S2098 = Shift_x24init_0(f_15, 1.0f);
                        _S1406 = int(1);
                        ended_0 = _S2098;
                        spread_2 = _S2075;
                        width_4 = width_9;
                        b_6 = b_10;
                        break;
                    }
                    _S1406 = int(1);
                    ended_0 = _S1337;
                    spread_2 = _S2075;
                    width_4 = width_9;
                    b_6 = b_10;
                    break;
                }
                if(replay_1)
                {
                    _S1818 = b_10 >= last_b_1;
                }
                else
                {
                    _S1818 = false;
                }
                if(_S1818)
                {
                    _S1406 = int(1);
                    ended_0 = _S1337;
                    spread_2 = _S2075;
                    width_4 = width_9;
                    b_6 = b_10;
                    break;
                }
                if(_S1635)
                {
                    Reservoir candidate_8 = _S2035;
                    uint _S2099 = extractBits_0(_S2035.path, 24U, 8U);
                    uint _S2100 = insertBits_0(0U, _S2099, 24U, 8U);
                    uint _S2101 = extractBits_0(_S2035.path, 10U, 2U);
                    bool _S2102 = _S2101 == 1U;
                    if(_S2102)
                    {
                        float3  _S2103 = safeDivide(f_15, chain_throughput_2);
                        (&candidate_8)->radiance = _S2103;
                        bool _S2104 = blurs(_S1384, min_pdf_3);
                        uint _S2105 = suffixBounces(counts_8, _S2035.bounces, false, _S2104);
                        (&candidate_8)->bounces = _S2105;
                    }
                    else
                    {
                        uint _S2106 = insertBits_0(_S2100, b_10 + 1U, 5U, 5U);
                        uint _S2107 = insertBits_0(_S2106, 2U, 10U, 2U);
                        (&candidate_8)->path = _S2107;
                    }
                    Reservoir _S2108 = withEnd(candidate_8, 0U, b_10, f_15, counts_8);
                    offer(sel_2, _S2108, f_15 * make_float3 (scale_3) / make_float3 (density_12));
                    float _S2109 = survivalProbability(abs_0(throughput_9), density_12);
                    bool _S2110 = b_10 >= last_b_1;
                    if(_S2110)
                    {
                        _S1819 = true;
                    }
                    else
                    {
                        bool _S2111 = _S2109 < 1.0f;
                        if(_S2111)
                        {
                            uint _S2112 = noiseAddress(_S2042, b_10);
                            Random _S2113 = draw(_S2112, 8U);
                            _S1819 = _S2109 < (_S2113.value);
                        }
                        else
                        {
                            _S1819 = false;
                        }
                    }
                    if(_S1819)
                    {
                        _S1406 = int(1);
                        ended_0 = _S1337;
                        spread_2 = _S2075;
                        width_4 = width_9;
                        b_6 = b_10;
                        break;
                    }
                    float _S2114 = density_12 * _S2109;
                    density_12 = _S2114;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S2115 = noiseAddress(_S2042, b_10);
                float3  _S2116 = samplePhase_0(g_in_1, (&ray_4)->unit_direction, _S2115, &phase_pdf_1);
                (&ray_4)->unit_direction = _S2116;
                uint _S2117 = taken(counts_8, 18U);
                float _S2118 = (F32_min((min_pdf_3), (phase_pdf_1)));
                NEEVertex _S2119 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_4)->origin, _S1336, (&ray_4)->origin);
                nee_vertex_2 = _S2119;
                Vertex _S2120 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_6);
                prev_2 = _S2120;
                float _S2121 = (&prev_2)->pdf;
                FKRay _S2122 = ray_4;
                FKHit _S2123 = (fcptTraverseInstanceBVH((_S2122), (true), (4.294967296e+09f), (false), (_S1681), (false)));
                hit_2 = _S2123;
                b_9 = b_10;
                throughput_11 = throughput_9;
                counts_8 = _S2117;
                spread_1 = _S2075;
                width_3 = width_9;
                min_pdf_3 = _S2118;
                diffused_2 = false;
                sky_pdf_2 = _S2121;
            }
            if(_S1406 != int(2))
            {
                spread_1 = spread_2;
                width_3 = width_4;
                b_9 = b_6;
                _S1812 = true;
                break;
            }
            ended_0 = _S1337;
            throughput_9 = throughput_11;
            _S1812 = false;
            break;
        }
        if(_S1812)
        {
            return ended_0;
        }
        if(viewed_2)
        {
            _S1813 = b_9 == b_7;
        }
        else
        {
            _S1813 = false;
        }
        bool _S2124 = ((&hit_2)->instance_index) == 4294967295U;
        if(_S2124)
        {
            bool _S2125 = b_9 > last_b_1;
            if(_S2125)
            {
                is_inside_6 = !straight_0;
            }
            else
            {
                is_inside_6 = false;
            }
            if(is_inside_6)
            {
                return _S1337;
            }
            bool _S2126 = blurs(_S1384, min_pdf_3);
            Reservoir _S2127 = chain_2;
            FKRay _S2128 = ray_4;
            Vertex _S2129 = prev_2;
            NEEVertex _S2130 = nee_vertex_2;
            Shift _S2131 = escape_0(first_r_0, replay_1, _S1348, _S1341, _S1339, _S1342, scale_3, strata_2, &_S2127, chain_throughput_2, b_9, &_S2128, throughput_9, density_12, &_S2129, &_S2130, sky_pdf_2, spectral_weight_2, wavelength_16, counts_8, _S2126, sel_2);
            return _S2131;
        }
        FKHit _S2132 = hit_2;
        uint _S2133 = filling_3;
        float3  _S2134 = scatter_in_1;
        float3  _S2135 = extinction_in_1;
        float3  _S2136 = weight_3;
        float3  _S2137 = glowed_1;
        bool _S2138 = b_9 >= last_b_1;
        float3  _S2139 = _slang_select(_S2138, _S1336,_S2137);
        float3  _S2140 = (&ray_4)->origin + make_float3 (_S2132.distance) * (&ray_4)->unit_direction;
        (&ray_4)->origin = _S2140;
        bool _S2141 = (fcptVaryingUsed());
        if(_S2141)
        {
            _S1814 = _S2133 != 4294967295U;
        }
        else
        {
            _S1814 = false;
        }
        if(_S1814)
        {
            if(_S1635)
            {
                float3  _S2142 = pathColor(throughput_9 * _S2139, spectral_weight_2, wavelength_16);
                float3  _S2143 = _S2142 / make_float3 (density_12);
                float3  _S2144 = sel_2->glow + _S2143;
                sel_2->glow = _S2144;
            }
            else
            {
            }
            float3  _S2145 = throughput_9 * _S2136;
            throughput_11 = _S2145;
        }
        else
        {
            bool _S2146 = any_0(_S2135 > _S1336);
            if(_S2146)
            {
                float3  _S2147 = flightWeight_0(_S2134, _S2135, _S2132.distance, false);
                float3  _S2148 = throughput_9 * _S2147;
                throughput_11 = _S2148;
            }
            else
            {
                throughput_11 = throughput_9;
            }
        }
        float width_10 = width_3 + spread_1 * _S2132.distance;
        viewed_1 = _S1813;
        spread_3 = spread_1;
        width_5 = width_10;
        throughput_5 = throughput_11;
        density_13 = density_12;
        sky_pdf_3 = sky_pdf_2;
        counts_9 = counts_8;
        min_pdf_4 = min_pdf_3;
        diffused_1 = diffused_2;
        uint _S2028 = b_9 + 1U;
        b_7 = _S2028;
        layer_2 = _S2027;
        passed_1 = passes_2;
        passes_1 = false;
        raster_1 = _S1539;
    }
    return _S1337;
}

static __device__ bool seedDomain_0(int2  p_7, uint seed_2, Domain * dom_0)
{
    bool _S2149 = (fcptStoredDomainInitial((p_7), (seed_2), (dom_0)));
    return _S2149;
}

static __device__ Domain Domain_x24init_0(float3  x0_0, float3  x1_0, FKHit * hit_3, float width_11, float spread_5, float2  raster_2)
{
    Domain _S2150;
    (&_S2150)->x0 = x0_0;
    (&_S2150)->x1 = x1_0;
    (&_S2150)->hit = *hit_3;
    (&_S2150)->width = width_11;
    (&_S2150)->spread = spread_5;
    (&_S2150)->raster = raster_2;
    return _S2150;
}

static __device__ WaveState_0 noWave_0()
{
    WaveState_0 w_20;
    (&w_20)->stop_1 = 4294967295U;
    (&w_20)->resume_0 = false;
    (&w_20)->suspended_0 = false;
    return w_20;
}

struct WaveSelect_0
{
    Reservoir sel_r_0;
    float sel_w_sum_0;
    uint sel_random_state_0;
    FKHit dom_hit_0;
    FKHit path_hit_0;
};

__device__ uint noiseOrigin(uint2  p_8, uint k_16)
{
    uint _S2151 = ((p_8.x) >> 11U) | (((p_8.y) >> 11U) << 4U);
    uint _S2152 = 8192U + (k_16 >> 10U) + (_S2151 << 20U);
    uint _S2153 = (fkBlueNoiseSize());
    uint2  _S2154 = noiseOffset(_S2152, _S2153);
    uint2  _S2155 = (p_8 + _S2154) & make_uint2 (2047U);
    return ((_S2155.x) | ((_S2155.y) << 11U)) | ((k_16 & 1023U) << 22U);
}

__device__ uint wavelengthStratum(uint pixel_0, uint n_15)
{
    uint _S2156 = stream(pixel_0, 512U);
    return (_S2156 + n_15 * 2654435769U) >> 25U;
}

__device__ Reservoir finalize(Selection sel_3, float c_2)
{
    Reservoir r_3 = sel_3.r;
    float _S2157 = resamplingTarget((&r_3)->f);
    float _S2158 = sel_3.w_sum / _S2157;
    bool _S2159 = _S2157 > 0.0f;
    float _S2160 = _slang_select(_S2159, _S2158,0.0f);
    (&r_3)->w = _S2160;
    (&r_3)->c = c_2;
    return r_3;
}

static __device__ void wave_1(uint path_0, bool resume_1, uint stop_2)
{
    uint2  _S2161 = (fcptRenderSize());
    uint _S2162 = _S2161.x;
    uint _S2163 = path_0 % _S2162;
    int _S2164 = int(_S2163);
    uint _S2165 = path_0 / _S2162;
    int2  _S2166 = make_int2 (_S2164, int(_S2165));
    uint _S2167 = (fcptSamples());
    float _S2168 = 1.0f / float(_S2167);
    Selection _S2169 = (Selection{});
    Selection sel_4 = _S2169;
    bool _S2170 = (fcptRestirUsed());
    bool _S2171 = !_S2170;
    (&sel_4)->sums = _S2171;
    float _S2172 = (fcptClampDirect());
    float _S2173 = (fcptClampIndirect());
    float2  _S2174 = make_float2 (_S2172, _S2173);
    uint _S2175 = (fcptSamples());
    float2  _S2176 = _S2174 / make_float2 (float(_S2175));
    (&sel_4)->clamps = _S2176;
    Reservoir _S2177 = (Reservoir{});
    Reservoir r_4 = _S2177;
    float3  _S2178 = make_float3 (0.0f);
    float2  _S2179 = make_float2 (0.0f);
    FKHit _S2180 = Hit_x24init_0(_S2179, 0U, 0U, 0U, 0.0f);
    Domain _S2181 = Domain_x24init_0(_S2178, _S2178, &_S2180, 0.0f, 0.0f, _S2179);
    Domain dom_1 = _S2181;
    WaveState_0 _S2182 = noWave_0();
    WaveState_0 wave_2 = _S2182;
    WaveSelect_0 kept_0;
    if(resume_1)
    {
        fcptWaveLoad((path_0), (&wave_2));
        (&sel_4)->color = (&wave_2)->color_5;
        (&sel_4)->glow = (&wave_2)->glow_0;
        (&r_4)->seed = (&wave_2)->seed_1;
        (&r_4)->path = (&wave_2)->rpath_0;
        bool _S2183 = !(&sel_4)->sums;
        if(_S2183)
        {
            fcptWaveSelectLoad((path_0), (&kept_0));
            (&sel_4)->r = (&kept_0)->sel_r_0;
            (&sel_4)->w_sum = (&kept_0)->sel_w_sum_0;
            (&sel_4)->random_state = (&kept_0)->sel_random_state_0;
        }
    }
    else
    {
        bool _S2184 = (fcptCurrentDomain((_S2166), (&dom_1)));
        bool _S2185 = !_S2184;
        if(_S2185)
        {
            bool _S2186 = !(&sel_4)->sums;
            if(_S2186)
            {
                Reservoir _S2187 = (Reservoir{});
                fcptStoreReservoirInitial((_S2166), (_S2187), ((&dom_1)->hit));
            }
            fcptWaveSave((path_0), (wave_2), (4294967295U));
            return;
        }
        uint _S2188 = (fcptFrame());
        uint _S2189 = hash(_S2188);
        uint _S2190 = stream(_S2189, path_0);
        uint _S2191 = stream(_S2190, 193U);
        (&sel_4)->random_state = _S2191;
        uint _S2192 = stream(_S2190, 0U);
        (&(&sel_4)->r)->seed = _S2192;
        (&kept_0)->dom_hit_0 = (&dom_1)->hit;
        uint _S2193 = (fcptFrame());
        uint _S2194 = (fcptSamples());
        uint _S2195 = _S2193 * _S2194;
        uint2  _S2196 = make_uint2 ((uint)_S2166.x, (uint)_S2166.y);
        uint _S2197 = noiseOrigin(_S2196, _S2195);
        (&r_4)->seed = _S2197;
        uint _S2198 = insertBits_0(0U, 1U, 24U, 1U);
        uint _S2199 = wavelengthStratum(path_0, _S2195);
        uint _S2200 = insertBits_0(_S2198, _S2199, 25U, 7U);
        (&r_4)->path = _S2200;
        bool _S2201 = seedDomain_0(_S2166, (&r_4)->seed, &dom_1);
        bool _S2202 = !_S2201;
        if(_S2202)
        {
            float3  _S2203 = (fcptMissed((_S2166), (dom_1), (_S2168)));
            fcptAddColor((_S2166), (make_float4 (_S2203.x, _S2203.y, _S2203.z, 1.0f)));
            bool _S2204 = !(&sel_4)->sums;
            if(_S2204)
            {
                Reservoir _S2205 = finalize(sel_4, 1.0f);
                fcptStoreReservoirInitial((_S2166), (_S2205), ((&kept_0)->dom_hit_0));
            }
            fcptWaveSave((path_0), (wave_2), (4294967295U));
            return;
        }
        (&kept_0)->path_hit_0 = (&dom_1)->hit;
    }
    uint _S2206 = _slang_select(resume_1, (U32_max((stop_2), ((&wave_2)->b_4 + 1U))),stop_2);
    (&wave_2)->stop_1 = _S2206;
    (&wave_2)->resume_0 = resume_1;
    (&wave_2)->suspended_0 = false;
    Domain _S2207 = dom_1;
    Reservoir _S2208 = r_4;
    Shift _S2209 = walkPaths_0(&_S2207, &_S2208, false, _S2168, &sel_4, &wave_2);
    bool _S2210 = (&wave_2)->suspended_0;
    if(_S2210)
    {
        (&wave_2)->color_5 = (&sel_4)->color;
        (&wave_2)->glow_0 = (&sel_4)->glow;
        (&wave_2)->seed_1 = (&r_4)->seed;
        (&wave_2)->rpath_0 = (&r_4)->path;
        bool _S2211 = !(&sel_4)->sums;
        if(_S2211)
        {
            (&kept_0)->sel_r_0 = (&sel_4)->r;
            (&kept_0)->sel_w_sum_0 = (&sel_4)->w_sum;
            (&kept_0)->sel_random_state_0 = (&sel_4)->random_state;
            fcptWaveSelectSave((path_0), (kept_0));
        }
        uint _S2212 = (fcptWaveKey(((&wave_2)->hit_1)));
        fcptWaveSave((path_0), (wave_2), (_S2212));
        return;
    }
    uint _S2213 = (fcptSamples());
    float3  _S2214 = (&sel_4)->glow / make_float3 (float(_S2213));
    float3  _S2215 = _S2214 + (&sel_4)->color;
    bool _S2216 = (&sel_4)->sums;
    float3  _S2217 = _slang_select(_S2216, _S2215,_S2214);
    fcptAddColor((_S2166), (make_float4 (_S2217.x, _S2217.y, _S2217.z, 1.0f)));
    bool _S2218 = !(&sel_4)->sums;
    if(_S2218)
    {
        FKHit _S2219 = (&kept_0)->dom_hit_0;
        bool _S2220 = ((&(&sel_4)->r)->seed) == ((&r_4)->seed);
        FKHit hit_4;
        if(_S2220)
        {
            FKHit _S2221 = (&kept_0)->path_hit_0;
            hit_4 = _S2221;
        }
        else
        {
            hit_4 = _S2219;
        }
        Reservoir _S2222 = finalize(sel_4, 1.0f);
        fcptStoreReservoirInitial((_S2166), (_S2222), (hit_4));
    }
    fcptWaveSave((path_0), (wave_2), (4294967295U));
    return;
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
    Random _S2223 = pcg(state_4);
    Random _S2224 = pcg(_S2223.state);
    float _S2225 = 6.28318548202514648f * _S2223.value;
    float _S2226 = (F32_sqrt((-2.0f * clamp_0((F32_log((_S2224.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S2224.state, _S2226 * (F32_cos((_S2225))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_5, float3  value_2)
{
    RandomSphere _S2227;
    (&_S2227)->state = state_5;
    (&_S2227)->value = value_2;
    return _S2227;
}

__device__ RandomSphere random_sphere(uint state_6)
{
    Random _S2228 = normal_distribution(state_6);
    Random _S2229 = normal_distribution(_S2228.state);
    Random _S2230 = normal_distribution(_S2229.state);
    float3  _S2231 = make_float3 (_S2228.value, _S2229.value, _S2230.value);
    float3  _S2232 = ((((_S2231)) * make_float3(rnorm3df(((_S2231)).x, ((_S2231)).y, ((_S2231)).z))));
    return RandomSphere_x24init_0(_S2230.state, _S2232);
}

__device__ float3  worldToTangent(float3  v_12, float3  n_16)
{
    float3  a_8 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S2233 = (F32_abs((dot_0(n_16, a_8)))) > 0.9999847412109375f;
    float3  a_9;
    if(_S2233)
    {
        float3  _S2234 = make_float3 (1.0f, 0.0f, 0.0f);
        a_9 = _S2234;
    }
    else
    {
        a_9 = a_8;
    }
    float3  _S2235 = cross_0(n_16, a_9);
    float3  _S2236 = ((((_S2235)) * make_float3(rnorm3df(((_S2235)).x, ((_S2235)).y, ((_S2235)).z))));
    float3  _S2237 = cross_0(n_16, _S2236);
    return make_float3 (dot_0(v_12, _S2236), dot_0(v_12, n_16), dot_0(v_12, _S2237));
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_17)
{
    float3  t_4;
    float3  _S2238 = p1_0 - p0_0;
    float3  _S2239 = p2_0 - p0_0;
    float2  _S2240 = uv1_0 - uv0_0;
    float2  _S2241 = uv2_0 - uv0_0;
    float _S2242 = _S2240.x;
    float _S2243 = _S2241.y;
    float _S2244 = _S2240.y;
    float _S2245 = _S2241.x;
    float _S2246 = _S2242 * _S2243 - _S2244 * _S2245;
    float _S2247 = 1.0f / _S2246;
    float3  t_5 = (_S2238 * make_float3 (_S2243) - _S2239 * make_float3 (_S2244)) * make_float3 (_S2247);
    float3  _S2248 = (_S2239 * make_float3 (_S2242) - _S2238 * make_float3 (_S2245)) * make_float3 (_S2247);
    for(;;)
    {
        float3  _S2249 = t_5 - n_17 * make_float3 (dot_0(n_17, t_5));
        bool _S2250 = (dot_0(_S2249, _S2249)) > 0.0f;
        if(_S2250)
        {
            float3  _S2251 = ((((_S2249)) * make_float3(rnorm3df(((_S2249)).x, ((_S2249)).y, ((_S2249)).z))));
            t_4 = _S2251;
            break;
        }
        float3  _S2252 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_17);
        float3  _S2253 = ((((_S2252)) * make_float3(rnorm3df(((_S2252)).x, ((_S2252)).y, ((_S2252)).z))));
        t_4 = _S2253;
        break;
    }
    bool _S2254 = (dot_0(cross_0(n_17, t_4), _S2248)) > 0.0f;
    if(_S2254)
    {
        float3  _S2255 = negate_0(t_4);
        t_4 = _S2255;
    }
    float3  _S2256 = cross_0(n_17, t_4);
    return makeMatrix<float, 3, 3> (t_4, _S2256, n_17);
}

__device__ float3  tangentToWorldNormalMap(float3  v_13, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_13, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_5, float3  uvw_0, float3  position_0)
{
    float3  _S2257 = t1_0 - t0_0;
    float3  _S2258 = t2_2 - t0_0;
    float3  _S2259 = t2_2 - t1_0;
    float _S2260 = (F32_min((length_0(_S2257)), ((F32_min((length_0(_S2258)), (length_0(_S2259)))))));
    float3  _S2261 = make_float3 (distance_3(position_0, t0_0), distance_3(position_0, t1_0), distance_3(position_0, t2_2));
    float3  _S2262 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S2263 = dot_0(geometry_n_5, _S2262);
    float3  _S2264 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S2265 = dot_0(geometry_n_5, _S2264);
    float3  _S2266 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S2267 = acos_0(min_1(abs_0(make_float3 (_S2263, _S2265, dot_0(geometry_n_5, _S2266))), make_float3 (1.0f)));
    float3  _S2268 = clamp_1(tan_0(_S2267), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_0(dot_0(_S2261 * _S2268, uvw_0), 0.0f, _S2260 * 0.125f);
}

__device__ bool passesLight(float transmission_2, float3  translucent_1)
{
    bool _S2269 = transmission_2 > 0.0f;
    bool _S2270;
    if(_S2269)
    {
        _S2270 = true;
    }
    else
    {
        float _S2271 = rgb_to_greyscale(translucent_1);
        _S2270 = _S2271 > 0.0f;
    }
    return _S2270;
}

__device__ Weights normalWeights(float3  in_dir_17, float3  n_18, BSDFMaterial material_34, float eta_i_14, float eta_o_13)
{
    float3  _S2272 = negate_0(in_dir_17);
    float _S2273 = sign_0(dot_0(n_18, _S2272));
    float3  _S2274 = n_18 * make_float3 (_S2273);
    CoatFrame _S2275 = coatFrame(material_34, _S2274);
    float3  _S2276 = make_float3 (0.0f);
    bool _S2277 = (material_34.coat) > 0.0f;
    float3  _S2278 = _slang_select(_S2277, _S2275.normal,_S2276);
    AnisotropicFrame _S2279 = anisotropicFrame(material_34, _S2274);
    SheenProfile _S2280 = sheenProfile(_S2272, _S2274, material_34);
    float3  _S2281 = coatSeries(_S2275, material_34);
    Weights _S2282 = lobeWeights(in_dir_17, _S2272, _S2274, _S2274, _S2278, _S2274, _S2278, _S2279, _S2280, _S2275, _S2281, material_34, eta_i_14, eta_o_13);
    return _S2282;
}

__device__ float stratifiedWavelengthU(uint pixel_1, uint n_19, float u_6)
{
    uint _S2283 = wavelengthStratum(pixel_1, n_19);
    return (float(_S2283) + u_6) / 128.0f;
}

__device__ float3  straightThrough(BSDFMaterial material_35)
{
    return make_float3 (material_35.transmission * (1.0f - material_35.metallic)) * sqrt_0(material_35.albedo);
}

__device__ float hairRow(float3  in_dir_18, float3  t_6, float3  out_dir_5, uint p_9, float w_21, float alpha_9, uint nt_0)
{
    uint _S2284 = p_9 % 4U;
    float _S2285 = w_21 * HAIR_WIDTHS_0[_S2284];
    float _S2286 = (F32_asin((clamp_0(dot_0(out_dir_5, t_6), -1.0f, 1.0f)))) - (F32_asin((clamp_0(dot_0(in_dir_18, t_6), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S2284] * alpha_9;
    return ((F32_asinh((_S2286 / _S2285))) / (F32_asinh((3.14159274101257324f / _S2285))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_19, float3  t_7, float3  out_dir_6, uint np_0)
{
    float3  _S2287 = worldToTangent(out_dir_6, t_7);
    float3  _S2288 = worldToTangent(in_dir_19, t_7);
    return (F32_frac((((F32_atan2((_S2287.z), (_S2287.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S2288.z), (1.17549435082228751e-38f - _S2288.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_20, float3  t_8, uint p_10, float row_0, float column_0, float w_22, float alpha_10, uint nt_1, uint np_1)
{
    float3  _S2289 = worldToTangent(in_dir_20, t_8);
    uint _S2290 = p_10 % 4U;
    float _S2291 = w_22 * HAIR_WIDTHS_0[_S2290];
    float _S2292 = (F32_asin((clamp_0(dot_0(in_dir_20, t_8), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S2290] * alpha_10 + _S2291 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S2291))))));
    float _S2293 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S2289.z), (1.17549435082228751e-38f - _S2289.x)));
    float _S2294 = (F32_cos((_S2292)));
    float3  _S2295 = tangentToWorld(make_float3 (_S2294 * (F32_cos((_S2293))), (F32_sin((_S2292))), _S2294 * (F32_sin((_S2293)))), t_8);
    return _S2295;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_20, BSDFMaterial material_36, float coverage_1)
{
    float3  _S2296 = make_float3 (0.0f);
    bool _S2297 = (material_36.ior) == 1.0f;
    float3  through_4;
    if(_S2297)
    {
        float3  _S2298 = straightThrough(material_36);
        through_4 = _S2298;
    }
    else
    {
        through_4 = _S2296;
    }
    CoatFrame _S2299 = coatFrame(material_36, n_20);
    bool _S2300 = (_S2299.ior) > 0.0f;
    if(_S2300)
    {
        float _S2301 = fresnel((F32_abs((dot_0(_S2299.normal, toward_1)))), 1.0f, _S2299.ior);
        float3  _S2302 = mix_0(make_float3 (1.0f), make_float3 (1.0f - _S2301) * material_36.coat_tint, material_36.coat);
        float3  through_5 = through_4 * _S2302;
        through_4 = through_5;
    }
    return through_4 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ SampleBSDF sampleClosures(float3  in_dir_21, float3  n_21, uint offset_7, uint count_8, float wavelength_18, float eta_i_15, float eta_o_14, uint random_init_1)
{
    ClosurePick_0 _S2303 = closuresPick_0(in_dir_21, n_21, offset_7, count_8, wavelength_18, 0.0f, random_init_1);
    float3  _S2304 = make_float3 (0.0f);
    SampleBSDF _S2305 = SampleBSDF_x24init_0(_S2304, _S2304, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S2305;
    bool _S2306 = !((_S2303.total_4) > 0.0f);
    if(_S2306)
    {
        return sample_1;
    }
    SampleBSDF _S2307 = sampleBSDF(in_dir_21, n_21, _S2303.material_26, eta_i_15, eta_o_14, _S2303.facets_4, random_init_1, make_float2 (0.0f));
    sample_1 = _S2307;
    float3  _S2308 = (&sample_1)->throughput * make_float3 (_S2303.total_4);
    (&sample_1)->throughput = _S2308;
    bool _S2309 = count_8 > 1U;
    bool _S2310;
    if(_S2309)
    {
        _S2310 = ((&sample_1)->pdf) > 0.0f;
    }
    else
    {
        _S2310 = false;
    }
    if(_S2310)
    {
        float density_18;
        float3  _S2311 = closuresBSDF(in_dir_21, (&sample_1)->unit_direction, n_21, offset_7, count_8, wavelength_18, 0.0f, 0U, eta_i_15, eta_o_14, (&sample_1)->refracted, random_init_1, &density_18);
        (&sample_1)->pdf = density_18;
    }
    return sample_1;
}

__device__ void offerShifted(Selection * sel_5, Reservoir r_5, Shift shifted_0, float mis_0)
{
    Reservoir candidate_9 = r_5;
    float3  _S2312 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_9)->f = _S2312;
    float _S2313 = r_5.jac * shifted_0.jac;
    (&candidate_9)->jac = _S2313;
    float2  _S2314 = sel_5->clamps;
    float2  _S2315 = _S2314 * make_float2 (mis_0);
    sel_5->clamps = _S2315;
    offer(sel_5, candidate_9, make_float3 (mis_0) * shifted_0.f * make_float3 (r_5.w));
    sel_5->clamps = _S2314;
    return;
}

__device__ float rayLight(FKLight light_5, float4  a_row_0, float4  b_row_0, FKRay ray_5, float max_len_1)
{
    float3  a_10 = float3 {a_row_0.x, a_row_0.y, a_row_0.z};
    float3  _S2316 = float3 {b_row_0.x, b_row_0.y, b_row_0.z};
    bool _S2317 = !((dot_0(a_10, a_10)) > 0.0f);
    bool _S2318;
    if(_S2317)
    {
        _S2318 = (a_row_0.w) > 0.0f;
    }
    else
    {
        _S2318 = false;
    }
    float3  a_11;
    float3  b_11;
    if(_S2318)
    {
        Matrix<float, 3, 3>  _S2319 = softDisk(light_5.position, light_5.variance, ray_5.origin);
        float3  _S2320 = _S2319.rows[int(1)] - _S2319.rows[int(0)];
        float3  _S2321 = _S2319.rows[int(2)] - _S2319.rows[int(0)];
        a_11 = _S2320;
        b_11 = _S2321;
    }
    else
    {
        a_11 = a_10;
        b_11 = _S2316;
    }
    float _S2322 = dot_0(a_11, a_11);
    bool _S2323 = !(_S2322 > 0.0f);
    if(_S2323)
    {
        FKRay _S2324 = ray_5;
        float _S2325 = raySphere_0(light_5.position, light_5.variance, &_S2324, max_len_1);
        return _S2325;
    }
    float3  _S2326 = cross_0(a_11, b_11);
    float _S2327 = dot_0(ray_5.unit_direction, _S2326);
    bool _S2328 = !(_S2327 > 0.0f);
    if(_S2328)
    {
        return 4.294967296e+09f;
    }
    float _S2329 = dot_0(light_5.position - ray_5.origin, _S2326) / _S2327;
    bool _S2330 = _S2329 > 0.0000152587890625f;
    if(_S2330)
    {
        _S2318 = _S2329 < max_len_1;
    }
    else
    {
        _S2318 = false;
    }
    bool _S2331 = !_S2318;
    if(_S2331)
    {
        return 4.294967296e+09f;
    }
    float3  _S2332 = ray_5.origin + make_float3 (_S2329) * ray_5.unit_direction - light_5.position;
    float _S2333 = dot_0(_S2332, a_11) / _S2322;
    float _S2334 = dot_0(_S2332, b_11) / dot_0(b_11, b_11);
    float2  _S2335 = make_float2 (_S2333, _S2334);
    float _S2336 = (F32_max((_S2333 * _S2333), (_S2334 * _S2334)));
    float _S2337 = dot_1(_S2335, _S2335);
    bool _S2338 = (a_row_0.w) > 0.0f;
    float _S2339 = _slang_select(_S2338, _S2337,_S2336);
    bool _S2340 = _S2339 <= 1.0f;
    float _S2341 = _slang_select(_S2340, _S2329,4.294967296e+09f);
    return _S2341;
}

__device__ float3  skyBSDF(float3  in_dir_22, float3  dir_17, FKSurface surface_12, BSDFMaterial material_37, float2  eta_4, bool is_inside_9, Facets facets_9, float pdf_7)
{
    FKSurface _S2342 = surface_12;
    BSDFMaterial _S2343 = material_37;
    Facets _S2344 = facets_9;
    FixedArray<float3 , 6>  terms_8;
    FixedArray<float, 6>  pdfs_10;
    float3  _S2345 = skyLobes_0(in_dir_22, dir_17, &_S2342, &_S2343, eta_4, is_inside_9, &_S2344, pdf_7, 0U, true, &terms_8, &pdfs_10);
    return _S2345;
}

__device__ void wave_hook(uint path_1, bool resume_2, uint stop_3)
{
    wave_1(path_1, resume_2, stop_3);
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
        uint _S2346 = size_1 - 1U;
        uint _S2347 = (x_23 + size_1 / 2U) & _S2346;
        bool _S2348 = i_30 < 2U;
        uint _S2349 = _slang_select(_S2348, x_23,_S2347);
        uint l_5 = _S2349;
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
            uint _S2350 = hash(((r_6 ^ (t_9 << 16U)) ^ (k_17 << 28U)) ^ ((i_30 & 1U) << 31U));
            uint _S2351 = l_5 ^ (_S2350 & _S2346);
            uint k_18 = k_17 + 1U;
            l_5 = r_6;
            r_6 = _S2351;
            k_17 = k_18;
        }
        uint _S2352 = l_5 + r_6 * size_1;
        uint _S2353 = size_1 * size_1;
        bool _S2354 = _S2353 >= 65536U;
        if(_S2354)
        {
            uint _S2355 = _S2352 / (_S2353 / 65536U);
            ranks_0[i_30] = _S2355;
        }
        else
        {
            uint _S2356 = 65536U / _S2353;
            uint _S2357 = _S2352 * _S2356;
            ranks_0[i_30] = _S2357;
        }
        uint i_31 = i_30 + 1U;
        i_30 = i_31;
    }
    bool _S2358 = (ranks_0[int(0)]) == 65535U;
    bool _S2359;
    if(_S2358)
    {
        _S2359 = (ranks_0[int(1)]) == 65535U;
    }
    else
    {
        _S2359 = false;
    }
    bool _S2360 = (ranks_0[int(2)]) == 65535U;
    bool _S2361;
    if(_S2360)
    {
        _S2361 = (ranks_0[int(3)]) == 65535U;
    }
    else
    {
        _S2361 = false;
    }
    if(_S2359)
    {
        _S2359 = (ranks_0[int(3)]) != 65535U;
    }
    else
    {
        _S2359 = false;
    }
    if(_S2359)
    {
        _S2359 = true;
    }
    else
    {
        if(_S2361)
        {
            _S2359 = (ranks_0[int(1)]) != 65535U;
        }
        else
        {
            _S2359 = false;
        }
    }
    uint _S2362 = ranks_0[int(0)];
    uint _S2363 = ranks_0[int(1)];
    uint _S2364 = ranks_0[int(3)];
    uint _S2365 = _slang_select(_S2359, _S2364,_S2363);
    return _S2362 | (_S2365 << 16U);
}

__device__ uint3  noiseBlock(uint sweep_0, uint colour_0, uint block_0, uint size_2)
{
    uint _S2366 = hash(sweep_0 * 7919U + 1U);
    uint _S2367 = size_2 / 16U;
    uint _S2368 = block_0 % _S2367;
    uint _S2369 = block_0 / _S2367;
    uint _S2370 = _S2369 % _S2367;
    uint _S2371 = block_0 / (_S2367 * _S2367);
    uint3  _S2372 = make_uint3 (_S2368, _S2370, _S2371);
    uint3  _S2373 = make_uint3 (colour_0 & 1U, (colour_0 >> 1U) & 1U, colour_0 >> 2U);
    return _S2372 * make_uint3 (16U) + _S2373 * make_uint3 (8U) + make_uint3 (_S2366 & 7U, (_S2366 >> 3U) & 7U, (_S2366 >> 6U) & 7U);
}

#undef Matrix
