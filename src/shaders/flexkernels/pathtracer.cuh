#pragma once
#define Matrix SlangMatrix
#include "slang-cuda-prelude.h"

static __device__ float3  exp_0(float3  x_0)
{
    float3  result_0;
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
        *_slang_vector_get_element_ptr(&result_0, i_0) = (F32_exp((_slang_vector_get_element(x_0, i_0))));
        i_0 = i_0 + int(1);
    }
    return result_0;
}

static __device__ float3  log_0(float3  x_1)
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
        *_slang_vector_get_element_ptr(&result_1, i_1) = (F32_log((_slang_vector_get_element(x_1, i_1))));
        i_1 = i_1 + int(1);
    }
    return result_1;
}

static __device__ float3  max_0(float3  x_2, float3  y_0)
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
        *_slang_vector_get_element_ptr(&result_2, i_2) = (F32_max((_slang_vector_get_element(x_2, i_2)), (_slang_vector_get_element(y_0, i_2))));
        i_2 = i_2 + int(1);
    }
    return result_2;
}

static __device__ float3  sqrt_0(float3  x_3)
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
        *_slang_vector_get_element_ptr(&result_3, i_3) = (F32_sqrt((_slang_vector_get_element(x_3, i_3))));
        i_3 = i_3 + int(1);
    }
    return result_3;
}

static __device__ float dot_0(float3  x_4, float3  y_1)
{
    return x_4.x * y_1.x + x_4.y * y_1.y + x_4.z * y_1.z;
}

static __device__ float3  reflect_0(float3  i_4, float3  n_0)
{
    return i_4 - make_float3 (2.0f * dot_0(n_0, i_4)) * n_0;
}

static __device__ float3  refract_0(float3  i_5, float3  n_1, float eta_0)
{
    float _S1 = dot_0(n_1, i_5);
    float _S2 = 1.0f - eta_0 * eta_0 * (1.0f - _S1 * _S1);
    if(_S2 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_5 - make_float3 (eta_0 * _S1 + (F32_sqrt((_S2)))) * n_1;
}

static __device__ float3  min_0(float3  x_5, float3  y_2)
{
    float3  result_4;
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
        *_slang_vector_get_element_ptr(&result_4, i_6) = (F32_min((_slang_vector_get_element(x_5, i_6)), (_slang_vector_get_element(y_2, i_6))));
        i_6 = i_6 + int(1);
    }
    return result_4;
}

static __device__ float3  clamp_0(float3  x_6, float3  minBound_0, float3  maxBound_0)
{
    return min_0(max_0(x_6, minBound_0), maxBound_0);
}

static __device__ float3  tan_0(float3  x_7)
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
        *_slang_vector_get_element_ptr(&result_5, i_7) = (F32_tan((_slang_vector_get_element(x_7, i_7))));
        i_7 = i_7 + int(1);
    }
    return result_5;
}

static __device__ float3  acos_0(float3  x_8)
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
        *_slang_vector_get_element_ptr(&result_6, i_8) = (F32_acos((_slang_vector_get_element(x_8, i_8))));
        i_8 = i_8 + int(1);
    }
    return result_6;
}

static __device__ float3  abs_0(float3  x_9)
{
    float3  result_7;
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
        *_slang_vector_get_element_ptr(&result_7, i_9) = (F32_abs((_slang_vector_get_element(x_9, i_9))));
        i_9 = i_9 + int(1);
    }
    return result_7;
}

static __device__ float length_0(float3  x_10)
{
    return (F32_sqrt((dot_0(x_10, x_10))));
}

static __device__ float distance_0(float3  x_11, float3  y_3)
{
    return length_0(x_11 - y_3);
}

static __device__ float3  mul_0(float3  left_0, Matrix<float, 3, 3>  right_0)
{
    float3  result_8;
    int j_0 = int(0);
    for(;;)
    {
        if(j_0 < int(3))
        {
        }
        else
        {
            break;
        }
        int i_10 = int(0);
        float sum_0 = 0.0f;
        for(;;)
        {
            if(i_10 < int(3))
            {
            }
            else
            {
                break;
            }
            float sum_1 = sum_0 + _slang_vector_get_element(left_0, i_10) * _slang_vector_get_element(right_0.rows[i_10], j_0);
            i_10 = i_10 + int(1);
            sum_0 = sum_1;
        }
        *_slang_vector_get_element_ptr(&result_8, j_0) = sum_0;
        j_0 = j_0 + int(1);
    }
    return result_8;
}

static __device__ float3  cross_0(float3  left_1, float3  right_1)
{
    float _S3 = left_1.y;
    float _S4 = right_1.z;
    float _S5 = left_1.z;
    float _S6 = right_1.y;
    float _S7 = right_1.x;
    float _S8 = left_1.x;
    return make_float3 (_S3 * _S4 - _S5 * _S6, _S5 * _S7 - _S8 * _S4, _S8 * _S6 - _S3 * _S7);
}

static __device__ float clamp_1(float x_12, float minBound_1, float maxBound_1)
{
    return (F32_min(((F32_max((x_12), (minBound_1)))), (maxBound_1)));
}

__device__ float rgb_to_greyscale(float3  rgb_0)
{
    return dot_0(rgb_0, make_float3 (0.29899999499320984f, 0.58700001239776611f, 0.11400000005960464f));
}

__device__ uint hash(uint x_13)
{
    uint _S9 = x_13 * 747796405U + 2891336453U;
    uint _S10 = ((_S9 >> ((_S9 >> 28U) + 4U)) ^ _S9) * 277803737U;
    return (_S10 >> 22U) ^ _S10;
}

struct Random
{
    uint state;
    float value;
};

static __device__ Random Random_x24init_0(uint state_0, float value_0)
{
    Random _S11;
    (&_S11)->state = state_0;
    (&_S11)->value = value_0;
    return _S11;
}

__device__ Random pcg(uint state_1)
{
    uint _S12 = hash(state_1);
    float value_1 = float(_S12 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S12, value_1);
}

