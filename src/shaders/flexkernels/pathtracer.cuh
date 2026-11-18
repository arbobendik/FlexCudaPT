#pragma once
#define Matrix SlangMatrix
#include "slang-cuda-prelude.h"

static __device__ bool all_0(bool2  x_0)
{
    bool result_0 = true;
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

static __device__ uint previousSeed_0(int2  q_0)
{
    bool _S1 = all_0(q_0 >= make_int2 (int(0)));
    bool _S2;
    if(_S1)
    {
        uint2  _S3 = (fcptRenderSize());
        int2  _S4 = make_int2 ((int)_S3.x, (int)_S3.y);
        _S2 = all_0(q_0 < _S4);
    }
    else
    {
        _S2 = false;
    }
    uint seed_0;
    if(_S2)
    {
        uint4  _S5 = (fcptReservoirPrevious((q_0), (0U)));
        uint _S6 = _S5.x;
        bool _S7 = (U32_asfloat((_S5.z))) > 0.0f;
        uint _S8 = _slang_select(_S7, _S6,0U);
        seed_0 = _S8;
    }
    else
    {
        seed_0 = 0U;
    }
    return seed_0;
}

__device__ uint hash(uint x_1)
{
    uint _S9 = x_1 * 747796405U + 2891336453U;
    uint _S10 = ((_S9 >> ((_S9 >> 28U) + 4U)) ^ _S9) * 277803737U;
    return (_S10 >> 22U) ^ _S10;
}

static __device__ int2  partner_0(int2  p_0, uint t_0)
{
    FixedArray<int, 3>  sizes_0 = { {
        int(254), int(230), int(210)
    } };
    uint _S11 = (fcptFrame());
    uint _S12 = hash(_S11 * 3U + t_0);
    int2  _S13 = make_int2 (int(1));
    int2  _S14 = make_int2 (int(-1));
    bool2  _S15 = make_bool2 ((_S12 & 1U) != 0U, (_S12 & 2U) != 0U);
    int2  _S16 = _slang_select(_S15, _S14,_S13);
    bool _S17 = (_S12 & 4U) != 0U;
    int2  _S18 = make_int2 (int((_S12 >> 8U) & 255U), int((_S12 >> 16U) & 255U));
    int2  _S19 = int2 {p_0.y, p_0.x};
    int2  _S20 = _slang_select(_S17, _S19,p_0);
    int2  _S21 = _S20 % make_int2 (sizes_0[t_0]);
    int2  _S22 = make_int2 (sizes_0[t_0]) - _S21;
    bool2  _S23 = _S16 < make_int2 (int(0));
    int2  _S24 = _slang_select(_S23, _S22,_S21);
    int2  _S25 = (_S24 + _S18) % make_int2 (sizes_0[t_0]);
    int4  _S26 = (fcptPairing((_S25), (t_0)));
    int2  _S27 = int2 {_S26.x, _S26.y} * _S16;
    int2  _S28 = int2 {_S27.y, _S27.x};
    int2  _S29 = _slang_select(_S17, _S28,_S27);
    return p_0 + _S29;
}

struct Domain
{
    float3  x0;
    float3  x1;
    FKHit hit;
    float width;
    float spread;
};

struct ShiftJob
{
    Domain dom;
    Reservoir r;
};

static __device__ bool any_0(bool2  x_2)
{
    bool result_1 = false;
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
            result_1 = true;
        }
        else
        {
            result_1 = (bool((_slang_vector_get_element(x_2, i_1))));
        }
        i_1 = i_1 + int(1);
    }
    return result_1;
}

static __device__ bool spatialJob_0(int2  p_1, uint t_1, ShiftJob * job_0, bool target_0)
{
    bool _S30 = t_1 > 2U;
    bool _S31;
    if(_S30)
    {
        _S31 = true;
    }
    else
    {
        uint2  _S32 = (fcptRenderSize());
        int2  _S33 = make_int2 ((int)_S32.x, (int)_S32.y);
        _S31 = any_0(p_1 >= _S33);
    }
    if(_S31)
    {
        return false;
    }
    Reservoir _S34 = (fcptLoadReservoirTemporal((p_1)));
    job_0->r = _S34;
    int2  _S35 = partner_0(p_1, t_1);
    bool _S36 = !target_0;
    if(_S36)
    {
        bool _S37 = ((&job_0->r)->w) > 0.0f;
        if(_S37)
        {
            _S31 = all_0(_S35 >= make_int2 (int(0)));
        }
        else
        {
            _S31 = false;
        }
        if(_S31)
        {
            uint2  _S38 = (fcptRenderSize());
            int2  _S39 = make_int2 ((int)_S38.x, (int)_S38.y);
            _S31 = all_0(_S35 < _S39);
        }
        else
        {
            _S31 = false;
        }
        return _S31;
    }
    bool _S40 = ((&job_0->r)->w) > 0.0f;
    if(_S40)
    {
        bool _S41 = (fcptStoredDomainTemporal((_S35), ((&job_0->r)->seed), (&job_0->dom)));
        _S31 = _S41;
    }
    else
    {
        _S31 = false;
    }
    return _S31;
}

static __device__ uint extractBits_0(uint e_0, uint offset_0, uint count_0)
{
    return (e_0 >> offset_0) & ((1U << count_0) - 1U);
}

static __device__ uint clamp_0(uint x_3, uint minBound_0, uint maxBound_0)
{
    return (U32_min(((U32_max((x_3), (minBound_0)))), (maxBound_0)));
}

static __device__ uint shiftBin_0(Reservoir * r_0)
{
    uint _S42 = r_0->path;
    uint _S43 = extractBits_0(r_0->path, 10U, 2U);
    bool _S44 = _S43 == 2U;
    bool _S45;
    if(_S44)
    {
        uint _S46 = extractBits_0(_S42, 12U, 3U);
        _S45 = _S46 == 4U;
    }
    else
    {
        _S45 = false;
    }
    uint _S47 = _slang_select(_S45, 4U,_S43);
    uint _S48 = extractBits_0(_S42, 5U, 5U);
    uint _S49 = extractBits_0(_S42, 0U, 5U);
    uint _S50 = _S49 + 1U;
    bool _S51 = _S43 == 0U;
    uint _S52 = _slang_select(_S51, _S50,_S48);
    return _S47 * 8U + clamp_0(_S52, 1U, 8U) - 1U;
}

static __device__ void spatialBins_0(int2  p_2, FixedArray<uint, 3>  * _S53)
{
    FixedArray<uint, 3>  _S54 = { {
        40U, 40U, 40U
    } };
    FixedArray<uint, 3>  bins_0;
    bins_0[int(0)] = 40U;
    bins_0[int(1)] = 40U;
    bins_0[int(2)] = 40U;
    uint t_2 = 0U;
    for(;;)
    {
        uint _S55 = (fcptRestirNeighbours());
        if(t_2 < _S55)
        {
        }
        else
        {
            break;
        }
        ShiftJob _S56 = (ShiftJob{});
        ShiftJob job_1 = _S56;
        bool _S57 = spatialJob_0(p_2, t_2, &job_1, false);
        if(_S57)
        {
            Reservoir _S58 = (&job_1)->r;
            uint _S59 = shiftBin_0(&_S58);
            bins_0[t_2] = _S59;
        }
        uint t_3 = t_2 + 1U;
        t_2 = t_3;
    }
    *_S53 = bins_0;
    return;
}

static __device__ uint queuedShift_0(uint3  workgroup_id_0, uint local_invocation_index_0)
{
    uint _S60 = workgroup_id_0.y * 65535U + workgroup_id_0.x;
    uint bin_0 = 0U;
    uint group_0 = _S60;
    uint start_0 = 0U;
    for(;;)
    {
        if(bin_0 < 40U)
        {
        }
        else
        {
            break;
        }
        uint _S61 = (fcptQueuedShifts((3U + bin_0)));
        uint _S62 = (_S61 + 63U) / 64U;
        bool _S63 = group_0 < _S62;
        if(_S63)
        {
            uint _S64 = group_0 * 64U + local_invocation_index_0;
            bool _S65 = _S64 < _S61;
            if(_S65)
            {
                uint _S66 = (fcptQueuedShifts((83U + start_0 + _S64)));
                return _S66;
            }
            return 4294967295U;
        }
        uint group_1 = group_0 - _S62;
        uint start_1 = start_0 + _S61;
        uint bin_1 = bin_0 + 1U;
        bin_0 = bin_1;
        group_0 = group_1;
        start_0 = start_1;
    }
    return 4294967295U;
}

static __device__ void queueShifts_0(int2  p_3, FixedArray<uint, 3>  * bins_1, uint3  global_invocation_id_0, uint local_invocation_index_1)
{
    uint bin_2;
    uint start_2;
    uint t_4 = 0U;
    for(;;)
    {
        if(t_4 < 3U)
        {
        }
        else
        {
            break;
        }
        uint _S67 = (*bins_1)[t_4];
        bool _S68 = ((*bins_1)[t_4]) < 40U;
        if(_S68)
        {
            bin_2 = 0U;
            start_2 = 0U;
            for(;;)
            {
                if(bin_2 < _S67)
                {
                }
                else
                {
                    break;
                }
                uint _S69 = (fcptQueueCountLoad((bin_2)));
                uint start_3 = start_2 + _S69;
                uint bin_3 = bin_2 + 1U;
                bin_2 = bin_3;
                start_2 = start_3;
            }
            uint _S70 = (fcptQueueCursorAdd((_S67), (1U)));
            fcptQueueJobStore((start_2 + _S70), ((uint(p_3.x) | (uint(p_3.y) << 14U)) | (t_4 << 28U)));
        }
        uint t_5 = t_4 + 1U;
        t_4 = t_5;
    }
    bool _S71 = all_0(uint2 {global_invocation_id_0.x, global_invocation_id_0.y} == make_uint2 (0U));
    if(_S71)
    {
        bin_2 = 0U;
        start_2 = 0U;
        for(;;)
        {
            if(bin_2 < 40U)
            {
            }
            else
            {
                break;
            }
            uint _S72 = (fcptQueueCountLoad((bin_2)));
            uint groups_0 = start_2 + (_S72 + 63U) / 64U;
            uint bin_4 = bin_2 + 1U;
            bin_2 = bin_4;
            start_2 = groups_0;
        }
        fcptQueueDispatchStore(((U32_min((start_2), (65535U)))), ((start_2 + 65534U) / 65535U), (1U));
    }
    return;
}

static __device__ int2  storedNeighbor_0(int2  p_4)
{
    int2  _S73 = (fcptLoadTemporalNeighbor((p_4)));
    return _S73;
}

static __device__ FKHit Hit_x24init_0(float2  uv_0, uint instance_index_0, uint triangle_index_0, uint is_point_light_0, float distance_0)
{
    FKHit _S74;
    (&_S74)->uv = uv_0;
    (&_S74)->instance_index = instance_index_0;
    (&_S74)->triangle_index = triangle_index_0;
    (&_S74)->is_point_light = is_point_light_0;
    (&_S74)->distance = distance_0;
    return _S74;
}

static __device__ Domain Domain_x24init_0(float3  x0_0, float3  x1_0, FKHit * hit_0, float width_0, float spread_0)
{
    Domain _S75;
    (&_S75)->x0 = x0_0;
    (&_S75)->x1 = x1_0;
    (&_S75)->hit = *hit_0;
    (&_S75)->width = width_0;
    (&_S75)->spread = spread_0;
    return _S75;
}

static __device__ bool all_1(bool3  x_4)
{
    bool result_2 = true;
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
        if(result_2)
        {
            result_2 = (bool((_slang_vector_get_element(x_4, i_2))));
        }
        else
        {
            result_2 = false;
        }
        i_2 = i_2 + int(1);
    }
    return result_2;
}

static __device__ bool sameDomain_0(Domain * a_0, Domain * b_0)
{
    bool _S76 = all_1((a_0->x0) == (b_0->x0));
    bool _S77;
    if(_S76)
    {
        _S77 = ((&a_0->hit)->instance_index) == ((&b_0->hit)->instance_index);
    }
    else
    {
        _S77 = false;
    }
    if(_S77)
    {
        _S77 = ((&a_0->hit)->triangle_index) == ((&b_0->hit)->triangle_index);
    }
    else
    {
        _S77 = false;
    }
    if(_S77)
    {
        _S77 = all_0(((&a_0->hit)->uv) == ((&b_0->hit)->uv));
    }
    else
    {
        _S77 = false;
    }
    return _S77;
}

static __device__ bool temporalJob_0(int2  p_5, int2  q_1, uint t_6, ShiftJob * job_2, bool target_1)
{
    bool _S78 = t_6 > 1U;
    bool _S79;
    if(_S78)
    {
        _S79 = true;
    }
    else
    {
        uint2  _S80 = (fcptRenderSize());
        int2  _S81 = make_int2 ((int)_S80.x, (int)_S80.y);
        _S79 = any_0(p_5 >= _S81);
    }
    if(_S79)
    {
        _S79 = true;
    }
    else
    {
        bool _S82 = (fcptSceneUnchanged());
        _S79 = _S82;
    }
    if(_S79)
    {
        _S79 = true;
    }
    else
    {
        _S79 = (q_1.x) < int(0);
    }
    if(_S79)
    {
        return false;
    }
    bool _S83 = t_6 == 0U;
    if(_S83)
    {
        Reservoir _S84 = (fcptLoadReservoirPrevious((q_1)));
        job_2->r = _S84;
        bool _S85 = ((&job_2->r)->w) > 0.0f;
        if(_S85)
        {
            bool _S86 = !target_1;
            if(_S86)
            {
                _S79 = true;
            }
            else
            {
                bool _S87 = (fcptStoredDomainInitial((p_5), ((&job_2->r)->seed), (&job_2->dom)));
                _S79 = _S87;
            }
        }
        else
        {
            _S79 = false;
        }
        return _S79;
    }
    Reservoir _S88 = (fcptLoadReservoirInitial((p_5)));
    job_2->r = _S88;
    bool _S89 = !target_1;
    if(_S89)
    {
        bool _S90 = (fcptPreviousScenes());
        _S79 = _S90;
    }
    else
    {
        _S79 = false;
    }
    if(_S79)
    {
        return ((&job_2->r)->w) > 0.0f;
    }
    Domain _S91 = (fcptPreviousDomain((q_1), ((&job_2->r)->seed)));
    job_2->dom = _S91;
    float3  _S92 = make_float3 (0.0f);
    FKHit _S93 = Hit_x24init_0(make_float2 (0.0f), 0U, 0U, 0U, 0.0f);
    Domain _S94 = Domain_x24init_0(_S92, _S92, &_S93, 0.0f, 0.0f);
    Domain own_0 = _S94;
    bool _S95 = ((&job_2->r)->w) > 0.0f;
    if(_S95)
    {
        bool _S96 = (fcptPreviousScenes());
        if(_S96)
        {
            _S79 = true;
        }
        else
        {
            bool _S97 = (fcptStoredDomainInitial((p_5), ((&job_2->r)->seed), (&own_0)));
            if(_S97)
            {
                Domain _S98 = job_2->dom;
                Domain _S99 = own_0;
                bool _S100 = sameDomain_0(&_S98, &_S99);
                _S79 = _S100;
            }
            else
            {
                _S79 = false;
            }
            _S79 = !_S79;
        }
    }
    else
    {
        _S79 = false;
    }
    return _S79;
}

static __device__ void temporalBins_0(int2  p_6, FixedArray<uint, 3>  * _S101)
{
    FixedArray<uint, 3>  _S102 = { {
        40U, 40U, 40U
    } };
    FixedArray<uint, 3>  bins_2;
    bins_2[int(0)] = 40U;
    bins_2[int(1)] = 40U;
    bins_2[int(2)] = 40U;
    int2  _S103 = storedNeighbor_0(p_6);
    uint t_7 = 0U;
    for(;;)
    {
        if(t_7 < 2U)
        {
        }
        else
        {
            break;
        }
        ShiftJob _S104 = (ShiftJob{});
        ShiftJob job_3 = _S104;
        bool _S105 = temporalJob_0(p_6, _S103, t_7, &job_3, false);
        if(_S105)
        {
            Reservoir _S106 = (&job_3)->r;
            uint _S107 = shiftBin_0(&_S106);
            bins_2[t_7] = _S107;
        }
        uint t_8 = t_7 + 1U;
        t_7 = t_8;
    }
    *_S101 = bins_2;
    return;
}

static __device__ void countShifts_0(FixedArray<uint, 3>  * bins_3, uint local_invocation_index_2)
{
    uint t_9 = 0U;
    for(;;)
    {
        if(t_9 < 3U)
        {
        }
        else
        {
            break;
        }
        uint _S108 = (*bins_3)[t_9];
        bool _S109 = ((*bins_3)[t_9]) < 40U;
        if(_S109)
        {
            uint _S110 = (fcptQueueCountAdd((_S108), (1U)));
        }
        uint t_10 = t_9 + 1U;
        t_9 = t_10;
    }
    return;
}

struct Selection
{
    Reservoir r;
    float w_sum;
    float3  color;
    uint random_state;
    float3  glow;
    bool sums;
};

static __device__ Shift Shift_x24init_0(float3  f_0, float jac_0)
{
    Shift _S111;
    (&_S111)->f = f_0;
    (&_S111)->jac = jac_0;
    return _S111;
}

static __device__ Shift passWalk_0(Domain * dom_0, Reservoir * r_1, bool replay_0, float scale_0, Selection * sel_0)
{
    Shift _S112 = (fcptWalk((*dom_0), (*r_1), (replay_0), (scale_0), (sel_0)));
    return _S112;
}

static __device__ Shift passShift_0(Domain * dom_1, Reservoir * r_2)
{
    Selection _S113 = (Selection{});
    Selection sel_1 = _S113;
    bool _S114 = (r_2->w) <= 0.0f;
    if(_S114)
    {
        return Shift_x24init_0(make_float3 (0.0f), 0.0f);
    }
    Shift _S115 = passWalk_0(dom_1, r_2, true, 0.0f, &sel_1);
    return _S115;
}

static __device__ float2  pixelOf_0(float3  position_0, bool previous_0)
{
    float2  _S116 = (fcptPixelOf((position_0), (previous_0)));
    return _S116;
}

static __device__ bool previousValid_0(int2  q_2)
{
    bool _S117 = all_0(q_2 >= make_int2 (int(0)));
    bool _S118;
    if(_S117)
    {
        uint2  _S119 = (fcptRenderSize());
        int2  _S120 = make_int2 ((int)_S119.x, (int)_S119.y);
        _S118 = all_0(q_2 < _S120);
    }
    else
    {
        _S118 = false;
    }
    if(_S118)
    {
        uint4  _S121 = (fcptReservoirPrevious((q_2), (0U)));
        _S118 = (U32_asfloat((_S121.w))) > 0.0f;
    }
    else
    {
        _S118 = false;
    }
    return _S118;
}

static __device__ float2  floor_0(float2  x_5)
{
    float2  result_3;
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
        *_slang_vector_get_element_ptr(&result_3, i_3) = (F32_floor((_slang_vector_get_element(x_5, i_3))));
        i_3 = i_3 + int(1);
    }
    return result_3;
}

static __device__ float dot_0(float3  x_6, float3  y_0)
{
    return x_6.x * y_0.x + x_6.y * y_0.y + x_6.z * y_0.z;
}

static __device__ float length_0(float3  x_7)
{
    return (F32_sqrt((dot_0(x_7, x_7))));
}

static __device__ float distance_1(float3  x_8, float3  y_1)
{
    return length_0(x_8 - y_1);
}

static __device__ int2  temporalNeighbor_0(int2  p_7, Domain * dom_2, uint seed_1)
{
    bool _S122 = previousValid_0(p_7);
    bool _S123;
    if(_S122)
    {
        Domain _S124 = (fcptPreviousDomain((p_7), (seed_1)));
        Domain _S125 = _S124;
        bool _S126 = sameDomain_0(&_S125, dom_2);
        _S123 = _S126;
    }
    else
    {
        _S123 = false;
    }
    if(_S123)
    {
        return p_7;
    }
    uint _S127 = (&dom_2->hit)->instance_index;
    bool _S128 = ((&dom_2->hit)->instance_index) == 4294967295U;
    if(_S128)
    {
        return make_int2 (int(-1));
    }
    float3  _S129 = dom_2->x1;
    float2  _S130 = pixelOf_0(dom_2->x1, true);
    float2  _S131 = floor_0(_S130);
    int2  _S132 = make_int2 ((int)_S131.x, (int)_S131.y);
    bool _S133 = previousValid_0(_S132);
    bool _S134 = !_S133;
    if(_S134)
    {
        return make_int2 (int(-1));
    }
    uint4  _S135 = (fcptReservoirPrevious((_S132), (0U)));
    Domain _S136 = (fcptPreviousDomain((_S132), (_S135.x)));
    bool _S137 = (_S136.hit.instance_index) == _S127;
    if(_S137)
    {
        float _S138 = distance_1(_S136.x1, _S129);
        float _S139 = (&dom_2->hit)->distance * 8.0f;
        uint2  _S140 = (fcptRenderSize());
        _S123 = _S138 <= (_S139 / float(_S140.x));
    }
    else
    {
        _S123 = false;
    }
    if(_S123)
    {
        return _S132;
    }
    int2  _S141 = p_7 + _S132;
    float2  _S142 = make_float2 ((float)_S141.x, (float)_S141.y);
    float2  _S143 = _S142 + make_float2 (1.0f);
    float2  _S144 = pixelOf_0(_S136.x1, false);
    float2  _S145 = floor_0(_S143 - _S144);
    int2  _S146 = make_int2 ((int)_S145.x, (int)_S145.y);
    int2  _S147 = make_int2 (int(-1));
    bool _S148 = previousValid_0(_S146);
    int2  _S149 = _slang_select(_S148, _S146,_S147);
    return _S149;
}

static __device__ Shift temporalShiftAt_0(int2  p_8, int2  q_3, uint t_11)
{
    ShiftJob _S150 = (ShiftJob{});
    ShiftJob job_4 = _S150;
    bool _S151 = temporalJob_0(p_8, q_3, t_11, &job_4, true);
    bool _S152 = !_S151;
    if(_S152)
    {
        return Shift_x24init_0(make_float3 (0.0f), 0.0f);
    }
    Shift _S153;
    if(t_11 == 1U)
    {
        Shift _S154 = (fcptShiftPrevious(((&job_4)->dom), ((&job_4)->r)));
        _S153 = _S154;
    }
    else
    {
        Domain _S155 = (&job_4)->dom;
        Reservoir _S156 = (&job_4)->r;
        Shift _S157 = passShift_0(&_S155, &_S156);
        _S153 = _S157;
    }
    return _S153;
}

static __device__ int2  sampleNeighbor_0(int2  p_9, uint seed_2)
{
    bool _S158 = (fcptSceneUnchanged());
    if(_S158)
    {
        int2  _S159 = make_int2 (int(-1));
        bool _S160 = previousValid_0(p_9);
        int2  _S161 = _slang_select(_S160, p_9,_S159);
        return _S161;
    }
    float3  _S162 = make_float3 (0.0f);
    FKHit _S163 = Hit_x24init_0(make_float2 (0.0f), 0U, 0U, 0U, 0.0f);
    Domain _S164 = Domain_x24init_0(_S162, _S162, &_S163, 0.0f, 0.0f);
    Domain dom_3 = _S164;
    uint2  _S165 = (fcptRenderSize());
    int2  _S166 = make_int2 ((int)_S165.x, (int)_S165.y);
    bool _S167 = any_0(p_9 >= _S166);
    bool _S168;
    if(_S167)
    {
        _S168 = true;
    }
    else
    {
        bool _S169 = (fcptStoredDomainInitial((p_9), (seed_2), (&dom_3)));
        _S168 = !_S169;
    }
    if(_S168)
    {
        return make_int2 (int(-1));
    }
    Domain _S170 = dom_3;
    int2  _S171 = temporalNeighbor_0(p_9, &_S170, seed_2);
    return _S171;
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

static __device__ bool wrongSide_0(bool is_inside_0, bool refracted_0, float3  dir_0, float3  geometry_n_0)
{
    return (is_inside_0 == refracted_0) != ((dot_0(dir_0, geometry_n_0)) > 0.0f);
}

static __device__ FKRay Ray_x24init_0(float3  origin_0, float3  unit_direction_0)
{
    FKRay _S172;
    (&_S172)->origin = origin_0;
    (&_S172)->unit_direction = unit_direction_0;
    return _S172;
}

static __device__ float3  skyRadiance_0(float3  origin_1, FKSurface * surface_0, bool is_inside_1, float3  dir_1, ShadowContext * context_0, uint random_state_0)
{
    bool _S173 = wrongSide_0(is_inside_1, false, dir_1, surface_0->geometry_n);
    bool _S174 = is_inside_1 != _S173;
    float _S175 = surface_0->geometry_offset;
    float3  _S176 = surface_0->smooth_n;
    float3  _S177 = - surface_0->smooth_n;
    float3  _S178 = _slang_select(_S174, _S177,_S176);
    FKRay _S179 = Ray_x24init_0(origin_1 + make_float3 (_S175) * _S178, dir_1);
    bool _S180 = (dot_0(context_0->side, dir_1)) > 0.0f;
    bool _S181 = (fcptWorldReadsPath());
    float3  _S182;
    if(_S181)
    {
        _S182 = make_float3 (1.0f);
    }
    else
    {
        float3  _S183 = (fcptEnvMapSample((dir_1), (0U), (3U)));
        _S182 = _S183;
    }
    float3  _S184 = context_0->extinction_behind;
    float3  _S185 = context_0->extinction_front;
    float3  _S186 = _slang_select(_S180, _S185,_S184);
    uint _S187 = context_0->fillings.x;
    uint _S188 = context_0->fillings.y;
    uint _S189 = _slang_select(_S180, _S188,_S187);
    uint _S190 = context_0->depth;
    uint _S191 = context_0->lobe;
    bool _S192 = context_0->surface;
    bool _S193;
    if(_S192)
    {
        _S193 = !context_0->fiber;
    }
    else
    {
        _S193 = false;
    }
    float _S194 = context_0->length;
    float _S195 = context_0->width;
    FKHit _S196 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    float3  _S197 = (fcptShadowTransmittanceIn((_S179), (4.294967296e+09f), (_S186), (_S189), (random_state_0), (_S190), (_S191), (_S193), (_S194), (_S195), (_S196), (_S196)));
    return _S182 * _S197;
}

static __device__ uint searchCDF_0(uint2  start_4, uint2  step_0, uint count_1, float u_0)
{
    uint _S198 = count_1 - 1U;
    uint low_0 = 0U;
    uint high_0 = _S198;
    for(;;)
    {
        if(low_0 < high_0)
        {
        }
        else
        {
            break;
        }
        uint _S199 = (low_0 + high_0) / 2U;
        float4  _S200 = (fcptEnvironmentCdf((start_4 + step_0 * make_uint2 (_S199))));
        bool _S201 = (_S200.x) > u_0;
        if(_S201)
        {
            high_0 = _S199;
        }
        else
        {
            uint _S202 = _S199 + 1U;
            low_0 = _S202;
        }
    }
    return low_0;
}

static __device__ float3  skyFrame_0(float3  dir_2)
{
    float3  _S203 = make_float3 (- dir_2.x, dir_2.z, dir_2.y);
    bool _S204 = ((true));
    float3  _S205 = _slang_select(_S204, _S203,dir_2);
    return _S205;
}

__device__ float shadowLength(float3  shadow_0)
{
    return length_0(shadow_0) * 0.99989998340606689f;
}

static __device__ float3  lightTransmittance_0(float3  origin_2, float3  smooth_n_0, float geometry_offset_0, float3  light_dir_0, ShadowContext * context_1, uint random_state_1, FKHit * light_0)
{
    float3  _S206 = ((((light_dir_0)) * make_float3(rnorm3df(((light_dir_0)).x, ((light_dir_0)).y, ((light_dir_0)).z))));
    bool _S207 = (dot_0(smooth_n_0, _S206)) < 0.0f;
    if(_S207)
    {
        return make_float3 (0.0f);
    }
    float3  _S208 = make_float3 (geometry_offset_0) * smooth_n_0;
    float3  _S209 = origin_2 + _S208;
    FKRay _S210 = Ray_x24init_0(_S209, _S206);
    bool _S211 = (dot_0(context_1->side, light_dir_0 + _S208)) > 0.0f;
    float _S212 = shadowLength(light_dir_0);
    float3  _S213 = context_1->extinction_behind;
    float3  _S214 = context_1->extinction_front;
    float3  _S215 = _slang_select(_S211, _S214,_S213);
    uint _S216 = context_1->fillings.x;
    uint _S217 = context_1->fillings.y;
    uint _S218 = _slang_select(_S211, _S217,_S216);
    uint _S219 = context_1->depth;
    uint _S220 = context_1->lobe;
    bool _S221 = context_1->surface;
    bool _S222;
    if(_S221)
    {
        _S222 = !context_1->fiber;
    }
    else
    {
        _S222 = false;
    }
    float _S223 = context_1->length;
    float _S224 = context_1->width;
    FKHit _S225;
    if(context_1->fiber)
    {
        _S225 = context_1->own;
    }
    else
    {
        _S225 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    }
    float3  _S226 = (fcptShadowTransmittanceIn((_S210), (_S212), (_S215), (_S218), (random_state_1), (_S219), (_S220), (_S222), (_S223), (_S224), (_S225), (*light_0)));
    return _S226;
}

__device__ float sine(float c_0)
{
    return (F32_sqrt(((F32_max((1.0f - c_0 * c_0), (0.0f))))));
}

__device__ float cosSubClamped(float sin_a_0, float cos_a_0, float sin_b_0, float cos_b_0)
{
    float _S227 = cos_a_0 * cos_b_0 + sin_a_0 * sin_b_0;
    bool _S228 = cos_a_0 > cos_b_0;
    float _S229 = _slang_select(_S228, 1.0f,_S227);
    return _S229;
}

__device__ float importance(LightNode node_0, float3  p_10, float3  normal_0)
{
    float3  _S230 = (node_0.low + node_0.high) * make_float3 (0.5f);
    float3  _S231 = node_0.high - node_0.low;
    float3  _S232 = p_10 - _S230;
    float3  _S233 = ((((_S232)) * make_float3(rnorm3df(((_S232)).x, ((_S232)).y, ((_S232)).z))));
    float _S234 = dot_0(_S232, _S232);
    float _S235 = dot_0(_S231, _S231) / 4.0f;
    float _S236 = (F32_abs((dot_0(node_0.w, _S233))));
    float _S237 = sine(node_0.cos_theta_o);
    float _S238 = (F32_sqrt(((F32_max((1.0f - _S235 / _S234), (0.0f))))));
    bool _S239 = _S234 < _S235;
    float _S240 = _slang_select(_S239, -1.0f,_S238);
    float _S241 = sine(_S240);
    float _S242 = sine(_S236);
    float _S243 = cosSubClamped(_S242, _S236, _S237, node_0.cos_theta_o);
    float _S244 = sine(_S236);
    float _S245 = _S244 * node_0.cos_theta_o - _S236 * _S237;
    bool _S246 = _S236 > (node_0.cos_theta_o);
    float _S247 = _slang_select(_S246, 0.0f,_S245);
    float _S248 = cosSubClamped(_S247, _S243, _S241, _S240);
    bool _S249 = _S248 <= 0.0f;
    if(_S249)
    {
        return 0.0f;
    }
    float _S250 = - dot_0(_S233, normal_0);
    float _S251 = node_0.phi * _S248 / (F32_max((_S234), (length_0(_S231) / 2.0f)));
    float _S252 = sine(_S250);
    float _S253 = cosSubClamped(_S252, _S250, _S241, _S240);
    bool _S254 = (dot_0(normal_0, normal_0)) == 0.0f;
    float _S255 = _slang_select(_S254, 1.0f,_S253);
    return (F32_max((_S251 * _S255), (0.0f)));
}

__device__ __forceinline__ float childShare(LightNode first_0, LightNode second_0, float3  p_11, float3  normal_1, uint child_0)
{
    float _S256 = importance(first_0, p_11, normal_1);
    float _S257 = importance(second_0, p_11, normal_1);
    float2  _S258 = make_float2 (_S256, _S257);
    float _S259 = _slang_vector_get_element(_S258, child_0) / (_S256 + _S257);
    bool _S260 = _slang_vector_get_element(_S258, child_0) > 0.0f;
    float _S261 = _slang_select(_S260, _S259,0.0f);
    return _S261;
}

__device__ float sphereDensity(float3  center_0, float radius_0, float3  p_12)
{
    float3  _S262 = center_0 - p_12;
    float _S263 = radius_0 * radius_0 / dot_0(_S262, _S262);
    bool _S264 = _S263 >= 1.0f;
    if(_S264)
    {
        return 0.07957746833562851f;
    }
    return (1.0f + (F32_sqrt((1.0f - _S263)))) / (6.28318548202514648f * _S263);
}

static __device__ float3  cross_0(float3  left_0, float3  right_0)
{
    float _S265 = left_0.y;
    float _S266 = right_0.z;
    float _S267 = left_0.z;
    float _S268 = right_0.y;
    float _S269 = right_0.x;
    float _S270 = left_0.x;
    return make_float3 (_S265 * _S266 - _S267 * _S268, _S267 * _S269 - _S270 * _S266, _S270 * _S268 - _S265 * _S269);
}

__device__ float solidAngle(float probability_0, float3  normal_2, float3  toward_0)
{
    return 2.0f * probability_0 * (F32_pow((length_0(toward_0)), (3.0f))) / (F32_abs((dot_0(normal_2, toward_0))));
}

static __device__ float lightPdf_0(float3  origin_3, float3  smooth_n_1, float3  start_5, uint j_0, float3  light_point_0)
{
    bool _S271 = j_0 == 4294967295U;
    if(_S271)
    {
        return 0.0f;
    }
    uint4  _S272 = (fcptLightTrail((j_0)));
    uint2  _S273 = uint2 {_S272.x, _S272.y};
    uint n_0 = 0U;
    uint2  trail_0 = _S273;
    float probability_1 = 1.0f;
    for(;;)
    {
        uint4  _S274 = (fcptLightNode((n_0)));
        if((_S274.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S275 = (fcptLightSecond((n_0)));
        uint _S276 = n_0 + 1U;
        LightNode _S277 = (fcptLightBounds((_S276)));
        LightNode _S278 = (fcptLightBounds((_S275)));
        uint _S279 = trail_0.x;
        uint _S280 = _S279 & 1U;
        float _S281 = childShare(_S277, _S278, origin_3, smooth_n_1, _S280);
        float probability_2 = probability_1 * _S281;
        bool _S282 = _S280 == 1U;
        uint _S283 = _slang_select(_S282, _S275,_S276);
        uint _S284 = trail_0.y;
        uint2  _S285 = make_uint2 ((_S279 >> 1U) | (_S284 << 31U), _S284 >> 1U);
        n_0 = _S283;
        trail_0 = _S285;
        probability_1 = probability_2;
    }
    bool _S286 = (fcptSlotLeaf((n_0), (j_0)));
    bool _S287 = !_S286;
    bool _S288;
    if(_S287)
    {
        _S288 = true;
    }
    else
    {
        LightNode _S289 = (fcptLightBounds((n_0)));
        float _S290 = importance(_S289, origin_3, smooth_n_1);
        _S288 = !(_S290 > 0.0f);
    }
    if(_S288)
    {
        _S288 = true;
    }
    else
    {
        bool _S291 = (dot_0(smooth_n_1, smooth_n_1)) > 0.0f;
        if(_S291)
        {
            _S288 = !((dot_0(smooth_n_1, light_point_0 - origin_3)) > 0.0f);
        }
        else
        {
            _S288 = false;
        }
    }
    if(_S288)
    {
        return 0.0f;
    }
    uint4  _S292 = (fcptLightNode((n_0)));
    bool _S293 = (_S292.x) == 2U;
    if(_S293)
    {
        FKLight _S294 = (fcptLight((_S292.y)));
        float _S295 = sphereDensity(_S294.position, _S294.variance, start_5);
        return probability_1 * _S295;
    }
    uint _S296 = _S292.y;
    uint _S297 = (fcptTriangleOffset((_S296)));
    Matrix<float, 3, 3>  _S298 = (fcptWorldTriangle((_S296), (_S297 + _S292.z)));
    float _S299 = solidAngle(probability_1, cross_0(_S298.rows[int(1)] - _S298.rows[int(0)], _S298.rows[int(2)] - _S298.rows[int(0)]), light_point_0 - start_5);
    return _S299;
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

static __device__ Random Random_x24init_0(uint state_0, float value_0)
{
    Random _S300;
    (&_S300)->state = state_0;
    (&_S300)->value = value_0;
    return _S300;
}

__device__ Random pcg(uint state_1)
{
    uint _S301 = hash(state_1);
    float value_1 = float(_S301 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S301, value_1);
}

static __device__ float clamp_1(float x_9, float minBound_1, float maxBound_1)
{
    return (F32_min(((F32_max((x_9), (minBound_1)))), (maxBound_1)));
}

static __device__ uint2  min_0(uint2  x_10, uint2  y_2)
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
        *_slang_vector_get_element_ptr(&result_4, i_4) = (U32_min((_slang_vector_get_element(x_10, i_4)), (_slang_vector_get_element(y_2, i_4))));
        i_4 = i_4 + int(1);
    }
    return result_4;
}

static __device__ float dot_1(float2  x_11, float2  y_3)
{
    return x_11.x * y_3.x + x_11.y * y_3.y;
}

static __device__ float length_1(float2  x_12)
{
    return (F32_sqrt((dot_1(x_12, x_12))));
}

static __device__ float environmentPdf_0(float3  dir_3)
{
    uint2  _S302 = (fcptEnvironmentCdfSize());
    uint2  _S303 = _S302 - make_uint2 (1U, 0U);
    float3  _S304 = skyFrame_0(dir_3);
    float2  _S305 = make_float2 ((F32_atan2((- _S304.z), (- _S304.x))) / 6.28318548202514648f + 0.5f, (F32_acos((clamp_1(_S304.y, -1.0f, 1.0f)))) / 3.14159274101257324f);
    float2  _S306 = make_float2 ((float)_S303.x, (float)_S303.y);
    float2  _S307 = _S305 * _S306;
    uint2  _S308 = make_uint2 ((uint)_S307.x, (uint)_S307.y);
    uint2  _S309 = min_0(_S308, _S303 - make_uint2 (1U));
    float4  _S310 = (fcptEnvironmentCdf((_S309)));
    float _S311 = _S310.y;
    uint _S312 = _S303.x;
    float4  _S313 = (fcptEnvironmentCdf((make_uint2 (_S312, _S309.y))));
    float _S314 = _S311 * _S313.y;
    return _S314 * float(_S312 * _S303.y) / (19.73921012878417969f * length_1(float2 {_S304.x, _S304.z}));
}

static __device__ float3  negate_0(float3  x_13)
{
    return - x_13;
}

static __device__ float sign_0(float e_1)
{
    bool _S315 = e_1 < 0.0f;
    float _S316 = _slang_select(_S315, -1.0f,0.0f);
    bool _S317 = e_1 > 0.0f;
    float _S318 = _slang_select(_S317, 1.0f,_S316);
    return _S318;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S319;
    (&_S319)->tangent = tangent_0;
    (&_S319)->alphas = alphas_0;
    return _S319;
}

__device__ float3  tangentToWorld(float3  v_0, float3  n_1)
{
    float3  a_1 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S320 = (F32_abs((dot_0(n_1, a_1)))) > 0.9999847412109375f;
    float3  a_2;
    if(_S320)
    {
        float3  _S321 = make_float3 (1.0f, 0.0f, 0.0f);
        a_2 = _S321;
    }
    else
    {
        a_2 = a_1;
    }
    float3  _S322 = cross_0(n_1, a_2);
    float3  _S323 = ((((_S322)) * make_float3(rnorm3df(((_S322)).x, ((_S322)).y, ((_S322)).z))));
    float3  _S324 = cross_0(n_1, _S323);
    return make_float3 (v_0.x) * _S323 + make_float3 (v_0.y) * n_1 + make_float3 (v_0.z) * _S324;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_0, float3  n_i_0)
{
    float _S325 = material_0.roughness;
    float _S326 = _S325 * _S325;
    bool _S327 = (material_0.anisotropy) == 0.0f;
    bool _S328;
    if(_S327)
    {
        _S328 = true;
    }
    else
    {
        _S328 = !(_S326 > 0.0f);
    }
    if(_S328)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    float3  _S329 = material_0.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_0.tangent));
    float3  _S330 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
    bool _S331 = (dot_0(_S329, _S329)) > 0.0f;
    float3  _S332 = _slang_select(_S331, _S329,_S330);
    float3  _S333 = ((((_S332)) * make_float3(rnorm3df(((_S332)).x, ((_S332)).y, ((_S332)).z))));
    float _S334 = 6.28318548202514648f * material_0.anisotropic_rotation;
    float _S335 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_0.anisotropy))))));
    float _S336 = 1.0f / _S335;
    bool _S337 = (material_0.anisotropy) < 0.0f;
    float _S338 = _slang_select(_S337, _S336,_S335);
    return AnisotropicFrame_x24init_0(_S333 * make_float3 ((F32_cos((_S334)))) + cross_0(n_i_0, _S333) * make_float3 ((F32_sin((_S334)))), make_float2 (_S326 / _S338, _S326 * _S338));
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S339;
    (&_S339)->on = on_0;
    (&_S339)->albedo = albedo_0;
    return _S339;
}

