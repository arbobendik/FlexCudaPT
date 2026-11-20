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
    float3  _S181 = (fcptEnvMapSample((dir_1), (0U), (3U)));
    float3  _S182 = context_0->extinction_behind;
    float3  _S183 = context_0->extinction_front;
    float3  _S184 = _slang_select(_S180, _S183,_S182);
    uint _S185 = context_0->fillings.x;
    uint _S186 = context_0->fillings.y;
    uint _S187 = _slang_select(_S180, _S186,_S185);
    uint _S188 = context_0->depth;
    uint _S189 = context_0->lobe;
    bool _S190 = context_0->surface;
    bool _S191;
    if(_S190)
    {
        _S191 = !context_0->fiber;
    }
    else
    {
        _S191 = false;
    }
    float _S192 = context_0->length;
    float _S193 = context_0->width;
    FKHit _S194 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    float3  _S195 = (fcptShadowTransmittanceIn((_S179), (4.294967296e+09f), (_S184), (_S187), (random_state_0), (_S188), (_S189), (_S191), (_S192), (_S193), (_S194), (_S194)));
    return _S181 * _S195;
}

static __device__ uint searchCDF_0(uint2  start_4, uint2  step_0, uint count_1, float u_0)
{
    uint _S196 = count_1 - 1U;
    uint low_0 = 0U;
    uint high_0 = _S196;
    for(;;)
    {
        if(low_0 < high_0)
        {
        }
        else
        {
            break;
        }
        uint _S197 = (low_0 + high_0) / 2U;
        float4  _S198 = (fcptEnvironmentCdf((start_4 + step_0 * make_uint2 (_S197))));
        bool _S199 = (_S198.x) > u_0;
        if(_S199)
        {
            high_0 = _S197;
        }
        else
        {
            uint _S200 = _S197 + 1U;
            low_0 = _S200;
        }
    }
    return low_0;
}

static __device__ float3  skyFrame_0(float3  dir_2)
{
    float3  _S201 = make_float3 (- dir_2.x, dir_2.z, dir_2.y);
    bool _S202 = ((true));
    float3  _S203 = _slang_select(_S202, _S201,dir_2);
    return _S203;
}

__device__ float shadowLength(float3  shadow_0)
{
    return length_0(shadow_0) * 0.99989998340606689f;
}

static __device__ float3  lightTransmittance_0(float3  origin_2, float3  smooth_n_0, float geometry_offset_0, float3  light_dir_0, ShadowContext * context_1, uint random_state_1, FKHit * light_0)
{
    float3  _S204 = ((((light_dir_0)) * make_float3(rnorm3df(((light_dir_0)).x, ((light_dir_0)).y, ((light_dir_0)).z))));
    bool _S205 = (dot_0(smooth_n_0, _S204)) < 0.0f;
    if(_S205)
    {
        return make_float3 (0.0f);
    }
    float3  _S206 = make_float3 (geometry_offset_0) * smooth_n_0;
    float3  _S207 = origin_2 + _S206;
    FKRay _S208 = Ray_x24init_0(_S207, _S204);
    bool _S209 = (dot_0(context_1->side, light_dir_0 + _S206)) > 0.0f;
    float _S210 = shadowLength(light_dir_0);
    float3  _S211 = context_1->extinction_behind;
    float3  _S212 = context_1->extinction_front;
    float3  _S213 = _slang_select(_S209, _S212,_S211);
    uint _S214 = context_1->fillings.x;
    uint _S215 = context_1->fillings.y;
    uint _S216 = _slang_select(_S209, _S215,_S214);
    uint _S217 = context_1->depth;
    uint _S218 = context_1->lobe;
    bool _S219 = context_1->surface;
    bool _S220;
    if(_S219)
    {
        _S220 = !context_1->fiber;
    }
    else
    {
        _S220 = false;
    }
    float _S221 = context_1->length;
    float _S222 = context_1->width;
    FKHit _S223;
    if(context_1->fiber)
    {
        _S223 = context_1->own;
    }
    else
    {
        _S223 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    }
    float3  _S224 = (fcptShadowTransmittanceIn((_S208), (_S210), (_S213), (_S216), (random_state_1), (_S217), (_S218), (_S220), (_S221), (_S222), (_S223), (*light_0)));
    return _S224;
}

__device__ float sine(float c_0)
{
    return (F32_sqrt(((F32_max((1.0f - c_0 * c_0), (0.0f))))));
}

__device__ float cosSubClamped(float sin_a_0, float cos_a_0, float sin_b_0, float cos_b_0)
{
    float _S225 = cos_a_0 * cos_b_0 + sin_a_0 * sin_b_0;
    bool _S226 = cos_a_0 > cos_b_0;
    float _S227 = _slang_select(_S226, 1.0f,_S225);
    return _S227;
}

__device__ float importance(LightNode node_0, float3  p_10, float3  normal_0)
{
    float3  _S228 = (node_0.low + node_0.high) * make_float3 (0.5f);
    float3  _S229 = node_0.high - node_0.low;
    float3  _S230 = p_10 - _S228;
    float3  _S231 = ((((_S230)) * make_float3(rnorm3df(((_S230)).x, ((_S230)).y, ((_S230)).z))));
    float _S232 = dot_0(_S230, _S230);
    float _S233 = dot_0(_S229, _S229) / 4.0f;
    float _S234 = (F32_abs((dot_0(node_0.w, _S231))));
    float _S235 = sine(node_0.cos_theta_o);
    float _S236 = (F32_sqrt(((F32_max((1.0f - _S233 / _S232), (0.0f))))));
    bool _S237 = _S232 < _S233;
    float _S238 = _slang_select(_S237, -1.0f,_S236);
    float _S239 = sine(_S238);
    float _S240 = sine(_S234);
    float _S241 = cosSubClamped(_S240, _S234, _S235, node_0.cos_theta_o);
    float _S242 = sine(_S234);
    float _S243 = _S242 * node_0.cos_theta_o - _S234 * _S235;
    bool _S244 = _S234 > (node_0.cos_theta_o);
    float _S245 = _slang_select(_S244, 0.0f,_S243);
    float _S246 = cosSubClamped(_S245, _S241, _S239, _S238);
    bool _S247 = _S246 <= 0.0f;
    if(_S247)
    {
        return 0.0f;
    }
    float _S248 = - dot_0(_S231, normal_0);
    float _S249 = node_0.phi * _S246 / (F32_max((_S232), (length_0(_S229) / 2.0f)));
    float _S250 = sine(_S248);
    float _S251 = cosSubClamped(_S250, _S248, _S239, _S238);
    bool _S252 = (dot_0(normal_0, normal_0)) == 0.0f;
    float _S253 = _slang_select(_S252, 1.0f,_S251);
    return (F32_max((_S249 * _S253), (0.0f)));
}

__device__ __forceinline__ float childShare(LightNode first_0, LightNode second_0, float3  p_11, float3  normal_1, uint child_0)
{
    float _S254 = importance(first_0, p_11, normal_1);
    float _S255 = importance(second_0, p_11, normal_1);
    float2  _S256 = make_float2 (_S254, _S255);
    float _S257 = _slang_vector_get_element(_S256, child_0) / (_S254 + _S255);
    bool _S258 = _slang_vector_get_element(_S256, child_0) > 0.0f;
    float _S259 = _slang_select(_S258, _S257,0.0f);
    return _S259;
}

__device__ float sphereDensity(float3  center_0, float radius_0, float3  p_12)
{
    float3  _S260 = center_0 - p_12;
    float _S261 = radius_0 * radius_0 / dot_0(_S260, _S260);
    bool _S262 = _S261 >= 1.0f;
    if(_S262)
    {
        return 0.07957746833562851f;
    }
    return (1.0f + (F32_sqrt((1.0f - _S261)))) / (6.28318548202514648f * _S261);
}

static __device__ float3  cross_0(float3  left_0, float3  right_0)
{
    float _S263 = left_0.y;
    float _S264 = right_0.z;
    float _S265 = left_0.z;
    float _S266 = right_0.y;
    float _S267 = right_0.x;
    float _S268 = left_0.x;
    return make_float3 (_S263 * _S264 - _S265 * _S266, _S265 * _S267 - _S268 * _S264, _S268 * _S266 - _S263 * _S267);
}

__device__ float solidAngle(float probability_0, float3  normal_2, float3  toward_0)
{
    float _S269 = dot_0(toward_0, toward_0);
    return 2.0f * probability_0 * _S269 * (F32_sqrt((_S269))) / (F32_abs((dot_0(normal_2, toward_0))));
}

static __device__ float lightPdf_0(float3  origin_3, float3  smooth_n_1, float3  start_5, uint j_0, float3  light_point_0)
{
    bool _S270 = j_0 == 4294967295U;
    if(_S270)
    {
        return 0.0f;
    }
    uint4  _S271 = (fcptLightTrail((j_0)));
    uint2  _S272 = uint2 {_S271.x, _S271.y};
    uint n_0 = 0U;
    uint2  trail_0 = _S272;
    float probability_1 = 1.0f;
    for(;;)
    {
        uint4  _S273 = (fcptLightNode((n_0)));
        if((_S273.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S274 = (fcptLightSecond((n_0)));
        uint _S275 = n_0 + 1U;
        LightNode _S276 = (fcptLightBounds((_S275)));
        LightNode _S277 = (fcptLightBounds((_S274)));
        uint _S278 = trail_0.x;
        uint _S279 = _S278 & 1U;
        float _S280 = childShare(_S276, _S277, origin_3, smooth_n_1, _S279);
        float probability_2 = probability_1 * _S280;
        bool _S281 = _S279 == 1U;
        uint _S282 = _slang_select(_S281, _S274,_S275);
        uint _S283 = trail_0.y;
        uint2  _S284 = make_uint2 ((_S278 >> 1U) | (_S283 << 31U), _S283 >> 1U);
        n_0 = _S282;
        trail_0 = _S284;
        probability_1 = probability_2;
    }
    bool _S285 = (fcptSlotLeaf((n_0), (j_0)));
    bool _S286 = !_S285;
    bool _S287;
    if(_S286)
    {
        _S287 = true;
    }
    else
    {
        LightNode _S288 = (fcptLightBounds((n_0)));
        float _S289 = importance(_S288, origin_3, smooth_n_1);
        _S287 = !(_S289 > 0.0f);
    }
    if(_S287)
    {
        _S287 = true;
    }
    else
    {
        bool _S290 = (dot_0(smooth_n_1, smooth_n_1)) > 0.0f;
        if(_S290)
        {
            _S287 = !((dot_0(smooth_n_1, light_point_0 - origin_3)) > 0.0f);
        }
        else
        {
            _S287 = false;
        }
    }
    if(_S287)
    {
        return 0.0f;
    }
    uint4  _S291 = (fcptLightNode((n_0)));
    bool _S292 = (_S291.x) == 2U;
    if(_S292)
    {
        FKLight _S293 = (fcptLight((_S291.y)));
        float _S294 = sphereDensity(_S293.position, _S293.variance, start_5);
        return probability_1 * _S294;
    }
    uint _S295 = _S291.y;
    uint _S296 = (fcptTriangleOffset((_S295)));
    Matrix<float, 3, 3>  _S297 = (fcptWorldTriangle((_S295), (_S296 + _S291.z)));
    float _S298 = solidAngle(probability_1, cross_0(_S297.rows[int(1)] - _S297.rows[int(0)], _S297.rows[int(2)] - _S297.rows[int(0)]), light_point_0 - start_5);
    return _S298;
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
    Random _S299;
    (&_S299)->state = state_0;
    (&_S299)->value = value_0;
    return _S299;
}

__device__ Random pcg(uint state_1)
{
    uint _S300 = hash(state_1);
    float value_1 = float(_S300 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S300, value_1);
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
    uint2  _S301 = (fcptEnvironmentCdfSize());
    uint2  _S302 = _S301 - make_uint2 (1U, 0U);
    float3  _S303 = skyFrame_0(dir_3);
    float2  _S304 = make_float2 ((F32_atan2((- _S303.z), (- _S303.x))) / 6.28318548202514648f + 0.5f, (F32_acos((clamp_1(_S303.y, -1.0f, 1.0f)))) / 3.14159274101257324f);
    float2  _S305 = make_float2 ((float)_S302.x, (float)_S302.y);
    float2  _S306 = _S304 * _S305;
    uint2  _S307 = make_uint2 ((uint)_S306.x, (uint)_S306.y);
    uint2  _S308 = min_0(_S307, _S302 - make_uint2 (1U));
    float4  _S309 = (fcptEnvironmentCdf((_S308)));
    float _S310 = _S309.y;
    uint _S311 = _S302.x;
    float4  _S312 = (fcptEnvironmentCdf((make_uint2 (_S311, _S308.y))));
    float _S313 = _S310 * _S312.y;
    return _S313 * float(_S311 * _S302.y) / (19.73921012878417969f * length_1(float2 {_S303.x, _S303.z}));
}

static __device__ float3  negate_0(float3  x_13)
{
    return - x_13;
}

static __device__ float sign_0(float e_1)
{
    bool _S314 = e_1 < 0.0f;
    float _S315 = _slang_select(_S314, -1.0f,0.0f);
    bool _S316 = e_1 > 0.0f;
    float _S317 = _slang_select(_S316, 1.0f,_S315);
    return _S317;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S318;
    (&_S318)->tangent = tangent_0;
    (&_S318)->alphas = alphas_0;
    return _S318;
}

__device__ float3  tangentToWorld(float3  v_0, float3  n_1)
{
    float3  a_1 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S319 = (F32_abs((dot_0(n_1, a_1)))) > 0.9999847412109375f;
    float3  a_2;
    if(_S319)
    {
        float3  _S320 = make_float3 (1.0f, 0.0f, 0.0f);
        a_2 = _S320;
    }
    else
    {
        a_2 = a_1;
    }
    float3  _S321 = cross_0(n_1, a_2);
    float3  _S322 = ((((_S321)) * make_float3(rnorm3df(((_S321)).x, ((_S321)).y, ((_S321)).z))));
    float3  _S323 = cross_0(n_1, _S322);
    return make_float3 (v_0.x) * _S322 + make_float3 (v_0.y) * n_1 + make_float3 (v_0.z) * _S323;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_0, float3  n_i_0)
{
    float _S324 = material_0.roughness;
    float _S325 = _S324 * _S324;
    bool _S326 = (material_0.anisotropy) == 0.0f;
    bool _S327;
    if(_S326)
    {
        _S327 = true;
    }
    else
    {
        _S327 = !(_S325 > 0.0f);
    }
    if(_S327)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    float3  _S328 = material_0.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_0.tangent));
    float3  _S329 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
    bool _S330 = (dot_0(_S328, _S328)) > 0.0f;
    float3  _S331 = _slang_select(_S330, _S328,_S329);
    float3  _S332 = ((((_S331)) * make_float3(rnorm3df(((_S331)).x, ((_S331)).y, ((_S331)).z))));
    float _S333 = 6.28318548202514648f * material_0.anisotropic_rotation;
    float _S334 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_0.anisotropy))))));
    float _S335 = 1.0f / _S334;
    bool _S336 = (material_0.anisotropy) < 0.0f;
    float _S337 = _slang_select(_S336, _S335,_S334);
    return AnisotropicFrame_x24init_0(_S332 * make_float3 ((F32_cos((_S333)))) + cross_0(n_i_0, _S332) * make_float3 ((F32_sin((_S333)))), make_float2 (_S325 / _S337, _S325 * _S337));
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S338;
    (&_S338)->on = on_0;
    (&_S338)->albedo = albedo_0;
    return _S338;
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
    SheenProfile _S339 = SheenProfile_x24init_0(false, 0.0f);
    float _S340 = rgb_to_greyscale(material_1.sheen);
    bool _S341 = _S340 > 0.0f;
    SheenProfile profile_0;
    if(_S341)
    {
        float _S342 = clamp_1((F32_sqrt(((F32_max((dot_0(n_i_1, v_1)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S343 = (U32_min((uint(_S342)), (22U)));
        float _S344 = (F32_sqrt((0.05000000074505806f)));
        float _S345 = (F32_sqrt((0.00999999977648258f)));
        bool _S346 = (material_1.velvet) > 0.0f;
        float _S347 = _slang_select(_S346, _S345,_S344);
        float _S348 = (clamp_1((F32_sqrt(((F32_max((material_1.sheen_roughness), (0.0f)))))), _S347, 1.0f) - _S347) / (1.0f - _S347) * 23.0f;
        uint _S349 = (U32_min((uint(_S348)), (22U)));
        uint _S350 = _S343 * 24U + _S349;
        float _S351 = _S342 - float(_S343);
        float _S352 = _S348 - float(_S349);
        if(_S346)
        {
            uint _S353 = _S350 + 24U;
            float _S354 = VELVET_ALBEDO_0[_S350] + (VELVET_ALBEDO_0[_S353] - VELVET_ALBEDO_0[_S350]) * _S351;
            uint _S355 = _S350 + 1U;
            float _S356 = VELVET_ALBEDO_0[_S355] + (VELVET_ALBEDO_0[_S353 + 1U] - VELVET_ALBEDO_0[_S355]) * _S351;
            SheenProfile _S357 = SheenProfile_x24init_0(true, _S354 + (_S356 - _S354) * _S352);
            profile_0 = _S357;
        }
        else
        {
            uint _S358 = _S350 + 24U;
            float _S359 = SHEEN_ALBEDO_0[_S350] + (SHEEN_ALBEDO_0[_S358] - SHEEN_ALBEDO_0[_S350]) * _S351;
            uint _S360 = _S350 + 1U;
            float _S361 = SHEEN_ALBEDO_0[_S360] + (SHEEN_ALBEDO_0[_S358 + 1U] - SHEEN_ALBEDO_0[_S360]) * _S351;
            SheenProfile _S362 = SheenProfile_x24init_0(true, (F32_exp((_S359 + (_S361 - _S359) * _S352))));
            profile_0 = _S362;
        }
    }
    else
    {
        profile_0 = _S339;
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
    Weights _S363;
    (&_S363)->v_dot_h = v_dot_h_0;
    (&_S363)->refracted = refracted_1;
    (&_S363)->F = F_0;
    (&_S363)->reflect_weight = reflect_weight_0;
    (&_S363)->diffuse_weight = diffuse_weight_0;
    (&_S363)->refract_weight = refract_weight_0;
    (&_S363)->p_diffuse = p_diffuse_0;
    (&_S363)->p_reflect = p_reflect_0;
    (&_S363)->p_refract = p_refract_0;
    (&_S363)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S363)->p_toon = p_toon_0;
    (&_S363)->sheen = sheen_0;
    (&_S363)->toon = toon_0;
    return _S363;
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
    float3  _S364 = make_float3 (alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z);
    float3  _S365 = ((((_S364)) * make_float3(rnorm3df(((_S364)).x, ((_S364)).y, ((_S364)).z))));
    float _S366 = _S365.x;
    float _S367 = _S365.y;
    float _S368 = _S366 * _S366 + _S367 * _S367;
    float3  _S369 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S370 = make_float3 (- _S367, _S366, 0.0f);
    float _S371 = (rsqrtf((_S368)));
    float3  _S372 = _S370 * make_float3 (_S371);
    bool _S373 = _S368 > 0.0f;
    float3  _S374 = _slang_select(_S373, _S372,_S369);
    float3  _S375 = cross_0(_S365, _S374);
    float _S376 = (F32_sqrt((U1_0)));
    float _S377 = 6.28318548202514648f * U2_0;
    float _S378 = _S376 * (F32_cos((_S377)));
    float t2_0 = _S376 * (F32_sin((_S377)));
    float _S379 = 0.5f * (1.0f + _S365.z);
    float t2_1 = (1.0f - _S379) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S378 * _S378)))))) + _S379 * t2_0;
    float3  _S380 = make_float3 (_S378) * _S374 + make_float3 (t2_1) * _S375;
    float _S381 = unshared_0(_S378);
    float _S382 = unshared_0(_S378);
    float3  _S383 = _S380 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S381 * _S382 - t2_1 * t2_1))))))) * _S365;
    float3  _S384 = make_float3 (alpha_0 * _S383.x, alpha_0 * _S383.y, (F32_max((0.0f), (_S383.z))));
    float3  _S385 = ((((_S384)) * make_float3(rnorm3df(((_S384)).x, ((_S384)).y, ((_S384)).z))));
    return _S385;
}

__device__ float3  worldToTangent(float3  v_2, float3  n_3)
{
    float3  a_3 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S386 = (F32_abs((dot_0(n_3, a_3)))) > 0.9999847412109375f;
    float3  a_4;
    if(_S386)
    {
        float3  _S387 = make_float3 (1.0f, 0.0f, 0.0f);
        a_4 = _S387;
    }
    else
    {
        a_4 = a_3;
    }
    float3  _S388 = cross_0(n_3, a_4);
    float3  _S389 = ((((_S388)) * make_float3(rnorm3df(((_S388)).x, ((_S388)).y, ((_S388)).z))));
    float3  _S390 = cross_0(n_3, _S389);
    return make_float3 (dot_0(v_2, _S389), dot_0(v_2, n_3), dot_0(v_2, _S390));
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_3, float3  n_i_2, float alpha_1, AnisotropicFrame frame_0, uint * random_state_2)
{
    Random _S391 = pcg(*random_state_2);
    Random _S392 = pcg(_S391.state);
    *random_state_2 = _S392.state;
    float _S393 = frame_0.alphas.x;
    bool _S394 = _S393 > 0.0f;
    if(_S394)
    {
        float3  _S395 = anisotropicLocal(v_3, frame_0.tangent, n_i_2);
        float _S396 = frame_0.alphas.y;
        float3  _S397 = make_float3 (_S393 * _S395.x, _S396 * _S395.y, _S395.z);
        float3  _S398 = ((((_S397)) * make_float3(rnorm3df(((_S397)).x, ((_S397)).y, ((_S397)).z))));
        float3  _S399 = sampleGGXVNDF(_S398, 1.0f, _S391.value, _S392.value);
        float3  _S400 = make_float3 (_S393 * _S399.x, _S396 * _S399.y, _S399.z);
        float3  _S401 = ((((_S400)) * make_float3(rnorm3df(((_S400)).x, ((_S400)).y, ((_S400)).z))));
        return make_float3 (_S401.x) * frame_0.tangent + make_float3 (_S401.y) * cross_0(n_i_2, frame_0.tangent) + make_float3 (_S401.z) * n_i_2;
    }
    float3  _S402 = worldToTangent(v_3, n_i_2);
    float3  _S403 = sampleGGXVNDF(float3 {_S402.x, _S402.z, _S402.y}, alpha_1, _S391.value, _S392.value);
    float3  _S404 = float3 {_S403.x, _S403.z, _S403.y};
    float3  _S405 = tangentToWorld(_S404, n_i_2);
    return _S405;
}

__device__ __forceinline__ float3  sampledHalf(float3  v_4, float3  n_i_3, float alpha_2, AnisotropicFrame frame_1, uint random_state_3)
{
    uint state_2 = random_state_3;
    float3  _S406 = sampleHalfVector(v_4, n_i_3, alpha_2, frame_1, &state_2);
    return _S406;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_0, float3  out_dir_0, float3  n_4, float eta_i_0, float eta_o_0)
{
    float3  _S407 = negate_0(in_dir_0);
    float3  _S408 = negate_0(make_float3 (eta_i_0) * _S407 + make_float3 (eta_o_0) * out_dir_0);
    float3  _S409 = ((((_S408)) * make_float3(rnorm3df(((_S408)).x, ((_S408)).y, ((_S408)).z))));
    float _S410 = sign_0(dot_0(n_4, _S407));
    float _S411 = sign_0(dot_0(_S408, n_4 * make_float3 (_S410)));
    return _S409 * make_float3 (_S411);
}

__device__ __forceinline__ float3  reflectedHalf(float3  in_dir_1, float3  out_dir_1)
{
    float3  _S412 = negate_0(in_dir_1);
    float3  _S413 = _S412 + out_dir_1;
    float3  _S414 = ((((_S413)) * make_float3(rnorm3df(((_S413)).x, ((_S413)).y, ((_S413)).z))));
    return _S414;
}

static __device__ float3  refract_0(float3  i_5, float3  n_5, float eta_0)
{
    float _S415 = dot_0(n_5, i_5);
    float _S416 = 1.0f - eta_0 * eta_0 * (1.0f - _S415 * _S415);
    if(_S416 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_5 - make_float3 (eta_0 * _S415 + (F32_sqrt((_S416)))) * n_5;
}

__device__ float fresnel(float cos_theta_0, float eta_i_1, float eta_o_1)
{
    float _S417 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S418 = eta_i_1 / eta_o_1 * _S417;
    bool _S419 = _S418 < 1.0f;
    float kr_0;
    if(_S419)
    {
        float _S420 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S418 * _S418))))));
        bool _S421 = eta_i_1 == eta_o_1;
        float _S422 = _slang_select(_S421, cos_theta_0,_S420);
        float _S423 = eta_o_1 * cos_theta_0;
        float _S424 = eta_i_1 * _S422;
        float _S425 = (_S423 - _S424) / (_S423 + _S424);
        float _S426 = eta_i_1 * cos_theta_0;
        float _S427 = eta_o_1 * _S422;
        float _S428 = (_S426 - _S427) / (_S426 + _S427);
        float _S429 = (_S425 * _S425 + _S428 * _S428) / 2.0f;
        kr_0 = _S429;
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
    float _S430 = alpha_3 * alpha_3;
    float _S431 = 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S430 + (1.0f - _S430) * n_dot_x_0 * n_dot_x_0))));
    bool _S432 = alpha_3 > 0.0f;
    float _S433 = _slang_select(_S432, _S431,1.0f);
    return _S433;
}

