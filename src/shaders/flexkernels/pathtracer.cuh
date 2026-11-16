#pragma once
#define Matrix SlangMatrix
#include "slang-cuda-prelude.h"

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

static __device__ float3  skyRadiance_0(float3  origin_1, FKSurface * surface_0, bool is_inside_1, float3  dir_1)
{
    bool _S2 = wrongSide_0(is_inside_1, false, dir_1, surface_0->geometry_n);
    bool _S3 = is_inside_1 != _S2;
    float _S4 = surface_0->geometry_offset;
    float3  _S5 = surface_0->smooth_n;
    float3  _S6 = - surface_0->smooth_n;
    float3  _S7 = _slang_select(_S3, _S6,_S5);
    FKRay _S8 = Ray_x24init_0(origin_1 + make_float3 (_S4) * _S7, dir_1);
    float3  _S9 = (fcptEnvMapSample((dir_1), (0U), (3U)));
    float3  _S10 = (fcptShadowTransmittance((_S8), (4.294967296e+09f)));
    return _S9 * _S10;
}

static __device__ uint searchCDF_0(uint2  start_0, uint2  step_0, uint count_0, float u_0)
{
    uint _S11 = count_0 - 1U;
    uint low_0 = 0U;
    uint high_0 = _S11;
    for(;;)
    {
        if(low_0 < high_0)
        {
        }
        else
        {
            break;
        }
        uint _S12 = (low_0 + high_0) / 2U;
        float4  _S13 = (fcptEnvironmentCdf((start_0 + step_0 * make_uint2 (_S12))));
        bool _S14 = (_S13.x) > u_0;
        if(_S14)
        {
            high_0 = _S12;
        }
        else
        {
            uint _S15 = _S12 + 1U;
            low_0 = _S15;
        }
    }
    return low_0;
}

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

static __device__ float length_0(float3  x_1)
{
    return (F32_sqrt((dot_0(x_1, x_1))));
}

__device__ float shadowLength(float3  shadow_0)
{
    return length_0(shadow_0) * 0.99989998340606689f;
}

static __device__ FKHit Hit_x24init_0(float2  uv_0, uint instance_index_0, uint triangle_index_0, uint is_point_light_0, float distance_0)
{
    FKHit _S16;
    (&_S16)->uv = uv_0;
    (&_S16)->instance_index = instance_index_0;
    (&_S16)->triangle_index = triangle_index_0;
    (&_S16)->is_point_light = is_point_light_0;
    (&_S16)->distance = distance_0;
    return _S16;
}

static __device__ float3  lightTransmittance_0(float3  origin_2, float3  smooth_n_0, float geometry_offset_0, float3  light_dir_0, ShadowContext * context_0, uint random_state_0, FKHit * light_0)
{
    float3  _S17 = ((((light_dir_0)) * make_float3(rnorm3df(((light_dir_0)).x, ((light_dir_0)).y, ((light_dir_0)).z))));
    bool _S18 = (dot_0(smooth_n_0, _S17)) < 0.0f;
    if(_S18)
    {
        return make_float3 (0.0f);
    }
    float3  _S19 = make_float3 (geometry_offset_0) * smooth_n_0;
    float3  _S20 = origin_2 + _S19;
    FKRay _S21 = Ray_x24init_0(_S20, _S17);
    bool _S22 = (dot_0(context_0->side, light_dir_0 + _S19)) > 0.0f;
    float _S23 = shadowLength(light_dir_0);
    float3  _S24 = context_0->extinction_behind;
    float3  _S25 = context_0->extinction_front;
    float3  _S26 = _slang_select(_S22, _S25,_S24);
    uint _S27 = context_0->fillings.x;
    uint _S28 = context_0->fillings.y;
    uint _S29 = _slang_select(_S22, _S28,_S27);
    uint _S30 = context_0->depth;
    uint _S31 = context_0->lobe;
    bool _S32 = context_0->surface;
    bool _S33;
    if(_S32)
    {
        _S33 = !context_0->fiber;
    }
    else
    {
        _S33 = false;
    }
    float _S34 = context_0->length;
    float _S35 = context_0->width;
    FKHit _S36;
    if(context_0->fiber)
    {
        _S36 = context_0->own;
    }
    else
    {
        _S36 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    }
    float3  _S37 = (fcptShadowTransmittanceIn((_S21), (_S23), (_S26), (_S29), (random_state_0), (_S30), (_S31), (_S33), (_S34), (_S35), (_S36), (*light_0)));
    return _S37;
}

__device__ float sine(float c_0)
{
    return (F32_sqrt(((F32_max((1.0f - c_0 * c_0), (0.0f))))));
}

__device__ float cosSubClamped(float sin_a_0, float cos_a_0, float sin_b_0, float cos_b_0)
{
    float _S38 = cos_a_0 * cos_b_0 + sin_a_0 * sin_b_0;
    bool _S39 = cos_a_0 > cos_b_0;
    float _S40 = _slang_select(_S39, 1.0f,_S38);
    return _S40;
}

__device__ float importance(LightNode node_0, float3  p_0, float3  normal_0)
{
    float3  _S41 = (node_0.low + node_0.high) * make_float3 (0.5f);
    float3  _S42 = node_0.high - node_0.low;
    float3  _S43 = p_0 - _S41;
    float3  _S44 = ((((_S43)) * make_float3(rnorm3df(((_S43)).x, ((_S43)).y, ((_S43)).z))));
    float _S45 = dot_0(_S43, _S43);
    float _S46 = dot_0(_S42, _S42) / 4.0f;
    float _S47 = (F32_abs((dot_0(node_0.w, _S44))));
    float _S48 = sine(node_0.cos_theta_o);
    float _S49 = (F32_sqrt(((F32_max((1.0f - _S46 / _S45), (0.0f))))));
    bool _S50 = _S45 < _S46;
    float _S51 = _slang_select(_S50, -1.0f,_S49);
    float _S52 = sine(_S51);
    float _S53 = sine(_S47);
    float _S54 = cosSubClamped(_S53, _S47, _S48, node_0.cos_theta_o);
    float _S55 = sine(_S47);
    float _S56 = _S55 * node_0.cos_theta_o - _S47 * _S48;
    bool _S57 = _S47 > (node_0.cos_theta_o);
    float _S58 = _slang_select(_S57, 0.0f,_S56);
    float _S59 = cosSubClamped(_S58, _S54, _S52, _S51);
    bool _S60 = _S59 <= 0.0f;
    if(_S60)
    {
        return 0.0f;
    }
    float _S61 = - dot_0(_S44, normal_0);
    float _S62 = node_0.phi * _S59 / (F32_max((_S45), (length_0(_S42) / 2.0f)));
    float _S63 = sine(_S61);
    float _S64 = cosSubClamped(_S63, _S61, _S52, _S51);
    bool _S65 = (dot_0(normal_0, normal_0)) == 0.0f;
    float _S66 = _slang_select(_S65, 1.0f,_S64);
    return (F32_max((_S62 * _S66), (0.0f)));
}

__device__ __forceinline__ float childShare(LightNode first_0, LightNode second_0, float3  p_1, float3  normal_1, uint child_0)
{
    float _S67 = importance(first_0, p_1, normal_1);
    float _S68 = importance(second_0, p_1, normal_1);
    float2  _S69 = make_float2 (_S67, _S68);
    float _S70 = _slang_vector_get_element(_S69, child_0) / (_S67 + _S68);
    bool _S71 = _slang_vector_get_element(_S69, child_0) > 0.0f;
    float _S72 = _slang_select(_S71, _S70,0.0f);
    return _S72;
}

__device__ float sphereDensity(float3  center_0, float radius_0, float3  p_2)
{
    float3  _S73 = center_0 - p_2;
    float _S74 = radius_0 * radius_0 / dot_0(_S73, _S73);
    bool _S75 = _S74 >= 1.0f;
    if(_S75)
    {
        return 0.07957746833562851f;
    }
    return (1.0f + (F32_sqrt((1.0f - _S74)))) / (6.28318548202514648f * _S74);
}

static __device__ float3  cross_0(float3  left_0, float3  right_0)
{
    float _S76 = left_0.y;
    float _S77 = right_0.z;
    float _S78 = left_0.z;
    float _S79 = right_0.y;
    float _S80 = right_0.x;
    float _S81 = left_0.x;
    return make_float3 (_S76 * _S77 - _S78 * _S79, _S78 * _S80 - _S81 * _S77, _S81 * _S79 - _S76 * _S80);
}

__device__ float solidAngle(float probability_0, float3  normal_2, float3  toward_0)
{
    float _S82 = dot_0(toward_0, toward_0);
    return 2.0f * probability_0 * _S82 * (F32_sqrt((_S82))) / (F32_abs((dot_0(normal_2, toward_0))));
}

static __device__ float lightPdf_0(float3  origin_3, float3  smooth_n_1, float3  start_1, uint j_0, float3  light_point_0)
{
    bool _S83 = j_0 == 4294967295U;
    if(_S83)
    {
        return 0.0f;
    }
    uint4  _S84 = (fcptLightTrail((j_0)));
    uint2  _S85 = uint2 {_S84.x, _S84.y};
    uint n_0 = 0U;
    uint2  trail_0 = _S85;
    float probability_1 = 1.0f;
    for(;;)
    {
        uint4  _S86 = (fcptLightNode((n_0)));
        if((_S86.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S87 = (fcptLightSecond((n_0)));
        uint _S88 = n_0 + 1U;
        LightNode _S89 = (fcptLightBounds((_S88)));
        LightNode _S90 = (fcptLightBounds((_S87)));
        uint _S91 = trail_0.x;
        uint _S92 = _S91 & 1U;
        float _S93 = childShare(_S89, _S90, origin_3, smooth_n_1, _S92);
        float probability_2 = probability_1 * _S93;
        bool _S94 = _S92 == 1U;
        uint _S95 = _slang_select(_S94, _S87,_S88);
        uint _S96 = trail_0.y;
        uint2  _S97 = make_uint2 ((_S91 >> 1U) | (_S96 << 31U), _S96 >> 1U);
        n_0 = _S95;
        trail_0 = _S97;
        probability_1 = probability_2;
    }
    bool _S98 = (fcptSlotLeaf((n_0), (j_0)));
    bool _S99 = !_S98;
    bool _S100;
    if(_S99)
    {
        _S100 = true;
    }
    else
    {
        LightNode _S101 = (fcptLightBounds((n_0)));
        float _S102 = importance(_S101, origin_3, smooth_n_1);
        _S100 = !(_S102 > 0.0f);
    }
    if(_S100)
    {
        _S100 = true;
    }
    else
    {
        bool _S103 = (dot_0(smooth_n_1, smooth_n_1)) > 0.0f;
        if(_S103)
        {
            _S100 = !((dot_0(smooth_n_1, light_point_0 - origin_3)) > 0.0f);
        }
        else
        {
            _S100 = false;
        }
    }
    if(_S100)
    {
        return 0.0f;
    }
    uint4  _S104 = (fcptLightNode((n_0)));
    bool _S105 = (_S104.x) == 2U;
    if(_S105)
    {
        FKLight _S106 = (fcptLight((_S104.y)));
        float _S107 = sphereDensity(_S106.position, _S106.variance, start_1);
        return probability_1 * _S107;
    }
    uint _S108 = _S104.y;
    uint _S109 = (fcptTriangleOffset((_S108)));
    Matrix<float, 3, 3>  _S110 = (fcptWorldTriangle((_S108), (_S109 + _S104.z)));
    float _S111 = solidAngle(probability_1, cross_0(_S110.rows[int(1)] - _S110.rows[int(0)], _S110.rows[int(2)] - _S110.rows[int(0)]), light_point_0 - start_1);
    return _S111;
}

struct SkySample
{
    float3  dir;
    float3  radiance;
    float3  color;
    uint random_state;
};

struct Random
{
    uint state;
    float value;
};

__device__ uint hash(uint x_2)
{
    uint _S112 = x_2 * 747796405U + 2891336453U;
    uint _S113 = ((_S112 >> ((_S112 >> 28U) + 4U)) ^ _S112) * 277803737U;
    return (_S113 >> 22U) ^ _S113;
}

static __device__ Random Random_x24init_0(uint state_0, float value_0)
{
    Random _S114;
    (&_S114)->state = state_0;
    (&_S114)->value = value_0;
    return _S114;
}

__device__ Random pcg(uint state_1)
{
    uint _S115 = hash(state_1);
    float value_1 = float(_S115 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S115, value_1);
}

static __device__ float clamp_0(float x_3, float minBound_0, float maxBound_0)
{
    return (F32_min(((F32_max((x_3), (minBound_0)))), (maxBound_0)));
}

static __device__ uint2  min_0(uint2  x_4, uint2  y_1)
{
    uint2  result_0;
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
        *_slang_vector_get_element_ptr(&result_0, i_0) = (U32_min((_slang_vector_get_element(x_4, i_0)), (_slang_vector_get_element(y_1, i_0))));
        i_0 = i_0 + int(1);
    }
    return result_0;
}

static __device__ float dot_1(float2  x_5, float2  y_2)
{
    return x_5.x * y_2.x + x_5.y * y_2.y;
}

static __device__ float length_1(float2  x_6)
{
    return (F32_sqrt((dot_1(x_6, x_6))));
}

static __device__ float environmentPdf_0(float3  dir_2)
{
    uint2  _S116 = (fcptEnvironmentCdfSize());
    uint2  _S117 = _S116 - make_uint2 (1U, 0U);
    float2  _S118 = make_float2 ((F32_atan2((- dir_2.z), (- dir_2.x))) / 6.28318548202514648f + 0.5f, (F32_acos((clamp_0(dir_2.y, -1.0f, 1.0f)))) / 3.14159274101257324f);
    float2  _S119 = make_float2 ((float)_S117.x, (float)_S117.y);
    float2  _S120 = _S118 * _S119;
    uint2  _S121 = make_uint2 ((uint)_S120.x, (uint)_S120.y);
    uint2  _S122 = min_0(_S121, _S117 - make_uint2 (1U));
    float4  _S123 = (fcptEnvironmentCdf((_S122)));
    float _S124 = _S123.y;
    uint _S125 = _S117.x;
    float4  _S126 = (fcptEnvironmentCdf((make_uint2 (_S125, _S122.y))));
    float _S127 = _S124 * _S126.y;
    return _S127 * float(_S125 * _S117.y) / (19.73921012878417969f * length_1(float2 {dir_2.x, dir_2.z}));
}

static __device__ float3  negate_0(float3  x_7)
{
    return - x_7;
}

static __device__ float sign_0(float e_0)
{
    bool _S128 = e_0 < 0.0f;
    float _S129 = _slang_select(_S128, -1.0f,0.0f);
    bool _S130 = e_0 > 0.0f;
    float _S131 = _slang_select(_S130, 1.0f,_S129);
    return _S131;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S132;
    (&_S132)->tangent = tangent_0;
    (&_S132)->alphas = alphas_0;
    return _S132;
}

__device__ float3  tangentToWorld(float3  v_0, float3  n_1)
{
    float3  a_0 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S133 = (F32_abs((dot_0(n_1, a_0)))) > 0.9999847412109375f;
    float3  a_1;
    if(_S133)
    {
        float3  _S134 = make_float3 (1.0f, 0.0f, 0.0f);
        a_1 = _S134;
    }
    else
    {
        a_1 = a_0;
    }
    float3  _S135 = cross_0(n_1, a_1);
    float3  _S136 = ((((_S135)) * make_float3(rnorm3df(((_S135)).x, ((_S135)).y, ((_S135)).z))));
    float3  _S137 = cross_0(n_1, _S136);
    return make_float3 (v_0.x) * _S136 + make_float3 (v_0.y) * n_1 + make_float3 (v_0.z) * _S137;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_0, float3  n_i_0)
{
    float _S138 = material_0.roughness;
    float _S139 = _S138 * _S138;
    bool _S140 = (material_0.anisotropy) == 0.0f;
    bool _S141;
    if(_S140)
    {
        _S141 = true;
    }
    else
    {
        _S141 = !(_S139 > 0.0f);
    }
    if(_S141)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    float3  _S142 = material_0.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_0.tangent));
    float3  _S143 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
    bool _S144 = (dot_0(_S142, _S142)) > 0.0f;
    float3  _S145 = _slang_select(_S144, _S142,_S143);
    float3  _S146 = ((((_S145)) * make_float3(rnorm3df(((_S145)).x, ((_S145)).y, ((_S145)).z))));
    float _S147 = 6.28318548202514648f * material_0.anisotropic_rotation;
    float _S148 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_0.anisotropy))))));
    float _S149 = 1.0f / _S148;
    bool _S150 = (material_0.anisotropy) < 0.0f;
    float _S151 = _slang_select(_S150, _S149,_S148);
    return AnisotropicFrame_x24init_0(_S146 * make_float3 ((F32_cos((_S147)))) + cross_0(n_i_0, _S146) * make_float3 ((F32_sin((_S147)))), make_float2 (_S139 / _S151, _S139 * _S151));
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S152;
    (&_S152)->on = on_0;
    (&_S152)->albedo = albedo_0;
    return _S152;
}

__device__ float rgb_to_greyscale(float3  rgb_0)
{
    return dot_0(rgb_0, make_float3 (0.29899999499320984f, 0.58700001239776611f, 0.11400000005960464f));
}

