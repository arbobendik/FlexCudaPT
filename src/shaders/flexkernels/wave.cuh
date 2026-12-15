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

static __device__ bool oneSide_0(float3  p_5, float3  n_1, Matrix<float, 3, 3>  t_0)
{
    float3  _S115 = make_float3 (dot_0(n_1, t_0.rows[int(0)] - p_5), dot_0(n_1, t_0.rows[int(1)] - p_5), dot_0(n_1, t_0.rows[int(2)] - p_5));
    bool _S116 = all_0(_S115 > make_float3 (0.0f));
    bool _S117;
    if(_S116)
    {
        _S117 = true;
    }
    else
    {
        _S117 = all_0(_S115 < make_float3 (0.0f));
    }
    return _S117;
}

static __device__ bool triangleSpherical_0(float3  p_6, Matrix<float, 3, 3>  t_1)
{
    float3  _S118 = t_1.rows[int(1)] - t_1.rows[int(0)];
    float3  _S119 = t_1.rows[int(2)] - t_1.rows[int(0)];
    float3  _S120 = cross_0(_S118, _S119);
    float _S121 = dot_0(_S118, _S118);
    float _S122 = dot_0(_S119, _S119);
    float3  _S123 = t_1.rows[int(2)] - t_1.rows[int(1)];
    float _S124 = dot_0(_S123, _S123);
    float3  _S125 = make_float3 (_S121, _S122, _S124);
    float _S126 = dot_0(_S120, t_1.rows[int(0)] - p_6);
    return ((F32_max((_S121), ((F32_max((_S122), (_S124)))))) * dot_0(_S120, _S120)) > (_S126 * _S126);
}

static __device__ float3  safeNormalize_0(float3  v_1)
{
    float _S127 = length_0(v_1);
    float3  _S128 = v_1 / make_float3 (_S127);
    bool _S129 = _S127 != 0.0f;
    float3  _S130 = _slang_select(_S129, _S128,v_1);
    return _S130;
}

static __device__ float triangleSolidAngle_0(float3  p_7, Matrix<float, 3, 3>  t_2)
{
    float3  _S131 = safeNormalize_0(t_2.rows[int(0)] - p_7);
    float3  _S132 = safeNormalize_0(t_2.rows[int(1)] - p_7);
    float3  _S133 = safeNormalize_0(t_2.rows[int(2)] - p_7);
    return 2.0f * (F32_atan2(((F32_abs((dot_0(_S131, cross_0(_S132, _S133)))))), (1.0f + dot_0(_S132, _S133) + dot_0(_S131, _S133) + dot_0(_S131, _S132))));
}

__device__ float solidAngle(float probability_0, float3  normal_2, float3  toward_0)
{
    float _S134 = dot_0(toward_0, toward_0);
    return 2.0f * probability_0 * _S134 * (F32_sqrt((_S134))) / (F32_abs((dot_0(normal_2, toward_0))));
}

static __device__ float lightPdf_0(float3  origin_3, float3  smooth_n_1, float3  start_1, uint j_0, float3  light_point_0)
{
    bool _S135 = j_0 == 4294967295U;
    if(_S135)
    {
        return 0.0f;
    }
    uint4  _S136 = (fcptLightTrail((j_0)));
    uint2  _S137 = uint2 {_S136.x, _S136.y};
    uint n_2 = 0U;
    uint2  trail_0 = _S137;
    float probability_1 = 1.0f;
    for(;;)
    {
        uint4  _S138 = (fcptLightNode((n_2)));
        if((_S138.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S139 = (fcptLightSecond((n_2)));
        uint _S140 = n_2 + 1U;
        LightNode _S141 = (fcptLightBounds((_S140)));
        LightNode _S142 = (fcptLightBounds((_S139)));
        uint _S143 = trail_0.x;
        uint _S144 = _S143 & 1U;
        float _S145 = childShare(_S141, _S142, origin_3, smooth_n_1, _S144);
        float probability_2 = probability_1 * _S145;
        bool _S146 = _S144 == 1U;
        uint _S147 = _slang_select(_S146, _S139,_S140);
        uint _S148 = trail_0.y;
        uint2  _S149 = make_uint2 ((_S143 >> 1U) | (_S148 << 31U), _S148 >> 1U);
        n_2 = _S147;
        trail_0 = _S149;
        probability_1 = probability_2;
    }
    bool _S150 = (fcptSlotLeaf((n_2), (j_0)));
    bool _S151 = !_S150;
    bool _S152;
    if(_S151)
    {
        _S152 = true;
    }
    else
    {
        LightNode _S153 = (fcptLightBounds((n_2)));
        float _S154 = importance(_S153, origin_3, smooth_n_1);
        _S152 = !(_S154 > 0.0f);
    }
    if(_S152)
    {
        _S152 = true;
    }
    else
    {
        bool _S155 = (dot_0(smooth_n_1, smooth_n_1)) > 0.0f;
        if(_S155)
        {
            _S152 = !((dot_0(smooth_n_1, light_point_0 - origin_3)) > 0.0f);
        }
        else
        {
            _S152 = false;
        }
    }
    if(_S152)
    {
        return 0.0f;
    }
    uint4  _S156 = (fcptLightNode((n_2)));
    bool _S157 = (fcptLampsUsed());
    if(_S157)
    {
        _S152 = (_S156.x) == 2U;
    }
    else
    {
        _S152 = false;
    }
    uint _S158 = _S156.w;
    bool _S159 = (fcptLampsUsed());
    uint _S160 = _slang_select(_S159, _S158,0U);
    bool _S161;
    if(_S152)
    {
        _S161 = _S160 == 0U;
    }
    else
    {
        _S161 = false;
    }
    if(_S161)
    {
        FKLight _S162 = (fcptLight((_S156.y)));
        float _S163 = sphereDensity(_S162.position, _S162.variance, start_1);
        return probability_1 * _S163;
    }
    bool _S164 = !_S152;
    uint triangle_index_2;
    if(_S164)
    {
        uint _S165 = (fcptTriangleOffset((_S156.y)));
        uint _S166 = _S165 + _S156.z;
        triangle_index_2 = _S166;
    }
    else
    {
        triangle_index_2 = 4294967295U;
    }
    Matrix<float, 3, 3>  _S167 = lightShape_0(_S156, triangle_index_2, _S160, start_1);
    bool _S168 = (dot_0(smooth_n_1, smooth_n_1)) > 0.0f;
    if(_S168)
    {
        _S152 = true;
    }
    else
    {
        _S152 = all_0(start_1 == origin_3);
    }
    if(_S152)
    {
        _S152 = true;
    }
    else
    {
        bool _S169 = oneSide_0(origin_3, start_1 - origin_3, _S167);
        _S152 = _S169;
    }
    if(_S164)
    {
        _S161 = _S160 == 0U;
    }
    else
    {
        _S161 = false;
    }
    if(_S161)
    {
    }
    else
    {
        _S152 = false;
    }
    if(_S152)
    {
        bool _S170 = triangleSpherical_0(start_1, _S167);
        _S152 = _S170;
    }
    else
    {
        _S152 = false;
    }
    if(_S152)
    {
        float _S171 = triangleSolidAngle_0(start_1, _S167);
        bool _S172 = _S171 >= 0.00000999999974738f;
        if(_S172)
        {
            return probability_1 / _S171;
        }
    }
    float3  _S173 = cross_0(_S167.rows[int(1)] - _S167.rows[int(0)], _S167.rows[int(2)] - _S167.rows[int(0)]);
    bool _S174 = _S160 == 1U;
    float _S175 = _slang_select(_S174, 8.0f,1.0f);
    bool _S176 = _S160 >= 2U;
    float _S177 = _slang_select(_S176, 6.28318548202514648f,_S175);
    float _S178 = solidAngle(probability_1, _S173 * make_float3 (_S177), light_point_0 - start_1);
    return _S178;
}

static __device__ bool all_1(bool2  x_3)
{
    bool result_1 = true;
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

static __device__ float3  environment_0(float3  dir_3, uint depth_0, uint lobe_0)
{
    uint2  _S179 = (fcptEnvironmentMapSize());
    bool _S180 = all_1(_S179 > make_uint2 (1U));
    if(_S180)
    {
        float3  _S181 = (fcptEnvMapSample((dir_3), (depth_0), (lobe_0)));
        return _S181;
    }
    float3  _S182 = (fcptAmbient());
    return _S182;
}

static __device__ bool environmentMapped_0()
{
    uint2  _S183 = (fcptEnvironmentCdfSize());
    bool _S184 = !all_1(_S183 > make_uint2 (1U));
    if(_S184)
    {
        return false;
    }
    uint2  _S185 = (fcptEnvironmentMapSize());
    return all_1(_S185 > make_uint2 (1U));
}

static __device__ float clamp_0(float x_4, float minBound_0, float maxBound_0)
{
    return (F32_min(((F32_max((x_4), (minBound_0)))), (maxBound_0)));
}

static __device__ uint2  min_0(uint2  x_5, uint2  y_1)
{
    uint2  result_2;
    int i_2 = int(0);
    for(;;)
    {
        if(i_2 < int(2))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_2, i_2) = (U32_min((_slang_vector_get_element(x_5, i_2)), (_slang_vector_get_element(y_1, i_2))));
        i_2 = i_2 + int(1);
    }
    return result_2;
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
    uint2  _S186 = (fcptEnvironmentCdfSize());
    uint2  _S187 = _S186 - make_uint2 (1U, 0U);
    float3  _S188 = skyFrame_0(dir_4);
    float2  _S189 = make_float2 ((F32_atan2((- _S188.z), (- _S188.x))) / 6.28318548202514648f + 0.5f, (F32_acos((clamp_0(_S188.y, -1.0f, 1.0f)))) / 3.14159274101257324f);
    float2  _S190 = make_float2 ((float)_S187.x, (float)_S187.y);
    float2  _S191 = _S189 * _S190;
    uint2  _S192 = make_uint2 ((uint)_S191.x, (uint)_S191.y);
    uint2  _S193 = min_0(_S192, _S187 - make_uint2 (1U));
    float4  _S194 = (fcptEnvironmentCdf((_S193)));
    float _S195 = _S194.y;
    uint _S196 = _S187.x;
    float4  _S197 = (fcptEnvironmentCdf((make_uint2 (_S196, _S193.y))));
    float _S198 = _S195 * _S197.y;
    return _S198 * float(_S196 * _S187.y) / (19.73921012878417969f * length_1(float2 {_S188.x, _S188.z}));
}

static __device__ float escapeWeight_0(float pdf_0, float3  dir_5)
{
    bool _S199 = pdf_0 <= 0.0f;
    bool _S200;
    if(_S199)
    {
        _S200 = true;
    }
    else
    {
        bool _S201 = environmentMapped_0();
        _S200 = !_S201;
    }
    if(_S200)
    {
        return 1.0f;
    }
    float _S202 = environmentPdf_0(dir_5);
    return pdf_0 / (pdf_0 + _S202);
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

__device__ uint hash(uint x_8)
{
    uint _S203 = x_8 * 747796405U + 2891336453U;
    uint _S204 = ((_S203 >> ((_S203 >> 28U) + 4U)) ^ _S203) * 277803737U;
    return (_S204 >> 22U) ^ _S204;
}

__device__ uint stream(uint seed_0, uint index_0)
{
    uint _S205 = hash(index_0);
    uint _S206 = hash(seed_0 ^ _S205);
    return _S206;
}

__device__ uint2  noiseOffset(uint k_0, uint size_0)
{
    return ((make_uint2 (k_0 * 3242174889U, k_0 * 2447445414U) >> make_uint2 (16U)) * make_uint2 (size_0)) >> make_uint2 (16U);
}

static __device__ uint noiseTexel_0(uint address_0, uint variable_0)
{
    uint _S207 = address_0 >> 22U;
    uint _S208 = _S207 / 32U;
    uint _S209 = (fkBlueNoiseSize());
    uint _S210 = variable_0 & 2147483647U;
    uint _S211 = stream(_S208, _S210);
    uint2  _S212 = make_uint2 (address_0 & 2047U, (address_0 >> 11U) & 2047U);
    uint2  _S213 = noiseOffset(_S210, _S209);
    uint2  _S214 = _S212 + _S213;
    uint2  _S215 = noiseOffset(4096U + _S208, _S209);
    uint2  _S216 = (_S214 + _S215 + make_uint2 (_S211, _S211 >> 16U)) & make_uint2 (_S209 - 1U);
    uint _S217 = (fkBlueNoise((_S216.x), (_S216.y), ((_S207 + ((_S208 * 2654435769U) >> 27U)) % 32U)));
    return _S217;
}

struct Random
{
    uint state;
    float value;
};

static __device__ Random Random_x24init_0(uint state_0, float value_0)
{
    Random _S218;
    (&_S218)->state = state_0;
    (&_S218)->value = value_0;
    return _S218;
}

__device__ Random pcg(uint state_1)
{
    uint _S219 = hash(state_1);
    float value_1 = float(_S219 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S219, value_1);
}

static __device__ float noiseValue_0(uint rank_0)
{
    return (float(rank_0 & 65535U) + 0.5f) / 6.5536e+04f;
}

__device__ __noinline__ float2  drawPair(uint address_1, uint variable_1)
{
    uint _S220 = noiseTexel_0(address_1, variable_1);
    bool _S221 = _S220 == 4294967295U;
    if(_S221)
    {
        uint _S222 = stream(address_1, variable_1);
        Random _S223 = pcg(_S222);
        Random _S224 = pcg(_S223.state);
        return make_float2 (_S223.value, _S224.value);
    }
    float _S225 = noiseValue_0(_S220);
    float _S226 = noiseValue_0(_S220 >> 16U);
    return make_float2 (_S225, _S226);
}

static __device__ SkySample SkySample_x24init_0(float3  dir_6, float3  radiance_0, float3  color_0, uint random_state_2)
{
    SkySample _S227;
    (&_S227)->dir = dir_6;
    (&_S227)->radiance = radiance_0;
    (&_S227)->color = color_0;
    (&_S227)->random_state = random_state_2;
    return _S227;
}

__device__ static const FixedArray<float, 243>  SPECTRAL_PRIMARIES_0 = { {
    0.028201999142766f, 9.99999997475242708e-07f, 0.97179698944091797f, 0.02820000052452087f, 0.0f, 0.97180002927780151f, 0.02819300070405006f, 0.0f, 0.97180700302124023f, 0.0281750001013279f, 0.0f, 0.9718250036239624f, 0.02813299931585789f, 0.0f, 0.97186702489852905f, 0.02804199978709221f, 0.0f, 0.9719579815864563f, 0.02786399982869625f, 0.0f, 0.97213602066040039f, 0.0275299996137619f, 0.0f, 0.9724699854850769f, 0.02692800015211105f, 0.0f, 0.97307199239730835f, 0.02592499926686287f, 0.0f, 0.97407501935958862f, 0.02444599941372871f, 0.0f, 0.97555398941040039f, 0.02258899994194508f, 0.0f, 0.97741097211837769f, 0.02068600058555603f, 0.0f, 0.97931402921676636f, 0.01939599961042404f, 0.0f, 0.98060399293899536f, 0.01972600072622299f, 0.0f, 0.9802740216255188f, 0.02305700071156025f, 0.0f, 0.97694301605224609f, 0.0282990001142025f, 0.00548999989405274f, 0.96621102094650269f, 0.02276800014078617f, 0.04560500010848045f, 0.93162697553634644f, 0.0118180001154542f, 0.11352799832820892f, 0.87465399503707886f, 0.00192399998195469f, 0.20037899911403656f, 0.79769700765609741f, 0.0f, 0.29692500829696655f, 0.70307499170303345f, 0.0f, 0.40064999461174011f, 0.5993499755859375f, 0.0f, 0.50742298364639282f, 0.49257698655128479f, 0.0f, 0.61289197206497192f, 0.38710799813270569f, 0.0f, 0.71311402320861816f, 0.28688600659370422f, 0.0f, 0.8042140007019043f, 0.1957859992980957f, 0.0f, 0.88220900297164917f, 0.11779099702835083f, 0.0f, 0.94313102960586548f, 0.05686900019645691f, 0.0f, 0.98336499929428101f, 0.01663500070571899f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99855601787567139f, 0.00144400005228817f, 0.0f, 0.97892600297927856f, 0.02107400074601173f, 0.03028500080108643f, 0.92923498153686523f, 0.04047999903559685f, 0.10447199642658234f, 0.84615302085876465f, 0.04937500134110451f, 0.21104000508785248f, 0.73897498846054077f, 0.04998499900102615f, 0.33820000290870667f, 0.61719298362731934f, 0.04460699856281281f, 0.47420701384544373f, 0.49019300937652588f, 0.03559999912977219f, 0.60847699642181396f, 0.3664110004901886f, 0.02511199936270714f, 0.73185497522354126f, 0.25317299365997314f, 0.01497200038284063f, 0.83687901496887207f, 0.15642799437046051f, 0.00669299997389317f, 0.91802400350570679f, 0.08053100109100342f, 0.00144499994348735f, 0.97194302082061768f, 0.02805699966847897f, 0.0f, 0.99879997968673706f, 0.00120000005699694f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999701976776123f, 9.99999997475242708e-07f, 1.99999999495048542e-06f, 0.99999499320983887f, 1.99999999495048542e-06f, 3.00000010611256585e-06f, 0.99999302625656128f, 1.99999999495048542e-06f, 4.99999987368937582e-06f, 0.99998897314071655f, 3.99999998990097083e-06f, 7.00000009601353668e-06f, 0.9999840259552002f, 6.00000021222513169e-06f, 0.00000999999974738f, 0.99997901916503906f, 0.0000079999999798f, 0.00001299999985349f, 0.99997401237487793f, 0.00000999999974738f, 0.0000159999999596f, 0.99997299909591675f, 0.00001200000042445f, 0.00001499999962107f, 0.99996697902679443f, 0.00001499999962107f, 0.00001800000063668f, 0.9999690055847168f, 0.00001499999962107f, 0.0000159999999596f, 0.9999619722366333f, 0.00001700000029814f, 0.00002099999983329f
} };
__device__ float upsample(float3  rgb_0, float wavelength_0)
{
    float _S228 = clamp_0((wavelength_0 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S229 = (U32_min((uint(_S228)), (79U)));
    uint _S230 = 3U * _S229;
    float3  _S231 = make_float3 (SPECTRAL_PRIMARIES_0[_S230], SPECTRAL_PRIMARIES_0[_S230 + 1U], SPECTRAL_PRIMARIES_0[_S230 + 2U]);
    float3  _S232 = make_float3 (SPECTRAL_PRIMARIES_0[_S230 + 3U], SPECTRAL_PRIMARIES_0[_S230 + 4U], SPECTRAL_PRIMARIES_0[_S230 + 5U]);
    return dot_0(rgb_0, _S231 + (_S232 - _S231) * make_float3 (_S228 - float(_S229)));
}

__device__ BSDFMaterial atWavelength(BSDFMaterial material_0, float wavelength_1)
{
    BSDFMaterial at_0 = material_0;
    float _S233 = upsample(material_0.albedo, wavelength_1);
    float3  _S234 = make_float3 (_S233);
    (&at_0)->albedo = _S234;
    float _S235 = upsample(material_0.emissive, wavelength_1);
    float3  _S236 = make_float3 (_S235);
    (&at_0)->emissive = _S236;
    float _S237 = upsample(material_0.absorption, wavelength_1);
    float3  _S238 = make_float3 (_S237);
    (&at_0)->absorption = _S238;
    float _S239 = upsample(material_0.specular_tint, wavelength_1);
    float3  _S240 = make_float3 (_S239);
    (&at_0)->specular_tint = _S240;
    float _S241 = upsample(material_0.translucent, wavelength_1);
    float3  _S242 = make_float3 (_S241);
    (&at_0)->translucent = _S242;
    float _S243 = upsample(material_0.sheen, wavelength_1);
    float3  _S244 = make_float3 (_S243);
    (&at_0)->sheen = _S244;
    float _S245 = upsample(material_0.coat_tint, wavelength_1);
    float3  _S246 = make_float3 (_S245);
    (&at_0)->coat_tint = _S246;
    return at_0;
}

__device__ BSDFMaterial pathMaterial(BSDFMaterial material_1, float wavelength_2)
{
    bool _S247 = wavelength_2 > 0.0f;
    BSDFMaterial at_1;
    if(_S247)
    {
        BSDFMaterial _S248 = atWavelength(material_1, wavelength_2);
        at_1 = _S248;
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
    float _S249 = (F32_max((material_2.roughness), (blur_0)));
    (&rough_0)->roughness = _S249;
    float _S250 = (F32_max((material_2.coat_roughness), (blur_0)));
    (&rough_0)->coat_roughness = _S250;
    return rough_0;
}

static __device__ float3  negate_0(float3  x_9)
{
    return - x_9;
}

static __device__ float sign_0(float e_0)
{
    bool _S251 = e_0 < 0.0f;
    float _S252 = _slang_select(_S251, -1.0f,0.0f);
    bool _S253 = e_0 > 0.0f;
    float _S254 = _slang_select(_S253, 1.0f,_S252);
    return _S254;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S255;
    (&_S255)->tangent = tangent_0;
    (&_S255)->alphas = alphas_0;
    return _S255;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_3, float3  n_i_0)
{
    float3  _S256;
    float _S257 = material_3.roughness;
    float _S258 = _S257 * _S257;
    bool _S259 = (material_3.anisotropy) == 0.0f;
    bool _S260;
    if(_S259)
    {
        _S260 = true;
    }
    else
    {
        _S260 = !(_S258 > 0.0f);
    }
    if(_S260)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    for(;;)
    {
        float3  _S261 = material_3.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_3.tangent));
        bool _S262 = (dot_0(_S261, _S261)) > 0.0f;
        if(_S262)
        {
            float3  _S263 = ((((_S261)) * make_float3(rnorm3df(((_S261)).x, ((_S261)).y, ((_S261)).z))));
            _S256 = _S263;
            break;
        }
        float3  _S264 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
        float3  _S265 = ((((_S264)) * make_float3(rnorm3df(((_S264)).x, ((_S264)).y, ((_S264)).z))));
        _S256 = _S265;
        break;
    }
    float _S266 = 6.28318548202514648f * material_3.anisotropic_rotation;
    float _S267 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_3.anisotropy))))));
    float _S268 = 1.0f / _S267;
    bool _S269 = (material_3.anisotropy) < 0.0f;
    float _S270 = _slang_select(_S269, _S268,_S267);
    return AnisotropicFrame_x24init_0(_S256 * make_float3 ((F32_cos((_S266)))) + cross_0(n_i_0, _S256) * make_float3 ((F32_sin((_S266)))), make_float2 (_S258 / _S270, _S258 * _S270));
}

__device__ float3  anisotropicLocal(float3  w_0, float3  t_3, float3  n_3)
{
    return make_float3 (dot_0(w_0, t_3), dot_0(w_0, cross_0(n_3, t_3)), dot_0(w_0, n_3));
}

static __device__ float unshared_0(float x_10)
{
    return x_10;
}

__device__ float3  sampleGGXVNDF(float3  Ve_0, float alpha_0, float U1_0, float U2_0)
{
    float3  _S271 = make_float3 (alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z);
    float3  _S272 = ((((_S271)) * make_float3(rnorm3df(((_S271)).x, ((_S271)).y, ((_S271)).z))));
    float _S273 = _S272.x;
    float _S274 = _S272.y;
    float _S275 = _S273 * _S273 + _S274 * _S274;
    float3  _S276 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S277 = make_float3 (- _S274, _S273, 0.0f);
    float _S278 = (rsqrtf((_S275)));
    float3  _S279 = _S277 * make_float3 (_S278);
    bool _S280 = _S275 > 0.0f;
    float3  _S281 = _slang_select(_S280, _S279,_S276);
    float3  _S282 = cross_0(_S272, _S281);
    float _S283 = (F32_sqrt((U1_0)));
    float _S284 = 6.28318548202514648f * U2_0;
    float _S285 = _S283 * (F32_cos((_S284)));
    float t2_0 = _S283 * (F32_sin((_S284)));
    float _S286 = 0.5f * (1.0f + _S272.z);
    float t2_1 = (1.0f - _S286) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S285 * _S285)))))) + _S286 * t2_0;
    float3  _S287 = make_float3 (_S285) * _S281 + make_float3 (t2_1) * _S282;
    float _S288 = unshared_0(_S285);
    float _S289 = unshared_0(_S285);
    float3  _S290 = _S287 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S288 * _S289 - t2_1 * t2_1))))))) * _S272;
    float3  _S291 = make_float3 (alpha_0 * _S290.x, alpha_0 * _S290.y, (F32_max((0.0f), (_S290.z))));
    float3  _S292 = ((((_S291)) * make_float3(rnorm3df(((_S291)).x, ((_S291)).y, ((_S291)).z))));
    return _S292;
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_2, float3  n_i_1, float alpha_1, AnisotropicFrame frame_0, uint * random_state_3, uint first_1)
{
    float2  _S293 = drawPair(*random_state_3, first_1);
    bool _S294 = !((frame_0.alphas.x) > 0.0f);
    float3  tangent_1;
    float2  alphas_1;
    if(_S294)
    {
        float3  a_2 = make_float3 (0.0f, 1.0f, 0.0f);
        bool _S295 = (F32_abs((dot_0(n_i_1, a_2)))) > 0.9999847412109375f;
        if(_S295)
        {
            float3  _S296 = make_float3 (1.0f, 0.0f, 0.0f);
            tangent_1 = _S296;
        }
        else
        {
            tangent_1 = a_2;
        }
        float3  _S297 = cross_0(n_i_1, tangent_1);
        float3  _S298 = ((((_S297)) * make_float3(rnorm3df(((_S297)).x, ((_S297)).y, ((_S297)).z))));
        float2  _S299 = make_float2 (alpha_1);
        tangent_1 = _S298;
        alphas_1 = _S299;
    }
    else
    {
        tangent_1 = frame_0.tangent;
        alphas_1 = frame_0.alphas;
    }
    float3  _S300 = anisotropicLocal(v_2, tangent_1, n_i_1);
    float _S301 = alphas_1.x;
    float _S302 = alphas_1.y;
    float3  _S303 = sampleGGXVNDF(make_float3 (_S301 * _S300.x, _S302 * _S300.y, _S300.z), 1.0f, _S293.x, _S293.y);
    float3  _S304 = make_float3 (_S301 * _S303.x, _S302 * _S303.y, _S303.z);
    float3  _S305 = ((((_S304)) * make_float3(rnorm3df(((_S304)).x, ((_S304)).y, ((_S304)).z))));
    return make_float3 (_S305.x) * tangent_1 + make_float3 (_S305.y) * cross_0(n_i_1, tangent_1) + make_float3 (_S305.z) * n_i_1;
}

struct CoatFrame
{
    float3  normal;
    float alpha;
    float ior;
};

static __device__ CoatFrame CoatFrame_x24init_0(float3  normal_3, float alpha_2, float ior_0)
{
    CoatFrame _S306;
    (&_S306)->normal = normal_3;
    (&_S306)->alpha = alpha_2;
    (&_S306)->ior = ior_0;
    return _S306;
}

__device__ __forceinline__ CoatFrame coatFrame(BSDFMaterial material_4, float3  n_4)
{
    CoatFrame _S307 = CoatFrame_x24init_0(make_float3 (0.0f), 0.0f, 0.0f);
    bool _S308 = (material_4.coat) > 0.0f;
    CoatFrame frame_1;
    if(_S308)
    {
        float3  _S309 = material_4.coat_normal;
        bool _S310 = (dot_0(_S309, _S309)) > 0.0f;
        float3  n_c_0;
        if(_S310)
        {
            float3  _S311 = material_4.coat_normal;
            float3  _S312 = ((((_S311)) * make_float3(rnorm3df(((_S311)).x, ((_S311)).y, ((_S311)).z))));
            n_c_0 = _S312;
        }
        else
        {
            n_c_0 = n_4;
        }
        float _S313 = sign_0(dot_0(n_c_0, n_4));
        float _S314 = material_4.coat_roughness;
        CoatFrame _S315 = CoatFrame_x24init_0(n_c_0 * make_float3 (_S313), _S314 * _S314, (F32_max((material_4.coat_ior), (1.00999999046325684f))));
        frame_1 = _S315;
    }
    else
    {
        frame_1 = _S307;
    }
    return frame_1;
}

__device__ __forceinline__ float3  coatHalf(float3  v_3, CoatFrame coat_frame_0, uint random_state_4)
{
    bool _S316 = !((dot_0(coat_frame_0.normal, v_3)) > 0.0f);
    if(_S316)
    {
        return make_float3 (0.0f);
    }
    uint state_2 = random_state_4;
    float3  _S317 = sampleHalfVector(v_3, coat_frame_0.normal, coat_frame_0.alpha, AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f)), &state_2, 1U);
    return _S317;
}

static __device__ Facets Facets_x24init_0(float3  h_0, float3  coat_h_0)
{
    Facets _S318;
    (&_S318)->h = h_0;
    (&_S318)->coat_h = coat_h_0;
    return _S318;
}

__device__ __forceinline__ Facets drawFacets(float3  in_dir_0, float3  n_5, BSDFMaterial material_5, uint random_state_5)
{
    float3  _S319 = negate_0(in_dir_0);
    float _S320 = sign_0(dot_0(n_5, _S319));
    float3  _S321 = n_5 * make_float3 (_S320);
    uint state_3 = random_state_5;
    float _S322 = material_5.roughness;
    float _S323 = _S322 * _S322;
    AnisotropicFrame _S324 = anisotropicFrame(material_5, _S321);
    float3  _S325 = sampleHalfVector(_S319, _S321, _S323, _S324, &state_3, 0U);
    CoatFrame _S326 = coatFrame(material_5, _S321);
    float3  _S327 = coatHalf(_S319, _S326, random_state_5);
    return Facets_x24init_0(_S325, _S327);
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S328;
    (&_S328)->on = on_0;
    (&_S328)->albedo = albedo_0;
    return _S328;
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
    SheenProfile _S329 = SheenProfile_x24init_0(false, 0.0f);
    float _S330 = rgb_to_greyscale(material_6.sheen);
    bool _S331 = _S330 > 0.0f;
    SheenProfile profile_0;
    if(_S331)
    {
        float _S332 = clamp_0((F32_sqrt(((F32_max((dot_0(n_i_2, v_4)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S333 = (U32_min((uint(_S332)), (22U)));
        float _S334 = (F32_sqrt((0.05000000074505806f)));
        float _S335 = (F32_sqrt((0.00999999977648258f)));
        bool _S336 = (material_6.velvet) > 0.0f;
        float _S337 = _slang_select(_S336, _S335,_S334);
        float _S338 = (clamp_0((F32_sqrt(((F32_max((material_6.sheen_roughness), (0.0f)))))), _S337, 1.0f) - _S337) / (1.0f - _S337) * 23.0f;
        uint _S339 = (U32_min((uint(_S338)), (22U)));
        uint _S340 = _S333 * 24U + _S339;
        float _S341 = _S332 - float(_S333);
        float _S342 = _S338 - float(_S339);
        if(_S336)
        {
            uint _S343 = _S340 + 24U;
            float _S344 = VELVET_ALBEDO_0[_S340] + (VELVET_ALBEDO_0[_S343] - VELVET_ALBEDO_0[_S340]) * _S341;
            uint _S345 = _S340 + 1U;
            float _S346 = VELVET_ALBEDO_0[_S345] + (VELVET_ALBEDO_0[_S343 + 1U] - VELVET_ALBEDO_0[_S345]) * _S341;
            SheenProfile _S347 = SheenProfile_x24init_0(true, _S344 + (_S346 - _S344) * _S342);
            profile_0 = _S347;
        }
        else
        {
            uint _S348 = _S340 + 24U;
            float _S349 = SHEEN_ALBEDO_0[_S340] + (SHEEN_ALBEDO_0[_S348] - SHEEN_ALBEDO_0[_S340]) * _S341;
            uint _S350 = _S340 + 1U;
            float _S351 = SHEEN_ALBEDO_0[_S350] + (SHEEN_ALBEDO_0[_S348 + 1U] - SHEEN_ALBEDO_0[_S350]) * _S341;
            SheenProfile _S352 = SheenProfile_x24init_0(true, (F32_exp((_S349 + (_S351 - _S349) * _S342))));
            profile_0 = _S352;
        }
    }
    else
    {
        profile_0 = _S329;
    }
    return profile_0;
}

static __device__ float3  max_0(float3  x_11, float3  y_3)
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
        *_slang_vector_get_element_ptr(&result_3, i_3) = (F32_max((_slang_vector_get_element(x_11, i_3)), (_slang_vector_get_element(y_3, i_3))));
        i_3 = i_3 + int(1);
    }
    return result_3;
}

static __device__ float3  min_1(float3  x_12, float3  y_4)
{
    float3  result_4;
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
        *_slang_vector_get_element_ptr(&result_4, i_4) = (F32_min((_slang_vector_get_element(x_12, i_4)), (_slang_vector_get_element(y_4, i_4))));
        i_4 = i_4 + int(1);
    }
    return result_4;
}

static __device__ float3  clamp_1(float3  x_13, float3  minBound_1, float3  maxBound_1)
{
    return min_1(max_0(x_13, minBound_1), maxBound_1);
}

static __device__ float3  mix_0(float3  e1_0, float3  e2_0, float e3_0)
{
    return e1_0 * make_float3 (1.0f - e3_0) + e2_0 * make_float3 (e3_0);
}

__device__ __forceinline__ float3  coatSeries(CoatFrame coat_frame_1, BSDFMaterial material_7)
{
    float3  _S353 = make_float3 (0.0f);
    bool _S354 = (coat_frame_1.ior) > 0.0f;
    float3  series_0;
    if(_S354)
    {
        float _S355 = coat_frame_1.ior * coat_frame_1.ior;
        float _S356 = _S355 * _S355;
        float _S357 = coat_frame_1.ior - 1.0f;
        float _S358 = coat_frame_1.ior + 1.0f;
        float _S359 = _S355 - 1.0f;
        float _S360 = _S355 + 1.0f;
        float _S361 = _S356 - 1.0f;
        float _S362 = _S360 * _S361;
        float _S363 = 0.5f + _S357 * (3.0f * coat_frame_1.ior + 1.0f) / (6.0f * _S358 * _S358) + _S355 * _S359 * _S359 / (_S360 * _S360 * _S360) * (F32_log((_S357 / _S358))) - 2.0f * _S355 * coat_frame_1.ior * (_S355 + 2.0f * coat_frame_1.ior - 1.0f) / _S362 + 8.0f * _S356 * (_S356 + 1.0f) / (_S362 * _S361) * (F32_log((coat_frame_1.ior)));
        float _S364 = 1.0f - (1.0f - _S363) / _S355;
        float3  _S365 = make_float3 (1.0f) - material_7.albedo;
        float3  _S366 = clamp_1(material_7.albedo + _S365 / make_float3 (21.0f) - (make_float3 (1.0f) - material_7.specular_tint) * (material_7.albedo + _S365 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S353, make_float3 (1.0f));
        float3  _S367 = mix_0(material_7.albedo, _S366, material_7.metallic);
        float3  _S368 = material_7.coat_tint;
        float3  _S369 = _S368 * _S368 * make_float3 (1.0f - _S364) / (make_float3 (1.0f) - _S367 * make_float3 (_S364));
        series_0 = _S369;
    }
    else
    {
        series_0 = _S353;
    }
    return series_0;
}

__device__ __forceinline__ float3  reflectedHalf(float3  in_dir_1, float3  out_dir_0)
{
    float3  _S370 = negate_0(in_dir_1);
    float3  _S371 = _S370 + out_dir_0;
    float3  _S372 = ((((_S371)) * make_float3(rnorm3df(((_S371)).x, ((_S371)).y, ((_S371)).z))));
    return _S372;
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
    float _S373 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S374 = eta_i_0 / eta_o_0 * _S373;
    bool _S375 = _S374 < 1.0f;
    float kr_0;
    if(_S375)
    {
        float _S376 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S374 * _S374))))));
        bool _S377 = eta_i_0 == eta_o_0;
        float _S378 = _slang_select(_S377, cos_theta_0,_S376);
        float _S379 = eta_o_0 * cos_theta_0;
        float _S380 = eta_i_0 * _S378;
        float _S381 = (_S379 - _S380) / (_S379 + _S380);
        float _S382 = eta_i_0 * cos_theta_0;
        float _S383 = eta_o_0 * _S378;
        float _S384 = (_S382 - _S383) / (_S382 + _S383);
        float _S385 = (_S381 * _S381 + _S384 * _S384) / 2.0f;
        kr_0 = _S385;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

static __device__ float3  refract_0(float3  i_5, float3  n_6, float eta_0)
{
    float _S386 = dot_0(n_6, i_5);
    float _S387 = 1.0f - eta_0 * eta_0 * (1.0f - _S386 * _S386);
    if(_S387 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_5 - make_float3 (eta_0 * _S386 + (F32_sqrt((_S387)))) * n_6;
}

static __device__ float3  reflect_0(float3  i_6, float3  n_7)
{
    return i_6 - make_float3 (2.0f * dot_0(n_7, i_6)) * n_7;
}

__device__ float anisotropicG1(float3  w_1, float2  alphas_2)
{
    float _S388 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S388 / (_S388 + length_0(make_float3 (alphas_2.x * w_1.x, alphas_2.y * w_1.y, _S388)));
}

__device__ float smithG1(float alpha_3, float n_dot_x_0)
{
    bool _S389 = !(alpha_3 > 0.0f);
    if(_S389)
    {
        return 1.0f;
    }
    float _S390 = alpha_3 * alpha_3;
    return 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S390 + (1.0f - _S390) * n_dot_x_0 * n_dot_x_0))));
}