__device__ float anisotropicG1(float3  w_1, float2  alphas_1)
{
    float _S434 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S434 / (_S434 + length_0(make_float3 (alphas_1.x * w_1.x, alphas_1.y * w_1.y, _S434)));
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_2, float3  v_5, float3  n_i_4, float3  ggx_n_0, AnisotropicFrame frame_2, SheenProfile sheen_profile_0, BSDFMaterial material_2, float eta_i_2, float eta_o_2)
{
    float _S435 = dot_0(ggx_n_0, v_5);
    float _S436 = eta_i_2 / eta_o_2;
    float3  _S437 = refract_0(in_dir_2, ggx_n_0, _S436);
    float3  _S438 = ((((_S437)) * make_float3(rnorm3df(((_S437)).x, ((_S437)).y, ((_S437)).z))));
    float _S439 = (F32_min(((F32_sqrt((material_2.specular_level))) * (F32_abs((eta_i_2 - eta_o_2))) / (eta_i_2 + eta_o_2)), (0.9999847412109375f)));
    float _S440 = _S439 * _S439;
    float _S441 = (1.0f + _S439) / (1.0f - _S439);
    float _S442 = (F32_abs((_S435)));
    bool _S443 = eta_i_2 > eta_o_2;
    float _S444 = _slang_select(_S443, _S441,1.0f);
    float _S445 = _slang_select(_S443, 1.0f,_S441);
    float _S446 = fresnel(_S442, _S444, _S445);
    bool _S447 = (eta_i_2 * eta_i_2 * (1.0f - _S435 * _S435)) >= (eta_o_2 * eta_o_2);
    float3  _S448 = material_2.specular_tint * make_float3 (_S440);
    float3  _S449 = _S448 + (make_float3 (1.0f) - _S448) * make_float3 (_S446 - _S440) / make_float3 (1.0f - _S440);
    float3  _S450 = make_float3 (1.0f);
    float3  _S451 = _slang_select(_S447, _S450,_S449);
    float3  _S452 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  scale_1;
    if(sheen_profile_0.on)
    {
        float _S453 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S454 = make_float3 (1.0f) - material_2.sheen * make_float3 (_S453);
        float _S455 = rgb_to_greyscale(material_2.sheen);
        float _S456 = _S455 * _S453;
        float3  _S457 = material_2.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S456;
        sheen_1 = _S457;
        scale_1 = _S454;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S452;
        scale_1 = _S450;
    }
    float _S458 = (F32_abs((material_2.toon.x)));
    bool _S459 = _S458 > 0.0f;
    float toon_component_0;
    float3  toon_1;
    if(_S459)
    {
        float _S460 = (F32_min((_S458), (1.0f)));
        float3  scale_2 = scale_1 * make_float3 (1.0f - _S460);
        float _S461 = rgb_to_greyscale(material_2.albedo);
        float _S462 = _S460 * _S461;
        float3  _S463 = make_float3 (_S460) * material_2.albedo;
        toon_component_0 = _S462;
        toon_1 = _S463;
        scale_1 = scale_2;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S452;
    }
    bool _S464 = (material_2.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S464)
    {
        float _S465 = frame_2.alphas.x;
        float _S466 = (F32_sqrt(((F32_min((_S465), (frame_2.alphas.y))))));
        bool _S467 = _S465 > 0.0f;
        float _S468 = _slang_select(_S467, _S466,material_2.roughness);
        float _S469 = _S468 * _S468;
        float _S470 = (F32_pow((_S469), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S469) / (1.0f + 1.28094995021820068f * _S469);
        bool _S471 = _S469 > 0.0f;
        float _S472 = _slang_select(_S471, _S470,0.0f);
        float _S473 = clamp_1(dot_0(n_i_4, v_5), 0.0f, 1.0f);
        float _S474 = _S469 * _S468;
        float _S475 = (F32_min((1.00064504146575928f - _S468 * (0.00375499995425344f + _S473 * (-0.04133399948477745f + _S473 * (-0.90938502550125122f + _S473 * 0.35275399684906006f))) - _S469 * (0.27602800726890564f + _S473 * (1.27023398876190186f + _S473 * 0.04740000143647194f)) - _S474 * (0.31452900171279907f - _S473 * 0.34830701351165771f) + _S474 * _S468 * 0.27229699492454529f), (1.0f)));
        float3  _S476 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - material_2.albedo * make_float3 (_S472)), make_float3 (1.0f / (F32_max((_S475), (0.0000152587890625f)))));
        rebounce_0 = _S476;
    }
    else
    {
        rebounce_0 = _S450;
    }
    float3  _S477 = mix_0(_S451, material_2.albedo * rebounce_0, material_2.metallic);
    float3  F_1 = _S477 * scale_1;
    float _S478 = rgb_to_greyscale(F_1);
    float3  _S479 = reflect_0(in_dir_2, ggx_n_0);
    float _S480 = material_2.roughness;
    float _S481 = smithG1(_S480 * _S480, (F32_max((dot_0(n_i_4, _S479)), (0.0f))));
    bool _S482 = (frame_2.alphas.x) > 0.0f;
    float G1_l_0;
    if(_S482)
    {
        float3  _S483 = anisotropicLocal(_S479, frame_2.tangent, n_i_4);
        float _S484 = anisotropicG1(_S483, frame_2.alphas);
        G1_l_0 = _S484;
    }
    else
    {
        G1_l_0 = _S481;
    }
    float _S485 = 1.0f - material_2.metallic;
    float3  _S486 = make_float3 ((1.0f - material_2.transmission) * _S485) * (make_float3 (1.0f) - _S451 * make_float3 (G1_l_0)) * scale_1;
    float3  _S487 = make_float3 (material_2.transmission * _S485) * (make_float3 (1.0f) - _S451) * scale_1;
    float _S488 = (F32_max((_S478), (0.0f)));
    float _S489 = rgb_to_greyscale(_S486);
    float _S490 = (F32_max((_S489), (0.0f)));
    float _S491 = rgb_to_greyscale(_S487);
    float _S492 = sign_0(length_0(_S438));
    float _S493 = (F32_max((_S491 * _S492), (0.0f)));
    float _S494 = _S488 + _S490 + _S493 + toon_component_0;
    float _S495 = (F32_min((sheen_component_0), (1.0f)));
    bool _S496 = sheen_component_0 > 0.0f;
    bool _S497;
    if(_S496)
    {
        _S497 = !(_S494 > 0.0f);
    }
    else
    {
        _S497 = false;
    }
    float _S498 = _slang_select(_S497, 1.0f,_S495);
    float _S499 = (1.0f - _S498) / (F32_max((_S494), (0.0000152587890625f)));
    float _S500 = _S490 * _S499;
    float _S501 = _S488 * _S499;
    float _S502 = _S493 * _S499;
    return Weights_x24init_0(_S435, _S438, F_1, 1.0f, _S486, _S487, _S500, _S501, _S502, _S498, toon_component_0 * _S499, sheen_1, toon_1);
}

__device__ float translucentShare(BSDFMaterial material_3)
{
    float _S503 = rgb_to_greyscale(material_3.translucent);
    float _S504 = rgb_to_greyscale(material_3.albedo);
    float _S505 = _S503 / (_S504 + _S503);
    bool _S506 = _S503 > 0.0f;
    float _S507 = _slang_select(_S506, _S505,0.0f);
    return _S507;
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_4, Weights w_2)
{
    float _S508 = translucentShare(material_4);
    float _S509 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S510 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S511 = 1.0f - _S508;
    bool _S512 = n_i_dot_l_0 < 0.0f;
    float _S513 = _slang_select(_S512, _S508,_S511);
    float _S514 = _S510 * _S513;
    bool _S515 = _S508 > 0.0f;
    float _S516 = _slang_select(_S515, _S514,_S509);
    bool _S517 = n_i_dot_v_0 > 0.0f;
    float _S518 = _slang_select(_S517, _S516,0.0f);
    return _S518;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_0, float3  n_i_5, BSDFMaterial material_5, Weights w_3)
{
    float _S519 = translucentShare(material_5);
    bool _S520 = (dot_0(n_i_5, l_0)) < 0.0f;
    float3  _S521 = _slang_select(_S520, material_5.translucent,material_5.albedo);
    float _S522 = 1.0f - _S519;
    float _S523 = _slang_select(_S520, _S519,_S522);
    float3  _S524 = _S521 / make_float3 (_S523);
    bool _S525 = _S519 > 0.0f;
    float3  _S526 = _slang_select(_S525, _S524,material_5.albedo);
    return w_3.diffuse_weight * _S526 / make_float3 (w_3.p_diffuse);
}

__device__ float trowbridgeReitz(float alpha_4, float n_dot_h_0)
{
    float _S527 = alpha_4 * alpha_4;
    float _S528 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S527 * n_dot_h_0 * n_dot_h_0;
    return _S527 / (F32_max((3.14159274101257324f * _S528 * _S528), (1.17549435082228751e-38f)));
}

