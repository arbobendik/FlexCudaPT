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

static __device__ bool seedDomain_0(int2  p_10, uint seed_3, Domain * dom_4)
{
    bool _S172 = (fcptStoredDomainInitial((p_10), (seed_3), (dom_4)));
    return _S172;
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
    FKRay _S173;
    (&_S173)->origin = origin_0;
    (&_S173)->unit_direction = unit_direction_0;
    return _S173;
}

static __device__ float3  skyRadiance_0(float3  origin_1, FKSurface * surface_0, bool is_inside_1, float3  dir_1, ShadowContext * context_0, uint random_state_0)
{
    bool _S174 = wrongSide_0(is_inside_1, false, dir_1, surface_0->geometry_n);
    bool _S175 = is_inside_1 != _S174;
    float _S176 = surface_0->geometry_offset;
    float3  _S177 = surface_0->smooth_n;
    float3  _S178 = - surface_0->smooth_n;
    float3  _S179 = _slang_select(_S175, _S178,_S177);
    FKRay _S180 = Ray_x24init_0(origin_1 + make_float3 (_S176) * _S179, dir_1);
    bool _S181 = (dot_0(context_0->side, dir_1)) > 0.0f;
    bool _S182 = (fcptWorldReadsPath());
    float3  _S183;
    if(_S182)
    {
        _S183 = make_float3 (1.0f);
    }
    else
    {
        float3  _S184 = (fcptEnvMapSample((dir_1), (0U), (3U)));
        _S183 = _S184;
    }
    float3  _S185 = context_0->extinction_behind;
    float3  _S186 = context_0->extinction_front;
    float3  _S187 = _slang_select(_S181, _S186,_S185);
    uint _S188 = context_0->fillings.x;
    uint _S189 = context_0->fillings.y;
    uint _S190 = _slang_select(_S181, _S189,_S188);
    uint _S191 = context_0->depth;
    uint _S192 = context_0->lobe;
    bool _S193 = context_0->surface;
    bool _S194;
    if(_S193)
    {
        _S194 = !context_0->fiber;
    }
    else
    {
        _S194 = false;
    }
    float _S195 = context_0->length;
    float _S196 = context_0->width;
    FKHit _S197 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    float3  _S198 = (fcptShadowTransmittanceIn((_S180), (4.294967296e+09f), (_S187), (_S190), (random_state_0), (_S191), (_S192), (_S194), (_S195), (_S196), (_S197), (_S197)));
    return _S183 * _S198;
}

static __device__ uint searchCDF_0(uint2  start_4, uint2  step_0, uint count_1, float u_0)
{
    uint _S199 = count_1 - 1U;
    uint low_0 = 0U;
    uint high_0 = _S199;
    for(;;)
    {
        if(low_0 < high_0)
        {
        }
        else
        {
            break;
        }
        uint _S200 = (low_0 + high_0) / 2U;
        float4  _S201 = (fcptEnvironmentCdf((start_4 + step_0 * make_uint2 (_S200))));
        bool _S202 = (_S201.x) > u_0;
        if(_S202)
        {
            high_0 = _S200;
        }
        else
        {
            uint _S203 = _S200 + 1U;
            low_0 = _S203;
        }
    }
    return low_0;
}

static __device__ float3  skyFrame_0(float3  dir_2)
{
    float3  _S204 = make_float3 (- dir_2.x, dir_2.z, dir_2.y);
    bool _S205 = ((true));
    float3  _S206 = _slang_select(_S205, _S204,dir_2);
    return _S206;
}

__device__ float shadowLength(float3  shadow_0)
{
    return length_0(shadow_0) * 0.99989998340606689f;
}

static __device__ float3  lightTransmittance_0(float3  origin_2, float3  smooth_n_0, float geometry_offset_0, float3  light_dir_0, ShadowContext * context_1, uint random_state_1, FKHit * light_0)
{
    float3  _S207 = ((((light_dir_0)) * make_float3(rnorm3df(((light_dir_0)).x, ((light_dir_0)).y, ((light_dir_0)).z))));
    bool _S208 = (dot_0(smooth_n_0, _S207)) < 0.0f;
    if(_S208)
    {
        return make_float3 (0.0f);
    }
    float3  _S209 = make_float3 (geometry_offset_0) * smooth_n_0;
    float3  _S210 = origin_2 + _S209;
    FKRay _S211 = Ray_x24init_0(_S210, _S207);
    bool _S212 = (dot_0(context_1->side, light_dir_0 + _S209)) > 0.0f;
    float _S213 = shadowLength(light_dir_0);
    float3  _S214 = context_1->extinction_behind;
    float3  _S215 = context_1->extinction_front;
    float3  _S216 = _slang_select(_S212, _S215,_S214);
    uint _S217 = context_1->fillings.x;
    uint _S218 = context_1->fillings.y;
    uint _S219 = _slang_select(_S212, _S218,_S217);
    uint _S220 = context_1->depth;
    uint _S221 = context_1->lobe;
    bool _S222 = context_1->surface;
    bool _S223;
    if(_S222)
    {
        _S223 = !context_1->fiber;
    }
    else
    {
        _S223 = false;
    }
    float _S224 = context_1->length;
    float _S225 = context_1->width;
    FKHit _S226;
    if(context_1->fiber)
    {
        _S226 = context_1->own;
    }
    else
    {
        _S226 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    }
    float3  _S227 = (fcptShadowTransmittanceIn((_S211), (_S213), (_S216), (_S219), (random_state_1), (_S220), (_S221), (_S223), (_S224), (_S225), (_S226), (*light_0)));
    return _S227;
}

__device__ float sine(float c_0)
{
    return (F32_sqrt(((F32_max((1.0f - c_0 * c_0), (0.0f))))));
}

__device__ float cosSubClamped(float sin_a_0, float cos_a_0, float sin_b_0, float cos_b_0)
{
    float _S228 = cos_a_0 * cos_b_0 + sin_a_0 * sin_b_0;
    bool _S229 = cos_a_0 > cos_b_0;
    float _S230 = _slang_select(_S229, 1.0f,_S228);
    return _S230;
}

__device__ float importance(LightNode node_0, float3  p_11, float3  normal_0)
{
    float3  _S231 = (node_0.low + node_0.high) * make_float3 (0.5f);
    float3  _S232 = node_0.high - node_0.low;
    float3  _S233 = p_11 - _S231;
    float3  _S234 = ((((_S233)) * make_float3(rnorm3df(((_S233)).x, ((_S233)).y, ((_S233)).z))));
    float _S235 = dot_0(_S233, _S233);
    float _S236 = dot_0(_S232, _S232) / 4.0f;
    float _S237 = (F32_abs((dot_0(node_0.w, _S234))));
    float _S238 = sine(node_0.cos_theta_o);
    float _S239 = (F32_sqrt(((F32_max((1.0f - _S236 / _S235), (0.0f))))));
    bool _S240 = _S235 < _S236;
    float _S241 = _slang_select(_S240, -1.0f,_S239);
    float _S242 = sine(_S241);
    float _S243 = sine(_S237);
    float _S244 = cosSubClamped(_S243, _S237, _S238, node_0.cos_theta_o);
    float _S245 = sine(_S237);
    float _S246 = _S245 * node_0.cos_theta_o - _S237 * _S238;
    bool _S247 = _S237 > (node_0.cos_theta_o);
    float _S248 = _slang_select(_S247, 0.0f,_S246);
    float _S249 = cosSubClamped(_S248, _S244, _S242, _S241);
    bool _S250 = _S249 <= 0.0f;
    if(_S250)
    {
        return 0.0f;
    }
    float _S251 = - dot_0(_S234, normal_0);
    float _S252 = node_0.phi * _S249 / (F32_max((_S235), (length_0(_S232) / 2.0f)));
    float _S253 = sine(_S251);
    float _S254 = cosSubClamped(_S253, _S251, _S242, _S241);
    bool _S255 = (dot_0(normal_0, normal_0)) == 0.0f;
    float _S256 = _slang_select(_S255, 1.0f,_S254);
    return (F32_max((_S252 * _S256), (0.0f)));
}

__device__ __forceinline__ float childShare(LightNode first_0, LightNode second_0, float3  p_12, float3  normal_1, uint child_0)
{
    float _S257 = importance(first_0, p_12, normal_1);
    float _S258 = importance(second_0, p_12, normal_1);
    float2  _S259 = make_float2 (_S257, _S258);
    float _S260 = _slang_vector_get_element(_S259, child_0) / (_S257 + _S258);
    bool _S261 = _slang_vector_get_element(_S259, child_0) > 0.0f;
    float _S262 = _slang_select(_S261, _S260,0.0f);
    return _S262;
}

__device__ float sphereDensity(float3  center_0, float radius_0, float3  p_13)
{
    float3  _S263 = center_0 - p_13;
    float _S264 = radius_0 * radius_0 / dot_0(_S263, _S263);
    bool _S265 = _S264 >= 1.0f;
    if(_S265)
    {
        return 0.07957746833562851f;
    }
    return (1.0f + (F32_sqrt((1.0f - _S264)))) / (6.28318548202514648f * _S264);
}

static __device__ float3  cross_0(float3  left_0, float3  right_0)
{
    float _S266 = left_0.y;
    float _S267 = right_0.z;
    float _S268 = left_0.z;
    float _S269 = right_0.y;
    float _S270 = right_0.x;
    float _S271 = left_0.x;
    return make_float3 (_S266 * _S267 - _S268 * _S269, _S268 * _S270 - _S271 * _S267, _S271 * _S269 - _S266 * _S270);
}

__device__ float solidAngle(float probability_0, float3  normal_2, float3  toward_0)
{
    float _S272 = dot_0(toward_0, toward_0);
    return 2.0f * probability_0 * _S272 * (F32_sqrt((_S272))) / (F32_abs((dot_0(normal_2, toward_0))));
}

static __device__ float lightPdf_0(float3  origin_3, float3  smooth_n_1, float3  start_5, uint j_0, float3  light_point_0)
{
    bool _S273 = j_0 == 4294967295U;
    if(_S273)
    {
        return 0.0f;
    }
    uint4  _S274 = (fcptLightTrail((j_0)));
    uint2  _S275 = uint2 {_S274.x, _S274.y};
    uint n_0 = 0U;
    uint2  trail_0 = _S275;
    float probability_1 = 1.0f;
    for(;;)
    {
        uint4  _S276 = (fcptLightNode((n_0)));
        if((_S276.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S277 = (fcptLightSecond((n_0)));
        uint _S278 = n_0 + 1U;
        LightNode _S279 = (fcptLightBounds((_S278)));
        LightNode _S280 = (fcptLightBounds((_S277)));
        uint _S281 = trail_0.x;
        uint _S282 = _S281 & 1U;
        float _S283 = childShare(_S279, _S280, origin_3, smooth_n_1, _S282);
        float probability_2 = probability_1 * _S283;
        bool _S284 = _S282 == 1U;
        uint _S285 = _slang_select(_S284, _S277,_S278);
        uint _S286 = trail_0.y;
        uint2  _S287 = make_uint2 ((_S281 >> 1U) | (_S286 << 31U), _S286 >> 1U);
        n_0 = _S285;
        trail_0 = _S287;
        probability_1 = probability_2;
    }
    bool _S288 = (fcptSlotLeaf((n_0), (j_0)));
    bool _S289 = !_S288;
    bool _S290;
    if(_S289)
    {
        _S290 = true;
    }
    else
    {
        LightNode _S291 = (fcptLightBounds((n_0)));
        float _S292 = importance(_S291, origin_3, smooth_n_1);
        _S290 = !(_S292 > 0.0f);
    }
    if(_S290)
    {
        _S290 = true;
    }
    else
    {
        bool _S293 = (dot_0(smooth_n_1, smooth_n_1)) > 0.0f;
        if(_S293)
        {
            _S290 = !((dot_0(smooth_n_1, light_point_0 - origin_3)) > 0.0f);
        }
        else
        {
            _S290 = false;
        }
    }
    if(_S290)
    {
        return 0.0f;
    }
    uint4  _S294 = (fcptLightNode((n_0)));
    bool _S295 = (_S294.x) == 2U;
    if(_S295)
    {
        FKLight _S296 = (fcptLight((_S294.y)));
        float _S297 = sphereDensity(_S296.position, _S296.variance, start_5);
        return probability_1 * _S297;
    }
    uint _S298 = _S294.y;
    uint _S299 = (fcptTriangleOffset((_S298)));
    Matrix<float, 3, 3>  _S300 = (fcptWorldTriangle((_S298), (_S299 + _S294.z)));
    float _S301 = solidAngle(probability_1, cross_0(_S300.rows[int(1)] - _S300.rows[int(0)], _S300.rows[int(2)] - _S300.rows[int(0)]), light_point_0 - start_5);
    return _S301;
}

static __device__ float3  environment_0(float3  dir_3, uint depth_0, uint lobe_0)
{
    uint2  _S302 = (fcptEnvironmentMapSize());
    bool _S303 = all_0(_S302 > make_uint2 (1U));
    if(_S303)
    {
        float3  _S304 = (fcptEnvMapSample((dir_3), (depth_0), (lobe_0)));
        return _S304;
    }
    float3  _S305 = (fcptAmbient());
    return _S305;
}

static __device__ bool environmentMapped_0()
{
    uint2  _S306 = (fcptEnvironmentCdfSize());
    bool _S307 = !all_0(_S306 > make_uint2 (1U));
    if(_S307)
    {
        return false;
    }
    uint2  _S308 = (fcptEnvironmentMapSize());
    return all_0(_S308 > make_uint2 (1U));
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

static __device__ float environmentPdf_0(float3  dir_4)
{
    uint2  _S309 = (fcptEnvironmentCdfSize());
    uint2  _S310 = _S309 - make_uint2 (1U, 0U);
    float3  _S311 = skyFrame_0(dir_4);
    float2  _S312 = make_float2 ((F32_atan2((- _S311.z), (- _S311.x))) / 6.28318548202514648f + 0.5f, (F32_acos((clamp_1(_S311.y, -1.0f, 1.0f)))) / 3.14159274101257324f);
    float2  _S313 = make_float2 ((float)_S310.x, (float)_S310.y);
    float2  _S314 = _S312 * _S313;
    uint2  _S315 = make_uint2 ((uint)_S314.x, (uint)_S314.y);
    uint2  _S316 = min_0(_S315, _S310 - make_uint2 (1U));
    float4  _S317 = (fcptEnvironmentCdf((_S316)));
    float _S318 = _S317.y;
    uint _S319 = _S310.x;
    float4  _S320 = (fcptEnvironmentCdf((make_uint2 (_S319, _S316.y))));
    float _S321 = _S318 * _S320.y;
    return _S321 * float(_S319 * _S310.y) / (19.73921012878417969f * length_1(float2 {_S311.x, _S311.z}));
}

static __device__ float escapeWeight_0(float pdf_0, float3  dir_5)
{
    bool _S322 = pdf_0 <= 0.0f;
    bool _S323;
    if(_S322)
    {
        _S323 = true;
    }
    else
    {
        bool _S324 = environmentMapped_0();
        _S323 = !_S324;
    }
    if(_S323)
    {
        return 1.0f;
    }
    float _S325 = environmentPdf_0(dir_5);
    return pdf_0 / (pdf_0 + _S325);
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

__device__ uint stream(uint seed_4, uint index_0)
{
    uint _S326 = hash(index_0);
    uint _S327 = hash(seed_4 ^ _S326);
    return _S327;
}

__device__ uint2  noiseOffset(uint k_0, uint size_0)
{
    return ((make_uint2 (k_0 * 3242174889U, k_0 * 2447445414U) >> make_uint2 (16U)) * make_uint2 (size_0)) >> make_uint2 (16U);
}

static __device__ Random Random_x24init_0(uint state_0, float value_0)
{
    Random _S328;
    (&_S328)->state = state_0;
    (&_S328)->value = value_0;
    return _S328;
}

__device__ Random pcg(uint state_1)
{
    uint _S329 = hash(state_1);
    float value_1 = float(_S329 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S329, value_1);
}

__device__ __noinline__ Random draw(uint address_0, uint variable_0)
{
    uint _S330 = address_0 >> 22U;
    uint _S331 = _S330 / 32U;
    uint _S332 = (fkBlueNoiseSize());
    uint _S333 = variable_0 & 2147483647U;
    uint _S334 = stream(_S331, _S333);
    uint2  _S335 = make_uint2 (address_0 & 2047U, (address_0 >> 11U) & 2047U);
    uint2  _S336 = noiseOffset(_S333, _S332);
    uint2  _S337 = _S335 + _S336;
    uint2  _S338 = noiseOffset(4096U + _S331, _S332);
    uint2  _S339 = (_S337 + _S338 + make_uint2 (_S334, _S334 >> 16U)) & make_uint2 (_S332 - 1U);
    uint _S340 = (fkBlueNoise((_S339.x), (_S339.y), ((_S330 + ((_S331 * 2654435769U) >> 27U)) % 32U)));
    bool _S341 = (variable_0 & 2147483648U) != 0U;
    bool _S342 = _S340 == 4294967295U;
    if(_S342)
    {
        uint _S343 = stream(address_0, _S333);
        Random _S344 = pcg(_S343);
        if(_S341)
        {
            Random _S345 = pcg(_S344.state);
            return Random_x24init_0(address_0, _S345.value);
        }
        return Random_x24init_0(address_0, _S344.value);
    }
    uint _S346 = _S340 & 65535U;
    uint _S347 = _S340 >> 16U;
    uint _S348 = _slang_select(_S341, _S347,_S346);
    return Random_x24init_0(address_0, (float(_S348) + 0.5f) / 6.5536e+04f);
}

__device__ static const FixedArray<float, 243>  SPECTRAL_PRIMARIES_0 = { {
    0.028201999142766f, 9.99999997475242708e-07f, 0.97179698944091797f, 0.02820000052452087f, 0.0f, 0.97180002927780151f, 0.02819300070405006f, 0.0f, 0.97180700302124023f, 0.0281750001013279f, 0.0f, 0.9718250036239624f, 0.02813299931585789f, 0.0f, 0.97186702489852905f, 0.02804199978709221f, 0.0f, 0.9719579815864563f, 0.02786399982869625f, 0.0f, 0.97213602066040039f, 0.0275299996137619f, 0.0f, 0.9724699854850769f, 0.02692800015211105f, 0.0f, 0.97307199239730835f, 0.02592499926686287f, 0.0f, 0.97407501935958862f, 0.02444599941372871f, 0.0f, 0.97555398941040039f, 0.02258899994194508f, 0.0f, 0.97741097211837769f, 0.02068600058555603f, 0.0f, 0.97931402921676636f, 0.01939599961042404f, 0.0f, 0.98060399293899536f, 0.01972600072622299f, 0.0f, 0.9802740216255188f, 0.02305700071156025f, 0.0f, 0.97694301605224609f, 0.0282990001142025f, 0.00548999989405274f, 0.96621102094650269f, 0.02276800014078617f, 0.04560500010848045f, 0.93162697553634644f, 0.0118180001154542f, 0.11352799832820892f, 0.87465399503707886f, 0.00192399998195469f, 0.20037899911403656f, 0.79769700765609741f, 0.0f, 0.29692500829696655f, 0.70307499170303345f, 0.0f, 0.40064999461174011f, 0.5993499755859375f, 0.0f, 0.50742298364639282f, 0.49257698655128479f, 0.0f, 0.61289197206497192f, 0.38710799813270569f, 0.0f, 0.71311402320861816f, 0.28688600659370422f, 0.0f, 0.8042140007019043f, 0.1957859992980957f, 0.0f, 0.88220900297164917f, 0.11779099702835083f, 0.0f, 0.94313102960586548f, 0.05686900019645691f, 0.0f, 0.98336499929428101f, 0.01663500070571899f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99855601787567139f, 0.00144400005228817f, 0.0f, 0.97892600297927856f, 0.02107400074601173f, 0.03028500080108643f, 0.92923498153686523f, 0.04047999903559685f, 0.10447199642658234f, 0.84615302085876465f, 0.04937500134110451f, 0.21104000508785248f, 0.73897498846054077f, 0.04998499900102615f, 0.33820000290870667f, 0.61719298362731934f, 0.04460699856281281f, 0.47420701384544373f, 0.49019300937652588f, 0.03559999912977219f, 0.60847699642181396f, 0.3664110004901886f, 0.02511199936270714f, 0.73185497522354126f, 0.25317299365997314f, 0.01497200038284063f, 0.83687901496887207f, 0.15642799437046051f, 0.00669299997389317f, 0.91802400350570679f, 0.08053100109100342f, 0.00144499994348735f, 0.97194302082061768f, 0.02805699966847897f, 0.0f, 0.99879997968673706f, 0.00120000005699694f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999701976776123f, 9.99999997475242708e-07f, 1.99999999495048542e-06f, 0.99999499320983887f, 1.99999999495048542e-06f, 3.00000010611256585e-06f, 0.99999302625656128f, 1.99999999495048542e-06f, 4.99999987368937582e-06f, 0.99998897314071655f, 3.99999998990097083e-06f, 7.00000009601353668e-06f, 0.9999840259552002f, 6.00000021222513169e-06f, 0.00000999999974738f, 0.99997901916503906f, 0.0000079999999798f, 0.00001299999985349f, 0.99997401237487793f, 0.00000999999974738f, 0.0000159999999596f, 0.99997299909591675f, 0.00001200000042445f, 0.00001499999962107f, 0.99996697902679443f, 0.00001499999962107f, 0.00001800000063668f, 0.9999690055847168f, 0.00001499999962107f, 0.0000159999999596f, 0.9999619722366333f, 0.00001700000029814f, 0.00002099999983329f
} };
__device__ float upsample(float3  rgb_0, float wavelength_0)
{
    float _S349 = clamp_1((wavelength_0 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S350 = (U32_min((uint(_S349)), (79U)));
    uint _S351 = 3U * _S350;
    float3  _S352 = make_float3 (SPECTRAL_PRIMARIES_0[_S351], SPECTRAL_PRIMARIES_0[_S351 + 1U], SPECTRAL_PRIMARIES_0[_S351 + 2U]);
    float3  _S353 = make_float3 (SPECTRAL_PRIMARIES_0[_S351 + 3U], SPECTRAL_PRIMARIES_0[_S351 + 4U], SPECTRAL_PRIMARIES_0[_S351 + 5U]);
    return dot_0(rgb_0, _S352 + (_S353 - _S352) * make_float3 (_S349 - float(_S350)));
}

__device__ BSDFMaterial atWavelength(BSDFMaterial material_0, float wavelength_1)
{
    BSDFMaterial at_0 = material_0;
    float _S354 = upsample(material_0.albedo, wavelength_1);
    float3  _S355 = make_float3 (_S354);
    (&at_0)->albedo = _S355;
    float _S356 = upsample(material_0.emissive, wavelength_1);
    float3  _S357 = make_float3 (_S356);
    (&at_0)->emissive = _S357;
    float _S358 = upsample(material_0.absorption, wavelength_1);
    float3  _S359 = make_float3 (_S358);
    (&at_0)->absorption = _S359;
    float _S360 = upsample(material_0.specular_tint, wavelength_1);
    float3  _S361 = make_float3 (_S360);
    (&at_0)->specular_tint = _S361;
    float _S362 = upsample(material_0.translucent, wavelength_1);
    float3  _S363 = make_float3 (_S362);
    (&at_0)->translucent = _S363;
    float _S364 = upsample(material_0.sheen, wavelength_1);
    float3  _S365 = make_float3 (_S364);
    (&at_0)->sheen = _S365;
    return at_0;
}

__device__ BSDFMaterial pathMaterial(BSDFMaterial material_1, float wavelength_2)
{
    BSDFMaterial _S366;
    if(wavelength_2 > 0.0f)
    {
        BSDFMaterial _S367 = atWavelength(material_1, wavelength_2);
        _S366 = _S367;
    }
    else
    {
        _S366 = material_1;
    }
    return _S366;
}

static __device__ float3  negate_0(float3  x_13)
{
    return - x_13;
}

static __device__ float sign_0(float e_1)
{
    bool _S368 = e_1 < 0.0f;
    float _S369 = _slang_select(_S368, -1.0f,0.0f);
    bool _S370 = e_1 > 0.0f;
    float _S371 = _slang_select(_S370, 1.0f,_S369);
    return _S371;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S372;
    (&_S372)->tangent = tangent_0;
    (&_S372)->alphas = alphas_0;
    return _S372;
}

__device__ float3  tangentToWorld(float3  v_0, float3  n_1)
{
    float3  a_1 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S373 = (F32_abs((dot_0(n_1, a_1)))) > 0.9999847412109375f;
    float3  a_2;
    if(_S373)
    {
        float3  _S374 = make_float3 (1.0f, 0.0f, 0.0f);
        a_2 = _S374;
    }
    else
    {
        a_2 = a_1;
    }
    float3  _S375 = cross_0(n_1, a_2);
    float3  _S376 = ((((_S375)) * make_float3(rnorm3df(((_S375)).x, ((_S375)).y, ((_S375)).z))));
    float3  _S377 = cross_0(n_1, _S376);
    return make_float3 (v_0.x) * _S376 + make_float3 (v_0.y) * n_1 + make_float3 (v_0.z) * _S377;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_2, float3  n_i_0)
{
    float _S378 = material_2.roughness;
    float _S379 = _S378 * _S378;
    bool _S380 = (material_2.anisotropy) == 0.0f;
    bool _S381;
    if(_S380)
    {
        _S381 = true;
    }
    else
    {
        _S381 = !(_S379 > 0.0f);
    }
    if(_S381)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    float3  _S382 = material_2.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_2.tangent));
    float3  _S383 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
    bool _S384 = (dot_0(_S382, _S382)) > 0.0f;
    float3  _S385 = _slang_select(_S384, _S382,_S383);
    float3  _S386 = ((((_S385)) * make_float3(rnorm3df(((_S385)).x, ((_S385)).y, ((_S385)).z))));
    float _S387 = 6.28318548202514648f * material_2.anisotropic_rotation;
    float _S388 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_2.anisotropy))))));
    float _S389 = 1.0f / _S388;
    bool _S390 = (material_2.anisotropy) < 0.0f;
    float _S391 = _slang_select(_S390, _S389,_S388);
    return AnisotropicFrame_x24init_0(_S386 * make_float3 ((F32_cos((_S387)))) + cross_0(n_i_0, _S386) * make_float3 ((F32_sin((_S387)))), make_float2 (_S379 / _S391, _S379 * _S391));
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S392;
    (&_S392)->on = on_0;
    (&_S392)->albedo = albedo_0;
    return _S392;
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
__device__ __forceinline__ SheenProfile sheenProfile(float3  v_1, float3  n_i_1, BSDFMaterial material_3)
{
    SheenProfile _S393 = SheenProfile_x24init_0(false, 0.0f);
    float _S394 = rgb_to_greyscale(material_3.sheen);
    bool _S395 = _S394 > 0.0f;
    SheenProfile profile_0;
    if(_S395)
    {
        float _S396 = clamp_1((F32_sqrt(((F32_max((dot_0(n_i_1, v_1)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S397 = (U32_min((uint(_S396)), (22U)));
        float _S398 = (F32_sqrt((0.05000000074505806f)));
        float _S399 = (F32_sqrt((0.00999999977648258f)));
        bool _S400 = (material_3.velvet) > 0.0f;
        float _S401 = _slang_select(_S400, _S399,_S398);
        float _S402 = (clamp_1((F32_sqrt(((F32_max((material_3.sheen_roughness), (0.0f)))))), _S401, 1.0f) - _S401) / (1.0f - _S401) * 23.0f;
        uint _S403 = (U32_min((uint(_S402)), (22U)));
        uint _S404 = _S397 * 24U + _S403;
        float _S405 = _S396 - float(_S397);
        float _S406 = _S402 - float(_S403);
        if(_S400)
        {
            uint _S407 = _S404 + 24U;
            float _S408 = VELVET_ALBEDO_0[_S404] + (VELVET_ALBEDO_0[_S407] - VELVET_ALBEDO_0[_S404]) * _S405;
            uint _S409 = _S404 + 1U;
            float _S410 = VELVET_ALBEDO_0[_S409] + (VELVET_ALBEDO_0[_S407 + 1U] - VELVET_ALBEDO_0[_S409]) * _S405;
            SheenProfile _S411 = SheenProfile_x24init_0(true, _S408 + (_S410 - _S408) * _S406);
            profile_0 = _S411;
        }
        else
        {
            uint _S412 = _S404 + 24U;
            float _S413 = SHEEN_ALBEDO_0[_S404] + (SHEEN_ALBEDO_0[_S412] - SHEEN_ALBEDO_0[_S404]) * _S405;
            uint _S414 = _S404 + 1U;
            float _S415 = SHEEN_ALBEDO_0[_S414] + (SHEEN_ALBEDO_0[_S412 + 1U] - SHEEN_ALBEDO_0[_S414]) * _S405;
            SheenProfile _S416 = SheenProfile_x24init_0(true, (F32_exp((_S413 + (_S415 - _S413) * _S406))));
            profile_0 = _S416;
        }
    }
    else
    {
        profile_0 = _S393;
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
    Weights _S417;
    (&_S417)->v_dot_h = v_dot_h_0;
    (&_S417)->refracted = refracted_1;
    (&_S417)->F = F_0;
    (&_S417)->reflect_weight = reflect_weight_0;
    (&_S417)->diffuse_weight = diffuse_weight_0;
    (&_S417)->refract_weight = refract_weight_0;
    (&_S417)->p_diffuse = p_diffuse_0;
    (&_S417)->p_reflect = p_reflect_0;
    (&_S417)->p_refract = p_refract_0;
    (&_S417)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S417)->p_toon = p_toon_0;
    (&_S417)->sheen = sheen_0;
    (&_S417)->toon = toon_0;
    return _S417;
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
    float3  _S418 = make_float3 (alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z);
    float3  _S419 = ((((_S418)) * make_float3(rnorm3df(((_S418)).x, ((_S418)).y, ((_S418)).z))));
    float _S420 = _S419.x;
    float _S421 = _S419.y;
    float _S422 = _S420 * _S420 + _S421 * _S421;
    float3  _S423 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S424 = make_float3 (- _S421, _S420, 0.0f);
    float _S425 = (rsqrtf((_S422)));
    float3  _S426 = _S424 * make_float3 (_S425);
    bool _S427 = _S422 > 0.0f;
    float3  _S428 = _slang_select(_S427, _S426,_S423);
    float3  _S429 = cross_0(_S419, _S428);
    float _S430 = (F32_sqrt((U1_0)));
    float _S431 = 6.28318548202514648f * U2_0;
    float _S432 = _S430 * (F32_cos((_S431)));
    float t2_0 = _S430 * (F32_sin((_S431)));
    float _S433 = 0.5f * (1.0f + _S419.z);
    float t2_1 = (1.0f - _S433) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S432 * _S432)))))) + _S433 * t2_0;
    float3  _S434 = make_float3 (_S432) * _S428 + make_float3 (t2_1) * _S429;
    float _S435 = unshared_0(_S432);
    float _S436 = unshared_0(_S432);
    float3  _S437 = _S434 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S435 * _S436 - t2_1 * t2_1))))))) * _S419;
    float3  _S438 = make_float3 (alpha_0 * _S437.x, alpha_0 * _S437.y, (F32_max((0.0f), (_S437.z))));
    float3  _S439 = ((((_S438)) * make_float3(rnorm3df(((_S438)).x, ((_S438)).y, ((_S438)).z))));
    return _S439;
}