__device__ Random normal_distribution(uint state_2)
{
    Random _S13 = pcg(state_2);
    Random _S14 = pcg(_S13.state);
    float _S15 = 6.28318548202514648f * _S13.value;
    float _S16 = (F32_sqrt((-2.0f * clamp_1((F32_log((_S14.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S14.state, _S16 * (F32_cos((_S15))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_3, float3  value_2)
{
    RandomSphere _S17;
    (&_S17)->state = state_3;
    (&_S17)->value = value_2;
    return _S17;
}

__device__ RandomSphere random_sphere(uint state_4)
{
    Random _S18 = normal_distribution(state_4);
    Random _S19 = normal_distribution(_S18.state);
    Random _S20 = normal_distribution(_S19.state);
    float3  _S21 = make_float3 (_S18.value, _S19.value, _S20.value);
    float3  _S22 = ((((_S21)) * make_float3(rnorm3df(((_S21)).x, ((_S21)).y, ((_S21)).z))));
    return RandomSphere_x24init_0(_S20.state, _S22);
}

__device__ float trowbridgeReitz(float alpha_0, float n_dot_h_0)
{
    float _S23 = alpha_0 * alpha_0;
    float _S24 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S23 * n_dot_h_0 * n_dot_h_0;
    return _S23 / (F32_max((3.14159274101257324f * _S24 * _S24), (1.17549435082228751e-38f)));
}

__device__ float smithG1(float alpha_1, float n_dot_x_0)
{
    float _S25 = alpha_1 * alpha_1;
    float _S26 = 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S25 + (1.0f - _S25) * n_dot_x_0 * n_dot_x_0))));
    bool _S27 = alpha_1 > 0.0f;
    float _S28 = _slang_select(_S27, _S26,1.0f);
    return _S28;
}

__device__ float fresnel(float cos_theta_0, float eta_i_0, float eta_o_0)
{
    float _S29 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S30 = eta_i_0 / eta_o_0 * _S29;
    bool _S31 = _S30 < 1.0f;
    float kr_0;
    if(_S31)
    {
        float _S32 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S30 * _S30))))));
        bool _S33 = eta_i_0 == eta_o_0;
        float _S34 = _slang_select(_S33, cos_theta_0,_S32);
        float _S35 = eta_o_0 * cos_theta_0;
        float _S36 = eta_i_0 * _S34;
        float _S37 = (_S35 - _S36) / (_S35 + _S36);
        float _S38 = eta_i_0 * cos_theta_0;
        float _S39 = eta_o_0 * _S34;
        float _S40 = (_S38 - _S39) / (_S38 + _S39);
        float _S41 = (_S37 * _S37 + _S40 * _S40) / 2.0f;
        kr_0 = _S41;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

static __device__ float unshared_0(float x_14)
{
    return x_14;
}

__device__ float3  sampleGGXVNDF(float3  Ve_0, float alpha_2, float U1_0, float U2_0)
{
    float3  _S42 = make_float3 (alpha_2 * Ve_0.x, alpha_2 * Ve_0.y, Ve_0.z);
    float3  _S43 = ((((_S42)) * make_float3(rnorm3df(((_S42)).x, ((_S42)).y, ((_S42)).z))));
    float _S44 = _S43.x;
    float _S45 = _S43.y;
    float _S46 = _S44 * _S44 + _S45 * _S45;
    float3  _S47 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S48 = make_float3 (- _S45, _S44, 0.0f);
    float _S49 = (rsqrtf((_S46)));
    float3  _S50 = _S48 * make_float3 (_S49);
    bool _S51 = _S46 > 0.0f;
    float3  _S52 = _slang_select(_S51, _S50,_S47);
    float3  _S53 = cross_0(_S43, _S52);
    float _S54 = (F32_sqrt((U1_0)));
    float _S55 = 6.28318548202514648f * U2_0;
    float _S56 = _S54 * (F32_cos((_S55)));
    float t2_0 = _S54 * (F32_sin((_S55)));
    float _S57 = 0.5f * (1.0f + _S43.z);
    float t2_1 = (1.0f - _S57) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S56 * _S56)))))) + _S57 * t2_0;
    float3  _S58 = make_float3 (_S56) * _S52 + make_float3 (t2_1) * _S53;
    float _S59 = unshared_0(_S56);
    float _S60 = unshared_0(_S56);
    float3  _S61 = _S58 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S59 * _S60 - t2_1 * t2_1))))))) * _S43;
    float3  _S62 = make_float3 (alpha_2 * _S61.x, alpha_2 * _S61.y, (F32_max((0.0f), (_S61.z))));
    float3  _S63 = ((((_S62)) * make_float3(rnorm3df(((_S62)).x, ((_S62)).y, ((_S62)).z))));
    return _S63;
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S64 = (F32_sqrt((random_1_0)));
    float _S65 = 6.28318548202514648f * random_2_0;
    float _S66 = _S64 * (F32_cos((_S65)));
    float _S67 = _S64 * (F32_sin((_S65)));
    float _S68 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S66 * _S66 - _S67 * _S67))))));
    return make_float3 (_S66, _S68, _S67);
}

__device__ float3  tangentToWorld(float3  v_0, float3  n_2)
{
    float3  a_0 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S69 = (F32_abs((dot_0(n_2, a_0)))) > 0.9999847412109375f;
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
    float3  _S71 = cross_0(n_2, a_1);
    float3  _S72 = ((((_S71)) * make_float3(rnorm3df(((_S71)).x, ((_S71)).y, ((_S71)).z))));
    float3  _S73 = cross_0(n_2, _S72);
    return make_float3 (v_0.x) * _S72 + make_float3 (v_0.y) * n_2 + make_float3 (v_0.z) * _S73;
}

__device__ float3  worldToTangent(float3  v_1, float3  n_3)
{
    float3  a_2 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S74 = (F32_abs((dot_0(n_3, a_2)))) > 0.9999847412109375f;
    float3  a_3;
    if(_S74)
    {
        float3  _S75 = make_float3 (1.0f, 0.0f, 0.0f);
        a_3 = _S75;
    }
    else
    {
        a_3 = a_2;
    }
    float3  _S76 = cross_0(n_3, a_3);
    float3  _S77 = ((((_S76)) * make_float3(rnorm3df(((_S76)).x, ((_S76)).y, ((_S76)).z))));
    float3  _S78 = cross_0(n_3, _S77);
    return make_float3 (dot_0(v_1, _S77), dot_0(v_1, n_3), dot_0(v_1, _S78));
}