__device__ float anisotropicD(float3  h_0, float2  alphas_2)
{
    float _S529 = alphas_2.x;
    float _S530 = h_0.x / _S529;
    float _S531 = alphas_2.y;
    float _S532 = h_0.y / _S531;
    float _S533 = h_0.z;
    float _S534 = _S530 * _S530 + _S532 * _S532 + _S533 * _S533;
    return 1.0f / (F32_max((3.14159274101257324f * _S529 * _S531 * _S534 * _S534), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_6, float3  h_1, float3  n_i_6, float n_i_dot_v_1, float alpha_5, AnisotropicFrame frame_3, float v_dot_h_1)
{
    float _S535 = dot_0(n_i_6, h_1);
    float _S536 = smithG1(alpha_5, n_i_dot_v_1);
    float _S537 = _S536 * v_dot_h_1;
    float _S538 = trowbridgeReitz(alpha_5, _S535);
    float _S539 = _S537 * _S538 / n_i_dot_v_1;
    bool _S540 = alpha_5 > 0.0f;
    bool _S541;
    if(_S540)
    {
        _S541 = v_dot_h_1 > 0.0f;
    }
    else
    {
        _S541 = false;
    }
    if(_S541)
    {
        _S541 = _S535 > 0.0f;
    }
    else
    {
        _S541 = false;
    }
    if(_S541)
    {
        _S541 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S541 = false;
    }
    float _S542 = _slang_select(_S541, _S539,0.0f);
    bool _S543 = (frame_3.alphas.x) > 0.0f;
    float pdf_h_0;
    if(_S543)
    {
        float3  _S544 = anisotropicLocal(v_6, frame_3.tangent, n_i_6);
        float _S545 = anisotropicG1(_S544, frame_3.alphas);
        float3  _S546 = anisotropicLocal(h_1, frame_3.tangent, n_i_6);
        float _S547 = anisotropicD(_S546, frame_3.alphas);
        float _S548 = _S545 * _S547;
        float _S549 = _S548 * v_dot_h_1 / n_i_dot_v_1;
        bool _S550 = v_dot_h_1 > 0.0f;
        if(_S550)
        {
            _S541 = _S535 > 0.0f;
        }
        else
        {
            _S541 = false;
        }
        if(_S541)
        {
            _S541 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S541 = false;
        }
        float _S551 = _slang_select(_S541, _S549,0.0f);
        pdf_h_0 = _S551;
    }
    else
    {
        pdf_h_0 = _S542;
    }
    return pdf_h_0;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_1, Weights w_4, float eta_i_3, float eta_o_3)
{
    float _S552 = eta_i_3 * w_4.v_dot_h + eta_o_3 * l_dot_h_0;
    float _S553 = w_4.p_refract * pdf_h_1 * eta_o_3 * eta_o_3 * (F32_abs((l_dot_h_0))) / (_S552 * _S552);
    bool _S554 = eta_i_3 != eta_o_3;
    bool _S555;
    if(_S554)
    {
        _S555 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S555 = false;
    }
    float _S556 = _slang_select(_S555, _S553,0.0f);
    return _S556;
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
    float _S557 = - dot_0(n_i_7, l_1);
    float _S558 = smithG1(alpha_6, (F32_max((_S557), (0.0f))));
    bool _S559 = (frame_4.alphas.x) > 0.0f;
    float G1_l_1;
    if(_S559)
    {
        float3  _S560 = negate_0(n_i_7);
        float3  _S561 = anisotropicLocal(l_1, frame_4.tangent, _S560);
        float _S562 = anisotropicG1(_S561, frame_4.alphas);
        G1_l_1 = _S562;
    }
    else
    {
        G1_l_1 = _S558;
    }
    bool _S563 = (material_6.ior) == 1.0f;
    float _S564 = _slang_select(_S563, 1.0f,G1_l_1);
    return w_5.refract_weight * make_float3 (_S564) * sqrt_0(material_6.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_6)
{
    float _S565 = w_6.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S566 = n_i_dot_l_1 > 0.0f;
    bool _S567;
    if(_S566)
    {
        _S567 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S567 = false;
    }
    float _S568 = _slang_select(_S567, _S565,0.0f);
    return _S568;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_7, float3  n_i_8, BSDFMaterial material_7, Weights w_7)
{
    float3  _S569 = l_2 + v_7;
    float3  _S570 = ((((_S569)) * make_float3(rnorm3df(((_S569)).x, ((_S569)).y, ((_S569)).z))));
    float _S571 = dot_0(n_i_8, _S570);
    float _S572 = (F32_max((dot_0(n_i_8, l_2)), (0.0f)));
    float _S573 = (F32_max((dot_0(n_i_8, v_7)), (0.0f)));
    float _S574 = 1.0f / (F32_max((material_7.sheen_roughness), (0.05000000074505806f)));
    float _S575 = 1.0f - _S571 * _S571;
    float _S576 = (2.0f + _S574) * (F32_pow(((F32_max((_S575), (0.0f)))), (0.5f * _S574))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S572 + _S573 - _S572 * _S573)), (0.0000152587890625f)));
    bool _S577 = (material_7.velvet) > 0.0f;
    float f_1;
    if(_S577)
    {
        float _S578 = (F32_max((material_7.sheen_roughness), (0.00999999977648258f)));
        float _S579 = _S578 * _S578;
        float _S580 = (F32_max((_S575), (0.0000152587890625f)));
        float _S581 = (F32_exp((- _S571 * _S571 / (_S580 * _S579)))) / (3.14159274101257324f * _S579 * _S580 * _S580) * (F32_min((1.0f), (2.0f * _S571 * (F32_min((_S572), (_S573))) / (F32_max(((F32_abs((dot_0(_S570, v_7))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S572 * _S573), (0.0000152587890625f)));
        f_1 = _S581;
    }
    else
    {
        f_1 = _S576;
    }
    return w_7.sheen * make_float3 (f_1 * _S572 * 2.0f * 3.14159274101257324f / w_7.p_sheen_velvet);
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
    float _S582 = (F32_max((1.0f - (t_13 - a_5) / (F32_max((s_0), (0.0000152587890625f)))), (0.0f)));
    bool _S583 = t_13 < a_5;
    float _S584 = _slang_select(_S583, 1.0f,_S582);
    return _S584;
}

__device__ __forceinline__ float toonIntegral(float t_14, float a_6, float s_1, bool glossy_0)
{
    float _S585 = (F32_min((t_14), (a_6)));
    float _S586 = (F32_sin((_S585)));
    float _S587 = _S586 * _S586 / 2.0f;
    float _S588 = 1.0f - (F32_cos((_S585)));
    float _S589 = _slang_select(glossy_0, _S588,_S587);
    bool _S590 = t_14 > a_6;
    bool _S591;
    if(_S590)
    {
        _S591 = s_1 > 0.0f;
    }
    else
    {
        _S591 = false;
    }
    float integral_0;
    if(_S591)
    {
        if(glossy_0)
        {
            float _S592 = (F32_cos((a_6)));
            float _S593 = (F32_cos((t_14)));
            integral_0 = (1.0f + a_6 / s_1) * (_S592 - _S593) - ((F32_sin((t_14))) - t_14 * _S593 - ((F32_sin((a_6))) - a_6 * _S592)) / s_1;
        }
        else
        {
            float _S594 = 2.0f * a_6;
            float _S595 = (F32_cos((_S594)));
            float _S596 = 2.0f * t_14;
            float _S597 = (F32_cos((_S596)));
            integral_0 = (1.0f + a_6 / s_1) * (_S595 - _S597) / 4.0f - ((F32_sin((_S596))) / 8.0f - t_14 * _S597 / 4.0f - ((F32_sin((_S594))) / 8.0f - a_6 * _S595 / 4.0f)) / s_1;
        }
        float integral_1 = _S589 + integral_0;
        integral_0 = integral_1;
    }
    else
    {
        integral_0 = _S589;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_7, float s_2, float b_1, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S598;
    (&_S598)->glossy = glossy_1;
    (&_S598)->a = a_7;
    (&_S598)->s = s_2;
    (&_S598)->b = b_1;
    (&_S598)->norm = norm_0;
    (&_S598)->view = view_0;
    (&_S598)->axis = axis_0;
    return _S598;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_8, float3  n_i_9, BSDFMaterial material_8)
{
    float _S599 = material_8.toon.x;
    bool _S600 = _S599 < 0.0f;
    float _S601 = clamp_1(material_8.toon.y / _S599, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S602 = clamp_1(material_8.toon.z / _S599, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S603 = (F32_min((_S601 + _S602), (1.57079637050628662f)));
    float _S604 = dot_0(n_i_9, v_8);
    float _S605 = toonP((F32_acos(((F32_min((_S604), (1.0f)))))), _S601, _S602);
    float3  _S606 = make_float3 (2.0f * _S604) * n_i_9 - v_8;
    float3  _S607 = ((((_S606)) * make_float3(rnorm3df(((_S606)).x, ((_S606)).y, ((_S606)).z))));
    float3  _S608 = _slang_select(_S600, _S607,n_i_9);
    float _S609 = toonIntegral(_S603, _S601, _S602, _S600);
    return ToonProfile_x24init_0(_S600, _S601, _S602, _S603, 6.28318548202514648f * _S609, _S605, _S608);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_10, ToonProfile profile_1, Weights w_8)
{
    float _S610 = dot_0(n_i_10, l_3);
    float _S611 = dot_0(l_3, profile_1.axis);
    float _S612 = _slang_select(profile_1.glossy, _S611,_S610);
    float _S613 = (F32_acos((clamp_1(_S612, -1.0f, 1.0f))));
    float _S614 = toonP(_S613, profile_1.a, profile_1.s);
    float _S615 = w_8.p_toon * _S614;
    float _S616 = _slang_select(profile_1.glossy, 1.0f,_S610);
    float _S617 = _S615 * _S616 / profile_1.norm;
    bool _S618;
    if(profile_1.glossy)
    {
        _S618 = true;
    }
    else
    {
        _S618 = _S610 > 0.0f;
    }
    float _S619 = _slang_select(_S618, _S617,0.0f);
    return _S619;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_11, ToonProfile profile_2, Weights w_9)
{
    float _S620 = (F32_max((dot_0(n_i_11, l_4)), (0.0f)));
    float _S621 = _slang_select(profile_2.glossy, _S620,profile_2.view);
    return w_9.toon * make_float3 (_S621) / make_float3 (w_9.p_toon);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_2, Weights w_10)
{
    float _S622 = w_10.p_reflect * pdf_h_2 / (4.0f * w_10.v_dot_h);
    bool _S623 = pdf_h_2 > 0.0f;
    float _S624 = _slang_select(_S623, _S622,0.0f);
    return _S624;
}

__device__ __forceinline__ float3  reflectBSDF(float3  l_5, float3  n_i_12, float alpha_7, AnisotropicFrame frame_5, Weights w_11)
{
    float _S625 = dot_0(n_i_12, l_5);
    float _S626 = smithG1(alpha_7, (F32_max((_S625), (0.0f))));
    bool _S627 = (frame_5.alphas.x) > 0.0f;
    float G1_l_2;
    if(_S627)
    {
        float3  _S628 = anisotropicLocal(l_5, frame_5.tangent, n_i_12);
        float _S629 = anisotropicG1(_S628, frame_5.alphas);
        G1_l_2 = _S629;
    }
    else
    {
        G1_l_2 = _S626;
    }
    return make_float3 (w_11.reflect_weight * G1_l_2) * w_11.F / make_float3 (w_11.p_reflect);
}

__device__ __forceinline__ float3  BSDF(float3  in_dir_3, float3  out_dir_2, float3  n_7, BSDFMaterial material_9, float eta_i_4, float eta_o_4, bool refracted_2, uint random_state_4, FixedArray<float3 , 5>  * throughputs_0, FixedArray<float, 5>  * pdfs_0)
{
    float3  ggx_n_1;
    float3  _S630 = negate_0(in_dir_3);
    float _S631 = dot_0(n_7, _S630);
    float _S632 = sign_0(_S631);
    float3  _S633 = n_7 * make_float3 (_S632);
    float _S634 = dot_0(_S633, out_dir_2);
    float _S635 = material_9.roughness;
    float _S636 = _S635 * _S635;
    AnisotropicFrame _S637 = anisotropicFrame(material_9, _S633);
    SheenProfile _S638 = sheenProfile(_S630, _S633, material_9);
    float _S639 = rgb_to_greyscale(material_9.translucent);
    bool _S640 = _S639 > 0.0f;
    bool _S641 = (dot_0(n_7, out_dir_2) * _S631) < 0.0f;
    bool _S642 = (F32_abs((material_9.toon.x))) > 0.0f;
    uint _S643;
    if(_S642)
    {
        _S643 = 5U;
    }
    else
    {
        _S643 = 4U;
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
        float3  _S644 = make_float3 (0.0f);
        (*throughputs_0)[i_9] = _S644;
        (*pdfs_0)[i_9] = 0.0f;
        uint i_10 = i_9 + 1U;
        i_9 = i_10;
    }
    float3  _S645 = make_float3 (0.0f);
    Weights _S646 = Weights_x24init_0(0.0f, _S645, _S645, 0.0f, _S645, _S645, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, _S645, _S645);
    uint half_of_0 = 4294967295U;
    Weights w_12 = _S646;
    float3  ggx_n_2 = _S645;
    i_9 = 0U;
    for(;;)
    {
        if(i_9 < _S643)
        {
        }
        else
        {
            break;
        }
        uint _S647;
        if(i_9 == 3U)
        {
            _S647 = 4U;
        }
        else
        {
            if(i_9 == 4U)
            {
                _S647 = 6U;
            }
            else
            {
                _S647 = i_9;
            }
        }
        bool _S648 = _S647 == 0U;
        bool _S649;
        if(_S648)
        {
            _S649 = _S640;
        }
        else
        {
            _S649 = false;
        }
        bool _S650;
        if(_S649)
        {
            _S650 = _S641;
        }
        else
        {
            _S650 = _S647 == 1U;
        }
        bool _S651 = _S650 != refracted_2;
        if(_S651)
        {
            ggx_n_1 = ggx_n_2;
            uint i_11 = i_9 + 1U;
            ggx_n_2 = ggx_n_1;
            i_9 = i_11;
            continue;
        }
        uint _S652;
        if(_S647 == 6U)
        {
            _S652 = 0U;
        }
        else
        {
            if(_S647 == 4U)
            {
                _S652 = 2U;
            }
            else
            {
                _S652 = _S647;
            }
        }
        bool _S653 = _S652 != half_of_0;
        uint half_of_1;
        Weights w_13;
        if(_S653)
        {
            bool _S654 = _S652 == 0U;
            if(_S654)
            {
                float3  _S655 = sampledHalf(_S630, _S633, _S636, _S637, random_state_4);
                ggx_n_1 = _S655;
            }
            else
            {
                bool _S656 = _S652 == 1U;
                if(_S656)
                {
                    float3  _S657 = refractedHalf(in_dir_3, out_dir_2, n_7, eta_i_4, eta_o_4);
                    ggx_n_1 = _S657;
                }
                else
                {
                    float3  _S658 = reflectedHalf(in_dir_3, out_dir_2);
                    ggx_n_1 = _S658;
                }
            }
            Weights _S659 = lobeWeights(in_dir_3, _S630, _S633, ggx_n_1, _S637, _S638, material_9, eta_i_4, eta_o_4);
            w_13 = _S659;
            half_of_1 = _S652;
        }
        else
        {
            w_13 = w_12;
            ggx_n_1 = ggx_n_2;
            half_of_1 = half_of_0;
        }
        switch(_S647)
        {
        case 0U:
            {
                float _S660 = diffusePDF(_S634, (F32_abs((_S631))), material_9, w_13);
                (*pdfs_0)[int(0)] = _S660;
                float3  _S661 = diffuseBSDF(out_dir_2, _S633, material_9, w_13);
                (*throughputs_0)[int(0)] = _S661;
                break;
            }
        case 1U:
            {
                float _S662 = dot_0(out_dir_2, ggx_n_1);
                float _S663 = vndfPDF(_S630, ggx_n_1, _S633, (F32_abs((_S631))), _S636, _S637, w_13.v_dot_h);
                float _S664 = refractPDF(_S662, _S663, w_13, eta_i_4, eta_o_4);
                (*pdfs_0)[int(1)] = _S664;
                float3  _S665 = refractBSDF(out_dir_2, _S633, _S636, _S637, material_9, w_13);
                (*throughputs_0)[int(1)] = _S665;
                break;
            }
        case 4U:
            {
                float _S666 = sheenVelvetPDF(_S634, (F32_abs((_S631))), w_13);
                (*pdfs_0)[int(3)] = _S666;
                float3  _S667 = sheenVelvetBSDF(out_dir_2, _S630, _S633, material_9, w_13);
                (*throughputs_0)[int(3)] = _S667;
                break;
            }
        case 6U:
            {
                ToonProfile _S668 = toonProfile(_S630, _S633, material_9);
                float _S669 = toonPDF(out_dir_2, _S633, _S668, w_13);
                (*pdfs_0)[int(4)] = _S669;
                float3  _S670 = toonBSDF(out_dir_2, _S633, _S668, w_13);
                (*throughputs_0)[int(4)] = _S670;
                break;
            }
        default:
            {
                float _S671 = vndfPDF(_S630, ggx_n_1, _S633, (F32_abs((_S631))), _S636, _S637, w_13.v_dot_h);
                float _S672 = reflectPDF(_S671, w_13);
                (*pdfs_0)[int(2)] = _S672;
                float3  _S673 = reflectBSDF(out_dir_2, _S633, _S636, _S637, w_13);
                (*throughputs_0)[int(2)] = _S673;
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
    ggx_n_1 = _S645;
    for(;;)
    {
        if(i_9 < 5U)
        {
        }
        else
        {
            break;
        }
        bool _S674 = ((*pdfs_0)[i_9]) > 0.0f;
        if(_S674)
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
    bool _S675 = wrongSide_0(is_inside_2, false, dir_4, surface_1->geometry_n);
    float3  _S676 = BSDF(in_dir_4, dir_4, surface_1->smooth_n, surface_1->material, eta_1.x, eta_1.y, _S675, random_state_5, terms_0, pdfs_1);
    float3  _S677 = make_float3 (0.0f);
    uint i_13 = 0U;
    float3  f_3 = _S677;
    for(;;)
    {
        if(i_13 < 5U)
        {
        }
        else
        {
            break;
        }
        bool _S678 = ((*pdfs_1)[i_13]) > 0.0f;
        if(_S678)
        {
            float3  _S679 = (*terms_0)[i_13] * make_float3 ((*pdfs_1)[i_13]) / make_float3 ((*pdfs_1)[i_13] + pdf_0);
            (*terms_0)[i_13] = _S679;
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
    FKSurface _S680 = surface_2;
    FixedArray<float3 , 5>  terms_1;
    FixedArray<float, 5>  pdfs_2;
    float3  _S681 = skyLobes_0(in_dir_5, dir_5, &_S680, eta_2, is_inside_3, pdf_1, random_state_6, &terms_1, &pdfs_2);
    return _S681;
}

static __device__ SkySample SkySample_x24init_0(float3  dir_6, float3  radiance_0, float3  color_0, uint random_state_7)
{
    SkySample _S682;
    (&_S682)->dir = dir_6;
    (&_S682)->radiance = radiance_0;
    (&_S682)->color = color_0;
    (&_S682)->random_state = random_state_7;
    return _S682;
}

static __device__ __forceinline__ SkySample sampleSky_0(FKRay * ray_0, FKSurface * surface_3, float2  eta_3, bool is_inside_4, uint init_random_state_0, uint lobe_state_0, ShadowContext * context_2)
{
    uint2  _S683 = (fcptEnvironmentCdfSize());
    uint2  _S684 = make_uint2 (1U, 0U);
    uint2  _S685 = _S683 - _S684;
    Random _S686 = pcg(init_random_state_0);
    Random _S687 = pcg(_S686.state);
    Random _S688 = pcg(_S687.state);
    Random _S689 = pcg(_S688.state);
    uint _S690 = _S685.x;
    uint _S691 = searchCDF_0(make_uint2 (_S690, 0U), make_uint2 (0U, 1U), _S685.y, _S686.value);
    uint _S692 = searchCDF_0(make_uint2 (0U, _S691), _S684, _S690, _S687.value);
    float2  _S693 = make_float2 ((float)_S685.x, (float)_S685.y);
    float2  _S694 = (make_float2 (float(_S692), float(_S691)) + make_float2 (_S688.value, _S689.value)) / _S693 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S695 = _S694.y;
    float _S696 = (F32_sin((_S695)));
    float _S697 = _S694.x;
    float3  _S698 = skyFrame_0(make_float3 (_S696 * (F32_cos((_S697))), (F32_cos((_S695))), _S696 * (F32_sin((_S697)))));
    float _S699 = environmentPdf_0(_S698);
    float3  _S700 = skyBSDF(ray_0->unit_direction, _S698, *surface_3, eta_3, is_inside_4, _S699, lobe_state_0);
    bool _S701 = !(_S699 > 0.0f);
    bool _S702;
    if(_S701)
    {
        _S702 = true;
    }
    else
    {
        _S702 = all_1(_S700 == make_float3 (0.0f));
    }
    if(_S702)
    {
        float3  _S703 = make_float3 (0.0f);
        return SkySample_x24init_0(_S698, _S703, _S703, _S689.state);
    }
    float3  _S704 = skyRadiance_0(ray_0->origin, surface_3, is_inside_4, _S698, context_2, _S689.state);
    return SkySample_x24init_0(_S698, _S704, _S700 * _S704, _S689.state);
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

static __device__ float3  hairLight_0(FKSurface * surface_4, float3  in_dir_6, TreeSample * light_1, bool competing_0)
{
    SampleBSDF _S705 = (fcptConnectHair((surface_4->hair), ((&surface_4->material)->albedo), ((&surface_4->material)->specular_tint), (in_dir_6), (light_1->dir)));
    float3  _S706 = _S705.throughput * make_float3 (_S705.pdf);
    float _S707 = light_1->density;
    float _S708 = 1.0f + _S705.pdf * _S705.pdf / (light_1->density * light_1->density);
    bool _S709;
    if(competing_0)
    {
        _S709 = _S707 > 0.0f;
    }
    else
    {
        _S709 = false;
    }
    float _S710 = _slang_select(_S709, _S708,1.0f);
    return _S706 / make_float3 (_S710) * light_1->radiance;
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_7, float3  radiance_1, float density_0, uint random_state_8)
{
    TreeSample _S711;
    (&_S711)->dir = dir_7;
    (&_S711)->radiance = radiance_1;
    (&_S711)->density = density_0;
    (&_S711)->random_state = random_state_8;
    return _S711;
}

__device__ uint pickChild(LightNode first_1, LightNode second_1, float3  p_13, float3  normal_3, float * pick_0, float * probability_3)
{
    float _S712 = importance(first_1, p_13, normal_3);
    float _S713 = importance(second_1, p_13, normal_3);
    float2  _S714 = make_float2 (_S712, _S713);
    bool _S715 = _S712 == 0.0f;
    bool _S716;
    if(_S715)
    {
        _S716 = _S713 == 0.0f;
    }
    else
    {
        _S716 = false;
    }
    if(_S716)
    {
        return 2U;
    }
    float _S717 = _S712 + _S713;
    bool _S718 = _S713 > 0.0f;
    if(_S718)
    {
        _S716 = (*pick_0 * _S717) >= _S712;
    }
    else
    {
        _S716 = false;
    }
    uint _S719 = uint(_S716);
    float _S720 = (F32_min(((*pick_0 * _S717 - float(_S719) * _S712) / _slang_vector_get_element(_S714, _S719)), (0.99999994039535522f)));
    *pick_0 = _S720;
    float _S721 = *probability_3 * (_slang_vector_get_element(_S714, _S719) / _S717);
    *probability_3 = _S721;
    return _S719;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_14, float u1_0, float u2_0)
{
    float3  _S722 = center_1 - p_14;
    float _S723 = radius_1 * radius_1 / dot_0(_S722, _S722);
    float _S724 = u1_0 * _S723 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S723), (0.0f)))))));
    float _S725 = 2.0f * u1_0;
    bool _S726 = _S723 >= 1.0f;
    float _S727 = _slang_select(_S726, _S725,_S724);
    float _S728 = (F32_sqrt(((F32_max((_S727 * (2.0f - _S727)), (0.0f))))));
    float _S729 = 6.28318548202514648f * u2_0;
    float3  _S730 = make_float3 (_S728 * (F32_cos((_S729))), 1.0f - _S727, _S728 * (F32_sin((_S729))));
    float3  _S731 = ((((_S722)) * make_float3(rnorm3df(((_S722)).x, ((_S722)).y, ((_S722)).z))));
    float3  _S732 = tangentToWorld(_S730, _S731);
    return _S732;
}

__device__ float3  pointLightRadiance(float3  color_1, float intensity_0, float radius_2)
{
    return color_1 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S733 = center_2 - ray_1->origin;
    float _S734 = dot_0(_S733, ray_1->unit_direction);
    float _S735 = dot_0(_S733, _S733) - _S734 * _S734;
    float _S736 = radius_3 * radius_3;
    bool _S737 = _S735 > _S736;
    if(_S737)
    {
        return 4.294967296e+09f;
    }
    float _S738 = (F32_sqrt((_S736 - _S735)));
    float _S739 = _S734 - _S738;
    float _S740 = _S734 + _S738;
    bool _S741 = _S739 > 0.0000152587890625f;
    bool _S742;
    if(_S741)
    {
        _S742 = _S739 < max_len_0;
    }
    else
    {
        _S742 = false;
    }
    if(_S742)
    {
        return _S739;
    }
    bool _S743 = _S740 > 0.0000152587890625f;
    if(_S743)
    {
        _S742 = _S740 < max_len_0;
    }
    else
    {
        _S742 = false;
    }
    if(_S742)
    {
        return _S740;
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
        int i_15 = int(0);
        float sum_0 = 0.0f;
        for(;;)
        {
            if(i_15 < int(3))
            {
            }
            else
            {
                break;
            }
            float sum_1 = sum_0 + _slang_vector_get_element(left_1, i_15) * _slang_vector_get_element(right_1.rows[i_15], j_1);
            i_15 = i_15 + int(1);
            sum_0 = sum_1;
        }
        *_slang_vector_get_element_ptr(&result_7, j_1) = sum_0;
        j_1 = j_1 + int(1);
    }
    return result_7;
}

static __device__ float3  emitted_0(float3  emissive_0, float3  dir_8, float3  n_8)
{
    float _S744 = sign_0(dot_0(- dir_8, n_8));
    float3  _S745 = emissive_0 * make_float3 ((F32_max((_S744), (0.0f))));
    bool _S746 = ((true));
    float3  _S747 = _slang_select(_S746, emissive_0,_S745);
    return _S747;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_2, float3  geometry_n_1, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S748 = pcg(init_random_state_1);
    Random _S749 = pcg(_S748.state);
    Random _S750 = pcg(_S749.state);
    float3  _S751 = make_float3 (0.0f);
    TreeSample _S752 = TreeSample_x24init_0(_S751, _S751, 0.0f, _S750.state);
    TreeSample sample_0 = _S752;
    float3  _S753 = _slang_select(sided_0, _S751,smooth_n_2);
    float3  _S754 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_2;
    float pick_1 = _S748.value;
    float probability_4 = 1.0f;
    uint n_9 = 0U;
    for(;;)
    {
        uint4  _S755 = (fcptLightNode((n_9)));
        if((_S755.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S756 = (fcptLightSecond((n_9)));
        uint _S757 = n_9 + 1U;
        LightNode _S758 = (fcptLightBounds((_S757)));
        LightNode _S759 = (fcptLightBounds((_S756)));
        uint _S760 = pickChild(_S758, _S759, origin_4, _S753, &pick_1, &probability_4);
        bool _S761 = _S760 > 1U;
        if(_S761)
        {
            return sample_0;
        }
        bool _S762 = _S760 == 1U;
        uint _S763 = _slang_select(_S762, _S756,_S757);
        n_9 = _S763;
    }
    bool _S764 = n_9 == 0U;
    bool _S765;
    if(_S764)
    {
        LightNode _S766 = (fcptLightBounds((0U)));
        float _S767 = importance(_S766, origin_4, _S753);
        _S765 = !(_S767 > 0.0f);
    }
    else
    {
        _S765 = false;
    }
    if(_S765)
    {
        return sample_0;
    }
    uint4  _S768 = (fcptLightNode((n_9)));
    FKHit _S769 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    bool _S770 = (_S768.x) == 2U;
    float3  emitter_point_0;
    float3  lift_n_0;
    float3  shadow_1;
    FKHit emitter_0;
    if(_S770)
    {
        FKLight _S771 = (fcptLight((_S768.y)));
        if(sided_0)
        {
            float _S772 = sign_0(dot_0(geometry_n_1, _S771.position - origin_4));
            float3  lift_n_1 = smooth_n_2 * make_float3 (_S772);
            float3  _S773 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            emitter_point_0 = _S773;
            lift_n_0 = lift_n_1;
        }
        else
        {
            emitter_point_0 = _S754;
            lift_n_0 = smooth_n_2;
        }
        bool _S774 = (_S771.variance) == 0.0f;
        if(_S774)
        {
            float3  _S775 = _S771.position - emitter_point_0;
            float3  _S776 = ((((_S775)) * make_float3(rnorm3df(((_S775)).x, ((_S775)).y, ((_S775)).z))));
            (&sample_0)->dir = _S776;
            float3  _S777 = _S771.color * make_float3 (_S771.intensity) / make_float3 (dot_0(_S775, _S775) * probability_4);
            (&sample_0)->radiance = _S777;
            shadow_1 = _S775;
        }
        else
        {
            float3  _S778 = sampleSphere(_S771.position, _S771.variance, emitter_point_0, _S749.value, _S750.value);
            (&sample_0)->dir = _S778;
            float _S779 = sphereDensity(_S771.position, _S771.variance, emitter_point_0);
            float _S780 = probability_4 * _S779;
            (&sample_0)->density = _S780;
            float3  _S781 = pointLightRadiance(_S771.color, _S771.intensity, _S771.variance);
            float3  _S782 = _S781 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S782;
            FKRay _S783 = Ray_x24init_0(emitter_point_0, (&sample_0)->dir);
            float _S784 = raySphere_0(_S771.position, _S771.variance, &_S783, 4.294967296e+09f);
            float3  _S785 = (&sample_0)->dir * make_float3 (_S784);
            shadow_1 = _S785;
        }
        emitter_0 = _S769;
        emitter_point_0 = _S751;
    }
    else
    {
        uint _S786 = _S768.y;
        uint _S787 = (fcptTriangleOffset((_S786)));
        uint _S788 = _S787 + _S768.z;
        Matrix<float, 3, 3>  _S789 = (fcptWorldTriangle((_S786), (_S788)));
        float _S790 = (F32_sqrt((_S749.value)));
        float2  _S791 = make_float2 (_S790 * (1.0f - _S750.value), _S790 * _S750.value);
        float3  _S792 = mul_0(make_float3 (1.0f - _S790, _S791.x, _S791.y), _S789);
        if(sided_0)
        {
            float _S793 = sign_0(dot_0(geometry_n_1, _S792 - origin_4));
            float3  lift_n_2 = smooth_n_2 * make_float3 (_S793);
            float3  _S794 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            emitter_point_0 = _S794;
            lift_n_0 = lift_n_2;
        }
        else
        {
            bool _S795 = !((dot_0(smooth_n_2, _S792 - origin_4)) > 0.0f);
            if(_S795)
            {
                return sample_0;
            }
            emitter_point_0 = _S754;
            lift_n_0 = smooth_n_2;
        }
        FKHit emitter_1 = Hit_x24init_0(_S791, _S786, _S788, 0U, 0.0f);
        float3  _S796 = _S792 - emitter_point_0;
        float3  _S797 = ((((_S796)) * make_float3(rnorm3df(((_S796)).x, ((_S796)).y, ((_S796)).z))));
        (&sample_0)->dir = _S797;
        float _S798 = solidAngle(probability_4, cross_0(_S789.rows[int(1)] - _S789.rows[int(0)], _S789.rows[int(2)] - _S789.rows[int(0)]), _S796);
        (&sample_0)->density = _S798;
        bool _S799 = (fcptShadowFirst());
        bool _S800 = !_S799;
        if(_S800)
        {
            FKSurface _S801 = (fcptLightSurfaceAt((emitter_1), (_S792), (_S750.state), ((&sample_0)->dir), (context_3->depth), (length_0(_S792 - origin_4))));
            (&sample_0)->random_state = _S801.random_state;
            float3  _S802 = emitted_0(_S801.material.emissive, (&sample_0)->dir, _S801.smooth_n);
            float3  _S803 = _slang_select(_S801.skip, _S751,_S802);
            float3  _S804 = _S803 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S804;
        }
        shadow_1 = _S796;
        emitter_0 = emitter_1;
        emitter_point_0 = _S792;
    }
    FKHit _S805 = emitter_0;
    float3  _S806 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, _S750.state, &_S805);
    bool _S807 = (fcptShadowFirst());
    if(_S807)
    {
        _S765 = (emitter_0.instance_index) != 4294967295U;
    }
    else
    {
        _S765 = false;
    }
    if(_S765)
    {
        _S765 = !all_1(_S806 == _S751);
    }
    else
    {
        _S765 = false;
    }
    if(_S765)
    {
        FKSurface _S808 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (_S750.state), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S808.random_state;
        float3  _S809 = emitted_0(_S808.material.emissive, (&sample_0)->dir, _S808.smooth_n);
        float3  _S810 = _slang_select(_S808.skip, _S751,_S809);
        float3  _S811 = _S810 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S811;
    }
    float3  _S812 = (&sample_0)->radiance * _S806;
    bool _S813 = all_1(_S806 == _S751);
    float3  _S814 = _slang_select(_S813, _S751,_S812);
    (&sample_0)->radiance = _S814;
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
    float _S815 = 1.0f / (1.0f + b_2 / a_8 * (b_2 / a_8));
    bool _S816 = b_2 > 0.0f;
    float _S817 = _slang_select(_S816, _S815,1.0f);
    return _S817;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_1, float3  light_point_1)
{
    bool _S818 = vertex_0->none;
    if(_S818)
    {
        return 1.0f;
    }
    uint _S819 = (fcptLightSlot((*hit_1)));
    float _S820 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S819, light_point_1);
    float _S821 = powerHeuristic(vertex_0->pdf, _S820);
    return _S821;
}

static __device__ float3  environment_0(float3  dir_9, uint depth_0, uint lobe_0)
{
    uint2  _S822 = (fcptEnvironmentMapSize());
    bool _S823 = all_0(_S822 > make_uint2 (1U));
    if(_S823)
    {
        float3  _S824 = (fcptEnvMapSample((dir_9), (depth_0), (lobe_0)));
        return _S824;
    }
    float3  _S825 = (fcptAmbient());
    return _S825;
}

static __device__ bool environmentMapped_0()
{
    uint2  _S826 = (fcptEnvironmentCdfSize());
    bool _S827 = !all_0(_S826 > make_uint2 (1U));
    if(_S827)
    {
        return false;
    }
    uint2  _S828 = (fcptEnvironmentMapSize());
    return all_0(_S828 > make_uint2 (1U));
}

static __device__ float escapeWeight_0(float pdf_2, float3  dir_10)
{
    bool _S829 = pdf_2 <= 0.0f;
    bool _S830;
    if(_S829)
    {
        _S830 = true;
    }
    else
    {
        bool _S831 = environmentMapped_0();
        _S830 = !_S831;
    }
    if(_S830)
    {
        return 1.0f;
    }
    float _S832 = environmentPdf_0(dir_10);
    return pdf_2 / (pdf_2 + _S832);
}

static __device__ void restir_duplicates_0(uint3  global_invocation_id_1, uint3  local_invocation_id_0, uint local_invocation_index_3)
{
    uint2  _S833 = uint2 {global_invocation_id_1.x, global_invocation_id_1.y};
    int2  _S834 = make_int2 ((int)_S833.x, (int)_S833.y);
    uint _S835 = previousSeed_0(_S834);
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
            uint _S836 = previousSeed_0(_S834 + make_int2 (x_17, y_5));
            bool _S837 = _S836 == _S835;
            uint _S838 = _slang_select(_S837, 1U,0U);
            uint count_3 = count_2 + _S838;
            int x_18 = x_17 + int(1);
            x_17 = x_18;
            count_2 = count_3;
        }
        int y_6 = y_5 + int(1);
        y_5 = y_6;
    }
    float _S839 = float(count_2 - 1U) / 288.0f;
    bool _S840 = _S835 != 0U;
    float _S841 = _slang_select(_S840, _S839,0.0f);
    fcptStoreDuplication((_S834), (make_uint4 ((F32_asuint((_S841))), 0U, 0U, 0U)));
    return;
}

static __device__ float3  abs_0(float3  x_19)
{
    float3  result_8;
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
        *_slang_vector_get_element_ptr(&result_8, i_16) = (F32_abs((_slang_vector_get_element(x_19, i_16))));
        i_16 = i_16 + int(1);
    }
    return result_8;
}

__device__ float resamplingTarget(float3  f_5)
{
    float _S842 = rgb_to_greyscale(abs_0(f_5));
    return _S842;
}

__device__ uint stream(uint seed_3, uint index_0)
{
    uint _S843 = hash(index_0);
    uint _S844 = hash(seed_3 ^ _S843);
    return _S844;
}

static __device__ float4  asfloat_0(uint4  x_20)
{
    float4  result_9;
    int i_17 = int(0);
    for(;;)
    {
        if(i_17 < int(4))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_9, i_17) = (U32_asfloat((_slang_vector_get_element(x_20, i_17))));
        i_17 = i_17 + int(1);
    }
    return result_9;
}

__device__ void offer(Selection * sel_2, Reservoir candidate_0, float3  weight_0)
{
    float _S845 = resamplingTarget(weight_0);
    bool _S846 = _S845 > 0.0f;
    bool _S847;
    if(_S846)
    {
        _S847 = _S845 < 3.00000000549775576e+38f;
    }
    else
    {
        _S847 = false;
    }
    bool _S848 = !_S847;
    if(_S848)
    {
        return;
    }
    bool _S849 = sel_2->sums;
    if(_S849)
    {
        float3  _S850 = sel_2->color + weight_0;
        sel_2->color = _S850;
        return;
    }
    float _S851 = sel_2->w_sum + _S845;
    sel_2->w_sum = _S851;
    float3  _S852 = sel_2->color + weight_0;
    sel_2->color = _S852;
    Random _S853 = pcg(sel_2->random_state);
    sel_2->random_state = _S853.state;
    bool _S854 = (_S853.value * sel_2->w_sum) <= _S845;
    if(_S854)
    {
        sel_2->r = candidate_0;
    }
    return;
}

__device__ void offerShifted(Selection * sel_3, Reservoir r_3, Shift shifted_0, float mis_0)
{
    Reservoir candidate_1 = r_3;
    float3  _S855 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_1)->f = _S855;
    float _S856 = r_3.jac * shifted_0.jac;
    (&candidate_1)->jac = _S856;
    offer(sel_3, candidate_1, make_float3 (mis_0) * shifted_0.f * make_float3 (r_3.w));
    return;
}

__device__ Reservoir finalize(Selection sel_4, float c_1)
{
    Reservoir r_4 = sel_4.r;
    float _S857 = resamplingTarget((&r_4)->f);
    float _S858 = sel_4.w_sum / _S857;
    bool _S859 = _S857 > 0.0f;
    float _S860 = _slang_select(_S859, _S858,0.0f);
    (&r_4)->w = _S860;
    (&r_4)->c = c_1;
    return r_4;
}

static __device__ uint2  asuint_0(float2  x_21)
{
    uint2  result_10;
    int i_18 = int(0);
    for(;;)
    {
        if(i_18 < int(2))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_10, i_18) = (F32_asuint((_slang_vector_get_element(x_21, i_18))));
        i_18 = i_18 + int(1);
    }
    return result_10;
}

static __device__ void restir_spatial_0(uint3  global_invocation_id_2)
{
    uint2  _S861 = uint2 {global_invocation_id_2.x, global_invocation_id_2.y};
    int2  _S862 = make_int2 ((int)_S861.x, (int)_S861.y);
    float3  _S863 = make_float3 (0.0f);
    FKHit _S864 = Hit_x24init_0(make_float2 (0.0f), 0U, 0U, 0U, 0.0f);
    Domain _S865 = Domain_x24init_0(_S863, _S863, &_S864, 0.0f, 0.0f);
    Domain dom_4 = _S865;
    bool _S866 = (fcptCurrentDomain((_S862), (&dom_4)));
    bool _S867 = !_S866;
    if(_S867)
    {
        Reservoir _S868 = (Reservoir{});
        fcptStoreReservoirPrevious((_S862), (_S868), ((&dom_4)->hit));
        return;
    }
    Reservoir _S869 = (fcptLoadReservoirTemporal((_S862)));
    FixedArray<int2 , 3>  partners_0;
    uint t_15 = 0U;
    uint domains_0 = 0U;
    float count_4 = 0.0f;
    float c_sum_0 = _S869.c;
    for(;;)
    {
        uint _S870 = (fcptRestirNeighbours());
        if(t_15 < _S870)
        {
        }
        else
        {
            break;
        }
        int2  _S871 = partner_0(_S862, t_15);
        partners_0[t_15] = _S871;
        Domain neighbor_0 = _S865;
        bool _S872 = (fcptCurrentDomain((_S871), (&neighbor_0)));
        if(_S872)
        {
            uint domains_1 = domains_0 | (1U << t_15);
            float count_5 = count_4 + 1.0f;
            uint4  _S873 = (fcptReservoirTemporal((_S871), (0U)));
            float c_sum_1 = c_sum_0 + (U32_asfloat((_S873.w)));
            domains_0 = domains_1;
            count_4 = count_5;
            c_sum_0 = c_sum_1;
        }
        uint t_16 = t_15 + 1U;
        t_15 = t_16;
    }
    float _S874 = _S869.c / (F32_max((count_4), (1.0f)));
    float _S875 = resamplingTarget(_S869.f);
    bool _S876 = count_4 == 0.0f;
    float _S877 = _slang_select(_S876, 1.0f,0.0f);
    Selection _S878 = (Selection{});
    Selection sel_5 = _S878;
    uint _S879 = (fcptFrame());
    uint _S880 = hash(_S879);
    uint _S881 = global_invocation_id_2.x;
    uint2  _S882 = (fcptRenderSize());
    uint _S883 = stream(_S880, _S881 + _S882.x * global_invocation_id_2.y);
    uint _S884 = stream(_S883, 195U);
    (&sel_5)->random_state = _S884;
    t_15 = 0U;
    float canonical_mis_0 = _S877;
    for(;;)
    {
        uint _S885 = (fcptRestirNeighbours());
        if(t_15 < _S885)
        {
        }
        else
        {
            break;
        }
        int2  _S886 = partners_0[t_15];
        bool _S887 = ((domains_0 >> t_15) & 1U) != 0U;
        if(_S887)
        {
            Reservoir _S888 = (fcptLoadReservoirTemporal((_S886)));
            uint4  _S889 = (fcptShiftData((_S886), (t_15)));
            float4  _S890 = asfloat_0(_S889);
            uint4  _S891 = (fcptShiftData((_S862), (t_15)));
            float4  _S892 = asfloat_0(_S891);
            float _S893 = (_S888.c + _S874) / c_sum_0;
            bool _S894 = _S875 > 0.0f;
            float canonical_mis_1;
            if(_S894)
            {
                float _S895 = _S893 * _S874 * _S875;
                float _S896 = _S874 * _S875;
                float _S897 = resamplingTarget(float3 {_S892.x, _S892.y, _S892.z});
                float canonical_mis_2 = canonical_mis_0 + _S895 / (_S896 + _S888.c * _S897);
                canonical_mis_1 = canonical_mis_2;
            }
            else
            {
                canonical_mis_1 = canonical_mis_0;
            }
            float _S898 = resamplingTarget(_S888.f);
            float3  _S899 = float3 {_S890.x, _S890.y, _S890.z};
            Shift _S900 = Shift_x24init_0(_S899, _S890.w);
            float _S901 = _S893 * _S888.c * _S898;
            float _S902 = _S888.c * _S898;
            float _S903 = resamplingTarget(_S899);
            offerShifted(&sel_5, _S888, _S900, _S901 / (_S902 + _S874 * _S903));
            canonical_mis_0 = canonical_mis_1;
        }
        uint t_17 = t_15 + 1U;
        t_15 = t_17;
    }
    offerShifted(&sel_5, _S869, Shift_x24init_0(_S869.f, 1.0f), canonical_mis_0);
    Reservoir _S904 = finalize(sel_5, c_sum_0);
    fcptStoreReservoirPrevious((_S862), (_S904), ((&dom_4)->hit));
    fcptStorePreviousLayer((_S862), (5U), (make_uint4 (asuint_0((&(&dom_4)->hit)->uv).x, asuint_0((&(&dom_4)->hit)->uv).y, 0U, 0U)));
    fcptAddColor((_S862), (make_float4 ((&sel_5)->color.x, (&sel_5)->color.y, (&sel_5)->color.z, 0.0f)));
    return;
}

static __device__ uint3  asuint_1(float3  x_22)
{
    uint3  result_11;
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
        *_slang_vector_get_element_ptr(&result_11, i_19) = (F32_asuint((_slang_vector_get_element(x_22, i_19))));
        i_19 = i_19 + int(1);
    }
    return result_11;
}

static __device__ void restir_shift_0(uint3  workgroup_id_1, uint local_invocation_index_4)
{
    uint _S905 = queuedShift_0(workgroup_id_1, local_invocation_index_4);
    bool _S906 = _S905 != 4294967295U;
    if(_S906)
    {
        uint2  _S907 = make_uint2 (_S905, _S905 >> 14U) & make_uint2 (16383U);
        int2  _S908 = make_int2 ((int)_S907.x, (int)_S907.y);
        ShiftJob _S909 = (ShiftJob{});
        ShiftJob shift_job_0 = _S909;
        Shift _S910 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
        uint _S911 = _S905 >> 28U;
        bool _S912 = spatialJob_0(_S908, _S911, &shift_job_0, true);
        Shift shifted_1;
        if(_S912)
        {
            Domain _S913 = (&shift_job_0)->dom;
            Reservoir _S914 = (&shift_job_0)->r;
            Shift _S915 = passShift_0(&_S913, &_S914);
            shifted_1 = _S915;
        }
        else
        {
            shifted_1 = _S910;
        }
        fcptStoreShiftData((_S908), (_S911), (make_uint4 (asuint_1(shifted_1.f).x, asuint_1(shifted_1.f).y, asuint_1(shifted_1.f).z, (F32_asuint((shifted_1.jac))))));
    }
    return;
}

static __device__ void restir_prepass_0(uint3  global_invocation_id_3, uint local_invocation_index_5)
{
    uint2  _S916 = uint2 {global_invocation_id_3.x, global_invocation_id_3.y};
    int2  _S917 = make_int2 ((int)_S916.x, (int)_S916.y);
    FixedArray<uint, 3>  _S918;
    spatialBins_0(_S917, &_S918);
    FixedArray<uint, 3>  _S919 = _S918;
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
        bool _S920 = (_S919[t_18]) == 40U;
        if(_S920)
        {
            fcptStoreShiftData((_S917), (t_18), (make_uint4 (0U)));
        }
        uint t_19 = t_18 + 1U;
        t_18 = t_19;
    }
    FixedArray<uint, 3>  _S921 = _S919;
    queueShifts_0(_S917, &_S921, global_invocation_id_3, local_invocation_index_5);
    return;
}