__device__ float maskingG1(float3  l_0, float3  n_i_3, float side_0, float alpha_4, AnisotropicFrame frame_2)
{
    bool _S391 = (frame_2.alphas.x) > 0.0f;
    if(_S391)
    {
        float3  _S392 = anisotropicLocal(l_0, frame_2.tangent, n_i_3 * make_float3 (side_0));
        float _S393 = anisotropicG1(_S392, frame_2.alphas);
        return _S393;
    }
    float _S394 = smithG1(alpha_4, (F32_max((side_0 * dot_0(n_i_3, l_0)), (0.0f))));
    return _S394;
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
    HalfTerms_0 _S395;
    (&_S395)->v_dot_h_0 = v_dot_h_1;
    (&_S395)->refracted_1 = refracted_2;
    (&_S395)->F_dielectric_0 = F_dielectric_1;
    (&_S395)->G1_l_0 = G1_l_1;
    return _S395;
}

struct CoatLayer_0
{
    float3  coat_0;
    float3  up_0;
    float3  through_0;
};

static __device__ CoatLayer_0 CoatLayer_x24init_0(float3  coat_1, float3  up_1, float3  through_1)
{
    CoatLayer_0 _S396;
    (&_S396)->coat_0 = coat_1;
    (&_S396)->up_0 = up_1;
    (&_S396)->through_0 = through_1;
    return _S396;
}

__device__ __forceinline__ float coatFresnel(float3  in_dir_2, float3  v_5, float3  coat_h_1, CoatFrame coat_frame_2, float eta_i_1, bool behind_0)
{
    float _S397 = dot_0(coat_frame_2.normal, reflect_0(in_dir_2, coat_h_1));
    float _S398 = (F32_abs((dot_0(v_5, coat_h_1))));
    float _S399 = eta_i_1 / coat_frame_2.ior * (F32_sqrt(((F32_max((1.0f - _S398 * _S398), (0.0f))))));
    float _S400 = (F32_sqrt(((F32_max((1.0f - _S399 * _S399), (0.0f))))));
    float _S401 = _slang_select(behind_0, _S400,_S398);
    float _S402 = _slang_select(behind_0, coat_frame_2.ior,1.0f);
    float _S403 = _slang_select(behind_0, 1.0f,coat_frame_2.ior);
    float _S404 = fresnel(_S401, _S402, _S403);
    float _S405 = smithG1(coat_frame_2.alpha, _S397);
    float _S406 = _S404 * _S405;
    bool _S407 = _S397 > 0.0f;
    float _S408 = _slang_select(_S407, _S406,0.0f);
    return _S408;
}

static __device__ Weights Weights_x24init_0(float v_dot_h_2, float3  refracted_3, float3  F_0, float reflect_weight_0, float3  diffuse_weight_0, float3  refract_weight_0, float p_diffuse_0, float p_reflect_0, float p_refract_0, float p_sheen_velvet_0, float p_toon_0, float3  sheen_0, float3  toon_0, float3  coat_2, float p_coat_0, float translucent_share_0)
{
    Weights _S409;
    (&_S409)->v_dot_h = v_dot_h_2;
    (&_S409)->refracted = refracted_3;
    (&_S409)->F = F_0;
    (&_S409)->reflect_weight = reflect_weight_0;
    (&_S409)->diffuse_weight = diffuse_weight_0;
    (&_S409)->refract_weight = refract_weight_0;
    (&_S409)->p_diffuse = p_diffuse_0;
    (&_S409)->p_reflect = p_reflect_0;
    (&_S409)->p_refract = p_refract_0;
    (&_S409)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S409)->p_toon = p_toon_0;
    (&_S409)->sheen = sheen_0;
    (&_S409)->toon = toon_0;
    (&_S409)->coat = coat_2;
    (&_S409)->p_coat = p_coat_0;
    (&_S409)->translucent_share = translucent_share_0;
    return _S409;
}

static __device__ bool any_0(bool3  x_14)
{
    bool result_5 = false;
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
        if(result_5)
        {
            result_5 = true;
        }
        else
        {
            result_5 = (bool((_slang_vector_get_element(x_14, i_7))));
        }
        i_7 = i_7 + int(1);
    }
    return result_5;
}

