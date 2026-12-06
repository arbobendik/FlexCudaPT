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
    uint _S303 = 8192U + (k_1 >> 9U) + (_S302 << 20U);
    uint _S304 = (fkBlueNoiseSize());
    uint2  _S305 = noiseOffset(_S303, _S304);
    uint2  _S306 = (p_10 + _S305) & make_uint2 (2047U);
    return ((_S306.x) | ((_S306.y) << 11U)) | ((k_1 & 511U) << 23U);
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

static __device__ uint2  sobolSeed_0(uint address_0, uint variable_0)
{
    uint _S346 = variable_0 & 2147483647U;
    bool _S347 = _S346 == 4U;
    bool _S348;
    if(_S347)
    {
        _S348 = true;
    }
    else
    {
        _S348 = _S346 == 8U;
    }
    uint _S349 = address_0 & 4194303U;
    uint _S350 = _slang_select(_S347, 5U,3U);
    uint _S351 = _slang_select(_S348, _S350,_S346);
    uint _S352 = stream(_S349, _S351);
    bool _S353 = (variable_0 & 2147483648U) != 0U;
    uint _S354 = _slang_select(_S353, 1U,0U);
    uint _S355 = _slang_select(_S348, 2U,_S354);
    return make_uint2 (_S352, _S355);
}

static __device__ uint reversed_0(uint x_11)
{
    return (U32_reversebits((x_11)));
}

static __device__ uint owen_0(uint x_12, uint seed_2)
{
    uint _S356 = reversed_0(x_12);
    uint v_2 = _S356 + seed_2;
    uint v_3 = v_2 ^ (v_2 * 1817228412U);
    uint v_4 = v_3 ^ (v_3 * 3090095698U);
    uint v_5 = v_4 ^ (v_4 * 3350193720U);
    uint v_6 = v_5 ^ (v_5 * 2367878886U);
    uint _S357 = reversed_0(v_6);
    return _S357;
}

__device__ static const FixedArray<uint, 9>  SOBOL_1_0 = { {
    2147483648U, 3221225472U, 2684354560U, 4026531840U, 2281701376U, 3422552064U, 2852126720U, 4278190080U, 2155872256U
} };
__device__ static const FixedArray<uint, 9>  SOBOL_2_0 = { {
    2147483648U, 3221225472U, 1610612736U, 2415919104U, 3892314112U, 1543503872U, 2382364672U, 3305111552U, 1753219072U
} };
static __device__ uint sobol_0(uint i_5, uint d_0)
{
    bool _S358 = d_0 == 0U;
    if(_S358)
    {
        uint _S359 = reversed_0(i_5);
        return _S359;
    }
    uint j_2 = 0U;
    uint r_2 = 0U;
    for(;;)
    {
        if(j_2 < 9U)
        {
        }
        else
        {
            break;
        }
        uint _S360 = j_2;
        uint _S361 = j_2;
        bool _S362 = d_0 == 2U;
        uint _S363 = _slang_select(_S362, SOBOL_2_0[_S361],SOBOL_1_0[_S360]);
        bool _S364 = ((i_5 >> j_2) & 1U) != 0U;
        uint _S365 = _slang_select(_S364, _S363,0U);
        uint r_3 = r_2 ^ _S365;
        uint j_3 = j_2 + 1U;
        j_2 = j_3;
        r_2 = r_3;
    }
    return r_2;
}

static __device__ float sobolValue_0(uint seed_3, uint i_6, uint d_1)
{
    uint _S366 = sobol_0(i_6, d_1);
    uint _S367 = hash(seed_3 + d_1);
    uint _S368 = owen_0(_S366, _S367);
    return (float(_S368 >> 8U) + 0.5f) / 1.6777216e+07f;
}

static __device__ uint noiseTexel_0(uint address_1, uint variable_1)
{
    uint _S369 = address_1 >> 23U;
    uint _S370 = _S369 / 32U;
    uint _S371 = (fkBlueNoiseSize());
    uint _S372 = variable_1 & 2147483647U;
    uint _S373 = stream(_S370, _S372);
    uint2  _S374 = make_uint2 (address_1 & 2047U, (address_1 >> 11U) & 2047U);
    uint2  _S375 = noiseOffset(_S372, _S371);
    uint2  _S376 = _S374 + _S375;
    uint2  _S377 = noiseOffset(4096U + _S370, _S371);
    uint2  _S378 = (_S376 + _S377 + make_uint2 (_S373, _S373 >> 16U)) & make_uint2 (_S371 - 1U);
    uint _S379 = (fkBlueNoise((_S378.x), (_S378.y), ((_S369 + ((_S370 * 2654435769U) >> 27U)) % 32U)));
    return _S379;
}

struct Random
{
    uint state;
    float value;
};

static __device__ Random Random_x24init_0(uint state_0, float value_0)
{
    Random _S380;
    (&_S380)->state = state_0;
    (&_S380)->value = value_0;
    return _S380;
}

__device__ Random pcg(uint state_1)
{
    uint _S381 = hash(state_1);
    float value_1 = float(_S381 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S381, value_1);
}

static __device__ float noiseValue_0(uint rank_0)
{
    return (float(rank_0 & 65535U) + 0.5f) / 6.5536e+04f;
}

__device__ __noinline__ float2  drawPair(uint address_2, uint variable_2)
{
    bool _S382 = (address_2 & 4194304U) != 0U;
    if(_S382)
    {
        uint2  _S383 = sobolSeed_0(address_2, variable_2);
        uint _S384 = _S383.x;
        uint _S385 = owen_0(address_2 >> 23U, _S384);
        uint _S386 = _S385 & 511U;
        float _S387 = sobolValue_0(_S384, _S386, 0U);
        float _S388 = sobolValue_0(_S384, _S386, 1U);
        return make_float2 (_S387, _S388);
    }
    uint _S389 = noiseTexel_0(address_2, variable_2);
    bool _S390 = _S389 == 4294967295U;
    if(_S390)
    {
        uint _S391 = stream(address_2, variable_2);
        Random _S392 = pcg(_S391);
        Random _S393 = pcg(_S392.state);
        return make_float2 (_S392.value, _S393.value);
    }
    float _S394 = noiseValue_0(_S389);
    float _S395 = noiseValue_0(_S389 >> 16U);
    return make_float2 (_S394, _S395);
}

static __device__ SkySample SkySample_x24init_0(float3  dir_6, float3  radiance_0, float3  color_0, uint random_state_2)
{
    SkySample _S396;
    (&_S396)->dir = dir_6;
    (&_S396)->radiance = radiance_0;
    (&_S396)->color = color_0;
    (&_S396)->random_state = random_state_2;
    return _S396;
}

__device__ static const FixedArray<float, 243>  SPECTRAL_PRIMARIES_0 = { {
    0.028201999142766f, 9.99999997475242708e-07f, 0.97179698944091797f, 0.02820000052452087f, 0.0f, 0.97180002927780151f, 0.02819300070405006f, 0.0f, 0.97180700302124023f, 0.0281750001013279f, 0.0f, 0.9718250036239624f, 0.02813299931585789f, 0.0f, 0.97186702489852905f, 0.02804199978709221f, 0.0f, 0.9719579815864563f, 0.02786399982869625f, 0.0f, 0.97213602066040039f, 0.0275299996137619f, 0.0f, 0.9724699854850769f, 0.02692800015211105f, 0.0f, 0.97307199239730835f, 0.02592499926686287f, 0.0f, 0.97407501935958862f, 0.02444599941372871f, 0.0f, 0.97555398941040039f, 0.02258899994194508f, 0.0f, 0.97741097211837769f, 0.02068600058555603f, 0.0f, 0.97931402921676636f, 0.01939599961042404f, 0.0f, 0.98060399293899536f, 0.01972600072622299f, 0.0f, 0.9802740216255188f, 0.02305700071156025f, 0.0f, 0.97694301605224609f, 0.0282990001142025f, 0.00548999989405274f, 0.96621102094650269f, 0.02276800014078617f, 0.04560500010848045f, 0.93162697553634644f, 0.0118180001154542f, 0.11352799832820892f, 0.87465399503707886f, 0.00192399998195469f, 0.20037899911403656f, 0.79769700765609741f, 0.0f, 0.29692500829696655f, 0.70307499170303345f, 0.0f, 0.40064999461174011f, 0.5993499755859375f, 0.0f, 0.50742298364639282f, 0.49257698655128479f, 0.0f, 0.61289197206497192f, 0.38710799813270569f, 0.0f, 0.71311402320861816f, 0.28688600659370422f, 0.0f, 0.8042140007019043f, 0.1957859992980957f, 0.0f, 0.88220900297164917f, 0.11779099702835083f, 0.0f, 0.94313102960586548f, 0.05686900019645691f, 0.0f, 0.98336499929428101f, 0.01663500070571899f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99855601787567139f, 0.00144400005228817f, 0.0f, 0.97892600297927856f, 0.02107400074601173f, 0.03028500080108643f, 0.92923498153686523f, 0.04047999903559685f, 0.10447199642658234f, 0.84615302085876465f, 0.04937500134110451f, 0.21104000508785248f, 0.73897498846054077f, 0.04998499900102615f, 0.33820000290870667f, 0.61719298362731934f, 0.04460699856281281f, 0.47420701384544373f, 0.49019300937652588f, 0.03559999912977219f, 0.60847699642181396f, 0.3664110004901886f, 0.02511199936270714f, 0.73185497522354126f, 0.25317299365997314f, 0.01497200038284063f, 0.83687901496887207f, 0.15642799437046051f, 0.00669299997389317f, 0.91802400350570679f, 0.08053100109100342f, 0.00144499994348735f, 0.97194302082061768f, 0.02805699966847897f, 0.0f, 0.99879997968673706f, 0.00120000005699694f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999701976776123f, 9.99999997475242708e-07f, 1.99999999495048542e-06f, 0.99999499320983887f, 1.99999999495048542e-06f, 3.00000010611256585e-06f, 0.99999302625656128f, 1.99999999495048542e-06f, 4.99999987368937582e-06f, 0.99998897314071655f, 3.99999998990097083e-06f, 7.00000009601353668e-06f, 0.9999840259552002f, 6.00000021222513169e-06f, 0.00000999999974738f, 0.99997901916503906f, 0.0000079999999798f, 0.00001299999985349f, 0.99997401237487793f, 0.00000999999974738f, 0.0000159999999596f, 0.99997299909591675f, 0.00001200000042445f, 0.00001499999962107f, 0.99996697902679443f, 0.00001499999962107f, 0.00001800000063668f, 0.9999690055847168f, 0.00001499999962107f, 0.0000159999999596f, 0.9999619722366333f, 0.00001700000029814f, 0.00002099999983329f
} };
__device__ float upsample(float3  rgb_0, float wavelength_0)
{
    float _S397 = clamp_0((wavelength_0 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S398 = (U32_min((uint(_S397)), (79U)));
    uint _S399 = 3U * _S398;
    float3  _S400 = make_float3 (SPECTRAL_PRIMARIES_0[_S399], SPECTRAL_PRIMARIES_0[_S399 + 1U], SPECTRAL_PRIMARIES_0[_S399 + 2U]);
    float3  _S401 = make_float3 (SPECTRAL_PRIMARIES_0[_S399 + 3U], SPECTRAL_PRIMARIES_0[_S399 + 4U], SPECTRAL_PRIMARIES_0[_S399 + 5U]);
    return dot_0(rgb_0, _S400 + (_S401 - _S400) * make_float3 (_S397 - float(_S398)));
}

__device__ BSDFMaterial atWavelength(BSDFMaterial material_0, float wavelength_1)
{
    BSDFMaterial at_0 = material_0;
    float _S402 = upsample(material_0.albedo, wavelength_1);
    float3  _S403 = make_float3 (_S402);
    (&at_0)->albedo = _S403;
    float _S404 = upsample(material_0.emissive, wavelength_1);
    float3  _S405 = make_float3 (_S404);
    (&at_0)->emissive = _S405;
    float _S406 = upsample(material_0.absorption, wavelength_1);
    float3  _S407 = make_float3 (_S406);
    (&at_0)->absorption = _S407;
    float _S408 = upsample(material_0.specular_tint, wavelength_1);
    float3  _S409 = make_float3 (_S408);
    (&at_0)->specular_tint = _S409;
    float _S410 = upsample(material_0.translucent, wavelength_1);
    float3  _S411 = make_float3 (_S410);
    (&at_0)->translucent = _S411;
    float _S412 = upsample(material_0.sheen, wavelength_1);
    float3  _S413 = make_float3 (_S412);
    (&at_0)->sheen = _S413;
    float _S414 = upsample(material_0.coat_tint, wavelength_1);
    float3  _S415 = make_float3 (_S414);
    (&at_0)->coat_tint = _S415;
    return at_0;
}

__device__ BSDFMaterial pathMaterial(BSDFMaterial material_1, float wavelength_2)
{
    bool _S416 = wavelength_2 > 0.0f;
    BSDFMaterial at_1;
    if(_S416)
    {
        BSDFMaterial _S417 = atWavelength(material_1, wavelength_2);
        at_1 = _S417;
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
    float _S418 = (F32_max((material_2.roughness), (blur_0)));
    (&rough_0)->roughness = _S418;
    float _S419 = (F32_max((material_2.coat_roughness), (blur_0)));
    (&rough_0)->coat_roughness = _S419;
    return rough_0;
}

static __device__ float3  negate_0(float3  x_13)
{
    return - x_13;
}

static __device__ float sign_0(float e_1)
{
    bool _S420 = e_1 < 0.0f;
    float _S421 = _slang_select(_S420, -1.0f,0.0f);
    bool _S422 = e_1 > 0.0f;
    float _S423 = _slang_select(_S422, 1.0f,_S421);
    return _S423;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S424;
    (&_S424)->tangent = tangent_0;
    (&_S424)->alphas = alphas_0;
    return _S424;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_3, float3  n_i_0)
{
    float3  _S425;
    float _S426 = material_3.roughness;
    float _S427 = _S426 * _S426;
    bool _S428 = (material_3.anisotropy) == 0.0f;
    bool _S429;
    if(_S428)
    {
        _S429 = true;
    }
    else
    {
        _S429 = !(_S427 > 0.0f);
    }
    if(_S429)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    for(;;)
    {
        float3  _S430 = material_3.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_3.tangent));
        bool _S431 = (dot_0(_S430, _S430)) > 0.0f;
        if(_S431)
        {
            float3  _S432 = ((((_S430)) * make_float3(rnorm3df(((_S430)).x, ((_S430)).y, ((_S430)).z))));
            _S425 = _S432;
            break;
        }
        float3  _S433 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
        float3  _S434 = ((((_S433)) * make_float3(rnorm3df(((_S433)).x, ((_S433)).y, ((_S433)).z))));
        _S425 = _S434;
        break;
    }
    float _S435 = 6.28318548202514648f * material_3.anisotropic_rotation;
    float _S436 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_3.anisotropy))))));
    float _S437 = 1.0f / _S436;
    bool _S438 = (material_3.anisotropy) < 0.0f;
    float _S439 = _slang_select(_S438, _S437,_S436);
    return AnisotropicFrame_x24init_0(_S425 * make_float3 ((F32_cos((_S435)))) + cross_0(n_i_0, _S425) * make_float3 ((F32_sin((_S435)))), make_float2 (_S427 / _S439, _S427 * _S439));
}

__device__ float3  anisotropicLocal(float3  w_0, float3  t_3, float3  n_5)
{
    return make_float3 (dot_0(w_0, t_3), dot_0(w_0, cross_0(n_5, t_3)), dot_0(w_0, n_5));
}

static __device__ float unshared_0(float x_14)
{
    return x_14;
}

__device__ float3  sampleGGXVNDF(float3  Ve_0, float alpha_0, float U1_0, float U2_0)
{
    float3  _S440 = make_float3 (alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z);
    float3  _S441 = ((((_S440)) * make_float3(rnorm3df(((_S440)).x, ((_S440)).y, ((_S440)).z))));
    float _S442 = _S441.x;
    float _S443 = _S441.y;
    float _S444 = _S442 * _S442 + _S443 * _S443;
    float3  _S445 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S446 = make_float3 (- _S443, _S442, 0.0f);
    float _S447 = (rsqrtf((_S444)));
    float3  _S448 = _S446 * make_float3 (_S447);
    bool _S449 = _S444 > 0.0f;
    float3  _S450 = _slang_select(_S449, _S448,_S445);
    float3  _S451 = cross_0(_S441, _S450);
    float _S452 = (F32_sqrt((U1_0)));
    float _S453 = 6.28318548202514648f * U2_0;
    float _S454 = _S452 * (F32_cos((_S453)));
    float t2_0 = _S452 * (F32_sin((_S453)));
    float _S455 = 0.5f * (1.0f + _S441.z);
    float t2_1 = (1.0f - _S455) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S454 * _S454)))))) + _S455 * t2_0;
    float3  _S456 = make_float3 (_S454) * _S450 + make_float3 (t2_1) * _S451;
    float _S457 = unshared_0(_S454);
    float _S458 = unshared_0(_S454);
    float3  _S459 = _S456 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S457 * _S458 - t2_1 * t2_1))))))) * _S441;
    float3  _S460 = make_float3 (alpha_0 * _S459.x, alpha_0 * _S459.y, (F32_max((0.0f), (_S459.z))));
    float3  _S461 = ((((_S460)) * make_float3(rnorm3df(((_S460)).x, ((_S460)).y, ((_S460)).z))));
    return _S461;
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_7, float3  n_i_1, float alpha_1, AnisotropicFrame frame_0, uint * random_state_3, uint first_1)
{
    float2  _S462 = drawPair(*random_state_3, first_1);
    bool _S463 = !((frame_0.alphas.x) > 0.0f);
    float3  tangent_1;
    float2  alphas_1;
    if(_S463)
    {
        float3  a_3 = make_float3 (0.0f, 1.0f, 0.0f);
        bool _S464 = (F32_abs((dot_0(n_i_1, a_3)))) > 0.9999847412109375f;
        if(_S464)
        {
            float3  _S465 = make_float3 (1.0f, 0.0f, 0.0f);
            tangent_1 = _S465;
        }
        else
        {
            tangent_1 = a_3;
        }
        float3  _S466 = cross_0(n_i_1, tangent_1);
        float3  _S467 = ((((_S466)) * make_float3(rnorm3df(((_S466)).x, ((_S466)).y, ((_S466)).z))));
        float2  _S468 = make_float2 (alpha_1);
        tangent_1 = _S467;
        alphas_1 = _S468;
    }
    else
    {
        tangent_1 = frame_0.tangent;
        alphas_1 = frame_0.alphas;
    }
    float3  _S469 = anisotropicLocal(v_7, tangent_1, n_i_1);
    float _S470 = alphas_1.x;
    float _S471 = alphas_1.y;
    float3  _S472 = sampleGGXVNDF(make_float3 (_S470 * _S469.x, _S471 * _S469.y, _S469.z), 1.0f, _S462.x, _S462.y);
    float3  _S473 = make_float3 (_S470 * _S472.x, _S471 * _S472.y, _S472.z);
    float3  _S474 = ((((_S473)) * make_float3(rnorm3df(((_S473)).x, ((_S473)).y, ((_S473)).z))));
    return make_float3 (_S474.x) * tangent_1 + make_float3 (_S474.y) * cross_0(n_i_1, tangent_1) + make_float3 (_S474.z) * n_i_1;
}

struct CoatFrame
{
    float3  normal;
    float alpha;
    float ior;
};

static __device__ CoatFrame CoatFrame_x24init_0(float3  normal_3, float alpha_2, float ior_0)
{
    CoatFrame _S475;
    (&_S475)->normal = normal_3;
    (&_S475)->alpha = alpha_2;
    (&_S475)->ior = ior_0;
    return _S475;
}

__device__ __forceinline__ CoatFrame coatFrame(BSDFMaterial material_4, float3  n_6)
{
    CoatFrame _S476 = CoatFrame_x24init_0(make_float3 (0.0f), 0.0f, 0.0f);
    bool _S477 = (material_4.coat) > 0.0f;
    CoatFrame frame_1;
    if(_S477)
    {
        float3  _S478 = material_4.coat_normal;
        bool _S479 = (dot_0(_S478, _S478)) > 0.0f;
        float3  n_c_0;
        if(_S479)
        {
            float3  _S480 = material_4.coat_normal;
            float3  _S481 = ((((_S480)) * make_float3(rnorm3df(((_S480)).x, ((_S480)).y, ((_S480)).z))));
            n_c_0 = _S481;
        }
        else
        {
            n_c_0 = n_6;
        }
        float _S482 = sign_0(dot_0(n_c_0, n_6));
        float _S483 = material_4.coat_roughness;
        CoatFrame _S484 = CoatFrame_x24init_0(n_c_0 * make_float3 (_S482), _S483 * _S483, (F32_max((material_4.coat_ior), (1.00999999046325684f))));
        frame_1 = _S484;
    }
    else
    {
        frame_1 = _S476;
    }
    return frame_1;
}

__device__ __forceinline__ float3  coatHalf(float3  v_8, CoatFrame coat_frame_0, uint random_state_4)
{
    bool _S485 = !((dot_0(coat_frame_0.normal, v_8)) > 0.0f);
    if(_S485)
    {
        return make_float3 (0.0f);
    }
    uint state_2 = random_state_4;
    float3  _S486 = sampleHalfVector(v_8, coat_frame_0.normal, coat_frame_0.alpha, AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f)), &state_2, 1U);
    return _S486;
}

static __device__ Facets Facets_x24init_0(float3  h_0, float3  coat_h_0)
{
    Facets _S487;
    (&_S487)->h = h_0;
    (&_S487)->coat_h = coat_h_0;
    return _S487;
}

__device__ __forceinline__ Facets drawFacets(float3  in_dir_0, float3  n_7, BSDFMaterial material_5, uint random_state_5)
{
    float3  _S488 = negate_0(in_dir_0);
    float _S489 = sign_0(dot_0(n_7, _S488));
    float3  _S490 = n_7 * make_float3 (_S489);
    uint state_3 = random_state_5;
    float _S491 = material_5.roughness;
    float _S492 = _S491 * _S491;
    AnisotropicFrame _S493 = anisotropicFrame(material_5, _S490);
    float3  _S494 = sampleHalfVector(_S488, _S490, _S492, _S493, &state_3, 0U);
    CoatFrame _S495 = coatFrame(material_5, _S490);
    float3  _S496 = coatHalf(_S488, _S495, random_state_5);
    return Facets_x24init_0(_S494, _S496);
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S497;
    (&_S497)->on = on_0;
    (&_S497)->albedo = albedo_0;
    return _S497;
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
__device__ __forceinline__ SheenProfile sheenProfile(float3  v_9, float3  n_i_2, BSDFMaterial material_6)
{
    SheenProfile _S498 = SheenProfile_x24init_0(false, 0.0f);
    float _S499 = rgb_to_greyscale(material_6.sheen);
    bool _S500 = _S499 > 0.0f;
    SheenProfile profile_0;
    if(_S500)
    {
        float _S501 = clamp_0((F32_sqrt(((F32_max((dot_0(n_i_2, v_9)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S502 = (U32_min((uint(_S501)), (22U)));
        float _S503 = (F32_sqrt((0.05000000074505806f)));
        float _S504 = (F32_sqrt((0.00999999977648258f)));
        bool _S505 = (material_6.velvet) > 0.0f;
        float _S506 = _slang_select(_S505, _S504,_S503);
        float _S507 = (clamp_0((F32_sqrt(((F32_max((material_6.sheen_roughness), (0.0f)))))), _S506, 1.0f) - _S506) / (1.0f - _S506) * 23.0f;
        uint _S508 = (U32_min((uint(_S507)), (22U)));
        uint _S509 = _S502 * 24U + _S508;
        float _S510 = _S501 - float(_S502);
        float _S511 = _S507 - float(_S508);
        if(_S505)
        {
            uint _S512 = _S509 + 24U;
            float _S513 = VELVET_ALBEDO_0[_S509] + (VELVET_ALBEDO_0[_S512] - VELVET_ALBEDO_0[_S509]) * _S510;
            uint _S514 = _S509 + 1U;
            float _S515 = VELVET_ALBEDO_0[_S514] + (VELVET_ALBEDO_0[_S512 + 1U] - VELVET_ALBEDO_0[_S514]) * _S510;
            SheenProfile _S516 = SheenProfile_x24init_0(true, _S513 + (_S515 - _S513) * _S511);
            profile_0 = _S516;
        }
        else
        {
            uint _S517 = _S509 + 24U;
            float _S518 = SHEEN_ALBEDO_0[_S509] + (SHEEN_ALBEDO_0[_S517] - SHEEN_ALBEDO_0[_S509]) * _S510;
            uint _S519 = _S509 + 1U;
            float _S520 = SHEEN_ALBEDO_0[_S519] + (SHEEN_ALBEDO_0[_S517 + 1U] - SHEEN_ALBEDO_0[_S519]) * _S510;
            SheenProfile _S521 = SheenProfile_x24init_0(true, (F32_exp((_S518 + (_S520 - _S518) * _S511))));
            profile_0 = _S521;
        }
    }
    else
    {
        profile_0 = _S498;
    }
    return profile_0;
}

static __device__ float3  max_0(float3  x_15, float3  y_3)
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
        *_slang_vector_get_element_ptr(&result_5, i_7) = (F32_max((_slang_vector_get_element(x_15, i_7)), (_slang_vector_get_element(y_3, i_7))));
        i_7 = i_7 + int(1);
    }
    return result_5;
}

static __device__ float3  min_1(float3  x_16, float3  y_4)
{
    float3  result_6;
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
        *_slang_vector_get_element_ptr(&result_6, i_8) = (F32_min((_slang_vector_get_element(x_16, i_8)), (_slang_vector_get_element(y_4, i_8))));
        i_8 = i_8 + int(1);
    }
    return result_6;
}

static __device__ float3  clamp_1(float3  x_17, float3  minBound_1, float3  maxBound_1)
{
    return min_1(max_0(x_17, minBound_1), maxBound_1);
}

static __device__ float3  mix_0(float3  e1_0, float3  e2_0, float e3_0)
{
    return e1_0 * make_float3 (1.0f - e3_0) + e2_0 * make_float3 (e3_0);
}

__device__ __forceinline__ float3  coatSeries(CoatFrame coat_frame_1, BSDFMaterial material_7)
{
    float3  _S522 = make_float3 (0.0f);
    bool _S523 = (coat_frame_1.ior) > 0.0f;
    float3  series_0;
    if(_S523)
    {
        float _S524 = coat_frame_1.ior * coat_frame_1.ior;
        float _S525 = _S524 * _S524;
        float _S526 = coat_frame_1.ior - 1.0f;
        float _S527 = coat_frame_1.ior + 1.0f;
        float _S528 = _S524 - 1.0f;
        float _S529 = _S524 + 1.0f;
        float _S530 = _S525 - 1.0f;
        float _S531 = _S529 * _S530;
        float _S532 = 0.5f + _S526 * (3.0f * coat_frame_1.ior + 1.0f) / (6.0f * _S527 * _S527) + _S524 * _S528 * _S528 / (_S529 * _S529 * _S529) * (F32_log((_S526 / _S527))) - 2.0f * _S524 * coat_frame_1.ior * (_S524 + 2.0f * coat_frame_1.ior - 1.0f) / _S531 + 8.0f * _S525 * (_S525 + 1.0f) / (_S531 * _S530) * (F32_log((coat_frame_1.ior)));
        float _S533 = 1.0f - (1.0f - _S532) / _S524;
        float3  _S534 = make_float3 (1.0f) - material_7.albedo;
        float3  _S535 = clamp_1(material_7.albedo + _S534 / make_float3 (21.0f) - (make_float3 (1.0f) - material_7.specular_tint) * (material_7.albedo + _S534 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S522, make_float3 (1.0f));
        float3  _S536 = mix_0(material_7.albedo, _S535, material_7.metallic);
        float3  _S537 = material_7.coat_tint;
        float3  _S538 = _S537 * _S537 * make_float3 (1.0f - _S533) / (make_float3 (1.0f) - _S536 * make_float3 (_S533));
        series_0 = _S538;
    }
    else
    {
        series_0 = _S522;
    }
    return series_0;
}

__device__ __forceinline__ float3  reflectedHalf(float3  in_dir_1, float3  out_dir_0)
{
    float3  _S539 = negate_0(in_dir_1);
    float3  _S540 = _S539 + out_dir_0;
    float3  _S541 = ((((_S540)) * make_float3(rnorm3df(((_S540)).x, ((_S540)).y, ((_S540)).z))));
    return _S541;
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
    float _S542 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S543 = eta_i_0 / eta_o_0 * _S542;
    bool _S544 = _S543 < 1.0f;
    float kr_0;
    if(_S544)
    {
        float _S545 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S543 * _S543))))));
        bool _S546 = eta_i_0 == eta_o_0;
        float _S547 = _slang_select(_S546, cos_theta_0,_S545);
        float _S548 = eta_o_0 * cos_theta_0;
        float _S549 = eta_i_0 * _S547;
        float _S550 = (_S548 - _S549) / (_S548 + _S549);
        float _S551 = eta_i_0 * cos_theta_0;
        float _S552 = eta_o_0 * _S547;
        float _S553 = (_S551 - _S552) / (_S551 + _S552);
        float _S554 = (_S550 * _S550 + _S553 * _S553) / 2.0f;
        kr_0 = _S554;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

static __device__ float3  refract_0(float3  i_9, float3  n_8, float eta_0)
{
    float _S555 = dot_0(n_8, i_9);
    float _S556 = 1.0f - eta_0 * eta_0 * (1.0f - _S555 * _S555);
    if(_S556 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_9 - make_float3 (eta_0 * _S555 + (F32_sqrt((_S556)))) * n_8;
}

static __device__ float3  reflect_0(float3  i_10, float3  n_9)
{
    return i_10 - make_float3 (2.0f * dot_0(n_9, i_10)) * n_9;
}

__device__ float anisotropicG1(float3  w_1, float2  alphas_2)
{
    float _S557 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S557 / (_S557 + length_0(make_float3 (alphas_2.x * w_1.x, alphas_2.y * w_1.y, _S557)));
}

__device__ float smithG1(float alpha_3, float n_dot_x_0)
{
    bool _S558 = !(alpha_3 > 0.0f);
    if(_S558)
    {
        return 1.0f;
    }
    float _S559 = alpha_3 * alpha_3;
    return 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S559 + (1.0f - _S559) * n_dot_x_0 * n_dot_x_0))));
}

__device__ float maskingG1(float3  l_0, float3  n_i_3, float side_0, float alpha_4, AnisotropicFrame frame_2)
{
    bool _S560 = (frame_2.alphas.x) > 0.0f;
    if(_S560)
    {
        float3  _S561 = anisotropicLocal(l_0, frame_2.tangent, n_i_3 * make_float3 (side_0));
        float _S562 = anisotropicG1(_S561, frame_2.alphas);
        return _S562;
    }
    float _S563 = smithG1(alpha_4, (F32_max((side_0 * dot_0(n_i_3, l_0)), (0.0f))));
    return _S563;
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
    HalfTerms_0 _S564;
    (&_S564)->v_dot_h_0 = v_dot_h_1;
    (&_S564)->refracted_1 = refracted_2;
    (&_S564)->F_dielectric_0 = F_dielectric_1;
    (&_S564)->G1_l_0 = G1_l_1;
    return _S564;
}

struct CoatLayer_0
{
    float3  coat_0;
    float3  up_0;
    float3  through_0;
};

static __device__ CoatLayer_0 CoatLayer_x24init_0(float3  coat_1, float3  up_1, float3  through_1)
{
    CoatLayer_0 _S565;
    (&_S565)->coat_0 = coat_1;
    (&_S565)->up_0 = up_1;
    (&_S565)->through_0 = through_1;
    return _S565;
}

__device__ __forceinline__ float coatFresnel(float3  in_dir_2, float3  v_10, float3  coat_h_1, CoatFrame coat_frame_2, float eta_i_1, bool behind_0)
{
    float _S566 = dot_0(coat_frame_2.normal, reflect_0(in_dir_2, coat_h_1));
    float _S567 = (F32_abs((dot_0(v_10, coat_h_1))));
    float _S568 = eta_i_1 / coat_frame_2.ior * (F32_sqrt(((F32_max((1.0f - _S567 * _S567), (0.0f))))));
    float _S569 = (F32_sqrt(((F32_max((1.0f - _S568 * _S568), (0.0f))))));
    float _S570 = _slang_select(behind_0, _S569,_S567);
    float _S571 = _slang_select(behind_0, coat_frame_2.ior,1.0f);
    float _S572 = _slang_select(behind_0, 1.0f,coat_frame_2.ior);
    float _S573 = fresnel(_S570, _S571, _S572);
    float _S574 = smithG1(coat_frame_2.alpha, _S566);
    float _S575 = _S573 * _S574;
    bool _S576 = _S566 > 0.0f;
    float _S577 = _slang_select(_S576, _S575,0.0f);
    return _S577;
}

static __device__ Weights Weights_x24init_0(float v_dot_h_2, float3  refracted_3, float3  F_0, float reflect_weight_0, float3  diffuse_weight_0, float3  refract_weight_0, float p_diffuse_0, float p_reflect_0, float p_refract_0, float p_sheen_velvet_0, float p_toon_0, float3  sheen_0, float3  toon_0, float3  coat_2, float p_coat_0, float translucent_share_0)
{
    Weights _S578;
    (&_S578)->v_dot_h = v_dot_h_2;
    (&_S578)->refracted = refracted_3;
    (&_S578)->F = F_0;
    (&_S578)->reflect_weight = reflect_weight_0;
    (&_S578)->diffuse_weight = diffuse_weight_0;
    (&_S578)->refract_weight = refract_weight_0;
    (&_S578)->p_diffuse = p_diffuse_0;
    (&_S578)->p_reflect = p_reflect_0;
    (&_S578)->p_refract = p_refract_0;
    (&_S578)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S578)->p_toon = p_toon_0;
    (&_S578)->sheen = sheen_0;
    (&_S578)->toon = toon_0;
    (&_S578)->coat = coat_2;
    (&_S578)->p_coat = p_coat_0;
    (&_S578)->translucent_share = translucent_share_0;
    return _S578;
}

static __device__ bool any_0(bool3  x_18)
{
    bool result_7 = false;
    int i_11 = int(0);
    for(;;)
    {
        if(i_11 < int(3))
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
            result_7 = (bool((_slang_vector_get_element(x_18, i_11))));
        }
        i_11 = i_11 + int(1);
    }
    return result_7;
}