__device__ static const FixedArray<float, 576>  SHEEN_ALBEDO_0 = { {
    0.62089997529983521f, 0.49450001120567322f, 0.38080000877380371f, 0.28439998626708984f, 0.20010000467300415f, 0.1257999986410141f, 0.05990000069141388f, 0.00109999999403954f, -0.05160000175237656f, -0.09889999777078629f, -0.14159999787807465f, -0.18009999394416809f, -0.2151000052690506f, -0.24690000712871552f, -0.27590000629425049f, -0.30230000615119934f, -0.32649999856948853f, -0.34860000014305115f, -0.36890000104904175f, -0.38760000467300415f, -0.40479999780654907f, -0.42070001363754272f, -0.43439999222755432f, -0.44929999113082886f, 0.59240001440048218f, 0.47049999237060547f, 0.35899999737739563f, 0.26440000534057617f, 0.18150000274181366f, 0.10830000042915344f, 0.04329999908804893f, -0.01470000017434359f, -0.066600002348423f, -0.11339999735355377f, -0.15549999475479126f, -0.19370000064373016f, -0.22820000350475311f, -0.25970000028610229f, -0.28830000758171082f, -0.31450000405311584f, -0.33840000629425049f, -0.36039999127388f, -0.38049998879432678f, -0.39899998903274536f, -0.41609999537467957f, -0.43180000782012939f, -0.44539999961853027f, -0.46070000529289246f, 0.5228000283241272f, 0.40599998831748962f, 0.30259999632835388f, 0.21250000596046448f, 0.13330000638961792f, 0.06319999694824219f, 0.00069999997504056f, -0.05510000139474869f, -0.10520000010728836f, -0.15039999783039093f, -0.19120000302791595f, -0.2281000018119812f, -0.26170000433921814f, -0.2921999990940094f, -0.31999999284744263f, -0.34549999237060547f, -0.36869999766349792f, -0.39010000228881836f, -0.40970000624656677f, -0.42770001292228699f, -0.44440001249313354f, -0.45969998836517334f, -0.47389999032020569f, -0.48800000548362732f, 0.43569999933242798f, 0.32769998908042908f, 0.23160000145435333f, 0.14730000495910645f, 0.07280000299215317f, 0.00659999996423721f, -0.05260000005364418f, -0.10559999942779541f, -0.1534000039100647f, -0.19650000333786011f, -0.23549999296665192f, -0.27090001106262207f, -0.30309998989105225f, -0.33239999413490295f, -0.35920000076293945f, -0.38359999656677246f, -0.40599998831748962f, -0.42660000920295715f, -0.44549998641014099f, -0.46290001273155212f, -0.47900000214576721f, -0.49380001425743103f, -0.50749999284744263f, -0.52090001106262207f, 0.33129999041557312f, 0.23459999263286591f, 0.14740000665187836f, 0.07010000199079514f, 0.00139999995008111f, -0.0601000003516674f, -0.11519999802112579f, -0.16490000486373901f, -0.20970000326633453f, -0.25029999017715454f, -0.28720000386238098f, -0.3206000030040741f, -0.35109999775886536f, -0.37900000810623169f, -0.40439999103546143f, -0.42770001292228699f, -0.44900000095367432f, -0.46869999170303345f, -0.48669999837875366f, -0.5033000111579895f, -0.5187000036239624f, -0.53289997577667236f, -0.54600000381469727f, -0.55860000848770142f, 0.21109999716281891f, 0.12790000438690186f, 0.0511000007390976f, -0.01769999973475933f, -0.07970000058412552f, -0.13549999892711639f, -0.18600000441074371f, -0.23160000145435333f, -0.27300000190734863f, -0.31069999933242798f, -0.34490001201629639f, -0.37619999051094055f, -0.40470001101493835f, -0.43070000410079956f, -0.4546000063419342f, -0.476500004529953f, -0.49660000205039978f, -0.51510000228881836f, -0.53210002183914185f, -0.54780000448226929f, -0.56230002641677856f, -0.57580000162124634f, -0.58819997310638428f, -0.60009998083114624f, 0.0754999965429306f, 0.00800000037997961f, -0.05649999901652336f, -0.11569999903440475f, -0.16979999840259552f, -0.21920000016689301f, -0.26420000195503235f, -0.3052000105381012f, -0.34270000457763672f, -0.37689998745918274f, -0.40819999575614929f, -0.43680000305175781f, -0.46299999952316284f, -0.48710000514984131f, -0.50910001993179321f, -0.52939999103546143f, -0.54809999465942383f, -0.56529998779296875f, -0.5810999870300293f, -0.59570002555847168f, -0.60930001735687256f, -0.6218000054359436f, -0.63340002298355103f, -0.6445000171661377f, -0.07569999992847443f, -0.12489999830722809f, -0.17569999396800995f, -0.22380000352859497f, -0.26890000700950623f, -0.3107999861240387f, -0.34959998726844788f, -0.38539999723434448f, -0.41839998960494995f, -0.44870001077651978f, -0.47659999132156372f, -0.50230002403259277f, -0.52590000629425049f, -0.54759997129440308f, -0.56760001182556152f, -0.58600002527236938f, -0.6029999852180481f, -0.61870002746582031f, -0.63330000638961792f, -0.64670002460479736f, -0.6590999960899353f, -0.67059999704360962f, -0.68129998445510864f, -0.69160002470016479f, -0.24320000410079956f, -0.27120000123977661f, -0.30640000104904175f, -0.34209999442100525f, -0.37700000405311584f, -0.41060000658035278f, -0.44229999184608459f, -0.47220000624656677f, -0.50010001659393311f, -0.52600002288818359f, -0.55010002851486206f, -0.57239997386932373f, -0.59310001134872437f, -0.61220002174377441f, -0.62989997863769531f, -0.64620000123977661f, -0.66140002012252808f, -0.6754000186920166f, -0.68839997053146362f, -0.70039999485015869f, -0.71160000562667847f, -0.72200000286102295f, -0.73159998655319214f, -0.74089998006820679f, -0.42809998989105225f, -0.43149998784065247f, -0.44920000433921814f, -0.47099998593330383f, -0.49459999799728394f, -0.51880002021789551f, -0.54269999265670776f, -0.5658000111579895f, -0.58799999952316284f, -0.60900002717971802f, -0.62870001792907715f, -0.64730000495910645f, -0.6646999716758728f, -0.68080002069473267f, -0.69590002298355103f, -0.70999997854232788f, -0.72299998998641968f, -0.73509997129440308f, -0.74639999866485596f, -0.75690001249313354f, -0.76670002937316895f, -0.77579998970031738f, -0.78430002927780151f, -0.79250001907348633f, -0.63230001926422119f, -0.60759997367858887f, -0.60519999265670776f, -0.61119997501373291f, -0.62209999561309814f, -0.63580000400543213f, -0.65090000629425049f, -0.66659998893737793f, -0.68239998817443848f, -0.69789999723434448f, -0.71289998292922974f, -0.7271999716758728f, -0.74089998006820679f, -0.75379997491836548f, -0.76590001583099365f, -0.77740001678466797f, -0.78810000419616699f, -0.79809999465942383f, -0.80750000476837158f, -0.81629997491836548f, -0.82450002431869507f, -0.83209997415542603f, -0.83929997682571411f, -0.84630000591278076f, -0.85790002346038818f, -0.80119997262954712f, -0.77600002288818359f, -0.76410001516342163f, -0.76059997081756592f, -0.76239997148513794f, -0.76770001649856567f, -0.7750999927520752f, -0.78380000591278076f, -0.79309999942779541f, -0.80279999971389771f, -0.8125f, -0.82200002670288086f, -0.8312000036239624f, -0.8400999903678894f, -0.84859997034072876f, -0.85670000314712524f, -0.86440002918243408f, -0.8716999888420105f, -0.87849998474121094f, -0.88499999046325684f, -0.89099997282028198f, -0.89670002460479736f, -0.90240001678466797f, -1.10769999027252197f, -1.01429998874664307f, -0.96329998970031738f, -0.93110001087188721f, -0.91140002012252808f, -0.89990001916885376f, -0.89410001039505005f, -0.89219999313354492f, -0.89289999008178711f, -0.89539998769760132f, -0.89910000562667847f, -0.9035000205039978f, -0.90850001573562622f, -0.91360002756118774f, -0.9189000129699707f, -0.92419999837875366f, -0.92940002679824829f, -0.93440002202987671f, -0.93930000066757202f, -0.9440000057220459f, -0.94849997758865356f, -0.95270001888275146f, -0.95679998397827148f, -0.96100002527236938f, -1.38499999046325684f, -1.24950003623962402f, -1.16919994354248047f, -1.11409997940063477f, -1.07599997520446777f, -1.0494999885559082f, -1.03129994869232178f, -1.01880002021789551f, -1.01059997081756592f, -1.00539994239807129f, -1.00240004062652588f, -1.00109994411468506f, -1.0009000301361084f, -1.00150001049041748f, -1.00279998779296875f, -1.00440001487731934f, -1.00639998912811279f, -1.00849997997283936f, -1.01069998741149902f, -1.0130000114440918f, -1.01530003547668457f, -1.01750004291534424f, -1.01979994773864746f, -1.02230000495910645f, -1.69420003890991211f, -1.51020002365112305f, -1.39649999141693115f, -1.31540000438690186f, -1.2565000057220459f, -1.21309995651245117f, -1.18079996109008789f, -1.15649998188018799f, -1.13820004463195801f, -1.12440001964569092f, -1.11389994621276855f, -1.10599994659423828f, -1.10010004043579102f, -1.09560000896453857f, -1.09230005741119385f, -1.09000003337860107f, -1.08829998970031738f, -1.08710002899169922f, -1.08640003204345703f, -1.08599996566772461f, -1.08580005168914795f, -1.08580005168914795f, -1.08599996566772461f, -1.0866999626159668f, -2.04089999198913574f, -1.80079996585845947f, -1.64869999885559082f, -1.53789997100830078f, -1.45539999008178711f, -1.392799973487854f, -1.34459996223449707f, -1.30700004100799561f, -1.27730000019073486f, -1.25380003452301025f, -1.23489999771118164f, -1.21959996223449707f, -1.20720005035400391f, -1.19700002670288086f, -1.18859994411468506f, -1.18169999122619629f, -1.17589998245239258f, -1.17100000381469727f, -1.16690003871917725f, -1.16349995136260986f, -1.16059994697570801f, -1.15810000896453857f, -1.15600001811981201f, -1.15470004081726074f, -2.43269991874694824f, -2.12700009346008301f, -1.93060004711151123f, -1.78569996356964111f, -1.67610001564025879f, -1.59159994125366211f, -1.52530002593994141f, -1.47249996662139893f, -1.4299999475479126f, -1.39540004730224609f, -1.36689996719360352f, -1.3432999849319458f, -1.32350003719329834f, -1.30680000782012939f, -1.29270005226135254f, -1.28059995174407959f, -1.27009999752044678f, -1.26110005378723145f, -1.25329995155334473f, -1.24639999866485596f, -1.24039995670318604f, -1.23500001430511475f, -1.23029994964599609f, -1.22669994831085205f, -2.87989997863769531f, -2.49659991264343262f, -2.24860000610351562f, -2.06410002708435059f, -1.92330002784729004f, -1.8135000467300415f, -1.72640001773834229f, -1.65620005130767822f, -1.59899997711181641f, -1.55169999599456787f, -1.51230001449584961f, -1.47909998893737793f, -1.45099997520446777f, -1.42690002918243408f, -1.40610003471374512f, -1.3881000280380249f, -1.37240004539489746f, -1.35860002040863037f, -1.34640002250671387f, -1.33570003509521484f, -1.32609999179840088f, -1.31749999523162842f, -1.30980002880096436f, -1.30359995365142822f, -3.39750003814697266f, -2.92090010643005371f, -2.6119999885559082f, -2.38100004196166992f, -2.20359992980957031f, -2.0643000602722168f, -1.95290005207061768f, -1.86249995231628418f, -1.7882000207901001f, -1.72619998455047607f, -1.67410004138946533f, -1.62989997863769531f, -1.59200000762939453f, -1.55929994583129883f, -1.53090000152587891f, -1.50610005855560303f, -1.48430001735687256f, -1.46500003337860107f, -1.44790005683898926f, -1.43260002136230469f, -1.4189000129699707f, -1.40649998188018799f, -1.39540004730224609f, -1.38629996776580811f, -4.00810003280639648f, -3.41639995574951172f, -3.03419995307922363f, -2.74749994277954102f, -2.52649998664855957f, -2.35209989547729492f, -2.21210002899169922f, -2.09780001640319824f, -2.00309991836547852f, -1.92390000820159912f, -1.85679996013641357f, -1.7994999885559082f, -1.75020003318786621f, -1.70739996433258057f, -1.66999995708465576f, -1.6371999979019165f, -1.60819995403289795f, -1.58239996433258057f, -1.55949997901916504f, -1.53890001773834229f, -1.52040004730224609f, -1.50370001792907715f, -1.48860001564025879f, -1.47609996795654297f, -4.7491002082824707f, -4.00920009613037109f, -3.53640007972717285f, -3.18140006065368652f, -2.90700006484985352f, -2.69000005722045898f, -2.5150001049041748f, -2.37150001525878906f, -2.25230002403259277f, -2.15199995040893555f, -2.06680011749267578f, -1.99370002746582031f, -1.93060004711151123f, -1.87559998035430908f, -1.82739996910095215f, -1.78489995002746582f, -1.74730002880096436f, -1.71379995346069336f, -1.68389999866485596f, -1.65699994564056396f, -1.63279998302459717f, -1.6109999418258667f, -1.59109997749328613f, -1.5746999979019165f, -5.68760013580322266f, -4.74030017852783203f, -4.15259981155395508f, -3.71110010147094727f, -3.36949992179870605f, -3.09859991073608398f, -2.87960004806518555f, -2.69939994812011719f, -2.54920005798339844f, -2.42239999771118164f, -2.31439995765686035f, -2.22140002250671387f, -2.1408998966217041f, -2.07069993019104004f, -2.00900006294250488f, -1.95459997653961182f, -1.90629994869232178f, -1.86329996585845947f, -1.82480001449584961f, -1.79030001163482666f, -1.75919997692108154f, -1.73099994659423828f, -1.70550000667572021f, -1.68429994583129883f, -6.68940019607543945f, -5.34350013732910156f, -4.86259984970092773f, -4.34409999847412109f, -3.93390011787414551f, -3.60269999504089355f, -3.33100008964538574f, -3.10509991645812988f, -2.91510009765625f, -2.75390005111694336f, -2.61590003967285156f, -2.49690008163452148f, -2.3935999870300293f, -2.30340003967285156f, -2.22420001029968262f, -2.15440011024475098f, -2.09240007400512695f, -2.03730010986328125f, -1.98800003528594971f, -1.94369995594024658f, -1.90390002727508545f, -1.86790001392364502f, -1.83480000495910645f, -1.8078000545501709f, -9.69550037384033203f, -7.62489986419677734f, -6.61070013046264648f, -5.72329998016357422f, -5.04829978942871094f, -4.52129983901977539f, -4.10120010375976562f, -3.76049995422363281f, -3.48009991645812988f, -3.24640011787414551f, -3.04959988594055176f, -2.88229990005493164f, -2.738800048828125f, -2.61479997634887695f, -2.50699996948242188f, -2.41269993782043457f, -2.32960009574890137f, -2.25620007514953613f, -2.19090008735656738f, -2.13269996643066406f, -2.08049988746643066f, -2.03349995613098145f, -1.99049997329711914f, -1.95369994640350342f
} };
__device__ __forceinline__ SheenProfile sheenProfile(float3  v_1, float3  n_i_1, BSDFMaterial material_1)
{
    SheenProfile _S153 = SheenProfile_x24init_0(false, 0.0f);
    float _S154 = rgb_to_greyscale(material_1.sheen);
    bool _S155 = _S154 > 0.0f;
    SheenProfile profile_0;
    if(_S155)
    {
        float _S156 = clamp_0((F32_sqrt(((F32_max((dot_0(n_i_1, v_1)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S157 = (U32_min((uint(_S156)), (22U)));
        float _S158 = (F32_sqrt((0.05000000074505806f)));
        float _S159 = (clamp_0((F32_sqrt(((F32_max((material_1.sheen_roughness), (0.0f)))))), _S158, 1.0f) - _S158) / (1.0f - _S158) * 23.0f;
        uint _S160 = (U32_min((uint(_S159)), (22U)));
        uint _S161 = _S157 * 24U + _S160;
        float _S162 = _S156 - float(_S157);
        float _S163 = _S159 - float(_S160);
        uint _S164 = _S161 + 24U;
        float _S165 = SHEEN_ALBEDO_0[_S161] + (SHEEN_ALBEDO_0[_S164] - SHEEN_ALBEDO_0[_S161]) * _S162;
        uint _S166 = _S161 + 1U;
        float _S167 = SHEEN_ALBEDO_0[_S166] + (SHEEN_ALBEDO_0[_S164 + 1U] - SHEEN_ALBEDO_0[_S166]) * _S162;
        SheenProfile _S168 = SheenProfile_x24init_0(true, (F32_exp((_S165 + (_S167 - _S165) * _S163))));
        profile_0 = _S168;
    }
    else
    {
        profile_0 = _S153;
    }
    return profile_0;
}

struct BSDFLobes
{
    float v_dot_h;
    float n_dot_h;
    float3  refracted;
    float3  F;
    float F_greyscale;
    float reflect_weight;
    float3  diffuse_weight;
    float3  refract_weight;
    float p_diffuse;
    float p_reflect;
    float p_refract;
    float translucent_share;
    float3  sheen;
    float p_sheen_velvet;
    float3  view;
    float3  tangent;
    float2  alphas;
    float visible;
};

static __device__ BSDFLobes BSDFLobes_x24init_0(float v_dot_h_0, float n_dot_h_0, float3  refracted_1, float3  F_0, float F_greyscale_0, float reflect_weight_0, float3  diffuse_weight_0, float3  refract_weight_0, float p_diffuse_0, float p_reflect_0, float p_refract_0, float translucent_share_0, float3  sheen_0, float p_sheen_velvet_0, float3  view_0, float3  tangent_1, float2  alphas_1, float visible_0)
{
    BSDFLobes _S169;
    (&_S169)->v_dot_h = v_dot_h_0;
    (&_S169)->n_dot_h = n_dot_h_0;
    (&_S169)->refracted = refracted_1;
    (&_S169)->F = F_0;
    (&_S169)->F_greyscale = F_greyscale_0;
    (&_S169)->reflect_weight = reflect_weight_0;
    (&_S169)->diffuse_weight = diffuse_weight_0;
    (&_S169)->refract_weight = refract_weight_0;
    (&_S169)->p_diffuse = p_diffuse_0;
    (&_S169)->p_reflect = p_reflect_0;
    (&_S169)->p_refract = p_refract_0;
    (&_S169)->translucent_share = translucent_share_0;
    (&_S169)->sheen = sheen_0;
    (&_S169)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S169)->view = view_0;
    (&_S169)->tangent = tangent_1;
    (&_S169)->alphas = alphas_1;
    (&_S169)->visible = visible_0;
    return _S169;
}

__device__ float3  anisotropicLocal(float3  w_0, float3  t_0, float3  n_2)
{
    return make_float3 (dot_0(w_0, t_0), dot_0(w_0, cross_0(n_2, t_0)), dot_0(w_0, n_2));
}

static __device__ float unshared_0(float x_8)
{
    return x_8;
}

__device__ float3  sampleGGXVNDF(float3  Ve_0, float alpha_0, float U1_0, float U2_0)
{
    float3  _S170 = make_float3 (alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z);
    float3  _S171 = ((((_S170)) * make_float3(rnorm3df(((_S170)).x, ((_S170)).y, ((_S170)).z))));
    float _S172 = _S171.x;
    float _S173 = _S171.y;
    float _S174 = _S172 * _S172 + _S173 * _S173;
    float3  _S175 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S176 = make_float3 (- _S173, _S172, 0.0f);
    float _S177 = (rsqrtf((_S174)));
    float3  _S178 = _S176 * make_float3 (_S177);
    bool _S179 = _S174 > 0.0f;
    float3  _S180 = _slang_select(_S179, _S178,_S175);
    float3  _S181 = cross_0(_S171, _S180);
    float _S182 = (F32_sqrt((U1_0)));
    float _S183 = 6.28318548202514648f * U2_0;
    float _S184 = _S182 * (F32_cos((_S183)));
    float t2_0 = _S182 * (F32_sin((_S183)));
    float _S185 = 0.5f * (1.0f + _S171.z);
    float t2_1 = (1.0f - _S185) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S184 * _S184)))))) + _S185 * t2_0;
    float3  _S186 = make_float3 (_S184) * _S180 + make_float3 (t2_1) * _S181;
    float _S187 = unshared_0(_S184);
    float _S188 = unshared_0(_S184);
    float3  _S189 = _S186 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S187 * _S188 - t2_1 * t2_1))))))) * _S171;
    float3  _S190 = make_float3 (alpha_0 * _S189.x, alpha_0 * _S189.y, (F32_max((0.0f), (_S189.z))));
    float3  _S191 = ((((_S190)) * make_float3(rnorm3df(((_S190)).x, ((_S190)).y, ((_S190)).z))));
    return _S191;
}

__device__ float3  worldToTangent(float3  v_2, float3  n_3)
{
    float3  a_2 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S192 = (F32_abs((dot_0(n_3, a_2)))) > 0.9999847412109375f;
    float3  a_3;
    if(_S192)
    {
        float3  _S193 = make_float3 (1.0f, 0.0f, 0.0f);
        a_3 = _S193;
    }
    else
    {
        a_3 = a_2;
    }
    float3  _S194 = cross_0(n_3, a_3);
    float3  _S195 = ((((_S194)) * make_float3(rnorm3df(((_S194)).x, ((_S194)).y, ((_S194)).z))));
    float3  _S196 = cross_0(n_3, _S195);
    return make_float3 (dot_0(v_2, _S195), dot_0(v_2, n_3), dot_0(v_2, _S196));
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_3, float3  n_i_2, float alpha_1, AnisotropicFrame frame_0, uint * random_state_1)
{
    Random _S197 = pcg(*random_state_1);
    Random _S198 = pcg(_S197.state);
    *random_state_1 = _S198.state;
    float _S199 = frame_0.alphas.x;
    bool _S200 = _S199 > 0.0f;
    if(_S200)
    {
        float3  _S201 = anisotropicLocal(v_3, frame_0.tangent, n_i_2);
        float _S202 = frame_0.alphas.y;
        float3  _S203 = make_float3 (_S199 * _S201.x, _S202 * _S201.y, _S201.z);
        float3  _S204 = ((((_S203)) * make_float3(rnorm3df(((_S203)).x, ((_S203)).y, ((_S203)).z))));
        float3  _S205 = sampleGGXVNDF(_S204, 1.0f, _S197.value, _S198.value);
        float3  _S206 = make_float3 (_S199 * _S205.x, _S202 * _S205.y, _S205.z);
        float3  _S207 = ((((_S206)) * make_float3(rnorm3df(((_S206)).x, ((_S206)).y, ((_S206)).z))));
        return make_float3 (_S207.x) * frame_0.tangent + make_float3 (_S207.y) * cross_0(n_i_2, frame_0.tangent) + make_float3 (_S207.z) * n_i_2;
    }
    float3  _S208 = worldToTangent(v_3, n_i_2);
    float3  _S209 = sampleGGXVNDF(float3 {_S208.x, _S208.z, _S208.y}, alpha_1, _S197.value, _S198.value);
    float3  _S210 = float3 {_S209.x, _S209.z, _S209.y};
    float3  _S211 = tangentToWorld(_S210, n_i_2);
    return _S211;
}

__device__ float3  sampledHalf(float3  in_dir_0, float3  n_4, BSDFMaterial material_2, uint random_state_2, AnisotropicFrame frame_1)
{
    uint state_2 = random_state_2;
    float3  _S212 = negate_0(in_dir_0);
    float _S213 = sign_0(dot_0(n_4, _S212));
    float _S214 = material_2.roughness;
    float3  _S215 = sampleHalfVector(_S212, n_4 * make_float3 (_S213), _S214 * _S214, frame_1, &state_2);
    return _S215;
}

__device__ float3  refractedHalf(float3  in_dir_1, float3  out_dir_0, float3  n_5, float eta_i_0, float eta_o_0)
{
    float3  _S216 = negate_0(in_dir_1);
    float3  _S217 = negate_0(make_float3 (eta_i_0) * _S216 + make_float3 (eta_o_0) * out_dir_0);
    float3  _S218 = ((((_S217)) * make_float3(rnorm3df(((_S217)).x, ((_S217)).y, ((_S217)).z))));
    float _S219 = sign_0(dot_0(n_5, _S216));
    float _S220 = sign_0(dot_0(_S217, n_5 * make_float3 (_S219)));
    return _S218 * make_float3 (_S220);
}

__device__ float3  reflectedHalf(float3  in_dir_2, float3  out_dir_1)
{
    float3  _S221 = negate_0(in_dir_2);
    float3  _S222 = _S221 + out_dir_1;
    float3  _S223 = ((((_S222)) * make_float3(rnorm3df(((_S222)).x, ((_S222)).y, ((_S222)).z))));
    return _S223;
}

static __device__ float3  refract_0(float3  i_1, float3  n_6, float eta_0)
{
    float _S224 = dot_0(n_6, i_1);
    float _S225 = 1.0f - eta_0 * eta_0 * (1.0f - _S224 * _S224);
    if(_S225 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_1 - make_float3 (eta_0 * _S224 + (F32_sqrt((_S225)))) * n_6;
}

__device__ float fresnel(float cos_theta_0, float eta_i_1, float eta_o_1)
{
    float _S226 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S227 = eta_i_1 / eta_o_1 * _S226;
    bool _S228 = _S227 < 1.0f;
    float kr_0;
    if(_S228)
    {
        float _S229 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S227 * _S227))))));
        bool _S230 = eta_i_1 == eta_o_1;
        float _S231 = _slang_select(_S230, cos_theta_0,_S229);
        float _S232 = eta_o_1 * cos_theta_0;
        float _S233 = eta_i_1 * _S231;
        float _S234 = (_S232 - _S233) / (_S232 + _S233);
        float _S235 = eta_i_1 * cos_theta_0;
        float _S236 = eta_o_1 * _S231;
        float _S237 = (_S235 - _S236) / (_S235 + _S236);
        float _S238 = (_S234 * _S234 + _S237 * _S237) / 2.0f;
        kr_0 = _S238;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

static __device__ float3  mix_0(float3  e1_0, float3  e2_0, float e3_0)
{
    return e1_0 * make_float3 (1.0f - e3_0) + e2_0 * make_float3 (e3_0);
}

static __device__ float3  reflect_0(float3  i_2, float3  n_7)
{
    return i_2 - make_float3 (2.0f * dot_0(n_7, i_2)) * n_7;
}

__device__ float smithG1(float alpha_2, float n_dot_x_0)
{
    float _S239 = alpha_2 * alpha_2;
    float _S240 = 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S239 + (1.0f - _S239) * n_dot_x_0 * n_dot_x_0))));
    bool _S241 = alpha_2 > 0.0f;
    float _S242 = _slang_select(_S241, _S240,1.0f);
    return _S242;
}

__device__ float anisotropicG1(float3  w_1, float2  alphas_2)
{
    float _S243 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S243 / (_S243 + length_0(make_float3 (alphas_2.x * w_1.x, alphas_2.y * w_1.y, _S243)));
}