__device__ float translucentShare(BSDFMaterial material_8)
{
    float _S410 = rgb_to_greyscale(material_8.translucent);
    float _S411 = rgb_to_greyscale(material_8.albedo);
    float _S412 = _S410 / (_S411 + _S410);
    bool _S413 = _S410 > 0.0f;
    float _S414 = _slang_select(_S413, _S412,0.0f);
    return _S414;
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_3, float3  v_6, float3  n_i_4, float3  h_1, float3  coat_h_2, float3  ggx_n_0, float3  coat_n_0, AnisotropicFrame frame_3, SheenProfile sheen_profile_0, CoatFrame coat_frame_3, float3  coat_series_0, BSDFMaterial material_9, float eta_i_2, float eta_o_1)
{
    float _S415 = (F32_min(((F32_sqrt((material_9.specular_level))) * (F32_abs((eta_i_2 - eta_o_1))) / (eta_i_2 + eta_o_1)), (0.9999847412109375f)));
    float _S416 = _S415 * _S415;
    float _S417 = (1.0f + _S415) / (1.0f - _S415);
    float3  _S418 = make_float3 (1.0f);
    float3  _S419 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  scale_0;
    if(sheen_profile_0.on)
    {
        float _S420 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S421 = make_float3 (1.0f) - material_9.sheen * make_float3 (_S420);
        float _S422 = rgb_to_greyscale(material_9.sheen);
        float _S423 = _S422 * _S420;
        float3  _S424 = material_9.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S423;
        sheen_1 = _S424;
        scale_0 = _S421;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S419;
        scale_0 = _S418;
    }
    float _S425 = (F32_abs((material_9.toon.x)));
    bool _S426 = _S425 > 0.0f;
    float toon_component_0;
    float3  toon_1;
    if(_S426)
    {
        float _S427 = (F32_min((_S425), (1.0f)));
        float3  scale_1 = scale_0 * make_float3 (1.0f - _S427);
        float _S428 = rgb_to_greyscale(material_9.albedo);
        float _S429 = _S427 * _S428;
        float3  _S430 = make_float3 (_S427) * material_9.albedo;
        toon_component_0 = _S429;
        toon_1 = _S430;
        scale_0 = scale_1;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S419;
    }
    bool _S431 = (material_9.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S431)
    {
        float _S432 = frame_3.alphas.x;
        float _S433 = (F32_sqrt(((F32_min((_S432), (frame_3.alphas.y))))));
        bool _S434 = _S432 > 0.0f;
        float _S435 = _slang_select(_S434, _S433,material_9.roughness);
        float _S436 = _S435 * _S435;
        float _S437 = (F32_pow((_S436), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S436) / (1.0f + 1.28094995021820068f * _S436);
        bool _S438 = _S436 > 0.0f;
        float _S439 = _slang_select(_S438, _S437,0.0f);
        float _S440 = clamp_0(dot_0(n_i_4, v_6), 0.0f, 1.0f);
        float _S441 = _S436 * _S435;
        float _S442 = (F32_min((1.00064504146575928f - _S435 * (0.00375499995425344f + _S440 * (-0.04133399948477745f + _S440 * (-0.90938502550125122f + _S440 * 0.35275399684906006f))) - _S436 * (0.27602800726890564f + _S440 * (1.27023398876190186f + _S440 * 0.04740000143647194f)) - _S441 * (0.31452900171279907f - _S440 * 0.34830701351165771f) + _S441 * _S435 * 0.27229699492454529f), (1.0f)));
        float3  _S443 = make_float3 (1.0f) - material_9.albedo;
        float3  _S444 = clamp_1(material_9.albedo + _S443 / make_float3 (21.0f) - (make_float3 (1.0f) - material_9.specular_tint) * (material_9.albedo + _S443 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S419, _S418);
        float3  _S445 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - _S444 * make_float3 (_S439)), make_float3 (1.0f / (F32_max((_S442), (0.0000152587890625f)))));
        rebounce_0 = _S445;
    }
    else
    {
        rebounce_0 = _S418;
    }
    float _S446 = dot_0(h_1, v_6);
    float _S447 = (F32_abs((_S446)));
    bool _S448 = eta_i_2 > eta_o_1;
    float _S449 = _slang_select(_S448, _S417,1.0f);
    float _S450 = _slang_select(_S448, 1.0f,_S417);
    float _S451 = fresnel(_S447, _S449, _S450);
    float _S452 = eta_i_2 * eta_i_2;
    float _S453 = eta_o_1 * eta_o_1;
    bool _S454 = (_S452 * (1.0f - _S446 * _S446)) >= _S453;
    float3  _S455 = material_9.specular_tint * make_float3 (_S416);
    float3  _S456 = make_float3 (1.0f) - _S455;
    float _S457 = 1.0f - _S416;
    float3  _S458 = _S455 + _S456 * make_float3 (_S451 - _S416) / make_float3 (_S457);
    float3  _S459 = _slang_select(_S454, _S418,_S458);
    bool _S460 = (material_9.transmission) > 0.0f;
    bool _S461;
    if(_S460)
    {
        _S461 = !_S454;
    }
    else
    {
        _S461 = false;
    }
    float3  refracted_4;
    if(_S461)
    {
        float _S462 = eta_i_2 / eta_o_1;
        float3  _S463 = refract_0(in_dir_3, h_1, _S462);
        float3  _S464 = ((((_S463)) * make_float3(rnorm3df(((_S463)).x, ((_S463)).y, ((_S463)).z))));
        refracted_4 = _S464;
    }
    else
    {
        refracted_4 = _S419;
    }
    float _S465 = 1.0f - material_9.metallic;
    float _S466 = (1.0f - material_9.transmission) * _S465;
    bool _S467 = _S466 > 0.0f;
    float G1_l_2;
    if(_S467)
    {
        float _S468 = material_9.roughness;
        float _S469 = maskingG1(reflect_0(in_dir_3, h_1), n_i_4, 1.0f, _S468 * _S468, frame_3);
        G1_l_2 = _S469;
    }
    else
    {
        G1_l_2 = 0.0f;
    }
    HalfTerms_0 _S470 = HalfTerms_x24init_0(_S446, refracted_4, _S459, G1_l_2);
    CoatLayer_0 _S471 = CoatLayer_x24init_0(_S419, _S418, _S418);
    bool _S472 = (dot_0(coat_h_2, coat_h_2)) > 0.0f;
    CoatLayer_0 layer_0;
    if(_S472)
    {
        float _S473 = coatFresnel(in_dir_3, v_6, coat_h_2, coat_frame_3, eta_i_2, _S448);
        float _S474 = material_9.coat * _S473;
        float3  _S475 = material_9.coat_tint;
        float3  _S476 = _S475 * _S475;
        float3  _S477 = _slang_select(_S448, _S476,_S418);
        float3  _S478 = make_float3 (_S474) * _S477;
        float _S479 = 1.0f - _S473;
        bool _S480 = !_S448;
        float3  _S481 = _slang_select(_S480, coat_series_0,_S418);
        float3  _S482 = mix_0(_S418, make_float3 (_S479) * _S481, material_9.coat);
        float3  _S483 = mix_0(_S418, make_float3 (_S479) * material_9.coat_tint, material_9.coat);
        CoatLayer_0 _S484 = CoatLayer_x24init_0(_S478, _S482, _S483);
        layer_0 = _S484;
    }
    else
    {
        layer_0 = _S471;
    }
    float3  _S485 = scale_0 * layer_0.coat_0;
    float _S486 = rgb_to_greyscale(_S485);
    float3  F_metal_0;
    if(_S431)
    {
        float _S487 = (F32_min(((F32_abs((_S470.v_dot_h_0)))), (1.0f)));
        float _S488 = 1.0f - _S487;
        float _S489 = _S488 * _S488;
        float3  _S490 = make_float3 (1.0f) - material_9.albedo;
        float3  _S491 = material_9.albedo + _S490 * make_float3 (0.46266436576843262f);
        float3  _S492 = clamp_1(material_9.albedo + _S490 * make_float3 (_S489) * make_float3 (_S489) * make_float3 (_S488) - (make_float3 (1.0f) - material_9.specular_tint) * _S491 * make_float3 (_S487) * make_float3 (_S489) * make_float3 (_S489) * make_float3 (_S489) * make_float3 (17.65138435363769531f), _S419, _S418);
        F_metal_0 = _S492;
    }
    else
    {
        F_metal_0 = _S419;
    }
    float3  _S493 = mix_0(_S470.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
    CoatLayer_0 _S494 = layer_0;
    float3  F_1 = _S493 * scale_0 * layer_0.up_0;
    float _S495 = rgb_to_greyscale(F_1);
    float3  _S496 = make_float3 (_S466) * (make_float3 (1.0f) - _S470.F_dielectric_0 * make_float3 (_S470.G1_l_0)) * scale_0;
    float3  _S497 = _S496 * _S494.up_0;
    float _S498 = material_9.transmission * _S465;
    float3  _S499 = make_float3 (_S498) * (make_float3 (1.0f) - _S470.F_dielectric_0) * scale_0;
    CoatLayer_0 _S500 = layer_0;
    float3  _S501 = _S499 * layer_0.through_0;
    float _S502 = (F32_max((_S495), (0.0f)));
    float _S503 = rgb_to_greyscale(_S497);
    float _S504 = (F32_max((_S503), (0.0f)));
    float _S505 = rgb_to_greyscale(_S501);
    float _S506 = length_0(_S470.refracted_1);
    float _S507 = sign_0(_S506);
    float _S508 = (F32_max((_S505 * _S507), (0.0f)));
    float _S509 = _S502 + _S504 + _S508 + toon_component_0 + _S486;
    float _S510 = (F32_min((sheen_component_0), (1.0f)));
    bool _S511 = sheen_component_0 > 0.0f;
    if(_S511)
    {
        _S461 = !(_S509 > 0.0f);
    }
    else
    {
        _S461 = false;
    }
    float _S512 = _slang_select(_S461, 1.0f,_S510);
    float _S513 = (1.0f - _S512) / (F32_max((_S509), (0.0000152587890625f)));
    float _S514 = _S504 * _S513;
    float _S515 = _S502 * _S513;
    float _S516 = _S508 * _S513;
    Weights _S517 = Weights_x24init_0(_S470.v_dot_h_0, _S470.refracted_1, F_1, 1.0f, _S497, _S501, _S514, _S515, _S516, _S512, toon_component_0 * _S513, sheen_1, toon_1, _S485, _S486 * _S513, 0.0f);
    bool _S518 = any_0(ggx_n_0 != h_1);
    Weights leaving_0;
    if(_S518)
    {
        float _S519 = dot_0(ggx_n_0, v_6);
        float _S520 = (F32_abs((_S519)));
        float _S521 = _slang_select(_S448, _S417,1.0f);
        float _S522 = _slang_select(_S448, 1.0f,_S417);
        float _S523 = fresnel(_S520, _S521, _S522);
        bool _S524 = (_S452 * (1.0f - _S519 * _S519)) >= _S453;
        float3  _S525 = _S455 + _S456 * make_float3 (_S523 - _S416) / make_float3 (_S457);
        float3  _S526 = _slang_select(_S524, _S418,_S525);
        if(_S460)
        {
            _S461 = !_S524;
        }
        else
        {
            _S461 = false;
        }
        if(_S461)
        {
            float _S527 = eta_i_2 / eta_o_1;
            float3  _S528 = refract_0(in_dir_3, ggx_n_0, _S527);
            float3  _S529 = ((((_S528)) * make_float3(rnorm3df(((_S528)).x, ((_S528)).y, ((_S528)).z))));
            refracted_4 = _S529;
        }
        else
        {
            refracted_4 = _S419;
        }
        if(_S467)
        {
            float _S530 = material_9.roughness;
            float _S531 = maskingG1(reflect_0(in_dir_3, ggx_n_0), n_i_4, 1.0f, _S530 * _S530, frame_3);
            G1_l_2 = _S531;
        }
        else
        {
            G1_l_2 = 0.0f;
        }
        HalfTerms_0 _S532 = HalfTerms_x24init_0(_S519, refracted_4, _S526, G1_l_2);
        float _S533 = rgb_to_greyscale(_S485);
        if(_S431)
        {
            float _S534 = (F32_min(((F32_abs((_S532.v_dot_h_0)))), (1.0f)));
            float _S535 = 1.0f - _S534;
            float _S536 = _S535 * _S535;
            float3  _S537 = make_float3 (1.0f) - material_9.albedo;
            float3  _S538 = material_9.albedo + _S537 * make_float3 (0.46266436576843262f);
            float3  _S539 = clamp_1(material_9.albedo + _S537 * make_float3 (_S536) * make_float3 (_S536) * make_float3 (_S535) - (make_float3 (1.0f) - material_9.specular_tint) * _S538 * make_float3 (_S534) * make_float3 (_S536) * make_float3 (_S536) * make_float3 (_S536) * make_float3 (17.65138435363769531f), _S419, _S418);
            F_metal_0 = _S539;
        }
        else
        {
            F_metal_0 = _S419;
        }
        float3  _S540 = mix_0(_S532.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
        float3  F_2 = _S540 * scale_0 * _S494.up_0;
        float _S541 = rgb_to_greyscale(F_2);
        float3  _S542 = make_float3 (_S466) * (make_float3 (1.0f) - _S532.F_dielectric_0 * make_float3 (_S532.G1_l_0)) * scale_0 * _S494.up_0;
        float3  _S543 = make_float3 (_S498) * (make_float3 (1.0f) - _S532.F_dielectric_0) * scale_0 * _S500.through_0;
        float _S544 = (F32_max((_S541), (0.0f)));
        float _S545 = rgb_to_greyscale(_S542);
        float _S546 = (F32_max((_S545), (0.0f)));
        float _S547 = rgb_to_greyscale(_S543);
        float _S548 = sign_0(length_0(_S532.refracted_1));
        float _S549 = (F32_max((_S547 * _S548), (0.0f)));
        float _S550 = _S544 + _S546 + _S549 + toon_component_0 + _S533;
        if(_S511)
        {
            _S461 = !(_S550 > 0.0f);
        }
        else
        {
            _S461 = false;
        }
        float _S551 = _slang_select(_S461, 1.0f,_S510);
        float _S552 = (1.0f - _S551) / (F32_max((_S550), (0.0000152587890625f)));
        float _S553 = _S546 * _S552;
        float _S554 = _S544 * _S552;
        float _S555 = _S549 * _S552;
        Weights _S556 = Weights_x24init_0(_S532.v_dot_h_0, _S532.refracted_1, F_2, 1.0f, _S542, _S543, _S553, _S554, _S555, _S551, toon_component_0 * _S552, sheen_1, toon_1, _S485, _S533 * _S552, 0.0f);
        leaving_0 = _S556;
    }
    else
    {
        leaving_0 = _S517;
    }
    bool _S557 = any_0(coat_n_0 != coat_h_2);
    if(_S557)
    {
        _S461 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
    }
    else
    {
        _S461 = false;
    }
    Weights coated_0;
    if(_S461)
    {
        bool _S558 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
        if(_S558)
        {
            float _S559 = coatFresnel(in_dir_3, v_6, coat_n_0, coat_frame_3, eta_i_2, _S448);
            float _S560 = material_9.coat * _S559;
            float3  _S561 = material_9.coat_tint;
            float3  _S562 = _S561 * _S561;
            float3  _S563 = _slang_select(_S448, _S562,_S418);
            float3  _S564 = make_float3 (_S560) * _S563;
            float _S565 = 1.0f - _S559;
            bool _S566 = !_S448;
            float3  _S567 = _slang_select(_S566, coat_series_0,_S418);
            float3  _S568 = mix_0(_S418, make_float3 (_S565) * _S567, material_9.coat);
            float3  _S569 = mix_0(_S418, make_float3 (_S565) * material_9.coat_tint, material_9.coat);
            CoatLayer_0 _S570 = CoatLayer_x24init_0(_S564, _S568, _S569);
            layer_0 = _S570;
        }
        else
        {
            layer_0 = _S471;
        }
        float3  _S571 = scale_0 * layer_0.coat_0;
        float _S572 = rgb_to_greyscale(_S571);
        if(_S431)
        {
            float _S573 = (F32_min(((F32_abs((_S470.v_dot_h_0)))), (1.0f)));
            float _S574 = 1.0f - _S573;
            float _S575 = _S574 * _S574;
            float3  _S576 = make_float3 (1.0f) - material_9.albedo;
            float3  _S577 = material_9.albedo + _S576 * make_float3 (0.46266436576843262f);
            float3  _S578 = clamp_1(material_9.albedo + _S576 * make_float3 (_S575) * make_float3 (_S575) * make_float3 (_S574) - (make_float3 (1.0f) - material_9.specular_tint) * _S577 * make_float3 (_S573) * make_float3 (_S575) * make_float3 (_S575) * make_float3 (_S575) * make_float3 (17.65138435363769531f), _S419, _S418);
            F_metal_0 = _S578;
        }
        else
        {
            F_metal_0 = _S419;
        }
        float3  _S579 = mix_0(_S470.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
        CoatLayer_0 _S580 = layer_0;
        float3  F_3 = _S579 * scale_0 * layer_0.up_0;
        float _S581 = rgb_to_greyscale(F_3);
        float3  _S582 = _S496 * _S580.up_0;
        float3  _S583 = _S499 * layer_0.through_0;
        float _S584 = (F32_max((_S581), (0.0f)));
        float _S585 = rgb_to_greyscale(_S582);
        float _S586 = (F32_max((_S585), (0.0f)));
        float _S587 = rgb_to_greyscale(_S583);
        float _S588 = sign_0(_S506);
        float _S589 = (F32_max((_S587 * _S588), (0.0f)));
        float _S590 = _S584 + _S586 + _S589 + toon_component_0 + _S572;
        if(_S511)
        {
            _S461 = !(_S590 > 0.0f);
        }
        else
        {
            _S461 = false;
        }
        float _S591 = _slang_select(_S461, 1.0f,_S510);
        float _S592 = (1.0f - _S591) / (F32_max((_S590), (0.0000152587890625f)));
        float _S593 = _S586 * _S592;
        float _S594 = _S584 * _S592;
        float _S595 = _S589 * _S592;
        Weights _S596 = Weights_x24init_0(_S470.v_dot_h_0, _S470.refracted_1, F_3, 1.0f, _S582, _S583, _S593, _S594, _S595, _S591, toon_component_0 * _S592, sheen_1, toon_1, _S571, _S572 * _S592, 0.0f);
        coated_0 = _S596;
    }
    else
    {
        coated_0 = _S517;
    }
    float _S597 = translucentShare(material_9);
    return Weights_x24init_0(leaving_0.v_dot_h, leaving_0.refracted, leaving_0.F, leaving_0.reflect_weight, _S517.diffuse_weight, leaving_0.refract_weight, _S517.p_diffuse, leaving_0.p_reflect, leaving_0.p_refract, _S517.p_sheen_velvet, _S517.p_toon, sheen_1, toon_1, coated_0.coat, coated_0.p_coat, _S597);
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_10, Weights w_2)
{
    float _S598 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S599 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S600 = 1.0f - w_2.translucent_share;
    bool _S601 = n_i_dot_l_0 < 0.0f;
    float _S602 = _slang_select(_S601, w_2.translucent_share,_S600);
    float _S603 = _S599 * _S602;
    bool _S604 = (w_2.translucent_share) > 0.0f;
    float _S605 = _slang_select(_S604, _S603,_S598);
    bool _S606 = n_i_dot_v_0 > 0.0f;
    float _S607 = _slang_select(_S606, _S605,0.0f);
    return _S607;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_1, float3  n_i_5, BSDFMaterial material_11, Weights w_3)
{
    bool _S608 = (dot_0(n_i_5, l_1)) < 0.0f;
    float3  _S609 = _slang_select(_S608, material_11.translucent,material_11.albedo);
    float _S610 = 1.0f - w_3.translucent_share;
    float _S611 = _slang_select(_S608, w_3.translucent_share,_S610);
    float3  _S612 = _S609 / make_float3 (_S611);
    bool _S613 = (w_3.translucent_share) > 0.0f;
    float3  _S614 = _slang_select(_S613, _S612,material_11.albedo);
    return w_3.diffuse_weight * _S614 / make_float3 (w_3.p_diffuse);
}

__device__ float anisotropicD(float3  h_2, float2  alphas_3)
{
    float _S615 = alphas_3.x;
    float _S616 = h_2.x / _S615;
    float _S617 = alphas_3.y;
    float _S618 = h_2.y / _S617;
    float _S619 = h_2.z;
    float _S620 = _S616 * _S616 + _S618 * _S618 + _S619 * _S619;
    return 1.0f / (F32_max((3.14159274101257324f * _S615 * _S617 * _S620 * _S620), (1.17549435082228751e-38f)));
}

__device__ float trowbridgeReitz(float alpha_5, float n_dot_h_0)
{
    float _S621 = alpha_5 * alpha_5;
    float _S622 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S621 * n_dot_h_0 * n_dot_h_0;
    return _S621 / (F32_max((3.14159274101257324f * _S622 * _S622), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_7, float3  h_3, float3  n_i_6, float n_i_dot_v_1, float alpha_6, AnisotropicFrame frame_4, float v_dot_h_3)
{
    float _S623 = dot_0(n_i_6, h_3);
    bool _S624 = (frame_4.alphas.x) > 0.0f;
    bool _S625;
    if(_S624)
    {
        float3  _S626 = anisotropicLocal(v_7, frame_4.tangent, n_i_6);
        float _S627 = anisotropicG1(_S626, frame_4.alphas);
        float3  _S628 = anisotropicLocal(h_3, frame_4.tangent, n_i_6);
        float _S629 = anisotropicD(_S628, frame_4.alphas);
        float _S630 = _S627 * _S629;
        float _S631 = _S630 * v_dot_h_3 / n_i_dot_v_1;
        bool _S632 = v_dot_h_3 > 0.0f;
        if(_S632)
        {
            _S625 = _S623 > 0.0f;
        }
        else
        {
            _S625 = false;
        }
        if(_S625)
        {
            _S625 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S625 = false;
        }
        float _S633 = _slang_select(_S625, _S631,0.0f);
        return _S633;
    }
    float _S634 = smithG1(alpha_6, n_i_dot_v_1);
    float _S635 = _S634 * v_dot_h_3;
    float _S636 = trowbridgeReitz(alpha_6, _S623);
    float _S637 = _S635 * _S636 / n_i_dot_v_1;
    bool _S638 = alpha_6 > 0.0f;
    if(_S638)
    {
        _S625 = v_dot_h_3 > 0.0f;
    }
    else
    {
        _S625 = false;
    }
    if(_S625)
    {
        _S625 = _S623 > 0.0f;
    }
    else
    {
        _S625 = false;
    }
    if(_S625)
    {
        _S625 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S625 = false;
    }
    float _S639 = _slang_select(_S625, _S637,0.0f);
    return _S639;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_0, Weights w_4, float eta_i_3, float eta_o_2)
{
    float _S640 = eta_i_3 * w_4.v_dot_h + eta_o_2 * l_dot_h_0;
    float _S641 = w_4.p_refract * pdf_h_0 * eta_o_2 * eta_o_2 * (F32_abs((l_dot_h_0))) / (_S640 * _S640);
    bool _S642 = eta_i_3 != eta_o_2;
    bool _S643;
    if(_S642)
    {
        _S643 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S643 = false;
    }
    float _S644 = _slang_select(_S643, _S641,0.0f);
    return _S644;
}

static __device__ float3  sqrt_0(float3  x_15)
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
        *_slang_vector_get_element_ptr(&result_6, i_8) = (F32_sqrt((_slang_vector_get_element(x_15, i_8))));
        i_8 = i_8 + int(1);
    }
    return result_6;
}

__device__ __forceinline__ float3  refractBSDF(float G1_l_3, BSDFMaterial material_12, Weights w_5)
{
    bool _S645 = (material_12.ior) == 1.0f;
    float _S646 = _slang_select(_S645, 1.0f,G1_l_3);
    return w_5.refract_weight * make_float3 (_S646) * sqrt_0(material_12.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_1, Weights w_6)
{
    float _S647 = w_6.p_reflect * pdf_h_1 / (4.0f * w_6.v_dot_h);
    bool _S648 = pdf_h_1 > 0.0f;
    float _S649 = _slang_select(_S648, _S647,0.0f);
    return _S649;
}

__device__ __forceinline__ float3  reflectBSDF(float G1_l_4, Weights w_7)
{
    float3  _S650 = make_float3 (0.0f);
    float3  _S651 = make_float3 (w_7.reflect_weight * G1_l_4) * w_7.F / make_float3 (w_7.p_reflect);
    bool _S652 = (w_7.p_reflect) > 0.0f;
    float3  _S653 = _slang_select(_S652, _S651,_S650);
    return _S653;
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_8)
{
    float _S654 = w_8.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S655 = n_i_dot_l_1 > 0.0f;
    bool _S656;
    if(_S655)
    {
        _S656 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S656 = false;
    }
    float _S657 = _slang_select(_S656, _S654,0.0f);
    return _S657;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_8, float3  h_4, float3  n_i_7, BSDFMaterial material_13, Weights w_9)
{
    float _S658 = dot_0(n_i_7, h_4);
    float _S659 = (F32_max((dot_0(n_i_7, l_2)), (0.0f)));
    float _S660 = (F32_max((dot_0(n_i_7, v_8)), (0.0f)));
    bool _S661 = (material_13.velvet) > 0.0f;
    float f_0;
    if(_S661)
    {
        float _S662 = (F32_max((material_13.sheen_roughness), (0.00999999977648258f)));
        float _S663 = _S662 * _S662;
        float _S664 = (F32_max((1.0f - _S658 * _S658), (0.0000152587890625f)));
        float _S665 = (F32_exp((- _S658 * _S658 / (_S664 * _S663)))) / (3.14159274101257324f * _S663 * _S664 * _S664) * (F32_min((1.0f), (2.0f * _S658 * (F32_min((_S659), (_S660))) / (F32_max(((F32_abs((dot_0(h_4, v_8))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S659 * _S660), (0.0000152587890625f)));
        f_0 = _S665;
    }
    else
    {
        float _S666 = 1.0f / (F32_max((material_13.sheen_roughness), (0.05000000074505806f)));
        float _S667 = (2.0f + _S666) * (F32_pow(((F32_max((1.0f - _S658 * _S658), (0.0f)))), (0.5f * _S666))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S659 + _S660 - _S659 * _S660)), (0.0000152587890625f)));
        f_0 = _S667;
    }
    return w_9.sheen * make_float3 (f_0 * _S659 * 2.0f * 3.14159274101257324f / w_9.p_sheen_velvet);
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

__device__ __forceinline__ float toonP(float t_4, float a_3, float s_0)
{
    float _S668 = (F32_max((1.0f - (t_4 - a_3) / (F32_max((s_0), (0.0000152587890625f)))), (0.0f)));
    bool _S669 = t_4 < a_3;
    float _S670 = _slang_select(_S669, 1.0f,_S668);
    return _S670;
}

__device__ __forceinline__ float toonIntegral(float t_5, float a_4, float s_1, bool glossy_0)
{
    float _S671 = (F32_min((t_5), (a_4)));
    float _S672 = (F32_sin((_S671)));
    float _S673 = _S672 * _S672 / 2.0f;
    float _S674 = 1.0f - (F32_cos((_S671)));
    float _S675 = _slang_select(glossy_0, _S674,_S673);
    bool _S676 = t_5 > a_4;
    bool _S677;
    if(_S676)
    {
        _S677 = s_1 > 0.0f;
    }
    else
    {
        _S677 = false;
    }
    float integral_0;
    if(_S677)
    {
        if(glossy_0)
        {
            float _S678 = (F32_cos((a_4)));
            float _S679 = (F32_cos((t_5)));
            float integral_1 = _S675 + ((1.0f + a_4 / s_1) * (_S678 - _S679) - ((F32_sin((t_5))) - t_5 * _S679 - ((F32_sin((a_4))) - a_4 * _S678)) / s_1);
            integral_0 = integral_1;
        }
        else
        {
            float _S680 = 2.0f * a_4;
            float _S681 = (F32_cos((_S680)));
            float _S682 = 2.0f * t_5;
            float _S683 = (F32_cos((_S682)));
            float integral_2 = _S675 + ((1.0f + a_4 / s_1) * (_S681 - _S683) / 4.0f - ((F32_sin((_S682))) / 8.0f - t_5 * _S683 / 4.0f - ((F32_sin((_S680))) / 8.0f - a_4 * _S681 / 4.0f)) / s_1);
            integral_0 = integral_2;
        }
    }
    else
    {
        integral_0 = _S675;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_5, float s_2, float b_0, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S684;
    (&_S684)->glossy = glossy_1;
    (&_S684)->a = a_5;
    (&_S684)->s = s_2;
    (&_S684)->b = b_0;
    (&_S684)->norm = norm_0;
    (&_S684)->view = view_0;
    (&_S684)->axis = axis_0;
    return _S684;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_9, float3  n_i_8, BSDFMaterial material_14)
{
    float _S685 = material_14.toon.x;
    bool _S686 = _S685 < 0.0f;
    float _S687 = clamp_0(material_14.toon.y / _S685, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S688 = clamp_0(material_14.toon.z / _S685, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S689 = (F32_min((_S687 + _S688), (1.57079637050628662f)));
    float _S690 = dot_0(n_i_8, v_9);
    float _S691 = toonP((F32_acos(((F32_min((_S690), (1.0f)))))), _S687, _S688);
    float3  axis_1;
    if(_S686)
    {
        float3  _S692 = make_float3 (2.0f * _S690) * n_i_8 - v_9;
        float3  _S693 = ((((_S692)) * make_float3(rnorm3df(((_S692)).x, ((_S692)).y, ((_S692)).z))));
        axis_1 = _S693;
    }
    else
    {
        axis_1 = n_i_8;
    }
    float _S694 = toonIntegral(_S689, _S687, _S688, _S686);
    return ToonProfile_x24init_0(_S686, _S687, _S688, _S689, 6.28318548202514648f * _S694, _S691, axis_1);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_9, ToonProfile profile_1, Weights w_10)
{
    float _S695 = dot_0(n_i_9, l_3);
    float _S696 = dot_0(l_3, profile_1.axis);
    float _S697 = _slang_select(profile_1.glossy, _S696,_S695);
    float _S698 = (F32_acos((clamp_0(_S697, -1.0f, 1.0f))));
    float _S699 = toonP(_S698, profile_1.a, profile_1.s);
    float _S700 = w_10.p_toon * _S699;
    float _S701 = _slang_select(profile_1.glossy, 1.0f,_S695);
    float _S702 = _S700 * _S701 / profile_1.norm;
    bool _S703;
    if(profile_1.glossy)
    {
        _S703 = true;
    }
    else
    {
        _S703 = _S695 > 0.0f;
    }
    float _S704 = _slang_select(_S703, _S702,0.0f);
    return _S704;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_10, ToonProfile profile_2, Weights w_11)
{
    float _S705 = (F32_max((dot_0(n_i_10, l_4)), (0.0f)));
    float _S706 = _slang_select(profile_2.glossy, _S705,profile_2.view);
    return w_11.toon * make_float3 (_S706) / make_float3 (w_11.p_toon);
}

__device__ __forceinline__ float coatPDF(float3  v_10, float3  coat_h_3, CoatFrame coat_frame_4, Weights w_12)
{
    bool _S707 = !((coat_frame_4.alpha) > 0.0f);
    if(_S707)
    {
        return 0.0f;
    }
    float _S708 = dot_0(coat_frame_4.normal, v_10);
    float _S709 = smithG1(coat_frame_4.alpha, _S708);
    float _S710 = trowbridgeReitz(coat_frame_4.alpha, dot_0(coat_frame_4.normal, coat_h_3));
    return w_12.p_coat * (_S709 * _S710 / (4.0f * _S708));
}

__device__ __forceinline__ float3  coatBSDF(Weights w_13)
{
    return w_13.coat / make_float3 (w_13.p_coat);
}

__device__ __forceinline__ void BSDF(float3  in_dir_4, float3  out_dir_1, float3  n_8, BSDFMaterial material_15, float eta_i_4, float eta_o_3, bool refracted_5, Facets facets_0, FixedArray<float3 , 6>  * throughputs_0, FixedArray<float, 6>  * pdfs_0)
{
    float3  _S711 = negate_0(in_dir_4);
    float _S712 = dot_0(n_8, _S711);
    float _S713 = sign_0(_S712);
    float3  _S714 = n_8 * make_float3 (_S713);
    float _S715 = dot_0(_S714, out_dir_1);
    float _S716 = material_15.roughness;
    float _S717 = _S716 * _S716;
    AnisotropicFrame _S718 = anisotropicFrame(material_15, _S714);
    SheenProfile _S719 = sheenProfile(_S711, _S714, material_15);
    CoatFrame _S720 = coatFrame(material_15, _S714);
    float3  _S721 = coatSeries(_S720, material_15);
    float _S722 = rgb_to_greyscale(material_15.translucent);
    bool _S723 = _S722 > 0.0f;
    bool _S724 = (dot_0(n_8, out_dir_1) * _S712) < 0.0f;
    bool _S725 = (F32_abs((material_15.toon.x))) > 0.0f;
    float3  _S726 = facets_0.coat_h;
    bool _S727 = (dot_0(_S726, _S726)) > 0.0f;
    bool _S728;
    if(_S723)
    {
        _S728 = _S724;
    }
    else
    {
        _S728 = false;
    }
    bool _S729 = _S728 == refracted_5;
    bool _S730 = !refracted_5;
    if(_S730)
    {
        _S728 = _S725;
    }
    else
    {
        _S728 = false;
    }
    bool _S731;
    if(_S730)
    {
        _S731 = _S727;
    }
    else
    {
        _S731 = false;
    }
    float3  _S732 = make_float3 (0.0f);
    float3  ggx_n_1;
    if(refracted_5)
    {
        float3  _S733 = negate_0(make_float3 (eta_i_4) * _S711 + make_float3 (eta_o_3) * out_dir_1);
        float3  _S734 = ((((_S733)) * make_float3(rnorm3df(((_S733)).x, ((_S733)).y, ((_S733)).z))));
        float _S735 = sign_0(dot_0(_S734, _S714));
        float3  _S736 = _S734 * make_float3 (_S735);
        ggx_n_1 = _S736;
    }
    else
    {
        float3  _S737 = reflectedHalf(in_dir_4, out_dir_1);
        ggx_n_1 = _S737;
    }
    float3  _S738 = _slang_select(_S731, ggx_n_1,_S732);
    Weights _S739 = lobeWeights(in_dir_4, _S711, _S714, facets_0.h, facets_0.coat_h, ggx_n_1, _S738, _S718, _S719, _S720, _S721, material_15, eta_i_4, eta_o_3);
    FixedArray<float3 , 6>  _S740 = { { _S732, _S732, _S732, _S732, _S732, _S732 } };
    (*throughputs_0)[int(0)] = _S732;
    (*throughputs_0)[int(1)] = _S732;
    (*throughputs_0)[int(2)] = _S732;
    (*throughputs_0)[int(3)] = _S732;
    (*throughputs_0)[int(4)] = _S732;
    (*throughputs_0)[int(5)] = _S732;
    FixedArray<float, 6>  _S741 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
    (*pdfs_0)[int(0)] = 0.0f;
    (*pdfs_0)[int(1)] = 0.0f;
    (*pdfs_0)[int(2)] = 0.0f;
    (*pdfs_0)[int(3)] = 0.0f;
    (*pdfs_0)[int(4)] = 0.0f;
    (*pdfs_0)[int(5)] = 0.0f;
    bool _S742;
    if(_S729)
    {
        _S742 = (_S739.p_diffuse) > 0.0f;
    }
    else
    {
        _S742 = false;
    }
    if(_S742)
    {
        float _S743 = diffusePDF(_S715, (F32_abs((_S712))), material_15, _S739);
        (*pdfs_0)[int(0)] = _S743;
        float3  _S744 = diffuseBSDF(out_dir_1, _S714, material_15, _S739);
        (*throughputs_0)[int(0)] = _S744;
    }
    float _S745 = _slang_select(refracted_5, _S739.p_refract,_S739.p_reflect);
    bool _S746 = _S745 > 0.0f;
    if(_S746)
    {
        float _S747 = vndfPDF(_S711, ggx_n_1, _S714, (F32_abs((_S712))), _S717, _S718, _S739.v_dot_h);
        if(refracted_5)
        {
            float _S748 = refractPDF(dot_0(out_dir_1, ggx_n_1), _S747, _S739, eta_i_4, eta_o_3);
            (*pdfs_0)[int(1)] = _S748;
            float _S749 = maskingG1(out_dir_1, _S714, -1.0f, _S717, _S718);
            float3  _S750 = refractBSDF(_S749, material_15, _S739);
            (*throughputs_0)[int(1)] = _S750;
        }
        else
        {
            float _S751 = reflectPDF(_S747, _S739);
            (*pdfs_0)[int(2)] = _S751;
            float _S752 = maskingG1(out_dir_1, _S714, 1.0f, _S717, _S718);
            float3  _S753 = reflectBSDF(_S752, _S739);
            (*throughputs_0)[int(2)] = _S753;
        }
    }
    if(_S730)
    {
        _S742 = (_S739.p_sheen_velvet) > 0.0f;
    }
    else
    {
        _S742 = false;
    }
    if(_S742)
    {
        float _S754 = sheenVelvetPDF(_S715, (F32_abs((_S712))), _S739);
        (*pdfs_0)[int(3)] = _S754;
        float3  _S755 = sheenVelvetBSDF(out_dir_1, _S711, ggx_n_1, _S714, material_15, _S739);
        (*throughputs_0)[int(3)] = _S755;
    }
    if(_S728)
    {
        _S728 = (_S739.p_toon) > 0.0f;
    }
    else
    {
        _S728 = false;
    }
    if(_S728)
    {
        ToonProfile _S756 = toonProfile(_S711, _S714, material_15);
        float _S757 = toonPDF(out_dir_1, _S714, _S756, _S739);
        (*pdfs_0)[int(4)] = _S757;
        float3  _S758 = toonBSDF(out_dir_1, _S714, _S756, _S739);
        (*throughputs_0)[int(4)] = _S758;
    }
    if(_S731)
    {
        _S728 = (_S739.p_coat) > 0.0f;
    }
    else
    {
        _S728 = false;
    }
    if(_S728)
    {
        float _S759 = coatPDF(_S711, _S738, _S720, _S739);
        (*pdfs_0)[int(5)] = _S759;
        float3  _S760 = coatBSDF(_S739);
        (*throughputs_0)[int(5)] = _S760;
    }
    return;
}

__device__ uint droppedLobes(uint mask_0, BSDFMaterial material_16)
{
    uint _S761 = mask_0 & 4294967293U;
    bool _S762 = (material_16.ior) == 1.0f;
    uint _S763 = _slang_select(_S762, _S761,mask_0);
    return _S763;
}

static __device__ __noinline__ float3  skyColor_0(float3  dir_7, FixedArray<float3 , 6>  * terms_0, FixedArray<float, 6>  * pdfs_1, uint depth_1)
{
    float3  _S764 = make_float3 (0.0f);
    bool shaded_0 = false;
    float3  world_1 = _S764;
    uint i_9 = 0U;
    float3  color_1 = _S764;
    for(;;)
    {
        if(i_9 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S765 = ((*pdfs_1)[i_9]) > 0.0f;
        if(_S765)
        {
            bool _S766 = (fcptWorldReadsPath());
            bool _S767;
            if(_S766)
            {
                _S767 = true;
            }
            else
            {
                _S767 = !shaded_0;
            }
            bool shaded_1;
            float3  world_2;
            if(_S767)
            {
                bool _S768 = i_9 == 5U;
                uint _S769 = _slang_select(_S768, 5U,i_9);
                bool _S770 = i_9 == 4U;
                uint _S771 = _slang_select(_S770, 6U,_S769);
                bool _S772 = i_9 == 3U;
                uint _S773 = _slang_select(_S772, 4U,_S771);
                float3  _S774 = (fcptEnvMapSample((dir_7), (depth_1), (_S773)));
                world_2 = _S774;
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
    float3  _S775;
    uint i_11;
    float density_0;
    FixedArray<float3 , 6>  terms_1;
    FixedArray<float, 6>  pdfs_2;
    bool _S776 = wrongSide_0(is_inside_2, false, dir_8, geometry_n_1);
    for(;;)
    {
        float3  _S777 = make_float3 (0.0f);
        _S775 = _S777;
        FixedArray<float3 , 6>  _S778 = { { _S777, _S777, _S777, _S777, _S777, _S777 } };
        terms_1[int(0)] = _S777;
        terms_1[int(1)] = _S777;
        terms_1[int(2)] = _S777;
        terms_1[int(3)] = _S777;
        terms_1[int(4)] = _S777;
        terms_1[int(5)] = _S777;
        FixedArray<float, 6>  _S779 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S780 = (fkClosureWeight((offset_0), (k_1)));
            float total_1 = total_0 + _S780;
            uint k_2 = k_1 + 1U;
            k_1 = k_2;
            total_0 = total_1;
        }
        bool _S781 = !(total_0 > 0.0f);
        if(_S781)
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
            BSDFMaterial _S782 = (fkClosureMaterial((offset_0), (k_1)));
            BSDFMaterial _S783 = pathMaterial(_S782, wavelength_3);
            BSDFMaterial _S784 = blurred(_S783, blur_1);
            Facets _S785 = drawFacets(in_dir_5, smooth_n_2, _S784, random_state_6);
            FixedArray<float3 , 6>  throughputs_1;
            FixedArray<float, 6>  lp_0;
            BSDF(in_dir_5, dir_8, smooth_n_2, _S784, eta_i_5, eta_o_4, _S776, _S785, &throughputs_1, &lp_0);
            float _S786 = (fkClosureWeight((offset_0), (k_1)));
            uint _S787 = droppedLobes(mask_1, _S784);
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
                bool _S788 = (lp_0[i_11]) > 0.0f;
                if(_S788)
                {
                    float3  _S789 = make_float3 (_S786) * throughputs_1[i_11] * make_float3 (lp_0[i_11]);
                    bool _S790 = ((_S787 >> i_11) & 1U) == 1U;
                    float3  _S791 = _slang_select(_S790, _S777,_S789);
                    float3  _S792 = terms_1[i_11] + _S791;
                    terms_1[i_11] = _S792;
                    float _S793 = _S786 / total_0 * lp_0[i_11];
                    float _S794 = pdfs_2[i_11] + _S793;
                    pdfs_2[i_11] = _S794;
                    float density_2 = density_0 + _S793;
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
    float3  f_1 = _S775;
    for(;;)
    {
        if(i_11 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S795 = (pdfs_2[i_11]) > 0.0f;
        if(_S795)
        {
            float _S796 = _slang_select(competing_0, density_0,0.0f);
            float3  _S797 = terms_1[i_11] / make_float3 (_S796 + pdf_1);
            terms_1[i_11] = _S797;
            float3  f_2 = f_1 + terms_1[i_11];
            f_1 = f_2;
        }
        uint i_13 = i_11 + 1U;
        i_11 = i_13;
    }
    bool _S798 = (fcptWorldReadsPath());
    bool _S799;
    if(_S798)
    {
        _S799 = !all_0(f_1 == _S775);
    }
    else
    {
        _S799 = false;
    }
    if(_S799)
    {
        FixedArray<float3 , 6>  _S800 = terms_1;
        FixedArray<float, 6>  _S801 = pdfs_2;
        float3  _S802 = skyColor_0(dir_8, &_S800, &_S801, depth_2);
        return _S802;
    }
    return f_1;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_6, float3  dir_9, FKSurface * surface_1, BSDFMaterial * material_17, float2  eta_1, bool is_inside_3, Facets * facets_1, float pdf_2, uint mask_2, bool competing_1, FixedArray<float3 , 6>  * terms_2, FixedArray<float, 6>  * pdfs_3)
{
    bool _S803 = wrongSide_0(is_inside_3, false, dir_9, surface_1->geometry_n);
    BSDF(in_dir_6, dir_9, surface_1->smooth_n, *material_17, eta_1.x, eta_1.y, _S803, *facets_1, terms_2, pdfs_3);
    float3  _S804 = make_float3 (0.0f);
    uint _S805 = droppedLobes(mask_2, *material_17);
    uint i_14 = 0U;
    float3  f_3 = _S804;
    for(;;)
    {
        if(i_14 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S806 = ((*pdfs_3)[i_14]) > 0.0f;
        if(_S806)
        {
            float3  _S807 = (*terms_2)[i_14] * make_float3 ((*pdfs_3)[i_14]);
            float _S808 = (*pdfs_3)[i_14];
            float _S809 = _slang_select(competing_1, _S808,0.0f);
            float3  _S810 = _S807 / make_float3 (_S809 + pdf_2);
            bool _S811 = ((_S805 >> i_14) & 1U) == 1U;
            float3  _S812 = _slang_select(_S811, _S804,_S810);
            (*terms_2)[i_14] = _S812;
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
    uint2  _S813 = (fcptEnvironmentCdfSize());
    uint2  _S814 = make_uint2 (1U, 0U);
    uint2  _S815 = _S813 - _S814;
    float2  _S816 = drawPair(init_random_state_0, 6U);
    float2  _S817 = drawPair(init_random_state_0, 7U);
    uint _S818 = _S815.x;
    uint _S819 = searchCDF_0(make_uint2 (_S818, 0U), make_uint2 (0U, 1U), _S815.y, _S816.x);
    uint _S820 = searchCDF_0(make_uint2 (0U, _S819), _S814, _S818, _S816.y);
    float2  _S821 = make_float2 ((float)_S815.x, (float)_S815.y);
    float2  _S822 = (make_float2 (float(_S820), float(_S819)) + _S817) / _S821 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S823 = _S822.y;
    float _S824 = (F32_sin((_S823)));
    float _S825 = _S822.x;
    float3  _S826 = skyFrame_0(make_float3 (_S824 * (F32_cos((_S825))), (F32_cos((_S823))), _S824 * (F32_sin((_S825)))));
    float _S827 = environmentPdf_0(_S826);
    bool _S828 = !(_S827 > 0.0f);
    if(_S828)
    {
        float3  _S829 = make_float3 (0.0f);
        return SkySample_x24init_0(_S826, _S829, _S829, init_random_state_0);
    }
    uint _S830 = surface_2->closure_count;
    bool _S831 = (surface_2->closure_count) >= 2U;
    float3  seen_0;
    if(_S831)
    {
        float3  _S832 = closuresSky_0(ray_0->unit_direction, _S826, surface_2->smooth_n, surface_2->geometry_n, surface_2->closure_offset, _S830, wavelength_4, blur_2, mask_3, eta_2.x, eta_2.y, is_inside_4, surface_2->random_state, _S827, competing_2, context_2->depth + 1U);
        seen_0 = _S832;
    }
    else
    {
        BSDFMaterial _S833 = pathMaterial(surface_2->material, wavelength_4);
        BSDFMaterial _S834 = _S833;
        FixedArray<float3 , 6>  terms_3;
        FixedArray<float, 6>  pdfs_4;
        float3  _S835 = skyLobes_0(ray_0->unit_direction, _S826, surface_2, &_S834, eta_2, is_inside_4, facets_2, _S827, mask_3, competing_2, &terms_3, &pdfs_4);
        bool _S836 = (fcptWorldReadsPath());
        bool _S837;
        if(_S836)
        {
            _S837 = !all_0(_S835 == make_float3 (0.0f));
        }
        else
        {
            _S837 = false;
        }
        if(_S837)
        {
            uint _S838 = context_2->depth + 1U;
            FixedArray<float3 , 6>  _S839 = terms_3;
            FixedArray<float, 6>  _S840 = pdfs_4;
            float3  _S841 = skyColor_0(_S826, &_S839, &_S840, _S838);
            seen_0 = _S841;
        }
        else
        {
            seen_0 = _S835;
        }
    }
    float3  _S842 = make_float3 (0.0f);
    bool _S843 = all_0(seen_0 == _S842);
    if(_S843)
    {
        return SkySample_x24init_0(_S826, _S842, _S842, init_random_state_0);
    }
    float3  _S844 = skyRadiance_0(ray_0->origin, surface_2, is_inside_4, _S826, context_2, init_random_state_0);
    return SkySample_x24init_0(_S826, _S844, seen_0 * _S844, init_random_state_0);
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
    SampleBSDF _S845 = (fcptConnectHair((surface_3->hair), ((&surface_3->material)->albedo), ((&surface_3->material)->specular_tint), (in_dir_7), (light_1->dir)));
    float3  _S846 = _S845.throughput * make_float3 (_S845.pdf);
    float _S847 = light_1->density;
    float _S848 = 1.0f + _S845.pdf * _S845.pdf / (light_1->density * light_1->density);
    bool _S849;
    if(competing_3)
    {
        _S849 = _S847 > 0.0f;
    }
    else
    {
        _S849 = false;
    }
    float _S850 = _slang_select(_S849, _S848,1.0f);
    return _S846 / make_float3 (_S850) * light_1->radiance;
}

__device__ __noinline__ Random draw(uint address_2, uint variable_2)
{
    uint _S851 = noiseTexel_0(address_2, variable_2);
    bool _S852 = (variable_2 & 2147483648U) != 0U;
    bool _S853 = _S851 == 4294967295U;
    if(_S853)
    {
        uint _S854 = stream(address_2, variable_2 & 2147483647U);
        Random _S855 = pcg(_S854);
        if(_S852)
        {
            Random _S856 = pcg(_S855.state);
            return Random_x24init_0(address_2, _S856.value);
        }
        return Random_x24init_0(address_2, _S855.value);
    }
    uint _S857 = _slang_select(_S852, 16U,0U);
    float _S858 = noiseValue_0(_S851 >> _S857);
    return Random_x24init_0(address_2, _S858);
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_10, float3  radiance_1, float density_3, uint random_state_7)
{
    TreeSample _S859;
    (&_S859)->dir = dir_10;
    (&_S859)->radiance = radiance_1;
    (&_S859)->density = density_3;
    (&_S859)->random_state = random_state_7;
    return _S859;
}

__device__ uint pickChild(LightNode first_2, LightNode second_1, float3  p_8, float3  normal_4, float * pick_0, float * probability_3)
{
    float _S860 = importance(first_2, p_8, normal_4);
    float _S861 = importance(second_1, p_8, normal_4);
    float2  _S862 = make_float2 (_S860, _S861);
    bool _S863 = _S860 == 0.0f;
    bool _S864;
    if(_S863)
    {
        _S864 = _S861 == 0.0f;
    }
    else
    {
        _S864 = false;
    }
    if(_S864)
    {
        return 2U;
    }
    float _S865 = _S860 + _S861;
    bool _S866 = _S861 > 0.0f;
    if(_S866)
    {
        _S864 = (*pick_0 * _S865) >= _S860;
    }
    else
    {
        _S864 = false;
    }
    uint _S867 = uint(_S864);
    float _S868 = (F32_min(((*pick_0 * _S865 - float(_S867) * _S860) / _slang_vector_get_element(_S862, _S867)), (0.99999994039535522f)));
    *pick_0 = _S868;
    float _S869 = *probability_3 * (_slang_vector_get_element(_S862, _S867) / _S865);
    *probability_3 = _S869;
    return _S867;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_9, float u1_0, float u2_0)
{
    float3  _S870 = center_1 - p_9;
    float _S871 = radius_1 * radius_1 / dot_0(_S870, _S870);
    float _S872 = u1_0 * _S871 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S871), (0.0f)))))));
    float _S873 = 2.0f * u1_0;
    bool _S874 = _S871 >= 1.0f;
    float _S875 = _slang_select(_S874, _S873,_S872);
    float _S876 = (F32_sqrt(((F32_max((_S875 * (2.0f - _S875)), (0.0f))))));
    float _S877 = 6.28318548202514648f * u2_0;
    float3  _S878 = make_float3 (_S876 * (F32_cos((_S877))), 1.0f - _S875, _S876 * (F32_sin((_S877))));
    float3  _S879 = ((((_S870)) * make_float3(rnorm3df(((_S870)).x, ((_S870)).y, ((_S870)).z))));
    float3  _S880 = tangentToWorld(_S878, _S879);
    return _S880;
}

__device__ float3  pointLightRadiance(float3  color_3, float intensity_0, float radius_2)
{
    return color_3 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S881 = center_2 - ray_1->origin;
    float3  _S882 = ray_1->unit_direction;
    float _S883 = dot_0(_S881, ray_1->unit_direction);
    float3  _S884 = _S881 - make_float3 (_S883) * _S882;
    float _S885 = dot_0(_S884, _S884);
    float _S886 = radius_3 * radius_3;
    bool _S887 = _S885 > _S886;
    if(_S887)
    {
        return 4.294967296e+09f;
    }
    float _S888 = (F32_sqrt((_S886 - _S885)));
    float _S889 = _S883 - _S888;
    float _S890 = _S883 + _S888;
    bool _S891 = _S889 > 0.0000152587890625f;
    bool _S892;
    if(_S891)
    {
        _S892 = _S889 < max_len_0;
    }
    else
    {
        _S892 = false;
    }
    if(_S892)
    {
        return _S889;
    }
    bool _S893 = _S890 > 0.0000152587890625f;
    if(_S893)
    {
        _S892 = _S890 < max_len_0;
    }
    else
    {
        _S892 = false;
    }
    if(_S892)
    {
        return _S890;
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

static __device__ float4  sphericalTriangle_0(float3  p_10, Matrix<float, 3, 3>  t_6, float2  rand_0)
{
    float3  _S894 = safeNormalize_0(t_6.rows[int(0)] - p_10);
    float3  _S895 = safeNormalize_0(t_6.rows[int(1)] - p_10);
    float3  _S896 = safeNormalize_0(t_6.rows[int(2)] - p_10);
    float _S897 = dot_0(_S894, _S896);
    float _S898 = dot_0(_S894, _S895);
    float _S899 = 2.0f * (F32_atan2(((F32_abs((dot_0(_S894, cross_0(_S895, _S896)))))), (1.0f + dot_0(_S895, _S896) + _S897 + _S898)));
    float3  _S900 = safeNormalize_0(cross_0(_S894, _S895));
    float3  _S901 = safeNormalize_0(cross_0(_S894, _S896));
    float _S902 = clamp_0(dot_0(_S900, _S901), -1.0f, 1.0f);
    float _S903 = (F32_sqrt(((F32_max((1.0f - _S902 * _S902), (0.0f))))));
    float _S904 = rand_0.x * _S899 - (F32_acos((_S902)));
    float _S905 = (F32_sin((_S904)));
    float _S906 = (F32_cos((_S904)));
    float _S907 = _S906 - _S902;
    float _S908 = _S905 + _S903 * _S898;
    float _S909 = (_S908 * _S905 + _S907 * _S906) * _S903;
    float _S910 = ((_S908 * _S906 - _S907 * _S905) * _S902 - _S908) / _S909;
    bool _S911 = _S909 == 0.0f;
    float _S912 = _slang_select(_S911, 1.0f,_S910);
    float _S913 = clamp_0(_S912, -1.0f, 1.0f);
    float3  _S914 = make_float3 (_S913) * _S894;
    float _S915 = (F32_sqrt(((F32_max((1.0f - _S913 * _S913), (0.0f))))));
    float3  _S916 = safeNormalize_0(_S896 - make_float3 (_S897) * _S894);
    float3  _S917 = safeNormalize_0(_S914 + make_float3 (_S915) * _S916);
    float _S918 = dot_0(_S917, _S895);
    float _S919 = 1.0f - rand_0.y * (1.0f - _S918);
    float3  _S920 = make_float3 (_S919) * _S895;
    float _S921 = (F32_sqrt(((F32_max((1.0f - _S919 * _S919), (0.0f))))));
    float3  _S922 = safeNormalize_0(_S917 - make_float3 (_S918) * _S895);
    return make_float4 ((_S920 + make_float3 (_S921) * _S922).x, (_S920 + make_float3 (_S921) * _S922).y, (_S920 + make_float3 (_S921) * _S922).z, _S899);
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
        bool _S993 = !sided_0;
        if(_S993)
        {
            _S952 = true;
        }
        else
        {
            _S952 = geometry_offset_1 == 0.0f;
        }
        if(_S952)
        {
            _S952 = true;
        }
        else
        {
            _S952 = all_0(smooth_n_3 == _S928);
        }
        if(_S952)
        {
            _S952 = true;
        }
        else
        {
            bool _S994 = oneSide_0(origin_4, smooth_n_3, _S978);
            _S952 = _S994;
        }
        bool _S995;
        if(sided_0)
        {
            _S995 = geometry_offset_1 > 0.0f;
        }
        else
        {
            _S995 = false;
        }
        if(_S995)
        {
            _S995 = _S952;
        }
        else
        {
            _S995 = false;
        }
        if(_S995)
        {
            _S995 = _S971;
        }
        else
        {
            _S995 = false;
        }
        if(_S995)
        {
            _S995 = _S990;
        }
        else
        {
            _S995 = false;
        }
        if(_S995)
        {
            float _S996 = sign_0(dot_0(geometry_n_2, (_S978.rows[int(0)] + _S978.rows[int(1)] + _S978.rows[int(2)]) / make_float3 (3.0f) - origin_4));
            float3  lift_n_3 = smooth_n_3 * make_float3 (_S996);
            float3  _S997 = origin_4 + make_float3 (geometry_offset_1) * lift_n_3;
            start_2 = _S997;
            lift_n_0 = lift_n_3;
        }
        if(_S971)
        {
            _S995 = _S990;
        }
        else
        {
            _S995 = false;
        }
        if(_S995)
        {
        }
        else
        {
            _S952 = false;
        }
        if(_S952)
        {
            bool _S998 = triangleSpherical_0(start_2, _S978);
            _S952 = _S998;
        }
        else
        {
            _S952 = false;
        }
        float solid_angle_0;
        if(_S952)
        {
            float4  _S999 = sphericalTriangle_0(start_2, _S978, _S979);
            float _S1000 = _S999.w;
            bool _S1001 = _S1000 >= 0.00000999999974738f;
            if(_S1001)
            {
                float3  _S1002 = _S978.rows[int(1)] - _S978.rows[int(0)];
                float3  _S1003 = _S978.rows[int(2)] - _S978.rows[int(0)];
                float3  _S1004 = cross_0(_S1002, _S1003);
                float3  _S1005 = float3 {_S999.x, _S999.y, _S999.z};
                float _S1006 = dot_0(_S1004, _S978.rows[int(0)] - start_2) / dot_0(_S1004, _S1005);
                bool _S1007 = _S1006 > 0.0f;
                if(_S1007)
                {
                    _S952 = (F32_isfinite((_S1006)));
                }
                else
                {
                    _S952 = false;
                }
                bool _S1008 = !_S952;
                if(_S1008)
                {
                    return sample_0;
                }
                float3  point_0 = start_2 + _S1005 * make_float3 (_S1006);
                float3  _S1009 = point_0 - _S978.rows[int(0)];
                float2  _S1010 = make_float2 (dot_0(cross_0(_S1009, _S1003), _S1004), dot_0(cross_0(_S1002, _S1009), _S1004)) / make_float2 (dot_0(_S1004, _S1004));
                shadow_1 = point_0;
                solid_angle_0 = _S1000;
                uv_1 = _S1010;
            }
            else
            {
                shadow_1 = _S992;
                solid_angle_0 = 0.0f;
            }
        }
        else
        {
            shadow_1 = _S992;
            solid_angle_0 = 0.0f;
        }
        float3  _S1011 = cross_0(_S978.rows[int(1)] - _S978.rows[int(0)], _S978.rows[int(2)] - _S978.rows[int(0)]);
        if(_S942)
        {
            _S952 = !((dot_0(_S1011, shadow_1 - origin_4)) > 0.0f);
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
            float _S1012 = sign_0(dot_0(geometry_n_2, shadow_1 - origin_4));
            float3  _S1013 = smooth_n_3 * make_float3 (_S1012);
            if(_S974)
            {
                _S952 = true;
            }
            else
            {
                bool _S1014 = solid_angle_0 > 0.0f;
                if(_S1014)
                {
                    _S952 = geometry_offset_1 > 0.0f;
                }
                else
                {
                    _S952 = false;
                }
            }
            float3  _S1015 = _slang_select(_S952, lift_n_0,_S1013);
            float3  _S1016 = origin_4 + make_float3 (geometry_offset_1) * _S1015;
            start_2 = _S1016;
            lift_n_0 = _S1015;
        }
        else
        {
            bool _S1017 = !((dot_0(smooth_n_3, shadow_1 - origin_4)) > 0.0f);
            if(_S1017)
            {
                return sample_0;
            }
        }
        FKHit _S1018 = Hit_x24init_0(uv_1, _S945.y, triangle_index_3, uint(_S942), 0.0f);
        float3  _S1019 = shadow_1 - start_2;
        float3  _S1020 = ((((_S1019)) * make_float3(rnorm3df(((_S1019)).x, ((_S1019)).y, ((_S1019)).z))));
        (&sample_0)->dir = _S1020;
        float _S1021 = probability_4;
        float _S1022 = _slang_select(_S983, 8.0f,1.0f);
        bool _S1023 = _S949 >= 2U;
        float _S1024 = _slang_select(_S1023, 6.28318548202514648f,_S1022);
        float _S1025 = solidAngle(_S1021, _S1011 * make_float3 (_S1024), _S1019);
        float _S1026 = probability_4 / solid_angle_0;
        bool _S1027 = solid_angle_0 > 0.0f;
        float _S1028 = _slang_select(_S1027, _S1026,_S1025);
        (&sample_0)->density = _S1028;
        float3  _S1029 = shadow_1;
        shadow_1 = _S1019;
        emitter_0 = _S1018;
        emitter_point_0 = _S1029;
    }
    FKHit _S1030 = emitter_0;
    float3  _S1031 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, init_random_state_1, &_S1030);
    bool _S1032 = (emitter_0.instance_index) != 4294967295U;
    if(_S1032)
    {
        bool _S1033 = (fcptShadowFirst());
        bool _S1034 = !_S1033;
        if(_S1034)
        {
            _S942 = true;
        }
        else
        {
            _S942 = !all_0(_S1031 == _S928);
        }
    }
    else
    {
        _S942 = false;
    }
    if(_S942)
    {
        FKSurface _S1035 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (init_random_state_1), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S1035.random_state;
        float3  _S1036 = emitted_0(_S1035.material.emissive, (&sample_0)->dir, _S1035.smooth_n);
        float3  _S1037 = _slang_select(_S1035.skip, _S928,_S1036);
        float3  _S1038 = _S1037 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S1038;
    }
    float3  _S1039 = (&sample_0)->radiance * _S1031;
    bool _S1040 = all_0(_S1031 == _S928);
    float3  _S1041 = _slang_select(_S1040, _S928,_S1039);
    (&sample_0)->radiance = _S1041;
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
    float _S1042 = 1.0f / (1.0f + b_1 / a_6 * (b_1 / a_6));
    bool _S1043 = b_1 > 0.0f;
    float _S1044 = _slang_select(_S1043, _S1042,1.0f);
    return _S1044;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_0, float3  light_point_1)
{
    bool _S1045 = vertex_0->none;
    if(_S1045)
    {
        return 1.0f;
    }
    uint _S1046 = (fcptLightSlot((*hit_0)));
    float _S1047 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S1046, light_point_1);
    float _S1048 = powerHeuristic(vertex_0->pdf, _S1047);
    return _S1048;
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
    Shift _S1049;
    (&_S1049)->f = f_5;
    (&_S1049)->jac = jac_0;
    return _S1049;
}

__device__ float3  pathColor(float3  f_6, float3  weight_0, float wavelength_5)
{
    bool _S1050 = wavelength_5 > 0.0f;
    if(_S1050)
    {
        float _S1051 = upsample(f_6, wavelength_5);
        return weight_0 * make_float3 (_S1051);
    }
    return f_6;
}

static __device__ uint extractBits_0(uint e_1, uint offset_1, uint count_2)
{
    return (e_1 >> offset_1) & ((1U << count_2) - 1U);
}

__device__ float3  safeDivide(float3  a_7, float3  b_2)
{
    float3  _S1052 = a_7 / b_2;
    float3  _S1053 = make_float3 (0.0f);
    bool3  _S1054 = b_2 == _S1053;
    float3  _S1055 = _slang_select(_S1054, _S1053,_S1052);
    return _S1055;
}

static __device__ uint insertBits_0(uint e_2, uint newbits_0, uint offset_2, uint count_3)
{
    uint _S1056 = (1U << count_3) - 1U;
    return (e_2 & (~(_S1056 << offset_2))) | ((newbits_0 & _S1056) << offset_2);
}

__device__ uint suffixBounces(uint counts_0, uint before_0, bool escaped_0, bool blurs_0)
{
    uint _S1057 = (counts_0 & 545392672U) >> 5U;
    uint _S1058 = _slang_select(escaped_0, _S1057,0U);
    uint _S1059 = (counts_0 & 3749574623U) - _S1058 - before_0;
    uint _S1060 = extractBits_0(before_0, 24U, 5U);
    uint _S1061 = insertBits_0(_S1059, _S1060, 24U, 5U);
    uint _S1062 = _slang_select(blurs_0, 1U,0U);
    uint _S1063 = insertBits_0(_S1061, _S1062, 31U, 1U);
    return _S1063;
}

__device__ Reservoir withEnd(Reservoir r_1, uint end_type_0, uint end_0, float3  f_7, uint counts_1)
{
    Reservoir candidate_0 = r_1;
    uint _S1064 = insertBits_0(r_1.path, end_0, 0U, 5U);
    uint _S1065 = insertBits_0(_S1064, end_type_0, 12U, 3U);
    (&candidate_0)->path = _S1065;
    (&candidate_0)->f = f_7;
    uint _S1066 = counts_1 & 8255455U;
    bool _S1067 = end_type_0 == 1U;
    bool _S1068;
    if(_S1067)
    {
        _S1068 = true;
    }
    else
    {
        _S1068 = end_type_0 == 2U;
    }
    if(_S1068)
    {
        _S1068 = true;
    }
    else
    {
        _S1068 = end_type_0 == 3U;
    }
    bool _S1069 = _S1066 == 0U;
    if(_S1069)
    {
        _S1068 = true;
    }
    else
    {
        if(_S1068)
        {
            _S1068 = (_S1066 & 4294700990U) == 0U;
        }
        else
        {
            _S1068 = false;
        }
        if(_S1068)
        {
            _S1068 = (_S1066 & (_S1066 - 1U)) == 0U;
        }
        else
        {
            _S1068 = false;
        }
    }
    uint _S1070 = _slang_select(_S1068, 1U,0U);
    uint _S1071 = insertBits_0(r_1.bounces, _S1070, 30U, 1U);
    (&candidate_0)->bounces = _S1071;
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
    float _S1072 = rgb_to_greyscale(abs_0(f_8));
    return _S1072;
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
    float3  _S1073 = make_float3 (0.0f);
    bool3  _S1074 = isfinite_0(color_4);
    float3  _S1075 = _slang_select(_S1074, color_4,_S1073);
    float _S1076 = (F32_abs((_S1075.x))) + (F32_abs((_S1075.y))) + (F32_abs((_S1075.z)));
    float _S1077 = 3.0f * clamp_2;
    float _S1078 = _S1077 / _S1076;
    bool _S1079 = clamp_2 > 0.0f;
    bool _S1080;
    if(_S1079)
    {
        _S1080 = _S1076 > _S1077;
    }
    else
    {
        _S1080 = false;
    }
    float _S1081 = _slang_select(_S1080, _S1078,1.0f);
    return _S1075 * make_float3 (_S1081);
}

__device__ void offer(Selection * sel_0, Reservoir candidate_1, float3  weight_1)
{
    float _S1082 = resamplingTarget(weight_1);
    bool _S1083 = _S1082 > 0.0f;
    bool _S1084;
    if(_S1083)
    {
        _S1084 = _S1082 < 3.00000000549775576e+38f;
    }
    else
    {
        _S1084 = false;
    }
    bool _S1085 = !_S1084;
    if(_S1085)
    {
        return;
    }
    uint _S1086 = extractBits_0(candidate_1.bounces, 30U, 1U);
    bool _S1087 = _S1086 == 1U;
    float _S1088 = sel_0->clamps.y;
    float _S1089 = sel_0->clamps.x;
    float _S1090 = _slang_select(_S1087, _S1089,_S1088);
    float3  clamped_0 = clampContribution(weight_1, _S1090);
    bool _S1091 = sel_0->sums;
    if(_S1091)
    {
        float3  _S1092 = sel_0->color + clamped_0;
        sel_0->color = _S1092;
        return;
    }
    float _S1093 = sel_0->w_sum + _S1082;
    sel_0->w_sum = _S1093;
    float3  _S1094 = sel_0->color + clamped_0;
    sel_0->color = _S1094;
    Random _S1095 = pcg(sel_0->random_state);
    sel_0->random_state = _S1095.state;
    bool _S1096 = (_S1095.value * sel_0->w_sum) <= _S1082;
    if(_S1096)
    {
        sel_0->r = candidate_1;
    }
    return;
}

static __device__ Shift escape_0(Reservoir * r_2, bool replay_0, uint stop_0, uint rc_0, uint end_1, uint end_type_1, float scale_2, uint strata_0, Reservoir * chain_0, float3  chain_throughput_0, uint b_3, FKRay * ray_2, float3  throughput_0, float density_4, Vertex * prev_0, NEEVertex * nee_vertex_0, float sky_pdf_0, float3  spectral_weight_0, float wavelength_6, uint counts_2, bool blurs_1, Selection * sel_1)
{
    Shift _S1097 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
    bool _S1098 = !nee_vertex_0->none;
    float _S1099 = _slang_select(_S1098, sky_pdf_0,0.0f);
    float3  _S1100 = ray_2->unit_direction;
    float _S1101 = escapeWeight_0(_S1099, ray_2->unit_direction);
    uint _S1102 = prev_0->lobe;
    bool _S1103 = (fcptFlagsEscapes());
    float3  _S1104 = environment_0(_S1100, b_3, (prev_0->lobe) | _slang_select(_S1103, 8U,0U));
    float3  _S1105 = pathColor(throughput_0 * _S1104, spectral_weight_0, wavelength_6);
    if(replay_0)
    {
        bool _S1106 = b_3 == stop_0;
        bool _S1107;
        if(_S1106)
        {
            _S1107 = rc_0 == 3U;
        }
        else
        {
            _S1107 = false;
        }
        if(_S1107)
        {
            return Shift_x24init_0(_S1105 * make_float3 (_S1101) / make_float3 (r_2->jac), density_4 / r_2->jac);
        }
        bool _S1108 = rc_0 == 0U;
        if(_S1108)
        {
            _S1107 = end_type_1 == 3U;
        }
        else
        {
            _S1107 = false;
        }
        if(_S1107)
        {
            _S1107 = b_3 == end_1;
        }
        else
        {
            _S1107 = false;
        }
        if(_S1107)
        {
            _S1107 = !prev_0->rough;
        }
        else
        {
            _S1107 = false;
        }
        if(_S1107)
        {
            return Shift_x24init_0(_S1105 * make_float3 (_S1101), 1.0f);
        }
        return _S1097;
    }
    Reservoir candidate_2 = *chain_0;
    uint _S1109 = chain_0->path;
    uint _S1110 = extractBits_0(chain_0->path, 10U, 2U);
    bool _S1111 = _S1110 == 1U;
    if(_S1111)
    {
        uint _S1112 = extractBits_0(_S1109, 5U, 5U);
        bool _S1113 = _S1112 == b_3;
        float _S1114 = _slang_select(_S1113, 1.0f,_S1101);
        float3  _S1115 = safeDivide(_S1105 * make_float3 (_S1114), chain_throughput_0);
        (&candidate_2)->radiance = _S1115;
        uint _S1116 = suffixBounces(counts_2, chain_0->bounces, true, blurs_1);
        (&candidate_2)->bounces = _S1116;
    }
    else
    {
        bool _S1117 = prev_0->rough;
        if(_S1117)
        {
            uint _S1118 = insertBits_0(strata_0, b_3 + 1U, 5U, 5U);
            uint _S1119 = insertBits_0(_S1118, 3U, 10U, 2U);
            uint _S1120 = insertBits_0(_S1119, _S1102, 15U, 3U);
            bool _S1121 = prev_0->inside;
            uint _S1122 = _slang_select(_S1121, 1U,0U);
            uint _S1123 = insertBits_0(_S1120, _S1122, 22U, 1U);
            (&candidate_2)->path = _S1123;
            (&candidate_2)->jac = prev_0->pdf;
            (&candidate_2)->dir = _S1100;
        }
    }
    float3  _S1124 = _S1105 * make_float3 (_S1101);
    Reservoir _S1125 = withEnd(candidate_2, 3U, b_3, _S1124, counts_2);
    offer(sel_1, _S1125, _S1124 * make_float3 (scale_2) / make_float3 (density_4));
    return _S1097;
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
    Reservoir sel_r_0;
    float sel_w_sum_0;
    uint sel_random_state_0;
    FKHit dom_hit_0;
    FKHit path_hit_0;
    uint stop_1;
    bool resume_0;
    bool suspended_0;
};

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_3, float3  origin_5, float3  smooth_n_4, float3  start_3)
{
    NEEVertex _S1126;
    (&_S1126)->none = none_0;
    (&_S1126)->pdf = pdf_3;
    (&_S1126)->origin = origin_5;
    (&_S1126)->smooth_n = smooth_n_4;
    (&_S1126)->start = start_3;
    return _S1126;
}

static __device__ Vertex Vertex_x24init_0(bool rough_1, uint lobe_1, float pdf_4, float cos_0, bool inside_0)
{
    Vertex _S1127;
    (&_S1127)->rough = rough_1;
    (&_S1127)->lobe = lobe_1;
    (&_S1127)->pdf = pdf_4;
    (&_S1127)->cos = cos_0;
    (&_S1127)->inside = inside_0;
    return _S1127;
}

__device__ uint noiseAddress(uint origin_6, uint bounce_0)
{
    uint2  _S1128 = make_uint2 (origin_6 & 2047U, (origin_6 >> 11U) & 2047U);
    uint _S1129 = 64U + bounce_0 * 17U;
    uint _S1130 = (fkBlueNoiseSize());
    uint2  _S1131 = noiseOffset(_S1129, _S1130);
    uint2  _S1132 = (_S1128 + _S1131) & make_uint2 (2047U);
    return ((_S1132.x) | ((_S1132.y) << 11U)) | ((origin_6 >> 22U) << 22U);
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
    float3  _S1133 = exp_0(- scatter_0 * make_float3 (distance_1));
    float3  _S1134 = make_float3 (3.0f) * exp_0(- extinction_0 * make_float3 (distance_1));
    float3  _S1135 = _S1134 / make_float3 (_S1133.x + _S1133.y + _S1133.z);
    float3  _S1136 = scatter_0 * _S1134 / make_float3 (dot_0(scatter_0, _S1133));
    float3  _S1137 = _slang_select(scatters_0, _S1136,_S1135);
    return _S1137;
}

static __device__ uint arrivalLobe_0(uint b_5, uint prev_lobe_0)
{
    bool _S1138 = b_5 > 0U;
    uint _S1139 = _slang_select(_S1138, prev_lobe_0,3U);
    return _S1139;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_1, uint depth_3, uint lobe_2, bool surface_4, float length_2, float width_1, FKHit * own_0, bool fiber_0)
{
    ShadowContext _S1140;
    (&_S1140)->extinction_behind = extinction_behind_0;
    (&_S1140)->extinction_front = extinction_front_0;
    (&_S1140)->fillings = fillings_0;
    (&_S1140)->side = side_1;
    (&_S1140)->depth = depth_3;
    (&_S1140)->lobe = lobe_2;
    (&_S1140)->surface = surface_4;
    (&_S1140)->length = length_2;
    (&_S1140)->width = width_1;
    (&_S1140)->own = *own_0;
    (&_S1140)->fiber = fiber_0;
    return _S1140;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1141 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1141)
    {
        return 0.07957746833562851f;
    }
    float _S1142 = g_0 * g_0;
    float _S1143 = 1.0f + _S1142 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1142) * 0.25f * 0.31830987334251404f / (_S1143 * (F32_sqrt((_S1143))));
}

__device__ bool blurs(float filter_0, float min_pdf_1)
{
    bool _S1144 = filter_0 < 4.294967296e+09f;
    bool _S1145;
    if(_S1144)
    {
        _S1145 = (filter_0 * min_pdf_1) < 1.0f;
    }
    else
    {
        _S1145 = false;
    }
    return _S1145;
}

__device__ float survivalProbability(float3  throughput_2, float density_6)
{
    return (F32_min(((F32_max(((F32_max((throughput_2.x), ((F32_max((throughput_2.y), (throughput_2.z)))))) / density_6), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_8)
{
    float2  _S1146 = drawPair(random_state_8, 11U);
    float _S1147 = 1.0f - 2.0f * _S1146.x;
    float _S1148 = (F32_sqrt(((F32_max((1.0f - _S1147 * _S1147), (0.0f))))));
    float _S1149 = 6.28318548202514648f * _S1146.y;
    return make_float3 (_S1148 * (F32_cos((_S1149))), _S1148 * (F32_sin((_S1149))), _S1147);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_12, uint random_state_9, float * pdf_5)
{
    bool _S1150 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1150)
    {
        *pdf_5 = 0.07957746833562851f;
        float3  _S1151 = isotropic_0(random_state_9);
        return _S1151;
    }
    float2  _S1152 = drawPair(random_state_9, 11U);
    float _S1153 = g_1 * g_1;
    float _S1154 = 2.0f * g_1;
    float _S1155 = (1.0f - _S1153) / (1.0f - g_1 + _S1154 * _S1152.x);
    float _S1156 = clamp_0((1.0f + _S1153 - _S1155 * _S1155) / _S1154, -1.0f, 1.0f);
    float _S1157 = (F32_sqrt(((F32_max((1.0f - _S1156 * _S1156), (0.0f))))));
    float _S1158 = 6.28318548202514648f * _S1152.y;
    float _S1159 = phaseHG_0(g_1, _S1156);
    *pdf_5 = _S1159;
    float3  _S1160 = tangentToWorld(make_float3 (_S1157 * (F32_cos((_S1158))), _S1156, _S1157 * (F32_sin((_S1158)))), dir_12);
    float3  _S1161 = ((((_S1160)) * make_float3(rnorm3df(((_S1160)).x, ((_S1160)).y, ((_S1160)).z))));
    return _S1161;
}

__device__ uint counted(uint counts_5, uint kind_0)
{
    uint _S1162 = 1U << kind_0;
    uint _S1163 = extractBits_0(counts_5, kind_0, 5U);
    bool _S1164 = _S1163 < 31U;
    uint _S1165 = _slang_select(_S1164, _S1162,0U);
    return counts_5 + _S1165;
}

__device__ uint taken(uint counts_6, uint kind_1)
{
    uint _S1166 = counted(counts_6 & 3749574623U, kind_1);
    return _S1166 | (32U << kind_1);
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_1, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_2, float velvet_0, float3  toon_2, float dispersion_0, float coat_3, float coat_roughness_0, float coat_ior_0, float3  coat_tint_0, float3  coat_normal_0)
{
    BSDFMaterial _S1167;
    (&_S1167)->albedo = albedo_1;
    (&_S1167)->emissive = emissive_1;
    (&_S1167)->roughness = roughness_0;
    (&_S1167)->metallic = metallic_0;
    (&_S1167)->transmission = transmission_0;
    (&_S1167)->ior = ior_1;
    (&_S1167)->absorption = absorption_0;
    (&_S1167)->specular_tint = specular_tint_0;
    (&_S1167)->specular_level = specular_level_0;
    (&_S1167)->translucent = translucent_0;
    (&_S1167)->sheen = sheen_2;
    (&_S1167)->sheen_roughness = sheen_roughness_0;
    (&_S1167)->anisotropy = anisotropy_0;
    (&_S1167)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1167)->tangent = tangent_2;
    (&_S1167)->velvet = velvet_0;
    (&_S1167)->toon = toon_2;
    (&_S1167)->dispersion = dispersion_0;
    (&_S1167)->coat = coat_3;
    (&_S1167)->coat_roughness = coat_roughness_0;
    (&_S1167)->coat_ior = coat_ior_0;
    (&_S1167)->coat_tint = coat_tint_0;
    (&_S1167)->coat_normal = coat_normal_0;
    return _S1167;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1168;
    (&_S1168)->scatter = scatter_1;
    (&_S1168)->extinction = extinction_1;
    (&_S1168)->g = g_2;
    return _S1168;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_5, float3  geometry_n_3, float geometry_offset_2, BSDFMaterial * material_18, bool skip_0, uint random_state_10, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0, uint closure_offset_0, uint closure_count_0)
{
    FKSurface _S1169;
    (&_S1169)->smooth_n = smooth_n_5;
    (&_S1169)->geometry_n = geometry_n_3;
    (&_S1169)->geometry_offset = geometry_offset_2;
    (&_S1169)->material = *material_18;
    (&_S1169)->skip = skip_0;
    (&_S1169)->random_state = random_state_10;
    (&_S1169)->coverage = coverage_0;
    (&_S1169)->encloses = encloses_0;
    (&_S1169)->volume = *volume_0;
    (&_S1169)->fills = fills_0;
    (&_S1169)->hair = hair_0;
    (&_S1169)->closure_offset = closure_offset_0;
    (&_S1169)->closure_count = closure_count_0;
    return _S1169;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_5, float u_1)
{
    float _S1170 = surface_5->coverage;
    bool _S1171 = u_1 < _S1170;
    if(_S1171)
    {
        return *surface_5;
    }
    float3  _S1172 = make_float3 (0.0f);
    float3  _S1173 = make_float3 (1.0f);
    BSDFMaterial _S1174 = Material_x24init_0(_S1172, _S1172, 0.0f, 0.0f, 0.0f, 0.0f, _S1172, _S1173, 1.0f, _S1172, _S1172, 0.5f, 0.0f, 0.0f, _S1172, 0.0f, _S1172, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1173, _S1172);
    BSDFMaterial material_19 = _S1174;
    (&material_19)->albedo = _S1173;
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
    bool _S1175 = transmission_1 > 0.0f;
    bool _S1176;
    if(_S1175)
    {
        _S1176 = true;
    }
    else
    {
        _S1176 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1177 = _slang_select(_S1176, 1.0f,-1.0f);
    return _S1177;
}

static __device__ bool arrivesBehind_0(float3  dir_13, float3  n_11)
{
    return (dot_0(dir_13, n_11)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_6, float3  dir_14)
{
    float3  _S1178 = surface_6->geometry_n;
    float _S1179 = facingSign((&surface_6->material)->transmission, surface_6->geometry_n, dir_14);
    FKSurface faced_0 = *surface_6;
    float3  _S1180 = surface_6->smooth_n * make_float3 (_S1179);
    (&faced_0)->smooth_n = _S1180;
    float3  _S1181 = _S1178 * make_float3 (_S1179);
    (&faced_0)->geometry_n = _S1181;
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
    float3  _S1182 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_2) * log_0(_S1182));
}

__device__ bool dispersive(BSDFMaterial material_20)
{
    bool _S1183 = (material_20.dispersion) > 0.0f;
    bool _S1184;
    if(_S1183)
    {
        _S1184 = (material_20.ior) != 1.0f;
    }
    else
    {
        _S1184 = false;
    }
    return _S1184;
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
        uint _S1185 = (low_1 + high_1 + 1U) / 2U;
        bool _S1186 = (WAVELENGTH_CDF_0[_S1185]) <= u_2;
        if(_S1186)
        {
            low_1 = _S1185;
        }
        else
        {
            uint _S1187 = _S1185 - 1U;
            high_1 = _S1187;
        }
    }
    uint _S1188 = low_1;
    float _S1189 = WAVELENGTH_CDF_0[low_1 + 1U] - WAVELENGTH_CDF_0[low_1];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_1) + (u_2 - WAVELENGTH_CDF_0[_S1188]) / _S1189), _S1189 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_8)
{
    float _S1190 = clamp_0((wavelength_8 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1191 = (U32_min((uint(_S1190)), (79U)));
    uint _S1192 = 3U * _S1191;
    float3  _S1193 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1192], WAVELENGTH_WEIGHTS_0[_S1192 + 1U], WAVELENGTH_WEIGHTS_0[_S1192 + 2U]);
    float3  _S1194 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1192 + 3U], WAVELENGTH_WEIGHTS_0[_S1192 + 4U], WAVELENGTH_WEIGHTS_0[_S1192 + 5U]);
    return _S1193 + (_S1194 - _S1193) * make_float3 (_S1190 - float(_S1191));
}

__device__ float blurOf(float filter_1, float min_pdf_2)
{
    float _S1195 = (F32_sqrt(((F32_sqrt((1.0f - filter_1 * min_pdf_2))) * 0.5f)));
    bool _S1196 = blurs(filter_1, min_pdf_2);
    float _S1197 = _slang_select(_S1196, _S1195,0.0f);
    return _S1197;
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_21)
{
    float _S1198 = rgb_to_greyscale(material_21->translucent);
    return _S1198 > 0.0f;
}

__device__ float dispersedIor(float ior_2, float dispersion_1, float wavelength_9)
{
    bool _S1199 = !(dispersion_1 > 0.0f);
    if(_S1199)
    {
        return ior_2;
    }
    float _S1200 = (ior_2 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    return ior_2 + _S1200 * (1.0f / (wavelength_9 * wavelength_9) - 2.89662933349609375f);
}

__device__ float2  vertexEta(BSDFMaterial material_22, float n_dot_v_0)
{
    bool _S1201 = n_dot_v_0 < 0.0f;
    float _S1202 = _slang_select(_S1201, material_22.ior,1.0f);
    float _S1203 = _slang_select(_S1201, 1.0f,material_22.ior);
    return make_float2 (_S1202, _S1203);
}

__device__ float2  wavelengthEta(BSDFMaterial material_23, float n_dot_v_1, float wavelength_10)
{
    BSDFMaterial refractive_0 = material_23;
    bool _S1204 = wavelength_10 > 0.0f;
    if(_S1204)
    {
        float _S1205 = dispersedIor(material_23.ior, material_23.dispersion, wavelength_10);
        (&refractive_0)->ior = _S1205;
    }
    float2  _S1206 = vertexEta(refractive_0, n_dot_v_1);
    return _S1206;
}

__device__ bool neeDecision(BSDFMaterial material_24, float n_dot_v_2, float eta_i_6, float eta_o_5)
{
    float _S1207 = fresnel((F32_abs((n_dot_v_2))), eta_i_6, eta_o_5);
    float3  _S1208 = mix_0(make_float3 (_S1207), material_24.albedo, material_24.metallic);
    float _S1209 = rgb_to_greyscale(_S1208);
    float _S1210 = (F32_max(((1.0f - _S1209) * (1.0f - material_24.metallic) * (1.0f - material_24.transmission)), (0.0f)));
    bool _S1211 = _S1210 > 0.03999999910593033f;
    bool _S1212;
    if(_S1211)
    {
        _S1212 = true;
    }
    else
    {
        _S1212 = (material_24.roughness) > 0.10000000149011612f;
    }
    return _S1212;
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
            BSDFMaterial _S1213 = (fkClosureMaterial((offset_3), (k_4)));
            BSDFMaterial _S1214 = pathMaterial(_S1213, wavelength_11);
            BSDFMaterial _S1215 = blurred(_S1214, blur_3);
            bool _S1216 = neeDecision(_S1215, n_dot_v_3, eta_i_7, eta_o_6);
            nee_0 = _S1216;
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
    MediumSides _S1217;
    (&_S1217)->behind = *behind_1;
    (&_S1217)->front = *front_0;
    (&_S1217)->fillings = fillings_1;
    (&_S1217)->face = face_1;
    return _S1217;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_7, FKMedium * medium_0, uint filling_1, float3  dir_15, FKMedium * outside_0)
{
    float3  _S1218 = surface_7->geometry_n;
    MediumSides _S1219 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_1), surface_7->geometry_n);
    MediumSides sides_0 = _S1219;
    bool _S1220 = surface_7->encloses;
    if(_S1220)
    {
        (&sides_0)->behind = surface_7->volume;
        *&((&(&sides_0)->fillings)->x) = surface_7->fills;
        bool _S1221 = (dot_0(dir_15, _S1218)) > 0.0f;
        if(_S1221)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_8, bool turned_1, float3  extinction_2, uint filling_2, float3  dir_16, uint depth_4, uint lobe_3, float length_3, float width_2, FKHit * own_1, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1222 = surface_8->geometry_n;
    ShadowContext _S1223 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_2), surface_8->geometry_n, depth_4, lobe_3, true, length_3, width_2, own_1, fiber_1);
    bool _S1224 = surface_8->encloses;
    ShadowContext context_4;
    if(_S1224)
    {
        FKSurface faced_1 = *surface_8;
        float3  _S1225 = - _S1222;
        float3  _S1226 = _slang_select(turned_1, _S1225,_S1222);
        (&faced_1)->geometry_n = _S1226;
        FKMedium _S1227 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1228 = faced_1;
        FKMedium _S1229 = _S1227;
        MediumSides _S1230 = mediumSides_0(&_S1228, &_S1229, filling_2, dir_16, outside_1);
        ShadowContext _S1231 = ShadowContext_x24init_0(_S1230.behind.extinction, _S1230.front.extinction, _S1230.fillings, _S1222, depth_4, lobe_3, true, length_3, width_2, own_1, fiber_1);
        if(turned_1)
        {
            uint2  _S1232 = _S1230.fillings;
            ShadowContext _S1233 = ShadowContext_x24init_0(_S1230.front.extinction, _S1230.behind.extinction, uint2 {_S1232.y, _S1232.x}, _S1222, depth_4, lobe_3, true, length_3, width_2, own_1, fiber_1);
            context_4 = _S1233;
        }
        else
        {
            context_4 = _S1231;
        }
    }
    else
    {
        context_4 = _S1223;
    }
    return context_4;
}

__device__ __noinline__ float3  closuresBSDF(float3  in_dir_8, float3  out_dir_2, float3  n_12, uint offset_4, uint count_5, float wavelength_12, float blur_4, uint mask_4, float eta_i_8, float eta_o_7, bool refracted_6, uint random_state_11, float * density_7)
{
    float3  _S1234;
    uint i_21;
    FixedArray<float3 , 6>  terms_4;
    FixedArray<float, 6>  pdfs_5;
    for(;;)
    {
        float3  _S1235 = make_float3 (0.0f);
        _S1234 = _S1235;
        FixedArray<float3 , 6>  _S1236 = { { _S1235, _S1235, _S1235, _S1235, _S1235, _S1235 } };
        terms_4[int(0)] = _S1235;
        terms_4[int(1)] = _S1235;
        terms_4[int(2)] = _S1235;
        terms_4[int(3)] = _S1235;
        terms_4[int(4)] = _S1235;
        terms_4[int(5)] = _S1235;
        FixedArray<float, 6>  _S1237 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S1238 = (fkClosureWeight((offset_4), (k_6)));
            float total_3 = total_2 + _S1238;
            uint k_7 = k_6 + 1U;
            k_6 = k_7;
            total_2 = total_3;
        }
        bool _S1239 = !(total_2 > 0.0f);
        if(_S1239)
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
            BSDFMaterial _S1240 = (fkClosureMaterial((offset_4), (k_6)));
            BSDFMaterial _S1241 = pathMaterial(_S1240, wavelength_12);
            BSDFMaterial _S1242 = blurred(_S1241, blur_4);
            Facets _S1243 = drawFacets(in_dir_8, n_12, _S1242, random_state_11);
            FixedArray<float3 , 6>  throughputs_2;
            FixedArray<float, 6>  lp_1;
            BSDF(in_dir_8, out_dir_2, n_12, _S1242, eta_i_8, eta_o_7, refracted_6, _S1243, &throughputs_2, &lp_1);
            float _S1244 = (fkClosureWeight((offset_4), (k_6)));
            uint _S1245 = droppedLobes(mask_4, _S1242);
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
                bool _S1246 = (lp_1[i_21]) > 0.0f;
                if(_S1246)
                {
                    float3  _S1247 = make_float3 (_S1244) * throughputs_2[i_21] * make_float3 (lp_1[i_21]);
                    bool _S1248 = ((_S1245 >> i_21) & 1U) == 1U;
                    float3  _S1249 = _slang_select(_S1248, _S1235,_S1247);
                    float3  _S1250 = terms_4[i_21] + _S1249;
                    terms_4[i_21] = _S1250;
                    float _S1251 = _S1244 / total_2 * lp_1[i_21];
                    float _S1252 = pdfs_5[i_21] + _S1251;
                    pdfs_5[i_21] = _S1252;
                    float _S1253 = *density_7 + _S1251;
                    *density_7 = _S1253;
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
    float3  f_9 = _S1234;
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
    float3  _S1254 = light_2->dir;
    bool _S1255 = (dot_0(surface_9->geometry_n, - in_dir_9) * dot_0(surface_9->geometry_n, light_2->dir)) <= 0.0f;
    float density_8;
    float3  _S1256 = closuresBSDF(in_dir_9, _S1254, surface_9->smooth_n, surface_9->closure_offset, surface_9->closure_count, wavelength_13, blur_5, mask_5, eta_3.x, eta_3.y, _S1255, surface_9->random_state, &density_8);
    bool _S1257;
    if(competing_4)
    {
        _S1257 = (light_2->density) != 0.0f;
    }
    else
    {
        _S1257 = false;
    }
    float3  _S1258 = _S1256 * light_2->radiance;
    float _S1259 = light_2->density * light_2->density;
    float _S1260 = _S1259 / (_S1259 + density_8 * density_8);
    float _S1261 = _slang_select(_S1257, _S1260,1.0f);
    return _S1258 * make_float3 (_S1261);
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_10, TreeSample * light_3, float3  smooth_n_6, float3  geometry_n_4, BSDFMaterial * material_25, float eta_i_9, float eta_o_8, bool competing_5, Facets * facets_3, uint mask_6)
{
    float3  _S1262 = light_3->dir;
    bool _S1263 = (dot_0(geometry_n_4, - in_dir_10) * dot_0(geometry_n_4, light_3->dir)) <= 0.0f;
    FixedArray<float3 , 6>  throughputs_3;
    FixedArray<float, 6>  pdfs_6;
    BSDF(in_dir_10, _S1262, smooth_n_6, *material_25, eta_i_9, eta_o_8, _S1263, *facets_3, &throughputs_3, &pdfs_6);
    bool _S1264;
    if(competing_5)
    {
        _S1264 = (light_3->density) != 0.0f;
    }
    else
    {
        _S1264 = false;
    }
    float3  _S1265 = make_float3 (0.0f);
    uint _S1266 = droppedLobes(mask_6, *material_25);
    uint i_24 = 0U;
    float3  f_11 = _S1265;
    for(;;)
    {
        if(i_24 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1267 = (pdfs_6[i_24]) > 0.0f;
        bool _S1268;
        if(_S1267)
        {
            _S1268 = ((_S1266 >> i_24) & 1U) == 0U;
        }
        else
        {
            _S1268 = false;
        }
        if(_S1268)
        {
            float3  f_12;
            if(_S1264)
            {
                float _S1269 = light_3->density;
                float _S1270 = pdfs_6[i_24] / light_3->density;
                float3  f_13 = f_11 + throughputs_3[i_24] * make_float3 (pdfs_6[i_24]) / make_float3 (_S1269 * (1.0f + _S1270 * _S1270));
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
    float3  _S1271 = f_11 * light_3->radiance;
    float3  _S1272 = _S1271 * make_float3 (light_3->density);
    float3  _S1273 = _slang_select(_S1264, _S1272,_S1271);
    return _S1273;
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_3, uint random_state_12, bool refracted_7, uint lobe_4, float pdf_6)
{
    SampleBSDF _S1274;
    (&_S1274)->unit_direction = unit_direction_1;
    (&_S1274)->throughput = throughput_3;
    (&_S1274)->random_state = random_state_12;
    (&_S1274)->refracted = refracted_7;
    (&_S1274)->lobe = lobe_4;
    (&_S1274)->pdf = pdf_6;
    return _S1274;
}

struct ClosurePick_0
{
    BSDFMaterial material_26;
    Facets facets_4;
    float total_4;
};

static __device__ ClosurePick_0 ClosurePick_x24init_0(BSDFMaterial * material_27, Facets * facets_5, float total_5)
{
    ClosurePick_0 _S1275;
    (&_S1275)->material_26 = *material_27;
    (&_S1275)->facets_4 = *facets_5;
    (&_S1275)->total_4 = total_5;
    return _S1275;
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
        float _S1276 = (fkClosureWeight((offset_5), (k_9)));
        float total_7 = total_6 + _S1276;
        uint k_10 = k_9 + 1U;
        k_9 = k_10;
        total_6 = total_7;
    }
    float3  _S1277 = make_float3 (0.0f);
    float3  _S1278 = make_float3 (1.0f);
    Facets _S1279 = Facets_x24init_0(_S1277, _S1277);
    BSDFMaterial _S1280 = Material_x24init_0(_S1277, _S1277, 0.0f, 0.0f, 0.0f, 0.0f, _S1277, _S1278, 1.0f, _S1277, _S1277, 0.5f, 0.0f, 0.0f, _S1277, 0.0f, _S1277, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1278, _S1277);
    Facets _S1281 = _S1279;
    ClosurePick_0 _S1282 = ClosurePick_x24init_0(&_S1280, &_S1281, 0.0f);
    ClosurePick_0 picked_0 = _S1282;
    (&picked_0)->total_4 = total_6;
    bool _S1283 = !(total_6 > 0.0f);
    if(_S1283)
    {
        return picked_0;
    }
    Random _S1284 = draw(random_state_13, 2147483650U);
    float _S1285 = _S1284.value * total_6;
    uint pick_2 = 0U;
    float u_3 = _S1285;
    for(;;)
    {
        uint _S1286 = pick_2 + 1U;
        if(_S1286 < count_6)
        {
        }
        else
        {
            break;
        }
        float _S1287 = (fkClosureWeight((offset_5), (pick_2)));
        bool _S1288 = !(u_3 >= _S1287);
        if(_S1288)
        {
            break;
        }
        float u_4 = u_3 - _S1287;
        pick_2 = _S1286;
        u_3 = u_4;
    }
    BSDFMaterial _S1289 = (fkClosureMaterial((offset_5), (pick_2)));
    BSDFMaterial _S1290 = pathMaterial(_S1289, wavelength_14);
    BSDFMaterial _S1291 = blurred(_S1290, blur_6);
    (&picked_0)->material_26 = _S1291;
    Facets _S1292 = drawFacets(in_dir_11, smooth_n_7, (&picked_0)->material_26, random_state_13);
    (&picked_0)->facets_4 = _S1292;
    return picked_0;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_11, float3  n_i_11, float n_i_dot_v_3, BSDFMaterial material_28, Weights w_14, uint random_state_14)
{
    float2  _S1293 = drawPair(random_state_14, 3U);
    float _S1294 = _S1293.x;
    float _S1295 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1294 * _S1294))))));
    float _S1296 = 6.28318548202514648f * _S1293.y;
    float3  _S1297 = tangentToWorld(make_float3 (_S1295 * (F32_cos((_S1296))), _S1294, _S1295 * (F32_sin((_S1296)))), n_i_11);
    float3  _S1298 = _S1297 + v_11;
    float3  _S1299 = ((((_S1298)) * make_float3(rnorm3df(((_S1298)).x, ((_S1298)).y, ((_S1298)).z))));
    float3  _S1300 = sheenVelvetBSDF(_S1297, v_11, _S1299, n_i_11, material_28, w_14);
    float _S1301 = sheenVelvetPDF(_S1294, n_i_dot_v_3, w_14);
    return SampleBSDF_x24init_0(_S1297, _S1300, random_state_14, false, 4U, _S1301);
}

__device__ __forceinline__ SampleBSDF coatSample(float3  in_dir_12, float3  v_12, float3  coat_h_4, CoatFrame coat_frame_5, Weights w_15, uint random_state_15)
{
    float3  _S1302 = reflect_0(in_dir_12, coat_h_4);
    float3  _S1303 = ((((_S1302)) * make_float3(rnorm3df(((_S1302)).x, ((_S1302)).y, ((_S1302)).z))));
    float3  _S1304 = coatBSDF(w_15);
    float _S1305 = coatPDF(v_12, coat_h_4, coat_frame_5, w_15);
    return SampleBSDF_x24init_0(_S1303, _S1304, random_state_15, false, 5U, _S1305);
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1306 = (F32_sqrt((random_1_0)));
    float _S1307 = 6.28318548202514648f * random_2_0;
    float _S1308 = _S1306 * (F32_cos((_S1307)));
    float _S1309 = _S1306 * (F32_sin((_S1307)));
    float _S1310 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1308 * _S1308 - _S1309 * _S1309))))));
    return make_float3 (_S1308, _S1310, _S1309);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_5, float3  n_i_12, float n_i_dot_v_4, BSDFMaterial material_29, Weights w_16, uint random_state_16)
{
    float2  _S1311 = drawPair(random_state_16, 3U);
    float3  _S1312 = sampleCosWeightedHemisphere(_S1311.x, _S1311.y);
    bool _S1313 = u_5 < (w_16.p_diffuse * w_16.translucent_share);
    float _S1314 = _S1312.y;
    float _S1315 = - _S1314;
    float _S1316 = _slang_select(_S1313, _S1315,_S1314);
    float3  _S1317 = tangentToWorld(make_float3 (_S1312.x, _S1316, _S1312.z), n_i_12);
    float3  _S1318 = diffuseBSDF(_S1317, n_i_12, material_29, w_16);
    float _S1319 = diffusePDF(_S1316, n_i_dot_v_4, material_29, w_16);
    return SampleBSDF_x24init_0(_S1317, _S1318, random_state_16, _S1313, 0U, _S1319);
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_13, ToonProfile profile_3, Weights w_17, uint random_state_17)
{
    float2  _S1320 = drawPair(random_state_17, 3U);
    float _S1321 = _S1320.x * profile_3.norm / 6.28318548202514648f;
    float core_0;
    if(profile_3.glossy)
    {
        float _S1322 = (F32_acos((clamp_0(1.0f - _S1321, -1.0f, 1.0f))));
        core_0 = _S1322;
    }
    else
    {
        float _S1323 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1321)))), (1.0f))))));
        core_0 = _S1323;
    }
    float _S1324 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1325 = core_0 < (profile_3.a);
    float _S1326 = _slang_select(_S1325, core_0,_S1324);
    float t_7 = _S1326;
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
        float _S1327 = toonP(t_7, profile_3.a, profile_3.s);
        float _S1328 = _S1327 * (F32_sin((t_7)));
        float _S1329 = (F32_cos((t_7)));
        float _S1330 = _slang_select(profile_3.glossy, 1.0f,_S1329);
        float _S1331 = _S1328 * _S1330;
        float _S1332 = toonIntegral(t_7, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1333 = (_S1332 - _S1321) / _S1331;
        bool _S1334 = _S1331 > 0.0f;
        float _S1335 = _slang_select(_S1334, _S1333,0.0f);
        float _S1336 = clamp_0(t_7 - _S1335, 0.0f, profile_3.b);
        int k_12 = k_11 + int(1);
        t_7 = _S1336;
        k_11 = k_12;
    }
    float _S1337 = 6.28318548202514648f * _S1320.y;
    float _S1338 = (F32_sin((t_7)));
    float3  _S1339 = tangentToWorld(make_float3 (_S1338 * (F32_cos((_S1337))), (F32_cos((t_7))), _S1338 * (F32_sin((_S1337)))), profile_3.axis);
    float3  _S1340 = toonBSDF(_S1339, n_i_13, profile_3, w_17);
    bool _S1341 = (dot_0(n_i_13, _S1339)) < 0.0f;
    float _S1342 = toonPDF(_S1339, n_i_13, profile_3, w_17);
    return SampleBSDF_x24init_0(_S1339, _S1340, random_state_17, _S1341, 6U, _S1342);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_2, float3  n_i_14, float alpha_7, AnisotropicFrame frame_5, BSDFMaterial material_30, Weights w_18, float pdf_h_2, float eta_i_10, float eta_o_9, uint random_state_18)
{
    float _S1343 = maskingG1(w_18.refracted, n_i_14, -1.0f, alpha_7, frame_5);
    float3  _S1344 = refractBSDF(_S1343, material_30, w_18);
    float _S1345 = refractPDF(dot_0(w_18.refracted, ggx_n_2), pdf_h_2, w_18, eta_i_10, eta_o_9);
    return SampleBSDF_x24init_0(w_18.refracted, _S1344, random_state_18, true, 1U, _S1345);
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_13, float3  ggx_n_3, float3  n_i_15, float alpha_8, AnisotropicFrame frame_6, Weights w_19, float pdf_h_3, uint random_state_19)
{
    float3  _S1346 = reflect_0(in_dir_13, ggx_n_3);
    float3  _S1347 = ((((_S1346)) * make_float3(rnorm3df(((_S1346)).x, ((_S1346)).y, ((_S1346)).z))));
    float _S1348 = maskingG1(_S1347, n_i_15, 1.0f, alpha_8, frame_6);
    float3  _S1349 = reflectBSDF(_S1348, w_19);
    float _S1350 = reflectPDF(pdf_h_3, w_19);
    return SampleBSDF_x24init_0(_S1347, _S1349, random_state_19, false, 2U, _S1350);
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_14, float3  n_13, BSDFMaterial material_31, float eta_i_11, float eta_o_10, Facets facets_6, uint random_init_0, float2  screen_space_0)
{
    float3  _S1351 = negate_0(in_dir_14);
    float _S1352 = dot_0(n_13, _S1351);
    float _S1353 = sign_0(_S1352);
    float3  n_i_16 = n_13 * make_float3 (_S1353);
    float _S1354 = (F32_abs((_S1352)));
    float _S1355 = material_31.roughness;
    float _S1356 = _S1355 * _S1355;
    AnisotropicFrame _S1357 = anisotropicFrame(material_31, n_i_16);
    SheenProfile _S1358 = sheenProfile(_S1351, n_i_16, material_31);
    CoatFrame _S1359 = coatFrame(material_31, n_i_16);
    float3  _S1360 = coatSeries(_S1359, material_31);
    Weights _S1361 = lobeWeights(in_dir_14, _S1351, n_i_16, facets_6.h, facets_6.coat_h, facets_6.h, facets_6.coat_h, _S1357, _S1358, _S1359, _S1360, material_31, eta_i_11, eta_o_10);
    Random _S1362 = draw(random_init_0, 2U);
    bool _S1363 = (_S1362.value) < (_S1361.p_sheen_velvet);
    if(_S1363)
    {
        SampleBSDF _S1364 = sheenVelvetSample(_S1351, n_i_16, _S1354, material_31, _S1361, _S1362.state);
        return _S1364;
    }
    float _S1365 = _S1362.value - _S1361.p_sheen_velvet;
    bool _S1366 = _S1365 < (_S1361.p_coat);
    if(_S1366)
    {
        SampleBSDF _S1367 = coatSample(in_dir_14, _S1351, facets_6.coat_h, _S1359, _S1361, _S1362.state);
        return _S1367;
    }
    float _S1368 = _S1365 - _S1361.p_coat;
    bool _S1369 = _S1368 < (_S1361.p_diffuse);
    if(_S1369)
    {
        SampleBSDF _S1370 = diffuseSample(_S1368, n_i_16, _S1354, material_31, _S1361, _S1362.state);
        return _S1370;
    }
    bool _S1371 = _S1368 < (_S1361.p_diffuse + _S1361.p_toon);
    if(_S1371)
    {
        ToonProfile _S1372 = toonProfile(_S1351, n_i_16, material_31);
        SampleBSDF _S1373 = toonSample(n_i_16, _S1372, _S1361, _S1362.state);
        return _S1373;
    }
    float _S1374 = vndfPDF(_S1351, facets_6.h, n_i_16, _S1354, _S1356, _S1357, _S1361.v_dot_h);
    bool _S1375 = (_S1368 - _S1361.p_toon) < (_S1361.p_diffuse + _S1361.p_refract);
    if(_S1375)
    {
        SampleBSDF _S1376 = refractSample(facets_6.h, n_i_16, _S1356, _S1357, material_31, _S1361, _S1374, eta_i_11, eta_o_10, _S1362.state);
        return _S1376;
    }
    SampleBSDF _S1377 = reflectSample(in_dir_14, facets_6.h, n_i_16, _S1356, _S1357, _S1361, _S1374, _S1362.state);
    return _S1377;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_15, float3  out_dir_3, float3  n_14, float eta_i_12, float eta_o_11)
{
    float3  _S1378 = negate_0(in_dir_15);
    float3  _S1379 = negate_0(make_float3 (eta_i_12) * _S1378 + make_float3 (eta_o_11) * out_dir_3);
    float3  _S1380 = ((((_S1379)) * make_float3(rnorm3df(((_S1379)).x, ((_S1379)).y, ((_S1379)).z))));
    float _S1381 = sign_0(dot_0(n_14, _S1378));
    float _S1382 = sign_0(dot_0(_S1379, n_14 * make_float3 (_S1381)));
    return _S1380 * make_float3 (_S1382);
}