__device__ float rgb_to_greyscale(float3  rgb_0)
{
    return dot_0(rgb_0, make_float3 (0.29899999499320984f, 0.58700001239776611f, 0.11400000005960464f));
}

__device__ static const FixedArray<float, 576>  VELVET_ALBEDO_0 = { {
    1.03603994846343994f, 1.04969000816345215f, 1.02470004558563232f, 1.01461005210876465f, 1.00961005687713623f, 1.00680005550384521f, 1.0050499439239502f, 1.00390005111694336f, 1.00312995910644531f, 1.00258004665374756f, 1.00213003158569336f, 1.0017399787902832f, 1.00138998031616211f, 1.00112998485565186f, 1.00097000598907471f, 1.00092995166778564f, 1.00098001956939697f, 1.00108003616333008f, 1.0011899471282959f, 1.00127995014190674f, 1.0013200044631958f, 1.00134003162384033f, 1.00133001804351807f, 1.00130999088287354f, 0.90734100341796875f, 0.98275798559188843f, 0.98386698961257935f, 0.98714500665664673f, 0.98988902568817139f, 0.99194902181625366f, 0.99348098039627075f, 0.99463999271392822f, 0.99551397562026978f, 0.99620199203491211f, 0.99678301811218262f, 0.99725902080535889f, 0.99762099981307983f, 0.99788099527359009f, 0.99806898832321167f, 0.99822998046875f, 0.9984009861946106f, 0.99860197305679321f, 0.99882900714874268f, 0.99905097484588623f, 0.99924802780151367f, 0.99941599369049072f, 0.99955397844314575f, 0.99966597557067871f, 0.47049999237060547f, 0.72047901153564453f, 0.82541298866271973f, 0.88024801015853882f, 0.91317099332809448f, 0.93422400951385498f, 0.94845300912857056f, 0.9585450291633606f, 0.96597200632095337f, 0.97161900997161865f, 0.97599798440933228f, 0.97946298122406006f, 0.98225301504135132f, 0.98453700542449951f, 0.98643702268600464f, 0.98803901672363281f, 0.98940402269363403f, 0.99057799577713013f, 0.99159497022628784f, 0.9924740195274353f, 0.99323201179504395f, 0.99394601583480835f, 0.9946179986000061f, 0.99514299631118774f, 0.10339099913835526f, 0.37652701139450073f, 0.58990597724914551f, 0.7168310284614563f, 0.79374098777770996f, 0.8438420295715332f, 0.87787497043609619f, 0.90189200639724731f, 0.919514000415802f, 0.93284100294113159f, 0.94317400455474854f, 0.95135498046875f, 0.95794999599456787f, 0.9633520245552063f, 0.96783697605133057f, 0.97160798311233521f, 0.97481298446655273f, 0.97755998373031616f, 0.97992998361587524f, 0.98198497295379639f, 0.98377299308776855f, 0.98532998561859131f, 0.98668897151947021f, 0.98788100481033325f, 0.00549574987962842f, 0.12130799889564514f, 0.33038300275802612f, 0.50957399606704712f, 0.63582301139831543f, 0.72130399942398071f, 0.78063100576400757f, 0.82337701320648193f, 0.85500001907348633f, 0.87895798683166504f, 0.89755398035049438f, 0.91228801012039185f, 0.92417001724243164f, 0.93390399217605591f, 0.94199001789093018f, 0.94878798723220825f, 0.95456397533416748f, 0.95951497554779053f, 0.96378600597381592f, 0.96749001741409302f, 0.97071200609207153f, 0.97352099418640137f, 0.97597402334213257f, 0.97811698913574219f, 0.00006616840255447f, 0.01978570036590099f, 0.13480900228023529f, 0.30441498756408691f, 0.4568449854850769f, 0.57461702823638916f, 0.66137099266052246f, 0.72547799348831177f, 0.77361601591110229f, 0.81061500310897827f, 0.83951497077941895f, 0.86248302459716797f, 0.88104599714279175f, 0.89627498388290405f, 0.90893799066543579f, 0.91959297657012939f, 0.92865198850631714f, 0.93641901016235352f, 0.94312202930450439f, 0.94893598556518555f, 0.95399397611618042f, 0.95840400457382202f, 0.96225601434707642f, 0.96562099456787109f, 6.08604011631541653e-08f, 0.00167625001631677f, 0.03686590120196342f, 0.14405199885368347f, 0.28643798828125f, 0.41852200031280518f, 0.5268089771270752f, 0.61179697513580322f, 0.67761099338531494f, 0.72897201776504517f, 0.76956802606582642f, 0.80211901664733887f, 0.82861298322677612f, 0.85041999816894531f, 0.86859399080276489f, 0.88391202688217163f, 0.89695101976394653f, 0.90814197063446045f, 0.91780698299407959f, 0.9261929988861084f, 0.933493971824646f, 0.93986201286315918f, 0.94542300701141357f, 0.95028501749038696f, 1.25722999719246609e-12f, 0.00005344190140022f, 0.00689807021990418f, 0.05298750102519989f, 0.15135200321674347f, 0.27379500865936279f, 0.38978201150894165f, 0.48924699425697327f, 0.57068902254104614f, 0.6363450288772583f, 0.68930798768997192f, 0.73230600357055664f, 0.7675589919090271f, 0.79679697751998901f, 0.82128000259399414f, 0.84197902679443359f, 0.85963702201843262f, 0.87481701374053955f, 0.88794499635696411f, 0.89934700727462769f, 0.90928000211715698f, 0.91794902086257935f, 0.92552399635314941f, 0.93214702606201172f, 1.32430000482605838e-19f, 4.34398998550022952e-07f, 0.00078319699969143f, 0.01505979988723993f, 0.06700140237808228f, 0.15685500204563141f, 0.26414799690246582f, 0.36752399802207947f, 0.45892399549484253f, 0.53633898496627808f, 0.60086798667907715f, 0.65432101488113403f, 0.69876497983932495f, 0.73594701290130615f, 0.76730400323867798f, 0.79397499561309814f, 0.8168100118637085f, 0.83649301528930664f, 0.85354900360107422f, 0.86838698387145996f, 0.88132798671722412f, 0.89263200759887695f, 0.90251702070236206f, 0.91116297245025635f, 1.21214998864702984e-29f, 5.61858004566317959e-10f, 0.00004580340100802f, 0.00315008009783924f, 0.02455909922719002f, 0.07877019792795181f, 0.16104799509048462f, 0.25635600090026855f, 0.34949898719787598f, 0.43382999300956726f, 0.50729697942733765f, 0.57010501623153687f, 0.62341398000717163f, 0.66865599155426025f, 0.70718997716903687f, 0.74018502235412598f, 0.76862901449203491f, 0.79324597120285034f, 0.8146439790725708f, 0.83329999446868896f, 0.84960097074508667f, 0.86386102437973022f, 0.87634098529815674f, 0.88726699352264404f, 1.17709071003284634e-43f, 6.58941014274917747e-14f, 1.12094994619837962e-06f, 0.00044787500519305f, 0.00728174997493625f, 0.03418119996786118f, 0.08846849948167801f, 0.16411800682544708f, 0.24980400502681732f, 0.33453500270843506f, 0.41271701455116272f, 0.48244500160217285f, 0.54331201314926147f, 0.59608602523803711f, 0.64167797565460205f, 0.68114197254180908f, 0.71539402008056641f, 0.7452319860458374f, 0.77129900455474854f, 0.79410398006439209f, 0.81407999992370605f, 0.83158797025680542f, 0.846934974193573f, 0.86038398742675781f, 0.0f, 3.5722200588590534e-19f, 8.93677043478646738e-09f, 0.00003873859895975f, 0.00167270004749298f, 0.01264849957078695f, 0.04320650175213814f, 0.09630840271711349f, 0.16610400378704071f, 0.24392600357532501f, 0.32165700197219849f, 0.394569993019104f, 0.46081000566482544f, 0.51976299285888672f, 0.57175701856613159f, 0.61742901802062988f, 0.65750598907470703f, 0.69269400835037231f, 0.72362500429153442f, 0.75082802772521973f, 0.77473902702331543f, 0.79575198888778687f, 0.81420797109603882f, 0.83040601015090942f, 0.0f, 3.95292991891679393e-26f, 1.71184993263961971e-11f, 1.77651998001238098e-06f, 0.0002783710078802f, 0.00388711993582547f, 0.01858510076999664f, 0.05124599859118462f, 0.10246899724006653f, 0.16709500551223755f, 0.23837999999523163f, 0.31022000312805176f, 0.37857699394226074f, 0.44168499112129211f, 0.4988040030002594f, 0.54993897676467896f, 0.59550100564956665f, 0.63594001531600952f, 0.67177599668502808f, 0.70349597930908203f, 0.73152798414230347f, 0.75625097751617432f, 0.77802300453186035f, 0.79716801643371582f, 0.0f, 3.2483199352805935e-35f, 5.40527002565222188e-15f, 3.64182994871953269e-08f, 0.00003074659980484f, 0.00094859098317102f, 0.00691073015332222f, 0.02452139928936958f, 0.05809320136904716f, 0.10707399994134903f, 0.16711099445819855f, 0.23287899792194366f, 0.29971298575401306f, 0.36412099003791809f, 0.42443698644638062f, 0.47984799742698669f, 0.53011900186538696f, 0.57539498805999756f, 0.61597698926925659f, 0.65218400955200195f, 0.6844019889831543f, 0.71295899152755737f, 0.73819798231124878f, 0.7604449987411499f, 0.0f, 0.0f, 1.7447100275121598e-19f, 2.68698008287771017e-10f, 2.01520992959558498e-06f, 0.00017266000213567f, 0.00214895000681281f, 0.01039279997348785f, 0.03002390079200268f, 0.06362999975681305f, 0.11018999665975571f, 0.16611799597740173f, 0.22714599967002869f, 0.2896830141544342f, 0.35065999627113342f, 0.40850698947906494f, 0.46232399344444275f, 0.51169002056121826f, 0.55654400587081909f, 0.59701400995254517f, 0.63333100080490112f, 0.66571998596191406f, 0.69448697566986084f, 0.71991300582885742f, 0.0f, 0.0f, 3.08185990824019565e-25f, 5.37352009676722586e-13f, 6.76860025805581245e-08f, 0.00002156710070267f, 0.00053187098819762f, 0.00379640003666282f, 0.01394980028271675f, 0.03477099910378456f, 0.06777119636535645f, 0.11182600259780884f, 0.16402900218963623f, 0.22092700004577637f, 0.27971801161766052f, 0.33767500519752502f, 0.3932889997959137f, 0.44556498527526855f, 0.493927001953125f, 0.53815799951553345f, 0.57827800512313843f, 0.61434602737426758f, 0.64652997255325317f, 0.67506802082061768f, 0.0f, 0.0f, 1.27565998769738086e-32f, 1.98236004320260421e-16f, 9.54645029693779179e-10f, 1.650769945626962e-06f, 0.00009778440289665f, 0.00114505004603416f, 0.00568277994170785f, 0.01722680032253265f, 0.03851649910211563f, 0.0704336017370224f, 0.11193899810314178f, 0.16071000695228577f, 0.21397699415683746f, 0.2693760097026825f, 0.32457900047302246f, 0.37806499004364014f, 0.42872300744056702f, 0.4758630096912384f, 0.51915699243545532f, 0.55846899747848511f, 0.59376901388168335f, 0.62519502639770508f, 0.0f, 0.0f, 3.7106383335321156e-42f, 7.81385018096993734e-21f, 4.26179013954253172e-12f, 6.59224994592477742e-08f, 0.00001210350001202f, 0.00026765500660986f, 0.00194808002561331f, 0.00754345022141933f, 0.01991299912333488f, 0.04105570167303085f, 0.0715148001909256f, 0.11042399704456329f, 0.15595099329948425f, 0.20584699511528015f, 0.25806799530982971f, 0.31055599451065063f, 0.36178100109100342f, 0.41049200296401978f, 0.45592901110649109f, 0.49765899777412415f, 0.53551197052001953f, 0.56948697566986084f, 0.0f, 0.0f, 0.0f, 1.4501699354155858e-26f, 3.9408500097373126e-15f, 1.07906994450956972e-09f, 8.70304006639344152e-07f, 0.0000440725016233f, 0.0005269440007396f, 0.00279516004957259f, 0.00910075008869171f, 0.02173379994928837f, 0.04219720140099525f, 0.07087449729442596f, 0.10709299892187119f, 0.14939899742603302f, 0.19591200351715088f, 0.24481700360774994f, 0.29424700140953064f, 0.34261700510978699f, 0.38869300484657288f, 0.43174698948860168f, 0.47139298915863037f, 0.50751799345016479f, 0.0f, 0.0f, 0.0f, 3.37722993781223165e-34f, 3.80885988849822355e-19f, 4.90656994200922014e-12f, 2.86603007992880521e-08f, 4.38328015661682002e-06f, 0.00010134100011783f, 0.00081476598279551f, 0.00349242007359862f, 0.01008209958672523f, 0.02243220061063766f, 0.04172819852828979f, 0.06827779859304428f, 0.10154099762439728f, 0.14030000567436218f, 0.18292999267578125f, 0.22785000503063202f, 0.27340999245643616f, 0.31820300221443176f, 0.36118099093437195f, 0.40175101161003113f, 0.43962100148200989f, 0.0f, 0.0f, 0.0f, 9.8090892502737195e-45f, 1.13511000171572082e-24f, 3.09601003078345365e-15f, 2.82900008974351636e-10f, 2.00208006617685896e-07f, 0.00001151220021711f, 0.00016400900494773f, 0.00102415005676448f, 0.00382522004656494f, 0.01021770015358925f, 0.02173330076038837f, 0.03936100006103516f, 0.06336659938097f, 0.09330789744853973f, 0.12818600237369537f, 0.16668100655078888f, 0.20739200711250305f, 0.24903899431228638f, 0.29063498973846436f, 0.33134400844573975f, 0.37064099311828613f, 0.0f, 0.0f, 0.0f, 0.0f, 8.14998004479130106e-33f, 6.36954985683458947e-20f, 3.45817992297714483e-13f, 2.37365993527305363e-09f, 5.25424979969102424e-07f, 0.00001739979961712f, 0.00018874299712479f, 0.00102673994842917f, 0.00357491988688707f, 0.00922095961868763f, 0.01929700002074242f, 0.03473329916596413f, 0.05588230118155479f, 0.08250939846038818f, 0.1139099970459938f, 0.14910100400447845f, 0.18701300024986267f, 0.22664099931716919f, 0.26713100075721741f, 0.3078019917011261f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 7.3832999238063224e-28f, 4.4141699295504271e-18f, 1.48473995684877957e-12f, 3.29401994569877843e-09f, 4.59630996374471579e-07f, 0.00001273939960811f, 0.00013086199760437f, 0.00071139499777928f, 0.00253174011595547f, 0.00673073995858431f, 0.01454710029065609f, 0.02702569961547852f, 0.04481859877705574f, 0.06811539828777313f, 0.09668000042438507f, 0.12994599342346191f, 0.1671299934387207f, 0.2073339968919754f, 0.24963200092315674f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 3.35172992357784324e-37f, 1.16603995591046571e-24f, 3.39939997419364372e-17f, 1.64230001126197678e-12f, 1.9398800343850553e-09f, 2.402420022917795e-07f, 7.1422400651499629e-06f, 0.00008337580220541f, 0.0005176099948585f, 0.00207298994064331f, 0.00607771007344127f, 0.01419879961758852f, 0.0280108992010355f, 0.04858930036425591f, 0.07628270238637924f, 0.11069700121879578f, 0.15084299445152283f, 0.19536399841308594f
} };
__device__ static const FixedArray<float, 576>  SHEEN_ALBEDO_0 = { {
    0.62089997529983521f, 0.49450001120567322f, 0.38080000877380371f, 0.28439998626708984f, 0.20010000467300415f, 0.1257999986410141f, 0.05990000069141388f, 0.00109999999403954f, -0.05160000175237656f, -0.09889999777078629f, -0.14159999787807465f, -0.18009999394416809f, -0.2151000052690506f, -0.24690000712871552f, -0.27590000629425049f, -0.30230000615119934f, -0.32649999856948853f, -0.34860000014305115f, -0.36890000104904175f, -0.38760000467300415f, -0.40479999780654907f, -0.42070001363754272f, -0.43439999222755432f, -0.44929999113082886f, 0.59240001440048218f, 0.47049999237060547f, 0.35899999737739563f, 0.26440000534057617f, 0.18150000274181366f, 0.10830000042915344f, 0.04329999908804893f, -0.01470000017434359f, -0.066600002348423f, -0.11339999735355377f, -0.15549999475479126f, -0.19370000064373016f, -0.22820000350475311f, -0.25970000028610229f, -0.28830000758171082f, -0.31450000405311584f, -0.33840000629425049f, -0.36039999127388f, -0.38049998879432678f, -0.39899998903274536f, -0.41609999537467957f, -0.43180000782012939f, -0.44539999961853027f, -0.46070000529289246f, 0.5228000283241272f, 0.40599998831748962f, 0.30259999632835388f, 0.21250000596046448f, 0.13330000638961792f, 0.06319999694824219f, 0.00069999997504056f, -0.05510000139474869f, -0.10520000010728836f, -0.15039999783039093f, -0.19120000302791595f, -0.2281000018119812f, -0.26170000433921814f, -0.2921999990940094f, -0.31999999284744263f, -0.34549999237060547f, -0.36869999766349792f, -0.39010000228881836f, -0.40970000624656677f, -0.42770001292228699f, -0.44440001249313354f, -0.45969998836517334f, -0.47389999032020569f, -0.48800000548362732f, 0.43569999933242798f, 0.32769998908042908f, 0.23160000145435333f, 0.14730000495910645f, 0.07280000299215317f, 0.00659999996423721f, -0.05260000005364418f, -0.10559999942779541f, -0.1534000039100647f, -0.19650000333786011f, -0.23549999296665192f, -0.27090001106262207f, -0.30309998989105225f, -0.33239999413490295f, -0.35920000076293945f, -0.38359999656677246f, -0.40599998831748962f, -0.42660000920295715f, -0.44549998641014099f, -0.46290001273155212f, -0.47900000214576721f, -0.49380001425743103f, -0.50749999284744263f, -0.52090001106262207f, 0.33129999041557312f, 0.23459999263286591f, 0.14740000665187836f, 0.07010000199079514f, 0.00139999995008111f, -0.0601000003516674f, -0.11519999802112579f, -0.16490000486373901f, -0.20970000326633453f, -0.25029999017715454f, -0.28720000386238098f, -0.3206000030040741f, -0.35109999775886536f, -0.37900000810623169f, -0.40439999103546143f, -0.42770001292228699f, -0.44900000095367432f, -0.46869999170303345f, -0.48669999837875366f, -0.5033000111579895f, -0.5187000036239624f, -0.53289997577667236f, -0.54600000381469727f, -0.55860000848770142f, 0.21109999716281891f, 0.12790000438690186f, 0.0511000007390976f, -0.01769999973475933f, -0.07970000058412552f, -0.13549999892711639f, -0.18600000441074371f, -0.23160000145435333f, -0.27300000190734863f, -0.31069999933242798f, -0.34490001201629639f, -0.37619999051094055f, -0.40470001101493835f, -0.43070000410079956f, -0.4546000063419342f, -0.476500004529953f, -0.49660000205039978f, -0.51510000228881836f, -0.53210002183914185f, -0.54780000448226929f, -0.56230002641677856f, -0.57580000162124634f, -0.58819997310638428f, -0.60009998083114624f, 0.0754999965429306f, 0.00800000037997961f, -0.05649999901652336f, -0.11569999903440475f, -0.16979999840259552f, -0.21920000016689301f, -0.26420000195503235f, -0.3052000105381012f, -0.34270000457763672f, -0.37689998745918274f, -0.40819999575614929f, -0.43680000305175781f, -0.46299999952316284f, -0.48710000514984131f, -0.50910001993179321f, -0.52939999103546143f, -0.54809999465942383f, -0.56529998779296875f, -0.5810999870300293f, -0.59570002555847168f, -0.60930001735687256f, -0.6218000054359436f, -0.63340002298355103f, -0.6445000171661377f, -0.07569999992847443f, -0.12489999830722809f, -0.17569999396800995f, -0.22380000352859497f, -0.26890000700950623f, -0.3107999861240387f, -0.34959998726844788f, -0.38539999723434448f, -0.41839998960494995f, -0.44870001077651978f, -0.47659999132156372f, -0.50230002403259277f, -0.52590000629425049f, -0.54759997129440308f, -0.56760001182556152f, -0.58600002527236938f, -0.6029999852180481f, -0.61870002746582031f, -0.63330000638961792f, -0.64670002460479736f, -0.6590999960899353f, -0.67059999704360962f, -0.68129998445510864f, -0.69160002470016479f, -0.24320000410079956f, -0.27120000123977661f, -0.30640000104904175f, -0.34209999442100525f, -0.37700000405311584f, -0.41060000658035278f, -0.44229999184608459f, -0.47220000624656677f, -0.50010001659393311f, -0.52600002288818359f, -0.55010002851486206f, -0.57239997386932373f, -0.59310001134872437f, -0.61220002174377441f, -0.62989997863769531f, -0.64620000123977661f, -0.66140002012252808f, -0.6754000186920166f, -0.68839997053146362f, -0.70039999485015869f, -0.71160000562667847f, -0.72200000286102295f, -0.73159998655319214f, -0.74089998006820679f, -0.42809998989105225f, -0.43149998784065247f, -0.44920000433921814f, -0.47099998593330383f, -0.49459999799728394f, -0.51880002021789551f, -0.54269999265670776f, -0.5658000111579895f, -0.58799999952316284f, -0.60900002717971802f, -0.62870001792907715f, -0.64730000495910645f, -0.6646999716758728f, -0.68080002069473267f, -0.69590002298355103f, -0.70999997854232788f, -0.72299998998641968f, -0.73509997129440308f, -0.74639999866485596f, -0.75690001249313354f, -0.76670002937316895f, -0.77579998970031738f, -0.78430002927780151f, -0.79250001907348633f, -0.63230001926422119f, -0.60759997367858887f, -0.60519999265670776f, -0.61119997501373291f, -0.62209999561309814f, -0.63580000400543213f, -0.65090000629425049f, -0.66659998893737793f, -0.68239998817443848f, -0.69789999723434448f, -0.71289998292922974f, -0.7271999716758728f, -0.74089998006820679f, -0.75379997491836548f, -0.76590001583099365f, -0.77740001678466797f, -0.78810000419616699f, -0.79809999465942383f, -0.80750000476837158f, -0.81629997491836548f, -0.82450002431869507f, -0.83209997415542603f, -0.83929997682571411f, -0.84630000591278076f, -0.85790002346038818f, -0.80119997262954712f, -0.77600002288818359f, -0.76410001516342163f, -0.76059997081756592f, -0.76239997148513794f, -0.76770001649856567f, -0.7750999927520752f, -0.78380000591278076f, -0.79309999942779541f, -0.80279999971389771f, -0.8125f, -0.82200002670288086f, -0.8312000036239624f, -0.8400999903678894f, -0.84859997034072876f, -0.85670000314712524f, -0.86440002918243408f, -0.8716999888420105f, -0.87849998474121094f, -0.88499999046325684f, -0.89099997282028198f, -0.89670002460479736f, -0.90240001678466797f, -1.10769999027252197f, -1.01429998874664307f, -0.96329998970031738f, -0.93110001087188721f, -0.91140002012252808f, -0.89990001916885376f, -0.89410001039505005f, -0.89219999313354492f, -0.89289999008178711f, -0.89539998769760132f, -0.89910000562667847f, -0.9035000205039978f, -0.90850001573562622f, -0.91360002756118774f, -0.9189000129699707f, -0.92419999837875366f, -0.92940002679824829f, -0.93440002202987671f, -0.93930000066757202f, -0.9440000057220459f, -0.94849997758865356f, -0.95270001888275146f, -0.95679998397827148f, -0.96100002527236938f, -1.38499999046325684f, -1.24950003623962402f, -1.16919994354248047f, -1.11409997940063477f, -1.07599997520446777f, -1.0494999885559082f, -1.03129994869232178f, -1.01880002021789551f, -1.01059997081756592f, -1.00539994239807129f, -1.00240004062652588f, -1.00109994411468506f, -1.0009000301361084f, -1.00150001049041748f, -1.00279998779296875f, -1.00440001487731934f, -1.00639998912811279f, -1.00849997997283936f, -1.01069998741149902f, -1.0130000114440918f, -1.01530003547668457f, -1.01750004291534424f, -1.01979994773864746f, -1.02230000495910645f, -1.69420003890991211f, -1.51020002365112305f, -1.39649999141693115f, -1.31540000438690186f, -1.2565000057220459f, -1.21309995651245117f, -1.18079996109008789f, -1.15649998188018799f, -1.13820004463195801f, -1.12440001964569092f, -1.11389994621276855f, -1.10599994659423828f, -1.10010004043579102f, -1.09560000896453857f, -1.09230005741119385f, -1.09000003337860107f, -1.08829998970031738f, -1.08710002899169922f, -1.08640003204345703f, -1.08599996566772461f, -1.08580005168914795f, -1.08580005168914795f, -1.08599996566772461f, -1.0866999626159668f, -2.04089999198913574f, -1.80079996585845947f, -1.64869999885559082f, -1.53789997100830078f, -1.45539999008178711f, -1.392799973487854f, -1.34459996223449707f, -1.30700004100799561f, -1.27730000019073486f, -1.25380003452301025f, -1.23489999771118164f, -1.21959996223449707f, -1.20720005035400391f, -1.19700002670288086f, -1.18859994411468506f, -1.18169999122619629f, -1.17589998245239258f, -1.17100000381469727f, -1.16690003871917725f, -1.16349995136260986f, -1.16059994697570801f, -1.15810000896453857f, -1.15600001811981201f, -1.15470004081726074f, -2.43269991874694824f, -2.12700009346008301f, -1.93060004711151123f, -1.78569996356964111f, -1.67610001564025879f, -1.59159994125366211f, -1.52530002593994141f, -1.47249996662139893f, -1.4299999475479126f, -1.39540004730224609f, -1.36689996719360352f, -1.3432999849319458f, -1.32350003719329834f, -1.30680000782012939f, -1.29270005226135254f, -1.28059995174407959f, -1.27009999752044678f, -1.26110005378723145f, -1.25329995155334473f, -1.24639999866485596f, -1.24039995670318604f, -1.23500001430511475f, -1.23029994964599609f, -1.22669994831085205f, -2.87989997863769531f, -2.49659991264343262f, -2.24860000610351562f, -2.06410002708435059f, -1.92330002784729004f, -1.8135000467300415f, -1.72640001773834229f, -1.65620005130767822f, -1.59899997711181641f, -1.55169999599456787f, -1.51230001449584961f, -1.47909998893737793f, -1.45099997520446777f, -1.42690002918243408f, -1.40610003471374512f, -1.3881000280380249f, -1.37240004539489746f, -1.35860002040863037f, -1.34640002250671387f, -1.33570003509521484f, -1.32609999179840088f, -1.31749999523162842f, -1.30980002880096436f, -1.30359995365142822f, -3.39750003814697266f, -2.92090010643005371f, -2.6119999885559082f, -2.38100004196166992f, -2.20359992980957031f, -2.0643000602722168f, -1.95290005207061768f, -1.86249995231628418f, -1.7882000207901001f, -1.72619998455047607f, -1.67410004138946533f, -1.62989997863769531f, -1.59200000762939453f, -1.55929994583129883f, -1.53090000152587891f, -1.50610005855560303f, -1.48430001735687256f, -1.46500003337860107f, -1.44790005683898926f, -1.43260002136230469f, -1.4189000129699707f, -1.40649998188018799f, -1.39540004730224609f, -1.38629996776580811f, -4.00810003280639648f, -3.41639995574951172f, -3.03419995307922363f, -2.74749994277954102f, -2.52649998664855957f, -2.35209989547729492f, -2.21210002899169922f, -2.09780001640319824f, -2.00309991836547852f, -1.92390000820159912f, -1.85679996013641357f, -1.7994999885559082f, -1.75020003318786621f, -1.70739996433258057f, -1.66999995708465576f, -1.6371999979019165f, -1.60819995403289795f, -1.58239996433258057f, -1.55949997901916504f, -1.53890001773834229f, -1.52040004730224609f, -1.50370001792907715f, -1.48860001564025879f, -1.47609996795654297f, -4.7491002082824707f, -4.00920009613037109f, -3.53640007972717285f, -3.18140006065368652f, -2.90700006484985352f, -2.69000005722045898f, -2.5150001049041748f, -2.37150001525878906f, -2.25230002403259277f, -2.15199995040893555f, -2.06680011749267578f, -1.99370002746582031f, -1.93060004711151123f, -1.87559998035430908f, -1.82739996910095215f, -1.78489995002746582f, -1.74730002880096436f, -1.71379995346069336f, -1.68389999866485596f, -1.65699994564056396f, -1.63279998302459717f, -1.6109999418258667f, -1.59109997749328613f, -1.5746999979019165f, -5.68760013580322266f, -4.74030017852783203f, -4.15259981155395508f, -3.71110010147094727f, -3.36949992179870605f, -3.09859991073608398f, -2.87960004806518555f, -2.69939994812011719f, -2.54920005798339844f, -2.42239999771118164f, -2.31439995765686035f, -2.22140002250671387f, -2.1408998966217041f, -2.07069993019104004f, -2.00900006294250488f, -1.95459997653961182f, -1.90629994869232178f, -1.86329996585845947f, -1.82480001449584961f, -1.79030001163482666f, -1.75919997692108154f, -1.73099994659423828f, -1.70550000667572021f, -1.68429994583129883f, -6.68940019607543945f, -5.34350013732910156f, -4.86259984970092773f, -4.34409999847412109f, -3.93390011787414551f, -3.60269999504089355f, -3.33100008964538574f, -3.10509991645812988f, -2.91510009765625f, -2.75390005111694336f, -2.61590003967285156f, -2.49690008163452148f, -2.3935999870300293f, -2.30340003967285156f, -2.22420001029968262f, -2.15440011024475098f, -2.09240007400512695f, -2.03730010986328125f, -1.98800003528594971f, -1.94369995594024658f, -1.90390002727508545f, -1.86790001392364502f, -1.83480000495910645f, -1.8078000545501709f, -9.69550037384033203f, -7.62489986419677734f, -6.61070013046264648f, -5.72329998016357422f, -5.04829978942871094f, -4.52129983901977539f, -4.10120010375976562f, -3.76049995422363281f, -3.48009991645812988f, -3.24640011787414551f, -3.04959988594055176f, -2.88229990005493164f, -2.738800048828125f, -2.61479997634887695f, -2.50699996948242188f, -2.41269993782043457f, -2.32960009574890137f, -2.25620007514953613f, -2.19090008735656738f, -2.13269996643066406f, -2.08049988746643066f, -2.03349995613098145f, -1.99049997329711914f, -1.95369994640350342f
} };
__device__ __forceinline__ SheenProfile sheenProfile(float3  v_1, float3  n_i_1, BSDFMaterial material_1)
{
    SheenProfile _S340 = SheenProfile_x24init_0(false, 0.0f);
    float _S341 = rgb_to_greyscale(material_1.sheen);
    bool _S342 = _S341 > 0.0f;
    SheenProfile profile_0;
    if(_S342)
    {
        float _S343 = clamp_1((F32_sqrt(((F32_max((dot_0(n_i_1, v_1)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S344 = (U32_min((uint(_S343)), (22U)));
        float _S345 = (F32_sqrt((0.05000000074505806f)));
        float _S346 = (F32_sqrt((0.00999999977648258f)));
        bool _S347 = (material_1.velvet) > 0.0f;
        float _S348 = _slang_select(_S347, _S346,_S345);
        float _S349 = (clamp_1((F32_sqrt(((F32_max((material_1.sheen_roughness), (0.0f)))))), _S348, 1.0f) - _S348) / (1.0f - _S348) * 23.0f;
        uint _S350 = (U32_min((uint(_S349)), (22U)));
        uint _S351 = _S344 * 24U + _S350;
        float _S352 = _S343 - float(_S344);
        float _S353 = _S349 - float(_S350);
        if(_S347)
        {
            uint _S354 = _S351 + 24U;
            float _S355 = VELVET_ALBEDO_0[_S351] + (VELVET_ALBEDO_0[_S354] - VELVET_ALBEDO_0[_S351]) * _S352;
            uint _S356 = _S351 + 1U;
            float _S357 = VELVET_ALBEDO_0[_S356] + (VELVET_ALBEDO_0[_S354 + 1U] - VELVET_ALBEDO_0[_S356]) * _S352;
            SheenProfile _S358 = SheenProfile_x24init_0(true, _S355 + (_S357 - _S355) * _S353);
            profile_0 = _S358;
        }
        else
        {
            uint _S359 = _S351 + 24U;
            float _S360 = SHEEN_ALBEDO_0[_S351] + (SHEEN_ALBEDO_0[_S359] - SHEEN_ALBEDO_0[_S351]) * _S352;
            uint _S361 = _S351 + 1U;
            float _S362 = SHEEN_ALBEDO_0[_S361] + (SHEEN_ALBEDO_0[_S359 + 1U] - SHEEN_ALBEDO_0[_S361]) * _S352;
            SheenProfile _S363 = SheenProfile_x24init_0(true, (F32_exp((_S360 + (_S362 - _S360) * _S353))));
            profile_0 = _S363;
        }
    }
    else
    {
        profile_0 = _S340;
    }
    return profile_0;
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
};

static __device__ Weights Weights_x24init_0(float v_dot_h_0, float3  refracted_1, float3  F_0, float reflect_weight_0, float3  diffuse_weight_0, float3  refract_weight_0, float p_diffuse_0, float p_reflect_0, float p_refract_0, float p_sheen_velvet_0, float p_toon_0, float3  sheen_0, float3  toon_0)
{
    Weights _S364;
    (&_S364)->v_dot_h = v_dot_h_0;
    (&_S364)->refracted = refracted_1;
    (&_S364)->F = F_0;
    (&_S364)->reflect_weight = reflect_weight_0;
    (&_S364)->diffuse_weight = diffuse_weight_0;
    (&_S364)->refract_weight = refract_weight_0;
    (&_S364)->p_diffuse = p_diffuse_0;
    (&_S364)->p_reflect = p_reflect_0;
    (&_S364)->p_refract = p_refract_0;
    (&_S364)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S364)->p_toon = p_toon_0;
    (&_S364)->sheen = sheen_0;
    (&_S364)->toon = toon_0;
    return _S364;
}

__device__ float3  anisotropicLocal(float3  w_0, float3  t_12, float3  n_2)
{
    return make_float3 (dot_0(w_0, t_12), dot_0(w_0, cross_0(n_2, t_12)), dot_0(w_0, n_2));
}

static __device__ float unshared_0(float x_14)
{
    return x_14;
}

__device__ float3  sampleGGXVNDF(float3  Ve_0, float alpha_0, float U1_0, float U2_0)
{
    float3  _S365 = make_float3 (alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z);
    float3  _S366 = ((((_S365)) * make_float3(rnorm3df(((_S365)).x, ((_S365)).y, ((_S365)).z))));
    float _S367 = _S366.x;
    float _S368 = _S366.y;
    float _S369 = _S367 * _S367 + _S368 * _S368;
    float3  _S370 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S371 = make_float3 (- _S368, _S367, 0.0f);
    float _S372 = (rsqrtf((_S369)));
    float3  _S373 = _S371 * make_float3 (_S372);
    bool _S374 = _S369 > 0.0f;
    float3  _S375 = _slang_select(_S374, _S373,_S370);
    float3  _S376 = cross_0(_S366, _S375);
    float _S377 = (F32_sqrt((U1_0)));
    float _S378 = 6.28318548202514648f * U2_0;
    float _S379 = _S377 * (F32_cos((_S378)));
    float t2_0 = _S377 * (F32_sin((_S378)));
    float _S380 = 0.5f * (1.0f + _S366.z);
    float t2_1 = (1.0f - _S380) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S379 * _S379)))))) + _S380 * t2_0;
    float3  _S381 = make_float3 (_S379) * _S375 + make_float3 (t2_1) * _S376;
    float _S382 = unshared_0(_S379);
    float _S383 = unshared_0(_S379);
    float3  _S384 = _S381 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S382 * _S383 - t2_1 * t2_1))))))) * _S366;
    float3  _S385 = make_float3 (alpha_0 * _S384.x, alpha_0 * _S384.y, (F32_max((0.0f), (_S384.z))));
    float3  _S386 = ((((_S385)) * make_float3(rnorm3df(((_S385)).x, ((_S385)).y, ((_S385)).z))));
    return _S386;
}

