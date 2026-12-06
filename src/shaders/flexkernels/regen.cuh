#define FK_WAVE 1
#pragma once
#define Matrix SlangMatrix
#include "slang-cuda-prelude.h"

static __device__ float dot_0(float3  x_0, float3  y_0)
{
    return x_0.x * y_0.x + x_0.y * y_0.y + x_0.z * y_0.z;
}

__device__ float sine(float c_0)
{
    return (F32_sqrt(((F32_max((1.0f - c_0 * c_0), (0.0f))))));
}

__device__ float cosSubClamped(float sin_a_0, float cos_a_0, float sin_b_0, float cos_b_0)
{
    float _S1 = cos_a_0 * cos_b_0 + sin_a_0 * sin_b_0;
    bool _S2 = cos_a_0 > cos_b_0;
    float _S3 = _slang_select(_S2, 1.0f,_S1);
    return _S3;
}

__device__ float importance(LightNode node_0, float3  p_0, float3  normal_0)
{
    float3  _S4 = (node_0.low + node_0.high) * make_float3 (0.5f);
    float3  _S5 = node_0.high - node_0.low;
    float3  _S6 = p_0 - _S4;
    float3  _S7 = ((((_S6)) * make_float3(rnorm3df(((_S6)).x, ((_S6)).y, ((_S6)).z))));
    float _S8 = dot_0(_S6, _S6);
    float _S9 = dot_0(_S5, _S5) / 4.0f;
    float _S10 = (F32_abs((dot_0(node_0.w, _S7))));
    float _S11 = sine(node_0.cos_theta_o);
    float _S12 = (F32_sqrt(((F32_max((1.0f - _S9 / _S8), (0.0f))))));
    bool _S13 = _S8 < _S9;
    float _S14 = _slang_select(_S13, -1.0f,_S12);
    float _S15 = sine(_S14);
    float _S16 = sine(_S10);
    float _S17 = cosSubClamped(_S16, _S10, _S11, node_0.cos_theta_o);
    float _S18 = sine(_S10);
    float _S19 = _S18 * node_0.cos_theta_o - _S10 * _S11;
    bool _S20 = _S10 > (node_0.cos_theta_o);
    float _S21 = _slang_select(_S20, 0.0f,_S19);
    float _S22 = cosSubClamped(_S21, _S17, _S15, _S14);
    bool _S23 = _S22 <= 0.0f;
    if(_S23)
    {
        return 0.0f;
    }
    float _S24 = - dot_0(_S7, normal_0);
    float _S25 = node_0.phi * _S22 / (F32_max((_S8), (_S9)));
    float _S26 = sine(_S24);
    float _S27 = cosSubClamped(_S26, _S24, _S15, _S14);
    bool _S28 = (dot_0(normal_0, normal_0)) == 0.0f;
    float _S29 = _slang_select(_S28, 1.0f,_S27);
    return (F32_max((_S25 * _S29), (0.0f)));
}

__device__ __forceinline__ float childShare(LightNode first_0, LightNode second_0, float3  p_1, float3  normal_1, uint child_0)
{
    float _S30 = importance(first_0, p_1, normal_1);
    float _S31 = importance(second_0, p_1, normal_1);
    float2  _S32 = make_float2 (_S30, _S31);
    float _S33 = _slang_vector_get_element(_S32, child_0) / (_S30 + _S31);
    bool _S34 = _slang_vector_get_element(_S32, child_0) > 0.0f;
    float _S35 = _slang_select(_S34, _S33,0.0f);
    return _S35;
}

__device__ float sphereDensity(float3  center_0, float radius_0, float3  p_2)
{
    float3  _S36 = center_0 - p_2;
    float _S37 = radius_0 * radius_0 / dot_0(_S36, _S36);
    bool _S38 = _S37 >= 1.0f;
    if(_S38)
    {
        return 0.07957746833562851f;
    }
    return (1.0f + (F32_sqrt((1.0f - _S37)))) / (6.28318548202514648f * _S37);
}

static __device__ float3  cross_0(float3  left_0, float3  right_0)
{
    float _S39 = left_0.y;
    float _S40 = right_0.z;
    float _S41 = left_0.z;
    float _S42 = right_0.y;
    float _S43 = right_0.x;
    float _S44 = left_0.x;
    return make_float3 (_S39 * _S40 - _S41 * _S42, _S41 * _S43 - _S44 * _S40, _S44 * _S42 - _S39 * _S43);
}

__device__ float3  tangentToWorld(float3  v_0, float3  n_0)
{
    float3  a_0 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S45 = (F32_abs((dot_0(n_0, a_0)))) > 0.9999847412109375f;
    float3  a_1;
    if(_S45)
    {
        float3  _S46 = make_float3 (1.0f, 0.0f, 0.0f);
        a_1 = _S46;
    }
    else
    {
        a_1 = a_0;
    }
    float3  _S47 = cross_0(n_0, a_1);
    float3  _S48 = ((((_S47)) * make_float3(rnorm3df(((_S47)).x, ((_S47)).y, ((_S47)).z))));
    float3  _S49 = cross_0(n_0, _S48);
    return make_float3 (v_0.x) * _S48 + make_float3 (v_0.y) * n_0 + make_float3 (v_0.z) * _S49;
}

__device__ Matrix<float, 3, 3>  softDisk(float3  c_1, float r_0, float3  p_3)
{
    float3  _S50 = c_1 - p_3;
    float3  _S51 = ((((_S50)) * make_float3(rnorm3df(((_S50)).x, ((_S50)).y, ((_S50)).z))));
    float3  _S52 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), _S51);
    float3  _S53 = c_1 + make_float3 (r_0) * _S52;
    float3  _S54 = tangentToWorld(make_float3 (0.0f, 0.0f, 1.0f), _S51);
    return makeMatrix<float, 3, 3> (c_1, _S53, c_1 + make_float3 (r_0) * _S54);
}

static __device__ Matrix<float, 3, 3>  lightShape_0(uint4  leaf_0, uint triangle_index_0, uint shape_0, float3  p_4)
{
    bool _S55 = shape_0 == 3U;
    if(_S55)
    {
        FKLight _S56 = (fcptLight((leaf_0.y)));
        Matrix<float, 3, 3>  _S57 = softDisk(_S56.position, _S56.variance, p_4);
        return _S57;
    }
    Matrix<float, 3, 3>  _S58 = (fcptWorldTriangle((leaf_0.y), (triangle_index_0)));
    return _S58;
}

__device__ float solidAngle(float probability_0, float3  normal_2, float3  toward_0)
{
    float _S59 = dot_0(toward_0, toward_0);
    return 2.0f * probability_0 * _S59 * (F32_sqrt((_S59))) / (F32_abs((dot_0(normal_2, toward_0))));
}

static __device__ float lightPdf_0(float3  origin_0, float3  smooth_n_0, float3  start_0, uint j_0, float3  light_point_0)
{
    bool _S60 = j_0 == 4294967295U;
    if(_S60)
    {
        return 0.0f;
    }
    uint4  _S61 = (fcptLightTrail((j_0)));
    uint2  _S62 = uint2 {_S61.x, _S61.y};
    uint n_1 = 0U;
    uint2  trail_0 = _S62;
    float probability_1 = 1.0f;
    for(;;)
    {
        uint4  _S63 = (fcptLightNode((n_1)));
        if((_S63.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S64 = (fcptLightSecond((n_1)));
        uint _S65 = n_1 + 1U;
        LightNode _S66 = (fcptLightBounds((_S65)));
        LightNode _S67 = (fcptLightBounds((_S64)));
        uint _S68 = trail_0.x;
        uint _S69 = _S68 & 1U;
        float _S70 = childShare(_S66, _S67, origin_0, smooth_n_0, _S69);
        float probability_2 = probability_1 * _S70;
        bool _S71 = _S69 == 1U;
        uint _S72 = _slang_select(_S71, _S64,_S65);
        uint _S73 = trail_0.y;
        uint2  _S74 = make_uint2 ((_S68 >> 1U) | (_S73 << 31U), _S73 >> 1U);
        n_1 = _S72;
        trail_0 = _S74;
        probability_1 = probability_2;
    }
    bool _S75 = (fcptSlotLeaf((n_1), (j_0)));
    bool _S76 = !_S75;
    bool _S77;
    if(_S76)
    {
        _S77 = true;
    }
    else
    {
        LightNode _S78 = (fcptLightBounds((n_1)));
        float _S79 = importance(_S78, origin_0, smooth_n_0);
        _S77 = !(_S79 > 0.0f);
    }
    if(_S77)
    {
        _S77 = true;
    }
    else
    {
        bool _S80 = (dot_0(smooth_n_0, smooth_n_0)) > 0.0f;
        if(_S80)
        {
            _S77 = !((dot_0(smooth_n_0, light_point_0 - origin_0)) > 0.0f);
        }
        else
        {
            _S77 = false;
        }
    }
    if(_S77)
    {
        return 0.0f;
    }
    uint4  _S81 = (fcptLightNode((n_1)));
    bool _S82 = (fcptLampsUsed());
    if(_S82)
    {
        _S77 = (_S81.x) == 2U;
    }
    else
    {
        _S77 = false;
    }
    uint _S83 = _S81.w;
    bool _S84 = (fcptLampsUsed());
    uint _S85 = _slang_select(_S84, _S83,0U);
    bool _S86;
    if(_S77)
    {
        _S86 = _S85 == 0U;
    }
    else
    {
        _S86 = false;
    }
    if(_S86)
    {
        FKLight _S87 = (fcptLight((_S81.y)));
        float _S88 = sphereDensity(_S87.position, _S87.variance, start_0);
        return probability_1 * _S88;
    }
    bool _S89 = !_S77;
    uint triangle_index_1;
    if(_S89)
    {
        uint _S90 = (fcptTriangleOffset((_S81.y)));
        uint _S91 = _S90 + _S81.z;
        triangle_index_1 = _S91;
    }
    else
    {
        triangle_index_1 = 4294967295U;
    }
    Matrix<float, 3, 3>  _S92 = lightShape_0(_S81, triangle_index_1, _S85, start_0);
    float3  _S93 = cross_0(_S92.rows[int(1)] - _S92.rows[int(0)], _S92.rows[int(2)] - _S92.rows[int(0)]);
    bool _S94 = _S85 == 1U;
    float _S95 = _slang_select(_S94, 8.0f,1.0f);
    bool _S96 = _S85 >= 2U;
    float _S97 = _slang_select(_S96, 6.28318548202514648f,_S95);
    float _S98 = solidAngle(probability_1, _S93 * make_float3 (_S97), light_point_0 - start_0);
    return _S98;
}

struct NEEVertex
{
    bool none;
    float pdf;
    float3  origin;
    float3  smooth_n;
    float3  start;
};

__device__ float powerHeuristic(float a_2, float b_0)
{
    float _S99 = 1.0f / (1.0f + b_0 / a_2 * (b_0 / a_2));
    bool _S100 = b_0 > 0.0f;
    float _S101 = _slang_select(_S100, _S99,1.0f);
    return _S101;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_0, float3  light_point_1)
{
    bool _S102 = vertex_0->none;
    if(_S102)
    {
        return 1.0f;
    }
    uint _S103 = (fcptLightSlot((*hit_0)));
    float _S104 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S103, light_point_1);
    float _S105 = powerHeuristic(vertex_0->pdf, _S104);
    return _S105;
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

struct Selection
{
    Reservoir r;
    float w_sum;
    float3  color;
    uint random_state;
    float3  glow;
    bool sums;
};

struct Vertex
{
    bool rough;
    uint lobe;
    float pdf;
    float cos;
    bool inside;
};

struct WaveState_0
{
    FKRay ray_0;
    FKHit hit_1;
    float spread_0;
    float width_0;
    uint layer_0;
    bool passed_0;
    bool passes_0;
    float3  scatter_in_0;
    float3  weight_0;
    float3  glowed_0;
    float3  extinction_in_0;
    float g_in_0;
    uint filling_0;
    bool turned_0;
    float3  throughput_0;
    float density_0;
    bool is_inside_0;
    float wavelength_0;
    float3  spectral_weight_0;
    NEEVertex nee_vertex_0;
    float threshold_0;
    float3  reconnection_0;
    Vertex prev_0;
    float sky_pdf_0;
    Reservoir chain_0;
    uint strata_0;
    float3  chain_throughput_0;
    bool viewed_0;
    uint camera_b_0;
    float2  raster_0;
    uint b_1;
    float3  color_0;
    float3  glow_0;
    uint seed_0;
    uint rpath_0;
    uint stop_0;
    bool resume_0;
    bool suspended_0;
};

static __device__ Shift Shift_x24init_0(float3  f_0, float jac_0)
{
    Shift _S106;
    (&_S106)->f = f_0;
    (&_S106)->jac = jac_0;
    return _S106;
}

static __device__ uint extractBits_0(uint e_0, uint offset_0, uint count_0)
{
    return (e_0 >> offset_0) & ((1U << count_0) - 1U);
}

static __device__ FKRay Ray_x24init_0(float3  origin_1, float3  unit_direction_0)
{
    FKRay _S107;
    (&_S107)->origin = origin_1;
    (&_S107)->unit_direction = unit_direction_0;
    return _S107;
}

static __device__ float length_0(float3  x_1)
{
    return (F32_sqrt((dot_0(x_1, x_1))));
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_0, float3  origin_2, float3  smooth_n_1, float3  start_1)
{
    NEEVertex _S108;
    (&_S108)->none = none_0;
    (&_S108)->pdf = pdf_0;
    (&_S108)->origin = origin_2;
    (&_S108)->smooth_n = smooth_n_1;
    (&_S108)->start = start_1;
    return _S108;
}

static __device__ Vertex Vertex_x24init_0(bool rough_0, uint lobe_0, float pdf_1, float cos_0, bool inside_0)
{
    Vertex _S109;
    (&_S109)->rough = rough_0;
    (&_S109)->lobe = lobe_0;
    (&_S109)->pdf = pdf_1;
    (&_S109)->cos = cos_0;
    (&_S109)->inside = inside_0;
    return _S109;
}

static __device__ uint insertBits_0(uint e_1, uint newbits_0, uint offset_1, uint count_1)
{
    uint _S110 = (1U << count_1) - 1U;
    return (e_1 & (~(_S110 << offset_1))) | ((newbits_0 & _S110) << offset_1);
}

static __device__ bool any_0(bool3  x_2)
{
    bool result_0 = false;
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
            result_0 = true;
        }
        else
        {
            result_0 = (bool((_slang_vector_get_element(x_2, i_0))));
        }
        i_0 = i_0 + int(1);
    }
    return result_0;
}

__device__ uint hash(uint x_3)
{
    uint _S111 = x_3 * 747796405U + 2891336453U;
    uint _S112 = ((_S111 >> ((_S111 >> 28U) + 4U)) ^ _S111) * 277803737U;
    return (_S112 >> 22U) ^ _S112;
}

__device__ uint stream(uint seed_1, uint index_0)
{
    uint _S113 = hash(index_0);
    uint _S114 = hash(seed_1 ^ _S113);
    return _S114;
}

__device__ uint2  noiseOffset(uint k_0, uint size_0)
{
    return ((make_uint2 (k_0 * 3242174889U, k_0 * 2447445414U) >> make_uint2 (16U)) * make_uint2 (size_0)) >> make_uint2 (16U);
}

__device__ uint noiseAddress(uint origin_3, uint bounce_0)
{
    uint2  _S115 = make_uint2 (origin_3 & 2047U, (origin_3 >> 11U) & 2047U);
    uint _S116 = 64U + bounce_0 * 17U;
    uint _S117 = (fkBlueNoiseSize());
    uint2  _S118 = noiseOffset(_S116, _S117);
    uint2  _S119 = (_S115 + _S118) & make_uint2 (2047U);
    return ((_S119.x) | ((_S119.y) << 11U)) | ((origin_3 >> 22U) << 22U);
}

struct Random
{
    uint state;
    float value;
};

static __device__ uint noiseTexel_0(uint address_0, uint variable_0)
{
    uint _S120 = address_0 >> 22U;
    uint _S121 = _S120 / 32U;
    uint _S122 = (fkBlueNoiseSize());
    uint _S123 = variable_0 & 2147483647U;
    uint _S124 = stream(_S121, _S123);
    uint2  _S125 = make_uint2 (address_0 & 2047U, (address_0 >> 11U) & 2047U);
    uint2  _S126 = noiseOffset(_S123, _S122);
    uint2  _S127 = _S125 + _S126;
    uint2  _S128 = noiseOffset(4096U + _S121, _S122);
    uint2  _S129 = (_S127 + _S128 + make_uint2 (_S124, _S124 >> 16U)) & make_uint2 (_S122 - 1U);
    uint _S130 = (fkBlueNoise((_S129.x), (_S129.y), ((_S120 + ((_S121 * 2654435769U) >> 27U)) % 32U)));
    return _S130;
}

static __device__ Random Random_x24init_0(uint state_0, float value_0)
{
    Random _S131;
    (&_S131)->state = state_0;
    (&_S131)->value = value_0;
    return _S131;
}

__device__ Random pcg(uint state_1)
{
    uint _S132 = hash(state_1);
    float value_1 = float(_S132 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S132, value_1);
}

static __device__ float noiseValue_0(uint rank_0)
{
    return (float(rank_0 & 65535U) + 0.5f) / 6.5536e+04f;
}

__device__ __noinline__ Random draw(uint address_1, uint variable_1)
{
    uint _S133 = noiseTexel_0(address_1, variable_1);
    bool _S134 = (variable_1 & 2147483648U) != 0U;
    bool _S135 = _S133 == 4294967295U;
    if(_S135)
    {
        uint _S136 = stream(address_1, variable_1 & 2147483647U);
        Random _S137 = pcg(_S136);
        if(_S134)
        {
            Random _S138 = pcg(_S137.state);
            return Random_x24init_0(address_1, _S138.value);
        }
        return Random_x24init_0(address_1, _S137.value);
    }
    uint _S139 = _slang_select(_S134, 16U,0U);
    float _S140 = noiseValue_0(_S133 >> _S139);
    return Random_x24init_0(address_1, _S140);
}

static __device__ float clamp_0(float x_4, float minBound_0, float maxBound_0)
{
    return (F32_min(((F32_max((x_4), (minBound_0)))), (maxBound_0)));
}

__device__ static const FixedArray<float, 243>  SPECTRAL_PRIMARIES_0 = { {
    0.028201999142766f, 9.99999997475242708e-07f, 0.97179698944091797f, 0.02820000052452087f, 0.0f, 0.97180002927780151f, 0.02819300070405006f, 0.0f, 0.97180700302124023f, 0.0281750001013279f, 0.0f, 0.9718250036239624f, 0.02813299931585789f, 0.0f, 0.97186702489852905f, 0.02804199978709221f, 0.0f, 0.9719579815864563f, 0.02786399982869625f, 0.0f, 0.97213602066040039f, 0.0275299996137619f, 0.0f, 0.9724699854850769f, 0.02692800015211105f, 0.0f, 0.97307199239730835f, 0.02592499926686287f, 0.0f, 0.97407501935958862f, 0.02444599941372871f, 0.0f, 0.97555398941040039f, 0.02258899994194508f, 0.0f, 0.97741097211837769f, 0.02068600058555603f, 0.0f, 0.97931402921676636f, 0.01939599961042404f, 0.0f, 0.98060399293899536f, 0.01972600072622299f, 0.0f, 0.9802740216255188f, 0.02305700071156025f, 0.0f, 0.97694301605224609f, 0.0282990001142025f, 0.00548999989405274f, 0.96621102094650269f, 0.02276800014078617f, 0.04560500010848045f, 0.93162697553634644f, 0.0118180001154542f, 0.11352799832820892f, 0.87465399503707886f, 0.00192399998195469f, 0.20037899911403656f, 0.79769700765609741f, 0.0f, 0.29692500829696655f, 0.70307499170303345f, 0.0f, 0.40064999461174011f, 0.5993499755859375f, 0.0f, 0.50742298364639282f, 0.49257698655128479f, 0.0f, 0.61289197206497192f, 0.38710799813270569f, 0.0f, 0.71311402320861816f, 0.28688600659370422f, 0.0f, 0.8042140007019043f, 0.1957859992980957f, 0.0f, 0.88220900297164917f, 0.11779099702835083f, 0.0f, 0.94313102960586548f, 0.05686900019645691f, 0.0f, 0.98336499929428101f, 0.01663500070571899f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99855601787567139f, 0.00144400005228817f, 0.0f, 0.97892600297927856f, 0.02107400074601173f, 0.03028500080108643f, 0.92923498153686523f, 0.04047999903559685f, 0.10447199642658234f, 0.84615302085876465f, 0.04937500134110451f, 0.21104000508785248f, 0.73897498846054077f, 0.04998499900102615f, 0.33820000290870667f, 0.61719298362731934f, 0.04460699856281281f, 0.47420701384544373f, 0.49019300937652588f, 0.03559999912977219f, 0.60847699642181396f, 0.3664110004901886f, 0.02511199936270714f, 0.73185497522354126f, 0.25317299365997314f, 0.01497200038284063f, 0.83687901496887207f, 0.15642799437046051f, 0.00669299997389317f, 0.91802400350570679f, 0.08053100109100342f, 0.00144499994348735f, 0.97194302082061768f, 0.02805699966847897f, 0.0f, 0.99879997968673706f, 0.00120000005699694f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999701976776123f, 9.99999997475242708e-07f, 1.99999999495048542e-06f, 0.99999499320983887f, 1.99999999495048542e-06f, 3.00000010611256585e-06f, 0.99999302625656128f, 1.99999999495048542e-06f, 4.99999987368937582e-06f, 0.99998897314071655f, 3.99999998990097083e-06f, 7.00000009601353668e-06f, 0.9999840259552002f, 6.00000021222513169e-06f, 0.00000999999974738f, 0.99997901916503906f, 0.0000079999999798f, 0.00001299999985349f, 0.99997401237487793f, 0.00000999999974738f, 0.0000159999999596f, 0.99997299909591675f, 0.00001200000042445f, 0.00001499999962107f, 0.99996697902679443f, 0.00001499999962107f, 0.00001800000063668f, 0.9999690055847168f, 0.00001499999962107f, 0.0000159999999596f, 0.9999619722366333f, 0.00001700000029814f, 0.00002099999983329f
} };
__device__ float upsample(float3  rgb_0, float wavelength_1)
{
    float _S141 = clamp_0((wavelength_1 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S142 = (U32_min((uint(_S141)), (79U)));
    uint _S143 = 3U * _S142;
    float3  _S144 = make_float3 (SPECTRAL_PRIMARIES_0[_S143], SPECTRAL_PRIMARIES_0[_S143 + 1U], SPECTRAL_PRIMARIES_0[_S143 + 2U]);
    float3  _S145 = make_float3 (SPECTRAL_PRIMARIES_0[_S143 + 3U], SPECTRAL_PRIMARIES_0[_S143 + 4U], SPECTRAL_PRIMARIES_0[_S143 + 5U]);
    return dot_0(rgb_0, _S144 + (_S145 - _S144) * make_float3 (_S141 - float(_S142)));
}

__device__ float3  pathColor(float3  f_1, float3  weight_1, float wavelength_2)
{
    bool _S146 = wavelength_2 > 0.0f;
    if(_S146)
    {
        float _S147 = upsample(f_1, wavelength_2);
        return weight_1 * make_float3 (_S147);
    }
    return f_1;
}

static __device__ float3  exp_0(float3  x_5)
{
    float3  result_1;
    int i_1 = int(0);
    for(;;)
    {
        if(i_1 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_1, i_1) = (F32_exp((_slang_vector_get_element(x_5, i_1))));
        i_1 = i_1 + int(1);
    }
    return result_1;
}

static __device__ float3  flightWeight_0(float3  scatter_0, float3  extinction_0, float distance_0, bool scatters_0)
{
    float3  _S148 = exp_0(- scatter_0 * make_float3 (distance_0));
    float3  _S149 = make_float3 (3.0f) * exp_0(- extinction_0 * make_float3 (distance_0));
    float3  _S150 = _S149 / make_float3 (_S148.x + _S148.y + _S148.z);
    float3  _S151 = scatter_0 * _S149 / make_float3 (dot_0(scatter_0, _S148));
    float3  _S152 = _slang_select(scatters_0, _S151,_S150);
    return _S152;
}

struct TreeSample
{
    float3  dir;
    float3  radiance;
    float density;
    uint random_state;
};

static __device__ TreeSample TreeSample_x24init_0(float3  dir_0, float3  radiance_0, float density_1, uint random_state_0)
{
    TreeSample _S153;
    (&_S153)->dir = dir_0;
    (&_S153)->radiance = radiance_0;
    (&_S153)->density = density_1;
    (&_S153)->random_state = random_state_0;
    return _S153;
}

static __device__ uint arrivalLobe_0(uint b_2, uint prev_lobe_0)
{
    bool _S154 = b_2 > 0U;
    uint _S155 = _slang_select(_S154, prev_lobe_0,3U);
    return _S155;
}

static __device__ FKHit Hit_x24init_0(float2  uv_0, uint instance_index_0, uint triangle_index_2, uint is_point_light_0, float distance_1)
{
    FKHit _S156;
    (&_S156)->uv = uv_0;
    (&_S156)->instance_index = instance_index_0;
    (&_S156)->triangle_index = triangle_index_2;
    (&_S156)->is_point_light = is_point_light_0;
    (&_S156)->distance = distance_1;
    return _S156;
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

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_0, uint depth_0, uint lobe_1, bool surface_0, float length_1, float width_1, FKHit * own_0, bool fiber_0)
{
    ShadowContext _S157;
    (&_S157)->extinction_behind = extinction_behind_0;
    (&_S157)->extinction_front = extinction_front_0;
    (&_S157)->fillings = fillings_0;
    (&_S157)->side = side_0;
    (&_S157)->depth = depth_0;
    (&_S157)->lobe = lobe_1;
    (&_S157)->surface = surface_0;
    (&_S157)->length = length_1;
    (&_S157)->width = width_1;
    (&_S157)->own = *own_0;
    (&_S157)->fiber = fiber_0;
    return _S157;
}

__device__ uint pickChild(LightNode first_1, LightNode second_1, float3  p_5, float3  normal_3, float * pick_0, float * probability_3)
{
    float _S158 = importance(first_1, p_5, normal_3);
    float _S159 = importance(second_1, p_5, normal_3);
    float2  _S160 = make_float2 (_S158, _S159);
    bool _S161 = _S158 == 0.0f;
    bool _S162;
    if(_S161)
    {
        _S162 = _S159 == 0.0f;
    }
    else
    {
        _S162 = false;
    }
    if(_S162)
    {
        return 2U;
    }
    float _S163 = _S158 + _S159;
    bool _S164 = _S159 > 0.0f;
    if(_S164)
    {
        _S162 = (*pick_0 * _S163) >= _S158;
    }
    else
    {
        _S162 = false;
    }
    uint _S165 = uint(_S162);
    float _S166 = (F32_min(((*pick_0 * _S163 - float(_S165) * _S158) / _slang_vector_get_element(_S160, _S165)), (0.99999994039535522f)));
    *pick_0 = _S166;
    float _S167 = *probability_3 * (_slang_vector_get_element(_S160, _S165) / _S163);
    *probability_3 = _S167;
    return _S165;
}

static __device__ float sign_0(float e_2)
{
    bool _S168 = e_2 < 0.0f;
    float _S169 = _slang_select(_S168, -1.0f,0.0f);
    bool _S170 = e_2 > 0.0f;
    float _S171 = _slang_select(_S170, 1.0f,_S169);
    return _S171;
}

__device__ __noinline__ float2  drawPair(uint address_2, uint variable_2)
{
    uint _S172 = noiseTexel_0(address_2, variable_2);
    bool _S173 = _S172 == 4294967295U;
    if(_S173)
    {
        uint _S174 = stream(address_2, variable_2);
        Random _S175 = pcg(_S174);
        Random _S176 = pcg(_S175.state);
        return make_float2 (_S175.value, _S176.value);
    }
    float _S177 = noiseValue_0(_S172);
    float _S178 = noiseValue_0(_S172 >> 16U);
    return make_float2 (_S177, _S178);
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_6, float u1_0, float u2_0)
{
    float3  _S179 = center_1 - p_6;
    float _S180 = radius_1 * radius_1 / dot_0(_S179, _S179);
    float _S181 = u1_0 * _S180 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S180), (0.0f)))))));
    float _S182 = 2.0f * u1_0;
    bool _S183 = _S180 >= 1.0f;
    float _S184 = _slang_select(_S183, _S182,_S181);
    float _S185 = (F32_sqrt(((F32_max((_S184 * (2.0f - _S184)), (0.0f))))));
    float _S186 = 6.28318548202514648f * u2_0;
    float3  _S187 = make_float3 (_S185 * (F32_cos((_S186))), 1.0f - _S184, _S185 * (F32_sin((_S186))));
    float3  _S188 = ((((_S179)) * make_float3(rnorm3df(((_S179)).x, ((_S179)).y, ((_S179)).z))));
    float3  _S189 = tangentToWorld(_S187, _S188);
    return _S189;
}

__device__ float3  pointLightRadiance(float3  color_1, float intensity_0, float radius_2)
{
    return color_1 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S190 = center_2 - ray_1->origin;
    float3  _S191 = ray_1->unit_direction;
    float _S192 = dot_0(_S190, ray_1->unit_direction);
    float3  _S193 = _S190 - make_float3 (_S192) * _S191;
    float _S194 = dot_0(_S193, _S193);
    float _S195 = radius_3 * radius_3;
    bool _S196 = _S194 > _S195;
    if(_S196)
    {
        return 4.294967296e+09f;
    }
    float _S197 = (F32_sqrt((_S195 - _S194)));
    float _S198 = _S192 - _S197;
    float _S199 = _S192 + _S197;
    bool _S200 = _S198 > 0.0000152587890625f;
    bool _S201;
    if(_S200)
    {
        _S201 = _S198 < max_len_0;
    }
    else
    {
        _S201 = false;
    }
    if(_S201)
    {
        return _S198;
    }
    bool _S202 = _S199 > 0.0000152587890625f;
    if(_S202)
    {
        _S201 = _S199 < max_len_0;
    }
    else
    {
        _S201 = false;
    }
    if(_S201)
    {
        return _S199;
    }
    return 4.294967296e+09f;
}

static __device__ float3  mul_0(float3  left_1, Matrix<float, 3, 3>  right_1)
{
    float3  result_2;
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
        int i_2 = int(0);
        float sum_0 = 0.0f;
        for(;;)
        {
            if(i_2 < int(3))
            {
            }
            else
            {
                break;
            }
            float sum_1 = sum_0 + _slang_vector_get_element(left_1, i_2) * _slang_vector_get_element(right_1.rows[i_2], j_1);
            i_2 = i_2 + int(1);
            sum_0 = sum_1;
        }
        *_slang_vector_get_element_ptr(&result_2, j_1) = sum_0;
        j_1 = j_1 + int(1);
    }
    return result_2;
}

__device__ float shadowLength(float3  shadow_0)
{
    return length_0(shadow_0) * 0.99989998340606689f;
}

static __device__ float3  lightTransmittance_0(float3  origin_4, float3  smooth_n_2, float geometry_offset_0, float3  light_dir_0, ShadowContext * context_0, uint random_state_1, FKHit * light_0)
{
    float3  _S203 = ((((light_dir_0)) * make_float3(rnorm3df(((light_dir_0)).x, ((light_dir_0)).y, ((light_dir_0)).z))));
    bool _S204 = (dot_0(smooth_n_2, _S203)) < 0.0f;
    if(_S204)
    {
        return make_float3 (0.0f);
    }
    float3  _S205 = make_float3 (geometry_offset_0) * smooth_n_2;
    float3  _S206 = origin_4 + _S205;
    FKRay _S207 = Ray_x24init_0(_S206, _S203);
    bool _S208 = (dot_0(context_0->side, light_dir_0 + _S205)) > 0.0f;
    bool _S209 = context_0->fiber;
    FKHit left_2;
    if(_S209)
    {
        FKHit _S210 = context_0->own;
        left_2 = _S210;
    }
    else
    {
        FKHit _S211 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
        left_2 = _S211;
    }
    float _S212 = shadowLength(light_dir_0);
    float3  _S213 = context_0->extinction_behind;
    float3  _S214 = context_0->extinction_front;
    float3  _S215 = _slang_select(_S208, _S214,_S213);
    uint _S216 = context_0->fillings.x;
    uint _S217 = context_0->fillings.y;
    uint _S218 = _slang_select(_S208, _S217,_S216);
    uint _S219 = context_0->depth;
    uint _S220 = context_0->lobe;
    bool _S221 = context_0->surface;
    bool _S222;
    if(_S221)
    {
        _S222 = !_S209;
    }
    else
    {
        _S222 = false;
    }
    float3  _S223 = (fcptShadowTransmittanceIn((_S207), (_S212), (_S215), (_S218), (random_state_1), (_S219), (_S220), (_S222), (context_0->length), (context_0->width), (left_2), (*light_0)));
    return _S223;
}

static __device__ bool all_0(bool3  x_6)
{
    bool result_3 = true;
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
        if(result_3)
        {
            result_3 = (bool((_slang_vector_get_element(x_6, i_3))));
        }
        else
        {
            result_3 = false;
        }
        i_3 = i_3 + int(1);
    }
    return result_3;
}

static __device__ float3  emitted_0(float3  emissive_0, float3  dir_1, float3  n_2)
{
    float _S224 = sign_0(dot_0(- dir_1, n_2));
    float3  _S225 = emissive_0 * make_float3 ((F32_max((_S224), (0.0f))));
    bool _S226 = ((true));
    float3  _S227 = _slang_select(_S226, emissive_0,_S225);
    return _S227;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_5, float3  smooth_n_3, float3  geometry_n_0, float geometry_offset_1, bool sided_0, uint init_random_state_0, ShadowContext * context_1)
{
    Random _S228 = draw(init_random_state_0, 4U);
    float3  _S229 = make_float3 (0.0f);
    TreeSample _S230 = TreeSample_x24init_0(_S229, _S229, 0.0f, init_random_state_0);
    TreeSample sample_0 = _S230;
    float3  _S231 = _slang_select(sided_0, _S229,smooth_n_3);
    float3  _S232 = origin_5 + make_float3 (geometry_offset_1) * smooth_n_3;
    float pick_1 = _S228.value;
    float probability_4 = 1.0f;
    uint n_3 = 0U;
    for(;;)
    {
        uint4  _S233 = (fcptLightNode((n_3)));
        if((_S233.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S234 = (fcptLightSecond((n_3)));
        uint _S235 = n_3 + 1U;
        LightNode _S236 = (fcptLightBounds((_S235)));
        LightNode _S237 = (fcptLightBounds((_S234)));
        uint _S238 = pickChild(_S236, _S237, origin_5, _S231, &pick_1, &probability_4);
        bool _S239 = _S238 > 1U;
        if(_S239)
        {
            return sample_0;
        }
        bool _S240 = _S238 == 1U;
        uint _S241 = _slang_select(_S240, _S234,_S235);
        n_3 = _S241;
    }
    bool _S242 = n_3 == 0U;
    bool _S243;
    if(_S242)
    {
        LightNode _S244 = (fcptLightBounds((0U)));
        float _S245 = importance(_S244, origin_5, _S231);
        _S243 = !(_S245 > 0.0f);
    }
    else
    {
        _S243 = false;
    }
    if(_S243)
    {
        return sample_0;
    }
    uint4  _S246 = (fcptLightNode((n_3)));
    bool _S247 = (fcptLampsUsed());
    if(_S247)
    {
        _S243 = (_S246.x) == 2U;
    }
    else
    {
        _S243 = false;
    }
    uint _S248 = _S246.w;
    bool _S249 = (fcptLampsUsed());
    uint _S250 = _slang_select(_S249, _S248,0U);
    float2  _S251 = make_float2 (0.0f);
    FKHit _S252 = Hit_x24init_0(_S251, 4294967295U, 0U, 0U, 0.0f);
    bool _S253;
    if(_S243)
    {
        _S253 = _S250 == 0U;
    }
    else
    {
        _S253 = false;
    }
    float3  start_2;
    float3  lift_n_0;
    float3  shadow_1;
    float3  emitter_point_0;
    FKHit emitter_0;
    if(_S253)
    {
        uint _S254 = _S246.y;
        FKLight _S255 = (fcptLight((_S254)));
        if(sided_0)
        {
            float _S256 = sign_0(dot_0(geometry_n_0, _S255.position - origin_5));
            float3  lift_n_1 = smooth_n_3 * make_float3 (_S256);
            float3  _S257 = origin_5 + make_float3 (geometry_offset_1) * lift_n_1;
            start_2 = _S257;
            lift_n_0 = lift_n_1;
        }
        else
        {
            start_2 = _S232;
            lift_n_0 = smooth_n_3;
        }
        bool _S258 = (_S255.variance) == 0.0f;
        if(_S258)
        {
            float3  _S259 = _S255.position - start_2;
            float3  _S260 = ((((_S259)) * make_float3(rnorm3df(((_S259)).x, ((_S259)).y, ((_S259)).z))));
            (&sample_0)->dir = _S260;
            float3  _S261 = _S255.color * make_float3 (_S255.intensity) / make_float3 (dot_0(_S259, _S259) * probability_4);
            (&sample_0)->radiance = _S261;
            shadow_1 = _S259;
            emitter_0 = _S252;
            emitter_point_0 = _S229;
        }
        else
        {
            float2  _S262 = drawPair(init_random_state_0, 5U);
            float3  _S263 = sampleSphere(_S255.position, _S255.variance, start_2, _S262.x, _S262.y);
            (&sample_0)->dir = _S263;
            float _S264 = sphereDensity(_S255.position, _S255.variance, start_2);
            float _S265 = probability_4 * _S264;
            (&sample_0)->density = _S265;
            float3  _S266 = pointLightRadiance(_S255.color, _S255.intensity, _S255.variance);
            float3  _S267 = _S266 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S267;
            FKRay _S268 = Ray_x24init_0(start_2, (&sample_0)->dir);
            float _S269 = raySphere_0(_S255.position, _S255.variance, &_S268, 4.294967296e+09f);
            float3  shadow_2 = (&sample_0)->dir * make_float3 (_S269);
            FKHit _S270 = Hit_x24init_0(_S251, _S254, 0U, 1U, 0.0f);
            float3  _S271 = start_2 + shadow_2;
            shadow_1 = shadow_2;
            emitter_0 = _S270;
            emitter_point_0 = _S271;
        }
    }
    else
    {
        bool _S272 = !_S243;
        uint triangle_index_3;
        if(_S272)
        {
            uint _S273 = (fcptTriangleOffset((_S246.y)));
            uint _S274 = _S273 + _S246.z;
            triangle_index_3 = _S274;
        }
        else
        {
            triangle_index_3 = 4294967295U;
        }
        bool _S275 = _S250 == 3U;
        if(_S275)
        {
            _S253 = sided_0;
        }
        else
        {
            _S253 = false;
        }
        if(_S253)
        {
            FKLight _S276 = (fcptLight((_S246.y)));
            float _S277 = sign_0(dot_0(geometry_n_0, _S276.position - origin_5));
            float3  lift_n_2 = smooth_n_3 * make_float3 (_S277);
            float3  _S278 = origin_5 + make_float3 (geometry_offset_1) * lift_n_2;
            start_2 = _S278;
            lift_n_0 = lift_n_2;
        }
        else
        {
            start_2 = _S232;
            lift_n_0 = smooth_n_3;
        }
        Matrix<float, 3, 3>  _S279 = lightShape_0(_S246, triangle_index_3, _S250, start_2);
        float2  _S280 = drawPair(init_random_state_0, 5U);
        float _S281 = (F32_sqrt((_S280.x)));
        float _S282 = _S280.y;
        float2  _S283 = make_float2 (_S281 * (1.0f - _S282), _S281 * _S282);
        bool _S284 = _S250 == 1U;
        float2  uv_1;
        if(_S284)
        {
            float2  _S285 = make_float2 (2.0f) * _S280 - make_float2 (1.0f);
            uv_1 = _S285;
        }
        else
        {
            bool _S286 = _S250 >= 2U;
            if(_S286)
            {
                float _S287 = 6.28318548202514648f * _S282;
                float2  _S288 = make_float2 (_S281) * make_float2 ((F32_cos((_S287))), (F32_sin((_S287))));
                uv_1 = _S288;
            }
            else
            {
                uv_1 = _S283;
            }
        }
        float _S289 = 1.0f - uv_1.x - uv_1.y;
        float _S290 = 1.0f - _S281;
        bool _S291 = _S250 == 0U;
        float _S292 = _slang_select(_S291, _S290,_S289);
        float3  _S293 = mul_0(make_float3 (_S292, uv_1.x, uv_1.y), _S279);
        float3  _S294 = cross_0(_S279.rows[int(1)] - _S279.rows[int(0)], _S279.rows[int(2)] - _S279.rows[int(0)]);
        if(_S243)
        {
            _S253 = !((dot_0(_S294, _S293 - origin_5)) > 0.0f);
        }
        else
        {
            _S253 = false;
        }
        if(_S253)
        {
            return sample_0;
        }
        if(sided_0)
        {
            float _S295 = sign_0(dot_0(geometry_n_0, _S293 - origin_5));
            float3  _S296 = smooth_n_3 * make_float3 (_S295);
            float3  _S297 = _slang_select(_S275, lift_n_0,_S296);
            float3  _S298 = origin_5 + make_float3 (geometry_offset_1) * _S297;
            start_2 = _S298;
            lift_n_0 = _S297;
        }
        else
        {
            bool _S299 = !((dot_0(smooth_n_3, _S293 - origin_5)) > 0.0f);
            if(_S299)
            {
                return sample_0;
            }
        }
        FKHit _S300 = Hit_x24init_0(uv_1, _S246.y, triangle_index_3, uint(_S243), 0.0f);
        float3  _S301 = _S293 - start_2;
        float3  _S302 = ((((_S301)) * make_float3(rnorm3df(((_S301)).x, ((_S301)).y, ((_S301)).z))));
        (&sample_0)->dir = _S302;
        float _S303 = probability_4;
        float _S304 = _slang_select(_S284, 8.0f,1.0f);
        bool _S305 = _S250 >= 2U;
        float _S306 = _slang_select(_S305, 6.28318548202514648f,_S304);
        float _S307 = solidAngle(_S303, _S294 * make_float3 (_S306), _S301);
        (&sample_0)->density = _S307;
        shadow_1 = _S301;
        emitter_0 = _S300;
        emitter_point_0 = _S293;
    }
    FKHit _S308 = emitter_0;
    float3  _S309 = lightTransmittance_0(origin_5, lift_n_0, geometry_offset_1, shadow_1, context_1, init_random_state_0, &_S308);
    bool _S310 = (emitter_0.instance_index) != 4294967295U;
    if(_S310)
    {
        bool _S311 = (fcptShadowFirst());
        bool _S312 = !_S311;
        if(_S312)
        {
            _S243 = true;
        }
        else
        {
            _S243 = !all_0(_S309 == _S229);
        }
    }
    else
    {
        _S243 = false;
    }
    if(_S243)
    {
        FKSurface _S313 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (init_random_state_0), ((&sample_0)->dir), (context_1->depth), (length_0(emitter_point_0 - origin_5))));
        (&sample_0)->random_state = _S313.random_state;
        float3  _S314 = emitted_0(_S313.material.emissive, (&sample_0)->dir, _S313.smooth_n);
        float3  _S315 = _slang_select(_S313.skip, _S229,_S314);
        float3  _S316 = _S315 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S316;
    }
    float3  _S317 = (&sample_0)->radiance * _S309;
    bool _S318 = all_0(_S309 == _S229);
    float3  _S319 = _slang_select(_S318, _S229,_S317);
    (&sample_0)->radiance = _S319;
    return sample_0;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S320 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S320)
    {
        return 0.07957746833562851f;
    }
    float _S321 = g_0 * g_0;
    float _S322 = 1.0f + _S321 - 2.0f * g_0 * mu_0;
    return (1.0f - _S321) * 0.25f * 0.31830987334251404f / (_S322 * (F32_sqrt((_S322))));
}

static __device__ float3  abs_0(float3  x_7)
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
        *_slang_vector_get_element_ptr(&result_4, i_4) = (F32_abs((_slang_vector_get_element(x_7, i_4))));
        i_4 = i_4 + int(1);
    }
    return result_4;
}

__device__ float rgb_to_greyscale(float3  rgb_1)
{
    return dot_0(rgb_1, make_float3 (0.29899999499320984f, 0.58700001239776611f, 0.11400000005960464f));
}

__device__ float resamplingTarget(float3  f_2)
{
    float _S323 = rgb_to_greyscale(abs_0(f_2));
    return _S323;
}

__device__ float3  safeDivide(float3  a_3, float3  b_3)
{
    float3  _S324 = a_3 / b_3;
    float3  _S325 = make_float3 (0.0f);
    bool3  _S326 = b_3 == _S325;
    float3  _S327 = _slang_select(_S326, _S325,_S324);
    return _S327;
}

__device__ Reservoir withEnd(Reservoir r_1, uint end_type_0, uint end_0, float3  f_3)
{
    Reservoir candidate_0 = r_1;
    uint _S328 = insertBits_0(r_1.path, end_0, 0U, 5U);
    uint _S329 = insertBits_0(_S328, end_type_0, 12U, 3U);
    (&candidate_0)->path = _S329;
    (&candidate_0)->f = f_3;
    return candidate_0;
}

__device__ void offer(Selection * sel_0, Reservoir candidate_1, float3  weight_2)
{
    float _S330 = resamplingTarget(weight_2);
    bool _S331 = _S330 > 0.0f;
    bool _S332;
    if(_S331)
    {
        _S332 = _S330 < 3.00000000549775576e+38f;
    }
    else
    {
        _S332 = false;
    }
    bool _S333 = !_S332;
    if(_S333)
    {
        return;
    }
    bool _S334 = sel_0->sums;
    if(_S334)
    {
        float3  _S335 = sel_0->color + weight_2;
        sel_0->color = _S335;
        return;
    }
    float _S336 = sel_0->w_sum + _S330;
    sel_0->w_sum = _S336;
    float3  _S337 = sel_0->color + weight_2;
    sel_0->color = _S337;
    Random _S338 = pcg(sel_0->random_state);
    sel_0->random_state = _S338.state;
    bool _S339 = (_S338.value * sel_0->w_sum) <= _S330;
    if(_S339)
    {
        sel_0->r = candidate_1;
    }
    return;
}

__device__ float survivalProbability(float3  throughput_1, float density_2)
{
    return (F32_min(((F32_max(((F32_max((throughput_1.x), ((F32_max((throughput_1.y), (throughput_1.z)))))) / density_2), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_2)
{
    float2  _S340 = drawPair(random_state_2, 11U);
    float _S341 = 1.0f - 2.0f * _S340.x;
    float _S342 = (F32_sqrt(((F32_max((1.0f - _S341 * _S341), (0.0f))))));
    float _S343 = 6.28318548202514648f * _S340.y;
    return make_float3 (_S342 * (F32_cos((_S343))), _S342 * (F32_sin((_S343))), _S341);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_2, uint random_state_3, float * pdf_2)
{
    bool _S344 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S344)
    {
        *pdf_2 = 0.07957746833562851f;
        float3  _S345 = isotropic_0(random_state_3);
        return _S345;
    }
    float2  _S346 = drawPair(random_state_3, 11U);
    float _S347 = g_1 * g_1;
    float _S348 = 2.0f * g_1;
    float _S349 = (1.0f - _S347) / (1.0f - g_1 + _S348 * _S346.x);
    float _S350 = clamp_0((1.0f + _S347 - _S349 * _S349) / _S348, -1.0f, 1.0f);
    float _S351 = (F32_sqrt(((F32_max((1.0f - _S350 * _S350), (0.0f))))));
    float _S352 = 6.28318548202514648f * _S346.y;
    float _S353 = phaseHG_0(g_1, _S350);
    *pdf_2 = _S353;
    float3  _S354 = tangentToWorld(make_float3 (_S351 * (F32_cos((_S352))), _S350, _S351 * (F32_sin((_S352)))), dir_2);
    float3  _S355 = ((((_S354)) * make_float3(rnorm3df(((_S354)).x, ((_S354)).y, ((_S354)).z))));
    return _S355;
}

static __device__ bool all_1(bool2  x_8)
{
    bool result_5 = true;
    int i_5 = int(0);
    for(;;)
    {
        if(i_5 < int(2))
        {
        }
        else
        {
            break;
        }
        if(result_5)
        {
            result_5 = (bool((_slang_vector_get_element(x_8, i_5))));
        }
        else
        {
            result_5 = false;
        }
        i_5 = i_5 + int(1);
    }
    return result_5;
}

static __device__ bool environmentMapped_0()
{
    uint2  _S356 = (fcptEnvironmentCdfSize());
    bool _S357 = !all_1(_S356 > make_uint2 (1U));
    if(_S357)
    {
        return false;
    }
    uint2  _S358 = (fcptEnvironmentMapSize());
    return all_1(_S358 > make_uint2 (1U));
}

static __device__ float3  skyFrame_0(float3  dir_3)
{
    float3  _S359 = make_float3 (- dir_3.x, dir_3.z, dir_3.y);
    bool _S360 = ((true));
    float3  _S361 = _slang_select(_S360, _S359,dir_3);
    return _S361;
}

static __device__ uint2  min_0(uint2  x_9, uint2  y_1)
{
    uint2  result_6;
    int i_6 = int(0);
    for(;;)
    {
        if(i_6 < int(2))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_6, i_6) = (U32_min((_slang_vector_get_element(x_9, i_6)), (_slang_vector_get_element(y_1, i_6))));
        i_6 = i_6 + int(1);
    }
    return result_6;
}

static __device__ float dot_1(float2  x_10, float2  y_2)
{
    return x_10.x * y_2.x + x_10.y * y_2.y;
}

static __device__ float length_2(float2  x_11)
{
    return (F32_sqrt((dot_1(x_11, x_11))));
}

static __device__ float environmentPdf_0(float3  dir_4)
{
    uint2  _S362 = (fcptEnvironmentCdfSize());
    uint2  _S363 = _S362 - make_uint2 (1U, 0U);
    float3  _S364 = skyFrame_0(dir_4);
    float2  _S365 = make_float2 ((F32_atan2((- _S364.z), (- _S364.x))) / 6.28318548202514648f + 0.5f, (F32_acos((clamp_0(_S364.y, -1.0f, 1.0f)))) / 3.14159274101257324f);
    float2  _S366 = make_float2 ((float)_S363.x, (float)_S363.y);
    float2  _S367 = _S365 * _S366;
    uint2  _S368 = make_uint2 ((uint)_S367.x, (uint)_S367.y);
    uint2  _S369 = min_0(_S368, _S363 - make_uint2 (1U));
    float4  _S370 = (fcptEnvironmentCdf((_S369)));
    float _S371 = _S370.y;
    uint _S372 = _S363.x;
    float4  _S373 = (fcptEnvironmentCdf((make_uint2 (_S372, _S369.y))));
    float _S374 = _S371 * _S373.y;
    return _S374 * float(_S372 * _S363.y) / (19.73921012878417969f * length_2(float2 {_S364.x, _S364.z}));
}

static __device__ float escapeWeight_0(float pdf_3, float3  dir_5)
{
    bool _S375 = pdf_3 <= 0.0f;
    bool _S376;
    if(_S375)
    {
        _S376 = true;
    }
    else
    {
        bool _S377 = environmentMapped_0();
        _S376 = !_S377;
    }
    if(_S376)
    {
        return 1.0f;
    }
    float _S378 = environmentPdf_0(dir_5);
    return pdf_3 / (pdf_3 + _S378);
}

static __device__ float3  environment_0(float3  dir_6, uint depth_1, uint lobe_2)
{
    uint2  _S379 = (fcptEnvironmentMapSize());
    bool _S380 = all_1(_S379 > make_uint2 (1U));
    if(_S380)
    {
        float3  _S381 = (fcptEnvMapSample((dir_6), (depth_1), (lobe_2)));
        return _S381;
    }
    float3  _S382 = (fcptAmbient());
    return _S382;
}

static __device__ Shift escape_0(Reservoir * r_2, bool replay_0, uint stop_1, uint rc_0, uint end_1, uint end_type_1, float scale_0, uint strata_1, Reservoir * chain_1, float3  chain_throughput_1, uint b_4, FKRay * ray_2, float3  throughput_2, float density_3, Vertex * prev_1, NEEVertex * nee_vertex_1, float sky_pdf_1, float3  spectral_weight_1, float wavelength_3, Selection * sel_1)
{
    Shift _S383 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
    bool _S384 = !nee_vertex_1->none;
    float _S385 = _slang_select(_S384, sky_pdf_1,0.0f);
    float3  _S386 = ray_2->unit_direction;
    float _S387 = escapeWeight_0(_S385, ray_2->unit_direction);
    uint _S388 = prev_1->lobe;
    bool _S389 = (fcptFlagsEscapes());
    float3  _S390 = environment_0(_S386, b_4, (prev_1->lobe) | _slang_select(_S389, 8U,0U));
    float3  _S391 = pathColor(throughput_2 * _S390, spectral_weight_1, wavelength_3);
    if(replay_0)
    {
        bool _S392 = b_4 == stop_1;
        bool _S393;
        if(_S392)
        {
            _S393 = rc_0 == 3U;
        }
        else
        {
            _S393 = false;
        }
        if(_S393)
        {
            return Shift_x24init_0(_S391 * make_float3 (_S387) / make_float3 (r_2->jac), density_3 / r_2->jac);
        }
        bool _S394 = rc_0 == 0U;
        if(_S394)
        {
            _S393 = end_type_1 == 3U;
        }
        else
        {
            _S393 = false;
        }
        if(_S393)
        {
            _S393 = b_4 == end_1;
        }
        else
        {
            _S393 = false;
        }
        if(_S393)
        {
            _S393 = !prev_1->rough;
        }
        else
        {
            _S393 = false;
        }
        if(_S393)
        {
            return Shift_x24init_0(_S391 * make_float3 (_S387), 1.0f);
        }
        return _S383;
    }
    Reservoir candidate_2 = *chain_1;
    uint _S395 = chain_1->path;
    uint _S396 = extractBits_0(chain_1->path, 10U, 2U);
    bool _S397 = _S396 == 1U;
    if(_S397)
    {
        uint _S398 = extractBits_0(_S395, 5U, 5U);
        bool _S399 = _S398 == b_4;
        float _S400 = _slang_select(_S399, 1.0f,_S387);
        float3  _S401 = safeDivide(_S391 * make_float3 (_S400), chain_throughput_1);
        (&candidate_2)->radiance = _S401;
    }
    else
    {
        bool _S402 = prev_1->rough;
        if(_S402)
        {
            uint _S403 = insertBits_0(strata_1, b_4 + 1U, 5U, 5U);
            uint _S404 = insertBits_0(_S403, 3U, 10U, 2U);
            uint _S405 = insertBits_0(_S404, _S388, 15U, 3U);
            bool _S406 = prev_1->inside;
            uint _S407 = _slang_select(_S406, 1U,0U);
            uint _S408 = insertBits_0(_S405, _S407, 22U, 1U);
            (&candidate_2)->path = _S408;
            (&candidate_2)->jac = prev_1->pdf;
            (&candidate_2)->dir = _S386;
        }
    }
    float3  _S409 = _S391 * make_float3 (_S387);
    Reservoir _S410 = withEnd(candidate_2, 3U, b_4, _S409);
    offer(sel_1, _S410, _S409 * make_float3 (scale_0) / make_float3 (density_3));
    return _S383;
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_0, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_0, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_0, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_0, float velvet_0, float3  toon_0, float dispersion_0, float coat_0, float coat_roughness_0, float coat_ior_0, float3  coat_tint_0, float3  coat_normal_0)
{
    BSDFMaterial _S411;
    (&_S411)->albedo = albedo_0;
    (&_S411)->emissive = emissive_1;
    (&_S411)->roughness = roughness_0;
    (&_S411)->metallic = metallic_0;
    (&_S411)->transmission = transmission_0;
    (&_S411)->ior = ior_0;
    (&_S411)->absorption = absorption_0;
    (&_S411)->specular_tint = specular_tint_0;
    (&_S411)->specular_level = specular_level_0;
    (&_S411)->translucent = translucent_0;
    (&_S411)->sheen = sheen_0;
    (&_S411)->sheen_roughness = sheen_roughness_0;
    (&_S411)->anisotropy = anisotropy_0;
    (&_S411)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S411)->tangent = tangent_0;
    (&_S411)->velvet = velvet_0;
    (&_S411)->toon = toon_0;
    (&_S411)->dispersion = dispersion_0;
    (&_S411)->coat = coat_0;
    (&_S411)->coat_roughness = coat_roughness_0;
    (&_S411)->coat_ior = coat_ior_0;
    (&_S411)->coat_tint = coat_tint_0;
    (&_S411)->coat_normal = coat_normal_0;
    return _S411;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S412;
    (&_S412)->scatter = scatter_1;
    (&_S412)->extinction = extinction_1;
    (&_S412)->g = g_2;
    return _S412;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_4, float3  geometry_n_1, float geometry_offset_2, BSDFMaterial * material_0, bool skip_0, uint random_state_4, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0, uint closure_offset_0, uint closure_count_0)
{
    FKSurface _S413;
    (&_S413)->smooth_n = smooth_n_4;
    (&_S413)->geometry_n = geometry_n_1;
    (&_S413)->geometry_offset = geometry_offset_2;
    (&_S413)->material = *material_0;
    (&_S413)->skip = skip_0;
    (&_S413)->random_state = random_state_4;
    (&_S413)->coverage = coverage_0;
    (&_S413)->encloses = encloses_0;
    (&_S413)->volume = *volume_0;
    (&_S413)->fills = fills_0;
    (&_S413)->hair = hair_0;
    (&_S413)->closure_offset = closure_offset_0;
    (&_S413)->closure_count = closure_count_0;
    return _S413;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_1, float u_0)
{
    float _S414 = surface_1->coverage;
    bool _S415 = u_0 < _S414;
    if(_S415)
    {
        return *surface_1;
    }
    float3  _S416 = make_float3 (0.0f);
    float3  _S417 = make_float3 (1.0f);
    BSDFMaterial _S418 = Material_x24init_0(_S416, _S416, 0.0f, 0.0f, 0.0f, 0.0f, _S416, _S417, 1.0f, _S416, _S416, 0.5f, 0.0f, 0.0f, _S416, 0.0f, _S416, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S417, _S416);
    BSDFMaterial material_1 = _S418;
    (&material_1)->albedo = _S417;
    (&material_1)->emissive = (&surface_1->material)->emissive;
    (&material_1)->transmission = 1.0f;
    (&material_1)->ior = 1.0f;
    (&material_1)->absorption = (&surface_1->material)->absorption;
    FKSurface through_0 = *surface_1;
    (&through_0)->material = material_1;
    return through_0;
}

__device__ float facingSign(float transmission_1, float3  face_0, float3  direction_0)
{
    bool _S419 = transmission_1 > 0.0f;
    bool _S420;
    if(_S419)
    {
        _S420 = true;
    }
    else
    {
        _S420 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S421 = _slang_select(_S420, 1.0f,-1.0f);
    return _S421;
}

static __device__ bool arrivesBehind_0(float3  dir_7, float3  n_4)
{
    return (dot_0(dir_7, n_4)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_2, float3  dir_8)
{
    float3  _S422 = surface_2->geometry_n;
    float _S423 = facingSign((&surface_2->material)->transmission, surface_2->geometry_n, dir_8);
    FKSurface faced_0 = *surface_2;
    float3  _S424 = surface_2->smooth_n * make_float3 (_S423);
    (&faced_0)->smooth_n = _S424;
    float3  _S425 = _S422 * make_float3 (_S423);
    (&faced_0)->geometry_n = _S425;
    return faced_0;
}

static __device__ float3  max_0(float3  x_12, float3  y_3)
{
    float3  result_7;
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
        *_slang_vector_get_element_ptr(&result_7, i_7) = (F32_max((_slang_vector_get_element(x_12, i_7)), (_slang_vector_get_element(y_3, i_7))));
        i_7 = i_7 + int(1);
    }
    return result_7;
}

static __device__ float3  log_0(float3  x_13)
{
    float3  result_8;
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
        *_slang_vector_get_element_ptr(&result_8, i_8) = (F32_log((_slang_vector_get_element(x_13, i_8))));
        i_8 = i_8 + int(1);
    }
    return result_8;
}

__device__ float3  beerLambert(float distance_2, float3  absorption_1)
{
    float3  _S426 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_2) * log_0(_S426));
}

__device__ bool dispersive(BSDFMaterial material_2)
{
    bool _S427 = (material_2.dispersion) > 0.0f;
    bool _S428;
    if(_S427)
    {
        _S428 = (material_2.ior) != 1.0f;
    }
    else
    {
        _S428 = false;
    }
    return _S428;
}

__device__ static const FixedArray<float, 81>  WAVELENGTH_CDF_0 = { {
    0.0f, 0.00006510900129797f, 0.00018772999465f, 0.00045414001215249f, 0.00105610000900924f, 0.00218509999103844f, 0.00430169980973005f, 0.00824129953980446f, 0.01521500013768673f, 0.02649199962615967f, 0.04202799871563911f, 0.06183499842882156f, 0.08581099659204483f, 0.11225000023841858f, 0.1395999938249588f, 0.16642999649047852f, 0.19130000472068787f, 0.21376000344753265f, 0.23378999531269073f, 0.25200000405311584f, 0.26912999153137207f, 0.28512999415397644f, 0.3002299964427948f, 0.31536000967025757f, 0.33153998851776123f, 0.34944000840187073f, 0.36937999725341797f, 0.39127999544143677f, 0.41528999805450439f, 0.4412899911403656f, 0.46840000152587891f, 0.49524000287055969f, 0.52063000202178955f, 0.54398000240325928f, 0.56476002931594849f, 0.58348000049591064f, 0.60238999128341675f, 0.62285000085830688f, 0.64474999904632568f, 0.66809999942779541f, 0.69291001558303833f, 0.71846002340316772f, 0.74393999576568604f, 0.76951998472213745f, 0.79534000158309937f, 0.82078999280929565f, 0.8454899787902832f, 0.86935001611709595f, 0.89191997051239014f, 0.91228997707366943f, 0.92987000942230225f, 0.94483000040054321f, 0.95753002166748047f, 0.96790999174118042f, 0.97605997323989868f, 0.98237001895904541f, 0.98721998929977417f, 0.9908599853515625f, 0.99356001615524292f, 0.99550998210906982f, 0.9969099760055542f, 0.99787998199462891f, 0.99852001667022705f, 0.99895000457763672f, 0.99924999475479126f, 0.99948000907897949f, 0.99963998794555664f, 0.99975001811981201f, 0.99983000755310059f, 0.99988001585006714f, 0.99990999698638916f, 0.99993997812271118f, 0.99996238946914673f, 0.99997591972351074f, 0.9999845027923584f, 0.99998998641967773f, 0.99999326467514038f, 0.99999552965164185f, 0.99999749660491943f, 0.99999898672103882f, 1.0f
} };
__device__ float2  sampleWavelength(float u_1)
{
    uint low_0 = 0U;
    uint high_0 = 79U;
    for(;;)
    {
        if(low_0 < high_0)
        {
        }
        else
        {
            break;
        }
        uint _S429 = (low_0 + high_0 + 1U) / 2U;
        bool _S430 = (WAVELENGTH_CDF_0[_S429]) <= u_1;
        if(_S430)
        {
            low_0 = _S429;
        }
        else
        {
            uint _S431 = _S429 - 1U;
            high_0 = _S431;
        }
    }
    uint _S432 = low_0;
    float _S433 = WAVELENGTH_CDF_0[low_0 + 1U] - WAVELENGTH_CDF_0[low_0];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_0) + (u_1 - WAVELENGTH_CDF_0[_S432]) / _S433), _S433 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_4)
{
    float _S434 = clamp_0((wavelength_4 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S435 = (U32_min((uint(_S434)), (79U)));
    uint _S436 = 3U * _S435;
    float3  _S437 = make_float3 (WAVELENGTH_WEIGHTS_0[_S436], WAVELENGTH_WEIGHTS_0[_S436 + 1U], WAVELENGTH_WEIGHTS_0[_S436 + 2U]);
    float3  _S438 = make_float3 (WAVELENGTH_WEIGHTS_0[_S436 + 3U], WAVELENGTH_WEIGHTS_0[_S436 + 4U], WAVELENGTH_WEIGHTS_0[_S436 + 5U]);
    return _S437 + (_S438 - _S437) * make_float3 (_S434 - float(_S435));
}

__device__ BSDFMaterial atWavelength(BSDFMaterial material_3, float wavelength_5)
{
    BSDFMaterial at_0 = material_3;
    float _S439 = upsample(material_3.albedo, wavelength_5);
    float3  _S440 = make_float3 (_S439);
    (&at_0)->albedo = _S440;
    float _S441 = upsample(material_3.emissive, wavelength_5);
    float3  _S442 = make_float3 (_S441);
    (&at_0)->emissive = _S442;
    float _S443 = upsample(material_3.absorption, wavelength_5);
    float3  _S444 = make_float3 (_S443);
    (&at_0)->absorption = _S444;
    float _S445 = upsample(material_3.specular_tint, wavelength_5);
    float3  _S446 = make_float3 (_S445);
    (&at_0)->specular_tint = _S446;
    float _S447 = upsample(material_3.translucent, wavelength_5);
    float3  _S448 = make_float3 (_S447);
    (&at_0)->translucent = _S448;
    float _S449 = upsample(material_3.sheen, wavelength_5);
    float3  _S450 = make_float3 (_S449);
    (&at_0)->sheen = _S450;
    float _S451 = upsample(material_3.coat_tint, wavelength_5);
    float3  _S452 = make_float3 (_S451);
    (&at_0)->coat_tint = _S452;
    return at_0;
}

__device__ BSDFMaterial pathMaterial(BSDFMaterial material_4, float wavelength_6)
{
    bool _S453 = wavelength_6 > 0.0f;
    BSDFMaterial at_1;
    if(_S453)
    {
        BSDFMaterial _S454 = atWavelength(material_4, wavelength_6);
        at_1 = _S454;
    }
    else
    {
        at_1 = material_4;
    }
    return at_1;
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_5)
{
    float _S455 = rgb_to_greyscale(material_5->translucent);
    return _S455 > 0.0f;
}

__device__ float dispersedIor(float ior_1, float dispersion_1, float wavelength_7)
{
    bool _S456 = !(dispersion_1 > 0.0f);
    if(_S456)
    {
        return ior_1;
    }
    float _S457 = (ior_1 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    return ior_1 + _S457 * (1.0f / (wavelength_7 * wavelength_7) - 2.89662933349609375f);
}

__device__ float2  vertexEta(BSDFMaterial material_6, float n_dot_v_0)
{
    bool _S458 = n_dot_v_0 < 0.0f;
    float _S459 = _slang_select(_S458, material_6.ior,1.0f);
    float _S460 = _slang_select(_S458, 1.0f,material_6.ior);
    return make_float2 (_S459, _S460);
}

__device__ float2  wavelengthEta(BSDFMaterial material_7, float n_dot_v_1, float wavelength_8)
{
    BSDFMaterial refractive_0 = material_7;
    bool _S461 = wavelength_8 > 0.0f;
    if(_S461)
    {
        float _S462 = dispersedIor(material_7.ior, material_7.dispersion, wavelength_8);
        (&refractive_0)->ior = _S462;
    }
    float2  _S463 = vertexEta(refractive_0, n_dot_v_1);
    return _S463;
}

struct Facets
{
    float3  h;
    float3  coat_h;
};

static __device__ Facets Facets_x24init_0(float3  h_0, float3  coat_h_0)
{
    Facets _S464;
    (&_S464)->h = h_0;
    (&_S464)->coat_h = coat_h_0;
    return _S464;
}

static __device__ float3  negate_0(float3  x_14)
{
    return - x_14;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_1, float2  alphas_0)
{
    AnisotropicFrame _S465;
    (&_S465)->tangent = tangent_1;
    (&_S465)->alphas = alphas_0;
    return _S465;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_8, float3  n_i_0)
{
    float3  _S466;
    float _S467 = material_8.roughness;
    float _S468 = _S467 * _S467;
    bool _S469 = (material_8.anisotropy) == 0.0f;
    bool _S470;
    if(_S469)
    {
        _S470 = true;
    }
    else
    {
        _S470 = !(_S468 > 0.0f);
    }
    if(_S470)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    for(;;)
    {
        float3  _S471 = material_8.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_8.tangent));
        bool _S472 = (dot_0(_S471, _S471)) > 0.0f;
        if(_S472)
        {
            float3  _S473 = ((((_S471)) * make_float3(rnorm3df(((_S471)).x, ((_S471)).y, ((_S471)).z))));
            _S466 = _S473;
            break;
        }
        float3  _S474 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
        float3  _S475 = ((((_S474)) * make_float3(rnorm3df(((_S474)).x, ((_S474)).y, ((_S474)).z))));
        _S466 = _S475;
        break;
    }
    float _S476 = 6.28318548202514648f * material_8.anisotropic_rotation;
    float _S477 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_8.anisotropy))))));
    float _S478 = 1.0f / _S477;
    bool _S479 = (material_8.anisotropy) < 0.0f;
    float _S480 = _slang_select(_S479, _S478,_S477);
    return AnisotropicFrame_x24init_0(_S466 * make_float3 ((F32_cos((_S476)))) + cross_0(n_i_0, _S466) * make_float3 ((F32_sin((_S476)))), make_float2 (_S468 / _S480, _S468 * _S480));
}

__device__ float3  anisotropicLocal(float3  w_0, float3  t_0, float3  n_5)
{
    return make_float3 (dot_0(w_0, t_0), dot_0(w_0, cross_0(n_5, t_0)), dot_0(w_0, n_5));
}

static __device__ float unshared_0(float x_15)
{
    return x_15;
}

__device__ float3  sampleGGXVNDF(float3  Ve_0, float alpha_0, float U1_0, float U2_0)
{
    float3  _S481 = make_float3 (alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z);
    float3  _S482 = ((((_S481)) * make_float3(rnorm3df(((_S481)).x, ((_S481)).y, ((_S481)).z))));
    float _S483 = _S482.x;
    float _S484 = _S482.y;
    float _S485 = _S483 * _S483 + _S484 * _S484;
    float3  _S486 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S487 = make_float3 (- _S484, _S483, 0.0f);
    float _S488 = (rsqrtf((_S485)));
    float3  _S489 = _S487 * make_float3 (_S488);
    bool _S490 = _S485 > 0.0f;
    float3  _S491 = _slang_select(_S490, _S489,_S486);
    float3  _S492 = cross_0(_S482, _S491);
    float _S493 = (F32_sqrt((U1_0)));
    float _S494 = 6.28318548202514648f * U2_0;
    float _S495 = _S493 * (F32_cos((_S494)));
    float t2_0 = _S493 * (F32_sin((_S494)));
    float _S496 = 0.5f * (1.0f + _S482.z);
    float t2_1 = (1.0f - _S496) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S495 * _S495)))))) + _S496 * t2_0;
    float3  _S497 = make_float3 (_S495) * _S491 + make_float3 (t2_1) * _S492;
    float _S498 = unshared_0(_S495);
    float _S499 = unshared_0(_S495);
    float3  _S500 = _S497 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S498 * _S499 - t2_1 * t2_1))))))) * _S482;
    float3  _S501 = make_float3 (alpha_0 * _S500.x, alpha_0 * _S500.y, (F32_max((0.0f), (_S500.z))));
    float3  _S502 = ((((_S501)) * make_float3(rnorm3df(((_S501)).x, ((_S501)).y, ((_S501)).z))));
    return _S502;
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_1, float3  n_i_1, float alpha_1, AnisotropicFrame frame_0, uint * random_state_5, uint first_2)
{
    float2  _S503 = drawPair(*random_state_5, first_2);
    bool _S504 = !((frame_0.alphas.x) > 0.0f);
    float3  tangent_2;
    float2  alphas_1;
    if(_S504)
    {
        float3  a_4 = make_float3 (0.0f, 1.0f, 0.0f);
        bool _S505 = (F32_abs((dot_0(n_i_1, a_4)))) > 0.9999847412109375f;
        if(_S505)
        {
            float3  _S506 = make_float3 (1.0f, 0.0f, 0.0f);
            tangent_2 = _S506;
        }
        else
        {
            tangent_2 = a_4;
        }
        float3  _S507 = cross_0(n_i_1, tangent_2);
        float3  _S508 = ((((_S507)) * make_float3(rnorm3df(((_S507)).x, ((_S507)).y, ((_S507)).z))));
        float2  _S509 = make_float2 (alpha_1);
        tangent_2 = _S508;
        alphas_1 = _S509;
    }
    else
    {
        tangent_2 = frame_0.tangent;
        alphas_1 = frame_0.alphas;
    }
    float3  _S510 = anisotropicLocal(v_1, tangent_2, n_i_1);
    float _S511 = alphas_1.x;
    float _S512 = alphas_1.y;
    float3  _S513 = sampleGGXVNDF(make_float3 (_S511 * _S510.x, _S512 * _S510.y, _S510.z), 1.0f, _S503.x, _S503.y);
    float3  _S514 = make_float3 (_S511 * _S513.x, _S512 * _S513.y, _S513.z);
    float3  _S515 = ((((_S514)) * make_float3(rnorm3df(((_S514)).x, ((_S514)).y, ((_S514)).z))));
    return make_float3 (_S515.x) * tangent_2 + make_float3 (_S515.y) * cross_0(n_i_1, tangent_2) + make_float3 (_S515.z) * n_i_1;
}

struct CoatFrame
{
    float3  normal;
    float alpha;
    float ior;
};

static __device__ CoatFrame CoatFrame_x24init_0(float3  normal_4, float alpha_2, float ior_2)
{
    CoatFrame _S516;
    (&_S516)->normal = normal_4;
    (&_S516)->alpha = alpha_2;
    (&_S516)->ior = ior_2;
    return _S516;
}

__device__ __forceinline__ CoatFrame coatFrame(BSDFMaterial material_9, float3  n_6)
{
    CoatFrame _S517 = CoatFrame_x24init_0(make_float3 (0.0f), 0.0f, 0.0f);
    bool _S518 = (material_9.coat) > 0.0f;
    CoatFrame frame_1;
    if(_S518)
    {
        float3  _S519 = material_9.coat_normal;
        bool _S520 = (dot_0(_S519, _S519)) > 0.0f;
        float3  n_c_0;
        if(_S520)
        {
            float3  _S521 = material_9.coat_normal;
            float3  _S522 = ((((_S521)) * make_float3(rnorm3df(((_S521)).x, ((_S521)).y, ((_S521)).z))));
            n_c_0 = _S522;
        }
        else
        {
            n_c_0 = n_6;
        }
        float _S523 = sign_0(dot_0(n_c_0, n_6));
        float _S524 = material_9.coat_roughness;
        CoatFrame _S525 = CoatFrame_x24init_0(n_c_0 * make_float3 (_S523), _S524 * _S524, (F32_max((material_9.coat_ior), (1.00999999046325684f))));
        frame_1 = _S525;
    }
    else
    {
        frame_1 = _S517;
    }
    return frame_1;
}

__device__ __forceinline__ float3  coatHalf(float3  v_2, CoatFrame coat_frame_0, uint random_state_6)
{
    bool _S526 = !((dot_0(coat_frame_0.normal, v_2)) > 0.0f);
    if(_S526)
    {
        return make_float3 (0.0f);
    }
    uint state_2 = random_state_6;
    float3  _S527 = sampleHalfVector(v_2, coat_frame_0.normal, coat_frame_0.alpha, AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f)), &state_2, 1U);
    return _S527;
}

__device__ __forceinline__ Facets drawFacets(float3  in_dir_0, float3  n_7, BSDFMaterial material_10, uint random_state_7)
{
    float3  _S528 = negate_0(in_dir_0);
    float _S529 = sign_0(dot_0(n_7, _S528));
    float3  _S530 = n_7 * make_float3 (_S529);
    uint state_3 = random_state_7;
    float _S531 = material_10.roughness;
    float _S532 = _S531 * _S531;
    AnisotropicFrame _S533 = anisotropicFrame(material_10, _S530);
    float3  _S534 = sampleHalfVector(_S528, _S530, _S532, _S533, &state_3, 0U);
    CoatFrame _S535 = coatFrame(material_10, _S530);
    float3  _S536 = coatHalf(_S528, _S535, random_state_7);
    return Facets_x24init_0(_S534, _S536);
}

__device__ float fresnel(float cos_theta_0, float eta_i_0, float eta_o_0)
{
    float _S537 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S538 = eta_i_0 / eta_o_0 * _S537;
    bool _S539 = _S538 < 1.0f;
    float kr_0;
    if(_S539)
    {
        float _S540 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S538 * _S538))))));
        bool _S541 = eta_i_0 == eta_o_0;
        float _S542 = _slang_select(_S541, cos_theta_0,_S540);
        float _S543 = eta_o_0 * cos_theta_0;
        float _S544 = eta_i_0 * _S542;
        float _S545 = (_S543 - _S544) / (_S543 + _S544);
        float _S546 = eta_i_0 * cos_theta_0;
        float _S547 = eta_o_0 * _S542;
        float _S548 = (_S546 - _S547) / (_S546 + _S547);
        float _S549 = (_S545 * _S545 + _S548 * _S548) / 2.0f;
        kr_0 = _S549;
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

__device__ bool neeDecision(BSDFMaterial material_11, float n_dot_v_2, float eta_i_1, float eta_o_1)
{
    float _S550 = fresnel((F32_abs((n_dot_v_2))), eta_i_1, eta_o_1);
    float3  _S551 = mix_0(make_float3 (_S550), material_11.albedo, material_11.metallic);
    float _S552 = rgb_to_greyscale(_S551);
    float _S553 = (F32_max(((1.0f - _S552) * (1.0f - material_11.metallic) * (1.0f - material_11.transmission)), (0.0f)));
    bool _S554 = _S553 > 0.03999999910593033f;
    bool _S555;
    if(_S554)
    {
        _S555 = true;
    }
    else
    {
        _S555 = (material_11.roughness) > 0.10000000149011612f;
    }
    return _S555;
}

__device__ bool closuresNEE(uint offset_2, uint count_2, float wavelength_9, float n_dot_v_3, float eta_i_2, float eta_o_2)
{
    bool nee_0 = false;
    uint k_1 = 0U;
    for(;;)
    {
        if(k_1 < count_2)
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
            BSDFMaterial _S556 = (fkClosureMaterial((offset_2), (k_1)));
            BSDFMaterial _S557 = pathMaterial(_S556, wavelength_9);
            bool _S558 = neeDecision(_S557, n_dot_v_3, eta_i_2, eta_o_2);
            nee_0 = _S558;
        }
        uint k_2 = k_1 + 1U;
        k_1 = k_2;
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

static __device__ MediumSides MediumSides_x24init_0(FKMedium * behind_0, FKMedium * front_0, uint2  fillings_1, float3  face_1)
{
    MediumSides _S559;
    (&_S559)->behind = *behind_0;
    (&_S559)->front = *front_0;
    (&_S559)->fillings = fillings_1;
    (&_S559)->face = face_1;
    return _S559;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_3, FKMedium * medium_0, uint filling_1, float3  dir_9, FKMedium * outside_0)
{
    float3  _S560 = surface_3->geometry_n;
    MediumSides _S561 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_1), surface_3->geometry_n);
    MediumSides sides_0 = _S561;
    bool _S562 = surface_3->encloses;
    if(_S562)
    {
        (&sides_0)->behind = surface_3->volume;
        *&((&(&sides_0)->fillings)->x) = surface_3->fills;
        bool _S563 = (dot_0(dir_9, _S560)) > 0.0f;
        if(_S563)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_4, bool turned_1, float3  extinction_2, uint filling_2, float3  dir_10, uint depth_2, uint lobe_3, float length_3, float width_2, FKHit * own_1, bool fiber_1, FKMedium * outside_1)
{
    float3  _S564 = surface_4->geometry_n;
    ShadowContext _S565 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_2), surface_4->geometry_n, depth_2, lobe_3, true, length_3, width_2, own_1, fiber_1);
    bool _S566 = surface_4->encloses;
    ShadowContext context_2;
    if(_S566)
    {
        FKSurface faced_1 = *surface_4;
        float3  _S567 = - _S564;
        float3  _S568 = _slang_select(turned_1, _S567,_S564);
        (&faced_1)->geometry_n = _S568;
        FKMedium _S569 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S570 = faced_1;
        FKMedium _S571 = _S569;
        MediumSides _S572 = mediumSides_0(&_S570, &_S571, filling_2, dir_10, outside_1);
        ShadowContext _S573 = ShadowContext_x24init_0(_S572.behind.extinction, _S572.front.extinction, _S572.fillings, _S564, depth_2, lobe_3, true, length_3, width_2, own_1, fiber_1);
        if(turned_1)
        {
            uint2  _S574 = _S572.fillings;
            ShadowContext _S575 = ShadowContext_x24init_0(_S572.front.extinction, _S572.behind.extinction, uint2 {_S574.y, _S574.x}, _S564, depth_2, lobe_3, true, length_3, width_2, own_1, fiber_1);
            context_2 = _S575;
        }
        else
        {
            context_2 = _S573;
        }
    }
    else
    {
        context_2 = _S565;
    }
    return context_2;
}

struct SampleBSDF
{
    float3  unit_direction;
    float3  throughput;
    uint random_state;
    bool refracted;
    uint lobe;
    float pdf;
};

static __device__ float3  hairLight_0(FKSurface * surface_5, float3  in_dir_1, TreeSample * light_1, bool competing_0)
{
    SampleBSDF _S576 = (fcptConnectHair((surface_5->hair), ((&surface_5->material)->albedo), ((&surface_5->material)->specular_tint), (in_dir_1), (light_1->dir)));
    float3  _S577 = _S576.throughput * make_float3 (_S576.pdf);
    float _S578 = light_1->density;
    float _S579 = 1.0f + _S576.pdf * _S576.pdf / (light_1->density * light_1->density);
    bool _S580;
    if(competing_0)
    {
        _S580 = _S578 > 0.0f;
    }
    else
    {
        _S580 = false;
    }
    float _S581 = _slang_select(_S580, _S579,1.0f);
    return _S577 / make_float3 (_S581) * light_1->radiance;
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_1)
{
    SheenProfile _S582;
    (&_S582)->on = on_0;
    (&_S582)->albedo = albedo_1;
    return _S582;
}

__device__ static const FixedArray<float, 576>  VELVET_ALBEDO_0 = { {
    1.03603994846343994f, 1.04969000816345215f, 1.02470004558563232f, 1.01461005210876465f, 1.00961005687713623f, 1.00680005550384521f, 1.0050499439239502f, 1.00390005111694336f, 1.00312995910644531f, 1.00258004665374756f, 1.00213003158569336f, 1.0017399787902832f, 1.00138998031616211f, 1.00112998485565186f, 1.00097000598907471f, 1.00092995166778564f, 1.00098001956939697f, 1.00108003616333008f, 1.0011899471282959f, 1.00127995014190674f, 1.0013200044631958f, 1.00134003162384033f, 1.00133001804351807f, 1.00130999088287354f, 0.90734100341796875f, 0.98275798559188843f, 0.98386698961257935f, 0.98714500665664673f, 0.98988902568817139f, 0.99194902181625366f, 0.99348098039627075f, 0.99463999271392822f, 0.99551397562026978f, 0.99620199203491211f, 0.99678301811218262f, 0.99725902080535889f, 0.99762099981307983f, 0.99788099527359009f, 0.99806898832321167f, 0.99822998046875f, 0.9984009861946106f, 0.99860197305679321f, 0.99882900714874268f, 0.99905097484588623f, 0.99924802780151367f, 0.99941599369049072f, 0.99955397844314575f, 0.99966597557067871f, 0.47049999237060547f, 0.72047901153564453f, 0.82541298866271973f, 0.88024801015853882f, 0.91317099332809448f, 0.93422400951385498f, 0.94845300912857056f, 0.9585450291633606f, 0.96597200632095337f, 0.97161900997161865f, 0.97599798440933228f, 0.97946298122406006f, 0.98225301504135132f, 0.98453700542449951f, 0.98643702268600464f, 0.98803901672363281f, 0.98940402269363403f, 0.99057799577713013f, 0.99159497022628784f, 0.9924740195274353f, 0.99323201179504395f, 0.99394601583480835f, 0.9946179986000061f, 0.99514299631118774f, 0.10339099913835526f, 0.37652701139450073f, 0.58990597724914551f, 0.7168310284614563f, 0.79374098777770996f, 0.8438420295715332f, 0.87787497043609619f, 0.90189200639724731f, 0.919514000415802f, 0.93284100294113159f, 0.94317400455474854f, 0.95135498046875f, 0.95794999599456787f, 0.9633520245552063f, 0.96783697605133057f, 0.97160798311233521f, 0.97481298446655273f, 0.97755998373031616f, 0.97992998361587524f, 0.98198497295379639f, 0.98377299308776855f, 0.98532998561859131f, 0.98668897151947021f, 0.98788100481033325f, 0.00549574987962842f, 0.12130799889564514f, 0.33038300275802612f, 0.50957399606704712f, 0.63582301139831543f, 0.72130399942398071f, 0.78063100576400757f, 0.82337701320648193f, 0.85500001907348633f, 0.87895798683166504f, 0.89755398035049438f, 0.91228801012039185f, 0.92417001724243164f, 0.93390399217605591f, 0.94199001789093018f, 0.94878798723220825f, 0.95456397533416748f, 0.95951497554779053f, 0.96378600597381592f, 0.96749001741409302f, 0.97071200609207153f, 0.97352099418640137f, 0.97597402334213257f, 0.97811698913574219f, 0.00006616840255447f, 0.01978570036590099f, 0.13480900228023529f, 0.30441498756408691f, 0.4568449854850769f, 0.57461702823638916f, 0.66137099266052246f, 0.72547799348831177f, 0.77361601591110229f, 0.81061500310897827f, 0.83951497077941895f, 0.86248302459716797f, 0.88104599714279175f, 0.89627498388290405f, 0.90893799066543579f, 0.91959297657012939f, 0.92865198850631714f, 0.93641901016235352f, 0.94312202930450439f, 0.94893598556518555f, 0.95399397611618042f, 0.95840400457382202f, 0.96225601434707642f, 0.96562099456787109f, 6.08604011631541653e-08f, 0.00167625001631677f, 0.03686590120196342f, 0.14405199885368347f, 0.28643798828125f, 0.41852200031280518f, 0.5268089771270752f, 0.61179697513580322f, 0.67761099338531494f, 0.72897201776504517f, 0.76956802606582642f, 0.80211901664733887f, 0.82861298322677612f, 0.85041999816894531f, 0.86859399080276489f, 0.88391202688217163f, 0.89695101976394653f, 0.90814197063446045f, 0.91780698299407959f, 0.9261929988861084f, 0.933493971824646f, 0.93986201286315918f, 0.94542300701141357f, 0.95028501749038696f, 1.25722999719246609e-12f, 0.00005344190140022f, 0.00689807021990418f, 0.05298750102519989f, 0.15135200321674347f, 0.27379500865936279f, 0.38978201150894165f, 0.48924699425697327f, 0.57068902254104614f, 0.6363450288772583f, 0.68930798768997192f, 0.73230600357055664f, 0.7675589919090271f, 0.79679697751998901f, 0.82128000259399414f, 0.84197902679443359f, 0.85963702201843262f, 0.87481701374053955f, 0.88794499635696411f, 0.89934700727462769f, 0.90928000211715698f, 0.91794902086257935f, 0.92552399635314941f, 0.93214702606201172f, 1.32430000482605838e-19f, 4.34398998550022952e-07f, 0.00078319699969143f, 0.01505979988723993f, 0.06700140237808228f, 0.15685500204563141f, 0.26414799690246582f, 0.36752399802207947f, 0.45892399549484253f, 0.53633898496627808f, 0.60086798667907715f, 0.65432101488113403f, 0.69876497983932495f, 0.73594701290130615f, 0.76730400323867798f, 0.79397499561309814f, 0.8168100118637085f, 0.83649301528930664f, 0.85354900360107422f, 0.86838698387145996f, 0.88132798671722412f, 0.89263200759887695f, 0.90251702070236206f, 0.91116297245025635f, 1.21214998864702984e-29f, 5.61858004566317959e-10f, 0.00004580340100802f, 0.00315008009783924f, 0.02455909922719002f, 0.07877019792795181f, 0.16104799509048462f, 0.25635600090026855f, 0.34949898719787598f, 0.43382999300956726f, 0.50729697942733765f, 0.57010501623153687f, 0.62341398000717163f, 0.66865599155426025f, 0.70718997716903687f, 0.74018502235412598f, 0.76862901449203491f, 0.79324597120285034f, 0.8146439790725708f, 0.83329999446868896f, 0.84960097074508667f, 0.86386102437973022f, 0.87634098529815674f, 0.88726699352264404f, 1.17709071003284634e-43f, 6.58941014274917747e-14f, 1.12094994619837962e-06f, 0.00044787500519305f, 0.00728174997493625f, 0.03418119996786118f, 0.08846849948167801f, 0.16411800682544708f, 0.24980400502681732f, 0.33453500270843506f, 0.41271701455116272f, 0.48244500160217285f, 0.54331201314926147f, 0.59608602523803711f, 0.64167797565460205f, 0.68114197254180908f, 0.71539402008056641f, 0.7452319860458374f, 0.77129900455474854f, 0.79410398006439209f, 0.81407999992370605f, 0.83158797025680542f, 0.846934974193573f, 0.86038398742675781f, 0.0f, 3.5722200588590534e-19f, 8.93677043478646738e-09f, 0.00003873859895975f, 0.00167270004749298f, 0.01264849957078695f, 0.04320650175213814f, 0.09630840271711349f, 0.16610400378704071f, 0.24392600357532501f, 0.32165700197219849f, 0.394569993019104f, 0.46081000566482544f, 0.51976299285888672f, 0.57175701856613159f, 0.61742901802062988f, 0.65750598907470703f, 0.69269400835037231f, 0.72362500429153442f, 0.75082802772521973f, 0.77473902702331543f, 0.79575198888778687f, 0.81420797109603882f, 0.83040601015090942f, 0.0f, 3.95292991891679393e-26f, 1.71184993263961971e-11f, 1.77651998001238098e-06f, 0.0002783710078802f, 0.00388711993582547f, 0.01858510076999664f, 0.05124599859118462f, 0.10246899724006653f, 0.16709500551223755f, 0.23837999999523163f, 0.31022000312805176f, 0.37857699394226074f, 0.44168499112129211f, 0.4988040030002594f, 0.54993897676467896f, 0.59550100564956665f, 0.63594001531600952f, 0.67177599668502808f, 0.70349597930908203f, 0.73152798414230347f, 0.75625097751617432f, 0.77802300453186035f, 0.79716801643371582f, 0.0f, 3.2483199352805935e-35f, 5.40527002565222188e-15f, 3.64182994871953269e-08f, 0.00003074659980484f, 0.00094859098317102f, 0.00691073015332222f, 0.02452139928936958f, 0.05809320136904716f, 0.10707399994134903f, 0.16711099445819855f, 0.23287899792194366f, 0.29971298575401306f, 0.36412099003791809f, 0.42443698644638062f, 0.47984799742698669f, 0.53011900186538696f, 0.57539498805999756f, 0.61597698926925659f, 0.65218400955200195f, 0.6844019889831543f, 0.71295899152755737f, 0.73819798231124878f, 0.7604449987411499f, 0.0f, 0.0f, 1.7447100275121598e-19f, 2.68698008287771017e-10f, 2.01520992959558498e-06f, 0.00017266000213567f, 0.00214895000681281f, 0.01039279997348785f, 0.03002390079200268f, 0.06362999975681305f, 0.11018999665975571f, 0.16611799597740173f, 0.22714599967002869f, 0.2896830141544342f, 0.35065999627113342f, 0.40850698947906494f, 0.46232399344444275f, 0.51169002056121826f, 0.55654400587081909f, 0.59701400995254517f, 0.63333100080490112f, 0.66571998596191406f, 0.69448697566986084f, 0.71991300582885742f, 0.0f, 0.0f, 3.08185990824019565e-25f, 5.37352009676722586e-13f, 6.76860025805581245e-08f, 0.00002156710070267f, 0.00053187098819762f, 0.00379640003666282f, 0.01394980028271675f, 0.03477099910378456f, 0.06777119636535645f, 0.11182600259780884f, 0.16402900218963623f, 0.22092700004577637f, 0.27971801161766052f, 0.33767500519752502f, 0.3932889997959137f, 0.44556498527526855f, 0.493927001953125f, 0.53815799951553345f, 0.57827800512313843f, 0.61434602737426758f, 0.64652997255325317f, 0.67506802082061768f, 0.0f, 0.0f, 1.27565998769738086e-32f, 1.98236004320260421e-16f, 9.54645029693779179e-10f, 1.650769945626962e-06f, 0.00009778440289665f, 0.00114505004603416f, 0.00568277994170785f, 0.01722680032253265f, 0.03851649910211563f, 0.0704336017370224f, 0.11193899810314178f, 0.16071000695228577f, 0.21397699415683746f, 0.2693760097026825f, 0.32457900047302246f, 0.37806499004364014f, 0.42872300744056702f, 0.4758630096912384f, 0.51915699243545532f, 0.55846899747848511f, 0.59376901388168335f, 0.62519502639770508f, 0.0f, 0.0f, 3.7106383335321156e-42f, 7.81385018096993734e-21f, 4.26179013954253172e-12f, 6.59224994592477742e-08f, 0.00001210350001202f, 0.00026765500660986f, 0.00194808002561331f, 0.00754345022141933f, 0.01991299912333488f, 0.04105570167303085f, 0.0715148001909256f, 0.11042399704456329f, 0.15595099329948425f, 0.20584699511528015f, 0.25806799530982971f, 0.31055599451065063f, 0.36178100109100342f, 0.41049200296401978f, 0.45592901110649109f, 0.49765899777412415f, 0.53551197052001953f, 0.56948697566986084f, 0.0f, 0.0f, 0.0f, 1.4501699354155858e-26f, 3.9408500097373126e-15f, 1.07906994450956972e-09f, 8.70304006639344152e-07f, 0.0000440725016233f, 0.0005269440007396f, 0.00279516004957259f, 0.00910075008869171f, 0.02173379994928837f, 0.04219720140099525f, 0.07087449729442596f, 0.10709299892187119f, 0.14939899742603302f, 0.19591200351715088f, 0.24481700360774994f, 0.29424700140953064f, 0.34261700510978699f, 0.38869300484657288f, 0.43174698948860168f, 0.47139298915863037f, 0.50751799345016479f, 0.0f, 0.0f, 0.0f, 3.37722993781223165e-34f, 3.80885988849822355e-19f, 4.90656994200922014e-12f, 2.86603007992880521e-08f, 4.38328015661682002e-06f, 0.00010134100011783f, 0.00081476598279551f, 0.00349242007359862f, 0.01008209958672523f, 0.02243220061063766f, 0.04172819852828979f, 0.06827779859304428f, 0.10154099762439728f, 0.14030000567436218f, 0.18292999267578125f, 0.22785000503063202f, 0.27340999245643616f, 0.31820300221443176f, 0.36118099093437195f, 0.40175101161003113f, 0.43962100148200989f, 0.0f, 0.0f, 0.0f, 9.8090892502737195e-45f, 1.13511000171572082e-24f, 3.09601003078345365e-15f, 2.82900008974351636e-10f, 2.00208006617685896e-07f, 0.00001151220021711f, 0.00016400900494773f, 0.00102415005676448f, 0.00382522004656494f, 0.01021770015358925f, 0.02173330076038837f, 0.03936100006103516f, 0.06336659938097f, 0.09330789744853973f, 0.12818600237369537f, 0.16668100655078888f, 0.20739200711250305f, 0.24903899431228638f, 0.29063498973846436f, 0.33134400844573975f, 0.37064099311828613f, 0.0f, 0.0f, 0.0f, 0.0f, 8.14998004479130106e-33f, 6.36954985683458947e-20f, 3.45817992297714483e-13f, 2.37365993527305363e-09f, 5.25424979969102424e-07f, 0.00001739979961712f, 0.00018874299712479f, 0.00102673994842917f, 0.00357491988688707f, 0.00922095961868763f, 0.01929700002074242f, 0.03473329916596413f, 0.05588230118155479f, 0.08250939846038818f, 0.1139099970459938f, 0.14910100400447845f, 0.18701300024986267f, 0.22664099931716919f, 0.26713100075721741f, 0.3078019917011261f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 7.3832999238063224e-28f, 4.4141699295504271e-18f, 1.48473995684877957e-12f, 3.29401994569877843e-09f, 4.59630996374471579e-07f, 0.00001273939960811f, 0.00013086199760437f, 0.00071139499777928f, 0.00253174011595547f, 0.00673073995858431f, 0.01454710029065609f, 0.02702569961547852f, 0.04481859877705574f, 0.06811539828777313f, 0.09668000042438507f, 0.12994599342346191f, 0.1671299934387207f, 0.2073339968919754f, 0.24963200092315674f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 3.35172992357784324e-37f, 1.16603995591046571e-24f, 3.39939997419364372e-17f, 1.64230001126197678e-12f, 1.9398800343850553e-09f, 2.402420022917795e-07f, 7.1422400651499629e-06f, 0.00008337580220541f, 0.0005176099948585f, 0.00207298994064331f, 0.00607771007344127f, 0.01419879961758852f, 0.0280108992010355f, 0.04858930036425591f, 0.07628270238637924f, 0.11069700121879578f, 0.15084299445152283f, 0.19536399841308594f
} };
__device__ static const FixedArray<float, 576>  SHEEN_ALBEDO_0 = { {
    0.62089997529983521f, 0.49450001120567322f, 0.38080000877380371f, 0.28439998626708984f, 0.20010000467300415f, 0.1257999986410141f, 0.05990000069141388f, 0.00109999999403954f, -0.05160000175237656f, -0.09889999777078629f, -0.14159999787807465f, -0.18009999394416809f, -0.2151000052690506f, -0.24690000712871552f, -0.27590000629425049f, -0.30230000615119934f, -0.32649999856948853f, -0.34860000014305115f, -0.36890000104904175f, -0.38760000467300415f, -0.40479999780654907f, -0.42070001363754272f, -0.43439999222755432f, -0.44929999113082886f, 0.59240001440048218f, 0.47049999237060547f, 0.35899999737739563f, 0.26440000534057617f, 0.18150000274181366f, 0.10830000042915344f, 0.04329999908804893f, -0.01470000017434359f, -0.066600002348423f, -0.11339999735355377f, -0.15549999475479126f, -0.19370000064373016f, -0.22820000350475311f, -0.25970000028610229f, -0.28830000758171082f, -0.31450000405311584f, -0.33840000629425049f, -0.36039999127388f, -0.38049998879432678f, -0.39899998903274536f, -0.41609999537467957f, -0.43180000782012939f, -0.44539999961853027f, -0.46070000529289246f, 0.5228000283241272f, 0.40599998831748962f, 0.30259999632835388f, 0.21250000596046448f, 0.13330000638961792f, 0.06319999694824219f, 0.00069999997504056f, -0.05510000139474869f, -0.10520000010728836f, -0.15039999783039093f, -0.19120000302791595f, -0.2281000018119812f, -0.26170000433921814f, -0.2921999990940094f, -0.31999999284744263f, -0.34549999237060547f, -0.36869999766349792f, -0.39010000228881836f, -0.40970000624656677f, -0.42770001292228699f, -0.44440001249313354f, -0.45969998836517334f, -0.47389999032020569f, -0.48800000548362732f, 0.43569999933242798f, 0.32769998908042908f, 0.23160000145435333f, 0.14730000495910645f, 0.07280000299215317f, 0.00659999996423721f, -0.05260000005364418f, -0.10559999942779541f, -0.1534000039100647f, -0.19650000333786011f, -0.23549999296665192f, -0.27090001106262207f, -0.30309998989105225f, -0.33239999413490295f, -0.35920000076293945f, -0.38359999656677246f, -0.40599998831748962f, -0.42660000920295715f, -0.44549998641014099f, -0.46290001273155212f, -0.47900000214576721f, -0.49380001425743103f, -0.50749999284744263f, -0.52090001106262207f, 0.33129999041557312f, 0.23459999263286591f, 0.14740000665187836f, 0.07010000199079514f, 0.00139999995008111f, -0.0601000003516674f, -0.11519999802112579f, -0.16490000486373901f, -0.20970000326633453f, -0.25029999017715454f, -0.28720000386238098f, -0.3206000030040741f, -0.35109999775886536f, -0.37900000810623169f, -0.40439999103546143f, -0.42770001292228699f, -0.44900000095367432f, -0.46869999170303345f, -0.48669999837875366f, -0.5033000111579895f, -0.5187000036239624f, -0.53289997577667236f, -0.54600000381469727f, -0.55860000848770142f, 0.21109999716281891f, 0.12790000438690186f, 0.0511000007390976f, -0.01769999973475933f, -0.07970000058412552f, -0.13549999892711639f, -0.18600000441074371f, -0.23160000145435333f, -0.27300000190734863f, -0.31069999933242798f, -0.34490001201629639f, -0.37619999051094055f, -0.40470001101493835f, -0.43070000410079956f, -0.4546000063419342f, -0.476500004529953f, -0.49660000205039978f, -0.51510000228881836f, -0.53210002183914185f, -0.54780000448226929f, -0.56230002641677856f, -0.57580000162124634f, -0.58819997310638428f, -0.60009998083114624f, 0.0754999965429306f, 0.00800000037997961f, -0.05649999901652336f, -0.11569999903440475f, -0.16979999840259552f, -0.21920000016689301f, -0.26420000195503235f, -0.3052000105381012f, -0.34270000457763672f, -0.37689998745918274f, -0.40819999575614929f, -0.43680000305175781f, -0.46299999952316284f, -0.48710000514984131f, -0.50910001993179321f, -0.52939999103546143f, -0.54809999465942383f, -0.56529998779296875f, -0.5810999870300293f, -0.59570002555847168f, -0.60930001735687256f, -0.6218000054359436f, -0.63340002298355103f, -0.6445000171661377f, -0.07569999992847443f, -0.12489999830722809f, -0.17569999396800995f, -0.22380000352859497f, -0.26890000700950623f, -0.3107999861240387f, -0.34959998726844788f, -0.38539999723434448f, -0.41839998960494995f, -0.44870001077651978f, -0.47659999132156372f, -0.50230002403259277f, -0.52590000629425049f, -0.54759997129440308f, -0.56760001182556152f, -0.58600002527236938f, -0.6029999852180481f, -0.61870002746582031f, -0.63330000638961792f, -0.64670002460479736f, -0.6590999960899353f, -0.67059999704360962f, -0.68129998445510864f, -0.69160002470016479f, -0.24320000410079956f, -0.27120000123977661f, -0.30640000104904175f, -0.34209999442100525f, -0.37700000405311584f, -0.41060000658035278f, -0.44229999184608459f, -0.47220000624656677f, -0.50010001659393311f, -0.52600002288818359f, -0.55010002851486206f, -0.57239997386932373f, -0.59310001134872437f, -0.61220002174377441f, -0.62989997863769531f, -0.64620000123977661f, -0.66140002012252808f, -0.6754000186920166f, -0.68839997053146362f, -0.70039999485015869f, -0.71160000562667847f, -0.72200000286102295f, -0.73159998655319214f, -0.74089998006820679f, -0.42809998989105225f, -0.43149998784065247f, -0.44920000433921814f, -0.47099998593330383f, -0.49459999799728394f, -0.51880002021789551f, -0.54269999265670776f, -0.5658000111579895f, -0.58799999952316284f, -0.60900002717971802f, -0.62870001792907715f, -0.64730000495910645f, -0.6646999716758728f, -0.68080002069473267f, -0.69590002298355103f, -0.70999997854232788f, -0.72299998998641968f, -0.73509997129440308f, -0.74639999866485596f, -0.75690001249313354f, -0.76670002937316895f, -0.77579998970031738f, -0.78430002927780151f, -0.79250001907348633f, -0.63230001926422119f, -0.60759997367858887f, -0.60519999265670776f, -0.61119997501373291f, -0.62209999561309814f, -0.63580000400543213f, -0.65090000629425049f, -0.66659998893737793f, -0.68239998817443848f, -0.69789999723434448f, -0.71289998292922974f, -0.7271999716758728f, -0.74089998006820679f, -0.75379997491836548f, -0.76590001583099365f, -0.77740001678466797f, -0.78810000419616699f, -0.79809999465942383f, -0.80750000476837158f, -0.81629997491836548f, -0.82450002431869507f, -0.83209997415542603f, -0.83929997682571411f, -0.84630000591278076f, -0.85790002346038818f, -0.80119997262954712f, -0.77600002288818359f, -0.76410001516342163f, -0.76059997081756592f, -0.76239997148513794f, -0.76770001649856567f, -0.7750999927520752f, -0.78380000591278076f, -0.79309999942779541f, -0.80279999971389771f, -0.8125f, -0.82200002670288086f, -0.8312000036239624f, -0.8400999903678894f, -0.84859997034072876f, -0.85670000314712524f, -0.86440002918243408f, -0.8716999888420105f, -0.87849998474121094f, -0.88499999046325684f, -0.89099997282028198f, -0.89670002460479736f, -0.90240001678466797f, -1.10769999027252197f, -1.01429998874664307f, -0.96329998970031738f, -0.93110001087188721f, -0.91140002012252808f, -0.89990001916885376f, -0.89410001039505005f, -0.89219999313354492f, -0.89289999008178711f, -0.89539998769760132f, -0.89910000562667847f, -0.9035000205039978f, -0.90850001573562622f, -0.91360002756118774f, -0.9189000129699707f, -0.92419999837875366f, -0.92940002679824829f, -0.93440002202987671f, -0.93930000066757202f, -0.9440000057220459f, -0.94849997758865356f, -0.95270001888275146f, -0.95679998397827148f, -0.96100002527236938f, -1.38499999046325684f, -1.24950003623962402f, -1.16919994354248047f, -1.11409997940063477f, -1.07599997520446777f, -1.0494999885559082f, -1.03129994869232178f, -1.01880002021789551f, -1.01059997081756592f, -1.00539994239807129f, -1.00240004062652588f, -1.00109994411468506f, -1.0009000301361084f, -1.00150001049041748f, -1.00279998779296875f, -1.00440001487731934f, -1.00639998912811279f, -1.00849997997283936f, -1.01069998741149902f, -1.0130000114440918f, -1.01530003547668457f, -1.01750004291534424f, -1.01979994773864746f, -1.02230000495910645f, -1.69420003890991211f, -1.51020002365112305f, -1.39649999141693115f, -1.31540000438690186f, -1.2565000057220459f, -1.21309995651245117f, -1.18079996109008789f, -1.15649998188018799f, -1.13820004463195801f, -1.12440001964569092f, -1.11389994621276855f, -1.10599994659423828f, -1.10010004043579102f, -1.09560000896453857f, -1.09230005741119385f, -1.09000003337860107f, -1.08829998970031738f, -1.08710002899169922f, -1.08640003204345703f, -1.08599996566772461f, -1.08580005168914795f, -1.08580005168914795f, -1.08599996566772461f, -1.0866999626159668f, -2.04089999198913574f, -1.80079996585845947f, -1.64869999885559082f, -1.53789997100830078f, -1.45539999008178711f, -1.392799973487854f, -1.34459996223449707f, -1.30700004100799561f, -1.27730000019073486f, -1.25380003452301025f, -1.23489999771118164f, -1.21959996223449707f, -1.20720005035400391f, -1.19700002670288086f, -1.18859994411468506f, -1.18169999122619629f, -1.17589998245239258f, -1.17100000381469727f, -1.16690003871917725f, -1.16349995136260986f, -1.16059994697570801f, -1.15810000896453857f, -1.15600001811981201f, -1.15470004081726074f, -2.43269991874694824f, -2.12700009346008301f, -1.93060004711151123f, -1.78569996356964111f, -1.67610001564025879f, -1.59159994125366211f, -1.52530002593994141f, -1.47249996662139893f, -1.4299999475479126f, -1.39540004730224609f, -1.36689996719360352f, -1.3432999849319458f, -1.32350003719329834f, -1.30680000782012939f, -1.29270005226135254f, -1.28059995174407959f, -1.27009999752044678f, -1.26110005378723145f, -1.25329995155334473f, -1.24639999866485596f, -1.24039995670318604f, -1.23500001430511475f, -1.23029994964599609f, -1.22669994831085205f, -2.87989997863769531f, -2.49659991264343262f, -2.24860000610351562f, -2.06410002708435059f, -1.92330002784729004f, -1.8135000467300415f, -1.72640001773834229f, -1.65620005130767822f, -1.59899997711181641f, -1.55169999599456787f, -1.51230001449584961f, -1.47909998893737793f, -1.45099997520446777f, -1.42690002918243408f, -1.40610003471374512f, -1.3881000280380249f, -1.37240004539489746f, -1.35860002040863037f, -1.34640002250671387f, -1.33570003509521484f, -1.32609999179840088f, -1.31749999523162842f, -1.30980002880096436f, -1.30359995365142822f, -3.39750003814697266f, -2.92090010643005371f, -2.6119999885559082f, -2.38100004196166992f, -2.20359992980957031f, -2.0643000602722168f, -1.95290005207061768f, -1.86249995231628418f, -1.7882000207901001f, -1.72619998455047607f, -1.67410004138946533f, -1.62989997863769531f, -1.59200000762939453f, -1.55929994583129883f, -1.53090000152587891f, -1.50610005855560303f, -1.48430001735687256f, -1.46500003337860107f, -1.44790005683898926f, -1.43260002136230469f, -1.4189000129699707f, -1.40649998188018799f, -1.39540004730224609f, -1.38629996776580811f, -4.00810003280639648f, -3.41639995574951172f, -3.03419995307922363f, -2.74749994277954102f, -2.52649998664855957f, -2.35209989547729492f, -2.21210002899169922f, -2.09780001640319824f, -2.00309991836547852f, -1.92390000820159912f, -1.85679996013641357f, -1.7994999885559082f, -1.75020003318786621f, -1.70739996433258057f, -1.66999995708465576f, -1.6371999979019165f, -1.60819995403289795f, -1.58239996433258057f, -1.55949997901916504f, -1.53890001773834229f, -1.52040004730224609f, -1.50370001792907715f, -1.48860001564025879f, -1.47609996795654297f, -4.7491002082824707f, -4.00920009613037109f, -3.53640007972717285f, -3.18140006065368652f, -2.90700006484985352f, -2.69000005722045898f, -2.5150001049041748f, -2.37150001525878906f, -2.25230002403259277f, -2.15199995040893555f, -2.06680011749267578f, -1.99370002746582031f, -1.93060004711151123f, -1.87559998035430908f, -1.82739996910095215f, -1.78489995002746582f, -1.74730002880096436f, -1.71379995346069336f, -1.68389999866485596f, -1.65699994564056396f, -1.63279998302459717f, -1.6109999418258667f, -1.59109997749328613f, -1.5746999979019165f, -5.68760013580322266f, -4.74030017852783203f, -4.15259981155395508f, -3.71110010147094727f, -3.36949992179870605f, -3.09859991073608398f, -2.87960004806518555f, -2.69939994812011719f, -2.54920005798339844f, -2.42239999771118164f, -2.31439995765686035f, -2.22140002250671387f, -2.1408998966217041f, -2.07069993019104004f, -2.00900006294250488f, -1.95459997653961182f, -1.90629994869232178f, -1.86329996585845947f, -1.82480001449584961f, -1.79030001163482666f, -1.75919997692108154f, -1.73099994659423828f, -1.70550000667572021f, -1.68429994583129883f, -6.68940019607543945f, -5.34350013732910156f, -4.86259984970092773f, -4.34409999847412109f, -3.93390011787414551f, -3.60269999504089355f, -3.33100008964538574f, -3.10509991645812988f, -2.91510009765625f, -2.75390005111694336f, -2.61590003967285156f, -2.49690008163452148f, -2.3935999870300293f, -2.30340003967285156f, -2.22420001029968262f, -2.15440011024475098f, -2.09240007400512695f, -2.03730010986328125f, -1.98800003528594971f, -1.94369995594024658f, -1.90390002727508545f, -1.86790001392364502f, -1.83480000495910645f, -1.8078000545501709f, -9.69550037384033203f, -7.62489986419677734f, -6.61070013046264648f, -5.72329998016357422f, -5.04829978942871094f, -4.52129983901977539f, -4.10120010375976562f, -3.76049995422363281f, -3.48009991645812988f, -3.24640011787414551f, -3.04959988594055176f, -2.88229990005493164f, -2.738800048828125f, -2.61479997634887695f, -2.50699996948242188f, -2.41269993782043457f, -2.32960009574890137f, -2.25620007514953613f, -2.19090008735656738f, -2.13269996643066406f, -2.08049988746643066f, -2.03349995613098145f, -1.99049997329711914f, -1.95369994640350342f
} };
__device__ __forceinline__ SheenProfile sheenProfile(float3  v_3, float3  n_i_2, BSDFMaterial material_12)
{
    SheenProfile _S583 = SheenProfile_x24init_0(false, 0.0f);
    float _S584 = rgb_to_greyscale(material_12.sheen);
    bool _S585 = _S584 > 0.0f;
    SheenProfile profile_0;
    if(_S585)
    {
        float _S586 = clamp_0((F32_sqrt(((F32_max((dot_0(n_i_2, v_3)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S587 = (U32_min((uint(_S586)), (22U)));
        float _S588 = (F32_sqrt((0.05000000074505806f)));
        float _S589 = (F32_sqrt((0.00999999977648258f)));
        bool _S590 = (material_12.velvet) > 0.0f;
        float _S591 = _slang_select(_S590, _S589,_S588);
        float _S592 = (clamp_0((F32_sqrt(((F32_max((material_12.sheen_roughness), (0.0f)))))), _S591, 1.0f) - _S591) / (1.0f - _S591) * 23.0f;
        uint _S593 = (U32_min((uint(_S592)), (22U)));
        uint _S594 = _S587 * 24U + _S593;
        float _S595 = _S586 - float(_S587);
        float _S596 = _S592 - float(_S593);
        if(_S590)
        {
            uint _S597 = _S594 + 24U;
            float _S598 = VELVET_ALBEDO_0[_S594] + (VELVET_ALBEDO_0[_S597] - VELVET_ALBEDO_0[_S594]) * _S595;
            uint _S599 = _S594 + 1U;
            float _S600 = VELVET_ALBEDO_0[_S599] + (VELVET_ALBEDO_0[_S597 + 1U] - VELVET_ALBEDO_0[_S599]) * _S595;
            SheenProfile _S601 = SheenProfile_x24init_0(true, _S598 + (_S600 - _S598) * _S596);
            profile_0 = _S601;
        }
        else
        {
            uint _S602 = _S594 + 24U;
            float _S603 = SHEEN_ALBEDO_0[_S594] + (SHEEN_ALBEDO_0[_S602] - SHEEN_ALBEDO_0[_S594]) * _S595;
            uint _S604 = _S594 + 1U;
            float _S605 = SHEEN_ALBEDO_0[_S604] + (SHEEN_ALBEDO_0[_S602 + 1U] - SHEEN_ALBEDO_0[_S604]) * _S595;
            SheenProfile _S606 = SheenProfile_x24init_0(true, (F32_exp((_S603 + (_S605 - _S603) * _S596))));
            profile_0 = _S606;
        }
    }
    else
    {
        profile_0 = _S583;
    }
    return profile_0;
}

static __device__ float3  min_1(float3  x_16, float3  y_4)
{
    float3  result_9;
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
        *_slang_vector_get_element_ptr(&result_9, i_9) = (F32_min((_slang_vector_get_element(x_16, i_9)), (_slang_vector_get_element(y_4, i_9))));
        i_9 = i_9 + int(1);
    }
    return result_9;
}

static __device__ float3  clamp_1(float3  x_17, float3  minBound_1, float3  maxBound_1)
{
    return min_1(max_0(x_17, minBound_1), maxBound_1);
}

__device__ __forceinline__ float3  coatSeries(CoatFrame coat_frame_1, BSDFMaterial material_13)
{
    float3  _S607 = make_float3 (0.0f);
    bool _S608 = (coat_frame_1.ior) > 0.0f;
    float3  series_0;
    if(_S608)
    {
        float _S609 = coat_frame_1.ior * coat_frame_1.ior;
        float _S610 = _S609 * _S609;
        float _S611 = coat_frame_1.ior - 1.0f;
        float _S612 = coat_frame_1.ior + 1.0f;
        float _S613 = _S609 - 1.0f;
        float _S614 = _S609 + 1.0f;
        float _S615 = _S610 - 1.0f;
        float _S616 = _S614 * _S615;
        float _S617 = 0.5f + _S611 * (3.0f * coat_frame_1.ior + 1.0f) / (6.0f * _S612 * _S612) + _S609 * _S613 * _S613 / (_S614 * _S614 * _S614) * (F32_log((_S611 / _S612))) - 2.0f * _S609 * coat_frame_1.ior * (_S609 + 2.0f * coat_frame_1.ior - 1.0f) / _S616 + 8.0f * _S610 * (_S610 + 1.0f) / (_S616 * _S615) * (F32_log((coat_frame_1.ior)));
        float _S618 = 1.0f - (1.0f - _S617) / _S609;
        float3  _S619 = make_float3 (1.0f) - material_13.albedo;
        float3  _S620 = clamp_1(material_13.albedo + _S619 / make_float3 (21.0f) - (make_float3 (1.0f) - material_13.specular_tint) * (material_13.albedo + _S619 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S607, make_float3 (1.0f));
        float3  _S621 = mix_0(material_13.albedo, _S620, material_13.metallic);
        float3  _S622 = material_13.coat_tint;
        float3  _S623 = _S622 * _S622 * make_float3 (1.0f - _S618) / (make_float3 (1.0f) - _S621 * make_float3 (_S618));
        series_0 = _S623;
    }
    else
    {
        series_0 = _S607;
    }
    return series_0;
}

__device__ __forceinline__ float3  reflectedHalf(float3  in_dir_2, float3  out_dir_0)
{
    float3  _S624 = negate_0(in_dir_2);
    float3  _S625 = _S624 + out_dir_0;
    float3  _S626 = ((((_S625)) * make_float3(rnorm3df(((_S625)).x, ((_S625)).y, ((_S625)).z))));
    return _S626;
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

static __device__ float3  refract_0(float3  i_10, float3  n_8, float eta_0)
{
    float _S627 = dot_0(n_8, i_10);
    float _S628 = 1.0f - eta_0 * eta_0 * (1.0f - _S627 * _S627);
    if(_S628 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_10 - make_float3 (eta_0 * _S627 + (F32_sqrt((_S628)))) * n_8;
}

static __device__ float3  reflect_0(float3  i_11, float3  n_9)
{
    return i_11 - make_float3 (2.0f * dot_0(n_9, i_11)) * n_9;
}

__device__ float anisotropicG1(float3  w_1, float2  alphas_2)
{
    float _S629 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S629 / (_S629 + length_0(make_float3 (alphas_2.x * w_1.x, alphas_2.y * w_1.y, _S629)));
}

__device__ float smithG1(float alpha_3, float n_dot_x_0)
{
    bool _S630 = !(alpha_3 > 0.0f);
    if(_S630)
    {
        return 1.0f;
    }
    float _S631 = alpha_3 * alpha_3;
    return 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S631 + (1.0f - _S631) * n_dot_x_0 * n_dot_x_0))));
}

__device__ float maskingG1(float3  l_0, float3  n_i_3, float side_1, float alpha_4, AnisotropicFrame frame_2)
{
    bool _S632 = (frame_2.alphas.x) > 0.0f;
    if(_S632)
    {
        float3  _S633 = anisotropicLocal(l_0, frame_2.tangent, n_i_3 * make_float3 (side_1));
        float _S634 = anisotropicG1(_S633, frame_2.alphas);
        return _S634;
    }
    float _S635 = smithG1(alpha_4, (F32_max((side_1 * dot_0(n_i_3, l_0)), (0.0f))));
    return _S635;
}

struct HalfTerms_0
{
    float v_dot_h_0;
    float3  refracted_0;
    float3  F_dielectric_0;
    float G1_l_0;
};

static __device__ HalfTerms_0 HalfTerms_x24init_0(float v_dot_h_1, float3  refracted_1, float3  F_dielectric_1, float G1_l_1)
{
    HalfTerms_0 _S636;
    (&_S636)->v_dot_h_0 = v_dot_h_1;
    (&_S636)->refracted_0 = refracted_1;
    (&_S636)->F_dielectric_0 = F_dielectric_1;
    (&_S636)->G1_l_0 = G1_l_1;
    return _S636;
}

struct CoatLayer_0
{
    float3  coat_1;
    float3  up_0;
    float3  through_1;
};

static __device__ CoatLayer_0 CoatLayer_x24init_0(float3  coat_2, float3  up_1, float3  through_2)
{
    CoatLayer_0 _S637;
    (&_S637)->coat_1 = coat_2;
    (&_S637)->up_0 = up_1;
    (&_S637)->through_1 = through_2;
    return _S637;
}

__device__ __forceinline__ float coatFresnel(float3  in_dir_3, float3  v_4, float3  coat_h_1, CoatFrame coat_frame_2, float eta_i_3, bool behind_1)
{
    float _S638 = dot_0(coat_frame_2.normal, reflect_0(in_dir_3, coat_h_1));
    float _S639 = (F32_abs((dot_0(v_4, coat_h_1))));
    float _S640 = eta_i_3 / coat_frame_2.ior * (F32_sqrt(((F32_max((1.0f - _S639 * _S639), (0.0f))))));
    float _S641 = (F32_sqrt(((F32_max((1.0f - _S640 * _S640), (0.0f))))));
    float _S642 = _slang_select(behind_1, _S641,_S639);
    float _S643 = _slang_select(behind_1, coat_frame_2.ior,1.0f);
    float _S644 = _slang_select(behind_1, 1.0f,coat_frame_2.ior);
    float _S645 = fresnel(_S642, _S643, _S644);
    float _S646 = smithG1(coat_frame_2.alpha, _S638);
    float _S647 = _S645 * _S646;
    bool _S648 = _S638 > 0.0f;
    float _S649 = _slang_select(_S648, _S647,0.0f);
    return _S649;
}

static __device__ Weights Weights_x24init_0(float v_dot_h_2, float3  refracted_2, float3  F_0, float reflect_weight_0, float3  diffuse_weight_0, float3  refract_weight_0, float p_diffuse_0, float p_reflect_0, float p_refract_0, float p_sheen_velvet_0, float p_toon_0, float3  sheen_1, float3  toon_1, float3  coat_3, float p_coat_0, float translucent_share_0)
{
    Weights _S650;
    (&_S650)->v_dot_h = v_dot_h_2;
    (&_S650)->refracted = refracted_2;
    (&_S650)->F = F_0;
    (&_S650)->reflect_weight = reflect_weight_0;
    (&_S650)->diffuse_weight = diffuse_weight_0;
    (&_S650)->refract_weight = refract_weight_0;
    (&_S650)->p_diffuse = p_diffuse_0;
    (&_S650)->p_reflect = p_reflect_0;
    (&_S650)->p_refract = p_refract_0;
    (&_S650)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S650)->p_toon = p_toon_0;
    (&_S650)->sheen = sheen_1;
    (&_S650)->toon = toon_1;
    (&_S650)->coat = coat_3;
    (&_S650)->p_coat = p_coat_0;
    (&_S650)->translucent_share = translucent_share_0;
    return _S650;
}

__device__ float translucentShare(BSDFMaterial material_14)
{
    float _S651 = rgb_to_greyscale(material_14.translucent);
    float _S652 = rgb_to_greyscale(material_14.albedo);
    float _S653 = _S651 / (_S652 + _S651);
    bool _S654 = _S651 > 0.0f;
    float _S655 = _slang_select(_S654, _S653,0.0f);
    return _S655;
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_4, float3  v_5, float3  n_i_4, float3  h_1, float3  coat_h_2, float3  ggx_n_0, float3  coat_n_0, AnisotropicFrame frame_3, SheenProfile sheen_profile_0, CoatFrame coat_frame_3, float3  coat_series_0, BSDFMaterial material_15, float eta_i_4, float eta_o_3)
{
    float _S656 = (F32_min(((F32_sqrt((material_15.specular_level))) * (F32_abs((eta_i_4 - eta_o_3))) / (eta_i_4 + eta_o_3)), (0.9999847412109375f)));
    float _S657 = _S656 * _S656;
    float _S658 = (1.0f + _S656) / (1.0f - _S656);
    float3  _S659 = make_float3 (1.0f);
    float3  _S660 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_2;
    float3  scale_1;
    if(sheen_profile_0.on)
    {
        float _S661 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S662 = make_float3 (1.0f) - material_15.sheen * make_float3 (_S661);
        float _S663 = rgb_to_greyscale(material_15.sheen);
        float _S664 = _S663 * _S661;
        float3  _S665 = material_15.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S664;
        sheen_2 = _S665;
        scale_1 = _S662;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_2 = _S660;
        scale_1 = _S659;
    }
    float _S666 = (F32_abs((material_15.toon.x)));
    bool _S667 = _S666 > 0.0f;
    float toon_component_0;
    float3  toon_2;
    if(_S667)
    {
        float _S668 = (F32_min((_S666), (1.0f)));
        float3  scale_2 = scale_1 * make_float3 (1.0f - _S668);
        float _S669 = rgb_to_greyscale(material_15.albedo);
        float _S670 = _S668 * _S669;
        float3  _S671 = make_float3 (_S668) * material_15.albedo;
        toon_component_0 = _S670;
        toon_2 = _S671;
        scale_1 = scale_2;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_2 = _S660;
    }
    bool _S672 = (material_15.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S672)
    {
        float _S673 = frame_3.alphas.x;
        float _S674 = (F32_sqrt(((F32_min((_S673), (frame_3.alphas.y))))));
        bool _S675 = _S673 > 0.0f;
        float _S676 = _slang_select(_S675, _S674,material_15.roughness);
        float _S677 = _S676 * _S676;
        float _S678 = (F32_pow((_S677), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S677) / (1.0f + 1.28094995021820068f * _S677);
        bool _S679 = _S677 > 0.0f;
        float _S680 = _slang_select(_S679, _S678,0.0f);
        float _S681 = clamp_0(dot_0(n_i_4, v_5), 0.0f, 1.0f);
        float _S682 = _S677 * _S676;
        float _S683 = (F32_min((1.00064504146575928f - _S676 * (0.00375499995425344f + _S681 * (-0.04133399948477745f + _S681 * (-0.90938502550125122f + _S681 * 0.35275399684906006f))) - _S677 * (0.27602800726890564f + _S681 * (1.27023398876190186f + _S681 * 0.04740000143647194f)) - _S682 * (0.31452900171279907f - _S681 * 0.34830701351165771f) + _S682 * _S676 * 0.27229699492454529f), (1.0f)));
        float3  _S684 = make_float3 (1.0f) - material_15.albedo;
        float3  _S685 = clamp_1(material_15.albedo + _S684 / make_float3 (21.0f) - (make_float3 (1.0f) - material_15.specular_tint) * (material_15.albedo + _S684 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S660, _S659);
        float3  _S686 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - _S685 * make_float3 (_S680)), make_float3 (1.0f / (F32_max((_S683), (0.0000152587890625f)))));
        rebounce_0 = _S686;
    }
    else
    {
        rebounce_0 = _S659;
    }
    float _S687 = dot_0(h_1, v_5);
    float _S688 = (F32_abs((_S687)));
    bool _S689 = eta_i_4 > eta_o_3;
    float _S690 = _slang_select(_S689, _S658,1.0f);
    float _S691 = _slang_select(_S689, 1.0f,_S658);
    float _S692 = fresnel(_S688, _S690, _S691);
    float _S693 = eta_i_4 * eta_i_4;
    float _S694 = eta_o_3 * eta_o_3;
    bool _S695 = (_S693 * (1.0f - _S687 * _S687)) >= _S694;
    float3  _S696 = material_15.specular_tint * make_float3 (_S657);
    float3  _S697 = make_float3 (1.0f) - _S696;
    float _S698 = 1.0f - _S657;
    float3  _S699 = _S696 + _S697 * make_float3 (_S692 - _S657) / make_float3 (_S698);
    float3  _S700 = _slang_select(_S695, _S659,_S699);
    bool _S701 = (material_15.transmission) > 0.0f;
    bool _S702;
    if(_S701)
    {
        _S702 = !_S695;
    }
    else
    {
        _S702 = false;
    }
    float3  refracted_3;
    if(_S702)
    {
        float _S703 = eta_i_4 / eta_o_3;
        float3  _S704 = refract_0(in_dir_4, h_1, _S703);
        float3  _S705 = ((((_S704)) * make_float3(rnorm3df(((_S704)).x, ((_S704)).y, ((_S704)).z))));
        refracted_3 = _S705;
    }
    else
    {
        refracted_3 = _S660;
    }
    float _S706 = 1.0f - material_15.metallic;
    float _S707 = (1.0f - material_15.transmission) * _S706;
    bool _S708 = _S707 > 0.0f;
    float G1_l_2;
    if(_S708)
    {
        float _S709 = material_15.roughness;
        float _S710 = maskingG1(reflect_0(in_dir_4, h_1), n_i_4, 1.0f, _S709 * _S709, frame_3);
        G1_l_2 = _S710;
    }
    else
    {
        G1_l_2 = 0.0f;
    }
    HalfTerms_0 _S711 = HalfTerms_x24init_0(_S687, refracted_3, _S700, G1_l_2);
    CoatLayer_0 _S712 = CoatLayer_x24init_0(_S660, _S659, _S659);
    bool _S713 = (dot_0(coat_h_2, coat_h_2)) > 0.0f;
    CoatLayer_0 layer_1;
    if(_S713)
    {
        float _S714 = coatFresnel(in_dir_4, v_5, coat_h_2, coat_frame_3, eta_i_4, _S689);
        float _S715 = material_15.coat * _S714;
        float3  _S716 = material_15.coat_tint;
        float3  _S717 = _S716 * _S716;
        float3  _S718 = _slang_select(_S689, _S717,_S659);
        float3  _S719 = make_float3 (_S715) * _S718;
        float _S720 = 1.0f - _S714;
        bool _S721 = !_S689;
        float3  _S722 = _slang_select(_S721, coat_series_0,_S659);
        float3  _S723 = mix_0(_S659, make_float3 (_S720) * _S722, material_15.coat);
        float3  _S724 = mix_0(_S659, make_float3 (_S720) * material_15.coat_tint, material_15.coat);
        CoatLayer_0 _S725 = CoatLayer_x24init_0(_S719, _S723, _S724);
        layer_1 = _S725;
    }
    else
    {
        layer_1 = _S712;
    }
    float3  _S726 = scale_1 * layer_1.coat_1;
    float _S727 = rgb_to_greyscale(_S726);
    float3  F_metal_0;
    if(_S672)
    {
        float _S728 = (F32_min(((F32_abs((_S711.v_dot_h_0)))), (1.0f)));
        float _S729 = 1.0f - _S728;
        float _S730 = _S729 * _S729;
        float3  _S731 = make_float3 (1.0f) - material_15.albedo;
        float3  _S732 = material_15.albedo + _S731 * make_float3 (0.46266436576843262f);
        float3  _S733 = clamp_1(material_15.albedo + _S731 * make_float3 (_S730) * make_float3 (_S730) * make_float3 (_S729) - (make_float3 (1.0f) - material_15.specular_tint) * _S732 * make_float3 (_S728) * make_float3 (_S730) * make_float3 (_S730) * make_float3 (_S730) * make_float3 (17.65138435363769531f), _S660, _S659);
        F_metal_0 = _S733;
    }
    else
    {
        F_metal_0 = _S660;
    }
    float3  _S734 = mix_0(_S711.F_dielectric_0, F_metal_0 * rebounce_0, material_15.metallic);
    CoatLayer_0 _S735 = layer_1;
    float3  F_1 = _S734 * scale_1 * layer_1.up_0;
    float _S736 = rgb_to_greyscale(F_1);
    float3  _S737 = make_float3 (_S707) * (make_float3 (1.0f) - _S711.F_dielectric_0 * make_float3 (_S711.G1_l_0)) * scale_1;
    float3  _S738 = _S737 * _S735.up_0;
    float _S739 = material_15.transmission * _S706;
    float3  _S740 = make_float3 (_S739) * (make_float3 (1.0f) - _S711.F_dielectric_0) * scale_1;
    CoatLayer_0 _S741 = layer_1;
    float3  _S742 = _S740 * layer_1.through_1;
    float _S743 = (F32_max((_S736), (0.0f)));
    float _S744 = rgb_to_greyscale(_S738);
    float _S745 = (F32_max((_S744), (0.0f)));
    float _S746 = rgb_to_greyscale(_S742);
    float _S747 = length_0(_S711.refracted_0);
    float _S748 = sign_0(_S747);
    float _S749 = (F32_max((_S746 * _S748), (0.0f)));
    float _S750 = _S743 + _S745 + _S749 + toon_component_0 + _S727;
    float _S751 = (F32_min((sheen_component_0), (1.0f)));
    bool _S752 = sheen_component_0 > 0.0f;
    if(_S752)
    {
        _S702 = !(_S750 > 0.0f);
    }
    else
    {
        _S702 = false;
    }
    float _S753 = _slang_select(_S702, 1.0f,_S751);
    float _S754 = (1.0f - _S753) / (F32_max((_S750), (0.0000152587890625f)));
    float _S755 = _S745 * _S754;
    float _S756 = _S743 * _S754;
    float _S757 = _S749 * _S754;
    Weights _S758 = Weights_x24init_0(_S711.v_dot_h_0, _S711.refracted_0, F_1, 1.0f, _S738, _S742, _S755, _S756, _S757, _S753, toon_component_0 * _S754, sheen_2, toon_2, _S726, _S727 * _S754, 0.0f);
    bool _S759 = any_0(ggx_n_0 != h_1);
    Weights leaving_0;
    if(_S759)
    {
        float _S760 = dot_0(ggx_n_0, v_5);
        float _S761 = (F32_abs((_S760)));
        float _S762 = _slang_select(_S689, _S658,1.0f);
        float _S763 = _slang_select(_S689, 1.0f,_S658);
        float _S764 = fresnel(_S761, _S762, _S763);
        bool _S765 = (_S693 * (1.0f - _S760 * _S760)) >= _S694;
        float3  _S766 = _S696 + _S697 * make_float3 (_S764 - _S657) / make_float3 (_S698);
        float3  _S767 = _slang_select(_S765, _S659,_S766);
        if(_S701)
        {
            _S702 = !_S765;
        }
        else
        {
            _S702 = false;
        }
        if(_S702)
        {
            float _S768 = eta_i_4 / eta_o_3;
            float3  _S769 = refract_0(in_dir_4, ggx_n_0, _S768);
            float3  _S770 = ((((_S769)) * make_float3(rnorm3df(((_S769)).x, ((_S769)).y, ((_S769)).z))));
            refracted_3 = _S770;
        }
        else
        {
            refracted_3 = _S660;
        }
        if(_S708)
        {
            float _S771 = material_15.roughness;
            float _S772 = maskingG1(reflect_0(in_dir_4, ggx_n_0), n_i_4, 1.0f, _S771 * _S771, frame_3);
            G1_l_2 = _S772;
        }
        else
        {
            G1_l_2 = 0.0f;
        }
        HalfTerms_0 _S773 = HalfTerms_x24init_0(_S760, refracted_3, _S767, G1_l_2);
        float _S774 = rgb_to_greyscale(_S726);
        if(_S672)
        {
            float _S775 = (F32_min(((F32_abs((_S773.v_dot_h_0)))), (1.0f)));
            float _S776 = 1.0f - _S775;
            float _S777 = _S776 * _S776;
            float3  _S778 = make_float3 (1.0f) - material_15.albedo;
            float3  _S779 = material_15.albedo + _S778 * make_float3 (0.46266436576843262f);
            float3  _S780 = clamp_1(material_15.albedo + _S778 * make_float3 (_S777) * make_float3 (_S777) * make_float3 (_S776) - (make_float3 (1.0f) - material_15.specular_tint) * _S779 * make_float3 (_S775) * make_float3 (_S777) * make_float3 (_S777) * make_float3 (_S777) * make_float3 (17.65138435363769531f), _S660, _S659);
            F_metal_0 = _S780;
        }
        else
        {
            F_metal_0 = _S660;
        }
        float3  _S781 = mix_0(_S773.F_dielectric_0, F_metal_0 * rebounce_0, material_15.metallic);
        float3  F_2 = _S781 * scale_1 * _S735.up_0;
        float _S782 = rgb_to_greyscale(F_2);
        float3  _S783 = make_float3 (_S707) * (make_float3 (1.0f) - _S773.F_dielectric_0 * make_float3 (_S773.G1_l_0)) * scale_1 * _S735.up_0;
        float3  _S784 = make_float3 (_S739) * (make_float3 (1.0f) - _S773.F_dielectric_0) * scale_1 * _S741.through_1;
        float _S785 = (F32_max((_S782), (0.0f)));
        float _S786 = rgb_to_greyscale(_S783);
        float _S787 = (F32_max((_S786), (0.0f)));
        float _S788 = rgb_to_greyscale(_S784);
        float _S789 = sign_0(length_0(_S773.refracted_0));
        float _S790 = (F32_max((_S788 * _S789), (0.0f)));
        float _S791 = _S785 + _S787 + _S790 + toon_component_0 + _S774;
        if(_S752)
        {
            _S702 = !(_S791 > 0.0f);
        }
        else
        {
            _S702 = false;
        }
        float _S792 = _slang_select(_S702, 1.0f,_S751);
        float _S793 = (1.0f - _S792) / (F32_max((_S791), (0.0000152587890625f)));
        float _S794 = _S787 * _S793;
        float _S795 = _S785 * _S793;
        float _S796 = _S790 * _S793;
        Weights _S797 = Weights_x24init_0(_S773.v_dot_h_0, _S773.refracted_0, F_2, 1.0f, _S783, _S784, _S794, _S795, _S796, _S792, toon_component_0 * _S793, sheen_2, toon_2, _S726, _S774 * _S793, 0.0f);
        leaving_0 = _S797;
    }
    else
    {
        leaving_0 = _S758;
    }
    bool _S798 = any_0(coat_n_0 != coat_h_2);
    if(_S798)
    {
        _S702 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
    }
    else
    {
        _S702 = false;
    }
    Weights coated_0;
    if(_S702)
    {
        bool _S799 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
        if(_S799)
        {
            float _S800 = coatFresnel(in_dir_4, v_5, coat_n_0, coat_frame_3, eta_i_4, _S689);
            float _S801 = material_15.coat * _S800;
            float3  _S802 = material_15.coat_tint;
            float3  _S803 = _S802 * _S802;
            float3  _S804 = _slang_select(_S689, _S803,_S659);
            float3  _S805 = make_float3 (_S801) * _S804;
            float _S806 = 1.0f - _S800;
            bool _S807 = !_S689;
            float3  _S808 = _slang_select(_S807, coat_series_0,_S659);
            float3  _S809 = mix_0(_S659, make_float3 (_S806) * _S808, material_15.coat);
            float3  _S810 = mix_0(_S659, make_float3 (_S806) * material_15.coat_tint, material_15.coat);
            CoatLayer_0 _S811 = CoatLayer_x24init_0(_S805, _S809, _S810);
            layer_1 = _S811;
        }
        else
        {
            layer_1 = _S712;
        }
        float3  _S812 = scale_1 * layer_1.coat_1;
        float _S813 = rgb_to_greyscale(_S812);
        if(_S672)
        {
            float _S814 = (F32_min(((F32_abs((_S711.v_dot_h_0)))), (1.0f)));
            float _S815 = 1.0f - _S814;
            float _S816 = _S815 * _S815;
            float3  _S817 = make_float3 (1.0f) - material_15.albedo;
            float3  _S818 = material_15.albedo + _S817 * make_float3 (0.46266436576843262f);
            float3  _S819 = clamp_1(material_15.albedo + _S817 * make_float3 (_S816) * make_float3 (_S816) * make_float3 (_S815) - (make_float3 (1.0f) - material_15.specular_tint) * _S818 * make_float3 (_S814) * make_float3 (_S816) * make_float3 (_S816) * make_float3 (_S816) * make_float3 (17.65138435363769531f), _S660, _S659);
            F_metal_0 = _S819;
        }
        else
        {
            F_metal_0 = _S660;
        }
        float3  _S820 = mix_0(_S711.F_dielectric_0, F_metal_0 * rebounce_0, material_15.metallic);
        CoatLayer_0 _S821 = layer_1;
        float3  F_3 = _S820 * scale_1 * layer_1.up_0;
        float _S822 = rgb_to_greyscale(F_3);
        float3  _S823 = _S737 * _S821.up_0;
        float3  _S824 = _S740 * layer_1.through_1;
        float _S825 = (F32_max((_S822), (0.0f)));
        float _S826 = rgb_to_greyscale(_S823);
        float _S827 = (F32_max((_S826), (0.0f)));
        float _S828 = rgb_to_greyscale(_S824);
        float _S829 = sign_0(_S747);
        float _S830 = (F32_max((_S828 * _S829), (0.0f)));
        float _S831 = _S825 + _S827 + _S830 + toon_component_0 + _S813;
        if(_S752)
        {
            _S702 = !(_S831 > 0.0f);
        }
        else
        {
            _S702 = false;
        }
        float _S832 = _slang_select(_S702, 1.0f,_S751);
        float _S833 = (1.0f - _S832) / (F32_max((_S831), (0.0000152587890625f)));
        float _S834 = _S827 * _S833;
        float _S835 = _S825 * _S833;
        float _S836 = _S830 * _S833;
        Weights _S837 = Weights_x24init_0(_S711.v_dot_h_0, _S711.refracted_0, F_3, 1.0f, _S823, _S824, _S834, _S835, _S836, _S832, toon_component_0 * _S833, sheen_2, toon_2, _S812, _S813 * _S833, 0.0f);
        coated_0 = _S837;
    }
    else
    {
        coated_0 = _S758;
    }
    float _S838 = translucentShare(material_15);
    return Weights_x24init_0(leaving_0.v_dot_h, leaving_0.refracted, leaving_0.F, leaving_0.reflect_weight, _S758.diffuse_weight, leaving_0.refract_weight, _S758.p_diffuse, leaving_0.p_reflect, leaving_0.p_refract, _S758.p_sheen_velvet, _S758.p_toon, sheen_2, toon_2, coated_0.coat, coated_0.p_coat, _S838);
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_16, Weights w_2)
{
    float _S839 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S840 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S841 = 1.0f - w_2.translucent_share;
    bool _S842 = n_i_dot_l_0 < 0.0f;
    float _S843 = _slang_select(_S842, w_2.translucent_share,_S841);
    float _S844 = _S840 * _S843;
    bool _S845 = (w_2.translucent_share) > 0.0f;
    float _S846 = _slang_select(_S845, _S844,_S839);
    bool _S847 = n_i_dot_v_0 > 0.0f;
    float _S848 = _slang_select(_S847, _S846,0.0f);
    return _S848;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_1, float3  n_i_5, BSDFMaterial material_17, Weights w_3)
{
    bool _S849 = (dot_0(n_i_5, l_1)) < 0.0f;
    float3  _S850 = _slang_select(_S849, material_17.translucent,material_17.albedo);
    float _S851 = 1.0f - w_3.translucent_share;
    float _S852 = _slang_select(_S849, w_3.translucent_share,_S851);
    float3  _S853 = _S850 / make_float3 (_S852);
    bool _S854 = (w_3.translucent_share) > 0.0f;
    float3  _S855 = _slang_select(_S854, _S853,material_17.albedo);
    return w_3.diffuse_weight * _S855 / make_float3 (w_3.p_diffuse);
}

__device__ float anisotropicD(float3  h_2, float2  alphas_3)
{
    float _S856 = alphas_3.x;
    float _S857 = h_2.x / _S856;
    float _S858 = alphas_3.y;
    float _S859 = h_2.y / _S858;
    float _S860 = h_2.z;
    float _S861 = _S857 * _S857 + _S859 * _S859 + _S860 * _S860;
    return 1.0f / (F32_max((3.14159274101257324f * _S856 * _S858 * _S861 * _S861), (1.17549435082228751e-38f)));
}

__device__ float trowbridgeReitz(float alpha_5, float n_dot_h_0)
{
    float _S862 = alpha_5 * alpha_5;
    float _S863 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S862 * n_dot_h_0 * n_dot_h_0;
    return _S862 / (F32_max((3.14159274101257324f * _S863 * _S863), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_6, float3  h_3, float3  n_i_6, float n_i_dot_v_1, float alpha_6, AnisotropicFrame frame_4, float v_dot_h_3)
{
    float _S864 = dot_0(n_i_6, h_3);
    bool _S865 = (frame_4.alphas.x) > 0.0f;
    bool _S866;
    if(_S865)
    {
        float3  _S867 = anisotropicLocal(v_6, frame_4.tangent, n_i_6);
        float _S868 = anisotropicG1(_S867, frame_4.alphas);
        float3  _S869 = anisotropicLocal(h_3, frame_4.tangent, n_i_6);
        float _S870 = anisotropicD(_S869, frame_4.alphas);
        float _S871 = _S868 * _S870;
        float _S872 = _S871 * v_dot_h_3 / n_i_dot_v_1;
        bool _S873 = v_dot_h_3 > 0.0f;
        if(_S873)
        {
            _S866 = _S864 > 0.0f;
        }
        else
        {
            _S866 = false;
        }
        if(_S866)
        {
            _S866 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S866 = false;
        }
        float _S874 = _slang_select(_S866, _S872,0.0f);
        return _S874;
    }
    float _S875 = smithG1(alpha_6, n_i_dot_v_1);
    float _S876 = _S875 * v_dot_h_3;
    float _S877 = trowbridgeReitz(alpha_6, _S864);
    float _S878 = _S876 * _S877 / n_i_dot_v_1;
    bool _S879 = alpha_6 > 0.0f;
    if(_S879)
    {
        _S866 = v_dot_h_3 > 0.0f;
    }
    else
    {
        _S866 = false;
    }
    if(_S866)
    {
        _S866 = _S864 > 0.0f;
    }
    else
    {
        _S866 = false;
    }
    if(_S866)
    {
        _S866 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S866 = false;
    }
    float _S880 = _slang_select(_S866, _S878,0.0f);
    return _S880;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_0, Weights w_4, float eta_i_5, float eta_o_4)
{
    float _S881 = eta_i_5 * w_4.v_dot_h + eta_o_4 * l_dot_h_0;
    float _S882 = w_4.p_refract * pdf_h_0 * eta_o_4 * eta_o_4 * (F32_abs((l_dot_h_0))) / (_S881 * _S881);
    bool _S883 = eta_i_5 != eta_o_4;
    bool _S884;
    if(_S883)
    {
        _S884 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S884 = false;
    }
    float _S885 = _slang_select(_S884, _S882,0.0f);
    return _S885;
}

static __device__ float3  sqrt_0(float3  x_18)
{
    float3  result_10;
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
        *_slang_vector_get_element_ptr(&result_10, i_12) = (F32_sqrt((_slang_vector_get_element(x_18, i_12))));
        i_12 = i_12 + int(1);
    }
    return result_10;
}

__device__ __forceinline__ float3  refractBSDF(float G1_l_3, BSDFMaterial material_18, Weights w_5)
{
    bool _S886 = (material_18.ior) == 1.0f;
    float _S887 = _slang_select(_S886, 1.0f,G1_l_3);
    return w_5.refract_weight * make_float3 (_S887) * sqrt_0(material_18.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_1, Weights w_6)
{
    float _S888 = w_6.p_reflect * pdf_h_1 / (4.0f * w_6.v_dot_h);
    bool _S889 = pdf_h_1 > 0.0f;
    float _S890 = _slang_select(_S889, _S888,0.0f);
    return _S890;
}

__device__ __forceinline__ float3  reflectBSDF(float G1_l_4, Weights w_7)
{
    float3  _S891 = make_float3 (0.0f);
    float3  _S892 = make_float3 (w_7.reflect_weight * G1_l_4) * w_7.F / make_float3 (w_7.p_reflect);
    bool _S893 = (w_7.p_reflect) > 0.0f;
    float3  _S894 = _slang_select(_S893, _S892,_S891);
    return _S894;
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_8)
{
    float _S895 = w_8.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S896 = n_i_dot_l_1 > 0.0f;
    bool _S897;
    if(_S896)
    {
        _S897 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S897 = false;
    }
    float _S898 = _slang_select(_S897, _S895,0.0f);
    return _S898;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_7, float3  h_4, float3  n_i_7, BSDFMaterial material_19, Weights w_9)
{
    float _S899 = dot_0(n_i_7, h_4);
    float _S900 = (F32_max((dot_0(n_i_7, l_2)), (0.0f)));
    float _S901 = (F32_max((dot_0(n_i_7, v_7)), (0.0f)));
    bool _S902 = (material_19.velvet) > 0.0f;
    float f_4;
    if(_S902)
    {
        float _S903 = (F32_max((material_19.sheen_roughness), (0.00999999977648258f)));
        float _S904 = _S903 * _S903;
        float _S905 = (F32_max((1.0f - _S899 * _S899), (0.0000152587890625f)));
        float _S906 = (F32_exp((- _S899 * _S899 / (_S905 * _S904)))) / (3.14159274101257324f * _S904 * _S905 * _S905) * (F32_min((1.0f), (2.0f * _S899 * (F32_min((_S900), (_S901))) / (F32_max(((F32_abs((dot_0(h_4, v_7))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S900 * _S901), (0.0000152587890625f)));
        f_4 = _S906;
    }
    else
    {
        float _S907 = 1.0f / (F32_max((material_19.sheen_roughness), (0.05000000074505806f)));
        float _S908 = (2.0f + _S907) * (F32_pow(((F32_max((1.0f - _S899 * _S899), (0.0f)))), (0.5f * _S907))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S900 + _S901 - _S900 * _S901)), (0.0000152587890625f)));
        f_4 = _S908;
    }
    return w_9.sheen * make_float3 (f_4 * _S900 * 2.0f * 3.14159274101257324f / w_9.p_sheen_velvet);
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

__device__ __forceinline__ float toonP(float t_1, float a_5, float s_0)
{
    float _S909 = (F32_max((1.0f - (t_1 - a_5) / (F32_max((s_0), (0.0000152587890625f)))), (0.0f)));
    bool _S910 = t_1 < a_5;
    float _S911 = _slang_select(_S910, 1.0f,_S909);
    return _S911;
}

__device__ __forceinline__ float toonIntegral(float t_2, float a_6, float s_1, bool glossy_0)
{
    float _S912 = (F32_min((t_2), (a_6)));
    float _S913 = (F32_sin((_S912)));
    float _S914 = _S913 * _S913 / 2.0f;
    float _S915 = 1.0f - (F32_cos((_S912)));
    float _S916 = _slang_select(glossy_0, _S915,_S914);
    bool _S917 = t_2 > a_6;
    bool _S918;
    if(_S917)
    {
        _S918 = s_1 > 0.0f;
    }
    else
    {
        _S918 = false;
    }
    float integral_0;
    if(_S918)
    {
        if(glossy_0)
        {
            float _S919 = (F32_cos((a_6)));
            float _S920 = (F32_cos((t_2)));
            float integral_1 = _S916 + ((1.0f + a_6 / s_1) * (_S919 - _S920) - ((F32_sin((t_2))) - t_2 * _S920 - ((F32_sin((a_6))) - a_6 * _S919)) / s_1);
            integral_0 = integral_1;
        }
        else
        {
            float _S921 = 2.0f * a_6;
            float _S922 = (F32_cos((_S921)));
            float _S923 = 2.0f * t_2;
            float _S924 = (F32_cos((_S923)));
            float integral_2 = _S916 + ((1.0f + a_6 / s_1) * (_S922 - _S924) / 4.0f - ((F32_sin((_S923))) / 8.0f - t_2 * _S924 / 4.0f - ((F32_sin((_S921))) / 8.0f - a_6 * _S922 / 4.0f)) / s_1);
            integral_0 = integral_2;
        }
    }
    else
    {
        integral_0 = _S916;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_7, float s_2, float b_5, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S925;
    (&_S925)->glossy = glossy_1;
    (&_S925)->a = a_7;
    (&_S925)->s = s_2;
    (&_S925)->b = b_5;
    (&_S925)->norm = norm_0;
    (&_S925)->view = view_0;
    (&_S925)->axis = axis_0;
    return _S925;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_8, float3  n_i_8, BSDFMaterial material_20)
{
    float _S926 = material_20.toon.x;
    bool _S927 = _S926 < 0.0f;
    float _S928 = clamp_0(material_20.toon.y / _S926, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S929 = clamp_0(material_20.toon.z / _S926, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S930 = (F32_min((_S928 + _S929), (1.57079637050628662f)));
    float _S931 = dot_0(n_i_8, v_8);
    float _S932 = toonP((F32_acos(((F32_min((_S931), (1.0f)))))), _S928, _S929);
    float3  axis_1;
    if(_S927)
    {
        float3  _S933 = make_float3 (2.0f * _S931) * n_i_8 - v_8;
        float3  _S934 = ((((_S933)) * make_float3(rnorm3df(((_S933)).x, ((_S933)).y, ((_S933)).z))));
        axis_1 = _S934;
    }
    else
    {
        axis_1 = n_i_8;
    }
    float _S935 = toonIntegral(_S930, _S928, _S929, _S927);
    return ToonProfile_x24init_0(_S927, _S928, _S929, _S930, 6.28318548202514648f * _S935, _S932, axis_1);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_9, ToonProfile profile_1, Weights w_10)
{
    float _S936 = dot_0(n_i_9, l_3);
    float _S937 = dot_0(l_3, profile_1.axis);
    float _S938 = _slang_select(profile_1.glossy, _S937,_S936);
    float _S939 = (F32_acos((clamp_0(_S938, -1.0f, 1.0f))));
    float _S940 = toonP(_S939, profile_1.a, profile_1.s);
    float _S941 = w_10.p_toon * _S940;
    float _S942 = _slang_select(profile_1.glossy, 1.0f,_S936);
    float _S943 = _S941 * _S942 / profile_1.norm;
    bool _S944;
    if(profile_1.glossy)
    {
        _S944 = true;
    }
    else
    {
        _S944 = _S936 > 0.0f;
    }
    float _S945 = _slang_select(_S944, _S943,0.0f);
    return _S945;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_10, ToonProfile profile_2, Weights w_11)
{
    float _S946 = (F32_max((dot_0(n_i_10, l_4)), (0.0f)));
    float _S947 = _slang_select(profile_2.glossy, _S946,profile_2.view);
    return w_11.toon * make_float3 (_S947) / make_float3 (w_11.p_toon);
}

__device__ __forceinline__ float coatPDF(float3  v_9, float3  coat_h_3, CoatFrame coat_frame_4, Weights w_12)
{
    bool _S948 = !((coat_frame_4.alpha) > 0.0f);
    if(_S948)
    {
        return 0.0f;
    }
    float _S949 = dot_0(coat_frame_4.normal, v_9);
    float _S950 = smithG1(coat_frame_4.alpha, _S949);
    float _S951 = trowbridgeReitz(coat_frame_4.alpha, dot_0(coat_frame_4.normal, coat_h_3));
    return w_12.p_coat * (_S950 * _S951 / (4.0f * _S949));
}

__device__ __forceinline__ float3  coatBSDF(Weights w_13)
{
    return w_13.coat / make_float3 (w_13.p_coat);
}

__device__ __forceinline__ void BSDF(float3  in_dir_5, float3  out_dir_1, float3  n_10, BSDFMaterial material_21, float eta_i_6, float eta_o_5, bool refracted_4, Facets facets_0, FixedArray<float3 , 6>  * throughputs_0, FixedArray<float, 6>  * pdfs_0)
{
    float3  _S952 = negate_0(in_dir_5);
    float _S953 = dot_0(n_10, _S952);
    float _S954 = sign_0(_S953);
    float3  _S955 = n_10 * make_float3 (_S954);
    float _S956 = dot_0(_S955, out_dir_1);
    float _S957 = material_21.roughness;
    float _S958 = _S957 * _S957;
    AnisotropicFrame _S959 = anisotropicFrame(material_21, _S955);
    SheenProfile _S960 = sheenProfile(_S952, _S955, material_21);
    CoatFrame _S961 = coatFrame(material_21, _S955);
    float3  _S962 = coatSeries(_S961, material_21);
    float _S963 = rgb_to_greyscale(material_21.translucent);
    bool _S964 = _S963 > 0.0f;
    bool _S965 = (dot_0(n_10, out_dir_1) * _S953) < 0.0f;
    bool _S966 = (F32_abs((material_21.toon.x))) > 0.0f;
    float3  _S967 = facets_0.coat_h;
    bool _S968 = (dot_0(_S967, _S967)) > 0.0f;
    bool _S969;
    if(_S964)
    {
        _S969 = _S965;
    }
    else
    {
        _S969 = false;
    }
    bool _S970 = _S969 == refracted_4;
    bool _S971 = !refracted_4;
    if(_S971)
    {
        _S969 = _S966;
    }
    else
    {
        _S969 = false;
    }
    bool _S972;
    if(_S971)
    {
        _S972 = _S968;
    }
    else
    {
        _S972 = false;
    }
    float3  _S973 = make_float3 (0.0f);
    float3  ggx_n_1;
    if(refracted_4)
    {
        float3  _S974 = negate_0(make_float3 (eta_i_6) * _S952 + make_float3 (eta_o_5) * out_dir_1);
        float3  _S975 = ((((_S974)) * make_float3(rnorm3df(((_S974)).x, ((_S974)).y, ((_S974)).z))));
        float _S976 = sign_0(dot_0(_S975, _S955));
        float3  _S977 = _S975 * make_float3 (_S976);
        ggx_n_1 = _S977;
    }
    else
    {
        float3  _S978 = reflectedHalf(in_dir_5, out_dir_1);
        ggx_n_1 = _S978;
    }
    float3  _S979 = _slang_select(_S972, ggx_n_1,_S973);
    Weights _S980 = lobeWeights(in_dir_5, _S952, _S955, facets_0.h, facets_0.coat_h, ggx_n_1, _S979, _S959, _S960, _S961, _S962, material_21, eta_i_6, eta_o_5);
    FixedArray<float3 , 6>  _S981 = { { _S973, _S973, _S973, _S973, _S973, _S973 } };
    (*throughputs_0)[int(0)] = _S973;
    (*throughputs_0)[int(1)] = _S973;
    (*throughputs_0)[int(2)] = _S973;
    (*throughputs_0)[int(3)] = _S973;
    (*throughputs_0)[int(4)] = _S973;
    (*throughputs_0)[int(5)] = _S973;
    FixedArray<float, 6>  _S982 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
    (*pdfs_0)[int(0)] = 0.0f;
    (*pdfs_0)[int(1)] = 0.0f;
    (*pdfs_0)[int(2)] = 0.0f;
    (*pdfs_0)[int(3)] = 0.0f;
    (*pdfs_0)[int(4)] = 0.0f;
    (*pdfs_0)[int(5)] = 0.0f;
    bool _S983;
    if(_S970)
    {
        _S983 = (_S980.p_diffuse) > 0.0f;
    }
    else
    {
        _S983 = false;
    }
    if(_S983)
    {
        float _S984 = diffusePDF(_S956, (F32_abs((_S953))), material_21, _S980);
        (*pdfs_0)[int(0)] = _S984;
        float3  _S985 = diffuseBSDF(out_dir_1, _S955, material_21, _S980);
        (*throughputs_0)[int(0)] = _S985;
    }
    float _S986 = _slang_select(refracted_4, _S980.p_refract,_S980.p_reflect);
    bool _S987 = _S986 > 0.0f;
    if(_S987)
    {
        float _S988 = vndfPDF(_S952, ggx_n_1, _S955, (F32_abs((_S953))), _S958, _S959, _S980.v_dot_h);
        if(refracted_4)
        {
            float _S989 = refractPDF(dot_0(out_dir_1, ggx_n_1), _S988, _S980, eta_i_6, eta_o_5);
            (*pdfs_0)[int(1)] = _S989;
            float _S990 = maskingG1(out_dir_1, _S955, -1.0f, _S958, _S959);
            float3  _S991 = refractBSDF(_S990, material_21, _S980);
            (*throughputs_0)[int(1)] = _S991;
        }
        else
        {
            float _S992 = reflectPDF(_S988, _S980);
            (*pdfs_0)[int(2)] = _S992;
            float _S993 = maskingG1(out_dir_1, _S955, 1.0f, _S958, _S959);
            float3  _S994 = reflectBSDF(_S993, _S980);
            (*throughputs_0)[int(2)] = _S994;
        }
    }
    if(_S971)
    {
        _S983 = (_S980.p_sheen_velvet) > 0.0f;
    }
    else
    {
        _S983 = false;
    }
    if(_S983)
    {
        float _S995 = sheenVelvetPDF(_S956, (F32_abs((_S953))), _S980);
        (*pdfs_0)[int(3)] = _S995;
        float3  _S996 = sheenVelvetBSDF(out_dir_1, _S952, ggx_n_1, _S955, material_21, _S980);
        (*throughputs_0)[int(3)] = _S996;
    }
    if(_S969)
    {
        _S969 = (_S980.p_toon) > 0.0f;
    }
    else
    {
        _S969 = false;
    }
    if(_S969)
    {
        ToonProfile _S997 = toonProfile(_S952, _S955, material_21);
        float _S998 = toonPDF(out_dir_1, _S955, _S997, _S980);
        (*pdfs_0)[int(4)] = _S998;
        float3  _S999 = toonBSDF(out_dir_1, _S955, _S997, _S980);
        (*throughputs_0)[int(4)] = _S999;
    }
    if(_S972)
    {
        _S969 = (_S980.p_coat) > 0.0f;
    }
    else
    {
        _S969 = false;
    }
    if(_S969)
    {
        float _S1000 = coatPDF(_S952, _S979, _S961, _S980);
        (*pdfs_0)[int(5)] = _S1000;
        float3  _S1001 = coatBSDF(_S980);
        (*throughputs_0)[int(5)] = _S1001;
    }
    return;
}

__device__ __noinline__ float3  closuresBSDF(float3  in_dir_6, float3  out_dir_2, float3  n_11, uint offset_3, uint count_3, float wavelength_10, float eta_i_7, float eta_o_6, bool refracted_5, uint random_state_8, float * density_4)
{
    float3  _S1002;
    uint i_13;
    FixedArray<float3 , 6>  terms_0;
    FixedArray<float, 6>  pdfs_1;
    for(;;)
    {
        float3  _S1003 = make_float3 (0.0f);
        _S1002 = _S1003;
        FixedArray<float3 , 6>  _S1004 = { { _S1003, _S1003, _S1003, _S1003, _S1003, _S1003 } };
        terms_0[int(0)] = _S1003;
        terms_0[int(1)] = _S1003;
        terms_0[int(2)] = _S1003;
        terms_0[int(3)] = _S1003;
        terms_0[int(4)] = _S1003;
        terms_0[int(5)] = _S1003;
        FixedArray<float, 6>  _S1005 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
        pdfs_1[int(0)] = 0.0f;
        pdfs_1[int(1)] = 0.0f;
        pdfs_1[int(2)] = 0.0f;
        pdfs_1[int(3)] = 0.0f;
        pdfs_1[int(4)] = 0.0f;
        pdfs_1[int(5)] = 0.0f;
        *density_4 = 0.0f;
        uint k_3 = 0U;
        float total_0 = 0.0f;
        for(;;)
        {
            if(k_3 < count_3)
            {
            }
            else
            {
                break;
            }
            float _S1006 = (fkClosureWeight((offset_3), (k_3)));
            float total_1 = total_0 + _S1006;
            uint k_4 = k_3 + 1U;
            k_3 = k_4;
            total_0 = total_1;
        }
        bool _S1007 = !(total_0 > 0.0f);
        if(_S1007)
        {
            break;
        }
        k_3 = 0U;
        for(;;)
        {
            if(k_3 < count_3)
            {
            }
            else
            {
                break;
            }
            BSDFMaterial _S1008 = (fkClosureMaterial((offset_3), (k_3)));
            BSDFMaterial _S1009 = pathMaterial(_S1008, wavelength_10);
            Facets _S1010 = drawFacets(in_dir_6, n_11, _S1009, random_state_8);
            FixedArray<float3 , 6>  throughputs_1;
            FixedArray<float, 6>  lp_0;
            BSDF(in_dir_6, out_dir_2, n_11, _S1009, eta_i_7, eta_o_6, refracted_5, _S1010, &throughputs_1, &lp_0);
            float _S1011 = (fkClosureWeight((offset_3), (k_3)));
            i_13 = 0U;
            for(;;)
            {
                if(i_13 < 6U)
                {
                }
                else
                {
                    break;
                }
                bool _S1012 = (lp_0[i_13]) > 0.0f;
                if(_S1012)
                {
                    float3  _S1013 = terms_0[i_13] + make_float3 (_S1011) * throughputs_1[i_13] * make_float3 (lp_0[i_13]);
                    terms_0[i_13] = _S1013;
                    float _S1014 = _S1011 / total_0 * lp_0[i_13];
                    float _S1015 = pdfs_1[i_13] + _S1014;
                    pdfs_1[i_13] = _S1015;
                    float _S1016 = *density_4 + _S1014;
                    *density_4 = _S1016;
                }
                else
                {
                }
                uint i_14 = i_13 + 1U;
                i_13 = i_14;
            }
            uint k_5 = k_3 + 1U;
            k_3 = k_5;
        }
        break;
    }
    i_13 = 0U;
    float3  f_5 = _S1002;
    for(;;)
    {
        if(i_13 < 6U)
        {
        }
        else
        {
            break;
        }
        float3  f_6 = f_5 + terms_0[i_13];
        uint i_15 = i_13 + 1U;
        i_13 = i_15;
        f_5 = f_6;
    }
    return f_5;
}

static __device__ float3  closuresLight_0(float3  in_dir_7, TreeSample * light_2, FKSurface * surface_6, float wavelength_11, float2  eta_1, bool competing_1)
{
    float3  _S1017 = light_2->dir;
    bool _S1018 = (dot_0(surface_6->geometry_n, - in_dir_7) * dot_0(surface_6->geometry_n, light_2->dir)) <= 0.0f;
    float density_5;
    float3  _S1019 = closuresBSDF(in_dir_7, _S1017, surface_6->smooth_n, surface_6->closure_offset, surface_6->closure_count, wavelength_11, eta_1.x, eta_1.y, _S1018, surface_6->random_state, &density_5);
    bool _S1020;
    if(competing_1)
    {
        _S1020 = (light_2->density) != 0.0f;
    }
    else
    {
        _S1020 = false;
    }
    float3  _S1021 = _S1019 * light_2->radiance;
    float _S1022 = light_2->density * light_2->density;
    float _S1023 = _S1022 / (_S1022 + density_5 * density_5);
    float _S1024 = _slang_select(_S1020, _S1023,1.0f);
    return _S1021 * make_float3 (_S1024);
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_8, TreeSample * light_3, float3  smooth_n_5, float3  geometry_n_2, BSDFMaterial * material_22, float eta_i_8, float eta_o_7, bool competing_2, Facets * facets_1)
{
    float3  _S1025 = light_3->dir;
    bool _S1026 = (dot_0(geometry_n_2, - in_dir_8) * dot_0(geometry_n_2, light_3->dir)) <= 0.0f;
    FixedArray<float3 , 6>  throughputs_2;
    FixedArray<float, 6>  pdfs_2;
    BSDF(in_dir_8, _S1025, smooth_n_5, *material_22, eta_i_8, eta_o_7, _S1026, *facets_1, &throughputs_2, &pdfs_2);
    bool _S1027;
    if(competing_2)
    {
        _S1027 = (light_3->density) != 0.0f;
    }
    else
    {
        _S1027 = false;
    }
    float3  _S1028 = make_float3 (0.0f);
    uint i_16 = 0U;
    float3  f_7 = _S1028;
    for(;;)
    {
        if(i_16 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1029 = (pdfs_2[i_16]) > 0.0f;
        if(_S1029)
        {
            float3  f_8;
            if(_S1027)
            {
                float _S1030 = light_3->density;
                float _S1031 = pdfs_2[i_16] / light_3->density;
                float3  f_9 = f_7 + throughputs_2[i_16] * make_float3 (pdfs_2[i_16]) / make_float3 (_S1030 * (1.0f + _S1031 * _S1031));
                f_8 = f_9;
            }
            else
            {
                float3  f_10 = f_7 + throughputs_2[i_16] * make_float3 (pdfs_2[i_16]);
                f_8 = f_10;
            }
            f_7 = f_8;
        }
        uint i_17 = i_16 + 1U;
        i_16 = i_17;
    }
    float3  _S1032 = f_7 * light_3->radiance;
    float3  _S1033 = _S1032 * make_float3 (light_3->density);
    float3  _S1034 = _slang_select(_S1027, _S1033,_S1032);
    return _S1034;
}

static __device__ bool wrongSide_0(bool is_inside_1, bool refracted_6, float3  dir_11, float3  geometry_n_3)
{
    return (is_inside_1 == refracted_6) != ((dot_0(dir_11, geometry_n_3)) > 0.0f);
}

static __device__ __noinline__ float3  skyColor_0(float3  dir_12, FixedArray<float3 , 6>  * terms_1, FixedArray<float, 6>  * pdfs_3, uint depth_3)
{
    float3  _S1035 = make_float3 (0.0f);
    bool shaded_0 = false;
    float3  world_0 = _S1035;
    uint i_18 = 0U;
    float3  color_2 = _S1035;
    for(;;)
    {
        if(i_18 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1036 = ((*pdfs_3)[i_18]) > 0.0f;
        if(_S1036)
        {
            bool _S1037 = (fcptWorldReadsPath());
            bool _S1038;
            if(_S1037)
            {
                _S1038 = true;
            }
            else
            {
                _S1038 = !shaded_0;
            }
            bool shaded_1;
            float3  world_1;
            if(_S1038)
            {
                bool _S1039 = i_18 == 5U;
                uint _S1040 = _slang_select(_S1039, 5U,i_18);
                bool _S1041 = i_18 == 4U;
                uint _S1042 = _slang_select(_S1041, 6U,_S1040);
                bool _S1043 = i_18 == 3U;
                uint _S1044 = _slang_select(_S1043, 4U,_S1042);
                float3  _S1045 = (fcptEnvMapSample((dir_12), (depth_3), (_S1044)));
                world_1 = _S1045;
                shaded_1 = true;
            }
            else
            {
                world_1 = world_0;
                shaded_1 = shaded_0;
            }
            float3  color_3 = color_2 + (*terms_1)[i_18] * world_1;
            shaded_0 = shaded_1;
            world_0 = world_1;
            color_2 = color_3;
        }
        uint i_19 = i_18 + 1U;
        i_18 = i_19;
    }
    return color_2;
}

static __device__ __noinline__ float3  closuresSky_0(float3  in_dir_9, float3  dir_13, float3  smooth_n_6, float3  geometry_n_4, uint offset_4, uint count_4, float wavelength_12, float eta_i_9, float eta_o_8, bool is_inside_2, uint random_state_9, float pdf_4, uint depth_4)
{
    float3  _S1046;
    uint i_20;
    float density_6;
    FixedArray<float3 , 6>  terms_2;
    FixedArray<float, 6>  pdfs_4;
    bool _S1047 = wrongSide_0(is_inside_2, false, dir_13, geometry_n_4);
    for(;;)
    {
        float3  _S1048 = make_float3 (0.0f);
        _S1046 = _S1048;
        FixedArray<float3 , 6>  _S1049 = { { _S1048, _S1048, _S1048, _S1048, _S1048, _S1048 } };
        terms_2[int(0)] = _S1048;
        terms_2[int(1)] = _S1048;
        terms_2[int(2)] = _S1048;
        terms_2[int(3)] = _S1048;
        terms_2[int(4)] = _S1048;
        terms_2[int(5)] = _S1048;
        FixedArray<float, 6>  _S1050 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
        pdfs_4[int(0)] = 0.0f;
        pdfs_4[int(1)] = 0.0f;
        pdfs_4[int(2)] = 0.0f;
        pdfs_4[int(3)] = 0.0f;
        pdfs_4[int(4)] = 0.0f;
        pdfs_4[int(5)] = 0.0f;
        uint k_6 = 0U;
        float total_2 = 0.0f;
        for(;;)
        {
            if(k_6 < count_4)
            {
            }
            else
            {
                break;
            }
            float _S1051 = (fkClosureWeight((offset_4), (k_6)));
            float total_3 = total_2 + _S1051;
            uint k_7 = k_6 + 1U;
            k_6 = k_7;
            total_2 = total_3;
        }
        bool _S1052 = !(total_2 > 0.0f);
        if(_S1052)
        {
            density_6 = 0.0f;
            break;
        }
        k_6 = 0U;
        float density_7 = 0.0f;
        for(;;)
        {
            if(k_6 < count_4)
            {
            }
            else
            {
                break;
            }
            BSDFMaterial _S1053 = (fkClosureMaterial((offset_4), (k_6)));
            BSDFMaterial _S1054 = pathMaterial(_S1053, wavelength_12);
            Facets _S1055 = drawFacets(in_dir_9, smooth_n_6, _S1054, random_state_9);
            FixedArray<float3 , 6>  throughputs_3;
            FixedArray<float, 6>  lp_1;
            BSDF(in_dir_9, dir_13, smooth_n_6, _S1054, eta_i_9, eta_o_8, _S1047, _S1055, &throughputs_3, &lp_1);
            float _S1056 = (fkClosureWeight((offset_4), (k_6)));
            i_20 = 0U;
            density_6 = density_7;
            for(;;)
            {
                if(i_20 < 6U)
                {
                }
                else
                {
                    break;
                }
                bool _S1057 = (lp_1[i_20]) > 0.0f;
                if(_S1057)
                {
                    float3  _S1058 = terms_2[i_20] + make_float3 (_S1056) * throughputs_3[i_20] * make_float3 (lp_1[i_20]);
                    terms_2[i_20] = _S1058;
                    float _S1059 = _S1056 / total_2 * lp_1[i_20];
                    float _S1060 = pdfs_4[i_20] + _S1059;
                    pdfs_4[i_20] = _S1060;
                    float density_8 = density_6 + _S1059;
                    density_6 = density_8;
                }
                else
                {
                }
                uint i_21 = i_20 + 1U;
                i_20 = i_21;
            }
            uint k_8 = k_6 + 1U;
            k_6 = k_8;
            density_7 = density_6;
        }
        density_6 = density_7;
        break;
    }
    i_20 = 0U;
    float3  f_11 = _S1046;
    for(;;)
    {
        if(i_20 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1061 = (pdfs_4[i_20]) > 0.0f;
        if(_S1061)
        {
            float3  _S1062 = terms_2[i_20] / make_float3 (density_6 + pdf_4);
            terms_2[i_20] = _S1062;
            float3  f_12 = f_11 + terms_2[i_20];
            f_11 = f_12;
        }
        uint i_22 = i_20 + 1U;
        i_20 = i_22;
    }
    bool _S1063 = (fcptWorldReadsPath());
    bool _S1064;
    if(_S1063)
    {
        _S1064 = !all_0(f_11 == _S1046);
    }
    else
    {
        _S1064 = false;
    }
    if(_S1064)
    {
        FixedArray<float3 , 6>  _S1065 = terms_2;
        FixedArray<float, 6>  _S1066 = pdfs_4;
        float3  _S1067 = skyColor_0(dir_13, &_S1065, &_S1066, depth_4);
        return _S1067;
    }
    return f_11;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_10, float3  dir_14, FKSurface * surface_7, BSDFMaterial * material_23, float2  eta_2, bool is_inside_3, Facets * facets_2, float pdf_5, FixedArray<float3 , 6>  * terms_3, FixedArray<float, 6>  * pdfs_5)
{
    bool _S1068 = wrongSide_0(is_inside_3, false, dir_14, surface_7->geometry_n);
    BSDF(in_dir_10, dir_14, surface_7->smooth_n, *material_23, eta_2.x, eta_2.y, _S1068, *facets_2, terms_3, pdfs_5);
    float3  _S1069 = make_float3 (0.0f);
    uint i_23 = 0U;
    float3  f_13 = _S1069;
    for(;;)
    {
        if(i_23 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1070 = ((*pdfs_5)[i_23]) > 0.0f;
        if(_S1070)
        {
            float3  _S1071 = (*terms_3)[i_23] * make_float3 ((*pdfs_5)[i_23]) / make_float3 ((*pdfs_5)[i_23] + pdf_5);
            (*terms_3)[i_23] = _S1071;
            float3  f_14 = f_13 + (*terms_3)[i_23];
            f_13 = f_14;
        }
        uint i_24 = i_23 + 1U;
        i_23 = i_24;
    }
    return f_13;
}

__device__ float3  skyBSDF(float3  in_dir_11, float3  dir_15, FKSurface surface_8, BSDFMaterial material_24, float2  eta_3, bool is_inside_4, Facets facets_3, float pdf_6)
{
    FKSurface _S1072 = surface_8;
    BSDFMaterial _S1073 = material_24;
    Facets _S1074 = facets_3;
    FixedArray<float3 , 6>  terms_4;
    FixedArray<float, 6>  pdfs_6;
    float3  _S1075 = skyLobes_0(in_dir_11, dir_15, &_S1072, &_S1073, eta_3, is_inside_4, &_S1074, pdf_6, &terms_4, &pdfs_6);
    return _S1075;
}

struct SkySample
{
    float3  dir;
    float3  radiance;
    float3  color;
    uint random_state;
};

static __device__ uint searchCDF_0(uint2  start_3, uint2  step_0, uint count_5, float u_2)
{
    uint _S1076 = count_5 - 1U;
    uint low_1 = 0U;
    uint high_1 = _S1076;
    for(;;)
    {
        if(low_1 < high_1)
        {
        }
        else
        {
            break;
        }
        uint _S1077 = (low_1 + high_1) / 2U;
        float4  _S1078 = (fcptEnvironmentCdf((start_3 + step_0 * make_uint2 (_S1077))));
        bool _S1079 = (_S1078.x) > u_2;
        if(_S1079)
        {
            high_1 = _S1077;
        }
        else
        {
            uint _S1080 = _S1077 + 1U;
            low_1 = _S1080;
        }
    }
    return low_1;
}

static __device__ SkySample SkySample_x24init_0(float3  dir_16, float3  radiance_1, float3  color_4, uint random_state_10)
{
    SkySample _S1081;
    (&_S1081)->dir = dir_16;
    (&_S1081)->radiance = radiance_1;
    (&_S1081)->color = color_4;
    (&_S1081)->random_state = random_state_10;
    return _S1081;
}

static __device__ float3  skyRadiance_0(float3  origin_6, FKSurface * surface_9, bool is_inside_5, float3  dir_17, ShadowContext * context_3, uint random_state_11)
{
    bool _S1082 = wrongSide_0(is_inside_5, false, dir_17, surface_9->geometry_n);
    bool _S1083 = is_inside_5 != _S1082;
    float _S1084 = surface_9->geometry_offset;
    float3  _S1085 = surface_9->smooth_n;
    float3  _S1086 = - surface_9->smooth_n;
    float3  _S1087 = _slang_select(_S1083, _S1086,_S1085);
    FKRay _S1088 = Ray_x24init_0(origin_6 + make_float3 (_S1084) * _S1087, dir_17);
    bool _S1089 = (dot_0(context_3->side, dir_17)) > 0.0f;
    bool _S1090 = (fcptWorldReadsPath());
    float3  world_2;
    if(_S1090)
    {
        float3  _S1091 = make_float3 (1.0f);
        world_2 = _S1091;
    }
    else
    {
        float3  _S1092 = (fcptEnvMapSample((dir_17), (0U), (3U)));
        world_2 = _S1092;
    }
    float3  _S1093 = context_3->extinction_behind;
    float3  _S1094 = context_3->extinction_front;
    float3  _S1095 = _slang_select(_S1089, _S1094,_S1093);
    uint _S1096 = context_3->fillings.x;
    uint _S1097 = context_3->fillings.y;
    uint _S1098 = _slang_select(_S1089, _S1097,_S1096);
    uint _S1099 = context_3->depth;
    uint _S1100 = context_3->lobe;
    bool _S1101 = context_3->surface;
    bool _S1102;
    if(_S1101)
    {
        _S1102 = !context_3->fiber;
    }
    else
    {
        _S1102 = false;
    }
    float _S1103 = context_3->length;
    float _S1104 = context_3->width;
    FKHit _S1105 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    float3  _S1106 = (fcptShadowTransmittanceIn((_S1088), (4.294967296e+09f), (_S1095), (_S1098), (random_state_11), (_S1099), (_S1100), (_S1102), (_S1103), (_S1104), (_S1105), (_S1105)));
    return world_2 * _S1106;
}

static __device__ __forceinline__ SkySample sampleSky_0(FKRay * ray_3, FKSurface * surface_10, float wavelength_13, float2  eta_4, bool is_inside_6, uint init_random_state_1, Facets * facets_4, ShadowContext * context_4)
{
    uint2  _S1107 = (fcptEnvironmentCdfSize());
    uint2  _S1108 = make_uint2 (1U, 0U);
    uint2  _S1109 = _S1107 - _S1108;
    float2  _S1110 = drawPair(init_random_state_1, 6U);
    float2  _S1111 = drawPair(init_random_state_1, 7U);
    uint _S1112 = _S1109.x;
    uint _S1113 = searchCDF_0(make_uint2 (_S1112, 0U), make_uint2 (0U, 1U), _S1109.y, _S1110.x);
    uint _S1114 = searchCDF_0(make_uint2 (0U, _S1113), _S1108, _S1112, _S1110.y);
    float2  _S1115 = make_float2 ((float)_S1109.x, (float)_S1109.y);
    float2  _S1116 = (make_float2 (float(_S1114), float(_S1113)) + _S1111) / _S1115 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S1117 = _S1116.y;
    float _S1118 = (F32_sin((_S1117)));
    float _S1119 = _S1116.x;
    float3  _S1120 = skyFrame_0(make_float3 (_S1118 * (F32_cos((_S1119))), (F32_cos((_S1117))), _S1118 * (F32_sin((_S1119)))));
    float _S1121 = environmentPdf_0(_S1120);
    bool _S1122 = !(_S1121 > 0.0f);
    if(_S1122)
    {
        float3  _S1123 = make_float3 (0.0f);
        return SkySample_x24init_0(_S1120, _S1123, _S1123, init_random_state_1);
    }
    uint _S1124 = surface_10->closure_count;
    bool _S1125 = (surface_10->closure_count) >= 2U;
    float3  seen_0;
    if(_S1125)
    {
        float3  _S1126 = closuresSky_0(ray_3->unit_direction, _S1120, surface_10->smooth_n, surface_10->geometry_n, surface_10->closure_offset, _S1124, wavelength_13, eta_4.x, eta_4.y, is_inside_6, surface_10->random_state, _S1121, context_4->depth + 1U);
        seen_0 = _S1126;
    }
    else
    {
        BSDFMaterial _S1127 = pathMaterial(surface_10->material, wavelength_13);
        BSDFMaterial _S1128 = _S1127;
        FixedArray<float3 , 6>  terms_5;
        FixedArray<float, 6>  pdfs_7;
        float3  _S1129 = skyLobes_0(ray_3->unit_direction, _S1120, surface_10, &_S1128, eta_4, is_inside_6, facets_4, _S1121, &terms_5, &pdfs_7);
        bool _S1130 = (fcptWorldReadsPath());
        bool _S1131;
        if(_S1130)
        {
            _S1131 = !all_0(_S1129 == make_float3 (0.0f));
        }
        else
        {
            _S1131 = false;
        }
        if(_S1131)
        {
            uint _S1132 = context_4->depth + 1U;
            FixedArray<float3 , 6>  _S1133 = terms_5;
            FixedArray<float, 6>  _S1134 = pdfs_7;
            float3  _S1135 = skyColor_0(_S1120, &_S1133, &_S1134, _S1132);
            seen_0 = _S1135;
        }
        else
        {
            seen_0 = _S1129;
        }
    }
    float3  _S1136 = make_float3 (0.0f);
    bool _S1137 = all_0(seen_0 == _S1136);
    if(_S1137)
    {
        return SkySample_x24init_0(_S1120, _S1136, _S1136, init_random_state_1);
    }
    float3  _S1138 = skyRadiance_0(ray_3->origin, surface_10, is_inside_6, _S1120, context_4, init_random_state_1);
    return SkySample_x24init_0(_S1120, _S1138, seen_0 * _S1138, init_random_state_1);
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_3, uint random_state_12, bool refracted_7, uint lobe_4, float pdf_7)
{
    SampleBSDF _S1139;
    (&_S1139)->unit_direction = unit_direction_1;
    (&_S1139)->throughput = throughput_3;
    (&_S1139)->random_state = random_state_12;
    (&_S1139)->refracted = refracted_7;
    (&_S1139)->lobe = lobe_4;
    (&_S1139)->pdf = pdf_7;
    return _S1139;
}

struct ClosurePick_0
{
    BSDFMaterial material_25;
    Facets facets_5;
    float total_4;
};

static __device__ ClosurePick_0 ClosurePick_x24init_0(BSDFMaterial * material_26, Facets * facets_6, float total_5)
{
    ClosurePick_0 _S1140;
    (&_S1140)->material_25 = *material_26;
    (&_S1140)->facets_5 = *facets_6;
    (&_S1140)->total_4 = total_5;
    return _S1140;
}

static __device__ __noinline__ ClosurePick_0 closuresPick_0(float3  in_dir_12, float3  smooth_n_7, uint offset_5, uint count_6, float wavelength_14, uint random_state_13)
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
    (&picked_0)->material_25 = _S1155;
    Facets _S1156 = drawFacets(in_dir_12, smooth_n_7, (&picked_0)->material_25, random_state_13);
    (&picked_0)->facets_5 = _S1156;
    return picked_0;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_10, float3  n_i_11, float n_i_dot_v_3, BSDFMaterial material_27, Weights w_14, uint random_state_14)
{
    float2  _S1157 = drawPair(random_state_14, 3U);
    float _S1158 = _S1157.x;
    float _S1159 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1158 * _S1158))))));
    float _S1160 = 6.28318548202514648f * _S1157.y;
    float3  _S1161 = tangentToWorld(make_float3 (_S1159 * (F32_cos((_S1160))), _S1158, _S1159 * (F32_sin((_S1160)))), n_i_11);
    float3  _S1162 = _S1161 + v_10;
    float3  _S1163 = ((((_S1162)) * make_float3(rnorm3df(((_S1162)).x, ((_S1162)).y, ((_S1162)).z))));
    float3  _S1164 = sheenVelvetBSDF(_S1161, v_10, _S1163, n_i_11, material_27, w_14);
    float _S1165 = sheenVelvetPDF(_S1158, n_i_dot_v_3, w_14);
    return SampleBSDF_x24init_0(_S1161, _S1164, random_state_14, false, 4U, _S1165);
}

__device__ __forceinline__ SampleBSDF coatSample(float3  in_dir_13, float3  v_11, float3  coat_h_4, CoatFrame coat_frame_5, Weights w_15, uint random_state_15)
{
    float3  _S1166 = reflect_0(in_dir_13, coat_h_4);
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

__device__ __forceinline__ SampleBSDF diffuseSample(float u_5, float3  n_i_12, float n_i_dot_v_4, BSDFMaterial material_28, Weights w_16, uint random_state_16)
{
    float2  _S1175 = drawPair(random_state_16, 3U);
    float3  _S1176 = sampleCosWeightedHemisphere(_S1175.x, _S1175.y);
    bool _S1177 = u_5 < (w_16.p_diffuse * w_16.translucent_share);
    float _S1178 = _S1176.y;
    float _S1179 = - _S1178;
    float _S1180 = _slang_select(_S1177, _S1179,_S1178);
    float3  _S1181 = tangentToWorld(make_float3 (_S1176.x, _S1180, _S1176.z), n_i_12);
    float3  _S1182 = diffuseBSDF(_S1181, n_i_12, material_28, w_16);
    float _S1183 = diffusePDF(_S1180, n_i_dot_v_4, material_28, w_16);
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

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_2, float3  n_i_14, float alpha_7, AnisotropicFrame frame_5, BSDFMaterial material_29, Weights w_18, float pdf_h_2, float eta_i_10, float eta_o_9, uint random_state_18)
{
    float _S1207 = maskingG1(w_18.refracted, n_i_14, -1.0f, alpha_7, frame_5);
    float3  _S1208 = refractBSDF(_S1207, material_29, w_18);
    float _S1209 = refractPDF(dot_0(w_18.refracted, ggx_n_2), pdf_h_2, w_18, eta_i_10, eta_o_9);
    return SampleBSDF_x24init_0(w_18.refracted, _S1208, random_state_18, true, 1U, _S1209);
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_14, float3  ggx_n_3, float3  n_i_15, float alpha_8, AnisotropicFrame frame_6, Weights w_19, float pdf_h_3, uint random_state_19)
{
    float3  _S1210 = reflect_0(in_dir_14, ggx_n_3);
    float3  _S1211 = ((((_S1210)) * make_float3(rnorm3df(((_S1210)).x, ((_S1210)).y, ((_S1210)).z))));
    float _S1212 = maskingG1(_S1211, n_i_15, 1.0f, alpha_8, frame_6);
    float3  _S1213 = reflectBSDF(_S1212, w_19);
    float _S1214 = reflectPDF(pdf_h_3, w_19);
    return SampleBSDF_x24init_0(_S1211, _S1213, random_state_19, false, 2U, _S1214);
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_15, float3  n_12, BSDFMaterial material_30, float eta_i_11, float eta_o_10, Facets facets_7, uint random_init_0, float2  screen_space_0)
{
    float3  _S1215 = negate_0(in_dir_15);
    float _S1216 = dot_0(n_12, _S1215);
    float _S1217 = sign_0(_S1216);
    float3  n_i_16 = n_12 * make_float3 (_S1217);
    float _S1218 = (F32_abs((_S1216)));
    float _S1219 = material_30.roughness;
    float _S1220 = _S1219 * _S1219;
    AnisotropicFrame _S1221 = anisotropicFrame(material_30, n_i_16);
    SheenProfile _S1222 = sheenProfile(_S1215, n_i_16, material_30);
    CoatFrame _S1223 = coatFrame(material_30, n_i_16);
    float3  _S1224 = coatSeries(_S1223, material_30);
    Weights _S1225 = lobeWeights(in_dir_15, _S1215, n_i_16, facets_7.h, facets_7.coat_h, facets_7.h, facets_7.coat_h, _S1221, _S1222, _S1223, _S1224, material_30, eta_i_11, eta_o_10);
    Random _S1226 = draw(random_init_0, 2U);
    bool _S1227 = (_S1226.value) < (_S1225.p_sheen_velvet);
    if(_S1227)
    {
        SampleBSDF _S1228 = sheenVelvetSample(_S1215, n_i_16, _S1218, material_30, _S1225, _S1226.state);
        return _S1228;
    }
    float _S1229 = _S1226.value - _S1225.p_sheen_velvet;
    bool _S1230 = _S1229 < (_S1225.p_coat);
    if(_S1230)
    {
        SampleBSDF _S1231 = coatSample(in_dir_15, _S1215, facets_7.coat_h, _S1223, _S1225, _S1226.state);
        return _S1231;
    }
    float _S1232 = _S1229 - _S1225.p_coat;
    bool _S1233 = _S1232 < (_S1225.p_diffuse);
    if(_S1233)
    {
        SampleBSDF _S1234 = diffuseSample(_S1232, n_i_16, _S1218, material_30, _S1225, _S1226.state);
        return _S1234;
    }
    bool _S1235 = _S1232 < (_S1225.p_diffuse + _S1225.p_toon);
    if(_S1235)
    {
        ToonProfile _S1236 = toonProfile(_S1215, n_i_16, material_30);
        SampleBSDF _S1237 = toonSample(n_i_16, _S1236, _S1225, _S1226.state);
        return _S1237;
    }
    float _S1238 = vndfPDF(_S1215, facets_7.h, n_i_16, _S1218, _S1220, _S1221, _S1225.v_dot_h);
    bool _S1239 = (_S1232 - _S1225.p_toon) < (_S1225.p_diffuse + _S1225.p_refract);
    if(_S1239)
    {
        SampleBSDF _S1240 = refractSample(facets_7.h, n_i_16, _S1220, _S1221, material_30, _S1225, _S1238, eta_i_11, eta_o_10, _S1226.state);
        return _S1240;
    }
    SampleBSDF _S1241 = reflectSample(in_dir_15, facets_7.h, n_i_16, _S1220, _S1221, _S1225, _S1238, _S1226.state);
    return _S1241;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_16, float3  out_dir_3, float3  n_13, float eta_i_12, float eta_o_11)
{
    float3  _S1242 = negate_0(in_dir_16);
    float3  _S1243 = negate_0(make_float3 (eta_i_12) * _S1242 + make_float3 (eta_o_11) * out_dir_3);
    float3  _S1244 = ((((_S1243)) * make_float3(rnorm3df(((_S1243)).x, ((_S1243)).y, ((_S1243)).z))));
    float _S1245 = sign_0(dot_0(n_13, _S1242));
    float _S1246 = sign_0(dot_0(_S1243, n_13 * make_float3 (_S1245)));
    return _S1244 * make_float3 (_S1246);
}

static __device__ __noinline__ float closuresDensity_0(float3  in_dir_17, float3  out_dir_4, float3  n_14, uint offset_6, uint count_7, float wavelength_15, float eta_i_13, float eta_o_12, bool refracted_8, uint random_state_20)
{
    float density_9;
    FixedArray<float3 , 6>  terms_6;
    FixedArray<float, 6>  pdfs_8;
    for(;;)
    {
        float3  _S1247 = make_float3 (0.0f);
        FixedArray<float3 , 6>  _S1248 = { { _S1247, _S1247, _S1247, _S1247, _S1247, _S1247 } };
        terms_6[int(0)] = _S1247;
        terms_6[int(1)] = _S1247;
        terms_6[int(2)] = _S1247;
        terms_6[int(3)] = _S1247;
        terms_6[int(4)] = _S1247;
        terms_6[int(5)] = _S1247;
        FixedArray<float, 6>  _S1249 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
        pdfs_8[int(0)] = 0.0f;
        pdfs_8[int(1)] = 0.0f;
        pdfs_8[int(2)] = 0.0f;
        pdfs_8[int(3)] = 0.0f;
        pdfs_8[int(4)] = 0.0f;
        pdfs_8[int(5)] = 0.0f;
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
            Facets _S1254 = drawFacets(in_dir_17, n_14, _S1253, random_state_20);
            FixedArray<float3 , 6>  throughputs_4;
            FixedArray<float, 6>  lp_2;
            BSDF(in_dir_17, out_dir_4, n_14, _S1253, eta_i_13, eta_o_12, refracted_8, _S1254, &throughputs_4, &lp_2);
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
                    float3  _S1257 = terms_6[i_25] + make_float3 (_S1255) * throughputs_4[i_25] * make_float3 (lp_2[i_25]);
                    terms_6[i_25] = _S1257;
                    float _S1258 = _S1255 / total_8 * lp_2[i_25];
                    float _S1259 = pdfs_8[i_25] + _S1258;
                    pdfs_8[i_25] = _S1259;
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

static __device__ bool boundsVolume_0(FKSurface * surface_11)
{
    return surface_11->encloses;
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
    bool is_inside_7;
    if(replay_1)
    {
        bool _S1267 = _S1266 == 4U;
        uint _S1268 = _slang_select(_S1267, 1U,0U);
        uint _S1269 = _S1263 + _S1268;
        uint _S1270 = (fcptMaxBounces());
        bool _S1271 = _S1266 == 1U;
        if(_S1271)
        {
            is_inside_7 = true;
        }
        else
        {
            is_inside_7 = _S1266 == 2U;
        }
        uint _S1272 = _slang_select(is_inside_7, 1U,0U);
        is_inside_7 = _S1269 > (_S1270 + _S1272);
    }
    else
    {
        is_inside_7 = false;
    }
    if(is_inside_7)
    {
        return _S1261;
    }
    uint _S1273 = _S1264 - 1U;
    bool _S1274 = _S1266 == 3U;
    uint _S1275 = _slang_select(_S1274, 1U,0U);
    uint _S1276 = _S1263 + _S1275;
    bool _S1277 = _S1265 == 0U;
    uint _S1278 = _slang_select(_S1277, _S1276,_S1273);
    FKHit _S1279 = (fcptReservoirHit((*first_r_0)));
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
    bool _S1280 = wave_0->resume_0;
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
    if(_S1280)
    {
        ray_4 = wave_0->ray_0;
        hit_2 = wave_0->hit_1;
        float _S1281 = wave_0->spread_0;
        float _S1282 = wave_0->width_0;
        uint _S1283 = wave_0->layer_0;
        bool _S1284 = wave_0->passed_0;
        bool _S1285 = wave_0->passes_0;
        scatter_in_1 = wave_0->scatter_in_0;
        weight_3 = wave_0->weight_0;
        glowed_1 = wave_0->glowed_0;
        extinction_in_1 = wave_0->extinction_in_0;
        g_in_1 = wave_0->g_in_0;
        filling_3 = wave_0->filling_0;
        bool _S1286 = wave_0->turned_0;
        float3  _S1287 = wave_0->throughput_0;
        float _S1288 = wave_0->density_0;
        bool _S1289 = wave_0->is_inside_0;
        float _S1290 = wave_0->wavelength_0;
        float3  _S1291 = wave_0->spectral_weight_0;
        nee_vertex_2 = wave_0->nee_vertex_0;
        float _S1292 = wave_0->threshold_0;
        float3  _S1293 = wave_0->reconnection_0;
        prev_2 = wave_0->prev_0;
        float _S1294 = wave_0->sky_pdf_0;
        chain_2 = wave_0->chain_0;
        uint _S1295 = wave_0->strata_0;
        float3  _S1296 = wave_0->chain_throughput_0;
        spectral_weight_2 = _S1291;
        wavelength_16 = _S1290;
        sky_pdf_3 = _S1294;
        spread_3 = _S1281;
        density_13 = _S1288;
        throughput_4 = _S1287;
        is_inside_7 = _S1289;
        chain_throughput_2 = _S1296;
        strata_2 = _S1295;
        width_5 = _S1282;
        layer_2 = _S1283;
        passed_1 = _S1284;
        passes_1 = _S1285;
        turned_2 = _S1286;
        threshold_1 = _S1292;
        reconnection_1 = _S1293;
    }
    else
    {
        float3  _S1297 = first_3->x1 - first_3->x0;
        float3  _S1298 = ((((_S1297)) * make_float3(rnorm3df(((_S1297)).x, ((_S1297)).y, ((_S1297)).z))));
        FKRay _S1299 = Ray_x24init_0(first_3->x1, _S1298);
        ray_4 = _S1299;
        hit_2 = first_3->hit;
        scatter_in_1 = _S1260;
        float3  _S1300 = make_float3 (1.0f);
        weight_3 = _S1300;
        glowed_1 = _S1260;
        extinction_in_1 = _S1260;
        g_in_1 = 0.0f;
        filling_3 = 4294967295U;
        float _S1301 = first_3->spread;
        float _S1302 = first_3->width;
        float width_6 = _S1302 + _S1301 * length_0(_S1297);
        NEEVertex _S1303 = NEEVertex_x24init_0(true, 0.0f, _S1260, _S1260, _S1260);
        nee_vertex_2 = _S1303;
        Vertex _S1304 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
        prev_2 = _S1304;
        Reservoir _S1305 = (Reservoir{});
        chain_2 = _S1305;
        (&chain_2)->seed = first_r_0->seed;
        uint _S1306 = extractBits_0(_S1262, 24U, 8U);
        uint strata_3 = insertBits_0(0U, _S1306, 24U, 8U);
        (&chain_2)->path = strata_3;
        spectral_weight_2 = _S1300;
        wavelength_16 = 0.0f;
        sky_pdf_3 = 0.0f;
        spread_3 = _S1301;
        density_13 = 1.0f;
        throughput_4 = _S1300;
        is_inside_7 = false;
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
    bool _S1307 = !wave_0->resume_0;
    bool viewed_1;
    bool collides_0;
    bool _S1308;
    bool _S1309;
    bool _S1310;
    bool scatter_2;
    bool is_inside_8;
    bool _S1311;
    float3  throughput_5;
    float3  front_n_0;
    float geometry_density_0;
    float density_14;
    uint camera_b_1;
    uint b_7;
    int _S1312;
    Shift ended_0;
    if(_S1307)
    {
        float3  _S1313 = first_3->x0;
        (&ray_4)->origin = first_3->x0;
        float _S1314 = length_0(first_3->x1 - _S1313);
        (&hit_2)->distance = _S1314;
        FKMedium _S1315 = (fcptCameraMedium(((&ray_4)->unit_direction), ((&hit_2)->distance), (&filling_3)));
        uint _S1316 = filling_3;
        bool _S1317 = (fcptVaryingUsed());
        uint _S1318 = _slang_select(_S1317, _S1316,4294967295U);
        filling_3 = _S1318;
        scatter_in_1 = _S1315.scatter;
        extinction_in_1 = _S1315.extinction;
        g_in_1 = _S1315.g;
        float _S1319 = first_3->width;
        Reservoir _S1320 = chain_2;
        uint _S1321 = filling_3;
        for(;;)
        {
            bool _S1322 = (fcptVaryingUsed());
            if(_S1322)
            {
                viewed_1 = _S1321 != 4294967295U;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                float _S1323 = (fcptMajorant((_S1321)));
                bool _S1324 = _S1323 > 0.0f;
                collides_0 = _S1324;
            }
            else
            {
                bool _S1325 = any_0(scatter_in_1 > make_float3 (0.0f));
                collides_0 = _S1325;
            }
            if(replay_1)
            {
                _S1308 = 4294967295U == _S1278;
            }
            else
            {
                _S1308 = false;
            }
            if(_S1308)
            {
                _S1308 = _S1265 == 1U;
            }
            else
            {
                _S1308 = false;
            }
            if(_S1308)
            {
                _S1308 = collides_0;
            }
            else
            {
                _S1308 = false;
            }
            if(_S1308)
            {
                ended_0 = _S1261;
                width_5 = _S1319;
                throughput_5 = throughput_4;
                camera_b_1 = 4294967295U;
                viewed_1 = true;
                break;
            }
            bool _S1326 = (&prev_2)->rough;
            if(_S1326)
            {
                _S1308 = !collides_0;
            }
            else
            {
                _S1308 = false;
            }
            (&prev_2)->rough = _S1308;
            uint _S1327 = first_r_0->seed;
            uint _S1328 = stream(_S1327, 384U);
            uint tracking_0 = _S1328;
            float3  _S1329 = make_float3 (1.0f);
            weight_3 = _S1329;
            glowed_1 = _S1260;
            camera_b_1 = 4294967295U;
            width_5 = _S1319;
            for(;;)
            {
                if(((&hit_2)->instance_index) != 4294967295U)
                {
                }
                else
                {
                    _S1312 = int(1);
                    break;
                }
                float _S1330 = (&hit_2)->distance;
                if(viewed_1)
                {
                    float3  _S1331 = (&ray_4)->origin;
                    float3  _S1332 = (&ray_4)->unit_direction;
                    float _S1333 = (&hit_2)->distance;
                    bool _S1334 = camera_b_1 == 4294967295U;
                    uint _S1335 = _slang_select(_S1334, 0U,camera_b_1);
                    uint _S1336 = (&prev_2)->lobe;
                    uint _S1337 = _slang_select(_S1334, 3U,_S1336);
                    float _S1338 = (fcptTrackMedium((_S1321), (_S1331), (_S1332), (_S1333), (&tracking_0), (&weight_3), (&glowed_1), (&scatter_in_1), (&extinction_in_1), (&g_in_1), (_S1335), (_S1337), (_S1334)));
                    geometry_density_0 = _S1338;
                }
                else
                {
                    if(collides_0)
                    {
                        uint _S1339 = noiseAddress(_S1327, camera_b_1);
                        Random _S1340 = draw(_S1339, 10U);
                        float _S1341 = 3.0f * _S1340.value;
                        uint _S1342 = (U32_min((uint(_S1341)), (2U)));
                        float _S1343 = - (F32_log((1.0f - (_S1341 - float(_S1342))))) / *_slang_vector_get_element_ptr(&scatter_in_1, _S1342);
                        geometry_density_0 = _S1343;
                    }
                    else
                    {
                        geometry_density_0 = _S1330;
                    }
                }
                bool _S1344 = !(geometry_density_0 < ((&hit_2)->distance));
                if(_S1344)
                {
                    _S1312 = int(1);
                    break;
                }
                fcptScattered((scatter_in_1), (extinction_in_1));
                if(viewed_1)
                {
                    _S1308 = !replay_1;
                }
                else
                {
                    _S1308 = false;
                }
                if(_S1308)
                {
                    uint _S1345 = camera_b_1 + 1U;
                    uint _S1346 = (fcptMaxBounces());
                    _S1309 = _S1345 <= _S1346;
                }
                else
                {
                    _S1309 = false;
                }
                if(_S1309)
                {
                    float3  _S1347 = pathColor(throughput_4 * glowed_1, spectral_weight_2, wavelength_16);
                    float3  _S1348 = _S1347 / make_float3 (density_13);
                    float3  _S1349 = sel_2->glow + _S1348;
                    sel_2->glow = _S1349;
                }
                else
                {
                }
                glowed_1 = _S1260;
                uint b_8 = camera_b_1 + 1U;
                uint _S1350 = (fcptMaxBounces());
                bool _S1351 = b_8 > _S1350;
                if(_S1351)
                {
                    _S1312 = int(0);
                    ended_0 = _S1261;
                    geometry_density_0 = spread_3;
                    density_14 = width_5;
                    throughput_5 = throughput_4;
                    b_7 = b_8;
                    break;
                }
                float3  _S1352 = (&ray_4)->origin + make_float3 (geometry_density_0) * (&ray_4)->unit_direction;
                (&ray_4)->origin = _S1352;
                bool _S1353 = !viewed_1;
                if(_S1353)
                {
                    float3  _S1354 = flightWeight_0(scatter_in_1, extinction_in_1, geometry_density_0, true);
                    float3  _S1355 = throughput_4 * _S1354;
                    throughput_5 = _S1355;
                }
                else
                {
                    bool _S1356 = wavelength_16 > 0.0f;
                    if(_S1356)
                    {
                        float _S1357 = upsample(weight_3, wavelength_16);
                        float3  _S1358 = throughput_4 * make_float3 (_S1357);
                        throughput_5 = _S1358;
                    }
                    else
                    {
                        float3  _S1359 = throughput_4 * weight_3;
                        throughput_5 = _S1359;
                    }
                }
                uint _S1360 = stream(_S1327, b_8 + 320U);
                tracking_0 = _S1360;
                weight_3 = _S1329;
                float width_7 = width_5 + spread_3 * geometry_density_0;
                float _S1361 = spread_3 + 3.14159274101257324f;
                bool _S1362 = !replay_1;
                if(_S1362)
                {
                    _S1310 = true;
                }
                else
                {
                    bool _S1363 = b_8 == _S1278;
                    if(_S1363)
                    {
                        _S1310 = _S1353;
                    }
                    else
                    {
                        _S1310 = false;
                    }
                }
                if(_S1310)
                {
                    float3  _S1364 = (&ray_4)->origin;
                    float3  _S1365 = (&ray_4)->unit_direction;
                    float3  _S1366 = (&ray_4)->unit_direction;
                    uint _S1367 = noiseAddress(_S1327, b_8);
                    float3  _S1368 = extinction_in_1;
                    float3  _S1369 = extinction_in_1;
                    uint2  _S1370 = make_uint2 (_S1321);
                    float3  _S1371 = (&ray_4)->unit_direction;
                    uint _S1372 = arrivalLobe_0(b_8, (&prev_2)->lobe);
                    FKHit _S1373 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                    FKHit _S1374 = _S1373;
                    ShadowContext _S1375 = ShadowContext_x24init_0(_S1368, _S1369, _S1370, _S1371, b_8, _S1372, false, geometry_density_0, width_7, &_S1374, false);
                    ShadowContext _S1376 = _S1375;
                    TreeSample _S1377 = sampleLightTree_0(_S1364, _S1365, _S1366, 0.0f, true, _S1367, &_S1376);
                    float _S1378 = phaseHG_0(g_in_1, dot_0((&ray_4)->unit_direction, _S1377.dir));
                    uint _S1379 = (fcptMaxBounces());
                    bool _S1380 = b_8 < _S1379;
                    if(_S1380)
                    {
                        scatter_2 = (_S1377.density) > 0.0f;
                    }
                    else
                    {
                        scatter_2 = false;
                    }
                    float _S1381 = _slang_select(scatter_2, _S1378,0.0f);
                    float3  _S1382 = throughput_5 * _S1377.radiance;
                    float _S1383 = powerHeuristic(_S1377.density, _S1381);
                    float3  _S1384 = pathColor(_S1382 * make_float3 (_S1378 * _S1383), spectral_weight_2, wavelength_16);
                    front_n_0 = _S1384;
                }
                else
                {
                    front_n_0 = _S1260;
                }
                if(replay_1)
                {
                    scatter_2 = b_8 == _S1278;
                }
                else
                {
                    scatter_2 = false;
                }
                if(scatter_2)
                {
                    bool _S1385 = _S1265 == 2U;
                    if(_S1385)
                    {
                        float _S1386 = resamplingTarget(front_n_0);
                        viewed_1 = _S1386 > 0.0f;
                    }
                    else
                    {
                        viewed_1 = false;
                    }
                    if(viewed_1)
                    {
                        Shift _S1387 = Shift_x24init_0(front_n_0, 1.0f);
                        _S1312 = int(0);
                        ended_0 = _S1387;
                        geometry_density_0 = _S1361;
                        density_14 = width_7;
                        b_7 = b_8;
                        break;
                    }
                    _S1312 = int(0);
                    ended_0 = _S1261;
                    geometry_density_0 = _S1361;
                    density_14 = width_7;
                    b_7 = b_8;
                    break;
                }
                if(replay_1)
                {
                    uint _S1388 = (fcptMaxBounces());
                    is_inside_8 = b_8 >= _S1388;
                }
                else
                {
                    is_inside_8 = false;
                }
                if(is_inside_8)
                {
                    _S1312 = int(0);
                    ended_0 = _S1261;
                    geometry_density_0 = _S1361;
                    density_14 = width_7;
                    b_7 = b_8;
                    break;
                }
                if(_S1362)
                {
                    Reservoir candidate_3 = _S1320;
                    uint _S1389 = extractBits_0(_S1320.path, 24U, 8U);
                    uint _S1390 = insertBits_0(0U, _S1389, 24U, 8U);
                    uint _S1391 = extractBits_0(_S1320.path, 10U, 2U);
                    bool _S1392 = _S1391 == 1U;
                    if(_S1392)
                    {
                        float3  _S1393 = safeDivide(front_n_0, chain_throughput_2);
                        (&candidate_3)->radiance = _S1393;
                    }
                    else
                    {
                        uint _S1394 = insertBits_0(_S1390, b_8 + 1U, 5U, 5U);
                        uint _S1395 = insertBits_0(_S1394, 2U, 10U, 2U);
                        (&candidate_3)->path = _S1395;
                    }
                    Reservoir _S1396 = withEnd(candidate_3, 0U, b_8, front_n_0);
                    offer(sel_2, _S1396, front_n_0 * make_float3 (scale_3) / make_float3 (density_13));
                    float _S1397 = survivalProbability(abs_0(throughput_5), density_13);
                    uint _S1398 = (fcptMaxBounces());
                    bool _S1399 = b_8 >= _S1398;
                    if(_S1399)
                    {
                        _S1311 = true;
                    }
                    else
                    {
                        bool _S1400 = _S1397 < 1.0f;
                        if(_S1400)
                        {
                            uint _S1401 = noiseAddress(_S1327, b_8);
                            Random _S1402 = draw(_S1401, 8U);
                            _S1311 = _S1397 < (_S1402.value);
                        }
                        else
                        {
                            _S1311 = false;
                        }
                    }
                    if(_S1311)
                    {
                        _S1312 = int(0);
                        ended_0 = _S1261;
                        geometry_density_0 = _S1361;
                        density_14 = width_7;
                        b_7 = b_8;
                        break;
                    }
                    float _S1403 = density_13 * _S1397;
                    density_13 = _S1403;
                }
                else
                {
                }
                float phase_pdf_0 = 0.0f;
                uint _S1404 = noiseAddress(_S1327, b_8);
                float3  _S1405 = samplePhase_0(g_in_1, (&ray_4)->unit_direction, _S1404, &phase_pdf_0);
                (&ray_4)->unit_direction = _S1405;
                NEEVertex _S1406 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_4)->origin, _S1260, (&ray_4)->origin);
                nee_vertex_2 = _S1406;
                Vertex _S1407 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_7);
                prev_2 = _S1407;
                float _S1408 = (&prev_2)->pdf;
                FKRay _S1409 = ray_4;
                FKHit _S1410 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1411 = (fcptTraverseInstanceBVH((_S1409), (true), (4.294967296e+09f), (false), (_S1410), (false)));
                hit_2 = _S1411;
                camera_b_1 = b_8;
                throughput_4 = throughput_5;
                spread_3 = _S1361;
                width_5 = width_7;
                sky_pdf_3 = _S1408;
            }
            if(_S1312 != int(1))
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
        bool _S1412 = camera_b_1 == 4294967295U;
        bool _S1413 = ((&hit_2)->instance_index) == 4294967295U;
        if(_S1413)
        {
            Reservoir _S1414 = chain_2;
            FKRay _S1415 = ray_4;
            Vertex _S1416 = prev_2;
            NEEVertex _S1417 = nee_vertex_2;
            Shift _S1418 = escape_0(first_r_0, replay_1, _S1278, _S1265, _S1263, _S1266, scale_3, strata_2, &_S1414, chain_throughput_2, camera_b_1, &_S1415, throughput_5, density_13, &_S1416, &_S1417, sky_pdf_3, spectral_weight_2, wavelength_16, sel_2);
            return _S1418;
        }
        FKHit _S1419 = hit_2;
        uint _S1420 = filling_3;
        float3  _S1421 = scatter_in_1;
        float3  _S1422 = extinction_in_1;
        float3  _S1423 = weight_3;
        float3  _S1424 = glowed_1;
        float3  _S1425 = (&ray_4)->origin + make_float3 (_S1419.distance) * (&ray_4)->unit_direction;
        (&ray_4)->origin = _S1425;
        bool _S1426 = (fcptVaryingUsed());
        if(_S1426)
        {
            viewed_1 = _S1420 != 4294967295U;
        }
        else
        {
            viewed_1 = false;
        }
        if(viewed_1)
        {
            bool _S1427 = !replay_1;
            if(_S1427)
            {
                float3  _S1428 = pathColor(throughput_5 * _S1424, spectral_weight_2, wavelength_16);
                float3  _S1429 = _S1428 / make_float3 (density_13);
                float3  _S1430 = sel_2->glow + _S1429;
                sel_2->glow = _S1430;
            }
            else
            {
            }
            float3  _S1431 = throughput_5 * _S1423;
            throughput_5 = _S1431;
        }
        else
        {
            bool _S1432 = any_0(_S1422 > _S1260);
            if(_S1432)
            {
                float3  _S1433 = flightWeight_0(_S1421, _S1422, _S1419.distance, false);
                float3  _S1434 = throughput_5 * _S1433;
                throughput_5 = _S1434;
            }
            else
            {
            }
        }
        float width_8 = width_5 + spread_3 * _S1419.distance;
        viewed_1 = _S1412;
        width_5 = width_8;
    }
    else
    {
        camera_b_1 = 4294967295U;
        viewed_1 = true;
        throughput_5 = throughput_4;
    }
    float2  _S1435 = first_3->raster;
    bool _S1436 = wave_0->resume_0;
    float2  raster_1;
    if(_S1436)
    {
        bool _S1437 = wave_0->viewed_0;
        uint _S1438 = wave_0->camera_b_0;
        float2  _S1439 = wave_0->raster_0;
        camera_b_1 = _S1438;
        viewed_1 = _S1437;
        raster_1 = _S1439;
    }
    else
    {
        raster_1 = _S1435;
    }
    uint _S1440 = camera_b_1 + 1U;
    uint _S1441 = wave_0->b_1;
    bool _S1442 = wave_0->resume_0;
    uint _S1443 = _slang_select(_S1442, _S1441,_S1440);
    b_7 = _S1443;
    for(;;)
    {
        bool _S1444 = b_7 >= (wave_0->stop_0);
        if(_S1444)
        {
            wave_0->ray_0 = ray_4;
            wave_0->hit_1 = hit_2;
            wave_0->spread_0 = spread_3;
            wave_0->width_0 = width_5;
            wave_0->layer_0 = layer_2;
            wave_0->passed_0 = passed_1;
            wave_0->passes_0 = passes_1;
            wave_0->scatter_in_0 = scatter_in_1;
            wave_0->weight_0 = weight_3;
            wave_0->glowed_0 = glowed_1;
            wave_0->extinction_in_0 = extinction_in_1;
            wave_0->g_in_0 = g_in_1;
            wave_0->filling_0 = filling_3;
            wave_0->turned_0 = turned_2;
            wave_0->throughput_0 = throughput_5;
            wave_0->density_0 = density_13;
            wave_0->is_inside_0 = is_inside_7;
            wave_0->wavelength_0 = wavelength_16;
            wave_0->spectral_weight_0 = spectral_weight_2;
            wave_0->nee_vertex_0 = nee_vertex_2;
            wave_0->threshold_0 = threshold_1;
            wave_0->reconnection_0 = reconnection_1;
            wave_0->prev_0 = prev_2;
            wave_0->sky_pdf_0 = sky_pdf_3;
            wave_0->chain_0 = chain_2;
            wave_0->strata_0 = strata_2;
            wave_0->chain_throughput_0 = chain_throughput_2;
            wave_0->viewed_0 = viewed_1;
            wave_0->camera_b_0 = camera_b_1;
            wave_0->raster_0 = raster_1;
            wave_0->b_1 = b_7;
            wave_0->suspended_0 = true;
            return _S1261;
        }
        float2  _S1445 = make_float2 (-1.0f);
        bool _S1446 = (fcptLampsUsed());
        if(_S1446)
        {
            collides_0 = ((&hit_2)->is_point_light) == 1U;
        }
        else
        {
            collides_0 = false;
        }
        if(replay_1)
        {
            _S1308 = _S1265 == 1U;
        }
        else
        {
            _S1308 = false;
        }
        if(_S1308)
        {
            _S1309 = b_7 == _S1264;
        }
        else
        {
            _S1309 = false;
        }
        if(_S1309)
        {
            bool _S1447 = ((&hit_2)->instance_index) != (_S1279.instance_index);
            if(_S1447)
            {
                _S1310 = true;
            }
            else
            {
                _S1310 = ((&hit_2)->triangle_index) != (_S1279.triangle_index);
            }
        }
        else
        {
            _S1310 = false;
        }
        if(_S1310)
        {
            return _S1261;
        }
        float3  _S1448 = make_float3 (1.0f);
        FKMedium _S1449 = Medium_x24init_0(_S1260, _S1260, 0.0f);
        BSDFMaterial _S1450 = Material_x24init_0(_S1260, _S1260, 0.0f, 0.0f, 0.0f, 0.0f, _S1260, _S1448, 1.0f, _S1260, _S1260, 0.5f, 0.0f, 0.0f, _S1260, 0.0f, _S1260, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1448, _S1260);
        FKMedium _S1451 = _S1449;
        FKSurface _S1452 = Surface_x24init_0(_S1260, _S1260, 0.0f, &_S1450, false, 0U, 1.0f, false, &_S1451, 4294967295U, _S1260, 0U, 0U);
        FKSurface surface_12 = _S1452;
        bool _S1453 = !collides_0;
        if(_S1453)
        {
            uint _S1454 = first_r_0->seed;
            uint _S1455 = noiseAddress(first_r_0->seed, b_7);
            uint _S1456 = arrivalLobe_0(b_7, (&prev_2)->lobe);
            FKSurface _S1457 = (fcptSurfaceAtPath((hit_2), ((&ray_4)->origin), (_S1455), (width_5), (layer_2), (b_7), (_S1456), ((&ray_4)->unit_direction), (raster_1)));
            surface_12 = _S1457;
            float3  _S1458 = (&(&surface_12)->material)->emissive;
            float3  _S1459 = _slang_select(passed_1, _S1260,_S1458);
            (&(&surface_12)->material)->emissive = _S1459;
            uint _S1460 = noiseAddress(_S1454, b_7);
            Random _S1461 = draw(_S1460, 9U);
            FKSurface _S1462 = surface_12;
            FKSurface _S1463 = uncovered_0(&_S1462, _S1461.value);
            surface_12 = _S1463;
            float3  _S1464 = (&surface_12)->smooth_n;
            float _S1465 = facingSign((&(&surface_12)->material)->transmission, (&surface_12)->geometry_n, (&ray_4)->unit_direction);
            bool _S1466 = _S1465 < 0.0f;
            bool _S1467 = ((&(&surface_12)->material)->transmission) > 0.0f;
            if(_S1467)
            {
                bool _S1468 = arrivesBehind_0((&ray_4)->unit_direction, (&surface_12)->geometry_n);
                scatter_2 = _S1468;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1469 = surface_12;
            FKSurface _S1470 = facingRay_0(&_S1469, (&ray_4)->unit_direction);
            surface_12 = _S1470;
            if(passed_1)
            {
                bool _S1471 = arrivesBehind_0((&ray_4)->unit_direction, (&surface_12)->geometry_n);
                is_inside_8 = _S1471;
            }
            else
            {
                is_inside_8 = scatter_2;
            }
            if(is_inside_8)
            {
                float _S1472 = (&hit_2)->distance;
                float3  _S1473 = (&(&surface_12)->material)->absorption;
                float _S1474 = upsample((&(&surface_12)->material)->absorption, wavelength_16);
                float3  _S1475 = make_float3 (_S1474);
                bool _S1476 = wavelength_16 > 0.0f;
                float3  _S1477 = _slang_select(_S1476, _S1475,_S1473);
                float3  _S1478 = beerLambert(_S1472, _S1477);
                float3  _S1479 = throughput_5 * _S1478;
                throughput_4 = _S1479;
            }
            else
            {
                throughput_4 = throughput_5;
            }
            bool _S1480 = !(&surface_12)->skip;
            float geometry_density_1 = (F32_abs((dot_0((&surface_12)->geometry_n, (&ray_4)->unit_direction)))) / ((&hit_2)->distance * (&hit_2)->distance);
            bool _S1481 = b_7 == _S1440;
            if(_S1481)
            {
                float _S1482 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1482;
            }
            else
            {
                geometry_density_0 = threshold_1;
            }
            float _S1483 = geometry_density_0;
            scatter_2 = _S1480;
            geometry_density_0 = geometry_density_1;
            threshold_1 = _S1483;
            front_n_0 = _S1464;
            turned_2 = _S1466;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            throughput_4 = throughput_5;
            front_n_0 = _S1260;
            is_inside_8 = is_inside_7;
        }
        if(scatter_2)
        {
            _S1311 = (&prev_2)->rough;
        }
        else
        {
            _S1311 = false;
        }
        bool _S1484;
        if(_S1311)
        {
            _S1484 = ((&prev_2)->pdf * geometry_density_0 * threshold_1) <= 1.0f;
        }
        else
        {
            _S1484 = false;
        }
        float _S1485 = dot_0((&surface_12)->smooth_n, - (&ray_4)->unit_direction);
        bool _S1486 = (fcptDispersionUsed());
        bool _S1487;
        if(_S1486)
        {
            _S1487 = wavelength_16 == 0.0f;
        }
        else
        {
            _S1487 = false;
        }
        bool _S1488;
        if(_S1487)
        {
            _S1488 = scatter_2;
        }
        else
        {
            _S1488 = false;
        }
        bool _S1489;
        if(_S1488)
        {
            bool _S1490 = dispersive((&surface_12)->material);
            _S1489 = _S1490;
        }
        else
        {
            _S1489 = false;
        }
        float3  throughput_6;
        if(_S1489)
        {
            uint _S1491 = stream(first_r_0->seed, 512U);
            Random _S1492 = pcg(_S1491);
            uint _S1493 = extractBits_0(_S1262, 25U, 7U);
            float _S1494 = (float(_S1493) + _S1492.value) / 128.0f;
            uint _S1495 = extractBits_0(_S1262, 24U, 1U);
            bool _S1496 = _S1495 == 1U;
            float _S1497 = _slang_select(_S1496, _S1494,_S1492.value);
            float2  _S1498 = sampleWavelength(_S1497);
            float wavelength_17 = _S1498.x;
            float3  _S1499 = wavelengthWeights(wavelength_17);
            float3  _S1500 = _S1499 / make_float3 (_S1498.y);
            float _S1501 = upsample(throughput_4, wavelength_17);
            float3  _S1502 = make_float3 (_S1501);
            float _S1503 = upsample(scatter_in_1, wavelength_17);
            float3  _S1504 = make_float3 (_S1503);
            scatter_in_1 = _S1504;
            float _S1505 = upsample(extinction_in_1, wavelength_17);
            float3  _S1506 = make_float3 (_S1505);
            extinction_in_1 = _S1506;
            wavelength_16 = wavelength_17;
            throughput_6 = _S1502;
            spectral_weight_2 = _S1500;
        }
        else
        {
            throughput_6 = throughput_4;
        }
        BSDFMaterial material_31 = pathMaterial((&surface_12)->material, wavelength_16);
        bool _S1507 = (fcptHairUsed());
        bool _S1508;
        if(_S1507)
        {
            _S1508 = (dot_0((&surface_12)->hair, (&surface_12)->hair)) > 0.0f;
        }
        else
        {
            _S1508 = false;
        }
        bool _S1509;
        if(_S1508)
        {
            _S1509 = true;
        }
        else
        {
            BSDFMaterial _S1510 = material_31;
            bool _S1511 = isTranslucent_0(&_S1510);
            _S1509 = _S1511;
        }
        bool _S1512;
        if(_S1509)
        {
            _S1512 = true;
        }
        else
        {
            bool _S1513 = (material_31.transmission) > 0.0f;
            if(_S1513)
            {
                uint _S1514 = (fcptLayers((hit_2)));
                _S1512 = _S1514 == 1U;
            }
            else
            {
                _S1512 = false;
            }
        }
        float2  _S1515 = wavelengthEta(material_31, _S1485, wavelength_16);
        Facets facets_8;
        if(_S1508)
        {
            Facets _S1516 = Facets_x24init_0(_S1260, _S1260);
            facets_8 = _S1516;
        }
        else
        {
            Facets _S1517 = drawFacets((&ray_4)->unit_direction, (&surface_12)->smooth_n, material_31, (&surface_12)->random_state);
            facets_8 = _S1517;
        }
        bool _S1518 = ((&surface_12)->closure_count) >= 2U;
        bool nee_1;
        if(scatter_2)
        {
            uint _S1519 = (fcptMaxBounces());
            nee_1 = b_7 <= _S1519;
        }
        else
        {
            nee_1 = false;
        }
        bool _S1520;
        if(nee_1)
        {
            _S1520 = _S1518;
        }
        else
        {
            _S1520 = false;
        }
        bool nee_2;
        if(_S1520)
        {
            bool _S1521 = closuresNEE((&surface_12)->closure_offset, (&surface_12)->closure_count, wavelength_16, _S1485, _S1515.x, _S1515.y);
            nee_2 = _S1521;
        }
        else
        {
            if(nee_1)
            {
                bool _S1522 = neeDecision(material_31, _S1485, _S1515.x, _S1515.y);
                nee_2 = _S1522;
            }
            else
            {
                nee_2 = nee_1;
            }
        }
        bool _S1523;
        if(passed_1)
        {
            _S1523 = true;
        }
        else
        {
            _S1523 = layer_2 != 0U;
        }
        bool nee_3;
        if(_S1523)
        {
            nee_3 = false;
        }
        else
        {
            nee_3 = nee_2;
        }
        float3  _S1524 = emitted_0(material_31.emissive, (&ray_4)->unit_direction, front_n_0);
        float3  emission_0;
        if(collides_0)
        {
            uint _S1525 = arrivalLobe_0(b_7, (&prev_2)->lobe);
            float3  _S1526 = (fcptCalculatePointLightContrib(((&hit_2)->instance_index), ((&ray_4)->unit_direction), (b_7), (_S1525), ((&hit_2)->distance)));
            emission_0 = _S1526;
        }
        else
        {
            emission_0 = _S1524;
        }
        bool _S1527 = !replay_1;
        bool _S1528;
        if(_S1527)
        {
            _S1528 = true;
        }
        else
        {
            _S1528 = b_7 >= _S1278;
        }
        bool _S1529;
        if(_S1528)
        {
            float _S1530 = rgb_to_greyscale(emission_0);
            _S1529 = _S1530 > 0.0f;
        }
        else
        {
            _S1529 = false;
        }
        float3  emission_1;
        if(_S1529)
        {
            NEEVertex _S1531 = nee_vertex_2;
            FKHit _S1532 = hit_2;
            float _S1533 = emissionWeight_0(&_S1531, &_S1532, (&ray_4)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1533);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1534;
        if(replay_1)
        {
            _S1534 = _S1265 == 1U;
        }
        else
        {
            _S1534 = false;
        }
        bool _S1535;
        if(_S1534)
        {
            _S1535 = b_7 > _S1264;
        }
        else
        {
            _S1535 = false;
        }
        bool _S1536;
        if(_S1535)
        {
            _S1536 = b_7 == _S1263;
        }
        else
        {
            _S1536 = false;
        }
        bool _S1537;
        if(_S1536)
        {
            bool _S1538 = _S1266 == 1U;
            if(_S1538)
            {
                _S1537 = true;
            }
            else
            {
                _S1537 = _S1266 == 2U;
            }
        }
        else
        {
            _S1537 = false;
        }
        if(_S1537)
        {
            bool _S1539 = collides_0 != (_S1266 == 2U);
            if(_S1539)
            {
                return _S1261;
            }
            float3  _S1540 = pathColor(throughput_6 * emission_1, spectral_weight_2, wavelength_16);
            return Shift_x24init_0(_S1540 / make_float3 (first_r_0->jac), density_13 / first_r_0->jac);
        }
        uint _S1541 = extractBits_0((&chain_2)->path, 10U, 2U);
        bool _S1542 = _S1541 == 1U;
        Reservoir here_0 = chain_2;
        uint _S1543 = insertBits_0(strata_2, b_7, 5U, 5U);
        uint _S1544 = insertBits_0(_S1543, 1U, 10U, 2U);
        uint _S1545 = insertBits_0(_S1544, (&prev_2)->lobe, 15U, 3U);
        bool _S1546 = (&prev_2)->inside;
        uint _S1547 = _slang_select(_S1546, 1U,0U);
        uint _S1548 = insertBits_0(_S1545, _S1547, 22U, 1U);
        (&here_0)->path = _S1548;
        uint _S1549 = (&here_0)->path;
        bool _S1550 = wavelength_16 > 0.0f;
        uint _S1551 = _slang_select(_S1550, 1U,0U);
        uint _S1552 = insertBits_0(_S1549, _S1551, 23U, 1U);
        (&here_0)->path = _S1552;
        float _S1553 = (&prev_2)->pdf * geometry_density_0;
        (&here_0)->jac = _S1553;
        fcptWithReservoirHit((&here_0), (&hit_2));
        bool _S1554;
        if(replay_1)
        {
            _S1554 = _S1265 == 1U;
        }
        else
        {
            _S1554 = false;
        }
        bool _S1555;
        if(_S1554)
        {
            _S1555 = b_7 == _S1264;
        }
        else
        {
            _S1555 = false;
        }
        bool _S1556 = b_7 == _S1278;
        bool _S1557;
        if(_S1556)
        {
            bool _S1558 = !scatter_2;
            if(_S1558)
            {
                _S1557 = true;
            }
            else
            {
                bool _S1559 = _S1265 != 1U;
                if(_S1559)
                {
                    _S1557 = _S1265 != 3U;
                }
                else
                {
                    _S1557 = false;
                }
            }
        }
        else
        {
            _S1557 = false;
        }
        bool _S1560;
        if(_S1557)
        {
            _S1560 = _S1265 == 2U;
        }
        else
        {
            _S1560 = false;
        }
        bool _S1561;
        if(_S1560)
        {
            _S1561 = !_S1484;
        }
        else
        {
            _S1561 = false;
        }
        bool _S1562;
        if(_S1561)
        {
            _S1562 = _S1266 != 4U;
        }
        else
        {
            _S1562 = false;
        }
        bool _S1563 = _S1264 == _S1263;
        bool _S1564;
        if(_S1563)
        {
            _S1564 = _S1266 == 0U;
        }
        else
        {
            _S1564 = false;
        }
        bool _S1565;
        if(_S1564)
        {
            _S1565 = ((&hit_2)->instance_index) == (_S1279.instance_index);
        }
        else
        {
            _S1565 = false;
        }
        bool _S1566;
        if(_S1565)
        {
            _S1566 = ((&hit_2)->triangle_index) == (_S1279.triangle_index);
        }
        else
        {
            _S1566 = false;
        }
        bool _S1567;
        if(_S1566)
        {
            _S1567 = _S1484;
        }
        else
        {
            _S1567 = false;
        }
        bool _S1568 = _slang_select(_S1555, _S1567,_S1562);
        bool _S1569;
        if(nee_3)
        {
            _S1569 = _slang_select(replay_1, _S1568,scatter_2);
        }
        else
        {
            _S1569 = false;
        }
        TreeSample _S1570 = TreeSample_x24init_0(_S1260, _S1260, 0.0f, 0U);
        uint2  _S1571 = make_uint2 (0U);
        float2  _S1572 = make_float2 (0.0f);
        FKHit _S1573 = Hit_x24init_0(_S1572, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1574 = _S1573;
        ShadowContext _S1575 = ShadowContext_x24init_0(_S1260, _S1260, _S1571, _S1260, 0U, 0U, false, 0.0f, 0.0f, &_S1574, false);
        bool _S1576;
        if(nee_3)
        {
            _S1576 = _S1528;
        }
        else
        {
            _S1576 = false;
        }
        ShadowContext context_5;
        if(_S1576)
        {
            uint _S1577 = arrivalLobe_0(b_7, (&prev_2)->lobe);
            FKMedium _S1578 = (fcptOutsideMedium((hit_2)));
            FKSurface _S1579 = surface_12;
            FKHit _S1580 = hit_2;
            FKMedium _S1581 = _S1578;
            ShadowContext _S1582 = shadowContext_0(&_S1579, turned_2, extinction_in_1, filling_3, (&ray_4)->unit_direction, b_7, _S1577, (&hit_2)->distance, width_5, &_S1580, _S1508, &_S1581);
            context_5 = _S1582;
        }
        else
        {
            context_5 = _S1575;
        }
        float3  lit_0;
        TreeSample light_4;
        if(_S1569)
        {
            float3  light_n_0 = (&surface_12)->smooth_n;
            float3  _S1583 = _slang_select(_S1508, _S1260,light_n_0);
            uint _S1584 = noiseAddress(first_r_0->seed, b_7);
            ShadowContext _S1585 = context_5;
            TreeSample _S1586 = sampleLightTree_0((&ray_4)->origin, _S1583, (&surface_12)->geometry_n, (&surface_12)->geometry_offset, _S1512, _S1584, &_S1585);
            bool _S1587 = any_0((_S1586.radiance) != _S1260);
            if(_S1587)
            {
                uint _S1588 = (fcptMaxBounces());
                bool _S1589 = b_7 < _S1588;
                if(_S1508)
                {
                    FKSurface _S1590 = surface_12;
                    TreeSample _S1591 = _S1586;
                    float3  _S1592 = hairLight_0(&_S1590, (&ray_4)->unit_direction, &_S1591, _S1589);
                    lit_0 = _S1592;
                }
                else
                {
                    if(_S1518)
                    {
                        TreeSample _S1593 = _S1586;
                        FKSurface _S1594 = surface_12;
                        float3  _S1595 = closuresLight_0((&ray_4)->unit_direction, &_S1593, &_S1594, wavelength_16, _S1515, _S1589);
                        lit_0 = _S1595;
                    }
                    else
                    {
                        float _S1596 = _S1515.x;
                        float _S1597 = _S1515.y;
                        TreeSample _S1598 = _S1586;
                        BSDFMaterial _S1599 = material_31;
                        Facets _S1600 = facets_8;
                        float3  _S1601 = lightBSDF_0((&ray_4)->unit_direction, &_S1598, (&surface_12)->smooth_n, (&surface_12)->geometry_n, &_S1599, _S1596, _S1597, _S1589, &_S1600);
                        lit_0 = _S1601;
                    }
                }
            }
            else
            {
                lit_0 = _S1260;
            }
            light_4 = _S1586;
        }
        else
        {
            light_4 = _S1570;
            lit_0 = _S1260;
        }
        bool _S1602;
        bool viewed_2;
        bool _S1603;
        bool refracted_9;
        bool _S1604;
        bool _S1605;
        float3  throughput_7;
        if(_S1555)
        {
            bool _S1606 = !_S1484;
            if(_S1606)
            {
                return _S1261;
            }
            uint _S1607 = extractBits_0(_S1262, 23U, 1U);
            bool _S1608 = _S1550 != (_S1607 == 1U);
            if(_S1608)
            {
                return _S1261;
            }
            float3  throughput_8 = throughput_6 * make_float3 (geometry_density_0);
            float density_15 = density_13 * geometry_density_0;
            if(_S1563)
            {
                _S1602 = _S1266 == 1U;
            }
            else
            {
                _S1602 = false;
            }
            if(_S1602)
            {
                float3  _S1609 = pathColor(throughput_8 * emission_1, spectral_weight_2, wavelength_16);
                return Shift_x24init_0(_S1609 / make_float3 (first_r_0->jac), density_15 / first_r_0->jac);
            }
            if(_S1563)
            {
                viewed_2 = _S1266 == 0U;
            }
            else
            {
                viewed_2 = false;
            }
            if(viewed_2)
            {
                bool _S1610 = !nee_3;
                if(_S1610)
                {
                    is_inside_7 = true;
                }
                else
                {
                    float _S1611 = rgb_to_greyscale(light_4.radiance);
                    is_inside_7 = !(_S1611 > 0.0f);
                }
                if(is_inside_7)
                {
                    return _S1261;
                }
                float3  _S1612 = pathColor(throughput_8 * lit_0, spectral_weight_2, wavelength_16);
                return Shift_x24init_0(_S1612 / make_float3 (first_r_0->jac), density_15 / first_r_0->jac);
            }
            if(_S1563)
            {
                _S1603 = _S1266 == 4U;
            }
            else
            {
                _S1603 = false;
            }
            if(_S1603)
            {
                bool _S1613 = !nee_3;
                if(_S1613)
                {
                    return _S1261;
                }
                if(_S1508)
                {
                    Facets _S1614 = drawFacets((&ray_4)->unit_direction, (&surface_12)->smooth_n, material_31, (&surface_12)->random_state);
                    facets_8 = _S1614;
                }
                if(_S1518)
                {
                    float _S1615 = _S1515.x;
                    float _S1616 = _S1515.y;
                    float _S1617 = environmentPdf_0(first_r_0->dir);
                    float3  _S1618 = closuresSky_0((&ray_4)->unit_direction, first_r_0->dir, (&surface_12)->smooth_n, (&surface_12)->geometry_n, (&surface_12)->closure_offset, (&surface_12)->closure_count, wavelength_16, _S1615, _S1616, is_inside_8, (&surface_12)->random_state, _S1617, b_7 + 1U);
                    float3  _S1619 = pathColor(throughput_8 * (_S1618 * first_r_0->radiance), spectral_weight_2, wavelength_16);
                    return Shift_x24init_0(_S1619 / make_float3 (first_r_0->jac), density_15 / first_r_0->jac);
                }
                bool _S1620 = (fcptWorldReadsPath());
                if(_S1620)
                {
                    float3  _S1621 = first_r_0->dir;
                    float _S1622 = environmentPdf_0(first_r_0->dir);
                    FKSurface _S1623 = surface_12;
                    BSDFMaterial _S1624 = material_31;
                    Facets _S1625 = facets_8;
                    FixedArray<float3 , 6>  terms_7;
                    FixedArray<float, 6>  pdfs_9;
                    float3  _S1626 = skyLobes_0((&ray_4)->unit_direction, _S1621, &_S1623, &_S1624, _S1515, is_inside_8, &_S1625, _S1622, &terms_7, &pdfs_9);
                    uint _S1627 = b_7 + 1U;
                    FixedArray<float3 , 6>  _S1628 = terms_7;
                    FixedArray<float, 6>  _S1629 = pdfs_9;
                    float3  _S1630 = skyColor_0(_S1621, &_S1628, &_S1629, _S1627);
                    float3  _S1631 = pathColor(throughput_8 * (_S1630 * first_r_0->radiance), spectral_weight_2, wavelength_16);
                    return Shift_x24init_0(_S1631 / make_float3 (first_r_0->jac), density_15 / first_r_0->jac);
                }
                float _S1632 = environmentPdf_0(first_r_0->dir);
                float3  _S1633 = skyBSDF((&ray_4)->unit_direction, first_r_0->dir, surface_12, material_31, _S1515, is_inside_8, facets_8, _S1632);
                float3  _S1634 = pathColor(throughput_8 * _S1633 * first_r_0->radiance, spectral_weight_2, wavelength_16);
                return Shift_x24init_0(_S1634 / make_float3 (first_r_0->jac), density_15 / first_r_0->jac);
            }
            uint _S1635 = extractBits_0(_S1262, 21U, 1U);
            bool _S1636 = nee_3 != (_S1635 == 1U);
            if(_S1636)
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
                _S1602 = _S1556;
            }
            else
            {
                _S1602 = false;
            }
            if(_S1602)
            {
                bool _S1637 = !scatter_2;
                if(_S1637)
                {
                    viewed_2 = true;
                }
                else
                {
                    bool _S1638 = _S1265 != 1U;
                    if(_S1638)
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
                bool _S1639 = _S1265 == 2U;
                if(_S1639)
                {
                    is_inside_7 = nee_3;
                }
                else
                {
                    is_inside_7 = false;
                }
                if(is_inside_7)
                {
                    is_inside_7 = !_S1484;
                }
                else
                {
                    is_inside_7 = false;
                }
                if(is_inside_7)
                {
                    is_inside_7 = _S1266 == 4U;
                }
                else
                {
                    is_inside_7 = false;
                }
                if(is_inside_7)
                {
                    if(_S1508)
                    {
                        return _S1261;
                    }
                    uint _S1640 = noiseAddress(first_r_0->seed, b_7);
                    FKRay _S1641 = ray_4;
                    FKSurface _S1642 = surface_12;
                    Facets _S1643 = facets_8;
                    ShadowContext _S1644 = context_5;
                    SkySample _S1645 = sampleSky_0(&_S1641, &_S1642, wavelength_16, _S1515, is_inside_8, _S1640, &_S1643, &_S1644);
                    float3  _S1646 = pathColor(throughput_6 * _S1645.color, spectral_weight_2, wavelength_16);
                    return Shift_x24init_0(_S1646, 1.0f);
                }
                if(_S1639)
                {
                    is_inside_7 = nee_3;
                }
                else
                {
                    is_inside_7 = false;
                }
                if(is_inside_7)
                {
                    is_inside_7 = !_S1484;
                }
                else
                {
                    is_inside_7 = false;
                }
                if(is_inside_7)
                {
                    float _S1647 = rgb_to_greyscale(light_4.radiance);
                    bool _S1648 = !(_S1647 > 0.0f);
                    if(_S1648)
                    {
                        return _S1261;
                    }
                    float3  _S1649 = pathColor(throughput_6 * lit_0, spectral_weight_2, wavelength_16);
                    return Shift_x24init_0(_S1649, 1.0f);
                }
                if(_S1277)
                {
                    is_inside_7 = _S1266 == 2U;
                }
                else
                {
                    is_inside_7 = false;
                }
                if(is_inside_7)
                {
                    is_inside_7 = collides_0;
                }
                else
                {
                    is_inside_7 = false;
                }
                if(is_inside_7)
                {
                    float3  _S1650 = pathColor(throughput_6 * emission_1, spectral_weight_2, wavelength_16);
                    return Shift_x24init_0(_S1650, 1.0f);
                }
                if(_S1277)
                {
                    is_inside_7 = _S1266 == 1U;
                }
                else
                {
                    is_inside_7 = false;
                }
                if(is_inside_7)
                {
                    is_inside_7 = scatter_2;
                }
                else
                {
                    is_inside_7 = false;
                }
                if(is_inside_7)
                {
                    is_inside_7 = !_S1484;
                }
                else
                {
                    is_inside_7 = false;
                }
                if(is_inside_7)
                {
                    float3  _S1651 = pathColor(throughput_6 * emission_1, spectral_weight_2, wavelength_16);
                    return Shift_x24init_0(_S1651, 1.0f);
                }
                return _S1261;
            }
            else
            {
                if(_S1527)
                {
                    _S1603 = scatter_2;
                }
                else
                {
                    _S1603 = false;
                }
                if(_S1603)
                {
                    bool _S1652 = b_7 > 0U;
                    if(_S1652)
                    {
                        Reservoir candidate_4 = chain_2;
                        if(_S1542)
                        {
                            float3  _S1653 = safeDivide(throughput_6 * emission_1, chain_throughput_2);
                            (&candidate_4)->radiance = _S1653;
                        }
                        else
                        {
                            if(_S1484)
                            {
                                candidate_4 = here_0;
                            }
                        }
                        float3  _S1654 = pathColor(throughput_6 * emission_1, spectral_weight_2, wavelength_16);
                        Reservoir _S1655 = withEnd(candidate_4, 1U, b_7, _S1654);
                        offer(sel_2, _S1655, _S1654 * make_float3 (scale_3) / make_float3 (density_13));
                    }
                    else
                    {
                        float3  _S1656 = pathColor(throughput_6 * emission_1, spectral_weight_2, wavelength_16);
                        float3  _S1657 = sel_2->glow + _S1656;
                        sel_2->glow = _S1657;
                    }
                    if(nee_3)
                    {
                        float3  _S1658 = pathColor(throughput_6 * lit_0, spectral_weight_2, wavelength_16);
                        Reservoir candidate_5 = chain_2;
                        if(_S1542)
                        {
                            float3  _S1659 = safeDivide(_S1658, chain_throughput_2);
                            (&candidate_5)->radiance = _S1659;
                        }
                        else
                        {
                            if(_S1484)
                            {
                                candidate_5 = here_0;
                                uint _S1660 = insertBits_0((&candidate_5)->path, 1U, 21U, 1U);
                                (&candidate_5)->path = _S1660;
                                (&candidate_5)->dir = light_4.dir;
                                (&candidate_5)->radiance = light_4.radiance;
                            }
                            else
                            {
                                uint _S1661 = insertBits_0(strata_2, b_7 + 1U, 5U, 5U);
                                uint _S1662 = insertBits_0(_S1661, 2U, 10U, 2U);
                                (&candidate_5)->path = _S1662;
                            }
                        }
                        Reservoir _S1663 = withEnd(candidate_5, 0U, b_7, _S1658);
                        offer(sel_2, _S1663, _S1658 * make_float3 (scale_3) / make_float3 (density_13));
                    }
                    if(nee_3)
                    {
                        refracted_9 = !_S1508;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        bool _S1664 = environmentMapped_0();
                        _S1604 = _S1664;
                    }
                    else
                    {
                        _S1604 = false;
                    }
                    if(_S1604)
                    {
                        uint _S1665 = (fcptMaxBounces());
                        _S1605 = b_7 < _S1665;
                    }
                    else
                    {
                        _S1605 = false;
                    }
                    if(_S1605)
                    {
                        uint _S1666 = noiseAddress(first_r_0->seed, b_7);
                        FKRay _S1667 = ray_4;
                        FKSurface _S1668 = surface_12;
                        Facets _S1669 = facets_8;
                        ShadowContext _S1670 = context_5;
                        SkySample _S1671 = sampleSky_0(&_S1667, &_S1668, wavelength_16, _S1515, is_inside_8, _S1666, &_S1669, &_S1670);
                        float3  _S1672 = pathColor(throughput_6 * _S1671.color, spectral_weight_2, wavelength_16);
                        Reservoir candidate_6 = chain_2;
                        if(_S1542)
                        {
                            float3  _S1673 = safeDivide(_S1672, chain_throughput_2);
                            (&candidate_6)->radiance = _S1673;
                        }
                        else
                        {
                            if(_S1484)
                            {
                                candidate_6 = here_0;
                                uint _S1674 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S1674;
                                (&candidate_6)->dir = _S1671.dir;
                                (&candidate_6)->radiance = _S1671.radiance;
                            }
                            else
                            {
                                uint _S1675 = insertBits_0(strata_2, b_7 + 1U, 5U, 5U);
                                uint _S1676 = insertBits_0(_S1675, 2U, 10U, 2U);
                                (&candidate_6)->path = _S1676;
                            }
                        }
                        Reservoir _S1677 = withEnd(candidate_6, 4U, b_7, _S1672);
                        offer(sel_2, _S1677, _S1672 * make_float3 (scale_3) / make_float3 (density_13));
                    }
                }
            }
            throughput_7 = throughput_6;
            density_14 = density_13;
        }
        if(scatter_2)
        {
            uint _S1678 = (fcptMaxBounces());
            _S1602 = b_7 <= _S1678;
        }
        else
        {
            _S1602 = false;
        }
        bool wrong_side_0;
        bool _S1679;
        bool _S1680;
        bool _S1681;
        bool _S1682;
        bool straight_0;
        bool _S1683;
        bool _S1684;
        bool _S1685;
        bool _S1686;
        bool _S1687;
        bool collides_1;
        bool _S1688;
        bool _S1689;
        bool _S1690;
        bool _S1691;
        bool _S1692;
        bool _S1693;
        bool _S1694;
        bool _S1695;
        bool _S1696;
        bool _S1697;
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
        if(_S1602)
        {
            if(replay_1)
            {
                viewed_2 = _S1556;
            }
            else
            {
                viewed_2 = false;
            }
            uint _S1698 = extractBits_0(_S1262, 15U, 3U);
            uint _S1699 = extractBits_0(_S1262, 18U, 3U);
            uint _S1700 = _slang_select(_S1555, _S1699,_S1698);
            float3  _S1701 = first_r_0->dir;
            bool refracted_10 = _S1700 == 1U;
            SampleBSDF _S1702 = SampleBSDF_x24init_0(_S1260, _S1260, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_5 = _S1702;
            if(_S1518)
            {
                _S1603 = !_S1508;
            }
            else
            {
                _S1603 = false;
            }
            Facets facets_9;
            BSDFMaterial material_32;
            if(_S1603)
            {
                ClosurePick_0 _S1703 = closuresPick_0((&ray_4)->unit_direction, (&surface_12)->smooth_n, (&surface_12)->closure_offset, (&surface_12)->closure_count, wavelength_16, (&surface_12)->random_state);
                bool _S1704 = (_S1703.total_4) > 0.0f;
                if(_S1704)
                {
                    material_32 = _S1703.material_25;
                    facets_9 = _S1703.facets_5;
                }
                else
                {
                    material_32 = material_31;
                    facets_9 = facets_8;
                }
                sky_pdf_4 = _S1703.total_4;
            }
            else
            {
                material_32 = material_31;
                sky_pdf_4 = 1.0f;
                facets_9 = facets_8;
            }
            if(viewed_2)
            {
                uint _S1705 = extractBits_0(_S1262, 22U, 1U);
                bool _S1706 = is_inside_8 != (_S1705 == 1U);
                if(_S1706)
                {
                    return _S1261;
                }
                bool _S1707 = _S1265 == 1U;
                if(_S1707)
                {
                    float3  _S1708 = (fcptHitPosition((_S1279)));
                    throughput_9 = _S1708;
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
                    BSDFMaterial _S1709 = material_32;
                    bool _S1710 = isTranslucent_0(&_S1709);
                    if(_S1710)
                    {
                        refracted_9 = _S1700 == 0U;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        float3  _S1711 = (&surface_12)->smooth_n;
                        float3  _S1712 = throughput_9 - (&ray_4)->origin;
                        float3  _S1713 = _slang_select(_S1707, _S1712,_S1701);
                        _S1604 = (dot_0(_S1711, _S1713) * _S1485) < 0.0f;
                    }
                    else
                    {
                        _S1604 = false;
                    }
                    refracted_9 = _S1604;
                }
                if(_S1707)
                {
                    float3  _S1714 = (&ray_4)->origin;
                    float _S1715 = (&surface_12)->geometry_offset;
                    float3  _S1716 = (&surface_12)->smooth_n;
                    float3  _S1717 = - (&surface_12)->smooth_n;
                    bool _S1718 = is_inside_8 != refracted_9;
                    float3  _S1719 = _slang_select(_S1718, _S1717,_S1716);
                    float3  _S1720 = throughput_9 - (_S1714 + make_float3 (_S1715) * _S1719);
                    float3  _S1721 = ((((_S1720)) * make_float3(rnorm3df(((_S1720)).x, ((_S1720)).y, ((_S1720)).z))));
                    f_15 = _S1721;
                }
                else
                {
                    f_15 = _S1701;
                }
                bool _S1722 = !_S1508;
                if(_S1722)
                {
                    bool _S1723 = wrongSide_0(is_inside_8, refracted_9, f_15, (&surface_12)->geometry_n);
                    _S1604 = _S1723;
                }
                else
                {
                    _S1604 = false;
                }
                if(_S1604)
                {
                    return _S1261;
                }
                float3  _S1724 = throughput_9;
                throughput_9 = f_15;
                b_9 = _S1700;
                wrong_side_0 = false;
                f_15 = _S1724;
            }
            else
            {
                bool _S1725 = !_S1555;
                if(_S1725)
                {
                    if(_S1518)
                    {
                        refracted_9 = !_S1508;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        _S1604 = !(sky_pdf_4 > 0.0f);
                    }
                    else
                    {
                        _S1604 = false;
                    }
                    if(_S1604)
                    {
                        if(replay_1)
                        {
                            return _S1261;
                        }
                        break;
                    }
                    SampleBSDF bsdf_sampled_0;
                    if(_S1508)
                    {
                        SampleBSDF _S1726 = (fcptSampleHair(((&surface_12)->hair), (material_32.albedo), (material_32.specular_tint), ((&ray_4)->unit_direction), ((&surface_12)->random_state)));
                        bsdf_sampled_0 = _S1726;
                    }
                    else
                    {
                        SampleBSDF _S1727 = sampleBSDF((&ray_4)->unit_direction, (&surface_12)->smooth_n, material_32, _S1515.x, _S1515.y, facets_9, (&surface_12)->random_state, _S1572);
                        bsdf_sampled_0 = _S1727;
                    }
                    if(_S1508)
                    {
                        _S1605 = !(((&bsdf_sampled_0)->pdf) > 0.0f);
                    }
                    else
                    {
                        _S1605 = false;
                    }
                    if(_S1605)
                    {
                        if(replay_1)
                        {
                            return _S1261;
                        }
                        break;
                    }
                    bool _S1728 = !_S1508;
                    if(_S1728)
                    {
                        bool _S1729 = wrongSide_0(is_inside_8, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, (&surface_12)->geometry_n);
                        wrong_side_0 = _S1729;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        _S1679 = (material_32.transmission) > 0.0f;
                    }
                    else
                    {
                        _S1679 = false;
                    }
                    if(_S1679)
                    {
                        _S1680 = (material_32.roughness) > 0.0f;
                    }
                    else
                    {
                        _S1680 = false;
                    }
                    if(_S1680)
                    {
                        float _S1730 = _S1515.x;
                        float _S1731 = _S1515.y;
                        Facets _S1732 = drawFacets((&bsdf_sampled_0)->unit_direction, (&surface_12)->geometry_n, material_32, (&bsdf_sampled_0)->random_state);
                        SampleBSDF _S1733 = sampleBSDF((&bsdf_sampled_0)->unit_direction, (&surface_12)->geometry_n, material_32, _S1730, _S1731, _S1732, (&bsdf_sampled_0)->random_state, _S1572);
                        (&bsdf_sampled_0)->unit_direction = _S1733.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S1733.refracted;
                        (&bsdf_sampled_0)->throughput = _S1733.throughput;
                        (&bsdf_sampled_0)->lobe = _S1733.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S1734 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, (&surface_12)->geometry_n)) * (&surface_12)->geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S1734;
                        }
                    }
                    if(_S1518)
                    {
                        _S1681 = _S1728;
                    }
                    else
                    {
                        _S1681 = false;
                    }
                    if(_S1681)
                    {
                        float3  _S1735 = (&bsdf_sampled_0)->throughput * make_float3 (sky_pdf_4);
                        (&bsdf_sampled_0)->throughput = _S1735;
                    }
                    uint _S1736 = (&bsdf_sampled_0)->lobe;
                    float3  _S1737 = (&bsdf_sampled_0)->unit_direction;
                    bool _S1738 = (&bsdf_sampled_0)->refracted;
                    lobe_5 = bsdf_sampled_0;
                    float _S1739 = (&bsdf_sampled_0)->pdf;
                    float _S1740 = _slang_select(wrong_side_0, 0.0f,_S1739);
                    (&lobe_5)->pdf = _S1740;
                    throughput_9 = _S1737;
                    b_9 = _S1736;
                    refracted_9 = _S1738;
                }
                else
                {
                    throughput_9 = _S1701;
                    b_9 = _S1700;
                    wrong_side_0 = false;
                    refracted_9 = refracted_10;
                }
                f_15 = reconnection_1;
            }
            if(viewed_2)
            {
                _S1604 = true;
            }
            else
            {
                _S1604 = _S1555;
            }
            float3  chain_throughput_3;
            if(_S1604)
            {
                if(_S1508)
                {
                    SampleBSDF _S1741 = (fcptConnectHair(((&surface_12)->hair), (material_32.albedo), (material_32.specular_tint), ((&ray_4)->unit_direction), (throughput_9)));
                    lobe_5 = _S1741;
                }
                else
                {
                    bool _S1742 = !_S1518;
                    if(_S1742)
                    {
                        _S1605 = true;
                    }
                    else
                    {
                        _S1605 = sky_pdf_4 > 0.0f;
                    }
                    if(_S1605)
                    {
                        float3  _S1743 = (&ray_4)->unit_direction;
                        float3  _S1744 = negate_0(_S1743);
                        float _S1745 = sign_0(_S1485);
                        float3  _S1746 = (&surface_12)->smooth_n * make_float3 (_S1745);
                        float _S1747 = dot_0(_S1746, throughput_9);
                        float _S1748 = material_32.roughness;
                        float _S1749 = _S1748 * _S1748;
                        AnisotropicFrame _S1750 = anisotropicFrame(material_32, _S1746);
                        SheenProfile _S1751 = sheenProfile(_S1744, _S1746, material_32);
                        CoatFrame _S1752 = coatFrame(material_32, _S1746);
                        float3  _S1753 = coatSeries(_S1752, material_32);
                        float3  _S1754 = reflectedHalf(_S1743, throughput_9);
                        bool _S1755 = b_9 == 1U;
                        if(_S1755)
                        {
                            float3  _S1756 = refractedHalf(_S1743, throughput_9, (&surface_12)->smooth_n, _S1515.x, _S1515.y);
                            throughput_10 = _S1756;
                        }
                        else
                        {
                            throughput_10 = _S1754;
                        }
                        Facets _S1757 = facets_9;
                        float3  _S1758 = facets_9.coat_h;
                        bool _S1759 = (dot_0(_S1758, _S1758)) > 0.0f;
                        float3  _S1760 = _slang_select(_S1759, _S1754,_S1260);
                        float _S1761 = _S1515.x;
                        float _S1762 = _S1515.y;
                        Weights _S1763 = lobeWeights(_S1743, _S1744, _S1746, facets_9.h, _S1757.coat_h, throughput_10, _S1760, _S1750, _S1751, _S1752, _S1753, material_32, _S1761, _S1762);
                        switch(b_9)
                        {
                        case 0U:
                            {
                                float _S1764 = diffusePDF(_S1747, (F32_abs((_S1485))), material_32, _S1763);
                                float3  _S1765 = diffuseBSDF(throughput_9, _S1746, material_32, _S1763);
                                spread_4 = _S1764;
                                throughput_11 = _S1765;
                                break;
                            }
                        case 1U:
                            {
                                float _S1766 = dot_0(throughput_9, throughput_10);
                                float _S1767 = vndfPDF(_S1744, throughput_10, _S1746, (F32_abs((_S1485))), _S1749, _S1750, _S1763.v_dot_h);
                                float _S1768 = refractPDF(_S1766, _S1767, _S1763, _S1761, _S1762);
                                float _S1769 = maskingG1(throughput_9, _S1746, -1.0f, _S1749, _S1750);
                                float3  _S1770 = refractBSDF(_S1769, material_32, _S1763);
                                spread_4 = _S1768;
                                throughput_11 = _S1770;
                                break;
                            }
                        case 4U:
                            {
                                float _S1771 = sheenVelvetPDF(_S1747, (F32_abs((_S1485))), _S1763);
                                float3  _S1772 = sheenVelvetBSDF(throughput_9, _S1744, _S1754, _S1746, material_32, _S1763);
                                spread_4 = _S1771;
                                throughput_11 = _S1772;
                                break;
                            }
                        case 5U:
                            {
                                float _S1773 = coatPDF(_S1744, _S1760, _S1752, _S1763);
                                float3  _S1774 = coatBSDF(_S1763);
                                spread_4 = _S1773;
                                throughput_11 = _S1774;
                                break;
                            }
                        case 6U:
                            {
                                ToonProfile _S1775 = toonProfile(_S1744, _S1746, material_32);
                                float _S1776 = toonPDF(throughput_9, _S1746, _S1775, _S1763);
                                float3  _S1777 = toonBSDF(throughput_9, _S1746, _S1775, _S1763);
                                spread_4 = _S1776;
                                throughput_11 = _S1777;
                                break;
                            }
                        default:
                            {
                                float _S1778 = vndfPDF(_S1744, throughput_10, _S1746, (F32_abs((_S1485))), _S1749, _S1750, _S1763.v_dot_h);
                                float _S1779 = reflectPDF(_S1778, _S1763);
                                float _S1780 = maskingG1(throughput_9, _S1746, 1.0f, _S1749, _S1750);
                                float3  _S1781 = reflectBSDF(_S1780, _S1763);
                                spread_4 = _S1779;
                                throughput_11 = _S1781;
                                break;
                            }
                        }
                        bool _S1782 = spread_4 > 0.0f;
                        if(_S1782)
                        {
                            if(_S1518)
                            {
                                float3  lobe_throughput_0 = throughput_11 * make_float3 (sky_pdf_4);
                                chain_throughput_3 = lobe_throughput_0;
                            }
                            else
                            {
                                chain_throughput_3 = throughput_11;
                            }
                            SampleBSDF _S1783 = SampleBSDF_x24init_0(throughput_9, chain_throughput_3, (&surface_12)->random_state, _S1755, b_9, spread_4);
                            lobe_5 = _S1783;
                        }
                    }
                }
            }
            bool _S1784 = b_9 == 0U;
            if(_S1784)
            {
                _S1605 = true;
            }
            else
            {
                _S1605 = b_9 == 4U;
            }
            if(_S1605)
            {
                _S1679 = true;
            }
            else
            {
                _S1679 = b_9 == 6U;
            }
            BSDFMaterial _S1785 = material_32;
            BSDFMaterial _S1786 = material_32;
            bool _S1787 = b_9 == 5U;
            float _S1788 = _slang_select(_S1787, _S1786.coat_roughness,_S1785.roughness);
            bool _S1789 = !_S1508;
            if(_S1789)
            {
                _S1680 = !_S1679;
            }
            else
            {
                _S1680 = false;
            }
            if(_S1680)
            {
                bool _S1790 = _S1788 == 0.0f;
                if(_S1790)
                {
                    _S1681 = true;
                }
                else
                {
                    bool _S1791 = b_9 == 1U;
                    if(_S1791)
                    {
                        _S1681 = (_S1515.x) == (_S1515.y);
                    }
                    else
                    {
                        _S1681 = false;
                    }
                }
            }
            else
            {
                _S1681 = false;
            }
            if(_S1789)
            {
                _S1682 = b_9 == 1U;
            }
            else
            {
                _S1682 = false;
            }
            if(_S1682)
            {
                straight_0 = (material_32.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_1)
            {
                _S1683 = _S1789;
            }
            else
            {
                _S1683 = false;
            }
            if(_S1683)
            {
                _S1684 = b_9 == 1U;
            }
            else
            {
                _S1684 = false;
            }
            if(_S1684)
            {
                _S1685 = (_S1515.x) == (_S1515.y);
            }
            else
            {
                _S1685 = false;
            }
            BSDFMaterial _S1792 = material_32;
            bool _S1793 = isTranslucent_0(&_S1792);
            if(_S1793)
            {
                _S1686 = _S1784;
            }
            else
            {
                _S1686 = false;
            }
            if(_S1686)
            {
                _S1687 = (dot_0(throughput_9, (&surface_12)->geometry_n)) < 0.0f;
            }
            else
            {
                _S1687 = false;
            }
            bool _S1794 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1794)
            {
                if(_S1679)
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
            bool _S1795 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1795)
            {
                if(_S1679)
                {
                    _S1688 = true;
                }
                else
                {
                    _S1688 = _S1788 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1688 = false;
            }
            bool _S1796 = _S1266 == 1U;
            if(_S1796)
            {
                _S1689 = true;
            }
            else
            {
                _S1689 = _S1266 == 2U;
            }
            bool _S1797 = environmentMapped_0();
            if(nee_3)
            {
                _S1690 = !_S1681;
            }
            else
            {
                _S1690 = false;
            }
            if(_S1690)
            {
                _S1691 = !wrong_side_0;
            }
            else
            {
                _S1691 = false;
            }
            if(_S1691)
            {
                _S1692 = ((&lobe_5)->pdf) > 0.0f;
            }
            else
            {
                _S1692 = false;
            }
            if(_S1692)
            {
                if(_S1555)
                {
                    _S1693 = collides_1;
                }
                else
                {
                    _S1693 = false;
                }
                if(_S1693)
                {
                    if(_S1689)
                    {
                        _S1694 = true;
                    }
                    else
                    {
                        if(_S1563)
                        {
                            _S1694 = _S1274;
                        }
                        else
                        {
                            _S1694 = false;
                        }
                        if(_S1694)
                        {
                            _S1695 = _S1797;
                        }
                        else
                        {
                            _S1695 = false;
                        }
                        _S1694 = _S1695;
                    }
                }
                else
                {
                    _S1694 = false;
                }
                if(_S1694)
                {
                    _S1695 = true;
                }
                else
                {
                    bool _S1798 = !_S1555;
                    if(_S1798)
                    {
                        uint _S1799 = (fcptMaxBounces());
                        _S1695 = b_7 < _S1799;
                    }
                    else
                    {
                        _S1695 = false;
                    }
                    if(_S1695)
                    {
                        bool _S1800 = !viewed_2;
                        if(_S1800)
                        {
                            _S1696 = true;
                        }
                        else
                        {
                            if(_S1688)
                            {
                                if(_S1689)
                                {
                                    _S1696 = true;
                                }
                                else
                                {
                                    bool _S1801 = _S1265 == 3U;
                                    if(_S1801)
                                    {
                                        _S1696 = _S1797;
                                    }
                                    else
                                    {
                                        _S1696 = false;
                                    }
                                }
                            }
                            else
                            {
                                _S1696 = false;
                            }
                        }
                    }
                    else
                    {
                        _S1696 = false;
                    }
                    _S1695 = _S1696;
                }
                _S1693 = _S1695;
            }
            else
            {
                _S1693 = false;
            }
            float _S1802 = (&lobe_5)->pdf;
            if(_S1518)
            {
                _S1694 = _S1789;
            }
            else
            {
                _S1694 = false;
            }
            if(_S1694)
            {
                _S1695 = _S1693;
            }
            else
            {
                _S1695 = false;
            }
            if(_S1695)
            {
                if(refracted_9)
                {
                    _S1696 = true;
                }
                else
                {
                    BSDFMaterial _S1803 = material_32;
                    bool _S1804 = isTranslucent_0(&_S1803);
                    if(_S1804)
                    {
                        _S1696 = _S1784;
                    }
                    else
                    {
                        _S1696 = false;
                    }
                    if(_S1696)
                    {
                        _S1697 = (dot_0((&surface_12)->smooth_n, throughput_9) * _S1485) < 0.0f;
                    }
                    else
                    {
                        _S1697 = false;
                    }
                    _S1696 = _S1697;
                }
                float _S1805 = closuresDensity_0((&ray_4)->unit_direction, throughput_9, (&surface_12)->smooth_n, (&surface_12)->closure_offset, (&surface_12)->closure_count, wavelength_16, _S1515.x, _S1515.y, _S1696, (&surface_12)->random_state);
                spread_4 = _S1805;
            }
            else
            {
                spread_4 = _S1802;
            }
            if(nee_3)
            {
                _S1696 = !_S1681;
            }
            else
            {
                _S1696 = false;
            }
            if(_S1696)
            {
                _S1697 = !wrong_side_0;
            }
            else
            {
                _S1697 = false;
            }
            bool _S1806;
            if(_S1697)
            {
                float3  _S1807 = (&surface_12)->smooth_n;
                float3  _S1808 = - (&surface_12)->smooth_n;
                float3  _S1809 = _slang_select(_S1687, _S1808,_S1807);
                float3  _S1810 = (&ray_4)->origin;
                float3  _S1811 = (&surface_12)->smooth_n;
                float3  _S1812 = _slang_select(_S1512, _S1260,_S1811);
                NEEVertex _S1813 = NEEVertex_x24init_0(false, spread_4, _S1810, _S1812, (&ray_4)->origin + make_float3 ((&surface_12)->geometry_offset) * _S1809);
                nee_vertex_2 = _S1813;
            }
            else
            {
                if(_S1508)
                {
                    passes_2 = true;
                }
                else
                {
                    passes_2 = b_9 != 1U;
                }
                if(passes_2)
                {
                    _S1806 = true;
                }
                else
                {
                    _S1806 = (_S1515.x) != (_S1515.y);
                }
                if(_S1806)
                {
                    (&nee_vertex_2)->none = true;
                }
            }
            if(_S1555)
            {
                bool _S1814 = !collides_1;
                if(_S1814)
                {
                    return _S1261;
                }
                bool _S1815 = _S1266 != 1U;
                if(_S1815)
                {
                    passes_2 = _S1266 != 2U;
                }
                else
                {
                    passes_2 = false;
                }
                if(passes_2)
                {
                    if(_S1563)
                    {
                        is_inside_7 = _S1274;
                    }
                    else
                    {
                        is_inside_7 = false;
                    }
                    if(is_inside_7)
                    {
                        float _S1816 = _slang_select(nee_3, spread_4,0.0f);
                        float _S1817 = escapeWeight_0(_S1816, _S1701);
                        density_16 = _S1817;
                    }
                    else
                    {
                        density_16 = 1.0f;
                    }
                    return Shift_x24init_0(throughput_7 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf)) * first_r_0->radiance * make_float3 (density_16) / make_float3 (first_r_0->jac), density_14 * (&lobe_5)->pdf / first_r_0->jac);
                }
                float3  _S1818 = throughput_7 * make_float3 ((&lobe_5)->pdf);
                float _S1819 = density_14 * (&lobe_5)->pdf;
                throughput_10 = _S1818;
                density_16 = _S1819;
            }
            else
            {
                throughput_10 = throughput_7;
                density_16 = density_14;
            }
            uint _S1820 = (fcptLayers((hit_2)));
            bool _S1821 = _S1820 > 1U;
            if(_S1821)
            {
                passes_2 = (b_9 == 1U) != passed_1;
            }
            else
            {
                passes_2 = false;
            }
            if(viewed_2)
            {
                _S1806 = passes_2;
            }
            else
            {
                _S1806 = false;
            }
            if(_S1806)
            {
                return _S1261;
            }
            bool _S1822;
            if(replay_1)
            {
                _S1822 = b_7 <= _S1278;
            }
            else
            {
                _S1822 = false;
            }
            bool _S1823;
            if(_S1822)
            {
                _S1823 = _S1484;
            }
            else
            {
                _S1823 = false;
            }
            bool _S1824;
            if(_S1823)
            {
                _S1824 = collides_1;
            }
            else
            {
                _S1824 = false;
            }
            bool _S1825;
            if(_S1824)
            {
                _S1825 = true;
            }
            else
            {
                if(viewed_2)
                {
                    _S1825 = !_S1688;
                }
                else
                {
                    _S1825 = false;
                }
            }
            if(_S1825)
            {
                return _S1261;
            }
            if(viewed_2)
            {
                float3  _S1826 = throughput_10 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf));
                float _S1827 = (&lobe_5)->pdf;
                throughput_11 = _S1826;
                density_17 = _S1827;
            }
            else
            {
                float3  _S1828 = throughput_10 * max_0((&lobe_5)->throughput, _S1260);
                throughput_11 = _S1828;
                density_17 = density_16;
            }
            bool _S1829;
            if(_S1527)
            {
                _S1829 = !_S1542;
            }
            else
            {
                _S1829 = false;
            }
            bool _S1830;
            if(_S1829)
            {
                _S1830 = _S1484;
            }
            else
            {
                _S1830 = false;
            }
            bool _S1831;
            if(_S1830)
            {
                _S1831 = collides_1;
            }
            else
            {
                _S1831 = false;
            }
            if(_S1831)
            {
                chain_2 = here_0;
                uint _S1832 = insertBits_0((&chain_2)->path, b_9, 18U, 3U);
                uint _S1833 = _slang_select(nee_3, 1U,0U);
                uint _S1834 = insertBits_0(_S1832, _S1833, 21U, 1U);
                (&chain_2)->path = _S1834;
                float _S1835 = (&chain_2)->jac * (&lobe_5)->pdf;
                (&chain_2)->jac = _S1835;
                (&chain_2)->dir = throughput_9;
                chain_throughput_3 = throughput_11;
            }
            else
            {
                chain_throughput_3 = chain_throughput_2;
            }
            Vertex _S1836 = Vertex_x24init_0(_S1688, b_9, (&lobe_5)->pdf, (F32_abs((dot_0((&surface_12)->geometry_n, throughput_9)))), is_inside_8);
            prev_2 = _S1836;
            bool _S1837 = b_9 == 1U;
            bool _S1838;
            if(_S1837)
            {
                _S1838 = (_S1515.x) == (_S1515.y);
            }
            else
            {
                _S1838 = false;
            }
            float sky_pdf_5 = _slang_select(_S1838, sky_pdf_3,spread_4);
            float _S1839 = _slang_select(_S1508, 0.0f,sky_pdf_5);
            float _S1840 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_5)->pdf))))), (3.14159274101257324f)));
            bool _S1841 = !_S1681;
            float _S1842 = _slang_select(_S1841, _S1840,0.0f);
            float _S1843 = spread_3 + _S1842;
            bool _S1844;
            if(refracted_9)
            {
                _S1844 = !_S1687;
            }
            else
            {
                _S1844 = false;
            }
            bool is_inside_9;
            if(_S1844)
            {
                bool _S1845 = !is_inside_8;
                is_inside_9 = _S1845;
            }
            else
            {
                is_inside_9 = is_inside_8;
            }
            FKSurface _S1846 = surface_12;
            bool _S1847 = boundsVolume_0(&_S1846);
            bool _S1848;
            if(_S1847)
            {
                _S1848 = !passes_2;
            }
            else
            {
                _S1848 = false;
            }
            if(_S1848)
            {
                FKSurface faced_2 = surface_12;
                float3  _S1849 = (&surface_12)->geometry_n;
                float3  _S1850 = - (&surface_12)->geometry_n;
                float3  _S1851 = _slang_select(turned_2, _S1850,_S1849);
                (&faced_2)->geometry_n = _S1851;
                FKMedium _S1852 = Medium_x24init_0(scatter_in_1, extinction_in_1, g_in_1);
                FKMedium _S1853 = (fcptOutsideMedium((hit_2)));
                FKSurface _S1854 = faced_2;
                FKMedium _S1855 = _S1852;
                FKMedium _S1856 = _S1853;
                MediumSides _S1857 = mediumSides_0(&_S1854, &_S1855, filling_3, (&ray_4)->unit_direction, &_S1856);
                bool _S1858 = ((dot_0(throughput_9, (&surface_12)->geometry_n)) > 0.0f) == ((dot_0((&surface_12)->geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S1859 = _slang_select(_S1858, _S1857.front.scatter,_S1857.behind.scatter);
                scatter_in_1 = _S1859;
                float3  _S1860 = scatter_in_1;
                float _S1861 = upsample(scatter_in_1, wavelength_16);
                float3  _S1862 = make_float3 (_S1861);
                float3  _S1863 = _slang_select(_S1550, _S1862,_S1860);
                scatter_in_1 = _S1863;
                float3  _S1864 = _slang_select(_S1858, _S1857.front.extinction,_S1857.behind.extinction);
                extinction_in_1 = _S1864;
                float3  _S1865 = extinction_in_1;
                float _S1866 = upsample(extinction_in_1, wavelength_16);
                float3  _S1867 = make_float3 (_S1866);
                float3  _S1868 = _slang_select(_S1550, _S1867,_S1865);
                extinction_in_1 = _S1868;
                float _S1869 = _slang_select(_S1858, _S1857.front.g,_S1857.behind.g);
                g_in_1 = _S1869;
                uint _S1870 = _S1857.fillings.x;
                uint _S1871 = _S1857.fillings.y;
                uint _S1872 = _slang_select(_S1858, _S1871,_S1870);
                bool _S1873 = (fcptVaryingUsed());
                uint _S1874 = _slang_select(_S1873, _S1872,4294967295U);
                filling_3 = _S1874;
            }
            (&ray_4)->unit_direction = throughput_9;
            bool _S1875 = !passes_2;
            if(_S1875)
            {
                float _S1876 = (&surface_12)->geometry_offset;
                float _S1877 = _slang_select(straight_0, 0.0f,_S1876);
                float3  _S1878 = (&surface_12)->smooth_n;
                float3  _S1879 = - (&surface_12)->smooth_n;
                bool _S1880 = is_inside_9 != _S1687;
                float3  _S1881 = _slang_select(_S1880, _S1879,_S1878);
                float3  _S1882 = (&ray_4)->origin + make_float3 (_S1877) * _S1881;
                (&ray_4)->origin = _S1882;
            }
            throughput_10 = throughput_11;
            chain_throughput_2 = chain_throughput_3;
            density_16 = density_17;
            viewed_2 = _S1685;
            sky_pdf_4 = _S1839;
            spread_4 = _S1843;
            reconnection_1 = f_15;
            is_inside_7 = is_inside_9;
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
            is_inside_7 = is_inside_8;
        }
        uint _S1883 = (fcptMaxBounces());
        bool _S1884 = b_7 >= _S1883;
        if(_S1884)
        {
            if(nee_3)
            {
                _S1603 = true;
            }
            else
            {
                _S1603 = !scatter_2;
            }
            if(_S1603)
            {
                refracted_9 = true;
            }
            else
            {
                uint _S1885 = (fcptMaxBounces());
                refracted_9 = b_7 > _S1885;
            }
            _S1603 = refracted_9;
        }
        else
        {
            _S1603 = false;
        }
        if(replay_1)
        {
            refracted_9 = _S1603;
        }
        else
        {
            refracted_9 = false;
        }
        if(refracted_9)
        {
            return _S1261;
        }
        if(_S1527)
        {
            if(collides_0)
            {
                float3  _S1886 = pathColor(throughput_10 * emission_1, spectral_weight_2, wavelength_16);
                Reservoir candidate_7 = chain_2;
                uint _S1887 = extractBits_0((&chain_2)->path, 10U, 2U);
                bool _S1888 = _S1887 == 1U;
                if(_S1888)
                {
                    float3  _S1889 = safeDivide(_S1886, chain_throughput_2);
                    (&candidate_7)->radiance = _S1889;
                }
                Reservoir _S1890 = withEnd(candidate_7, 2U, b_7, _S1886);
                offer(sel_2, _S1890, _S1886 * make_float3 (scale_3) / make_float3 (density_16));
            }
            if(collides_0)
            {
                _S1604 = true;
            }
            else
            {
                _S1604 = scatter_2;
            }
            if(_S1604)
            {
                float _S1891 = survivalProbability(abs_0(throughput_10), density_16);
                density_17 = _S1891;
            }
            else
            {
                density_17 = 1.0f;
            }
            if(_S1603)
            {
                _S1605 = true;
            }
            else
            {
                bool _S1892 = density_17 < 1.0f;
                if(_S1892)
                {
                    uint _S1893 = noiseAddress(first_r_0->seed, b_7);
                    Random _S1894 = draw(_S1893, 8U);
                    _S1605 = density_17 < (_S1894.value);
                }
                else
                {
                    _S1605 = false;
                }
            }
            if(_S1605)
            {
                break;
            }
            float _S1895 = density_16 * density_17;
            density_17 = _S1895;
        }
        else
        {
            density_17 = density_16;
        }
        uint _S1896 = layer_2 ^ 1U;
        uint _S1897 = _slang_select(passes_2, _S1896,0U);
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
            uint _S1898 = b_9 + 1U;
            b_7 = _S1898;
            layer_2 = _S1897;
            passed_1 = passes_2;
            passes_1 = false;
            raster_1 = _S1445;
            continue;
        }
        if(straight_0)
        {
            _S1604 = true;
        }
        else
        {
            _S1604 = _S1508;
        }
        if(_S1604)
        {
            _S1605 = true;
        }
        else
        {
            _S1605 = collides_0;
        }
        bool _S1899 = !_S1605;
        if(_S1899)
        {
            hit_2 = _S1573;
        }
        FKRay _S1900 = ray_4;
        float _S1901 = distance_3(reconnection_1, (&ray_4)->origin) * 1.0010000467300415f;
        if(replay_1)
        {
            wrong_side_0 = _S1556;
        }
        else
        {
            wrong_side_0 = false;
        }
        if(wrong_side_0)
        {
            _S1679 = _S1265 == 1U;
        }
        else
        {
            _S1679 = false;
        }
        float _S1902 = _slang_select(_S1679, _S1901,4.294967296e+09f);
        FKHit _S1903 = (fcptTraverseInstanceBVH((_S1900), (_S1453), (_S1902), (!_S1508), (hit_2), (viewed_2)));
        hit_2 = _S1903;
        if(replay_1)
        {
            _S1680 = _S1556;
        }
        else
        {
            _S1680 = false;
        }
        if(_S1680)
        {
            _S1681 = _S1265 == 1U;
        }
        else
        {
            _S1681 = false;
        }
        if(_S1681)
        {
            _S1682 = ((&hit_2)->instance_index) == (_S1279.instance_index);
        }
        else
        {
            _S1682 = false;
        }
        if(_S1682)
        {
            _S1683 = ((&hit_2)->triangle_index) == (_S1279.triangle_index);
        }
        else
        {
            _S1683 = false;
        }
        if(_S1683)
        {
            (&hit_2)->uv = _S1279.uv;
            float _S1904 = distance_3(reconnection_1, (&ray_4)->origin);
            (&hit_2)->distance = _S1904;
        }
        if(replay_1)
        {
            _S1684 = _S1556;
        }
        else
        {
            _S1684 = false;
        }
        if(_S1684)
        {
            _S1685 = _S1265 == 3U;
        }
        else
        {
            _S1685 = false;
        }
        if(_S1685)
        {
            _S1686 = ((&hit_2)->instance_index) != 4294967295U;
        }
        else
        {
            _S1686 = false;
        }
        if(_S1686)
        {
            return _S1261;
        }
        Reservoir _S1905 = chain_2;
        uint _S1906 = filling_3;
        for(;;)
        {
            bool _S1907 = (fcptVaryingUsed());
            if(_S1907)
            {
                _S1687 = _S1906 != 4294967295U;
            }
            else
            {
                _S1687 = false;
            }
            if(_S1687)
            {
                float _S1908 = (fcptMajorant((_S1906)));
                bool _S1909 = _S1908 > 0.0f;
                collides_1 = _S1909;
            }
            else
            {
                bool _S1910 = any_0(scatter_in_1 > make_float3 (0.0f));
                collides_1 = _S1910;
            }
            if(replay_1)
            {
                _S1688 = _S1556;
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
                _S1690 = collides_1;
            }
            else
            {
                _S1690 = false;
            }
            if(_S1690)
            {
                ended_0 = _S1261;
                sky_pdf_2 = sky_pdf_4;
                spread_1 = spread_4;
                width_3 = width_5;
                density_12 = density_17;
                throughput_9 = throughput_10;
                b_9 = b_7;
                _S1691 = true;
                break;
            }
            bool _S1911 = (&prev_2)->rough;
            if(_S1911)
            {
                _S1691 = !collides_1;
            }
            else
            {
                _S1691 = false;
            }
            (&prev_2)->rough = _S1691;
            uint _S1912 = first_r_0->seed;
            uint _S1913 = b_7 + 320U;
            bool _S1914 = b_7 == 4294967295U;
            uint _S1915 = _slang_select(_S1914, 384U,_S1913);
            uint _S1916 = stream(_S1912, _S1915);
            uint tracking_1 = _S1916;
            weight_3 = _S1448;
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
                    _S1312 = int(2);
                    break;
                }
                float _S1917 = (&hit_2)->distance;
                if(_S1687)
                {
                    float3  _S1918 = (&ray_4)->origin;
                    float3  _S1919 = (&ray_4)->unit_direction;
                    float _S1920 = (&hit_2)->distance;
                    bool _S1921 = b_9 == 4294967295U;
                    uint _S1922 = _slang_select(_S1921, 0U,b_9);
                    uint _S1923 = (&prev_2)->lobe;
                    uint _S1924 = _slang_select(_S1921, 3U,_S1923);
                    float _S1925 = (fcptTrackMedium((_S1906), (_S1918), (_S1919), (_S1920), (&tracking_1), (&weight_3), (&glowed_1), (&scatter_in_1), (&extinction_in_1), (&g_in_1), (_S1922), (_S1924), (_S1921)));
                    spread_2 = _S1925;
                }
                else
                {
                    if(collides_1)
                    {
                        uint _S1926 = noiseAddress(_S1912, b_9);
                        Random _S1927 = draw(_S1926, 10U);
                        float _S1928 = 3.0f * _S1927.value;
                        uint _S1929 = (U32_min((uint(_S1928)), (2U)));
                        float _S1930 = - (F32_log((1.0f - (_S1928 - float(_S1929))))) / *_slang_vector_get_element_ptr(&scatter_in_1, _S1929);
                        spread_2 = _S1930;
                    }
                    else
                    {
                        spread_2 = _S1917;
                    }
                }
                bool _S1931 = !(spread_2 < ((&hit_2)->distance));
                if(_S1931)
                {
                    _S1312 = int(2);
                    break;
                }
                fcptScattered((scatter_in_1), (extinction_in_1));
                if(_S1687)
                {
                    _S1692 = _S1527;
                }
                else
                {
                    _S1692 = false;
                }
                if(_S1692)
                {
                    uint _S1932 = b_9 + 1U;
                    uint _S1933 = (fcptMaxBounces());
                    _S1693 = _S1932 <= _S1933;
                }
                else
                {
                    _S1693 = false;
                }
                if(_S1693)
                {
                    float3  _S1934 = pathColor(throughput_11 * glowed_1, spectral_weight_2, wavelength_16);
                    float3  _S1935 = _S1934 / make_float3 (density_12);
                    float3  _S1936 = sel_2->glow + _S1935;
                    sel_2->glow = _S1936;
                }
                else
                {
                }
                glowed_1 = _S1260;
                uint b_10 = b_9 + 1U;
                uint _S1937 = (fcptMaxBounces());
                bool _S1938 = b_10 > _S1937;
                if(_S1938)
                {
                    _S1312 = int(1);
                    ended_0 = _S1261;
                    spread_2 = spread_1;
                    width_4 = width_3;
                    throughput_9 = throughput_11;
                    b_6 = b_10;
                    break;
                }
                float3  _S1939 = (&ray_4)->origin + make_float3 (spread_2) * (&ray_4)->unit_direction;
                (&ray_4)->origin = _S1939;
                bool _S1940 = !_S1687;
                if(_S1940)
                {
                    float3  _S1941 = flightWeight_0(scatter_in_1, extinction_in_1, spread_2, true);
                    float3  _S1942 = throughput_11 * _S1941;
                    throughput_9 = _S1942;
                }
                else
                {
                    if(_S1550)
                    {
                        float _S1943 = upsample(weight_3, wavelength_16);
                        float3  _S1944 = throughput_11 * make_float3 (_S1943);
                        throughput_9 = _S1944;
                    }
                    else
                    {
                        float3  _S1945 = throughput_11 * weight_3;
                        throughput_9 = _S1945;
                    }
                }
                uint _S1946 = stream(_S1912, b_10 + 320U);
                tracking_1 = _S1946;
                weight_3 = _S1448;
                float width_9 = width_3 + spread_1 * spread_2;
                float _S1947 = spread_1 + 3.14159274101257324f;
                if(_S1527)
                {
                    _S1694 = true;
                }
                else
                {
                    bool _S1948 = b_10 == _S1278;
                    if(_S1948)
                    {
                        _S1694 = _S1940;
                    }
                    else
                    {
                        _S1694 = false;
                    }
                }
                if(_S1694)
                {
                    float3  _S1949 = (&ray_4)->origin;
                    float3  _S1950 = (&ray_4)->unit_direction;
                    float3  _S1951 = (&ray_4)->unit_direction;
                    uint _S1952 = noiseAddress(_S1912, b_10);
                    float3  _S1953 = extinction_in_1;
                    float3  _S1954 = extinction_in_1;
                    uint2  _S1955 = make_uint2 (_S1906);
                    float3  _S1956 = (&ray_4)->unit_direction;
                    uint _S1957 = arrivalLobe_0(b_10, (&prev_2)->lobe);
                    FKHit _S1958 = _S1573;
                    ShadowContext _S1959 = ShadowContext_x24init_0(_S1953, _S1954, _S1955, _S1956, b_10, _S1957, false, spread_2, width_9, &_S1958, false);
                    ShadowContext _S1960 = _S1959;
                    TreeSample _S1961 = sampleLightTree_0(_S1949, _S1950, _S1951, 0.0f, true, _S1952, &_S1960);
                    float _S1962 = phaseHG_0(g_in_1, dot_0((&ray_4)->unit_direction, _S1961.dir));
                    uint _S1963 = (fcptMaxBounces());
                    bool _S1964 = b_10 < _S1963;
                    if(_S1964)
                    {
                        _S1695 = (_S1961.density) > 0.0f;
                    }
                    else
                    {
                        _S1695 = false;
                    }
                    float _S1965 = _slang_select(_S1695, _S1962,0.0f);
                    float3  _S1966 = throughput_9 * _S1961.radiance;
                    float _S1967 = powerHeuristic(_S1961.density, _S1965);
                    float3  _S1968 = pathColor(_S1966 * make_float3 (_S1962 * _S1967), spectral_weight_2, wavelength_16);
                    f_15 = _S1968;
                }
                else
                {
                    f_15 = _S1260;
                }
                if(replay_1)
                {
                    _S1695 = b_10 == _S1278;
                }
                else
                {
                    _S1695 = false;
                }
                if(_S1695)
                {
                    bool _S1969 = _S1265 == 2U;
                    if(_S1969)
                    {
                        float _S1970 = resamplingTarget(f_15);
                        _S1696 = _S1970 > 0.0f;
                    }
                    else
                    {
                        _S1696 = false;
                    }
                    if(_S1696)
                    {
                        Shift _S1971 = Shift_x24init_0(f_15, 1.0f);
                        _S1312 = int(1);
                        ended_0 = _S1971;
                        spread_2 = _S1947;
                        width_4 = width_9;
                        b_6 = b_10;
                        break;
                    }
                    _S1312 = int(1);
                    ended_0 = _S1261;
                    spread_2 = _S1947;
                    width_4 = width_9;
                    b_6 = b_10;
                    break;
                }
                if(replay_1)
                {
                    uint _S1972 = (fcptMaxBounces());
                    _S1696 = b_10 >= _S1972;
                }
                else
                {
                    _S1696 = false;
                }
                if(_S1696)
                {
                    _S1312 = int(1);
                    ended_0 = _S1261;
                    spread_2 = _S1947;
                    width_4 = width_9;
                    b_6 = b_10;
                    break;
                }
                if(_S1527)
                {
                    Reservoir candidate_8 = _S1905;
                    uint _S1973 = extractBits_0(_S1905.path, 24U, 8U);
                    uint _S1974 = insertBits_0(0U, _S1973, 24U, 8U);
                    uint _S1975 = extractBits_0(_S1905.path, 10U, 2U);
                    bool _S1976 = _S1975 == 1U;
                    if(_S1976)
                    {
                        float3  _S1977 = safeDivide(f_15, chain_throughput_2);
                        (&candidate_8)->radiance = _S1977;
                    }
                    else
                    {
                        uint _S1978 = insertBits_0(_S1974, b_10 + 1U, 5U, 5U);
                        uint _S1979 = insertBits_0(_S1978, 2U, 10U, 2U);
                        (&candidate_8)->path = _S1979;
                    }
                    Reservoir _S1980 = withEnd(candidate_8, 0U, b_10, f_15);
                    offer(sel_2, _S1980, f_15 * make_float3 (scale_3) / make_float3 (density_12));
                    float _S1981 = survivalProbability(abs_0(throughput_9), density_12);
                    uint _S1982 = (fcptMaxBounces());
                    bool _S1983 = b_10 >= _S1982;
                    if(_S1983)
                    {
                        _S1697 = true;
                    }
                    else
                    {
                        bool _S1984 = _S1981 < 1.0f;
                        if(_S1984)
                        {
                            uint _S1985 = noiseAddress(_S1912, b_10);
                            Random _S1986 = draw(_S1985, 8U);
                            _S1697 = _S1981 < (_S1986.value);
                        }
                        else
                        {
                            _S1697 = false;
                        }
                    }
                    if(_S1697)
                    {
                        _S1312 = int(1);
                        ended_0 = _S1261;
                        spread_2 = _S1947;
                        width_4 = width_9;
                        b_6 = b_10;
                        break;
                    }
                    float _S1987 = density_12 * _S1981;
                    density_12 = _S1987;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S1988 = noiseAddress(_S1912, b_10);
                float3  _S1989 = samplePhase_0(g_in_1, (&ray_4)->unit_direction, _S1988, &phase_pdf_1);
                (&ray_4)->unit_direction = _S1989;
                NEEVertex _S1990 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_4)->origin, _S1260, (&ray_4)->origin);
                nee_vertex_2 = _S1990;
                Vertex _S1991 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_7);
                prev_2 = _S1991;
                float _S1992 = (&prev_2)->pdf;
                FKRay _S1993 = ray_4;
                FKHit _S1994 = (fcptTraverseInstanceBVH((_S1993), (true), (4.294967296e+09f), (false), (_S1573), (false)));
                hit_2 = _S1994;
                b_9 = b_10;
                throughput_11 = throughput_9;
                spread_1 = _S1947;
                width_3 = width_9;
                sky_pdf_2 = _S1992;
            }
            if(_S1312 != int(2))
            {
                spread_1 = spread_2;
                width_3 = width_4;
                b_9 = b_6;
                _S1691 = true;
                break;
            }
            ended_0 = _S1261;
            throughput_9 = throughput_11;
            _S1691 = false;
            break;
        }
        if(_S1691)
        {
            return ended_0;
        }
        if(viewed_2)
        {
            _S1692 = b_9 == b_7;
        }
        else
        {
            _S1692 = false;
        }
        bool _S1995 = ((&hit_2)->instance_index) == 4294967295U;
        if(_S1995)
        {
            uint _S1996 = (fcptMaxBounces());
            bool _S1997 = b_9 >= _S1996;
            if(_S1997)
            {
                is_inside_7 = !straight_0;
            }
            else
            {
                is_inside_7 = false;
            }
            if(is_inside_7)
            {
                return _S1261;
            }
            Reservoir _S1998 = chain_2;
            FKRay _S1999 = ray_4;
            Vertex _S2000 = prev_2;
            NEEVertex _S2001 = nee_vertex_2;
            Shift _S2002 = escape_0(first_r_0, replay_1, _S1278, _S1265, _S1263, _S1266, scale_3, strata_2, &_S1998, chain_throughput_2, b_9, &_S1999, throughput_9, density_12, &_S2000, &_S2001, sky_pdf_2, spectral_weight_2, wavelength_16, sel_2);
            return _S2002;
        }
        FKHit _S2003 = hit_2;
        uint _S2004 = filling_3;
        float3  _S2005 = scatter_in_1;
        float3  _S2006 = extinction_in_1;
        float3  _S2007 = weight_3;
        float3  _S2008 = glowed_1;
        uint _S2009 = (fcptMaxBounces());
        bool _S2010 = b_9 >= _S2009;
        float3  _S2011 = _slang_select(_S2010, _S1260,_S2008);
        float3  _S2012 = (&ray_4)->origin + make_float3 (_S2003.distance) * (&ray_4)->unit_direction;
        (&ray_4)->origin = _S2012;
        bool _S2013 = (fcptVaryingUsed());
        if(_S2013)
        {
            _S1693 = _S2004 != 4294967295U;
        }
        else
        {
            _S1693 = false;
        }
        if(_S1693)
        {
            if(_S1527)
            {
                float3  _S2014 = pathColor(throughput_9 * _S2011, spectral_weight_2, wavelength_16);
                float3  _S2015 = _S2014 / make_float3 (density_12);
                float3  _S2016 = sel_2->glow + _S2015;
                sel_2->glow = _S2016;
            }
            else
            {
            }
            float3  _S2017 = throughput_9 * _S2007;
            throughput_11 = _S2017;
        }
        else
        {
            bool _S2018 = any_0(_S2006 > _S1260);
            if(_S2018)
            {
                float3  _S2019 = flightWeight_0(_S2005, _S2006, _S2003.distance, false);
                float3  _S2020 = throughput_9 * _S2019;
                throughput_11 = _S2020;
            }
            else
            {
                throughput_11 = throughput_9;
            }
        }
        float width_10 = width_3 + spread_1 * _S2003.distance;
        viewed_1 = _S1692;
        spread_3 = spread_1;
        width_5 = width_10;
        throughput_5 = throughput_11;
        density_13 = density_12;
        sky_pdf_3 = sky_pdf_2;
        uint _S1898 = b_9 + 1U;
        b_7 = _S1898;
        layer_2 = _S1897;
        passed_1 = passes_2;
        passes_1 = false;
        raster_1 = _S1445;
    }
    return _S1261;
}

static __device__ float lightPdf_1(float3  origin_7, float3  smooth_n_8, float3  start_4, uint j_2, float3  light_point_2)
{
    bool _S2021 = j_2 == 4294967295U;
    if(_S2021)
    {
        return 0.0f;
    }
    uint4  _S2022 = (fcptLightTrail((j_2)));
    uint2  _S2023 = uint2 {_S2022.x, _S2022.y};
    uint n_15 = 0U;
    uint2  trail_1 = _S2023;
    float probability_5 = 1.0f;
    for(;;)
    {
        uint4  _S2024 = (fcptLightNode((n_15)));
        if((_S2024.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S2025 = (fcptLightSecond((n_15)));
        uint _S2026 = n_15 + 1U;
        LightNode _S2027 = (fcptLightBounds((_S2026)));
        LightNode _S2028 = (fcptLightBounds((_S2025)));
        uint _S2029 = trail_1.x;
        uint _S2030 = _S2029 & 1U;
        float _S2031 = childShare(_S2027, _S2028, origin_7, smooth_n_8, _S2030);
        float probability_6 = probability_5 * _S2031;
        bool _S2032 = _S2030 == 1U;
        uint _S2033 = _slang_select(_S2032, _S2025,_S2026);
        uint _S2034 = trail_1.y;
        uint2  _S2035 = make_uint2 ((_S2029 >> 1U) | (_S2034 << 31U), _S2034 >> 1U);
        n_15 = _S2033;
        trail_1 = _S2035;
        probability_5 = probability_6;
    }
    bool _S2036 = (fcptSlotLeaf((n_15), (j_2)));
    bool _S2037 = !_S2036;
    bool _S2038;
    if(_S2037)
    {
        _S2038 = true;
    }
    else
    {
        LightNode _S2039 = (fcptLightBounds((n_15)));
        float _S2040 = importance(_S2039, origin_7, smooth_n_8);
        _S2038 = !(_S2040 > 0.0f);
    }
    if(_S2038)
    {
        _S2038 = true;
    }
    else
    {
        bool _S2041 = (dot_0(smooth_n_8, smooth_n_8)) > 0.0f;
        if(_S2041)
        {
            _S2038 = !((dot_0(smooth_n_8, light_point_2 - origin_7)) > 0.0f);
        }
        else
        {
            _S2038 = false;
        }
    }
    if(_S2038)
    {
        return 0.0f;
    }
    uint4  _S2042 = (fcptLightNode((n_15)));
    bool _S2043 = (fcptLampsUsed());
    if(_S2043)
    {
        _S2038 = (_S2042.x) == 2U;
    }
    else
    {
        _S2038 = false;
    }
    uint _S2044 = _S2042.w;
    bool _S2045 = (fcptLampsUsed());
    uint _S2046 = _slang_select(_S2045, _S2044,0U);
    bool _S2047;
    if(_S2038)
    {
        _S2047 = _S2046 == 0U;
    }
    else
    {
        _S2047 = false;
    }
    if(_S2047)
    {
        FKLight _S2048 = (fcptLight((_S2042.y)));
        float _S2049 = sphereDensity(_S2048.position, _S2048.variance, start_4);
        return probability_5 * _S2049;
    }
    bool _S2050 = !_S2038;
    uint triangle_index_4;
    if(_S2050)
    {
        uint _S2051 = (fcptTriangleOffset((_S2042.y)));
        uint _S2052 = _S2051 + _S2042.z;
        triangle_index_4 = _S2052;
    }
    else
    {
        triangle_index_4 = 4294967295U;
    }
    Matrix<float, 3, 3>  _S2053 = lightShape_0(_S2042, triangle_index_4, _S2046, start_4);
    float3  _S2054 = cross_0(_S2053.rows[int(1)] - _S2053.rows[int(0)], _S2053.rows[int(2)] - _S2053.rows[int(0)]);
    bool _S2055 = _S2046 == 1U;
    float _S2056 = _slang_select(_S2055, 8.0f,1.0f);
    bool _S2057 = _S2046 >= 2U;
    float _S2058 = _slang_select(_S2057, 6.28318548202514648f,_S2056);
    float _S2059 = solidAngle(probability_5, _S2054 * make_float3 (_S2058), light_point_2 - start_4);
    return _S2059;
}

static __device__ bool seedDomain_0(int2  p_7, uint seed_2, Domain * dom_0)
{
    bool _S2060 = (fcptStoredDomainInitial((p_7), (seed_2), (dom_0)));
    return _S2060;
}

__device__ uint noiseOrigin(uint2  p_8, uint k_16)
{
    uint _S2061 = ((p_8.x) >> 11U) | (((p_8.y) >> 11U) << 4U);
    uint _S2062 = 8192U + (k_16 >> 10U) + (_S2061 << 20U);
    uint _S2063 = (fkBlueNoiseSize());
    uint2  _S2064 = noiseOffset(_S2062, _S2063);
    uint2  _S2065 = (p_8 + _S2064) & make_uint2 (2047U);
    return ((_S2065.x) | ((_S2065.y) << 11U)) | ((k_16 & 1023U) << 22U);
}

__device__ uint wavelengthStratum(uint pixel_0, uint n_16)
{
    uint _S2066 = stream(pixel_0, 512U);
    return (_S2066 + n_16 * 2654435769U) >> 25U;
}

static __device__ bool beginPath_0(int2  p_9, uint pixel_1, uint k_17, Domain * dom_1, float scale_4, Reservoir * r_3, Domain * path_0, float3  * seen_1)
{
    Reservoir _S2067 = (Reservoir{});
    *r_3 = _S2067;
    uint2  _S2068 = make_uint2 ((uint)p_9.x, (uint)p_9.y);
    uint _S2069 = noiseOrigin(_S2068, k_17);
    r_3->seed = _S2069;
    uint _S2070 = insertBits_0(0U, 1U, 24U, 1U);
    uint _S2071 = wavelengthStratum(pixel_1, k_17);
    uint _S2072 = insertBits_0(_S2070, _S2071, 25U, 7U);
    r_3->path = _S2072;
    *path_0 = *dom_1;
    bool _S2073 = seedDomain_0(p_9, r_3->seed, path_0);
    if(_S2073)
    {
        return true;
    }
    float3  _S2074 = (fcptMissed((p_9), (*path_0), (scale_4)));
    float3  _S2075 = *seen_1 + _S2074;
    *seen_1 = _S2075;
    return false;
}

static __device__ float emissionWeight_1(NEEVertex * vertex_1, FKHit * hit_3, float3  light_point_3)
{
    bool _S2076 = vertex_1->none;
    if(_S2076)
    {
        return 1.0f;
    }
    uint _S2077 = (fcptLightSlot((*hit_3)));
    float _S2078 = lightPdf_1(vertex_1->origin, vertex_1->smooth_n, vertex_1->start, _S2077, light_point_3);
    float _S2079 = powerHeuristic(vertex_1->pdf, _S2078);
    return _S2079;
}

static __device__ Domain Domain_x24init_0(float3  x0_0, float3  x1_0, FKHit * hit_4, float width_11, float spread_5, float2  raster_2)
{
    Domain _S2080;
    (&_S2080)->x0 = x0_0;
    (&_S2080)->x1 = x1_0;
    (&_S2080)->hit = *hit_4;
    (&_S2080)->width = width_11;
    (&_S2080)->spread = spread_5;
    (&_S2080)->raster = raster_2;
    return _S2080;
}

static __device__ bool nextPath_0(Selection * sel_3, float scale_5, float3  seen_2, Reservoir * r_4, Domain * path_1)
{
    Reservoir _S2081 = (Reservoir{});
    *r_4 = _S2081;
    float3  _S2082 = make_float3 (0.0f);
    float2  _S2083 = make_float2 (0.0f);
    FKHit _S2084 = Hit_x24init_0(_S2083, 0U, 0U, 0U, 0.0f);
    Domain _S2085 = Domain_x24init_0(_S2082, _S2082, &_S2084, 0.0f, 0.0f, _S2083);
    *path_1 = _S2085;
    float3  color_5 = seen_2;
    float w_20 = 1.0f;
    for(;;)
    {
        uint _S2086 = (fcptSamples());
        float3  _S2087 = color_5 + sel_3->glow / make_float3 (float(_S2086));
        color_5 = _S2087;
        fcptStorePathColor((sel_3->random_state), (make_float4 ((color_5 + sel_3->color).x, (color_5 + sel_3->color).y, (color_5 + sel_3->color).z, w_20)));
        sel_3->color = _S2082;
        sel_3->glow = _S2082;
        color_5 = _S2082;
        uint _S2088 = (fcptTakeItem());
        sel_3->random_state = _S2088;
        bool _S2089 = (sel_3->random_state) == 4294967295U;
        if(_S2089)
        {
            return false;
        }
        uint2  _S2090 = (fcptRenderSize());
        uint _S2091 = _S2090.x;
        uint _S2092 = _S2091 * _S2090.y;
        uint _S2093 = sel_3->random_state % _S2092;
        uint _S2094 = _S2093 % _S2091;
        int _S2095 = int(_S2094);
        uint _S2096 = _S2093 / _S2091;
        int2  _S2097 = make_int2 (_S2095, int(_S2096));
        Domain dom_2 = _S2085;
        bool _S2098 = (fcptCurrentDomain((_S2097), (&dom_2)));
        float _S2099 = _slang_select(_S2098, 1.0f,0.0f);
        uint _S2100 = (fcptFrame());
        uint _S2101 = sel_3->random_state / _S2092;
        uint _S2102 = _S2100 + _S2101;
        bool _S2103 = _S2099 > 0.0f;
        bool _S2104;
        if(_S2103)
        {
            Domain _S2105 = dom_2;
            bool _S2106 = beginPath_0(_S2097, _S2093, _S2102, &_S2105, scale_5, r_4, path_1, &color_5);
            _S2104 = _S2106;
        }
        else
        {
            _S2104 = false;
        }
        if(_S2104)
        {
            return true;
        }
        w_20 = _S2099;
    }
}

static __device__ bool regenerating_0(bool sums_0)
{
    bool _S2107;
    if(sums_0)
    {
        bool _S2108 = (fcptRegenerates());
        _S2107 = _S2108;
    }
    else
    {
        _S2107 = false;
    }
    if(_S2107)
    {
        uint _S2109 = (fcptSamples());
        _S2107 = _S2109 == 1U;
    }
    else
    {
        _S2107 = false;
    }
    return _S2107;
}

static __device__ WaveState_0 noWave_0()
{
    WaveState_0 w_21;
    (&w_21)->stop_0 = 4294967295U;
    (&w_21)->resume_0 = false;
    (&w_21)->suspended_0 = false;
    return w_21;
}

static __device__ void wave_1(uint path_2, bool resume_1, uint stop_2)
{
    uint2  _S2110 = (fcptRenderSize());
    uint _S2111 = _S2110.x;
    uint _S2112 = path_2 % _S2111;
    int _S2113 = int(_S2112);
    uint _S2114 = path_2 / _S2111;
    int2  _S2115 = make_int2 (_S2113, int(_S2114));
    uint _S2116 = (fcptSamples());
    float _S2117 = 1.0f / float(_S2116);
    Selection _S2118 = (Selection{});
    Selection sel_4 = _S2118;
    (&sel_4)->sums = true;
    Reservoir _S2119 = (Reservoir{});
    Reservoir r_5 = _S2119;
    float3  _S2120 = make_float3 (0.0f);
    float2  _S2121 = make_float2 (0.0f);
    FKHit _S2122 = Hit_x24init_0(_S2121, 0U, 0U, 0U, 0.0f);
    Domain _S2123 = Domain_x24init_0(_S2120, _S2120, &_S2122, 0.0f, 0.0f, _S2121);
    Domain dom_3 = _S2123;
    WaveState_0 _S2124 = noWave_0();
    WaveState_0 wave_2 = _S2124;
    if(resume_1)
    {
        fcptWaveLoad((path_2), (&wave_2));
        (&sel_4)->color = (&wave_2)->color_0;
        (&sel_4)->glow = (&wave_2)->glow_0;
        (&r_5)->seed = (&wave_2)->seed_0;
        (&r_5)->path = (&wave_2)->rpath_0;
    }
    else
    {
        bool _S2125 = (fcptCurrentDomain((_S2115), (&dom_3)));
        bool _S2126 = !_S2125;
        if(_S2126)
        {
            fcptWaveSave((path_2), (wave_2), (4294967295U));
            return;
        }
        uint _S2127 = (fcptFrame());
        uint _S2128 = (fcptSamples());
        uint _S2129 = _S2127 * _S2128;
        uint2  _S2130 = make_uint2 ((uint)_S2115.x, (uint)_S2115.y);
        uint _S2131 = noiseOrigin(_S2130, _S2129);
        (&r_5)->seed = _S2131;
        uint _S2132 = insertBits_0(0U, 1U, 24U, 1U);
        uint _S2133 = wavelengthStratum(path_2, _S2129);
        uint _S2134 = insertBits_0(_S2132, _S2133, 25U, 7U);
        (&r_5)->path = _S2134;
        bool _S2135 = seedDomain_0(_S2115, (&r_5)->seed, &dom_3);
        bool _S2136 = !_S2135;
        if(_S2136)
        {
            float3  _S2137 = (fcptMissed((_S2115), (dom_3), (_S2117)));
            fcptAddColor((_S2115), (make_float4 (_S2137.x, _S2137.y, _S2137.z, 1.0f)));
            fcptWaveSave((path_2), (wave_2), (4294967295U));
            return;
        }
    }
    uint _S2138;
    if(resume_1)
    {
        _S2138 = (U32_max((stop_2), ((&wave_2)->b_1 + 1U)));
    }
    else
    {
        _S2138 = stop_2;
    }
    (&wave_2)->stop_0 = _S2138;
    (&wave_2)->resume_0 = resume_1;
    (&wave_2)->suspended_0 = false;
    Domain _S2139 = dom_3;
    Reservoir _S2140 = r_5;
    Shift _S2141 = walkPaths_0(&_S2139, &_S2140, false, _S2117, &sel_4, &wave_2);
    bool _S2142 = (&wave_2)->suspended_0;
    if(_S2142)
    {
        (&wave_2)->color_0 = (&sel_4)->color;
        (&wave_2)->glow_0 = (&sel_4)->glow;
        (&wave_2)->seed_0 = (&r_5)->seed;
        (&wave_2)->rpath_0 = (&r_5)->path;
        uint _S2143 = (fcptWaveKey(((&wave_2)->hit_1)));
        fcptWaveSave((path_2), (wave_2), (_S2143));
        return;
    }
    uint _S2144 = (fcptSamples());
    fcptAddColor((_S2115), (make_float4 (((&sel_4)->glow / make_float3 (float(_S2144)) + (&sel_4)->color).x, ((&sel_4)->glow / make_float3 (float(_S2144)) + (&sel_4)->color).y, ((&sel_4)->glow / make_float3 (float(_S2144)) + (&sel_4)->color).z, 1.0f)));
    fcptWaveSave((path_2), (wave_2), (4294967295U));
    return;
}

__device__ Reservoir finalize(Selection sel_5, float c_2)
{
    Reservoir r_6 = sel_5.r;
    float _S2145 = resamplingTarget((&r_6)->f);
    float _S2146 = sel_5.w_sum / _S2145;
    bool _S2147 = _S2145 > 0.0f;
    float _S2148 = _slang_select(_S2147, _S2146,0.0f);
    (&r_6)->w = _S2148;
    (&r_6)->c = c_2;
    return r_6;
}

static __device__ void restir_initial_regen_0(uint3  global_invocation_id_0)
{
    uint2  _S2149 = uint2 {global_invocation_id_0.x, global_invocation_id_0.y};
    int2  _S2150 = make_int2 ((int)_S2149.x, (int)_S2149.y);
    float3  _S2151 = make_float3 (0.0f);
    float2  _S2152 = make_float2 (0.0f);
    FKHit _S2153 = Hit_x24init_0(_S2152, 0U, 0U, 0U, 0.0f);
    Domain _S2154 = Domain_x24init_0(_S2151, _S2151, &_S2153, 0.0f, 0.0f, _S2152);
    Domain dom_4 = _S2154;
    uint _S2155 = global_invocation_id_0.x;
    uint2  _S2156 = (fcptRenderSize());
    uint _S2157 = _S2155 + _S2156.x * global_invocation_id_0.y;
    bool _S2158 = (fcptCurrentDomain((_S2150), (&dom_4)));
    bool _S2159 = !_S2158;
    if(_S2159)
    {
        Reservoir _S2160 = (Reservoir{});
        fcptStoreReservoirInitial((_S2150), (_S2160), ((&dom_4)->hit));
        fcptStorePathColor((_S2157), (make_float4 (0.0f)));
        return;
    }
    uint _S2161 = (fcptFrame());
    uint _S2162 = hash(_S2161);
    uint _S2163 = stream(_S2162, _S2157);
    Selection _S2164 = (Selection{});
    Selection initial_0 = _S2164;
    (&initial_0)->random_state = _S2157;
    (&initial_0)->sums = true;
    uint _S2165 = stream(_S2163, 0U);
    (&(&initial_0)->r)->seed = _S2165;
    FKHit _S2166 = (&dom_4)->hit;
    uint _S2167 = (fcptSamples());
    float _S2168 = 1.0f / float(_S2167);
    float3  seen_3 = _S2151;
    uint _S2169 = (fcptFrame());
    Domain _S2170 = dom_4;
    Reservoir r_7;
    Domain path_3;
    bool _S2171 = beginPath_0(_S2150, _S2157, _S2169, &_S2170, _S2168, &r_7, &path_3, &seen_3);
    bool _S2172;
    if(_S2171)
    {
        _S2172 = ((&(&initial_0)->r)->seed) == ((&r_7)->seed);
    }
    else
    {
        _S2172 = false;
    }
    FKHit hit_5;
    if(_S2172)
    {
        FKHit _S2173 = (&path_3)->hit;
        hit_5 = _S2173;
    }
    else
    {
        hit_5 = _S2166;
    }
    if(_S2171)
    {
        _S2172 = true;
    }
    else
    {
        bool _S2174 = nextPath_0(&initial_0, _S2168, seen_3, &r_7, &path_3);
        _S2172 = _S2174;
    }
    if(_S2172)
    {
        Shift _S2175 = (fcptWalkRegen((path_3), (r_7), (_S2168), (&initial_0)));
    }
    Reservoir _S2176 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S2150), (_S2176), (hit_5));
    return;
}

static __device__ Shift walkPaths_1(Domain * first_4, Reservoir * first_r_1, bool replay_2, float scale_6, Selection * sel_6, WaveState_0 * wave_3)
{
    float density_18;
    float spread_6;
    float width_12;
    float sky_pdf_6;
    float spread_7;
    float width_13;
    uint b_11;
    Domain dom_5 = *first_4;
    Reservoir r_8 = *first_r_1;
    float3  _S2177 = make_float3 (0.0f);
    Shift _S2178 = Shift_x24init_0(_S2177, 0.0f);
    uint _S2179 = extractBits_0((&r_8)->path, 0U, 5U);
    uint _S2180 = extractBits_0((&r_8)->path, 5U, 5U);
    uint _S2181 = extractBits_0((&r_8)->path, 10U, 2U);
    uint _S2182 = extractBits_0((&r_8)->path, 12U, 3U);
    bool is_inside_10;
    if(replay_2)
    {
        bool _S2183 = _S2182 == 4U;
        uint _S2184 = _slang_select(_S2183, 1U,0U);
        uint _S2185 = _S2179 + _S2184;
        uint _S2186 = (fcptMaxBounces());
        bool _S2187 = _S2182 == 1U;
        if(_S2187)
        {
            is_inside_10 = true;
        }
        else
        {
            is_inside_10 = _S2182 == 2U;
        }
        uint _S2188 = _slang_select(is_inside_10, 1U,0U);
        is_inside_10 = _S2185 > (_S2186 + _S2188);
    }
    else
    {
        is_inside_10 = false;
    }
    if(is_inside_10)
    {
        return _S2178;
    }
    uint _S2189 = _S2180 - 1U;
    bool _S2190 = _S2182 == 3U;
    uint _S2191 = _slang_select(_S2190, 1U,0U);
    uint _S2192 = _S2179 + _S2191;
    bool _S2193 = _S2181 == 0U;
    uint _S2194 = _slang_select(_S2193, _S2192,_S2189);
    FKHit _S2195 = (fcptReservoirHit((r_8)));
    FKRay ray_5;
    FKHit hit_6;
    float3  scatter_in_2;
    float3  weight_4;
    float3  glowed_2;
    float3  extinction_in_2;
    float g_in_2;
    uint filling_4;
    NEEVertex nee_vertex_3;
    Vertex prev_3;
    Reservoir chain_3;
    bool _S2196 = wave_3->resume_0;
    bool passed_2;
    bool passes_3;
    bool turned_3;
    float3  spectral_weight_3;
    float3  throughput_12;
    float3  chain_throughput_4;
    float3  reconnection_2;
    float wavelength_18;
    float sky_pdf_7;
    float spread_8;
    float density_19;
    float width_14;
    float threshold_2;
    uint strata_4;
    uint layer_3;
    if(_S2196)
    {
        ray_5 = wave_3->ray_0;
        hit_6 = wave_3->hit_1;
        float _S2197 = wave_3->spread_0;
        float _S2198 = wave_3->width_0;
        uint _S2199 = wave_3->layer_0;
        bool _S2200 = wave_3->passed_0;
        bool _S2201 = wave_3->passes_0;
        scatter_in_2 = wave_3->scatter_in_0;
        weight_4 = wave_3->weight_0;
        glowed_2 = wave_3->glowed_0;
        extinction_in_2 = wave_3->extinction_in_0;
        g_in_2 = wave_3->g_in_0;
        filling_4 = wave_3->filling_0;
        bool _S2202 = wave_3->turned_0;
        float3  _S2203 = wave_3->throughput_0;
        float _S2204 = wave_3->density_0;
        bool _S2205 = wave_3->is_inside_0;
        float _S2206 = wave_3->wavelength_0;
        float3  _S2207 = wave_3->spectral_weight_0;
        nee_vertex_3 = wave_3->nee_vertex_0;
        float _S2208 = wave_3->threshold_0;
        float3  _S2209 = wave_3->reconnection_0;
        prev_3 = wave_3->prev_0;
        float _S2210 = wave_3->sky_pdf_0;
        chain_3 = wave_3->chain_0;
        uint _S2211 = wave_3->strata_0;
        float3  _S2212 = wave_3->chain_throughput_0;
        spectral_weight_3 = _S2207;
        wavelength_18 = _S2206;
        sky_pdf_7 = _S2210;
        spread_8 = _S2197;
        density_19 = _S2204;
        throughput_12 = _S2203;
        is_inside_10 = _S2205;
        chain_throughput_4 = _S2212;
        strata_4 = _S2211;
        width_14 = _S2198;
        layer_3 = _S2199;
        passed_2 = _S2200;
        passes_3 = _S2201;
        turned_3 = _S2202;
        threshold_2 = _S2208;
        reconnection_2 = _S2209;
    }
    else
    {
        Domain _S2213 = dom_5;
        Reservoir _S2214 = r_8;
        float3  _S2215 = _S2213.x1 - _S2213.x0;
        float3  _S2216 = ((((_S2215)) * make_float3(rnorm3df(((_S2215)).x, ((_S2215)).y, ((_S2215)).z))));
        FKRay _S2217 = Ray_x24init_0(_S2213.x1, _S2216);
        ray_5 = _S2217;
        hit_6 = _S2213.hit;
        scatter_in_2 = _S2177;
        float3  _S2218 = make_float3 (1.0f);
        weight_4 = _S2218;
        glowed_2 = _S2177;
        extinction_in_2 = _S2177;
        g_in_2 = 0.0f;
        filling_4 = 4294967295U;
        float width_15 = _S2213.width + _S2213.spread * length_0(_S2215);
        NEEVertex _S2219 = NEEVertex_x24init_0(true, 0.0f, _S2177, _S2177, _S2177);
        nee_vertex_3 = _S2219;
        Vertex _S2220 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
        prev_3 = _S2220;
        Reservoir _S2221 = (Reservoir{});
        chain_3 = _S2221;
        (&chain_3)->seed = _S2214.seed;
        uint _S2222 = extractBits_0(_S2214.path, 24U, 8U);
        uint strata_5 = insertBits_0(0U, _S2222, 24U, 8U);
        (&chain_3)->path = strata_5;
        spectral_weight_3 = _S2218;
        wavelength_18 = 0.0f;
        sky_pdf_7 = 0.0f;
        spread_8 = _S2213.spread;
        density_19 = 1.0f;
        throughput_12 = _S2218;
        is_inside_10 = false;
        chain_throughput_4 = _S2177;
        strata_4 = strata_5;
        width_14 = width_15;
        layer_3 = 0U;
        passed_2 = false;
        passes_3 = false;
        turned_3 = false;
        threshold_2 = 0.0f;
        reconnection_2 = _S2177;
    }
    bool _S2223 = !wave_3->resume_0;
    bool viewed_3;
    bool path_done_0;
    bool passed_3;
    bool passes_4;
    bool turned_4;
    bool is_inside_11;
    bool viewed_4;
    bool path_done_1;
    float3  throughput_13;
    float3  spectral_weight_4;
    float spread_9;
    float width_16;
    uint camera_b_2;
    uint b_12;
    int _S2224;
    Shift ended_1;
    if(_S2223)
    {
        (&ray_5)->origin = (&dom_5)->x0;
        float _S2225 = length_0((&dom_5)->x1 - (&dom_5)->x0);
        (&hit_6)->distance = _S2225;
        FKMedium _S2226 = (fcptCameraMedium(((&ray_5)->unit_direction), ((&hit_6)->distance), (&filling_4)));
        uint _S2227 = filling_4;
        bool _S2228 = (fcptVaryingUsed());
        uint _S2229 = _slang_select(_S2228, _S2227,4294967295U);
        filling_4 = _S2229;
        scatter_in_2 = _S2226.scatter;
        extinction_in_2 = _S2226.extinction;
        g_in_2 = _S2226.g;
        Domain _S2230 = dom_5;
        Reservoir _S2231 = r_8;
        Reservoir _S2232 = chain_3;
        uint _S2233 = filling_4;
        for(;;)
        {
            bool _S2234 = (fcptVaryingUsed());
            if(_S2234)
            {
                viewed_3 = _S2233 != 4294967295U;
            }
            else
            {
                viewed_3 = false;
            }
            if(viewed_3)
            {
                float _S2235 = (fcptMajorant((_S2233)));
                bool _S2236 = _S2235 > 0.0f;
                path_done_0 = _S2236;
            }
            else
            {
                bool _S2237 = any_0(scatter_in_2 > make_float3 (0.0f));
                path_done_0 = _S2237;
            }
            if(replay_2)
            {
                passed_3 = 4294967295U == _S2194;
            }
            else
            {
                passed_3 = false;
            }
            if(passed_3)
            {
                passed_3 = _S2181 == 1U;
            }
            else
            {
                passed_3 = false;
            }
            if(passed_3)
            {
                passed_3 = path_done_0;
            }
            else
            {
                passed_3 = false;
            }
            if(passed_3)
            {
                ended_1 = _S2178;
                width_14 = _S2230.width;
                throughput_13 = throughput_12;
                camera_b_2 = 4294967295U;
                viewed_3 = true;
                break;
            }
            bool _S2238 = (&prev_3)->rough;
            if(_S2238)
            {
                passed_3 = !path_done_0;
            }
            else
            {
                passed_3 = false;
            }
            (&prev_3)->rough = passed_3;
            uint _S2239 = stream(_S2231.seed, 384U);
            uint tracking_2 = _S2239;
            float3  _S2240 = make_float3 (1.0f);
            weight_4 = _S2240;
            glowed_2 = _S2177;
            camera_b_2 = 4294967295U;
            width_14 = _S2230.width;
            for(;;)
            {
                if(((&hit_6)->instance_index) != 4294967295U)
                {
                }
                else
                {
                    _S2224 = int(1);
                    break;
                }
                float _S2241 = (&hit_6)->distance;
                if(viewed_3)
                {
                    float3  _S2242 = (&ray_5)->origin;
                    float3  _S2243 = (&ray_5)->unit_direction;
                    float _S2244 = (&hit_6)->distance;
                    bool _S2245 = camera_b_2 == 4294967295U;
                    uint _S2246 = _slang_select(_S2245, 0U,camera_b_2);
                    uint _S2247 = (&prev_3)->lobe;
                    uint _S2248 = _slang_select(_S2245, 3U,_S2247);
                    float _S2249 = (fcptTrackMedium((_S2233), (_S2242), (_S2243), (_S2244), (&tracking_2), (&weight_4), (&glowed_2), (&scatter_in_2), (&extinction_in_2), (&g_in_2), (_S2246), (_S2248), (_S2245)));
                    spread_9 = _S2249;
                }
                else
                {
                    if(path_done_0)
                    {
                        uint _S2250 = noiseAddress(_S2231.seed, camera_b_2);
                        Random _S2251 = draw(_S2250, 10U);
                        float _S2252 = 3.0f * _S2251.value;
                        uint _S2253 = (U32_min((uint(_S2252)), (2U)));
                        float _S2254 = - (F32_log((1.0f - (_S2252 - float(_S2253))))) / *_slang_vector_get_element_ptr(&scatter_in_2, _S2253);
                        spread_9 = _S2254;
                    }
                    else
                    {
                        spread_9 = _S2241;
                    }
                }
                bool _S2255 = !(spread_9 < ((&hit_6)->distance));
                if(_S2255)
                {
                    _S2224 = int(1);
                    break;
                }
                fcptScattered((scatter_in_2), (extinction_in_2));
                if(viewed_3)
                {
                    passed_3 = !replay_2;
                }
                else
                {
                    passed_3 = false;
                }
                if(passed_3)
                {
                    uint _S2256 = camera_b_2 + 1U;
                    uint _S2257 = (fcptMaxBounces());
                    passes_4 = _S2256 <= _S2257;
                }
                else
                {
                    passes_4 = false;
                }
                if(passes_4)
                {
                    float3  _S2258 = pathColor(throughput_12 * glowed_2, spectral_weight_3, wavelength_18);
                    float3  _S2259 = _S2258 / make_float3 (density_19);
                    float3  _S2260 = sel_6->glow + _S2259;
                    sel_6->glow = _S2260;
                }
                else
                {
                }
                glowed_2 = _S2177;
                uint b_13 = camera_b_2 + 1U;
                uint _S2261 = (fcptMaxBounces());
                bool _S2262 = b_13 > _S2261;
                if(_S2262)
                {
                    _S2224 = int(0);
                    ended_1 = _S2178;
                    spread_9 = spread_8;
                    width_16 = width_14;
                    throughput_13 = throughput_12;
                    b_12 = b_13;
                    break;
                }
                float3  _S2263 = (&ray_5)->origin + make_float3 (spread_9) * (&ray_5)->unit_direction;
                (&ray_5)->origin = _S2263;
                bool _S2264 = !viewed_3;
                if(_S2264)
                {
                    float3  _S2265 = flightWeight_0(scatter_in_2, extinction_in_2, spread_9, true);
                    float3  _S2266 = throughput_12 * _S2265;
                    throughput_13 = _S2266;
                }
                else
                {
                    bool _S2267 = wavelength_18 > 0.0f;
                    if(_S2267)
                    {
                        float _S2268 = upsample(weight_4, wavelength_18);
                        float3  _S2269 = throughput_12 * make_float3 (_S2268);
                        throughput_13 = _S2269;
                    }
                    else
                    {
                        float3  _S2270 = throughput_12 * weight_4;
                        throughput_13 = _S2270;
                    }
                }
                uint _S2271 = stream(_S2231.seed, b_13 + 320U);
                tracking_2 = _S2271;
                weight_4 = _S2240;
                float width_17 = width_14 + spread_8 * spread_9;
                float _S2272 = spread_8 + 3.14159274101257324f;
                bool _S2273 = !replay_2;
                if(_S2273)
                {
                    turned_4 = true;
                }
                else
                {
                    bool _S2274 = b_13 == _S2194;
                    if(_S2274)
                    {
                        turned_4 = _S2264;
                    }
                    else
                    {
                        turned_4 = false;
                    }
                }
                if(turned_4)
                {
                    float3  _S2275 = (&ray_5)->origin;
                    float3  _S2276 = (&ray_5)->unit_direction;
                    float3  _S2277 = (&ray_5)->unit_direction;
                    uint _S2278 = noiseAddress(_S2231.seed, b_13);
                    float3  _S2279 = extinction_in_2;
                    float3  _S2280 = extinction_in_2;
                    uint2  _S2281 = make_uint2 (_S2233);
                    float3  _S2282 = (&ray_5)->unit_direction;
                    uint _S2283 = arrivalLobe_0(b_13, (&prev_3)->lobe);
                    FKHit _S2284 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                    FKHit _S2285 = _S2284;
                    ShadowContext _S2286 = ShadowContext_x24init_0(_S2279, _S2280, _S2281, _S2282, b_13, _S2283, false, spread_9, width_17, &_S2285, false);
                    ShadowContext _S2287 = _S2286;
                    TreeSample _S2288 = sampleLightTree_0(_S2275, _S2276, _S2277, 0.0f, true, _S2278, &_S2287);
                    float _S2289 = phaseHG_0(g_in_2, dot_0((&ray_5)->unit_direction, _S2288.dir));
                    uint _S2290 = (fcptMaxBounces());
                    bool _S2291 = b_13 < _S2290;
                    if(_S2291)
                    {
                        is_inside_11 = (_S2288.density) > 0.0f;
                    }
                    else
                    {
                        is_inside_11 = false;
                    }
                    float _S2292 = _slang_select(is_inside_11, _S2289,0.0f);
                    float3  _S2293 = throughput_13 * _S2288.radiance;
                    float _S2294 = powerHeuristic(_S2288.density, _S2292);
                    float3  _S2295 = pathColor(_S2293 * make_float3 (_S2289 * _S2294), spectral_weight_3, wavelength_18);
                    spectral_weight_4 = _S2295;
                }
                else
                {
                    spectral_weight_4 = _S2177;
                }
                if(replay_2)
                {
                    is_inside_11 = b_13 == _S2194;
                }
                else
                {
                    is_inside_11 = false;
                }
                if(is_inside_11)
                {
                    bool _S2296 = _S2181 == 2U;
                    if(_S2296)
                    {
                        float _S2297 = resamplingTarget(spectral_weight_4);
                        viewed_3 = _S2297 > 0.0f;
                    }
                    else
                    {
                        viewed_3 = false;
                    }
                    if(viewed_3)
                    {
                        Shift _S2298 = Shift_x24init_0(spectral_weight_4, 1.0f);
                        _S2224 = int(0);
                        ended_1 = _S2298;
                        spread_9 = _S2272;
                        width_16 = width_17;
                        b_12 = b_13;
                        break;
                    }
                    _S2224 = int(0);
                    ended_1 = _S2178;
                    spread_9 = _S2272;
                    width_16 = width_17;
                    b_12 = b_13;
                    break;
                }
                if(replay_2)
                {
                    uint _S2299 = (fcptMaxBounces());
                    viewed_4 = b_13 >= _S2299;
                }
                else
                {
                    viewed_4 = false;
                }
                if(viewed_4)
                {
                    _S2224 = int(0);
                    ended_1 = _S2178;
                    spread_9 = _S2272;
                    width_16 = width_17;
                    b_12 = b_13;
                    break;
                }
                if(_S2273)
                {
                    Reservoir candidate_9 = _S2232;
                    uint _S2300 = extractBits_0(_S2232.path, 24U, 8U);
                    uint _S2301 = insertBits_0(0U, _S2300, 24U, 8U);
                    uint _S2302 = extractBits_0(_S2232.path, 10U, 2U);
                    bool _S2303 = _S2302 == 1U;
                    if(_S2303)
                    {
                        float3  _S2304 = safeDivide(spectral_weight_4, chain_throughput_4);
                        (&candidate_9)->radiance = _S2304;
                    }
                    else
                    {
                        uint _S2305 = insertBits_0(_S2301, b_13 + 1U, 5U, 5U);
                        uint _S2306 = insertBits_0(_S2305, 2U, 10U, 2U);
                        (&candidate_9)->path = _S2306;
                    }
                    Reservoir _S2307 = withEnd(candidate_9, 0U, b_13, spectral_weight_4);
                    offer(sel_6, _S2307, spectral_weight_4 * make_float3 (scale_6) / make_float3 (density_19));
                    float _S2308 = survivalProbability(abs_0(throughput_13), density_19);
                    uint _S2309 = (fcptMaxBounces());
                    bool _S2310 = b_13 >= _S2309;
                    if(_S2310)
                    {
                        path_done_1 = true;
                    }
                    else
                    {
                        bool _S2311 = _S2308 < 1.0f;
                        if(_S2311)
                        {
                            uint _S2312 = noiseAddress(_S2231.seed, b_13);
                            Random _S2313 = draw(_S2312, 8U);
                            path_done_1 = _S2308 < (_S2313.value);
                        }
                        else
                        {
                            path_done_1 = false;
                        }
                    }
                    if(path_done_1)
                    {
                        _S2224 = int(0);
                        ended_1 = _S2178;
                        spread_9 = _S2272;
                        width_16 = width_17;
                        b_12 = b_13;
                        break;
                    }
                    float _S2314 = density_19 * _S2308;
                    density_19 = _S2314;
                }
                else
                {
                }
                float phase_pdf_2 = 0.0f;
                uint _S2315 = noiseAddress(_S2231.seed, b_13);
                float3  _S2316 = samplePhase_0(g_in_2, (&ray_5)->unit_direction, _S2315, &phase_pdf_2);
                (&ray_5)->unit_direction = _S2316;
                NEEVertex _S2317 = NEEVertex_x24init_0(false, phase_pdf_2, (&ray_5)->origin, _S2177, (&ray_5)->origin);
                nee_vertex_3 = _S2317;
                Vertex _S2318 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_10);
                prev_3 = _S2318;
                float _S2319 = (&prev_3)->pdf;
                FKRay _S2320 = ray_5;
                FKHit _S2321 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S2322 = (fcptTraverseInstanceBVH((_S2320), (true), (4.294967296e+09f), (false), (_S2321), (false)));
                hit_6 = _S2322;
                camera_b_2 = b_13;
                throughput_12 = throughput_13;
                spread_8 = _S2272;
                width_14 = width_17;
                sky_pdf_7 = _S2319;
            }
            if(_S2224 != int(1))
            {
                spread_8 = spread_9;
                width_14 = width_16;
                camera_b_2 = b_12;
                viewed_3 = true;
                break;
            }
            ended_1 = _S2178;
            throughput_13 = throughput_12;
            viewed_3 = false;
            break;
        }
        if(viewed_3)
        {
            return ended_1;
        }
        bool _S2323 = camera_b_2 == 4294967295U;
        bool _S2324 = ((&hit_6)->instance_index) == 4294967295U;
        if(_S2324)
        {
            Reservoir _S2325 = r_8;
            Reservoir _S2326 = chain_3;
            FKRay _S2327 = ray_5;
            Vertex _S2328 = prev_3;
            NEEVertex _S2329 = nee_vertex_3;
            Shift _S2330 = escape_0(&_S2325, replay_2, _S2194, _S2181, _S2179, _S2182, scale_6, strata_4, &_S2326, chain_throughput_4, camera_b_2, &_S2327, throughput_13, density_19, &_S2328, &_S2329, sky_pdf_7, spectral_weight_3, wavelength_18, sel_6);
            return _S2330;
        }
        FKHit _S2331 = hit_6;
        uint _S2332 = filling_4;
        float3  _S2333 = scatter_in_2;
        float3  _S2334 = extinction_in_2;
        float3  _S2335 = weight_4;
        float3  _S2336 = glowed_2;
        float3  _S2337 = (&ray_5)->origin + make_float3 (_S2331.distance) * (&ray_5)->unit_direction;
        (&ray_5)->origin = _S2337;
        bool _S2338 = (fcptVaryingUsed());
        if(_S2338)
        {
            viewed_3 = _S2332 != 4294967295U;
        }
        else
        {
            viewed_3 = false;
        }
        if(viewed_3)
        {
            bool _S2339 = !replay_2;
            if(_S2339)
            {
                float3  _S2340 = pathColor(throughput_13 * _S2336, spectral_weight_3, wavelength_18);
                float3  _S2341 = _S2340 / make_float3 (density_19);
                float3  _S2342 = sel_6->glow + _S2341;
                sel_6->glow = _S2342;
            }
            else
            {
            }
            float3  _S2343 = throughput_13 * _S2335;
            throughput_13 = _S2343;
        }
        else
        {
            bool _S2344 = any_0(_S2334 > _S2177);
            if(_S2344)
            {
                float3  _S2345 = flightWeight_0(_S2333, _S2334, _S2331.distance, false);
                float3  _S2346 = throughput_13 * _S2345;
                throughput_13 = _S2346;
            }
            else
            {
            }
        }
        float width_18 = width_14 + spread_8 * _S2331.distance;
        viewed_3 = _S2323;
        width_14 = width_18;
    }
    else
    {
        camera_b_2 = 4294967295U;
        viewed_3 = true;
        throughput_13 = throughput_12;
    }
    float2  _S2347 = (&dom_5)->raster;
    bool _S2348 = wave_3->resume_0;
    float2  raster_3;
    if(_S2348)
    {
        bool _S2349 = wave_3->viewed_0;
        uint _S2350 = wave_3->camera_b_0;
        float2  _S2351 = wave_3->raster_0;
        camera_b_2 = _S2350;
        viewed_3 = _S2349;
        raster_3 = _S2351;
    }
    else
    {
        raster_3 = _S2347;
    }
    uint _S2352 = camera_b_2 + 1U;
    uint _S2353 = wave_3->b_1;
    bool _S2354 = wave_3->resume_0;
    uint _S2355 = _slang_select(_S2354, _S2353,_S2352);
    path_done_0 = false;
    b_12 = _S2355;
    for(;;)
    {
        float3  reconnection_3;
        float3  chain_throughput_5;
        float density_20;
        float wavelength_19;
        float threshold_3;
        float sky_pdf_8;
        uint b_14;
        uint layer_4;
        float2  raster_4;
        if(path_done_0)
        {
            if(replay_2)
            {
                passed_3 = true;
            }
            else
            {
                bool _S2356 = regenerating_0(sel_6->sums);
                passed_3 = !_S2356;
            }
            if(passed_3)
            {
                passes_4 = true;
            }
            else
            {
                bool _S2357 = nextPath_0(sel_6, scale_6, _S2177, &r_8, &dom_5);
                passes_4 = !_S2357;
            }
            if(passes_4)
            {
                break;
            }
            Domain _S2358 = dom_5;
            Reservoir _S2359 = r_8;
            float3  _S2360 = _S2358.x1 - _S2358.x0;
            float3  _S2361 = ((((_S2360)) * make_float3(rnorm3df(((_S2360)).x, ((_S2360)).y, ((_S2360)).z))));
            FKRay _S2362 = Ray_x24init_0(_S2358.x1, _S2361);
            ray_5 = _S2362;
            hit_6 = _S2358.hit;
            scatter_in_2 = _S2177;
            float3  _S2363 = make_float3 (1.0f);
            weight_4 = _S2363;
            glowed_2 = _S2177;
            extinction_in_2 = _S2177;
            g_in_2 = 0.0f;
            filling_4 = 4294967295U;
            float width_19 = _S2358.width + _S2358.spread * length_0(_S2360);
            NEEVertex _S2364 = NEEVertex_x24init_0(true, 0.0f, _S2177, _S2177, _S2177);
            nee_vertex_3 = _S2364;
            Vertex _S2365 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
            prev_3 = _S2365;
            Reservoir _S2366 = (Reservoir{});
            chain_3 = _S2366;
            (&chain_3)->seed = _S2359.seed;
            uint _S2367 = extractBits_0(_S2359.path, 24U, 8U);
            uint strata_6 = insertBits_0(0U, _S2367, 24U, 8U);
            (&chain_3)->path = strata_6;
            (&ray_5)->origin = (&dom_5)->x0;
            float _S2368 = length_0((&dom_5)->x1 - (&dom_5)->x0);
            (&hit_6)->distance = _S2368;
            Domain _S2369 = dom_5;
            FKHit _S2370 = hit_6;
            uint _S2371 = filling_4;
            float3  _S2372 = scatter_in_2;
            float3  _S2373 = extinction_in_2;
            float3  _S2374 = weight_4;
            float3  _S2375 = glowed_2;
            float3  _S2376 = (&ray_5)->origin + make_float3 (_S2370.distance) * (&ray_5)->unit_direction;
            (&ray_5)->origin = _S2376;
            bool _S2377 = (fcptVaryingUsed());
            if(_S2377)
            {
                turned_4 = _S2371 != 4294967295U;
            }
            else
            {
                turned_4 = false;
            }
            if(turned_4)
            {
                bool _S2378 = !replay_2;
                if(_S2378)
                {
                    float3  _S2379 = pathColor(_S2375, _S2363, 0.0f);
                    float3  _S2380 = sel_6->glow + _S2379;
                    sel_6->glow = _S2380;
                }
                else
                {
                }
                throughput_12 = _S2374;
            }
            else
            {
                bool _S2381 = any_0(_S2373 > _S2177);
                if(_S2381)
                {
                    float3  _S2382 = flightWeight_0(_S2372, _S2373, _S2370.distance, false);
                    throughput_12 = _S2382;
                }
                else
                {
                    throughput_12 = _S2363;
                }
            }
            float width_20 = _S2369.width + _S2358.spread * _S2370.distance;
            float2  _S2383 = (&dom_5)->raster;
            b_14 = 0U;
            spread_9 = _S2358.spread;
            width_16 = width_20;
            layer_4 = 0U;
            passed_3 = false;
            passes_4 = false;
            turned_4 = false;
            density_20 = 1.0f;
            is_inside_11 = false;
            wavelength_19 = 0.0f;
            spectral_weight_4 = _S2363;
            threshold_3 = 0.0f;
            reconnection_3 = _S2177;
            sky_pdf_8 = 0.0f;
            strata_4 = strata_6;
            chain_throughput_5 = _S2177;
            viewed_4 = true;
            raster_4 = _S2383;
            path_done_1 = false;
        }
        else
        {
            b_14 = b_12;
            spread_9 = spread_8;
            width_16 = width_14;
            layer_4 = layer_3;
            passed_3 = passed_2;
            passes_4 = passes_3;
            turned_4 = turned_3;
            throughput_12 = throughput_13;
            density_20 = density_19;
            is_inside_11 = is_inside_10;
            wavelength_19 = wavelength_18;
            spectral_weight_4 = spectral_weight_3;
            threshold_3 = threshold_2;
            reconnection_3 = reconnection_2;
            sky_pdf_8 = sky_pdf_7;
            chain_throughput_5 = chain_throughput_4;
            viewed_4 = viewed_3;
            raster_4 = raster_3;
            path_done_1 = path_done_0;
        }
        bool _S2384 = b_14 >= (wave_3->stop_0);
        if(_S2384)
        {
            wave_3->ray_0 = ray_5;
            wave_3->hit_1 = hit_6;
            wave_3->spread_0 = spread_9;
            wave_3->width_0 = width_16;
            wave_3->layer_0 = layer_4;
            wave_3->passed_0 = passed_3;
            wave_3->passes_0 = passes_4;
            wave_3->scatter_in_0 = scatter_in_2;
            wave_3->weight_0 = weight_4;
            wave_3->glowed_0 = glowed_2;
            wave_3->extinction_in_0 = extinction_in_2;
            wave_3->g_in_0 = g_in_2;
            wave_3->filling_0 = filling_4;
            wave_3->turned_0 = turned_4;
            wave_3->throughput_0 = throughput_12;
            wave_3->density_0 = density_20;
            wave_3->is_inside_0 = is_inside_11;
            wave_3->wavelength_0 = wavelength_19;
            wave_3->spectral_weight_0 = spectral_weight_4;
            wave_3->nee_vertex_0 = nee_vertex_3;
            wave_3->threshold_0 = threshold_3;
            wave_3->reconnection_0 = reconnection_3;
            wave_3->prev_0 = prev_3;
            wave_3->sky_pdf_0 = sky_pdf_8;
            wave_3->chain_0 = chain_3;
            wave_3->strata_0 = strata_4;
            wave_3->chain_throughput_0 = chain_throughput_5;
            wave_3->viewed_0 = viewed_4;
            wave_3->camera_b_0 = camera_b_2;
            wave_3->raster_0 = raster_4;
            wave_3->b_1 = b_14;
            wave_3->suspended_0 = true;
            return _S2178;
        }
        float2  _S2385 = make_float2 (-1.0f);
        bool _S2386 = (fcptLampsUsed());
        bool _S2387;
        if(_S2386)
        {
            _S2387 = ((&hit_6)->is_point_light) == 1U;
        }
        else
        {
            _S2387 = false;
        }
        bool _S2388;
        if(replay_2)
        {
            _S2388 = _S2181 == 1U;
        }
        else
        {
            _S2388 = false;
        }
        bool _S2389;
        if(_S2388)
        {
            _S2389 = b_14 == _S2180;
        }
        else
        {
            _S2389 = false;
        }
        bool _S2390;
        if(_S2389)
        {
            bool _S2391 = ((&hit_6)->instance_index) != (_S2195.instance_index);
            if(_S2391)
            {
                _S2390 = true;
            }
            else
            {
                _S2390 = ((&hit_6)->triangle_index) != (_S2195.triangle_index);
            }
        }
        else
        {
            _S2390 = false;
        }
        if(_S2390)
        {
            return _S2178;
        }
        float3  _S2392 = make_float3 (1.0f);
        FKMedium _S2393 = Medium_x24init_0(_S2177, _S2177, 0.0f);
        BSDFMaterial _S2394 = Material_x24init_0(_S2177, _S2177, 0.0f, 0.0f, 0.0f, 0.0f, _S2177, _S2392, 1.0f, _S2177, _S2177, 0.5f, 0.0f, 0.0f, _S2177, 0.0f, _S2177, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S2392, _S2177);
        FKMedium _S2395 = _S2393;
        FKSurface _S2396 = Surface_x24init_0(_S2177, _S2177, 0.0f, &_S2394, false, 0U, 1.0f, false, &_S2395, 4294967295U, _S2177, 0U, 0U);
        FKSurface surface_13 = _S2396;
        bool _S2397 = !_S2387;
        bool scatter_3;
        bool is_inside_12;
        float3  throughput_14;
        float3  front_n_1;
        float geometry_density_2;
        if(_S2397)
        {
            uint _S2398 = noiseAddress((&r_8)->seed, b_14);
            uint _S2399 = arrivalLobe_0(b_14, (&prev_3)->lobe);
            FKSurface _S2400 = (fcptSurfaceAtPath((hit_6), ((&ray_5)->origin), (_S2398), (width_16), (layer_4), (b_14), (_S2399), ((&ray_5)->unit_direction), (raster_4)));
            surface_13 = _S2400;
            float3  _S2401 = (&(&surface_13)->material)->emissive;
            float3  _S2402 = _slang_select(passed_3, _S2177,_S2401);
            (&(&surface_13)->material)->emissive = _S2402;
            uint _S2403 = noiseAddress((&r_8)->seed, b_14);
            Random _S2404 = draw(_S2403, 9U);
            FKSurface _S2405 = surface_13;
            FKSurface _S2406 = uncovered_0(&_S2405, _S2404.value);
            surface_13 = _S2406;
            float3  _S2407 = (&surface_13)->smooth_n;
            float _S2408 = facingSign((&(&surface_13)->material)->transmission, (&surface_13)->geometry_n, (&ray_5)->unit_direction);
            bool _S2409 = _S2408 < 0.0f;
            bool _S2410 = ((&(&surface_13)->material)->transmission) > 0.0f;
            if(_S2410)
            {
                bool _S2411 = arrivesBehind_0((&ray_5)->unit_direction, (&surface_13)->geometry_n);
                scatter_3 = _S2411;
            }
            else
            {
                scatter_3 = false;
            }
            FKSurface _S2412 = surface_13;
            FKSurface _S2413 = facingRay_0(&_S2412, (&ray_5)->unit_direction);
            surface_13 = _S2413;
            if(passed_3)
            {
                bool _S2414 = arrivesBehind_0((&ray_5)->unit_direction, (&surface_13)->geometry_n);
                is_inside_12 = _S2414;
            }
            else
            {
                is_inside_12 = scatter_3;
            }
            if(is_inside_12)
            {
                float _S2415 = (&hit_6)->distance;
                float3  _S2416 = (&(&surface_13)->material)->absorption;
                float _S2417 = upsample((&(&surface_13)->material)->absorption, wavelength_19);
                float3  _S2418 = make_float3 (_S2417);
                bool _S2419 = wavelength_19 > 0.0f;
                float3  _S2420 = _slang_select(_S2419, _S2418,_S2416);
                float3  _S2421 = beerLambert(_S2415, _S2420);
                float3  _S2422 = throughput_12 * _S2421;
                throughput_14 = _S2422;
            }
            else
            {
                throughput_14 = throughput_12;
            }
            bool _S2423 = !(&surface_13)->skip;
            float geometry_density_3 = (F32_abs((dot_0((&surface_13)->geometry_n, (&ray_5)->unit_direction)))) / ((&hit_6)->distance * (&hit_6)->distance);
            bool _S2424 = b_14 == _S2352;
            if(_S2424)
            {
                float _S2425 = 0.00251327408477664f / geometry_density_3;
                geometry_density_2 = _S2425;
            }
            else
            {
                geometry_density_2 = threshold_3;
            }
            float _S2426 = geometry_density_2;
            scatter_3 = _S2423;
            geometry_density_2 = geometry_density_3;
            threshold_2 = _S2426;
            front_n_1 = _S2407;
            turned_3 = _S2409;
        }
        else
        {
            scatter_3 = false;
            geometry_density_2 = 0.0f;
            threshold_2 = threshold_3;
            throughput_14 = throughput_12;
            front_n_1 = _S2177;
            turned_3 = turned_4;
            is_inside_12 = is_inside_11;
        }
        bool _S2427;
        if(scatter_3)
        {
            _S2427 = (&prev_3)->rough;
        }
        else
        {
            _S2427 = false;
        }
        bool _S2428;
        if(_S2427)
        {
            _S2428 = ((&prev_3)->pdf * geometry_density_2 * threshold_2) <= 1.0f;
        }
        else
        {
            _S2428 = false;
        }
        float _S2429 = dot_0((&surface_13)->smooth_n, - (&ray_5)->unit_direction);
        bool _S2430 = (fcptDispersionUsed());
        bool _S2431;
        if(_S2430)
        {
            _S2431 = wavelength_19 == 0.0f;
        }
        else
        {
            _S2431 = false;
        }
        bool _S2432;
        if(_S2431)
        {
            _S2432 = scatter_3;
        }
        else
        {
            _S2432 = false;
        }
        bool _S2433;
        if(_S2432)
        {
            bool _S2434 = dispersive((&surface_13)->material);
            _S2433 = _S2434;
        }
        else
        {
            _S2433 = false;
        }
        float3  throughput_15;
        if(_S2433)
        {
            uint _S2435 = stream((&r_8)->seed, 512U);
            Random _S2436 = pcg(_S2435);
            uint _S2437 = extractBits_0((&r_8)->path, 25U, 7U);
            float _S2438 = (float(_S2437) + _S2436.value) / 128.0f;
            uint _S2439 = extractBits_0((&r_8)->path, 24U, 1U);
            bool _S2440 = _S2439 == 1U;
            float _S2441 = _slang_select(_S2440, _S2438,_S2436.value);
            float2  _S2442 = sampleWavelength(_S2441);
            float wavelength_20 = _S2442.x;
            float3  _S2443 = wavelengthWeights(wavelength_20);
            float3  _S2444 = _S2443 / make_float3 (_S2442.y);
            float _S2445 = upsample(throughput_14, wavelength_20);
            float3  _S2446 = make_float3 (_S2445);
            float _S2447 = upsample(scatter_in_2, wavelength_20);
            float3  _S2448 = make_float3 (_S2447);
            scatter_in_2 = _S2448;
            float _S2449 = upsample(extinction_in_2, wavelength_20);
            float3  _S2450 = make_float3 (_S2449);
            extinction_in_2 = _S2450;
            wavelength_18 = wavelength_20;
            throughput_15 = _S2446;
            spectral_weight_3 = _S2444;
        }
        else
        {
            wavelength_18 = wavelength_19;
            throughput_15 = throughput_14;
            spectral_weight_3 = spectral_weight_4;
        }
        BSDFMaterial material_33 = pathMaterial((&surface_13)->material, wavelength_18);
        bool _S2451 = (fcptHairUsed());
        bool _S2452;
        if(_S2451)
        {
            _S2452 = (dot_0((&surface_13)->hair, (&surface_13)->hair)) > 0.0f;
        }
        else
        {
            _S2452 = false;
        }
        bool _S2453;
        if(_S2452)
        {
            _S2453 = true;
        }
        else
        {
            BSDFMaterial _S2454 = material_33;
            bool _S2455 = isTranslucent_0(&_S2454);
            _S2453 = _S2455;
        }
        bool _S2456;
        if(_S2453)
        {
            _S2456 = true;
        }
        else
        {
            bool _S2457 = (material_33.transmission) > 0.0f;
            if(_S2457)
            {
                uint _S2458 = (fcptLayers((hit_6)));
                _S2456 = _S2458 == 1U;
            }
            else
            {
                _S2456 = false;
            }
        }
        float2  _S2459 = wavelengthEta(material_33, _S2429, wavelength_18);
        Facets facets_10;
        if(_S2452)
        {
            Facets _S2460 = Facets_x24init_0(_S2177, _S2177);
            facets_10 = _S2460;
        }
        else
        {
            Facets _S2461 = drawFacets((&ray_5)->unit_direction, (&surface_13)->smooth_n, material_33, (&surface_13)->random_state);
            facets_10 = _S2461;
        }
        bool _S2462 = ((&surface_13)->closure_count) >= 2U;
        bool nee_4;
        if(scatter_3)
        {
            uint _S2463 = (fcptMaxBounces());
            nee_4 = b_14 <= _S2463;
        }
        else
        {
            nee_4 = false;
        }
        bool _S2464;
        if(nee_4)
        {
            _S2464 = _S2462;
        }
        else
        {
            _S2464 = false;
        }
        bool nee_5;
        if(_S2464)
        {
            bool _S2465 = closuresNEE((&surface_13)->closure_offset, (&surface_13)->closure_count, wavelength_18, _S2429, _S2459.x, _S2459.y);
            nee_5 = _S2465;
        }
        else
        {
            if(nee_4)
            {
                bool _S2466 = neeDecision(material_33, _S2429, _S2459.x, _S2459.y);
                nee_5 = _S2466;
            }
            else
            {
                nee_5 = nee_4;
            }
        }
        bool _S2467;
        if(passed_3)
        {
            _S2467 = true;
        }
        else
        {
            _S2467 = layer_4 != 0U;
        }
        bool nee_6;
        if(_S2467)
        {
            nee_6 = false;
        }
        else
        {
            nee_6 = nee_5;
        }
        float3  _S2468 = emitted_0(material_33.emissive, (&ray_5)->unit_direction, front_n_1);
        float3  emission_3;
        if(_S2387)
        {
            uint _S2469 = arrivalLobe_0(b_14, (&prev_3)->lobe);
            float3  _S2470 = (fcptCalculatePointLightContrib(((&hit_6)->instance_index), ((&ray_5)->unit_direction), (b_14), (_S2469), ((&hit_6)->distance)));
            emission_3 = _S2470;
        }
        else
        {
            emission_3 = _S2468;
        }
        bool _S2471 = !replay_2;
        bool _S2472;
        if(_S2471)
        {
            _S2472 = true;
        }
        else
        {
            _S2472 = b_14 >= _S2194;
        }
        bool _S2473;
        if(_S2472)
        {
            float _S2474 = rgb_to_greyscale(emission_3);
            _S2473 = _S2474 > 0.0f;
        }
        else
        {
            _S2473 = false;
        }
        float3  emission_4;
        if(_S2473)
        {
            NEEVertex _S2475 = nee_vertex_3;
            FKHit _S2476 = hit_6;
            float _S2477 = emissionWeight_1(&_S2475, &_S2476, (&ray_5)->origin);
            float3  emission_5 = emission_3 * make_float3 (_S2477);
            emission_4 = emission_5;
        }
        else
        {
            emission_4 = emission_3;
        }
        bool _S2478;
        if(replay_2)
        {
            _S2478 = _S2181 == 1U;
        }
        else
        {
            _S2478 = false;
        }
        bool _S2479;
        if(_S2478)
        {
            _S2479 = b_14 > _S2180;
        }
        else
        {
            _S2479 = false;
        }
        bool _S2480;
        if(_S2479)
        {
            _S2480 = b_14 == _S2179;
        }
        else
        {
            _S2480 = false;
        }
        bool _S2481;
        if(_S2480)
        {
            bool _S2482 = _S2182 == 1U;
            if(_S2482)
            {
                _S2481 = true;
            }
            else
            {
                _S2481 = _S2182 == 2U;
            }
        }
        else
        {
            _S2481 = false;
        }
        if(_S2481)
        {
            bool _S2483 = _S2387 != (_S2182 == 2U);
            if(_S2483)
            {
                return _S2178;
            }
            float3  _S2484 = pathColor(throughput_15 * emission_4, spectral_weight_3, wavelength_18);
            return Shift_x24init_0(_S2484 / make_float3 ((&r_8)->jac), density_20 / (&r_8)->jac);
        }
        uint _S2485 = extractBits_0((&chain_3)->path, 10U, 2U);
        bool _S2486 = _S2485 == 1U;
        Reservoir here_1 = chain_3;
        uint _S2487 = insertBits_0(strata_4, b_14, 5U, 5U);
        uint _S2488 = insertBits_0(_S2487, 1U, 10U, 2U);
        uint _S2489 = insertBits_0(_S2488, (&prev_3)->lobe, 15U, 3U);
        bool _S2490 = (&prev_3)->inside;
        uint _S2491 = _slang_select(_S2490, 1U,0U);
        uint _S2492 = insertBits_0(_S2489, _S2491, 22U, 1U);
        (&here_1)->path = _S2492;
        uint _S2493 = (&here_1)->path;
        bool _S2494 = wavelength_18 > 0.0f;
        uint _S2495 = _slang_select(_S2494, 1U,0U);
        uint _S2496 = insertBits_0(_S2493, _S2495, 23U, 1U);
        (&here_1)->path = _S2496;
        float _S2497 = (&prev_3)->pdf * geometry_density_2;
        (&here_1)->jac = _S2497;
        fcptWithReservoirHit((&here_1), (&hit_6));
        bool _S2498;
        if(replay_2)
        {
            _S2498 = _S2181 == 1U;
        }
        else
        {
            _S2498 = false;
        }
        bool _S2499;
        if(_S2498)
        {
            _S2499 = b_14 == _S2180;
        }
        else
        {
            _S2499 = false;
        }
        bool _S2500 = b_14 == _S2194;
        bool _S2501;
        if(_S2500)
        {
            bool _S2502 = !scatter_3;
            if(_S2502)
            {
                _S2501 = true;
            }
            else
            {
                bool _S2503 = _S2181 != 1U;
                if(_S2503)
                {
                    _S2501 = _S2181 != 3U;
                }
                else
                {
                    _S2501 = false;
                }
            }
        }
        else
        {
            _S2501 = false;
        }
        bool _S2504;
        if(_S2501)
        {
            _S2504 = _S2181 == 2U;
        }
        else
        {
            _S2504 = false;
        }
        bool _S2505;
        if(_S2504)
        {
            _S2505 = !_S2428;
        }
        else
        {
            _S2505 = false;
        }
        bool _S2506;
        if(_S2505)
        {
            _S2506 = _S2182 != 4U;
        }
        else
        {
            _S2506 = false;
        }
        bool _S2507 = _S2180 == _S2179;
        bool _S2508;
        if(_S2507)
        {
            _S2508 = _S2182 == 0U;
        }
        else
        {
            _S2508 = false;
        }
        bool _S2509;
        if(_S2508)
        {
            _S2509 = ((&hit_6)->instance_index) == (_S2195.instance_index);
        }
        else
        {
            _S2509 = false;
        }
        bool _S2510;
        if(_S2509)
        {
            _S2510 = ((&hit_6)->triangle_index) == (_S2195.triangle_index);
        }
        else
        {
            _S2510 = false;
        }
        bool _S2511;
        if(_S2510)
        {
            _S2511 = _S2428;
        }
        else
        {
            _S2511 = false;
        }
        bool _S2512 = _slang_select(_S2499, _S2511,_S2506);
        bool _S2513;
        if(nee_6)
        {
            _S2513 = _slang_select(replay_2, _S2512,scatter_3);
        }
        else
        {
            _S2513 = false;
        }
        TreeSample _S2514 = TreeSample_x24init_0(_S2177, _S2177, 0.0f, 0U);
        uint2  _S2515 = make_uint2 (0U);
        float2  _S2516 = make_float2 (0.0f);
        FKHit _S2517 = Hit_x24init_0(_S2516, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S2518 = _S2517;
        ShadowContext _S2519 = ShadowContext_x24init_0(_S2177, _S2177, _S2515, _S2177, 0U, 0U, false, 0.0f, 0.0f, &_S2518, false);
        bool _S2520;
        if(nee_6)
        {
            _S2520 = _S2472;
        }
        else
        {
            _S2520 = false;
        }
        ShadowContext context_6;
        if(_S2520)
        {
            uint _S2521 = arrivalLobe_0(b_14, (&prev_3)->lobe);
            FKMedium _S2522 = (fcptOutsideMedium((hit_6)));
            FKSurface _S2523 = surface_13;
            FKHit _S2524 = hit_6;
            FKMedium _S2525 = _S2522;
            ShadowContext _S2526 = shadowContext_0(&_S2523, turned_3, extinction_in_2, filling_4, (&ray_5)->unit_direction, b_14, _S2521, (&hit_6)->distance, width_16, &_S2524, _S2452, &_S2525);
            context_6 = _S2526;
        }
        else
        {
            context_6 = _S2519;
        }
        float3  lit_1;
        TreeSample light_5;
        if(_S2513)
        {
            float3  light_n_1 = (&surface_13)->smooth_n;
            float3  _S2527 = _slang_select(_S2452, _S2177,light_n_1);
            uint _S2528 = noiseAddress((&r_8)->seed, b_14);
            ShadowContext _S2529 = context_6;
            TreeSample _S2530 = sampleLightTree_0((&ray_5)->origin, _S2527, (&surface_13)->geometry_n, (&surface_13)->geometry_offset, _S2456, _S2528, &_S2529);
            bool _S2531 = any_0((_S2530.radiance) != _S2177);
            if(_S2531)
            {
                uint _S2532 = (fcptMaxBounces());
                bool _S2533 = b_14 < _S2532;
                if(_S2452)
                {
                    FKSurface _S2534 = surface_13;
                    TreeSample _S2535 = _S2530;
                    float3  _S2536 = hairLight_0(&_S2534, (&ray_5)->unit_direction, &_S2535, _S2533);
                    lit_1 = _S2536;
                }
                else
                {
                    if(_S2462)
                    {
                        TreeSample _S2537 = _S2530;
                        FKSurface _S2538 = surface_13;
                        float3  _S2539 = closuresLight_0((&ray_5)->unit_direction, &_S2537, &_S2538, wavelength_18, _S2459, _S2533);
                        lit_1 = _S2539;
                    }
                    else
                    {
                        float _S2540 = _S2459.x;
                        float _S2541 = _S2459.y;
                        TreeSample _S2542 = _S2530;
                        BSDFMaterial _S2543 = material_33;
                        Facets _S2544 = facets_10;
                        float3  _S2545 = lightBSDF_0((&ray_5)->unit_direction, &_S2542, (&surface_13)->smooth_n, (&surface_13)->geometry_n, &_S2543, _S2540, _S2541, _S2533, &_S2544);
                        lit_1 = _S2545;
                    }
                }
            }
            else
            {
                lit_1 = _S2177;
            }
            light_5 = _S2530;
        }
        else
        {
            light_5 = _S2514;
            lit_1 = _S2177;
        }
        bool _S2546;
        bool viewed_5;
        bool _S2547;
        bool refracted_11;
        bool _S2548;
        bool _S2549;
        float3  throughput_16;
        float density_21;
        if(_S2499)
        {
            bool _S2550 = !_S2428;
            if(_S2550)
            {
                return _S2178;
            }
            uint _S2551 = extractBits_0((&r_8)->path, 23U, 1U);
            bool _S2552 = _S2494 != (_S2551 == 1U);
            if(_S2552)
            {
                return _S2178;
            }
            float3  throughput_17 = throughput_15 * make_float3 (geometry_density_2);
            float density_22 = density_20 * geometry_density_2;
            if(_S2507)
            {
                _S2546 = _S2182 == 1U;
            }
            else
            {
                _S2546 = false;
            }
            if(_S2546)
            {
                float3  _S2553 = pathColor(throughput_17 * emission_4, spectral_weight_3, wavelength_18);
                return Shift_x24init_0(_S2553 / make_float3 ((&r_8)->jac), density_22 / (&r_8)->jac);
            }
            if(_S2507)
            {
                viewed_5 = _S2182 == 0U;
            }
            else
            {
                viewed_5 = false;
            }
            if(viewed_5)
            {
                bool _S2554 = !nee_6;
                if(_S2554)
                {
                    is_inside_10 = true;
                }
                else
                {
                    float _S2555 = rgb_to_greyscale(light_5.radiance);
                    is_inside_10 = !(_S2555 > 0.0f);
                }
                if(is_inside_10)
                {
                    return _S2178;
                }
                float3  _S2556 = pathColor(throughput_17 * lit_1, spectral_weight_3, wavelength_18);
                return Shift_x24init_0(_S2556 / make_float3 ((&r_8)->jac), density_22 / (&r_8)->jac);
            }
            if(_S2507)
            {
                _S2547 = _S2182 == 4U;
            }
            else
            {
                _S2547 = false;
            }
            if(_S2547)
            {
                bool _S2557 = !nee_6;
                if(_S2557)
                {
                    return _S2178;
                }
                if(_S2452)
                {
                    Facets _S2558 = drawFacets((&ray_5)->unit_direction, (&surface_13)->smooth_n, material_33, (&surface_13)->random_state);
                    facets_10 = _S2558;
                }
                if(_S2462)
                {
                    float _S2559 = _S2459.x;
                    float _S2560 = _S2459.y;
                    float _S2561 = environmentPdf_0((&r_8)->dir);
                    float3  _S2562 = closuresSky_0((&ray_5)->unit_direction, (&r_8)->dir, (&surface_13)->smooth_n, (&surface_13)->geometry_n, (&surface_13)->closure_offset, (&surface_13)->closure_count, wavelength_18, _S2559, _S2560, is_inside_12, (&surface_13)->random_state, _S2561, b_14 + 1U);
                    float3  _S2563 = pathColor(throughput_17 * (_S2562 * (&r_8)->radiance), spectral_weight_3, wavelength_18);
                    return Shift_x24init_0(_S2563 / make_float3 ((&r_8)->jac), density_22 / (&r_8)->jac);
                }
                bool _S2564 = (fcptWorldReadsPath());
                if(_S2564)
                {
                    float _S2565 = environmentPdf_0((&r_8)->dir);
                    FKSurface _S2566 = surface_13;
                    BSDFMaterial _S2567 = material_33;
                    Facets _S2568 = facets_10;
                    FixedArray<float3 , 6>  terms_8;
                    FixedArray<float, 6>  pdfs_10;
                    float3  _S2569 = skyLobes_0((&ray_5)->unit_direction, (&r_8)->dir, &_S2566, &_S2567, _S2459, is_inside_12, &_S2568, _S2565, &terms_8, &pdfs_10);
                    uint _S2570 = b_14 + 1U;
                    FixedArray<float3 , 6>  _S2571 = terms_8;
                    FixedArray<float, 6>  _S2572 = pdfs_10;
                    float3  _S2573 = skyColor_0((&r_8)->dir, &_S2571, &_S2572, _S2570);
                    float3  _S2574 = pathColor(throughput_17 * (_S2573 * (&r_8)->radiance), spectral_weight_3, wavelength_18);
                    return Shift_x24init_0(_S2574 / make_float3 ((&r_8)->jac), density_22 / (&r_8)->jac);
                }
                float _S2575 = environmentPdf_0((&r_8)->dir);
                float3  _S2576 = skyBSDF((&ray_5)->unit_direction, (&r_8)->dir, surface_13, material_33, _S2459, is_inside_12, facets_10, _S2575);
                float3  _S2577 = pathColor(throughput_17 * _S2576 * (&r_8)->radiance, spectral_weight_3, wavelength_18);
                return Shift_x24init_0(_S2577 / make_float3 ((&r_8)->jac), density_22 / (&r_8)->jac);
            }
            uint _S2578 = extractBits_0((&r_8)->path, 21U, 1U);
            bool _S2579 = nee_6 != (_S2578 == 1U);
            if(_S2579)
            {
                return _S2178;
            }
            throughput_16 = throughput_17;
            density_21 = density_22;
        }
        else
        {
            if(replay_2)
            {
                _S2546 = _S2500;
            }
            else
            {
                _S2546 = false;
            }
            if(_S2546)
            {
                bool _S2580 = !scatter_3;
                if(_S2580)
                {
                    viewed_5 = true;
                }
                else
                {
                    bool _S2581 = _S2181 != 1U;
                    if(_S2581)
                    {
                        viewed_5 = _S2181 != 3U;
                    }
                    else
                    {
                        viewed_5 = false;
                    }
                }
            }
            else
            {
                viewed_5 = false;
            }
            if(viewed_5)
            {
                bool _S2582 = _S2181 == 2U;
                if(_S2582)
                {
                    is_inside_10 = nee_6;
                }
                else
                {
                    is_inside_10 = false;
                }
                if(is_inside_10)
                {
                    is_inside_10 = !_S2428;
                }
                else
                {
                    is_inside_10 = false;
                }
                if(is_inside_10)
                {
                    is_inside_10 = _S2182 == 4U;
                }
                else
                {
                    is_inside_10 = false;
                }
                if(is_inside_10)
                {
                    if(_S2452)
                    {
                        return _S2178;
                    }
                    uint _S2583 = noiseAddress((&r_8)->seed, b_14);
                    FKRay _S2584 = ray_5;
                    FKSurface _S2585 = surface_13;
                    Facets _S2586 = facets_10;
                    ShadowContext _S2587 = context_6;
                    SkySample _S2588 = sampleSky_0(&_S2584, &_S2585, wavelength_18, _S2459, is_inside_12, _S2583, &_S2586, &_S2587);
                    float3  _S2589 = pathColor(throughput_15 * _S2588.color, spectral_weight_3, wavelength_18);
                    return Shift_x24init_0(_S2589, 1.0f);
                }
                if(_S2582)
                {
                    is_inside_10 = nee_6;
                }
                else
                {
                    is_inside_10 = false;
                }
                if(is_inside_10)
                {
                    is_inside_10 = !_S2428;
                }
                else
                {
                    is_inside_10 = false;
                }
                if(is_inside_10)
                {
                    float _S2590 = rgb_to_greyscale(light_5.radiance);
                    bool _S2591 = !(_S2590 > 0.0f);
                    if(_S2591)
                    {
                        return _S2178;
                    }
                    float3  _S2592 = pathColor(throughput_15 * lit_1, spectral_weight_3, wavelength_18);
                    return Shift_x24init_0(_S2592, 1.0f);
                }
                if(_S2193)
                {
                    is_inside_10 = _S2182 == 2U;
                }
                else
                {
                    is_inside_10 = false;
                }
                if(is_inside_10)
                {
                    is_inside_10 = _S2387;
                }
                else
                {
                    is_inside_10 = false;
                }
                if(is_inside_10)
                {
                    float3  _S2593 = pathColor(throughput_15 * emission_4, spectral_weight_3, wavelength_18);
                    return Shift_x24init_0(_S2593, 1.0f);
                }
                if(_S2193)
                {
                    is_inside_10 = _S2182 == 1U;
                }
                else
                {
                    is_inside_10 = false;
                }
                if(is_inside_10)
                {
                    is_inside_10 = scatter_3;
                }
                else
                {
                    is_inside_10 = false;
                }
                if(is_inside_10)
                {
                    is_inside_10 = !_S2428;
                }
                else
                {
                    is_inside_10 = false;
                }
                if(is_inside_10)
                {
                    float3  _S2594 = pathColor(throughput_15 * emission_4, spectral_weight_3, wavelength_18);
                    return Shift_x24init_0(_S2594, 1.0f);
                }
                return _S2178;
            }
            else
            {
                if(_S2471)
                {
                    _S2547 = scatter_3;
                }
                else
                {
                    _S2547 = false;
                }
                if(_S2547)
                {
                    bool _S2595 = b_14 > 0U;
                    if(_S2595)
                    {
                        Reservoir candidate_10 = chain_3;
                        if(_S2486)
                        {
                            float3  _S2596 = safeDivide(throughput_15 * emission_4, chain_throughput_5);
                            (&candidate_10)->radiance = _S2596;
                        }
                        else
                        {
                            if(_S2428)
                            {
                                candidate_10 = here_1;
                            }
                        }
                        float3  _S2597 = pathColor(throughput_15 * emission_4, spectral_weight_3, wavelength_18);
                        Reservoir _S2598 = withEnd(candidate_10, 1U, b_14, _S2597);
                        offer(sel_6, _S2598, _S2597 * make_float3 (scale_6) / make_float3 (density_20));
                    }
                    else
                    {
                        float3  _S2599 = pathColor(throughput_15 * emission_4, spectral_weight_3, wavelength_18);
                        float3  _S2600 = sel_6->glow + _S2599;
                        sel_6->glow = _S2600;
                    }
                    if(nee_6)
                    {
                        float3  _S2601 = pathColor(throughput_15 * lit_1, spectral_weight_3, wavelength_18);
                        Reservoir candidate_11 = chain_3;
                        if(_S2486)
                        {
                            float3  _S2602 = safeDivide(_S2601, chain_throughput_5);
                            (&candidate_11)->radiance = _S2602;
                        }
                        else
                        {
                            if(_S2428)
                            {
                                candidate_11 = here_1;
                                uint _S2603 = insertBits_0((&candidate_11)->path, 1U, 21U, 1U);
                                (&candidate_11)->path = _S2603;
                                (&candidate_11)->dir = light_5.dir;
                                (&candidate_11)->radiance = light_5.radiance;
                            }
                            else
                            {
                                uint _S2604 = insertBits_0(strata_4, b_14 + 1U, 5U, 5U);
                                uint _S2605 = insertBits_0(_S2604, 2U, 10U, 2U);
                                (&candidate_11)->path = _S2605;
                            }
                        }
                        Reservoir _S2606 = withEnd(candidate_11, 0U, b_14, _S2601);
                        offer(sel_6, _S2606, _S2601 * make_float3 (scale_6) / make_float3 (density_20));
                    }
                    if(nee_6)
                    {
                        refracted_11 = !_S2452;
                    }
                    else
                    {
                        refracted_11 = false;
                    }
                    if(refracted_11)
                    {
                        bool _S2607 = environmentMapped_0();
                        _S2548 = _S2607;
                    }
                    else
                    {
                        _S2548 = false;
                    }
                    if(_S2548)
                    {
                        uint _S2608 = (fcptMaxBounces());
                        _S2549 = b_14 < _S2608;
                    }
                    else
                    {
                        _S2549 = false;
                    }
                    if(_S2549)
                    {
                        uint _S2609 = noiseAddress((&r_8)->seed, b_14);
                        FKRay _S2610 = ray_5;
                        FKSurface _S2611 = surface_13;
                        Facets _S2612 = facets_10;
                        ShadowContext _S2613 = context_6;
                        SkySample _S2614 = sampleSky_0(&_S2610, &_S2611, wavelength_18, _S2459, is_inside_12, _S2609, &_S2612, &_S2613);
                        float3  _S2615 = pathColor(throughput_15 * _S2614.color, spectral_weight_3, wavelength_18);
                        Reservoir candidate_12 = chain_3;
                        if(_S2486)
                        {
                            float3  _S2616 = safeDivide(_S2615, chain_throughput_5);
                            (&candidate_12)->radiance = _S2616;
                        }
                        else
                        {
                            if(_S2428)
                            {
                                candidate_12 = here_1;
                                uint _S2617 = insertBits_0((&candidate_12)->path, 1U, 21U, 1U);
                                (&candidate_12)->path = _S2617;
                                (&candidate_12)->dir = _S2614.dir;
                                (&candidate_12)->radiance = _S2614.radiance;
                            }
                            else
                            {
                                uint _S2618 = insertBits_0(strata_4, b_14 + 1U, 5U, 5U);
                                uint _S2619 = insertBits_0(_S2618, 2U, 10U, 2U);
                                (&candidate_12)->path = _S2619;
                            }
                        }
                        Reservoir _S2620 = withEnd(candidate_12, 4U, b_14, _S2615);
                        offer(sel_6, _S2620, _S2615 * make_float3 (scale_6) / make_float3 (density_20));
                    }
                }
            }
            throughput_16 = throughput_15;
            density_21 = density_20;
        }
        if(scatter_3)
        {
            uint _S2621 = (fcptMaxBounces());
            _S2546 = b_14 <= _S2621;
        }
        else
        {
            _S2546 = false;
        }
        bool wrong_side_1;
        bool _S2622;
        bool _S2623;
        bool _S2624;
        bool _S2625;
        bool straight_1;
        bool _S2626;
        bool _S2627;
        bool _S2628;
        bool _S2629;
        bool _S2630;
        bool collides_2;
        bool _S2631;
        bool _S2632;
        bool _S2633;
        bool _S2634;
        bool _S2635;
        bool _S2636;
        bool _S2637;
        bool _S2638;
        bool _S2639;
        bool _S2640;
        bool passes_5;
        bool is_inside_13;
        float3  reconnection_4;
        float3  throughput_18;
        float3  throughput_19;
        float3  throughput_20;
        float3  chain_throughput_6;
        float sky_pdf_9;
        float spread_10;
        float density_23;
        float density_24;
        uint b_15;
        if(_S2546)
        {
            if(replay_2)
            {
                viewed_5 = _S2500;
            }
            else
            {
                viewed_5 = false;
            }
            uint _S2641 = extractBits_0((&r_8)->path, 15U, 3U);
            uint _S2642 = extractBits_0((&r_8)->path, 18U, 3U);
            uint _S2643 = _slang_select(_S2499, _S2642,_S2641);
            float3  _S2644 = (&r_8)->dir;
            bool refracted_12 = _S2643 == 1U;
            SampleBSDF _S2645 = SampleBSDF_x24init_0(_S2177, _S2177, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_6 = _S2645;
            if(_S2462)
            {
                _S2547 = !_S2452;
            }
            else
            {
                _S2547 = false;
            }
            Facets facets_11;
            BSDFMaterial material_34;
            if(_S2547)
            {
                ClosurePick_0 _S2646 = closuresPick_0((&ray_5)->unit_direction, (&surface_13)->smooth_n, (&surface_13)->closure_offset, (&surface_13)->closure_count, wavelength_18, (&surface_13)->random_state);
                bool _S2647 = (_S2646.total_4) > 0.0f;
                if(_S2647)
                {
                    material_34 = _S2646.material_25;
                    facets_11 = _S2646.facets_5;
                }
                else
                {
                    material_34 = material_33;
                    facets_11 = facets_10;
                }
                sky_pdf_9 = _S2646.total_4;
            }
            else
            {
                material_34 = material_33;
                sky_pdf_9 = 1.0f;
                facets_11 = facets_10;
            }
            if(viewed_5)
            {
                uint _S2648 = extractBits_0((&r_8)->path, 22U, 1U);
                bool _S2649 = is_inside_12 != (_S2648 == 1U);
                if(_S2649)
                {
                    return _S2178;
                }
                bool _S2650 = _S2181 == 1U;
                if(_S2650)
                {
                    float3  _S2651 = (fcptHitPosition((_S2195)));
                    reconnection_4 = _S2651;
                }
                else
                {
                    reconnection_4 = reconnection_3;
                }
                if(refracted_12)
                {
                    refracted_11 = true;
                }
                else
                {
                    BSDFMaterial _S2652 = material_34;
                    bool _S2653 = isTranslucent_0(&_S2652);
                    if(_S2653)
                    {
                        refracted_11 = _S2643 == 0U;
                    }
                    else
                    {
                        refracted_11 = false;
                    }
                    if(refracted_11)
                    {
                        float3  _S2654 = (&surface_13)->smooth_n;
                        float3  _S2655 = (&r_8)->dir;
                        float3  _S2656 = reconnection_4 - (&ray_5)->origin;
                        float3  _S2657 = _slang_select(_S2650, _S2656,_S2655);
                        _S2548 = (dot_0(_S2654, _S2657) * _S2429) < 0.0f;
                    }
                    else
                    {
                        _S2548 = false;
                    }
                    refracted_11 = _S2548;
                }
                if(_S2650)
                {
                    float3  _S2658 = (&ray_5)->origin;
                    float _S2659 = (&surface_13)->geometry_offset;
                    float3  _S2660 = (&surface_13)->smooth_n;
                    float3  _S2661 = - (&surface_13)->smooth_n;
                    bool _S2662 = is_inside_12 != refracted_11;
                    float3  _S2663 = _slang_select(_S2662, _S2661,_S2660);
                    float3  _S2664 = reconnection_4 - (_S2658 + make_float3 (_S2659) * _S2663);
                    float3  _S2665 = ((((_S2664)) * make_float3(rnorm3df(((_S2664)).x, ((_S2664)).y, ((_S2664)).z))));
                    throughput_18 = _S2665;
                }
                else
                {
                    throughput_18 = _S2644;
                }
                bool _S2666 = !_S2452;
                if(_S2666)
                {
                    bool _S2667 = wrongSide_0(is_inside_12, refracted_11, throughput_18, (&surface_13)->geometry_n);
                    _S2548 = _S2667;
                }
                else
                {
                    _S2548 = false;
                }
                if(_S2548)
                {
                    return _S2178;
                }
                float3  _S2668 = reconnection_4;
                reconnection_4 = throughput_18;
                b_15 = _S2643;
                wrong_side_1 = false;
                throughput_18 = _S2668;
            }
            else
            {
                bool _S2669 = !_S2499;
                if(_S2669)
                {
                    if(_S2462)
                    {
                        refracted_11 = !_S2452;
                    }
                    else
                    {
                        refracted_11 = false;
                    }
                    if(refracted_11)
                    {
                        _S2548 = !(sky_pdf_9 > 0.0f);
                    }
                    else
                    {
                        _S2548 = false;
                    }
                    if(_S2548)
                    {
                        if(replay_2)
                        {
                            return _S2178;
                        }
                        b_15 = b_14;
                        path_done_0 = true;
                        viewed_3 = viewed_4;
                        spread_8 = spread_9;
                        width_14 = width_16;
                        layer_3 = layer_4;
                        passed_2 = passed_3;
                        passes_3 = passes_4;
                        throughput_13 = throughput_16;
                        density_19 = density_21;
                        is_inside_10 = is_inside_12;
                        reconnection_2 = reconnection_3;
                        sky_pdf_7 = sky_pdf_8;
                        chain_throughput_4 = chain_throughput_5;
                        uint _S2670 = b_15 + 1U;
                        raster_3 = _S2385;
                        b_12 = _S2670;
                        continue;
                    }
                    SampleBSDF bsdf_sampled_1;
                    if(_S2452)
                    {
                        SampleBSDF _S2671 = (fcptSampleHair(((&surface_13)->hair), (material_34.albedo), (material_34.specular_tint), ((&ray_5)->unit_direction), ((&surface_13)->random_state)));
                        bsdf_sampled_1 = _S2671;
                    }
                    else
                    {
                        SampleBSDF _S2672 = sampleBSDF((&ray_5)->unit_direction, (&surface_13)->smooth_n, material_34, _S2459.x, _S2459.y, facets_11, (&surface_13)->random_state, _S2516);
                        bsdf_sampled_1 = _S2672;
                    }
                    if(_S2452)
                    {
                        _S2549 = !(((&bsdf_sampled_1)->pdf) > 0.0f);
                    }
                    else
                    {
                        _S2549 = false;
                    }
                    if(_S2549)
                    {
                        if(replay_2)
                        {
                            return _S2178;
                        }
                        b_15 = b_14;
                        path_done_0 = true;
                        viewed_3 = viewed_4;
                        spread_8 = spread_9;
                        width_14 = width_16;
                        layer_3 = layer_4;
                        passed_2 = passed_3;
                        passes_3 = passes_4;
                        throughput_13 = throughput_16;
                        density_19 = density_21;
                        is_inside_10 = is_inside_12;
                        reconnection_2 = reconnection_3;
                        sky_pdf_7 = sky_pdf_8;
                        chain_throughput_4 = chain_throughput_5;
                        uint _S2670 = b_15 + 1U;
                        raster_3 = _S2385;
                        b_12 = _S2670;
                        continue;
                    }
                    bool _S2673 = !_S2452;
                    if(_S2673)
                    {
                        bool _S2674 = wrongSide_0(is_inside_12, (&bsdf_sampled_1)->refracted, (&bsdf_sampled_1)->unit_direction, (&surface_13)->geometry_n);
                        wrong_side_1 = _S2674;
                    }
                    else
                    {
                        wrong_side_1 = false;
                    }
                    if(wrong_side_1)
                    {
                        _S2622 = (material_34.transmission) > 0.0f;
                    }
                    else
                    {
                        _S2622 = false;
                    }
                    if(_S2622)
                    {
                        _S2623 = (material_34.roughness) > 0.0f;
                    }
                    else
                    {
                        _S2623 = false;
                    }
                    if(_S2623)
                    {
                        float _S2675 = _S2459.x;
                        float _S2676 = _S2459.y;
                        Facets _S2677 = drawFacets((&bsdf_sampled_1)->unit_direction, (&surface_13)->geometry_n, material_34, (&bsdf_sampled_1)->random_state);
                        SampleBSDF _S2678 = sampleBSDF((&bsdf_sampled_1)->unit_direction, (&surface_13)->geometry_n, material_34, _S2675, _S2676, _S2677, (&bsdf_sampled_1)->random_state, _S2516);
                        (&bsdf_sampled_1)->unit_direction = _S2678.unit_direction;
                        (&bsdf_sampled_1)->refracted = _S2678.refracted;
                        (&bsdf_sampled_1)->throughput = _S2678.throughput;
                        (&bsdf_sampled_1)->lobe = _S2678.lobe;
                    }
                    else
                    {
                        if(wrong_side_1)
                        {
                            float3  _S2679 = (&bsdf_sampled_1)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_1)->unit_direction, (&surface_13)->geometry_n)) * (&surface_13)->geometry_n;
                            (&bsdf_sampled_1)->unit_direction = _S2679;
                        }
                    }
                    if(_S2462)
                    {
                        _S2624 = _S2673;
                    }
                    else
                    {
                        _S2624 = false;
                    }
                    if(_S2624)
                    {
                        float3  _S2680 = (&bsdf_sampled_1)->throughput * make_float3 (sky_pdf_9);
                        (&bsdf_sampled_1)->throughput = _S2680;
                    }
                    uint _S2681 = (&bsdf_sampled_1)->lobe;
                    float3  _S2682 = (&bsdf_sampled_1)->unit_direction;
                    bool _S2683 = (&bsdf_sampled_1)->refracted;
                    lobe_6 = bsdf_sampled_1;
                    float _S2684 = (&bsdf_sampled_1)->pdf;
                    float _S2685 = _slang_select(wrong_side_1, 0.0f,_S2684);
                    (&lobe_6)->pdf = _S2685;
                    reconnection_4 = _S2682;
                    b_15 = _S2681;
                    refracted_11 = _S2683;
                }
                else
                {
                    reconnection_4 = _S2644;
                    b_15 = _S2643;
                    wrong_side_1 = false;
                    refracted_11 = refracted_12;
                }
                throughput_18 = reconnection_3;
            }
            if(viewed_5)
            {
                _S2548 = true;
            }
            else
            {
                _S2548 = _S2499;
            }
            if(_S2548)
            {
                if(_S2452)
                {
                    SampleBSDF _S2686 = (fcptConnectHair(((&surface_13)->hair), (material_34.albedo), (material_34.specular_tint), ((&ray_5)->unit_direction), (reconnection_4)));
                    lobe_6 = _S2686;
                }
                else
                {
                    bool _S2687 = !_S2462;
                    if(_S2687)
                    {
                        _S2549 = true;
                    }
                    else
                    {
                        _S2549 = sky_pdf_9 > 0.0f;
                    }
                    if(_S2549)
                    {
                        float3  _S2688 = (&ray_5)->unit_direction;
                        float3  _S2689 = negate_0(_S2688);
                        float _S2690 = sign_0(_S2429);
                        float3  _S2691 = (&surface_13)->smooth_n * make_float3 (_S2690);
                        float _S2692 = dot_0(_S2691, reconnection_4);
                        float _S2693 = material_34.roughness;
                        float _S2694 = _S2693 * _S2693;
                        AnisotropicFrame _S2695 = anisotropicFrame(material_34, _S2691);
                        SheenProfile _S2696 = sheenProfile(_S2689, _S2691, material_34);
                        CoatFrame _S2697 = coatFrame(material_34, _S2691);
                        float3  _S2698 = coatSeries(_S2697, material_34);
                        float3  _S2699 = reflectedHalf(_S2688, reconnection_4);
                        bool _S2700 = b_15 == 1U;
                        if(_S2700)
                        {
                            float3  _S2701 = refractedHalf(_S2688, reconnection_4, (&surface_13)->smooth_n, _S2459.x, _S2459.y);
                            throughput_19 = _S2701;
                        }
                        else
                        {
                            throughput_19 = _S2699;
                        }
                        Facets _S2702 = facets_11;
                        float3  _S2703 = facets_11.coat_h;
                        bool _S2704 = (dot_0(_S2703, _S2703)) > 0.0f;
                        float3  _S2705 = _slang_select(_S2704, _S2699,_S2177);
                        float _S2706 = _S2459.x;
                        float _S2707 = _S2459.y;
                        Weights _S2708 = lobeWeights(_S2688, _S2689, _S2691, facets_11.h, _S2702.coat_h, throughput_19, _S2705, _S2695, _S2696, _S2697, _S2698, material_34, _S2706, _S2707);
                        switch(b_15)
                        {
                        case 0U:
                            {
                                float _S2709 = diffusePDF(_S2692, (F32_abs((_S2429))), material_34, _S2708);
                                float3  _S2710 = diffuseBSDF(reconnection_4, _S2691, material_34, _S2708);
                                spread_10 = _S2709;
                                throughput_20 = _S2710;
                                break;
                            }
                        case 1U:
                            {
                                float _S2711 = dot_0(reconnection_4, throughput_19);
                                float _S2712 = vndfPDF(_S2689, throughput_19, _S2691, (F32_abs((_S2429))), _S2694, _S2695, _S2708.v_dot_h);
                                float _S2713 = refractPDF(_S2711, _S2712, _S2708, _S2706, _S2707);
                                float _S2714 = maskingG1(reconnection_4, _S2691, -1.0f, _S2694, _S2695);
                                float3  _S2715 = refractBSDF(_S2714, material_34, _S2708);
                                spread_10 = _S2713;
                                throughput_20 = _S2715;
                                break;
                            }
                        case 4U:
                            {
                                float _S2716 = sheenVelvetPDF(_S2692, (F32_abs((_S2429))), _S2708);
                                float3  _S2717 = sheenVelvetBSDF(reconnection_4, _S2689, _S2699, _S2691, material_34, _S2708);
                                spread_10 = _S2716;
                                throughput_20 = _S2717;
                                break;
                            }
                        case 5U:
                            {
                                float _S2718 = coatPDF(_S2689, _S2705, _S2697, _S2708);
                                float3  _S2719 = coatBSDF(_S2708);
                                spread_10 = _S2718;
                                throughput_20 = _S2719;
                                break;
                            }
                        case 6U:
                            {
                                ToonProfile _S2720 = toonProfile(_S2689, _S2691, material_34);
                                float _S2721 = toonPDF(reconnection_4, _S2691, _S2720, _S2708);
                                float3  _S2722 = toonBSDF(reconnection_4, _S2691, _S2720, _S2708);
                                spread_10 = _S2721;
                                throughput_20 = _S2722;
                                break;
                            }
                        default:
                            {
                                float _S2723 = vndfPDF(_S2689, throughput_19, _S2691, (F32_abs((_S2429))), _S2694, _S2695, _S2708.v_dot_h);
                                float _S2724 = reflectPDF(_S2723, _S2708);
                                float _S2725 = maskingG1(reconnection_4, _S2691, 1.0f, _S2694, _S2695);
                                float3  _S2726 = reflectBSDF(_S2725, _S2708);
                                spread_10 = _S2724;
                                throughput_20 = _S2726;
                                break;
                            }
                        }
                        bool _S2727 = spread_10 > 0.0f;
                        if(_S2727)
                        {
                            if(_S2462)
                            {
                                float3  lobe_throughput_1 = throughput_20 * make_float3 (sky_pdf_9);
                                chain_throughput_6 = lobe_throughput_1;
                            }
                            else
                            {
                                chain_throughput_6 = throughput_20;
                            }
                            SampleBSDF _S2728 = SampleBSDF_x24init_0(reconnection_4, chain_throughput_6, (&surface_13)->random_state, _S2700, b_15, spread_10);
                            lobe_6 = _S2728;
                        }
                    }
                }
            }
            bool _S2729 = b_15 == 0U;
            if(_S2729)
            {
                _S2549 = true;
            }
            else
            {
                _S2549 = b_15 == 4U;
            }
            if(_S2549)
            {
                _S2622 = true;
            }
            else
            {
                _S2622 = b_15 == 6U;
            }
            BSDFMaterial _S2730 = material_34;
            BSDFMaterial _S2731 = material_34;
            bool _S2732 = b_15 == 5U;
            float _S2733 = _slang_select(_S2732, _S2731.coat_roughness,_S2730.roughness);
            bool _S2734 = !_S2452;
            if(_S2734)
            {
                _S2623 = !_S2622;
            }
            else
            {
                _S2623 = false;
            }
            if(_S2623)
            {
                bool _S2735 = _S2733 == 0.0f;
                if(_S2735)
                {
                    _S2624 = true;
                }
                else
                {
                    bool _S2736 = b_15 == 1U;
                    if(_S2736)
                    {
                        _S2624 = (_S2459.x) == (_S2459.y);
                    }
                    else
                    {
                        _S2624 = false;
                    }
                }
            }
            else
            {
                _S2624 = false;
            }
            if(_S2734)
            {
                _S2625 = b_15 == 1U;
            }
            else
            {
                _S2625 = false;
            }
            if(_S2625)
            {
                straight_1 = (material_34.ior) == 1.0f;
            }
            else
            {
                straight_1 = false;
            }
            if(viewed_4)
            {
                _S2626 = _S2734;
            }
            else
            {
                _S2626 = false;
            }
            if(_S2626)
            {
                _S2627 = b_15 == 1U;
            }
            else
            {
                _S2627 = false;
            }
            if(_S2627)
            {
                _S2628 = (_S2459.x) == (_S2459.y);
            }
            else
            {
                _S2628 = false;
            }
            BSDFMaterial _S2737 = material_34;
            bool _S2738 = isTranslucent_0(&_S2737);
            if(_S2738)
            {
                _S2629 = _S2729;
            }
            else
            {
                _S2629 = false;
            }
            if(_S2629)
            {
                _S2630 = (dot_0(reconnection_4, (&surface_13)->geometry_n)) < 0.0f;
            }
            else
            {
                _S2630 = false;
            }
            bool _S2739 = ((&lobe_6)->pdf) > 0.0f;
            if(_S2739)
            {
                if(_S2622)
                {
                    collides_2 = true;
                }
                else
                {
                    collides_2 = ((&lobe_6)->pdf * (&prev_3)->cos / ((&hit_6)->distance * (&hit_6)->distance) * threshold_2) <= 1.0f;
                }
            }
            else
            {
                collides_2 = false;
            }
            bool _S2740 = ((&lobe_6)->pdf) > 0.0f;
            if(_S2740)
            {
                if(_S2622)
                {
                    _S2631 = true;
                }
                else
                {
                    _S2631 = _S2733 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S2631 = false;
            }
            bool _S2741 = _S2182 == 1U;
            if(_S2741)
            {
                _S2632 = true;
            }
            else
            {
                _S2632 = _S2182 == 2U;
            }
            bool _S2742 = environmentMapped_0();
            if(nee_6)
            {
                _S2633 = !_S2624;
            }
            else
            {
                _S2633 = false;
            }
            if(_S2633)
            {
                _S2634 = !wrong_side_1;
            }
            else
            {
                _S2634 = false;
            }
            if(_S2634)
            {
                _S2635 = ((&lobe_6)->pdf) > 0.0f;
            }
            else
            {
                _S2635 = false;
            }
            if(_S2635)
            {
                if(_S2499)
                {
                    _S2636 = collides_2;
                }
                else
                {
                    _S2636 = false;
                }
                if(_S2636)
                {
                    if(_S2632)
                    {
                        _S2637 = true;
                    }
                    else
                    {
                        if(_S2507)
                        {
                            _S2637 = _S2190;
                        }
                        else
                        {
                            _S2637 = false;
                        }
                        if(_S2637)
                        {
                            _S2638 = _S2742;
                        }
                        else
                        {
                            _S2638 = false;
                        }
                        _S2637 = _S2638;
                    }
                }
                else
                {
                    _S2637 = false;
                }
                if(_S2637)
                {
                    _S2638 = true;
                }
                else
                {
                    bool _S2743 = !_S2499;
                    if(_S2743)
                    {
                        uint _S2744 = (fcptMaxBounces());
                        _S2638 = b_14 < _S2744;
                    }
                    else
                    {
                        _S2638 = false;
                    }
                    if(_S2638)
                    {
                        bool _S2745 = !viewed_5;
                        if(_S2745)
                        {
                            _S2639 = true;
                        }
                        else
                        {
                            if(_S2631)
                            {
                                if(_S2632)
                                {
                                    _S2639 = true;
                                }
                                else
                                {
                                    bool _S2746 = _S2181 == 3U;
                                    if(_S2746)
                                    {
                                        _S2639 = _S2742;
                                    }
                                    else
                                    {
                                        _S2639 = false;
                                    }
                                }
                            }
                            else
                            {
                                _S2639 = false;
                            }
                        }
                    }
                    else
                    {
                        _S2639 = false;
                    }
                    _S2638 = _S2639;
                }
                _S2636 = _S2638;
            }
            else
            {
                _S2636 = false;
            }
            float _S2747 = (&lobe_6)->pdf;
            if(_S2462)
            {
                _S2637 = _S2734;
            }
            else
            {
                _S2637 = false;
            }
            if(_S2637)
            {
                _S2638 = _S2636;
            }
            else
            {
                _S2638 = false;
            }
            if(_S2638)
            {
                if(refracted_11)
                {
                    _S2639 = true;
                }
                else
                {
                    BSDFMaterial _S2748 = material_34;
                    bool _S2749 = isTranslucent_0(&_S2748);
                    if(_S2749)
                    {
                        _S2639 = _S2729;
                    }
                    else
                    {
                        _S2639 = false;
                    }
                    if(_S2639)
                    {
                        _S2640 = (dot_0((&surface_13)->smooth_n, reconnection_4) * _S2429) < 0.0f;
                    }
                    else
                    {
                        _S2640 = false;
                    }
                    _S2639 = _S2640;
                }
                float _S2750 = closuresDensity_0((&ray_5)->unit_direction, reconnection_4, (&surface_13)->smooth_n, (&surface_13)->closure_offset, (&surface_13)->closure_count, wavelength_18, _S2459.x, _S2459.y, _S2639, (&surface_13)->random_state);
                spread_10 = _S2750;
            }
            else
            {
                spread_10 = _S2747;
            }
            if(nee_6)
            {
                _S2639 = !_S2624;
            }
            else
            {
                _S2639 = false;
            }
            if(_S2639)
            {
                _S2640 = !wrong_side_1;
            }
            else
            {
                _S2640 = false;
            }
            bool _S2751;
            if(_S2640)
            {
                float3  _S2752 = (&surface_13)->smooth_n;
                float3  _S2753 = - (&surface_13)->smooth_n;
                float3  _S2754 = _slang_select(_S2630, _S2753,_S2752);
                float3  _S2755 = (&ray_5)->origin;
                float3  _S2756 = (&surface_13)->smooth_n;
                float3  _S2757 = _slang_select(_S2456, _S2177,_S2756);
                NEEVertex _S2758 = NEEVertex_x24init_0(false, spread_10, _S2755, _S2757, (&ray_5)->origin + make_float3 ((&surface_13)->geometry_offset) * _S2754);
                nee_vertex_3 = _S2758;
            }
            else
            {
                if(_S2452)
                {
                    passes_5 = true;
                }
                else
                {
                    passes_5 = b_15 != 1U;
                }
                if(passes_5)
                {
                    _S2751 = true;
                }
                else
                {
                    _S2751 = (_S2459.x) != (_S2459.y);
                }
                if(_S2751)
                {
                    (&nee_vertex_3)->none = true;
                }
            }
            if(_S2499)
            {
                bool _S2759 = !collides_2;
                if(_S2759)
                {
                    return _S2178;
                }
                bool _S2760 = _S2182 != 1U;
                if(_S2760)
                {
                    passes_5 = _S2182 != 2U;
                }
                else
                {
                    passes_5 = false;
                }
                if(passes_5)
                {
                    if(_S2507)
                    {
                        is_inside_10 = _S2190;
                    }
                    else
                    {
                        is_inside_10 = false;
                    }
                    if(is_inside_10)
                    {
                        float _S2761 = _slang_select(nee_6, spread_10,0.0f);
                        float _S2762 = escapeWeight_0(_S2761, (&r_8)->dir);
                        density_23 = _S2762;
                    }
                    else
                    {
                        density_23 = 1.0f;
                    }
                    return Shift_x24init_0(throughput_16 * ((&lobe_6)->throughput * make_float3 ((&lobe_6)->pdf)) * (&r_8)->radiance * make_float3 (density_23) / make_float3 ((&r_8)->jac), density_21 * (&lobe_6)->pdf / (&r_8)->jac);
                }
                float3  _S2763 = throughput_16 * make_float3 ((&lobe_6)->pdf);
                float _S2764 = density_21 * (&lobe_6)->pdf;
                throughput_19 = _S2763;
                density_23 = _S2764;
            }
            else
            {
                throughput_19 = throughput_16;
                density_23 = density_21;
            }
            uint _S2765 = (fcptLayers((hit_6)));
            bool _S2766 = _S2765 > 1U;
            if(_S2766)
            {
                passes_5 = (b_15 == 1U) != passed_3;
            }
            else
            {
                passes_5 = false;
            }
            if(viewed_5)
            {
                _S2751 = passes_5;
            }
            else
            {
                _S2751 = false;
            }
            if(_S2751)
            {
                return _S2178;
            }
            bool _S2767;
            if(replay_2)
            {
                _S2767 = b_14 <= _S2194;
            }
            else
            {
                _S2767 = false;
            }
            bool _S2768;
            if(_S2767)
            {
                _S2768 = _S2428;
            }
            else
            {
                _S2768 = false;
            }
            bool _S2769;
            if(_S2768)
            {
                _S2769 = collides_2;
            }
            else
            {
                _S2769 = false;
            }
            bool _S2770;
            if(_S2769)
            {
                _S2770 = true;
            }
            else
            {
                if(viewed_5)
                {
                    _S2770 = !_S2631;
                }
                else
                {
                    _S2770 = false;
                }
            }
            if(_S2770)
            {
                return _S2178;
            }
            if(viewed_5)
            {
                float3  _S2771 = throughput_19 * ((&lobe_6)->throughput * make_float3 ((&lobe_6)->pdf));
                float _S2772 = (&lobe_6)->pdf;
                throughput_20 = _S2771;
                density_24 = _S2772;
            }
            else
            {
                float3  _S2773 = throughput_19 * max_0((&lobe_6)->throughput, _S2177);
                throughput_20 = _S2773;
                density_24 = density_23;
            }
            bool _S2774;
            if(_S2471)
            {
                _S2774 = !_S2486;
            }
            else
            {
                _S2774 = false;
            }
            bool _S2775;
            if(_S2774)
            {
                _S2775 = _S2428;
            }
            else
            {
                _S2775 = false;
            }
            bool _S2776;
            if(_S2775)
            {
                _S2776 = collides_2;
            }
            else
            {
                _S2776 = false;
            }
            if(_S2776)
            {
                chain_3 = here_1;
                uint _S2777 = insertBits_0((&chain_3)->path, b_15, 18U, 3U);
                uint _S2778 = _slang_select(nee_6, 1U,0U);
                uint _S2779 = insertBits_0(_S2777, _S2778, 21U, 1U);
                (&chain_3)->path = _S2779;
                float _S2780 = (&chain_3)->jac * (&lobe_6)->pdf;
                (&chain_3)->jac = _S2780;
                (&chain_3)->dir = reconnection_4;
                chain_throughput_6 = throughput_20;
            }
            else
            {
                chain_throughput_6 = chain_throughput_5;
            }
            Vertex _S2781 = Vertex_x24init_0(_S2631, b_15, (&lobe_6)->pdf, (F32_abs((dot_0((&surface_13)->geometry_n, reconnection_4)))), is_inside_12);
            prev_3 = _S2781;
            bool _S2782 = b_15 == 1U;
            bool _S2783;
            if(_S2782)
            {
                _S2783 = (_S2459.x) == (_S2459.y);
            }
            else
            {
                _S2783 = false;
            }
            float sky_pdf_10 = _slang_select(_S2783, sky_pdf_8,spread_10);
            float _S2784 = _slang_select(_S2452, 0.0f,sky_pdf_10);
            float _S2785 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_6)->pdf))))), (3.14159274101257324f)));
            bool _S2786 = !_S2624;
            float _S2787 = _slang_select(_S2786, _S2785,0.0f);
            float _S2788 = spread_9 + _S2787;
            bool _S2789;
            if(refracted_11)
            {
                _S2789 = !_S2630;
            }
            else
            {
                _S2789 = false;
            }
            if(_S2789)
            {
                bool _S2790 = !is_inside_12;
                is_inside_13 = _S2790;
            }
            else
            {
                is_inside_13 = is_inside_12;
            }
            FKSurface _S2791 = surface_13;
            bool _S2792 = boundsVolume_0(&_S2791);
            bool _S2793;
            if(_S2792)
            {
                _S2793 = !passes_5;
            }
            else
            {
                _S2793 = false;
            }
            if(_S2793)
            {
                FKSurface faced_3 = surface_13;
                float3  _S2794 = (&surface_13)->geometry_n;
                float3  _S2795 = - (&surface_13)->geometry_n;
                float3  _S2796 = _slang_select(turned_3, _S2795,_S2794);
                (&faced_3)->geometry_n = _S2796;
                FKMedium _S2797 = Medium_x24init_0(scatter_in_2, extinction_in_2, g_in_2);
                FKMedium _S2798 = (fcptOutsideMedium((hit_6)));
                FKSurface _S2799 = faced_3;
                FKMedium _S2800 = _S2797;
                FKMedium _S2801 = _S2798;
                MediumSides _S2802 = mediumSides_0(&_S2799, &_S2800, filling_4, (&ray_5)->unit_direction, &_S2801);
                bool _S2803 = ((dot_0(reconnection_4, (&surface_13)->geometry_n)) > 0.0f) == ((dot_0((&surface_13)->geometry_n, (&faced_3)->geometry_n)) > 0.0f);
                float3  _S2804 = _slang_select(_S2803, _S2802.front.scatter,_S2802.behind.scatter);
                scatter_in_2 = _S2804;
                float3  _S2805 = scatter_in_2;
                float _S2806 = upsample(scatter_in_2, wavelength_18);
                float3  _S2807 = make_float3 (_S2806);
                float3  _S2808 = _slang_select(_S2494, _S2807,_S2805);
                scatter_in_2 = _S2808;
                float3  _S2809 = _slang_select(_S2803, _S2802.front.extinction,_S2802.behind.extinction);
                extinction_in_2 = _S2809;
                float3  _S2810 = extinction_in_2;
                float _S2811 = upsample(extinction_in_2, wavelength_18);
                float3  _S2812 = make_float3 (_S2811);
                float3  _S2813 = _slang_select(_S2494, _S2812,_S2810);
                extinction_in_2 = _S2813;
                float _S2814 = _slang_select(_S2803, _S2802.front.g,_S2802.behind.g);
                g_in_2 = _S2814;
                uint _S2815 = _S2802.fillings.x;
                uint _S2816 = _S2802.fillings.y;
                uint _S2817 = _slang_select(_S2803, _S2816,_S2815);
                bool _S2818 = (fcptVaryingUsed());
                uint _S2819 = _slang_select(_S2818, _S2817,4294967295U);
                filling_4 = _S2819;
            }
            (&ray_5)->unit_direction = reconnection_4;
            bool _S2820 = !passes_5;
            if(_S2820)
            {
                float _S2821 = (&surface_13)->geometry_offset;
                float _S2822 = _slang_select(straight_1, 0.0f,_S2821);
                float3  _S2823 = (&surface_13)->smooth_n;
                float3  _S2824 = - (&surface_13)->smooth_n;
                bool _S2825 = is_inside_13 != _S2630;
                float3  _S2826 = _slang_select(_S2825, _S2824,_S2823);
                float3  _S2827 = (&ray_5)->origin + make_float3 (_S2822) * _S2826;
                (&ray_5)->origin = _S2827;
            }
            throughput_19 = throughput_20;
            density_23 = density_24;
            viewed_5 = _S2628;
            reconnection_4 = throughput_18;
            sky_pdf_9 = _S2784;
            spread_10 = _S2788;
        }
        else
        {
            (&prev_3)->rough = false;
            (&prev_3)->pdf = 0.0f;
            throughput_19 = throughput_16;
            chain_throughput_6 = chain_throughput_5;
            density_23 = density_21;
            viewed_5 = viewed_4;
            passes_5 = passes_4;
            reconnection_4 = reconnection_3;
            is_inside_13 = is_inside_12;
            sky_pdf_9 = 0.0f;
            spread_10 = spread_9;
            straight_1 = false;
        }
        uint _S2828 = (fcptMaxBounces());
        bool _S2829 = b_14 >= _S2828;
        if(_S2829)
        {
            if(nee_6)
            {
                _S2547 = true;
            }
            else
            {
                _S2547 = !scatter_3;
            }
            if(_S2547)
            {
                refracted_11 = true;
            }
            else
            {
                uint _S2830 = (fcptMaxBounces());
                refracted_11 = b_14 > _S2830;
            }
            _S2547 = refracted_11;
        }
        else
        {
            _S2547 = false;
        }
        if(replay_2)
        {
            refracted_11 = _S2547;
        }
        else
        {
            refracted_11 = false;
        }
        if(refracted_11)
        {
            return _S2178;
        }
        if(_S2471)
        {
            if(_S2387)
            {
                float3  _S2831 = pathColor(throughput_19 * emission_4, spectral_weight_3, wavelength_18);
                Reservoir candidate_13 = chain_3;
                uint _S2832 = extractBits_0((&chain_3)->path, 10U, 2U);
                bool _S2833 = _S2832 == 1U;
                if(_S2833)
                {
                    float3  _S2834 = safeDivide(_S2831, chain_throughput_6);
                    (&candidate_13)->radiance = _S2834;
                }
                Reservoir _S2835 = withEnd(candidate_13, 2U, b_14, _S2831);
                offer(sel_6, _S2835, _S2831 * make_float3 (scale_6) / make_float3 (density_23));
            }
            if(_S2387)
            {
                _S2548 = true;
            }
            else
            {
                _S2548 = scatter_3;
            }
            if(_S2548)
            {
                float _S2836 = survivalProbability(abs_0(throughput_19), density_23);
                density_24 = _S2836;
            }
            else
            {
                density_24 = 1.0f;
            }
            if(_S2547)
            {
                _S2549 = true;
            }
            else
            {
                bool _S2837 = density_24 < 1.0f;
                if(_S2837)
                {
                    uint _S2838 = noiseAddress((&r_8)->seed, b_14);
                    Random _S2839 = draw(_S2838, 8U);
                    _S2549 = density_24 < (_S2839.value);
                }
                else
                {
                    _S2549 = false;
                }
            }
            if(_S2549)
            {
                b_15 = b_14;
                path_done_0 = true;
                viewed_3 = viewed_5;
                spread_8 = spread_10;
                width_14 = width_16;
                layer_3 = layer_4;
                passed_2 = passed_3;
                passes_3 = passes_5;
                throughput_13 = throughput_19;
                density_19 = density_23;
                is_inside_10 = is_inside_13;
                reconnection_2 = reconnection_4;
                sky_pdf_7 = sky_pdf_9;
                chain_throughput_4 = chain_throughput_6;
                uint _S2670 = b_15 + 1U;
                raster_3 = _S2385;
                b_12 = _S2670;
                continue;
            }
            float _S2840 = density_23 * density_24;
            density_24 = _S2840;
        }
        else
        {
            density_24 = density_23;
        }
        uint _S2841 = layer_4 ^ 1U;
        uint _S2842 = _slang_select(passes_5, _S2841,0U);
        if(passes_5)
        {
            (&prev_3)->rough = false;
            (&hit_6)->distance = 0.0f;
            b_15 = b_14;
            path_done_0 = path_done_1;
            viewed_3 = viewed_5;
            spread_8 = spread_10;
            width_14 = width_16;
            layer_3 = _S2842;
            passed_2 = passes_5;
            passes_3 = false;
            throughput_13 = throughput_19;
            density_19 = density_24;
            is_inside_10 = is_inside_13;
            reconnection_2 = reconnection_4;
            sky_pdf_7 = sky_pdf_9;
            chain_throughput_4 = chain_throughput_6;
            uint _S2670 = b_15 + 1U;
            raster_3 = _S2385;
            b_12 = _S2670;
            continue;
        }
        if(straight_1)
        {
            _S2548 = true;
        }
        else
        {
            _S2548 = _S2452;
        }
        if(_S2548)
        {
            _S2549 = true;
        }
        else
        {
            _S2549 = _S2387;
        }
        bool _S2843 = !_S2549;
        if(_S2843)
        {
            hit_6 = _S2517;
        }
        FKRay _S2844 = ray_5;
        float _S2845 = distance_3(reconnection_4, (&ray_5)->origin) * 1.0010000467300415f;
        if(replay_2)
        {
            wrong_side_1 = _S2500;
        }
        else
        {
            wrong_side_1 = false;
        }
        if(wrong_side_1)
        {
            _S2622 = _S2181 == 1U;
        }
        else
        {
            _S2622 = false;
        }
        float _S2846 = _slang_select(_S2622, _S2845,4.294967296e+09f);
        FKHit _S2847 = (fcptTraverseInstanceBVH((_S2844), (_S2397), (_S2846), (!_S2452), (hit_6), (viewed_5)));
        hit_6 = _S2847;
        if(replay_2)
        {
            _S2623 = _S2500;
        }
        else
        {
            _S2623 = false;
        }
        if(_S2623)
        {
            _S2624 = _S2181 == 1U;
        }
        else
        {
            _S2624 = false;
        }
        if(_S2624)
        {
            _S2625 = ((&hit_6)->instance_index) == (_S2195.instance_index);
        }
        else
        {
            _S2625 = false;
        }
        if(_S2625)
        {
            _S2626 = ((&hit_6)->triangle_index) == (_S2195.triangle_index);
        }
        else
        {
            _S2626 = false;
        }
        if(_S2626)
        {
            (&hit_6)->uv = _S2195.uv;
            float _S2848 = distance_3(reconnection_4, (&ray_5)->origin);
            (&hit_6)->distance = _S2848;
        }
        if(replay_2)
        {
            _S2627 = _S2500;
        }
        else
        {
            _S2627 = false;
        }
        if(_S2627)
        {
            _S2628 = _S2181 == 3U;
        }
        else
        {
            _S2628 = false;
        }
        if(_S2628)
        {
            _S2629 = ((&hit_6)->instance_index) != 4294967295U;
        }
        else
        {
            _S2629 = false;
        }
        if(_S2629)
        {
            return _S2178;
        }
        Reservoir _S2849 = r_8;
        Reservoir _S2850 = chain_3;
        uint _S2851 = filling_4;
        for(;;)
        {
            bool _S2852 = (fcptVaryingUsed());
            if(_S2852)
            {
                _S2630 = _S2851 != 4294967295U;
            }
            else
            {
                _S2630 = false;
            }
            if(_S2630)
            {
                float _S2853 = (fcptMajorant((_S2851)));
                bool _S2854 = _S2853 > 0.0f;
                collides_2 = _S2854;
            }
            else
            {
                bool _S2855 = any_0(scatter_in_2 > make_float3 (0.0f));
                collides_2 = _S2855;
            }
            if(replay_2)
            {
                _S2631 = _S2500;
            }
            else
            {
                _S2631 = false;
            }
            if(_S2631)
            {
                _S2632 = _S2181 == 1U;
            }
            else
            {
                _S2632 = false;
            }
            if(_S2632)
            {
                _S2633 = collides_2;
            }
            else
            {
                _S2633 = false;
            }
            if(_S2633)
            {
                ended_1 = _S2178;
                sky_pdf_6 = sky_pdf_9;
                spread_6 = spread_10;
                width_12 = width_16;
                density_18 = density_24;
                throughput_18 = throughput_19;
                b_15 = b_14;
                _S2634 = true;
                break;
            }
            bool _S2856 = (&prev_3)->rough;
            if(_S2856)
            {
                _S2634 = !collides_2;
            }
            else
            {
                _S2634 = false;
            }
            (&prev_3)->rough = _S2634;
            uint _S2857 = b_14 + 320U;
            bool _S2858 = b_14 == 4294967295U;
            uint _S2859 = _slang_select(_S2858, 384U,_S2857);
            uint _S2860 = stream(_S2849.seed, _S2859);
            uint tracking_3 = _S2860;
            weight_4 = _S2392;
            glowed_2 = _S2177;
            b_15 = b_14;
            throughput_20 = throughput_19;
            density_18 = density_24;
            spread_6 = spread_10;
            width_12 = width_16;
            sky_pdf_6 = sky_pdf_9;
            for(;;)
            {
                if(((&hit_6)->instance_index) != 4294967295U)
                {
                }
                else
                {
                    _S2224 = int(2);
                    break;
                }
                float _S2861 = (&hit_6)->distance;
                if(_S2630)
                {
                    float3  _S2862 = (&ray_5)->origin;
                    float3  _S2863 = (&ray_5)->unit_direction;
                    float _S2864 = (&hit_6)->distance;
                    bool _S2865 = b_15 == 4294967295U;
                    uint _S2866 = _slang_select(_S2865, 0U,b_15);
                    uint _S2867 = (&prev_3)->lobe;
                    uint _S2868 = _slang_select(_S2865, 3U,_S2867);
                    float _S2869 = (fcptTrackMedium((_S2851), (_S2862), (_S2863), (_S2864), (&tracking_3), (&weight_4), (&glowed_2), (&scatter_in_2), (&extinction_in_2), (&g_in_2), (_S2866), (_S2868), (_S2865)));
                    spread_7 = _S2869;
                }
                else
                {
                    if(collides_2)
                    {
                        uint _S2870 = noiseAddress(_S2849.seed, b_15);
                        Random _S2871 = draw(_S2870, 10U);
                        float _S2872 = 3.0f * _S2871.value;
                        uint _S2873 = (U32_min((uint(_S2872)), (2U)));
                        float _S2874 = - (F32_log((1.0f - (_S2872 - float(_S2873))))) / *_slang_vector_get_element_ptr(&scatter_in_2, _S2873);
                        spread_7 = _S2874;
                    }
                    else
                    {
                        spread_7 = _S2861;
                    }
                }
                bool _S2875 = !(spread_7 < ((&hit_6)->distance));
                if(_S2875)
                {
                    _S2224 = int(2);
                    break;
                }
                fcptScattered((scatter_in_2), (extinction_in_2));
                if(_S2630)
                {
                    _S2635 = _S2471;
                }
                else
                {
                    _S2635 = false;
                }
                if(_S2635)
                {
                    uint _S2876 = b_15 + 1U;
                    uint _S2877 = (fcptMaxBounces());
                    _S2636 = _S2876 <= _S2877;
                }
                else
                {
                    _S2636 = false;
                }
                if(_S2636)
                {
                    float3  _S2878 = pathColor(throughput_20 * glowed_2, spectral_weight_3, wavelength_18);
                    float3  _S2879 = _S2878 / make_float3 (density_18);
                    float3  _S2880 = sel_6->glow + _S2879;
                    sel_6->glow = _S2880;
                }
                else
                {
                }
                glowed_2 = _S2177;
                uint b_16 = b_15 + 1U;
                uint _S2881 = (fcptMaxBounces());
                bool _S2882 = b_16 > _S2881;
                if(_S2882)
                {
                    _S2224 = int(1);
                    ended_1 = _S2178;
                    spread_7 = spread_6;
                    width_13 = width_12;
                    throughput_18 = throughput_20;
                    b_11 = b_16;
                    break;
                }
                float3  _S2883 = (&ray_5)->origin + make_float3 (spread_7) * (&ray_5)->unit_direction;
                (&ray_5)->origin = _S2883;
                bool _S2884 = !_S2630;
                if(_S2884)
                {
                    float3  _S2885 = flightWeight_0(scatter_in_2, extinction_in_2, spread_7, true);
                    float3  _S2886 = throughput_20 * _S2885;
                    throughput_18 = _S2886;
                }
                else
                {
                    if(_S2494)
                    {
                        float _S2887 = upsample(weight_4, wavelength_18);
                        float3  _S2888 = throughput_20 * make_float3 (_S2887);
                        throughput_18 = _S2888;
                    }
                    else
                    {
                        float3  _S2889 = throughput_20 * weight_4;
                        throughput_18 = _S2889;
                    }
                }
                uint _S2890 = stream(_S2849.seed, b_16 + 320U);
                tracking_3 = _S2890;
                weight_4 = _S2392;
                float width_21 = width_12 + spread_6 * spread_7;
                float _S2891 = spread_6 + 3.14159274101257324f;
                if(_S2471)
                {
                    _S2637 = true;
                }
                else
                {
                    bool _S2892 = b_16 == _S2194;
                    if(_S2892)
                    {
                        _S2637 = _S2884;
                    }
                    else
                    {
                        _S2637 = false;
                    }
                }
                float3  f_16;
                if(_S2637)
                {
                    float3  _S2893 = (&ray_5)->origin;
                    float3  _S2894 = (&ray_5)->unit_direction;
                    float3  _S2895 = (&ray_5)->unit_direction;
                    uint _S2896 = noiseAddress(_S2849.seed, b_16);
                    float3  _S2897 = extinction_in_2;
                    float3  _S2898 = extinction_in_2;
                    uint2  _S2899 = make_uint2 (_S2851);
                    float3  _S2900 = (&ray_5)->unit_direction;
                    uint _S2901 = arrivalLobe_0(b_16, (&prev_3)->lobe);
                    FKHit _S2902 = _S2517;
                    ShadowContext _S2903 = ShadowContext_x24init_0(_S2897, _S2898, _S2899, _S2900, b_16, _S2901, false, spread_7, width_21, &_S2902, false);
                    ShadowContext _S2904 = _S2903;
                    TreeSample _S2905 = sampleLightTree_0(_S2893, _S2894, _S2895, 0.0f, true, _S2896, &_S2904);
                    float _S2906 = phaseHG_0(g_in_2, dot_0((&ray_5)->unit_direction, _S2905.dir));
                    uint _S2907 = (fcptMaxBounces());
                    bool _S2908 = b_16 < _S2907;
                    if(_S2908)
                    {
                        _S2638 = (_S2905.density) > 0.0f;
                    }
                    else
                    {
                        _S2638 = false;
                    }
                    float _S2909 = _slang_select(_S2638, _S2906,0.0f);
                    float3  _S2910 = throughput_18 * _S2905.radiance;
                    float _S2911 = powerHeuristic(_S2905.density, _S2909);
                    float3  _S2912 = pathColor(_S2910 * make_float3 (_S2906 * _S2911), spectral_weight_3, wavelength_18);
                    f_16 = _S2912;
                }
                else
                {
                    f_16 = _S2177;
                }
                if(replay_2)
                {
                    _S2638 = b_16 == _S2194;
                }
                else
                {
                    _S2638 = false;
                }
                if(_S2638)
                {
                    bool _S2913 = _S2181 == 2U;
                    if(_S2913)
                    {
                        float _S2914 = resamplingTarget(f_16);
                        _S2639 = _S2914 > 0.0f;
                    }
                    else
                    {
                        _S2639 = false;
                    }
                    if(_S2639)
                    {
                        Shift _S2915 = Shift_x24init_0(f_16, 1.0f);
                        _S2224 = int(1);
                        ended_1 = _S2915;
                        spread_7 = _S2891;
                        width_13 = width_21;
                        b_11 = b_16;
                        break;
                    }
                    _S2224 = int(1);
                    ended_1 = _S2178;
                    spread_7 = _S2891;
                    width_13 = width_21;
                    b_11 = b_16;
                    break;
                }
                if(replay_2)
                {
                    uint _S2916 = (fcptMaxBounces());
                    _S2639 = b_16 >= _S2916;
                }
                else
                {
                    _S2639 = false;
                }
                if(_S2639)
                {
                    _S2224 = int(1);
                    ended_1 = _S2178;
                    spread_7 = _S2891;
                    width_13 = width_21;
                    b_11 = b_16;
                    break;
                }
                if(_S2471)
                {
                    Reservoir candidate_14 = _S2850;
                    uint _S2917 = extractBits_0(_S2850.path, 24U, 8U);
                    uint _S2918 = insertBits_0(0U, _S2917, 24U, 8U);
                    uint _S2919 = extractBits_0(_S2850.path, 10U, 2U);
                    bool _S2920 = _S2919 == 1U;
                    if(_S2920)
                    {
                        float3  _S2921 = safeDivide(f_16, chain_throughput_6);
                        (&candidate_14)->radiance = _S2921;
                    }
                    else
                    {
                        uint _S2922 = insertBits_0(_S2918, b_16 + 1U, 5U, 5U);
                        uint _S2923 = insertBits_0(_S2922, 2U, 10U, 2U);
                        (&candidate_14)->path = _S2923;
                    }
                    Reservoir _S2924 = withEnd(candidate_14, 0U, b_16, f_16);
                    offer(sel_6, _S2924, f_16 * make_float3 (scale_6) / make_float3 (density_18));
                    float _S2925 = survivalProbability(abs_0(throughput_18), density_18);
                    uint _S2926 = (fcptMaxBounces());
                    bool _S2927 = b_16 >= _S2926;
                    if(_S2927)
                    {
                        _S2640 = true;
                    }
                    else
                    {
                        bool _S2928 = _S2925 < 1.0f;
                        if(_S2928)
                        {
                            uint _S2929 = noiseAddress(_S2849.seed, b_16);
                            Random _S2930 = draw(_S2929, 8U);
                            _S2640 = _S2925 < (_S2930.value);
                        }
                        else
                        {
                            _S2640 = false;
                        }
                    }
                    if(_S2640)
                    {
                        _S2224 = int(1);
                        ended_1 = _S2178;
                        spread_7 = _S2891;
                        width_13 = width_21;
                        b_11 = b_16;
                        break;
                    }
                    float _S2931 = density_18 * _S2925;
                    density_18 = _S2931;
                }
                else
                {
                }
                float phase_pdf_3 = 0.0f;
                uint _S2932 = noiseAddress(_S2849.seed, b_16);
                float3  _S2933 = samplePhase_0(g_in_2, (&ray_5)->unit_direction, _S2932, &phase_pdf_3);
                (&ray_5)->unit_direction = _S2933;
                NEEVertex _S2934 = NEEVertex_x24init_0(false, phase_pdf_3, (&ray_5)->origin, _S2177, (&ray_5)->origin);
                nee_vertex_3 = _S2934;
                Vertex _S2935 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_13);
                prev_3 = _S2935;
                float _S2936 = (&prev_3)->pdf;
                FKRay _S2937 = ray_5;
                FKHit _S2938 = (fcptTraverseInstanceBVH((_S2937), (true), (4.294967296e+09f), (false), (_S2517), (false)));
                hit_6 = _S2938;
                b_15 = b_16;
                throughput_20 = throughput_18;
                spread_6 = _S2891;
                width_12 = width_21;
                sky_pdf_6 = _S2936;
            }
            if(_S2224 != int(2))
            {
                spread_6 = spread_7;
                width_12 = width_13;
                b_15 = b_11;
                _S2634 = true;
                break;
            }
            ended_1 = _S2178;
            throughput_18 = throughput_20;
            _S2634 = false;
            break;
        }
        if(_S2634)
        {
            if(replay_2)
            {
                return ended_1;
            }
            path_done_0 = true;
            viewed_3 = viewed_5;
            spread_8 = spread_6;
            width_14 = width_12;
            layer_3 = _S2842;
            passed_2 = passes_5;
            passes_3 = false;
            throughput_13 = throughput_18;
            density_19 = density_18;
            is_inside_10 = is_inside_13;
            reconnection_2 = reconnection_4;
            sky_pdf_7 = sky_pdf_6;
            chain_throughput_4 = chain_throughput_6;
            uint _S2670 = b_15 + 1U;
            raster_3 = _S2385;
            b_12 = _S2670;
            continue;
        }
        if(viewed_5)
        {
            _S2635 = b_15 == b_14;
        }
        else
        {
            _S2635 = false;
        }
        bool _S2939 = ((&hit_6)->instance_index) == 4294967295U;
        if(_S2939)
        {
            if(replay_2)
            {
                uint _S2940 = (fcptMaxBounces());
                _S2636 = b_15 >= _S2940;
            }
            else
            {
                _S2636 = false;
            }
            if(_S2636)
            {
                _S2637 = !straight_1;
            }
            else
            {
                _S2637 = false;
            }
            if(_S2637)
            {
                return _S2178;
            }
            if(replay_2)
            {
                Reservoir _S2941 = r_8;
                Reservoir _S2942 = chain_3;
                FKRay _S2943 = ray_5;
                Vertex _S2944 = prev_3;
                NEEVertex _S2945 = nee_vertex_3;
                Shift _S2946 = escape_0(&_S2941, replay_2, _S2194, _S2181, _S2179, _S2182, scale_6, strata_4, &_S2942, chain_throughput_6, b_15, &_S2943, throughput_18, density_18, &_S2944, &_S2945, sky_pdf_6, spectral_weight_3, wavelength_18, sel_6);
                return _S2946;
            }
            uint _S2947 = (fcptMaxBounces());
            bool _S2948 = b_15 < _S2947;
            if(_S2948)
            {
                _S2638 = true;
            }
            else
            {
                _S2638 = straight_1;
            }
            if(_S2638)
            {
                Reservoir _S2949 = r_8;
                Reservoir _S2950 = chain_3;
                FKRay _S2951 = ray_5;
                Vertex _S2952 = prev_3;
                NEEVertex _S2953 = nee_vertex_3;
                Shift _S2954 = escape_0(&_S2949, replay_2, _S2194, _S2181, _S2179, _S2182, scale_6, strata_4, &_S2950, chain_throughput_6, b_15, &_S2951, throughput_18, density_18, &_S2952, &_S2953, sky_pdf_6, spectral_weight_3, wavelength_18, sel_6);
            }
            path_done_0 = true;
            viewed_3 = _S2635;
            spread_8 = spread_6;
            width_14 = width_12;
            layer_3 = _S2842;
            passed_2 = passes_5;
            passes_3 = false;
            throughput_13 = throughput_18;
            density_19 = density_18;
            is_inside_10 = is_inside_13;
            reconnection_2 = reconnection_4;
            sky_pdf_7 = sky_pdf_6;
            chain_throughput_4 = chain_throughput_6;
            uint _S2670 = b_15 + 1U;
            raster_3 = _S2385;
            b_12 = _S2670;
            continue;
        }
        FKHit _S2955 = hit_6;
        uint _S2956 = filling_4;
        float3  _S2957 = scatter_in_2;
        float3  _S2958 = extinction_in_2;
        float3  _S2959 = weight_4;
        float3  _S2960 = glowed_2;
        uint _S2961 = (fcptMaxBounces());
        bool _S2962 = b_15 >= _S2961;
        float3  _S2963 = _slang_select(_S2962, _S2177,_S2960);
        float3  _S2964 = (&ray_5)->origin + make_float3 (_S2955.distance) * (&ray_5)->unit_direction;
        (&ray_5)->origin = _S2964;
        bool _S2965 = (fcptVaryingUsed());
        if(_S2965)
        {
            _S2636 = _S2956 != 4294967295U;
        }
        else
        {
            _S2636 = false;
        }
        if(_S2636)
        {
            if(_S2471)
            {
                float3  _S2966 = pathColor(throughput_18 * _S2963, spectral_weight_3, wavelength_18);
                float3  _S2967 = _S2966 / make_float3 (density_18);
                float3  _S2968 = sel_6->glow + _S2967;
                sel_6->glow = _S2968;
            }
            else
            {
            }
            float3  _S2969 = throughput_18 * _S2959;
            throughput_20 = _S2969;
        }
        else
        {
            bool _S2970 = any_0(_S2958 > _S2177);
            if(_S2970)
            {
                float3  _S2971 = flightWeight_0(_S2957, _S2958, _S2955.distance, false);
                float3  _S2972 = throughput_18 * _S2971;
                throughput_20 = _S2972;
            }
            else
            {
                throughput_20 = throughput_18;
            }
        }
        float width_22 = width_12 + spread_6 * _S2955.distance;
        path_done_0 = path_done_1;
        viewed_3 = _S2635;
        spread_8 = spread_6;
        width_14 = width_22;
        layer_3 = _S2842;
        passed_2 = passes_5;
        passes_3 = false;
        throughput_13 = throughput_20;
        density_19 = density_18;
        is_inside_10 = is_inside_13;
        reconnection_2 = reconnection_4;
        sky_pdf_7 = sky_pdf_6;
        chain_throughput_4 = chain_throughput_6;
        uint _S2670 = b_15 + 1U;
        raster_3 = _S2385;
        b_12 = _S2670;
    }
    return _S2178;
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
    Random _S2973 = pcg(state_4);
    Random _S2974 = pcg(_S2973.state);
    float _S2975 = 6.28318548202514648f * _S2973.value;
    float _S2976 = (F32_sqrt((-2.0f * clamp_0((F32_log((_S2974.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S2974.state, _S2976 * (F32_cos((_S2975))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_5, float3  value_2)
{
    RandomSphere _S2977;
    (&_S2977)->state = state_5;
    (&_S2977)->value = value_2;
    return _S2977;
}

__device__ RandomSphere random_sphere(uint state_6)
{
    Random _S2978 = normal_distribution(state_6);
    Random _S2979 = normal_distribution(_S2978.state);
    Random _S2980 = normal_distribution(_S2979.state);
    float3  _S2981 = make_float3 (_S2978.value, _S2979.value, _S2980.value);
    float3  _S2982 = ((((_S2981)) * make_float3(rnorm3df(((_S2981)).x, ((_S2981)).y, ((_S2981)).z))));
    return RandomSphere_x24init_0(_S2980.state, _S2982);
}

__device__ float3  worldToTangent(float3  v_12, float3  n_17)
{
    float3  a_8 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S2983 = (F32_abs((dot_0(n_17, a_8)))) > 0.9999847412109375f;
    float3  a_9;
    if(_S2983)
    {
        float3  _S2984 = make_float3 (1.0f, 0.0f, 0.0f);
        a_9 = _S2984;
    }
    else
    {
        a_9 = a_8;
    }
    float3  _S2985 = cross_0(n_17, a_9);
    float3  _S2986 = ((((_S2985)) * make_float3(rnorm3df(((_S2985)).x, ((_S2985)).y, ((_S2985)).z))));
    float3  _S2987 = cross_0(n_17, _S2986);
    return make_float3 (dot_0(v_12, _S2986), dot_0(v_12, n_17), dot_0(v_12, _S2987));
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_18)
{
    float3  t_4;
    float3  _S2988 = p1_0 - p0_0;
    float3  _S2989 = p2_0 - p0_0;
    float2  _S2990 = uv1_0 - uv0_0;
    float2  _S2991 = uv2_0 - uv0_0;
    float _S2992 = _S2990.x;
    float _S2993 = _S2991.y;
    float _S2994 = _S2990.y;
    float _S2995 = _S2991.x;
    float _S2996 = _S2992 * _S2993 - _S2994 * _S2995;
    float _S2997 = 1.0f / _S2996;
    float3  t_5 = (_S2988 * make_float3 (_S2993) - _S2989 * make_float3 (_S2994)) * make_float3 (_S2997);
    float3  _S2998 = (_S2989 * make_float3 (_S2992) - _S2988 * make_float3 (_S2995)) * make_float3 (_S2997);
    for(;;)
    {
        float3  _S2999 = t_5 - n_18 * make_float3 (dot_0(n_18, t_5));
        bool _S3000 = (dot_0(_S2999, _S2999)) > 0.0f;
        if(_S3000)
        {
            float3  _S3001 = ((((_S2999)) * make_float3(rnorm3df(((_S2999)).x, ((_S2999)).y, ((_S2999)).z))));
            t_4 = _S3001;
            break;
        }
        float3  _S3002 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_18);
        float3  _S3003 = ((((_S3002)) * make_float3(rnorm3df(((_S3002)).x, ((_S3002)).y, ((_S3002)).z))));
        t_4 = _S3003;
        break;
    }
    bool _S3004 = (dot_0(cross_0(n_18, t_4), _S2998)) > 0.0f;
    if(_S3004)
    {
        float3  _S3005 = negate_0(t_4);
        t_4 = _S3005;
    }
    float3  _S3006 = cross_0(n_18, t_4);
    return makeMatrix<float, 3, 3> (t_4, _S3006, n_18);
}

__device__ float3  tangentToWorldNormalMap(float3  v_13, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_13, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_5, float3  uvw_0, float3  position_0)
{
    float3  _S3007 = t1_0 - t0_0;
    float3  _S3008 = t2_2 - t0_0;
    float3  _S3009 = t2_2 - t1_0;
    float _S3010 = (F32_min((length_0(_S3007)), ((F32_min((length_0(_S3008)), (length_0(_S3009)))))));
    float3  _S3011 = make_float3 (distance_3(position_0, t0_0), distance_3(position_0, t1_0), distance_3(position_0, t2_2));
    float3  _S3012 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S3013 = dot_0(geometry_n_5, _S3012);
    float3  _S3014 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S3015 = dot_0(geometry_n_5, _S3014);
    float3  _S3016 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S3017 = acos_0(min_1(abs_0(make_float3 (_S3013, _S3015, dot_0(geometry_n_5, _S3016))), make_float3 (1.0f)));
    float3  _S3018 = clamp_1(tan_0(_S3017), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_0(dot_0(_S3011 * _S3018, uvw_0), 0.0f, _S3010 * 0.125f);
}

__device__ bool passesLight(float transmission_2, float3  translucent_1)
{
    bool _S3019 = transmission_2 > 0.0f;
    bool _S3020;
    if(_S3019)
    {
        _S3020 = true;
    }
    else
    {
        float _S3021 = rgb_to_greyscale(translucent_1);
        _S3020 = _S3021 > 0.0f;
    }
    return _S3020;
}

__device__ Weights normalWeights(float3  in_dir_18, float3  n_19, BSDFMaterial material_35, float eta_i_14, float eta_o_13)
{
    float3  _S3022 = negate_0(in_dir_18);
    float _S3023 = sign_0(dot_0(n_19, _S3022));
    float3  _S3024 = n_19 * make_float3 (_S3023);
    CoatFrame _S3025 = coatFrame(material_35, _S3024);
    float3  _S3026 = make_float3 (0.0f);
    bool _S3027 = (material_35.coat) > 0.0f;
    float3  _S3028 = _slang_select(_S3027, _S3025.normal,_S3026);
    AnisotropicFrame _S3029 = anisotropicFrame(material_35, _S3024);
    SheenProfile _S3030 = sheenProfile(_S3022, _S3024, material_35);
    float3  _S3031 = coatSeries(_S3025, material_35);
    Weights _S3032 = lobeWeights(in_dir_18, _S3022, _S3024, _S3024, _S3028, _S3024, _S3028, _S3029, _S3030, _S3025, _S3031, material_35, eta_i_14, eta_o_13);
    return _S3032;
}

__device__ float stratifiedWavelengthU(uint pixel_2, uint n_20, float u_6)
{
    uint _S3033 = wavelengthStratum(pixel_2, n_20);
    return (float(_S3033) + u_6) / 128.0f;
}

__device__ float3  straightThrough(BSDFMaterial material_36)
{
    return make_float3 (material_36.transmission * (1.0f - material_36.metallic)) * sqrt_0(material_36.albedo);
}

__device__ float hairRow(float3  in_dir_19, float3  t_6, float3  out_dir_5, uint p_10, float w_22, float alpha_9, uint nt_0)
{
    uint _S3034 = p_10 % 4U;
    float _S3035 = w_22 * HAIR_WIDTHS_0[_S3034];
    float _S3036 = (F32_asin((clamp_0(dot_0(out_dir_5, t_6), -1.0f, 1.0f)))) - (F32_asin((clamp_0(dot_0(in_dir_19, t_6), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S3034] * alpha_9;
    return ((F32_asinh((_S3036 / _S3035))) / (F32_asinh((3.14159274101257324f / _S3035))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_20, float3  t_7, float3  out_dir_6, uint np_0)
{
    float3  _S3037 = worldToTangent(out_dir_6, t_7);
    float3  _S3038 = worldToTangent(in_dir_20, t_7);
    return (F32_frac((((F32_atan2((_S3037.z), (_S3037.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S3038.z), (1.17549435082228751e-38f - _S3038.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_21, float3  t_8, uint p_11, float row_0, float column_0, float w_23, float alpha_10, uint nt_1, uint np_1)
{
    float3  _S3039 = worldToTangent(in_dir_21, t_8);
    uint _S3040 = p_11 % 4U;
    float _S3041 = w_23 * HAIR_WIDTHS_0[_S3040];
    float _S3042 = (F32_asin((clamp_0(dot_0(in_dir_21, t_8), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S3040] * alpha_10 + _S3041 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S3041))))));
    float _S3043 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S3039.z), (1.17549435082228751e-38f - _S3039.x)));
    float _S3044 = (F32_cos((_S3042)));
    float3  _S3045 = tangentToWorld(make_float3 (_S3044 * (F32_cos((_S3043))), (F32_sin((_S3042))), _S3044 * (F32_sin((_S3043)))), t_8);
    return _S3045;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_21, BSDFMaterial material_37, float coverage_1)
{
    float3  _S3046 = make_float3 (0.0f);
    bool _S3047 = (material_37.ior) == 1.0f;
    float3  through_3;
    if(_S3047)
    {
        float3  _S3048 = straightThrough(material_37);
        through_3 = _S3048;
    }
    else
    {
        through_3 = _S3046;
    }
    CoatFrame _S3049 = coatFrame(material_37, n_21);
    bool _S3050 = (_S3049.ior) > 0.0f;
    if(_S3050)
    {
        float _S3051 = fresnel((F32_abs((dot_0(_S3049.normal, toward_1)))), 1.0f, _S3049.ior);
        float3  _S3052 = mix_0(make_float3 (1.0f), make_float3 (1.0f - _S3051) * material_37.coat_tint, material_37.coat);
        float3  through_4 = through_3 * _S3052;
        through_3 = through_4;
    }
    return through_3 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ SampleBSDF sampleClosures(float3  in_dir_22, float3  n_22, uint offset_7, uint count_8, float wavelength_21, float eta_i_15, float eta_o_14, uint random_init_1)
{
    ClosurePick_0 _S3053 = closuresPick_0(in_dir_22, n_22, offset_7, count_8, wavelength_21, random_init_1);
    float3  _S3054 = make_float3 (0.0f);
    SampleBSDF _S3055 = SampleBSDF_x24init_0(_S3054, _S3054, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S3055;
    bool _S3056 = !((_S3053.total_4) > 0.0f);
    if(_S3056)
    {
        return sample_1;
    }
    SampleBSDF _S3057 = sampleBSDF(in_dir_22, n_22, _S3053.material_25, eta_i_15, eta_o_14, _S3053.facets_5, random_init_1, make_float2 (0.0f));
    sample_1 = _S3057;
    float3  _S3058 = (&sample_1)->throughput * make_float3 (_S3053.total_4);
    (&sample_1)->throughput = _S3058;
    bool _S3059 = count_8 > 1U;
    bool _S3060;
    if(_S3059)
    {
        _S3060 = ((&sample_1)->pdf) > 0.0f;
    }
    else
    {
        _S3060 = false;
    }
    if(_S3060)
    {
        float density_25;
        float3  _S3061 = closuresBSDF(in_dir_22, (&sample_1)->unit_direction, n_22, offset_7, count_8, wavelength_21, eta_i_15, eta_o_14, (&sample_1)->refracted, random_init_1, &density_25);
        (&sample_1)->pdf = density_25;
    }
    return sample_1;
}

__device__ void offerShifted(Selection * sel_7, Reservoir r_9, Shift shifted_0, float mis_0)
{
    Reservoir candidate_15 = r_9;
    float3  _S3062 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_15)->f = _S3062;
    float _S3063 = r_9.jac * shifted_0.jac;
    (&candidate_15)->jac = _S3063;
    offer(sel_7, candidate_15, make_float3 (mis_0) * shifted_0.f * make_float3 (r_9.w));
    return;
}

__device__ float rayLight(FKLight light_6, float4  a_row_0, float4  b_row_0, FKRay ray_6, float max_len_1)
{
    float3  a_10 = float3 {a_row_0.x, a_row_0.y, a_row_0.z};
    float3  _S3064 = float3 {b_row_0.x, b_row_0.y, b_row_0.z};
    bool _S3065 = !((dot_0(a_10, a_10)) > 0.0f);
    bool _S3066;
    if(_S3065)
    {
        _S3066 = (a_row_0.w) > 0.0f;
    }
    else
    {
        _S3066 = false;
    }
    float3  a_11;
    float3  b_17;
    if(_S3066)
    {
        Matrix<float, 3, 3>  _S3067 = softDisk(light_6.position, light_6.variance, ray_6.origin);
        float3  _S3068 = _S3067.rows[int(1)] - _S3067.rows[int(0)];
        float3  _S3069 = _S3067.rows[int(2)] - _S3067.rows[int(0)];
        a_11 = _S3068;
        b_17 = _S3069;
    }
    else
    {
        a_11 = a_10;
        b_17 = _S3064;
    }
    float _S3070 = dot_0(a_11, a_11);
    bool _S3071 = !(_S3070 > 0.0f);
    if(_S3071)
    {
        FKRay _S3072 = ray_6;
        float _S3073 = raySphere_0(light_6.position, light_6.variance, &_S3072, max_len_1);
        return _S3073;
    }
    float3  _S3074 = cross_0(a_11, b_17);
    float _S3075 = dot_0(ray_6.unit_direction, _S3074);
    bool _S3076 = !(_S3075 > 0.0f);
    if(_S3076)
    {
        return 4.294967296e+09f;
    }
    float _S3077 = dot_0(light_6.position - ray_6.origin, _S3074) / _S3075;
    bool _S3078 = _S3077 > 0.0000152587890625f;
    if(_S3078)
    {
        _S3066 = _S3077 < max_len_1;
    }
    else
    {
        _S3066 = false;
    }
    bool _S3079 = !_S3066;
    if(_S3079)
    {
        return 4.294967296e+09f;
    }
    float3  _S3080 = ray_6.origin + make_float3 (_S3077) * ray_6.unit_direction - light_6.position;
    float _S3081 = dot_0(_S3080, a_11) / _S3070;
    float _S3082 = dot_0(_S3080, b_17) / dot_0(b_17, b_17);
    float2  _S3083 = make_float2 (_S3081, _S3082);
    float _S3084 = (F32_max((_S3081 * _S3081), (_S3082 * _S3082)));
    float _S3085 = dot_1(_S3083, _S3083);
    bool _S3086 = (a_row_0.w) > 0.0f;
    float _S3087 = _slang_select(_S3086, _S3085,_S3084);
    bool _S3088 = _S3087 <= 1.0f;
    float _S3089 = _slang_select(_S3088, _S3077,4.294967296e+09f);
    return _S3089;
}

__device__ Shift walk_regen_hook(Domain dom_6, Reservoir r_10, float scale_7, Selection * sel_8)
{
    WaveState_0 _S3090 = noWave_0();
    WaveState_0 wave_4 = _S3090;
    Domain _S3091 = dom_6;
    Reservoir _S3092 = r_10;
    Shift _S3093 = walkPaths_1(&_S3091, &_S3092, false, scale_7, sel_8, &wave_4);
    return _S3093;
}

__device__ void restir_initial_regen_hook(uint3  global_invocation_id_1)
{
    restir_initial_regen_0(global_invocation_id_1);
    return;
}

__device__ void wave_hook(uint path_4, bool resume_2, uint stop_3)
{
    wave_1(path_4, resume_2, stop_3);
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
        uint _S3094 = size_1 - 1U;
        uint _S3095 = (x_22 + size_1 / 2U) & _S3094;
        bool _S3096 = i_29 < 2U;
        uint _S3097 = _slang_select(_S3096, x_22,_S3095);
        uint l_5 = _S3097;
        uint r_11 = y_6;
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
            uint _S3098 = hash(((r_11 ^ (t_9 << 16U)) ^ (k_18 << 28U)) ^ ((i_29 & 1U) << 31U));
            uint _S3099 = l_5 ^ (_S3098 & _S3094);
            uint k_19 = k_18 + 1U;
            l_5 = r_11;
            r_11 = _S3099;
            k_18 = k_19;
        }
        uint _S3100 = l_5 + r_11 * size_1;
        uint _S3101 = size_1 * size_1;
        bool _S3102 = _S3101 >= 65536U;
        if(_S3102)
        {
            uint _S3103 = _S3100 / (_S3101 / 65536U);
            ranks_0[i_29] = _S3103;
        }
        else
        {
            uint _S3104 = 65536U / _S3101;
            uint _S3105 = _S3100 * _S3104;
            ranks_0[i_29] = _S3105;
        }
        uint i_30 = i_29 + 1U;
        i_29 = i_30;
    }
    bool _S3106 = (ranks_0[int(0)]) == 65535U;
    bool _S3107;
    if(_S3106)
    {
        _S3107 = (ranks_0[int(1)]) == 65535U;
    }
    else
    {
        _S3107 = false;
    }
    bool _S3108 = (ranks_0[int(2)]) == 65535U;
    bool _S3109;
    if(_S3108)
    {
        _S3109 = (ranks_0[int(3)]) == 65535U;
    }
    else
    {
        _S3109 = false;
    }
    if(_S3107)
    {
        _S3107 = (ranks_0[int(3)]) != 65535U;
    }
    else
    {
        _S3107 = false;
    }
    if(_S3107)
    {
        _S3107 = true;
    }
    else
    {
        if(_S3109)
        {
            _S3107 = (ranks_0[int(1)]) != 65535U;
        }
        else
        {
            _S3107 = false;
        }
    }
    uint _S3110 = ranks_0[int(0)];
    uint _S3111 = ranks_0[int(1)];
    uint _S3112 = ranks_0[int(3)];
    uint _S3113 = _slang_select(_S3107, _S3112,_S3111);
    return _S3110 | (_S3113 << 16U);
}

__device__ uint3  noiseBlock(uint sweep_0, uint colour_0, uint block_0, uint size_2)
{
    uint _S3114 = hash(sweep_0 * 7919U + 1U);
    uint _S3115 = size_2 / 16U;
    uint _S3116 = block_0 % _S3115;
    uint _S3117 = block_0 / _S3115;
    uint _S3118 = _S3117 % _S3115;
    uint _S3119 = block_0 / (_S3115 * _S3115);
    uint3  _S3120 = make_uint3 (_S3116, _S3118, _S3119);
    uint3  _S3121 = make_uint3 (colour_0 & 1U, (colour_0 >> 1U) & 1U, colour_0 >> 2U);
    return _S3120 * make_uint3 (16U) + _S3121 * make_uint3 (8U) + make_uint3 (_S3114 & 7U, (_S3114 >> 3U) & 7U, (_S3114 >> 6U) & 7U);
}

#undef Matrix