static __device__ void restir_count_0(uint3  global_invocation_id_4, uint local_invocation_index_6)
{
    uint2  _S922 = uint2 {global_invocation_id_4.x, global_invocation_id_4.y};
    int2  _S923 = make_int2 ((int)_S922.x, (int)_S922.y);
    FixedArray<uint, 3>  _S924;
    spatialBins_0(_S923, &_S924);
    FixedArray<uint, 3>  _S925 = _S924;
    countShifts_0(&_S925, local_invocation_index_6);
    return;
}

static __device__ void restir_temporal_shift_0(uint3  workgroup_id_2, uint local_invocation_index_7)
{
    uint _S926 = queuedShift_0(workgroup_id_2, local_invocation_index_7);
    bool _S927 = _S926 != 4294967295U;
    if(_S927)
    {
        uint2  _S928 = make_uint2 (_S926, _S926 >> 14U) & make_uint2 (16383U);
        int2  _S929 = make_int2 ((int)_S928.x, (int)_S928.y);
        int2  _S930 = storedNeighbor_0(_S929);
        uint _S931 = _S926 >> 28U;
        Shift _S932 = temporalShiftAt_0(_S929, _S930, _S931);
        fcptStoreTemporalShift((_S929), (_S931), (make_uint4 (asuint_1(_S932.f).x, asuint_1(_S932.f).y, asuint_1(_S932.f).z, (F32_asuint((_S932.jac))))));
    }
    return;
}

static __device__ void restir_temporal_prepass_0(uint3  global_invocation_id_5, uint local_invocation_index_8)
{
    uint2  _S933 = uint2 {global_invocation_id_5.x, global_invocation_id_5.y};
    int2  _S934 = make_int2 ((int)_S933.x, (int)_S933.y);
    FixedArray<uint, 3>  _S935;
    temporalBins_0(_S934, &_S935);
    FixedArray<uint, 3>  _S936 = _S935;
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
        bool _S937 = (_S936[t_20]) == 40U;
        if(_S937)
        {
            fcptStoreTemporalShift((_S934), (t_20), (make_uint4 (0U)));
        }
        uint t_21 = t_20 + 1U;
        t_20 = t_21;
    }
    FixedArray<uint, 3>  _S938 = _S936;
    queueShifts_0(_S934, &_S938, global_invocation_id_5, local_invocation_index_8);
    return;
}

static __device__ void restir_temporal_count_0(uint3  global_invocation_id_6, uint local_invocation_index_9)
{
    uint2  _S939 = uint2 {global_invocation_id_6.x, global_invocation_id_6.y};
    int2  _S940 = make_int2 ((int)_S939.x, (int)_S939.y);
    bool _S941 = (fcptSceneUnchanged());
    bool _S942 = !_S941;
    bool _S943;
    if(_S942)
    {
        uint2  _S944 = (fcptRenderSize());
        int2  _S945 = make_int2 ((int)_S944.x, (int)_S944.y);
        _S943 = all_0(_S940 < _S945);
    }
    else
    {
        _S943 = false;
    }
    if(_S943)
    {
        Reservoir _S946 = (fcptLoadReservoirInitial((_S940)));
        int2  _S947 = sampleNeighbor_0(_S940, _S946.seed);
        fcptStoreTemporalNeighbor((_S940), (_S947));
    }
    FixedArray<uint, 3>  _S948;
    temporalBins_0(_S940, &_S948);
    FixedArray<uint, 3>  _S949 = _S948;
    countShifts_0(&_S949, local_invocation_index_9);
    return;
}

static __device__ float interpolate_0(float a_9, float b_3, float t_22)
{
    return a_9 + (b_3 - a_9) * t_22;
}

static __device__ void restir_temporal_0(uint3  global_invocation_id_7)
{
    uint2  _S950 = uint2 {global_invocation_id_7.x, global_invocation_id_7.y};
    int2  _S951 = make_int2 ((int)_S950.x, (int)_S950.y);
    float3  _S952 = make_float3 (0.0f);
    FKHit _S953 = Hit_x24init_0(make_float2 (0.0f), 0U, 0U, 0U, 0.0f);
    Domain _S954 = Domain_x24init_0(_S952, _S952, &_S953, 0.0f, 0.0f);
    Domain dom_5 = _S954;
    bool _S955 = (fcptCurrentDomain((_S951), (&dom_5)));
    bool _S956 = !_S955;
    if(_S956)
    {
        Reservoir _S957 = (Reservoir{});
        fcptStoreReservoirTemporal((_S951), (_S957), ((&dom_5)->hit));
        return;
    }
    Reservoir _S958 = (fcptLoadReservoirInitial((_S951)));
    bool _S959 = (fcptTemporalQueued());
    bool _S960 = (fcptSceneUnchanged());
    bool _S961;
    if(_S960)
    {
        _S961 = true;
    }
    else
    {
        _S961 = !_S959;
    }
    int2  _S962;
    if(_S961)
    {
        int2  _S963 = sampleNeighbor_0(_S951, _S958.seed);
        _S962 = _S963;
    }
    else
    {
        int2  _S964 = storedNeighbor_0(_S951);
        _S962 = _S964;
    }
    bool _S965 = (_S962.x) >= int(0);
    Reservoir r_5;
    if(_S965)
    {
        Reservoir _S966 = (fcptLoadReservoirPrevious((_S962)));
        float _S967 = (F32_min((_S966.c), (20.0f)));
        uint _S968 = (fcptRestirDecorrelation());
        bool _S969 = _S968 == 1U;
        float c_t_0;
        if(_S969)
        {
            uint4  _S970 = (fcptDuplication((_S962)));
            float _S971 = (U32_asfloat((_S970.x)));
            float _S972 = interpolate_0(20.0f, 1.0f, (F32_pow((_S971), (0.10000000149011612f))));
            float _S973 = (F32_min((_S966.c), (_S972)));
            c_t_0 = _S973;
        }
        else
        {
            c_t_0 = _S967;
        }
        bool _S974 = (fcptSceneUnchanged());
        float4  _S975 = make_float4 (_S966.f.x, _S966.f.y, _S966.f.z, 1.0f);
        bool _S976 = !_S974;
        if(_S976)
        {
            _S961 = _S959;
        }
        else
        {
            _S961 = false;
        }
        float4  to_current_0;
        if(_S961)
        {
            uint4  _S977 = (fcptTemporalShift((_S951), (0U)));
            float4  _S978 = asfloat_0(_S977);
            to_current_0 = _S978;
        }
        else
        {
            if(_S976)
            {
                _S961 = !_S959;
            }
            else
            {
                _S961 = false;
            }
            if(_S961)
            {
                Shift _S979 = temporalShiftAt_0(_S951, _S962, 0U);
                float4  _S980 = make_float4 (_S979.f.x, _S979.f.y, _S979.f.z, _S979.jac);
                to_current_0 = _S980;
            }
            else
            {
                to_current_0 = _S975;
            }
        }
        Domain own_1 = _S954;
        if(_S974)
        {
            _S961 = true;
        }
        else
        {
            bool _S981 = (fcptPreviousScenes());
            bool _S982 = !_S981;
            if(_S982)
            {
                _S961 = (_S958.w) > 0.0f;
            }
            else
            {
                _S961 = false;
            }
            if(_S961)
            {
                bool _S983 = (fcptStoredDomainInitial((_S951), (_S958.seed), (&own_1)));
                _S961 = _S983;
            }
            else
            {
                _S961 = false;
            }
            if(_S961)
            {
                Domain _S984 = (fcptPreviousDomain((_S962), (_S958.seed)));
                Domain _S985 = _S984;
                Domain _S986 = own_1;
                bool _S987 = sameDomain_0(&_S985, &_S986);
                _S961 = _S987;
            }
            else
            {
                _S961 = false;
            }
        }
        float4  _S988 = make_float4 (_S958.f.x, _S958.f.y, _S958.f.z, 1.0f);
        bool _S989 = !_S961;
        if(_S989)
        {
            _S961 = _S959;
        }
        else
        {
            _S961 = false;
        }
        float4  to_previous_0;
        if(_S961)
        {
            uint4  _S990 = (fcptTemporalShift((_S951), (1U)));
            float4  _S991 = asfloat_0(_S990);
            to_previous_0 = _S991;
        }
        else
        {
            if(_S989)
            {
                _S961 = !_S959;
            }
            else
            {
                _S961 = false;
            }
            if(_S961)
            {
                Shift _S992 = temporalShiftAt_0(_S951, _S962, 1U);
                float4  _S993 = make_float4 (_S992.f.x, _S992.f.y, _S992.f.z, _S992.jac);
                to_previous_0 = _S993;
            }
            else
            {
                to_previous_0 = _S988;
            }
        }
        float _S994 = resamplingTarget(_S958.f);
        float _S995 = resamplingTarget(_S966.f);
        Selection _S996 = (Selection{});
        Selection sel_6 = _S996;
        uint _S997 = (fcptFrame());
        uint _S998 = hash(_S997);
        uint _S999 = global_invocation_id_7.x;
        uint2  _S1000 = (fcptRenderSize());
        uint _S1001 = stream(_S998, _S999 + _S1000.x * global_invocation_id_7.y);
        uint _S1002 = stream(_S1001, 194U);
        (&sel_6)->random_state = _S1002;
        float _S1003 = _S958.c * _S994;
        float4  _S1004 = to_previous_0;
        float _S1005 = resamplingTarget(float3 {_S1004.x, _S1004.y, _S1004.z});
        float _S1006 = _S1003 / (_S1003 + c_t_0 * _S1005);
        float _S1007 = c_t_0 * _S995;
        float4  _S1008 = to_current_0;
        float3  _S1009 = float3 {_S1008.x, _S1008.y, _S1008.z};
        float _S1010 = resamplingTarget(_S1009);
        float _S1011 = _S1007 / (_S1007 + _S958.c * _S1010);
        float2  _S1012 = make_float2 (_S1006, _S1011);
        offerShifted(&sel_6, _S958, Shift_x24init_0(_S958.f, 1.0f), _S1006);
        offerShifted(&sel_6, _S966, Shift_x24init_0(_S1009, to_current_0.w), _S1011);
        Reservoir _S1013 = finalize(sel_6, _S958.c + c_t_0);
        r_5 = _S1013;
    }
    else
    {
        r_5 = _S958;
    }
    fcptStoreReservoirTemporal((_S951), (r_5), ((&dom_5)->hit));
    return;
}

static __device__ void restir_initial_0(uint3  global_invocation_id_8)
{
    uint2  _S1014 = uint2 {global_invocation_id_8.x, global_invocation_id_8.y};
    int2  _S1015 = make_int2 ((int)_S1014.x, (int)_S1014.y);
    float3  _S1016 = make_float3 (0.0f);
    float2  _S1017 = make_float2 (0.0f);
    FKHit _S1018 = Hit_x24init_0(_S1017, 0U, 0U, 0U, 0.0f);
    Domain _S1019 = Domain_x24init_0(_S1016, _S1016, &_S1018, 0.0f, 0.0f);
    Domain dom_6 = _S1019;
    bool _S1020 = (fcptCurrentDomain((_S1015), (&dom_6)));
    bool _S1021 = !_S1020;
    if(_S1021)
    {
        Reservoir _S1022 = (Reservoir{});
        fcptStoreReservoirInitial((_S1015), (_S1022), ((&dom_6)->hit));
        return;
    }
    uint _S1023 = (fcptFrame());
    uint _S1024 = hash(_S1023);
    uint _S1025 = global_invocation_id_8.x;
    uint2  _S1026 = (fcptRenderSize());
    uint _S1027 = stream(_S1024, _S1025 + _S1026.x * global_invocation_id_8.y);
    Selection _S1028 = (Selection{});
    Selection initial_0 = _S1028;
    uint _S1029 = stream(_S1027, 193U);
    (&initial_0)->random_state = _S1029;
    bool _S1030 = (fcptRestirUsed());
    bool _S1031 = !_S1030;
    (&initial_0)->sums = _S1031;
    uint _S1032 = stream(_S1027, 0U);
    (&(&initial_0)->r)->seed = _S1032;
    FKHit _S1033 = Hit_x24init_0(_S1017, 4294967295U, 0U, 0U, 0.0f);
    uint _S1034 = (fcptSamples());
    float _S1035 = 1.0f / float(_S1034);
    FKHit hit_2 = _S1033;
    uint i_20 = 0U;
    float3  seen_0 = _S1016;
    for(;;)
    {
        uint _S1036 = (fcptSamples());
        if(i_20 < _S1036)
        {
        }
        else
        {
            break;
        }
        Reservoir _S1037 = (Reservoir{});
        Reservoir r_6 = _S1037;
        uint _S1038 = stream(_S1027, i_20);
        (&r_6)->seed = _S1038;
        Domain path_0 = _S1019;
        bool _S1039 = (fcptStoredDomainInitial((_S1015), ((&r_6)->seed), (&path_0)));
        bool _S1040 = !_S1039;
        if(_S1040)
        {
            float3  _S1041 = (fcptMissed((_S1015), (path_0), (_S1035)));
            float3  seen_1 = seen_0 + _S1041;
            seen_0 = seen_1;
            uint i_21 = i_20 + 1U;
            i_20 = i_21;
            continue;
        }
        Domain _S1042 = path_0;
        Reservoir _S1043 = r_6;
        Shift _S1044 = passWalk_0(&_S1042, &_S1043, false, _S1035, &initial_0);
        bool _S1045 = ((&(&initial_0)->r)->seed) == ((&r_6)->seed);
        FKHit hit_3;
        if(_S1045)
        {
            FKHit _S1046 = (&path_0)->hit;
            hit_3 = _S1046;
        }
        else
        {
            hit_3 = hit_2;
        }
        hit_2 = hit_3;
        uint i_21 = i_20 + 1U;
        i_20 = i_21;
    }
    uint _S1047 = (fcptSamples());
    float3  seen_2 = seen_0 + (&initial_0)->glow / make_float3 (float(_S1047));
    float3  _S1048 = seen_2 + (&initial_0)->color;
    bool _S1049 = (&initial_0)->sums;
    float3  _S1050 = _slang_select(_S1049, _S1048,seen_2);
    fcptAddColor((_S1015), (make_float4 (_S1050.x, _S1050.y, _S1050.z, 1.0f)));
    Reservoir _S1051 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S1015), (_S1051), (hit_2));
    return;
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_3, float3  origin_5, float3  smooth_n_3, float3  start_6)
{
    NEEVertex _S1052;
    (&_S1052)->none = none_0;
    (&_S1052)->pdf = pdf_3;
    (&_S1052)->origin = origin_5;
    (&_S1052)->smooth_n = smooth_n_3;
    (&_S1052)->start = start_6;
    return _S1052;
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
    Vertex _S1053;
    (&_S1053)->rough = rough_0;
    (&_S1053)->lobe = lobe_1;
    (&_S1053)->pdf = pdf_4;
    (&_S1053)->cos = cos_0;
    (&_S1053)->inside = inside_0;
    return _S1053;
}

static __device__ float3  exp_0(float3  x_23)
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
        *_slang_vector_get_element_ptr(&result_12, i_22) = (F32_exp((_slang_vector_get_element(x_23, i_22))));
        i_22 = i_22 + int(1);
    }
    return result_12;
}

static __device__ float3  flightWeight_0(float3  scatter_0, float3  extinction_0, float sigma_0, float distance_2, bool scatters_0)
{
    float3  _S1054 = exp_0((make_float3 (sigma_0) - extinction_0) * make_float3 (distance_2));
    float3  _S1055 = scatter_0 * _S1054 / make_float3 (sigma_0);
    float3  _S1056 = _slang_select(scatters_0, _S1055,_S1054);
    return _S1056;
}

static __device__ uint arrivalLobe_0(uint b_4, uint prev_lobe_0)
{
    bool _S1057 = b_4 > 0U;
    uint _S1058 = _slang_select(_S1057, prev_lobe_0,3U);
    return _S1058;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_0, uint depth_1, uint lobe_2, bool surface_5, float length_2, float width_1, FKHit * own_2, bool fiber_0)
{
    ShadowContext _S1059;
    (&_S1059)->extinction_behind = extinction_behind_0;
    (&_S1059)->extinction_front = extinction_front_0;
    (&_S1059)->fillings = fillings_0;
    (&_S1059)->side = side_0;
    (&_S1059)->depth = depth_1;
    (&_S1059)->lobe = lobe_2;
    (&_S1059)->surface = surface_5;
    (&_S1059)->length = length_2;
    (&_S1059)->width = width_1;
    (&_S1059)->own = *own_2;
    (&_S1059)->fiber = fiber_0;
    return _S1059;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1060 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1060)
    {
        return 0.07957746833562851f;
    }
    float _S1061 = g_0 * g_0;
    float _S1062 = 1.0f + _S1061 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1061) * 0.25f * 0.31830987334251404f / (_S1062 * (F32_sqrt((_S1062))));
}

__device__ float3  safeDivide(float3  a_10, float3  b_5)
{
    float3  _S1063 = a_10 / b_5;
    float3  _S1064 = make_float3 (0.0f);
    bool3  _S1065 = b_5 == _S1064;
    float3  _S1066 = _slang_select(_S1065, _S1064,_S1063);
    return _S1066;
}

static __device__ uint insertBits_0(uint e_2, uint newbits_0, uint offset_1, uint count_6)
{
    uint _S1067 = (1U << count_6) - 1U;
    return (e_2 & (~(_S1067 << offset_1))) | ((newbits_0 & _S1067) << offset_1);
}

__device__ Reservoir withEnd(Reservoir r_7, uint end_type_0, uint end_0, float3  f_6)
{
    Reservoir candidate_2 = r_7;
    uint _S1068 = insertBits_0(r_7.path, end_0, 0U, 5U);
    uint _S1069 = insertBits_0(_S1068, end_type_0, 12U, 3U);
    (&candidate_2)->path = _S1069;
    (&candidate_2)->f = f_6;
    return candidate_2;
}

__device__ float survivalProbability(float3  throughput_0, float density_1)
{
    return (F32_min(((F32_max(((F32_max((throughput_0.x), ((F32_max((throughput_0.y), (throughput_0.z)))))) / density_1), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_9)
{
    Random _S1070 = pcg(random_state_9);
    Random _S1071 = pcg(_S1070.state);
    float _S1072 = 1.0f - 2.0f * _S1070.value;
    float _S1073 = (F32_sqrt(((F32_max((1.0f - _S1072 * _S1072), (0.0f))))));
    float _S1074 = 6.28318548202514648f * _S1071.value;
    return make_float3 (_S1073 * (F32_cos((_S1074))), _S1073 * (F32_sin((_S1074))), _S1072);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_11, uint random_state_10, float * pdf_5)
{
    bool _S1075 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1075)
    {
        *pdf_5 = 0.07957746833562851f;
        float3  _S1076 = isotropic_0(random_state_10);
        return _S1076;
    }
    Random _S1077 = pcg(random_state_10);
    Random _S1078 = pcg(_S1077.state);
    float _S1079 = g_1 * g_1;
    float _S1080 = 2.0f * g_1;
    float _S1081 = (1.0f - _S1079) / (1.0f - g_1 + _S1080 * _S1077.value);
    float _S1082 = clamp_1((1.0f + _S1079 - _S1081 * _S1081) / _S1080, -1.0f, 1.0f);
    float _S1083 = (F32_sqrt(((F32_max((1.0f - _S1082 * _S1082), (0.0f))))));
    float _S1084 = 6.28318548202514648f * _S1078.value;
    float _S1085 = phaseHG_0(g_1, _S1082);
    *pdf_5 = _S1085;
    float3  _S1086 = tangentToWorld(make_float3 (_S1083 * (F32_cos((_S1084))), _S1082, _S1083 * (F32_sin((_S1084)))), dir_11);
    float3  _S1087 = ((((_S1086)) * make_float3(rnorm3df(((_S1086)).x, ((_S1086)).y, ((_S1086)).z))));
    return _S1087;
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_0, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_1, float velvet_0, float3  toon_2, float dispersion_0)
{
    BSDFMaterial _S1088;
    (&_S1088)->albedo = albedo_1;
    (&_S1088)->emissive = emissive_1;
    (&_S1088)->roughness = roughness_0;
    (&_S1088)->metallic = metallic_0;
    (&_S1088)->transmission = transmission_0;
    (&_S1088)->ior = ior_0;
    (&_S1088)->absorption = absorption_0;
    (&_S1088)->specular_tint = specular_tint_0;
    (&_S1088)->specular_level = specular_level_0;
    (&_S1088)->translucent = translucent_0;
    (&_S1088)->sheen = sheen_2;
    (&_S1088)->sheen_roughness = sheen_roughness_0;
    (&_S1088)->anisotropy = anisotropy_0;
    (&_S1088)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1088)->tangent = tangent_1;
    (&_S1088)->velvet = velvet_0;
    (&_S1088)->toon = toon_2;
    (&_S1088)->dispersion = dispersion_0;
    return _S1088;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1089;
    (&_S1089)->scatter = scatter_1;
    (&_S1089)->extinction = extinction_1;
    (&_S1089)->g = g_2;
    return _S1089;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_4, float3  geometry_n_2, float geometry_offset_2, BSDFMaterial * material_10, bool skip_0, uint random_state_11, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0)
{
    FKSurface _S1090;
    (&_S1090)->smooth_n = smooth_n_4;
    (&_S1090)->geometry_n = geometry_n_2;
    (&_S1090)->geometry_offset = geometry_offset_2;
    (&_S1090)->material = *material_10;
    (&_S1090)->skip = skip_0;
    (&_S1090)->random_state = random_state_11;
    (&_S1090)->coverage = coverage_0;
    (&_S1090)->encloses = encloses_0;
    (&_S1090)->volume = *volume_0;
    (&_S1090)->fills = fills_0;
    (&_S1090)->hair = hair_0;
    return _S1090;
}

static __device__ FKSurface emitting_0(FKSurface * surface_6, bool top_0)
{
    FKSurface lower_0 = *surface_6;
    float3  _S1091 = (&surface_6->material)->emissive;
    float3  _S1092 = make_float3 (0.0f);
    bool _S1093 = !top_0;
    float3  _S1094 = _slang_select(_S1093, _S1092,_S1091);
    (&(&lower_0)->material)->emissive = _S1094;
    return lower_0;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_7, float u_1)
{
    float _S1095 = surface_7->coverage;
    bool _S1096 = u_1 < _S1095;
    if(_S1096)
    {
        return *surface_7;
    }
    float3  _S1097 = make_float3 (0.0f);
    float3  _S1098 = make_float3 (1.0f);
    BSDFMaterial _S1099 = Material_x24init_0(_S1097, _S1097, 0.0f, 0.0f, 0.0f, 0.0f, _S1097, _S1098, 1.0f, _S1097, _S1097, 0.5f, 0.0f, 0.0f, _S1097, 0.0f, _S1097, 0.0f);
    BSDFMaterial material_11 = _S1099;
    (&material_11)->albedo = _S1098;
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
    bool _S1100 = transmission_1 > 0.0f;
    bool _S1101;
    if(_S1100)
    {
        _S1101 = true;
    }
    else
    {
        _S1101 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1102 = _slang_select(_S1101, 1.0f,-1.0f);
    return _S1102;
}

static __device__ bool arrivesBehind_0(float3  dir_12, float3  n_10)
{
    return (dot_0(dir_12, n_10)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_8, float3  dir_13)
{
    float3  _S1103 = surface_8->geometry_n;
    float _S1104 = facingSign((&surface_8->material)->transmission, surface_8->geometry_n, dir_13);
    FKSurface faced_0 = *surface_8;
    float3  _S1105 = surface_8->smooth_n * make_float3 (_S1104);
    (&faced_0)->smooth_n = _S1105;
    float3  _S1106 = _S1103 * make_float3 (_S1104);
    (&faced_0)->geometry_n = _S1106;
    return faced_0;
}

static __device__ float3  max_0(float3  x_24, float3  y_7)
{
    float3  result_13;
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
        *_slang_vector_get_element_ptr(&result_13, i_23) = (F32_max((_slang_vector_get_element(x_24, i_23)), (_slang_vector_get_element(y_7, i_23))));
        i_23 = i_23 + int(1);
    }
    return result_13;
}

static __device__ float3  log_0(float3  x_25)
{
    float3  result_14;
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
        *_slang_vector_get_element_ptr(&result_14, i_24) = (F32_log((_slang_vector_get_element(x_25, i_24))));
        i_24 = i_24 + int(1);
    }
    return result_14;
}

__device__ float3  beerLambert(float distance_3, float3  absorption_1)
{
    float3  _S1107 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_3) * log_0(_S1107));
}

__device__ bool dispersive(BSDFMaterial material_12)
{
    bool _S1108 = (material_12.dispersion) > 0.0f;
    bool _S1109;
    if(_S1108)
    {
        _S1109 = (material_12.ior) != 1.0f;
    }
    else
    {
        _S1109 = false;
    }
    return _S1109;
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
        uint _S1110 = (low_1 + high_1 + 1U) / 2U;
        bool _S1111 = (WAVELENGTH_CDF_0[_S1110]) <= u_2;
        if(_S1111)
        {
            low_1 = _S1110;
        }
        else
        {
            uint _S1112 = _S1110 - 1U;
            high_1 = _S1112;
        }
    }
    uint _S1113 = low_1;
    float _S1114 = WAVELENGTH_CDF_0[low_1 + 1U] - WAVELENGTH_CDF_0[low_1];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_1) + (u_2 - WAVELENGTH_CDF_0[_S1113]) / _S1114), _S1114 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_0)
{
    float _S1115 = clamp_1((wavelength_0 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1116 = (U32_min((uint(_S1115)), (79U)));
    uint _S1117 = 3U * _S1116;
    float3  _S1118 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1117], WAVELENGTH_WEIGHTS_0[_S1117 + 1U], WAVELENGTH_WEIGHTS_0[_S1117 + 2U]);
    float3  _S1119 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1117 + 3U], WAVELENGTH_WEIGHTS_0[_S1117 + 4U], WAVELENGTH_WEIGHTS_0[_S1117 + 5U]);
    return _S1118 + (_S1119 - _S1118) * make_float3 (_S1115 - float(_S1116));
}

