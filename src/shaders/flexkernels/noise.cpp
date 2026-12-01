#include "slang-cpp-prelude.h"

#ifdef SLANG_PRELUDE_NAMESPACE
using namespace SLANG_PRELUDE_NAMESPACE;
#endif

#ifndef FK_BLUE_NOISE
static uint32_t fkBlueNoiseSize() { return 512u; }
#endif

#ifndef FK_BLUE_NOISE
static uint32_t fkBlueNoise(uint32_t, uint32_t, uint32_t) { return 0xFFFFFFFFu; }
#endif

struct EntryPointParams_0
{
    RWStructuredBuffer<uint32_t> tensor_0;
    uint32_t size_0;
};

struct EntryPointParams_1
{
    RWStructuredBuffer<uint32_t> tensor_1;
    uint32_t size_1;
    uint32_t sweep_0;
    uint32_t colour_0;
};

struct Random
{
    uint32_t state;
    float value;
};

static bool all_0(Vector<bool, 3>  x_0)
{
    bool result_0 = true;
    int32_t i_0 = int(0);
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

SLANG_PRELUDE_EXPORT
uint32_t hash(uint32_t x_1)
{
    uint32_t _S1 = x_1 * 747796405U + 2891336453U;
    uint32_t _S2 = ((_S1 >> ((_S1 >> 28U) + 4U)) ^ _S1) * 277803737U;
    return (_S2 >> 22U) ^ _S2;
}

SLANG_PRELUDE_EXPORT
uint32_t noiseWhite(uint32_t x_2, uint32_t y_0, uint32_t t_0, uint32_t size_2)
{
    FixedArray<uint32_t, 4>  ranks_0;
    uint32_t i_1 = 0U;
    for(;;)
    {
        if(i_1 < 4U)
        {
        }
        else
        {
            break;
        }
        uint32_t _S3 = size_2 - 1U;
        uint32_t _S4 = (x_2 + size_2 / 2U) & _S3;
        bool _S5 = i_1 < 2U;
        uint32_t _S6 = _slang_select(_S5, x_2,_S4);
        uint32_t l_0 = _S6;
        uint32_t r_0 = y_0;
        uint32_t k_0 = 0U;
        for(;;)
        {
            if(k_0 < 4U)
            {
            }
            else
            {
                break;
            }
            uint32_t _S7 = hash(((r_0 ^ (t_0 << 16U)) ^ (k_0 << 28U)) ^ ((i_1 & 1U) << 31U));
            uint32_t _S8 = l_0 ^ (_S7 & _S3);
            uint32_t k_1 = k_0 + 1U;
            l_0 = r_0;
            r_0 = _S8;
            k_0 = k_1;
        }
        uint32_t _S9 = l_0 + r_0 * size_2;
        uint32_t _S10 = size_2 * size_2;
        bool _S11 = _S10 >= 65536U;
        if(_S11)
        {
            uint32_t _S12 = _S9 / (_S10 / 65536U);
            ranks_0[i_1] = _S12;
        }
        else
        {
            uint32_t _S13 = 65536U / _S10;
            uint32_t _S14 = _S9 * _S13;
            ranks_0[i_1] = _S14;
        }
        uint32_t i_2 = i_1 + 1U;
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
    uint32_t _S19 = ranks_0[int(0)];
    uint32_t _S20 = ranks_0[int(1)];
    uint32_t _S21 = ranks_0[int(3)];
    uint32_t _S22 = _slang_select(_S16, _S21,_S20);
    return _S19 | (_S22 << 16U);
}

void _noiseStart(void* _S23, void* entryPointParams_0, void* _S24)
{
    ComputeThreadVaryingInput * _S25 = (slang_bit_cast<ComputeThreadVaryingInput *>(_S23));
    Vector<uint32_t, 3>  _S26 = _S25->groupID * Vector<uint32_t, 3> (64U, 1U, 1U) + _S25->groupThreadID;
    uint32_t _S27 = _S26.x;
    bool _S28 = _S27 < ((slang_bit_cast<EntryPointParams_0*>(entryPointParams_0))->size_0 * (slang_bit_cast<EntryPointParams_0*>(entryPointParams_0))->size_0 * 32U);
    if(_S28)
    {
        uint32_t * _S29 = (&((slang_bit_cast<EntryPointParams_0*>(entryPointParams_0))->tensor_0)[_S27]);
        uint32_t _S30 = _S27 % (slang_bit_cast<EntryPointParams_0*>(entryPointParams_0))->size_0;
        uint32_t _S31 = _S27 / (slang_bit_cast<EntryPointParams_0*>(entryPointParams_0))->size_0;
        uint32_t _S32 = _S31 % (slang_bit_cast<EntryPointParams_0*>(entryPointParams_0))->size_0;
        uint32_t _S33 = _S27 / ((slang_bit_cast<EntryPointParams_0*>(entryPointParams_0))->size_0 * (slang_bit_cast<EntryPointParams_0*>(entryPointParams_0))->size_0);
        uint32_t _S34 = noiseWhite(_S30, _S32, _S33, (slang_bit_cast<EntryPointParams_0*>(entryPointParams_0))->size_0);
        *_S29 = _S34;
    }
    return;
}

SLANG_PRELUDE_EXPORT
Vector<uint32_t, 3>  noiseBlock(uint32_t sweep_1, uint32_t colour_1, uint32_t block_0, uint32_t size_3)
{
    uint32_t _S35 = hash(sweep_1 * 7919U + 1U);
    uint32_t _S36 = size_3 / 16U;
    uint32_t _S37 = block_0 % _S36;
    uint32_t _S38 = block_0 / _S36;
    uint32_t _S39 = _S38 % _S36;
    uint32_t _S40 = block_0 / (_S36 * _S36);
    Vector<uint32_t, 3>  _S41 = Vector<uint32_t, 3> (_S37, _S39, _S40);
    Vector<uint32_t, 3>  _S42 = Vector<uint32_t, 3> (colour_1 & 1U, (colour_1 >> 1U) & 1U, colour_1 >> 2U);
    return _S41 * (Vector<uint32_t, 3> )16U + _S42 * (Vector<uint32_t, 3> )8U + Vector<uint32_t, 3> (_S35 & 7U, (_S35 >> 3U) & 7U, (_S35 >> 6U) & 7U);
}

SLANG_PRELUDE_EXPORT
uint32_t stream(uint32_t seed_0, uint32_t index_0)
{
    uint32_t _S43 = hash(index_0);
    uint32_t _S44 = hash(seed_0 ^ _S43);
    return _S44;
}

static uint32_t noiseExp_0(uint32_t q_0)
{
    uint32_t _S45 = (q_0 * 23637U) >> 14U;
    int32_t _S46 = int32_t(_S45 & 4095U);
    int32_t e_0 = int(-3486) + ((int(448) * _S46) >> int(12));
    int32_t e_1 = int(15688) + ((e_0 * _S46) >> int(12));
    int32_t e_2 = int(-45418) + ((e_1 * _S46) >> int(12));
    int32_t e_3 = int(65536) + ((e_2 * _S46) >> int(12));
    return uint32_t(e_3) >> (U32_min((_S45 >> 12U), (31U)));
}

static uint32_t noiseRoot_0(uint32_t q_1)
{
    uint32_t root_0 = 0U;
    uint32_t bit_0 = 268435456U;
    uint32_t rest_0 = q_1;
    for(;;)
    {
        if(bit_0 != 0U)
        {
        }
        else
        {
            break;
        }
        uint32_t _S47 = root_0 + bit_0;
        bool _S48 = rest_0 >= _S47;
        uint32_t _S49 = _slang_select(_S48, _S47,0U);
        uint32_t rest_1 = rest_0 - _S49;
        uint32_t _S50 = root_0 >> 1U;
        uint32_t _S51 = _slang_select(_S48, bit_0,0U);
        uint32_t _S52 = _S50 + _S51;
        uint32_t bit_1 = bit_0 >> 2U;
        root_0 = _S52;
        bit_0 = bit_1;
        rest_0 = rest_1;
    }
    return root_0;
}

static uint32_t noiseFalloff_0(uint32_t a_0, uint32_t v_0)
{
    uint32_t _S53 = a_0 & 65535U;
    uint32_t _S54 = v_0 & 65535U;
    uint32_t _S55 = ((U32_max((_S53), (_S54))) - (U32_min((_S53), (_S54)))) >> 2U;
    uint32_t _S56 = a_0 >> 16U;
    uint32_t _S57 = v_0 >> 16U;
    uint32_t _S58 = ((U32_max((_S56), (_S57))) - (U32_min((_S56), (_S57)))) >> 2U;
    uint32_t _S59 = noiseRoot_0(_S55 * _S55 + _S58 * _S58);
    uint32_t _S60 = noiseExp_0(_S59 >> 2U);
    return _S60;
}

static Vector<uint32_t, 2>  noiseNear_0(RWStructuredBuffer<uint32_t> tensor_2, Vector<uint32_t, 3>  n_0, uint32_t d2_0, uint32_t a_1, uint32_t b_0, uint32_t size_4)
{
    uint32_t _S61 = *(&(tensor_2)[(n_0.z * size_4 + n_0.y) * size_4 + n_0.x]);
    uint32_t _S62 = noiseExp_0(d2_0 * 929U);
    uint32_t _S63 = _S62 >> 8U;
    uint32_t _S64 = noiseFalloff_0(a_1, _S61);
    uint32_t _S65 = noiseFalloff_0(b_0, _S61);
    return (Vector<uint32_t, 2> )_S63 * Vector<uint32_t, 2> (_S64, _S65);
}

static Vector<uint32_t, 2>  noiseEnergy_0(RWStructuredBuffer<uint32_t> tensor_3, Vector<uint32_t, 3>  at_0, uint32_t a_2, uint32_t b_1, Vector<uint32_t, 3>  skip_0, uint32_t size_5)
{
    bool _S66;
    Vector<uint32_t, 2>  _S67 = (Vector<uint32_t, 2> )0U;
    int32_t d_0 = int(-3);
    Vector<uint32_t, 2>  e_4 = _S67;
    for(;;)
    {
        if(d_0 <= int(3))
        {
        }
        else
        {
            break;
        }
        int32_t dx_0 = int(-3);
        Vector<uint32_t, 2>  e_5 = e_4;
        for(;;)
        {
            if(dx_0 <= int(3))
            {
            }
            else
            {
                break;
            }
            int32_t _S68 = int32_t(size_5);
            uint32_t _S69 = size_5 - 1U;
            Vector<uint32_t, 3>  _S70 = Vector<uint32_t, 3> ((at_0.x + uint32_t(dx_0 + _S68)) & _S69, (at_0.y + uint32_t(d_0 + _S68)) & _S69, at_0.z);
            bool _S71 = dx_0 != int(0);
            if(_S71)
            {
                _S66 = true;
            }
            else
            {
                _S66 = d_0 != int(0);
            }
            bool _S72;
            if(_S66)
            {
                _S72 = !all_0(_S70 == skip_0);
            }
            else
            {
                _S72 = false;
            }
            if(_S72)
            {
                Vector<uint32_t, 2>  _S73 = noiseNear_0(tensor_3, _S70, uint32_t(dx_0 * dx_0 + d_0 * d_0), a_2, b_1, size_5);
                Vector<uint32_t, 2>  e_6 = e_5 + _S73;
                e_5 = e_6;
            }
            int32_t dx_1 = dx_0 + int(1);
            dx_0 = dx_1;
        }
        Vector<uint32_t, 3>  _S74 = Vector<uint32_t, 3> (at_0.x, at_0.y, (at_0.z + uint32_t(d_0 + int(32))) % 32U);
        bool _S75 = d_0 != int(0);
        if(_S75)
        {
            _S66 = !all_0(_S74 == skip_0);
        }
        else
        {
            _S66 = false;
        }
        if(_S66)
        {
            Vector<uint32_t, 2>  _S76 = noiseNear_0(tensor_3, _S74, uint32_t(d_0 * d_0), a_2, b_1, size_5);
            Vector<uint32_t, 2>  e_7 = e_5 + _S76;
            e_4 = e_7;
        }
        else
        {
            e_4 = e_5;
        }
        int32_t d_1 = d_0 + int(1);
        d_0 = d_1;
    }
    return e_4;
}

static void noiseSweepBlock_0(RWStructuredBuffer<uint32_t> tensor_4, uint32_t sweep_2, uint32_t colour_2, uint32_t block_1, uint32_t size_6)
{
    Vector<uint32_t, 3>  _S77 = noiseBlock(sweep_2, colour_2, block_1, size_6);
    uint32_t _S78 = size_6 - 1U;
    Vector<uint32_t, 3>  _S79 = Vector<uint32_t, 3> (_S78, _S78, 31U);
    uint32_t attempt_0 = 0U;
    for(;;)
    {
        if(attempt_0 < 512U)
        {
        }
        else
        {
            break;
        }
        uint32_t _S80 = _S77.x;
        uint32_t _S81 = _S77.y;
        uint32_t _S82 = stream((_S80 | (_S81 << 11U)) | ((_S77.z) << 22U), sweep_2 * 4096U + attempt_0);
        uint32_t _S83 = hash(_S82);
        Vector<uint32_t, 3>  _S84 = (_S77 + Vector<uint32_t, 3> (_S83 & 7U, (_S83 >> 3U) & 7U, (_S83 >> 6U) & 7U)) & _S79;
        uint32_t _S85 = (_S80 + ((_S83 >> 9U) & 7U)) & _S78;
        uint32_t _S86 = (_S81 + ((_S83 >> 12U) & 7U)) & _S78;
        uint32_t _S87 = _S84.z;
        Vector<uint32_t, 3>  _S88 = Vector<uint32_t, 3> (_S85, _S86, _S87);
        uint32_t _S89 = _S87 * size_6;
        uint32_t _S90 = (_S89 + _S84.y) * size_6 + _S84.x;
        uint32_t _S91 = (_S89 + _S86) * size_6 + _S85;
        bool _S92 = _S90 == _S91;
        if(_S92)
        {
            uint32_t attempt_1 = attempt_0 + 1U;
            attempt_0 = attempt_1;
            continue;
        }
        uint32_t _S93 = *(&(tensor_4)[_S90]);
        uint32_t _S94 = *(&(tensor_4)[_S91]);
        Vector<uint32_t, 2>  _S95 = noiseEnergy_0(tensor_4, _S84, _S93, _S94, _S88, size_6);
        Vector<uint32_t, 2>  _S96 = noiseEnergy_0(tensor_4, _S88, _S94, _S93, _S84, size_6);
        bool _S97 = (_S95.y + _S96.y) < (_S95.x + _S96.x);
        if(_S97)
        {
            *(&(tensor_4)[_S90]) = _S94;
            *(&(tensor_4)[_S91]) = _S93;
        }
        uint32_t attempt_1 = attempt_0 + 1U;
        attempt_0 = attempt_1;
    }
    return;
}

void _noiseSweep(void* _S98, void* entryPointParams_1, void* _S99)
{
    ComputeThreadVaryingInput * _S100 = (slang_bit_cast<ComputeThreadVaryingInput *>(_S98));
    Vector<uint32_t, 3>  _S101 = _S100->groupID * Vector<uint32_t, 3> (64U, 1U, 1U) + _S100->groupThreadID;
    uint32_t _S102 = _S101.x;
    bool _S103 = _S102 < ((slang_bit_cast<EntryPointParams_1*>(entryPointParams_1))->size_1 / 16U * ((slang_bit_cast<EntryPointParams_1*>(entryPointParams_1))->size_1 / 16U) * 2U);
    if(_S103)
    {
        noiseSweepBlock_0((slang_bit_cast<EntryPointParams_1*>(entryPointParams_1))->tensor_1, (slang_bit_cast<EntryPointParams_1*>(entryPointParams_1))->sweep_0, (slang_bit_cast<EntryPointParams_1*>(entryPointParams_1))->colour_0, _S102, (slang_bit_cast<EntryPointParams_1*>(entryPointParams_1))->size_1);
    }
    return;
}

static Random Random_x24init_0(uint32_t state_0, float value_0)
{
    Random _S104;
    (&_S104)->state = state_0;
    (&_S104)->value = value_0;
    return _S104;
}

SLANG_PRELUDE_EXPORT
Random pcg(uint32_t state_1)
{
    uint32_t _S105 = hash(state_1);
    float value_1 = float(_S105 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S105, value_1);
}

SLANG_PRELUDE_EXPORT
Vector<uint32_t, 2>  noiseOffset(uint32_t k_2, uint32_t size_7)
{
    return ((Vector<uint32_t, 2> (k_2 * 3242174889U, k_2 * 2447445414U) >> ((Vector<uint32_t, 2> )16U)) * (Vector<uint32_t, 2> )size_7) >> ((Vector<uint32_t, 2> )16U);
}

SLANG_PRELUDE_EXPORT
uint32_t noiseOrigin(Vector<uint32_t, 2>  p_0, uint32_t k_3)
{
    uint32_t _S106 = ((p_0.x) >> 11U) | (((p_0.y) >> 11U) << 4U);
    uint32_t _S107 = 8192U + (k_3 >> 10U) + (_S106 << 20U);
    uint32_t _S108 = (fkBlueNoiseSize());
    Vector<uint32_t, 2>  _S109 = noiseOffset(_S107, _S108);
    Vector<uint32_t, 2>  _S110 = (p_0 + _S109) & ((Vector<uint32_t, 2> )2047U);
    return ((_S110.x) | ((_S110.y) << 11U)) | ((k_3 & 1023U) << 22U);
}

SLANG_PRELUDE_EXPORT
uint32_t noiseAddress(uint32_t origin_0, uint32_t bounce_0)
{
    Vector<uint32_t, 2>  _S111 = Vector<uint32_t, 2> (origin_0 & 2047U, (origin_0 >> 11U) & 2047U);
    uint32_t _S112 = 64U + bounce_0 * 17U;
    uint32_t _S113 = (fkBlueNoiseSize());
    Vector<uint32_t, 2>  _S114 = noiseOffset(_S112, _S113);
    Vector<uint32_t, 2>  _S115 = (_S111 + _S114) & ((Vector<uint32_t, 2> )2047U);
    return ((_S115.x) | ((_S115.y) << 11U)) | ((origin_0 >> 22U) << 22U);
}

static uint32_t noiseTexel_0(uint32_t address_0, uint32_t variable_0)
{
    uint32_t _S116 = address_0 >> 22U;
    uint32_t _S117 = _S116 / 32U;
    uint32_t _S118 = (fkBlueNoiseSize());
    uint32_t _S119 = variable_0 & 2147483647U;
    uint32_t _S120 = stream(_S117, _S119);
    Vector<uint32_t, 2>  _S121 = Vector<uint32_t, 2> (address_0 & 2047U, (address_0 >> 11U) & 2047U);
    Vector<uint32_t, 2>  _S122 = noiseOffset(_S119, _S118);
    Vector<uint32_t, 2>  _S123 = _S121 + _S122;
    Vector<uint32_t, 2>  _S124 = noiseOffset(4096U + _S117, _S118);
    Vector<uint32_t, 2>  _S125 = (_S123 + _S124 + Vector<uint32_t, 2> (_S120, _S120 >> 16U)) & ((Vector<uint32_t, 2> )(_S118 - 1U));
    uint32_t _S126 = (fkBlueNoise((_S125.x), (_S125.y), ((_S116 + ((_S117 * 2654435769U) >> 27U)) % 32U)));
    return _S126;
}

static float noiseValue_0(uint32_t rank_0)
{
    return (float(rank_0 & 65535U) + 0.5f) / 6.5536e+04f;
}

SLANG_PRELUDE_EXPORT
Random draw(uint32_t address_1, uint32_t variable_1)
{
    uint32_t _S127 = noiseTexel_0(address_1, variable_1);
    bool _S128 = (variable_1 & 2147483648U) != 0U;
    bool _S129 = _S127 == 4294967295U;
    if(_S129)
    {
        uint32_t _S130 = stream(address_1, variable_1 & 2147483647U);
        Random _S131 = pcg(_S130);
        if(_S128)
        {
            Random _S132 = pcg(_S131.state);
            return Random_x24init_0(address_1, _S132.value);
        }
        return Random_x24init_0(address_1, _S131.value);
    }
    uint32_t _S133 = _slang_select(_S128, 16U,0U);
    float _S134 = noiseValue_0(_S127 >> _S133);
    return Random_x24init_0(address_1, _S134);
}

SLANG_PRELUDE_EXPORT
Vector<float, 2>  drawPair(uint32_t address_2, uint32_t variable_2)
{
    uint32_t _S135 = noiseTexel_0(address_2, variable_2);
    bool _S136 = _S135 == 4294967295U;
    if(_S136)
    {
        uint32_t _S137 = stream(address_2, variable_2);
        Random _S138 = pcg(_S137);
        Random _S139 = pcg(_S138.state);
        return Vector<float, 2> (_S138.value, _S139.value);
    }
    float _S140 = noiseValue_0(_S135);
    float _S141 = noiseValue_0(_S135 >> 16U);
    return Vector<float, 2> (_S140, _S141);
}

SLANG_PRELUDE_EXPORT
void noiseStart_Thread(ComputeThreadVaryingInput* varyingInput, void* entryPointParams, void* globalParams)
{
    _noiseStart(varyingInput, entryPointParams, globalParams);
}
SLANG_PRELUDE_EXPORT
void noiseStart_Group(ComputeVaryingInput* varyingInput, void* entryPointParams, void* globalParams)
{
    ComputeThreadVaryingInput threadInput = {};
    threadInput.groupID = varyingInput->startGroupID;
    for (uint32_t x = 0; x < 64; ++x)
    {
        threadInput.groupThreadID.x = x;
        _noiseStart(&threadInput, entryPointParams, globalParams);
    }
}
SLANG_PRELUDE_EXPORT
void noiseStart(ComputeVaryingInput* varyingInput, void* entryPointParams, void* globalParams)
{
    ComputeVaryingInput vi = *varyingInput;
    ComputeVaryingInput groupVaryingInput = {};
    for (uint32_t z = vi.startGroupID.z; z < vi.endGroupID.z; ++z)
    {
        groupVaryingInput.startGroupID.z = z;
        for (uint32_t y = vi.startGroupID.y; y < vi.endGroupID.y; ++y)
        {
            groupVaryingInput.startGroupID.y = y;
            for (uint32_t x = vi.startGroupID.x; x < vi.endGroupID.x; ++x)
            {
                groupVaryingInput.startGroupID.x = x;
                noiseStart_Group(&groupVaryingInput, entryPointParams, globalParams);
            }
        }
    }
}
SLANG_PRELUDE_EXPORT
void noiseSweep_Thread(ComputeThreadVaryingInput* varyingInput, void* entryPointParams, void* globalParams)
{
    _noiseSweep(varyingInput, entryPointParams, globalParams);
}
SLANG_PRELUDE_EXPORT
void noiseSweep_Group(ComputeVaryingInput* varyingInput, void* entryPointParams, void* globalParams)
{
    ComputeThreadVaryingInput threadInput = {};
    threadInput.groupID = varyingInput->startGroupID;
    for (uint32_t x = 0; x < 64; ++x)
    {
        threadInput.groupThreadID.x = x;
        _noiseSweep(&threadInput, entryPointParams, globalParams);
    }
}
SLANG_PRELUDE_EXPORT
void noiseSweep(ComputeVaryingInput* varyingInput, void* entryPointParams, void* globalParams)
{
    ComputeVaryingInput vi = *varyingInput;
    ComputeVaryingInput groupVaryingInput = {};
    for (uint32_t z = vi.startGroupID.z; z < vi.endGroupID.z; ++z)
    {
        groupVaryingInput.startGroupID.z = z;
        for (uint32_t y = vi.startGroupID.y; y < vi.endGroupID.y; ++y)
        {
            groupVaryingInput.startGroupID.y = y;
            for (uint32_t x = vi.startGroupID.x; x < vi.endGroupID.x; ++x)
            {
                groupVaryingInput.startGroupID.x = x;
                noiseSweep_Group(&groupVaryingInput, entryPointParams, globalParams);
            }
        }
    }
}