__device__ float3  worldToTangent(float3  v_2, float3  n_3)
{
    float3  a_3 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S440 = (F32_abs((dot_0(n_3, a_3)))) > 0.9999847412109375f;
    float3  a_4;
    if(_S440)
    {
        float3  _S441 = make_float3 (1.0f, 0.0f, 0.0f);
        a_4 = _S441;
    }
    else
    {
        a_4 = a_3;
    }
    float3  _S442 = cross_0(n_3, a_4);
    float3  _S443 = ((((_S442)) * make_float3(rnorm3df(((_S442)).x, ((_S442)).y, ((_S442)).z))));
    float3  _S444 = cross_0(n_3, _S443);
    return make_float3 (dot_0(v_2, _S443), dot_0(v_2, n_3), dot_0(v_2, _S444));
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_3, float3  n_i_2, float alpha_1, AnisotropicFrame frame_0, uint * random_state_2)
{
    Random _S445 = draw(*random_state_2, 0U);
    Random _S446 = draw(*random_state_2, 2147483648U);
    *random_state_2 = _S446.state;
    float _S447 = frame_0.alphas.x;
    bool _S448 = _S447 > 0.0f;
    if(_S448)
    {
        float3  _S449 = anisotropicLocal(v_3, frame_0.tangent, n_i_2);
        float _S450 = frame_0.alphas.y;
        float3  _S451 = make_float3 (_S447 * _S449.x, _S450 * _S449.y, _S449.z);
        float3  _S452 = ((((_S451)) * make_float3(rnorm3df(((_S451)).x, ((_S451)).y, ((_S451)).z))));
        float3  _S453 = sampleGGXVNDF(_S452, 1.0f, _S445.value, _S446.value);
        float3  _S454 = make_float3 (_S447 * _S453.x, _S450 * _S453.y, _S453.z);
        float3  _S455 = ((((_S454)) * make_float3(rnorm3df(((_S454)).x, ((_S454)).y, ((_S454)).z))));
        return make_float3 (_S455.x) * frame_0.tangent + make_float3 (_S455.y) * cross_0(n_i_2, frame_0.tangent) + make_float3 (_S455.z) * n_i_2;
    }
    float3  _S456 = worldToTangent(v_3, n_i_2);
    float3  _S457 = sampleGGXVNDF(float3 {_S456.x, _S456.z, _S456.y}, alpha_1, _S445.value, _S446.value);
    float3  _S458 = float3 {_S457.x, _S457.z, _S457.y};
    float3  _S459 = tangentToWorld(_S458, n_i_2);
    return _S459;
}

__device__ __forceinline__ float3  sampledHalf(float3  v_4, float3  n_i_3, float alpha_2, AnisotropicFrame frame_1, uint random_state_3)
{
    uint state_2 = random_state_3;
    float3  _S460 = sampleHalfVector(v_4, n_i_3, alpha_2, frame_1, &state_2);
    return _S460;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_0, float3  out_dir_0, float3  n_4, float eta_i_0, float eta_o_0)
{
    float3  _S461 = negate_0(in_dir_0);
    float3  _S462 = negate_0(make_float3 (eta_i_0) * _S461 + make_float3 (eta_o_0) * out_dir_0);
    float3  _S463 = ((((_S462)) * make_float3(rnorm3df(((_S462)).x, ((_S462)).y, ((_S462)).z))));
    float _S464 = sign_0(dot_0(n_4, _S461));
    float _S465 = sign_0(dot_0(_S462, n_4 * make_float3 (_S464)));
    return _S463 * make_float3 (_S465);
}

__device__ __forceinline__ float3  reflectedHalf(float3  in_dir_1, float3  out_dir_1)
{
    float3  _S466 = negate_0(in_dir_1);
    float3  _S467 = _S466 + out_dir_1;
    float3  _S468 = ((((_S467)) * make_float3(rnorm3df(((_S467)).x, ((_S467)).y, ((_S467)).z))));
    return _S468;
}

static __device__ float3  refract_0(float3  i_5, float3  n_5, float eta_0)
{
    float _S469 = dot_0(n_5, i_5);
    float _S470 = 1.0f - eta_0 * eta_0 * (1.0f - _S469 * _S469);
    if(_S470 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_5 - make_float3 (eta_0 * _S469 + (F32_sqrt((_S470)))) * n_5;
}

__device__ float fresnel(float cos_theta_0, float eta_i_1, float eta_o_1)
{
    float _S471 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S472 = eta_i_1 / eta_o_1 * _S471;
    bool _S473 = _S472 < 1.0f;
    float kr_0;
    if(_S473)
    {
        float _S474 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S472 * _S472))))));
        bool _S475 = eta_i_1 == eta_o_1;
        float _S476 = _slang_select(_S475, cos_theta_0,_S474);
        float _S477 = eta_o_1 * cos_theta_0;
        float _S478 = eta_i_1 * _S476;
        float _S479 = (_S477 - _S478) / (_S477 + _S478);
        float _S480 = eta_i_1 * cos_theta_0;
        float _S481 = eta_o_1 * _S476;
        float _S482 = (_S480 - _S481) / (_S480 + _S481);
        float _S483 = (_S479 * _S479 + _S482 * _S482) / 2.0f;
        kr_0 = _S483;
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
    float _S484 = alpha_3 * alpha_3;
    float _S485 = 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S484 + (1.0f - _S484) * n_dot_x_0 * n_dot_x_0))));
    bool _S486 = alpha_3 > 0.0f;
    float _S487 = _slang_select(_S486, _S485,1.0f);
    return _S487;
}

__device__ float anisotropicG1(float3  w_1, float2  alphas_1)
{
    float _S488 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S488 / (_S488 + length_0(make_float3 (alphas_1.x * w_1.x, alphas_1.y * w_1.y, _S488)));
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_2, float3  v_5, float3  n_i_4, float3  ggx_n_0, AnisotropicFrame frame_2, SheenProfile sheen_profile_0, BSDFMaterial material_4, float eta_i_2, float eta_o_2)
{
    float _S489 = dot_0(ggx_n_0, v_5);
    float _S490 = eta_i_2 / eta_o_2;
    float3  _S491 = refract_0(in_dir_2, ggx_n_0, _S490);
    float3  _S492 = ((((_S491)) * make_float3(rnorm3df(((_S491)).x, ((_S491)).y, ((_S491)).z))));
    float _S493 = (F32_min(((F32_sqrt((material_4.specular_level))) * (F32_abs((eta_i_2 - eta_o_2))) / (eta_i_2 + eta_o_2)), (0.9999847412109375f)));
    float _S494 = _S493 * _S493;
    float _S495 = (1.0f + _S493) / (1.0f - _S493);
    float _S496 = (F32_abs((_S489)));
    bool _S497 = eta_i_2 > eta_o_2;
    float _S498 = _slang_select(_S497, _S495,1.0f);
    float _S499 = _slang_select(_S497, 1.0f,_S495);
    float _S500 = fresnel(_S496, _S498, _S499);
    bool _S501 = (eta_i_2 * eta_i_2 * (1.0f - _S489 * _S489)) >= (eta_o_2 * eta_o_2);
    float3  _S502 = material_4.specular_tint * make_float3 (_S494);
    float3  _S503 = _S502 + (make_float3 (1.0f) - _S502) * make_float3 (_S500 - _S494) / make_float3 (1.0f - _S494);
    float3  _S504 = make_float3 (1.0f);
    float3  _S505 = _slang_select(_S501, _S504,_S503);
    float3  _S506 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  scale_1;
    if(sheen_profile_0.on)
    {
        float _S507 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S508 = make_float3 (1.0f) - material_4.sheen * make_float3 (_S507);
        float _S509 = rgb_to_greyscale(material_4.sheen);
        float _S510 = _S509 * _S507;
        float3  _S511 = material_4.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S510;
        sheen_1 = _S511;
        scale_1 = _S508;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S506;
        scale_1 = _S504;
    }
    float _S512 = (F32_abs((material_4.toon.x)));
    bool _S513 = _S512 > 0.0f;
    float toon_component_0;
    float3  toon_1;
    if(_S513)
    {
        float _S514 = (F32_min((_S512), (1.0f)));
        float3  scale_2 = scale_1 * make_float3 (1.0f - _S514);
        float _S515 = rgb_to_greyscale(material_4.albedo);
        float _S516 = _S514 * _S515;
        float3  _S517 = make_float3 (_S514) * material_4.albedo;
        toon_component_0 = _S516;
        toon_1 = _S517;
        scale_1 = scale_2;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S506;
    }
    bool _S518 = (material_4.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S518)
    {
        float _S519 = frame_2.alphas.x;
        float _S520 = (F32_sqrt(((F32_min((_S519), (frame_2.alphas.y))))));
        bool _S521 = _S519 > 0.0f;
        float _S522 = _slang_select(_S521, _S520,material_4.roughness);
        float _S523 = _S522 * _S522;
        float _S524 = (F32_pow((_S523), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S523) / (1.0f + 1.28094995021820068f * _S523);
        bool _S525 = _S523 > 0.0f;
        float _S526 = _slang_select(_S525, _S524,0.0f);
        float _S527 = clamp_1(dot_0(n_i_4, v_5), 0.0f, 1.0f);
        float _S528 = _S523 * _S522;
        float _S529 = (F32_min((1.00064504146575928f - _S522 * (0.00375499995425344f + _S527 * (-0.04133399948477745f + _S527 * (-0.90938502550125122f + _S527 * 0.35275399684906006f))) - _S523 * (0.27602800726890564f + _S527 * (1.27023398876190186f + _S527 * 0.04740000143647194f)) - _S528 * (0.31452900171279907f - _S527 * 0.34830701351165771f) + _S528 * _S522 * 0.27229699492454529f), (1.0f)));
        float3  _S530 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - material_4.albedo * make_float3 (_S526)), make_float3 (1.0f / (F32_max((_S529), (0.0000152587890625f)))));
        rebounce_0 = _S530;
    }
    else
    {
        rebounce_0 = _S504;
    }
    float3  _S531 = mix_0(_S505, material_4.albedo * rebounce_0, material_4.metallic);
    float3  F_1 = _S531 * scale_1;
    float _S532 = rgb_to_greyscale(F_1);
    float3  _S533 = reflect_0(in_dir_2, ggx_n_0);
    float _S534 = material_4.roughness;
    float _S535 = smithG1(_S534 * _S534, (F32_max((dot_0(n_i_4, _S533)), (0.0f))));
    bool _S536 = (frame_2.alphas.x) > 0.0f;
    float G1_l_0;
    if(_S536)
    {
        float3  _S537 = anisotropicLocal(_S533, frame_2.tangent, n_i_4);
        float _S538 = anisotropicG1(_S537, frame_2.alphas);
        G1_l_0 = _S538;
    }
    else
    {
        G1_l_0 = _S535;
    }
    float _S539 = 1.0f - material_4.metallic;
    float3  _S540 = make_float3 ((1.0f - material_4.transmission) * _S539) * (make_float3 (1.0f) - _S505 * make_float3 (G1_l_0)) * scale_1;
    float3  _S541 = make_float3 (material_4.transmission * _S539) * (make_float3 (1.0f) - _S505) * scale_1;
    float _S542 = (F32_max((_S532), (0.0f)));
    float _S543 = rgb_to_greyscale(_S540);
    float _S544 = (F32_max((_S543), (0.0f)));
    float _S545 = rgb_to_greyscale(_S541);
    float _S546 = sign_0(length_0(_S492));
    float _S547 = (F32_max((_S545 * _S546), (0.0f)));
    float _S548 = _S542 + _S544 + _S547 + toon_component_0;
    float _S549 = (F32_min((sheen_component_0), (1.0f)));
    bool _S550 = sheen_component_0 > 0.0f;
    bool _S551;
    if(_S550)
    {
        _S551 = !(_S548 > 0.0f);
    }
    else
    {
        _S551 = false;
    }
    float _S552 = _slang_select(_S551, 1.0f,_S549);
    float _S553 = (1.0f - _S552) / (F32_max((_S548), (0.0000152587890625f)));
    float _S554 = _S544 * _S553;
    float _S555 = _S542 * _S553;
    float _S556 = _S547 * _S553;
    return Weights_x24init_0(_S489, _S492, F_1, 1.0f, _S540, _S541, _S554, _S555, _S556, _S552, toon_component_0 * _S553, sheen_1, toon_1);
}

__device__ float translucentShare(BSDFMaterial material_5)
{
    float _S557 = rgb_to_greyscale(material_5.translucent);
    float _S558 = rgb_to_greyscale(material_5.albedo);
    float _S559 = _S557 / (_S558 + _S557);
    bool _S560 = _S557 > 0.0f;
    float _S561 = _slang_select(_S560, _S559,0.0f);
    return _S561;
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_6, Weights w_2)
{
    float _S562 = translucentShare(material_6);
    float _S563 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S564 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S565 = 1.0f - _S562;
    bool _S566 = n_i_dot_l_0 < 0.0f;
    float _S567 = _slang_select(_S566, _S562,_S565);
    float _S568 = _S564 * _S567;
    bool _S569 = _S562 > 0.0f;
    float _S570 = _slang_select(_S569, _S568,_S563);
    bool _S571 = n_i_dot_v_0 > 0.0f;
    float _S572 = _slang_select(_S571, _S570,0.0f);
    return _S572;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_0, float3  n_i_5, BSDFMaterial material_7, Weights w_3)
{
    float _S573 = translucentShare(material_7);
    bool _S574 = (dot_0(n_i_5, l_0)) < 0.0f;
    float3  _S575 = _slang_select(_S574, material_7.translucent,material_7.albedo);
    float _S576 = 1.0f - _S573;
    float _S577 = _slang_select(_S574, _S573,_S576);
    float3  _S578 = _S575 / make_float3 (_S577);
    bool _S579 = _S573 > 0.0f;
    float3  _S580 = _slang_select(_S579, _S578,material_7.albedo);
    return w_3.diffuse_weight * _S580 / make_float3 (w_3.p_diffuse);
}

__device__ float trowbridgeReitz(float alpha_4, float n_dot_h_0)
{
    float _S581 = alpha_4 * alpha_4;
    float _S582 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S581 * n_dot_h_0 * n_dot_h_0;
    return _S581 / (F32_max((3.14159274101257324f * _S582 * _S582), (1.17549435082228751e-38f)));
}