__device__ float translucentShare(BSDFMaterial material_8)
{
    float _S579 = rgb_to_greyscale(material_8.translucent);
    float _S580 = rgb_to_greyscale(material_8.albedo);
    float _S581 = _S579 / (_S580 + _S579);
    bool _S582 = _S579 > 0.0f;
    float _S583 = _slang_select(_S582, _S581,0.0f);
    return _S583;
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_3, float3  v_11, float3  n_i_4, float3  h_1, float3  coat_h_2, float3  ggx_n_0, float3  coat_n_0, AnisotropicFrame frame_3, SheenProfile sheen_profile_0, CoatFrame coat_frame_3, float3  coat_series_0, BSDFMaterial material_9, float eta_i_2, float eta_o_1)
{
    float _S584 = (F32_min(((F32_sqrt((material_9.specular_level))) * (F32_abs((eta_i_2 - eta_o_1))) / (eta_i_2 + eta_o_1)), (0.9999847412109375f)));
    float _S585 = _S584 * _S584;
    float _S586 = (1.0f + _S584) / (1.0f - _S584);
    float3  _S587 = make_float3 (1.0f);
    float3  _S588 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  scale_1;
    if(sheen_profile_0.on)
    {
        float _S589 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S590 = make_float3 (1.0f) - material_9.sheen * make_float3 (_S589);
        float _S591 = rgb_to_greyscale(material_9.sheen);
        float _S592 = _S591 * _S589;
        float3  _S593 = material_9.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S592;
        sheen_1 = _S593;
        scale_1 = _S590;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S588;
        scale_1 = _S587;
    }
    float _S594 = (F32_abs((material_9.toon.x)));
    bool _S595 = _S594 > 0.0f;
    float toon_component_0;
    float3  toon_1;
    if(_S595)
    {
        float _S596 = (F32_min((_S594), (1.0f)));
        float3  scale_2 = scale_1 * make_float3 (1.0f - _S596);
        float _S597 = rgb_to_greyscale(material_9.albedo);
        float _S598 = _S596 * _S597;
        float3  _S599 = make_float3 (_S596) * material_9.albedo;
        toon_component_0 = _S598;
        toon_1 = _S599;
        scale_1 = scale_2;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S588;
    }
    bool _S600 = (material_9.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S600)
    {
        float _S601 = frame_3.alphas.x;
        float _S602 = (F32_sqrt(((F32_min((_S601), (frame_3.alphas.y))))));
        bool _S603 = _S601 > 0.0f;
        float _S604 = _slang_select(_S603, _S602,material_9.roughness);
        float _S605 = _S604 * _S604;
        float _S606 = (F32_pow((_S605), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S605) / (1.0f + 1.28094995021820068f * _S605);
        bool _S607 = _S605 > 0.0f;
        float _S608 = _slang_select(_S607, _S606,0.0f);
        float _S609 = clamp_0(dot_0(n_i_4, v_11), 0.0f, 1.0f);
        float _S610 = _S605 * _S604;
        float _S611 = (F32_min((1.00064504146575928f - _S604 * (0.00375499995425344f + _S609 * (-0.04133399948477745f + _S609 * (-0.90938502550125122f + _S609 * 0.35275399684906006f))) - _S605 * (0.27602800726890564f + _S609 * (1.27023398876190186f + _S609 * 0.04740000143647194f)) - _S610 * (0.31452900171279907f - _S609 * 0.34830701351165771f) + _S610 * _S604 * 0.27229699492454529f), (1.0f)));
        float3  _S612 = make_float3 (1.0f) - material_9.albedo;
        float3  _S613 = clamp_1(material_9.albedo + _S612 / make_float3 (21.0f) - (make_float3 (1.0f) - material_9.specular_tint) * (material_9.albedo + _S612 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S588, _S587);
        float3  _S614 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - _S613 * make_float3 (_S608)), make_float3 (1.0f / (F32_max((_S611), (0.0000152587890625f)))));
        rebounce_0 = _S614;
    }
    else
    {
        rebounce_0 = _S587;
    }
    float _S615 = dot_0(h_1, v_11);
    float _S616 = (F32_abs((_S615)));
    bool _S617 = eta_i_2 > eta_o_1;
    float _S618 = _slang_select(_S617, _S586,1.0f);
    float _S619 = _slang_select(_S617, 1.0f,_S586);
    float _S620 = fresnel(_S616, _S618, _S619);
    float _S621 = eta_i_2 * eta_i_2;
    float _S622 = eta_o_1 * eta_o_1;
    bool _S623 = (_S621 * (1.0f - _S615 * _S615)) >= _S622;
    float3  _S624 = material_9.specular_tint * make_float3 (_S585);
    float3  _S625 = make_float3 (1.0f) - _S624;
    float _S626 = 1.0f - _S585;
    float3  _S627 = _S624 + _S625 * make_float3 (_S620 - _S585) / make_float3 (_S626);
    float3  _S628 = _slang_select(_S623, _S587,_S627);
    bool _S629 = (material_9.transmission) > 0.0f;
    bool _S630;
    if(_S629)
    {
        _S630 = !_S623;
    }
    else
    {
        _S630 = false;
    }
    float3  refracted_4;
    if(_S630)
    {
        float _S631 = eta_i_2 / eta_o_1;
        float3  _S632 = refract_0(in_dir_3, h_1, _S631);
        float3  _S633 = ((((_S632)) * make_float3(rnorm3df(((_S632)).x, ((_S632)).y, ((_S632)).z))));
        refracted_4 = _S633;
    }
    else
    {
        refracted_4 = _S588;
    }
    float _S634 = 1.0f - material_9.metallic;
    float _S635 = (1.0f - material_9.transmission) * _S634;
    bool _S636 = _S635 > 0.0f;
    float G1_l_2;
    if(_S636)
    {
        float _S637 = material_9.roughness;
        float _S638 = maskingG1(reflect_0(in_dir_3, h_1), n_i_4, 1.0f, _S637 * _S637, frame_3);
        G1_l_2 = _S638;
    }
    else
    {
        G1_l_2 = 0.0f;
    }
    HalfTerms_0 _S639 = HalfTerms_x24init_0(_S615, refracted_4, _S628, G1_l_2);
    CoatLayer_0 _S640 = CoatLayer_x24init_0(_S588, _S587, _S587);
    bool _S641 = (dot_0(coat_h_2, coat_h_2)) > 0.0f;
    CoatLayer_0 layer_0;
    if(_S641)
    {
        float _S642 = coatFresnel(in_dir_3, v_11, coat_h_2, coat_frame_3, eta_i_2, _S617);
        float _S643 = material_9.coat * _S642;
        float3  _S644 = material_9.coat_tint;
        float3  _S645 = _S644 * _S644;
        float3  _S646 = _slang_select(_S617, _S645,_S587);
        float3  _S647 = make_float3 (_S643) * _S646;
        float _S648 = 1.0f - _S642;
        bool _S649 = !_S617;
        float3  _S650 = _slang_select(_S649, coat_series_0,_S587);
        float3  _S651 = mix_0(_S587, make_float3 (_S648) * _S650, material_9.coat);
        float3  _S652 = mix_0(_S587, make_float3 (_S648) * material_9.coat_tint, material_9.coat);
        CoatLayer_0 _S653 = CoatLayer_x24init_0(_S647, _S651, _S652);
        layer_0 = _S653;
    }
    else
    {
        layer_0 = _S640;
    }
    float3  _S654 = scale_1 * layer_0.coat_0;
    float _S655 = rgb_to_greyscale(_S654);
    float3  F_metal_0;
    if(_S600)
    {
        float _S656 = (F32_min(((F32_abs((_S639.v_dot_h_0)))), (1.0f)));
        float _S657 = 1.0f - _S656;
        float _S658 = _S657 * _S657;
        float3  _S659 = make_float3 (1.0f) - material_9.albedo;
        float3  _S660 = material_9.albedo + _S659 * make_float3 (0.46266436576843262f);
        float3  _S661 = clamp_1(material_9.albedo + _S659 * make_float3 (_S658) * make_float3 (_S658) * make_float3 (_S657) - (make_float3 (1.0f) - material_9.specular_tint) * _S660 * make_float3 (_S656) * make_float3 (_S658) * make_float3 (_S658) * make_float3 (_S658) * make_float3 (17.65138435363769531f), _S588, _S587);
        F_metal_0 = _S661;
    }
    else
    {
        F_metal_0 = _S588;
    }
    float3  _S662 = mix_0(_S639.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
    CoatLayer_0 _S663 = layer_0;
    float3  F_1 = _S662 * scale_1 * layer_0.up_0;
    float _S664 = rgb_to_greyscale(F_1);
    float3  _S665 = make_float3 (_S635) * (make_float3 (1.0f) - _S639.F_dielectric_0 * make_float3 (_S639.G1_l_0)) * scale_1;
    float3  _S666 = _S665 * _S663.up_0;
    float _S667 = material_9.transmission * _S634;
    float3  _S668 = make_float3 (_S667) * (make_float3 (1.0f) - _S639.F_dielectric_0) * scale_1;
    CoatLayer_0 _S669 = layer_0;
    float3  _S670 = _S668 * layer_0.through_0;
    float _S671 = (F32_max((_S664), (0.0f)));
    float _S672 = rgb_to_greyscale(_S666);
    float _S673 = (F32_max((_S672), (0.0f)));
    float _S674 = rgb_to_greyscale(_S670);
    float _S675 = length_0(_S639.refracted_1);
    float _S676 = sign_0(_S675);
    float _S677 = (F32_max((_S674 * _S676), (0.0f)));
    float _S678 = _S671 + _S673 + _S677 + toon_component_0 + _S655;
    float _S679 = (F32_min((sheen_component_0), (1.0f)));
    bool _S680 = sheen_component_0 > 0.0f;
    if(_S680)
    {
        _S630 = !(_S678 > 0.0f);
    }
    else
    {
        _S630 = false;
    }
    float _S681 = _slang_select(_S630, 1.0f,_S679);
    float _S682 = (1.0f - _S681) / (F32_max((_S678), (0.0000152587890625f)));
    float _S683 = _S673 * _S682;
    float _S684 = _S671 * _S682;
    float _S685 = _S677 * _S682;
    Weights _S686 = Weights_x24init_0(_S639.v_dot_h_0, _S639.refracted_1, F_1, 1.0f, _S666, _S670, _S683, _S684, _S685, _S681, toon_component_0 * _S682, sheen_1, toon_1, _S654, _S655 * _S682, 0.0f);
    bool _S687 = any_0(ggx_n_0 != h_1);
    Weights leaving_0;
    if(_S687)
    {
        float _S688 = dot_0(ggx_n_0, v_11);
        float _S689 = (F32_abs((_S688)));
        float _S690 = _slang_select(_S617, _S586,1.0f);
        float _S691 = _slang_select(_S617, 1.0f,_S586);
        float _S692 = fresnel(_S689, _S690, _S691);
        bool _S693 = (_S621 * (1.0f - _S688 * _S688)) >= _S622;
        float3  _S694 = _S624 + _S625 * make_float3 (_S692 - _S585) / make_float3 (_S626);
        float3  _S695 = _slang_select(_S693, _S587,_S694);
        if(_S629)
        {
            _S630 = !_S693;
        }
        else
        {
            _S630 = false;
        }
        if(_S630)
        {
            float _S696 = eta_i_2 / eta_o_1;
            float3  _S697 = refract_0(in_dir_3, ggx_n_0, _S696);
            float3  _S698 = ((((_S697)) * make_float3(rnorm3df(((_S697)).x, ((_S697)).y, ((_S697)).z))));
            refracted_4 = _S698;
        }
        else
        {
            refracted_4 = _S588;
        }
        if(_S636)
        {
            float _S699 = material_9.roughness;
            float _S700 = maskingG1(reflect_0(in_dir_3, ggx_n_0), n_i_4, 1.0f, _S699 * _S699, frame_3);
            G1_l_2 = _S700;
        }
        else
        {
            G1_l_2 = 0.0f;
        }
        HalfTerms_0 _S701 = HalfTerms_x24init_0(_S688, refracted_4, _S695, G1_l_2);
        float _S702 = rgb_to_greyscale(_S654);
        if(_S600)
        {
            float _S703 = (F32_min(((F32_abs((_S701.v_dot_h_0)))), (1.0f)));
            float _S704 = 1.0f - _S703;
            float _S705 = _S704 * _S704;
            float3  _S706 = make_float3 (1.0f) - material_9.albedo;
            float3  _S707 = material_9.albedo + _S706 * make_float3 (0.46266436576843262f);
            float3  _S708 = clamp_1(material_9.albedo + _S706 * make_float3 (_S705) * make_float3 (_S705) * make_float3 (_S704) - (make_float3 (1.0f) - material_9.specular_tint) * _S707 * make_float3 (_S703) * make_float3 (_S705) * make_float3 (_S705) * make_float3 (_S705) * make_float3 (17.65138435363769531f), _S588, _S587);
            F_metal_0 = _S708;
        }
        else
        {
            F_metal_0 = _S588;
        }
        float3  _S709 = mix_0(_S701.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
        float3  F_2 = _S709 * scale_1 * _S663.up_0;
        float _S710 = rgb_to_greyscale(F_2);
        float3  _S711 = make_float3 (_S635) * (make_float3 (1.0f) - _S701.F_dielectric_0 * make_float3 (_S701.G1_l_0)) * scale_1 * _S663.up_0;
        float3  _S712 = make_float3 (_S667) * (make_float3 (1.0f) - _S701.F_dielectric_0) * scale_1 * _S669.through_0;
        float _S713 = (F32_max((_S710), (0.0f)));
        float _S714 = rgb_to_greyscale(_S711);
        float _S715 = (F32_max((_S714), (0.0f)));
        float _S716 = rgb_to_greyscale(_S712);
        float _S717 = sign_0(length_0(_S701.refracted_1));
        float _S718 = (F32_max((_S716 * _S717), (0.0f)));
        float _S719 = _S713 + _S715 + _S718 + toon_component_0 + _S702;
        if(_S680)
        {
            _S630 = !(_S719 > 0.0f);
        }
        else
        {
            _S630 = false;
        }
        float _S720 = _slang_select(_S630, 1.0f,_S679);
        float _S721 = (1.0f - _S720) / (F32_max((_S719), (0.0000152587890625f)));
        float _S722 = _S715 * _S721;
        float _S723 = _S713 * _S721;
        float _S724 = _S718 * _S721;
        Weights _S725 = Weights_x24init_0(_S701.v_dot_h_0, _S701.refracted_1, F_2, 1.0f, _S711, _S712, _S722, _S723, _S724, _S720, toon_component_0 * _S721, sheen_1, toon_1, _S654, _S702 * _S721, 0.0f);
        leaving_0 = _S725;
    }
    else
    {
        leaving_0 = _S686;
    }
    bool _S726 = any_0(coat_n_0 != coat_h_2);
    if(_S726)
    {
        _S630 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
    }
    else
    {
        _S630 = false;
    }
    Weights coated_0;
    if(_S630)
    {
        bool _S727 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
        if(_S727)
        {
            float _S728 = coatFresnel(in_dir_3, v_11, coat_n_0, coat_frame_3, eta_i_2, _S617);
            float _S729 = material_9.coat * _S728;
            float3  _S730 = material_9.coat_tint;
            float3  _S731 = _S730 * _S730;
            float3  _S732 = _slang_select(_S617, _S731,_S587);
            float3  _S733 = make_float3 (_S729) * _S732;
            float _S734 = 1.0f - _S728;
            bool _S735 = !_S617;
            float3  _S736 = _slang_select(_S735, coat_series_0,_S587);
            float3  _S737 = mix_0(_S587, make_float3 (_S734) * _S736, material_9.coat);
            float3  _S738 = mix_0(_S587, make_float3 (_S734) * material_9.coat_tint, material_9.coat);
            CoatLayer_0 _S739 = CoatLayer_x24init_0(_S733, _S737, _S738);
            layer_0 = _S739;
        }
        else
        {
            layer_0 = _S640;
        }
        float3  _S740 = scale_1 * layer_0.coat_0;
        float _S741 = rgb_to_greyscale(_S740);
        if(_S600)
        {
            float _S742 = (F32_min(((F32_abs((_S639.v_dot_h_0)))), (1.0f)));
            float _S743 = 1.0f - _S742;
            float _S744 = _S743 * _S743;
            float3  _S745 = make_float3 (1.0f) - material_9.albedo;
            float3  _S746 = material_9.albedo + _S745 * make_float3 (0.46266436576843262f);
            float3  _S747 = clamp_1(material_9.albedo + _S745 * make_float3 (_S744) * make_float3 (_S744) * make_float3 (_S743) - (make_float3 (1.0f) - material_9.specular_tint) * _S746 * make_float3 (_S742) * make_float3 (_S744) * make_float3 (_S744) * make_float3 (_S744) * make_float3 (17.65138435363769531f), _S588, _S587);
            F_metal_0 = _S747;
        }
        else
        {
            F_metal_0 = _S588;
        }
        float3  _S748 = mix_0(_S639.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
        CoatLayer_0 _S749 = layer_0;
        float3  F_3 = _S748 * scale_1 * layer_0.up_0;
        float _S750 = rgb_to_greyscale(F_3);
        float3  _S751 = _S665 * _S749.up_0;
        float3  _S752 = _S668 * layer_0.through_0;
        float _S753 = (F32_max((_S750), (0.0f)));
        float _S754 = rgb_to_greyscale(_S751);
        float _S755 = (F32_max((_S754), (0.0f)));
        float _S756 = rgb_to_greyscale(_S752);
        float _S757 = sign_0(_S675);
        float _S758 = (F32_max((_S756 * _S757), (0.0f)));
        float _S759 = _S753 + _S755 + _S758 + toon_component_0 + _S741;
        if(_S680)
        {
            _S630 = !(_S759 > 0.0f);
        }
        else
        {
            _S630 = false;
        }
        float _S760 = _slang_select(_S630, 1.0f,_S679);
        float _S761 = (1.0f - _S760) / (F32_max((_S759), (0.0000152587890625f)));
        float _S762 = _S755 * _S761;
        float _S763 = _S753 * _S761;
        float _S764 = _S758 * _S761;
        Weights _S765 = Weights_x24init_0(_S639.v_dot_h_0, _S639.refracted_1, F_3, 1.0f, _S751, _S752, _S762, _S763, _S764, _S760, toon_component_0 * _S761, sheen_1, toon_1, _S740, _S741 * _S761, 0.0f);
        coated_0 = _S765;
    }
    else
    {
        coated_0 = _S686;
    }
    float _S766 = translucentShare(material_9);
    return Weights_x24init_0(leaving_0.v_dot_h, leaving_0.refracted, leaving_0.F, leaving_0.reflect_weight, _S686.diffuse_weight, leaving_0.refract_weight, _S686.p_diffuse, leaving_0.p_reflect, leaving_0.p_refract, _S686.p_sheen_velvet, _S686.p_toon, sheen_1, toon_1, coated_0.coat, coated_0.p_coat, _S766);
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_10, Weights w_2)
{
    float _S767 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S768 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S769 = 1.0f - w_2.translucent_share;
    bool _S770 = n_i_dot_l_0 < 0.0f;
    float _S771 = _slang_select(_S770, w_2.translucent_share,_S769);
    float _S772 = _S768 * _S771;
    bool _S773 = (w_2.translucent_share) > 0.0f;
    float _S774 = _slang_select(_S773, _S772,_S767);
    bool _S775 = n_i_dot_v_0 > 0.0f;
    float _S776 = _slang_select(_S775, _S774,0.0f);
    return _S776;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_1, float3  n_i_5, BSDFMaterial material_11, Weights w_3)
{
    bool _S777 = (dot_0(n_i_5, l_1)) < 0.0f;
    float3  _S778 = _slang_select(_S777, material_11.translucent,material_11.albedo);
    float _S779 = 1.0f - w_3.translucent_share;
    float _S780 = _slang_select(_S777, w_3.translucent_share,_S779);
    float3  _S781 = _S778 / make_float3 (_S780);
    bool _S782 = (w_3.translucent_share) > 0.0f;
    float3  _S783 = _slang_select(_S782, _S781,material_11.albedo);
    return w_3.diffuse_weight * _S783 / make_float3 (w_3.p_diffuse);
}

__device__ float anisotropicD(float3  h_2, float2  alphas_3)
{
    float _S784 = alphas_3.x;
    float _S785 = h_2.x / _S784;
    float _S786 = alphas_3.y;
    float _S787 = h_2.y / _S786;
    float _S788 = h_2.z;
    float _S789 = _S785 * _S785 + _S787 * _S787 + _S788 * _S788;
    return 1.0f / (F32_max((3.14159274101257324f * _S784 * _S786 * _S789 * _S789), (1.17549435082228751e-38f)));
}

__device__ float trowbridgeReitz(float alpha_5, float n_dot_h_0)
{
    float _S790 = alpha_5 * alpha_5;
    float _S791 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S790 * n_dot_h_0 * n_dot_h_0;
    return _S790 / (F32_max((3.14159274101257324f * _S791 * _S791), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_12, float3  h_3, float3  n_i_6, float n_i_dot_v_1, float alpha_6, AnisotropicFrame frame_4, float v_dot_h_3)
{
    float _S792 = dot_0(n_i_6, h_3);
    bool _S793 = (frame_4.alphas.x) > 0.0f;
    bool _S794;
    if(_S793)
    {
        float3  _S795 = anisotropicLocal(v_12, frame_4.tangent, n_i_6);
        float _S796 = anisotropicG1(_S795, frame_4.alphas);
        float3  _S797 = anisotropicLocal(h_3, frame_4.tangent, n_i_6);
        float _S798 = anisotropicD(_S797, frame_4.alphas);
        float _S799 = _S796 * _S798;
        float _S800 = _S799 * v_dot_h_3 / n_i_dot_v_1;
        bool _S801 = v_dot_h_3 > 0.0f;
        if(_S801)
        {
            _S794 = _S792 > 0.0f;
        }
        else
        {
            _S794 = false;
        }
        if(_S794)
        {
            _S794 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S794 = false;
        }
        float _S802 = _slang_select(_S794, _S800,0.0f);
        return _S802;
    }
    float _S803 = smithG1(alpha_6, n_i_dot_v_1);
    float _S804 = _S803 * v_dot_h_3;
    float _S805 = trowbridgeReitz(alpha_6, _S792);
    float _S806 = _S804 * _S805 / n_i_dot_v_1;
    bool _S807 = alpha_6 > 0.0f;
    if(_S807)
    {
        _S794 = v_dot_h_3 > 0.0f;
    }
    else
    {
        _S794 = false;
    }
    if(_S794)
    {
        _S794 = _S792 > 0.0f;
    }
    else
    {
        _S794 = false;
    }
    if(_S794)
    {
        _S794 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S794 = false;
    }
    float _S808 = _slang_select(_S794, _S806,0.0f);
    return _S808;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_0, Weights w_4, float eta_i_3, float eta_o_2)
{
    float _S809 = eta_i_3 * w_4.v_dot_h + eta_o_2 * l_dot_h_0;
    float _S810 = w_4.p_refract * pdf_h_0 * eta_o_2 * eta_o_2 * (F32_abs((l_dot_h_0))) / (_S809 * _S809);
    bool _S811 = eta_i_3 != eta_o_2;
    bool _S812;
    if(_S811)
    {
        _S812 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S812 = false;
    }
    float _S813 = _slang_select(_S812, _S810,0.0f);
    return _S813;
}

static __device__ float3  sqrt_1(float3  x_19)
{
    float3  result_8;
    int i_12 = int(0);
    for(;;)
    {
        if(i_12 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_8, i_12) = (F32_sqrt((_slang_vector_get_element(x_19, i_12))));
        i_12 = i_12 + int(1);
    }
    return result_8;
}

__device__ __forceinline__ float3  refractBSDF(float G1_l_3, BSDFMaterial material_12, Weights w_5)
{
    bool _S814 = (material_12.ior) == 1.0f;
    float _S815 = _slang_select(_S814, 1.0f,G1_l_3);
    return w_5.refract_weight * make_float3 (_S815) * sqrt_1(material_12.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_1, Weights w_6)
{
    float _S816 = w_6.p_reflect * pdf_h_1 / (4.0f * w_6.v_dot_h);
    bool _S817 = pdf_h_1 > 0.0f;
    float _S818 = _slang_select(_S817, _S816,0.0f);
    return _S818;
}

__device__ __forceinline__ float3  reflectBSDF(float G1_l_4, Weights w_7)
{
    float3  _S819 = make_float3 (0.0f);
    float3  _S820 = make_float3 (w_7.reflect_weight * G1_l_4) * w_7.F / make_float3 (w_7.p_reflect);
    bool _S821 = (w_7.p_reflect) > 0.0f;
    float3  _S822 = _slang_select(_S821, _S820,_S819);
    return _S822;
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_8)
{
    float _S823 = w_8.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S824 = n_i_dot_l_1 > 0.0f;
    bool _S825;
    if(_S824)
    {
        _S825 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S825 = false;
    }
    float _S826 = _slang_select(_S825, _S823,0.0f);
    return _S826;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_13, float3  h_4, float3  n_i_7, BSDFMaterial material_13, Weights w_9)
{
    float _S827 = dot_0(n_i_7, h_4);
    float _S828 = (F32_max((dot_0(n_i_7, l_2)), (0.0f)));
    float _S829 = (F32_max((dot_0(n_i_7, v_13)), (0.0f)));
    bool _S830 = (material_13.velvet) > 0.0f;
    float f_0;
    if(_S830)
    {
        float _S831 = (F32_max((material_13.sheen_roughness), (0.00999999977648258f)));
        float _S832 = _S831 * _S831;
        float _S833 = (F32_max((1.0f - _S827 * _S827), (0.0000152587890625f)));
        float _S834 = (F32_exp((- _S827 * _S827 / (_S833 * _S832)))) / (3.14159274101257324f * _S832 * _S833 * _S833) * (F32_min((1.0f), (2.0f * _S827 * (F32_min((_S828), (_S829))) / (F32_max(((F32_abs((dot_0(h_4, v_13))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S828 * _S829), (0.0000152587890625f)));
        f_0 = _S834;
    }
    else
    {
        float _S835 = 1.0f / (F32_max((material_13.sheen_roughness), (0.05000000074505806f)));
        float _S836 = (2.0f + _S835) * (F32_pow(((F32_max((1.0f - _S827 * _S827), (0.0f)))), (0.5f * _S835))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S828 + _S829 - _S828 * _S829)), (0.0000152587890625f)));
        f_0 = _S836;
    }
    return w_9.sheen * make_float3 (f_0 * _S828 * 2.0f * 3.14159274101257324f / w_9.p_sheen_velvet);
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
    float _S837 = (F32_max((1.0f - (t_4 - a_4) / (F32_max((s_1), (0.0000152587890625f)))), (0.0f)));
    bool _S838 = t_4 < a_4;
    float _S839 = _slang_select(_S838, 1.0f,_S837);
    return _S839;
}

__device__ __forceinline__ float toonIntegral(float t_5, float a_5, float s_2, bool glossy_0)
{
    float _S840 = (F32_min((t_5), (a_5)));
    float _S841 = (F32_sin((_S840)));
    float _S842 = _S841 * _S841 / 2.0f;
    float _S843 = 1.0f - (F32_cos((_S840)));
    float _S844 = _slang_select(glossy_0, _S843,_S842);
    bool _S845 = t_5 > a_5;
    bool _S846;
    if(_S845)
    {
        _S846 = s_2 > 0.0f;
    }
    else
    {
        _S846 = false;
    }
    float integral_0;
    if(_S846)
    {
        if(glossy_0)
        {
            float _S847 = (F32_cos((a_5)));
            float _S848 = (F32_cos((t_5)));
            float integral_1 = _S844 + ((1.0f + a_5 / s_2) * (_S847 - _S848) - ((F32_sin((t_5))) - t_5 * _S848 - ((F32_sin((a_5))) - a_5 * _S847)) / s_2);
            integral_0 = integral_1;
        }
        else
        {
            float _S849 = 2.0f * a_5;
            float _S850 = (F32_cos((_S849)));
            float _S851 = 2.0f * t_5;
            float _S852 = (F32_cos((_S851)));
            float integral_2 = _S844 + ((1.0f + a_5 / s_2) * (_S850 - _S852) / 4.0f - ((F32_sin((_S851))) / 8.0f - t_5 * _S852 / 4.0f - ((F32_sin((_S849))) / 8.0f - a_5 * _S850 / 4.0f)) / s_2);
            integral_0 = integral_2;
        }
    }
    else
    {
        integral_0 = _S844;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_6, float s_3, float b_1, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S853;
    (&_S853)->glossy = glossy_1;
    (&_S853)->a = a_6;
    (&_S853)->s = s_3;
    (&_S853)->b = b_1;
    (&_S853)->norm = norm_0;
    (&_S853)->view = view_0;
    (&_S853)->axis = axis_0;
    return _S853;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_14, float3  n_i_8, BSDFMaterial material_14)
{
    float _S854 = material_14.toon.x;
    bool _S855 = _S854 < 0.0f;
    float _S856 = clamp_0(material_14.toon.y / _S854, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S857 = clamp_0(material_14.toon.z / _S854, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S858 = (F32_min((_S856 + _S857), (1.57079637050628662f)));
    float _S859 = dot_0(n_i_8, v_14);
    float _S860 = toonP((F32_acos(((F32_min((_S859), (1.0f)))))), _S856, _S857);
    float3  axis_1;
    if(_S855)
    {
        float3  _S861 = make_float3 (2.0f * _S859) * n_i_8 - v_14;
        float3  _S862 = ((((_S861)) * make_float3(rnorm3df(((_S861)).x, ((_S861)).y, ((_S861)).z))));
        axis_1 = _S862;
    }
    else
    {
        axis_1 = n_i_8;
    }
    float _S863 = toonIntegral(_S858, _S856, _S857, _S855);
    return ToonProfile_x24init_0(_S855, _S856, _S857, _S858, 6.28318548202514648f * _S863, _S860, axis_1);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_9, ToonProfile profile_1, Weights w_10)
{
    float _S864 = dot_0(n_i_9, l_3);
    float _S865 = dot_0(l_3, profile_1.axis);
    float _S866 = _slang_select(profile_1.glossy, _S865,_S864);
    float _S867 = (F32_acos((clamp_0(_S866, -1.0f, 1.0f))));
    float _S868 = toonP(_S867, profile_1.a, profile_1.s);
    float _S869 = w_10.p_toon * _S868;
    float _S870 = _slang_select(profile_1.glossy, 1.0f,_S864);
    float _S871 = _S869 * _S870 / profile_1.norm;
    bool _S872;
    if(profile_1.glossy)
    {
        _S872 = true;
    }
    else
    {
        _S872 = _S864 > 0.0f;
    }
    float _S873 = _slang_select(_S872, _S871,0.0f);
    return _S873;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_10, ToonProfile profile_2, Weights w_11)
{
    float _S874 = (F32_max((dot_0(n_i_10, l_4)), (0.0f)));
    float _S875 = _slang_select(profile_2.glossy, _S874,profile_2.view);
    return w_11.toon * make_float3 (_S875) / make_float3 (w_11.p_toon);
}

__device__ __forceinline__ float coatPDF(float3  v_15, float3  coat_h_3, CoatFrame coat_frame_4, Weights w_12)
{
    bool _S876 = !((coat_frame_4.alpha) > 0.0f);
    if(_S876)
    {
        return 0.0f;
    }
    float _S877 = dot_0(coat_frame_4.normal, v_15);
    float _S878 = smithG1(coat_frame_4.alpha, _S877);
    float _S879 = trowbridgeReitz(coat_frame_4.alpha, dot_0(coat_frame_4.normal, coat_h_3));
    return w_12.p_coat * (_S878 * _S879 / (4.0f * _S877));
}

__device__ __forceinline__ float3  coatBSDF(Weights w_13)
{
    return w_13.coat / make_float3 (w_13.p_coat);
}

__device__ __forceinline__ void BSDF(float3  in_dir_4, float3  out_dir_1, float3  n_10, BSDFMaterial material_15, float eta_i_4, float eta_o_3, bool refracted_5, Facets facets_0, FixedArray<float3 , 6>  * throughputs_0, FixedArray<float, 6>  * pdfs_0)
{
    float3  _S880 = negate_0(in_dir_4);
    float _S881 = dot_0(n_10, _S880);
    float _S882 = sign_0(_S881);
    float3  _S883 = n_10 * make_float3 (_S882);
    float _S884 = dot_0(_S883, out_dir_1);
    float _S885 = material_15.roughness;
    float _S886 = _S885 * _S885;
    AnisotropicFrame _S887 = anisotropicFrame(material_15, _S883);
    SheenProfile _S888 = sheenProfile(_S880, _S883, material_15);
    CoatFrame _S889 = coatFrame(material_15, _S883);
    float3  _S890 = coatSeries(_S889, material_15);
    float _S891 = rgb_to_greyscale(material_15.translucent);
    bool _S892 = _S891 > 0.0f;
    bool _S893 = (dot_0(n_10, out_dir_1) * _S881) < 0.0f;
    bool _S894 = (F32_abs((material_15.toon.x))) > 0.0f;
    float3  _S895 = facets_0.coat_h;
    bool _S896 = (dot_0(_S895, _S895)) > 0.0f;
    bool _S897;
    if(_S892)
    {
        _S897 = _S893;
    }
    else
    {
        _S897 = false;
    }
    bool _S898 = _S897 == refracted_5;
    bool _S899 = !refracted_5;
    if(_S899)
    {
        _S897 = _S894;
    }
    else
    {
        _S897 = false;
    }
    bool _S900;
    if(_S899)
    {
        _S900 = _S896;
    }
    else
    {
        _S900 = false;
    }
    float3  _S901 = make_float3 (0.0f);
    float3  ggx_n_1;
    if(refracted_5)
    {
        float3  _S902 = negate_0(make_float3 (eta_i_4) * _S880 + make_float3 (eta_o_3) * out_dir_1);
        float3  _S903 = ((((_S902)) * make_float3(rnorm3df(((_S902)).x, ((_S902)).y, ((_S902)).z))));
        float _S904 = sign_0(dot_0(_S903, _S883));
        float3  _S905 = _S903 * make_float3 (_S904);
        ggx_n_1 = _S905;
    }
    else
    {
        float3  _S906 = reflectedHalf(in_dir_4, out_dir_1);
        ggx_n_1 = _S906;
    }
    float3  _S907 = _slang_select(_S900, ggx_n_1,_S901);
    Weights _S908 = lobeWeights(in_dir_4, _S880, _S883, facets_0.h, facets_0.coat_h, ggx_n_1, _S907, _S887, _S888, _S889, _S890, material_15, eta_i_4, eta_o_3);
    FixedArray<float3 , 6>  _S909 = { { _S901, _S901, _S901, _S901, _S901, _S901 } };
    (*throughputs_0)[int(0)] = _S901;
    (*throughputs_0)[int(1)] = _S901;
    (*throughputs_0)[int(2)] = _S901;
    (*throughputs_0)[int(3)] = _S901;
    (*throughputs_0)[int(4)] = _S901;
    (*throughputs_0)[int(5)] = _S901;
    FixedArray<float, 6>  _S910 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
    (*pdfs_0)[int(0)] = 0.0f;
    (*pdfs_0)[int(1)] = 0.0f;
    (*pdfs_0)[int(2)] = 0.0f;
    (*pdfs_0)[int(3)] = 0.0f;
    (*pdfs_0)[int(4)] = 0.0f;
    (*pdfs_0)[int(5)] = 0.0f;
    bool _S911;
    if(_S898)
    {
        _S911 = (_S908.p_diffuse) > 0.0f;
    }
    else
    {
        _S911 = false;
    }
    if(_S911)
    {
        float _S912 = diffusePDF(_S884, (F32_abs((_S881))), material_15, _S908);
        (*pdfs_0)[int(0)] = _S912;
        float3  _S913 = diffuseBSDF(out_dir_1, _S883, material_15, _S908);
        (*throughputs_0)[int(0)] = _S913;
    }
    float _S914 = _slang_select(refracted_5, _S908.p_refract,_S908.p_reflect);
    bool _S915 = _S914 > 0.0f;
    if(_S915)
    {
        float _S916 = vndfPDF(_S880, ggx_n_1, _S883, (F32_abs((_S881))), _S886, _S887, _S908.v_dot_h);
        if(refracted_5)
        {
            float _S917 = refractPDF(dot_0(out_dir_1, ggx_n_1), _S916, _S908, eta_i_4, eta_o_3);
            (*pdfs_0)[int(1)] = _S917;
            float _S918 = maskingG1(out_dir_1, _S883, -1.0f, _S886, _S887);
            float3  _S919 = refractBSDF(_S918, material_15, _S908);
            (*throughputs_0)[int(1)] = _S919;
        }
        else
        {
            float _S920 = reflectPDF(_S916, _S908);
            (*pdfs_0)[int(2)] = _S920;
            float _S921 = maskingG1(out_dir_1, _S883, 1.0f, _S886, _S887);
            float3  _S922 = reflectBSDF(_S921, _S908);
            (*throughputs_0)[int(2)] = _S922;
        }
    }
    if(_S899)
    {
        _S911 = (_S908.p_sheen_velvet) > 0.0f;
    }
    else
    {
        _S911 = false;
    }
    if(_S911)
    {
        float _S923 = sheenVelvetPDF(_S884, (F32_abs((_S881))), _S908);
        (*pdfs_0)[int(3)] = _S923;
        float3  _S924 = sheenVelvetBSDF(out_dir_1, _S880, ggx_n_1, _S883, material_15, _S908);
        (*throughputs_0)[int(3)] = _S924;
    }
    if(_S897)
    {
        _S897 = (_S908.p_toon) > 0.0f;
    }
    else
    {
        _S897 = false;
    }
    if(_S897)
    {
        ToonProfile _S925 = toonProfile(_S880, _S883, material_15);
        float _S926 = toonPDF(out_dir_1, _S883, _S925, _S908);
        (*pdfs_0)[int(4)] = _S926;
        float3  _S927 = toonBSDF(out_dir_1, _S883, _S925, _S908);
        (*throughputs_0)[int(4)] = _S927;
    }
    if(_S900)
    {
        _S897 = (_S908.p_coat) > 0.0f;
    }
    else
    {
        _S897 = false;
    }
    if(_S897)
    {
        float _S928 = coatPDF(_S880, _S907, _S889, _S908);
        (*pdfs_0)[int(5)] = _S928;
        float3  _S929 = coatBSDF(_S908);
        (*throughputs_0)[int(5)] = _S929;
    }
    return;
}

__device__ uint droppedLobes(uint mask_0, BSDFMaterial material_16)
{
    uint _S930 = mask_0 & 4294967293U;
    bool _S931 = (material_16.ior) == 1.0f;
    uint _S932 = _slang_select(_S931, _S930,mask_0);
    return _S932;
}

static __device__ __noinline__ float3  skyColor_0(float3  dir_7, FixedArray<float3 , 6>  * terms_0, FixedArray<float, 6>  * pdfs_1, uint depth_1)
{
    float3  _S933 = make_float3 (0.0f);
    bool shaded_0 = false;
    float3  world_1 = _S933;
    uint i_13 = 0U;
    float3  color_1 = _S933;
    for(;;)
    {
        if(i_13 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S934 = ((*pdfs_1)[i_13]) > 0.0f;
        if(_S934)
        {
            bool _S935 = (fcptWorldReadsPath());
            bool _S936;
            if(_S935)
            {
                _S936 = true;
            }
            else
            {
                _S936 = !shaded_0;
            }
            bool shaded_1;
            float3  world_2;
            if(_S936)
            {
                bool _S937 = i_13 == 5U;
                uint _S938 = _slang_select(_S937, 5U,i_13);
                bool _S939 = i_13 == 4U;
                uint _S940 = _slang_select(_S939, 6U,_S938);
                bool _S941 = i_13 == 3U;
                uint _S942 = _slang_select(_S941, 4U,_S940);
                float3  _S943 = (fcptEnvMapSample((dir_7), (depth_1), (_S942)));
                world_2 = _S943;
                shaded_1 = true;
            }
            else
            {
                world_2 = world_1;
                shaded_1 = shaded_0;
            }
            float3  color_2 = color_1 + (*terms_0)[i_13] * world_2;
            shaded_0 = shaded_1;
            world_1 = world_2;
            color_1 = color_2;
        }
        uint i_14 = i_13 + 1U;
        i_13 = i_14;
    }
    return color_1;
}

static __device__ __noinline__ float3  closuresSky_0(float3  in_dir_5, float3  dir_8, float3  smooth_n_2, float3  geometry_n_1, uint offset_1, uint count_2, float wavelength_3, float blur_1, uint mask_1, float eta_i_5, float eta_o_4, bool is_inside_2, uint random_state_6, float pdf_1, uint depth_2)
{
    float3  _S944;
    uint i_15;
    float density_0;
    FixedArray<float3 , 6>  terms_1;
    FixedArray<float, 6>  pdfs_2;
    bool _S945 = wrongSide_0(is_inside_2, false, dir_8, geometry_n_1);
    for(;;)
    {
        float3  _S946 = make_float3 (0.0f);
        _S944 = _S946;
        FixedArray<float3 , 6>  _S947 = { { _S946, _S946, _S946, _S946, _S946, _S946 } };
        terms_1[int(0)] = _S946;
        terms_1[int(1)] = _S946;
        terms_1[int(2)] = _S946;
        terms_1[int(3)] = _S946;
        terms_1[int(4)] = _S946;
        terms_1[int(5)] = _S946;
        FixedArray<float, 6>  _S948 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S949 = (fkClosureWeight((offset_1), (k_3)));
            float total_1 = total_0 + _S949;
            uint k_4 = k_3 + 1U;
            k_3 = k_4;
            total_0 = total_1;
        }
        bool _S950 = !(total_0 > 0.0f);
        if(_S950)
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
            BSDFMaterial _S951 = (fkClosureMaterial((offset_1), (k_3)));
            BSDFMaterial _S952 = pathMaterial(_S951, wavelength_3);
            BSDFMaterial _S953 = blurred(_S952, blur_1);
            Facets _S954 = drawFacets(in_dir_5, smooth_n_2, _S953, random_state_6);
            FixedArray<float3 , 6>  throughputs_1;
            FixedArray<float, 6>  lp_0;
            BSDF(in_dir_5, dir_8, smooth_n_2, _S953, eta_i_5, eta_o_4, _S945, _S954, &throughputs_1, &lp_0);
            float _S955 = (fkClosureWeight((offset_1), (k_3)));
            uint _S956 = droppedLobes(mask_1, _S953);
            i_15 = 0U;
            density_0 = density_1;
            for(;;)
            {
                if(i_15 < 6U)
                {
                }
                else
                {
                    break;
                }
                bool _S957 = (lp_0[i_15]) > 0.0f;
                if(_S957)
                {
                    float3  _S958 = make_float3 (_S955) * throughputs_1[i_15] * make_float3 (lp_0[i_15]);
                    bool _S959 = ((_S956 >> i_15) & 1U) == 1U;
                    float3  _S960 = _slang_select(_S959, _S946,_S958);
                    float3  _S961 = terms_1[i_15] + _S960;
                    terms_1[i_15] = _S961;
                    float _S962 = _S955 / total_0 * lp_0[i_15];
                    float _S963 = pdfs_2[i_15] + _S962;
                    pdfs_2[i_15] = _S963;
                    float density_2 = density_0 + _S962;
                    density_0 = density_2;
                }
                else
                {
                }
                uint i_16 = i_15 + 1U;
                i_15 = i_16;
            }
            uint k_5 = k_3 + 1U;
            k_3 = k_5;
            density_1 = density_0;
        }
        density_0 = density_1;
        break;
    }
    i_15 = 0U;
    float3  f_1 = _S944;
    for(;;)
    {
        if(i_15 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S964 = (pdfs_2[i_15]) > 0.0f;
        if(_S964)
        {
            float3  _S965 = terms_1[i_15] / make_float3 (density_0 + pdf_1);
            terms_1[i_15] = _S965;
            float3  f_2 = f_1 + terms_1[i_15];
            f_1 = f_2;
        }
        uint i_17 = i_15 + 1U;
        i_15 = i_17;
    }
    bool _S966 = (fcptWorldReadsPath());
    bool _S967;
    if(_S966)
    {
        _S967 = !all_0(f_1 == _S944);
    }
    else
    {
        _S967 = false;
    }
    if(_S967)
    {
        FixedArray<float3 , 6>  _S968 = terms_1;
        FixedArray<float, 6>  _S969 = pdfs_2;
        float3  _S970 = skyColor_0(dir_8, &_S968, &_S969, depth_2);
        return _S970;
    }
    return f_1;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_6, float3  dir_9, FKSurface * surface_1, BSDFMaterial * material_17, float2  eta_1, bool is_inside_3, Facets * facets_1, float pdf_2, uint mask_2, FixedArray<float3 , 6>  * terms_2, FixedArray<float, 6>  * pdfs_3)
{
    bool _S971 = wrongSide_0(is_inside_3, false, dir_9, surface_1->geometry_n);
    BSDF(in_dir_6, dir_9, surface_1->smooth_n, *material_17, eta_1.x, eta_1.y, _S971, *facets_1, terms_2, pdfs_3);
    float3  _S972 = make_float3 (0.0f);
    uint _S973 = droppedLobes(mask_2, *material_17);
    uint i_18 = 0U;
    float3  f_3 = _S972;
    for(;;)
    {
        if(i_18 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S974 = ((*pdfs_3)[i_18]) > 0.0f;
        if(_S974)
        {
            float3  _S975 = (*terms_2)[i_18] * make_float3 ((*pdfs_3)[i_18]) / make_float3 ((*pdfs_3)[i_18] + pdf_2);
            bool _S976 = ((_S973 >> i_18) & 1U) == 1U;
            float3  _S977 = _slang_select(_S976, _S972,_S975);
            (*terms_2)[i_18] = _S977;
            float3  f_4 = f_3 + (*terms_2)[i_18];
            f_3 = f_4;
        }
        uint i_19 = i_18 + 1U;
        i_18 = i_19;
    }
    return f_3;
}

static __device__ __forceinline__ SkySample sampleSky_0(FKRay * ray_0, FKSurface * surface_2, float wavelength_4, float blur_2, uint mask_3, float2  eta_2, bool is_inside_4, uint init_random_state_0, Facets * facets_2, ShadowContext * context_2)
{
    uint2  _S978 = (fcptEnvironmentCdfSize());
    uint2  _S979 = make_uint2 (1U, 0U);
    uint2  _S980 = _S978 - _S979;
    float2  _S981 = drawPair(init_random_state_0, 6U);
    float2  _S982 = drawPair(init_random_state_0, 7U);
    uint _S983 = _S980.x;
    uint _S984 = searchCDF_0(make_uint2 (_S983, 0U), make_uint2 (0U, 1U), _S980.y, _S981.x);
    uint _S985 = searchCDF_0(make_uint2 (0U, _S984), _S979, _S983, _S981.y);
    float2  _S986 = make_float2 ((float)_S980.x, (float)_S980.y);
    float2  _S987 = (make_float2 (float(_S985), float(_S984)) + _S982) / _S986 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S988 = _S987.y;
    float _S989 = (F32_sin((_S988)));
    float _S990 = _S987.x;
    float3  _S991 = skyFrame_0(make_float3 (_S989 * (F32_cos((_S990))), (F32_cos((_S988))), _S989 * (F32_sin((_S990)))));
    float _S992 = environmentPdf_0(_S991);
    bool _S993 = !(_S992 > 0.0f);
    if(_S993)
    {
        float3  _S994 = make_float3 (0.0f);
        return SkySample_x24init_0(_S991, _S994, _S994, init_random_state_0);
    }
    uint _S995 = surface_2->closure_count;
    bool _S996 = (surface_2->closure_count) >= 2U;
    float3  seen_1;
    if(_S996)
    {
        float3  _S997 = closuresSky_0(ray_0->unit_direction, _S991, surface_2->smooth_n, surface_2->geometry_n, surface_2->closure_offset, _S995, wavelength_4, blur_2, mask_3, eta_2.x, eta_2.y, is_inside_4, surface_2->random_state, _S992, context_2->depth + 1U);
        seen_1 = _S997;
    }
    else
    {
        BSDFMaterial _S998 = pathMaterial(surface_2->material, wavelength_4);
        BSDFMaterial _S999 = _S998;
        FixedArray<float3 , 6>  terms_3;
        FixedArray<float, 6>  pdfs_4;
        float3  _S1000 = skyLobes_0(ray_0->unit_direction, _S991, surface_2, &_S999, eta_2, is_inside_4, facets_2, _S992, mask_3, &terms_3, &pdfs_4);
        bool _S1001 = (fcptWorldReadsPath());
        bool _S1002;
        if(_S1001)
        {
            _S1002 = !all_0(_S1000 == make_float3 (0.0f));
        }
        else
        {
            _S1002 = false;
        }
        if(_S1002)
        {
            uint _S1003 = context_2->depth + 1U;
            FixedArray<float3 , 6>  _S1004 = terms_3;
            FixedArray<float, 6>  _S1005 = pdfs_4;
            float3  _S1006 = skyColor_0(_S991, &_S1004, &_S1005, _S1003);
            seen_1 = _S1006;
        }
        else
        {
            seen_1 = _S1000;
        }
    }
    float3  _S1007 = make_float3 (0.0f);
    bool _S1008 = all_0(seen_1 == _S1007);
    if(_S1008)
    {
        return SkySample_x24init_0(_S991, _S1007, _S1007, init_random_state_0);
    }
    float3  _S1009 = skyRadiance_0(ray_0->origin, surface_2, is_inside_4, _S991, context_2, init_random_state_0);
    return SkySample_x24init_0(_S991, _S1009, seen_1 * _S1009, init_random_state_0);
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
    SampleBSDF _S1010 = (fcptConnectHair((surface_3->hair), ((&surface_3->material)->albedo), ((&surface_3->material)->specular_tint), (in_dir_7), (light_1->dir)));
    float3  _S1011 = _S1010.throughput * make_float3 (_S1010.pdf);
    float _S1012 = light_1->density;
    float _S1013 = 1.0f + _S1010.pdf * _S1010.pdf / (light_1->density * light_1->density);
    bool _S1014;
    if(competing_0)
    {
        _S1014 = _S1012 > 0.0f;
    }
    else
    {
        _S1014 = false;
    }
    float _S1015 = _slang_select(_S1014, _S1013,1.0f);
    return _S1011 / make_float3 (_S1015) * light_1->radiance;
}

static __device__ float sobolDraw_0(uint address_3, uint variable_3)
{
    uint2  _S1016 = sobolSeed_0(address_3, variable_3);
    uint _S1017 = _S1016.x;
    uint _S1018 = owen_0(address_3 >> 23U, _S1017);
    float _S1019 = sobolValue_0(_S1017, _S1018 & 511U, _S1016.y);
    return _S1019;
}

__device__ __noinline__ Random draw(uint address_4, uint variable_4)
{
    bool _S1020 = (address_4 & 4194304U) != 0U;
    if(_S1020)
    {
        float _S1021 = sobolDraw_0(address_4, variable_4);
        return Random_x24init_0(address_4, _S1021);
    }
    uint _S1022 = noiseTexel_0(address_4, variable_4);
    bool _S1023 = (variable_4 & 2147483648U) != 0U;
    bool _S1024 = _S1022 == 4294967295U;
    if(_S1024)
    {
        uint _S1025 = stream(address_4, variable_4 & 2147483647U);
        Random _S1026 = pcg(_S1025);
        if(_S1023)
        {
            Random _S1027 = pcg(_S1026.state);
            return Random_x24init_0(address_4, _S1027.value);
        }
        return Random_x24init_0(address_4, _S1026.value);
    }
    uint _S1028 = _slang_select(_S1023, 16U,0U);
    float _S1029 = noiseValue_0(_S1022 >> _S1028);
    return Random_x24init_0(address_4, _S1029);
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_10, float3  radiance_1, float density_3, uint random_state_7)
{
    TreeSample _S1030;
    (&_S1030)->dir = dir_10;
    (&_S1030)->radiance = radiance_1;
    (&_S1030)->density = density_3;
    (&_S1030)->random_state = random_state_7;
    return _S1030;
}

__device__ uint pickChild(LightNode first_2, LightNode second_1, float3  p_12, float3  normal_4, float * pick_0, float * probability_3)
{
    float _S1031 = importance(first_2, p_12, normal_4);
    float _S1032 = importance(second_1, p_12, normal_4);
    float2  _S1033 = make_float2 (_S1031, _S1032);
    bool _S1034 = _S1031 == 0.0f;
    bool _S1035;
    if(_S1034)
    {
        _S1035 = _S1032 == 0.0f;
    }
    else
    {
        _S1035 = false;
    }
    if(_S1035)
    {
        return 2U;
    }
    float _S1036 = _S1031 + _S1032;
    bool _S1037 = _S1032 > 0.0f;
    if(_S1037)
    {
        _S1035 = (*pick_0 * _S1036) >= _S1031;
    }
    else
    {
        _S1035 = false;
    }
    uint _S1038 = uint(_S1035);
    float _S1039 = (F32_min(((*pick_0 * _S1036 - float(_S1038) * _S1031) / _slang_vector_get_element(_S1033, _S1038)), (0.99999994039535522f)));
    *pick_0 = _S1039;
    float _S1040 = *probability_3 * (_slang_vector_get_element(_S1033, _S1038) / _S1036);
    *probability_3 = _S1040;
    return _S1038;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_13, float u1_0, float u2_0)
{
    float3  _S1041 = center_1 - p_13;
    float _S1042 = radius_1 * radius_1 / dot_0(_S1041, _S1041);
    float _S1043 = u1_0 * _S1042 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S1042), (0.0f)))))));
    float _S1044 = 2.0f * u1_0;
    bool _S1045 = _S1042 >= 1.0f;
    float _S1046 = _slang_select(_S1045, _S1044,_S1043);
    float _S1047 = (F32_sqrt(((F32_max((_S1046 * (2.0f - _S1046)), (0.0f))))));
    float _S1048 = 6.28318548202514648f * u2_0;
    float3  _S1049 = make_float3 (_S1047 * (F32_cos((_S1048))), 1.0f - _S1046, _S1047 * (F32_sin((_S1048))));
    float3  _S1050 = ((((_S1041)) * make_float3(rnorm3df(((_S1041)).x, ((_S1041)).y, ((_S1041)).z))));
    float3  _S1051 = tangentToWorld(_S1049, _S1050);
    return _S1051;
}

__device__ float3  pointLightRadiance(float3  color_3, float intensity_0, float radius_2)
{
    return color_3 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S1052 = center_2 - ray_1->origin;
    float3  _S1053 = ray_1->unit_direction;
    float _S1054 = dot_0(_S1052, ray_1->unit_direction);
    float3  _S1055 = _S1052 - make_float3 (_S1054) * _S1053;
    float _S1056 = dot_0(_S1055, _S1055);
    float _S1057 = radius_3 * radius_3;
    bool _S1058 = _S1056 > _S1057;
    if(_S1058)
    {
        return 4.294967296e+09f;
    }
    float _S1059 = (F32_sqrt((_S1057 - _S1056)));
    float _S1060 = _S1054 - _S1059;
    float _S1061 = _S1054 + _S1059;
    bool _S1062 = _S1060 > 0.0000152587890625f;
    bool _S1063;
    if(_S1062)
    {
        _S1063 = _S1060 < max_len_0;
    }
    else
    {
        _S1063 = false;
    }
    if(_S1063)
    {
        return _S1060;
    }
    bool _S1064 = _S1061 > 0.0000152587890625f;
    if(_S1064)
    {
        _S1063 = _S1061 < max_len_0;
    }
    else
    {
        _S1063 = false;
    }
    if(_S1063)
    {
        return _S1061;
    }
    return 4.294967296e+09f;
}

static __device__ float3  mul_0(float3  left_2, Matrix<float, 3, 3>  right_1)
{
    float3  result_9;
    int j_4 = int(0);
    for(;;)
    {
        if(j_4 < int(3))
        {
        }
        else
        {
            break;
        }
        int i_20 = int(0);
        float sum_0 = 0.0f;
        for(;;)
        {
            if(i_20 < int(3))
            {
            }
            else
            {
                break;
            }
            float sum_1 = sum_0 + _slang_vector_get_element(left_2, i_20) * _slang_vector_get_element(right_1.rows[i_20], j_4);
            i_20 = i_20 + int(1);
            sum_0 = sum_1;
        }
        *_slang_vector_get_element_ptr(&result_9, j_4) = sum_0;
        j_4 = j_4 + int(1);
    }
    return result_9;
}

static __device__ float3  emitted_0(float3  emissive_0, float3  dir_11, float3  n_11)
{
    float _S1065 = sign_0(dot_0(- dir_11, n_11));
    float3  _S1066 = emissive_0 * make_float3 ((F32_max((_S1065), (0.0f))));
    bool _S1067 = ((true));
    float3  _S1068 = _slang_select(_S1067, emissive_0,_S1066);
    return _S1068;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_3, float3  geometry_n_2, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S1069 = draw(init_random_state_1, 4U);
    float3  _S1070 = make_float3 (0.0f);
    TreeSample _S1071 = TreeSample_x24init_0(_S1070, _S1070, 0.0f, init_random_state_1);
    TreeSample sample_0 = _S1071;
    float3  _S1072 = _slang_select(sided_0, _S1070,smooth_n_3);
    float3  _S1073 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_3;
    float pick_1 = _S1069.value;
    float probability_4 = 1.0f;
    bool _S1074 = distributed_0();
    uint n_12;
    bool _S1075;
    if(_S1074)
    {
        uint _S1076 = distributionSearch_0(pick_1);
        uint _S1077 = (fcptDistributionSlot((_S1076)));
        uint _S1078 = trailLeaf_0(_S1077);
        float _S1079 = (fcptDistributionShare((_S1077)));
        probability_4 = _S1079;
        n_12 = _S1078;
    }
    else
    {
        n_12 = 0U;
        for(;;)
        {
            uint4  _S1080 = (fcptLightNode((n_12)));
            if((_S1080.x) == 0U)
            {
            }
            else
            {
                break;
            }
            uint _S1081 = (fcptLightSecond((n_12)));
            uint _S1082 = n_12 + 1U;
            LightNode _S1083 = (fcptLightBounds((_S1082)));
            LightNode _S1084 = (fcptLightBounds((_S1081)));
            uint _S1085 = pickChild(_S1083, _S1084, origin_4, _S1072, &pick_1, &probability_4);
            bool _S1086 = _S1085 > 1U;
            if(_S1086)
            {
                return sample_0;
            }
            bool _S1087 = _S1085 == 1U;
            uint _S1088 = _slang_select(_S1087, _S1081,_S1082);
            n_12 = _S1088;
        }
        bool _S1089 = n_12 == 0U;
        if(_S1089)
        {
            LightNode _S1090 = (fcptLightBounds((0U)));
            float _S1091 = importance(_S1090, origin_4, _S1072);
            _S1075 = !(_S1091 > 0.0f);
        }
        else
        {
            _S1075 = false;
        }
        if(_S1075)
        {
            return sample_0;
        }
    }
    uint4  _S1092 = (fcptLightNode((n_12)));
    bool _S1093 = (fcptLampsUsed());
    if(_S1093)
    {
        _S1075 = (_S1092.x) == 2U;
    }
    else
    {
        _S1075 = false;
    }
    uint _S1094 = _S1092.w;
    bool _S1095 = (fcptLampsUsed());
    uint _S1096 = _slang_select(_S1095, _S1094,0U);
    float2  _S1097 = make_float2 (0.0f);
    FKHit _S1098 = Hit_x24init_0(_S1097, 4294967295U, 0U, 0U, 0.0f);
    bool _S1099;
    if(_S1075)
    {
        _S1099 = _S1096 == 0U;
    }
    else
    {
        _S1099 = false;
    }
    float3  start_2;
    float3  lift_n_0;
    float3  shadow_1;
    float3  emitter_point_0;
    FKHit emitter_0;
    if(_S1099)
    {
        uint _S1100 = _S1092.y;
        FKLight _S1101 = (fcptLight((_S1100)));
        if(sided_0)
        {
            float _S1102 = sign_0(dot_0(geometry_n_2, _S1101.position - origin_4));
            float3  lift_n_1 = smooth_n_3 * make_float3 (_S1102);
            float3  _S1103 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            start_2 = _S1103;
            lift_n_0 = lift_n_1;
        }
        else
        {
            start_2 = _S1073;
            lift_n_0 = smooth_n_3;
        }
        bool _S1104 = (_S1101.variance) == 0.0f;
        if(_S1104)
        {
            float3  _S1105 = _S1101.position - start_2;
            float3  _S1106 = ((((_S1105)) * make_float3(rnorm3df(((_S1105)).x, ((_S1105)).y, ((_S1105)).z))));
            (&sample_0)->dir = _S1106;
            float3  _S1107 = _S1101.color * make_float3 (_S1101.intensity) / make_float3 (dot_0(_S1105, _S1105) * probability_4);
            (&sample_0)->radiance = _S1107;
            shadow_1 = _S1105;
            emitter_0 = _S1098;
            emitter_point_0 = _S1070;
        }
        else
        {
            float2  _S1108 = drawPair(init_random_state_1, 5U);
            float3  _S1109 = sampleSphere(_S1101.position, _S1101.variance, start_2, _S1108.x, _S1108.y);
            (&sample_0)->dir = _S1109;
            float _S1110 = sphereDensity(_S1101.position, _S1101.variance, start_2);
            float _S1111 = probability_4 * _S1110;
            (&sample_0)->density = _S1111;
            float3  _S1112 = pointLightRadiance(_S1101.color, _S1101.intensity, _S1101.variance);
            float3  _S1113 = _S1112 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S1113;
            FKRay _S1114 = Ray_x24init_0(start_2, (&sample_0)->dir);
            float _S1115 = raySphere_0(_S1101.position, _S1101.variance, &_S1114, 4.294967296e+09f);
            float3  shadow_2 = (&sample_0)->dir * make_float3 (_S1115);
            FKHit _S1116 = Hit_x24init_0(_S1097, _S1100, 0U, 1U, 0.0f);
            float3  _S1117 = start_2 + shadow_2;
            shadow_1 = shadow_2;
            emitter_0 = _S1116;
            emitter_point_0 = _S1117;
        }
    }
    else
    {
        bool _S1118 = !_S1075;
        uint triangle_index_3;
        if(_S1118)
        {
            uint _S1119 = (fcptTriangleOffset((_S1092.y)));
            uint _S1120 = _S1119 + _S1092.z;
            triangle_index_3 = _S1120;
        }
        else
        {
            triangle_index_3 = 4294967295U;
        }
        bool _S1121 = _S1096 == 3U;
        if(_S1121)
        {
            _S1099 = sided_0;
        }
        else
        {
            _S1099 = false;
        }
        if(_S1099)
        {
            FKLight _S1122 = (fcptLight((_S1092.y)));
            float _S1123 = sign_0(dot_0(geometry_n_2, _S1122.position - origin_4));
            float3  lift_n_2 = smooth_n_3 * make_float3 (_S1123);
            float3  _S1124 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            start_2 = _S1124;
            lift_n_0 = lift_n_2;
        }
        else
        {
            start_2 = _S1073;
            lift_n_0 = smooth_n_3;
        }
        Matrix<float, 3, 3>  _S1125 = lightShape_0(_S1092, triangle_index_3, _S1096, start_2);
        float2  _S1126 = drawPair(init_random_state_1, 5U);
        float _S1127 = (F32_sqrt((_S1126.x)));
        float _S1128 = _S1126.y;
        float2  _S1129 = make_float2 (_S1127 * (1.0f - _S1128), _S1127 * _S1128);
        bool _S1130 = _S1096 == 1U;
        float2  uv_1;
        if(_S1130)
        {
            float2  _S1131 = make_float2 (2.0f) * _S1126 - make_float2 (1.0f);
            uv_1 = _S1131;
        }
        else
        {
            bool _S1132 = _S1096 >= 2U;
            if(_S1132)
            {
                float _S1133 = 6.28318548202514648f * _S1128;
                float2  _S1134 = make_float2 (_S1127) * make_float2 ((F32_cos((_S1133))), (F32_sin((_S1133))));
                uv_1 = _S1134;
            }
            else
            {
                uv_1 = _S1129;
            }
        }
        float _S1135 = 1.0f - uv_1.x - uv_1.y;
        float _S1136 = 1.0f - _S1127;
        bool _S1137 = _S1096 == 0U;
        float _S1138 = _slang_select(_S1137, _S1136,_S1135);
        float3  _S1139 = mul_0(make_float3 (_S1138, uv_1.x, uv_1.y), _S1125);
        bool _S1140 = !sided_0;
        if(_S1140)
        {
            _S1099 = true;
        }
        else
        {
            _S1099 = geometry_offset_1 == 0.0f;
        }
        if(_S1099)
        {
            _S1099 = true;
        }
        else
        {
            bool _S1141 = oneSide_0(origin_4, smooth_n_3, _S1125, _S1075);
            _S1099 = _S1141;
        }
        bool _S1142;
        if(_S1075)
        {
            _S1142 = _S1130;
        }
        else
        {
            _S1142 = false;
        }
        if(_S1142)
        {
            _S1142 = _S1099;
        }
        else
        {
            _S1142 = false;
        }
        bool _S1143;
        if(sided_0)
        {
            _S1143 = _S1099;
        }
        else
        {
            _S1143 = false;
        }
        if(_S1143)
        {
            if(_S1142)
            {
                _S1143 = true;
            }
            else
            {
                if(_S1118)
                {
                    _S1143 = _S1137;
                }
                else
                {
                    _S1143 = false;
                }
            }
        }
        else
        {
            _S1143 = false;
        }
        if(_S1143)
        {
            float3  _S1144 = (_S1125.rows[int(0)] + _S1125.rows[int(1)] + _S1125.rows[int(2)]) / make_float3 (3.0f);
            float3  _S1145 = _slang_select(_S1118, _S1144,_S1125.rows[int(0)]);
            float _S1146 = sign_0(dot_0(geometry_n_2, _S1145 - origin_4));
            float3  lift_n_3 = smooth_n_3 * make_float3 (_S1146);
            float3  _S1147 = origin_4 + make_float3 (geometry_offset_1) * lift_n_3;
            start_2 = _S1147;
            lift_n_0 = lift_n_3;
        }
        if(_S1118)
        {
            _S1143 = _S1137;
        }
        else
        {
            _S1143 = false;
        }
        if(_S1143)
        {
        }
        else
        {
            _S1099 = false;
        }
        if(_S1099)
        {
            bool _S1148 = triangleSpherical_0(start_2, _S1125);
            _S1099 = _S1148;
        }
        else
        {
            _S1099 = false;
        }
        float4  _S1149 = make_float4 (0.0f);
        float4  angle_0 = _S1149;
        if(_S1142)
        {
            float3  _S1150 = _S1125.rows[int(1)] - _S1125.rows[int(0)];
            float3  _S1151 = _S1125.rows[int(2)] - _S1125.rows[int(0)];
            float4  _S1152 = rectSolidAngle_0(start_2, _S1125.rows[int(0)], _S1150, _S1151, _S1126, true);
            angle_0 = _S1152;
            float4  _S1153 = angle_0;
            float3  point_1 = float3 {_S1153.x, _S1153.y, _S1153.z};
            float3  _S1154 = point_1 - _S1125.rows[int(0)];
            float2  _S1155 = make_float2 (dot_0(_S1154, _S1150) / dot_0(_S1150, _S1150), dot_0(_S1154, _S1151) / dot_0(_S1151, _S1151));
            shadow_1 = point_1;
            uv_1 = _S1155;
        }
        else
        {
            if(_S1099)
            {
                float4  _S1156 = sphericalTriangle_0(start_2, _S1125, _S1126);
                float3  _S1157 = _S1125.rows[int(1)] - _S1125.rows[int(0)];
                float3  _S1158 = _S1125.rows[int(2)] - _S1125.rows[int(0)];
                float3  _S1159 = cross_0(_S1157, _S1158);
                float3  _S1160 = float3 {_S1156.x, _S1156.y, _S1156.z};
                float _S1161 = dot_0(_S1159, _S1125.rows[int(0)] - start_2);
                float _S1162 = dot_0(_S1159, _S1160);
                float3  point_2 = start_2 + _S1160 * make_float3 (_S1161 / _S1162);
                float _S1163 = _S1156.w;
                float _S1164 = 1.0f / _S1163;
                *&((&angle_0)->w) = _S1164;
                float3  _S1165 = point_2 - _S1125.rows[int(0)];
                float _S1166 = dot_0(_S1157, _S1157);
                float _S1167 = dot_0(_S1158, _S1158);
                float _S1168 = dot_0(_S1157, _S1158);
                float _S1169 = _S1166 * _S1167 - _S1168 * _S1168;
                float _S1170 = dot_0(_S1165, _S1157);
                float _S1171 = dot_0(_S1165, _S1158);
                float2  _S1172 = make_float2 (_S1167 * _S1170 - _S1168 * _S1171, _S1166 * _S1171 - _S1168 * _S1170) / make_float2 (_S1169);
                bool _S1173 = !(_S1163 > 0.0f);
                if(_S1173)
                {
                    _S1143 = true;
                }
                else
                {
                    _S1143 = !((_S1161 / _S1162) > 0.0f);
                }
                if(_S1143)
                {
                    return sample_0;
                }
                shadow_1 = point_2;
                uv_1 = _S1172;
            }
            else
            {
                shadow_1 = _S1139;
            }
        }
        float3  _S1174 = cross_0(_S1125.rows[int(1)] - _S1125.rows[int(0)], _S1125.rows[int(2)] - _S1125.rows[int(0)]);
        if(_S1075)
        {
            _S1143 = !((dot_0(_S1174, shadow_1 - origin_4)) > 0.0f);
        }
        else
        {
            _S1143 = false;
        }
        if(_S1143)
        {
            return sample_0;
        }
        if(sided_0)
        {
            float _S1175 = sign_0(dot_0(geometry_n_2, shadow_1 - origin_4));
            float3  _S1176 = smooth_n_3 * make_float3 (_S1175);
            if(_S1121)
            {
                _S1143 = true;
            }
            else
            {
                if(_S1142)
                {
                    _S1143 = true;
                }
                else
                {
                    _S1143 = _S1099;
                }
                if(_S1143)
                {
                    _S1143 = geometry_offset_1 > 0.0f;
                }
                else
                {
                    _S1143 = false;
                }
            }
            float3  _S1177 = _slang_select(_S1143, lift_n_0,_S1176);
            float3  _S1178 = origin_4 + make_float3 (geometry_offset_1) * _S1177;
            start_2 = _S1178;
            lift_n_0 = _S1177;
        }
        else
        {
            bool _S1179 = !((dot_0(smooth_n_3, shadow_1 - origin_4)) > 0.0f);
            if(_S1179)
            {
                return sample_0;
            }
        }
        FKHit _S1180 = Hit_x24init_0(uv_1, _S1092.y, triangle_index_3, uint(_S1075), 0.0f);
        float3  _S1181 = shadow_1 - start_2;
        float3  _S1182 = ((((_S1181)) * make_float3(rnorm3df(((_S1181)).x, ((_S1181)).y, ((_S1181)).z))));
        (&sample_0)->dir = _S1182;
        float _S1183 = probability_4;
        float _S1184 = _slang_select(_S1130, 8.0f,1.0f);
        bool _S1185 = _S1096 >= 2U;
        float _S1186 = _slang_select(_S1185, 6.28318548202514648f,_S1184);
        float _S1187 = solidAngle(_S1183, _S1174 * make_float3 (_S1186), _S1181);
        float _S1188 = probability_4 * angle_0.w;
        if(_S1142)
        {
            _S1075 = true;
        }
        else
        {
            _S1075 = _S1099;
        }
        float _S1189 = _slang_select(_S1075, _S1188,_S1187);
        (&sample_0)->density = _S1189;
        float3  _S1190 = shadow_1;
        shadow_1 = _S1181;
        emitter_0 = _S1180;
        emitter_point_0 = _S1190;
    }
    FKHit _S1191 = emitter_0;
    float3  _S1192 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, init_random_state_1, &_S1191);
    bool _S1193 = (emitter_0.instance_index) != 4294967295U;
    if(_S1193)
    {
        bool _S1194 = (fcptShadowFirst());
        bool _S1195 = !_S1194;
        if(_S1195)
        {
            _S1075 = true;
        }
        else
        {
            _S1075 = !all_0(_S1192 == _S1070);
        }
    }
    else
    {
        _S1075 = false;
    }
    if(_S1075)
    {
        FKSurface _S1196 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (init_random_state_1), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S1196.random_state;
        float3  _S1197 = emitted_0(_S1196.material.emissive, (&sample_0)->dir, _S1196.smooth_n);
        float3  _S1198 = _slang_select(_S1196.skip, _S1070,_S1197);
        float3  _S1199 = _S1198 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S1199;
    }
    if(_S1193)
    {
        bool _S1200 = (fcptLightShadowless((emitter_0)));
        _S1075 = _S1200;
    }
    else
    {
        _S1075 = false;
    }
    if(_S1075)
    {
        (&sample_0)->density = 0.0f;
    }
    float3  _S1201 = (&sample_0)->radiance * _S1192;
    bool _S1202 = all_0(_S1192 == _S1070);
    float3  _S1203 = _slang_select(_S1202, _S1070,_S1201);
    (&sample_0)->radiance = _S1203;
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
    float _S1204 = 1.0f / (1.0f + b_2 / a_7 * (b_2 / a_7));
    bool _S1205 = b_2 > 0.0f;
    float _S1206 = _slang_select(_S1205, _S1204,1.0f);
    return _S1206;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_0, float3  light_point_1)
{
    bool _S1207 = vertex_0->none;
    if(_S1207)
    {
        return 1.0f;
    }
    bool _S1208 = (fcptLightShadowless((*hit_0)));
    if(_S1208)
    {
        return 0.0f;
    }
    uint _S1209 = (fcptLightSlot((*hit_0)));
    float _S1210 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S1209, light_point_1);
    float _S1211 = powerHeuristic(vertex_0->pdf, _S1210);
    return _S1211;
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
    Domain _S1212;
    (&_S1212)->x0 = x0_0;
    (&_S1212)->x1 = x1_0;
    (&_S1212)->hit = *hit_1;
    (&_S1212)->width = width_0;
    (&_S1212)->spread = spread_0;
    (&_S1212)->raster = raster_0;
    return _S1212;
}

static __device__ bool nextPath_0(Selection * sel_0, float scale_3, float3  seen_2, Reservoir * r_4, Domain * path_1)
{
    Reservoir _S1213 = (Reservoir{});
    *r_4 = _S1213;
    float3  _S1214 = make_float3 (0.0f);
    float2  _S1215 = make_float2 (0.0f);
    FKHit _S1216 = Hit_x24init_0(_S1215, 0U, 0U, 0U, 0.0f);
    Domain _S1217 = Domain_x24init_0(_S1214, _S1214, &_S1216, 0.0f, 0.0f, _S1215);
    *path_1 = _S1217;
    float3  color_4 = seen_2;
    float w_14 = 1.0f;
    for(;;)
    {
        uint _S1218 = (fcptSamples());
        float3  _S1219 = color_4 + sel_0->glow / make_float3 (float(_S1218));
        color_4 = _S1219;
        fcptStorePathColor((sel_0->random_state), (make_float4 ((color_4 + sel_0->color).x, (color_4 + sel_0->color).y, (color_4 + sel_0->color).z, w_14)));
        sel_0->color = _S1214;
        sel_0->glow = _S1214;
        color_4 = _S1214;
        uint _S1220 = (fcptTakeItem());
        sel_0->random_state = _S1220;
        bool _S1221 = (sel_0->random_state) == 4294967295U;
        if(_S1221)
        {
            return false;
        }
        uint2  _S1222 = (fcptRenderSize());
        uint _S1223 = _S1222.x;
        uint _S1224 = _S1223 * _S1222.y;
        uint _S1225 = sel_0->random_state % _S1224;
        uint _S1226 = _S1225 % _S1223;
        int _S1227 = int(_S1226);
        uint _S1228 = _S1225 / _S1223;
        int2  _S1229 = make_int2 (_S1227, int(_S1228));
        Domain dom_2 = _S1217;
        bool _S1230 = (fcptCurrentDomain((_S1229), (&dom_2)));
        float _S1231 = _slang_select(_S1230, 1.0f,0.0f);
        uint _S1232 = (fcptFrame());
        uint _S1233 = sel_0->random_state / _S1224;
        uint _S1234 = _S1232 + _S1233;
        bool _S1235 = _S1231 > 0.0f;
        bool _S1236;
        if(_S1235)
        {
            Domain _S1237 = dom_2;
            bool _S1238 = beginPath_0(_S1229, _S1225, _S1234, &_S1237, scale_3, r_4, path_1, &color_4);
            _S1236 = _S1238;
        }
        else
        {
            _S1236 = false;
        }
        if(_S1236)
        {
            return true;
        }
        w_14 = _S1231;
    }
}

static __device__ bool regenerating_0(bool sums_0)
{
    bool _S1239;
    if(sums_0)
    {
        bool _S1240 = (fcptRegenerates());
        _S1239 = _S1240;
    }
    else
    {
        _S1239 = false;
    }
    if(_S1239)
    {
        uint _S1241 = (fcptSamples());
        _S1239 = _S1241 == 1U;
    }
    else
    {
        _S1239 = false;
    }
    return _S1239;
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
    Shift _S1242;
    (&_S1242)->f = f_5;
    (&_S1242)->jac = jac_0;
    return _S1242;
}

__device__ float3  pathColor(float3  f_6, float3  weight_0, float wavelength_5)
{
    bool _S1243 = wavelength_5 > 0.0f;
    if(_S1243)
    {
        float _S1244 = upsample(f_6, wavelength_5);
        return weight_0 * make_float3 (_S1244);
    }
    return f_6;
}

static __device__ uint extractBits_0(uint e_2, uint offset_2, uint count_3)
{
    return (e_2 >> offset_2) & ((1U << count_3) - 1U);
}

__device__ float3  safeDivide(float3  a_8, float3  b_3)
{
    float3  _S1245 = a_8 / b_3;
    float3  _S1246 = make_float3 (0.0f);
    bool3  _S1247 = b_3 == _S1246;
    float3  _S1248 = _slang_select(_S1247, _S1246,_S1245);
    return _S1248;
}

__device__ uint suffixBounces(uint counts_0, uint before_0, bool escaped_0, bool blurs_0)
{
    uint _S1249 = (counts_0 & 545392672U) >> 5U;
    uint _S1250 = _slang_select(escaped_0, _S1249,0U);
    uint _S1251 = (counts_0 & 3749574623U) - _S1250 - before_0;
    uint _S1252 = extractBits_0(before_0, 24U, 5U);
    uint _S1253 = insertBits_0(_S1251, _S1252, 24U, 5U);
    uint _S1254 = _slang_select(blurs_0, 1U,0U);
    uint _S1255 = insertBits_0(_S1253, _S1254, 31U, 1U);
    return _S1255;
}

__device__ Reservoir withEnd(Reservoir r_5, uint end_type_0, uint end_0, float3  f_7, uint counts_1)
{
    Reservoir candidate_0 = r_5;
    uint _S1256 = insertBits_0(r_5.path, end_0, 0U, 5U);
    uint _S1257 = insertBits_0(_S1256, end_type_0, 12U, 3U);
    (&candidate_0)->path = _S1257;
    (&candidate_0)->f = f_7;
    uint _S1258 = counts_1 & 8255455U;
    bool _S1259 = end_type_0 == 1U;
    bool _S1260;
    if(_S1259)
    {
        _S1260 = true;
    }
    else
    {
        _S1260 = end_type_0 == 2U;
    }
    if(_S1260)
    {
        _S1260 = true;
    }
    else
    {
        _S1260 = end_type_0 == 3U;
    }
    bool _S1261 = _S1258 == 0U;
    if(_S1261)
    {
        _S1260 = true;
    }
    else
    {
        if(_S1260)
        {
            _S1260 = (_S1258 & 4294700990U) == 0U;
        }
        else
        {
            _S1260 = false;
        }
        if(_S1260)
        {
            _S1260 = (_S1258 & (_S1258 - 1U)) == 0U;
        }
        else
        {
            _S1260 = false;
        }
    }
    uint _S1262 = _slang_select(_S1260, 1U,0U);
    uint _S1263 = insertBits_0(r_5.bounces, _S1262, 30U, 1U);
    (&candidate_0)->bounces = _S1263;
    return candidate_0;
}

static __device__ float3  abs_0(float3  x_20)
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
        *_slang_vector_get_element_ptr(&result_10, i_21) = (F32_abs((_slang_vector_get_element(x_20, i_21))));
        i_21 = i_21 + int(1);
    }
    return result_10;
}

__device__ float resamplingTarget(float3  f_8)
{
    float _S1264 = rgb_to_greyscale(abs_0(f_8));
    return _S1264;
}

static __device__ bool3  isfinite_0(float3  x_21)
{
    bool3  result_11;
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
        *_slang_vector_get_element_ptr(&result_11, i_22) = (F32_isfinite((_slang_vector_get_element(x_21, i_22))));
        i_22 = i_22 + int(1);
    }
    return result_11;
}