__device__ float dispersedIor(float ior_1, float dispersion_1, float wavelength_1)
{
    float _S1120 = (ior_1 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    float _S1121 = _S1120 * (1.0f / (wavelength_1 * wavelength_1) - 2.89662933349609375f);
    bool _S1122 = dispersion_1 > 0.0f;
    float _S1123 = _slang_select(_S1122, _S1121,0.0f);
    return ior_1 + _S1123;
}

__device__ float2  vertexEta(BSDFMaterial material_13, float n_dot_v_0)
{
    bool _S1124 = n_dot_v_0 < 0.0f;
    float _S1125 = _slang_select(_S1124, material_13.ior,1.0f);
    float _S1126 = _slang_select(_S1124, 1.0f,material_13.ior);
    return make_float2 (_S1125, _S1126);
}

__device__ bool neeDecision(BSDFMaterial material_14, float n_dot_v_1, float eta_i_5, float eta_o_5)
{
    float _S1127 = fresnel((F32_abs((n_dot_v_1))), eta_i_5, eta_o_5);
    float3  _S1128 = mix_0(make_float3 (_S1127), material_14.albedo, material_14.metallic);
    float _S1129 = rgb_to_greyscale(_S1128);
    float _S1130 = (F32_max(((1.0f - _S1129) * (1.0f - material_14.metallic) * (1.0f - material_14.transmission)), (0.0f)));
    bool _S1131 = _S1130 > 0.03999999910593033f;
    bool _S1132;
    if(_S1131)
    {
        _S1132 = true;
    }
    else
    {
        _S1132 = (material_14.roughness) > 0.10000000149011612f;
    }
    return _S1132;
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_15)
{
    float _S1133 = rgb_to_greyscale(material_15->translucent);
    return _S1133 > 0.0f;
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
    MediumSides _S1134;
    (&_S1134)->behind = *behind_0;
    (&_S1134)->front = *front_0;
    (&_S1134)->fillings = fillings_1;
    (&_S1134)->face = face_1;
    return _S1134;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_9, FKMedium * medium_0, uint filling_0, float3  dir_14, FKMedium * outside_0)
{
    float3  _S1135 = surface_9->geometry_n;
    MediumSides _S1136 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_9->geometry_n);
    MediumSides sides_0 = _S1136;
    bool _S1137 = surface_9->encloses;
    if(_S1137)
    {
        (&sides_0)->behind = surface_9->volume;
        *&((&(&sides_0)->fillings)->x) = surface_9->fills;
        bool _S1138 = (dot_0(dir_14, _S1135)) > 0.0f;
        if(_S1138)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_10, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_15, uint depth_2, uint lobe_3, float length_3, float width_2, FKHit * own_3, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1139 = surface_10->geometry_n;
    ShadowContext _S1140 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_10->geometry_n, depth_2, lobe_3, true, length_3, width_2, own_3, fiber_1);
    bool _S1141 = surface_10->encloses;
    ShadowContext context_4;
    if(_S1141)
    {
        FKSurface faced_1 = *surface_10;
        float3  _S1142 = - _S1139;
        float3  _S1143 = _slang_select(turned_0, _S1142,_S1139);
        (&faced_1)->geometry_n = _S1143;
        FKMedium _S1144 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1145 = faced_1;
        FKMedium _S1146 = _S1144;
        MediumSides _S1147 = mediumSides_0(&_S1145, &_S1146, filling_1, dir_15, outside_1);
        ShadowContext _S1148 = ShadowContext_x24init_0(_S1147.behind.extinction, _S1147.front.extinction, _S1147.fillings, _S1139, depth_2, lobe_3, true, length_3, width_2, own_3, fiber_1);
        if(turned_0)
        {
            uint2  _S1149 = _S1147.fillings;
            ShadowContext _S1150 = ShadowContext_x24init_0(_S1147.front.extinction, _S1147.behind.extinction, uint2 {_S1149.y, _S1149.x}, _S1139, depth_2, lobe_3, true, length_3, width_2, own_3, fiber_1);
            context_4 = _S1150;
        }
        else
        {
            context_4 = _S1148;
        }
    }
    else
    {
        context_4 = _S1140;
    }
    return context_4;
}

static __device__ bool any_1(bool3  x_26)
{
    bool result_15 = false;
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
        if(result_15)
        {
            result_15 = true;
        }
        else
        {
            result_15 = (bool((_slang_vector_get_element(x_26, i_25))));
        }
        i_25 = i_25 + int(1);
    }
    return result_15;
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_7, TreeSample * light_2, float3  smooth_n_5, float3  geometry_n_3, BSDFMaterial * material_16, float eta_i_6, float eta_o_6, bool competing_1, uint random_state_12)
{
    float3  _S1151 = light_2->dir;
    bool _S1152 = (dot_0(geometry_n_3, - in_dir_7) * dot_0(geometry_n_3, light_2->dir)) <= 0.0f;
    FixedArray<float3 , 5>  throughputs_1;
    FixedArray<float, 5>  pdfs_3;
    float3  _S1153 = BSDF(in_dir_7, _S1151, smooth_n_5, *material_16, eta_i_6, eta_o_6, _S1152, random_state_12, &throughputs_1, &pdfs_3);
    bool _S1154 = !competing_1;
    bool _S1155;
    if(_S1154)
    {
        _S1155 = true;
    }
    else
    {
        _S1155 = (light_2->density) == 0.0f;
    }
    if(_S1155)
    {
        return _S1153 * light_2->radiance;
    }
    float3  _S1156 = make_float3 (0.0f);
    uint i_26 = 0U;
    float3  weighted_0 = _S1156;
    for(;;)
    {
        if(i_26 < 5U)
        {
        }
        else
        {
            break;
        }
        bool _S1157 = (pdfs_3[i_26]) > 0.0f;
        if(_S1157)
        {
            float _S1158 = light_2->density;
            float _S1159 = pdfs_3[i_26] / light_2->density;
            float3  weighted_1 = weighted_0 + throughputs_1[i_26] * make_float3 (pdfs_3[i_26]) / make_float3 (_S1158 * (1.0f + _S1159 * _S1159));
            weighted_0 = weighted_1;
        }
        uint i_27 = i_26 + 1U;
        i_26 = i_27;
    }
    return weighted_0 * light_2->radiance * make_float3 (light_2->density);
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_1, uint random_state_13, bool refracted_3, uint lobe_4, float pdf_6)
{
    SampleBSDF _S1160;
    (&_S1160)->unit_direction = unit_direction_1;
    (&_S1160)->throughput = throughput_1;
    (&_S1160)->random_state = random_state_13;
    (&_S1160)->refracted = refracted_3;
    (&_S1160)->lobe = lobe_4;
    (&_S1160)->pdf = pdf_6;
    return _S1160;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_9, float3  n_i_13, float n_i_dot_v_3, BSDFMaterial material_17, Weights w_14, uint random_state_14)
{
    float3  _S1161 = make_float3 (1.0f);
    SampleBSDF _S1162 = SampleBSDF_x24init_0(_S1161, _S1161, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S1162;
    Random _S1163 = pcg(random_state_14);
    Random _S1164 = pcg(_S1163.state);
    (&sample_1)->random_state = _S1164.state;
    float _S1165 = _S1163.value;
    float _S1166 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1165 * _S1165))))));
    float _S1167 = 6.28318548202514648f * _S1164.value;
    float3  _S1168 = tangentToWorld(make_float3 (_S1166 * (F32_cos((_S1167))), _S1163.value, _S1166 * (F32_sin((_S1167)))), n_i_13);
    (&sample_1)->unit_direction = _S1168;
    (&sample_1)->lobe = 4U;
    float3  _S1169 = sheenVelvetBSDF((&sample_1)->unit_direction, v_9, n_i_13, material_17, w_14);
    (&sample_1)->throughput = _S1169;
    float _S1170 = sheenVelvetPDF(_S1163.value, n_i_dot_v_3, w_14);
    (&sample_1)->pdf = _S1170;
    return sample_1;
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1171 = (F32_sqrt((random_1_0)));
    float _S1172 = 6.28318548202514648f * random_2_0;
    float _S1173 = _S1171 * (F32_cos((_S1172)));
    float _S1174 = _S1171 * (F32_sin((_S1172)));
    float _S1175 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1173 * _S1173 - _S1174 * _S1174))))));
    return make_float3 (_S1173, _S1175, _S1174);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_3, float3  n_i_14, float n_i_dot_v_4, BSDFMaterial material_18, Weights w_15, uint random_state_15)
{
    float3  _S1176 = make_float3 (1.0f);
    SampleBSDF _S1177 = SampleBSDF_x24init_0(_S1176, _S1176, 0U, false, 0U, 0.0f);
    SampleBSDF sample_2 = _S1177;
    Random _S1178 = pcg(random_state_15);
    Random _S1179 = pcg(_S1178.state);
    (&sample_2)->random_state = _S1179.state;
    float3  _S1180 = sampleCosWeightedHemisphere(_S1178.value, _S1179.value);
    float _S1181 = translucentShare(material_18);
    bool _S1182 = u_3 < (w_15.p_diffuse * _S1181);
    float _S1183 = _S1180.y;
    float _S1184 = - _S1183;
    float _S1185 = _slang_select(_S1182, _S1184,_S1183);
    float3  _S1186 = tangentToWorld(make_float3 (_S1180.x, _S1185, _S1180.z), n_i_14);
    (&sample_2)->unit_direction = _S1186;
    (&sample_2)->refracted = _S1182;
    (&sample_2)->lobe = 0U;
    float3  _S1187 = diffuseBSDF((&sample_2)->unit_direction, n_i_14, material_18, w_15);
    (&sample_2)->throughput = _S1187;
    float _S1188 = diffusePDF(_S1185, n_i_dot_v_4, material_18, w_15);
    (&sample_2)->pdf = _S1188;
    return sample_2;
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_15, ToonProfile profile_3, Weights w_16, uint random_state_16)
{
    float3  _S1189 = make_float3 (1.0f);
    Random _S1190 = pcg(random_state_16);
    Random _S1191 = pcg(_S1190.state);
    float _S1192 = _S1190.value * profile_3.norm / 6.28318548202514648f;
    float _S1193 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1192)))), (1.0f))))));
    float _S1194 = (F32_acos((clamp_1(1.0f - _S1192, -1.0f, 1.0f))));
    float _S1195 = _slang_select(profile_3.glossy, _S1194,_S1193);
    float _S1196 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1197 = _S1195 < (profile_3.a);
    float _S1198 = _slang_select(_S1197, _S1195,_S1196);
    float t_23 = _S1198;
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
        float _S1199 = toonP(t_23, profile_3.a, profile_3.s);
        float _S1200 = _S1199 * (F32_sin((t_23)));
        float _S1201 = (F32_cos((t_23)));
        float _S1202 = _slang_select(profile_3.glossy, 1.0f,_S1201);
        float _S1203 = _S1200 * _S1202;
        float _S1204 = toonIntegral(t_23, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1205 = (_S1204 - _S1192) / _S1203;
        bool _S1206 = _S1203 > 0.0f;
        float _S1207 = _slang_select(_S1206, _S1205,0.0f);
        float _S1208 = clamp_1(t_23 - _S1207, 0.0f, profile_3.b);
        int k_1 = k_0 + int(1);
        t_23 = _S1208;
        k_0 = k_1;
    }
    float _S1209 = 6.28318548202514648f * _S1191.value;
    float _S1210 = (F32_sin((t_23)));
    float3  _S1211 = tangentToWorld(make_float3 (_S1210 * (F32_cos((_S1209))), (F32_cos((t_23))), _S1210 * (F32_sin((_S1209)))), profile_3.axis);
    float3  _S1212 = toonBSDF(_S1211, n_i_15, profile_3, w_16);
    bool _S1213 = (dot_0(n_i_15, _S1211)) < 0.0f;
    float _S1214 = toonPDF(_S1211, n_i_15, profile_3, w_16);
    return SampleBSDF_x24init_0(_S1211, _S1212, _S1191.state, _S1213, 6U, _S1214);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_3, float3  n_i_16, float alpha_8, AnisotropicFrame frame_6, BSDFMaterial material_19, Weights w_17, float pdf_h_3, float eta_i_7, float eta_o_7, uint random_state_17)
{
    float3  _S1215 = make_float3 (1.0f);
    SampleBSDF _S1216 = SampleBSDF_x24init_0(_S1215, _S1215, 0U, false, 0U, 0.0f);
    SampleBSDF sample_3 = _S1216;
    (&sample_3)->unit_direction = w_17.refracted;
    (&sample_3)->random_state = random_state_17;
    (&sample_3)->refracted = true;
    (&sample_3)->lobe = 1U;
    float3  _S1217 = refractBSDF((&sample_3)->unit_direction, n_i_16, alpha_8, frame_6, material_19, w_17);
    (&sample_3)->throughput = _S1217;
    float _S1218 = refractPDF(dot_0((&sample_3)->unit_direction, ggx_n_3), pdf_h_3, w_17, eta_i_7, eta_o_7);
    (&sample_3)->pdf = _S1218;
    return sample_3;
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_8, float3  ggx_n_4, float3  n_i_17, float alpha_9, AnisotropicFrame frame_7, Weights w_18, float pdf_h_4, uint random_state_18)
{
    float3  _S1219 = make_float3 (1.0f);
    SampleBSDF _S1220 = SampleBSDF_x24init_0(_S1219, _S1219, 0U, false, 0U, 0.0f);
    SampleBSDF sample_4 = _S1220;
    float3  _S1221 = reflect_0(in_dir_8, ggx_n_4);
    float3  _S1222 = ((((_S1221)) * make_float3(rnorm3df(((_S1221)).x, ((_S1221)).y, ((_S1221)).z))));
    (&sample_4)->unit_direction = _S1222;
    (&sample_4)->random_state = random_state_18;
    (&sample_4)->lobe = 2U;
    float3  _S1223 = reflectBSDF((&sample_4)->unit_direction, n_i_17, alpha_9, frame_7, w_18);
    (&sample_4)->throughput = _S1223;
    float _S1224 = reflectPDF(pdf_h_4, w_18);
    (&sample_4)->pdf = _S1224;
    return sample_4;
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_9, float3  n_11, BSDFMaterial material_20, float eta_i_8, float eta_o_8, uint random_init_0, float2  screen_space_0)
{
    uint random_state_19 = random_init_0;
    float3  _S1225 = negate_0(in_dir_9);
    float _S1226 = dot_0(n_11, _S1225);
    float _S1227 = sign_0(_S1226);
    float3  n_i_18 = n_11 * make_float3 (_S1227);
    float _S1228 = (F32_abs((_S1226)));
    float _S1229 = material_20.roughness;
    float _S1230 = _S1229 * _S1229;
    AnisotropicFrame _S1231 = anisotropicFrame(material_20, n_i_18);
    SheenProfile _S1232 = sheenProfile(_S1225, n_i_18, material_20);
    float3  _S1233 = sampleHalfVector(_S1225, n_i_18, _S1230, _S1231, &random_state_19);
    Weights _S1234 = lobeWeights(in_dir_9, _S1225, n_i_18, _S1233, _S1231, _S1232, material_20, eta_i_8, eta_o_8);
    Random _S1235 = pcg(random_state_19);
    random_state_19 = _S1235.state;
    bool _S1236 = (_S1235.value) < (_S1234.p_sheen_velvet);
    if(_S1236)
    {
        SampleBSDF _S1237 = sheenVelvetSample(_S1225, n_i_18, _S1228, material_20, _S1234, random_state_19);
        return _S1237;
    }
    float _S1238 = _S1235.value - _S1234.p_sheen_velvet;
    bool _S1239 = _S1238 < (_S1234.p_diffuse);
    if(_S1239)
    {
        SampleBSDF _S1240 = diffuseSample(_S1238, n_i_18, _S1228, material_20, _S1234, random_state_19);
        return _S1240;
    }
    bool _S1241 = _S1238 < (_S1234.p_diffuse + _S1234.p_toon);
    if(_S1241)
    {
        ToonProfile _S1242 = toonProfile(_S1225, n_i_18, material_20);
        SampleBSDF _S1243 = toonSample(n_i_18, _S1242, _S1234, random_state_19);
        return _S1243;
    }
    float _S1244 = vndfPDF(_S1225, _S1233, n_i_18, _S1228, _S1230, _S1231, _S1234.v_dot_h);
    bool _S1245 = (_S1238 - _S1234.p_toon) < (_S1234.p_diffuse + _S1234.p_refract);
    if(_S1245)
    {
        SampleBSDF _S1246 = refractSample(_S1233, n_i_18, _S1230, _S1231, material_20, _S1234, _S1244, eta_i_8, eta_o_8, random_state_19);
        return _S1246;
    }
    SampleBSDF _S1247 = reflectSample(in_dir_9, _S1233, n_i_18, _S1230, _S1231, _S1234, _S1244, random_state_19);
    return _S1247;
}

static __device__ bool boundsVolume_0(FKSurface * surface_11)
{
    return surface_11->encloses;
}