__device__ float anisotropicD(float3  h_0, float2  alphas_2)
{
    float _S583 = alphas_2.x;
    float _S584 = h_0.x / _S583;
    float _S585 = alphas_2.y;
    float _S586 = h_0.y / _S585;
    float _S587 = h_0.z;
    float _S588 = _S584 * _S584 + _S586 * _S586 + _S587 * _S587;
    return 1.0f / (F32_max((3.14159274101257324f * _S583 * _S585 * _S588 * _S588), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_6, float3  h_1, float3  n_i_6, float n_i_dot_v_1, float alpha_5, AnisotropicFrame frame_3, float v_dot_h_1)
{
    float _S589 = dot_0(n_i_6, h_1);
    float _S590 = smithG1(alpha_5, n_i_dot_v_1);
    float _S591 = _S590 * v_dot_h_1;
    float _S592 = trowbridgeReitz(alpha_5, _S589);
    float _S593 = _S591 * _S592 / n_i_dot_v_1;
    bool _S594 = alpha_5 > 0.0f;
    bool _S595;
    if(_S594)
    {
        _S595 = v_dot_h_1 > 0.0f;
    }
    else
    {
        _S595 = false;
    }
    if(_S595)
    {
        _S595 = _S589 > 0.0f;
    }
    else
    {
        _S595 = false;
    }
    if(_S595)
    {
        _S595 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S595 = false;
    }
    float _S596 = _slang_select(_S595, _S593,0.0f);
    bool _S597 = (frame_3.alphas.x) > 0.0f;
    float pdf_h_0;
    if(_S597)
    {
        float3  _S598 = anisotropicLocal(v_6, frame_3.tangent, n_i_6);
        float _S599 = anisotropicG1(_S598, frame_3.alphas);
        float3  _S600 = anisotropicLocal(h_1, frame_3.tangent, n_i_6);
        float _S601 = anisotropicD(_S600, frame_3.alphas);
        float _S602 = _S599 * _S601;
        float _S603 = _S602 * v_dot_h_1 / n_i_dot_v_1;
        bool _S604 = v_dot_h_1 > 0.0f;
        if(_S604)
        {
            _S595 = _S589 > 0.0f;
        }
        else
        {
            _S595 = false;
        }
        if(_S595)
        {
            _S595 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S595 = false;
        }
        float _S605 = _slang_select(_S595, _S603,0.0f);
        pdf_h_0 = _S605;
    }
    else
    {
        pdf_h_0 = _S596;
    }
    return pdf_h_0;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_1, Weights w_4, float eta_i_3, float eta_o_3)
{
    float _S606 = eta_i_3 * w_4.v_dot_h + eta_o_3 * l_dot_h_0;
    float _S607 = w_4.p_refract * pdf_h_1 * eta_o_3 * eta_o_3 * (F32_abs((l_dot_h_0))) / (_S606 * _S606);
    bool _S608 = eta_i_3 != eta_o_3;
    bool _S609;
    if(_S608)
    {
        _S609 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S609 = false;
    }
    float _S610 = _slang_select(_S609, _S607,0.0f);
    return _S610;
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

__device__ __forceinline__ float3  refractBSDF(float3  l_1, float3  n_i_7, float alpha_6, AnisotropicFrame frame_4, BSDFMaterial material_8, Weights w_5)
{
    float _S611 = - dot_0(n_i_7, l_1);
    float _S612 = smithG1(alpha_6, (F32_max((_S611), (0.0f))));
    bool _S613 = (frame_4.alphas.x) > 0.0f;
    float G1_l_1;
    if(_S613)
    {
        float3  _S614 = negate_0(n_i_7);
        float3  _S615 = anisotropicLocal(l_1, frame_4.tangent, _S614);
        float _S616 = anisotropicG1(_S615, frame_4.alphas);
        G1_l_1 = _S616;
    }
    else
    {
        G1_l_1 = _S612;
    }
    bool _S617 = (material_8.ior) == 1.0f;
    float _S618 = _slang_select(_S617, 1.0f,G1_l_1);
    return w_5.refract_weight * make_float3 (_S618) * sqrt_0(material_8.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_6)
{
    float _S619 = w_6.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S620 = n_i_dot_l_1 > 0.0f;
    bool _S621;
    if(_S620)
    {
        _S621 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S621 = false;
    }
    float _S622 = _slang_select(_S621, _S619,0.0f);
    return _S622;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_7, float3  n_i_8, BSDFMaterial material_9, Weights w_7)
{
    float3  _S623 = l_2 + v_7;
    float3  _S624 = ((((_S623)) * make_float3(rnorm3df(((_S623)).x, ((_S623)).y, ((_S623)).z))));
    float _S625 = dot_0(n_i_8, _S624);
    float _S626 = (F32_max((dot_0(n_i_8, l_2)), (0.0f)));
    float _S627 = (F32_max((dot_0(n_i_8, v_7)), (0.0f)));
    float _S628 = 1.0f / (F32_max((material_9.sheen_roughness), (0.05000000074505806f)));
    float _S629 = 1.0f - _S625 * _S625;
    float _S630 = (2.0f + _S628) * (F32_pow(((F32_max((_S629), (0.0f)))), (0.5f * _S628))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S626 + _S627 - _S626 * _S627)), (0.0000152587890625f)));
    bool _S631 = (material_9.velvet) > 0.0f;
    float f_1;
    if(_S631)
    {
        float _S632 = (F32_max((material_9.sheen_roughness), (0.00999999977648258f)));
        float _S633 = _S632 * _S632;
        float _S634 = (F32_max((_S629), (0.0000152587890625f)));
        float _S635 = (F32_exp((- _S625 * _S625 / (_S634 * _S633)))) / (3.14159274101257324f * _S633 * _S634 * _S634) * (F32_min((1.0f), (2.0f * _S625 * (F32_min((_S626), (_S627))) / (F32_max(((F32_abs((dot_0(_S624, v_7))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S626 * _S627), (0.0000152587890625f)));
        f_1 = _S635;
    }
    else
    {
        f_1 = _S630;
    }
    return w_7.sheen * make_float3 (f_1 * _S626 * 2.0f * 3.14159274101257324f / w_7.p_sheen_velvet);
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
    float _S636 = (F32_max((1.0f - (t_13 - a_5) / (F32_max((s_0), (0.0000152587890625f)))), (0.0f)));
    bool _S637 = t_13 < a_5;
    float _S638 = _slang_select(_S637, 1.0f,_S636);
    return _S638;
}

__device__ __forceinline__ float toonIntegral(float t_14, float a_6, float s_1, bool glossy_0)
{
    float _S639 = (F32_min((t_14), (a_6)));
    float _S640 = (F32_sin((_S639)));
    float _S641 = _S640 * _S640 / 2.0f;
    float _S642 = 1.0f - (F32_cos((_S639)));
    float _S643 = _slang_select(glossy_0, _S642,_S641);
    bool _S644 = t_14 > a_6;
    bool _S645;
    if(_S644)
    {
        _S645 = s_1 > 0.0f;
    }
    else
    {
        _S645 = false;
    }
    float integral_0;
    if(_S645)
    {
        if(glossy_0)
        {
            float _S646 = (F32_cos((a_6)));
            float _S647 = (F32_cos((t_14)));
            integral_0 = (1.0f + a_6 / s_1) * (_S646 - _S647) - ((F32_sin((t_14))) - t_14 * _S647 - ((F32_sin((a_6))) - a_6 * _S646)) / s_1;
        }
        else
        {
            float _S648 = 2.0f * a_6;
            float _S649 = (F32_cos((_S648)));
            float _S650 = 2.0f * t_14;
            float _S651 = (F32_cos((_S650)));
            integral_0 = (1.0f + a_6 / s_1) * (_S649 - _S651) / 4.0f - ((F32_sin((_S650))) / 8.0f - t_14 * _S651 / 4.0f - ((F32_sin((_S648))) / 8.0f - a_6 * _S649 / 4.0f)) / s_1;
        }
        float integral_1 = _S643 + integral_0;
        integral_0 = integral_1;
    }
    else
    {
        integral_0 = _S643;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_7, float s_2, float b_1, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S652;
    (&_S652)->glossy = glossy_1;
    (&_S652)->a = a_7;
    (&_S652)->s = s_2;
    (&_S652)->b = b_1;
    (&_S652)->norm = norm_0;
    (&_S652)->view = view_0;
    (&_S652)->axis = axis_0;
    return _S652;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_8, float3  n_i_9, BSDFMaterial material_10)
{
    float _S653 = material_10.toon.x;
    bool _S654 = _S653 < 0.0f;
    float _S655 = clamp_1(material_10.toon.y / _S653, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S656 = clamp_1(material_10.toon.z / _S653, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S657 = (F32_min((_S655 + _S656), (1.57079637050628662f)));
    float _S658 = dot_0(n_i_9, v_8);
    float _S659 = toonP((F32_acos(((F32_min((_S658), (1.0f)))))), _S655, _S656);
    float3  _S660 = make_float3 (2.0f * _S658) * n_i_9 - v_8;
    float3  _S661 = ((((_S660)) * make_float3(rnorm3df(((_S660)).x, ((_S660)).y, ((_S660)).z))));
    float3  _S662 = _slang_select(_S654, _S661,n_i_9);
    float _S663 = toonIntegral(_S657, _S655, _S656, _S654);
    return ToonProfile_x24init_0(_S654, _S655, _S656, _S657, 6.28318548202514648f * _S663, _S659, _S662);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_10, ToonProfile profile_1, Weights w_8)
{
    float _S664 = dot_0(n_i_10, l_3);
    float _S665 = dot_0(l_3, profile_1.axis);
    float _S666 = _slang_select(profile_1.glossy, _S665,_S664);
    float _S667 = (F32_acos((clamp_1(_S666, -1.0f, 1.0f))));
    float _S668 = toonP(_S667, profile_1.a, profile_1.s);
    float _S669 = w_8.p_toon * _S668;
    float _S670 = _slang_select(profile_1.glossy, 1.0f,_S664);
    float _S671 = _S669 * _S670 / profile_1.norm;
    bool _S672;
    if(profile_1.glossy)
    {
        _S672 = true;
    }
    else
    {
        _S672 = _S664 > 0.0f;
    }
    float _S673 = _slang_select(_S672, _S671,0.0f);
    return _S673;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_11, ToonProfile profile_2, Weights w_9)
{
    float _S674 = (F32_max((dot_0(n_i_11, l_4)), (0.0f)));
    float _S675 = _slang_select(profile_2.glossy, _S674,profile_2.view);
    return w_9.toon * make_float3 (_S675) / make_float3 (w_9.p_toon);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_2, Weights w_10)
{
    float _S676 = w_10.p_reflect * pdf_h_2 / (4.0f * w_10.v_dot_h);
    bool _S677 = pdf_h_2 > 0.0f;
    float _S678 = _slang_select(_S677, _S676,0.0f);
    return _S678;
}

__device__ __forceinline__ float3  reflectBSDF(float3  l_5, float3  n_i_12, float alpha_7, AnisotropicFrame frame_5, Weights w_11)
{
    float _S679 = dot_0(n_i_12, l_5);
    float _S680 = smithG1(alpha_7, (F32_max((_S679), (0.0f))));
    bool _S681 = (frame_5.alphas.x) > 0.0f;
    float G1_l_2;
    if(_S681)
    {
        float3  _S682 = anisotropicLocal(l_5, frame_5.tangent, n_i_12);
        float _S683 = anisotropicG1(_S682, frame_5.alphas);
        G1_l_2 = _S683;
    }
    else
    {
        G1_l_2 = _S680;
    }
    return make_float3 (w_11.reflect_weight * G1_l_2) * w_11.F / make_float3 (w_11.p_reflect);
}

__device__ __forceinline__ float3  BSDF(float3  in_dir_3, float3  out_dir_2, float3  n_7, BSDFMaterial material_11, float eta_i_4, float eta_o_4, bool refracted_2, uint random_state_4, FixedArray<float3 , 5>  * throughputs_0, FixedArray<float, 5>  * pdfs_0)
{
    float3  ggx_n_1;
    float3  _S684 = negate_0(in_dir_3);
    float _S685 = dot_0(n_7, _S684);
    float _S686 = sign_0(_S685);
    float3  _S687 = n_7 * make_float3 (_S686);
    float _S688 = dot_0(_S687, out_dir_2);
    float _S689 = material_11.roughness;
    float _S690 = _S689 * _S689;
    AnisotropicFrame _S691 = anisotropicFrame(material_11, _S687);
    SheenProfile _S692 = sheenProfile(_S684, _S687, material_11);
    float _S693 = rgb_to_greyscale(material_11.translucent);
    bool _S694 = _S693 > 0.0f;
    bool _S695 = (dot_0(n_7, out_dir_2) * _S685) < 0.0f;
    bool _S696 = (F32_abs((material_11.toon.x))) > 0.0f;
    uint _S697;
    if(_S696)
    {
        _S697 = 5U;
    }
    else
    {
        _S697 = 4U;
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
        float3  _S698 = make_float3 (0.0f);
        (*throughputs_0)[i_9] = _S698;
        (*pdfs_0)[i_9] = 0.0f;
        uint i_10 = i_9 + 1U;
        i_9 = i_10;
    }
    float3  _S699 = make_float3 (0.0f);
    Weights _S700 = Weights_x24init_0(0.0f, _S699, _S699, 0.0f, _S699, _S699, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, _S699, _S699);
    uint half_of_0 = 4294967295U;
    Weights w_12 = _S700;
    float3  ggx_n_2 = _S699;
    i_9 = 0U;
    for(;;)
    {
        if(i_9 < _S697)
        {
        }
        else
        {
            break;
        }
        uint _S701;
        if(i_9 == 3U)
        {
            _S701 = 4U;
        }
        else
        {
            if(i_9 == 4U)
            {
                _S701 = 6U;
            }
            else
            {
                _S701 = i_9;
            }
        }
        bool _S702 = _S701 == 0U;
        bool _S703;
        if(_S702)
        {
            _S703 = _S694;
        }
        else
        {
            _S703 = false;
        }
        bool _S704;
        if(_S703)
        {
            _S704 = _S695;
        }
        else
        {
            _S704 = _S701 == 1U;
        }
        bool _S705 = _S704 != refracted_2;
        if(_S705)
        {
            ggx_n_1 = ggx_n_2;
            uint i_11 = i_9 + 1U;
            ggx_n_2 = ggx_n_1;
            i_9 = i_11;
            continue;
        }
        uint _S706;
        if(_S701 == 6U)
        {
            _S706 = 0U;
        }
        else
        {
            if(_S701 == 4U)
            {
                _S706 = 2U;
            }
            else
            {
                _S706 = _S701;
            }
        }
        bool _S707 = _S706 != half_of_0;
        uint half_of_1;
        Weights w_13;
        if(_S707)
        {
            bool _S708 = _S706 == 0U;
            if(_S708)
            {
                float3  _S709 = sampledHalf(_S684, _S687, _S690, _S691, random_state_4);
                ggx_n_1 = _S709;
            }
            else
            {
                bool _S710 = _S706 == 1U;
                if(_S710)
                {
                    float3  _S711 = refractedHalf(in_dir_3, out_dir_2, n_7, eta_i_4, eta_o_4);
                    ggx_n_1 = _S711;
                }
                else
                {
                    float3  _S712 = reflectedHalf(in_dir_3, out_dir_2);
                    ggx_n_1 = _S712;
                }
            }
            Weights _S713 = lobeWeights(in_dir_3, _S684, _S687, ggx_n_1, _S691, _S692, material_11, eta_i_4, eta_o_4);
            w_13 = _S713;
            half_of_1 = _S706;
        }
        else
        {
            w_13 = w_12;
            ggx_n_1 = ggx_n_2;
            half_of_1 = half_of_0;
        }
        switch(_S701)
        {
        case 0U:
            {
                float _S714 = diffusePDF(_S688, (F32_abs((_S685))), material_11, w_13);
                (*pdfs_0)[int(0)] = _S714;
                float3  _S715 = diffuseBSDF(out_dir_2, _S687, material_11, w_13);
                (*throughputs_0)[int(0)] = _S715;
                break;
            }
        case 1U:
            {
                float _S716 = dot_0(out_dir_2, ggx_n_1);
                float _S717 = vndfPDF(_S684, ggx_n_1, _S687, (F32_abs((_S685))), _S690, _S691, w_13.v_dot_h);
                float _S718 = refractPDF(_S716, _S717, w_13, eta_i_4, eta_o_4);
                (*pdfs_0)[int(1)] = _S718;
                float3  _S719 = refractBSDF(out_dir_2, _S687, _S690, _S691, material_11, w_13);
                (*throughputs_0)[int(1)] = _S719;
                break;
            }
        case 4U:
            {
                float _S720 = sheenVelvetPDF(_S688, (F32_abs((_S685))), w_13);
                (*pdfs_0)[int(3)] = _S720;
                float3  _S721 = sheenVelvetBSDF(out_dir_2, _S684, _S687, material_11, w_13);
                (*throughputs_0)[int(3)] = _S721;
                break;
            }
        case 6U:
            {
                ToonProfile _S722 = toonProfile(_S684, _S687, material_11);
                float _S723 = toonPDF(out_dir_2, _S687, _S722, w_13);
                (*pdfs_0)[int(4)] = _S723;
                float3  _S724 = toonBSDF(out_dir_2, _S687, _S722, w_13);
                (*throughputs_0)[int(4)] = _S724;
                break;
            }
        default:
            {
                float _S725 = vndfPDF(_S684, ggx_n_1, _S687, (F32_abs((_S685))), _S690, _S691, w_13.v_dot_h);
                float _S726 = reflectPDF(_S725, w_13);
                (*pdfs_0)[int(2)] = _S726;
                float3  _S727 = reflectBSDF(out_dir_2, _S687, _S690, _S691, w_13);
                (*throughputs_0)[int(2)] = _S727;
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
    ggx_n_1 = _S699;
    for(;;)
    {
        if(i_9 < 5U)
        {
        }
        else
        {
            break;
        }
        bool _S728 = ((*pdfs_0)[i_9]) > 0.0f;
        if(_S728)
        {
            float3  f_2 = ggx_n_1 + (*throughputs_0)[i_9] * make_float3 ((*pdfs_0)[i_9]);
            ggx_n_1 = f_2;
        }
        uint i_12 = i_9 + 1U;
        i_9 = i_12;
    }
    return ggx_n_1;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_4, float3  dir_6, FKSurface * surface_1, BSDFMaterial * material_12, float2  eta_1, bool is_inside_2, float pdf_1, uint random_state_5, FixedArray<float3 , 5>  * terms_0, FixedArray<float, 5>  * pdfs_1)
{
    bool _S729 = wrongSide_0(is_inside_2, false, dir_6, surface_1->geometry_n);
    float3  _S730 = BSDF(in_dir_4, dir_6, surface_1->smooth_n, *material_12, eta_1.x, eta_1.y, _S729, random_state_5, terms_0, pdfs_1);
    float3  _S731 = make_float3 (0.0f);
    uint i_13 = 0U;
    float3  f_3 = _S731;
    for(;;)
    {
        if(i_13 < 5U)
        {
        }
        else
        {
            break;
        }
        bool _S732 = ((*pdfs_1)[i_13]) > 0.0f;
        if(_S732)
        {
            float3  _S733 = (*terms_0)[i_13] * make_float3 ((*pdfs_1)[i_13]) / make_float3 ((*pdfs_1)[i_13] + pdf_1);
            (*terms_0)[i_13] = _S733;
            float3  f_4 = f_3 + (*terms_0)[i_13];
            f_3 = f_4;
        }
        uint i_14 = i_13 + 1U;
        i_13 = i_14;
    }
    return f_3;
}

__device__ float3  skyBSDF(float3  in_dir_5, float3  dir_7, FKSurface surface_2, BSDFMaterial material_13, float2  eta_2, bool is_inside_3, float pdf_2, uint random_state_6)
{
    FKSurface _S734 = surface_2;
    BSDFMaterial _S735 = material_13;
    FixedArray<float3 , 5>  terms_1;
    FixedArray<float, 5>  pdfs_2;
    float3  _S736 = skyLobes_0(in_dir_5, dir_7, &_S734, &_S735, eta_2, is_inside_3, pdf_2, random_state_6, &terms_1, &pdfs_2);
    return _S736;
}

static __device__ SkySample SkySample_x24init_0(float3  dir_8, float3  radiance_0, float3  color_0, uint random_state_7)
{
    SkySample _S737;
    (&_S737)->dir = dir_8;
    (&_S737)->radiance = radiance_0;
    (&_S737)->color = color_0;
    (&_S737)->random_state = random_state_7;
    return _S737;
}

static __device__ __noinline__ float3  skyColor_0(float3  in_dir_6, float3  dir_9, FKSurface * surface_3, float wavelength_3, float2  eta_3, bool is_inside_4, float pdf_3, uint random_state_8, uint depth_1)
{
    BSDFMaterial _S738 = pathMaterial(surface_3->material, wavelength_3);
    BSDFMaterial _S739 = _S738;
    FixedArray<float3 , 5>  terms_2;
    FixedArray<float, 5>  pdfs_3;
    float3  _S740 = skyLobes_0(in_dir_6, dir_9, surface_3, &_S739, eta_3, is_inside_4, pdf_3, random_state_8, &terms_2, &pdfs_3);
    float3  _S741 = make_float3 (0.0f);
    bool shaded_0 = false;
    float3  world_0 = _S741;
    uint i_15 = 0U;
    float3  color_1 = _S741;
    for(;;)
    {
        if(i_15 < 5U)
        {
        }
        else
        {
            break;
        }
        bool _S742 = (pdfs_3[i_15]) > 0.0f;
        if(_S742)
        {
            bool _S743 = (fcptWorldReadsPath());
            bool _S744;
            if(_S743)
            {
                _S744 = true;
            }
            else
            {
                _S744 = !shaded_0;
            }
            bool shaded_1;
            float3  world_1;
            if(_S744)
            {
                uint _S745;
                if(i_15 == 3U)
                {
                    _S745 = 4U;
                }
                else
                {
                    if(i_15 == 4U)
                    {
                        _S745 = 6U;
                    }
                    else
                    {
                        _S745 = i_15;
                    }
                }
                float3  _S746 = (fcptEnvMapSample((dir_9), (depth_1), (_S745)));
                world_1 = _S746;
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

static __device__ __forceinline__ SkySample sampleSky_0(FKRay * ray_0, FKSurface * surface_4, float wavelength_4, float2  eta_4, bool is_inside_5, uint init_random_state_0, uint lobe_state_0, ShadowContext * context_2)
{
    uint2  _S747 = (fcptEnvironmentCdfSize());
    uint2  _S748 = make_uint2 (1U, 0U);
    uint2  _S749 = _S747 - _S748;
    Random _S750 = draw(init_random_state_0, 6U);
    Random _S751 = draw(init_random_state_0, 2147483654U);
    Random _S752 = draw(init_random_state_0, 7U);
    Random _S753 = draw(init_random_state_0, 2147483655U);
    uint _S754 = _S749.x;
    uint _S755 = searchCDF_0(make_uint2 (_S754, 0U), make_uint2 (0U, 1U), _S749.y, _S750.value);
    uint _S756 = searchCDF_0(make_uint2 (0U, _S755), _S748, _S754, _S751.value);
    float2  _S757 = make_float2 ((float)_S749.x, (float)_S749.y);
    float2  _S758 = (make_float2 (float(_S756), float(_S755)) + make_float2 (_S752.value, _S753.value)) / _S757 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S759 = _S758.y;
    float _S760 = (F32_sin((_S759)));
    float _S761 = _S758.x;
    float3  _S762 = skyFrame_0(make_float3 (_S760 * (F32_cos((_S761))), (F32_cos((_S759))), _S760 * (F32_sin((_S761)))));
    float _S763 = environmentPdf_0(_S762);
    BSDFMaterial _S764 = pathMaterial(surface_4->material, wavelength_4);
    float3  _S765 = ray_0->unit_direction;
    float3  _S766 = skyBSDF(ray_0->unit_direction, _S762, *surface_4, _S764, eta_4, is_inside_5, _S763, lobe_state_0);
    bool _S767 = !(_S763 > 0.0f);
    bool _S768;
    if(_S767)
    {
        _S768 = true;
    }
    else
    {
        _S768 = all_1(_S766 == make_float3 (0.0f));
    }
    if(_S768)
    {
        float3  _S769 = make_float3 (0.0f);
        return SkySample_x24init_0(_S762, _S769, _S769, _S753.state);
    }
    bool _S770 = (fcptWorldReadsPath());
    float3  seen_0;
    if(_S770)
    {
        float3  _S771 = skyColor_0(_S765, _S762, surface_4, wavelength_4, eta_4, is_inside_5, _S763, lobe_state_0, context_2->depth + 1U);
        seen_0 = _S771;
    }
    else
    {
        seen_0 = _S766;
    }
    float3  _S772 = skyRadiance_0(ray_0->origin, surface_4, is_inside_5, _S762, context_2, _S753.state);
    return SkySample_x24init_0(_S762, _S772, seen_0 * _S772, _S753.state);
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
    SampleBSDF _S773 = (fcptConnectHair((surface_5->hair), ((&surface_5->material)->albedo), ((&surface_5->material)->specular_tint), (in_dir_7), (light_1->dir)));
    float3  _S774 = _S773.throughput * make_float3 (_S773.pdf);
    float _S775 = light_1->density;
    float _S776 = 1.0f + _S773.pdf * _S773.pdf / (light_1->density * light_1->density);
    bool _S777;
    if(competing_0)
    {
        _S777 = _S775 > 0.0f;
    }
    else
    {
        _S777 = false;
    }
    float _S778 = _slang_select(_S777, _S776,1.0f);
    return _S774 / make_float3 (_S778) * light_1->radiance;
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_10, float3  radiance_1, float density_0, uint random_state_9)
{
    TreeSample _S779;
    (&_S779)->dir = dir_10;
    (&_S779)->radiance = radiance_1;
    (&_S779)->density = density_0;
    (&_S779)->random_state = random_state_9;
    return _S779;
}

__device__ uint pickChild(LightNode first_1, LightNode second_1, float3  p_14, float3  normal_3, float * pick_0, float * probability_3)
{
    float _S780 = importance(first_1, p_14, normal_3);
    float _S781 = importance(second_1, p_14, normal_3);
    float2  _S782 = make_float2 (_S780, _S781);
    bool _S783 = _S780 == 0.0f;
    bool _S784;
    if(_S783)
    {
        _S784 = _S781 == 0.0f;
    }
    else
    {
        _S784 = false;
    }
    if(_S784)
    {
        return 2U;
    }
    float _S785 = _S780 + _S781;
    bool _S786 = _S781 > 0.0f;
    if(_S786)
    {
        _S784 = (*pick_0 * _S785) >= _S780;
    }
    else
    {
        _S784 = false;
    }
    uint _S787 = uint(_S784);
    float _S788 = (F32_min(((*pick_0 * _S785 - float(_S787) * _S780) / _slang_vector_get_element(_S782, _S787)), (0.99999994039535522f)));
    *pick_0 = _S788;
    float _S789 = *probability_3 * (_slang_vector_get_element(_S782, _S787) / _S785);
    *probability_3 = _S789;
    return _S787;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_15, float u1_0, float u2_0)
{
    float3  _S790 = center_1 - p_15;
    float _S791 = radius_1 * radius_1 / dot_0(_S790, _S790);
    float _S792 = u1_0 * _S791 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S791), (0.0f)))))));
    float _S793 = 2.0f * u1_0;
    bool _S794 = _S791 >= 1.0f;
    float _S795 = _slang_select(_S794, _S793,_S792);
    float _S796 = (F32_sqrt(((F32_max((_S795 * (2.0f - _S795)), (0.0f))))));
    float _S797 = 6.28318548202514648f * u2_0;
    float3  _S798 = make_float3 (_S796 * (F32_cos((_S797))), 1.0f - _S795, _S796 * (F32_sin((_S797))));
    float3  _S799 = ((((_S790)) * make_float3(rnorm3df(((_S790)).x, ((_S790)).y, ((_S790)).z))));
    float3  _S800 = tangentToWorld(_S798, _S799);
    return _S800;
}

__device__ float3  pointLightRadiance(float3  color_3, float intensity_0, float radius_2)
{
    return color_3 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S801 = center_2 - ray_1->origin;
    float _S802 = dot_0(_S801, ray_1->unit_direction);
    float _S803 = dot_0(_S801, _S801) - _S802 * _S802;
    float _S804 = radius_3 * radius_3;
    bool _S805 = _S803 > _S804;
    if(_S805)
    {
        return 4.294967296e+09f;
    }
    float _S806 = (F32_sqrt((_S804 - _S803)));
    float _S807 = _S802 - _S806;
    float _S808 = _S802 + _S806;
    bool _S809 = _S807 > 0.0000152587890625f;
    bool _S810;
    if(_S809)
    {
        _S810 = _S807 < max_len_0;
    }
    else
    {
        _S810 = false;
    }
    if(_S810)
    {
        return _S807;
    }
    bool _S811 = _S808 > 0.0000152587890625f;
    if(_S811)
    {
        _S810 = _S808 < max_len_0;
    }
    else
    {
        _S810 = false;
    }
    if(_S810)
    {
        return _S808;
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

static __device__ float3  emitted_0(float3  emissive_0, float3  dir_11, float3  n_8)
{
    float _S812 = sign_0(dot_0(- dir_11, n_8));
    float3  _S813 = emissive_0 * make_float3 ((F32_max((_S812), (0.0f))));
    bool _S814 = ((true));
    float3  _S815 = _slang_select(_S814, emissive_0,_S813);
    return _S815;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_2, float3  geometry_n_1, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S816 = draw(init_random_state_1, 4U);
    float3  _S817 = make_float3 (0.0f);
    TreeSample _S818 = TreeSample_x24init_0(_S817, _S817, 0.0f, init_random_state_1);
    TreeSample sample_0 = _S818;
    float3  _S819 = _slang_select(sided_0, _S817,smooth_n_2);
    float3  _S820 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_2;
    float pick_1 = _S816.value;
    float probability_4 = 1.0f;
    uint n_9 = 0U;
    for(;;)
    {
        uint4  _S821 = (fcptLightNode((n_9)));
        if((_S821.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S822 = (fcptLightSecond((n_9)));
        uint _S823 = n_9 + 1U;
        LightNode _S824 = (fcptLightBounds((_S823)));
        LightNode _S825 = (fcptLightBounds((_S822)));
        uint _S826 = pickChild(_S824, _S825, origin_4, _S819, &pick_1, &probability_4);
        bool _S827 = _S826 > 1U;
        if(_S827)
        {
            return sample_0;
        }
        bool _S828 = _S826 == 1U;
        uint _S829 = _slang_select(_S828, _S822,_S823);
        n_9 = _S829;
    }
    bool _S830 = n_9 == 0U;
    bool _S831;
    if(_S830)
    {
        LightNode _S832 = (fcptLightBounds((0U)));
        float _S833 = importance(_S832, origin_4, _S819);
        _S831 = !(_S833 > 0.0f);
    }
    else
    {
        _S831 = false;
    }
    if(_S831)
    {
        return sample_0;
    }
    uint4  _S834 = (fcptLightNode((n_9)));
    FKHit _S835 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    bool _S836 = (_S834.x) == 2U;
    float3  emitter_point_0;
    float3  lift_n_0;
    float3  shadow_1;
    FKHit emitter_0;
    if(_S836)
    {
        FKLight _S837 = (fcptLight((_S834.y)));
        if(sided_0)
        {
            float _S838 = sign_0(dot_0(geometry_n_1, _S837.position - origin_4));
            float3  lift_n_1 = smooth_n_2 * make_float3 (_S838);
            float3  _S839 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            emitter_point_0 = _S839;
            lift_n_0 = lift_n_1;
        }
        else
        {
            emitter_point_0 = _S820;
            lift_n_0 = smooth_n_2;
        }
        bool _S840 = (_S837.variance) == 0.0f;
        if(_S840)
        {
            float3  _S841 = _S837.position - emitter_point_0;
            float3  _S842 = ((((_S841)) * make_float3(rnorm3df(((_S841)).x, ((_S841)).y, ((_S841)).z))));
            (&sample_0)->dir = _S842;
            float3  _S843 = _S837.color * make_float3 (_S837.intensity) / make_float3 (dot_0(_S841, _S841) * probability_4);
            (&sample_0)->radiance = _S843;
            shadow_1 = _S841;
        }
        else
        {
            Random _S844 = draw(init_random_state_1, 5U);
            Random _S845 = draw(init_random_state_1, 2147483653U);
            float3  _S846 = sampleSphere(_S837.position, _S837.variance, emitter_point_0, _S844.value, _S845.value);
            (&sample_0)->dir = _S846;
            float _S847 = sphereDensity(_S837.position, _S837.variance, emitter_point_0);
            float _S848 = probability_4 * _S847;
            (&sample_0)->density = _S848;
            float3  _S849 = pointLightRadiance(_S837.color, _S837.intensity, _S837.variance);
            float3  _S850 = _S849 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S850;
            FKRay _S851 = Ray_x24init_0(emitter_point_0, (&sample_0)->dir);
            float _S852 = raySphere_0(_S837.position, _S837.variance, &_S851, 4.294967296e+09f);
            float3  _S853 = (&sample_0)->dir * make_float3 (_S852);
            shadow_1 = _S853;
        }
        emitter_0 = _S835;
        emitter_point_0 = _S817;
    }
    else
    {
        uint _S854 = _S834.y;
        uint _S855 = (fcptTriangleOffset((_S854)));
        uint _S856 = _S855 + _S834.z;
        Matrix<float, 3, 3>  _S857 = (fcptWorldTriangle((_S854), (_S856)));
        Random _S858 = draw(init_random_state_1, 2147483653U);
        Random _S859 = draw(init_random_state_1, 5U);
        float _S860 = (F32_sqrt((_S859.value)));
        float2  _S861 = make_float2 (_S860 * (1.0f - _S858.value), _S860 * _S858.value);
        float3  _S862 = mul_0(make_float3 (1.0f - _S860, _S861.x, _S861.y), _S857);
        if(sided_0)
        {
            float _S863 = sign_0(dot_0(geometry_n_1, _S862 - origin_4));
            float3  lift_n_2 = smooth_n_2 * make_float3 (_S863);
            float3  _S864 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            emitter_point_0 = _S864;
            lift_n_0 = lift_n_2;
        }
        else
        {
            bool _S865 = !((dot_0(smooth_n_2, _S862 - origin_4)) > 0.0f);
            if(_S865)
            {
                return sample_0;
            }
            emitter_point_0 = _S820;
            lift_n_0 = smooth_n_2;
        }
        FKHit emitter_1 = Hit_x24init_0(_S861, _S854, _S856, 0U, 0.0f);
        float3  _S866 = _S862 - emitter_point_0;
        float3  _S867 = ((((_S866)) * make_float3(rnorm3df(((_S866)).x, ((_S866)).y, ((_S866)).z))));
        (&sample_0)->dir = _S867;
        float _S868 = solidAngle(probability_4, cross_0(_S857.rows[int(1)] - _S857.rows[int(0)], _S857.rows[int(2)] - _S857.rows[int(0)]), _S866);
        (&sample_0)->density = _S868;
        bool _S869 = (fcptShadowFirst());
        bool _S870 = !_S869;
        if(_S870)
        {
            FKSurface _S871 = (fcptLightSurfaceAt((emitter_1), (_S862), (init_random_state_1), ((&sample_0)->dir), (context_3->depth), (length_0(_S862 - origin_4))));
            (&sample_0)->random_state = _S871.random_state;
            float3  _S872 = emitted_0(_S871.material.emissive, (&sample_0)->dir, _S871.smooth_n);
            float3  _S873 = _slang_select(_S871.skip, _S817,_S872);
            float3  _S874 = _S873 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S874;
        }
        shadow_1 = _S866;
        emitter_0 = emitter_1;
        emitter_point_0 = _S862;
    }
    FKHit _S875 = emitter_0;
    float3  _S876 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, init_random_state_1, &_S875);
    bool _S877 = (fcptShadowFirst());
    if(_S877)
    {
        _S831 = (emitter_0.instance_index) != 4294967295U;
    }
    else
    {
        _S831 = false;
    }
    if(_S831)
    {
        _S831 = !all_1(_S876 == _S817);
    }
    else
    {
        _S831 = false;
    }
    if(_S831)
    {
        FKSurface _S878 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (init_random_state_1), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S878.random_state;
        float3  _S879 = emitted_0(_S878.material.emissive, (&sample_0)->dir, _S878.smooth_n);
        float3  _S880 = _slang_select(_S878.skip, _S817,_S879);
        float3  _S881 = _S880 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S881;
    }
    float3  _S882 = (&sample_0)->radiance * _S876;
    bool _S883 = all_1(_S876 == _S817);
    float3  _S884 = _slang_select(_S883, _S817,_S882);
    (&sample_0)->radiance = _S884;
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
    float _S885 = 1.0f / (1.0f + b_2 / a_8 * (b_2 / a_8));
    bool _S886 = b_2 > 0.0f;
    float _S887 = _slang_select(_S886, _S885,1.0f);
    return _S887;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_1, float3  light_point_1)
{
    bool _S888 = vertex_0->none;
    if(_S888)
    {
        return 1.0f;
    }
    uint _S889 = (fcptLightSlot((*hit_1)));
    float _S890 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S889, light_point_1);
    float _S891 = powerHeuristic(vertex_0->pdf, _S890);
    return _S891;
}

struct Vertex
{
    bool rough;
    uint lobe;
    float pdf;
    float cos;
    bool inside;
};

__device__ float3  pathColor(float3  f_5, float3  weight_0, float wavelength_5)
{
    bool _S892 = wavelength_5 > 0.0f;
    if(_S892)
    {
        float _S893 = upsample(f_5, wavelength_5);
        return weight_0 * make_float3 (_S893);
    }
    return f_5;
}

__device__ float3  safeDivide(float3  a_9, float3  b_3)
{
    float3  _S894 = a_9 / b_3;
    float3  _S895 = make_float3 (0.0f);
    bool3  _S896 = b_3 == _S895;
    float3  _S897 = _slang_select(_S896, _S895,_S894);
    return _S897;
}

static __device__ uint insertBits_0(uint e_2, uint newbits_0, uint offset_1, uint count_2)
{
    uint _S898 = (1U << count_2) - 1U;
    return (e_2 & (~(_S898 << offset_1))) | ((newbits_0 & _S898) << offset_1);
}

__device__ Reservoir withEnd(Reservoir r_3, uint end_type_0, uint end_0, float3  f_6)
{
    Reservoir candidate_0 = r_3;
    uint _S899 = insertBits_0(r_3.path, end_0, 0U, 5U);
    uint _S900 = insertBits_0(_S899, end_type_0, 12U, 3U);
    (&candidate_0)->path = _S900;
    (&candidate_0)->f = f_6;
    return candidate_0;
}

static __device__ float3  abs_0(float3  x_17)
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
        *_slang_vector_get_element_ptr(&result_8, i_18) = (F32_abs((_slang_vector_get_element(x_17, i_18))));
        i_18 = i_18 + int(1);
    }
    return result_8;
}

__device__ float resamplingTarget(float3  f_7)
{
    float _S901 = rgb_to_greyscale(abs_0(f_7));
    return _S901;
}

__device__ void offer(Selection * sel_2, Reservoir candidate_1, float3  weight_1)
{
    float _S902 = resamplingTarget(weight_1);
    bool _S903 = _S902 > 0.0f;
    bool _S904;
    if(_S903)
    {
        _S904 = _S902 < 3.00000000549775576e+38f;
    }
    else
    {
        _S904 = false;
    }
    bool _S905 = !_S904;
    if(_S905)
    {
        return;
    }
    bool _S906 = sel_2->sums;
    if(_S906)
    {
        float3  _S907 = sel_2->color + weight_1;
        sel_2->color = _S907;
        return;
    }
    float _S908 = sel_2->w_sum + _S902;
    sel_2->w_sum = _S908;
    float3  _S909 = sel_2->color + weight_1;
    sel_2->color = _S909;
    Random _S910 = pcg(sel_2->random_state);
    sel_2->random_state = _S910.state;
    bool _S911 = (_S910.value * sel_2->w_sum) <= _S902;
    if(_S911)
    {
        sel_2->r = candidate_1;
    }
    return;
}

static __device__ Shift escape_0(Reservoir * r_4, bool replay_1, uint stop_0, uint rc_0, uint end_1, uint end_type_1, float scale_3, uint strata_0, Reservoir * chain_0, float3  chain_throughput_0, uint b_4, FKRay * ray_2, float3  throughput_0, float density_1, Vertex * prev_0, NEEVertex * nee_vertex_0, float sky_pdf_0, float3  spectral_weight_0, float wavelength_6, Selection * sel_3)
{
    Shift _S912 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
    bool _S913 = !nee_vertex_0->none;
    float _S914 = _slang_select(_S913, sky_pdf_0,0.0f);
    float3  _S915 = ray_2->unit_direction;
    float _S916 = escapeWeight_0(_S914, ray_2->unit_direction);
    uint _S917 = prev_0->lobe;
    float3  _S918 = environment_0(_S915, b_4, prev_0->lobe);
    float3  _S919 = pathColor(throughput_0 * _S918, spectral_weight_0, wavelength_6);
    if(replay_1)
    {
        bool _S920 = b_4 == stop_0;
        bool _S921;
        if(_S920)
        {
            _S921 = rc_0 == 3U;
        }
        else
        {
            _S921 = false;
        }
        if(_S921)
        {
            return Shift_x24init_0(_S919 * make_float3 (_S916) / make_float3 (r_4->jac), density_1 / r_4->jac);
        }
        bool _S922 = rc_0 == 0U;
        if(_S922)
        {
            _S921 = end_type_1 == 3U;
        }
        else
        {
            _S921 = false;
        }
        if(_S921)
        {
            _S921 = b_4 == end_1;
        }
        else
        {
            _S921 = false;
        }
        if(_S921)
        {
            _S921 = !prev_0->rough;
        }
        else
        {
            _S921 = false;
        }
        if(_S921)
        {
            return Shift_x24init_0(_S919 * make_float3 (_S916), 1.0f);
        }
        return _S912;
    }
    Reservoir candidate_2 = *chain_0;
    uint _S923 = chain_0->path;
    uint _S924 = extractBits_0(chain_0->path, 10U, 2U);
    bool _S925 = _S924 == 1U;
    if(_S925)
    {
        uint _S926 = extractBits_0(_S923, 5U, 5U);
        bool _S927 = _S926 == b_4;
        float _S928 = _slang_select(_S927, 1.0f,_S916);
        float3  _S929 = safeDivide(_S919 * make_float3 (_S928), chain_throughput_0);
        (&candidate_2)->radiance = _S929;
    }
    else
    {
        bool _S930 = prev_0->rough;
        if(_S930)
        {
            uint _S931 = insertBits_0(strata_0, b_4 + 1U, 5U, 5U);
            uint _S932 = insertBits_0(_S931, 3U, 10U, 2U);
            uint _S933 = insertBits_0(_S932, _S917, 15U, 3U);
            bool _S934 = prev_0->inside;
            uint _S935 = _slang_select(_S934, 1U,0U);
            uint _S936 = insertBits_0(_S933, _S935, 22U, 1U);
            (&candidate_2)->path = _S936;
            (&candidate_2)->jac = prev_0->pdf;
            (&candidate_2)->dir = _S915;
        }
    }
    float3  _S937 = _S919 * make_float3 (_S916);
    Reservoir _S938 = withEnd(candidate_2, 3U, b_4, _S937);
    offer(sel_3, _S938, _S937 * make_float3 (scale_3) / make_float3 (density_1));
    return _S912;
}

static __device__ void restir_duplicates_0(uint3  global_invocation_id_1, uint3  local_invocation_id_0, uint local_invocation_index_3)
{
    uint2  _S939 = uint2 {global_invocation_id_1.x, global_invocation_id_1.y};
    int2  _S940 = make_int2 ((int)_S939.x, (int)_S939.y);
    uint _S941 = previousSeed_0(_S940);
    int y_5 = int(-8);
    uint count_3 = 0U;
    for(;;)
    {
        if(y_5 <= int(8))
        {
        }
        else
        {
            break;
        }
        int x_18 = int(-8);
        for(;;)
        {
            if(x_18 <= int(8))
            {
            }
            else
            {
                break;
            }
            uint _S942 = previousSeed_0(_S940 + make_int2 (x_18, y_5));
            bool _S943 = _S942 == _S941;
            uint _S944 = _slang_select(_S943, 1U,0U);
            uint count_4 = count_3 + _S944;
            int x_19 = x_18 + int(1);
            x_18 = x_19;
            count_3 = count_4;
        }
        int y_6 = y_5 + int(1);
        y_5 = y_6;
    }
    float _S945 = float(count_3 - 1U) / 288.0f;
    bool _S946 = _S941 != 0U;
    float _S947 = _slang_select(_S946, _S945,0.0f);
    fcptStoreDuplication((_S940), (make_uint4 ((F32_asuint((_S947))), 0U, 0U, 0U)));
    return;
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

__device__ void offerShifted(Selection * sel_4, Reservoir r_5, Shift shifted_0, float mis_0)
{
    Reservoir candidate_3 = r_5;
    float3  _S948 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_3)->f = _S948;
    float _S949 = r_5.jac * shifted_0.jac;
    (&candidate_3)->jac = _S949;
    offer(sel_4, candidate_3, make_float3 (mis_0) * shifted_0.f * make_float3 (r_5.w));
    return;
}

__device__ Reservoir finalize(Selection sel_5, float c_1)
{
    Reservoir r_6 = sel_5.r;
    float _S950 = resamplingTarget((&r_6)->f);
    float _S951 = sel_5.w_sum / _S950;
    bool _S952 = _S950 > 0.0f;
    float _S953 = _slang_select(_S952, _S951,0.0f);
    (&r_6)->w = _S953;
    (&r_6)->c = c_1;
    return r_6;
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
    uint2  _S954 = uint2 {global_invocation_id_2.x, global_invocation_id_2.y};
    int2  _S955 = make_int2 ((int)_S954.x, (int)_S954.y);
    float3  _S956 = make_float3 (0.0f);
    FKHit _S957 = Hit_x24init_0(make_float2 (0.0f), 0U, 0U, 0U, 0.0f);
    Domain _S958 = Domain_x24init_0(_S956, _S956, &_S957, 0.0f, 0.0f);
    Domain dom_5 = _S958;
    bool _S959 = (fcptCurrentDomain((_S955), (&dom_5)));
    bool _S960 = !_S959;
    if(_S960)
    {
        Reservoir _S961 = (Reservoir{});
        fcptStoreReservoirPrevious((_S955), (_S961), ((&dom_5)->hit));
        return;
    }
    Reservoir _S962 = (fcptLoadReservoirTemporal((_S955)));
    FixedArray<int2 , 3>  partners_0;
    uint t_15 = 0U;
    uint domains_0 = 0U;
    float count_5 = 0.0f;
    float c_sum_0 = _S962.c;
    for(;;)
    {
        uint _S963 = (fcptRestirNeighbours());
        if(t_15 < _S963)
        {
        }
        else
        {
            break;
        }
        int2  _S964 = partner_0(_S955, t_15);
        partners_0[t_15] = _S964;
        Domain neighbor_0 = _S958;
        bool _S965 = (fcptCurrentDomain((_S964), (&neighbor_0)));
        if(_S965)
        {
            uint domains_1 = domains_0 | (1U << t_15);
            float count_6 = count_5 + 1.0f;
            uint4  _S966 = (fcptReservoirTemporal((_S964), (0U)));
            float c_sum_1 = c_sum_0 + (U32_asfloat((_S966.w)));
            domains_0 = domains_1;
            count_5 = count_6;
            c_sum_0 = c_sum_1;
        }
        uint t_16 = t_15 + 1U;
        t_15 = t_16;
    }
    float _S967 = _S962.c / (F32_max((count_5), (1.0f)));
    float _S968 = resamplingTarget(_S962.f);
    bool _S969 = count_5 == 0.0f;
    float _S970 = _slang_select(_S969, 1.0f,0.0f);
    Selection _S971 = (Selection{});
    Selection sel_6 = _S971;
    uint _S972 = (fcptFrame());
    uint _S973 = hash(_S972);
    uint _S974 = global_invocation_id_2.x;
    uint2  _S975 = (fcptRenderSize());
    uint _S976 = stream(_S973, _S974 + _S975.x * global_invocation_id_2.y);
    uint _S977 = stream(_S976, 195U);
    (&sel_6)->random_state = _S977;
    t_15 = 0U;
    float canonical_mis_0 = _S970;
    for(;;)
    {
        uint _S978 = (fcptRestirNeighbours());
        if(t_15 < _S978)
        {
        }
        else
        {
            break;
        }
        int2  _S979 = partners_0[t_15];
        bool _S980 = ((domains_0 >> t_15) & 1U) != 0U;
        if(_S980)
        {
            Reservoir _S981 = (fcptLoadReservoirTemporal((_S979)));
            uint4  _S982 = (fcptShiftData((_S979), (t_15)));
            float4  _S983 = asfloat_0(_S982);
            uint4  _S984 = (fcptShiftData((_S955), (t_15)));
            float4  _S985 = asfloat_0(_S984);
            float _S986 = (_S981.c + _S967) / c_sum_0;
            bool _S987 = _S968 > 0.0f;
            float canonical_mis_1;
            if(_S987)
            {
                float _S988 = _S986 * _S967 * _S968;
                float _S989 = _S967 * _S968;
                float _S990 = resamplingTarget(float3 {_S985.x, _S985.y, _S985.z});
                float canonical_mis_2 = canonical_mis_0 + _S988 / (_S989 + _S981.c * _S990);
                canonical_mis_1 = canonical_mis_2;
            }
            else
            {
                canonical_mis_1 = canonical_mis_0;
            }
            float _S991 = resamplingTarget(_S981.f);
            float3  _S992 = float3 {_S983.x, _S983.y, _S983.z};
            Shift _S993 = Shift_x24init_0(_S992, _S983.w);
            float _S994 = _S986 * _S981.c * _S991;
            float _S995 = _S981.c * _S991;
            float _S996 = resamplingTarget(_S992);
            offerShifted(&sel_6, _S981, _S993, _S994 / (_S995 + _S967 * _S996));
            canonical_mis_0 = canonical_mis_1;
        }
        uint t_17 = t_15 + 1U;
        t_15 = t_17;
    }
    offerShifted(&sel_6, _S962, Shift_x24init_0(_S962.f, 1.0f), canonical_mis_0);
    Reservoir _S997 = finalize(sel_6, c_sum_0);
    fcptStoreReservoirPrevious((_S955), (_S997), ((&dom_5)->hit));
    fcptStorePreviousLayer((_S955), (5U), (make_uint4 (asuint_0((&(&dom_5)->hit)->uv).x, asuint_0((&(&dom_5)->hit)->uv).y, 0U, 0U)));
    fcptAddColor((_S955), (make_float4 ((&sel_6)->color.x, (&sel_6)->color.y, (&sel_6)->color.z, 0.0f)));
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
    uint _S998 = queuedShift_0(workgroup_id_1, local_invocation_index_4);
    bool _S999 = _S998 != 4294967295U;
    if(_S999)
    {
        uint2  _S1000 = make_uint2 (_S998, _S998 >> 14U) & make_uint2 (16383U);
        int2  _S1001 = make_int2 ((int)_S1000.x, (int)_S1000.y);
        ShiftJob _S1002 = (ShiftJob{});
        ShiftJob shift_job_0 = _S1002;
        Shift _S1003 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
        uint _S1004 = _S998 >> 28U;
        bool _S1005 = spatialJob_0(_S1001, _S1004, &shift_job_0, true);
        Shift shifted_1;
        if(_S1005)
        {
            Domain _S1006 = (&shift_job_0)->dom;
            Reservoir _S1007 = (&shift_job_0)->r;
            Shift _S1008 = passShift_0(&_S1006, &_S1007);
            shifted_1 = _S1008;
        }
        else
        {
            shifted_1 = _S1003;
        }
        fcptStoreShiftData((_S1001), (_S1004), (make_uint4 (asuint_1(shifted_1.f).x, asuint_1(shifted_1.f).y, asuint_1(shifted_1.f).z, (F32_asuint((shifted_1.jac))))));
    }
    return;
}

static __device__ void restir_prepass_0(uint3  global_invocation_id_3, uint local_invocation_index_5)
{
    uint2  _S1009 = uint2 {global_invocation_id_3.x, global_invocation_id_3.y};
    int2  _S1010 = make_int2 ((int)_S1009.x, (int)_S1009.y);
    FixedArray<uint, 3>  _S1011;
    spatialBins_0(_S1010, &_S1011);
    FixedArray<uint, 3>  _S1012 = _S1011;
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
        bool _S1013 = (_S1012[t_18]) == 40U;
        if(_S1013)
        {
            fcptStoreShiftData((_S1010), (t_18), (make_uint4 (0U)));
        }
        uint t_19 = t_18 + 1U;
        t_18 = t_19;
    }
    FixedArray<uint, 3>  _S1014 = _S1012;
    queueShifts_0(_S1010, &_S1014, global_invocation_id_3, local_invocation_index_5);
    return;
}

static __device__ void restir_count_0(uint3  global_invocation_id_4, uint local_invocation_index_6)
{
    uint2  _S1015 = uint2 {global_invocation_id_4.x, global_invocation_id_4.y};
    int2  _S1016 = make_int2 ((int)_S1015.x, (int)_S1015.y);
    FixedArray<uint, 3>  _S1017;
    spatialBins_0(_S1016, &_S1017);
    FixedArray<uint, 3>  _S1018 = _S1017;
    countShifts_0(&_S1018, local_invocation_index_6);
    return;
}

static __device__ void restir_temporal_shift_0(uint3  workgroup_id_2, uint local_invocation_index_7)
{
    uint _S1019 = queuedShift_0(workgroup_id_2, local_invocation_index_7);
    bool _S1020 = _S1019 != 4294967295U;
    if(_S1020)
    {
        uint2  _S1021 = make_uint2 (_S1019, _S1019 >> 14U) & make_uint2 (16383U);
        int2  _S1022 = make_int2 ((int)_S1021.x, (int)_S1021.y);
        int2  _S1023 = storedNeighbor_0(_S1022);
        uint _S1024 = _S1019 >> 28U;
        Shift _S1025 = temporalShiftAt_0(_S1022, _S1023, _S1024);
        fcptStoreTemporalShift((_S1022), (_S1024), (make_uint4 (asuint_1(_S1025.f).x, asuint_1(_S1025.f).y, asuint_1(_S1025.f).z, (F32_asuint((_S1025.jac))))));
    }
    return;
}

static __device__ void restir_temporal_prepass_0(uint3  global_invocation_id_5, uint local_invocation_index_8)
{
    uint2  _S1026 = uint2 {global_invocation_id_5.x, global_invocation_id_5.y};
    int2  _S1027 = make_int2 ((int)_S1026.x, (int)_S1026.y);
    FixedArray<uint, 3>  _S1028;
    temporalBins_0(_S1027, &_S1028);
    FixedArray<uint, 3>  _S1029 = _S1028;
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
        bool _S1030 = (_S1029[t_20]) == 40U;
        if(_S1030)
        {
            fcptStoreTemporalShift((_S1027), (t_20), (make_uint4 (0U)));
        }
        uint t_21 = t_20 + 1U;
        t_20 = t_21;
    }
    FixedArray<uint, 3>  _S1031 = _S1029;
    queueShifts_0(_S1027, &_S1031, global_invocation_id_5, local_invocation_index_8);
    return;
}

static __device__ void restir_temporal_count_0(uint3  global_invocation_id_6, uint local_invocation_index_9)
{
    uint2  _S1032 = uint2 {global_invocation_id_6.x, global_invocation_id_6.y};
    int2  _S1033 = make_int2 ((int)_S1032.x, (int)_S1032.y);
    bool _S1034 = (fcptSceneUnchanged());
    bool _S1035 = !_S1034;
    bool _S1036;
    if(_S1035)
    {
        uint2  _S1037 = (fcptRenderSize());
        int2  _S1038 = make_int2 ((int)_S1037.x, (int)_S1037.y);
        _S1036 = all_0(_S1033 < _S1038);
    }
    else
    {
        _S1036 = false;
    }
    if(_S1036)
    {
        Reservoir _S1039 = (fcptLoadReservoirInitial((_S1033)));
        int2  _S1040 = sampleNeighbor_0(_S1033, _S1039.seed);
        fcptStoreTemporalNeighbor((_S1033), (_S1040));
    }
    FixedArray<uint, 3>  _S1041;
    temporalBins_0(_S1033, &_S1041);
    FixedArray<uint, 3>  _S1042 = _S1041;
    countShifts_0(&_S1042, local_invocation_index_9);
    return;
}

static __device__ float interpolate_0(float a_10, float b_5, float t_22)
{
    return a_10 + (b_5 - a_10) * t_22;
}

static __device__ void restir_temporal_0(uint3  global_invocation_id_7)
{
    uint2  _S1043 = uint2 {global_invocation_id_7.x, global_invocation_id_7.y};
    int2  _S1044 = make_int2 ((int)_S1043.x, (int)_S1043.y);
    float3  _S1045 = make_float3 (0.0f);
    FKHit _S1046 = Hit_x24init_0(make_float2 (0.0f), 0U, 0U, 0U, 0.0f);
    Domain _S1047 = Domain_x24init_0(_S1045, _S1045, &_S1046, 0.0f, 0.0f);
    Domain dom_6 = _S1047;
    bool _S1048 = (fcptCurrentDomain((_S1044), (&dom_6)));
    bool _S1049 = !_S1048;
    if(_S1049)
    {
        Reservoir _S1050 = (Reservoir{});
        fcptStoreReservoirTemporal((_S1044), (_S1050), ((&dom_6)->hit));
        return;
    }
    Reservoir _S1051 = (fcptLoadReservoirInitial((_S1044)));
    bool _S1052 = (fcptTemporalQueued());
    bool _S1053 = (fcptSceneUnchanged());
    bool _S1054;
    if(_S1053)
    {
        _S1054 = true;
    }
    else
    {
        _S1054 = !_S1052;
    }
    int2  _S1055;
    if(_S1054)
    {
        int2  _S1056 = sampleNeighbor_0(_S1044, _S1051.seed);
        _S1055 = _S1056;
    }
    else
    {
        int2  _S1057 = storedNeighbor_0(_S1044);
        _S1055 = _S1057;
    }
    bool _S1058 = (_S1055.x) >= int(0);
    Reservoir r_7;
    if(_S1058)
    {
        Reservoir _S1059 = (fcptLoadReservoirPrevious((_S1055)));
        float _S1060 = (F32_min((_S1059.c), (20.0f)));
        uint _S1061 = (fcptRestirDecorrelation());
        bool _S1062 = _S1061 == 1U;
        float c_t_0;
        if(_S1062)
        {
            uint4  _S1063 = (fcptDuplication((_S1055)));
            float _S1064 = (U32_asfloat((_S1063.x)));
            float _S1065 = interpolate_0(20.0f, 1.0f, (F32_pow((_S1064), (0.10000000149011612f))));
            float _S1066 = (F32_min((_S1059.c), (_S1065)));
            c_t_0 = _S1066;
        }
        else
        {
            c_t_0 = _S1060;
        }
        bool _S1067 = (fcptSceneUnchanged());
        float4  _S1068 = make_float4 (_S1059.f.x, _S1059.f.y, _S1059.f.z, 1.0f);
        bool _S1069 = !_S1067;
        if(_S1069)
        {
            _S1054 = _S1052;
        }
        else
        {
            _S1054 = false;
        }
        float4  to_current_0;
        if(_S1054)
        {
            uint4  _S1070 = (fcptTemporalShift((_S1044), (0U)));
            float4  _S1071 = asfloat_0(_S1070);
            to_current_0 = _S1071;
        }
        else
        {
            if(_S1069)
            {
                _S1054 = !_S1052;
            }
            else
            {
                _S1054 = false;
            }
            if(_S1054)
            {
                Shift _S1072 = temporalShiftAt_0(_S1044, _S1055, 0U);
                float4  _S1073 = make_float4 (_S1072.f.x, _S1072.f.y, _S1072.f.z, _S1072.jac);
                to_current_0 = _S1073;
            }
            else
            {
                to_current_0 = _S1068;
            }
        }
        Domain own_1 = _S1047;
        if(_S1067)
        {
            _S1054 = true;
        }
        else
        {
            bool _S1074 = (fcptPreviousScenes());
            bool _S1075 = !_S1074;
            if(_S1075)
            {
                _S1054 = (_S1051.w) > 0.0f;
            }
            else
            {
                _S1054 = false;
            }
            if(_S1054)
            {
                bool _S1076 = (fcptStoredDomainInitial((_S1044), (_S1051.seed), (&own_1)));
                _S1054 = _S1076;
            }
            else
            {
                _S1054 = false;
            }
            if(_S1054)
            {
                Domain _S1077 = (fcptPreviousDomain((_S1055), (_S1051.seed)));
                Domain _S1078 = _S1077;
                Domain _S1079 = own_1;
                bool _S1080 = sameDomain_0(&_S1078, &_S1079);
                _S1054 = _S1080;
            }
            else
            {
                _S1054 = false;
            }
        }
        float4  _S1081 = make_float4 (_S1051.f.x, _S1051.f.y, _S1051.f.z, 1.0f);
        bool _S1082 = !_S1054;
        if(_S1082)
        {
            _S1054 = _S1052;
        }
        else
        {
            _S1054 = false;
        }
        float4  to_previous_0;
        if(_S1054)
        {
            uint4  _S1083 = (fcptTemporalShift((_S1044), (1U)));
            float4  _S1084 = asfloat_0(_S1083);
            to_previous_0 = _S1084;
        }
        else
        {
            if(_S1082)
            {
                _S1054 = !_S1052;
            }
            else
            {
                _S1054 = false;
            }
            if(_S1054)
            {
                Shift _S1085 = temporalShiftAt_0(_S1044, _S1055, 1U);
                float4  _S1086 = make_float4 (_S1085.f.x, _S1085.f.y, _S1085.f.z, _S1085.jac);
                to_previous_0 = _S1086;
            }
            else
            {
                to_previous_0 = _S1081;
            }
        }
        float _S1087 = resamplingTarget(_S1051.f);
        float _S1088 = resamplingTarget(_S1059.f);
        Selection _S1089 = (Selection{});
        Selection sel_7 = _S1089;
        uint _S1090 = (fcptFrame());
        uint _S1091 = hash(_S1090);
        uint _S1092 = global_invocation_id_7.x;
        uint2  _S1093 = (fcptRenderSize());
        uint _S1094 = stream(_S1091, _S1092 + _S1093.x * global_invocation_id_7.y);
        uint _S1095 = stream(_S1094, 194U);
        (&sel_7)->random_state = _S1095;
        float _S1096 = _S1051.c * _S1087;
        float4  _S1097 = to_previous_0;
        float _S1098 = resamplingTarget(float3 {_S1097.x, _S1097.y, _S1097.z});
        float _S1099 = _S1096 / (_S1096 + c_t_0 * _S1098);
        float _S1100 = c_t_0 * _S1088;
        float4  _S1101 = to_current_0;
        float3  _S1102 = float3 {_S1101.x, _S1101.y, _S1101.z};
        float _S1103 = resamplingTarget(_S1102);
        float _S1104 = _S1100 / (_S1100 + _S1051.c * _S1103);
        float2  _S1105 = make_float2 (_S1099, _S1104);
        offerShifted(&sel_7, _S1051, Shift_x24init_0(_S1051.f, 1.0f), _S1099);
        offerShifted(&sel_7, _S1059, Shift_x24init_0(_S1102, to_current_0.w), _S1104);
        Reservoir _S1106 = finalize(sel_7, _S1051.c + c_t_0);
        r_7 = _S1106;
    }
    else
    {
        r_7 = _S1051;
    }
    fcptStoreReservoirTemporal((_S1044), (r_7), ((&dom_6)->hit));
    return;
}

__device__ uint noiseOrigin(uint2  p_16, uint k_1)
{
    uint _S1107 = ((p_16.x) >> 11U) | (((p_16.y) >> 11U) << 4U);
    uint _S1108 = 8192U + (k_1 >> 10U) + (_S1107 << 20U);
    uint _S1109 = (fkBlueNoiseSize());
    uint2  _S1110 = noiseOffset(_S1108, _S1109);
    uint2  _S1111 = (p_16 + _S1110) & make_uint2 (2047U);
    return ((_S1111.x) | ((_S1111.y) << 11U)) | ((k_1 & 1023U) << 22U);
}

static __device__ void restir_initial_0(uint3  global_invocation_id_8)
{
    uint2  _S1112 = uint2 {global_invocation_id_8.x, global_invocation_id_8.y};
    int2  _S1113 = make_int2 ((int)_S1112.x, (int)_S1112.y);
    float3  _S1114 = make_float3 (0.0f);
    FKHit _S1115 = Hit_x24init_0(make_float2 (0.0f), 0U, 0U, 0U, 0.0f);
    Domain _S1116 = Domain_x24init_0(_S1114, _S1114, &_S1115, 0.0f, 0.0f);
    Domain dom_7 = _S1116;
    bool _S1117 = (fcptCurrentDomain((_S1113), (&dom_7)));
    bool _S1118 = !_S1117;
    if(_S1118)
    {
        Reservoir _S1119 = (Reservoir{});
        fcptStoreReservoirInitial((_S1113), (_S1119), ((&dom_7)->hit));
        return;
    }
    uint _S1120 = (fcptFrame());
    uint _S1121 = hash(_S1120);
    uint _S1122 = global_invocation_id_8.x;
    uint2  _S1123 = (fcptRenderSize());
    uint _S1124 = global_invocation_id_8.y;
    uint _S1125 = stream(_S1121, _S1122 + _S1123.x * _S1124);
    uint2  _S1126 = (fcptRenderSize());
    uint _S1127 = stream(_S1122 + _S1126.x * _S1124, 512U);
    Selection _S1128 = (Selection{});
    Selection initial_0 = _S1128;
    uint _S1129 = stream(_S1125, 193U);
    (&initial_0)->random_state = _S1129;
    bool _S1130 = (fcptRestirUsed());
    bool _S1131 = !_S1130;
    (&initial_0)->sums = _S1131;
    uint _S1132 = stream(_S1125, 0U);
    (&(&initial_0)->r)->seed = _S1132;
    FKHit _S1133 = (&dom_7)->hit;
    uint _S1134 = (fcptSamples());
    float _S1135 = 1.0f / float(_S1134);
    FKHit hit_2 = _S1133;
    uint i_22 = 0U;
    float3  seen_1 = _S1114;
    for(;;)
    {
        uint _S1136 = (fcptSamples());
        if(i_22 < _S1136)
        {
        }
        else
        {
            break;
        }
        Reservoir _S1137 = (Reservoir{});
        Reservoir r_8 = _S1137;
        uint _S1138 = (fcptFrame());
        uint _S1139 = (fcptSamples());
        uint _S1140 = _S1138 * _S1139 + i_22;
        uint _S1141 = noiseOrigin(_S1112, _S1140);
        (&r_8)->seed = _S1141;
        uint _S1142 = insertBits_0(0U, 1U, 24U, 1U);
        uint _S1143 = insertBits_0(_S1142, (_S1127 + _S1140 * 2654435769U) >> 25U, 25U, 7U);
        (&r_8)->path = _S1143;
        Domain path_0 = dom_7;
        bool _S1144 = seedDomain_0(_S1113, (&r_8)->seed, &path_0);
        bool _S1145 = !_S1144;
        if(_S1145)
        {
            float3  _S1146 = (fcptMissed((_S1113), (path_0), (_S1135)));
            float3  seen_2 = seen_1 + _S1146;
            seen_1 = seen_2;
            uint i_23 = i_22 + 1U;
            i_22 = i_23;
            continue;
        }
        Domain _S1147 = path_0;
        Reservoir _S1148 = r_8;
        Shift _S1149 = passWalk_0(&_S1147, &_S1148, false, _S1135, &initial_0);
        bool _S1150 = ((&(&initial_0)->r)->seed) == ((&r_8)->seed);
        FKHit hit_3;
        if(_S1150)
        {
            FKHit _S1151 = (&path_0)->hit;
            hit_3 = _S1151;
        }
        else
        {
            hit_3 = hit_2;
        }
        hit_2 = hit_3;
        uint i_23 = i_22 + 1U;
        i_22 = i_23;
    }
    uint _S1152 = (fcptSamples());
    float3  seen_3 = seen_1 + (&initial_0)->glow / make_float3 (float(_S1152));
    float3  _S1153 = seen_3 + (&initial_0)->color;
    bool _S1154 = (&initial_0)->sums;
    float3  _S1155 = _slang_select(_S1154, _S1153,seen_3);
    fcptAddColor((_S1113), (make_float4 (_S1155.x, _S1155.y, _S1155.z, 1.0f)));
    Reservoir _S1156 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S1113), (_S1156), (hit_2));
    return;
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_4, float3  origin_5, float3  smooth_n_3, float3  start_6)
{
    NEEVertex _S1157;
    (&_S1157)->none = none_0;
    (&_S1157)->pdf = pdf_4;
    (&_S1157)->origin = origin_5;
    (&_S1157)->smooth_n = smooth_n_3;
    (&_S1157)->start = start_6;
    return _S1157;
}

static __device__ Vertex Vertex_x24init_0(bool rough_0, uint lobe_1, float pdf_5, float cos_0, bool inside_0)
{
    Vertex _S1158;
    (&_S1158)->rough = rough_0;
    (&_S1158)->lobe = lobe_1;
    (&_S1158)->pdf = pdf_5;
    (&_S1158)->cos = cos_0;
    (&_S1158)->inside = inside_0;
    return _S1158;
}

static __device__ bool any_1(bool3  x_23)
{
    bool result_12 = false;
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
        if(result_12)
        {
            result_12 = true;
        }
        else
        {
            result_12 = (bool((_slang_vector_get_element(x_23, i_24))));
        }
        i_24 = i_24 + int(1);
    }
    return result_12;
}

__device__ uint noiseAddress(uint origin_6, uint bounce_0)
{
    uint2  _S1159 = make_uint2 (origin_6 & 2047U, (origin_6 >> 11U) & 2047U);
    uint _S1160 = 64U + bounce_0 * 17U;
    uint _S1161 = (fkBlueNoiseSize());
    uint2  _S1162 = noiseOffset(_S1160, _S1161);
    uint2  _S1163 = (_S1159 + _S1162) & make_uint2 (2047U);
    return ((_S1163.x) | ((_S1163.y) << 11U)) | ((origin_6 >> 22U) << 22U);
}

static __device__ float3  exp_0(float3  x_24)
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
        *_slang_vector_get_element_ptr(&result_13, i_25) = (F32_exp((_slang_vector_get_element(x_24, i_25))));
        i_25 = i_25 + int(1);
    }
    return result_13;
}

static __device__ float3  flightWeight_0(float3  scatter_0, float3  extinction_0, float distance_2, bool scatters_0)
{
    float3  _S1164 = exp_0(- scatter_0 * make_float3 (distance_2));
    float3  _S1165 = make_float3 (3.0f) * exp_0(- extinction_0 * make_float3 (distance_2));
    float3  _S1166 = _S1165 / make_float3 (_S1164.x + _S1164.y + _S1164.z);
    float3  _S1167 = scatter_0 * _S1165 / make_float3 (dot_0(scatter_0, _S1164));
    float3  _S1168 = _slang_select(scatters_0, _S1167,_S1166);
    return _S1168;
}

static __device__ uint arrivalLobe_0(uint b_6, uint prev_lobe_0)
{
    bool _S1169 = b_6 > 0U;
    uint _S1170 = _slang_select(_S1169, prev_lobe_0,3U);
    return _S1170;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_0, uint depth_2, uint lobe_2, bool surface_6, float length_2, float width_1, FKHit * own_2, bool fiber_0)
{
    ShadowContext _S1171;
    (&_S1171)->extinction_behind = extinction_behind_0;
    (&_S1171)->extinction_front = extinction_front_0;
    (&_S1171)->fillings = fillings_0;
    (&_S1171)->side = side_0;
    (&_S1171)->depth = depth_2;
    (&_S1171)->lobe = lobe_2;
    (&_S1171)->surface = surface_6;
    (&_S1171)->length = length_2;
    (&_S1171)->width = width_1;
    (&_S1171)->own = *own_2;
    (&_S1171)->fiber = fiber_0;
    return _S1171;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1172 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1172)
    {
        return 0.07957746833562851f;
    }
    float _S1173 = g_0 * g_0;
    float _S1174 = 1.0f + _S1173 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1173) * 0.25f * 0.31830987334251404f / (_S1174 * (F32_sqrt((_S1174))));
}