__device__ float3  worldToTangent(float3  v_2, float3  n_3)
{
    float3  a_3 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S387 = (F32_abs((dot_0(n_3, a_3)))) > 0.9999847412109375f;
    float3  a_4;
    if(_S387)
    {
        float3  _S388 = make_float3 (1.0f, 0.0f, 0.0f);
        a_4 = _S388;
    }
    else
    {
        a_4 = a_3;
    }
    float3  _S389 = cross_0(n_3, a_4);
    float3  _S390 = ((((_S389)) * make_float3(rnorm3df(((_S389)).x, ((_S389)).y, ((_S389)).z))));
    float3  _S391 = cross_0(n_3, _S390);
    return make_float3 (dot_0(v_2, _S390), dot_0(v_2, n_3), dot_0(v_2, _S391));
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_3, float3  n_i_2, float alpha_1, AnisotropicFrame frame_0, uint * random_state_2)
{
    Random _S392 = pcg(*random_state_2);
    Random _S393 = pcg(_S392.state);
    *random_state_2 = _S393.state;
    float _S394 = frame_0.alphas.x;
    bool _S395 = _S394 > 0.0f;
    if(_S395)
    {
        float3  _S396 = anisotropicLocal(v_3, frame_0.tangent, n_i_2);
        float _S397 = frame_0.alphas.y;
        float3  _S398 = make_float3 (_S394 * _S396.x, _S397 * _S396.y, _S396.z);
        float3  _S399 = ((((_S398)) * make_float3(rnorm3df(((_S398)).x, ((_S398)).y, ((_S398)).z))));
        float3  _S400 = sampleGGXVNDF(_S399, 1.0f, _S392.value, _S393.value);
        float3  _S401 = make_float3 (_S394 * _S400.x, _S397 * _S400.y, _S400.z);
        float3  _S402 = ((((_S401)) * make_float3(rnorm3df(((_S401)).x, ((_S401)).y, ((_S401)).z))));
        return make_float3 (_S402.x) * frame_0.tangent + make_float3 (_S402.y) * cross_0(n_i_2, frame_0.tangent) + make_float3 (_S402.z) * n_i_2;
    }
    float3  _S403 = worldToTangent(v_3, n_i_2);
    float3  _S404 = sampleGGXVNDF(float3 {_S403.x, _S403.z, _S403.y}, alpha_1, _S392.value, _S393.value);
    float3  _S405 = float3 {_S404.x, _S404.z, _S404.y};
    float3  _S406 = tangentToWorld(_S405, n_i_2);
    return _S406;
}

__device__ __forceinline__ float3  sampledHalf(float3  v_4, float3  n_i_3, float alpha_2, AnisotropicFrame frame_1, uint random_state_3)
{
    uint state_2 = random_state_3;
    float3  _S407 = sampleHalfVector(v_4, n_i_3, alpha_2, frame_1, &state_2);
    return _S407;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_0, float3  out_dir_0, float3  n_4, float eta_i_0, float eta_o_0)
{
    float3  _S408 = negate_0(in_dir_0);
    float3  _S409 = negate_0(make_float3 (eta_i_0) * _S408 + make_float3 (eta_o_0) * out_dir_0);
    float3  _S410 = ((((_S409)) * make_float3(rnorm3df(((_S409)).x, ((_S409)).y, ((_S409)).z))));
    float _S411 = sign_0(dot_0(n_4, _S408));
    float _S412 = sign_0(dot_0(_S409, n_4 * make_float3 (_S411)));
    return _S410 * make_float3 (_S412);
}

__device__ __forceinline__ float3  reflectedHalf(float3  in_dir_1, float3  out_dir_1)
{
    float3  _S413 = negate_0(in_dir_1);
    float3  _S414 = _S413 + out_dir_1;
    float3  _S415 = ((((_S414)) * make_float3(rnorm3df(((_S414)).x, ((_S414)).y, ((_S414)).z))));
    return _S415;
}

static __device__ float3  refract_0(float3  i_5, float3  n_5, float eta_0)
{
    float _S416 = dot_0(n_5, i_5);
    float _S417 = 1.0f - eta_0 * eta_0 * (1.0f - _S416 * _S416);
    if(_S417 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_5 - make_float3 (eta_0 * _S416 + (F32_sqrt((_S417)))) * n_5;
}

__device__ float fresnel(float cos_theta_0, float eta_i_1, float eta_o_1)
{
    float _S418 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S419 = eta_i_1 / eta_o_1 * _S418;
    bool _S420 = _S419 < 1.0f;
    float kr_0;
    if(_S420)
    {
        float _S421 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S419 * _S419))))));
        bool _S422 = eta_i_1 == eta_o_1;
        float _S423 = _slang_select(_S422, cos_theta_0,_S421);
        float _S424 = eta_o_1 * cos_theta_0;
        float _S425 = eta_i_1 * _S423;
        float _S426 = (_S424 - _S425) / (_S424 + _S425);
        float _S427 = eta_i_1 * cos_theta_0;
        float _S428 = eta_o_1 * _S423;
        float _S429 = (_S427 - _S428) / (_S427 + _S428);
        float _S430 = (_S426 * _S426 + _S429 * _S429) / 2.0f;
        kr_0 = _S430;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

static __device__ float3  min_1(float3  x_15, float3  y_4)
{
    float3  result_5;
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
        *_slang_vector_get_element_ptr(&result_5, i_6) = (F32_min((_slang_vector_get_element(x_15, i_6)), (_slang_vector_get_element(y_4, i_6))));
        i_6 = i_6 + int(1);
    }
    return result_5;
}

static __device__ float3  mix_0(float3  e1_0, float3  e2_0, float e3_0)
{
    return e1_0 * make_float3 (1.0f - e3_0) + e2_0 * make_float3 (e3_0);
}

static __device__ float3  reflect_0(float3  i_7, float3  n_6)
{
    return i_7 - make_float3 (2.0f * dot_0(n_6, i_7)) * n_6;
}

__device__ float smithG1(float alpha_3, float n_dot_x_0)
{
    float _S431 = alpha_3 * alpha_3;
    float _S432 = 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S431 + (1.0f - _S431) * n_dot_x_0 * n_dot_x_0))));
    bool _S433 = alpha_3 > 0.0f;
    float _S434 = _slang_select(_S433, _S432,1.0f);
    return _S434;
}

__device__ float anisotropicG1(float3  w_1, float2  alphas_1)
{
    float _S435 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S435 / (_S435 + length_0(make_float3 (alphas_1.x * w_1.x, alphas_1.y * w_1.y, _S435)));
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_2, float3  v_5, float3  n_i_4, float3  ggx_n_0, AnisotropicFrame frame_2, SheenProfile sheen_profile_0, BSDFMaterial material_2, float eta_i_2, float eta_o_2)
{
    float _S436 = dot_0(ggx_n_0, v_5);
    float _S437 = eta_i_2 / eta_o_2;
    float3  _S438 = refract_0(in_dir_2, ggx_n_0, _S437);
    float3  _S439 = ((((_S438)) * make_float3(rnorm3df(((_S438)).x, ((_S438)).y, ((_S438)).z))));
    float _S440 = (F32_min(((F32_sqrt((material_2.specular_level))) * (F32_abs((eta_i_2 - eta_o_2))) / (eta_i_2 + eta_o_2)), (0.9999847412109375f)));
    float _S441 = _S440 * _S440;
    float _S442 = (1.0f + _S440) / (1.0f - _S440);
    float _S443 = (F32_abs((_S436)));
    bool _S444 = eta_i_2 > eta_o_2;
    float _S445 = _slang_select(_S444, _S442,1.0f);
    float _S446 = _slang_select(_S444, 1.0f,_S442);
    float _S447 = fresnel(_S443, _S445, _S446);
    bool _S448 = (eta_i_2 * eta_i_2 * (1.0f - _S436 * _S436)) >= (eta_o_2 * eta_o_2);
    float3  _S449 = material_2.specular_tint * make_float3 (_S441);
    float3  _S450 = _S449 + (make_float3 (1.0f) - _S449) * make_float3 (_S447 - _S441) / make_float3 (1.0f - _S441);
    float3  _S451 = make_float3 (1.0f);
    float3  _S452 = _slang_select(_S448, _S451,_S450);
    float3  _S453 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  scale_1;
    if(sheen_profile_0.on)
    {
        float _S454 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S455 = make_float3 (1.0f) - material_2.sheen * make_float3 (_S454);
        float _S456 = rgb_to_greyscale(material_2.sheen);
        float _S457 = _S456 * _S454;
        float3  _S458 = material_2.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S457;
        sheen_1 = _S458;
        scale_1 = _S455;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S453;
        scale_1 = _S451;
    }
    float _S459 = (F32_abs((material_2.toon.x)));
    bool _S460 = _S459 > 0.0f;
    float toon_component_0;
    float3  toon_1;
    if(_S460)
    {
        float _S461 = (F32_min((_S459), (1.0f)));
        float3  scale_2 = scale_1 * make_float3 (1.0f - _S461);
        float _S462 = rgb_to_greyscale(material_2.albedo);
        float _S463 = _S461 * _S462;
        float3  _S464 = make_float3 (_S461) * material_2.albedo;
        toon_component_0 = _S463;
        toon_1 = _S464;
        scale_1 = scale_2;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S453;
    }
    bool _S465 = (material_2.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S465)
    {
        float _S466 = frame_2.alphas.x;
        float _S467 = (F32_sqrt(((F32_min((_S466), (frame_2.alphas.y))))));
        bool _S468 = _S466 > 0.0f;
        float _S469 = _slang_select(_S468, _S467,material_2.roughness);
        float _S470 = _S469 * _S469;
        float _S471 = (F32_pow((_S470), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S470) / (1.0f + 1.28094995021820068f * _S470);
        bool _S472 = _S470 > 0.0f;
        float _S473 = _slang_select(_S472, _S471,0.0f);
        float _S474 = clamp_1(dot_0(n_i_4, v_5), 0.0f, 1.0f);
        float _S475 = _S470 * _S469;
        float _S476 = (F32_min((1.00064504146575928f - _S469 * (0.00375499995425344f + _S474 * (-0.04133399948477745f + _S474 * (-0.90938502550125122f + _S474 * 0.35275399684906006f))) - _S470 * (0.27602800726890564f + _S474 * (1.27023398876190186f + _S474 * 0.04740000143647194f)) - _S475 * (0.31452900171279907f - _S474 * 0.34830701351165771f) + _S475 * _S469 * 0.27229699492454529f), (1.0f)));
        float3  _S477 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - material_2.albedo * make_float3 (_S473)), make_float3 (1.0f / (F32_max((_S476), (0.0000152587890625f)))));
        rebounce_0 = _S477;
    }
    else
    {
        rebounce_0 = _S451;
    }
    float3  _S478 = mix_0(_S452, material_2.albedo * rebounce_0, material_2.metallic);
    float3  F_1 = _S478 * scale_1;
    float _S479 = rgb_to_greyscale(F_1);
    float3  _S480 = reflect_0(in_dir_2, ggx_n_0);
    float _S481 = material_2.roughness;
    float _S482 = smithG1(_S481 * _S481, (F32_max((dot_0(n_i_4, _S480)), (0.0f))));
    bool _S483 = (frame_2.alphas.x) > 0.0f;
    float G1_l_0;
    if(_S483)
    {
        float3  _S484 = anisotropicLocal(_S480, frame_2.tangent, n_i_4);
        float _S485 = anisotropicG1(_S484, frame_2.alphas);
        G1_l_0 = _S485;
    }
    else
    {
        G1_l_0 = _S482;
    }
    float _S486 = 1.0f - material_2.metallic;
    float3  _S487 = make_float3 ((1.0f - material_2.transmission) * _S486) * (make_float3 (1.0f) - _S452 * make_float3 (G1_l_0)) * scale_1;
    float3  _S488 = make_float3 (material_2.transmission * _S486) * (make_float3 (1.0f) - _S452) * scale_1;
    float _S489 = (F32_max((_S479), (0.0f)));
    float _S490 = rgb_to_greyscale(_S487);
    float _S491 = (F32_max((_S490), (0.0f)));
    float _S492 = rgb_to_greyscale(_S488);
    float _S493 = sign_0(length_0(_S439));
    float _S494 = (F32_max((_S492 * _S493), (0.0f)));
    float _S495 = _S489 + _S491 + _S494 + toon_component_0;
    float _S496 = (F32_min((sheen_component_0), (1.0f)));
    bool _S497 = sheen_component_0 > 0.0f;
    bool _S498;
    if(_S497)
    {
        _S498 = !(_S495 > 0.0f);
    }
    else
    {
        _S498 = false;
    }
    float _S499 = _slang_select(_S498, 1.0f,_S496);
    float _S500 = (1.0f - _S499) / (F32_max((_S495), (0.0000152587890625f)));
    float _S501 = _S491 * _S500;
    float _S502 = _S489 * _S500;
    float _S503 = _S494 * _S500;
    return Weights_x24init_0(_S436, _S439, F_1, 1.0f, _S487, _S488, _S501, _S502, _S503, _S499, toon_component_0 * _S500, sheen_1, toon_1);
}

__device__ float translucentShare(BSDFMaterial material_3)
{
    float _S504 = rgb_to_greyscale(material_3.translucent);
    float _S505 = rgb_to_greyscale(material_3.albedo);
    float _S506 = _S504 / (_S505 + _S504);
    bool _S507 = _S504 > 0.0f;
    float _S508 = _slang_select(_S507, _S506,0.0f);
    return _S508;
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_4, Weights w_2)
{
    float _S509 = translucentShare(material_4);
    float _S510 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S511 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S512 = 1.0f - _S509;
    bool _S513 = n_i_dot_l_0 < 0.0f;
    float _S514 = _slang_select(_S513, _S509,_S512);
    float _S515 = _S511 * _S514;
    bool _S516 = _S509 > 0.0f;
    float _S517 = _slang_select(_S516, _S515,_S510);
    bool _S518 = n_i_dot_v_0 > 0.0f;
    float _S519 = _slang_select(_S518, _S517,0.0f);
    return _S519;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_0, float3  n_i_5, BSDFMaterial material_5, Weights w_3)
{
    float _S520 = translucentShare(material_5);
    bool _S521 = (dot_0(n_i_5, l_0)) < 0.0f;
    float3  _S522 = _slang_select(_S521, material_5.translucent,material_5.albedo);
    float _S523 = 1.0f - _S520;
    float _S524 = _slang_select(_S521, _S520,_S523);
    float3  _S525 = _S522 / make_float3 (_S524);
    bool _S526 = _S520 > 0.0f;
    float3  _S527 = _slang_select(_S526, _S525,material_5.albedo);
    return w_3.diffuse_weight * _S527 / make_float3 (w_3.p_diffuse);
}

__device__ float trowbridgeReitz(float alpha_4, float n_dot_h_0)
{
    float _S528 = alpha_4 * alpha_4;
    float _S529 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S528 * n_dot_h_0 * n_dot_h_0;
    return _S528 / (F32_max((3.14159274101257324f * _S529 * _S529), (1.17549435082228751e-38f)));
}

__device__ float anisotropicD(float3  h_0, float2  alphas_2)
{
    float _S530 = alphas_2.x;
    float _S531 = h_0.x / _S530;
    float _S532 = alphas_2.y;
    float _S533 = h_0.y / _S532;
    float _S534 = h_0.z;
    float _S535 = _S531 * _S531 + _S533 * _S533 + _S534 * _S534;
    return 1.0f / (F32_max((3.14159274101257324f * _S530 * _S532 * _S535 * _S535), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_6, float3  h_1, float3  n_i_6, float n_i_dot_v_1, float alpha_5, AnisotropicFrame frame_3, float v_dot_h_1)
{
    float _S536 = dot_0(n_i_6, h_1);
    float _S537 = smithG1(alpha_5, n_i_dot_v_1);
    float _S538 = _S537 * v_dot_h_1;
    float _S539 = trowbridgeReitz(alpha_5, _S536);
    float _S540 = _S538 * _S539 / n_i_dot_v_1;
    bool _S541 = alpha_5 > 0.0f;
    bool _S542;
    if(_S541)
    {
        _S542 = v_dot_h_1 > 0.0f;
    }
    else
    {
        _S542 = false;
    }
    if(_S542)
    {
        _S542 = _S536 > 0.0f;
    }
    else
    {
        _S542 = false;
    }
    if(_S542)
    {
        _S542 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S542 = false;
    }
    float _S543 = _slang_select(_S542, _S540,0.0f);
    bool _S544 = (frame_3.alphas.x) > 0.0f;
    float pdf_h_0;
    if(_S544)
    {
        float3  _S545 = anisotropicLocal(v_6, frame_3.tangent, n_i_6);
        float _S546 = anisotropicG1(_S545, frame_3.alphas);
        float3  _S547 = anisotropicLocal(h_1, frame_3.tangent, n_i_6);
        float _S548 = anisotropicD(_S547, frame_3.alphas);
        float _S549 = _S546 * _S548;
        float _S550 = _S549 * v_dot_h_1 / n_i_dot_v_1;
        bool _S551 = v_dot_h_1 > 0.0f;
        if(_S551)
        {
            _S542 = _S536 > 0.0f;
        }
        else
        {
            _S542 = false;
        }
        if(_S542)
        {
            _S542 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S542 = false;
        }
        float _S552 = _slang_select(_S542, _S550,0.0f);
        pdf_h_0 = _S552;
    }
    else
    {
        pdf_h_0 = _S543;
    }
    return pdf_h_0;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_1, Weights w_4, float eta_i_3, float eta_o_3)
{
    float _S553 = eta_i_3 * w_4.v_dot_h + eta_o_3 * l_dot_h_0;
    float _S554 = w_4.p_refract * pdf_h_1 * eta_o_3 * eta_o_3 * (F32_abs((l_dot_h_0))) / (_S553 * _S553);
    bool _S555 = eta_i_3 != eta_o_3;
    bool _S556;
    if(_S555)
    {
        _S556 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S556 = false;
    }
    float _S557 = _slang_select(_S556, _S554,0.0f);
    return _S557;
}

static __device__ float3  sqrt_0(float3  x_16)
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
        *_slang_vector_get_element_ptr(&result_6, i_8) = (F32_sqrt((_slang_vector_get_element(x_16, i_8))));
        i_8 = i_8 + int(1);
    }
    return result_6;
}