__device__ float anisotropicD(float3  h_0, float2  alphas_3)
{
    float _S244 = alphas_3.x;
    float _S245 = h_0.x / _S244;
    float _S246 = alphas_3.y;
    float _S247 = h_0.y / _S246;
    float _S248 = h_0.z;
    float _S249 = _S245 * _S245 + _S247 * _S247 + _S248 * _S248;
    return 1.0f / (F32_max((3.14159274101257324f * _S244 * _S246 * _S249 * _S249), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ BSDFLobes bsdfLobes(float3  in_dir_3, float3  v_4, float3  n_i_3, float3  ggx_n_0, BSDFMaterial material_3, float eta_i_2, float eta_o_2, AnisotropicFrame frame_2, SheenProfile sheen_profile_0)
{
    float _S250 = dot_0(ggx_n_0, v_4);
    float _S251 = dot_0(n_i_3, ggx_n_0);
    float _S252 = eta_i_2 / eta_o_2;
    float3  _S253 = refract_0(in_dir_3, ggx_n_0, _S252);
    float3  _S254 = ((((_S253)) * make_float3(rnorm3df(((_S253)).x, ((_S253)).y, ((_S253)).z))));
    float _S255 = (F32_min(((F32_sqrt((material_3.specular_level))) * (F32_abs((eta_i_2 - eta_o_2))) / (eta_i_2 + eta_o_2)), (0.9999847412109375f)));
    float _S256 = _S255 * _S255;
    float _S257 = (1.0f + _S255) / (1.0f - _S255);
    float _S258 = (F32_abs((_S250)));
    bool _S259 = eta_i_2 > eta_o_2;
    float _S260 = _slang_select(_S259, _S257,1.0f);
    float _S261 = _slang_select(_S259, 1.0f,_S257);
    float _S262 = fresnel(_S258, _S260, _S261);
    bool _S263 = (eta_i_2 * eta_i_2 * (1.0f - _S250 * _S250)) >= (eta_o_2 * eta_o_2);
    float3  _S264 = material_3.specular_tint * make_float3 (_S256);
    float3  _S265 = _S264 + (make_float3 (1.0f) - _S264) * make_float3 (_S262 - _S256) / make_float3 (1.0f - _S256);
    float3  _S266 = make_float3 (1.0f);
    float3  _S267 = _slang_select(_S263, _S266,_S265);
    float3  _S268 = make_float3 (0.0f);
    float3  scale_0;
    float3  sheen_1;
    float3  view_1;
    float sheen_component_0;
    if(sheen_profile_0.on)
    {
        float _S269 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S270 = make_float3 (1.0f) - material_3.sheen * make_float3 (_S269);
        float _S271 = rgb_to_greyscale(material_3.sheen);
        float _S272 = _S271 * _S269;
        float3  _S273 = material_3.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        scale_0 = _S270;
        sheen_component_0 = _S272;
        sheen_1 = _S273;
        view_1 = v_4;
    }
    else
    {
        scale_0 = _S266;
        sheen_component_0 = 0.0f;
        sheen_1 = _S268;
        view_1 = _S268;
    }
    float3  _S274 = mix_0(_S267, material_3.albedo, material_3.metallic);
    float3  F_1 = _S274 * scale_0;
    float _S275 = rgb_to_greyscale(F_1);
    float3  _S276 = reflect_0(in_dir_3, ggx_n_0);
    float _S277 = material_3.roughness;
    float _S278 = smithG1(_S277 * _S277, (F32_max((dot_0(n_i_3, _S276)), (0.0f))));
    bool _S279 = (frame_2.alphas.x) > 0.0f;
    float G1_l_0;
    if(_S279)
    {
        float3  _S280 = anisotropicLocal(_S276, frame_2.tangent, n_i_3);
        float _S281 = anisotropicG1(_S280, frame_2.alphas);
        G1_l_0 = _S281;
    }
    else
    {
        G1_l_0 = _S278;
    }
    float _S282 = 1.0f - material_3.metallic;
    float3  _S283 = make_float3 ((1.0f - material_3.transmission) * _S282) * (make_float3 (1.0f) - _S267 * make_float3 (G1_l_0)) * scale_0;
    float3  _S284 = make_float3 (material_3.transmission * _S282) * (make_float3 (1.0f) - _S267) * scale_0;
    float _S285 = (F32_max((_S275), (0.0f)));
    float _S286 = rgb_to_greyscale(_S283);
    float _S287 = (F32_max((_S286), (0.0f)));
    float _S288 = rgb_to_greyscale(_S284);
    float _S289 = sign_0(length_0(_S254));
    float _S290 = (F32_max((_S288 * _S289), (0.0f)));
    float _S291 = _S285 + _S287 + _S290;
    float _S292 = (F32_min((sheen_component_0), (1.0f)));
    bool _S293 = sheen_component_0 > 0.0f;
    bool _S294;
    if(_S293)
    {
        _S294 = !(_S291 > 0.0f);
    }
    else
    {
        _S294 = false;
    }
    float _S295 = _slang_select(_S294, 1.0f,_S292);
    float _S296 = (1.0f - _S295) / (F32_max((_S291), (0.0000152587890625f)));
    float _S297 = _S287 * _S296;
    float _S298 = _S285 * _S296;
    float _S299 = _S290 * _S296;
    float visible_1;
    if(_S279)
    {
        float3  _S300 = anisotropicLocal(v_4, frame_2.tangent, n_i_3);
        float _S301 = anisotropicG1(_S300, frame_2.alphas);
        float3  _S302 = anisotropicLocal(ggx_n_0, frame_2.tangent, n_i_3);
        float _S303 = anisotropicD(_S302, frame_2.alphas);
        float _S304 = _S301 * _S303;
        visible_1 = _S304;
    }
    else
    {
        visible_1 = 0.0f;
    }
    return BSDFLobes_x24init_0(_S250, _S251, _S254, F_1, _S275, 1.0f, _S283, _S284, _S297, _S298, _S299, 0.0f, sheen_1, _S295, view_1, frame_2.tangent, frame_2.alphas, visible_1);
}

__device__ float translucentShare(BSDFMaterial material_4)
{
    float _S305 = rgb_to_greyscale(material_4.translucent);
    float _S306 = rgb_to_greyscale(material_4.albedo);
    float _S307 = _S305 / (_S306 + _S305);
    bool _S308 = _S305 > 0.0f;
    float _S309 = _slang_select(_S308, _S307,0.0f);
    return _S309;
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float l_dot_h_0, float n_i_dot_v_0, float alpha_3, BSDFLobes lobes_0, float eta_i_3, float eta_o_3)
{
    float _S310 = lobes_0.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S311 = lobes_0.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S312 = 1.0f - lobes_0.translucent_share;
    bool _S313 = n_i_dot_l_0 < 0.0f;
    float _S314 = _slang_select(_S313, lobes_0.translucent_share,_S312);
    float _S315 = _S311 * _S314;
    bool _S316 = (lobes_0.translucent_share) > 0.0f;
    float _S317 = _slang_select(_S316, _S315,_S310);
    bool _S318 = n_i_dot_v_0 > 0.0f;
    float _S319 = _slang_select(_S318, _S317,0.0f);
    return _S319;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_0, float3  n_i_4, float alpha_4, BSDFMaterial material_5, BSDFLobes lobes_1)
{
    bool _S320 = (dot_0(n_i_4, l_0)) < 0.0f;
    float3  _S321 = _slang_select(_S320, material_5.translucent,material_5.albedo);
    float _S322 = 1.0f - lobes_1.translucent_share;
    float _S323 = _slang_select(_S320, lobes_1.translucent_share,_S322);
    float3  _S324 = _S321 / make_float3 (_S323);
    bool _S325 = (lobes_1.translucent_share) > 0.0f;
    float3  _S326 = _slang_select(_S325, _S324,material_5.albedo);
    return lobes_1.diffuse_weight * _S326 / make_float3 (lobes_1.p_diffuse);
}

__device__ float trowbridgeReitz(float alpha_5, float n_dot_h_1)
{
    float _S327 = alpha_5 * alpha_5;
    float _S328 = (1.0f - n_dot_h_1) * (1.0f + n_dot_h_1) + _S327 * n_dot_h_1 * n_dot_h_1;
    return _S327 / (F32_max((3.14159274101257324f * _S328 * _S328), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float n_i_dot_v_1, float alpha_6, BSDFLobes lobes_2)
{
    float _S329 = smithG1(alpha_6, n_i_dot_v_1);
    float _S330 = _S329 * lobes_2.v_dot_h;
    float _S331 = trowbridgeReitz(alpha_6, lobes_2.n_dot_h);
    float _S332 = _S330 * _S331 / n_i_dot_v_1;
    bool _S333 = alpha_6 > 0.0f;
    bool _S334;
    if(_S333)
    {
        _S334 = (lobes_2.v_dot_h) > 0.0f;
    }
    else
    {
        _S334 = false;
    }
    if(_S334)
    {
        _S334 = (lobes_2.n_dot_h) > 0.0f;
    }
    else
    {
        _S334 = false;
    }
    if(_S334)
    {
        _S334 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S334 = false;
    }
    float _S335 = _slang_select(_S334, _S332,0.0f);
    bool _S336 = (lobes_2.alphas.x) > 0.0f;
    float pdf_h_0;
    if(_S336)
    {
        float _S337 = lobes_2.visible * lobes_2.v_dot_h / n_i_dot_v_1;
        bool _S338 = (lobes_2.v_dot_h) > 0.0f;
        if(_S338)
        {
            _S334 = (lobes_2.n_dot_h) > 0.0f;
        }
        else
        {
            _S334 = false;
        }
        if(_S334)
        {
            _S334 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S334 = false;
        }
        float _S339 = _slang_select(_S334, _S337,0.0f);
        pdf_h_0 = _S339;
    }
    else
    {
        pdf_h_0 = _S335;
    }
    return pdf_h_0;
}

__device__ __forceinline__ float refractPDF(float n_i_dot_l_1, float l_dot_h_1, float n_i_dot_v_2, float alpha_7, BSDFLobes lobes_3, float eta_i_4, float eta_o_4)
{
    float _S340 = vndfPDF(n_i_dot_v_2, alpha_7, lobes_3);
    float _S341 = eta_i_4 * lobes_3.v_dot_h + eta_o_4 * l_dot_h_1;
    float _S342 = lobes_3.p_refract * _S340 * eta_o_4 * eta_o_4 * (F32_abs((l_dot_h_1))) / (_S341 * _S341);
    bool _S343 = eta_i_4 != eta_o_4;
    bool _S344;
    if(_S343)
    {
        _S344 = l_dot_h_1 < 0.0f;
    }
    else
    {
        _S344 = false;
    }
    float _S345 = _slang_select(_S344, _S342,0.0f);
    return _S345;
}

static __device__ float3  sqrt_0(float3  x_9)
{
    float3  result_1;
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
        *_slang_vector_get_element_ptr(&result_1, i_3) = (F32_sqrt((_slang_vector_get_element(x_9, i_3))));
        i_3 = i_3 + int(1);
    }
    return result_1;
}

__device__ __forceinline__ float3  refractBSDF(float3  l_1, float3  n_i_5, float alpha_8, BSDFMaterial material_6, BSDFLobes lobes_4)
{
    float _S346 = - dot_0(n_i_5, l_1);
    float _S347 = smithG1(alpha_8, (F32_max((_S346), (0.0f))));
    bool _S348 = (lobes_4.alphas.x) > 0.0f;
    float G1_l_1;
    if(_S348)
    {
        float3  _S349 = negate_0(n_i_5);
        float3  _S350 = anisotropicLocal(l_1, lobes_4.tangent, _S349);
        float _S351 = anisotropicG1(_S350, lobes_4.alphas);
        G1_l_1 = _S351;
    }
    else
    {
        G1_l_1 = _S347;
    }
    return lobes_4.refract_weight * make_float3 (G1_l_1) * sqrt_0(material_6.albedo) / make_float3 (lobes_4.p_refract);
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_2, float l_dot_h_2, float n_i_dot_v_3, float alpha_9, BSDFLobes lobes_5, float eta_i_5, float eta_o_5)
{
    float _S352 = lobes_5.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S353 = n_i_dot_l_2 > 0.0f;
    bool _S354;
    if(_S353)
    {
        _S354 = n_i_dot_v_3 > 0.0f;
    }
    else
    {
        _S354 = false;
    }
    float _S355 = _slang_select(_S354, _S352,0.0f);
    return _S355;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  n_i_6, float alpha_10, BSDFMaterial material_7, BSDFLobes lobes_6)
{
    float3  _S356 = l_2 + lobes_6.view;
    float3  _S357 = ((((_S356)) * make_float3(rnorm3df(((_S356)).x, ((_S356)).y, ((_S356)).z))));
    float _S358 = dot_0(n_i_6, _S357);
    float _S359 = (F32_max((dot_0(n_i_6, l_2)), (0.0f)));
    float _S360 = (F32_max((dot_0(n_i_6, lobes_6.view)), (0.0f)));
    float _S361 = 1.0f / (F32_max((material_7.sheen_roughness), (0.05000000074505806f)));
    float _S362 = (2.0f + _S361) * (F32_pow(((F32_max((1.0f - _S358 * _S358), (0.0f)))), (0.5f * _S361))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S359 + _S360 - _S359 * _S360)), (0.0000152587890625f)));
    return lobes_6.sheen * make_float3 (_S362 * _S359 * 2.0f * 3.14159274101257324f / lobes_6.p_sheen_velvet);
}

__device__ __forceinline__ float reflectPDF(float n_i_dot_l_3, float l_dot_h_3, float n_i_dot_v_4, float alpha_11, BSDFLobes lobes_7, float eta_i_6, float eta_o_6)
{
    float _S363 = vndfPDF(n_i_dot_v_4, alpha_11, lobes_7);
    float _S364 = lobes_7.p_reflect * _S363 / (4.0f * lobes_7.v_dot_h);
    bool _S365 = _S363 > 0.0f;
    float _S366 = _slang_select(_S365, _S364,0.0f);
    return _S366;
}

__device__ __forceinline__ float3  reflectBSDF(float3  l_3, float3  n_i_7, float alpha_12, BSDFMaterial material_8, BSDFLobes lobes_8)
{
    float _S367 = dot_0(n_i_7, l_3);
    float _S368 = smithG1(alpha_12, (F32_max((_S367), (0.0f))));
    bool _S369 = (lobes_8.alphas.x) > 0.0f;
    float G1_l_2;
    if(_S369)
    {
        float3  _S370 = anisotropicLocal(l_3, lobes_8.tangent, n_i_7);
        float _S371 = anisotropicG1(_S370, lobes_8.alphas);
        G1_l_2 = _S371;
    }
    else
    {
        G1_l_2 = _S368;
    }
    return make_float3 (lobes_8.reflect_weight * G1_l_2) * lobes_8.F / make_float3 (lobes_8.p_reflect);
}

__device__ __forceinline__ float3  BSDF(float3  in_dir_4, float3  out_dir_2, float3  n_8, BSDFMaterial material_9, float eta_i_7, float eta_o_7, bool refracted_2, uint random_state_3, FixedArray<float3 , 4>  * throughputs_0, FixedArray<float, 4>  * pdfs_0)
{
    float3  ggx_n_1;
    float3  _S372 = negate_0(in_dir_4);
    float _S373 = dot_0(n_8, _S372);
    float _S374 = sign_0(_S373);
    float3  _S375 = n_8 * make_float3 (_S374);
    AnisotropicFrame _S376 = anisotropicFrame(material_9, _S375);
    float _S377 = dot_0(_S375, out_dir_2);
    float _S378 = material_9.roughness;
    float _S379 = _S378 * _S378;
    SheenProfile _S380 = sheenProfile(_S372, _S375, material_9);
    float _S381 = rgb_to_greyscale(material_9.translucent);
    bool _S382 = _S381 > 0.0f;
    bool _S383 = (dot_0(n_8, out_dir_2) * _S373) < 0.0f;
    uint i_4 = 0U;
    for(;;)
    {
        if(i_4 < 4U)
        {
        }
        else
        {
            break;
        }
        float3  _S384 = make_float3 (0.0f);
        (*throughputs_0)[i_4] = _S384;
        (*pdfs_0)[i_4] = 0.0f;
        uint i_5 = i_4 + 1U;
        i_4 = i_5;
    }
    float3  _S385 = make_float3 (0.0f);
    BSDFLobes _S386 = BSDFLobes_x24init_0(0.0f, 0.0f, _S385, _S385, 0.0f, 0.0f, _S385, _S385, 0.0f, 0.0f, 0.0f, 0.0f, _S385, 0.0f, _S385, _S385, make_float2 (0.0f), 0.0f);
    BSDFLobes lobe_terms_0 = _S386;
    uint half_of_0 = 4294967295U;
    float3  ggx_n_2 = _S385;
    i_4 = 0U;
    for(;;)
    {
        if(i_4 < 4U)
        {
        }
        else
        {
            break;
        }
        uint _S387;
        if(i_4 == 3U)
        {
            _S387 = 4U;
        }
        else
        {
            _S387 = i_4;
        }
        bool _S388 = _S387 == 0U;
        bool _S389;
        if(_S388)
        {
            _S389 = _S382;
        }
        else
        {
            _S389 = false;
        }
        bool _S390;
        if(_S389)
        {
            _S390 = _S383;
        }
        else
        {
            _S390 = _S387 == 1U;
        }
        bool _S391 = _S390 != refracted_2;
        if(_S391)
        {
            ggx_n_1 = ggx_n_2;
            uint i_6 = i_4 + 1U;
            ggx_n_2 = ggx_n_1;
            i_4 = i_6;
            continue;
        }
        uint _S392;
        if(_S387 == 4U)
        {
            _S392 = 2U;
        }
        else
        {
            _S392 = _S387;
        }
        bool _S393 = _S392 != half_of_0;
        uint half_of_1;
        if(_S393)
        {
            bool _S394 = _S392 == 0U;
            if(_S394)
            {
                float3  _S395 = sampledHalf(in_dir_4, n_8, material_9, random_state_3, _S376);
                ggx_n_1 = _S395;
            }
            else
            {
                bool _S396 = _S392 == 1U;
                if(_S396)
                {
                    float3  _S397 = refractedHalf(in_dir_4, out_dir_2, n_8, eta_i_7, eta_o_7);
                    ggx_n_1 = _S397;
                }
                else
                {
                    float3  _S398 = reflectedHalf(in_dir_4, out_dir_2);
                    ggx_n_1 = _S398;
                }
            }
            float3  _S399 = negate_0(in_dir_4);
            BSDFLobes _S400 = bsdfLobes(in_dir_4, _S399, _S375, ggx_n_1, material_9, eta_i_7, eta_o_7, _S376, _S380);
            lobe_terms_0 = _S400;
            float _S401 = translucentShare(material_9);
            (&lobe_terms_0)->translucent_share = _S401;
            half_of_1 = _S392;
        }
        else
        {
            ggx_n_1 = ggx_n_2;
            half_of_1 = half_of_0;
        }
        switch(_S387)
        {
        case 0U:
            {
                float _S402 = diffusePDF(_S377, 0.0f, (F32_abs((_S373))), _S379, lobe_terms_0, eta_i_7, eta_o_7);
                (*pdfs_0)[int(0)] = _S402;
                float3  _S403 = diffuseBSDF(out_dir_2, _S375, _S379, material_9, lobe_terms_0);
                (*throughputs_0)[int(0)] = _S403;
                break;
            }
        case 1U:
            {
                float _S404 = refractPDF(_S377, dot_0(out_dir_2, ggx_n_1), (F32_abs((_S373))), _S379, lobe_terms_0, eta_i_7, eta_o_7);
                (*pdfs_0)[int(1)] = _S404;
                float3  _S405 = refractBSDF(out_dir_2, _S375, _S379, material_9, lobe_terms_0);
                (*throughputs_0)[int(1)] = _S405;
                break;
            }
        case 4U:
            {
                float _S406 = sheenVelvetPDF(_S377, 0.0f, (F32_abs((_S373))), _S379, lobe_terms_0, eta_i_7, eta_o_7);
                (*pdfs_0)[int(3)] = _S406;
                float3  _S407 = sheenVelvetBSDF(out_dir_2, _S375, _S379, material_9, lobe_terms_0);
                (*throughputs_0)[int(3)] = _S407;
                break;
            }
        default:
            {
                float _S408 = reflectPDF(_S377, 0.0f, (F32_abs((_S373))), _S379, lobe_terms_0, eta_i_7, eta_o_7);
                (*pdfs_0)[int(2)] = _S408;
                float3  _S409 = reflectBSDF(out_dir_2, _S375, _S379, material_9, lobe_terms_0);
                (*throughputs_0)[int(2)] = _S409;
                break;
            }
        }
        half_of_0 = half_of_1;
        uint i_6 = i_4 + 1U;
        ggx_n_2 = ggx_n_1;
        i_4 = i_6;
    }
    i_4 = 0U;
    ggx_n_1 = _S385;
    for(;;)
    {
        if(i_4 < 4U)
        {
        }
        else
        {
            break;
        }
        bool _S410 = ((*pdfs_0)[i_4]) > 0.0f;
        if(_S410)
        {
            float3  f_0 = ggx_n_1 + (*throughputs_0)[i_4] * make_float3 ((*pdfs_0)[i_4]);
            ggx_n_1 = f_0;
        }
        uint i_7 = i_4 + 1U;
        i_4 = i_7;
    }
    return ggx_n_1;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_5, float3  dir_3, FKSurface * surface_1, float2  eta_1, bool is_inside_2, float pdf_0, uint random_state_4, FixedArray<float3 , 4>  * terms_0, FixedArray<float, 4>  * pdfs_1)
{
    bool _S411 = wrongSide_0(is_inside_2, false, dir_3, surface_1->geometry_n);
    float3  _S412 = BSDF(in_dir_5, dir_3, surface_1->smooth_n, surface_1->material, eta_1.x, eta_1.y, _S411, random_state_4, terms_0, pdfs_1);
    float3  _S413 = make_float3 (0.0f);
    uint i_8 = 0U;
    float3  f_1 = _S413;
    for(;;)
    {
        if(i_8 < 4U)
        {
        }
        else
        {
            break;
        }
        bool _S414 = ((*pdfs_1)[i_8]) > 0.0f;
        if(_S414)
        {
            float3  _S415 = (*terms_0)[i_8] * make_float3 ((*pdfs_1)[i_8]) / make_float3 ((*pdfs_1)[i_8] + pdf_0);
            (*terms_0)[i_8] = _S415;
            float3  f_2 = f_1 + (*terms_0)[i_8];
            f_1 = f_2;
        }
        uint i_9 = i_8 + 1U;
        i_8 = i_9;
    }
    return f_1;
}

__device__ float3  skyBSDF(float3  in_dir_6, float3  dir_4, FKSurface surface_2, float2  eta_2, bool is_inside_3, float pdf_1, uint random_state_5)
{
    FKSurface _S416 = surface_2;
    FixedArray<float3 , 4>  terms_1;
    FixedArray<float, 4>  pdfs_2;
    float3  _S417 = skyLobes_0(in_dir_6, dir_4, &_S416, eta_2, is_inside_3, pdf_1, random_state_5, &terms_1, &pdfs_2);
    return _S417;
}

static __device__ bool all_0(bool3  x_10)
{
    bool result_2 = true;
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
        if(result_2)
        {
            result_2 = (bool((_slang_vector_get_element(x_10, i_10))));
        }
        else
        {
            result_2 = false;
        }
        i_10 = i_10 + int(1);
    }
    return result_2;
}

static __device__ SkySample SkySample_x24init_0(float3  dir_5, float3  radiance_0, float3  color_0, uint random_state_6)
{
    SkySample _S418;
    (&_S418)->dir = dir_5;
    (&_S418)->radiance = radiance_0;
    (&_S418)->color = color_0;
    (&_S418)->random_state = random_state_6;
    return _S418;
}

static __device__ __forceinline__ SkySample sampleSky_0(FKRay * ray_0, FKSurface * surface_3, float2  eta_3, bool is_inside_4, uint init_random_state_0, uint lobe_state_0)
{
    uint2  _S419 = (fcptEnvironmentCdfSize());
    uint2  _S420 = make_uint2 (1U, 0U);
    uint2  _S421 = _S419 - _S420;
    Random _S422 = pcg(init_random_state_0);
    Random _S423 = pcg(_S422.state);
    Random _S424 = pcg(_S423.state);
    Random _S425 = pcg(_S424.state);
    uint _S426 = _S421.x;
    uint _S427 = searchCDF_0(make_uint2 (_S426, 0U), make_uint2 (0U, 1U), _S421.y, _S422.value);
    uint _S428 = searchCDF_0(make_uint2 (0U, _S427), _S420, _S426, _S423.value);
    float2  _S429 = make_float2 ((float)_S421.x, (float)_S421.y);
    float2  _S430 = (make_float2 (float(_S428), float(_S427)) + make_float2 (_S424.value, _S425.value)) / _S429 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S431 = _S430.y;
    float _S432 = (F32_sin((_S431)));
    float _S433 = _S430.x;
    float3  _S434 = make_float3 (_S432 * (F32_cos((_S433))), (F32_cos((_S431))), _S432 * (F32_sin((_S433))));
    float _S435 = environmentPdf_0(_S434);
    float3  _S436 = skyBSDF(ray_0->unit_direction, _S434, *surface_3, eta_3, is_inside_4, _S435, lobe_state_0);
    bool _S437 = !(_S435 > 0.0f);
    bool _S438;
    if(_S437)
    {
        _S438 = true;
    }
    else
    {
        _S438 = all_0(_S436 == make_float3 (0.0f));
    }
    if(_S438)
    {
        float3  _S439 = make_float3 (0.0f);
        return SkySample_x24init_0(_S434, _S439, _S439, _S425.state);
    }
    float3  _S440 = skyRadiance_0(ray_0->origin, surface_3, is_inside_4, _S434);
    return SkySample_x24init_0(_S434, _S440, _S436 * _S440, _S425.state);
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

static __device__ float3  hairLight_0(FKSurface * surface_4, float3  in_dir_7, TreeSample * light_1, bool competing_0)
{
    SampleBSDF _S441 = (fcptConnectHair((surface_4->hair), ((&surface_4->material)->albedo), ((&surface_4->material)->specular_tint), (in_dir_7), (light_1->dir)));
    float3  _S442 = _S441.throughput * make_float3 (_S441.pdf);
    float _S443 = light_1->density;
    float _S444 = 1.0f + _S441.pdf * _S441.pdf / (light_1->density * light_1->density);
    bool _S445;
    if(competing_0)
    {
        _S445 = _S443 > 0.0f;
    }
    else
    {
        _S445 = false;
    }
    float _S446 = _slang_select(_S445, _S444,1.0f);
    return _S442 / make_float3 (_S446) * light_1->radiance;
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_6, float3  radiance_1, float density_0, uint random_state_7)
{
    TreeSample _S447;
    (&_S447)->dir = dir_6;
    (&_S447)->radiance = radiance_1;
    (&_S447)->density = density_0;
    (&_S447)->random_state = random_state_7;
    return _S447;
}

__device__ uint pickChild(LightNode first_1, LightNode second_1, float3  p_3, float3  normal_3, float * pick_0, float * probability_3)
{
    float _S448 = importance(first_1, p_3, normal_3);
    float _S449 = importance(second_1, p_3, normal_3);
    float2  _S450 = make_float2 (_S448, _S449);
    bool _S451 = _S448 == 0.0f;
    bool _S452;
    if(_S451)
    {
        _S452 = _S449 == 0.0f;
    }
    else
    {
        _S452 = false;
    }
    if(_S452)
    {
        return 2U;
    }
    float _S453 = _S448 + _S449;
    bool _S454 = _S449 > 0.0f;
    if(_S454)
    {
        _S452 = (*pick_0 * _S453) >= _S448;
    }
    else
    {
        _S452 = false;
    }
    uint _S455 = uint(_S452);
    float _S456 = (F32_min(((*pick_0 * _S453 - float(_S455) * _S448) / _slang_vector_get_element(_S450, _S455)), (0.99999994039535522f)));
    *pick_0 = _S456;
    float _S457 = *probability_3 * (_slang_vector_get_element(_S450, _S455) / _S453);
    *probability_3 = _S457;
    return _S455;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_4, float u1_0, float u2_0)
{
    float3  _S458 = center_1 - p_4;
    float _S459 = radius_1 * radius_1 / dot_0(_S458, _S458);
    float _S460 = u1_0 * _S459 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S459), (0.0f)))))));
    float _S461 = 2.0f * u1_0;
    bool _S462 = _S459 >= 1.0f;
    float _S463 = _slang_select(_S462, _S461,_S460);
    float _S464 = (F32_sqrt(((F32_max((_S463 * (2.0f - _S463)), (0.0f))))));
    float _S465 = 6.28318548202514648f * u2_0;
    float3  _S466 = make_float3 (_S464 * (F32_cos((_S465))), 1.0f - _S463, _S464 * (F32_sin((_S465))));
    float3  _S467 = ((((_S458)) * make_float3(rnorm3df(((_S458)).x, ((_S458)).y, ((_S458)).z))));
    float3  _S468 = tangentToWorld(_S466, _S467);
    return _S468;
}

__device__ float3  pointLightRadiance(float3  color_1, float intensity_0, float radius_2)
{
    return color_1 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S469 = center_2 - ray_1->origin;
    float _S470 = dot_0(_S469, ray_1->unit_direction);
    float _S471 = dot_0(_S469, _S469) - _S470 * _S470;
    float _S472 = radius_3 * radius_3;
    bool _S473 = _S471 > _S472;
    if(_S473)
    {
        return 4.294967296e+09f;
    }
    float _S474 = (F32_sqrt((_S472 - _S471)));
    float _S475 = _S470 - _S474;
    float _S476 = _S470 + _S474;
    bool _S477 = _S475 > 0.0000152587890625f;
    bool _S478;
    if(_S477)
    {
        _S478 = _S475 < max_len_0;
    }
    else
    {
        _S478 = false;
    }
    if(_S478)
    {
        return _S475;
    }
    bool _S479 = _S476 > 0.0000152587890625f;
    if(_S479)
    {
        _S478 = _S476 < max_len_0;
    }
    else
    {
        _S478 = false;
    }
    if(_S478)
    {
        return _S476;
    }
    return 4.294967296e+09f;
}

static __device__ float3  mul_0(float3  left_1, Matrix<float, 3, 3>  right_1)
{
    float3  result_3;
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
        int i_11 = int(0);
        float sum_0 = 0.0f;
        for(;;)
        {
            if(i_11 < int(3))
            {
            }
            else
            {
                break;
            }
            float sum_1 = sum_0 + _slang_vector_get_element(left_1, i_11) * _slang_vector_get_element(right_1.rows[i_11], j_1);
            i_11 = i_11 + int(1);
            sum_0 = sum_1;
        }
        *_slang_vector_get_element_ptr(&result_3, j_1) = sum_0;
        j_1 = j_1 + int(1);
    }
    return result_3;
}