__device__ float3  clampContribution(float3  color_5, float clamp_2)
{
    float3  _S1265 = make_float3 (0.0f);
    bool3  _S1266 = isfinite_0(color_5);
    float3  _S1267 = _slang_select(_S1266, color_5,_S1265);
    float _S1268 = (F32_abs((_S1267.x))) + (F32_abs((_S1267.y))) + (F32_abs((_S1267.z)));
    float _S1269 = 3.0f * clamp_2;
    float _S1270 = _S1269 / _S1268;
    bool _S1271 = clamp_2 > 0.0f;
    bool _S1272;
    if(_S1271)
    {
        _S1272 = _S1268 > _S1269;
    }
    else
    {
        _S1272 = false;
    }
    float _S1273 = _slang_select(_S1272, _S1270,1.0f);
    return _S1267 * make_float3 (_S1273);
}

__device__ void offer(Selection * sel_1, Reservoir candidate_1, float3  weight_1)
{
    float _S1274 = resamplingTarget(weight_1);
    bool _S1275 = _S1274 > 0.0f;
    bool _S1276;
    if(_S1275)
    {
        _S1276 = _S1274 < 3.00000000549775576e+38f;
    }
    else
    {
        _S1276 = false;
    }
    bool _S1277 = !_S1276;
    if(_S1277)
    {
        return;
    }
    uint _S1278 = extractBits_0(candidate_1.bounces, 30U, 1U);
    bool _S1279 = _S1278 == 1U;
    float _S1280 = sel_1->clamps.y;
    float _S1281 = sel_1->clamps.x;
    float _S1282 = _slang_select(_S1279, _S1281,_S1280);
    float3  clamped_0 = clampContribution(weight_1, _S1282);
    bool _S1283 = sel_1->sums;
    if(_S1283)
    {
        float3  _S1284 = sel_1->color + clamped_0;
        sel_1->color = _S1284;
        return;
    }
    float _S1285 = sel_1->w_sum + _S1274;
    sel_1->w_sum = _S1285;
    float3  _S1286 = sel_1->color + clamped_0;
    sel_1->color = _S1286;
    Random _S1287 = pcg(sel_1->random_state);
    sel_1->random_state = _S1287.state;
    bool _S1288 = (_S1287.value * sel_1->w_sum) <= _S1274;
    if(_S1288)
    {
        sel_1->r = candidate_1;
    }
    return;
}