__device__ __forceinline__ float3  refractBSDF(float3  l_1, float3  n_i_7, float alpha_6, AnisotropicFrame frame_4, BSDFMaterial material_6, Weights w_5)
{
    float _S558 = - dot_0(n_i_7, l_1);
    float _S559 = smithG1(alpha_6, (F32_max((_S558), (0.0f))));
    bool _S560 = (frame_4.alphas.x) > 0.0f;
    float G1_l_1;
    if(_S560)
    {
        float3  _S561 = negate_0(n_i_7);
        float3  _S562 = anisotropicLocal(l_1, frame_4.tangent, _S561);
        float _S563 = anisotropicG1(_S562, frame_4.alphas);
        G1_l_1 = _S563;
    }
    else
    {
        G1_l_1 = _S559;
    }
    bool _S564 = (material_6.ior) == 1.0f;
    float _S565 = _slang_select(_S564, 1.0f,G1_l_1);
    return w_5.refract_weight * make_float3 (_S565) * sqrt_0(material_6.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_6)
{
    float _S566 = w_6.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S567 = n_i_dot_l_1 > 0.0f;
    bool _S568;
    if(_S567)
    {
        _S568 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S568 = false;
    }
    float _S569 = _slang_select(_S568, _S566,0.0f);
    return _S569;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_7, float3  n_i_8, BSDFMaterial material_7, Weights w_7)
{
    float3  _S570 = l_2 + v_7;
    float3  _S571 = ((((_S570)) * make_float3(rnorm3df(((_S570)).x, ((_S570)).y, ((_S570)).z))));
    float _S572 = dot_0(n_i_8, _S571);
    float _S573 = (F32_max((dot_0(n_i_8, l_2)), (0.0f)));
    float _S574 = (F32_max((dot_0(n_i_8, v_7)), (0.0f)));
    float _S575 = 1.0f / (F32_max((material_7.sheen_roughness), (0.05000000074505806f)));
    float _S576 = 1.0f - _S572 * _S572;
    float _S577 = (2.0f + _S575) * (F32_pow(((F32_max((_S576), (0.0f)))), (0.5f * _S575))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S573 + _S574 - _S573 * _S574)), (0.0000152587890625f)));
    bool _S578 = (material_7.velvet) > 0.0f;
    float f_1;
    if(_S578)
    {
        float _S579 = (F32_max((material_7.sheen_roughness), (0.00999999977648258f)));
        float _S580 = _S579 * _S579;
        float _S581 = (F32_max((_S576), (0.0000152587890625f)));
        float _S582 = (F32_exp((- _S572 * _S572 / (_S581 * _S580)))) / (3.14159274101257324f * _S580 * _S581 * _S581) * (F32_min((1.0f), (2.0f * _S572 * (F32_min((_S573), (_S574))) / (F32_max(((F32_abs((dot_0(_S571, v_7))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S573 * _S574), (0.0000152587890625f)));
        f_1 = _S582;
    }
    else
    {
        f_1 = _S577;
    }
    return w_7.sheen * make_float3 (f_1 * _S573 * 2.0f * 3.14159274101257324f / w_7.p_sheen_velvet);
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

__device__ __forceinline__ float toonP(float t_13, float a_5, float s_0)
{
    float _S583 = (F32_max((1.0f - (t_13 - a_5) / (F32_max((s_0), (0.0000152587890625f)))), (0.0f)));
    bool _S584 = t_13 < a_5;
    float _S585 = _slang_select(_S584, 1.0f,_S583);
    return _S585;
}

__device__ __forceinline__ float toonIntegral(float t_14, float a_6, float s_1, bool glossy_0)
{
    float _S586 = (F32_min((t_14), (a_6)));
    float _S587 = (F32_sin((_S586)));
    float _S588 = _S587 * _S587 / 2.0f;
    float _S589 = 1.0f - (F32_cos((_S586)));
    float _S590 = _slang_select(glossy_0, _S589,_S588);
    bool _S591 = t_14 > a_6;
    bool _S592;
    if(_S591)
    {
        _S592 = s_1 > 0.0f;
    }
    else
    {
        _S592 = false;
    }
    float integral_0;
    if(_S592)
    {
        if(glossy_0)
        {
            float _S593 = (F32_cos((a_6)));
            float _S594 = (F32_cos((t_14)));
            integral_0 = (1.0f + a_6 / s_1) * (_S593 - _S594) - ((F32_sin((t_14))) - t_14 * _S594 - ((F32_sin((a_6))) - a_6 * _S593)) / s_1;
        }
        else
        {
            float _S595 = 2.0f * a_6;
            float _S596 = (F32_cos((_S595)));
            float _S597 = 2.0f * t_14;
            float _S598 = (F32_cos((_S597)));
            integral_0 = (1.0f + a_6 / s_1) * (_S596 - _S598) / 4.0f - ((F32_sin((_S597))) / 8.0f - t_14 * _S598 / 4.0f - ((F32_sin((_S595))) / 8.0f - a_6 * _S596 / 4.0f)) / s_1;
        }
        float integral_1 = _S590 + integral_0;
        integral_0 = integral_1;
    }
    else
    {
        integral_0 = _S590;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_7, float s_2, float b_1, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S599;
    (&_S599)->glossy = glossy_1;
    (&_S599)->a = a_7;
    (&_S599)->s = s_2;
    (&_S599)->b = b_1;
    (&_S599)->norm = norm_0;
    (&_S599)->view = view_0;
    (&_S599)->axis = axis_0;
    return _S599;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_8, float3  n_i_9, BSDFMaterial material_8)
{
    float _S600 = material_8.toon.x;
    bool _S601 = _S600 < 0.0f;
    float _S602 = clamp_1(material_8.toon.y / _S600, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S603 = clamp_1(material_8.toon.z / _S600, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S604 = (F32_min((_S602 + _S603), (1.57079637050628662f)));
    float _S605 = dot_0(n_i_9, v_8);
    float _S606 = toonP((F32_acos(((F32_min((_S605), (1.0f)))))), _S602, _S603);
    float3  _S607 = make_float3 (2.0f * _S605) * n_i_9 - v_8;
    float3  _S608 = ((((_S607)) * make_float3(rnorm3df(((_S607)).x, ((_S607)).y, ((_S607)).z))));
    float3  _S609 = _slang_select(_S601, _S608,n_i_9);
    float _S610 = toonIntegral(_S604, _S602, _S603, _S601);
    return ToonProfile_x24init_0(_S601, _S602, _S603, _S604, 6.28318548202514648f * _S610, _S606, _S609);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_10, ToonProfile profile_1, Weights w_8)
{
    float _S611 = dot_0(n_i_10, l_3);
    float _S612 = dot_0(l_3, profile_1.axis);
    float _S613 = _slang_select(profile_1.glossy, _S612,_S611);
    float _S614 = (F32_acos((clamp_1(_S613, -1.0f, 1.0f))));
    float _S615 = toonP(_S614, profile_1.a, profile_1.s);
    float _S616 = w_8.p_toon * _S615;
    float _S617 = _slang_select(profile_1.glossy, 1.0f,_S611);
    float _S618 = _S616 * _S617 / profile_1.norm;
    bool _S619;
    if(profile_1.glossy)
    {
        _S619 = true;
    }
    else
    {
        _S619 = _S611 > 0.0f;
    }
    float _S620 = _slang_select(_S619, _S618,0.0f);
    return _S620;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_11, ToonProfile profile_2, Weights w_9)
{
    float _S621 = (F32_max((dot_0(n_i_11, l_4)), (0.0f)));
    float _S622 = _slang_select(profile_2.glossy, _S621,profile_2.view);
    return w_9.toon * make_float3 (_S622) / make_float3 (w_9.p_toon);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_2, Weights w_10)
{
    float _S623 = w_10.p_reflect * pdf_h_2 / (4.0f * w_10.v_dot_h);
    bool _S624 = pdf_h_2 > 0.0f;
    float _S625 = _slang_select(_S624, _S623,0.0f);
    return _S625;
}

__device__ __forceinline__ float3  reflectBSDF(float3  l_5, float3  n_i_12, float alpha_7, AnisotropicFrame frame_5, Weights w_11)
{
    float _S626 = dot_0(n_i_12, l_5);
    float _S627 = smithG1(alpha_7, (F32_max((_S626), (0.0f))));
    bool _S628 = (frame_5.alphas.x) > 0.0f;
    float G1_l_2;
    if(_S628)
    {
        float3  _S629 = anisotropicLocal(l_5, frame_5.tangent, n_i_12);
        float _S630 = anisotropicG1(_S629, frame_5.alphas);
        G1_l_2 = _S630;
    }
    else
    {
        G1_l_2 = _S627;
    }
    return make_float3 (w_11.reflect_weight * G1_l_2) * w_11.F / make_float3 (w_11.p_reflect);
}

__device__ __forceinline__ float3  BSDF(float3  in_dir_3, float3  out_dir_2, float3  n_7, BSDFMaterial material_9, float eta_i_4, float eta_o_4, bool refracted_2, uint random_state_4, FixedArray<float3 , 5>  * throughputs_0, FixedArray<float, 5>  * pdfs_0)
{
    float3  ggx_n_1;
    float3  _S631 = negate_0(in_dir_3);
    float _S632 = dot_0(n_7, _S631);
    float _S633 = sign_0(_S632);
    float3  _S634 = n_7 * make_float3 (_S633);
    float _S635 = dot_0(_S634, out_dir_2);
    float _S636 = material_9.roughness;
    float _S637 = _S636 * _S636;
    AnisotropicFrame _S638 = anisotropicFrame(material_9, _S634);
    SheenProfile _S639 = sheenProfile(_S631, _S634, material_9);
    float _S640 = rgb_to_greyscale(material_9.translucent);
    bool _S641 = _S640 > 0.0f;
    bool _S642 = (dot_0(n_7, out_dir_2) * _S632) < 0.0f;
    bool _S643 = (F32_abs((material_9.toon.x))) > 0.0f;
    uint _S644;
    if(_S643)
    {
        _S644 = 5U;
    }
    else
    {
        _S644 = 4U;
    }
    uint i_9 = 0U;
    for(;;)
    {
        if(i_9 < 5U)
        {
        }
        else
        {
            break;
        }
        float3  _S645 = make_float3 (0.0f);
        (*throughputs_0)[i_9] = _S645;
        (*pdfs_0)[i_9] = 0.0f;
        uint i_10 = i_9 + 1U;
        i_9 = i_10;
    }
    float3  _S646 = make_float3 (0.0f);
    Weights _S647 = Weights_x24init_0(0.0f, _S646, _S646, 0.0f, _S646, _S646, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, _S646, _S646);
    uint half_of_0 = 4294967295U;
    Weights w_12 = _S647;
    float3  ggx_n_2 = _S646;
    i_9 = 0U;
    for(;;)
    {
        if(i_9 < _S644)
        {
        }
        else
        {
            break;
        }
        uint _S648;
        if(i_9 == 3U)
        {
            _S648 = 4U;
        }
        else
        {
            if(i_9 == 4U)
            {
                _S648 = 6U;
            }
            else
            {
                _S648 = i_9;
            }
        }
        bool _S649 = _S648 == 0U;
        bool _S650;
        if(_S649)
        {
            _S650 = _S641;
        }
        else
        {
            _S650 = false;
        }
        bool _S651;
        if(_S650)
        {
            _S651 = _S642;
        }
        else
        {
            _S651 = _S648 == 1U;
        }
        bool _S652 = _S651 != refracted_2;
        if(_S652)
        {
            ggx_n_1 = ggx_n_2;
            uint i_11 = i_9 + 1U;
            ggx_n_2 = ggx_n_1;
            i_9 = i_11;
            continue;
        }
        uint _S653;
        if(_S648 == 6U)
        {
            _S653 = 0U;
        }
        else
        {
            if(_S648 == 4U)
            {
                _S653 = 2U;
            }
            else
            {
                _S653 = _S648;
            }
        }
        bool _S654 = _S653 != half_of_0;
        uint half_of_1;
        Weights w_13;
        if(_S654)
        {
            bool _S655 = _S653 == 0U;
            if(_S655)
            {
                float3  _S656 = sampledHalf(_S631, _S634, _S637, _S638, random_state_4);
                ggx_n_1 = _S656;
            }
            else
            {
                bool _S657 = _S653 == 1U;
                if(_S657)
                {
                    float3  _S658 = refractedHalf(in_dir_3, out_dir_2, n_7, eta_i_4, eta_o_4);
                    ggx_n_1 = _S658;
                }
                else
                {
                    float3  _S659 = reflectedHalf(in_dir_3, out_dir_2);
                    ggx_n_1 = _S659;
                }
            }
            Weights _S660 = lobeWeights(in_dir_3, _S631, _S634, ggx_n_1, _S638, _S639, material_9, eta_i_4, eta_o_4);
            w_13 = _S660;
            half_of_1 = _S653;
        }
        else
        {
            w_13 = w_12;
            ggx_n_1 = ggx_n_2;
            half_of_1 = half_of_0;
        }
        switch(_S648)
        {
        case 0U:
            {
                float _S661 = diffusePDF(_S635, (F32_abs((_S632))), material_9, w_13);
                (*pdfs_0)[int(0)] = _S661;
                float3  _S662 = diffuseBSDF(out_dir_2, _S634, material_9, w_13);
                (*throughputs_0)[int(0)] = _S662;
                break;
            }
        case 1U:
            {
                float _S663 = dot_0(out_dir_2, ggx_n_1);
                float _S664 = vndfPDF(_S631, ggx_n_1, _S634, (F32_abs((_S632))), _S637, _S638, w_13.v_dot_h);
                float _S665 = refractPDF(_S663, _S664, w_13, eta_i_4, eta_o_4);
                (*pdfs_0)[int(1)] = _S665;
                float3  _S666 = refractBSDF(out_dir_2, _S634, _S637, _S638, material_9, w_13);
                (*throughputs_0)[int(1)] = _S666;
                break;
            }
        case 4U:
            {
                float _S667 = sheenVelvetPDF(_S635, (F32_abs((_S632))), w_13);
                (*pdfs_0)[int(3)] = _S667;
                float3  _S668 = sheenVelvetBSDF(out_dir_2, _S631, _S634, material_9, w_13);
                (*throughputs_0)[int(3)] = _S668;
                break;
            }
        case 6U:
            {
                ToonProfile _S669 = toonProfile(_S631, _S634, material_9);
                float _S670 = toonPDF(out_dir_2, _S634, _S669, w_13);
                (*pdfs_0)[int(4)] = _S670;
                float3  _S671 = toonBSDF(out_dir_2, _S634, _S669, w_13);
                (*throughputs_0)[int(4)] = _S671;
                break;
            }
        default:
            {
                float _S672 = vndfPDF(_S631, ggx_n_1, _S634, (F32_abs((_S632))), _S637, _S638, w_13.v_dot_h);
                float _S673 = reflectPDF(_S672, w_13);
                (*pdfs_0)[int(2)] = _S673;
                float3  _S674 = reflectBSDF(out_dir_2, _S634, _S637, _S638, w_13);
                (*throughputs_0)[int(2)] = _S674;
                break;
            }
        }
        half_of_0 = half_of_1;
        w_12 = w_13;
        uint i_11 = i_9 + 1U;
        ggx_n_2 = ggx_n_1;
        i_9 = i_11;
    }
    i_9 = 0U;
    ggx_n_1 = _S646;
    for(;;)
    {
        if(i_9 < 5U)
        {
        }
        else
        {
            break;
        }
        bool _S675 = ((*pdfs_0)[i_9]) > 0.0f;
        if(_S675)
        {
            float3  f_2 = ggx_n_1 + (*throughputs_0)[i_9] * make_float3 ((*pdfs_0)[i_9]);
            ggx_n_1 = f_2;
        }
        uint i_12 = i_9 + 1U;
        i_9 = i_12;
    }
    return ggx_n_1;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_4, float3  dir_4, FKSurface * surface_1, float2  eta_1, bool is_inside_2, float pdf_0, uint random_state_5, FixedArray<float3 , 5>  * terms_0, FixedArray<float, 5>  * pdfs_1)
{
    bool _S676 = wrongSide_0(is_inside_2, false, dir_4, surface_1->geometry_n);
    float3  _S677 = BSDF(in_dir_4, dir_4, surface_1->smooth_n, surface_1->material, eta_1.x, eta_1.y, _S676, random_state_5, terms_0, pdfs_1);
    float3  _S678 = make_float3 (0.0f);
    uint i_13 = 0U;
    float3  f_3 = _S678;
    for(;;)
    {
        if(i_13 < 5U)
        {
        }
        else
        {
            break;
        }
        bool _S679 = ((*pdfs_1)[i_13]) > 0.0f;
        if(_S679)
        {
            float3  _S680 = (*terms_0)[i_13] * make_float3 ((*pdfs_1)[i_13]) / make_float3 ((*pdfs_1)[i_13] + pdf_0);
            (*terms_0)[i_13] = _S680;
            float3  f_4 = f_3 + (*terms_0)[i_13];
            f_3 = f_4;
        }
        uint i_14 = i_13 + 1U;
        i_13 = i_14;
    }
    return f_3;
}

__device__ float3  skyBSDF(float3  in_dir_5, float3  dir_5, FKSurface surface_2, float2  eta_2, bool is_inside_3, float pdf_1, uint random_state_6)
{
    FKSurface _S681 = surface_2;
    FixedArray<float3 , 5>  terms_1;
    FixedArray<float, 5>  pdfs_2;
    float3  _S682 = skyLobes_0(in_dir_5, dir_5, &_S681, eta_2, is_inside_3, pdf_1, random_state_6, &terms_1, &pdfs_2);
    return _S682;
}

static __device__ SkySample SkySample_x24init_0(float3  dir_6, float3  radiance_0, float3  color_0, uint random_state_7)
{
    SkySample _S683;
    (&_S683)->dir = dir_6;
    (&_S683)->radiance = radiance_0;
    (&_S683)->color = color_0;
    (&_S683)->random_state = random_state_7;
    return _S683;
}

static __device__ __noinline__ float3  skyColor_0(float3  in_dir_6, float3  dir_7, FKSurface * surface_3, float2  eta_3, bool is_inside_4, float pdf_2, uint random_state_8, uint depth_0)
{
    FixedArray<float3 , 5>  terms_2;
    FixedArray<float, 5>  pdfs_3;
    float3  _S684 = skyLobes_0(in_dir_6, dir_7, surface_3, eta_3, is_inside_4, pdf_2, random_state_8, &terms_2, &pdfs_3);
    float3  _S685 = make_float3 (0.0f);
    bool shaded_0 = false;
    float3  world_0 = _S685;
    uint i_15 = 0U;
    float3  color_1 = _S685;
    for(;;)
    {
        if(i_15 < 5U)
        {
        }
        else
        {
            break;
        }
        bool _S686 = (pdfs_3[i_15]) > 0.0f;
        if(_S686)
        {
            bool _S687 = (fcptWorldReadsPath());
            bool _S688;
            if(_S687)
            {
                _S688 = true;
            }
            else
            {
                _S688 = !shaded_0;
            }
            bool shaded_1;
            float3  world_1;
            if(_S688)
            {
                uint _S689;
                if(i_15 == 3U)
                {
                    _S689 = 4U;
                }
                else
                {
                    if(i_15 == 4U)
                    {
                        _S689 = 6U;
                    }
                    else
                    {
                        _S689 = i_15;
                    }
                }
                float3  _S690 = (fcptEnvMapSample((dir_7), (depth_0), (_S689)));
                world_1 = _S690;
                shaded_1 = true;
            }
            else
            {
                world_1 = world_0;
                shaded_1 = shaded_0;
            }
            float3  color_2 = color_1 + terms_2[i_15] * world_1;
            shaded_0 = shaded_1;
            world_0 = world_1;
            color_1 = color_2;
        }
        uint i_16 = i_15 + 1U;
        i_15 = i_16;
    }
    return color_1;
}

static __device__ SkySample sampleSky_0(FKRay * ray_0, FKSurface * surface_4, float2  eta_4, bool is_inside_5, uint init_random_state_0, uint lobe_state_0, ShadowContext * context_2)
{
    uint2  _S691 = (fcptEnvironmentCdfSize());
    uint2  _S692 = make_uint2 (1U, 0U);
    uint2  _S693 = _S691 - _S692;
    Random _S694 = pcg(init_random_state_0);
    Random _S695 = pcg(_S694.state);
    Random _S696 = pcg(_S695.state);
    Random _S697 = pcg(_S696.state);
    uint _S698 = _S693.x;
    uint _S699 = searchCDF_0(make_uint2 (_S698, 0U), make_uint2 (0U, 1U), _S693.y, _S694.value);
    uint _S700 = searchCDF_0(make_uint2 (0U, _S699), _S692, _S698, _S695.value);
    float2  _S701 = make_float2 ((float)_S693.x, (float)_S693.y);
    float2  _S702 = (make_float2 (float(_S700), float(_S699)) + make_float2 (_S696.value, _S697.value)) / _S701 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S703 = _S702.y;
    float _S704 = (F32_sin((_S703)));
    float _S705 = _S702.x;
    float3  _S706 = skyFrame_0(make_float3 (_S704 * (F32_cos((_S705))), (F32_cos((_S703))), _S704 * (F32_sin((_S705)))));
    float _S707 = environmentPdf_0(_S706);
    float3  _S708 = ray_0->unit_direction;
    float3  _S709 = skyBSDF(ray_0->unit_direction, _S706, *surface_4, eta_4, is_inside_5, _S707, lobe_state_0);
    bool _S710 = !(_S707 > 0.0f);
    bool _S711;
    if(_S710)
    {
        _S711 = true;
    }
    else
    {
        _S711 = all_1(_S709 == make_float3 (0.0f));
    }
    if(_S711)
    {
        float3  _S712 = make_float3 (0.0f);
        return SkySample_x24init_0(_S706, _S712, _S712, _S697.state);
    }
    bool _S713 = (fcptWorldReadsPath());
    float3  seen_0;
    if(_S713)
    {
        float3  _S714 = skyColor_0(_S708, _S706, surface_4, eta_4, is_inside_5, _S707, lobe_state_0, context_2->depth + 1U);
        seen_0 = _S714;
    }
    else
    {
        seen_0 = _S709;
    }
    float3  _S715 = skyRadiance_0(ray_0->origin, surface_4, is_inside_5, _S706, context_2, _S697.state);
    return SkySample_x24init_0(_S706, _S715, seen_0 * _S715, _S697.state);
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

static __device__ float3  hairLight_0(FKSurface * surface_5, float3  in_dir_7, TreeSample * light_1, bool competing_0)
{
    SampleBSDF _S716 = (fcptConnectHair((surface_5->hair), ((&surface_5->material)->albedo), ((&surface_5->material)->specular_tint), (in_dir_7), (light_1->dir)));
    float3  _S717 = _S716.throughput * make_float3 (_S716.pdf);
    float _S718 = light_1->density;
    float _S719 = 1.0f + _S716.pdf * _S716.pdf / (light_1->density * light_1->density);
    bool _S720;
    if(competing_0)
    {
        _S720 = _S718 > 0.0f;
    }
    else
    {
        _S720 = false;
    }
    float _S721 = _slang_select(_S720, _S719,1.0f);
    return _S717 / make_float3 (_S721) * light_1->radiance;
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_8, float3  radiance_1, float density_0, uint random_state_9)
{
    TreeSample _S722;
    (&_S722)->dir = dir_8;
    (&_S722)->radiance = radiance_1;
    (&_S722)->density = density_0;
    (&_S722)->random_state = random_state_9;
    return _S722;
}

__device__ uint pickChild(LightNode first_1, LightNode second_1, float3  p_13, float3  normal_3, float * pick_0, float * probability_3)
{
    float _S723 = importance(first_1, p_13, normal_3);
    float _S724 = importance(second_1, p_13, normal_3);
    float2  _S725 = make_float2 (_S723, _S724);
    bool _S726 = _S723 == 0.0f;
    bool _S727;
    if(_S726)
    {
        _S727 = _S724 == 0.0f;
    }
    else
    {
        _S727 = false;
    }
    if(_S727)
    {
        return 2U;
    }
    float _S728 = _S723 + _S724;
    bool _S729 = _S724 > 0.0f;
    if(_S729)
    {
        _S727 = (*pick_0 * _S728) >= _S723;
    }
    else
    {
        _S727 = false;
    }
    uint _S730 = uint(_S727);
    float _S731 = (F32_min(((*pick_0 * _S728 - float(_S730) * _S723) / _slang_vector_get_element(_S725, _S730)), (0.99999994039535522f)));
    *pick_0 = _S731;
    float _S732 = *probability_3 * (_slang_vector_get_element(_S725, _S730) / _S728);
    *probability_3 = _S732;
    return _S730;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_14, float u1_0, float u2_0)
{
    float3  _S733 = center_1 - p_14;
    float _S734 = radius_1 * radius_1 / dot_0(_S733, _S733);
    float _S735 = u1_0 * _S734 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S734), (0.0f)))))));
    float _S736 = 2.0f * u1_0;
    bool _S737 = _S734 >= 1.0f;
    float _S738 = _slang_select(_S737, _S736,_S735);
    float _S739 = (F32_sqrt(((F32_max((_S738 * (2.0f - _S738)), (0.0f))))));
    float _S740 = 6.28318548202514648f * u2_0;
    float3  _S741 = make_float3 (_S739 * (F32_cos((_S740))), 1.0f - _S738, _S739 * (F32_sin((_S740))));
    float3  _S742 = ((((_S733)) * make_float3(rnorm3df(((_S733)).x, ((_S733)).y, ((_S733)).z))));
    float3  _S743 = tangentToWorld(_S741, _S742);
    return _S743;
}

__device__ float3  pointLightRadiance(float3  color_3, float intensity_0, float radius_2)
{
    return color_3 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S744 = center_2 - ray_1->origin;
    float _S745 = dot_0(_S744, ray_1->unit_direction);
    float _S746 = dot_0(_S744, _S744) - _S745 * _S745;
    float _S747 = radius_3 * radius_3;
    bool _S748 = _S746 > _S747;
    if(_S748)
    {
        return 4.294967296e+09f;
    }
    float _S749 = (F32_sqrt((_S747 - _S746)));
    float _S750 = _S745 - _S749;
    float _S751 = _S745 + _S749;
    bool _S752 = _S750 > 0.0000152587890625f;
    bool _S753;
    if(_S752)
    {
        _S753 = _S750 < max_len_0;
    }
    else
    {
        _S753 = false;
    }
    if(_S753)
    {
        return _S750;
    }
    bool _S754 = _S751 > 0.0000152587890625f;
    if(_S754)
    {
        _S753 = _S751 < max_len_0;
    }
    else
    {
        _S753 = false;
    }
    if(_S753)
    {
        return _S751;
    }
    return 4.294967296e+09f;
}

static __device__ float3  mul_0(float3  left_1, Matrix<float, 3, 3>  right_1)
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
        int i_17 = int(0);
        float sum_0 = 0.0f;
        for(;;)
        {
            if(i_17 < int(3))
            {
            }
            else
            {
                break;
            }
            float sum_1 = sum_0 + _slang_vector_get_element(left_1, i_17) * _slang_vector_get_element(right_1.rows[i_17], j_1);
            i_17 = i_17 + int(1);
            sum_0 = sum_1;
        }
        *_slang_vector_get_element_ptr(&result_7, j_1) = sum_0;
        j_1 = j_1 + int(1);
    }
    return result_7;
}

static __device__ float3  emitted_0(float3  emissive_0, float3  dir_9, float3  n_8)
{
    float _S755 = sign_0(dot_0(- dir_9, n_8));
    float3  _S756 = emissive_0 * make_float3 ((F32_max((_S755), (0.0f))));
    bool _S757 = ((true));
    float3  _S758 = _slang_select(_S757, emissive_0,_S756);
    return _S758;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_2, float3  geometry_n_1, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S759 = pcg(init_random_state_1);
    Random _S760 = pcg(_S759.state);
    Random _S761 = pcg(_S760.state);
    float3  _S762 = make_float3 (0.0f);
    TreeSample _S763 = TreeSample_x24init_0(_S762, _S762, 0.0f, _S761.state);
    TreeSample sample_0 = _S763;
    float3  _S764 = _slang_select(sided_0, _S762,smooth_n_2);
    float3  _S765 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_2;
    float pick_1 = _S759.value;
    float probability_4 = 1.0f;
    uint n_9 = 0U;
    for(;;)
    {
        uint4  _S766 = (fcptLightNode((n_9)));
        if((_S766.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S767 = (fcptLightSecond((n_9)));
        uint _S768 = n_9 + 1U;
        LightNode _S769 = (fcptLightBounds((_S768)));
        LightNode _S770 = (fcptLightBounds((_S767)));
        uint _S771 = pickChild(_S769, _S770, origin_4, _S764, &pick_1, &probability_4);
        bool _S772 = _S771 > 1U;
        if(_S772)
        {
            return sample_0;
        }
        bool _S773 = _S771 == 1U;
        uint _S774 = _slang_select(_S773, _S767,_S768);
        n_9 = _S774;
    }
    bool _S775 = n_9 == 0U;
    bool _S776;
    if(_S775)
    {
        LightNode _S777 = (fcptLightBounds((0U)));
        float _S778 = importance(_S777, origin_4, _S764);
        _S776 = !(_S778 > 0.0f);
    }
    else
    {
        _S776 = false;
    }
    if(_S776)
    {
        return sample_0;
    }
    uint4  _S779 = (fcptLightNode((n_9)));
    FKHit _S780 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    bool _S781 = (_S779.x) == 2U;
    float3  emitter_point_0;
    float3  lift_n_0;
    float3  shadow_1;
    FKHit emitter_0;
    if(_S781)
    {
        FKLight _S782 = (fcptLight((_S779.y)));
        if(sided_0)
        {
            float _S783 = sign_0(dot_0(geometry_n_1, _S782.position - origin_4));
            float3  lift_n_1 = smooth_n_2 * make_float3 (_S783);
            float3  _S784 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            emitter_point_0 = _S784;
            lift_n_0 = lift_n_1;
        }
        else
        {
            emitter_point_0 = _S765;
            lift_n_0 = smooth_n_2;
        }
        bool _S785 = (_S782.variance) == 0.0f;
        if(_S785)
        {
            float3  _S786 = _S782.position - emitter_point_0;
            float3  _S787 = ((((_S786)) * make_float3(rnorm3df(((_S786)).x, ((_S786)).y, ((_S786)).z))));
            (&sample_0)->dir = _S787;
            float3  _S788 = _S782.color * make_float3 (_S782.intensity) / make_float3 (dot_0(_S786, _S786) * probability_4);
            (&sample_0)->radiance = _S788;
            shadow_1 = _S786;
        }
        else
        {
            float3  _S789 = sampleSphere(_S782.position, _S782.variance, emitter_point_0, _S760.value, _S761.value);
            (&sample_0)->dir = _S789;
            float _S790 = sphereDensity(_S782.position, _S782.variance, emitter_point_0);
            float _S791 = probability_4 * _S790;
            (&sample_0)->density = _S791;
            float3  _S792 = pointLightRadiance(_S782.color, _S782.intensity, _S782.variance);
            float3  _S793 = _S792 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S793;
            FKRay _S794 = Ray_x24init_0(emitter_point_0, (&sample_0)->dir);
            float _S795 = raySphere_0(_S782.position, _S782.variance, &_S794, 4.294967296e+09f);
            float3  _S796 = (&sample_0)->dir * make_float3 (_S795);
            shadow_1 = _S796;
        }
        emitter_0 = _S780;
        emitter_point_0 = _S762;
    }
    else
    {
        uint _S797 = _S779.y;
        uint _S798 = (fcptTriangleOffset((_S797)));
        uint _S799 = _S798 + _S779.z;
        Matrix<float, 3, 3>  _S800 = (fcptWorldTriangle((_S797), (_S799)));
        float _S801 = (F32_sqrt((_S760.value)));
        float2  _S802 = make_float2 (_S801 * (1.0f - _S761.value), _S801 * _S761.value);
        float3  _S803 = mul_0(make_float3 (1.0f - _S801, _S802.x, _S802.y), _S800);
        if(sided_0)
        {
            float _S804 = sign_0(dot_0(geometry_n_1, _S803 - origin_4));
            float3  lift_n_2 = smooth_n_2 * make_float3 (_S804);
            float3  _S805 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            emitter_point_0 = _S805;
            lift_n_0 = lift_n_2;
        }
        else
        {
            bool _S806 = !((dot_0(smooth_n_2, _S803 - origin_4)) > 0.0f);
            if(_S806)
            {
                return sample_0;
            }
            emitter_point_0 = _S765;
            lift_n_0 = smooth_n_2;
        }
        FKHit emitter_1 = Hit_x24init_0(_S802, _S797, _S799, 0U, 0.0f);
        float3  _S807 = _S803 - emitter_point_0;
        float3  _S808 = ((((_S807)) * make_float3(rnorm3df(((_S807)).x, ((_S807)).y, ((_S807)).z))));
        (&sample_0)->dir = _S808;
        float _S809 = solidAngle(probability_4, cross_0(_S800.rows[int(1)] - _S800.rows[int(0)], _S800.rows[int(2)] - _S800.rows[int(0)]), _S807);
        (&sample_0)->density = _S809;
        bool _S810 = (fcptShadowFirst());
        bool _S811 = !_S810;
        if(_S811)
        {
            FKSurface _S812 = (fcptLightSurfaceAt((emitter_1), (_S803), (_S761.state), ((&sample_0)->dir), (context_3->depth), (length_0(_S803 - origin_4))));
            (&sample_0)->random_state = _S812.random_state;
            float3  _S813 = emitted_0(_S812.material.emissive, (&sample_0)->dir, _S812.smooth_n);
            float3  _S814 = _slang_select(_S812.skip, _S762,_S813);
            float3  _S815 = _S814 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S815;
        }
        shadow_1 = _S807;
        emitter_0 = emitter_1;
        emitter_point_0 = _S803;
    }
    FKHit _S816 = emitter_0;
    float3  _S817 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, _S761.state, &_S816);
    bool _S818 = (fcptShadowFirst());
    if(_S818)
    {
        _S776 = (emitter_0.instance_index) != 4294967295U;
    }
    else
    {
        _S776 = false;
    }
    if(_S776)
    {
        _S776 = !all_1(_S817 == _S762);
    }
    else
    {
        _S776 = false;
    }
    if(_S776)
    {
        FKSurface _S819 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (_S761.state), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S819.random_state;
        float3  _S820 = emitted_0(_S819.material.emissive, (&sample_0)->dir, _S819.smooth_n);
        float3  _S821 = _slang_select(_S819.skip, _S762,_S820);
        float3  _S822 = _S821 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S822;
    }
    float3  _S823 = (&sample_0)->radiance * _S817;
    bool _S824 = all_1(_S817 == _S762);
    float3  _S825 = _slang_select(_S824, _S762,_S823);
    (&sample_0)->radiance = _S825;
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

__device__ float powerHeuristic(float a_8, float b_2)
{
    float _S826 = 1.0f / (1.0f + b_2 / a_8 * (b_2 / a_8));
    bool _S827 = b_2 > 0.0f;
    float _S828 = _slang_select(_S827, _S826,1.0f);
    return _S828;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_1, float3  light_point_1)
{
    bool _S829 = vertex_0->none;
    if(_S829)
    {
        return 1.0f;
    }
    uint _S830 = (fcptLightSlot((*hit_1)));
    float _S831 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S830, light_point_1);
    float _S832 = powerHeuristic(vertex_0->pdf, _S831);
    return _S832;
}

static __device__ float3  environment_0(float3  dir_10, uint depth_1, uint lobe_0)
{
    uint2  _S833 = (fcptEnvironmentMapSize());
    bool _S834 = all_0(_S833 > make_uint2 (1U));
    if(_S834)
    {
        float3  _S835 = (fcptEnvMapSample((dir_10), (depth_1), (lobe_0)));
        return _S835;
    }
    float3  _S836 = (fcptAmbient());
    return _S836;
}

static __device__ bool environmentMapped_0()
{
    uint2  _S837 = (fcptEnvironmentCdfSize());
    bool _S838 = !all_0(_S837 > make_uint2 (1U));
    if(_S838)
    {
        return false;
    }
    uint2  _S839 = (fcptEnvironmentMapSize());
    return all_0(_S839 > make_uint2 (1U));
}

static __device__ float escapeWeight_0(float pdf_3, float3  dir_11)
{
    bool _S840 = pdf_3 <= 0.0f;
    bool _S841;
    if(_S840)
    {
        _S841 = true;
    }
    else
    {
        bool _S842 = environmentMapped_0();
        _S841 = !_S842;
    }
    if(_S841)
    {
        return 1.0f;
    }
    float _S843 = environmentPdf_0(dir_11);
    return pdf_3 / (pdf_3 + _S843);
}

static __device__ void restir_duplicates_0(uint3  global_invocation_id_1, uint3  local_invocation_id_0, uint local_invocation_index_3)
{
    uint2  _S844 = uint2 {global_invocation_id_1.x, global_invocation_id_1.y};
    int2  _S845 = make_int2 ((int)_S844.x, (int)_S844.y);
    uint _S846 = previousSeed_0(_S845);
    int y_5 = int(-8);
    uint count_2 = 0U;
    for(;;)
    {
        if(y_5 <= int(8))
        {
        }
        else
        {
            break;
        }
        int x_17 = int(-8);
        for(;;)
        {
            if(x_17 <= int(8))
            {
            }
            else
            {
                break;
            }
            uint _S847 = previousSeed_0(_S845 + make_int2 (x_17, y_5));
            bool _S848 = _S847 == _S846;
            uint _S849 = _slang_select(_S848, 1U,0U);
            uint count_3 = count_2 + _S849;
            int x_18 = x_17 + int(1);
            x_17 = x_18;
            count_2 = count_3;
        }
        int y_6 = y_5 + int(1);
        y_5 = y_6;
    }
    float _S850 = float(count_2 - 1U) / 288.0f;
    bool _S851 = _S846 != 0U;
    float _S852 = _slang_select(_S851, _S850,0.0f);
    fcptStoreDuplication((_S845), (make_uint4 ((F32_asuint((_S852))), 0U, 0U, 0U)));
    return;
}

static __device__ float3  abs_0(float3  x_19)
{
    float3  result_8;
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
        *_slang_vector_get_element_ptr(&result_8, i_18) = (F32_abs((_slang_vector_get_element(x_19, i_18))));
        i_18 = i_18 + int(1);
    }
    return result_8;
}

__device__ float resamplingTarget(float3  f_5)
{
    float _S853 = rgb_to_greyscale(abs_0(f_5));
    return _S853;
}

__device__ uint stream(uint seed_3, uint index_0)
{
    uint _S854 = hash(index_0);
    uint _S855 = hash(seed_3 ^ _S854);
    return _S855;
}

static __device__ float4  asfloat_0(uint4  x_20)
{
    float4  result_9;
    int i_19 = int(0);
    for(;;)
    {
        if(i_19 < int(4))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_9, i_19) = (U32_asfloat((_slang_vector_get_element(x_20, i_19))));
        i_19 = i_19 + int(1);
    }
    return result_9;
}

__device__ void offer(Selection * sel_2, Reservoir candidate_0, float3  weight_0)
{
    float _S856 = resamplingTarget(weight_0);
    bool _S857 = _S856 > 0.0f;
    bool _S858;
    if(_S857)
    {
        _S858 = _S856 < 3.00000000549775576e+38f;
    }
    else
    {
        _S858 = false;
    }
    bool _S859 = !_S858;
    if(_S859)
    {
        return;
    }
    bool _S860 = sel_2->sums;
    if(_S860)
    {
        float3  _S861 = sel_2->color + weight_0;
        sel_2->color = _S861;
        return;
    }
    float _S862 = sel_2->w_sum + _S856;
    sel_2->w_sum = _S862;
    float3  _S863 = sel_2->color + weight_0;
    sel_2->color = _S863;
    Random _S864 = pcg(sel_2->random_state);
    sel_2->random_state = _S864.state;
    bool _S865 = (_S864.value * sel_2->w_sum) <= _S856;
    if(_S865)
    {
        sel_2->r = candidate_0;
    }
    return;
}

__device__ void offerShifted(Selection * sel_3, Reservoir r_3, Shift shifted_0, float mis_0)
{
    Reservoir candidate_1 = r_3;
    float3  _S866 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_1)->f = _S866;
    float _S867 = r_3.jac * shifted_0.jac;
    (&candidate_1)->jac = _S867;
    offer(sel_3, candidate_1, make_float3 (mis_0) * shifted_0.f * make_float3 (r_3.w));
    return;
}

__device__ Reservoir finalize(Selection sel_4, float c_1)
{
    Reservoir r_4 = sel_4.r;
    float _S868 = resamplingTarget((&r_4)->f);
    float _S869 = sel_4.w_sum / _S868;
    bool _S870 = _S868 > 0.0f;
    float _S871 = _slang_select(_S870, _S869,0.0f);
    (&r_4)->w = _S871;
    (&r_4)->c = c_1;
    return r_4;
}

static __device__ uint2  asuint_0(float2  x_21)
{
    uint2  result_10;
    int i_20 = int(0);
    for(;;)
    {
        if(i_20 < int(2))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_10, i_20) = (F32_asuint((_slang_vector_get_element(x_21, i_20))));
        i_20 = i_20 + int(1);
    }
    return result_10;
}

static __device__ void restir_spatial_0(uint3  global_invocation_id_2)
{
    uint2  _S872 = uint2 {global_invocation_id_2.x, global_invocation_id_2.y};
    int2  _S873 = make_int2 ((int)_S872.x, (int)_S872.y);
    float3  _S874 = make_float3 (0.0f);
    FKHit _S875 = Hit_x24init_0(make_float2 (0.0f), 0U, 0U, 0U, 0.0f);
    Domain _S876 = Domain_x24init_0(_S874, _S874, &_S875, 0.0f, 0.0f);
    Domain dom_4 = _S876;
    bool _S877 = (fcptCurrentDomain((_S873), (&dom_4)));
    bool _S878 = !_S877;
    if(_S878)
    {
        Reservoir _S879 = (Reservoir{});
        fcptStoreReservoirPrevious((_S873), (_S879), ((&dom_4)->hit));
        return;
    }
    Reservoir _S880 = (fcptLoadReservoirTemporal((_S873)));
    uint t_15 = 0U;
    float count_4 = 0.0f;
    float c_sum_0 = _S880.c;
    for(;;)
    {
        uint _S881 = (fcptRestirNeighbours());
        if(t_15 < _S881)
        {
        }
        else
        {
            break;
        }
        int2  _S882 = partner_0(_S873, t_15);
        Domain neighbor_0 = _S876;
        bool _S883 = (fcptCurrentDomain((_S882), (&neighbor_0)));
        if(_S883)
        {
            float count_5 = count_4 + 1.0f;
            uint4  _S884 = (fcptReservoirTemporal((_S882), (0U)));
            float c_sum_1 = c_sum_0 + (U32_asfloat((_S884.w)));
            count_4 = count_5;
            c_sum_0 = c_sum_1;
        }
        uint t_16 = t_15 + 1U;
        t_15 = t_16;
    }
    float _S885 = _S880.c / (F32_max((count_4), (1.0f)));
    float _S886 = resamplingTarget(_S880.f);
    bool _S887 = count_4 == 0.0f;
    float _S888 = _slang_select(_S887, 1.0f,0.0f);
    Selection _S889 = (Selection{});
    Selection sel_5 = _S889;
    uint _S890 = (fcptFrame());
    uint _S891 = hash(_S890);
    uint _S892 = global_invocation_id_2.x;
    uint2  _S893 = (fcptRenderSize());
    uint _S894 = stream(_S891, _S892 + _S893.x * global_invocation_id_2.y);
    uint _S895 = stream(_S894, 195U);
    (&sel_5)->random_state = _S895;
    t_15 = 0U;
    float canonical_mis_0 = _S888;
    for(;;)
    {
        uint _S896 = (fcptRestirNeighbours());
        if(t_15 < _S896)
        {
        }
        else
        {
            break;
        }
        int2  _S897 = partner_0(_S873, t_15);
        Domain neighbor_dom_0 = _S876;
        bool _S898 = (fcptCurrentDomain((_S897), (&neighbor_dom_0)));
        if(_S898)
        {
            Reservoir _S899 = (fcptLoadReservoirTemporal((_S897)));
            uint4  _S900 = (fcptShiftData((_S897), (t_15)));
            float4  _S901 = asfloat_0(_S900);
            uint4  _S902 = (fcptShiftData((_S873), (t_15)));
            float4  _S903 = asfloat_0(_S902);
            float _S904 = (_S899.c + _S885) / c_sum_0;
            bool _S905 = _S886 > 0.0f;
            float canonical_mis_1;
            if(_S905)
            {
                float _S906 = _S904 * _S885 * _S886;
                float _S907 = _S885 * _S886;
                float _S908 = resamplingTarget(float3 {_S903.x, _S903.y, _S903.z});
                float canonical_mis_2 = canonical_mis_0 + _S906 / (_S907 + _S899.c * _S908);
                canonical_mis_1 = canonical_mis_2;
            }
            else
            {
                canonical_mis_1 = canonical_mis_0;
            }
            float _S909 = resamplingTarget(_S899.f);
            float3  _S910 = float3 {_S901.x, _S901.y, _S901.z};
            Shift _S911 = Shift_x24init_0(_S910, _S901.w);
            float _S912 = _S904 * _S899.c * _S909;
            float _S913 = _S899.c * _S909;
            float _S914 = resamplingTarget(_S910);
            offerShifted(&sel_5, _S899, _S911, _S912 / (_S913 + _S885 * _S914));
            canonical_mis_0 = canonical_mis_1;
        }
        uint t_17 = t_15 + 1U;
        t_15 = t_17;
    }
    offerShifted(&sel_5, _S880, Shift_x24init_0(_S880.f, 1.0f), canonical_mis_0);
    Reservoir _S915 = finalize(sel_5, c_sum_0);
    fcptStoreReservoirPrevious((_S873), (_S915), ((&dom_4)->hit));
    fcptStorePreviousLayer((_S873), (5U), (make_uint4 (asuint_0((&(&dom_4)->hit)->uv).x, asuint_0((&(&dom_4)->hit)->uv).y, 0U, 0U)));
    fcptAddColor((_S873), (make_float4 ((&sel_5)->color.x, (&sel_5)->color.y, (&sel_5)->color.z, 0.0f)));
    return;
}