__device__ float survivalProbability(float3  throughput_1, float density_2)
{
    return (F32_min(((F32_max(((F32_max((throughput_1.x), ((F32_max((throughput_1.y), (throughput_1.z)))))) / density_2), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_10)
{
    Random _S1175 = draw(random_state_10, 11U);
    Random _S1176 = draw(random_state_10, 2147483659U);
    float _S1177 = 1.0f - 2.0f * _S1175.value;
    float _S1178 = (F32_sqrt(((F32_max((1.0f - _S1177 * _S1177), (0.0f))))));
    float _S1179 = 6.28318548202514648f * _S1176.value;
    return make_float3 (_S1178 * (F32_cos((_S1179))), _S1178 * (F32_sin((_S1179))), _S1177);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_12, uint random_state_11, float * pdf_6)
{
    bool _S1180 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1180)
    {
        *pdf_6 = 0.07957746833562851f;
        float3  _S1181 = isotropic_0(random_state_11);
        return _S1181;
    }
    Random _S1182 = draw(random_state_11, 11U);
    Random _S1183 = draw(random_state_11, 2147483659U);
    float _S1184 = g_1 * g_1;
    float _S1185 = 2.0f * g_1;
    float _S1186 = (1.0f - _S1184) / (1.0f - g_1 + _S1185 * _S1182.value);
    float _S1187 = clamp_1((1.0f + _S1184 - _S1186 * _S1186) / _S1185, -1.0f, 1.0f);
    float _S1188 = (F32_sqrt(((F32_max((1.0f - _S1187 * _S1187), (0.0f))))));
    float _S1189 = 6.28318548202514648f * _S1183.value;
    float _S1190 = phaseHG_0(g_1, _S1187);
    *pdf_6 = _S1190;
    float3  _S1191 = tangentToWorld(make_float3 (_S1188 * (F32_cos((_S1189))), _S1187, _S1188 * (F32_sin((_S1189)))), dir_12);
    float3  _S1192 = ((((_S1191)) * make_float3(rnorm3df(((_S1191)).x, ((_S1191)).y, ((_S1191)).z))));
    return _S1192;
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_0, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_1, float velvet_0, float3  toon_2, float dispersion_0)
{
    BSDFMaterial _S1193;
    (&_S1193)->albedo = albedo_1;
    (&_S1193)->emissive = emissive_1;
    (&_S1193)->roughness = roughness_0;
    (&_S1193)->metallic = metallic_0;
    (&_S1193)->transmission = transmission_0;
    (&_S1193)->ior = ior_0;
    (&_S1193)->absorption = absorption_0;
    (&_S1193)->specular_tint = specular_tint_0;
    (&_S1193)->specular_level = specular_level_0;
    (&_S1193)->translucent = translucent_0;
    (&_S1193)->sheen = sheen_2;
    (&_S1193)->sheen_roughness = sheen_roughness_0;
    (&_S1193)->anisotropy = anisotropy_0;
    (&_S1193)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1193)->tangent = tangent_1;
    (&_S1193)->velvet = velvet_0;
    (&_S1193)->toon = toon_2;
    (&_S1193)->dispersion = dispersion_0;
    return _S1193;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1194;
    (&_S1194)->scatter = scatter_1;
    (&_S1194)->extinction = extinction_1;
    (&_S1194)->g = g_2;
    return _S1194;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_4, float3  geometry_n_2, float geometry_offset_2, BSDFMaterial * material_14, bool skip_0, uint random_state_12, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0)
{
    FKSurface _S1195;
    (&_S1195)->smooth_n = smooth_n_4;
    (&_S1195)->geometry_n = geometry_n_2;
    (&_S1195)->geometry_offset = geometry_offset_2;
    (&_S1195)->material = *material_14;
    (&_S1195)->skip = skip_0;
    (&_S1195)->random_state = random_state_12;
    (&_S1195)->coverage = coverage_0;
    (&_S1195)->encloses = encloses_0;
    (&_S1195)->volume = *volume_0;
    (&_S1195)->fills = fills_0;
    (&_S1195)->hair = hair_0;
    return _S1195;
}

static __device__ FKSurface emitting_0(FKSurface * surface_7, bool top_0)
{
    FKSurface lower_0 = *surface_7;
    float3  _S1196 = (&surface_7->material)->emissive;
    float3  _S1197 = make_float3 (0.0f);
    bool _S1198 = !top_0;
    float3  _S1199 = _slang_select(_S1198, _S1197,_S1196);
    (&(&lower_0)->material)->emissive = _S1199;
    return lower_0;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_8, float u_1)
{
    float _S1200 = surface_8->coverage;
    bool _S1201 = u_1 < _S1200;
    if(_S1201)
    {
        return *surface_8;
    }
    float3  _S1202 = make_float3 (0.0f);
    float3  _S1203 = make_float3 (1.0f);
    BSDFMaterial _S1204 = Material_x24init_0(_S1202, _S1202, 0.0f, 0.0f, 0.0f, 0.0f, _S1202, _S1203, 1.0f, _S1202, _S1202, 0.5f, 0.0f, 0.0f, _S1202, 0.0f, _S1202, 0.0f);
    BSDFMaterial material_15 = _S1204;
    (&material_15)->albedo = _S1203;
    (&material_15)->emissive = (&surface_8->material)->emissive;
    (&material_15)->transmission = 1.0f;
    (&material_15)->ior = 1.0f;
    (&material_15)->absorption = (&surface_8->material)->absorption;
    FKSurface through_0 = *surface_8;
    (&through_0)->material = material_15;
    return through_0;
}

__device__ float facingSign(float transmission_1, float3  face_0, float3  direction_0)
{
    bool _S1205 = transmission_1 > 0.0f;
    bool _S1206;
    if(_S1205)
    {
        _S1206 = true;
    }
    else
    {
        _S1206 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1207 = _slang_select(_S1206, 1.0f,-1.0f);
    return _S1207;
}

static __device__ bool arrivesBehind_0(float3  dir_13, float3  n_10)
{
    return (dot_0(dir_13, n_10)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_9, float3  dir_14)
{
    float3  _S1208 = surface_9->geometry_n;
    float _S1209 = facingSign((&surface_9->material)->transmission, surface_9->geometry_n, dir_14);
    FKSurface faced_0 = *surface_9;
    float3  _S1210 = surface_9->smooth_n * make_float3 (_S1209);
    (&faced_0)->smooth_n = _S1210;
    float3  _S1211 = _S1208 * make_float3 (_S1209);
    (&faced_0)->geometry_n = _S1211;
    return faced_0;
}

static __device__ float3  max_0(float3  x_25, float3  y_7)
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
        *_slang_vector_get_element_ptr(&result_14, i_26) = (F32_max((_slang_vector_get_element(x_25, i_26)), (_slang_vector_get_element(y_7, i_26))));
        i_26 = i_26 + int(1);
    }
    return result_14;
}

static __device__ float3  log_0(float3  x_26)
{
    float3  result_15;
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
        *_slang_vector_get_element_ptr(&result_15, i_27) = (F32_log((_slang_vector_get_element(x_26, i_27))));
        i_27 = i_27 + int(1);
    }
    return result_15;
}

__device__ float3  beerLambert(float distance_3, float3  absorption_1)
{
    float3  _S1212 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_3) * log_0(_S1212));
}