static __device__ float3  negate_0(float3  x_15)
{
    return - x_15;
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_4)
{
    float3  _S79 = p1_0 - p0_0;
    float3  _S80 = p2_0 - p0_0;
    float2  _S81 = uv1_0 - uv0_0;
    float2  _S82 = uv2_0 - uv0_0;
    float _S83 = _S81.x;
    float _S84 = _S82.y;
    float _S85 = _S81.y;
    float _S86 = _S82.x;
    float _S87 = _S83 * _S84 - _S85 * _S86;
    float _S88 = 1.0f / _S87;
    float3  t_0 = (_S79 * make_float3 (_S84) - _S80 * make_float3 (_S85)) * make_float3 (_S88);
    float3  _S89 = (_S80 * make_float3 (_S83) - _S79 * make_float3 (_S86)) * make_float3 (_S88);
    float3  _S90 = t_0 - n_4 * make_float3 (dot_0(n_4, t_0));
    float3  _S91 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_4);
    bool _S92 = (dot_0(_S90, _S90)) > 0.0f;
    float3  _S93 = _slang_select(_S92, _S90,_S91);
    float3  _S94 = ((((_S93)) * make_float3(rnorm3df(((_S93)).x, ((_S93)).y, ((_S93)).z))));
    bool _S95 = (dot_0(cross_0(n_4, _S94), _S89)) > 0.0f;
    float3  t_1;
    if(_S95)
    {
        float3  _S96 = negate_0(_S94);
        t_1 = _S96;
    }
    else
    {
        t_1 = _S94;
    }
    float3  _S97 = cross_0(n_4, t_1);
    return makeMatrix<float, 3, 3> (t_1, _S97, n_4);
}