static __device__ Shift walk_0(Domain * dom_7, Reservoir * r_8, bool replay_1, float scale_3, Selection * sel_7)
{
    float spread_1;
    bool turned_1;
    bool is_inside_5;
    bool viewed_0;
    bool _S1248;
    bool _S1249;
    bool _S1250;
    bool scatter_2;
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
    int _S1251;
    Shift ended_0;
    float density_3;
    float spread_2;
    float width_4;
    float sky_pdf_1;
    float spread_3;
    float width_5;
    uint b_7;
    float3  _S1252 = make_float3 (0.0f);
    Shift _S1253 = Shift_x24init_0(_S1252, 0.0f);
    uint _S1254 = r_8->path;
    uint _S1255 = extractBits_0(r_8->path, 0U, 5U);
    uint _S1256 = extractBits_0(_S1254, 5U, 5U);
    uint _S1257 = extractBits_0(_S1254, 10U, 2U);
    uint _S1258 = extractBits_0(_S1254, 12U, 3U);
    bool passes_0;
    if(replay_1)
    {
        bool _S1259 = _S1258 == 4U;
        uint _S1260 = _slang_select(_S1259, 1U,0U);
        uint _S1261 = _S1255 + _S1260;
        uint _S1262 = (fcptMaxBounces());
        bool _S1263 = _S1258 == 1U;
        if(_S1263)
        {
            passes_0 = true;
        }
        else
        {
            passes_0 = _S1258 == 2U;
        }
        uint _S1264 = _slang_select(passes_0, 1U,0U);
        passes_0 = _S1261 > (_S1262 + _S1264);
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        return _S1253;
    }
    uint _S1265 = _S1256 - 1U;
    bool _S1266 = _S1258 == 3U;
    uint _S1267 = _slang_select(_S1266, 1U,0U);
    uint _S1268 = _S1255 + _S1267;
    bool _S1269 = _S1257 == 0U;
    uint _S1270 = _slang_select(_S1269, _S1268,_S1265);
    FKHit _S1271 = (fcptReservoirHit((*r_8)));
    float3  _S1272 = dom_7->x0;
    float3  _S1273 = dom_7->x1 - dom_7->x0;
    float3  _S1274 = ((((_S1273)) * make_float3(rnorm3df(((_S1273)).x, ((_S1273)).y, ((_S1273)).z))));
    FKRay _S1275 = Ray_x24init_0(dom_7->x1, _S1274);
    FKRay ray_2 = _S1275;
    FKHit hit_4 = dom_7->hit;
    float3  scatter_in_0 = _S1252;
    float3  throughput_3 = make_float3 (1.0f);
    float3  weight_1 = throughput_3;
    float3  glowed_0 = _S1252;
    float3  extinction_in_0 = _S1252;
    float g_in_0 = 0.0f;
    uint filling_2 = 4294967295U;
    float _S1276 = dom_7->spread;
    float _S1277 = dom_7->width;
    float _S1278 = length_0(_S1273);
    NEEVertex _S1279 = NEEVertex_x24init_0(true, 0.0f, _S1252, _S1252, _S1252);
    NEEVertex nee_vertex_0 = _S1279;
    Vertex _S1280 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    Vertex prev_0 = _S1280;
    Reservoir _S1281 = (Reservoir{});
    Reservoir chain_0 = _S1281;
    uint _S1282 = r_8->seed;
    (&chain_0)->seed = r_8->seed;
    (&ray_2)->origin = _S1272;
    (&hit_4)->distance = _S1278;
    FKMedium _S1283 = (fcptCameraMedium(((&ray_2)->unit_direction), ((&hit_4)->distance), (&filling_2)));
    uint _S1284 = filling_2;
    bool _S1285 = (fcptVaryingUsed());
    uint _S1286 = _slang_select(_S1285, _S1284,4294967295U);
    filling_2 = _S1286;
    scatter_in_0 = _S1283.scatter;
    extinction_in_0 = _S1283.extinction;
    g_in_0 = _S1283.g;
    Reservoir _S1287 = chain_0;
    uint _S1288 = filling_2;
    for(;;)
    {
        bool _S1289 = (fcptVaryingUsed());
        if(_S1289)
        {
            passes_0 = _S1288 != 4294967295U;
        }
        else
        {
            passes_0 = false;
        }
        if(passes_0)
        {
            float _S1290 = (fcptMajorant((_S1288)));
            spread_1 = _S1290;
        }
        else
        {
            spread_1 = (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f;
        }
        if(replay_1)
        {
            turned_1 = 4294967295U == _S1270;
        }
        else
        {
            turned_1 = false;
        }
        if(turned_1)
        {
            turned_1 = _S1257 == 1U;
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
            ended_0 = _S1253;
            sky_pdf_0 = 0.0f;
            spread_1 = _S1276;
            width_3 = _S1277;
            density_2 = 1.0f;
            throughput_2 = throughput_3;
            b_6 = 4294967295U;
            passes_0 = true;
            break;
        }
        bool _S1291 = (&prev_0)->rough;
        if(_S1291)
        {
            turned_1 = !(spread_1 > 0.0f);
        }
        else
        {
            turned_1 = false;
        }
        (&prev_0)->rough = turned_1;
        uint _S1292 = stream(_S1282, 384U);
        uint tracking_0 = _S1292;
        weight_1 = throughput_3;
        glowed_0 = _S1252;
        b_6 = 4294967295U;
        throughput_2 = throughput_3;
        density_2 = 1.0f;
        threshold_0 = _S1276;
        width_3 = _S1277;
        sky_pdf_0 = 0.0f;
        for(;;)
        {
            if(((&hit_4)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S1251 = int(1);
                break;
            }
            uint _S1293 = b_6 + 320U;
            bool _S1294 = b_6 == 4294967295U;
            uint _S1295 = _slang_select(_S1294, 384U,_S1293);
            uint _S1296 = stream(_S1282, _S1295);
            Random _S1297 = pcg(_S1296);
            float _S1298 = - (F32_log((1.0f - _S1297.value))) / spread_1;
            if(passes_0)
            {
                float3  _S1299 = (&ray_2)->origin;
                float3  _S1300 = (&ray_2)->unit_direction;
                float _S1301 = (&hit_4)->distance;
                uint _S1302 = _slang_select(_S1294, 0U,b_6);
                uint _S1303 = (&prev_0)->lobe;
                uint _S1304 = _slang_select(_S1294, 3U,_S1303);
                float _S1305 = (fcptTrackMedium((_S1288), (_S1299), (_S1300), (_S1301), (&tracking_0), (&weight_1), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1302), (_S1304), (_S1294)));
                wavelength_2 = _S1305;
            }
            else
            {
                wavelength_2 = _S1298;
            }
            bool _S1306 = !(wavelength_2 < ((&hit_4)->distance));
            if(_S1306)
            {
                _S1251 = int(1);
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
                uint _S1307 = b_6 + 1U;
                uint _S1308 = (fcptMaxBounces());
                is_inside_5 = _S1307 <= _S1308;
            }
            else
            {
                is_inside_5 = false;
            }
            if(is_inside_5)
            {
                float3  _S1309 = throughput_2 * glowed_0 / make_float3 (density_2);
                float3  _S1310 = sel_7->glow + _S1309;
                sel_7->glow = _S1310;
            }
            else
            {
            }
            glowed_0 = _S1252;
            uint b_8 = b_6 + 1U;
            uint _S1311 = (fcptMaxBounces());
            bool _S1312 = b_8 > _S1311;
            if(_S1312)
            {
                _S1251 = int(0);
                ended_0 = _S1253;
                spread_1 = threshold_0;
                wavelength_2 = width_3;
                chain_throughput_0 = throughput_2;
                layer_0 = b_8;
                break;
            }
            float3  _S1313 = (&ray_2)->origin + make_float3 (wavelength_2) * (&ray_2)->unit_direction;
            (&ray_2)->origin = _S1313;
            float3  _S1314 = flightWeight_0(scatter_in_0, extinction_in_0, spread_1, wavelength_2, true);
            float3  _S1315 = weight_1;
            float3  _S1316 = _slang_select(passes_0, _S1315,_S1314);
            float3  throughput_4 = throughput_2 * _S1316;
            uint _S1317 = stream(_S1282, b_8 + 320U);
            tracking_0 = _S1317;
            weight_1 = throughput_3;
            float width_6 = width_3 + threshold_0 * wavelength_2;
            float _S1318 = threshold_0 + 3.14159274101257324f;
            bool _S1319 = !replay_1;
            if(_S1319)
            {
                viewed_0 = true;
            }
            else
            {
                bool _S1320 = b_8 == _S1270;
                if(_S1320)
                {
                    viewed_0 = !passes_0;
                }
                else
                {
                    viewed_0 = false;
                }
            }
            TreeSample _S1321 = TreeSample_x24init_0(_S1252, _S1252, 0.0f, 0U);
            if(viewed_0)
            {
                float3  _S1322 = (&ray_2)->origin;
                float3  _S1323 = (&ray_2)->unit_direction;
                float3  _S1324 = (&ray_2)->unit_direction;
                uint _S1325 = stream(_S1282, b_8 + 64U);
                float3  _S1326 = extinction_in_0;
                float3  _S1327 = extinction_in_0;
                uint2  _S1328 = make_uint2 (_S1288);
                float3  _S1329 = (&ray_2)->unit_direction;
                uint _S1330 = arrivalLobe_0(b_8, (&prev_0)->lobe);
                FKHit _S1331 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1332 = _S1331;
                ShadowContext _S1333 = ShadowContext_x24init_0(_S1326, _S1327, _S1328, _S1329, b_8, _S1330, false, wavelength_2, width_6, &_S1332, false);
                ShadowContext _S1334 = _S1333;
                TreeSample _S1335 = sampleLightTree_0(_S1322, _S1323, _S1324, 0.0f, true, _S1325, &_S1334);
                light_3 = _S1335;
            }
            else
            {
                light_3 = _S1321;
            }
            float _S1336 = phaseHG_0(g_in_0, dot_0((&ray_2)->unit_direction, light_3.dir));
            uint _S1337 = (fcptMaxBounces());
            bool _S1338 = b_8 < _S1337;
            if(_S1338)
            {
                _S1248 = (light_3.density) > 0.0f;
            }
            else
            {
                _S1248 = false;
            }
            float _S1339 = _slang_select(_S1248, _S1336,0.0f);
            float3  _S1340 = throughput_4 * light_3.radiance;
            float _S1341 = powerHeuristic(light_3.density, _S1339);
            float3  _S1342 = _S1340 * make_float3 (_S1336 * _S1341);
            float3  _S1343 = _slang_select(viewed_0, _S1342,_S1252);
            if(replay_1)
            {
                _S1249 = b_8 == _S1270;
            }
            else
            {
                _S1249 = false;
            }
            if(_S1249)
            {
                bool _S1344 = _S1257 == 2U;
                if(_S1344)
                {
                    float _S1345 = resamplingTarget(_S1343);
                    passes_0 = _S1345 > 0.0f;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    Shift _S1346 = Shift_x24init_0(_S1343, 1.0f);
                    _S1251 = int(0);
                    ended_0 = _S1346;
                    spread_1 = _S1318;
                    wavelength_2 = width_6;
                    chain_throughput_0 = throughput_4;
                    layer_0 = b_8;
                    break;
                }
                _S1251 = int(0);
                ended_0 = _S1253;
                spread_1 = _S1318;
                wavelength_2 = width_6;
                chain_throughput_0 = throughput_4;
                layer_0 = b_8;
                break;
            }
            if(replay_1)
            {
                uint _S1347 = (fcptMaxBounces());
                _S1250 = b_8 >= _S1347;
            }
            else
            {
                _S1250 = false;
            }
            if(_S1250)
            {
                _S1251 = int(0);
                ended_0 = _S1253;
                spread_1 = _S1318;
                wavelength_2 = width_6;
                chain_throughput_0 = throughput_4;
                layer_0 = b_8;
                break;
            }
            if(_S1319)
            {
                Reservoir candidate_3 = _S1287;
                uint _S1348 = extractBits_0(_S1287.path, 10U, 2U);
                bool _S1349 = _S1348 == 1U;
                if(_S1349)
                {
                    float3  _S1350 = safeDivide(_S1343, _S1252);
                    (&candidate_3)->radiance = _S1350;
                }
                else
                {
                    uint _S1351 = insertBits_0(0U, b_8 + 1U, 5U, 5U);
                    uint _S1352 = insertBits_0(_S1351, 2U, 10U, 2U);
                    (&candidate_3)->path = _S1352;
                }
                Reservoir _S1353 = withEnd(candidate_3, 0U, b_8, _S1343);
                offer(sel_7, _S1353, _S1343 * make_float3 (scale_3) / make_float3 (density_2));
                float _S1354 = survivalProbability(abs_0(throughput_4), density_2);
                uint _S1355 = stream(_S1282, b_8 + 128U);
                Random _S1356 = pcg(_S1355);
                bool _S1357 = _S1354 < (_S1356.value);
                if(_S1357)
                {
                    scatter_2 = true;
                }
                else
                {
                    uint _S1358 = (fcptMaxBounces());
                    scatter_2 = b_8 >= _S1358;
                }
                if(scatter_2)
                {
                    _S1251 = int(0);
                    ended_0 = _S1253;
                    spread_1 = _S1318;
                    wavelength_2 = width_6;
                    chain_throughput_0 = throughput_4;
                    layer_0 = b_8;
                    break;
                }
                float _S1359 = density_2 * _S1354;
                density_2 = _S1359;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S1360 = stream(_S1282, b_8);
            float3  _S1361 = samplePhase_0(g_in_0, (&ray_2)->unit_direction, _S1360, &phase_pdf_0);
            (&ray_2)->unit_direction = _S1361;
            NEEVertex _S1362 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_2)->origin, _S1252, (&ray_2)->origin);
            nee_vertex_0 = _S1362;
            Vertex _S1363 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_0 = _S1363;
            float _S1364 = (&prev_0)->pdf;
            FKRay _S1365 = ray_2;
            FKHit _S1366 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S1367 = (fcptTraverseInstanceBVH((_S1365), (true), (4.294967296e+09f), (false), (_S1366), (false)));
            hit_4 = _S1367;
            b_6 = b_8;
            throughput_2 = throughput_4;
            threshold_0 = _S1318;
            width_3 = width_6;
            sky_pdf_0 = _S1364;
        }
        if(_S1251 != int(1))
        {
            width_3 = wavelength_2;
            throughput_2 = chain_throughput_0;
            b_6 = layer_0;
            passes_0 = true;
            break;
        }
        ended_0 = _S1253;
        spread_1 = threshold_0;
        passes_0 = false;
        break;
    }
    if(passes_0)
    {
        return ended_0;
    }
    bool _S1368 = b_6 == 4294967295U;
    bool _S1369 = ((&hit_4)->instance_index) == 4294967295U;
    if(_S1369)
    {
        bool _S1370 = !(&nee_vertex_0)->none;
        float _S1371 = _slang_select(_S1370, sky_pdf_0,0.0f);
        float _S1372 = escapeWeight_0(_S1371, (&ray_2)->unit_direction);
        float3  _S1373 = environment_0((&ray_2)->unit_direction, b_6, (&prev_0)->lobe);
        float3  _S1374 = throughput_2 * _S1373;
        if(replay_1)
        {
            bool _S1375 = b_6 == _S1270;
            if(_S1375)
            {
                passes_0 = _S1257 == 3U;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                return Shift_x24init_0(_S1374 * make_float3 (_S1372) / make_float3 (r_8->jac), density_2 / r_8->jac);
            }
            if(_S1269)
            {
                passes_0 = _S1266;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                passes_0 = b_6 == _S1255;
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
                return Shift_x24init_0(_S1374 * make_float3 (_S1372), 1.0f);
            }
            return _S1253;
        }
        Reservoir candidate_4 = chain_0;
        uint _S1376 = extractBits_0((&chain_0)->path, 10U, 2U);
        bool _S1377 = _S1376 == 1U;
        if(_S1377)
        {
            uint _S1378 = extractBits_0((&chain_0)->path, 5U, 5U);
            bool _S1379 = _S1378 == b_6;
            float _S1380 = _slang_select(_S1379, 1.0f,_S1372);
            float3  _S1381 = safeDivide(_S1374 * make_float3 (_S1380), _S1252);
            (&candidate_4)->radiance = _S1381;
        }
        else
        {
            bool _S1382 = (&prev_0)->rough;
            if(_S1382)
            {
                uint _S1383 = insertBits_0(0U, b_6 + 1U, 5U, 5U);
                uint _S1384 = insertBits_0(_S1383, 3U, 10U, 2U);
                uint _S1385 = insertBits_0(_S1384, (&prev_0)->lobe, 15U, 3U);
                bool _S1386 = (&prev_0)->inside;
                uint _S1387 = _slang_select(_S1386, 1U,0U);
                uint _S1388 = insertBits_0(_S1385, _S1387, 22U, 1U);
                (&candidate_4)->path = _S1388;
                (&candidate_4)->jac = (&prev_0)->pdf;
                (&candidate_4)->dir = (&ray_2)->unit_direction;
            }
        }
        float3  _S1389 = _S1374 * make_float3 (_S1372);
        Reservoir _S1390 = withEnd(candidate_4, 3U, b_6, _S1389);
        offer(sel_7, _S1390, _S1389 * make_float3 (scale_3) / make_float3 (density_2));
        return _S1253;
    }
    float3  _S1391 = (&ray_2)->origin + make_float3 ((&hit_4)->distance) * (&ray_2)->unit_direction;
    (&ray_2)->origin = _S1391;
    bool _S1392 = (fcptVaryingUsed());
    if(_S1392)
    {
        passes_0 = filling_2 != 4294967295U;
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        bool _S1393 = !replay_1;
        if(_S1393)
        {
            float3  _S1394 = throughput_2 * glowed_0 / make_float3 (density_2);
            float3  _S1395 = sel_7->glow + _S1394;
            sel_7->glow = _S1395;
        }
        float3  _S1396 = throughput_2 * weight_1;
        throughput_2 = _S1396;
    }
    else
    {
        float3  _S1397 = flightWeight_0(scatter_in_0, extinction_in_0, (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f, (&hit_4)->distance, false);
        float3  _S1398 = throughput_2 * _S1397;
        throughput_2 = _S1398;
    }
    float _S1399 = width_3 + spread_1 * (&hit_4)->distance;
    uint _S1400 = b_6 + 1U;
    b_6 = _S1400;
    layer_0 = 0U;
    width_3 = _S1399;
    passes_0 = false;
    threshold_0 = 0.0f;
    turned_1 = false;
    is_inside_5 = false;
    wavelength_2 = 0.0f;
    chain_throughput_0 = _S1252;
    float3  reconnection_0 = _S1252;
    viewed_0 = _S1368;
    for(;;)
    {
        bool _S1401 = ((&hit_4)->is_point_light) == 1U;
        if(replay_1)
        {
            _S1248 = _S1257 == 1U;
        }
        else
        {
            _S1248 = false;
        }
        if(_S1248)
        {
            _S1249 = b_6 == _S1256;
        }
        else
        {
            _S1249 = false;
        }
        if(_S1249)
        {
            bool _S1402 = ((&hit_4)->instance_index) != (_S1271.instance_index);
            if(_S1402)
            {
                _S1250 = true;
            }
            else
            {
                _S1250 = ((&hit_4)->triangle_index) != (_S1271.triangle_index);
            }
        }
        else
        {
            _S1250 = false;
        }
        if(_S1250)
        {
            return _S1253;
        }
        FKMedium _S1403 = Medium_x24init_0(_S1252, _S1252, 0.0f);
        BSDFMaterial _S1404 = Material_x24init_0(_S1252, _S1252, 0.0f, 0.0f, 0.0f, 0.0f, _S1252, throughput_3, 1.0f, _S1252, _S1252, 0.5f, 0.0f, 0.0f, _S1252, 0.0f, _S1252, 0.0f);
        FKMedium _S1405 = _S1403;
        FKSurface _S1406 = Surface_x24init_0(_S1252, _S1252, 0.0f, &_S1404, false, 0U, 1.0f, false, &_S1405, 4294967295U, _S1252);
        bool _S1407 = !_S1401;
        bool is_inside_6;
        float geometry_density_0;
        float3  throughput_5;
        float3  front_n_0;
        FKSurface surface_12;
        if(_S1407)
        {
            uint _S1408 = stream(_S1282, b_6);
            uint _S1409 = arrivalLobe_0(b_6, (&prev_0)->lobe);
            FKSurface _S1410 = (fcptSurfaceAtPath((hit_4), ((&ray_2)->origin), (_S1408), (width_3), (layer_0), (b_6), (_S1409), ((&ray_2)->unit_direction)));
            bool _S1411 = !passes_0;
            FKSurface _S1412 = _S1410;
            FKSurface _S1413 = emitting_0(&_S1412, _S1411);
            uint _S1414 = stream(_S1282, b_6 + 256U);
            Random _S1415 = pcg(_S1414);
            FKSurface _S1416 = _S1413;
            FKSurface _S1417 = uncovered_0(&_S1416, _S1415.value);
            float _S1418 = facingSign(_S1417.material.transmission, _S1417.geometry_n, (&ray_2)->unit_direction);
            bool _S1419 = _S1418 < 0.0f;
            bool _S1420 = (_S1417.material.transmission) > 0.0f;
            if(_S1420)
            {
                bool _S1421 = arrivesBehind_0((&ray_2)->unit_direction, _S1417.geometry_n);
                scatter_2 = _S1421;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1422 = _S1417;
            FKSurface _S1423 = facingRay_0(&_S1422, (&ray_2)->unit_direction);
            if(passes_0)
            {
                bool _S1424 = arrivesBehind_0((&ray_2)->unit_direction, _S1423.geometry_n);
                is_inside_6 = _S1424;
            }
            else
            {
                is_inside_6 = scatter_2;
            }
            if(is_inside_6)
            {
                float3  _S1425 = beerLambert((&hit_4)->distance, _S1423.material.absorption);
                float3  _S1426 = throughput_2 * _S1425;
                throughput_5 = _S1426;
            }
            else
            {
                throughput_5 = throughput_2;
            }
            bool _S1427 = !_S1423.skip;
            float geometry_density_1 = (F32_abs((dot_0(_S1423.geometry_n, (&ray_2)->unit_direction)))) / ((&hit_4)->distance * (&hit_4)->distance);
            bool _S1428 = b_6 == _S1400;
            if(_S1428)
            {
                float _S1429 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1429;
            }
            else
            {
                geometry_density_0 = threshold_0;
            }
            float _S1430 = geometry_density_0;
            scatter_2 = _S1427;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S1430;
            surface_12 = _S1423;
            front_n_0 = _S1417.smooth_n;
            turned_1 = _S1419;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            surface_12 = _S1406;
            throughput_5 = throughput_2;
            front_n_0 = _S1252;
            is_inside_6 = is_inside_5;
        }
        bool _S1431;
        if(scatter_2)
        {
            _S1431 = (&prev_0)->rough;
        }
        else
        {
            _S1431 = false;
        }
        bool _S1432;
        if(_S1431)
        {
            _S1432 = ((&prev_0)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S1432 = false;
        }
        FKSurface _S1433 = surface_12;
        FKSurface _S1434 = surface_12;
        float _S1435 = dot_0(surface_12.smooth_n, - (&ray_2)->unit_direction);
        bool _S1436 = (fcptDispersionUsed());
        bool _S1437;
        if(_S1436)
        {
            _S1437 = wavelength_2 == 0.0f;
        }
        else
        {
            _S1437 = false;
        }
        bool _S1438;
        if(_S1437)
        {
            _S1438 = scatter_2;
        }
        else
        {
            _S1438 = false;
        }
        bool _S1439;
        if(_S1438)
        {
            bool _S1440 = dispersive(_S1433.material);
            _S1439 = _S1440;
        }
        else
        {
            _S1439 = false;
        }
        float3  throughput_6;
        if(_S1439)
        {
            uint _S1441 = stream(_S1282, 512U);
            Random _S1442 = pcg(_S1441);
            float2  _S1443 = sampleWavelength(_S1442.value);
            float _S1444 = _S1443.x;
            float3  _S1445 = wavelengthWeights(_S1444);
            float3  _S1446 = throughput_5 * (_S1445 / make_float3 (_S1443.y));
            wavelength_2 = _S1444;
            throughput_6 = _S1446;
        }
        else
        {
            throughput_6 = throughput_5;
        }
        BSDFMaterial refractive_0 = _S1433.material;
        float _S1447 = dispersedIor(_S1433.material.ior, _S1433.material.dispersion, wavelength_2);
        bool _S1448 = wavelength_2 > 0.0f;
        float _S1449 = _slang_select(_S1448, _S1447,_S1433.material.ior);
        (&refractive_0)->ior = _S1449;
        float2  _S1450 = vertexEta(refractive_0, _S1435);
        bool _S1451;
        if(scatter_2)
        {
            uint _S1452 = (fcptMaxBounces());
            _S1451 = b_6 <= _S1452;
        }
        else
        {
            _S1451 = false;
        }
        bool _S1453;
        if(_S1451)
        {
            bool _S1454 = neeDecision(_S1433.material, _S1435, _S1450.x, _S1450.y);
            _S1453 = _S1454;
        }
        else
        {
            _S1453 = false;
        }
        bool _S1455;
        if(passes_0)
        {
            _S1455 = true;
        }
        else
        {
            _S1455 = layer_0 != 0U;
        }
        bool nee_0;
        if(_S1455)
        {
            nee_0 = false;
        }
        else
        {
            nee_0 = _S1453;
        }
        bool _S1456 = (fcptHairUsed());
        bool _S1457;
        if(_S1456)
        {
            float3  _S1458 = surface_12.hair;
            _S1457 = (dot_0(_S1458, _S1458)) > 0.0f;
        }
        else
        {
            _S1457 = false;
        }
        bool _S1459;
        if(_S1457)
        {
            _S1459 = true;
        }
        else
        {
            BSDFMaterial _S1460 = _S1433.material;
            bool _S1461 = isTranslucent_0(&_S1460);
            _S1459 = _S1461;
        }
        bool _S1462;
        if(_S1459)
        {
            _S1462 = true;
        }
        else
        {
            bool _S1463 = (_S1433.material.transmission) > 0.0f;
            if(_S1463)
            {
                uint _S1464 = (fcptLayers((hit_4)));
                _S1462 = _S1464 == 1U;
            }
            else
            {
                _S1462 = false;
            }
        }
        float3  _S1465 = emitted_0(_S1433.material.emissive, (&ray_2)->unit_direction, front_n_0);
        float3  emission_0;
        if(_S1401)
        {
            float3  _S1466 = (fcptCalculatePointLightContrib(((&hit_4)->instance_index)));
            emission_0 = _S1466;
        }
        else
        {
            emission_0 = _S1465;
        }
        bool _S1467 = !replay_1;
        bool _S1468;
        if(_S1467)
        {
            _S1468 = true;
        }
        else
        {
            _S1468 = b_6 >= _S1270;
        }
        bool _S1469;
        if(_S1468)
        {
            float _S1470 = rgb_to_greyscale(emission_0);
            _S1469 = _S1470 > 0.0f;
        }
        else
        {
            _S1469 = false;
        }
        float3  emission_1;
        if(_S1469)
        {
            NEEVertex _S1471 = nee_vertex_0;
            FKHit _S1472 = hit_4;
            float _S1473 = emissionWeight_0(&_S1471, &_S1472, (&ray_2)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1473);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1474;
        if(replay_1)
        {
            _S1474 = _S1257 == 1U;
        }
        else
        {
            _S1474 = false;
        }
        bool _S1475;
        if(_S1474)
        {
            _S1475 = b_6 > _S1256;
        }
        else
        {
            _S1475 = false;
        }
        bool _S1476;
        if(_S1475)
        {
            _S1476 = b_6 == _S1255;
        }
        else
        {
            _S1476 = false;
        }
        bool _S1477;
        if(_S1476)
        {
            bool _S1478 = _S1258 == 1U;
            if(_S1478)
            {
                _S1477 = true;
            }
            else
            {
                _S1477 = _S1258 == 2U;
            }
        }
        else
        {
            _S1477 = false;
        }
        if(_S1477)
        {
            bool _S1479 = _S1401 != (_S1258 == 2U);
            if(_S1479)
            {
                return _S1253;
            }
            return Shift_x24init_0(throughput_6 * emission_1 / make_float3 (r_8->jac), density_2 / r_8->jac);
        }
        uint _S1480 = extractBits_0((&chain_0)->path, 10U, 2U);
        bool _S1481 = _S1480 == 1U;
        Reservoir here_0 = chain_0;
        uint _S1482 = insertBits_0(0U, b_6, 5U, 5U);
        uint _S1483 = insertBits_0(_S1482, 1U, 10U, 2U);
        uint _S1484 = insertBits_0(_S1483, (&prev_0)->lobe, 15U, 3U);
        bool _S1485 = (&prev_0)->inside;
        uint _S1486 = _slang_select(_S1485, 1U,0U);
        uint _S1487 = insertBits_0(_S1484, _S1486, 22U, 1U);
        (&here_0)->path = _S1487;
        uint _S1488 = (&here_0)->path;
        uint _S1489 = _slang_select(_S1448, 1U,0U);
        uint _S1490 = insertBits_0(_S1488, _S1489, 23U, 1U);
        (&here_0)->path = _S1490;
        float _S1491 = (&prev_0)->pdf * geometry_density_0;
        (&here_0)->jac = _S1491;
        fcptWithReservoirHit((&here_0), (&hit_4));
        bool _S1492;
        if(replay_1)
        {
            _S1492 = _S1257 == 1U;
        }
        else
        {
            _S1492 = false;
        }
        bool _S1493;
        if(_S1492)
        {
            _S1493 = b_6 == _S1256;
        }
        else
        {
            _S1493 = false;
        }
        bool _S1494 = b_6 == _S1270;
        bool _S1495;
        if(_S1494)
        {
            bool _S1496 = !scatter_2;
            if(_S1496)
            {
                _S1495 = true;
            }
            else
            {
                bool _S1497 = _S1257 != 1U;
                if(_S1497)
                {
                    _S1495 = _S1257 != 3U;
                }
                else
                {
                    _S1495 = false;
                }
            }
        }
        else
        {
            _S1495 = false;
        }
        bool _S1498;
        if(_S1495)
        {
            _S1498 = _S1257 == 2U;
        }
        else
        {
            _S1498 = false;
        }
        bool _S1499;
        if(_S1498)
        {
            _S1499 = !_S1432;
        }
        else
        {
            _S1499 = false;
        }
        bool _S1500;
        if(_S1499)
        {
            _S1500 = _S1258 != 4U;
        }
        else
        {
            _S1500 = false;
        }
        bool _S1501 = _S1256 == _S1255;
        bool _S1502;
        if(_S1501)
        {
            _S1502 = _S1258 == 0U;
        }
        else
        {
            _S1502 = false;
        }
        bool _S1503;
        if(_S1502)
        {
            _S1503 = ((&hit_4)->instance_index) == (_S1271.instance_index);
        }
        else
        {
            _S1503 = false;
        }
        bool _S1504;
        if(_S1503)
        {
            _S1504 = ((&hit_4)->triangle_index) == (_S1271.triangle_index);
        }
        else
        {
            _S1504 = false;
        }
        bool _S1505;
        if(_S1504)
        {
            _S1505 = _S1432;
        }
        else
        {
            _S1505 = false;
        }
        bool _S1506 = _slang_select(_S1493, _S1505,_S1500);
        bool _S1507;
        if(nee_0)
        {
            _S1507 = _slang_select(replay_1, _S1506,scatter_2);
        }
        else
        {
            _S1507 = false;
        }
        TreeSample _S1508 = TreeSample_x24init_0(_S1252, _S1252, 0.0f, 0U);
        uint2  _S1509 = make_uint2 (0U);
        float2  _S1510 = make_float2 (0.0f);
        FKHit _S1511 = Hit_x24init_0(_S1510, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1512 = _S1511;
        ShadowContext _S1513 = ShadowContext_x24init_0(_S1252, _S1252, _S1509, _S1252, 0U, 0U, false, 0.0f, 0.0f, &_S1512, false);
        bool _S1514;
        if(nee_0)
        {
            _S1514 = _S1468;
        }
        else
        {
            _S1514 = false;
        }
        ShadowContext context_5;
        if(_S1514)
        {
            uint _S1515 = arrivalLobe_0(b_6, (&prev_0)->lobe);
            FKMedium _S1516 = (fcptOutsideMedium((hit_4)));
            FKSurface _S1517 = surface_12;
            FKHit _S1518 = hit_4;
            FKMedium _S1519 = _S1516;
            ShadowContext _S1520 = shadowContext_0(&_S1517, turned_1, extinction_in_0, filling_2, (&ray_2)->unit_direction, b_6, _S1515, (&hit_4)->distance, width_3, &_S1518, _S1457, &_S1519);
            context_5 = _S1520;
        }
        else
        {
            context_5 = _S1513;
        }
        float3  throughput_7;
        float3  lit_0;
        if(_S1507)
        {
            float3  _S1521 = (&ray_2)->origin;
            if(_S1457)
            {
                throughput_7 = _S1252;
            }
            else
            {
                throughput_7 = _S1434.smooth_n;
            }
            FKSurface _S1522 = surface_12;
            uint _S1523 = stream(_S1282, b_6 + 64U);
            ShadowContext _S1524 = context_5;
            TreeSample _S1525 = sampleLightTree_0(_S1521, throughput_7, surface_12.geometry_n, surface_12.geometry_offset, _S1462, _S1523, &_S1524);
            bool _S1526 = any_1((_S1525.radiance) != _S1252);
            if(_S1526)
            {
                if(_S1457)
                {
                    uint _S1527 = (fcptMaxBounces());
                    bool _S1528 = b_6 < _S1527;
                    FKSurface _S1529 = surface_12;
                    TreeSample _S1530 = _S1525;
                    float3  _S1531 = hairLight_0(&_S1529, (&ray_2)->unit_direction, &_S1530, _S1528);
                    lit_0 = _S1531;
                }
                else
                {
                    float _S1532 = _S1450.x;
                    float _S1533 = _S1450.y;
                    uint _S1534 = (fcptMaxBounces());
                    bool _S1535 = b_6 < _S1534;
                    TreeSample _S1536 = _S1525;
                    BSDFMaterial _S1537 = _S1433.material;
                    float3  _S1538 = lightBSDF_0((&ray_2)->unit_direction, &_S1536, _S1434.smooth_n, _S1522.geometry_n, &_S1537, _S1532, _S1533, _S1535, surface_12.random_state);
                    lit_0 = _S1538;
                }
            }
            else
            {
                lit_0 = _S1252;
            }
            light_3 = _S1525;
        }
        else
        {
            light_3 = _S1508;
            lit_0 = _S1252;
        }
        bool _S1539;
        bool viewed_1;
        bool refracted_4;
        bool wrong_side_0;
        bool _S1540;
        float density_4;
        if(_S1493)
        {
            bool _S1541 = !_S1432;
            if(_S1541)
            {
                return _S1253;
            }
            uint _S1542 = extractBits_0(_S1254, 23U, 1U);
            bool _S1543 = _S1448 != (_S1542 == 1U);
            if(_S1543)
            {
                return _S1253;
            }
            float3  throughput_8 = throughput_6 * make_float3 (geometry_density_0);
            float density_5 = density_2 * geometry_density_0;
            if(_S1501)
            {
                _S1539 = _S1258 == 1U;
            }
            else
            {
                _S1539 = false;
            }
            if(_S1539)
            {
                return Shift_x24init_0(throughput_8 * emission_1 / make_float3 (r_8->jac), density_5 / r_8->jac);
            }
            if(_S1501)
            {
                viewed_1 = _S1258 == 0U;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                bool _S1544 = !nee_0;
                if(_S1544)
                {
                    passes_0 = true;
                }
                else
                {
                    float _S1545 = rgb_to_greyscale(light_3.radiance);
                    passes_0 = !(_S1545 > 0.0f);
                }
                if(passes_0)
                {
                    return _S1253;
                }
                return Shift_x24init_0(throughput_8 * lit_0 / make_float3 (r_8->jac), density_5 / r_8->jac);
            }
            if(_S1501)
            {
                refracted_4 = _S1258 == 4U;
            }
            else
            {
                refracted_4 = false;
            }
            if(refracted_4)
            {
                bool _S1546 = !nee_0;
                if(_S1546)
                {
                    return _S1253;
                }
                float _S1547 = environmentPdf_0(r_8->dir);
                float3  _S1548 = skyBSDF((&ray_2)->unit_direction, r_8->dir, surface_12, _S1450, is_inside_6, _S1547, surface_12.random_state);
                return Shift_x24init_0(throughput_8 * _S1548 * r_8->radiance / make_float3 (r_8->jac), density_5 / r_8->jac);
            }
            uint _S1549 = extractBits_0(_S1254, 21U, 1U);
            bool _S1550 = nee_0 != (_S1549 == 1U);
            if(_S1550)
            {
                return _S1253;
            }
            throughput_7 = throughput_8;
            density_4 = density_5;
        }
        else
        {
            if(replay_1)
            {
                _S1539 = _S1494;
            }
            else
            {
                _S1539 = false;
            }
            if(_S1539)
            {
                bool _S1551 = !scatter_2;
                if(_S1551)
                {
                    viewed_1 = true;
                }
                else
                {
                    bool _S1552 = _S1257 != 1U;
                    if(_S1552)
                    {
                        viewed_1 = _S1257 != 3U;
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
                bool _S1553 = _S1257 == 2U;
                if(_S1553)
                {
                    passes_0 = nee_0;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1432;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1258 == 4U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    if(_S1457)
                    {
                        return _S1253;
                    }
                    uint _S1554 = stream(_S1282, b_6 + 448U);
                    FKRay _S1555 = ray_2;
                    FKSurface _S1556 = surface_12;
                    ShadowContext _S1557 = context_5;
                    SkySample _S1558 = sampleSky_0(&_S1555, &_S1556, _S1450, is_inside_6, _S1554, surface_12.random_state, &_S1557);
                    return Shift_x24init_0(throughput_6 * _S1558.color, 1.0f);
                }
                if(_S1553)
                {
                    passes_0 = nee_0;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1432;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float _S1559 = rgb_to_greyscale(light_3.radiance);
                    bool _S1560 = !(_S1559 > 0.0f);
                    if(_S1560)
                    {
                        return _S1253;
                    }
                    return Shift_x24init_0(throughput_6 * lit_0, 1.0f);
                }
                if(_S1269)
                {
                    passes_0 = _S1258 == 2U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1401;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    return Shift_x24init_0(throughput_6 * emission_1, 1.0f);
                }
                if(_S1269)
                {
                    passes_0 = _S1258 == 1U;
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
                    passes_0 = !_S1432;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    return Shift_x24init_0(throughput_6 * emission_1, 1.0f);
                }
                return _S1253;
            }
            else
            {
                if(_S1467)
                {
                    refracted_4 = scatter_2;
                }
                else
                {
                    refracted_4 = false;
                }
                if(refracted_4)
                {
                    bool _S1561 = b_6 > 0U;
                    if(_S1561)
                    {
                        Reservoir candidate_5 = chain_0;
                        if(_S1481)
                        {
                            float3  _S1562 = safeDivide(throughput_6 * emission_1, chain_throughput_0);
                            (&candidate_5)->radiance = _S1562;
                        }
                        else
                        {
                            if(_S1432)
                            {
                                candidate_5 = here_0;
                            }
                        }
                        float3  _S1563 = throughput_6 * emission_1;
                        Reservoir _S1564 = withEnd(candidate_5, 1U, b_6, _S1563);
                        offer(sel_7, _S1564, _S1563 * make_float3 (scale_3) / make_float3 (density_2));
                    }
                    else
                    {
                        float3  _S1565 = throughput_6 * emission_1;
                        float3  _S1566 = sel_7->glow + _S1565;
                        sel_7->glow = _S1566;
                    }
                    if(nee_0)
                    {
                        float3  _S1567 = throughput_6 * lit_0;
                        Reservoir candidate_6 = chain_0;
                        if(_S1481)
                        {
                            float3  _S1568 = safeDivide(_S1567, chain_throughput_0);
                            (&candidate_6)->radiance = _S1568;
                        }
                        else
                        {
                            if(_S1432)
                            {
                                candidate_6 = here_0;
                                uint _S1569 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S1569;
                                (&candidate_6)->dir = light_3.dir;
                                (&candidate_6)->radiance = light_3.radiance;
                            }
                            else
                            {
                                uint _S1570 = insertBits_0(0U, b_6 + 1U, 5U, 5U);
                                uint _S1571 = insertBits_0(_S1570, 2U, 10U, 2U);
                                (&candidate_6)->path = _S1571;
                            }
                        }
                        Reservoir _S1572 = withEnd(candidate_6, 0U, b_6, _S1567);
                        offer(sel_7, _S1572, _S1567 * make_float3 (scale_3) / make_float3 (density_2));
                    }
                    if(nee_0)
                    {
                        if(_S1457)
                        {
                            wrong_side_0 = false;
                        }
                        else
                        {
                            bool _S1573 = environmentMapped_0();
                            wrong_side_0 = _S1573;
                        }
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        uint _S1574 = (fcptMaxBounces());
                        _S1540 = b_6 < _S1574;
                    }
                    else
                    {
                        _S1540 = false;
                    }
                    if(_S1540)
                    {
                        uint _S1575 = stream(_S1282, b_6 + 448U);
                        FKRay _S1576 = ray_2;
                        FKSurface _S1577 = surface_12;
                        ShadowContext _S1578 = context_5;
                        SkySample _S1579 = sampleSky_0(&_S1576, &_S1577, _S1450, is_inside_6, _S1575, surface_12.random_state, &_S1578);
                        float3  _S1580 = throughput_6 * _S1579.color;
                        Reservoir candidate_7 = chain_0;
                        if(_S1481)
                        {
                            float3  _S1581 = safeDivide(_S1580, chain_throughput_0);
                            (&candidate_7)->radiance = _S1581;
                        }
                        else
                        {
                            if(_S1432)
                            {
                                candidate_7 = here_0;
                                uint _S1582 = insertBits_0((&candidate_7)->path, 1U, 21U, 1U);
                                (&candidate_7)->path = _S1582;
                                (&candidate_7)->dir = _S1579.dir;
                                (&candidate_7)->radiance = _S1579.radiance;
                            }
                            else
                            {
                                uint _S1583 = insertBits_0(0U, b_6 + 1U, 5U, 5U);
                                uint _S1584 = insertBits_0(_S1583, 2U, 10U, 2U);
                                (&candidate_7)->path = _S1584;
                            }
                        }
                        Reservoir _S1585 = withEnd(candidate_7, 4U, b_6, _S1580);
                        offer(sel_7, _S1585, _S1580 * make_float3 (scale_3) / make_float3 (density_2));
                    }
                }
            }
            throughput_7 = throughput_6;
            density_4 = density_2;
        }
        if(scatter_2)
        {
            uint _S1586 = (fcptMaxBounces());
            _S1539 = b_6 <= _S1586;
        }
        else
        {
            _S1539 = false;
        }
        bool _S1587;
        bool _S1588;
        bool _S1589;
        bool _S1590;
        bool straight_0;
        bool _S1591;
        bool _S1592;
        bool _S1593;
        bool _S1594;
        bool _S1595;
        bool _S1596;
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
        float density_6;
        float sky_pdf_2;
        float spread_4;
        uint b_9;
        float3  throughput_9;
        float3  throughput_10;
        float3  throughput_11;
        if(_S1539)
        {
            if(replay_1)
            {
                viewed_1 = _S1494;
            }
            else
            {
                viewed_1 = false;
            }
            uint _S1608 = extractBits_0(_S1254, 15U, 3U);
            uint _S1609 = extractBits_0(_S1254, 18U, 3U);
            uint _S1610 = _slang_select(_S1493, _S1609,_S1608);
            float3  _S1611 = r_8->dir;
            bool refracted_5 = _S1610 == 1U;
            SampleBSDF _S1612 = SampleBSDF_x24init_0(_S1252, _S1252, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_5 = _S1612;
            float3  reconnection_1;
            if(viewed_1)
            {
                uint _S1613 = extractBits_0(_S1254, 22U, 1U);
                bool _S1614 = is_inside_6 != (_S1613 == 1U);
                if(_S1614)
                {
                    return _S1253;
                }
                bool _S1615 = _S1257 == 1U;
                if(_S1615)
                {
                    float3  _S1616 = (fcptHitPosition((_S1271)));
                    throughput_9 = _S1616;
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
                    BSDFMaterial _S1617 = _S1433.material;
                    bool _S1618 = isTranslucent_0(&_S1617);
                    if(_S1618)
                    {
                        refracted_4 = _S1610 == 0U;
                    }
                    else
                    {
                        refracted_4 = false;
                    }
                    if(refracted_4)
                    {
                        float3  _S1619 = throughput_9 - (&ray_2)->origin;
                        float3  _S1620 = _slang_select(_S1615, _S1619,_S1611);
                        wrong_side_0 = (dot_0(_S1434.smooth_n, _S1620) * _S1435) < 0.0f;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    refracted_4 = wrong_side_0;
                }
                if(_S1615)
                {
                    float3  _S1621 = (&ray_2)->origin;
                    FKSurface _S1622 = surface_12;
                    float3  _S1623 = - _S1434.smooth_n;
                    bool _S1624 = is_inside_6 != refracted_4;
                    float3  _S1625 = _slang_select(_S1624, _S1623,_S1434.smooth_n);
                    float3  _S1626 = throughput_9 - (_S1621 + make_float3 (_S1622.geometry_offset) * _S1625);
                    float3  _S1627 = ((((_S1626)) * make_float3(rnorm3df(((_S1626)).x, ((_S1626)).y, ((_S1626)).z))));
                    reconnection_1 = _S1627;
                }
                else
                {
                    reconnection_1 = _S1611;
                }
                if(_S1457)
                {
                    wrong_side_0 = false;
                }
                else
                {
                    bool _S1628 = wrongSide_0(is_inside_6, refracted_4, reconnection_1, surface_12.geometry_n);
                    wrong_side_0 = _S1628;
                }
                if(wrong_side_0)
                {
                    return _S1253;
                }
                float3  _S1629 = throughput_9;
                throughput_9 = reconnection_1;
                b_9 = _S1610;
                wrong_side_0 = false;
                reconnection_1 = _S1629;
            }
            else
            {
                bool _S1630 = !_S1493;
                if(_S1630)
                {
                    SampleBSDF bsdf_sampled_0;
                    SampleBSDF _S1631;
                    if(_S1457)
                    {
                        SampleBSDF _S1632 = (fcptSampleHair((surface_12.hair), (_S1433.material.albedo), (_S1433.material.specular_tint), ((&ray_2)->unit_direction), (surface_12.random_state)));
                        _S1631 = _S1632;
                    }
                    else
                    {
                        SampleBSDF _S1633 = sampleBSDF((&ray_2)->unit_direction, _S1434.smooth_n, _S1433.material, _S1450.x, _S1450.y, surface_12.random_state, _S1510);
                        _S1631 = _S1633;
                    }
                    bsdf_sampled_0 = _S1631;
                    if(_S1457)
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
                            return _S1253;
                        }
                        break;
                    }
                    if(_S1457)
                    {
                        wrong_side_0 = false;
                    }
                    else
                    {
                        bool _S1634 = wrongSide_0(is_inside_6, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, surface_12.geometry_n);
                        wrong_side_0 = _S1634;
                    }
                    if(wrong_side_0)
                    {
                        _S1540 = (_S1433.material.transmission) > 0.0f;
                    }
                    else
                    {
                        _S1540 = false;
                    }
                    if(_S1540)
                    {
                        SampleBSDF _S1635 = sampleBSDF((&bsdf_sampled_0)->unit_direction, surface_12.geometry_n, _S1433.material, _S1450.x, _S1450.y, (&bsdf_sampled_0)->random_state, _S1510);
                        (&bsdf_sampled_0)->unit_direction = _S1635.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S1635.refracted;
                        (&bsdf_sampled_0)->throughput = _S1635.throughput;
                        (&bsdf_sampled_0)->lobe = _S1635.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S1636 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, surface_12.geometry_n)) * surface_12.geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S1636;
                        }
                    }
                    uint _S1637 = (&bsdf_sampled_0)->lobe;
                    float3  _S1638 = (&bsdf_sampled_0)->unit_direction;
                    bool _S1639 = (&bsdf_sampled_0)->refracted;
                    lobe_5 = bsdf_sampled_0;
                    float _S1640 = (&bsdf_sampled_0)->pdf;
                    float _S1641 = _slang_select(wrong_side_0, 0.0f,_S1640);
                    (&lobe_5)->pdf = _S1641;
                    throughput_9 = _S1638;
                    b_9 = _S1637;
                    refracted_4 = _S1639;
                }
                else
                {
                    throughput_9 = _S1611;
                    b_9 = _S1610;
                    wrong_side_0 = false;
                    refracted_4 = refracted_5;
                }
                reconnection_1 = reconnection_0;
            }
            if(viewed_1)
            {
                _S1540 = true;
            }
            else
            {
                _S1540 = _S1493;
            }
            float3  chain_throughput_1;
            if(_S1540)
            {
                if(_S1457)
                {
                    SampleBSDF _S1642 = (fcptConnectHair((surface_12.hair), (_S1433.material.albedo), (_S1433.material.specular_tint), ((&ray_2)->unit_direction), (throughput_9)));
                    lobe_5 = _S1642;
                }
                else
                {
                    float3  _S1643 = (&ray_2)->unit_direction;
                    float3  _S1644 = negate_0(_S1643);
                    float _S1645 = sign_0(_S1435);
                    float3  _S1646 = _S1434.smooth_n * make_float3 (_S1645);
                    float _S1647 = dot_0(_S1646, throughput_9);
                    float _S1648 = _S1433.material.roughness;
                    float _S1649 = _S1648 * _S1648;
                    AnisotropicFrame _S1650 = anisotropicFrame(_S1433.material, _S1646);
                    SheenProfile _S1651 = sheenProfile(_S1644, _S1646, _S1433.material);
                    float3  _S1652 = reflectedHalf(_S1643, throughput_9);
                    bool _S1653 = b_9 == 1U;
                    if(_S1653)
                    {
                        float3  _S1654 = refractedHalf(_S1643, throughput_9, _S1434.smooth_n, _S1450.x, _S1450.y);
                        throughput_10 = _S1654;
                    }
                    else
                    {
                        throughput_10 = _S1652;
                    }
                    bool _S1655 = b_9 == 0U;
                    if(_S1655)
                    {
                        _S1587 = true;
                    }
                    else
                    {
                        _S1587 = b_9 == 6U;
                    }
                    if(_S1587)
                    {
                        float3  _S1656 = sampledHalf(_S1644, _S1646, _S1649, _S1650, surface_12.random_state);
                        throughput_11 = _S1656;
                    }
                    else
                    {
                        throughput_11 = throughput_10;
                    }
                    float _S1657 = _S1450.x;
                    float _S1658 = _S1450.y;
                    Weights _S1659 = lobeWeights(_S1643, _S1644, _S1646, throughput_11, _S1650, _S1651, _S1433.material, _S1657, _S1658);
                    float _S1660 = (F32_abs((_S1435)));
                    float _S1661 = vndfPDF(_S1644, throughput_11, _S1646, _S1660, _S1649, _S1650, _S1659.v_dot_h);
                    switch(b_9)
                    {
                    case 0U:
                        {
                            float _S1662 = diffusePDF(_S1647, _S1660, _S1433.material, _S1659);
                            float3  _S1663 = diffuseBSDF(throughput_9, _S1646, _S1433.material, _S1659);
                            density_6 = _S1662;
                            chain_throughput_1 = _S1663;
                            break;
                        }
                    case 1U:
                        {
                            float _S1664 = refractPDF(dot_0(throughput_9, throughput_11), _S1661, _S1659, _S1657, _S1658);
                            float3  _S1665 = refractBSDF(throughput_9, _S1646, _S1649, _S1650, _S1433.material, _S1659);
                            density_6 = _S1664;
                            chain_throughput_1 = _S1665;
                            break;
                        }
                    case 4U:
                        {
                            float _S1666 = sheenVelvetPDF(_S1647, _S1660, _S1659);
                            float3  _S1667 = sheenVelvetBSDF(throughput_9, _S1644, _S1646, _S1433.material, _S1659);
                            density_6 = _S1666;
                            chain_throughput_1 = _S1667;
                            break;
                        }
                    case 6U:
                        {
                            ToonProfile _S1668 = toonProfile(_S1644, _S1646, _S1433.material);
                            float _S1669 = toonPDF(throughput_9, _S1646, _S1668, _S1659);
                            float3  _S1670 = toonBSDF(throughput_9, _S1646, _S1668, _S1659);
                            density_6 = _S1669;
                            chain_throughput_1 = _S1670;
                            break;
                        }
                    default:
                        {
                            float _S1671 = reflectPDF(_S1661, _S1659);
                            float3  _S1672 = reflectBSDF(throughput_9, _S1646, _S1649, _S1650, _S1659);
                            density_6 = _S1671;
                            chain_throughput_1 = _S1672;
                            break;
                        }
                    }
                    bool _S1673 = density_6 > 0.0f;
                    if(_S1673)
                    {
                        SampleBSDF _S1674 = SampleBSDF_x24init_0(throughput_9, chain_throughput_1, surface_12.random_state, _S1653, b_9, density_6);
                        lobe_5 = _S1674;
                    }
                }
            }
            bool _S1675 = b_9 == 0U;
            if(_S1675)
            {
                _S1587 = true;
            }
            else
            {
                _S1587 = b_9 == 4U;
            }
            if(_S1587)
            {
                _S1588 = true;
            }
            else
            {
                _S1588 = b_9 == 6U;
            }
            if(_S1457)
            {
                _S1589 = false;
            }
            else
            {
                bool _S1676 = !_S1588;
                if(_S1676)
                {
                    bool _S1677 = (_S1433.material.roughness) == 0.0f;
                    if(_S1677)
                    {
                        _S1589 = true;
                    }
                    else
                    {
                        bool _S1678 = b_9 == 1U;
                        if(_S1678)
                        {
                            _S1589 = (_S1450.x) == (_S1450.y);
                        }
                        else
                        {
                            _S1589 = false;
                        }
                    }
                }
                else
                {
                    _S1589 = false;
                }
            }
            bool _S1679 = !_S1457;
            if(_S1679)
            {
                _S1590 = b_9 == 1U;
            }
            else
            {
                _S1590 = false;
            }
            if(_S1590)
            {
                straight_0 = (_S1433.material.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_0)
            {
                _S1591 = _S1679;
            }
            else
            {
                _S1591 = false;
            }
            if(_S1591)
            {
                _S1592 = b_9 == 1U;
            }
            else
            {
                _S1592 = false;
            }
            if(_S1592)
            {
                _S1593 = (_S1450.x) == (_S1450.y);
            }
            else
            {
                _S1593 = false;
            }
            BSDFMaterial _S1680 = _S1433.material;
            bool _S1681 = isTranslucent_0(&_S1680);
            if(_S1681)
            {
                _S1594 = _S1675;
            }
            else
            {
                _S1594 = false;
            }
            if(_S1594)
            {
                _S1595 = (dot_0(throughput_9, surface_12.geometry_n)) < 0.0f;
            }
            else
            {
                _S1595 = false;
            }
            if(nee_0)
            {
                _S1596 = !_S1589;
            }
            else
            {
                _S1596 = false;
            }
            if(_S1596)
            {
                _S1597 = !wrong_side_0;
            }
            else
            {
                _S1597 = false;
            }
            if(_S1597)
            {
                float _S1682 = (&lobe_5)->pdf;
                float3  _S1683 = (&ray_2)->origin;
                float3  _S1684 = _slang_select(_S1462, _S1252,_S1434.smooth_n);
                float3  _S1685 = (&ray_2)->origin;
                FKSurface _S1686 = surface_12;
                float3  _S1687 = - _S1434.smooth_n;
                float3  _S1688 = _slang_select(_S1595, _S1687,_S1434.smooth_n);
                NEEVertex _S1689 = NEEVertex_x24init_0(false, _S1682, _S1683, _S1684, _S1685 + make_float3 (_S1686.geometry_offset) * _S1688);
                nee_vertex_0 = _S1689;
            }
            else
            {
                if(_S1457)
                {
                    _S1598 = true;
                }
                else
                {
                    bool _S1690 = b_9 != 1U;
                    if(_S1690)
                    {
                        _S1598 = true;
                    }
                    else
                    {
                        _S1598 = (_S1450.x) != (_S1450.y);
                    }
                }
                if(_S1598)
                {
                    (&nee_vertex_0)->none = true;
                }
            }
            bool _S1691 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1691)
            {
                if(_S1588)
                {
                    _S1598 = true;
                }
                else
                {
                    _S1598 = ((&lobe_5)->pdf * (&prev_0)->cos / ((&hit_4)->distance * (&hit_4)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S1598 = false;
            }
            bool _S1692 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1692)
            {
                if(_S1588)
                {
                    _S1599 = true;
                }
                else
                {
                    _S1599 = (_S1433.material.roughness) >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1599 = false;
            }
            if(_S1493)
            {
                bool _S1693 = !_S1598;
                if(_S1693)
                {
                    return _S1253;
                }
                bool _S1694 = _S1258 != 1U;
                if(_S1694)
                {
                    _S1600 = _S1258 != 2U;
                }
                else
                {
                    _S1600 = false;
                }
                if(_S1600)
                {
                    if(_S1501)
                    {
                        passes_0 = _S1266;
                    }
                    else
                    {
                        passes_0 = false;
                    }
                    if(passes_0)
                    {
                        float _S1695 = (&lobe_5)->pdf;
                        float _S1696 = _slang_select(nee_0, _S1695,0.0f);
                        float _S1697 = escapeWeight_0(_S1696, _S1611);
                        density_6 = _S1697;
                    }
                    else
                    {
                        density_6 = 1.0f;
                    }
                    return Shift_x24init_0(throughput_7 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf)) * r_8->radiance * make_float3 (density_6) / make_float3 (r_8->jac), density_4 * (&lobe_5)->pdf / r_8->jac);
                }
                float3  _S1698 = throughput_7 * make_float3 ((&lobe_5)->pdf);
                float _S1699 = density_4 * (&lobe_5)->pdf;
                throughput_10 = _S1698;
                density_6 = _S1699;
            }
            else
            {
                throughput_10 = throughput_7;
                density_6 = density_4;
            }
            uint _S1700 = (fcptLayers((hit_4)));
            bool _S1701 = _S1700 > 1U;
            if(_S1701)
            {
                _S1600 = (b_9 == 1U) != passes_0;
            }
            else
            {
                _S1600 = false;
            }
            if(viewed_1)
            {
                _S1601 = _S1600;
            }
            else
            {
                _S1601 = false;
            }
            if(_S1601)
            {
                return _S1253;
            }
            if(replay_1)
            {
                _S1602 = b_6 <= _S1270;
            }
            else
            {
                _S1602 = false;
            }
            if(_S1602)
            {
                _S1603 = _S1432;
            }
            else
            {
                _S1603 = false;
            }
            if(_S1603)
            {
                _S1604 = _S1598;
            }
            else
            {
                _S1604 = false;
            }
            if(_S1604)
            {
                _S1605 = true;
            }
            else
            {
                if(viewed_1)
                {
                    _S1605 = !_S1599;
                }
                else
                {
                    _S1605 = false;
                }
            }
            if(_S1605)
            {
                return _S1253;
            }
            if(viewed_1)
            {
                float3  _S1702 = throughput_10 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf));
                float _S1703 = (&lobe_5)->pdf;
                throughput_11 = _S1702;
                sky_pdf_2 = _S1703;
            }
            else
            {
                float3  _S1704 = throughput_10 * max_0((&lobe_5)->throughput, _S1252);
                throughput_11 = _S1704;
                sky_pdf_2 = density_6;
            }
            if(_S1467)
            {
                _S1606 = !_S1481;
            }
            else
            {
                _S1606 = false;
            }
            if(_S1606)
            {
                _S1607 = _S1432;
            }
            else
            {
                _S1607 = false;
            }
            bool _S1705;
            if(_S1607)
            {
                _S1705 = _S1598;
            }
            else
            {
                _S1705 = false;
            }
            if(_S1705)
            {
                chain_0 = here_0;
                uint _S1706 = insertBits_0((&chain_0)->path, b_9, 18U, 3U);
                uint _S1707 = _slang_select(nee_0, 1U,0U);
                uint _S1708 = insertBits_0(_S1706, _S1707, 21U, 1U);
                (&chain_0)->path = _S1708;
                float _S1709 = (&chain_0)->jac * (&lobe_5)->pdf;
                (&chain_0)->jac = _S1709;
                (&chain_0)->dir = throughput_9;
                chain_throughput_1 = throughput_11;
            }
            else
            {
                chain_throughput_1 = chain_throughput_0;
            }
            FKSurface _S1710 = surface_12;
            Vertex _S1711 = Vertex_x24init_0(_S1599, b_9, (&lobe_5)->pdf, (F32_abs((dot_0(surface_12.geometry_n, throughput_9)))), is_inside_6);
            prev_0 = _S1711;
            float _S1712 = (&lobe_5)->pdf;
            bool _S1713 = b_9 == 1U;
            bool _S1714;
            if(_S1713)
            {
                _S1714 = (_S1450.x) == (_S1450.y);
            }
            else
            {
                _S1714 = false;
            }
            float sky_pdf_3 = _slang_select(_S1714, sky_pdf_0,_S1712);
            float _S1715 = _slang_select(_S1457, 0.0f,sky_pdf_3);
            float _S1716 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_5)->pdf))))), (3.14159274101257324f)));
            bool _S1717 = !_S1589;
            float _S1718 = _slang_select(_S1717, _S1716,0.0f);
            float _S1719 = spread_1 + _S1718;
            bool _S1720;
            if(refracted_4)
            {
                _S1720 = !_S1595;
            }
            else
            {
                _S1720 = false;
            }
            bool is_inside_7;
            if(_S1720)
            {
                bool _S1721 = !is_inside_6;
                is_inside_7 = _S1721;
            }
            else
            {
                is_inside_7 = is_inside_6;
            }
            FKSurface _S1722 = surface_12;
            bool _S1723 = boundsVolume_0(&_S1722);
            bool _S1724;
            if(_S1723)
            {
                _S1724 = !_S1600;
            }
            else
            {
                _S1724 = false;
            }
            if(_S1724)
            {
                FKSurface faced_2 = surface_12;
                float3  _S1725 = - _S1710.geometry_n;
                float3  _S1726 = _slang_select(turned_1, _S1725,_S1710.geometry_n);
                (&faced_2)->geometry_n = _S1726;
                FKMedium _S1727 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S1728 = (fcptOutsideMedium((hit_4)));
                FKSurface _S1729 = faced_2;
                FKMedium _S1730 = _S1727;
                FKMedium _S1731 = _S1728;
                MediumSides _S1732 = mediumSides_0(&_S1729, &_S1730, filling_2, (&ray_2)->unit_direction, &_S1731);
                bool _S1733 = ((dot_0(throughput_9, _S1710.geometry_n)) > 0.0f) == ((dot_0(_S1710.geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S1734 = _slang_select(_S1733, _S1732.front.scatter,_S1732.behind.scatter);
                scatter_in_0 = _S1734;
                float3  _S1735 = _slang_select(_S1733, _S1732.front.extinction,_S1732.behind.extinction);
                extinction_in_0 = _S1735;
                float _S1736 = _slang_select(_S1733, _S1732.front.g,_S1732.behind.g);
                g_in_0 = _S1736;
                uint _S1737 = _S1732.fillings.x;
                uint _S1738 = _S1732.fillings.y;
                uint _S1739 = _slang_select(_S1733, _S1738,_S1737);
                bool _S1740 = (fcptVaryingUsed());
                uint _S1741 = _slang_select(_S1740, _S1739,4294967295U);
                filling_2 = _S1741;
            }
            (&ray_2)->unit_direction = throughput_9;
            bool _S1742 = !_S1600;
            if(_S1742)
            {
                FKSurface _S1743 = surface_12;
                float _S1744 = _slang_select(straight_0, 0.0f,_S1743.geometry_offset);
                float3  _S1745 = - _S1434.smooth_n;
                bool _S1746 = is_inside_7 != _S1595;
                float3  _S1747 = _slang_select(_S1746, _S1745,_S1434.smooth_n);
                float3  _S1748 = (&ray_2)->origin + make_float3 (_S1744) * _S1747;
                (&ray_2)->origin = _S1748;
            }
            throughput_10 = throughput_11;
            chain_throughput_0 = chain_throughput_1;
            density_6 = sky_pdf_2;
            passes_0 = _S1600;
            viewed_1 = _S1593;
            sky_pdf_2 = _S1715;
            spread_4 = _S1719;
            reconnection_0 = reconnection_1;
            is_inside_5 = is_inside_7;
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
            is_inside_5 = is_inside_6;
        }
        uint _S1749 = (fcptMaxBounces());
        bool _S1750 = b_6 >= _S1749;
        if(_S1750)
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
                uint _S1751 = (fcptMaxBounces());
                wrong_side_0 = b_6 > _S1751;
            }
            refracted_4 = wrong_side_0;
        }
        else
        {
            refracted_4 = false;
        }
        if(replay_1)
        {
            wrong_side_0 = refracted_4;
        }
        else
        {
            wrong_side_0 = false;
        }
        if(wrong_side_0)
        {
            return _S1253;
        }
        float density_7;
        if(_S1467)
        {
            if(_S1401)
            {
                float3  _S1752 = throughput_10 * emission_1;
                Reservoir candidate_8 = chain_0;
                uint _S1753 = extractBits_0((&chain_0)->path, 10U, 2U);
                bool _S1754 = _S1753 == 1U;
                if(_S1754)
                {
                    float3  _S1755 = safeDivide(_S1752, chain_throughput_0);
                    (&candidate_8)->radiance = _S1755;
                }
                Reservoir _S1756 = withEnd(candidate_8, 2U, b_6, _S1752);
                offer(sel_7, _S1756, _S1752 * make_float3 (scale_3) / make_float3 (density_6));
            }
            if(_S1401)
            {
                _S1540 = true;
            }
            else
            {
                _S1540 = scatter_2;
            }
            if(_S1540)
            {
                float _S1757 = survivalProbability(abs_0(throughput_10), density_6);
                density_7 = _S1757;
            }
            else
            {
                density_7 = 1.0f;
            }
            uint _S1758 = stream(_S1282, b_6 + 128U);
            Random _S1759 = pcg(_S1758);
            bool _S1760 = density_7 < (_S1759.value);
            if(_S1760)
            {
                _S1587 = true;
            }
            else
            {
                _S1587 = refracted_4;
            }
            if(_S1587)
            {
                break;
            }
            float _S1761 = density_6 * density_7;
            density_7 = _S1761;
        }
        else
        {
            density_7 = density_6;
        }
        uint _S1762 = layer_0 ^ 1U;
        uint _S1763 = _slang_select(passes_0, _S1762,0U);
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
            uint _S1764 = b_9 + 1U;
            b_6 = _S1764;
            layer_0 = _S1763;
            continue;
        }
        FKRay _S1765 = ray_2;
        float _S1766 = distance_1(reconnection_0, (&ray_2)->origin) * 1.0010000467300415f;
        if(replay_1)
        {
            _S1540 = _S1494;
        }
        else
        {
            _S1540 = false;
        }
        if(_S1540)
        {
            _S1587 = _S1257 == 1U;
        }
        else
        {
            _S1587 = false;
        }
        float _S1767 = _slang_select(_S1587, _S1766,4.294967296e+09f);
        bool _S1768 = !_S1457;
        if(straight_0)
        {
            _S1588 = true;
        }
        else
        {
            _S1588 = _S1457;
        }
        FKHit _S1769;
        if(_S1588)
        {
            _S1769 = hit_4;
        }
        else
        {
            _S1769 = _S1511;
        }
        FKHit _S1770 = (fcptTraverseInstanceBVH((_S1765), (_S1407), (_S1767), (_S1768), (_S1769), (viewed_1)));
        hit_4 = _S1770;
        if(replay_1)
        {
            _S1589 = _S1494;
        }
        else
        {
            _S1589 = false;
        }
        if(_S1589)
        {
            _S1590 = _S1257 == 1U;
        }
        else
        {
            _S1590 = false;
        }
        if(_S1590)
        {
            _S1591 = ((&hit_4)->instance_index) == (_S1271.instance_index);
        }
        else
        {
            _S1591 = false;
        }
        if(_S1591)
        {
            _S1592 = ((&hit_4)->triangle_index) == (_S1271.triangle_index);
        }
        else
        {
            _S1592 = false;
        }
        if(_S1592)
        {
            (&hit_4)->uv = _S1271.uv;
            float _S1771 = distance_1(reconnection_0, (&ray_2)->origin);
            (&hit_4)->distance = _S1771;
        }
        if(replay_1)
        {
            _S1593 = _S1494;
        }
        else
        {
            _S1593 = false;
        }
        if(_S1593)
        {
            _S1594 = _S1257 == 3U;
        }
        else
        {
            _S1594 = false;
        }
        if(_S1594)
        {
            _S1595 = ((&hit_4)->instance_index) != 4294967295U;
        }
        else
        {
            _S1595 = false;
        }
        if(_S1595)
        {
            return _S1253;
        }
        Reservoir _S1772 = chain_0;
        uint _S1773 = filling_2;
        for(;;)
        {
            bool _S1774 = (fcptVaryingUsed());
            if(_S1774)
            {
                _S1596 = _S1773 != 4294967295U;
            }
            else
            {
                _S1596 = false;
            }
            float _S1775;
            if(_S1596)
            {
                float _S1776 = (fcptMajorant((_S1773)));
                _S1775 = _S1776;
            }
            else
            {
                _S1775 = (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f;
            }
            if(replay_1)
            {
                _S1597 = _S1494;
            }
            else
            {
                _S1597 = false;
            }
            if(_S1597)
            {
                _S1598 = _S1257 == 1U;
            }
            else
            {
                _S1598 = false;
            }
            if(_S1598)
            {
                _S1599 = _S1775 > 0.0f;
            }
            else
            {
                _S1599 = false;
            }
            if(_S1599)
            {
                ended_0 = _S1253;
                sky_pdf_1 = sky_pdf_2;
                spread_2 = spread_4;
                width_4 = width_3;
                density_3 = density_7;
                throughput_11 = throughput_10;
                b_9 = b_6;
                _S1600 = true;
                break;
            }
            bool _S1777 = (&prev_0)->rough;
            if(_S1777)
            {
                _S1600 = !(_S1775 > 0.0f);
            }
            else
            {
                _S1600 = false;
            }
            (&prev_0)->rough = _S1600;
            uint _S1778 = b_6 + 320U;
            bool _S1779 = b_6 == 4294967295U;
            uint _S1780 = _slang_select(_S1779, 384U,_S1778);
            uint _S1781 = stream(_S1282, _S1780);
            uint tracking_1 = _S1781;
            weight_1 = throughput_3;
            glowed_0 = _S1252;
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
                    _S1251 = int(2);
                    break;
                }
                uint _S1782 = b_9 + 320U;
                bool _S1783 = b_9 == 4294967295U;
                uint _S1784 = _slang_select(_S1783, 384U,_S1782);
                uint _S1785 = stream(_S1282, _S1784);
                Random _S1786 = pcg(_S1785);
                float _S1787 = - (F32_log((1.0f - _S1786.value))) / _S1775;
                if(_S1596)
                {
                    float3  _S1788 = (&ray_2)->origin;
                    float3  _S1789 = (&ray_2)->unit_direction;
                    float _S1790 = (&hit_4)->distance;
                    uint _S1791 = _slang_select(_S1783, 0U,b_9);
                    uint _S1792 = (&prev_0)->lobe;
                    uint _S1793 = _slang_select(_S1783, 3U,_S1792);
                    float _S1794 = (fcptTrackMedium((_S1773), (_S1788), (_S1789), (_S1790), (&tracking_1), (&weight_1), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1791), (_S1793), (_S1783)));
                    spread_3 = _S1794;
                }
                else
                {
                    spread_3 = _S1787;
                }
                bool _S1795 = !(spread_3 < ((&hit_4)->distance));
                if(_S1795)
                {
                    _S1251 = int(2);
                    break;
                }
                if(_S1596)
                {
                    _S1601 = _S1467;
                }
                else
                {
                    _S1601 = false;
                }
                if(_S1601)
                {
                    uint _S1796 = b_9 + 1U;
                    uint _S1797 = (fcptMaxBounces());
                    _S1602 = _S1796 <= _S1797;
                }
                else
                {
                    _S1602 = false;
                }
                if(_S1602)
                {
                    float3  _S1798 = throughput_11 * glowed_0 / make_float3 (density_3);
                    float3  _S1799 = sel_7->glow + _S1798;
                    sel_7->glow = _S1799;
                }
                else
                {
                }
                glowed_0 = _S1252;
                uint b_10 = b_9 + 1U;
                uint _S1800 = (fcptMaxBounces());
                bool _S1801 = b_10 > _S1800;
                if(_S1801)
                {
                    _S1251 = int(1);
                    ended_0 = _S1253;
                    spread_3 = spread_2;
                    width_5 = width_4;
                    throughput_9 = throughput_11;
                    b_7 = b_10;
                    break;
                }
                float3  _S1802 = (&ray_2)->origin + make_float3 (spread_3) * (&ray_2)->unit_direction;
                (&ray_2)->origin = _S1802;
                float3  _S1803 = flightWeight_0(scatter_in_0, extinction_in_0, _S1775, spread_3, true);
                float3  _S1804 = weight_1;
                float3  _S1805 = _slang_select(_S1596, _S1804,_S1803);
                float3  throughput_12 = throughput_11 * _S1805;
                uint _S1806 = stream(_S1282, b_10 + 320U);
                tracking_1 = _S1806;
                weight_1 = throughput_3;
                float width_7 = width_4 + spread_2 * spread_3;
                float _S1807 = spread_2 + 3.14159274101257324f;
                if(_S1467)
                {
                    _S1603 = true;
                }
                else
                {
                    bool _S1808 = b_10 == _S1270;
                    if(_S1808)
                    {
                        _S1603 = !_S1596;
                    }
                    else
                    {
                        _S1603 = false;
                    }
                }
                TreeSample light_4;
                if(_S1603)
                {
                    float3  _S1809 = (&ray_2)->origin;
                    float3  _S1810 = (&ray_2)->unit_direction;
                    float3  _S1811 = (&ray_2)->unit_direction;
                    uint _S1812 = stream(_S1282, b_10 + 64U);
                    float3  _S1813 = extinction_in_0;
                    float3  _S1814 = extinction_in_0;
                    uint2  _S1815 = make_uint2 (_S1773);
                    float3  _S1816 = (&ray_2)->unit_direction;
                    uint _S1817 = arrivalLobe_0(b_10, (&prev_0)->lobe);
                    FKHit _S1818 = _S1511;
                    ShadowContext _S1819 = ShadowContext_x24init_0(_S1813, _S1814, _S1815, _S1816, b_10, _S1817, false, spread_3, width_7, &_S1818, false);
                    ShadowContext _S1820 = _S1819;
                    TreeSample _S1821 = sampleLightTree_0(_S1809, _S1810, _S1811, 0.0f, true, _S1812, &_S1820);
                    light_4 = _S1821;
                }
                else
                {
                    light_4 = _S1508;
                }
                float _S1822 = phaseHG_0(g_in_0, dot_0((&ray_2)->unit_direction, light_4.dir));
                uint _S1823 = (fcptMaxBounces());
                bool _S1824 = b_10 < _S1823;
                if(_S1824)
                {
                    _S1604 = (light_4.density) > 0.0f;
                }
                else
                {
                    _S1604 = false;
                }
                float _S1825 = _slang_select(_S1604, _S1822,0.0f);
                float3  _S1826 = throughput_12 * light_4.radiance;
                float _S1827 = powerHeuristic(light_4.density, _S1825);
                float3  _S1828 = _S1826 * make_float3 (_S1822 * _S1827);
                float3  _S1829 = _slang_select(_S1603, _S1828,_S1252);
                if(replay_1)
                {
                    _S1605 = b_10 == _S1270;
                }
                else
                {
                    _S1605 = false;
                }
                if(_S1605)
                {
                    bool _S1830 = _S1257 == 2U;
                    if(_S1830)
                    {
                        float _S1831 = resamplingTarget(_S1829);
                        _S1606 = _S1831 > 0.0f;
                    }
                    else
                    {
                        _S1606 = false;
                    }
                    if(_S1606)
                    {
                        Shift _S1832 = Shift_x24init_0(_S1829, 1.0f);
                        _S1251 = int(1);
                        ended_0 = _S1832;
                        spread_3 = _S1807;
                        width_5 = width_7;
                        throughput_9 = throughput_12;
                        b_7 = b_10;
                        break;
                    }
                    _S1251 = int(1);
                    ended_0 = _S1253;
                    spread_3 = _S1807;
                    width_5 = width_7;
                    throughput_9 = throughput_12;
                    b_7 = b_10;
                    break;
                }
                if(replay_1)
                {
                    uint _S1833 = (fcptMaxBounces());
                    _S1606 = b_10 >= _S1833;
                }
                else
                {
                    _S1606 = false;
                }
                if(_S1606)
                {
                    _S1251 = int(1);
                    ended_0 = _S1253;
                    spread_3 = _S1807;
                    width_5 = width_7;
                    throughput_9 = throughput_12;
                    b_7 = b_10;
                    break;
                }
                if(_S1467)
                {
                    Reservoir candidate_9 = _S1772;
                    uint _S1834 = extractBits_0(_S1772.path, 10U, 2U);
                    bool _S1835 = _S1834 == 1U;
                    if(_S1835)
                    {
                        float3  _S1836 = safeDivide(_S1829, chain_throughput_0);
                        (&candidate_9)->radiance = _S1836;
                    }
                    else
                    {
                        uint _S1837 = insertBits_0(0U, b_10 + 1U, 5U, 5U);
                        uint _S1838 = insertBits_0(_S1837, 2U, 10U, 2U);
                        (&candidate_9)->path = _S1838;
                    }
                    Reservoir _S1839 = withEnd(candidate_9, 0U, b_10, _S1829);
                    offer(sel_7, _S1839, _S1829 * make_float3 (scale_3) / make_float3 (density_3));
                    float _S1840 = survivalProbability(abs_0(throughput_12), density_3);
                    uint _S1841 = stream(_S1282, b_10 + 128U);
                    Random _S1842 = pcg(_S1841);
                    bool _S1843 = _S1840 < (_S1842.value);
                    if(_S1843)
                    {
                        _S1607 = true;
                    }
                    else
                    {
                        uint _S1844 = (fcptMaxBounces());
                        _S1607 = b_10 >= _S1844;
                    }
                    if(_S1607)
                    {
                        _S1251 = int(1);
                        ended_0 = _S1253;
                        spread_3 = _S1807;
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
                uint _S1846 = stream(_S1282, b_10);
                float3  _S1847 = samplePhase_0(g_in_0, (&ray_2)->unit_direction, _S1846, &phase_pdf_1);
                (&ray_2)->unit_direction = _S1847;
                NEEVertex _S1848 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_2)->origin, _S1252, (&ray_2)->origin);
                nee_vertex_0 = _S1848;
                Vertex _S1849 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_5);
                prev_0 = _S1849;
                float _S1850 = (&prev_0)->pdf;
                FKRay _S1851 = ray_2;
                FKHit _S1852 = (fcptTraverseInstanceBVH((_S1851), (true), (4.294967296e+09f), (false), (_S1511), (false)));
                hit_4 = _S1852;
                b_9 = b_10;
                throughput_11 = throughput_12;
                spread_2 = _S1807;
                width_4 = width_7;
                sky_pdf_1 = _S1850;
            }
            if(_S1251 != int(2))
            {
                spread_2 = spread_3;
                width_4 = width_5;
                throughput_11 = throughput_9;
                b_9 = b_7;
                _S1600 = true;
                break;
            }
            ended_0 = _S1253;
            _S1600 = false;
            break;
        }
        if(_S1600)
        {
            return ended_0;
        }
        if(viewed_1)
        {
            _S1601 = b_9 == b_6;
        }
        else
        {
            _S1601 = false;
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
                bool _S1859 = b_9 == _S1270;
                if(_S1859)
                {
                    passes_0 = _S1257 == 3U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    return Shift_x24init_0(_S1858 * make_float3 (_S1856) / make_float3 (r_8->jac), density_3 / r_8->jac);
                }
                if(_S1269)
                {
                    passes_0 = _S1266;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = b_9 == _S1255;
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
                return _S1253;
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
            _S1602 = filling_2 != 4294967295U;
        }
        else
        {
            _S1602 = false;
        }
        if(_S1602)
        {
            if(_S1467)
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
        viewed_0 = _S1601;
        width_3 = _S1882;
        throughput_2 = throughput_9;
        density_2 = density_3;
        sky_pdf_0 = sky_pdf_1;
        spread_1 = spread_2;
        uint _S1764 = b_9 + 1U;
        b_6 = _S1764;
        layer_0 = _S1763;
    }
    return _S1253;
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
        *_slang_vector_get_element_ptr(&result_16, i_28) = (F32_tan((_slang_vector_get_element(x_28, i_28))));
        i_28 = i_28 + int(1);
    }
    return result_16;
}