static __device__ float3  emitted_0(float3  emissive_0, float3  dir_7, float3  n_9)
{
    float _S480 = sign_0(dot_0(- dir_7, n_9));
    float3  _S481 = emissive_0 * make_float3 ((F32_max((_S480), (0.0f))));
    bool _S482 = ((true));
    float3  _S483 = _slang_select(_S482, emissive_0,_S481);
    return _S483;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_2, float3  geometry_n_1, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_1)
{
    Random _S484 = pcg(init_random_state_1);
    Random _S485 = pcg(_S484.state);
    Random _S486 = pcg(_S485.state);
    float3  _S487 = make_float3 (0.0f);
    TreeSample _S488 = TreeSample_x24init_0(_S487, _S487, 0.0f, _S486.state);
    TreeSample sample_0 = _S488;
    float3  _S489 = _slang_select(sided_0, _S487,smooth_n_2);
    float3  _S490 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_2;
    float pick_1 = _S484.value;
    float probability_4 = 1.0f;
    uint n_10 = 0U;
    for(;;)
    {
        uint4  _S491 = (fcptLightNode((n_10)));
        if((_S491.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S492 = (fcptLightSecond((n_10)));
        uint _S493 = n_10 + 1U;
        LightNode _S494 = (fcptLightBounds((_S493)));
        LightNode _S495 = (fcptLightBounds((_S492)));
        uint _S496 = pickChild(_S494, _S495, origin_4, _S489, &pick_1, &probability_4);
        bool _S497 = _S496 > 1U;
        if(_S497)
        {
            return sample_0;
        }
        bool _S498 = _S496 == 1U;
        uint _S499 = _slang_select(_S498, _S492,_S493);
        n_10 = _S499;
    }
    bool _S500 = n_10 == 0U;
    bool _S501;
    if(_S500)
    {
        LightNode _S502 = (fcptLightBounds((0U)));
        float _S503 = importance(_S502, origin_4, _S489);
        _S501 = !(_S503 > 0.0f);
    }
    else
    {
        _S501 = false;
    }
    if(_S501)
    {
        return sample_0;
    }
    uint4  _S504 = (fcptLightNode((n_10)));
    FKHit _S505 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    bool _S506 = (_S504.x) == 2U;
    float3  emitter_point_0;
    float3  lift_n_0;
    float3  shadow_1;
    FKHit emitter_0;
    if(_S506)
    {
        FKLight _S507 = (fcptLight((_S504.y)));
        if(sided_0)
        {
            float _S508 = sign_0(dot_0(geometry_n_1, _S507.position - origin_4));
            float3  lift_n_1 = smooth_n_2 * make_float3 (_S508);
            float3  _S509 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            emitter_point_0 = _S509;
            lift_n_0 = lift_n_1;
        }
        else
        {
            emitter_point_0 = _S490;
            lift_n_0 = smooth_n_2;
        }
        bool _S510 = (_S507.variance) == 0.0f;
        if(_S510)
        {
            float3  _S511 = _S507.position - emitter_point_0;
            float3  _S512 = ((((_S511)) * make_float3(rnorm3df(((_S511)).x, ((_S511)).y, ((_S511)).z))));
            (&sample_0)->dir = _S512;
            float3  _S513 = _S507.color * make_float3 (_S507.intensity) / make_float3 (dot_0(_S511, _S511) * probability_4);
            (&sample_0)->radiance = _S513;
            shadow_1 = _S511;
        }
        else
        {
            float3  _S514 = sampleSphere(_S507.position, _S507.variance, emitter_point_0, _S485.value, _S486.value);
            (&sample_0)->dir = _S514;
            float _S515 = sphereDensity(_S507.position, _S507.variance, emitter_point_0);
            float _S516 = probability_4 * _S515;
            (&sample_0)->density = _S516;
            float3  _S517 = pointLightRadiance(_S507.color, _S507.intensity, _S507.variance);
            float3  _S518 = _S517 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S518;
            FKRay _S519 = Ray_x24init_0(emitter_point_0, (&sample_0)->dir);
            float _S520 = raySphere_0(_S507.position, _S507.variance, &_S519, 4.294967296e+09f);
            float3  _S521 = (&sample_0)->dir * make_float3 (_S520);
            shadow_1 = _S521;
        }
        emitter_0 = _S505;
        emitter_point_0 = _S487;
    }
    else
    {
        uint _S522 = _S504.y;
        uint _S523 = (fcptTriangleOffset((_S522)));
        uint _S524 = _S523 + _S504.z;
        Matrix<float, 3, 3>  _S525 = (fcptWorldTriangle((_S522), (_S524)));
        float _S526 = (F32_sqrt((_S485.value)));
        float2  _S527 = make_float2 (_S526 * (1.0f - _S486.value), _S526 * _S486.value);
        float3  _S528 = mul_0(make_float3 (1.0f - _S526, _S527.x, _S527.y), _S525);
        if(sided_0)
        {
            float _S529 = sign_0(dot_0(geometry_n_1, _S528 - origin_4));
            float3  lift_n_2 = smooth_n_2 * make_float3 (_S529);
            float3  _S530 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            emitter_point_0 = _S530;
            lift_n_0 = lift_n_2;
        }
        else
        {
            bool _S531 = !((dot_0(smooth_n_2, _S528 - origin_4)) > 0.0f);
            if(_S531)
            {
                return sample_0;
            }
            emitter_point_0 = _S490;
            lift_n_0 = smooth_n_2;
        }
        FKHit emitter_1 = Hit_x24init_0(_S527, _S522, _S524, 0U, 0.0f);
        float3  _S532 = _S528 - emitter_point_0;
        float3  _S533 = ((((_S532)) * make_float3(rnorm3df(((_S532)).x, ((_S532)).y, ((_S532)).z))));
        (&sample_0)->dir = _S533;
        float _S534 = solidAngle(probability_4, cross_0(_S525.rows[int(1)] - _S525.rows[int(0)], _S525.rows[int(2)] - _S525.rows[int(0)]), _S532);
        (&sample_0)->density = _S534;
        bool _S535 = (fcptShadowFirst());
        bool _S536 = !_S535;
        if(_S536)
        {
            FKSurface _S537 = (fcptLightSurfaceAt((emitter_1), (_S528), (_S486.state), ((&sample_0)->dir), (context_1->depth), (length_0(_S528 - origin_4))));
            (&sample_0)->random_state = _S537.random_state;
            float3  _S538 = emitted_0(_S537.material.emissive, (&sample_0)->dir, _S537.smooth_n);
            float3  _S539 = _slang_select(_S537.skip, _S487,_S538);
            float3  _S540 = _S539 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S540;
        }
        shadow_1 = _S532;
        emitter_0 = emitter_1;
        emitter_point_0 = _S528;
    }
    FKHit _S541 = emitter_0;
    float3  _S542 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_1, _S486.state, &_S541);
    bool _S543 = (fcptShadowFirst());
    if(_S543)
    {
        _S501 = (emitter_0.instance_index) != 4294967295U;
    }
    else
    {
        _S501 = false;
    }
    if(_S501)
    {
        _S501 = !all_0(_S542 == _S487);
    }
    else
    {
        _S501 = false;
    }
    if(_S501)
    {
        FKSurface _S544 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (_S486.state), ((&sample_0)->dir), (context_1->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S544.random_state;
        float3  _S545 = emitted_0(_S544.material.emissive, (&sample_0)->dir, _S544.smooth_n);
        float3  _S546 = _slang_select(_S544.skip, _S487,_S545);
        float3  _S547 = _S546 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S547;
    }
    float3  _S548 = (&sample_0)->radiance * _S542;
    bool _S549 = all_0(_S542 == _S487);
    float3  _S550 = _slang_select(_S549, _S487,_S548);
    (&sample_0)->radiance = _S550;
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

__device__ float powerHeuristic(float a_4, float b_0)
{
    float _S551 = 1.0f / (1.0f + b_0 / a_4 * (b_0 / a_4));
    bool _S552 = b_0 > 0.0f;
    float _S553 = _slang_select(_S552, _S551,1.0f);
    return _S553;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_0, float3  light_point_1)
{
    bool _S554 = vertex_0->none;
    if(_S554)
    {
        return 1.0f;
    }
    uint _S555 = (fcptLightSlot((*hit_0)));
    float _S556 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S555, light_point_1);
    float _S557 = powerHeuristic(vertex_0->pdf, _S556);
    return _S557;
}

static __device__ bool all_1(bool2  x_11)
{
    bool result_4 = true;
    int i_12 = int(0);
    for(;;)
    {
        if(i_12 < int(2))
        {
        }
        else
        {
            break;
        }
        if(result_4)
        {
            result_4 = (bool((_slang_vector_get_element(x_11, i_12))));
        }
        else
        {
            result_4 = false;
        }
        i_12 = i_12 + int(1);
    }
    return result_4;
}

static __device__ float3  environment_0(float3  dir_8, uint depth_0, uint lobe_0)
{
    uint2  _S558 = (fcptEnvironmentMapSize());
    bool _S559 = all_1(_S558 > make_uint2 (1U));
    if(_S559)
    {
        float3  _S560 = (fcptEnvMapSample((dir_8), (depth_0), (lobe_0)));
        return _S560;
    }
    float3  _S561 = (fcptAmbient());
    return _S561;
}

static __device__ bool environmentMapped_0()
{
    uint2  _S562 = (fcptEnvironmentCdfSize());
    bool _S563 = !all_1(_S562 > make_uint2 (1U));
    if(_S563)
    {
        return false;
    }
    uint2  _S564 = (fcptEnvironmentMapSize());
    return all_1(_S564 > make_uint2 (1U));
}

static __device__ float escapeWeight_0(float pdf_2, float3  dir_9)
{
    bool _S565 = pdf_2 <= 0.0f;
    bool _S566;
    if(_S565)
    {
        _S566 = true;
    }
    else
    {
        bool _S567 = environmentMapped_0();
        _S566 = !_S567;
    }
    if(_S566)
    {
        return 1.0f;
    }
    float _S568 = environmentPdf_0(dir_9);
    return pdf_2 / (pdf_2 + _S568);
}

struct Domain
{
    float3  x0;
    float3  x1;
    FKHit hit;
    float width;
    float spread;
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

static __device__ Shift Shift_x24init_0(float3  f_3, float jac_0)
{
    Shift _S569;
    (&_S569)->f = f_3;
    (&_S569)->jac = jac_0;
    return _S569;
}

static __device__ uint extractBits_0(uint e_1, uint offset_0, uint count_1)
{
    return (e_1 >> offset_0) & ((1U << count_1) - 1U);
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_3, float3  origin_5, float3  smooth_n_3, float3  start_2)
{
    NEEVertex _S570;
    (&_S570)->none = none_0;
    (&_S570)->pdf = pdf_3;
    (&_S570)->origin = origin_5;
    (&_S570)->smooth_n = smooth_n_3;
    (&_S570)->start = start_2;
    return _S570;
}

struct Vertex
{
    bool rough;
    uint lobe;
    float pdf;
    float cos;
    bool inside;
};

static __device__ Vertex Vertex_x24init_0(bool rough_0, uint lobe_1, float pdf_4, float cos_0, bool inside_0)
{
    Vertex _S571;
    (&_S571)->rough = rough_0;
    (&_S571)->lobe = lobe_1;
    (&_S571)->pdf = pdf_4;
    (&_S571)->cos = cos_0;
    (&_S571)->inside = inside_0;
    return _S571;
}

__device__ uint stream(uint seed_0, uint index_0)
{
    uint _S572 = hash(index_0);
    uint _S573 = hash(seed_0 ^ _S572);
    return _S573;
}

static __device__ float3  exp_0(float3  x_12)
{
    float3  result_5;
    int i_13 = int(0);
    for(;;)
    {
        if(i_13 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_5, i_13) = (F32_exp((_slang_vector_get_element(x_12, i_13))));
        i_13 = i_13 + int(1);
    }
    return result_5;
}

static __device__ float3  flightWeight_0(float3  scatter_0, float3  extinction_0, float sigma_0, float distance_1, bool scatters_0)
{
    float3  _S574 = exp_0((make_float3 (sigma_0) - extinction_0) * make_float3 (distance_1));
    float3  _S575 = scatter_0 * _S574 / make_float3 (sigma_0);
    float3  _S576 = _slang_select(scatters_0, _S575,_S574);
    return _S576;
}

static __device__ uint arrivalLobe_0(uint b_1, uint prev_lobe_0)
{
    bool _S577 = b_1 > 0U;
    uint _S578 = _slang_select(_S577, prev_lobe_0,3U);
    return _S578;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_0, uint depth_1, uint lobe_2, bool surface_5, float length_2, float width_0, FKHit * own_0, bool fiber_0)
{
    ShadowContext _S579;
    (&_S579)->extinction_behind = extinction_behind_0;
    (&_S579)->extinction_front = extinction_front_0;
    (&_S579)->fillings = fillings_0;
    (&_S579)->side = side_0;
    (&_S579)->depth = depth_1;
    (&_S579)->lobe = lobe_2;
    (&_S579)->surface = surface_5;
    (&_S579)->length = length_2;
    (&_S579)->width = width_0;
    (&_S579)->own = *own_0;
    (&_S579)->fiber = fiber_0;
    return _S579;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S580 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S580)
    {
        return 0.07957746833562851f;
    }
    float _S581 = g_0 * g_0;
    float _S582 = 1.0f + _S581 - 2.0f * g_0 * mu_0;
    return (1.0f - _S581) * 0.25f * 0.31830987334251404f / (_S582 * (F32_sqrt((_S582))));
}

__device__ float3  safeDivide(float3  a_5, float3  b_2)
{
    float3  _S583 = a_5 / b_2;
    float3  _S584 = make_float3 (0.0f);
    bool3  _S585 = b_2 == _S584;
    float3  _S586 = _slang_select(_S585, _S584,_S583);
    return _S586;
}

static __device__ uint insertBits_0(uint e_2, uint newbits_0, uint offset_1, uint count_2)
{
    uint _S587 = (1U << count_2) - 1U;
    return (e_2 & (~(_S587 << offset_1))) | ((newbits_0 & _S587) << offset_1);
}

__device__ Reservoir withEnd(Reservoir r_0, uint end_type_0, uint end_0, float3  f_4)
{
    Reservoir candidate_0 = r_0;
    uint _S588 = insertBits_0(r_0.path, end_0, 0U, 5U);
    uint _S589 = insertBits_0(_S588, end_type_0, 12U, 3U);
    (&candidate_0)->path = _S589;
    (&candidate_0)->f = f_4;
    return candidate_0;
}

__device__ void offer(Selection * sel_0, Reservoir candidate_1, float3  weight_0)
{
    float _S590 = rgb_to_greyscale(weight_0);
    bool _S591 = _S590 > 0.0f;
    bool _S592;
    if(_S591)
    {
        _S592 = _S590 < 3.00000000549775576e+38f;
    }
    else
    {
        _S592 = false;
    }
    bool _S593 = !_S592;
    if(_S593)
    {
        return;
    }
    bool _S594 = sel_0->sums;
    if(_S594)
    {
        float3  _S595 = sel_0->color + weight_0;
        sel_0->color = _S595;
        return;
    }
    float _S596 = sel_0->w_sum + _S590;
    sel_0->w_sum = _S596;
    float3  _S597 = sel_0->color + weight_0;
    sel_0->color = _S597;
    Random _S598 = pcg(sel_0->random_state);
    sel_0->random_state = _S598.state;
    bool _S599 = (_S598.value * sel_0->w_sum) <= _S590;
    if(_S599)
    {
        sel_0->r = candidate_1;
    }
    return;
}

__device__ float survivalProbability(float3  throughput_0, float density_1)
{
    return (F32_min(((F32_max(((F32_max((throughput_0.x), ((F32_max((throughput_0.y), (throughput_0.z)))))) / density_1), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_8)
{
    Random _S600 = pcg(random_state_8);
    Random _S601 = pcg(_S600.state);
    float _S602 = 1.0f - 2.0f * _S600.value;
    float _S603 = (F32_sqrt(((F32_max((1.0f - _S602 * _S602), (0.0f))))));
    float _S604 = 6.28318548202514648f * _S601.value;
    return make_float3 (_S603 * (F32_cos((_S604))), _S603 * (F32_sin((_S604))), _S602);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_10, uint random_state_9, float * pdf_5)
{
    bool _S605 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S605)
    {
        *pdf_5 = 0.07957746833562851f;
        float3  _S606 = isotropic_0(random_state_9);
        return _S606;
    }
    Random _S607 = pcg(random_state_9);
    Random _S608 = pcg(_S607.state);
    float _S609 = g_1 * g_1;
    float _S610 = 2.0f * g_1;
    float _S611 = (1.0f - _S609) / (1.0f - g_1 + _S610 * _S607.value);
    float _S612 = clamp_0((1.0f + _S609 - _S611 * _S611) / _S610, -1.0f, 1.0f);
    float _S613 = (F32_sqrt(((F32_max((1.0f - _S612 * _S612), (0.0f))))));
    float _S614 = 6.28318548202514648f * _S608.value;
    float _S615 = phaseHG_0(g_1, _S612);
    *pdf_5 = _S615;
    float3  _S616 = tangentToWorld(make_float3 (_S613 * (F32_cos((_S614))), _S612, _S613 * (F32_sin((_S614)))), dir_10);
    float3  _S617 = ((((_S616)) * make_float3(rnorm3df(((_S616)).x, ((_S616)).y, ((_S616)).z))));
    return _S617;
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_0, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_2)
{
    BSDFMaterial _S618;
    (&_S618)->albedo = albedo_1;
    (&_S618)->emissive = emissive_1;
    (&_S618)->roughness = roughness_0;
    (&_S618)->metallic = metallic_0;
    (&_S618)->transmission = transmission_0;
    (&_S618)->ior = ior_0;
    (&_S618)->absorption = absorption_0;
    (&_S618)->specular_tint = specular_tint_0;
    (&_S618)->specular_level = specular_level_0;
    (&_S618)->translucent = translucent_0;
    (&_S618)->sheen = sheen_2;
    (&_S618)->sheen_roughness = sheen_roughness_0;
    (&_S618)->anisotropy = anisotropy_0;
    (&_S618)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S618)->tangent = tangent_2;
    return _S618;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S619;
    (&_S619)->scatter = scatter_1;
    (&_S619)->extinction = extinction_1;
    (&_S619)->g = g_2;
    return _S619;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_4, float3  geometry_n_2, float geometry_offset_2, BSDFMaterial * material_10, bool skip_0, uint random_state_10, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0)
{
    FKSurface _S620;
    (&_S620)->smooth_n = smooth_n_4;
    (&_S620)->geometry_n = geometry_n_2;
    (&_S620)->geometry_offset = geometry_offset_2;
    (&_S620)->material = *material_10;
    (&_S620)->skip = skip_0;
    (&_S620)->random_state = random_state_10;
    (&_S620)->coverage = coverage_0;
    (&_S620)->encloses = encloses_0;
    (&_S620)->volume = *volume_0;
    (&_S620)->fills = fills_0;
    (&_S620)->hair = hair_0;
    return _S620;
}

static __device__ FKSurface emitting_0(FKSurface * surface_6, bool top_0)
{
    FKSurface lower_0 = *surface_6;
    float3  _S621 = (&surface_6->material)->emissive;
    float3  _S622 = make_float3 (0.0f);
    bool _S623 = !top_0;
    float3  _S624 = _slang_select(_S623, _S622,_S621);
    (&(&lower_0)->material)->emissive = _S624;
    return lower_0;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_7, float u_1)
{
    float _S625 = surface_7->coverage;
    bool _S626 = u_1 < _S625;
    if(_S626)
    {
        return *surface_7;
    }
    float3  _S627 = make_float3 (0.0f);
    float3  _S628 = make_float3 (1.0f);
    BSDFMaterial _S629 = Material_x24init_0(_S627, _S627, 0.0f, 0.0f, 0.0f, 0.0f, _S627, _S628, 1.0f, _S627, _S627, 0.5f, 0.0f, 0.0f, _S627);
    BSDFMaterial material_11 = _S629;
    (&material_11)->albedo = _S628;
    (&material_11)->emissive = (&surface_7->material)->emissive;
    (&material_11)->transmission = 1.0f;
    (&material_11)->ior = 1.0f;
    (&material_11)->absorption = (&surface_7->material)->absorption;
    FKSurface through_0 = *surface_7;
    (&through_0)->material = material_11;
    return through_0;
}

__device__ float facingSign(float transmission_1, float3  face_0, float3  direction_0)
{
    bool _S630 = transmission_1 > 0.0f;
    bool _S631;
    if(_S630)
    {
        _S631 = true;
    }
    else
    {
        _S631 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S632 = _slang_select(_S631, 1.0f,-1.0f);
    return _S632;
}

static __device__ bool arrivesBehind_0(float3  dir_11, float3  n_11)
{
    return (dot_0(dir_11, n_11)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_8, float3  dir_12)
{
    float3  _S633 = surface_8->geometry_n;
    float _S634 = facingSign((&surface_8->material)->transmission, surface_8->geometry_n, dir_12);
    FKSurface faced_0 = *surface_8;
    float3  _S635 = surface_8->smooth_n * make_float3 (_S634);
    (&faced_0)->smooth_n = _S635;
    float3  _S636 = _S633 * make_float3 (_S634);
    (&faced_0)->geometry_n = _S636;
    return faced_0;
}

static __device__ float3  max_0(float3  x_13, float3  y_3)
{
    float3  result_6;
    int i_14 = int(0);
    for(;;)
    {
        if(i_14 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_6, i_14) = (F32_max((_slang_vector_get_element(x_13, i_14)), (_slang_vector_get_element(y_3, i_14))));
        i_14 = i_14 + int(1);
    }
    return result_6;
}

static __device__ float3  log_0(float3  x_14)
{
    float3  result_7;
    int i_15 = int(0);
    for(;;)
    {
        if(i_15 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_7, i_15) = (F32_log((_slang_vector_get_element(x_14, i_15))));
        i_15 = i_15 + int(1);
    }
    return result_7;
}

__device__ float3  beerLambert(float distance_2, float3  absorption_1)
{
    float3  _S637 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_2) * log_0(_S637));
}

__device__ float2  vertexEta(BSDFMaterial material_12, float n_dot_v_0)
{
    bool _S638 = n_dot_v_0 < 0.0f;
    float _S639 = _slang_select(_S638, material_12.ior,1.0f);
    float _S640 = _slang_select(_S638, 1.0f,material_12.ior);
    return make_float2 (_S639, _S640);
}

__device__ bool neeDecision(BSDFMaterial material_13, float n_dot_v_1, float eta_i_8, float eta_o_8)
{
    float _S641 = fresnel((F32_abs((n_dot_v_1))), eta_i_8, eta_o_8);
    float3  _S642 = mix_0(make_float3 (_S641), material_13.albedo, material_13.metallic);
    float _S643 = rgb_to_greyscale(_S642);
    float _S644 = (F32_max(((1.0f - _S643) * (1.0f - material_13.metallic) * (1.0f - material_13.transmission)), (0.0f)));
    bool _S645 = _S644 > 0.03999999910593033f;
    bool _S646;
    if(_S645)
    {
        _S646 = true;
    }
    else
    {
        _S646 = (material_13.roughness) > 0.10000000149011612f;
    }
    return _S646;
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_14)
{
    float _S647 = rgb_to_greyscale(material_14->translucent);
    return _S647 > 0.0f;
}

struct MediumSides
{
    FKMedium behind;
    FKMedium front;
    uint2  fillings;
    float3  face;
};

static __device__ MediumSides MediumSides_x24init_0(FKMedium * behind_0, FKMedium * front_0, uint2  fillings_1, float3  face_1)
{
    MediumSides _S648;
    (&_S648)->behind = *behind_0;
    (&_S648)->front = *front_0;
    (&_S648)->fillings = fillings_1;
    (&_S648)->face = face_1;
    return _S648;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_9, FKMedium * medium_0, uint filling_0, float3  dir_13, FKMedium * outside_0)
{
    float3  _S649 = surface_9->geometry_n;
    MediumSides _S650 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_9->geometry_n);
    MediumSides sides_0 = _S650;
    bool _S651 = surface_9->encloses;
    if(_S651)
    {
        (&sides_0)->behind = surface_9->volume;
        *&((&(&sides_0)->fillings)->x) = surface_9->fills;
        bool _S652 = (dot_0(dir_13, _S649)) > 0.0f;
        if(_S652)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_10, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_14, uint depth_2, uint lobe_3, float length_3, float width_1, FKHit * own_1, bool fiber_1, FKMedium * outside_1)
{
    float3  _S653 = surface_10->geometry_n;
    ShadowContext _S654 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_10->geometry_n, depth_2, lobe_3, true, length_3, width_1, own_1, fiber_1);
    bool _S655 = surface_10->encloses;
    ShadowContext context_2;
    if(_S655)
    {
        FKSurface faced_1 = *surface_10;
        float3  _S656 = - _S653;
        float3  _S657 = _slang_select(turned_0, _S656,_S653);
        (&faced_1)->geometry_n = _S657;
        FKMedium _S658 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S659 = faced_1;
        FKMedium _S660 = _S658;
        MediumSides _S661 = mediumSides_0(&_S659, &_S660, filling_1, dir_14, outside_1);
        ShadowContext _S662 = ShadowContext_x24init_0(_S661.behind.extinction, _S661.front.extinction, _S661.fillings, _S653, depth_2, lobe_3, true, length_3, width_1, own_1, fiber_1);
        if(turned_0)
        {
            uint2  _S663 = _S661.fillings;
            ShadowContext _S664 = ShadowContext_x24init_0(_S661.front.extinction, _S661.behind.extinction, uint2 {_S663.y, _S663.x}, _S653, depth_2, lobe_3, true, length_3, width_1, own_1, fiber_1);
            context_2 = _S664;
        }
        else
        {
            context_2 = _S662;
        }
    }
    else
    {
        context_2 = _S654;
    }
    return context_2;
}

static __device__ bool any_0(bool3  x_15)
{
    bool result_8 = false;
    int i_16 = int(0);
    for(;;)
    {
        if(i_16 < int(3))
        {
        }
        else
        {
            break;
        }
        if(result_8)
        {
            result_8 = true;
        }
        else
        {
            result_8 = (bool((_slang_vector_get_element(x_15, i_16))));
        }
        i_16 = i_16 + int(1);
    }
    return result_8;
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_8, TreeSample * light_2, float3  smooth_n_5, float3  geometry_n_3, BSDFMaterial * material_15, float eta_i_9, float eta_o_9, bool competing_1, uint random_state_11)
{
    float3  _S665 = light_2->dir;
    bool _S666 = (dot_0(geometry_n_3, - in_dir_8) * dot_0(geometry_n_3, light_2->dir)) <= 0.0f;
    FixedArray<float3 , 4>  throughputs_1;
    FixedArray<float, 4>  pdfs_3;
    float3  _S667 = BSDF(in_dir_8, _S665, smooth_n_5, *material_15, eta_i_9, eta_o_9, _S666, random_state_11, &throughputs_1, &pdfs_3);
    bool _S668 = !competing_1;
    bool _S669;
    if(_S668)
    {
        _S669 = true;
    }
    else
    {
        _S669 = (light_2->density) == 0.0f;
    }
    if(_S669)
    {
        return _S667 * light_2->radiance;
    }
    float3  _S670 = make_float3 (0.0f);
    uint i_17 = 0U;
    float3  weighted_0 = _S670;
    for(;;)
    {
        if(i_17 < 4U)
        {
        }
        else
        {
            break;
        }
        bool _S671 = (pdfs_3[i_17]) > 0.0f;
        if(_S671)
        {
            float _S672 = light_2->density;
            float _S673 = pdfs_3[i_17] / light_2->density;
            float3  weighted_1 = weighted_0 + throughputs_1[i_17] * make_float3 (pdfs_3[i_17]) / make_float3 (_S672 * (1.0f + _S673 * _S673));
            weighted_0 = weighted_1;
        }
        uint i_18 = i_17 + 1U;
        i_17 = i_18;
    }
    return weighted_0 * light_2->radiance * make_float3 (light_2->density);
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_1, uint random_state_12, bool refracted_3, uint lobe_4, float pdf_6)
{
    SampleBSDF _S674;
    (&_S674)->unit_direction = unit_direction_1;
    (&_S674)->throughput = throughput_1;
    (&_S674)->random_state = random_state_12;
    (&_S674)->refracted = refracted_3;
    (&_S674)->lobe = lobe_4;
    (&_S674)->pdf = pdf_6;
    return _S674;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  n_i_8, float n_i_dot_v_5, float alpha_13, BSDFMaterial material_16, BSDFLobes lobes_9, float eta_i_10, float eta_o_10, uint random_state_13)
{
    float3  _S675 = make_float3 (1.0f);
    SampleBSDF _S676 = SampleBSDF_x24init_0(_S675, _S675, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S676;
    Random _S677 = pcg(random_state_13);
    Random _S678 = pcg(_S677.state);
    (&sample_1)->random_state = _S678.state;
    float _S679 = _S677.value;
    float _S680 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S679 * _S679))))));
    float _S681 = 6.28318548202514648f * _S678.value;
    float3  _S682 = tangentToWorld(make_float3 (_S680 * (F32_cos((_S681))), _S677.value, _S680 * (F32_sin((_S681)))), n_i_8);
    (&sample_1)->unit_direction = _S682;
    (&sample_1)->lobe = 4U;
    float3  _S683 = sheenVelvetBSDF((&sample_1)->unit_direction, n_i_8, alpha_13, material_16, lobes_9);
    (&sample_1)->throughput = _S683;
    float _S684 = sheenVelvetPDF(_S677.value, 0.0f, n_i_dot_v_5, alpha_13, lobes_9, eta_i_10, eta_o_10);
    (&sample_1)->pdf = _S684;
    return sample_1;
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S685 = (F32_sqrt((random_1_0)));
    float _S686 = 6.28318548202514648f * random_2_0;
    float _S687 = _S685 * (F32_cos((_S686)));
    float _S688 = _S685 * (F32_sin((_S686)));
    float _S689 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S687 * _S687 - _S688 * _S688))))));
    return make_float3 (_S687, _S689, _S688);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_2, float3  n_i_9, float n_i_dot_v_6, float alpha_14, BSDFMaterial material_17, BSDFLobes lobes_10, float eta_i_11, float eta_o_11, uint random_state_14)
{
    float3  _S690 = make_float3 (1.0f);
    SampleBSDF _S691 = SampleBSDF_x24init_0(_S690, _S690, 0U, false, 0U, 0.0f);
    SampleBSDF sample_2 = _S691;
    Random _S692 = pcg(random_state_14);
    Random _S693 = pcg(_S692.state);
    (&sample_2)->random_state = _S693.state;
    float3  _S694 = sampleCosWeightedHemisphere(_S692.value, _S693.value);
    bool _S695 = u_2 < (lobes_10.p_diffuse * lobes_10.translucent_share);
    float _S696 = _S694.y;
    float _S697 = - _S696;
    float _S698 = _slang_select(_S695, _S697,_S696);
    float3  _S699 = tangentToWorld(make_float3 (_S694.x, _S698, _S694.z), n_i_9);
    (&sample_2)->unit_direction = _S699;
    (&sample_2)->refracted = _S695;
    (&sample_2)->lobe = 0U;
    float3  _S700 = diffuseBSDF((&sample_2)->unit_direction, n_i_9, alpha_14, material_17, lobes_10);
    (&sample_2)->throughput = _S700;
    float _S701 = diffusePDF(_S698, 0.0f, n_i_dot_v_6, alpha_14, lobes_10, eta_i_11, eta_o_11);
    (&sample_2)->pdf = _S701;
    return sample_2;
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_3, float3  n_i_10, float n_i_dot_v_7, float alpha_15, BSDFMaterial material_18, BSDFLobes lobes_11, float eta_i_12, float eta_o_12, uint random_state_15)
{
    float3  _S702 = make_float3 (1.0f);
    SampleBSDF _S703 = SampleBSDF_x24init_0(_S702, _S702, 0U, false, 0U, 0.0f);
    SampleBSDF sample_3 = _S703;
    (&sample_3)->unit_direction = lobes_11.refracted;
    (&sample_3)->random_state = random_state_15;
    (&sample_3)->refracted = true;
    (&sample_3)->lobe = 1U;
    float3  _S704 = refractBSDF((&sample_3)->unit_direction, n_i_10, alpha_15, material_18, lobes_11);
    (&sample_3)->throughput = _S704;
    float _S705 = refractPDF(0.0f, dot_0((&sample_3)->unit_direction, ggx_n_3), n_i_dot_v_7, alpha_15, lobes_11, eta_i_12, eta_o_12);
    (&sample_3)->pdf = _S705;
    return sample_3;
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_9, float3  ggx_n_4, float3  n_i_11, float n_i_dot_v_8, float alpha_16, BSDFMaterial material_19, BSDFLobes lobes_12, float eta_i_13, float eta_o_13, uint random_state_16)
{
    float3  _S706 = make_float3 (1.0f);
    SampleBSDF _S707 = SampleBSDF_x24init_0(_S706, _S706, 0U, false, 0U, 0.0f);
    SampleBSDF sample_4 = _S707;
    float3  _S708 = reflect_0(in_dir_9, ggx_n_4);
    float3  _S709 = ((((_S708)) * make_float3(rnorm3df(((_S708)).x, ((_S708)).y, ((_S708)).z))));
    (&sample_4)->unit_direction = _S709;
    (&sample_4)->random_state = random_state_16;
    (&sample_4)->lobe = 2U;
    float3  _S710 = reflectBSDF((&sample_4)->unit_direction, n_i_11, alpha_16, material_19, lobes_12);
    (&sample_4)->throughput = _S710;
    float _S711 = reflectPDF(0.0f, 0.0f, n_i_dot_v_8, alpha_16, lobes_12, eta_i_13, eta_o_13);
    (&sample_4)->pdf = _S711;
    return sample_4;
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_10, float3  n_12, BSDFMaterial material_20, float eta_i_14, float eta_o_14, uint random_init_0, float2  screen_space_0)
{
    uint random_state_17 = random_init_0;
    float3  _S712 = negate_0(in_dir_10);
    float _S713 = dot_0(n_12, _S712);
    float _S714 = sign_0(_S713);
    float3  n_i_12 = n_12 * make_float3 (_S714);
    float _S715 = (F32_abs((_S713)));
    float _S716 = material_20.roughness;
    float _S717 = _S716 * _S716;
    AnisotropicFrame _S718 = anisotropicFrame(material_20, n_i_12);
    SheenProfile _S719 = sheenProfile(_S712, n_i_12, material_20);
    float3  _S720 = sampleHalfVector(_S712, n_i_12, _S717, _S718, &random_state_17);
    BSDFLobes _S721 = bsdfLobes(in_dir_10, _S712, n_i_12, _S720, material_20, eta_i_14, eta_o_14, _S718, _S719);
    BSDFLobes lobes_13 = _S721;
    float _S722 = translucentShare(material_20);
    (&lobes_13)->translucent_share = _S722;
    Random _S723 = pcg(random_state_17);
    random_state_17 = _S723.state;
    bool _S724 = (_S723.value) < ((&lobes_13)->p_sheen_velvet);
    if(_S724)
    {
        SampleBSDF _S725 = sheenVelvetSample(n_i_12, _S715, _S717, material_20, lobes_13, eta_i_14, eta_o_14, random_state_17);
        return _S725;
    }
    float _S726 = _S723.value - (&lobes_13)->p_sheen_velvet;
    bool _S727 = _S726 < ((&lobes_13)->p_diffuse);
    if(_S727)
    {
        SampleBSDF _S728 = diffuseSample(_S726, n_i_12, _S715, _S717, material_20, lobes_13, eta_i_14, eta_o_14, random_state_17);
        return _S728;
    }
    bool _S729 = _S726 < ((&lobes_13)->p_diffuse + (&lobes_13)->p_refract);
    if(_S729)
    {
        SampleBSDF _S730 = refractSample(_S720, n_i_12, _S715, _S717, material_20, lobes_13, eta_i_14, eta_o_14, random_state_17);
        return _S730;
    }
    SampleBSDF _S731 = reflectSample(in_dir_10, _S720, n_i_12, _S715, _S717, material_20, lobes_13, eta_i_14, eta_o_14, random_state_17);
    return _S731;
}

