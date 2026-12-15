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

struct Domain
{
    float3  x0;
    float3  x1;
    FKHit hit;
    float width;
    float spread;
    float2  raster;
};

static __device__ bool seedDomain_0(int2  p_8, uint seed_0, Domain * dom_0)
{
    bool _S179 = (fcptStoredDomainInitial((p_8), (seed_0), (dom_0)));
    return _S179;
}

__device__ uint2  noiseOffset(uint k_0, uint size_0)
{
    return ((make_uint2 (k_0 * 3242174889U, k_0 * 2447445414U) >> make_uint2 (16U)) * make_uint2 (size_0)) >> make_uint2 (16U);
}

__device__ uint noiseOrigin(uint2  p_9, uint k_1)
{
    uint _S180 = ((p_9.x) >> 11U) | (((p_9.y) >> 11U) << 4U);
    uint _S181 = 8192U + (k_1 >> 10U) + (_S180 << 20U);
    uint _S182 = (fkBlueNoiseSize());
    uint2  _S183 = noiseOffset(_S181, _S182);
    uint2  _S184 = (p_9 + _S183) & make_uint2 (2047U);
    return ((_S184.x) | ((_S184.y) << 11U)) | ((k_1 & 1023U) << 22U);
}

static __device__ uint insertBits_0(uint e_0, uint newbits_0, uint offset_0, uint count_1)
{
    uint _S185 = (1U << count_1) - 1U;
    return (e_0 & (~(_S185 << offset_0))) | ((newbits_0 & _S185) << offset_0);
}

__device__ uint hash(uint x_3)
{
    uint _S186 = x_3 * 747796405U + 2891336453U;
    uint _S187 = ((_S186 >> ((_S186 >> 28U) + 4U)) ^ _S186) * 277803737U;
    return (_S187 >> 22U) ^ _S187;
}

__device__ uint stream(uint seed_1, uint index_0)
{
    uint _S188 = hash(index_0);
    uint _S189 = hash(seed_1 ^ _S188);
    return _S189;
}

__device__ uint wavelengthStratum(uint pixel_0, uint n_3)
{
    uint _S190 = stream(pixel_0, 512U);
    return (_S190 + n_3 * 2654435769U) >> 25U;
}

static __device__ bool beginPath_0(int2  p_10, uint pixel_1, uint k_2, Domain * dom_1, float scale_0, Reservoir * r_1, Domain * path_0, float3  * seen_0)
{
    Reservoir _S191 = (Reservoir{});
    *r_1 = _S191;
    uint2  _S192 = make_uint2 ((uint)p_10.x, (uint)p_10.y);
    uint _S193 = noiseOrigin(_S192, k_2);
    r_1->seed = _S193;
    uint _S194 = insertBits_0(0U, 1U, 24U, 1U);
    uint _S195 = wavelengthStratum(pixel_1, k_2);
    uint _S196 = insertBits_0(_S194, _S195, 25U, 7U);
    r_1->path = _S196;
    *path_0 = *dom_1;
    bool _S197 = seedDomain_0(p_10, r_1->seed, path_0);
    if(_S197)
    {
        return true;
    }
    float3  _S198 = (fcptMissed((p_10), (*path_0), (scale_0)));
    float3  _S199 = *seen_0 + _S198;
    *seen_0 = _S199;
    return false;
}

static __device__ bool all_1(bool2  x_4)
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
            result_1 = (bool((_slang_vector_get_element(x_4, i_1))));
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
    uint2  _S200 = (fcptEnvironmentMapSize());
    bool _S201 = all_1(_S200 > make_uint2 (1U));
    if(_S201)
    {
        float3  _S202 = (fcptEnvMapSample((dir_3), (depth_0), (lobe_0)));
        return _S202;
    }
    float3  _S203 = (fcptAmbient());
    return _S203;
}

static __device__ bool environmentMapped_0()
{
    uint2  _S204 = (fcptEnvironmentCdfSize());
    bool _S205 = !all_1(_S204 > make_uint2 (1U));
    if(_S205)
    {
        return false;
    }
    uint2  _S206 = (fcptEnvironmentMapSize());
    return all_1(_S206 > make_uint2 (1U));
}

static __device__ float clamp_0(float x_5, float minBound_0, float maxBound_0)
{
    return (F32_min(((F32_max((x_5), (minBound_0)))), (maxBound_0)));
}

static __device__ uint2  min_0(uint2  x_6, uint2  y_1)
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
        *_slang_vector_get_element_ptr(&result_2, i_2) = (U32_min((_slang_vector_get_element(x_6, i_2)), (_slang_vector_get_element(y_1, i_2))));
        i_2 = i_2 + int(1);
    }
    return result_2;
}

static __device__ float dot_1(float2  x_7, float2  y_2)
{
    return x_7.x * y_2.x + x_7.y * y_2.y;
}

static __device__ float length_1(float2  x_8)
{
    return (F32_sqrt((dot_1(x_8, x_8))));
}

static __device__ float environmentPdf_0(float3  dir_4)
{
    uint2  _S207 = (fcptEnvironmentCdfSize());
    uint2  _S208 = _S207 - make_uint2 (1U, 0U);
    float3  _S209 = skyFrame_0(dir_4);
    float2  _S210 = make_float2 ((F32_atan2((- _S209.z), (- _S209.x))) / 6.28318548202514648f + 0.5f, (F32_acos((clamp_0(_S209.y, -1.0f, 1.0f)))) / 3.14159274101257324f);
    float2  _S211 = make_float2 ((float)_S208.x, (float)_S208.y);
    float2  _S212 = _S210 * _S211;
    uint2  _S213 = make_uint2 ((uint)_S212.x, (uint)_S212.y);
    uint2  _S214 = min_0(_S213, _S208 - make_uint2 (1U));
    float4  _S215 = (fcptEnvironmentCdf((_S214)));
    float _S216 = _S215.y;
    uint _S217 = _S208.x;
    float4  _S218 = (fcptEnvironmentCdf((make_uint2 (_S217, _S214.y))));
    float _S219 = _S216 * _S218.y;
    return _S219 * float(_S217 * _S208.y) / (19.73921012878417969f * length_1(float2 {_S209.x, _S209.z}));
}

static __device__ float escapeWeight_0(float pdf_0, float3  dir_5)
{
    bool _S220 = pdf_0 <= 0.0f;
    bool _S221;
    if(_S220)
    {
        _S221 = true;
    }
    else
    {
        bool _S222 = environmentMapped_0();
        _S221 = !_S222;
    }
    if(_S221)
    {
        return 1.0f;
    }
    float _S223 = environmentPdf_0(dir_5);
    return pdf_0 / (pdf_0 + _S223);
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
    uint _S224 = address_0 >> 22U;
    uint _S225 = _S224 / 32U;
    uint _S226 = (fkBlueNoiseSize());
    uint _S227 = variable_0 & 2147483647U;
    uint _S228 = stream(_S225, _S227);
    uint2  _S229 = make_uint2 (address_0 & 2047U, (address_0 >> 11U) & 2047U);
    uint2  _S230 = noiseOffset(_S227, _S226);
    uint2  _S231 = _S229 + _S230;
    uint2  _S232 = noiseOffset(4096U + _S225, _S226);
    uint2  _S233 = (_S231 + _S232 + make_uint2 (_S228, _S228 >> 16U)) & make_uint2 (_S226 - 1U);
    uint _S234 = (fkBlueNoise((_S233.x), (_S233.y), ((_S224 + ((_S225 * 2654435769U) >> 27U)) % 32U)));
    return _S234;
}

struct Random
{
    uint state;
    float value;
};

static __device__ Random Random_x24init_0(uint state_0, float value_0)
{
    Random _S235;
    (&_S235)->state = state_0;
    (&_S235)->value = value_0;
    return _S235;
}

__device__ Random pcg(uint state_1)
{
    uint _S236 = hash(state_1);
    float value_1 = float(_S236 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S236, value_1);
}

static __device__ float noiseValue_0(uint rank_0)
{
    return (float(rank_0 & 65535U) + 0.5f) / 6.5536e+04f;
}

__device__ __noinline__ float2  drawPair(uint address_1, uint variable_1)
{
    uint _S237 = noiseTexel_0(address_1, variable_1);
    bool _S238 = _S237 == 4294967295U;
    if(_S238)
    {
        uint _S239 = stream(address_1, variable_1);
        Random _S240 = pcg(_S239);
        Random _S241 = pcg(_S240.state);
        return make_float2 (_S240.value, _S241.value);
    }
    float _S242 = noiseValue_0(_S237);
    float _S243 = noiseValue_0(_S237 >> 16U);
    return make_float2 (_S242, _S243);
}

static __device__ SkySample SkySample_x24init_0(float3  dir_6, float3  radiance_0, float3  color_0, uint random_state_2)
{
    SkySample _S244;
    (&_S244)->dir = dir_6;
    (&_S244)->radiance = radiance_0;
    (&_S244)->color = color_0;
    (&_S244)->random_state = random_state_2;
    return _S244;
}

__device__ static const FixedArray<float, 243>  SPECTRAL_PRIMARIES_0 = { {
    0.028201999142766f, 9.99999997475242708e-07f, 0.97179698944091797f, 0.02820000052452087f, 0.0f, 0.97180002927780151f, 0.02819300070405006f, 0.0f, 0.97180700302124023f, 0.0281750001013279f, 0.0f, 0.9718250036239624f, 0.02813299931585789f, 0.0f, 0.97186702489852905f, 0.02804199978709221f, 0.0f, 0.9719579815864563f, 0.02786399982869625f, 0.0f, 0.97213602066040039f, 0.0275299996137619f, 0.0f, 0.9724699854850769f, 0.02692800015211105f, 0.0f, 0.97307199239730835f, 0.02592499926686287f, 0.0f, 0.97407501935958862f, 0.02444599941372871f, 0.0f, 0.97555398941040039f, 0.02258899994194508f, 0.0f, 0.97741097211837769f, 0.02068600058555603f, 0.0f, 0.97931402921676636f, 0.01939599961042404f, 0.0f, 0.98060399293899536f, 0.01972600072622299f, 0.0f, 0.9802740216255188f, 0.02305700071156025f, 0.0f, 0.97694301605224609f, 0.0282990001142025f, 0.00548999989405274f, 0.96621102094650269f, 0.02276800014078617f, 0.04560500010848045f, 0.93162697553634644f, 0.0118180001154542f, 0.11352799832820892f, 0.87465399503707886f, 0.00192399998195469f, 0.20037899911403656f, 0.79769700765609741f, 0.0f, 0.29692500829696655f, 0.70307499170303345f, 0.0f, 0.40064999461174011f, 0.5993499755859375f, 0.0f, 0.50742298364639282f, 0.49257698655128479f, 0.0f, 0.61289197206497192f, 0.38710799813270569f, 0.0f, 0.71311402320861816f, 0.28688600659370422f, 0.0f, 0.8042140007019043f, 0.1957859992980957f, 0.0f, 0.88220900297164917f, 0.11779099702835083f, 0.0f, 0.94313102960586548f, 0.05686900019645691f, 0.0f, 0.98336499929428101f, 0.01663500070571899f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99855601787567139f, 0.00144400005228817f, 0.0f, 0.97892600297927856f, 0.02107400074601173f, 0.03028500080108643f, 0.92923498153686523f, 0.04047999903559685f, 0.10447199642658234f, 0.84615302085876465f, 0.04937500134110451f, 0.21104000508785248f, 0.73897498846054077f, 0.04998499900102615f, 0.33820000290870667f, 0.61719298362731934f, 0.04460699856281281f, 0.47420701384544373f, 0.49019300937652588f, 0.03559999912977219f, 0.60847699642181396f, 0.3664110004901886f, 0.02511199936270714f, 0.73185497522354126f, 0.25317299365997314f, 0.01497200038284063f, 0.83687901496887207f, 0.15642799437046051f, 0.00669299997389317f, 0.91802400350570679f, 0.08053100109100342f, 0.00144499994348735f, 0.97194302082061768f, 0.02805699966847897f, 0.0f, 0.99879997968673706f, 0.00120000005699694f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999701976776123f, 9.99999997475242708e-07f, 1.99999999495048542e-06f, 0.99999499320983887f, 1.99999999495048542e-06f, 3.00000010611256585e-06f, 0.99999302625656128f, 1.99999999495048542e-06f, 4.99999987368937582e-06f, 0.99998897314071655f, 3.99999998990097083e-06f, 7.00000009601353668e-06f, 0.9999840259552002f, 6.00000021222513169e-06f, 0.00000999999974738f, 0.99997901916503906f, 0.0000079999999798f, 0.00001299999985349f, 0.99997401237487793f, 0.00000999999974738f, 0.0000159999999596f, 0.99997299909591675f, 0.00001200000042445f, 0.00001499999962107f, 0.99996697902679443f, 0.00001499999962107f, 0.00001800000063668f, 0.9999690055847168f, 0.00001499999962107f, 0.0000159999999596f, 0.9999619722366333f, 0.00001700000029814f, 0.00002099999983329f
} };
__device__ float upsample(float3  rgb_0, float wavelength_0)
{
    float _S245 = clamp_0((wavelength_0 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S246 = (U32_min((uint(_S245)), (79U)));
    uint _S247 = 3U * _S246;
    float3  _S248 = make_float3 (SPECTRAL_PRIMARIES_0[_S247], SPECTRAL_PRIMARIES_0[_S247 + 1U], SPECTRAL_PRIMARIES_0[_S247 + 2U]);
    float3  _S249 = make_float3 (SPECTRAL_PRIMARIES_0[_S247 + 3U], SPECTRAL_PRIMARIES_0[_S247 + 4U], SPECTRAL_PRIMARIES_0[_S247 + 5U]);
    return dot_0(rgb_0, _S248 + (_S249 - _S248) * make_float3 (_S245 - float(_S246)));
}

__device__ BSDFMaterial atWavelength(BSDFMaterial material_0, float wavelength_1)
{
    BSDFMaterial at_0 = material_0;
    float _S250 = upsample(material_0.albedo, wavelength_1);
    float3  _S251 = make_float3 (_S250);
    (&at_0)->albedo = _S251;
    float _S252 = upsample(material_0.emissive, wavelength_1);
    float3  _S253 = make_float3 (_S252);
    (&at_0)->emissive = _S253;
    float _S254 = upsample(material_0.absorption, wavelength_1);
    float3  _S255 = make_float3 (_S254);
    (&at_0)->absorption = _S255;
    float _S256 = upsample(material_0.specular_tint, wavelength_1);
    float3  _S257 = make_float3 (_S256);
    (&at_0)->specular_tint = _S257;
    float _S258 = upsample(material_0.translucent, wavelength_1);
    float3  _S259 = make_float3 (_S258);
    (&at_0)->translucent = _S259;
    float _S260 = upsample(material_0.sheen, wavelength_1);
    float3  _S261 = make_float3 (_S260);
    (&at_0)->sheen = _S261;
    float _S262 = upsample(material_0.coat_tint, wavelength_1);
    float3  _S263 = make_float3 (_S262);
    (&at_0)->coat_tint = _S263;
    return at_0;
}

__device__ BSDFMaterial pathMaterial(BSDFMaterial material_1, float wavelength_2)
{
    bool _S264 = wavelength_2 > 0.0f;
    BSDFMaterial at_1;
    if(_S264)
    {
        BSDFMaterial _S265 = atWavelength(material_1, wavelength_2);
        at_1 = _S265;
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
    float _S266 = (F32_max((material_2.roughness), (blur_0)));
    (&rough_0)->roughness = _S266;
    float _S267 = (F32_max((material_2.coat_roughness), (blur_0)));
    (&rough_0)->coat_roughness = _S267;
    return rough_0;
}

static __device__ float3  negate_0(float3  x_9)
{
    return - x_9;
}

static __device__ float sign_0(float e_1)
{
    bool _S268 = e_1 < 0.0f;
    float _S269 = _slang_select(_S268, -1.0f,0.0f);
    bool _S270 = e_1 > 0.0f;
    float _S271 = _slang_select(_S270, 1.0f,_S269);
    return _S271;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S272;
    (&_S272)->tangent = tangent_0;
    (&_S272)->alphas = alphas_0;
    return _S272;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_3, float3  n_i_0)
{
    float3  _S273;
    float _S274 = material_3.roughness;
    float _S275 = _S274 * _S274;
    bool _S276 = (material_3.anisotropy) == 0.0f;
    bool _S277;
    if(_S276)
    {
        _S277 = true;
    }
    else
    {
        _S277 = !(_S275 > 0.0f);
    }
    if(_S277)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    for(;;)
    {
        float3  _S278 = material_3.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_3.tangent));
        bool _S279 = (dot_0(_S278, _S278)) > 0.0f;
        if(_S279)
        {
            float3  _S280 = ((((_S278)) * make_float3(rnorm3df(((_S278)).x, ((_S278)).y, ((_S278)).z))));
            _S273 = _S280;
            break;
        }
        float3  _S281 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
        float3  _S282 = ((((_S281)) * make_float3(rnorm3df(((_S281)).x, ((_S281)).y, ((_S281)).z))));
        _S273 = _S282;
        break;
    }
    float _S283 = 6.28318548202514648f * material_3.anisotropic_rotation;
    float _S284 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_3.anisotropy))))));
    float _S285 = 1.0f / _S284;
    bool _S286 = (material_3.anisotropy) < 0.0f;
    float _S287 = _slang_select(_S286, _S285,_S284);
    return AnisotropicFrame_x24init_0(_S273 * make_float3 ((F32_cos((_S283)))) + cross_0(n_i_0, _S273) * make_float3 ((F32_sin((_S283)))), make_float2 (_S275 / _S287, _S275 * _S287));
}

__device__ float3  anisotropicLocal(float3  w_0, float3  t_3, float3  n_4)
{
    return make_float3 (dot_0(w_0, t_3), dot_0(w_0, cross_0(n_4, t_3)), dot_0(w_0, n_4));
}

static __device__ float unshared_0(float x_10)
{
    return x_10;
}

__device__ float3  sampleGGXVNDF(float3  Ve_0, float alpha_0, float U1_0, float U2_0)
{
    float3  _S288 = make_float3 (alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z);
    float3  _S289 = ((((_S288)) * make_float3(rnorm3df(((_S288)).x, ((_S288)).y, ((_S288)).z))));
    float _S290 = _S289.x;
    float _S291 = _S289.y;
    float _S292 = _S290 * _S290 + _S291 * _S291;
    float3  _S293 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S294 = make_float3 (- _S291, _S290, 0.0f);
    float _S295 = (rsqrtf((_S292)));
    float3  _S296 = _S294 * make_float3 (_S295);
    bool _S297 = _S292 > 0.0f;
    float3  _S298 = _slang_select(_S297, _S296,_S293);
    float3  _S299 = cross_0(_S289, _S298);
    float _S300 = (F32_sqrt((U1_0)));
    float _S301 = 6.28318548202514648f * U2_0;
    float _S302 = _S300 * (F32_cos((_S301)));
    float t2_0 = _S300 * (F32_sin((_S301)));
    float _S303 = 0.5f * (1.0f + _S289.z);
    float t2_1 = (1.0f - _S303) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S302 * _S302)))))) + _S303 * t2_0;
    float3  _S304 = make_float3 (_S302) * _S298 + make_float3 (t2_1) * _S299;
    float _S305 = unshared_0(_S302);
    float _S306 = unshared_0(_S302);
    float3  _S307 = _S304 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S305 * _S306 - t2_1 * t2_1))))))) * _S289;
    float3  _S308 = make_float3 (alpha_0 * _S307.x, alpha_0 * _S307.y, (F32_max((0.0f), (_S307.z))));
    float3  _S309 = ((((_S308)) * make_float3(rnorm3df(((_S308)).x, ((_S308)).y, ((_S308)).z))));
    return _S309;
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_2, float3  n_i_1, float alpha_1, AnisotropicFrame frame_0, uint * random_state_3, uint first_1)
{
    float2  _S310 = drawPair(*random_state_3, first_1);
    bool _S311 = !((frame_0.alphas.x) > 0.0f);
    float3  tangent_1;
    float2  alphas_1;
    if(_S311)
    {
        float3  a_2 = make_float3 (0.0f, 1.0f, 0.0f);
        bool _S312 = (F32_abs((dot_0(n_i_1, a_2)))) > 0.9999847412109375f;
        if(_S312)
        {
            float3  _S313 = make_float3 (1.0f, 0.0f, 0.0f);
            tangent_1 = _S313;
        }
        else
        {
            tangent_1 = a_2;
        }
        float3  _S314 = cross_0(n_i_1, tangent_1);
        float3  _S315 = ((((_S314)) * make_float3(rnorm3df(((_S314)).x, ((_S314)).y, ((_S314)).z))));
        float2  _S316 = make_float2 (alpha_1);
        tangent_1 = _S315;
        alphas_1 = _S316;
    }
    else
    {
        tangent_1 = frame_0.tangent;
        alphas_1 = frame_0.alphas;
    }
    float3  _S317 = anisotropicLocal(v_2, tangent_1, n_i_1);
    float _S318 = alphas_1.x;
    float _S319 = alphas_1.y;
    float3  _S320 = sampleGGXVNDF(make_float3 (_S318 * _S317.x, _S319 * _S317.y, _S317.z), 1.0f, _S310.x, _S310.y);
    float3  _S321 = make_float3 (_S318 * _S320.x, _S319 * _S320.y, _S320.z);
    float3  _S322 = ((((_S321)) * make_float3(rnorm3df(((_S321)).x, ((_S321)).y, ((_S321)).z))));
    return make_float3 (_S322.x) * tangent_1 + make_float3 (_S322.y) * cross_0(n_i_1, tangent_1) + make_float3 (_S322.z) * n_i_1;
}

struct CoatFrame
{
    float3  normal;
    float alpha;
    float ior;
};

static __device__ CoatFrame CoatFrame_x24init_0(float3  normal_3, float alpha_2, float ior_0)
{
    CoatFrame _S323;
    (&_S323)->normal = normal_3;
    (&_S323)->alpha = alpha_2;
    (&_S323)->ior = ior_0;
    return _S323;
}

__device__ __forceinline__ CoatFrame coatFrame(BSDFMaterial material_4, float3  n_5)
{
    CoatFrame _S324 = CoatFrame_x24init_0(make_float3 (0.0f), 0.0f, 0.0f);
    bool _S325 = (material_4.coat) > 0.0f;
    CoatFrame frame_1;
    if(_S325)
    {
        float3  _S326 = material_4.coat_normal;
        bool _S327 = (dot_0(_S326, _S326)) > 0.0f;
        float3  n_c_0;
        if(_S327)
        {
            float3  _S328 = material_4.coat_normal;
            float3  _S329 = ((((_S328)) * make_float3(rnorm3df(((_S328)).x, ((_S328)).y, ((_S328)).z))));
            n_c_0 = _S329;
        }
        else
        {
            n_c_0 = n_5;
        }
        float _S330 = sign_0(dot_0(n_c_0, n_5));
        float _S331 = material_4.coat_roughness;
        CoatFrame _S332 = CoatFrame_x24init_0(n_c_0 * make_float3 (_S330), _S331 * _S331, (F32_max((material_4.coat_ior), (1.00999999046325684f))));
        frame_1 = _S332;
    }
    else
    {
        frame_1 = _S324;
    }
    return frame_1;
}

__device__ __forceinline__ float3  coatHalf(float3  v_3, CoatFrame coat_frame_0, uint random_state_4)
{
    bool _S333 = !((dot_0(coat_frame_0.normal, v_3)) > 0.0f);
    if(_S333)
    {
        return make_float3 (0.0f);
    }
    uint state_2 = random_state_4;
    float3  _S334 = sampleHalfVector(v_3, coat_frame_0.normal, coat_frame_0.alpha, AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f)), &state_2, 1U);
    return _S334;
}

static __device__ Facets Facets_x24init_0(float3  h_0, float3  coat_h_0)
{
    Facets _S335;
    (&_S335)->h = h_0;
    (&_S335)->coat_h = coat_h_0;
    return _S335;
}