__device__ float3  tangentToWorldNormalMap(float3  v_2, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_2, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_0, float3  uvw_0, float3  position_0)
{
    float3  _S98 = t1_0 - t0_0;
    float3  _S99 = t2_2 - t0_0;
    float3  _S100 = t2_2 - t1_0;
    float _S101 = (F32_min((length_0(_S98)), ((F32_min((length_0(_S99)), (length_0(_S100)))))));
    float3  _S102 = make_float3 (distance_0(position_0, t0_0), distance_0(position_0, t1_0), distance_0(position_0, t2_2));
    float3  _S103 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S104 = dot_0(geometry_n_0, _S103);
    float3  _S105 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S106 = dot_0(geometry_n_0, _S105);
    float3  _S107 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S108 = acos_0(min_0(abs_0(make_float3 (_S104, _S106, dot_0(geometry_n_0, _S107))), make_float3 (1.0f)));
    float3  _S109 = clamp_0(tan_0(_S108), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_1(dot_0(_S102 * _S109, uvw_0), 0.0f, _S101 * 0.125f);
}

__device__ float3  sampleHalfVector(float3  v_3, float3  n_i_0, float alpha_3, uint * random_state_0)
{
    Random _S110 = pcg(*random_state_0);
    Random _S111 = pcg(_S110.state);
    *random_state_0 = _S111.state;
    float3  _S112 = worldToTangent(v_3, n_i_0);
    float3  _S113 = sampleGGXVNDF(float3 {_S112.x, _S112.z, _S112.y}, alpha_3, _S110.value, _S111.value);
    float3  _S114 = float3 {_S113.x, _S113.z, _S113.y};
    float3  _S115 = tangentToWorld(_S114, n_i_0);
    return _S115;
}

static __device__ float sign_0(float e_0)
{
    bool _S116 = e_0 < 0.0f;
    float _S117 = _slang_select(_S116, -1.0f,0.0f);
    bool _S118 = e_0 > 0.0f;
    float _S119 = _slang_select(_S118, 1.0f,_S117);
    return _S119;
}

__device__ float3  sampledHalf(float3  in_dir_0, float3  n_5, BSDFMaterial material_0, uint random_state_1)
{
    uint state_5 = random_state_1;
    float3  _S120 = negate_0(in_dir_0);
    float _S121 = sign_0(dot_0(n_5, _S120));
    float _S122 = material_0.roughness;
    float3  _S123 = sampleHalfVector(_S120, n_5 * make_float3 (_S121), _S122 * _S122, &state_5);
    return _S123;
}

__device__ float3  refractedHalf(float3  in_dir_1, float3  out_dir_0, float3  n_6, float eta_i_1, float eta_o_1)
{
    float3  _S124 = negate_0(in_dir_1);
    float3  _S125 = negate_0(make_float3 (eta_i_1) * _S124 + make_float3 (eta_o_1) * out_dir_0);
    float3  _S126 = ((((_S125)) * make_float3(rnorm3df(((_S125)).x, ((_S125)).y, ((_S125)).z))));
    float _S127 = sign_0(dot_0(n_6, _S124));
    float _S128 = sign_0(dot_0(_S125, n_6 * make_float3 (_S127)));
    return _S126 * make_float3 (_S128);
}

__device__ float3  reflectedHalf(float3  in_dir_2, float3  out_dir_1)
{
    float3  _S129 = negate_0(in_dir_2);
    float3  _S130 = _S129 + out_dir_1;
    float3  _S131 = ((((_S130)) * make_float3(rnorm3df(((_S130)).x, ((_S130)).y, ((_S130)).z))));
    return _S131;
}

static __device__ float3  mix_0(float3  e1_0, float3  e2_0, float e3_0)
{
    return e1_0 * make_float3 (1.0f - e3_0) + e2_0 * make_float3 (e3_0);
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
};

static __device__ BSDFLobes BSDFLobes_x24init_0(float v_dot_h_0, float n_dot_h_1, float3  refracted_0, float3  F_0, float F_greyscale_0, float reflect_weight_0, float3  diffuse_weight_0, float3  refract_weight_0, float p_diffuse_0, float p_reflect_0, float p_refract_0, float translucent_share_0)
{
    BSDFLobes _S132;
    (&_S132)->v_dot_h = v_dot_h_0;
    (&_S132)->n_dot_h = n_dot_h_1;
    (&_S132)->refracted = refracted_0;
    (&_S132)->F = F_0;
    (&_S132)->F_greyscale = F_greyscale_0;
    (&_S132)->reflect_weight = reflect_weight_0;
    (&_S132)->diffuse_weight = diffuse_weight_0;
    (&_S132)->refract_weight = refract_weight_0;
    (&_S132)->p_diffuse = p_diffuse_0;
    (&_S132)->p_reflect = p_reflect_0;
    (&_S132)->p_refract = p_refract_0;
    (&_S132)->translucent_share = translucent_share_0;
    return _S132;
}

__device__ __forceinline__ BSDFLobes bsdfLobes(float3  in_dir_3, float3  v_4, float3  n_i_1, float3  ggx_n_0, BSDFMaterial material_1, float eta_i_2, float eta_o_2)
{
    float _S133 = dot_0(ggx_n_0, v_4);
    float _S134 = dot_0(n_i_1, ggx_n_0);
    float _S135 = eta_i_2 / eta_o_2;
    float3  _S136 = refract_0(in_dir_3, ggx_n_0, _S135);
    float3  _S137 = ((((_S136)) * make_float3(rnorm3df(((_S136)).x, ((_S136)).y, ((_S136)).z))));
    float _S138 = (F32_min(((F32_sqrt((material_1.specular_level))) * (F32_abs((eta_i_2 - eta_o_2))) / (eta_i_2 + eta_o_2)), (0.9999847412109375f)));
    float _S139 = _S138 * _S138;
    float _S140 = (1.0f + _S138) / (1.0f - _S138);
    float _S141 = (F32_abs((_S133)));
    bool _S142 = eta_i_2 > eta_o_2;
    float _S143 = _slang_select(_S142, _S140,1.0f);
    float _S144 = _slang_select(_S142, 1.0f,_S140);
    float _S145 = fresnel(_S141, _S143, _S144);
    bool _S146 = (eta_i_2 * eta_i_2 * (1.0f - _S133 * _S133)) >= (eta_o_2 * eta_o_2);
    float3  _S147 = material_1.specular_tint * make_float3 (_S139);
    float3  _S148 = _S147 + (make_float3 (1.0f) - _S147) * make_float3 (_S145 - _S139) / make_float3 (1.0f - _S139);
    float3  _S149 = make_float3 (1.0f);
    float3  _S150 = _slang_select(_S146, _S149,_S148);
    float3  F_1 = mix_0(_S150, material_1.albedo, material_1.metallic);
    float _S151 = rgb_to_greyscale(F_1);
    float3  _S152 = reflect_0(in_dir_3, ggx_n_0);
    float _S153 = material_1.roughness;
    float _S154 = smithG1(_S153 * _S153, (F32_max((dot_0(n_i_1, _S152)), (0.0f))));
    float _S155 = 1.0f - material_1.metallic;
    float3  _S156 = make_float3 ((1.0f - material_1.transmission) * _S155) * (make_float3 (1.0f) - _S150 * make_float3 (_S154));
    float3  _S157 = make_float3 (material_1.transmission * _S155) * (make_float3 (1.0f) - _S150);
    float _S158 = (F32_max((_S151), (0.0f)));
    float _S159 = rgb_to_greyscale(_S156);
    float _S160 = (F32_max((_S159), (0.0f)));
    float _S161 = rgb_to_greyscale(_S157);
    float _S162 = sign_0(length_0(_S137));
    float _S163 = (F32_max((_S161 * _S162), (0.0f)));
    float _S164 = _S158 + _S160 + _S163;
    float _S165 = 1.0f / (F32_max((_S164), (0.0000152587890625f)));
    float _S166 = _S160 * _S165;
    float _S167 = _S158 * _S165;
    float _S168 = _S163 * _S165;
    return BSDFLobes_x24init_0(_S133, _S134, _S137, F_1, _S151, 1.0f, _S156, _S157, _S166, _S167, _S168, 0.0f);
}

__device__ float translucentShare(BSDFMaterial material_2)
{
    float _S169 = rgb_to_greyscale(material_2.translucent);
    float _S170 = rgb_to_greyscale(material_2.albedo);
    float _S171 = _S169 / (_S170 + _S169);
    bool _S172 = _S169 > 0.0f;
    float _S173 = _slang_select(_S172, _S171,0.0f);
    return _S173;
}

__device__ float diffusePDF(float n_i_dot_l_0, float l_dot_h_0, float n_i_dot_v_0, float alpha_4, BSDFLobes lobes_0, float eta_i_3, float eta_o_3)
{
    float _S174 = lobes_0.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S175 = lobes_0.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S176 = 1.0f - lobes_0.translucent_share;
    bool _S177 = n_i_dot_l_0 < 0.0f;
    float _S178 = _slang_select(_S177, lobes_0.translucent_share,_S176);
    float _S179 = _S175 * _S178;
    bool _S180 = (lobes_0.translucent_share) > 0.0f;
    float _S181 = _slang_select(_S180, _S179,_S174);
    bool _S182 = n_i_dot_v_0 > 0.0f;
    float _S183 = _slang_select(_S182, _S181,0.0f);
    return _S183;
}

__device__ float3  diffuseBSDF(float3  l_0, float3  n_i_2, float alpha_5, BSDFMaterial material_3, BSDFLobes lobes_1)
{
    bool _S184 = (dot_0(n_i_2, l_0)) < 0.0f;
    float3  _S185 = _slang_select(_S184, material_3.translucent,material_3.albedo);
    float _S186 = 1.0f - lobes_1.translucent_share;
    float _S187 = _slang_select(_S184, lobes_1.translucent_share,_S186);
    float3  _S188 = _S185 / make_float3 (_S187);
    bool _S189 = (lobes_1.translucent_share) > 0.0f;
    float3  _S190 = _slang_select(_S189, _S188,material_3.albedo);
    return lobes_1.diffuse_weight * _S190 / make_float3 (lobes_1.p_diffuse);
}

__device__ float vndfPDF(float n_i_dot_v_1, float alpha_6, BSDFLobes lobes_2)
{
    float _S191 = smithG1(alpha_6, n_i_dot_v_1);
    float _S192 = _S191 * lobes_2.v_dot_h;
    float _S193 = trowbridgeReitz(alpha_6, lobes_2.n_dot_h);
    float _S194 = _S192 * _S193 / n_i_dot_v_1;
    bool _S195 = alpha_6 > 0.0f;
    bool _S196;
    if(_S195)
    {
        _S196 = (lobes_2.v_dot_h) > 0.0f;
    }
    else
    {
        _S196 = false;
    }
    if(_S196)
    {
        _S196 = (lobes_2.n_dot_h) > 0.0f;
    }
    else
    {
        _S196 = false;
    }
    if(_S196)
    {
        _S196 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S196 = false;
    }
    float _S197 = _slang_select(_S196, _S194,0.0f);
    return _S197;
}

__device__ float refractPDF(float n_i_dot_l_1, float l_dot_h_1, float n_i_dot_v_2, float alpha_7, BSDFLobes lobes_3, float eta_i_4, float eta_o_4)
{
    float _S198 = vndfPDF(n_i_dot_v_2, alpha_7, lobes_3);
    float _S199 = eta_i_4 * lobes_3.v_dot_h + eta_o_4 * l_dot_h_1;
    float _S200 = lobes_3.p_refract * _S198 * eta_o_4 * eta_o_4 * (F32_abs((l_dot_h_1))) / (_S199 * _S199);
    bool _S201 = eta_i_4 != eta_o_4;
    bool _S202;
    if(_S201)
    {
        _S202 = l_dot_h_1 < 0.0f;
    }
    else
    {
        _S202 = false;
    }
    float _S203 = _slang_select(_S202, _S200,0.0f);
    return _S203;
}

__device__ float3  refractBSDF(float3  l_1, float3  n_i_3, float alpha_8, BSDFMaterial material_4, BSDFLobes lobes_4)
{
    float _S204 = - dot_0(n_i_3, l_1);
    float _S205 = smithG1(alpha_8, (F32_max((_S204), (0.0f))));
    return lobes_4.refract_weight * make_float3 (_S205) * sqrt_0(material_4.albedo) / make_float3 (lobes_4.p_refract);
}

__device__ float reflectPDF(float n_i_dot_l_2, float l_dot_h_2, float n_i_dot_v_3, float alpha_9, BSDFLobes lobes_5, float eta_i_5, float eta_o_5)
{
    float _S206 = vndfPDF(n_i_dot_v_3, alpha_9, lobes_5);
    float _S207 = lobes_5.p_reflect * _S206 / (4.0f * lobes_5.v_dot_h);
    bool _S208 = _S206 > 0.0f;
    float _S209 = _slang_select(_S208, _S207,0.0f);
    return _S209;
}

__device__ float3  reflectBSDF(float3  l_2, float3  n_i_4, float alpha_10, BSDFMaterial material_5, BSDFLobes lobes_6)
{
    float _S210 = dot_0(n_i_4, l_2);
    float _S211 = smithG1(alpha_10, (F32_max((_S210), (0.0f))));
    return make_float3 (lobes_6.reflect_weight * _S211) * lobes_6.F / make_float3 (lobes_6.p_reflect);
}

__device__ float3  BSDF(float3  in_dir_4, float3  out_dir_2, float3  n_7, BSDFMaterial material_6, float eta_i_6, float eta_o_6, bool refracted_1, uint random_state_2, FixedArray<float3 , 3>  * throughputs_0, FixedArray<float, 3>  * pdfs_0)
{
    float3  ggx_n_1;
    float3  _S212 = negate_0(in_dir_4);
    float _S213 = dot_0(n_7, _S212);
    float _S214 = sign_0(_S213);
    float3  _S215 = n_7 * make_float3 (_S214);
    float _S216 = dot_0(_S215, out_dir_2);
    float _S217 = material_6.roughness;
    float _S218 = _S217 * _S217;
    float _S219 = rgb_to_greyscale(material_6.translucent);
    bool _S220 = _S219 > 0.0f;
    bool _S221 = (dot_0(n_7, out_dir_2) * _S213) < 0.0f;
    uint i_11 = 0U;
    for(;;)
    {
        if(i_11 < 3U)
        {
        }
        else
        {
            break;
        }
        float3  _S222 = make_float3 (0.0f);
        (*throughputs_0)[i_11] = _S222;
        (*pdfs_0)[i_11] = 0.0f;
        uint i_12 = i_11 + 1U;
        i_11 = i_12;
    }
    float3  _S223 = make_float3 (0.0f);
    BSDFLobes _S224 = BSDFLobes_x24init_0(0.0f, 0.0f, _S223, _S223, 0.0f, 0.0f, _S223, _S223, 0.0f, 0.0f, 0.0f, 0.0f);
    BSDFLobes lobe_terms_0 = _S224;
    uint half_of_0 = 4294967295U;
    float3  ggx_n_2 = _S223;
    i_11 = 0U;
    for(;;)
    {
        if(i_11 < 3U)
        {
        }
        else
        {
            break;
        }
        bool _S225 = i_11 == 0U;
        bool _S226;
        if(_S225)
        {
            _S226 = _S220;
        }
        else
        {
            _S226 = false;
        }
        bool _S227;
        if(_S226)
        {
            _S227 = _S221;
        }
        else
        {
            _S227 = i_11 == 1U;
        }
        bool _S228 = _S227 != refracted_1;
        if(_S228)
        {
            ggx_n_1 = ggx_n_2;
            uint i_13 = i_11 + 1U;
            ggx_n_2 = ggx_n_1;
            i_11 = i_13;
            continue;
        }
        bool _S229 = i_11 != half_of_0;
        uint half_of_1;
        if(_S229)
        {
            if(_S225)
            {
                float3  _S230 = sampledHalf(in_dir_4, n_7, material_6, random_state_2);
                ggx_n_1 = _S230;
            }
            else
            {
                bool _S231 = i_11 == 1U;
                if(_S231)
                {
                    float3  _S232 = refractedHalf(in_dir_4, out_dir_2, n_7, eta_i_6, eta_o_6);
                    ggx_n_1 = _S232;
                }
                else
                {
                    float3  _S233 = reflectedHalf(in_dir_4, out_dir_2);
                    ggx_n_1 = _S233;
                }
            }
            float3  _S234 = negate_0(in_dir_4);
            BSDFLobes _S235 = bsdfLobes(in_dir_4, _S234, _S215, ggx_n_1, material_6, eta_i_6, eta_o_6);
            lobe_terms_0 = _S235;
            float _S236 = translucentShare(material_6);
            (&lobe_terms_0)->translucent_share = _S236;
            half_of_1 = i_11;
        }
        else
        {
            ggx_n_1 = ggx_n_2;
            half_of_1 = half_of_0;
        }
        switch(i_11)
        {
        case 0U:
            {
                float _S237 = diffusePDF(_S216, 0.0f, (F32_abs((_S213))), _S218, lobe_terms_0, eta_i_6, eta_o_6);
                (*pdfs_0)[int(0)] = _S237;
                float3  _S238 = diffuseBSDF(out_dir_2, _S215, _S218, material_6, lobe_terms_0);
                (*throughputs_0)[int(0)] = _S238;
                break;
            }
        case 1U:
            {
                float _S239 = refractPDF(_S216, dot_0(out_dir_2, ggx_n_1), (F32_abs((_S213))), _S218, lobe_terms_0, eta_i_6, eta_o_6);
                (*pdfs_0)[int(1)] = _S239;
                float3  _S240 = refractBSDF(out_dir_2, _S215, _S218, material_6, lobe_terms_0);
                (*throughputs_0)[int(1)] = _S240;
                break;
            }
        default:
            {
                float _S241 = reflectPDF(_S216, 0.0f, (F32_abs((_S213))), _S218, lobe_terms_0, eta_i_6, eta_o_6);
                (*pdfs_0)[int(2)] = _S241;
                float3  _S242 = reflectBSDF(out_dir_2, _S215, _S218, material_6, lobe_terms_0);
                (*throughputs_0)[int(2)] = _S242;
                break;
            }
        }
        half_of_0 = half_of_1;
        uint i_13 = i_11 + 1U;
        ggx_n_2 = ggx_n_1;
        i_11 = i_13;
    }
    i_11 = 0U;
    ggx_n_1 = _S223;
    for(;;)
    {
        if(i_11 < 3U)
        {
        }
        else
        {
            break;
        }
        bool _S243 = ((*pdfs_0)[i_11]) > 0.0f;
        if(_S243)
        {
            float3  f_0 = ggx_n_1 + (*throughputs_0)[i_11] * make_float3 ((*pdfs_0)[i_11]);
            ggx_n_1 = f_0;
        }
        uint i_14 = i_11 + 1U;
        i_11 = i_14;
    }
    return ggx_n_1;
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

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_0, float3  throughput_0, uint random_state_3, bool refracted_2, uint lobe_0, float pdf_0)
{
    SampleBSDF _S244;
    (&_S244)->unit_direction = unit_direction_0;
    (&_S244)->throughput = throughput_0;
    (&_S244)->random_state = random_state_3;
    (&_S244)->refracted = refracted_2;
    (&_S244)->lobe = lobe_0;
    (&_S244)->pdf = pdf_0;
    return _S244;
}

__device__ SampleBSDF diffuseSample(float u_0, float3  n_i_5, float n_i_dot_v_4, float alpha_11, BSDFMaterial material_7, BSDFLobes lobes_7, float eta_i_7, float eta_o_7, uint random_state_4)
{
    float3  _S245 = make_float3 (1.0f);
    SampleBSDF _S246 = SampleBSDF_x24init_0(_S245, _S245, 0U, false, 0U, 0.0f);
    SampleBSDF sample_0 = _S246;
    Random _S247 = pcg(random_state_4);
    Random _S248 = pcg(_S247.state);
    (&sample_0)->random_state = _S248.state;
    float3  _S249 = sampleCosWeightedHemisphere(_S247.value, _S248.value);
    bool _S250 = u_0 < (lobes_7.p_diffuse * lobes_7.translucent_share);
    float _S251 = _S249.y;
    float _S252 = - _S251;
    float _S253 = _slang_select(_S250, _S252,_S251);
    float3  _S254 = tangentToWorld(make_float3 (_S249.x, _S253, _S249.z), n_i_5);
    (&sample_0)->unit_direction = _S254;
    (&sample_0)->refracted = _S250;
    (&sample_0)->lobe = 0U;
    float3  _S255 = diffuseBSDF((&sample_0)->unit_direction, n_i_5, alpha_11, material_7, lobes_7);
    (&sample_0)->throughput = _S255;
    float _S256 = diffusePDF(_S253, 0.0f, n_i_dot_v_4, alpha_11, lobes_7, eta_i_7, eta_o_7);
    (&sample_0)->pdf = _S256;
    return sample_0;
}

__device__ SampleBSDF refractSample(float3  ggx_n_3, float3  n_i_6, float n_i_dot_v_5, float alpha_12, BSDFMaterial material_8, BSDFLobes lobes_8, float eta_i_8, float eta_o_8, uint random_state_5)
{
    float3  _S257 = make_float3 (1.0f);
    SampleBSDF _S258 = SampleBSDF_x24init_0(_S257, _S257, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S258;
    (&sample_1)->unit_direction = lobes_8.refracted;
    (&sample_1)->random_state = random_state_5;
    (&sample_1)->refracted = true;
    (&sample_1)->lobe = 1U;
    float3  _S259 = refractBSDF((&sample_1)->unit_direction, n_i_6, alpha_12, material_8, lobes_8);
    (&sample_1)->throughput = _S259;
    float _S260 = refractPDF(0.0f, dot_0((&sample_1)->unit_direction, ggx_n_3), n_i_dot_v_5, alpha_12, lobes_8, eta_i_8, eta_o_8);
    (&sample_1)->pdf = _S260;
    return sample_1;
}

__device__ SampleBSDF reflectSample(float3  in_dir_5, float3  ggx_n_4, float3  n_i_7, float n_i_dot_v_6, float alpha_13, BSDFMaterial material_9, BSDFLobes lobes_9, float eta_i_9, float eta_o_9, uint random_state_6)
{
    float3  _S261 = make_float3 (1.0f);
    SampleBSDF _S262 = SampleBSDF_x24init_0(_S261, _S261, 0U, false, 0U, 0.0f);
    SampleBSDF sample_2 = _S262;
    float3  _S263 = reflect_0(in_dir_5, ggx_n_4);
    float3  _S264 = ((((_S263)) * make_float3(rnorm3df(((_S263)).x, ((_S263)).y, ((_S263)).z))));
    (&sample_2)->unit_direction = _S264;
    (&sample_2)->random_state = random_state_6;
    (&sample_2)->lobe = 2U;
    float3  _S265 = reflectBSDF((&sample_2)->unit_direction, n_i_7, alpha_13, material_9, lobes_9);
    (&sample_2)->throughput = _S265;
    float _S266 = reflectPDF(0.0f, 0.0f, n_i_dot_v_6, alpha_13, lobes_9, eta_i_9, eta_o_9);
    (&sample_2)->pdf = _S266;
    return sample_2;
}

__device__ SampleBSDF sampleBSDF(float3  in_dir_6, float3  n_8, BSDFMaterial material_10, float eta_i_10, float eta_o_10, uint random_init_0, float2  screen_space_0)
{
    uint random_state_7 = random_init_0;
    float3  _S267 = negate_0(in_dir_6);
    float _S268 = dot_0(n_8, _S267);
    float _S269 = sign_0(_S268);
    float3  n_i_8 = n_8 * make_float3 (_S269);
    float _S270 = (F32_abs((_S268)));
    float _S271 = material_10.roughness;
    float _S272 = _S271 * _S271;
    float3  _S273 = sampleHalfVector(_S267, n_i_8, _S272, &random_state_7);
    BSDFLobes _S274 = bsdfLobes(in_dir_6, _S267, n_i_8, _S273, material_10, eta_i_10, eta_o_10);
    BSDFLobes lobes_10 = _S274;
    float _S275 = translucentShare(material_10);
    (&lobes_10)->translucent_share = _S275;
    Random _S276 = pcg(random_state_7);
    random_state_7 = _S276.state;
    bool _S277 = (_S276.value) < ((&lobes_10)->p_diffuse);
    if(_S277)
    {
        SampleBSDF _S278 = diffuseSample(_S276.value, n_i_8, _S270, _S272, material_10, lobes_10, eta_i_10, eta_o_10, random_state_7);
        return _S278;
    }
    bool _S279 = (_S276.value) < ((&lobes_10)->p_diffuse + (&lobes_10)->p_refract);
    if(_S279)
    {
        SampleBSDF _S280 = refractSample(_S273, n_i_8, _S270, _S272, material_10, lobes_10, eta_i_10, eta_o_10, random_state_7);
        return _S280;
    }
    SampleBSDF _S281 = reflectSample(in_dir_6, _S273, n_i_8, _S270, _S272, material_10, lobes_10, eta_i_10, eta_o_10, random_state_7);
    return _S281;
}

__device__ float3  pointLightRadiance(float3  color_0, float intensity_0, float radius_0)
{
    return color_0 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_0 * radius_0);
}

__device__ float3  beerLambert(float distance_1, float3  absorption_0)
{
    float3  _S282 = max_0(absorption_0, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_1) * log_0(_S282));
}

