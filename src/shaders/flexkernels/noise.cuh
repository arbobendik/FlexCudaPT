#pragma once
#include "slang-cuda-prelude.h"

static __device__ bool all_0(bool3  x_0)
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
            result_0 = (bool((_slang_vector_get_element(x_0, i_0))));
        }
        else
        {
            result_0 = false;
        }
        i_0 = i_0 + int(1);
    }
    return result_0;
}

__device__ uint hash(uint x_1)
{
    uint _S1 = x_1 * 747796405U + 2891336453U;
    uint _S2 = ((_S1 >> ((_S1 >> 28U) + 4U)) ^ _S1) * 277803737U;
    return (_S2 >> 22U) ^ _S2;
}

__device__ uint noiseWhite(uint x_2, uint y_0, uint t_0, uint size_0)
{
    FixedArray<uint, 4>  ranks_0;
    uint i_1 = 0U;
    for(;;)
    {
        if(i_1 < 4U)
        {
        }
        else
        {
            break;
        }
        uint _S3 = size_0 - 1U;
        uint _S4 = (x_2 + size_0 / 2U) & _S3;
        bool _S5 = i_1 < 2U;
        uint _S6 = _slang_select(_S5, x_2,_S4);
        uint l_0 = _S6;
        uint r_0 = y_0;
        uint k_0 = 0U;
        for(;;)
        {
            if(k_0 < 4U)
            {
            }
            else
            {
                break;
            }
            uint _S7 = hash(((r_0 ^ (t_0 << 16U)) ^ (k_0 << 28U)) ^ ((i_1 & 1U) << 31U));
            uint _S8 = l_0 ^ (_S7 & _S3);
            uint k_1 = k_0 + 1U;
            l_0 = r_0;
            r_0 = _S8;
            k_0 = k_1;
        }
        uint _S9 = l_0 + r_0 * size_0;
        uint _S10 = size_0 * size_0;
        bool _S11 = _S10 >= 65536U;
        if(_S11)
        {
            uint _S12 = _S9 / (_S10 / 65536U);
            ranks_0[i_1] = _S12;
        }
        else
        {
            uint _S13 = 65536U / _S10;
            uint _S14 = _S9 * _S13;
            ranks_0[i_1] = _S14;
        }
        uint i_2 = i_1 + 1U;
        i_1 = i_2;
    }
    bool _S15 = (ranks_0[int(0)]) == 65535U;
    bool _S16;
    if(_S15)
    {
        _S16 = (ranks_0[int(1)]) == 65535U;
    }
    else
    {
        _S16 = false;
    }
    bool _S17 = (ranks_0[int(2)]) == 65535U;
    bool _S18;
    if(_S17)
    {
        _S18 = (ranks_0[int(3)]) == 65535U;
    }
    else
    {
        _S18 = false;
    }
    if(_S16)
    {
        _S16 = (ranks_0[int(3)]) != 65535U;
    }
    else
    {
        _S16 = false;
    }
    if(_S16)
    {
        _S16 = true;
    }
    else
    {
        if(_S18)
        {
            _S16 = (ranks_0[int(1)]) != 65535U;
        }
        else
        {
            _S16 = false;
        }
    }
    uint _S19 = ranks_0[int(0)];
    uint _S20 = ranks_0[int(1)];
    uint _S21 = ranks_0[int(3)];
    uint _S22 = _slang_select(_S16, _S21,_S20);
    return _S19 | (_S22 << 16U);
}

extern "C" __global__ void noiseStart(RWStructuredBuffer<uint> tensor_0, uint size_1)
{
    uint3  _S23 = blockIdx * blockDim + threadIdx;
    uint _S24 = _S23.x;
    uint _S25 = size_1 * size_1;
    bool _S26 = _S24 < (_S25 * 32U);
    if(_S26)
    {
        uint * _S27 = (&(tensor_0)[_S24]);
        uint _S28 = _S24 % size_1;
        uint _S29 = _S24 / size_1;
        uint _S30 = _S29 % size_1;
        uint _S31 = _S24 / _S25;
        uint _S32 = noiseWhite(_S28, _S30, _S31, size_1);
        *_S27 = _S32;
    }
    return;
}