static __device__ bool boundsVolume_0(FKSurface * surface_11)
{
    return surface_11->encloses;
}

static __device__ float distance_3(float3  x_16, float3  y_4)
{
    return length_0(x_16 - y_4);
}

static __device__ Shift walk_0(Domain * dom_0, Reservoir * r_1, bool replay_0, float scale_1, Selection * sel_1)
{
    float spread_0;
    bool turned_1;
    bool is_inside_5;
    bool viewed_0;
    bool _S732;
    bool _S733;
    bool _S734;
    bool scatter_2;
    float density_2;
    float threshold_0;
    float width_2;
    float sky_pdf_0;
    float geometry_density_0;
    uint b_3;
    uint layer_0;
    float3  throughput_2;
    float3  chain_throughput_0;
    TreeSample light_3;
    int _S735;
    Shift ended_0;
    float density_3;
    float spread_1;
    float width_3;
    float sky_pdf_1;
    float spread_2;
    float width_4;
    uint b_4;
    float3  _S736 = make_float3 (0.0f);
    Shift _S737 = Shift_x24init_0(_S736, 0.0f);
    uint _S738 = r_1->path;
    uint _S739 = extractBits_0(r_1->path, 0U, 5U);
    uint _S740 = extractBits_0(_S738, 5U, 5U);
    uint _S741 = extractBits_0(_S738, 10U, 2U);
    uint _S742 = extractBits_0(_S738, 12U, 3U);
    bool passes_0;
    if(replay_0)
    {
        bool _S743 = _S742 == 4U;
        uint _S744 = _slang_select(_S743, 1U,0U);
        uint _S745 = _S739 + _S744;
        uint _S746 = (fcptMaxBounces());
        bool _S747 = _S742 == 1U;
        if(_S747)
        {
            passes_0 = true;
        }
        else
        {
            passes_0 = _S742 == 2U;
        }
        uint _S748 = _slang_select(passes_0, 1U,0U);
        passes_0 = _S745 > (_S746 + _S748);
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        return _S737;
    }
    uint _S749 = _S740 - 1U;
    bool _S750 = _S742 == 3U;
    uint _S751 = _slang_select(_S750, 1U,0U);
    uint _S752 = _S739 + _S751;
    bool _S753 = _S741 == 0U;
    uint _S754 = _slang_select(_S753, _S752,_S749);
    FKHit _S755 = (fcptReservoirHit((*r_1)));
    float3  _S756 = dom_0->x0;
    float3  _S757 = dom_0->x1 - dom_0->x0;
    float3  _S758 = ((((_S757)) * make_float3(rnorm3df(((_S757)).x, ((_S757)).y, ((_S757)).z))));
    FKRay _S759 = Ray_x24init_0(dom_0->x1, _S758);
    FKRay ray_2 = _S759;
    FKHit hit_1 = dom_0->hit;
    float3  scatter_in_0 = _S736;
    float3  throughput_3 = make_float3 (1.0f);
    float3  weight_1 = throughput_3;
    float3  glowed_0 = _S736;
    float3  extinction_in_0 = _S736;
    float g_in_0 = 0.0f;
    uint filling_2 = 4294967295U;
    float _S760 = dom_0->spread;
    float _S761 = dom_0->width;
    float _S762 = length_0(_S757);
    NEEVertex _S763 = NEEVertex_x24init_0(true, 0.0f, _S736, _S736, _S736);
    NEEVertex nee_vertex_0 = _S763;
    Vertex _S764 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    Vertex prev_0 = _S764;
    Reservoir _S765 = (Reservoir{});
    Reservoir chain_0 = _S765;
    uint _S766 = r_1->seed;
    (&chain_0)->seed = r_1->seed;
    (&ray_2)->origin = _S756;
    (&hit_1)->distance = _S762;
    FKMedium _S767 = (fcptCameraMedium(((&ray_2)->unit_direction), ((&hit_1)->distance), (&filling_2)));
    uint _S768 = filling_2;
    bool _S769 = (fcptVaryingUsed());
    uint _S770 = _slang_select(_S769, _S768,4294967295U);
    filling_2 = _S770;
    scatter_in_0 = _S767.scatter;
    extinction_in_0 = _S767.extinction;
    g_in_0 = _S767.g;
    Reservoir _S771 = chain_0;
    uint _S772 = filling_2;
    for(;;)
    {
        bool _S773 = (fcptVaryingUsed());
        if(_S773)
        {
            passes_0 = _S772 != 4294967295U;
        }
        else
        {
            passes_0 = false;
        }
        if(passes_0)
        {
            float _S774 = (fcptMajorant((_S772)));
            spread_0 = _S774;
        }
        else
        {
            spread_0 = (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f;
        }
        if(replay_0)
        {
            turned_1 = 4294967295U == _S754;
        }
        else
        {
            turned_1 = false;
        }
        if(turned_1)
        {
            turned_1 = _S741 == 1U;
        }
        else
        {
            turned_1 = false;
        }
        if(turned_1)
        {
            turned_1 = spread_0 > 0.0f;
        }
        else
        {
            turned_1 = false;
        }
        if(turned_1)
        {
            ended_0 = _S737;
            sky_pdf_0 = 0.0f;
            spread_0 = _S760;
            width_2 = _S761;
            density_2 = 1.0f;
            throughput_2 = throughput_3;
            b_3 = 4294967295U;
            passes_0 = true;
            break;
        }
        bool _S775 = (&prev_0)->rough;
        if(_S775)
        {
            turned_1 = !(spread_0 > 0.0f);
        }
        else
        {
            turned_1 = false;
        }
        (&prev_0)->rough = turned_1;
        uint _S776 = stream(_S766, 384U);
        uint tracking_0 = _S776;
        weight_1 = throughput_3;
        glowed_0 = _S736;
        b_3 = 4294967295U;
        throughput_2 = throughput_3;
        density_2 = 1.0f;
        threshold_0 = _S760;
        width_2 = _S761;
        sky_pdf_0 = 0.0f;
        for(;;)
        {
            if(((&hit_1)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S735 = int(1);
                break;
            }
            uint _S777 = b_3 + 320U;
            bool _S778 = b_3 == 4294967295U;
            uint _S779 = _slang_select(_S778, 384U,_S777);
            uint _S780 = stream(_S766, _S779);
            Random _S781 = pcg(_S780);
            float _S782 = - (F32_log((1.0f - _S781.value))) / spread_0;
            if(passes_0)
            {
                float3  _S783 = (&ray_2)->origin;
                float3  _S784 = (&ray_2)->unit_direction;
                float _S785 = (&hit_1)->distance;
                uint _S786 = _slang_select(_S778, 0U,b_3);
                uint _S787 = (&prev_0)->lobe;
                uint _S788 = _slang_select(_S778, 3U,_S787);
                float _S789 = (fcptTrackMedium((_S772), (_S783), (_S784), (_S785), (&tracking_0), (&weight_1), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S786), (_S788), (_S778)));
                geometry_density_0 = _S789;
            }
            else
            {
                geometry_density_0 = _S782;
            }
            bool _S790 = !(geometry_density_0 < ((&hit_1)->distance));
            if(_S790)
            {
                _S735 = int(1);
                break;
            }
            if(passes_0)
            {
                turned_1 = !replay_0;
            }
            else
            {
                turned_1 = false;
            }
            if(turned_1)
            {
                uint _S791 = b_3 + 1U;
                uint _S792 = (fcptMaxBounces());
                is_inside_5 = _S791 <= _S792;
            }
            else
            {
                is_inside_5 = false;
            }
            if(is_inside_5)
            {
                float3  _S793 = throughput_2 * glowed_0 / make_float3 (density_2);
                float3  _S794 = sel_1->glow + _S793;
                sel_1->glow = _S794;
            }
            else
            {
            }
            glowed_0 = _S736;
            uint b_5 = b_3 + 1U;
            uint _S795 = (fcptMaxBounces());
            bool _S796 = b_5 > _S795;
            if(_S796)
            {
                _S735 = int(0);
                ended_0 = _S737;
                spread_0 = threshold_0;
                geometry_density_0 = width_2;
                chain_throughput_0 = throughput_2;
                layer_0 = b_5;
                break;
            }
            float3  _S797 = (&ray_2)->origin + make_float3 (geometry_density_0) * (&ray_2)->unit_direction;
            (&ray_2)->origin = _S797;
            float3  _S798 = flightWeight_0(scatter_in_0, extinction_in_0, spread_0, geometry_density_0, true);
            float3  _S799 = weight_1;
            float3  _S800 = _slang_select(passes_0, _S799,_S798);
            float3  throughput_4 = throughput_2 * _S800;
            uint _S801 = stream(_S766, b_5 + 320U);
            tracking_0 = _S801;
            weight_1 = throughput_3;
            float width_5 = width_2 + threshold_0 * geometry_density_0;
            float _S802 = threshold_0 + 3.14159274101257324f;
            bool _S803 = !replay_0;
            if(_S803)
            {
                viewed_0 = true;
            }
            else
            {
                bool _S804 = b_5 == _S754;
                if(_S804)
                {
                    viewed_0 = !passes_0;
                }
                else
                {
                    viewed_0 = false;
                }
            }
            TreeSample _S805 = TreeSample_x24init_0(_S736, _S736, 0.0f, 0U);
            if(viewed_0)
            {
                float3  _S806 = (&ray_2)->origin;
                float3  _S807 = (&ray_2)->unit_direction;
                float3  _S808 = (&ray_2)->unit_direction;
                uint _S809 = stream(_S766, b_5 + 64U);
                float3  _S810 = extinction_in_0;
                float3  _S811 = extinction_in_0;
                uint2  _S812 = make_uint2 (_S772);
                float3  _S813 = (&ray_2)->unit_direction;
                uint _S814 = arrivalLobe_0(b_5, (&prev_0)->lobe);
                FKHit _S815 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S816 = _S815;
                ShadowContext _S817 = ShadowContext_x24init_0(_S810, _S811, _S812, _S813, b_5, _S814, false, geometry_density_0, width_5, &_S816, false);
                ShadowContext _S818 = _S817;
                TreeSample _S819 = sampleLightTree_0(_S806, _S807, _S808, 0.0f, true, _S809, &_S818);
                light_3 = _S819;
            }
            else
            {
                light_3 = _S805;
            }
            float _S820 = phaseHG_0(g_in_0, dot_0((&ray_2)->unit_direction, light_3.dir));
            uint _S821 = (fcptMaxBounces());
            bool _S822 = b_5 < _S821;
            if(_S822)
            {
                _S732 = (light_3.density) > 0.0f;
            }
            else
            {
                _S732 = false;
            }
            float _S823 = _slang_select(_S732, _S820,0.0f);
            float3  _S824 = throughput_4 * light_3.radiance;
            float _S825 = powerHeuristic(light_3.density, _S823);
            float3  _S826 = _S824 * make_float3 (_S820 * _S825);
            float3  _S827 = _slang_select(viewed_0, _S826,_S736);
            if(replay_0)
            {
                _S733 = b_5 == _S754;
            }
            else
            {
                _S733 = false;
            }
            if(_S733)
            {
                bool _S828 = _S741 == 2U;
                if(_S828)
                {
                    float _S829 = rgb_to_greyscale(_S827);
                    passes_0 = _S829 > 0.0f;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    Shift _S830 = Shift_x24init_0(_S827, 1.0f);
                    _S735 = int(0);
                    ended_0 = _S830;
                    spread_0 = _S802;
                    geometry_density_0 = width_5;
                    chain_throughput_0 = throughput_4;
                    layer_0 = b_5;
                    break;
                }
                _S735 = int(0);
                ended_0 = _S737;
                spread_0 = _S802;
                geometry_density_0 = width_5;
                chain_throughput_0 = throughput_4;
                layer_0 = b_5;
                break;
            }
            if(replay_0)
            {
                uint _S831 = (fcptMaxBounces());
                _S734 = b_5 >= _S831;
            }
            else
            {
                _S734 = false;
            }
            if(_S734)
            {
                _S735 = int(0);
                ended_0 = _S737;
                spread_0 = _S802;
                geometry_density_0 = width_5;
                chain_throughput_0 = throughput_4;
                layer_0 = b_5;
                break;
            }
            if(_S803)
            {
                Reservoir candidate_2 = _S771;
                uint _S832 = extractBits_0(_S771.path, 10U, 2U);
                bool _S833 = _S832 == 1U;
                if(_S833)
                {
                    float3  _S834 = safeDivide(_S827, _S736);
                    (&candidate_2)->radiance = _S834;
                }
                else
                {
                    uint _S835 = insertBits_0(0U, b_5 + 1U, 5U, 5U);
                    uint _S836 = insertBits_0(_S835, 2U, 10U, 2U);
                    (&candidate_2)->path = _S836;
                }
                Reservoir _S837 = withEnd(candidate_2, 0U, b_5, _S827);
                offer(sel_1, _S837, _S827 * make_float3 (scale_1) / make_float3 (density_2));
                float _S838 = survivalProbability(throughput_4, density_2);
                uint _S839 = stream(_S766, b_5 + 128U);
                Random _S840 = pcg(_S839);
                bool _S841 = _S838 < (_S840.value);
                if(_S841)
                {
                    scatter_2 = true;
                }
                else
                {
                    uint _S842 = (fcptMaxBounces());
                    scatter_2 = b_5 >= _S842;
                }
                if(scatter_2)
                {
                    _S735 = int(0);
                    ended_0 = _S737;
                    spread_0 = _S802;
                    geometry_density_0 = width_5;
                    chain_throughput_0 = throughput_4;
                    layer_0 = b_5;
                    break;
                }
                float _S843 = density_2 * _S838;
                density_2 = _S843;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S844 = stream(_S766, b_5);
            float3  _S845 = samplePhase_0(g_in_0, (&ray_2)->unit_direction, _S844, &phase_pdf_0);
            (&ray_2)->unit_direction = _S845;
            NEEVertex _S846 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_2)->origin, _S736, (&ray_2)->origin);
            nee_vertex_0 = _S846;
            Vertex _S847 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_0 = _S847;
            float _S848 = (&prev_0)->pdf;
            FKRay _S849 = ray_2;
            FKHit _S850 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S851 = (fcptTraverseInstanceBVH((_S849), (true), (4.294967296e+09f), (false), (_S850), (false)));
            hit_1 = _S851;
            b_3 = b_5;
            throughput_2 = throughput_4;
            threshold_0 = _S802;
            width_2 = width_5;
            sky_pdf_0 = _S848;
        }
        if(_S735 != int(1))
        {
            width_2 = geometry_density_0;
            throughput_2 = chain_throughput_0;
            b_3 = layer_0;
            passes_0 = true;
            break;
        }
        ended_0 = _S737;
        spread_0 = threshold_0;
        passes_0 = false;
        break;
    }
    if(passes_0)
    {
        return ended_0;
    }
    bool _S852 = b_3 == 4294967295U;
    bool _S853 = ((&hit_1)->instance_index) == 4294967295U;
    if(_S853)
    {
        bool _S854 = !(&nee_vertex_0)->none;
        float _S855 = _slang_select(_S854, sky_pdf_0,0.0f);
        float _S856 = escapeWeight_0(_S855, (&ray_2)->unit_direction);
        float3  _S857 = environment_0((&ray_2)->unit_direction, b_3, (&prev_0)->lobe);
        float3  _S858 = throughput_2 * _S857;
        if(replay_0)
        {
            bool _S859 = b_3 == _S754;
            if(_S859)
            {
                passes_0 = _S741 == 3U;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                return Shift_x24init_0(_S858 * make_float3 (_S856) / make_float3 (r_1->jac), density_2 / r_1->jac);
            }
            if(_S753)
            {
                passes_0 = _S750;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                passes_0 = b_3 == _S739;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                passes_0 = !(&prev_0)->rough;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                return Shift_x24init_0(_S858 * make_float3 (_S856), 1.0f);
            }
            return _S737;
        }
        Reservoir candidate_3 = chain_0;
        uint _S860 = extractBits_0((&chain_0)->path, 10U, 2U);
        bool _S861 = _S860 == 1U;
        if(_S861)
        {
            uint _S862 = extractBits_0((&chain_0)->path, 5U, 5U);
            bool _S863 = _S862 == b_3;
            float _S864 = _slang_select(_S863, 1.0f,_S856);
            float3  _S865 = safeDivide(_S858 * make_float3 (_S864), _S736);
            (&candidate_3)->radiance = _S865;
        }
        else
        {
            bool _S866 = (&prev_0)->rough;
            if(_S866)
            {
                uint _S867 = insertBits_0(0U, b_3 + 1U, 5U, 5U);
                uint _S868 = insertBits_0(_S867, 3U, 10U, 2U);
                uint _S869 = insertBits_0(_S868, (&prev_0)->lobe, 15U, 3U);
                bool _S870 = (&prev_0)->inside;
                uint _S871 = _slang_select(_S870, 1U,0U);
                uint _S872 = insertBits_0(_S869, _S871, 22U, 1U);
                (&candidate_3)->path = _S872;
                (&candidate_3)->jac = (&prev_0)->pdf;
                (&candidate_3)->dir = (&ray_2)->unit_direction;
            }
        }
        float3  _S873 = _S858 * make_float3 (_S856);
        Reservoir _S874 = withEnd(candidate_3, 3U, b_3, _S873);
        offer(sel_1, _S874, _S873 * make_float3 (scale_1) / make_float3 (density_2));
        return _S737;
    }
    float3  _S875 = (&ray_2)->origin + make_float3 ((&hit_1)->distance) * (&ray_2)->unit_direction;
    (&ray_2)->origin = _S875;
    bool _S876 = (fcptVaryingUsed());
    if(_S876)
    {
        passes_0 = filling_2 != 4294967295U;
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        bool _S877 = !replay_0;
        if(_S877)
        {
            float3  _S878 = throughput_2 * glowed_0 / make_float3 (density_2);
            float3  _S879 = sel_1->glow + _S878;
            sel_1->glow = _S879;
        }
        float3  _S880 = throughput_2 * weight_1;
        throughput_2 = _S880;
    }
    else
    {
        float3  _S881 = flightWeight_0(scatter_in_0, extinction_in_0, (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f, (&hit_1)->distance, false);
        float3  _S882 = throughput_2 * _S881;
        throughput_2 = _S882;
    }
    float _S883 = width_2 + spread_0 * (&hit_1)->distance;
    uint _S884 = b_3 + 1U;
    b_3 = _S884;
    layer_0 = 0U;
    width_2 = _S883;
    passes_0 = false;
    threshold_0 = 0.0f;
    turned_1 = false;
    is_inside_5 = false;
    chain_throughput_0 = _S736;
    float3  reconnection_0 = _S736;
    viewed_0 = _S852;
    for(;;)
    {
        bool _S885 = ((&hit_1)->is_point_light) == 1U;
        if(replay_0)
        {
            _S732 = _S741 == 1U;
        }
        else
        {
            _S732 = false;
        }
        if(_S732)
        {
            _S733 = b_3 == _S740;
        }
        else
        {
            _S733 = false;
        }
        if(_S733)
        {
            bool _S886 = ((&hit_1)->instance_index) != (_S755.instance_index);
            if(_S886)
            {
                _S734 = true;
            }
            else
            {
                _S734 = ((&hit_1)->triangle_index) != (_S755.triangle_index);
            }
        }
        else
        {
            _S734 = false;
        }
        if(_S734)
        {
            return _S737;
        }
        FKMedium _S887 = Medium_x24init_0(_S736, _S736, 0.0f);
        BSDFMaterial _S888 = Material_x24init_0(_S736, _S736, 0.0f, 0.0f, 0.0f, 0.0f, _S736, throughput_3, 1.0f, _S736, _S736, 0.5f, 0.0f, 0.0f, _S736);
        FKMedium _S889 = _S887;
        FKSurface _S890 = Surface_x24init_0(_S736, _S736, 0.0f, &_S888, false, 0U, 1.0f, false, &_S889, 4294967295U, _S736);
        bool _S891 = !_S885;
        bool is_inside_6;
        float3  front_n_0;
        float3  throughput_5;
        FKSurface surface_12;
        if(_S891)
        {
            uint _S892 = stream(_S766, b_3);
            uint _S893 = arrivalLobe_0(b_3, (&prev_0)->lobe);
            FKSurface _S894 = (fcptSurfaceAtPath((hit_1), ((&ray_2)->origin), (_S892), (width_2), (layer_0), (b_3), (_S893), ((&ray_2)->unit_direction)));
            bool _S895 = !passes_0;
            FKSurface _S896 = _S894;
            FKSurface _S897 = emitting_0(&_S896, _S895);
            uint _S898 = stream(_S766, b_3 + 256U);
            Random _S899 = pcg(_S898);
            FKSurface _S900 = _S897;
            FKSurface _S901 = uncovered_0(&_S900, _S899.value);
            float _S902 = facingSign(_S901.material.transmission, _S901.geometry_n, (&ray_2)->unit_direction);
            bool _S903 = _S902 < 0.0f;
            bool _S904 = (_S901.material.transmission) > 0.0f;
            if(_S904)
            {
                bool _S905 = arrivesBehind_0((&ray_2)->unit_direction, _S901.geometry_n);
                scatter_2 = _S905;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S906 = _S901;
            FKSurface _S907 = facingRay_0(&_S906, (&ray_2)->unit_direction);
            if(passes_0)
            {
                bool _S908 = arrivesBehind_0((&ray_2)->unit_direction, _S907.geometry_n);
                is_inside_6 = _S908;
            }
            else
            {
                is_inside_6 = scatter_2;
            }
            if(is_inside_6)
            {
                float3  _S909 = beerLambert((&hit_1)->distance, _S907.material.absorption);
                float3  _S910 = throughput_2 * _S909;
                front_n_0 = _S910;
            }
            else
            {
                front_n_0 = throughput_2;
            }
            bool _S911 = !_S907.skip;
            float geometry_density_1 = (F32_abs((dot_0(_S907.geometry_n, (&ray_2)->unit_direction)))) / ((&hit_1)->distance * (&hit_1)->distance);
            bool _S912 = b_3 == _S884;
            if(_S912)
            {
                float _S913 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S913;
            }
            else
            {
                geometry_density_0 = threshold_0;
            }
            float3  _S914 = front_n_0;
            float _S915 = geometry_density_0;
            scatter_2 = _S911;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S915;
            surface_12 = _S907;
            front_n_0 = _S901.smooth_n;
            throughput_5 = _S914;
            turned_1 = _S903;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            surface_12 = _S890;
            front_n_0 = _S736;
            throughput_5 = throughput_2;
            is_inside_6 = is_inside_5;
        }
        bool _S916;
        if(scatter_2)
        {
            _S916 = (&prev_0)->rough;
        }
        else
        {
            _S916 = false;
        }
        bool _S917;
        if(_S916)
        {
            _S917 = ((&prev_0)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S917 = false;
        }
        FKSurface _S918 = surface_12;
        FKSurface _S919 = surface_12;
        float _S920 = dot_0(surface_12.smooth_n, - (&ray_2)->unit_direction);
        float2  _S921 = vertexEta(_S918.material, _S920);
        bool _S922;
        if(scatter_2)
        {
            uint _S923 = (fcptMaxBounces());
            _S922 = b_3 <= _S923;
        }
        else
        {
            _S922 = false;
        }
        bool _S924;
        if(_S922)
        {
            bool _S925 = neeDecision(_S918.material, _S920, _S921.x, _S921.y);
            _S924 = _S925;
        }
        else
        {
            _S924 = false;
        }
        bool _S926;
        if(passes_0)
        {
            _S926 = true;
        }
        else
        {
            _S926 = layer_0 != 0U;
        }
        bool nee_0;
        if(_S926)
        {
            nee_0 = false;
        }
        else
        {
            nee_0 = _S924;
        }
        bool _S927 = (fcptHairUsed());
        bool _S928;
        if(_S927)
        {
            float3  _S929 = surface_12.hair;
            _S928 = (dot_0(_S929, _S929)) > 0.0f;
        }
        else
        {
            _S928 = false;
        }
        bool _S930;
        if(_S928)
        {
            _S930 = true;
        }
        else
        {
            BSDFMaterial _S931 = _S918.material;
            bool _S932 = isTranslucent_0(&_S931);
            _S930 = _S932;
        }
        bool _S933;
        if(_S930)
        {
            _S933 = true;
        }
        else
        {
            bool _S934 = (_S918.material.transmission) > 0.0f;
            if(_S934)
            {
                uint _S935 = (fcptLayers((hit_1)));
                _S933 = _S935 == 1U;
            }
            else
            {
                _S933 = false;
            }
        }
        float3  _S936 = emitted_0(_S918.material.emissive, (&ray_2)->unit_direction, front_n_0);
        float3  emission_0;
        if(_S885)
        {
            float3  _S937 = (fcptCalculatePointLightContrib(((&hit_1)->instance_index)));
            emission_0 = _S937;
        }
        else
        {
            emission_0 = _S936;
        }
        bool _S938 = !replay_0;
        bool _S939;
        if(_S938)
        {
            _S939 = true;
        }
        else
        {
            _S939 = b_3 >= _S754;
        }
        bool _S940;
        if(_S939)
        {
            float _S941 = rgb_to_greyscale(emission_0);
            _S940 = _S941 > 0.0f;
        }
        else
        {
            _S940 = false;
        }
        float3  emission_1;
        if(_S940)
        {
            NEEVertex _S942 = nee_vertex_0;
            FKHit _S943 = hit_1;
            float _S944 = emissionWeight_0(&_S942, &_S943, (&ray_2)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S944);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S945;
        if(replay_0)
        {
            _S945 = _S741 == 1U;
        }
        else
        {
            _S945 = false;
        }
        bool _S946;
        if(_S945)
        {
            _S946 = b_3 > _S740;
        }
        else
        {
            _S946 = false;
        }
        bool _S947;
        if(_S946)
        {
            _S947 = b_3 == _S739;
        }
        else
        {
            _S947 = false;
        }
        bool _S948;
        if(_S947)
        {
            bool _S949 = _S742 == 1U;
            if(_S949)
            {
                _S948 = true;
            }
            else
            {
                _S948 = _S742 == 2U;
            }
        }
        else
        {
            _S948 = false;
        }
        if(_S948)
        {
            bool _S950 = _S885 != (_S742 == 2U);
            if(_S950)
            {
                return _S737;
            }
            return Shift_x24init_0(throughput_5 * emission_1 / make_float3 (r_1->jac), density_2 / r_1->jac);
        }
        uint _S951 = extractBits_0((&chain_0)->path, 10U, 2U);
        bool _S952 = _S951 == 1U;
        Reservoir here_0 = chain_0;
        uint _S953 = insertBits_0(0U, b_3, 5U, 5U);
        uint _S954 = insertBits_0(_S953, 1U, 10U, 2U);
        uint _S955 = insertBits_0(_S954, (&prev_0)->lobe, 15U, 3U);
        bool _S956 = (&prev_0)->inside;
        uint _S957 = _slang_select(_S956, 1U,0U);
        uint _S958 = insertBits_0(_S955, _S957, 22U, 1U);
        (&here_0)->path = _S958;
        float _S959 = (&prev_0)->pdf * geometry_density_0;
        (&here_0)->jac = _S959;
        fcptWithReservoirHit((&here_0), (&hit_1));
        bool _S960;
        if(replay_0)
        {
            _S960 = _S741 == 1U;
        }
        else
        {
            _S960 = false;
        }
        bool _S961;
        if(_S960)
        {
            _S961 = b_3 == _S740;
        }
        else
        {
            _S961 = false;
        }
        bool _S962 = b_3 == _S754;
        bool _S963;
        if(_S962)
        {
            bool _S964 = !scatter_2;
            if(_S964)
            {
                _S963 = true;
            }
            else
            {
                bool _S965 = _S741 != 1U;
                if(_S965)
                {
                    _S963 = _S741 != 3U;
                }
                else
                {
                    _S963 = false;
                }
            }
        }
        else
        {
            _S963 = false;
        }
        bool _S966;
        if(_S963)
        {
            _S966 = _S741 == 2U;
        }
        else
        {
            _S966 = false;
        }
        bool _S967;
        if(_S966)
        {
            _S967 = !_S917;
        }
        else
        {
            _S967 = false;
        }
        bool _S968;
        if(_S967)
        {
            _S968 = _S742 != 4U;
        }
        else
        {
            _S968 = false;
        }
        bool _S969 = _S740 == _S739;
        bool _S970;
        if(_S969)
        {
            _S970 = _S742 == 0U;
        }
        else
        {
            _S970 = false;
        }
        bool _S971;
        if(_S970)
        {
            _S971 = ((&hit_1)->instance_index) == (_S755.instance_index);
        }
        else
        {
            _S971 = false;
        }
        bool _S972;
        if(_S971)
        {
            _S972 = ((&hit_1)->triangle_index) == (_S755.triangle_index);
        }
        else
        {
            _S972 = false;
        }
        bool _S973;
        if(_S972)
        {
            _S973 = _S917;
        }
        else
        {
            _S973 = false;
        }
        bool _S974 = _slang_select(_S961, _S973,_S968);
        bool _S975;
        if(nee_0)
        {
            _S975 = _slang_select(replay_0, _S974,scatter_2);
        }
        else
        {
            _S975 = false;
        }
        TreeSample _S976 = TreeSample_x24init_0(_S736, _S736, 0.0f, 0U);
        float3  throughput_6;
        float3  lit_0;
        if(_S975)
        {
            float3  _S977 = (&ray_2)->origin;
            if(_S928)
            {
                throughput_6 = _S736;
            }
            else
            {
                throughput_6 = _S919.smooth_n;
            }
            FKSurface _S978 = surface_12;
            uint _S979 = stream(_S766, b_3 + 64U);
            uint _S980 = arrivalLobe_0(b_3, (&prev_0)->lobe);
            FKMedium _S981 = (fcptOutsideMedium((hit_1)));
            FKSurface _S982 = surface_12;
            FKHit _S983 = hit_1;
            FKMedium _S984 = _S981;
            ShadowContext _S985 = shadowContext_0(&_S982, turned_1, extinction_in_0, filling_2, (&ray_2)->unit_direction, b_3, _S980, (&hit_1)->distance, width_2, &_S983, _S928, &_S984);
            ShadowContext _S986 = _S985;
            TreeSample _S987 = sampleLightTree_0(_S977, throughput_6, surface_12.geometry_n, surface_12.geometry_offset, _S933, _S979, &_S986);
            bool _S988 = any_0((_S987.radiance) != _S736);
            if(_S988)
            {
                if(_S928)
                {
                    uint _S989 = (fcptMaxBounces());
                    bool _S990 = b_3 < _S989;
                    FKSurface _S991 = surface_12;
                    TreeSample _S992 = _S987;
                    float3  _S993 = hairLight_0(&_S991, (&ray_2)->unit_direction, &_S992, _S990);
                    lit_0 = _S993;
                }
                else
                {
                    float _S994 = _S921.x;
                    float _S995 = _S921.y;
                    uint _S996 = (fcptMaxBounces());
                    bool _S997 = b_3 < _S996;
                    TreeSample _S998 = _S987;
                    BSDFMaterial _S999 = _S918.material;
                    float3  _S1000 = lightBSDF_0((&ray_2)->unit_direction, &_S998, _S919.smooth_n, _S978.geometry_n, &_S999, _S994, _S995, _S997, surface_12.random_state);
                    lit_0 = _S1000;
                }
            }
            else
            {
                lit_0 = _S736;
            }
            light_3 = _S987;
        }
        else
        {
            light_3 = _S976;
            lit_0 = _S736;
        }
        bool _S1001;
        bool viewed_1;
        bool refracted_4;
        bool wrong_side_0;
        bool _S1002;
        float density_4;
        if(_S961)
        {
            bool _S1003 = !_S917;
            if(_S1003)
            {
                return _S737;
            }
            float3  throughput_7 = throughput_5 * make_float3 (geometry_density_0);
            float density_5 = density_2 * geometry_density_0;
            if(_S969)
            {
                _S1001 = _S742 == 1U;
            }
            else
            {
                _S1001 = false;
            }
            if(_S1001)
            {
                return Shift_x24init_0(throughput_7 * emission_1 / make_float3 (r_1->jac), density_5 / r_1->jac);
            }
            if(_S969)
            {
                viewed_1 = _S742 == 0U;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                bool _S1004 = !nee_0;
                if(_S1004)
                {
                    passes_0 = true;
                }
                else
                {
                    float _S1005 = rgb_to_greyscale(light_3.radiance);
                    passes_0 = !(_S1005 > 0.0f);
                }
                if(passes_0)
                {
                    return _S737;
                }
                return Shift_x24init_0(throughput_7 * lit_0 / make_float3 (r_1->jac), density_5 / r_1->jac);
            }
            if(_S969)
            {
                refracted_4 = _S742 == 4U;
            }
            else
            {
                refracted_4 = false;
            }
            if(refracted_4)
            {
                bool _S1006 = !nee_0;
                if(_S1006)
                {
                    return _S737;
                }
                float _S1007 = environmentPdf_0(r_1->dir);
                float3  _S1008 = skyBSDF((&ray_2)->unit_direction, r_1->dir, surface_12, _S921, is_inside_6, _S1007, surface_12.random_state);
                return Shift_x24init_0(throughput_7 * _S1008 * r_1->radiance / make_float3 (r_1->jac), density_5 / r_1->jac);
            }
            uint _S1009 = extractBits_0(_S738, 21U, 1U);
            bool _S1010 = nee_0 != (_S1009 == 1U);
            if(_S1010)
            {
                return _S737;
            }
            throughput_6 = throughput_7;
            density_4 = density_5;
        }
        else
        {
            if(replay_0)
            {
                _S1001 = _S962;
            }
            else
            {
                _S1001 = false;
            }
            if(_S1001)
            {
                bool _S1011 = !scatter_2;
                if(_S1011)
                {
                    viewed_1 = true;
                }
                else
                {
                    bool _S1012 = _S741 != 1U;
                    if(_S1012)
                    {
                        viewed_1 = _S741 != 3U;
                    }
                    else
                    {
                        viewed_1 = false;
                    }
                }
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                bool _S1013 = _S741 == 2U;
                if(_S1013)
                {
                    passes_0 = nee_0;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S917;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S742 == 4U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    uint _S1014 = stream(_S766, b_3 + 448U);
                    FKRay _S1015 = ray_2;
                    FKSurface _S1016 = surface_12;
                    SkySample _S1017 = sampleSky_0(&_S1015, &_S1016, _S921, is_inside_6, _S1014, surface_12.random_state);
                    return Shift_x24init_0(throughput_5 * _S1017.color, 1.0f);
                }
                if(_S1013)
                {
                    passes_0 = nee_0;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S917;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float _S1018 = rgb_to_greyscale(light_3.radiance);
                    bool _S1019 = !(_S1018 > 0.0f);
                    if(_S1019)
                    {
                        return _S737;
                    }
                    return Shift_x24init_0(throughput_5 * lit_0, 1.0f);
                }
                if(_S753)
                {
                    passes_0 = _S742 == 2U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S885;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    return Shift_x24init_0(throughput_5 * emission_1, 1.0f);
                }
                if(_S753)
                {
                    passes_0 = _S742 == 1U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = scatter_2;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S917;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    return Shift_x24init_0(throughput_5 * emission_1, 1.0f);
                }
                return _S737;
            }
            else
            {
                if(_S938)
                {
                    refracted_4 = scatter_2;
                }
                else
                {
                    refracted_4 = false;
                }
                if(refracted_4)
                {
                    bool _S1020 = b_3 > 0U;
                    if(_S1020)
                    {
                        Reservoir candidate_4 = chain_0;
                        if(_S952)
                        {
                            float3  _S1021 = safeDivide(throughput_5 * emission_1, chain_throughput_0);
                            (&candidate_4)->radiance = _S1021;
                        }
                        else
                        {
                            if(_S917)
                            {
                                candidate_4 = here_0;
                            }
                        }
                        float3  _S1022 = throughput_5 * emission_1;
                        Reservoir _S1023 = withEnd(candidate_4, 1U, b_3, _S1022);
                        offer(sel_1, _S1023, _S1022 * make_float3 (scale_1) / make_float3 (density_2));
                    }
                    else
                    {
                        float3  _S1024 = throughput_5 * emission_1;
                        float3  _S1025 = sel_1->glow + _S1024;
                        sel_1->glow = _S1025;
                    }
                    if(nee_0)
                    {
                        float3  _S1026 = throughput_5 * lit_0;
                        Reservoir candidate_5 = chain_0;
                        if(_S952)
                        {
                            float3  _S1027 = safeDivide(_S1026, chain_throughput_0);
                            (&candidate_5)->radiance = _S1027;
                        }
                        else
                        {
                            if(_S917)
                            {
                                candidate_5 = here_0;
                                uint _S1028 = insertBits_0((&candidate_5)->path, 1U, 21U, 1U);
                                (&candidate_5)->path = _S1028;
                                (&candidate_5)->dir = light_3.dir;
                                (&candidate_5)->radiance = light_3.radiance;
                            }
                            else
                            {
                                uint _S1029 = insertBits_0(0U, b_3 + 1U, 5U, 5U);
                                uint _S1030 = insertBits_0(_S1029, 2U, 10U, 2U);
                                (&candidate_5)->path = _S1030;
                            }
                        }
                        Reservoir _S1031 = withEnd(candidate_5, 0U, b_3, _S1026);
                        offer(sel_1, _S1031, _S1026 * make_float3 (scale_1) / make_float3 (density_2));
                    }
                    if(nee_0)
                    {
                        if(_S928)
                        {
                            wrong_side_0 = false;
                        }
                        else
                        {
                            bool _S1032 = environmentMapped_0();
                            wrong_side_0 = _S1032;
                        }
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        uint _S1033 = (fcptMaxBounces());
                        _S1002 = b_3 < _S1033;
                    }
                    else
                    {
                        _S1002 = false;
                    }
                    if(_S1002)
                    {
                        uint _S1034 = stream(_S766, b_3 + 448U);
                        FKRay _S1035 = ray_2;
                        FKSurface _S1036 = surface_12;
                        SkySample _S1037 = sampleSky_0(&_S1035, &_S1036, _S921, is_inside_6, _S1034, surface_12.random_state);
                        float3  _S1038 = throughput_5 * _S1037.color;
                        Reservoir candidate_6 = chain_0;
                        if(_S952)
                        {
                            float3  _S1039 = safeDivide(_S1038, chain_throughput_0);
                            (&candidate_6)->radiance = _S1039;
                        }
                        else
                        {
                            if(_S917)
                            {
                                candidate_6 = here_0;
                                uint _S1040 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S1040;
                                (&candidate_6)->dir = _S1037.dir;
                                (&candidate_6)->radiance = _S1037.radiance;
                            }
                            else
                            {
                                uint _S1041 = insertBits_0(0U, b_3 + 1U, 5U, 5U);
                                uint _S1042 = insertBits_0(_S1041, 2U, 10U, 2U);
                                (&candidate_6)->path = _S1042;
                            }
                        }
                        Reservoir _S1043 = withEnd(candidate_6, 4U, b_3, _S1038);
                        offer(sel_1, _S1043, _S1038 * make_float3 (scale_1) / make_float3 (density_2));
                    }
                }
            }
            throughput_6 = throughput_5;
            density_4 = density_2;
        }
        if(scatter_2)
        {
            uint _S1044 = (fcptMaxBounces());
            _S1001 = b_3 <= _S1044;
        }
        else
        {
            _S1001 = false;
        }
        bool _S1045;
        bool _S1046;
        bool _S1047;
        bool straight_0;
        bool _S1048;
        bool _S1049;
        bool _S1050;
        bool _S1051;
        bool _S1052;
        bool _S1053;
        bool _S1054;
        bool _S1055;
        bool _S1056;
        bool _S1057;
        bool _S1058;
        bool _S1059;
        bool _S1060;
        bool _S1061;
        bool _S1062;
        bool _S1063;
        bool _S1064;
        bool _S1065;
        float density_6;
        float sky_pdf_2;
        float spread_3;
        uint b_6;
        float3  throughput_8;
        float3  throughput_9;
        float3  throughput_10;
        if(_S1001)
        {
            if(replay_0)
            {
                viewed_1 = _S962;
            }
            else
            {
                viewed_1 = false;
            }
            uint _S1066 = extractBits_0(_S738, 15U, 3U);
            uint _S1067 = extractBits_0(_S738, 18U, 3U);
            uint _S1068 = _slang_select(_S961, _S1067,_S1066);
            float3  _S1069 = r_1->dir;
            bool refracted_5 = _S1068 == 1U;
            SampleBSDF _S1070 = SampleBSDF_x24init_0(_S736, _S736, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_5 = _S1070;
            float3  reconnection_1;
            if(viewed_1)
            {
                uint _S1071 = extractBits_0(_S738, 22U, 1U);
                bool _S1072 = is_inside_6 != (_S1071 == 1U);
                if(_S1072)
                {
                    return _S737;
                }
                bool _S1073 = _S741 == 1U;
                if(_S1073)
                {
                    float3  _S1074 = (fcptHitPosition((_S755)));
                    throughput_8 = _S1074;
                }
                else
                {
                    throughput_8 = reconnection_0;
                }
                if(refracted_5)
                {
                    refracted_4 = true;
                }
                else
                {
                    BSDFMaterial _S1075 = _S918.material;
                    bool _S1076 = isTranslucent_0(&_S1075);
                    if(_S1076)
                    {
                        refracted_4 = _S1068 == 0U;
                    }
                    else
                    {
                        refracted_4 = false;
                    }
                    if(refracted_4)
                    {
                        float3  _S1077 = throughput_8 - (&ray_2)->origin;
                        float3  _S1078 = _slang_select(_S1073, _S1077,_S1069);
                        wrong_side_0 = (dot_0(_S919.smooth_n, _S1078) * _S920) < 0.0f;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    refracted_4 = wrong_side_0;
                }
                if(_S1073)
                {
                    float3  _S1079 = (&ray_2)->origin;
                    FKSurface _S1080 = surface_12;
                    float3  _S1081 = - _S919.smooth_n;
                    bool _S1082 = is_inside_6 != refracted_4;
                    float3  _S1083 = _slang_select(_S1082, _S1081,_S919.smooth_n);
                    float3  _S1084 = throughput_8 - (_S1079 + make_float3 (_S1080.geometry_offset) * _S1083);
                    float3  _S1085 = ((((_S1084)) * make_float3(rnorm3df(((_S1084)).x, ((_S1084)).y, ((_S1084)).z))));
                    reconnection_1 = _S1085;
                }
                else
                {
                    reconnection_1 = _S1069;
                }
                if(_S928)
                {
                    wrong_side_0 = false;
                }
                else
                {
                    bool _S1086 = wrongSide_0(is_inside_6, refracted_4, reconnection_1, surface_12.geometry_n);
                    wrong_side_0 = _S1086;
                }
                if(wrong_side_0)
                {
                    return _S737;
                }
                float3  _S1087 = throughput_8;
                throughput_8 = reconnection_1;
                b_6 = _S1068;
                wrong_side_0 = false;
                reconnection_1 = _S1087;
            }
            else
            {
                bool _S1088 = !_S961;
                if(_S1088)
                {
                    SampleBSDF bsdf_sampled_0;
                    SampleBSDF _S1089;
                    if(_S928)
                    {
                        SampleBSDF _S1090 = (fcptSampleHair((surface_12.hair), (_S918.material.albedo), (_S918.material.specular_tint), ((&ray_2)->unit_direction), (surface_12.random_state)));
                        _S1089 = _S1090;
                    }
                    else
                    {
                        SampleBSDF _S1091 = sampleBSDF((&ray_2)->unit_direction, _S919.smooth_n, _S918.material, _S921.x, _S921.y, surface_12.random_state, make_float2 (0.0f));
                        _S1089 = _S1091;
                    }
                    bsdf_sampled_0 = _S1089;
                    if(_S928)
                    {
                        refracted_4 = !(((&bsdf_sampled_0)->pdf) > 0.0f);
                    }
                    else
                    {
                        refracted_4 = false;
                    }
                    if(refracted_4)
                    {
                        if(replay_0)
                        {
                            return _S737;
                        }
                        break;
                    }
                    if(_S928)
                    {
                        wrong_side_0 = false;
                    }
                    else
                    {
                        bool _S1092 = wrongSide_0(is_inside_6, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, surface_12.geometry_n);
                        wrong_side_0 = _S1092;
                    }
                    if(wrong_side_0)
                    {
                        _S1002 = (_S918.material.transmission) > 0.0f;
                    }
                    else
                    {
                        _S1002 = false;
                    }
                    if(_S1002)
                    {
                        SampleBSDF _S1093 = sampleBSDF((&bsdf_sampled_0)->unit_direction, surface_12.geometry_n, _S918.material, _S921.x, _S921.y, (&bsdf_sampled_0)->random_state, make_float2 (0.0f));
                        (&bsdf_sampled_0)->unit_direction = _S1093.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S1093.refracted;
                        (&bsdf_sampled_0)->throughput = _S1093.throughput;
                        (&bsdf_sampled_0)->lobe = _S1093.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S1094 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, surface_12.geometry_n)) * surface_12.geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S1094;
                        }
                    }
                    uint _S1095 = (&bsdf_sampled_0)->lobe;
                    float3  _S1096 = (&bsdf_sampled_0)->unit_direction;
                    bool _S1097 = (&bsdf_sampled_0)->refracted;
                    lobe_5 = bsdf_sampled_0;
                    float _S1098 = (&bsdf_sampled_0)->pdf;
                    float _S1099 = _slang_select(wrong_side_0, 0.0f,_S1098);
                    (&lobe_5)->pdf = _S1099;
                    throughput_8 = _S1096;
                    b_6 = _S1095;
                    refracted_4 = _S1097;
                }
                else
                {
                    throughput_8 = _S1069;
                    b_6 = _S1068;
                    wrong_side_0 = false;
                    refracted_4 = refracted_5;
                }
                reconnection_1 = reconnection_0;
            }
            if(viewed_1)
            {
                _S1002 = true;
            }
            else
            {
                _S1002 = _S961;
            }
            float3  chain_throughput_1;
            if(_S1002)
            {
                if(_S928)
                {
                    SampleBSDF _S1100 = (fcptConnectHair((surface_12.hair), (_S918.material.albedo), (_S918.material.specular_tint), ((&ray_2)->unit_direction), (throughput_8)));
                    lobe_5 = _S1100;
                }
                else
                {
                    float3  _S1101 = (&ray_2)->unit_direction;
                    float _S1102 = sign_0(_S920);
                    float3  _S1103 = _S919.smooth_n * make_float3 (_S1102);
                    float _S1104 = dot_0(_S1103, throughput_8);
                    float _S1105 = _S918.material.roughness;
                    float _S1106 = _S1105 * _S1105;
                    AnisotropicFrame _S1107 = anisotropicFrame(_S918.material, _S1103);
                    float3  _S1108 = negate_0(_S1101);
                    SheenProfile _S1109 = sheenProfile(_S1108, _S1103, _S918.material);
                    float3  _S1110 = reflectedHalf(_S1101, throughput_8);
                    bool _S1111 = b_6 == 1U;
                    if(_S1111)
                    {
                        float3  _S1112 = refractedHalf(_S1101, throughput_8, _S919.smooth_n, _S921.x, _S921.y);
                        throughput_9 = _S1112;
                    }
                    else
                    {
                        throughput_9 = _S1110;
                    }
                    bool _S1113 = b_6 == 0U;
                    if(_S1113)
                    {
                        float3  _S1114 = sampledHalf(_S1101, _S919.smooth_n, _S918.material, surface_12.random_state, _S1107);
                        throughput_10 = _S1114;
                    }
                    else
                    {
                        throughput_10 = throughput_9;
                    }
                    float3  _S1115 = negate_0(_S1101);
                    float _S1116 = _S921.x;
                    float _S1117 = _S921.y;
                    BSDFLobes _S1118 = bsdfLobes(_S1101, _S1115, _S1103, throughput_10, _S918.material, _S1116, _S1117, _S1107, _S1109);
                    BSDFLobes lobe_terms_1 = _S1118;
                    float _S1119 = translucentShare(_S918.material);
                    (&lobe_terms_1)->translucent_share = _S1119;
                    switch(b_6)
                    {
                    case 0U:
                        {
                            float _S1120 = diffusePDF(_S1104, 0.0f, (F32_abs((_S920))), _S1106, lobe_terms_1, _S1116, _S1117);
                            float3  _S1121 = diffuseBSDF(throughput_8, _S1103, _S1106, _S918.material, lobe_terms_1);
                            density_6 = _S1120;
                            chain_throughput_1 = _S1121;
                            break;
                        }
                    case 1U:
                        {
                            float _S1122 = refractPDF(_S1104, dot_0(throughput_8, throughput_10), (F32_abs((_S920))), _S1106, lobe_terms_1, _S1116, _S1117);
                            float3  _S1123 = refractBSDF(throughput_8, _S1103, _S1106, _S918.material, lobe_terms_1);
                            density_6 = _S1122;
                            chain_throughput_1 = _S1123;
                            break;
                        }
                    case 4U:
                        {
                            float _S1124 = sheenVelvetPDF(_S1104, 0.0f, (F32_abs((_S920))), _S1106, lobe_terms_1, _S1116, _S1117);
                            float3  _S1125 = sheenVelvetBSDF(throughput_8, _S1103, _S1106, _S918.material, lobe_terms_1);
                            density_6 = _S1124;
                            chain_throughput_1 = _S1125;
                            break;
                        }
                    default:
                        {
                            float _S1126 = reflectPDF(_S1104, 0.0f, (F32_abs((_S920))), _S1106, lobe_terms_1, _S1116, _S1117);
                            float3  _S1127 = reflectBSDF(throughput_8, _S1103, _S1106, _S918.material, lobe_terms_1);
                            density_6 = _S1126;
                            chain_throughput_1 = _S1127;
                            break;
                        }
                    }
                    bool _S1128 = density_6 > 0.0f;
                    if(_S1128)
                    {
                        SampleBSDF _S1129 = SampleBSDF_x24init_0(throughput_8, chain_throughput_1, surface_12.random_state, _S1111, b_6, density_6);
                        lobe_5 = _S1129;
                    }
                }
            }
            bool _S1130 = b_6 == 0U;
            if(_S1130)
            {
                _S1045 = true;
            }
            else
            {
                _S1045 = b_6 == 4U;
            }
            if(_S928)
            {
                _S1046 = false;
            }
            else
            {
                bool _S1131 = !_S1045;
                if(_S1131)
                {
                    bool _S1132 = (_S918.material.roughness) == 0.0f;
                    if(_S1132)
                    {
                        _S1046 = true;
                    }
                    else
                    {
                        bool _S1133 = b_6 == 1U;
                        if(_S1133)
                        {
                            _S1046 = (_S921.x) == (_S921.y);
                        }
                        else
                        {
                            _S1046 = false;
                        }
                    }
                }
                else
                {
                    _S1046 = false;
                }
            }
            bool _S1134 = !_S928;
            if(_S1134)
            {
                _S1047 = b_6 == 1U;
            }
            else
            {
                _S1047 = false;
            }
            if(_S1047)
            {
                straight_0 = (_S918.material.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_0)
            {
                _S1048 = _S1134;
            }
            else
            {
                _S1048 = false;
            }
            if(_S1048)
            {
                _S1049 = b_6 == 1U;
            }
            else
            {
                _S1049 = false;
            }
            if(_S1049)
            {
                _S1050 = (_S921.x) == (_S921.y);
            }
            else
            {
                _S1050 = false;
            }
            BSDFMaterial _S1135 = _S918.material;
            bool _S1136 = isTranslucent_0(&_S1135);
            if(_S1136)
            {
                _S1051 = _S1130;
            }
            else
            {
                _S1051 = false;
            }
            if(_S1051)
            {
                _S1052 = (dot_0(throughput_8, surface_12.geometry_n)) < 0.0f;
            }
            else
            {
                _S1052 = false;
            }
            if(nee_0)
            {
                _S1053 = !_S1046;
            }
            else
            {
                _S1053 = false;
            }
            if(_S1053)
            {
                _S1054 = !wrong_side_0;
            }
            else
            {
                _S1054 = false;
            }
            if(_S1054)
            {
                float _S1137 = (&lobe_5)->pdf;
                float3  _S1138 = (&ray_2)->origin;
                float3  _S1139 = _slang_select(_S933, _S736,_S919.smooth_n);
                float3  _S1140 = (&ray_2)->origin;
                FKSurface _S1141 = surface_12;
                float3  _S1142 = - _S919.smooth_n;
                float3  _S1143 = _slang_select(_S1052, _S1142,_S919.smooth_n);
                NEEVertex _S1144 = NEEVertex_x24init_0(false, _S1137, _S1138, _S1139, _S1140 + make_float3 (_S1141.geometry_offset) * _S1143);
                nee_vertex_0 = _S1144;
            }
            else
            {
                if(_S928)
                {
                    _S1055 = true;
                }
                else
                {
                    bool _S1145 = b_6 != 1U;
                    if(_S1145)
                    {
                        _S1055 = true;
                    }
                    else
                    {
                        _S1055 = (_S921.x) != (_S921.y);
                    }
                }
                if(_S1055)
                {
                    (&nee_vertex_0)->none = true;
                }
            }
            bool _S1146 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1146)
            {
                if(_S1045)
                {
                    _S1055 = true;
                }
                else
                {
                    _S1055 = ((&lobe_5)->pdf * (&prev_0)->cos / ((&hit_1)->distance * (&hit_1)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S1055 = false;
            }
            bool _S1147 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1147)
            {
                if(_S1045)
                {
                    _S1056 = true;
                }
                else
                {
                    _S1056 = (_S918.material.roughness) >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1056 = false;
            }
            if(_S961)
            {
                bool _S1148 = !_S1055;
                if(_S1148)
                {
                    return _S737;
                }
                bool _S1149 = _S742 != 1U;
                if(_S1149)
                {
                    _S1057 = _S742 != 2U;
                }
                else
                {
                    _S1057 = false;
                }
                if(_S1057)
                {
                    if(_S969)
                    {
                        passes_0 = _S750;
                    }
                    else
                    {
                        passes_0 = false;
                    }
                    if(passes_0)
                    {
                        float _S1150 = (&lobe_5)->pdf;
                        float _S1151 = _slang_select(nee_0, _S1150,0.0f);
                        float _S1152 = escapeWeight_0(_S1151, _S1069);
                        density_6 = _S1152;
                    }
                    else
                    {
                        density_6 = 1.0f;
                    }
                    return Shift_x24init_0(throughput_6 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf)) * r_1->radiance * make_float3 (density_6) / make_float3 (r_1->jac), density_4 * (&lobe_5)->pdf / r_1->jac);
                }
                float3  _S1153 = throughput_6 * make_float3 ((&lobe_5)->pdf);
                float _S1154 = density_4 * (&lobe_5)->pdf;
                throughput_9 = _S1153;
                density_6 = _S1154;
            }
            else
            {
                throughput_9 = throughput_6;
                density_6 = density_4;
            }
            uint _S1155 = (fcptLayers((hit_1)));
            bool _S1156 = _S1155 > 1U;
            if(_S1156)
            {
                _S1057 = (b_6 == 1U) != passes_0;
            }
            else
            {
                _S1057 = false;
            }
            if(viewed_1)
            {
                _S1058 = _S1057;
            }
            else
            {
                _S1058 = false;
            }
            if(_S1058)
            {
                return _S737;
            }
            if(replay_0)
            {
                _S1059 = b_3 <= _S754;
            }
            else
            {
                _S1059 = false;
            }
            if(_S1059)
            {
                _S1060 = _S917;
            }
            else
            {
                _S1060 = false;
            }
            if(_S1060)
            {
                _S1061 = _S1055;
            }
            else
            {
                _S1061 = false;
            }
            if(_S1061)
            {
                _S1062 = true;
            }
            else
            {
                if(viewed_1)
                {
                    _S1062 = !_S1056;
                }
                else
                {
                    _S1062 = false;
                }
            }
            if(_S1062)
            {
                return _S737;
            }
            if(viewed_1)
            {
                float3  _S1157 = throughput_9 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf));
                float _S1158 = (&lobe_5)->pdf;
                throughput_10 = _S1157;
                sky_pdf_2 = _S1158;
            }
            else
            {
                float3  _S1159 = throughput_9 * max_0((&lobe_5)->throughput, _S736);
                throughput_10 = _S1159;
                sky_pdf_2 = density_6;
            }
            if(_S938)
            {
                _S1063 = !_S952;
            }
            else
            {
                _S1063 = false;
            }
            if(_S1063)
            {
                _S1064 = _S917;
            }
            else
            {
                _S1064 = false;
            }
            if(_S1064)
            {
                _S1065 = _S1055;
            }
            else
            {
                _S1065 = false;
            }
            if(_S1065)
            {
                chain_0 = here_0;
                uint _S1160 = insertBits_0((&chain_0)->path, b_6, 18U, 3U);
                uint _S1161 = _slang_select(nee_0, 1U,0U);
                uint _S1162 = insertBits_0(_S1160, _S1161, 21U, 1U);
                (&chain_0)->path = _S1162;
                float _S1163 = (&chain_0)->jac * (&lobe_5)->pdf;
                (&chain_0)->jac = _S1163;
                (&chain_0)->dir = throughput_8;
                chain_throughput_1 = throughput_10;
            }
            else
            {
                chain_throughput_1 = chain_throughput_0;
            }
            FKSurface _S1164 = surface_12;
            Vertex _S1165 = Vertex_x24init_0(_S1056, b_6, (&lobe_5)->pdf, (F32_abs((dot_0(surface_12.geometry_n, throughput_8)))), is_inside_6);
            prev_0 = _S1165;
            float _S1166 = (&lobe_5)->pdf;
            bool _S1167 = b_6 == 1U;
            bool _S1168;
            if(_S1167)
            {
                _S1168 = (_S921.x) == (_S921.y);
            }
            else
            {
                _S1168 = false;
            }
            float sky_pdf_3 = _slang_select(_S1168, sky_pdf_0,_S1166);
            float _S1169 = _slang_select(_S928, 0.0f,sky_pdf_3);
            float _S1170 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_5)->pdf))))), (3.14159274101257324f)));
            bool _S1171 = !_S1046;
            float _S1172 = _slang_select(_S1171, _S1170,0.0f);
            float _S1173 = spread_0 + _S1172;
            bool _S1174;
            if(refracted_4)
            {
                _S1174 = !_S1052;
            }
            else
            {
                _S1174 = false;
            }
            bool is_inside_7;
            if(_S1174)
            {
                bool _S1175 = !is_inside_6;
                is_inside_7 = _S1175;
            }
            else
            {
                is_inside_7 = is_inside_6;
            }
            FKSurface _S1176 = surface_12;
            bool _S1177 = boundsVolume_0(&_S1176);
            bool _S1178;
            if(_S1177)
            {
                _S1178 = !_S1057;
            }
            else
            {
                _S1178 = false;
            }
            if(_S1178)
            {
                FKSurface faced_2 = surface_12;
                float3  _S1179 = - _S1164.geometry_n;
                float3  _S1180 = _slang_select(turned_1, _S1179,_S1164.geometry_n);
                (&faced_2)->geometry_n = _S1180;
                FKMedium _S1181 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S1182 = (fcptOutsideMedium((hit_1)));
                FKSurface _S1183 = faced_2;
                FKMedium _S1184 = _S1181;
                FKMedium _S1185 = _S1182;
                MediumSides _S1186 = mediumSides_0(&_S1183, &_S1184, filling_2, (&ray_2)->unit_direction, &_S1185);
                bool _S1187 = ((dot_0(throughput_8, _S1164.geometry_n)) > 0.0f) == ((dot_0(_S1164.geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S1188 = _slang_select(_S1187, _S1186.front.scatter,_S1186.behind.scatter);
                scatter_in_0 = _S1188;
                float3  _S1189 = _slang_select(_S1187, _S1186.front.extinction,_S1186.behind.extinction);
                extinction_in_0 = _S1189;
                float _S1190 = _slang_select(_S1187, _S1186.front.g,_S1186.behind.g);
                g_in_0 = _S1190;
                uint _S1191 = _S1186.fillings.x;
                uint _S1192 = _S1186.fillings.y;
                uint _S1193 = _slang_select(_S1187, _S1192,_S1191);
                bool _S1194 = (fcptVaryingUsed());
                uint _S1195 = _slang_select(_S1194, _S1193,4294967295U);
                filling_2 = _S1195;
            }
            (&ray_2)->unit_direction = throughput_8;
            bool _S1196 = !_S1057;
            if(_S1196)
            {
                FKSurface _S1197 = surface_12;
                float _S1198 = _slang_select(straight_0, 0.0f,_S1197.geometry_offset);
                float3  _S1199 = - _S919.smooth_n;
                bool _S1200 = is_inside_7 != _S1052;
                float3  _S1201 = _slang_select(_S1200, _S1199,_S919.smooth_n);
                float3  _S1202 = (&ray_2)->origin + make_float3 (_S1198) * _S1201;
                (&ray_2)->origin = _S1202;
            }
            throughput_9 = throughput_10;
            chain_throughput_0 = chain_throughput_1;
            density_6 = sky_pdf_2;
            passes_0 = _S1057;
            viewed_1 = _S1050;
            sky_pdf_2 = _S1169;
            spread_3 = _S1173;
            reconnection_0 = reconnection_1;
            is_inside_5 = is_inside_7;
        }
        else
        {
            (&prev_0)->rough = false;
            (&prev_0)->pdf = 0.0f;
            throughput_9 = throughput_6;
            density_6 = density_4;
            passes_0 = false;
            viewed_1 = viewed_0;
            sky_pdf_2 = 0.0f;
            spread_3 = spread_0;
            straight_0 = false;
            is_inside_5 = is_inside_6;
        }
        uint _S1203 = (fcptMaxBounces());
        bool _S1204 = b_3 >= _S1203;
        if(_S1204)
        {
            if(nee_0)
            {
                refracted_4 = true;
            }
            else
            {
                refracted_4 = !scatter_2;
            }
            if(refracted_4)
            {
                wrong_side_0 = true;
            }
            else
            {
                uint _S1205 = (fcptMaxBounces());
                wrong_side_0 = b_3 > _S1205;
            }
            refracted_4 = wrong_side_0;
        }
        else
        {
            refracted_4 = false;
        }
        if(replay_0)
        {
            wrong_side_0 = refracted_4;
        }
        else
        {
            wrong_side_0 = false;
        }
        if(wrong_side_0)
        {
            return _S737;
        }
        float density_7;
        if(_S938)
        {
            if(_S885)
            {
                float3  _S1206 = throughput_9 * emission_1;
                Reservoir candidate_7 = chain_0;
                uint _S1207 = extractBits_0((&chain_0)->path, 10U, 2U);
                bool _S1208 = _S1207 == 1U;
                if(_S1208)
                {
                    float3  _S1209 = safeDivide(_S1206, chain_throughput_0);
                    (&candidate_7)->radiance = _S1209;
                }
                Reservoir _S1210 = withEnd(candidate_7, 2U, b_3, _S1206);
                offer(sel_1, _S1210, _S1206 * make_float3 (scale_1) / make_float3 (density_6));
            }
            if(_S885)
            {
                _S1002 = true;
            }
            else
            {
                _S1002 = scatter_2;
            }
            if(_S1002)
            {
                float _S1211 = survivalProbability(throughput_9, density_6);
                density_7 = _S1211;
            }
            else
            {
                density_7 = 1.0f;
            }
            uint _S1212 = stream(_S766, b_3 + 128U);
            Random _S1213 = pcg(_S1212);
            bool _S1214 = density_7 < (_S1213.value);
            if(_S1214)
            {
                _S1045 = true;
            }
            else
            {
                _S1045 = refracted_4;
            }
            if(_S1045)
            {
                break;
            }
            float _S1215 = density_6 * density_7;
            density_7 = _S1215;
        }
        else
        {
            density_7 = density_6;
        }
        uint _S1216 = layer_0 ^ 1U;
        uint _S1217 = _slang_select(passes_0, _S1216,0U);
        if(passes_0)
        {
            (&prev_0)->rough = false;
            (&hit_1)->distance = 0.0f;
            b_6 = b_3;
            viewed_0 = viewed_1;
            throughput_2 = throughput_9;
            density_2 = density_7;
            sky_pdf_0 = sky_pdf_2;
            spread_0 = spread_3;
            uint _S1218 = b_6 + 1U;
            b_3 = _S1218;
            layer_0 = _S1217;
            continue;
        }
        FKRay _S1219 = ray_2;
        float _S1220 = distance_3(reconnection_0, (&ray_2)->origin) * 1.0010000467300415f;
        if(replay_0)
        {
            _S1002 = _S962;
        }
        else
        {
            _S1002 = false;
        }
        if(_S1002)
        {
            _S1045 = _S741 == 1U;
        }
        else
        {
            _S1045 = false;
        }
        float _S1221 = _slang_select(_S1045, _S1220,4.294967296e+09f);
        bool _S1222 = !_S928;
        if(straight_0)
        {
            _S1046 = true;
        }
        else
        {
            _S1046 = _S928;
        }
        FKHit _S1223;
        if(_S1046)
        {
            _S1223 = hit_1;
        }
        else
        {
            _S1223 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
        }
        FKHit _S1224 = (fcptTraverseInstanceBVH((_S1219), (_S891), (_S1221), (_S1222), (_S1223), (viewed_1)));
        hit_1 = _S1224;
        if(replay_0)
        {
            _S1047 = _S962;
        }
        else
        {
            _S1047 = false;
        }
        if(_S1047)
        {
            _S1048 = _S741 == 1U;
        }
        else
        {
            _S1048 = false;
        }
        if(_S1048)
        {
            _S1049 = ((&hit_1)->instance_index) == (_S755.instance_index);
        }
        else
        {
            _S1049 = false;
        }
        if(_S1049)
        {
            _S1050 = ((&hit_1)->triangle_index) == (_S755.triangle_index);
        }
        else
        {
            _S1050 = false;
        }
        if(_S1050)
        {
            (&hit_1)->uv = _S755.uv;
            float _S1225 = distance_3(reconnection_0, (&ray_2)->origin);
            (&hit_1)->distance = _S1225;
        }
        if(replay_0)
        {
            _S1051 = _S962;
        }
        else
        {
            _S1051 = false;
        }
        if(_S1051)
        {
            _S1052 = _S741 == 3U;
        }
        else
        {
            _S1052 = false;
        }
        if(_S1052)
        {
            _S1053 = ((&hit_1)->instance_index) != 4294967295U;
        }
        else
        {
            _S1053 = false;
        }
        if(_S1053)
        {
            return _S737;
        }
        Reservoir _S1226 = chain_0;
        uint _S1227 = filling_2;
        for(;;)
        {
            bool _S1228 = (fcptVaryingUsed());
            if(_S1228)
            {
                _S1054 = _S1227 != 4294967295U;
            }
            else
            {
                _S1054 = false;
            }
            float _S1229;
            if(_S1054)
            {
                float _S1230 = (fcptMajorant((_S1227)));
                _S1229 = _S1230;
            }
            else
            {
                _S1229 = (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f;
            }
            if(replay_0)
            {
                _S1055 = _S962;
            }
            else
            {
                _S1055 = false;
            }
            if(_S1055)
            {
                _S1056 = _S741 == 1U;
            }
            else
            {
                _S1056 = false;
            }
            if(_S1056)
            {
                _S1057 = _S1229 > 0.0f;
            }
            else
            {
                _S1057 = false;
            }
            if(_S1057)
            {
                ended_0 = _S737;
                sky_pdf_1 = sky_pdf_2;
                spread_1 = spread_3;
                width_3 = width_2;
                density_3 = density_7;
                throughput_10 = throughput_9;
                b_6 = b_3;
                _S1058 = true;
                break;
            }
            bool _S1231 = (&prev_0)->rough;
            if(_S1231)
            {
                _S1058 = !(_S1229 > 0.0f);
            }
            else
            {
                _S1058 = false;
            }
            (&prev_0)->rough = _S1058;
            uint _S1232 = b_3 + 320U;
            bool _S1233 = b_3 == 4294967295U;
            uint _S1234 = _slang_select(_S1233, 384U,_S1232);
            uint _S1235 = stream(_S766, _S1234);
            uint tracking_1 = _S1235;
            weight_1 = throughput_3;
            glowed_0 = _S736;
            b_6 = b_3;
            throughput_10 = throughput_9;
            density_3 = density_7;
            spread_1 = spread_3;
            width_3 = width_2;
            sky_pdf_1 = sky_pdf_2;
            for(;;)
            {
                if(((&hit_1)->instance_index) != 4294967295U)
                {
                }
                else
                {
                    _S735 = int(2);
                    break;
                }
                uint _S1236 = b_6 + 320U;
                bool _S1237 = b_6 == 4294967295U;
                uint _S1238 = _slang_select(_S1237, 384U,_S1236);
                uint _S1239 = stream(_S766, _S1238);
                Random _S1240 = pcg(_S1239);
                float _S1241 = - (F32_log((1.0f - _S1240.value))) / _S1229;
                if(_S1054)
                {
                    float3  _S1242 = (&ray_2)->origin;
                    float3  _S1243 = (&ray_2)->unit_direction;
                    float _S1244 = (&hit_1)->distance;
                    uint _S1245 = _slang_select(_S1237, 0U,b_6);
                    uint _S1246 = (&prev_0)->lobe;
                    uint _S1247 = _slang_select(_S1237, 3U,_S1246);
                    float _S1248 = (fcptTrackMedium((_S1227), (_S1242), (_S1243), (_S1244), (&tracking_1), (&weight_1), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1245), (_S1247), (_S1237)));
                    spread_2 = _S1248;
                }
                else
                {
                    spread_2 = _S1241;
                }
                bool _S1249 = !(spread_2 < ((&hit_1)->distance));
                if(_S1249)
                {
                    _S735 = int(2);
                    break;
                }
                if(_S1054)
                {
                    _S1059 = _S938;
                }
                else
                {
                    _S1059 = false;
                }
                if(_S1059)
                {
                    uint _S1250 = b_6 + 1U;
                    uint _S1251 = (fcptMaxBounces());
                    _S1060 = _S1250 <= _S1251;
                }
                else
                {
                    _S1060 = false;
                }
                if(_S1060)
                {
                    float3  _S1252 = throughput_10 * glowed_0 / make_float3 (density_3);
                    float3  _S1253 = sel_1->glow + _S1252;
                    sel_1->glow = _S1253;
                }
                else
                {
                }
                glowed_0 = _S736;
                uint b_7 = b_6 + 1U;
                uint _S1254 = (fcptMaxBounces());
                bool _S1255 = b_7 > _S1254;
                if(_S1255)
                {
                    _S735 = int(1);
                    ended_0 = _S737;
                    spread_2 = spread_1;
                    width_4 = width_3;
                    throughput_8 = throughput_10;
                    b_4 = b_7;
                    break;
                }
                float3  _S1256 = (&ray_2)->origin + make_float3 (spread_2) * (&ray_2)->unit_direction;
                (&ray_2)->origin = _S1256;
                float3  _S1257 = flightWeight_0(scatter_in_0, extinction_in_0, _S1229, spread_2, true);
                float3  _S1258 = weight_1;
                float3  _S1259 = _slang_select(_S1054, _S1258,_S1257);
                float3  throughput_11 = throughput_10 * _S1259;
                uint _S1260 = stream(_S766, b_7 + 320U);
                tracking_1 = _S1260;
                weight_1 = throughput_3;
                float width_6 = width_3 + spread_1 * spread_2;
                float _S1261 = spread_1 + 3.14159274101257324f;
                if(_S938)
                {
                    _S1061 = true;
                }
                else
                {
                    bool _S1262 = b_7 == _S754;
                    if(_S1262)
                    {
                        _S1061 = !_S1054;
                    }
                    else
                    {
                        _S1061 = false;
                    }
                }
                TreeSample light_4;
                if(_S1061)
                {
                    float3  _S1263 = (&ray_2)->origin;
                    float3  _S1264 = (&ray_2)->unit_direction;
                    float3  _S1265 = (&ray_2)->unit_direction;
                    uint _S1266 = stream(_S766, b_7 + 64U);
                    float3  _S1267 = extinction_in_0;
                    float3  _S1268 = extinction_in_0;
                    uint2  _S1269 = make_uint2 (_S1227);
                    float3  _S1270 = (&ray_2)->unit_direction;
                    uint _S1271 = arrivalLobe_0(b_7, (&prev_0)->lobe);
                    FKHit _S1272 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                    FKHit _S1273 = _S1272;
                    ShadowContext _S1274 = ShadowContext_x24init_0(_S1267, _S1268, _S1269, _S1270, b_7, _S1271, false, spread_2, width_6, &_S1273, false);
                    ShadowContext _S1275 = _S1274;
                    TreeSample _S1276 = sampleLightTree_0(_S1263, _S1264, _S1265, 0.0f, true, _S1266, &_S1275);
                    light_4 = _S1276;
                }
                else
                {
                    light_4 = _S976;
                }
                float _S1277 = phaseHG_0(g_in_0, dot_0((&ray_2)->unit_direction, light_4.dir));
                uint _S1278 = (fcptMaxBounces());
                bool _S1279 = b_7 < _S1278;
                if(_S1279)
                {
                    _S1062 = (light_4.density) > 0.0f;
                }
                else
                {
                    _S1062 = false;
                }
                float _S1280 = _slang_select(_S1062, _S1277,0.0f);
                float3  _S1281 = throughput_11 * light_4.radiance;
                float _S1282 = powerHeuristic(light_4.density, _S1280);
                float3  _S1283 = _S1281 * make_float3 (_S1277 * _S1282);
                float3  _S1284 = _slang_select(_S1061, _S1283,_S736);
                if(replay_0)
                {
                    _S1063 = b_7 == _S754;
                }
                else
                {
                    _S1063 = false;
                }
                if(_S1063)
                {
                    bool _S1285 = _S741 == 2U;
                    if(_S1285)
                    {
                        float _S1286 = rgb_to_greyscale(_S1284);
                        _S1064 = _S1286 > 0.0f;
                    }
                    else
                    {
                        _S1064 = false;
                    }
                    if(_S1064)
                    {
                        Shift _S1287 = Shift_x24init_0(_S1284, 1.0f);
                        _S735 = int(1);
                        ended_0 = _S1287;
                        spread_2 = _S1261;
                        width_4 = width_6;
                        throughput_8 = throughput_11;
                        b_4 = b_7;
                        break;
                    }
                    _S735 = int(1);
                    ended_0 = _S737;
                    spread_2 = _S1261;
                    width_4 = width_6;
                    throughput_8 = throughput_11;
                    b_4 = b_7;
                    break;
                }
                if(replay_0)
                {
                    uint _S1288 = (fcptMaxBounces());
                    _S1064 = b_7 >= _S1288;
                }
                else
                {
                    _S1064 = false;
                }
                if(_S1064)
                {
                    _S735 = int(1);
                    ended_0 = _S737;
                    spread_2 = _S1261;
                    width_4 = width_6;
                    throughput_8 = throughput_11;
                    b_4 = b_7;
                    break;
                }
                if(_S938)
                {
                    Reservoir candidate_8 = _S1226;
                    uint _S1289 = extractBits_0(_S1226.path, 10U, 2U);
                    bool _S1290 = _S1289 == 1U;
                    if(_S1290)
                    {
                        float3  _S1291 = safeDivide(_S1284, chain_throughput_0);
                        (&candidate_8)->radiance = _S1291;
                    }
                    else
                    {
                        uint _S1292 = insertBits_0(0U, b_7 + 1U, 5U, 5U);
                        uint _S1293 = insertBits_0(_S1292, 2U, 10U, 2U);
                        (&candidate_8)->path = _S1293;
                    }
                    Reservoir _S1294 = withEnd(candidate_8, 0U, b_7, _S1284);
                    offer(sel_1, _S1294, _S1284 * make_float3 (scale_1) / make_float3 (density_3));
                    float _S1295 = survivalProbability(throughput_11, density_3);
                    uint _S1296 = stream(_S766, b_7 + 128U);
                    Random _S1297 = pcg(_S1296);
                    bool _S1298 = _S1295 < (_S1297.value);
                    if(_S1298)
                    {
                        _S1065 = true;
                    }
                    else
                    {
                        uint _S1299 = (fcptMaxBounces());
                        _S1065 = b_7 >= _S1299;
                    }
                    if(_S1065)
                    {
                        _S735 = int(1);
                        ended_0 = _S737;
                        spread_2 = _S1261;
                        width_4 = width_6;
                        throughput_8 = throughput_11;
                        b_4 = b_7;
                        break;
                    }
                    float _S1300 = density_3 * _S1295;
                    density_3 = _S1300;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S1301 = stream(_S766, b_7);
                float3  _S1302 = samplePhase_0(g_in_0, (&ray_2)->unit_direction, _S1301, &phase_pdf_1);
                (&ray_2)->unit_direction = _S1302;
                NEEVertex _S1303 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_2)->origin, _S736, (&ray_2)->origin);
                nee_vertex_0 = _S1303;
                Vertex _S1304 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_5);
                prev_0 = _S1304;
                float _S1305 = (&prev_0)->pdf;
                FKRay _S1306 = ray_2;
                FKHit _S1307 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1308 = (fcptTraverseInstanceBVH((_S1306), (true), (4.294967296e+09f), (false), (_S1307), (false)));
                hit_1 = _S1308;
                b_6 = b_7;
                throughput_10 = throughput_11;
                spread_1 = _S1261;
                width_3 = width_6;
                sky_pdf_1 = _S1305;
            }
            if(_S735 != int(2))
            {
                spread_1 = spread_2;
                width_3 = width_4;
                throughput_10 = throughput_8;
                b_6 = b_4;
                _S1058 = true;
                break;
            }
            ended_0 = _S737;
            _S1058 = false;
            break;
        }
        if(_S1058)
        {
            return ended_0;
        }
        if(viewed_1)
        {
            _S1059 = b_6 == b_3;
        }
        else
        {
            _S1059 = false;
        }
        bool _S1309 = ((&hit_1)->instance_index) == 4294967295U;
        if(_S1309)
        {
            bool _S1310 = !(&nee_vertex_0)->none;
            float _S1311 = _slang_select(_S1310, sky_pdf_1,0.0f);
            float _S1312 = escapeWeight_0(_S1311, (&ray_2)->unit_direction);
            float3  _S1313 = environment_0((&ray_2)->unit_direction, b_6, (&prev_0)->lobe);
            float3  _S1314 = throughput_10 * _S1313;
            if(replay_0)
            {
                bool _S1315 = b_6 == _S754;
                if(_S1315)
                {
                    passes_0 = _S741 == 3U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    return Shift_x24init_0(_S1314 * make_float3 (_S1312) / make_float3 (r_1->jac), density_3 / r_1->jac);
                }
                if(_S753)
                {
                    passes_0 = _S750;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = b_6 == _S739;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !(&prev_0)->rough;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    return Shift_x24init_0(_S1314 * make_float3 (_S1312), 1.0f);
                }
                return _S737;
            }
            Reservoir candidate_9 = chain_0;
            uint _S1316 = extractBits_0((&chain_0)->path, 10U, 2U);
            bool _S1317 = _S1316 == 1U;
            if(_S1317)
            {
                uint _S1318 = extractBits_0((&chain_0)->path, 5U, 5U);
                bool _S1319 = _S1318 == b_6;
                float _S1320 = _slang_select(_S1319, 1.0f,_S1312);
                float3  _S1321 = safeDivide(_S1314 * make_float3 (_S1320), chain_throughput_0);
                (&candidate_9)->radiance = _S1321;
            }
            else
            {
                bool _S1322 = (&prev_0)->rough;
                if(_S1322)
                {
                    uint _S1323 = insertBits_0(0U, b_6 + 1U, 5U, 5U);
                    uint _S1324 = insertBits_0(_S1323, 3U, 10U, 2U);
                    uint _S1325 = insertBits_0(_S1324, (&prev_0)->lobe, 15U, 3U);
                    bool _S1326 = (&prev_0)->inside;
                    uint _S1327 = _slang_select(_S1326, 1U,0U);
                    uint _S1328 = insertBits_0(_S1325, _S1327, 22U, 1U);
                    (&candidate_9)->path = _S1328;
                    (&candidate_9)->jac = (&prev_0)->pdf;
                    (&candidate_9)->dir = (&ray_2)->unit_direction;
                }
            }
            float3  _S1329 = _S1314 * make_float3 (_S1312);
            Reservoir _S1330 = withEnd(candidate_9, 3U, b_6, _S1329);
            offer(sel_1, _S1330, _S1329 * make_float3 (scale_1) / make_float3 (density_3));
            break;
        }
        float3  _S1331 = (&ray_2)->origin + make_float3 ((&hit_1)->distance) * (&ray_2)->unit_direction;
        (&ray_2)->origin = _S1331;
        bool _S1332 = (fcptVaryingUsed());
        if(_S1332)
        {
            _S1060 = filling_2 != 4294967295U;
        }
        else
        {
            _S1060 = false;
        }
        if(_S1060)
        {
            if(_S938)
            {
                float3  _S1333 = throughput_10 * glowed_0 / make_float3 (density_3);
                float3  _S1334 = sel_1->glow + _S1333;
                sel_1->glow = _S1334;
            }
            float3  _S1335 = throughput_10 * weight_1;
            throughput_8 = _S1335;
        }
        else
        {
            float3  _S1336 = flightWeight_0(scatter_in_0, extinction_in_0, (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f, (&hit_1)->distance, false);
            float3  _S1337 = throughput_10 * _S1336;
            throughput_8 = _S1337;
        }
        float _S1338 = width_3 + spread_1 * (&hit_1)->distance;
        viewed_0 = _S1059;
        width_2 = _S1338;
        throughput_2 = throughput_8;
        density_2 = density_3;
        sky_pdf_0 = sky_pdf_1;
        spread_0 = spread_1;
        uint _S1218 = b_6 + 1U;
        b_3 = _S1218;
        layer_0 = _S1217;
    }
    return _S737;
}