static __device__ uint3  asuint_1(float3  x_22)
{
    uint3  result_11;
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
        *_slang_vector_get_element_ptr(&result_11, i_21) = (F32_asuint((_slang_vector_get_element(x_22, i_21))));
        i_21 = i_21 + int(1);
    }
    return result_11;
}

static __device__ void restir_shift_0(uint3  workgroup_id_1, uint local_invocation_index_4)
{
    uint _S916 = queuedShift_0(workgroup_id_1, local_invocation_index_4);
    bool _S917 = _S916 != 4294967295U;
    if(_S917)
    {
        uint2  _S918 = make_uint2 (_S916, _S916 >> 14U) & make_uint2 (16383U);
        int2  _S919 = make_int2 ((int)_S918.x, (int)_S918.y);
        ShiftJob _S920 = (ShiftJob{});
        ShiftJob shift_job_0 = _S920;
        Shift _S921 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
        uint _S922 = _S916 >> 28U;
        bool _S923 = spatialJob_0(_S919, _S922, &shift_job_0, true);
        Shift shifted_1;
        if(_S923)
        {
            Domain _S924 = (&shift_job_0)->dom;
            Reservoir _S925 = (&shift_job_0)->r;
            Shift _S926 = passShift_0(&_S924, &_S925);
            shifted_1 = _S926;
        }
        else
        {
            shifted_1 = _S921;
        }
        fcptStoreShiftData((_S919), (_S922), (make_uint4 (asuint_1(shifted_1.f).x, asuint_1(shifted_1.f).y, asuint_1(shifted_1.f).z, (F32_asuint((shifted_1.jac))))));
    }
    return;
}

static __device__ void restir_prepass_0(uint3  global_invocation_id_3, uint local_invocation_index_5)
{
    uint2  _S927 = uint2 {global_invocation_id_3.x, global_invocation_id_3.y};
    int2  _S928 = make_int2 ((int)_S927.x, (int)_S927.y);
    FixedArray<uint, 3>  _S929;
    spatialBins_0(_S928, &_S929);
    FixedArray<uint, 3>  _S930 = _S929;
    uint t_18 = 0U;
    for(;;)
    {
        if(t_18 < 3U)
        {
        }
        else
        {
            break;
        }
        bool _S931 = (_S930[t_18]) == 40U;
        if(_S931)
        {
            fcptStoreShiftData((_S928), (t_18), (make_uint4 (0U)));
        }
        uint t_19 = t_18 + 1U;
        t_18 = t_19;
    }
    FixedArray<uint, 3>  _S932 = _S930;
    queueShifts_0(_S928, &_S932, global_invocation_id_3, local_invocation_index_5);
    return;
}

static __device__ void restir_count_0(uint3  global_invocation_id_4, uint local_invocation_index_6)
{
    uint2  _S933 = uint2 {global_invocation_id_4.x, global_invocation_id_4.y};
    int2  _S934 = make_int2 ((int)_S933.x, (int)_S933.y);
    FixedArray<uint, 3>  _S935;
    spatialBins_0(_S934, &_S935);
    FixedArray<uint, 3>  _S936 = _S935;
    countShifts_0(&_S936, local_invocation_index_6);
    return;
}

static __device__ void restir_temporal_shift_0(uint3  workgroup_id_2, uint local_invocation_index_7)
{
    uint _S937 = queuedShift_0(workgroup_id_2, local_invocation_index_7);
    bool _S938 = _S937 != 4294967295U;
    if(_S938)
    {
        uint2  _S939 = make_uint2 (_S937, _S937 >> 14U) & make_uint2 (16383U);
        int2  _S940 = make_int2 ((int)_S939.x, (int)_S939.y);
        int2  _S941 = storedNeighbor_0(_S940);
        uint _S942 = _S937 >> 28U;
        Shift _S943 = temporalShiftAt_0(_S940, _S941, _S942);
        fcptStoreTemporalShift((_S940), (_S942), (make_uint4 (asuint_1(_S943.f).x, asuint_1(_S943.f).y, asuint_1(_S943.f).z, (F32_asuint((_S943.jac))))));
    }
    return;
}

static __device__ void restir_temporal_prepass_0(uint3  global_invocation_id_5, uint local_invocation_index_8)
{
    uint2  _S944 = uint2 {global_invocation_id_5.x, global_invocation_id_5.y};
    int2  _S945 = make_int2 ((int)_S944.x, (int)_S944.y);
    FixedArray<uint, 3>  _S946;
    temporalBins_0(_S945, &_S946);
    FixedArray<uint, 3>  _S947 = _S946;
    uint t_20 = 0U;
    for(;;)
    {
        if(t_20 < 2U)
        {
        }
        else
        {
            break;
        }
        bool _S948 = (_S947[t_20]) == 40U;
        if(_S948)
        {
            fcptStoreTemporalShift((_S945), (t_20), (make_uint4 (0U)));
        }
        uint t_21 = t_20 + 1U;
        t_20 = t_21;
    }
    FixedArray<uint, 3>  _S949 = _S947;
    queueShifts_0(_S945, &_S949, global_invocation_id_5, local_invocation_index_8);
    return;
}

static __device__ void restir_temporal_count_0(uint3  global_invocation_id_6, uint local_invocation_index_9)
{
    uint2  _S950 = uint2 {global_invocation_id_6.x, global_invocation_id_6.y};
    int2  _S951 = make_int2 ((int)_S950.x, (int)_S950.y);
    bool _S952 = (fcptSceneUnchanged());
    bool _S953 = !_S952;
    bool _S954;
    if(_S953)
    {
        uint2  _S955 = (fcptRenderSize());
        int2  _S956 = make_int2 ((int)_S955.x, (int)_S955.y);
        _S954 = all_0(_S951 < _S956);
    }
    else
    {
        _S954 = false;
    }
    if(_S954)
    {
        Reservoir _S957 = (fcptLoadReservoirInitial((_S951)));
        int2  _S958 = sampleNeighbor_0(_S951, _S957.seed);
        fcptStoreTemporalNeighbor((_S951), (_S958));
    }
    FixedArray<uint, 3>  _S959;
    temporalBins_0(_S951, &_S959);
    FixedArray<uint, 3>  _S960 = _S959;
    countShifts_0(&_S960, local_invocation_index_9);
    return;
}

static __device__ float interpolate_0(float a_9, float b_3, float t_22)
{
    return a_9 + (b_3 - a_9) * t_22;
}

static __device__ void restir_temporal_0(uint3  global_invocation_id_7)
{
    uint2  _S961 = uint2 {global_invocation_id_7.x, global_invocation_id_7.y};
    int2  _S962 = make_int2 ((int)_S961.x, (int)_S961.y);
    float3  _S963 = make_float3 (0.0f);
    FKHit _S964 = Hit_x24init_0(make_float2 (0.0f), 0U, 0U, 0U, 0.0f);
    Domain _S965 = Domain_x24init_0(_S963, _S963, &_S964, 0.0f, 0.0f);
    Domain dom_5 = _S965;
    bool _S966 = (fcptCurrentDomain((_S962), (&dom_5)));
    bool _S967 = !_S966;
    if(_S967)
    {
        Reservoir _S968 = (Reservoir{});
        fcptStoreReservoirTemporal((_S962), (_S968), ((&dom_5)->hit));
        return;
    }
    Reservoir _S969 = (fcptLoadReservoirInitial((_S962)));
    bool _S970 = (fcptTemporalQueued());
    bool _S971 = (fcptSceneUnchanged());
    bool _S972;
    if(_S971)
    {
        _S972 = true;
    }
    else
    {
        _S972 = !_S970;
    }
    int2  _S973;
    if(_S972)
    {
        int2  _S974 = sampleNeighbor_0(_S962, _S969.seed);
        _S973 = _S974;
    }
    else
    {
        int2  _S975 = storedNeighbor_0(_S962);
        _S973 = _S975;
    }
    bool _S976 = (_S973.x) >= int(0);
    Reservoir r_5;
    if(_S976)
    {
        Reservoir _S977 = (fcptLoadReservoirPrevious((_S973)));
        uint4  _S978 = (fcptDuplication((_S973)));
        float _S979 = (U32_asfloat((_S978.x)));
        uint _S980 = (fcptRestirDecorrelation());
        bool _S981 = _S980 == 1U;
        float _S982 = _slang_select(_S981, _S979,0.0f);
        float _S983 = interpolate_0(20.0f, 1.0f, (F32_pow((_S982), (0.10000000149011612f))));
        float _S984 = (F32_min((_S977.c), (_S983)));
        bool _S985 = (fcptSceneUnchanged());
        float4  _S986 = make_float4 (_S977.f.x, _S977.f.y, _S977.f.z, 1.0f);
        bool _S987 = !_S985;
        if(_S987)
        {
            _S972 = _S970;
        }
        else
        {
            _S972 = false;
        }
        float4  to_current_0;
        if(_S972)
        {
            uint4  _S988 = (fcptTemporalShift((_S962), (0U)));
            float4  _S989 = asfloat_0(_S988);
            to_current_0 = _S989;
        }
        else
        {
            if(_S987)
            {
                Shift _S990 = temporalShiftAt_0(_S962, _S973, 0U);
                float4  _S991 = make_float4 (_S990.f.x, _S990.f.y, _S990.f.z, _S990.jac);
                to_current_0 = _S991;
            }
            else
            {
                to_current_0 = _S986;
            }
        }
        Domain own_1 = _S965;
        if(_S985)
        {
            _S972 = true;
        }
        else
        {
            bool _S992 = (fcptPreviousScenes());
            bool _S993 = !_S992;
            if(_S993)
            {
                _S972 = (_S969.w) > 0.0f;
            }
            else
            {
                _S972 = false;
            }
            if(_S972)
            {
                bool _S994 = (fcptStoredDomainInitial((_S962), (_S969.seed), (&own_1)));
                _S972 = _S994;
            }
            else
            {
                _S972 = false;
            }
            if(_S972)
            {
                Domain _S995 = (fcptPreviousDomain((_S973), (_S969.seed)));
                Domain _S996 = _S995;
                Domain _S997 = own_1;
                bool _S998 = sameDomain_0(&_S996, &_S997);
                _S972 = _S998;
            }
            else
            {
                _S972 = false;
            }
        }
        float4  _S999 = make_float4 (_S969.f.x, _S969.f.y, _S969.f.z, 1.0f);
        bool _S1000 = !_S972;
        if(_S1000)
        {
            _S972 = _S970;
        }
        else
        {
            _S972 = false;
        }
        float4  to_previous_0;
        if(_S972)
        {
            uint4  _S1001 = (fcptTemporalShift((_S962), (1U)));
            float4  _S1002 = asfloat_0(_S1001);
            to_previous_0 = _S1002;
        }
        else
        {
            if(_S1000)
            {
                Shift _S1003 = temporalShiftAt_0(_S962, _S973, 1U);
                float4  _S1004 = make_float4 (_S1003.f.x, _S1003.f.y, _S1003.f.z, _S1003.jac);
                to_previous_0 = _S1004;
            }
            else
            {
                to_previous_0 = _S999;
            }
        }
        float _S1005 = resamplingTarget(_S969.f);
        float _S1006 = resamplingTarget(_S977.f);
        Selection _S1007 = (Selection{});
        Selection sel_6 = _S1007;
        uint _S1008 = (fcptFrame());
        uint _S1009 = hash(_S1008);
        uint _S1010 = global_invocation_id_7.x;
        uint2  _S1011 = (fcptRenderSize());
        uint _S1012 = stream(_S1009, _S1010 + _S1011.x * global_invocation_id_7.y);
        uint _S1013 = stream(_S1012, 194U);
        (&sel_6)->random_state = _S1013;
        float _S1014 = _S969.c * _S1005;
        float4  _S1015 = to_previous_0;
        float _S1016 = resamplingTarget(float3 {_S1015.x, _S1015.y, _S1015.z});
        float _S1017 = _S1014 / (_S1014 + _S984 * _S1016);
        float _S1018 = _S984 * _S1006;
        float4  _S1019 = to_current_0;
        float3  _S1020 = float3 {_S1019.x, _S1019.y, _S1019.z};
        float _S1021 = resamplingTarget(_S1020);
        float _S1022 = _S1018 / (_S1018 + _S969.c * _S1021);
        float2  _S1023 = make_float2 (_S1017, _S1022);
        offerShifted(&sel_6, _S969, Shift_x24init_0(_S969.f, 1.0f), _S1017);
        offerShifted(&sel_6, _S977, Shift_x24init_0(_S1020, to_current_0.w), _S1022);
        Reservoir _S1024 = finalize(sel_6, _S969.c + _S984);
        r_5 = _S1024;
    }
    else
    {
        r_5 = _S969;
    }
    fcptStoreReservoirTemporal((_S962), (r_5), ((&dom_5)->hit));
    return;
}

static __device__ void restir_initial_0(uint3  global_invocation_id_8)
{
    uint2  _S1025 = uint2 {global_invocation_id_8.x, global_invocation_id_8.y};
    int2  _S1026 = make_int2 ((int)_S1025.x, (int)_S1025.y);
    float3  _S1027 = make_float3 (0.0f);
    float2  _S1028 = make_float2 (0.0f);
    FKHit _S1029 = Hit_x24init_0(_S1028, 0U, 0U, 0U, 0.0f);
    Domain _S1030 = Domain_x24init_0(_S1027, _S1027, &_S1029, 0.0f, 0.0f);
    Domain dom_6 = _S1030;
    bool _S1031 = (fcptCurrentDomain((_S1026), (&dom_6)));
    bool _S1032 = !_S1031;
    if(_S1032)
    {
        Reservoir _S1033 = (Reservoir{});
        fcptStoreReservoirInitial((_S1026), (_S1033), ((&dom_6)->hit));
        return;
    }
    uint _S1034 = (fcptFrame());
    uint _S1035 = hash(_S1034);
    uint _S1036 = global_invocation_id_8.x;
    uint2  _S1037 = (fcptRenderSize());
    uint _S1038 = stream(_S1035, _S1036 + _S1037.x * global_invocation_id_8.y);
    Selection _S1039 = (Selection{});
    Selection initial_0 = _S1039;
    uint _S1040 = stream(_S1038, 193U);
    (&initial_0)->random_state = _S1040;
    bool _S1041 = (fcptRestirUsed());
    bool _S1042 = !_S1041;
    (&initial_0)->sums = _S1042;
    uint _S1043 = stream(_S1038, 0U);
    (&(&initial_0)->r)->seed = _S1043;
    FKHit _S1044 = Hit_x24init_0(_S1028, 4294967295U, 0U, 0U, 0.0f);
    uint _S1045 = (fcptSamples());
    float _S1046 = 1.0f / float(_S1045);
    FKHit hit_2 = _S1044;
    uint i_22 = 0U;
    float3  seen_1 = _S1027;
    for(;;)
    {
        uint _S1047 = (fcptSamples());
        if(i_22 < _S1047)
        {
        }
        else
        {
            break;
        }
        Reservoir _S1048 = (Reservoir{});
        Reservoir r_6 = _S1048;
        uint _S1049 = stream(_S1038, i_22);
        (&r_6)->seed = _S1049;
        Domain path_0 = _S1030;
        bool _S1050 = (fcptStoredDomainInitial((_S1026), ((&r_6)->seed), (&path_0)));
        bool _S1051 = !_S1050;
        if(_S1051)
        {
            float3  _S1052 = (fcptMissed((_S1026), (path_0), (_S1046)));
            float3  seen_2 = seen_1 + _S1052;
            seen_1 = seen_2;
            uint i_23 = i_22 + 1U;
            i_22 = i_23;
            continue;
        }
        Domain _S1053 = path_0;
        Reservoir _S1054 = r_6;
        Shift _S1055 = passWalk_0(&_S1053, &_S1054, false, _S1046, &initial_0);
        bool _S1056 = ((&(&initial_0)->r)->seed) == ((&r_6)->seed);
        FKHit hit_3;
        if(_S1056)
        {
            FKHit _S1057 = (&path_0)->hit;
            hit_3 = _S1057;
        }
        else
        {
            hit_3 = hit_2;
        }
        hit_2 = hit_3;
        uint i_23 = i_22 + 1U;
        i_22 = i_23;
    }
    uint _S1058 = (fcptSamples());
    float3  seen_3 = seen_1 + (&initial_0)->glow / make_float3 (float(_S1058));
    float3  _S1059 = seen_3 + (&initial_0)->color;
    bool _S1060 = (&initial_0)->sums;
    float3  _S1061 = _slang_select(_S1060, _S1059,seen_3);
    fcptAddColor((_S1026), (make_float4 (_S1061.x, _S1061.y, _S1061.z, 1.0f)));
    Reservoir _S1062 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S1026), (_S1062), (hit_2));
    return;
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_4, float3  origin_5, float3  smooth_n_3, float3  start_6)
{
    NEEVertex _S1063;
    (&_S1063)->none = none_0;
    (&_S1063)->pdf = pdf_4;
    (&_S1063)->origin = origin_5;
    (&_S1063)->smooth_n = smooth_n_3;
    (&_S1063)->start = start_6;
    return _S1063;
}

struct Vertex
{
    bool rough;
    uint lobe;
    float pdf;
    float cos;
    bool inside;
};

static __device__ Vertex Vertex_x24init_0(bool rough_0, uint lobe_1, float pdf_5, float cos_0, bool inside_0)
{
    Vertex _S1064;
    (&_S1064)->rough = rough_0;
    (&_S1064)->lobe = lobe_1;
    (&_S1064)->pdf = pdf_5;
    (&_S1064)->cos = cos_0;
    (&_S1064)->inside = inside_0;
    return _S1064;
}

static __device__ float3  exp_0(float3  x_23)
{
    float3  result_12;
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
        *_slang_vector_get_element_ptr(&result_12, i_24) = (F32_exp((_slang_vector_get_element(x_23, i_24))));
        i_24 = i_24 + int(1);
    }
    return result_12;
}

static __device__ float3  flightWeight_0(float3  scatter_0, float3  extinction_0, float sigma_0, float distance_2, bool scatters_0)
{
    float3  _S1065 = exp_0((make_float3 (sigma_0) - extinction_0) * make_float3 (distance_2));
    float3  _S1066 = scatter_0 * _S1065 / make_float3 (sigma_0);
    float3  _S1067 = _slang_select(scatters_0, _S1066,_S1065);
    return _S1067;
}

static __device__ uint arrivalLobe_0(uint b_4, uint prev_lobe_0)
{
    bool _S1068 = b_4 > 0U;
    uint _S1069 = _slang_select(_S1068, prev_lobe_0,3U);
    return _S1069;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_0, uint depth_2, uint lobe_2, bool surface_6, float length_2, float width_1, FKHit * own_2, bool fiber_0)
{
    ShadowContext _S1070;
    (&_S1070)->extinction_behind = extinction_behind_0;
    (&_S1070)->extinction_front = extinction_front_0;
    (&_S1070)->fillings = fillings_0;
    (&_S1070)->side = side_0;
    (&_S1070)->depth = depth_2;
    (&_S1070)->lobe = lobe_2;
    (&_S1070)->surface = surface_6;
    (&_S1070)->length = length_2;
    (&_S1070)->width = width_1;
    (&_S1070)->own = *own_2;
    (&_S1070)->fiber = fiber_0;
    return _S1070;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1071 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1071)
    {
        return 0.07957746833562851f;
    }
    float _S1072 = g_0 * g_0;
    return (1.0f - _S1072) * 0.25f * 0.31830987334251404f / (F32_pow((1.0f + _S1072 - 2.0f * g_0 * mu_0), (1.5f)));
}

__device__ float3  safeDivide(float3  a_10, float3  b_5)
{
    float3  _S1073 = a_10 / b_5;
    float3  _S1074 = make_float3 (0.0f);
    bool3  _S1075 = b_5 == _S1074;
    float3  _S1076 = _slang_select(_S1075, _S1074,_S1073);
    return _S1076;
}

static __device__ uint insertBits_0(uint e_2, uint newbits_0, uint offset_1, uint count_6)
{
    uint _S1077 = (1U << count_6) - 1U;
    return (e_2 & (~(_S1077 << offset_1))) | ((newbits_0 & _S1077) << offset_1);
}

__device__ Reservoir withEnd(Reservoir r_7, uint end_type_0, uint end_0, float3  f_6)
{
    Reservoir candidate_2 = r_7;
    uint _S1078 = insertBits_0(r_7.path, end_0, 0U, 5U);
    uint _S1079 = insertBits_0(_S1078, end_type_0, 12U, 3U);
    (&candidate_2)->path = _S1079;
    (&candidate_2)->f = f_6;
    return candidate_2;
}

__device__ float survivalProbability(float3  throughput_0, float density_1)
{
    return (F32_min(((F32_max(((F32_max((throughput_0.x), ((F32_max((throughput_0.y), (throughput_0.z)))))) / density_1), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_10)
{
    Random _S1080 = pcg(random_state_10);
    Random _S1081 = pcg(_S1080.state);
    float _S1082 = 1.0f - 2.0f * _S1080.value;
    float _S1083 = (F32_sqrt(((F32_max((1.0f - _S1082 * _S1082), (0.0f))))));
    float _S1084 = 6.28318548202514648f * _S1081.value;
    return make_float3 (_S1083 * (F32_cos((_S1084))), _S1083 * (F32_sin((_S1084))), _S1082);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_12, uint random_state_11, float * pdf_6)
{
    bool _S1085 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1085)
    {
        *pdf_6 = 0.07957746833562851f;
        float3  _S1086 = isotropic_0(random_state_11);
        return _S1086;
    }
    Random _S1087 = pcg(random_state_11);
    Random _S1088 = pcg(_S1087.state);
    float _S1089 = g_1 * g_1;
    float _S1090 = 2.0f * g_1;
    float _S1091 = (1.0f - _S1089) / (1.0f - g_1 + _S1090 * _S1087.value);
    float _S1092 = clamp_1((1.0f + _S1089 - _S1091 * _S1091) / _S1090, -1.0f, 1.0f);
    float _S1093 = (F32_sqrt(((F32_max((1.0f - _S1092 * _S1092), (0.0f))))));
    float _S1094 = 6.28318548202514648f * _S1088.value;
    float _S1095 = phaseHG_0(g_1, _S1092);
    *pdf_6 = _S1095;
    float3  _S1096 = tangentToWorld(make_float3 (_S1093 * (F32_cos((_S1094))), _S1092, _S1093 * (F32_sin((_S1094)))), dir_12);
    float3  _S1097 = ((((_S1096)) * make_float3(rnorm3df(((_S1096)).x, ((_S1096)).y, ((_S1096)).z))));
    return _S1097;
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_0, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_1, float velvet_0, float3  toon_2, float dispersion_0)
{
    BSDFMaterial _S1098;
    (&_S1098)->albedo = albedo_1;
    (&_S1098)->emissive = emissive_1;
    (&_S1098)->roughness = roughness_0;
    (&_S1098)->metallic = metallic_0;
    (&_S1098)->transmission = transmission_0;
    (&_S1098)->ior = ior_0;
    (&_S1098)->absorption = absorption_0;
    (&_S1098)->specular_tint = specular_tint_0;
    (&_S1098)->specular_level = specular_level_0;
    (&_S1098)->translucent = translucent_0;
    (&_S1098)->sheen = sheen_2;
    (&_S1098)->sheen_roughness = sheen_roughness_0;
    (&_S1098)->anisotropy = anisotropy_0;
    (&_S1098)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1098)->tangent = tangent_1;
    (&_S1098)->velvet = velvet_0;
    (&_S1098)->toon = toon_2;
    (&_S1098)->dispersion = dispersion_0;
    return _S1098;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1099;
    (&_S1099)->scatter = scatter_1;
    (&_S1099)->extinction = extinction_1;
    (&_S1099)->g = g_2;
    return _S1099;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_4, float3  geometry_n_2, float geometry_offset_2, BSDFMaterial * material_10, bool skip_0, uint random_state_12, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0)
{
    FKSurface _S1100;
    (&_S1100)->smooth_n = smooth_n_4;
    (&_S1100)->geometry_n = geometry_n_2;
    (&_S1100)->geometry_offset = geometry_offset_2;
    (&_S1100)->material = *material_10;
    (&_S1100)->skip = skip_0;
    (&_S1100)->random_state = random_state_12;
    (&_S1100)->coverage = coverage_0;
    (&_S1100)->encloses = encloses_0;
    (&_S1100)->volume = *volume_0;
    (&_S1100)->fills = fills_0;
    (&_S1100)->hair = hair_0;
    return _S1100;
}

static __device__ FKSurface emitting_0(FKSurface * surface_7, bool top_0)
{
    FKSurface lower_0 = *surface_7;
    float3  _S1101 = (&surface_7->material)->emissive;
    float3  _S1102 = make_float3 (0.0f);
    bool _S1103 = !top_0;
    float3  _S1104 = _slang_select(_S1103, _S1102,_S1101);
    (&(&lower_0)->material)->emissive = _S1104;
    return lower_0;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_8, float u_1)
{
    float _S1105 = surface_8->coverage;
    bool _S1106 = u_1 < _S1105;
    if(_S1106)
    {
        return *surface_8;
    }
    float3  _S1107 = make_float3 (0.0f);
    float3  _S1108 = make_float3 (1.0f);
    BSDFMaterial _S1109 = Material_x24init_0(_S1107, _S1107, 0.0f, 0.0f, 0.0f, 0.0f, _S1107, _S1108, 1.0f, _S1107, _S1107, 0.5f, 0.0f, 0.0f, _S1107, 0.0f, _S1107, 0.0f);
    BSDFMaterial material_11 = _S1109;
    (&material_11)->albedo = _S1108;
    (&material_11)->emissive = (&surface_8->material)->emissive;
    (&material_11)->transmission = 1.0f;
    (&material_11)->ior = 1.0f;
    (&material_11)->absorption = (&surface_8->material)->absorption;
    FKSurface through_0 = *surface_8;
    (&through_0)->material = material_11;
    return through_0;
}

__device__ float facingSign(float transmission_1, float3  face_0, float3  direction_0)
{
    bool _S1110 = transmission_1 > 0.0f;
    bool _S1111;
    if(_S1110)
    {
        _S1111 = true;
    }
    else
    {
        _S1111 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1112 = _slang_select(_S1111, 1.0f,-1.0f);
    return _S1112;
}

static __device__ bool arrivesBehind_0(float3  dir_13, float3  n_10)
{
    return (dot_0(dir_13, n_10)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_9, float3  dir_14)
{
    float3  _S1113 = surface_9->geometry_n;
    float _S1114 = facingSign((&surface_9->material)->transmission, surface_9->geometry_n, dir_14);
    FKSurface faced_0 = *surface_9;
    float3  _S1115 = surface_9->smooth_n * make_float3 (_S1114);
    (&faced_0)->smooth_n = _S1115;
    float3  _S1116 = _S1113 * make_float3 (_S1114);
    (&faced_0)->geometry_n = _S1116;
    return faced_0;
}

static __device__ float3  max_0(float3  x_24, float3  y_7)
{
    float3  result_13;
    int i_25 = int(0);
    for(;;)
    {
        if(i_25 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_13, i_25) = (F32_max((_slang_vector_get_element(x_24, i_25)), (_slang_vector_get_element(y_7, i_25))));
        i_25 = i_25 + int(1);
    }
    return result_13;
}

static __device__ float3  log_0(float3  x_25)
{
    float3  result_14;
    int i_26 = int(0);
    for(;;)
    {
        if(i_26 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_14, i_26) = (F32_log((_slang_vector_get_element(x_25, i_26))));
        i_26 = i_26 + int(1);
    }
    return result_14;
}

__device__ float3  beerLambert(float distance_3, float3  absorption_1)
{
    float3  _S1117 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_3) * log_0(_S1117));
}

__device__ bool dispersive(BSDFMaterial material_12)
{
    bool _S1118 = (material_12.dispersion) > 0.0f;
    bool _S1119;
    if(_S1118)
    {
        _S1119 = (material_12.ior) != 1.0f;
    }
    else
    {
        _S1119 = false;
    }
    return _S1119;
}

__device__ static const FixedArray<float, 81>  WAVELENGTH_CDF_0 = { {
    0.0f, 0.00006510900129797f, 0.00018772999465f, 0.00045414001215249f, 0.00105610000900924f, 0.00218509999103844f, 0.00430169980973005f, 0.00824129953980446f, 0.01521500013768673f, 0.02649199962615967f, 0.04202799871563911f, 0.06183499842882156f, 0.08581099659204483f, 0.11225000023841858f, 0.1395999938249588f, 0.16642999649047852f, 0.19130000472068787f, 0.21376000344753265f, 0.23378999531269073f, 0.25200000405311584f, 0.26912999153137207f, 0.28512999415397644f, 0.3002299964427948f, 0.31536000967025757f, 0.33153998851776123f, 0.34944000840187073f, 0.36937999725341797f, 0.39127999544143677f, 0.41528999805450439f, 0.4412899911403656f, 0.46840000152587891f, 0.49524000287055969f, 0.52063000202178955f, 0.54398000240325928f, 0.56476002931594849f, 0.58348000049591064f, 0.60238999128341675f, 0.62285000085830688f, 0.64474999904632568f, 0.66809999942779541f, 0.69291001558303833f, 0.71846002340316772f, 0.74393999576568604f, 0.76951998472213745f, 0.79534000158309937f, 0.82078999280929565f, 0.8454899787902832f, 0.86935001611709595f, 0.89191997051239014f, 0.91228997707366943f, 0.92987000942230225f, 0.94483000040054321f, 0.95753002166748047f, 0.96790999174118042f, 0.97605997323989868f, 0.98237001895904541f, 0.98721998929977417f, 0.9908599853515625f, 0.99356001615524292f, 0.99550998210906982f, 0.9969099760055542f, 0.99787998199462891f, 0.99852001667022705f, 0.99895000457763672f, 0.99924999475479126f, 0.99948000907897949f, 0.99963998794555664f, 0.99975001811981201f, 0.99983000755310059f, 0.99988001585006714f, 0.99990999698638916f, 0.99993997812271118f, 0.99996000528335571f, 0.99997997283935547f, 0.99998998641967773f, 0.99998998641967773f, 0.99998998641967773f, 1.0f, 1.0f, 1.0f, 1.0f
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
        uint _S1120 = (low_1 + high_1 + 1U) / 2U;
        bool _S1121 = (WAVELENGTH_CDF_0[_S1120]) <= u_2;
        if(_S1121)
        {
            low_1 = _S1120;
        }
        else
        {
            uint _S1122 = _S1120 - 1U;
            high_1 = _S1122;
        }
    }
    uint _S1123 = low_1;
    float _S1124 = WAVELENGTH_CDF_0[low_1 + 1U] - WAVELENGTH_CDF_0[low_1];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_1) + (u_2 - WAVELENGTH_CDF_0[_S1123]) / _S1124), _S1124 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_0)
{
    float _S1125 = clamp_1((wavelength_0 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1126 = (U32_min((uint(_S1125)), (79U)));
    uint _S1127 = 3U * _S1126;
    float3  _S1128 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1127], WAVELENGTH_WEIGHTS_0[_S1127 + 1U], WAVELENGTH_WEIGHTS_0[_S1127 + 2U]);
    float3  _S1129 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1127 + 3U], WAVELENGTH_WEIGHTS_0[_S1127 + 4U], WAVELENGTH_WEIGHTS_0[_S1127 + 5U]);
    return _S1128 + (_S1129 - _S1128) * make_float3 (_S1125 - float(_S1126));
}

