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
    return 2.0f * probability_0 * (F32_pow((length_0(toward_0)), (3.0f))) / (F32_abs((dot_0(normal_2, toward_0))));
}

static __device__ float lightPdf_0(float3  origin_3, float3  smooth_n_1, float3  start_1, uint j_0, float3  light_point_0)
{
    bool _S82 = j_0 == 4294967295U;
    if(_S82)
    {
        return 0.0f;
    }
    uint4  _S83 = (fcptLightTrail((j_0)));
    uint2  _S84 = uint2 {_S83.x, _S83.y};
    uint n_0 = 0U;
    uint2  trail_0 = _S84;
    float probability_1 = 1.0f;
    for(;;)
    {
        uint4  _S85 = (fcptLightNode((n_0)));
        if((_S85.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S86 = (fcptLightSecond((n_0)));
        uint _S87 = n_0 + 1U;
        LightNode _S88 = (fcptLightBounds((_S87)));
        LightNode _S89 = (fcptLightBounds((_S86)));
        uint _S90 = trail_0.x;
        uint _S91 = _S90 & 1U;
        float _S92 = childShare(_S88, _S89, origin_3, smooth_n_1, _S91);
        float probability_2 = probability_1 * _S92;
        bool _S93 = _S91 == 1U;
        uint _S94 = _slang_select(_S93, _S86,_S87);
        uint _S95 = trail_0.y;
        uint2  _S96 = make_uint2 ((_S90 >> 1U) | (_S95 << 31U), _S95 >> 1U);
        n_0 = _S94;
        trail_0 = _S96;
        probability_1 = probability_2;
    }
    bool _S97 = (fcptSlotLeaf((n_0), (j_0)));
    bool _S98 = !_S97;
    bool _S99;
    if(_S98)
    {
        _S99 = true;
    }
    else
    {
        LightNode _S100 = (fcptLightBounds((n_0)));
        float _S101 = importance(_S100, origin_3, smooth_n_1);
        _S99 = !(_S101 > 0.0f);
    }
    if(_S99)
    {
        _S99 = true;
    }
    else
    {
        bool _S102 = (dot_0(smooth_n_1, smooth_n_1)) > 0.0f;
        if(_S102)
        {
            _S99 = !((dot_0(smooth_n_1, light_point_0 - origin_3)) > 0.0f);
        }
        else
        {
            _S99 = false;
        }
    }
    if(_S99)
    {
        return 0.0f;
    }
    uint4  _S103 = (fcptLightNode((n_0)));
    bool _S104 = (_S103.x) == 2U;
    if(_S104)
    {
        FKLight _S105 = (fcptLight((_S103.y)));
        float _S106 = sphereDensity(_S105.position, _S105.variance, start_1);
        return probability_1 * _S106;
    }
    uint _S107 = _S103.y;
    uint _S108 = (fcptTriangleOffset((_S107)));
    Matrix<float, 3, 3>  _S109 = (fcptWorldTriangle((_S107), (_S108 + _S103.z)));
    float _S110 = solidAngle(probability_1, cross_0(_S109.rows[int(1)] - _S109.rows[int(0)], _S109.rows[int(2)] - _S109.rows[int(0)]), light_point_0 - start_1);
    return _S110;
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
    uint _S111 = x_2 * 747796405U + 2891336453U;
    uint _S112 = ((_S111 >> ((_S111 >> 28U) + 4U)) ^ _S111) * 277803737U;
    return (_S112 >> 22U) ^ _S112;
}

static __device__ Random Random_x24init_0(uint state_0, float value_0)
{
    Random _S113;
    (&_S113)->state = state_0;
    (&_S113)->value = value_0;
    return _S113;
}

__device__ Random pcg(uint state_1)
{
    uint _S114 = hash(state_1);
    float value_1 = float(_S114 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S114, value_1);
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
    uint2  _S115 = (fcptEnvironmentCdfSize());
    uint2  _S116 = _S115 - make_uint2 (1U, 0U);
    float2  _S117 = make_float2 ((F32_atan2((- dir_2.z), (- dir_2.x))) / 6.28318548202514648f + 0.5f, (F32_acos((clamp_0(dir_2.y, -1.0f, 1.0f)))) / 3.14159274101257324f);
    float2  _S118 = make_float2 ((float)_S116.x, (float)_S116.y);
    float2  _S119 = _S117 * _S118;
    uint2  _S120 = make_uint2 ((uint)_S119.x, (uint)_S119.y);
    uint2  _S121 = min_0(_S120, _S116 - make_uint2 (1U));
    float4  _S122 = (fcptEnvironmentCdf((_S121)));
    float _S123 = _S122.y;
    uint _S124 = _S116.x;
    float4  _S125 = (fcptEnvironmentCdf((make_uint2 (_S124, _S121.y))));
    float _S126 = _S123 * _S125.y;
    return _S126 * float(_S124 * _S116.y) / (19.73921012878417969f * length_1(float2 {dir_2.x, dir_2.z}));
}

static __device__ float3  negate_0(float3  x_7)
{
    return - x_7;
}

static __device__ float sign_0(float e_0)
{
    bool _S127 = e_0 < 0.0f;
    float _S128 = _slang_select(_S127, -1.0f,0.0f);
    bool _S129 = e_0 > 0.0f;
    float _S130 = _slang_select(_S129, 1.0f,_S128);
    return _S130;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S131;
    (&_S131)->tangent = tangent_0;
    (&_S131)->alphas = alphas_0;
    return _S131;
}

__device__ float3  tangentToWorld(float3  v_0, float3  n_1)
{
    float3  a_0 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S132 = (F32_abs((dot_0(n_1, a_0)))) > 0.9999847412109375f;
    float3  a_1;
    if(_S132)
    {
        float3  _S133 = make_float3 (1.0f, 0.0f, 0.0f);
        a_1 = _S133;
    }
    else
    {
        a_1 = a_0;
    }
    float3  _S134 = cross_0(n_1, a_1);
    float3  _S135 = ((((_S134)) * make_float3(rnorm3df(((_S134)).x, ((_S134)).y, ((_S134)).z))));
    float3  _S136 = cross_0(n_1, _S135);
    return make_float3 (v_0.x) * _S135 + make_float3 (v_0.y) * n_1 + make_float3 (v_0.z) * _S136;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_0, float3  n_i_0)
{
    float _S137 = material_0.roughness;
    float _S138 = _S137 * _S137;
    bool _S139 = (material_0.anisotropy) == 0.0f;
    bool _S140;
    if(_S139)
    {
        _S140 = true;
    }
    else
    {
        _S140 = !(_S138 > 0.0f);
    }
    if(_S140)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    float3  _S141 = material_0.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_0.tangent));
    float3  _S142 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
    bool _S143 = (dot_0(_S141, _S141)) > 0.0f;
    float3  _S144 = _slang_select(_S143, _S141,_S142);
    float3  _S145 = ((((_S144)) * make_float3(rnorm3df(((_S144)).x, ((_S144)).y, ((_S144)).z))));
    float _S146 = 6.28318548202514648f * material_0.anisotropic_rotation;
    float _S147 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_0.anisotropy))))));
    float _S148 = 1.0f / _S147;
    bool _S149 = (material_0.anisotropy) < 0.0f;
    float _S150 = _slang_select(_S149, _S148,_S147);
    return AnisotropicFrame_x24init_0(_S145 * make_float3 ((F32_cos((_S146)))) + cross_0(n_i_0, _S145) * make_float3 ((F32_sin((_S146)))), make_float2 (_S138 / _S150, _S138 * _S150));
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S151;
    (&_S151)->on = on_0;
    (&_S151)->albedo = albedo_0;
    return _S151;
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
    SheenProfile _S152 = SheenProfile_x24init_0(false, 0.0f);
    float _S153 = rgb_to_greyscale(material_1.sheen);
    bool _S154 = _S153 > 0.0f;
    SheenProfile profile_0;
    if(_S154)
    {
        float _S155 = clamp_0((F32_sqrt(((F32_max((dot_0(n_i_1, v_1)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S156 = (U32_min((uint(_S155)), (22U)));
        float _S157 = (F32_sqrt((0.05000000074505806f)));
        float _S158 = (clamp_0((F32_sqrt(((F32_max((material_1.sheen_roughness), (0.0f)))))), _S157, 1.0f) - _S157) / (1.0f - _S157) * 23.0f;
        uint _S159 = (U32_min((uint(_S158)), (22U)));
        uint _S160 = _S156 * 24U + _S159;
        float _S161 = _S155 - float(_S156);
        float _S162 = _S158 - float(_S159);
        uint _S163 = _S160 + 24U;
        float _S164 = SHEEN_ALBEDO_0[_S160] + (SHEEN_ALBEDO_0[_S163] - SHEEN_ALBEDO_0[_S160]) * _S161;
        uint _S165 = _S160 + 1U;
        float _S166 = SHEEN_ALBEDO_0[_S165] + (SHEEN_ALBEDO_0[_S163 + 1U] - SHEEN_ALBEDO_0[_S165]) * _S161;
        SheenProfile _S167 = SheenProfile_x24init_0(true, (F32_exp((_S164 + (_S166 - _S164) * _S162))));
        profile_0 = _S167;
    }
    else
    {
        profile_0 = _S152;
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
    BSDFLobes _S168;
    (&_S168)->v_dot_h = v_dot_h_0;
    (&_S168)->n_dot_h = n_dot_h_0;
    (&_S168)->refracted = refracted_1;
    (&_S168)->F = F_0;
    (&_S168)->F_greyscale = F_greyscale_0;
    (&_S168)->reflect_weight = reflect_weight_0;
    (&_S168)->diffuse_weight = diffuse_weight_0;
    (&_S168)->refract_weight = refract_weight_0;
    (&_S168)->p_diffuse = p_diffuse_0;
    (&_S168)->p_reflect = p_reflect_0;
    (&_S168)->p_refract = p_refract_0;
    (&_S168)->translucent_share = translucent_share_0;
    (&_S168)->sheen = sheen_0;
    (&_S168)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S168)->view = view_0;
    (&_S168)->tangent = tangent_1;
    (&_S168)->alphas = alphas_1;
    (&_S168)->visible = visible_0;
    return _S168;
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
    float3  _S169 = make_float3 (alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z);
    float3  _S170 = ((((_S169)) * make_float3(rnorm3df(((_S169)).x, ((_S169)).y, ((_S169)).z))));
    float _S171 = _S170.x;
    float _S172 = _S170.y;
    float _S173 = _S171 * _S171 + _S172 * _S172;
    float3  _S174 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S175 = make_float3 (- _S172, _S171, 0.0f);
    float _S176 = (rsqrtf((_S173)));
    float3  _S177 = _S175 * make_float3 (_S176);
    bool _S178 = _S173 > 0.0f;
    float3  _S179 = _slang_select(_S178, _S177,_S174);
    float3  _S180 = cross_0(_S170, _S179);
    float _S181 = (F32_sqrt((U1_0)));
    float _S182 = 6.28318548202514648f * U2_0;
    float _S183 = _S181 * (F32_cos((_S182)));
    float t2_0 = _S181 * (F32_sin((_S182)));
    float _S184 = 0.5f * (1.0f + _S170.z);
    float t2_1 = (1.0f - _S184) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S183 * _S183)))))) + _S184 * t2_0;
    float3  _S185 = make_float3 (_S183) * _S179 + make_float3 (t2_1) * _S180;
    float _S186 = unshared_0(_S183);
    float _S187 = unshared_0(_S183);
    float3  _S188 = _S185 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S186 * _S187 - t2_1 * t2_1))))))) * _S170;
    float3  _S189 = make_float3 (alpha_0 * _S188.x, alpha_0 * _S188.y, (F32_max((0.0f), (_S188.z))));
    float3  _S190 = ((((_S189)) * make_float3(rnorm3df(((_S189)).x, ((_S189)).y, ((_S189)).z))));
    return _S190;
}

__device__ float3  worldToTangent(float3  v_2, float3  n_3)
{
    float3  a_2 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S191 = (F32_abs((dot_0(n_3, a_2)))) > 0.9999847412109375f;
    float3  a_3;
    if(_S191)
    {
        float3  _S192 = make_float3 (1.0f, 0.0f, 0.0f);
        a_3 = _S192;
    }
    else
    {
        a_3 = a_2;
    }
    float3  _S193 = cross_0(n_3, a_3);
    float3  _S194 = ((((_S193)) * make_float3(rnorm3df(((_S193)).x, ((_S193)).y, ((_S193)).z))));
    float3  _S195 = cross_0(n_3, _S194);
    return make_float3 (dot_0(v_2, _S194), dot_0(v_2, n_3), dot_0(v_2, _S195));
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_3, float3  n_i_2, float alpha_1, AnisotropicFrame frame_0, uint * random_state_1)
{
    Random _S196 = pcg(*random_state_1);
    Random _S197 = pcg(_S196.state);
    *random_state_1 = _S197.state;
    float _S198 = frame_0.alphas.x;
    bool _S199 = _S198 > 0.0f;
    if(_S199)
    {
        float3  _S200 = anisotropicLocal(v_3, frame_0.tangent, n_i_2);
        float _S201 = frame_0.alphas.y;
        float3  _S202 = make_float3 (_S198 * _S200.x, _S201 * _S200.y, _S200.z);
        float3  _S203 = ((((_S202)) * make_float3(rnorm3df(((_S202)).x, ((_S202)).y, ((_S202)).z))));
        float3  _S204 = sampleGGXVNDF(_S203, 1.0f, _S196.value, _S197.value);
        float3  _S205 = make_float3 (_S198 * _S204.x, _S201 * _S204.y, _S204.z);
        float3  _S206 = ((((_S205)) * make_float3(rnorm3df(((_S205)).x, ((_S205)).y, ((_S205)).z))));
        return make_float3 (_S206.x) * frame_0.tangent + make_float3 (_S206.y) * cross_0(n_i_2, frame_0.tangent) + make_float3 (_S206.z) * n_i_2;
    }
    float3  _S207 = worldToTangent(v_3, n_i_2);
    float3  _S208 = sampleGGXVNDF(float3 {_S207.x, _S207.z, _S207.y}, alpha_1, _S196.value, _S197.value);
    float3  _S209 = float3 {_S208.x, _S208.z, _S208.y};
    float3  _S210 = tangentToWorld(_S209, n_i_2);
    return _S210;
}

__device__ float3  sampledHalf(float3  in_dir_0, float3  n_4, BSDFMaterial material_2, uint random_state_2, AnisotropicFrame frame_1)
{
    uint state_2 = random_state_2;
    float3  _S211 = negate_0(in_dir_0);
    float _S212 = sign_0(dot_0(n_4, _S211));
    float _S213 = material_2.roughness;
    float3  _S214 = sampleHalfVector(_S211, n_4 * make_float3 (_S212), _S213 * _S213, frame_1, &state_2);
    return _S214;
}

__device__ float3  refractedHalf(float3  in_dir_1, float3  out_dir_0, float3  n_5, float eta_i_0, float eta_o_0)
{
    float3  _S215 = negate_0(in_dir_1);
    float3  _S216 = negate_0(make_float3 (eta_i_0) * _S215 + make_float3 (eta_o_0) * out_dir_0);
    float3  _S217 = ((((_S216)) * make_float3(rnorm3df(((_S216)).x, ((_S216)).y, ((_S216)).z))));
    float _S218 = sign_0(dot_0(n_5, _S215));
    float _S219 = sign_0(dot_0(_S216, n_5 * make_float3 (_S218)));
    return _S217 * make_float3 (_S219);
}

__device__ float3  reflectedHalf(float3  in_dir_2, float3  out_dir_1)
{
    float3  _S220 = negate_0(in_dir_2);
    float3  _S221 = _S220 + out_dir_1;
    float3  _S222 = ((((_S221)) * make_float3(rnorm3df(((_S221)).x, ((_S221)).y, ((_S221)).z))));
    return _S222;
}

static __device__ float3  refract_0(float3  i_1, float3  n_6, float eta_0)
{
    float _S223 = dot_0(n_6, i_1);
    float _S224 = 1.0f - eta_0 * eta_0 * (1.0f - _S223 * _S223);
    if(_S224 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_1 - make_float3 (eta_0 * _S223 + (F32_sqrt((_S224)))) * n_6;
}

__device__ float fresnel(float cos_theta_0, float eta_i_1, float eta_o_1)
{
    float _S225 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S226 = eta_i_1 / eta_o_1 * _S225;
    bool _S227 = _S226 < 1.0f;
    float kr_0;
    if(_S227)
    {
        float _S228 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S226 * _S226))))));
        bool _S229 = eta_i_1 == eta_o_1;
        float _S230 = _slang_select(_S229, cos_theta_0,_S228);
        float _S231 = eta_o_1 * cos_theta_0;
        float _S232 = eta_i_1 * _S230;
        float _S233 = (_S231 - _S232) / (_S231 + _S232);
        float _S234 = eta_i_1 * cos_theta_0;
        float _S235 = eta_o_1 * _S230;
        float _S236 = (_S234 - _S235) / (_S234 + _S235);
        float _S237 = (_S233 * _S233 + _S236 * _S236) / 2.0f;
        kr_0 = _S237;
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
    float _S238 = alpha_2 * alpha_2;
    float _S239 = 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S238 + (1.0f - _S238) * n_dot_x_0 * n_dot_x_0))));
    bool _S240 = alpha_2 > 0.0f;
    float _S241 = _slang_select(_S240, _S239,1.0f);
    return _S241;
}

__device__ float anisotropicG1(float3  w_1, float2  alphas_2)
{
    float _S242 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S242 / (_S242 + length_0(make_float3 (alphas_2.x * w_1.x, alphas_2.y * w_1.y, _S242)));
}