__device__ uint3  noiseBlock(uint sweep_0, uint colour_0, uint block_0, uint size_2)
{
    uint _S33 = hash(sweep_0 * 7919U + 1U);
    uint _S34 = size_2 / 16U;
    uint _S35 = block_0 % _S34;
    uint _S36 = block_0 / _S34;
    uint _S37 = _S36 % _S34;
    uint _S38 = block_0 / (_S34 * _S34);
    uint3  _S39 = make_uint3 (_S35, _S37, _S38);
    uint3  _S40 = make_uint3 (colour_0 & 1U, (colour_0 >> 1U) & 1U, colour_0 >> 2U);
    return _S39 * make_uint3 (16U) + _S40 * make_uint3 (8U) + make_uint3 (_S33 & 7U, (_S33 >> 3U) & 7U, (_S33 >> 6U) & 7U);
}

__device__ uint stream(uint seed_0, uint index_0)
{
    uint _S41 = hash(index_0);
    uint _S42 = hash(seed_0 ^ _S41);
    return _S42;
}

static __device__ uint noiseExp_0(uint q_0)
{
    uint _S43 = (q_0 * 23637U) >> 14U;
    int _S44 = int(_S43 & 4095U);
    int e_0 = int(-3486) + ((int(448) * _S44) >> int(12));
    int e_1 = int(15688) + ((e_0 * _S44) >> int(12));
    int e_2 = int(-45418) + ((e_1 * _S44) >> int(12));
    int e_3 = int(65536) + ((e_2 * _S44) >> int(12));
    return uint(e_3) >> (U32_min((_S43 >> 12U), (31U)));
}

static __device__ uint noiseRoot_0(uint q_1)
{
    uint root_0 = 0U;
    uint bit_0 = 268435456U;
    uint rest_0 = q_1;
    for(;;)
    {
        if(bit_0 != 0U)
        {
        }
        else
        {
            break;
        }
        uint _S45 = root_0 + bit_0;
        bool _S46 = rest_0 >= _S45;
        uint _S47 = _slang_select(_S46, _S45,0U);
        uint rest_1 = rest_0 - _S47;
        uint _S48 = root_0 >> 1U;
        uint _S49 = _slang_select(_S46, bit_0,0U);
        uint _S50 = _S48 + _S49;
        uint bit_1 = bit_0 >> 2U;
        root_0 = _S50;
        bit_0 = bit_1;
        rest_0 = rest_1;
    }
    return root_0;
}

static __device__ uint noiseFalloff_0(uint a_0, uint v_0)
{
    uint _S51 = a_0 & 65535U;
    uint _S52 = v_0 & 65535U;
    uint _S53 = ((U32_max((_S51), (_S52))) - (U32_min((_S51), (_S52)))) >> 2U;
    uint _S54 = a_0 >> 16U;
    uint _S55 = v_0 >> 16U;
    uint _S56 = ((U32_max((_S54), (_S55))) - (U32_min((_S54), (_S55)))) >> 2U;
    uint _S57 = noiseRoot_0(_S53 * _S53 + _S56 * _S56);
    uint _S58 = noiseExp_0(_S57 >> 2U);
    return _S58;
}

static __device__ uint2  noiseNear_0(RWStructuredBuffer<uint> tensor_1, uint3  n_0, uint d2_0, uint a_1, uint b_0, uint size_3)
{
    uint _S59 = *(&(tensor_1)[(n_0.z * size_3 + n_0.y) * size_3 + n_0.x]);
    uint _S60 = noiseExp_0(d2_0 * 929U);
    uint _S61 = _S60 >> 8U;
    uint _S62 = noiseFalloff_0(a_1, _S59);
    uint _S63 = noiseFalloff_0(b_0, _S59);
    return make_uint2 (_S61) * make_uint2 (_S62, _S63);
}