__device__ float dispersedIor(float ior_1, float dispersion_1, float wavelength_1)
{
    float _S1130 = (ior_1 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    float _S1131 = _S1130 * (1.0f / (wavelength_1 * wavelength_1) - 2.89662933349609375f);
    bool _S1132 = dispersion_1 > 0.0f;
    float _S1133 = _slang_select(_S1132, _S1131,0.0f);
    return ior_1 + _S1133;
}

__device__ float2  vertexEta(BSDFMaterial material_13, float n_dot_v_0)
{
    bool _S1134 = n_dot_v_0 < 0.0f;
    float _S1135 = _slang_select(_S1134, material_13.ior,1.0f);
    float _S1136 = _slang_select(_S1134, 1.0f,material_13.ior);
    return make_float2 (_S1135, _S1136);
}

__device__ bool neeDecision(BSDFMaterial material_14, float n_dot_v_1, float eta_i_5, float eta_o_5)
{
    float _S1137 = fresnel((F32_abs((n_dot_v_1))), eta_i_5, eta_o_5);
    float3  _S1138 = mix_0(make_float3 (_S1137), material_14.albedo, material_14.metallic);
    float _S1139 = rgb_to_greyscale(_S1138);
    float _S1140 = (F32_max(((1.0f - _S1139) * (1.0f - material_14.metallic) * (1.0f - material_14.transmission)), (0.0f)));
    bool _S1141 = _S1140 > 0.03999999910593033f;
    bool _S1142;
    if(_S1141)
    {
        _S1142 = true;
    }
    else
    {
        _S1142 = (material_14.roughness) > 0.10000000149011612f;
    }
    return _S1142;
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_15)
{
    float _S1143 = rgb_to_greyscale(material_15->translucent);
    return _S1143 > 0.0f;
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
    MediumSides _S1144;
    (&_S1144)->behind = *behind_0;
    (&_S1144)->front = *front_0;
    (&_S1144)->fillings = fillings_1;
    (&_S1144)->face = face_1;
    return _S1144;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_10, FKMedium * medium_0, uint filling_0, float3  dir_15, FKMedium * outside_0)
{
    float3  _S1145 = surface_10->geometry_n;
    MediumSides _S1146 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_10->geometry_n);
    MediumSides sides_0 = _S1146;
    bool _S1147 = surface_10->encloses;
    if(_S1147)
    {
        (&sides_0)->behind = surface_10->volume;
        *&((&(&sides_0)->fillings)->x) = surface_10->fills;
        bool _S1148 = (dot_0(dir_15, _S1145)) > 0.0f;
        if(_S1148)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_11, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_16, uint depth_3, uint lobe_3, float length_3, float width_2, FKHit * own_3, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1149 = surface_11->geometry_n;
    ShadowContext _S1150 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_11->geometry_n, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
    bool _S1151 = surface_11->encloses;
    ShadowContext context_4;
    if(_S1151)
    {
        FKSurface faced_1 = *surface_11;
        float3  _S1152 = - _S1149;
        float3  _S1153 = _slang_select(turned_0, _S1152,_S1149);
        (&faced_1)->geometry_n = _S1153;
        FKMedium _S1154 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1155 = faced_1;
        FKMedium _S1156 = _S1154;
        MediumSides _S1157 = mediumSides_0(&_S1155, &_S1156, filling_1, dir_16, outside_1);
        ShadowContext _S1158 = ShadowContext_x24init_0(_S1157.behind.extinction, _S1157.front.extinction, _S1157.fillings, _S1149, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
        if(turned_0)
        {
            uint2  _S1159 = _S1157.fillings;
            ShadowContext _S1160 = ShadowContext_x24init_0(_S1157.front.extinction, _S1157.behind.extinction, uint2 {_S1159.y, _S1159.x}, _S1149, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
            context_4 = _S1160;
        }
        else
        {
            context_4 = _S1158;
        }
    }
    else
    {
        context_4 = _S1150;
    }
    return context_4;
}

static __device__ bool any_1(bool3  x_26)
{
    bool result_15 = false;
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
        if(result_15)
        {
            result_15 = true;
        }
        else
        {
            result_15 = (bool((_slang_vector_get_element(x_26, i_27))));
        }
        i_27 = i_27 + int(1);
    }
    return result_15;
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_8, TreeSample * light_2, float3  smooth_n_5, float3  geometry_n_3, BSDFMaterial * material_16, float eta_i_6, float eta_o_6, bool competing_1, uint random_state_13)
{
    float3  _S1161 = light_2->dir;
    bool _S1162 = (dot_0(geometry_n_3, - in_dir_8) * dot_0(geometry_n_3, light_2->dir)) <= 0.0f;
    FixedArray<float3 , 5>  throughputs_1;
    FixedArray<float, 5>  pdfs_4;
    float3  _S1163 = BSDF(in_dir_8, _S1161, smooth_n_5, *material_16, eta_i_6, eta_o_6, _S1162, random_state_13, &throughputs_1, &pdfs_4);
    bool _S1164 = !competing_1;
    bool _S1165;
    if(_S1164)
    {
        _S1165 = true;
    }
    else
    {
        _S1165 = (light_2->density) == 0.0f;
    }
    if(_S1165)
    {
        return _S1163 * light_2->radiance;
    }
    float3  _S1166 = make_float3 (0.0f);
    uint i_28 = 0U;
    float3  weighted_0 = _S1166;
    for(;;)
    {
        if(i_28 < 5U)
        {
        }
        else
        {
            break;
        }
        bool _S1167 = (pdfs_4[i_28]) > 0.0f;
        if(_S1167)
        {
            float _S1168 = light_2->density;
            float _S1169 = pdfs_4[i_28] / light_2->density;
            float3  weighted_1 = weighted_0 + throughputs_1[i_28] * make_float3 (pdfs_4[i_28]) / make_float3 (_S1168 * (1.0f + _S1169 * _S1169));
            weighted_0 = weighted_1;
        }
        uint i_29 = i_28 + 1U;
        i_28 = i_29;
    }
    return weighted_0 * light_2->radiance * make_float3 (light_2->density);
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_1, uint random_state_14, bool refracted_3, uint lobe_4, float pdf_7)
{
    SampleBSDF _S1170;
    (&_S1170)->unit_direction = unit_direction_1;
    (&_S1170)->throughput = throughput_1;
    (&_S1170)->random_state = random_state_14;
    (&_S1170)->refracted = refracted_3;
    (&_S1170)->lobe = lobe_4;
    (&_S1170)->pdf = pdf_7;
    return _S1170;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_9, float3  n_i_13, float n_i_dot_v_3, BSDFMaterial material_17, Weights w_14, uint random_state_15)
{
    float3  _S1171 = make_float3 (1.0f);
    SampleBSDF _S1172 = SampleBSDF_x24init_0(_S1171, _S1171, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S1172;
    Random _S1173 = pcg(random_state_15);
    Random _S1174 = pcg(_S1173.state);
    (&sample_1)->random_state = _S1174.state;
    float _S1175 = _S1173.value;
    float _S1176 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1175 * _S1175))))));
    float _S1177 = 6.28318548202514648f * _S1174.value;
    float3  _S1178 = tangentToWorld(make_float3 (_S1176 * (F32_cos((_S1177))), _S1173.value, _S1176 * (F32_sin((_S1177)))), n_i_13);
    (&sample_1)->unit_direction = _S1178;
    (&sample_1)->lobe = 4U;
    float3  _S1179 = sheenVelvetBSDF((&sample_1)->unit_direction, v_9, n_i_13, material_17, w_14);
    (&sample_1)->throughput = _S1179;
    float _S1180 = sheenVelvetPDF(_S1173.value, n_i_dot_v_3, w_14);
    (&sample_1)->pdf = _S1180;
    return sample_1;
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1181 = (F32_sqrt((random_1_0)));
    float _S1182 = 6.28318548202514648f * random_2_0;
    float _S1183 = _S1181 * (F32_cos((_S1182)));
    float _S1184 = _S1181 * (F32_sin((_S1182)));
    float _S1185 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1183 * _S1183 - _S1184 * _S1184))))));
    return make_float3 (_S1183, _S1185, _S1184);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_3, float3  n_i_14, float n_i_dot_v_4, BSDFMaterial material_18, Weights w_15, uint random_state_16)
{
    float3  _S1186 = make_float3 (1.0f);
    SampleBSDF _S1187 = SampleBSDF_x24init_0(_S1186, _S1186, 0U, false, 0U, 0.0f);
    SampleBSDF sample_2 = _S1187;
    Random _S1188 = pcg(random_state_16);
    Random _S1189 = pcg(_S1188.state);
    (&sample_2)->random_state = _S1189.state;
    float3  _S1190 = sampleCosWeightedHemisphere(_S1188.value, _S1189.value);
    float _S1191 = translucentShare(material_18);
    bool _S1192 = u_3 < (w_15.p_diffuse * _S1191);
    float _S1193 = _S1190.y;
    float _S1194 = - _S1193;
    float _S1195 = _slang_select(_S1192, _S1194,_S1193);
    float3  _S1196 = tangentToWorld(make_float3 (_S1190.x, _S1195, _S1190.z), n_i_14);
    (&sample_2)->unit_direction = _S1196;
    (&sample_2)->refracted = _S1192;
    (&sample_2)->lobe = 0U;
    float3  _S1197 = diffuseBSDF((&sample_2)->unit_direction, n_i_14, material_18, w_15);
    (&sample_2)->throughput = _S1197;
    float _S1198 = diffusePDF(_S1195, n_i_dot_v_4, material_18, w_15);
    (&sample_2)->pdf = _S1198;
    return sample_2;
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_15, ToonProfile profile_3, Weights w_16, uint random_state_17)
{
    float3  _S1199 = make_float3 (1.0f);
    Random _S1200 = pcg(random_state_17);
    Random _S1201 = pcg(_S1200.state);
    float _S1202 = _S1200.value * profile_3.norm / 6.28318548202514648f;
    float _S1203 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1202)))), (1.0f))))));
    float _S1204 = (F32_acos((clamp_1(1.0f - _S1202, -1.0f, 1.0f))));
    float _S1205 = _slang_select(profile_3.glossy, _S1204,_S1203);
    float _S1206 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1207 = _S1205 < (profile_3.a);
    float _S1208 = _slang_select(_S1207, _S1205,_S1206);
    float t_23 = _S1208;
    int k_0 = int(0);
    for(;;)
    {
        if(k_0 < int(8))
        {
        }
        else
        {
            break;
        }
        float _S1209 = toonP(t_23, profile_3.a, profile_3.s);
        float _S1210 = _S1209 * (F32_sin((t_23)));
        float _S1211 = (F32_cos((t_23)));
        float _S1212 = _slang_select(profile_3.glossy, 1.0f,_S1211);
        float _S1213 = _S1210 * _S1212;
        float _S1214 = toonIntegral(t_23, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1215 = (_S1214 - _S1202) / _S1213;
        bool _S1216 = _S1213 > 0.0f;
        float _S1217 = _slang_select(_S1216, _S1215,0.0f);
        float _S1218 = clamp_1(t_23 - _S1217, 0.0f, profile_3.b);
        int k_1 = k_0 + int(1);
        t_23 = _S1218;
        k_0 = k_1;
    }
    float _S1219 = 6.28318548202514648f * _S1201.value;
    float _S1220 = (F32_sin((t_23)));
    float3  _S1221 = tangentToWorld(make_float3 (_S1220 * (F32_cos((_S1219))), (F32_cos((t_23))), _S1220 * (F32_sin((_S1219)))), profile_3.axis);
    float3  _S1222 = toonBSDF(_S1221, n_i_15, profile_3, w_16);
    bool _S1223 = (dot_0(n_i_15, _S1221)) < 0.0f;
    float _S1224 = toonPDF(_S1221, n_i_15, profile_3, w_16);
    return SampleBSDF_x24init_0(_S1221, _S1222, _S1201.state, _S1223, 6U, _S1224);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_3, float3  n_i_16, float alpha_8, AnisotropicFrame frame_6, BSDFMaterial material_19, Weights w_17, float pdf_h_3, float eta_i_7, float eta_o_7, uint random_state_18)
{
    float3  _S1225 = make_float3 (1.0f);
    SampleBSDF _S1226 = SampleBSDF_x24init_0(_S1225, _S1225, 0U, false, 0U, 0.0f);
    SampleBSDF sample_3 = _S1226;
    (&sample_3)->unit_direction = w_17.refracted;
    (&sample_3)->random_state = random_state_18;
    (&sample_3)->refracted = true;
    (&sample_3)->lobe = 1U;
    float3  _S1227 = refractBSDF((&sample_3)->unit_direction, n_i_16, alpha_8, frame_6, material_19, w_17);
    (&sample_3)->throughput = _S1227;
    float _S1228 = refractPDF(dot_0((&sample_3)->unit_direction, ggx_n_3), pdf_h_3, w_17, eta_i_7, eta_o_7);
    (&sample_3)->pdf = _S1228;
    return sample_3;
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_9, float3  ggx_n_4, float3  n_i_17, float alpha_9, AnisotropicFrame frame_7, Weights w_18, float pdf_h_4, uint random_state_19)
{
    float3  _S1229 = make_float3 (1.0f);
    SampleBSDF _S1230 = SampleBSDF_x24init_0(_S1229, _S1229, 0U, false, 0U, 0.0f);
    SampleBSDF sample_4 = _S1230;
    float3  _S1231 = reflect_0(in_dir_9, ggx_n_4);
    float3  _S1232 = ((((_S1231)) * make_float3(rnorm3df(((_S1231)).x, ((_S1231)).y, ((_S1231)).z))));
    (&sample_4)->unit_direction = _S1232;
    (&sample_4)->random_state = random_state_19;
    (&sample_4)->lobe = 2U;
    float3  _S1233 = reflectBSDF((&sample_4)->unit_direction, n_i_17, alpha_9, frame_7, w_18);
    (&sample_4)->throughput = _S1233;
    float _S1234 = reflectPDF(pdf_h_4, w_18);
    (&sample_4)->pdf = _S1234;
    return sample_4;
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_10, float3  n_11, BSDFMaterial material_20, float eta_i_8, float eta_o_8, uint random_init_0, float2  screen_space_0)
{
    uint random_state_20 = random_init_0;
    float3  _S1235 = negate_0(in_dir_10);
    float _S1236 = dot_0(n_11, _S1235);
    float _S1237 = sign_0(_S1236);
    float3  n_i_18 = n_11 * make_float3 (_S1237);
    float _S1238 = (F32_abs((_S1236)));
    float _S1239 = material_20.roughness;
    float _S1240 = _S1239 * _S1239;
    AnisotropicFrame _S1241 = anisotropicFrame(material_20, n_i_18);
    SheenProfile _S1242 = sheenProfile(_S1235, n_i_18, material_20);
    float3  _S1243 = sampleHalfVector(_S1235, n_i_18, _S1240, _S1241, &random_state_20);
    Weights _S1244 = lobeWeights(in_dir_10, _S1235, n_i_18, _S1243, _S1241, _S1242, material_20, eta_i_8, eta_o_8);
    Random _S1245 = pcg(random_state_20);
    random_state_20 = _S1245.state;
    bool _S1246 = (_S1245.value) < (_S1244.p_sheen_velvet);
    if(_S1246)
    {
        SampleBSDF _S1247 = sheenVelvetSample(_S1235, n_i_18, _S1238, material_20, _S1244, random_state_20);
        return _S1247;
    }
    float _S1248 = _S1245.value - _S1244.p_sheen_velvet;
    bool _S1249 = _S1248 < (_S1244.p_diffuse);
    if(_S1249)
    {
        SampleBSDF _S1250 = diffuseSample(_S1248, n_i_18, _S1238, material_20, _S1244, random_state_20);
        return _S1250;
    }
    bool _S1251 = _S1248 < (_S1244.p_diffuse + _S1244.p_toon);
    if(_S1251)
    {
        ToonProfile _S1252 = toonProfile(_S1235, n_i_18, material_20);
        SampleBSDF _S1253 = toonSample(n_i_18, _S1252, _S1244, random_state_20);
        return _S1253;
    }
    float _S1254 = vndfPDF(_S1235, _S1243, n_i_18, _S1238, _S1240, _S1241, _S1244.v_dot_h);
    bool _S1255 = (_S1248 - _S1244.p_toon) < (_S1244.p_diffuse + _S1244.p_refract);
    if(_S1255)
    {
        SampleBSDF _S1256 = refractSample(_S1243, n_i_18, _S1240, _S1241, material_20, _S1244, _S1254, eta_i_8, eta_o_8, random_state_20);
        return _S1256;
    }
    SampleBSDF _S1257 = reflectSample(in_dir_10, _S1243, n_i_18, _S1240, _S1241, _S1244, _S1254, random_state_20);
    return _S1257;
}

static __device__ bool boundsVolume_0(FKSurface * surface_12)
{
    return surface_12->encloses;
}