static __device__ __noinline__ float closuresDensity_0(float3  in_dir_16, float3  out_dir_4, float3  n_15, uint offset_6, uint count_7, float wavelength_15, float blur_7, float eta_i_13, float eta_o_12, bool refracted_8, uint random_state_20)
{
    float density_9;
    FixedArray<float3 , 6>  terms_5;
    FixedArray<float, 6>  pdfs_7;
    for(;;)
    {
        float3  _S1383 = make_float3 (0.0f);
        FixedArray<float3 , 6>  _S1384 = { { _S1383, _S1383, _S1383, _S1383, _S1383, _S1383 } };
        terms_5[int(0)] = _S1383;
        terms_5[int(1)] = _S1383;
        terms_5[int(2)] = _S1383;
        terms_5[int(3)] = _S1383;
        terms_5[int(4)] = _S1383;
        terms_5[int(5)] = _S1383;
        FixedArray<float, 6>  _S1385 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S1386 = (fkClosureWeight((offset_6), (k_13)));
            float total_9 = total_8 + _S1386;
            uint k_14 = k_13 + 1U;
            k_13 = k_14;
            total_8 = total_9;
        }
        bool _S1387 = !(total_8 > 0.0f);
        if(_S1387)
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
            BSDFMaterial _S1388 = (fkClosureMaterial((offset_6), (k_13)));
            BSDFMaterial _S1389 = pathMaterial(_S1388, wavelength_15);
            BSDFMaterial _S1390 = blurred(_S1389, blur_7);
            Facets _S1391 = drawFacets(in_dir_16, n_15, _S1390, random_state_20);
            FixedArray<float3 , 6>  throughputs_4;
            FixedArray<float, 6>  lp_2;
            BSDF(in_dir_16, out_dir_4, n_15, _S1390, eta_i_13, eta_o_12, refracted_8, _S1391, &throughputs_4, &lp_2);
            float _S1392 = (fkClosureWeight((offset_6), (k_13)));
            uint _S1393 = droppedLobes(0U, _S1390);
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
                bool _S1394 = (lp_2[i_26]) > 0.0f;
                if(_S1394)
                {
                    float3  _S1395 = make_float3 (_S1392) * throughputs_4[i_26] * make_float3 (lp_2[i_26]);
                    bool _S1396 = ((_S1393 >> i_26) & 1U) == 1U;
                    float3  _S1397 = _slang_select(_S1396, _S1383,_S1395);
                    float3  _S1398 = terms_5[i_26] + _S1397;
                    terms_5[i_26] = _S1398;
                    float _S1399 = _S1392 / total_8 * lp_2[i_26];
                    float _S1400 = pdfs_7[i_26] + _S1399;
                    pdfs_7[i_26] = _S1400;
                    float density_11 = density_9 + _S1399;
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
    uint _S1401 = insertBits_0(suffix_0, 0U, 24U, 5U);
    uint _S1402 = (limits_1 | 545392672U) - (counts_7 & 3749574623U) - _S1401;
    uint _S1403 = extractBits_0(counts_7, 24U, 5U);
    uint _S1404 = extractBits_0(suffix_0, 24U, 5U);
    bool _S1405 = _S1403 == _S1404;
    bool _S1406;
    if(_S1405)
    {
        _S1406 = (_S1402 & 545392672U) == 545392672U;
    }
    else
    {
        _S1406 = false;
    }
    return _S1406;
}

__device__ uint bounceKind(uint lobe_5, bool through_3)
{
    bool _S1407 = lobe_5 == 0U;
    bool _S1408;
    if(_S1407)
    {
        _S1408 = true;
    }
    else
    {
        _S1408 = lobe_5 == 4U;
    }
    if(_S1408)
    {
        _S1408 = true;
    }
    else
    {
        _S1408 = lobe_5 == 6U;
    }
    uint _S1409 = _slang_select(_S1408, 0U,6U);
    bool _S1410 = lobe_5 == 1U;
    if(_S1410)
    {
        _S1408 = true;
    }
    else
    {
        _S1408 = through_3;
    }
    uint _S1411 = _slang_select(_S1408, 12U,_S1409);
    return _S1411;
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
    float3  _S1412 = make_float3 (0.0f);
    Shift _S1413 = Shift_x24init_0(_S1412, 0.0f);
    uint _S1414 = first_r_0->path;
    uint _S1415 = extractBits_0(first_r_0->path, 0U, 5U);
    uint _S1416 = extractBits_0(_S1414, 5U, 5U);
    uint _S1417 = extractBits_0(_S1414, 10U, 2U);
    uint _S1418 = extractBits_0(_S1414, 12U, 3U);
    uint _S1419 = _S1416 - 1U;
    bool _S1420 = _S1418 == 3U;
    uint _S1421 = _slang_select(_S1420, 1U,0U);
    uint _S1422 = _S1415 + _S1421;
    bool _S1423 = _S1417 == 0U;
    uint _S1424 = _slang_select(_S1423, _S1422,_S1419);
    FKHit _S1425 = (fcptReservoirHit((*first_r_0)));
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
    bool _S1426 = wave_0->resume_0;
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
    if(_S1426)
    {
        ray_4 = wave_0->ray_3;
        hit_2 = wave_0->hit_1;
        float _S1427 = wave_0->spread_0;
        float _S1428 = wave_0->width_0;
        uint _S1429 = wave_0->layer_1;
        bool _S1430 = wave_0->passed_0;
        bool _S1431 = wave_0->passes_0;
        scatter_in_1 = wave_0->scatter_in_0;
        weight_3 = wave_0->weight_2;
        glowed_1 = wave_0->glowed_0;
        extinction_in_1 = wave_0->extinction_in_0;
        g_in_1 = wave_0->g_in_0;
        filling_3 = wave_0->filling_0;
        bool _S1432 = wave_0->turned_0;
        float3  _S1433 = wave_0->throughput_1;
        float _S1434 = wave_0->density_5;
        bool _S1435 = wave_0->is_inside_5;
        float _S1436 = wave_0->wavelength_7;
        float3  _S1437 = wave_0->spectral_weight_1;
        nee_vertex_2 = wave_0->nee_vertex_1;
        float _S1438 = wave_0->threshold_0;
        float3  _S1439 = wave_0->reconnection_0;
        prev_2 = wave_0->prev_1;
        float _S1440 = wave_0->sky_pdf_1;
        chain_2 = wave_0->chain_1;
        uint _S1441 = wave_0->strata_1;
        float3  _S1442 = wave_0->chain_throughput_1;
        spectral_weight_2 = _S1437;
        wavelength_16 = _S1436;
        sky_pdf_3 = _S1440;
        spread_3 = _S1427;
        density_13 = _S1434;
        throughput_4 = _S1433;
        is_inside_6 = _S1435;
        chain_throughput_2 = _S1442;
        strata_2 = _S1441;
        width_5 = _S1428;
        layer_2 = _S1429;
        passed_1 = _S1430;
        passes_1 = _S1431;
        turned_2 = _S1432;
        threshold_1 = _S1438;
        reconnection_1 = _S1439;
    }
    else
    {
        float3  _S1443 = first_3->x1 - first_3->x0;
        float3  _S1444 = ((((_S1443)) * make_float3(rnorm3df(((_S1443)).x, ((_S1443)).y, ((_S1443)).z))));
        FKRay _S1445 = Ray_x24init_0(first_3->x1, _S1444);
        ray_4 = _S1445;
        hit_2 = first_3->hit;
        scatter_in_1 = _S1412;
        float3  _S1446 = make_float3 (1.0f);
        weight_3 = _S1446;
        glowed_1 = _S1412;
        extinction_in_1 = _S1412;
        g_in_1 = 0.0f;
        filling_3 = 4294967295U;
        float _S1447 = first_3->spread;
        float _S1448 = first_3->width;
        float width_6 = _S1448 + _S1447 * length_0(_S1443);
        NEEVertex _S1449 = NEEVertex_x24init_0(true, 0.0f, _S1412, _S1412, _S1412);
        nee_vertex_2 = _S1449;
        Vertex _S1450 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
        prev_2 = _S1450;
        Reservoir _S1451 = (Reservoir{});
        chain_2 = _S1451;
        (&chain_2)->seed = first_r_0->seed;
        uint _S1452 = extractBits_0(_S1414, 24U, 8U);
        uint strata_3 = insertBits_0(0U, _S1452, 24U, 8U);
        (&chain_2)->path = strata_3;
        spectral_weight_2 = _S1446;
        wavelength_16 = 0.0f;
        sky_pdf_3 = 0.0f;
        spread_3 = _S1447;
        density_13 = 1.0f;
        throughput_4 = _S1446;
        is_inside_6 = false;
        chain_throughput_2 = _S1412;
        strata_2 = strata_3;
        width_5 = width_6;
        layer_2 = 0U;
        passed_1 = false;
        passes_1 = false;
        turned_2 = false;
        threshold_1 = 0.0f;
        reconnection_1 = _S1412;
    }
    uint _S1453 = (fcptMaxBounces());
    bool _S1454 = !sel_2->sums;
    uint last_b_1;
    if(_S1454)
    {
        uint _S1455 = (U32_min((_S1453), (30U)));
        last_b_1 = _S1455;
    }
    else
    {
        last_b_1 = _S1453;
    }
    float _S1456 = (fcptFilterGlossy());
    float _S1457 = 1.0f / _S1456;
    float _S1458 = (fcptFilterGlossy());
    bool _S1459 = _S1458 > 0.0f;
    float _S1460 = _slang_select(_S1459, _S1457,4.294967296e+09f);
    uint _S1461 = (fcptCaustics());
    bool _S1462 = (_S1461 & 1U) != 0U;
    uint _S1463 = _slang_select(_S1462, 0U,36U);
    bool _S1464 = (_S1461 & 2U) != 0U;
    uint _S1465 = _slang_select(_S1464, 0U,2U);
    uint _S1466 = _S1463 | _S1465;
    uint _S1467 = (fcptBounceLimits());
    uint _S1468 = extractBits_0(_S1467, 24U, 5U);
    bool _S1469 = _S1468 > 0U;
    uint limits_2;
    if(_S1469)
    {
        uint limits_3 = _S1467 - 16777216U;
        limits_2 = limits_3;
    }
    else
    {
        limits_2 = _S1467;
    }
    bool _S1470 = wave_0->resume_0;
    float min_pdf_4;
    bool diffused_1;
    bool layered_1;
    uint counts_9;
    if(_S1470)
    {
        uint _S1471 = wave_0->last_b_0;
        uint _S1472 = wave_0->counts_3;
        bool _S1473 = wave_0->layered_0;
        float _S1474 = wave_0->min_pdf_0;
        bool _S1475 = wave_0->diffused_0;
        diffused_1 = _S1475;
        min_pdf_4 = _S1474;
        counts_9 = _S1472;
        last_b_1 = _S1471;
        layered_1 = _S1473;
    }
    else
    {
        diffused_1 = false;
        min_pdf_4 = 4.294967296e+09f;
        counts_9 = 0U;
        layered_1 = false;
    }
    bool _S1476 = !wave_0->resume_0;
    float3  throughput_5;
    float3  front_n_0;
    float geometry_density_0;
    float density_14;
    bool viewed_1;
    bool collides_0;
    bool _S1477;
    bool _S1478;
    bool _S1479;
    bool _S1480;
    bool _S1481;
    bool scatter_2;
    bool is_inside_7;
    uint camera_b_1;
    uint b_7;
    int _S1482;
    Shift ended_0;
    if(_S1476)
    {
        float3  _S1483 = first_3->x0;
        (&ray_4)->origin = first_3->x0;
        float _S1484 = length_0(first_3->x1 - _S1483);
        (&hit_2)->distance = _S1484;
        FKMedium _S1485 = (fcptCameraMedium(((&ray_4)->unit_direction), ((&hit_2)->distance), (&filling_3)));
        uint _S1486 = filling_3;
        bool _S1487 = (fcptVaryingUsed());
        uint _S1488 = _slang_select(_S1487, _S1486,4294967295U);
        filling_3 = _S1488;
        scatter_in_1 = _S1485.scatter;
        extinction_in_1 = _S1485.extinction;
        g_in_1 = _S1485.g;
        float _S1489 = first_3->width;
        Reservoir _S1490 = chain_2;
        uint _S1491 = filling_3;
        for(;;)
        {
            bool _S1492 = (fcptVaryingUsed());
            if(_S1492)
            {
                viewed_1 = _S1491 != 4294967295U;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                float _S1493 = (fcptMajorant((_S1491)));
                bool _S1494 = _S1493 > 0.0f;
                collides_0 = _S1494;
            }
            else
            {
                bool _S1495 = any_0(scatter_in_1 > make_float3 (0.0f));
                collides_0 = _S1495;
            }
            if(replay_1)
            {
                _S1477 = 4294967295U == _S1424;
            }
            else
            {
                _S1477 = false;
            }
            if(_S1477)
            {
                _S1477 = _S1417 == 1U;
            }
            else
            {
                _S1477 = false;
            }
            if(_S1477)
            {
                _S1477 = collides_0;
            }
            else
            {
                _S1477 = false;
            }
            if(_S1477)
            {
                ended_0 = _S1413;
                width_5 = _S1489;
                throughput_5 = throughput_4;
                camera_b_1 = 4294967295U;
                viewed_1 = true;
                break;
            }
            bool _S1496 = (&prev_2)->rough;
            if(_S1496)
            {
                _S1477 = !collides_0;
            }
            else
            {
                _S1477 = false;
            }
            (&prev_2)->rough = _S1477;
            uint _S1497 = first_r_0->seed;
            uint _S1498 = stream(_S1497, 384U);
            uint tracking_0 = _S1498;
            float3  _S1499 = make_float3 (1.0f);
            weight_3 = _S1499;
            glowed_1 = _S1412;
            camera_b_1 = 4294967295U;
            width_5 = _S1489;
            for(;;)
            {
                if(((&hit_2)->instance_index) != 4294967295U)
                {
                }
                else
                {
                    _S1482 = int(1);
                    break;
                }
                float _S1500 = (&hit_2)->distance;
                if(viewed_1)
                {
                    float3  _S1501 = (&ray_4)->origin;
                    float3  _S1502 = (&ray_4)->unit_direction;
                    float _S1503 = (&hit_2)->distance;
                    bool _S1504 = camera_b_1 == 4294967295U;
                    uint _S1505 = _slang_select(_S1504, 0U,camera_b_1);
                    uint _S1506 = (&prev_2)->lobe;
                    uint _S1507 = _slang_select(_S1504, 3U,_S1506);
                    float _S1508 = (fcptTrackMedium((_S1491), (_S1501), (_S1502), (_S1503), (&tracking_0), (&weight_3), (&glowed_1), (&scatter_in_1), (&extinction_in_1), (&g_in_1), (_S1505), (_S1507), (_S1504)));
                    geometry_density_0 = _S1508;
                }
                else
                {
                    if(collides_0)
                    {
                        uint _S1509 = noiseAddress(_S1497, camera_b_1);
                        Random _S1510 = draw(_S1509, 10U);
                        float _S1511 = 3.0f * _S1510.value;
                        uint _S1512 = (U32_min((uint(_S1511)), (2U)));
                        float _S1513 = - (F32_log((1.0f - (_S1511 - float(_S1512))))) / *_slang_vector_get_element_ptr(&scatter_in_1, _S1512);
                        geometry_density_0 = _S1513;
                    }
                    else
                    {
                        geometry_density_0 = _S1500;
                    }
                }
                bool _S1514 = !(geometry_density_0 < ((&hit_2)->distance));
                if(_S1514)
                {
                    _S1482 = int(1);
                    break;
                }
                fcptScattered((scatter_in_1), (extinction_in_1));
                if(viewed_1)
                {
                    _S1477 = !replay_1;
                }
                else
                {
                    _S1477 = false;
                }
                if(_S1477)
                {
                    _S1478 = (camera_b_1 + 1U) <= last_b_1;
                }
                else
                {
                    _S1478 = false;
                }
                if(_S1478)
                {
                    float3  _S1515 = pathColor(throughput_4 * glowed_1, spectral_weight_2, wavelength_16);
                    float3  _S1516 = _S1515 / make_float3 (density_13);
                    float3  _S1517 = sel_2->glow + _S1516;
                    sel_2->glow = _S1517;
                }
                else
                {
                }
                glowed_1 = _S1412;
                uint b_8 = camera_b_1 + 1U;
                bool _S1518 = b_8 > last_b_1;
                if(_S1518)
                {
                    _S1479 = true;
                }
                else
                {
                    bool _S1519 = withinLimits(counts_9, limits_2);
                    _S1479 = !_S1519;
                }
                if(_S1479)
                {
                    _S1482 = int(0);
                    ended_0 = _S1413;
                    geometry_density_0 = spread_3;
                    density_14 = width_5;
                    throughput_5 = throughput_4;
                    b_7 = b_8;
                    break;
                }
                float3  _S1520 = (&ray_4)->origin + make_float3 (geometry_density_0) * (&ray_4)->unit_direction;
                (&ray_4)->origin = _S1520;
                bool _S1521 = !viewed_1;
                if(_S1521)
                {
                    float3  _S1522 = flightWeight_0(scatter_in_1, extinction_in_1, geometry_density_0, true);
                    float3  _S1523 = throughput_4 * _S1522;
                    throughput_5 = _S1523;
                }
                else
                {
                    bool _S1524 = wavelength_16 > 0.0f;
                    if(_S1524)
                    {
                        float _S1525 = upsample(weight_3, wavelength_16);
                        float3  _S1526 = throughput_4 * make_float3 (_S1525);
                        throughput_5 = _S1526;
                    }
                    else
                    {
                        float3  _S1527 = throughput_4 * weight_3;
                        throughput_5 = _S1527;
                    }
                }
                uint _S1528 = stream(_S1497, b_8 + 320U);
                tracking_0 = _S1528;
                weight_3 = _S1499;
                float width_7 = width_5 + spread_3 * geometry_density_0;
                float _S1529 = spread_3 + 3.14159274101257324f;
                bool _S1530 = !replay_1;
                if(_S1530)
                {
                    _S1480 = true;
                }
                else
                {
                    bool _S1531 = b_8 == _S1424;
                    if(_S1531)
                    {
                        _S1480 = _S1521;
                    }
                    else
                    {
                        _S1480 = false;
                    }
                }
                if(_S1480)
                {
                    float3  _S1532 = (&ray_4)->origin;
                    float3  _S1533 = (&ray_4)->unit_direction;
                    float3  _S1534 = (&ray_4)->unit_direction;
                    uint _S1535 = noiseAddress(_S1497, b_8);
                    float3  _S1536 = extinction_in_1;
                    float3  _S1537 = extinction_in_1;
                    uint2  _S1538 = make_uint2 (_S1491);
                    float3  _S1539 = (&ray_4)->unit_direction;
                    uint _S1540 = arrivalLobe_0(b_8, (&prev_2)->lobe);
                    FKHit _S1541 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                    FKHit _S1542 = _S1541;
                    ShadowContext _S1543 = ShadowContext_x24init_0(_S1536, _S1537, _S1538, _S1539, b_8, _S1540, false, geometry_density_0, width_7, &_S1542, false);
                    ShadowContext _S1544 = _S1543;
                    TreeSample _S1545 = sampleLightTree_0(_S1532, _S1533, _S1534, 0.0f, true, _S1535, &_S1544);
                    float _S1546 = phaseHG_0(g_in_1, dot_0((&ray_4)->unit_direction, _S1545.dir));
                    bool _S1547 = b_8 < last_b_1;
                    if(_S1547)
                    {
                        _S1481 = (_S1545.density) > 0.0f;
                    }
                    else
                    {
                        _S1481 = false;
                    }
                    float _S1548 = _slang_select(_S1481, _S1546,0.0f);
                    float3  _S1549 = throughput_5 * _S1545.radiance;
                    float _S1550 = powerHeuristic(_S1545.density, _S1548);
                    float3  _S1551 = pathColor(_S1549 * make_float3 (_S1546 * _S1550), spectral_weight_2, wavelength_16);
                    front_n_0 = _S1551;
                }
                else
                {
                    front_n_0 = _S1412;
                }
                if(replay_1)
                {
                    _S1481 = b_8 == _S1424;
                }
                else
                {
                    _S1481 = false;
                }
                if(_S1481)
                {
                    bool _S1552 = _S1417 == 2U;
                    if(_S1552)
                    {
                        float _S1553 = resamplingTarget(front_n_0);
                        viewed_1 = _S1553 > 0.0f;
                    }
                    else
                    {
                        viewed_1 = false;
                    }
                    if(viewed_1)
                    {
                        Shift _S1554 = Shift_x24init_0(front_n_0, 1.0f);
                        _S1482 = int(0);
                        ended_0 = _S1554;
                        geometry_density_0 = _S1529;
                        density_14 = width_7;
                        b_7 = b_8;
                        break;
                    }
                    _S1482 = int(0);
                    ended_0 = _S1413;
                    geometry_density_0 = _S1529;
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
                    _S1482 = int(0);
                    ended_0 = _S1413;
                    geometry_density_0 = _S1529;
                    density_14 = width_7;
                    b_7 = b_8;
                    break;
                }
                if(_S1530)
                {
                    Reservoir candidate_3 = _S1490;
                    uint _S1555 = extractBits_0(_S1490.path, 24U, 8U);
                    uint _S1556 = insertBits_0(0U, _S1555, 24U, 8U);
                    uint _S1557 = extractBits_0(_S1490.path, 10U, 2U);
                    bool _S1558 = _S1557 == 1U;
                    if(_S1558)
                    {
                        float3  _S1559 = safeDivide(front_n_0, chain_throughput_2);
                        (&candidate_3)->radiance = _S1559;
                        bool _S1560 = blurs(_S1460, min_pdf_4);
                        uint _S1561 = suffixBounces(counts_9, _S1490.bounces, false, _S1560);
                        (&candidate_3)->bounces = _S1561;
                    }
                    else
                    {
                        uint _S1562 = insertBits_0(_S1556, b_8 + 1U, 5U, 5U);
                        uint _S1563 = insertBits_0(_S1562, 2U, 10U, 2U);
                        (&candidate_3)->path = _S1563;
                    }
                    Reservoir _S1564 = withEnd(candidate_3, 0U, b_8, front_n_0, counts_9);
                    offer(sel_2, _S1564, front_n_0 * make_float3 (scale_3) / make_float3 (density_13));
                    float _S1565 = survivalProbability(abs_0(throughput_5), density_13);
                    bool _S1566 = b_8 >= last_b_1;
                    if(_S1566)
                    {
                        is_inside_7 = true;
                    }
                    else
                    {
                        bool _S1567 = _S1565 < 1.0f;
                        if(_S1567)
                        {
                            uint _S1568 = noiseAddress(_S1497, b_8);
                            Random _S1569 = draw(_S1568, 8U);
                            is_inside_7 = _S1565 < (_S1569.value);
                        }
                        else
                        {
                            is_inside_7 = false;
                        }
                    }
                    if(is_inside_7)
                    {
                        _S1482 = int(0);
                        ended_0 = _S1413;
                        geometry_density_0 = _S1529;
                        density_14 = width_7;
                        b_7 = b_8;
                        break;
                    }
                    float _S1570 = density_13 * _S1565;
                    density_13 = _S1570;
                }
                else
                {
                }
                float phase_pdf_0 = 0.0f;
                uint _S1571 = noiseAddress(_S1497, b_8);
                float3  _S1572 = samplePhase_0(g_in_1, (&ray_4)->unit_direction, _S1571, &phase_pdf_0);
                (&ray_4)->unit_direction = _S1572;
                uint _S1573 = taken(counts_9, 18U);
                float _S1574 = (F32_min((min_pdf_4), (phase_pdf_0)));
                NEEVertex _S1575 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_4)->origin, _S1412, (&ray_4)->origin);
                nee_vertex_2 = _S1575;
                Vertex _S1576 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_6);
                prev_2 = _S1576;
                float _S1577 = (&prev_2)->pdf;
                FKRay _S1578 = ray_4;
                FKHit _S1579 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1580 = (fcptTraverseInstanceBVH((_S1578), (true), (4.294967296e+09f), (false), (_S1579), (false)));
                hit_2 = _S1580;
                camera_b_1 = b_8;
                throughput_4 = throughput_5;
                counts_9 = _S1573;
                spread_3 = _S1529;
                width_5 = width_7;
                min_pdf_4 = _S1574;
                diffused_1 = false;
                sky_pdf_3 = _S1577;
            }
            if(_S1482 != int(1))
            {
                spread_3 = geometry_density_0;
                width_5 = density_14;
                camera_b_1 = b_7;
                viewed_1 = true;
                break;
            }
            ended_0 = _S1413;
            throughput_5 = throughput_4;
            viewed_1 = false;
            break;
        }
        if(viewed_1)
        {
            return ended_0;
        }
        bool _S1581 = camera_b_1 == 4294967295U;
        bool _S1582 = ((&hit_2)->instance_index) == 4294967295U;
        if(_S1582)
        {
            bool _S1583 = blurs(_S1460, min_pdf_4);
            Reservoir _S1584 = chain_2;
            FKRay _S1585 = ray_4;
            Vertex _S1586 = prev_2;
            NEEVertex _S1587 = nee_vertex_2;
            Shift _S1588 = escape_0(first_r_0, replay_1, _S1424, _S1417, _S1415, _S1418, scale_3, strata_2, &_S1584, chain_throughput_2, camera_b_1, &_S1585, throughput_5, density_13, &_S1586, &_S1587, sky_pdf_3, spectral_weight_2, wavelength_16, counts_9, _S1583, sel_2);
            return _S1588;
        }
        FKHit _S1589 = hit_2;
        uint _S1590 = filling_3;
        float3  _S1591 = scatter_in_1;
        float3  _S1592 = extinction_in_1;
        float3  _S1593 = weight_3;
        float3  _S1594 = glowed_1;
        float3  _S1595 = (&ray_4)->origin + make_float3 (_S1589.distance) * (&ray_4)->unit_direction;
        (&ray_4)->origin = _S1595;
        bool _S1596 = (fcptVaryingUsed());
        if(_S1596)
        {
            viewed_1 = _S1590 != 4294967295U;
        }
        else
        {
            viewed_1 = false;
        }
        if(viewed_1)
        {
            bool _S1597 = !replay_1;
            if(_S1597)
            {
                float3  _S1598 = pathColor(throughput_5 * _S1594, spectral_weight_2, wavelength_16);
                float3  _S1599 = _S1598 / make_float3 (density_13);
                float3  _S1600 = sel_2->glow + _S1599;
                sel_2->glow = _S1600;
            }
            else
            {
            }
            float3  _S1601 = throughput_5 * _S1593;
            throughput_5 = _S1601;
        }
        else
        {
            bool _S1602 = any_0(_S1592 > _S1412);
            if(_S1602)
            {
                float3  _S1603 = flightWeight_0(_S1591, _S1592, _S1589.distance, false);
                float3  _S1604 = throughput_5 * _S1603;
                throughput_5 = _S1604;
            }
            else
            {
            }
        }
        float width_8 = width_5 + spread_3 * _S1589.distance;
        viewed_1 = _S1581;
        width_5 = width_8;
    }
    else
    {
        camera_b_1 = 4294967295U;
        viewed_1 = true;
        throughput_5 = throughput_4;
    }
    float2  _S1605 = first_3->raster;
    bool _S1606 = wave_0->resume_0;
    float2  raster_1;
    if(_S1606)
    {
        bool _S1607 = wave_0->viewed_0;
        uint _S1608 = wave_0->camera_b_0;
        float2  _S1609 = wave_0->raster_0;
        camera_b_1 = _S1608;
        viewed_1 = _S1607;
        raster_1 = _S1609;
    }
    else
    {
        raster_1 = _S1605;
    }
    uint _S1610 = camera_b_1 + 1U;
    uint _S1611 = wave_0->b_4;
    bool _S1612 = wave_0->resume_0;
    uint _S1613 = _slang_select(_S1612, _S1611,_S1610);
    b_7 = _S1613;
    for(;;)
    {
        bool _S1614 = b_7 >= (wave_0->stop_1);
        if(_S1614)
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
            return _S1413;
        }
        float2  _S1615 = make_float2 (-1.0f);
        bool _S1616 = (fcptLampsUsed());
        if(_S1616)
        {
            collides_0 = ((&hit_2)->is_point_light) == 1U;
        }
        else
        {
            collides_0 = false;
        }
        if(replay_1)
        {
            _S1477 = b_7 == _S1415;
        }
        else
        {
            _S1477 = false;
        }
        if(_S1477)
        {
            bool _S1617 = _S1418 == 1U;
            if(_S1617)
            {
                _S1478 = true;
            }
            else
            {
                _S1478 = _S1418 == 2U;
            }
            uint _S1618 = _slang_select(_S1478, 1U,0U);
            _S1478 = _S1415 > (last_b_1 + _S1618);
        }
        else
        {
            _S1478 = false;
        }
        if(_S1478)
        {
            return _S1413;
        }
        if(replay_1)
        {
            _S1479 = _S1417 == 1U;
        }
        else
        {
            _S1479 = false;
        }
        if(_S1479)
        {
            _S1480 = b_7 == _S1416;
        }
        else
        {
            _S1480 = false;
        }
        if(_S1480)
        {
            bool _S1619 = ((&hit_2)->instance_index) != (_S1425.instance_index);
            if(_S1619)
            {
                _S1481 = true;
            }
            else
            {
                _S1481 = ((&hit_2)->triangle_index) != (_S1425.triangle_index);
            }
        }
        else
        {
            _S1481 = false;
        }
        if(_S1481)
        {
            return _S1413;
        }
        float3  _S1620 = make_float3 (1.0f);
        FKMedium _S1621 = Medium_x24init_0(_S1412, _S1412, 0.0f);
        BSDFMaterial _S1622 = Material_x24init_0(_S1412, _S1412, 0.0f, 0.0f, 0.0f, 0.0f, _S1412, _S1620, 1.0f, _S1412, _S1412, 0.5f, 0.0f, 0.0f, _S1412, 0.0f, _S1412, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1620, _S1412);
        FKMedium _S1623 = _S1621;
        FKSurface _S1624 = Surface_x24init_0(_S1412, _S1412, 0.0f, &_S1622, false, 0U, 1.0f, false, &_S1623, 4294967295U, _S1412, 0U, 0U);
        FKSurface surface_11 = _S1624;
        bool _S1625 = !collides_0;
        if(_S1625)
        {
            uint _S1626 = first_r_0->seed;
            uint _S1627 = noiseAddress(first_r_0->seed, b_7);
            uint _S1628 = arrivalLobe_0(b_7, (&prev_2)->lobe);
            FKSurface _S1629 = (fcptSurfaceAtPath((hit_2), ((&ray_4)->origin), (_S1627), (width_5), (layer_2), (b_7), (_S1628), ((&ray_4)->unit_direction), (raster_1)));
            surface_11 = _S1629;
            float3  _S1630 = (&(&surface_11)->material)->emissive;
            float3  _S1631 = _slang_select(passed_1, _S1412,_S1630);
            (&(&surface_11)->material)->emissive = _S1631;
            uint _S1632 = noiseAddress(_S1626, b_7);
            Random _S1633 = draw(_S1632, 9U);
            FKSurface _S1634 = surface_11;
            FKSurface _S1635 = uncovered_0(&_S1634, _S1633.value);
            surface_11 = _S1635;
            float3  _S1636 = (&surface_11)->smooth_n;
            float _S1637 = facingSign((&(&surface_11)->material)->transmission, (&surface_11)->geometry_n, (&ray_4)->unit_direction);
            bool _S1638 = _S1637 < 0.0f;
            bool _S1639 = ((&(&surface_11)->material)->transmission) > 0.0f;
            if(_S1639)
            {
                bool _S1640 = arrivesBehind_0((&ray_4)->unit_direction, (&surface_11)->geometry_n);
                scatter_2 = _S1640;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1641 = surface_11;
            FKSurface _S1642 = facingRay_0(&_S1641, (&ray_4)->unit_direction);
            surface_11 = _S1642;
            if(passed_1)
            {
                bool _S1643 = arrivesBehind_0((&ray_4)->unit_direction, (&surface_11)->geometry_n);
                is_inside_7 = _S1643;
            }
            else
            {
                is_inside_7 = scatter_2;
            }
            if(is_inside_7)
            {
                float _S1644 = (&hit_2)->distance;
                float3  _S1645 = (&(&surface_11)->material)->absorption;
                float _S1646 = upsample((&(&surface_11)->material)->absorption, wavelength_16);
                float3  _S1647 = make_float3 (_S1646);
                bool _S1648 = wavelength_16 > 0.0f;
                float3  _S1649 = _slang_select(_S1648, _S1647,_S1645);
                float3  _S1650 = beerLambert(_S1644, _S1649);
                float3  _S1651 = throughput_5 * _S1650;
                throughput_4 = _S1651;
            }
            else
            {
                throughput_4 = throughput_5;
            }
            bool _S1652 = !(&surface_11)->skip;
            float geometry_density_1 = (F32_abs((dot_0((&surface_11)->geometry_n, (&ray_4)->unit_direction)))) / ((&hit_2)->distance * (&hit_2)->distance);
            bool _S1653 = b_7 == _S1610;
            if(_S1653)
            {
                float _S1654 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1654;
            }
            else
            {
                geometry_density_0 = threshold_1;
            }
            float _S1655 = geometry_density_0;
            scatter_2 = _S1652;
            geometry_density_0 = geometry_density_1;
            threshold_1 = _S1655;
            front_n_0 = _S1636;
            turned_2 = _S1638;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            throughput_4 = throughput_5;
            front_n_0 = _S1412;
            is_inside_7 = is_inside_6;
        }
        bool _S1656;
        if(scatter_2)
        {
            _S1656 = (&prev_2)->rough;
        }
        else
        {
            _S1656 = false;
        }
        bool _S1657;
        if(_S1656)
        {
            _S1657 = ((&prev_2)->pdf * geometry_density_0 * threshold_1) <= 1.0f;
        }
        else
        {
            _S1657 = false;
        }
        bool _S1658;
        if(_S1657)
        {
            _S1658 = !layered_1;
        }
        else
        {
            _S1658 = false;
        }
        float _S1659 = dot_0((&surface_11)->smooth_n, - (&ray_4)->unit_direction);
        bool _S1660 = (fcptDispersionUsed());
        bool _S1661;
        if(_S1660)
        {
            _S1661 = wavelength_16 == 0.0f;
        }
        else
        {
            _S1661 = false;
        }
        bool _S1662;
        if(_S1661)
        {
            _S1662 = scatter_2;
        }
        else
        {
            _S1662 = false;
        }
        bool _S1663;
        if(_S1662)
        {
            bool _S1664 = dispersive((&surface_11)->material);
            _S1663 = _S1664;
        }
        else
        {
            _S1663 = false;
        }
        float3  throughput_6;
        if(_S1663)
        {
            uint _S1665 = stream(first_r_0->seed, 512U);
            Random _S1666 = pcg(_S1665);
            uint _S1667 = extractBits_0(_S1414, 25U, 7U);
            float _S1668 = (float(_S1667) + _S1666.value) / 128.0f;
            uint _S1669 = extractBits_0(_S1414, 24U, 1U);
            bool _S1670 = _S1669 == 1U;
            float _S1671 = _slang_select(_S1670, _S1668,_S1666.value);
            float2  _S1672 = sampleWavelength(_S1671);
            float wavelength_17 = _S1672.x;
            float3  _S1673 = wavelengthWeights(wavelength_17);
            float3  _S1674 = _S1673 / make_float3 (_S1672.y);
            float _S1675 = upsample(throughput_4, wavelength_17);
            float3  _S1676 = make_float3 (_S1675);
            float _S1677 = upsample(scatter_in_1, wavelength_17);
            float3  _S1678 = make_float3 (_S1677);
            scatter_in_1 = _S1678;
            float _S1679 = upsample(extinction_in_1, wavelength_17);
            float3  _S1680 = make_float3 (_S1679);
            extinction_in_1 = _S1680;
            wavelength_16 = wavelength_17;
            throughput_6 = _S1676;
            spectral_weight_2 = _S1674;
        }
        else
        {
            throughput_6 = throughput_4;
        }
        float _S1681 = blurOf(_S1460, min_pdf_4);
        BSDFMaterial _S1682 = blurred((&surface_11)->material, _S1681);
        (&surface_11)->material = _S1682;
        uint _S1683 = _slang_select(diffused_1, _S1466,0U);
        BSDFMaterial material_32 = pathMaterial((&surface_11)->material, wavelength_16);
        bool _S1684 = (fcptHairUsed());
        bool _S1685;
        if(_S1684)
        {
            _S1685 = (dot_0((&surface_11)->hair, (&surface_11)->hair)) > 0.0f;
        }
        else
        {
            _S1685 = false;
        }
        bool _S1686;
        if(_S1685)
        {
            _S1686 = true;
        }
        else
        {
            BSDFMaterial _S1687 = material_32;
            bool _S1688 = isTranslucent_0(&_S1687);
            _S1686 = _S1688;
        }
        bool _S1689;
        if(_S1686)
        {
            _S1689 = true;
        }
        else
        {
            bool _S1690 = (material_32.transmission) > 0.0f;
            if(_S1690)
            {
                uint _S1691 = (fcptLayers((hit_2)));
                _S1689 = _S1691 == 1U;
            }
            else
            {
                _S1689 = false;
            }
        }
        float2  _S1692 = wavelengthEta(material_32, _S1659, wavelength_16);
        Facets facets_7;
        if(_S1685)
        {
            Facets _S1693 = Facets_x24init_0(_S1412, _S1412);
            facets_7 = _S1693;
        }
        else
        {
            Facets _S1694 = drawFacets((&ray_4)->unit_direction, (&surface_11)->smooth_n, material_32, (&surface_11)->random_state);
            facets_7 = _S1694;
        }
        bool _S1695 = ((&surface_11)->closure_count) >= 2U;
        bool _S1696 = b_7 <= last_b_1;
        bool _S1697;
        if(_S1696)
        {
            bool _S1698 = withinLimits(counts_9, limits_2);
            _S1697 = _S1698;
        }
        else
        {
            _S1697 = false;
        }
        bool _S1699 = !_S1697;
        bool _S1700;
        if(_S1699)
        {
            _S1700 = b_7 < 30U;
        }
        else
        {
            _S1700 = false;
        }
        bool _S1701;
        if(_S1700)
        {
            uint _S1702 = extractBits_0(counts_9, 24U, 5U);
            uint _S1703 = extractBits_0(limits_2, 24U, 5U);
            _S1701 = _S1702 <= _S1703;
        }
        else
        {
            _S1701 = false;
        }
        bool nee_1;
        if(scatter_2)
        {
            nee_1 = _S1697;
        }
        else
        {
            nee_1 = false;
        }
        bool _S1704;
        if(nee_1)
        {
            _S1704 = _S1695;
        }
        else
        {
            _S1704 = false;
        }
        bool nee_2;
        if(_S1704)
        {
            bool _S1705 = closuresNEE((&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_16, _S1681, _S1659, _S1692.x, _S1692.y);
            nee_2 = _S1705;
        }
        else
        {
            if(nee_1)
            {
                bool _S1706 = neeDecision(material_32, _S1659, _S1692.x, _S1692.y);
                nee_2 = _S1706;
            }
            else
            {
                nee_2 = nee_1;
            }
        }
        bool _S1707;
        if(passed_1)
        {
            _S1707 = true;
        }
        else
        {
            _S1707 = layer_2 != 0U;
        }
        bool nee_3;
        if(_S1707)
        {
            nee_3 = false;
        }
        else
        {
            nee_3 = nee_2;
        }
        float3  _S1708 = emitted_0(material_32.emissive, (&ray_4)->unit_direction, front_n_0);
        float3  emission_0;
        if(collides_0)
        {
            uint _S1709 = arrivalLobe_0(b_7, (&prev_2)->lobe);
            float3  _S1710 = (fcptCalculatePointLightContrib(((&hit_2)->instance_index), ((&ray_4)->unit_direction), (b_7), (_S1709), ((&hit_2)->distance)));
            emission_0 = _S1710;
        }
        else
        {
            emission_0 = _S1708;
        }
        bool _S1711 = !replay_1;
        bool _S1712;
        if(_S1711)
        {
            _S1712 = true;
        }
        else
        {
            _S1712 = b_7 >= _S1424;
        }
        bool _S1713;
        if(_S1712)
        {
            float _S1714 = rgb_to_greyscale(emission_0);
            _S1713 = _S1714 > 0.0f;
        }
        else
        {
            _S1713 = false;
        }
        float3  emission_1;
        if(_S1713)
        {
            NEEVertex _S1715 = nee_vertex_2;
            FKHit _S1716 = hit_2;
            float _S1717 = emissionWeight_0(&_S1715, &_S1716, (&ray_4)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1717);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1718;
        if(replay_1)
        {
            _S1718 = _S1417 == 1U;
        }
        else
        {
            _S1718 = false;
        }
        bool _S1719;
        if(_S1718)
        {
            _S1719 = b_7 > _S1416;
        }
        else
        {
            _S1719 = false;
        }
        bool _S1720;
        if(_S1719)
        {
            _S1720 = b_7 == _S1415;
        }
        else
        {
            _S1720 = false;
        }
        bool _S1721;
        if(_S1720)
        {
            bool _S1722 = _S1418 == 1U;
            if(_S1722)
            {
                _S1721 = true;
            }
            else
            {
                _S1721 = _S1418 == 2U;
            }
        }
        else
        {
            _S1721 = false;
        }
        if(_S1721)
        {
            bool _S1723 = collides_0 != (_S1418 == 2U);
            if(_S1723)
            {
                return _S1413;
            }
            float3  _S1724 = pathColor(throughput_6 * emission_1, spectral_weight_2, wavelength_16);
            return Shift_x24init_0(_S1724 / make_float3 (first_r_0->jac), density_13 / first_r_0->jac);
        }
        uint _S1725 = extractBits_0((&chain_2)->path, 10U, 2U);
        bool _S1726 = _S1725 == 1U;
        Reservoir here_0 = chain_2;
        uint _S1727 = insertBits_0(strata_2, b_7, 5U, 5U);
        uint _S1728 = insertBits_0(_S1727, 1U, 10U, 2U);
        uint _S1729 = insertBits_0(_S1728, (&prev_2)->lobe, 15U, 3U);
        bool _S1730 = (&prev_2)->inside;
        uint _S1731 = _slang_select(_S1730, 1U,0U);
        uint _S1732 = insertBits_0(_S1729, _S1731, 22U, 1U);
        (&here_0)->path = _S1732;
        uint _S1733 = (&here_0)->path;
        bool _S1734 = wavelength_16 > 0.0f;
        uint _S1735 = _slang_select(_S1734, 1U,0U);
        uint _S1736 = insertBits_0(_S1733, _S1735, 23U, 1U);
        (&here_0)->path = _S1736;
        float _S1737 = (&prev_2)->pdf * geometry_density_0;
        (&here_0)->jac = _S1737;
        fcptWithReservoirHit((&here_0), (&hit_2));
        bool _S1738;
        if(replay_1)
        {
            _S1738 = _S1417 == 1U;
        }
        else
        {
            _S1738 = false;
        }
        bool _S1739;
        if(_S1738)
        {
            _S1739 = b_7 == _S1416;
        }
        else
        {
            _S1739 = false;
        }
        bool _S1740 = b_7 == _S1424;
        bool _S1741;
        if(_S1740)
        {
            bool _S1742 = !scatter_2;
            if(_S1742)
            {
                _S1741 = true;
            }
            else
            {
                bool _S1743 = _S1417 != 1U;
                if(_S1743)
                {
                    _S1741 = _S1417 != 3U;
                }
                else
                {
                    _S1741 = false;
                }
            }
        }
        else
        {
            _S1741 = false;
        }
        bool _S1744;
        if(_S1741)
        {
            _S1744 = _S1417 == 2U;
        }
        else
        {
            _S1744 = false;
        }
        bool _S1745;
        if(_S1744)
        {
            _S1745 = !_S1658;
        }
        else
        {
            _S1745 = false;
        }
        bool _S1746;
        if(_S1745)
        {
            _S1746 = _S1418 != 4U;
        }
        else
        {
            _S1746 = false;
        }
        bool _S1747 = _S1416 == _S1415;
        bool _S1748;
        if(_S1747)
        {
            _S1748 = _S1418 == 0U;
        }
        else
        {
            _S1748 = false;
        }
        bool _S1749;
        if(_S1748)
        {
            _S1749 = ((&hit_2)->instance_index) == (_S1425.instance_index);
        }
        else
        {
            _S1749 = false;
        }
        bool _S1750;
        if(_S1749)
        {
            _S1750 = ((&hit_2)->triangle_index) == (_S1425.triangle_index);
        }
        else
        {
            _S1750 = false;
        }
        bool _S1751;
        if(_S1750)
        {
            _S1751 = _S1658;
        }
        else
        {
            _S1751 = false;
        }
        bool _S1752 = _slang_select(_S1739, _S1751,_S1746);
        bool _S1753;
        if(nee_3)
        {
            _S1753 = _slang_select(replay_1, _S1752,scatter_2);
        }
        else
        {
            _S1753 = false;
        }
        TreeSample _S1754 = TreeSample_x24init_0(_S1412, _S1412, 0.0f, 0U);
        uint2  _S1755 = make_uint2 (0U);
        float2  _S1756 = make_float2 (0.0f);
        FKHit _S1757 = Hit_x24init_0(_S1756, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1758 = _S1757;
        ShadowContext _S1759 = ShadowContext_x24init_0(_S1412, _S1412, _S1755, _S1412, 0U, 0U, false, 0.0f, 0.0f, &_S1758, false);
        bool _S1760;
        if(nee_3)
        {
            _S1760 = _S1712;
        }
        else
        {
            _S1760 = false;
        }
        ShadowContext context_5;
        if(_S1760)
        {
            uint _S1761 = arrivalLobe_0(b_7, (&prev_2)->lobe);
            FKMedium _S1762 = (fcptOutsideMedium((hit_2)));
            FKSurface _S1763 = surface_11;
            FKHit _S1764 = hit_2;
            FKMedium _S1765 = _S1762;
            ShadowContext _S1766 = shadowContext_0(&_S1763, turned_2, extinction_in_1, filling_3, (&ray_4)->unit_direction, b_7, _S1761, (&hit_2)->distance, width_5, &_S1764, _S1685, &_S1765);
            context_5 = _S1766;
        }
        else
        {
            context_5 = _S1759;
        }
        float3  lit_0;
        TreeSample light_4;
        if(_S1753)
        {
            float3  light_n_0 = (&surface_11)->smooth_n;
            float3  _S1767 = _slang_select(_S1685, _S1412,light_n_0);
            uint _S1768 = noiseAddress(first_r_0->seed, b_7);
            ShadowContext _S1769 = context_5;
            TreeSample _S1770 = sampleLightTree_0((&ray_4)->origin, _S1767, (&surface_11)->geometry_n, (&surface_11)->geometry_offset, _S1689, _S1768, &_S1769);
            bool _S1771 = any_0((_S1770.radiance) != _S1412);
            if(_S1771)
            {
                bool _S1772 = b_7 < last_b_1;
                if(_S1685)
                {
                    FKSurface _S1773 = surface_11;
                    TreeSample _S1774 = _S1770;
                    float3  _S1775 = hairLight_0(&_S1773, (&ray_4)->unit_direction, &_S1774, _S1772);
                    lit_0 = _S1775;
                }
                else
                {
                    if(_S1695)
                    {
                        TreeSample _S1776 = _S1770;
                        FKSurface _S1777 = surface_11;
                        float3  _S1778 = closuresLight_0((&ray_4)->unit_direction, &_S1776, &_S1777, wavelength_16, _S1681, _S1683, _S1692, _S1772);
                        lit_0 = _S1778;
                    }
                    else
                    {
                        float _S1779 = _S1692.x;
                        float _S1780 = _S1692.y;
                        TreeSample _S1781 = _S1770;
                        BSDFMaterial _S1782 = material_32;
                        Facets _S1783 = facets_7;
                        float3  _S1784 = lightBSDF_0((&ray_4)->unit_direction, &_S1781, (&surface_11)->smooth_n, (&surface_11)->geometry_n, &_S1782, _S1779, _S1780, _S1772, &_S1783, _S1683);
                        lit_0 = _S1784;
                    }
                }
            }
            else
            {
                lit_0 = _S1412;
            }
            light_4 = _S1770;
        }
        else
        {
            light_4 = _S1754;
            lit_0 = _S1412;
        }
        float3  throughput_7;
        bool _S1785;
        bool viewed_2;
        bool _S1786;
        bool refracted_9;
        bool _S1787;
        if(_S1739)
        {
            bool _S1788 = !_S1658;
            if(_S1788)
            {
                return _S1413;
            }
            uint _S1789 = extractBits_0(_S1414, 23U, 1U);
            bool _S1790 = _S1734 != (_S1789 == 1U);
            if(_S1790)
            {
                return _S1413;
            }
            float3  throughput_8 = throughput_6 * make_float3 (geometry_density_0);
            float density_15 = density_13 * geometry_density_0;
            if(_S1747)
            {
                _S1785 = _S1418 == 1U;
            }
            else
            {
                _S1785 = false;
            }
            if(_S1785)
            {
                float3  _S1791 = pathColor(throughput_8 * emission_1, spectral_weight_2, wavelength_16);
                return Shift_x24init_0(_S1791 / make_float3 (first_r_0->jac), density_15 / first_r_0->jac);
            }
            if(_S1747)
            {
                viewed_2 = _S1418 == 0U;
            }
            else
            {
                viewed_2 = false;
            }
            if(viewed_2)
            {
                bool _S1792 = !nee_3;
                if(_S1792)
                {
                    is_inside_6 = true;
                }
                else
                {
                    float _S1793 = rgb_to_greyscale(light_4.radiance);
                    is_inside_6 = !(_S1793 > 0.0f);
                }
                if(is_inside_6)
                {
                    return _S1413;
                }
                float3  _S1794 = pathColor(throughput_8 * lit_0, spectral_weight_2, wavelength_16);
                return Shift_x24init_0(_S1794 / make_float3 (first_r_0->jac), density_15 / first_r_0->jac);
            }
            if(_S1747)
            {
                _S1786 = _S1418 == 4U;
            }
            else
            {
                _S1786 = false;
            }
            if(_S1786)
            {
                bool _S1795 = !nee_3;
                if(_S1795)
                {
                    return _S1413;
                }
                if(_S1685)
                {
                    Facets _S1796 = drawFacets((&ray_4)->unit_direction, (&surface_11)->smooth_n, material_32, (&surface_11)->random_state);
                    facets_7 = _S1796;
                }
                if(_S1695)
                {
                    float _S1797 = _S1692.x;
                    float _S1798 = _S1692.y;
                    float _S1799 = environmentPdf_0(first_r_0->dir);
                    float3  _S1800 = closuresSky_0((&ray_4)->unit_direction, first_r_0->dir, (&surface_11)->smooth_n, (&surface_11)->geometry_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_16, _S1681, _S1683, _S1797, _S1798, is_inside_7, (&surface_11)->random_state, _S1799, b_7 < last_b_1, b_7 + 1U);
                    float3  _S1801 = pathColor(throughput_8 * (_S1800 * first_r_0->radiance), spectral_weight_2, wavelength_16);
                    return Shift_x24init_0(_S1801 / make_float3 (first_r_0->jac), density_15 / first_r_0->jac);
                }
                bool _S1802 = (fcptWorldReadsPath());
                if(_S1802)
                {
                    float3  _S1803 = first_r_0->dir;
                    float _S1804 = environmentPdf_0(first_r_0->dir);
                    bool _S1805 = b_7 < last_b_1;
                    FKSurface _S1806 = surface_11;
                    BSDFMaterial _S1807 = material_32;
                    Facets _S1808 = facets_7;
                    FixedArray<float3 , 6>  terms_6;
                    FixedArray<float, 6>  pdfs_8;
                    float3  _S1809 = skyLobes_0((&ray_4)->unit_direction, _S1803, &_S1806, &_S1807, _S1692, is_inside_7, &_S1808, _S1804, _S1683, _S1805, &terms_6, &pdfs_8);
                    uint _S1810 = b_7 + 1U;
                    FixedArray<float3 , 6>  _S1811 = terms_6;
                    FixedArray<float, 6>  _S1812 = pdfs_8;
                    float3  _S1813 = skyColor_0(_S1803, &_S1811, &_S1812, _S1810);
                    float3  _S1814 = pathColor(throughput_8 * (_S1813 * first_r_0->radiance), spectral_weight_2, wavelength_16);
                    return Shift_x24init_0(_S1814 / make_float3 (first_r_0->jac), density_15 / first_r_0->jac);
                }
                float _S1815 = environmentPdf_0(first_r_0->dir);
                bool _S1816 = b_7 < last_b_1;
                FKSurface _S1817 = surface_11;
                BSDFMaterial _S1818 = material_32;
                Facets _S1819 = facets_7;
                FixedArray<float3 , 6>  terms_7;
                FixedArray<float, 6>  pdfs_9;
                float3  _S1820 = skyLobes_0((&ray_4)->unit_direction, first_r_0->dir, &_S1817, &_S1818, _S1692, is_inside_7, &_S1819, _S1815, _S1683, _S1816, &terms_7, &pdfs_9);
                float3  _S1821 = pathColor(throughput_8 * _S1820 * first_r_0->radiance, spectral_weight_2, wavelength_16);
                return Shift_x24init_0(_S1821 / make_float3 (first_r_0->jac), density_15 / first_r_0->jac);
            }
            uint _S1822 = extractBits_0(_S1414, 21U, 1U);
            bool _S1823 = nee_3 != (_S1822 == 1U);
            if(_S1823)
            {
                return _S1413;
            }
            throughput_7 = throughput_8;
            density_14 = density_15;
        }
        else
        {
            if(replay_1)
            {
                _S1785 = _S1740;
            }
            else
            {
                _S1785 = false;
            }
            if(_S1785)
            {
                bool _S1824 = !scatter_2;
                if(_S1824)
                {
                    viewed_2 = true;
                }
                else
                {
                    bool _S1825 = _S1417 != 1U;
                    if(_S1825)
                    {
                        viewed_2 = _S1417 != 3U;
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
                bool _S1826 = _S1417 == 2U;
                if(_S1826)
                {
                    is_inside_6 = nee_3;
                }
                else
                {
                    is_inside_6 = false;
                }
                if(is_inside_6)
                {
                    is_inside_6 = !_S1658;
                }
                else
                {
                    is_inside_6 = false;
                }
                if(is_inside_6)
                {
                    is_inside_6 = _S1418 == 4U;
                }
                else
                {
                    is_inside_6 = false;
                }
                if(is_inside_6)
                {
                    if(_S1685)
                    {
                        return _S1413;
                    }
                    uint _S1827 = noiseAddress(first_r_0->seed, b_7);
                    bool _S1828 = b_7 < last_b_1;
                    FKRay _S1829 = ray_4;
                    FKSurface _S1830 = surface_11;
                    Facets _S1831 = facets_7;
                    ShadowContext _S1832 = context_5;
                    SkySample _S1833 = sampleSky_0(&_S1829, &_S1830, wavelength_16, _S1681, _S1683, _S1692, is_inside_7, _S1827, &_S1831, _S1828, &_S1832);
                    float3  _S1834 = pathColor(throughput_6 * _S1833.color, spectral_weight_2, wavelength_16);
                    return Shift_x24init_0(_S1834, 1.0f);
                }
                if(_S1826)
                {
                    is_inside_6 = nee_3;
                }
                else
                {
                    is_inside_6 = false;
                }
                if(is_inside_6)
                {
                    is_inside_6 = !_S1658;
                }
                else
                {
                    is_inside_6 = false;
                }
                if(is_inside_6)
                {
                    float _S1835 = rgb_to_greyscale(light_4.radiance);
                    bool _S1836 = !(_S1835 > 0.0f);
                    if(_S1836)
                    {
                        return _S1413;
                    }
                    float3  _S1837 = pathColor(throughput_6 * lit_0, spectral_weight_2, wavelength_16);
                    return Shift_x24init_0(_S1837, 1.0f);
                }
                if(_S1423)
                {
                    is_inside_6 = _S1418 == 2U;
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
                    float3  _S1838 = pathColor(throughput_6 * emission_1, spectral_weight_2, wavelength_16);
                    return Shift_x24init_0(_S1838, 1.0f);
                }
                if(_S1423)
                {
                    is_inside_6 = _S1418 == 1U;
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
                    is_inside_6 = !_S1658;
                }
                else
                {
                    is_inside_6 = false;
                }
                if(is_inside_6)
                {
                    float3  _S1839 = pathColor(throughput_6 * emission_1, spectral_weight_2, wavelength_16);
                    return Shift_x24init_0(_S1839, 1.0f);
                }
                return _S1413;
            }
            else
            {
                if(_S1711)
                {
                    _S1786 = scatter_2;
                }
                else
                {
                    _S1786 = false;
                }
                if(_S1786)
                {
                    bool _S1840 = b_7 > 0U;
                    if(_S1840)
                    {
                        Reservoir candidate_4 = chain_2;
                        if(_S1726)
                        {
                            float3  _S1841 = safeDivide(throughput_6 * emission_1, chain_throughput_2);
                            (&candidate_4)->radiance = _S1841;
                        }
                        else
                        {
                            if(_S1658)
                            {
                                candidate_4 = here_0;
                            }
                        }
                        float3  _S1842 = pathColor(throughput_6 * emission_1, spectral_weight_2, wavelength_16);
                        Reservoir _S1843 = withEnd(candidate_4, 1U, b_7, _S1842, counts_9);
                        offer(sel_2, _S1843, _S1842 * make_float3 (scale_3) / make_float3 (density_13));
                    }
                    else
                    {
                        float3  _S1844 = pathColor(throughput_6 * emission_1, spectral_weight_2, wavelength_16);
                        float3  _S1845 = clampContribution(_S1844, sel_2->clamps.x / scale_3);
                        float3  _S1846 = sel_2->glow + _S1845;
                        sel_2->glow = _S1846;
                    }
                    if(nee_3)
                    {
                        float3  _S1847 = pathColor(throughput_6 * lit_0, spectral_weight_2, wavelength_16);
                        Reservoir candidate_5 = chain_2;
                        if(_S1726)
                        {
                            float3  _S1848 = safeDivide(_S1847, chain_throughput_2);
                            (&candidate_5)->radiance = _S1848;
                            bool _S1849 = blurs(_S1460, min_pdf_4);
                            uint _S1850 = suffixBounces(counts_9, (&chain_2)->bounces, false, _S1849);
                            (&candidate_5)->bounces = _S1850;
                        }
                        else
                        {
                            if(_S1658)
                            {
                                candidate_5 = here_0;
                                uint _S1851 = insertBits_0((&candidate_5)->path, 1U, 21U, 1U);
                                (&candidate_5)->path = _S1851;
                                (&candidate_5)->dir = light_4.dir;
                                (&candidate_5)->radiance = light_4.radiance;
                            }
                            else
                            {
                                uint _S1852 = insertBits_0(strata_2, b_7 + 1U, 5U, 5U);
                                uint _S1853 = insertBits_0(_S1852, 2U, 10U, 2U);
                                (&candidate_5)->path = _S1853;
                            }
                        }
                        Reservoir _S1854 = withEnd(candidate_5, 0U, b_7, _S1847, counts_9);
                        offer(sel_2, _S1854, _S1847 * make_float3 (scale_3) / make_float3 (density_13));
                    }
                    if(nee_3)
                    {
                        refracted_9 = !_S1685;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        bool _S1855 = environmentMapped_0();
                        _S1787 = _S1855;
                    }
                    else
                    {
                        _S1787 = false;
                    }
                    if(_S1787)
                    {
                        uint _S1856 = noiseAddress(first_r_0->seed, b_7);
                        bool _S1857 = b_7 < last_b_1;
                        FKRay _S1858 = ray_4;
                        FKSurface _S1859 = surface_11;
                        Facets _S1860 = facets_7;
                        ShadowContext _S1861 = context_5;
                        SkySample _S1862 = sampleSky_0(&_S1858, &_S1859, wavelength_16, _S1681, _S1683, _S1692, is_inside_7, _S1856, &_S1860, _S1857, &_S1861);
                        float3  _S1863 = pathColor(throughput_6 * _S1862.color, spectral_weight_2, wavelength_16);
                        Reservoir candidate_6 = chain_2;
                        if(_S1726)
                        {
                            float3  _S1864 = safeDivide(_S1863, chain_throughput_2);
                            (&candidate_6)->radiance = _S1864;
                            bool _S1865 = blurs(_S1460, min_pdf_4);
                            uint _S1866 = suffixBounces(counts_9, (&chain_2)->bounces, false, _S1865);
                            (&candidate_6)->bounces = _S1866;
                        }
                        else
                        {
                            if(_S1658)
                            {
                                candidate_6 = here_0;
                                uint _S1867 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S1867;
                                (&candidate_6)->dir = _S1862.dir;
                                (&candidate_6)->radiance = _S1862.radiance;
                            }
                            else
                            {
                                uint _S1868 = insertBits_0(strata_2, b_7 + 1U, 5U, 5U);
                                uint _S1869 = insertBits_0(_S1868, 2U, 10U, 2U);
                                (&candidate_6)->path = _S1869;
                            }
                        }
                        Reservoir _S1870 = withEnd(candidate_6, 4U, b_7, _S1863, counts_9);
                        offer(sel_2, _S1870, _S1863 * make_float3 (scale_3) / make_float3 (density_13));
                    }
                }
            }
            throughput_7 = throughput_6;
            density_14 = density_13;
        }
        if(scatter_2)
        {
            if(_S1697)
            {
                _S1785 = true;
            }
            else
            {
                _S1785 = _S1701;
            }
        }
        else
        {
            _S1785 = false;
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
        bool _S1871;
        bool wrong_side_0;
        bool last_0;
        bool _S1872;
        bool _S1873;
        bool _S1874;
        bool straight_0;
        bool _S1875;
        bool _S1876;
        bool _S1877;
        bool _S1878;
        bool _S1879;
        bool _S1880;
        bool _S1881;
        bool _S1882;
        bool _S1883;
        bool _S1884;
        bool collides_1;
        bool _S1885;
        bool _S1886;
        bool _S1887;
        bool _S1888;
        bool diffused_2;
        bool _S1889;
        bool _S1890;
        bool passes_2;
        bool _S1891;
        bool _S1892;
        bool _S1893;
        bool _S1894;
        bool _S1895;
        bool diffused_3;
        uint counts_10;
        uint counts_11;
        if(_S1785)
        {
            if(replay_1)
            {
                viewed_2 = _S1740;
            }
            else
            {
                viewed_2 = false;
            }
            uint _S1896 = extractBits_0(_S1414, 15U, 3U);
            uint _S1897 = extractBits_0(_S1414, 18U, 3U);
            uint _S1898 = _slang_select(_S1739, _S1897,_S1896);
            float3  _S1899 = first_r_0->dir;
            bool refracted_10 = _S1898 == 1U;
            SampleBSDF _S1900 = SampleBSDF_x24init_0(_S1412, _S1412, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_6 = _S1900;
            if(_S1695)
            {
                _S1786 = !_S1685;
            }
            else
            {
                _S1786 = false;
            }
            Facets facets_8;
            BSDFMaterial material_33;
            if(_S1786)
            {
                ClosurePick_0 _S1901 = closuresPick_0((&ray_4)->unit_direction, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_16, _S1681, (&surface_11)->random_state);
                bool _S1902 = (_S1901.total_4) > 0.0f;
                if(_S1902)
                {
                    material_33 = _S1901.material_26;
                    facets_8 = _S1901.facets_4;
                }
                else
                {
                    material_33 = material_32;
                    facets_8 = facets_7;
                }
                sky_pdf_4 = _S1901.total_4;
            }
            else
            {
                material_33 = material_32;
                sky_pdf_4 = 1.0f;
                facets_8 = facets_7;
            }
            if(viewed_2)
            {
                uint _S1903 = extractBits_0(_S1414, 22U, 1U);
                bool _S1904 = is_inside_7 != (_S1903 == 1U);
                if(_S1904)
                {
                    return _S1413;
                }
                bool _S1905 = _S1417 == 1U;
                if(_S1905)
                {
                    float3  _S1906 = (fcptHitPosition((_S1425)));
                    throughput_9 = _S1906;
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
                    BSDFMaterial _S1907 = material_33;
                    bool _S1908 = isTranslucent_0(&_S1907);
                    if(_S1908)
                    {
                        refracted_9 = _S1898 == 0U;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        float3  _S1909 = (&surface_11)->smooth_n;
                        float3  _S1910 = throughput_9 - (&ray_4)->origin;
                        float3  _S1911 = _slang_select(_S1905, _S1910,_S1899);
                        _S1787 = (dot_0(_S1909, _S1911) * _S1659) < 0.0f;
                    }
                    else
                    {
                        _S1787 = false;
                    }
                    refracted_9 = _S1787;
                }
                if(_S1905)
                {
                    float3  _S1912 = (&ray_4)->origin;
                    float _S1913 = (&surface_11)->geometry_offset;
                    float3  _S1914 = (&surface_11)->smooth_n;
                    float3  _S1915 = - (&surface_11)->smooth_n;
                    bool _S1916 = is_inside_7 != refracted_9;
                    float3  _S1917 = _slang_select(_S1916, _S1915,_S1914);
                    float3  _S1918 = throughput_9 - (_S1912 + make_float3 (_S1913) * _S1917);
                    float3  _S1919 = ((((_S1918)) * make_float3(rnorm3df(((_S1918)).x, ((_S1918)).y, ((_S1918)).z))));
                    f_15 = _S1919;
                }
                else
                {
                    f_15 = _S1899;
                }
                bool _S1920 = !_S1685;
                if(_S1920)
                {
                    bool _S1921 = wrongSide_0(is_inside_7, refracted_9, f_15, (&surface_11)->geometry_n);
                    _S1787 = _S1921;
                }
                else
                {
                    _S1787 = false;
                }
                if(_S1787)
                {
                    return _S1413;
                }
                float3  _S1922 = throughput_9;
                throughput_9 = f_15;
                counts_10 = _S1898;
                wrong_side_0 = false;
                f_15 = _S1922;
            }
            else
            {
                bool _S1923 = !_S1739;
                if(_S1923)
                {
                    if(_S1695)
                    {
                        refracted_9 = !_S1685;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        _S1787 = !(sky_pdf_4 > 0.0f);
                    }
                    else
                    {
                        _S1787 = false;
                    }
                    if(_S1787)
                    {
                        if(replay_1)
                        {
                            return _S1413;
                        }
                        break;
                    }
                    SampleBSDF bsdf_sampled_0;
                    if(_S1685)
                    {
                        SampleBSDF _S1924 = (fcptSampleHair(((&surface_11)->hair), (material_33.albedo), (material_33.specular_tint), ((&ray_4)->unit_direction), ((&surface_11)->random_state)));
                        bsdf_sampled_0 = _S1924;
                    }
                    else
                    {
                        SampleBSDF _S1925 = sampleBSDF((&ray_4)->unit_direction, (&surface_11)->smooth_n, material_33, _S1692.x, _S1692.y, facets_8, (&surface_11)->random_state, _S1756);
                        bsdf_sampled_0 = _S1925;
                    }
                    if(_S1685)
                    {
                        _S1871 = !(((&bsdf_sampled_0)->pdf) > 0.0f);
                    }
                    else
                    {
                        _S1871 = false;
                    }
                    if(_S1871)
                    {
                        if(replay_1)
                        {
                            return _S1413;
                        }
                        break;
                    }
                    bool _S1926 = !_S1685;
                    if(_S1926)
                    {
                        bool _S1927 = wrongSide_0(is_inside_7, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n);
                        wrong_side_0 = _S1927;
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
                        _S1872 = (material_33.roughness) > 0.0f;
                    }
                    else
                    {
                        _S1872 = false;
                    }
                    if(_S1872)
                    {
                        float _S1928 = _S1692.x;
                        float _S1929 = _S1692.y;
                        Facets _S1930 = drawFacets((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_33, (&bsdf_sampled_0)->random_state);
                        SampleBSDF _S1931 = sampleBSDF((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_33, _S1928, _S1929, _S1930, (&bsdf_sampled_0)->random_state, _S1756);
                        (&bsdf_sampled_0)->unit_direction = _S1931.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S1931.refracted;
                        (&bsdf_sampled_0)->throughput = _S1931.throughput;
                        (&bsdf_sampled_0)->lobe = _S1931.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S1932 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n)) * (&surface_11)->geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S1932;
                        }
                    }
                    if(_S1695)
                    {
                        _S1873 = _S1926;
                    }
                    else
                    {
                        _S1873 = false;
                    }
                    if(_S1873)
                    {
                        float3  _S1933 = (&bsdf_sampled_0)->throughput * make_float3 (sky_pdf_4);
                        (&bsdf_sampled_0)->throughput = _S1933;
                    }
                    uint _S1934 = (&bsdf_sampled_0)->lobe;
                    float3  _S1935 = (&bsdf_sampled_0)->unit_direction;
                    bool _S1936 = (&bsdf_sampled_0)->refracted;
                    lobe_6 = bsdf_sampled_0;
                    float _S1937 = (&bsdf_sampled_0)->pdf;
                    float _S1938 = _slang_select(wrong_side_0, 0.0f,_S1937);
                    (&lobe_6)->pdf = _S1938;
                    throughput_9 = _S1935;
                    counts_10 = _S1934;
                    refracted_9 = _S1936;
                }
                else
                {
                    throughput_9 = _S1899;
                    counts_10 = _S1898;
                    wrong_side_0 = false;
                    refracted_9 = refracted_10;
                }
                f_15 = reconnection_1;
            }
            if(viewed_2)
            {
                _S1787 = true;
            }
            else
            {
                _S1787 = _S1739;
            }
            float3  chain_throughput_3;
            if(_S1787)
            {
                if(_S1685)
                {
                    SampleBSDF _S1939 = (fcptConnectHair(((&surface_11)->hair), (material_33.albedo), (material_33.specular_tint), ((&ray_4)->unit_direction), (throughput_9)));
                    lobe_6 = _S1939;
                }
                else
                {
                    bool _S1940 = !_S1695;
                    if(_S1940)
                    {
                        _S1871 = true;
                    }
                    else
                    {
                        _S1871 = sky_pdf_4 > 0.0f;
                    }
                    if(_S1871)
                    {
                        float3  _S1941 = (&ray_4)->unit_direction;
                        float3  _S1942 = negate_0(_S1941);
                        float _S1943 = sign_0(_S1659);
                        float3  _S1944 = (&surface_11)->smooth_n * make_float3 (_S1943);
                        float _S1945 = dot_0(_S1944, throughput_9);
                        float _S1946 = material_33.roughness;
                        float _S1947 = _S1946 * _S1946;
                        AnisotropicFrame _S1948 = anisotropicFrame(material_33, _S1944);
                        SheenProfile _S1949 = sheenProfile(_S1942, _S1944, material_33);
                        CoatFrame _S1950 = coatFrame(material_33, _S1944);
                        float3  _S1951 = coatSeries(_S1950, material_33);
                        float3  _S1952 = reflectedHalf(_S1941, throughput_9);
                        bool _S1953 = counts_10 == 1U;
                        if(_S1953)
                        {
                            float3  _S1954 = refractedHalf(_S1941, throughput_9, (&surface_11)->smooth_n, _S1692.x, _S1692.y);
                            throughput_10 = _S1954;
                        }
                        else
                        {
                            throughput_10 = _S1952;
                        }
                        Facets _S1955 = facets_8;
                        float3  _S1956 = facets_8.coat_h;
                        bool _S1957 = (dot_0(_S1956, _S1956)) > 0.0f;
                        float3  _S1958 = _slang_select(_S1957, _S1952,_S1412);
                        float _S1959 = _S1692.x;
                        float _S1960 = _S1692.y;
                        Weights _S1961 = lobeWeights(_S1941, _S1942, _S1944, facets_8.h, _S1955.coat_h, throughput_10, _S1958, _S1948, _S1949, _S1950, _S1951, material_33, _S1959, _S1960);
                        switch(counts_10)
                        {
                        case 0U:
                            {
                                float _S1962 = diffusePDF(_S1945, (F32_abs((_S1659))), material_33, _S1961);
                                float3  _S1963 = diffuseBSDF(throughput_9, _S1944, material_33, _S1961);
                                spread_4 = _S1962;
                                throughput_11 = _S1963;
                                break;
                            }
                        case 1U:
                            {
                                float _S1964 = dot_0(throughput_9, throughput_10);
                                float _S1965 = vndfPDF(_S1942, throughput_10, _S1944, (F32_abs((_S1659))), _S1947, _S1948, _S1961.v_dot_h);
                                float _S1966 = refractPDF(_S1964, _S1965, _S1961, _S1959, _S1960);
                                float _S1967 = maskingG1(throughput_9, _S1944, -1.0f, _S1947, _S1948);
                                float3  _S1968 = refractBSDF(_S1967, material_33, _S1961);
                                spread_4 = _S1966;
                                throughput_11 = _S1968;
                                break;
                            }
                        case 4U:
                            {
                                float _S1969 = sheenVelvetPDF(_S1945, (F32_abs((_S1659))), _S1961);
                                float3  _S1970 = sheenVelvetBSDF(throughput_9, _S1942, _S1952, _S1944, material_33, _S1961);
                                spread_4 = _S1969;
                                throughput_11 = _S1970;
                                break;
                            }
                        case 5U:
                            {
                                float _S1971 = coatPDF(_S1942, _S1958, _S1950, _S1961);
                                float3  _S1972 = coatBSDF(_S1961);
                                spread_4 = _S1971;
                                throughput_11 = _S1972;
                                break;
                            }
                        case 6U:
                            {
                                ToonProfile _S1973 = toonProfile(_S1942, _S1944, material_33);
                                float _S1974 = toonPDF(throughput_9, _S1944, _S1973, _S1961);
                                float3  _S1975 = toonBSDF(throughput_9, _S1944, _S1973, _S1961);
                                spread_4 = _S1974;
                                throughput_11 = _S1975;
                                break;
                            }
                        default:
                            {
                                float _S1976 = vndfPDF(_S1942, throughput_10, _S1944, (F32_abs((_S1659))), _S1947, _S1948, _S1961.v_dot_h);
                                float _S1977 = reflectPDF(_S1976, _S1961);
                                float _S1978 = maskingG1(throughput_9, _S1944, 1.0f, _S1947, _S1948);
                                float3  _S1979 = reflectBSDF(_S1978, _S1961);
                                spread_4 = _S1977;
                                throughput_11 = _S1979;
                                break;
                            }
                        }
                        bool _S1980 = spread_4 > 0.0f;
                        if(_S1980)
                        {
                            if(_S1695)
                            {
                                float3  lobe_throughput_0 = throughput_11 * make_float3 (sky_pdf_4);
                                chain_throughput_3 = lobe_throughput_0;
                            }
                            else
                            {
                                chain_throughput_3 = throughput_11;
                            }
                            SampleBSDF _S1981 = SampleBSDF_x24init_0(throughput_9, chain_throughput_3, (&surface_11)->random_state, _S1953, counts_10, spread_4);
                            lobe_6 = _S1981;
                        }
                    }
                }
            }
            bool _S1982 = counts_10 == 0U;
            if(_S1982)
            {
                _S1871 = true;
            }
            else
            {
                _S1871 = counts_10 == 4U;
            }
            if(_S1871)
            {
                last_0 = true;
            }
            else
            {
                last_0 = counts_10 == 6U;
            }
            BSDFMaterial _S1983 = material_33;
            BSDFMaterial _S1984 = material_33;
            bool _S1985 = counts_10 == 5U;
            float _S1986 = _slang_select(_S1985, _S1984.coat_roughness,_S1983.roughness);
            bool _S1987 = !_S1685;
            if(_S1987)
            {
                _S1872 = !last_0;
            }
            else
            {
                _S1872 = false;
            }
            if(_S1872)
            {
                bool _S1988 = _S1986 == 0.0f;
                if(_S1988)
                {
                    _S1873 = true;
                }
                else
                {
                    bool _S1989 = counts_10 == 1U;
                    if(_S1989)
                    {
                        _S1873 = (_S1692.x) == (_S1692.y);
                    }
                    else
                    {
                        _S1873 = false;
                    }
                }
            }
            else
            {
                _S1873 = false;
            }
            if(_S1987)
            {
                _S1874 = counts_10 == 1U;
            }
            else
            {
                _S1874 = false;
            }
            if(_S1874)
            {
                straight_0 = (material_33.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_1)
            {
                _S1875 = _S1987;
            }
            else
            {
                _S1875 = false;
            }
            if(_S1875)
            {
                _S1876 = counts_10 == 1U;
            }
            else
            {
                _S1876 = false;
            }
            if(_S1876)
            {
                _S1877 = (_S1692.x) == (_S1692.y);
            }
            else
            {
                _S1877 = false;
            }
            if(_S1699)
            {
                _S1878 = !straight_0;
            }
            else
            {
                _S1878 = false;
            }
            if(_S1878)
            {
                _S1879 = true;
            }
            else
            {
                if(_S1987)
                {
                    uint _S1990 = droppedLobes(_S1683, material_33);
                    _S1879 = ((_S1990 >> counts_10) & 1U) == 1U;
                }
                else
                {
                    _S1879 = false;
                }
            }
            if(_S1879)
            {
                if(replay_1)
                {
                    return _S1413;
                }
                break;
            }
            BSDFMaterial _S1991 = material_33;
            bool _S1992 = isTranslucent_0(&_S1991);
            if(_S1992)
            {
                _S1880 = _S1982;
            }
            else
            {
                _S1880 = false;
            }
            if(_S1880)
            {
                _S1881 = (dot_0(throughput_9, (&surface_11)->geometry_n)) < 0.0f;
            }
            else
            {
                _S1881 = false;
            }
            bool _S1993 = ((&lobe_6)->pdf) > 0.0f;
            if(_S1993)
            {
                if(last_0)
                {
                    _S1882 = true;
                }
                else
                {
                    _S1882 = ((&lobe_6)->pdf * (&prev_2)->cos / ((&hit_2)->distance * (&hit_2)->distance) * threshold_1) <= 1.0f;
                }
            }
            else
            {
                _S1882 = false;
            }
            bool _S1994 = ((&lobe_6)->pdf) > 0.0f;
            if(_S1994)
            {
                if(last_0)
                {
                    _S1883 = true;
                }
                else
                {
                    _S1883 = _S1986 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1883 = false;
            }
            bool _S1995 = _S1418 == 1U;
            if(_S1995)
            {
                _S1884 = true;
            }
            else
            {
                _S1884 = _S1418 == 2U;
            }
            bool _S1996 = environmentMapped_0();
            if(nee_3)
            {
                collides_1 = !_S1873;
            }
            else
            {
                collides_1 = false;
            }
            if(collides_1)
            {
                _S1885 = !wrong_side_0;
            }
            else
            {
                _S1885 = false;
            }
            if(_S1885)
            {
                _S1886 = ((&lobe_6)->pdf) > 0.0f;
            }
            else
            {
                _S1886 = false;
            }
            if(_S1886)
            {
                if(_S1739)
                {
                    _S1887 = _S1882;
                }
                else
                {
                    _S1887 = false;
                }
                if(_S1887)
                {
                    if(_S1884)
                    {
                        _S1888 = true;
                    }
                    else
                    {
                        if(_S1747)
                        {
                            _S1888 = _S1420;
                        }
                        else
                        {
                            _S1888 = false;
                        }
                        if(_S1888)
                        {
                            diffused_2 = _S1996;
                        }
                        else
                        {
                            diffused_2 = false;
                        }
                        _S1888 = diffused_2;
                    }
                }
                else
                {
                    _S1888 = false;
                }
                if(_S1888)
                {
                    diffused_2 = true;
                }
                else
                {
                    bool _S1997 = !_S1739;
                    if(_S1997)
                    {
                        diffused_2 = b_7 < last_b_1;
                    }
                    else
                    {
                        diffused_2 = false;
                    }
                    if(diffused_2)
                    {
                        bool _S1998 = !viewed_2;
                        if(_S1998)
                        {
                            _S1889 = true;
                        }
                        else
                        {
                            if(_S1883)
                            {
                                if(_S1884)
                                {
                                    _S1889 = true;
                                }
                                else
                                {
                                    bool _S1999 = _S1417 == 3U;
                                    if(_S1999)
                                    {
                                        _S1889 = _S1996;
                                    }
                                    else
                                    {
                                        _S1889 = false;
                                    }
                                }
                            }
                            else
                            {
                                _S1889 = false;
                            }
                        }
                    }
                    else
                    {
                        _S1889 = false;
                    }
                    diffused_2 = _S1889;
                }
                _S1887 = diffused_2;
            }
            else
            {
                _S1887 = false;
            }
            float _S2000 = (&lobe_6)->pdf;
            if(_S1695)
            {
                _S1888 = _S1987;
            }
            else
            {
                _S1888 = false;
            }
            if(_S1888)
            {
                if(_S1887)
                {
                    diffused_2 = true;
                }
                else
                {
                    diffused_2 = _S1460 < 4.294967296e+09f;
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
                    _S1889 = true;
                }
                else
                {
                    BSDFMaterial _S2001 = material_33;
                    bool _S2002 = isTranslucent_0(&_S2001);
                    if(_S2002)
                    {
                        _S1889 = _S1982;
                    }
                    else
                    {
                        _S1889 = false;
                    }
                    if(_S1889)
                    {
                        _S1890 = (dot_0((&surface_11)->smooth_n, throughput_9) * _S1659) < 0.0f;
                    }
                    else
                    {
                        _S1890 = false;
                    }
                    _S1889 = _S1890;
                }
                float _S2003 = closuresDensity_0((&ray_4)->unit_direction, throughput_9, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_16, _S1681, _S1692.x, _S1692.y, _S1889, (&surface_11)->random_state);
                spread_4 = _S2003;
            }
            else
            {
                spread_4 = _S2000;
            }
            if(nee_3)
            {
                _S1889 = !_S1873;
            }
            else
            {
                _S1889 = false;
            }
            if(_S1889)
            {
                _S1890 = !wrong_side_0;
            }
            else
            {
                _S1890 = false;
            }
            if(_S1890)
            {
                float3  _S2004 = (&surface_11)->smooth_n;
                float3  _S2005 = - (&surface_11)->smooth_n;
                float3  _S2006 = _slang_select(_S1881, _S2005,_S2004);
                float3  _S2007 = (&ray_4)->origin;
                float3  _S2008 = (&surface_11)->smooth_n;
                float3  _S2009 = _slang_select(_S1689, _S1412,_S2008);
                NEEVertex _S2010 = NEEVertex_x24init_0(false, spread_4, _S2007, _S2009, (&ray_4)->origin + make_float3 ((&surface_11)->geometry_offset) * _S2006);
                nee_vertex_2 = _S2010;
            }
            else
            {
                if(_S1685)
                {
                    passes_2 = true;
                }
                else
                {
                    passes_2 = counts_10 != 1U;
                }
                if(passes_2)
                {
                    _S1891 = true;
                }
                else
                {
                    _S1891 = (_S1692.x) != (_S1692.y);
                }
                if(_S1891)
                {
                    (&nee_vertex_2)->none = true;
                }
            }
            if(_S1739)
            {
                bool _S2011 = !_S1882;
                if(_S2011)
                {
                    return _S1413;
                }
                bool _S2012 = _S1418 != 1U;
                if(_S2012)
                {
                    passes_2 = _S1418 != 2U;
                }
                else
                {
                    passes_2 = false;
                }
                if(passes_2)
                {
                    if(_S1747)
                    {
                        is_inside_6 = _S1420;
                    }
                    else
                    {
                        is_inside_6 = false;
                    }
                    if(is_inside_6)
                    {
                        float _S2013 = _slang_select(nee_3, spread_4,0.0f);
                        float _S2014 = escapeWeight_0(_S2013, _S1899);
                        density_16 = _S2014;
                    }
                    else
                    {
                        density_16 = 1.0f;
                    }
                    bool _S2015 = _S1416 < _S1415;
                    if(_S2015)
                    {
                        bool _S2016 = suffixWithin(counts_9, first_r_0->bounces, limits_2);
                        is_inside_6 = !_S2016;
                    }
                    else
                    {
                        is_inside_6 = false;
                    }
                    if(is_inside_6)
                    {
                        return _S1413;
                    }
                    bool _S2017 = blurs(_S1460, (F32_min((min_pdf_4), (spread_4))));
                    if(_S2015)
                    {
                        if(_S2017)
                        {
                            is_inside_6 = true;
                        }
                        else
                        {
                            uint _S2018 = extractBits_0(first_r_0->bounces, 31U, 1U);
                            is_inside_6 = _S2018 == 1U;
                        }
                    }
                    else
                    {
                        is_inside_6 = false;
                    }
                    if(is_inside_6)
                    {
                        return _S1413;
                    }
                    return Shift_x24init_0(throughput_7 * ((&lobe_6)->throughput * make_float3 ((&lobe_6)->pdf)) * first_r_0->radiance * make_float3 (density_16) / make_float3 (first_r_0->jac), density_14 * (&lobe_6)->pdf / first_r_0->jac);
                }
                float3  _S2019 = throughput_7 * make_float3 ((&lobe_6)->pdf);
                float _S2020 = density_14 * (&lobe_6)->pdf;
                throughput_10 = _S2019;
                density_16 = _S2020;
            }
            else
            {
                throughput_10 = throughput_7;
                density_16 = density_14;
            }
            uint _S2021 = (fcptLayers((hit_2)));
            bool _S2022 = _S2021 > 1U;
            if(_S2022)
            {
                passes_2 = (counts_10 == 1U) != passed_1;
            }
            else
            {
                passes_2 = false;
            }
            if(viewed_2)
            {
                _S1891 = passes_2;
            }
            else
            {
                _S1891 = false;
            }
            if(_S1891)
            {
                return _S1413;
            }
            if(replay_1)
            {
                _S1892 = b_7 <= _S1424;
            }
            else
            {
                _S1892 = false;
            }
            if(_S1892)
            {
                _S1893 = _S1658;
            }
            else
            {
                _S1893 = false;
            }
            if(_S1893)
            {
                _S1894 = _S1882;
            }
            else
            {
                _S1894 = false;
            }
            if(_S1894)
            {
                _S1895 = true;
            }
            else
            {
                if(viewed_2)
                {
                    _S1895 = !_S1883;
                }
                else
                {
                    _S1895 = false;
                }
            }
            if(_S1895)
            {
                return _S1413;
            }
            if(viewed_2)
            {
                float3  _S2023 = throughput_10 * ((&lobe_6)->throughput * make_float3 ((&lobe_6)->pdf));
                float _S2024 = (&lobe_6)->pdf;
                throughput_11 = _S2023;
                density_17 = _S2024;
            }
            else
            {
                float3  _S2025 = throughput_10 * max_0((&lobe_6)->throughput, _S1412);
                throughput_11 = _S2025;
                density_17 = density_16;
            }
            bool _S2026;
            if(_S1711)
            {
                _S2026 = !_S1726;
            }
            else
            {
                _S2026 = false;
            }
            bool _S2027;
            if(_S2026)
            {
                _S2027 = _S1658;
            }
            else
            {
                _S2027 = false;
            }
            bool _S2028;
            if(_S2027)
            {
                _S2028 = _S1882;
            }
            else
            {
                _S2028 = false;
            }
            if(_S2028)
            {
                chain_2 = here_0;
                uint _S2029 = insertBits_0((&chain_2)->path, counts_10, 18U, 3U);
                uint _S2030 = _slang_select(nee_3, 1U,0U);
                uint _S2031 = insertBits_0(_S2029, _S2030, 21U, 1U);
                (&chain_2)->path = _S2031;
                float _S2032 = (&chain_2)->jac * (&lobe_6)->pdf;
                (&chain_2)->jac = _S2032;
                (&chain_2)->dir = throughput_9;
                uint _S2033 = counts_9 & 3749574623U;
                (&chain_2)->bounces = _S2033;
                chain_throughput_3 = throughput_11;
            }
            else
            {
                chain_throughput_3 = chain_throughput_2;
            }
            Vertex _S2034 = Vertex_x24init_0(_S1883, counts_10, (&lobe_6)->pdf, (F32_abs((dot_0((&surface_11)->geometry_n, throughput_9)))), is_inside_7);
            prev_2 = _S2034;
            bool _S2035 = !_S1873;
            bool _S2036;
            if(_S2035)
            {
                _S2036 = !straight_0;
            }
            else
            {
                _S2036 = false;
            }
            bool _S2037;
            if(_S2036)
            {
                _S2037 = !passes_2;
            }
            else
            {
                _S2037 = false;
            }
            if(_S2037)
            {
                float _S2038 = (F32_min((min_pdf_4), (spread_4)));
                min_pdf_5 = _S2038;
            }
            else
            {
                min_pdf_5 = min_pdf_4;
            }
            bool _S2039 = !straight_0;
            bool _S2040;
            if(_S2039)
            {
                _S2040 = !passes_2;
            }
            else
            {
                _S2040 = false;
            }
            if(_S2040)
            {
                uint _S2041 = bounceKind(counts_10, _S1881);
                uint _S2042 = taken(counts_9, _S2041);
                counts_11 = _S2042;
                diffused_3 = last_0;
            }
            else
            {
                counts_11 = counts_9;
                diffused_3 = diffused_1;
            }
            bool _S2043 = counts_10 == 1U;
            bool _S2044;
            if(_S2043)
            {
                _S2044 = (_S1692.x) == (_S1692.y);
            }
            else
            {
                _S2044 = false;
            }
            float sky_pdf_5 = _slang_select(_S2044, sky_pdf_3,spread_4);
            float _S2045 = _slang_select(_S1685, 0.0f,sky_pdf_5);
            float _S2046 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_6)->pdf))))), (3.14159274101257324f)));
            float _S2047 = _slang_select(_S2035, _S2046,0.0f);
            float _S2048 = spread_3 + _S2047;
            bool _S2049;
            if(refracted_9)
            {
                _S2049 = !_S1881;
            }
            else
            {
                _S2049 = false;
            }
            bool is_inside_8;
            if(_S2049)
            {
                bool _S2050 = !is_inside_7;
                is_inside_8 = _S2050;
            }
            else
            {
                is_inside_8 = is_inside_7;
            }
            FKSurface _S2051 = surface_11;
            bool _S2052 = boundsVolume_0(&_S2051);
            bool _S2053;
            if(_S2052)
            {
                _S2053 = !passes_2;
            }
            else
            {
                _S2053 = false;
            }
            if(_S2053)
            {
                FKSurface faced_2 = surface_11;
                float3  _S2054 = (&surface_11)->geometry_n;
                float3  _S2055 = - (&surface_11)->geometry_n;
                float3  _S2056 = _slang_select(turned_2, _S2055,_S2054);
                (&faced_2)->geometry_n = _S2056;
                FKMedium _S2057 = Medium_x24init_0(scatter_in_1, extinction_in_1, g_in_1);
                FKMedium _S2058 = (fcptOutsideMedium((hit_2)));
                FKSurface _S2059 = faced_2;
                FKMedium _S2060 = _S2057;
                FKMedium _S2061 = _S2058;
                MediumSides _S2062 = mediumSides_0(&_S2059, &_S2060, filling_3, (&ray_4)->unit_direction, &_S2061);
                bool _S2063 = ((dot_0(throughput_9, (&surface_11)->geometry_n)) > 0.0f) == ((dot_0((&surface_11)->geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S2064 = _slang_select(_S2063, _S2062.front.scatter,_S2062.behind.scatter);
                scatter_in_1 = _S2064;
                float3  _S2065 = scatter_in_1;
                float _S2066 = upsample(scatter_in_1, wavelength_16);
                float3  _S2067 = make_float3 (_S2066);
                float3  _S2068 = _slang_select(_S1734, _S2067,_S2065);
                scatter_in_1 = _S2068;
                float3  _S2069 = _slang_select(_S2063, _S2062.front.extinction,_S2062.behind.extinction);
                extinction_in_1 = _S2069;
                float3  _S2070 = extinction_in_1;
                float _S2071 = upsample(extinction_in_1, wavelength_16);
                float3  _S2072 = make_float3 (_S2071);
                float3  _S2073 = _slang_select(_S1734, _S2072,_S2070);
                extinction_in_1 = _S2073;
                float _S2074 = _slang_select(_S2063, _S2062.front.g,_S2062.behind.g);
                g_in_1 = _S2074;
                uint _S2075 = _S2062.fillings.x;
                uint _S2076 = _S2062.fillings.y;
                uint _S2077 = _slang_select(_S2063, _S2076,_S2075);
                bool _S2078 = (fcptVaryingUsed());
                uint _S2079 = _slang_select(_S2078, _S2077,4294967295U);
                filling_3 = _S2079;
            }
            (&ray_4)->unit_direction = throughput_9;
            bool _S2080 = !passes_2;
            if(_S2080)
            {
                float _S2081 = (&surface_11)->geometry_offset;
                float _S2082 = _slang_select(straight_0, 0.0f,_S2081);
                float3  _S2083 = (&surface_11)->smooth_n;
                float3  _S2084 = - (&surface_11)->smooth_n;
                bool _S2085 = is_inside_8 != _S1881;
                float3  _S2086 = _slang_select(_S2085, _S2084,_S2083);
                float3  _S2087 = (&ray_4)->origin + make_float3 (_S2082) * _S2086;
                (&ray_4)->origin = _S2087;
            }
            throughput_10 = throughput_11;
            chain_throughput_2 = chain_throughput_3;
            density_16 = density_17;
            viewed_2 = _S1877;
            sky_pdf_4 = _S2045;
            spread_4 = _S2048;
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
        bool _S2088 = !scatter_2;
        if(_S2088)
        {
            _S1786 = true;
        }
        else
        {
            _S1786 = straight_0;
        }
        if(_S1786)
        {
            refracted_9 = true;
        }
        else
        {
            refracted_9 = passes_2;
        }
        if(refracted_9)
        {
            _S1787 = last_b_1 < 30U;
        }
        else
        {
            _S1787 = false;
        }
        if(_S1787)
        {
            uint last_b_2 = last_b_1 + 1U;
            last_b_1 = last_b_2;
        }
        if(_S2088)
        {
            _S1871 = true;
        }
        else
        {
            _S1871 = straight_0;
        }
        if(_S1871)
        {
            uint _S2089 = counted(counts_11, 24U);
            counts_10 = _S2089;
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
        bool _S2090 = b_7 >= last_b_1;
        if(_S2090)
        {
            if(nee_3)
            {
                wrong_side_0 = true;
            }
            else
            {
                wrong_side_0 = _S2088;
            }
        }
        else
        {
            wrong_side_0 = false;
        }
        if(_S1699)
        {
            bool _S2091 = !_S1701;
            last_0 = _S2091;
        }
        else
        {
            last_0 = wrong_side_0;
        }
        if(replay_1)
        {
            _S1872 = last_0;
        }
        else
        {
            _S1872 = false;
        }
        if(_S1872)
        {
            return _S1413;
        }
        if(_S1711)
        {
            if(collides_0)
            {
                float3  _S2092 = pathColor(throughput_10 * emission_1, spectral_weight_2, wavelength_16);
                Reservoir candidate_7 = chain_2;
                uint _S2093 = extractBits_0((&chain_2)->path, 10U, 2U);
                bool _S2094 = _S2093 == 1U;
                if(_S2094)
                {
                    float3  _S2095 = safeDivide(_S2092, chain_throughput_2);
                    (&candidate_7)->radiance = _S2095;
                }
                Reservoir _S2096 = withEnd(candidate_7, 2U, b_7, _S2092, counts_10);
                offer(sel_2, _S2096, _S2092 * make_float3 (scale_3) / make_float3 (density_16));
            }
            if(collides_0)
            {
                _S1873 = true;
            }
            else
            {
                _S1873 = scatter_2;
            }
            if(_S1873)
            {
                float _S2097 = survivalProbability(abs_0(throughput_10), density_16);
                density_17 = _S2097;
            }
            else
            {
                density_17 = 1.0f;
            }
            if(last_0)
            {
                _S1874 = true;
            }
            else
            {
                bool _S2098 = density_17 < 1.0f;
                if(_S2098)
                {
                    uint _S2099 = noiseAddress(first_r_0->seed, b_7);
                    Random _S2100 = draw(_S2099, 8U);
                    _S1874 = density_17 < (_S2100.value);
                }
                else
                {
                    _S1874 = false;
                }
            }
            if(_S1874)
            {
                break;
            }
            float _S2101 = density_16 * density_17;
            density_17 = _S2101;
        }
        else
        {
            density_17 = density_16;
        }
        uint _S2102 = layer_2 ^ 1U;
        uint _S2103 = _slang_select(passes_2, _S2102,0U);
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
            uint _S2104 = b_9 + 1U;
            b_7 = _S2104;
            layer_2 = _S2103;
            passed_1 = passes_2;
            passes_1 = false;
            raster_1 = _S1615;
            continue;
        }
        if(straight_0)
        {
            _S1873 = true;
        }
        else
        {
            _S1873 = _S1685;
        }
        if(_S1873)
        {
            _S1874 = true;
        }
        else
        {
            _S1874 = collides_0;
        }
        bool _S2105 = !_S1874;
        if(_S2105)
        {
            hit_2 = _S1757;
        }
        FKRay _S2106 = ray_4;
        float _S2107 = distance_3(reconnection_1, (&ray_4)->origin) * 1.0010000467300415f;
        if(replay_1)
        {
            _S1875 = _S1740;
        }
        else
        {
            _S1875 = false;
        }
        if(_S1875)
        {
            _S1876 = _S1417 == 1U;
        }
        else
        {
            _S1876 = false;
        }
        float _S2108 = _slang_select(_S1876, _S2107,4.294967296e+09f);
        FKHit _S2109 = (fcptTraverseInstanceBVH((_S2106), (_S1625), (_S2108), (!_S1685), (hit_2), (viewed_2)));
        hit_2 = _S2109;
        if(replay_1)
        {
            _S1877 = _S1740;
        }
        else
        {
            _S1877 = false;
        }
        if(_S1877)
        {
            _S1878 = _S1417 == 1U;
        }
        else
        {
            _S1878 = false;
        }
        if(_S1878)
        {
            _S1879 = ((&hit_2)->instance_index) == (_S1425.instance_index);
        }
        else
        {
            _S1879 = false;
        }
        if(_S1879)
        {
            _S1880 = ((&hit_2)->triangle_index) == (_S1425.triangle_index);
        }
        else
        {
            _S1880 = false;
        }
        if(_S1880)
        {
            (&hit_2)->uv = _S1425.uv;
            float _S2110 = distance_3(reconnection_1, (&ray_4)->origin);
            (&hit_2)->distance = _S2110;
        }
        if(replay_1)
        {
            _S1881 = _S1740;
        }
        else
        {
            _S1881 = false;
        }
        if(_S1881)
        {
            _S1882 = _S1417 == 3U;
        }
        else
        {
            _S1882 = false;
        }
        if(_S1882)
        {
            _S1883 = ((&hit_2)->instance_index) != 4294967295U;
        }
        else
        {
            _S1883 = false;
        }
        if(_S1883)
        {
            return _S1413;
        }
        Reservoir _S2111 = chain_2;
        uint _S2112 = filling_3;
        for(;;)
        {
            bool _S2113 = (fcptVaryingUsed());
            if(_S2113)
            {
                _S1884 = _S2112 != 4294967295U;
            }
            else
            {
                _S1884 = false;
            }
            if(_S1884)
            {
                float _S2114 = (fcptMajorant((_S2112)));
                bool _S2115 = _S2114 > 0.0f;
                collides_1 = _S2115;
            }
            else
            {
                bool _S2116 = any_0(scatter_in_1 > make_float3 (0.0f));
                collides_1 = _S2116;
            }
            if(replay_1)
            {
                _S1885 = _S1740;
            }
            else
            {
                _S1885 = false;
            }
            if(_S1885)
            {
                _S1886 = _S1417 == 1U;
            }
            else
            {
                _S1886 = false;
            }
            if(_S1886)
            {
                _S1887 = collides_1;
            }
            else
            {
                _S1887 = false;
            }
            if(_S1887)
            {
                ended_0 = _S1413;
                diffused_2 = diffused_3;
                min_pdf_3 = min_pdf_5;
                counts_8 = counts_10;
                sky_pdf_2 = sky_pdf_4;
                spread_1 = spread_4;
                width_3 = width_5;
                density_12 = density_17;
                throughput_9 = throughput_10;
                b_9 = b_7;
                _S1888 = true;
                break;
            }
            bool _S2117 = (&prev_2)->rough;
            if(_S2117)
            {
                _S1888 = !collides_1;
            }
            else
            {
                _S1888 = false;
            }
            (&prev_2)->rough = _S1888;
            uint _S2118 = first_r_0->seed;
            uint _S2119 = b_7 + 320U;
            bool _S2120 = b_7 == 4294967295U;
            uint _S2121 = _slang_select(_S2120, 384U,_S2119);
            uint _S2122 = stream(_S2118, _S2121);
            uint tracking_1 = _S2122;
            weight_3 = _S1620;
            glowed_1 = _S1412;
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
                    _S1482 = int(2);
                    break;
                }
                float _S2123 = (&hit_2)->distance;
                if(_S1884)
                {
                    float3  _S2124 = (&ray_4)->origin;
                    float3  _S2125 = (&ray_4)->unit_direction;
                    float _S2126 = (&hit_2)->distance;
                    bool _S2127 = b_9 == 4294967295U;
                    uint _S2128 = _slang_select(_S2127, 0U,b_9);
                    uint _S2129 = (&prev_2)->lobe;
                    uint _S2130 = _slang_select(_S2127, 3U,_S2129);
                    float _S2131 = (fcptTrackMedium((_S2112), (_S2124), (_S2125), (_S2126), (&tracking_1), (&weight_3), (&glowed_1), (&scatter_in_1), (&extinction_in_1), (&g_in_1), (_S2128), (_S2130), (_S2127)));
                    spread_2 = _S2131;
                }
                else
                {
                    if(collides_1)
                    {
                        uint _S2132 = noiseAddress(_S2118, b_9);
                        Random _S2133 = draw(_S2132, 10U);
                        float _S2134 = 3.0f * _S2133.value;
                        uint _S2135 = (U32_min((uint(_S2134)), (2U)));
                        float _S2136 = - (F32_log((1.0f - (_S2134 - float(_S2135))))) / *_slang_vector_get_element_ptr(&scatter_in_1, _S2135);
                        spread_2 = _S2136;
                    }
                    else
                    {
                        spread_2 = _S2123;
                    }
                }
                bool _S2137 = !(spread_2 < ((&hit_2)->distance));
                if(_S2137)
                {
                    _S1482 = int(2);
                    break;
                }
                fcptScattered((scatter_in_1), (extinction_in_1));
                if(_S1884)
                {
                    _S1889 = _S1711;
                }
                else
                {
                    _S1889 = false;
                }
                if(_S1889)
                {
                    _S1890 = (b_9 + 1U) <= last_b_1;
                }
                else
                {
                    _S1890 = false;
                }
                if(_S1890)
                {
                    float3  _S2138 = pathColor(throughput_11 * glowed_1, spectral_weight_2, wavelength_16);
                    float3  _S2139 = _S2138 / make_float3 (density_12);
                    float3  _S2140 = sel_2->glow + _S2139;
                    sel_2->glow = _S2140;
                }
                else
                {
                }
                glowed_1 = _S1412;
                uint b_10 = b_9 + 1U;
                bool _S2141 = b_10 > last_b_1;
                if(_S2141)
                {
                    _S1891 = true;
                }
                else
                {
                    bool _S2142 = withinLimits(counts_8, limits_2);
                    _S1891 = !_S2142;
                }
                if(_S1891)
                {
                    _S1482 = int(1);
                    ended_0 = _S1413;
                    spread_2 = spread_1;
                    width_4 = width_3;
                    throughput_9 = throughput_11;
                    b_6 = b_10;
                    break;
                }
                float3  _S2143 = (&ray_4)->origin + make_float3 (spread_2) * (&ray_4)->unit_direction;
                (&ray_4)->origin = _S2143;
                bool _S2144 = !_S1884;
                if(_S2144)
                {
                    float3  _S2145 = flightWeight_0(scatter_in_1, extinction_in_1, spread_2, true);
                    float3  _S2146 = throughput_11 * _S2145;
                    throughput_9 = _S2146;
                }
                else
                {
                    if(_S1734)
                    {
                        float _S2147 = upsample(weight_3, wavelength_16);
                        float3  _S2148 = throughput_11 * make_float3 (_S2147);
                        throughput_9 = _S2148;
                    }
                    else
                    {
                        float3  _S2149 = throughput_11 * weight_3;
                        throughput_9 = _S2149;
                    }
                }
                uint _S2150 = stream(_S2118, b_10 + 320U);
                tracking_1 = _S2150;
                weight_3 = _S1620;
                float width_9 = width_3 + spread_1 * spread_2;
                float _S2151 = spread_1 + 3.14159274101257324f;
                if(_S1711)
                {
                    _S1892 = true;
                }
                else
                {
                    bool _S2152 = b_10 == _S1424;
                    if(_S2152)
                    {
                        _S1892 = _S2144;
                    }
                    else
                    {
                        _S1892 = false;
                    }
                }
                if(_S1892)
                {
                    float3  _S2153 = (&ray_4)->origin;
                    float3  _S2154 = (&ray_4)->unit_direction;
                    float3  _S2155 = (&ray_4)->unit_direction;
                    uint _S2156 = noiseAddress(_S2118, b_10);
                    float3  _S2157 = extinction_in_1;
                    float3  _S2158 = extinction_in_1;
                    uint2  _S2159 = make_uint2 (_S2112);
                    float3  _S2160 = (&ray_4)->unit_direction;
                    uint _S2161 = arrivalLobe_0(b_10, (&prev_2)->lobe);
                    FKHit _S2162 = _S1757;
                    ShadowContext _S2163 = ShadowContext_x24init_0(_S2157, _S2158, _S2159, _S2160, b_10, _S2161, false, spread_2, width_9, &_S2162, false);
                    ShadowContext _S2164 = _S2163;
                    TreeSample _S2165 = sampleLightTree_0(_S2153, _S2154, _S2155, 0.0f, true, _S2156, &_S2164);
                    float _S2166 = phaseHG_0(g_in_1, dot_0((&ray_4)->unit_direction, _S2165.dir));
                    bool _S2167 = b_10 < last_b_1;
                    if(_S2167)
                    {
                        _S1893 = (_S2165.density) > 0.0f;
                    }
                    else
                    {
                        _S1893 = false;
                    }
                    float _S2168 = _slang_select(_S1893, _S2166,0.0f);
                    float3  _S2169 = throughput_9 * _S2165.radiance;
                    float _S2170 = powerHeuristic(_S2165.density, _S2168);
                    float3  _S2171 = pathColor(_S2169 * make_float3 (_S2166 * _S2170), spectral_weight_2, wavelength_16);
                    f_15 = _S2171;
                }
                else
                {
                    f_15 = _S1412;
                }
                if(replay_1)
                {
                    _S1893 = b_10 == _S1424;
                }
                else
                {
                    _S1893 = false;
                }
                if(_S1893)
                {
                    bool _S2172 = _S1417 == 2U;
                    if(_S2172)
                    {
                        float _S2173 = resamplingTarget(f_15);
                        _S1894 = _S2173 > 0.0f;
                    }
                    else
                    {
                        _S1894 = false;
                    }
                    if(_S1894)
                    {
                        Shift _S2174 = Shift_x24init_0(f_15, 1.0f);
                        _S1482 = int(1);
                        ended_0 = _S2174;
                        spread_2 = _S2151;
                        width_4 = width_9;
                        b_6 = b_10;
                        break;
                    }
                    _S1482 = int(1);
                    ended_0 = _S1413;
                    spread_2 = _S2151;
                    width_4 = width_9;
                    b_6 = b_10;
                    break;
                }
                if(replay_1)
                {
                    _S1894 = b_10 >= last_b_1;
                }
                else
                {
                    _S1894 = false;
                }
                if(_S1894)
                {
                    _S1482 = int(1);
                    ended_0 = _S1413;
                    spread_2 = _S2151;
                    width_4 = width_9;
                    b_6 = b_10;
                    break;
                }
                if(_S1711)
                {
                    Reservoir candidate_8 = _S2111;
                    uint _S2175 = extractBits_0(_S2111.path, 24U, 8U);
                    uint _S2176 = insertBits_0(0U, _S2175, 24U, 8U);
                    uint _S2177 = extractBits_0(_S2111.path, 10U, 2U);
                    bool _S2178 = _S2177 == 1U;
                    if(_S2178)
                    {
                        float3  _S2179 = safeDivide(f_15, chain_throughput_2);
                        (&candidate_8)->radiance = _S2179;
                        bool _S2180 = blurs(_S1460, min_pdf_3);
                        uint _S2181 = suffixBounces(counts_8, _S2111.bounces, false, _S2180);
                        (&candidate_8)->bounces = _S2181;
                    }
                    else
                    {
                        uint _S2182 = insertBits_0(_S2176, b_10 + 1U, 5U, 5U);
                        uint _S2183 = insertBits_0(_S2182, 2U, 10U, 2U);
                        (&candidate_8)->path = _S2183;
                    }
                    Reservoir _S2184 = withEnd(candidate_8, 0U, b_10, f_15, counts_8);
                    offer(sel_2, _S2184, f_15 * make_float3 (scale_3) / make_float3 (density_12));
                    float _S2185 = survivalProbability(abs_0(throughput_9), density_12);
                    bool _S2186 = b_10 >= last_b_1;
                    if(_S2186)
                    {
                        _S1895 = true;
                    }
                    else
                    {
                        bool _S2187 = _S2185 < 1.0f;
                        if(_S2187)
                        {
                            uint _S2188 = noiseAddress(_S2118, b_10);
                            Random _S2189 = draw(_S2188, 8U);
                            _S1895 = _S2185 < (_S2189.value);
                        }
                        else
                        {
                            _S1895 = false;
                        }
                    }
                    if(_S1895)
                    {
                        _S1482 = int(1);
                        ended_0 = _S1413;
                        spread_2 = _S2151;
                        width_4 = width_9;
                        b_6 = b_10;
                        break;
                    }
                    float _S2190 = density_12 * _S2185;
                    density_12 = _S2190;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S2191 = noiseAddress(_S2118, b_10);
                float3  _S2192 = samplePhase_0(g_in_1, (&ray_4)->unit_direction, _S2191, &phase_pdf_1);
                (&ray_4)->unit_direction = _S2192;
                uint _S2193 = taken(counts_8, 18U);
                float _S2194 = (F32_min((min_pdf_3), (phase_pdf_1)));
                NEEVertex _S2195 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_4)->origin, _S1412, (&ray_4)->origin);
                nee_vertex_2 = _S2195;
                Vertex _S2196 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_6);
                prev_2 = _S2196;
                float _S2197 = (&prev_2)->pdf;
                FKRay _S2198 = ray_4;
                FKHit _S2199 = (fcptTraverseInstanceBVH((_S2198), (true), (4.294967296e+09f), (false), (_S1757), (false)));
                hit_2 = _S2199;
                b_9 = b_10;
                throughput_11 = throughput_9;
                counts_8 = _S2193;
                spread_1 = _S2151;
                width_3 = width_9;
                min_pdf_3 = _S2194;
                diffused_2 = false;
                sky_pdf_2 = _S2197;
            }
            if(_S1482 != int(2))
            {
                spread_1 = spread_2;
                width_3 = width_4;
                b_9 = b_6;
                _S1888 = true;
                break;
            }
            ended_0 = _S1413;
            throughput_9 = throughput_11;
            _S1888 = false;
            break;
        }
        if(_S1888)
        {
            return ended_0;
        }
        if(viewed_2)
        {
            _S1889 = b_9 == b_7;
        }
        else
        {
            _S1889 = false;
        }
        bool _S2200 = ((&hit_2)->instance_index) == 4294967295U;
        if(_S2200)
        {
            bool _S2201 = b_9 > last_b_1;
            if(_S2201)
            {
                is_inside_6 = !straight_0;
            }
            else
            {
                is_inside_6 = false;
            }
            if(is_inside_6)
            {
                return _S1413;
            }
            bool _S2202 = blurs(_S1460, min_pdf_3);
            Reservoir _S2203 = chain_2;
            FKRay _S2204 = ray_4;
            Vertex _S2205 = prev_2;
            NEEVertex _S2206 = nee_vertex_2;
            Shift _S2207 = escape_0(first_r_0, replay_1, _S1424, _S1417, _S1415, _S1418, scale_3, strata_2, &_S2203, chain_throughput_2, b_9, &_S2204, throughput_9, density_12, &_S2205, &_S2206, sky_pdf_2, spectral_weight_2, wavelength_16, counts_8, _S2202, sel_2);
            return _S2207;
        }
        FKHit _S2208 = hit_2;
        uint _S2209 = filling_3;
        float3  _S2210 = scatter_in_1;
        float3  _S2211 = extinction_in_1;
        float3  _S2212 = weight_3;
        float3  _S2213 = glowed_1;
        bool _S2214 = b_9 >= last_b_1;
        float3  _S2215 = _slang_select(_S2214, _S1412,_S2213);
        float3  _S2216 = (&ray_4)->origin + make_float3 (_S2208.distance) * (&ray_4)->unit_direction;
        (&ray_4)->origin = _S2216;
        bool _S2217 = (fcptVaryingUsed());
        if(_S2217)
        {
            _S1890 = _S2209 != 4294967295U;
        }
        else
        {
            _S1890 = false;
        }
        if(_S1890)
        {
            if(_S1711)
            {
                float3  _S2218 = pathColor(throughput_9 * _S2215, spectral_weight_2, wavelength_16);
                float3  _S2219 = _S2218 / make_float3 (density_12);
                float3  _S2220 = sel_2->glow + _S2219;
                sel_2->glow = _S2220;
            }
            else
            {
            }
            float3  _S2221 = throughput_9 * _S2212;
            throughput_11 = _S2221;
        }
        else
        {
            bool _S2222 = any_0(_S2211 > _S1412);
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
        float width_10 = width_3 + spread_1 * _S2208.distance;
        viewed_1 = _S1889;
        spread_3 = spread_1;
        width_5 = width_10;
        throughput_5 = throughput_11;
        density_13 = density_12;
        sky_pdf_3 = sky_pdf_2;
        counts_9 = counts_8;
        min_pdf_4 = min_pdf_3;
        diffused_1 = diffused_2;
        uint _S2104 = b_9 + 1U;
        b_7 = _S2104;
        layer_2 = _S2103;
        passed_1 = passes_2;
        passes_1 = false;
        raster_1 = _S1615;
    }
    return _S1413;
}