static __device__ uint2  noiseEnergy_0(RWStructuredBuffer<uint> tensor_2, uint3  at_0, uint a_2, uint b_1, uint3  skip_0, uint size_4)
{
    bool _S64;
    uint2  _S65 = make_uint2 (0U);
    int d_0 = int(-3);
    uint2  e_4 = _S65;
    for(;;)
    {
        if(d_0 <= int(3))
        {
        }
        else
        {
            break;
        }
        int dx_0 = int(-3);
        uint2  e_5 = e_4;
        for(;;)
        {
            if(dx_0 <= int(3))
            {
            }
            else
            {
                break;
            }
            int _S66 = int(size_4);
            uint _S67 = size_4 - 1U;
            uint3  _S68 = make_uint3 ((at_0.x + uint(dx_0 + _S66)) & _S67, (at_0.y + uint(d_0 + _S66)) & _S67, at_0.z);
            bool _S69 = dx_0 != int(0);
            if(_S69)
            {
                _S64 = true;
            }
            else
            {
                _S64 = d_0 != int(0);
            }
            bool _S70;
            if(_S64)
            {
                _S70 = !all_0(_S68 == skip_0);
            }
            else
            {
                _S70 = false;
            }
            if(_S70)
            {
                uint2  _S71 = noiseNear_0(tensor_2, _S68, uint(dx_0 * dx_0 + d_0 * d_0), a_2, b_1, size_4);
                uint2  e_6 = e_5 + _S71;
                e_5 = e_6;
            }
            int dx_1 = dx_0 + int(1);
            dx_0 = dx_1;
        }
        uint3  _S72 = make_uint3 (at_0.x, at_0.y, (at_0.z + uint(d_0 + int(32))) % 32U);
        bool _S73 = d_0 != int(0);
        if(_S73)
        {
            _S64 = !all_0(_S72 == skip_0);
        }
        else
        {
            _S64 = false;
        }
        if(_S64)
        {
            uint2  _S74 = noiseNear_0(tensor_2, _S72, uint(d_0 * d_0), a_2, b_1, size_4);
            uint2  e_7 = e_5 + _S74;
            e_4 = e_7;
        }
        else
        {
            e_4 = e_5;
        }
        int d_1 = d_0 + int(1);
        d_0 = d_1;
    }
    return e_4;
}

static __device__ void noiseSweepBlock_0(RWStructuredBuffer<uint> tensor_3, uint sweep_1, uint colour_1, uint block_1, uint size_5)
{
    uint3  _S75 = noiseBlock(sweep_1, colour_1, block_1, size_5);
    uint _S76 = size_5 - 1U;
    uint3  _S77 = make_uint3 (_S76, _S76, 31U);
    uint attempt_0 = 0U;
    for(;;)
    {
        if(attempt_0 < 512U)
        {
        }
        else
        {
            break;
        }
        uint _S78 = _S75.x;
        uint _S79 = _S75.y;
        uint _S80 = stream((_S78 | (_S79 << 11U)) | ((_S75.z) << 22U), sweep_1 * 4096U + attempt_0);
        uint _S81 = hash(_S80);
        uint3  _S82 = (_S75 + make_uint3 (_S81 & 7U, (_S81 >> 3U) & 7U, (_S81 >> 6U) & 7U)) & _S77;
        uint _S83 = (_S78 + ((_S81 >> 9U) & 7U)) & _S76;
        uint _S84 = (_S79 + ((_S81 >> 12U) & 7U)) & _S76;
        uint _S85 = _S82.z;
        uint3  _S86 = make_uint3 (_S83, _S84, _S85);
        uint _S87 = _S85 * size_5;
        uint _S88 = (_S87 + _S82.y) * size_5 + _S82.x;
        uint _S89 = (_S87 + _S84) * size_5 + _S83;
        bool _S90 = _S88 == _S89;
        if(_S90)
        {
            uint attempt_1 = attempt_0 + 1U;
            attempt_0 = attempt_1;
            continue;
        }
        uint _S91 = *(&(tensor_3)[_S88]);
        uint _S92 = *(&(tensor_3)[_S89]);
        uint2  _S93 = noiseEnergy_0(tensor_3, _S82, _S91, _S92, _S86, size_5);
        uint2  _S94 = noiseEnergy_0(tensor_3, _S86, _S92, _S91, _S82, size_5);
        bool _S95 = (_S93.y + _S94.y) < (_S93.x + _S94.x);
        if(_S95)
        {
            *(&(tensor_3)[_S88]) = _S92;
            *(&(tensor_3)[_S89]) = _S91;
        }
        uint attempt_1 = attempt_0 + 1U;
        attempt_0 = attempt_1;
    }
    return;
}

extern "C" __global__ void noiseSweep(RWStructuredBuffer<uint> tensor_4, uint size_6, uint sweep_2, uint colour_2)
{
    uint3  _S96 = blockIdx * blockDim + threadIdx;
    uint _S97 = _S96.x;
    bool _S98 = _S97 < (size_6 / 16U * (size_6 / 16U) * 2U);
    if(_S98)
    {
        noiseSweepBlock_0(tensor_4, sweep_2, colour_2, _S97, size_6);
    }
    return;
}