static __device__ Shift escape_0(Reservoir * r_6, bool replay_0, uint stop_0, uint rc_0, uint end_1, uint end_type_1, float scale_4, uint strata_0, Reservoir * chain_0, float3  chain_throughput_0, uint b_4, FKRay * ray_2, float3  throughput_0, float density_4, Vertex * prev_0, NEEVertex * nee_vertex_0, float sky_pdf_0, float3  spectral_weight_0, float wavelength_6, uint counts_2, bool blurs_1, Selection * sel_2)
{
    Shift _S1289 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
    bool _S1290 = !nee_vertex_0->none;
    float _S1291 = _slang_select(_S1290, sky_pdf_0,0.0f);
    float3  _S1292 = ray_2->unit_direction;
    float _S1293 = escapeWeight_0(_S1291, ray_2->unit_direction);
    uint _S1294 = prev_0->lobe;
    bool _S1295 = (fcptFlagsEscapes());
    float3  _S1296 = environment_0(_S1292, b_4, (prev_0->lobe) | _slang_select(_S1295, 8U,0U));
    float3  _S1297 = pathColor(throughput_0 * _S1296, spectral_weight_0, wavelength_6);
    if(replay_0)
    {
        bool _S1298 = b_4 == stop_0;
        bool _S1299;
        if(_S1298)
        {
            _S1299 = rc_0 == 3U;
        }
        else
        {
            _S1299 = false;
        }
        if(_S1299)
        {
            return Shift_x24init_0(_S1297 * make_float3 (_S1293) / make_float3 (r_6->jac), density_4 / r_6->jac);
        }
        bool _S1300 = rc_0 == 0U;
        if(_S1300)
        {
            _S1299 = end_type_1 == 3U;
        }
        else
        {
            _S1299 = false;
        }
        if(_S1299)
        {
            _S1299 = b_4 == end_1;
        }
        else
        {
            _S1299 = false;
        }
        if(_S1299)
        {
            _S1299 = !prev_0->rough;
        }
        else
        {
            _S1299 = false;
        }
        if(_S1299)
        {
            return Shift_x24init_0(_S1297 * make_float3 (_S1293), 1.0f);
        }
        return _S1289;
    }
    Reservoir candidate_2 = *chain_0;
    uint _S1301 = chain_0->path;
    uint _S1302 = extractBits_0(chain_0->path, 10U, 2U);
    bool _S1303 = _S1302 == 1U;
    if(_S1303)
    {
        uint _S1304 = extractBits_0(_S1301, 5U, 5U);
        bool _S1305 = _S1304 == b_4;
        float _S1306 = _slang_select(_S1305, 1.0f,_S1293);
        float3  _S1307 = safeDivide(_S1297 * make_float3 (_S1306), chain_throughput_0);
        (&candidate_2)->radiance = _S1307;
        uint _S1308 = suffixBounces(counts_2, chain_0->bounces, true, blurs_1);
        (&candidate_2)->bounces = _S1308;
    }
    else
    {
        bool _S1309 = prev_0->rough;
        if(_S1309)
        {
            uint _S1310 = insertBits_0(strata_0, b_4 + 1U, 5U, 5U);
            uint _S1311 = insertBits_0(_S1310, 3U, 10U, 2U);
            uint _S1312 = insertBits_0(_S1311, _S1294, 15U, 3U);
            bool _S1313 = prev_0->inside;
            uint _S1314 = _slang_select(_S1313, 1U,0U);
            uint _S1315 = insertBits_0(_S1312, _S1314, 22U, 1U);
            (&candidate_2)->path = _S1315;
            (&candidate_2)->jac = prev_0->pdf;
            (&candidate_2)->dir = _S1292;
        }
    }
    float3  _S1316 = _S1297 * make_float3 (_S1293);
    Reservoir _S1317 = withEnd(candidate_2, 3U, b_4, _S1316, counts_2);
    offer(sel_2, _S1317, _S1316 * make_float3 (scale_4) / make_float3 (density_4));
    return _S1289;
}

__device__ Reservoir finalize(Selection sel_3, float c_3)
{
    Reservoir r_7 = sel_3.r;
    float _S1318 = resamplingTarget((&r_7)->f);
    float _S1319 = sel_3.w_sum / _S1318;
    bool _S1320 = _S1318 > 0.0f;
    float _S1321 = _slang_select(_S1320, _S1319,0.0f);
    (&r_7)->w = _S1321;
    (&r_7)->c = c_3;
    return r_7;
}

static __device__ void restir_initial_regen_0(uint3  global_invocation_id_0)
{
    uint2  _S1322 = uint2 {global_invocation_id_0.x, global_invocation_id_0.y};
    int2  _S1323 = make_int2 ((int)_S1322.x, (int)_S1322.y);
    float3  _S1324 = make_float3 (0.0f);
    float2  _S1325 = make_float2 (0.0f);
    FKHit _S1326 = Hit_x24init_0(_S1325, 0U, 0U, 0U, 0.0f);
    Domain _S1327 = Domain_x24init_0(_S1324, _S1324, &_S1326, 0.0f, 0.0f, _S1325);
    Domain dom_3 = _S1327;
    uint _S1328 = global_invocation_id_0.x;
    uint2  _S1329 = (fcptRenderSize());
    uint _S1330 = _S1328 + _S1329.x * global_invocation_id_0.y;
    bool _S1331 = (fcptCurrentDomain((_S1323), (&dom_3)));
    bool _S1332 = !_S1331;
    if(_S1332)
    {
        Reservoir _S1333 = (Reservoir{});
        fcptStoreReservoirInitial((_S1323), (_S1333), ((&dom_3)->hit));
        fcptStorePathColor((_S1330), (make_float4 (0.0f)));
        return;
    }
    uint _S1334 = (fcptFrame());
    uint _S1335 = hash(_S1334);
    uint _S1336 = stream(_S1335, _S1330);
    Selection _S1337 = (Selection{});
    Selection initial_0 = _S1337;
    (&initial_0)->random_state = _S1330;
    (&initial_0)->sums = true;
    float _S1338 = (fcptClampDirect());
    float _S1339 = (fcptClampIndirect());
    float2  _S1340 = make_float2 (_S1338, _S1339);
    uint _S1341 = (fcptSamples());
    float2  _S1342 = _S1340 / make_float2 (float(_S1341));
    (&initial_0)->clamps = _S1342;
    uint _S1343 = stream(_S1336, 0U);
    (&(&initial_0)->r)->seed = _S1343;
    FKHit _S1344 = (&dom_3)->hit;
    uint _S1345 = (fcptSamples());
    float _S1346 = 1.0f / float(_S1345);
    float3  seen_3 = _S1324;
    uint _S1347 = (fcptFrame());
    Domain _S1348 = dom_3;
    Reservoir r_8;
    Domain path_2;
    bool _S1349 = beginPath_0(_S1323, _S1330, _S1347, &_S1348, _S1346, &r_8, &path_2, &seen_3);
    bool _S1350;
    if(_S1349)
    {
        _S1350 = ((&(&initial_0)->r)->seed) == ((&r_8)->seed);
    }
    else
    {
        _S1350 = false;
    }
    FKHit hit_2;
    if(_S1350)
    {
        FKHit _S1351 = (&path_2)->hit;
        hit_2 = _S1351;
    }
    else
    {
        hit_2 = _S1344;
    }
    if(_S1349)
    {
        _S1350 = true;
    }
    else
    {
        bool _S1352 = nextPath_0(&initial_0, _S1346, seen_3, &r_8, &path_2);
        _S1350 = _S1352;
    }
    if(_S1350)
    {
        Shift _S1353 = (fcptWalkRegen((path_2), (r_8), (_S1346), (&initial_0)));
    }
    Reservoir _S1354 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S1323), (_S1354), (hit_2));
    return;
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_3, float3  origin_5, float3  smooth_n_4, float3  start_3)
{
    NEEVertex _S1355;
    (&_S1355)->none = none_0;
    (&_S1355)->pdf = pdf_3;
    (&_S1355)->origin = origin_5;
    (&_S1355)->smooth_n = smooth_n_4;
    (&_S1355)->start = start_3;
    return _S1355;
}

static __device__ Vertex Vertex_x24init_0(bool rough_1, uint lobe_1, float pdf_4, float cos_0, bool inside_0)
{
    Vertex _S1356;
    (&_S1356)->rough = rough_1;
    (&_S1356)->lobe = lobe_1;
    (&_S1356)->pdf = pdf_4;
    (&_S1356)->cos = cos_0;
    (&_S1356)->inside = inside_0;
    return _S1356;
}

__device__ uint noiseAddress(uint origin_6, uint bounce_0)
{
    uint2  _S1357 = make_uint2 (origin_6 & 2047U, (origin_6 >> 11U) & 2047U);
    uint _S1358 = 64U + bounce_0 * 17U;
    uint _S1359 = (fkBlueNoiseSize());
    uint2  _S1360 = noiseOffset(_S1358, _S1359);
    uint2  _S1361 = (_S1357 + _S1360) & make_uint2 (2047U);
    uint _S1362 = ((_S1361.x) | ((_S1361.y) << 11U)) | ((origin_6 >> 23U) << 23U);
    bool _S1363 = bounce_0 == 0U;
    uint _S1364 = _slang_select(_S1363, 4194304U,0U);
    return _S1362 | _S1364;
}

__device__ bool withinLimits(uint counts_3, uint limits_0)
{
    return (((limits_0 | 545392672U) - (counts_3 & 3749574623U)) & 545392672U) == 545392672U;
}

static __device__ float3  exp_0(float3  x_22)
{
    float3  result_12;
    int i_23 = int(0);
    for(;;)
    {
        if(i_23 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_12, i_23) = (F32_exp((_slang_vector_get_element(x_22, i_23))));
        i_23 = i_23 + int(1);
    }
    return result_12;
}

static __device__ float3  flightWeight_0(float3  scatter_0, float3  extinction_0, float distance_1, bool scatters_0)
{
    float3  _S1365 = exp_0(- scatter_0 * make_float3 (distance_1));
    float3  _S1366 = make_float3 (3.0f) * exp_0(- extinction_0 * make_float3 (distance_1));
    float3  _S1367 = _S1366 / make_float3 (_S1365.x + _S1365.y + _S1365.z);
    float3  _S1368 = scatter_0 * _S1366 / make_float3 (dot_0(scatter_0, _S1365));
    float3  _S1369 = _slang_select(scatters_0, _S1368,_S1367);
    return _S1369;
}

static __device__ uint arrivalLobe_0(uint b_5, uint prev_lobe_0)
{
    bool _S1370 = b_5 > 0U;
    uint _S1371 = _slang_select(_S1370, prev_lobe_0,3U);
    return _S1371;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_1, uint depth_3, uint lobe_2, bool surface_4, float length_2, float width_1, FKHit * own_0, bool fiber_0)
{
    ShadowContext _S1372;
    (&_S1372)->extinction_behind = extinction_behind_0;
    (&_S1372)->extinction_front = extinction_front_0;
    (&_S1372)->fillings = fillings_0;
    (&_S1372)->side = side_1;
    (&_S1372)->depth = depth_3;
    (&_S1372)->lobe = lobe_2;
    (&_S1372)->surface = surface_4;
    (&_S1372)->length = length_2;
    (&_S1372)->width = width_1;
    (&_S1372)->own = *own_0;
    (&_S1372)->fiber = fiber_0;
    return _S1372;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1373 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1373)
    {
        return 0.07957746833562851f;
    }
    float _S1374 = g_0 * g_0;
    float _S1375 = 1.0f + _S1374 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1374) * 0.25f * 0.31830987334251404f / (_S1375 * (F32_sqrt((_S1375))));
}

__device__ bool blurs(float filter_0, float min_pdf_0)
{
    bool _S1376 = filter_0 < 4.294967296e+09f;
    bool _S1377;
    if(_S1376)
    {
        _S1377 = (filter_0 * min_pdf_0) < 1.0f;
    }
    else
    {
        _S1377 = false;
    }
    return _S1377;
}

__device__ float survivalProbability(float3  throughput_1, float density_5)
{
    return (F32_min(((F32_max(((F32_max((throughput_1.x), ((F32_max((throughput_1.y), (throughput_1.z)))))) / density_5), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_8)
{
    float2  _S1378 = drawPair(random_state_8, 11U);
    float _S1379 = 1.0f - 2.0f * _S1378.x;
    float _S1380 = (F32_sqrt(((F32_max((1.0f - _S1379 * _S1379), (0.0f))))));
    float _S1381 = 6.28318548202514648f * _S1378.y;
    return make_float3 (_S1380 * (F32_cos((_S1381))), _S1380 * (F32_sin((_S1381))), _S1379);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_12, uint random_state_9, float * pdf_5)
{
    bool _S1382 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1382)
    {
        *pdf_5 = 0.07957746833562851f;
        float3  _S1383 = isotropic_0(random_state_9);
        return _S1383;
    }
    float2  _S1384 = drawPair(random_state_9, 11U);
    float _S1385 = g_1 * g_1;
    float _S1386 = 2.0f * g_1;
    float _S1387 = (1.0f - _S1385) / (1.0f - g_1 + _S1386 * _S1384.x);
    float _S1388 = clamp_0((1.0f + _S1385 - _S1387 * _S1387) / _S1386, -1.0f, 1.0f);
    float _S1389 = (F32_sqrt(((F32_max((1.0f - _S1388 * _S1388), (0.0f))))));
    float _S1390 = 6.28318548202514648f * _S1384.y;
    float _S1391 = phaseHG_0(g_1, _S1388);
    *pdf_5 = _S1391;
    float3  _S1392 = tangentToWorld(make_float3 (_S1389 * (F32_cos((_S1390))), _S1388, _S1389 * (F32_sin((_S1390)))), dir_12);
    float3  _S1393 = ((((_S1392)) * make_float3(rnorm3df(((_S1392)).x, ((_S1392)).y, ((_S1392)).z))));
    return _S1393;
}

__device__ uint counted(uint counts_4, uint kind_0)
{
    uint _S1394 = 1U << kind_0;
    uint _S1395 = extractBits_0(counts_4, kind_0, 5U);
    bool _S1396 = _S1395 < 31U;
    uint _S1397 = _slang_select(_S1396, _S1394,0U);
    return counts_4 + _S1397;
}

__device__ uint taken(uint counts_5, uint kind_1)
{
    uint _S1398 = counted(counts_5 & 3749574623U, kind_1);
    return _S1398 | (32U << kind_1);
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_1, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_2, float velvet_0, float3  toon_2, float dispersion_0, float coat_3, float coat_roughness_0, float coat_ior_0, float3  coat_tint_0, float3  coat_normal_0)
{
    BSDFMaterial _S1399;
    (&_S1399)->albedo = albedo_1;
    (&_S1399)->emissive = emissive_1;
    (&_S1399)->roughness = roughness_0;
    (&_S1399)->metallic = metallic_0;
    (&_S1399)->transmission = transmission_0;
    (&_S1399)->ior = ior_1;
    (&_S1399)->absorption = absorption_0;
    (&_S1399)->specular_tint = specular_tint_0;
    (&_S1399)->specular_level = specular_level_0;
    (&_S1399)->translucent = translucent_0;
    (&_S1399)->sheen = sheen_2;
    (&_S1399)->sheen_roughness = sheen_roughness_0;
    (&_S1399)->anisotropy = anisotropy_0;
    (&_S1399)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1399)->tangent = tangent_2;
    (&_S1399)->velvet = velvet_0;
    (&_S1399)->toon = toon_2;
    (&_S1399)->dispersion = dispersion_0;
    (&_S1399)->coat = coat_3;
    (&_S1399)->coat_roughness = coat_roughness_0;
    (&_S1399)->coat_ior = coat_ior_0;
    (&_S1399)->coat_tint = coat_tint_0;
    (&_S1399)->coat_normal = coat_normal_0;
    return _S1399;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1400;
    (&_S1400)->scatter = scatter_1;
    (&_S1400)->extinction = extinction_1;
    (&_S1400)->g = g_2;
    return _S1400;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_5, float3  geometry_n_3, float geometry_offset_2, BSDFMaterial * material_18, bool skip_0, uint random_state_10, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0, uint closure_offset_0, uint closure_count_0)
{
    FKSurface _S1401;
    (&_S1401)->smooth_n = smooth_n_5;
    (&_S1401)->geometry_n = geometry_n_3;
    (&_S1401)->geometry_offset = geometry_offset_2;
    (&_S1401)->material = *material_18;
    (&_S1401)->skip = skip_0;
    (&_S1401)->random_state = random_state_10;
    (&_S1401)->coverage = coverage_0;
    (&_S1401)->encloses = encloses_0;
    (&_S1401)->volume = *volume_0;
    (&_S1401)->fills = fills_0;
    (&_S1401)->hair = hair_0;
    (&_S1401)->closure_offset = closure_offset_0;
    (&_S1401)->closure_count = closure_count_0;
    return _S1401;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_5, float u_2)
{
    float _S1402 = surface_5->coverage;
    bool _S1403 = u_2 < _S1402;
    if(_S1403)
    {
        return *surface_5;
    }
    float3  _S1404 = make_float3 (0.0f);
    float3  _S1405 = make_float3 (1.0f);
    BSDFMaterial _S1406 = Material_x24init_0(_S1404, _S1404, 0.0f, 0.0f, 0.0f, 0.0f, _S1404, _S1405, 1.0f, _S1404, _S1404, 0.5f, 0.0f, 0.0f, _S1404, 0.0f, _S1404, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1405, _S1404);
    BSDFMaterial material_19 = _S1406;
    (&material_19)->albedo = _S1405;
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
    bool _S1407 = transmission_1 > 0.0f;
    bool _S1408;
    if(_S1407)
    {
        _S1408 = true;
    }
    else
    {
        _S1408 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1409 = _slang_select(_S1408, 1.0f,-1.0f);
    return _S1409;
}

static __device__ bool arrivesBehind_0(float3  dir_13, float3  n_13)
{
    return (dot_0(dir_13, n_13)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_6, float3  dir_14)
{
    float3  _S1410 = surface_6->geometry_n;
    float _S1411 = facingSign((&surface_6->material)->transmission, surface_6->geometry_n, dir_14);
    FKSurface faced_0 = *surface_6;
    float3  _S1412 = surface_6->smooth_n * make_float3 (_S1411);
    (&faced_0)->smooth_n = _S1412;
    float3  _S1413 = _S1410 * make_float3 (_S1411);
    (&faced_0)->geometry_n = _S1413;
    return faced_0;
}

static __device__ float3  log_0(float3  x_23)
{
    float3  result_13;
    int i_24 = int(0);
    for(;;)
    {
        if(i_24 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_13, i_24) = (F32_log((_slang_vector_get_element(x_23, i_24))));
        i_24 = i_24 + int(1);
    }
    return result_13;
}

__device__ float3  beerLambert(float distance_2, float3  absorption_1)
{
    float3  _S1414 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_2) * log_0(_S1414));
}

__device__ bool dispersive(BSDFMaterial material_20)
{
    bool _S1415 = (material_20.dispersion) > 0.0f;
    bool _S1416;
    if(_S1415)
    {
        _S1416 = (material_20.ior) != 1.0f;
    }
    else
    {
        _S1416 = false;
    }
    return _S1416;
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
        uint _S1417 = (low_2 + high_2 + 1U) / 2U;
        bool _S1418 = (WAVELENGTH_CDF_0[_S1417]) <= u_3;
        if(_S1418)
        {
            low_2 = _S1417;
        }
        else
        {
            uint _S1419 = _S1417 - 1U;
            high_2 = _S1419;
        }
    }
    uint _S1420 = low_2;
    float _S1421 = WAVELENGTH_CDF_0[low_2 + 1U] - WAVELENGTH_CDF_0[low_2];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_2) + (u_3 - WAVELENGTH_CDF_0[_S1420]) / _S1421), _S1421 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_7)
{
    float _S1422 = clamp_0((wavelength_7 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1423 = (U32_min((uint(_S1422)), (79U)));
    uint _S1424 = 3U * _S1423;
    float3  _S1425 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1424], WAVELENGTH_WEIGHTS_0[_S1424 + 1U], WAVELENGTH_WEIGHTS_0[_S1424 + 2U]);
    float3  _S1426 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1424 + 3U], WAVELENGTH_WEIGHTS_0[_S1424 + 4U], WAVELENGTH_WEIGHTS_0[_S1424 + 5U]);
    return _S1425 + (_S1426 - _S1425) * make_float3 (_S1422 - float(_S1423));
}

__device__ float blurOf(float filter_1, float min_pdf_1)
{
    float _S1427 = (F32_sqrt(((F32_sqrt((1.0f - filter_1 * min_pdf_1))) * 0.5f)));
    bool _S1428 = blurs(filter_1, min_pdf_1);
    float _S1429 = _slang_select(_S1428, _S1427,0.0f);
    return _S1429;
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_21)
{
    float _S1430 = rgb_to_greyscale(material_21->translucent);
    return _S1430 > 0.0f;
}

__device__ float dispersedIor(float ior_2, float dispersion_1, float wavelength_8)
{
    bool _S1431 = !(dispersion_1 > 0.0f);
    if(_S1431)
    {
        return ior_2;
    }
    float _S1432 = (ior_2 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    return ior_2 + _S1432 * (1.0f / (wavelength_8 * wavelength_8) - 2.89662933349609375f);
}

__device__ float2  vertexEta(BSDFMaterial material_22, float n_dot_v_0)
{
    bool _S1433 = n_dot_v_0 < 0.0f;
    float _S1434 = _slang_select(_S1433, material_22.ior,1.0f);
    float _S1435 = _slang_select(_S1433, 1.0f,material_22.ior);
    return make_float2 (_S1434, _S1435);
}

__device__ float2  wavelengthEta(BSDFMaterial material_23, float n_dot_v_1, float wavelength_9)
{
    BSDFMaterial refractive_0 = material_23;
    bool _S1436 = wavelength_9 > 0.0f;
    if(_S1436)
    {
        float _S1437 = dispersedIor(material_23.ior, material_23.dispersion, wavelength_9);
        (&refractive_0)->ior = _S1437;
    }
    float2  _S1438 = vertexEta(refractive_0, n_dot_v_1);
    return _S1438;
}

__device__ bool neeDecision(BSDFMaterial material_24, float n_dot_v_2, float eta_i_6, float eta_o_5)
{
    float _S1439 = fresnel((F32_abs((n_dot_v_2))), eta_i_6, eta_o_5);
    float3  _S1440 = mix_0(make_float3 (_S1439), material_24.albedo, material_24.metallic);
    float _S1441 = rgb_to_greyscale(_S1440);
    float _S1442 = (F32_max(((1.0f - _S1441) * (1.0f - material_24.metallic) * (1.0f - material_24.transmission)), (0.0f)));
    bool _S1443 = _S1442 > 0.03999999910593033f;
    bool _S1444;
    if(_S1443)
    {
        _S1444 = true;
    }
    else
    {
        _S1444 = (material_24.roughness) > 0.0f;
    }
    return _S1444;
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
            BSDFMaterial _S1445 = (fkClosureMaterial((offset_3), (k_6)));
            BSDFMaterial _S1446 = pathMaterial(_S1445, wavelength_10);
            BSDFMaterial _S1447 = blurred(_S1446, blur_3);
            bool _S1448 = neeDecision(_S1447, n_dot_v_3, eta_i_7, eta_o_6);
            nee_0 = _S1448;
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
    MediumSides _S1449;
    (&_S1449)->behind = *behind_1;
    (&_S1449)->front = *front_0;
    (&_S1449)->fillings = fillings_1;
    (&_S1449)->face = face_1;
    return _S1449;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_7, FKMedium * medium_0, uint filling_0, float3  dir_15, FKMedium * outside_0)
{
    float3  _S1450 = surface_7->geometry_n;
    MediumSides _S1451 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_7->geometry_n);
    MediumSides sides_0 = _S1451;
    bool _S1452 = surface_7->encloses;
    if(_S1452)
    {
        (&sides_0)->behind = surface_7->volume;
        *&((&(&sides_0)->fillings)->x) = surface_7->fills;
        bool _S1453 = (dot_0(dir_15, _S1450)) > 0.0f;
        if(_S1453)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_8, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_16, uint depth_4, uint lobe_3, float length_3, float width_2, FKHit * own_1, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1454 = surface_8->geometry_n;
    ShadowContext _S1455 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_8->geometry_n, depth_4, lobe_3, true, length_3, width_2, own_1, fiber_1);
    bool _S1456 = surface_8->encloses;
    ShadowContext context_4;
    if(_S1456)
    {
        FKSurface faced_1 = *surface_8;
        float3  _S1457 = - _S1454;
        float3  _S1458 = _slang_select(turned_0, _S1457,_S1454);
        (&faced_1)->geometry_n = _S1458;
        FKMedium _S1459 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1460 = faced_1;
        FKMedium _S1461 = _S1459;
        MediumSides _S1462 = mediumSides_0(&_S1460, &_S1461, filling_1, dir_16, outside_1);
        ShadowContext _S1463 = ShadowContext_x24init_0(_S1462.behind.extinction, _S1462.front.extinction, _S1462.fillings, _S1454, depth_4, lobe_3, true, length_3, width_2, own_1, fiber_1);
        if(turned_0)
        {
            uint2  _S1464 = _S1462.fillings;
            ShadowContext _S1465 = ShadowContext_x24init_0(_S1462.front.extinction, _S1462.behind.extinction, uint2 {_S1464.y, _S1464.x}, _S1454, depth_4, lobe_3, true, length_3, width_2, own_1, fiber_1);
            context_4 = _S1465;
        }
        else
        {
            context_4 = _S1463;
        }
    }
    else
    {
        context_4 = _S1455;
    }
    return context_4;
}

__device__ __noinline__ float3  closuresBSDF(float3  in_dir_8, float3  out_dir_2, float3  n_14, uint offset_4, uint count_5, float wavelength_11, float blur_4, uint mask_4, float eta_i_8, float eta_o_7, bool refracted_6, uint random_state_11, float * density_6)
{
    float3  _S1466;
    uint i_25;
    FixedArray<float3 , 6>  terms_4;
    FixedArray<float, 6>  pdfs_5;
    for(;;)
    {
        float3  _S1467 = make_float3 (0.0f);
        _S1466 = _S1467;
        FixedArray<float3 , 6>  _S1468 = { { _S1467, _S1467, _S1467, _S1467, _S1467, _S1467 } };
        terms_4[int(0)] = _S1467;
        terms_4[int(1)] = _S1467;
        terms_4[int(2)] = _S1467;
        terms_4[int(3)] = _S1467;
        terms_4[int(4)] = _S1467;
        terms_4[int(5)] = _S1467;
        FixedArray<float, 6>  _S1469 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S1470 = (fkClosureWeight((offset_4), (k_8)));
            float total_3 = total_2 + _S1470;
            uint k_9 = k_8 + 1U;
            k_8 = k_9;
            total_2 = total_3;
        }
        bool _S1471 = !(total_2 > 0.0f);
        if(_S1471)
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
            BSDFMaterial _S1472 = (fkClosureMaterial((offset_4), (k_8)));
            BSDFMaterial _S1473 = pathMaterial(_S1472, wavelength_11);
            BSDFMaterial _S1474 = blurred(_S1473, blur_4);
            Facets _S1475 = drawFacets(in_dir_8, n_14, _S1474, random_state_11);
            FixedArray<float3 , 6>  throughputs_2;
            FixedArray<float, 6>  lp_1;
            BSDF(in_dir_8, out_dir_2, n_14, _S1474, eta_i_8, eta_o_7, refracted_6, _S1475, &throughputs_2, &lp_1);
            float _S1476 = (fkClosureWeight((offset_4), (k_8)));
            uint _S1477 = droppedLobes(mask_4, _S1474);
            i_25 = 0U;
            for(;;)
            {
                if(i_25 < 6U)
                {
                }
                else
                {
                    break;
                }
                bool _S1478 = (lp_1[i_25]) > 0.0f;
                if(_S1478)
                {
                    float3  _S1479 = make_float3 (_S1476) * throughputs_2[i_25] * make_float3 (lp_1[i_25]);
                    bool _S1480 = ((_S1477 >> i_25) & 1U) == 1U;
                    float3  _S1481 = _slang_select(_S1480, _S1467,_S1479);
                    float3  _S1482 = terms_4[i_25] + _S1481;
                    terms_4[i_25] = _S1482;
                    float _S1483 = _S1476 / total_2 * lp_1[i_25];
                    float _S1484 = pdfs_5[i_25] + _S1483;
                    pdfs_5[i_25] = _S1484;
                    float _S1485 = *density_6 + _S1483;
                    *density_6 = _S1485;
                }
                else
                {
                }
                uint i_26 = i_25 + 1U;
                i_25 = i_26;
            }
            uint k_10 = k_8 + 1U;
            k_8 = k_10;
        }
        break;
    }
    i_25 = 0U;
    float3  f_9 = _S1466;
    for(;;)
    {
        if(i_25 < 6U)
        {
        }
        else
        {
            break;
        }
        float3  f_10 = f_9 + terms_4[i_25];
        uint i_27 = i_25 + 1U;
        i_25 = i_27;
        f_9 = f_10;
    }
    return f_9;
}