static __device__ Shift walk_0(Domain * dom_7, Reservoir * r_8, bool replay_1, float scale_3, Selection * sel_7)
{
    float spread_1;
    bool turned_1;
    bool is_inside_6;
    bool viewed_0;
    bool _S1258;
    bool _S1259;
    float density_2;
    float threshold_0;
    float width_3;
    float sky_pdf_0;
    float wavelength_2;
    uint b_6;
    uint layer_0;
    float3  throughput_2;
    float3  chain_throughput_0;
    TreeSample light_3;
    int _S1260;
    Shift ended_0;
    float density_3;
    float spread_2;
    float width_4;
    float sky_pdf_1;
    float spread_3;
    float width_5;
    uint b_7;
    float3  _S1261 = make_float3 (0.0f);
    Shift _S1262 = Shift_x24init_0(_S1261, 0.0f);
    uint _S1263 = r_8->path;
    uint _S1264 = extractBits_0(r_8->path, 0U, 5U);
    uint _S1265 = extractBits_0(_S1263, 5U, 5U);
    uint _S1266 = extractBits_0(_S1263, 10U, 2U);
    uint _S1267 = extractBits_0(_S1263, 12U, 3U);
    bool passes_0;
    if(replay_1)
    {
        bool _S1268 = _S1267 >= 3U;
        uint _S1269 = _slang_select(_S1268, 1U,0U);
        uint _S1270 = _S1264 + _S1269;
        uint _S1271 = (fcptMaxBounces());
        passes_0 = _S1270 > _S1271;
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        return _S1262;
    }
    uint _S1272 = _S1265 - 1U;
    bool _S1273 = _S1267 == 3U;
    uint _S1274 = _slang_select(_S1273, 1U,0U);
    uint _S1275 = _S1264 + _S1274;
    bool _S1276 = _S1266 == 0U;
    uint _S1277 = _slang_select(_S1276, _S1275,_S1272);
    FKHit _S1278 = (fcptReservoirHit((*r_8)));
    float3  _S1279 = dom_7->x0;
    float3  _S1280 = dom_7->x1 - dom_7->x0;
    float3  _S1281 = ((((_S1280)) * make_float3(rnorm3df(((_S1280)).x, ((_S1280)).y, ((_S1280)).z))));
    FKRay _S1282 = Ray_x24init_0(dom_7->x1, _S1281);
    FKRay ray_2 = _S1282;
    FKHit hit_4 = dom_7->hit;
    float3  scatter_in_0 = _S1261;
    float3  throughput_3 = make_float3 (1.0f);
    float3  weight_1 = throughput_3;
    float3  glowed_0 = _S1261;
    float3  extinction_in_0 = _S1261;
    float g_in_0 = 0.0f;
    uint filling_2 = 4294967295U;
    float _S1283 = dom_7->spread;
    float _S1284 = dom_7->width;
    float _S1285 = length_0(_S1280);
    NEEVertex _S1286 = NEEVertex_x24init_0(true, 0.0f, _S1261, _S1261, _S1261);
    NEEVertex nee_vertex_0 = _S1286;
    Vertex _S1287 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    Vertex prev_0 = _S1287;
    Reservoir _S1288 = (Reservoir{});
    Reservoir chain_0 = _S1288;
    uint _S1289 = r_8->seed;
    (&chain_0)->seed = r_8->seed;
    (&ray_2)->origin = _S1279;
    (&hit_4)->distance = _S1285;
    FKMedium _S1290 = (fcptCameraMedium(((&ray_2)->unit_direction), ((&hit_4)->distance), (&filling_2)));
    uint _S1291 = filling_2;
    bool _S1292 = (fcptVaryingUsed());
    uint _S1293 = _slang_select(_S1292, _S1291,4294967295U);
    filling_2 = _S1293;
    scatter_in_0 = _S1290.scatter;
    extinction_in_0 = _S1290.extinction;
    g_in_0 = _S1290.g;
    Reservoir _S1294 = chain_0;
    uint _S1295 = filling_2;
    for(;;)
    {
        bool _S1296 = (fcptVaryingUsed());
        if(_S1296)
        {
            passes_0 = _S1295 != 4294967295U;
        }
        else
        {
            passes_0 = false;
        }
        if(passes_0)
        {
            float _S1297 = (fcptMajorant((_S1295)));
            spread_1 = _S1297;
        }
        else
        {
            spread_1 = (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f;
        }
        if(replay_1)
        {
            turned_1 = 4294967295U == _S1277;
        }
        else
        {
            turned_1 = false;
        }
        if(turned_1)
        {
            turned_1 = _S1266 == 1U;
        }
        else
        {
            turned_1 = false;
        }
        if(turned_1)
        {
            turned_1 = spread_1 > 0.0f;
        }
        else
        {
            turned_1 = false;
        }
        if(turned_1)
        {
            ended_0 = _S1262;
            sky_pdf_0 = 0.0f;
            spread_1 = _S1283;
            width_3 = _S1284;
            density_2 = 1.0f;
            throughput_2 = throughput_3;
            b_6 = 4294967295U;
            passes_0 = true;
            break;
        }
        bool _S1298 = (&prev_0)->rough;
        if(_S1298)
        {
            turned_1 = !(spread_1 > 0.0f);
        }
        else
        {
            turned_1 = false;
        }
        (&prev_0)->rough = turned_1;
        uint _S1299 = stream(_S1289, 384U);
        uint tracking_0 = _S1299;
        weight_1 = throughput_3;
        glowed_0 = _S1261;
        b_6 = 4294967295U;
        throughput_2 = throughput_3;
        density_2 = 1.0f;
        threshold_0 = _S1283;
        width_3 = _S1284;
        sky_pdf_0 = 0.0f;
        for(;;)
        {
            if(((&hit_4)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S1260 = int(1);
                break;
            }
            uint _S1300 = b_6 + 320U;
            bool _S1301 = b_6 == 4294967295U;
            uint _S1302 = _slang_select(_S1301, 384U,_S1300);
            uint _S1303 = stream(_S1289, _S1302);
            Random _S1304 = pcg(_S1303);
            float _S1305 = - (F32_log((1.0f - _S1304.value))) / spread_1;
            if(passes_0)
            {
                float3  _S1306 = (&ray_2)->origin;
                float3  _S1307 = (&ray_2)->unit_direction;
                float _S1308 = (&hit_4)->distance;
                uint _S1309 = _slang_select(_S1301, 0U,b_6);
                uint _S1310 = (&prev_0)->lobe;
                uint _S1311 = _slang_select(_S1301, 3U,_S1310);
                float _S1312 = (fcptTrackMedium((_S1295), (_S1306), (_S1307), (_S1308), (&tracking_0), (&weight_1), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1309), (_S1311), (_S1301)));
                wavelength_2 = _S1312;
            }
            else
            {
                wavelength_2 = _S1305;
            }
            bool _S1313 = !(wavelength_2 < ((&hit_4)->distance));
            if(_S1313)
            {
                _S1260 = int(1);
                break;
            }
            if(passes_0)
            {
                turned_1 = !replay_1;
            }
            else
            {
                turned_1 = false;
            }
            if(turned_1)
            {
                float3  _S1314 = throughput_2 * glowed_0 / make_float3 (density_2);
                float3  _S1315 = sel_7->glow + _S1314;
                sel_7->glow = _S1315;
            }
            else
            {
            }
            glowed_0 = _S1261;
            uint b_8 = b_6 + 1U;
            float3  _S1316 = (&ray_2)->origin + make_float3 (wavelength_2) * (&ray_2)->unit_direction;
            (&ray_2)->origin = _S1316;
            float3  _S1317 = flightWeight_0(scatter_in_0, extinction_in_0, spread_1, wavelength_2, true);
            float3  _S1318 = weight_1;
            float3  _S1319 = _slang_select(passes_0, _S1318,_S1317);
            float3  throughput_4 = throughput_2 * _S1319;
            uint _S1320 = stream(_S1289, b_8 + 320U);
            tracking_0 = _S1320;
            weight_1 = throughput_3;
            float width_6 = width_3 + threshold_0 * wavelength_2;
            float _S1321 = threshold_0 + 3.14159274101257324f;
            bool _S1322 = !replay_1;
            if(_S1322)
            {
                is_inside_6 = true;
            }
            else
            {
                bool _S1323 = b_8 == _S1277;
                if(_S1323)
                {
                    is_inside_6 = !passes_0;
                }
                else
                {
                    is_inside_6 = false;
                }
            }
            TreeSample _S1324 = TreeSample_x24init_0(_S1261, _S1261, 0.0f, 0U);
            if(is_inside_6)
            {
                float3  _S1325 = (&ray_2)->origin;
                float3  _S1326 = (&ray_2)->unit_direction;
                float3  _S1327 = (&ray_2)->unit_direction;
                uint _S1328 = stream(_S1289, b_8 + 64U);
                float3  _S1329 = extinction_in_0;
                float3  _S1330 = extinction_in_0;
                uint2  _S1331 = make_uint2 (_S1295);
                float3  _S1332 = (&ray_2)->unit_direction;
                uint _S1333 = arrivalLobe_0(b_8, (&prev_0)->lobe);
                FKHit _S1334 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1335 = _S1334;
                ShadowContext _S1336 = ShadowContext_x24init_0(_S1329, _S1330, _S1331, _S1332, b_8, _S1333, false, wavelength_2, width_6, &_S1335, false);
                ShadowContext _S1337 = _S1336;
                TreeSample _S1338 = sampleLightTree_0(_S1325, _S1326, _S1327, 0.0f, true, _S1328, &_S1337);
                light_3 = _S1338;
            }
            else
            {
                light_3 = _S1324;
            }
            float _S1339 = phaseHG_0(g_in_0, dot_0((&ray_2)->unit_direction, light_3.dir));
            uint _S1340 = (fcptMaxBounces());
            bool _S1341 = b_8 < _S1340;
            if(_S1341)
            {
                viewed_0 = (light_3.density) > 0.0f;
            }
            else
            {
                viewed_0 = false;
            }
            float _S1342 = _slang_select(viewed_0, _S1339,0.0f);
            float3  _S1343 = throughput_4 * light_3.radiance;
            float _S1344 = powerHeuristic(light_3.density, _S1342);
            float3  _S1345 = _S1343 * make_float3 (_S1339 * _S1344);
            float3  _S1346 = _slang_select(is_inside_6, _S1345,_S1261);
            if(replay_1)
            {
                _S1258 = b_8 == _S1277;
            }
            else
            {
                _S1258 = false;
            }
            if(_S1258)
            {
                bool _S1347 = _S1266 == 2U;
                if(_S1347)
                {
                    float _S1348 = resamplingTarget(_S1346);
                    passes_0 = _S1348 > 0.0f;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    Shift _S1349 = Shift_x24init_0(_S1346, 1.0f);
                    _S1260 = int(0);
                    ended_0 = _S1349;
                    spread_1 = _S1321;
                    wavelength_2 = width_6;
                    chain_throughput_0 = throughput_4;
                    layer_0 = b_8;
                    break;
                }
                _S1260 = int(0);
                ended_0 = _S1262;
                spread_1 = _S1321;
                wavelength_2 = width_6;
                chain_throughput_0 = throughput_4;
                layer_0 = b_8;
                break;
            }
            if(_S1322)
            {
                Reservoir candidate_3 = _S1294;
                uint _S1350 = extractBits_0(_S1294.path, 10U, 2U);
                bool _S1351 = _S1350 == 1U;
                if(_S1351)
                {
                    float3  _S1352 = safeDivide(_S1346, _S1261);
                    (&candidate_3)->radiance = _S1352;
                }
                else
                {
                    uint _S1353 = insertBits_0(0U, b_8 + 1U, 5U, 5U);
                    uint _S1354 = insertBits_0(_S1353, 2U, 10U, 2U);
                    (&candidate_3)->path = _S1354;
                }
                Reservoir _S1355 = withEnd(candidate_3, 0U, b_8, _S1346);
                offer(sel_7, _S1355, _S1346 * make_float3 (scale_3) / make_float3 (density_2));
                float _S1356 = survivalProbability(abs_0(throughput_4), density_2);
                uint _S1357 = stream(_S1289, b_8 + 128U);
                Random _S1358 = pcg(_S1357);
                bool _S1359 = _S1356 < (_S1358.value);
                if(_S1359)
                {
                    _S1259 = true;
                }
                else
                {
                    uint _S1360 = (fcptMaxBounces());
                    _S1259 = b_8 >= _S1360;
                }
                if(_S1259)
                {
                    _S1260 = int(0);
                    ended_0 = _S1262;
                    spread_1 = _S1321;
                    wavelength_2 = width_6;
                    chain_throughput_0 = throughput_4;
                    layer_0 = b_8;
                    break;
                }
                float _S1361 = density_2 * _S1356;
                density_2 = _S1361;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S1362 = stream(_S1289, b_8);
            float3  _S1363 = samplePhase_0(g_in_0, (&ray_2)->unit_direction, _S1362, &phase_pdf_0);
            (&ray_2)->unit_direction = _S1363;
            NEEVertex _S1364 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_2)->origin, _S1261, (&ray_2)->origin);
            nee_vertex_0 = _S1364;
            Vertex _S1365 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_0 = _S1365;
            float _S1366 = (&prev_0)->pdf;
            FKRay _S1367 = ray_2;
            FKHit _S1368 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S1369 = (fcptTraverseInstanceBVH((_S1367), (true), (4.294967296e+09f), (false), (_S1368), (false)));
            hit_4 = _S1369;
            b_6 = b_8;
            throughput_2 = throughput_4;
            threshold_0 = _S1321;
            width_3 = width_6;
            sky_pdf_0 = _S1366;
        }
        if(_S1260 != int(1))
        {
            width_3 = wavelength_2;
            throughput_2 = chain_throughput_0;
            b_6 = layer_0;
            passes_0 = true;
            break;
        }
        ended_0 = _S1262;
        spread_1 = threshold_0;
        passes_0 = false;
        break;
    }
    if(passes_0)
    {
        return ended_0;
    }
    bool _S1370 = b_6 == 4294967295U;
    bool _S1371 = ((&hit_4)->instance_index) == 4294967295U;
    if(_S1371)
    {
        bool _S1372 = !(&nee_vertex_0)->none;
        float _S1373 = _slang_select(_S1372, sky_pdf_0,0.0f);
        float _S1374 = escapeWeight_0(_S1373, (&ray_2)->unit_direction);
        float3  _S1375 = environment_0((&ray_2)->unit_direction, b_6, (&prev_0)->lobe);
        float3  _S1376 = throughput_2 * _S1375;
        if(replay_1)
        {
            bool _S1377 = b_6 == _S1277;
            if(_S1377)
            {
                passes_0 = _S1266 == 3U;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                return Shift_x24init_0(_S1376 * make_float3 (_S1374) / make_float3 (r_8->jac), density_2 / r_8->jac);
            }
            if(_S1276)
            {
                passes_0 = _S1273;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                passes_0 = b_6 == _S1264;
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
                return Shift_x24init_0(_S1376 * make_float3 (_S1374), 1.0f);
            }
            return _S1262;
        }
        Reservoir candidate_4 = chain_0;
        uint _S1378 = extractBits_0((&chain_0)->path, 10U, 2U);
        bool _S1379 = _S1378 == 1U;
        if(_S1379)
        {
            uint _S1380 = extractBits_0((&chain_0)->path, 5U, 5U);
            bool _S1381 = _S1380 == b_6;
            float _S1382 = _slang_select(_S1381, 1.0f,_S1374);
            float3  _S1383 = safeDivide(_S1376 * make_float3 (_S1382), _S1261);
            (&candidate_4)->radiance = _S1383;
        }
        else
        {
            bool _S1384 = (&prev_0)->rough;
            if(_S1384)
            {
                uint _S1385 = insertBits_0(0U, b_6 + 1U, 5U, 5U);
                uint _S1386 = insertBits_0(_S1385, 3U, 10U, 2U);
                uint _S1387 = insertBits_0(_S1386, (&prev_0)->lobe, 15U, 3U);
                bool _S1388 = (&prev_0)->inside;
                uint _S1389 = _slang_select(_S1388, 1U,0U);
                uint _S1390 = insertBits_0(_S1387, _S1389, 22U, 1U);
                (&candidate_4)->path = _S1390;
                (&candidate_4)->jac = (&prev_0)->pdf;
                (&candidate_4)->dir = (&ray_2)->unit_direction;
            }
        }
        float3  _S1391 = _S1376 * make_float3 (_S1374);
        Reservoir _S1392 = withEnd(candidate_4, 3U, b_6, _S1391);
        offer(sel_7, _S1392, _S1391 * make_float3 (scale_3) / make_float3 (density_2));
        return _S1262;
    }
    float3  _S1393 = (&ray_2)->origin + make_float3 ((&hit_4)->distance) * (&ray_2)->unit_direction;
    (&ray_2)->origin = _S1393;
    bool _S1394 = (fcptVaryingUsed());
    if(_S1394)
    {
        passes_0 = filling_2 != 4294967295U;
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        bool _S1395 = !replay_1;
        if(_S1395)
        {
            float3  _S1396 = throughput_2 * glowed_0 / make_float3 (density_2);
            float3  _S1397 = sel_7->glow + _S1396;
            sel_7->glow = _S1397;
        }
        float3  _S1398 = throughput_2 * weight_1;
        throughput_2 = _S1398;
    }
    else
    {
        float3  _S1399 = flightWeight_0(scatter_in_0, extinction_in_0, (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f, (&hit_4)->distance, false);
        float3  _S1400 = throughput_2 * _S1399;
        throughput_2 = _S1400;
    }
    float _S1401 = width_3 + spread_1 * (&hit_4)->distance;
    uint _S1402 = b_6 + 1U;
    b_6 = _S1402;
    layer_0 = 0U;
    width_3 = _S1401;
    passes_0 = false;
    threshold_0 = 0.0f;
    turned_1 = false;
    is_inside_6 = false;
    wavelength_2 = 0.0f;
    chain_throughput_0 = _S1261;
    float3  reconnection_0 = _S1261;
    viewed_0 = _S1370;
    for(;;)
    {
        bool _S1403 = ((&hit_4)->is_point_light) == 1U;
        if(replay_1)
        {
            _S1258 = _S1266 == 1U;
        }
        else
        {
            _S1258 = false;
        }
        if(_S1258)
        {
            _S1259 = b_6 == _S1265;
        }
        else
        {
            _S1259 = false;
        }
        bool _S1404;
        if(_S1259)
        {
            bool _S1405 = ((&hit_4)->instance_index) != (_S1278.instance_index);
            if(_S1405)
            {
                _S1404 = true;
            }
            else
            {
                _S1404 = ((&hit_4)->triangle_index) != (_S1278.triangle_index);
            }
        }
        else
        {
            _S1404 = false;
        }
        if(_S1404)
        {
            return _S1262;
        }
        FKMedium _S1406 = Medium_x24init_0(_S1261, _S1261, 0.0f);
        BSDFMaterial _S1407 = Material_x24init_0(_S1261, _S1261, 0.0f, 0.0f, 0.0f, 0.0f, _S1261, throughput_3, 1.0f, _S1261, _S1261, 0.5f, 0.0f, 0.0f, _S1261, 0.0f, _S1261, 0.0f);
        FKMedium _S1408 = _S1406;
        FKSurface _S1409 = Surface_x24init_0(_S1261, _S1261, 0.0f, &_S1407, false, 0U, 1.0f, false, &_S1408, 4294967295U, _S1261);
        bool _S1410 = !_S1403;
        bool scatter_2;
        bool is_inside_7;
        float geometry_density_0;
        float3  throughput_5;
        float3  front_n_0;
        FKSurface surface_13;
        if(_S1410)
        {
            uint _S1411 = stream(_S1289, b_6);
            uint _S1412 = arrivalLobe_0(b_6, (&prev_0)->lobe);
            FKSurface _S1413 = (fcptSurfaceAtPath((hit_4), ((&ray_2)->origin), (_S1411), (width_3), (layer_0), (b_6), (_S1412), ((&ray_2)->unit_direction)));
            bool _S1414 = !passes_0;
            FKSurface _S1415 = _S1413;
            FKSurface _S1416 = emitting_0(&_S1415, _S1414);
            uint _S1417 = stream(_S1289, b_6 + 256U);
            Random _S1418 = pcg(_S1417);
            FKSurface _S1419 = _S1416;
            FKSurface _S1420 = uncovered_0(&_S1419, _S1418.value);
            float _S1421 = facingSign(_S1420.material.transmission, _S1420.geometry_n, (&ray_2)->unit_direction);
            bool _S1422 = _S1421 < 0.0f;
            bool _S1423 = (_S1420.material.transmission) > 0.0f;
            if(_S1423)
            {
                bool _S1424 = arrivesBehind_0((&ray_2)->unit_direction, _S1420.geometry_n);
                scatter_2 = _S1424;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1425 = _S1420;
            FKSurface _S1426 = facingRay_0(&_S1425, (&ray_2)->unit_direction);
            if(passes_0)
            {
                bool _S1427 = arrivesBehind_0((&ray_2)->unit_direction, _S1426.geometry_n);
                is_inside_7 = _S1427;
            }
            else
            {
                is_inside_7 = scatter_2;
            }
            if(is_inside_7)
            {
                float3  _S1428 = beerLambert((&hit_4)->distance, _S1426.material.absorption);
                float3  _S1429 = throughput_2 * _S1428;
                throughput_5 = _S1429;
            }
            else
            {
                throughput_5 = throughput_2;
            }
            bool _S1430 = !_S1426.skip;
            float geometry_density_1 = (F32_abs((dot_0(_S1426.geometry_n, (&ray_2)->unit_direction)))) / ((&hit_4)->distance * (&hit_4)->distance);
            bool _S1431 = b_6 == _S1402;
            if(_S1431)
            {
                float _S1432 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1432;
            }
            else
            {
                geometry_density_0 = threshold_0;
            }
            float _S1433 = geometry_density_0;
            scatter_2 = _S1430;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S1433;
            surface_13 = _S1426;
            front_n_0 = _S1420.smooth_n;
            turned_1 = _S1422;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            surface_13 = _S1409;
            throughput_5 = throughput_2;
            front_n_0 = _S1261;
            is_inside_7 = is_inside_6;
        }
        bool _S1434;
        if(scatter_2)
        {
            _S1434 = (&prev_0)->rough;
        }
        else
        {
            _S1434 = false;
        }
        bool _S1435;
        if(_S1434)
        {
            _S1435 = ((&prev_0)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S1435 = false;
        }
        FKSurface _S1436 = surface_13;
        FKSurface _S1437 = surface_13;
        float _S1438 = dot_0(surface_13.smooth_n, - (&ray_2)->unit_direction);
        bool _S1439 = (fcptDispersionUsed());
        bool _S1440;
        if(_S1439)
        {
            _S1440 = wavelength_2 == 0.0f;
        }
        else
        {
            _S1440 = false;
        }
        bool _S1441;
        if(_S1440)
        {
            _S1441 = scatter_2;
        }
        else
        {
            _S1441 = false;
        }
        bool _S1442;
        if(_S1441)
        {
            bool _S1443 = dispersive(_S1436.material);
            _S1442 = _S1443;
        }
        else
        {
            _S1442 = false;
        }
        float3  throughput_6;
        if(_S1442)
        {
            uint _S1444 = stream(_S1289, 512U);
            Random _S1445 = pcg(_S1444);
            float2  _S1446 = sampleWavelength(_S1445.value);
            float _S1447 = _S1446.x;
            float3  _S1448 = wavelengthWeights(_S1447);
            float3  _S1449 = throughput_5 * (_S1448 / make_float3 (_S1446.y));
            wavelength_2 = _S1447;
            throughput_6 = _S1449;
        }
        else
        {
            throughput_6 = throughput_5;
        }
        BSDFMaterial refractive_0 = _S1436.material;
        float _S1450 = dispersedIor(_S1436.material.ior, _S1436.material.dispersion, wavelength_2);
        bool _S1451 = wavelength_2 > 0.0f;
        float _S1452 = _slang_select(_S1451, _S1450,_S1436.material.ior);
        (&refractive_0)->ior = _S1452;
        float2  _S1453 = vertexEta(refractive_0, _S1438);
        bool _S1454;
        if(scatter_2)
        {
            uint _S1455 = (fcptMaxBounces());
            bool _S1456 = b_6 >= _S1455;
            if(_S1456)
            {
                _S1454 = true;
            }
            else
            {
                bool _S1457 = neeDecision(_S1436.material, _S1438, _S1453.x, _S1453.y);
                _S1454 = _S1457;
            }
        }
        else
        {
            _S1454 = false;
        }
        bool _S1458;
        if(passes_0)
        {
            _S1458 = true;
        }
        else
        {
            _S1458 = layer_0 != 0U;
        }
        bool nee_0;
        if(_S1458)
        {
            nee_0 = false;
        }
        else
        {
            nee_0 = _S1454;
        }
        bool _S1459 = (fcptHairUsed());
        bool _S1460;
        if(_S1459)
        {
            float3  _S1461 = surface_13.hair;
            _S1460 = (dot_0(_S1461, _S1461)) > 0.0f;
        }
        else
        {
            _S1460 = false;
        }
        bool _S1462;
        if(_S1460)
        {
            _S1462 = true;
        }
        else
        {
            BSDFMaterial _S1463 = _S1436.material;
            bool _S1464 = isTranslucent_0(&_S1463);
            _S1462 = _S1464;
        }
        bool _S1465;
        if(_S1462)
        {
            _S1465 = true;
        }
        else
        {
            bool _S1466 = (_S1436.material.transmission) > 0.0f;
            if(_S1466)
            {
                uint _S1467 = (fcptLayers((hit_4)));
                _S1465 = _S1467 == 1U;
            }
            else
            {
                _S1465 = false;
            }
        }
        float3  _S1468 = emitted_0(_S1436.material.emissive, (&ray_2)->unit_direction, front_n_0);
        float3  emission_0;
        if(_S1403)
        {
            float3  _S1469 = (fcptCalculatePointLightContrib(((&hit_4)->instance_index)));
            emission_0 = _S1469;
        }
        else
        {
            emission_0 = _S1468;
        }
        bool _S1470 = !replay_1;
        bool _S1471;
        if(_S1470)
        {
            _S1471 = true;
        }
        else
        {
            _S1471 = b_6 >= _S1277;
        }
        bool _S1472;
        if(_S1471)
        {
            float _S1473 = rgb_to_greyscale(emission_0);
            _S1472 = _S1473 > 0.0f;
        }
        else
        {
            _S1472 = false;
        }
        float3  emission_1;
        if(_S1472)
        {
            NEEVertex _S1474 = nee_vertex_0;
            FKHit _S1475 = hit_4;
            float _S1476 = emissionWeight_0(&_S1474, &_S1475, (&ray_2)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1476);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1477;
        if(replay_1)
        {
            _S1477 = _S1266 == 1U;
        }
        else
        {
            _S1477 = false;
        }
        bool _S1478;
        if(_S1477)
        {
            _S1478 = b_6 > _S1265;
        }
        else
        {
            _S1478 = false;
        }
        bool _S1479;
        if(_S1478)
        {
            _S1479 = b_6 == _S1264;
        }
        else
        {
            _S1479 = false;
        }
        bool _S1480;
        if(_S1479)
        {
            bool _S1481 = _S1267 == 1U;
            if(_S1481)
            {
                _S1480 = true;
            }
            else
            {
                _S1480 = _S1267 == 2U;
            }
        }
        else
        {
            _S1480 = false;
        }
        if(_S1480)
        {
            bool _S1482 = _S1403 != (_S1267 == 2U);
            if(_S1482)
            {
                return _S1262;
            }
            return Shift_x24init_0(throughput_6 * emission_1 / make_float3 (r_8->jac), density_2 / r_8->jac);
        }
        uint _S1483 = extractBits_0((&chain_0)->path, 10U, 2U);
        bool _S1484 = _S1483 == 1U;
        Reservoir here_0 = chain_0;
        uint _S1485 = insertBits_0(0U, b_6, 5U, 5U);
        uint _S1486 = insertBits_0(_S1485, 1U, 10U, 2U);
        uint _S1487 = insertBits_0(_S1486, (&prev_0)->lobe, 15U, 3U);
        bool _S1488 = (&prev_0)->inside;
        uint _S1489 = _slang_select(_S1488, 1U,0U);
        uint _S1490 = insertBits_0(_S1487, _S1489, 22U, 1U);
        (&here_0)->path = _S1490;
        uint _S1491 = (&here_0)->path;
        uint _S1492 = _slang_select(_S1451, 1U,0U);
        uint _S1493 = insertBits_0(_S1491, _S1492, 23U, 1U);
        (&here_0)->path = _S1493;
        float _S1494 = (&prev_0)->pdf * geometry_density_0;
        (&here_0)->jac = _S1494;
        fcptWithReservoirHit((&here_0), (&hit_4));
        bool _S1495;
        if(replay_1)
        {
            _S1495 = _S1266 == 1U;
        }
        else
        {
            _S1495 = false;
        }
        bool _S1496;
        if(_S1495)
        {
            _S1496 = b_6 == _S1265;
        }
        else
        {
            _S1496 = false;
        }
        bool _S1497 = b_6 == _S1277;
        bool _S1498;
        if(_S1497)
        {
            bool _S1499 = !scatter_2;
            if(_S1499)
            {
                _S1498 = true;
            }
            else
            {
                bool _S1500 = _S1266 != 1U;
                if(_S1500)
                {
                    _S1498 = _S1266 != 3U;
                }
                else
                {
                    _S1498 = false;
                }
            }
        }
        else
        {
            _S1498 = false;
        }
        bool _S1501;
        if(_S1498)
        {
            _S1501 = _S1266 == 2U;
        }
        else
        {
            _S1501 = false;
        }
        bool _S1502;
        if(_S1501)
        {
            _S1502 = !_S1435;
        }
        else
        {
            _S1502 = false;
        }
        bool _S1503;
        if(_S1502)
        {
            _S1503 = _S1267 != 4U;
        }
        else
        {
            _S1503 = false;
        }
        bool _S1504 = _S1265 == _S1264;
        bool _S1505;
        if(_S1504)
        {
            _S1505 = _S1267 == 0U;
        }
        else
        {
            _S1505 = false;
        }
        bool _S1506;
        if(_S1505)
        {
            _S1506 = ((&hit_4)->instance_index) == (_S1278.instance_index);
        }
        else
        {
            _S1506 = false;
        }
        bool _S1507;
        if(_S1506)
        {
            _S1507 = ((&hit_4)->triangle_index) == (_S1278.triangle_index);
        }
        else
        {
            _S1507 = false;
        }
        bool _S1508;
        if(_S1507)
        {
            _S1508 = _S1435;
        }
        else
        {
            _S1508 = false;
        }
        bool _S1509 = _slang_select(_S1496, _S1508,_S1503);
        bool _S1510;
        if(nee_0)
        {
            _S1510 = _slang_select(replay_1, _S1509,scatter_2);
        }
        else
        {
            _S1510 = false;
        }
        TreeSample _S1511 = TreeSample_x24init_0(_S1261, _S1261, 0.0f, 0U);
        uint2  _S1512 = make_uint2 (0U);
        float2  _S1513 = make_float2 (0.0f);
        FKHit _S1514 = Hit_x24init_0(_S1513, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1515 = _S1514;
        ShadowContext _S1516 = ShadowContext_x24init_0(_S1261, _S1261, _S1512, _S1261, 0U, 0U, false, 0.0f, 0.0f, &_S1515, false);
        bool _S1517;
        if(nee_0)
        {
            _S1517 = _S1471;
        }
        else
        {
            _S1517 = false;
        }
        ShadowContext context_5;
        if(_S1517)
        {
            uint _S1518 = arrivalLobe_0(b_6, (&prev_0)->lobe);
            FKMedium _S1519 = (fcptOutsideMedium((hit_4)));
            FKSurface _S1520 = surface_13;
            FKHit _S1521 = hit_4;
            FKMedium _S1522 = _S1519;
            ShadowContext _S1523 = shadowContext_0(&_S1520, turned_1, extinction_in_0, filling_2, (&ray_2)->unit_direction, b_6, _S1518, (&hit_4)->distance, width_3, &_S1521, _S1460, &_S1522);
            context_5 = _S1523;
        }
        else
        {
            context_5 = _S1516;
        }
        float3  throughput_7;
        float3  lit_0;
        if(_S1510)
        {
            float3  _S1524 = (&ray_2)->origin;
            if(_S1460)
            {
                throughput_7 = _S1261;
            }
            else
            {
                throughput_7 = _S1437.smooth_n;
            }
            FKSurface _S1525 = surface_13;
            uint _S1526 = stream(_S1289, b_6 + 64U);
            ShadowContext _S1527 = context_5;
            TreeSample _S1528 = sampleLightTree_0(_S1524, throughput_7, surface_13.geometry_n, surface_13.geometry_offset, _S1465, _S1526, &_S1527);
            bool _S1529 = any_1((_S1528.radiance) != _S1261);
            if(_S1529)
            {
                if(_S1460)
                {
                    uint _S1530 = (fcptMaxBounces());
                    bool _S1531 = b_6 < _S1530;
                    FKSurface _S1532 = surface_13;
                    TreeSample _S1533 = _S1528;
                    float3  _S1534 = hairLight_0(&_S1532, (&ray_2)->unit_direction, &_S1533, _S1531);
                    lit_0 = _S1534;
                }
                else
                {
                    float _S1535 = _S1453.x;
                    float _S1536 = _S1453.y;
                    uint _S1537 = (fcptMaxBounces());
                    bool _S1538 = b_6 < _S1537;
                    TreeSample _S1539 = _S1528;
                    BSDFMaterial _S1540 = _S1436.material;
                    float3  _S1541 = lightBSDF_0((&ray_2)->unit_direction, &_S1539, _S1437.smooth_n, _S1525.geometry_n, &_S1540, _S1535, _S1536, _S1538, surface_13.random_state);
                    lit_0 = _S1541;
                }
            }
            else
            {
                lit_0 = _S1261;
            }
            light_3 = _S1528;
        }
        else
        {
            light_3 = _S1511;
            lit_0 = _S1261;
        }
        bool viewed_1;
        bool refracted_4;
        bool wrong_side_0;
        bool _S1542;
        bool _S1543;
        float density_4;
        if(_S1496)
        {
            bool _S1544 = !_S1435;
            if(_S1544)
            {
                return _S1262;
            }
            uint _S1545 = extractBits_0(_S1263, 23U, 1U);
            bool _S1546 = _S1451 != (_S1545 == 1U);
            if(_S1546)
            {
                return _S1262;
            }
            float3  throughput_8 = throughput_6 * make_float3 (geometry_density_0);
            float density_5 = density_2 * geometry_density_0;
            if(_S1504)
            {
                viewed_1 = _S1267 == 1U;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                return Shift_x24init_0(throughput_8 * emission_1 / make_float3 (r_8->jac), density_5 / r_8->jac);
            }
            if(_S1504)
            {
                refracted_4 = _S1267 == 0U;
            }
            else
            {
                refracted_4 = false;
            }
            if(refracted_4)
            {
                bool _S1547 = !nee_0;
                if(_S1547)
                {
                    passes_0 = true;
                }
                else
                {
                    float _S1548 = rgb_to_greyscale(light_3.radiance);
                    passes_0 = !(_S1548 > 0.0f);
                }
                if(passes_0)
                {
                    return _S1262;
                }
                return Shift_x24init_0(throughput_8 * lit_0 / make_float3 (r_8->jac), density_5 / r_8->jac);
            }
            if(_S1504)
            {
                wrong_side_0 = _S1267 == 4U;
            }
            else
            {
                wrong_side_0 = false;
            }
            if(wrong_side_0)
            {
                bool _S1549 = !nee_0;
                if(_S1549)
                {
                    return _S1262;
                }
                bool _S1550 = (fcptWorldReadsPath());
                if(_S1550)
                {
                    float _S1551 = environmentPdf_0(r_8->dir);
                    uint _S1552 = b_6 + 1U;
                    FKSurface _S1553 = surface_13;
                    float3  _S1554 = skyColor_0((&ray_2)->unit_direction, r_8->dir, &_S1553, _S1453, is_inside_7, _S1551, surface_13.random_state, _S1552);
                    return Shift_x24init_0(throughput_8 * (_S1554 * r_8->radiance) / make_float3 (r_8->jac), density_5 / r_8->jac);
                }
                float _S1555 = environmentPdf_0(r_8->dir);
                float3  _S1556 = skyBSDF((&ray_2)->unit_direction, r_8->dir, surface_13, _S1453, is_inside_7, _S1555, surface_13.random_state);
                return Shift_x24init_0(throughput_8 * _S1556 * r_8->radiance / make_float3 (r_8->jac), density_5 / r_8->jac);
            }
            uint _S1557 = extractBits_0(_S1263, 21U, 1U);
            bool _S1558 = nee_0 != (_S1557 == 1U);
            if(_S1558)
            {
                return _S1262;
            }
            throughput_7 = throughput_8;
            density_4 = density_5;
        }
        else
        {
            if(replay_1)
            {
                viewed_1 = _S1497;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                bool _S1559 = !scatter_2;
                if(_S1559)
                {
                    refracted_4 = true;
                }
                else
                {
                    bool _S1560 = _S1266 != 1U;
                    if(_S1560)
                    {
                        refracted_4 = _S1266 != 3U;
                    }
                    else
                    {
                        refracted_4 = false;
                    }
                }
            }
            else
            {
                refracted_4 = false;
            }
            if(refracted_4)
            {
                bool _S1561 = _S1266 == 2U;
                if(_S1561)
                {
                    passes_0 = nee_0;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1435;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1267 == 4U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    if(_S1460)
                    {
                        return _S1262;
                    }
                    uint _S1562 = stream(_S1289, b_6 + 448U);
                    FKRay _S1563 = ray_2;
                    FKSurface _S1564 = surface_13;
                    ShadowContext _S1565 = context_5;
                    SkySample _S1566 = sampleSky_0(&_S1563, &_S1564, _S1453, is_inside_7, _S1562, surface_13.random_state, &_S1565);
                    return Shift_x24init_0(throughput_6 * _S1566.color, 1.0f);
                }
                if(_S1561)
                {
                    passes_0 = nee_0;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1435;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float _S1567 = rgb_to_greyscale(light_3.radiance);
                    bool _S1568 = !(_S1567 > 0.0f);
                    if(_S1568)
                    {
                        return _S1262;
                    }
                    return Shift_x24init_0(throughput_6 * lit_0, 1.0f);
                }
                if(_S1276)
                {
                    passes_0 = _S1267 == 2U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1403;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    return Shift_x24init_0(throughput_6 * emission_1, 1.0f);
                }
                if(_S1276)
                {
                    passes_0 = _S1267 == 1U;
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
                    passes_0 = !_S1435;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    return Shift_x24init_0(throughput_6 * emission_1, 1.0f);
                }
                return _S1262;
            }
            else
            {
                if(_S1470)
                {
                    wrong_side_0 = scatter_2;
                }
                else
                {
                    wrong_side_0 = false;
                }
                if(wrong_side_0)
                {
                    bool _S1569 = b_6 > 0U;
                    if(_S1569)
                    {
                        Reservoir candidate_5 = chain_0;
                        if(_S1484)
                        {
                            float3  _S1570 = safeDivide(throughput_6 * emission_1, chain_throughput_0);
                            (&candidate_5)->radiance = _S1570;
                        }
                        else
                        {
                            if(_S1435)
                            {
                                candidate_5 = here_0;
                            }
                        }
                        float3  _S1571 = throughput_6 * emission_1;
                        Reservoir _S1572 = withEnd(candidate_5, 1U, b_6, _S1571);
                        offer(sel_7, _S1572, _S1571 * make_float3 (scale_3) / make_float3 (density_2));
                    }
                    else
                    {
                        float3  _S1573 = throughput_6 * emission_1;
                        float3  _S1574 = sel_7->glow + _S1573;
                        sel_7->glow = _S1574;
                    }
                    if(nee_0)
                    {
                        float3  _S1575 = throughput_6 * lit_0;
                        Reservoir candidate_6 = chain_0;
                        if(_S1484)
                        {
                            float3  _S1576 = safeDivide(_S1575, chain_throughput_0);
                            (&candidate_6)->radiance = _S1576;
                        }
                        else
                        {
                            if(_S1435)
                            {
                                candidate_6 = here_0;
                                uint _S1577 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S1577;
                                (&candidate_6)->dir = light_3.dir;
                                (&candidate_6)->radiance = light_3.radiance;
                            }
                            else
                            {
                                uint _S1578 = insertBits_0(0U, b_6 + 1U, 5U, 5U);
                                uint _S1579 = insertBits_0(_S1578, 2U, 10U, 2U);
                                (&candidate_6)->path = _S1579;
                            }
                        }
                        Reservoir _S1580 = withEnd(candidate_6, 0U, b_6, _S1575);
                        offer(sel_7, _S1580, _S1575 * make_float3 (scale_3) / make_float3 (density_2));
                    }
                    if(nee_0)
                    {
                        if(_S1460)
                        {
                            _S1542 = false;
                        }
                        else
                        {
                            bool _S1581 = environmentMapped_0();
                            _S1542 = _S1581;
                        }
                    }
                    else
                    {
                        _S1542 = false;
                    }
                    if(_S1542)
                    {
                        uint _S1582 = (fcptMaxBounces());
                        _S1543 = b_6 < _S1582;
                    }
                    else
                    {
                        _S1543 = false;
                    }
                    if(_S1543)
                    {
                        uint _S1583 = stream(_S1289, b_6 + 448U);
                        FKRay _S1584 = ray_2;
                        FKSurface _S1585 = surface_13;
                        ShadowContext _S1586 = context_5;
                        SkySample _S1587 = sampleSky_0(&_S1584, &_S1585, _S1453, is_inside_7, _S1583, surface_13.random_state, &_S1586);
                        float3  _S1588 = throughput_6 * _S1587.color;
                        Reservoir candidate_7 = chain_0;
                        if(_S1484)
                        {
                            float3  _S1589 = safeDivide(_S1588, chain_throughput_0);
                            (&candidate_7)->radiance = _S1589;
                        }
                        else
                        {
                            if(_S1435)
                            {
                                candidate_7 = here_0;
                                uint _S1590 = insertBits_0((&candidate_7)->path, 1U, 21U, 1U);
                                (&candidate_7)->path = _S1590;
                                (&candidate_7)->dir = _S1587.dir;
                                (&candidate_7)->radiance = _S1587.radiance;
                            }
                            else
                            {
                                uint _S1591 = insertBits_0(0U, b_6 + 1U, 5U, 5U);
                                uint _S1592 = insertBits_0(_S1591, 2U, 10U, 2U);
                                (&candidate_7)->path = _S1592;
                            }
                        }
                        Reservoir _S1593 = withEnd(candidate_7, 4U, b_6, _S1588);
                        offer(sel_7, _S1593, _S1588 * make_float3 (scale_3) / make_float3 (density_2));
                    }
                }
            }
            throughput_7 = throughput_6;
            density_4 = density_2;
        }
        bool _S1594;
        bool _S1595;
        bool _S1596;
        bool straight_0;
        bool _S1597;
        bool _S1598;
        bool _S1599;
        bool _S1600;
        bool _S1601;
        bool _S1602;
        bool _S1603;
        bool _S1604;
        bool _S1605;
        bool _S1606;
        bool _S1607;
        bool _S1608;
        bool _S1609;
        float density_6;
        float sky_pdf_2;
        float spread_4;
        uint b_9;
        float3  throughput_9;
        float3  throughput_10;
        float3  throughput_11;
        if(scatter_2)
        {
            if(replay_1)
            {
                viewed_1 = _S1497;
            }
            else
            {
                viewed_1 = false;
            }
            uint _S1610 = extractBits_0(_S1263, 15U, 3U);
            uint _S1611 = extractBits_0(_S1263, 18U, 3U);
            uint _S1612 = _slang_select(_S1496, _S1611,_S1610);
            float3  _S1613 = r_8->dir;
            bool refracted_5 = _S1612 == 1U;
            SampleBSDF _S1614 = SampleBSDF_x24init_0(_S1261, _S1261, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_5 = _S1614;
            float3  reconnection_1;
            if(viewed_1)
            {
                uint _S1615 = extractBits_0(_S1263, 22U, 1U);
                bool _S1616 = is_inside_7 != (_S1615 == 1U);
                if(_S1616)
                {
                    return _S1262;
                }
                bool _S1617 = _S1266 == 1U;
                if(_S1617)
                {
                    float3  _S1618 = (fcptHitPosition((_S1278)));
                    throughput_9 = _S1618;
                }
                else
                {
                    throughput_9 = reconnection_0;
                }
                if(refracted_5)
                {
                    refracted_4 = true;
                }
                else
                {
                    BSDFMaterial _S1619 = _S1436.material;
                    bool _S1620 = isTranslucent_0(&_S1619);
                    if(_S1620)
                    {
                        refracted_4 = _S1612 == 0U;
                    }
                    else
                    {
                        refracted_4 = false;
                    }
                    if(refracted_4)
                    {
                        float3  _S1621 = throughput_9 - (&ray_2)->origin;
                        float3  _S1622 = _slang_select(_S1617, _S1621,_S1613);
                        wrong_side_0 = (dot_0(_S1437.smooth_n, _S1622) * _S1438) < 0.0f;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    refracted_4 = wrong_side_0;
                }
                if(_S1617)
                {
                    float3  _S1623 = (&ray_2)->origin;
                    FKSurface _S1624 = surface_13;
                    float3  _S1625 = - _S1437.smooth_n;
                    bool _S1626 = is_inside_7 != refracted_4;
                    float3  _S1627 = _slang_select(_S1626, _S1625,_S1437.smooth_n);
                    float3  _S1628 = throughput_9 - (_S1623 + make_float3 (_S1624.geometry_offset) * _S1627);
                    float3  _S1629 = ((((_S1628)) * make_float3(rnorm3df(((_S1628)).x, ((_S1628)).y, ((_S1628)).z))));
                    reconnection_1 = _S1629;
                }
                else
                {
                    reconnection_1 = _S1613;
                }
                if(_S1460)
                {
                    wrong_side_0 = false;
                }
                else
                {
                    bool _S1630 = wrongSide_0(is_inside_7, refracted_4, reconnection_1, surface_13.geometry_n);
                    wrong_side_0 = _S1630;
                }
                if(wrong_side_0)
                {
                    return _S1262;
                }
                float3  _S1631 = throughput_9;
                throughput_9 = reconnection_1;
                b_9 = _S1612;
                wrong_side_0 = false;
                reconnection_1 = _S1631;
            }
            else
            {
                bool _S1632 = !_S1496;
                if(_S1632)
                {
                    SampleBSDF bsdf_sampled_0;
                    SampleBSDF _S1633;
                    if(_S1460)
                    {
                        SampleBSDF _S1634 = (fcptSampleHair((surface_13.hair), (_S1436.material.albedo), (_S1436.material.specular_tint), ((&ray_2)->unit_direction), (surface_13.random_state)));
                        _S1633 = _S1634;
                    }
                    else
                    {
                        SampleBSDF _S1635 = sampleBSDF((&ray_2)->unit_direction, _S1437.smooth_n, _S1436.material, _S1453.x, _S1453.y, surface_13.random_state, _S1513);
                        _S1633 = _S1635;
                    }
                    bsdf_sampled_0 = _S1633;
                    if(_S1460)
                    {
                        refracted_4 = !(((&bsdf_sampled_0)->pdf) > 0.0f);
                    }
                    else
                    {
                        refracted_4 = false;
                    }
                    if(refracted_4)
                    {
                        if(replay_1)
                        {
                            return _S1262;
                        }
                        break;
                    }
                    if(_S1460)
                    {
                        wrong_side_0 = false;
                    }
                    else
                    {
                        bool _S1636 = wrongSide_0(is_inside_7, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, surface_13.geometry_n);
                        wrong_side_0 = _S1636;
                    }
                    if(wrong_side_0)
                    {
                        _S1542 = (_S1436.material.transmission) > 0.0f;
                    }
                    else
                    {
                        _S1542 = false;
                    }
                    if(_S1542)
                    {
                        SampleBSDF _S1637 = sampleBSDF((&bsdf_sampled_0)->unit_direction, surface_13.geometry_n, _S1436.material, _S1453.x, _S1453.y, (&bsdf_sampled_0)->random_state, _S1513);
                        (&bsdf_sampled_0)->unit_direction = _S1637.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S1637.refracted;
                        (&bsdf_sampled_0)->throughput = _S1637.throughput;
                        (&bsdf_sampled_0)->lobe = _S1637.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S1638 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, surface_13.geometry_n)) * surface_13.geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S1638;
                        }
                    }
                    uint _S1639 = (&bsdf_sampled_0)->lobe;
                    float3  _S1640 = (&bsdf_sampled_0)->unit_direction;
                    bool _S1641 = (&bsdf_sampled_0)->refracted;
                    lobe_5 = bsdf_sampled_0;
                    float _S1642 = (&bsdf_sampled_0)->pdf;
                    float _S1643 = _slang_select(wrong_side_0, 0.0f,_S1642);
                    (&lobe_5)->pdf = _S1643;
                    throughput_9 = _S1640;
                    b_9 = _S1639;
                    refracted_4 = _S1641;
                }
                else
                {
                    throughput_9 = _S1613;
                    b_9 = _S1612;
                    wrong_side_0 = false;
                    refracted_4 = refracted_5;
                }
                reconnection_1 = reconnection_0;
            }
            if(viewed_1)
            {
                _S1542 = true;
            }
            else
            {
                _S1542 = _S1496;
            }
            float3  chain_throughput_1;
            if(_S1542)
            {
                if(_S1460)
                {
                    SampleBSDF _S1644 = (fcptConnectHair((surface_13.hair), (_S1436.material.albedo), (_S1436.material.specular_tint), ((&ray_2)->unit_direction), (throughput_9)));
                    lobe_5 = _S1644;
                }
                else
                {
                    float3  _S1645 = (&ray_2)->unit_direction;
                    float3  _S1646 = negate_0(_S1645);
                    float _S1647 = sign_0(_S1438);
                    float3  _S1648 = _S1437.smooth_n * make_float3 (_S1647);
                    float _S1649 = dot_0(_S1648, throughput_9);
                    float _S1650 = _S1436.material.roughness;
                    float _S1651 = _S1650 * _S1650;
                    AnisotropicFrame _S1652 = anisotropicFrame(_S1436.material, _S1648);
                    SheenProfile _S1653 = sheenProfile(_S1646, _S1648, _S1436.material);
                    float3  _S1654 = reflectedHalf(_S1645, throughput_9);
                    bool _S1655 = b_9 == 1U;
                    if(_S1655)
                    {
                        float3  _S1656 = refractedHalf(_S1645, throughput_9, _S1437.smooth_n, _S1453.x, _S1453.y);
                        throughput_10 = _S1656;
                    }
                    else
                    {
                        throughput_10 = _S1654;
                    }
                    bool _S1657 = b_9 == 0U;
                    if(_S1657)
                    {
                        _S1543 = true;
                    }
                    else
                    {
                        _S1543 = b_9 == 6U;
                    }
                    if(_S1543)
                    {
                        float3  _S1658 = sampledHalf(_S1646, _S1648, _S1651, _S1652, surface_13.random_state);
                        throughput_11 = _S1658;
                    }
                    else
                    {
                        throughput_11 = throughput_10;
                    }
                    float _S1659 = _S1453.x;
                    float _S1660 = _S1453.y;
                    Weights _S1661 = lobeWeights(_S1645, _S1646, _S1648, throughput_11, _S1652, _S1653, _S1436.material, _S1659, _S1660);
                    float _S1662 = (F32_abs((_S1438)));
                    float _S1663 = vndfPDF(_S1646, throughput_11, _S1648, _S1662, _S1651, _S1652, _S1661.v_dot_h);
                    switch(b_9)
                    {
                    case 0U:
                        {
                            float _S1664 = diffusePDF(_S1649, _S1662, _S1436.material, _S1661);
                            float3  _S1665 = diffuseBSDF(throughput_9, _S1648, _S1436.material, _S1661);
                            density_6 = _S1664;
                            chain_throughput_1 = _S1665;
                            break;
                        }
                    case 1U:
                        {
                            float _S1666 = refractPDF(dot_0(throughput_9, throughput_11), _S1663, _S1661, _S1659, _S1660);
                            float3  _S1667 = refractBSDF(throughput_9, _S1648, _S1651, _S1652, _S1436.material, _S1661);
                            density_6 = _S1666;
                            chain_throughput_1 = _S1667;
                            break;
                        }
                    case 4U:
                        {
                            float _S1668 = sheenVelvetPDF(_S1649, _S1662, _S1661);
                            float3  _S1669 = sheenVelvetBSDF(throughput_9, _S1646, _S1648, _S1436.material, _S1661);
                            density_6 = _S1668;
                            chain_throughput_1 = _S1669;
                            break;
                        }
                    case 6U:
                        {
                            ToonProfile _S1670 = toonProfile(_S1646, _S1648, _S1436.material);
                            float _S1671 = toonPDF(throughput_9, _S1648, _S1670, _S1661);
                            float3  _S1672 = toonBSDF(throughput_9, _S1648, _S1670, _S1661);
                            density_6 = _S1671;
                            chain_throughput_1 = _S1672;
                            break;
                        }
                    default:
                        {
                            float _S1673 = reflectPDF(_S1663, _S1661);
                            float3  _S1674 = reflectBSDF(throughput_9, _S1648, _S1651, _S1652, _S1661);
                            density_6 = _S1673;
                            chain_throughput_1 = _S1674;
                            break;
                        }
                    }
                    bool _S1675 = density_6 > 0.0f;
                    if(_S1675)
                    {
                        SampleBSDF _S1676 = SampleBSDF_x24init_0(throughput_9, chain_throughput_1, surface_13.random_state, _S1655, b_9, density_6);
                        lobe_5 = _S1676;
                    }
                }
            }
            bool _S1677 = b_9 == 0U;
            if(_S1677)
            {
                _S1543 = true;
            }
            else
            {
                _S1543 = b_9 == 4U;
            }
            if(_S1543)
            {
                _S1594 = true;
            }
            else
            {
                _S1594 = b_9 == 6U;
            }
            if(_S1460)
            {
                _S1595 = false;
            }
            else
            {
                bool _S1678 = !_S1594;
                if(_S1678)
                {
                    bool _S1679 = (_S1436.material.roughness) == 0.0f;
                    if(_S1679)
                    {
                        _S1595 = true;
                    }
                    else
                    {
                        bool _S1680 = b_9 == 1U;
                        if(_S1680)
                        {
                            _S1595 = (_S1453.x) == (_S1453.y);
                        }
                        else
                        {
                            _S1595 = false;
                        }
                    }
                }
                else
                {
                    _S1595 = false;
                }
            }
            bool _S1681 = !_S1460;
            if(_S1681)
            {
                _S1596 = b_9 == 1U;
            }
            else
            {
                _S1596 = false;
            }
            if(_S1596)
            {
                straight_0 = (_S1436.material.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_0)
            {
                _S1597 = _S1681;
            }
            else
            {
                _S1597 = false;
            }
            if(_S1597)
            {
                _S1598 = b_9 == 1U;
            }
            else
            {
                _S1598 = false;
            }
            if(_S1598)
            {
                _S1599 = (_S1453.x) == (_S1453.y);
            }
            else
            {
                _S1599 = false;
            }
            BSDFMaterial _S1682 = _S1436.material;
            bool _S1683 = isTranslucent_0(&_S1682);
            if(_S1683)
            {
                _S1600 = _S1677;
            }
            else
            {
                _S1600 = false;
            }
            if(_S1600)
            {
                _S1601 = (dot_0(throughput_9, surface_13.geometry_n)) < 0.0f;
            }
            else
            {
                _S1601 = false;
            }
            if(nee_0)
            {
                _S1602 = !_S1595;
            }
            else
            {
                _S1602 = false;
            }
            if(_S1602)
            {
                _S1603 = !wrong_side_0;
            }
            else
            {
                _S1603 = false;
            }
            if(_S1603)
            {
                float _S1684 = (&lobe_5)->pdf;
                float3  _S1685 = (&ray_2)->origin;
                float3  _S1686 = _slang_select(_S1465, _S1261,_S1437.smooth_n);
                float3  _S1687 = (&ray_2)->origin;
                FKSurface _S1688 = surface_13;
                float3  _S1689 = - _S1437.smooth_n;
                float3  _S1690 = _slang_select(_S1601, _S1689,_S1437.smooth_n);
                NEEVertex _S1691 = NEEVertex_x24init_0(false, _S1684, _S1685, _S1686, _S1687 + make_float3 (_S1688.geometry_offset) * _S1690);
                nee_vertex_0 = _S1691;
            }
            else
            {
                if(_S1460)
                {
                    _S1604 = true;
                }
                else
                {
                    bool _S1692 = b_9 != 1U;
                    if(_S1692)
                    {
                        _S1604 = true;
                    }
                    else
                    {
                        _S1604 = (_S1453.x) != (_S1453.y);
                    }
                }
                if(_S1604)
                {
                    (&nee_vertex_0)->none = true;
                }
            }
            bool _S1693 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1693)
            {
                if(_S1594)
                {
                    _S1604 = true;
                }
                else
                {
                    _S1604 = ((&lobe_5)->pdf * (&prev_0)->cos / ((&hit_4)->distance * (&hit_4)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S1604 = false;
            }
            bool _S1694 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1694)
            {
                if(_S1594)
                {
                    _S1605 = true;
                }
                else
                {
                    _S1605 = (_S1436.material.roughness) >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1605 = false;
            }
            if(_S1496)
            {
                bool _S1695 = !_S1604;
                if(_S1695)
                {
                    return _S1262;
                }
                bool _S1696 = _S1267 != 1U;
                if(_S1696)
                {
                    _S1606 = _S1267 != 2U;
                }
                else
                {
                    _S1606 = false;
                }
                if(_S1606)
                {
                    float _S1697 = (&lobe_5)->pdf;
                    float _S1698 = _slang_select(nee_0, _S1697,0.0f);
                    float _S1699 = escapeWeight_0(_S1698, _S1613);
                    if(_S1504)
                    {
                        passes_0 = _S1273;
                    }
                    else
                    {
                        passes_0 = false;
                    }
                    float _S1700 = _slang_select(passes_0, _S1699,1.0f);
                    return Shift_x24init_0(throughput_7 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf)) * r_8->radiance * make_float3 (_S1700) / make_float3 (r_8->jac), density_4 * (&lobe_5)->pdf / r_8->jac);
                }
                float3  _S1701 = throughput_7 * make_float3 ((&lobe_5)->pdf);
                float _S1702 = density_4 * (&lobe_5)->pdf;
                throughput_10 = _S1701;
                density_6 = _S1702;
            }
            else
            {
                throughput_10 = throughput_7;
                density_6 = density_4;
            }
            uint _S1703 = (fcptLayers((hit_4)));
            bool _S1704 = _S1703 > 1U;
            if(_S1704)
            {
                _S1606 = (b_9 == 1U) != passes_0;
            }
            else
            {
                _S1606 = false;
            }
            if(viewed_1)
            {
                _S1607 = _S1606;
            }
            else
            {
                _S1607 = false;
            }
            if(_S1607)
            {
                return _S1262;
            }
            if(replay_1)
            {
                _S1608 = b_6 <= _S1277;
            }
            else
            {
                _S1608 = false;
            }
            if(_S1608)
            {
                _S1609 = _S1435;
            }
            else
            {
                _S1609 = false;
            }
            bool _S1705;
            if(_S1609)
            {
                _S1705 = _S1604;
            }
            else
            {
                _S1705 = false;
            }
            bool _S1706;
            if(_S1705)
            {
                _S1706 = true;
            }
            else
            {
                if(viewed_1)
                {
                    _S1706 = !_S1605;
                }
                else
                {
                    _S1706 = false;
                }
            }
            if(_S1706)
            {
                return _S1262;
            }
            if(viewed_1)
            {
                float3  _S1707 = throughput_10 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf));
                float _S1708 = (&lobe_5)->pdf;
                throughput_11 = _S1707;
                sky_pdf_2 = _S1708;
            }
            else
            {
                float3  _S1709 = throughput_10 * max_0((&lobe_5)->throughput, _S1261);
                throughput_11 = _S1709;
                sky_pdf_2 = density_6;
            }
            bool _S1710;
            if(_S1470)
            {
                _S1710 = !_S1484;
            }
            else
            {
                _S1710 = false;
            }
            bool _S1711;
            if(_S1710)
            {
                _S1711 = _S1435;
            }
            else
            {
                _S1711 = false;
            }
            bool _S1712;
            if(_S1711)
            {
                _S1712 = _S1604;
            }
            else
            {
                _S1712 = false;
            }
            if(_S1712)
            {
                chain_0 = here_0;
                uint _S1713 = insertBits_0((&chain_0)->path, b_9, 18U, 3U);
                uint _S1714 = _slang_select(nee_0, 1U,0U);
                uint _S1715 = insertBits_0(_S1713, _S1714, 21U, 1U);
                (&chain_0)->path = _S1715;
                float _S1716 = (&chain_0)->jac * (&lobe_5)->pdf;
                (&chain_0)->jac = _S1716;
                (&chain_0)->dir = throughput_9;
                chain_throughput_1 = throughput_11;
            }
            else
            {
                chain_throughput_1 = chain_throughput_0;
            }
            FKSurface _S1717 = surface_13;
            Vertex _S1718 = Vertex_x24init_0(_S1605, b_9, (&lobe_5)->pdf, (F32_abs((dot_0(surface_13.geometry_n, throughput_9)))), is_inside_7);
            prev_0 = _S1718;
            float _S1719 = (&lobe_5)->pdf;
            bool _S1720 = b_9 == 1U;
            bool _S1721;
            if(_S1720)
            {
                _S1721 = (_S1453.x) == (_S1453.y);
            }
            else
            {
                _S1721 = false;
            }
            float sky_pdf_3 = _slang_select(_S1721, sky_pdf_0,_S1719);
            float _S1722 = _slang_select(_S1460, 0.0f,sky_pdf_3);
            float _S1723 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_5)->pdf))))), (3.14159274101257324f)));
            bool _S1724 = !_S1595;
            float _S1725 = _slang_select(_S1724, _S1723,0.0f);
            float _S1726 = spread_1 + _S1725;
            bool _S1727;
            if(refracted_4)
            {
                _S1727 = !_S1601;
            }
            else
            {
                _S1727 = false;
            }
            bool is_inside_8;
            if(_S1727)
            {
                bool _S1728 = !is_inside_7;
                is_inside_8 = _S1728;
            }
            else
            {
                is_inside_8 = is_inside_7;
            }
            FKSurface _S1729 = surface_13;
            bool _S1730 = boundsVolume_0(&_S1729);
            bool _S1731;
            if(_S1730)
            {
                _S1731 = !_S1606;
            }
            else
            {
                _S1731 = false;
            }
            if(_S1731)
            {
                FKSurface faced_2 = surface_13;
                float3  _S1732 = - _S1717.geometry_n;
                float3  _S1733 = _slang_select(turned_1, _S1732,_S1717.geometry_n);
                (&faced_2)->geometry_n = _S1733;
                FKMedium _S1734 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S1735 = (fcptOutsideMedium((hit_4)));
                FKSurface _S1736 = faced_2;
                FKMedium _S1737 = _S1734;
                FKMedium _S1738 = _S1735;
                MediumSides _S1739 = mediumSides_0(&_S1736, &_S1737, filling_2, (&ray_2)->unit_direction, &_S1738);
                bool _S1740 = ((dot_0(throughput_9, _S1717.geometry_n)) > 0.0f) == ((dot_0(_S1717.geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S1741 = _slang_select(_S1740, _S1739.front.scatter,_S1739.behind.scatter);
                scatter_in_0 = _S1741;
                float3  _S1742 = _slang_select(_S1740, _S1739.front.extinction,_S1739.behind.extinction);
                extinction_in_0 = _S1742;
                float _S1743 = _slang_select(_S1740, _S1739.front.g,_S1739.behind.g);
                g_in_0 = _S1743;
                uint _S1744 = _S1739.fillings.x;
                uint _S1745 = _S1739.fillings.y;
                uint _S1746 = _slang_select(_S1740, _S1745,_S1744);
                bool _S1747 = (fcptVaryingUsed());
                uint _S1748 = _slang_select(_S1747, _S1746,4294967295U);
                filling_2 = _S1748;
            }
            (&ray_2)->unit_direction = throughput_9;
            bool _S1749 = !_S1606;
            if(_S1749)
            {
                FKSurface _S1750 = surface_13;
                float _S1751 = _slang_select(straight_0, 0.0f,_S1750.geometry_offset);
                float3  _S1752 = - _S1437.smooth_n;
                bool _S1753 = is_inside_8 != _S1601;
                float3  _S1754 = _slang_select(_S1753, _S1752,_S1437.smooth_n);
                float3  _S1755 = (&ray_2)->origin + make_float3 (_S1751) * _S1754;
                (&ray_2)->origin = _S1755;
            }
            throughput_10 = throughput_11;
            chain_throughput_0 = chain_throughput_1;
            density_6 = sky_pdf_2;
            passes_0 = _S1606;
            viewed_1 = _S1599;
            sky_pdf_2 = _S1722;
            spread_4 = _S1726;
            reconnection_0 = reconnection_1;
            is_inside_6 = is_inside_8;
        }
        else
        {
            (&prev_0)->rough = false;
            (&prev_0)->pdf = 0.0f;
            throughput_10 = throughput_7;
            density_6 = density_4;
            passes_0 = false;
            viewed_1 = viewed_0;
            sky_pdf_2 = 0.0f;
            spread_4 = spread_1;
            straight_0 = false;
            is_inside_6 = is_inside_7;
        }
        float density_7;
        if(_S1470)
        {
            if(_S1403)
            {
                float3  _S1756 = throughput_10 * emission_1;
                Reservoir candidate_8 = chain_0;
                uint _S1757 = extractBits_0((&chain_0)->path, 10U, 2U);
                bool _S1758 = _S1757 == 1U;
                if(_S1758)
                {
                    float3  _S1759 = safeDivide(_S1756, chain_throughput_0);
                    (&candidate_8)->radiance = _S1759;
                }
                Reservoir _S1760 = withEnd(candidate_8, 2U, b_6, _S1756);
                offer(sel_7, _S1760, _S1756 * make_float3 (scale_3) / make_float3 (density_6));
            }
            if(_S1403)
            {
                refracted_4 = true;
            }
            else
            {
                refracted_4 = scatter_2;
            }
            if(refracted_4)
            {
                float _S1761 = survivalProbability(abs_0(throughput_10), density_6);
                density_7 = _S1761;
            }
            else
            {
                density_7 = 1.0f;
            }
            uint _S1762 = stream(_S1289, b_6 + 128U);
            Random _S1763 = pcg(_S1762);
            bool _S1764 = density_7 < (_S1763.value);
            if(_S1764)
            {
                wrong_side_0 = true;
            }
            else
            {
                uint _S1765 = (fcptMaxBounces());
                wrong_side_0 = b_6 >= _S1765;
            }
            if(wrong_side_0)
            {
                break;
            }
            float _S1766 = density_6 * density_7;
            density_7 = _S1766;
        }
        else
        {
            density_7 = density_6;
        }
        uint _S1767 = layer_0 ^ 1U;
        uint _S1768 = _slang_select(passes_0, _S1767,0U);
        if(passes_0)
        {
            (&prev_0)->rough = false;
            (&hit_4)->distance = 0.0f;
            b_9 = b_6;
            viewed_0 = viewed_1;
            throughput_2 = throughput_10;
            density_2 = density_7;
            sky_pdf_0 = sky_pdf_2;
            spread_1 = spread_4;
            uint _S1769 = b_9 + 1U;
            b_6 = _S1769;
            layer_0 = _S1768;
            continue;
        }
        FKRay _S1770 = ray_2;
        float _S1771 = distance_1(reconnection_0, (&ray_2)->origin) * 1.0010000467300415f;
        if(replay_1)
        {
            refracted_4 = _S1497;
        }
        else
        {
            refracted_4 = false;
        }
        if(refracted_4)
        {
            wrong_side_0 = _S1266 == 1U;
        }
        else
        {
            wrong_side_0 = false;
        }
        float _S1772 = _slang_select(wrong_side_0, _S1771,4.294967296e+09f);
        bool _S1773 = !_S1460;
        if(straight_0)
        {
            _S1542 = true;
        }
        else
        {
            _S1542 = _S1460;
        }
        FKHit _S1774;
        if(_S1542)
        {
            _S1774 = hit_4;
        }
        else
        {
            _S1774 = _S1514;
        }
        FKHit _S1775 = (fcptTraverseInstanceBVH((_S1770), (_S1410), (_S1772), (_S1773), (_S1774), (viewed_1)));
        hit_4 = _S1775;
        if(replay_1)
        {
            _S1543 = _S1497;
        }
        else
        {
            _S1543 = false;
        }
        if(_S1543)
        {
            _S1594 = _S1266 == 1U;
        }
        else
        {
            _S1594 = false;
        }
        if(_S1594)
        {
            _S1595 = ((&hit_4)->instance_index) == (_S1278.instance_index);
        }
        else
        {
            _S1595 = false;
        }
        if(_S1595)
        {
            _S1596 = ((&hit_4)->triangle_index) == (_S1278.triangle_index);
        }
        else
        {
            _S1596 = false;
        }
        if(_S1596)
        {
            (&hit_4)->uv = _S1278.uv;
            float _S1776 = distance_1(reconnection_0, (&ray_2)->origin);
            (&hit_4)->distance = _S1776;
        }
        if(replay_1)
        {
            _S1597 = _S1497;
        }
        else
        {
            _S1597 = false;
        }
        if(_S1597)
        {
            _S1598 = _S1266 == 3U;
        }
        else
        {
            _S1598 = false;
        }
        if(_S1598)
        {
            _S1599 = ((&hit_4)->instance_index) != 4294967295U;
        }
        else
        {
            _S1599 = false;
        }
        if(_S1599)
        {
            return _S1262;
        }
        Reservoir _S1777 = chain_0;
        uint _S1778 = filling_2;
        for(;;)
        {
            bool _S1779 = (fcptVaryingUsed());
            if(_S1779)
            {
                _S1600 = _S1778 != 4294967295U;
            }
            else
            {
                _S1600 = false;
            }
            float _S1780;
            if(_S1600)
            {
                float _S1781 = (fcptMajorant((_S1778)));
                _S1780 = _S1781;
            }
            else
            {
                _S1780 = (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f;
            }
            if(replay_1)
            {
                _S1601 = _S1497;
            }
            else
            {
                _S1601 = false;
            }
            if(_S1601)
            {
                _S1602 = _S1266 == 1U;
            }
            else
            {
                _S1602 = false;
            }
            if(_S1602)
            {
                _S1603 = _S1780 > 0.0f;
            }
            else
            {
                _S1603 = false;
            }
            if(_S1603)
            {
                ended_0 = _S1262;
                sky_pdf_1 = sky_pdf_2;
                spread_2 = spread_4;
                width_4 = width_3;
                density_3 = density_7;
                throughput_11 = throughput_10;
                b_9 = b_6;
                _S1604 = true;
                break;
            }
            bool _S1782 = (&prev_0)->rough;
            if(_S1782)
            {
                _S1604 = !(_S1780 > 0.0f);
            }
            else
            {
                _S1604 = false;
            }
            (&prev_0)->rough = _S1604;
            uint _S1783 = b_6 + 320U;
            bool _S1784 = b_6 == 4294967295U;
            uint _S1785 = _slang_select(_S1784, 384U,_S1783);
            uint _S1786 = stream(_S1289, _S1785);
            uint tracking_1 = _S1786;
            weight_1 = throughput_3;
            glowed_0 = _S1261;
            b_9 = b_6;
            throughput_11 = throughput_10;
            density_3 = density_7;
            spread_2 = spread_4;
            width_4 = width_3;
            sky_pdf_1 = sky_pdf_2;
            for(;;)
            {
                if(((&hit_4)->instance_index) != 4294967295U)
                {
                }
                else
                {
                    _S1260 = int(2);
                    break;
                }
                uint _S1787 = b_9 + 320U;
                bool _S1788 = b_9 == 4294967295U;
                uint _S1789 = _slang_select(_S1788, 384U,_S1787);
                uint _S1790 = stream(_S1289, _S1789);
                Random _S1791 = pcg(_S1790);
                float _S1792 = - (F32_log((1.0f - _S1791.value))) / _S1780;
                if(_S1600)
                {
                    float3  _S1793 = (&ray_2)->origin;
                    float3  _S1794 = (&ray_2)->unit_direction;
                    float _S1795 = (&hit_4)->distance;
                    uint _S1796 = _slang_select(_S1788, 0U,b_9);
                    uint _S1797 = (&prev_0)->lobe;
                    uint _S1798 = _slang_select(_S1788, 3U,_S1797);
                    float _S1799 = (fcptTrackMedium((_S1778), (_S1793), (_S1794), (_S1795), (&tracking_1), (&weight_1), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1796), (_S1798), (_S1788)));
                    spread_3 = _S1799;
                }
                else
                {
                    spread_3 = _S1792;
                }
                bool _S1800 = !(spread_3 < ((&hit_4)->distance));
                if(_S1800)
                {
                    _S1260 = int(2);
                    break;
                }
                if(_S1600)
                {
                    _S1605 = _S1470;
                }
                else
                {
                    _S1605 = false;
                }
                if(_S1605)
                {
                    float3  _S1801 = throughput_11 * glowed_0 / make_float3 (density_3);
                    float3  _S1802 = sel_7->glow + _S1801;
                    sel_7->glow = _S1802;
                }
                else
                {
                }
                glowed_0 = _S1261;
                uint b_10 = b_9 + 1U;
                float3  _S1803 = (&ray_2)->origin + make_float3 (spread_3) * (&ray_2)->unit_direction;
                (&ray_2)->origin = _S1803;
                float3  _S1804 = flightWeight_0(scatter_in_0, extinction_in_0, _S1780, spread_3, true);
                float3  _S1805 = weight_1;
                float3  _S1806 = _slang_select(_S1600, _S1805,_S1804);
                float3  throughput_12 = throughput_11 * _S1806;
                uint _S1807 = stream(_S1289, b_10 + 320U);
                tracking_1 = _S1807;
                weight_1 = throughput_3;
                float width_7 = width_4 + spread_2 * spread_3;
                float _S1808 = spread_2 + 3.14159274101257324f;
                if(_S1470)
                {
                    _S1606 = true;
                }
                else
                {
                    bool _S1809 = b_10 == _S1277;
                    if(_S1809)
                    {
                        _S1606 = !_S1600;
                    }
                    else
                    {
                        _S1606 = false;
                    }
                }
                TreeSample light_4;
                if(_S1606)
                {
                    float3  _S1810 = (&ray_2)->origin;
                    float3  _S1811 = (&ray_2)->unit_direction;
                    float3  _S1812 = (&ray_2)->unit_direction;
                    uint _S1813 = stream(_S1289, b_10 + 64U);
                    float3  _S1814 = extinction_in_0;
                    float3  _S1815 = extinction_in_0;
                    uint2  _S1816 = make_uint2 (_S1778);
                    float3  _S1817 = (&ray_2)->unit_direction;
                    uint _S1818 = arrivalLobe_0(b_10, (&prev_0)->lobe);
                    FKHit _S1819 = _S1514;
                    ShadowContext _S1820 = ShadowContext_x24init_0(_S1814, _S1815, _S1816, _S1817, b_10, _S1818, false, spread_3, width_7, &_S1819, false);
                    ShadowContext _S1821 = _S1820;
                    TreeSample _S1822 = sampleLightTree_0(_S1810, _S1811, _S1812, 0.0f, true, _S1813, &_S1821);
                    light_4 = _S1822;
                }
                else
                {
                    light_4 = _S1511;
                }
                float _S1823 = phaseHG_0(g_in_0, dot_0((&ray_2)->unit_direction, light_4.dir));
                uint _S1824 = (fcptMaxBounces());
                bool _S1825 = b_10 < _S1824;
                if(_S1825)
                {
                    _S1607 = (light_4.density) > 0.0f;
                }
                else
                {
                    _S1607 = false;
                }
                float _S1826 = _slang_select(_S1607, _S1823,0.0f);
                float3  _S1827 = throughput_12 * light_4.radiance;
                float _S1828 = powerHeuristic(light_4.density, _S1826);
                float3  _S1829 = _S1827 * make_float3 (_S1823 * _S1828);
                float3  _S1830 = _slang_select(_S1606, _S1829,_S1261);
                if(replay_1)
                {
                    _S1608 = b_10 == _S1277;
                }
                else
                {
                    _S1608 = false;
                }
                if(_S1608)
                {
                    bool _S1831 = _S1266 == 2U;
                    if(_S1831)
                    {
                        float _S1832 = resamplingTarget(_S1830);
                        _S1609 = _S1832 > 0.0f;
                    }
                    else
                    {
                        _S1609 = false;
                    }
                    if(_S1609)
                    {
                        Shift _S1833 = Shift_x24init_0(_S1830, 1.0f);
                        _S1260 = int(1);
                        ended_0 = _S1833;
                        spread_3 = _S1808;
                        width_5 = width_7;
                        throughput_9 = throughput_12;
                        b_7 = b_10;
                        break;
                    }
                    _S1260 = int(1);
                    ended_0 = _S1262;
                    spread_3 = _S1808;
                    width_5 = width_7;
                    throughput_9 = throughput_12;
                    b_7 = b_10;
                    break;
                }
                if(_S1470)
                {
                    Reservoir candidate_9 = _S1777;
                    uint _S1834 = extractBits_0(_S1777.path, 10U, 2U);
                    bool _S1835 = _S1834 == 1U;
                    if(_S1835)
                    {
                        float3  _S1836 = safeDivide(_S1830, chain_throughput_0);
                        (&candidate_9)->radiance = _S1836;
                    }
                    else
                    {
                        uint _S1837 = insertBits_0(0U, b_10 + 1U, 5U, 5U);
                        uint _S1838 = insertBits_0(_S1837, 2U, 10U, 2U);
                        (&candidate_9)->path = _S1838;
                    }
                    Reservoir _S1839 = withEnd(candidate_9, 0U, b_10, _S1830);
                    offer(sel_7, _S1839, _S1830 * make_float3 (scale_3) / make_float3 (density_3));
                    float _S1840 = survivalProbability(abs_0(throughput_12), density_3);
                    uint _S1841 = stream(_S1289, b_10 + 128U);
                    Random _S1842 = pcg(_S1841);
                    bool _S1843 = _S1840 < (_S1842.value);
                    if(_S1843)
                    {
                        _S1609 = true;
                    }
                    else
                    {
                        uint _S1844 = (fcptMaxBounces());
                        _S1609 = b_10 >= _S1844;
                    }
                    if(_S1609)
                    {
                        _S1260 = int(1);
                        ended_0 = _S1262;
                        spread_3 = _S1808;
                        width_5 = width_7;
                        throughput_9 = throughput_12;
                        b_7 = b_10;
                        break;
                    }
                    float _S1845 = density_3 * _S1840;
                    density_3 = _S1845;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S1846 = stream(_S1289, b_10);
                float3  _S1847 = samplePhase_0(g_in_0, (&ray_2)->unit_direction, _S1846, &phase_pdf_1);
                (&ray_2)->unit_direction = _S1847;
                NEEVertex _S1848 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_2)->origin, _S1261, (&ray_2)->origin);
                nee_vertex_0 = _S1848;
                Vertex _S1849 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_6);
                prev_0 = _S1849;
                float _S1850 = (&prev_0)->pdf;
                FKRay _S1851 = ray_2;
                FKHit _S1852 = (fcptTraverseInstanceBVH((_S1851), (true), (4.294967296e+09f), (false), (_S1514), (false)));
                hit_4 = _S1852;
                b_9 = b_10;
                throughput_11 = throughput_12;
                spread_2 = _S1808;
                width_4 = width_7;
                sky_pdf_1 = _S1850;
            }
            if(_S1260 != int(2))
            {
                spread_2 = spread_3;
                width_4 = width_5;
                throughput_11 = throughput_9;
                b_9 = b_7;
                _S1604 = true;
                break;
            }
            ended_0 = _S1262;
            _S1604 = false;
            break;
        }
        if(_S1604)
        {
            return ended_0;
        }
        if(viewed_1)
        {
            _S1605 = b_9 == b_6;
        }
        else
        {
            _S1605 = false;
        }
        bool _S1853 = ((&hit_4)->instance_index) == 4294967295U;
        if(_S1853)
        {
            bool _S1854 = !(&nee_vertex_0)->none;
            float _S1855 = _slang_select(_S1854, sky_pdf_1,0.0f);
            float _S1856 = escapeWeight_0(_S1855, (&ray_2)->unit_direction);
            float3  _S1857 = environment_0((&ray_2)->unit_direction, b_9, (&prev_0)->lobe);
            float3  _S1858 = throughput_11 * _S1857;
            if(replay_1)
            {
                bool _S1859 = b_9 == _S1277;
                if(_S1859)
                {
                    passes_0 = _S1266 == 3U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    return Shift_x24init_0(_S1858 * make_float3 (_S1856) / make_float3 (r_8->jac), density_3 / r_8->jac);
                }
                if(_S1276)
                {
                    passes_0 = _S1273;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = b_9 == _S1264;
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
                    return Shift_x24init_0(_S1858 * make_float3 (_S1856), 1.0f);
                }
                return _S1262;
            }
            Reservoir candidate_10 = chain_0;
            uint _S1860 = extractBits_0((&chain_0)->path, 10U, 2U);
            bool _S1861 = _S1860 == 1U;
            if(_S1861)
            {
                uint _S1862 = extractBits_0((&chain_0)->path, 5U, 5U);
                bool _S1863 = _S1862 == b_9;
                float _S1864 = _slang_select(_S1863, 1.0f,_S1856);
                float3  _S1865 = safeDivide(_S1858 * make_float3 (_S1864), chain_throughput_0);
                (&candidate_10)->radiance = _S1865;
            }
            else
            {
                bool _S1866 = (&prev_0)->rough;
                if(_S1866)
                {
                    uint _S1867 = insertBits_0(0U, b_9 + 1U, 5U, 5U);
                    uint _S1868 = insertBits_0(_S1867, 3U, 10U, 2U);
                    uint _S1869 = insertBits_0(_S1868, (&prev_0)->lobe, 15U, 3U);
                    bool _S1870 = (&prev_0)->inside;
                    uint _S1871 = _slang_select(_S1870, 1U,0U);
                    uint _S1872 = insertBits_0(_S1869, _S1871, 22U, 1U);
                    (&candidate_10)->path = _S1872;
                    (&candidate_10)->jac = (&prev_0)->pdf;
                    (&candidate_10)->dir = (&ray_2)->unit_direction;
                }
            }
            float3  _S1873 = _S1858 * make_float3 (_S1856);
            Reservoir _S1874 = withEnd(candidate_10, 3U, b_9, _S1873);
            offer(sel_7, _S1874, _S1873 * make_float3 (scale_3) / make_float3 (density_3));
            break;
        }
        float3  _S1875 = (&ray_2)->origin + make_float3 ((&hit_4)->distance) * (&ray_2)->unit_direction;
        (&ray_2)->origin = _S1875;
        bool _S1876 = (fcptVaryingUsed());
        if(_S1876)
        {
            _S1606 = filling_2 != 4294967295U;
        }
        else
        {
            _S1606 = false;
        }
        if(_S1606)
        {
            if(_S1470)
            {
                float3  _S1877 = throughput_11 * glowed_0 / make_float3 (density_3);
                float3  _S1878 = sel_7->glow + _S1877;
                sel_7->glow = _S1878;
            }
            float3  _S1879 = throughput_11 * weight_1;
            throughput_9 = _S1879;
        }
        else
        {
            float3  _S1880 = flightWeight_0(scatter_in_0, extinction_in_0, (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f, (&hit_4)->distance, false);
            float3  _S1881 = throughput_11 * _S1880;
            throughput_9 = _S1881;
        }
        float _S1882 = width_4 + spread_2 * (&hit_4)->distance;
        viewed_0 = _S1605;
        width_3 = _S1882;
        throughput_2 = throughput_9;
        density_2 = density_3;
        sky_pdf_0 = sky_pdf_1;
        spread_1 = spread_2;
        uint _S1769 = b_9 + 1U;
        b_6 = _S1769;
        layer_0 = _S1768;
    }
    return _S1262;
}