__device__ bool neeDecision(BSDFMaterial material_11, float n_dot_v_0, float eta_i_11, float eta_o_11)
{
    float _S283 = fresnel((F32_abs((n_dot_v_0))), eta_i_11, eta_o_11);
    float3  _S284 = mix_0(make_float3 (_S283), material_11.albedo, material_11.metallic);
    float _S285 = rgb_to_greyscale(_S284);
    float _S286 = (F32_max(((1.0f - _S285) * (1.0f - material_11.metallic) * (1.0f - material_11.transmission)), (0.0f)));
    bool _S287 = _S286 > 0.03999999910593033f;
    bool _S288;
    if(_S287)
    {
        _S288 = true;
    }
    else
    {
        _S288 = (material_11.roughness) > 0.10000000149011612f;
    }
    return _S288;
}

__device__ float3  straightThrough(BSDFMaterial material_12)
{
    return make_float3 (material_12.transmission * (1.0f - material_12.metallic)) * sqrt_0(material_12.albedo);
}

__device__ float3  shadowLift(float3  light_n_0, float light_offset_0, float3  start_0, float3  end_0)
{
    float _S289 = sign_0(dot_0(light_n_0, start_0 - end_0));
    return light_n_0 * make_float3 (_S289 * light_offset_0);
}