__device__ __forceinline__ Facets drawFacets(float3  in_dir_0, float3  n_6, BSDFMaterial material_5, uint random_state_5)
{
    float3  _S336 = negate_0(in_dir_0);
    float _S337 = sign_0(dot_0(n_6, _S336));
    float3  _S338 = n_6 * make_float3 (_S337);
    uint state_3 = random_state_5;
    float _S339 = material_5.roughness;
    float _S340 = _S339 * _S339;
    AnisotropicFrame _S341 = anisotropicFrame(material_5, _S338);
    float3  _S342 = sampleHalfVector(_S336, _S338, _S340, _S341, &state_3, 0U);
    CoatFrame _S343 = coatFrame(material_5, _S338);
    float3  _S344 = coatHalf(_S336, _S343, random_state_5);
    return Facets_x24init_0(_S342, _S344);
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S345;
    (&_S345)->on = on_0;
    (&_S345)->albedo = albedo_0;
    return _S345;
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
    SheenProfile _S346 = SheenProfile_x24init_0(false, 0.0f);
    float _S347 = rgb_to_greyscale(material_6.sheen);
    bool _S348 = _S347 > 0.0f;
    SheenProfile profile_0;
    if(_S348)
    {
        float _S349 = clamp_0((F32_sqrt(((F32_max((dot_0(n_i_2, v_4)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S350 = (U32_min((uint(_S349)), (22U)));
        float _S351 = (F32_sqrt((0.05000000074505806f)));
        float _S352 = (F32_sqrt((0.00999999977648258f)));
        bool _S353 = (material_6.velvet) > 0.0f;
        float _S354 = _slang_select(_S353, _S352,_S351);
        float _S355 = (clamp_0((F32_sqrt(((F32_max((material_6.sheen_roughness), (0.0f)))))), _S354, 1.0f) - _S354) / (1.0f - _S354) * 23.0f;
        uint _S356 = (U32_min((uint(_S355)), (22U)));
        uint _S357 = _S350 * 24U + _S356;
        float _S358 = _S349 - float(_S350);
        float _S359 = _S355 - float(_S356);
        if(_S353)
        {
            uint _S360 = _S357 + 24U;
            float _S361 = VELVET_ALBEDO_0[_S357] + (VELVET_ALBEDO_0[_S360] - VELVET_ALBEDO_0[_S357]) * _S358;
            uint _S362 = _S357 + 1U;
            float _S363 = VELVET_ALBEDO_0[_S362] + (VELVET_ALBEDO_0[_S360 + 1U] - VELVET_ALBEDO_0[_S362]) * _S358;
            SheenProfile _S364 = SheenProfile_x24init_0(true, _S361 + (_S363 - _S361) * _S359);
            profile_0 = _S364;
        }
        else
        {
            uint _S365 = _S357 + 24U;
            float _S366 = SHEEN_ALBEDO_0[_S357] + (SHEEN_ALBEDO_0[_S365] - SHEEN_ALBEDO_0[_S357]) * _S358;
            uint _S367 = _S357 + 1U;
            float _S368 = SHEEN_ALBEDO_0[_S367] + (SHEEN_ALBEDO_0[_S365 + 1U] - SHEEN_ALBEDO_0[_S367]) * _S358;
            SheenProfile _S369 = SheenProfile_x24init_0(true, (F32_exp((_S366 + (_S368 - _S366) * _S359))));
            profile_0 = _S369;
        }
    }
    else
    {
        profile_0 = _S346;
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
    float3  _S370 = make_float3 (0.0f);
    bool _S371 = (coat_frame_1.ior) > 0.0f;
    float3  series_0;
    if(_S371)
    {
        float _S372 = coat_frame_1.ior * coat_frame_1.ior;
        float _S373 = _S372 * _S372;
        float _S374 = coat_frame_1.ior - 1.0f;
        float _S375 = coat_frame_1.ior + 1.0f;
        float _S376 = _S372 - 1.0f;
        float _S377 = _S372 + 1.0f;
        float _S378 = _S373 - 1.0f;
        float _S379 = _S377 * _S378;
        float _S380 = 0.5f + _S374 * (3.0f * coat_frame_1.ior + 1.0f) / (6.0f * _S375 * _S375) + _S372 * _S376 * _S376 / (_S377 * _S377 * _S377) * (F32_log((_S374 / _S375))) - 2.0f * _S372 * coat_frame_1.ior * (_S372 + 2.0f * coat_frame_1.ior - 1.0f) / _S379 + 8.0f * _S373 * (_S373 + 1.0f) / (_S379 * _S378) * (F32_log((coat_frame_1.ior)));
        float _S381 = 1.0f - (1.0f - _S380) / _S372;
        float3  _S382 = make_float3 (1.0f) - material_7.albedo;
        float3  _S383 = clamp_1(material_7.albedo + _S382 / make_float3 (21.0f) - (make_float3 (1.0f) - material_7.specular_tint) * (material_7.albedo + _S382 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S370, make_float3 (1.0f));
        float3  _S384 = mix_0(material_7.albedo, _S383, material_7.metallic);
        float3  _S385 = material_7.coat_tint;
        float3  _S386 = _S385 * _S385 * make_float3 (1.0f - _S381) / (make_float3 (1.0f) - _S384 * make_float3 (_S381));
        series_0 = _S386;
    }
    else
    {
        series_0 = _S370;
    }
    return series_0;
}

__device__ __forceinline__ float3  reflectedHalf(float3  in_dir_1, float3  out_dir_0)
{
    float3  _S387 = negate_0(in_dir_1);
    float3  _S388 = _S387 + out_dir_0;
    float3  _S389 = ((((_S388)) * make_float3(rnorm3df(((_S388)).x, ((_S388)).y, ((_S388)).z))));
    return _S389;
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
    float _S390 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S391 = eta_i_0 / eta_o_0 * _S390;
    bool _S392 = _S391 < 1.0f;
    float kr_0;
    if(_S392)
    {
        float _S393 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S391 * _S391))))));
        bool _S394 = eta_i_0 == eta_o_0;
        float _S395 = _slang_select(_S394, cos_theta_0,_S393);
        float _S396 = eta_o_0 * cos_theta_0;
        float _S397 = eta_i_0 * _S395;
        float _S398 = (_S396 - _S397) / (_S396 + _S397);
        float _S399 = eta_i_0 * cos_theta_0;
        float _S400 = eta_o_0 * _S395;
        float _S401 = (_S399 - _S400) / (_S399 + _S400);
        float _S402 = (_S398 * _S398 + _S401 * _S401) / 2.0f;
        kr_0 = _S402;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

static __device__ float3  refract_0(float3  i_5, float3  n_7, float eta_0)
{
    float _S403 = dot_0(n_7, i_5);
    float _S404 = 1.0f - eta_0 * eta_0 * (1.0f - _S403 * _S403);
    if(_S404 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_5 - make_float3 (eta_0 * _S403 + (F32_sqrt((_S404)))) * n_7;
}

static __device__ float3  reflect_0(float3  i_6, float3  n_8)
{
    return i_6 - make_float3 (2.0f * dot_0(n_8, i_6)) * n_8;
}

__device__ float anisotropicG1(float3  w_1, float2  alphas_2)
{
    float _S405 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S405 / (_S405 + length_0(make_float3 (alphas_2.x * w_1.x, alphas_2.y * w_1.y, _S405)));
}

__device__ float smithG1(float alpha_3, float n_dot_x_0)
{
    bool _S406 = !(alpha_3 > 0.0f);
    if(_S406)
    {
        return 1.0f;
    }
    float _S407 = alpha_3 * alpha_3;
    return 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S407 + (1.0f - _S407) * n_dot_x_0 * n_dot_x_0))));
}

__device__ float maskingG1(float3  l_0, float3  n_i_3, float side_0, float alpha_4, AnisotropicFrame frame_2)
{
    bool _S408 = (frame_2.alphas.x) > 0.0f;
    if(_S408)
    {
        float3  _S409 = anisotropicLocal(l_0, frame_2.tangent, n_i_3 * make_float3 (side_0));
        float _S410 = anisotropicG1(_S409, frame_2.alphas);
        return _S410;
    }
    float _S411 = smithG1(alpha_4, (F32_max((side_0 * dot_0(n_i_3, l_0)), (0.0f))));
    return _S411;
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
    HalfTerms_0 _S412;
    (&_S412)->v_dot_h_0 = v_dot_h_1;
    (&_S412)->refracted_1 = refracted_2;
    (&_S412)->F_dielectric_0 = F_dielectric_1;
    (&_S412)->G1_l_0 = G1_l_1;
    return _S412;
}

struct CoatLayer_0
{
    float3  coat_0;
    float3  up_0;
    float3  through_0;
};

static __device__ CoatLayer_0 CoatLayer_x24init_0(float3  coat_1, float3  up_1, float3  through_1)
{
    CoatLayer_0 _S413;
    (&_S413)->coat_0 = coat_1;
    (&_S413)->up_0 = up_1;
    (&_S413)->through_0 = through_1;
    return _S413;
}

__device__ __forceinline__ float coatFresnel(float3  in_dir_2, float3  v_5, float3  coat_h_1, CoatFrame coat_frame_2, float eta_i_1, bool behind_0)
{
    float _S414 = dot_0(coat_frame_2.normal, reflect_0(in_dir_2, coat_h_1));
    float _S415 = (F32_abs((dot_0(v_5, coat_h_1))));
    float _S416 = eta_i_1 / coat_frame_2.ior * (F32_sqrt(((F32_max((1.0f - _S415 * _S415), (0.0f))))));
    float _S417 = (F32_sqrt(((F32_max((1.0f - _S416 * _S416), (0.0f))))));
    float _S418 = _slang_select(behind_0, _S417,_S415);
    float _S419 = _slang_select(behind_0, coat_frame_2.ior,1.0f);
    float _S420 = _slang_select(behind_0, 1.0f,coat_frame_2.ior);
    float _S421 = fresnel(_S418, _S419, _S420);
    float _S422 = smithG1(coat_frame_2.alpha, _S414);
    float _S423 = _S421 * _S422;
    bool _S424 = _S414 > 0.0f;
    float _S425 = _slang_select(_S424, _S423,0.0f);
    return _S425;
}

static __device__ Weights Weights_x24init_0(float v_dot_h_2, float3  refracted_3, float3  F_0, float reflect_weight_0, float3  diffuse_weight_0, float3  refract_weight_0, float p_diffuse_0, float p_reflect_0, float p_refract_0, float p_sheen_velvet_0, float p_toon_0, float3  sheen_0, float3  toon_0, float3  coat_2, float p_coat_0, float translucent_share_0)
{
    Weights _S426;
    (&_S426)->v_dot_h = v_dot_h_2;
    (&_S426)->refracted = refracted_3;
    (&_S426)->F = F_0;
    (&_S426)->reflect_weight = reflect_weight_0;
    (&_S426)->diffuse_weight = diffuse_weight_0;
    (&_S426)->refract_weight = refract_weight_0;
    (&_S426)->p_diffuse = p_diffuse_0;
    (&_S426)->p_reflect = p_reflect_0;
    (&_S426)->p_refract = p_refract_0;
    (&_S426)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S426)->p_toon = p_toon_0;
    (&_S426)->sheen = sheen_0;
    (&_S426)->toon = toon_0;
    (&_S426)->coat = coat_2;
    (&_S426)->p_coat = p_coat_0;
    (&_S426)->translucent_share = translucent_share_0;
    return _S426;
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
    float _S427 = rgb_to_greyscale(material_8.translucent);
    float _S428 = rgb_to_greyscale(material_8.albedo);
    float _S429 = _S427 / (_S428 + _S427);
    bool _S430 = _S427 > 0.0f;
    float _S431 = _slang_select(_S430, _S429,0.0f);
    return _S431;
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_3, float3  v_6, float3  n_i_4, float3  h_1, float3  coat_h_2, float3  ggx_n_0, float3  coat_n_0, AnisotropicFrame frame_3, SheenProfile sheen_profile_0, CoatFrame coat_frame_3, float3  coat_series_0, BSDFMaterial material_9, float eta_i_2, float eta_o_1)
{
    float _S432 = (F32_min(((F32_sqrt((material_9.specular_level))) * (F32_abs((eta_i_2 - eta_o_1))) / (eta_i_2 + eta_o_1)), (0.9999847412109375f)));
    float _S433 = _S432 * _S432;
    float _S434 = (1.0f + _S432) / (1.0f - _S432);
    float3  _S435 = make_float3 (1.0f);
    float3  _S436 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  scale_1;
    if(sheen_profile_0.on)
    {
        float _S437 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S438 = make_float3 (1.0f) - material_9.sheen * make_float3 (_S437);
        float _S439 = rgb_to_greyscale(material_9.sheen);
        float _S440 = _S439 * _S437;
        float3  _S441 = material_9.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S440;
        sheen_1 = _S441;
        scale_1 = _S438;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S436;
        scale_1 = _S435;
    }
    float _S442 = (F32_abs((material_9.toon.x)));
    bool _S443 = _S442 > 0.0f;
    float toon_component_0;
    float3  toon_1;
    if(_S443)
    {
        float _S444 = (F32_min((_S442), (1.0f)));
        float3  scale_2 = scale_1 * make_float3 (1.0f - _S444);
        float _S445 = rgb_to_greyscale(material_9.albedo);
        float _S446 = _S444 * _S445;
        float3  _S447 = make_float3 (_S444) * material_9.albedo;
        toon_component_0 = _S446;
        toon_1 = _S447;
        scale_1 = scale_2;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S436;
    }
    bool _S448 = (material_9.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S448)
    {
        float _S449 = frame_3.alphas.x;
        float _S450 = (F32_sqrt(((F32_min((_S449), (frame_3.alphas.y))))));
        bool _S451 = _S449 > 0.0f;
        float _S452 = _slang_select(_S451, _S450,material_9.roughness);
        float _S453 = _S452 * _S452;
        float _S454 = (F32_pow((_S453), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S453) / (1.0f + 1.28094995021820068f * _S453);
        bool _S455 = _S453 > 0.0f;
        float _S456 = _slang_select(_S455, _S454,0.0f);
        float _S457 = clamp_0(dot_0(n_i_4, v_6), 0.0f, 1.0f);
        float _S458 = _S453 * _S452;
        float _S459 = (F32_min((1.00064504146575928f - _S452 * (0.00375499995425344f + _S457 * (-0.04133399948477745f + _S457 * (-0.90938502550125122f + _S457 * 0.35275399684906006f))) - _S453 * (0.27602800726890564f + _S457 * (1.27023398876190186f + _S457 * 0.04740000143647194f)) - _S458 * (0.31452900171279907f - _S457 * 0.34830701351165771f) + _S458 * _S452 * 0.27229699492454529f), (1.0f)));
        float3  _S460 = make_float3 (1.0f) - material_9.albedo;
        float3  _S461 = clamp_1(material_9.albedo + _S460 / make_float3 (21.0f) - (make_float3 (1.0f) - material_9.specular_tint) * (material_9.albedo + _S460 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S436, _S435);
        float3  _S462 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - _S461 * make_float3 (_S456)), make_float3 (1.0f / (F32_max((_S459), (0.0000152587890625f)))));
        rebounce_0 = _S462;
    }
    else
    {
        rebounce_0 = _S435;
    }
    float _S463 = dot_0(h_1, v_6);
    float _S464 = (F32_abs((_S463)));
    bool _S465 = eta_i_2 > eta_o_1;
    float _S466 = _slang_select(_S465, _S434,1.0f);
    float _S467 = _slang_select(_S465, 1.0f,_S434);
    float _S468 = fresnel(_S464, _S466, _S467);
    float _S469 = eta_i_2 * eta_i_2;
    float _S470 = eta_o_1 * eta_o_1;
    bool _S471 = (_S469 * (1.0f - _S463 * _S463)) >= _S470;
    float3  _S472 = material_9.specular_tint * make_float3 (_S433);
    float3  _S473 = make_float3 (1.0f) - _S472;
    float _S474 = 1.0f - _S433;
    float3  _S475 = _S472 + _S473 * make_float3 (_S468 - _S433) / make_float3 (_S474);
    float3  _S476 = _slang_select(_S471, _S435,_S475);
    bool _S477 = (material_9.transmission) > 0.0f;
    bool _S478;
    if(_S477)
    {
        _S478 = !_S471;
    }
    else
    {
        _S478 = false;
    }
    float3  refracted_4;
    if(_S478)
    {
        float _S479 = eta_i_2 / eta_o_1;
        float3  _S480 = refract_0(in_dir_3, h_1, _S479);
        float3  _S481 = ((((_S480)) * make_float3(rnorm3df(((_S480)).x, ((_S480)).y, ((_S480)).z))));
        refracted_4 = _S481;
    }
    else
    {
        refracted_4 = _S436;
    }
    float _S482 = 1.0f - material_9.metallic;
    float _S483 = (1.0f - material_9.transmission) * _S482;
    bool _S484 = _S483 > 0.0f;
    float G1_l_2;
    if(_S484)
    {
        float _S485 = material_9.roughness;
        float _S486 = maskingG1(reflect_0(in_dir_3, h_1), n_i_4, 1.0f, _S485 * _S485, frame_3);
        G1_l_2 = _S486;
    }
    else
    {
        G1_l_2 = 0.0f;
    }
    HalfTerms_0 _S487 = HalfTerms_x24init_0(_S463, refracted_4, _S476, G1_l_2);
    CoatLayer_0 _S488 = CoatLayer_x24init_0(_S436, _S435, _S435);
    bool _S489 = (dot_0(coat_h_2, coat_h_2)) > 0.0f;
    CoatLayer_0 layer_0;
    if(_S489)
    {
        float _S490 = coatFresnel(in_dir_3, v_6, coat_h_2, coat_frame_3, eta_i_2, _S465);
        float _S491 = material_9.coat * _S490;
        float3  _S492 = material_9.coat_tint;
        float3  _S493 = _S492 * _S492;
        float3  _S494 = _slang_select(_S465, _S493,_S435);
        float3  _S495 = make_float3 (_S491) * _S494;
        float _S496 = 1.0f - _S490;
        bool _S497 = !_S465;
        float3  _S498 = _slang_select(_S497, coat_series_0,_S435);
        float3  _S499 = mix_0(_S435, make_float3 (_S496) * _S498, material_9.coat);
        float3  _S500 = mix_0(_S435, make_float3 (_S496) * material_9.coat_tint, material_9.coat);
        CoatLayer_0 _S501 = CoatLayer_x24init_0(_S495, _S499, _S500);
        layer_0 = _S501;
    }
    else
    {
        layer_0 = _S488;
    }
    float3  _S502 = scale_1 * layer_0.coat_0;
    float _S503 = rgb_to_greyscale(_S502);
    float3  F_metal_0;
    if(_S448)
    {
        float _S504 = (F32_min(((F32_abs((_S487.v_dot_h_0)))), (1.0f)));
        float _S505 = 1.0f - _S504;
        float _S506 = _S505 * _S505;
        float3  _S507 = make_float3 (1.0f) - material_9.albedo;
        float3  _S508 = material_9.albedo + _S507 * make_float3 (0.46266436576843262f);
        float3  _S509 = clamp_1(material_9.albedo + _S507 * make_float3 (_S506) * make_float3 (_S506) * make_float3 (_S505) - (make_float3 (1.0f) - material_9.specular_tint) * _S508 * make_float3 (_S504) * make_float3 (_S506) * make_float3 (_S506) * make_float3 (_S506) * make_float3 (17.65138435363769531f), _S436, _S435);
        F_metal_0 = _S509;
    }
    else
    {
        F_metal_0 = _S436;
    }
    float3  _S510 = mix_0(_S487.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
    CoatLayer_0 _S511 = layer_0;
    float3  F_1 = _S510 * scale_1 * layer_0.up_0;
    float _S512 = rgb_to_greyscale(F_1);
    float3  _S513 = make_float3 (_S483) * (make_float3 (1.0f) - _S487.F_dielectric_0 * make_float3 (_S487.G1_l_0)) * scale_1;
    float3  _S514 = _S513 * _S511.up_0;
    float _S515 = material_9.transmission * _S482;
    float3  _S516 = make_float3 (_S515) * (make_float3 (1.0f) - _S487.F_dielectric_0) * scale_1;
    CoatLayer_0 _S517 = layer_0;
    float3  _S518 = _S516 * layer_0.through_0;
    float _S519 = (F32_max((_S512), (0.0f)));
    float _S520 = rgb_to_greyscale(_S514);
    float _S521 = (F32_max((_S520), (0.0f)));
    float _S522 = rgb_to_greyscale(_S518);
    float _S523 = length_0(_S487.refracted_1);
    float _S524 = sign_0(_S523);
    float _S525 = (F32_max((_S522 * _S524), (0.0f)));
    float _S526 = _S519 + _S521 + _S525 + toon_component_0 + _S503;
    float _S527 = (F32_min((sheen_component_0), (1.0f)));
    bool _S528 = sheen_component_0 > 0.0f;
    if(_S528)
    {
        _S478 = !(_S526 > 0.0f);
    }
    else
    {
        _S478 = false;
    }
    float _S529 = _slang_select(_S478, 1.0f,_S527);
    float _S530 = (1.0f - _S529) / (F32_max((_S526), (0.0000152587890625f)));
    float _S531 = _S521 * _S530;
    float _S532 = _S519 * _S530;
    float _S533 = _S525 * _S530;
    Weights _S534 = Weights_x24init_0(_S487.v_dot_h_0, _S487.refracted_1, F_1, 1.0f, _S514, _S518, _S531, _S532, _S533, _S529, toon_component_0 * _S530, sheen_1, toon_1, _S502, _S503 * _S530, 0.0f);
    bool _S535 = any_0(ggx_n_0 != h_1);
    Weights leaving_0;
    if(_S535)
    {
        float _S536 = dot_0(ggx_n_0, v_6);
        float _S537 = (F32_abs((_S536)));
        float _S538 = _slang_select(_S465, _S434,1.0f);
        float _S539 = _slang_select(_S465, 1.0f,_S434);
        float _S540 = fresnel(_S537, _S538, _S539);
        bool _S541 = (_S469 * (1.0f - _S536 * _S536)) >= _S470;
        float3  _S542 = _S472 + _S473 * make_float3 (_S540 - _S433) / make_float3 (_S474);
        float3  _S543 = _slang_select(_S541, _S435,_S542);
        if(_S477)
        {
            _S478 = !_S541;
        }
        else
        {
            _S478 = false;
        }
        if(_S478)
        {
            float _S544 = eta_i_2 / eta_o_1;
            float3  _S545 = refract_0(in_dir_3, ggx_n_0, _S544);
            float3  _S546 = ((((_S545)) * make_float3(rnorm3df(((_S545)).x, ((_S545)).y, ((_S545)).z))));
            refracted_4 = _S546;
        }
        else
        {
            refracted_4 = _S436;
        }
        if(_S484)
        {
            float _S547 = material_9.roughness;
            float _S548 = maskingG1(reflect_0(in_dir_3, ggx_n_0), n_i_4, 1.0f, _S547 * _S547, frame_3);
            G1_l_2 = _S548;
        }
        else
        {
            G1_l_2 = 0.0f;
        }
        HalfTerms_0 _S549 = HalfTerms_x24init_0(_S536, refracted_4, _S543, G1_l_2);
        float _S550 = rgb_to_greyscale(_S502);
        if(_S448)
        {
            float _S551 = (F32_min(((F32_abs((_S549.v_dot_h_0)))), (1.0f)));
            float _S552 = 1.0f - _S551;
            float _S553 = _S552 * _S552;
            float3  _S554 = make_float3 (1.0f) - material_9.albedo;
            float3  _S555 = material_9.albedo + _S554 * make_float3 (0.46266436576843262f);
            float3  _S556 = clamp_1(material_9.albedo + _S554 * make_float3 (_S553) * make_float3 (_S553) * make_float3 (_S552) - (make_float3 (1.0f) - material_9.specular_tint) * _S555 * make_float3 (_S551) * make_float3 (_S553) * make_float3 (_S553) * make_float3 (_S553) * make_float3 (17.65138435363769531f), _S436, _S435);
            F_metal_0 = _S556;
        }
        else
        {
            F_metal_0 = _S436;
        }
        float3  _S557 = mix_0(_S549.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
        float3  F_2 = _S557 * scale_1 * _S511.up_0;
        float _S558 = rgb_to_greyscale(F_2);
        float3  _S559 = make_float3 (_S483) * (make_float3 (1.0f) - _S549.F_dielectric_0 * make_float3 (_S549.G1_l_0)) * scale_1 * _S511.up_0;
        float3  _S560 = make_float3 (_S515) * (make_float3 (1.0f) - _S549.F_dielectric_0) * scale_1 * _S517.through_0;
        float _S561 = (F32_max((_S558), (0.0f)));
        float _S562 = rgb_to_greyscale(_S559);
        float _S563 = (F32_max((_S562), (0.0f)));
        float _S564 = rgb_to_greyscale(_S560);
        float _S565 = sign_0(length_0(_S549.refracted_1));
        float _S566 = (F32_max((_S564 * _S565), (0.0f)));
        float _S567 = _S561 + _S563 + _S566 + toon_component_0 + _S550;
        if(_S528)
        {
            _S478 = !(_S567 > 0.0f);
        }
        else
        {
            _S478 = false;
        }
        float _S568 = _slang_select(_S478, 1.0f,_S527);
        float _S569 = (1.0f - _S568) / (F32_max((_S567), (0.0000152587890625f)));
        float _S570 = _S563 * _S569;
        float _S571 = _S561 * _S569;
        float _S572 = _S566 * _S569;
        Weights _S573 = Weights_x24init_0(_S549.v_dot_h_0, _S549.refracted_1, F_2, 1.0f, _S559, _S560, _S570, _S571, _S572, _S568, toon_component_0 * _S569, sheen_1, toon_1, _S502, _S550 * _S569, 0.0f);
        leaving_0 = _S573;
    }
    else
    {
        leaving_0 = _S534;
    }
    bool _S574 = any_0(coat_n_0 != coat_h_2);
    if(_S574)
    {
        _S478 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
    }
    else
    {
        _S478 = false;
    }
    Weights coated_0;
    if(_S478)
    {
        bool _S575 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
        if(_S575)
        {
            float _S576 = coatFresnel(in_dir_3, v_6, coat_n_0, coat_frame_3, eta_i_2, _S465);
            float _S577 = material_9.coat * _S576;
            float3  _S578 = material_9.coat_tint;
            float3  _S579 = _S578 * _S578;
            float3  _S580 = _slang_select(_S465, _S579,_S435);
            float3  _S581 = make_float3 (_S577) * _S580;
            float _S582 = 1.0f - _S576;
            bool _S583 = !_S465;
            float3  _S584 = _slang_select(_S583, coat_series_0,_S435);
            float3  _S585 = mix_0(_S435, make_float3 (_S582) * _S584, material_9.coat);
            float3  _S586 = mix_0(_S435, make_float3 (_S582) * material_9.coat_tint, material_9.coat);
            CoatLayer_0 _S587 = CoatLayer_x24init_0(_S581, _S585, _S586);
            layer_0 = _S587;
        }
        else
        {
            layer_0 = _S488;
        }
        float3  _S588 = scale_1 * layer_0.coat_0;
        float _S589 = rgb_to_greyscale(_S588);
        if(_S448)
        {
            float _S590 = (F32_min(((F32_abs((_S487.v_dot_h_0)))), (1.0f)));
            float _S591 = 1.0f - _S590;
            float _S592 = _S591 * _S591;
            float3  _S593 = make_float3 (1.0f) - material_9.albedo;
            float3  _S594 = material_9.albedo + _S593 * make_float3 (0.46266436576843262f);
            float3  _S595 = clamp_1(material_9.albedo + _S593 * make_float3 (_S592) * make_float3 (_S592) * make_float3 (_S591) - (make_float3 (1.0f) - material_9.specular_tint) * _S594 * make_float3 (_S590) * make_float3 (_S592) * make_float3 (_S592) * make_float3 (_S592) * make_float3 (17.65138435363769531f), _S436, _S435);
            F_metal_0 = _S595;
        }
        else
        {
            F_metal_0 = _S436;
        }
        float3  _S596 = mix_0(_S487.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
        CoatLayer_0 _S597 = layer_0;
        float3  F_3 = _S596 * scale_1 * layer_0.up_0;
        float _S598 = rgb_to_greyscale(F_3);
        float3  _S599 = _S513 * _S597.up_0;
        float3  _S600 = _S516 * layer_0.through_0;
        float _S601 = (F32_max((_S598), (0.0f)));
        float _S602 = rgb_to_greyscale(_S599);
        float _S603 = (F32_max((_S602), (0.0f)));
        float _S604 = rgb_to_greyscale(_S600);
        float _S605 = sign_0(_S523);
        float _S606 = (F32_max((_S604 * _S605), (0.0f)));
        float _S607 = _S601 + _S603 + _S606 + toon_component_0 + _S589;
        if(_S528)
        {
            _S478 = !(_S607 > 0.0f);
        }
        else
        {
            _S478 = false;
        }
        float _S608 = _slang_select(_S478, 1.0f,_S527);
        float _S609 = (1.0f - _S608) / (F32_max((_S607), (0.0000152587890625f)));
        float _S610 = _S603 * _S609;
        float _S611 = _S601 * _S609;
        float _S612 = _S606 * _S609;
        Weights _S613 = Weights_x24init_0(_S487.v_dot_h_0, _S487.refracted_1, F_3, 1.0f, _S599, _S600, _S610, _S611, _S612, _S608, toon_component_0 * _S609, sheen_1, toon_1, _S588, _S589 * _S609, 0.0f);
        coated_0 = _S613;
    }
    else
    {
        coated_0 = _S534;
    }
    float _S614 = translucentShare(material_9);
    return Weights_x24init_0(leaving_0.v_dot_h, leaving_0.refracted, leaving_0.F, leaving_0.reflect_weight, _S534.diffuse_weight, leaving_0.refract_weight, _S534.p_diffuse, leaving_0.p_reflect, leaving_0.p_refract, _S534.p_sheen_velvet, _S534.p_toon, sheen_1, toon_1, coated_0.coat, coated_0.p_coat, _S614);
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_10, Weights w_2)
{
    float _S615 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S616 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S617 = 1.0f - w_2.translucent_share;
    bool _S618 = n_i_dot_l_0 < 0.0f;
    float _S619 = _slang_select(_S618, w_2.translucent_share,_S617);
    float _S620 = _S616 * _S619;
    bool _S621 = (w_2.translucent_share) > 0.0f;
    float _S622 = _slang_select(_S621, _S620,_S615);
    bool _S623 = n_i_dot_v_0 > 0.0f;
    float _S624 = _slang_select(_S623, _S622,0.0f);
    return _S624;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_1, float3  n_i_5, BSDFMaterial material_11, Weights w_3)
{
    bool _S625 = (dot_0(n_i_5, l_1)) < 0.0f;
    float3  _S626 = _slang_select(_S625, material_11.translucent,material_11.albedo);
    float _S627 = 1.0f - w_3.translucent_share;
    float _S628 = _slang_select(_S625, w_3.translucent_share,_S627);
    float3  _S629 = _S626 / make_float3 (_S628);
    bool _S630 = (w_3.translucent_share) > 0.0f;
    float3  _S631 = _slang_select(_S630, _S629,material_11.albedo);
    return w_3.diffuse_weight * _S631 / make_float3 (w_3.p_diffuse);
}

__device__ float anisotropicD(float3  h_2, float2  alphas_3)
{
    float _S632 = alphas_3.x;
    float _S633 = h_2.x / _S632;
    float _S634 = alphas_3.y;
    float _S635 = h_2.y / _S634;
    float _S636 = h_2.z;
    float _S637 = _S633 * _S633 + _S635 * _S635 + _S636 * _S636;
    return 1.0f / (F32_max((3.14159274101257324f * _S632 * _S634 * _S637 * _S637), (1.17549435082228751e-38f)));
}

__device__ float trowbridgeReitz(float alpha_5, float n_dot_h_0)
{
    float _S638 = alpha_5 * alpha_5;
    float _S639 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S638 * n_dot_h_0 * n_dot_h_0;
    return _S638 / (F32_max((3.14159274101257324f * _S639 * _S639), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_7, float3  h_3, float3  n_i_6, float n_i_dot_v_1, float alpha_6, AnisotropicFrame frame_4, float v_dot_h_3)
{
    float _S640 = dot_0(n_i_6, h_3);
    bool _S641 = (frame_4.alphas.x) > 0.0f;
    bool _S642;
    if(_S641)
    {
        float3  _S643 = anisotropicLocal(v_7, frame_4.tangent, n_i_6);
        float _S644 = anisotropicG1(_S643, frame_4.alphas);
        float3  _S645 = anisotropicLocal(h_3, frame_4.tangent, n_i_6);
        float _S646 = anisotropicD(_S645, frame_4.alphas);
        float _S647 = _S644 * _S646;
        float _S648 = _S647 * v_dot_h_3 / n_i_dot_v_1;
        bool _S649 = v_dot_h_3 > 0.0f;
        if(_S649)
        {
            _S642 = _S640 > 0.0f;
        }
        else
        {
            _S642 = false;
        }
        if(_S642)
        {
            _S642 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S642 = false;
        }
        float _S650 = _slang_select(_S642, _S648,0.0f);
        return _S650;
    }
    float _S651 = smithG1(alpha_6, n_i_dot_v_1);
    float _S652 = _S651 * v_dot_h_3;
    float _S653 = trowbridgeReitz(alpha_6, _S640);
    float _S654 = _S652 * _S653 / n_i_dot_v_1;
    bool _S655 = alpha_6 > 0.0f;
    if(_S655)
    {
        _S642 = v_dot_h_3 > 0.0f;
    }
    else
    {
        _S642 = false;
    }
    if(_S642)
    {
        _S642 = _S640 > 0.0f;
    }
    else
    {
        _S642 = false;
    }
    if(_S642)
    {
        _S642 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S642 = false;
    }
    float _S656 = _slang_select(_S642, _S654,0.0f);
    return _S656;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_0, Weights w_4, float eta_i_3, float eta_o_2)
{
    float _S657 = eta_i_3 * w_4.v_dot_h + eta_o_2 * l_dot_h_0;
    float _S658 = w_4.p_refract * pdf_h_0 * eta_o_2 * eta_o_2 * (F32_abs((l_dot_h_0))) / (_S657 * _S657);
    bool _S659 = eta_i_3 != eta_o_2;
    bool _S660;
    if(_S659)
    {
        _S660 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S660 = false;
    }
    float _S661 = _slang_select(_S660, _S658,0.0f);
    return _S661;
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
    bool _S662 = (material_12.ior) == 1.0f;
    float _S663 = _slang_select(_S662, 1.0f,G1_l_3);
    return w_5.refract_weight * make_float3 (_S663) * sqrt_0(material_12.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_1, Weights w_6)
{
    float _S664 = w_6.p_reflect * pdf_h_1 / (4.0f * w_6.v_dot_h);
    bool _S665 = pdf_h_1 > 0.0f;
    float _S666 = _slang_select(_S665, _S664,0.0f);
    return _S666;
}

__device__ __forceinline__ float3  reflectBSDF(float G1_l_4, Weights w_7)
{
    float3  _S667 = make_float3 (0.0f);
    float3  _S668 = make_float3 (w_7.reflect_weight * G1_l_4) * w_7.F / make_float3 (w_7.p_reflect);
    bool _S669 = (w_7.p_reflect) > 0.0f;
    float3  _S670 = _slang_select(_S669, _S668,_S667);
    return _S670;
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_8)
{
    float _S671 = w_8.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S672 = n_i_dot_l_1 > 0.0f;
    bool _S673;
    if(_S672)
    {
        _S673 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S673 = false;
    }
    float _S674 = _slang_select(_S673, _S671,0.0f);
    return _S674;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_8, float3  h_4, float3  n_i_7, BSDFMaterial material_13, Weights w_9)
{
    float _S675 = dot_0(n_i_7, h_4);
    float _S676 = (F32_max((dot_0(n_i_7, l_2)), (0.0f)));
    float _S677 = (F32_max((dot_0(n_i_7, v_8)), (0.0f)));
    bool _S678 = (material_13.velvet) > 0.0f;
    float f_0;
    if(_S678)
    {
        float _S679 = (F32_max((material_13.sheen_roughness), (0.00999999977648258f)));
        float _S680 = _S679 * _S679;
        float _S681 = (F32_max((1.0f - _S675 * _S675), (0.0000152587890625f)));
        float _S682 = (F32_exp((- _S675 * _S675 / (_S681 * _S680)))) / (3.14159274101257324f * _S680 * _S681 * _S681) * (F32_min((1.0f), (2.0f * _S675 * (F32_min((_S676), (_S677))) / (F32_max(((F32_abs((dot_0(h_4, v_8))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S676 * _S677), (0.0000152587890625f)));
        f_0 = _S682;
    }
    else
    {
        float _S683 = 1.0f / (F32_max((material_13.sheen_roughness), (0.05000000074505806f)));
        float _S684 = (2.0f + _S683) * (F32_pow(((F32_max((1.0f - _S675 * _S675), (0.0f)))), (0.5f * _S683))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S676 + _S677 - _S676 * _S677)), (0.0000152587890625f)));
        f_0 = _S684;
    }
    return w_9.sheen * make_float3 (f_0 * _S676 * 2.0f * 3.14159274101257324f / w_9.p_sheen_velvet);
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
    float _S685 = (F32_max((1.0f - (t_4 - a_3) / (F32_max((s_0), (0.0000152587890625f)))), (0.0f)));
    bool _S686 = t_4 < a_3;
    float _S687 = _slang_select(_S686, 1.0f,_S685);
    return _S687;
}

__device__ __forceinline__ float toonIntegral(float t_5, float a_4, float s_1, bool glossy_0)
{
    float _S688 = (F32_min((t_5), (a_4)));
    float _S689 = (F32_sin((_S688)));
    float _S690 = _S689 * _S689 / 2.0f;
    float _S691 = 1.0f - (F32_cos((_S688)));
    float _S692 = _slang_select(glossy_0, _S691,_S690);
    bool _S693 = t_5 > a_4;
    bool _S694;
    if(_S693)
    {
        _S694 = s_1 > 0.0f;
    }
    else
    {
        _S694 = false;
    }
    float integral_0;
    if(_S694)
    {
        if(glossy_0)
        {
            float _S695 = (F32_cos((a_4)));
            float _S696 = (F32_cos((t_5)));
            float integral_1 = _S692 + ((1.0f + a_4 / s_1) * (_S695 - _S696) - ((F32_sin((t_5))) - t_5 * _S696 - ((F32_sin((a_4))) - a_4 * _S695)) / s_1);
            integral_0 = integral_1;
        }
        else
        {
            float _S697 = 2.0f * a_4;
            float _S698 = (F32_cos((_S697)));
            float _S699 = 2.0f * t_5;
            float _S700 = (F32_cos((_S699)));
            float integral_2 = _S692 + ((1.0f + a_4 / s_1) * (_S698 - _S700) / 4.0f - ((F32_sin((_S699))) / 8.0f - t_5 * _S700 / 4.0f - ((F32_sin((_S697))) / 8.0f - a_4 * _S698 / 4.0f)) / s_1);
            integral_0 = integral_2;
        }
    }
    else
    {
        integral_0 = _S692;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_5, float s_2, float b_0, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S701;
    (&_S701)->glossy = glossy_1;
    (&_S701)->a = a_5;
    (&_S701)->s = s_2;
    (&_S701)->b = b_0;
    (&_S701)->norm = norm_0;
    (&_S701)->view = view_0;
    (&_S701)->axis = axis_0;
    return _S701;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_9, float3  n_i_8, BSDFMaterial material_14)
{
    float _S702 = material_14.toon.x;
    bool _S703 = _S702 < 0.0f;
    float _S704 = clamp_0(material_14.toon.y / _S702, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S705 = clamp_0(material_14.toon.z / _S702, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S706 = (F32_min((_S704 + _S705), (1.57079637050628662f)));
    float _S707 = dot_0(n_i_8, v_9);
    float _S708 = toonP((F32_acos(((F32_min((_S707), (1.0f)))))), _S704, _S705);
    float3  axis_1;
    if(_S703)
    {
        float3  _S709 = make_float3 (2.0f * _S707) * n_i_8 - v_9;
        float3  _S710 = ((((_S709)) * make_float3(rnorm3df(((_S709)).x, ((_S709)).y, ((_S709)).z))));
        axis_1 = _S710;
    }
    else
    {
        axis_1 = n_i_8;
    }
    float _S711 = toonIntegral(_S706, _S704, _S705, _S703);
    return ToonProfile_x24init_0(_S703, _S704, _S705, _S706, 6.28318548202514648f * _S711, _S708, axis_1);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_9, ToonProfile profile_1, Weights w_10)
{
    float _S712 = dot_0(n_i_9, l_3);
    float _S713 = dot_0(l_3, profile_1.axis);
    float _S714 = _slang_select(profile_1.glossy, _S713,_S712);
    float _S715 = (F32_acos((clamp_0(_S714, -1.0f, 1.0f))));
    float _S716 = toonP(_S715, profile_1.a, profile_1.s);
    float _S717 = w_10.p_toon * _S716;
    float _S718 = _slang_select(profile_1.glossy, 1.0f,_S712);
    float _S719 = _S717 * _S718 / profile_1.norm;
    bool _S720;
    if(profile_1.glossy)
    {
        _S720 = true;
    }
    else
    {
        _S720 = _S712 > 0.0f;
    }
    float _S721 = _slang_select(_S720, _S719,0.0f);
    return _S721;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_10, ToonProfile profile_2, Weights w_11)
{
    float _S722 = (F32_max((dot_0(n_i_10, l_4)), (0.0f)));
    float _S723 = _slang_select(profile_2.glossy, _S722,profile_2.view);
    return w_11.toon * make_float3 (_S723) / make_float3 (w_11.p_toon);
}

__device__ __forceinline__ float coatPDF(float3  v_10, float3  coat_h_3, CoatFrame coat_frame_4, Weights w_12)
{
    bool _S724 = !((coat_frame_4.alpha) > 0.0f);
    if(_S724)
    {
        return 0.0f;
    }
    float _S725 = dot_0(coat_frame_4.normal, v_10);
    float _S726 = smithG1(coat_frame_4.alpha, _S725);
    float _S727 = trowbridgeReitz(coat_frame_4.alpha, dot_0(coat_frame_4.normal, coat_h_3));
    return w_12.p_coat * (_S726 * _S727 / (4.0f * _S725));
}

__device__ __forceinline__ float3  coatBSDF(Weights w_13)
{
    return w_13.coat / make_float3 (w_13.p_coat);
}

__device__ __forceinline__ void BSDF(float3  in_dir_4, float3  out_dir_1, float3  n_9, BSDFMaterial material_15, float eta_i_4, float eta_o_3, bool refracted_5, Facets facets_0, FixedArray<float3 , 6>  * throughputs_0, FixedArray<float, 6>  * pdfs_0)
{
    float3  _S728 = negate_0(in_dir_4);
    float _S729 = dot_0(n_9, _S728);
    float _S730 = sign_0(_S729);
    float3  _S731 = n_9 * make_float3 (_S730);
    float _S732 = dot_0(_S731, out_dir_1);
    float _S733 = material_15.roughness;
    float _S734 = _S733 * _S733;
    AnisotropicFrame _S735 = anisotropicFrame(material_15, _S731);
    SheenProfile _S736 = sheenProfile(_S728, _S731, material_15);
    CoatFrame _S737 = coatFrame(material_15, _S731);
    float3  _S738 = coatSeries(_S737, material_15);
    float _S739 = rgb_to_greyscale(material_15.translucent);
    bool _S740 = _S739 > 0.0f;
    bool _S741 = (dot_0(n_9, out_dir_1) * _S729) < 0.0f;
    bool _S742 = (F32_abs((material_15.toon.x))) > 0.0f;
    float3  _S743 = facets_0.coat_h;
    bool _S744 = (dot_0(_S743, _S743)) > 0.0f;
    bool _S745;
    if(_S740)
    {
        _S745 = _S741;
    }
    else
    {
        _S745 = false;
    }
    bool _S746 = _S745 == refracted_5;
    bool _S747 = !refracted_5;
    if(_S747)
    {
        _S745 = _S742;
    }
    else
    {
        _S745 = false;
    }
    bool _S748;
    if(_S747)
    {
        _S748 = _S744;
    }
    else
    {
        _S748 = false;
    }
    float3  _S749 = make_float3 (0.0f);
    float3  ggx_n_1;
    if(refracted_5)
    {
        float3  _S750 = negate_0(make_float3 (eta_i_4) * _S728 + make_float3 (eta_o_3) * out_dir_1);
        float3  _S751 = ((((_S750)) * make_float3(rnorm3df(((_S750)).x, ((_S750)).y, ((_S750)).z))));
        float _S752 = sign_0(dot_0(_S751, _S731));
        float3  _S753 = _S751 * make_float3 (_S752);
        ggx_n_1 = _S753;
    }
    else
    {
        float3  _S754 = reflectedHalf(in_dir_4, out_dir_1);
        ggx_n_1 = _S754;
    }
    float3  _S755 = _slang_select(_S748, ggx_n_1,_S749);
    Weights _S756 = lobeWeights(in_dir_4, _S728, _S731, facets_0.h, facets_0.coat_h, ggx_n_1, _S755, _S735, _S736, _S737, _S738, material_15, eta_i_4, eta_o_3);
    FixedArray<float3 , 6>  _S757 = { { _S749, _S749, _S749, _S749, _S749, _S749 } };
    (*throughputs_0)[int(0)] = _S749;
    (*throughputs_0)[int(1)] = _S749;
    (*throughputs_0)[int(2)] = _S749;
    (*throughputs_0)[int(3)] = _S749;
    (*throughputs_0)[int(4)] = _S749;
    (*throughputs_0)[int(5)] = _S749;
    FixedArray<float, 6>  _S758 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
    (*pdfs_0)[int(0)] = 0.0f;
    (*pdfs_0)[int(1)] = 0.0f;
    (*pdfs_0)[int(2)] = 0.0f;
    (*pdfs_0)[int(3)] = 0.0f;
    (*pdfs_0)[int(4)] = 0.0f;
    (*pdfs_0)[int(5)] = 0.0f;
    bool _S759;
    if(_S746)
    {
        _S759 = (_S756.p_diffuse) > 0.0f;
    }
    else
    {
        _S759 = false;
    }
    if(_S759)
    {
        float _S760 = diffusePDF(_S732, (F32_abs((_S729))), material_15, _S756);
        (*pdfs_0)[int(0)] = _S760;
        float3  _S761 = diffuseBSDF(out_dir_1, _S731, material_15, _S756);
        (*throughputs_0)[int(0)] = _S761;
    }
    float _S762 = _slang_select(refracted_5, _S756.p_refract,_S756.p_reflect);
    bool _S763 = _S762 > 0.0f;
    if(_S763)
    {
        float _S764 = vndfPDF(_S728, ggx_n_1, _S731, (F32_abs((_S729))), _S734, _S735, _S756.v_dot_h);
        if(refracted_5)
        {
            float _S765 = refractPDF(dot_0(out_dir_1, ggx_n_1), _S764, _S756, eta_i_4, eta_o_3);
            (*pdfs_0)[int(1)] = _S765;
            float _S766 = maskingG1(out_dir_1, _S731, -1.0f, _S734, _S735);
            float3  _S767 = refractBSDF(_S766, material_15, _S756);
            (*throughputs_0)[int(1)] = _S767;
        }
        else
        {
            float _S768 = reflectPDF(_S764, _S756);
            (*pdfs_0)[int(2)] = _S768;
            float _S769 = maskingG1(out_dir_1, _S731, 1.0f, _S734, _S735);
            float3  _S770 = reflectBSDF(_S769, _S756);
            (*throughputs_0)[int(2)] = _S770;
        }
    }
    if(_S747)
    {
        _S759 = (_S756.p_sheen_velvet) > 0.0f;
    }
    else
    {
        _S759 = false;
    }
    if(_S759)
    {
        float _S771 = sheenVelvetPDF(_S732, (F32_abs((_S729))), _S756);
        (*pdfs_0)[int(3)] = _S771;
        float3  _S772 = sheenVelvetBSDF(out_dir_1, _S728, ggx_n_1, _S731, material_15, _S756);
        (*throughputs_0)[int(3)] = _S772;
    }
    if(_S745)
    {
        _S745 = (_S756.p_toon) > 0.0f;
    }
    else
    {
        _S745 = false;
    }
    if(_S745)
    {
        ToonProfile _S773 = toonProfile(_S728, _S731, material_15);
        float _S774 = toonPDF(out_dir_1, _S731, _S773, _S756);
        (*pdfs_0)[int(4)] = _S774;
        float3  _S775 = toonBSDF(out_dir_1, _S731, _S773, _S756);
        (*throughputs_0)[int(4)] = _S775;
    }
    if(_S748)
    {
        _S745 = (_S756.p_coat) > 0.0f;
    }
    else
    {
        _S745 = false;
    }
    if(_S745)
    {
        float _S776 = coatPDF(_S728, _S755, _S737, _S756);
        (*pdfs_0)[int(5)] = _S776;
        float3  _S777 = coatBSDF(_S756);
        (*throughputs_0)[int(5)] = _S777;
    }
    return;
}

__device__ uint droppedLobes(uint mask_0, BSDFMaterial material_16)
{
    uint _S778 = mask_0 & 4294967293U;
    bool _S779 = (material_16.ior) == 1.0f;
    uint _S780 = _slang_select(_S779, _S778,mask_0);
    return _S780;
}

static __device__ __noinline__ float3  skyColor_0(float3  dir_7, FixedArray<float3 , 6>  * terms_0, FixedArray<float, 6>  * pdfs_1, uint depth_1)
{
    float3  _S781 = make_float3 (0.0f);
    bool shaded_0 = false;
    float3  world_1 = _S781;
    uint i_9 = 0U;
    float3  color_1 = _S781;
    for(;;)
    {
        if(i_9 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S782 = ((*pdfs_1)[i_9]) > 0.0f;
        if(_S782)
        {
            bool _S783 = (fcptWorldReadsPath());
            bool _S784;
            if(_S783)
            {
                _S784 = true;
            }
            else
            {
                _S784 = !shaded_0;
            }
            bool shaded_1;
            float3  world_2;
            if(_S784)
            {
                bool _S785 = i_9 == 5U;
                uint _S786 = _slang_select(_S785, 5U,i_9);
                bool _S787 = i_9 == 4U;
                uint _S788 = _slang_select(_S787, 6U,_S786);
                bool _S789 = i_9 == 3U;
                uint _S790 = _slang_select(_S789, 4U,_S788);
                float3  _S791 = (fcptEnvMapSample((dir_7), (depth_1), (_S790)));
                world_2 = _S791;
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

static __device__ __noinline__ float3  closuresSky_0(float3  in_dir_5, float3  dir_8, float3  smooth_n_2, float3  geometry_n_1, uint offset_1, uint count_2, float wavelength_3, float blur_1, uint mask_1, float eta_i_5, float eta_o_4, bool is_inside_2, uint random_state_6, float pdf_1, bool competing_0, uint depth_2)
{
    float3  _S792;
    uint i_11;
    float density_0;
    FixedArray<float3 , 6>  terms_1;
    FixedArray<float, 6>  pdfs_2;
    bool _S793 = wrongSide_0(is_inside_2, false, dir_8, geometry_n_1);
    for(;;)
    {
        float3  _S794 = make_float3 (0.0f);
        _S792 = _S794;
        FixedArray<float3 , 6>  _S795 = { { _S794, _S794, _S794, _S794, _S794, _S794 } };
        terms_1[int(0)] = _S794;
        terms_1[int(1)] = _S794;
        terms_1[int(2)] = _S794;
        terms_1[int(3)] = _S794;
        terms_1[int(4)] = _S794;
        terms_1[int(5)] = _S794;
        FixedArray<float, 6>  _S796 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S797 = (fkClosureWeight((offset_1), (k_3)));
            float total_1 = total_0 + _S797;
            uint k_4 = k_3 + 1U;
            k_3 = k_4;
            total_0 = total_1;
        }
        bool _S798 = !(total_0 > 0.0f);
        if(_S798)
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
            BSDFMaterial _S799 = (fkClosureMaterial((offset_1), (k_3)));
            BSDFMaterial _S800 = pathMaterial(_S799, wavelength_3);
            BSDFMaterial _S801 = blurred(_S800, blur_1);
            Facets _S802 = drawFacets(in_dir_5, smooth_n_2, _S801, random_state_6);
            FixedArray<float3 , 6>  throughputs_1;
            FixedArray<float, 6>  lp_0;
            BSDF(in_dir_5, dir_8, smooth_n_2, _S801, eta_i_5, eta_o_4, _S793, _S802, &throughputs_1, &lp_0);
            float _S803 = (fkClosureWeight((offset_1), (k_3)));
            uint _S804 = droppedLobes(mask_1, _S801);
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
                bool _S805 = (lp_0[i_11]) > 0.0f;
                if(_S805)
                {
                    float3  _S806 = make_float3 (_S803) * throughputs_1[i_11] * make_float3 (lp_0[i_11]);
                    bool _S807 = ((_S804 >> i_11) & 1U) == 1U;
                    float3  _S808 = _slang_select(_S807, _S794,_S806);
                    float3  _S809 = terms_1[i_11] + _S808;
                    terms_1[i_11] = _S809;
                    float _S810 = _S803 / total_0 * lp_0[i_11];
                    float _S811 = pdfs_2[i_11] + _S810;
                    pdfs_2[i_11] = _S811;
                    float density_2 = density_0 + _S810;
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
    float3  f_1 = _S792;
    for(;;)
    {
        if(i_11 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S812 = (pdfs_2[i_11]) > 0.0f;
        if(_S812)
        {
            float _S813 = _slang_select(competing_0, density_0,0.0f);
            float3  _S814 = terms_1[i_11] / make_float3 (_S813 + pdf_1);
            terms_1[i_11] = _S814;
            float3  f_2 = f_1 + terms_1[i_11];
            f_1 = f_2;
        }
        uint i_13 = i_11 + 1U;
        i_11 = i_13;
    }
    bool _S815 = (fcptWorldReadsPath());
    bool _S816;
    if(_S815)
    {
        _S816 = !all_0(f_1 == _S792);
    }
    else
    {
        _S816 = false;
    }
    if(_S816)
    {
        FixedArray<float3 , 6>  _S817 = terms_1;
        FixedArray<float, 6>  _S818 = pdfs_2;
        float3  _S819 = skyColor_0(dir_8, &_S817, &_S818, depth_2);
        return _S819;
    }
    return f_1;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_6, float3  dir_9, FKSurface * surface_1, BSDFMaterial * material_17, float2  eta_1, bool is_inside_3, Facets * facets_1, float pdf_2, uint mask_2, bool competing_1, FixedArray<float3 , 6>  * terms_2, FixedArray<float, 6>  * pdfs_3)
{
    bool _S820 = wrongSide_0(is_inside_3, false, dir_9, surface_1->geometry_n);
    BSDF(in_dir_6, dir_9, surface_1->smooth_n, *material_17, eta_1.x, eta_1.y, _S820, *facets_1, terms_2, pdfs_3);
    float3  _S821 = make_float3 (0.0f);
    uint _S822 = droppedLobes(mask_2, *material_17);
    uint i_14 = 0U;
    float3  f_3 = _S821;
    for(;;)
    {
        if(i_14 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S823 = ((*pdfs_3)[i_14]) > 0.0f;
        if(_S823)
        {
            float3  _S824 = (*terms_2)[i_14] * make_float3 ((*pdfs_3)[i_14]);
            float _S825 = (*pdfs_3)[i_14];
            float _S826 = _slang_select(competing_1, _S825,0.0f);
            float3  _S827 = _S824 / make_float3 (_S826 + pdf_2);
            bool _S828 = ((_S822 >> i_14) & 1U) == 1U;
            float3  _S829 = _slang_select(_S828, _S821,_S827);
            (*terms_2)[i_14] = _S829;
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
    uint2  _S830 = (fcptEnvironmentCdfSize());
    uint2  _S831 = make_uint2 (1U, 0U);
    uint2  _S832 = _S830 - _S831;
    float2  _S833 = drawPair(init_random_state_0, 6U);
    float2  _S834 = drawPair(init_random_state_0, 7U);
    uint _S835 = _S832.x;
    uint _S836 = searchCDF_0(make_uint2 (_S835, 0U), make_uint2 (0U, 1U), _S832.y, _S833.x);
    uint _S837 = searchCDF_0(make_uint2 (0U, _S836), _S831, _S835, _S833.y);
    float2  _S838 = make_float2 ((float)_S832.x, (float)_S832.y);
    float2  _S839 = (make_float2 (float(_S837), float(_S836)) + _S834) / _S838 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S840 = _S839.y;
    float _S841 = (F32_sin((_S840)));
    float _S842 = _S839.x;
    float3  _S843 = skyFrame_0(make_float3 (_S841 * (F32_cos((_S842))), (F32_cos((_S840))), _S841 * (F32_sin((_S842)))));
    float _S844 = environmentPdf_0(_S843);
    bool _S845 = !(_S844 > 0.0f);
    if(_S845)
    {
        float3  _S846 = make_float3 (0.0f);
        return SkySample_x24init_0(_S843, _S846, _S846, init_random_state_0);
    }
    uint _S847 = surface_2->closure_count;
    bool _S848 = (surface_2->closure_count) >= 2U;
    float3  seen_1;
    if(_S848)
    {
        float3  _S849 = closuresSky_0(ray_0->unit_direction, _S843, surface_2->smooth_n, surface_2->geometry_n, surface_2->closure_offset, _S847, wavelength_4, blur_2, mask_3, eta_2.x, eta_2.y, is_inside_4, surface_2->random_state, _S844, competing_2, context_2->depth + 1U);
        seen_1 = _S849;
    }
    else
    {
        BSDFMaterial _S850 = pathMaterial(surface_2->material, wavelength_4);
        BSDFMaterial _S851 = _S850;
        FixedArray<float3 , 6>  terms_3;
        FixedArray<float, 6>  pdfs_4;
        float3  _S852 = skyLobes_0(ray_0->unit_direction, _S843, surface_2, &_S851, eta_2, is_inside_4, facets_2, _S844, mask_3, competing_2, &terms_3, &pdfs_4);
        bool _S853 = (fcptWorldReadsPath());
        bool _S854;
        if(_S853)
        {
            _S854 = !all_0(_S852 == make_float3 (0.0f));
        }
        else
        {
            _S854 = false;
        }
        if(_S854)
        {
            uint _S855 = context_2->depth + 1U;
            FixedArray<float3 , 6>  _S856 = terms_3;
            FixedArray<float, 6>  _S857 = pdfs_4;
            float3  _S858 = skyColor_0(_S843, &_S856, &_S857, _S855);
            seen_1 = _S858;
        }
        else
        {
            seen_1 = _S852;
        }
    }
    float3  _S859 = make_float3 (0.0f);
    bool _S860 = all_0(seen_1 == _S859);
    if(_S860)
    {
        return SkySample_x24init_0(_S843, _S859, _S859, init_random_state_0);
    }
    float3  _S861 = skyRadiance_0(ray_0->origin, surface_2, is_inside_4, _S843, context_2, init_random_state_0);
    return SkySample_x24init_0(_S843, _S861, seen_1 * _S861, init_random_state_0);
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
    SampleBSDF _S862 = (fcptConnectHair((surface_3->hair), ((&surface_3->material)->albedo), ((&surface_3->material)->specular_tint), (in_dir_7), (light_1->dir)));
    float3  _S863 = _S862.throughput * make_float3 (_S862.pdf);
    float _S864 = light_1->density;
    float _S865 = 1.0f + _S862.pdf * _S862.pdf / (light_1->density * light_1->density);
    bool _S866;
    if(competing_3)
    {
        _S866 = _S864 > 0.0f;
    }
    else
    {
        _S866 = false;
    }
    float _S867 = _slang_select(_S866, _S865,1.0f);
    return _S863 / make_float3 (_S867) * light_1->radiance;
}

__device__ __noinline__ Random draw(uint address_2, uint variable_2)
{
    uint _S868 = noiseTexel_0(address_2, variable_2);
    bool _S869 = (variable_2 & 2147483648U) != 0U;
    bool _S870 = _S868 == 4294967295U;
    if(_S870)
    {
        uint _S871 = stream(address_2, variable_2 & 2147483647U);
        Random _S872 = pcg(_S871);
        if(_S869)
        {
            Random _S873 = pcg(_S872.state);
            return Random_x24init_0(address_2, _S873.value);
        }
        return Random_x24init_0(address_2, _S872.value);
    }
    uint _S874 = _slang_select(_S869, 16U,0U);
    float _S875 = noiseValue_0(_S868 >> _S874);
    return Random_x24init_0(address_2, _S875);
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_10, float3  radiance_1, float density_3, uint random_state_7)
{
    TreeSample _S876;
    (&_S876)->dir = dir_10;
    (&_S876)->radiance = radiance_1;
    (&_S876)->density = density_3;
    (&_S876)->random_state = random_state_7;
    return _S876;
}

__device__ uint pickChild(LightNode first_2, LightNode second_1, float3  p_11, float3  normal_4, float * pick_0, float * probability_3)
{
    float _S877 = importance(first_2, p_11, normal_4);
    float _S878 = importance(second_1, p_11, normal_4);
    float2  _S879 = make_float2 (_S877, _S878);
    bool _S880 = _S877 == 0.0f;
    bool _S881;
    if(_S880)
    {
        _S881 = _S878 == 0.0f;
    }
    else
    {
        _S881 = false;
    }
    if(_S881)
    {
        return 2U;
    }
    float _S882 = _S877 + _S878;
    bool _S883 = _S878 > 0.0f;
    if(_S883)
    {
        _S881 = (*pick_0 * _S882) >= _S877;
    }
    else
    {
        _S881 = false;
    }
    uint _S884 = uint(_S881);
    float _S885 = (F32_min(((*pick_0 * _S882 - float(_S884) * _S877) / _slang_vector_get_element(_S879, _S884)), (0.99999994039535522f)));
    *pick_0 = _S885;
    float _S886 = *probability_3 * (_slang_vector_get_element(_S879, _S884) / _S882);
    *probability_3 = _S886;
    return _S884;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_12, float u1_0, float u2_0)
{
    float3  _S887 = center_1 - p_12;
    float _S888 = radius_1 * radius_1 / dot_0(_S887, _S887);
    float _S889 = u1_0 * _S888 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S888), (0.0f)))))));
    float _S890 = 2.0f * u1_0;
    bool _S891 = _S888 >= 1.0f;
    float _S892 = _slang_select(_S891, _S890,_S889);
    float _S893 = (F32_sqrt(((F32_max((_S892 * (2.0f - _S892)), (0.0f))))));
    float _S894 = 6.28318548202514648f * u2_0;
    float3  _S895 = make_float3 (_S893 * (F32_cos((_S894))), 1.0f - _S892, _S893 * (F32_sin((_S894))));
    float3  _S896 = ((((_S887)) * make_float3(rnorm3df(((_S887)).x, ((_S887)).y, ((_S887)).z))));
    float3  _S897 = tangentToWorld(_S895, _S896);
    return _S897;
}

__device__ float3  pointLightRadiance(float3  color_3, float intensity_0, float radius_2)
{
    return color_3 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S898 = center_2 - ray_1->origin;
    float3  _S899 = ray_1->unit_direction;
    float _S900 = dot_0(_S898, ray_1->unit_direction);
    float3  _S901 = _S898 - make_float3 (_S900) * _S899;
    float _S902 = dot_0(_S901, _S901);
    float _S903 = radius_3 * radius_3;
    bool _S904 = _S902 > _S903;
    if(_S904)
    {
        return 4.294967296e+09f;
    }
    float _S905 = (F32_sqrt((_S903 - _S902)));
    float _S906 = _S900 - _S905;
    float _S907 = _S900 + _S905;
    bool _S908 = _S906 > 0.0000152587890625f;
    bool _S909;
    if(_S908)
    {
        _S909 = _S906 < max_len_0;
    }
    else
    {
        _S909 = false;
    }
    if(_S909)
    {
        return _S906;
    }
    bool _S910 = _S907 > 0.0000152587890625f;
    if(_S910)
    {
        _S909 = _S907 < max_len_0;
    }
    else
    {
        _S909 = false;
    }
    if(_S909)
    {
        return _S907;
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

static __device__ float4  sphericalTriangle_0(float3  p_13, Matrix<float, 3, 3>  t_6, float2  rand_0)
{
    float3  _S911 = safeNormalize_0(t_6.rows[int(0)] - p_13);
    float3  _S912 = safeNormalize_0(t_6.rows[int(1)] - p_13);
    float3  _S913 = safeNormalize_0(t_6.rows[int(2)] - p_13);
    float _S914 = dot_0(_S911, _S913);
    float _S915 = dot_0(_S911, _S912);
    float _S916 = 2.0f * (F32_atan2(((F32_abs((dot_0(_S911, cross_0(_S912, _S913)))))), (1.0f + dot_0(_S912, _S913) + _S914 + _S915)));
    float3  _S917 = safeNormalize_0(cross_0(_S911, _S912));
    float3  _S918 = safeNormalize_0(cross_0(_S911, _S913));
    float _S919 = clamp_0(dot_0(_S917, _S918), -1.0f, 1.0f);
    float _S920 = (F32_sqrt(((F32_max((1.0f - _S919 * _S919), (0.0f))))));
    float _S921 = rand_0.x * _S916 - (F32_acos((_S919)));
    float _S922 = (F32_sin((_S921)));
    float _S923 = (F32_cos((_S921)));
    float _S924 = _S923 - _S919;
    float _S925 = _S922 + _S920 * _S915;
    float _S926 = (_S925 * _S922 + _S924 * _S923) * _S920;
    float _S927 = ((_S925 * _S923 - _S924 * _S922) * _S919 - _S925) / _S926;
    bool _S928 = _S926 == 0.0f;
    float _S929 = _slang_select(_S928, 1.0f,_S927);
    float _S930 = clamp_0(_S929, -1.0f, 1.0f);
    float3  _S931 = make_float3 (_S930) * _S911;
    float _S932 = (F32_sqrt(((F32_max((1.0f - _S930 * _S930), (0.0f))))));
    float3  _S933 = safeNormalize_0(_S913 - make_float3 (_S914) * _S911);
    float3  _S934 = safeNormalize_0(_S931 + make_float3 (_S932) * _S933);
    float _S935 = dot_0(_S934, _S912);
    float _S936 = 1.0f - rand_0.y * (1.0f - _S935);
    float3  _S937 = make_float3 (_S936) * _S912;
    float _S938 = (F32_sqrt(((F32_max((1.0f - _S936 * _S936), (0.0f))))));
    float3  _S939 = safeNormalize_0(_S934 - make_float3 (_S935) * _S912);
    return make_float4 ((_S937 + make_float3 (_S938) * _S939).x, (_S937 + make_float3 (_S938) * _S939).y, (_S937 + make_float3 (_S938) * _S939).z, _S916);
}

static __device__ float3  emitted_0(float3  emissive_0, float3  dir_11, float3  n_10)
{
    float _S940 = sign_0(dot_0(- dir_11, n_10));
    float3  _S941 = emissive_0 * make_float3 ((F32_max((_S940), (0.0f))));
    bool _S942 = ((true));
    float3  _S943 = _slang_select(_S942, emissive_0,_S941);
    return _S943;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_3, float3  geometry_n_2, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S944 = draw(init_random_state_1, 4U);
    float3  _S945 = make_float3 (0.0f);
    TreeSample _S946 = TreeSample_x24init_0(_S945, _S945, 0.0f, init_random_state_1);
    TreeSample sample_0 = _S946;
    float3  _S947 = _slang_select(sided_0, _S945,smooth_n_3);
    float3  _S948 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_3;
    float pick_1 = _S944.value;
    float probability_4 = 1.0f;
    uint n_11 = 0U;
    for(;;)
    {
        uint4  _S949 = (fcptLightNode((n_11)));
        if((_S949.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S950 = (fcptLightSecond((n_11)));
        uint _S951 = n_11 + 1U;
        LightNode _S952 = (fcptLightBounds((_S951)));
        LightNode _S953 = (fcptLightBounds((_S950)));
        uint _S954 = pickChild(_S952, _S953, origin_4, _S947, &pick_1, &probability_4);
        bool _S955 = _S954 > 1U;
        if(_S955)
        {
            return sample_0;
        }
        bool _S956 = _S954 == 1U;
        uint _S957 = _slang_select(_S956, _S950,_S951);
        n_11 = _S957;
    }
    bool _S958 = n_11 == 0U;
    bool _S959;
    if(_S958)
    {
        LightNode _S960 = (fcptLightBounds((0U)));
        float _S961 = importance(_S960, origin_4, _S947);
        _S959 = !(_S961 > 0.0f);
    }
    else
    {
        _S959 = false;
    }
    if(_S959)
    {
        return sample_0;
    }
    uint4  _S962 = (fcptLightNode((n_11)));
    bool _S963 = (fcptLampsUsed());
    if(_S963)
    {
        _S959 = (_S962.x) == 2U;
    }
    else
    {
        _S959 = false;
    }
    uint _S964 = _S962.w;
    bool _S965 = (fcptLampsUsed());
    uint _S966 = _slang_select(_S965, _S964,0U);
    float2  _S967 = make_float2 (0.0f);
    FKHit _S968 = Hit_x24init_0(_S967, 4294967295U, 0U, 0U, 0.0f);
    bool _S969;
    if(_S959)
    {
        _S969 = _S966 == 0U;
    }
    else
    {
        _S969 = false;
    }
    float3  start_2;
    float3  lift_n_0;
    float3  shadow_1;
    float3  emitter_point_0;
    FKHit emitter_0;
    if(_S969)
    {
        uint _S970 = _S962.y;
        FKLight _S971 = (fcptLight((_S970)));
        if(sided_0)
        {
            float _S972 = sign_0(dot_0(geometry_n_2, _S971.position - origin_4));
            float3  lift_n_1 = smooth_n_3 * make_float3 (_S972);
            float3  _S973 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            start_2 = _S973;
            lift_n_0 = lift_n_1;
        }
        else
        {
            start_2 = _S948;
            lift_n_0 = smooth_n_3;
        }
        bool _S974 = (_S971.variance) == 0.0f;
        if(_S974)
        {
            float3  _S975 = _S971.position - start_2;
            float3  _S976 = ((((_S975)) * make_float3(rnorm3df(((_S975)).x, ((_S975)).y, ((_S975)).z))));
            (&sample_0)->dir = _S976;
            float3  _S977 = _S971.color * make_float3 (_S971.intensity) / make_float3 (dot_0(_S975, _S975) * probability_4);
            (&sample_0)->radiance = _S977;
            shadow_1 = _S975;
            emitter_0 = _S968;
            emitter_point_0 = _S945;
        }
        else
        {
            float2  _S978 = drawPair(init_random_state_1, 5U);
            float3  _S979 = sampleSphere(_S971.position, _S971.variance, start_2, _S978.x, _S978.y);
            (&sample_0)->dir = _S979;
            float _S980 = sphereDensity(_S971.position, _S971.variance, start_2);
            float _S981 = probability_4 * _S980;
            (&sample_0)->density = _S981;
            float3  _S982 = pointLightRadiance(_S971.color, _S971.intensity, _S971.variance);
            float3  _S983 = _S982 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S983;
            FKRay _S984 = Ray_x24init_0(start_2, (&sample_0)->dir);
            float _S985 = raySphere_0(_S971.position, _S971.variance, &_S984, 4.294967296e+09f);
            float3  shadow_2 = (&sample_0)->dir * make_float3 (_S985);
            FKHit _S986 = Hit_x24init_0(_S967, _S970, 0U, 1U, 0.0f);
            float3  _S987 = start_2 + shadow_2;
            shadow_1 = shadow_2;
            emitter_0 = _S986;
            emitter_point_0 = _S987;
        }
    }
    else
    {
        bool _S988 = !_S959;
        uint triangle_index_3;
        if(_S988)
        {
            uint _S989 = (fcptTriangleOffset((_S962.y)));
            uint _S990 = _S989 + _S962.z;
            triangle_index_3 = _S990;
        }
        else
        {
            triangle_index_3 = 4294967295U;
        }
        bool _S991 = _S966 == 3U;
        if(_S991)
        {
            _S969 = sided_0;
        }
        else
        {
            _S969 = false;
        }
        if(_S969)
        {
            FKLight _S992 = (fcptLight((_S962.y)));
            float _S993 = sign_0(dot_0(geometry_n_2, _S992.position - origin_4));
            float3  lift_n_2 = smooth_n_3 * make_float3 (_S993);
            float3  _S994 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            start_2 = _S994;
            lift_n_0 = lift_n_2;
        }
        else
        {
            start_2 = _S948;
            lift_n_0 = smooth_n_3;
        }
        Matrix<float, 3, 3>  _S995 = lightShape_0(_S962, triangle_index_3, _S966, start_2);
        float2  _S996 = drawPair(init_random_state_1, 5U);
        float _S997 = (F32_sqrt((_S996.x)));
        float _S998 = _S996.y;
        float2  _S999 = make_float2 (_S997 * (1.0f - _S998), _S997 * _S998);
        bool _S1000 = _S966 == 1U;
        float2  uv_1;
        if(_S1000)
        {
            float2  _S1001 = make_float2 (2.0f) * _S996 - make_float2 (1.0f);
            uv_1 = _S1001;
        }
        else
        {
            bool _S1002 = _S966 >= 2U;
            if(_S1002)
            {
                float _S1003 = 6.28318548202514648f * _S998;
                float2  _S1004 = make_float2 (_S997) * make_float2 ((F32_cos((_S1003))), (F32_sin((_S1003))));
                uv_1 = _S1004;
            }
            else
            {
                uv_1 = _S999;
            }
        }
        float _S1005 = 1.0f - uv_1.x - uv_1.y;
        float _S1006 = 1.0f - _S997;
        bool _S1007 = _S966 == 0U;
        float _S1008 = _slang_select(_S1007, _S1006,_S1005);
        float3  _S1009 = mul_0(make_float3 (_S1008, uv_1.x, uv_1.y), _S995);
        bool _S1010 = !sided_0;
        if(_S1010)
        {
            _S969 = true;
        }
        else
        {
            _S969 = geometry_offset_1 == 0.0f;
        }
        if(_S969)
        {
            _S969 = true;
        }
        else
        {
            _S969 = all_0(smooth_n_3 == _S945);
        }
        if(_S969)
        {
            _S969 = true;
        }
        else
        {
            bool _S1011 = oneSide_0(origin_4, smooth_n_3, _S995);
            _S969 = _S1011;
        }
        bool _S1012;
        if(sided_0)
        {
            _S1012 = geometry_offset_1 > 0.0f;
        }
        else
        {
            _S1012 = false;
        }
        if(_S1012)
        {
            _S1012 = _S969;
        }
        else
        {
            _S1012 = false;
        }
        if(_S1012)
        {
            _S1012 = _S988;
        }
        else
        {
            _S1012 = false;
        }
        if(_S1012)
        {
            _S1012 = _S1007;
        }
        else
        {
            _S1012 = false;
        }
        if(_S1012)
        {
            float _S1013 = sign_0(dot_0(geometry_n_2, (_S995.rows[int(0)] + _S995.rows[int(1)] + _S995.rows[int(2)]) / make_float3 (3.0f) - origin_4));
            float3  lift_n_3 = smooth_n_3 * make_float3 (_S1013);
            float3  _S1014 = origin_4 + make_float3 (geometry_offset_1) * lift_n_3;
            start_2 = _S1014;
            lift_n_0 = lift_n_3;
        }
        if(_S988)
        {
            _S1012 = _S1007;
        }
        else
        {
            _S1012 = false;
        }
        if(_S1012)
        {
        }
        else
        {
            _S969 = false;
        }
        if(_S969)
        {
            bool _S1015 = triangleSpherical_0(start_2, _S995);
            _S969 = _S1015;
        }
        else
        {
            _S969 = false;
        }
        float solid_angle_0;
        if(_S969)
        {
            float4  _S1016 = sphericalTriangle_0(start_2, _S995, _S996);
            float _S1017 = _S1016.w;
            bool _S1018 = _S1017 >= 0.00000999999974738f;
            if(_S1018)
            {
                float3  _S1019 = _S995.rows[int(1)] - _S995.rows[int(0)];
                float3  _S1020 = _S995.rows[int(2)] - _S995.rows[int(0)];
                float3  _S1021 = cross_0(_S1019, _S1020);
                float3  _S1022 = float3 {_S1016.x, _S1016.y, _S1016.z};
                float _S1023 = dot_0(_S1021, _S995.rows[int(0)] - start_2) / dot_0(_S1021, _S1022);
                bool _S1024 = _S1023 > 0.0f;
                if(_S1024)
                {
                    _S969 = (F32_isfinite((_S1023)));
                }
                else
                {
                    _S969 = false;
                }
                bool _S1025 = !_S969;
                if(_S1025)
                {
                    return sample_0;
                }
                float3  point_0 = start_2 + _S1022 * make_float3 (_S1023);
                float3  _S1026 = point_0 - _S995.rows[int(0)];
                float2  _S1027 = make_float2 (dot_0(cross_0(_S1026, _S1020), _S1021), dot_0(cross_0(_S1019, _S1026), _S1021)) / make_float2 (dot_0(_S1021, _S1021));
                shadow_1 = point_0;
                solid_angle_0 = _S1017;
                uv_1 = _S1027;
            }
            else
            {
                shadow_1 = _S1009;
                solid_angle_0 = 0.0f;
            }
        }
        else
        {
            shadow_1 = _S1009;
            solid_angle_0 = 0.0f;
        }
        float3  _S1028 = cross_0(_S995.rows[int(1)] - _S995.rows[int(0)], _S995.rows[int(2)] - _S995.rows[int(0)]);
        if(_S959)
        {
            _S969 = !((dot_0(_S1028, shadow_1 - origin_4)) > 0.0f);
        }
        else
        {
            _S969 = false;
        }
        if(_S969)
        {
            return sample_0;
        }
        if(sided_0)
        {
            float _S1029 = sign_0(dot_0(geometry_n_2, shadow_1 - origin_4));
            float3  _S1030 = smooth_n_3 * make_float3 (_S1029);
            if(_S991)
            {
                _S969 = true;
            }
            else
            {
                bool _S1031 = solid_angle_0 > 0.0f;
                if(_S1031)
                {
                    _S969 = geometry_offset_1 > 0.0f;
                }
                else
                {
                    _S969 = false;
                }
            }
            float3  _S1032 = _slang_select(_S969, lift_n_0,_S1030);
            float3  _S1033 = origin_4 + make_float3 (geometry_offset_1) * _S1032;
            start_2 = _S1033;
            lift_n_0 = _S1032;
        }
        else
        {
            bool _S1034 = !((dot_0(smooth_n_3, shadow_1 - origin_4)) > 0.0f);
            if(_S1034)
            {
                return sample_0;
            }
        }
        FKHit _S1035 = Hit_x24init_0(uv_1, _S962.y, triangle_index_3, uint(_S959), 0.0f);
        float3  _S1036 = shadow_1 - start_2;
        float3  _S1037 = ((((_S1036)) * make_float3(rnorm3df(((_S1036)).x, ((_S1036)).y, ((_S1036)).z))));
        (&sample_0)->dir = _S1037;
        float _S1038 = probability_4;
        float _S1039 = _slang_select(_S1000, 8.0f,1.0f);
        bool _S1040 = _S966 >= 2U;
        float _S1041 = _slang_select(_S1040, 6.28318548202514648f,_S1039);
        float _S1042 = solidAngle(_S1038, _S1028 * make_float3 (_S1041), _S1036);
        float _S1043 = probability_4 / solid_angle_0;
        bool _S1044 = solid_angle_0 > 0.0f;
        float _S1045 = _slang_select(_S1044, _S1043,_S1042);
        (&sample_0)->density = _S1045;
        float3  _S1046 = shadow_1;
        shadow_1 = _S1036;
        emitter_0 = _S1035;
        emitter_point_0 = _S1046;
    }
    FKHit _S1047 = emitter_0;
    float3  _S1048 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, init_random_state_1, &_S1047);
    bool _S1049 = (emitter_0.instance_index) != 4294967295U;
    if(_S1049)
    {
        bool _S1050 = (fcptShadowFirst());
        bool _S1051 = !_S1050;
        if(_S1051)
        {
            _S959 = true;
        }
        else
        {
            _S959 = !all_0(_S1048 == _S945);
        }
    }
    else
    {
        _S959 = false;
    }
    if(_S959)
    {
        FKSurface _S1052 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (init_random_state_1), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S1052.random_state;
        float3  _S1053 = emitted_0(_S1052.material.emissive, (&sample_0)->dir, _S1052.smooth_n);
        float3  _S1054 = _slang_select(_S1052.skip, _S945,_S1053);
        float3  _S1055 = _S1054 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S1055;
    }
    float3  _S1056 = (&sample_0)->radiance * _S1048;
    bool _S1057 = all_0(_S1048 == _S945);
    float3  _S1058 = _slang_select(_S1057, _S945,_S1056);
    (&sample_0)->radiance = _S1058;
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
    float _S1059 = 1.0f / (1.0f + b_1 / a_6 * (b_1 / a_6));
    bool _S1060 = b_1 > 0.0f;
    float _S1061 = _slang_select(_S1060, _S1059,1.0f);
    return _S1061;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_0, float3  light_point_1)
{
    bool _S1062 = vertex_0->none;
    if(_S1062)
    {
        return 1.0f;
    }
    uint _S1063 = (fcptLightSlot((*hit_0)));
    float _S1064 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S1063, light_point_1);
    float _S1065 = powerHeuristic(vertex_0->pdf, _S1064);
    return _S1065;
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
    Domain _S1066;
    (&_S1066)->x0 = x0_0;
    (&_S1066)->x1 = x1_0;
    (&_S1066)->hit = *hit_1;
    (&_S1066)->width = width_0;
    (&_S1066)->spread = spread_0;
    (&_S1066)->raster = raster_0;
    return _S1066;
}

static __device__ bool nextPath_0(Selection * sel_0, float scale_3, float3  seen_2, Reservoir * r_2, Domain * path_1)
{
    Reservoir _S1067 = (Reservoir{});
    *r_2 = _S1067;
    float3  _S1068 = make_float3 (0.0f);
    float2  _S1069 = make_float2 (0.0f);
    FKHit _S1070 = Hit_x24init_0(_S1069, 0U, 0U, 0U, 0.0f);
    Domain _S1071 = Domain_x24init_0(_S1068, _S1068, &_S1070, 0.0f, 0.0f, _S1069);
    *path_1 = _S1071;
    float3  color_4 = seen_2;
    float w_14 = 1.0f;
    for(;;)
    {
        uint _S1072 = (fcptSamples());
        float3  _S1073 = color_4 + sel_0->glow / make_float3 (float(_S1072));
        color_4 = _S1073;
        fcptStorePathColor((sel_0->random_state), (make_float4 ((color_4 + sel_0->color).x, (color_4 + sel_0->color).y, (color_4 + sel_0->color).z, w_14)));
        sel_0->color = _S1068;
        sel_0->glow = _S1068;
        color_4 = _S1068;
        uint _S1074 = (fcptTakeItem());
        sel_0->random_state = _S1074;
        bool _S1075 = (sel_0->random_state) == 4294967295U;
        if(_S1075)
        {
            return false;
        }
        uint2  _S1076 = (fcptRenderSize());
        uint _S1077 = _S1076.x;
        uint _S1078 = _S1077 * _S1076.y;
        uint _S1079 = sel_0->random_state % _S1078;
        uint _S1080 = _S1079 % _S1077;
        int _S1081 = int(_S1080);
        uint _S1082 = _S1079 / _S1077;
        int2  _S1083 = make_int2 (_S1081, int(_S1082));
        Domain dom_2 = _S1071;
        bool _S1084 = (fcptCurrentDomain((_S1083), (&dom_2)));
        float _S1085 = _slang_select(_S1084, 1.0f,0.0f);
        uint _S1086 = (fcptFrame());
        uint _S1087 = sel_0->random_state / _S1078;
        uint _S1088 = _S1086 + _S1087;
        bool _S1089 = _S1085 > 0.0f;
        bool _S1090;
        if(_S1089)
        {
            Domain _S1091 = dom_2;
            bool _S1092 = beginPath_0(_S1083, _S1079, _S1088, &_S1091, scale_3, r_2, path_1, &color_4);
            _S1090 = _S1092;
        }
        else
        {
            _S1090 = false;
        }
        if(_S1090)
        {
            return true;
        }
        w_14 = _S1085;
    }
}

static __device__ bool regenerating_0(bool sums_0)
{
    bool _S1093;
    if(sums_0)
    {
        bool _S1094 = (fcptRegenerates());
        _S1093 = _S1094;
    }
    else
    {
        _S1093 = false;
    }
    if(_S1093)
    {
        uint _S1095 = (fcptSamples());
        _S1093 = _S1095 == 1U;
    }
    else
    {
        _S1093 = false;
    }
    return _S1093;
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
    Shift _S1096;
    (&_S1096)->f = f_5;
    (&_S1096)->jac = jac_0;
    return _S1096;
}

__device__ float3  pathColor(float3  f_6, float3  weight_0, float wavelength_5)
{
    bool _S1097 = wavelength_5 > 0.0f;
    if(_S1097)
    {
        float _S1098 = upsample(f_6, wavelength_5);
        return weight_0 * make_float3 (_S1098);
    }
    return f_6;
}

static __device__ uint extractBits_0(uint e_2, uint offset_2, uint count_3)
{
    return (e_2 >> offset_2) & ((1U << count_3) - 1U);
}

__device__ float3  safeDivide(float3  a_7, float3  b_2)
{
    float3  _S1099 = a_7 / b_2;
    float3  _S1100 = make_float3 (0.0f);
    bool3  _S1101 = b_2 == _S1100;
    float3  _S1102 = _slang_select(_S1101, _S1100,_S1099);
    return _S1102;
}

__device__ uint suffixBounces(uint counts_0, uint before_0, bool escaped_0, bool blurs_0)
{
    uint _S1103 = (counts_0 & 545392672U) >> 5U;
    uint _S1104 = _slang_select(escaped_0, _S1103,0U);
    uint _S1105 = (counts_0 & 3749574623U) - _S1104 - before_0;
    uint _S1106 = extractBits_0(before_0, 24U, 5U);
    uint _S1107 = insertBits_0(_S1105, _S1106, 24U, 5U);
    uint _S1108 = _slang_select(blurs_0, 1U,0U);
    uint _S1109 = insertBits_0(_S1107, _S1108, 31U, 1U);
    return _S1109;
}

__device__ Reservoir withEnd(Reservoir r_3, uint end_type_0, uint end_0, float3  f_7, uint counts_1)
{
    Reservoir candidate_0 = r_3;
    uint _S1110 = insertBits_0(r_3.path, end_0, 0U, 5U);
    uint _S1111 = insertBits_0(_S1110, end_type_0, 12U, 3U);
    (&candidate_0)->path = _S1111;
    (&candidate_0)->f = f_7;
    uint _S1112 = counts_1 & 8255455U;
    bool _S1113 = end_type_0 == 1U;
    bool _S1114;
    if(_S1113)
    {
        _S1114 = true;
    }
    else
    {
        _S1114 = end_type_0 == 2U;
    }
    if(_S1114)
    {
        _S1114 = true;
    }
    else
    {
        _S1114 = end_type_0 == 3U;
    }
    bool _S1115 = _S1112 == 0U;
    if(_S1115)
    {
        _S1114 = true;
    }
    else
    {
        if(_S1114)
        {
            _S1114 = (_S1112 & 4294700990U) == 0U;
        }
        else
        {
            _S1114 = false;
        }
        if(_S1114)
        {
            _S1114 = (_S1112 & (_S1112 - 1U)) == 0U;
        }
        else
        {
            _S1114 = false;
        }
    }
    uint _S1116 = _slang_select(_S1114, 1U,0U);
    uint _S1117 = insertBits_0(r_3.bounces, _S1116, 30U, 1U);
    (&candidate_0)->bounces = _S1117;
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
    float _S1118 = rgb_to_greyscale(abs_0(f_8));
    return _S1118;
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
    float3  _S1119 = make_float3 (0.0f);
    bool3  _S1120 = isfinite_0(color_5);
    float3  _S1121 = _slang_select(_S1120, color_5,_S1119);
    float _S1122 = (F32_abs((_S1121.x))) + (F32_abs((_S1121.y))) + (F32_abs((_S1121.z)));
    float _S1123 = 3.0f * clamp_2;
    float _S1124 = _S1123 / _S1122;
    bool _S1125 = clamp_2 > 0.0f;
    bool _S1126;
    if(_S1125)
    {
        _S1126 = _S1122 > _S1123;
    }
    else
    {
        _S1126 = false;
    }
    float _S1127 = _slang_select(_S1126, _S1124,1.0f);
    return _S1121 * make_float3 (_S1127);
}

__device__ void offer(Selection * sel_1, Reservoir candidate_1, float3  weight_1)
{
    float _S1128 = resamplingTarget(weight_1);
    bool _S1129 = _S1128 > 0.0f;
    bool _S1130;
    if(_S1129)
    {
        _S1130 = _S1128 < 3.00000000549775576e+38f;
    }
    else
    {
        _S1130 = false;
    }
    bool _S1131 = !_S1130;
    if(_S1131)
    {
        return;
    }
    uint _S1132 = extractBits_0(candidate_1.bounces, 30U, 1U);
    bool _S1133 = _S1132 == 1U;
    float _S1134 = sel_1->clamps.y;
    float _S1135 = sel_1->clamps.x;
    float _S1136 = _slang_select(_S1133, _S1135,_S1134);
    float3  clamped_0 = clampContribution(weight_1, _S1136);
    bool _S1137 = sel_1->sums;
    if(_S1137)
    {
        float3  _S1138 = sel_1->color + clamped_0;
        sel_1->color = _S1138;
        return;
    }
    float _S1139 = sel_1->w_sum + _S1128;
    sel_1->w_sum = _S1139;
    float3  _S1140 = sel_1->color + clamped_0;
    sel_1->color = _S1140;
    Random _S1141 = pcg(sel_1->random_state);
    sel_1->random_state = _S1141.state;
    bool _S1142 = (_S1141.value * sel_1->w_sum) <= _S1128;
    if(_S1142)
    {
        sel_1->r = candidate_1;
    }
    return;
}

static __device__ Shift escape_0(Reservoir * r_4, bool replay_0, uint stop_0, uint rc_0, uint end_1, uint end_type_1, float scale_4, uint strata_0, Reservoir * chain_0, float3  chain_throughput_0, uint b_3, FKRay * ray_2, float3  throughput_0, float density_4, Vertex * prev_0, NEEVertex * nee_vertex_0, float sky_pdf_0, float3  spectral_weight_0, float wavelength_6, uint counts_2, bool blurs_1, Selection * sel_2)
{
    Shift _S1143 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
    bool _S1144 = !nee_vertex_0->none;
    float _S1145 = _slang_select(_S1144, sky_pdf_0,0.0f);
    float3  _S1146 = ray_2->unit_direction;
    float _S1147 = escapeWeight_0(_S1145, ray_2->unit_direction);
    uint _S1148 = prev_0->lobe;
    bool _S1149 = (fcptFlagsEscapes());
    float3  _S1150 = environment_0(_S1146, b_3, (prev_0->lobe) | _slang_select(_S1149, 8U,0U));
    float3  _S1151 = pathColor(throughput_0 * _S1150, spectral_weight_0, wavelength_6);
    if(replay_0)
    {
        bool _S1152 = b_3 == stop_0;
        bool _S1153;
        if(_S1152)
        {
            _S1153 = rc_0 == 3U;
        }
        else
        {
            _S1153 = false;
        }
        if(_S1153)
        {
            return Shift_x24init_0(_S1151 * make_float3 (_S1147) / make_float3 (r_4->jac), density_4 / r_4->jac);
        }
        bool _S1154 = rc_0 == 0U;
        if(_S1154)
        {
            _S1153 = end_type_1 == 3U;
        }
        else
        {
            _S1153 = false;
        }
        if(_S1153)
        {
            _S1153 = b_3 == end_1;
        }
        else
        {
            _S1153 = false;
        }
        if(_S1153)
        {
            _S1153 = !prev_0->rough;
        }
        else
        {
            _S1153 = false;
        }
        if(_S1153)
        {
            return Shift_x24init_0(_S1151 * make_float3 (_S1147), 1.0f);
        }
        return _S1143;
    }
    Reservoir candidate_2 = *chain_0;
    uint _S1155 = chain_0->path;
    uint _S1156 = extractBits_0(chain_0->path, 10U, 2U);
    bool _S1157 = _S1156 == 1U;
    if(_S1157)
    {
        uint _S1158 = extractBits_0(_S1155, 5U, 5U);
        bool _S1159 = _S1158 == b_3;
        float _S1160 = _slang_select(_S1159, 1.0f,_S1147);
        float3  _S1161 = safeDivide(_S1151 * make_float3 (_S1160), chain_throughput_0);
        (&candidate_2)->radiance = _S1161;
        uint _S1162 = suffixBounces(counts_2, chain_0->bounces, true, blurs_1);
        (&candidate_2)->bounces = _S1162;
    }
    else
    {
        bool _S1163 = prev_0->rough;
        if(_S1163)
        {
            uint _S1164 = insertBits_0(strata_0, b_3 + 1U, 5U, 5U);
            uint _S1165 = insertBits_0(_S1164, 3U, 10U, 2U);
            uint _S1166 = insertBits_0(_S1165, _S1148, 15U, 3U);
            bool _S1167 = prev_0->inside;
            uint _S1168 = _slang_select(_S1167, 1U,0U);
            uint _S1169 = insertBits_0(_S1166, _S1168, 22U, 1U);
            (&candidate_2)->path = _S1169;
            (&candidate_2)->jac = prev_0->pdf;
            (&candidate_2)->dir = _S1146;
        }
    }
    float3  _S1170 = _S1151 * make_float3 (_S1147);
    Reservoir _S1171 = withEnd(candidate_2, 3U, b_3, _S1170, counts_2);
    offer(sel_2, _S1171, _S1170 * make_float3 (scale_4) / make_float3 (density_4));
    return _S1143;
}

__device__ Reservoir finalize(Selection sel_3, float c_2)
{
    Reservoir r_5 = sel_3.r;
    float _S1172 = resamplingTarget((&r_5)->f);
    float _S1173 = sel_3.w_sum / _S1172;
    bool _S1174 = _S1172 > 0.0f;
    float _S1175 = _slang_select(_S1174, _S1173,0.0f);
    (&r_5)->w = _S1175;
    (&r_5)->c = c_2;
    return r_5;
}

static __device__ void restir_initial_regen_0(uint3  global_invocation_id_0)
{
    uint2  _S1176 = uint2 {global_invocation_id_0.x, global_invocation_id_0.y};
    int2  _S1177 = make_int2 ((int)_S1176.x, (int)_S1176.y);
    float3  _S1178 = make_float3 (0.0f);
    float2  _S1179 = make_float2 (0.0f);
    FKHit _S1180 = Hit_x24init_0(_S1179, 0U, 0U, 0U, 0.0f);
    Domain _S1181 = Domain_x24init_0(_S1178, _S1178, &_S1180, 0.0f, 0.0f, _S1179);
    Domain dom_3 = _S1181;
    uint _S1182 = global_invocation_id_0.x;
    uint2  _S1183 = (fcptRenderSize());
    uint _S1184 = _S1182 + _S1183.x * global_invocation_id_0.y;
    bool _S1185 = (fcptCurrentDomain((_S1177), (&dom_3)));
    bool _S1186 = !_S1185;
    if(_S1186)
    {
        Reservoir _S1187 = (Reservoir{});
        fcptStoreReservoirInitial((_S1177), (_S1187), ((&dom_3)->hit));
        fcptStorePathColor((_S1184), (make_float4 (0.0f)));
        return;
    }
    uint _S1188 = (fcptFrame());
    uint _S1189 = hash(_S1188);
    uint _S1190 = stream(_S1189, _S1184);
    Selection _S1191 = (Selection{});
    Selection initial_0 = _S1191;
    (&initial_0)->random_state = _S1184;
    (&initial_0)->sums = true;
    float _S1192 = (fcptClampDirect());
    float _S1193 = (fcptClampIndirect());
    float2  _S1194 = make_float2 (_S1192, _S1193);
    uint _S1195 = (fcptSamples());
    float2  _S1196 = _S1194 / make_float2 (float(_S1195));
    (&initial_0)->clamps = _S1196;
    uint _S1197 = stream(_S1190, 0U);
    (&(&initial_0)->r)->seed = _S1197;
    FKHit _S1198 = (&dom_3)->hit;
    uint _S1199 = (fcptSamples());
    float _S1200 = 1.0f / float(_S1199);
    float3  seen_3 = _S1178;
    uint _S1201 = (fcptFrame());
    Domain _S1202 = dom_3;
    Reservoir r_6;
    Domain path_2;
    bool _S1203 = beginPath_0(_S1177, _S1184, _S1201, &_S1202, _S1200, &r_6, &path_2, &seen_3);
    bool _S1204;
    if(_S1203)
    {
        _S1204 = ((&(&initial_0)->r)->seed) == ((&r_6)->seed);
    }
    else
    {
        _S1204 = false;
    }
    FKHit hit_2;
    if(_S1204)
    {
        FKHit _S1205 = (&path_2)->hit;
        hit_2 = _S1205;
    }
    else
    {
        hit_2 = _S1198;
    }
    if(_S1203)
    {
        _S1204 = true;
    }
    else
    {
        bool _S1206 = nextPath_0(&initial_0, _S1200, seen_3, &r_6, &path_2);
        _S1204 = _S1206;
    }
    if(_S1204)
    {
        Shift _S1207 = (fcptWalkRegen((path_2), (r_6), (_S1200), (&initial_0)));
    }
    Reservoir _S1208 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S1177), (_S1208), (hit_2));
    return;
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_3, float3  origin_5, float3  smooth_n_4, float3  start_3)
{
    NEEVertex _S1209;
    (&_S1209)->none = none_0;
    (&_S1209)->pdf = pdf_3;
    (&_S1209)->origin = origin_5;
    (&_S1209)->smooth_n = smooth_n_4;
    (&_S1209)->start = start_3;
    return _S1209;
}

static __device__ Vertex Vertex_x24init_0(bool rough_1, uint lobe_1, float pdf_4, float cos_0, bool inside_0)
{
    Vertex _S1210;
    (&_S1210)->rough = rough_1;
    (&_S1210)->lobe = lobe_1;
    (&_S1210)->pdf = pdf_4;
    (&_S1210)->cos = cos_0;
    (&_S1210)->inside = inside_0;
    return _S1210;
}

__device__ uint noiseAddress(uint origin_6, uint bounce_0)
{
    uint2  _S1211 = make_uint2 (origin_6 & 2047U, (origin_6 >> 11U) & 2047U);
    uint _S1212 = 64U + bounce_0 * 17U;
    uint _S1213 = (fkBlueNoiseSize());
    uint2  _S1214 = noiseOffset(_S1212, _S1213);
    uint2  _S1215 = (_S1211 + _S1214) & make_uint2 (2047U);
    return ((_S1215.x) | ((_S1215.y) << 11U)) | ((origin_6 >> 22U) << 22U);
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
    float3  _S1216 = exp_0(- scatter_0 * make_float3 (distance_1));
    float3  _S1217 = make_float3 (3.0f) * exp_0(- extinction_0 * make_float3 (distance_1));
    float3  _S1218 = _S1217 / make_float3 (_S1216.x + _S1216.y + _S1216.z);
    float3  _S1219 = scatter_0 * _S1217 / make_float3 (dot_0(scatter_0, _S1216));
    float3  _S1220 = _slang_select(scatters_0, _S1219,_S1218);
    return _S1220;
}

static __device__ uint arrivalLobe_0(uint b_4, uint prev_lobe_0)
{
    bool _S1221 = b_4 > 0U;
    uint _S1222 = _slang_select(_S1221, prev_lobe_0,3U);
    return _S1222;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_1, uint depth_3, uint lobe_2, bool surface_4, float length_2, float width_1, FKHit * own_0, bool fiber_0)
{
    ShadowContext _S1223;
    (&_S1223)->extinction_behind = extinction_behind_0;
    (&_S1223)->extinction_front = extinction_front_0;
    (&_S1223)->fillings = fillings_0;
    (&_S1223)->side = side_1;
    (&_S1223)->depth = depth_3;
    (&_S1223)->lobe = lobe_2;
    (&_S1223)->surface = surface_4;
    (&_S1223)->length = length_2;
    (&_S1223)->width = width_1;
    (&_S1223)->own = *own_0;
    (&_S1223)->fiber = fiber_0;
    return _S1223;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1224 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1224)
    {
        return 0.07957746833562851f;
    }
    float _S1225 = g_0 * g_0;
    float _S1226 = 1.0f + _S1225 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1225) * 0.25f * 0.31830987334251404f / (_S1226 * (F32_sqrt((_S1226))));
}

__device__ bool blurs(float filter_0, float min_pdf_0)
{
    bool _S1227 = filter_0 < 4.294967296e+09f;
    bool _S1228;
    if(_S1227)
    {
        _S1228 = (filter_0 * min_pdf_0) < 1.0f;
    }
    else
    {
        _S1228 = false;
    }
    return _S1228;
}

__device__ float survivalProbability(float3  throughput_1, float density_5)
{
    return (F32_min(((F32_max(((F32_max((throughput_1.x), ((F32_max((throughput_1.y), (throughput_1.z)))))) / density_5), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_8)
{
    float2  _S1229 = drawPair(random_state_8, 11U);
    float _S1230 = 1.0f - 2.0f * _S1229.x;
    float _S1231 = (F32_sqrt(((F32_max((1.0f - _S1230 * _S1230), (0.0f))))));
    float _S1232 = 6.28318548202514648f * _S1229.y;
    return make_float3 (_S1231 * (F32_cos((_S1232))), _S1231 * (F32_sin((_S1232))), _S1230);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_12, uint random_state_9, float * pdf_5)
{
    bool _S1233 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1233)
    {
        *pdf_5 = 0.07957746833562851f;
        float3  _S1234 = isotropic_0(random_state_9);
        return _S1234;
    }
    float2  _S1235 = drawPair(random_state_9, 11U);
    float _S1236 = g_1 * g_1;
    float _S1237 = 2.0f * g_1;
    float _S1238 = (1.0f - _S1236) / (1.0f - g_1 + _S1237 * _S1235.x);
    float _S1239 = clamp_0((1.0f + _S1236 - _S1238 * _S1238) / _S1237, -1.0f, 1.0f);
    float _S1240 = (F32_sqrt(((F32_max((1.0f - _S1239 * _S1239), (0.0f))))));
    float _S1241 = 6.28318548202514648f * _S1235.y;
    float _S1242 = phaseHG_0(g_1, _S1239);
    *pdf_5 = _S1242;
    float3  _S1243 = tangentToWorld(make_float3 (_S1240 * (F32_cos((_S1241))), _S1239, _S1240 * (F32_sin((_S1241)))), dir_12);
    float3  _S1244 = ((((_S1243)) * make_float3(rnorm3df(((_S1243)).x, ((_S1243)).y, ((_S1243)).z))));
    return _S1244;
}

__device__ uint counted(uint counts_4, uint kind_0)
{
    uint _S1245 = 1U << kind_0;
    uint _S1246 = extractBits_0(counts_4, kind_0, 5U);
    bool _S1247 = _S1246 < 31U;
    uint _S1248 = _slang_select(_S1247, _S1245,0U);
    return counts_4 + _S1248;
}

__device__ uint taken(uint counts_5, uint kind_1)
{
    uint _S1249 = counted(counts_5 & 3749574623U, kind_1);
    return _S1249 | (32U << kind_1);
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_1, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_2, float velvet_0, float3  toon_2, float dispersion_0, float coat_3, float coat_roughness_0, float coat_ior_0, float3  coat_tint_0, float3  coat_normal_0)
{
    BSDFMaterial _S1250;
    (&_S1250)->albedo = albedo_1;
    (&_S1250)->emissive = emissive_1;
    (&_S1250)->roughness = roughness_0;
    (&_S1250)->metallic = metallic_0;
    (&_S1250)->transmission = transmission_0;
    (&_S1250)->ior = ior_1;
    (&_S1250)->absorption = absorption_0;
    (&_S1250)->specular_tint = specular_tint_0;
    (&_S1250)->specular_level = specular_level_0;
    (&_S1250)->translucent = translucent_0;
    (&_S1250)->sheen = sheen_2;
    (&_S1250)->sheen_roughness = sheen_roughness_0;
    (&_S1250)->anisotropy = anisotropy_0;
    (&_S1250)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1250)->tangent = tangent_2;
    (&_S1250)->velvet = velvet_0;
    (&_S1250)->toon = toon_2;
    (&_S1250)->dispersion = dispersion_0;
    (&_S1250)->coat = coat_3;
    (&_S1250)->coat_roughness = coat_roughness_0;
    (&_S1250)->coat_ior = coat_ior_0;
    (&_S1250)->coat_tint = coat_tint_0;
    (&_S1250)->coat_normal = coat_normal_0;
    return _S1250;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1251;
    (&_S1251)->scatter = scatter_1;
    (&_S1251)->extinction = extinction_1;
    (&_S1251)->g = g_2;
    return _S1251;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_5, float3  geometry_n_3, float geometry_offset_2, BSDFMaterial * material_18, bool skip_0, uint random_state_10, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0, uint closure_offset_0, uint closure_count_0)
{
    FKSurface _S1252;
    (&_S1252)->smooth_n = smooth_n_5;
    (&_S1252)->geometry_n = geometry_n_3;
    (&_S1252)->geometry_offset = geometry_offset_2;
    (&_S1252)->material = *material_18;
    (&_S1252)->skip = skip_0;
    (&_S1252)->random_state = random_state_10;
    (&_S1252)->coverage = coverage_0;
    (&_S1252)->encloses = encloses_0;
    (&_S1252)->volume = *volume_0;
    (&_S1252)->fills = fills_0;
    (&_S1252)->hair = hair_0;
    (&_S1252)->closure_offset = closure_offset_0;
    (&_S1252)->closure_count = closure_count_0;
    return _S1252;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_5, float u_1)
{
    float _S1253 = surface_5->coverage;
    bool _S1254 = u_1 < _S1253;
    if(_S1254)
    {
        return *surface_5;
    }
    float3  _S1255 = make_float3 (0.0f);
    float3  _S1256 = make_float3 (1.0f);
    BSDFMaterial _S1257 = Material_x24init_0(_S1255, _S1255, 0.0f, 0.0f, 0.0f, 0.0f, _S1255, _S1256, 1.0f, _S1255, _S1255, 0.5f, 0.0f, 0.0f, _S1255, 0.0f, _S1255, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1256, _S1255);
    BSDFMaterial material_19 = _S1257;
    (&material_19)->albedo = _S1256;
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
    bool _S1258 = transmission_1 > 0.0f;
    bool _S1259;
    if(_S1258)
    {
        _S1259 = true;
    }
    else
    {
        _S1259 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1260 = _slang_select(_S1259, 1.0f,-1.0f);
    return _S1260;
}

static __device__ bool arrivesBehind_0(float3  dir_13, float3  n_12)
{
    return (dot_0(dir_13, n_12)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_6, float3  dir_14)
{
    float3  _S1261 = surface_6->geometry_n;
    float _S1262 = facingSign((&surface_6->material)->transmission, surface_6->geometry_n, dir_14);
    FKSurface faced_0 = *surface_6;
    float3  _S1263 = surface_6->smooth_n * make_float3 (_S1262);
    (&faced_0)->smooth_n = _S1263;
    float3  _S1264 = _S1261 * make_float3 (_S1262);
    (&faced_0)->geometry_n = _S1264;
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
    float3  _S1265 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_2) * log_0(_S1265));
}

__device__ bool dispersive(BSDFMaterial material_20)
{
    bool _S1266 = (material_20.dispersion) > 0.0f;
    bool _S1267;
    if(_S1266)
    {
        _S1267 = (material_20.ior) != 1.0f;
    }
    else
    {
        _S1267 = false;
    }
    return _S1267;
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
        uint _S1268 = (low_1 + high_1 + 1U) / 2U;
        bool _S1269 = (WAVELENGTH_CDF_0[_S1268]) <= u_2;
        if(_S1269)
        {
            low_1 = _S1268;
        }
        else
        {
            uint _S1270 = _S1268 - 1U;
            high_1 = _S1270;
        }
    }
    uint _S1271 = low_1;
    float _S1272 = WAVELENGTH_CDF_0[low_1 + 1U] - WAVELENGTH_CDF_0[low_1];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_1) + (u_2 - WAVELENGTH_CDF_0[_S1271]) / _S1272), _S1272 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_7)
{
    float _S1273 = clamp_0((wavelength_7 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1274 = (U32_min((uint(_S1273)), (79U)));
    uint _S1275 = 3U * _S1274;
    float3  _S1276 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1275], WAVELENGTH_WEIGHTS_0[_S1275 + 1U], WAVELENGTH_WEIGHTS_0[_S1275 + 2U]);
    float3  _S1277 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1275 + 3U], WAVELENGTH_WEIGHTS_0[_S1275 + 4U], WAVELENGTH_WEIGHTS_0[_S1275 + 5U]);
    return _S1276 + (_S1277 - _S1276) * make_float3 (_S1273 - float(_S1274));
}

__device__ float blurOf(float filter_1, float min_pdf_1)
{
    float _S1278 = (F32_sqrt(((F32_sqrt((1.0f - filter_1 * min_pdf_1))) * 0.5f)));
    bool _S1279 = blurs(filter_1, min_pdf_1);
    float _S1280 = _slang_select(_S1279, _S1278,0.0f);
    return _S1280;
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_21)
{
    float _S1281 = rgb_to_greyscale(material_21->translucent);
    return _S1281 > 0.0f;
}

__device__ float dispersedIor(float ior_2, float dispersion_1, float wavelength_8)
{
    bool _S1282 = !(dispersion_1 > 0.0f);
    if(_S1282)
    {
        return ior_2;
    }
    float _S1283 = (ior_2 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    return ior_2 + _S1283 * (1.0f / (wavelength_8 * wavelength_8) - 2.89662933349609375f);
}

__device__ float2  vertexEta(BSDFMaterial material_22, float n_dot_v_0)
{
    bool _S1284 = n_dot_v_0 < 0.0f;
    float _S1285 = _slang_select(_S1284, material_22.ior,1.0f);
    float _S1286 = _slang_select(_S1284, 1.0f,material_22.ior);
    return make_float2 (_S1285, _S1286);
}

__device__ float2  wavelengthEta(BSDFMaterial material_23, float n_dot_v_1, float wavelength_9)
{
    BSDFMaterial refractive_0 = material_23;
    bool _S1287 = wavelength_9 > 0.0f;
    if(_S1287)
    {
        float _S1288 = dispersedIor(material_23.ior, material_23.dispersion, wavelength_9);
        (&refractive_0)->ior = _S1288;
    }
    float2  _S1289 = vertexEta(refractive_0, n_dot_v_1);
    return _S1289;
}

__device__ bool neeDecision(BSDFMaterial material_24, float n_dot_v_2, float eta_i_6, float eta_o_5)
{
    float _S1290 = fresnel((F32_abs((n_dot_v_2))), eta_i_6, eta_o_5);
    float3  _S1291 = mix_0(make_float3 (_S1290), material_24.albedo, material_24.metallic);
    float _S1292 = rgb_to_greyscale(_S1291);
    float _S1293 = (F32_max(((1.0f - _S1292) * (1.0f - material_24.metallic) * (1.0f - material_24.transmission)), (0.0f)));
    bool _S1294 = _S1293 > 0.03999999910593033f;
    bool _S1295;
    if(_S1294)
    {
        _S1295 = true;
    }
    else
    {
        _S1295 = (material_24.roughness) > 0.10000000149011612f;
    }
    return _S1295;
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
            BSDFMaterial _S1296 = (fkClosureMaterial((offset_3), (k_6)));
            BSDFMaterial _S1297 = pathMaterial(_S1296, wavelength_10);
            BSDFMaterial _S1298 = blurred(_S1297, blur_3);
            bool _S1299 = neeDecision(_S1298, n_dot_v_3, eta_i_7, eta_o_6);
            nee_0 = _S1299;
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
    MediumSides _S1300;
    (&_S1300)->behind = *behind_1;
    (&_S1300)->front = *front_0;
    (&_S1300)->fillings = fillings_1;
    (&_S1300)->face = face_1;
    return _S1300;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_7, FKMedium * medium_0, uint filling_0, float3  dir_15, FKMedium * outside_0)
{
    float3  _S1301 = surface_7->geometry_n;
    MediumSides _S1302 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_7->geometry_n);
    MediumSides sides_0 = _S1302;
    bool _S1303 = surface_7->encloses;
    if(_S1303)
    {
        (&sides_0)->behind = surface_7->volume;
        *&((&(&sides_0)->fillings)->x) = surface_7->fills;
        bool _S1304 = (dot_0(dir_15, _S1301)) > 0.0f;
        if(_S1304)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_8, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_16, uint depth_4, uint lobe_3, float length_3, float width_2, FKHit * own_1, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1305 = surface_8->geometry_n;
    ShadowContext _S1306 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_8->geometry_n, depth_4, lobe_3, true, length_3, width_2, own_1, fiber_1);
    bool _S1307 = surface_8->encloses;
    ShadowContext context_4;
    if(_S1307)
    {
        FKSurface faced_1 = *surface_8;
        float3  _S1308 = - _S1305;
        float3  _S1309 = _slang_select(turned_0, _S1308,_S1305);
        (&faced_1)->geometry_n = _S1309;
        FKMedium _S1310 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1311 = faced_1;
        FKMedium _S1312 = _S1310;
        MediumSides _S1313 = mediumSides_0(&_S1311, &_S1312, filling_1, dir_16, outside_1);
        ShadowContext _S1314 = ShadowContext_x24init_0(_S1313.behind.extinction, _S1313.front.extinction, _S1313.fillings, _S1305, depth_4, lobe_3, true, length_3, width_2, own_1, fiber_1);
        if(turned_0)
        {
            uint2  _S1315 = _S1313.fillings;
            ShadowContext _S1316 = ShadowContext_x24init_0(_S1313.front.extinction, _S1313.behind.extinction, uint2 {_S1315.y, _S1315.x}, _S1305, depth_4, lobe_3, true, length_3, width_2, own_1, fiber_1);
            context_4 = _S1316;
        }
        else
        {
            context_4 = _S1314;
        }
    }
    else
    {
        context_4 = _S1306;
    }
    return context_4;
}

__device__ __noinline__ float3  closuresBSDF(float3  in_dir_8, float3  out_dir_2, float3  n_13, uint offset_4, uint count_5, float wavelength_11, float blur_4, uint mask_4, float eta_i_8, float eta_o_7, bool refracted_6, uint random_state_11, float * density_6)
{
    float3  _S1317;
    uint i_21;
    FixedArray<float3 , 6>  terms_4;
    FixedArray<float, 6>  pdfs_5;
    for(;;)
    {
        float3  _S1318 = make_float3 (0.0f);
        _S1317 = _S1318;
        FixedArray<float3 , 6>  _S1319 = { { _S1318, _S1318, _S1318, _S1318, _S1318, _S1318 } };
        terms_4[int(0)] = _S1318;
        terms_4[int(1)] = _S1318;
        terms_4[int(2)] = _S1318;
        terms_4[int(3)] = _S1318;
        terms_4[int(4)] = _S1318;
        terms_4[int(5)] = _S1318;
        FixedArray<float, 6>  _S1320 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S1321 = (fkClosureWeight((offset_4), (k_8)));
            float total_3 = total_2 + _S1321;
            uint k_9 = k_8 + 1U;
            k_8 = k_9;
            total_2 = total_3;
        }
        bool _S1322 = !(total_2 > 0.0f);
        if(_S1322)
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
            BSDFMaterial _S1323 = (fkClosureMaterial((offset_4), (k_8)));
            BSDFMaterial _S1324 = pathMaterial(_S1323, wavelength_11);
            BSDFMaterial _S1325 = blurred(_S1324, blur_4);
            Facets _S1326 = drawFacets(in_dir_8, n_13, _S1325, random_state_11);
            FixedArray<float3 , 6>  throughputs_2;
            FixedArray<float, 6>  lp_1;
            BSDF(in_dir_8, out_dir_2, n_13, _S1325, eta_i_8, eta_o_7, refracted_6, _S1326, &throughputs_2, &lp_1);
            float _S1327 = (fkClosureWeight((offset_4), (k_8)));
            uint _S1328 = droppedLobes(mask_4, _S1325);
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
                bool _S1329 = (lp_1[i_21]) > 0.0f;
                if(_S1329)
                {
                    float3  _S1330 = make_float3 (_S1327) * throughputs_2[i_21] * make_float3 (lp_1[i_21]);
                    bool _S1331 = ((_S1328 >> i_21) & 1U) == 1U;
                    float3  _S1332 = _slang_select(_S1331, _S1318,_S1330);
                    float3  _S1333 = terms_4[i_21] + _S1332;
                    terms_4[i_21] = _S1333;
                    float _S1334 = _S1327 / total_2 * lp_1[i_21];
                    float _S1335 = pdfs_5[i_21] + _S1334;
                    pdfs_5[i_21] = _S1335;
                    float _S1336 = *density_6 + _S1334;
                    *density_6 = _S1336;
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
    float3  f_9 = _S1317;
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

static __device__ float3  closuresLight_0(float3  in_dir_9, TreeSample * light_2, FKSurface * surface_9, float wavelength_12, float blur_5, uint mask_5, float2  eta_3, bool competing_4)
{
    float3  _S1337 = light_2->dir;
    bool _S1338 = (dot_0(surface_9->geometry_n, - in_dir_9) * dot_0(surface_9->geometry_n, light_2->dir)) <= 0.0f;
    float density_7;
    float3  _S1339 = closuresBSDF(in_dir_9, _S1337, surface_9->smooth_n, surface_9->closure_offset, surface_9->closure_count, wavelength_12, blur_5, mask_5, eta_3.x, eta_3.y, _S1338, surface_9->random_state, &density_7);
    bool _S1340;
    if(competing_4)
    {
        _S1340 = (light_2->density) != 0.0f;
    }
    else
    {
        _S1340 = false;
    }
    float3  _S1341 = _S1339 * light_2->radiance;
    float _S1342 = light_2->density * light_2->density;
    float _S1343 = _S1342 / (_S1342 + density_7 * density_7);
    float _S1344 = _slang_select(_S1340, _S1343,1.0f);
    return _S1341 * make_float3 (_S1344);
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_10, TreeSample * light_3, float3  smooth_n_6, float3  geometry_n_4, BSDFMaterial * material_25, float eta_i_9, float eta_o_8, bool competing_5, Facets * facets_3, uint mask_6)
{
    float3  _S1345 = light_3->dir;
    bool _S1346 = (dot_0(geometry_n_4, - in_dir_10) * dot_0(geometry_n_4, light_3->dir)) <= 0.0f;
    FixedArray<float3 , 6>  throughputs_3;
    FixedArray<float, 6>  pdfs_6;
    BSDF(in_dir_10, _S1345, smooth_n_6, *material_25, eta_i_9, eta_o_8, _S1346, *facets_3, &throughputs_3, &pdfs_6);
    bool _S1347;
    if(competing_5)
    {
        _S1347 = (light_3->density) != 0.0f;
    }
    else
    {
        _S1347 = false;
    }
    float3  _S1348 = make_float3 (0.0f);
    uint _S1349 = droppedLobes(mask_6, *material_25);
    uint i_24 = 0U;
    float3  f_11 = _S1348;
    for(;;)
    {
        if(i_24 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1350 = (pdfs_6[i_24]) > 0.0f;
        bool _S1351;
        if(_S1350)
        {
            _S1351 = ((_S1349 >> i_24) & 1U) == 0U;
        }
        else
        {
            _S1351 = false;
        }
        if(_S1351)
        {
            float3  f_12;
            if(_S1347)
            {
                float _S1352 = light_3->density;
                float _S1353 = pdfs_6[i_24] / light_3->density;
                float3  f_13 = f_11 + throughputs_3[i_24] * make_float3 (pdfs_6[i_24]) / make_float3 (_S1352 * (1.0f + _S1353 * _S1353));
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
    float3  _S1354 = f_11 * light_3->radiance;
    float3  _S1355 = _S1354 * make_float3 (light_3->density);
    float3  _S1356 = _slang_select(_S1347, _S1355,_S1354);
    return _S1356;
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_2, uint random_state_12, bool refracted_7, uint lobe_4, float pdf_6)
{
    SampleBSDF _S1357;
    (&_S1357)->unit_direction = unit_direction_1;
    (&_S1357)->throughput = throughput_2;
    (&_S1357)->random_state = random_state_12;
    (&_S1357)->refracted = refracted_7;
    (&_S1357)->lobe = lobe_4;
    (&_S1357)->pdf = pdf_6;
    return _S1357;
}

struct ClosurePick_0
{
    BSDFMaterial material_26;
    Facets facets_4;
    float total_4;
};

static __device__ ClosurePick_0 ClosurePick_x24init_0(BSDFMaterial * material_27, Facets * facets_5, float total_5)
{
    ClosurePick_0 _S1358;
    (&_S1358)->material_26 = *material_27;
    (&_S1358)->facets_4 = *facets_5;
    (&_S1358)->total_4 = total_5;
    return _S1358;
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
        float _S1359 = (fkClosureWeight((offset_5), (k_11)));
        float total_7 = total_6 + _S1359;
        uint k_12 = k_11 + 1U;
        k_11 = k_12;
        total_6 = total_7;
    }
    float3  _S1360 = make_float3 (0.0f);
    float3  _S1361 = make_float3 (1.0f);
    Facets _S1362 = Facets_x24init_0(_S1360, _S1360);
    BSDFMaterial _S1363 = Material_x24init_0(_S1360, _S1360, 0.0f, 0.0f, 0.0f, 0.0f, _S1360, _S1361, 1.0f, _S1360, _S1360, 0.5f, 0.0f, 0.0f, _S1360, 0.0f, _S1360, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1361, _S1360);
    Facets _S1364 = _S1362;
    ClosurePick_0 _S1365 = ClosurePick_x24init_0(&_S1363, &_S1364, 0.0f);
    ClosurePick_0 picked_0 = _S1365;
    (&picked_0)->total_4 = total_6;
    bool _S1366 = !(total_6 > 0.0f);
    if(_S1366)
    {
        return picked_0;
    }
    Random _S1367 = draw(random_state_13, 2147483650U);
    float _S1368 = _S1367.value * total_6;
    uint pick_2 = 0U;
    float u_3 = _S1368;
    for(;;)
    {
        uint _S1369 = pick_2 + 1U;
        if(_S1369 < count_6)
        {
        }
        else
        {
            break;
        }
        float _S1370 = (fkClosureWeight((offset_5), (pick_2)));
        bool _S1371 = !(u_3 >= _S1370);
        if(_S1371)
        {
            break;
        }
        float u_4 = u_3 - _S1370;
        pick_2 = _S1369;
        u_3 = u_4;
    }
    BSDFMaterial _S1372 = (fkClosureMaterial((offset_5), (pick_2)));
    BSDFMaterial _S1373 = pathMaterial(_S1372, wavelength_13);
    BSDFMaterial _S1374 = blurred(_S1373, blur_6);
    (&picked_0)->material_26 = _S1374;
    Facets _S1375 = drawFacets(in_dir_11, smooth_n_7, (&picked_0)->material_26, random_state_13);
    (&picked_0)->facets_4 = _S1375;
    return picked_0;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_11, float3  n_i_11, float n_i_dot_v_3, BSDFMaterial material_28, Weights w_15, uint random_state_14)
{
    float2  _S1376 = drawPair(random_state_14, 3U);
    float _S1377 = _S1376.x;
    float _S1378 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1377 * _S1377))))));
    float _S1379 = 6.28318548202514648f * _S1376.y;
    float3  _S1380 = tangentToWorld(make_float3 (_S1378 * (F32_cos((_S1379))), _S1377, _S1378 * (F32_sin((_S1379)))), n_i_11);
    float3  _S1381 = _S1380 + v_11;
    float3  _S1382 = ((((_S1381)) * make_float3(rnorm3df(((_S1381)).x, ((_S1381)).y, ((_S1381)).z))));
    float3  _S1383 = sheenVelvetBSDF(_S1380, v_11, _S1382, n_i_11, material_28, w_15);
    float _S1384 = sheenVelvetPDF(_S1377, n_i_dot_v_3, w_15);
    return SampleBSDF_x24init_0(_S1380, _S1383, random_state_14, false, 4U, _S1384);
}

__device__ __forceinline__ SampleBSDF coatSample(float3  in_dir_12, float3  v_12, float3  coat_h_4, CoatFrame coat_frame_5, Weights w_16, uint random_state_15)
{
    float3  _S1385 = reflect_0(in_dir_12, coat_h_4);
    float3  _S1386 = ((((_S1385)) * make_float3(rnorm3df(((_S1385)).x, ((_S1385)).y, ((_S1385)).z))));
    float3  _S1387 = coatBSDF(w_16);
    float _S1388 = coatPDF(v_12, coat_h_4, coat_frame_5, w_16);
    return SampleBSDF_x24init_0(_S1386, _S1387, random_state_15, false, 5U, _S1388);
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1389 = (F32_sqrt((random_1_0)));
    float _S1390 = 6.28318548202514648f * random_2_0;
    float _S1391 = _S1389 * (F32_cos((_S1390)));
    float _S1392 = _S1389 * (F32_sin((_S1390)));
    float _S1393 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1391 * _S1391 - _S1392 * _S1392))))));
    return make_float3 (_S1391, _S1393, _S1392);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_5, float3  n_i_12, float n_i_dot_v_4, BSDFMaterial material_29, Weights w_17, uint random_state_16)
{
    float2  _S1394 = drawPair(random_state_16, 3U);
    float3  _S1395 = sampleCosWeightedHemisphere(_S1394.x, _S1394.y);
    bool _S1396 = u_5 < (w_17.p_diffuse * w_17.translucent_share);
    float _S1397 = _S1395.y;
    float _S1398 = - _S1397;
    float _S1399 = _slang_select(_S1396, _S1398,_S1397);
    float3  _S1400 = tangentToWorld(make_float3 (_S1395.x, _S1399, _S1395.z), n_i_12);
    float3  _S1401 = diffuseBSDF(_S1400, n_i_12, material_29, w_17);
    float _S1402 = diffusePDF(_S1399, n_i_dot_v_4, material_29, w_17);
    return SampleBSDF_x24init_0(_S1400, _S1401, random_state_16, _S1396, 0U, _S1402);
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_13, ToonProfile profile_3, Weights w_18, uint random_state_17)
{
    float2  _S1403 = drawPair(random_state_17, 3U);
    float _S1404 = _S1403.x * profile_3.norm / 6.28318548202514648f;
    float core_0;
    if(profile_3.glossy)
    {
        float _S1405 = (F32_acos((clamp_0(1.0f - _S1404, -1.0f, 1.0f))));
        core_0 = _S1405;
    }
    else
    {
        float _S1406 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1404)))), (1.0f))))));
        core_0 = _S1406;
    }
    float _S1407 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1408 = core_0 < (profile_3.a);
    float _S1409 = _slang_select(_S1408, core_0,_S1407);
    float t_7 = _S1409;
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
        float _S1410 = toonP(t_7, profile_3.a, profile_3.s);
        float _S1411 = _S1410 * (F32_sin((t_7)));
        float _S1412 = (F32_cos((t_7)));
        float _S1413 = _slang_select(profile_3.glossy, 1.0f,_S1412);
        float _S1414 = _S1411 * _S1413;
        float _S1415 = toonIntegral(t_7, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1416 = (_S1415 - _S1404) / _S1414;
        bool _S1417 = _S1414 > 0.0f;
        float _S1418 = _slang_select(_S1417, _S1416,0.0f);
        float _S1419 = clamp_0(t_7 - _S1418, 0.0f, profile_3.b);
        int k_14 = k_13 + int(1);
        t_7 = _S1419;
        k_13 = k_14;
    }
    float _S1420 = 6.28318548202514648f * _S1403.y;
    float _S1421 = (F32_sin((t_7)));
    float3  _S1422 = tangentToWorld(make_float3 (_S1421 * (F32_cos((_S1420))), (F32_cos((t_7))), _S1421 * (F32_sin((_S1420)))), profile_3.axis);
    float3  _S1423 = toonBSDF(_S1422, n_i_13, profile_3, w_18);
    bool _S1424 = (dot_0(n_i_13, _S1422)) < 0.0f;
    float _S1425 = toonPDF(_S1422, n_i_13, profile_3, w_18);
    return SampleBSDF_x24init_0(_S1422, _S1423, random_state_17, _S1424, 6U, _S1425);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_2, float3  n_i_14, float alpha_7, AnisotropicFrame frame_5, BSDFMaterial material_30, Weights w_19, float pdf_h_2, float eta_i_10, float eta_o_9, uint random_state_18)
{
    float _S1426 = maskingG1(w_19.refracted, n_i_14, -1.0f, alpha_7, frame_5);
    float3  _S1427 = refractBSDF(_S1426, material_30, w_19);
    float _S1428 = refractPDF(dot_0(w_19.refracted, ggx_n_2), pdf_h_2, w_19, eta_i_10, eta_o_9);
    return SampleBSDF_x24init_0(w_19.refracted, _S1427, random_state_18, true, 1U, _S1428);
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_13, float3  ggx_n_3, float3  n_i_15, float alpha_8, AnisotropicFrame frame_6, Weights w_20, float pdf_h_3, uint random_state_19)
{
    float3  _S1429 = reflect_0(in_dir_13, ggx_n_3);
    float3  _S1430 = ((((_S1429)) * make_float3(rnorm3df(((_S1429)).x, ((_S1429)).y, ((_S1429)).z))));
    float _S1431 = maskingG1(_S1430, n_i_15, 1.0f, alpha_8, frame_6);
    float3  _S1432 = reflectBSDF(_S1431, w_20);
    float _S1433 = reflectPDF(pdf_h_3, w_20);
    return SampleBSDF_x24init_0(_S1430, _S1432, random_state_19, false, 2U, _S1433);
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_14, float3  n_14, BSDFMaterial material_31, float eta_i_11, float eta_o_10, Facets facets_6, uint random_init_0, float2  screen_space_0)
{
    float3  _S1434 = negate_0(in_dir_14);
    float _S1435 = dot_0(n_14, _S1434);
    float _S1436 = sign_0(_S1435);
    float3  n_i_16 = n_14 * make_float3 (_S1436);
    float _S1437 = (F32_abs((_S1435)));
    float _S1438 = material_31.roughness;
    float _S1439 = _S1438 * _S1438;
    AnisotropicFrame _S1440 = anisotropicFrame(material_31, n_i_16);
    SheenProfile _S1441 = sheenProfile(_S1434, n_i_16, material_31);
    CoatFrame _S1442 = coatFrame(material_31, n_i_16);
    float3  _S1443 = coatSeries(_S1442, material_31);
    Weights _S1444 = lobeWeights(in_dir_14, _S1434, n_i_16, facets_6.h, facets_6.coat_h, facets_6.h, facets_6.coat_h, _S1440, _S1441, _S1442, _S1443, material_31, eta_i_11, eta_o_10);
    Random _S1445 = draw(random_init_0, 2U);
    bool _S1446 = (_S1445.value) < (_S1444.p_sheen_velvet);
    if(_S1446)
    {
        SampleBSDF _S1447 = sheenVelvetSample(_S1434, n_i_16, _S1437, material_31, _S1444, _S1445.state);
        return _S1447;
    }
    float _S1448 = _S1445.value - _S1444.p_sheen_velvet;
    bool _S1449 = _S1448 < (_S1444.p_coat);
    if(_S1449)
    {
        SampleBSDF _S1450 = coatSample(in_dir_14, _S1434, facets_6.coat_h, _S1442, _S1444, _S1445.state);
        return _S1450;
    }
    float _S1451 = _S1448 - _S1444.p_coat;
    bool _S1452 = _S1451 < (_S1444.p_diffuse);
    if(_S1452)
    {
        SampleBSDF _S1453 = diffuseSample(_S1451, n_i_16, _S1437, material_31, _S1444, _S1445.state);
        return _S1453;
    }
    bool _S1454 = _S1451 < (_S1444.p_diffuse + _S1444.p_toon);
    if(_S1454)
    {
        ToonProfile _S1455 = toonProfile(_S1434, n_i_16, material_31);
        SampleBSDF _S1456 = toonSample(n_i_16, _S1455, _S1444, _S1445.state);
        return _S1456;
    }
    float _S1457 = vndfPDF(_S1434, facets_6.h, n_i_16, _S1437, _S1439, _S1440, _S1444.v_dot_h);
    bool _S1458 = (_S1451 - _S1444.p_toon) < (_S1444.p_diffuse + _S1444.p_refract);
    if(_S1458)
    {
        SampleBSDF _S1459 = refractSample(facets_6.h, n_i_16, _S1439, _S1440, material_31, _S1444, _S1457, eta_i_11, eta_o_10, _S1445.state);
        return _S1459;
    }
    SampleBSDF _S1460 = reflectSample(in_dir_14, facets_6.h, n_i_16, _S1439, _S1440, _S1444, _S1457, _S1445.state);
    return _S1460;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_15, float3  out_dir_3, float3  n_15, float eta_i_12, float eta_o_11)
{
    float3  _S1461 = negate_0(in_dir_15);
    float3  _S1462 = negate_0(make_float3 (eta_i_12) * _S1461 + make_float3 (eta_o_11) * out_dir_3);
    float3  _S1463 = ((((_S1462)) * make_float3(rnorm3df(((_S1462)).x, ((_S1462)).y, ((_S1462)).z))));
    float _S1464 = sign_0(dot_0(n_15, _S1461));
    float _S1465 = sign_0(dot_0(_S1462, n_15 * make_float3 (_S1464)));
    return _S1463 * make_float3 (_S1465);
}