static __device__ float3  acos_0(float3  x_29)
{
    float3  result_17;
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
        *_slang_vector_get_element_ptr(&result_17, i_29) = (F32_acos((_slang_vector_get_element(x_29, i_29))));
        i_29 = i_29 + int(1);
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
    float3  _S1922 = acos_0(min_1(abs_0(make_float3 (_S1918, _S1920, dot_0(geometry_n_4, _S1921))), make_float3 (1.0f)));
    float3  _S1923 = clamp_2(tan_0(_S1922), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_1(dot_0(_S1916 * _S1923, uvw_0), 0.0f, _S1915 * 0.125f);
}

__device__ float3  straightThrough(BSDFMaterial material_21)
{
    return make_float3 (material_21.transmission * (1.0f - material_21.metallic)) * sqrt_0(material_21.albedo);
}

__device__ float hairRow(float3  in_dir_10, float3  t_26, float3  out_dir_3, uint p_15, float w_19, float alpha_10, uint nt_0)
{
    uint _S1924 = p_15 % 4U;
    float _S1925 = w_19 * HAIR_WIDTHS_0[_S1924];
    float _S1926 = (F32_asin((clamp_1(dot_0(out_dir_3, t_26), -1.0f, 1.0f)))) - (F32_asin((clamp_1(dot_0(in_dir_10, t_26), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S1924] * alpha_10;
    return ((F32_asinh((_S1926 / _S1925))) / (F32_asinh((3.14159274101257324f / _S1925))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_11, float3  t_27, float3  out_dir_4, uint np_0)
{
    float3  _S1927 = worldToTangent(out_dir_4, t_27);
    float3  _S1928 = worldToTangent(in_dir_11, t_27);
    return (F32_frac((((F32_atan2((_S1927.z), (_S1927.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S1928.z), (1.17549435082228751e-38f - _S1928.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_12, float3  t_28, uint p_16, float row_0, float column_0, float w_20, float alpha_11, uint nt_1, uint np_1)
{
    float3  _S1929 = worldToTangent(in_dir_12, t_28);
    uint _S1930 = p_16 % 4U;
    float _S1931 = w_20 * HAIR_WIDTHS_0[_S1930];
    float _S1932 = (F32_asin((clamp_1(dot_0(in_dir_12, t_28), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S1930] * alpha_11 + _S1931 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S1931))))));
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