__device__ float shadowLength(float3  shadow_0)
{
    return length_0(shadow_0) * 0.99989998340606689f;
}

__device__ float3  occluderTransmittance(float3  toward_0, float3  n_9, BSDFMaterial material_13, float coverage_0)
{
    float3  _S290;
    if((material_13.ior) == 1.0f)
    {
        float3  _S291 = straightThrough(material_13);
        _S290 = _S291;
    }
    else
    {
        _S290 = make_float3 (0.0f);
    }
    return _S290 * make_float3 (coverage_0) + make_float3 (1.0f - coverage_0);
}

__device__ uint stream(uint seed_0, uint index_0)
{
    uint _S292 = hash(index_0);
    uint _S293 = hash(seed_0 ^ _S292);
    return _S293;
}

__device__ float3  safeDivide(float3  a_4, float3  b_0)
{
    float3  _S294 = a_4 / b_0;
    float3  _S295 = make_float3 (0.0f);
    bool3  _S296 = b_0 == _S295;
    float3  _S297 = _slang_select(_S296, _S295,_S294);
    return _S297;
}

struct Selection
{
    Reservoir r;
    float w_sum;
    float3  color;
    uint random_state;
};

__device__ void offer(Selection * sel_0, Reservoir candidate_0, float3  weight_0)
{
    float _S298 = rgb_to_greyscale(weight_0);
    bool _S299 = _S298 > 0.0f;
    bool _S300;
    if(_S299)
    {
        _S300 = _S298 < 3.00000000549775576e+38f;
    }
    else
    {
        _S300 = false;
    }
    bool _S301 = !_S300;
    if(_S301)
    {
        return;
    }
    float _S302 = sel_0->w_sum + _S298;
    sel_0->w_sum = _S302;
    float3  _S303 = sel_0->color + weight_0;
    sel_0->color = _S303;
    Random _S304 = pcg(sel_0->random_state);
    sel_0->random_state = _S304.state;
    bool _S305 = (_S304.value * sel_0->w_sum) <= _S298;
    if(_S305)
    {
        sel_0->r = candidate_0;
    }
    return;
}