__device__ bool dispersive(BSDFMaterial material_16)
{
    bool _S1213 = (material_16.dispersion) > 0.0f;
    bool _S1214;
    if(_S1213)
    {
        _S1214 = (material_16.ior) != 1.0f;
    }
    else
    {
        _S1214 = false;
    }
    return _S1214;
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
        uint _S1215 = (low_1 + high_1 + 1U) / 2U;
        bool _S1216 = (WAVELENGTH_CDF_0[_S1215]) <= u_2;
        if(_S1216)
        {
            low_1 = _S1215;
        }
        else
        {
            uint _S1217 = _S1215 - 1U;
            high_1 = _S1217;
        }
    }
    uint _S1218 = low_1;
    float _S1219 = WAVELENGTH_CDF_0[low_1 + 1U] - WAVELENGTH_CDF_0[low_1];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_1) + (u_2 - WAVELENGTH_CDF_0[_S1218]) / _S1219), _S1219 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_7)
{
    float _S1220 = clamp_1((wavelength_7 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1221 = (U32_min((uint(_S1220)), (79U)));
    uint _S1222 = 3U * _S1221;
    float3  _S1223 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1222], WAVELENGTH_WEIGHTS_0[_S1222 + 1U], WAVELENGTH_WEIGHTS_0[_S1222 + 2U]);
    float3  _S1224 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1222 + 3U], WAVELENGTH_WEIGHTS_0[_S1222 + 4U], WAVELENGTH_WEIGHTS_0[_S1222 + 5U]);
    return _S1223 + (_S1224 - _S1223) * make_float3 (_S1220 - float(_S1221));
}