__device__ static const FixedArray<float, 4>  HAIR_TILTS_0 = { {
    -2.0f, 1.0f, 4.0f, 0.0f
} };
__device__ static const FixedArray<float, 4>  HAIR_WIDTHS_0 = { {
    1.0f, 0.5f, 2.0f, 2.0f
} };
static __device__ float3  clamp_2(float3  x_27, float3  minBound_2, float3  maxBound_2)
{
    return min_1(max_0(x_27, minBound_2), maxBound_2);
}

static __device__ float3  tan_0(float3  x_28)
{
    float3  result_16;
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
        *_slang_vector_get_element_ptr(&result_16, i_30) = (F32_tan((_slang_vector_get_element(x_28, i_30))));
        i_30 = i_30 + int(1);
    }
    return result_16;
}

static __device__ float3  acos_0(float3  x_29)
{
    float3  result_17;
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
        *_slang_vector_get_element_ptr(&result_17, i_31) = (F32_acos((_slang_vector_get_element(x_29, i_31))));
        i_31 = i_31 + int(1);
    }
    return result_17;
}

__device__ Random normal_distribution(uint state_3)
{
    Random _S1883 = pcg(state_3);
    Random _S1884 = pcg(_S1883.state);
    float _S1885 = 6.28318548202514648f * _S1883.value;
    float _S1886 = (F32_sqrt((-2.0f * clamp_1((F32_log((_S1884.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S1884.state, _S1886 * (F32_cos((_S1885))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_4, float3  value_2)
{
    RandomSphere _S1887;
    (&_S1887)->state = state_4;
    (&_S1887)->value = value_2;
    return _S1887;
}

__device__ RandomSphere random_sphere(uint state_5)
{
    Random _S1888 = normal_distribution(state_5);
    Random _S1889 = normal_distribution(_S1888.state);
    Random _S1890 = normal_distribution(_S1889.state);
    float3  _S1891 = make_float3 (_S1888.value, _S1889.value, _S1890.value);
    float3  _S1892 = ((((_S1891)) * make_float3(rnorm3df(((_S1891)).x, ((_S1891)).y, ((_S1891)).z))));
    return RandomSphere_x24init_0(_S1890.state, _S1892);
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_12)
{
    float3  _S1893 = p1_0 - p0_0;
    float3  _S1894 = p2_0 - p0_0;
    float2  _S1895 = uv1_0 - uv0_0;
    float2  _S1896 = uv2_0 - uv0_0;
    float _S1897 = _S1895.x;
    float _S1898 = _S1896.y;
    float _S1899 = _S1895.y;
    float _S1900 = _S1896.x;
    float _S1901 = _S1897 * _S1898 - _S1899 * _S1900;
    float _S1902 = 1.0f / _S1901;
    float3  t_24 = (_S1893 * make_float3 (_S1898) - _S1894 * make_float3 (_S1899)) * make_float3 (_S1902);
    float3  _S1903 = (_S1894 * make_float3 (_S1897) - _S1893 * make_float3 (_S1900)) * make_float3 (_S1902);
    float3  _S1904 = t_24 - n_12 * make_float3 (dot_0(n_12, t_24));
    float3  _S1905 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_12);
    bool _S1906 = (dot_0(_S1904, _S1904)) > 0.0f;
    float3  _S1907 = _slang_select(_S1906, _S1904,_S1905);
    float3  _S1908 = ((((_S1907)) * make_float3(rnorm3df(((_S1907)).x, ((_S1907)).y, ((_S1907)).z))));
    bool _S1909 = (dot_0(cross_0(n_12, _S1908), _S1903)) > 0.0f;
    float3  t_25;
    if(_S1909)
    {
        float3  _S1910 = negate_0(_S1908);
        t_25 = _S1910;
    }
    else
    {
        t_25 = _S1908;
    }
    float3  _S1911 = cross_0(n_12, t_25);
    return makeMatrix<float, 3, 3> (t_25, _S1911, n_12);
}

__device__ float3  tangentToWorldNormalMap(float3  v_10, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_10, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_4, float3  uvw_0, float3  position_1)
{
    float3  _S1912 = t1_0 - t0_0;
    float3  _S1913 = t2_2 - t0_0;
    float3  _S1914 = t2_2 - t1_0;
    float _S1915 = (F32_min((length_0(_S1912)), ((F32_min((length_0(_S1913)), (length_0(_S1914)))))));
    float3  _S1916 = make_float3 (distance_1(position_1, t0_0), distance_1(position_1, t1_0), distance_1(position_1, t2_2));
    float3  _S1917 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S1918 = dot_0(geometry_n_4, _S1917);
    float3  _S1919 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S1920 = dot_0(geometry_n_4, _S1919);
    float3  _S1921 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S1922 = acos_0(abs_0(make_float3 (_S1918, _S1920, dot_0(geometry_n_4, _S1921))));
    float3  _S1923 = clamp_2(tan_0(_S1922), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_1(dot_0(_S1916 * _S1923, uvw_0), 0.0f, _S1915 * 0.125f);
}

__device__ float3  straightThrough(BSDFMaterial material_21)
{
    return make_float3 (material_21.transmission * (1.0f - material_21.metallic)) * sqrt_0(material_21.albedo);
}

__device__ float hairRow(float3  in_dir_11, float3  t_26, float3  out_dir_3, uint p_15, float w_19, float alpha_10, uint nt_0)
{
    uint _S1924 = p_15 % 4U;
    float _S1925 = w_19 * HAIR_WIDTHS_0[_S1924];
    float _S1926 = (F32_asin((clamp_1(dot_0(out_dir_3, t_26), -1.0f, 1.0f)))) - (F32_asin((clamp_1(dot_0(in_dir_11, t_26), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S1924] * alpha_10;
    return ((F32_asinh((_S1926 / _S1925))) / (F32_asinh((3.14159274101257324f / _S1925))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_12, float3  t_27, float3  out_dir_4, uint np_0)
{
    float3  _S1927 = worldToTangent(out_dir_4, t_27);
    float3  _S1928 = worldToTangent(in_dir_12, t_27);
    return (F32_frac((((F32_atan2((_S1927.z), (_S1927.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S1928.z), (1.17549435082228751e-38f - _S1928.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_13, float3  t_28, uint p_16, float row_0, float column_0, float w_20, float alpha_11, uint nt_1, uint np_1)
{
    float3  _S1929 = worldToTangent(in_dir_13, t_28);
    uint _S1930 = p_16 % 4U;
    float _S1931 = w_20 * HAIR_WIDTHS_0[_S1930];
    float _S1932 = (F32_asin((clamp_1(dot_0(in_dir_13, t_28), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S1930] * alpha_11 + _S1931 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S1931))))));
    float _S1933 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S1929.z), (1.17549435082228751e-38f - _S1929.x)));
    float _S1934 = (F32_cos((_S1932)));
    float3  _S1935 = tangentToWorld(make_float3 (_S1934 * (F32_cos((_S1933))), (F32_sin((_S1932))), _S1934 * (F32_sin((_S1933)))), t_28);
    return _S1935;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_13, BSDFMaterial material_22, float coverage_1)
{
    float3  _S1936;
    if((material_22.ior) == 1.0f)
    {
        float3  _S1937 = straightThrough(material_22);
        _S1936 = _S1937;
    }
    else
    {
        _S1936 = make_float3 (0.0f);
    }
    return _S1936 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ Shift walk_hook(Domain dom_8, Reservoir r_9, bool replay_2, float scale_4, Selection * sel_8)
{
    Domain _S1938 = dom_8;
    Reservoir _S1939 = r_9;
    Shift _S1940 = walk_0(&_S1938, &_S1939, replay_2, scale_4, sel_8);
    return _S1940;
}

__device__ void restir_initial_hook(uint3  global_invocation_id_9)
{
    restir_initial_0(global_invocation_id_9);
    return;
}

__device__ void restir_temporal_hook(uint3  global_invocation_id_10)
{
    restir_temporal_0(global_invocation_id_10);
    return;
}

__device__ void restir_temporal_count_hook(uint3  global_invocation_id_11, uint local_invocation_index_10)
{
    restir_temporal_count_0(global_invocation_id_11, local_invocation_index_10);
    return;
}

__device__ void restir_temporal_prepass_hook(uint3  global_invocation_id_12, uint local_invocation_index_11)
{
    restir_temporal_prepass_0(global_invocation_id_12, local_invocation_index_11);
    return;
}

__device__ void restir_temporal_shift_hook(uint3  workgroup_id_3, uint local_invocation_index_12)
{
    restir_temporal_shift_0(workgroup_id_3, local_invocation_index_12);
    return;
}

__device__ void restir_count_hook(uint3  global_invocation_id_13, uint local_invocation_index_13)
{
    restir_count_0(global_invocation_id_13, local_invocation_index_13);
    return;
}

__device__ void restir_prepass_hook(uint3  global_invocation_id_14, uint local_invocation_index_14)
{
    restir_prepass_0(global_invocation_id_14, local_invocation_index_14);
    return;
}

__device__ void restir_shift_hook(uint3  workgroup_id_4, uint local_invocation_index_15)
{
    restir_shift_0(workgroup_id_4, local_invocation_index_15);
    return;
}

__device__ void restir_spatial_hook(uint3  global_invocation_id_15)
{
    restir_spatial_0(global_invocation_id_15);
    return;
}

__device__ void restir_duplicates_hook(uint3  global_invocation_id_16, uint3  local_invocation_id_1, uint local_invocation_index_16)
{
    restir_duplicates_0(global_invocation_id_16, local_invocation_id_1, local_invocation_index_16);
    return;
}

#undef Matrix