static __device__ __noinline__ float closuresDensity_0(float3  in_dir_16, float3  out_dir_4, float3  n_16, uint offset_6, uint count_7, float wavelength_14, float blur_7, float eta_i_13, float eta_o_12, bool refracted_8, uint random_state_20)
{
    float density_8;
    FixedArray<float3 , 6>  terms_5;
    FixedArray<float, 6>  pdfs_7;
    for(;;)
    {
        float3  _S1466 = make_float3 (0.0f);
        FixedArray<float3 , 6>  _S1467 = { { _S1466, _S1466, _S1466, _S1466, _S1466, _S1466 } };
        terms_5[int(0)] = _S1466;
        terms_5[int(1)] = _S1466;
        terms_5[int(2)] = _S1466;
        terms_5[int(3)] = _S1466;
        terms_5[int(4)] = _S1466;
        terms_5[int(5)] = _S1466;
        FixedArray<float, 6>  _S1468 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S1469 = (fkClosureWeight((offset_6), (k_15)));
            float total_9 = total_8 + _S1469;
            uint k_16 = k_15 + 1U;
            k_15 = k_16;
            total_8 = total_9;
        }
        bool _S1470 = !(total_8 > 0.0f);
        if(_S1470)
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
            BSDFMaterial _S1471 = (fkClosureMaterial((offset_6), (k_15)));
            BSDFMaterial _S1472 = pathMaterial(_S1471, wavelength_14);
            BSDFMaterial _S1473 = blurred(_S1472, blur_7);
            Facets _S1474 = drawFacets(in_dir_16, n_16, _S1473, random_state_20);
            FixedArray<float3 , 6>  throughputs_4;
            FixedArray<float, 6>  lp_2;
            BSDF(in_dir_16, out_dir_4, n_16, _S1473, eta_i_13, eta_o_12, refracted_8, _S1474, &throughputs_4, &lp_2);
            float _S1475 = (fkClosureWeight((offset_6), (k_15)));
            uint _S1476 = droppedLobes(0U, _S1473);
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
                bool _S1477 = (lp_2[i_26]) > 0.0f;
                if(_S1477)
                {
                    float3  _S1478 = make_float3 (_S1475) * throughputs_4[i_26] * make_float3 (lp_2[i_26]);
                    bool _S1479 = ((_S1476 >> i_26) & 1U) == 1U;
                    float3  _S1480 = _slang_select(_S1479, _S1466,_S1478);
                    float3  _S1481 = terms_5[i_26] + _S1480;
                    terms_5[i_26] = _S1481;
                    float _S1482 = _S1475 / total_8 * lp_2[i_26];
                    float _S1483 = pdfs_7[i_26] + _S1482;
                    pdfs_7[i_26] = _S1483;
                    float density_10 = density_8 + _S1482;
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
    uint _S1484 = insertBits_0(suffix_0, 0U, 24U, 5U);
    uint _S1485 = (limits_1 | 545392672U) - (counts_6 & 3749574623U) - _S1484;
    uint _S1486 = extractBits_0(counts_6, 24U, 5U);
    uint _S1487 = extractBits_0(suffix_0, 24U, 5U);
    bool _S1488 = _S1486 == _S1487;
    bool _S1489;
    if(_S1488)
    {
        _S1489 = (_S1485 & 545392672U) == 545392672U;
    }
    else
    {
        _S1489 = false;
    }
    return _S1489;
}

__device__ uint bounceKind(uint lobe_5, bool through_3)
{
    bool _S1490 = lobe_5 == 0U;
    bool _S1491;
    if(_S1490)
    {
        _S1491 = true;
    }
    else
    {
        _S1491 = lobe_5 == 4U;
    }
    if(_S1491)
    {
        _S1491 = true;
    }
    else
    {
        _S1491 = lobe_5 == 6U;
    }
    uint _S1492 = _slang_select(_S1491, 0U,6U);
    bool _S1493 = lobe_5 == 1U;
    if(_S1493)
    {
        _S1491 = true;
    }
    else
    {
        _S1491 = through_3;
    }
    uint _S1494 = _slang_select(_S1491, 12U,_S1492);
    return _S1494;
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
    int _S1495;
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
    float3  _S1496 = make_float3 (0.0f);
    Shift _S1497 = Shift_x24init_0(_S1496, 0.0f);
    uint _S1498 = extractBits_0((&r_7)->path, 0U, 5U);
    uint _S1499 = extractBits_0((&r_7)->path, 5U, 5U);
    uint _S1500 = extractBits_0((&r_7)->path, 10U, 2U);
    uint _S1501 = extractBits_0((&r_7)->path, 12U, 3U);
    uint _S1502 = _S1499 - 1U;
    bool _S1503 = _S1501 == 3U;
    uint _S1504 = _slang_select(_S1503, 1U,0U);
    uint _S1505 = _S1498 + _S1504;
    bool _S1506 = _S1500 == 0U;
    uint _S1507 = _slang_select(_S1506, _S1505,_S1502);
    FKHit _S1508 = (fcptReservoirHit((r_7)));
    Domain _S1509 = dom_4;
    Reservoir _S1510 = r_7;
    float3  _S1511 = _S1509.x1 - _S1509.x0;
    float3  _S1512 = ((((_S1511)) * make_float3(rnorm3df(((_S1511)).x, ((_S1511)).y, ((_S1511)).z))));
    FKRay _S1513 = Ray_x24init_0(_S1509.x1, _S1512);
    FKRay ray_3 = _S1513;
    FKHit hit_3 = _S1509.hit;
    float3  scatter_in_0 = _S1496;
    float3  _S1514 = make_float3 (1.0f);
    float3  weight_2 = _S1514;
    float3  glowed_0 = _S1496;
    float3  extinction_in_0 = _S1496;
    float g_in_0 = 0.0f;
    uint filling_2 = 4294967295U;
    float width_6 = _S1509.width + _S1509.spread * length_0(_S1511);
    NEEVertex _S1515 = NEEVertex_x24init_0(true, 0.0f, _S1496, _S1496, _S1496);
    NEEVertex nee_vertex_1 = _S1515;
    Vertex _S1516 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    Vertex prev_1 = _S1516;
    Reservoir _S1517 = (Reservoir{});
    Reservoir chain_1 = _S1517;
    (&chain_1)->seed = _S1510.seed;
    uint _S1518 = extractBits_0(_S1510.path, 24U, 8U);
    uint strata_1 = insertBits_0(0U, _S1518, 24U, 8U);
    (&chain_1)->path = strata_1;
    uint _S1519 = (fcptMaxBounces());
    bool _S1520 = !sel_4->sums;
    uint last_b_0;
    if(_S1520)
    {
        uint _S1521 = (U32_min((_S1519), (30U)));
        last_b_0 = _S1521;
    }
    else
    {
        last_b_0 = _S1519;
    }
    float _S1522 = (fcptFilterGlossy());
    float _S1523 = 1.0f / _S1522;
    float _S1524 = (fcptFilterGlossy());
    bool _S1525 = _S1524 > 0.0f;
    float _S1526 = _slang_select(_S1525, _S1523,4.294967296e+09f);
    uint _S1527 = (fcptCaustics());
    bool _S1528 = (_S1527 & 1U) != 0U;
    uint _S1529 = _slang_select(_S1528, 0U,36U);
    bool _S1530 = (_S1527 & 2U) != 0U;
    uint _S1531 = _slang_select(_S1530, 0U,2U);
    uint _S1532 = _S1529 | _S1531;
    uint _S1533 = (fcptBounceLimits());
    uint _S1534 = extractBits_0(_S1533, 24U, 5U);
    bool _S1535 = _S1534 > 0U;
    uint limits_2;
    if(_S1535)
    {
        uint limits_3 = _S1533 - 16777216U;
        limits_2 = limits_3;
    }
    else
    {
        limits_2 = _S1533;
    }
    (&ray_3)->origin = (&dom_4)->x0;
    float _S1536 = length_0((&dom_4)->x1 - (&dom_4)->x0);
    (&hit_3)->distance = _S1536;
    FKMedium _S1537 = (fcptCameraMedium(((&ray_3)->unit_direction), ((&hit_3)->distance), (&filling_2)));
    uint _S1538 = filling_2;
    bool _S1539 = (fcptVaryingUsed());
    uint _S1540 = _slang_select(_S1539, _S1538,4294967295U);
    filling_2 = _S1540;
    scatter_in_0 = _S1537.scatter;
    extinction_in_0 = _S1537.extinction;
    g_in_0 = _S1537.g;
    Domain _S1541 = dom_4;
    Reservoir _S1542 = r_7;
    Reservoir _S1543 = chain_1;
    uint _S1544 = filling_2;
    for(;;)
    {
        bool _S1545 = (fcptVaryingUsed());
        if(_S1545)
        {
            path_done_0 = _S1544 != 4294967295U;
        }
        else
        {
            path_done_0 = false;
        }
        if(path_done_0)
        {
            float _S1546 = (fcptMajorant((_S1544)));
            bool _S1547 = _S1546 > 0.0f;
            collides_0 = _S1547;
        }
        else
        {
            bool _S1548 = any_0(scatter_in_0 > make_float3 (0.0f));
            collides_0 = _S1548;
        }
        if(replay_1)
        {
            layered_0 = 4294967295U == _S1507;
        }
        else
        {
            layered_0 = false;
        }
        if(layered_0)
        {
            layered_0 = _S1500 == 1U;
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
            ended_0 = _S1497;
            min_pdf_2 = 4.294967296e+09f;
            counts_7 = 0U;
            sky_pdf_1 = 0.0f;
            spread_1 = _S1509.spread;
            width_3 = _S1541.width;
            density_11 = 1.0f;
            throughput_3 = _S1514;
            b_5 = 4294967295U;
            path_done_0 = true;
            break;
        }
        bool _S1549 = (&prev_1)->rough;
        if(_S1549)
        {
            layered_0 = !collides_0;
        }
        else
        {
            layered_0 = false;
        }
        (&prev_1)->rough = layered_0;
        uint _S1550 = stream(_S1542.seed, 384U);
        uint tracking_0 = _S1550;
        weight_2 = _S1514;
        glowed_0 = _S1496;
        b_5 = 4294967295U;
        spectral_weight_1 = _S1514;
        density_11 = 1.0f;
        counts_7 = 0U;
        spread_1 = _S1509.spread;
        width_3 = _S1541.width;
        min_pdf_2 = 4.294967296e+09f;
        sky_pdf_1 = 0.0f;
        for(;;)
        {
            if(((&hit_3)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S1495 = int(1);
                break;
            }
            float _S1551 = (&hit_3)->distance;
            if(path_done_0)
            {
                float3  _S1552 = (&ray_3)->origin;
                float3  _S1553 = (&ray_3)->unit_direction;
                float _S1554 = (&hit_3)->distance;
                bool _S1555 = b_5 == 4294967295U;
                uint _S1556 = _slang_select(_S1555, 0U,b_5);
                uint _S1557 = (&prev_1)->lobe;
                uint _S1558 = _slang_select(_S1555, 3U,_S1557);
                float _S1559 = (fcptTrackMedium((_S1544), (_S1552), (_S1553), (_S1554), (&tracking_0), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1556), (_S1558), (_S1555)));
                wavelength_15 = _S1559;
            }
            else
            {
                if(collides_0)
                {
                    uint _S1560 = noiseAddress(_S1542.seed, b_5);
                    Random _S1561 = draw(_S1560, 10U);
                    float _S1562 = 3.0f * _S1561.value;
                    uint _S1563 = (U32_min((uint(_S1562)), (2U)));
                    float _S1564 = - (F32_log((1.0f - (_S1562 - float(_S1563))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S1563);
                    wavelength_15 = _S1564;
                }
                else
                {
                    wavelength_15 = _S1551;
                }
            }
            bool _S1565 = !(wavelength_15 < ((&hit_3)->distance));
            if(_S1565)
            {
                _S1495 = int(1);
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
                float3  _S1566 = pathColor(spectral_weight_1 * glowed_0, _S1514, 0.0f);
                float3  _S1567 = _S1566 / make_float3 (density_11);
                float3  _S1568 = sel_4->glow + _S1567;
                sel_4->glow = _S1568;
            }
            else
            {
            }
            glowed_0 = _S1496;
            uint b_7 = b_5 + 1U;
            bool _S1569 = b_7 > last_b_0;
            if(_S1569)
            {
                passed_0 = true;
            }
            else
            {
                bool _S1570 = withinLimits(counts_7, limits_2);
                passed_0 = !_S1570;
            }
            if(passed_0)
            {
                _S1495 = int(0);
                ended_0 = _S1497;
                wavelength_15 = spread_1;
                threshold_0 = width_3;
                throughput_3 = spectral_weight_1;
                layer_1 = b_7;
                break;
            }
            float3  _S1571 = (&ray_3)->origin + make_float3 (wavelength_15) * (&ray_3)->unit_direction;
            (&ray_3)->origin = _S1571;
            bool _S1572 = !path_done_0;
            if(_S1572)
            {
                float3  _S1573 = flightWeight_0(scatter_in_0, extinction_in_0, wavelength_15, true);
                float3  _S1574 = spectral_weight_1 * _S1573;
                throughput_3 = _S1574;
            }
            else
            {
                float3  _S1575 = spectral_weight_1 * weight_2;
                throughput_3 = _S1575;
            }
            uint _S1576 = stream(_S1542.seed, b_7 + 320U);
            tracking_0 = _S1576;
            weight_2 = _S1514;
            float width_7 = width_3 + spread_1 * wavelength_15;
            float _S1577 = spread_1 + 3.14159274101257324f;
            bool _S1578 = !replay_1;
            if(_S1578)
            {
                diffused_0 = true;
            }
            else
            {
                bool _S1579 = b_7 == _S1507;
                if(_S1579)
                {
                    diffused_0 = _S1572;
                }
                else
                {
                    diffused_0 = false;
                }
            }
            if(diffused_0)
            {
                float3  _S1580 = (&ray_3)->origin;
                float3  _S1581 = (&ray_3)->unit_direction;
                float3  _S1582 = (&ray_3)->unit_direction;
                uint _S1583 = noiseAddress(_S1542.seed, b_7);
                float3  _S1584 = extinction_in_0;
                float3  _S1585 = extinction_in_0;
                uint2  _S1586 = make_uint2 (_S1544);
                float3  _S1587 = (&ray_3)->unit_direction;
                uint _S1588 = arrivalLobe_0(b_7, (&prev_1)->lobe);
                FKHit _S1589 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1590 = _S1589;
                ShadowContext _S1591 = ShadowContext_x24init_0(_S1584, _S1585, _S1586, _S1587, b_7, _S1588, false, wavelength_15, width_7, &_S1590, false);
                ShadowContext _S1592 = _S1591;
                TreeSample _S1593 = sampleLightTree_0(_S1580, _S1581, _S1582, 0.0f, true, _S1583, &_S1592);
                float _S1594 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S1593.dir));
                bool _S1595 = b_7 < last_b_0;
                if(_S1595)
                {
                    turned_1 = (_S1593.density) > 0.0f;
                }
                else
                {
                    turned_1 = false;
                }
                float _S1596 = _slang_select(turned_1, _S1594,0.0f);
                float3  _S1597 = throughput_3 * _S1593.radiance;
                float _S1598 = powerHeuristic(_S1593.density, _S1596);
                float3  _S1599 = pathColor(_S1597 * make_float3 (_S1594 * _S1598), _S1514, 0.0f);
                chain_throughput_1 = _S1599;
            }
            else
            {
                chain_throughput_1 = _S1496;
            }
            if(replay_1)
            {
                turned_1 = b_7 == _S1507;
            }
            else
            {
                turned_1 = false;
            }
            if(turned_1)
            {
                bool _S1600 = _S1500 == 2U;
                if(_S1600)
                {
                    float _S1601 = resamplingTarget(chain_throughput_1);
                    path_done_0 = _S1601 > 0.0f;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    Shift _S1602 = Shift_x24init_0(chain_throughput_1, 1.0f);
                    _S1495 = int(0);
                    ended_0 = _S1602;
                    wavelength_15 = _S1577;
                    threshold_0 = width_7;
                    layer_1 = b_7;
                    break;
                }
                _S1495 = int(0);
                ended_0 = _S1497;
                wavelength_15 = _S1577;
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
                _S1495 = int(0);
                ended_0 = _S1497;
                wavelength_15 = _S1577;
                threshold_0 = width_7;
                layer_1 = b_7;
                break;
            }
            if(_S1578)
            {
                Reservoir candidate_3 = _S1543;
                uint _S1603 = extractBits_0(_S1543.path, 24U, 8U);
                uint _S1604 = insertBits_0(0U, _S1603, 24U, 8U);
                uint _S1605 = extractBits_0(_S1543.path, 10U, 2U);
                bool _S1606 = _S1605 == 1U;
                if(_S1606)
                {
                    float3  _S1607 = safeDivide(chain_throughput_1, _S1496);
                    (&candidate_3)->radiance = _S1607;
                    bool _S1608 = blurs(_S1526, min_pdf_2);
                    uint _S1609 = suffixBounces(counts_7, _S1543.bounces, false, _S1608);
                    (&candidate_3)->bounces = _S1609;
                }
                else
                {
                    uint _S1610 = insertBits_0(_S1604, b_7 + 1U, 5U, 5U);
                    uint _S1611 = insertBits_0(_S1610, 2U, 10U, 2U);
                    (&candidate_3)->path = _S1611;
                }
                Reservoir _S1612 = withEnd(candidate_3, 0U, b_7, chain_throughput_1, counts_7);
                offer(sel_4, _S1612, chain_throughput_1 * make_float3 (scale_5) / make_float3 (density_11));
                float _S1613 = survivalProbability(abs_0(throughput_3), density_11);
                bool _S1614 = b_7 >= last_b_0;
                if(_S1614)
                {
                    passes_0 = true;
                }
                else
                {
                    bool _S1615 = _S1613 < 1.0f;
                    if(_S1615)
                    {
                        uint _S1616 = noiseAddress(_S1542.seed, b_7);
                        Random _S1617 = draw(_S1616, 8U);
                        passes_0 = _S1613 < (_S1617.value);
                    }
                    else
                    {
                        passes_0 = false;
                    }
                }
                if(passes_0)
                {
                    _S1495 = int(0);
                    ended_0 = _S1497;
                    wavelength_15 = _S1577;
                    threshold_0 = width_7;
                    layer_1 = b_7;
                    break;
                }
                float _S1618 = density_11 * _S1613;
                density_11 = _S1618;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S1619 = noiseAddress(_S1542.seed, b_7);
            float3  _S1620 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S1619, &phase_pdf_0);
            (&ray_3)->unit_direction = _S1620;
            uint _S1621 = taken(counts_7, 18U);
            float _S1622 = (F32_min((min_pdf_2), (phase_pdf_0)));
            NEEVertex _S1623 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_3)->origin, _S1496, (&ray_3)->origin);
            nee_vertex_1 = _S1623;
            Vertex _S1624 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_1 = _S1624;
            float _S1625 = (&prev_1)->pdf;
            FKRay _S1626 = ray_3;
            FKHit _S1627 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S1628 = (fcptTraverseInstanceBVH((_S1626), (true), (4.294967296e+09f), (false), (_S1627), (false)));
            hit_3 = _S1628;
            b_5 = b_7;
            spectral_weight_1 = throughput_3;
            counts_7 = _S1621;
            spread_1 = _S1577;
            width_3 = width_7;
            min_pdf_2 = _S1622;
            sky_pdf_1 = _S1625;
        }
        if(_S1495 != int(1))
        {
            spread_1 = wavelength_15;
            width_3 = threshold_0;
            b_5 = layer_1;
            path_done_0 = true;
            break;
        }
        ended_0 = _S1497;
        throughput_3 = spectral_weight_1;
        path_done_0 = false;
        break;
    }
    if(path_done_0)
    {
        return ended_0;
    }
    bool _S1629 = b_5 == 4294967295U;
    bool _S1630 = ((&hit_3)->instance_index) == 4294967295U;
    if(_S1630)
    {
        bool _S1631 = blurs(_S1526, min_pdf_2);
        Reservoir _S1632 = r_7;
        Reservoir _S1633 = chain_1;
        FKRay _S1634 = ray_3;
        Vertex _S1635 = prev_1;
        NEEVertex _S1636 = nee_vertex_1;
        Shift _S1637 = escape_0(&_S1632, replay_1, _S1507, _S1500, _S1498, _S1501, scale_5, strata_1, &_S1633, _S1496, b_5, &_S1634, throughput_3, density_11, &_S1635, &_S1636, sky_pdf_1, _S1514, 0.0f, counts_7, _S1631, sel_4);
        return _S1637;
    }
    FKHit _S1638 = hit_3;
    uint _S1639 = filling_2;
    float3  _S1640 = scatter_in_0;
    float3  _S1641 = extinction_in_0;
    float3  _S1642 = weight_2;
    float3  _S1643 = glowed_0;
    float3  _S1644 = (&ray_3)->origin + make_float3 (_S1638.distance) * (&ray_3)->unit_direction;
    (&ray_3)->origin = _S1644;
    bool _S1645 = (fcptVaryingUsed());
    if(_S1645)
    {
        path_done_0 = _S1639 != 4294967295U;
    }
    else
    {
        path_done_0 = false;
    }
    if(path_done_0)
    {
        bool _S1646 = !replay_1;
        if(_S1646)
        {
            float3  _S1647 = pathColor(throughput_3 * _S1643, _S1514, 0.0f);
            float3  _S1648 = _S1647 / make_float3 (density_11);
            float3  _S1649 = sel_4->glow + _S1648;
            sel_4->glow = _S1649;
        }
        else
        {
        }
        float3  _S1650 = throughput_3 * _S1642;
        throughput_3 = _S1650;
    }
    else
    {
        bool _S1651 = any_0(_S1641 > _S1496);
        if(_S1651)
        {
            float3  _S1652 = flightWeight_0(_S1640, _S1641, _S1638.distance, false);
            float3  _S1653 = throughput_3 * _S1652;
            throughput_3 = _S1653;
        }
        else
        {
        }
    }
    float width_8 = width_3 + spread_1 * _S1638.distance;
    float2  _S1654 = (&dom_4)->raster;
    uint _S1655 = b_5 + 1U;
    path_done_0 = false;
    float2  raster_1 = _S1654;
    layered_0 = false;
    viewed_0 = _S1629;
    b_5 = _S1655;
    width_3 = width_8;
    layer_1 = 0U;
    passed_0 = false;
    wavelength_15 = 0.0f;
    threshold_0 = 0.0f;
    diffused_0 = false;
    spectral_weight_1 = _S1514;
    uint strata_2 = strata_1;
    turned_1 = false;
    is_inside_5 = false;
    chain_throughput_1 = _S1496;
    float3  reconnection_0 = _S1496;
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
                bool _S1656 = regenerating_0(sel_4->sums);
                collides_0 = !_S1656;
            }
            if(collides_0)
            {
                passed_1 = true;
            }
            else
            {
                bool _S1657 = nextPath_0(sel_4, scale_5, _S1496, &r_7, &dom_4);
                passed_1 = !_S1657;
            }
            if(passed_1)
            {
                break;
            }
            Domain _S1658 = dom_4;
            Reservoir _S1659 = r_7;
            float3  _S1660 = _S1658.x1 - _S1658.x0;
            float3  _S1661 = ((((_S1660)) * make_float3(rnorm3df(((_S1660)).x, ((_S1660)).y, ((_S1660)).z))));
            FKRay _S1662 = Ray_x24init_0(_S1658.x1, _S1661);
            ray_3 = _S1662;
            hit_3 = _S1658.hit;
            scatter_in_0 = _S1496;
            weight_2 = _S1514;
            glowed_0 = _S1496;
            extinction_in_0 = _S1496;
            g_in_0 = 0.0f;
            filling_2 = 4294967295U;
            float width_10 = _S1658.width + _S1658.spread * length_0(_S1660);
            nee_vertex_1 = _S1515;
            prev_1 = _S1516;
            Reservoir _S1663 = (Reservoir{});
            chain_1 = _S1663;
            (&chain_1)->seed = _S1659.seed;
            uint _S1664 = extractBits_0(_S1659.path, 24U, 8U);
            uint strata_3 = insertBits_0(0U, _S1664, 24U, 8U);
            (&chain_1)->path = strata_3;
            (&ray_3)->origin = (&dom_4)->x0;
            float _S1665 = length_0((&dom_4)->x1 - (&dom_4)->x0);
            (&hit_3)->distance = _S1665;
            Domain _S1666 = dom_4;
            FKHit _S1667 = hit_3;
            uint _S1668 = filling_2;
            float3  _S1669 = scatter_in_0;
            float3  _S1670 = extinction_in_0;
            float3  _S1671 = weight_2;
            float3  _S1672 = glowed_0;
            float3  _S1673 = (&ray_3)->origin + make_float3 (_S1667.distance) * (&ray_3)->unit_direction;
            (&ray_3)->origin = _S1673;
            bool _S1674 = (fcptVaryingUsed());
            if(_S1674)
            {
                turned_2 = _S1668 != 4294967295U;
            }
            else
            {
                turned_2 = false;
            }
            if(turned_2)
            {
                bool _S1675 = !replay_1;
                if(_S1675)
                {
                    float3  _S1676 = pathColor(_S1672, _S1514, 0.0f);
                    float3  _S1677 = sel_4->glow + _S1676;
                    sel_4->glow = _S1677;
                }
                else
                {
                }
                throughput_4 = _S1671;
            }
            else
            {
                bool _S1678 = any_0(_S1670 > _S1496);
                if(_S1678)
                {
                    float3  _S1679 = flightWeight_0(_S1669, _S1670, _S1667.distance, false);
                    throughput_4 = _S1679;
                }
                else
                {
                    throughput_4 = _S1514;
                }
            }
            float width_11 = _S1666.width + _S1658.spread * _S1667.distance;
            float2  _S1680 = (&dom_4)->raster;
            uint _S1681 = (fcptMaxBounces());
            bool _S1682 = !sel_4->sums;
            if(_S1682)
            {
                uint _S1683 = (U32_min((_S1681), (30U)));
                b_8 = _S1683;
            }
            else
            {
                b_8 = _S1681;
            }
            uint _S1684 = b_8;
            raster_2 = _S1680;
            b_8 = 0U;
            last_b_1 = _S1684;
            width_9 = width_11;
            layer_2 = 0U;
            passed_1 = false;
            wavelength_16 = 0.0f;
            threshold_1 = 0.0f;
            turned_2 = false;
            is_inside_6 = false;
            layered_1 = false;
            spectral_weight_2 = _S1514;
            min_pdf_4 = 4.294967296e+09f;
            diffused_1 = false;
            counts_9 = 0U;
            density_13 = 1.0f;
            strata_2 = strata_3;
            chain_throughput_2 = _S1496;
            reconnection_1 = _S1496;
            viewed_1 = true;
            sky_pdf_3 = 0.0f;
            spread_4 = _S1658.spread;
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
        float2  _S1685 = make_float2 (-1.0f);
        bool _S1686 = (fcptLampsUsed());
        if(_S1686)
        {
            collides_0 = ((&hit_3)->is_point_light) == 1U;
        }
        else
        {
            collides_0 = false;
        }
        bool _S1687;
        if(replay_1)
        {
            _S1687 = b_8 == _S1498;
        }
        else
        {
            _S1687 = false;
        }
        bool _S1688;
        if(_S1687)
        {
            bool _S1689 = _S1501 == 1U;
            if(_S1689)
            {
                _S1688 = true;
            }
            else
            {
                _S1688 = _S1501 == 2U;
            }
            uint _S1690 = _slang_select(_S1688, 1U,0U);
            _S1688 = _S1498 > (last_b_1 + _S1690);
        }
        else
        {
            _S1688 = false;
        }
        if(_S1688)
        {
            return _S1497;
        }
        bool _S1691;
        if(replay_1)
        {
            _S1691 = _S1500 == 1U;
        }
        else
        {
            _S1691 = false;
        }
        bool _S1692;
        if(_S1691)
        {
            _S1692 = b_8 == _S1499;
        }
        else
        {
            _S1692 = false;
        }
        bool _S1693;
        if(_S1692)
        {
            bool _S1694 = ((&hit_3)->instance_index) != (_S1508.instance_index);
            if(_S1694)
            {
                _S1693 = true;
            }
            else
            {
                _S1693 = ((&hit_3)->triangle_index) != (_S1508.triangle_index);
            }
        }
        else
        {
            _S1693 = false;
        }
        if(_S1693)
        {
            return _S1497;
        }
        FKMedium _S1695 = Medium_x24init_0(_S1496, _S1496, 0.0f);
        BSDFMaterial _S1696 = Material_x24init_0(_S1496, _S1496, 0.0f, 0.0f, 0.0f, 0.0f, _S1496, _S1514, 1.0f, _S1496, _S1496, 0.5f, 0.0f, 0.0f, _S1496, 0.0f, _S1496, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1514, _S1496);
        FKMedium _S1697 = _S1695;
        FKSurface _S1698 = Surface_x24init_0(_S1496, _S1496, 0.0f, &_S1696, false, 0U, 1.0f, false, &_S1697, 4294967295U, _S1496, 0U, 0U);
        FKSurface surface_11 = _S1698;
        bool _S1699 = !collides_0;
        bool scatter_2;
        bool is_inside_7;
        float3  throughput_5;
        float3  front_n_0;
        float geometry_density_0;
        if(_S1699)
        {
            uint _S1700 = noiseAddress((&r_7)->seed, b_8);
            uint _S1701 = arrivalLobe_0(b_8, (&prev_1)->lobe);
            FKSurface _S1702 = (fcptSurfaceAtPath((hit_3), ((&ray_3)->origin), (_S1700), (width_9), (layer_2), (b_8), (_S1701), ((&ray_3)->unit_direction), (raster_2)));
            surface_11 = _S1702;
            float3  _S1703 = (&(&surface_11)->material)->emissive;
            float3  _S1704 = _slang_select(passed_1, _S1496,_S1703);
            (&(&surface_11)->material)->emissive = _S1704;
            uint _S1705 = noiseAddress((&r_7)->seed, b_8);
            Random _S1706 = draw(_S1705, 9U);
            FKSurface _S1707 = surface_11;
            FKSurface _S1708 = uncovered_0(&_S1707, _S1706.value);
            surface_11 = _S1708;
            float3  _S1709 = (&surface_11)->smooth_n;
            float _S1710 = facingSign((&(&surface_11)->material)->transmission, (&surface_11)->geometry_n, (&ray_3)->unit_direction);
            bool _S1711 = _S1710 < 0.0f;
            bool _S1712 = ((&(&surface_11)->material)->transmission) > 0.0f;
            if(_S1712)
            {
                bool _S1713 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                scatter_2 = _S1713;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1714 = surface_11;
            FKSurface _S1715 = facingRay_0(&_S1714, (&ray_3)->unit_direction);
            surface_11 = _S1715;
            if(passed_1)
            {
                bool _S1716 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                is_inside_7 = _S1716;
            }
            else
            {
                is_inside_7 = scatter_2;
            }
            if(is_inside_7)
            {
                float _S1717 = (&hit_3)->distance;
                float3  _S1718 = (&(&surface_11)->material)->absorption;
                float _S1719 = upsample((&(&surface_11)->material)->absorption, wavelength_16);
                float3  _S1720 = make_float3 (_S1719);
                bool _S1721 = wavelength_16 > 0.0f;
                float3  _S1722 = _slang_select(_S1721, _S1720,_S1718);
                float3  _S1723 = beerLambert(_S1717, _S1722);
                float3  _S1724 = throughput_4 * _S1723;
                throughput_5 = _S1724;
            }
            else
            {
                throughput_5 = throughput_4;
            }
            bool _S1725 = !(&surface_11)->skip;
            float geometry_density_1 = (F32_abs((dot_0((&surface_11)->geometry_n, (&ray_3)->unit_direction)))) / ((&hit_3)->distance * (&hit_3)->distance);
            bool _S1726 = b_8 == _S1655;
            if(_S1726)
            {
                float _S1727 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1727;
            }
            else
            {
                geometry_density_0 = threshold_1;
            }
            float _S1728 = geometry_density_0;
            scatter_2 = _S1725;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S1728;
            front_n_0 = _S1709;
            turned_1 = _S1711;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            threshold_0 = threshold_1;
            throughput_5 = throughput_4;
            front_n_0 = _S1496;
            turned_1 = turned_2;
            is_inside_7 = is_inside_6;
        }
        bool _S1729;
        if(scatter_2)
        {
            _S1729 = (&prev_1)->rough;
        }
        else
        {
            _S1729 = false;
        }
        bool _S1730;
        if(_S1729)
        {
            _S1730 = ((&prev_1)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S1730 = false;
        }
        bool _S1731;
        if(_S1730)
        {
            _S1731 = !layered_1;
        }
        else
        {
            _S1731 = false;
        }
        float _S1732 = dot_0((&surface_11)->smooth_n, - (&ray_3)->unit_direction);
        bool _S1733 = (fcptDispersionUsed());
        bool _S1734;
        if(_S1733)
        {
            _S1734 = wavelength_16 == 0.0f;
        }
        else
        {
            _S1734 = false;
        }
        bool _S1735;
        if(_S1734)
        {
            _S1735 = scatter_2;
        }
        else
        {
            _S1735 = false;
        }
        bool _S1736;
        if(_S1735)
        {
            bool _S1737 = dispersive((&surface_11)->material);
            _S1736 = _S1737;
        }
        else
        {
            _S1736 = false;
        }
        float3  throughput_6;
        if(_S1736)
        {
            uint _S1738 = stream((&r_7)->seed, 512U);
            Random _S1739 = pcg(_S1738);
            uint _S1740 = extractBits_0((&r_7)->path, 25U, 7U);
            float _S1741 = (float(_S1740) + _S1739.value) / 128.0f;
            uint _S1742 = extractBits_0((&r_7)->path, 24U, 1U);
            bool _S1743 = _S1742 == 1U;
            float _S1744 = _slang_select(_S1743, _S1741,_S1739.value);
            float2  _S1745 = sampleWavelength(_S1744);
            float wavelength_17 = _S1745.x;
            float3  _S1746 = wavelengthWeights(wavelength_17);
            float3  _S1747 = _S1746 / make_float3 (_S1745.y);
            float _S1748 = upsample(throughput_5, wavelength_17);
            float3  _S1749 = make_float3 (_S1748);
            float _S1750 = upsample(scatter_in_0, wavelength_17);
            float3  _S1751 = make_float3 (_S1750);
            scatter_in_0 = _S1751;
            float _S1752 = upsample(extinction_in_0, wavelength_17);
            float3  _S1753 = make_float3 (_S1752);
            extinction_in_0 = _S1753;
            wavelength_15 = wavelength_17;
            throughput_6 = _S1749;
            spectral_weight_1 = _S1747;
        }
        else
        {
            wavelength_15 = wavelength_16;
            throughput_6 = throughput_5;
            spectral_weight_1 = spectral_weight_2;
        }
        float _S1754 = blurOf(_S1526, min_pdf_4);
        BSDFMaterial _S1755 = blurred((&surface_11)->material, _S1754);
        (&surface_11)->material = _S1755;
        uint _S1756 = _slang_select(diffused_1, _S1532,0U);
        BSDFMaterial material_32 = pathMaterial((&surface_11)->material, wavelength_15);
        bool _S1757 = (fcptHairUsed());
        bool _S1758;
        if(_S1757)
        {
            _S1758 = (dot_0((&surface_11)->hair, (&surface_11)->hair)) > 0.0f;
        }
        else
        {
            _S1758 = false;
        }
        bool _S1759;
        if(_S1758)
        {
            _S1759 = true;
        }
        else
        {
            BSDFMaterial _S1760 = material_32;
            bool _S1761 = isTranslucent_0(&_S1760);
            _S1759 = _S1761;
        }
        bool _S1762;
        if(_S1759)
        {
            _S1762 = true;
        }
        else
        {
            bool _S1763 = (material_32.transmission) > 0.0f;
            if(_S1763)
            {
                uint _S1764 = (fcptLayers((hit_3)));
                _S1762 = _S1764 == 1U;
            }
            else
            {
                _S1762 = false;
            }
        }
        float2  _S1765 = wavelengthEta(material_32, _S1732, wavelength_15);
        Facets facets_7;
        if(_S1758)
        {
            Facets _S1766 = Facets_x24init_0(_S1496, _S1496);
            facets_7 = _S1766;
        }
        else
        {
            Facets _S1767 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_32, (&surface_11)->random_state);
            facets_7 = _S1767;
        }
        bool _S1768 = ((&surface_11)->closure_count) >= 2U;
        bool _S1769 = b_8 <= last_b_1;
        bool _S1770;
        if(_S1769)
        {
            bool _S1771 = withinLimits(counts_9, limits_2);
            _S1770 = _S1771;
        }
        else
        {
            _S1770 = false;
        }
        bool _S1772 = !_S1770;
        bool _S1773;
        if(_S1772)
        {
            _S1773 = b_8 < 30U;
        }
        else
        {
            _S1773 = false;
        }
        bool _S1774;
        if(_S1773)
        {
            uint _S1775 = extractBits_0(counts_9, 24U, 5U);
            uint _S1776 = extractBits_0(limits_2, 24U, 5U);
            _S1774 = _S1775 <= _S1776;
        }
        else
        {
            _S1774 = false;
        }
        bool nee_1;
        if(scatter_2)
        {
            nee_1 = _S1770;
        }
        else
        {
            nee_1 = false;
        }
        bool _S1777;
        if(nee_1)
        {
            _S1777 = _S1768;
        }
        else
        {
            _S1777 = false;
        }
        bool nee_2;
        if(_S1777)
        {
            bool _S1778 = closuresNEE((&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1754, _S1732, _S1765.x, _S1765.y);
            nee_2 = _S1778;
        }
        else
        {
            if(nee_1)
            {
                bool _S1779 = neeDecision(material_32, _S1732, _S1765.x, _S1765.y);
                nee_2 = _S1779;
            }
            else
            {
                nee_2 = nee_1;
            }
        }
        bool _S1780;
        if(passed_1)
        {
            _S1780 = true;
        }
        else
        {
            _S1780 = layer_2 != 0U;
        }
        bool nee_3;
        if(_S1780)
        {
            nee_3 = false;
        }
        else
        {
            nee_3 = nee_2;
        }
        float3  _S1781 = emitted_0(material_32.emissive, (&ray_3)->unit_direction, front_n_0);
        float3  emission_0;
        if(collides_0)
        {
            uint _S1782 = arrivalLobe_0(b_8, (&prev_1)->lobe);
            float3  _S1783 = (fcptCalculatePointLightContrib(((&hit_3)->instance_index), ((&ray_3)->unit_direction), (b_8), (_S1782), ((&hit_3)->distance)));
            emission_0 = _S1783;
        }
        else
        {
            emission_0 = _S1781;
        }
        bool _S1784 = !replay_1;
        bool _S1785;
        if(_S1784)
        {
            _S1785 = true;
        }
        else
        {
            _S1785 = b_8 >= _S1507;
        }
        bool _S1786;
        if(_S1785)
        {
            float _S1787 = rgb_to_greyscale(emission_0);
            _S1786 = _S1787 > 0.0f;
        }
        else
        {
            _S1786 = false;
        }
        float3  emission_1;
        if(_S1786)
        {
            NEEVertex _S1788 = nee_vertex_1;
            FKHit _S1789 = hit_3;
            float _S1790 = emissionWeight_0(&_S1788, &_S1789, (&ray_3)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1790);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1791;
        if(replay_1)
        {
            _S1791 = _S1500 == 1U;
        }
        else
        {
            _S1791 = false;
        }
        bool _S1792;
        if(_S1791)
        {
            _S1792 = b_8 > _S1499;
        }
        else
        {
            _S1792 = false;
        }
        bool _S1793;
        if(_S1792)
        {
            _S1793 = b_8 == _S1498;
        }
        else
        {
            _S1793 = false;
        }
        bool _S1794;
        if(_S1793)
        {
            bool _S1795 = _S1501 == 1U;
            if(_S1795)
            {
                _S1794 = true;
            }
            else
            {
                _S1794 = _S1501 == 2U;
            }
        }
        else
        {
            _S1794 = false;
        }
        if(_S1794)
        {
            bool _S1796 = collides_0 != (_S1501 == 2U);
            if(_S1796)
            {
                return _S1497;
            }
            float3  _S1797 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
            return Shift_x24init_0(_S1797 / make_float3 ((&r_7)->jac), density_13 / (&r_7)->jac);
        }
        uint _S1798 = extractBits_0((&chain_1)->path, 10U, 2U);
        bool _S1799 = _S1798 == 1U;
        Reservoir here_0 = chain_1;
        uint _S1800 = insertBits_0(strata_2, b_8, 5U, 5U);
        uint _S1801 = insertBits_0(_S1800, 1U, 10U, 2U);
        uint _S1802 = insertBits_0(_S1801, (&prev_1)->lobe, 15U, 3U);
        bool _S1803 = (&prev_1)->inside;
        uint _S1804 = _slang_select(_S1803, 1U,0U);
        uint _S1805 = insertBits_0(_S1802, _S1804, 22U, 1U);
        (&here_0)->path = _S1805;
        uint _S1806 = (&here_0)->path;
        bool _S1807 = wavelength_15 > 0.0f;
        uint _S1808 = _slang_select(_S1807, 1U,0U);
        uint _S1809 = insertBits_0(_S1806, _S1808, 23U, 1U);
        (&here_0)->path = _S1809;
        float _S1810 = (&prev_1)->pdf * geometry_density_0;
        (&here_0)->jac = _S1810;
        fcptWithReservoirHit((&here_0), (&hit_3));
        bool _S1811;
        if(replay_1)
        {
            _S1811 = _S1500 == 1U;
        }
        else
        {
            _S1811 = false;
        }
        bool _S1812;
        if(_S1811)
        {
            _S1812 = b_8 == _S1499;
        }
        else
        {
            _S1812 = false;
        }
        bool _S1813 = b_8 == _S1507;
        bool _S1814;
        if(_S1813)
        {
            bool _S1815 = !scatter_2;
            if(_S1815)
            {
                _S1814 = true;
            }
            else
            {
                bool _S1816 = _S1500 != 1U;
                if(_S1816)
                {
                    _S1814 = _S1500 != 3U;
                }
                else
                {
                    _S1814 = false;
                }
            }
        }
        else
        {
            _S1814 = false;
        }
        bool _S1817;
        if(_S1814)
        {
            _S1817 = _S1500 == 2U;
        }
        else
        {
            _S1817 = false;
        }
        bool _S1818;
        if(_S1817)
        {
            _S1818 = !_S1731;
        }
        else
        {
            _S1818 = false;
        }
        bool _S1819;
        if(_S1818)
        {
            _S1819 = _S1501 != 4U;
        }
        else
        {
            _S1819 = false;
        }
        bool _S1820 = _S1499 == _S1498;
        bool _S1821;
        if(_S1820)
        {
            _S1821 = _S1501 == 0U;
        }
        else
        {
            _S1821 = false;
        }
        bool _S1822;
        if(_S1821)
        {
            _S1822 = ((&hit_3)->instance_index) == (_S1508.instance_index);
        }
        else
        {
            _S1822 = false;
        }
        bool _S1823;
        if(_S1822)
        {
            _S1823 = ((&hit_3)->triangle_index) == (_S1508.triangle_index);
        }
        else
        {
            _S1823 = false;
        }
        bool _S1824;
        if(_S1823)
        {
            _S1824 = _S1731;
        }
        else
        {
            _S1824 = false;
        }
        bool _S1825 = _slang_select(_S1812, _S1824,_S1819);
        bool _S1826;
        if(nee_3)
        {
            _S1826 = _slang_select(replay_1, _S1825,scatter_2);
        }
        else
        {
            _S1826 = false;
        }
        TreeSample _S1827 = TreeSample_x24init_0(_S1496, _S1496, 0.0f, 0U);
        uint2  _S1828 = make_uint2 (0U);
        float2  _S1829 = make_float2 (0.0f);
        FKHit _S1830 = Hit_x24init_0(_S1829, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1831 = _S1830;
        ShadowContext _S1832 = ShadowContext_x24init_0(_S1496, _S1496, _S1828, _S1496, 0U, 0U, false, 0.0f, 0.0f, &_S1831, false);
        bool _S1833;
        if(nee_3)
        {
            _S1833 = _S1785;
        }
        else
        {
            _S1833 = false;
        }
        ShadowContext context_5;
        if(_S1833)
        {
            uint _S1834 = arrivalLobe_0(b_8, (&prev_1)->lobe);
            FKMedium _S1835 = (fcptOutsideMedium((hit_3)));
            FKSurface _S1836 = surface_11;
            FKHit _S1837 = hit_3;
            FKMedium _S1838 = _S1835;
            ShadowContext _S1839 = shadowContext_0(&_S1836, turned_1, extinction_in_0, filling_2, (&ray_3)->unit_direction, b_8, _S1834, (&hit_3)->distance, width_9, &_S1837, _S1758, &_S1838);
            context_5 = _S1839;
        }
        else
        {
            context_5 = _S1832;
        }
        float3  lit_0;
        TreeSample light_4;
        if(_S1826)
        {
            float3  light_n_0 = (&surface_11)->smooth_n;
            float3  _S1840 = _slang_select(_S1758, _S1496,light_n_0);
            uint _S1841 = noiseAddress((&r_7)->seed, b_8);
            ShadowContext _S1842 = context_5;
            TreeSample _S1843 = sampleLightTree_0((&ray_3)->origin, _S1840, (&surface_11)->geometry_n, (&surface_11)->geometry_offset, _S1762, _S1841, &_S1842);
            bool _S1844 = any_0((_S1843.radiance) != _S1496);
            if(_S1844)
            {
                bool _S1845 = b_8 < last_b_1;
                if(_S1758)
                {
                    FKSurface _S1846 = surface_11;
                    TreeSample _S1847 = _S1843;
                    float3  _S1848 = hairLight_0(&_S1846, (&ray_3)->unit_direction, &_S1847, _S1845);
                    lit_0 = _S1848;
                }
                else
                {
                    if(_S1768)
                    {
                        TreeSample _S1849 = _S1843;
                        FKSurface _S1850 = surface_11;
                        float3  _S1851 = closuresLight_0((&ray_3)->unit_direction, &_S1849, &_S1850, wavelength_15, _S1754, _S1756, _S1765, _S1845);
                        lit_0 = _S1851;
                    }
                    else
                    {
                        float _S1852 = _S1765.x;
                        float _S1853 = _S1765.y;
                        TreeSample _S1854 = _S1843;
                        BSDFMaterial _S1855 = material_32;
                        Facets _S1856 = facets_7;
                        float3  _S1857 = lightBSDF_0((&ray_3)->unit_direction, &_S1854, (&surface_11)->smooth_n, (&surface_11)->geometry_n, &_S1855, _S1852, _S1853, _S1845, &_S1856, _S1756);
                        lit_0 = _S1857;
                    }
                }
            }
            else
            {
                lit_0 = _S1496;
            }
            light_4 = _S1843;
        }
        else
        {
            light_4 = _S1827;
            lit_0 = _S1496;
        }
        bool _S1858;
        bool viewed_2;
        bool _S1859;
        bool refracted_9;
        bool _S1860;
        float3  throughput_7;
        float density_14;
        if(_S1812)
        {
            bool _S1861 = !_S1731;
            if(_S1861)
            {
                return _S1497;
            }
            uint _S1862 = extractBits_0((&r_7)->path, 23U, 1U);
            bool _S1863 = _S1807 != (_S1862 == 1U);
            if(_S1863)
            {
                return _S1497;
            }
            float3  throughput_8 = throughput_6 * make_float3 (geometry_density_0);
            float density_15 = density_13 * geometry_density_0;
            if(_S1820)
            {
                _S1858 = _S1501 == 1U;
            }
            else
            {
                _S1858 = false;
            }
            if(_S1858)
            {
                float3  _S1864 = pathColor(throughput_8 * emission_1, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S1864 / make_float3 ((&r_7)->jac), density_15 / (&r_7)->jac);
            }
            if(_S1820)
            {
                viewed_2 = _S1501 == 0U;
            }
            else
            {
                viewed_2 = false;
            }
            if(viewed_2)
            {
                bool _S1865 = !nee_3;
                if(_S1865)
                {
                    path_done_0 = true;
                }
                else
                {
                    float _S1866 = rgb_to_greyscale(light_4.radiance);
                    path_done_0 = !(_S1866 > 0.0f);
                }
                if(path_done_0)
                {
                    return _S1497;
                }
                float3  _S1867 = pathColor(throughput_8 * lit_0, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S1867 / make_float3 ((&r_7)->jac), density_15 / (&r_7)->jac);
            }
            if(_S1820)
            {
                _S1859 = _S1501 == 4U;
            }
            else
            {
                _S1859 = false;
            }
            if(_S1859)
            {
                bool _S1868 = !nee_3;
                if(_S1868)
                {
                    return _S1497;
                }
                if(_S1758)
                {
                    Facets _S1869 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_32, (&surface_11)->random_state);
                    facets_7 = _S1869;
                }
                if(_S1768)
                {
                    float _S1870 = _S1765.x;
                    float _S1871 = _S1765.y;
                    float _S1872 = environmentPdf_0((&r_7)->dir);
                    float3  _S1873 = closuresSky_0((&ray_3)->unit_direction, (&r_7)->dir, (&surface_11)->smooth_n, (&surface_11)->geometry_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1754, _S1756, _S1870, _S1871, is_inside_7, (&surface_11)->random_state, _S1872, b_8 < last_b_1, b_8 + 1U);
                    float3  _S1874 = pathColor(throughput_8 * (_S1873 * (&r_7)->radiance), spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1874 / make_float3 ((&r_7)->jac), density_15 / (&r_7)->jac);
                }
                bool _S1875 = (fcptWorldReadsPath());
                if(_S1875)
                {
                    float _S1876 = environmentPdf_0((&r_7)->dir);
                    bool _S1877 = b_8 < last_b_1;
                    FKSurface _S1878 = surface_11;
                    BSDFMaterial _S1879 = material_32;
                    Facets _S1880 = facets_7;
                    FixedArray<float3 , 6>  terms_6;
                    FixedArray<float, 6>  pdfs_8;
                    float3  _S1881 = skyLobes_0((&ray_3)->unit_direction, (&r_7)->dir, &_S1878, &_S1879, _S1765, is_inside_7, &_S1880, _S1876, _S1756, _S1877, &terms_6, &pdfs_8);
                    uint _S1882 = b_8 + 1U;
                    FixedArray<float3 , 6>  _S1883 = terms_6;
                    FixedArray<float, 6>  _S1884 = pdfs_8;
                    float3  _S1885 = skyColor_0((&r_7)->dir, &_S1883, &_S1884, _S1882);
                    float3  _S1886 = pathColor(throughput_8 * (_S1885 * (&r_7)->radiance), spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1886 / make_float3 ((&r_7)->jac), density_15 / (&r_7)->jac);
                }
                float _S1887 = environmentPdf_0((&r_7)->dir);
                bool _S1888 = b_8 < last_b_1;
                FKSurface _S1889 = surface_11;
                BSDFMaterial _S1890 = material_32;
                Facets _S1891 = facets_7;
                FixedArray<float3 , 6>  terms_7;
                FixedArray<float, 6>  pdfs_9;
                float3  _S1892 = skyLobes_0((&ray_3)->unit_direction, (&r_7)->dir, &_S1889, &_S1890, _S1765, is_inside_7, &_S1891, _S1887, _S1756, _S1888, &terms_7, &pdfs_9);
                float3  _S1893 = pathColor(throughput_8 * _S1892 * (&r_7)->radiance, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S1893 / make_float3 ((&r_7)->jac), density_15 / (&r_7)->jac);
            }
            uint _S1894 = extractBits_0((&r_7)->path, 21U, 1U);
            bool _S1895 = nee_3 != (_S1894 == 1U);
            if(_S1895)
            {
                return _S1497;
            }
            throughput_7 = throughput_8;
            density_14 = density_15;
        }
        else
        {
            if(replay_1)
            {
                _S1858 = _S1813;
            }
            else
            {
                _S1858 = false;
            }
            if(_S1858)
            {
                bool _S1896 = !scatter_2;
                if(_S1896)
                {
                    viewed_2 = true;
                }
                else
                {
                    bool _S1897 = _S1500 != 1U;
                    if(_S1897)
                    {
                        viewed_2 = _S1500 != 3U;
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
                bool _S1898 = _S1500 == 2U;
                if(_S1898)
                {
                    path_done_0 = nee_3;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    path_done_0 = !_S1731;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    path_done_0 = _S1501 == 4U;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    if(_S1758)
                    {
                        return _S1497;
                    }
                    uint _S1899 = noiseAddress((&r_7)->seed, b_8);
                    bool _S1900 = b_8 < last_b_1;
                    FKRay _S1901 = ray_3;
                    FKSurface _S1902 = surface_11;
                    Facets _S1903 = facets_7;
                    ShadowContext _S1904 = context_5;
                    SkySample _S1905 = sampleSky_0(&_S1901, &_S1902, wavelength_15, _S1754, _S1756, _S1765, is_inside_7, _S1899, &_S1903, _S1900, &_S1904);
                    float3  _S1906 = pathColor(throughput_6 * _S1905.color, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1906, 1.0f);
                }
                if(_S1898)
                {
                    path_done_0 = nee_3;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    path_done_0 = !_S1731;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    float _S1907 = rgb_to_greyscale(light_4.radiance);
                    bool _S1908 = !(_S1907 > 0.0f);
                    if(_S1908)
                    {
                        return _S1497;
                    }
                    float3  _S1909 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1909, 1.0f);
                }
                if(_S1506)
                {
                    path_done_0 = _S1501 == 2U;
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
                    float3  _S1910 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1910, 1.0f);
                }
                if(_S1506)
                {
                    path_done_0 = _S1501 == 1U;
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
                    path_done_0 = !_S1731;
                }
                else
                {
                    path_done_0 = false;
                }
                if(path_done_0)
                {
                    float3  _S1911 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1911, 1.0f);
                }
                return _S1497;
            }
            else
            {
                if(_S1784)
                {
                    _S1859 = scatter_2;
                }
                else
                {
                    _S1859 = false;
                }
                if(_S1859)
                {
                    bool _S1912 = b_8 > 0U;
                    if(_S1912)
                    {
                        Reservoir candidate_4 = chain_1;
                        if(_S1799)
                        {
                            float3  _S1913 = safeDivide(throughput_6 * emission_1, chain_throughput_2);
                            (&candidate_4)->radiance = _S1913;
                        }
                        else
                        {
                            if(_S1731)
                            {
                                candidate_4 = here_0;
                            }
                        }
                        float3  _S1914 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                        Reservoir _S1915 = withEnd(candidate_4, 1U, b_8, _S1914, counts_9);
                        offer(sel_4, _S1915, _S1914 * make_float3 (scale_5) / make_float3 (density_13));
                    }
                    else
                    {
                        float3  _S1916 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                        float3  _S1917 = clampContribution(_S1916, sel_4->clamps.x / scale_5);
                        float3  _S1918 = sel_4->glow + _S1917;
                        sel_4->glow = _S1918;
                    }
                    if(nee_3)
                    {
                        float3  _S1919 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_15);
                        Reservoir candidate_5 = chain_1;
                        if(_S1799)
                        {
                            float3  _S1920 = safeDivide(_S1919, chain_throughput_2);
                            (&candidate_5)->radiance = _S1920;
                            bool _S1921 = blurs(_S1526, min_pdf_4);
                            uint _S1922 = suffixBounces(counts_9, (&chain_1)->bounces, false, _S1921);
                            (&candidate_5)->bounces = _S1922;
                        }
                        else
                        {
                            if(_S1731)
                            {
                                candidate_5 = here_0;
                                uint _S1923 = insertBits_0((&candidate_5)->path, 1U, 21U, 1U);
                                (&candidate_5)->path = _S1923;
                                (&candidate_5)->dir = light_4.dir;
                                (&candidate_5)->radiance = light_4.radiance;
                            }
                            else
                            {
                                uint _S1924 = insertBits_0(strata_2, b_8 + 1U, 5U, 5U);
                                uint _S1925 = insertBits_0(_S1924, 2U, 10U, 2U);
                                (&candidate_5)->path = _S1925;
                            }
                        }
                        Reservoir _S1926 = withEnd(candidate_5, 0U, b_8, _S1919, counts_9);
                        offer(sel_4, _S1926, _S1919 * make_float3 (scale_5) / make_float3 (density_13));
                    }
                    if(nee_3)
                    {
                        refracted_9 = !_S1758;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        bool _S1927 = environmentMapped_0();
                        _S1860 = _S1927;
                    }
                    else
                    {
                        _S1860 = false;
                    }
                    if(_S1860)
                    {
                        uint _S1928 = noiseAddress((&r_7)->seed, b_8);
                        bool _S1929 = b_8 < last_b_1;
                        FKRay _S1930 = ray_3;
                        FKSurface _S1931 = surface_11;
                        Facets _S1932 = facets_7;
                        ShadowContext _S1933 = context_5;
                        SkySample _S1934 = sampleSky_0(&_S1930, &_S1931, wavelength_15, _S1754, _S1756, _S1765, is_inside_7, _S1928, &_S1932, _S1929, &_S1933);
                        float3  _S1935 = pathColor(throughput_6 * _S1934.color, spectral_weight_1, wavelength_15);
                        Reservoir candidate_6 = chain_1;
                        if(_S1799)
                        {
                            float3  _S1936 = safeDivide(_S1935, chain_throughput_2);
                            (&candidate_6)->radiance = _S1936;
                            bool _S1937 = blurs(_S1526, min_pdf_4);
                            uint _S1938 = suffixBounces(counts_9, (&chain_1)->bounces, false, _S1937);
                            (&candidate_6)->bounces = _S1938;
                        }
                        else
                        {
                            if(_S1731)
                            {
                                candidate_6 = here_0;
                                uint _S1939 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S1939;
                                (&candidate_6)->dir = _S1934.dir;
                                (&candidate_6)->radiance = _S1934.radiance;
                            }
                            else
                            {
                                uint _S1940 = insertBits_0(strata_2, b_8 + 1U, 5U, 5U);
                                uint _S1941 = insertBits_0(_S1940, 2U, 10U, 2U);
                                (&candidate_6)->path = _S1941;
                            }
                        }
                        Reservoir _S1942 = withEnd(candidate_6, 4U, b_8, _S1935, counts_9);
                        offer(sel_4, _S1942, _S1935 * make_float3 (scale_5) / make_float3 (density_13));
                    }
                }
            }
            throughput_7 = throughput_6;
            density_14 = density_13;
        }
        if(scatter_2)
        {
            if(_S1770)
            {
                _S1858 = true;
            }
            else
            {
                _S1858 = _S1774;
            }
        }
        else
        {
            _S1858 = false;
        }
        uint last_b_2;
        uint counts_10;
        uint b_9;
        bool _S1943;
        bool wrong_side_0;
        bool _S1944;
        bool last_0;
        bool _S1945;
        bool _S1946;
        bool straight_0;
        bool _S1947;
        bool _S1948;
        bool _S1949;
        bool _S1950;
        bool _S1951;
        bool _S1952;
        bool _S1953;
        bool _S1954;
        bool _S1955;
        bool _S1956;
        bool _S1957;
        bool collides_1;
        bool _S1958;
        bool _S1959;
        bool _S1960;
        bool _S1961;
        bool diffused_2;
        bool _S1962;
        bool passes_2;
        bool _S1963;
        bool _S1964;
        bool _S1965;
        bool _S1966;
        bool _S1967;
        bool _S1968;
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
        if(_S1858)
        {
            if(replay_1)
            {
                viewed_2 = _S1813;
            }
            else
            {
                viewed_2 = false;
            }
            uint _S1969 = extractBits_0((&r_7)->path, 15U, 3U);
            uint _S1970 = extractBits_0((&r_7)->path, 18U, 3U);
            uint _S1971 = _slang_select(_S1812, _S1970,_S1969);
            float3  _S1972 = (&r_7)->dir;
            bool refracted_10 = _S1971 == 1U;
            SampleBSDF _S1973 = SampleBSDF_x24init_0(_S1496, _S1496, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_6 = _S1973;
            if(_S1768)
            {
                _S1859 = !_S1758;
            }
            else
            {
                _S1859 = false;
            }
            Facets facets_8;
            BSDFMaterial material_33;
            if(_S1859)
            {
                ClosurePick_0 _S1974 = closuresPick_0((&ray_3)->unit_direction, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1754, (&surface_11)->random_state);
                bool _S1975 = (_S1974.total_4) > 0.0f;
                if(_S1975)
                {
                    material_33 = _S1974.material_26;
                    facets_8 = _S1974.facets_4;
                }
                else
                {
                    material_33 = material_32;
                    facets_8 = facets_7;
                }
                sky_pdf_4 = _S1974.total_4;
            }
            else
            {
                material_33 = material_32;
                sky_pdf_4 = 1.0f;
                facets_8 = facets_7;
            }
            if(viewed_2)
            {
                uint _S1976 = extractBits_0((&r_7)->path, 22U, 1U);
                bool _S1977 = is_inside_7 != (_S1976 == 1U);
                if(_S1977)
                {
                    return _S1497;
                }
                bool _S1978 = _S1500 == 1U;
                if(_S1978)
                {
                    float3  _S1979 = (fcptHitPosition((_S1508)));
                    reconnection_2 = _S1979;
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
                    BSDFMaterial _S1980 = material_33;
                    bool _S1981 = isTranslucent_0(&_S1980);
                    if(_S1981)
                    {
                        refracted_9 = _S1971 == 0U;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        float3  _S1982 = (&surface_11)->smooth_n;
                        float3  _S1983 = (&r_7)->dir;
                        float3  _S1984 = reconnection_2 - (&ray_3)->origin;
                        float3  _S1985 = _slang_select(_S1978, _S1984,_S1983);
                        _S1860 = (dot_0(_S1982, _S1985) * _S1732) < 0.0f;
                    }
                    else
                    {
                        _S1860 = false;
                    }
                    refracted_9 = _S1860;
                }
                if(_S1978)
                {
                    float3  _S1986 = (&ray_3)->origin;
                    float _S1987 = (&surface_11)->geometry_offset;
                    float3  _S1988 = (&surface_11)->smooth_n;
                    float3  _S1989 = - (&surface_11)->smooth_n;
                    bool _S1990 = is_inside_7 != refracted_9;
                    float3  _S1991 = _slang_select(_S1990, _S1989,_S1988);
                    float3  _S1992 = reconnection_2 - (_S1986 + make_float3 (_S1987) * _S1991);
                    float3  _S1993 = ((((_S1992)) * make_float3(rnorm3df(((_S1992)).x, ((_S1992)).y, ((_S1992)).z))));
                    throughput_9 = _S1993;
                }
                else
                {
                    throughput_9 = _S1972;
                }
                bool _S1994 = !_S1758;
                if(_S1994)
                {
                    bool _S1995 = wrongSide_0(is_inside_7, refracted_9, throughput_9, (&surface_11)->geometry_n);
                    _S1860 = _S1995;
                }
                else
                {
                    _S1860 = false;
                }
                if(_S1860)
                {
                    return _S1497;
                }
                float3  _S1996 = reconnection_2;
                reconnection_2 = throughput_9;
                last_b_2 = _S1971;
                throughput_9 = _S1996;
                wrong_side_0 = false;
            }
            else
            {
                bool _S1997 = !_S1812;
                if(_S1997)
                {
                    if(_S1768)
                    {
                        refracted_9 = !_S1758;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        _S1860 = !(sky_pdf_4 > 0.0f);
                    }
                    else
                    {
                        _S1860 = false;
                    }
                    if(_S1860)
                    {
                        if(replay_1)
                        {
                            return _S1497;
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
                        uint _S1998 = b_9 + 1U;
                        raster_1 = _S1685;
                        b_5 = _S1998;
                        diffused_0 = diffused_2;
                        is_inside_5 = is_inside_8;
                        chain_throughput_1 = chain_throughput_3;
                        reconnection_0 = reconnection_2;
                        passes_0 = passes_2;
                        continue;
                    }
                    SampleBSDF bsdf_sampled_0;
                    if(_S1758)
                    {
                        SampleBSDF _S1999 = (fcptSampleHair(((&surface_11)->hair), (material_33.albedo), (material_33.specular_tint), ((&ray_3)->unit_direction), ((&surface_11)->random_state)));
                        bsdf_sampled_0 = _S1999;
                    }
                    else
                    {
                        SampleBSDF _S2000 = sampleBSDF((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_33, _S1765.x, _S1765.y, facets_8, (&surface_11)->random_state, _S1829);
                        bsdf_sampled_0 = _S2000;
                    }
                    if(_S1758)
                    {
                        _S1943 = !(((&bsdf_sampled_0)->pdf) > 0.0f);
                    }
                    else
                    {
                        _S1943 = false;
                    }
                    if(_S1943)
                    {
                        if(replay_1)
                        {
                            return _S1497;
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
                        uint _S1998 = b_9 + 1U;
                        raster_1 = _S1685;
                        b_5 = _S1998;
                        diffused_0 = diffused_2;
                        is_inside_5 = is_inside_8;
                        chain_throughput_1 = chain_throughput_3;
                        reconnection_0 = reconnection_2;
                        passes_0 = passes_2;
                        continue;
                    }
                    bool _S2001 = !_S1758;
                    if(_S2001)
                    {
                        bool _S2002 = wrongSide_0(is_inside_7, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n);
                        wrong_side_0 = _S2002;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        _S1944 = (material_33.transmission) > 0.0f;
                    }
                    else
                    {
                        _S1944 = false;
                    }
                    if(_S1944)
                    {
                        last_0 = (material_33.roughness) > 0.0f;
                    }
                    else
                    {
                        last_0 = false;
                    }
                    if(last_0)
                    {
                        float _S2003 = _S1765.x;
                        float _S2004 = _S1765.y;
                        Facets _S2005 = drawFacets((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_33, (&bsdf_sampled_0)->random_state);
                        SampleBSDF _S2006 = sampleBSDF((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_33, _S2003, _S2004, _S2005, (&bsdf_sampled_0)->random_state, _S1829);
                        (&bsdf_sampled_0)->unit_direction = _S2006.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S2006.refracted;
                        (&bsdf_sampled_0)->throughput = _S2006.throughput;
                        (&bsdf_sampled_0)->lobe = _S2006.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S2007 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n)) * (&surface_11)->geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S2007;
                        }
                    }
                    if(_S1768)
                    {
                        _S1945 = _S2001;
                    }
                    else
                    {
                        _S1945 = false;
                    }
                    if(_S1945)
                    {
                        float3  _S2008 = (&bsdf_sampled_0)->throughput * make_float3 (sky_pdf_4);
                        (&bsdf_sampled_0)->throughput = _S2008;
                    }
                    uint _S2009 = (&bsdf_sampled_0)->lobe;
                    float3  _S2010 = (&bsdf_sampled_0)->unit_direction;
                    bool _S2011 = (&bsdf_sampled_0)->refracted;
                    lobe_6 = bsdf_sampled_0;
                    float _S2012 = (&bsdf_sampled_0)->pdf;
                    float _S2013 = _slang_select(wrong_side_0, 0.0f,_S2012);
                    (&lobe_6)->pdf = _S2013;
                    reconnection_2 = _S2010;
                    last_b_2 = _S2009;
                    refracted_9 = _S2011;
                }
                else
                {
                    reconnection_2 = _S1972;
                    last_b_2 = _S1971;
                    wrong_side_0 = false;
                    refracted_9 = refracted_10;
                }
                throughput_9 = reconnection_1;
            }
            if(viewed_2)
            {
                _S1860 = true;
            }
            else
            {
                _S1860 = _S1812;
            }
            if(_S1860)
            {
                if(_S1758)
                {
                    SampleBSDF _S2014 = (fcptConnectHair(((&surface_11)->hair), (material_33.albedo), (material_33.specular_tint), ((&ray_3)->unit_direction), (reconnection_2)));
                    lobe_6 = _S2014;
                }
                else
                {
                    bool _S2015 = !_S1768;
                    if(_S2015)
                    {
                        _S1943 = true;
                    }
                    else
                    {
                        _S1943 = sky_pdf_4 > 0.0f;
                    }
                    if(_S1943)
                    {
                        float3  _S2016 = (&ray_3)->unit_direction;
                        float3  _S2017 = negate_0(_S2016);
                        float _S2018 = sign_0(_S1732);
                        float3  _S2019 = (&surface_11)->smooth_n * make_float3 (_S2018);
                        float _S2020 = dot_0(_S2019, reconnection_2);
                        float _S2021 = material_33.roughness;
                        float _S2022 = _S2021 * _S2021;
                        AnisotropicFrame _S2023 = anisotropicFrame(material_33, _S2019);
                        SheenProfile _S2024 = sheenProfile(_S2017, _S2019, material_33);
                        CoatFrame _S2025 = coatFrame(material_33, _S2019);
                        float3  _S2026 = coatSeries(_S2025, material_33);
                        float3  _S2027 = reflectedHalf(_S2016, reconnection_2);
                        bool _S2028 = last_b_2 == 1U;
                        if(_S2028)
                        {
                            float3  _S2029 = refractedHalf(_S2016, reconnection_2, (&surface_11)->smooth_n, _S1765.x, _S1765.y);
                            throughput_10 = _S2029;
                        }
                        else
                        {
                            throughput_10 = _S2027;
                        }
                        Facets _S2030 = facets_8;
                        float3  _S2031 = facets_8.coat_h;
                        bool _S2032 = (dot_0(_S2031, _S2031)) > 0.0f;
                        float3  _S2033 = _slang_select(_S2032, _S2027,_S1496);
                        float _S2034 = _S1765.x;
                        float _S2035 = _S1765.y;
                        Weights _S2036 = lobeWeights(_S2016, _S2017, _S2019, facets_8.h, _S2030.coat_h, throughput_10, _S2033, _S2023, _S2024, _S2025, _S2026, material_33, _S2034, _S2035);
                        switch(last_b_2)
                        {
                        case 0U:
                            {
                                float _S2037 = diffusePDF(_S2020, (F32_abs((_S1732))), material_33, _S2036);
                                float3  _S2038 = diffuseBSDF(reconnection_2, _S2019, material_33, _S2036);
                                spread_5 = _S2037;
                                throughput_11 = _S2038;
                                break;
                            }
                        case 1U:
                            {
                                float _S2039 = dot_0(reconnection_2, throughput_10);
                                float _S2040 = vndfPDF(_S2017, throughput_10, _S2019, (F32_abs((_S1732))), _S2022, _S2023, _S2036.v_dot_h);
                                float _S2041 = refractPDF(_S2039, _S2040, _S2036, _S2034, _S2035);
                                float _S2042 = maskingG1(reconnection_2, _S2019, -1.0f, _S2022, _S2023);
                                float3  _S2043 = refractBSDF(_S2042, material_33, _S2036);
                                spread_5 = _S2041;
                                throughput_11 = _S2043;
                                break;
                            }
                        case 4U:
                            {
                                float _S2044 = sheenVelvetPDF(_S2020, (F32_abs((_S1732))), _S2036);
                                float3  _S2045 = sheenVelvetBSDF(reconnection_2, _S2017, _S2027, _S2019, material_33, _S2036);
                                spread_5 = _S2044;
                                throughput_11 = _S2045;
                                break;
                            }
                        case 5U:
                            {
                                float _S2046 = coatPDF(_S2017, _S2033, _S2025, _S2036);
                                float3  _S2047 = coatBSDF(_S2036);
                                spread_5 = _S2046;
                                throughput_11 = _S2047;
                                break;
                            }
                        case 6U:
                            {
                                ToonProfile _S2048 = toonProfile(_S2017, _S2019, material_33);
                                float _S2049 = toonPDF(reconnection_2, _S2019, _S2048, _S2036);
                                float3  _S2050 = toonBSDF(reconnection_2, _S2019, _S2048, _S2036);
                                spread_5 = _S2049;
                                throughput_11 = _S2050;
                                break;
                            }
                        default:
                            {
                                float _S2051 = vndfPDF(_S2017, throughput_10, _S2019, (F32_abs((_S1732))), _S2022, _S2023, _S2036.v_dot_h);
                                float _S2052 = reflectPDF(_S2051, _S2036);
                                float _S2053 = maskingG1(reconnection_2, _S2019, 1.0f, _S2022, _S2023);
                                float3  _S2054 = reflectBSDF(_S2053, _S2036);
                                spread_5 = _S2052;
                                throughput_11 = _S2054;
                                break;
                            }
                        }
                        bool _S2055 = spread_5 > 0.0f;
                        if(_S2055)
                        {
                            if(_S1768)
                            {
                                float3  lobe_throughput_0 = throughput_11 * make_float3 (sky_pdf_4);
                                chain_throughput_3 = lobe_throughput_0;
                            }
                            else
                            {
                                chain_throughput_3 = throughput_11;
                            }
                            SampleBSDF _S2056 = SampleBSDF_x24init_0(reconnection_2, chain_throughput_3, (&surface_11)->random_state, _S2028, last_b_2, spread_5);
                            lobe_6 = _S2056;
                        }
                    }
                }
            }
            bool _S2057 = last_b_2 == 0U;
            if(_S2057)
            {
                _S1943 = true;
            }
            else
            {
                _S1943 = last_b_2 == 4U;
            }
            if(_S1943)
            {
                _S1944 = true;
            }
            else
            {
                _S1944 = last_b_2 == 6U;
            }
            BSDFMaterial _S2058 = material_33;
            BSDFMaterial _S2059 = material_33;
            bool _S2060 = last_b_2 == 5U;
            float _S2061 = _slang_select(_S2060, _S2059.coat_roughness,_S2058.roughness);
            bool _S2062 = !_S1758;
            if(_S2062)
            {
                last_0 = !_S1944;
            }
            else
            {
                last_0 = false;
            }
            if(last_0)
            {
                bool _S2063 = _S2061 == 0.0f;
                if(_S2063)
                {
                    _S1945 = true;
                }
                else
                {
                    bool _S2064 = last_b_2 == 1U;
                    if(_S2064)
                    {
                        _S1945 = (_S1765.x) == (_S1765.y);
                    }
                    else
                    {
                        _S1945 = false;
                    }
                }
            }
            else
            {
                _S1945 = false;
            }
            if(_S2062)
            {
                _S1946 = last_b_2 == 1U;
            }
            else
            {
                _S1946 = false;
            }
            if(_S1946)
            {
                straight_0 = (material_33.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_1)
            {
                _S1947 = _S2062;
            }
            else
            {
                _S1947 = false;
            }
            if(_S1947)
            {
                _S1948 = last_b_2 == 1U;
            }
            else
            {
                _S1948 = false;
            }
            if(_S1948)
            {
                _S1949 = (_S1765.x) == (_S1765.y);
            }
            else
            {
                _S1949 = false;
            }
            if(_S1772)
            {
                _S1950 = !straight_0;
            }
            else
            {
                _S1950 = false;
            }
            if(_S1950)
            {
                _S1951 = true;
            }
            else
            {
                if(_S2062)
                {
                    uint _S2065 = droppedLobes(_S1756, material_33);
                    _S1951 = ((_S2065 >> last_b_2) & 1U) == 1U;
                }
                else
                {
                    _S1951 = false;
                }
            }
            if(_S1951)
            {
                if(replay_1)
                {
                    return _S1497;
                }
                b_9 = b_8;
                path_done_0 = true;
                layered_0 = layered_1;
                viewed_0 = _S1949;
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
                uint _S1998 = b_9 + 1U;
                raster_1 = _S1685;
                b_5 = _S1998;
                diffused_0 = diffused_2;
                is_inside_5 = is_inside_8;
                chain_throughput_1 = chain_throughput_3;
                reconnection_0 = reconnection_2;
                passes_0 = passes_2;
                continue;
            }
            BSDFMaterial _S2066 = material_33;
            bool _S2067 = isTranslucent_0(&_S2066);
            if(_S2067)
            {
                _S1952 = _S2057;
            }
            else
            {
                _S1952 = false;
            }
            if(_S1952)
            {
                _S1953 = (dot_0(reconnection_2, (&surface_11)->geometry_n)) < 0.0f;
            }
            else
            {
                _S1953 = false;
            }
            bool _S2068 = ((&lobe_6)->pdf) > 0.0f;
            if(_S2068)
            {
                if(_S1944)
                {
                    _S1954 = true;
                }
                else
                {
                    _S1954 = ((&lobe_6)->pdf * (&prev_1)->cos / ((&hit_3)->distance * (&hit_3)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S1954 = false;
            }
            bool _S2069 = ((&lobe_6)->pdf) > 0.0f;
            if(_S2069)
            {
                if(_S1944)
                {
                    _S1955 = true;
                }
                else
                {
                    _S1955 = _S2061 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1955 = false;
            }
            bool _S2070 = _S1501 == 1U;
            if(_S2070)
            {
                _S1956 = true;
            }
            else
            {
                _S1956 = _S1501 == 2U;
            }
            bool _S2071 = environmentMapped_0();
            if(nee_3)
            {
                _S1957 = !_S1945;
            }
            else
            {
                _S1957 = false;
            }
            if(_S1957)
            {
                collides_1 = !wrong_side_0;
            }
            else
            {
                collides_1 = false;
            }
            if(collides_1)
            {
                _S1958 = ((&lobe_6)->pdf) > 0.0f;
            }
            else
            {
                _S1958 = false;
            }
            if(_S1958)
            {
                if(_S1812)
                {
                    _S1959 = _S1954;
                }
                else
                {
                    _S1959 = false;
                }
                if(_S1959)
                {
                    if(_S1956)
                    {
                        _S1960 = true;
                    }
                    else
                    {
                        if(_S1820)
                        {
                            _S1960 = _S1503;
                        }
                        else
                        {
                            _S1960 = false;
                        }
                        if(_S1960)
                        {
                            _S1961 = _S2071;
                        }
                        else
                        {
                            _S1961 = false;
                        }
                        _S1960 = _S1961;
                    }
                }
                else
                {
                    _S1960 = false;
                }
                if(_S1960)
                {
                    _S1961 = true;
                }
                else
                {
                    bool _S2072 = !_S1812;
                    if(_S2072)
                    {
                        _S1961 = b_8 < last_b_1;
                    }
                    else
                    {
                        _S1961 = false;
                    }
                    if(_S1961)
                    {
                        bool _S2073 = !viewed_2;
                        if(_S2073)
                        {
                            diffused_2 = true;
                        }
                        else
                        {
                            if(_S1955)
                            {
                                if(_S1956)
                                {
                                    diffused_2 = true;
                                }
                                else
                                {
                                    bool _S2074 = _S1500 == 3U;
                                    if(_S2074)
                                    {
                                        diffused_2 = _S2071;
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
                    _S1961 = diffused_2;
                }
                _S1959 = _S1961;
            }
            else
            {
                _S1959 = false;
            }
            float _S2075 = (&lobe_6)->pdf;
            if(_S1768)
            {
                _S1960 = _S2062;
            }
            else
            {
                _S1960 = false;
            }
            if(_S1960)
            {
                if(_S1959)
                {
                    _S1961 = true;
                }
                else
                {
                    _S1961 = _S1526 < 4.294967296e+09f;
                }
            }
            else
            {
                _S1961 = false;
            }
            if(_S1961)
            {
                if(refracted_9)
                {
                    diffused_2 = true;
                }
                else
                {
                    BSDFMaterial _S2076 = material_33;
                    bool _S2077 = isTranslucent_0(&_S2076);
                    if(_S2077)
                    {
                        diffused_2 = _S2057;
                    }
                    else
                    {
                        diffused_2 = false;
                    }
                    if(diffused_2)
                    {
                        _S1962 = (dot_0((&surface_11)->smooth_n, reconnection_2) * _S1732) < 0.0f;
                    }
                    else
                    {
                        _S1962 = false;
                    }
                    diffused_2 = _S1962;
                }
                float _S2078 = closuresDensity_0((&ray_3)->unit_direction, reconnection_2, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1754, _S1765.x, _S1765.y, diffused_2, (&surface_11)->random_state);
                spread_5 = _S2078;
            }
            else
            {
                spread_5 = _S2075;
            }
            if(nee_3)
            {
                diffused_2 = !_S1945;
            }
            else
            {
                diffused_2 = false;
            }
            if(diffused_2)
            {
                _S1962 = !wrong_side_0;
            }
            else
            {
                _S1962 = false;
            }
            if(_S1962)
            {
                float3  _S2079 = (&surface_11)->smooth_n;
                float3  _S2080 = - (&surface_11)->smooth_n;
                float3  _S2081 = _slang_select(_S1953, _S2080,_S2079);
                float3  _S2082 = (&ray_3)->origin;
                float3  _S2083 = (&surface_11)->smooth_n;
                float3  _S2084 = _slang_select(_S1762, _S1496,_S2083);
                NEEVertex _S2085 = NEEVertex_x24init_0(false, spread_5, _S2082, _S2084, (&ray_3)->origin + make_float3 ((&surface_11)->geometry_offset) * _S2081);
                nee_vertex_1 = _S2085;
            }
            else
            {
                if(_S1758)
                {
                    passes_2 = true;
                }
                else
                {
                    passes_2 = last_b_2 != 1U;
                }
                if(passes_2)
                {
                    _S1963 = true;
                }
                else
                {
                    _S1963 = (_S1765.x) != (_S1765.y);
                }
                if(_S1963)
                {
                    (&nee_vertex_1)->none = true;
                }
            }
            if(_S1812)
            {
                bool _S2086 = !_S1954;
                if(_S2086)
                {
                    return _S1497;
                }
                bool _S2087 = _S1501 != 1U;
                if(_S2087)
                {
                    passes_2 = _S1501 != 2U;
                }
                else
                {
                    passes_2 = false;
                }
                if(passes_2)
                {
                    if(_S1820)
                    {
                        path_done_0 = _S1503;
                    }
                    else
                    {
                        path_done_0 = false;
                    }
                    if(path_done_0)
                    {
                        float _S2088 = _slang_select(nee_3, spread_5,0.0f);
                        float _S2089 = escapeWeight_0(_S2088, (&r_7)->dir);
                        density_16 = _S2089;
                    }
                    else
                    {
                        density_16 = 1.0f;
                    }
                    bool _S2090 = _S1499 < _S1498;
                    if(_S2090)
                    {
                        bool _S2091 = suffixWithin(counts_9, (&r_7)->bounces, limits_2);
                        path_done_0 = !_S2091;
                    }
                    else
                    {
                        path_done_0 = false;
                    }
                    if(path_done_0)
                    {
                        return _S1497;
                    }
                    bool _S2092 = blurs(_S1526, (F32_min((min_pdf_4), (spread_5))));
                    if(_S2090)
                    {
                        if(_S2092)
                        {
                            path_done_0 = true;
                        }
                        else
                        {
                            uint _S2093 = extractBits_0((&r_7)->bounces, 31U, 1U);
                            path_done_0 = _S2093 == 1U;
                        }
                    }
                    else
                    {
                        path_done_0 = false;
                    }
                    if(path_done_0)
                    {
                        return _S1497;
                    }
                    return Shift_x24init_0(throughput_7 * ((&lobe_6)->throughput * make_float3 ((&lobe_6)->pdf)) * (&r_7)->radiance * make_float3 (density_16) / make_float3 ((&r_7)->jac), density_14 * (&lobe_6)->pdf / (&r_7)->jac);
                }
                float3  _S2094 = throughput_7 * make_float3 ((&lobe_6)->pdf);
                float _S2095 = density_14 * (&lobe_6)->pdf;
                throughput_10 = _S2094;
                density_16 = _S2095;
            }
            else
            {
                throughput_10 = throughput_7;
                density_16 = density_14;
            }
            uint _S2096 = (fcptLayers((hit_3)));
            bool _S2097 = _S2096 > 1U;
            if(_S2097)
            {
                passes_2 = (last_b_2 == 1U) != passed_1;
            }
            else
            {
                passes_2 = false;
            }
            if(viewed_2)
            {
                _S1963 = passes_2;
            }
            else
            {
                _S1963 = false;
            }
            if(_S1963)
            {
                return _S1497;
            }
            if(replay_1)
            {
                _S1964 = b_8 <= _S1507;
            }
            else
            {
                _S1964 = false;
            }
            if(_S1964)
            {
                _S1965 = _S1731;
            }
            else
            {
                _S1965 = false;
            }
            if(_S1965)
            {
                _S1966 = _S1954;
            }
            else
            {
                _S1966 = false;
            }
            if(_S1966)
            {
                _S1967 = true;
            }
            else
            {
                if(viewed_2)
                {
                    _S1967 = !_S1955;
                }
                else
                {
                    _S1967 = false;
                }
            }
            if(_S1967)
            {
                return _S1497;
            }
            if(viewed_2)
            {
                float3  _S2098 = throughput_10 * ((&lobe_6)->throughput * make_float3 ((&lobe_6)->pdf));
                float _S2099 = (&lobe_6)->pdf;
                throughput_11 = _S2098;
                density_17 = _S2099;
            }
            else
            {
                float3  _S2100 = throughput_10 * max_0((&lobe_6)->throughput, _S1496);
                throughput_11 = _S2100;
                density_17 = density_16;
            }
            if(_S1784)
            {
                _S1968 = !_S1799;
            }
            else
            {
                _S1968 = false;
            }
            bool _S2101;
            if(_S1968)
            {
                _S2101 = _S1731;
            }
            else
            {
                _S2101 = false;
            }
            bool _S2102;
            if(_S2101)
            {
                _S2102 = _S1954;
            }
            else
            {
                _S2102 = false;
            }
            if(_S2102)
            {
                chain_1 = here_0;
                uint _S2103 = insertBits_0((&chain_1)->path, last_b_2, 18U, 3U);
                uint _S2104 = _slang_select(nee_3, 1U,0U);
                uint _S2105 = insertBits_0(_S2103, _S2104, 21U, 1U);
                (&chain_1)->path = _S2105;
                float _S2106 = (&chain_1)->jac * (&lobe_6)->pdf;
                (&chain_1)->jac = _S2106;
                (&chain_1)->dir = reconnection_2;
                uint _S2107 = counts_9 & 3749574623U;
                (&chain_1)->bounces = _S2107;
                chain_throughput_3 = throughput_11;
            }
            else
            {
                chain_throughput_3 = chain_throughput_2;
            }
            Vertex _S2108 = Vertex_x24init_0(_S1955, last_b_2, (&lobe_6)->pdf, (F32_abs((dot_0((&surface_11)->geometry_n, reconnection_2)))), is_inside_7);
            prev_1 = _S2108;
            bool _S2109 = !_S1945;
            bool _S2110;
            if(_S2109)
            {
                _S2110 = !straight_0;
            }
            else
            {
                _S2110 = false;
            }
            bool _S2111;
            if(_S2110)
            {
                _S2111 = !passes_2;
            }
            else
            {
                _S2111 = false;
            }
            if(_S2111)
            {
                float _S2112 = (F32_min((min_pdf_4), (spread_5)));
                min_pdf_5 = _S2112;
            }
            else
            {
                min_pdf_5 = min_pdf_4;
            }
            bool _S2113 = !straight_0;
            bool _S2114;
            if(_S2113)
            {
                _S2114 = !passes_2;
            }
            else
            {
                _S2114 = false;
            }
            if(_S2114)
            {
                uint _S2115 = bounceKind(last_b_2, _S1953);
                uint _S2116 = taken(counts_9, _S2115);
                counts_10 = _S2116;
                diffused_3 = _S1944;
            }
            else
            {
                counts_10 = counts_9;
                diffused_3 = diffused_1;
            }
            bool _S2117 = last_b_2 == 1U;
            bool _S2118;
            if(_S2117)
            {
                _S2118 = (_S1765.x) == (_S1765.y);
            }
            else
            {
                _S2118 = false;
            }
            float sky_pdf_5 = _slang_select(_S2118, sky_pdf_3,spread_5);
            float _S2119 = _slang_select(_S1758, 0.0f,sky_pdf_5);
            float _S2120 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_6)->pdf))))), (3.14159274101257324f)));
            float _S2121 = _slang_select(_S2109, _S2120,0.0f);
            float _S2122 = spread_4 + _S2121;
            bool _S2123;
            if(refracted_9)
            {
                _S2123 = !_S1953;
            }
            else
            {
                _S2123 = false;
            }
            if(_S2123)
            {
                bool _S2124 = !is_inside_7;
                is_inside_8 = _S2124;
            }
            else
            {
                is_inside_8 = is_inside_7;
            }
            FKSurface _S2125 = surface_11;
            bool _S2126 = boundsVolume_0(&_S2125);
            bool _S2127;
            if(_S2126)
            {
                _S2127 = !passes_2;
            }
            else
            {
                _S2127 = false;
            }
            if(_S2127)
            {
                FKSurface faced_2 = surface_11;
                float3  _S2128 = (&surface_11)->geometry_n;
                float3  _S2129 = - (&surface_11)->geometry_n;
                float3  _S2130 = _slang_select(turned_1, _S2129,_S2128);
                (&faced_2)->geometry_n = _S2130;
                FKMedium _S2131 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S2132 = (fcptOutsideMedium((hit_3)));
                FKSurface _S2133 = faced_2;
                FKMedium _S2134 = _S2131;
                FKMedium _S2135 = _S2132;
                MediumSides _S2136 = mediumSides_0(&_S2133, &_S2134, filling_2, (&ray_3)->unit_direction, &_S2135);
                bool _S2137 = ((dot_0(reconnection_2, (&surface_11)->geometry_n)) > 0.0f) == ((dot_0((&surface_11)->geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S2138 = _slang_select(_S2137, _S2136.front.scatter,_S2136.behind.scatter);
                scatter_in_0 = _S2138;
                float3  _S2139 = scatter_in_0;
                float _S2140 = upsample(scatter_in_0, wavelength_15);
                float3  _S2141 = make_float3 (_S2140);
                float3  _S2142 = _slang_select(_S1807, _S2141,_S2139);
                scatter_in_0 = _S2142;
                float3  _S2143 = _slang_select(_S2137, _S2136.front.extinction,_S2136.behind.extinction);
                extinction_in_0 = _S2143;
                float3  _S2144 = extinction_in_0;
                float _S2145 = upsample(extinction_in_0, wavelength_15);
                float3  _S2146 = make_float3 (_S2145);
                float3  _S2147 = _slang_select(_S1807, _S2146,_S2144);
                extinction_in_0 = _S2147;
                float _S2148 = _slang_select(_S2137, _S2136.front.g,_S2136.behind.g);
                g_in_0 = _S2148;
                uint _S2149 = _S2136.fillings.x;
                uint _S2150 = _S2136.fillings.y;
                uint _S2151 = _slang_select(_S2137, _S2150,_S2149);
                bool _S2152 = (fcptVaryingUsed());
                uint _S2153 = _slang_select(_S2152, _S2151,4294967295U);
                filling_2 = _S2153;
            }
            (&ray_3)->unit_direction = reconnection_2;
            bool _S2154 = !passes_2;
            if(_S2154)
            {
                float _S2155 = (&surface_11)->geometry_offset;
                float _S2156 = _slang_select(straight_0, 0.0f,_S2155);
                float3  _S2157 = (&surface_11)->smooth_n;
                float3  _S2158 = - (&surface_11)->smooth_n;
                bool _S2159 = is_inside_8 != _S1953;
                float3  _S2160 = _slang_select(_S2159, _S2158,_S2157);
                float3  _S2161 = (&ray_3)->origin + make_float3 (_S2156) * _S2160;
                (&ray_3)->origin = _S2161;
            }
            throughput_10 = throughput_11;
            density_16 = density_17;
            viewed_2 = _S1949;
            reconnection_2 = throughput_9;
            sky_pdf_4 = _S2119;
            spread_5 = _S2122;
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
        bool _S2162 = !scatter_2;
        if(_S2162)
        {
            _S1859 = true;
        }
        else
        {
            _S1859 = straight_0;
        }
        if(_S1859)
        {
            refracted_9 = true;
        }
        else
        {
            refracted_9 = passes_2;
        }
        if(refracted_9)
        {
            _S1860 = last_b_1 < 30U;
        }
        else
        {
            _S1860 = false;
        }
        if(_S1860)
        {
            uint last_b_3 = last_b_1 + 1U;
            last_b_2 = last_b_3;
        }
        else
        {
            last_b_2 = last_b_1;
        }
        if(_S2162)
        {
            _S1943 = true;
        }
        else
        {
            _S1943 = straight_0;
        }
        uint counts_11;
        if(_S1943)
        {
            uint _S2163 = counted(counts_10, 24U);
            counts_11 = _S2163;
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
        bool _S2164 = b_8 >= last_b_2;
        if(_S2164)
        {
            if(nee_3)
            {
                _S1944 = true;
            }
            else
            {
                _S1944 = _S2162;
            }
        }
        else
        {
            _S1944 = false;
        }
        if(_S1772)
        {
            bool _S2165 = !_S1774;
            last_0 = _S2165;
        }
        else
        {
            last_0 = _S1944;
        }
        if(replay_1)
        {
            _S1945 = last_0;
        }
        else
        {
            _S1945 = false;
        }
        if(_S1945)
        {
            return _S1497;
        }
        if(_S1784)
        {
            if(collides_0)
            {
                float3  _S2166 = pathColor(throughput_10 * emission_1, spectral_weight_1, wavelength_15);
                Reservoir candidate_7 = chain_1;
                uint _S2167 = extractBits_0((&chain_1)->path, 10U, 2U);
                bool _S2168 = _S2167 == 1U;
                if(_S2168)
                {
                    float3  _S2169 = safeDivide(_S2166, chain_throughput_3);
                    (&candidate_7)->radiance = _S2169;
                }
                Reservoir _S2170 = withEnd(candidate_7, 2U, b_8, _S2166, counts_11);
                offer(sel_4, _S2170, _S2166 * make_float3 (scale_5) / make_float3 (density_16));
            }
            if(collides_0)
            {
                _S1946 = true;
            }
            else
            {
                _S1946 = scatter_2;
            }
            if(_S1946)
            {
                float _S2171 = survivalProbability(abs_0(throughput_10), density_16);
                density_17 = _S2171;
            }
            else
            {
                density_17 = 1.0f;
            }
            if(last_0)
            {
                _S1947 = true;
            }
            else
            {
                bool _S2172 = density_17 < 1.0f;
                if(_S2172)
                {
                    uint _S2173 = noiseAddress((&r_7)->seed, b_8);
                    Random _S2174 = draw(_S2173, 8U);
                    _S1947 = density_17 < (_S2174.value);
                }
                else
                {
                    _S1947 = false;
                }
            }
            if(_S1947)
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
                uint _S1998 = b_9 + 1U;
                raster_1 = _S1685;
                b_5 = _S1998;
                diffused_0 = diffused_2;
                is_inside_5 = is_inside_8;
                chain_throughput_1 = chain_throughput_3;
                reconnection_0 = reconnection_2;
                passes_0 = passes_2;
                continue;
            }
            float _S2175 = density_16 * density_17;
            density_17 = _S2175;
        }
        else
        {
            density_17 = density_16;
        }
        uint _S2176 = layer_2 ^ 1U;
        uint _S2177 = _slang_select(passes_2, _S2176,0U);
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
            layer_1 = _S2177;
            passed_0 = passes_2;
            throughput_3 = throughput_10;
            min_pdf_2 = min_pdf_5;
            diffused_2 = diffused_3;
            counts_7 = counts_11;
            density_11 = density_17;
            sky_pdf_1 = sky_pdf_4;
            spread_1 = spread_5;
            passes_2 = false;
            uint _S1998 = b_9 + 1U;
            raster_1 = _S1685;
            b_5 = _S1998;
            diffused_0 = diffused_2;
            is_inside_5 = is_inside_8;
            chain_throughput_1 = chain_throughput_3;
            reconnection_0 = reconnection_2;
            passes_0 = passes_2;
            continue;
        }
        if(straight_0)
        {
            _S1946 = true;
        }
        else
        {
            _S1946 = _S1758;
        }
        if(_S1946)
        {
            _S1947 = true;
        }
        else
        {
            _S1947 = collides_0;
        }
        bool _S2178 = !_S1947;
        if(_S2178)
        {
            hit_3 = _S1830;
        }
        FKRay _S2179 = ray_3;
        float _S2180 = distance_3(reconnection_2, (&ray_3)->origin) * 1.0010000467300415f;
        if(replay_1)
        {
            _S1948 = _S1813;
        }
        else
        {
            _S1948 = false;
        }
        if(_S1948)
        {
            _S1949 = _S1500 == 1U;
        }
        else
        {
            _S1949 = false;
        }
        float _S2181 = _slang_select(_S1949, _S2180,4.294967296e+09f);
        FKHit _S2182 = (fcptTraverseInstanceBVH((_S2179), (_S1699), (_S2181), (!_S1758), (hit_3), (viewed_2)));
        hit_3 = _S2182;
        if(replay_1)
        {
            _S1950 = _S1813;
        }
        else
        {
            _S1950 = false;
        }
        if(_S1950)
        {
            _S1951 = _S1500 == 1U;
        }
        else
        {
            _S1951 = false;
        }
        if(_S1951)
        {
            _S1952 = ((&hit_3)->instance_index) == (_S1508.instance_index);
        }
        else
        {
            _S1952 = false;
        }
        if(_S1952)
        {
            _S1953 = ((&hit_3)->triangle_index) == (_S1508.triangle_index);
        }
        else
        {
            _S1953 = false;
        }
        if(_S1953)
        {
            (&hit_3)->uv = _S1508.uv;
            float _S2183 = distance_3(reconnection_2, (&ray_3)->origin);
            (&hit_3)->distance = _S2183;
        }
        if(replay_1)
        {
            _S1954 = _S1813;
        }
        else
        {
            _S1954 = false;
        }
        if(_S1954)
        {
            _S1955 = _S1500 == 3U;
        }
        else
        {
            _S1955 = false;
        }
        if(_S1955)
        {
            _S1956 = ((&hit_3)->instance_index) != 4294967295U;
        }
        else
        {
            _S1956 = false;
        }
        if(_S1956)
        {
            return _S1497;
        }
        Reservoir _S2184 = r_7;
        Reservoir _S2185 = chain_1;
        uint _S2186 = filling_2;
        for(;;)
        {
            bool _S2187 = (fcptVaryingUsed());
            if(_S2187)
            {
                _S1957 = _S2186 != 4294967295U;
            }
            else
            {
                _S1957 = false;
            }
            if(_S1957)
            {
                float _S2188 = (fcptMajorant((_S2186)));
                bool _S2189 = _S2188 > 0.0f;
                collides_1 = _S2189;
            }
            else
            {
                bool _S2190 = any_0(scatter_in_0 > make_float3 (0.0f));
                collides_1 = _S2190;
            }
            if(replay_1)
            {
                _S1958 = _S1813;
            }
            else
            {
                _S1958 = false;
            }
            if(_S1958)
            {
                _S1959 = _S1500 == 1U;
            }
            else
            {
                _S1959 = false;
            }
            if(_S1959)
            {
                _S1960 = collides_1;
            }
            else
            {
                _S1960 = false;
            }
            if(_S1960)
            {
                ended_0 = _S1497;
                diffused_2 = diffused_3;
                min_pdf_3 = min_pdf_5;
                counts_8 = counts_11;
                sky_pdf_2 = sky_pdf_4;
                spread_2 = spread_5;
                width_4 = width_9;
                density_12 = density_17;
                throughput_9 = throughput_10;
                b_9 = b_8;
                _S1961 = true;
                break;
            }
            bool _S2191 = (&prev_1)->rough;
            if(_S2191)
            {
                _S1961 = !collides_1;
            }
            else
            {
                _S1961 = false;
            }
            (&prev_1)->rough = _S1961;
            uint _S2192 = b_8 + 320U;
            bool _S2193 = b_8 == 4294967295U;
            uint _S2194 = _slang_select(_S2193, 384U,_S2192);
            uint _S2195 = stream(_S2184.seed, _S2194);
            uint tracking_1 = _S2195;
            weight_2 = _S1514;
            glowed_0 = _S1496;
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
                    _S1495 = int(2);
                    break;
                }
                float _S2196 = (&hit_3)->distance;
                if(_S1957)
                {
                    float3  _S2197 = (&ray_3)->origin;
                    float3  _S2198 = (&ray_3)->unit_direction;
                    float _S2199 = (&hit_3)->distance;
                    bool _S2200 = b_9 == 4294967295U;
                    uint _S2201 = _slang_select(_S2200, 0U,b_9);
                    uint _S2202 = (&prev_1)->lobe;
                    uint _S2203 = _slang_select(_S2200, 3U,_S2202);
                    float _S2204 = (fcptTrackMedium((_S2186), (_S2197), (_S2198), (_S2199), (&tracking_1), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S2201), (_S2203), (_S2200)));
                    spread_3 = _S2204;
                }
                else
                {
                    if(collides_1)
                    {
                        uint _S2205 = noiseAddress(_S2184.seed, b_9);
                        Random _S2206 = draw(_S2205, 10U);
                        float _S2207 = 3.0f * _S2206.value;
                        uint _S2208 = (U32_min((uint(_S2207)), (2U)));
                        float _S2209 = - (F32_log((1.0f - (_S2207 - float(_S2208))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S2208);
                        spread_3 = _S2209;
                    }
                    else
                    {
                        spread_3 = _S2196;
                    }
                }
                bool _S2210 = !(spread_3 < ((&hit_3)->distance));
                if(_S2210)
                {
                    _S1495 = int(2);
                    break;
                }
                fcptScattered((scatter_in_0), (extinction_in_0));
                if(_S1957)
                {
                    _S1962 = _S1784;
                }
                else
                {
                    _S1962 = false;
                }
                if(_S1962)
                {
                    _S1963 = (b_9 + 1U) <= last_b_2;
                }
                else
                {
                    _S1963 = false;
                }
                if(_S1963)
                {
                    float3  _S2211 = pathColor(throughput_11 * glowed_0, spectral_weight_1, wavelength_15);
                    float3  _S2212 = _S2211 / make_float3 (density_12);
                    float3  _S2213 = sel_4->glow + _S2212;
                    sel_4->glow = _S2213;
                }
                else
                {
                }
                glowed_0 = _S1496;
                uint b_10 = b_9 + 1U;
                bool _S2214 = b_10 > last_b_2;
                if(_S2214)
                {
                    _S1964 = true;
                }
                else
                {
                    bool _S2215 = withinLimits(counts_8, limits_2);
                    _S1964 = !_S2215;
                }
                if(_S1964)
                {
                    _S1495 = int(1);
                    ended_0 = _S1497;
                    spread_3 = spread_2;
                    width_5 = width_4;
                    throughput_9 = throughput_11;
                    b_6 = b_10;
                    break;
                }
                float3  _S2216 = (&ray_3)->origin + make_float3 (spread_3) * (&ray_3)->unit_direction;
                (&ray_3)->origin = _S2216;
                bool _S2217 = !_S1957;
                if(_S2217)
                {
                    float3  _S2218 = flightWeight_0(scatter_in_0, extinction_in_0, spread_3, true);
                    float3  _S2219 = throughput_11 * _S2218;
                    throughput_9 = _S2219;
                }
                else
                {
                    if(_S1807)
                    {
                        float _S2220 = upsample(weight_2, wavelength_15);
                        float3  _S2221 = throughput_11 * make_float3 (_S2220);
                        throughput_9 = _S2221;
                    }
                    else
                    {
                        float3  _S2222 = throughput_11 * weight_2;
                        throughput_9 = _S2222;
                    }
                }
                uint _S2223 = stream(_S2184.seed, b_10 + 320U);
                tracking_1 = _S2223;
                weight_2 = _S1514;
                float width_12 = width_4 + spread_2 * spread_3;
                float _S2224 = spread_2 + 3.14159274101257324f;
                if(_S1784)
                {
                    _S1965 = true;
                }
                else
                {
                    bool _S2225 = b_10 == _S1507;
                    if(_S2225)
                    {
                        _S1965 = _S2217;
                    }
                    else
                    {
                        _S1965 = false;
                    }
                }
                float3  f_15;
                if(_S1965)
                {
                    float3  _S2226 = (&ray_3)->origin;
                    float3  _S2227 = (&ray_3)->unit_direction;
                    float3  _S2228 = (&ray_3)->unit_direction;
                    uint _S2229 = noiseAddress(_S2184.seed, b_10);
                    float3  _S2230 = extinction_in_0;
                    float3  _S2231 = extinction_in_0;
                    uint2  _S2232 = make_uint2 (_S2186);
                    float3  _S2233 = (&ray_3)->unit_direction;
                    uint _S2234 = arrivalLobe_0(b_10, (&prev_1)->lobe);
                    FKHit _S2235 = _S1830;
                    ShadowContext _S2236 = ShadowContext_x24init_0(_S2230, _S2231, _S2232, _S2233, b_10, _S2234, false, spread_3, width_12, &_S2235, false);
                    ShadowContext _S2237 = _S2236;
                    TreeSample _S2238 = sampleLightTree_0(_S2226, _S2227, _S2228, 0.0f, true, _S2229, &_S2237);
                    float _S2239 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S2238.dir));
                    bool _S2240 = b_10 < last_b_2;
                    if(_S2240)
                    {
                        _S1966 = (_S2238.density) > 0.0f;
                    }
                    else
                    {
                        _S1966 = false;
                    }
                    float _S2241 = _slang_select(_S1966, _S2239,0.0f);
                    float3  _S2242 = throughput_9 * _S2238.radiance;
                    float _S2243 = powerHeuristic(_S2238.density, _S2241);
                    float3  _S2244 = pathColor(_S2242 * make_float3 (_S2239 * _S2243), spectral_weight_1, wavelength_15);
                    f_15 = _S2244;
                }
                else
                {
                    f_15 = _S1496;
                }
                if(replay_1)
                {
                    _S1966 = b_10 == _S1507;
                }
                else
                {
                    _S1966 = false;
                }
                if(_S1966)
                {
                    bool _S2245 = _S1500 == 2U;
                    if(_S2245)
                    {
                        float _S2246 = resamplingTarget(f_15);
                        _S1967 = _S2246 > 0.0f;
                    }
                    else
                    {
                        _S1967 = false;
                    }
                    if(_S1967)
                    {
                        Shift _S2247 = Shift_x24init_0(f_15, 1.0f);
                        _S1495 = int(1);
                        ended_0 = _S2247;
                        spread_3 = _S2224;
                        width_5 = width_12;
                        b_6 = b_10;
                        break;
                    }
                    _S1495 = int(1);
                    ended_0 = _S1497;
                    spread_3 = _S2224;
                    width_5 = width_12;
                    b_6 = b_10;
                    break;
                }
                if(replay_1)
                {
                    _S1967 = b_10 >= last_b_2;
                }
                else
                {
                    _S1967 = false;
                }
                if(_S1967)
                {
                    _S1495 = int(1);
                    ended_0 = _S1497;
                    spread_3 = _S2224;
                    width_5 = width_12;
                    b_6 = b_10;
                    break;
                }
                if(_S1784)
                {
                    Reservoir candidate_8 = _S2185;
                    uint _S2248 = extractBits_0(_S2185.path, 24U, 8U);
                    uint _S2249 = insertBits_0(0U, _S2248, 24U, 8U);
                    uint _S2250 = extractBits_0(_S2185.path, 10U, 2U);
                    bool _S2251 = _S2250 == 1U;
                    if(_S2251)
                    {
                        float3  _S2252 = safeDivide(f_15, chain_throughput_3);
                        (&candidate_8)->radiance = _S2252;
                        bool _S2253 = blurs(_S1526, min_pdf_3);
                        uint _S2254 = suffixBounces(counts_8, _S2185.bounces, false, _S2253);
                        (&candidate_8)->bounces = _S2254;
                    }
                    else
                    {
                        uint _S2255 = insertBits_0(_S2249, b_10 + 1U, 5U, 5U);
                        uint _S2256 = insertBits_0(_S2255, 2U, 10U, 2U);
                        (&candidate_8)->path = _S2256;
                    }
                    Reservoir _S2257 = withEnd(candidate_8, 0U, b_10, f_15, counts_8);
                    offer(sel_4, _S2257, f_15 * make_float3 (scale_5) / make_float3 (density_12));
                    float _S2258 = survivalProbability(abs_0(throughput_9), density_12);
                    bool _S2259 = b_10 >= last_b_2;
                    if(_S2259)
                    {
                        _S1968 = true;
                    }
                    else
                    {
                        bool _S2260 = _S2258 < 1.0f;
                        if(_S2260)
                        {
                            uint _S2261 = noiseAddress(_S2184.seed, b_10);
                            Random _S2262 = draw(_S2261, 8U);
                            _S1968 = _S2258 < (_S2262.value);
                        }
                        else
                        {
                            _S1968 = false;
                        }
                    }
                    if(_S1968)
                    {
                        _S1495 = int(1);
                        ended_0 = _S1497;
                        spread_3 = _S2224;
                        width_5 = width_12;
                        b_6 = b_10;
                        break;
                    }
                    float _S2263 = density_12 * _S2258;
                    density_12 = _S2263;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S2264 = noiseAddress(_S2184.seed, b_10);
                float3  _S2265 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S2264, &phase_pdf_1);
                (&ray_3)->unit_direction = _S2265;
                uint _S2266 = taken(counts_8, 18U);
                float _S2267 = (F32_min((min_pdf_3), (phase_pdf_1)));
                NEEVertex _S2268 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_3)->origin, _S1496, (&ray_3)->origin);
                nee_vertex_1 = _S2268;
                Vertex _S2269 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_8);
                prev_1 = _S2269;
                float _S2270 = (&prev_1)->pdf;
                FKRay _S2271 = ray_3;
                FKHit _S2272 = (fcptTraverseInstanceBVH((_S2271), (true), (4.294967296e+09f), (false), (_S1830), (false)));
                hit_3 = _S2272;
                b_9 = b_10;
                throughput_11 = throughput_9;
                counts_8 = _S2266;
                spread_2 = _S2224;
                width_4 = width_12;
                min_pdf_3 = _S2267;
                diffused_2 = false;
                sky_pdf_2 = _S2270;
            }
            if(_S1495 != int(2))
            {
                spread_2 = spread_3;
                width_4 = width_5;
                b_9 = b_6;
                _S1961 = true;
                break;
            }
            ended_0 = _S1497;
            throughput_9 = throughput_11;
            _S1961 = false;
            break;
        }
        if(_S1961)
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
            layer_1 = _S2177;
            passed_0 = passes_2;
            throughput_3 = throughput_9;
            min_pdf_2 = min_pdf_3;
            counts_7 = counts_8;
            density_11 = density_12;
            sky_pdf_1 = sky_pdf_2;
            spread_1 = spread_2;
            passes_2 = false;
            uint _S1998 = b_9 + 1U;
            raster_1 = _S1685;
            b_5 = _S1998;
            diffused_0 = diffused_2;
            is_inside_5 = is_inside_8;
            chain_throughput_1 = chain_throughput_3;
            reconnection_0 = reconnection_2;
            passes_0 = passes_2;
            continue;
        }
        if(viewed_2)
        {
            _S1962 = b_9 == b_8;
        }
        else
        {
            _S1962 = false;
        }
        bool _S2273 = ((&hit_3)->instance_index) == 4294967295U;
        if(_S2273)
        {
            if(replay_1)
            {
                _S1963 = b_9 > last_b_2;
            }
            else
            {
                _S1963 = false;
            }
            if(_S1963)
            {
                _S1964 = !straight_0;
            }
            else
            {
                _S1964 = false;
            }
            if(_S1964)
            {
                return _S1497;
            }
            if(replay_1)
            {
                bool _S2274 = blurs(_S1526, min_pdf_3);
                Reservoir _S2275 = r_7;
                Reservoir _S2276 = chain_1;
                FKRay _S2277 = ray_3;
                Vertex _S2278 = prev_1;
                NEEVertex _S2279 = nee_vertex_1;
                Shift _S2280 = escape_0(&_S2275, replay_1, _S1507, _S1500, _S1498, _S1501, scale_5, strata_2, &_S2276, chain_throughput_3, b_9, &_S2277, throughput_9, density_12, &_S2278, &_S2279, sky_pdf_2, spectral_weight_1, wavelength_15, counts_8, _S2274, sel_4);
                return _S2280;
            }
            bool _S2281 = b_9 <= last_b_2;
            if(_S2281)
            {
                _S1965 = true;
            }
            else
            {
                _S1965 = straight_0;
            }
            if(_S1965)
            {
                bool _S2282 = blurs(_S1526, min_pdf_3);
                Reservoir _S2283 = r_7;
                Reservoir _S2284 = chain_1;
                FKRay _S2285 = ray_3;
                Vertex _S2286 = prev_1;
                NEEVertex _S2287 = nee_vertex_1;
                Shift _S2288 = escape_0(&_S2283, replay_1, _S1507, _S1500, _S1498, _S1501, scale_5, strata_2, &_S2284, chain_throughput_3, b_9, &_S2285, throughput_9, density_12, &_S2286, &_S2287, sky_pdf_2, spectral_weight_1, wavelength_15, counts_8, _S2282, sel_4);
            }
            path_done_0 = true;
            layered_0 = wrong_side_0;
            viewed_0 = _S1962;
            last_b_0 = last_b_2;
            width_3 = width_4;
            layer_1 = _S2177;
            passed_0 = passes_2;
            throughput_3 = throughput_9;
            min_pdf_2 = min_pdf_3;
            counts_7 = counts_8;
            density_11 = density_12;
            sky_pdf_1 = sky_pdf_2;
            spread_1 = spread_2;
            passes_2 = false;
            uint _S1998 = b_9 + 1U;
            raster_1 = _S1685;
            b_5 = _S1998;
            diffused_0 = diffused_2;
            is_inside_5 = is_inside_8;
            chain_throughput_1 = chain_throughput_3;
            reconnection_0 = reconnection_2;
            passes_0 = passes_2;
            continue;
        }
        FKHit _S2289 = hit_3;
        uint _S2290 = filling_2;
        float3  _S2291 = scatter_in_0;
        float3  _S2292 = extinction_in_0;
        float3  _S2293 = weight_2;
        float3  _S2294 = glowed_0;
        bool _S2295 = b_9 >= last_b_2;
        float3  _S2296 = _slang_select(_S2295, _S1496,_S2294);
        float3  _S2297 = (&ray_3)->origin + make_float3 (_S2289.distance) * (&ray_3)->unit_direction;
        (&ray_3)->origin = _S2297;
        bool _S2298 = (fcptVaryingUsed());
        if(_S2298)
        {
            _S1963 = _S2290 != 4294967295U;
        }
        else
        {
            _S1963 = false;
        }
        if(_S1963)
        {
            if(_S1784)
            {
                float3  _S2299 = pathColor(throughput_9 * _S2296, spectral_weight_1, wavelength_15);
                float3  _S2300 = _S2299 / make_float3 (density_12);
                float3  _S2301 = sel_4->glow + _S2300;
                sel_4->glow = _S2301;
            }
            else
            {
            }
            float3  _S2302 = throughput_9 * _S2293;
            throughput_11 = _S2302;
        }
        else
        {
            bool _S2303 = any_0(_S2292 > _S1496);
            if(_S2303)
            {
                float3  _S2304 = flightWeight_0(_S2291, _S2292, _S2289.distance, false);
                float3  _S2305 = throughput_9 * _S2304;
                throughput_11 = _S2305;
            }
            else
            {
                throughput_11 = throughput_9;
            }
        }
        float width_13 = width_4 + spread_2 * _S2289.distance;
        path_done_0 = path_done_1;
        layered_0 = wrong_side_0;
        viewed_0 = _S1962;
        last_b_0 = last_b_2;
        width_3 = width_13;
        layer_1 = _S2177;
        passed_0 = passes_2;
        throughput_3 = throughput_11;
        min_pdf_2 = min_pdf_3;
        counts_7 = counts_8;
        density_11 = density_12;
        sky_pdf_1 = sky_pdf_2;
        spread_1 = spread_2;
        passes_2 = false;
        uint _S1998 = b_9 + 1U;
        raster_1 = _S1685;
        b_5 = _S1998;
        diffused_0 = diffused_2;
        is_inside_5 = is_inside_8;
        chain_throughput_1 = chain_throughput_3;
        reconnection_0 = reconnection_2;
        passes_0 = passes_2;
    }
    return _S1497;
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
    Random _S2306 = pcg(state_4);
    Random _S2307 = pcg(_S2306.state);
    float _S2308 = 6.28318548202514648f * _S2306.value;
    float _S2309 = (F32_sqrt((-2.0f * clamp_0((F32_log((_S2307.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S2307.state, _S2309 * (F32_cos((_S2308))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_5, float3  value_2)
{
    RandomSphere _S2310;
    (&_S2310)->state = state_5;
    (&_S2310)->value = value_2;
    return _S2310;
}

__device__ RandomSphere random_sphere(uint state_6)
{
    Random _S2311 = normal_distribution(state_6);
    Random _S2312 = normal_distribution(_S2311.state);
    Random _S2313 = normal_distribution(_S2312.state);
    float3  _S2314 = make_float3 (_S2311.value, _S2312.value, _S2313.value);
    float3  _S2315 = ((((_S2314)) * make_float3(rnorm3df(((_S2314)).x, ((_S2314)).y, ((_S2314)).z))));
    return RandomSphere_x24init_0(_S2313.state, _S2315);
}

__device__ float3  worldToTangent(float3  v_13, float3  n_17)
{
    float3  a_8 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S2316 = (F32_abs((dot_0(n_17, a_8)))) > 0.9999847412109375f;
    float3  a_9;
    if(_S2316)
    {
        float3  _S2317 = make_float3 (1.0f, 0.0f, 0.0f);
        a_9 = _S2317;
    }
    else
    {
        a_9 = a_8;
    }
    float3  _S2318 = cross_0(n_17, a_9);
    float3  _S2319 = ((((_S2318)) * make_float3(rnorm3df(((_S2318)).x, ((_S2318)).y, ((_S2318)).z))));
    float3  _S2320 = cross_0(n_17, _S2319);
    return make_float3 (dot_0(v_13, _S2319), dot_0(v_13, n_17), dot_0(v_13, _S2320));
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_18)
{
    float3  t_8;
    float3  _S2321 = p1_0 - p0_0;
    float3  _S2322 = p2_0 - p0_0;
    float2  _S2323 = uv1_0 - uv0_0;
    float2  _S2324 = uv2_0 - uv0_0;
    float _S2325 = _S2323.x;
    float _S2326 = _S2324.y;
    float _S2327 = _S2323.y;
    float _S2328 = _S2324.x;
    float _S2329 = _S2325 * _S2326 - _S2327 * _S2328;
    float _S2330 = 1.0f / _S2329;
    float3  t_9 = (_S2321 * make_float3 (_S2326) - _S2322 * make_float3 (_S2327)) * make_float3 (_S2330);
    float3  _S2331 = (_S2322 * make_float3 (_S2325) - _S2321 * make_float3 (_S2328)) * make_float3 (_S2330);
    for(;;)
    {
        float3  _S2332 = t_9 - n_18 * make_float3 (dot_0(n_18, t_9));
        bool _S2333 = (dot_0(_S2332, _S2332)) > 0.0f;
        if(_S2333)
        {
            float3  _S2334 = ((((_S2332)) * make_float3(rnorm3df(((_S2332)).x, ((_S2332)).y, ((_S2332)).z))));
            t_8 = _S2334;
            break;
        }
        float3  _S2335 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_18);
        float3  _S2336 = ((((_S2335)) * make_float3(rnorm3df(((_S2335)).x, ((_S2335)).y, ((_S2335)).z))));
        t_8 = _S2336;
        break;
    }
    bool _S2337 = (dot_0(cross_0(n_18, t_8), _S2331)) > 0.0f;
    if(_S2337)
    {
        float3  _S2338 = negate_0(t_8);
        t_8 = _S2338;
    }
    float3  _S2339 = cross_0(n_18, t_8);
    return makeMatrix<float, 3, 3> (t_8, _S2339, n_18);
}

__device__ float3  tangentToWorldNormalMap(float3  v_14, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_14, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_5, float3  uvw_0, float3  position_0)
{
    float3  _S2340 = t1_0 - t0_0;
    float3  _S2341 = t2_2 - t0_0;
    float3  _S2342 = t2_2 - t1_0;
    float _S2343 = (F32_min((length_0(_S2340)), ((F32_min((length_0(_S2341)), (length_0(_S2342)))))));
    float3  _S2344 = make_float3 (distance_3(position_0, t0_0), distance_3(position_0, t1_0), distance_3(position_0, t2_2));
    float3  _S2345 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S2346 = dot_0(geometry_n_5, _S2345);
    float3  _S2347 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S2348 = dot_0(geometry_n_5, _S2347);
    float3  _S2349 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S2350 = acos_0(min_1(abs_0(make_float3 (_S2346, _S2348, dot_0(geometry_n_5, _S2349))), make_float3 (1.0f)));
    float3  _S2351 = clamp_1(tan_0(_S2350), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_0(dot_0(_S2344 * _S2351, uvw_0), 0.0f, _S2343 * 0.125f);
}

__device__ bool passesLight(float transmission_2, float3  translucent_1)
{
    bool _S2352 = transmission_2 > 0.0f;
    bool _S2353;
    if(_S2352)
    {
        _S2353 = true;
    }
    else
    {
        float _S2354 = rgb_to_greyscale(translucent_1);
        _S2353 = _S2354 > 0.0f;
    }
    return _S2353;
}

__device__ Weights normalWeights(float3  in_dir_17, float3  n_19, BSDFMaterial material_34, float eta_i_14, float eta_o_13)
{
    float3  _S2355 = negate_0(in_dir_17);
    float _S2356 = sign_0(dot_0(n_19, _S2355));
    float3  _S2357 = n_19 * make_float3 (_S2356);
    CoatFrame _S2358 = coatFrame(material_34, _S2357);
    float3  _S2359 = make_float3 (0.0f);
    bool _S2360 = (material_34.coat) > 0.0f;
    float3  _S2361 = _slang_select(_S2360, _S2358.normal,_S2359);
    AnisotropicFrame _S2362 = anisotropicFrame(material_34, _S2357);
    SheenProfile _S2363 = sheenProfile(_S2355, _S2357, material_34);
    float3  _S2364 = coatSeries(_S2358, material_34);
    Weights _S2365 = lobeWeights(in_dir_17, _S2355, _S2357, _S2357, _S2361, _S2357, _S2361, _S2362, _S2363, _S2358, _S2364, material_34, eta_i_14, eta_o_13);
    return _S2365;
}

__device__ float stratifiedWavelengthU(uint pixel_2, uint n_20, float u_6)
{
    uint _S2366 = wavelengthStratum(pixel_2, n_20);
    return (float(_S2366) + u_6) / 128.0f;
}

__device__ float3  straightThrough(BSDFMaterial material_35)
{
    return make_float3 (material_35.transmission * (1.0f - material_35.metallic)) * sqrt_0(material_35.albedo);
}

__device__ float hairRow(float3  in_dir_18, float3  t_10, float3  out_dir_5, uint p_14, float w_21, float alpha_9, uint nt_0)
{
    uint _S2367 = p_14 % 4U;
    float _S2368 = w_21 * HAIR_WIDTHS_0[_S2367];
    float _S2369 = (F32_asin((clamp_0(dot_0(out_dir_5, t_10), -1.0f, 1.0f)))) - (F32_asin((clamp_0(dot_0(in_dir_18, t_10), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S2367] * alpha_9;
    return ((F32_asinh((_S2369 / _S2368))) / (F32_asinh((3.14159274101257324f / _S2368))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_19, float3  t_11, float3  out_dir_6, uint np_0)
{
    float3  _S2370 = worldToTangent(out_dir_6, t_11);
    float3  _S2371 = worldToTangent(in_dir_19, t_11);
    return (F32_frac((((F32_atan2((_S2370.z), (_S2370.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S2371.z), (1.17549435082228751e-38f - _S2371.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_20, float3  t_12, uint p_15, float row_0, float column_0, float w_22, float alpha_10, uint nt_1, uint np_1)
{
    float3  _S2372 = worldToTangent(in_dir_20, t_12);
    uint _S2373 = p_15 % 4U;
    float _S2374 = w_22 * HAIR_WIDTHS_0[_S2373];
    float _S2375 = (F32_asin((clamp_0(dot_0(in_dir_20, t_12), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S2373] * alpha_10 + _S2374 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S2374))))));
    float _S2376 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S2372.z), (1.17549435082228751e-38f - _S2372.x)));
    float _S2377 = (F32_cos((_S2375)));
    float3  _S2378 = tangentToWorld(make_float3 (_S2377 * (F32_cos((_S2376))), (F32_sin((_S2375))), _S2377 * (F32_sin((_S2376)))), t_12);
    return _S2378;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_21, BSDFMaterial material_36, float coverage_1)
{
    float3  _S2379 = make_float3 (0.0f);
    bool _S2380 = (material_36.ior) == 1.0f;
    float3  through_4;
    if(_S2380)
    {
        float3  _S2381 = straightThrough(material_36);
        through_4 = _S2381;
    }
    else
    {
        through_4 = _S2379;
    }
    CoatFrame _S2382 = coatFrame(material_36, n_21);
    bool _S2383 = (_S2382.ior) > 0.0f;
    if(_S2383)
    {
        float _S2384 = fresnel((F32_abs((dot_0(_S2382.normal, toward_1)))), 1.0f, _S2382.ior);
        float3  _S2385 = mix_0(make_float3 (1.0f), make_float3 (1.0f - _S2384) * material_36.coat_tint, material_36.coat);
        float3  through_5 = through_4 * _S2385;
        through_4 = through_5;
    }
    return through_4 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ SampleBSDF sampleClosures(float3  in_dir_21, float3  n_22, uint offset_7, uint count_8, float wavelength_18, float eta_i_15, float eta_o_14, uint random_init_1)
{
    ClosurePick_0 _S2386 = closuresPick_0(in_dir_21, n_22, offset_7, count_8, wavelength_18, 0.0f, random_init_1);
    float3  _S2387 = make_float3 (0.0f);
    SampleBSDF _S2388 = SampleBSDF_x24init_0(_S2387, _S2387, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S2388;
    bool _S2389 = !((_S2386.total_4) > 0.0f);
    if(_S2389)
    {
        return sample_1;
    }
    SampleBSDF _S2390 = sampleBSDF(in_dir_21, n_22, _S2386.material_26, eta_i_15, eta_o_14, _S2386.facets_4, random_init_1, make_float2 (0.0f));
    sample_1 = _S2390;
    float3  _S2391 = (&sample_1)->throughput * make_float3 (_S2386.total_4);
    (&sample_1)->throughput = _S2391;
    bool _S2392 = count_8 > 1U;
    bool _S2393;
    if(_S2392)
    {
        _S2393 = ((&sample_1)->pdf) > 0.0f;
    }
    else
    {
        _S2393 = false;
    }
    if(_S2393)
    {
        float density_18;
        float3  _S2394 = closuresBSDF(in_dir_21, (&sample_1)->unit_direction, n_22, offset_7, count_8, wavelength_18, 0.0f, 0U, eta_i_15, eta_o_14, (&sample_1)->refracted, random_init_1, &density_18);
        (&sample_1)->pdf = density_18;
    }
    return sample_1;
}

__device__ void offerShifted(Selection * sel_5, Reservoir r_8, Shift shifted_0, float mis_0)
{
    Reservoir candidate_9 = r_8;
    float3  _S2395 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_9)->f = _S2395;
    float _S2396 = r_8.jac * shifted_0.jac;
    (&candidate_9)->jac = _S2396;
    float2  _S2397 = sel_5->clamps;
    float2  _S2398 = _S2397 * make_float2 (mis_0);
    sel_5->clamps = _S2398;
    offer(sel_5, candidate_9, make_float3 (mis_0) * shifted_0.f * make_float3 (r_8.w));
    sel_5->clamps = _S2397;
    return;
}

__device__ float rayLight(FKLight light_5, float4  a_row_0, float4  b_row_0, FKRay ray_4, float max_len_1)
{
    float3  a_10 = float3 {a_row_0.x, a_row_0.y, a_row_0.z};
    float3  _S2399 = float3 {b_row_0.x, b_row_0.y, b_row_0.z};
    bool _S2400 = !((dot_0(a_10, a_10)) > 0.0f);
    bool _S2401;
    if(_S2400)
    {
        _S2401 = (a_row_0.w) > 0.0f;
    }
    else
    {
        _S2401 = false;
    }
    float3  a_11;
    float3  b_11;
    if(_S2401)
    {
        Matrix<float, 3, 3>  _S2402 = softDisk(light_5.position, light_5.variance, ray_4.origin);
        float3  _S2403 = _S2402.rows[int(1)] - _S2402.rows[int(0)];
        float3  _S2404 = _S2402.rows[int(2)] - _S2402.rows[int(0)];
        a_11 = _S2403;
        b_11 = _S2404;
    }
    else
    {
        a_11 = a_10;
        b_11 = _S2399;
    }
    float _S2405 = dot_0(a_11, a_11);
    bool _S2406 = !(_S2405 > 0.0f);
    if(_S2406)
    {
        FKRay _S2407 = ray_4;
        float _S2408 = raySphere_0(light_5.position, light_5.variance, &_S2407, max_len_1);
        return _S2408;
    }
    float3  _S2409 = cross_0(a_11, b_11);
    float _S2410 = dot_0(ray_4.unit_direction, _S2409);
    bool _S2411 = !(_S2410 > 0.0f);
    if(_S2411)
    {
        return 4.294967296e+09f;
    }
    float _S2412 = dot_0(light_5.position - ray_4.origin, _S2409) / _S2410;
    bool _S2413 = _S2412 > 0.0000152587890625f;
    if(_S2413)
    {
        _S2401 = _S2412 < max_len_1;
    }
    else
    {
        _S2401 = false;
    }
    bool _S2414 = !_S2401;
    if(_S2414)
    {
        return 4.294967296e+09f;
    }
    float3  _S2415 = ray_4.origin + make_float3 (_S2412) * ray_4.unit_direction - light_5.position;
    float _S2416 = dot_0(_S2415, a_11) / _S2405;
    float _S2417 = dot_0(_S2415, b_11) / dot_0(b_11, b_11);
    float2  _S2418 = make_float2 (_S2416, _S2417);
    float _S2419 = (F32_max((_S2416 * _S2416), (_S2417 * _S2417)));
    float _S2420 = dot_1(_S2418, _S2418);
    bool _S2421 = (a_row_0.w) > 0.0f;
    float _S2422 = _slang_select(_S2421, _S2420,_S2419);
    bool _S2423 = _S2422 <= 1.0f;
    float _S2424 = _slang_select(_S2423, _S2412,4.294967296e+09f);
    return _S2424;
}

__device__ float3  skyBSDF(float3  in_dir_22, float3  dir_17, FKSurface surface_12, BSDFMaterial material_37, float2  eta_4, bool is_inside_9, Facets facets_9, float pdf_7)
{
    FKSurface _S2425 = surface_12;
    BSDFMaterial _S2426 = material_37;
    Facets _S2427 = facets_9;
    FixedArray<float3 , 6>  terms_8;
    FixedArray<float, 6>  pdfs_10;
    float3  _S2428 = skyLobes_0(in_dir_22, dir_17, &_S2425, &_S2426, eta_4, is_inside_9, &_S2427, pdf_7, 0U, true, &terms_8, &pdfs_10);
    return _S2428;
}

__device__ Shift walk_regen_hook(Domain dom_5, Reservoir r_9, float scale_6, Selection * sel_6)
{
    Domain _S2429 = dom_5;
    Reservoir _S2430 = r_9;
    Shift _S2431 = walkPaths_0(&_S2429, &_S2430, false, scale_6, sel_6);
    return _S2431;
}

__device__ void restir_initial_regen_hook(uint3  global_invocation_id_1)
{
    restir_initial_regen_0(global_invocation_id_1);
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
        uint _S2432 = size_1 - 1U;
        uint _S2433 = (x_23 + size_1 / 2U) & _S2432;
        bool _S2434 = i_30 < 2U;
        uint _S2435 = _slang_select(_S2434, x_23,_S2433);
        uint l_5 = _S2435;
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
            uint _S2436 = hash(((r_10 ^ (t_13 << 16U)) ^ (k_18 << 28U)) ^ ((i_30 & 1U) << 31U));
            uint _S2437 = l_5 ^ (_S2436 & _S2432);
            uint k_19 = k_18 + 1U;
            l_5 = r_10;
            r_10 = _S2437;
            k_18 = k_19;
        }
        uint _S2438 = l_5 + r_10 * size_1;
        uint _S2439 = size_1 * size_1;
        bool _S2440 = _S2439 >= 65536U;
        if(_S2440)
        {
            uint _S2441 = _S2438 / (_S2439 / 65536U);
            ranks_0[i_30] = _S2441;
        }
        else
        {
            uint _S2442 = 65536U / _S2439;
            uint _S2443 = _S2438 * _S2442;
            ranks_0[i_30] = _S2443;
        }
        uint i_31 = i_30 + 1U;
        i_30 = i_31;
    }
    bool _S2444 = (ranks_0[int(0)]) == 65535U;
    bool _S2445;
    if(_S2444)
    {
        _S2445 = (ranks_0[int(1)]) == 65535U;
    }
    else
    {
        _S2445 = false;
    }
    bool _S2446 = (ranks_0[int(2)]) == 65535U;
    bool _S2447;
    if(_S2446)
    {
        _S2447 = (ranks_0[int(3)]) == 65535U;
    }
    else
    {
        _S2447 = false;
    }
    if(_S2445)
    {
        _S2445 = (ranks_0[int(3)]) != 65535U;
    }
    else
    {
        _S2445 = false;
    }
    if(_S2445)
    {
        _S2445 = true;
    }
    else
    {
        if(_S2447)
        {
            _S2445 = (ranks_0[int(1)]) != 65535U;
        }
        else
        {
            _S2445 = false;
        }
    }
    uint _S2448 = ranks_0[int(0)];
    uint _S2449 = ranks_0[int(1)];
    uint _S2450 = ranks_0[int(3)];
    uint _S2451 = _slang_select(_S2445, _S2450,_S2449);
    return _S2448 | (_S2451 << 16U);
}

__device__ uint3  noiseBlock(uint sweep_0, uint colour_0, uint block_0, uint size_2)
{
    uint _S2452 = hash(sweep_0 * 7919U + 1U);
    uint _S2453 = size_2 / 16U;
    uint _S2454 = block_0 % _S2453;
    uint _S2455 = block_0 / _S2453;
    uint _S2456 = _S2455 % _S2453;
    uint _S2457 = block_0 / (_S2453 * _S2453);
    uint3  _S2458 = make_uint3 (_S2454, _S2456, _S2457);
    uint3  _S2459 = make_uint3 (colour_0 & 1U, (colour_0 >> 1U) & 1U, colour_0 >> 2U);
    return _S2458 * make_uint3 (16U) + _S2459 * make_uint3 (8U) + make_uint3 (_S2452 & 7U, (_S2452 >> 3U) & 7U, (_S2452 >> 6U) & 7U);
}

#undef Matrix