static __device__ float3  closuresLight_0(float3  in_dir_9, TreeSample * light_2, FKSurface * surface_9, float wavelength_12, float blur_5, uint mask_5, float2  eta_3, bool competing_1)
{
    float3  _S1486 = light_2->dir;
    bool _S1487 = (dot_0(surface_9->geometry_n, - in_dir_9) * dot_0(surface_9->geometry_n, light_2->dir)) <= 0.0f;
    float density_7;
    float3  _S1488 = closuresBSDF(in_dir_9, _S1486, surface_9->smooth_n, surface_9->closure_offset, surface_9->closure_count, wavelength_12, blur_5, mask_5, eta_3.x, eta_3.y, _S1487, surface_9->random_state, &density_7);
    bool _S1489;
    if(competing_1)
    {
        _S1489 = (light_2->density) != 0.0f;
    }
    else
    {
        _S1489 = false;
    }
    float3  _S1490 = _S1488 * light_2->radiance;
    float _S1491 = light_2->density * light_2->density;
    float _S1492 = _S1491 / (_S1491 + density_7 * density_7);
    float _S1493 = _slang_select(_S1489, _S1492,1.0f);
    return _S1490 * make_float3 (_S1493);
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_10, TreeSample * light_3, float3  smooth_n_6, float3  geometry_n_4, BSDFMaterial * material_25, float eta_i_9, float eta_o_8, bool competing_2, Facets * facets_3, uint mask_6)
{
    float3  _S1494 = light_3->dir;
    bool _S1495 = (dot_0(geometry_n_4, - in_dir_10) * dot_0(geometry_n_4, light_3->dir)) <= 0.0f;
    FixedArray<float3 , 6>  throughputs_3;
    FixedArray<float, 6>  pdfs_6;
    BSDF(in_dir_10, _S1494, smooth_n_6, *material_25, eta_i_9, eta_o_8, _S1495, *facets_3, &throughputs_3, &pdfs_6);
    bool _S1496;
    if(competing_2)
    {
        _S1496 = (light_3->density) != 0.0f;
    }
    else
    {
        _S1496 = false;
    }
    float3  _S1497 = make_float3 (0.0f);
    uint _S1498 = droppedLobes(mask_6, *material_25);
    uint i_28 = 0U;
    float3  f_11 = _S1497;
    for(;;)
    {
        if(i_28 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1499 = (pdfs_6[i_28]) > 0.0f;
        bool _S1500;
        if(_S1499)
        {
            _S1500 = ((_S1498 >> i_28) & 1U) == 0U;
        }
        else
        {
            _S1500 = false;
        }
        if(_S1500)
        {
            float3  f_12;
            if(_S1496)
            {
                float _S1501 = light_3->density;
                float _S1502 = pdfs_6[i_28] / light_3->density;
                float3  f_13 = f_11 + throughputs_3[i_28] * make_float3 (pdfs_6[i_28]) / make_float3 (_S1501 * (1.0f + _S1502 * _S1502));
                f_12 = f_13;
            }
            else
            {
                float3  f_14 = f_11 + throughputs_3[i_28] * make_float3 (pdfs_6[i_28]);
                f_12 = f_14;
            }
            f_11 = f_12;
        }
        uint i_29 = i_28 + 1U;
        i_28 = i_29;
    }
    float3  _S1503 = f_11 * light_3->radiance;
    float3  _S1504 = _S1503 * make_float3 (light_3->density);
    float3  _S1505 = _slang_select(_S1496, _S1504,_S1503);
    return _S1505;
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_2, uint random_state_12, bool refracted_7, uint lobe_4, float pdf_6)
{
    SampleBSDF _S1506;
    (&_S1506)->unit_direction = unit_direction_1;
    (&_S1506)->throughput = throughput_2;
    (&_S1506)->random_state = random_state_12;
    (&_S1506)->refracted = refracted_7;
    (&_S1506)->lobe = lobe_4;
    (&_S1506)->pdf = pdf_6;
    return _S1506;
}

struct ClosurePick_0
{
    BSDFMaterial material_26;
    Facets facets_4;
    float total_4;
};

static __device__ ClosurePick_0 ClosurePick_x24init_0(BSDFMaterial * material_27, Facets * facets_5, float total_5)
{
    ClosurePick_0 _S1507;
    (&_S1507)->material_26 = *material_27;
    (&_S1507)->facets_4 = *facets_5;
    (&_S1507)->total_4 = total_5;
    return _S1507;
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
        float _S1508 = (fkClosureWeight((offset_5), (k_11)));
        float total_7 = total_6 + _S1508;
        uint k_12 = k_11 + 1U;
        k_11 = k_12;
        total_6 = total_7;
    }
    float3  _S1509 = make_float3 (0.0f);
    float3  _S1510 = make_float3 (1.0f);
    Facets _S1511 = Facets_x24init_0(_S1509, _S1509);
    BSDFMaterial _S1512 = Material_x24init_0(_S1509, _S1509, 0.0f, 0.0f, 0.0f, 0.0f, _S1509, _S1510, 1.0f, _S1509, _S1509, 0.5f, 0.0f, 0.0f, _S1509, 0.0f, _S1509, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1510, _S1509);
    Facets _S1513 = _S1511;
    ClosurePick_0 _S1514 = ClosurePick_x24init_0(&_S1512, &_S1513, 0.0f);
    ClosurePick_0 picked_0 = _S1514;
    (&picked_0)->total_4 = total_6;
    bool _S1515 = !(total_6 > 0.0f);
    if(_S1515)
    {
        return picked_0;
    }
    Random _S1516 = draw(random_state_13, 2147483650U);
    float _S1517 = _S1516.value * total_6;
    uint pick_2 = 0U;
    float u_4 = _S1517;
    for(;;)
    {
        uint _S1518 = pick_2 + 1U;
        if(_S1518 < count_6)
        {
        }
        else
        {
            break;
        }
        float _S1519 = (fkClosureWeight((offset_5), (pick_2)));
        bool _S1520 = !(u_4 >= _S1519);
        if(_S1520)
        {
            break;
        }
        float u_5 = u_4 - _S1519;
        pick_2 = _S1518;
        u_4 = u_5;
    }
    BSDFMaterial _S1521 = (fkClosureMaterial((offset_5), (pick_2)));
    BSDFMaterial _S1522 = pathMaterial(_S1521, wavelength_13);
    BSDFMaterial _S1523 = blurred(_S1522, blur_6);
    (&picked_0)->material_26 = _S1523;
    Facets _S1524 = drawFacets(in_dir_11, smooth_n_7, (&picked_0)->material_26, random_state_13);
    (&picked_0)->facets_4 = _S1524;
    return picked_0;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_16, float3  n_i_11, float n_i_dot_v_3, BSDFMaterial material_28, Weights w_15, uint random_state_14)
{
    float2  _S1525 = drawPair(random_state_14, 3U);
    float _S1526 = _S1525.x;
    float _S1527 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1526 * _S1526))))));
    float _S1528 = 6.28318548202514648f * _S1525.y;
    float3  _S1529 = tangentToWorld(make_float3 (_S1527 * (F32_cos((_S1528))), _S1526, _S1527 * (F32_sin((_S1528)))), n_i_11);
    float3  _S1530 = _S1529 + v_16;
    float3  _S1531 = ((((_S1530)) * make_float3(rnorm3df(((_S1530)).x, ((_S1530)).y, ((_S1530)).z))));
    float3  _S1532 = sheenVelvetBSDF(_S1529, v_16, _S1531, n_i_11, material_28, w_15);
    float _S1533 = sheenVelvetPDF(_S1526, n_i_dot_v_3, w_15);
    return SampleBSDF_x24init_0(_S1529, _S1532, random_state_14, false, 4U, _S1533);
}

__device__ __forceinline__ SampleBSDF coatSample(float3  in_dir_12, float3  v_17, float3  coat_h_4, CoatFrame coat_frame_5, Weights w_16, uint random_state_15)
{
    float3  _S1534 = reflect_0(in_dir_12, coat_h_4);
    float3  _S1535 = ((((_S1534)) * make_float3(rnorm3df(((_S1534)).x, ((_S1534)).y, ((_S1534)).z))));
    float3  _S1536 = coatBSDF(w_16);
    float _S1537 = coatPDF(v_17, coat_h_4, coat_frame_5, w_16);
    return SampleBSDF_x24init_0(_S1535, _S1536, random_state_15, false, 5U, _S1537);
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1538 = (F32_sqrt((random_1_0)));
    float _S1539 = 6.28318548202514648f * random_2_0;
    float _S1540 = _S1538 * (F32_cos((_S1539)));
    float _S1541 = _S1538 * (F32_sin((_S1539)));
    float _S1542 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1540 * _S1540 - _S1541 * _S1541))))));
    return make_float3 (_S1540, _S1542, _S1541);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_6, float3  n_i_12, float n_i_dot_v_4, BSDFMaterial material_29, Weights w_17, uint random_state_16)
{
    float2  _S1543 = drawPair(random_state_16, 3U);
    float3  _S1544 = sampleCosWeightedHemisphere(_S1543.x, _S1543.y);
    bool _S1545 = u_6 < (w_17.p_diffuse * w_17.translucent_share);
    float _S1546 = _S1544.y;
    float _S1547 = - _S1546;
    float _S1548 = _slang_select(_S1545, _S1547,_S1546);
    float3  _S1549 = tangentToWorld(make_float3 (_S1544.x, _S1548, _S1544.z), n_i_12);
    float3  _S1550 = diffuseBSDF(_S1549, n_i_12, material_29, w_17);
    float _S1551 = diffusePDF(_S1548, n_i_dot_v_4, material_29, w_17);
    return SampleBSDF_x24init_0(_S1549, _S1550, random_state_16, _S1545, 0U, _S1551);
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_13, ToonProfile profile_3, Weights w_18, uint random_state_17)
{
    float2  _S1552 = drawPair(random_state_17, 3U);
    float _S1553 = _S1552.x * profile_3.norm / 6.28318548202514648f;
    float core_0;
    if(profile_3.glossy)
    {
        float _S1554 = (F32_acos((clamp_0(1.0f - _S1553, -1.0f, 1.0f))));
        core_0 = _S1554;
    }
    else
    {
        float _S1555 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1553)))), (1.0f))))));
        core_0 = _S1555;
    }
    float _S1556 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1557 = core_0 < (profile_3.a);
    float _S1558 = _slang_select(_S1557, core_0,_S1556);
    float t_6 = _S1558;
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
        float _S1559 = toonP(t_6, profile_3.a, profile_3.s);
        float _S1560 = _S1559 * (F32_sin((t_6)));
        float _S1561 = (F32_cos((t_6)));
        float _S1562 = _slang_select(profile_3.glossy, 1.0f,_S1561);
        float _S1563 = _S1560 * _S1562;
        float _S1564 = toonIntegral(t_6, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1565 = (_S1564 - _S1553) / _S1563;
        bool _S1566 = _S1563 > 0.0f;
        float _S1567 = _slang_select(_S1566, _S1565,0.0f);
        float _S1568 = clamp_0(t_6 - _S1567, 0.0f, profile_3.b);
        int k_14 = k_13 + int(1);
        t_6 = _S1568;
        k_13 = k_14;
    }
    float _S1569 = 6.28318548202514648f * _S1552.y;
    float _S1570 = (F32_sin((t_6)));
    float3  _S1571 = tangentToWorld(make_float3 (_S1570 * (F32_cos((_S1569))), (F32_cos((t_6))), _S1570 * (F32_sin((_S1569)))), profile_3.axis);
    float3  _S1572 = toonBSDF(_S1571, n_i_13, profile_3, w_18);
    bool _S1573 = (dot_0(n_i_13, _S1571)) < 0.0f;
    float _S1574 = toonPDF(_S1571, n_i_13, profile_3, w_18);
    return SampleBSDF_x24init_0(_S1571, _S1572, random_state_17, _S1573, 6U, _S1574);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_2, float3  n_i_14, float alpha_7, AnisotropicFrame frame_5, BSDFMaterial material_30, Weights w_19, float pdf_h_2, float eta_i_10, float eta_o_9, uint random_state_18)
{
    float _S1575 = maskingG1(w_19.refracted, n_i_14, -1.0f, alpha_7, frame_5);
    float3  _S1576 = refractBSDF(_S1575, material_30, w_19);
    float _S1577 = refractPDF(dot_0(w_19.refracted, ggx_n_2), pdf_h_2, w_19, eta_i_10, eta_o_9);
    return SampleBSDF_x24init_0(w_19.refracted, _S1576, random_state_18, true, 1U, _S1577);
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_13, float3  ggx_n_3, float3  n_i_15, float alpha_8, AnisotropicFrame frame_6, Weights w_20, float pdf_h_3, uint random_state_19)
{
    float3  _S1578 = reflect_0(in_dir_13, ggx_n_3);
    float3  _S1579 = ((((_S1578)) * make_float3(rnorm3df(((_S1578)).x, ((_S1578)).y, ((_S1578)).z))));
    float _S1580 = maskingG1(_S1579, n_i_15, 1.0f, alpha_8, frame_6);
    float3  _S1581 = reflectBSDF(_S1580, w_20);
    float _S1582 = reflectPDF(pdf_h_3, w_20);
    return SampleBSDF_x24init_0(_S1579, _S1581, random_state_19, false, 2U, _S1582);
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_14, float3  n_15, BSDFMaterial material_31, float eta_i_11, float eta_o_10, Facets facets_6, uint random_init_0, float2  screen_space_0)
{
    float3  _S1583 = negate_0(in_dir_14);
    float _S1584 = dot_0(n_15, _S1583);
    float _S1585 = sign_0(_S1584);
    float3  n_i_16 = n_15 * make_float3 (_S1585);
    float _S1586 = (F32_abs((_S1584)));
    float _S1587 = material_31.roughness;
    float _S1588 = _S1587 * _S1587;
    AnisotropicFrame _S1589 = anisotropicFrame(material_31, n_i_16);
    SheenProfile _S1590 = sheenProfile(_S1583, n_i_16, material_31);
    CoatFrame _S1591 = coatFrame(material_31, n_i_16);
    float3  _S1592 = coatSeries(_S1591, material_31);
    Weights _S1593 = lobeWeights(in_dir_14, _S1583, n_i_16, facets_6.h, facets_6.coat_h, facets_6.h, facets_6.coat_h, _S1589, _S1590, _S1591, _S1592, material_31, eta_i_11, eta_o_10);
    Random _S1594 = draw(random_init_0, 2U);
    bool _S1595 = (_S1594.value) < (_S1593.p_sheen_velvet);
    if(_S1595)
    {
        SampleBSDF _S1596 = sheenVelvetSample(_S1583, n_i_16, _S1586, material_31, _S1593, _S1594.state);
        return _S1596;
    }
    float _S1597 = _S1594.value - _S1593.p_sheen_velvet;
    bool _S1598 = _S1597 < (_S1593.p_coat);
    if(_S1598)
    {
        SampleBSDF _S1599 = coatSample(in_dir_14, _S1583, facets_6.coat_h, _S1591, _S1593, _S1594.state);
        return _S1599;
    }
    float _S1600 = _S1597 - _S1593.p_coat;
    bool _S1601 = _S1600 < (_S1593.p_diffuse);
    if(_S1601)
    {
        SampleBSDF _S1602 = diffuseSample(_S1600, n_i_16, _S1586, material_31, _S1593, _S1594.state);
        return _S1602;
    }
    bool _S1603 = _S1600 < (_S1593.p_diffuse + _S1593.p_toon);
    if(_S1603)
    {
        ToonProfile _S1604 = toonProfile(_S1583, n_i_16, material_31);
        SampleBSDF _S1605 = toonSample(n_i_16, _S1604, _S1593, _S1594.state);
        return _S1605;
    }
    float _S1606 = vndfPDF(_S1583, facets_6.h, n_i_16, _S1586, _S1588, _S1589, _S1593.v_dot_h);
    bool _S1607 = (_S1600 - _S1593.p_toon) < (_S1593.p_diffuse + _S1593.p_refract);
    if(_S1607)
    {
        SampleBSDF _S1608 = refractSample(facets_6.h, n_i_16, _S1588, _S1589, material_31, _S1593, _S1606, eta_i_11, eta_o_10, _S1594.state);
        return _S1608;
    }
    SampleBSDF _S1609 = reflectSample(in_dir_14, facets_6.h, n_i_16, _S1588, _S1589, _S1593, _S1606, _S1594.state);
    return _S1609;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_15, float3  out_dir_3, float3  n_16, float eta_i_12, float eta_o_11)
{
    float3  _S1610 = negate_0(in_dir_15);
    float3  _S1611 = negate_0(make_float3 (eta_i_12) * _S1610 + make_float3 (eta_o_11) * out_dir_3);
    float3  _S1612 = ((((_S1611)) * make_float3(rnorm3df(((_S1611)).x, ((_S1611)).y, ((_S1611)).z))));
    float _S1613 = sign_0(dot_0(n_16, _S1610));
    float _S1614 = sign_0(dot_0(_S1611, n_16 * make_float3 (_S1613)));
    return _S1612 * make_float3 (_S1614);
}