__device__ float anisotropicD(float3  h_0, float2  alphas_3)
{
    float _S243 = alphas_3.x;
    float _S244 = h_0.x / _S243;
    float _S245 = alphas_3.y;
    float _S246 = h_0.y / _S245;
    float _S247 = h_0.z;
    float _S248 = _S244 * _S244 + _S246 * _S246 + _S247 * _S247;
    return 1.0f / (F32_max((3.14159274101257324f * _S243 * _S245 * _S248 * _S248), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ BSDFLobes bsdfLobes(float3  in_dir_3, float3  v_4, float3  n_i_3, float3  ggx_n_0, BSDFMaterial material_3, float eta_i_2, float eta_o_2, AnisotropicFrame frame_2, SheenProfile sheen_profile_0)
{
    float _S249 = dot_0(ggx_n_0, v_4);
    float _S250 = dot_0(n_i_3, ggx_n_0);
    float _S251 = eta_i_2 / eta_o_2;
    float3  _S252 = refract_0(in_dir_3, ggx_n_0, _S251);
    float3  _S253 = ((((_S252)) * make_float3(rnorm3df(((_S252)).x, ((_S252)).y, ((_S252)).z))));
    float _S254 = (F32_min(((F32_sqrt((material_3.specular_level))) * (F32_abs((eta_i_2 - eta_o_2))) / (eta_i_2 + eta_o_2)), (0.9999847412109375f)));
    float _S255 = _S254 * _S254;
    float _S256 = (1.0f + _S254) / (1.0f - _S254);
    float _S257 = (F32_abs((_S249)));
    bool _S258 = eta_i_2 > eta_o_2;
    float _S259 = _slang_select(_S258, _S256,1.0f);
    float _S260 = _slang_select(_S258, 1.0f,_S256);
    float _S261 = fresnel(_S257, _S259, _S260);
    bool _S262 = (eta_i_2 * eta_i_2 * (1.0f - _S249 * _S249)) >= (eta_o_2 * eta_o_2);
    float3  _S263 = material_3.specular_tint * make_float3 (_S255);
    float3  _S264 = _S263 + (make_float3 (1.0f) - _S263) * make_float3 (_S261 - _S255) / make_float3 (1.0f - _S255);
    float3  _S265 = make_float3 (1.0f);
    float3  _S266 = _slang_select(_S262, _S265,_S264);
    float3  _S267 = make_float3 (0.0f);
    float3  scale_0;
    float3  sheen_1;
    float3  view_1;
    float sheen_component_0;
    if(sheen_profile_0.on)
    {
        float _S268 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S269 = make_float3 (1.0f) - material_3.sheen * make_float3 (_S268);
        float _S270 = rgb_to_greyscale(material_3.sheen);
        float _S271 = _S270 * _S268;
        float3  _S272 = material_3.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        scale_0 = _S269;
        sheen_component_0 = _S271;
        sheen_1 = _S272;
        view_1 = v_4;
    }
    else
    {
        scale_0 = _S265;
        sheen_component_0 = 0.0f;
        sheen_1 = _S267;
        view_1 = _S267;
    }
    float3  _S273 = mix_0(_S266, material_3.albedo, material_3.metallic);
    float3  F_1 = _S273 * scale_0;
    float _S274 = rgb_to_greyscale(F_1);
    float3  _S275 = reflect_0(in_dir_3, ggx_n_0);
    float _S276 = material_3.roughness;
    float _S277 = smithG1(_S276 * _S276, (F32_max((dot_0(n_i_3, _S275)), (0.0f))));
    bool _S278 = (frame_2.alphas.x) > 0.0f;
    float G1_l_0;
    if(_S278)
    {
        float3  _S279 = anisotropicLocal(_S275, frame_2.tangent, n_i_3);
        float _S280 = anisotropicG1(_S279, frame_2.alphas);
        G1_l_0 = _S280;
    }
    else
    {
        G1_l_0 = _S277;
    }
    float _S281 = 1.0f - material_3.metallic;
    float3  _S282 = make_float3 ((1.0f - material_3.transmission) * _S281) * (make_float3 (1.0f) - _S266 * make_float3 (G1_l_0)) * scale_0;
    float3  _S283 = make_float3 (material_3.transmission * _S281) * (make_float3 (1.0f) - _S266) * scale_0;
    float _S284 = (F32_max((_S274), (0.0f)));
    float _S285 = rgb_to_greyscale(_S282);
    float _S286 = (F32_max((_S285), (0.0f)));
    float _S287 = rgb_to_greyscale(_S283);
    float _S288 = sign_0(length_0(_S253));
    float _S289 = (F32_max((_S287 * _S288), (0.0f)));
    float _S290 = _S284 + _S286 + _S289;
    float _S291 = (F32_min((sheen_component_0), (1.0f)));
    bool _S292 = sheen_component_0 > 0.0f;
    bool _S293;
    if(_S292)
    {
        _S293 = !(_S290 > 0.0f);
    }
    else
    {
        _S293 = false;
    }
    float _S294 = _slang_select(_S293, 1.0f,_S291);
    float _S295 = (1.0f - _S294) / (F32_max((_S290), (0.0000152587890625f)));
    float _S296 = _S286 * _S295;
    float _S297 = _S284 * _S295;
    float _S298 = _S289 * _S295;
    float visible_1;
    if(_S278)
    {
        float3  _S299 = anisotropicLocal(v_4, frame_2.tangent, n_i_3);
        float _S300 = anisotropicG1(_S299, frame_2.alphas);
        float3  _S301 = anisotropicLocal(ggx_n_0, frame_2.tangent, n_i_3);
        float _S302 = anisotropicD(_S301, frame_2.alphas);
        float _S303 = _S300 * _S302;
        visible_1 = _S303;
    }
    else
    {
        visible_1 = 0.0f;
    }
    return BSDFLobes_x24init_0(_S249, _S250, _S253, F_1, _S274, 1.0f, _S282, _S283, _S296, _S297, _S298, 0.0f, sheen_1, _S294, view_1, frame_2.tangent, frame_2.alphas, visible_1);
}

__device__ float translucentShare(BSDFMaterial material_4)
{
    float _S304 = rgb_to_greyscale(material_4.translucent);
    float _S305 = rgb_to_greyscale(material_4.albedo);
    float _S306 = _S304 / (_S305 + _S304);
    bool _S307 = _S304 > 0.0f;
    float _S308 = _slang_select(_S307, _S306,0.0f);
    return _S308;
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float l_dot_h_0, float n_i_dot_v_0, float alpha_3, BSDFLobes lobes_0, float eta_i_3, float eta_o_3)
{
    float _S309 = lobes_0.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S310 = lobes_0.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S311 = 1.0f - lobes_0.translucent_share;
    bool _S312 = n_i_dot_l_0 < 0.0f;
    float _S313 = _slang_select(_S312, lobes_0.translucent_share,_S311);
    float _S314 = _S310 * _S313;
    bool _S315 = (lobes_0.translucent_share) > 0.0f;
    float _S316 = _slang_select(_S315, _S314,_S309);
    bool _S317 = n_i_dot_v_0 > 0.0f;
    float _S318 = _slang_select(_S317, _S316,0.0f);
    return _S318;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_0, float3  n_i_4, float alpha_4, BSDFMaterial material_5, BSDFLobes lobes_1)
{
    bool _S319 = (dot_0(n_i_4, l_0)) < 0.0f;
    float3  _S320 = _slang_select(_S319, material_5.translucent,material_5.albedo);
    float _S321 = 1.0f - lobes_1.translucent_share;
    float _S322 = _slang_select(_S319, lobes_1.translucent_share,_S321);
    float3  _S323 = _S320 / make_float3 (_S322);
    bool _S324 = (lobes_1.translucent_share) > 0.0f;
    float3  _S325 = _slang_select(_S324, _S323,material_5.albedo);
    return lobes_1.diffuse_weight * _S325 / make_float3 (lobes_1.p_diffuse);
}

__device__ float trowbridgeReitz(float alpha_5, float n_dot_h_1)
{
    float _S326 = alpha_5 * alpha_5;
    float _S327 = (1.0f - n_dot_h_1) * (1.0f + n_dot_h_1) + _S326 * n_dot_h_1 * n_dot_h_1;
    return _S326 / (F32_max((3.14159274101257324f * _S327 * _S327), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float n_i_dot_v_1, float alpha_6, BSDFLobes lobes_2)
{
    float _S328 = smithG1(alpha_6, n_i_dot_v_1);
    float _S329 = _S328 * lobes_2.v_dot_h;
    float _S330 = trowbridgeReitz(alpha_6, lobes_2.n_dot_h);
    float _S331 = _S329 * _S330 / n_i_dot_v_1;
    bool _S332 = alpha_6 > 0.0f;
    bool _S333;
    if(_S332)
    {
        _S333 = (lobes_2.v_dot_h) > 0.0f;
    }
    else
    {
        _S333 = false;
    }
    if(_S333)
    {
        _S333 = (lobes_2.n_dot_h) > 0.0f;
    }
    else
    {
        _S333 = false;
    }
    if(_S333)
    {
        _S333 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S333 = false;
    }
    float _S334 = _slang_select(_S333, _S331,0.0f);
    bool _S335 = (lobes_2.alphas.x) > 0.0f;
    float pdf_h_0;
    if(_S335)
    {
        float _S336 = lobes_2.visible * lobes_2.v_dot_h / n_i_dot_v_1;
        bool _S337 = (lobes_2.v_dot_h) > 0.0f;
        if(_S337)
        {
            _S333 = (lobes_2.n_dot_h) > 0.0f;
        }
        else
        {
            _S333 = false;
        }
        if(_S333)
        {
            _S333 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S333 = false;
        }
        float _S338 = _slang_select(_S333, _S336,0.0f);
        pdf_h_0 = _S338;
    }
    else
    {
        pdf_h_0 = _S334;
    }
    return pdf_h_0;
}

__device__ __forceinline__ float refractPDF(float n_i_dot_l_1, float l_dot_h_1, float n_i_dot_v_2, float alpha_7, BSDFLobes lobes_3, float eta_i_4, float eta_o_4)
{
    float _S339 = vndfPDF(n_i_dot_v_2, alpha_7, lobes_3);
    float _S340 = eta_i_4 * lobes_3.v_dot_h + eta_o_4 * l_dot_h_1;
    float _S341 = lobes_3.p_refract * _S339 * eta_o_4 * eta_o_4 * (F32_abs((l_dot_h_1))) / (_S340 * _S340);
    bool _S342 = eta_i_4 != eta_o_4;
    bool _S343;
    if(_S342)
    {
        _S343 = l_dot_h_1 < 0.0f;
    }
    else
    {
        _S343 = false;
    }
    float _S344 = _slang_select(_S343, _S341,0.0f);
    return _S344;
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
    float _S345 = - dot_0(n_i_5, l_1);
    float _S346 = smithG1(alpha_8, (F32_max((_S345), (0.0f))));
    bool _S347 = (lobes_4.alphas.x) > 0.0f;
    float G1_l_1;
    if(_S347)
    {
        float3  _S348 = negate_0(n_i_5);
        float3  _S349 = anisotropicLocal(l_1, lobes_4.tangent, _S348);
        float _S350 = anisotropicG1(_S349, lobes_4.alphas);
        G1_l_1 = _S350;
    }
    else
    {
        G1_l_1 = _S346;
    }
    return lobes_4.refract_weight * make_float3 (G1_l_1) * sqrt_0(material_6.albedo) / make_float3 (lobes_4.p_refract);
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_2, float l_dot_h_2, float n_i_dot_v_3, float alpha_9, BSDFLobes lobes_5, float eta_i_5, float eta_o_5)
{
    float _S351 = lobes_5.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S352 = n_i_dot_l_2 > 0.0f;
    bool _S353;
    if(_S352)
    {
        _S353 = n_i_dot_v_3 > 0.0f;
    }
    else
    {
        _S353 = false;
    }
    float _S354 = _slang_select(_S353, _S351,0.0f);
    return _S354;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  n_i_6, float alpha_10, BSDFMaterial material_7, BSDFLobes lobes_6)
{
    float3  _S355 = l_2 + lobes_6.view;
    float3  _S356 = ((((_S355)) * make_float3(rnorm3df(((_S355)).x, ((_S355)).y, ((_S355)).z))));
    float _S357 = dot_0(n_i_6, _S356);
    float _S358 = (F32_max((dot_0(n_i_6, l_2)), (0.0f)));
    float _S359 = (F32_max((dot_0(n_i_6, lobes_6.view)), (0.0f)));
    float _S360 = 1.0f / (F32_max((material_7.sheen_roughness), (0.05000000074505806f)));
    float _S361 = (2.0f + _S360) * (F32_pow(((F32_max((1.0f - _S357 * _S357), (0.0f)))), (0.5f * _S360))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S358 + _S359 - _S358 * _S359)), (0.0000152587890625f)));
    return lobes_6.sheen * make_float3 (_S361 * _S358 * 2.0f * 3.14159274101257324f / lobes_6.p_sheen_velvet);
}

__device__ __forceinline__ float reflectPDF(float n_i_dot_l_3, float l_dot_h_3, float n_i_dot_v_4, float alpha_11, BSDFLobes lobes_7, float eta_i_6, float eta_o_6)
{
    float _S362 = vndfPDF(n_i_dot_v_4, alpha_11, lobes_7);
    float _S363 = lobes_7.p_reflect * _S362 / (4.0f * lobes_7.v_dot_h);
    bool _S364 = _S362 > 0.0f;
    float _S365 = _slang_select(_S364, _S363,0.0f);
    return _S365;
}

__device__ __forceinline__ float3  reflectBSDF(float3  l_3, float3  n_i_7, float alpha_12, BSDFMaterial material_8, BSDFLobes lobes_8)
{
    float _S366 = dot_0(n_i_7, l_3);
    float _S367 = smithG1(alpha_12, (F32_max((_S366), (0.0f))));
    bool _S368 = (lobes_8.alphas.x) > 0.0f;
    float G1_l_2;
    if(_S368)
    {
        float3  _S369 = anisotropicLocal(l_3, lobes_8.tangent, n_i_7);
        float _S370 = anisotropicG1(_S369, lobes_8.alphas);
        G1_l_2 = _S370;
    }
    else
    {
        G1_l_2 = _S367;
    }
    return make_float3 (lobes_8.reflect_weight * G1_l_2) * lobes_8.F / make_float3 (lobes_8.p_reflect);
}

__device__ __forceinline__ float3  BSDF(float3  in_dir_4, float3  out_dir_2, float3  n_8, BSDFMaterial material_9, float eta_i_7, float eta_o_7, bool refracted_2, uint random_state_3, FixedArray<float3 , 4>  * throughputs_0, FixedArray<float, 4>  * pdfs_0)
{
    float3  ggx_n_1;
    float3  _S371 = negate_0(in_dir_4);
    float _S372 = dot_0(n_8, _S371);
    float _S373 = sign_0(_S372);
    float3  _S374 = n_8 * make_float3 (_S373);
    AnisotropicFrame _S375 = anisotropicFrame(material_9, _S374);
    float _S376 = dot_0(_S374, out_dir_2);
    float _S377 = material_9.roughness;
    float _S378 = _S377 * _S377;
    SheenProfile _S379 = sheenProfile(_S371, _S374, material_9);
    float _S380 = rgb_to_greyscale(material_9.translucent);
    bool _S381 = _S380 > 0.0f;
    bool _S382 = (dot_0(n_8, out_dir_2) * _S372) < 0.0f;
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
        float3  _S383 = make_float3 (0.0f);
        (*throughputs_0)[i_4] = _S383;
        (*pdfs_0)[i_4] = 0.0f;
        uint i_5 = i_4 + 1U;
        i_4 = i_5;
    }
    float3  _S384 = make_float3 (0.0f);
    BSDFLobes _S385 = BSDFLobes_x24init_0(0.0f, 0.0f, _S384, _S384, 0.0f, 0.0f, _S384, _S384, 0.0f, 0.0f, 0.0f, 0.0f, _S384, 0.0f, _S384, _S384, make_float2 (0.0f), 0.0f);
    BSDFLobes lobe_terms_0 = _S385;
    uint half_of_0 = 4294967295U;
    float3  ggx_n_2 = _S384;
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
        uint _S386;
        if(i_4 == 3U)
        {
            _S386 = 4U;
        }
        else
        {
            _S386 = i_4;
        }
        bool _S387 = _S386 == 0U;
        bool _S388;
        if(_S387)
        {
            _S388 = _S381;
        }
        else
        {
            _S388 = false;
        }
        bool _S389;
        if(_S388)
        {
            _S389 = _S382;
        }
        else
        {
            _S389 = _S386 == 1U;
        }
        bool _S390 = _S389 != refracted_2;
        if(_S390)
        {
            ggx_n_1 = ggx_n_2;
            uint i_6 = i_4 + 1U;
            ggx_n_2 = ggx_n_1;
            i_4 = i_6;
            continue;
        }
        uint _S391;
        if(_S386 == 4U)
        {
            _S391 = 2U;
        }
        else
        {
            _S391 = _S386;
        }
        bool _S392 = _S391 != half_of_0;
        uint half_of_1;
        if(_S392)
        {
            bool _S393 = _S391 == 0U;
            if(_S393)
            {
                float3  _S394 = sampledHalf(in_dir_4, n_8, material_9, random_state_3, _S375);
                ggx_n_1 = _S394;
            }
            else
            {
                bool _S395 = _S391 == 1U;
                if(_S395)
                {
                    float3  _S396 = refractedHalf(in_dir_4, out_dir_2, n_8, eta_i_7, eta_o_7);
                    ggx_n_1 = _S396;
                }
                else
                {
                    float3  _S397 = reflectedHalf(in_dir_4, out_dir_2);
                    ggx_n_1 = _S397;
                }
            }
            float3  _S398 = negate_0(in_dir_4);
            BSDFLobes _S399 = bsdfLobes(in_dir_4, _S398, _S374, ggx_n_1, material_9, eta_i_7, eta_o_7, _S375, _S379);
            lobe_terms_0 = _S399;
            float _S400 = translucentShare(material_9);
            (&lobe_terms_0)->translucent_share = _S400;
            half_of_1 = _S391;
        }
        else
        {
            ggx_n_1 = ggx_n_2;
            half_of_1 = half_of_0;
        }
        switch(_S386)
        {
        case 0U:
            {
                float _S401 = diffusePDF(_S376, 0.0f, (F32_abs((_S372))), _S378, lobe_terms_0, eta_i_7, eta_o_7);
                (*pdfs_0)[int(0)] = _S401;
                float3  _S402 = diffuseBSDF(out_dir_2, _S374, _S378, material_9, lobe_terms_0);
                (*throughputs_0)[int(0)] = _S402;
                break;
            }
        case 1U:
            {
                float _S403 = refractPDF(_S376, dot_0(out_dir_2, ggx_n_1), (F32_abs((_S372))), _S378, lobe_terms_0, eta_i_7, eta_o_7);
                (*pdfs_0)[int(1)] = _S403;
                float3  _S404 = refractBSDF(out_dir_2, _S374, _S378, material_9, lobe_terms_0);
                (*throughputs_0)[int(1)] = _S404;
                break;
            }
        case 4U:
            {
                float _S405 = sheenVelvetPDF(_S376, 0.0f, (F32_abs((_S372))), _S378, lobe_terms_0, eta_i_7, eta_o_7);
                (*pdfs_0)[int(3)] = _S405;
                float3  _S406 = sheenVelvetBSDF(out_dir_2, _S374, _S378, material_9, lobe_terms_0);
                (*throughputs_0)[int(3)] = _S406;
                break;
            }
        default:
            {
                float _S407 = reflectPDF(_S376, 0.0f, (F32_abs((_S372))), _S378, lobe_terms_0, eta_i_7, eta_o_7);
                (*pdfs_0)[int(2)] = _S407;
                float3  _S408 = reflectBSDF(out_dir_2, _S374, _S378, material_9, lobe_terms_0);
                (*throughputs_0)[int(2)] = _S408;
                break;
            }
        }
        half_of_0 = half_of_1;
        uint i_6 = i_4 + 1U;
        ggx_n_2 = ggx_n_1;
        i_4 = i_6;
    }
    i_4 = 0U;
    ggx_n_1 = _S384;
    for(;;)
    {
        if(i_4 < 4U)
        {
        }
        else
        {
            break;
        }
        bool _S409 = ((*pdfs_0)[i_4]) > 0.0f;
        if(_S409)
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
    bool _S410 = wrongSide_0(is_inside_2, false, dir_3, surface_1->geometry_n);
    float3  _S411 = BSDF(in_dir_5, dir_3, surface_1->smooth_n, surface_1->material, eta_1.x, eta_1.y, _S410, random_state_4, terms_0, pdfs_1);
    float3  _S412 = make_float3 (0.0f);
    uint i_8 = 0U;
    float3  f_1 = _S412;
    for(;;)
    {
        if(i_8 < 4U)
        {
        }
        else
        {
            break;
        }
        bool _S413 = ((*pdfs_1)[i_8]) > 0.0f;
        if(_S413)
        {
            float3  _S414 = (*terms_0)[i_8] * make_float3 ((*pdfs_1)[i_8]) / make_float3 ((*pdfs_1)[i_8] + pdf_0);
            (*terms_0)[i_8] = _S414;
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
    FKSurface _S415 = surface_2;
    FixedArray<float3 , 4>  terms_1;
    FixedArray<float, 4>  pdfs_2;
    float3  _S416 = skyLobes_0(in_dir_6, dir_4, &_S415, eta_2, is_inside_3, pdf_1, random_state_5, &terms_1, &pdfs_2);
    return _S416;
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
    SkySample _S417;
    (&_S417)->dir = dir_5;
    (&_S417)->radiance = radiance_0;
    (&_S417)->color = color_0;
    (&_S417)->random_state = random_state_6;
    return _S417;
}

static __device__ __forceinline__ SkySample sampleSky_0(FKRay * ray_0, FKSurface * surface_3, float2  eta_3, bool is_inside_4, uint init_random_state_0, uint lobe_state_0)
{
    uint2  _S418 = (fcptEnvironmentCdfSize());
    uint2  _S419 = make_uint2 (1U, 0U);
    uint2  _S420 = _S418 - _S419;
    Random _S421 = pcg(init_random_state_0);
    Random _S422 = pcg(_S421.state);
    Random _S423 = pcg(_S422.state);
    Random _S424 = pcg(_S423.state);
    uint _S425 = _S420.x;
    uint _S426 = searchCDF_0(make_uint2 (_S425, 0U), make_uint2 (0U, 1U), _S420.y, _S421.value);
    uint _S427 = searchCDF_0(make_uint2 (0U, _S426), _S419, _S425, _S422.value);
    float2  _S428 = make_float2 ((float)_S420.x, (float)_S420.y);
    float2  _S429 = (make_float2 (float(_S427), float(_S426)) + make_float2 (_S423.value, _S424.value)) / _S428 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S430 = _S429.y;
    float _S431 = (F32_sin((_S430)));
    float _S432 = _S429.x;
    float3  _S433 = make_float3 (_S431 * (F32_cos((_S432))), (F32_cos((_S430))), _S431 * (F32_sin((_S432))));
    float _S434 = environmentPdf_0(_S433);
    float3  _S435 = skyBSDF(ray_0->unit_direction, _S433, *surface_3, eta_3, is_inside_4, _S434, lobe_state_0);
    bool _S436 = !(_S434 > 0.0f);
    bool _S437;
    if(_S436)
    {
        _S437 = true;
    }
    else
    {
        _S437 = all_0(_S435 == make_float3 (0.0f));
    }
    if(_S437)
    {
        float3  _S438 = make_float3 (0.0f);
        return SkySample_x24init_0(_S433, _S438, _S438, _S424.state);
    }
    float3  _S439 = skyRadiance_0(ray_0->origin, surface_3, is_inside_4, _S433);
    return SkySample_x24init_0(_S433, _S439, _S435 * _S439, _S424.state);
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
    SampleBSDF _S440 = (fcptConnectHair((surface_4->hair), ((&surface_4->material)->albedo), ((&surface_4->material)->specular_tint), (in_dir_7), (light_1->dir)));
    float3  _S441 = _S440.throughput * make_float3 (_S440.pdf);
    float _S442 = light_1->density;
    float _S443 = 1.0f + _S440.pdf * _S440.pdf / (light_1->density * light_1->density);
    bool _S444;
    if(competing_0)
    {
        _S444 = _S442 > 0.0f;
    }
    else
    {
        _S444 = false;
    }
    float _S445 = _slang_select(_S444, _S443,1.0f);
    return _S441 / make_float3 (_S445) * light_1->radiance;
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_6, float3  radiance_1, float density_0, uint random_state_7)
{
    TreeSample _S446;
    (&_S446)->dir = dir_6;
    (&_S446)->radiance = radiance_1;
    (&_S446)->density = density_0;
    (&_S446)->random_state = random_state_7;
    return _S446;
}

__device__ uint pickChild(LightNode first_1, LightNode second_1, float3  p_3, float3  normal_3, float * pick_0, float * probability_3)
{
    float _S447 = importance(first_1, p_3, normal_3);
    float _S448 = importance(second_1, p_3, normal_3);
    float2  _S449 = make_float2 (_S447, _S448);
    bool _S450 = _S447 == 0.0f;
    bool _S451;
    if(_S450)
    {
        _S451 = _S448 == 0.0f;
    }
    else
    {
        _S451 = false;
    }
    if(_S451)
    {
        return 2U;
    }
    float _S452 = _S447 + _S448;
    bool _S453 = _S448 > 0.0f;
    if(_S453)
    {
        _S451 = (*pick_0 * _S452) >= _S447;
    }
    else
    {
        _S451 = false;
    }
    uint _S454 = uint(_S451);
    float _S455 = (F32_min(((*pick_0 * _S452 - float(_S454) * _S447) / _slang_vector_get_element(_S449, _S454)), (0.99999994039535522f)));
    *pick_0 = _S455;
    float _S456 = *probability_3 * (_slang_vector_get_element(_S449, _S454) / _S452);
    *probability_3 = _S456;
    return _S454;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_4, float u1_0, float u2_0)
{
    float3  _S457 = center_1 - p_4;
    float _S458 = radius_1 * radius_1 / dot_0(_S457, _S457);
    float _S459 = u1_0 * _S458 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S458), (0.0f)))))));
    float _S460 = 2.0f * u1_0;
    bool _S461 = _S458 >= 1.0f;
    float _S462 = _slang_select(_S461, _S460,_S459);
    float _S463 = (F32_sqrt(((F32_max((_S462 * (2.0f - _S462)), (0.0f))))));
    float _S464 = 6.28318548202514648f * u2_0;
    float3  _S465 = make_float3 (_S463 * (F32_cos((_S464))), 1.0f - _S462, _S463 * (F32_sin((_S464))));
    float3  _S466 = ((((_S457)) * make_float3(rnorm3df(((_S457)).x, ((_S457)).y, ((_S457)).z))));
    float3  _S467 = tangentToWorld(_S465, _S466);
    return _S467;
}