__device__ static const FixedArray<float, 4>  HAIR_TILTS_0 = { {
    -2.0f, 1.0f, 4.0f, 0.0f
} };
__device__ static const FixedArray<float, 4>  HAIR_WIDTHS_0 = { {
    1.0f, 0.5f, 2.0f, 2.0f
} };
static __device__ float3  min_1(float3  x_17, float3  y_5)
{
    float3  result_9;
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
        *_slang_vector_get_element_ptr(&result_9, i_19) = (F32_min((_slang_vector_get_element(x_17, i_19)), (_slang_vector_get_element(y_5, i_19))));
        i_19 = i_19 + int(1);
    }
    return result_9;
}

static __device__ float3  clamp_1(float3  x_18, float3  minBound_1, float3  maxBound_1)
{
    return min_1(max_0(x_18, minBound_1), maxBound_1);
}

static __device__ float3  tan_0(float3  x_19)
{
    float3  result_10;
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
        *_slang_vector_get_element_ptr(&result_10, i_20) = (F32_tan((_slang_vector_get_element(x_19, i_20))));
        i_20 = i_20 + int(1);
    }
    return result_10;
}

static __device__ float3  acos_0(float3  x_20)
{
    float3  result_11;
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
        *_slang_vector_get_element_ptr(&result_11, i_21) = (F32_acos((_slang_vector_get_element(x_20, i_21))));
        i_21 = i_21 + int(1);
    }
    return result_11;
}