static __device__ __noinline__ float closuresDensity_0(float3  in_dir_16, float3  out_dir_4, float3  n_17, uint offset_6, uint count_7, float wavelength_14, float blur_7, float eta_i_13, float eta_o_12, bool refracted_8, uint random_state_20)
{
    float density_8;
    FixedArray<float3 , 6>  terms_5;
    FixedArray<float, 6>  pdfs_7;
    for(;;)
    {
        float3  _S1615 = make_float3 (0.0f);
        FixedArray<float3 , 6>  _S1616 = { { _S1615, _S1615, _S1615, _S1615, _S1615, _S1615 } };
        terms_5[int(0)] = _S1615;
        terms_5[int(1)] = _S1615;
        terms_5[int(2)] = _S1615;
        terms_5[int(3)] = _S1615;
        terms_5[int(4)] = _S1615;
        terms_5[int(5)] = _S1615;
        FixedArray<float, 6>  _S1617 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S1618 = (fkClosureWeight((offset_6), (k_15)));
            float total_9 = total_8 + _S1618;
            uint k_16 = k_15 + 1U;
            k_15 = k_16;
            total_8 = total_9;
        }
        bool _S1619 = !(total_8 > 0.0f);
        if(_S1619)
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
            BSDFMaterial _S1620 = (fkClosureMaterial((offset_6), (k_15)));
            BSDFMaterial _S1621 = pathMaterial(_S1620, wavelength_14);
            BSDFMaterial _S1622 = blurred(_S1621, blur_7);
            Facets _S1623 = drawFacets(in_dir_16, n_17, _S1622, random_state_20);
            FixedArray<float3 , 6>  throughputs_4;
            FixedArray<float, 6>  lp_2;
            BSDF(in_dir_16, out_dir_4, n_17, _S1622, eta_i_13, eta_o_12, refracted_8, _S1623, &throughputs_4, &lp_2);
            float _S1624 = (fkClosureWeight((offset_6), (k_15)));
            uint _S1625 = droppedLobes(0U, _S1622);
            uint i_30 = 0U;
            density_8 = density_9;
            for(;;)
            {
                if(i_30 < 6U)
                {
                }
                else
                {
                    break;
                }
                bool _S1626 = (lp_2[i_30]) > 0.0f;
                if(_S1626)
                {
                    float3  _S1627 = make_float3 (_S1624) * throughputs_4[i_30] * make_float3 (lp_2[i_30]);
                    bool _S1628 = ((_S1625 >> i_30) & 1U) == 1U;
                    float3  _S1629 = _slang_select(_S1628, _S1615,_S1627);
                    float3  _S1630 = terms_5[i_30] + _S1629;
                    terms_5[i_30] = _S1630;
                    float _S1631 = _S1624 / total_8 * lp_2[i_30];
                    float _S1632 = pdfs_7[i_30] + _S1631;
                    pdfs_7[i_30] = _S1632;
                    float density_10 = density_8 + _S1631;
                    density_8 = density_10;
                }
                else
                {
                }
                uint i_31 = i_30 + 1U;
                i_30 = i_31;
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
    uint _S1633 = insertBits_0(suffix_0, 0U, 24U, 5U);
    uint _S1634 = (limits_1 | 545392672U) - (counts_6 & 3749574623U) - _S1633;
    uint _S1635 = extractBits_0(counts_6, 24U, 5U);
    uint _S1636 = extractBits_0(suffix_0, 24U, 5U);
    bool _S1637 = _S1635 == _S1636;
    bool _S1638;
    if(_S1637)
    {
        _S1638 = (_S1634 & 545392672U) == 545392672U;
    }
    else
    {
        _S1638 = false;
    }
    return _S1638;
}

__device__ uint bounceKind(uint lobe_5, bool through_3)
{
    bool _S1639 = lobe_5 == 0U;
    bool _S1640;
    if(_S1639)
    {
        _S1640 = true;
    }
    else
    {
        _S1640 = lobe_5 == 4U;
    }
    if(_S1640)
    {
        _S1640 = true;
    }
    else
    {
        _S1640 = lobe_5 == 6U;
    }
    uint _S1641 = _slang_select(_S1640, 0U,6U);
    bool _S1642 = lobe_5 == 1U;
    if(_S1642)
    {
        _S1640 = true;
    }
    else
    {
        _S1640 = through_3;
    }
    uint _S1643 = _slang_select(_S1640, 12U,_S1641);
    return _S1643;
}

static __device__ bool boundsVolume_0(FKSurface * surface_10)
{
    return surface_10->encloses;
}

static __device__ float distance_3(float3  x_24, float3  y_5)
{
    return length_0(x_24 - y_5);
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
    int _S1644;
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
    Reservoir r_9 = *first_r_0;
    float3  _S1645 = make_float3 (0.0f);
    Shift _S1646 = Shift_x24init_0(_S1645, 0.0f);
    uint _S1647 = extractBits_0((&r_9)->path, 0U, 5U);
    uint _S1648 = extractBits_0((&r_9)->path, 5U, 5U);
    uint _S1649 = extractBits_0((&r_9)->path, 10U, 2U);
    uint _S1650 = extractBits_0((&r_9)->path, 12U, 3U);
    uint _S1651 = _S1648 - 1U;
    bool _S1652 = _S1650 == 3U;
    uint _S1653 = _slang_select(_S1652, 1U,0U);
    uint _S1654 = _S1647 + _S1653;
    bool _S1655 = _S1649 == 0U;
    uint _S1656 = _slang_select(_S1655, _S1654,_S1651);
    FKHit _S1657 = (fcptReservoirHit((r_9)));
    Domain _S1658 = dom_4;
    Reservoir _S1659 = r_9;
    float3  _S1660 = _S1658.x1 - _S1658.x0;
    float3  _S1661 = ((((_S1660)) * make_float3(rnorm3df(((_S1660)).x, ((_S1660)).y, ((_S1660)).z))));
    FKRay _S1662 = Ray_x24init_0(_S1658.x1, _S1661);
    FKRay ray_3 = _S1662;
    FKHit hit_3 = _S1658.hit;
    float3  scatter_in_0 = _S1645;
    float3  _S1663 = make_float3 (1.0f);
    float3  weight_2 = _S1663;
    float3  glowed_0 = _S1645;
    float3  extinction_in_0 = _S1645;
    float g_in_0 = 0.0f;
    uint filling_2 = 4294967295U;
    float width_6 = _S1658.width + _S1658.spread * length_0(_S1660);
    NEEVertex _S1664 = NEEVertex_x24init_0(true, 0.0f, _S1645, _S1645, _S1645);
    NEEVertex nee_vertex_1 = _S1664;
    Vertex _S1665 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    Vertex prev_1 = _S1665;
    Reservoir _S1666 = (Reservoir{});
    Reservoir chain_1 = _S1666;
    (&chain_1)->seed = _S1659.seed;
    uint _S1667 = extractBits_0(_S1659.path, 24U, 8U);
    uint strata_1 = insertBits_0(0U, _S1667, 24U, 8U);
    (&chain_1)->path = strata_1;
    uint _S1668 = (fcptMaxBounces());
    bool _S1669 = !sel_4->sums;
    uint last_b_0;
    if(_S1669)
    {
        uint _S1670 = (U32_min((_S1668), (30U)));
        last_b_0 = _S1670;
    }
    else
    {
        last_b_0 = _S1668;
    }
    float _S1671 = (fcptFilterGlossy());
    float _S1672 = 1.0f / _S1671;
    float _S1673 = (fcptFilterGlossy());
    bool _S1674 = _S1673 > 0.0f;
    float _S1675 = _slang_select(_S1674, _S1672,4.294967296e+09f);
    uint _S1676 = (fcptCaustics());
    bool _S1677 = (_S1676 & 1U) != 0U;
    uint _S1678 = _slang_select(_S1677, 0U,36U);
    bool _S1679 = (_S1676 & 2U) != 0U;
    uint _S1680 = _slang_select(_S1679, 0U,2U);
    uint _S1681 = _S1678 | _S1680;
    uint _S1682 = (fcptBounceLimits());
    uint _S1683 = extractBits_0(_S1682, 24U, 5U);
    bool _S1684 = _S1683 > 0U;
    uint limits_2;
    if(_S1684)
    {
        uint limits_3 = _S1682 - 16777216U;
        limits_2 = limits_3;
    }
    else
    {
        limits_2 = _S1682;
    }
    (&ray_3)->origin = (&dom_4)->x0;
    float _S1685 = length_0((&dom_4)->x1 - (&dom_4)->x0);
    (&hit_3)->distance = _S1685;
    FKMedium _S1686 = (fcptCameraMedium(((&ray_3)->unit_direction), ((&hit_3)->distance), (&filling_2)));
    uint _S1687 = filling_2;
    bool _S1688 = (fcptVaryingUsed());
    uint _S1689 = _slang_select(_S1688, _S1687,4294967295U);
    filling_2 = _S1689;
    scatter_in_0 = _S1686.scatter;
    extinction_in_0 = _S1686.extinction;
    g_in_0 = _S1686.g;
    Domain _S1690 = dom_4;
    Reservoir _S1691 = r_9;
    Reservoir _S1692 = chain_1;
    uint _S1693 = filling_2;
    for(;;)
    {
        bool _S1694 = (fcptVaryingUsed());
        if(_S1694)
        {
            path_done_0 = _S1693 != 4294967295U;
        }
        else
        {
            path_done_0 = false;
        }
        if(path_done_0)
        {
            float _S1695 = (fcptMajorant((_S1693)));
            bool _S1696 = _S1695 > 0.0f;
            collides_0 = _S1696;
        }
        else
        {
            bool _S1697 = any_0(scatter_in_0 > make_float3 (0.0f));
            collides_0 = _S1697;
        }
        if(replay_1)
        {
            layered_0 = 4294967295U == _S1656;
        }
        else
        {
            layered_0 = false;
        }
        if(layered_0)
        {
            layered_0 = _S1649 == 1U;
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
            ended_0 = _S1646;
            min_pdf_2 = 4.294967296e+09f;
            counts_7 = 0U;
            sky_pdf_1 = 0.0f;
            spread_1 = _S1658.spread;
            width_3 = _S1690.width;
            density_11 = 1.0f;
            throughput_3 = _S1663;
            b_6 = 4294967295U;
            path_done_0 = true;
            break;
        }
        bool _S1698 = (&prev_1)->rough;
        if(_S1698)
        {
            layered_0 = !collides_0;
        }
        else
        {
            layered_0 = false;
        }
        (&prev_1)->rough = layered_0;
        uint _S1699 = stream(_S1691.seed, 384U);
        uint tracking_0 = _S1699;
        weight_2 = _S1663;
        glowed_0 = _S1645;
        b_6 = 4294967295U;
        spectral_weight_1 = _S1663;
        density_11 = 1.0f;
        counts_7 = 0U;
        spread_1 = _S1658.spread;
        width_3 = _S1690.width;
        min_pdf_2 = 4.294967296e+09f;
        sky_pdf_1 = 0.0f;
        for(;;)
        {
            if(((&hit_3)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S1644 = int(1);
                break;
            }
            float _S1700 = (&hit_3)->distance;
            if(path_done_0)
            {
                float3  _S1701 = (&ray_3)->origin;
                float3  _S1702 = (&ray_3)->unit_direction;
                float _S1703 = (&hit_3)->distance;
                bool _S1704 = b_6 == 4294967295U;
                uint _S1705 = _slang_select(_S1704, 0U,b_6);
                uint _S1706 = (&prev_1)->lobe;
                uint _S1707 = _slang_select(_S1704, 3U,_S1706);
                float _S1708 = (fcptTrackMedium((_S1693), (_S1701), (_S1702), (_S1703), (&tracking_0), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1705), (_S1707), (_S1704)));
                wavelength_15 = _S1708;
            }
            else
            {
                if(collides_0)
                {
                    uint _S1709 = noiseAddress(_S1691.seed, b_6);
                    Random _S1710 = draw(_S1709, 10U);
                    float _S1711 = 3.0f * _S1710.value;
                    uint _S1712 = (U32_min((uint(_S1711)), (2U)));
                    float _S1713 = - (F32_log((1.0f - (_S1711 - float(_S1712))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S1712);
                    wavelength_15 = _S1713;
                }
                else
                {
                    wavelength_15 = _S1700;
                }
            }
            bool _S1714 = !(wavelength_15 < ((&hit_3)->distance));
            if(_S1714)
            {
                _S1644 = int(1);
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
                float3  _S1715 = pathColor(spectral_weight_1 * glowed_0, _S1663, 0.0f);
                float3  _S1716 = _S1715 / make_float3 (density_11);
                float3  _S1717 = sel_4->glow + _S1716;
                sel_4->glow = _S1717;
            }
            else
            {
            }
            glowed_0 = _S1645;
            uint b_8 = b_6 + 1U;
            bool _S1718 = b_8 > last_b_0;
            if(_S1718)
            {
                passed_0 = true;
            }
            else
            {
                bool _S1719 = withinLimits(counts_7, limits_2);
                passed_0 = !_S1719;
            }
            if(passed_0)
            {
                _S1644 = int(0);
                ended_0 = _S1646;
                wavelength_15 = spread_1;
                threshold_0 = width_3;
                throughput_3 = spectral_weight_1;
                layer_1 = b_8;
                break;
            }
            float3  _S1720 = (&ray_3)->origin + make_float3 (wavelength_15) * (&ray_3)->unit_direction;
            (&ray_3)->origin = _S1720;
            bool _S1721 = !path_done_0;
            if(_S1721)
            {
                float3  _S1722 = flightWeight_0(scatter_in_0, extinction_in_0, wavelength_15, true);
                float3  _S1723 = spectral_weight_1 * _S1722;
                throughput_3 = _S1723;
            }
            else
            {
                float3  _S1724 = spectral_weight_1 * weight_2;
                throughput_3 = _S1724;
            }
            uint _S1725 = stream(_S1691.seed, b_8 + 320U);
            tracking_0 = _S1725;
            weight_2 = _S1663;
            float width_7 = width_3 + spread_1 * wavelength_15;
            float _S1726 = spread_1 + 3.14159274101257324f;
            bool _S1727 = !replay_1;
            if(_S1727)
            {
                diffused_0 = true;
            }
            else
            {
                bool _S1728 = b_8 == _S1656;
                if(_S1728)
                {
                    diffused_0 = _S1721;
                }
                else
                {
                    diffused_0 = false;
                }
            }
            if(diffused_0)
            {
                float3  _S1729 = (&ray_3)->origin;
                float3  _S1730 = (&ray_3)->unit_direction;
                float3  _S1731 = (&ray_3)->unit_direction;
                uint _S1732 = noiseAddress(_S1691.seed, b_8);
                float3  _S1733 = extinction_in_0;
                float3  _S1734 = extinction_in_0;
                uint2  _S1735 = make_uint2 (_S1693);
                float3  _S1736 = (&ray_3)->unit_direction;
                uint _S1737 = arrivalLobe_0(b_8, (&prev_1)->lobe);
                FKHit _S1738 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1739 = _S1738;
                ShadowContext _S1740 = ShadowContext_x24init_0(_S1733, _S1734, _S1735, _S1736, b_8, _S1737, false, wavelength_15, width_7, &_S1739, false);
                ShadowContext _S1741 = _S1740;
                TreeSample _S1742 = sampleLightTree_0(_S1729, _S1730, _S1731, 0.0f, true, _S1732, &_S1741);
                float _S1743 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S1742.dir));
                bool _S1744 = b_8 < last_b_0;
                if(_S1744)
                {
                    turned_1 = (_S1742.density) > 0.0f;
                }
                else
                {
                    turned_1 = false;
                }
                float _S1745 = _slang_select(turned_1, _S1743,0.0f);
                float3  _S1746 = throughput_3 * _S1742.radiance;
                float _S1747 = powerHeuristic(_S1742.density, _S1745);
                float3  _S1748 = pathColor(_S1746 * make_float3 (_S1743 * _S1747), _S1663, 0.0f);
                chain_throughput_1 = _S1748;
            }
            else
            {
                chain_throughput_1 = _S1645;
            }
            if(replay_1)
            {
                turned_1 = b_8 == _S1656;
            }
            else
            {
                turned_1 = false;
            }
            if(turned_1)
            {
                bool _S1749 = _S1649 == 2U;
                if(_S1749)
                {
                    float _S1750 = resamplingTarget(chain_throughput_1);
                    path_done_0 = _S1750 > 0.0f;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    Shift _S1751 = Shift_x24init_0(chain_throughput_1, 1.0f);
                    _S1644 = int(0);
                    ended_0 = _S1751;
                    wavelength_15 = _S1726;
                    threshold_0 = width_7;
                    layer_1 = b_8;
                    break;
                }
                _S1644 = int(0);
                ended_0 = _S1646;
                wavelength_15 = _S1726;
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
                _S1644 = int(0);
                ended_0 = _S1646;
                wavelength_15 = _S1726;
                threshold_0 = width_7;
                layer_1 = b_8;
                break;
            }
            if(_S1727)
            {
                Reservoir candidate_3 = _S1692;
                uint _S1752 = extractBits_0(_S1692.path, 24U, 8U);
                uint _S1753 = insertBits_0(0U, _S1752, 24U, 8U);
                uint _S1754 = extractBits_0(_S1692.path, 10U, 2U);
                bool _S1755 = _S1754 == 1U;
                if(_S1755)
                {
                    float3  _S1756 = safeDivide(chain_throughput_1, _S1645);
                    (&candidate_3)->radiance = _S1756;
                    bool _S1757 = blurs(_S1675, min_pdf_2);
                    uint _S1758 = suffixBounces(counts_7, _S1692.bounces, false, _S1757);
                    (&candidate_3)->bounces = _S1758;
                }
                else
                {
                    uint _S1759 = insertBits_0(_S1753, b_8 + 1U, 5U, 5U);
                    uint _S1760 = insertBits_0(_S1759, 2U, 10U, 2U);
                    (&candidate_3)->path = _S1760;
                }
                Reservoir _S1761 = withEnd(candidate_3, 0U, b_8, chain_throughput_1, counts_7);
                offer(sel_4, _S1761, chain_throughput_1 * make_float3 (scale_5) / make_float3 (density_11));
                float _S1762 = survivalProbability(abs_0(throughput_3), density_11);
                bool _S1763 = b_8 >= last_b_0;
                if(_S1763)
                {
                    passes_0 = true;
                }
                else
                {
                    bool _S1764 = _S1762 < 1.0f;
                    if(_S1764)
                    {
                        uint _S1765 = noiseAddress(_S1691.seed, b_8);
                        Random _S1766 = draw(_S1765, 8U);
                        passes_0 = _S1762 < (_S1766.value);
                    }
                    else
                    {
                        passes_0 = false;
                    }
                }
                if(passes_0)
                {
                    _S1644 = int(0);
                    ended_0 = _S1646;
                    wavelength_15 = _S1726;
                    threshold_0 = width_7;
                    layer_1 = b_8;
                    break;
                }
                float _S1767 = density_11 * _S1762;
                density_11 = _S1767;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S1768 = noiseAddress(_S1691.seed, b_8);
            float3  _S1769 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S1768, &phase_pdf_0);
            (&ray_3)->unit_direction = _S1769;
            uint _S1770 = taken(counts_7, 18U);
            float _S1771 = (F32_min((min_pdf_2), (phase_pdf_0)));
            NEEVertex _S1772 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_3)->origin, _S1645, (&ray_3)->origin);
            nee_vertex_1 = _S1772;
            Vertex _S1773 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_1 = _S1773;
            float _S1774 = (&prev_1)->pdf;
            FKRay _S1775 = ray_3;
            FKHit _S1776 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S1777 = (fcptTraverseInstanceBVH((_S1775), (true), (4.294967296e+09f), (false), (_S1776), (false)));
            hit_3 = _S1777;
            b_6 = b_8;
            spectral_weight_1 = throughput_3;
            counts_7 = _S1770;
            spread_1 = _S1726;
            width_3 = width_7;
            min_pdf_2 = _S1771;
            sky_pdf_1 = _S1774;
        }
        if(_S1644 != int(1))
        {
            spread_1 = wavelength_15;
            width_3 = threshold_0;
            b_6 = layer_1;
            path_done_0 = true;
            break;
        }
        ended_0 = _S1646;
        throughput_3 = spectral_weight_1;
        path_done_0 = false;
        break;
    }
    if(path_done_0)
    {
        return ended_0;
    }
    bool _S1778 = b_6 == 4294967295U;
    bool _S1779 = ((&hit_3)->instance_index) == 4294967295U;
    if(_S1779)
    {
        bool _S1780 = blurs(_S1675, min_pdf_2);
        Reservoir _S1781 = r_9;
        Reservoir _S1782 = chain_1;
        FKRay _S1783 = ray_3;
        Vertex _S1784 = prev_1;
        NEEVertex _S1785 = nee_vertex_1;
        Shift _S1786 = escape_0(&_S1781, replay_1, _S1656, _S1649, _S1647, _S1650, scale_5, strata_1, &_S1782, _S1645, b_6, &_S1783, throughput_3, density_11, &_S1784, &_S1785, sky_pdf_1, _S1663, 0.0f, counts_7, _S1780, sel_4);
        return _S1786;
    }
    FKHit _S1787 = hit_3;
    uint _S1788 = filling_2;
    float3  _S1789 = scatter_in_0;
    float3  _S1790 = extinction_in_0;
    float3  _S1791 = weight_2;
    float3  _S1792 = glowed_0;
    float3  _S1793 = (&ray_3)->origin + make_float3 (_S1787.distance) * (&ray_3)->unit_direction;
    (&ray_3)->origin = _S1793;
    bool _S1794 = (fcptVaryingUsed());
    if(_S1794)
    {
        path_done_0 = _S1788 != 4294967295U;
    }
    else
    {
        path_done_0 = false;
    }
    if(path_done_0)
    {
        bool _S1795 = !replay_1;
        if(_S1795)
        {
            float3  _S1796 = pathColor(throughput_3 * _S1792, _S1663, 0.0f);
            float3  _S1797 = _S1796 / make_float3 (density_11);
            float3  _S1798 = sel_4->glow + _S1797;
            sel_4->glow = _S1798;
        }
        else
        {
        }
        float3  _S1799 = throughput_3 * _S1791;
        throughput_3 = _S1799;
    }
    else
    {
        bool _S1800 = any_0(_S1790 > _S1645);
        if(_S1800)
        {
            float3  _S1801 = flightWeight_0(_S1789, _S1790, _S1787.distance, false);
            float3  _S1802 = throughput_3 * _S1801;
            throughput_3 = _S1802;
        }
        else
        {
        }
    }
    float width_8 = width_3 + spread_1 * _S1787.distance;
    float2  _S1803 = (&dom_4)->raster;
    uint _S1804 = b_6 + 1U;
    path_done_0 = false;
    float2  raster_1 = _S1803;
    layered_0 = false;
    viewed_0 = _S1778;
    b_6 = _S1804;
    width_3 = width_8;
    layer_1 = 0U;
    passed_0 = false;
    wavelength_15 = 0.0f;
    threshold_0 = 0.0f;
    diffused_0 = false;
    spectral_weight_1 = _S1663;
    uint strata_2 = strata_1;
    turned_1 = false;
    is_inside_5 = false;
    chain_throughput_1 = _S1645;
    float3  reconnection_0 = _S1645;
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
                bool _S1805 = regenerating_0(sel_4->sums);
                collides_0 = !_S1805;
            }
            if(collides_0)
            {
                passed_1 = true;
            }
            else
            {
                bool _S1806 = nextPath_0(sel_4, scale_5, _S1645, &r_9, &dom_4);
                passed_1 = !_S1806;
            }
            if(passed_1)
            {
                break;
            }
            Domain _S1807 = dom_4;
            Reservoir _S1808 = r_9;
            float3  _S1809 = _S1807.x1 - _S1807.x0;
            float3  _S1810 = ((((_S1809)) * make_float3(rnorm3df(((_S1809)).x, ((_S1809)).y, ((_S1809)).z))));
            FKRay _S1811 = Ray_x24init_0(_S1807.x1, _S1810);
            ray_3 = _S1811;
            hit_3 = _S1807.hit;
            scatter_in_0 = _S1645;
            weight_2 = _S1663;
            glowed_0 = _S1645;
            extinction_in_0 = _S1645;
            g_in_0 = 0.0f;
            filling_2 = 4294967295U;
            float width_10 = _S1807.width + _S1807.spread * length_0(_S1809);
            nee_vertex_1 = _S1664;
            prev_1 = _S1665;
            Reservoir _S1812 = (Reservoir{});
            chain_1 = _S1812;
            (&chain_1)->seed = _S1808.seed;
            uint _S1813 = extractBits_0(_S1808.path, 24U, 8U);
            uint strata_3 = insertBits_0(0U, _S1813, 24U, 8U);
            (&chain_1)->path = strata_3;
            (&ray_3)->origin = (&dom_4)->x0;
            float _S1814 = length_0((&dom_4)->x1 - (&dom_4)->x0);
            (&hit_3)->distance = _S1814;
            Domain _S1815 = dom_4;
            FKHit _S1816 = hit_3;
            uint _S1817 = filling_2;
            float3  _S1818 = scatter_in_0;
            float3  _S1819 = extinction_in_0;
            float3  _S1820 = weight_2;
            float3  _S1821 = glowed_0;
            float3  _S1822 = (&ray_3)->origin + make_float3 (_S1816.distance) * (&ray_3)->unit_direction;
            (&ray_3)->origin = _S1822;
            bool _S1823 = (fcptVaryingUsed());
            if(_S1823)
            {
                turned_2 = _S1817 != 4294967295U;
            }
            else
            {
                turned_2 = false;
            }
            if(turned_2)
            {
                bool _S1824 = !replay_1;
                if(_S1824)
                {
                    float3  _S1825 = pathColor(_S1821, _S1663, 0.0f);
                    float3  _S1826 = sel_4->glow + _S1825;
                    sel_4->glow = _S1826;
                }
                else
                {
                }
                throughput_4 = _S1820;
            }
            else
            {
                bool _S1827 = any_0(_S1819 > _S1645);
                if(_S1827)
                {
                    float3  _S1828 = flightWeight_0(_S1818, _S1819, _S1816.distance, false);
                    throughput_4 = _S1828;
                }
                else
                {
                    throughput_4 = _S1663;
                }
            }
            float width_11 = _S1815.width + _S1807.spread * _S1816.distance;
            float2  _S1829 = (&dom_4)->raster;
            uint _S1830 = (fcptMaxBounces());
            bool _S1831 = !sel_4->sums;
            if(_S1831)
            {
                uint _S1832 = (U32_min((_S1830), (30U)));
                b_9 = _S1832;
            }
            else
            {
                b_9 = _S1830;
            }
            uint _S1833 = b_9;
            raster_2 = _S1829;
            b_9 = 0U;
            last_b_1 = _S1833;
            width_9 = width_11;
            layer_2 = 0U;
            passed_1 = false;
            wavelength_16 = 0.0f;
            threshold_1 = 0.0f;
            turned_2 = false;
            is_inside_6 = false;
            layered_1 = false;
            spectral_weight_2 = _S1663;
            min_pdf_4 = 4.294967296e+09f;
            diffused_1 = false;
            counts_9 = 0U;
            density_13 = 1.0f;
            strata_2 = strata_3;
            chain_throughput_2 = _S1645;
            reconnection_1 = _S1645;
            viewed_1 = true;
            sky_pdf_3 = 0.0f;
            spread_4 = _S1807.spread;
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
        float2  _S1834 = make_float2 (-1.0f);
        bool _S1835 = (fcptLampsUsed());
        if(_S1835)
        {
            collides_0 = ((&hit_3)->is_point_light) == 1U;
        }
        else
        {
            collides_0 = false;
        }
        bool _S1836;
        if(replay_1)
        {
            _S1836 = b_9 == _S1647;
        }
        else
        {
            _S1836 = false;
        }
        bool _S1837;
        if(_S1836)
        {
            bool _S1838 = _S1650 == 4U;
            uint _S1839 = _slang_select(_S1838, 1U,0U);
            uint _S1840 = _S1647 + _S1839;
            bool _S1841 = _S1650 == 1U;
            if(_S1841)
            {
                _S1837 = true;
            }
            else
            {
                _S1837 = _S1650 == 2U;
            }
            uint _S1842 = _slang_select(_S1837, 1U,0U);
            _S1837 = _S1840 > (last_b_1 + _S1842);
        }
        else
        {
            _S1837 = false;
        }
        if(_S1837)
        {
            return _S1646;
        }
        bool _S1843;
        if(replay_1)
        {
            _S1843 = _S1649 == 1U;
        }
        else
        {
            _S1843 = false;
        }
        bool _S1844;
        if(_S1843)
        {
            _S1844 = b_9 == _S1648;
        }
        else
        {
            _S1844 = false;
        }
        bool _S1845;
        if(_S1844)
        {
            bool _S1846 = ((&hit_3)->instance_index) != (_S1657.instance_index);
            if(_S1846)
            {
                _S1845 = true;
            }
            else
            {
                _S1845 = ((&hit_3)->triangle_index) != (_S1657.triangle_index);
            }
        }
        else
        {
            _S1845 = false;
        }
        if(_S1845)
        {
            return _S1646;
        }
        FKMedium _S1847 = Medium_x24init_0(_S1645, _S1645, 0.0f);
        BSDFMaterial _S1848 = Material_x24init_0(_S1645, _S1645, 0.0f, 0.0f, 0.0f, 0.0f, _S1645, _S1663, 1.0f, _S1645, _S1645, 0.5f, 0.0f, 0.0f, _S1645, 0.0f, _S1645, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1663, _S1645);
        FKMedium _S1849 = _S1847;
        FKSurface _S1850 = Surface_x24init_0(_S1645, _S1645, 0.0f, &_S1848, false, 0U, 1.0f, false, &_S1849, 4294967295U, _S1645, 0U, 0U);
        FKSurface surface_11 = _S1850;
        bool _S1851 = !collides_0;
        bool scatter_2;
        bool is_inside_7;
        float3  throughput_5;
        float3  front_n_0;
        float geometry_density_0;
        if(_S1851)
        {
            uint _S1852 = noiseAddress((&r_9)->seed, b_9);
            uint _S1853 = arrivalLobe_0(b_9, (&prev_1)->lobe);
            FKSurface _S1854 = (fcptSurfaceAtPath((hit_3), ((&ray_3)->origin), (_S1852), (width_9), (layer_2), (b_9), (_S1853), ((&ray_3)->unit_direction), (raster_2)));
            surface_11 = _S1854;
            float3  _S1855 = (&(&surface_11)->material)->emissive;
            float3  _S1856 = _slang_select(passed_1, _S1645,_S1855);
            (&(&surface_11)->material)->emissive = _S1856;
            uint _S1857 = noiseAddress((&r_9)->seed, b_9);
            Random _S1858 = draw(_S1857, 9U);
            FKSurface _S1859 = surface_11;
            FKSurface _S1860 = uncovered_0(&_S1859, _S1858.value);
            surface_11 = _S1860;
            float3  _S1861 = (&surface_11)->smooth_n;
            float _S1862 = facingSign((&(&surface_11)->material)->transmission, (&surface_11)->geometry_n, (&ray_3)->unit_direction);
            bool _S1863 = _S1862 < 0.0f;
            bool _S1864 = ((&(&surface_11)->material)->transmission) > 0.0f;
            if(_S1864)
            {
                bool _S1865 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                scatter_2 = _S1865;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1866 = surface_11;
            FKSurface _S1867 = facingRay_0(&_S1866, (&ray_3)->unit_direction);
            surface_11 = _S1867;
            if(passed_1)
            {
                bool _S1868 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                is_inside_7 = _S1868;
            }
            else
            {
                is_inside_7 = scatter_2;
            }
            if(is_inside_7)
            {
                float _S1869 = (&hit_3)->distance;
                float3  _S1870 = (&(&surface_11)->material)->absorption;
                float _S1871 = upsample((&(&surface_11)->material)->absorption, wavelength_16);
                float3  _S1872 = make_float3 (_S1871);
                bool _S1873 = wavelength_16 > 0.0f;
                float3  _S1874 = _slang_select(_S1873, _S1872,_S1870);
                float3  _S1875 = beerLambert(_S1869, _S1874);
                float3  _S1876 = throughput_4 * _S1875;
                throughput_5 = _S1876;
            }
            else
            {
                throughput_5 = throughput_4;
            }
            bool _S1877 = !(&surface_11)->skip;
            float geometry_density_1 = (F32_abs((dot_0((&surface_11)->geometry_n, (&ray_3)->unit_direction)))) / ((&hit_3)->distance * (&hit_3)->distance);
            bool _S1878 = b_9 == _S1804;
            if(_S1878)
            {
                float _S1879 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1879;
            }
            else
            {
                geometry_density_0 = threshold_1;
            }
            float _S1880 = geometry_density_0;
            scatter_2 = _S1877;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S1880;
            front_n_0 = _S1861;
            turned_1 = _S1863;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            threshold_0 = threshold_1;
            throughput_5 = throughput_4;
            front_n_0 = _S1645;
            turned_1 = turned_2;
            is_inside_7 = is_inside_6;
        }
        bool _S1881;
        if(scatter_2)
        {
            _S1881 = (&prev_1)->rough;
        }
        else
        {
            _S1881 = false;
        }
        bool _S1882;
        if(_S1881)
        {
            _S1882 = ((&prev_1)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S1882 = false;
        }
        bool _S1883;
        if(_S1882)
        {
            _S1883 = !layered_1;
        }
        else
        {
            _S1883 = false;
        }
        float _S1884 = dot_0((&surface_11)->smooth_n, - (&ray_3)->unit_direction);
        bool _S1885 = (fcptDispersionUsed());
        bool _S1886;
        if(_S1885)
        {
            _S1886 = wavelength_16 == 0.0f;
        }
        else
        {
            _S1886 = false;
        }
        bool _S1887;
        if(_S1886)
        {
            _S1887 = scatter_2;
        }
        else
        {
            _S1887 = false;
        }
        bool _S1888;
        if(_S1887)
        {
            bool _S1889 = dispersive((&surface_11)->material);
            _S1888 = _S1889;
        }
        else
        {
            _S1888 = false;
        }
        float3  throughput_6;
        if(_S1888)
        {
            uint _S1890 = stream((&r_9)->seed, 512U);
            Random _S1891 = pcg(_S1890);
            uint _S1892 = extractBits_0((&r_9)->path, 25U, 7U);
            float _S1893 = (float(_S1892) + _S1891.value) / 128.0f;
            uint _S1894 = extractBits_0((&r_9)->path, 24U, 1U);
            bool _S1895 = _S1894 == 1U;
            float _S1896 = _slang_select(_S1895, _S1893,_S1891.value);
            float2  _S1897 = sampleWavelength(_S1896);
            float wavelength_17 = _S1897.x;
            float3  _S1898 = wavelengthWeights(wavelength_17);
            float3  _S1899 = _S1898 / make_float3 (_S1897.y);
            float _S1900 = upsample(throughput_5, wavelength_17);
            float3  _S1901 = make_float3 (_S1900);
            float _S1902 = upsample(scatter_in_0, wavelength_17);
            float3  _S1903 = make_float3 (_S1902);
            scatter_in_0 = _S1903;
            float _S1904 = upsample(extinction_in_0, wavelength_17);
            float3  _S1905 = make_float3 (_S1904);
            extinction_in_0 = _S1905;
            wavelength_15 = wavelength_17;
            throughput_6 = _S1901;
            spectral_weight_1 = _S1899;
        }
        else
        {
            wavelength_15 = wavelength_16;
            throughput_6 = throughput_5;
            spectral_weight_1 = spectral_weight_2;
        }
        float _S1906 = blurOf(_S1675, min_pdf_4);
        BSDFMaterial _S1907 = blurred((&surface_11)->material, _S1906);
        (&surface_11)->material = _S1907;
        uint _S1908 = _slang_select(diffused_1, _S1681,0U);
        BSDFMaterial material_32 = pathMaterial((&surface_11)->material, wavelength_15);
        bool _S1909 = (fcptHairUsed());
        bool _S1910;
        if(_S1909)
        {
            _S1910 = (dot_0((&surface_11)->hair, (&surface_11)->hair)) > 0.0f;
        }
        else
        {
            _S1910 = false;
        }
        bool _S1911;
        if(_S1910)
        {
            _S1911 = true;
        }
        else
        {
            BSDFMaterial _S1912 = material_32;
            bool _S1913 = isTranslucent_0(&_S1912);
            _S1911 = _S1913;
        }
        bool _S1914;
        if(_S1911)
        {
            _S1914 = true;
        }
        else
        {
            bool _S1915 = (material_32.transmission) > 0.0f;
            if(_S1915)
            {
                uint _S1916 = (fcptLayers((hit_3)));
                _S1914 = _S1916 == 1U;
            }
            else
            {
                _S1914 = false;
            }
        }
        float2  _S1917 = wavelengthEta(material_32, _S1884, wavelength_15);
        Facets facets_7;
        if(_S1910)
        {
            Facets _S1918 = Facets_x24init_0(_S1645, _S1645);
            facets_7 = _S1918;
        }
        else
        {
            Facets _S1919 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_32, (&surface_11)->random_state);
            facets_7 = _S1919;
        }
        bool _S1920 = ((&surface_11)->closure_count) >= 2U;
        bool _S1921 = b_9 <= last_b_1;
        bool _S1922;
        if(_S1921)
        {
            bool _S1923 = withinLimits(counts_9, limits_2);
            _S1922 = _S1923;
        }
        else
        {
            _S1922 = false;
        }
        bool _S1924 = !_S1922;
        bool _S1925;
        if(_S1924)
        {
            _S1925 = b_9 < 30U;
        }
        else
        {
            _S1925 = false;
        }
        bool _S1926;
        if(_S1925)
        {
            uint _S1927 = extractBits_0(counts_9, 24U, 5U);
            uint _S1928 = extractBits_0(limits_2, 24U, 5U);
            _S1926 = _S1927 <= _S1928;
        }
        else
        {
            _S1926 = false;
        }
        bool nee_1;
        if(scatter_2)
        {
            nee_1 = _S1922;
        }
        else
        {
            nee_1 = false;
        }
        bool _S1929;
        if(nee_1)
        {
            _S1929 = _S1920;
        }
        else
        {
            _S1929 = false;
        }
        bool nee_2;
        if(_S1929)
        {
            bool _S1930 = closuresNEE((&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1906, _S1884, _S1917.x, _S1917.y);
            nee_2 = _S1930;
        }
        else
        {
            if(nee_1)
            {
                bool _S1931 = neeDecision(material_32, _S1884, _S1917.x, _S1917.y);
                nee_2 = _S1931;
            }
            else
            {
                nee_2 = nee_1;
            }
        }
        bool _S1932;
        if(passed_1)
        {
            _S1932 = true;
        }
        else
        {
            _S1932 = layer_2 != 0U;
        }
        bool nee_3;
        if(_S1932)
        {
            nee_3 = false;
        }
        else
        {
            nee_3 = nee_2;
        }
        float3  _S1933 = emitted_0(material_32.emissive, (&ray_3)->unit_direction, front_n_0);
        float3  emission_0;
        if(collides_0)
        {
            uint _S1934 = arrivalLobe_0(b_9, (&prev_1)->lobe);
            float3  _S1935 = (fcptCalculatePointLightContrib(((&hit_3)->instance_index), ((&ray_3)->unit_direction), (b_9), (_S1934), ((&hit_3)->distance)));
            emission_0 = _S1935;
        }
        else
        {
            emission_0 = _S1933;
        }
        bool _S1936 = !replay_1;
        bool _S1937;
        if(_S1936)
        {
            _S1937 = true;
        }
        else
        {
            _S1937 = b_9 >= _S1656;
        }
        bool _S1938;
        if(_S1937)
        {
            float _S1939 = rgb_to_greyscale(emission_0);
            _S1938 = _S1939 > 0.0f;
        }
        else
        {
            _S1938 = false;
        }
        float3  emission_1;
        if(_S1938)
        {
            NEEVertex _S1940 = nee_vertex_1;
            FKHit _S1941 = hit_3;
            float _S1942 = emissionWeight_0(&_S1940, &_S1941, (&ray_3)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1942);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1943;
        if(replay_1)
        {
            _S1943 = _S1649 == 1U;
        }
        else
        {
            _S1943 = false;
        }
        bool _S1944;
        if(_S1943)
        {
            _S1944 = b_9 > _S1648;
        }
        else
        {
            _S1944 = false;
        }
        bool _S1945;
        if(_S1944)
        {
            _S1945 = b_9 == _S1647;
        }
        else
        {
            _S1945 = false;
        }
        bool _S1946;
        if(_S1945)
        {
            bool _S1947 = _S1650 == 1U;
            if(_S1947)
            {
                _S1946 = true;
            }
            else
            {
                _S1946 = _S1650 == 2U;
            }
        }
        else
        {
            _S1946 = false;
        }
        if(_S1946)
        {
            bool _S1948 = collides_0 != (_S1650 == 2U);
            if(_S1948)
            {
                return _S1646;
            }
            float3  _S1949 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
            return Shift_x24init_0(_S1949 / make_float3 ((&r_9)->jac), density_13 / (&r_9)->jac);
        }
        uint _S1950 = extractBits_0((&chain_1)->path, 10U, 2U);
        bool _S1951 = _S1950 == 1U;
        Reservoir here_0 = chain_1;
        uint _S1952 = insertBits_0(strata_2, b_9, 5U, 5U);
        uint _S1953 = insertBits_0(_S1952, 1U, 10U, 2U);
        uint _S1954 = insertBits_0(_S1953, (&prev_1)->lobe, 15U, 3U);
        bool _S1955 = (&prev_1)->inside;
        uint _S1956 = _slang_select(_S1955, 1U,0U);
        uint _S1957 = insertBits_0(_S1954, _S1956, 22U, 1U);
        (&here_0)->path = _S1957;
        uint _S1958 = (&here_0)->path;
        bool _S1959 = wavelength_15 > 0.0f;
        uint _S1960 = _slang_select(_S1959, 1U,0U);
        uint _S1961 = insertBits_0(_S1958, _S1960, 23U, 1U);
        (&here_0)->path = _S1961;
        float _S1962 = (&prev_1)->pdf * geometry_density_0;
        (&here_0)->jac = _S1962;
        fcptWithReservoirHit((&here_0), (&hit_3));
        bool _S1963;
        if(replay_1)
        {
            _S1963 = _S1649 == 1U;
        }
        else
        {
            _S1963 = false;
        }
        bool _S1964;
        if(_S1963)
        {
            _S1964 = b_9 == _S1648;
        }
        else
        {
            _S1964 = false;
        }
        bool _S1965 = b_9 == _S1656;
        bool _S1966;
        if(_S1965)
        {
            bool _S1967 = !scatter_2;
            if(_S1967)
            {
                _S1966 = true;
            }
            else
            {
                bool _S1968 = _S1649 != 1U;
                if(_S1968)
                {
                    _S1966 = _S1649 != 3U;
                }
                else
                {
                    _S1966 = false;
                }
            }
        }
        else
        {
            _S1966 = false;
        }
        bool _S1969;
        if(_S1966)
        {
            _S1969 = _S1649 == 2U;
        }
        else
        {
            _S1969 = false;
        }
        bool _S1970;
        if(_S1969)
        {
            _S1970 = !_S1883;
        }
        else
        {
            _S1970 = false;
        }
        bool _S1971;
        if(_S1970)
        {
            _S1971 = _S1650 != 4U;
        }
        else
        {
            _S1971 = false;
        }
        bool _S1972 = _S1648 == _S1647;
        bool _S1973;
        if(_S1972)
        {
            _S1973 = _S1650 == 0U;
        }
        else
        {
            _S1973 = false;
        }
        bool _S1974;
        if(_S1973)
        {
            _S1974 = ((&hit_3)->instance_index) == (_S1657.instance_index);
        }
        else
        {
            _S1974 = false;
        }
        bool _S1975;
        if(_S1974)
        {
            _S1975 = ((&hit_3)->triangle_index) == (_S1657.triangle_index);
        }
        else
        {
            _S1975 = false;
        }
        bool _S1976;
        if(_S1975)
        {
            _S1976 = _S1883;
        }
        else
        {
            _S1976 = false;
        }
        bool _S1977 = _slang_select(_S1964, _S1976,_S1971);
        bool _S1978;
        if(nee_3)
        {
            _S1978 = _slang_select(replay_1, _S1977,scatter_2);
        }
        else
        {
            _S1978 = false;
        }
        TreeSample _S1979 = TreeSample_x24init_0(_S1645, _S1645, 0.0f, 0U);
        uint2  _S1980 = make_uint2 (0U);
        float2  _S1981 = make_float2 (0.0f);
        FKHit _S1982 = Hit_x24init_0(_S1981, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1983 = _S1982;
        ShadowContext _S1984 = ShadowContext_x24init_0(_S1645, _S1645, _S1980, _S1645, 0U, 0U, false, 0.0f, 0.0f, &_S1983, false);
        bool _S1985;
        if(nee_3)
        {
            _S1985 = _S1937;
        }
        else
        {
            _S1985 = false;
        }
        ShadowContext context_5;
        if(_S1985)
        {
            uint _S1986 = arrivalLobe_0(b_9, (&prev_1)->lobe);
            FKMedium _S1987 = (fcptOutsideMedium((hit_3)));
            FKSurface _S1988 = surface_11;
            FKHit _S1989 = hit_3;
            FKMedium _S1990 = _S1987;
            ShadowContext _S1991 = shadowContext_0(&_S1988, turned_1, extinction_in_0, filling_2, (&ray_3)->unit_direction, b_9, _S1986, (&hit_3)->distance, width_9, &_S1989, _S1910, &_S1990);
            context_5 = _S1991;
        }
        else
        {
            context_5 = _S1984;
        }
        float3  lit_0;
        TreeSample light_4;
        if(_S1978)
        {
            float3  light_n_0 = (&surface_11)->smooth_n;
            float3  _S1992 = _slang_select(_S1910, _S1645,light_n_0);
            uint _S1993 = noiseAddress((&r_9)->seed, b_9);
            ShadowContext _S1994 = context_5;
            TreeSample _S1995 = sampleLightTree_0((&ray_3)->origin, _S1992, (&surface_11)->geometry_n, (&surface_11)->geometry_offset, _S1914, _S1993, &_S1994);
            bool _S1996 = any_0((_S1995.radiance) != _S1645);
            if(_S1996)
            {
                bool _S1997 = b_9 < last_b_1;
                if(_S1910)
                {
                    FKSurface _S1998 = surface_11;
                    TreeSample _S1999 = _S1995;
                    float3  _S2000 = hairLight_0(&_S1998, (&ray_3)->unit_direction, &_S1999, _S1997);
                    lit_0 = _S2000;
                }
                else
                {
                    if(_S1920)
                    {
                        TreeSample _S2001 = _S1995;
                        FKSurface _S2002 = surface_11;
                        float3  _S2003 = closuresLight_0((&ray_3)->unit_direction, &_S2001, &_S2002, wavelength_15, _S1906, _S1908, _S1917, _S1997);
                        lit_0 = _S2003;
                    }
                    else
                    {
                        float _S2004 = _S1917.x;
                        float _S2005 = _S1917.y;
                        TreeSample _S2006 = _S1995;
                        BSDFMaterial _S2007 = material_32;
                        Facets _S2008 = facets_7;
                        float3  _S2009 = lightBSDF_0((&ray_3)->unit_direction, &_S2006, (&surface_11)->smooth_n, (&surface_11)->geometry_n, &_S2007, _S2004, _S2005, _S1997, &_S2008, _S1908);
                        lit_0 = _S2009;
                    }
                }
            }
            else
            {
                lit_0 = _S1645;
            }
            light_4 = _S1995;
        }
        else
        {
            light_4 = _S1979;
            lit_0 = _S1645;
        }
        bool _S2010;
        bool viewed_2;
        bool _S2011;
        bool refracted_9;
        bool _S2012;
        bool _S2013;
        float3  throughput_7;
        float density_14;
        if(_S1964)
        {
            bool _S2014 = !_S1883;
            if(_S2014)
            {
                return _S1646;
            }
            uint _S2015 = extractBits_0((&r_9)->path, 23U, 1U);
            bool _S2016 = _S1959 != (_S2015 == 1U);
            if(_S2016)
            {
                return _S1646;
            }
            float3  throughput_8 = throughput_6 * make_float3 (geometry_density_0);
            float density_15 = density_13 * geometry_density_0;
            if(_S1972)
            {
                _S2010 = _S1650 == 1U;
            }
            else
            {
                _S2010 = false;
            }
            if(_S2010)
            {
                float3  _S2017 = pathColor(throughput_8 * emission_1, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S2017 / make_float3 ((&r_9)->jac), density_15 / (&r_9)->jac);
            }
            if(_S1972)
            {
                viewed_2 = _S1650 == 0U;
            }
            else
            {
                viewed_2 = false;
            }
            if(viewed_2)
            {
                bool _S2018 = !nee_3;
                if(_S2018)
                {
                    path_done_0 = true;
                }
                else
                {
                    float _S2019 = rgb_to_greyscale(light_4.radiance);
                    path_done_0 = !(_S2019 > 0.0f);
                }
                if(path_done_0)
                {
                    return _S1646;
                }
                float3  _S2020 = pathColor(throughput_8 * lit_0, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S2020 / make_float3 ((&r_9)->jac), density_15 / (&r_9)->jac);
            }
            if(_S1972)
            {
                _S2011 = _S1650 == 4U;
            }
            else
            {
                _S2011 = false;
            }
            if(_S2011)
            {
                bool _S2021 = !nee_3;
                if(_S2021)
                {
                    return _S1646;
                }
                if(_S1910)
                {
                    Facets _S2022 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_32, (&surface_11)->random_state);
                    facets_7 = _S2022;
                }
                if(_S1920)
                {
                    float _S2023 = _S1917.x;
                    float _S2024 = _S1917.y;
                    float _S2025 = environmentPdf_0((&r_9)->dir);
                    float3  _S2026 = closuresSky_0((&ray_3)->unit_direction, (&r_9)->dir, (&surface_11)->smooth_n, (&surface_11)->geometry_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1906, _S1908, _S2023, _S2024, is_inside_7, (&surface_11)->random_state, _S2025, b_9 + 1U);
                    float3  _S2027 = pathColor(throughput_8 * (_S2026 * (&r_9)->radiance), spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2027 / make_float3 ((&r_9)->jac), density_15 / (&r_9)->jac);
                }
                bool _S2028 = (fcptWorldReadsPath());
                if(_S2028)
                {
                    float _S2029 = environmentPdf_0((&r_9)->dir);
                    FKSurface _S2030 = surface_11;
                    BSDFMaterial _S2031 = material_32;
                    Facets _S2032 = facets_7;
                    FixedArray<float3 , 6>  terms_6;
                    FixedArray<float, 6>  pdfs_8;
                    float3  _S2033 = skyLobes_0((&ray_3)->unit_direction, (&r_9)->dir, &_S2030, &_S2031, _S1917, is_inside_7, &_S2032, _S2029, _S1908, &terms_6, &pdfs_8);
                    uint _S2034 = b_9 + 1U;
                    FixedArray<float3 , 6>  _S2035 = terms_6;
                    FixedArray<float, 6>  _S2036 = pdfs_8;
                    float3  _S2037 = skyColor_0((&r_9)->dir, &_S2035, &_S2036, _S2034);
                    float3  _S2038 = pathColor(throughput_8 * (_S2037 * (&r_9)->radiance), spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2038 / make_float3 ((&r_9)->jac), density_15 / (&r_9)->jac);
                }
                float _S2039 = environmentPdf_0((&r_9)->dir);
                FKSurface _S2040 = surface_11;
                BSDFMaterial _S2041 = material_32;
                Facets _S2042 = facets_7;
                FixedArray<float3 , 6>  terms_7;
                FixedArray<float, 6>  pdfs_9;
                float3  _S2043 = skyLobes_0((&ray_3)->unit_direction, (&r_9)->dir, &_S2040, &_S2041, _S1917, is_inside_7, &_S2042, _S2039, _S1908, &terms_7, &pdfs_9);
                float3  _S2044 = pathColor(throughput_8 * _S2043 * (&r_9)->radiance, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S2044 / make_float3 ((&r_9)->jac), density_15 / (&r_9)->jac);
            }
            uint _S2045 = extractBits_0((&r_9)->path, 21U, 1U);
            bool _S2046 = nee_3 != (_S2045 == 1U);
            if(_S2046)
            {
                return _S1646;
            }
            throughput_7 = throughput_8;
            density_14 = density_15;
        }
        else
        {
            if(replay_1)
            {
                _S2010 = _S1965;
            }
            else
            {
                _S2010 = false;
            }
            if(_S2010)
            {
                bool _S2047 = !scatter_2;
                if(_S2047)
                {
                    viewed_2 = true;
                }
                else
                {
                    bool _S2048 = _S1649 != 1U;
                    if(_S2048)
                    {
                        viewed_2 = _S1649 != 3U;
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
                bool _S2049 = _S1649 == 2U;
                if(_S2049)
                {
                    path_done_0 = nee_3;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    path_done_0 = !_S1883;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    path_done_0 = _S1650 == 4U;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    if(_S1910)
                    {
                        return _S1646;
                    }
                    uint _S2050 = noiseAddress((&r_9)->seed, b_9);
                    FKRay _S2051 = ray_3;
                    FKSurface _S2052 = surface_11;
                    Facets _S2053 = facets_7;
                    ShadowContext _S2054 = context_5;
                    SkySample _S2055 = sampleSky_0(&_S2051, &_S2052, wavelength_15, _S1906, _S1908, _S1917, is_inside_7, _S2050, &_S2053, &_S2054);
                    float3  _S2056 = pathColor(throughput_6 * _S2055.color, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2056, 1.0f);
                }
                if(_S2049)
                {
                    path_done_0 = nee_3;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    path_done_0 = !_S1883;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    float _S2057 = rgb_to_greyscale(light_4.radiance);
                    bool _S2058 = !(_S2057 > 0.0f);
                    if(_S2058)
                    {
                        return _S1646;
                    }
                    float3  _S2059 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2059, 1.0f);
                }
                if(_S1655)
                {
                    path_done_0 = _S1650 == 2U;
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
                    float3  _S2060 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2060, 1.0f);
                }
                if(_S1655)
                {
                    path_done_0 = _S1650 == 1U;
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
                    path_done_0 = !_S1883;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    float3  _S2061 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2061, 1.0f);
                }
                return _S1646;
            }
            else
            {
                if(_S1936)
                {
                    _S2011 = scatter_2;
                }
                else
                {
                    _S2011 = false;
                }
                if(_S2011)
                {
                    bool _S2062 = b_9 > 0U;
                    if(_S2062)
                    {
                        Reservoir candidate_4 = chain_1;
                        if(_S1951)
                        {
                            float3  _S2063 = safeDivide(throughput_6 * emission_1, chain_throughput_2);
                            (&candidate_4)->radiance = _S2063;
                        }
                        else
                        {
                            if(_S1883)
                            {
                                candidate_4 = here_0;
                            }
                        }
                        float3  _S2064 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                        Reservoir _S2065 = withEnd(candidate_4, 1U, b_9, _S2064, counts_9);
                        offer(sel_4, _S2065, _S2064 * make_float3 (scale_5) / make_float3 (density_13));
                    }
                    else
                    {
                        float3  _S2066 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                        float3  _S2067 = clampContribution(_S2066, sel_4->clamps.x / scale_5);
                        float3  _S2068 = sel_4->glow + _S2067;
                        sel_4->glow = _S2068;
                    }
                    if(nee_3)
                    {
                        float3  _S2069 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_15);
                        Reservoir candidate_5 = chain_1;
                        if(_S1951)
                        {
                            float3  _S2070 = safeDivide(_S2069, chain_throughput_2);
                            (&candidate_5)->radiance = _S2070;
                            bool _S2071 = blurs(_S1675, min_pdf_4);
                            uint _S2072 = suffixBounces(counts_9, (&chain_1)->bounces, false, _S2071);
                            (&candidate_5)->bounces = _S2072;
                        }
                        else
                        {
                            if(_S1883)
                            {
                                candidate_5 = here_0;
                                uint _S2073 = insertBits_0((&candidate_5)->path, 1U, 21U, 1U);
                                (&candidate_5)->path = _S2073;
                                (&candidate_5)->dir = light_4.dir;
                                (&candidate_5)->radiance = light_4.radiance;
                            }
                            else
                            {
                                uint _S2074 = insertBits_0(strata_2, b_9 + 1U, 5U, 5U);
                                uint _S2075 = insertBits_0(_S2074, 2U, 10U, 2U);
                                (&candidate_5)->path = _S2075;
                            }
                        }
                        Reservoir _S2076 = withEnd(candidate_5, 0U, b_9, _S2069, counts_9);
                        offer(sel_4, _S2076, _S2069 * make_float3 (scale_5) / make_float3 (density_13));
                    }
                    if(nee_3)
                    {
                        refracted_9 = !_S1910;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        bool _S2077 = environmentMapped_0();
                        _S2012 = _S2077;
                    }
                    else
                    {
                        _S2012 = false;
                    }
                    if(_S2012)
                    {
                        _S2013 = b_9 < last_b_1;
                    }
                    else
                    {
                        _S2013 = false;
                    }
                    if(_S2013)
                    {
                        uint _S2078 = noiseAddress((&r_9)->seed, b_9);
                        FKRay _S2079 = ray_3;
                        FKSurface _S2080 = surface_11;
                        Facets _S2081 = facets_7;
                        ShadowContext _S2082 = context_5;
                        SkySample _S2083 = sampleSky_0(&_S2079, &_S2080, wavelength_15, _S1906, _S1908, _S1917, is_inside_7, _S2078, &_S2081, &_S2082);
                        float3  _S2084 = pathColor(throughput_6 * _S2083.color, spectral_weight_1, wavelength_15);
                        Reservoir candidate_6 = chain_1;
                        if(_S1951)
                        {
                            float3  _S2085 = safeDivide(_S2084, chain_throughput_2);
                            (&candidate_6)->radiance = _S2085;
                            bool _S2086 = blurs(_S1675, min_pdf_4);
                            uint _S2087 = suffixBounces(counts_9, (&chain_1)->bounces, false, _S2086);
                            (&candidate_6)->bounces = _S2087;
                        }
                        else
                        {
                            if(_S1883)
                            {
                                candidate_6 = here_0;
                                uint _S2088 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S2088;
                                (&candidate_6)->dir = _S2083.dir;
                                (&candidate_6)->radiance = _S2083.radiance;
                            }
                            else
                            {
                                uint _S2089 = insertBits_0(strata_2, b_9 + 1U, 5U, 5U);
                                uint _S2090 = insertBits_0(_S2089, 2U, 10U, 2U);
                                (&candidate_6)->path = _S2090;
                            }
                        }
                        Reservoir _S2091 = withEnd(candidate_6, 4U, b_9, _S2084, counts_9);
                        offer(sel_4, _S2091, _S2084 * make_float3 (scale_5) / make_float3 (density_13));
                    }
                }
            }
            throughput_7 = throughput_6;
            density_14 = density_13;
        }
        if(scatter_2)
        {
            if(_S1922)
            {
                _S2010 = true;
            }
            else
            {
                _S2010 = _S1926;
            }
        }
        else
        {
            _S2010 = false;
        }
        uint last_b_2;
        uint counts_10;
        uint b_10;
        bool wrong_side_0;
        bool _S2092;
        bool last_0;
        bool _S2093;
        bool _S2094;
        bool straight_0;
        bool _S2095;
        bool _S2096;
        bool _S2097;
        bool _S2098;
        bool _S2099;
        bool _S2100;
        bool _S2101;
        bool _S2102;
        bool _S2103;
        bool _S2104;
        bool _S2105;
        bool collides_1;
        bool _S2106;
        bool _S2107;
        bool _S2108;
        bool _S2109;
        bool diffused_2;
        bool _S2110;
        bool passes_2;
        bool _S2111;
        bool _S2112;
        bool _S2113;
        bool _S2114;
        bool _S2115;
        bool _S2116;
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
        if(_S2010)
        {
            if(replay_1)
            {
                viewed_2 = _S1965;
            }
            else
            {
                viewed_2 = false;
            }
            uint _S2117 = extractBits_0((&r_9)->path, 15U, 3U);
            uint _S2118 = extractBits_0((&r_9)->path, 18U, 3U);
            uint _S2119 = _slang_select(_S1964, _S2118,_S2117);
            float3  _S2120 = (&r_9)->dir;
            bool refracted_10 = _S2119 == 1U;
            SampleBSDF _S2121 = SampleBSDF_x24init_0(_S1645, _S1645, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_6 = _S2121;
            if(_S1920)
            {
                _S2011 = !_S1910;
            }
            else
            {
                _S2011 = false;
            }
            Facets facets_8;
            BSDFMaterial material_33;
            if(_S2011)
            {
                ClosurePick_0 _S2122 = closuresPick_0((&ray_3)->unit_direction, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1906, (&surface_11)->random_state);
                bool _S2123 = (_S2122.total_4) > 0.0f;
                if(_S2123)
                {
                    material_33 = _S2122.material_26;
                    facets_8 = _S2122.facets_4;
                }
                else
                {
                    material_33 = material_32;
                    facets_8 = facets_7;
                }
                sky_pdf_4 = _S2122.total_4;
            }
            else
            {
                material_33 = material_32;
                sky_pdf_4 = 1.0f;
                facets_8 = facets_7;
            }
            if(viewed_2)
            {
                uint _S2124 = extractBits_0((&r_9)->path, 22U, 1U);
                bool _S2125 = is_inside_7 != (_S2124 == 1U);
                if(_S2125)
                {
                    return _S1646;
                }
                bool _S2126 = _S1649 == 1U;
                if(_S2126)
                {
                    float3  _S2127 = (fcptHitPosition((_S1657)));
                    reconnection_2 = _S2127;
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
                    BSDFMaterial _S2128 = material_33;
                    bool _S2129 = isTranslucent_0(&_S2128);
                    if(_S2129)
                    {
                        refracted_9 = _S2119 == 0U;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        float3  _S2130 = (&surface_11)->smooth_n;
                        float3  _S2131 = (&r_9)->dir;
                        float3  _S2132 = reconnection_2 - (&ray_3)->origin;
                        float3  _S2133 = _slang_select(_S2126, _S2132,_S2131);
                        _S2012 = (dot_0(_S2130, _S2133) * _S1884) < 0.0f;
                    }
                    else
                    {
                        _S2012 = false;
                    }
                    refracted_9 = _S2012;
                }
                if(_S2126)
                {
                    float3  _S2134 = (&ray_3)->origin;
                    float _S2135 = (&surface_11)->geometry_offset;
                    float3  _S2136 = (&surface_11)->smooth_n;
                    float3  _S2137 = - (&surface_11)->smooth_n;
                    bool _S2138 = is_inside_7 != refracted_9;
                    float3  _S2139 = _slang_select(_S2138, _S2137,_S2136);
                    float3  _S2140 = reconnection_2 - (_S2134 + make_float3 (_S2135) * _S2139);
                    float3  _S2141 = ((((_S2140)) * make_float3(rnorm3df(((_S2140)).x, ((_S2140)).y, ((_S2140)).z))));
                    throughput_9 = _S2141;
                }
                else
                {
                    throughput_9 = _S2120;
                }
                bool _S2142 = !_S1910;
                if(_S2142)
                {
                    bool _S2143 = wrongSide_0(is_inside_7, refracted_9, throughput_9, (&surface_11)->geometry_n);
                    _S2012 = _S2143;
                }
                else
                {
                    _S2012 = false;
                }
                if(_S2012)
                {
                    return _S1646;
                }
                float3  _S2144 = reconnection_2;
                reconnection_2 = throughput_9;
                last_b_2 = _S2119;
                throughput_9 = _S2144;
                wrong_side_0 = false;
            }
            else
            {
                bool _S2145 = !_S1964;
                if(_S2145)
                {
                    if(_S1920)
                    {
                        refracted_9 = !_S1910;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        _S2012 = !(sky_pdf_4 > 0.0f);
                    }
                    else
                    {
                        _S2012 = false;
                    }
                    if(_S2012)
                    {
                        if(replay_1)
                        {
                            return _S1646;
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
                        uint _S2146 = b_10 + 1U;
                        raster_1 = _S1834;
                        b_6 = _S2146;
                        diffused_0 = diffused_2;
                        is_inside_5 = is_inside_8;
                        chain_throughput_1 = chain_throughput_3;
                        reconnection_0 = reconnection_2;
                        passes_0 = passes_2;
                        continue;
                    }
                    SampleBSDF bsdf_sampled_0;
                    if(_S1910)
                    {
                        SampleBSDF _S2147 = (fcptSampleHair(((&surface_11)->hair), (material_33.albedo), (material_33.specular_tint), ((&ray_3)->unit_direction), ((&surface_11)->random_state)));
                        bsdf_sampled_0 = _S2147;
                    }
                    else
                    {
                        SampleBSDF _S2148 = sampleBSDF((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_33, _S1917.x, _S1917.y, facets_8, (&surface_11)->random_state, _S1981);
                        bsdf_sampled_0 = _S2148;
                    }
                    if(_S1910)
                    {
                        _S2013 = !(((&bsdf_sampled_0)->pdf) > 0.0f);
                    }
                    else
                    {
                        _S2013 = false;
                    }
                    if(_S2013)
                    {
                        if(replay_1)
                        {
                            return _S1646;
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
                        uint _S2146 = b_10 + 1U;
                        raster_1 = _S1834;
                        b_6 = _S2146;
                        diffused_0 = diffused_2;
                        is_inside_5 = is_inside_8;
                        chain_throughput_1 = chain_throughput_3;
                        reconnection_0 = reconnection_2;
                        passes_0 = passes_2;
                        continue;
                    }
                    bool _S2149 = !_S1910;
                    if(_S2149)
                    {
                        bool _S2150 = wrongSide_0(is_inside_7, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n);
                        wrong_side_0 = _S2150;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        _S2092 = (material_33.transmission) > 0.0f;
                    }
                    else
                    {
                        _S2092 = false;
                    }
                    if(_S2092)
                    {
                        last_0 = (material_33.roughness) > 0.0f;
                    }
                    else
                    {
                        last_0 = false;
                    }
                    if(last_0)
                    {
                        float _S2151 = _S1917.x;
                        float _S2152 = _S1917.y;
                        Facets _S2153 = drawFacets((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_33, (&bsdf_sampled_0)->random_state);
                        SampleBSDF _S2154 = sampleBSDF((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_33, _S2151, _S2152, _S2153, (&bsdf_sampled_0)->random_state, _S1981);
                        (&bsdf_sampled_0)->unit_direction = _S2154.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S2154.refracted;
                        (&bsdf_sampled_0)->throughput = _S2154.throughput;
                        (&bsdf_sampled_0)->lobe = _S2154.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S2155 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n)) * (&surface_11)->geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S2155;
                        }
                    }
                    if(_S1920)
                    {
                        _S2093 = _S2149;
                    }
                    else
                    {
                        _S2093 = false;
                    }
                    if(_S2093)
                    {
                        float3  _S2156 = (&bsdf_sampled_0)->throughput * make_float3 (sky_pdf_4);
                        (&bsdf_sampled_0)->throughput = _S2156;
                    }
                    uint _S2157 = (&bsdf_sampled_0)->lobe;
                    float3  _S2158 = (&bsdf_sampled_0)->unit_direction;
                    bool _S2159 = (&bsdf_sampled_0)->refracted;
                    lobe_6 = bsdf_sampled_0;
                    float _S2160 = (&bsdf_sampled_0)->pdf;
                    float _S2161 = _slang_select(wrong_side_0, 0.0f,_S2160);
                    (&lobe_6)->pdf = _S2161;
                    reconnection_2 = _S2158;
                    last_b_2 = _S2157;
                    refracted_9 = _S2159;
                }
                else
                {
                    reconnection_2 = _S2120;
                    last_b_2 = _S2119;
                    wrong_side_0 = false;
                    refracted_9 = refracted_10;
                }
                throughput_9 = reconnection_1;
            }
            if(viewed_2)
            {
                _S2012 = true;
            }
            else
            {
                _S2012 = _S1964;
            }
            if(_S2012)
            {
                if(_S1910)
                {
                    SampleBSDF _S2162 = (fcptConnectHair(((&surface_11)->hair), (material_33.albedo), (material_33.specular_tint), ((&ray_3)->unit_direction), (reconnection_2)));
                    lobe_6 = _S2162;
                }
                else
                {
                    bool _S2163 = !_S1920;
                    if(_S2163)
                    {
                        _S2013 = true;
                    }
                    else
                    {
                        _S2013 = sky_pdf_4 > 0.0f;
                    }
                    if(_S2013)
                    {
                        float3  _S2164 = (&ray_3)->unit_direction;
                        float3  _S2165 = negate_0(_S2164);
                        float _S2166 = sign_0(_S1884);
                        float3  _S2167 = (&surface_11)->smooth_n * make_float3 (_S2166);
                        float _S2168 = dot_0(_S2167, reconnection_2);
                        float _S2169 = material_33.roughness;
                        float _S2170 = _S2169 * _S2169;
                        AnisotropicFrame _S2171 = anisotropicFrame(material_33, _S2167);
                        SheenProfile _S2172 = sheenProfile(_S2165, _S2167, material_33);
                        CoatFrame _S2173 = coatFrame(material_33, _S2167);
                        float3  _S2174 = coatSeries(_S2173, material_33);
                        float3  _S2175 = reflectedHalf(_S2164, reconnection_2);
                        bool _S2176 = last_b_2 == 1U;
                        if(_S2176)
                        {
                            float3  _S2177 = refractedHalf(_S2164, reconnection_2, (&surface_11)->smooth_n, _S1917.x, _S1917.y);
                            throughput_10 = _S2177;
                        }
                        else
                        {
                            throughput_10 = _S2175;
                        }
                        Facets _S2178 = facets_8;
                        float3  _S2179 = facets_8.coat_h;
                        bool _S2180 = (dot_0(_S2179, _S2179)) > 0.0f;
                        float3  _S2181 = _slang_select(_S2180, _S2175,_S1645);
                        float _S2182 = _S1917.x;
                        float _S2183 = _S1917.y;
                        Weights _S2184 = lobeWeights(_S2164, _S2165, _S2167, facets_8.h, _S2178.coat_h, throughput_10, _S2181, _S2171, _S2172, _S2173, _S2174, material_33, _S2182, _S2183);
                        switch(last_b_2)
                        {
                        case 0U:
                            {
                                float _S2185 = diffusePDF(_S2168, (F32_abs((_S1884))), material_33, _S2184);
                                float3  _S2186 = diffuseBSDF(reconnection_2, _S2167, material_33, _S2184);
                                spread_5 = _S2185;
                                throughput_11 = _S2186;
                                break;
                            }
                        case 1U:
                            {
                                float _S2187 = dot_0(reconnection_2, throughput_10);
                                float _S2188 = vndfPDF(_S2165, throughput_10, _S2167, (F32_abs((_S1884))), _S2170, _S2171, _S2184.v_dot_h);
                                float _S2189 = refractPDF(_S2187, _S2188, _S2184, _S2182, _S2183);
                                float _S2190 = maskingG1(reconnection_2, _S2167, -1.0f, _S2170, _S2171);
                                float3  _S2191 = refractBSDF(_S2190, material_33, _S2184);
                                spread_5 = _S2189;
                                throughput_11 = _S2191;
                                break;
                            }
                        case 4U:
                            {
                                float _S2192 = sheenVelvetPDF(_S2168, (F32_abs((_S1884))), _S2184);
                                float3  _S2193 = sheenVelvetBSDF(reconnection_2, _S2165, _S2175, _S2167, material_33, _S2184);
                                spread_5 = _S2192;
                                throughput_11 = _S2193;
                                break;
                            }
                        case 5U:
                            {
                                float _S2194 = coatPDF(_S2165, _S2181, _S2173, _S2184);
                                float3  _S2195 = coatBSDF(_S2184);
                                spread_5 = _S2194;
                                throughput_11 = _S2195;
                                break;
                            }
                        case 6U:
                            {
                                ToonProfile _S2196 = toonProfile(_S2165, _S2167, material_33);
                                float _S2197 = toonPDF(reconnection_2, _S2167, _S2196, _S2184);
                                float3  _S2198 = toonBSDF(reconnection_2, _S2167, _S2196, _S2184);
                                spread_5 = _S2197;
                                throughput_11 = _S2198;
                                break;
                            }
                        default:
                            {
                                float _S2199 = vndfPDF(_S2165, throughput_10, _S2167, (F32_abs((_S1884))), _S2170, _S2171, _S2184.v_dot_h);
                                float _S2200 = reflectPDF(_S2199, _S2184);
                                float _S2201 = maskingG1(reconnection_2, _S2167, 1.0f, _S2170, _S2171);
                                float3  _S2202 = reflectBSDF(_S2201, _S2184);
                                spread_5 = _S2200;
                                throughput_11 = _S2202;
                                break;
                            }
                        }
                        bool _S2203 = spread_5 > 0.0f;
                        if(_S2203)
                        {
                            if(_S1920)
                            {
                                float3  lobe_throughput_0 = throughput_11 * make_float3 (sky_pdf_4);
                                chain_throughput_3 = lobe_throughput_0;
                            }
                            else
                            {
                                chain_throughput_3 = throughput_11;
                            }
                            SampleBSDF _S2204 = SampleBSDF_x24init_0(reconnection_2, chain_throughput_3, (&surface_11)->random_state, _S2176, last_b_2, spread_5);
                            lobe_6 = _S2204;
                        }
                    }
                }
            }
            bool _S2205 = last_b_2 == 0U;
            if(_S2205)
            {
                _S2013 = true;
            }
            else
            {
                _S2013 = last_b_2 == 4U;
            }
            if(_S2013)
            {
                _S2092 = true;
            }
            else
            {
                _S2092 = last_b_2 == 6U;
            }
            BSDFMaterial _S2206 = material_33;
            BSDFMaterial _S2207 = material_33;
            bool _S2208 = last_b_2 == 5U;
            float _S2209 = _slang_select(_S2208, _S2207.coat_roughness,_S2206.roughness);
            bool _S2210 = !_S1910;
            if(_S2210)
            {
                last_0 = !_S2092;
            }
            else
            {
                last_0 = false;
            }
            if(last_0)
            {
                bool _S2211 = _S2209 == 0.0f;
                if(_S2211)
                {
                    _S2093 = true;
                }
                else
                {
                    bool _S2212 = last_b_2 == 1U;
                    if(_S2212)
                    {
                        _S2093 = (_S1917.x) == (_S1917.y);
                    }
                    else
                    {
                        _S2093 = false;
                    }
                }
            }
            else
            {
                _S2093 = false;
            }
            if(_S2210)
            {
                _S2094 = last_b_2 == 1U;
            }
            else
            {
                _S2094 = false;
            }
            if(_S2094)
            {
                straight_0 = (material_33.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_1)
            {
                _S2095 = _S2210;
            }
            else
            {
                _S2095 = false;
            }
            if(_S2095)
            {
                _S2096 = last_b_2 == 1U;
            }
            else
            {
                _S2096 = false;
            }
            if(_S2096)
            {
                _S2097 = (_S1917.x) == (_S1917.y);
            }
            else
            {
                _S2097 = false;
            }
            if(_S1924)
            {
                _S2098 = !straight_0;
            }
            else
            {
                _S2098 = false;
            }
            if(_S2098)
            {
                _S2099 = true;
            }
            else
            {
                if(_S2210)
                {
                    uint _S2213 = droppedLobes(_S1908, material_33);
                    _S2099 = ((_S2213 >> last_b_2) & 1U) == 1U;
                }
                else
                {
                    _S2099 = false;
                }
            }
            if(_S2099)
            {
                if(replay_1)
                {
                    return _S1646;
                }
                b_10 = b_9;
                path_done_0 = true;
                layered_0 = layered_1;
                viewed_0 = _S2097;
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
                uint _S2146 = b_10 + 1U;
                raster_1 = _S1834;
                b_6 = _S2146;
                diffused_0 = diffused_2;
                is_inside_5 = is_inside_8;
                chain_throughput_1 = chain_throughput_3;
                reconnection_0 = reconnection_2;
                passes_0 = passes_2;
                continue;
            }
            BSDFMaterial _S2214 = material_33;
            bool _S2215 = isTranslucent_0(&_S2214);
            if(_S2215)
            {
                _S2100 = _S2205;
            }
            else
            {
                _S2100 = false;
            }
            if(_S2100)
            {
                _S2101 = (dot_0(reconnection_2, (&surface_11)->geometry_n)) < 0.0f;
            }
            else
            {
                _S2101 = false;
            }
            bool _S2216 = ((&lobe_6)->pdf) > 0.0f;
            if(_S2216)
            {
                if(_S2092)
                {
                    _S2102 = true;
                }
                else
                {
                    _S2102 = ((&lobe_6)->pdf * (&prev_1)->cos / ((&hit_3)->distance * (&hit_3)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S2102 = false;
            }
            bool _S2217 = ((&lobe_6)->pdf) > 0.0f;
            if(_S2217)
            {
                if(_S2092)
                {
                    _S2103 = true;
                }
                else
                {
                    _S2103 = _S2209 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S2103 = false;
            }
            bool _S2218 = _S1650 == 1U;
            if(_S2218)
            {
                _S2104 = true;
            }
            else
            {
                _S2104 = _S1650 == 2U;
            }
            bool _S2219 = environmentMapped_0();
            if(nee_3)
            {
                _S2105 = !_S2093;
            }
            else
            {
                _S2105 = false;
            }
            if(_S2105)
            {
                collides_1 = !wrong_side_0;
            }
            else
            {
                collides_1 = false;
            }
            if(collides_1)
            {
                _S2106 = ((&lobe_6)->pdf) > 0.0f;
            }
            else
            {
                _S2106 = false;
            }
            if(_S2106)
            {
                if(_S1964)
                {
                    _S2107 = _S2102;
                }
                else
                {
                    _S2107 = false;
                }
                if(_S2107)
                {
                    if(_S2104)
                    {
                        _S2108 = true;
                    }
                    else
                    {
                        if(_S1972)
                        {
                            _S2108 = _S1652;
                        }
                        else
                        {
                            _S2108 = false;
                        }
                        if(_S2108)
                        {
                            _S2109 = _S2219;
                        }
                        else
                        {
                            _S2109 = false;
                        }
                        _S2108 = _S2109;
                    }
                }
                else
                {
                    _S2108 = false;
                }
                if(_S2108)
                {
                    _S2109 = true;
                }
                else
                {
                    bool _S2220 = !_S1964;
                    if(_S2220)
                    {
                        _S2109 = b_9 < last_b_1;
                    }
                    else
                    {
                        _S2109 = false;
                    }
                    if(_S2109)
                    {
                        bool _S2221 = !viewed_2;
                        if(_S2221)
                        {
                            diffused_2 = true;
                        }
                        else
                        {
                            if(_S2103)
                            {
                                if(_S2104)
                                {
                                    diffused_2 = true;
                                }
                                else
                                {
                                    bool _S2222 = _S1649 == 3U;
                                    if(_S2222)
                                    {
                                        diffused_2 = _S2219;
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
                    _S2109 = diffused_2;
                }
                _S2107 = _S2109;
            }
            else
            {
                _S2107 = false;
            }
            float _S2223 = (&lobe_6)->pdf;
            if(_S1920)
            {
                _S2108 = _S2210;
            }
            else
            {
                _S2108 = false;
            }
            if(_S2108)
            {
                if(_S2107)
                {
                    _S2109 = true;
                }
                else
                {
                    _S2109 = _S1675 < 4.294967296e+09f;
                }
            }
            else
            {
                _S2109 = false;
            }
            if(_S2109)
            {
                if(refracted_9)
                {
                    diffused_2 = true;
                }
                else
                {
                    BSDFMaterial _S2224 = material_33;
                    bool _S2225 = isTranslucent_0(&_S2224);
                    if(_S2225)
                    {
                        diffused_2 = _S2205;
                    }
                    else
                    {
                        diffused_2 = false;
                    }
                    if(diffused_2)
                    {
                        _S2110 = (dot_0((&surface_11)->smooth_n, reconnection_2) * _S1884) < 0.0f;
                    }
                    else
                    {
                        _S2110 = false;
                    }
                    diffused_2 = _S2110;
                }
                float _S2226 = closuresDensity_0((&ray_3)->unit_direction, reconnection_2, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1906, _S1917.x, _S1917.y, diffused_2, (&surface_11)->random_state);
                spread_5 = _S2226;
            }
            else
            {
                spread_5 = _S2223;
            }
            if(nee_3)
            {
                diffused_2 = !_S2093;
            }
            else
            {
                diffused_2 = false;
            }
            if(diffused_2)
            {
                _S2110 = !wrong_side_0;
            }
            else
            {
                _S2110 = false;
            }
            if(_S2110)
            {
                float3  _S2227 = (&surface_11)->smooth_n;
                float3  _S2228 = - (&surface_11)->smooth_n;
                float3  _S2229 = _slang_select(_S2101, _S2228,_S2227);
                float3  _S2230 = (&ray_3)->origin;
                float3  _S2231 = (&surface_11)->smooth_n;
                float3  _S2232 = _slang_select(_S1914, _S1645,_S2231);
                NEEVertex _S2233 = NEEVertex_x24init_0(false, spread_5, _S2230, _S2232, (&ray_3)->origin + make_float3 ((&surface_11)->geometry_offset) * _S2229);
                nee_vertex_1 = _S2233;
            }
            else
            {
                if(_S1910)
                {
                    passes_2 = true;
                }
                else
                {
                    passes_2 = last_b_2 != 1U;
                }
                if(passes_2)
                {
                    _S2111 = true;
                }
                else
                {
                    _S2111 = (_S1917.x) != (_S1917.y);
                }
                if(_S2111)
                {
                    (&nee_vertex_1)->none = true;
                }
            }
            if(_S1964)
            {
                bool _S2234 = !_S2102;
                if(_S2234)
                {
                    return _S1646;
                }
                bool _S2235 = _S1650 != 1U;
                if(_S2235)
                {
                    passes_2 = _S1650 != 2U;
                }
                else
                {
                    passes_2 = false;
                }
                if(passes_2)
                {
                    if(_S1972)
                    {
                        path_done_0 = _S1652;
                    }
                    else
                    {
                        path_done_0 = false;
                    }
                    if(path_done_0)
                    {
                        float _S2236 = _slang_select(nee_3, spread_5,0.0f);
                        float _S2237 = escapeWeight_0(_S2236, (&r_9)->dir);
                        density_16 = _S2237;
                    }
                    else
                    {
                        density_16 = 1.0f;
                    }
                    bool _S2238 = _S1648 < _S1647;
                    if(_S2238)
                    {
                        bool _S2239 = suffixWithin(counts_9, (&r_9)->bounces, limits_2);
                        path_done_0 = !_S2239;
                    }
                    else
                    {
                        path_done_0 = false;
                    }
                    if(path_done_0)
                    {
                        return _S1646;
                    }
                    bool _S2240 = blurs(_S1675, (F32_min((min_pdf_4), (spread_5))));
                    if(_S2238)
                    {
                        if(_S2240)
                        {
                            path_done_0 = true;
                        }
                        else
                        {
                            uint _S2241 = extractBits_0((&r_9)->bounces, 31U, 1U);
                            path_done_0 = _S2241 == 1U;
                        }
                    }
                    else
                    {
                        path_done_0 = false;
                    }
                    if(path_done_0)
                    {
                        return _S1646;
                    }
                    return Shift_x24init_0(throughput_7 * ((&lobe_6)->throughput * make_float3 ((&lobe_6)->pdf)) * (&r_9)->radiance * make_float3 (density_16) / make_float3 ((&r_9)->jac), density_14 * (&lobe_6)->pdf / (&r_9)->jac);
                }
                float3  _S2242 = throughput_7 * make_float3 ((&lobe_6)->pdf);
                float _S2243 = density_14 * (&lobe_6)->pdf;
                throughput_10 = _S2242;
                density_16 = _S2243;
            }
            else
            {
                throughput_10 = throughput_7;
                density_16 = density_14;
            }
            uint _S2244 = (fcptLayers((hit_3)));
            bool _S2245 = _S2244 > 1U;
            if(_S2245)
            {
                passes_2 = (last_b_2 == 1U) != passed_1;
            }
            else
            {
                passes_2 = false;
            }
            if(viewed_2)
            {
                _S2111 = passes_2;
            }
            else
            {
                _S2111 = false;
            }
            if(_S2111)
            {
                return _S1646;
            }
            if(replay_1)
            {
                _S2112 = b_9 <= _S1656;
            }
            else
            {
                _S2112 = false;
            }
            if(_S2112)
            {
                _S2113 = _S1883;
            }
            else
            {
                _S2113 = false;
            }
            if(_S2113)
            {
                _S2114 = _S2102;
            }
            else
            {
                _S2114 = false;
            }
            if(_S2114)
            {
                _S2115 = true;
            }
            else
            {
                if(viewed_2)
                {
                    _S2115 = !_S2103;
                }
                else
                {
                    _S2115 = false;
                }
            }
            if(_S2115)
            {
                return _S1646;
            }
            if(viewed_2)
            {
                float3  _S2246 = throughput_10 * ((&lobe_6)->throughput * make_float3 ((&lobe_6)->pdf));
                float _S2247 = (&lobe_6)->pdf;
                throughput_11 = _S2246;
                density_17 = _S2247;
            }
            else
            {
                float3  _S2248 = throughput_10 * max_0((&lobe_6)->throughput, _S1645);
                throughput_11 = _S2248;
                density_17 = density_16;
            }
            if(_S1936)
            {
                _S2116 = !_S1951;
            }
            else
            {
                _S2116 = false;
            }
            bool _S2249;
            if(_S2116)
            {
                _S2249 = _S1883;
            }
            else
            {
                _S2249 = false;
            }
            bool _S2250;
            if(_S2249)
            {
                _S2250 = _S2102;
            }
            else
            {
                _S2250 = false;
            }
            if(_S2250)
            {
                chain_1 = here_0;
                uint _S2251 = insertBits_0((&chain_1)->path, last_b_2, 18U, 3U);
                uint _S2252 = _slang_select(nee_3, 1U,0U);
                uint _S2253 = insertBits_0(_S2251, _S2252, 21U, 1U);
                (&chain_1)->path = _S2253;
                float _S2254 = (&chain_1)->jac * (&lobe_6)->pdf;
                (&chain_1)->jac = _S2254;
                (&chain_1)->dir = reconnection_2;
                uint _S2255 = counts_9 & 3749574623U;
                (&chain_1)->bounces = _S2255;
                chain_throughput_3 = throughput_11;
            }
            else
            {
                chain_throughput_3 = chain_throughput_2;
            }
            Vertex _S2256 = Vertex_x24init_0(_S2103, last_b_2, (&lobe_6)->pdf, (F32_abs((dot_0((&surface_11)->geometry_n, reconnection_2)))), is_inside_7);
            prev_1 = _S2256;
            bool _S2257 = !_S2093;
            bool _S2258;
            if(_S2257)
            {
                _S2258 = !straight_0;
            }
            else
            {
                _S2258 = false;
            }
            bool _S2259;
            if(_S2258)
            {
                _S2259 = !passes_2;
            }
            else
            {
                _S2259 = false;
            }
            if(_S2259)
            {
                float _S2260 = (F32_min((min_pdf_4), (spread_5)));
                min_pdf_5 = _S2260;
            }
            else
            {
                min_pdf_5 = min_pdf_4;
            }
            bool _S2261 = !straight_0;
            bool _S2262;
            if(_S2261)
            {
                _S2262 = !passes_2;
            }
            else
            {
                _S2262 = false;
            }
            if(_S2262)
            {
                uint _S2263 = bounceKind(last_b_2, _S2101);
                uint _S2264 = taken(counts_9, _S2263);
                counts_10 = _S2264;
                diffused_3 = _S2092;
            }
            else
            {
                counts_10 = counts_9;
                diffused_3 = diffused_1;
            }
            bool _S2265 = last_b_2 == 1U;
            bool _S2266;
            if(_S2265)
            {
                _S2266 = (_S1917.x) == (_S1917.y);
            }
            else
            {
                _S2266 = false;
            }
            float sky_pdf_5 = _slang_select(_S2266, sky_pdf_3,spread_5);
            float _S2267 = _slang_select(_S1910, 0.0f,sky_pdf_5);
            float _S2268 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_6)->pdf))))), (3.14159274101257324f)));
            float _S2269 = _slang_select(_S2257, _S2268,0.0f);
            float _S2270 = spread_4 + _S2269;
            bool _S2271;
            if(refracted_9)
            {
                _S2271 = !_S2101;
            }
            else
            {
                _S2271 = false;
            }
            if(_S2271)
            {
                bool _S2272 = !is_inside_7;
                is_inside_8 = _S2272;
            }
            else
            {
                is_inside_8 = is_inside_7;
            }
            FKSurface _S2273 = surface_11;
            bool _S2274 = boundsVolume_0(&_S2273);
            bool _S2275;
            if(_S2274)
            {
                _S2275 = !passes_2;
            }
            else
            {
                _S2275 = false;
            }
            if(_S2275)
            {
                FKSurface faced_2 = surface_11;
                float3  _S2276 = (&surface_11)->geometry_n;
                float3  _S2277 = - (&surface_11)->geometry_n;
                float3  _S2278 = _slang_select(turned_1, _S2277,_S2276);
                (&faced_2)->geometry_n = _S2278;
                FKMedium _S2279 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S2280 = (fcptOutsideMedium((hit_3)));
                FKSurface _S2281 = faced_2;
                FKMedium _S2282 = _S2279;
                FKMedium _S2283 = _S2280;
                MediumSides _S2284 = mediumSides_0(&_S2281, &_S2282, filling_2, (&ray_3)->unit_direction, &_S2283);
                bool _S2285 = ((dot_0(reconnection_2, (&surface_11)->geometry_n)) > 0.0f) == ((dot_0((&surface_11)->geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S2286 = _slang_select(_S2285, _S2284.front.scatter,_S2284.behind.scatter);
                scatter_in_0 = _S2286;
                float3  _S2287 = scatter_in_0;
                float _S2288 = upsample(scatter_in_0, wavelength_15);
                float3  _S2289 = make_float3 (_S2288);
                float3  _S2290 = _slang_select(_S1959, _S2289,_S2287);
                scatter_in_0 = _S2290;
                float3  _S2291 = _slang_select(_S2285, _S2284.front.extinction,_S2284.behind.extinction);
                extinction_in_0 = _S2291;
                float3  _S2292 = extinction_in_0;
                float _S2293 = upsample(extinction_in_0, wavelength_15);
                float3  _S2294 = make_float3 (_S2293);
                float3  _S2295 = _slang_select(_S1959, _S2294,_S2292);
                extinction_in_0 = _S2295;
                float _S2296 = _slang_select(_S2285, _S2284.front.g,_S2284.behind.g);
                g_in_0 = _S2296;
                uint _S2297 = _S2284.fillings.x;
                uint _S2298 = _S2284.fillings.y;
                uint _S2299 = _slang_select(_S2285, _S2298,_S2297);
                bool _S2300 = (fcptVaryingUsed());
                uint _S2301 = _slang_select(_S2300, _S2299,4294967295U);
                filling_2 = _S2301;
            }
            (&ray_3)->unit_direction = reconnection_2;
            bool _S2302 = !passes_2;
            if(_S2302)
            {
                float _S2303 = (&surface_11)->geometry_offset;
                float _S2304 = _slang_select(straight_0, 0.0f,_S2303);
                float3  _S2305 = (&surface_11)->smooth_n;
                float3  _S2306 = - (&surface_11)->smooth_n;
                bool _S2307 = is_inside_8 != _S2101;
                float3  _S2308 = _slang_select(_S2307, _S2306,_S2305);
                float3  _S2309 = (&ray_3)->origin + make_float3 (_S2304) * _S2308;
                (&ray_3)->origin = _S2309;
            }
            throughput_10 = throughput_11;
            density_16 = density_17;
            viewed_2 = _S2097;
            reconnection_2 = throughput_9;
            sky_pdf_4 = _S2267;
            spread_5 = _S2270;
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
        bool _S2310 = !scatter_2;
        if(_S2310)
        {
            _S2011 = true;
        }
        else
        {
            _S2011 = straight_0;
        }
        if(_S2011)
        {
            refracted_9 = true;
        }
        else
        {
            refracted_9 = passes_2;
        }
        if(refracted_9)
        {
            _S2012 = last_b_1 < 30U;
        }
        else
        {
            _S2012 = false;
        }
        if(_S2012)
        {
            uint last_b_3 = last_b_1 + 1U;
            last_b_2 = last_b_3;
        }
        else
        {
            last_b_2 = last_b_1;
        }
        if(_S2310)
        {
            _S2013 = true;
        }
        else
        {
            _S2013 = straight_0;
        }
        uint counts_11;
        if(_S2013)
        {
            uint _S2311 = counted(counts_10, 24U);
            counts_11 = _S2311;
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
        bool _S2312 = b_9 >= last_b_2;
        if(_S2312)
        {
            if(nee_3)
            {
                _S2092 = true;
            }
            else
            {
                _S2092 = _S2310;
            }
        }
        else
        {
            _S2092 = false;
        }
        if(_S1924)
        {
            bool _S2313 = !_S1926;
            last_0 = _S2313;
        }
        else
        {
            last_0 = _S2092;
        }
        if(replay_1)
        {
            _S2093 = last_0;
        }
        else
        {
            _S2093 = false;
        }
        if(_S2093)
        {
            return _S1646;
        }
        if(_S1936)
        {
            if(collides_0)
            {
                float3  _S2314 = pathColor(throughput_10 * emission_1, spectral_weight_1, wavelength_15);
                Reservoir candidate_7 = chain_1;
                uint _S2315 = extractBits_0((&chain_1)->path, 10U, 2U);
                bool _S2316 = _S2315 == 1U;
                if(_S2316)
                {
                    float3  _S2317 = safeDivide(_S2314, chain_throughput_3);
                    (&candidate_7)->radiance = _S2317;
                }
                Reservoir _S2318 = withEnd(candidate_7, 2U, b_9, _S2314, counts_11);
                offer(sel_4, _S2318, _S2314 * make_float3 (scale_5) / make_float3 (density_16));
            }
            if(collides_0)
            {
                _S2094 = true;
            }
            else
            {
                _S2094 = scatter_2;
            }
            if(_S2094)
            {
                float _S2319 = survivalProbability(abs_0(throughput_10), density_16);
                density_17 = _S2319;
            }
            else
            {
                density_17 = 1.0f;
            }
            if(last_0)
            {
                _S2095 = true;
            }
            else
            {
                bool _S2320 = density_17 < 1.0f;
                if(_S2320)
                {
                    uint _S2321 = noiseAddress((&r_9)->seed, b_9);
                    Random _S2322 = draw(_S2321, 8U);
                    _S2095 = density_17 < (_S2322.value);
                }
                else
                {
                    _S2095 = false;
                }
            }
            if(_S2095)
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
                uint _S2146 = b_10 + 1U;
                raster_1 = _S1834;
                b_6 = _S2146;
                diffused_0 = diffused_2;
                is_inside_5 = is_inside_8;
                chain_throughput_1 = chain_throughput_3;
                reconnection_0 = reconnection_2;
                passes_0 = passes_2;
                continue;
            }
            float _S2323 = density_16 * density_17;
            density_17 = _S2323;
        }
        else
        {
            density_17 = density_16;
        }
        uint _S2324 = layer_2 ^ 1U;
        uint _S2325 = _slang_select(passes_2, _S2324,0U);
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
            layer_1 = _S2325;
            passed_0 = passes_2;
            throughput_3 = throughput_10;
            min_pdf_2 = min_pdf_5;
            diffused_2 = diffused_3;
            counts_7 = counts_11;
            density_11 = density_17;
            sky_pdf_1 = sky_pdf_4;
            spread_1 = spread_5;
            passes_2 = false;
            uint _S2146 = b_10 + 1U;
            raster_1 = _S1834;
            b_6 = _S2146;
            diffused_0 = diffused_2;
            is_inside_5 = is_inside_8;
            chain_throughput_1 = chain_throughput_3;
            reconnection_0 = reconnection_2;
            passes_0 = passes_2;
            continue;
        }
        if(straight_0)
        {
            _S2094 = true;
        }
        else
        {
            _S2094 = _S1910;
        }
        if(_S2094)
        {
            _S2095 = true;
        }
        else
        {
            _S2095 = collides_0;
        }
        bool _S2326 = !_S2095;
        if(_S2326)
        {
            hit_3 = _S1982;
        }
        FKRay _S2327 = ray_3;
        float _S2328 = distance_3(reconnection_2, (&ray_3)->origin) * 1.0010000467300415f;
        if(replay_1)
        {
            _S2096 = _S1965;
        }
        else
        {
            _S2096 = false;
        }
        if(_S2096)
        {
            _S2097 = _S1649 == 1U;
        }
        else
        {
            _S2097 = false;
        }
        float _S2329 = _slang_select(_S2097, _S2328,4.294967296e+09f);
        FKHit _S2330 = (fcptTraverseInstanceBVH((_S2327), (_S1851), (_S2329), (!_S1910), (hit_3), (viewed_2)));
        hit_3 = _S2330;
        if(replay_1)
        {
            _S2098 = _S1965;
        }
        else
        {
            _S2098 = false;
        }
        if(_S2098)
        {
            _S2099 = _S1649 == 1U;
        }
        else
        {
            _S2099 = false;
        }
        if(_S2099)
        {
            _S2100 = ((&hit_3)->instance_index) == (_S1657.instance_index);
        }
        else
        {
            _S2100 = false;
        }
        if(_S2100)
        {
            _S2101 = ((&hit_3)->triangle_index) == (_S1657.triangle_index);
        }
        else
        {
            _S2101 = false;
        }
        if(_S2101)
        {
            (&hit_3)->uv = _S1657.uv;
            float _S2331 = distance_3(reconnection_2, (&ray_3)->origin);
            (&hit_3)->distance = _S2331;
        }
        if(replay_1)
        {
            _S2102 = _S1965;
        }
        else
        {
            _S2102 = false;
        }
        if(_S2102)
        {
            _S2103 = _S1649 == 3U;
        }
        else
        {
            _S2103 = false;
        }
        if(_S2103)
        {
            _S2104 = ((&hit_3)->instance_index) != 4294967295U;
        }
        else
        {
            _S2104 = false;
        }
        if(_S2104)
        {
            return _S1646;
        }
        Reservoir _S2332 = r_9;
        Reservoir _S2333 = chain_1;
        uint _S2334 = filling_2;
        for(;;)
        {
            bool _S2335 = (fcptVaryingUsed());
            if(_S2335)
            {
                _S2105 = _S2334 != 4294967295U;
            }
            else
            {
                _S2105 = false;
            }
            if(_S2105)
            {
                float _S2336 = (fcptMajorant((_S2334)));
                bool _S2337 = _S2336 > 0.0f;
                collides_1 = _S2337;
            }
            else
            {
                bool _S2338 = any_0(scatter_in_0 > make_float3 (0.0f));
                collides_1 = _S2338;
            }
            if(replay_1)
            {
                _S2106 = _S1965;
            }
            else
            {
                _S2106 = false;
            }
            if(_S2106)
            {
                _S2107 = _S1649 == 1U;
            }
            else
            {
                _S2107 = false;
            }
            if(_S2107)
            {
                _S2108 = collides_1;
            }
            else
            {
                _S2108 = false;
            }
            if(_S2108)
            {
                ended_0 = _S1646;
                diffused_2 = diffused_3;
                min_pdf_3 = min_pdf_5;
                counts_8 = counts_11;
                sky_pdf_2 = sky_pdf_4;
                spread_2 = spread_5;
                width_4 = width_9;
                density_12 = density_17;
                throughput_9 = throughput_10;
                b_10 = b_9;
                _S2109 = true;
                break;
            }
            bool _S2339 = (&prev_1)->rough;
            if(_S2339)
            {
                _S2109 = !collides_1;
            }
            else
            {
                _S2109 = false;
            }
            (&prev_1)->rough = _S2109;
            uint _S2340 = b_9 + 320U;
            bool _S2341 = b_9 == 4294967295U;
            uint _S2342 = _slang_select(_S2341, 384U,_S2340);
            uint _S2343 = stream(_S2332.seed, _S2342);
            uint tracking_1 = _S2343;
            weight_2 = _S1663;
            glowed_0 = _S1645;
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
                    _S1644 = int(2);
                    break;
                }
                float _S2344 = (&hit_3)->distance;
                if(_S2105)
                {
                    float3  _S2345 = (&ray_3)->origin;
                    float3  _S2346 = (&ray_3)->unit_direction;
                    float _S2347 = (&hit_3)->distance;
                    bool _S2348 = b_10 == 4294967295U;
                    uint _S2349 = _slang_select(_S2348, 0U,b_10);
                    uint _S2350 = (&prev_1)->lobe;
                    uint _S2351 = _slang_select(_S2348, 3U,_S2350);
                    float _S2352 = (fcptTrackMedium((_S2334), (_S2345), (_S2346), (_S2347), (&tracking_1), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S2349), (_S2351), (_S2348)));
                    spread_3 = _S2352;
                }
                else
                {
                    if(collides_1)
                    {
                        uint _S2353 = noiseAddress(_S2332.seed, b_10);
                        Random _S2354 = draw(_S2353, 10U);
                        float _S2355 = 3.0f * _S2354.value;
                        uint _S2356 = (U32_min((uint(_S2355)), (2U)));
                        float _S2357 = - (F32_log((1.0f - (_S2355 - float(_S2356))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S2356);
                        spread_3 = _S2357;
                    }
                    else
                    {
                        spread_3 = _S2344;
                    }
                }
                bool _S2358 = !(spread_3 < ((&hit_3)->distance));
                if(_S2358)
                {
                    _S1644 = int(2);
                    break;
                }
                fcptScattered((scatter_in_0), (extinction_in_0));
                if(_S2105)
                {
                    _S2110 = _S1936;
                }
                else
                {
                    _S2110 = false;
                }
                if(_S2110)
                {
                    _S2111 = (b_10 + 1U) <= last_b_2;
                }
                else
                {
                    _S2111 = false;
                }
                if(_S2111)
                {
                    float3  _S2359 = pathColor(throughput_11 * glowed_0, spectral_weight_1, wavelength_15);
                    float3  _S2360 = _S2359 / make_float3 (density_12);
                    float3  _S2361 = sel_4->glow + _S2360;
                    sel_4->glow = _S2361;
                }
                else
                {
                }
                glowed_0 = _S1645;
                uint b_11 = b_10 + 1U;
                bool _S2362 = b_11 > last_b_2;
                if(_S2362)
                {
                    _S2112 = true;
                }
                else
                {
                    bool _S2363 = withinLimits(counts_8, limits_2);
                    _S2112 = !_S2363;
                }
                if(_S2112)
                {
                    _S1644 = int(1);
                    ended_0 = _S1646;
                    spread_3 = spread_2;
                    width_5 = width_4;
                    throughput_9 = throughput_11;
                    b_7 = b_11;
                    break;
                }
                float3  _S2364 = (&ray_3)->origin + make_float3 (spread_3) * (&ray_3)->unit_direction;
                (&ray_3)->origin = _S2364;
                bool _S2365 = !_S2105;
                if(_S2365)
                {
                    float3  _S2366 = flightWeight_0(scatter_in_0, extinction_in_0, spread_3, true);
                    float3  _S2367 = throughput_11 * _S2366;
                    throughput_9 = _S2367;
                }
                else
                {
                    if(_S1959)
                    {
                        float _S2368 = upsample(weight_2, wavelength_15);
                        float3  _S2369 = throughput_11 * make_float3 (_S2368);
                        throughput_9 = _S2369;
                    }
                    else
                    {
                        float3  _S2370 = throughput_11 * weight_2;
                        throughput_9 = _S2370;
                    }
                }
                uint _S2371 = stream(_S2332.seed, b_11 + 320U);
                tracking_1 = _S2371;
                weight_2 = _S1663;
                float width_12 = width_4 + spread_2 * spread_3;
                float _S2372 = spread_2 + 3.14159274101257324f;
                if(_S1936)
                {
                    _S2113 = true;
                }
                else
                {
                    bool _S2373 = b_11 == _S1656;
                    if(_S2373)
                    {
                        _S2113 = _S2365;
                    }
                    else
                    {
                        _S2113 = false;
                    }
                }
                float3  f_15;
                if(_S2113)
                {
                    float3  _S2374 = (&ray_3)->origin;
                    float3  _S2375 = (&ray_3)->unit_direction;
                    float3  _S2376 = (&ray_3)->unit_direction;
                    uint _S2377 = noiseAddress(_S2332.seed, b_11);
                    float3  _S2378 = extinction_in_0;
                    float3  _S2379 = extinction_in_0;
                    uint2  _S2380 = make_uint2 (_S2334);
                    float3  _S2381 = (&ray_3)->unit_direction;
                    uint _S2382 = arrivalLobe_0(b_11, (&prev_1)->lobe);
                    FKHit _S2383 = _S1982;
                    ShadowContext _S2384 = ShadowContext_x24init_0(_S2378, _S2379, _S2380, _S2381, b_11, _S2382, false, spread_3, width_12, &_S2383, false);
                    ShadowContext _S2385 = _S2384;
                    TreeSample _S2386 = sampleLightTree_0(_S2374, _S2375, _S2376, 0.0f, true, _S2377, &_S2385);
                    float _S2387 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S2386.dir));
                    bool _S2388 = b_11 < last_b_2;
                    if(_S2388)
                    {
                        _S2114 = (_S2386.density) > 0.0f;
                    }
                    else
                    {
                        _S2114 = false;
                    }
                    float _S2389 = _slang_select(_S2114, _S2387,0.0f);
                    float3  _S2390 = throughput_9 * _S2386.radiance;
                    float _S2391 = powerHeuristic(_S2386.density, _S2389);
                    float3  _S2392 = pathColor(_S2390 * make_float3 (_S2387 * _S2391), spectral_weight_1, wavelength_15);
                    f_15 = _S2392;
                }
                else
                {
                    f_15 = _S1645;
                }
                if(replay_1)
                {
                    _S2114 = b_11 == _S1656;
                }
                else
                {
                    _S2114 = false;
                }
                if(_S2114)
                {
                    bool _S2393 = _S1649 == 2U;
                    if(_S2393)
                    {
                        float _S2394 = resamplingTarget(f_15);
                        _S2115 = _S2394 > 0.0f;
                    }
                    else
                    {
                        _S2115 = false;
                    }
                    if(_S2115)
                    {
                        Shift _S2395 = Shift_x24init_0(f_15, 1.0f);
                        _S1644 = int(1);
                        ended_0 = _S2395;
                        spread_3 = _S2372;
                        width_5 = width_12;
                        b_7 = b_11;
                        break;
                    }
                    _S1644 = int(1);
                    ended_0 = _S1646;
                    spread_3 = _S2372;
                    width_5 = width_12;
                    b_7 = b_11;
                    break;
                }
                if(replay_1)
                {
                    _S2115 = b_11 >= last_b_2;
                }
                else
                {
                    _S2115 = false;
                }
                if(_S2115)
                {
                    _S1644 = int(1);
                    ended_0 = _S1646;
                    spread_3 = _S2372;
                    width_5 = width_12;
                    b_7 = b_11;
                    break;
                }
                if(_S1936)
                {
                    Reservoir candidate_8 = _S2333;
                    uint _S2396 = extractBits_0(_S2333.path, 24U, 8U);
                    uint _S2397 = insertBits_0(0U, _S2396, 24U, 8U);
                    uint _S2398 = extractBits_0(_S2333.path, 10U, 2U);
                    bool _S2399 = _S2398 == 1U;
                    if(_S2399)
                    {
                        float3  _S2400 = safeDivide(f_15, chain_throughput_3);
                        (&candidate_8)->radiance = _S2400;
                        bool _S2401 = blurs(_S1675, min_pdf_3);
                        uint _S2402 = suffixBounces(counts_8, _S2333.bounces, false, _S2401);
                        (&candidate_8)->bounces = _S2402;
                    }
                    else
                    {
                        uint _S2403 = insertBits_0(_S2397, b_11 + 1U, 5U, 5U);
                        uint _S2404 = insertBits_0(_S2403, 2U, 10U, 2U);
                        (&candidate_8)->path = _S2404;
                    }
                    Reservoir _S2405 = withEnd(candidate_8, 0U, b_11, f_15, counts_8);
                    offer(sel_4, _S2405, f_15 * make_float3 (scale_5) / make_float3 (density_12));
                    float _S2406 = survivalProbability(abs_0(throughput_9), density_12);
                    bool _S2407 = b_11 >= last_b_2;
                    if(_S2407)
                    {
                        _S2116 = true;
                    }
                    else
                    {
                        bool _S2408 = _S2406 < 1.0f;
                        if(_S2408)
                        {
                            uint _S2409 = noiseAddress(_S2332.seed, b_11);
                            Random _S2410 = draw(_S2409, 8U);
                            _S2116 = _S2406 < (_S2410.value);
                        }
                        else
                        {
                            _S2116 = false;
                        }
                    }
                    if(_S2116)
                    {
                        _S1644 = int(1);
                        ended_0 = _S1646;
                        spread_3 = _S2372;
                        width_5 = width_12;
                        b_7 = b_11;
                        break;
                    }
                    float _S2411 = density_12 * _S2406;
                    density_12 = _S2411;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S2412 = noiseAddress(_S2332.seed, b_11);
                float3  _S2413 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S2412, &phase_pdf_1);
                (&ray_3)->unit_direction = _S2413;
                uint _S2414 = taken(counts_8, 18U);
                float _S2415 = (F32_min((min_pdf_3), (phase_pdf_1)));
                NEEVertex _S2416 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_3)->origin, _S1645, (&ray_3)->origin);
                nee_vertex_1 = _S2416;
                Vertex _S2417 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_8);
                prev_1 = _S2417;
                float _S2418 = (&prev_1)->pdf;
                FKRay _S2419 = ray_3;
                FKHit _S2420 = (fcptTraverseInstanceBVH((_S2419), (true), (4.294967296e+09f), (false), (_S1982), (false)));
                hit_3 = _S2420;
                b_10 = b_11;
                throughput_11 = throughput_9;
                counts_8 = _S2414;
                spread_2 = _S2372;
                width_4 = width_12;
                min_pdf_3 = _S2415;
                diffused_2 = false;
                sky_pdf_2 = _S2418;
            }
            if(_S1644 != int(2))
            {
                spread_2 = spread_3;
                width_4 = width_5;
                b_10 = b_7;
                _S2109 = true;
                break;
            }
            ended_0 = _S1646;
            throughput_9 = throughput_11;
            _S2109 = false;
            break;
        }
        if(_S2109)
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
            layer_1 = _S2325;
            passed_0 = passes_2;
            throughput_3 = throughput_9;
            min_pdf_2 = min_pdf_3;
            counts_7 = counts_8;
            density_11 = density_12;
            sky_pdf_1 = sky_pdf_2;
            spread_1 = spread_2;
            passes_2 = false;
            uint _S2146 = b_10 + 1U;
            raster_1 = _S1834;
            b_6 = _S2146;
            diffused_0 = diffused_2;
            is_inside_5 = is_inside_8;
            chain_throughput_1 = chain_throughput_3;
            reconnection_0 = reconnection_2;
            passes_0 = passes_2;
            continue;
        }
        if(viewed_2)
        {
            _S2110 = b_10 == b_9;
        }
        else
        {
            _S2110 = false;
        }
        bool _S2421 = ((&hit_3)->instance_index) == 4294967295U;
        if(_S2421)
        {
            if(replay_1)
            {
                _S2111 = b_10 >= last_b_2;
            }
            else
            {
                _S2111 = false;
            }
            if(_S2111)
            {
                _S2112 = !straight_0;
            }
            else
            {
                _S2112 = false;
            }
            if(_S2112)
            {
                return _S1646;
            }
            if(replay_1)
            {
                bool _S2422 = blurs(_S1675, min_pdf_3);
                Reservoir _S2423 = r_9;
                Reservoir _S2424 = chain_1;
                FKRay _S2425 = ray_3;
                Vertex _S2426 = prev_1;
                NEEVertex _S2427 = nee_vertex_1;
                Shift _S2428 = escape_0(&_S2423, replay_1, _S1656, _S1649, _S1647, _S1650, scale_5, strata_2, &_S2424, chain_throughput_3, b_10, &_S2425, throughput_9, density_12, &_S2426, &_S2427, sky_pdf_2, spectral_weight_1, wavelength_15, counts_8, _S2422, sel_4);
                return _S2428;
            }
            bool _S2429 = b_10 < last_b_2;
            if(_S2429)
            {
                _S2113 = true;
            }
            else
            {
                _S2113 = straight_0;
            }
            if(_S2113)
            {
                bool _S2430 = blurs(_S1675, min_pdf_3);
                Reservoir _S2431 = r_9;
                Reservoir _S2432 = chain_1;
                FKRay _S2433 = ray_3;
                Vertex _S2434 = prev_1;
                NEEVertex _S2435 = nee_vertex_1;
                Shift _S2436 = escape_0(&_S2431, replay_1, _S1656, _S1649, _S1647, _S1650, scale_5, strata_2, &_S2432, chain_throughput_3, b_10, &_S2433, throughput_9, density_12, &_S2434, &_S2435, sky_pdf_2, spectral_weight_1, wavelength_15, counts_8, _S2430, sel_4);
            }
            path_done_0 = true;
            layered_0 = wrong_side_0;
            viewed_0 = _S2110;
            last_b_0 = last_b_2;
            width_3 = width_4;
            layer_1 = _S2325;
            passed_0 = passes_2;
            throughput_3 = throughput_9;
            min_pdf_2 = min_pdf_3;
            counts_7 = counts_8;
            density_11 = density_12;
            sky_pdf_1 = sky_pdf_2;
            spread_1 = spread_2;
            passes_2 = false;
            uint _S2146 = b_10 + 1U;
            raster_1 = _S1834;
            b_6 = _S2146;
            diffused_0 = diffused_2;
            is_inside_5 = is_inside_8;
            chain_throughput_1 = chain_throughput_3;
            reconnection_0 = reconnection_2;
            passes_0 = passes_2;
            continue;
        }
        FKHit _S2437 = hit_3;
        uint _S2438 = filling_2;
        float3  _S2439 = scatter_in_0;
        float3  _S2440 = extinction_in_0;
        float3  _S2441 = weight_2;
        float3  _S2442 = glowed_0;
        bool _S2443 = b_10 >= last_b_2;
        float3  _S2444 = _slang_select(_S2443, _S1645,_S2442);
        float3  _S2445 = (&ray_3)->origin + make_float3 (_S2437.distance) * (&ray_3)->unit_direction;
        (&ray_3)->origin = _S2445;
        bool _S2446 = (fcptVaryingUsed());
        if(_S2446)
        {
            _S2111 = _S2438 != 4294967295U;
        }
        else
        {
            _S2111 = false;
        }
        if(_S2111)
        {
            if(_S1936)
            {
                float3  _S2447 = pathColor(throughput_9 * _S2444, spectral_weight_1, wavelength_15);
                float3  _S2448 = _S2447 / make_float3 (density_12);
                float3  _S2449 = sel_4->glow + _S2448;
                sel_4->glow = _S2449;
            }
            else
            {
            }
            float3  _S2450 = throughput_9 * _S2441;
            throughput_11 = _S2450;
        }
        else
        {
            bool _S2451 = any_0(_S2440 > _S1645);
            if(_S2451)
            {
                float3  _S2452 = flightWeight_0(_S2439, _S2440, _S2437.distance, false);
                float3  _S2453 = throughput_9 * _S2452;
                throughput_11 = _S2453;
            }
            else
            {
                throughput_11 = throughput_9;
            }
        }
        float width_13 = width_4 + spread_2 * _S2437.distance;
        path_done_0 = path_done_1;
        layered_0 = wrong_side_0;
        viewed_0 = _S2110;
        last_b_0 = last_b_2;
        width_3 = width_13;
        layer_1 = _S2325;
        passed_0 = passes_2;
        throughput_3 = throughput_11;
        min_pdf_2 = min_pdf_3;
        counts_7 = counts_8;
        density_11 = density_12;
        sky_pdf_1 = sky_pdf_2;
        spread_1 = spread_2;
        passes_2 = false;
        uint _S2146 = b_10 + 1U;
        raster_1 = _S1834;
        b_6 = _S2146;
        diffused_0 = diffused_2;
        is_inside_5 = is_inside_8;
        chain_throughput_1 = chain_throughput_3;
        reconnection_0 = reconnection_2;
        passes_0 = passes_2;
    }
    return _S1646;
}