__device__ float3  pointLightRadiance(float3  color_1, float intensity_0, float radius_2)
{
    return color_1 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S468 = center_2 - ray_1->origin;
    float _S469 = dot_0(_S468, ray_1->unit_direction);
    float _S470 = dot_0(_S468, _S468) - _S469 * _S469;
    float _S471 = radius_3 * radius_3;
    bool _S472 = _S470 > _S471;
    if(_S472)
    {
        return 4.294967296e+09f;
    }
    float _S473 = (F32_sqrt((_S471 - _S470)));
    float _S474 = _S469 - _S473;
    float _S475 = _S469 + _S473;
    bool _S476 = _S474 > 0.0000152587890625f;
    bool _S477;
    if(_S476)
    {
        _S477 = _S474 < max_len_0;
    }
    else
    {
        _S477 = false;
    }
    if(_S477)
    {
        return _S474;
    }
    bool _S478 = _S475 > 0.0000152587890625f;
    if(_S478)
    {
        _S477 = _S475 < max_len_0;
    }
    else
    {
        _S477 = false;
    }
    if(_S477)
    {
        return _S475;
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
    float _S479 = sign_0(dot_0(- dir_7, n_9));
    float3  _S480 = emissive_0 * make_float3 ((F32_max((_S479), (0.0f))));
    bool _S481 = ((true));
    float3  _S482 = _slang_select(_S481, emissive_0,_S480);
    return _S482;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_2, float3  geometry_n_1, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_1)
{
    Random _S483 = pcg(init_random_state_1);
    Random _S484 = pcg(_S483.state);
    Random _S485 = pcg(_S484.state);
    float3  _S486 = make_float3 (0.0f);
    TreeSample _S487 = TreeSample_x24init_0(_S486, _S486, 0.0f, _S485.state);
    TreeSample sample_0 = _S487;
    float3  _S488 = _slang_select(sided_0, _S486,smooth_n_2);
    float3  _S489 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_2;
    float pick_1 = _S483.value;
    float probability_4 = 1.0f;
    uint n_10 = 0U;
    for(;;)
    {
        uint4  _S490 = (fcptLightNode((n_10)));
        if((_S490.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S491 = (fcptLightSecond((n_10)));
        uint _S492 = n_10 + 1U;
        LightNode _S493 = (fcptLightBounds((_S492)));
        LightNode _S494 = (fcptLightBounds((_S491)));
        uint _S495 = pickChild(_S493, _S494, origin_4, _S488, &pick_1, &probability_4);
        bool _S496 = _S495 > 1U;
        if(_S496)
        {
            return sample_0;
        }
        bool _S497 = _S495 == 1U;
        uint _S498 = _slang_select(_S497, _S491,_S492);
        n_10 = _S498;
    }
    bool _S499 = n_10 == 0U;
    bool _S500;
    if(_S499)
    {
        LightNode _S501 = (fcptLightBounds((0U)));
        float _S502 = importance(_S501, origin_4, _S488);
        _S500 = !(_S502 > 0.0f);
    }
    else
    {
        _S500 = false;
    }
    if(_S500)
    {
        return sample_0;
    }
    uint4  _S503 = (fcptLightNode((n_10)));
    FKHit _S504 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    bool _S505 = (_S503.x) == 2U;
    float3  emitter_point_0;
    float3  lift_n_0;
    float3  shadow_1;
    FKHit emitter_0;
    if(_S505)
    {
        FKLight _S506 = (fcptLight((_S503.y)));
        if(sided_0)
        {
            float _S507 = sign_0(dot_0(geometry_n_1, _S506.position - origin_4));
            float3  lift_n_1 = smooth_n_2 * make_float3 (_S507);
            float3  _S508 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            emitter_point_0 = _S508;
            lift_n_0 = lift_n_1;
        }
        else
        {
            emitter_point_0 = _S489;
            lift_n_0 = smooth_n_2;
        }
        bool _S509 = (_S506.variance) == 0.0f;
        if(_S509)
        {
            float3  _S510 = _S506.position - emitter_point_0;
            float3  _S511 = ((((_S510)) * make_float3(rnorm3df(((_S510)).x, ((_S510)).y, ((_S510)).z))));
            (&sample_0)->dir = _S511;
            float3  _S512 = _S506.color * make_float3 (_S506.intensity) / make_float3 (dot_0(_S510, _S510) * probability_4);
            (&sample_0)->radiance = _S512;
            shadow_1 = _S510;
        }
        else
        {
            float3  _S513 = sampleSphere(_S506.position, _S506.variance, emitter_point_0, _S484.value, _S485.value);
            (&sample_0)->dir = _S513;
            float _S514 = sphereDensity(_S506.position, _S506.variance, emitter_point_0);
            float _S515 = probability_4 * _S514;
            (&sample_0)->density = _S515;
            float3  _S516 = pointLightRadiance(_S506.color, _S506.intensity, _S506.variance);
            float3  _S517 = _S516 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S517;
            FKRay _S518 = Ray_x24init_0(emitter_point_0, (&sample_0)->dir);
            float _S519 = raySphere_0(_S506.position, _S506.variance, &_S518, 4.294967296e+09f);
            float3  _S520 = (&sample_0)->dir * make_float3 (_S519);
            shadow_1 = _S520;
        }
        emitter_0 = _S504;
        emitter_point_0 = _S486;
    }
    else
    {
        uint _S521 = _S503.y;
        uint _S522 = (fcptTriangleOffset((_S521)));
        uint _S523 = _S522 + _S503.z;
        Matrix<float, 3, 3>  _S524 = (fcptWorldTriangle((_S521), (_S523)));
        float _S525 = (F32_sqrt((_S484.value)));
        float2  _S526 = make_float2 (_S525 * (1.0f - _S485.value), _S525 * _S485.value);
        float3  _S527 = mul_0(make_float3 (1.0f - _S525, _S526.x, _S526.y), _S524);
        if(sided_0)
        {
            float _S528 = sign_0(dot_0(geometry_n_1, _S527 - origin_4));
            float3  lift_n_2 = smooth_n_2 * make_float3 (_S528);
            float3  _S529 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            emitter_point_0 = _S529;
            lift_n_0 = lift_n_2;
        }
        else
        {
            bool _S530 = !((dot_0(smooth_n_2, _S527 - origin_4)) > 0.0f);
            if(_S530)
            {
                return sample_0;
            }
            emitter_point_0 = _S489;
            lift_n_0 = smooth_n_2;
        }
        FKHit emitter_1 = Hit_x24init_0(_S526, _S521, _S523, 0U, 0.0f);
        float3  _S531 = _S527 - emitter_point_0;
        float3  _S532 = ((((_S531)) * make_float3(rnorm3df(((_S531)).x, ((_S531)).y, ((_S531)).z))));
        (&sample_0)->dir = _S532;
        float _S533 = solidAngle(probability_4, cross_0(_S524.rows[int(1)] - _S524.rows[int(0)], _S524.rows[int(2)] - _S524.rows[int(0)]), _S531);
        (&sample_0)->density = _S533;
        bool _S534 = (fcptShadowFirst());
        bool _S535 = !_S534;
        if(_S535)
        {
            FKSurface _S536 = (fcptLightSurfaceAt((emitter_1), (_S527), (_S485.state), ((&sample_0)->dir), (context_1->depth), (length_0(_S527 - origin_4))));
            (&sample_0)->random_state = _S536.random_state;
            float3  _S537 = emitted_0(_S536.material.emissive, (&sample_0)->dir, _S536.smooth_n);
            float3  _S538 = _slang_select(_S536.skip, _S486,_S537);
            float3  _S539 = _S538 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S539;
        }
        shadow_1 = _S531;
        emitter_0 = emitter_1;
        emitter_point_0 = _S527;
    }
    FKHit _S540 = emitter_0;
    float3  _S541 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_1, _S485.state, &_S540);
    bool _S542 = (fcptShadowFirst());
    if(_S542)
    {
        _S500 = (emitter_0.instance_index) != 4294967295U;
    }
    else
    {
        _S500 = false;
    }
    if(_S500)
    {
        _S500 = !all_0(_S541 == _S486);
    }
    else
    {
        _S500 = false;
    }
    if(_S500)
    {
        FKSurface _S543 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (_S485.state), ((&sample_0)->dir), (context_1->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S543.random_state;
        float3  _S544 = emitted_0(_S543.material.emissive, (&sample_0)->dir, _S543.smooth_n);
        float3  _S545 = _slang_select(_S543.skip, _S486,_S544);
        float3  _S546 = _S545 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S546;
    }
    float3  _S547 = (&sample_0)->radiance * _S541;
    bool _S548 = all_0(_S541 == _S486);
    float3  _S549 = _slang_select(_S548, _S486,_S547);
    (&sample_0)->radiance = _S549;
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
    float _S550 = 1.0f / (1.0f + b_0 / a_4 * (b_0 / a_4));
    bool _S551 = b_0 > 0.0f;
    float _S552 = _slang_select(_S551, _S550,1.0f);
    return _S552;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_0, float3  light_point_1)
{
    bool _S553 = vertex_0->none;
    if(_S553)
    {
        return 1.0f;
    }
    uint _S554 = (fcptLightSlot((*hit_0)));
    float _S555 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S554, light_point_1);
    float _S556 = powerHeuristic(vertex_0->pdf, _S555);
    return _S556;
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
    uint2  _S557 = (fcptEnvironmentMapSize());
    bool _S558 = all_1(_S557 > make_uint2 (1U));
    if(_S558)
    {
        float3  _S559 = (fcptEnvMapSample((dir_8), (depth_0), (lobe_0)));
        return _S559;
    }
    float3  _S560 = (fcptAmbient());
    return _S560;
}

static __device__ bool environmentMapped_0()
{
    uint2  _S561 = (fcptEnvironmentCdfSize());
    bool _S562 = !all_1(_S561 > make_uint2 (1U));
    if(_S562)
    {
        return false;
    }
    uint2  _S563 = (fcptEnvironmentMapSize());
    return all_1(_S563 > make_uint2 (1U));
}

static __device__ float escapeWeight_0(float pdf_2, float3  dir_9)
{
    bool _S564 = pdf_2 <= 0.0f;
    bool _S565;
    if(_S564)
    {
        _S565 = true;
    }
    else
    {
        bool _S566 = environmentMapped_0();
        _S565 = !_S566;
    }
    if(_S565)
    {
        return 1.0f;
    }
    float _S567 = environmentPdf_0(dir_9);
    return pdf_2 / (pdf_2 + _S567);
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
    Shift _S568;
    (&_S568)->f = f_3;
    (&_S568)->jac = jac_0;
    return _S568;
}

static __device__ uint extractBits_0(uint e_1, uint offset_0, uint count_1)
{
    return (e_1 >> offset_0) & ((1U << count_1) - 1U);
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_3, float3  origin_5, float3  smooth_n_3, float3  start_2)
{
    NEEVertex _S569;
    (&_S569)->none = none_0;
    (&_S569)->pdf = pdf_3;
    (&_S569)->origin = origin_5;
    (&_S569)->smooth_n = smooth_n_3;
    (&_S569)->start = start_2;
    return _S569;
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
    Vertex _S570;
    (&_S570)->rough = rough_0;
    (&_S570)->lobe = lobe_1;
    (&_S570)->pdf = pdf_4;
    (&_S570)->cos = cos_0;
    (&_S570)->inside = inside_0;
    return _S570;
}

__device__ uint stream(uint seed_0, uint index_0)
{
    uint _S571 = hash(index_0);
    uint _S572 = hash(seed_0 ^ _S571);
    return _S572;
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
    float3  _S573 = exp_0((make_float3 (sigma_0) - extinction_0) * make_float3 (distance_1));
    float3  _S574 = scatter_0 * _S573 / make_float3 (sigma_0);
    float3  _S575 = _slang_select(scatters_0, _S574,_S573);
    return _S575;
}

static __device__ uint arrivalLobe_0(uint b_1, uint prev_lobe_0)
{
    bool _S576 = b_1 > 0U;
    uint _S577 = _slang_select(_S576, prev_lobe_0,3U);
    return _S577;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_0, uint depth_1, uint lobe_2, bool surface_5, float length_2, float width_0, FKHit * own_0, bool fiber_0)
{
    ShadowContext _S578;
    (&_S578)->extinction_behind = extinction_behind_0;
    (&_S578)->extinction_front = extinction_front_0;
    (&_S578)->fillings = fillings_0;
    (&_S578)->side = side_0;
    (&_S578)->depth = depth_1;
    (&_S578)->lobe = lobe_2;
    (&_S578)->surface = surface_5;
    (&_S578)->length = length_2;
    (&_S578)->width = width_0;
    (&_S578)->own = *own_0;
    (&_S578)->fiber = fiber_0;
    return _S578;
}

__device__ float3  safeDivide(float3  a_5, float3  b_2)
{
    float3  _S579 = a_5 / b_2;
    float3  _S580 = make_float3 (0.0f);
    bool3  _S581 = b_2 == _S580;
    float3  _S582 = _slang_select(_S581, _S580,_S579);
    return _S582;
}

static __device__ uint insertBits_0(uint e_2, uint newbits_0, uint offset_1, uint count_2)
{
    uint _S583 = (1U << count_2) - 1U;
    return (e_2 & (~(_S583 << offset_1))) | ((newbits_0 & _S583) << offset_1);
}

__device__ Reservoir withEnd(Reservoir r_0, uint end_type_0, uint end_0, float3  f_4)
{
    Reservoir candidate_0 = r_0;
    uint _S584 = insertBits_0(r_0.path, end_0, 0U, 5U);
    uint _S585 = insertBits_0(_S584, end_type_0, 12U, 3U);
    (&candidate_0)->path = _S585;
    (&candidate_0)->f = f_4;
    return candidate_0;
}

__device__ void offer(Selection * sel_0, Reservoir candidate_1, float3  weight_0)
{
    float _S586 = rgb_to_greyscale(weight_0);
    bool _S587 = _S586 > 0.0f;
    bool _S588;
    if(_S587)
    {
        _S588 = _S586 < 3.00000000549775576e+38f;
    }
    else
    {
        _S588 = false;
    }
    bool _S589 = !_S588;
    if(_S589)
    {
        return;
    }
    bool _S590 = sel_0->sums;
    if(_S590)
    {
        float3  _S591 = sel_0->color + weight_0;
        sel_0->color = _S591;
        return;
    }
    float _S592 = sel_0->w_sum + _S586;
    sel_0->w_sum = _S592;
    float3  _S593 = sel_0->color + weight_0;
    sel_0->color = _S593;
    Random _S594 = pcg(sel_0->random_state);
    sel_0->random_state = _S594.state;
    bool _S595 = (_S594.value * sel_0->w_sum) <= _S586;
    if(_S595)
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
    Random _S596 = pcg(random_state_8);
    Random _S597 = pcg(_S596.state);
    float _S598 = 1.0f - 2.0f * _S596.value;
    float _S599 = (F32_sqrt(((F32_max((1.0f - _S598 * _S598), (0.0f))))));
    float _S600 = 6.28318548202514648f * _S597.value;
    return make_float3 (_S599 * (F32_cos((_S600))), _S599 * (F32_sin((_S600))), _S598);
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_0, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_2)
{
    BSDFMaterial _S601;
    (&_S601)->albedo = albedo_1;
    (&_S601)->emissive = emissive_1;
    (&_S601)->roughness = roughness_0;
    (&_S601)->metallic = metallic_0;
    (&_S601)->transmission = transmission_0;
    (&_S601)->ior = ior_0;
    (&_S601)->absorption = absorption_0;
    (&_S601)->specular_tint = specular_tint_0;
    (&_S601)->specular_level = specular_level_0;
    (&_S601)->translucent = translucent_0;
    (&_S601)->sheen = sheen_2;
    (&_S601)->sheen_roughness = sheen_roughness_0;
    (&_S601)->anisotropy = anisotropy_0;
    (&_S601)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S601)->tangent = tangent_2;
    return _S601;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1)
{
    FKMedium _S602;
    (&_S602)->scatter = scatter_1;
    (&_S602)->extinction = extinction_1;
    return _S602;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_4, float3  geometry_n_2, float geometry_offset_2, BSDFMaterial * material_10, bool skip_0, uint random_state_9, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0)
{
    FKSurface _S603;
    (&_S603)->smooth_n = smooth_n_4;
    (&_S603)->geometry_n = geometry_n_2;
    (&_S603)->geometry_offset = geometry_offset_2;
    (&_S603)->material = *material_10;
    (&_S603)->skip = skip_0;
    (&_S603)->random_state = random_state_9;
    (&_S603)->coverage = coverage_0;
    (&_S603)->encloses = encloses_0;
    (&_S603)->volume = *volume_0;
    (&_S603)->fills = fills_0;
    (&_S603)->hair = hair_0;
    return _S603;
}

static __device__ FKSurface emitting_0(FKSurface * surface_6, bool top_0)
{
    FKSurface lower_0 = *surface_6;
    float3  _S604 = (&surface_6->material)->emissive;
    float3  _S605 = make_float3 (0.0f);
    bool _S606 = !top_0;
    float3  _S607 = _slang_select(_S606, _S605,_S604);
    (&(&lower_0)->material)->emissive = _S607;
    return lower_0;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_7, float u_1)
{
    float _S608 = surface_7->coverage;
    bool _S609 = u_1 < _S608;
    if(_S609)
    {
        return *surface_7;
    }
    float3  _S610 = make_float3 (0.0f);
    float3  _S611 = make_float3 (1.0f);
    BSDFMaterial _S612 = Material_x24init_0(_S610, _S610, 0.0f, 0.0f, 0.0f, 0.0f, _S610, _S611, 1.0f, _S610, _S610, 0.5f, 0.0f, 0.0f, _S610);
    BSDFMaterial material_11 = _S612;
    (&material_11)->albedo = _S611;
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
    bool _S613 = transmission_1 > 0.0f;
    bool _S614;
    if(_S613)
    {
        _S614 = true;
    }
    else
    {
        _S614 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S615 = _slang_select(_S614, 1.0f,-1.0f);
    return _S615;
}

static __device__ bool arrivesBehind_0(float3  dir_10, float3  n_11)
{
    return (dot_0(dir_10, n_11)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_8, float3  dir_11)
{
    float3  _S616 = surface_8->geometry_n;
    float _S617 = facingSign((&surface_8->material)->transmission, surface_8->geometry_n, dir_11);
    FKSurface faced_0 = *surface_8;
    float3  _S618 = surface_8->smooth_n * make_float3 (_S617);
    (&faced_0)->smooth_n = _S618;
    float3  _S619 = _S616 * make_float3 (_S617);
    (&faced_0)->geometry_n = _S619;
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
    float3  _S620 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_2) * log_0(_S620));
}

__device__ float2  vertexEta(BSDFMaterial material_12, float n_dot_v_0)
{
    bool _S621 = n_dot_v_0 < 0.0f;
    float _S622 = _slang_select(_S621, material_12.ior,1.0f);
    float _S623 = _slang_select(_S621, 1.0f,material_12.ior);
    return make_float2 (_S622, _S623);
}

__device__ bool neeDecision(BSDFMaterial material_13, float n_dot_v_1, float eta_i_8, float eta_o_8)
{
    float _S624 = fresnel((F32_abs((n_dot_v_1))), eta_i_8, eta_o_8);
    float3  _S625 = mix_0(make_float3 (_S624), material_13.albedo, material_13.metallic);
    float _S626 = rgb_to_greyscale(_S625);
    float _S627 = (F32_max(((1.0f - _S626) * (1.0f - material_13.metallic) * (1.0f - material_13.transmission)), (0.0f)));
    bool _S628 = _S627 > 0.03999999910593033f;
    bool _S629;
    if(_S628)
    {
        _S629 = true;
    }
    else
    {
        _S629 = (material_13.roughness) > 0.10000000149011612f;
    }
    return _S629;
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_14)
{
    float _S630 = rgb_to_greyscale(material_14->translucent);
    return _S630 > 0.0f;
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
    MediumSides _S631;
    (&_S631)->behind = *behind_0;
    (&_S631)->front = *front_0;
    (&_S631)->fillings = fillings_1;
    (&_S631)->face = face_1;
    return _S631;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_9, FKMedium * medium_0, uint filling_0, float3  dir_12)
{
    float3  _S632 = surface_9->geometry_n;
    MediumSides _S633 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_9->geometry_n);
    MediumSides sides_0 = _S633;
    bool _S634 = surface_9->encloses;
    if(_S634)
    {
        (&sides_0)->behind = surface_9->volume;
        *&((&(&sides_0)->fillings)->x) = surface_9->fills;
        bool _S635 = (dot_0(dir_12, _S632)) > 0.0f;
        if(_S635)
        {
            float3  _S636 = make_float3 (0.0f);
            FKMedium _S637 = Medium_x24init_0(_S636, _S636);
            (&sides_0)->front = _S637;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_10, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_13, uint depth_2, uint lobe_3, float length_3, float width_1, FKHit * own_1, bool fiber_1)
{
    float3  _S638 = surface_10->geometry_n;
    ShadowContext _S639 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_10->geometry_n, depth_2, lobe_3, true, length_3, width_1, own_1, fiber_1);
    bool _S640 = surface_10->encloses;
    ShadowContext context_2;
    if(_S640)
    {
        FKSurface faced_1 = *surface_10;
        float3  _S641 = - _S638;
        float3  _S642 = _slang_select(turned_0, _S641,_S638);
        (&faced_1)->geometry_n = _S642;
        FKMedium _S643 = Medium_x24init_0(make_float3 (0.0f), extinction_2);
        FKSurface _S644 = faced_1;
        FKMedium _S645 = _S643;
        MediumSides _S646 = mediumSides_0(&_S644, &_S645, filling_1, dir_13);
        ShadowContext _S647 = ShadowContext_x24init_0(_S646.behind.extinction, _S646.front.extinction, _S646.fillings, _S638, depth_2, lobe_3, true, length_3, width_1, own_1, fiber_1);
        if(turned_0)
        {
            uint2  _S648 = _S646.fillings;
            ShadowContext _S649 = ShadowContext_x24init_0(_S646.front.extinction, _S646.behind.extinction, uint2 {_S648.y, _S648.x}, _S638, depth_2, lobe_3, true, length_3, width_1, own_1, fiber_1);
            context_2 = _S649;
        }
        else
        {
            context_2 = _S647;
        }
    }
    else
    {
        context_2 = _S639;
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

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_8, TreeSample * light_2, float3  smooth_n_5, float3  geometry_n_3, BSDFMaterial * material_15, float eta_i_9, float eta_o_9, bool competing_1, uint random_state_10)
{
    float3  _S650 = light_2->dir;
    bool _S651 = (dot_0(geometry_n_3, - in_dir_8) * dot_0(geometry_n_3, light_2->dir)) <= 0.0f;
    FixedArray<float3 , 4>  throughputs_1;
    FixedArray<float, 4>  pdfs_3;
    float3  _S652 = BSDF(in_dir_8, _S650, smooth_n_5, *material_15, eta_i_9, eta_o_9, _S651, random_state_10, &throughputs_1, &pdfs_3);
    bool _S653 = !competing_1;
    bool _S654;
    if(_S653)
    {
        _S654 = true;
    }
    else
    {
        _S654 = (light_2->density) == 0.0f;
    }
    if(_S654)
    {
        return _S652 * light_2->radiance;
    }
    float3  _S655 = make_float3 (0.0f);
    uint i_17 = 0U;
    float3  weighted_0 = _S655;
    for(;;)
    {
        if(i_17 < 4U)
        {
        }
        else
        {
            break;
        }
        bool _S656 = (pdfs_3[i_17]) > 0.0f;
        if(_S656)
        {
            float _S657 = light_2->density;
            float _S658 = pdfs_3[i_17] / light_2->density;
            float3  weighted_1 = weighted_0 + throughputs_1[i_17] * make_float3 (pdfs_3[i_17]) / make_float3 (_S657 * (1.0f + _S658 * _S658));
            weighted_0 = weighted_1;
        }
        uint i_18 = i_17 + 1U;
        i_17 = i_18;
    }
    return weighted_0 * light_2->radiance * make_float3 (light_2->density);
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_1, uint random_state_11, bool refracted_3, uint lobe_4, float pdf_5)
{
    SampleBSDF _S659;
    (&_S659)->unit_direction = unit_direction_1;
    (&_S659)->throughput = throughput_1;
    (&_S659)->random_state = random_state_11;
    (&_S659)->refracted = refracted_3;
    (&_S659)->lobe = lobe_4;
    (&_S659)->pdf = pdf_5;
    return _S659;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  n_i_8, float n_i_dot_v_5, float alpha_13, BSDFMaterial material_16, BSDFLobes lobes_9, float eta_i_10, float eta_o_10, uint random_state_12)
{
    float3  _S660 = make_float3 (1.0f);
    SampleBSDF _S661 = SampleBSDF_x24init_0(_S660, _S660, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S661;
    Random _S662 = pcg(random_state_12);
    Random _S663 = pcg(_S662.state);
    (&sample_1)->random_state = _S663.state;
    float _S664 = _S662.value;
    float _S665 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S664 * _S664))))));
    float _S666 = 6.28318548202514648f * _S663.value;
    float3  _S667 = tangentToWorld(make_float3 (_S665 * (F32_cos((_S666))), _S662.value, _S665 * (F32_sin((_S666)))), n_i_8);
    (&sample_1)->unit_direction = _S667;
    (&sample_1)->lobe = 4U;
    float3  _S668 = sheenVelvetBSDF((&sample_1)->unit_direction, n_i_8, alpha_13, material_16, lobes_9);
    (&sample_1)->throughput = _S668;
    float _S669 = sheenVelvetPDF(_S662.value, 0.0f, n_i_dot_v_5, alpha_13, lobes_9, eta_i_10, eta_o_10);
    (&sample_1)->pdf = _S669;
    return sample_1;
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S670 = (F32_sqrt((random_1_0)));
    float _S671 = 6.28318548202514648f * random_2_0;
    float _S672 = _S670 * (F32_cos((_S671)));
    float _S673 = _S670 * (F32_sin((_S671)));
    float _S674 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S672 * _S672 - _S673 * _S673))))));
    return make_float3 (_S672, _S674, _S673);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_2, float3  n_i_9, float n_i_dot_v_6, float alpha_14, BSDFMaterial material_17, BSDFLobes lobes_10, float eta_i_11, float eta_o_11, uint random_state_13)
{
    float3  _S675 = make_float3 (1.0f);
    SampleBSDF _S676 = SampleBSDF_x24init_0(_S675, _S675, 0U, false, 0U, 0.0f);
    SampleBSDF sample_2 = _S676;
    Random _S677 = pcg(random_state_13);
    Random _S678 = pcg(_S677.state);
    (&sample_2)->random_state = _S678.state;
    float3  _S679 = sampleCosWeightedHemisphere(_S677.value, _S678.value);
    bool _S680 = u_2 < (lobes_10.p_diffuse * lobes_10.translucent_share);
    float _S681 = _S679.y;
    float _S682 = - _S681;
    float _S683 = _slang_select(_S680, _S682,_S681);
    float3  _S684 = tangentToWorld(make_float3 (_S679.x, _S683, _S679.z), n_i_9);
    (&sample_2)->unit_direction = _S684;
    (&sample_2)->refracted = _S680;
    (&sample_2)->lobe = 0U;
    float3  _S685 = diffuseBSDF((&sample_2)->unit_direction, n_i_9, alpha_14, material_17, lobes_10);
    (&sample_2)->throughput = _S685;
    float _S686 = diffusePDF(_S683, 0.0f, n_i_dot_v_6, alpha_14, lobes_10, eta_i_11, eta_o_11);
    (&sample_2)->pdf = _S686;
    return sample_2;
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_3, float3  n_i_10, float n_i_dot_v_7, float alpha_15, BSDFMaterial material_18, BSDFLobes lobes_11, float eta_i_12, float eta_o_12, uint random_state_14)
{
    float3  _S687 = make_float3 (1.0f);
    SampleBSDF _S688 = SampleBSDF_x24init_0(_S687, _S687, 0U, false, 0U, 0.0f);
    SampleBSDF sample_3 = _S688;
    (&sample_3)->unit_direction = lobes_11.refracted;
    (&sample_3)->random_state = random_state_14;
    (&sample_3)->refracted = true;
    (&sample_3)->lobe = 1U;
    float3  _S689 = refractBSDF((&sample_3)->unit_direction, n_i_10, alpha_15, material_18, lobes_11);
    (&sample_3)->throughput = _S689;
    float _S690 = refractPDF(0.0f, dot_0((&sample_3)->unit_direction, ggx_n_3), n_i_dot_v_7, alpha_15, lobes_11, eta_i_12, eta_o_12);
    (&sample_3)->pdf = _S690;
    return sample_3;
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_9, float3  ggx_n_4, float3  n_i_11, float n_i_dot_v_8, float alpha_16, BSDFMaterial material_19, BSDFLobes lobes_12, float eta_i_13, float eta_o_13, uint random_state_15)
{
    float3  _S691 = make_float3 (1.0f);
    SampleBSDF _S692 = SampleBSDF_x24init_0(_S691, _S691, 0U, false, 0U, 0.0f);
    SampleBSDF sample_4 = _S692;
    float3  _S693 = reflect_0(in_dir_9, ggx_n_4);
    float3  _S694 = ((((_S693)) * make_float3(rnorm3df(((_S693)).x, ((_S693)).y, ((_S693)).z))));
    (&sample_4)->unit_direction = _S694;
    (&sample_4)->random_state = random_state_15;
    (&sample_4)->lobe = 2U;
    float3  _S695 = reflectBSDF((&sample_4)->unit_direction, n_i_11, alpha_16, material_19, lobes_12);
    (&sample_4)->throughput = _S695;
    float _S696 = reflectPDF(0.0f, 0.0f, n_i_dot_v_8, alpha_16, lobes_12, eta_i_13, eta_o_13);
    (&sample_4)->pdf = _S696;
    return sample_4;
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_10, float3  n_12, BSDFMaterial material_20, float eta_i_14, float eta_o_14, uint random_init_0, float2  screen_space_0)
{
    uint random_state_16 = random_init_0;
    float3  _S697 = negate_0(in_dir_10);
    float _S698 = dot_0(n_12, _S697);
    float _S699 = sign_0(_S698);
    float3  n_i_12 = n_12 * make_float3 (_S699);
    float _S700 = (F32_abs((_S698)));
    float _S701 = material_20.roughness;
    float _S702 = _S701 * _S701;
    AnisotropicFrame _S703 = anisotropicFrame(material_20, n_i_12);
    SheenProfile _S704 = sheenProfile(_S697, n_i_12, material_20);
    float3  _S705 = sampleHalfVector(_S697, n_i_12, _S702, _S703, &random_state_16);
    BSDFLobes _S706 = bsdfLobes(in_dir_10, _S697, n_i_12, _S705, material_20, eta_i_14, eta_o_14, _S703, _S704);
    BSDFLobes lobes_13 = _S706;
    float _S707 = translucentShare(material_20);
    (&lobes_13)->translucent_share = _S707;
    Random _S708 = pcg(random_state_16);
    random_state_16 = _S708.state;
    bool _S709 = (_S708.value) < ((&lobes_13)->p_sheen_velvet);
    if(_S709)
    {
        SampleBSDF _S710 = sheenVelvetSample(n_i_12, _S700, _S702, material_20, lobes_13, eta_i_14, eta_o_14, random_state_16);
        return _S710;
    }
    float _S711 = _S708.value - (&lobes_13)->p_sheen_velvet;
    bool _S712 = _S711 < ((&lobes_13)->p_diffuse);
    if(_S712)
    {
        SampleBSDF _S713 = diffuseSample(_S711, n_i_12, _S700, _S702, material_20, lobes_13, eta_i_14, eta_o_14, random_state_16);
        return _S713;
    }
    bool _S714 = _S711 < ((&lobes_13)->p_diffuse + (&lobes_13)->p_refract);
    if(_S714)
    {
        SampleBSDF _S715 = refractSample(_S705, n_i_12, _S700, _S702, material_20, lobes_13, eta_i_14, eta_o_14, random_state_16);
        return _S715;
    }
    SampleBSDF _S716 = reflectSample(in_dir_10, _S705, n_i_12, _S700, _S702, material_20, lobes_13, eta_i_14, eta_o_14, random_state_16);
    return _S716;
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
    bool _S717;
    bool _S718;
    bool _S719;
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
    int _S720;
    Shift ended_0;
    float density_3;
    float spread_1;
    float width_3;
    float sky_pdf_1;
    float spread_2;
    float width_4;
    uint b_4;
    float3  _S721 = make_float3 (0.0f);
    Shift _S722 = Shift_x24init_0(_S721, 0.0f);
    uint _S723 = r_1->path;
    uint _S724 = extractBits_0(r_1->path, 0U, 5U);
    uint _S725 = extractBits_0(_S723, 5U, 5U);
    uint _S726 = extractBits_0(_S723, 10U, 2U);
    uint _S727 = extractBits_0(_S723, 12U, 3U);
    bool passes_0;
    if(replay_0)
    {
        bool _S728 = _S727 == 4U;
        uint _S729 = _slang_select(_S728, 1U,0U);
        uint _S730 = _S724 + _S729;
        uint _S731 = (fcptMaxBounces());
        bool _S732 = _S727 == 1U;
        if(_S732)
        {
            passes_0 = true;
        }
        else
        {
            passes_0 = _S727 == 2U;
        }
        uint _S733 = _slang_select(passes_0, 1U,0U);
        passes_0 = _S730 > (_S731 + _S733);
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        return _S722;
    }
    uint _S734 = _S725 - 1U;
    bool _S735 = _S727 == 3U;
    uint _S736 = _slang_select(_S735, 1U,0U);
    uint _S737 = _S724 + _S736;
    bool _S738 = _S726 == 0U;
    uint _S739 = _slang_select(_S738, _S737,_S734);
    FKHit _S740 = (fcptReservoirHit((*r_1)));
    float3  _S741 = dom_0->x0;
    float3  _S742 = dom_0->x1 - dom_0->x0;
    float3  _S743 = ((((_S742)) * make_float3(rnorm3df(((_S742)).x, ((_S742)).y, ((_S742)).z))));
    FKRay _S744 = Ray_x24init_0(dom_0->x1, _S743);
    FKRay ray_2 = _S744;
    FKHit hit_1 = dom_0->hit;
    float3  scatter_in_0 = _S721;
    float3  throughput_3 = make_float3 (1.0f);
    float3  weight_1 = throughput_3;
    float3  glowed_0 = _S721;
    float3  extinction_in_0 = _S721;
    uint filling_2 = 4294967295U;
    float _S745 = dom_0->spread;
    float _S746 = dom_0->width;
    float _S747 = length_0(_S742);
    NEEVertex _S748 = NEEVertex_x24init_0(true, 0.0f, _S721, _S721, _S721);
    NEEVertex nee_vertex_0 = _S748;
    Vertex _S749 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    Vertex prev_0 = _S749;
    Reservoir _S750 = (Reservoir{});
    Reservoir chain_0 = _S750;
    uint _S751 = r_1->seed;
    (&chain_0)->seed = r_1->seed;
    (&ray_2)->origin = _S741;
    (&hit_1)->distance = _S747;
    FKMedium _S752 = (fcptCameraMedium(((&ray_2)->unit_direction), ((&hit_1)->distance), (&filling_2)));
    uint _S753 = filling_2;
    bool _S754 = (fcptVaryingUsed());
    uint _S755 = _slang_select(_S754, _S753,4294967295U);
    filling_2 = _S755;
    scatter_in_0 = _S752.scatter;
    extinction_in_0 = _S752.extinction;
    Reservoir _S756 = chain_0;
    uint _S757 = filling_2;
    for(;;)
    {
        bool _S758 = (fcptVaryingUsed());
        if(_S758)
        {
            passes_0 = _S757 != 4294967295U;
        }
        else
        {
            passes_0 = false;
        }
        if(passes_0)
        {
            float _S759 = (fcptMajorant((_S757)));
            spread_0 = _S759;
        }
        else
        {
            spread_0 = (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f;
        }
        if(replay_0)
        {
            turned_1 = 4294967295U == _S739;
        }
        else
        {
            turned_1 = false;
        }
        if(turned_1)
        {
            turned_1 = _S726 == 1U;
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
            ended_0 = _S722;
            sky_pdf_0 = 0.0f;
            spread_0 = _S745;
            width_2 = _S746;
            density_2 = 1.0f;
            throughput_2 = throughput_3;
            b_3 = 4294967295U;
            passes_0 = true;
            break;
        }
        bool _S760 = (&prev_0)->rough;
        if(_S760)
        {
            turned_1 = !(spread_0 > 0.0f);
        }
        else
        {
            turned_1 = false;
        }
        (&prev_0)->rough = turned_1;
        uint _S761 = stream(_S751, 384U);
        uint tracking_0 = _S761;
        weight_1 = throughput_3;
        glowed_0 = _S721;
        b_3 = 4294967295U;
        throughput_2 = throughput_3;
        density_2 = 1.0f;
        threshold_0 = _S745;
        width_2 = _S746;
        sky_pdf_0 = 0.0f;
        for(;;)
        {
            if(((&hit_1)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S720 = int(1);
                break;
            }
            uint _S762 = b_3 + 320U;
            bool _S763 = b_3 == 4294967295U;
            uint _S764 = _slang_select(_S763, 384U,_S762);
            uint _S765 = stream(_S751, _S764);
            Random _S766 = pcg(_S765);
            float _S767 = - (F32_log((1.0f - _S766.value))) / spread_0;
            if(passes_0)
            {
                float3  _S768 = (&ray_2)->origin;
                float3  _S769 = (&ray_2)->unit_direction;
                float _S770 = (&hit_1)->distance;
                uint _S771 = _slang_select(_S763, 0U,b_3);
                uint _S772 = (&prev_0)->lobe;
                uint _S773 = _slang_select(_S763, 3U,_S772);
                float _S774 = (fcptTrackMedium((_S757), (_S768), (_S769), (_S770), (&tracking_0), (&weight_1), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (_S771), (_S773), (_S763)));
                geometry_density_0 = _S774;
            }
            else
            {
                geometry_density_0 = _S767;
            }
            bool _S775 = !(geometry_density_0 < ((&hit_1)->distance));
            if(_S775)
            {
                _S720 = int(1);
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
                uint _S776 = b_3 + 1U;
                uint _S777 = (fcptMaxBounces());
                is_inside_5 = _S776 <= _S777;
            }
            else
            {
                is_inside_5 = false;
            }
            if(is_inside_5)
            {
                float3  _S778 = throughput_2 * glowed_0 / make_float3 (density_2);
                float3  _S779 = sel_1->glow + _S778;
                sel_1->glow = _S779;
            }
            else
            {
            }
            glowed_0 = _S721;
            uint b_5 = b_3 + 1U;
            uint _S780 = (fcptMaxBounces());
            bool _S781 = b_5 > _S780;
            if(_S781)
            {
                _S720 = int(0);
                ended_0 = _S722;
                spread_0 = threshold_0;
                geometry_density_0 = width_2;
                chain_throughput_0 = throughput_2;
                layer_0 = b_5;
                break;
            }
            float3  _S782 = (&ray_2)->origin + make_float3 (geometry_density_0) * (&ray_2)->unit_direction;
            (&ray_2)->origin = _S782;
            float3  _S783 = flightWeight_0(scatter_in_0, extinction_in_0, spread_0, geometry_density_0, true);
            float3  _S784 = weight_1;
            float3  _S785 = _slang_select(passes_0, _S784,_S783);
            float3  throughput_4 = throughput_2 * _S785;
            uint _S786 = stream(_S751, b_5 + 320U);
            tracking_0 = _S786;
            weight_1 = throughput_3;
            float width_5 = width_2 + threshold_0 * geometry_density_0;
            float _S787 = threshold_0 + 3.14159274101257324f;
            bool _S788 = !replay_0;
            if(_S788)
            {
                viewed_0 = true;
            }
            else
            {
                bool _S789 = b_5 == _S739;
                if(_S789)
                {
                    viewed_0 = !passes_0;
                }
                else
                {
                    viewed_0 = false;
                }
            }
            TreeSample _S790 = TreeSample_x24init_0(_S721, _S721, 0.0f, 0U);
            if(viewed_0)
            {
                float3  _S791 = (&ray_2)->origin;
                float3  _S792 = (&ray_2)->unit_direction;
                float3  _S793 = (&ray_2)->unit_direction;
                uint _S794 = stream(_S751, b_5 + 64U);
                float3  _S795 = extinction_in_0;
                float3  _S796 = extinction_in_0;
                uint2  _S797 = make_uint2 (_S757);
                float3  _S798 = (&ray_2)->unit_direction;
                uint _S799 = arrivalLobe_0(b_5, (&prev_0)->lobe);
                FKHit _S800 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S801 = _S800;
                ShadowContext _S802 = ShadowContext_x24init_0(_S795, _S796, _S797, _S798, b_5, _S799, false, geometry_density_0, width_5, &_S801, false);
                ShadowContext _S803 = _S802;
                TreeSample _S804 = sampleLightTree_0(_S791, _S792, _S793, 0.0f, true, _S794, &_S803);
                light_3 = _S804;
            }
            else
            {
                light_3 = _S790;
            }
            uint _S805 = (fcptMaxBounces());
            bool _S806 = b_5 < _S805;
            if(_S806)
            {
                _S717 = (light_3.density) > 0.0f;
            }
            else
            {
                _S717 = false;
            }
            float _S807 = _slang_select(_S717, 0.07957746833562851f,0.0f);
            float3  _S808 = throughput_4 * light_3.radiance;
            float _S809 = powerHeuristic(light_3.density, _S807);
            float3  _S810 = _S808 * make_float3 (0.07957746833562851f * _S809);
            float3  _S811 = _slang_select(viewed_0, _S810,_S721);
            if(replay_0)
            {
                _S718 = b_5 == _S739;
            }
            else
            {
                _S718 = false;
            }
            if(_S718)
            {
                bool _S812 = _S726 == 2U;
                if(_S812)
                {
                    float _S813 = rgb_to_greyscale(_S811);
                    passes_0 = _S813 > 0.0f;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    Shift _S814 = Shift_x24init_0(_S811, 1.0f);
                    _S720 = int(0);
                    ended_0 = _S814;
                    spread_0 = _S787;
                    geometry_density_0 = width_5;
                    chain_throughput_0 = throughput_4;
                    layer_0 = b_5;
                    break;
                }
                _S720 = int(0);
                ended_0 = _S722;
                spread_0 = _S787;
                geometry_density_0 = width_5;
                chain_throughput_0 = throughput_4;
                layer_0 = b_5;
                break;
            }
            if(replay_0)
            {
                uint _S815 = (fcptMaxBounces());
                _S719 = b_5 >= _S815;
            }
            else
            {
                _S719 = false;
            }
            if(_S719)
            {
                _S720 = int(0);
                ended_0 = _S722;
                spread_0 = _S787;
                geometry_density_0 = width_5;
                chain_throughput_0 = throughput_4;
                layer_0 = b_5;
                break;
            }
            if(_S788)
            {
                Reservoir candidate_2 = _S756;
                uint _S816 = extractBits_0(_S756.path, 10U, 2U);
                bool _S817 = _S816 == 1U;
                if(_S817)
                {
                    float3  _S818 = safeDivide(_S811, _S721);
                    (&candidate_2)->radiance = _S818;
                }
                else
                {
                    uint _S819 = insertBits_0(0U, b_5 + 1U, 5U, 5U);
                    uint _S820 = insertBits_0(_S819, 2U, 10U, 2U);
                    (&candidate_2)->path = _S820;
                }
                Reservoir _S821 = withEnd(candidate_2, 0U, b_5, _S811);
                offer(sel_1, _S821, _S811 * make_float3 (scale_1) / make_float3 (density_2));
                float _S822 = survivalProbability(throughput_4, density_2);
                uint _S823 = stream(_S751, b_5 + 128U);
                Random _S824 = pcg(_S823);
                bool _S825 = _S822 < (_S824.value);
                if(_S825)
                {
                    scatter_2 = true;
                }
                else
                {
                    uint _S826 = (fcptMaxBounces());
                    scatter_2 = b_5 >= _S826;
                }
                if(scatter_2)
                {
                    _S720 = int(0);
                    ended_0 = _S722;
                    spread_0 = _S787;
                    geometry_density_0 = width_5;
                    chain_throughput_0 = throughput_4;
                    layer_0 = b_5;
                    break;
                }
                float _S827 = density_2 * _S822;
                density_2 = _S827;
            }
            else
            {
            }
            NEEVertex _S828 = NEEVertex_x24init_0(false, 0.07957746833562851f, (&ray_2)->origin, _S721, (&ray_2)->origin);
            nee_vertex_0 = _S828;
            uint _S829 = stream(_S751, b_5);
            float3  _S830 = isotropic_0(_S829);
            (&ray_2)->unit_direction = _S830;
            Vertex _S831 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_0 = _S831;
            float _S832 = (&prev_0)->pdf;
            FKRay _S833 = ray_2;
            FKHit _S834 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S835 = (fcptTraverseInstanceBVH((_S833), (true), (4.294967296e+09f), (false), (_S834), (false)));
            hit_1 = _S835;
            b_3 = b_5;
            throughput_2 = throughput_4;
            threshold_0 = _S787;
            width_2 = width_5;
            sky_pdf_0 = _S832;
        }
        if(_S720 != int(1))
        {
            width_2 = geometry_density_0;
            throughput_2 = chain_throughput_0;
            b_3 = layer_0;
            passes_0 = true;
            break;
        }
        ended_0 = _S722;
        spread_0 = threshold_0;
        passes_0 = false;
        break;
    }
    if(passes_0)
    {
        return ended_0;
    }
    bool _S836 = b_3 == 4294967295U;
    bool _S837 = ((&hit_1)->instance_index) == 4294967295U;
    if(_S837)
    {
        bool _S838 = !(&nee_vertex_0)->none;
        float _S839 = _slang_select(_S838, sky_pdf_0,0.0f);
        float _S840 = escapeWeight_0(_S839, (&ray_2)->unit_direction);
        float3  _S841 = environment_0((&ray_2)->unit_direction, b_3, (&prev_0)->lobe);
        float3  _S842 = throughput_2 * _S841;
        if(replay_0)
        {
            bool _S843 = b_3 == _S739;
            if(_S843)
            {
                passes_0 = _S726 == 3U;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                return Shift_x24init_0(_S842 * make_float3 (_S840) / make_float3 (r_1->jac), density_2 / r_1->jac);
            }
            if(_S738)
            {
                passes_0 = _S735;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                passes_0 = b_3 == _S724;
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
                return Shift_x24init_0(_S842 * make_float3 (_S840), 1.0f);
            }
            return _S722;
        }
        Reservoir candidate_3 = chain_0;
        uint _S844 = extractBits_0((&chain_0)->path, 10U, 2U);
        bool _S845 = _S844 == 1U;
        if(_S845)
        {
            uint _S846 = extractBits_0((&chain_0)->path, 5U, 5U);
            bool _S847 = _S846 == b_3;
            float _S848 = _slang_select(_S847, 1.0f,_S840);
            float3  _S849 = safeDivide(_S842 * make_float3 (_S848), _S721);
            (&candidate_3)->radiance = _S849;
        }
        else
        {
            bool _S850 = (&prev_0)->rough;
            if(_S850)
            {
                uint _S851 = insertBits_0(0U, b_3 + 1U, 5U, 5U);
                uint _S852 = insertBits_0(_S851, 3U, 10U, 2U);
                uint _S853 = insertBits_0(_S852, (&prev_0)->lobe, 15U, 3U);
                bool _S854 = (&prev_0)->inside;
                uint _S855 = _slang_select(_S854, 1U,0U);
                uint _S856 = insertBits_0(_S853, _S855, 22U, 1U);
                (&candidate_3)->path = _S856;
                (&candidate_3)->jac = (&prev_0)->pdf;
                (&candidate_3)->dir = (&ray_2)->unit_direction;
            }
        }
        float3  _S857 = _S842 * make_float3 (_S840);
        Reservoir _S858 = withEnd(candidate_3, 3U, b_3, _S857);
        offer(sel_1, _S858, _S857 * make_float3 (scale_1) / make_float3 (density_2));
        return _S722;
    }
    float3  _S859 = (&ray_2)->origin + make_float3 ((&hit_1)->distance) * (&ray_2)->unit_direction;
    (&ray_2)->origin = _S859;
    bool _S860 = (fcptVaryingUsed());
    if(_S860)
    {
        passes_0 = filling_2 != 4294967295U;
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        bool _S861 = !replay_0;
        if(_S861)
        {
            float3  _S862 = throughput_2 * glowed_0 / make_float3 (density_2);
            float3  _S863 = sel_1->glow + _S862;
            sel_1->glow = _S863;
        }
        float3  _S864 = throughput_2 * weight_1;
        throughput_2 = _S864;
    }
    else
    {
        float3  _S865 = flightWeight_0(scatter_in_0, extinction_in_0, (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f, (&hit_1)->distance, false);
        float3  _S866 = throughput_2 * _S865;
        throughput_2 = _S866;
    }
    float _S867 = width_2 + spread_0 * (&hit_1)->distance;
    uint _S868 = b_3 + 1U;
    b_3 = _S868;
    layer_0 = 0U;
    width_2 = _S867;
    passes_0 = false;
    threshold_0 = 0.0f;
    turned_1 = false;
    is_inside_5 = false;
    chain_throughput_0 = _S721;
    float3  reconnection_0 = _S721;
    viewed_0 = _S836;
    for(;;)
    {
        bool _S869 = ((&hit_1)->is_point_light) == 1U;
        if(replay_0)
        {
            _S717 = _S726 == 1U;
        }
        else
        {
            _S717 = false;
        }
        if(_S717)
        {
            _S718 = b_3 == _S725;
        }
        else
        {
            _S718 = false;
        }
        if(_S718)
        {
            bool _S870 = ((&hit_1)->instance_index) != (_S740.instance_index);
            if(_S870)
            {
                _S719 = true;
            }
            else
            {
                _S719 = ((&hit_1)->triangle_index) != (_S740.triangle_index);
            }
        }
        else
        {
            _S719 = false;
        }
        if(_S719)
        {
            return _S722;
        }
        FKMedium _S871 = Medium_x24init_0(_S721, _S721);
        BSDFMaterial _S872 = Material_x24init_0(_S721, _S721, 0.0f, 0.0f, 0.0f, 0.0f, _S721, throughput_3, 1.0f, _S721, _S721, 0.5f, 0.0f, 0.0f, _S721);
        FKMedium _S873 = _S871;
        FKSurface _S874 = Surface_x24init_0(_S721, _S721, 0.0f, &_S872, false, 0U, 1.0f, false, &_S873, 4294967295U, _S721);
        bool _S875 = !_S869;
        bool is_inside_6;
        float3  front_n_0;
        float3  throughput_5;
        FKSurface surface_12;
        if(_S875)
        {
            uint _S876 = stream(_S751, b_3);
            uint _S877 = arrivalLobe_0(b_3, (&prev_0)->lobe);
            FKSurface _S878 = (fcptSurfaceAtPath((hit_1), ((&ray_2)->origin), (_S876), (width_2), (layer_0), (b_3), (_S877), ((&ray_2)->unit_direction)));
            bool _S879 = !passes_0;
            FKSurface _S880 = _S878;
            FKSurface _S881 = emitting_0(&_S880, _S879);
            uint _S882 = stream(_S751, b_3 + 256U);
            Random _S883 = pcg(_S882);
            FKSurface _S884 = _S881;
            FKSurface _S885 = uncovered_0(&_S884, _S883.value);
            float _S886 = facingSign(_S885.material.transmission, _S885.geometry_n, (&ray_2)->unit_direction);
            bool _S887 = _S886 < 0.0f;
            bool _S888 = (_S885.material.transmission) > 0.0f;
            if(_S888)
            {
                bool _S889 = arrivesBehind_0((&ray_2)->unit_direction, _S885.geometry_n);
                scatter_2 = _S889;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S890 = _S885;
            FKSurface _S891 = facingRay_0(&_S890, (&ray_2)->unit_direction);
            if(passes_0)
            {
                bool _S892 = arrivesBehind_0((&ray_2)->unit_direction, _S891.geometry_n);
                is_inside_6 = _S892;
            }
            else
            {
                is_inside_6 = scatter_2;
            }
            if(is_inside_6)
            {
                float3  _S893 = beerLambert((&hit_1)->distance, _S891.material.absorption);
                float3  _S894 = throughput_2 * _S893;
                front_n_0 = _S894;
            }
            else
            {
                front_n_0 = throughput_2;
            }
            bool _S895 = !_S891.skip;
            float geometry_density_1 = (F32_abs((dot_0(_S891.geometry_n, (&ray_2)->unit_direction)))) / ((&hit_1)->distance * (&hit_1)->distance);
            bool _S896 = b_3 == _S868;
            if(_S896)
            {
                float _S897 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S897;
            }
            else
            {
                geometry_density_0 = threshold_0;
            }
            float3  _S898 = front_n_0;
            float _S899 = geometry_density_0;
            scatter_2 = _S895;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S899;
            surface_12 = _S891;
            front_n_0 = _S885.smooth_n;
            throughput_5 = _S898;
            turned_1 = _S887;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            surface_12 = _S874;
            front_n_0 = _S721;
            throughput_5 = throughput_2;
            is_inside_6 = is_inside_5;
        }
        bool _S900;
        if(scatter_2)
        {
            _S900 = (&prev_0)->rough;
        }
        else
        {
            _S900 = false;
        }
        bool _S901;
        if(_S900)
        {
            _S901 = ((&prev_0)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S901 = false;
        }
        FKSurface _S902 = surface_12;
        FKSurface _S903 = surface_12;
        float _S904 = dot_0(surface_12.smooth_n, - (&ray_2)->unit_direction);
        float2  _S905 = vertexEta(_S902.material, _S904);
        bool _S906;
        if(scatter_2)
        {
            uint _S907 = (fcptMaxBounces());
            _S906 = b_3 <= _S907;
        }
        else
        {
            _S906 = false;
        }
        bool _S908;
        if(_S906)
        {
            bool _S909 = neeDecision(_S902.material, _S904, _S905.x, _S905.y);
            _S908 = _S909;
        }
        else
        {
            _S908 = false;
        }
        bool _S910;
        if(passes_0)
        {
            _S910 = true;
        }
        else
        {
            _S910 = layer_0 != 0U;
        }
        bool nee_0;
        if(_S910)
        {
            nee_0 = false;
        }
        else
        {
            nee_0 = _S908;
        }
        bool _S911 = (fcptHairUsed());
        bool _S912;
        if(_S911)
        {
            float3  _S913 = surface_12.hair;
            _S912 = (dot_0(_S913, _S913)) > 0.0f;
        }
        else
        {
            _S912 = false;
        }
        bool _S914;
        if(_S912)
        {
            _S914 = true;
        }
        else
        {
            BSDFMaterial _S915 = _S902.material;
            bool _S916 = isTranslucent_0(&_S915);
            _S914 = _S916;
        }
        bool _S917;
        if(_S914)
        {
            _S917 = true;
        }
        else
        {
            bool _S918 = (_S902.material.transmission) > 0.0f;
            if(_S918)
            {
                uint _S919 = (fcptLayers((hit_1)));
                _S917 = _S919 == 1U;
            }
            else
            {
                _S917 = false;
            }
        }
        float3  _S920 = emitted_0(_S902.material.emissive, (&ray_2)->unit_direction, front_n_0);
        float3  emission_0;
        if(_S869)
        {
            float3  _S921 = (fcptCalculatePointLightContrib(((&hit_1)->instance_index)));
            emission_0 = _S921;
        }
        else
        {
            emission_0 = _S920;
        }
        bool _S922 = !replay_0;
        bool _S923;
        if(_S922)
        {
            _S923 = true;
        }
        else
        {
            _S923 = b_3 >= _S739;
        }
        bool _S924;
        if(_S923)
        {
            float _S925 = rgb_to_greyscale(emission_0);
            _S924 = _S925 > 0.0f;
        }
        else
        {
            _S924 = false;
        }
        float3  emission_1;
        if(_S924)
        {
            NEEVertex _S926 = nee_vertex_0;
            FKHit _S927 = hit_1;
            float _S928 = emissionWeight_0(&_S926, &_S927, (&ray_2)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S928);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S929;
        if(replay_0)
        {
            _S929 = _S726 == 1U;
        }
        else
        {
            _S929 = false;
        }
        bool _S930;
        if(_S929)
        {
            _S930 = b_3 > _S725;
        }
        else
        {
            _S930 = false;
        }
        bool _S931;
        if(_S930)
        {
            _S931 = b_3 == _S724;
        }
        else
        {
            _S931 = false;
        }
        bool _S932;
        if(_S931)
        {
            bool _S933 = _S727 == 1U;
            if(_S933)
            {
                _S932 = true;
            }
            else
            {
                _S932 = _S727 == 2U;
            }
        }
        else
        {
            _S932 = false;
        }
        if(_S932)
        {
            bool _S934 = _S869 != (_S727 == 2U);
            if(_S934)
            {
                return _S722;
            }
            return Shift_x24init_0(throughput_5 * emission_1 / make_float3 (r_1->jac), density_2 / r_1->jac);
        }
        uint _S935 = extractBits_0((&chain_0)->path, 10U, 2U);
        bool _S936 = _S935 == 1U;
        Reservoir here_0 = chain_0;
        uint _S937 = insertBits_0(0U, b_3, 5U, 5U);
        uint _S938 = insertBits_0(_S937, 1U, 10U, 2U);
        uint _S939 = insertBits_0(_S938, (&prev_0)->lobe, 15U, 3U);
        bool _S940 = (&prev_0)->inside;
        uint _S941 = _slang_select(_S940, 1U,0U);
        uint _S942 = insertBits_0(_S939, _S941, 22U, 1U);
        (&here_0)->path = _S942;
        float _S943 = (&prev_0)->pdf * geometry_density_0;
        (&here_0)->jac = _S943;
        fcptWithReservoirHit((&here_0), (&hit_1));
        bool _S944;
        if(replay_0)
        {
            _S944 = _S726 == 1U;
        }
        else
        {
            _S944 = false;
        }
        bool _S945;
        if(_S944)
        {
            _S945 = b_3 == _S725;
        }
        else
        {
            _S945 = false;
        }
        bool _S946 = b_3 == _S739;
        bool _S947;
        if(_S946)
        {
            bool _S948 = !scatter_2;
            if(_S948)
            {
                _S947 = true;
            }
            else
            {
                bool _S949 = _S726 != 1U;
                if(_S949)
                {
                    _S947 = _S726 != 3U;
                }
                else
                {
                    _S947 = false;
                }
            }
        }
        else
        {
            _S947 = false;
        }
        bool _S950;
        if(_S947)
        {
            _S950 = _S726 == 2U;
        }
        else
        {
            _S950 = false;
        }
        bool _S951;
        if(_S950)
        {
            _S951 = !_S901;
        }
        else
        {
            _S951 = false;
        }
        bool _S952;
        if(_S951)
        {
            _S952 = _S727 != 4U;
        }
        else
        {
            _S952 = false;
        }
        bool _S953 = _S725 == _S724;
        bool _S954;
        if(_S953)
        {
            _S954 = _S727 == 0U;
        }
        else
        {
            _S954 = false;
        }
        bool _S955;
        if(_S954)
        {
            _S955 = ((&hit_1)->instance_index) == (_S740.instance_index);
        }
        else
        {
            _S955 = false;
        }
        bool _S956;
        if(_S955)
        {
            _S956 = ((&hit_1)->triangle_index) == (_S740.triangle_index);
        }
        else
        {
            _S956 = false;
        }
        bool _S957;
        if(_S956)
        {
            _S957 = _S901;
        }
        else
        {
            _S957 = false;
        }
        bool _S958 = _slang_select(_S945, _S957,_S952);
        bool _S959;
        if(nee_0)
        {
            _S959 = _slang_select(replay_0, _S958,scatter_2);
        }
        else
        {
            _S959 = false;
        }
        TreeSample _S960 = TreeSample_x24init_0(_S721, _S721, 0.0f, 0U);
        float3  throughput_6;
        float3  lit_0;
        if(_S959)
        {
            float3  _S961 = (&ray_2)->origin;
            if(_S912)
            {
                throughput_6 = _S721;
            }
            else
            {
                throughput_6 = _S903.smooth_n;
            }
            FKSurface _S962 = surface_12;
            uint _S963 = stream(_S751, b_3 + 64U);
            uint _S964 = arrivalLobe_0(b_3, (&prev_0)->lobe);
            FKSurface _S965 = surface_12;
            FKHit _S966 = hit_1;
            ShadowContext _S967 = shadowContext_0(&_S965, turned_1, extinction_in_0, filling_2, (&ray_2)->unit_direction, b_3, _S964, (&hit_1)->distance, width_2, &_S966, _S912);
            ShadowContext _S968 = _S967;
            TreeSample _S969 = sampleLightTree_0(_S961, throughput_6, surface_12.geometry_n, surface_12.geometry_offset, _S917, _S963, &_S968);
            bool _S970 = any_0((_S969.radiance) != _S721);
            if(_S970)
            {
                if(_S912)
                {
                    uint _S971 = (fcptMaxBounces());
                    bool _S972 = b_3 < _S971;
                    FKSurface _S973 = surface_12;
                    TreeSample _S974 = _S969;
                    float3  _S975 = hairLight_0(&_S973, (&ray_2)->unit_direction, &_S974, _S972);
                    lit_0 = _S975;
                }
                else
                {
                    float _S976 = _S905.x;
                    float _S977 = _S905.y;
                    uint _S978 = (fcptMaxBounces());
                    bool _S979 = b_3 < _S978;
                    TreeSample _S980 = _S969;
                    BSDFMaterial _S981 = _S902.material;
                    float3  _S982 = lightBSDF_0((&ray_2)->unit_direction, &_S980, _S903.smooth_n, _S962.geometry_n, &_S981, _S976, _S977, _S979, surface_12.random_state);
                    lit_0 = _S982;
                }
            }
            else
            {
                lit_0 = _S721;
            }
            light_3 = _S969;
        }
        else
        {
            light_3 = _S960;
            lit_0 = _S721;
        }
        bool _S983;
        bool viewed_1;
        bool refracted_4;
        bool wrong_side_0;
        bool _S984;
        float density_4;
        if(_S945)
        {
            bool _S985 = !_S901;
            if(_S985)
            {
                return _S722;
            }
            float3  throughput_7 = throughput_5 * make_float3 (geometry_density_0);
            float density_5 = density_2 * geometry_density_0;
            if(_S953)
            {
                _S983 = _S727 == 1U;
            }
            else
            {
                _S983 = false;
            }
            if(_S983)
            {
                return Shift_x24init_0(throughput_7 * emission_1 / make_float3 (r_1->jac), density_5 / r_1->jac);
            }
            if(_S953)
            {
                viewed_1 = _S727 == 0U;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                bool _S986 = !nee_0;
                if(_S986)
                {
                    passes_0 = true;
                }
                else
                {
                    float _S987 = rgb_to_greyscale(light_3.radiance);
                    passes_0 = !(_S987 > 0.0f);
                }
                if(passes_0)
                {
                    return _S722;
                }
                return Shift_x24init_0(throughput_7 * lit_0 / make_float3 (r_1->jac), density_5 / r_1->jac);
            }
            if(_S953)
            {
                refracted_4 = _S727 == 4U;
            }
            else
            {
                refracted_4 = false;
            }
            if(refracted_4)
            {
                bool _S988 = !nee_0;
                if(_S988)
                {
                    return _S722;
                }
                float _S989 = environmentPdf_0(r_1->dir);
                float3  _S990 = skyBSDF((&ray_2)->unit_direction, r_1->dir, surface_12, _S905, is_inside_6, _S989, surface_12.random_state);
                return Shift_x24init_0(throughput_7 * _S990 * r_1->radiance / make_float3 (r_1->jac), density_5 / r_1->jac);
            }
            uint _S991 = extractBits_0(_S723, 21U, 1U);
            bool _S992 = nee_0 != (_S991 == 1U);
            if(_S992)
            {
                return _S722;
            }
            throughput_6 = throughput_7;
            density_4 = density_5;
        }
        else
        {
            if(replay_0)
            {
                _S983 = _S946;
            }
            else
            {
                _S983 = false;
            }
            if(_S983)
            {
                bool _S993 = !scatter_2;
                if(_S993)
                {
                    viewed_1 = true;
                }
                else
                {
                    bool _S994 = _S726 != 1U;
                    if(_S994)
                    {
                        viewed_1 = _S726 != 3U;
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
                bool _S995 = _S726 == 2U;
                if(_S995)
                {
                    passes_0 = nee_0;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S901;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S727 == 4U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    uint _S996 = stream(_S751, b_3 + 448U);
                    FKRay _S997 = ray_2;
                    FKSurface _S998 = surface_12;
                    SkySample _S999 = sampleSky_0(&_S997, &_S998, _S905, is_inside_6, _S996, surface_12.random_state);
                    return Shift_x24init_0(throughput_5 * _S999.color, 1.0f);
                }
                if(_S995)
                {
                    passes_0 = nee_0;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S901;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float _S1000 = rgb_to_greyscale(light_3.radiance);
                    bool _S1001 = !(_S1000 > 0.0f);
                    if(_S1001)
                    {
                        return _S722;
                    }
                    return Shift_x24init_0(throughput_5 * lit_0, 1.0f);
                }
                if(_S738)
                {
                    passes_0 = _S727 == 2U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S869;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    return Shift_x24init_0(throughput_5 * emission_1, 1.0f);
                }
                if(_S738)
                {
                    passes_0 = _S727 == 1U;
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
                    passes_0 = !_S901;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    return Shift_x24init_0(throughput_5 * emission_1, 1.0f);
                }
                return _S722;
            }
            else
            {
                if(_S922)
                {
                    refracted_4 = scatter_2;
                }
                else
                {
                    refracted_4 = false;
                }
                if(refracted_4)
                {
                    bool _S1002 = b_3 > 0U;
                    if(_S1002)
                    {
                        Reservoir candidate_4 = chain_0;
                        if(_S936)
                        {
                            float3  _S1003 = safeDivide(throughput_5 * emission_1, chain_throughput_0);
                            (&candidate_4)->radiance = _S1003;
                        }
                        else
                        {
                            if(_S901)
                            {
                                candidate_4 = here_0;
                            }
                        }
                        float3  _S1004 = throughput_5 * emission_1;
                        Reservoir _S1005 = withEnd(candidate_4, 1U, b_3, _S1004);
                        offer(sel_1, _S1005, _S1004 * make_float3 (scale_1) / make_float3 (density_2));
                    }
                    else
                    {
                        float3  _S1006 = throughput_5 * emission_1;
                        float3  _S1007 = sel_1->glow + _S1006;
                        sel_1->glow = _S1007;
                    }
                    if(nee_0)
                    {
                        float3  _S1008 = throughput_5 * lit_0;
                        Reservoir candidate_5 = chain_0;
                        if(_S936)
                        {
                            float3  _S1009 = safeDivide(_S1008, chain_throughput_0);
                            (&candidate_5)->radiance = _S1009;
                        }
                        else
                        {
                            if(_S901)
                            {
                                candidate_5 = here_0;
                                uint _S1010 = insertBits_0((&candidate_5)->path, 1U, 21U, 1U);
                                (&candidate_5)->path = _S1010;
                                (&candidate_5)->dir = light_3.dir;
                                (&candidate_5)->radiance = light_3.radiance;
                            }
                            else
                            {
                                uint _S1011 = insertBits_0(0U, b_3 + 1U, 5U, 5U);
                                uint _S1012 = insertBits_0(_S1011, 2U, 10U, 2U);
                                (&candidate_5)->path = _S1012;
                            }
                        }
                        Reservoir _S1013 = withEnd(candidate_5, 0U, b_3, _S1008);
                        offer(sel_1, _S1013, _S1008 * make_float3 (scale_1) / make_float3 (density_2));
                    }
                    if(nee_0)
                    {
                        if(_S912)
                        {
                            wrong_side_0 = false;
                        }
                        else
                        {
                            bool _S1014 = environmentMapped_0();
                            wrong_side_0 = _S1014;
                        }
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        uint _S1015 = (fcptMaxBounces());
                        _S984 = b_3 < _S1015;
                    }
                    else
                    {
                        _S984 = false;
                    }
                    if(_S984)
                    {
                        uint _S1016 = stream(_S751, b_3 + 448U);
                        FKRay _S1017 = ray_2;
                        FKSurface _S1018 = surface_12;
                        SkySample _S1019 = sampleSky_0(&_S1017, &_S1018, _S905, is_inside_6, _S1016, surface_12.random_state);
                        float3  _S1020 = throughput_5 * _S1019.color;
                        Reservoir candidate_6 = chain_0;
                        if(_S936)
                        {
                            float3  _S1021 = safeDivide(_S1020, chain_throughput_0);
                            (&candidate_6)->radiance = _S1021;
                        }
                        else
                        {
                            if(_S901)
                            {
                                candidate_6 = here_0;
                                uint _S1022 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S1022;
                                (&candidate_6)->dir = _S1019.dir;
                                (&candidate_6)->radiance = _S1019.radiance;
                            }
                            else
                            {
                                uint _S1023 = insertBits_0(0U, b_3 + 1U, 5U, 5U);
                                uint _S1024 = insertBits_0(_S1023, 2U, 10U, 2U);
                                (&candidate_6)->path = _S1024;
                            }
                        }
                        Reservoir _S1025 = withEnd(candidate_6, 4U, b_3, _S1020);
                        offer(sel_1, _S1025, _S1020 * make_float3 (scale_1) / make_float3 (density_2));
                    }
                }
            }
            throughput_6 = throughput_5;
            density_4 = density_2;
        }
        if(scatter_2)
        {
            uint _S1026 = (fcptMaxBounces());
            _S983 = b_3 <= _S1026;
        }
        else
        {
            _S983 = false;
        }
        bool _S1027;
        bool _S1028;
        bool _S1029;
        bool straight_0;
        bool _S1030;
        bool _S1031;
        bool _S1032;
        bool _S1033;
        bool _S1034;
        bool _S1035;
        bool _S1036;
        bool _S1037;
        bool _S1038;
        bool _S1039;
        bool _S1040;
        bool _S1041;
        bool _S1042;
        bool _S1043;
        bool _S1044;
        bool _S1045;
        bool _S1046;
        bool _S1047;
        float density_6;
        float sky_pdf_2;
        float spread_3;
        uint b_6;
        float3  throughput_8;
        float3  throughput_9;
        float3  throughput_10;
        if(_S983)
        {
            if(replay_0)
            {
                viewed_1 = _S946;
            }
            else
            {
                viewed_1 = false;
            }
            uint _S1048 = extractBits_0(_S723, 15U, 3U);
            uint _S1049 = extractBits_0(_S723, 18U, 3U);
            uint _S1050 = _slang_select(_S945, _S1049,_S1048);
            float3  _S1051 = r_1->dir;
            bool refracted_5 = _S1050 == 1U;
            SampleBSDF _S1052 = SampleBSDF_x24init_0(_S721, _S721, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_5 = _S1052;
            float3  reconnection_1;
            if(viewed_1)
            {
                uint _S1053 = extractBits_0(_S723, 22U, 1U);
                bool _S1054 = is_inside_6 != (_S1053 == 1U);
                if(_S1054)
                {
                    return _S722;
                }
                bool _S1055 = _S726 == 1U;
                if(_S1055)
                {
                    float3  _S1056 = (fcptHitPosition((_S740)));
                    throughput_8 = _S1056;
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
                    BSDFMaterial _S1057 = _S902.material;
                    bool _S1058 = isTranslucent_0(&_S1057);
                    if(_S1058)
                    {
                        refracted_4 = _S1050 == 0U;
                    }
                    else
                    {
                        refracted_4 = false;
                    }
                    if(refracted_4)
                    {
                        float3  _S1059 = throughput_8 - (&ray_2)->origin;
                        float3  _S1060 = _slang_select(_S1055, _S1059,_S1051);
                        wrong_side_0 = (dot_0(_S903.smooth_n, _S1060) * _S904) < 0.0f;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    refracted_4 = wrong_side_0;
                }
                if(_S1055)
                {
                    float3  _S1061 = (&ray_2)->origin;
                    FKSurface _S1062 = surface_12;
                    float3  _S1063 = - _S903.smooth_n;
                    bool _S1064 = is_inside_6 != refracted_4;
                    float3  _S1065 = _slang_select(_S1064, _S1063,_S903.smooth_n);
                    float3  _S1066 = throughput_8 - (_S1061 + make_float3 (_S1062.geometry_offset) * _S1065);
                    float3  _S1067 = ((((_S1066)) * make_float3(rnorm3df(((_S1066)).x, ((_S1066)).y, ((_S1066)).z))));
                    reconnection_1 = _S1067;
                }
                else
                {
                    reconnection_1 = _S1051;
                }
                if(_S912)
                {
                    wrong_side_0 = false;
                }
                else
                {
                    bool _S1068 = wrongSide_0(is_inside_6, refracted_4, reconnection_1, surface_12.geometry_n);
                    wrong_side_0 = _S1068;
                }
                if(wrong_side_0)
                {
                    return _S722;
                }
                float3  _S1069 = throughput_8;
                throughput_8 = reconnection_1;
                b_6 = _S1050;
                wrong_side_0 = false;
                reconnection_1 = _S1069;
            }
            else
            {
                bool _S1070 = !_S945;
                if(_S1070)
                {
                    SampleBSDF bsdf_sampled_0;
                    SampleBSDF _S1071;
                    if(_S912)
                    {
                        SampleBSDF _S1072 = (fcptSampleHair((surface_12.hair), (_S902.material.albedo), (_S902.material.specular_tint), ((&ray_2)->unit_direction), (surface_12.random_state)));
                        _S1071 = _S1072;
                    }
                    else
                    {
                        SampleBSDF _S1073 = sampleBSDF((&ray_2)->unit_direction, _S903.smooth_n, _S902.material, _S905.x, _S905.y, surface_12.random_state, make_float2 (0.0f));
                        _S1071 = _S1073;
                    }
                    bsdf_sampled_0 = _S1071;
                    if(_S912)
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
                            return _S722;
                        }
                        break;
                    }
                    if(_S912)
                    {
                        wrong_side_0 = false;
                    }
                    else
                    {
                        bool _S1074 = wrongSide_0(is_inside_6, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, surface_12.geometry_n);
                        wrong_side_0 = _S1074;
                    }
                    if(wrong_side_0)
                    {
                        _S984 = (_S902.material.transmission) > 0.0f;
                    }
                    else
                    {
                        _S984 = false;
                    }
                    if(_S984)
                    {
                        SampleBSDF _S1075 = sampleBSDF((&bsdf_sampled_0)->unit_direction, surface_12.geometry_n, _S902.material, _S905.x, _S905.y, (&bsdf_sampled_0)->random_state, make_float2 (0.0f));
                        (&bsdf_sampled_0)->unit_direction = _S1075.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S1075.refracted;
                        (&bsdf_sampled_0)->throughput = _S1075.throughput;
                        (&bsdf_sampled_0)->lobe = _S1075.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S1076 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, surface_12.geometry_n)) * surface_12.geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S1076;
                        }
                    }
                    uint _S1077 = (&bsdf_sampled_0)->lobe;
                    float3  _S1078 = (&bsdf_sampled_0)->unit_direction;
                    bool _S1079 = (&bsdf_sampled_0)->refracted;
                    lobe_5 = bsdf_sampled_0;
                    float _S1080 = (&bsdf_sampled_0)->pdf;
                    float _S1081 = _slang_select(wrong_side_0, 0.0f,_S1080);
                    (&lobe_5)->pdf = _S1081;
                    throughput_8 = _S1078;
                    b_6 = _S1077;
                    refracted_4 = _S1079;
                }
                else
                {
                    throughput_8 = _S1051;
                    b_6 = _S1050;
                    wrong_side_0 = false;
                    refracted_4 = refracted_5;
                }
                reconnection_1 = reconnection_0;
            }
            if(viewed_1)
            {
                _S984 = true;
            }
            else
            {
                _S984 = _S945;
            }
            float3  chain_throughput_1;
            if(_S984)
            {
                if(_S912)
                {
                    SampleBSDF _S1082 = (fcptConnectHair((surface_12.hair), (_S902.material.albedo), (_S902.material.specular_tint), ((&ray_2)->unit_direction), (throughput_8)));
                    lobe_5 = _S1082;
                }
                else
                {
                    float3  _S1083 = (&ray_2)->unit_direction;
                    float _S1084 = sign_0(_S904);
                    float3  _S1085 = _S903.smooth_n * make_float3 (_S1084);
                    float _S1086 = dot_0(_S1085, throughput_8);
                    float _S1087 = _S902.material.roughness;
                    float _S1088 = _S1087 * _S1087;
                    AnisotropicFrame _S1089 = anisotropicFrame(_S902.material, _S1085);
                    float3  _S1090 = negate_0(_S1083);
                    SheenProfile _S1091 = sheenProfile(_S1090, _S1085, _S902.material);
                    float3  _S1092 = reflectedHalf(_S1083, throughput_8);
                    bool _S1093 = b_6 == 1U;
                    if(_S1093)
                    {
                        float3  _S1094 = refractedHalf(_S1083, throughput_8, _S903.smooth_n, _S905.x, _S905.y);
                        throughput_9 = _S1094;
                    }
                    else
                    {
                        throughput_9 = _S1092;
                    }
                    bool _S1095 = b_6 == 0U;
                    if(_S1095)
                    {
                        float3  _S1096 = sampledHalf(_S1083, _S903.smooth_n, _S902.material, surface_12.random_state, _S1089);
                        throughput_10 = _S1096;
                    }
                    else
                    {
                        throughput_10 = throughput_9;
                    }
                    float3  _S1097 = negate_0(_S1083);
                    float _S1098 = _S905.x;
                    float _S1099 = _S905.y;
                    BSDFLobes _S1100 = bsdfLobes(_S1083, _S1097, _S1085, throughput_10, _S902.material, _S1098, _S1099, _S1089, _S1091);
                    BSDFLobes lobe_terms_1 = _S1100;
                    float _S1101 = translucentShare(_S902.material);
                    (&lobe_terms_1)->translucent_share = _S1101;
                    switch(b_6)
                    {
                    case 0U:
                        {
                            float _S1102 = diffusePDF(_S1086, 0.0f, (F32_abs((_S904))), _S1088, lobe_terms_1, _S1098, _S1099);
                            float3  _S1103 = diffuseBSDF(throughput_8, _S1085, _S1088, _S902.material, lobe_terms_1);
                            density_6 = _S1102;
                            chain_throughput_1 = _S1103;
                            break;
                        }
                    case 1U:
                        {
                            float _S1104 = refractPDF(_S1086, dot_0(throughput_8, throughput_10), (F32_abs((_S904))), _S1088, lobe_terms_1, _S1098, _S1099);
                            float3  _S1105 = refractBSDF(throughput_8, _S1085, _S1088, _S902.material, lobe_terms_1);
                            density_6 = _S1104;
                            chain_throughput_1 = _S1105;
                            break;
                        }
                    case 4U:
                        {
                            float _S1106 = sheenVelvetPDF(_S1086, 0.0f, (F32_abs((_S904))), _S1088, lobe_terms_1, _S1098, _S1099);
                            float3  _S1107 = sheenVelvetBSDF(throughput_8, _S1085, _S1088, _S902.material, lobe_terms_1);
                            density_6 = _S1106;
                            chain_throughput_1 = _S1107;
                            break;
                        }
                    default:
                        {
                            float _S1108 = reflectPDF(_S1086, 0.0f, (F32_abs((_S904))), _S1088, lobe_terms_1, _S1098, _S1099);
                            float3  _S1109 = reflectBSDF(throughput_8, _S1085, _S1088, _S902.material, lobe_terms_1);
                            density_6 = _S1108;
                            chain_throughput_1 = _S1109;
                            break;
                        }
                    }
                    bool _S1110 = density_6 > 0.0f;
                    if(_S1110)
                    {
                        SampleBSDF _S1111 = SampleBSDF_x24init_0(throughput_8, chain_throughput_1, surface_12.random_state, _S1093, b_6, density_6);
                        lobe_5 = _S1111;
                    }
                }
            }
            bool _S1112 = b_6 == 0U;
            if(_S1112)
            {
                _S1027 = true;
            }
            else
            {
                _S1027 = b_6 == 4U;
            }
            if(_S912)
            {
                _S1028 = false;
            }
            else
            {
                bool _S1113 = !_S1027;
                if(_S1113)
                {
                    bool _S1114 = (_S902.material.roughness) == 0.0f;
                    if(_S1114)
                    {
                        _S1028 = true;
                    }
                    else
                    {
                        bool _S1115 = b_6 == 1U;
                        if(_S1115)
                        {
                            _S1028 = (_S905.x) == (_S905.y);
                        }
                        else
                        {
                            _S1028 = false;
                        }
                    }
                }
                else
                {
                    _S1028 = false;
                }
            }
            bool _S1116 = !_S912;
            if(_S1116)
            {
                _S1029 = b_6 == 1U;
            }
            else
            {
                _S1029 = false;
            }
            if(_S1029)
            {
                straight_0 = (_S902.material.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_0)
            {
                _S1030 = _S1116;
            }
            else
            {
                _S1030 = false;
            }
            if(_S1030)
            {
                _S1031 = b_6 == 1U;
            }
            else
            {
                _S1031 = false;
            }
            if(_S1031)
            {
                _S1032 = (_S905.x) == (_S905.y);
            }
            else
            {
                _S1032 = false;
            }
            BSDFMaterial _S1117 = _S902.material;
            bool _S1118 = isTranslucent_0(&_S1117);
            if(_S1118)
            {
                _S1033 = _S1112;
            }
            else
            {
                _S1033 = false;
            }
            if(_S1033)
            {
                _S1034 = (dot_0(throughput_8, surface_12.geometry_n)) < 0.0f;
            }
            else
            {
                _S1034 = false;
            }
            if(nee_0)
            {
                _S1035 = !_S1028;
            }
            else
            {
                _S1035 = false;
            }
            if(_S1035)
            {
                _S1036 = !wrong_side_0;
            }
            else
            {
                _S1036 = false;
            }
            if(_S1036)
            {
                float _S1119 = (&lobe_5)->pdf;
                float3  _S1120 = (&ray_2)->origin;
                float3  _S1121 = _slang_select(_S917, _S721,_S903.smooth_n);
                float3  _S1122 = (&ray_2)->origin;
                FKSurface _S1123 = surface_12;
                float3  _S1124 = - _S903.smooth_n;
                float3  _S1125 = _slang_select(_S1034, _S1124,_S903.smooth_n);
                NEEVertex _S1126 = NEEVertex_x24init_0(false, _S1119, _S1120, _S1121, _S1122 + make_float3 (_S1123.geometry_offset) * _S1125);
                nee_vertex_0 = _S1126;
            }
            else
            {
                if(_S912)
                {
                    _S1037 = true;
                }
                else
                {
                    bool _S1127 = b_6 != 1U;
                    if(_S1127)
                    {
                        _S1037 = true;
                    }
                    else
                    {
                        _S1037 = (_S905.x) != (_S905.y);
                    }
                }
                if(_S1037)
                {
                    (&nee_vertex_0)->none = true;
                }
            }
            bool _S1128 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1128)
            {
                if(_S1027)
                {
                    _S1037 = true;
                }
                else
                {
                    _S1037 = ((&lobe_5)->pdf * (&prev_0)->cos / ((&hit_1)->distance * (&hit_1)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S1037 = false;
            }
            bool _S1129 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1129)
            {
                if(_S1027)
                {
                    _S1038 = true;
                }
                else
                {
                    _S1038 = (_S902.material.roughness) >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1038 = false;
            }
            if(_S945)
            {
                bool _S1130 = !_S1037;
                if(_S1130)
                {
                    return _S722;
                }
                bool _S1131 = _S727 != 1U;
                if(_S1131)
                {
                    _S1039 = _S727 != 2U;
                }
                else
                {
                    _S1039 = false;
                }
                if(_S1039)
                {
                    if(_S953)
                    {
                        passes_0 = _S735;
                    }
                    else
                    {
                        passes_0 = false;
                    }
                    if(passes_0)
                    {
                        float _S1132 = (&lobe_5)->pdf;
                        float _S1133 = _slang_select(nee_0, _S1132,0.0f);
                        float _S1134 = escapeWeight_0(_S1133, _S1051);
                        density_6 = _S1134;
                    }
                    else
                    {
                        density_6 = 1.0f;
                    }
                    return Shift_x24init_0(throughput_6 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf)) * r_1->radiance * make_float3 (density_6) / make_float3 (r_1->jac), density_4 * (&lobe_5)->pdf / r_1->jac);
                }
                float3  _S1135 = throughput_6 * make_float3 ((&lobe_5)->pdf);
                float _S1136 = density_4 * (&lobe_5)->pdf;
                throughput_9 = _S1135;
                density_6 = _S1136;
            }
            else
            {
                throughput_9 = throughput_6;
                density_6 = density_4;
            }
            uint _S1137 = (fcptLayers((hit_1)));
            bool _S1138 = _S1137 > 1U;
            if(_S1138)
            {
                _S1039 = (b_6 == 1U) != passes_0;
            }
            else
            {
                _S1039 = false;
            }
            if(viewed_1)
            {
                _S1040 = _S1039;
            }
            else
            {
                _S1040 = false;
            }
            if(_S1040)
            {
                return _S722;
            }
            if(replay_0)
            {
                _S1041 = b_3 <= _S739;
            }
            else
            {
                _S1041 = false;
            }
            if(_S1041)
            {
                _S1042 = _S901;
            }
            else
            {
                _S1042 = false;
            }
            if(_S1042)
            {
                _S1043 = _S1037;
            }
            else
            {
                _S1043 = false;
            }
            if(_S1043)
            {
                _S1044 = true;
            }
            else
            {
                if(viewed_1)
                {
                    _S1044 = !_S1038;
                }
                else
                {
                    _S1044 = false;
                }
            }
            if(_S1044)
            {
                return _S722;
            }
            if(viewed_1)
            {
                float3  _S1139 = throughput_9 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf));
                float _S1140 = (&lobe_5)->pdf;
                throughput_10 = _S1139;
                sky_pdf_2 = _S1140;
            }
            else
            {
                float3  _S1141 = throughput_9 * max_0((&lobe_5)->throughput, _S721);
                throughput_10 = _S1141;
                sky_pdf_2 = density_6;
            }
            if(_S922)
            {
                _S1045 = !_S936;
            }
            else
            {
                _S1045 = false;
            }
            if(_S1045)
            {
                _S1046 = _S901;
            }
            else
            {
                _S1046 = false;
            }
            if(_S1046)
            {
                _S1047 = _S1037;
            }
            else
            {
                _S1047 = false;
            }
            if(_S1047)
            {
                chain_0 = here_0;
                uint _S1142 = insertBits_0((&chain_0)->path, b_6, 18U, 3U);
                uint _S1143 = _slang_select(nee_0, 1U,0U);
                uint _S1144 = insertBits_0(_S1142, _S1143, 21U, 1U);
                (&chain_0)->path = _S1144;
                float _S1145 = (&chain_0)->jac * (&lobe_5)->pdf;
                (&chain_0)->jac = _S1145;
                (&chain_0)->dir = throughput_8;
                chain_throughput_1 = throughput_10;
            }
            else
            {
                chain_throughput_1 = chain_throughput_0;
            }
            FKSurface _S1146 = surface_12;
            Vertex _S1147 = Vertex_x24init_0(_S1038, b_6, (&lobe_5)->pdf, (F32_abs((dot_0(surface_12.geometry_n, throughput_8)))), is_inside_6);
            prev_0 = _S1147;
            float _S1148 = (&lobe_5)->pdf;
            bool _S1149 = b_6 == 1U;
            bool _S1150;
            if(_S1149)
            {
                _S1150 = (_S905.x) == (_S905.y);
            }
            else
            {
                _S1150 = false;
            }
            float sky_pdf_3 = _slang_select(_S1150, sky_pdf_0,_S1148);
            float _S1151 = _slang_select(_S912, 0.0f,sky_pdf_3);
            float _S1152 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_5)->pdf))))), (3.14159274101257324f)));
            bool _S1153 = !_S1028;
            float _S1154 = _slang_select(_S1153, _S1152,0.0f);
            float _S1155 = spread_0 + _S1154;
            bool _S1156;
            if(refracted_4)
            {
                _S1156 = !_S1034;
            }
            else
            {
                _S1156 = false;
            }
            bool is_inside_7;
            if(_S1156)
            {
                bool _S1157 = !is_inside_6;
                is_inside_7 = _S1157;
            }
            else
            {
                is_inside_7 = is_inside_6;
            }
            FKSurface _S1158 = surface_12;
            bool _S1159 = boundsVolume_0(&_S1158);
            bool _S1160;
            if(_S1159)
            {
                _S1160 = !_S1039;
            }
            else
            {
                _S1160 = false;
            }
            if(_S1160)
            {
                FKSurface faced_2 = surface_12;
                float3  _S1161 = - _S1146.geometry_n;
                float3  _S1162 = _slang_select(turned_1, _S1161,_S1146.geometry_n);
                (&faced_2)->geometry_n = _S1162;
                FKMedium _S1163 = Medium_x24init_0(scatter_in_0, extinction_in_0);
                FKSurface _S1164 = faced_2;
                FKMedium _S1165 = _S1163;
                MediumSides _S1166 = mediumSides_0(&_S1164, &_S1165, filling_2, (&ray_2)->unit_direction);
                bool _S1167 = ((dot_0(throughput_8, _S1146.geometry_n)) > 0.0f) == ((dot_0(_S1146.geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S1168 = _slang_select(_S1167, _S1166.front.scatter,_S1166.behind.scatter);
                scatter_in_0 = _S1168;
                float3  _S1169 = _slang_select(_S1167, _S1166.front.extinction,_S1166.behind.extinction);
                extinction_in_0 = _S1169;
                uint _S1170 = _S1166.fillings.x;
                uint _S1171 = _S1166.fillings.y;
                uint _S1172 = _slang_select(_S1167, _S1171,_S1170);
                bool _S1173 = (fcptVaryingUsed());
                uint _S1174 = _slang_select(_S1173, _S1172,4294967295U);
                filling_2 = _S1174;
            }
            (&ray_2)->unit_direction = throughput_8;
            bool _S1175 = !_S1039;
            if(_S1175)
            {
                FKSurface _S1176 = surface_12;
                float _S1177 = _slang_select(straight_0, 0.0f,_S1176.geometry_offset);
                float3  _S1178 = - _S903.smooth_n;
                bool _S1179 = is_inside_7 != _S1034;
                float3  _S1180 = _slang_select(_S1179, _S1178,_S903.smooth_n);
                float3  _S1181 = (&ray_2)->origin + make_float3 (_S1177) * _S1180;
                (&ray_2)->origin = _S1181;
            }
            throughput_9 = throughput_10;
            chain_throughput_0 = chain_throughput_1;
            density_6 = sky_pdf_2;
            passes_0 = _S1039;
            viewed_1 = _S1032;
            sky_pdf_2 = _S1151;
            spread_3 = _S1155;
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
        uint _S1182 = (fcptMaxBounces());
        bool _S1183 = b_3 >= _S1182;
        if(_S1183)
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
                uint _S1184 = (fcptMaxBounces());
                wrong_side_0 = b_3 > _S1184;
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
            return _S722;
        }
        float density_7;
        if(_S922)
        {
            if(_S869)
            {
                float3  _S1185 = throughput_9 * emission_1;
                Reservoir candidate_7 = chain_0;
                uint _S1186 = extractBits_0((&chain_0)->path, 10U, 2U);
                bool _S1187 = _S1186 == 1U;
                if(_S1187)
                {
                    float3  _S1188 = safeDivide(_S1185, chain_throughput_0);
                    (&candidate_7)->radiance = _S1188;
                }
                Reservoir _S1189 = withEnd(candidate_7, 2U, b_3, _S1185);
                offer(sel_1, _S1189, _S1185 * make_float3 (scale_1) / make_float3 (density_6));
            }
            if(_S869)
            {
                _S984 = true;
            }
            else
            {
                _S984 = scatter_2;
            }
            if(_S984)
            {
                float _S1190 = survivalProbability(throughput_9, density_6);
                density_7 = _S1190;
            }
            else
            {
                density_7 = 1.0f;
            }
            uint _S1191 = stream(_S751, b_3 + 128U);
            Random _S1192 = pcg(_S1191);
            bool _S1193 = density_7 < (_S1192.value);
            if(_S1193)
            {
                _S1027 = true;
            }
            else
            {
                _S1027 = refracted_4;
            }
            if(_S1027)
            {
                break;
            }
            float _S1194 = density_6 * density_7;
            density_7 = _S1194;
        }
        else
        {
            density_7 = density_6;
        }
        uint _S1195 = layer_0 ^ 1U;
        uint _S1196 = _slang_select(passes_0, _S1195,0U);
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
            uint _S1197 = b_6 + 1U;
            b_3 = _S1197;
            layer_0 = _S1196;
            continue;
        }
        FKRay _S1198 = ray_2;
        float _S1199 = distance_3(reconnection_0, (&ray_2)->origin) * 1.0010000467300415f;
        if(replay_0)
        {
            _S984 = _S946;
        }
        else
        {
            _S984 = false;
        }
        if(_S984)
        {
            _S1027 = _S726 == 1U;
        }
        else
        {
            _S1027 = false;
        }
        float _S1200 = _slang_select(_S1027, _S1199,4.294967296e+09f);
        bool _S1201 = !_S912;
        if(straight_0)
        {
            _S1028 = true;
        }
        else
        {
            _S1028 = _S912;
        }
        FKHit _S1202;
        if(_S1028)
        {
            _S1202 = hit_1;
        }
        else
        {
            _S1202 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
        }
        FKHit _S1203 = (fcptTraverseInstanceBVH((_S1198), (_S875), (_S1200), (_S1201), (_S1202), (viewed_1)));
        hit_1 = _S1203;
        if(replay_0)
        {
            _S1029 = _S946;
        }
        else
        {
            _S1029 = false;
        }
        if(_S1029)
        {
            _S1030 = _S726 == 1U;
        }
        else
        {
            _S1030 = false;
        }
        if(_S1030)
        {
            _S1031 = ((&hit_1)->instance_index) == (_S740.instance_index);
        }
        else
        {
            _S1031 = false;
        }
        if(_S1031)
        {
            _S1032 = ((&hit_1)->triangle_index) == (_S740.triangle_index);
        }
        else
        {
            _S1032 = false;
        }
        if(_S1032)
        {
            (&hit_1)->uv = _S740.uv;
            float _S1204 = distance_3(reconnection_0, (&ray_2)->origin);
            (&hit_1)->distance = _S1204;
        }
        if(replay_0)
        {
            _S1033 = _S946;
        }
        else
        {
            _S1033 = false;
        }
        if(_S1033)
        {
            _S1034 = _S726 == 3U;
        }
        else
        {
            _S1034 = false;
        }
        if(_S1034)
        {
            _S1035 = ((&hit_1)->instance_index) != 4294967295U;
        }
        else
        {
            _S1035 = false;
        }
        if(_S1035)
        {
            return _S722;
        }
        Reservoir _S1205 = chain_0;
        uint _S1206 = filling_2;
        for(;;)
        {
            bool _S1207 = (fcptVaryingUsed());
            if(_S1207)
            {
                _S1036 = _S1206 != 4294967295U;
            }
            else
            {
                _S1036 = false;
            }
            float _S1208;
            if(_S1036)
            {
                float _S1209 = (fcptMajorant((_S1206)));
                _S1208 = _S1209;
            }
            else
            {
                _S1208 = (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f;
            }
            if(replay_0)
            {
                _S1037 = _S946;
            }
            else
            {
                _S1037 = false;
            }
            if(_S1037)
            {
                _S1038 = _S726 == 1U;
            }
            else
            {
                _S1038 = false;
            }
            if(_S1038)
            {
                _S1039 = _S1208 > 0.0f;
            }
            else
            {
                _S1039 = false;
            }
            if(_S1039)
            {
                ended_0 = _S722;
                sky_pdf_1 = sky_pdf_2;
                spread_1 = spread_3;
                width_3 = width_2;
                density_3 = density_7;
                throughput_10 = throughput_9;
                b_6 = b_3;
                _S1040 = true;
                break;
            }
            bool _S1210 = (&prev_0)->rough;
            if(_S1210)
            {
                _S1040 = !(_S1208 > 0.0f);
            }
            else
            {
                _S1040 = false;
            }
            (&prev_0)->rough = _S1040;
            uint _S1211 = b_3 + 320U;
            bool _S1212 = b_3 == 4294967295U;
            uint _S1213 = _slang_select(_S1212, 384U,_S1211);
            uint _S1214 = stream(_S751, _S1213);
            uint tracking_1 = _S1214;
            weight_1 = throughput_3;
            glowed_0 = _S721;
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
                    _S720 = int(2);
                    break;
                }
                uint _S1215 = b_6 + 320U;
                bool _S1216 = b_6 == 4294967295U;
                uint _S1217 = _slang_select(_S1216, 384U,_S1215);
                uint _S1218 = stream(_S751, _S1217);
                Random _S1219 = pcg(_S1218);
                float _S1220 = - (F32_log((1.0f - _S1219.value))) / _S1208;
                if(_S1036)
                {
                    float3  _S1221 = (&ray_2)->origin;
                    float3  _S1222 = (&ray_2)->unit_direction;
                    float _S1223 = (&hit_1)->distance;
                    uint _S1224 = _slang_select(_S1216, 0U,b_6);
                    uint _S1225 = (&prev_0)->lobe;
                    uint _S1226 = _slang_select(_S1216, 3U,_S1225);
                    float _S1227 = (fcptTrackMedium((_S1206), (_S1221), (_S1222), (_S1223), (&tracking_1), (&weight_1), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (_S1224), (_S1226), (_S1216)));
                    spread_2 = _S1227;
                }
                else
                {
                    spread_2 = _S1220;
                }
                bool _S1228 = !(spread_2 < ((&hit_1)->distance));
                if(_S1228)
                {
                    _S720 = int(2);
                    break;
                }
                if(_S1036)
                {
                    _S1041 = _S922;
                }
                else
                {
                    _S1041 = false;
                }
                if(_S1041)
                {
                    uint _S1229 = b_6 + 1U;
                    uint _S1230 = (fcptMaxBounces());
                    _S1042 = _S1229 <= _S1230;
                }
                else
                {
                    _S1042 = false;
                }
                if(_S1042)
                {
                    float3  _S1231 = throughput_10 * glowed_0 / make_float3 (density_3);
                    float3  _S1232 = sel_1->glow + _S1231;
                    sel_1->glow = _S1232;
                }
                else
                {
                }
                glowed_0 = _S721;
                uint b_7 = b_6 + 1U;
                uint _S1233 = (fcptMaxBounces());
                bool _S1234 = b_7 > _S1233;
                if(_S1234)
                {
                    _S720 = int(1);
                    ended_0 = _S722;
                    spread_2 = spread_1;
                    width_4 = width_3;
                    throughput_8 = throughput_10;
                    b_4 = b_7;
                    break;
                }
                float3  _S1235 = (&ray_2)->origin + make_float3 (spread_2) * (&ray_2)->unit_direction;
                (&ray_2)->origin = _S1235;
                float3  _S1236 = flightWeight_0(scatter_in_0, extinction_in_0, _S1208, spread_2, true);
                float3  _S1237 = weight_1;
                float3  _S1238 = _slang_select(_S1036, _S1237,_S1236);
                float3  throughput_11 = throughput_10 * _S1238;
                uint _S1239 = stream(_S751, b_7 + 320U);
                tracking_1 = _S1239;
                weight_1 = throughput_3;
                float width_6 = width_3 + spread_1 * spread_2;
                float _S1240 = spread_1 + 3.14159274101257324f;
                if(_S922)
                {
                    _S1043 = true;
                }
                else
                {
                    bool _S1241 = b_7 == _S739;
                    if(_S1241)
                    {
                        _S1043 = !_S1036;
                    }
                    else
                    {
                        _S1043 = false;
                    }
                }
                TreeSample light_4;
                if(_S1043)
                {
                    float3  _S1242 = (&ray_2)->origin;
                    float3  _S1243 = (&ray_2)->unit_direction;
                    float3  _S1244 = (&ray_2)->unit_direction;
                    uint _S1245 = stream(_S751, b_7 + 64U);
                    float3  _S1246 = extinction_in_0;
                    float3  _S1247 = extinction_in_0;
                    uint2  _S1248 = make_uint2 (_S1206);
                    float3  _S1249 = (&ray_2)->unit_direction;
                    uint _S1250 = arrivalLobe_0(b_7, (&prev_0)->lobe);
                    FKHit _S1251 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                    FKHit _S1252 = _S1251;
                    ShadowContext _S1253 = ShadowContext_x24init_0(_S1246, _S1247, _S1248, _S1249, b_7, _S1250, false, spread_2, width_6, &_S1252, false);
                    ShadowContext _S1254 = _S1253;
                    TreeSample _S1255 = sampleLightTree_0(_S1242, _S1243, _S1244, 0.0f, true, _S1245, &_S1254);
                    light_4 = _S1255;
                }
                else
                {
                    light_4 = _S960;
                }
                uint _S1256 = (fcptMaxBounces());
                bool _S1257 = b_7 < _S1256;
                if(_S1257)
                {
                    _S1044 = (light_4.density) > 0.0f;
                }
                else
                {
                    _S1044 = false;
                }
                float _S1258 = _slang_select(_S1044, 0.07957746833562851f,0.0f);
                float3  _S1259 = throughput_11 * light_4.radiance;
                float _S1260 = powerHeuristic(light_4.density, _S1258);
                float3  _S1261 = _S1259 * make_float3 (0.07957746833562851f * _S1260);
                float3  _S1262 = _slang_select(_S1043, _S1261,_S721);
                if(replay_0)
                {
                    _S1045 = b_7 == _S739;
                }
                else
                {
                    _S1045 = false;
                }
                if(_S1045)
                {
                    bool _S1263 = _S726 == 2U;
                    if(_S1263)
                    {
                        float _S1264 = rgb_to_greyscale(_S1262);
                        _S1046 = _S1264 > 0.0f;
                    }
                    else
                    {
                        _S1046 = false;
                    }
                    if(_S1046)
                    {
                        Shift _S1265 = Shift_x24init_0(_S1262, 1.0f);
                        _S720 = int(1);
                        ended_0 = _S1265;
                        spread_2 = _S1240;
                        width_4 = width_6;
                        throughput_8 = throughput_11;
                        b_4 = b_7;
                        break;
                    }
                    _S720 = int(1);
                    ended_0 = _S722;
                    spread_2 = _S1240;
                    width_4 = width_6;
                    throughput_8 = throughput_11;
                    b_4 = b_7;
                    break;
                }
                if(replay_0)
                {
                    uint _S1266 = (fcptMaxBounces());
                    _S1046 = b_7 >= _S1266;
                }
                else
                {
                    _S1046 = false;
                }
                if(_S1046)
                {
                    _S720 = int(1);
                    ended_0 = _S722;
                    spread_2 = _S1240;
                    width_4 = width_6;
                    throughput_8 = throughput_11;
                    b_4 = b_7;
                    break;
                }
                if(_S922)
                {
                    Reservoir candidate_8 = _S1205;
                    uint _S1267 = extractBits_0(_S1205.path, 10U, 2U);
                    bool _S1268 = _S1267 == 1U;
                    if(_S1268)
                    {
                        float3  _S1269 = safeDivide(_S1262, chain_throughput_0);
                        (&candidate_8)->radiance = _S1269;
                    }
                    else
                    {
                        uint _S1270 = insertBits_0(0U, b_7 + 1U, 5U, 5U);
                        uint _S1271 = insertBits_0(_S1270, 2U, 10U, 2U);
                        (&candidate_8)->path = _S1271;
                    }
                    Reservoir _S1272 = withEnd(candidate_8, 0U, b_7, _S1262);
                    offer(sel_1, _S1272, _S1262 * make_float3 (scale_1) / make_float3 (density_3));
                    float _S1273 = survivalProbability(throughput_11, density_3);
                    uint _S1274 = stream(_S751, b_7 + 128U);
                    Random _S1275 = pcg(_S1274);
                    bool _S1276 = _S1273 < (_S1275.value);
                    if(_S1276)
                    {
                        _S1047 = true;
                    }
                    else
                    {
                        uint _S1277 = (fcptMaxBounces());
                        _S1047 = b_7 >= _S1277;
                    }
                    if(_S1047)
                    {
                        _S720 = int(1);
                        ended_0 = _S722;
                        spread_2 = _S1240;
                        width_4 = width_6;
                        throughput_8 = throughput_11;
                        b_4 = b_7;
                        break;
                    }
                    float _S1278 = density_3 * _S1273;
                    density_3 = _S1278;
                }
                else
                {
                }
                NEEVertex _S1279 = NEEVertex_x24init_0(false, 0.07957746833562851f, (&ray_2)->origin, _S721, (&ray_2)->origin);
                nee_vertex_0 = _S1279;
                uint _S1280 = stream(_S751, b_7);
                float3  _S1281 = isotropic_0(_S1280);
                (&ray_2)->unit_direction = _S1281;
                Vertex _S1282 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_5);
                prev_0 = _S1282;
                float _S1283 = (&prev_0)->pdf;
                FKRay _S1284 = ray_2;
                FKHit _S1285 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1286 = (fcptTraverseInstanceBVH((_S1284), (true), (4.294967296e+09f), (false), (_S1285), (false)));
                hit_1 = _S1286;
                b_6 = b_7;
                throughput_10 = throughput_11;
                spread_1 = _S1240;
                width_3 = width_6;
                sky_pdf_1 = _S1283;
            }
            if(_S720 != int(2))
            {
                spread_1 = spread_2;
                width_3 = width_4;
                throughput_10 = throughput_8;
                b_6 = b_4;
                _S1040 = true;
                break;
            }
            ended_0 = _S722;
            _S1040 = false;
            break;
        }
        if(_S1040)
        {
            return ended_0;
        }
        if(viewed_1)
        {
            _S1041 = b_6 == b_3;
        }
        else
        {
            _S1041 = false;
        }
        bool _S1287 = ((&hit_1)->instance_index) == 4294967295U;
        if(_S1287)
        {
            bool _S1288 = !(&nee_vertex_0)->none;
            float _S1289 = _slang_select(_S1288, sky_pdf_1,0.0f);
            float _S1290 = escapeWeight_0(_S1289, (&ray_2)->unit_direction);
            float3  _S1291 = environment_0((&ray_2)->unit_direction, b_6, (&prev_0)->lobe);
            float3  _S1292 = throughput_10 * _S1291;
            if(replay_0)
            {
                bool _S1293 = b_6 == _S739;
                if(_S1293)
                {
                    passes_0 = _S726 == 3U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    return Shift_x24init_0(_S1292 * make_float3 (_S1290) / make_float3 (r_1->jac), density_3 / r_1->jac);
                }
                if(_S738)
                {
                    passes_0 = _S735;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = b_6 == _S724;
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
                    return Shift_x24init_0(_S1292 * make_float3 (_S1290), 1.0f);
                }
                return _S722;
            }
            Reservoir candidate_9 = chain_0;
            uint _S1294 = extractBits_0((&chain_0)->path, 10U, 2U);
            bool _S1295 = _S1294 == 1U;
            if(_S1295)
            {
                uint _S1296 = extractBits_0((&chain_0)->path, 5U, 5U);
                bool _S1297 = _S1296 == b_6;
                float _S1298 = _slang_select(_S1297, 1.0f,_S1290);
                float3  _S1299 = safeDivide(_S1292 * make_float3 (_S1298), chain_throughput_0);
                (&candidate_9)->radiance = _S1299;
            }
            else
            {
                bool _S1300 = (&prev_0)->rough;
                if(_S1300)
                {
                    uint _S1301 = insertBits_0(0U, b_6 + 1U, 5U, 5U);
                    uint _S1302 = insertBits_0(_S1301, 3U, 10U, 2U);
                    uint _S1303 = insertBits_0(_S1302, (&prev_0)->lobe, 15U, 3U);
                    bool _S1304 = (&prev_0)->inside;
                    uint _S1305 = _slang_select(_S1304, 1U,0U);
                    uint _S1306 = insertBits_0(_S1303, _S1305, 22U, 1U);
                    (&candidate_9)->path = _S1306;
                    (&candidate_9)->jac = (&prev_0)->pdf;
                    (&candidate_9)->dir = (&ray_2)->unit_direction;
                }
            }
            float3  _S1307 = _S1292 * make_float3 (_S1290);
            Reservoir _S1308 = withEnd(candidate_9, 3U, b_6, _S1307);
            offer(sel_1, _S1308, _S1307 * make_float3 (scale_1) / make_float3 (density_3));
            break;
        }
        float3  _S1309 = (&ray_2)->origin + make_float3 ((&hit_1)->distance) * (&ray_2)->unit_direction;
        (&ray_2)->origin = _S1309;
        bool _S1310 = (fcptVaryingUsed());
        if(_S1310)
        {
            _S1042 = filling_2 != 4294967295U;
        }
        else
        {
            _S1042 = false;
        }
        if(_S1042)
        {
            if(_S922)
            {
                float3  _S1311 = throughput_10 * glowed_0 / make_float3 (density_3);
                float3  _S1312 = sel_1->glow + _S1311;
                sel_1->glow = _S1312;
            }
            float3  _S1313 = throughput_10 * weight_1;
            throughput_8 = _S1313;
        }
        else
        {
            float3  _S1314 = flightWeight_0(scatter_in_0, extinction_in_0, (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f, (&hit_1)->distance, false);
            float3  _S1315 = throughput_10 * _S1314;
            throughput_8 = _S1315;
        }
        float _S1316 = width_3 + spread_1 * (&hit_1)->distance;
        viewed_0 = _S1041;
        width_2 = _S1316;
        throughput_2 = throughput_8;
        density_2 = density_3;
        sky_pdf_0 = sky_pdf_1;
        spread_0 = spread_1;
        uint _S1197 = b_6 + 1U;
        b_3 = _S1197;
        layer_0 = _S1196;
    }
    return _S722;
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
    Random _S1317 = pcg(state_3);
    Random _S1318 = pcg(_S1317.state);
    float _S1319 = 6.28318548202514648f * _S1317.value;
    float _S1320 = (F32_sqrt((-2.0f * clamp_0((F32_log((_S1318.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S1318.state, _S1320 * (F32_cos((_S1319))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_4, float3  value_2)
{
    RandomSphere _S1321;
    (&_S1321)->state = state_4;
    (&_S1321)->value = value_2;
    return _S1321;
}

__device__ RandomSphere random_sphere(uint state_5)
{
    Random _S1322 = normal_distribution(state_5);
    Random _S1323 = normal_distribution(_S1322.state);
    Random _S1324 = normal_distribution(_S1323.state);
    float3  _S1325 = make_float3 (_S1322.value, _S1323.value, _S1324.value);
    float3  _S1326 = ((((_S1325)) * make_float3(rnorm3df(((_S1325)).x, ((_S1325)).y, ((_S1325)).z))));
    return RandomSphere_x24init_0(_S1324.state, _S1326);
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_13)
{
    float3  _S1327 = p1_0 - p0_0;
    float3  _S1328 = p2_0 - p0_0;
    float2  _S1329 = uv1_0 - uv0_0;
    float2  _S1330 = uv2_0 - uv0_0;
    float _S1331 = _S1329.x;
    float _S1332 = _S1330.y;
    float _S1333 = _S1329.y;
    float _S1334 = _S1330.x;
    float _S1335 = _S1331 * _S1332 - _S1333 * _S1334;
    float _S1336 = 1.0f / _S1335;
    float3  t_1 = (_S1327 * make_float3 (_S1332) - _S1328 * make_float3 (_S1333)) * make_float3 (_S1336);
    float3  _S1337 = (_S1328 * make_float3 (_S1331) - _S1327 * make_float3 (_S1334)) * make_float3 (_S1336);
    float3  _S1338 = t_1 - n_13 * make_float3 (dot_0(n_13, t_1));
    float3  _S1339 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_13);
    bool _S1340 = (dot_0(_S1338, _S1338)) > 0.0f;
    float3  _S1341 = _slang_select(_S1340, _S1338,_S1339);
    float3  _S1342 = ((((_S1341)) * make_float3(rnorm3df(((_S1341)).x, ((_S1341)).y, ((_S1341)).z))));
    bool _S1343 = (dot_0(cross_0(n_13, _S1342), _S1337)) > 0.0f;
    float3  t_2;
    if(_S1343)
    {
        float3  _S1344 = negate_0(_S1342);
        t_2 = _S1344;
    }
    else
    {
        t_2 = _S1342;
    }
    float3  _S1345 = cross_0(n_13, t_2);
    return makeMatrix<float, 3, 3> (t_2, _S1345, n_13);
}

__device__ float3  tangentToWorldNormalMap(float3  v_5, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_5, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_4, float3  uvw_0, float3  position_0)
{
    float3  _S1346 = t1_0 - t0_0;
    float3  _S1347 = t2_2 - t0_0;
    float3  _S1348 = t2_2 - t1_0;
    float _S1349 = (F32_min((length_0(_S1346)), ((F32_min((length_0(_S1347)), (length_0(_S1348)))))));
    float3  _S1350 = make_float3 (distance_3(position_0, t0_0), distance_3(position_0, t1_0), distance_3(position_0, t2_2));
    float3  _S1351 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S1352 = dot_0(geometry_n_4, _S1351);
    float3  _S1353 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S1354 = dot_0(geometry_n_4, _S1353);
    float3  _S1355 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S1356 = acos_0(min_1(abs_0(make_float3 (_S1352, _S1354, dot_0(geometry_n_4, _S1355))), make_float3 (1.0f)));
    float3  _S1357 = clamp_1(tan_0(_S1356), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_0(dot_0(_S1350 * _S1357, uvw_0), 0.0f, _S1349 * 0.125f);
}

__device__ float3  straightThrough(BSDFMaterial material_21)
{
    return make_float3 (material_21.transmission * (1.0f - material_21.metallic)) * sqrt_0(material_21.albedo);
}

__device__ float hairRow(float3  in_dir_11, float3  t_3, float3  out_dir_3, uint p_5, float w_2, float alpha_17, uint nt_0)
{
    uint _S1358 = p_5 % 4U;
    float _S1359 = w_2 * HAIR_WIDTHS_0[_S1358];
    float _S1360 = (F32_asin((clamp_0(dot_0(out_dir_3, t_3), -1.0f, 1.0f)))) - (F32_asin((clamp_0(dot_0(in_dir_11, t_3), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S1358] * alpha_17;
    return ((F32_asinh((_S1360 / _S1359))) / (F32_asinh((3.14159274101257324f / _S1359))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_12, float3  t_4, float3  out_dir_4, uint np_0)
{
    float3  _S1361 = worldToTangent(out_dir_4, t_4);
    float3  _S1362 = worldToTangent(in_dir_12, t_4);
    return (F32_frac((((F32_atan2((_S1361.z), (_S1361.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S1362.z), (1.17549435082228751e-38f - _S1362.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_13, float3  t_5, uint p_6, float row_0, float column_0, float w_3, float alpha_18, uint nt_1, uint np_1)
{
    float3  _S1363 = worldToTangent(in_dir_13, t_5);
    uint _S1364 = p_6 % 4U;
    float _S1365 = w_3 * HAIR_WIDTHS_0[_S1364];
    float _S1366 = (F32_asin((clamp_0(dot_0(in_dir_13, t_5), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S1364] * alpha_18 + _S1365 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S1365))))));
    float _S1367 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S1363.z), (1.17549435082228751e-38f - _S1363.x)));
    float _S1368 = (F32_cos((_S1366)));
    float3  _S1369 = tangentToWorld(make_float3 (_S1368 * (F32_cos((_S1367))), (F32_sin((_S1366))), _S1368 * (F32_sin((_S1367)))), t_5);
    return _S1369;
}

__device__ float3  shadowLift(float3  light_n_0, float light_offset_0, float3  start_3, float3  end_1)
{
    float _S1370 = sign_0(dot_0(light_n_0, start_3 - end_1));
    return light_n_0 * make_float3 (_S1370 * light_offset_0);
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_14, BSDFMaterial material_22, float coverage_1)
{
    float3  _S1371;
    if((material_22.ior) == 1.0f)
    {
        float3  _S1372 = straightThrough(material_22);
        _S1371 = _S1372;
    }
    else
    {
        _S1371 = make_float3 (0.0f);
    }
    return _S1371 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ void offerShifted(Selection * sel_2, Reservoir r_2, Shift shifted_0, float mis_0)
{
    Reservoir candidate_10 = r_2;
    float3  _S1373 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_10)->f = _S1373;
    float _S1374 = r_2.jac * shifted_0.jac;
    (&candidate_10)->jac = _S1374;
    offer(sel_2, candidate_10, make_float3 (mis_0) * shifted_0.f * make_float3 (r_2.w));
    return;
}

__device__ Reservoir finalize(Selection sel_3, float c_1)
{
    Reservoir r_3 = sel_3.r;
    float _S1375 = rgb_to_greyscale((&r_3)->f);
    float _S1376 = sel_3.w_sum / _S1375;
    bool _S1377 = _S1375 > 0.0f;
    float _S1378 = _slang_select(_S1377, _S1376,0.0f);
    (&r_3)->w = _S1378;
    (&r_3)->c = c_1;
    return r_3;
}

__device__ Shift walk_hook(Domain dom_1, Reservoir r_4, bool replay_1, float scale_2, Selection * sel_4)
{
    Domain _S1379 = dom_1;
    Reservoir _S1380 = r_4;
    Shift _S1381 = walk_0(&_S1379, &_S1380, replay_1, scale_2, sel_4);
    return _S1381;
}

#undef Matrix