__device__ void offerShifted(Selection * sel_1, Reservoir r_0, Shift shifted_0, float mis_0)
{
    Reservoir candidate_1 = r_0;
    float3  _S306 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_1)->f = _S306;
    float _S307 = r_0.jac * shifted_0.jac;
    (&candidate_1)->jac = _S307;
    offer(sel_1, candidate_1, make_float3 (mis_0) * shifted_0.f * make_float3 (r_0.w));
    return;
}

__device__ Reservoir finalize(Selection sel_2, float c_0)
{
    Reservoir r_1 = sel_2.r;
    float _S308 = rgb_to_greyscale((&r_1)->f);
    float _S309 = sel_2.w_sum / _S308;
    bool _S310 = _S308 > 0.0f;
    float _S311 = _slang_select(_S310, _S309,0.0f);
    (&r_1)->w = _S311;
    (&r_1)->c = c_0;
    return r_1;
}

static __device__ uint insertBits_0(uint e_1, uint newbits_0, uint offset_0, uint count_0)
{
    uint _S312 = (1U << count_0) - 1U;
    return (e_1 & (~(_S312 << offset_0))) | ((newbits_0 & _S312) << offset_0);
}

__device__ Reservoir withEnd(Reservoir r_2, uint end_type_0, uint end_1, float3  f_1)
{
    Reservoir candidate_2 = r_2;
    uint _S313 = insertBits_0(r_2.path, end_1, 0U, 5U);
    uint _S314 = insertBits_0(_S313, end_type_0, 12U, 3U);
    (&candidate_2)->path = _S314;
    (&candidate_2)->f = f_1;
    return candidate_2;
}