struct Random
{
    uint state;
    float value;
};

static __device__ Random Random_x24init_0(uint state_0, float value_0)
{
    Random _S99;
    (&_S99)->state = state_0;
    (&_S99)->value = value_0;
    return _S99;
}

__device__ Random pcg(uint state_1)
{
    uint _S100 = hash(state_1);
    float value_1 = float(_S100 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S100, value_1);
}

__device__ uint2  noiseOffset(uint k_2, uint size_7)
{
    return ((make_uint2 (k_2 * 3242174889U, k_2 * 2447445414U) >> make_uint2 (16U)) * make_uint2 (size_7)) >> make_uint2 (16U);
}

__device__ uint noiseOrigin(uint2  p_0, uint k_3)
{
    uint _S101 = ((p_0.x) >> 11U) | (((p_0.y) >> 11U) << 4U);
    uint _S102 = 8192U + (k_3 >> 10U) + (_S101 << 20U);
    uint _S103 = (fkBlueNoiseSize());
    uint2  _S104 = noiseOffset(_S102, _S103);
    uint2  _S105 = (p_0 + _S104) & make_uint2 (2047U);
    return ((_S105.x) | ((_S105.y) << 11U)) | ((k_3 & 1023U) << 22U);
}

__device__ uint noiseAddress(uint origin_0, uint bounce_0)
{
    uint2  _S106 = make_uint2 (origin_0 & 2047U, (origin_0 >> 11U) & 2047U);
    uint _S107 = 64U + bounce_0 * 17U;
    uint _S108 = (fkBlueNoiseSize());
    uint2  _S109 = noiseOffset(_S107, _S108);
    uint2  _S110 = (_S106 + _S109) & make_uint2 (2047U);
    return ((_S110.x) | ((_S110.y) << 11U)) | ((origin_0 >> 22U) << 22U);
}

static __device__ uint noiseTexel_0(uint address_0, uint variable_0)
{
    uint _S111 = address_0 >> 22U;
    uint _S112 = _S111 / 32U;
    uint _S113 = (fkBlueNoiseSize());
    uint _S114 = variable_0 & 2147483647U;
    uint _S115 = stream(_S112, _S114);
    uint2  _S116 = make_uint2 (address_0 & 2047U, (address_0 >> 11U) & 2047U);
    uint2  _S117 = noiseOffset(_S114, _S113);
    uint2  _S118 = _S116 + _S117;
    uint2  _S119 = noiseOffset(4096U + _S112, _S113);
    uint2  _S120 = (_S118 + _S119 + make_uint2 (_S115, _S115 >> 16U)) & make_uint2 (_S113 - 1U);
    uint _S121 = (fkBlueNoise((_S120.x), (_S120.y), ((_S111 + ((_S112 * 2654435769U) >> 27U)) % 32U)));
    return _S121;
}

static __device__ float noiseValue_0(uint rank_0)
{
    return (float(rank_0 & 65535U) + 0.5f) / 6.5536e+04f;
}

__device__ __noinline__ Random draw(uint address_1, uint variable_1)
{
    uint _S122 = noiseTexel_0(address_1, variable_1);
    bool _S123 = (variable_1 & 2147483648U) != 0U;
    bool _S124 = _S122 == 4294967295U;
    if(_S124)
    {
        uint _S125 = stream(address_1, variable_1 & 2147483647U);
        Random _S126 = pcg(_S125);
        if(_S123)
        {
            Random _S127 = pcg(_S126.state);
            return Random_x24init_0(address_1, _S127.value);
        }
        return Random_x24init_0(address_1, _S126.value);
    }
    uint _S128 = _slang_select(_S123, 16U,0U);
    float _S129 = noiseValue_0(_S122 >> _S128);
    return Random_x24init_0(address_1, _S129);
}

__device__ __noinline__ float2  drawPair(uint address_2, uint variable_2)
{
    uint _S130 = noiseTexel_0(address_2, variable_2);
    bool _S131 = _S130 == 4294967295U;
    if(_S131)
    {
        uint _S132 = stream(address_2, variable_2);
        Random _S133 = pcg(_S132);
        Random _S134 = pcg(_S133.state);
        return make_float2 (_S133.value, _S134.value);
    }
    float _S135 = noiseValue_0(_S130);
    float _S136 = noiseValue_0(_S130 >> 16U);
    return make_float2 (_S135, _S136);
}