static __device__ bool seedDomain_0(int2  p_11, uint seed_2, Domain * dom_0)
{
    bool _S2225 = (fcptStoredDomainInitial((p_11), (seed_2), (dom_0)));
    return _S2225;
}

static __device__ Domain Domain_x24init_0(float3  x0_0, float3  x1_0, FKHit * hit_3, float width_11, float spread_5, float2  raster_2)
{
    Domain _S2226;
    (&_S2226)->x0 = x0_0;
    (&_S2226)->x1 = x1_0;
    (&_S2226)->hit = *hit_3;
    (&_S2226)->width = width_11;
    (&_S2226)->spread = spread_5;
    (&_S2226)->raster = raster_2;
    return _S2226;
}

static __device__ WaveState_0 noWave_0()
{
    WaveState_0 w_20;
    (&w_20)->stop_1 = 4294967295U;
    (&w_20)->resume_0 = false;
    (&w_20)->suspended_0 = false;
    return w_20;
}

__device__ uint noiseOrigin(uint2  p_12, uint k_16)
{
    uint _S2227 = ((p_12.x) >> 11U) | (((p_12.y) >> 11U) << 4U);
    uint _S2228 = 8192U + (k_16 >> 10U) + (_S2227 << 20U);
    uint _S2229 = (fkBlueNoiseSize());
    uint2  _S2230 = noiseOffset(_S2228, _S2229);
    uint2  _S2231 = (p_12 + _S2230) & make_uint2 (2047U);
    return ((_S2231.x) | ((_S2231.y) << 11U)) | ((k_16 & 1023U) << 22U);
}