__device__ static const FixedArray<float, 4>  HAIR_TILTS_0 = { {
    -2.0f, 1.0f, 4.0f, 0.0f
} };
__device__ static const FixedArray<float, 4>  HAIR_WIDTHS_0 = { {
    1.0f, 0.5f, 2.0f, 2.0f
} };
static __device__ float3  tan_0(float3  x_25)
{
    float3  result_14;
    int i_32 = int(0);
    for(;;)
    {
        if(i_32 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_14, i_32) = (F32_tan((_slang_vector_get_element(x_25, i_32))));
        i_32 = i_32 + int(1);
    }
    return result_14;
}

static __device__ float3  acos_0(float3  x_26)
{
    float3  result_15;
    int i_33 = int(0);
    for(;;)
    {
        if(i_33 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_15, i_33) = (F32_acos((_slang_vector_get_element(x_26, i_33))));
        i_33 = i_33 + int(1);
    }
    return result_15;
}

__device__ Random normal_distribution(uint state_4)
{
    Random _S2454 = pcg(state_4);
    Random _S2455 = pcg(_S2454.state);
    float _S2456 = 6.28318548202514648f * _S2454.value;
    float _S2457 = (F32_sqrt((-2.0f * clamp_0((F32_log((_S2455.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S2455.state, _S2457 * (F32_cos((_S2456))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_5, float3  value_2)
{
    RandomSphere _S2458;
    (&_S2458)->state = state_5;
    (&_S2458)->value = value_2;
    return _S2458;
}

__device__ RandomSphere random_sphere(uint state_6)
{
    Random _S2459 = normal_distribution(state_6);
    Random _S2460 = normal_distribution(_S2459.state);
    Random _S2461 = normal_distribution(_S2460.state);
    float3  _S2462 = make_float3 (_S2459.value, _S2460.value, _S2461.value);
    float3  _S2463 = ((((_S2462)) * make_float3(rnorm3df(((_S2462)).x, ((_S2462)).y, ((_S2462)).z))));
    return RandomSphere_x24init_0(_S2461.state, _S2463);
}

__device__ float3  worldToTangent(float3  v_18, float3  n_18)
{
    float3  a_9 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S2464 = (F32_abs((dot_0(n_18, a_9)))) > 0.9999847412109375f;
    float3  a_10;
    if(_S2464)
    {
        float3  _S2465 = make_float3 (1.0f, 0.0f, 0.0f);
        a_10 = _S2465;
    }
    else
    {
        a_10 = a_9;
    }
    float3  _S2466 = cross_0(n_18, a_10);
    float3  _S2467 = ((((_S2466)) * make_float3(rnorm3df(((_S2466)).x, ((_S2466)).y, ((_S2466)).z))));
    float3  _S2468 = cross_0(n_18, _S2467);
    return make_float3 (dot_0(v_18, _S2467), dot_0(v_18, n_18), dot_0(v_18, _S2468));
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_19)
{
    float3  t_7;
    float3  _S2469 = p1_0 - p0_0;
    float3  _S2470 = p2_0 - p0_0;
    float2  _S2471 = uv1_0 - uv0_0;
    float2  _S2472 = uv2_0 - uv0_0;
    float _S2473 = _S2471.x;
    float _S2474 = _S2472.y;
    float _S2475 = _S2471.y;
    float _S2476 = _S2472.x;
    float _S2477 = _S2473 * _S2474 - _S2475 * _S2476;
    float _S2478 = 1.0f / _S2477;
    float3  t_8 = (_S2469 * make_float3 (_S2474) - _S2470 * make_float3 (_S2475)) * make_float3 (_S2478);
    float3  _S2479 = (_S2470 * make_float3 (_S2473) - _S2469 * make_float3 (_S2476)) * make_float3 (_S2478);
    for(;;)
    {
        float3  _S2480 = t_8 - n_19 * make_float3 (dot_0(n_19, t_8));
        bool _S2481 = (dot_0(_S2480, _S2480)) > 0.0f;
        if(_S2481)
        {
            float3  _S2482 = ((((_S2480)) * make_float3(rnorm3df(((_S2480)).x, ((_S2480)).y, ((_S2480)).z))));
            t_7 = _S2482;
            break;
        }
        float3  _S2483 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_19);
        float3  _S2484 = ((((_S2483)) * make_float3(rnorm3df(((_S2483)).x, ((_S2483)).y, ((_S2483)).z))));
        t_7 = _S2484;
        break;
    }
    bool _S2485 = (dot_0(cross_0(n_19, t_7), _S2479)) > 0.0f;
    if(_S2485)
    {
        float3  _S2486 = negate_0(t_7);
        t_7 = _S2486;
    }
    float3  _S2487 = cross_0(n_19, t_7);
    return makeMatrix<float, 3, 3> (t_7, _S2487, n_19);
}

__device__ float3  tangentToWorldNormalMap(float3  v_19, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_19, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_5, float3  uvw_0, float3  position_0)
{
    float3  _S2488 = t1_0 - t0_0;
    float3  _S2489 = t2_2 - t0_0;
    float3  _S2490 = t2_2 - t1_0;
    float _S2491 = (F32_min((length_0(_S2488)), ((F32_min((length_0(_S2489)), (length_0(_S2490)))))));
    float3  _S2492 = make_float3 (distance_3(position_0, t0_0), distance_3(position_0, t1_0), distance_3(position_0, t2_2));
    float3  _S2493 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S2494 = dot_0(geometry_n_5, _S2493);
    float3  _S2495 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S2496 = dot_0(geometry_n_5, _S2495);
    float3  _S2497 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S2498 = acos_0(min_1(abs_0(make_float3 (_S2494, _S2496, dot_0(geometry_n_5, _S2497))), make_float3 (1.0f)));
    float3  _S2499 = clamp_1(tan_0(_S2498), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_0(dot_0(_S2492 * _S2499, uvw_0), 0.0f, _S2491 * 0.125f);
}

__device__ bool passesLight(float transmission_2, float3  translucent_1)
{
    bool _S2500 = transmission_2 > 0.0f;
    bool _S2501;
    if(_S2500)
    {
        _S2501 = true;
    }
    else
    {
        float _S2502 = rgb_to_greyscale(translucent_1);
        _S2501 = _S2502 > 0.0f;
    }
    return _S2501;
}

__device__ Weights normalWeights(float3  in_dir_17, float3  n_20, BSDFMaterial material_34, float eta_i_14, float eta_o_13)
{
    float3  _S2503 = negate_0(in_dir_17);
    float _S2504 = sign_0(dot_0(n_20, _S2503));
    float3  _S2505 = n_20 * make_float3 (_S2504);
    CoatFrame _S2506 = coatFrame(material_34, _S2505);
    float3  _S2507 = make_float3 (0.0f);
    bool _S2508 = (material_34.coat) > 0.0f;
    float3  _S2509 = _slang_select(_S2508, _S2506.normal,_S2507);
    AnisotropicFrame _S2510 = anisotropicFrame(material_34, _S2505);
    SheenProfile _S2511 = sheenProfile(_S2503, _S2505, material_34);
    float3  _S2512 = coatSeries(_S2506, material_34);
    Weights _S2513 = lobeWeights(in_dir_17, _S2503, _S2505, _S2505, _S2509, _S2505, _S2509, _S2510, _S2511, _S2506, _S2512, material_34, eta_i_14, eta_o_13);
    return _S2513;
}

__device__ float stratifiedWavelengthU(uint pixel_2, uint n_21, float u_7)
{
    uint _S2514 = wavelengthStratum(pixel_2, n_21);
    return (float(_S2514) + u_7) / 128.0f;
}

__device__ float3  straightThrough(BSDFMaterial material_35)
{
    return make_float3 (material_35.transmission * (1.0f - material_35.metallic)) * sqrt_1(material_35.albedo);
}

__device__ float hairRow(float3  in_dir_18, float3  t_9, float3  out_dir_5, uint p_14, float w_21, float alpha_9, uint nt_0)
{
    uint _S2515 = p_14 % 4U;
    float _S2516 = w_21 * HAIR_WIDTHS_0[_S2515];
    float _S2517 = (F32_asin((clamp_0(dot_0(out_dir_5, t_9), -1.0f, 1.0f)))) - (F32_asin((clamp_0(dot_0(in_dir_18, t_9), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S2515] * alpha_9;
    return ((F32_asinh((_S2517 / _S2516))) / (F32_asinh((3.14159274101257324f / _S2516))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_19, float3  t_10, float3  out_dir_6, uint np_0)
{
    float3  _S2518 = worldToTangent(out_dir_6, t_10);
    float3  _S2519 = worldToTangent(in_dir_19, t_10);
    return (F32_frac((((F32_atan2((_S2518.z), (_S2518.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S2519.z), (1.17549435082228751e-38f - _S2519.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_20, float3  t_11, uint p_15, float row_0, float column_0, float w_22, float alpha_10, uint nt_1, uint np_1)
{
    float3  _S2520 = worldToTangent(in_dir_20, t_11);
    uint _S2521 = p_15 % 4U;
    float _S2522 = w_22 * HAIR_WIDTHS_0[_S2521];
    float _S2523 = (F32_asin((clamp_0(dot_0(in_dir_20, t_11), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S2521] * alpha_10 + _S2522 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S2522))))));
    float _S2524 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S2520.z), (1.17549435082228751e-38f - _S2520.x)));
    float _S2525 = (F32_cos((_S2523)));
    float3  _S2526 = tangentToWorld(make_float3 (_S2525 * (F32_cos((_S2524))), (F32_sin((_S2523))), _S2525 * (F32_sin((_S2524)))), t_11);
    return _S2526;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_22, BSDFMaterial material_36, float coverage_1)
{
    float3  _S2527 = make_float3 (0.0f);
    bool _S2528 = (material_36.ior) == 1.0f;
    float3  through_4;
    if(_S2528)
    {
        float3  _S2529 = straightThrough(material_36);
        through_4 = _S2529;
    }
    else
    {
        through_4 = _S2527;
    }
    CoatFrame _S2530 = coatFrame(material_36, n_22);
    bool _S2531 = (_S2530.ior) > 0.0f;
    if(_S2531)
    {
        float _S2532 = fresnel((F32_abs((dot_0(_S2530.normal, toward_1)))), 1.0f, _S2530.ior);
        float3  _S2533 = mix_0(make_float3 (1.0f), make_float3 (1.0f - _S2532) * material_36.coat_tint, material_36.coat);
        float3  through_5 = through_4 * _S2533;
        through_4 = through_5;
    }
    return through_4 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ SampleBSDF sampleClosures(float3  in_dir_21, float3  n_23, uint offset_7, uint count_8, float wavelength_18, float eta_i_15, float eta_o_14, uint random_init_1)
{
    ClosurePick_0 _S2534 = closuresPick_0(in_dir_21, n_23, offset_7, count_8, wavelength_18, 0.0f, random_init_1);
    float3  _S2535 = make_float3 (0.0f);
    SampleBSDF _S2536 = SampleBSDF_x24init_0(_S2535, _S2535, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S2536;
    bool _S2537 = !((_S2534.total_4) > 0.0f);
    if(_S2537)
    {
        return sample_1;
    }
    SampleBSDF _S2538 = sampleBSDF(in_dir_21, n_23, _S2534.material_26, eta_i_15, eta_o_14, _S2534.facets_4, random_init_1, make_float2 (0.0f));
    sample_1 = _S2538;
    float3  _S2539 = (&sample_1)->throughput * make_float3 (_S2534.total_4);
    (&sample_1)->throughput = _S2539;
    bool _S2540 = count_8 > 1U;
    bool _S2541;
    if(_S2540)
    {
        _S2541 = ((&sample_1)->pdf) > 0.0f;
    }
    else
    {
        _S2541 = false;
    }
    if(_S2541)
    {
        float density_18;
        float3  _S2542 = closuresBSDF(in_dir_21, (&sample_1)->unit_direction, n_23, offset_7, count_8, wavelength_18, 0.0f, 0U, eta_i_15, eta_o_14, (&sample_1)->refracted, random_init_1, &density_18);
        (&sample_1)->pdf = density_18;
    }
    return sample_1;
}

__device__ void offerShifted(Selection * sel_5, Reservoir r_10, Shift shifted_0, float mis_0)
{
    Reservoir candidate_9 = r_10;
    float3  _S2543 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_9)->f = _S2543;
    float _S2544 = r_10.jac * shifted_0.jac;
    (&candidate_9)->jac = _S2544;
    float2  _S2545 = sel_5->clamps;
    float2  _S2546 = _S2545 * make_float2 (mis_0);
    sel_5->clamps = _S2546;
    offer(sel_5, candidate_9, make_float3 (mis_0) * shifted_0.f * make_float3 (r_10.w));
    sel_5->clamps = _S2545;
    return;
}

__device__ float rayLight(FKLight light_5, float4  a_row_0, float4  b_row_0, FKRay ray_4, float max_len_1)
{
    float3  a_11 = float3 {a_row_0.x, a_row_0.y, a_row_0.z};
    float3  _S2547 = float3 {b_row_0.x, b_row_0.y, b_row_0.z};
    bool _S2548 = !((dot_0(a_11, a_11)) > 0.0f);
    bool _S2549;
    if(_S2548)
    {
        _S2549 = (a_row_0.w) > 0.0f;
    }
    else
    {
        _S2549 = false;
    }
    float3  a_12;
    float3  b_12;
    if(_S2549)
    {
        Matrix<float, 3, 3>  _S2550 = softDisk(light_5.position, light_5.variance, ray_4.origin);
        float3  _S2551 = _S2550.rows[int(1)] - _S2550.rows[int(0)];
        float3  _S2552 = _S2550.rows[int(2)] - _S2550.rows[int(0)];
        a_12 = _S2551;
        b_12 = _S2552;
    }
    else
    {
        a_12 = a_11;
        b_12 = _S2547;
    }
    float _S2553 = dot_0(a_12, a_12);
    bool _S2554 = !(_S2553 > 0.0f);
    if(_S2554)
    {
        FKRay _S2555 = ray_4;
        float _S2556 = raySphere_0(light_5.position, light_5.variance, &_S2555, max_len_1);
        return _S2556;
    }
    float3  _S2557 = cross_0(a_12, b_12);
    float _S2558 = dot_0(ray_4.unit_direction, _S2557);
    bool _S2559 = !(_S2558 > 0.0f);
    if(_S2559)
    {
        return 4.294967296e+09f;
    }
    float _S2560 = dot_0(light_5.position - ray_4.origin, _S2557) / _S2558;
    bool _S2561 = _S2560 > 0.0000152587890625f;
    if(_S2561)
    {
        _S2549 = _S2560 < max_len_1;
    }
    else
    {
        _S2549 = false;
    }
    bool _S2562 = !_S2549;
    if(_S2562)
    {
        return 4.294967296e+09f;
    }
    float3  _S2563 = ray_4.origin + make_float3 (_S2560) * ray_4.unit_direction - light_5.position;
    float _S2564 = dot_0(_S2563, a_12) / _S2553;
    float _S2565 = dot_0(_S2563, b_12) / dot_0(b_12, b_12);
    float2  _S2566 = make_float2 (_S2564, _S2565);
    float _S2567 = (F32_max((_S2564 * _S2564), (_S2565 * _S2565)));
    float _S2568 = dot_1(_S2566, _S2566);
    bool _S2569 = (a_row_0.w) > 0.0f;
    float _S2570 = _slang_select(_S2569, _S2568,_S2567);
    bool _S2571 = _S2570 <= 1.0f;
    float _S2572 = _slang_select(_S2571, _S2560,4.294967296e+09f);
    return _S2572;
}

__device__ float3  skyBSDF(float3  in_dir_22, float3  dir_17, FKSurface surface_12, BSDFMaterial material_37, float2  eta_4, bool is_inside_9, Facets facets_9, float pdf_7)
{
    FKSurface _S2573 = surface_12;
    BSDFMaterial _S2574 = material_37;
    Facets _S2575 = facets_9;
    FixedArray<float3 , 6>  terms_8;
    FixedArray<float, 6>  pdfs_10;
    float3  _S2576 = skyLobes_0(in_dir_22, dir_17, &_S2573, &_S2574, eta_4, is_inside_9, &_S2575, pdf_7, 0U, &terms_8, &pdfs_10);
    return _S2576;
}

__device__ Shift walk_regen_hook(Domain dom_5, Reservoir r_11, float scale_6, Selection * sel_6)
{
    Domain _S2577 = dom_5;
    Reservoir _S2578 = r_11;
    Shift _S2579 = walkPaths_0(&_S2577, &_S2578, false, scale_6, sel_6);
    return _S2579;
}

__device__ void restir_initial_regen_hook(uint3  global_invocation_id_1)
{
    restir_initial_regen_0(global_invocation_id_1);
    return;
}

__device__ uint noiseWhite(uint x_27, uint y_6, uint t_12, uint size_1)
{
    FixedArray<uint, 4>  ranks_0;
    uint i_34 = 0U;
    for(;;)
    {
        if(i_34 < 4U)
        {
        }
        else
        {
            break;
        }
        uint _S2580 = size_1 - 1U;
        uint _S2581 = (x_27 + size_1 / 2U) & _S2580;
        bool _S2582 = i_34 < 2U;
        uint _S2583 = _slang_select(_S2582, x_27,_S2581);
        uint l_5 = _S2583;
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
            uint _S2584 = hash(((r_12 ^ (t_12 << 16U)) ^ (k_18 << 28U)) ^ ((i_34 & 1U) << 31U));
            uint _S2585 = l_5 ^ (_S2584 & _S2580);
            uint k_19 = k_18 + 1U;
            l_5 = r_12;
            r_12 = _S2585;
            k_18 = k_19;
        }
        uint _S2586 = l_5 + r_12 * size_1;
        uint _S2587 = size_1 * size_1;
        bool _S2588 = _S2587 >= 65536U;
        if(_S2588)
        {
            uint _S2589 = _S2586 / (_S2587 / 65536U);
            ranks_0[i_34] = _S2589;
        }
        else
        {
            uint _S2590 = 65536U / _S2587;
            uint _S2591 = _S2586 * _S2590;
            ranks_0[i_34] = _S2591;
        }
        uint i_35 = i_34 + 1U;
        i_34 = i_35;
    }
    bool _S2592 = (ranks_0[int(0)]) == 65535U;
    bool _S2593;
    if(_S2592)
    {
        _S2593 = (ranks_0[int(1)]) == 65535U;
    }
    else
    {
        _S2593 = false;
    }
    bool _S2594 = (ranks_0[int(2)]) == 65535U;
    bool _S2595;
    if(_S2594)
    {
        _S2595 = (ranks_0[int(3)]) == 65535U;
    }
    else
    {
        _S2595 = false;
    }
    if(_S2593)
    {
        _S2593 = (ranks_0[int(3)]) != 65535U;
    }
    else
    {
        _S2593 = false;
    }
    if(_S2593)
    {
        _S2593 = true;
    }
    else
    {
        if(_S2595)
        {
            _S2593 = (ranks_0[int(1)]) != 65535U;
        }
        else
        {
            _S2593 = false;
        }
    }
    uint _S2596 = ranks_0[int(0)];
    uint _S2597 = ranks_0[int(1)];
    uint _S2598 = ranks_0[int(3)];
    uint _S2599 = _slang_select(_S2593, _S2598,_S2597);
    return _S2596 | (_S2599 << 16U);
}

__device__ uint3  noiseBlock(uint sweep_0, uint colour_0, uint block_0, uint size_2)
{
    uint _S2600 = hash(sweep_0 * 7919U + 1U);
    uint _S2601 = size_2 / 16U;
    uint _S2602 = block_0 % _S2601;
    uint _S2603 = block_0 / _S2601;
    uint _S2604 = _S2603 % _S2601;
    uint _S2605 = block_0 / (_S2601 * _S2601);
    uint3  _S2606 = make_uint3 (_S2602, _S2604, _S2605);
    uint3  _S2607 = make_uint3 (colour_0 & 1U, (colour_0 >> 1U) & 1U, colour_0 >> 2U);
    return _S2606 * make_uint3 (16U) + _S2607 * make_uint3 (8U) + make_uint3 (_S2600 & 7U, (_S2600 >> 3U) & 7U, (_S2600 >> 6U) & 7U);
}

#undef Matrix