static __device__ float3  abs_0(float3  x_21)
{
    float3  result_12;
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
        *_slang_vector_get_element_ptr(&result_12, i_22) = (F32_abs((_slang_vector_get_element(x_21, i_22))));
        i_22 = i_22 + int(1);
    }
    return result_12;
}

__device__ Random normal_distribution(uint state_3)
{
    Random _S1339 = pcg(state_3);
    Random _S1340 = pcg(_S1339.state);
    float _S1341 = 6.28318548202514648f * _S1339.value;
    float _S1342 = (F32_sqrt((-2.0f * clamp_0((F32_log((_S1340.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S1340.state, _S1342 * (F32_cos((_S1341))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_4, float3  value_2)
{
    RandomSphere _S1343;
    (&_S1343)->state = state_4;
    (&_S1343)->value = value_2;
    return _S1343;
}

__device__ RandomSphere random_sphere(uint state_5)
{
    Random _S1344 = normal_distribution(state_5);
    Random _S1345 = normal_distribution(_S1344.state);
    Random _S1346 = normal_distribution(_S1345.state);
    float3  _S1347 = make_float3 (_S1344.value, _S1345.value, _S1346.value);
    float3  _S1348 = ((((_S1347)) * make_float3(rnorm3df(((_S1347)).x, ((_S1347)).y, ((_S1347)).z))));
    return RandomSphere_x24init_0(_S1346.state, _S1348);
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_13)
{
    float3  _S1349 = p1_0 - p0_0;
    float3  _S1350 = p2_0 - p0_0;
    float2  _S1351 = uv1_0 - uv0_0;
    float2  _S1352 = uv2_0 - uv0_0;
    float _S1353 = _S1351.x;
    float _S1354 = _S1352.y;
    float _S1355 = _S1351.y;
    float _S1356 = _S1352.x;
    float _S1357 = _S1353 * _S1354 - _S1355 * _S1356;
    float _S1358 = 1.0f / _S1357;
    float3  t_1 = (_S1349 * make_float3 (_S1354) - _S1350 * make_float3 (_S1355)) * make_float3 (_S1358);
    float3  _S1359 = (_S1350 * make_float3 (_S1353) - _S1349 * make_float3 (_S1356)) * make_float3 (_S1358);
    float3  _S1360 = t_1 - n_13 * make_float3 (dot_0(n_13, t_1));
    float3  _S1361 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_13);
    bool _S1362 = (dot_0(_S1360, _S1360)) > 0.0f;
    float3  _S1363 = _slang_select(_S1362, _S1360,_S1361);
    float3  _S1364 = ((((_S1363)) * make_float3(rnorm3df(((_S1363)).x, ((_S1363)).y, ((_S1363)).z))));
    bool _S1365 = (dot_0(cross_0(n_13, _S1364), _S1359)) > 0.0f;
    float3  t_2;
    if(_S1365)
    {
        float3  _S1366 = negate_0(_S1364);
        t_2 = _S1366;
    }
    else
    {
        t_2 = _S1364;
    }
    float3  _S1367 = cross_0(n_13, t_2);
    return makeMatrix<float, 3, 3> (t_2, _S1367, n_13);
}

__device__ float3  tangentToWorldNormalMap(float3  v_5, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_5, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_4, float3  uvw_0, float3  position_0)
{
    float3  _S1368 = t1_0 - t0_0;
    float3  _S1369 = t2_2 - t0_0;
    float3  _S1370 = t2_2 - t1_0;
    float _S1371 = (F32_min((length_0(_S1368)), ((F32_min((length_0(_S1369)), (length_0(_S1370)))))));
    float3  _S1372 = make_float3 (distance_3(position_0, t0_0), distance_3(position_0, t1_0), distance_3(position_0, t2_2));
    float3  _S1373 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S1374 = dot_0(geometry_n_4, _S1373);
    float3  _S1375 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S1376 = dot_0(geometry_n_4, _S1375);
    float3  _S1377 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S1378 = acos_0(min_1(abs_0(make_float3 (_S1374, _S1376, dot_0(geometry_n_4, _S1377))), make_float3 (1.0f)));
    float3  _S1379 = clamp_1(tan_0(_S1378), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_0(dot_0(_S1372 * _S1379, uvw_0), 0.0f, _S1371 * 0.125f);
}

__device__ float3  straightThrough(BSDFMaterial material_21)
{
    return make_float3 (material_21.transmission * (1.0f - material_21.metallic)) * sqrt_0(material_21.albedo);
}

__device__ float hairRow(float3  in_dir_11, float3  t_3, float3  out_dir_3, uint p_5, float w_2, float alpha_17, uint nt_0)
{
    uint _S1380 = p_5 % 4U;
    float _S1381 = w_2 * HAIR_WIDTHS_0[_S1380];
    float _S1382 = (F32_asin((clamp_0(dot_0(out_dir_3, t_3), -1.0f, 1.0f)))) - (F32_asin((clamp_0(dot_0(in_dir_11, t_3), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S1380] * alpha_17;
    return ((F32_asinh((_S1382 / _S1381))) / (F32_asinh((3.14159274101257324f / _S1381))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_12, float3  t_4, float3  out_dir_4, uint np_0)
{
    float3  _S1383 = worldToTangent(out_dir_4, t_4);
    float3  _S1384 = worldToTangent(in_dir_12, t_4);
    return (F32_frac((((F32_atan2((_S1383.z), (_S1383.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S1384.z), (1.17549435082228751e-38f - _S1384.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_13, float3  t_5, uint p_6, float row_0, float column_0, float w_3, float alpha_18, uint nt_1, uint np_1)
{
    float3  _S1385 = worldToTangent(in_dir_13, t_5);
    uint _S1386 = p_6 % 4U;
    float _S1387 = w_3 * HAIR_WIDTHS_0[_S1386];
    float _S1388 = (F32_asin((clamp_0(dot_0(in_dir_13, t_5), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S1386] * alpha_18 + _S1387 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S1387))))));
    float _S1389 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S1385.z), (1.17549435082228751e-38f - _S1385.x)));
    float _S1390 = (F32_cos((_S1388)));
    float3  _S1391 = tangentToWorld(make_float3 (_S1390 * (F32_cos((_S1389))), (F32_sin((_S1388))), _S1390 * (F32_sin((_S1389)))), t_5);
    return _S1391;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_14, BSDFMaterial material_22, float coverage_1)
{
    float3  _S1392;
    if((material_22.ior) == 1.0f)
    {
        float3  _S1393 = straightThrough(material_22);
        _S1392 = _S1393;
    }
    else
    {
        _S1392 = make_float3 (0.0f);
    }
    return _S1392 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ void offerShifted(Selection * sel_2, Reservoir r_2, Shift shifted_0, float mis_0)
{
    Reservoir candidate_10 = r_2;
    float3  _S1394 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_10)->f = _S1394;
    float _S1395 = r_2.jac * shifted_0.jac;
    (&candidate_10)->jac = _S1395;
    offer(sel_2, candidate_10, make_float3 (mis_0) * shifted_0.f * make_float3 (r_2.w));
    return;
}

__device__ Reservoir finalize(Selection sel_3, float c_1)
{
    Reservoir r_3 = sel_3.r;
    float _S1396 = rgb_to_greyscale((&r_3)->f);
    float _S1397 = sel_3.w_sum / _S1396;
    bool _S1398 = _S1396 > 0.0f;
    float _S1399 = _slang_select(_S1398, _S1397,0.0f);
    (&r_3)->w = _S1399;
    (&r_3)->c = c_1;
    return r_3;
}

__device__ Shift walk_hook(Domain dom_1, Reservoir r_4, bool replay_1, float scale_2, Selection * sel_4)
{
    Domain _S1400 = dom_1;
    Reservoir _S1401 = r_4;
    Shift _S1402 = walk_0(&_S1400, &_S1401, replay_1, scale_2, sel_4);
    return _S1402;
}

#undef Matrix