__device__ float dispersedIor(float ior_1, float dispersion_1, float wavelength_8)
{
    bool _S1225 = !(dispersion_1 > 0.0f);
    if(_S1225)
    {
        return ior_1;
    }
    float _S1226 = (ior_1 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    return ior_1 + _S1226 * (1.0f / (wavelength_8 * wavelength_8) - 2.89662933349609375f);
}

__device__ float2  vertexEta(BSDFMaterial material_17, float n_dot_v_0)
{
    bool _S1227 = n_dot_v_0 < 0.0f;
    float _S1228 = _slang_select(_S1227, material_17.ior,1.0f);
    float _S1229 = _slang_select(_S1227, 1.0f,material_17.ior);
    return make_float2 (_S1228, _S1229);
}

__device__ float2  wavelengthEta(BSDFMaterial material_18, float n_dot_v_1, float wavelength_9)
{
    BSDFMaterial refractive_0 = material_18;
    bool _S1230 = wavelength_9 > 0.0f;
    if(_S1230)
    {
        float _S1231 = dispersedIor(material_18.ior, material_18.dispersion, wavelength_9);
        (&refractive_0)->ior = _S1231;
    }
    float2  _S1232 = vertexEta(refractive_0, n_dot_v_1);
    return _S1232;
}

__device__ bool neeDecision(BSDFMaterial material_19, float n_dot_v_2, float eta_i_5, float eta_o_5)
{
    float _S1233 = fresnel((F32_abs((n_dot_v_2))), eta_i_5, eta_o_5);
    float3  _S1234 = mix_0(make_float3 (_S1233), material_19.albedo, material_19.metallic);
    float _S1235 = rgb_to_greyscale(_S1234);
    float _S1236 = (F32_max(((1.0f - _S1235) * (1.0f - material_19.metallic) * (1.0f - material_19.transmission)), (0.0f)));
    bool _S1237 = _S1236 > 0.03999999910593033f;
    bool _S1238;
    if(_S1237)
    {
        _S1238 = true;
    }
    else
    {
        _S1238 = (material_19.roughness) > 0.10000000149011612f;
    }
    return _S1238;
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_20)
{
    float _S1239 = rgb_to_greyscale(material_20->translucent);
    return _S1239 > 0.0f;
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
    MediumSides _S1240;
    (&_S1240)->behind = *behind_0;
    (&_S1240)->front = *front_0;
    (&_S1240)->fillings = fillings_1;
    (&_S1240)->face = face_1;
    return _S1240;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_10, FKMedium * medium_0, uint filling_0, float3  dir_15, FKMedium * outside_0)
{
    float3  _S1241 = surface_10->geometry_n;
    MediumSides _S1242 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_10->geometry_n);
    MediumSides sides_0 = _S1242;
    bool _S1243 = surface_10->encloses;
    if(_S1243)
    {
        (&sides_0)->behind = surface_10->volume;
        *&((&(&sides_0)->fillings)->x) = surface_10->fills;
        bool _S1244 = (dot_0(dir_15, _S1241)) > 0.0f;
        if(_S1244)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_11, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_16, uint depth_3, uint lobe_3, float length_3, float width_2, FKHit * own_3, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1245 = surface_11->geometry_n;
    ShadowContext _S1246 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_11->geometry_n, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
    bool _S1247 = surface_11->encloses;
    ShadowContext context_4;
    if(_S1247)
    {
        FKSurface faced_1 = *surface_11;
        float3  _S1248 = - _S1245;
        float3  _S1249 = _slang_select(turned_0, _S1248,_S1245);
        (&faced_1)->geometry_n = _S1249;
        FKMedium _S1250 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1251 = faced_1;
        FKMedium _S1252 = _S1250;
        MediumSides _S1253 = mediumSides_0(&_S1251, &_S1252, filling_1, dir_16, outside_1);
        ShadowContext _S1254 = ShadowContext_x24init_0(_S1253.behind.extinction, _S1253.front.extinction, _S1253.fillings, _S1245, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
        if(turned_0)
        {
            uint2  _S1255 = _S1253.fillings;
            ShadowContext _S1256 = ShadowContext_x24init_0(_S1253.front.extinction, _S1253.behind.extinction, uint2 {_S1255.y, _S1255.x}, _S1245, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
            context_4 = _S1256;
        }
        else
        {
            context_4 = _S1254;
        }
    }
    else
    {
        context_4 = _S1246;
    }
    return context_4;
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_8, TreeSample * light_2, float3  smooth_n_5, float3  geometry_n_3, BSDFMaterial * material_21, float eta_i_6, float eta_o_6, bool competing_1, uint random_state_13)
{
    float3  _S1257 = light_2->dir;
    bool _S1258 = (dot_0(geometry_n_3, - in_dir_8) * dot_0(geometry_n_3, light_2->dir)) <= 0.0f;
    FixedArray<float3 , 5>  throughputs_1;
    FixedArray<float, 5>  pdfs_4;
    float3  _S1259 = BSDF(in_dir_8, _S1257, smooth_n_5, *material_21, eta_i_6, eta_o_6, _S1258, random_state_13, &throughputs_1, &pdfs_4);
    bool _S1260 = !competing_1;
    bool _S1261;
    if(_S1260)
    {
        _S1261 = true;
    }
    else
    {
        _S1261 = (light_2->density) == 0.0f;
    }
    if(_S1261)
    {
        return _S1259 * light_2->radiance;
    }
    float3  _S1262 = make_float3 (0.0f);
    uint i_28 = 0U;
    float3  weighted_0 = _S1262;
    for(;;)
    {
        if(i_28 < 5U)
        {
        }
        else
        {
            break;
        }
        bool _S1263 = (pdfs_4[i_28]) > 0.0f;
        if(_S1263)
        {
            float _S1264 = light_2->density;
            float _S1265 = pdfs_4[i_28] / light_2->density;
            float3  weighted_1 = weighted_0 + throughputs_1[i_28] * make_float3 (pdfs_4[i_28]) / make_float3 (_S1264 * (1.0f + _S1265 * _S1265));
            weighted_0 = weighted_1;
        }
        uint i_29 = i_28 + 1U;
        i_28 = i_29;
    }
    return weighted_0 * light_2->radiance * make_float3 (light_2->density);
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_2, uint random_state_14, bool refracted_3, uint lobe_4, float pdf_7)
{
    SampleBSDF _S1266;
    (&_S1266)->unit_direction = unit_direction_1;
    (&_S1266)->throughput = throughput_2;
    (&_S1266)->random_state = random_state_14;
    (&_S1266)->refracted = refracted_3;
    (&_S1266)->lobe = lobe_4;
    (&_S1266)->pdf = pdf_7;
    return _S1266;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_9, float3  n_i_13, float n_i_dot_v_3, BSDFMaterial material_22, Weights w_14, uint random_state_15)
{
    Random _S1267 = draw(random_state_15, 3U);
    Random _S1268 = draw(random_state_15, 2147483651U);
    float _S1269 = _S1267.value;
    float _S1270 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1269 * _S1269))))));
    float _S1271 = 6.28318548202514648f * _S1268.value;
    float3  _S1272 = tangentToWorld(make_float3 (_S1270 * (F32_cos((_S1271))), _S1267.value, _S1270 * (F32_sin((_S1271)))), n_i_13);
    float3  _S1273 = sheenVelvetBSDF(_S1272, v_9, n_i_13, material_22, w_14);
    float _S1274 = sheenVelvetPDF(_S1267.value, n_i_dot_v_3, w_14);
    return SampleBSDF_x24init_0(_S1272, _S1273, _S1268.state, false, 4U, _S1274);
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1275 = (F32_sqrt((random_1_0)));
    float _S1276 = 6.28318548202514648f * random_2_0;
    float _S1277 = _S1275 * (F32_cos((_S1276)));
    float _S1278 = _S1275 * (F32_sin((_S1276)));
    float _S1279 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1277 * _S1277 - _S1278 * _S1278))))));
    return make_float3 (_S1277, _S1279, _S1278);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_3, float3  n_i_14, float n_i_dot_v_4, BSDFMaterial material_23, Weights w_15, uint random_state_16)
{
    Random _S1280 = draw(random_state_16, 3U);
    Random _S1281 = draw(random_state_16, 2147483651U);
    float3  _S1282 = sampleCosWeightedHemisphere(_S1280.value, _S1281.value);
    float _S1283 = translucentShare(material_23);
    bool _S1284 = u_3 < (w_15.p_diffuse * _S1283);
    float _S1285 = _S1282.y;
    float _S1286 = - _S1285;
    float _S1287 = _slang_select(_S1284, _S1286,_S1285);
    float3  _S1288 = tangentToWorld(make_float3 (_S1282.x, _S1287, _S1282.z), n_i_14);
    float3  _S1289 = diffuseBSDF(_S1288, n_i_14, material_23, w_15);
    float _S1290 = diffusePDF(_S1287, n_i_dot_v_4, material_23, w_15);
    return SampleBSDF_x24init_0(_S1288, _S1289, _S1281.state, _S1284, 0U, _S1290);
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_15, ToonProfile profile_3, Weights w_16, uint random_state_17)
{
    Random _S1291 = draw(random_state_17, 3U);
    Random _S1292 = draw(random_state_17, 2147483651U);
    float _S1293 = _S1291.value * profile_3.norm / 6.28318548202514648f;
    float _S1294 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1293)))), (1.0f))))));
    float _S1295 = (F32_acos((clamp_1(1.0f - _S1293, -1.0f, 1.0f))));
    float _S1296 = _slang_select(profile_3.glossy, _S1295,_S1294);
    float _S1297 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1298 = _S1296 < (profile_3.a);
    float _S1299 = _slang_select(_S1298, _S1296,_S1297);
    float t_23 = _S1299;
    int k_2 = int(0);
    for(;;)
    {
        if(k_2 < int(8))
        {
        }
        else
        {
            break;
        }
        float _S1300 = toonP(t_23, profile_3.a, profile_3.s);
        float _S1301 = _S1300 * (F32_sin((t_23)));
        float _S1302 = (F32_cos((t_23)));
        float _S1303 = _slang_select(profile_3.glossy, 1.0f,_S1302);
        float _S1304 = _S1301 * _S1303;
        float _S1305 = toonIntegral(t_23, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1306 = (_S1305 - _S1293) / _S1304;
        bool _S1307 = _S1304 > 0.0f;
        float _S1308 = _slang_select(_S1307, _S1306,0.0f);
        float _S1309 = clamp_1(t_23 - _S1308, 0.0f, profile_3.b);
        int k_3 = k_2 + int(1);
        t_23 = _S1309;
        k_2 = k_3;
    }
    float _S1310 = 6.28318548202514648f * _S1292.value;
    float _S1311 = (F32_sin((t_23)));
    float3  _S1312 = tangentToWorld(make_float3 (_S1311 * (F32_cos((_S1310))), (F32_cos((t_23))), _S1311 * (F32_sin((_S1310)))), profile_3.axis);
    float3  _S1313 = toonBSDF(_S1312, n_i_15, profile_3, w_16);
    bool _S1314 = (dot_0(n_i_15, _S1312)) < 0.0f;
    float _S1315 = toonPDF(_S1312, n_i_15, profile_3, w_16);
    return SampleBSDF_x24init_0(_S1312, _S1313, _S1292.state, _S1314, 6U, _S1315);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_3, float3  n_i_16, float alpha_8, AnisotropicFrame frame_6, BSDFMaterial material_24, Weights w_17, float pdf_h_3, float eta_i_7, float eta_o_7, uint random_state_18)
{
    float3  _S1316 = make_float3 (1.0f);
    SampleBSDF _S1317 = SampleBSDF_x24init_0(_S1316, _S1316, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S1317;
    (&sample_1)->unit_direction = w_17.refracted;
    (&sample_1)->random_state = random_state_18;
    (&sample_1)->refracted = true;
    (&sample_1)->lobe = 1U;
    float3  _S1318 = refractBSDF((&sample_1)->unit_direction, n_i_16, alpha_8, frame_6, material_24, w_17);
    (&sample_1)->throughput = _S1318;
    float _S1319 = refractPDF(dot_0((&sample_1)->unit_direction, ggx_n_3), pdf_h_3, w_17, eta_i_7, eta_o_7);
    (&sample_1)->pdf = _S1319;
    return sample_1;
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_9, float3  ggx_n_4, float3  n_i_17, float alpha_9, AnisotropicFrame frame_7, Weights w_18, float pdf_h_4, uint random_state_19)
{
    float3  _S1320 = make_float3 (1.0f);
    SampleBSDF _S1321 = SampleBSDF_x24init_0(_S1320, _S1320, 0U, false, 0U, 0.0f);
    SampleBSDF sample_2 = _S1321;
    float3  _S1322 = reflect_0(in_dir_9, ggx_n_4);
    float3  _S1323 = ((((_S1322)) * make_float3(rnorm3df(((_S1322)).x, ((_S1322)).y, ((_S1322)).z))));
    (&sample_2)->unit_direction = _S1323;
    (&sample_2)->random_state = random_state_19;
    (&sample_2)->lobe = 2U;
    float3  _S1324 = reflectBSDF((&sample_2)->unit_direction, n_i_17, alpha_9, frame_7, w_18);
    (&sample_2)->throughput = _S1324;
    float _S1325 = reflectPDF(pdf_h_4, w_18);
    (&sample_2)->pdf = _S1325;
    return sample_2;
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_10, float3  n_11, BSDFMaterial material_25, float eta_i_8, float eta_o_8, uint random_init_0, float2  screen_space_0)
{
    uint random_state_20 = random_init_0;
    float3  _S1326 = negate_0(in_dir_10);
    float _S1327 = dot_0(n_11, _S1326);
    float _S1328 = sign_0(_S1327);
    float3  n_i_18 = n_11 * make_float3 (_S1328);
    float _S1329 = (F32_abs((_S1327)));
    float _S1330 = material_25.roughness;
    float _S1331 = _S1330 * _S1330;
    AnisotropicFrame _S1332 = anisotropicFrame(material_25, n_i_18);
    SheenProfile _S1333 = sheenProfile(_S1326, n_i_18, material_25);
    float3  _S1334 = sampleHalfVector(_S1326, n_i_18, _S1331, _S1332, &random_state_20);
    Weights _S1335 = lobeWeights(in_dir_10, _S1326, n_i_18, _S1334, _S1332, _S1333, material_25, eta_i_8, eta_o_8);
    Random _S1336 = draw(random_state_20, 2U);
    random_state_20 = _S1336.state;
    bool _S1337 = (_S1336.value) < (_S1335.p_sheen_velvet);
    if(_S1337)
    {
        SampleBSDF _S1338 = sheenVelvetSample(_S1326, n_i_18, _S1329, material_25, _S1335, random_state_20);
        return _S1338;
    }
    float _S1339 = _S1336.value - _S1335.p_sheen_velvet;
    bool _S1340 = _S1339 < (_S1335.p_diffuse);
    if(_S1340)
    {
        SampleBSDF _S1341 = diffuseSample(_S1339, n_i_18, _S1329, material_25, _S1335, random_state_20);
        return _S1341;
    }
    bool _S1342 = _S1339 < (_S1335.p_diffuse + _S1335.p_toon);
    if(_S1342)
    {
        ToonProfile _S1343 = toonProfile(_S1326, n_i_18, material_25);
        SampleBSDF _S1344 = toonSample(n_i_18, _S1343, _S1335, random_state_20);
        return _S1344;
    }
    float _S1345 = vndfPDF(_S1326, _S1334, n_i_18, _S1329, _S1331, _S1332, _S1335.v_dot_h);
    bool _S1346 = (_S1339 - _S1335.p_toon) < (_S1335.p_diffuse + _S1335.p_refract);
    if(_S1346)
    {
        SampleBSDF _S1347 = refractSample(_S1334, n_i_18, _S1331, _S1332, material_25, _S1335, _S1345, eta_i_8, eta_o_8, random_state_20);
        return _S1347;
    }
    SampleBSDF _S1348 = reflectSample(in_dir_10, _S1334, n_i_18, _S1331, _S1332, _S1335, _S1345, random_state_20);
    return _S1348;
}

static __device__ bool boundsVolume_0(FKSurface * surface_12)
{
    return surface_12->encloses;
}

static __device__ Shift walk_0(Domain * dom_8, Reservoir * r_9, bool replay_2, float scale_4, Selection * sel_8)
{
    bool turned_1;
    bool is_inside_6;
    bool viewed_0;
    bool _S1349;
    bool _S1350;
    bool _S1351;
    bool scatter_2;
    uint b_7;
    uint layer_0;
    float3  spectral_weight_1;
    float3  throughput_3;
    float3  chain_throughput_1;
    float density_3;
    float spread_1;
    float width_3;
    float sky_pdf_1;
    float wavelength_10;
    float threshold_0;
    int _S1352;
    Shift ended_0;
    float density_4;
    float spread_2;
    float width_4;
    float sky_pdf_2;
    uint b_8;
    float spread_3;
    float width_5;
    float3  _S1353 = make_float3 (0.0f);
    Shift _S1354 = Shift_x24init_0(_S1353, 0.0f);
    uint _S1355 = r_9->path;
    uint _S1356 = extractBits_0(r_9->path, 0U, 5U);
    uint _S1357 = extractBits_0(_S1355, 5U, 5U);
    uint _S1358 = extractBits_0(_S1355, 10U, 2U);
    uint _S1359 = extractBits_0(_S1355, 12U, 3U);
    bool passes_0;
    if(replay_2)
    {
        bool _S1360 = _S1359 == 4U;
        uint _S1361 = _slang_select(_S1360, 1U,0U);
        uint _S1362 = _S1356 + _S1361;
        uint _S1363 = (fcptMaxBounces());
        bool _S1364 = _S1359 == 1U;
        if(_S1364)
        {
            passes_0 = true;
        }
        else
        {
            passes_0 = _S1359 == 2U;
        }
        uint _S1365 = _slang_select(passes_0, 1U,0U);
        passes_0 = _S1362 > (_S1363 + _S1365);
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        return _S1354;
    }
    uint _S1366 = _S1357 - 1U;
    bool _S1367 = _S1359 == 3U;
    uint _S1368 = _slang_select(_S1367, 1U,0U);
    uint _S1369 = _S1356 + _S1368;
    bool _S1370 = _S1358 == 0U;
    uint _S1371 = _slang_select(_S1370, _S1369,_S1366);
    FKHit _S1372 = (fcptReservoirHit((*r_9)));
    float3  _S1373 = dom_8->x0;
    float3  _S1374 = dom_8->x1 - dom_8->x0;
    float3  _S1375 = ((((_S1374)) * make_float3(rnorm3df(((_S1374)).x, ((_S1374)).y, ((_S1374)).z))));
    FKRay _S1376 = Ray_x24init_0(dom_8->x1, _S1375);
    FKRay ray_3 = _S1376;
    FKHit hit_4 = dom_8->hit;
    float3  scatter_in_0 = _S1353;
    float3  throughput_4 = make_float3 (1.0f);
    float3  weight_2 = throughput_4;
    float3  glowed_0 = _S1353;
    float3  extinction_in_0 = _S1353;
    float g_in_0 = 0.0f;
    uint filling_2 = 4294967295U;
    float _S1377 = dom_8->spread;
    float _S1378 = dom_8->width;
    float _S1379 = length_0(_S1374);
    NEEVertex _S1380 = NEEVertex_x24init_0(true, 0.0f, _S1353, _S1353, _S1353);
    NEEVertex nee_vertex_1 = _S1380;
    Vertex _S1381 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    Vertex prev_1 = _S1381;
    Reservoir _S1382 = (Reservoir{});
    Reservoir chain_1 = _S1382;
    uint _S1383 = r_9->seed;
    (&chain_1)->seed = r_9->seed;
    uint _S1384 = extractBits_0(_S1355, 24U, 8U);
    uint _S1385 = insertBits_0(0U, _S1384, 24U, 8U);
    (&chain_1)->path = _S1385;
    (&ray_3)->origin = _S1373;
    (&hit_4)->distance = _S1379;
    FKMedium _S1386 = (fcptCameraMedium(((&ray_3)->unit_direction), ((&hit_4)->distance), (&filling_2)));
    uint _S1387 = filling_2;
    bool _S1388 = (fcptVaryingUsed());
    uint _S1389 = _slang_select(_S1388, _S1387,4294967295U);
    filling_2 = _S1389;
    scatter_in_0 = _S1386.scatter;
    extinction_in_0 = _S1386.extinction;
    g_in_0 = _S1386.g;
    Reservoir _S1390 = chain_1;
    uint _S1391 = filling_2;
    for(;;)
    {
        bool _S1392 = (fcptVaryingUsed());
        if(_S1392)
        {
            passes_0 = _S1391 != 4294967295U;
        }
        else
        {
            passes_0 = false;
        }
        if(passes_0)
        {
            float _S1393 = (fcptMajorant((_S1391)));
            turned_1 = _S1393 > 0.0f;
        }
        else
        {
            turned_1 = any_1(scatter_in_0 > make_float3 (0.0f));
        }
        if(replay_2)
        {
            is_inside_6 = 4294967295U == _S1371;
        }
        else
        {
            is_inside_6 = false;
        }
        if(is_inside_6)
        {
            is_inside_6 = _S1358 == 1U;
        }
        else
        {
            is_inside_6 = false;
        }
        if(is_inside_6)
        {
            is_inside_6 = turned_1;
        }
        else
        {
            is_inside_6 = false;
        }
        if(is_inside_6)
        {
            ended_0 = _S1354;
            sky_pdf_1 = 0.0f;
            spread_1 = _S1377;
            width_3 = _S1378;
            density_3 = 1.0f;
            throughput_3 = throughput_4;
            b_7 = 4294967295U;
            passes_0 = true;
            break;
        }
        bool _S1394 = (&prev_1)->rough;
        if(_S1394)
        {
            is_inside_6 = !turned_1;
        }
        else
        {
            is_inside_6 = false;
        }
        (&prev_1)->rough = is_inside_6;
        uint _S1395 = stream(_S1383, 384U);
        uint tracking_0 = _S1395;
        weight_2 = throughput_4;
        glowed_0 = _S1353;
        b_7 = 4294967295U;
        spectral_weight_1 = throughput_4;
        density_3 = 1.0f;
        spread_1 = _S1377;
        width_3 = _S1378;
        sky_pdf_1 = 0.0f;
        for(;;)
        {
            if(((&hit_4)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S1352 = int(1);
                break;
            }
            float _S1396 = (&hit_4)->distance;
            if(passes_0)
            {
                float3  _S1397 = (&ray_3)->origin;
                float3  _S1398 = (&ray_3)->unit_direction;
                float _S1399 = (&hit_4)->distance;
                bool _S1400 = b_7 == 4294967295U;
                uint _S1401 = _slang_select(_S1400, 0U,b_7);
                uint _S1402 = (&prev_1)->lobe;
                uint _S1403 = _slang_select(_S1400, 3U,_S1402);
                float _S1404 = (fcptTrackMedium((_S1391), (_S1397), (_S1398), (_S1399), (&tracking_0), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1401), (_S1403), (_S1400)));
                wavelength_10 = _S1404;
            }
            else
            {
                if(turned_1)
                {
                    uint _S1405 = noiseAddress(_S1383, b_7);
                    Random _S1406 = draw(_S1405, 10U);
                    float _S1407 = 3.0f * _S1406.value;
                    uint _S1408 = (U32_min((uint(_S1407)), (2U)));
                    float _S1409 = - (F32_log((1.0f - (_S1407 - float(_S1408))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S1408);
                    wavelength_10 = _S1409;
                }
                else
                {
                    wavelength_10 = _S1396;
                }
            }
            bool _S1410 = !(wavelength_10 < ((&hit_4)->distance));
            if(_S1410)
            {
                _S1352 = int(1);
                break;
            }
            if(passes_0)
            {
                is_inside_6 = !replay_2;
            }
            else
            {
                is_inside_6 = false;
            }
            if(is_inside_6)
            {
                uint _S1411 = b_7 + 1U;
                uint _S1412 = (fcptMaxBounces());
                viewed_0 = _S1411 <= _S1412;
            }
            else
            {
                viewed_0 = false;
            }
            if(viewed_0)
            {
                float3  _S1413 = pathColor(spectral_weight_1 * glowed_0, throughput_4, 0.0f);
                float3  _S1414 = _S1413 / make_float3 (density_3);
                float3  _S1415 = sel_8->glow + _S1414;
                sel_8->glow = _S1415;
            }
            else
            {
            }
            glowed_0 = _S1353;
            uint b_9 = b_7 + 1U;
            uint _S1416 = (fcptMaxBounces());
            bool _S1417 = b_9 > _S1416;
            if(_S1417)
            {
                _S1352 = int(0);
                ended_0 = _S1354;
                wavelength_10 = spread_1;
                threshold_0 = width_3;
                throughput_3 = spectral_weight_1;
                layer_0 = b_9;
                break;
            }
            float3  _S1418 = (&ray_3)->origin + make_float3 (wavelength_10) * (&ray_3)->unit_direction;
            (&ray_3)->origin = _S1418;
            bool _S1419 = !passes_0;
            if(_S1419)
            {
                float3  _S1420 = flightWeight_0(scatter_in_0, extinction_in_0, wavelength_10, true);
                float3  _S1421 = spectral_weight_1 * _S1420;
                throughput_3 = _S1421;
            }
            else
            {
                float3  _S1422 = spectral_weight_1 * weight_2;
                throughput_3 = _S1422;
            }
            uint _S1423 = stream(_S1383, b_9 + 320U);
            tracking_0 = _S1423;
            weight_2 = throughput_4;
            float width_6 = width_3 + spread_1 * wavelength_10;
            float _S1424 = spread_1 + 3.14159274101257324f;
            bool _S1425 = !replay_2;
            if(_S1425)
            {
                _S1349 = true;
            }
            else
            {
                bool _S1426 = b_9 == _S1371;
                if(_S1426)
                {
                    _S1349 = _S1419;
                }
                else
                {
                    _S1349 = false;
                }
            }
            if(_S1349)
            {
                float3  _S1427 = (&ray_3)->origin;
                float3  _S1428 = (&ray_3)->unit_direction;
                float3  _S1429 = (&ray_3)->unit_direction;
                uint _S1430 = noiseAddress(_S1383, b_9);
                float3  _S1431 = extinction_in_0;
                float3  _S1432 = extinction_in_0;
                uint2  _S1433 = make_uint2 (_S1391);
                float3  _S1434 = (&ray_3)->unit_direction;
                uint _S1435 = arrivalLobe_0(b_9, (&prev_1)->lobe);
                FKHit _S1436 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1437 = _S1436;
                ShadowContext _S1438 = ShadowContext_x24init_0(_S1431, _S1432, _S1433, _S1434, b_9, _S1435, false, wavelength_10, width_6, &_S1437, false);
                ShadowContext _S1439 = _S1438;
                TreeSample _S1440 = sampleLightTree_0(_S1427, _S1428, _S1429, 0.0f, true, _S1430, &_S1439);
                float _S1441 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S1440.dir));
                uint _S1442 = (fcptMaxBounces());
                bool _S1443 = b_9 < _S1442;
                if(_S1443)
                {
                    _S1350 = (_S1440.density) > 0.0f;
                }
                else
                {
                    _S1350 = false;
                }
                float _S1444 = _slang_select(_S1350, _S1441,0.0f);
                float3  _S1445 = throughput_3 * _S1440.radiance;
                float _S1446 = powerHeuristic(_S1440.density, _S1444);
                float3  _S1447 = pathColor(_S1445 * make_float3 (_S1441 * _S1446), throughput_4, 0.0f);
                chain_throughput_1 = _S1447;
            }
            else
            {
                chain_throughput_1 = _S1353;
            }
            if(replay_2)
            {
                _S1350 = b_9 == _S1371;
            }
            else
            {
                _S1350 = false;
            }
            if(_S1350)
            {
                bool _S1448 = _S1358 == 2U;
                if(_S1448)
                {
                    float _S1449 = resamplingTarget(chain_throughput_1);
                    passes_0 = _S1449 > 0.0f;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    Shift _S1450 = Shift_x24init_0(chain_throughput_1, 1.0f);
                    _S1352 = int(0);
                    ended_0 = _S1450;
                    wavelength_10 = _S1424;
                    threshold_0 = width_6;
                    layer_0 = b_9;
                    break;
                }
                _S1352 = int(0);
                ended_0 = _S1354;
                wavelength_10 = _S1424;
                threshold_0 = width_6;
                layer_0 = b_9;
                break;
            }
            if(replay_2)
            {
                uint _S1451 = (fcptMaxBounces());
                _S1351 = b_9 >= _S1451;
            }
            else
            {
                _S1351 = false;
            }
            if(_S1351)
            {
                _S1352 = int(0);
                ended_0 = _S1354;
                wavelength_10 = _S1424;
                threshold_0 = width_6;
                layer_0 = b_9;
                break;
            }
            if(_S1425)
            {
                Reservoir candidate_4 = _S1390;
                uint _S1452 = extractBits_0(_S1390.path, 24U, 8U);
                uint _S1453 = insertBits_0(0U, _S1452, 24U, 8U);
                uint _S1454 = extractBits_0(_S1390.path, 10U, 2U);
                bool _S1455 = _S1454 == 1U;
                if(_S1455)
                {
                    float3  _S1456 = safeDivide(chain_throughput_1, _S1353);
                    (&candidate_4)->radiance = _S1456;
                }
                else
                {
                    uint _S1457 = insertBits_0(_S1453, b_9 + 1U, 5U, 5U);
                    uint _S1458 = insertBits_0(_S1457, 2U, 10U, 2U);
                    (&candidate_4)->path = _S1458;
                }
                Reservoir _S1459 = withEnd(candidate_4, 0U, b_9, chain_throughput_1);
                offer(sel_8, _S1459, chain_throughput_1 * make_float3 (scale_4) / make_float3 (density_3));
                float _S1460 = survivalProbability(abs_0(throughput_3), density_3);
                uint _S1461 = (fcptMaxBounces());
                bool _S1462 = b_9 >= _S1461;
                if(_S1462)
                {
                    scatter_2 = true;
                }
                else
                {
                    bool _S1463 = _S1460 < 1.0f;
                    if(_S1463)
                    {
                        uint _S1464 = noiseAddress(_S1383, b_9);
                        Random _S1465 = draw(_S1464, 8U);
                        scatter_2 = _S1460 < (_S1465.value);
                    }
                    else
                    {
                        scatter_2 = false;
                    }
                }
                if(scatter_2)
                {
                    _S1352 = int(0);
                    ended_0 = _S1354;
                    wavelength_10 = _S1424;
                    threshold_0 = width_6;
                    layer_0 = b_9;
                    break;
                }
                float _S1466 = density_3 * _S1460;
                density_3 = _S1466;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S1467 = noiseAddress(_S1383, b_9);
            float3  _S1468 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S1467, &phase_pdf_0);
            (&ray_3)->unit_direction = _S1468;
            NEEVertex _S1469 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_3)->origin, _S1353, (&ray_3)->origin);
            nee_vertex_1 = _S1469;
            Vertex _S1470 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_1 = _S1470;
            float _S1471 = (&prev_1)->pdf;
            FKRay _S1472 = ray_3;
            FKHit _S1473 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S1474 = (fcptTraverseInstanceBVH((_S1472), (true), (4.294967296e+09f), (false), (_S1473), (false)));
            hit_4 = _S1474;
            b_7 = b_9;
            spectral_weight_1 = throughput_3;
            spread_1 = _S1424;
            width_3 = width_6;
            sky_pdf_1 = _S1471;
        }
        if(_S1352 != int(1))
        {
            spread_1 = wavelength_10;
            width_3 = threshold_0;
            b_7 = layer_0;
            passes_0 = true;
            break;
        }
        ended_0 = _S1354;
        throughput_3 = spectral_weight_1;
        passes_0 = false;
        break;
    }
    if(passes_0)
    {
        return ended_0;
    }
    bool _S1475 = b_7 == 4294967295U;
    bool _S1476 = ((&hit_4)->instance_index) == 4294967295U;
    if(_S1476)
    {
        Reservoir _S1477 = chain_1;
        FKRay _S1478 = ray_3;
        Vertex _S1479 = prev_1;
        NEEVertex _S1480 = nee_vertex_1;
        Shift _S1481 = escape_0(r_9, replay_2, _S1371, _S1358, _S1356, _S1359, scale_4, _S1385, &_S1477, _S1353, b_7, &_S1478, throughput_3, density_3, &_S1479, &_S1480, sky_pdf_1, throughput_4, 0.0f, sel_8);
        return _S1481;
    }
    FKHit _S1482 = hit_4;
    uint _S1483 = filling_2;
    float3  _S1484 = scatter_in_0;
    float3  _S1485 = extinction_in_0;
    float3  _S1486 = weight_2;
    float3  _S1487 = glowed_0;
    float3  _S1488 = (&ray_3)->origin + make_float3 (_S1482.distance) * (&ray_3)->unit_direction;
    (&ray_3)->origin = _S1488;
    bool _S1489 = (fcptVaryingUsed());
    if(_S1489)
    {
        passes_0 = _S1483 != 4294967295U;
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        bool _S1490 = !replay_2;
        if(_S1490)
        {
            float3  _S1491 = pathColor(throughput_3 * _S1487, throughput_4, 0.0f);
            float3  _S1492 = _S1491 / make_float3 (density_3);
            float3  _S1493 = sel_8->glow + _S1492;
            sel_8->glow = _S1493;
        }
        else
        {
        }
        float3  _S1494 = throughput_3 * _S1486;
        throughput_3 = _S1494;
    }
    else
    {
        bool _S1495 = any_1(_S1485 > _S1353);
        if(_S1495)
        {
            float3  _S1496 = flightWeight_0(_S1484, _S1485, _S1482.distance, false);
            float3  _S1497 = throughput_3 * _S1496;
            throughput_3 = _S1497;
        }
        else
        {
        }
    }
    float width_7 = width_3 + spread_1 * _S1482.distance;
    uint _S1498 = b_7 + 1U;
    b_7 = _S1498;
    layer_0 = 0U;
    width_3 = width_7;
    passes_0 = false;
    wavelength_10 = 0.0f;
    threshold_0 = 0.0f;
    turned_1 = false;
    is_inside_6 = false;
    spectral_weight_1 = throughput_4;
    chain_throughput_1 = _S1353;
    float3  reconnection_0 = _S1353;
    viewed_0 = _S1475;
    for(;;)
    {
        bool _S1499 = ((&hit_4)->is_point_light) == 1U;
        if(replay_2)
        {
            _S1349 = _S1358 == 1U;
        }
        else
        {
            _S1349 = false;
        }
        if(_S1349)
        {
            _S1350 = b_7 == _S1357;
        }
        else
        {
            _S1350 = false;
        }
        if(_S1350)
        {
            bool _S1500 = ((&hit_4)->instance_index) != (_S1372.instance_index);
            if(_S1500)
            {
                _S1351 = true;
            }
            else
            {
                _S1351 = ((&hit_4)->triangle_index) != (_S1372.triangle_index);
            }
        }
        else
        {
            _S1351 = false;
        }
        if(_S1351)
        {
            return _S1354;
        }
        FKMedium _S1501 = Medium_x24init_0(_S1353, _S1353, 0.0f);
        BSDFMaterial _S1502 = Material_x24init_0(_S1353, _S1353, 0.0f, 0.0f, 0.0f, 0.0f, _S1353, throughput_4, 1.0f, _S1353, _S1353, 0.5f, 0.0f, 0.0f, _S1353, 0.0f, _S1353, 0.0f);
        FKMedium _S1503 = _S1501;
        FKSurface _S1504 = Surface_x24init_0(_S1353, _S1353, 0.0f, &_S1502, false, 0U, 1.0f, false, &_S1503, 4294967295U, _S1353);
        bool _S1505 = !_S1499;
        bool is_inside_7;
        float3  throughput_5;
        float3  front_n_0;
        float geometry_density_0;
        FKSurface surface_13;
        if(_S1505)
        {
            uint _S1506 = noiseAddress(_S1383, b_7);
            uint _S1507 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            FKSurface _S1508 = (fcptSurfaceAtPath((hit_4), ((&ray_3)->origin), (_S1506), (width_3), (layer_0), (b_7), (_S1507), ((&ray_3)->unit_direction)));
            bool _S1509 = !passes_0;
            FKSurface _S1510 = _S1508;
            FKSurface _S1511 = emitting_0(&_S1510, _S1509);
            uint _S1512 = noiseAddress(_S1383, b_7);
            Random _S1513 = draw(_S1512, 9U);
            FKSurface _S1514 = _S1511;
            FKSurface _S1515 = uncovered_0(&_S1514, _S1513.value);
            float _S1516 = facingSign(_S1515.material.transmission, _S1515.geometry_n, (&ray_3)->unit_direction);
            bool _S1517 = _S1516 < 0.0f;
            bool _S1518 = (_S1515.material.transmission) > 0.0f;
            if(_S1518)
            {
                bool _S1519 = arrivesBehind_0((&ray_3)->unit_direction, _S1515.geometry_n);
                scatter_2 = _S1519;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1520 = _S1515;
            FKSurface _S1521 = facingRay_0(&_S1520, (&ray_3)->unit_direction);
            if(passes_0)
            {
                bool _S1522 = arrivesBehind_0((&ray_3)->unit_direction, _S1521.geometry_n);
                is_inside_7 = _S1522;
            }
            else
            {
                is_inside_7 = scatter_2;
            }
            if(is_inside_7)
            {
                float _S1523 = (&hit_4)->distance;
                float _S1524 = upsample(_S1521.material.absorption, wavelength_10);
                float3  _S1525 = make_float3 (_S1524);
                bool _S1526 = wavelength_10 > 0.0f;
                float3  _S1527 = _slang_select(_S1526, _S1525,_S1521.material.absorption);
                float3  _S1528 = beerLambert(_S1523, _S1527);
                float3  _S1529 = throughput_3 * _S1528;
                throughput_5 = _S1529;
            }
            else
            {
                throughput_5 = throughput_3;
            }
            bool _S1530 = !_S1521.skip;
            float geometry_density_1 = (F32_abs((dot_0(_S1521.geometry_n, (&ray_3)->unit_direction)))) / ((&hit_4)->distance * (&hit_4)->distance);
            bool _S1531 = b_7 == _S1498;
            if(_S1531)
            {
                float _S1532 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1532;
            }
            else
            {
                geometry_density_0 = threshold_0;
            }
            float _S1533 = geometry_density_0;
            scatter_2 = _S1530;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S1533;
            surface_13 = _S1521;
            front_n_0 = _S1515.smooth_n;
            turned_1 = _S1517;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            surface_13 = _S1504;
            throughput_5 = throughput_3;
            front_n_0 = _S1353;
            is_inside_7 = is_inside_6;
        }
        bool _S1534;
        if(scatter_2)
        {
            _S1534 = (&prev_1)->rough;
        }
        else
        {
            _S1534 = false;
        }
        bool _S1535;
        if(_S1534)
        {
            _S1535 = ((&prev_1)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S1535 = false;
        }
        FKSurface _S1536 = surface_13;
        float _S1537 = dot_0(surface_13.smooth_n, - (&ray_3)->unit_direction);
        bool _S1538 = (fcptDispersionUsed());
        bool _S1539;
        if(_S1538)
        {
            _S1539 = wavelength_10 == 0.0f;
        }
        else
        {
            _S1539 = false;
        }
        bool _S1540;
        if(_S1539)
        {
            _S1540 = scatter_2;
        }
        else
        {
            _S1540 = false;
        }
        bool _S1541;
        if(_S1540)
        {
            bool _S1542 = dispersive(surface_13.material);
            _S1541 = _S1542;
        }
        else
        {
            _S1541 = false;
        }
        float3  throughput_6;
        if(_S1541)
        {
            uint _S1543 = stream(_S1383, 512U);
            Random _S1544 = pcg(_S1543);
            uint _S1545 = extractBits_0(_S1355, 25U, 7U);
            float _S1546 = (float(_S1545) + _S1544.value) / 128.0f;
            uint _S1547 = extractBits_0(_S1355, 24U, 1U);
            bool _S1548 = _S1547 == 1U;
            float _S1549 = _slang_select(_S1548, _S1546,_S1544.value);
            float2  _S1550 = sampleWavelength(_S1549);
            float wavelength_11 = _S1550.x;
            float3  _S1551 = wavelengthWeights(wavelength_11);
            float3  _S1552 = _S1551 / make_float3 (_S1550.y);
            float _S1553 = upsample(throughput_5, wavelength_11);
            float3  _S1554 = make_float3 (_S1553);
            float _S1555 = upsample(scatter_in_0, wavelength_11);
            float3  _S1556 = make_float3 (_S1555);
            scatter_in_0 = _S1556;
            float _S1557 = upsample(extinction_in_0, wavelength_11);
            float3  _S1558 = make_float3 (_S1557);
            extinction_in_0 = _S1558;
            wavelength_10 = wavelength_11;
            throughput_6 = _S1554;
            spectral_weight_1 = _S1552;
        }
        else
        {
            throughput_6 = throughput_5;
        }
        BSDFMaterial _S1559 = pathMaterial(surface_13.material, wavelength_10);
        float2  _S1560 = wavelengthEta(_S1559, _S1537, wavelength_10);
        bool _S1561;
        if(scatter_2)
        {
            uint _S1562 = (fcptMaxBounces());
            _S1561 = b_7 <= _S1562;
        }
        else
        {
            _S1561 = false;
        }
        bool _S1563;
        if(_S1561)
        {
            bool _S1564 = neeDecision(_S1559, _S1537, _S1560.x, _S1560.y);
            _S1563 = _S1564;
        }
        else
        {
            _S1563 = false;
        }
        bool _S1565;
        if(passes_0)
        {
            _S1565 = true;
        }
        else
        {
            _S1565 = layer_0 != 0U;
        }
        bool nee_0;
        if(_S1565)
        {
            nee_0 = false;
        }
        else
        {
            nee_0 = _S1563;
        }
        bool _S1566 = (fcptHairUsed());
        bool _S1567;
        if(_S1566)
        {
            float3  _S1568 = surface_13.hair;
            _S1567 = (dot_0(_S1568, _S1568)) > 0.0f;
        }
        else
        {
            _S1567 = false;
        }
        bool _S1569;
        if(_S1567)
        {
            _S1569 = true;
        }
        else
        {
            BSDFMaterial _S1570 = _S1559;
            bool _S1571 = isTranslucent_0(&_S1570);
            _S1569 = _S1571;
        }
        bool _S1572;
        if(_S1569)
        {
            _S1572 = true;
        }
        else
        {
            bool _S1573 = (_S1559.transmission) > 0.0f;
            if(_S1573)
            {
                uint _S1574 = (fcptLayers((hit_4)));
                _S1572 = _S1574 == 1U;
            }
            else
            {
                _S1572 = false;
            }
        }
        float3  _S1575 = emitted_0(_S1559.emissive, (&ray_3)->unit_direction, front_n_0);
        float3  emission_0;
        if(_S1499)
        {
            float3  _S1576 = (fcptCalculatePointLightContrib(((&hit_4)->instance_index)));
            emission_0 = _S1576;
        }
        else
        {
            emission_0 = _S1575;
        }
        bool _S1577 = !replay_2;
        bool _S1578;
        if(_S1577)
        {
            _S1578 = true;
        }
        else
        {
            _S1578 = b_7 >= _S1371;
        }
        bool _S1579;
        if(_S1578)
        {
            float _S1580 = rgb_to_greyscale(emission_0);
            _S1579 = _S1580 > 0.0f;
        }
        else
        {
            _S1579 = false;
        }
        float3  emission_1;
        if(_S1579)
        {
            NEEVertex _S1581 = nee_vertex_1;
            FKHit _S1582 = hit_4;
            float _S1583 = emissionWeight_0(&_S1581, &_S1582, (&ray_3)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1583);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1584;
        if(replay_2)
        {
            _S1584 = _S1358 == 1U;
        }
        else
        {
            _S1584 = false;
        }
        bool _S1585;
        if(_S1584)
        {
            _S1585 = b_7 > _S1357;
        }
        else
        {
            _S1585 = false;
        }
        bool _S1586;
        if(_S1585)
        {
            _S1586 = b_7 == _S1356;
        }
        else
        {
            _S1586 = false;
        }
        bool _S1587;
        if(_S1586)
        {
            bool _S1588 = _S1359 == 1U;
            if(_S1588)
            {
                _S1587 = true;
            }
            else
            {
                _S1587 = _S1359 == 2U;
            }
        }
        else
        {
            _S1587 = false;
        }
        if(_S1587)
        {
            bool _S1589 = _S1499 != (_S1359 == 2U);
            if(_S1589)
            {
                return _S1354;
            }
            float3  _S1590 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_10);
            return Shift_x24init_0(_S1590 / make_float3 (r_9->jac), density_3 / r_9->jac);
        }
        uint _S1591 = extractBits_0((&chain_1)->path, 10U, 2U);
        bool _S1592 = _S1591 == 1U;
        Reservoir here_0 = chain_1;
        uint _S1593 = insertBits_0(_S1385, b_7, 5U, 5U);
        uint _S1594 = insertBits_0(_S1593, 1U, 10U, 2U);
        uint _S1595 = insertBits_0(_S1594, (&prev_1)->lobe, 15U, 3U);
        bool _S1596 = (&prev_1)->inside;
        uint _S1597 = _slang_select(_S1596, 1U,0U);
        uint _S1598 = insertBits_0(_S1595, _S1597, 22U, 1U);
        (&here_0)->path = _S1598;
        uint _S1599 = (&here_0)->path;
        bool _S1600 = wavelength_10 > 0.0f;
        uint _S1601 = _slang_select(_S1600, 1U,0U);
        uint _S1602 = insertBits_0(_S1599, _S1601, 23U, 1U);
        (&here_0)->path = _S1602;
        float _S1603 = (&prev_1)->pdf * geometry_density_0;
        (&here_0)->jac = _S1603;
        fcptWithReservoirHit((&here_0), (&hit_4));
        bool _S1604;
        if(replay_2)
        {
            _S1604 = _S1358 == 1U;
        }
        else
        {
            _S1604 = false;
        }
        bool _S1605;
        if(_S1604)
        {
            _S1605 = b_7 == _S1357;
        }
        else
        {
            _S1605 = false;
        }
        bool _S1606 = b_7 == _S1371;
        bool _S1607;
        if(_S1606)
        {
            bool _S1608 = !scatter_2;
            if(_S1608)
            {
                _S1607 = true;
            }
            else
            {
                bool _S1609 = _S1358 != 1U;
                if(_S1609)
                {
                    _S1607 = _S1358 != 3U;
                }
                else
                {
                    _S1607 = false;
                }
            }
        }
        else
        {
            _S1607 = false;
        }
        bool _S1610;
        if(_S1607)
        {
            _S1610 = _S1358 == 2U;
        }
        else
        {
            _S1610 = false;
        }
        bool _S1611;
        if(_S1610)
        {
            _S1611 = !_S1535;
        }
        else
        {
            _S1611 = false;
        }
        bool _S1612;
        if(_S1611)
        {
            _S1612 = _S1359 != 4U;
        }
        else
        {
            _S1612 = false;
        }
        bool _S1613 = _S1357 == _S1356;
        bool _S1614;
        if(_S1613)
        {
            _S1614 = _S1359 == 0U;
        }
        else
        {
            _S1614 = false;
        }
        bool _S1615;
        if(_S1614)
        {
            _S1615 = ((&hit_4)->instance_index) == (_S1372.instance_index);
        }
        else
        {
            _S1615 = false;
        }
        bool _S1616;
        if(_S1615)
        {
            _S1616 = ((&hit_4)->triangle_index) == (_S1372.triangle_index);
        }
        else
        {
            _S1616 = false;
        }
        bool _S1617;
        if(_S1616)
        {
            _S1617 = _S1535;
        }
        else
        {
            _S1617 = false;
        }
        bool _S1618 = _slang_select(_S1605, _S1617,_S1612);
        bool _S1619;
        if(nee_0)
        {
            _S1619 = _slang_select(replay_2, _S1618,scatter_2);
        }
        else
        {
            _S1619 = false;
        }
        TreeSample _S1620 = TreeSample_x24init_0(_S1353, _S1353, 0.0f, 0U);
        uint2  _S1621 = make_uint2 (0U);
        float2  _S1622 = make_float2 (0.0f);
        FKHit _S1623 = Hit_x24init_0(_S1622, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1624 = _S1623;
        ShadowContext _S1625 = ShadowContext_x24init_0(_S1353, _S1353, _S1621, _S1353, 0U, 0U, false, 0.0f, 0.0f, &_S1624, false);
        bool _S1626;
        if(nee_0)
        {
            _S1626 = _S1578;
        }
        else
        {
            _S1626 = false;
        }
        ShadowContext context_5;
        if(_S1626)
        {
            uint _S1627 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            FKMedium _S1628 = (fcptOutsideMedium((hit_4)));
            FKSurface _S1629 = surface_13;
            FKHit _S1630 = hit_4;
            FKMedium _S1631 = _S1628;
            ShadowContext _S1632 = shadowContext_0(&_S1629, turned_1, extinction_in_0, filling_2, (&ray_3)->unit_direction, b_7, _S1627, (&hit_4)->distance, width_3, &_S1630, _S1567, &_S1631);
            context_5 = _S1632;
        }
        else
        {
            context_5 = _S1625;
        }
        float3  throughput_7;
        float3  lit_0;
        TreeSample light_3;
        if(_S1619)
        {
            float3  _S1633 = (&ray_3)->origin;
            if(_S1567)
            {
                throughput_7 = _S1353;
            }
            else
            {
                throughput_7 = _S1536.smooth_n;
            }
            FKSurface _S1634 = surface_13;
            uint _S1635 = noiseAddress(_S1383, b_7);
            ShadowContext _S1636 = context_5;
            TreeSample _S1637 = sampleLightTree_0(_S1633, throughput_7, surface_13.geometry_n, surface_13.geometry_offset, _S1572, _S1635, &_S1636);
            bool _S1638 = any_1((_S1637.radiance) != _S1353);
            if(_S1638)
            {
                if(_S1567)
                {
                    uint _S1639 = (fcptMaxBounces());
                    bool _S1640 = b_7 < _S1639;
                    FKSurface _S1641 = surface_13;
                    TreeSample _S1642 = _S1637;
                    float3  _S1643 = hairLight_0(&_S1641, (&ray_3)->unit_direction, &_S1642, _S1640);
                    lit_0 = _S1643;
                }
                else
                {
                    float _S1644 = _S1560.x;
                    float _S1645 = _S1560.y;
                    uint _S1646 = (fcptMaxBounces());
                    bool _S1647 = b_7 < _S1646;
                    TreeSample _S1648 = _S1637;
                    BSDFMaterial _S1649 = _S1559;
                    float3  _S1650 = lightBSDF_0((&ray_3)->unit_direction, &_S1648, _S1536.smooth_n, _S1634.geometry_n, &_S1649, _S1644, _S1645, _S1647, surface_13.random_state);
                    lit_0 = _S1650;
                }
            }
            else
            {
                lit_0 = _S1353;
            }
            light_3 = _S1637;
        }
        else
        {
            light_3 = _S1620;
            lit_0 = _S1353;
        }
        bool _S1651;
        bool viewed_1;
        bool refracted_4;
        bool wrong_side_0;
        bool _S1652;
        float density_5;
        if(_S1605)
        {
            bool _S1653 = !_S1535;
            if(_S1653)
            {
                return _S1354;
            }
            uint _S1654 = extractBits_0(_S1355, 23U, 1U);
            bool _S1655 = _S1600 != (_S1654 == 1U);
            if(_S1655)
            {
                return _S1354;
            }
            float3  throughput_8 = throughput_6 * make_float3 (geometry_density_0);
            float density_6 = density_3 * geometry_density_0;
            if(_S1613)
            {
                _S1651 = _S1359 == 1U;
            }
            else
            {
                _S1651 = false;
            }
            if(_S1651)
            {
                float3  _S1656 = pathColor(throughput_8 * emission_1, spectral_weight_1, wavelength_10);
                return Shift_x24init_0(_S1656 / make_float3 (r_9->jac), density_6 / r_9->jac);
            }
            if(_S1613)
            {
                viewed_1 = _S1359 == 0U;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                bool _S1657 = !nee_0;
                if(_S1657)
                {
                    passes_0 = true;
                }
                else
                {
                    float _S1658 = rgb_to_greyscale(light_3.radiance);
                    passes_0 = !(_S1658 > 0.0f);
                }
                if(passes_0)
                {
                    return _S1354;
                }
                float3  _S1659 = pathColor(throughput_8 * lit_0, spectral_weight_1, wavelength_10);
                return Shift_x24init_0(_S1659 / make_float3 (r_9->jac), density_6 / r_9->jac);
            }
            if(_S1613)
            {
                refracted_4 = _S1359 == 4U;
            }
            else
            {
                refracted_4 = false;
            }
            if(refracted_4)
            {
                bool _S1660 = !nee_0;
                if(_S1660)
                {
                    return _S1354;
                }
                bool _S1661 = (fcptWorldReadsPath());
                if(_S1661)
                {
                    float _S1662 = environmentPdf_0(r_9->dir);
                    uint _S1663 = b_7 + 1U;
                    FKSurface _S1664 = surface_13;
                    float3  _S1665 = skyColor_0((&ray_3)->unit_direction, r_9->dir, &_S1664, wavelength_10, _S1560, is_inside_7, _S1662, surface_13.random_state, _S1663);
                    float3  _S1666 = pathColor(throughput_8 * (_S1665 * r_9->radiance), spectral_weight_1, wavelength_10);
                    return Shift_x24init_0(_S1666 / make_float3 (r_9->jac), density_6 / r_9->jac);
                }
                float _S1667 = environmentPdf_0(r_9->dir);
                float3  _S1668 = skyBSDF((&ray_3)->unit_direction, r_9->dir, surface_13, _S1559, _S1560, is_inside_7, _S1667, surface_13.random_state);
                float3  _S1669 = pathColor(throughput_8 * _S1668 * r_9->radiance, spectral_weight_1, wavelength_10);
                return Shift_x24init_0(_S1669 / make_float3 (r_9->jac), density_6 / r_9->jac);
            }
            uint _S1670 = extractBits_0(_S1355, 21U, 1U);
            bool _S1671 = nee_0 != (_S1670 == 1U);
            if(_S1671)
            {
                return _S1354;
            }
            throughput_7 = throughput_8;
            density_5 = density_6;
        }
        else
        {
            if(replay_2)
            {
                _S1651 = _S1606;
            }
            else
            {
                _S1651 = false;
            }
            if(_S1651)
            {
                bool _S1672 = !scatter_2;
                if(_S1672)
                {
                    viewed_1 = true;
                }
                else
                {
                    bool _S1673 = _S1358 != 1U;
                    if(_S1673)
                    {
                        viewed_1 = _S1358 != 3U;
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
                bool _S1674 = _S1358 == 2U;
                if(_S1674)
                {
                    passes_0 = nee_0;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1535;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1359 == 4U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    if(_S1567)
                    {
                        return _S1354;
                    }
                    uint _S1675 = noiseAddress(_S1383, b_7);
                    FKRay _S1676 = ray_3;
                    FKSurface _S1677 = surface_13;
                    ShadowContext _S1678 = context_5;
                    SkySample _S1679 = sampleSky_0(&_S1676, &_S1677, wavelength_10, _S1560, is_inside_7, _S1675, surface_13.random_state, &_S1678);
                    float3  _S1680 = pathColor(throughput_6 * _S1679.color, spectral_weight_1, wavelength_10);
                    return Shift_x24init_0(_S1680, 1.0f);
                }
                if(_S1674)
                {
                    passes_0 = nee_0;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1535;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float _S1681 = rgb_to_greyscale(light_3.radiance);
                    bool _S1682 = !(_S1681 > 0.0f);
                    if(_S1682)
                    {
                        return _S1354;
                    }
                    float3  _S1683 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_10);
                    return Shift_x24init_0(_S1683, 1.0f);
                }
                if(_S1370)
                {
                    passes_0 = _S1359 == 2U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1499;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float3  _S1684 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_10);
                    return Shift_x24init_0(_S1684, 1.0f);
                }
                if(_S1370)
                {
                    passes_0 = _S1359 == 1U;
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
                    passes_0 = !_S1535;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float3  _S1685 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_10);
                    return Shift_x24init_0(_S1685, 1.0f);
                }
                return _S1354;
            }
            else
            {
                if(_S1577)
                {
                    refracted_4 = scatter_2;
                }
                else
                {
                    refracted_4 = false;
                }
                if(refracted_4)
                {
                    bool _S1686 = b_7 > 0U;
                    if(_S1686)
                    {
                        Reservoir candidate_5 = chain_1;
                        if(_S1592)
                        {
                            float3  _S1687 = safeDivide(throughput_6 * emission_1, chain_throughput_1);
                            (&candidate_5)->radiance = _S1687;
                        }
                        else
                        {
                            if(_S1535)
                            {
                                candidate_5 = here_0;
                            }
                        }
                        float3  _S1688 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_10);
                        Reservoir _S1689 = withEnd(candidate_5, 1U, b_7, _S1688);
                        offer(sel_8, _S1689, _S1688 * make_float3 (scale_4) / make_float3 (density_3));
                    }
                    else
                    {
                        float3  _S1690 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_10);
                        float3  _S1691 = sel_8->glow + _S1690;
                        sel_8->glow = _S1691;
                    }
                    if(nee_0)
                    {
                        float3  _S1692 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_10);
                        Reservoir candidate_6 = chain_1;
                        if(_S1592)
                        {
                            float3  _S1693 = safeDivide(_S1692, chain_throughput_1);
                            (&candidate_6)->radiance = _S1693;
                        }
                        else
                        {
                            if(_S1535)
                            {
                                candidate_6 = here_0;
                                uint _S1694 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S1694;
                                (&candidate_6)->dir = light_3.dir;
                                (&candidate_6)->radiance = light_3.radiance;
                            }
                            else
                            {
                                uint _S1695 = insertBits_0(_S1385, b_7 + 1U, 5U, 5U);
                                uint _S1696 = insertBits_0(_S1695, 2U, 10U, 2U);
                                (&candidate_6)->path = _S1696;
                            }
                        }
                        Reservoir _S1697 = withEnd(candidate_6, 0U, b_7, _S1692);
                        offer(sel_8, _S1697, _S1692 * make_float3 (scale_4) / make_float3 (density_3));
                    }
                    if(nee_0)
                    {
                        if(_S1567)
                        {
                            wrong_side_0 = false;
                        }
                        else
                        {
                            bool _S1698 = environmentMapped_0();
                            wrong_side_0 = _S1698;
                        }
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        uint _S1699 = (fcptMaxBounces());
                        _S1652 = b_7 < _S1699;
                    }
                    else
                    {
                        _S1652 = false;
                    }
                    if(_S1652)
                    {
                        uint _S1700 = noiseAddress(_S1383, b_7);
                        FKRay _S1701 = ray_3;
                        FKSurface _S1702 = surface_13;
                        ShadowContext _S1703 = context_5;
                        SkySample _S1704 = sampleSky_0(&_S1701, &_S1702, wavelength_10, _S1560, is_inside_7, _S1700, surface_13.random_state, &_S1703);
                        float3  _S1705 = pathColor(throughput_6 * _S1704.color, spectral_weight_1, wavelength_10);
                        Reservoir candidate_7 = chain_1;
                        if(_S1592)
                        {
                            float3  _S1706 = safeDivide(_S1705, chain_throughput_1);
                            (&candidate_7)->radiance = _S1706;
                        }
                        else
                        {
                            if(_S1535)
                            {
                                candidate_7 = here_0;
                                uint _S1707 = insertBits_0((&candidate_7)->path, 1U, 21U, 1U);
                                (&candidate_7)->path = _S1707;
                                (&candidate_7)->dir = _S1704.dir;
                                (&candidate_7)->radiance = _S1704.radiance;
                            }
                            else
                            {
                                uint _S1708 = insertBits_0(_S1385, b_7 + 1U, 5U, 5U);
                                uint _S1709 = insertBits_0(_S1708, 2U, 10U, 2U);
                                (&candidate_7)->path = _S1709;
                            }
                        }
                        Reservoir _S1710 = withEnd(candidate_7, 4U, b_7, _S1705);
                        offer(sel_8, _S1710, _S1705 * make_float3 (scale_4) / make_float3 (density_3));
                    }
                }
            }
            throughput_7 = throughput_6;
            density_5 = density_3;
        }
        if(scatter_2)
        {
            uint _S1711 = (fcptMaxBounces());
            _S1651 = b_7 <= _S1711;
        }
        else
        {
            _S1651 = false;
        }
        bool _S1712;
        bool _S1713;
        bool _S1714;
        bool _S1715;
        bool straight_0;
        bool _S1716;
        bool _S1717;
        bool _S1718;
        bool _S1719;
        bool _S1720;
        bool _S1721;
        bool _S1722;
        bool _S1723;
        bool _S1724;
        bool _S1725;
        bool _S1726;
        bool _S1727;
        bool _S1728;
        bool _S1729;
        bool _S1730;
        bool _S1731;
        bool _S1732;
        uint b_10;
        float3  throughput_9;
        float3  f_8;
        float3  throughput_10;
        float3  throughput_11;
        float density_7;
        float sky_pdf_3;
        float spread_4;
        if(_S1651)
        {
            if(replay_2)
            {
                viewed_1 = _S1606;
            }
            else
            {
                viewed_1 = false;
            }
            uint _S1733 = extractBits_0(_S1355, 15U, 3U);
            uint _S1734 = extractBits_0(_S1355, 18U, 3U);
            uint _S1735 = _slang_select(_S1605, _S1734,_S1733);
            float3  _S1736 = r_9->dir;
            bool refracted_5 = _S1735 == 1U;
            SampleBSDF _S1737 = SampleBSDF_x24init_0(_S1353, _S1353, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_5 = _S1737;
            if(viewed_1)
            {
                uint _S1738 = extractBits_0(_S1355, 22U, 1U);
                bool _S1739 = is_inside_7 != (_S1738 == 1U);
                if(_S1739)
                {
                    return _S1354;
                }
                bool _S1740 = _S1358 == 1U;
                if(_S1740)
                {
                    float3  _S1741 = (fcptHitPosition((_S1372)));
                    throughput_9 = _S1741;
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
                    BSDFMaterial _S1742 = _S1559;
                    bool _S1743 = isTranslucent_0(&_S1742);
                    if(_S1743)
                    {
                        refracted_4 = _S1735 == 0U;
                    }
                    else
                    {
                        refracted_4 = false;
                    }
                    if(refracted_4)
                    {
                        float3  _S1744 = throughput_9 - (&ray_3)->origin;
                        float3  _S1745 = _slang_select(_S1740, _S1744,_S1736);
                        wrong_side_0 = (dot_0(_S1536.smooth_n, _S1745) * _S1537) < 0.0f;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    refracted_4 = wrong_side_0;
                }
                if(_S1740)
                {
                    float3  _S1746 = (&ray_3)->origin;
                    FKSurface _S1747 = surface_13;
                    float3  _S1748 = - _S1536.smooth_n;
                    bool _S1749 = is_inside_7 != refracted_4;
                    float3  _S1750 = _slang_select(_S1749, _S1748,_S1536.smooth_n);
                    float3  _S1751 = throughput_9 - (_S1746 + make_float3 (_S1747.geometry_offset) * _S1750);
                    float3  _S1752 = ((((_S1751)) * make_float3(rnorm3df(((_S1751)).x, ((_S1751)).y, ((_S1751)).z))));
                    f_8 = _S1752;
                }
                else
                {
                    f_8 = _S1736;
                }
                if(_S1567)
                {
                    wrong_side_0 = false;
                }
                else
                {
                    bool _S1753 = wrongSide_0(is_inside_7, refracted_4, f_8, surface_13.geometry_n);
                    wrong_side_0 = _S1753;
                }
                if(wrong_side_0)
                {
                    return _S1354;
                }
                float3  _S1754 = throughput_9;
                throughput_9 = f_8;
                b_10 = _S1735;
                wrong_side_0 = false;
                f_8 = _S1754;
            }
            else
            {
                bool _S1755 = !_S1605;
                if(_S1755)
                {
                    SampleBSDF bsdf_sampled_0;
                    SampleBSDF _S1756;
                    if(_S1567)
                    {
                        SampleBSDF _S1757 = (fcptSampleHair((surface_13.hair), (_S1559.albedo), (_S1559.specular_tint), ((&ray_3)->unit_direction), (surface_13.random_state)));
                        _S1756 = _S1757;
                    }
                    else
                    {
                        SampleBSDF _S1758 = sampleBSDF((&ray_3)->unit_direction, _S1536.smooth_n, _S1559, _S1560.x, _S1560.y, surface_13.random_state, _S1622);
                        _S1756 = _S1758;
                    }
                    bsdf_sampled_0 = _S1756;
                    if(_S1567)
                    {
                        refracted_4 = !(((&bsdf_sampled_0)->pdf) > 0.0f);
                    }
                    else
                    {
                        refracted_4 = false;
                    }
                    if(refracted_4)
                    {
                        if(replay_2)
                        {
                            return _S1354;
                        }
                        break;
                    }
                    if(_S1567)
                    {
                        wrong_side_0 = false;
                    }
                    else
                    {
                        bool _S1759 = wrongSide_0(is_inside_7, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, surface_13.geometry_n);
                        wrong_side_0 = _S1759;
                    }
                    if(wrong_side_0)
                    {
                        _S1652 = (_S1559.transmission) > 0.0f;
                    }
                    else
                    {
                        _S1652 = false;
                    }
                    if(_S1652)
                    {
                        SampleBSDF _S1760 = sampleBSDF((&bsdf_sampled_0)->unit_direction, surface_13.geometry_n, _S1559, _S1560.x, _S1560.y, (&bsdf_sampled_0)->random_state, _S1622);
                        (&bsdf_sampled_0)->unit_direction = _S1760.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S1760.refracted;
                        (&bsdf_sampled_0)->throughput = _S1760.throughput;
                        (&bsdf_sampled_0)->lobe = _S1760.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S1761 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, surface_13.geometry_n)) * surface_13.geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S1761;
                        }
                    }
                    uint _S1762 = (&bsdf_sampled_0)->lobe;
                    float3  _S1763 = (&bsdf_sampled_0)->unit_direction;
                    bool _S1764 = (&bsdf_sampled_0)->refracted;
                    lobe_5 = bsdf_sampled_0;
                    float _S1765 = (&bsdf_sampled_0)->pdf;
                    float _S1766 = _slang_select(wrong_side_0, 0.0f,_S1765);
                    (&lobe_5)->pdf = _S1766;
                    throughput_9 = _S1763;
                    b_10 = _S1762;
                    refracted_4 = _S1764;
                }
                else
                {
                    throughput_9 = _S1736;
                    b_10 = _S1735;
                    wrong_side_0 = false;
                    refracted_4 = refracted_5;
                }
                f_8 = reconnection_0;
            }
            if(viewed_1)
            {
                _S1652 = true;
            }
            else
            {
                _S1652 = _S1605;
            }
            float3  chain_throughput_2;
            if(_S1652)
            {
                if(_S1567)
                {
                    SampleBSDF _S1767 = (fcptConnectHair((surface_13.hair), (_S1559.albedo), (_S1559.specular_tint), ((&ray_3)->unit_direction), (throughput_9)));
                    lobe_5 = _S1767;
                }
                else
                {
                    float3  _S1768 = (&ray_3)->unit_direction;
                    float3  _S1769 = negate_0(_S1768);
                    float _S1770 = sign_0(_S1537);
                    float3  _S1771 = _S1536.smooth_n * make_float3 (_S1770);
                    float _S1772 = dot_0(_S1771, throughput_9);
                    float _S1773 = _S1559.roughness;
                    float _S1774 = _S1773 * _S1773;
                    AnisotropicFrame _S1775 = anisotropicFrame(_S1559, _S1771);
                    SheenProfile _S1776 = sheenProfile(_S1769, _S1771, _S1559);
                    float3  _S1777 = reflectedHalf(_S1768, throughput_9);
                    bool _S1778 = b_10 == 1U;
                    if(_S1778)
                    {
                        float3  _S1779 = refractedHalf(_S1768, throughput_9, _S1536.smooth_n, _S1560.x, _S1560.y);
                        throughput_10 = _S1779;
                    }
                    else
                    {
                        throughput_10 = _S1777;
                    }
                    bool _S1780 = b_10 == 0U;
                    if(_S1780)
                    {
                        _S1712 = true;
                    }
                    else
                    {
                        _S1712 = b_10 == 6U;
                    }
                    if(_S1712)
                    {
                        float3  _S1781 = sampledHalf(_S1769, _S1771, _S1774, _S1775, surface_13.random_state);
                        throughput_11 = _S1781;
                    }
                    else
                    {
                        throughput_11 = throughput_10;
                    }
                    float _S1782 = _S1560.x;
                    float _S1783 = _S1560.y;
                    Weights _S1784 = lobeWeights(_S1768, _S1769, _S1771, throughput_11, _S1775, _S1776, _S1559, _S1782, _S1783);
                    float _S1785 = (F32_abs((_S1537)));
                    float _S1786 = vndfPDF(_S1769, throughput_11, _S1771, _S1785, _S1774, _S1775, _S1784.v_dot_h);
                    switch(b_10)
                    {
                    case 0U:
                        {
                            float _S1787 = diffusePDF(_S1772, _S1785, _S1559, _S1784);
                            float3  _S1788 = diffuseBSDF(throughput_9, _S1771, _S1559, _S1784);
                            density_7 = _S1787;
                            chain_throughput_2 = _S1788;
                            break;
                        }
                    case 1U:
                        {
                            float _S1789 = refractPDF(dot_0(throughput_9, throughput_11), _S1786, _S1784, _S1782, _S1783);
                            float3  _S1790 = refractBSDF(throughput_9, _S1771, _S1774, _S1775, _S1559, _S1784);
                            density_7 = _S1789;
                            chain_throughput_2 = _S1790;
                            break;
                        }
                    case 4U:
                        {
                            float _S1791 = sheenVelvetPDF(_S1772, _S1785, _S1784);
                            float3  _S1792 = sheenVelvetBSDF(throughput_9, _S1769, _S1771, _S1559, _S1784);
                            density_7 = _S1791;
                            chain_throughput_2 = _S1792;
                            break;
                        }
                    case 6U:
                        {
                            ToonProfile _S1793 = toonProfile(_S1769, _S1771, _S1559);
                            float _S1794 = toonPDF(throughput_9, _S1771, _S1793, _S1784);
                            float3  _S1795 = toonBSDF(throughput_9, _S1771, _S1793, _S1784);
                            density_7 = _S1794;
                            chain_throughput_2 = _S1795;
                            break;
                        }
                    default:
                        {
                            float _S1796 = reflectPDF(_S1786, _S1784);
                            float3  _S1797 = reflectBSDF(throughput_9, _S1771, _S1774, _S1775, _S1784);
                            density_7 = _S1796;
                            chain_throughput_2 = _S1797;
                            break;
                        }
                    }
                    bool _S1798 = density_7 > 0.0f;
                    if(_S1798)
                    {
                        SampleBSDF _S1799 = SampleBSDF_x24init_0(throughput_9, chain_throughput_2, surface_13.random_state, _S1778, b_10, density_7);
                        lobe_5 = _S1799;
                    }
                }
            }
            bool _S1800 = b_10 == 0U;
            if(_S1800)
            {
                _S1712 = true;
            }
            else
            {
                _S1712 = b_10 == 4U;
            }
            if(_S1712)
            {
                _S1713 = true;
            }
            else
            {
                _S1713 = b_10 == 6U;
            }
            if(_S1567)
            {
                _S1714 = false;
            }
            else
            {
                bool _S1801 = !_S1713;
                if(_S1801)
                {
                    bool _S1802 = (_S1559.roughness) == 0.0f;
                    if(_S1802)
                    {
                        _S1714 = true;
                    }
                    else
                    {
                        bool _S1803 = b_10 == 1U;
                        if(_S1803)
                        {
                            _S1714 = (_S1560.x) == (_S1560.y);
                        }
                        else
                        {
                            _S1714 = false;
                        }
                    }
                }
                else
                {
                    _S1714 = false;
                }
            }
            bool _S1804 = !_S1567;
            if(_S1804)
            {
                _S1715 = b_10 == 1U;
            }
            else
            {
                _S1715 = false;
            }
            if(_S1715)
            {
                straight_0 = (_S1559.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_0)
            {
                _S1716 = _S1804;
            }
            else
            {
                _S1716 = false;
            }
            if(_S1716)
            {
                _S1717 = b_10 == 1U;
            }
            else
            {
                _S1717 = false;
            }
            if(_S1717)
            {
                _S1718 = (_S1560.x) == (_S1560.y);
            }
            else
            {
                _S1718 = false;
            }
            BSDFMaterial _S1805 = _S1559;
            bool _S1806 = isTranslucent_0(&_S1805);
            if(_S1806)
            {
                _S1719 = _S1800;
            }
            else
            {
                _S1719 = false;
            }
            if(_S1719)
            {
                _S1720 = (dot_0(throughput_9, surface_13.geometry_n)) < 0.0f;
            }
            else
            {
                _S1720 = false;
            }
            if(nee_0)
            {
                _S1721 = !_S1714;
            }
            else
            {
                _S1721 = false;
            }
            if(_S1721)
            {
                _S1722 = !wrong_side_0;
            }
            else
            {
                _S1722 = false;
            }
            if(_S1722)
            {
                float _S1807 = (&lobe_5)->pdf;
                float3  _S1808 = (&ray_3)->origin;
                float3  _S1809 = _slang_select(_S1572, _S1353,_S1536.smooth_n);
                float3  _S1810 = (&ray_3)->origin;
                FKSurface _S1811 = surface_13;
                float3  _S1812 = - _S1536.smooth_n;
                float3  _S1813 = _slang_select(_S1720, _S1812,_S1536.smooth_n);
                NEEVertex _S1814 = NEEVertex_x24init_0(false, _S1807, _S1808, _S1809, _S1810 + make_float3 (_S1811.geometry_offset) * _S1813);
                nee_vertex_1 = _S1814;
            }
            else
            {
                if(_S1567)
                {
                    _S1723 = true;
                }
                else
                {
                    bool _S1815 = b_10 != 1U;
                    if(_S1815)
                    {
                        _S1723 = true;
                    }
                    else
                    {
                        _S1723 = (_S1560.x) != (_S1560.y);
                    }
                }
                if(_S1723)
                {
                    (&nee_vertex_1)->none = true;
                }
            }
            bool _S1816 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1816)
            {
                if(_S1713)
                {
                    _S1723 = true;
                }
                else
                {
                    _S1723 = ((&lobe_5)->pdf * (&prev_1)->cos / ((&hit_4)->distance * (&hit_4)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S1723 = false;
            }
            bool _S1817 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1817)
            {
                if(_S1713)
                {
                    _S1724 = true;
                }
                else
                {
                    _S1724 = (_S1559.roughness) >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1724 = false;
            }
            if(_S1605)
            {
                bool _S1818 = !_S1723;
                if(_S1818)
                {
                    return _S1354;
                }
                bool _S1819 = _S1359 != 1U;
                if(_S1819)
                {
                    _S1725 = _S1359 != 2U;
                }
                else
                {
                    _S1725 = false;
                }
                if(_S1725)
                {
                    if(_S1613)
                    {
                        passes_0 = _S1367;
                    }
                    else
                    {
                        passes_0 = false;
                    }
                    if(passes_0)
                    {
                        float _S1820 = (&lobe_5)->pdf;
                        float _S1821 = _slang_select(nee_0, _S1820,0.0f);
                        float _S1822 = escapeWeight_0(_S1821, _S1736);
                        density_7 = _S1822;
                    }
                    else
                    {
                        density_7 = 1.0f;
                    }
                    return Shift_x24init_0(throughput_7 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf)) * r_9->radiance * make_float3 (density_7) / make_float3 (r_9->jac), density_5 * (&lobe_5)->pdf / r_9->jac);
                }
                float3  _S1823 = throughput_7 * make_float3 ((&lobe_5)->pdf);
                float _S1824 = density_5 * (&lobe_5)->pdf;
                throughput_10 = _S1823;
                density_7 = _S1824;
            }
            else
            {
                throughput_10 = throughput_7;
                density_7 = density_5;
            }
            uint _S1825 = (fcptLayers((hit_4)));
            bool _S1826 = _S1825 > 1U;
            if(_S1826)
            {
                _S1725 = (b_10 == 1U) != passes_0;
            }
            else
            {
                _S1725 = false;
            }
            if(viewed_1)
            {
                _S1726 = _S1725;
            }
            else
            {
                _S1726 = false;
            }
            if(_S1726)
            {
                return _S1354;
            }
            if(replay_2)
            {
                _S1727 = b_7 <= _S1371;
            }
            else
            {
                _S1727 = false;
            }
            if(_S1727)
            {
                _S1728 = _S1535;
            }
            else
            {
                _S1728 = false;
            }
            if(_S1728)
            {
                _S1729 = _S1723;
            }
            else
            {
                _S1729 = false;
            }
            if(_S1729)
            {
                _S1730 = true;
            }
            else
            {
                if(viewed_1)
                {
                    _S1730 = !_S1724;
                }
                else
                {
                    _S1730 = false;
                }
            }
            if(_S1730)
            {
                return _S1354;
            }
            if(viewed_1)
            {
                float3  _S1827 = throughput_10 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf));
                float _S1828 = (&lobe_5)->pdf;
                throughput_11 = _S1827;
                sky_pdf_3 = _S1828;
            }
            else
            {
                float3  _S1829 = throughput_10 * max_0((&lobe_5)->throughput, _S1353);
                throughput_11 = _S1829;
                sky_pdf_3 = density_7;
            }
            if(_S1577)
            {
                _S1731 = !_S1592;
            }
            else
            {
                _S1731 = false;
            }
            if(_S1731)
            {
                _S1732 = _S1535;
            }
            else
            {
                _S1732 = false;
            }
            bool _S1830;
            if(_S1732)
            {
                _S1830 = _S1723;
            }
            else
            {
                _S1830 = false;
            }
            if(_S1830)
            {
                chain_1 = here_0;
                uint _S1831 = insertBits_0((&chain_1)->path, b_10, 18U, 3U);
                uint _S1832 = _slang_select(nee_0, 1U,0U);
                uint _S1833 = insertBits_0(_S1831, _S1832, 21U, 1U);
                (&chain_1)->path = _S1833;
                float _S1834 = (&chain_1)->jac * (&lobe_5)->pdf;
                (&chain_1)->jac = _S1834;
                (&chain_1)->dir = throughput_9;
                chain_throughput_2 = throughput_11;
            }
            else
            {
                chain_throughput_2 = chain_throughput_1;
            }
            FKSurface _S1835 = surface_13;
            Vertex _S1836 = Vertex_x24init_0(_S1724, b_10, (&lobe_5)->pdf, (F32_abs((dot_0(surface_13.geometry_n, throughput_9)))), is_inside_7);
            prev_1 = _S1836;
            float _S1837 = (&lobe_5)->pdf;
            bool _S1838 = b_10 == 1U;
            bool _S1839;
            if(_S1838)
            {
                _S1839 = (_S1560.x) == (_S1560.y);
            }
            else
            {
                _S1839 = false;
            }
            float sky_pdf_4 = _slang_select(_S1839, sky_pdf_1,_S1837);
            float _S1840 = _slang_select(_S1567, 0.0f,sky_pdf_4);
            float _S1841 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_5)->pdf))))), (3.14159274101257324f)));
            bool _S1842 = !_S1714;
            float _S1843 = _slang_select(_S1842, _S1841,0.0f);
            float _S1844 = spread_1 + _S1843;
            bool _S1845;
            if(refracted_4)
            {
                _S1845 = !_S1720;
            }
            else
            {
                _S1845 = false;
            }
            bool is_inside_8;
            if(_S1845)
            {
                bool _S1846 = !is_inside_7;
                is_inside_8 = _S1846;
            }
            else
            {
                is_inside_8 = is_inside_7;
            }
            FKSurface _S1847 = surface_13;
            bool _S1848 = boundsVolume_0(&_S1847);
            bool _S1849;
            if(_S1848)
            {
                _S1849 = !_S1725;
            }
            else
            {
                _S1849 = false;
            }
            if(_S1849)
            {
                FKSurface faced_2 = surface_13;
                float3  _S1850 = - _S1835.geometry_n;
                float3  _S1851 = _slang_select(turned_1, _S1850,_S1835.geometry_n);
                (&faced_2)->geometry_n = _S1851;
                FKMedium _S1852 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S1853 = (fcptOutsideMedium((hit_4)));
                FKSurface _S1854 = faced_2;
                FKMedium _S1855 = _S1852;
                FKMedium _S1856 = _S1853;
                MediumSides _S1857 = mediumSides_0(&_S1854, &_S1855, filling_2, (&ray_3)->unit_direction, &_S1856);
                bool _S1858 = ((dot_0(throughput_9, _S1835.geometry_n)) > 0.0f) == ((dot_0(_S1835.geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S1859 = _slang_select(_S1858, _S1857.front.scatter,_S1857.behind.scatter);
                scatter_in_0 = _S1859;
                float3  _S1860 = scatter_in_0;
                float _S1861 = upsample(scatter_in_0, wavelength_10);
                float3  _S1862 = make_float3 (_S1861);
                float3  _S1863 = _slang_select(_S1600, _S1862,_S1860);
                scatter_in_0 = _S1863;
                float3  _S1864 = _slang_select(_S1858, _S1857.front.extinction,_S1857.behind.extinction);
                extinction_in_0 = _S1864;
                float3  _S1865 = extinction_in_0;
                float _S1866 = upsample(extinction_in_0, wavelength_10);
                float3  _S1867 = make_float3 (_S1866);
                float3  _S1868 = _slang_select(_S1600, _S1867,_S1865);
                extinction_in_0 = _S1868;
                float _S1869 = _slang_select(_S1858, _S1857.front.g,_S1857.behind.g);
                g_in_0 = _S1869;
                uint _S1870 = _S1857.fillings.x;
                uint _S1871 = _S1857.fillings.y;
                uint _S1872 = _slang_select(_S1858, _S1871,_S1870);
                bool _S1873 = (fcptVaryingUsed());
                uint _S1874 = _slang_select(_S1873, _S1872,4294967295U);
                filling_2 = _S1874;
            }
            (&ray_3)->unit_direction = throughput_9;
            bool _S1875 = !_S1725;
            if(_S1875)
            {
                FKSurface _S1876 = surface_13;
                float _S1877 = _slang_select(straight_0, 0.0f,_S1876.geometry_offset);
                float3  _S1878 = - _S1536.smooth_n;
                bool _S1879 = is_inside_8 != _S1720;
                float3  _S1880 = _slang_select(_S1879, _S1878,_S1536.smooth_n);
                float3  _S1881 = (&ray_3)->origin + make_float3 (_S1877) * _S1880;
                (&ray_3)->origin = _S1881;
            }
            throughput_10 = throughput_11;
            chain_throughput_1 = chain_throughput_2;
            density_7 = sky_pdf_3;
            passes_0 = _S1725;
            viewed_1 = _S1718;
            sky_pdf_3 = _S1840;
            spread_4 = _S1844;
            reconnection_0 = f_8;
            is_inside_6 = is_inside_8;
        }
        else
        {
            (&prev_1)->rough = false;
            (&prev_1)->pdf = 0.0f;
            throughput_10 = throughput_7;
            density_7 = density_5;
            passes_0 = false;
            viewed_1 = viewed_0;
            sky_pdf_3 = 0.0f;
            spread_4 = spread_1;
            straight_0 = false;
            is_inside_6 = is_inside_7;
        }
        uint _S1882 = (fcptMaxBounces());
        bool _S1883 = b_7 >= _S1882;
        if(_S1883)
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
                uint _S1884 = (fcptMaxBounces());
                wrong_side_0 = b_7 > _S1884;
            }
            refracted_4 = wrong_side_0;
        }
        else
        {
            refracted_4 = false;
        }
        if(replay_2)
        {
            wrong_side_0 = refracted_4;
        }
        else
        {
            wrong_side_0 = false;
        }
        if(wrong_side_0)
        {
            return _S1354;
        }
        float density_8;
        if(_S1577)
        {
            if(_S1499)
            {
                float3  _S1885 = pathColor(throughput_10 * emission_1, spectral_weight_1, wavelength_10);
                Reservoir candidate_8 = chain_1;
                uint _S1886 = extractBits_0((&chain_1)->path, 10U, 2U);
                bool _S1887 = _S1886 == 1U;
                if(_S1887)
                {
                    float3  _S1888 = safeDivide(_S1885, chain_throughput_1);
                    (&candidate_8)->radiance = _S1888;
                }
                Reservoir _S1889 = withEnd(candidate_8, 2U, b_7, _S1885);
                offer(sel_8, _S1889, _S1885 * make_float3 (scale_4) / make_float3 (density_7));
            }
            if(_S1499)
            {
                _S1652 = true;
            }
            else
            {
                _S1652 = scatter_2;
            }
            if(_S1652)
            {
                float _S1890 = survivalProbability(abs_0(throughput_10), density_7);
                density_8 = _S1890;
            }
            else
            {
                density_8 = 1.0f;
            }
            if(refracted_4)
            {
                _S1712 = true;
            }
            else
            {
                bool _S1891 = density_8 < 1.0f;
                if(_S1891)
                {
                    uint _S1892 = noiseAddress(_S1383, b_7);
                    Random _S1893 = draw(_S1892, 8U);
                    _S1712 = density_8 < (_S1893.value);
                }
                else
                {
                    _S1712 = false;
                }
            }
            if(_S1712)
            {
                break;
            }
            float _S1894 = density_7 * density_8;
            density_8 = _S1894;
        }
        else
        {
            density_8 = density_7;
        }
        uint _S1895 = layer_0 ^ 1U;
        uint _S1896 = _slang_select(passes_0, _S1895,0U);
        if(passes_0)
        {
            (&prev_1)->rough = false;
            (&hit_4)->distance = 0.0f;
            b_10 = b_7;
            viewed_0 = viewed_1;
            throughput_3 = throughput_10;
            density_3 = density_8;
            sky_pdf_1 = sky_pdf_3;
            spread_1 = spread_4;
            uint _S1897 = b_10 + 1U;
            b_7 = _S1897;
            layer_0 = _S1896;
            continue;
        }
        FKRay _S1898 = ray_3;
        float _S1899 = distance_1(reconnection_0, (&ray_3)->origin) * 1.0010000467300415f;
        if(replay_2)
        {
            _S1652 = _S1606;
        }
        else
        {
            _S1652 = false;
        }
        if(_S1652)
        {
            _S1712 = _S1358 == 1U;
        }
        else
        {
            _S1712 = false;
        }
        float _S1900 = _slang_select(_S1712, _S1899,4.294967296e+09f);
        bool _S1901 = !_S1567;
        if(straight_0)
        {
            _S1713 = true;
        }
        else
        {
            _S1713 = _S1567;
        }
        FKHit _S1902;
        if(_S1713)
        {
            _S1902 = hit_4;
        }
        else
        {
            _S1902 = _S1623;
        }
        FKHit _S1903 = (fcptTraverseInstanceBVH((_S1898), (_S1505), (_S1900), (_S1901), (_S1902), (viewed_1)));
        hit_4 = _S1903;
        if(replay_2)
        {
            _S1714 = _S1606;
        }
        else
        {
            _S1714 = false;
        }
        if(_S1714)
        {
            _S1715 = _S1358 == 1U;
        }
        else
        {
            _S1715 = false;
        }
        if(_S1715)
        {
            _S1716 = ((&hit_4)->instance_index) == (_S1372.instance_index);
        }
        else
        {
            _S1716 = false;
        }
        if(_S1716)
        {
            _S1717 = ((&hit_4)->triangle_index) == (_S1372.triangle_index);
        }
        else
        {
            _S1717 = false;
        }
        if(_S1717)
        {
            (&hit_4)->uv = _S1372.uv;
            float _S1904 = distance_1(reconnection_0, (&ray_3)->origin);
            (&hit_4)->distance = _S1904;
        }
        if(replay_2)
        {
            _S1718 = _S1606;
        }
        else
        {
            _S1718 = false;
        }
        if(_S1718)
        {
            _S1719 = _S1358 == 3U;
        }
        else
        {
            _S1719 = false;
        }
        if(_S1719)
        {
            _S1720 = ((&hit_4)->instance_index) != 4294967295U;
        }
        else
        {
            _S1720 = false;
        }
        if(_S1720)
        {
            return _S1354;
        }
        Reservoir _S1905 = chain_1;
        uint _S1906 = filling_2;
        for(;;)
        {
            bool _S1907 = (fcptVaryingUsed());
            if(_S1907)
            {
                _S1721 = _S1906 != 4294967295U;
            }
            else
            {
                _S1721 = false;
            }
            if(_S1721)
            {
                float _S1908 = (fcptMajorant((_S1906)));
                _S1722 = _S1908 > 0.0f;
            }
            else
            {
                _S1722 = any_1(scatter_in_0 > make_float3 (0.0f));
            }
            if(replay_2)
            {
                _S1723 = _S1606;
            }
            else
            {
                _S1723 = false;
            }
            if(_S1723)
            {
                _S1724 = _S1358 == 1U;
            }
            else
            {
                _S1724 = false;
            }
            if(_S1724)
            {
                _S1725 = _S1722;
            }
            else
            {
                _S1725 = false;
            }
            if(_S1725)
            {
                ended_0 = _S1354;
                sky_pdf_2 = sky_pdf_3;
                spread_2 = spread_4;
                width_4 = width_3;
                density_4 = density_8;
                throughput_9 = throughput_10;
                b_10 = b_7;
                _S1726 = true;
                break;
            }
            bool _S1909 = (&prev_1)->rough;
            if(_S1909)
            {
                _S1726 = !_S1722;
            }
            else
            {
                _S1726 = false;
            }
            (&prev_1)->rough = _S1726;
            uint _S1910 = b_7 + 320U;
            bool _S1911 = b_7 == 4294967295U;
            uint _S1912 = _slang_select(_S1911, 384U,_S1910);
            uint _S1913 = stream(_S1383, _S1912);
            uint tracking_1 = _S1913;
            weight_2 = throughput_4;
            glowed_0 = _S1353;
            b_10 = b_7;
            throughput_11 = throughput_10;
            density_4 = density_8;
            spread_2 = spread_4;
            width_4 = width_3;
            sky_pdf_2 = sky_pdf_3;
            for(;;)
            {
                if(((&hit_4)->instance_index) != 4294967295U)
                {
                }
                else
                {
                    _S1352 = int(2);
                    break;
                }
                float _S1914 = (&hit_4)->distance;
                if(_S1721)
                {
                    float3  _S1915 = (&ray_3)->origin;
                    float3  _S1916 = (&ray_3)->unit_direction;
                    float _S1917 = (&hit_4)->distance;
                    bool _S1918 = b_10 == 4294967295U;
                    uint _S1919 = _slang_select(_S1918, 0U,b_10);
                    uint _S1920 = (&prev_1)->lobe;
                    uint _S1921 = _slang_select(_S1918, 3U,_S1920);
                    float _S1922 = (fcptTrackMedium((_S1906), (_S1915), (_S1916), (_S1917), (&tracking_1), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1919), (_S1921), (_S1918)));
                    spread_3 = _S1922;
                }
                else
                {
                    if(_S1722)
                    {
                        uint _S1923 = noiseAddress(_S1383, b_10);
                        Random _S1924 = draw(_S1923, 10U);
                        float _S1925 = 3.0f * _S1924.value;
                        uint _S1926 = (U32_min((uint(_S1925)), (2U)));
                        float _S1927 = - (F32_log((1.0f - (_S1925 - float(_S1926))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S1926);
                        spread_3 = _S1927;
                    }
                    else
                    {
                        spread_3 = _S1914;
                    }
                }
                bool _S1928 = !(spread_3 < ((&hit_4)->distance));
                if(_S1928)
                {
                    _S1352 = int(2);
                    break;
                }
                if(_S1721)
                {
                    _S1727 = _S1577;
                }
                else
                {
                    _S1727 = false;
                }
                if(_S1727)
                {
                    uint _S1929 = b_10 + 1U;
                    uint _S1930 = (fcptMaxBounces());
                    _S1728 = _S1929 <= _S1930;
                }
                else
                {
                    _S1728 = false;
                }
                if(_S1728)
                {
                    float3  _S1931 = pathColor(throughput_11 * glowed_0, spectral_weight_1, wavelength_10);
                    float3  _S1932 = _S1931 / make_float3 (density_4);
                    float3  _S1933 = sel_8->glow + _S1932;
                    sel_8->glow = _S1933;
                }
                else
                {
                }
                glowed_0 = _S1353;
                uint b_11 = b_10 + 1U;
                uint _S1934 = (fcptMaxBounces());
                bool _S1935 = b_11 > _S1934;
                if(_S1935)
                {
                    _S1352 = int(1);
                    ended_0 = _S1354;
                    spread_3 = spread_2;
                    width_5 = width_4;
                    throughput_9 = throughput_11;
                    b_8 = b_11;
                    break;
                }
                float3  _S1936 = (&ray_3)->origin + make_float3 (spread_3) * (&ray_3)->unit_direction;
                (&ray_3)->origin = _S1936;
                bool _S1937 = !_S1721;
                if(_S1937)
                {
                    float3  _S1938 = flightWeight_0(scatter_in_0, extinction_in_0, spread_3, true);
                    float3  _S1939 = throughput_11 * _S1938;
                    throughput_9 = _S1939;
                }
                else
                {
                    if(_S1600)
                    {
                        float _S1940 = upsample(weight_2, wavelength_10);
                        float3  _S1941 = throughput_11 * make_float3 (_S1940);
                        throughput_9 = _S1941;
                    }
                    else
                    {
                        float3  _S1942 = throughput_11 * weight_2;
                        throughput_9 = _S1942;
                    }
                }
                uint _S1943 = stream(_S1383, b_11 + 320U);
                tracking_1 = _S1943;
                weight_2 = throughput_4;
                float width_8 = width_4 + spread_2 * spread_3;
                float _S1944 = spread_2 + 3.14159274101257324f;
                if(_S1577)
                {
                    _S1729 = true;
                }
                else
                {
                    bool _S1945 = b_11 == _S1371;
                    if(_S1945)
                    {
                        _S1729 = _S1937;
                    }
                    else
                    {
                        _S1729 = false;
                    }
                }
                if(_S1729)
                {
                    float3  _S1946 = (&ray_3)->origin;
                    float3  _S1947 = (&ray_3)->unit_direction;
                    float3  _S1948 = (&ray_3)->unit_direction;
                    uint _S1949 = noiseAddress(_S1383, b_11);
                    float3  _S1950 = extinction_in_0;
                    float3  _S1951 = extinction_in_0;
                    uint2  _S1952 = make_uint2 (_S1906);
                    float3  _S1953 = (&ray_3)->unit_direction;
                    uint _S1954 = arrivalLobe_0(b_11, (&prev_1)->lobe);
                    FKHit _S1955 = _S1623;
                    ShadowContext _S1956 = ShadowContext_x24init_0(_S1950, _S1951, _S1952, _S1953, b_11, _S1954, false, spread_3, width_8, &_S1955, false);
                    ShadowContext _S1957 = _S1956;
                    TreeSample _S1958 = sampleLightTree_0(_S1946, _S1947, _S1948, 0.0f, true, _S1949, &_S1957);
                    float _S1959 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S1958.dir));
                    uint _S1960 = (fcptMaxBounces());
                    bool _S1961 = b_11 < _S1960;
                    if(_S1961)
                    {
                        _S1730 = (_S1958.density) > 0.0f;
                    }
                    else
                    {
                        _S1730 = false;
                    }
                    float _S1962 = _slang_select(_S1730, _S1959,0.0f);
                    float3  _S1963 = throughput_9 * _S1958.radiance;
                    float _S1964 = powerHeuristic(_S1958.density, _S1962);
                    float3  _S1965 = pathColor(_S1963 * make_float3 (_S1959 * _S1964), spectral_weight_1, wavelength_10);
                    f_8 = _S1965;
                }
                else
                {
                    f_8 = _S1353;
                }
                if(replay_2)
                {
                    _S1730 = b_11 == _S1371;
                }
                else
                {
                    _S1730 = false;
                }
                if(_S1730)
                {
                    bool _S1966 = _S1358 == 2U;
                    if(_S1966)
                    {
                        float _S1967 = resamplingTarget(f_8);
                        _S1731 = _S1967 > 0.0f;
                    }
                    else
                    {
                        _S1731 = false;
                    }
                    if(_S1731)
                    {
                        Shift _S1968 = Shift_x24init_0(f_8, 1.0f);
                        _S1352 = int(1);
                        ended_0 = _S1968;
                        spread_3 = _S1944;
                        width_5 = width_8;
                        b_8 = b_11;
                        break;
                    }
                    _S1352 = int(1);
                    ended_0 = _S1354;
                    spread_3 = _S1944;
                    width_5 = width_8;
                    b_8 = b_11;
                    break;
                }
                if(replay_2)
                {
                    uint _S1969 = (fcptMaxBounces());
                    _S1731 = b_11 >= _S1969;
                }
                else
                {
                    _S1731 = false;
                }
                if(_S1731)
                {
                    _S1352 = int(1);
                    ended_0 = _S1354;
                    spread_3 = _S1944;
                    width_5 = width_8;
                    b_8 = b_11;
                    break;
                }
                if(_S1577)
                {
                    Reservoir candidate_9 = _S1905;
                    uint _S1970 = extractBits_0(_S1905.path, 24U, 8U);
                    uint _S1971 = insertBits_0(0U, _S1970, 24U, 8U);
                    uint _S1972 = extractBits_0(_S1905.path, 10U, 2U);
                    bool _S1973 = _S1972 == 1U;
                    if(_S1973)
                    {
                        float3  _S1974 = safeDivide(f_8, chain_throughput_1);
                        (&candidate_9)->radiance = _S1974;
                    }
                    else
                    {
                        uint _S1975 = insertBits_0(_S1971, b_11 + 1U, 5U, 5U);
                        uint _S1976 = insertBits_0(_S1975, 2U, 10U, 2U);
                        (&candidate_9)->path = _S1976;
                    }
                    Reservoir _S1977 = withEnd(candidate_9, 0U, b_11, f_8);
                    offer(sel_8, _S1977, f_8 * make_float3 (scale_4) / make_float3 (density_4));
                    float _S1978 = survivalProbability(abs_0(throughput_9), density_4);
                    uint _S1979 = (fcptMaxBounces());
                    bool _S1980 = b_11 >= _S1979;
                    if(_S1980)
                    {
                        _S1732 = true;
                    }
                    else
                    {
                        bool _S1981 = _S1978 < 1.0f;
                        if(_S1981)
                        {
                            uint _S1982 = noiseAddress(_S1383, b_11);
                            Random _S1983 = draw(_S1982, 8U);
                            _S1732 = _S1978 < (_S1983.value);
                        }
                        else
                        {
                            _S1732 = false;
                        }
                    }
                    if(_S1732)
                    {
                        _S1352 = int(1);
                        ended_0 = _S1354;
                        spread_3 = _S1944;
                        width_5 = width_8;
                        b_8 = b_11;
                        break;
                    }
                    float _S1984 = density_4 * _S1978;
                    density_4 = _S1984;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S1985 = noiseAddress(_S1383, b_11);
                float3  _S1986 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S1985, &phase_pdf_1);
                (&ray_3)->unit_direction = _S1986;
                NEEVertex _S1987 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_3)->origin, _S1353, (&ray_3)->origin);
                nee_vertex_1 = _S1987;
                Vertex _S1988 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_6);
                prev_1 = _S1988;
                float _S1989 = (&prev_1)->pdf;
                FKRay _S1990 = ray_3;
                FKHit _S1991 = (fcptTraverseInstanceBVH((_S1990), (true), (4.294967296e+09f), (false), (_S1623), (false)));
                hit_4 = _S1991;
                b_10 = b_11;
                throughput_11 = throughput_9;
                spread_2 = _S1944;
                width_4 = width_8;
                sky_pdf_2 = _S1989;
            }
            if(_S1352 != int(2))
            {
                spread_2 = spread_3;
                width_4 = width_5;
                b_10 = b_8;
                _S1726 = true;
                break;
            }
            ended_0 = _S1354;
            throughput_9 = throughput_11;
            _S1726 = false;
            break;
        }
        if(_S1726)
        {
            return ended_0;
        }
        if(viewed_1)
        {
            _S1727 = b_10 == b_7;
        }
        else
        {
            _S1727 = false;
        }
        bool _S1992 = ((&hit_4)->instance_index) == 4294967295U;
        if(_S1992)
        {
            uint _S1993 = (fcptMaxBounces());
            bool _S1994 = b_10 >= _S1993;
            if(_S1994)
            {
                passes_0 = !straight_0;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                return _S1354;
            }
            Reservoir _S1995 = chain_1;
            FKRay _S1996 = ray_3;
            Vertex _S1997 = prev_1;
            NEEVertex _S1998 = nee_vertex_1;
            Shift _S1999 = escape_0(r_9, replay_2, _S1371, _S1358, _S1356, _S1359, scale_4, _S1385, &_S1995, chain_throughput_1, b_10, &_S1996, throughput_9, density_4, &_S1997, &_S1998, sky_pdf_2, spectral_weight_1, wavelength_10, sel_8);
            return _S1999;
        }
        FKHit _S2000 = hit_4;
        uint _S2001 = filling_2;
        float3  _S2002 = scatter_in_0;
        float3  _S2003 = extinction_in_0;
        float3  _S2004 = weight_2;
        float3  _S2005 = glowed_0;
        uint _S2006 = (fcptMaxBounces());
        bool _S2007 = b_10 >= _S2006;
        float3  _S2008 = _slang_select(_S2007, _S1353,_S2005);
        float3  _S2009 = (&ray_3)->origin + make_float3 (_S2000.distance) * (&ray_3)->unit_direction;
        (&ray_3)->origin = _S2009;
        bool _S2010 = (fcptVaryingUsed());
        if(_S2010)
        {
            _S1728 = _S2001 != 4294967295U;
        }
        else
        {
            _S1728 = false;
        }
        if(_S1728)
        {
            if(_S1577)
            {
                float3  _S2011 = pathColor(throughput_9 * _S2008, spectral_weight_1, wavelength_10);
                float3  _S2012 = _S2011 / make_float3 (density_4);
                float3  _S2013 = sel_8->glow + _S2012;
                sel_8->glow = _S2013;
            }
            else
            {
            }
            float3  _S2014 = throughput_9 * _S2004;
            throughput_11 = _S2014;
        }
        else
        {
            bool _S2015 = any_1(_S2003 > _S1353);
            if(_S2015)
            {
                float3  _S2016 = flightWeight_0(_S2002, _S2003, _S2000.distance, false);
                float3  _S2017 = throughput_9 * _S2016;
                throughput_11 = _S2017;
            }
            else
            {
                throughput_11 = throughput_9;
            }
        }
        float width_9 = width_4 + spread_2 * _S2000.distance;
        viewed_0 = _S1727;
        width_3 = width_9;
        throughput_3 = throughput_11;
        density_3 = density_4;
        sky_pdf_1 = sky_pdf_2;
        spread_1 = spread_2;
        uint _S1897 = b_10 + 1U;
        b_7 = _S1897;
        layer_0 = _S1896;
    }
    return _S1354;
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
    Random _S2018 = pcg(state_3);
    Random _S2019 = pcg(_S2018.state);
    float _S2020 = 6.28318548202514648f * _S2018.value;
    float _S2021 = (F32_sqrt((-2.0f * clamp_1((F32_log((_S2019.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S2019.state, _S2021 * (F32_cos((_S2020))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_4, float3  value_2)
{
    RandomSphere _S2022;
    (&_S2022)->state = state_4;
    (&_S2022)->value = value_2;
    return _S2022;
}

__device__ RandomSphere random_sphere(uint state_5)
{
    Random _S2023 = normal_distribution(state_5);
    Random _S2024 = normal_distribution(_S2023.state);
    Random _S2025 = normal_distribution(_S2024.state);
    float3  _S2026 = make_float3 (_S2023.value, _S2024.value, _S2025.value);
    float3  _S2027 = ((((_S2026)) * make_float3(rnorm3df(((_S2026)).x, ((_S2026)).y, ((_S2026)).z))));
    return RandomSphere_x24init_0(_S2025.state, _S2027);
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_12)
{
    float3  _S2028 = p1_0 - p0_0;
    float3  _S2029 = p2_0 - p0_0;
    float2  _S2030 = uv1_0 - uv0_0;
    float2  _S2031 = uv2_0 - uv0_0;
    float _S2032 = _S2030.x;
    float _S2033 = _S2031.y;
    float _S2034 = _S2030.y;
    float _S2035 = _S2031.x;
    float _S2036 = _S2032 * _S2033 - _S2034 * _S2035;
    float _S2037 = 1.0f / _S2036;
    float3  t_24 = (_S2028 * make_float3 (_S2033) - _S2029 * make_float3 (_S2034)) * make_float3 (_S2037);
    float3  _S2038 = (_S2029 * make_float3 (_S2032) - _S2028 * make_float3 (_S2035)) * make_float3 (_S2037);
    float3  _S2039 = t_24 - n_12 * make_float3 (dot_0(n_12, t_24));
    float3  _S2040 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_12);
    bool _S2041 = (dot_0(_S2039, _S2039)) > 0.0f;
    float3  _S2042 = _slang_select(_S2041, _S2039,_S2040);
    float3  _S2043 = ((((_S2042)) * make_float3(rnorm3df(((_S2042)).x, ((_S2042)).y, ((_S2042)).z))));
    bool _S2044 = (dot_0(cross_0(n_12, _S2043), _S2038)) > 0.0f;
    float3  t_25;
    if(_S2044)
    {
        float3  _S2045 = negate_0(_S2043);
        t_25 = _S2045;
    }
    else
    {
        t_25 = _S2043;
    }
    float3  _S2046 = cross_0(n_12, t_25);
    return makeMatrix<float, 3, 3> (t_25, _S2046, n_12);
}

__device__ float3  tangentToWorldNormalMap(float3  v_10, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_10, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_4, float3  uvw_0, float3  position_1)
{
    float3  _S2047 = t1_0 - t0_0;
    float3  _S2048 = t2_2 - t0_0;
    float3  _S2049 = t2_2 - t1_0;
    float _S2050 = (F32_min((length_0(_S2047)), ((F32_min((length_0(_S2048)), (length_0(_S2049)))))));
    float3  _S2051 = make_float3 (distance_1(position_1, t0_0), distance_1(position_1, t1_0), distance_1(position_1, t2_2));
    float3  _S2052 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S2053 = dot_0(geometry_n_4, _S2052);
    float3  _S2054 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S2055 = dot_0(geometry_n_4, _S2054);
    float3  _S2056 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S2057 = acos_0(min_1(abs_0(make_float3 (_S2053, _S2055, dot_0(geometry_n_4, _S2056))), make_float3 (1.0f)));
    float3  _S2058 = clamp_2(tan_0(_S2057), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_1(dot_0(_S2051 * _S2058, uvw_0), 0.0f, _S2050 * 0.125f);
}

__device__ float3  straightThrough(BSDFMaterial material_26)
{
    return make_float3 (material_26.transmission * (1.0f - material_26.metallic)) * sqrt_0(material_26.albedo);
}

__device__ float hairRow(float3  in_dir_11, float3  t_26, float3  out_dir_3, uint p_17, float w_19, float alpha_10, uint nt_0)
{
    uint _S2059 = p_17 % 4U;
    float _S2060 = w_19 * HAIR_WIDTHS_0[_S2059];
    float _S2061 = (F32_asin((clamp_1(dot_0(out_dir_3, t_26), -1.0f, 1.0f)))) - (F32_asin((clamp_1(dot_0(in_dir_11, t_26), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S2059] * alpha_10;
    return ((F32_asinh((_S2061 / _S2060))) / (F32_asinh((3.14159274101257324f / _S2060))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_12, float3  t_27, float3  out_dir_4, uint np_0)
{
    float3  _S2062 = worldToTangent(out_dir_4, t_27);
    float3  _S2063 = worldToTangent(in_dir_12, t_27);
    return (F32_frac((((F32_atan2((_S2062.z), (_S2062.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S2063.z), (1.17549435082228751e-38f - _S2063.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_13, float3  t_28, uint p_18, float row_0, float column_0, float w_20, float alpha_11, uint nt_1, uint np_1)
{
    float3  _S2064 = worldToTangent(in_dir_13, t_28);
    uint _S2065 = p_18 % 4U;
    float _S2066 = w_20 * HAIR_WIDTHS_0[_S2065];
    float _S2067 = (F32_asin((clamp_1(dot_0(in_dir_13, t_28), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S2065] * alpha_11 + _S2066 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S2066))))));
    float _S2068 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S2064.z), (1.17549435082228751e-38f - _S2064.x)));
    float _S2069 = (F32_cos((_S2067)));
    float3  _S2070 = tangentToWorld(make_float3 (_S2069 * (F32_cos((_S2068))), (F32_sin((_S2067))), _S2069 * (F32_sin((_S2068)))), t_28);
    return _S2070;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_13, BSDFMaterial material_27, float coverage_1)
{
    float3  _S2071;
    if((material_27.ior) == 1.0f)
    {
        float3  _S2072 = straightThrough(material_27);
        _S2071 = _S2072;
    }
    else
    {
        _S2071 = make_float3 (0.0f);
    }
    return _S2071 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ Shift walk_hook(Domain dom_9, Reservoir r_10, bool replay_3, float scale_5, Selection * sel_9)
{
    Domain _S2073 = dom_9;
    Reservoir _S2074 = r_10;
    Shift _S2075 = walk_0(&_S2073, &_S2074, replay_3, scale_5, sel_9);
    return _S2075;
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

__device__ uint noiseWhite(uint x_30, uint y_8, uint t_29, uint size_1)
{
    FixedArray<uint, 4>  ranks_0;
    uint i_32 = 0U;
    for(;;)
    {
        if(i_32 < 4U)
        {
        }
        else
        {
            break;
        }
        uint _S2076 = size_1 - 1U;
        uint _S2077 = (x_30 + size_1 / 2U) & _S2076;
        bool _S2078 = i_32 < 2U;
        uint _S2079 = _slang_select(_S2078, x_30,_S2077);
        uint l_6 = _S2079;
        uint r_11 = y_8;
        uint k_4 = 0U;
        for(;;)
        {
            if(k_4 < 4U)
            {
            }
            else
            {
                break;
            }
            uint _S2080 = hash(((r_11 ^ (t_29 << 16U)) ^ (k_4 << 28U)) ^ ((i_32 & 1U) << 31U));
            uint _S2081 = l_6 ^ (_S2080 & _S2076);
            uint k_5 = k_4 + 1U;
            l_6 = r_11;
            r_11 = _S2081;
            k_4 = k_5;
        }
        uint _S2082 = l_6 + r_11 * size_1;
        uint _S2083 = size_1 * size_1;
        uint _S2084;
        if(_S2083 >= 65536U)
        {
            uint _S2085 = _S2082 / (_S2083 / 65536U);
            _S2084 = _S2085;
        }
        else
        {
            uint _S2086 = 65536U / _S2083;
            _S2084 = _S2082 * _S2086;
        }
        ranks_0[i_32] = _S2084;
        uint i_33 = i_32 + 1U;
        i_32 = i_33;
    }
    bool _S2087 = (ranks_0[int(0)]) == 65535U;
    bool _S2088;
    if(_S2087)
    {
        _S2088 = (ranks_0[int(1)]) == 65535U;
    }
    else
    {
        _S2088 = false;
    }
    bool _S2089 = (ranks_0[int(2)]) == 65535U;
    bool _S2090;
    if(_S2089)
    {
        _S2090 = (ranks_0[int(3)]) == 65535U;
    }
    else
    {
        _S2090 = false;
    }
    if(_S2088)
    {
        _S2088 = (ranks_0[int(3)]) != 65535U;
    }
    else
    {
        _S2088 = false;
    }
    if(_S2088)
    {
        _S2088 = true;
    }
    else
    {
        if(_S2090)
        {
            _S2088 = (ranks_0[int(1)]) != 65535U;
        }
        else
        {
            _S2088 = false;
        }
    }
    uint _S2091 = ranks_0[int(0)];
    uint _S2092 = ranks_0[int(1)];
    uint _S2093 = ranks_0[int(3)];
    uint _S2094 = _slang_select(_S2088, _S2093,_S2092);
    return _S2091 | (_S2094 << 16U);
}

__device__ uint3  noiseBlock(uint sweep_0, uint colour_0, uint block_0, uint size_2)
{
    uint _S2095 = hash(sweep_0 * 7919U + 1U);
    uint _S2096 = size_2 / 16U;
    uint _S2097 = block_0 % _S2096;
    uint _S2098 = block_0 / _S2096;
    uint _S2099 = _S2098 % _S2096;
    uint _S2100 = block_0 / (_S2096 * _S2096);
    uint3  _S2101 = make_uint3 (_S2097, _S2099, _S2100);
    uint3  _S2102 = make_uint3 (colour_0 & 1U, (colour_0 >> 1U) & 1U, colour_0 >> 2U);
    return _S2101 * make_uint3 (16U) + _S2102 * make_uint3 (8U) + make_uint3 (_S2095 & 7U, (_S2095 >> 3U) & 7U, (_S2095 >> 6U) & 7U);
}

#undef Matrix