__device__ uint wavelengthStratum(uint pixel_0, uint n_16)
{
    uint _S2232 = stream(pixel_0, 512U);
    return (_S2232 + n_16 * 2654435769U) >> 25U;
}

__device__ Reservoir finalize(Selection sel_3, float c_2)
{
    Reservoir r_3 = sel_3.r;
    float _S2233 = resamplingTarget((&r_3)->f);
    float _S2234 = sel_3.w_sum / _S2233;
    bool _S2235 = _S2233 > 0.0f;
    float _S2236 = _slang_select(_S2235, _S2234,0.0f);
    (&r_3)->w = _S2236;
    (&r_3)->c = c_2;
    return r_3;
}

static __device__ void wave_1(uint path_0, bool resume_1, uint stop_2)
{
    uint2  _S2237 = (fcptRenderSize());
    uint _S2238 = _S2237.x;
    uint _S2239 = path_0 % _S2238;
    int _S2240 = int(_S2239);
    uint _S2241 = path_0 / _S2238;
    int2  _S2242 = make_int2 (_S2240, int(_S2241));
    uint _S2243 = (fcptSamples());
    float _S2244 = 1.0f / float(_S2243);
    Selection _S2245 = (Selection{});
    Selection sel_4 = _S2245;
    bool _S2246 = (fcptRestirUsed());
    bool _S2247 = !_S2246;
    (&sel_4)->sums = _S2247;
    float _S2248 = (fcptClampDirect());
    float _S2249 = (fcptClampIndirect());
    float2  _S2250 = make_float2 (_S2248, _S2249);
    uint _S2251 = (fcptSamples());
    float2  _S2252 = _S2250 / make_float2 (float(_S2251));
    (&sel_4)->clamps = _S2252;
    Reservoir _S2253 = (Reservoir{});
    Reservoir r_4 = _S2253;
    float3  _S2254 = make_float3 (0.0f);
    float2  _S2255 = make_float2 (0.0f);
    FKHit _S2256 = Hit_x24init_0(_S2255, 0U, 0U, 0U, 0.0f);
    Domain _S2257 = Domain_x24init_0(_S2254, _S2254, &_S2256, 0.0f, 0.0f, _S2255);
    Domain dom_1 = _S2257;
    WaveState_0 _S2258 = noWave_0();
    WaveState_0 wave_2 = _S2258;
    if(resume_1)
    {
        fcptWaveLoad((path_0), (&wave_2));
        (&sel_4)->color = (&wave_2)->color_5;
        (&sel_4)->glow = (&wave_2)->glow_0;
        (&r_4)->seed = (&wave_2)->seed_1;
        (&r_4)->path = (&wave_2)->rpath_0;
        bool _S2259 = !(&sel_4)->sums;
        if(_S2259)
        {
            (&sel_4)->r = (&wave_2)->sel_r_0;
            (&sel_4)->w_sum = (&wave_2)->sel_w_sum_0;
            (&sel_4)->random_state = (&wave_2)->sel_random_state_0;
        }
    }
    else
    {
        bool _S2260 = (fcptCurrentDomain((_S2242), (&dom_1)));
        bool _S2261 = !_S2260;
        if(_S2261)
        {
            bool _S2262 = !(&sel_4)->sums;
            if(_S2262)
            {
                Reservoir _S2263 = (Reservoir{});
                fcptStoreReservoirInitial((_S2242), (_S2263), ((&dom_1)->hit));
            }
            fcptWaveSave((path_0), (wave_2), (4294967295U));
            return;
        }
        uint _S2264 = (fcptFrame());
        uint _S2265 = hash(_S2264);
        uint _S2266 = stream(_S2265, path_0);
        uint _S2267 = stream(_S2266, 193U);
        (&sel_4)->random_state = _S2267;
        uint _S2268 = stream(_S2266, 0U);
        (&(&sel_4)->r)->seed = _S2268;
        (&wave_2)->dom_hit_0 = (&dom_1)->hit;
        uint _S2269 = (fcptFrame());
        uint _S2270 = (fcptSamples());
        uint _S2271 = _S2269 * _S2270;
        uint2  _S2272 = make_uint2 ((uint)_S2242.x, (uint)_S2242.y);
        uint _S2273 = noiseOrigin(_S2272, _S2271);
        (&r_4)->seed = _S2273;
        uint _S2274 = insertBits_0(0U, 1U, 24U, 1U);
        uint _S2275 = wavelengthStratum(path_0, _S2271);
        uint _S2276 = insertBits_0(_S2274, _S2275, 25U, 7U);
        (&r_4)->path = _S2276;
        bool _S2277 = seedDomain_0(_S2242, (&r_4)->seed, &dom_1);
        bool _S2278 = !_S2277;
        if(_S2278)
        {
            float3  _S2279 = (fcptMissed((_S2242), (dom_1), (_S2244)));
            fcptAddColor((_S2242), (make_float4 (_S2279.x, _S2279.y, _S2279.z, 1.0f)));
            bool _S2280 = !(&sel_4)->sums;
            if(_S2280)
            {
                Reservoir _S2281 = finalize(sel_4, 1.0f);
                fcptStoreReservoirInitial((_S2242), (_S2281), ((&wave_2)->dom_hit_0));
            }
            fcptWaveSave((path_0), (wave_2), (4294967295U));
            return;
        }
        (&wave_2)->path_hit_0 = (&dom_1)->hit;
    }
    uint _S2282 = _slang_select(resume_1, (U32_max((stop_2), ((&wave_2)->b_4 + 1U))),stop_2);
    (&wave_2)->stop_1 = _S2282;
    (&wave_2)->resume_0 = resume_1;
    (&wave_2)->suspended_0 = false;
    Domain _S2283 = dom_1;
    Reservoir _S2284 = r_4;
    Shift _S2285 = walkPaths_0(&_S2283, &_S2284, false, _S2244, &sel_4, &wave_2);
    bool _S2286 = (&wave_2)->suspended_0;
    if(_S2286)
    {
        (&wave_2)->color_5 = (&sel_4)->color;
        (&wave_2)->glow_0 = (&sel_4)->glow;
        (&wave_2)->seed_1 = (&r_4)->seed;
        (&wave_2)->rpath_0 = (&r_4)->path;
        bool _S2287 = !(&sel_4)->sums;
        if(_S2287)
        {
            (&wave_2)->sel_r_0 = (&sel_4)->r;
            (&wave_2)->sel_w_sum_0 = (&sel_4)->w_sum;
            (&wave_2)->sel_random_state_0 = (&sel_4)->random_state;
        }
        uint _S2288 = (fcptWaveKey(((&wave_2)->hit_1)));
        fcptWaveSave((path_0), (wave_2), (_S2288));
        return;
    }
    uint _S2289 = (fcptSamples());
    float3  _S2290 = (&sel_4)->glow / make_float3 (float(_S2289));
    float3  _S2291 = _S2290 + (&sel_4)->color;
    bool _S2292 = (&sel_4)->sums;
    float3  _S2293 = _slang_select(_S2292, _S2291,_S2290);
    fcptAddColor((_S2242), (make_float4 (_S2293.x, _S2293.y, _S2293.z, 1.0f)));
    bool _S2294 = !(&sel_4)->sums;
    if(_S2294)
    {
        FKHit _S2295 = (&wave_2)->dom_hit_0;
        bool _S2296 = ((&(&sel_4)->r)->seed) == ((&r_4)->seed);
        FKHit hit_4;
        if(_S2296)
        {
            FKHit _S2297 = (&wave_2)->path_hit_0;
            hit_4 = _S2297;
        }
        else
        {
            hit_4 = _S2295;
        }
        Reservoir _S2298 = finalize(sel_4, 1.0f);
        fcptStoreReservoirInitial((_S2242), (_S2298), (hit_4));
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
    Random _S2299 = pcg(state_4);
    Random _S2300 = pcg(_S2299.state);
    float _S2301 = 6.28318548202514648f * _S2299.value;
    float _S2302 = (F32_sqrt((-2.0f * clamp_0((F32_log((_S2300.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S2300.state, _S2302 * (F32_cos((_S2301))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_5, float3  value_2)
{
    RandomSphere _S2303;
    (&_S2303)->state = state_5;
    (&_S2303)->value = value_2;
    return _S2303;
}

__device__ RandomSphere random_sphere(uint state_6)
{
    Random _S2304 = normal_distribution(state_6);
    Random _S2305 = normal_distribution(_S2304.state);
    Random _S2306 = normal_distribution(_S2305.state);
    float3  _S2307 = make_float3 (_S2304.value, _S2305.value, _S2306.value);
    float3  _S2308 = ((((_S2307)) * make_float3(rnorm3df(((_S2307)).x, ((_S2307)).y, ((_S2307)).z))));
    return RandomSphere_x24init_0(_S2306.state, _S2308);
}

__device__ float3  worldToTangent(float3  v_13, float3  n_17)
{
    float3  a_8 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S2309 = (F32_abs((dot_0(n_17, a_8)))) > 0.9999847412109375f;
    float3  a_9;
    if(_S2309)
    {
        float3  _S2310 = make_float3 (1.0f, 0.0f, 0.0f);
        a_9 = _S2310;
    }
    else
    {
        a_9 = a_8;
    }
    float3  _S2311 = cross_0(n_17, a_9);
    float3  _S2312 = ((((_S2311)) * make_float3(rnorm3df(((_S2311)).x, ((_S2311)).y, ((_S2311)).z))));
    float3  _S2313 = cross_0(n_17, _S2312);
    return make_float3 (dot_0(v_13, _S2312), dot_0(v_13, n_17), dot_0(v_13, _S2313));
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_18)
{
    float3  t_8;
    float3  _S2314 = p1_0 - p0_0;
    float3  _S2315 = p2_0 - p0_0;
    float2  _S2316 = uv1_0 - uv0_0;
    float2  _S2317 = uv2_0 - uv0_0;
    float _S2318 = _S2316.x;
    float _S2319 = _S2317.y;
    float _S2320 = _S2316.y;
    float _S2321 = _S2317.x;
    float _S2322 = _S2318 * _S2319 - _S2320 * _S2321;
    float _S2323 = 1.0f / _S2322;
    float3  t_9 = (_S2314 * make_float3 (_S2319) - _S2315 * make_float3 (_S2320)) * make_float3 (_S2323);
    float3  _S2324 = (_S2315 * make_float3 (_S2318) - _S2314 * make_float3 (_S2321)) * make_float3 (_S2323);
    for(;;)
    {
        float3  _S2325 = t_9 - n_18 * make_float3 (dot_0(n_18, t_9));
        bool _S2326 = (dot_0(_S2325, _S2325)) > 0.0f;
        if(_S2326)
        {
            float3  _S2327 = ((((_S2325)) * make_float3(rnorm3df(((_S2325)).x, ((_S2325)).y, ((_S2325)).z))));
            t_8 = _S2327;
            break;
        }
        float3  _S2328 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_18);
        float3  _S2329 = ((((_S2328)) * make_float3(rnorm3df(((_S2328)).x, ((_S2328)).y, ((_S2328)).z))));
        t_8 = _S2329;
        break;
    }
    bool _S2330 = (dot_0(cross_0(n_18, t_8), _S2324)) > 0.0f;
    if(_S2330)
    {
        float3  _S2331 = negate_0(t_8);
        t_8 = _S2331;
    }
    float3  _S2332 = cross_0(n_18, t_8);
    return makeMatrix<float, 3, 3> (t_8, _S2332, n_18);
}

__device__ float3  tangentToWorldNormalMap(float3  v_14, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_14, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_5, float3  uvw_0, float3  position_0)
{
    float3  _S2333 = t1_0 - t0_0;
    float3  _S2334 = t2_2 - t0_0;
    float3  _S2335 = t2_2 - t1_0;
    float _S2336 = (F32_min((length_0(_S2333)), ((F32_min((length_0(_S2334)), (length_0(_S2335)))))));
    float3  _S2337 = make_float3 (distance_3(position_0, t0_0), distance_3(position_0, t1_0), distance_3(position_0, t2_2));
    float3  _S2338 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S2339 = dot_0(geometry_n_5, _S2338);
    float3  _S2340 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S2341 = dot_0(geometry_n_5, _S2340);
    float3  _S2342 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S2343 = acos_0(min_1(abs_0(make_float3 (_S2339, _S2341, dot_0(geometry_n_5, _S2342))), make_float3 (1.0f)));
    float3  _S2344 = clamp_1(tan_0(_S2343), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_0(dot_0(_S2337 * _S2344, uvw_0), 0.0f, _S2336 * 0.125f);
}

__device__ bool passesLight(float transmission_2, float3  translucent_1)
{
    bool _S2345 = transmission_2 > 0.0f;
    bool _S2346;
    if(_S2345)
    {
        _S2346 = true;
    }
    else
    {
        float _S2347 = rgb_to_greyscale(translucent_1);
        _S2346 = _S2347 > 0.0f;
    }
    return _S2346;
}

__device__ Weights normalWeights(float3  in_dir_17, float3  n_19, BSDFMaterial material_34, float eta_i_14, float eta_o_13)
{
    float3  _S2348 = negate_0(in_dir_17);
    float _S2349 = sign_0(dot_0(n_19, _S2348));
    float3  _S2350 = n_19 * make_float3 (_S2349);
    CoatFrame _S2351 = coatFrame(material_34, _S2350);
    float3  _S2352 = make_float3 (0.0f);
    bool _S2353 = (material_34.coat) > 0.0f;
    float3  _S2354 = _slang_select(_S2353, _S2351.normal,_S2352);
    AnisotropicFrame _S2355 = anisotropicFrame(material_34, _S2350);
    SheenProfile _S2356 = sheenProfile(_S2348, _S2350, material_34);
    float3  _S2357 = coatSeries(_S2351, material_34);
    Weights _S2358 = lobeWeights(in_dir_17, _S2348, _S2350, _S2350, _S2354, _S2350, _S2354, _S2355, _S2356, _S2351, _S2357, material_34, eta_i_14, eta_o_13);
    return _S2358;
}

__device__ float stratifiedWavelengthU(uint pixel_1, uint n_20, float u_6)
{
    uint _S2359 = wavelengthStratum(pixel_1, n_20);
    return (float(_S2359) + u_6) / 128.0f;
}

__device__ float3  straightThrough(BSDFMaterial material_35)
{
    return make_float3 (material_35.transmission * (1.0f - material_35.metallic)) * sqrt_0(material_35.albedo);
}

__device__ float hairRow(float3  in_dir_18, float3  t_10, float3  out_dir_5, uint p_13, float w_21, float alpha_9, uint nt_0)
{
    uint _S2360 = p_13 % 4U;
    float _S2361 = w_21 * HAIR_WIDTHS_0[_S2360];
    float _S2362 = (F32_asin((clamp_0(dot_0(out_dir_5, t_10), -1.0f, 1.0f)))) - (F32_asin((clamp_0(dot_0(in_dir_18, t_10), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S2360] * alpha_9;
    return ((F32_asinh((_S2362 / _S2361))) / (F32_asinh((3.14159274101257324f / _S2361))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_19, float3  t_11, float3  out_dir_6, uint np_0)
{
    float3  _S2363 = worldToTangent(out_dir_6, t_11);
    float3  _S2364 = worldToTangent(in_dir_19, t_11);
    return (F32_frac((((F32_atan2((_S2363.z), (_S2363.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S2364.z), (1.17549435082228751e-38f - _S2364.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_20, float3  t_12, uint p_14, float row_0, float column_0, float w_22, float alpha_10, uint nt_1, uint np_1)
{
    float3  _S2365 = worldToTangent(in_dir_20, t_12);
    uint _S2366 = p_14 % 4U;
    float _S2367 = w_22 * HAIR_WIDTHS_0[_S2366];
    float _S2368 = (F32_asin((clamp_0(dot_0(in_dir_20, t_12), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S2366] * alpha_10 + _S2367 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S2367))))));
    float _S2369 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S2365.z), (1.17549435082228751e-38f - _S2365.x)));
    float _S2370 = (F32_cos((_S2368)));
    float3  _S2371 = tangentToWorld(make_float3 (_S2370 * (F32_cos((_S2369))), (F32_sin((_S2368))), _S2370 * (F32_sin((_S2369)))), t_12);
    return _S2371;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_21, BSDFMaterial material_36, float coverage_1)
{
    float3  _S2372 = make_float3 (0.0f);
    bool _S2373 = (material_36.ior) == 1.0f;
    float3  through_4;
    if(_S2373)
    {
        float3  _S2374 = straightThrough(material_36);
        through_4 = _S2374;
    }
    else
    {
        through_4 = _S2372;
    }
    CoatFrame _S2375 = coatFrame(material_36, n_21);
    bool _S2376 = (_S2375.ior) > 0.0f;
    if(_S2376)
    {
        float _S2377 = fresnel((F32_abs((dot_0(_S2375.normal, toward_1)))), 1.0f, _S2375.ior);
        float3  _S2378 = mix_0(make_float3 (1.0f), make_float3 (1.0f - _S2377) * material_36.coat_tint, material_36.coat);
        float3  through_5 = through_4 * _S2378;
        through_4 = through_5;
    }
    return through_4 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ SampleBSDF sampleClosures(float3  in_dir_21, float3  n_22, uint offset_7, uint count_8, float wavelength_18, float eta_i_15, float eta_o_14, uint random_init_1)
{
    ClosurePick_0 _S2379 = closuresPick_0(in_dir_21, n_22, offset_7, count_8, wavelength_18, 0.0f, random_init_1);
    float3  _S2380 = make_float3 (0.0f);
    SampleBSDF _S2381 = SampleBSDF_x24init_0(_S2380, _S2380, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S2381;
    bool _S2382 = !((_S2379.total_4) > 0.0f);
    if(_S2382)
    {
        return sample_1;
    }
    SampleBSDF _S2383 = sampleBSDF(in_dir_21, n_22, _S2379.material_26, eta_i_15, eta_o_14, _S2379.facets_4, random_init_1, make_float2 (0.0f));
    sample_1 = _S2383;
    float3  _S2384 = (&sample_1)->throughput * make_float3 (_S2379.total_4);
    (&sample_1)->throughput = _S2384;
    bool _S2385 = count_8 > 1U;
    bool _S2386;
    if(_S2385)
    {
        _S2386 = ((&sample_1)->pdf) > 0.0f;
    }
    else
    {
        _S2386 = false;
    }
    if(_S2386)
    {
        float density_18;
        float3  _S2387 = closuresBSDF(in_dir_21, (&sample_1)->unit_direction, n_22, offset_7, count_8, wavelength_18, 0.0f, 0U, eta_i_15, eta_o_14, (&sample_1)->refracted, random_init_1, &density_18);
        (&sample_1)->pdf = density_18;
    }
    return sample_1;
}

__device__ void offerShifted(Selection * sel_5, Reservoir r_5, Shift shifted_0, float mis_0)
{
    Reservoir candidate_9 = r_5;
    float3  _S2388 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_9)->f = _S2388;
    float _S2389 = r_5.jac * shifted_0.jac;
    (&candidate_9)->jac = _S2389;
    float2  _S2390 = sel_5->clamps;
    float2  _S2391 = _S2390 * make_float2 (mis_0);
    sel_5->clamps = _S2391;
    offer(sel_5, candidate_9, make_float3 (mis_0) * shifted_0.f * make_float3 (r_5.w));
    sel_5->clamps = _S2390;
    return;
}

__device__ float rayLight(FKLight light_5, float4  a_row_0, float4  b_row_0, FKRay ray_5, float max_len_1)
{
    float3  a_10 = float3 {a_row_0.x, a_row_0.y, a_row_0.z};
    float3  _S2392 = float3 {b_row_0.x, b_row_0.y, b_row_0.z};
    bool _S2393 = !((dot_0(a_10, a_10)) > 0.0f);
    bool _S2394;
    if(_S2393)
    {
        _S2394 = (a_row_0.w) > 0.0f;
    }
    else
    {
        _S2394 = false;
    }
    float3  a_11;
    float3  b_11;
    if(_S2394)
    {
        Matrix<float, 3, 3>  _S2395 = softDisk(light_5.position, light_5.variance, ray_5.origin);
        float3  _S2396 = _S2395.rows[int(1)] - _S2395.rows[int(0)];
        float3  _S2397 = _S2395.rows[int(2)] - _S2395.rows[int(0)];
        a_11 = _S2396;
        b_11 = _S2397;
    }
    else
    {
        a_11 = a_10;
        b_11 = _S2392;
    }
    float _S2398 = dot_0(a_11, a_11);
    bool _S2399 = !(_S2398 > 0.0f);
    if(_S2399)
    {
        FKRay _S2400 = ray_5;
        float _S2401 = raySphere_0(light_5.position, light_5.variance, &_S2400, max_len_1);
        return _S2401;
    }
    float3  _S2402 = cross_0(a_11, b_11);
    float _S2403 = dot_0(ray_5.unit_direction, _S2402);
    bool _S2404 = !(_S2403 > 0.0f);
    if(_S2404)
    {
        return 4.294967296e+09f;
    }
    float _S2405 = dot_0(light_5.position - ray_5.origin, _S2402) / _S2403;
    bool _S2406 = _S2405 > 0.0000152587890625f;
    if(_S2406)
    {
        _S2394 = _S2405 < max_len_1;
    }
    else
    {
        _S2394 = false;
    }
    bool _S2407 = !_S2394;
    if(_S2407)
    {
        return 4.294967296e+09f;
    }
    float3  _S2408 = ray_5.origin + make_float3 (_S2405) * ray_5.unit_direction - light_5.position;
    float _S2409 = dot_0(_S2408, a_11) / _S2398;
    float _S2410 = dot_0(_S2408, b_11) / dot_0(b_11, b_11);
    float2  _S2411 = make_float2 (_S2409, _S2410);
    float _S2412 = (F32_max((_S2409 * _S2409), (_S2410 * _S2410)));
    float _S2413 = dot_1(_S2411, _S2411);
    bool _S2414 = (a_row_0.w) > 0.0f;
    float _S2415 = _slang_select(_S2414, _S2413,_S2412);
    bool _S2416 = _S2415 <= 1.0f;
    float _S2417 = _slang_select(_S2416, _S2405,4.294967296e+09f);
    return _S2417;
}

__device__ float3  skyBSDF(float3  in_dir_22, float3  dir_17, FKSurface surface_12, BSDFMaterial material_37, float2  eta_4, bool is_inside_9, Facets facets_9, float pdf_7)
{
    FKSurface _S2418 = surface_12;
    BSDFMaterial _S2419 = material_37;
    Facets _S2420 = facets_9;
    FixedArray<float3 , 6>  terms_8;
    FixedArray<float, 6>  pdfs_10;
    float3  _S2421 = skyLobes_0(in_dir_22, dir_17, &_S2418, &_S2419, eta_4, is_inside_9, &_S2420, pdf_7, 0U, true, &terms_8, &pdfs_10);
    return _S2421;
}

__device__ void wave_hook(uint path_1, bool resume_2, uint stop_3)
{
    wave_1(path_1, resume_2, stop_3);
    return;
}

__device__ uint noiseWhite(uint x_23, uint y_6, uint t_13, uint size_1)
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
        uint _S2422 = size_1 - 1U;
        uint _S2423 = (x_23 + size_1 / 2U) & _S2422;
        bool _S2424 = i_30 < 2U;
        uint _S2425 = _slang_select(_S2424, x_23,_S2423);
        uint l_5 = _S2425;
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
            uint _S2426 = hash(((r_6 ^ (t_13 << 16U)) ^ (k_17 << 28U)) ^ ((i_30 & 1U) << 31U));
            uint _S2427 = l_5 ^ (_S2426 & _S2422);
            uint k_18 = k_17 + 1U;
            l_5 = r_6;
            r_6 = _S2427;
            k_17 = k_18;
        }
        uint _S2428 = l_5 + r_6 * size_1;
        uint _S2429 = size_1 * size_1;
        bool _S2430 = _S2429 >= 65536U;
        if(_S2430)
        {
            uint _S2431 = _S2428 / (_S2429 / 65536U);
            ranks_0[i_30] = _S2431;
        }
        else
        {
            uint _S2432 = 65536U / _S2429;
            uint _S2433 = _S2428 * _S2432;
            ranks_0[i_30] = _S2433;
        }
        uint i_31 = i_30 + 1U;
        i_30 = i_31;
    }
    bool _S2434 = (ranks_0[int(0)]) == 65535U;
    bool _S2435;
    if(_S2434)
    {
        _S2435 = (ranks_0[int(1)]) == 65535U;
    }
    else
    {
        _S2435 = false;
    }
    bool _S2436 = (ranks_0[int(2)]) == 65535U;
    bool _S2437;
    if(_S2436)
    {
        _S2437 = (ranks_0[int(3)]) == 65535U;
    }
    else
    {
        _S2437 = false;
    }
    if(_S2435)
    {
        _S2435 = (ranks_0[int(3)]) != 65535U;
    }
    else
    {
        _S2435 = false;
    }
    if(_S2435)
    {
        _S2435 = true;
    }
    else
    {
        if(_S2437)
        {
            _S2435 = (ranks_0[int(1)]) != 65535U;
        }
        else
        {
            _S2435 = false;
        }
    }
    uint _S2438 = ranks_0[int(0)];
    uint _S2439 = ranks_0[int(1)];
    uint _S2440 = ranks_0[int(3)];
    uint _S2441 = _slang_select(_S2435, _S2440,_S2439);
    return _S2438 | (_S2441 << 16U);
}

__device__ uint3  noiseBlock(uint sweep_0, uint colour_0, uint block_0, uint size_2)
{
    uint _S2442 = hash(sweep_0 * 7919U + 1U);
    uint _S2443 = size_2 / 16U;
    uint _S2444 = block_0 % _S2443;
    uint _S2445 = block_0 / _S2443;
    uint _S2446 = _S2445 % _S2443;
    uint _S2447 = block_0 / (_S2443 * _S2443);
    uint3  _S2448 = make_uint3 (_S2444, _S2446, _S2447);
    uint3  _S2449 = make_uint3 (colour_0 & 1U, (colour_0 >> 1U) & 1U, colour_0 >> 2U);
    return _S2448 * make_uint3 (16U) + _S2449 * make_uint3 (8U) + make_uint3 (_S2442 & 7U, (_S2442 >> 3U) & 7U, (_S2442 >> 6U) & 7U);
}

#undef Matrix
