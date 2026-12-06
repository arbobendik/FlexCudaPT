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

static __device__ uint distributionSearch_0(float u_1)
{
    uint _S57 = (fcptDistributionCount());
    uint _S58 = _S57 - 1U;
    uint low_1 = 0U;
    uint high_1 = _S58;
    for(;;)
    {
        if(low_1 < high_1)
        {
        }
        else
        {
            break;
        }
        uint _S59 = (low_1 + high_1) / 2U;
        float _S60 = (fcptDistributionCdf((_S59)));
        bool _S61 = _S60 > u_1;
        if(_S61)
        {
            high_1 = _S59;
        }
        else
        {
            uint _S62 = _S59 + 1U;
            low_1 = _S62;
        }
    }
    return low_1;
}

static __device__ float3  cross_0(float3  left_1, float3  right_0)
{
    float _S63 = left_1.y;
    float _S64 = right_0.z;
    float _S65 = left_1.z;
    float _S66 = right_0.y;
    float _S67 = right_0.x;
    float _S68 = left_1.x;
    return make_float3 (_S63 * _S64 - _S65 * _S66, _S65 * _S67 - _S68 * _S64, _S68 * _S66 - _S63 * _S67);
}

__device__ float3  tangentToWorld(float3  v_0, float3  n_0)
{
    float3  a_0 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S69 = (F32_abs((dot_0(n_0, a_0)))) > 0.9999847412109375f;
    float3  a_1;
    if(_S69)
    {
        float3  _S70 = make_float3 (1.0f, 0.0f, 0.0f);
        a_1 = _S70;
    }
    else
    {
        a_1 = a_0;
    }
    float3  _S71 = cross_0(n_0, a_1);
    float3  _S72 = ((((_S71)) * make_float3(rnorm3df(((_S71)).x, ((_S71)).y, ((_S71)).z))));
    float3  _S73 = cross_0(n_0, _S72);
    return make_float3 (v_0.x) * _S72 + make_float3 (v_0.y) * n_0 + make_float3 (v_0.z) * _S73;
}

__device__ Matrix<float, 3, 3>  softDisk(float3  c_0, float r_0, float3  p_0)
{
    float3  _S74 = c_0 - p_0;
    float3  _S75 = ((((_S74)) * make_float3(rnorm3df(((_S74)).x, ((_S74)).y, ((_S74)).z))));
    float3  _S76 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), _S75);
    float3  _S77 = c_0 + make_float3 (r_0) * _S76;
    float3  _S78 = tangentToWorld(make_float3 (0.0f, 0.0f, 1.0f), _S75);
    return makeMatrix<float, 3, 3> (c_0, _S77, c_0 + make_float3 (r_0) * _S78);
}

static __device__ Matrix<float, 3, 3>  lightShape_0(uint4  leaf_0, uint triangle_index_1, uint shape_0, float3  p_1)
{
    bool _S79 = shape_0 == 3U;
    if(_S79)
    {
        FKLight _S80 = (fcptLight((leaf_0.y)));
        Matrix<float, 3, 3>  _S81 = softDisk(_S80.position, _S80.variance, p_1);
        return _S81;
    }
    Matrix<float, 3, 3>  _S82 = (fcptWorldTriangle((leaf_0.y), (triangle_index_1)));
    return _S82;
}

static __device__ uint trailLeaf_0(uint j_0)
{
    uint4  _S83 = (fcptLightTrail((j_0)));
    uint2  _S84 = uint2 {_S83.x, _S83.y};
    uint n_1 = 0U;
    uint2  trail_0 = _S84;
    for(;;)
    {
        uint4  _S85 = (fcptLightNode((n_1)));
        if((_S85.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S86 = n_1 + 1U;
        uint _S87 = (fcptLightSecond((n_1)));
        uint _S88 = trail_0.x;
        bool _S89 = (_S88 & 1U) == 1U;
        uint _S90 = _slang_select(_S89, _S87,_S86);
        uint _S91 = trail_0.y;
        uint2  _S92 = make_uint2 ((_S88 >> 1U) | (_S91 << 31U), _S91 >> 1U);
        n_1 = _S90;
        trail_0 = _S92;
    }
    return n_1;
}

static __device__ bool distributed_0()
{
    bool _S93 = (fcptLightTreeOff());
    bool _S94;
    if(_S93)
    {
        uint _S95 = (fcptDistributionCount());
        _S94 = _S95 > 0U;
    }
    else
    {
        _S94 = false;
    }
    return _S94;
}

__device__ float sine(float c_1)
{
    return (F32_sqrt(((F32_max((1.0f - c_1 * c_1), (0.0f))))));
}

__device__ float cosSubClamped(float sin_a_0, float cos_a_0, float sin_b_0, float cos_b_0)
{
    float _S96 = cos_a_0 * cos_b_0 + sin_a_0 * sin_b_0;
    bool _S97 = cos_a_0 > cos_b_0;
    float _S98 = _slang_select(_S97, 1.0f,_S96);
    return _S98;
}

__device__ float importance(LightNode node_0, float3  p_2, float3  normal_0)
{
    float3  _S99 = (node_0.low + node_0.high) * make_float3 (0.5f);
    float3  _S100 = node_0.high - node_0.low;
    float3  _S101 = p_2 - _S99;
    float3  _S102 = ((((_S101)) * make_float3(rnorm3df(((_S101)).x, ((_S101)).y, ((_S101)).z))));
    float _S103 = dot_0(_S101, _S101);
    float _S104 = dot_0(_S100, _S100) / 4.0f;
    uint _S105 = uint(node_0.facing);
    bool _S106 = _S105 == 2U;
    bool _S107;
    if(_S106)
    {
        _S107 = !((dot_0(node_0.w, _S101)) > 0.0f);
    }
    else
    {
        _S107 = false;
    }
    if(_S107)
    {
        return 0.0f;
    }
    float _S108 = dot_0(node_0.w, _S102);
    float _S109 = (F32_abs((_S108)));
    bool _S110 = _S105 != 0U;
    float _S111 = _slang_select(_S110, _S108,_S109);
    float _S112 = sine(node_0.cos_theta_o);
    float _S113 = (F32_sqrt(((F32_max((1.0f - _S104 / _S103), (0.0f))))));
    bool _S114 = _S103 < _S104;
    float _S115 = _slang_select(_S114, -1.0f,_S113);
    float _S116 = sine(_S115);
    float _S117 = sine(_S111);
    float _S118 = cosSubClamped(_S117, _S111, _S112, node_0.cos_theta_o);
    float _S119 = sine(_S111);
    float _S120 = _S119 * node_0.cos_theta_o - _S111 * _S112;
    bool _S121 = _S111 > (node_0.cos_theta_o);
    float _S122 = _slang_select(_S121, 0.0f,_S120);
    float _S123 = cosSubClamped(_S122, _S118, _S116, _S115);
    bool _S124 = _S123 <= 0.0f;
    if(_S124)
    {
        return 0.0f;
    }
    float _S125 = - dot_0(_S102, normal_0);
    float _S126 = node_0.phi * _S123 / (F32_max((_S103), (_S104)));
    float _S127 = sine(_S125);
    float _S128 = cosSubClamped(_S127, _S125, _S116, _S115);
    bool _S129 = (dot_0(normal_0, normal_0)) == 0.0f;
    float _S130 = _slang_select(_S129, 1.0f,_S128);
    return (F32_max((_S126 * _S130), (0.0f)));
}

__device__ __forceinline__ float childShare(LightNode first_0, LightNode second_0, float3  p_3, float3  normal_1, uint child_0)
{
    float _S131 = importance(first_0, p_3, normal_1);
    float _S132 = importance(second_0, p_3, normal_1);
    float2  _S133 = make_float2 (_S131, _S132);
    float _S134 = _slang_vector_get_element(_S133, child_0) / (_S131 + _S132);
    bool _S135 = _slang_vector_get_element(_S133, child_0) > 0.0f;
    float _S136 = _slang_select(_S135, _S134,0.0f);
    return _S136;
}

__device__ float sphereDensity(float3  center_0, float radius_0, float3  p_4)
{
    float3  _S137 = center_0 - p_4;
    float _S138 = radius_0 * radius_0 / dot_0(_S137, _S137);
    bool _S139 = _S138 >= 1.0f;
    if(_S139)
    {
        return 0.07957746833562851f;
    }
    return (1.0f + (F32_sqrt((1.0f - _S138)))) / (6.28318548202514648f * _S138);
}

static __device__ bool all_0(bool3  x_2)
{
    bool result_0 = true;
    int i_0 = int(0);
    for(;;)
    {
        if(i_0 < int(3))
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

static __device__ bool all_1(bool4  x_3)
{
    bool result_1 = true;
    int i_1 = int(0);
    for(;;)
    {
        if(i_1 < int(4))
        {
        }
        else
        {
            break;
        }
        if(result_1)
        {
            result_1 = (bool((_slang_vector_get_element(x_3, i_1))));
        }
        else
        {
            result_1 = false;
        }
        i_1 = i_1 + int(1);
    }
    return result_1;
}

static __device__ bool oneSide_0(float3  p_5, float3  n_2, Matrix<float, 3, 3>  t_0, bool rect_0)
{
    float _S140 = dot_0(n_2, t_0.rows[int(0)] - p_5);
    float _S141 = dot_0(n_2, t_0.rows[int(1)] - t_0.rows[int(0)]);
    float _S142 = dot_0(n_2, t_0.rows[int(2)] - t_0.rows[int(0)]);
    float3  _S143 = make_float3 (_S140, _S141, _S142);
    float _S144 = _S140 + _S141;
    float4  _S145 = make_float4 (_S140, _S144, _S140 + _S142, _S140);
    float4  s_0;
    if(rect_0)
    {
        float _S146 = _S140 - _S141;
        float4  _S147 = make_float4 (_S144 + _S142, _S144 - _S142, _S146 + _S142, _S146 - _S142);
        s_0 = _S147;
    }
    else
    {
        s_0 = _S145;
    }
    bool _S148 = all_1(s_0 > make_float4 (0.0f));
    bool _S149;
    if(_S148)
    {
        _S149 = true;
    }
    else
    {
        _S149 = all_1(s_0 < make_float4 (0.0f));
    }
    return _S149;
}

static __device__ float4  sqrt_0(float4  x_4)
{
    float4  result_2;
    int i_2 = int(0);
    for(;;)
    {
        if(i_2 < int(4))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_2, i_2) = (F32_sqrt((_slang_vector_get_element(x_4, i_2))));
        i_2 = i_2 + int(1);
    }
    return result_2;
}

static __device__ float clamp_0(float x_5, float minBound_0, float maxBound_0)
{
    return (F32_min(((F32_max((x_5), (minBound_0)))), (maxBound_0)));
}

static __device__ float4  rectSolidAngle_0(float3  p_6, float3  c_2, float3  a_2, float3  b_0, float2  rand_0, bool sample_point_0)
{
    float _S150 = 2.0f * length_0(a_2);
    float _S151 = 2.0f * length_0(b_0);
    float _S152 = 0.5f * _S150;
    float3  _S153 = a_2 / make_float3 (_S152);
    float _S154 = 0.5f * _S151;
    float3  _S155 = b_0 / make_float3 (_S154);
    float3  z_0 = cross_0(_S153, _S155);
    float3  _S156 = c_2 - p_6;
    float z0_0 = dot_0(_S156, z_0);
    bool _S157 = z0_0 > 0.0f;
    float z0_1;
    float3  z_1;
    if(_S157)
    {
        float3  _S158 = - z_0;
        float _S159 = - z0_0;
        z0_1 = _S159;
        z_1 = _S158;
    }
    else
    {
        z0_1 = z0_0;
        z_1 = z_0;
    }
    float _S160 = dot_0(_S156, _S153);
    float _S161 = dot_0(_S156, _S155);
    float _S162 = _S160 - _S152;
    float _S163 = _S160 + _S152;
    float _S164 = _S161 - _S154;
    float _S165 = _S161 + _S154;
    float4  nz_0 = make_float4 (- _S164, _S163, _S165, - _S162);
    float _S166 = z0_1 * z0_1;
    float4  nz_1 = nz_0 / sqrt_0(nz_0 * nz_0 + make_float4 (_S166));
    float _S167 = nz_1.x;
    float _S168 = nz_1.y;
    float _S169 = (F32_asin((clamp_0(- _S167 * _S168, -1.0f, 1.0f))));
    float _S170 = nz_1.z;
    float _S171 = (F32_asin((clamp_0(- _S168 * _S170, -1.0f, 1.0f))));
    float _S172 = nz_1.w;
    float _S173 = (F32_asin((clamp_0(- _S170 * _S172, -1.0f, 1.0f))));
    float _S174 = (F32_asin((clamp_0(- _S172 * _S167, -1.0f, 1.0f))));
    float _S175 = - (_S169 + _S171 + _S173 + _S174);
    float3  point_0;
    if(sample_point_0)
    {
        float _S176 = rand_0.x * _S175 + _S173 + _S174;
        float _S177 = (F32_sin((_S176)));
        float _S178 = ((F32_cos((_S176))) * _S167 + _S170) / _S177;
        bool _S179 = _S177 == 0.0f;
        float _S180 = _slang_select(_S179, 0.0f,_S178);
        bool _S181 = _S180 >= 0.0f;
        float _S182 = _slang_select(_S181, 1.0f,-1.0f);
        float cu_0 = _S182 / (F32_sqrt((_S180 * _S180 + _S167 * _S167)));
        float cu_1 = clamp_0(cu_0, -1.0f, 1.0f);
        float xu_0 = - (cu_1 * z0_1) / (F32_max(((F32_sqrt((1.0f - cu_1 * cu_1)))), (1.00000001168609742e-07f)));
        float xu_1 = clamp_0(xu_0, _S162, _S163);
        float _S183 = xu_1 * xu_1 + _S166;
        float _S184 = _S164 / (F32_sqrt((_S183 + _S164 * _S164)));
        float _S185 = _S165 / (F32_sqrt((_S183 + _S165 * _S165)));
        float _S186 = _S184 + rand_0.y * (_S185 - _S184);
        float _S187 = _S186 * _S186;
        float _S188 = _S186 * (F32_sqrt((_S183 / (1.0f - _S187))));
        bool _S189 = _S187 < 0.99999898672103882f;
        float _S190 = _slang_select(_S189, _S188,_S165);
        float3  _S191 = p_6 + make_float3 (xu_1) * _S153 + make_float3 (_S190) * _S155 + make_float3 (z0_1) * z_1;
        point_0 = _S191;
    }
    else
    {
        point_0 = c_2;
    }
    float4  _S192 = nz_1 * nz_1;
    bool _S193 = _S175 < 0.00000999999974738f;
    bool _S194;
    if(_S193)
    {
        _S194 = true;
    }
    else
    {
        _S194 = (F32_min(((F32_min((_S192.x), (_S192.y)))), ((F32_min((_S192.z), (_S192.w)))))) > 0.99998998641967773f;
    }
    if(_S194)
    {
        float _S195 = length_0(_S156);
        float _S196 = - _S195 * _S195 * _S195 / (z0_1 * _S150 * _S151);
        bool _S197 = !(_S196 > 0.0f);
        if(_S197)
        {
            _S194 = true;
        }
        else
        {
            _S194 = (F32_isinf((_S196)));
        }
        float _S198 = _slang_select(_S194, 0.0f,_S196);
        return make_float4 (point_0.x, point_0.y, point_0.z, _S198);
    }
    return make_float4 (point_0.x, point_0.y, point_0.z, 1.0f / _S175);
}

static __device__ bool triangleSpherical_0(float3  p_7, Matrix<float, 3, 3>  t_1)
{
    float3  _S199 = t_1.rows[int(1)] - t_1.rows[int(0)];
    float3  _S200 = t_1.rows[int(2)] - t_1.rows[int(0)];
    float3  _S201 = cross_0(_S199, _S200);
    float _S202 = dot_0(_S199, _S199);
    float _S203 = dot_0(_S200, _S200);
    float3  _S204 = t_1.rows[int(2)] - t_1.rows[int(1)];
    float _S205 = dot_0(_S204, _S204);
    float3  _S206 = make_float3 (_S202, _S203, _S205);
    float _S207 = dot_0(_S201, t_1.rows[int(0)] - p_7) / dot_0(_S201, _S201);
    return (F32_max((_S202), ((F32_max((_S203), (_S205)))))) > (_S207 * _S207);
}

static __device__ float3  safeNormalize_0(float3  v_1)
{
    float _S208 = length_0(v_1);
    float3  _S209 = v_1 / make_float3 (_S208);
    bool _S210 = _S208 != 0.0f;
    float3  _S211 = _slang_select(_S210, _S209,v_1);
    return _S211;
}

static __device__ float4  sphericalTriangle_0(float3  p_8, Matrix<float, 3, 3>  t_2, float2  rand_1)
{
    float3  _S212 = t_2.rows[int(0)] - p_8;
    float3  _S213 = ((((_S212)) * make_float3(rnorm3df(((_S212)).x, ((_S212)).y, ((_S212)).z))));
    float3  _S214 = t_2.rows[int(1)] - p_8;
    float3  _S215 = ((((_S214)) * make_float3(rnorm3df(((_S214)).x, ((_S214)).y, ((_S214)).z))));
    float3  _S216 = t_2.rows[int(2)] - p_8;
    float3  _S217 = ((((_S216)) * make_float3(rnorm3df(((_S216)).x, ((_S216)).y, ((_S216)).z))));
    float _S218 = dot_0(_S215, _S217);
    float _S219 = dot_0(_S213, _S217);
    float _S220 = dot_0(_S213, _S215);
    float _S221 = 2.0f * (F32_atan2(((F32_abs((dot_0(_S213, cross_0(_S215, _S217)))))), (1.0f + _S218 + _S219 + _S220)));
    float3  _S222 = safeNormalize_0(cross_0(_S213, _S215));
    float3  _S223 = safeNormalize_0(cross_0(_S213, _S217));
    float _S224 = clamp_0(dot_0(_S222, _S223), -1.0f, 1.0f);
    float _S225 = (F32_sqrt(((F32_max((1.0f - _S224 * _S224), (0.0f))))));
    float _S226 = (F32_acos((_S224)));
    float _S227 = rand_1.x * _S221;
    float _S228 = _S227 - _S226;
    float _S229 = (F32_sin((_S228)));
    float _S230 = (F32_cos((_S228)));
    float _S231 = _S230 - _S224;
    float _S232 = _S229 + _S225 * _S220;
    float _S233 = (_S232 * _S230 - _S231 * _S229) * _S224 - _S232;
    float _S234 = (_S232 * _S229 + _S231 * _S230) * _S225;
    float _S235 = _S233 / _S234;
    bool _S236 = _S234 == 0.0f;
    float _S237 = _slang_select(_S236, 1.0f,_S235);
    float3  _S238 = safeNormalize_0(_S217 - make_float3 (_S219) * _S213);
    float3  _S239 = safeNormalize_0(make_float3 (_S237) * _S213 + make_float3 ((F32_sqrt(((F32_max((1.0f - _S237 * _S237), (0.0f))))))) * _S238);
    float _S240 = dot_0(_S239, _S215);
    float _S241 = 1.0f - rand_1.y * (1.0f - _S240);
    float3  _S242 = make_float3 (_S241) * _S215;
    float _S243 = (F32_sqrt(((F32_max((1.0f - _S241 * _S241), (0.0f))))));
    float3  _S244 = safeNormalize_0(_S239 - make_float3 (_S240) * _S215);
    float3  _S245 = _S242 + make_float3 (_S243) * _S244;
    return make_float4 (_S245.x, _S245.y, _S245.z, _S221);
}

__device__ float solidAngle(float probability_0, float3  normal_2, float3  toward_0)
{
    float _S246 = dot_0(toward_0, toward_0);
    return 2.0f * probability_0 * _S246 * (F32_sqrt((_S246))) / (F32_abs((dot_0(normal_2, toward_0))));
}

static __device__ float lightPdf_0(float3  origin_3, float3  smooth_n_1, float3  start_1, uint j_1, float3  light_point_0)
{
    bool _S247 = j_1 == 4294967295U;
    if(_S247)
    {
        return 0.0f;
    }
    uint4  _S248 = (fcptLightTrail((j_1)));
    uint2  _S249 = uint2 {_S248.x, _S248.y};
    bool _S250 = distributed_0();
    uint n_3;
    float probability_1;
    bool _S251;
    if(_S250)
    {
        uint _S252 = trailLeaf_0(j_1);
        float _S253 = (fcptDistributionShare((j_1)));
        bool _S254 = (fcptSlotLeaf((_S252), (j_1)));
        bool _S255 = !_S254;
        if(_S255)
        {
            _S251 = true;
        }
        else
        {
            _S251 = !(_S253 > 0.0f);
        }
        if(_S251)
        {
            _S251 = true;
        }
        else
        {
            bool _S256 = (dot_0(smooth_n_1, smooth_n_1)) > 0.0f;
            if(_S256)
            {
                _S251 = !((dot_0(smooth_n_1, light_point_0 - origin_3)) > 0.0f);
            }
            else
            {
                _S251 = false;
            }
        }
        if(_S251)
        {
            return 0.0f;
        }
        n_3 = _S252;
        probability_1 = _S253;
    }
    else
    {
        n_3 = 0U;
        uint2  trail_1 = _S249;
        probability_1 = 1.0f;
        for(;;)
        {
            uint4  _S257 = (fcptLightNode((n_3)));
            if((_S257.x) == 0U)
            {
            }
            else
            {
                break;
            }
            uint _S258 = (fcptLightSecond((n_3)));
            uint _S259 = n_3 + 1U;
            LightNode _S260 = (fcptLightBounds((_S259)));
            LightNode _S261 = (fcptLightBounds((_S258)));
            uint _S262 = trail_1.x;
            uint _S263 = _S262 & 1U;
            float _S264 = childShare(_S260, _S261, origin_3, smooth_n_1, _S263);
            float probability_2 = probability_1 * _S264;
            bool _S265 = _S263 == 1U;
            uint _S266 = _slang_select(_S265, _S258,_S259);
            uint _S267 = trail_1.y;
            uint2  _S268 = make_uint2 ((_S262 >> 1U) | (_S267 << 31U), _S267 >> 1U);
            n_3 = _S266;
            trail_1 = _S268;
            probability_1 = probability_2;
        }
        bool _S269 = (fcptSlotLeaf((n_3), (j_1)));
        bool _S270 = !_S269;
        if(_S270)
        {
            _S251 = true;
        }
        else
        {
            LightNode _S271 = (fcptLightBounds((n_3)));
            float _S272 = importance(_S271, origin_3, smooth_n_1);
            _S251 = !(_S272 > 0.0f);
        }
        if(_S251)
        {
            _S251 = true;
        }
        else
        {
            bool _S273 = (dot_0(smooth_n_1, smooth_n_1)) > 0.0f;
            if(_S273)
            {
                _S251 = !((dot_0(smooth_n_1, light_point_0 - origin_3)) > 0.0f);
            }
            else
            {
                _S251 = false;
            }
        }
        if(_S251)
        {
            return 0.0f;
        }
    }
    uint4  _S274 = (fcptLightNode((n_3)));
    bool _S275 = (fcptLampsUsed());
    if(_S275)
    {
        _S251 = (_S274.x) == 2U;
    }
    else
    {
        _S251 = false;
    }
    uint _S276 = _S274.w;
    bool _S277 = (fcptLampsUsed());
    uint _S278 = _slang_select(_S277, _S276,0U);
    bool _S279;
    if(_S251)
    {
        _S279 = _S278 == 0U;
    }
    else
    {
        _S279 = false;
    }
    if(_S279)
    {
        FKLight _S280 = (fcptLight((_S274.y)));
        float _S281 = sphereDensity(_S280.position, _S280.variance, start_1);
        return probability_1 * _S281;
    }
    bool _S282 = !_S251;
    uint triangle_index_2;
    if(_S282)
    {
        uint _S283 = (fcptTriangleOffset((_S274.y)));
        uint _S284 = _S283 + _S274.z;
        triangle_index_2 = _S284;
    }
    else
    {
        triangle_index_2 = 4294967295U;
    }
    Matrix<float, 3, 3>  _S285 = lightShape_0(_S274, triangle_index_2, _S278, start_1);
    bool _S286 = (dot_0(smooth_n_1, smooth_n_1)) > 0.0f;
    if(_S286)
    {
        _S279 = true;
    }
    else
    {
        _S279 = all_0(start_1 == origin_3);
    }
    if(_S279)
    {
        _S279 = true;
    }
    else
    {
        bool _S287 = oneSide_0(origin_3, start_1 - origin_3, _S285, _S251);
        _S279 = _S287;
    }
    if(_S251)
    {
        _S251 = _S278 == 1U;
    }
    else
    {
        _S251 = false;
    }
    if(_S251)
    {
        _S251 = _S279;
    }
    else
    {
        _S251 = false;
    }
    if(_S251)
    {
        float4  _S288 = rectSolidAngle_0(start_1, _S285.rows[int(0)], _S285.rows[int(1)] - _S285.rows[int(0)], _S285.rows[int(2)] - _S285.rows[int(0)], make_float2 (0.0f), false);
        return probability_1 * _S288.w;
    }
    if(_S282)
    {
        _S251 = _S278 == 0U;
    }
    else
    {
        _S251 = false;
    }
    if(_S251)
    {
        _S251 = _S279;
    }
    else
    {
        _S251 = false;
    }
    if(_S251)
    {
        bool _S289 = triangleSpherical_0(start_1, _S285);
        _S251 = _S289;
    }
    else
    {
        _S251 = false;
    }
    if(_S251)
    {
        float4  _S290 = sphericalTriangle_0(start_1, _S285, make_float2 (0.0f));
        float _S291 = _S290.w;
        float _S292 = probability_1 / _S291;
        bool _S293 = !(_S291 > 0.0f);
        float _S294 = _slang_select(_S293, 0.0f,_S292);
        return _S294;
    }
    float3  _S295 = cross_0(_S285.rows[int(1)] - _S285.rows[int(0)], _S285.rows[int(2)] - _S285.rows[int(0)]);
    bool _S296 = _S278 == 1U;
    float _S297 = _slang_select(_S296, 8.0f,1.0f);
    bool _S298 = _S278 >= 2U;
    float _S299 = _slang_select(_S298, 6.28318548202514648f,_S297);
    float _S300 = solidAngle(probability_1, _S295 * make_float3 (_S299), light_point_0 - start_1);
    return _S300;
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

static __device__ bool seedDomain_0(int2  p_9, uint seed_0, Domain * dom_0)
{
    bool _S301 = (fcptStoredDomainInitial((p_9), (seed_0), (dom_0)));
    return _S301;
}

__device__ uint2  noiseOffset(uint k_0, uint size_0)
{
    return ((make_uint2 (k_0 * 3242174889U, k_0 * 2447445414U) >> make_uint2 (16U)) * make_uint2 (size_0)) >> make_uint2 (16U);
}

__device__ uint noiseOrigin(uint2  p_10, uint k_1)
{
    uint _S302 = ((p_10.x) >> 11U) | (((p_10.y) >> 11U) << 4U);
    uint _S303 = 8192U + (k_1 >> 10U) + (_S302 << 20U);
    uint _S304 = (fkBlueNoiseSize());
    uint2  _S305 = noiseOffset(_S303, _S304);
    uint2  _S306 = (p_10 + _S305) & make_uint2 (2047U);
    return ((_S306.x) | ((_S306.y) << 11U)) | ((k_1 & 1023U) << 22U);
}

static __device__ uint insertBits_0(uint e_0, uint newbits_0, uint offset_0, uint count_1)
{
    uint _S307 = (1U << count_1) - 1U;
    return (e_0 & (~(_S307 << offset_0))) | ((newbits_0 & _S307) << offset_0);
}

__device__ uint hash(uint x_6)
{
    uint _S308 = x_6 * 747796405U + 2891336453U;
    uint _S309 = ((_S308 >> ((_S308 >> 28U) + 4U)) ^ _S308) * 277803737U;
    return (_S309 >> 22U) ^ _S309;
}

__device__ uint stream(uint seed_1, uint index_0)
{
    uint _S310 = hash(index_0);
    uint _S311 = hash(seed_1 ^ _S310);
    return _S311;
}

__device__ uint wavelengthStratum(uint pixel_0, uint n_4)
{
    uint _S312 = stream(pixel_0, 512U);
    return (_S312 + n_4 * 2654435769U) >> 25U;
}

static __device__ bool beginPath_0(int2  p_11, uint pixel_1, uint k_2, Domain * dom_1, float scale_0, Reservoir * r_1, Domain * path_0, float3  * seen_0)
{
    Reservoir _S313 = (Reservoir{});
    *r_1 = _S313;
    uint2  _S314 = make_uint2 ((uint)p_11.x, (uint)p_11.y);
    uint _S315 = noiseOrigin(_S314, k_2);
    r_1->seed = _S315;
    uint _S316 = insertBits_0(0U, 1U, 24U, 1U);
    uint _S317 = wavelengthStratum(pixel_1, k_2);
    uint _S318 = insertBits_0(_S316, _S317, 25U, 7U);
    r_1->path = _S318;
    *path_0 = *dom_1;
    bool _S319 = seedDomain_0(p_11, r_1->seed, path_0);
    if(_S319)
    {
        return true;
    }
    float3  _S320 = (fcptMissed((p_11), (*path_0), (scale_0)));
    float3  _S321 = *seen_0 + _S320;
    *seen_0 = _S321;
    return false;
}

static __device__ bool all_2(bool2  x_7)
{
    bool result_3 = true;
    int i_3 = int(0);
    for(;;)
    {
        if(i_3 < int(2))
        {
        }
        else
        {
            break;
        }
        if(result_3)
        {
            result_3 = (bool((_slang_vector_get_element(x_7, i_3))));
        }
        else
        {
            result_3 = false;
        }
        i_3 = i_3 + int(1);
    }
    return result_3;
}

static __device__ float3  environment_0(float3  dir_3, uint depth_0, uint lobe_0)
{
    uint2  _S322 = (fcptEnvironmentMapSize());
    bool _S323 = all_2(_S322 > make_uint2 (1U));
    if(_S323)
    {
        float3  _S324 = (fcptEnvMapSample((dir_3), (depth_0), (lobe_0)));
        return _S324;
    }
    float3  _S325 = (fcptAmbient());
    return _S325;
}

static __device__ bool environmentMapped_0()
{
    uint2  _S326 = (fcptEnvironmentCdfSize());
    bool _S327 = !all_2(_S326 > make_uint2 (1U));
    if(_S327)
    {
        return false;
    }
    uint2  _S328 = (fcptEnvironmentMapSize());
    return all_2(_S328 > make_uint2 (1U));
}

static __device__ uint2  min_0(uint2  x_8, uint2  y_1)
{
    uint2  result_4;
    int i_4 = int(0);
    for(;;)
    {
        if(i_4 < int(2))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_4, i_4) = (U32_min((_slang_vector_get_element(x_8, i_4)), (_slang_vector_get_element(y_1, i_4))));
        i_4 = i_4 + int(1);
    }
    return result_4;
}

static __device__ float dot_1(float2  x_9, float2  y_2)
{
    return x_9.x * y_2.x + x_9.y * y_2.y;
}

static __device__ float length_1(float2  x_10)
{
    return (F32_sqrt((dot_1(x_10, x_10))));
}

static __device__ float environmentPdf_0(float3  dir_4)
{
    uint2  _S329 = (fcptEnvironmentCdfSize());
    uint2  _S330 = _S329 - make_uint2 (1U, 0U);
    float3  _S331 = skyFrame_0(dir_4);
    float2  _S332 = make_float2 ((F32_atan2((- _S331.z), (- _S331.x))) / 6.28318548202514648f + 0.5f, (F32_acos((clamp_0(_S331.y, -1.0f, 1.0f)))) / 3.14159274101257324f);
    float2  _S333 = make_float2 ((float)_S330.x, (float)_S330.y);
    float2  _S334 = _S332 * _S333;
    uint2  _S335 = make_uint2 ((uint)_S334.x, (uint)_S334.y);
    uint2  _S336 = min_0(_S335, _S330 - make_uint2 (1U));
    float4  _S337 = (fcptEnvironmentCdf((_S336)));
    float _S338 = _S337.y;
    uint _S339 = _S330.x;
    float4  _S340 = (fcptEnvironmentCdf((make_uint2 (_S339, _S336.y))));
    float _S341 = _S338 * _S340.y;
    return _S341 * float(_S339 * _S330.y) / (19.73921012878417969f * length_1(float2 {_S331.x, _S331.z}));
}

static __device__ float escapeWeight_0(float pdf_0, float3  dir_5)
{
    bool _S342 = pdf_0 <= 0.0f;
    bool _S343;
    if(_S342)
    {
        _S343 = true;
    }
    else
    {
        bool _S344 = environmentMapped_0();
        _S343 = !_S344;
    }
    if(_S343)
    {
        return 1.0f;
    }
    float _S345 = environmentPdf_0(dir_5);
    return pdf_0 / (pdf_0 + _S345);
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
    uint _S346 = address_0 >> 22U;
    uint _S347 = _S346 / 32U;
    uint _S348 = (fkBlueNoiseSize());
    uint _S349 = variable_0 & 2147483647U;
    uint _S350 = stream(_S347, _S349);
    uint2  _S351 = make_uint2 (address_0 & 2047U, (address_0 >> 11U) & 2047U);
    uint2  _S352 = noiseOffset(_S349, _S348);
    uint2  _S353 = _S351 + _S352;
    uint2  _S354 = noiseOffset(4096U + _S347, _S348);
    uint2  _S355 = (_S353 + _S354 + make_uint2 (_S350, _S350 >> 16U)) & make_uint2 (_S348 - 1U);
    uint _S356 = (fkBlueNoise((_S355.x), (_S355.y), ((_S346 + ((_S347 * 2654435769U) >> 27U)) % 32U)));
    return _S356;
}

struct Random
{
    uint state;
    float value;
};

static __device__ Random Random_x24init_0(uint state_0, float value_0)
{
    Random _S357;
    (&_S357)->state = state_0;
    (&_S357)->value = value_0;
    return _S357;
}

__device__ Random pcg(uint state_1)
{
    uint _S358 = hash(state_1);
    float value_1 = float(_S358 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S358, value_1);
}

static __device__ float noiseValue_0(uint rank_0)
{
    return (float(rank_0 & 65535U) + 0.5f) / 6.5536e+04f;
}

__device__ __noinline__ float2  drawPair(uint address_1, uint variable_1)
{
    uint _S359 = noiseTexel_0(address_1, variable_1);
    bool _S360 = _S359 == 4294967295U;
    if(_S360)
    {
        uint _S361 = stream(address_1, variable_1);
        Random _S362 = pcg(_S361);
        Random _S363 = pcg(_S362.state);
        return make_float2 (_S362.value, _S363.value);
    }
    float _S364 = noiseValue_0(_S359);
    float _S365 = noiseValue_0(_S359 >> 16U);
    return make_float2 (_S364, _S365);
}

static __device__ SkySample SkySample_x24init_0(float3  dir_6, float3  radiance_0, float3  color_0, uint random_state_2)
{
    SkySample _S366;
    (&_S366)->dir = dir_6;
    (&_S366)->radiance = radiance_0;
    (&_S366)->color = color_0;
    (&_S366)->random_state = random_state_2;
    return _S366;
}

__device__ static const FixedArray<float, 243>  SPECTRAL_PRIMARIES_0 = { {
    0.028201999142766f, 9.99999997475242708e-07f, 0.97179698944091797f, 0.02820000052452087f, 0.0f, 0.97180002927780151f, 0.02819300070405006f, 0.0f, 0.97180700302124023f, 0.0281750001013279f, 0.0f, 0.9718250036239624f, 0.02813299931585789f, 0.0f, 0.97186702489852905f, 0.02804199978709221f, 0.0f, 0.9719579815864563f, 0.02786399982869625f, 0.0f, 0.97213602066040039f, 0.0275299996137619f, 0.0f, 0.9724699854850769f, 0.02692800015211105f, 0.0f, 0.97307199239730835f, 0.02592499926686287f, 0.0f, 0.97407501935958862f, 0.02444599941372871f, 0.0f, 0.97555398941040039f, 0.02258899994194508f, 0.0f, 0.97741097211837769f, 0.02068600058555603f, 0.0f, 0.97931402921676636f, 0.01939599961042404f, 0.0f, 0.98060399293899536f, 0.01972600072622299f, 0.0f, 0.9802740216255188f, 0.02305700071156025f, 0.0f, 0.97694301605224609f, 0.0282990001142025f, 0.00548999989405274f, 0.96621102094650269f, 0.02276800014078617f, 0.04560500010848045f, 0.93162697553634644f, 0.0118180001154542f, 0.11352799832820892f, 0.87465399503707886f, 0.00192399998195469f, 0.20037899911403656f, 0.79769700765609741f, 0.0f, 0.29692500829696655f, 0.70307499170303345f, 0.0f, 0.40064999461174011f, 0.5993499755859375f, 0.0f, 0.50742298364639282f, 0.49257698655128479f, 0.0f, 0.61289197206497192f, 0.38710799813270569f, 0.0f, 0.71311402320861816f, 0.28688600659370422f, 0.0f, 0.8042140007019043f, 0.1957859992980957f, 0.0f, 0.88220900297164917f, 0.11779099702835083f, 0.0f, 0.94313102960586548f, 0.05686900019645691f, 0.0f, 0.98336499929428101f, 0.01663500070571899f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99855601787567139f, 0.00144400005228817f, 0.0f, 0.97892600297927856f, 0.02107400074601173f, 0.03028500080108643f, 0.92923498153686523f, 0.04047999903559685f, 0.10447199642658234f, 0.84615302085876465f, 0.04937500134110451f, 0.21104000508785248f, 0.73897498846054077f, 0.04998499900102615f, 0.33820000290870667f, 0.61719298362731934f, 0.04460699856281281f, 0.47420701384544373f, 0.49019300937652588f, 0.03559999912977219f, 0.60847699642181396f, 0.3664110004901886f, 0.02511199936270714f, 0.73185497522354126f, 0.25317299365997314f, 0.01497200038284063f, 0.83687901496887207f, 0.15642799437046051f, 0.00669299997389317f, 0.91802400350570679f, 0.08053100109100342f, 0.00144499994348735f, 0.97194302082061768f, 0.02805699966847897f, 0.0f, 0.99879997968673706f, 0.00120000005699694f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999701976776123f, 9.99999997475242708e-07f, 1.99999999495048542e-06f, 0.99999499320983887f, 1.99999999495048542e-06f, 3.00000010611256585e-06f, 0.99999302625656128f, 1.99999999495048542e-06f, 4.99999987368937582e-06f, 0.99998897314071655f, 3.99999998990097083e-06f, 7.00000009601353668e-06f, 0.9999840259552002f, 6.00000021222513169e-06f, 0.00000999999974738f, 0.99997901916503906f, 0.0000079999999798f, 0.00001299999985349f, 0.99997401237487793f, 0.00000999999974738f, 0.0000159999999596f, 0.99997299909591675f, 0.00001200000042445f, 0.00001499999962107f, 0.99996697902679443f, 0.00001499999962107f, 0.00001800000063668f, 0.9999690055847168f, 0.00001499999962107f, 0.0000159999999596f, 0.9999619722366333f, 0.00001700000029814f, 0.00002099999983329f
} };
__device__ float upsample(float3  rgb_0, float wavelength_0)
{
    float _S367 = clamp_0((wavelength_0 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S368 = (U32_min((uint(_S367)), (79U)));
    uint _S369 = 3U * _S368;
    float3  _S370 = make_float3 (SPECTRAL_PRIMARIES_0[_S369], SPECTRAL_PRIMARIES_0[_S369 + 1U], SPECTRAL_PRIMARIES_0[_S369 + 2U]);
    float3  _S371 = make_float3 (SPECTRAL_PRIMARIES_0[_S369 + 3U], SPECTRAL_PRIMARIES_0[_S369 + 4U], SPECTRAL_PRIMARIES_0[_S369 + 5U]);
    return dot_0(rgb_0, _S370 + (_S371 - _S370) * make_float3 (_S367 - float(_S368)));
}

__device__ BSDFMaterial atWavelength(BSDFMaterial material_0, float wavelength_1)
{
    BSDFMaterial at_0 = material_0;
    float _S372 = upsample(material_0.albedo, wavelength_1);
    float3  _S373 = make_float3 (_S372);
    (&at_0)->albedo = _S373;
    float _S374 = upsample(material_0.emissive, wavelength_1);
    float3  _S375 = make_float3 (_S374);
    (&at_0)->emissive = _S375;
    float _S376 = upsample(material_0.absorption, wavelength_1);
    float3  _S377 = make_float3 (_S376);
    (&at_0)->absorption = _S377;
    float _S378 = upsample(material_0.specular_tint, wavelength_1);
    float3  _S379 = make_float3 (_S378);
    (&at_0)->specular_tint = _S379;
    float _S380 = upsample(material_0.translucent, wavelength_1);
    float3  _S381 = make_float3 (_S380);
    (&at_0)->translucent = _S381;
    float _S382 = upsample(material_0.sheen, wavelength_1);
    float3  _S383 = make_float3 (_S382);
    (&at_0)->sheen = _S383;
    float _S384 = upsample(material_0.coat_tint, wavelength_1);
    float3  _S385 = make_float3 (_S384);
    (&at_0)->coat_tint = _S385;
    return at_0;
}

__device__ BSDFMaterial pathMaterial(BSDFMaterial material_1, float wavelength_2)
{
    bool _S386 = wavelength_2 > 0.0f;
    BSDFMaterial at_1;
    if(_S386)
    {
        BSDFMaterial _S387 = atWavelength(material_1, wavelength_2);
        at_1 = _S387;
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
    float _S388 = (F32_max((material_2.roughness), (blur_0)));
    (&rough_0)->roughness = _S388;
    float _S389 = (F32_max((material_2.coat_roughness), (blur_0)));
    (&rough_0)->coat_roughness = _S389;
    return rough_0;
}

static __device__ float3  negate_0(float3  x_11)
{
    return - x_11;
}

static __device__ float sign_0(float e_1)
{
    bool _S390 = e_1 < 0.0f;
    float _S391 = _slang_select(_S390, -1.0f,0.0f);
    bool _S392 = e_1 > 0.0f;
    float _S393 = _slang_select(_S392, 1.0f,_S391);
    return _S393;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S394;
    (&_S394)->tangent = tangent_0;
    (&_S394)->alphas = alphas_0;
    return _S394;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_3, float3  n_i_0)
{
    float3  _S395;
    float _S396 = material_3.roughness;
    float _S397 = _S396 * _S396;
    bool _S398 = (material_3.anisotropy) == 0.0f;
    bool _S399;
    if(_S398)
    {
        _S399 = true;
    }
    else
    {
        _S399 = !(_S397 > 0.0f);
    }
    if(_S399)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    for(;;)
    {
        float3  _S400 = material_3.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_3.tangent));
        bool _S401 = (dot_0(_S400, _S400)) > 0.0f;
        if(_S401)
        {
            float3  _S402 = ((((_S400)) * make_float3(rnorm3df(((_S400)).x, ((_S400)).y, ((_S400)).z))));
            _S395 = _S402;
            break;
        }
        float3  _S403 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
        float3  _S404 = ((((_S403)) * make_float3(rnorm3df(((_S403)).x, ((_S403)).y, ((_S403)).z))));
        _S395 = _S404;
        break;
    }
    float _S405 = 6.28318548202514648f * material_3.anisotropic_rotation;
    float _S406 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_3.anisotropy))))));
    float _S407 = 1.0f / _S406;
    bool _S408 = (material_3.anisotropy) < 0.0f;
    float _S409 = _slang_select(_S408, _S407,_S406);
    return AnisotropicFrame_x24init_0(_S395 * make_float3 ((F32_cos((_S405)))) + cross_0(n_i_0, _S395) * make_float3 ((F32_sin((_S405)))), make_float2 (_S397 / _S409, _S397 * _S409));
}

__device__ float3  anisotropicLocal(float3  w_0, float3  t_3, float3  n_5)
{
    return make_float3 (dot_0(w_0, t_3), dot_0(w_0, cross_0(n_5, t_3)), dot_0(w_0, n_5));
}

static __device__ float unshared_0(float x_12)
{
    return x_12;
}

__device__ float3  sampleGGXVNDF(float3  Ve_0, float alpha_0, float U1_0, float U2_0)
{
    float3  _S410 = make_float3 (alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z);
    float3  _S411 = ((((_S410)) * make_float3(rnorm3df(((_S410)).x, ((_S410)).y, ((_S410)).z))));
    float _S412 = _S411.x;
    float _S413 = _S411.y;
    float _S414 = _S412 * _S412 + _S413 * _S413;
    float3  _S415 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S416 = make_float3 (- _S413, _S412, 0.0f);
    float _S417 = (rsqrtf((_S414)));
    float3  _S418 = _S416 * make_float3 (_S417);
    bool _S419 = _S414 > 0.0f;
    float3  _S420 = _slang_select(_S419, _S418,_S415);
    float3  _S421 = cross_0(_S411, _S420);
    float _S422 = (F32_sqrt((U1_0)));
    float _S423 = 6.28318548202514648f * U2_0;
    float _S424 = _S422 * (F32_cos((_S423)));
    float t2_0 = _S422 * (F32_sin((_S423)));
    float _S425 = 0.5f * (1.0f + _S411.z);
    float t2_1 = (1.0f - _S425) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S424 * _S424)))))) + _S425 * t2_0;
    float3  _S426 = make_float3 (_S424) * _S420 + make_float3 (t2_1) * _S421;
    float _S427 = unshared_0(_S424);
    float _S428 = unshared_0(_S424);
    float3  _S429 = _S426 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S427 * _S428 - t2_1 * t2_1))))))) * _S411;
    float3  _S430 = make_float3 (alpha_0 * _S429.x, alpha_0 * _S429.y, (F32_max((0.0f), (_S429.z))));
    float3  _S431 = ((((_S430)) * make_float3(rnorm3df(((_S430)).x, ((_S430)).y, ((_S430)).z))));
    return _S431;
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_2, float3  n_i_1, float alpha_1, AnisotropicFrame frame_0, uint * random_state_3, uint first_1)
{
    float2  _S432 = drawPair(*random_state_3, first_1);
    bool _S433 = !((frame_0.alphas.x) > 0.0f);
    float3  tangent_1;
    float2  alphas_1;
    if(_S433)
    {
        float3  a_3 = make_float3 (0.0f, 1.0f, 0.0f);
        bool _S434 = (F32_abs((dot_0(n_i_1, a_3)))) > 0.9999847412109375f;
        if(_S434)
        {
            float3  _S435 = make_float3 (1.0f, 0.0f, 0.0f);
            tangent_1 = _S435;
        }
        else
        {
            tangent_1 = a_3;
        }
        float3  _S436 = cross_0(n_i_1, tangent_1);
        float3  _S437 = ((((_S436)) * make_float3(rnorm3df(((_S436)).x, ((_S436)).y, ((_S436)).z))));
        float2  _S438 = make_float2 (alpha_1);
        tangent_1 = _S437;
        alphas_1 = _S438;
    }
    else
    {
        tangent_1 = frame_0.tangent;
        alphas_1 = frame_0.alphas;
    }
    float3  _S439 = anisotropicLocal(v_2, tangent_1, n_i_1);
    float _S440 = alphas_1.x;
    float _S441 = alphas_1.y;
    float3  _S442 = sampleGGXVNDF(make_float3 (_S440 * _S439.x, _S441 * _S439.y, _S439.z), 1.0f, _S432.x, _S432.y);
    float3  _S443 = make_float3 (_S440 * _S442.x, _S441 * _S442.y, _S442.z);
    float3  _S444 = ((((_S443)) * make_float3(rnorm3df(((_S443)).x, ((_S443)).y, ((_S443)).z))));
    return make_float3 (_S444.x) * tangent_1 + make_float3 (_S444.y) * cross_0(n_i_1, tangent_1) + make_float3 (_S444.z) * n_i_1;
}

struct CoatFrame
{
    float3  normal;
    float alpha;
    float ior;
};

static __device__ CoatFrame CoatFrame_x24init_0(float3  normal_3, float alpha_2, float ior_0)
{
    CoatFrame _S445;
    (&_S445)->normal = normal_3;
    (&_S445)->alpha = alpha_2;
    (&_S445)->ior = ior_0;
    return _S445;
}

__device__ __forceinline__ CoatFrame coatFrame(BSDFMaterial material_4, float3  n_6)
{
    CoatFrame _S446 = CoatFrame_x24init_0(make_float3 (0.0f), 0.0f, 0.0f);
    bool _S447 = (material_4.coat) > 0.0f;
    CoatFrame frame_1;
    if(_S447)
    {
        float3  _S448 = material_4.coat_normal;
        bool _S449 = (dot_0(_S448, _S448)) > 0.0f;
        float3  n_c_0;
        if(_S449)
        {
            float3  _S450 = material_4.coat_normal;
            float3  _S451 = ((((_S450)) * make_float3(rnorm3df(((_S450)).x, ((_S450)).y, ((_S450)).z))));
            n_c_0 = _S451;
        }
        else
        {
            n_c_0 = n_6;
        }
        float _S452 = sign_0(dot_0(n_c_0, n_6));
        float _S453 = material_4.coat_roughness;
        CoatFrame _S454 = CoatFrame_x24init_0(n_c_0 * make_float3 (_S452), _S453 * _S453, (F32_max((material_4.coat_ior), (1.00999999046325684f))));
        frame_1 = _S454;
    }
    else
    {
        frame_1 = _S446;
    }
    return frame_1;
}

__device__ __forceinline__ float3  coatHalf(float3  v_3, CoatFrame coat_frame_0, uint random_state_4)
{
    bool _S455 = !((dot_0(coat_frame_0.normal, v_3)) > 0.0f);
    if(_S455)
    {
        return make_float3 (0.0f);
    }
    uint state_2 = random_state_4;
    float3  _S456 = sampleHalfVector(v_3, coat_frame_0.normal, coat_frame_0.alpha, AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f)), &state_2, 1U);
    return _S456;
}

static __device__ Facets Facets_x24init_0(float3  h_0, float3  coat_h_0)
{
    Facets _S457;
    (&_S457)->h = h_0;
    (&_S457)->coat_h = coat_h_0;
    return _S457;
}

__device__ __forceinline__ Facets drawFacets(float3  in_dir_0, float3  n_7, BSDFMaterial material_5, uint random_state_5)
{
    float3  _S458 = negate_0(in_dir_0);
    float _S459 = sign_0(dot_0(n_7, _S458));
    float3  _S460 = n_7 * make_float3 (_S459);
    uint state_3 = random_state_5;
    float _S461 = material_5.roughness;
    float _S462 = _S461 * _S461;
    AnisotropicFrame _S463 = anisotropicFrame(material_5, _S460);
    float3  _S464 = sampleHalfVector(_S458, _S460, _S462, _S463, &state_3, 0U);
    CoatFrame _S465 = coatFrame(material_5, _S460);
    float3  _S466 = coatHalf(_S458, _S465, random_state_5);
    return Facets_x24init_0(_S464, _S466);
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S467;
    (&_S467)->on = on_0;
    (&_S467)->albedo = albedo_0;
    return _S467;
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
__device__ __forceinline__ SheenProfile sheenProfile(float3  v_4, float3  n_i_2, BSDFMaterial material_6)
{
    SheenProfile _S468 = SheenProfile_x24init_0(false, 0.0f);
    float _S469 = rgb_to_greyscale(material_6.sheen);
    bool _S470 = _S469 > 0.0f;
    SheenProfile profile_0;
    if(_S470)
    {
        float _S471 = clamp_0((F32_sqrt(((F32_max((dot_0(n_i_2, v_4)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S472 = (U32_min((uint(_S471)), (22U)));
        float _S473 = (F32_sqrt((0.05000000074505806f)));
        float _S474 = (F32_sqrt((0.00999999977648258f)));
        bool _S475 = (material_6.velvet) > 0.0f;
        float _S476 = _slang_select(_S475, _S474,_S473);
        float _S477 = (clamp_0((F32_sqrt(((F32_max((material_6.sheen_roughness), (0.0f)))))), _S476, 1.0f) - _S476) / (1.0f - _S476) * 23.0f;
        uint _S478 = (U32_min((uint(_S477)), (22U)));
        uint _S479 = _S472 * 24U + _S478;
        float _S480 = _S471 - float(_S472);
        float _S481 = _S477 - float(_S478);
        if(_S475)
        {
            uint _S482 = _S479 + 24U;
            float _S483 = VELVET_ALBEDO_0[_S479] + (VELVET_ALBEDO_0[_S482] - VELVET_ALBEDO_0[_S479]) * _S480;
            uint _S484 = _S479 + 1U;
            float _S485 = VELVET_ALBEDO_0[_S484] + (VELVET_ALBEDO_0[_S482 + 1U] - VELVET_ALBEDO_0[_S484]) * _S480;
            SheenProfile _S486 = SheenProfile_x24init_0(true, _S483 + (_S485 - _S483) * _S481);
            profile_0 = _S486;
        }
        else
        {
            uint _S487 = _S479 + 24U;
            float _S488 = SHEEN_ALBEDO_0[_S479] + (SHEEN_ALBEDO_0[_S487] - SHEEN_ALBEDO_0[_S479]) * _S480;
            uint _S489 = _S479 + 1U;
            float _S490 = SHEEN_ALBEDO_0[_S489] + (SHEEN_ALBEDO_0[_S487 + 1U] - SHEEN_ALBEDO_0[_S489]) * _S480;
            SheenProfile _S491 = SheenProfile_x24init_0(true, (F32_exp((_S488 + (_S490 - _S488) * _S481))));
            profile_0 = _S491;
        }
    }
    else
    {
        profile_0 = _S468;
    }
    return profile_0;
}

static __device__ float3  max_0(float3  x_13, float3  y_3)
{
    float3  result_5;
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
        *_slang_vector_get_element_ptr(&result_5, i_5) = (F32_max((_slang_vector_get_element(x_13, i_5)), (_slang_vector_get_element(y_3, i_5))));
        i_5 = i_5 + int(1);
    }
    return result_5;
}

static __device__ float3  min_1(float3  x_14, float3  y_4)
{
    float3  result_6;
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
        *_slang_vector_get_element_ptr(&result_6, i_6) = (F32_min((_slang_vector_get_element(x_14, i_6)), (_slang_vector_get_element(y_4, i_6))));
        i_6 = i_6 + int(1);
    }
    return result_6;
}

static __device__ float3  clamp_1(float3  x_15, float3  minBound_1, float3  maxBound_1)
{
    return min_1(max_0(x_15, minBound_1), maxBound_1);
}

static __device__ float3  mix_0(float3  e1_0, float3  e2_0, float e3_0)
{
    return e1_0 * make_float3 (1.0f - e3_0) + e2_0 * make_float3 (e3_0);
}

__device__ __forceinline__ float3  coatSeries(CoatFrame coat_frame_1, BSDFMaterial material_7)
{
    float3  _S492 = make_float3 (0.0f);
    bool _S493 = (coat_frame_1.ior) > 0.0f;
    float3  series_0;
    if(_S493)
    {
        float _S494 = coat_frame_1.ior * coat_frame_1.ior;
        float _S495 = _S494 * _S494;
        float _S496 = coat_frame_1.ior - 1.0f;
        float _S497 = coat_frame_1.ior + 1.0f;
        float _S498 = _S494 - 1.0f;
        float _S499 = _S494 + 1.0f;
        float _S500 = _S495 - 1.0f;
        float _S501 = _S499 * _S500;
        float _S502 = 0.5f + _S496 * (3.0f * coat_frame_1.ior + 1.0f) / (6.0f * _S497 * _S497) + _S494 * _S498 * _S498 / (_S499 * _S499 * _S499) * (F32_log((_S496 / _S497))) - 2.0f * _S494 * coat_frame_1.ior * (_S494 + 2.0f * coat_frame_1.ior - 1.0f) / _S501 + 8.0f * _S495 * (_S495 + 1.0f) / (_S501 * _S500) * (F32_log((coat_frame_1.ior)));
        float _S503 = 1.0f - (1.0f - _S502) / _S494;
        float3  _S504 = make_float3 (1.0f) - material_7.albedo;
        float3  _S505 = clamp_1(material_7.albedo + _S504 / make_float3 (21.0f) - (make_float3 (1.0f) - material_7.specular_tint) * (material_7.albedo + _S504 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S492, make_float3 (1.0f));
        float3  _S506 = mix_0(material_7.albedo, _S505, material_7.metallic);
        float3  _S507 = material_7.coat_tint;
        float3  _S508 = _S507 * _S507 * make_float3 (1.0f - _S503) / (make_float3 (1.0f) - _S506 * make_float3 (_S503));
        series_0 = _S508;
    }
    else
    {
        series_0 = _S492;
    }
    return series_0;
}

__device__ __forceinline__ float3  reflectedHalf(float3  in_dir_1, float3  out_dir_0)
{
    float3  _S509 = negate_0(in_dir_1);
    float3  _S510 = _S509 + out_dir_0;
    float3  _S511 = ((((_S510)) * make_float3(rnorm3df(((_S510)).x, ((_S510)).y, ((_S510)).z))));
    return _S511;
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
    float _S512 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S513 = eta_i_0 / eta_o_0 * _S512;
    bool _S514 = _S513 < 1.0f;
    float kr_0;
    if(_S514)
    {
        float _S515 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S513 * _S513))))));
        bool _S516 = eta_i_0 == eta_o_0;
        float _S517 = _slang_select(_S516, cos_theta_0,_S515);
        float _S518 = eta_o_0 * cos_theta_0;
        float _S519 = eta_i_0 * _S517;
        float _S520 = (_S518 - _S519) / (_S518 + _S519);
        float _S521 = eta_i_0 * cos_theta_0;
        float _S522 = eta_o_0 * _S517;
        float _S523 = (_S521 - _S522) / (_S521 + _S522);
        float _S524 = (_S520 * _S520 + _S523 * _S523) / 2.0f;
        kr_0 = _S524;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

static __device__ float3  refract_0(float3  i_7, float3  n_8, float eta_0)
{
    float _S525 = dot_0(n_8, i_7);
    float _S526 = 1.0f - eta_0 * eta_0 * (1.0f - _S525 * _S525);
    if(_S526 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_7 - make_float3 (eta_0 * _S525 + (F32_sqrt((_S526)))) * n_8;
}

static __device__ float3  reflect_0(float3  i_8, float3  n_9)
{
    return i_8 - make_float3 (2.0f * dot_0(n_9, i_8)) * n_9;
}

__device__ float anisotropicG1(float3  w_1, float2  alphas_2)
{
    float _S527 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S527 / (_S527 + length_0(make_float3 (alphas_2.x * w_1.x, alphas_2.y * w_1.y, _S527)));
}

__device__ float smithG1(float alpha_3, float n_dot_x_0)
{
    bool _S528 = !(alpha_3 > 0.0f);
    if(_S528)
    {
        return 1.0f;
    }
    float _S529 = alpha_3 * alpha_3;
    return 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S529 + (1.0f - _S529) * n_dot_x_0 * n_dot_x_0))));
}

__device__ float maskingG1(float3  l_0, float3  n_i_3, float side_0, float alpha_4, AnisotropicFrame frame_2)
{
    bool _S530 = (frame_2.alphas.x) > 0.0f;
    if(_S530)
    {
        float3  _S531 = anisotropicLocal(l_0, frame_2.tangent, n_i_3 * make_float3 (side_0));
        float _S532 = anisotropicG1(_S531, frame_2.alphas);
        return _S532;
    }
    float _S533 = smithG1(alpha_4, (F32_max((side_0 * dot_0(n_i_3, l_0)), (0.0f))));
    return _S533;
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
    HalfTerms_0 _S534;
    (&_S534)->v_dot_h_0 = v_dot_h_1;
    (&_S534)->refracted_1 = refracted_2;
    (&_S534)->F_dielectric_0 = F_dielectric_1;
    (&_S534)->G1_l_0 = G1_l_1;
    return _S534;
}

struct CoatLayer_0
{
    float3  coat_0;
    float3  up_0;
    float3  through_0;
};

static __device__ CoatLayer_0 CoatLayer_x24init_0(float3  coat_1, float3  up_1, float3  through_1)
{
    CoatLayer_0 _S535;
    (&_S535)->coat_0 = coat_1;
    (&_S535)->up_0 = up_1;
    (&_S535)->through_0 = through_1;
    return _S535;
}

__device__ __forceinline__ float coatFresnel(float3  in_dir_2, float3  v_5, float3  coat_h_1, CoatFrame coat_frame_2, float eta_i_1, bool behind_0)
{
    float _S536 = dot_0(coat_frame_2.normal, reflect_0(in_dir_2, coat_h_1));
    float _S537 = (F32_abs((dot_0(v_5, coat_h_1))));
    float _S538 = eta_i_1 / coat_frame_2.ior * (F32_sqrt(((F32_max((1.0f - _S537 * _S537), (0.0f))))));
    float _S539 = (F32_sqrt(((F32_max((1.0f - _S538 * _S538), (0.0f))))));
    float _S540 = _slang_select(behind_0, _S539,_S537);
    float _S541 = _slang_select(behind_0, coat_frame_2.ior,1.0f);
    float _S542 = _slang_select(behind_0, 1.0f,coat_frame_2.ior);
    float _S543 = fresnel(_S540, _S541, _S542);
    float _S544 = smithG1(coat_frame_2.alpha, _S536);
    float _S545 = _S543 * _S544;
    bool _S546 = _S536 > 0.0f;
    float _S547 = _slang_select(_S546, _S545,0.0f);
    return _S547;
}

static __device__ Weights Weights_x24init_0(float v_dot_h_2, float3  refracted_3, float3  F_0, float reflect_weight_0, float3  diffuse_weight_0, float3  refract_weight_0, float p_diffuse_0, float p_reflect_0, float p_refract_0, float p_sheen_velvet_0, float p_toon_0, float3  sheen_0, float3  toon_0, float3  coat_2, float p_coat_0, float translucent_share_0)
{
    Weights _S548;
    (&_S548)->v_dot_h = v_dot_h_2;
    (&_S548)->refracted = refracted_3;
    (&_S548)->F = F_0;
    (&_S548)->reflect_weight = reflect_weight_0;
    (&_S548)->diffuse_weight = diffuse_weight_0;
    (&_S548)->refract_weight = refract_weight_0;
    (&_S548)->p_diffuse = p_diffuse_0;
    (&_S548)->p_reflect = p_reflect_0;
    (&_S548)->p_refract = p_refract_0;
    (&_S548)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S548)->p_toon = p_toon_0;
    (&_S548)->sheen = sheen_0;
    (&_S548)->toon = toon_0;
    (&_S548)->coat = coat_2;
    (&_S548)->p_coat = p_coat_0;
    (&_S548)->translucent_share = translucent_share_0;
    return _S548;
}

static __device__ bool any_0(bool3  x_16)
{
    bool result_7 = false;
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
        if(result_7)
        {
            result_7 = true;
        }
        else
        {
            result_7 = (bool((_slang_vector_get_element(x_16, i_9))));
        }
        i_9 = i_9 + int(1);
    }
    return result_7;
}

__device__ float translucentShare(BSDFMaterial material_8)
{
    float _S549 = rgb_to_greyscale(material_8.translucent);
    float _S550 = rgb_to_greyscale(material_8.albedo);
    float _S551 = _S549 / (_S550 + _S549);
    bool _S552 = _S549 > 0.0f;
    float _S553 = _slang_select(_S552, _S551,0.0f);
    return _S553;
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_3, float3  v_6, float3  n_i_4, float3  h_1, float3  coat_h_2, float3  ggx_n_0, float3  coat_n_0, AnisotropicFrame frame_3, SheenProfile sheen_profile_0, CoatFrame coat_frame_3, float3  coat_series_0, BSDFMaterial material_9, float eta_i_2, float eta_o_1)
{
    float _S554 = (F32_min(((F32_sqrt((material_9.specular_level))) * (F32_abs((eta_i_2 - eta_o_1))) / (eta_i_2 + eta_o_1)), (0.9999847412109375f)));
    float _S555 = _S554 * _S554;
    float _S556 = (1.0f + _S554) / (1.0f - _S554);
    float3  _S557 = make_float3 (1.0f);
    float3  _S558 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  scale_1;
    if(sheen_profile_0.on)
    {
        float _S559 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S560 = make_float3 (1.0f) - material_9.sheen * make_float3 (_S559);
        float _S561 = rgb_to_greyscale(material_9.sheen);
        float _S562 = _S561 * _S559;
        float3  _S563 = material_9.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S562;
        sheen_1 = _S563;
        scale_1 = _S560;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S558;
        scale_1 = _S557;
    }
    float _S564 = (F32_abs((material_9.toon.x)));
    bool _S565 = _S564 > 0.0f;
    float toon_component_0;
    float3  toon_1;
    if(_S565)
    {
        float _S566 = (F32_min((_S564), (1.0f)));
        float3  scale_2 = scale_1 * make_float3 (1.0f - _S566);
        float _S567 = rgb_to_greyscale(material_9.albedo);
        float _S568 = _S566 * _S567;
        float3  _S569 = make_float3 (_S566) * material_9.albedo;
        toon_component_0 = _S568;
        toon_1 = _S569;
        scale_1 = scale_2;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S558;
    }
    bool _S570 = (material_9.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S570)
    {
        float _S571 = frame_3.alphas.x;
        float _S572 = (F32_sqrt(((F32_min((_S571), (frame_3.alphas.y))))));
        bool _S573 = _S571 > 0.0f;
        float _S574 = _slang_select(_S573, _S572,material_9.roughness);
        float _S575 = _S574 * _S574;
        float _S576 = (F32_pow((_S575), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S575) / (1.0f + 1.28094995021820068f * _S575);
        bool _S577 = _S575 > 0.0f;
        float _S578 = _slang_select(_S577, _S576,0.0f);
        float _S579 = clamp_0(dot_0(n_i_4, v_6), 0.0f, 1.0f);
        float _S580 = _S575 * _S574;
        float _S581 = (F32_min((1.00064504146575928f - _S574 * (0.00375499995425344f + _S579 * (-0.04133399948477745f + _S579 * (-0.90938502550125122f + _S579 * 0.35275399684906006f))) - _S575 * (0.27602800726890564f + _S579 * (1.27023398876190186f + _S579 * 0.04740000143647194f)) - _S580 * (0.31452900171279907f - _S579 * 0.34830701351165771f) + _S580 * _S574 * 0.27229699492454529f), (1.0f)));
        float3  _S582 = make_float3 (1.0f) - material_9.albedo;
        float3  _S583 = clamp_1(material_9.albedo + _S582 / make_float3 (21.0f) - (make_float3 (1.0f) - material_9.specular_tint) * (material_9.albedo + _S582 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S558, _S557);
        float3  _S584 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - _S583 * make_float3 (_S578)), make_float3 (1.0f / (F32_max((_S581), (0.0000152587890625f)))));
        rebounce_0 = _S584;
    }
    else
    {
        rebounce_0 = _S557;
    }
    float _S585 = dot_0(h_1, v_6);
    float _S586 = (F32_abs((_S585)));
    bool _S587 = eta_i_2 > eta_o_1;
    float _S588 = _slang_select(_S587, _S556,1.0f);
    float _S589 = _slang_select(_S587, 1.0f,_S556);
    float _S590 = fresnel(_S586, _S588, _S589);
    float _S591 = eta_i_2 * eta_i_2;
    float _S592 = eta_o_1 * eta_o_1;
    bool _S593 = (_S591 * (1.0f - _S585 * _S585)) >= _S592;
    float3  _S594 = material_9.specular_tint * make_float3 (_S555);
    float3  _S595 = make_float3 (1.0f) - _S594;
    float _S596 = 1.0f - _S555;
    float3  _S597 = _S594 + _S595 * make_float3 (_S590 - _S555) / make_float3 (_S596);
    float3  _S598 = _slang_select(_S593, _S557,_S597);
    bool _S599 = (material_9.transmission) > 0.0f;
    bool _S600;
    if(_S599)
    {
        _S600 = !_S593;
    }
    else
    {
        _S600 = false;
    }
    float3  refracted_4;
    if(_S600)
    {
        float _S601 = eta_i_2 / eta_o_1;
        float3  _S602 = refract_0(in_dir_3, h_1, _S601);
        float3  _S603 = ((((_S602)) * make_float3(rnorm3df(((_S602)).x, ((_S602)).y, ((_S602)).z))));
        refracted_4 = _S603;
    }
    else
    {
        refracted_4 = _S558;
    }
    float _S604 = 1.0f - material_9.metallic;
    float _S605 = (1.0f - material_9.transmission) * _S604;
    bool _S606 = _S605 > 0.0f;
    float G1_l_2;
    if(_S606)
    {
        float _S607 = material_9.roughness;
        float _S608 = maskingG1(reflect_0(in_dir_3, h_1), n_i_4, 1.0f, _S607 * _S607, frame_3);
        G1_l_2 = _S608;
    }
    else
    {
        G1_l_2 = 0.0f;
    }
    HalfTerms_0 _S609 = HalfTerms_x24init_0(_S585, refracted_4, _S598, G1_l_2);
    CoatLayer_0 _S610 = CoatLayer_x24init_0(_S558, _S557, _S557);
    bool _S611 = (dot_0(coat_h_2, coat_h_2)) > 0.0f;
    CoatLayer_0 layer_0;
    if(_S611)
    {
        float _S612 = coatFresnel(in_dir_3, v_6, coat_h_2, coat_frame_3, eta_i_2, _S587);
        float _S613 = material_9.coat * _S612;
        float3  _S614 = material_9.coat_tint;
        float3  _S615 = _S614 * _S614;
        float3  _S616 = _slang_select(_S587, _S615,_S557);
        float3  _S617 = make_float3 (_S613) * _S616;
        float _S618 = 1.0f - _S612;
        bool _S619 = !_S587;
        float3  _S620 = _slang_select(_S619, coat_series_0,_S557);
        float3  _S621 = mix_0(_S557, make_float3 (_S618) * _S620, material_9.coat);
        float3  _S622 = mix_0(_S557, make_float3 (_S618) * material_9.coat_tint, material_9.coat);
        CoatLayer_0 _S623 = CoatLayer_x24init_0(_S617, _S621, _S622);
        layer_0 = _S623;
    }
    else
    {
        layer_0 = _S610;
    }
    float3  _S624 = scale_1 * layer_0.coat_0;
    float _S625 = rgb_to_greyscale(_S624);
    float3  F_metal_0;
    if(_S570)
    {
        float _S626 = (F32_min(((F32_abs((_S609.v_dot_h_0)))), (1.0f)));
        float _S627 = 1.0f - _S626;
        float _S628 = _S627 * _S627;
        float3  _S629 = make_float3 (1.0f) - material_9.albedo;
        float3  _S630 = material_9.albedo + _S629 * make_float3 (0.46266436576843262f);
        float3  _S631 = clamp_1(material_9.albedo + _S629 * make_float3 (_S628) * make_float3 (_S628) * make_float3 (_S627) - (make_float3 (1.0f) - material_9.specular_tint) * _S630 * make_float3 (_S626) * make_float3 (_S628) * make_float3 (_S628) * make_float3 (_S628) * make_float3 (17.65138435363769531f), _S558, _S557);
        F_metal_0 = _S631;
    }
    else
    {
        F_metal_0 = _S558;
    }
    float3  _S632 = mix_0(_S609.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
    CoatLayer_0 _S633 = layer_0;
    float3  F_1 = _S632 * scale_1 * layer_0.up_0;
    float _S634 = rgb_to_greyscale(F_1);
    float3  _S635 = make_float3 (_S605) * (make_float3 (1.0f) - _S609.F_dielectric_0 * make_float3 (_S609.G1_l_0)) * scale_1;
    float3  _S636 = _S635 * _S633.up_0;
    float _S637 = material_9.transmission * _S604;
    float3  _S638 = make_float3 (_S637) * (make_float3 (1.0f) - _S609.F_dielectric_0) * scale_1;
    CoatLayer_0 _S639 = layer_0;
    float3  _S640 = _S638 * layer_0.through_0;
    float _S641 = (F32_max((_S634), (0.0f)));
    float _S642 = rgb_to_greyscale(_S636);
    float _S643 = (F32_max((_S642), (0.0f)));
    float _S644 = rgb_to_greyscale(_S640);
    float _S645 = length_0(_S609.refracted_1);
    float _S646 = sign_0(_S645);
    float _S647 = (F32_max((_S644 * _S646), (0.0f)));
    float _S648 = _S641 + _S643 + _S647 + toon_component_0 + _S625;
    float _S649 = (F32_min((sheen_component_0), (1.0f)));
    bool _S650 = sheen_component_0 > 0.0f;
    if(_S650)
    {
        _S600 = !(_S648 > 0.0f);
    }
    else
    {
        _S600 = false;
    }
    float _S651 = _slang_select(_S600, 1.0f,_S649);
    float _S652 = (1.0f - _S651) / (F32_max((_S648), (0.0000152587890625f)));
    float _S653 = _S643 * _S652;
    float _S654 = _S641 * _S652;
    float _S655 = _S647 * _S652;
    Weights _S656 = Weights_x24init_0(_S609.v_dot_h_0, _S609.refracted_1, F_1, 1.0f, _S636, _S640, _S653, _S654, _S655, _S651, toon_component_0 * _S652, sheen_1, toon_1, _S624, _S625 * _S652, 0.0f);
    bool _S657 = any_0(ggx_n_0 != h_1);
    Weights leaving_0;
    if(_S657)
    {
        float _S658 = dot_0(ggx_n_0, v_6);
        float _S659 = (F32_abs((_S658)));
        float _S660 = _slang_select(_S587, _S556,1.0f);
        float _S661 = _slang_select(_S587, 1.0f,_S556);
        float _S662 = fresnel(_S659, _S660, _S661);
        bool _S663 = (_S591 * (1.0f - _S658 * _S658)) >= _S592;
        float3  _S664 = _S594 + _S595 * make_float3 (_S662 - _S555) / make_float3 (_S596);
        float3  _S665 = _slang_select(_S663, _S557,_S664);
        if(_S599)
        {
            _S600 = !_S663;
        }
        else
        {
            _S600 = false;
        }
        if(_S600)
        {
            float _S666 = eta_i_2 / eta_o_1;
            float3  _S667 = refract_0(in_dir_3, ggx_n_0, _S666);
            float3  _S668 = ((((_S667)) * make_float3(rnorm3df(((_S667)).x, ((_S667)).y, ((_S667)).z))));
            refracted_4 = _S668;
        }
        else
        {
            refracted_4 = _S558;
        }
        if(_S606)
        {
            float _S669 = material_9.roughness;
            float _S670 = maskingG1(reflect_0(in_dir_3, ggx_n_0), n_i_4, 1.0f, _S669 * _S669, frame_3);
            G1_l_2 = _S670;
        }
        else
        {
            G1_l_2 = 0.0f;
        }
        HalfTerms_0 _S671 = HalfTerms_x24init_0(_S658, refracted_4, _S665, G1_l_2);
        float _S672 = rgb_to_greyscale(_S624);
        if(_S570)
        {
            float _S673 = (F32_min(((F32_abs((_S671.v_dot_h_0)))), (1.0f)));
            float _S674 = 1.0f - _S673;
            float _S675 = _S674 * _S674;
            float3  _S676 = make_float3 (1.0f) - material_9.albedo;
            float3  _S677 = material_9.albedo + _S676 * make_float3 (0.46266436576843262f);
            float3  _S678 = clamp_1(material_9.albedo + _S676 * make_float3 (_S675) * make_float3 (_S675) * make_float3 (_S674) - (make_float3 (1.0f) - material_9.specular_tint) * _S677 * make_float3 (_S673) * make_float3 (_S675) * make_float3 (_S675) * make_float3 (_S675) * make_float3 (17.65138435363769531f), _S558, _S557);
            F_metal_0 = _S678;
        }
        else
        {
            F_metal_0 = _S558;
        }
        float3  _S679 = mix_0(_S671.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
        float3  F_2 = _S679 * scale_1 * _S633.up_0;
        float _S680 = rgb_to_greyscale(F_2);
        float3  _S681 = make_float3 (_S605) * (make_float3 (1.0f) - _S671.F_dielectric_0 * make_float3 (_S671.G1_l_0)) * scale_1 * _S633.up_0;
        float3  _S682 = make_float3 (_S637) * (make_float3 (1.0f) - _S671.F_dielectric_0) * scale_1 * _S639.through_0;
        float _S683 = (F32_max((_S680), (0.0f)));
        float _S684 = rgb_to_greyscale(_S681);
        float _S685 = (F32_max((_S684), (0.0f)));
        float _S686 = rgb_to_greyscale(_S682);
        float _S687 = sign_0(length_0(_S671.refracted_1));
        float _S688 = (F32_max((_S686 * _S687), (0.0f)));
        float _S689 = _S683 + _S685 + _S688 + toon_component_0 + _S672;
        if(_S650)
        {
            _S600 = !(_S689 > 0.0f);
        }
        else
        {
            _S600 = false;
        }
        float _S690 = _slang_select(_S600, 1.0f,_S649);
        float _S691 = (1.0f - _S690) / (F32_max((_S689), (0.0000152587890625f)));
        float _S692 = _S685 * _S691;
        float _S693 = _S683 * _S691;
        float _S694 = _S688 * _S691;
        Weights _S695 = Weights_x24init_0(_S671.v_dot_h_0, _S671.refracted_1, F_2, 1.0f, _S681, _S682, _S692, _S693, _S694, _S690, toon_component_0 * _S691, sheen_1, toon_1, _S624, _S672 * _S691, 0.0f);
        leaving_0 = _S695;
    }
    else
    {
        leaving_0 = _S656;
    }
    bool _S696 = any_0(coat_n_0 != coat_h_2);
    if(_S696)
    {
        _S600 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
    }
    else
    {
        _S600 = false;
    }
    Weights coated_0;
    if(_S600)
    {
        bool _S697 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
        if(_S697)
        {
            float _S698 = coatFresnel(in_dir_3, v_6, coat_n_0, coat_frame_3, eta_i_2, _S587);
            float _S699 = material_9.coat * _S698;
            float3  _S700 = material_9.coat_tint;
            float3  _S701 = _S700 * _S700;
            float3  _S702 = _slang_select(_S587, _S701,_S557);
            float3  _S703 = make_float3 (_S699) * _S702;
            float _S704 = 1.0f - _S698;
            bool _S705 = !_S587;
            float3  _S706 = _slang_select(_S705, coat_series_0,_S557);
            float3  _S707 = mix_0(_S557, make_float3 (_S704) * _S706, material_9.coat);
            float3  _S708 = mix_0(_S557, make_float3 (_S704) * material_9.coat_tint, material_9.coat);
            CoatLayer_0 _S709 = CoatLayer_x24init_0(_S703, _S707, _S708);
            layer_0 = _S709;
        }
        else
        {
            layer_0 = _S610;
        }
        float3  _S710 = scale_1 * layer_0.coat_0;
        float _S711 = rgb_to_greyscale(_S710);
        if(_S570)
        {
            float _S712 = (F32_min(((F32_abs((_S609.v_dot_h_0)))), (1.0f)));
            float _S713 = 1.0f - _S712;
            float _S714 = _S713 * _S713;
            float3  _S715 = make_float3 (1.0f) - material_9.albedo;
            float3  _S716 = material_9.albedo + _S715 * make_float3 (0.46266436576843262f);
            float3  _S717 = clamp_1(material_9.albedo + _S715 * make_float3 (_S714) * make_float3 (_S714) * make_float3 (_S713) - (make_float3 (1.0f) - material_9.specular_tint) * _S716 * make_float3 (_S712) * make_float3 (_S714) * make_float3 (_S714) * make_float3 (_S714) * make_float3 (17.65138435363769531f), _S558, _S557);
            F_metal_0 = _S717;
        }
        else
        {
            F_metal_0 = _S558;
        }
        float3  _S718 = mix_0(_S609.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
        CoatLayer_0 _S719 = layer_0;
        float3  F_3 = _S718 * scale_1 * layer_0.up_0;
        float _S720 = rgb_to_greyscale(F_3);
        float3  _S721 = _S635 * _S719.up_0;
        float3  _S722 = _S638 * layer_0.through_0;
        float _S723 = (F32_max((_S720), (0.0f)));
        float _S724 = rgb_to_greyscale(_S721);
        float _S725 = (F32_max((_S724), (0.0f)));
        float _S726 = rgb_to_greyscale(_S722);
        float _S727 = sign_0(_S645);
        float _S728 = (F32_max((_S726 * _S727), (0.0f)));
        float _S729 = _S723 + _S725 + _S728 + toon_component_0 + _S711;
        if(_S650)
        {
            _S600 = !(_S729 > 0.0f);
        }
        else
        {
            _S600 = false;
        }
        float _S730 = _slang_select(_S600, 1.0f,_S649);
        float _S731 = (1.0f - _S730) / (F32_max((_S729), (0.0000152587890625f)));
        float _S732 = _S725 * _S731;
        float _S733 = _S723 * _S731;
        float _S734 = _S728 * _S731;
        Weights _S735 = Weights_x24init_0(_S609.v_dot_h_0, _S609.refracted_1, F_3, 1.0f, _S721, _S722, _S732, _S733, _S734, _S730, toon_component_0 * _S731, sheen_1, toon_1, _S710, _S711 * _S731, 0.0f);
        coated_0 = _S735;
    }
    else
    {
        coated_0 = _S656;
    }
    float _S736 = translucentShare(material_9);
    return Weights_x24init_0(leaving_0.v_dot_h, leaving_0.refracted, leaving_0.F, leaving_0.reflect_weight, _S656.diffuse_weight, leaving_0.refract_weight, _S656.p_diffuse, leaving_0.p_reflect, leaving_0.p_refract, _S656.p_sheen_velvet, _S656.p_toon, sheen_1, toon_1, coated_0.coat, coated_0.p_coat, _S736);
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_10, Weights w_2)
{
    float _S737 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S738 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S739 = 1.0f - w_2.translucent_share;
    bool _S740 = n_i_dot_l_0 < 0.0f;
    float _S741 = _slang_select(_S740, w_2.translucent_share,_S739);
    float _S742 = _S738 * _S741;
    bool _S743 = (w_2.translucent_share) > 0.0f;
    float _S744 = _slang_select(_S743, _S742,_S737);
    bool _S745 = n_i_dot_v_0 > 0.0f;
    float _S746 = _slang_select(_S745, _S744,0.0f);
    return _S746;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_1, float3  n_i_5, BSDFMaterial material_11, Weights w_3)
{
    bool _S747 = (dot_0(n_i_5, l_1)) < 0.0f;
    float3  _S748 = _slang_select(_S747, material_11.translucent,material_11.albedo);
    float _S749 = 1.0f - w_3.translucent_share;
    float _S750 = _slang_select(_S747, w_3.translucent_share,_S749);
    float3  _S751 = _S748 / make_float3 (_S750);
    bool _S752 = (w_3.translucent_share) > 0.0f;
    float3  _S753 = _slang_select(_S752, _S751,material_11.albedo);
    return w_3.diffuse_weight * _S753 / make_float3 (w_3.p_diffuse);
}

__device__ float anisotropicD(float3  h_2, float2  alphas_3)
{
    float _S754 = alphas_3.x;
    float _S755 = h_2.x / _S754;
    float _S756 = alphas_3.y;
    float _S757 = h_2.y / _S756;
    float _S758 = h_2.z;
    float _S759 = _S755 * _S755 + _S757 * _S757 + _S758 * _S758;
    return 1.0f / (F32_max((3.14159274101257324f * _S754 * _S756 * _S759 * _S759), (1.17549435082228751e-38f)));
}

__device__ float trowbridgeReitz(float alpha_5, float n_dot_h_0)
{
    float _S760 = alpha_5 * alpha_5;
    float _S761 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S760 * n_dot_h_0 * n_dot_h_0;
    return _S760 / (F32_max((3.14159274101257324f * _S761 * _S761), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_7, float3  h_3, float3  n_i_6, float n_i_dot_v_1, float alpha_6, AnisotropicFrame frame_4, float v_dot_h_3)
{
    float _S762 = dot_0(n_i_6, h_3);
    bool _S763 = (frame_4.alphas.x) > 0.0f;
    bool _S764;
    if(_S763)
    {
        float3  _S765 = anisotropicLocal(v_7, frame_4.tangent, n_i_6);
        float _S766 = anisotropicG1(_S765, frame_4.alphas);
        float3  _S767 = anisotropicLocal(h_3, frame_4.tangent, n_i_6);
        float _S768 = anisotropicD(_S767, frame_4.alphas);
        float _S769 = _S766 * _S768;
        float _S770 = _S769 * v_dot_h_3 / n_i_dot_v_1;
        bool _S771 = v_dot_h_3 > 0.0f;
        if(_S771)
        {
            _S764 = _S762 > 0.0f;
        }
        else
        {
            _S764 = false;
        }
        if(_S764)
        {
            _S764 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S764 = false;
        }
        float _S772 = _slang_select(_S764, _S770,0.0f);
        return _S772;
    }
    float _S773 = smithG1(alpha_6, n_i_dot_v_1);
    float _S774 = _S773 * v_dot_h_3;
    float _S775 = trowbridgeReitz(alpha_6, _S762);
    float _S776 = _S774 * _S775 / n_i_dot_v_1;
    bool _S777 = alpha_6 > 0.0f;
    if(_S777)
    {
        _S764 = v_dot_h_3 > 0.0f;
    }
    else
    {
        _S764 = false;
    }
    if(_S764)
    {
        _S764 = _S762 > 0.0f;
    }
    else
    {
        _S764 = false;
    }
    if(_S764)
    {
        _S764 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S764 = false;
    }
    float _S778 = _slang_select(_S764, _S776,0.0f);
    return _S778;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_0, Weights w_4, float eta_i_3, float eta_o_2)
{
    float _S779 = eta_i_3 * w_4.v_dot_h + eta_o_2 * l_dot_h_0;
    float _S780 = w_4.p_refract * pdf_h_0 * eta_o_2 * eta_o_2 * (F32_abs((l_dot_h_0))) / (_S779 * _S779);
    bool _S781 = eta_i_3 != eta_o_2;
    bool _S782;
    if(_S781)
    {
        _S782 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S782 = false;
    }
    float _S783 = _slang_select(_S782, _S780,0.0f);
    return _S783;
}

static __device__ float3  sqrt_1(float3  x_17)
{
    float3  result_8;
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
        *_slang_vector_get_element_ptr(&result_8, i_10) = (F32_sqrt((_slang_vector_get_element(x_17, i_10))));
        i_10 = i_10 + int(1);
    }
    return result_8;
}

__device__ __forceinline__ float3  refractBSDF(float G1_l_3, BSDFMaterial material_12, Weights w_5)
{
    bool _S784 = (material_12.ior) == 1.0f;
    float _S785 = _slang_select(_S784, 1.0f,G1_l_3);
    return w_5.refract_weight * make_float3 (_S785) * sqrt_1(material_12.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_1, Weights w_6)
{
    float _S786 = w_6.p_reflect * pdf_h_1 / (4.0f * w_6.v_dot_h);
    bool _S787 = pdf_h_1 > 0.0f;
    float _S788 = _slang_select(_S787, _S786,0.0f);
    return _S788;
}

__device__ __forceinline__ float3  reflectBSDF(float G1_l_4, Weights w_7)
{
    float3  _S789 = make_float3 (0.0f);
    float3  _S790 = make_float3 (w_7.reflect_weight * G1_l_4) * w_7.F / make_float3 (w_7.p_reflect);
    bool _S791 = (w_7.p_reflect) > 0.0f;
    float3  _S792 = _slang_select(_S791, _S790,_S789);
    return _S792;
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_8)
{
    float _S793 = w_8.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S794 = n_i_dot_l_1 > 0.0f;
    bool _S795;
    if(_S794)
    {
        _S795 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S795 = false;
    }
    float _S796 = _slang_select(_S795, _S793,0.0f);
    return _S796;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_8, float3  h_4, float3  n_i_7, BSDFMaterial material_13, Weights w_9)
{
    float _S797 = dot_0(n_i_7, h_4);
    float _S798 = (F32_max((dot_0(n_i_7, l_2)), (0.0f)));
    float _S799 = (F32_max((dot_0(n_i_7, v_8)), (0.0f)));
    bool _S800 = (material_13.velvet) > 0.0f;
    float f_0;
    if(_S800)
    {
        float _S801 = (F32_max((material_13.sheen_roughness), (0.00999999977648258f)));
        float _S802 = _S801 * _S801;
        float _S803 = (F32_max((1.0f - _S797 * _S797), (0.0000152587890625f)));
        float _S804 = (F32_exp((- _S797 * _S797 / (_S803 * _S802)))) / (3.14159274101257324f * _S802 * _S803 * _S803) * (F32_min((1.0f), (2.0f * _S797 * (F32_min((_S798), (_S799))) / (F32_max(((F32_abs((dot_0(h_4, v_8))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S798 * _S799), (0.0000152587890625f)));
        f_0 = _S804;
    }
    else
    {
        float _S805 = 1.0f / (F32_max((material_13.sheen_roughness), (0.05000000074505806f)));
        float _S806 = (2.0f + _S805) * (F32_pow(((F32_max((1.0f - _S797 * _S797), (0.0f)))), (0.5f * _S805))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S798 + _S799 - _S798 * _S799)), (0.0000152587890625f)));
        f_0 = _S806;
    }
    return w_9.sheen * make_float3 (f_0 * _S798 * 2.0f * 3.14159274101257324f / w_9.p_sheen_velvet);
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

__device__ __forceinline__ float toonP(float t_4, float a_4, float s_1)
{
    float _S807 = (F32_max((1.0f - (t_4 - a_4) / (F32_max((s_1), (0.0000152587890625f)))), (0.0f)));
    bool _S808 = t_4 < a_4;
    float _S809 = _slang_select(_S808, 1.0f,_S807);
    return _S809;
}

__device__ __forceinline__ float toonIntegral(float t_5, float a_5, float s_2, bool glossy_0)
{
    float _S810 = (F32_min((t_5), (a_5)));
    float _S811 = (F32_sin((_S810)));
    float _S812 = _S811 * _S811 / 2.0f;
    float _S813 = 1.0f - (F32_cos((_S810)));
    float _S814 = _slang_select(glossy_0, _S813,_S812);
    bool _S815 = t_5 > a_5;
    bool _S816;
    if(_S815)
    {
        _S816 = s_2 > 0.0f;
    }
    else
    {
        _S816 = false;
    }
    float integral_0;
    if(_S816)
    {
        if(glossy_0)
        {
            float _S817 = (F32_cos((a_5)));
            float _S818 = (F32_cos((t_5)));
            float integral_1 = _S814 + ((1.0f + a_5 / s_2) * (_S817 - _S818) - ((F32_sin((t_5))) - t_5 * _S818 - ((F32_sin((a_5))) - a_5 * _S817)) / s_2);
            integral_0 = integral_1;
        }
        else
        {
            float _S819 = 2.0f * a_5;
            float _S820 = (F32_cos((_S819)));
            float _S821 = 2.0f * t_5;
            float _S822 = (F32_cos((_S821)));
            float integral_2 = _S814 + ((1.0f + a_5 / s_2) * (_S820 - _S822) / 4.0f - ((F32_sin((_S821))) / 8.0f - t_5 * _S822 / 4.0f - ((F32_sin((_S819))) / 8.0f - a_5 * _S820 / 4.0f)) / s_2);
            integral_0 = integral_2;
        }
    }
    else
    {
        integral_0 = _S814;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_6, float s_3, float b_1, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S823;
    (&_S823)->glossy = glossy_1;
    (&_S823)->a = a_6;
    (&_S823)->s = s_3;
    (&_S823)->b = b_1;
    (&_S823)->norm = norm_0;
    (&_S823)->view = view_0;
    (&_S823)->axis = axis_0;
    return _S823;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_9, float3  n_i_8, BSDFMaterial material_14)
{
    float _S824 = material_14.toon.x;
    bool _S825 = _S824 < 0.0f;
    float _S826 = clamp_0(material_14.toon.y / _S824, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S827 = clamp_0(material_14.toon.z / _S824, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S828 = (F32_min((_S826 + _S827), (1.57079637050628662f)));
    float _S829 = dot_0(n_i_8, v_9);
    float _S830 = toonP((F32_acos(((F32_min((_S829), (1.0f)))))), _S826, _S827);
    float3  axis_1;
    if(_S825)
    {
        float3  _S831 = make_float3 (2.0f * _S829) * n_i_8 - v_9;
        float3  _S832 = ((((_S831)) * make_float3(rnorm3df(((_S831)).x, ((_S831)).y, ((_S831)).z))));
        axis_1 = _S832;
    }
    else
    {
        axis_1 = n_i_8;
    }
    float _S833 = toonIntegral(_S828, _S826, _S827, _S825);
    return ToonProfile_x24init_0(_S825, _S826, _S827, _S828, 6.28318548202514648f * _S833, _S830, axis_1);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_9, ToonProfile profile_1, Weights w_10)
{
    float _S834 = dot_0(n_i_9, l_3);
    float _S835 = dot_0(l_3, profile_1.axis);
    float _S836 = _slang_select(profile_1.glossy, _S835,_S834);
    float _S837 = (F32_acos((clamp_0(_S836, -1.0f, 1.0f))));
    float _S838 = toonP(_S837, profile_1.a, profile_1.s);
    float _S839 = w_10.p_toon * _S838;
    float _S840 = _slang_select(profile_1.glossy, 1.0f,_S834);
    float _S841 = _S839 * _S840 / profile_1.norm;
    bool _S842;
    if(profile_1.glossy)
    {
        _S842 = true;
    }
    else
    {
        _S842 = _S834 > 0.0f;
    }
    float _S843 = _slang_select(_S842, _S841,0.0f);
    return _S843;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_10, ToonProfile profile_2, Weights w_11)
{
    float _S844 = (F32_max((dot_0(n_i_10, l_4)), (0.0f)));
    float _S845 = _slang_select(profile_2.glossy, _S844,profile_2.view);
    return w_11.toon * make_float3 (_S845) / make_float3 (w_11.p_toon);
}

__device__ __forceinline__ float coatPDF(float3  v_10, float3  coat_h_3, CoatFrame coat_frame_4, Weights w_12)
{
    bool _S846 = !((coat_frame_4.alpha) > 0.0f);
    if(_S846)
    {
        return 0.0f;
    }
    float _S847 = dot_0(coat_frame_4.normal, v_10);
    float _S848 = smithG1(coat_frame_4.alpha, _S847);
    float _S849 = trowbridgeReitz(coat_frame_4.alpha, dot_0(coat_frame_4.normal, coat_h_3));
    return w_12.p_coat * (_S848 * _S849 / (4.0f * _S847));
}

__device__ __forceinline__ float3  coatBSDF(Weights w_13)
{
    return w_13.coat / make_float3 (w_13.p_coat);
}

__device__ __forceinline__ void BSDF(float3  in_dir_4, float3  out_dir_1, float3  n_10, BSDFMaterial material_15, float eta_i_4, float eta_o_3, bool refracted_5, Facets facets_0, FixedArray<float3 , 6>  * throughputs_0, FixedArray<float, 6>  * pdfs_0)
{
    float3  _S850 = negate_0(in_dir_4);
    float _S851 = dot_0(n_10, _S850);
    float _S852 = sign_0(_S851);
    float3  _S853 = n_10 * make_float3 (_S852);
    float _S854 = dot_0(_S853, out_dir_1);
    float _S855 = material_15.roughness;
    float _S856 = _S855 * _S855;
    AnisotropicFrame _S857 = anisotropicFrame(material_15, _S853);
    SheenProfile _S858 = sheenProfile(_S850, _S853, material_15);
    CoatFrame _S859 = coatFrame(material_15, _S853);
    float3  _S860 = coatSeries(_S859, material_15);
    float _S861 = rgb_to_greyscale(material_15.translucent);
    bool _S862 = _S861 > 0.0f;
    bool _S863 = (dot_0(n_10, out_dir_1) * _S851) < 0.0f;
    bool _S864 = (F32_abs((material_15.toon.x))) > 0.0f;
    float3  _S865 = facets_0.coat_h;
    bool _S866 = (dot_0(_S865, _S865)) > 0.0f;
    bool _S867;
    if(_S862)
    {
        _S867 = _S863;
    }
    else
    {
        _S867 = false;
    }
    bool _S868 = _S867 == refracted_5;
    bool _S869 = !refracted_5;
    if(_S869)
    {
        _S867 = _S864;
    }
    else
    {
        _S867 = false;
    }
    bool _S870;
    if(_S869)
    {
        _S870 = _S866;
    }
    else
    {
        _S870 = false;
    }
    float3  _S871 = make_float3 (0.0f);
    float3  ggx_n_1;
    if(refracted_5)
    {
        float3  _S872 = negate_0(make_float3 (eta_i_4) * _S850 + make_float3 (eta_o_3) * out_dir_1);
        float3  _S873 = ((((_S872)) * make_float3(rnorm3df(((_S872)).x, ((_S872)).y, ((_S872)).z))));
        float _S874 = sign_0(dot_0(_S873, _S853));
        float3  _S875 = _S873 * make_float3 (_S874);
        ggx_n_1 = _S875;
    }
    else
    {
        float3  _S876 = reflectedHalf(in_dir_4, out_dir_1);
        ggx_n_1 = _S876;
    }
    float3  _S877 = _slang_select(_S870, ggx_n_1,_S871);
    Weights _S878 = lobeWeights(in_dir_4, _S850, _S853, facets_0.h, facets_0.coat_h, ggx_n_1, _S877, _S857, _S858, _S859, _S860, material_15, eta_i_4, eta_o_3);
    FixedArray<float3 , 6>  _S879 = { { _S871, _S871, _S871, _S871, _S871, _S871 } };
    (*throughputs_0)[int(0)] = _S871;
    (*throughputs_0)[int(1)] = _S871;
    (*throughputs_0)[int(2)] = _S871;
    (*throughputs_0)[int(3)] = _S871;
    (*throughputs_0)[int(4)] = _S871;
    (*throughputs_0)[int(5)] = _S871;
    FixedArray<float, 6>  _S880 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
    (*pdfs_0)[int(0)] = 0.0f;
    (*pdfs_0)[int(1)] = 0.0f;
    (*pdfs_0)[int(2)] = 0.0f;
    (*pdfs_0)[int(3)] = 0.0f;
    (*pdfs_0)[int(4)] = 0.0f;
    (*pdfs_0)[int(5)] = 0.0f;
    bool _S881;
    if(_S868)
    {
        _S881 = (_S878.p_diffuse) > 0.0f;
    }
    else
    {
        _S881 = false;
    }
    if(_S881)
    {
        float _S882 = diffusePDF(_S854, (F32_abs((_S851))), material_15, _S878);
        (*pdfs_0)[int(0)] = _S882;
        float3  _S883 = diffuseBSDF(out_dir_1, _S853, material_15, _S878);
        (*throughputs_0)[int(0)] = _S883;
    }
    float _S884 = _slang_select(refracted_5, _S878.p_refract,_S878.p_reflect);
    bool _S885 = _S884 > 0.0f;
    if(_S885)
    {
        float _S886 = vndfPDF(_S850, ggx_n_1, _S853, (F32_abs((_S851))), _S856, _S857, _S878.v_dot_h);
        if(refracted_5)
        {
            float _S887 = refractPDF(dot_0(out_dir_1, ggx_n_1), _S886, _S878, eta_i_4, eta_o_3);
            (*pdfs_0)[int(1)] = _S887;
            float _S888 = maskingG1(out_dir_1, _S853, -1.0f, _S856, _S857);
            float3  _S889 = refractBSDF(_S888, material_15, _S878);
            (*throughputs_0)[int(1)] = _S889;
        }
        else
        {
            float _S890 = reflectPDF(_S886, _S878);
            (*pdfs_0)[int(2)] = _S890;
            float _S891 = maskingG1(out_dir_1, _S853, 1.0f, _S856, _S857);
            float3  _S892 = reflectBSDF(_S891, _S878);
            (*throughputs_0)[int(2)] = _S892;
        }
    }
    if(_S869)
    {
        _S881 = (_S878.p_sheen_velvet) > 0.0f;
    }
    else
    {
        _S881 = false;
    }
    if(_S881)
    {
        float _S893 = sheenVelvetPDF(_S854, (F32_abs((_S851))), _S878);
        (*pdfs_0)[int(3)] = _S893;
        float3  _S894 = sheenVelvetBSDF(out_dir_1, _S850, ggx_n_1, _S853, material_15, _S878);
        (*throughputs_0)[int(3)] = _S894;
    }
    if(_S867)
    {
        _S867 = (_S878.p_toon) > 0.0f;
    }
    else
    {
        _S867 = false;
    }
    if(_S867)
    {
        ToonProfile _S895 = toonProfile(_S850, _S853, material_15);
        float _S896 = toonPDF(out_dir_1, _S853, _S895, _S878);
        (*pdfs_0)[int(4)] = _S896;
        float3  _S897 = toonBSDF(out_dir_1, _S853, _S895, _S878);
        (*throughputs_0)[int(4)] = _S897;
    }
    if(_S870)
    {
        _S867 = (_S878.p_coat) > 0.0f;
    }
    else
    {
        _S867 = false;
    }
    if(_S867)
    {
        float _S898 = coatPDF(_S850, _S877, _S859, _S878);
        (*pdfs_0)[int(5)] = _S898;
        float3  _S899 = coatBSDF(_S878);
        (*throughputs_0)[int(5)] = _S899;
    }
    return;
}

__device__ uint droppedLobes(uint mask_0, BSDFMaterial material_16)
{
    uint _S900 = mask_0 & 4294967293U;
    bool _S901 = (material_16.ior) == 1.0f;
    uint _S902 = _slang_select(_S901, _S900,mask_0);
    return _S902;
}

static __device__ __noinline__ float3  skyColor_0(float3  dir_7, FixedArray<float3 , 6>  * terms_0, FixedArray<float, 6>  * pdfs_1, uint depth_1)
{
    float3  _S903 = make_float3 (0.0f);
    bool shaded_0 = false;
    float3  world_1 = _S903;
    uint i_11 = 0U;
    float3  color_1 = _S903;
    for(;;)
    {
        if(i_11 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S904 = ((*pdfs_1)[i_11]) > 0.0f;
        if(_S904)
        {
            bool _S905 = (fcptWorldReadsPath());
            bool _S906;
            if(_S905)
            {
                _S906 = true;
            }
            else
            {
                _S906 = !shaded_0;
            }
            bool shaded_1;
            float3  world_2;
            if(_S906)
            {
                bool _S907 = i_11 == 5U;
                uint _S908 = _slang_select(_S907, 5U,i_11);
                bool _S909 = i_11 == 4U;
                uint _S910 = _slang_select(_S909, 6U,_S908);
                bool _S911 = i_11 == 3U;
                uint _S912 = _slang_select(_S911, 4U,_S910);
                float3  _S913 = (fcptEnvMapSample((dir_7), (depth_1), (_S912)));
                world_2 = _S913;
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

static __device__ __noinline__ float3  closuresSky_0(float3  in_dir_5, float3  dir_8, float3  smooth_n_2, float3  geometry_n_1, uint offset_1, uint count_2, float wavelength_3, float blur_1, uint mask_1, float eta_i_5, float eta_o_4, bool is_inside_2, uint random_state_6, float pdf_1, uint depth_2)
{
    float3  _S914;
    uint i_13;
    float density_0;
    FixedArray<float3 , 6>  terms_1;
    FixedArray<float, 6>  pdfs_2;
    bool _S915 = wrongSide_0(is_inside_2, false, dir_8, geometry_n_1);
    for(;;)
    {
        float3  _S916 = make_float3 (0.0f);
        _S914 = _S916;
        FixedArray<float3 , 6>  _S917 = { { _S916, _S916, _S916, _S916, _S916, _S916 } };
        terms_1[int(0)] = _S916;
        terms_1[int(1)] = _S916;
        terms_1[int(2)] = _S916;
        terms_1[int(3)] = _S916;
        terms_1[int(4)] = _S916;
        terms_1[int(5)] = _S916;
        FixedArray<float, 6>  _S918 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S919 = (fkClosureWeight((offset_1), (k_3)));
            float total_1 = total_0 + _S919;
            uint k_4 = k_3 + 1U;
            k_3 = k_4;
            total_0 = total_1;
        }
        bool _S920 = !(total_0 > 0.0f);
        if(_S920)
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
            BSDFMaterial _S921 = (fkClosureMaterial((offset_1), (k_3)));
            BSDFMaterial _S922 = pathMaterial(_S921, wavelength_3);
            BSDFMaterial _S923 = blurred(_S922, blur_1);
            Facets _S924 = drawFacets(in_dir_5, smooth_n_2, _S923, random_state_6);
            FixedArray<float3 , 6>  throughputs_1;
            FixedArray<float, 6>  lp_0;
            BSDF(in_dir_5, dir_8, smooth_n_2, _S923, eta_i_5, eta_o_4, _S915, _S924, &throughputs_1, &lp_0);
            float _S925 = (fkClosureWeight((offset_1), (k_3)));
            uint _S926 = droppedLobes(mask_1, _S923);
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
                bool _S927 = (lp_0[i_13]) > 0.0f;
                if(_S927)
                {
                    float3  _S928 = make_float3 (_S925) * throughputs_1[i_13] * make_float3 (lp_0[i_13]);
                    bool _S929 = ((_S926 >> i_13) & 1U) == 1U;
                    float3  _S930 = _slang_select(_S929, _S916,_S928);
                    float3  _S931 = terms_1[i_13] + _S930;
                    terms_1[i_13] = _S931;
                    float _S932 = _S925 / total_0 * lp_0[i_13];
                    float _S933 = pdfs_2[i_13] + _S932;
                    pdfs_2[i_13] = _S933;
                    float density_2 = density_0 + _S932;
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
    float3  f_1 = _S914;
    for(;;)
    {
        if(i_13 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S934 = (pdfs_2[i_13]) > 0.0f;
        if(_S934)
        {
            float3  _S935 = terms_1[i_13] / make_float3 (density_0 + pdf_1);
            terms_1[i_13] = _S935;
            float3  f_2 = f_1 + terms_1[i_13];
            f_1 = f_2;
        }
        uint i_15 = i_13 + 1U;
        i_13 = i_15;
    }
    bool _S936 = (fcptWorldReadsPath());
    bool _S937;
    if(_S936)
    {
        _S937 = !all_0(f_1 == _S914);
    }
    else
    {
        _S937 = false;
    }
    if(_S937)
    {
        FixedArray<float3 , 6>  _S938 = terms_1;
        FixedArray<float, 6>  _S939 = pdfs_2;
        float3  _S940 = skyColor_0(dir_8, &_S938, &_S939, depth_2);
        return _S940;
    }
    return f_1;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_6, float3  dir_9, FKSurface * surface_1, BSDFMaterial * material_17, float2  eta_1, bool is_inside_3, Facets * facets_1, float pdf_2, uint mask_2, FixedArray<float3 , 6>  * terms_2, FixedArray<float, 6>  * pdfs_3)
{
    bool _S941 = wrongSide_0(is_inside_3, false, dir_9, surface_1->geometry_n);
    BSDF(in_dir_6, dir_9, surface_1->smooth_n, *material_17, eta_1.x, eta_1.y, _S941, *facets_1, terms_2, pdfs_3);
    float3  _S942 = make_float3 (0.0f);
    uint _S943 = droppedLobes(mask_2, *material_17);
    uint i_16 = 0U;
    float3  f_3 = _S942;
    for(;;)
    {
        if(i_16 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S944 = ((*pdfs_3)[i_16]) > 0.0f;
        if(_S944)
        {
            float3  _S945 = (*terms_2)[i_16] * make_float3 ((*pdfs_3)[i_16]) / make_float3 ((*pdfs_3)[i_16] + pdf_2);
            bool _S946 = ((_S943 >> i_16) & 1U) == 1U;
            float3  _S947 = _slang_select(_S946, _S942,_S945);
            (*terms_2)[i_16] = _S947;
            float3  f_4 = f_3 + (*terms_2)[i_16];
            f_3 = f_4;
        }
        uint i_17 = i_16 + 1U;
        i_16 = i_17;
    }
    return f_3;
}

static __device__ __forceinline__ SkySample sampleSky_0(FKRay * ray_0, FKSurface * surface_2, float wavelength_4, float blur_2, uint mask_3, float2  eta_2, bool is_inside_4, uint init_random_state_0, Facets * facets_2, ShadowContext * context_2)
{
    uint2  _S948 = (fcptEnvironmentCdfSize());
    uint2  _S949 = make_uint2 (1U, 0U);
    uint2  _S950 = _S948 - _S949;
    float2  _S951 = drawPair(init_random_state_0, 6U);
    float2  _S952 = drawPair(init_random_state_0, 7U);
    uint _S953 = _S950.x;
    uint _S954 = searchCDF_0(make_uint2 (_S953, 0U), make_uint2 (0U, 1U), _S950.y, _S951.x);
    uint _S955 = searchCDF_0(make_uint2 (0U, _S954), _S949, _S953, _S951.y);
    float2  _S956 = make_float2 ((float)_S950.x, (float)_S950.y);
    float2  _S957 = (make_float2 (float(_S955), float(_S954)) + _S952) / _S956 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S958 = _S957.y;
    float _S959 = (F32_sin((_S958)));
    float _S960 = _S957.x;
    float3  _S961 = skyFrame_0(make_float3 (_S959 * (F32_cos((_S960))), (F32_cos((_S958))), _S959 * (F32_sin((_S960)))));
    float _S962 = environmentPdf_0(_S961);
    bool _S963 = !(_S962 > 0.0f);
    if(_S963)
    {
        float3  _S964 = make_float3 (0.0f);
        return SkySample_x24init_0(_S961, _S964, _S964, init_random_state_0);
    }
    uint _S965 = surface_2->closure_count;
    bool _S966 = (surface_2->closure_count) >= 2U;
    float3  seen_1;
    if(_S966)
    {
        float3  _S967 = closuresSky_0(ray_0->unit_direction, _S961, surface_2->smooth_n, surface_2->geometry_n, surface_2->closure_offset, _S965, wavelength_4, blur_2, mask_3, eta_2.x, eta_2.y, is_inside_4, surface_2->random_state, _S962, context_2->depth + 1U);
        seen_1 = _S967;
    }
    else
    {
        BSDFMaterial _S968 = pathMaterial(surface_2->material, wavelength_4);
        BSDFMaterial _S969 = _S968;
        FixedArray<float3 , 6>  terms_3;
        FixedArray<float, 6>  pdfs_4;
        float3  _S970 = skyLobes_0(ray_0->unit_direction, _S961, surface_2, &_S969, eta_2, is_inside_4, facets_2, _S962, mask_3, &terms_3, &pdfs_4);
        bool _S971 = (fcptWorldReadsPath());
        bool _S972;
        if(_S971)
        {
            _S972 = !all_0(_S970 == make_float3 (0.0f));
        }
        else
        {
            _S972 = false;
        }
        if(_S972)
        {
            uint _S973 = context_2->depth + 1U;
            FixedArray<float3 , 6>  _S974 = terms_3;
            FixedArray<float, 6>  _S975 = pdfs_4;
            float3  _S976 = skyColor_0(_S961, &_S974, &_S975, _S973);
            seen_1 = _S976;
        }
        else
        {
            seen_1 = _S970;
        }
    }
    float3  _S977 = make_float3 (0.0f);
    bool _S978 = all_0(seen_1 == _S977);
    if(_S978)
    {
        return SkySample_x24init_0(_S961, _S977, _S977, init_random_state_0);
    }
    float3  _S979 = skyRadiance_0(ray_0->origin, surface_2, is_inside_4, _S961, context_2, init_random_state_0);
    return SkySample_x24init_0(_S961, _S979, seen_1 * _S979, init_random_state_0);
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
    SampleBSDF _S980 = (fcptConnectHair((surface_3->hair), ((&surface_3->material)->albedo), ((&surface_3->material)->specular_tint), (in_dir_7), (light_1->dir)));
    float3  _S981 = _S980.throughput * make_float3 (_S980.pdf);
    float _S982 = light_1->density;
    float _S983 = 1.0f + _S980.pdf * _S980.pdf / (light_1->density * light_1->density);
    bool _S984;
    if(competing_0)
    {
        _S984 = _S982 > 0.0f;
    }
    else
    {
        _S984 = false;
    }
    float _S985 = _slang_select(_S984, _S983,1.0f);
    return _S981 / make_float3 (_S985) * light_1->radiance;
}

__device__ __noinline__ Random draw(uint address_2, uint variable_2)
{
    uint _S986 = noiseTexel_0(address_2, variable_2);
    bool _S987 = (variable_2 & 2147483648U) != 0U;
    bool _S988 = _S986 == 4294967295U;
    if(_S988)
    {
        uint _S989 = stream(address_2, variable_2 & 2147483647U);
        Random _S990 = pcg(_S989);
        if(_S987)
        {
            Random _S991 = pcg(_S990.state);
            return Random_x24init_0(address_2, _S991.value);
        }
        return Random_x24init_0(address_2, _S990.value);
    }
    uint _S992 = _slang_select(_S987, 16U,0U);
    float _S993 = noiseValue_0(_S986 >> _S992);
    return Random_x24init_0(address_2, _S993);
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_10, float3  radiance_1, float density_3, uint random_state_7)
{
    TreeSample _S994;
    (&_S994)->dir = dir_10;
    (&_S994)->radiance = radiance_1;
    (&_S994)->density = density_3;
    (&_S994)->random_state = random_state_7;
    return _S994;
}

__device__ uint pickChild(LightNode first_2, LightNode second_1, float3  p_12, float3  normal_4, float * pick_0, float * probability_3)
{
    float _S995 = importance(first_2, p_12, normal_4);
    float _S996 = importance(second_1, p_12, normal_4);
    float2  _S997 = make_float2 (_S995, _S996);
    bool _S998 = _S995 == 0.0f;
    bool _S999;
    if(_S998)
    {
        _S999 = _S996 == 0.0f;
    }
    else
    {
        _S999 = false;
    }
    if(_S999)
    {
        return 2U;
    }
    float _S1000 = _S995 + _S996;
    bool _S1001 = _S996 > 0.0f;
    if(_S1001)
    {
        _S999 = (*pick_0 * _S1000) >= _S995;
    }
    else
    {
        _S999 = false;
    }
    uint _S1002 = uint(_S999);
    float _S1003 = (F32_min(((*pick_0 * _S1000 - float(_S1002) * _S995) / _slang_vector_get_element(_S997, _S1002)), (0.99999994039535522f)));
    *pick_0 = _S1003;
    float _S1004 = *probability_3 * (_slang_vector_get_element(_S997, _S1002) / _S1000);
    *probability_3 = _S1004;
    return _S1002;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_13, float u1_0, float u2_0)
{
    float3  _S1005 = center_1 - p_13;
    float _S1006 = radius_1 * radius_1 / dot_0(_S1005, _S1005);
    float _S1007 = u1_0 * _S1006 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S1006), (0.0f)))))));
    float _S1008 = 2.0f * u1_0;
    bool _S1009 = _S1006 >= 1.0f;
    float _S1010 = _slang_select(_S1009, _S1008,_S1007);
    float _S1011 = (F32_sqrt(((F32_max((_S1010 * (2.0f - _S1010)), (0.0f))))));
    float _S1012 = 6.28318548202514648f * u2_0;
    float3  _S1013 = make_float3 (_S1011 * (F32_cos((_S1012))), 1.0f - _S1010, _S1011 * (F32_sin((_S1012))));
    float3  _S1014 = ((((_S1005)) * make_float3(rnorm3df(((_S1005)).x, ((_S1005)).y, ((_S1005)).z))));
    float3  _S1015 = tangentToWorld(_S1013, _S1014);
    return _S1015;
}

__device__ float3  pointLightRadiance(float3  color_3, float intensity_0, float radius_2)
{
    return color_3 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S1016 = center_2 - ray_1->origin;
    float3  _S1017 = ray_1->unit_direction;
    float _S1018 = dot_0(_S1016, ray_1->unit_direction);
    float3  _S1019 = _S1016 - make_float3 (_S1018) * _S1017;
    float _S1020 = dot_0(_S1019, _S1019);
    float _S1021 = radius_3 * radius_3;
    bool _S1022 = _S1020 > _S1021;
    if(_S1022)
    {
        return 4.294967296e+09f;
    }
    float _S1023 = (F32_sqrt((_S1021 - _S1020)));
    float _S1024 = _S1018 - _S1023;
    float _S1025 = _S1018 + _S1023;
    bool _S1026 = _S1024 > 0.0000152587890625f;
    bool _S1027;
    if(_S1026)
    {
        _S1027 = _S1024 < max_len_0;
    }
    else
    {
        _S1027 = false;
    }
    if(_S1027)
    {
        return _S1024;
    }
    bool _S1028 = _S1025 > 0.0000152587890625f;
    if(_S1028)
    {
        _S1027 = _S1025 < max_len_0;
    }
    else
    {
        _S1027 = false;
    }
    if(_S1027)
    {
        return _S1025;
    }
    return 4.294967296e+09f;
}

static __device__ float3  mul_0(float3  left_2, Matrix<float, 3, 3>  right_1)
{
    float3  result_9;
    int j_2 = int(0);
    for(;;)
    {
        if(j_2 < int(3))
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
            float sum_1 = sum_0 + _slang_vector_get_element(left_2, i_18) * _slang_vector_get_element(right_1.rows[i_18], j_2);
            i_18 = i_18 + int(1);
            sum_0 = sum_1;
        }
        *_slang_vector_get_element_ptr(&result_9, j_2) = sum_0;
        j_2 = j_2 + int(1);
    }
    return result_9;
}

static __device__ float3  emitted_0(float3  emissive_0, float3  dir_11, float3  n_11)
{
    float _S1029 = sign_0(dot_0(- dir_11, n_11));
    float3  _S1030 = emissive_0 * make_float3 ((F32_max((_S1029), (0.0f))));
    bool _S1031 = ((true));
    float3  _S1032 = _slang_select(_S1031, emissive_0,_S1030);
    return _S1032;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_3, float3  geometry_n_2, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S1033 = draw(init_random_state_1, 4U);
    float3  _S1034 = make_float3 (0.0f);
    TreeSample _S1035 = TreeSample_x24init_0(_S1034, _S1034, 0.0f, init_random_state_1);
    TreeSample sample_0 = _S1035;
    float3  _S1036 = _slang_select(sided_0, _S1034,smooth_n_3);
    float3  _S1037 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_3;
    float pick_1 = _S1033.value;
    float probability_4 = 1.0f;
    bool _S1038 = distributed_0();
    uint n_12;
    bool _S1039;
    if(_S1038)
    {
        uint _S1040 = distributionSearch_0(pick_1);
        uint _S1041 = (fcptDistributionSlot((_S1040)));
        uint _S1042 = trailLeaf_0(_S1041);
        float _S1043 = (fcptDistributionShare((_S1041)));
        probability_4 = _S1043;
        n_12 = _S1042;
    }
    else
    {
        n_12 = 0U;
        for(;;)
        {
            uint4  _S1044 = (fcptLightNode((n_12)));
            if((_S1044.x) == 0U)
            {
            }
            else
            {
                break;
            }
            uint _S1045 = (fcptLightSecond((n_12)));
            uint _S1046 = n_12 + 1U;
            LightNode _S1047 = (fcptLightBounds((_S1046)));
            LightNode _S1048 = (fcptLightBounds((_S1045)));
            uint _S1049 = pickChild(_S1047, _S1048, origin_4, _S1036, &pick_1, &probability_4);
            bool _S1050 = _S1049 > 1U;
            if(_S1050)
            {
                return sample_0;
            }
            bool _S1051 = _S1049 == 1U;
            uint _S1052 = _slang_select(_S1051, _S1045,_S1046);
            n_12 = _S1052;
        }
        bool _S1053 = n_12 == 0U;
        if(_S1053)
        {
            LightNode _S1054 = (fcptLightBounds((0U)));
            float _S1055 = importance(_S1054, origin_4, _S1036);
            _S1039 = !(_S1055 > 0.0f);
        }
        else
        {
            _S1039 = false;
        }
        if(_S1039)
        {
            return sample_0;
        }
    }
    uint4  _S1056 = (fcptLightNode((n_12)));
    bool _S1057 = (fcptLampsUsed());
    if(_S1057)
    {
        _S1039 = (_S1056.x) == 2U;
    }
    else
    {
        _S1039 = false;
    }
    uint _S1058 = _S1056.w;
    bool _S1059 = (fcptLampsUsed());
    uint _S1060 = _slang_select(_S1059, _S1058,0U);
    float2  _S1061 = make_float2 (0.0f);
    FKHit _S1062 = Hit_x24init_0(_S1061, 4294967295U, 0U, 0U, 0.0f);
    bool _S1063;
    if(_S1039)
    {
        _S1063 = _S1060 == 0U;
    }
    else
    {
        _S1063 = false;
    }
    float3  start_2;
    float3  lift_n_0;
    float3  shadow_1;
    float3  emitter_point_0;
    FKHit emitter_0;
    if(_S1063)
    {
        uint _S1064 = _S1056.y;
        FKLight _S1065 = (fcptLight((_S1064)));
        if(sided_0)
        {
            float _S1066 = sign_0(dot_0(geometry_n_2, _S1065.position - origin_4));
            float3  lift_n_1 = smooth_n_3 * make_float3 (_S1066);
            float3  _S1067 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            start_2 = _S1067;
            lift_n_0 = lift_n_1;
        }
        else
        {
            start_2 = _S1037;
            lift_n_0 = smooth_n_3;
        }
        bool _S1068 = (_S1065.variance) == 0.0f;
        if(_S1068)
        {
            float3  _S1069 = _S1065.position - start_2;
            float3  _S1070 = ((((_S1069)) * make_float3(rnorm3df(((_S1069)).x, ((_S1069)).y, ((_S1069)).z))));
            (&sample_0)->dir = _S1070;
            float3  _S1071 = _S1065.color * make_float3 (_S1065.intensity) / make_float3 (dot_0(_S1069, _S1069) * probability_4);
            (&sample_0)->radiance = _S1071;
            shadow_1 = _S1069;
            emitter_0 = _S1062;
            emitter_point_0 = _S1034;
        }
        else
        {
            float2  _S1072 = drawPair(init_random_state_1, 5U);
            float3  _S1073 = sampleSphere(_S1065.position, _S1065.variance, start_2, _S1072.x, _S1072.y);
            (&sample_0)->dir = _S1073;
            float _S1074 = sphereDensity(_S1065.position, _S1065.variance, start_2);
            float _S1075 = probability_4 * _S1074;
            (&sample_0)->density = _S1075;
            float3  _S1076 = pointLightRadiance(_S1065.color, _S1065.intensity, _S1065.variance);
            float3  _S1077 = _S1076 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S1077;
            FKRay _S1078 = Ray_x24init_0(start_2, (&sample_0)->dir);
            float _S1079 = raySphere_0(_S1065.position, _S1065.variance, &_S1078, 4.294967296e+09f);
            float3  shadow_2 = (&sample_0)->dir * make_float3 (_S1079);
            FKHit _S1080 = Hit_x24init_0(_S1061, _S1064, 0U, 1U, 0.0f);
            float3  _S1081 = start_2 + shadow_2;
            shadow_1 = shadow_2;
            emitter_0 = _S1080;
            emitter_point_0 = _S1081;
        }
    }
    else
    {
        bool _S1082 = !_S1039;
        uint triangle_index_3;
        if(_S1082)
        {
            uint _S1083 = (fcptTriangleOffset((_S1056.y)));
            uint _S1084 = _S1083 + _S1056.z;
            triangle_index_3 = _S1084;
        }
        else
        {
            triangle_index_3 = 4294967295U;
        }
        bool _S1085 = _S1060 == 3U;
        if(_S1085)
        {
            _S1063 = sided_0;
        }
        else
        {
            _S1063 = false;
        }
        if(_S1063)
        {
            FKLight _S1086 = (fcptLight((_S1056.y)));
            float _S1087 = sign_0(dot_0(geometry_n_2, _S1086.position - origin_4));
            float3  lift_n_2 = smooth_n_3 * make_float3 (_S1087);
            float3  _S1088 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            start_2 = _S1088;
            lift_n_0 = lift_n_2;
        }
        else
        {
            start_2 = _S1037;
            lift_n_0 = smooth_n_3;
        }
        Matrix<float, 3, 3>  _S1089 = lightShape_0(_S1056, triangle_index_3, _S1060, start_2);
        float2  _S1090 = drawPair(init_random_state_1, 5U);
        float _S1091 = (F32_sqrt((_S1090.x)));
        float _S1092 = _S1090.y;
        float2  _S1093 = make_float2 (_S1091 * (1.0f - _S1092), _S1091 * _S1092);
        bool _S1094 = _S1060 == 1U;
        float2  uv_1;
        if(_S1094)
        {
            float2  _S1095 = make_float2 (2.0f) * _S1090 - make_float2 (1.0f);
            uv_1 = _S1095;
        }
        else
        {
            bool _S1096 = _S1060 >= 2U;
            if(_S1096)
            {
                float _S1097 = 6.28318548202514648f * _S1092;
                float2  _S1098 = make_float2 (_S1091) * make_float2 ((F32_cos((_S1097))), (F32_sin((_S1097))));
                uv_1 = _S1098;
            }
            else
            {
                uv_1 = _S1093;
            }
        }
        float _S1099 = 1.0f - uv_1.x - uv_1.y;
        float _S1100 = 1.0f - _S1091;
        bool _S1101 = _S1060 == 0U;
        float _S1102 = _slang_select(_S1101, _S1100,_S1099);
        float3  _S1103 = mul_0(make_float3 (_S1102, uv_1.x, uv_1.y), _S1089);
        bool _S1104 = !sided_0;
        if(_S1104)
        {
            _S1063 = true;
        }
        else
        {
            _S1063 = geometry_offset_1 == 0.0f;
        }
        if(_S1063)
        {
            _S1063 = true;
        }
        else
        {
            bool _S1105 = oneSide_0(origin_4, smooth_n_3, _S1089, _S1039);
            _S1063 = _S1105;
        }
        bool _S1106;
        if(_S1039)
        {
            _S1106 = _S1094;
        }
        else
        {
            _S1106 = false;
        }
        if(_S1106)
        {
            _S1106 = _S1063;
        }
        else
        {
            _S1106 = false;
        }
        bool _S1107;
        if(sided_0)
        {
            _S1107 = _S1063;
        }
        else
        {
            _S1107 = false;
        }
        if(_S1107)
        {
            if(_S1106)
            {
                _S1107 = true;
            }
            else
            {
                if(_S1082)
                {
                    _S1107 = _S1101;
                }
                else
                {
                    _S1107 = false;
                }
            }
        }
        else
        {
            _S1107 = false;
        }
        if(_S1107)
        {
            float3  _S1108 = (_S1089.rows[int(0)] + _S1089.rows[int(1)] + _S1089.rows[int(2)]) / make_float3 (3.0f);
            float3  _S1109 = _slang_select(_S1082, _S1108,_S1089.rows[int(0)]);
            float _S1110 = sign_0(dot_0(geometry_n_2, _S1109 - origin_4));
            float3  lift_n_3 = smooth_n_3 * make_float3 (_S1110);
            float3  _S1111 = origin_4 + make_float3 (geometry_offset_1) * lift_n_3;
            start_2 = _S1111;
            lift_n_0 = lift_n_3;
        }
        if(_S1082)
        {
            _S1107 = _S1101;
        }
        else
        {
            _S1107 = false;
        }
        if(_S1107)
        {
        }
        else
        {
            _S1063 = false;
        }
        if(_S1063)
        {
            bool _S1112 = triangleSpherical_0(start_2, _S1089);
            _S1063 = _S1112;
        }
        else
        {
            _S1063 = false;
        }
        float4  _S1113 = make_float4 (0.0f);
        float4  angle_0 = _S1113;
        if(_S1106)
        {
            float3  _S1114 = _S1089.rows[int(1)] - _S1089.rows[int(0)];
            float3  _S1115 = _S1089.rows[int(2)] - _S1089.rows[int(0)];
            float4  _S1116 = rectSolidAngle_0(start_2, _S1089.rows[int(0)], _S1114, _S1115, _S1090, true);
            angle_0 = _S1116;
            float4  _S1117 = angle_0;
            float3  point_1 = float3 {_S1117.x, _S1117.y, _S1117.z};
            float3  _S1118 = point_1 - _S1089.rows[int(0)];
            float2  _S1119 = make_float2 (dot_0(_S1118, _S1114) / dot_0(_S1114, _S1114), dot_0(_S1118, _S1115) / dot_0(_S1115, _S1115));
            shadow_1 = point_1;
            uv_1 = _S1119;
        }
        else
        {
            if(_S1063)
            {
                float4  _S1120 = sphericalTriangle_0(start_2, _S1089, _S1090);
                float3  _S1121 = _S1089.rows[int(1)] - _S1089.rows[int(0)];
                float3  _S1122 = _S1089.rows[int(2)] - _S1089.rows[int(0)];
                float3  _S1123 = cross_0(_S1121, _S1122);
                float3  _S1124 = float3 {_S1120.x, _S1120.y, _S1120.z};
                float _S1125 = dot_0(_S1123, _S1089.rows[int(0)] - start_2);
                float _S1126 = dot_0(_S1123, _S1124);
                float3  point_2 = start_2 + _S1124 * make_float3 (_S1125 / _S1126);
                float _S1127 = _S1120.w;
                float _S1128 = 1.0f / _S1127;
                *&((&angle_0)->w) = _S1128;
                float3  _S1129 = point_2 - _S1089.rows[int(0)];
                float _S1130 = dot_0(_S1121, _S1121);
                float _S1131 = dot_0(_S1122, _S1122);
                float _S1132 = dot_0(_S1121, _S1122);
                float _S1133 = _S1130 * _S1131 - _S1132 * _S1132;
                float _S1134 = dot_0(_S1129, _S1121);
                float _S1135 = dot_0(_S1129, _S1122);
                float2  _S1136 = make_float2 (_S1131 * _S1134 - _S1132 * _S1135, _S1130 * _S1135 - _S1132 * _S1134) / make_float2 (_S1133);
                bool _S1137 = !(_S1127 > 0.0f);
                if(_S1137)
                {
                    _S1107 = true;
                }
                else
                {
                    _S1107 = !((_S1125 / _S1126) > 0.0f);
                }
                if(_S1107)
                {
                    return sample_0;
                }
                shadow_1 = point_2;
                uv_1 = _S1136;
            }
            else
            {
                shadow_1 = _S1103;
            }
        }
        float3  _S1138 = cross_0(_S1089.rows[int(1)] - _S1089.rows[int(0)], _S1089.rows[int(2)] - _S1089.rows[int(0)]);
        if(_S1039)
        {
            _S1107 = !((dot_0(_S1138, shadow_1 - origin_4)) > 0.0f);
        }
        else
        {
            _S1107 = false;
        }
        if(_S1107)
        {
            return sample_0;
        }
        if(sided_0)
        {
            float _S1139 = sign_0(dot_0(geometry_n_2, shadow_1 - origin_4));
            float3  _S1140 = smooth_n_3 * make_float3 (_S1139);
            if(_S1085)
            {
                _S1107 = true;
            }
            else
            {
                if(_S1106)
                {
                    _S1107 = true;
                }
                else
                {
                    _S1107 = _S1063;
                }
                if(_S1107)
                {
                    _S1107 = geometry_offset_1 > 0.0f;
                }
                else
                {
                    _S1107 = false;
                }
            }
            float3  _S1141 = _slang_select(_S1107, lift_n_0,_S1140);
            float3  _S1142 = origin_4 + make_float3 (geometry_offset_1) * _S1141;
            start_2 = _S1142;
            lift_n_0 = _S1141;
        }
        else
        {
            bool _S1143 = !((dot_0(smooth_n_3, shadow_1 - origin_4)) > 0.0f);
            if(_S1143)
            {
                return sample_0;
            }
        }
        FKHit _S1144 = Hit_x24init_0(uv_1, _S1056.y, triangle_index_3, uint(_S1039), 0.0f);
        float3  _S1145 = shadow_1 - start_2;
        float3  _S1146 = ((((_S1145)) * make_float3(rnorm3df(((_S1145)).x, ((_S1145)).y, ((_S1145)).z))));
        (&sample_0)->dir = _S1146;
        float _S1147 = probability_4;
        float _S1148 = _slang_select(_S1094, 8.0f,1.0f);
        bool _S1149 = _S1060 >= 2U;
        float _S1150 = _slang_select(_S1149, 6.28318548202514648f,_S1148);
        float _S1151 = solidAngle(_S1147, _S1138 * make_float3 (_S1150), _S1145);
        float _S1152 = probability_4 * angle_0.w;
        if(_S1106)
        {
            _S1039 = true;
        }
        else
        {
            _S1039 = _S1063;
        }
        float _S1153 = _slang_select(_S1039, _S1152,_S1151);
        (&sample_0)->density = _S1153;
        float3  _S1154 = shadow_1;
        shadow_1 = _S1145;
        emitter_0 = _S1144;
        emitter_point_0 = _S1154;
    }
    FKHit _S1155 = emitter_0;
    float3  _S1156 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, init_random_state_1, &_S1155);
    bool _S1157 = (emitter_0.instance_index) != 4294967295U;
    if(_S1157)
    {
        bool _S1158 = (fcptShadowFirst());
        bool _S1159 = !_S1158;
        if(_S1159)
        {
            _S1039 = true;
        }
        else
        {
            _S1039 = !all_0(_S1156 == _S1034);
        }
    }
    else
    {
        _S1039 = false;
    }
    if(_S1039)
    {
        FKSurface _S1160 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (init_random_state_1), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S1160.random_state;
        float3  _S1161 = emitted_0(_S1160.material.emissive, (&sample_0)->dir, _S1160.smooth_n);
        float3  _S1162 = _slang_select(_S1160.skip, _S1034,_S1161);
        float3  _S1163 = _S1162 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S1163;
    }
    if(_S1157)
    {
        bool _S1164 = (fcptLightShadowless((emitter_0)));
        _S1039 = _S1164;
    }
    else
    {
        _S1039 = false;
    }
    if(_S1039)
    {
        (&sample_0)->density = 0.0f;
    }
    float3  _S1165 = (&sample_0)->radiance * _S1156;
    bool _S1166 = all_0(_S1156 == _S1034);
    float3  _S1167 = _slang_select(_S1166, _S1034,_S1165);
    (&sample_0)->radiance = _S1167;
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

__device__ float powerHeuristic(float a_7, float b_2)
{
    float _S1168 = 1.0f / (1.0f + b_2 / a_7 * (b_2 / a_7));
    bool _S1169 = b_2 > 0.0f;
    float _S1170 = _slang_select(_S1169, _S1168,1.0f);
    return _S1170;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_0, float3  light_point_1)
{
    bool _S1171 = vertex_0->none;
    if(_S1171)
    {
        return 1.0f;
    }
    bool _S1172 = (fcptLightShadowless((*hit_0)));
    if(_S1172)
    {
        return 0.0f;
    }
    uint _S1173 = (fcptLightSlot((*hit_0)));
    float _S1174 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S1173, light_point_1);
    float _S1175 = powerHeuristic(vertex_0->pdf, _S1174);
    return _S1175;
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
    Domain _S1176;
    (&_S1176)->x0 = x0_0;
    (&_S1176)->x1 = x1_0;
    (&_S1176)->hit = *hit_1;
    (&_S1176)->width = width_0;
    (&_S1176)->spread = spread_0;
    (&_S1176)->raster = raster_0;
    return _S1176;
}

static __device__ bool nextPath_0(Selection * sel_0, float scale_3, float3  seen_2, Reservoir * r_2, Domain * path_1)
{
    Reservoir _S1177 = (Reservoir{});
    *r_2 = _S1177;
    float3  _S1178 = make_float3 (0.0f);
    float2  _S1179 = make_float2 (0.0f);
    FKHit _S1180 = Hit_x24init_0(_S1179, 0U, 0U, 0U, 0.0f);
    Domain _S1181 = Domain_x24init_0(_S1178, _S1178, &_S1180, 0.0f, 0.0f, _S1179);
    *path_1 = _S1181;
    float3  color_4 = seen_2;
    float w_14 = 1.0f;
    for(;;)
    {
        uint _S1182 = (fcptSamples());
        float3  _S1183 = color_4 + sel_0->glow / make_float3 (float(_S1182));
        color_4 = _S1183;
        fcptStorePathColor((sel_0->random_state), (make_float4 ((color_4 + sel_0->color).x, (color_4 + sel_0->color).y, (color_4 + sel_0->color).z, w_14)));
        sel_0->color = _S1178;
        sel_0->glow = _S1178;
        color_4 = _S1178;
        uint _S1184 = (fcptTakeItem());
        sel_0->random_state = _S1184;
        bool _S1185 = (sel_0->random_state) == 4294967295U;
        if(_S1185)
        {
            return false;
        }
        uint2  _S1186 = (fcptRenderSize());
        uint _S1187 = _S1186.x;
        uint _S1188 = _S1187 * _S1186.y;
        uint _S1189 = sel_0->random_state % _S1188;
        uint _S1190 = _S1189 % _S1187;
        int _S1191 = int(_S1190);
        uint _S1192 = _S1189 / _S1187;
        int2  _S1193 = make_int2 (_S1191, int(_S1192));
        Domain dom_2 = _S1181;
        bool _S1194 = (fcptCurrentDomain((_S1193), (&dom_2)));
        float _S1195 = _slang_select(_S1194, 1.0f,0.0f);
        uint _S1196 = (fcptFrame());
        uint _S1197 = sel_0->random_state / _S1188;
        uint _S1198 = _S1196 + _S1197;
        bool _S1199 = _S1195 > 0.0f;
        bool _S1200;
        if(_S1199)
        {
            Domain _S1201 = dom_2;
            bool _S1202 = beginPath_0(_S1193, _S1189, _S1198, &_S1201, scale_3, r_2, path_1, &color_4);
            _S1200 = _S1202;
        }
        else
        {
            _S1200 = false;
        }
        if(_S1200)
        {
            return true;
        }
        w_14 = _S1195;
    }
}

static __device__ bool regenerating_0(bool sums_0)
{
    bool _S1203;
    if(sums_0)
    {
        bool _S1204 = (fcptRegenerates());
        _S1203 = _S1204;
    }
    else
    {
        _S1203 = false;
    }
    if(_S1203)
    {
        uint _S1205 = (fcptSamples());
        _S1203 = _S1205 == 1U;
    }
    else
    {
        _S1203 = false;
    }
    return _S1203;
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
    Shift _S1206;
    (&_S1206)->f = f_5;
    (&_S1206)->jac = jac_0;
    return _S1206;
}

__device__ float3  pathColor(float3  f_6, float3  weight_0, float wavelength_5)
{
    bool _S1207 = wavelength_5 > 0.0f;
    if(_S1207)
    {
        float _S1208 = upsample(f_6, wavelength_5);
        return weight_0 * make_float3 (_S1208);
    }
    return f_6;
}

static __device__ uint extractBits_0(uint e_2, uint offset_2, uint count_3)
{
    return (e_2 >> offset_2) & ((1U << count_3) - 1U);
}

__device__ float3  safeDivide(float3  a_8, float3  b_3)
{
    float3  _S1209 = a_8 / b_3;
    float3  _S1210 = make_float3 (0.0f);
    bool3  _S1211 = b_3 == _S1210;
    float3  _S1212 = _slang_select(_S1211, _S1210,_S1209);
    return _S1212;
}

__device__ uint suffixBounces(uint counts_0, uint before_0, bool escaped_0, bool blurs_0)
{
    uint _S1213 = (counts_0 & 545392672U) >> 5U;
    uint _S1214 = _slang_select(escaped_0, _S1213,0U);
    uint _S1215 = (counts_0 & 3749574623U) - _S1214 - before_0;
    uint _S1216 = extractBits_0(before_0, 24U, 5U);
    uint _S1217 = insertBits_0(_S1215, _S1216, 24U, 5U);
    uint _S1218 = _slang_select(blurs_0, 1U,0U);
    uint _S1219 = insertBits_0(_S1217, _S1218, 31U, 1U);
    return _S1219;
}

__device__ Reservoir withEnd(Reservoir r_3, uint end_type_0, uint end_0, float3  f_7, uint counts_1)
{
    Reservoir candidate_0 = r_3;
    uint _S1220 = insertBits_0(r_3.path, end_0, 0U, 5U);
    uint _S1221 = insertBits_0(_S1220, end_type_0, 12U, 3U);
    (&candidate_0)->path = _S1221;
    (&candidate_0)->f = f_7;
    uint _S1222 = counts_1 & 8255455U;
    bool _S1223 = end_type_0 == 1U;
    bool _S1224;
    if(_S1223)
    {
        _S1224 = true;
    }
    else
    {
        _S1224 = end_type_0 == 2U;
    }
    if(_S1224)
    {
        _S1224 = true;
    }
    else
    {
        _S1224 = end_type_0 == 3U;
    }
    bool _S1225 = _S1222 == 0U;
    if(_S1225)
    {
        _S1224 = true;
    }
    else
    {
        if(_S1224)
        {
            _S1224 = (_S1222 & 4294700990U) == 0U;
        }
        else
        {
            _S1224 = false;
        }
        if(_S1224)
        {
            _S1224 = (_S1222 & (_S1222 - 1U)) == 0U;
        }
        else
        {
            _S1224 = false;
        }
    }
    uint _S1226 = _slang_select(_S1224, 1U,0U);
    uint _S1227 = insertBits_0(r_3.bounces, _S1226, 30U, 1U);
    (&candidate_0)->bounces = _S1227;
    return candidate_0;
}

static __device__ float3  abs_0(float3  x_18)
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
        *_slang_vector_get_element_ptr(&result_10, i_19) = (F32_abs((_slang_vector_get_element(x_18, i_19))));
        i_19 = i_19 + int(1);
    }
    return result_10;
}

__device__ float resamplingTarget(float3  f_8)
{
    float _S1228 = rgb_to_greyscale(abs_0(f_8));
    return _S1228;
}

static __device__ bool3  isfinite_0(float3  x_19)
{
    bool3  result_11;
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
        *_slang_vector_get_element_ptr(&result_11, i_20) = (F32_isfinite((_slang_vector_get_element(x_19, i_20))));
        i_20 = i_20 + int(1);
    }
    return result_11;
}

__device__ float3  clampContribution(float3  color_5, float clamp_2)
{
    float3  _S1229 = make_float3 (0.0f);
    bool3  _S1230 = isfinite_0(color_5);
    float3  _S1231 = _slang_select(_S1230, color_5,_S1229);
    float _S1232 = (F32_abs((_S1231.x))) + (F32_abs((_S1231.y))) + (F32_abs((_S1231.z)));
    float _S1233 = 3.0f * clamp_2;
    float _S1234 = _S1233 / _S1232;
    bool _S1235 = clamp_2 > 0.0f;
    bool _S1236;
    if(_S1235)
    {
        _S1236 = _S1232 > _S1233;
    }
    else
    {
        _S1236 = false;
    }
    float _S1237 = _slang_select(_S1236, _S1234,1.0f);
    return _S1231 * make_float3 (_S1237);
}

__device__ void offer(Selection * sel_1, Reservoir candidate_1, float3  weight_1)
{
    float _S1238 = resamplingTarget(weight_1);
    bool _S1239 = _S1238 > 0.0f;
    bool _S1240;
    if(_S1239)
    {
        _S1240 = _S1238 < 3.00000000549775576e+38f;
    }
    else
    {
        _S1240 = false;
    }
    bool _S1241 = !_S1240;
    if(_S1241)
    {
        return;
    }
    uint _S1242 = extractBits_0(candidate_1.bounces, 30U, 1U);
    bool _S1243 = _S1242 == 1U;
    float _S1244 = sel_1->clamps.y;
    float _S1245 = sel_1->clamps.x;
    float _S1246 = _slang_select(_S1243, _S1245,_S1244);
    float3  clamped_0 = clampContribution(weight_1, _S1246);
    bool _S1247 = sel_1->sums;
    if(_S1247)
    {
        float3  _S1248 = sel_1->color + clamped_0;
        sel_1->color = _S1248;
        return;
    }
    float _S1249 = sel_1->w_sum + _S1238;
    sel_1->w_sum = _S1249;
    float3  _S1250 = sel_1->color + clamped_0;
    sel_1->color = _S1250;
    Random _S1251 = pcg(sel_1->random_state);
    sel_1->random_state = _S1251.state;
    bool _S1252 = (_S1251.value * sel_1->w_sum) <= _S1238;
    if(_S1252)
    {
        sel_1->r = candidate_1;
    }
    return;
}

static __device__ Shift escape_0(Reservoir * r_4, bool replay_0, uint stop_0, uint rc_0, uint end_1, uint end_type_1, float scale_4, uint strata_0, Reservoir * chain_0, float3  chain_throughput_0, uint b_4, FKRay * ray_2, float3  throughput_0, float density_4, Vertex * prev_0, NEEVertex * nee_vertex_0, float sky_pdf_0, float3  spectral_weight_0, float wavelength_6, uint counts_2, bool blurs_1, Selection * sel_2)
{
    Shift _S1253 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
    bool _S1254 = !nee_vertex_0->none;
    float _S1255 = _slang_select(_S1254, sky_pdf_0,0.0f);
    float3  _S1256 = ray_2->unit_direction;
    float _S1257 = escapeWeight_0(_S1255, ray_2->unit_direction);
    uint _S1258 = prev_0->lobe;
    bool _S1259 = (fcptFlagsEscapes());
    float3  _S1260 = environment_0(_S1256, b_4, (prev_0->lobe) | _slang_select(_S1259, 8U,0U));
    float3  _S1261 = pathColor(throughput_0 * _S1260, spectral_weight_0, wavelength_6);
    if(replay_0)
    {
        bool _S1262 = b_4 == stop_0;
        bool _S1263;
        if(_S1262)
        {
            _S1263 = rc_0 == 3U;
        }
        else
        {
            _S1263 = false;
        }
        if(_S1263)
        {
            return Shift_x24init_0(_S1261 * make_float3 (_S1257) / make_float3 (r_4->jac), density_4 / r_4->jac);
        }
        bool _S1264 = rc_0 == 0U;
        if(_S1264)
        {
            _S1263 = end_type_1 == 3U;
        }
        else
        {
            _S1263 = false;
        }
        if(_S1263)
        {
            _S1263 = b_4 == end_1;
        }
        else
        {
            _S1263 = false;
        }
        if(_S1263)
        {
            _S1263 = !prev_0->rough;
        }
        else
        {
            _S1263 = false;
        }
        if(_S1263)
        {
            return Shift_x24init_0(_S1261 * make_float3 (_S1257), 1.0f);
        }
        return _S1253;
    }
    Reservoir candidate_2 = *chain_0;
    uint _S1265 = chain_0->path;
    uint _S1266 = extractBits_0(chain_0->path, 10U, 2U);
    bool _S1267 = _S1266 == 1U;
    if(_S1267)
    {
        uint _S1268 = extractBits_0(_S1265, 5U, 5U);
        bool _S1269 = _S1268 == b_4;
        float _S1270 = _slang_select(_S1269, 1.0f,_S1257);
        float3  _S1271 = safeDivide(_S1261 * make_float3 (_S1270), chain_throughput_0);
        (&candidate_2)->radiance = _S1271;
        uint _S1272 = suffixBounces(counts_2, chain_0->bounces, true, blurs_1);
        (&candidate_2)->bounces = _S1272;
    }
    else
    {
        bool _S1273 = prev_0->rough;
        if(_S1273)
        {
            uint _S1274 = insertBits_0(strata_0, b_4 + 1U, 5U, 5U);
            uint _S1275 = insertBits_0(_S1274, 3U, 10U, 2U);
            uint _S1276 = insertBits_0(_S1275, _S1258, 15U, 3U);
            bool _S1277 = prev_0->inside;
            uint _S1278 = _slang_select(_S1277, 1U,0U);
            uint _S1279 = insertBits_0(_S1276, _S1278, 22U, 1U);
            (&candidate_2)->path = _S1279;
            (&candidate_2)->jac = prev_0->pdf;
            (&candidate_2)->dir = _S1256;
        }
    }
    float3  _S1280 = _S1261 * make_float3 (_S1257);
    Reservoir _S1281 = withEnd(candidate_2, 3U, b_4, _S1280, counts_2);
    offer(sel_2, _S1281, _S1280 * make_float3 (scale_4) / make_float3 (density_4));
    return _S1253;
}

__device__ Reservoir finalize(Selection sel_3, float c_3)
{
    Reservoir r_5 = sel_3.r;
    float _S1282 = resamplingTarget((&r_5)->f);
    float _S1283 = sel_3.w_sum / _S1282;
    bool _S1284 = _S1282 > 0.0f;
    float _S1285 = _slang_select(_S1284, _S1283,0.0f);
    (&r_5)->w = _S1285;
    (&r_5)->c = c_3;
    return r_5;
}

static __device__ void restir_initial_regen_0(uint3  global_invocation_id_0)
{
    uint2  _S1286 = uint2 {global_invocation_id_0.x, global_invocation_id_0.y};
    int2  _S1287 = make_int2 ((int)_S1286.x, (int)_S1286.y);
    float3  _S1288 = make_float3 (0.0f);
    float2  _S1289 = make_float2 (0.0f);
    FKHit _S1290 = Hit_x24init_0(_S1289, 0U, 0U, 0U, 0.0f);
    Domain _S1291 = Domain_x24init_0(_S1288, _S1288, &_S1290, 0.0f, 0.0f, _S1289);
    Domain dom_3 = _S1291;
    uint _S1292 = global_invocation_id_0.x;
    uint2  _S1293 = (fcptRenderSize());
    uint _S1294 = _S1292 + _S1293.x * global_invocation_id_0.y;
    bool _S1295 = (fcptCurrentDomain((_S1287), (&dom_3)));
    bool _S1296 = !_S1295;
    if(_S1296)
    {
        Reservoir _S1297 = (Reservoir{});
        fcptStoreReservoirInitial((_S1287), (_S1297), ((&dom_3)->hit));
        fcptStorePathColor((_S1294), (make_float4 (0.0f)));
        return;
    }
    uint _S1298 = (fcptFrame());
    uint _S1299 = hash(_S1298);
    uint _S1300 = stream(_S1299, _S1294);
    Selection _S1301 = (Selection{});
    Selection initial_0 = _S1301;
    (&initial_0)->random_state = _S1294;
    (&initial_0)->sums = true;
    float _S1302 = (fcptClampDirect());
    float _S1303 = (fcptClampIndirect());
    float2  _S1304 = make_float2 (_S1302, _S1303);
    uint _S1305 = (fcptSamples());
    float2  _S1306 = _S1304 / make_float2 (float(_S1305));
    (&initial_0)->clamps = _S1306;
    uint _S1307 = stream(_S1300, 0U);
    (&(&initial_0)->r)->seed = _S1307;
    FKHit _S1308 = (&dom_3)->hit;
    uint _S1309 = (fcptSamples());
    float _S1310 = 1.0f / float(_S1309);
    float3  seen_3 = _S1288;
    uint _S1311 = (fcptFrame());
    Domain _S1312 = dom_3;
    Reservoir r_6;
    Domain path_2;
    bool _S1313 = beginPath_0(_S1287, _S1294, _S1311, &_S1312, _S1310, &r_6, &path_2, &seen_3);
    bool _S1314;
    if(_S1313)
    {
        _S1314 = ((&(&initial_0)->r)->seed) == ((&r_6)->seed);
    }
    else
    {
        _S1314 = false;
    }
    FKHit hit_2;
    if(_S1314)
    {
        FKHit _S1315 = (&path_2)->hit;
        hit_2 = _S1315;
    }
    else
    {
        hit_2 = _S1308;
    }
    if(_S1313)
    {
        _S1314 = true;
    }
    else
    {
        bool _S1316 = nextPath_0(&initial_0, _S1310, seen_3, &r_6, &path_2);
        _S1314 = _S1316;
    }
    if(_S1314)
    {
        Shift _S1317 = (fcptWalkRegen((path_2), (r_6), (_S1310), (&initial_0)));
    }
    Reservoir _S1318 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S1287), (_S1318), (hit_2));
    return;
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_3, float3  origin_5, float3  smooth_n_4, float3  start_3)
{
    NEEVertex _S1319;
    (&_S1319)->none = none_0;
    (&_S1319)->pdf = pdf_3;
    (&_S1319)->origin = origin_5;
    (&_S1319)->smooth_n = smooth_n_4;
    (&_S1319)->start = start_3;
    return _S1319;
}

static __device__ Vertex Vertex_x24init_0(bool rough_1, uint lobe_1, float pdf_4, float cos_0, bool inside_0)
{
    Vertex _S1320;
    (&_S1320)->rough = rough_1;
    (&_S1320)->lobe = lobe_1;
    (&_S1320)->pdf = pdf_4;
    (&_S1320)->cos = cos_0;
    (&_S1320)->inside = inside_0;
    return _S1320;
}

__device__ uint noiseAddress(uint origin_6, uint bounce_0)
{
    uint2  _S1321 = make_uint2 (origin_6 & 2047U, (origin_6 >> 11U) & 2047U);
    uint _S1322 = 64U + bounce_0 * 17U;
    uint _S1323 = (fkBlueNoiseSize());
    uint2  _S1324 = noiseOffset(_S1322, _S1323);
    uint2  _S1325 = (_S1321 + _S1324) & make_uint2 (2047U);
    return ((_S1325.x) | ((_S1325.y) << 11U)) | ((origin_6 >> 22U) << 22U);
}

__device__ bool withinLimits(uint counts_3, uint limits_0)
{
    return (((limits_0 | 545392672U) - (counts_3 & 3749574623U)) & 545392672U) == 545392672U;
}

static __device__ float3  exp_0(float3  x_20)
{
    float3  result_12;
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
        *_slang_vector_get_element_ptr(&result_12, i_21) = (F32_exp((_slang_vector_get_element(x_20, i_21))));
        i_21 = i_21 + int(1);
    }
    return result_12;
}

static __device__ float3  flightWeight_0(float3  scatter_0, float3  extinction_0, float distance_1, bool scatters_0)
{
    float3  _S1326 = exp_0(- scatter_0 * make_float3 (distance_1));
    float3  _S1327 = make_float3 (3.0f) * exp_0(- extinction_0 * make_float3 (distance_1));
    float3  _S1328 = _S1327 / make_float3 (_S1326.x + _S1326.y + _S1326.z);
    float3  _S1329 = scatter_0 * _S1327 / make_float3 (dot_0(scatter_0, _S1326));
    float3  _S1330 = _slang_select(scatters_0, _S1329,_S1328);
    return _S1330;
}

static __device__ uint arrivalLobe_0(uint b_5, uint prev_lobe_0)
{
    bool _S1331 = b_5 > 0U;
    uint _S1332 = _slang_select(_S1331, prev_lobe_0,3U);
    return _S1332;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_1, uint depth_3, uint lobe_2, bool surface_4, float length_2, float width_1, FKHit * own_0, bool fiber_0)
{
    ShadowContext _S1333;
    (&_S1333)->extinction_behind = extinction_behind_0;
    (&_S1333)->extinction_front = extinction_front_0;
    (&_S1333)->fillings = fillings_0;
    (&_S1333)->side = side_1;
    (&_S1333)->depth = depth_3;
    (&_S1333)->lobe = lobe_2;
    (&_S1333)->surface = surface_4;
    (&_S1333)->length = length_2;
    (&_S1333)->width = width_1;
    (&_S1333)->own = *own_0;
    (&_S1333)->fiber = fiber_0;
    return _S1333;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1334 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1334)
    {
        return 0.07957746833562851f;
    }
    float _S1335 = g_0 * g_0;
    float _S1336 = 1.0f + _S1335 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1335) * 0.25f * 0.31830987334251404f / (_S1336 * (F32_sqrt((_S1336))));
}

__device__ bool blurs(float filter_0, float min_pdf_0)
{
    bool _S1337 = filter_0 < 4.294967296e+09f;
    bool _S1338;
    if(_S1337)
    {
        _S1338 = (filter_0 * min_pdf_0) < 1.0f;
    }
    else
    {
        _S1338 = false;
    }
    return _S1338;
}

__device__ float survivalProbability(float3  throughput_1, float density_5)
{
    return (F32_min(((F32_max(((F32_max((throughput_1.x), ((F32_max((throughput_1.y), (throughput_1.z)))))) / density_5), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_8)
{
    float2  _S1339 = drawPair(random_state_8, 11U);
    float _S1340 = 1.0f - 2.0f * _S1339.x;
    float _S1341 = (F32_sqrt(((F32_max((1.0f - _S1340 * _S1340), (0.0f))))));
    float _S1342 = 6.28318548202514648f * _S1339.y;
    return make_float3 (_S1341 * (F32_cos((_S1342))), _S1341 * (F32_sin((_S1342))), _S1340);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_12, uint random_state_9, float * pdf_5)
{
    bool _S1343 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1343)
    {
        *pdf_5 = 0.07957746833562851f;
        float3  _S1344 = isotropic_0(random_state_9);
        return _S1344;
    }
    float2  _S1345 = drawPair(random_state_9, 11U);
    float _S1346 = g_1 * g_1;
    float _S1347 = 2.0f * g_1;
    float _S1348 = (1.0f - _S1346) / (1.0f - g_1 + _S1347 * _S1345.x);
    float _S1349 = clamp_0((1.0f + _S1346 - _S1348 * _S1348) / _S1347, -1.0f, 1.0f);
    float _S1350 = (F32_sqrt(((F32_max((1.0f - _S1349 * _S1349), (0.0f))))));
    float _S1351 = 6.28318548202514648f * _S1345.y;
    float _S1352 = phaseHG_0(g_1, _S1349);
    *pdf_5 = _S1352;
    float3  _S1353 = tangentToWorld(make_float3 (_S1350 * (F32_cos((_S1351))), _S1349, _S1350 * (F32_sin((_S1351)))), dir_12);
    float3  _S1354 = ((((_S1353)) * make_float3(rnorm3df(((_S1353)).x, ((_S1353)).y, ((_S1353)).z))));
    return _S1354;
}

__device__ uint counted(uint counts_4, uint kind_0)
{
    uint _S1355 = 1U << kind_0;
    uint _S1356 = extractBits_0(counts_4, kind_0, 5U);
    bool _S1357 = _S1356 < 31U;
    uint _S1358 = _slang_select(_S1357, _S1355,0U);
    return counts_4 + _S1358;
}

__device__ uint taken(uint counts_5, uint kind_1)
{
    uint _S1359 = counted(counts_5 & 3749574623U, kind_1);
    return _S1359 | (32U << kind_1);
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_1, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_2, float velvet_0, float3  toon_2, float dispersion_0, float coat_3, float coat_roughness_0, float coat_ior_0, float3  coat_tint_0, float3  coat_normal_0)
{
    BSDFMaterial _S1360;
    (&_S1360)->albedo = albedo_1;
    (&_S1360)->emissive = emissive_1;
    (&_S1360)->roughness = roughness_0;
    (&_S1360)->metallic = metallic_0;
    (&_S1360)->transmission = transmission_0;
    (&_S1360)->ior = ior_1;
    (&_S1360)->absorption = absorption_0;
    (&_S1360)->specular_tint = specular_tint_0;
    (&_S1360)->specular_level = specular_level_0;
    (&_S1360)->translucent = translucent_0;
    (&_S1360)->sheen = sheen_2;
    (&_S1360)->sheen_roughness = sheen_roughness_0;
    (&_S1360)->anisotropy = anisotropy_0;
    (&_S1360)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1360)->tangent = tangent_2;
    (&_S1360)->velvet = velvet_0;
    (&_S1360)->toon = toon_2;
    (&_S1360)->dispersion = dispersion_0;
    (&_S1360)->coat = coat_3;
    (&_S1360)->coat_roughness = coat_roughness_0;
    (&_S1360)->coat_ior = coat_ior_0;
    (&_S1360)->coat_tint = coat_tint_0;
    (&_S1360)->coat_normal = coat_normal_0;
    return _S1360;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1361;
    (&_S1361)->scatter = scatter_1;
    (&_S1361)->extinction = extinction_1;
    (&_S1361)->g = g_2;
    return _S1361;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_5, float3  geometry_n_3, float geometry_offset_2, BSDFMaterial * material_18, bool skip_0, uint random_state_10, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0, uint closure_offset_0, uint closure_count_0)
{
    FKSurface _S1362;
    (&_S1362)->smooth_n = smooth_n_5;
    (&_S1362)->geometry_n = geometry_n_3;
    (&_S1362)->geometry_offset = geometry_offset_2;
    (&_S1362)->material = *material_18;
    (&_S1362)->skip = skip_0;
    (&_S1362)->random_state = random_state_10;
    (&_S1362)->coverage = coverage_0;
    (&_S1362)->encloses = encloses_0;
    (&_S1362)->volume = *volume_0;
    (&_S1362)->fills = fills_0;
    (&_S1362)->hair = hair_0;
    (&_S1362)->closure_offset = closure_offset_0;
    (&_S1362)->closure_count = closure_count_0;
    return _S1362;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_5, float u_2)
{
    float _S1363 = surface_5->coverage;
    bool _S1364 = u_2 < _S1363;
    if(_S1364)
    {
        return *surface_5;
    }
    float3  _S1365 = make_float3 (0.0f);
    float3  _S1366 = make_float3 (1.0f);
    BSDFMaterial _S1367 = Material_x24init_0(_S1365, _S1365, 0.0f, 0.0f, 0.0f, 0.0f, _S1365, _S1366, 1.0f, _S1365, _S1365, 0.5f, 0.0f, 0.0f, _S1365, 0.0f, _S1365, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1366, _S1365);
    BSDFMaterial material_19 = _S1367;
    (&material_19)->albedo = _S1366;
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
    bool _S1368 = transmission_1 > 0.0f;
    bool _S1369;
    if(_S1368)
    {
        _S1369 = true;
    }
    else
    {
        _S1369 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1370 = _slang_select(_S1369, 1.0f,-1.0f);
    return _S1370;
}

static __device__ bool arrivesBehind_0(float3  dir_13, float3  n_13)
{
    return (dot_0(dir_13, n_13)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_6, float3  dir_14)
{
    float3  _S1371 = surface_6->geometry_n;
    float _S1372 = facingSign((&surface_6->material)->transmission, surface_6->geometry_n, dir_14);
    FKSurface faced_0 = *surface_6;
    float3  _S1373 = surface_6->smooth_n * make_float3 (_S1372);
    (&faced_0)->smooth_n = _S1373;
    float3  _S1374 = _S1371 * make_float3 (_S1372);
    (&faced_0)->geometry_n = _S1374;
    return faced_0;
}

static __device__ float3  log_0(float3  x_21)
{
    float3  result_13;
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
        *_slang_vector_get_element_ptr(&result_13, i_22) = (F32_log((_slang_vector_get_element(x_21, i_22))));
        i_22 = i_22 + int(1);
    }
    return result_13;
}

__device__ float3  beerLambert(float distance_2, float3  absorption_1)
{
    float3  _S1375 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_2) * log_0(_S1375));
}

__device__ bool dispersive(BSDFMaterial material_20)
{
    bool _S1376 = (material_20.dispersion) > 0.0f;
    bool _S1377;
    if(_S1376)
    {
        _S1377 = (material_20.ior) != 1.0f;
    }
    else
    {
        _S1377 = false;
    }
    return _S1377;
}

__device__ static const FixedArray<float, 81>  WAVELENGTH_CDF_0 = { {
    0.0f, 0.00006510900129797f, 0.00018772999465f, 0.00045414001215249f, 0.00105610000900924f, 0.00218509999103844f, 0.00430169980973005f, 0.00824129953980446f, 0.01521500013768673f, 0.02649199962615967f, 0.04202799871563911f, 0.06183499842882156f, 0.08581099659204483f, 0.11225000023841858f, 0.1395999938249588f, 0.16642999649047852f, 0.19130000472068787f, 0.21376000344753265f, 0.23378999531269073f, 0.25200000405311584f, 0.26912999153137207f, 0.28512999415397644f, 0.3002299964427948f, 0.31536000967025757f, 0.33153998851776123f, 0.34944000840187073f, 0.36937999725341797f, 0.39127999544143677f, 0.41528999805450439f, 0.4412899911403656f, 0.46840000152587891f, 0.49524000287055969f, 0.52063000202178955f, 0.54398000240325928f, 0.56476002931594849f, 0.58348000049591064f, 0.60238999128341675f, 0.62285000085830688f, 0.64474999904632568f, 0.66809999942779541f, 0.69291001558303833f, 0.71846002340316772f, 0.74393999576568604f, 0.76951998472213745f, 0.79534000158309937f, 0.82078999280929565f, 0.8454899787902832f, 0.86935001611709595f, 0.89191997051239014f, 0.91228997707366943f, 0.92987000942230225f, 0.94483000040054321f, 0.95753002166748047f, 0.96790999174118042f, 0.97605997323989868f, 0.98237001895904541f, 0.98721998929977417f, 0.9908599853515625f, 0.99356001615524292f, 0.99550998210906982f, 0.9969099760055542f, 0.99787998199462891f, 0.99852001667022705f, 0.99895000457763672f, 0.99924999475479126f, 0.99948000907897949f, 0.99963998794555664f, 0.99975001811981201f, 0.99983000755310059f, 0.99988001585006714f, 0.99990999698638916f, 0.99993997812271118f, 0.99996238946914673f, 0.99997591972351074f, 0.9999845027923584f, 0.99998998641967773f, 0.99999326467514038f, 0.99999552965164185f, 0.99999749660491943f, 0.99999898672103882f, 1.0f
} };
__device__ float2  sampleWavelength(float u_3)
{
    uint low_2 = 0U;
    uint high_2 = 79U;
    for(;;)
    {
        if(low_2 < high_2)
        {
        }
        else
        {
            break;
        }
        uint _S1378 = (low_2 + high_2 + 1U) / 2U;
        bool _S1379 = (WAVELENGTH_CDF_0[_S1378]) <= u_3;
        if(_S1379)
        {
            low_2 = _S1378;
        }
        else
        {
            uint _S1380 = _S1378 - 1U;
            high_2 = _S1380;
        }
    }
    uint _S1381 = low_2;
    float _S1382 = WAVELENGTH_CDF_0[low_2 + 1U] - WAVELENGTH_CDF_0[low_2];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_2) + (u_3 - WAVELENGTH_CDF_0[_S1381]) / _S1382), _S1382 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_7)
{
    float _S1383 = clamp_0((wavelength_7 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1384 = (U32_min((uint(_S1383)), (79U)));
    uint _S1385 = 3U * _S1384;
    float3  _S1386 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1385], WAVELENGTH_WEIGHTS_0[_S1385 + 1U], WAVELENGTH_WEIGHTS_0[_S1385 + 2U]);
    float3  _S1387 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1385 + 3U], WAVELENGTH_WEIGHTS_0[_S1385 + 4U], WAVELENGTH_WEIGHTS_0[_S1385 + 5U]);
    return _S1386 + (_S1387 - _S1386) * make_float3 (_S1383 - float(_S1384));
}

__device__ float blurOf(float filter_1, float min_pdf_1)
{
    float _S1388 = (F32_sqrt(((F32_sqrt((1.0f - filter_1 * min_pdf_1))) * 0.5f)));
    bool _S1389 = blurs(filter_1, min_pdf_1);
    float _S1390 = _slang_select(_S1389, _S1388,0.0f);
    return _S1390;
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_21)
{
    float _S1391 = rgb_to_greyscale(material_21->translucent);
    return _S1391 > 0.0f;
}

__device__ float dispersedIor(float ior_2, float dispersion_1, float wavelength_8)
{
    bool _S1392 = !(dispersion_1 > 0.0f);
    if(_S1392)
    {
        return ior_2;
    }
    float _S1393 = (ior_2 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    return ior_2 + _S1393 * (1.0f / (wavelength_8 * wavelength_8) - 2.89662933349609375f);
}

__device__ float2  vertexEta(BSDFMaterial material_22, float n_dot_v_0)
{
    bool _S1394 = n_dot_v_0 < 0.0f;
    float _S1395 = _slang_select(_S1394, material_22.ior,1.0f);
    float _S1396 = _slang_select(_S1394, 1.0f,material_22.ior);
    return make_float2 (_S1395, _S1396);
}

__device__ float2  wavelengthEta(BSDFMaterial material_23, float n_dot_v_1, float wavelength_9)
{
    BSDFMaterial refractive_0 = material_23;
    bool _S1397 = wavelength_9 > 0.0f;
    if(_S1397)
    {
        float _S1398 = dispersedIor(material_23.ior, material_23.dispersion, wavelength_9);
        (&refractive_0)->ior = _S1398;
    }
    float2  _S1399 = vertexEta(refractive_0, n_dot_v_1);
    return _S1399;
}

__device__ bool neeDecision(BSDFMaterial material_24, float n_dot_v_2, float eta_i_6, float eta_o_5)
{
    float _S1400 = fresnel((F32_abs((n_dot_v_2))), eta_i_6, eta_o_5);
    float3  _S1401 = mix_0(make_float3 (_S1400), material_24.albedo, material_24.metallic);
    float _S1402 = rgb_to_greyscale(_S1401);
    float _S1403 = (F32_max(((1.0f - _S1402) * (1.0f - material_24.metallic) * (1.0f - material_24.transmission)), (0.0f)));
    bool _S1404 = _S1403 > 0.03999999910593033f;
    bool _S1405;
    if(_S1404)
    {
        _S1405 = true;
    }
    else
    {
        _S1405 = (material_24.roughness) > 0.0f;
    }
    return _S1405;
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
            BSDFMaterial _S1406 = (fkClosureMaterial((offset_3), (k_6)));
            BSDFMaterial _S1407 = pathMaterial(_S1406, wavelength_10);
            BSDFMaterial _S1408 = blurred(_S1407, blur_3);
            bool _S1409 = neeDecision(_S1408, n_dot_v_3, eta_i_7, eta_o_6);
            nee_0 = _S1409;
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
    MediumSides _S1410;
    (&_S1410)->behind = *behind_1;
    (&_S1410)->front = *front_0;
    (&_S1410)->fillings = fillings_1;
    (&_S1410)->face = face_1;
    return _S1410;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_7, FKMedium * medium_0, uint filling_0, float3  dir_15, FKMedium * outside_0)
{
    float3  _S1411 = surface_7->geometry_n;
    MediumSides _S1412 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_7->geometry_n);
    MediumSides sides_0 = _S1412;
    bool _S1413 = surface_7->encloses;
    if(_S1413)
    {
        (&sides_0)->behind = surface_7->volume;
        *&((&(&sides_0)->fillings)->x) = surface_7->fills;
        bool _S1414 = (dot_0(dir_15, _S1411)) > 0.0f;
        if(_S1414)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_8, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_16, uint depth_4, uint lobe_3, float length_3, float width_2, FKHit * own_1, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1415 = surface_8->geometry_n;
    ShadowContext _S1416 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_8->geometry_n, depth_4, lobe_3, true, length_3, width_2, own_1, fiber_1);
    bool _S1417 = surface_8->encloses;
    ShadowContext context_4;
    if(_S1417)
    {
        FKSurface faced_1 = *surface_8;
        float3  _S1418 = - _S1415;
        float3  _S1419 = _slang_select(turned_0, _S1418,_S1415);
        (&faced_1)->geometry_n = _S1419;
        FKMedium _S1420 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1421 = faced_1;
        FKMedium _S1422 = _S1420;
        MediumSides _S1423 = mediumSides_0(&_S1421, &_S1422, filling_1, dir_16, outside_1);
        ShadowContext _S1424 = ShadowContext_x24init_0(_S1423.behind.extinction, _S1423.front.extinction, _S1423.fillings, _S1415, depth_4, lobe_3, true, length_3, width_2, own_1, fiber_1);
        if(turned_0)
        {
            uint2  _S1425 = _S1423.fillings;
            ShadowContext _S1426 = ShadowContext_x24init_0(_S1423.front.extinction, _S1423.behind.extinction, uint2 {_S1425.y, _S1425.x}, _S1415, depth_4, lobe_3, true, length_3, width_2, own_1, fiber_1);
            context_4 = _S1426;
        }
        else
        {
            context_4 = _S1424;
        }
    }
    else
    {
        context_4 = _S1416;
    }
    return context_4;
}

__device__ __noinline__ float3  closuresBSDF(float3  in_dir_8, float3  out_dir_2, float3  n_14, uint offset_4, uint count_5, float wavelength_11, float blur_4, uint mask_4, float eta_i_8, float eta_o_7, bool refracted_6, uint random_state_11, float * density_6)
{
    float3  _S1427;
    uint i_23;
    FixedArray<float3 , 6>  terms_4;
    FixedArray<float, 6>  pdfs_5;
    for(;;)
    {
        float3  _S1428 = make_float3 (0.0f);
        _S1427 = _S1428;
        FixedArray<float3 , 6>  _S1429 = { { _S1428, _S1428, _S1428, _S1428, _S1428, _S1428 } };
        terms_4[int(0)] = _S1428;
        terms_4[int(1)] = _S1428;
        terms_4[int(2)] = _S1428;
        terms_4[int(3)] = _S1428;
        terms_4[int(4)] = _S1428;
        terms_4[int(5)] = _S1428;
        FixedArray<float, 6>  _S1430 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S1431 = (fkClosureWeight((offset_4), (k_8)));
            float total_3 = total_2 + _S1431;
            uint k_9 = k_8 + 1U;
            k_8 = k_9;
            total_2 = total_3;
        }
        bool _S1432 = !(total_2 > 0.0f);
        if(_S1432)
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
            BSDFMaterial _S1433 = (fkClosureMaterial((offset_4), (k_8)));
            BSDFMaterial _S1434 = pathMaterial(_S1433, wavelength_11);
            BSDFMaterial _S1435 = blurred(_S1434, blur_4);
            Facets _S1436 = drawFacets(in_dir_8, n_14, _S1435, random_state_11);
            FixedArray<float3 , 6>  throughputs_2;
            FixedArray<float, 6>  lp_1;
            BSDF(in_dir_8, out_dir_2, n_14, _S1435, eta_i_8, eta_o_7, refracted_6, _S1436, &throughputs_2, &lp_1);
            float _S1437 = (fkClosureWeight((offset_4), (k_8)));
            uint _S1438 = droppedLobes(mask_4, _S1435);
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
                bool _S1439 = (lp_1[i_23]) > 0.0f;
                if(_S1439)
                {
                    float3  _S1440 = make_float3 (_S1437) * throughputs_2[i_23] * make_float3 (lp_1[i_23]);
                    bool _S1441 = ((_S1438 >> i_23) & 1U) == 1U;
                    float3  _S1442 = _slang_select(_S1441, _S1428,_S1440);
                    float3  _S1443 = terms_4[i_23] + _S1442;
                    terms_4[i_23] = _S1443;
                    float _S1444 = _S1437 / total_2 * lp_1[i_23];
                    float _S1445 = pdfs_5[i_23] + _S1444;
                    pdfs_5[i_23] = _S1445;
                    float _S1446 = *density_6 + _S1444;
                    *density_6 = _S1446;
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
    float3  f_9 = _S1427;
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

static __device__ float3  closuresLight_0(float3  in_dir_9, TreeSample * light_2, FKSurface * surface_9, float wavelength_12, float blur_5, uint mask_5, float2  eta_3, bool competing_1)
{
    float3  _S1447 = light_2->dir;
    bool _S1448 = (dot_0(surface_9->geometry_n, - in_dir_9) * dot_0(surface_9->geometry_n, light_2->dir)) <= 0.0f;
    float density_7;
    float3  _S1449 = closuresBSDF(in_dir_9, _S1447, surface_9->smooth_n, surface_9->closure_offset, surface_9->closure_count, wavelength_12, blur_5, mask_5, eta_3.x, eta_3.y, _S1448, surface_9->random_state, &density_7);
    bool _S1450;
    if(competing_1)
    {
        _S1450 = (light_2->density) != 0.0f;
    }
    else
    {
        _S1450 = false;
    }
    float3  _S1451 = _S1449 * light_2->radiance;
    float _S1452 = light_2->density * light_2->density;
    float _S1453 = _S1452 / (_S1452 + density_7 * density_7);
    float _S1454 = _slang_select(_S1450, _S1453,1.0f);
    return _S1451 * make_float3 (_S1454);
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_10, TreeSample * light_3, float3  smooth_n_6, float3  geometry_n_4, BSDFMaterial * material_25, float eta_i_9, float eta_o_8, bool competing_2, Facets * facets_3, uint mask_6)
{
    float3  _S1455 = light_3->dir;
    bool _S1456 = (dot_0(geometry_n_4, - in_dir_10) * dot_0(geometry_n_4, light_3->dir)) <= 0.0f;
    FixedArray<float3 , 6>  throughputs_3;
    FixedArray<float, 6>  pdfs_6;
    BSDF(in_dir_10, _S1455, smooth_n_6, *material_25, eta_i_9, eta_o_8, _S1456, *facets_3, &throughputs_3, &pdfs_6);
    bool _S1457;
    if(competing_2)
    {
        _S1457 = (light_3->density) != 0.0f;
    }
    else
    {
        _S1457 = false;
    }
    float3  _S1458 = make_float3 (0.0f);
    uint _S1459 = droppedLobes(mask_6, *material_25);
    uint i_26 = 0U;
    float3  f_11 = _S1458;
    for(;;)
    {
        if(i_26 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1460 = (pdfs_6[i_26]) > 0.0f;
        bool _S1461;
        if(_S1460)
        {
            _S1461 = ((_S1459 >> i_26) & 1U) == 0U;
        }
        else
        {
            _S1461 = false;
        }
        if(_S1461)
        {
            float3  f_12;
            if(_S1457)
            {
                float _S1462 = light_3->density;
                float _S1463 = pdfs_6[i_26] / light_3->density;
                float3  f_13 = f_11 + throughputs_3[i_26] * make_float3 (pdfs_6[i_26]) / make_float3 (_S1462 * (1.0f + _S1463 * _S1463));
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
    float3  _S1464 = f_11 * light_3->radiance;
    float3  _S1465 = _S1464 * make_float3 (light_3->density);
    float3  _S1466 = _slang_select(_S1457, _S1465,_S1464);
    return _S1466;
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_2, uint random_state_12, bool refracted_7, uint lobe_4, float pdf_6)
{
    SampleBSDF _S1467;
    (&_S1467)->unit_direction = unit_direction_1;
    (&_S1467)->throughput = throughput_2;
    (&_S1467)->random_state = random_state_12;
    (&_S1467)->refracted = refracted_7;
    (&_S1467)->lobe = lobe_4;
    (&_S1467)->pdf = pdf_6;
    return _S1467;
}

struct ClosurePick_0
{
    BSDFMaterial material_26;
    Facets facets_4;
    float total_4;
};

static __device__ ClosurePick_0 ClosurePick_x24init_0(BSDFMaterial * material_27, Facets * facets_5, float total_5)
{
    ClosurePick_0 _S1468;
    (&_S1468)->material_26 = *material_27;
    (&_S1468)->facets_4 = *facets_5;
    (&_S1468)->total_4 = total_5;
    return _S1468;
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
        float _S1469 = (fkClosureWeight((offset_5), (k_11)));
        float total_7 = total_6 + _S1469;
        uint k_12 = k_11 + 1U;
        k_11 = k_12;
        total_6 = total_7;
    }
    float3  _S1470 = make_float3 (0.0f);
    float3  _S1471 = make_float3 (1.0f);
    Facets _S1472 = Facets_x24init_0(_S1470, _S1470);
    BSDFMaterial _S1473 = Material_x24init_0(_S1470, _S1470, 0.0f, 0.0f, 0.0f, 0.0f, _S1470, _S1471, 1.0f, _S1470, _S1470, 0.5f, 0.0f, 0.0f, _S1470, 0.0f, _S1470, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1471, _S1470);
    Facets _S1474 = _S1472;
    ClosurePick_0 _S1475 = ClosurePick_x24init_0(&_S1473, &_S1474, 0.0f);
    ClosurePick_0 picked_0 = _S1475;
    (&picked_0)->total_4 = total_6;
    bool _S1476 = !(total_6 > 0.0f);
    if(_S1476)
    {
        return picked_0;
    }
    Random _S1477 = draw(random_state_13, 2147483650U);
    float _S1478 = _S1477.value * total_6;
    uint pick_2 = 0U;
    float u_4 = _S1478;
    for(;;)
    {
        uint _S1479 = pick_2 + 1U;
        if(_S1479 < count_6)
        {
        }
        else
        {
            break;
        }
        float _S1480 = (fkClosureWeight((offset_5), (pick_2)));
        bool _S1481 = !(u_4 >= _S1480);
        if(_S1481)
        {
            break;
        }
        float u_5 = u_4 - _S1480;
        pick_2 = _S1479;
        u_4 = u_5;
    }
    BSDFMaterial _S1482 = (fkClosureMaterial((offset_5), (pick_2)));
    BSDFMaterial _S1483 = pathMaterial(_S1482, wavelength_13);
    BSDFMaterial _S1484 = blurred(_S1483, blur_6);
    (&picked_0)->material_26 = _S1484;
    Facets _S1485 = drawFacets(in_dir_11, smooth_n_7, (&picked_0)->material_26, random_state_13);
    (&picked_0)->facets_4 = _S1485;
    return picked_0;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_11, float3  n_i_11, float n_i_dot_v_3, BSDFMaterial material_28, Weights w_15, uint random_state_14)
{
    float2  _S1486 = drawPair(random_state_14, 3U);
    float _S1487 = _S1486.x;
    float _S1488 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1487 * _S1487))))));
    float _S1489 = 6.28318548202514648f * _S1486.y;
    float3  _S1490 = tangentToWorld(make_float3 (_S1488 * (F32_cos((_S1489))), _S1487, _S1488 * (F32_sin((_S1489)))), n_i_11);
    float3  _S1491 = _S1490 + v_11;
    float3  _S1492 = ((((_S1491)) * make_float3(rnorm3df(((_S1491)).x, ((_S1491)).y, ((_S1491)).z))));
    float3  _S1493 = sheenVelvetBSDF(_S1490, v_11, _S1492, n_i_11, material_28, w_15);
    float _S1494 = sheenVelvetPDF(_S1487, n_i_dot_v_3, w_15);
    return SampleBSDF_x24init_0(_S1490, _S1493, random_state_14, false, 4U, _S1494);
}

__device__ __forceinline__ SampleBSDF coatSample(float3  in_dir_12, float3  v_12, float3  coat_h_4, CoatFrame coat_frame_5, Weights w_16, uint random_state_15)
{
    float3  _S1495 = reflect_0(in_dir_12, coat_h_4);
    float3  _S1496 = ((((_S1495)) * make_float3(rnorm3df(((_S1495)).x, ((_S1495)).y, ((_S1495)).z))));
    float3  _S1497 = coatBSDF(w_16);
    float _S1498 = coatPDF(v_12, coat_h_4, coat_frame_5, w_16);
    return SampleBSDF_x24init_0(_S1496, _S1497, random_state_15, false, 5U, _S1498);
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1499 = (F32_sqrt((random_1_0)));
    float _S1500 = 6.28318548202514648f * random_2_0;
    float _S1501 = _S1499 * (F32_cos((_S1500)));
    float _S1502 = _S1499 * (F32_sin((_S1500)));
    float _S1503 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1501 * _S1501 - _S1502 * _S1502))))));
    return make_float3 (_S1501, _S1503, _S1502);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_6, float3  n_i_12, float n_i_dot_v_4, BSDFMaterial material_29, Weights w_17, uint random_state_16)
{
    float2  _S1504 = drawPair(random_state_16, 3U);
    float3  _S1505 = sampleCosWeightedHemisphere(_S1504.x, _S1504.y);
    bool _S1506 = u_6 < (w_17.p_diffuse * w_17.translucent_share);
    float _S1507 = _S1505.y;
    float _S1508 = - _S1507;
    float _S1509 = _slang_select(_S1506, _S1508,_S1507);
    float3  _S1510 = tangentToWorld(make_float3 (_S1505.x, _S1509, _S1505.z), n_i_12);
    float3  _S1511 = diffuseBSDF(_S1510, n_i_12, material_29, w_17);
    float _S1512 = diffusePDF(_S1509, n_i_dot_v_4, material_29, w_17);
    return SampleBSDF_x24init_0(_S1510, _S1511, random_state_16, _S1506, 0U, _S1512);
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_13, ToonProfile profile_3, Weights w_18, uint random_state_17)
{
    float2  _S1513 = drawPair(random_state_17, 3U);
    float _S1514 = _S1513.x * profile_3.norm / 6.28318548202514648f;
    float core_0;
    if(profile_3.glossy)
    {
        float _S1515 = (F32_acos((clamp_0(1.0f - _S1514, -1.0f, 1.0f))));
        core_0 = _S1515;
    }
    else
    {
        float _S1516 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1514)))), (1.0f))))));
        core_0 = _S1516;
    }
    float _S1517 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1518 = core_0 < (profile_3.a);
    float _S1519 = _slang_select(_S1518, core_0,_S1517);
    float t_6 = _S1519;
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
        float _S1520 = toonP(t_6, profile_3.a, profile_3.s);
        float _S1521 = _S1520 * (F32_sin((t_6)));
        float _S1522 = (F32_cos((t_6)));
        float _S1523 = _slang_select(profile_3.glossy, 1.0f,_S1522);
        float _S1524 = _S1521 * _S1523;
        float _S1525 = toonIntegral(t_6, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1526 = (_S1525 - _S1514) / _S1524;
        bool _S1527 = _S1524 > 0.0f;
        float _S1528 = _slang_select(_S1527, _S1526,0.0f);
        float _S1529 = clamp_0(t_6 - _S1528, 0.0f, profile_3.b);
        int k_14 = k_13 + int(1);
        t_6 = _S1529;
        k_13 = k_14;
    }
    float _S1530 = 6.28318548202514648f * _S1513.y;
    float _S1531 = (F32_sin((t_6)));
    float3  _S1532 = tangentToWorld(make_float3 (_S1531 * (F32_cos((_S1530))), (F32_cos((t_6))), _S1531 * (F32_sin((_S1530)))), profile_3.axis);
    float3  _S1533 = toonBSDF(_S1532, n_i_13, profile_3, w_18);
    bool _S1534 = (dot_0(n_i_13, _S1532)) < 0.0f;
    float _S1535 = toonPDF(_S1532, n_i_13, profile_3, w_18);
    return SampleBSDF_x24init_0(_S1532, _S1533, random_state_17, _S1534, 6U, _S1535);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_2, float3  n_i_14, float alpha_7, AnisotropicFrame frame_5, BSDFMaterial material_30, Weights w_19, float pdf_h_2, float eta_i_10, float eta_o_9, uint random_state_18)
{
    float _S1536 = maskingG1(w_19.refracted, n_i_14, -1.0f, alpha_7, frame_5);
    float3  _S1537 = refractBSDF(_S1536, material_30, w_19);
    float _S1538 = refractPDF(dot_0(w_19.refracted, ggx_n_2), pdf_h_2, w_19, eta_i_10, eta_o_9);
    return SampleBSDF_x24init_0(w_19.refracted, _S1537, random_state_18, true, 1U, _S1538);
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_13, float3  ggx_n_3, float3  n_i_15, float alpha_8, AnisotropicFrame frame_6, Weights w_20, float pdf_h_3, uint random_state_19)
{
    float3  _S1539 = reflect_0(in_dir_13, ggx_n_3);
    float3  _S1540 = ((((_S1539)) * make_float3(rnorm3df(((_S1539)).x, ((_S1539)).y, ((_S1539)).z))));
    float _S1541 = maskingG1(_S1540, n_i_15, 1.0f, alpha_8, frame_6);
    float3  _S1542 = reflectBSDF(_S1541, w_20);
    float _S1543 = reflectPDF(pdf_h_3, w_20);
    return SampleBSDF_x24init_0(_S1540, _S1542, random_state_19, false, 2U, _S1543);
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_14, float3  n_15, BSDFMaterial material_31, float eta_i_11, float eta_o_10, Facets facets_6, uint random_init_0, float2  screen_space_0)
{
    float3  _S1544 = negate_0(in_dir_14);
    float _S1545 = dot_0(n_15, _S1544);
    float _S1546 = sign_0(_S1545);
    float3  n_i_16 = n_15 * make_float3 (_S1546);
    float _S1547 = (F32_abs((_S1545)));
    float _S1548 = material_31.roughness;
    float _S1549 = _S1548 * _S1548;
    AnisotropicFrame _S1550 = anisotropicFrame(material_31, n_i_16);
    SheenProfile _S1551 = sheenProfile(_S1544, n_i_16, material_31);
    CoatFrame _S1552 = coatFrame(material_31, n_i_16);
    float3  _S1553 = coatSeries(_S1552, material_31);
    Weights _S1554 = lobeWeights(in_dir_14, _S1544, n_i_16, facets_6.h, facets_6.coat_h, facets_6.h, facets_6.coat_h, _S1550, _S1551, _S1552, _S1553, material_31, eta_i_11, eta_o_10);
    Random _S1555 = draw(random_init_0, 2U);
    bool _S1556 = (_S1555.value) < (_S1554.p_sheen_velvet);
    if(_S1556)
    {
        SampleBSDF _S1557 = sheenVelvetSample(_S1544, n_i_16, _S1547, material_31, _S1554, _S1555.state);
        return _S1557;
    }
    float _S1558 = _S1555.value - _S1554.p_sheen_velvet;
    bool _S1559 = _S1558 < (_S1554.p_coat);
    if(_S1559)
    {
        SampleBSDF _S1560 = coatSample(in_dir_14, _S1544, facets_6.coat_h, _S1552, _S1554, _S1555.state);
        return _S1560;
    }
    float _S1561 = _S1558 - _S1554.p_coat;
    bool _S1562 = _S1561 < (_S1554.p_diffuse);
    if(_S1562)
    {
        SampleBSDF _S1563 = diffuseSample(_S1561, n_i_16, _S1547, material_31, _S1554, _S1555.state);
        return _S1563;
    }
    bool _S1564 = _S1561 < (_S1554.p_diffuse + _S1554.p_toon);
    if(_S1564)
    {
        ToonProfile _S1565 = toonProfile(_S1544, n_i_16, material_31);
        SampleBSDF _S1566 = toonSample(n_i_16, _S1565, _S1554, _S1555.state);
        return _S1566;
    }
    float _S1567 = vndfPDF(_S1544, facets_6.h, n_i_16, _S1547, _S1549, _S1550, _S1554.v_dot_h);
    bool _S1568 = (_S1561 - _S1554.p_toon) < (_S1554.p_diffuse + _S1554.p_refract);
    if(_S1568)
    {
        SampleBSDF _S1569 = refractSample(facets_6.h, n_i_16, _S1549, _S1550, material_31, _S1554, _S1567, eta_i_11, eta_o_10, _S1555.state);
        return _S1569;
    }
    SampleBSDF _S1570 = reflectSample(in_dir_14, facets_6.h, n_i_16, _S1549, _S1550, _S1554, _S1567, _S1555.state);
    return _S1570;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_15, float3  out_dir_3, float3  n_16, float eta_i_12, float eta_o_11)
{
    float3  _S1571 = negate_0(in_dir_15);
    float3  _S1572 = negate_0(make_float3 (eta_i_12) * _S1571 + make_float3 (eta_o_11) * out_dir_3);
    float3  _S1573 = ((((_S1572)) * make_float3(rnorm3df(((_S1572)).x, ((_S1572)).y, ((_S1572)).z))));
    float _S1574 = sign_0(dot_0(n_16, _S1571));
    float _S1575 = sign_0(dot_0(_S1572, n_16 * make_float3 (_S1574)));
    return _S1573 * make_float3 (_S1575);
}

static __device__ __noinline__ float closuresDensity_0(float3  in_dir_16, float3  out_dir_4, float3  n_17, uint offset_6, uint count_7, float wavelength_14, float blur_7, float eta_i_13, float eta_o_12, bool refracted_8, uint random_state_20)
{
    float density_8;
    FixedArray<float3 , 6>  terms_5;
    FixedArray<float, 6>  pdfs_7;
    for(;;)
    {
        float3  _S1576 = make_float3 (0.0f);
        FixedArray<float3 , 6>  _S1577 = { { _S1576, _S1576, _S1576, _S1576, _S1576, _S1576 } };
        terms_5[int(0)] = _S1576;
        terms_5[int(1)] = _S1576;
        terms_5[int(2)] = _S1576;
        terms_5[int(3)] = _S1576;
        terms_5[int(4)] = _S1576;
        terms_5[int(5)] = _S1576;
        FixedArray<float, 6>  _S1578 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S1579 = (fkClosureWeight((offset_6), (k_15)));
            float total_9 = total_8 + _S1579;
            uint k_16 = k_15 + 1U;
            k_15 = k_16;
            total_8 = total_9;
        }
        bool _S1580 = !(total_8 > 0.0f);
        if(_S1580)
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
            BSDFMaterial _S1581 = (fkClosureMaterial((offset_6), (k_15)));
            BSDFMaterial _S1582 = pathMaterial(_S1581, wavelength_14);
            BSDFMaterial _S1583 = blurred(_S1582, blur_7);
            Facets _S1584 = drawFacets(in_dir_16, n_17, _S1583, random_state_20);
            FixedArray<float3 , 6>  throughputs_4;
            FixedArray<float, 6>  lp_2;
            BSDF(in_dir_16, out_dir_4, n_17, _S1583, eta_i_13, eta_o_12, refracted_8, _S1584, &throughputs_4, &lp_2);
            float _S1585 = (fkClosureWeight((offset_6), (k_15)));
            uint _S1586 = droppedLobes(0U, _S1583);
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
                bool _S1587 = (lp_2[i_28]) > 0.0f;
                if(_S1587)
                {
                    float3  _S1588 = make_float3 (_S1585) * throughputs_4[i_28] * make_float3 (lp_2[i_28]);
                    bool _S1589 = ((_S1586 >> i_28) & 1U) == 1U;
                    float3  _S1590 = _slang_select(_S1589, _S1576,_S1588);
                    float3  _S1591 = terms_5[i_28] + _S1590;
                    terms_5[i_28] = _S1591;
                    float _S1592 = _S1585 / total_8 * lp_2[i_28];
                    float _S1593 = pdfs_7[i_28] + _S1592;
                    pdfs_7[i_28] = _S1593;
                    float density_10 = density_8 + _S1592;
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
    uint _S1594 = insertBits_0(suffix_0, 0U, 24U, 5U);
    uint _S1595 = (limits_1 | 545392672U) - (counts_6 & 3749574623U) - _S1594;
    uint _S1596 = extractBits_0(counts_6, 24U, 5U);
    uint _S1597 = extractBits_0(suffix_0, 24U, 5U);
    bool _S1598 = _S1596 == _S1597;
    bool _S1599;
    if(_S1598)
    {
        _S1599 = (_S1595 & 545392672U) == 545392672U;
    }
    else
    {
        _S1599 = false;
    }
    return _S1599;
}

__device__ uint bounceKind(uint lobe_5, bool through_3)
{
    bool _S1600 = lobe_5 == 0U;
    bool _S1601;
    if(_S1600)
    {
        _S1601 = true;
    }
    else
    {
        _S1601 = lobe_5 == 4U;
    }
    if(_S1601)
    {
        _S1601 = true;
    }
    else
    {
        _S1601 = lobe_5 == 6U;
    }
    uint _S1602 = _slang_select(_S1601, 0U,6U);
    bool _S1603 = lobe_5 == 1U;
    if(_S1603)
    {
        _S1601 = true;
    }
    else
    {
        _S1601 = through_3;
    }
    uint _S1604 = _slang_select(_S1601, 12U,_S1602);
    return _S1604;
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
    uint b_6;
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
    int _S1605;
    Shift ended_0;
    uint counts_8;
    float density_12;
    float spread_2;
    float width_4;
    float min_pdf_3;
    float sky_pdf_2;
    uint b_7;
    float spread_3;
    float width_5;
    Domain dom_4 = *first_3;
    Reservoir r_7 = *first_r_0;
    float3  _S1606 = make_float3 (0.0f);
    Shift _S1607 = Shift_x24init_0(_S1606, 0.0f);
    uint _S1608 = extractBits_0((&r_7)->path, 0U, 5U);
    uint _S1609 = extractBits_0((&r_7)->path, 5U, 5U);
    uint _S1610 = extractBits_0((&r_7)->path, 10U, 2U);
    uint _S1611 = extractBits_0((&r_7)->path, 12U, 3U);
    uint _S1612 = _S1609 - 1U;
    bool _S1613 = _S1611 == 3U;
    uint _S1614 = _slang_select(_S1613, 1U,0U);
    uint _S1615 = _S1608 + _S1614;
    bool _S1616 = _S1610 == 0U;
    uint _S1617 = _slang_select(_S1616, _S1615,_S1612);
    FKHit _S1618 = (fcptReservoirHit((r_7)));
    Domain _S1619 = dom_4;
    Reservoir _S1620 = r_7;
    float3  _S1621 = _S1619.x1 - _S1619.x0;
    float3  _S1622 = ((((_S1621)) * make_float3(rnorm3df(((_S1621)).x, ((_S1621)).y, ((_S1621)).z))));
    FKRay _S1623 = Ray_x24init_0(_S1619.x1, _S1622);
    FKRay ray_3 = _S1623;
    FKHit hit_3 = _S1619.hit;
    float3  scatter_in_0 = _S1606;
    float3  _S1624 = make_float3 (1.0f);
    float3  weight_2 = _S1624;
    float3  glowed_0 = _S1606;
    float3  extinction_in_0 = _S1606;
    float g_in_0 = 0.0f;
    uint filling_2 = 4294967295U;
    float width_6 = _S1619.width + _S1619.spread * length_0(_S1621);
    NEEVertex _S1625 = NEEVertex_x24init_0(true, 0.0f, _S1606, _S1606, _S1606);
    NEEVertex nee_vertex_1 = _S1625;
    Vertex _S1626 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    Vertex prev_1 = _S1626;
    Reservoir _S1627 = (Reservoir{});
    Reservoir chain_1 = _S1627;
    (&chain_1)->seed = _S1620.seed;
    uint _S1628 = extractBits_0(_S1620.path, 24U, 8U);
    uint strata_1 = insertBits_0(0U, _S1628, 24U, 8U);
    (&chain_1)->path = strata_1;
    uint _S1629 = (fcptMaxBounces());
    bool _S1630 = !sel_4->sums;
    uint last_b_0;
    if(_S1630)
    {
        uint _S1631 = (U32_min((_S1629), (30U)));
        last_b_0 = _S1631;
    }
    else
    {
        last_b_0 = _S1629;
    }
    float _S1632 = (fcptFilterGlossy());
    float _S1633 = 1.0f / _S1632;
    float _S1634 = (fcptFilterGlossy());
    bool _S1635 = _S1634 > 0.0f;
    float _S1636 = _slang_select(_S1635, _S1633,4.294967296e+09f);
    uint _S1637 = (fcptCaustics());
    bool _S1638 = (_S1637 & 1U) != 0U;
    uint _S1639 = _slang_select(_S1638, 0U,36U);
    bool _S1640 = (_S1637 & 2U) != 0U;
    uint _S1641 = _slang_select(_S1640, 0U,2U);
    uint _S1642 = _S1639 | _S1641;
    uint _S1643 = (fcptBounceLimits());
    uint _S1644 = extractBits_0(_S1643, 24U, 5U);
    bool _S1645 = _S1644 > 0U;
    uint limits_2;
    if(_S1645)
    {
        uint limits_3 = _S1643 - 16777216U;
        limits_2 = limits_3;
    }
    else
    {
        limits_2 = _S1643;
    }
    (&ray_3)->origin = (&dom_4)->x0;
    float _S1646 = length_0((&dom_4)->x1 - (&dom_4)->x0);
    (&hit_3)->distance = _S1646;
    FKMedium _S1647 = (fcptCameraMedium(((&ray_3)->unit_direction), ((&hit_3)->distance), (&filling_2)));
    uint _S1648 = filling_2;
    bool _S1649 = (fcptVaryingUsed());
    uint _S1650 = _slang_select(_S1649, _S1648,4294967295U);
    filling_2 = _S1650;
    scatter_in_0 = _S1647.scatter;
    extinction_in_0 = _S1647.extinction;
    g_in_0 = _S1647.g;
    Domain _S1651 = dom_4;
    Reservoir _S1652 = r_7;
    Reservoir _S1653 = chain_1;
    uint _S1654 = filling_2;
    for(;;)
    {
        bool _S1655 = (fcptVaryingUsed());
        if(_S1655)
        {
            path_done_0 = _S1654 != 4294967295U;
        }
        else
        {
            path_done_0 = false;
        }
        if(path_done_0)
        {
            float _S1656 = (fcptMajorant((_S1654)));
            bool _S1657 = _S1656 > 0.0f;
            collides_0 = _S1657;
        }
        else
        {
            bool _S1658 = any_0(scatter_in_0 > make_float3 (0.0f));
            collides_0 = _S1658;
        }
        if(replay_1)
        {
            layered_0 = 4294967295U == _S1617;
        }
        else
        {
            layered_0 = false;
        }
        if(layered_0)
        {
            layered_0 = _S1610 == 1U;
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
            ended_0 = _S1607;
            min_pdf_2 = 4.294967296e+09f;
            counts_7 = 0U;
            sky_pdf_1 = 0.0f;
            spread_1 = _S1619.spread;
            width_3 = _S1651.width;
            density_11 = 1.0f;
            throughput_3 = _S1624;
            b_6 = 4294967295U;
            path_done_0 = true;
            break;
        }
        bool _S1659 = (&prev_1)->rough;
        if(_S1659)
        {
            layered_0 = !collides_0;
        }
        else
        {
            layered_0 = false;
        }
        (&prev_1)->rough = layered_0;
        uint _S1660 = stream(_S1652.seed, 384U);
        uint tracking_0 = _S1660;
        weight_2 = _S1624;
        glowed_0 = _S1606;
        b_6 = 4294967295U;
        spectral_weight_1 = _S1624;
        density_11 = 1.0f;
        counts_7 = 0U;
        spread_1 = _S1619.spread;
        width_3 = _S1651.width;
        min_pdf_2 = 4.294967296e+09f;
        sky_pdf_1 = 0.0f;
        for(;;)
        {
            if(((&hit_3)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S1605 = int(1);
                break;
            }
            float _S1661 = (&hit_3)->distance;
            if(path_done_0)
            {
                float3  _S1662 = (&ray_3)->origin;
                float3  _S1663 = (&ray_3)->unit_direction;
                float _S1664 = (&hit_3)->distance;
                bool _S1665 = b_6 == 4294967295U;
                uint _S1666 = _slang_select(_S1665, 0U,b_6);
                uint _S1667 = (&prev_1)->lobe;
                uint _S1668 = _slang_select(_S1665, 3U,_S1667);
                float _S1669 = (fcptTrackMedium((_S1654), (_S1662), (_S1663), (_S1664), (&tracking_0), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1666), (_S1668), (_S1665)));
                wavelength_15 = _S1669;
            }
            else
            {
                if(collides_0)
                {
                    uint _S1670 = noiseAddress(_S1652.seed, b_6);
                    Random _S1671 = draw(_S1670, 10U);
                    float _S1672 = 3.0f * _S1671.value;
                    uint _S1673 = (U32_min((uint(_S1672)), (2U)));
                    float _S1674 = - (F32_log((1.0f - (_S1672 - float(_S1673))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S1673);
                    wavelength_15 = _S1674;
                }
                else
                {
                    wavelength_15 = _S1661;
                }
            }
            bool _S1675 = !(wavelength_15 < ((&hit_3)->distance));
            if(_S1675)
            {
                _S1605 = int(1);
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
                viewed_0 = (b_6 + 1U) <= last_b_0;
            }
            else
            {
                viewed_0 = false;
            }
            if(viewed_0)
            {
                float3  _S1676 = pathColor(spectral_weight_1 * glowed_0, _S1624, 0.0f);
                float3  _S1677 = _S1676 / make_float3 (density_11);
                float3  _S1678 = sel_4->glow + _S1677;
                sel_4->glow = _S1678;
            }
            else
            {
            }
            glowed_0 = _S1606;
            uint b_8 = b_6 + 1U;
            bool _S1679 = b_8 > last_b_0;
            if(_S1679)
            {
                passed_0 = true;
            }
            else
            {
                bool _S1680 = withinLimits(counts_7, limits_2);
                passed_0 = !_S1680;
            }
            if(passed_0)
            {
                _S1605 = int(0);
                ended_0 = _S1607;
                wavelength_15 = spread_1;
                threshold_0 = width_3;
                throughput_3 = spectral_weight_1;
                layer_1 = b_8;
                break;
            }
            float3  _S1681 = (&ray_3)->origin + make_float3 (wavelength_15) * (&ray_3)->unit_direction;
            (&ray_3)->origin = _S1681;
            bool _S1682 = !path_done_0;
            if(_S1682)
            {
                float3  _S1683 = flightWeight_0(scatter_in_0, extinction_in_0, wavelength_15, true);
                float3  _S1684 = spectral_weight_1 * _S1683;
                throughput_3 = _S1684;
            }
            else
            {
                float3  _S1685 = spectral_weight_1 * weight_2;
                throughput_3 = _S1685;
            }
            uint _S1686 = stream(_S1652.seed, b_8 + 320U);
            tracking_0 = _S1686;
            weight_2 = _S1624;
            float width_7 = width_3 + spread_1 * wavelength_15;
            float _S1687 = spread_1 + 3.14159274101257324f;
            bool _S1688 = !replay_1;
            if(_S1688)
            {
                diffused_0 = true;
            }
            else
            {
                bool _S1689 = b_8 == _S1617;
                if(_S1689)
                {
                    diffused_0 = _S1682;
                }
                else
                {
                    diffused_0 = false;
                }
            }
            if(diffused_0)
            {
                float3  _S1690 = (&ray_3)->origin;
                float3  _S1691 = (&ray_3)->unit_direction;
                float3  _S1692 = (&ray_3)->unit_direction;
                uint _S1693 = noiseAddress(_S1652.seed, b_8);
                float3  _S1694 = extinction_in_0;
                float3  _S1695 = extinction_in_0;
                uint2  _S1696 = make_uint2 (_S1654);
                float3  _S1697 = (&ray_3)->unit_direction;
                uint _S1698 = arrivalLobe_0(b_8, (&prev_1)->lobe);
                FKHit _S1699 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1700 = _S1699;
                ShadowContext _S1701 = ShadowContext_x24init_0(_S1694, _S1695, _S1696, _S1697, b_8, _S1698, false, wavelength_15, width_7, &_S1700, false);
                ShadowContext _S1702 = _S1701;
                TreeSample _S1703 = sampleLightTree_0(_S1690, _S1691, _S1692, 0.0f, true, _S1693, &_S1702);
                float _S1704 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S1703.dir));
                bool _S1705 = b_8 < last_b_0;
                if(_S1705)
                {
                    turned_1 = (_S1703.density) > 0.0f;
                }
                else
                {
                    turned_1 = false;
                }
                float _S1706 = _slang_select(turned_1, _S1704,0.0f);
                float3  _S1707 = throughput_3 * _S1703.radiance;
                float _S1708 = powerHeuristic(_S1703.density, _S1706);
                float3  _S1709 = pathColor(_S1707 * make_float3 (_S1704 * _S1708), _S1624, 0.0f);
                chain_throughput_1 = _S1709;
            }
            else
            {
                chain_throughput_1 = _S1606;
            }
            if(replay_1)
            {
                turned_1 = b_8 == _S1617;
            }
            else
            {
                turned_1 = false;
            }
            if(turned_1)
            {
                bool _S1710 = _S1610 == 2U;
                if(_S1710)
                {
                    float _S1711 = resamplingTarget(chain_throughput_1);
                    path_done_0 = _S1711 > 0.0f;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    Shift _S1712 = Shift_x24init_0(chain_throughput_1, 1.0f);
                    _S1605 = int(0);
                    ended_0 = _S1712;
                    wavelength_15 = _S1687;
                    threshold_0 = width_7;
                    layer_1 = b_8;
                    break;
                }
                _S1605 = int(0);
                ended_0 = _S1607;
                wavelength_15 = _S1687;
                threshold_0 = width_7;
                layer_1 = b_8;
                break;
            }
            if(replay_1)
            {
                is_inside_5 = b_8 >= last_b_0;
            }
            else
            {
                is_inside_5 = false;
            }
            if(is_inside_5)
            {
                _S1605 = int(0);
                ended_0 = _S1607;
                wavelength_15 = _S1687;
                threshold_0 = width_7;
                layer_1 = b_8;
                break;
            }
            if(_S1688)
            {
                Reservoir candidate_3 = _S1653;
                uint _S1713 = extractBits_0(_S1653.path, 24U, 8U);
                uint _S1714 = insertBits_0(0U, _S1713, 24U, 8U);
                uint _S1715 = extractBits_0(_S1653.path, 10U, 2U);
                bool _S1716 = _S1715 == 1U;
                if(_S1716)
                {
                    float3  _S1717 = safeDivide(chain_throughput_1, _S1606);
                    (&candidate_3)->radiance = _S1717;
                    bool _S1718 = blurs(_S1636, min_pdf_2);
                    uint _S1719 = suffixBounces(counts_7, _S1653.bounces, false, _S1718);
                    (&candidate_3)->bounces = _S1719;
                }
                else
                {
                    uint _S1720 = insertBits_0(_S1714, b_8 + 1U, 5U, 5U);
                    uint _S1721 = insertBits_0(_S1720, 2U, 10U, 2U);
                    (&candidate_3)->path = _S1721;
                }
                Reservoir _S1722 = withEnd(candidate_3, 0U, b_8, chain_throughput_1, counts_7);
                offer(sel_4, _S1722, chain_throughput_1 * make_float3 (scale_5) / make_float3 (density_11));
                float _S1723 = survivalProbability(abs_0(throughput_3), density_11);
                bool _S1724 = b_8 >= last_b_0;
                if(_S1724)
                {
                    passes_0 = true;
                }
                else
                {
                    bool _S1725 = _S1723 < 1.0f;
                    if(_S1725)
                    {
                        uint _S1726 = noiseAddress(_S1652.seed, b_8);
                        Random _S1727 = draw(_S1726, 8U);
                        passes_0 = _S1723 < (_S1727.value);
                    }
                    else
                    {
                        passes_0 = false;
                    }
                }
                if(passes_0)
                {
                    _S1605 = int(0);
                    ended_0 = _S1607;
                    wavelength_15 = _S1687;
                    threshold_0 = width_7;
                    layer_1 = b_8;
                    break;
                }
                float _S1728 = density_11 * _S1723;
                density_11 = _S1728;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S1729 = noiseAddress(_S1652.seed, b_8);
            float3  _S1730 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S1729, &phase_pdf_0);
            (&ray_3)->unit_direction = _S1730;
            uint _S1731 = taken(counts_7, 18U);
            float _S1732 = (F32_min((min_pdf_2), (phase_pdf_0)));
            NEEVertex _S1733 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_3)->origin, _S1606, (&ray_3)->origin);
            nee_vertex_1 = _S1733;
            Vertex _S1734 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_1 = _S1734;
            float _S1735 = (&prev_1)->pdf;
            FKRay _S1736 = ray_3;
            FKHit _S1737 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S1738 = (fcptTraverseInstanceBVH((_S1736), (true), (4.294967296e+09f), (false), (_S1737), (false)));
            hit_3 = _S1738;
            b_6 = b_8;
            spectral_weight_1 = throughput_3;
            counts_7 = _S1731;
            spread_1 = _S1687;
            width_3 = width_7;
            min_pdf_2 = _S1732;
            sky_pdf_1 = _S1735;
        }
        if(_S1605 != int(1))
        {
            spread_1 = wavelength_15;
            width_3 = threshold_0;
            b_6 = layer_1;
            path_done_0 = true;
            break;
        }
        ended_0 = _S1607;
        throughput_3 = spectral_weight_1;
        path_done_0 = false;
        break;
    }
    if(path_done_0)
    {
        return ended_0;
    }
    bool _S1739 = b_6 == 4294967295U;
    bool _S1740 = ((&hit_3)->instance_index) == 4294967295U;
    if(_S1740)
    {
        bool _S1741 = blurs(_S1636, min_pdf_2);
        Reservoir _S1742 = r_7;
        Reservoir _S1743 = chain_1;
        FKRay _S1744 = ray_3;
        Vertex _S1745 = prev_1;
        NEEVertex _S1746 = nee_vertex_1;
        Shift _S1747 = escape_0(&_S1742, replay_1, _S1617, _S1610, _S1608, _S1611, scale_5, strata_1, &_S1743, _S1606, b_6, &_S1744, throughput_3, density_11, &_S1745, &_S1746, sky_pdf_1, _S1624, 0.0f, counts_7, _S1741, sel_4);
        return _S1747;
    }
    FKHit _S1748 = hit_3;
    uint _S1749 = filling_2;
    float3  _S1750 = scatter_in_0;
    float3  _S1751 = extinction_in_0;
    float3  _S1752 = weight_2;
    float3  _S1753 = glowed_0;
    float3  _S1754 = (&ray_3)->origin + make_float3 (_S1748.distance) * (&ray_3)->unit_direction;
    (&ray_3)->origin = _S1754;
    bool _S1755 = (fcptVaryingUsed());
    if(_S1755)
    {
        path_done_0 = _S1749 != 4294967295U;
    }
    else
    {
        path_done_0 = false;
    }
    if(path_done_0)
    {
        bool _S1756 = !replay_1;
        if(_S1756)
        {
            float3  _S1757 = pathColor(throughput_3 * _S1753, _S1624, 0.0f);
            float3  _S1758 = _S1757 / make_float3 (density_11);
            float3  _S1759 = sel_4->glow + _S1758;
            sel_4->glow = _S1759;
        }
        else
        {
        }
        float3  _S1760 = throughput_3 * _S1752;
        throughput_3 = _S1760;
    }
    else
    {
        bool _S1761 = any_0(_S1751 > _S1606);
        if(_S1761)
        {
            float3  _S1762 = flightWeight_0(_S1750, _S1751, _S1748.distance, false);
            float3  _S1763 = throughput_3 * _S1762;
            throughput_3 = _S1763;
        }
        else
        {
        }
    }
    float width_8 = width_3 + spread_1 * _S1748.distance;
    float2  _S1764 = (&dom_4)->raster;
    uint _S1765 = b_6 + 1U;
    path_done_0 = false;
    float2  raster_1 = _S1764;
    layered_0 = false;
    viewed_0 = _S1739;
    b_6 = _S1765;
    width_3 = width_8;
    layer_1 = 0U;
    passed_0 = false;
    wavelength_15 = 0.0f;
    threshold_0 = 0.0f;
    diffused_0 = false;
    spectral_weight_1 = _S1624;
    uint strata_2 = strata_1;
    turned_1 = false;
    is_inside_5 = false;
    chain_throughput_1 = _S1606;
    float3  reconnection_0 = _S1606;
    passes_0 = false;
    for(;;)
    {
        uint b_9;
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
                bool _S1766 = regenerating_0(sel_4->sums);
                collides_0 = !_S1766;
            }
            if(collides_0)
            {
                passed_1 = true;
            }
            else
            {
                bool _S1767 = nextPath_0(sel_4, scale_5, _S1606, &r_7, &dom_4);
                passed_1 = !_S1767;
            }
            if(passed_1)
            {
                break;
            }
            Domain _S1768 = dom_4;
            Reservoir _S1769 = r_7;
            float3  _S1770 = _S1768.x1 - _S1768.x0;
            float3  _S1771 = ((((_S1770)) * make_float3(rnorm3df(((_S1770)).x, ((_S1770)).y, ((_S1770)).z))));
            FKRay _S1772 = Ray_x24init_0(_S1768.x1, _S1771);
            ray_3 = _S1772;
            hit_3 = _S1768.hit;
            scatter_in_0 = _S1606;
            weight_2 = _S1624;
            glowed_0 = _S1606;
            extinction_in_0 = _S1606;
            g_in_0 = 0.0f;
            filling_2 = 4294967295U;
            float width_10 = _S1768.width + _S1768.spread * length_0(_S1770);
            nee_vertex_1 = _S1625;
            prev_1 = _S1626;
            Reservoir _S1773 = (Reservoir{});
            chain_1 = _S1773;
            (&chain_1)->seed = _S1769.seed;
            uint _S1774 = extractBits_0(_S1769.path, 24U, 8U);
            uint strata_3 = insertBits_0(0U, _S1774, 24U, 8U);
            (&chain_1)->path = strata_3;
            (&ray_3)->origin = (&dom_4)->x0;
            float _S1775 = length_0((&dom_4)->x1 - (&dom_4)->x0);
            (&hit_3)->distance = _S1775;
            Domain _S1776 = dom_4;
            FKHit _S1777 = hit_3;
            uint _S1778 = filling_2;
            float3  _S1779 = scatter_in_0;
            float3  _S1780 = extinction_in_0;
            float3  _S1781 = weight_2;
            float3  _S1782 = glowed_0;
            float3  _S1783 = (&ray_3)->origin + make_float3 (_S1777.distance) * (&ray_3)->unit_direction;
            (&ray_3)->origin = _S1783;
            bool _S1784 = (fcptVaryingUsed());
            if(_S1784)
            {
                turned_2 = _S1778 != 4294967295U;
            }
            else
            {
                turned_2 = false;
            }
            if(turned_2)
            {
                bool _S1785 = !replay_1;
                if(_S1785)
                {
                    float3  _S1786 = pathColor(_S1782, _S1624, 0.0f);
                    float3  _S1787 = sel_4->glow + _S1786;
                    sel_4->glow = _S1787;
                }
                else
                {
                }
                throughput_4 = _S1781;
            }
            else
            {
                bool _S1788 = any_0(_S1780 > _S1606);
                if(_S1788)
                {
                    float3  _S1789 = flightWeight_0(_S1779, _S1780, _S1777.distance, false);
                    throughput_4 = _S1789;
                }
                else
                {
                    throughput_4 = _S1624;
                }
            }
            float width_11 = _S1776.width + _S1768.spread * _S1777.distance;
            float2  _S1790 = (&dom_4)->raster;
            uint _S1791 = (fcptMaxBounces());
            bool _S1792 = !sel_4->sums;
            if(_S1792)
            {
                uint _S1793 = (U32_min((_S1791), (30U)));
                b_9 = _S1793;
            }
            else
            {
                b_9 = _S1791;
            }
            uint _S1794 = b_9;
            raster_2 = _S1790;
            b_9 = 0U;
            last_b_1 = _S1794;
            width_9 = width_11;
            layer_2 = 0U;
            passed_1 = false;
            wavelength_16 = 0.0f;
            threshold_1 = 0.0f;
            turned_2 = false;
            is_inside_6 = false;
            layered_1 = false;
            spectral_weight_2 = _S1624;
            min_pdf_4 = 4.294967296e+09f;
            diffused_1 = false;
            counts_9 = 0U;
            density_13 = 1.0f;
            strata_2 = strata_3;
            chain_throughput_2 = _S1606;
            reconnection_1 = _S1606;
            viewed_1 = true;
            sky_pdf_3 = 0.0f;
            spread_4 = _S1768.spread;
            passes_1 = false;
            path_done_1 = false;
        }
        else
        {
            raster_2 = raster_1;
            b_9 = b_6;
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
        float2  _S1795 = make_float2 (-1.0f);
        bool _S1796 = (fcptLampsUsed());
        if(_S1796)
        {
            collides_0 = ((&hit_3)->is_point_light) == 1U;
        }
        else
        {
            collides_0 = false;
        }
        bool _S1797;
        if(replay_1)
        {
            _S1797 = b_9 == _S1608;
        }
        else
        {
            _S1797 = false;
        }
        bool _S1798;
        if(_S1797)
        {
            bool _S1799 = _S1611 == 4U;
            uint _S1800 = _slang_select(_S1799, 1U,0U);
            uint _S1801 = _S1608 + _S1800;
            bool _S1802 = _S1611 == 1U;
            if(_S1802)
            {
                _S1798 = true;
            }
            else
            {
                _S1798 = _S1611 == 2U;
            }
            uint _S1803 = _slang_select(_S1798, 1U,0U);
            _S1798 = _S1801 > (last_b_1 + _S1803);
        }
        else
        {
            _S1798 = false;
        }
        if(_S1798)
        {
            return _S1607;
        }
        bool _S1804;
        if(replay_1)
        {
            _S1804 = _S1610 == 1U;
        }
        else
        {
            _S1804 = false;
        }
        bool _S1805;
        if(_S1804)
        {
            _S1805 = b_9 == _S1609;
        }
        else
        {
            _S1805 = false;
        }
        bool _S1806;
        if(_S1805)
        {
            bool _S1807 = ((&hit_3)->instance_index) != (_S1618.instance_index);
            if(_S1807)
            {
                _S1806 = true;
            }
            else
            {
                _S1806 = ((&hit_3)->triangle_index) != (_S1618.triangle_index);
            }
        }
        else
        {
            _S1806 = false;
        }
        if(_S1806)
        {
            return _S1607;
        }
        FKMedium _S1808 = Medium_x24init_0(_S1606, _S1606, 0.0f);
        BSDFMaterial _S1809 = Material_x24init_0(_S1606, _S1606, 0.0f, 0.0f, 0.0f, 0.0f, _S1606, _S1624, 1.0f, _S1606, _S1606, 0.5f, 0.0f, 0.0f, _S1606, 0.0f, _S1606, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1624, _S1606);
        FKMedium _S1810 = _S1808;
        FKSurface _S1811 = Surface_x24init_0(_S1606, _S1606, 0.0f, &_S1809, false, 0U, 1.0f, false, &_S1810, 4294967295U, _S1606, 0U, 0U);
        FKSurface surface_11 = _S1811;
        bool _S1812 = !collides_0;
        bool scatter_2;
        bool is_inside_7;
        float3  throughput_5;
        float3  front_n_0;
        float geometry_density_0;
        if(_S1812)
        {
            uint _S1813 = noiseAddress((&r_7)->seed, b_9);
            uint _S1814 = arrivalLobe_0(b_9, (&prev_1)->lobe);
            FKSurface _S1815 = (fcptSurfaceAtPath((hit_3), ((&ray_3)->origin), (_S1813), (width_9), (layer_2), (b_9), (_S1814), ((&ray_3)->unit_direction), (raster_2)));
            surface_11 = _S1815;
            float3  _S1816 = (&(&surface_11)->material)->emissive;
            float3  _S1817 = _slang_select(passed_1, _S1606,_S1816);
            (&(&surface_11)->material)->emissive = _S1817;
            uint _S1818 = noiseAddress((&r_7)->seed, b_9);
            Random _S1819 = draw(_S1818, 9U);
            FKSurface _S1820 = surface_11;
            FKSurface _S1821 = uncovered_0(&_S1820, _S1819.value);
            surface_11 = _S1821;
            float3  _S1822 = (&surface_11)->smooth_n;
            float _S1823 = facingSign((&(&surface_11)->material)->transmission, (&surface_11)->geometry_n, (&ray_3)->unit_direction);
            bool _S1824 = _S1823 < 0.0f;
            bool _S1825 = ((&(&surface_11)->material)->transmission) > 0.0f;
            if(_S1825)
            {
                bool _S1826 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                scatter_2 = _S1826;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1827 = surface_11;
            FKSurface _S1828 = facingRay_0(&_S1827, (&ray_3)->unit_direction);
            surface_11 = _S1828;
            if(passed_1)
            {
                bool _S1829 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                is_inside_7 = _S1829;
            }
            else
            {
                is_inside_7 = scatter_2;
            }
            if(is_inside_7)
            {
                float _S1830 = (&hit_3)->distance;
                float3  _S1831 = (&(&surface_11)->material)->absorption;
                float _S1832 = upsample((&(&surface_11)->material)->absorption, wavelength_16);
                float3  _S1833 = make_float3 (_S1832);
                bool _S1834 = wavelength_16 > 0.0f;
                float3  _S1835 = _slang_select(_S1834, _S1833,_S1831);
                float3  _S1836 = beerLambert(_S1830, _S1835);
                float3  _S1837 = throughput_4 * _S1836;
                throughput_5 = _S1837;
            }
            else
            {
                throughput_5 = throughput_4;
            }
            bool _S1838 = !(&surface_11)->skip;
            float geometry_density_1 = (F32_abs((dot_0((&surface_11)->geometry_n, (&ray_3)->unit_direction)))) / ((&hit_3)->distance * (&hit_3)->distance);
            bool _S1839 = b_9 == _S1765;
            if(_S1839)
            {
                float _S1840 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1840;
            }
            else
            {
                geometry_density_0 = threshold_1;
            }
            float _S1841 = geometry_density_0;
            scatter_2 = _S1838;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S1841;
            front_n_0 = _S1822;
            turned_1 = _S1824;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            threshold_0 = threshold_1;
            throughput_5 = throughput_4;
            front_n_0 = _S1606;
            turned_1 = turned_2;
            is_inside_7 = is_inside_6;
        }
        bool _S1842;
        if(scatter_2)
        {
            _S1842 = (&prev_1)->rough;
        }
        else
        {
            _S1842 = false;
        }
        bool _S1843;
        if(_S1842)
        {
            _S1843 = ((&prev_1)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S1843 = false;
        }
        bool _S1844;
        if(_S1843)
        {
            _S1844 = !layered_1;
        }
        else
        {
            _S1844 = false;
        }
        float _S1845 = dot_0((&surface_11)->smooth_n, - (&ray_3)->unit_direction);
        bool _S1846 = (fcptDispersionUsed());
        bool _S1847;
        if(_S1846)
        {
            _S1847 = wavelength_16 == 0.0f;
        }
        else
        {
            _S1847 = false;
        }
        bool _S1848;
        if(_S1847)
        {
            _S1848 = scatter_2;
        }
        else
        {
            _S1848 = false;
        }
        bool _S1849;
        if(_S1848)
        {
            bool _S1850 = dispersive((&surface_11)->material);
            _S1849 = _S1850;
        }
        else
        {
            _S1849 = false;
        }
        float3  throughput_6;
        if(_S1849)
        {
            uint _S1851 = stream((&r_7)->seed, 512U);
            Random _S1852 = pcg(_S1851);
            uint _S1853 = extractBits_0((&r_7)->path, 25U, 7U);
            float _S1854 = (float(_S1853) + _S1852.value) / 128.0f;
            uint _S1855 = extractBits_0((&r_7)->path, 24U, 1U);
            bool _S1856 = _S1855 == 1U;
            float _S1857 = _slang_select(_S1856, _S1854,_S1852.value);
            float2  _S1858 = sampleWavelength(_S1857);
            float wavelength_17 = _S1858.x;
            float3  _S1859 = wavelengthWeights(wavelength_17);
            float3  _S1860 = _S1859 / make_float3 (_S1858.y);
            float _S1861 = upsample(throughput_5, wavelength_17);
            float3  _S1862 = make_float3 (_S1861);
            float _S1863 = upsample(scatter_in_0, wavelength_17);
            float3  _S1864 = make_float3 (_S1863);
            scatter_in_0 = _S1864;
            float _S1865 = upsample(extinction_in_0, wavelength_17);
            float3  _S1866 = make_float3 (_S1865);
            extinction_in_0 = _S1866;
            wavelength_15 = wavelength_17;
            throughput_6 = _S1862;
            spectral_weight_1 = _S1860;
        }
        else
        {
            wavelength_15 = wavelength_16;
            throughput_6 = throughput_5;
            spectral_weight_1 = spectral_weight_2;
        }
        float _S1867 = blurOf(_S1636, min_pdf_4);
        BSDFMaterial _S1868 = blurred((&surface_11)->material, _S1867);
        (&surface_11)->material = _S1868;
        uint _S1869 = _slang_select(diffused_1, _S1642,0U);
        BSDFMaterial material_32 = pathMaterial((&surface_11)->material, wavelength_15);
        bool _S1870 = (fcptHairUsed());
        bool _S1871;
        if(_S1870)
        {
            _S1871 = (dot_0((&surface_11)->hair, (&surface_11)->hair)) > 0.0f;
        }
        else
        {
            _S1871 = false;
        }
        bool _S1872;
        if(_S1871)
        {
            _S1872 = true;
        }
        else
        {
            BSDFMaterial _S1873 = material_32;
            bool _S1874 = isTranslucent_0(&_S1873);
            _S1872 = _S1874;
        }
        bool _S1875;
        if(_S1872)
        {
            _S1875 = true;
        }
        else
        {
            bool _S1876 = (material_32.transmission) > 0.0f;
            if(_S1876)
            {
                uint _S1877 = (fcptLayers((hit_3)));
                _S1875 = _S1877 == 1U;
            }
            else
            {
                _S1875 = false;
            }
        }
        float2  _S1878 = wavelengthEta(material_32, _S1845, wavelength_15);
        Facets facets_7;
        if(_S1871)
        {
            Facets _S1879 = Facets_x24init_0(_S1606, _S1606);
            facets_7 = _S1879;
        }
        else
        {
            Facets _S1880 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_32, (&surface_11)->random_state);
            facets_7 = _S1880;
        }
        bool _S1881 = ((&surface_11)->closure_count) >= 2U;
        bool _S1882 = b_9 <= last_b_1;
        bool _S1883;
        if(_S1882)
        {
            bool _S1884 = withinLimits(counts_9, limits_2);
            _S1883 = _S1884;
        }
        else
        {
            _S1883 = false;
        }
        bool _S1885 = !_S1883;
        bool _S1886;
        if(_S1885)
        {
            _S1886 = b_9 < 30U;
        }
        else
        {
            _S1886 = false;
        }
        bool _S1887;
        if(_S1886)
        {
            uint _S1888 = extractBits_0(counts_9, 24U, 5U);
            uint _S1889 = extractBits_0(limits_2, 24U, 5U);
            _S1887 = _S1888 <= _S1889;
        }
        else
        {
            _S1887 = false;
        }
        bool nee_1;
        if(scatter_2)
        {
            nee_1 = _S1883;
        }
        else
        {
            nee_1 = false;
        }
        bool _S1890;
        if(nee_1)
        {
            _S1890 = _S1881;
        }
        else
        {
            _S1890 = false;
        }
        bool nee_2;
        if(_S1890)
        {
            bool _S1891 = closuresNEE((&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1867, _S1845, _S1878.x, _S1878.y);
            nee_2 = _S1891;
        }
        else
        {
            if(nee_1)
            {
                bool _S1892 = neeDecision(material_32, _S1845, _S1878.x, _S1878.y);
                nee_2 = _S1892;
            }
            else
            {
                nee_2 = nee_1;
            }
        }
        bool _S1893;
        if(passed_1)
        {
            _S1893 = true;
        }
        else
        {
            _S1893 = layer_2 != 0U;
        }
        bool nee_3;
        if(_S1893)
        {
            nee_3 = false;
        }
        else
        {
            nee_3 = nee_2;
        }
        float3  _S1894 = emitted_0(material_32.emissive, (&ray_3)->unit_direction, front_n_0);
        float3  emission_0;
        if(collides_0)
        {
            uint _S1895 = arrivalLobe_0(b_9, (&prev_1)->lobe);
            float3  _S1896 = (fcptCalculatePointLightContrib(((&hit_3)->instance_index), ((&ray_3)->unit_direction), (b_9), (_S1895), ((&hit_3)->distance)));
            emission_0 = _S1896;
        }
        else
        {
            emission_0 = _S1894;
        }
        bool _S1897 = !replay_1;
        bool _S1898;
        if(_S1897)
        {
            _S1898 = true;
        }
        else
        {
            _S1898 = b_9 >= _S1617;
        }
        bool _S1899;
        if(_S1898)
        {
            float _S1900 = rgb_to_greyscale(emission_0);
            _S1899 = _S1900 > 0.0f;
        }
        else
        {
            _S1899 = false;
        }
        float3  emission_1;
        if(_S1899)
        {
            NEEVertex _S1901 = nee_vertex_1;
            FKHit _S1902 = hit_3;
            float _S1903 = emissionWeight_0(&_S1901, &_S1902, (&ray_3)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1903);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1904;
        if(replay_1)
        {
            _S1904 = _S1610 == 1U;
        }
        else
        {
            _S1904 = false;
        }
        bool _S1905;
        if(_S1904)
        {
            _S1905 = b_9 > _S1609;
        }
        else
        {
            _S1905 = false;
        }
        bool _S1906;
        if(_S1905)
        {
            _S1906 = b_9 == _S1608;
        }
        else
        {
            _S1906 = false;
        }
        bool _S1907;
        if(_S1906)
        {
            bool _S1908 = _S1611 == 1U;
            if(_S1908)
            {
                _S1907 = true;
            }
            else
            {
                _S1907 = _S1611 == 2U;
            }
        }
        else
        {
            _S1907 = false;
        }
        if(_S1907)
        {
            bool _S1909 = collides_0 != (_S1611 == 2U);
            if(_S1909)
            {
                return _S1607;
            }
            float3  _S1910 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
            return Shift_x24init_0(_S1910 / make_float3 ((&r_7)->jac), density_13 / (&r_7)->jac);
        }
        uint _S1911 = extractBits_0((&chain_1)->path, 10U, 2U);
        bool _S1912 = _S1911 == 1U;
        Reservoir here_0 = chain_1;
        uint _S1913 = insertBits_0(strata_2, b_9, 5U, 5U);
        uint _S1914 = insertBits_0(_S1913, 1U, 10U, 2U);
        uint _S1915 = insertBits_0(_S1914, (&prev_1)->lobe, 15U, 3U);
        bool _S1916 = (&prev_1)->inside;
        uint _S1917 = _slang_select(_S1916, 1U,0U);
        uint _S1918 = insertBits_0(_S1915, _S1917, 22U, 1U);
        (&here_0)->path = _S1918;
        uint _S1919 = (&here_0)->path;
        bool _S1920 = wavelength_15 > 0.0f;
        uint _S1921 = _slang_select(_S1920, 1U,0U);
        uint _S1922 = insertBits_0(_S1919, _S1921, 23U, 1U);
        (&here_0)->path = _S1922;
        float _S1923 = (&prev_1)->pdf * geometry_density_0;
        (&here_0)->jac = _S1923;
        fcptWithReservoirHit((&here_0), (&hit_3));
        bool _S1924;
        if(replay_1)
        {
            _S1924 = _S1610 == 1U;
        }
        else
        {
            _S1924 = false;
        }
        bool _S1925;
        if(_S1924)
        {
            _S1925 = b_9 == _S1609;
        }
        else
        {
            _S1925 = false;
        }
        bool _S1926 = b_9 == _S1617;
        bool _S1927;
        if(_S1926)
        {
            bool _S1928 = !scatter_2;
            if(_S1928)
            {
                _S1927 = true;
            }
            else
            {
                bool _S1929 = _S1610 != 1U;
                if(_S1929)
                {
                    _S1927 = _S1610 != 3U;
                }
                else
                {
                    _S1927 = false;
                }
            }
        }
        else
        {
            _S1927 = false;
        }
        bool _S1930;
        if(_S1927)
        {
            _S1930 = _S1610 == 2U;
        }
        else
        {
            _S1930 = false;
        }
        bool _S1931;
        if(_S1930)
        {
            _S1931 = !_S1844;
        }
        else
        {
            _S1931 = false;
        }
        bool _S1932;
        if(_S1931)
        {
            _S1932 = _S1611 != 4U;
        }
        else
        {
            _S1932 = false;
        }
        bool _S1933 = _S1609 == _S1608;
        bool _S1934;
        if(_S1933)
        {
            _S1934 = _S1611 == 0U;
        }
        else
        {
            _S1934 = false;
        }
        bool _S1935;
        if(_S1934)
        {
            _S1935 = ((&hit_3)->instance_index) == (_S1618.instance_index);
        }
        else
        {
            _S1935 = false;
        }
        bool _S1936;
        if(_S1935)
        {
            _S1936 = ((&hit_3)->triangle_index) == (_S1618.triangle_index);
        }
        else
        {
            _S1936 = false;
        }
        bool _S1937;
        if(_S1936)
        {
            _S1937 = _S1844;
        }
        else
        {
            _S1937 = false;
        }
        bool _S1938 = _slang_select(_S1925, _S1937,_S1932);
        bool _S1939;
        if(nee_3)
        {
            _S1939 = _slang_select(replay_1, _S1938,scatter_2);
        }
        else
        {
            _S1939 = false;
        }
        TreeSample _S1940 = TreeSample_x24init_0(_S1606, _S1606, 0.0f, 0U);
        uint2  _S1941 = make_uint2 (0U);
        float2  _S1942 = make_float2 (0.0f);
        FKHit _S1943 = Hit_x24init_0(_S1942, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1944 = _S1943;
        ShadowContext _S1945 = ShadowContext_x24init_0(_S1606, _S1606, _S1941, _S1606, 0U, 0U, false, 0.0f, 0.0f, &_S1944, false);
        bool _S1946;
        if(nee_3)
        {
            _S1946 = _S1898;
        }
        else
        {
            _S1946 = false;
        }
        ShadowContext context_5;
        if(_S1946)
        {
            uint _S1947 = arrivalLobe_0(b_9, (&prev_1)->lobe);
            FKMedium _S1948 = (fcptOutsideMedium((hit_3)));
            FKSurface _S1949 = surface_11;
            FKHit _S1950 = hit_3;
            FKMedium _S1951 = _S1948;
            ShadowContext _S1952 = shadowContext_0(&_S1949, turned_1, extinction_in_0, filling_2, (&ray_3)->unit_direction, b_9, _S1947, (&hit_3)->distance, width_9, &_S1950, _S1871, &_S1951);
            context_5 = _S1952;
        }
        else
        {
            context_5 = _S1945;
        }
        float3  lit_0;
        TreeSample light_4;
        if(_S1939)
        {
            float3  light_n_0 = (&surface_11)->smooth_n;
            float3  _S1953 = _slang_select(_S1871, _S1606,light_n_0);
            uint _S1954 = noiseAddress((&r_7)->seed, b_9);
            ShadowContext _S1955 = context_5;
            TreeSample _S1956 = sampleLightTree_0((&ray_3)->origin, _S1953, (&surface_11)->geometry_n, (&surface_11)->geometry_offset, _S1875, _S1954, &_S1955);
            bool _S1957 = any_0((_S1956.radiance) != _S1606);
            if(_S1957)
            {
                bool _S1958 = b_9 < last_b_1;
                if(_S1871)
                {
                    FKSurface _S1959 = surface_11;
                    TreeSample _S1960 = _S1956;
                    float3  _S1961 = hairLight_0(&_S1959, (&ray_3)->unit_direction, &_S1960, _S1958);
                    lit_0 = _S1961;
                }
                else
                {
                    if(_S1881)
                    {
                        TreeSample _S1962 = _S1956;
                        FKSurface _S1963 = surface_11;
                        float3  _S1964 = closuresLight_0((&ray_3)->unit_direction, &_S1962, &_S1963, wavelength_15, _S1867, _S1869, _S1878, _S1958);
                        lit_0 = _S1964;
                    }
                    else
                    {
                        float _S1965 = _S1878.x;
                        float _S1966 = _S1878.y;
                        TreeSample _S1967 = _S1956;
                        BSDFMaterial _S1968 = material_32;
                        Facets _S1969 = facets_7;
                        float3  _S1970 = lightBSDF_0((&ray_3)->unit_direction, &_S1967, (&surface_11)->smooth_n, (&surface_11)->geometry_n, &_S1968, _S1965, _S1966, _S1958, &_S1969, _S1869);
                        lit_0 = _S1970;
                    }
                }
            }
            else
            {
                lit_0 = _S1606;
            }
            light_4 = _S1956;
        }
        else
        {
            light_4 = _S1940;
            lit_0 = _S1606;
        }
        bool _S1971;
        bool viewed_2;
        bool _S1972;
        bool refracted_9;
        bool _S1973;
        bool _S1974;
        float3  throughput_7;
        float density_14;
        if(_S1925)
        {
            bool _S1975 = !_S1844;
            if(_S1975)
            {
                return _S1607;
            }
            uint _S1976 = extractBits_0((&r_7)->path, 23U, 1U);
            bool _S1977 = _S1920 != (_S1976 == 1U);
            if(_S1977)
            {
                return _S1607;
            }
            float3  throughput_8 = throughput_6 * make_float3 (geometry_density_0);
            float density_15 = density_13 * geometry_density_0;
            if(_S1933)
            {
                _S1971 = _S1611 == 1U;
            }
            else
            {
                _S1971 = false;
            }
            if(_S1971)
            {
                float3  _S1978 = pathColor(throughput_8 * emission_1, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S1978 / make_float3 ((&r_7)->jac), density_15 / (&r_7)->jac);
            }
            if(_S1933)
            {
                viewed_2 = _S1611 == 0U;
            }
            else
            {
                viewed_2 = false;
            }
            if(viewed_2)
            {
                bool _S1979 = !nee_3;
                if(_S1979)
                {
                    path_done_0 = true;
                }
                else
                {
                    float _S1980 = rgb_to_greyscale(light_4.radiance);
                    path_done_0 = !(_S1980 > 0.0f);
                }
                if(path_done_0)
                {
                    return _S1607;
                }
                float3  _S1981 = pathColor(throughput_8 * lit_0, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S1981 / make_float3 ((&r_7)->jac), density_15 / (&r_7)->jac);
            }
            if(_S1933)
            {
                _S1972 = _S1611 == 4U;
            }
            else
            {
                _S1972 = false;
            }
            if(_S1972)
            {
                bool _S1982 = !nee_3;
                if(_S1982)
                {
                    return _S1607;
                }
                if(_S1871)
                {
                    Facets _S1983 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_32, (&surface_11)->random_state);
                    facets_7 = _S1983;
                }
                if(_S1881)
                {
                    float _S1984 = _S1878.x;
                    float _S1985 = _S1878.y;
                    float _S1986 = environmentPdf_0((&r_7)->dir);
                    float3  _S1987 = closuresSky_0((&ray_3)->unit_direction, (&r_7)->dir, (&surface_11)->smooth_n, (&surface_11)->geometry_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1867, _S1869, _S1984, _S1985, is_inside_7, (&surface_11)->random_state, _S1986, b_9 + 1U);
                    float3  _S1988 = pathColor(throughput_8 * (_S1987 * (&r_7)->radiance), spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1988 / make_float3 ((&r_7)->jac), density_15 / (&r_7)->jac);
                }
                bool _S1989 = (fcptWorldReadsPath());
                if(_S1989)
                {
                    float _S1990 = environmentPdf_0((&r_7)->dir);
                    FKSurface _S1991 = surface_11;
                    BSDFMaterial _S1992 = material_32;
                    Facets _S1993 = facets_7;
                    FixedArray<float3 , 6>  terms_6;
                    FixedArray<float, 6>  pdfs_8;
                    float3  _S1994 = skyLobes_0((&ray_3)->unit_direction, (&r_7)->dir, &_S1991, &_S1992, _S1878, is_inside_7, &_S1993, _S1990, _S1869, &terms_6, &pdfs_8);
                    uint _S1995 = b_9 + 1U;
                    FixedArray<float3 , 6>  _S1996 = terms_6;
                    FixedArray<float, 6>  _S1997 = pdfs_8;
                    float3  _S1998 = skyColor_0((&r_7)->dir, &_S1996, &_S1997, _S1995);
                    float3  _S1999 = pathColor(throughput_8 * (_S1998 * (&r_7)->radiance), spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1999 / make_float3 ((&r_7)->jac), density_15 / (&r_7)->jac);
                }
                float _S2000 = environmentPdf_0((&r_7)->dir);
                FKSurface _S2001 = surface_11;
                BSDFMaterial _S2002 = material_32;
                Facets _S2003 = facets_7;
                FixedArray<float3 , 6>  terms_7;
                FixedArray<float, 6>  pdfs_9;
                float3  _S2004 = skyLobes_0((&ray_3)->unit_direction, (&r_7)->dir, &_S2001, &_S2002, _S1878, is_inside_7, &_S2003, _S2000, _S1869, &terms_7, &pdfs_9);
                float3  _S2005 = pathColor(throughput_8 * _S2004 * (&r_7)->radiance, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S2005 / make_float3 ((&r_7)->jac), density_15 / (&r_7)->jac);
            }
            uint _S2006 = extractBits_0((&r_7)->path, 21U, 1U);
            bool _S2007 = nee_3 != (_S2006 == 1U);
            if(_S2007)
            {
                return _S1607;
            }
            throughput_7 = throughput_8;
            density_14 = density_15;
        }
        else
        {
            if(replay_1)
            {
                _S1971 = _S1926;
            }
            else
            {
                _S1971 = false;
            }
            if(_S1971)
            {
                bool _S2008 = !scatter_2;
                if(_S2008)
                {
                    viewed_2 = true;
                }
                else
                {
                    bool _S2009 = _S1610 != 1U;
                    if(_S2009)
                    {
                        viewed_2 = _S1610 != 3U;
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
                bool _S2010 = _S1610 == 2U;
                if(_S2010)
                {
                    path_done_0 = nee_3;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    path_done_0 = !_S1844;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    path_done_0 = _S1611 == 4U;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    if(_S1871)
                    {
                        return _S1607;
                    }
                    uint _S2011 = noiseAddress((&r_7)->seed, b_9);
                    FKRay _S2012 = ray_3;
                    FKSurface _S2013 = surface_11;
                    Facets _S2014 = facets_7;
                    ShadowContext _S2015 = context_5;
                    SkySample _S2016 = sampleSky_0(&_S2012, &_S2013, wavelength_15, _S1867, _S1869, _S1878, is_inside_7, _S2011, &_S2014, &_S2015);
                    float3  _S2017 = pathColor(throughput_6 * _S2016.color, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2017, 1.0f);
                }
                if(_S2010)
                {
                    path_done_0 = nee_3;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    path_done_0 = !_S1844;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    float _S2018 = rgb_to_greyscale(light_4.radiance);
                    bool _S2019 = !(_S2018 > 0.0f);
                    if(_S2019)
                    {
                        return _S1607;
                    }
                    float3  _S2020 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2020, 1.0f);
                }
                if(_S1616)
                {
                    path_done_0 = _S1611 == 2U;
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
                    float3  _S2021 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2021, 1.0f);
                }
                if(_S1616)
                {
                    path_done_0 = _S1611 == 1U;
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
                    path_done_0 = !_S1844;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    float3  _S2022 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2022, 1.0f);
                }
                return _S1607;
            }
            else
            {
                if(_S1897)
                {
                    _S1972 = scatter_2;
                }
                else
                {
                    _S1972 = false;
                }
                if(_S1972)
                {
                    bool _S2023 = b_9 > 0U;
                    if(_S2023)
                    {
                        Reservoir candidate_4 = chain_1;
                        if(_S1912)
                        {
                            float3  _S2024 = safeDivide(throughput_6 * emission_1, chain_throughput_2);
                            (&candidate_4)->radiance = _S2024;
                        }
                        else
                        {
                            if(_S1844)
                            {
                                candidate_4 = here_0;
                            }
                        }
                        float3  _S2025 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                        Reservoir _S2026 = withEnd(candidate_4, 1U, b_9, _S2025, counts_9);
                        offer(sel_4, _S2026, _S2025 * make_float3 (scale_5) / make_float3 (density_13));
                    }
                    else
                    {
                        float3  _S2027 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                        float3  _S2028 = clampContribution(_S2027, sel_4->clamps.x / scale_5);
                        float3  _S2029 = sel_4->glow + _S2028;
                        sel_4->glow = _S2029;
                    }
                    if(nee_3)
                    {
                        float3  _S2030 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_15);
                        Reservoir candidate_5 = chain_1;
                        if(_S1912)
                        {
                            float3  _S2031 = safeDivide(_S2030, chain_throughput_2);
                            (&candidate_5)->radiance = _S2031;
                            bool _S2032 = blurs(_S1636, min_pdf_4);
                            uint _S2033 = suffixBounces(counts_9, (&chain_1)->bounces, false, _S2032);
                            (&candidate_5)->bounces = _S2033;
                        }
                        else
                        {
                            if(_S1844)
                            {
                                candidate_5 = here_0;
                                uint _S2034 = insertBits_0((&candidate_5)->path, 1U, 21U, 1U);
                                (&candidate_5)->path = _S2034;
                                (&candidate_5)->dir = light_4.dir;
                                (&candidate_5)->radiance = light_4.radiance;
                            }
                            else
                            {
                                uint _S2035 = insertBits_0(strata_2, b_9 + 1U, 5U, 5U);
                                uint _S2036 = insertBits_0(_S2035, 2U, 10U, 2U);
                                (&candidate_5)->path = _S2036;
                            }
                        }
                        Reservoir _S2037 = withEnd(candidate_5, 0U, b_9, _S2030, counts_9);
                        offer(sel_4, _S2037, _S2030 * make_float3 (scale_5) / make_float3 (density_13));
                    }
                    if(nee_3)
                    {
                        refracted_9 = !_S1871;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        bool _S2038 = environmentMapped_0();
                        _S1973 = _S2038;
                    }
                    else
                    {
                        _S1973 = false;
                    }
                    if(_S1973)
                    {
                        _S1974 = b_9 < last_b_1;
                    }
                    else
                    {
                        _S1974 = false;
                    }
                    if(_S1974)
                    {
                        uint _S2039 = noiseAddress((&r_7)->seed, b_9);
                        FKRay _S2040 = ray_3;
                        FKSurface _S2041 = surface_11;
                        Facets _S2042 = facets_7;
                        ShadowContext _S2043 = context_5;
                        SkySample _S2044 = sampleSky_0(&_S2040, &_S2041, wavelength_15, _S1867, _S1869, _S1878, is_inside_7, _S2039, &_S2042, &_S2043);
                        float3  _S2045 = pathColor(throughput_6 * _S2044.color, spectral_weight_1, wavelength_15);
                        Reservoir candidate_6 = chain_1;
                        if(_S1912)
                        {
                            float3  _S2046 = safeDivide(_S2045, chain_throughput_2);
                            (&candidate_6)->radiance = _S2046;
                            bool _S2047 = blurs(_S1636, min_pdf_4);
                            uint _S2048 = suffixBounces(counts_9, (&chain_1)->bounces, false, _S2047);
                            (&candidate_6)->bounces = _S2048;
                        }
                        else
                        {
                            if(_S1844)
                            {
                                candidate_6 = here_0;
                                uint _S2049 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S2049;
                                (&candidate_6)->dir = _S2044.dir;
                                (&candidate_6)->radiance = _S2044.radiance;
                            }
                            else
                            {
                                uint _S2050 = insertBits_0(strata_2, b_9 + 1U, 5U, 5U);
                                uint _S2051 = insertBits_0(_S2050, 2U, 10U, 2U);
                                (&candidate_6)->path = _S2051;
                            }
                        }
                        Reservoir _S2052 = withEnd(candidate_6, 4U, b_9, _S2045, counts_9);
                        offer(sel_4, _S2052, _S2045 * make_float3 (scale_5) / make_float3 (density_13));
                    }
                }
            }
            throughput_7 = throughput_6;
            density_14 = density_13;
        }
        if(scatter_2)
        {
            if(_S1883)
            {
                _S1971 = true;
            }
            else
            {
                _S1971 = _S1887;
            }
        }
        else
        {
            _S1971 = false;
        }
        uint last_b_2;
        uint counts_10;
        uint b_10;
        bool wrong_side_0;
        bool _S2053;
        bool last_0;
        bool _S2054;
        bool _S2055;
        bool straight_0;
        bool _S2056;
        bool _S2057;
        bool _S2058;
        bool _S2059;
        bool _S2060;
        bool _S2061;
        bool _S2062;
        bool _S2063;
        bool _S2064;
        bool _S2065;
        bool _S2066;
        bool collides_1;
        bool _S2067;
        bool _S2068;
        bool _S2069;
        bool _S2070;
        bool diffused_2;
        bool _S2071;
        bool passes_2;
        bool _S2072;
        bool _S2073;
        bool _S2074;
        bool _S2075;
        bool _S2076;
        bool _S2077;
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
        if(_S1971)
        {
            if(replay_1)
            {
                viewed_2 = _S1926;
            }
            else
            {
                viewed_2 = false;
            }
            uint _S2078 = extractBits_0((&r_7)->path, 15U, 3U);
            uint _S2079 = extractBits_0((&r_7)->path, 18U, 3U);
            uint _S2080 = _slang_select(_S1925, _S2079,_S2078);
            float3  _S2081 = (&r_7)->dir;
            bool refracted_10 = _S2080 == 1U;
            SampleBSDF _S2082 = SampleBSDF_x24init_0(_S1606, _S1606, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_6 = _S2082;
            if(_S1881)
            {
                _S1972 = !_S1871;
            }
            else
            {
                _S1972 = false;
            }
            Facets facets_8;
            BSDFMaterial material_33;
            if(_S1972)
            {
                ClosurePick_0 _S2083 = closuresPick_0((&ray_3)->unit_direction, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1867, (&surface_11)->random_state);
                bool _S2084 = (_S2083.total_4) > 0.0f;
                if(_S2084)
                {
                    material_33 = _S2083.material_26;
                    facets_8 = _S2083.facets_4;
                }
                else
                {
                    material_33 = material_32;
                    facets_8 = facets_7;
                }
                sky_pdf_4 = _S2083.total_4;
            }
            else
            {
                material_33 = material_32;
                sky_pdf_4 = 1.0f;
                facets_8 = facets_7;
            }
            if(viewed_2)
            {
                uint _S2085 = extractBits_0((&r_7)->path, 22U, 1U);
                bool _S2086 = is_inside_7 != (_S2085 == 1U);
                if(_S2086)
                {
                    return _S1607;
                }
                bool _S2087 = _S1610 == 1U;
                if(_S2087)
                {
                    float3  _S2088 = (fcptHitPosition((_S1618)));
                    reconnection_2 = _S2088;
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
                    BSDFMaterial _S2089 = material_33;
                    bool _S2090 = isTranslucent_0(&_S2089);
                    if(_S2090)
                    {
                        refracted_9 = _S2080 == 0U;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        float3  _S2091 = (&surface_11)->smooth_n;
                        float3  _S2092 = (&r_7)->dir;
                        float3  _S2093 = reconnection_2 - (&ray_3)->origin;
                        float3  _S2094 = _slang_select(_S2087, _S2093,_S2092);
                        _S1973 = (dot_0(_S2091, _S2094) * _S1845) < 0.0f;
                    }
                    else
                    {
                        _S1973 = false;
                    }
                    refracted_9 = _S1973;
                }
                if(_S2087)
                {
                    float3  _S2095 = (&ray_3)->origin;
                    float _S2096 = (&surface_11)->geometry_offset;
                    float3  _S2097 = (&surface_11)->smooth_n;
                    float3  _S2098 = - (&surface_11)->smooth_n;
                    bool _S2099 = is_inside_7 != refracted_9;
                    float3  _S2100 = _slang_select(_S2099, _S2098,_S2097);
                    float3  _S2101 = reconnection_2 - (_S2095 + make_float3 (_S2096) * _S2100);
                    float3  _S2102 = ((((_S2101)) * make_float3(rnorm3df(((_S2101)).x, ((_S2101)).y, ((_S2101)).z))));
                    throughput_9 = _S2102;
                }
                else
                {
                    throughput_9 = _S2081;
                }
                bool _S2103 = !_S1871;
                if(_S2103)
                {
                    bool _S2104 = wrongSide_0(is_inside_7, refracted_9, throughput_9, (&surface_11)->geometry_n);
                    _S1973 = _S2104;
                }
                else
                {
                    _S1973 = false;
                }
                if(_S1973)
                {
                    return _S1607;
                }
                float3  _S2105 = reconnection_2;
                reconnection_2 = throughput_9;
                last_b_2 = _S2080;
                throughput_9 = _S2105;
                wrong_side_0 = false;
            }
            else
            {
                bool _S2106 = !_S1925;
                if(_S2106)
                {
                    if(_S1881)
                    {
                        refracted_9 = !_S1871;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        _S1973 = !(sky_pdf_4 > 0.0f);
                    }
                    else
                    {
                        _S1973 = false;
                    }
                    if(_S1973)
                    {
                        if(replay_1)
                        {
                            return _S1607;
                        }
                        b_10 = b_9;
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
                        uint _S2107 = b_10 + 1U;
                        raster_1 = _S1795;
                        b_6 = _S2107;
                        diffused_0 = diffused_2;
                        is_inside_5 = is_inside_8;
                        chain_throughput_1 = chain_throughput_3;
                        reconnection_0 = reconnection_2;
                        passes_0 = passes_2;
                        continue;
                    }
                    SampleBSDF bsdf_sampled_0;
                    if(_S1871)
                    {
                        SampleBSDF _S2108 = (fcptSampleHair(((&surface_11)->hair), (material_33.albedo), (material_33.specular_tint), ((&ray_3)->unit_direction), ((&surface_11)->random_state)));
                        bsdf_sampled_0 = _S2108;
                    }
                    else
                    {
                        SampleBSDF _S2109 = sampleBSDF((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_33, _S1878.x, _S1878.y, facets_8, (&surface_11)->random_state, _S1942);
                        bsdf_sampled_0 = _S2109;
                    }
                    if(_S1871)
                    {
                        _S1974 = !(((&bsdf_sampled_0)->pdf) > 0.0f);
                    }
                    else
                    {
                        _S1974 = false;
                    }
                    if(_S1974)
                    {
                        if(replay_1)
                        {
                            return _S1607;
                        }
                        b_10 = b_9;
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
                        uint _S2107 = b_10 + 1U;
                        raster_1 = _S1795;
                        b_6 = _S2107;
                        diffused_0 = diffused_2;
                        is_inside_5 = is_inside_8;
                        chain_throughput_1 = chain_throughput_3;
                        reconnection_0 = reconnection_2;
                        passes_0 = passes_2;
                        continue;
                    }
                    bool _S2110 = !_S1871;
                    if(_S2110)
                    {
                        bool _S2111 = wrongSide_0(is_inside_7, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n);
                        wrong_side_0 = _S2111;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        _S2053 = (material_33.transmission) > 0.0f;
                    }
                    else
                    {
                        _S2053 = false;
                    }
                    if(_S2053)
                    {
                        last_0 = (material_33.roughness) > 0.0f;
                    }
                    else
                    {
                        last_0 = false;
                    }
                    if(last_0)
                    {
                        float _S2112 = _S1878.x;
                        float _S2113 = _S1878.y;
                        Facets _S2114 = drawFacets((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_33, (&bsdf_sampled_0)->random_state);
                        SampleBSDF _S2115 = sampleBSDF((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_33, _S2112, _S2113, _S2114, (&bsdf_sampled_0)->random_state, _S1942);
                        (&bsdf_sampled_0)->unit_direction = _S2115.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S2115.refracted;
                        (&bsdf_sampled_0)->throughput = _S2115.throughput;
                        (&bsdf_sampled_0)->lobe = _S2115.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S2116 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n)) * (&surface_11)->geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S2116;
                        }
                    }
                    if(_S1881)
                    {
                        _S2054 = _S2110;
                    }
                    else
                    {
                        _S2054 = false;
                    }
                    if(_S2054)
                    {
                        float3  _S2117 = (&bsdf_sampled_0)->throughput * make_float3 (sky_pdf_4);
                        (&bsdf_sampled_0)->throughput = _S2117;
                    }
                    uint _S2118 = (&bsdf_sampled_0)->lobe;
                    float3  _S2119 = (&bsdf_sampled_0)->unit_direction;
                    bool _S2120 = (&bsdf_sampled_0)->refracted;
                    lobe_6 = bsdf_sampled_0;
                    float _S2121 = (&bsdf_sampled_0)->pdf;
                    float _S2122 = _slang_select(wrong_side_0, 0.0f,_S2121);
                    (&lobe_6)->pdf = _S2122;
                    reconnection_2 = _S2119;
                    last_b_2 = _S2118;
                    refracted_9 = _S2120;
                }
                else
                {
                    reconnection_2 = _S2081;
                    last_b_2 = _S2080;
                    wrong_side_0 = false;
                    refracted_9 = refracted_10;
                }
                throughput_9 = reconnection_1;
            }
            if(viewed_2)
            {
                _S1973 = true;
            }
            else
            {
                _S1973 = _S1925;
            }
            if(_S1973)
            {
                if(_S1871)
                {
                    SampleBSDF _S2123 = (fcptConnectHair(((&surface_11)->hair), (material_33.albedo), (material_33.specular_tint), ((&ray_3)->unit_direction), (reconnection_2)));
                    lobe_6 = _S2123;
                }
                else
                {
                    bool _S2124 = !_S1881;
                    if(_S2124)
                    {
                        _S1974 = true;
                    }
                    else
                    {
                        _S1974 = sky_pdf_4 > 0.0f;
                    }
                    if(_S1974)
                    {
                        float3  _S2125 = (&ray_3)->unit_direction;
                        float3  _S2126 = negate_0(_S2125);
                        float _S2127 = sign_0(_S1845);
                        float3  _S2128 = (&surface_11)->smooth_n * make_float3 (_S2127);
                        float _S2129 = dot_0(_S2128, reconnection_2);
                        float _S2130 = material_33.roughness;
                        float _S2131 = _S2130 * _S2130;
                        AnisotropicFrame _S2132 = anisotropicFrame(material_33, _S2128);
                        SheenProfile _S2133 = sheenProfile(_S2126, _S2128, material_33);
                        CoatFrame _S2134 = coatFrame(material_33, _S2128);
                        float3  _S2135 = coatSeries(_S2134, material_33);
                        float3  _S2136 = reflectedHalf(_S2125, reconnection_2);
                        bool _S2137 = last_b_2 == 1U;
                        if(_S2137)
                        {
                            float3  _S2138 = refractedHalf(_S2125, reconnection_2, (&surface_11)->smooth_n, _S1878.x, _S1878.y);
                            throughput_10 = _S2138;
                        }
                        else
                        {
                            throughput_10 = _S2136;
                        }
                        Facets _S2139 = facets_8;
                        float3  _S2140 = facets_8.coat_h;
                        bool _S2141 = (dot_0(_S2140, _S2140)) > 0.0f;
                        float3  _S2142 = _slang_select(_S2141, _S2136,_S1606);
                        float _S2143 = _S1878.x;
                        float _S2144 = _S1878.y;
                        Weights _S2145 = lobeWeights(_S2125, _S2126, _S2128, facets_8.h, _S2139.coat_h, throughput_10, _S2142, _S2132, _S2133, _S2134, _S2135, material_33, _S2143, _S2144);
                        switch(last_b_2)
                        {
                        case 0U:
                            {
                                float _S2146 = diffusePDF(_S2129, (F32_abs((_S1845))), material_33, _S2145);
                                float3  _S2147 = diffuseBSDF(reconnection_2, _S2128, material_33, _S2145);
                                spread_5 = _S2146;
                                throughput_11 = _S2147;
                                break;
                            }
                        case 1U:
                            {
                                float _S2148 = dot_0(reconnection_2, throughput_10);
                                float _S2149 = vndfPDF(_S2126, throughput_10, _S2128, (F32_abs((_S1845))), _S2131, _S2132, _S2145.v_dot_h);
                                float _S2150 = refractPDF(_S2148, _S2149, _S2145, _S2143, _S2144);
                                float _S2151 = maskingG1(reconnection_2, _S2128, -1.0f, _S2131, _S2132);
                                float3  _S2152 = refractBSDF(_S2151, material_33, _S2145);
                                spread_5 = _S2150;
                                throughput_11 = _S2152;
                                break;
                            }
                        case 4U:
                            {
                                float _S2153 = sheenVelvetPDF(_S2129, (F32_abs((_S1845))), _S2145);
                                float3  _S2154 = sheenVelvetBSDF(reconnection_2, _S2126, _S2136, _S2128, material_33, _S2145);
                                spread_5 = _S2153;
                                throughput_11 = _S2154;
                                break;
                            }
                        case 5U:
                            {
                                float _S2155 = coatPDF(_S2126, _S2142, _S2134, _S2145);
                                float3  _S2156 = coatBSDF(_S2145);
                                spread_5 = _S2155;
                                throughput_11 = _S2156;
                                break;
                            }
                        case 6U:
                            {
                                ToonProfile _S2157 = toonProfile(_S2126, _S2128, material_33);
                                float _S2158 = toonPDF(reconnection_2, _S2128, _S2157, _S2145);
                                float3  _S2159 = toonBSDF(reconnection_2, _S2128, _S2157, _S2145);
                                spread_5 = _S2158;
                                throughput_11 = _S2159;
                                break;
                            }
                        default:
                            {
                                float _S2160 = vndfPDF(_S2126, throughput_10, _S2128, (F32_abs((_S1845))), _S2131, _S2132, _S2145.v_dot_h);
                                float _S2161 = reflectPDF(_S2160, _S2145);
                                float _S2162 = maskingG1(reconnection_2, _S2128, 1.0f, _S2131, _S2132);
                                float3  _S2163 = reflectBSDF(_S2162, _S2145);
                                spread_5 = _S2161;
                                throughput_11 = _S2163;
                                break;
                            }
                        }
                        bool _S2164 = spread_5 > 0.0f;
                        if(_S2164)
                        {
                            if(_S1881)
                            {
                                float3  lobe_throughput_0 = throughput_11 * make_float3 (sky_pdf_4);
                                chain_throughput_3 = lobe_throughput_0;
                            }
                            else
                            {
                                chain_throughput_3 = throughput_11;
                            }
                            SampleBSDF _S2165 = SampleBSDF_x24init_0(reconnection_2, chain_throughput_3, (&surface_11)->random_state, _S2137, last_b_2, spread_5);
                            lobe_6 = _S2165;
                        }
                    }
                }
            }
            bool _S2166 = last_b_2 == 0U;
            if(_S2166)
            {
                _S1974 = true;
            }
            else
            {
                _S1974 = last_b_2 == 4U;
            }
            if(_S1974)
            {
                _S2053 = true;
            }
            else
            {
                _S2053 = last_b_2 == 6U;
            }
            BSDFMaterial _S2167 = material_33;
            BSDFMaterial _S2168 = material_33;
            bool _S2169 = last_b_2 == 5U;
            float _S2170 = _slang_select(_S2169, _S2168.coat_roughness,_S2167.roughness);
            bool _S2171 = !_S1871;
            if(_S2171)
            {
                last_0 = !_S2053;
            }
            else
            {
                last_0 = false;
            }
            if(last_0)
            {
                bool _S2172 = _S2170 == 0.0f;
                if(_S2172)
                {
                    _S2054 = true;
                }
                else
                {
                    bool _S2173 = last_b_2 == 1U;
                    if(_S2173)
                    {
                        _S2054 = (_S1878.x) == (_S1878.y);
                    }
                    else
                    {
                        _S2054 = false;
                    }
                }
            }
            else
            {
                _S2054 = false;
            }
            if(_S2171)
            {
                _S2055 = last_b_2 == 1U;
            }
            else
            {
                _S2055 = false;
            }
            if(_S2055)
            {
                straight_0 = (material_33.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_1)
            {
                _S2056 = _S2171;
            }
            else
            {
                _S2056 = false;
            }
            if(_S2056)
            {
                _S2057 = last_b_2 == 1U;
            }
            else
            {
                _S2057 = false;
            }
            if(_S2057)
            {
                _S2058 = (_S1878.x) == (_S1878.y);
            }
            else
            {
                _S2058 = false;
            }
            if(_S1885)
            {
                _S2059 = !straight_0;
            }
            else
            {
                _S2059 = false;
            }
            if(_S2059)
            {
                _S2060 = true;
            }
            else
            {
                if(_S2171)
                {
                    uint _S2174 = droppedLobes(_S1869, material_33);
                    _S2060 = ((_S2174 >> last_b_2) & 1U) == 1U;
                }
                else
                {
                    _S2060 = false;
                }
            }
            if(_S2060)
            {
                if(replay_1)
                {
                    return _S1607;
                }
                b_10 = b_9;
                path_done_0 = true;
                layered_0 = layered_1;
                viewed_0 = _S2058;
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
                uint _S2107 = b_10 + 1U;
                raster_1 = _S1795;
                b_6 = _S2107;
                diffused_0 = diffused_2;
                is_inside_5 = is_inside_8;
                chain_throughput_1 = chain_throughput_3;
                reconnection_0 = reconnection_2;
                passes_0 = passes_2;
                continue;
            }
            BSDFMaterial _S2175 = material_33;
            bool _S2176 = isTranslucent_0(&_S2175);
            if(_S2176)
            {
                _S2061 = _S2166;
            }
            else
            {
                _S2061 = false;
            }
            if(_S2061)
            {
                _S2062 = (dot_0(reconnection_2, (&surface_11)->geometry_n)) < 0.0f;
            }
            else
            {
                _S2062 = false;
            }
            bool _S2177 = ((&lobe_6)->pdf) > 0.0f;
            if(_S2177)
            {
                if(_S2053)
                {
                    _S2063 = true;
                }
                else
                {
                    _S2063 = ((&lobe_6)->pdf * (&prev_1)->cos / ((&hit_3)->distance * (&hit_3)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S2063 = false;
            }
            bool _S2178 = ((&lobe_6)->pdf) > 0.0f;
            if(_S2178)
            {
                if(_S2053)
                {
                    _S2064 = true;
                }
                else
                {
                    _S2064 = _S2170 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S2064 = false;
            }
            bool _S2179 = _S1611 == 1U;
            if(_S2179)
            {
                _S2065 = true;
            }
            else
            {
                _S2065 = _S1611 == 2U;
            }
            bool _S2180 = environmentMapped_0();
            if(nee_3)
            {
                _S2066 = !_S2054;
            }
            else
            {
                _S2066 = false;
            }
            if(_S2066)
            {
                collides_1 = !wrong_side_0;
            }
            else
            {
                collides_1 = false;
            }
            if(collides_1)
            {
                _S2067 = ((&lobe_6)->pdf) > 0.0f;
            }
            else
            {
                _S2067 = false;
            }
            if(_S2067)
            {
                if(_S1925)
                {
                    _S2068 = _S2063;
                }
                else
                {
                    _S2068 = false;
                }
                if(_S2068)
                {
                    if(_S2065)
                    {
                        _S2069 = true;
                    }
                    else
                    {
                        if(_S1933)
                        {
                            _S2069 = _S1613;
                        }
                        else
                        {
                            _S2069 = false;
                        }
                        if(_S2069)
                        {
                            _S2070 = _S2180;
                        }
                        else
                        {
                            _S2070 = false;
                        }
                        _S2069 = _S2070;
                    }
                }
                else
                {
                    _S2069 = false;
                }
                if(_S2069)
                {
                    _S2070 = true;
                }
                else
                {
                    bool _S2181 = !_S1925;
                    if(_S2181)
                    {
                        _S2070 = b_9 < last_b_1;
                    }
                    else
                    {
                        _S2070 = false;
                    }
                    if(_S2070)
                    {
                        bool _S2182 = !viewed_2;
                        if(_S2182)
                        {
                            diffused_2 = true;
                        }
                        else
                        {
                            if(_S2064)
                            {
                                if(_S2065)
                                {
                                    diffused_2 = true;
                                }
                                else
                                {
                                    bool _S2183 = _S1610 == 3U;
                                    if(_S2183)
                                    {
                                        diffused_2 = _S2180;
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
                    _S2070 = diffused_2;
                }
                _S2068 = _S2070;
            }
            else
            {
                _S2068 = false;
            }
            float _S2184 = (&lobe_6)->pdf;
            if(_S1881)
            {
                _S2069 = _S2171;
            }
            else
            {
                _S2069 = false;
            }
            if(_S2069)
            {
                if(_S2068)
                {
                    _S2070 = true;
                }
                else
                {
                    _S2070 = _S1636 < 4.294967296e+09f;
                }
            }
            else
            {
                _S2070 = false;
            }
            if(_S2070)
            {
                if(refracted_9)
                {
                    diffused_2 = true;
                }
                else
                {
                    BSDFMaterial _S2185 = material_33;
                    bool _S2186 = isTranslucent_0(&_S2185);
                    if(_S2186)
                    {
                        diffused_2 = _S2166;
                    }
                    else
                    {
                        diffused_2 = false;
                    }
                    if(diffused_2)
                    {
                        _S2071 = (dot_0((&surface_11)->smooth_n, reconnection_2) * _S1845) < 0.0f;
                    }
                    else
                    {
                        _S2071 = false;
                    }
                    diffused_2 = _S2071;
                }
                float _S2187 = closuresDensity_0((&ray_3)->unit_direction, reconnection_2, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1867, _S1878.x, _S1878.y, diffused_2, (&surface_11)->random_state);
                spread_5 = _S2187;
            }
            else
            {
                spread_5 = _S2184;
            }
            if(nee_3)
            {
                diffused_2 = !_S2054;
            }
            else
            {
                diffused_2 = false;
            }
            if(diffused_2)
            {
                _S2071 = !wrong_side_0;
            }
            else
            {
                _S2071 = false;
            }
            if(_S2071)
            {
                float3  _S2188 = (&surface_11)->smooth_n;
                float3  _S2189 = - (&surface_11)->smooth_n;
                float3  _S2190 = _slang_select(_S2062, _S2189,_S2188);
                float3  _S2191 = (&ray_3)->origin;
                float3  _S2192 = (&surface_11)->smooth_n;
                float3  _S2193 = _slang_select(_S1875, _S1606,_S2192);
                NEEVertex _S2194 = NEEVertex_x24init_0(false, spread_5, _S2191, _S2193, (&ray_3)->origin + make_float3 ((&surface_11)->geometry_offset) * _S2190);
                nee_vertex_1 = _S2194;
            }
            else
            {
                if(_S1871)
                {
                    passes_2 = true;
                }
                else
                {
                    passes_2 = last_b_2 != 1U;
                }
                if(passes_2)
                {
                    _S2072 = true;
                }
                else
                {
                    _S2072 = (_S1878.x) != (_S1878.y);
                }
                if(_S2072)
                {
                    (&nee_vertex_1)->none = true;
                }
            }
            if(_S1925)
            {
                bool _S2195 = !_S2063;
                if(_S2195)
                {
                    return _S1607;
                }
                bool _S2196 = _S1611 != 1U;
                if(_S2196)
                {
                    passes_2 = _S1611 != 2U;
                }
                else
                {
                    passes_2 = false;
                }
                if(passes_2)
                {
                    if(_S1933)
                    {
                        path_done_0 = _S1613;
                    }
                    else
                    {
                        path_done_0 = false;
                    }
                    if(path_done_0)
                    {
                        float _S2197 = _slang_select(nee_3, spread_5,0.0f);
                        float _S2198 = escapeWeight_0(_S2197, (&r_7)->dir);
                        density_16 = _S2198;
                    }
                    else
                    {
                        density_16 = 1.0f;
                    }
                    bool _S2199 = _S1609 < _S1608;
                    if(_S2199)
                    {
                        bool _S2200 = suffixWithin(counts_9, (&r_7)->bounces, limits_2);
                        path_done_0 = !_S2200;
                    }
                    else
                    {
                        path_done_0 = false;
                    }
                    if(path_done_0)
                    {
                        return _S1607;
                    }
                    bool _S2201 = blurs(_S1636, (F32_min((min_pdf_4), (spread_5))));
                    if(_S2199)
                    {
                        if(_S2201)
                        {
                            path_done_0 = true;
                        }
                        else
                        {
                            uint _S2202 = extractBits_0((&r_7)->bounces, 31U, 1U);
                            path_done_0 = _S2202 == 1U;
                        }
                    }
                    else
                    {
                        path_done_0 = false;
                    }
                    if(path_done_0)
                    {
                        return _S1607;
                    }
                    return Shift_x24init_0(throughput_7 * ((&lobe_6)->throughput * make_float3 ((&lobe_6)->pdf)) * (&r_7)->radiance * make_float3 (density_16) / make_float3 ((&r_7)->jac), density_14 * (&lobe_6)->pdf / (&r_7)->jac);
                }
                float3  _S2203 = throughput_7 * make_float3 ((&lobe_6)->pdf);
                float _S2204 = density_14 * (&lobe_6)->pdf;
                throughput_10 = _S2203;
                density_16 = _S2204;
            }
            else
            {
                throughput_10 = throughput_7;
                density_16 = density_14;
            }
            uint _S2205 = (fcptLayers((hit_3)));
            bool _S2206 = _S2205 > 1U;
            if(_S2206)
            {
                passes_2 = (last_b_2 == 1U) != passed_1;
            }
            else
            {
                passes_2 = false;
            }
            if(viewed_2)
            {
                _S2072 = passes_2;
            }
            else
            {
                _S2072 = false;
            }
            if(_S2072)
            {
                return _S1607;
            }
            if(replay_1)
            {
                _S2073 = b_9 <= _S1617;
            }
            else
            {
                _S2073 = false;
            }
            if(_S2073)
            {
                _S2074 = _S1844;
            }
            else
            {
                _S2074 = false;
            }
            if(_S2074)
            {
                _S2075 = _S2063;
            }
            else
            {
                _S2075 = false;
            }
            if(_S2075)
            {
                _S2076 = true;
            }
            else
            {
                if(viewed_2)
                {
                    _S2076 = !_S2064;
                }
                else
                {
                    _S2076 = false;
                }
            }
            if(_S2076)
            {
                return _S1607;
            }
            if(viewed_2)
            {
                float3  _S2207 = throughput_10 * ((&lobe_6)->throughput * make_float3 ((&lobe_6)->pdf));
                float _S2208 = (&lobe_6)->pdf;
                throughput_11 = _S2207;
                density_17 = _S2208;
            }
            else
            {
                float3  _S2209 = throughput_10 * max_0((&lobe_6)->throughput, _S1606);
                throughput_11 = _S2209;
                density_17 = density_16;
            }
            if(_S1897)
            {
                _S2077 = !_S1912;
            }
            else
            {
                _S2077 = false;
            }
            bool _S2210;
            if(_S2077)
            {
                _S2210 = _S1844;
            }
            else
            {
                _S2210 = false;
            }
            bool _S2211;
            if(_S2210)
            {
                _S2211 = _S2063;
            }
            else
            {
                _S2211 = false;
            }
            if(_S2211)
            {
                chain_1 = here_0;
                uint _S2212 = insertBits_0((&chain_1)->path, last_b_2, 18U, 3U);
                uint _S2213 = _slang_select(nee_3, 1U,0U);
                uint _S2214 = insertBits_0(_S2212, _S2213, 21U, 1U);
                (&chain_1)->path = _S2214;
                float _S2215 = (&chain_1)->jac * (&lobe_6)->pdf;
                (&chain_1)->jac = _S2215;
                (&chain_1)->dir = reconnection_2;
                uint _S2216 = counts_9 & 3749574623U;
                (&chain_1)->bounces = _S2216;
                chain_throughput_3 = throughput_11;
            }
            else
            {
                chain_throughput_3 = chain_throughput_2;
            }
            Vertex _S2217 = Vertex_x24init_0(_S2064, last_b_2, (&lobe_6)->pdf, (F32_abs((dot_0((&surface_11)->geometry_n, reconnection_2)))), is_inside_7);
            prev_1 = _S2217;
            bool _S2218 = !_S2054;
            bool _S2219;
            if(_S2218)
            {
                _S2219 = !straight_0;
            }
            else
            {
                _S2219 = false;
            }
            bool _S2220;
            if(_S2219)
            {
                _S2220 = !passes_2;
            }
            else
            {
                _S2220 = false;
            }
            if(_S2220)
            {
                float _S2221 = (F32_min((min_pdf_4), (spread_5)));
                min_pdf_5 = _S2221;
            }
            else
            {
                min_pdf_5 = min_pdf_4;
            }
            bool _S2222 = !straight_0;
            bool _S2223;
            if(_S2222)
            {
                _S2223 = !passes_2;
            }
            else
            {
                _S2223 = false;
            }
            if(_S2223)
            {
                uint _S2224 = bounceKind(last_b_2, _S2062);
                uint _S2225 = taken(counts_9, _S2224);
                counts_10 = _S2225;
                diffused_3 = _S2053;
            }
            else
            {
                counts_10 = counts_9;
                diffused_3 = diffused_1;
            }
            bool _S2226 = last_b_2 == 1U;
            bool _S2227;
            if(_S2226)
            {
                _S2227 = (_S1878.x) == (_S1878.y);
            }
            else
            {
                _S2227 = false;
            }
            float sky_pdf_5 = _slang_select(_S2227, sky_pdf_3,spread_5);
            float _S2228 = _slang_select(_S1871, 0.0f,sky_pdf_5);
            float _S2229 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_6)->pdf))))), (3.14159274101257324f)));
            float _S2230 = _slang_select(_S2218, _S2229,0.0f);
            float _S2231 = spread_4 + _S2230;
            bool _S2232;
            if(refracted_9)
            {
                _S2232 = !_S2062;
            }
            else
            {
                _S2232 = false;
            }
            if(_S2232)
            {
                bool _S2233 = !is_inside_7;
                is_inside_8 = _S2233;
            }
            else
            {
                is_inside_8 = is_inside_7;
            }
            FKSurface _S2234 = surface_11;
            bool _S2235 = boundsVolume_0(&_S2234);
            bool _S2236;
            if(_S2235)
            {
                _S2236 = !passes_2;
            }
            else
            {
                _S2236 = false;
            }
            if(_S2236)
            {
                FKSurface faced_2 = surface_11;
                float3  _S2237 = (&surface_11)->geometry_n;
                float3  _S2238 = - (&surface_11)->geometry_n;
                float3  _S2239 = _slang_select(turned_1, _S2238,_S2237);
                (&faced_2)->geometry_n = _S2239;
                FKMedium _S2240 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S2241 = (fcptOutsideMedium((hit_3)));
                FKSurface _S2242 = faced_2;
                FKMedium _S2243 = _S2240;
                FKMedium _S2244 = _S2241;
                MediumSides _S2245 = mediumSides_0(&_S2242, &_S2243, filling_2, (&ray_3)->unit_direction, &_S2244);
                bool _S2246 = ((dot_0(reconnection_2, (&surface_11)->geometry_n)) > 0.0f) == ((dot_0((&surface_11)->geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S2247 = _slang_select(_S2246, _S2245.front.scatter,_S2245.behind.scatter);
                scatter_in_0 = _S2247;
                float3  _S2248 = scatter_in_0;
                float _S2249 = upsample(scatter_in_0, wavelength_15);
                float3  _S2250 = make_float3 (_S2249);
                float3  _S2251 = _slang_select(_S1920, _S2250,_S2248);
                scatter_in_0 = _S2251;
                float3  _S2252 = _slang_select(_S2246, _S2245.front.extinction,_S2245.behind.extinction);
                extinction_in_0 = _S2252;
                float3  _S2253 = extinction_in_0;
                float _S2254 = upsample(extinction_in_0, wavelength_15);
                float3  _S2255 = make_float3 (_S2254);
                float3  _S2256 = _slang_select(_S1920, _S2255,_S2253);
                extinction_in_0 = _S2256;
                float _S2257 = _slang_select(_S2246, _S2245.front.g,_S2245.behind.g);
                g_in_0 = _S2257;
                uint _S2258 = _S2245.fillings.x;
                uint _S2259 = _S2245.fillings.y;
                uint _S2260 = _slang_select(_S2246, _S2259,_S2258);
                bool _S2261 = (fcptVaryingUsed());
                uint _S2262 = _slang_select(_S2261, _S2260,4294967295U);
                filling_2 = _S2262;
            }
            (&ray_3)->unit_direction = reconnection_2;
            bool _S2263 = !passes_2;
            if(_S2263)
            {
                float _S2264 = (&surface_11)->geometry_offset;
                float _S2265 = _slang_select(straight_0, 0.0f,_S2264);
                float3  _S2266 = (&surface_11)->smooth_n;
                float3  _S2267 = - (&surface_11)->smooth_n;
                bool _S2268 = is_inside_8 != _S2062;
                float3  _S2269 = _slang_select(_S2268, _S2267,_S2266);
                float3  _S2270 = (&ray_3)->origin + make_float3 (_S2265) * _S2269;
                (&ray_3)->origin = _S2270;
            }
            throughput_10 = throughput_11;
            density_16 = density_17;
            viewed_2 = _S2058;
            reconnection_2 = throughput_9;
            sky_pdf_4 = _S2228;
            spread_5 = _S2231;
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
        bool _S2271 = !scatter_2;
        if(_S2271)
        {
            _S1972 = true;
        }
        else
        {
            _S1972 = straight_0;
        }
        if(_S1972)
        {
            refracted_9 = true;
        }
        else
        {
            refracted_9 = passes_2;
        }
        if(refracted_9)
        {
            _S1973 = last_b_1 < 30U;
        }
        else
        {
            _S1973 = false;
        }
        if(_S1973)
        {
            uint last_b_3 = last_b_1 + 1U;
            last_b_2 = last_b_3;
        }
        else
        {
            last_b_2 = last_b_1;
        }
        if(_S2271)
        {
            _S1974 = true;
        }
        else
        {
            _S1974 = straight_0;
        }
        uint counts_11;
        if(_S1974)
        {
            uint _S2272 = counted(counts_10, 24U);
            counts_11 = _S2272;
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
        bool _S2273 = b_9 >= last_b_2;
        if(_S2273)
        {
            if(nee_3)
            {
                _S2053 = true;
            }
            else
            {
                _S2053 = _S2271;
            }
        }
        else
        {
            _S2053 = false;
        }
        if(_S1885)
        {
            bool _S2274 = !_S1887;
            last_0 = _S2274;
        }
        else
        {
            last_0 = _S2053;
        }
        if(replay_1)
        {
            _S2054 = last_0;
        }
        else
        {
            _S2054 = false;
        }
        if(_S2054)
        {
            return _S1607;
        }
        if(_S1897)
        {
            if(collides_0)
            {
                float3  _S2275 = pathColor(throughput_10 * emission_1, spectral_weight_1, wavelength_15);
                Reservoir candidate_7 = chain_1;
                uint _S2276 = extractBits_0((&chain_1)->path, 10U, 2U);
                bool _S2277 = _S2276 == 1U;
                if(_S2277)
                {
                    float3  _S2278 = safeDivide(_S2275, chain_throughput_3);
                    (&candidate_7)->radiance = _S2278;
                }
                Reservoir _S2279 = withEnd(candidate_7, 2U, b_9, _S2275, counts_11);
                offer(sel_4, _S2279, _S2275 * make_float3 (scale_5) / make_float3 (density_16));
            }
            if(collides_0)
            {
                _S2055 = true;
            }
            else
            {
                _S2055 = scatter_2;
            }
            if(_S2055)
            {
                float _S2280 = survivalProbability(abs_0(throughput_10), density_16);
                density_17 = _S2280;
            }
            else
            {
                density_17 = 1.0f;
            }
            if(last_0)
            {
                _S2056 = true;
            }
            else
            {
                bool _S2281 = density_17 < 1.0f;
                if(_S2281)
                {
                    uint _S2282 = noiseAddress((&r_7)->seed, b_9);
                    Random _S2283 = draw(_S2282, 8U);
                    _S2056 = density_17 < (_S2283.value);
                }
                else
                {
                    _S2056 = false;
                }
            }
            if(_S2056)
            {
                b_10 = b_9;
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
                uint _S2107 = b_10 + 1U;
                raster_1 = _S1795;
                b_6 = _S2107;
                diffused_0 = diffused_2;
                is_inside_5 = is_inside_8;
                chain_throughput_1 = chain_throughput_3;
                reconnection_0 = reconnection_2;
                passes_0 = passes_2;
                continue;
            }
            float _S2284 = density_16 * density_17;
            density_17 = _S2284;
        }
        else
        {
            density_17 = density_16;
        }
        uint _S2285 = layer_2 ^ 1U;
        uint _S2286 = _slang_select(passes_2, _S2285,0U);
        if(passes_2)
        {
            (&prev_1)->rough = false;
            (&hit_3)->distance = 0.0f;
            b_10 = b_9;
            path_done_0 = path_done_1;
            layered_0 = wrong_side_0;
            viewed_0 = viewed_2;
            last_b_0 = last_b_2;
            width_3 = width_9;
            layer_1 = _S2286;
            passed_0 = passes_2;
            throughput_3 = throughput_10;
            min_pdf_2 = min_pdf_5;
            diffused_2 = diffused_3;
            counts_7 = counts_11;
            density_11 = density_17;
            sky_pdf_1 = sky_pdf_4;
            spread_1 = spread_5;
            passes_2 = false;
            uint _S2107 = b_10 + 1U;
            raster_1 = _S1795;
            b_6 = _S2107;
            diffused_0 = diffused_2;
            is_inside_5 = is_inside_8;
            chain_throughput_1 = chain_throughput_3;
            reconnection_0 = reconnection_2;
            passes_0 = passes_2;
            continue;
        }
        if(straight_0)
        {
            _S2055 = true;
        }
        else
        {
            _S2055 = _S1871;
        }
        if(_S2055)
        {
            _S2056 = true;
        }
        else
        {
            _S2056 = collides_0;
        }
        bool _S2287 = !_S2056;
        if(_S2287)
        {
            hit_3 = _S1943;
        }
        FKRay _S2288 = ray_3;
        float _S2289 = distance_3(reconnection_2, (&ray_3)->origin) * 1.0010000467300415f;
        if(replay_1)
        {
            _S2057 = _S1926;
        }
        else
        {
            _S2057 = false;
        }
        if(_S2057)
        {
            _S2058 = _S1610 == 1U;
        }
        else
        {
            _S2058 = false;
        }
        float _S2290 = _slang_select(_S2058, _S2289,4.294967296e+09f);
        FKHit _S2291 = (fcptTraverseInstanceBVH((_S2288), (_S1812), (_S2290), (!_S1871), (hit_3), (viewed_2)));
        hit_3 = _S2291;
        if(replay_1)
        {
            _S2059 = _S1926;
        }
        else
        {
            _S2059 = false;
        }
        if(_S2059)
        {
            _S2060 = _S1610 == 1U;
        }
        else
        {
            _S2060 = false;
        }
        if(_S2060)
        {
            _S2061 = ((&hit_3)->instance_index) == (_S1618.instance_index);
        }
        else
        {
            _S2061 = false;
        }
        if(_S2061)
        {
            _S2062 = ((&hit_3)->triangle_index) == (_S1618.triangle_index);
        }
        else
        {
            _S2062 = false;
        }
        if(_S2062)
        {
            (&hit_3)->uv = _S1618.uv;
            float _S2292 = distance_3(reconnection_2, (&ray_3)->origin);
            (&hit_3)->distance = _S2292;
        }
        if(replay_1)
        {
            _S2063 = _S1926;
        }
        else
        {
            _S2063 = false;
        }
        if(_S2063)
        {
            _S2064 = _S1610 == 3U;
        }
        else
        {
            _S2064 = false;
        }
        if(_S2064)
        {
            _S2065 = ((&hit_3)->instance_index) != 4294967295U;
        }
        else
        {
            _S2065 = false;
        }
        if(_S2065)
        {
            return _S1607;
        }
        Reservoir _S2293 = r_7;
        Reservoir _S2294 = chain_1;
        uint _S2295 = filling_2;
        for(;;)
        {
            bool _S2296 = (fcptVaryingUsed());
            if(_S2296)
            {
                _S2066 = _S2295 != 4294967295U;
            }
            else
            {
                _S2066 = false;
            }
            if(_S2066)
            {
                float _S2297 = (fcptMajorant((_S2295)));
                bool _S2298 = _S2297 > 0.0f;
                collides_1 = _S2298;
            }
            else
            {
                bool _S2299 = any_0(scatter_in_0 > make_float3 (0.0f));
                collides_1 = _S2299;
            }
            if(replay_1)
            {
                _S2067 = _S1926;
            }
            else
            {
                _S2067 = false;
            }
            if(_S2067)
            {
                _S2068 = _S1610 == 1U;
            }
            else
            {
                _S2068 = false;
            }
            if(_S2068)
            {
                _S2069 = collides_1;
            }
            else
            {
                _S2069 = false;
            }
            if(_S2069)
            {
                ended_0 = _S1607;
                diffused_2 = diffused_3;
                min_pdf_3 = min_pdf_5;
                counts_8 = counts_11;
                sky_pdf_2 = sky_pdf_4;
                spread_2 = spread_5;
                width_4 = width_9;
                density_12 = density_17;
                throughput_9 = throughput_10;
                b_10 = b_9;
                _S2070 = true;
                break;
            }
            bool _S2300 = (&prev_1)->rough;
            if(_S2300)
            {
                _S2070 = !collides_1;
            }
            else
            {
                _S2070 = false;
            }
            (&prev_1)->rough = _S2070;
            uint _S2301 = b_9 + 320U;
            bool _S2302 = b_9 == 4294967295U;
            uint _S2303 = _slang_select(_S2302, 384U,_S2301);
            uint _S2304 = stream(_S2293.seed, _S2303);
            uint tracking_1 = _S2304;
            weight_2 = _S1624;
            glowed_0 = _S1606;
            b_10 = b_9;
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
                    _S1605 = int(2);
                    break;
                }
                float _S2305 = (&hit_3)->distance;
                if(_S2066)
                {
                    float3  _S2306 = (&ray_3)->origin;
                    float3  _S2307 = (&ray_3)->unit_direction;
                    float _S2308 = (&hit_3)->distance;
                    bool _S2309 = b_10 == 4294967295U;
                    uint _S2310 = _slang_select(_S2309, 0U,b_10);
                    uint _S2311 = (&prev_1)->lobe;
                    uint _S2312 = _slang_select(_S2309, 3U,_S2311);
                    float _S2313 = (fcptTrackMedium((_S2295), (_S2306), (_S2307), (_S2308), (&tracking_1), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S2310), (_S2312), (_S2309)));
                    spread_3 = _S2313;
                }
                else
                {
                    if(collides_1)
                    {
                        uint _S2314 = noiseAddress(_S2293.seed, b_10);
                        Random _S2315 = draw(_S2314, 10U);
                        float _S2316 = 3.0f * _S2315.value;
                        uint _S2317 = (U32_min((uint(_S2316)), (2U)));
                        float _S2318 = - (F32_log((1.0f - (_S2316 - float(_S2317))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S2317);
                        spread_3 = _S2318;
                    }
                    else
                    {
                        spread_3 = _S2305;
                    }
                }
                bool _S2319 = !(spread_3 < ((&hit_3)->distance));
                if(_S2319)
                {
                    _S1605 = int(2);
                    break;
                }
                fcptScattered((scatter_in_0), (extinction_in_0));
                if(_S2066)
                {
                    _S2071 = _S1897;
                }
                else
                {
                    _S2071 = false;
                }
                if(_S2071)
                {
                    _S2072 = (b_10 + 1U) <= last_b_2;
                }
                else
                {
                    _S2072 = false;
                }
                if(_S2072)
                {
                    float3  _S2320 = pathColor(throughput_11 * glowed_0, spectral_weight_1, wavelength_15);
                    float3  _S2321 = _S2320 / make_float3 (density_12);
                    float3  _S2322 = sel_4->glow + _S2321;
                    sel_4->glow = _S2322;
                }
                else
                {
                }
                glowed_0 = _S1606;
                uint b_11 = b_10 + 1U;
                bool _S2323 = b_11 > last_b_2;
                if(_S2323)
                {
                    _S2073 = true;
                }
                else
                {
                    bool _S2324 = withinLimits(counts_8, limits_2);
                    _S2073 = !_S2324;
                }
                if(_S2073)
                {
                    _S1605 = int(1);
                    ended_0 = _S1607;
                    spread_3 = spread_2;
                    width_5 = width_4;
                    throughput_9 = throughput_11;
                    b_7 = b_11;
                    break;
                }
                float3  _S2325 = (&ray_3)->origin + make_float3 (spread_3) * (&ray_3)->unit_direction;
                (&ray_3)->origin = _S2325;
                bool _S2326 = !_S2066;
                if(_S2326)
                {
                    float3  _S2327 = flightWeight_0(scatter_in_0, extinction_in_0, spread_3, true);
                    float3  _S2328 = throughput_11 * _S2327;
                    throughput_9 = _S2328;
                }
                else
                {
                    if(_S1920)
                    {
                        float _S2329 = upsample(weight_2, wavelength_15);
                        float3  _S2330 = throughput_11 * make_float3 (_S2329);
                        throughput_9 = _S2330;
                    }
                    else
                    {
                        float3  _S2331 = throughput_11 * weight_2;
                        throughput_9 = _S2331;
                    }
                }
                uint _S2332 = stream(_S2293.seed, b_11 + 320U);
                tracking_1 = _S2332;
                weight_2 = _S1624;
                float width_12 = width_4 + spread_2 * spread_3;
                float _S2333 = spread_2 + 3.14159274101257324f;
                if(_S1897)
                {
                    _S2074 = true;
                }
                else
                {
                    bool _S2334 = b_11 == _S1617;
                    if(_S2334)
                    {
                        _S2074 = _S2326;
                    }
                    else
                    {
                        _S2074 = false;
                    }
                }
                float3  f_15;
                if(_S2074)
                {
                    float3  _S2335 = (&ray_3)->origin;
                    float3  _S2336 = (&ray_3)->unit_direction;
                    float3  _S2337 = (&ray_3)->unit_direction;
                    uint _S2338 = noiseAddress(_S2293.seed, b_11);
                    float3  _S2339 = extinction_in_0;
                    float3  _S2340 = extinction_in_0;
                    uint2  _S2341 = make_uint2 (_S2295);
                    float3  _S2342 = (&ray_3)->unit_direction;
                    uint _S2343 = arrivalLobe_0(b_11, (&prev_1)->lobe);
                    FKHit _S2344 = _S1943;
                    ShadowContext _S2345 = ShadowContext_x24init_0(_S2339, _S2340, _S2341, _S2342, b_11, _S2343, false, spread_3, width_12, &_S2344, false);
                    ShadowContext _S2346 = _S2345;
                    TreeSample _S2347 = sampleLightTree_0(_S2335, _S2336, _S2337, 0.0f, true, _S2338, &_S2346);
                    float _S2348 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S2347.dir));
                    bool _S2349 = b_11 < last_b_2;
                    if(_S2349)
                    {
                        _S2075 = (_S2347.density) > 0.0f;
                    }
                    else
                    {
                        _S2075 = false;
                    }
                    float _S2350 = _slang_select(_S2075, _S2348,0.0f);
                    float3  _S2351 = throughput_9 * _S2347.radiance;
                    float _S2352 = powerHeuristic(_S2347.density, _S2350);
                    float3  _S2353 = pathColor(_S2351 * make_float3 (_S2348 * _S2352), spectral_weight_1, wavelength_15);
                    f_15 = _S2353;
                }
                else
                {
                    f_15 = _S1606;
                }
                if(replay_1)
                {
                    _S2075 = b_11 == _S1617;
                }
                else
                {
                    _S2075 = false;
                }
                if(_S2075)
                {
                    bool _S2354 = _S1610 == 2U;
                    if(_S2354)
                    {
                        float _S2355 = resamplingTarget(f_15);
                        _S2076 = _S2355 > 0.0f;
                    }
                    else
                    {
                        _S2076 = false;
                    }
                    if(_S2076)
                    {
                        Shift _S2356 = Shift_x24init_0(f_15, 1.0f);
                        _S1605 = int(1);
                        ended_0 = _S2356;
                        spread_3 = _S2333;
                        width_5 = width_12;
                        b_7 = b_11;
                        break;
                    }
                    _S1605 = int(1);
                    ended_0 = _S1607;
                    spread_3 = _S2333;
                    width_5 = width_12;
                    b_7 = b_11;
                    break;
                }
                if(replay_1)
                {
                    _S2076 = b_11 >= last_b_2;
                }
                else
                {
                    _S2076 = false;
                }
                if(_S2076)
                {
                    _S1605 = int(1);
                    ended_0 = _S1607;
                    spread_3 = _S2333;
                    width_5 = width_12;
                    b_7 = b_11;
                    break;
                }
                if(_S1897)
                {
                    Reservoir candidate_8 = _S2294;
                    uint _S2357 = extractBits_0(_S2294.path, 24U, 8U);
                    uint _S2358 = insertBits_0(0U, _S2357, 24U, 8U);
                    uint _S2359 = extractBits_0(_S2294.path, 10U, 2U);
                    bool _S2360 = _S2359 == 1U;
                    if(_S2360)
                    {
                        float3  _S2361 = safeDivide(f_15, chain_throughput_3);
                        (&candidate_8)->radiance = _S2361;
                        bool _S2362 = blurs(_S1636, min_pdf_3);
                        uint _S2363 = suffixBounces(counts_8, _S2294.bounces, false, _S2362);
                        (&candidate_8)->bounces = _S2363;
                    }
                    else
                    {
                        uint _S2364 = insertBits_0(_S2358, b_11 + 1U, 5U, 5U);
                        uint _S2365 = insertBits_0(_S2364, 2U, 10U, 2U);
                        (&candidate_8)->path = _S2365;
                    }
                    Reservoir _S2366 = withEnd(candidate_8, 0U, b_11, f_15, counts_8);
                    offer(sel_4, _S2366, f_15 * make_float3 (scale_5) / make_float3 (density_12));
                    float _S2367 = survivalProbability(abs_0(throughput_9), density_12);
                    bool _S2368 = b_11 >= last_b_2;
                    if(_S2368)
                    {
                        _S2077 = true;
                    }
                    else
                    {
                        bool _S2369 = _S2367 < 1.0f;
                        if(_S2369)
                        {
                            uint _S2370 = noiseAddress(_S2293.seed, b_11);
                            Random _S2371 = draw(_S2370, 8U);
                            _S2077 = _S2367 < (_S2371.value);
                        }
                        else
                        {
                            _S2077 = false;
                        }
                    }
                    if(_S2077)
                    {
                        _S1605 = int(1);
                        ended_0 = _S1607;
                        spread_3 = _S2333;
                        width_5 = width_12;
                        b_7 = b_11;
                        break;
                    }
                    float _S2372 = density_12 * _S2367;
                    density_12 = _S2372;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S2373 = noiseAddress(_S2293.seed, b_11);
                float3  _S2374 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S2373, &phase_pdf_1);
                (&ray_3)->unit_direction = _S2374;
                uint _S2375 = taken(counts_8, 18U);
                float _S2376 = (F32_min((min_pdf_3), (phase_pdf_1)));
                NEEVertex _S2377 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_3)->origin, _S1606, (&ray_3)->origin);
                nee_vertex_1 = _S2377;
                Vertex _S2378 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_8);
                prev_1 = _S2378;
                float _S2379 = (&prev_1)->pdf;
                FKRay _S2380 = ray_3;
                FKHit _S2381 = (fcptTraverseInstanceBVH((_S2380), (true), (4.294967296e+09f), (false), (_S1943), (false)));
                hit_3 = _S2381;
                b_10 = b_11;
                throughput_11 = throughput_9;
                counts_8 = _S2375;
                spread_2 = _S2333;
                width_4 = width_12;
                min_pdf_3 = _S2376;
                diffused_2 = false;
                sky_pdf_2 = _S2379;
            }
            if(_S1605 != int(2))
            {
                spread_2 = spread_3;
                width_4 = width_5;
                b_10 = b_7;
                _S2070 = true;
                break;
            }
            ended_0 = _S1607;
            throughput_9 = throughput_11;
            _S2070 = false;
            break;
        }
        if(_S2070)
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
            layer_1 = _S2286;
            passed_0 = passes_2;
            throughput_3 = throughput_9;
            min_pdf_2 = min_pdf_3;
            counts_7 = counts_8;
            density_11 = density_12;
            sky_pdf_1 = sky_pdf_2;
            spread_1 = spread_2;
            passes_2 = false;
            uint _S2107 = b_10 + 1U;
            raster_1 = _S1795;
            b_6 = _S2107;
            diffused_0 = diffused_2;
            is_inside_5 = is_inside_8;
            chain_throughput_1 = chain_throughput_3;
            reconnection_0 = reconnection_2;
            passes_0 = passes_2;
            continue;
        }
        if(viewed_2)
        {
            _S2071 = b_10 == b_9;
        }
        else
        {
            _S2071 = false;
        }
        bool _S2382 = ((&hit_3)->instance_index) == 4294967295U;
        if(_S2382)
        {
            if(replay_1)
            {
                _S2072 = b_10 >= last_b_2;
            }
            else
            {
                _S2072 = false;
            }
            if(_S2072)
            {
                _S2073 = !straight_0;
            }
            else
            {
                _S2073 = false;
            }
            if(_S2073)
            {
                return _S1607;
            }
            if(replay_1)
            {
                bool _S2383 = blurs(_S1636, min_pdf_3);
                Reservoir _S2384 = r_7;
                Reservoir _S2385 = chain_1;
                FKRay _S2386 = ray_3;
                Vertex _S2387 = prev_1;
                NEEVertex _S2388 = nee_vertex_1;
                Shift _S2389 = escape_0(&_S2384, replay_1, _S1617, _S1610, _S1608, _S1611, scale_5, strata_2, &_S2385, chain_throughput_3, b_10, &_S2386, throughput_9, density_12, &_S2387, &_S2388, sky_pdf_2, spectral_weight_1, wavelength_15, counts_8, _S2383, sel_4);
                return _S2389;
            }
            bool _S2390 = b_10 < last_b_2;
            if(_S2390)
            {
                _S2074 = true;
            }
            else
            {
                _S2074 = straight_0;
            }
            if(_S2074)
            {
                bool _S2391 = blurs(_S1636, min_pdf_3);
                Reservoir _S2392 = r_7;
                Reservoir _S2393 = chain_1;
                FKRay _S2394 = ray_3;
                Vertex _S2395 = prev_1;
                NEEVertex _S2396 = nee_vertex_1;
                Shift _S2397 = escape_0(&_S2392, replay_1, _S1617, _S1610, _S1608, _S1611, scale_5, strata_2, &_S2393, chain_throughput_3, b_10, &_S2394, throughput_9, density_12, &_S2395, &_S2396, sky_pdf_2, spectral_weight_1, wavelength_15, counts_8, _S2391, sel_4);
            }
            path_done_0 = true;
            layered_0 = wrong_side_0;
            viewed_0 = _S2071;
            last_b_0 = last_b_2;
            width_3 = width_4;
            layer_1 = _S2286;
            passed_0 = passes_2;
            throughput_3 = throughput_9;
            min_pdf_2 = min_pdf_3;
            counts_7 = counts_8;
            density_11 = density_12;
            sky_pdf_1 = sky_pdf_2;
            spread_1 = spread_2;
            passes_2 = false;
            uint _S2107 = b_10 + 1U;
            raster_1 = _S1795;
            b_6 = _S2107;
            diffused_0 = diffused_2;
            is_inside_5 = is_inside_8;
            chain_throughput_1 = chain_throughput_3;
            reconnection_0 = reconnection_2;
            passes_0 = passes_2;
            continue;
        }
        FKHit _S2398 = hit_3;
        uint _S2399 = filling_2;
        float3  _S2400 = scatter_in_0;
        float3  _S2401 = extinction_in_0;
        float3  _S2402 = weight_2;
        float3  _S2403 = glowed_0;
        bool _S2404 = b_10 >= last_b_2;
        float3  _S2405 = _slang_select(_S2404, _S1606,_S2403);
        float3  _S2406 = (&ray_3)->origin + make_float3 (_S2398.distance) * (&ray_3)->unit_direction;
        (&ray_3)->origin = _S2406;
        bool _S2407 = (fcptVaryingUsed());
        if(_S2407)
        {
            _S2072 = _S2399 != 4294967295U;
        }
        else
        {
            _S2072 = false;
        }
        if(_S2072)
        {
            if(_S1897)
            {
                float3  _S2408 = pathColor(throughput_9 * _S2405, spectral_weight_1, wavelength_15);
                float3  _S2409 = _S2408 / make_float3 (density_12);
                float3  _S2410 = sel_4->glow + _S2409;
                sel_4->glow = _S2410;
            }
            else
            {
            }
            float3  _S2411 = throughput_9 * _S2402;
            throughput_11 = _S2411;
        }
        else
        {
            bool _S2412 = any_0(_S2401 > _S1606);
            if(_S2412)
            {
                float3  _S2413 = flightWeight_0(_S2400, _S2401, _S2398.distance, false);
                float3  _S2414 = throughput_9 * _S2413;
                throughput_11 = _S2414;
            }
            else
            {
                throughput_11 = throughput_9;
            }
        }
        float width_13 = width_4 + spread_2 * _S2398.distance;
        path_done_0 = path_done_1;
        layered_0 = wrong_side_0;
        viewed_0 = _S2071;
        last_b_0 = last_b_2;
        width_3 = width_13;
        layer_1 = _S2286;
        passed_0 = passes_2;
        throughput_3 = throughput_11;
        min_pdf_2 = min_pdf_3;
        counts_7 = counts_8;
        density_11 = density_12;
        sky_pdf_1 = sky_pdf_2;
        spread_1 = spread_2;
        passes_2 = false;
        uint _S2107 = b_10 + 1U;
        raster_1 = _S1795;
        b_6 = _S2107;
        diffused_0 = diffused_2;
        is_inside_5 = is_inside_8;
        chain_throughput_1 = chain_throughput_3;
        reconnection_0 = reconnection_2;
        passes_0 = passes_2;
    }
    return _S1607;
}

__device__ static const FixedArray<float, 4>  HAIR_TILTS_0 = { {
    -2.0f, 1.0f, 4.0f, 0.0f
} };
__device__ static const FixedArray<float, 4>  HAIR_WIDTHS_0 = { {
    1.0f, 0.5f, 2.0f, 2.0f
} };
static __device__ float3  tan_0(float3  x_23)
{
    float3  result_14;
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
        *_slang_vector_get_element_ptr(&result_14, i_30) = (F32_tan((_slang_vector_get_element(x_23, i_30))));
        i_30 = i_30 + int(1);
    }
    return result_14;
}

static __device__ float3  acos_0(float3  x_24)
{
    float3  result_15;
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
        *_slang_vector_get_element_ptr(&result_15, i_31) = (F32_acos((_slang_vector_get_element(x_24, i_31))));
        i_31 = i_31 + int(1);
    }
    return result_15;
}

__device__ Random normal_distribution(uint state_4)
{
    Random _S2415 = pcg(state_4);
    Random _S2416 = pcg(_S2415.state);
    float _S2417 = 6.28318548202514648f * _S2415.value;
    float _S2418 = (F32_sqrt((-2.0f * clamp_0((F32_log((_S2416.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S2416.state, _S2418 * (F32_cos((_S2417))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_5, float3  value_2)
{
    RandomSphere _S2419;
    (&_S2419)->state = state_5;
    (&_S2419)->value = value_2;
    return _S2419;
}

__device__ RandomSphere random_sphere(uint state_6)
{
    Random _S2420 = normal_distribution(state_6);
    Random _S2421 = normal_distribution(_S2420.state);
    Random _S2422 = normal_distribution(_S2421.state);
    float3  _S2423 = make_float3 (_S2420.value, _S2421.value, _S2422.value);
    float3  _S2424 = ((((_S2423)) * make_float3(rnorm3df(((_S2423)).x, ((_S2423)).y, ((_S2423)).z))));
    return RandomSphere_x24init_0(_S2422.state, _S2424);
}

__device__ float3  worldToTangent(float3  v_13, float3  n_18)
{
    float3  a_9 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S2425 = (F32_abs((dot_0(n_18, a_9)))) > 0.9999847412109375f;
    float3  a_10;
    if(_S2425)
    {
        float3  _S2426 = make_float3 (1.0f, 0.0f, 0.0f);
        a_10 = _S2426;
    }
    else
    {
        a_10 = a_9;
    }
    float3  _S2427 = cross_0(n_18, a_10);
    float3  _S2428 = ((((_S2427)) * make_float3(rnorm3df(((_S2427)).x, ((_S2427)).y, ((_S2427)).z))));
    float3  _S2429 = cross_0(n_18, _S2428);
    return make_float3 (dot_0(v_13, _S2428), dot_0(v_13, n_18), dot_0(v_13, _S2429));
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_19)
{
    float3  t_7;
    float3  _S2430 = p1_0 - p0_0;
    float3  _S2431 = p2_0 - p0_0;
    float2  _S2432 = uv1_0 - uv0_0;
    float2  _S2433 = uv2_0 - uv0_0;
    float _S2434 = _S2432.x;
    float _S2435 = _S2433.y;
    float _S2436 = _S2432.y;
    float _S2437 = _S2433.x;
    float _S2438 = _S2434 * _S2435 - _S2436 * _S2437;
    float _S2439 = 1.0f / _S2438;
    float3  t_8 = (_S2430 * make_float3 (_S2435) - _S2431 * make_float3 (_S2436)) * make_float3 (_S2439);
    float3  _S2440 = (_S2431 * make_float3 (_S2434) - _S2430 * make_float3 (_S2437)) * make_float3 (_S2439);
    for(;;)
    {
        float3  _S2441 = t_8 - n_19 * make_float3 (dot_0(n_19, t_8));
        bool _S2442 = (dot_0(_S2441, _S2441)) > 0.0f;
        if(_S2442)
        {
            float3  _S2443 = ((((_S2441)) * make_float3(rnorm3df(((_S2441)).x, ((_S2441)).y, ((_S2441)).z))));
            t_7 = _S2443;
            break;
        }
        float3  _S2444 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_19);
        float3  _S2445 = ((((_S2444)) * make_float3(rnorm3df(((_S2444)).x, ((_S2444)).y, ((_S2444)).z))));
        t_7 = _S2445;
        break;
    }
    bool _S2446 = (dot_0(cross_0(n_19, t_7), _S2440)) > 0.0f;
    if(_S2446)
    {
        float3  _S2447 = negate_0(t_7);
        t_7 = _S2447;
    }
    float3  _S2448 = cross_0(n_19, t_7);
    return makeMatrix<float, 3, 3> (t_7, _S2448, n_19);
}

__device__ float3  tangentToWorldNormalMap(float3  v_14, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_14, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_5, float3  uvw_0, float3  position_0)
{
    float3  _S2449 = t1_0 - t0_0;
    float3  _S2450 = t2_2 - t0_0;
    float3  _S2451 = t2_2 - t1_0;
    float _S2452 = (F32_min((length_0(_S2449)), ((F32_min((length_0(_S2450)), (length_0(_S2451)))))));
    float3  _S2453 = make_float3 (distance_3(position_0, t0_0), distance_3(position_0, t1_0), distance_3(position_0, t2_2));
    float3  _S2454 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S2455 = dot_0(geometry_n_5, _S2454);
    float3  _S2456 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S2457 = dot_0(geometry_n_5, _S2456);
    float3  _S2458 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S2459 = acos_0(min_1(abs_0(make_float3 (_S2455, _S2457, dot_0(geometry_n_5, _S2458))), make_float3 (1.0f)));
    float3  _S2460 = clamp_1(tan_0(_S2459), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_0(dot_0(_S2453 * _S2460, uvw_0), 0.0f, _S2452 * 0.125f);
}

__device__ bool passesLight(float transmission_2, float3  translucent_1)
{
    bool _S2461 = transmission_2 > 0.0f;
    bool _S2462;
    if(_S2461)
    {
        _S2462 = true;
    }
    else
    {
        float _S2463 = rgb_to_greyscale(translucent_1);
        _S2462 = _S2463 > 0.0f;
    }
    return _S2462;
}

__device__ Weights normalWeights(float3  in_dir_17, float3  n_20, BSDFMaterial material_34, float eta_i_14, float eta_o_13)
{
    float3  _S2464 = negate_0(in_dir_17);
    float _S2465 = sign_0(dot_0(n_20, _S2464));
    float3  _S2466 = n_20 * make_float3 (_S2465);
    CoatFrame _S2467 = coatFrame(material_34, _S2466);
    float3  _S2468 = make_float3 (0.0f);
    bool _S2469 = (material_34.coat) > 0.0f;
    float3  _S2470 = _slang_select(_S2469, _S2467.normal,_S2468);
    AnisotropicFrame _S2471 = anisotropicFrame(material_34, _S2466);
    SheenProfile _S2472 = sheenProfile(_S2464, _S2466, material_34);
    float3  _S2473 = coatSeries(_S2467, material_34);
    Weights _S2474 = lobeWeights(in_dir_17, _S2464, _S2466, _S2466, _S2470, _S2466, _S2470, _S2471, _S2472, _S2467, _S2473, material_34, eta_i_14, eta_o_13);
    return _S2474;
}

__device__ float stratifiedWavelengthU(uint pixel_2, uint n_21, float u_7)
{
    uint _S2475 = wavelengthStratum(pixel_2, n_21);
    return (float(_S2475) + u_7) / 128.0f;
}

__device__ float3  straightThrough(BSDFMaterial material_35)
{
    return make_float3 (material_35.transmission * (1.0f - material_35.metallic)) * sqrt_1(material_35.albedo);
}

__device__ float hairRow(float3  in_dir_18, float3  t_9, float3  out_dir_5, uint p_14, float w_21, float alpha_9, uint nt_0)
{
    uint _S2476 = p_14 % 4U;
    float _S2477 = w_21 * HAIR_WIDTHS_0[_S2476];
    float _S2478 = (F32_asin((clamp_0(dot_0(out_dir_5, t_9), -1.0f, 1.0f)))) - (F32_asin((clamp_0(dot_0(in_dir_18, t_9), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S2476] * alpha_9;
    return ((F32_asinh((_S2478 / _S2477))) / (F32_asinh((3.14159274101257324f / _S2477))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_19, float3  t_10, float3  out_dir_6, uint np_0)
{
    float3  _S2479 = worldToTangent(out_dir_6, t_10);
    float3  _S2480 = worldToTangent(in_dir_19, t_10);
    return (F32_frac((((F32_atan2((_S2479.z), (_S2479.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S2480.z), (1.17549435082228751e-38f - _S2480.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_20, float3  t_11, uint p_15, float row_0, float column_0, float w_22, float alpha_10, uint nt_1, uint np_1)
{
    float3  _S2481 = worldToTangent(in_dir_20, t_11);
    uint _S2482 = p_15 % 4U;
    float _S2483 = w_22 * HAIR_WIDTHS_0[_S2482];
    float _S2484 = (F32_asin((clamp_0(dot_0(in_dir_20, t_11), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S2482] * alpha_10 + _S2483 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S2483))))));
    float _S2485 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S2481.z), (1.17549435082228751e-38f - _S2481.x)));
    float _S2486 = (F32_cos((_S2484)));
    float3  _S2487 = tangentToWorld(make_float3 (_S2486 * (F32_cos((_S2485))), (F32_sin((_S2484))), _S2486 * (F32_sin((_S2485)))), t_11);
    return _S2487;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_22, BSDFMaterial material_36, float coverage_1)
{
    float3  _S2488 = make_float3 (0.0f);
    bool _S2489 = (material_36.ior) == 1.0f;
    float3  through_4;
    if(_S2489)
    {
        float3  _S2490 = straightThrough(material_36);
        through_4 = _S2490;
    }
    else
    {
        through_4 = _S2488;
    }
    CoatFrame _S2491 = coatFrame(material_36, n_22);
    bool _S2492 = (_S2491.ior) > 0.0f;
    if(_S2492)
    {
        float _S2493 = fresnel((F32_abs((dot_0(_S2491.normal, toward_1)))), 1.0f, _S2491.ior);
        float3  _S2494 = mix_0(make_float3 (1.0f), make_float3 (1.0f - _S2493) * material_36.coat_tint, material_36.coat);
        float3  through_5 = through_4 * _S2494;
        through_4 = through_5;
    }
    return through_4 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ SampleBSDF sampleClosures(float3  in_dir_21, float3  n_23, uint offset_7, uint count_8, float wavelength_18, float eta_i_15, float eta_o_14, uint random_init_1)
{
    ClosurePick_0 _S2495 = closuresPick_0(in_dir_21, n_23, offset_7, count_8, wavelength_18, 0.0f, random_init_1);
    float3  _S2496 = make_float3 (0.0f);
    SampleBSDF _S2497 = SampleBSDF_x24init_0(_S2496, _S2496, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S2497;
    bool _S2498 = !((_S2495.total_4) > 0.0f);
    if(_S2498)
    {
        return sample_1;
    }
    SampleBSDF _S2499 = sampleBSDF(in_dir_21, n_23, _S2495.material_26, eta_i_15, eta_o_14, _S2495.facets_4, random_init_1, make_float2 (0.0f));
    sample_1 = _S2499;
    float3  _S2500 = (&sample_1)->throughput * make_float3 (_S2495.total_4);
    (&sample_1)->throughput = _S2500;
    bool _S2501 = count_8 > 1U;
    bool _S2502;
    if(_S2501)
    {
        _S2502 = ((&sample_1)->pdf) > 0.0f;
    }
    else
    {
        _S2502 = false;
    }
    if(_S2502)
    {
        float density_18;
        float3  _S2503 = closuresBSDF(in_dir_21, (&sample_1)->unit_direction, n_23, offset_7, count_8, wavelength_18, 0.0f, 0U, eta_i_15, eta_o_14, (&sample_1)->refracted, random_init_1, &density_18);
        (&sample_1)->pdf = density_18;
    }
    return sample_1;
}

__device__ void offerShifted(Selection * sel_5, Reservoir r_8, Shift shifted_0, float mis_0)
{
    Reservoir candidate_9 = r_8;
    float3  _S2504 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_9)->f = _S2504;
    float _S2505 = r_8.jac * shifted_0.jac;
    (&candidate_9)->jac = _S2505;
    float2  _S2506 = sel_5->clamps;
    float2  _S2507 = _S2506 * make_float2 (mis_0);
    sel_5->clamps = _S2507;
    offer(sel_5, candidate_9, make_float3 (mis_0) * shifted_0.f * make_float3 (r_8.w));
    sel_5->clamps = _S2506;
    return;
}

__device__ float rayLight(FKLight light_5, float4  a_row_0, float4  b_row_0, FKRay ray_4, float max_len_1)
{
    float3  a_11 = float3 {a_row_0.x, a_row_0.y, a_row_0.z};
    float3  _S2508 = float3 {b_row_0.x, b_row_0.y, b_row_0.z};
    bool _S2509 = !((dot_0(a_11, a_11)) > 0.0f);
    bool _S2510;
    if(_S2509)
    {
        _S2510 = (a_row_0.w) > 0.0f;
    }
    else
    {
        _S2510 = false;
    }
    float3  a_12;
    float3  b_12;
    if(_S2510)
    {
        Matrix<float, 3, 3>  _S2511 = softDisk(light_5.position, light_5.variance, ray_4.origin);
        float3  _S2512 = _S2511.rows[int(1)] - _S2511.rows[int(0)];
        float3  _S2513 = _S2511.rows[int(2)] - _S2511.rows[int(0)];
        a_12 = _S2512;
        b_12 = _S2513;
    }
    else
    {
        a_12 = a_11;
        b_12 = _S2508;
    }
    float _S2514 = dot_0(a_12, a_12);
    bool _S2515 = !(_S2514 > 0.0f);
    if(_S2515)
    {
        FKRay _S2516 = ray_4;
        float _S2517 = raySphere_0(light_5.position, light_5.variance, &_S2516, max_len_1);
        return _S2517;
    }
    float3  _S2518 = cross_0(a_12, b_12);
    float _S2519 = dot_0(ray_4.unit_direction, _S2518);
    bool _S2520 = !(_S2519 > 0.0f);
    if(_S2520)
    {
        return 4.294967296e+09f;
    }
    float _S2521 = dot_0(light_5.position - ray_4.origin, _S2518) / _S2519;
    bool _S2522 = _S2521 > 0.0000152587890625f;
    if(_S2522)
    {
        _S2510 = _S2521 < max_len_1;
    }
    else
    {
        _S2510 = false;
    }
    bool _S2523 = !_S2510;
    if(_S2523)
    {
        return 4.294967296e+09f;
    }
    float3  _S2524 = ray_4.origin + make_float3 (_S2521) * ray_4.unit_direction - light_5.position;
    float _S2525 = dot_0(_S2524, a_12) / _S2514;
    float _S2526 = dot_0(_S2524, b_12) / dot_0(b_12, b_12);
    float2  _S2527 = make_float2 (_S2525, _S2526);
    float _S2528 = (F32_max((_S2525 * _S2525), (_S2526 * _S2526)));
    float _S2529 = dot_1(_S2527, _S2527);
    bool _S2530 = (a_row_0.w) > 0.0f;
    float _S2531 = _slang_select(_S2530, _S2529,_S2528);
    bool _S2532 = _S2531 <= 1.0f;
    float _S2533 = _slang_select(_S2532, _S2521,4.294967296e+09f);
    return _S2533;
}

__device__ float3  skyBSDF(float3  in_dir_22, float3  dir_17, FKSurface surface_12, BSDFMaterial material_37, float2  eta_4, bool is_inside_9, Facets facets_9, float pdf_7)
{
    FKSurface _S2534 = surface_12;
    BSDFMaterial _S2535 = material_37;
    Facets _S2536 = facets_9;
    FixedArray<float3 , 6>  terms_8;
    FixedArray<float, 6>  pdfs_10;
    float3  _S2537 = skyLobes_0(in_dir_22, dir_17, &_S2534, &_S2535, eta_4, is_inside_9, &_S2536, pdf_7, 0U, &terms_8, &pdfs_10);
    return _S2537;
}

__device__ Shift walk_regen_hook(Domain dom_5, Reservoir r_9, float scale_6, Selection * sel_6)
{
    Domain _S2538 = dom_5;
    Reservoir _S2539 = r_9;
    Shift _S2540 = walkPaths_0(&_S2538, &_S2539, false, scale_6, sel_6);
    return _S2540;
}

__device__ void restir_initial_regen_hook(uint3  global_invocation_id_1)
{
    restir_initial_regen_0(global_invocation_id_1);
    return;
}

__device__ uint noiseWhite(uint x_25, uint y_6, uint t_12, uint size_1)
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
        uint _S2541 = size_1 - 1U;
        uint _S2542 = (x_25 + size_1 / 2U) & _S2541;
        bool _S2543 = i_32 < 2U;
        uint _S2544 = _slang_select(_S2543, x_25,_S2542);
        uint l_5 = _S2544;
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
            uint _S2545 = hash(((r_10 ^ (t_12 << 16U)) ^ (k_18 << 28U)) ^ ((i_32 & 1U) << 31U));
            uint _S2546 = l_5 ^ (_S2545 & _S2541);
            uint k_19 = k_18 + 1U;
            l_5 = r_10;
            r_10 = _S2546;
            k_18 = k_19;
        }
        uint _S2547 = l_5 + r_10 * size_1;
        uint _S2548 = size_1 * size_1;
        bool _S2549 = _S2548 >= 65536U;
        if(_S2549)
        {
            uint _S2550 = _S2547 / (_S2548 / 65536U);
            ranks_0[i_32] = _S2550;
        }
        else
        {
            uint _S2551 = 65536U / _S2548;
            uint _S2552 = _S2547 * _S2551;
            ranks_0[i_32] = _S2552;
        }
        uint i_33 = i_32 + 1U;
        i_32 = i_33;
    }
    bool _S2553 = (ranks_0[int(0)]) == 65535U;
    bool _S2554;
    if(_S2553)
    {
        _S2554 = (ranks_0[int(1)]) == 65535U;
    }
    else
    {
        _S2554 = false;
    }
    bool _S2555 = (ranks_0[int(2)]) == 65535U;
    bool _S2556;
    if(_S2555)
    {
        _S2556 = (ranks_0[int(3)]) == 65535U;
    }
    else
    {
        _S2556 = false;
    }
    if(_S2554)
    {
        _S2554 = (ranks_0[int(3)]) != 65535U;
    }
    else
    {
        _S2554 = false;
    }
    if(_S2554)
    {
        _S2554 = true;
    }
    else
    {
        if(_S2556)
        {
            _S2554 = (ranks_0[int(1)]) != 65535U;
        }
        else
        {
            _S2554 = false;
        }
    }
    uint _S2557 = ranks_0[int(0)];
    uint _S2558 = ranks_0[int(1)];
    uint _S2559 = ranks_0[int(3)];
    uint _S2560 = _slang_select(_S2554, _S2559,_S2558);
    return _S2557 | (_S2560 << 16U);
}

__device__ uint3  noiseBlock(uint sweep_0, uint colour_0, uint block_0, uint size_2)
{
    uint _S2561 = hash(sweep_0 * 7919U + 1U);
    uint _S2562 = size_2 / 16U;
    uint _S2563 = block_0 % _S2562;
    uint _S2564 = block_0 / _S2562;
    uint _S2565 = _S2564 % _S2562;
    uint _S2566 = block_0 / (_S2562 * _S2562);
    uint3  _S2567 = make_uint3 (_S2563, _S2565, _S2566);
    uint3  _S2568 = make_uint3 (colour_0 & 1U, (colour_0 >> 1U) & 1U, colour_0 >> 2U);
    return _S2567 * make_uint3 (16U) + _S2568 * make_uint3 (8U) + make_uint3 (_S2561 & 7U, (_S2561 >> 3U) & 7U, (_S2561 >> 6U) & 7U);
}

#undef Matrix