__device__ float facingSign(float transmission_0, float3  face_0, float3  direction_0)
{
    bool _S315 = transmission_0 > 0.0f;
    bool _S316;
    if(_S315)
    {
        _S316 = true;
    }
    else
    {
        _S316 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S317;
    if(_S316)
    {
        _S317 = 1.0f;
    }
    else
    {
        _S317 = -1.0f;
    }
    return _S317;
}

__device__ float survivalProbability(float3  throughput_1, float density_0)
{
    return (F32_min(((F32_max(((F32_max((throughput_1.x), ((F32_max((throughput_1.y), (throughput_1.z)))))) / density_0), (0.0f)))), (1.0f)));
}

__device__ float cosSubClamped(float sin_a_0, float cos_a_0, float sin_b_0, float cos_b_0)
{
    float _S318 = cos_a_0 * cos_b_0 + sin_a_0 * sin_b_0;
    bool _S319 = cos_a_0 > cos_b_0;
    float _S320 = _slang_select(_S319, 1.0f,_S318);
    return _S320;
}

__device__ float sine(float c_1)
{
    return (F32_sqrt(((F32_max((1.0f - c_1 * c_1), (0.0f))))));
}

__device__ float importance(LightNode node_0, float3  p_0, float3  normal_0)
{
    float3  _S321 = (node_0.low + node_0.high) * make_float3 (0.5f);
    float3  _S322 = node_0.high - node_0.low;
    float3  _S323 = p_0 - _S321;
    float3  _S324 = ((((_S323)) * make_float3(rnorm3df(((_S323)).x, ((_S323)).y, ((_S323)).z))));
    float _S325 = dot_0(_S323, _S323);
    float _S326 = dot_0(_S322, _S322) / 4.0f;
    float _S327 = (F32_abs((dot_0(node_0.w, _S324))));
    float _S328 = sine(node_0.cos_theta_o);
    float _S329 = (F32_sqrt(((F32_max((1.0f - _S326 / _S325), (0.0f))))));
    bool _S330 = _S325 < _S326;
    float _S331 = _slang_select(_S330, -1.0f,_S329);
    float _S332 = sine(_S331);
    float _S333 = sine(_S327);
    float _S334 = cosSubClamped(_S333, _S327, _S328, node_0.cos_theta_o);
    float _S335 = sine(_S327);
    float _S336 = _S335 * node_0.cos_theta_o - _S327 * _S328;
    bool _S337 = _S327 > (node_0.cos_theta_o);
    float _S338 = _slang_select(_S337, 0.0f,_S336);
    float _S339 = cosSubClamped(_S338, _S334, _S332, _S331);
    bool _S340 = _S339 <= 0.0f;
    if(_S340)
    {
        return 0.0f;
    }
    float _S341 = - dot_0(_S324, normal_0);
    float _S342 = node_0.phi * _S339 / (F32_max((_S325), (length_0(_S322) / 2.0f)));
    float _S343 = sine(_S341);
    float _S344 = cosSubClamped(_S343, _S341, _S332, _S331);
    bool _S345 = (dot_0(normal_0, normal_0)) == 0.0f;
    float _S346 = _slang_select(_S345, 1.0f,_S344);
    return (F32_max((_S342 * _S346), (0.0f)));
}

__device__ float solidAngle(float probability_0, float3  normal_1, float3  toward_1)
{
    return 2.0f * probability_0 * (F32_pow((length_0(toward_1)), (3.0f))) / (F32_abs((dot_0(normal_1, toward_1))));
}

__device__ uint pickChild(LightNode first_0, LightNode second_0, float3  p_1, float3  normal_2, float * pick_0, float * probability_1)
{
    float _S347 = importance(first_0, p_1, normal_2);
    float _S348 = importance(second_0, p_1, normal_2);
    float2  _S349 = make_float2 (_S347, _S348);
    bool _S350 = _S347 == 0.0f;
    bool _S351;
    if(_S350)
    {
        _S351 = _S348 == 0.0f;
    }
    else
    {
        _S351 = false;
    }
    if(_S351)
    {
        return 2U;
    }
    float _S352 = _S347 + _S348;
    bool _S353 = _S348 > 0.0f;
    if(_S353)
    {
        _S351 = (*pick_0 * _S352) >= _S347;
    }
    else
    {
        _S351 = false;
    }
    uint _S354 = uint(_S351);
    float _S355 = (F32_min(((*pick_0 * _S352 - float(_S354) * _S347) / _slang_vector_get_element(_S349, _S354)), (0.99999994039535522f)));
    *pick_0 = _S355;
    float _S356 = *probability_1 * (_slang_vector_get_element(_S349, _S354) / _S352);
    *probability_1 = _S356;
    return _S354;
}

__device__ float childShare(LightNode first_1, LightNode second_1, float3  p_2, float3  normal_3, uint child_0)
{
    float _S357 = importance(first_1, p_2, normal_3);
    float _S358 = importance(second_1, p_2, normal_3);
    float2  _S359 = make_float2 (_S357, _S358);
    float _S360 = _slang_vector_get_element(_S359, child_0) / (_S357 + _S358);
    bool _S361 = _slang_vector_get_element(_S359, child_0) > 0.0f;
    float _S362 = _slang_select(_S361, _S360,0.0f);
    return _S362;
}

__device__ float powerHeuristic(float a_5, float b_1)
{
    float _S363 = 1.0f / (1.0f + b_1 / a_5 * (b_1 / a_5));
    bool _S364 = b_1 > 0.0f;
    float _S365 = _slang_select(_S364, _S363,1.0f);
    return _S365;
}

__device__ float sphereDensity(float3  center_0, float radius_1, float3  p_3)
{
    float3  _S366 = center_0 - p_3;
    float _S367 = radius_1 * radius_1 / dot_0(_S366, _S366);
    bool _S368 = _S367 >= 1.0f;
    if(_S368)
    {
        return 0.07957746833562851f;
    }
    return (1.0f + (F32_sqrt((1.0f - _S367)))) / (6.28318548202514648f * _S367);
}

__device__ float3  sampleSphere(float3  center_1, float radius_2, float3  p_4, float u1_0, float u2_0)
{
    float3  _S369 = center_1 - p_4;
    float _S370 = radius_2 * radius_2 / dot_0(_S369, _S369);
    float _S371 = u1_0 * _S370 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S370), (0.0f)))))));
    float _S372 = 2.0f * u1_0;
    bool _S373 = _S370 >= 1.0f;
    float _S374 = _slang_select(_S373, _S372,_S371);
    float _S375 = (F32_sqrt(((F32_max((_S374 * (2.0f - _S374)), (0.0f))))));
    float _S376 = 6.28318548202514648f * u2_0;
    float3  _S377 = make_float3 (_S375 * (F32_cos((_S376))), 1.0f - _S374, _S375 * (F32_sin((_S376))));
    float3  _S378 = ((((_S369)) * make_float3(rnorm3df(((_S369)).x, ((_S369)).y, ((_S369)).z))));
    float3  _S379 = tangentToWorld(_S377, _S378);
    return _S379;
}

#undef Matrix
