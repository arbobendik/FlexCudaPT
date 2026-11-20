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
    return 2.0f * probability_0 * (F32_pow((length_0(toward_0)), (3.0f))) / (F32_abs((dot_0(normal_2, toward_0))));
}

static __device__ float lightPdf_0(float3  origin_3, float3  smooth_n_1, float3  start_5, uint j_0, float3  light_point_0)
{
    bool _S269 = j_0 == 4294967295U;
    if(_S269)
    {
        return 0.0f;
    }
    uint4  _S270 = (fcptLightTrail((j_0)));
    uint2  _S271 = uint2 {_S270.x, _S270.y};
    uint n_0 = 0U;
    uint2  trail_0 = _S271;
    float probability_1 = 1.0f;
    for(;;)
    {
        uint4  _S272 = (fcptLightNode((n_0)));
        if((_S272.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S273 = (fcptLightSecond((n_0)));
        uint _S274 = n_0 + 1U;
        LightNode _S275 = (fcptLightBounds((_S274)));
        LightNode _S276 = (fcptLightBounds((_S273)));
        uint _S277 = trail_0.x;
        uint _S278 = _S277 & 1U;
        float _S279 = childShare(_S275, _S276, origin_3, smooth_n_1, _S278);
        float probability_2 = probability_1 * _S279;
        bool _S280 = _S278 == 1U;
        uint _S281 = _slang_select(_S280, _S273,_S274);
        uint _S282 = trail_0.y;
        uint2  _S283 = make_uint2 ((_S277 >> 1U) | (_S282 << 31U), _S282 >> 1U);
        n_0 = _S281;
        trail_0 = _S283;
        probability_1 = probability_2;
    }
    bool _S284 = (fcptSlotLeaf((n_0), (j_0)));
    bool _S285 = !_S284;
    bool _S286;
    if(_S285)
    {
        _S286 = true;
    }
    else
    {
        LightNode _S287 = (fcptLightBounds((n_0)));
        float _S288 = importance(_S287, origin_3, smooth_n_1);
        _S286 = !(_S288 > 0.0f);
    }
    if(_S286)
    {
        _S286 = true;
    }
    else
    {
        bool _S289 = (dot_0(smooth_n_1, smooth_n_1)) > 0.0f;
        if(_S289)
        {
            _S286 = !((dot_0(smooth_n_1, light_point_0 - origin_3)) > 0.0f);
        }
        else
        {
            _S286 = false;
        }
    }
    if(_S286)
    {
        return 0.0f;
    }
    uint4  _S290 = (fcptLightNode((n_0)));
    bool _S291 = (_S290.x) == 2U;
    if(_S291)
    {
        FKLight _S292 = (fcptLight((_S290.y)));
        float _S293 = sphereDensity(_S292.position, _S292.variance, start_5);
        return probability_1 * _S293;
    }
    uint _S294 = _S290.y;
    uint _S295 = (fcptTriangleOffset((_S294)));
    Matrix<float, 3, 3>  _S296 = (fcptWorldTriangle((_S294), (_S295 + _S290.z)));
    float _S297 = solidAngle(probability_1, cross_0(_S296.rows[int(1)] - _S296.rows[int(0)], _S296.rows[int(2)] - _S296.rows[int(0)]), light_point_0 - start_5);
    return _S297;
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
    Random _S298;
    (&_S298)->state = state_0;
    (&_S298)->value = value_0;
    return _S298;
}

__device__ Random pcg(uint state_1)
{
    uint _S299 = hash(state_1);
    float value_1 = float(_S299 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S299, value_1);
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
    uint2  _S300 = (fcptEnvironmentCdfSize());
    uint2  _S301 = _S300 - make_uint2 (1U, 0U);
    float3  _S302 = skyFrame_0(dir_3);
    float2  _S303 = make_float2 ((F32_atan2((- _S302.z), (- _S302.x))) / 6.28318548202514648f + 0.5f, (F32_acos((clamp_1(_S302.y, -1.0f, 1.0f)))) / 3.14159274101257324f);
    float2  _S304 = make_float2 ((float)_S301.x, (float)_S301.y);
    float2  _S305 = _S303 * _S304;
    uint2  _S306 = make_uint2 ((uint)_S305.x, (uint)_S305.y);
    uint2  _S307 = min_0(_S306, _S301 - make_uint2 (1U));
    float4  _S308 = (fcptEnvironmentCdf((_S307)));
    float _S309 = _S308.y;
    uint _S310 = _S301.x;
    float4  _S311 = (fcptEnvironmentCdf((make_uint2 (_S310, _S307.y))));
    float _S312 = _S309 * _S311.y;
    return _S312 * float(_S310 * _S301.y) / (19.73921012878417969f * length_1(float2 {_S302.x, _S302.z}));
}

static __device__ float3  negate_0(float3  x_13)
{
    return - x_13;
}

static __device__ float sign_0(float e_1)
{
    bool _S313 = e_1 < 0.0f;
    float _S314 = _slang_select(_S313, -1.0f,0.0f);
    bool _S315 = e_1 > 0.0f;
    float _S316 = _slang_select(_S315, 1.0f,_S314);
    return _S316;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S317;
    (&_S317)->tangent = tangent_0;
    (&_S317)->alphas = alphas_0;
    return _S317;
}

__device__ float3  tangentToWorld(float3  v_0, float3  n_1)
{
    float3  a_1 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S318 = (F32_abs((dot_0(n_1, a_1)))) > 0.9999847412109375f;
    float3  a_2;
    if(_S318)
    {
        float3  _S319 = make_float3 (1.0f, 0.0f, 0.0f);
        a_2 = _S319;
    }
    else
    {
        a_2 = a_1;
    }
    float3  _S320 = cross_0(n_1, a_2);
    float3  _S321 = ((((_S320)) * make_float3(rnorm3df(((_S320)).x, ((_S320)).y, ((_S320)).z))));
    float3  _S322 = cross_0(n_1, _S321);
    return make_float3 (v_0.x) * _S321 + make_float3 (v_0.y) * n_1 + make_float3 (v_0.z) * _S322;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_0, float3  n_i_0)
{
    float _S323 = material_0.roughness;
    float _S324 = _S323 * _S323;
    bool _S325 = (material_0.anisotropy) == 0.0f;
    bool _S326;
    if(_S325)
    {
        _S326 = true;
    }
    else
    {
        _S326 = !(_S324 > 0.0f);
    }
    if(_S326)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    float3  _S327 = material_0.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_0.tangent));
    float3  _S328 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
    bool _S329 = (dot_0(_S327, _S327)) > 0.0f;
    float3  _S330 = _slang_select(_S329, _S327,_S328);
    float3  _S331 = ((((_S330)) * make_float3(rnorm3df(((_S330)).x, ((_S330)).y, ((_S330)).z))));
    float _S332 = 6.28318548202514648f * material_0.anisotropic_rotation;
    float _S333 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_0.anisotropy))))));
    float _S334 = 1.0f / _S333;
    bool _S335 = (material_0.anisotropy) < 0.0f;
    float _S336 = _slang_select(_S335, _S334,_S333);
    return AnisotropicFrame_x24init_0(_S331 * make_float3 ((F32_cos((_S332)))) + cross_0(n_i_0, _S331) * make_float3 ((F32_sin((_S332)))), make_float2 (_S324 / _S336, _S324 * _S336));
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S337;
    (&_S337)->on = on_0;
    (&_S337)->albedo = albedo_0;
    return _S337;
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
    SheenProfile _S338 = SheenProfile_x24init_0(false, 0.0f);
    float _S339 = rgb_to_greyscale(material_1.sheen);
    bool _S340 = _S339 > 0.0f;
    SheenProfile profile_0;
    if(_S340)
    {
        float _S341 = clamp_1((F32_sqrt(((F32_max((dot_0(n_i_1, v_1)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S342 = (U32_min((uint(_S341)), (22U)));
        float _S343 = (F32_sqrt((0.05000000074505806f)));
        float _S344 = (F32_sqrt((0.00999999977648258f)));
        bool _S345 = (material_1.velvet) > 0.0f;
        float _S346 = _slang_select(_S345, _S344,_S343);
        float _S347 = (clamp_1((F32_sqrt(((F32_max((material_1.sheen_roughness), (0.0f)))))), _S346, 1.0f) - _S346) / (1.0f - _S346) * 23.0f;
        uint _S348 = (U32_min((uint(_S347)), (22U)));
        uint _S349 = _S342 * 24U + _S348;
        float _S350 = _S341 - float(_S342);
        float _S351 = _S347 - float(_S348);
        if(_S345)
        {
            uint _S352 = _S349 + 24U;
            float _S353 = VELVET_ALBEDO_0[_S349] + (VELVET_ALBEDO_0[_S352] - VELVET_ALBEDO_0[_S349]) * _S350;
            uint _S354 = _S349 + 1U;
            float _S355 = VELVET_ALBEDO_0[_S354] + (VELVET_ALBEDO_0[_S352 + 1U] - VELVET_ALBEDO_0[_S354]) * _S350;
            SheenProfile _S356 = SheenProfile_x24init_0(true, _S353 + (_S355 - _S353) * _S351);
            profile_0 = _S356;
        }
        else
        {
            uint _S357 = _S349 + 24U;
            float _S358 = SHEEN_ALBEDO_0[_S349] + (SHEEN_ALBEDO_0[_S357] - SHEEN_ALBEDO_0[_S349]) * _S350;
            uint _S359 = _S349 + 1U;
            float _S360 = SHEEN_ALBEDO_0[_S359] + (SHEEN_ALBEDO_0[_S357 + 1U] - SHEEN_ALBEDO_0[_S359]) * _S350;
            SheenProfile _S361 = SheenProfile_x24init_0(true, (F32_exp((_S358 + (_S360 - _S358) * _S351))));
            profile_0 = _S361;
        }
    }
    else
    {
        profile_0 = _S338;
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
    Weights _S362;
    (&_S362)->v_dot_h = v_dot_h_0;
    (&_S362)->refracted = refracted_1;
    (&_S362)->F = F_0;
    (&_S362)->reflect_weight = reflect_weight_0;
    (&_S362)->diffuse_weight = diffuse_weight_0;
    (&_S362)->refract_weight = refract_weight_0;
    (&_S362)->p_diffuse = p_diffuse_0;
    (&_S362)->p_reflect = p_reflect_0;
    (&_S362)->p_refract = p_refract_0;
    (&_S362)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S362)->p_toon = p_toon_0;
    (&_S362)->sheen = sheen_0;
    (&_S362)->toon = toon_0;
    return _S362;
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
    float3  _S363 = make_float3 (alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z);
    float3  _S364 = ((((_S363)) * make_float3(rnorm3df(((_S363)).x, ((_S363)).y, ((_S363)).z))));
    float _S365 = _S364.x;
    float _S366 = _S364.y;
    float _S367 = _S365 * _S365 + _S366 * _S366;
    float3  _S368 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S369 = make_float3 (- _S366, _S365, 0.0f);
    float _S370 = (rsqrtf((_S367)));
    float3  _S371 = _S369 * make_float3 (_S370);
    bool _S372 = _S367 > 0.0f;
    float3  _S373 = _slang_select(_S372, _S371,_S368);
    float3  _S374 = cross_0(_S364, _S373);
    float _S375 = (F32_sqrt((U1_0)));
    float _S376 = 6.28318548202514648f * U2_0;
    float _S377 = _S375 * (F32_cos((_S376)));
    float t2_0 = _S375 * (F32_sin((_S376)));
    float _S378 = 0.5f * (1.0f + _S364.z);
    float t2_1 = (1.0f - _S378) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S377 * _S377)))))) + _S378 * t2_0;
    float3  _S379 = make_float3 (_S377) * _S373 + make_float3 (t2_1) * _S374;
    float _S380 = unshared_0(_S377);
    float _S381 = unshared_0(_S377);
    float3  _S382 = _S379 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S380 * _S381 - t2_1 * t2_1))))))) * _S364;
    float3  _S383 = make_float3 (alpha_0 * _S382.x, alpha_0 * _S382.y, (F32_max((0.0f), (_S382.z))));
    float3  _S384 = ((((_S383)) * make_float3(rnorm3df(((_S383)).x, ((_S383)).y, ((_S383)).z))));
    return _S384;
}

__device__ float3  worldToTangent(float3  v_2, float3  n_3)
{
    float3  a_3 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S385 = (F32_abs((dot_0(n_3, a_3)))) > 0.9999847412109375f;
    float3  a_4;
    if(_S385)
    {
        float3  _S386 = make_float3 (1.0f, 0.0f, 0.0f);
        a_4 = _S386;
    }
    else
    {
        a_4 = a_3;
    }
    float3  _S387 = cross_0(n_3, a_4);
    float3  _S388 = ((((_S387)) * make_float3(rnorm3df(((_S387)).x, ((_S387)).y, ((_S387)).z))));
    float3  _S389 = cross_0(n_3, _S388);
    return make_float3 (dot_0(v_2, _S388), dot_0(v_2, n_3), dot_0(v_2, _S389));
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_3, float3  n_i_2, float alpha_1, AnisotropicFrame frame_0, uint * random_state_2)
{
    Random _S390 = pcg(*random_state_2);
    Random _S391 = pcg(_S390.state);
    *random_state_2 = _S391.state;
    float _S392 = frame_0.alphas.x;
    bool _S393 = _S392 > 0.0f;
    if(_S393)
    {
        float3  _S394 = anisotropicLocal(v_3, frame_0.tangent, n_i_2);
        float _S395 = frame_0.alphas.y;
        float3  _S396 = make_float3 (_S392 * _S394.x, _S395 * _S394.y, _S394.z);
        float3  _S397 = ((((_S396)) * make_float3(rnorm3df(((_S396)).x, ((_S396)).y, ((_S396)).z))));
        float3  _S398 = sampleGGXVNDF(_S397, 1.0f, _S390.value, _S391.value);
        float3  _S399 = make_float3 (_S392 * _S398.x, _S395 * _S398.y, _S398.z);
        float3  _S400 = ((((_S399)) * make_float3(rnorm3df(((_S399)).x, ((_S399)).y, ((_S399)).z))));
        return make_float3 (_S400.x) * frame_0.tangent + make_float3 (_S400.y) * cross_0(n_i_2, frame_0.tangent) + make_float3 (_S400.z) * n_i_2;
    }
    float3  _S401 = worldToTangent(v_3, n_i_2);
    float3  _S402 = sampleGGXVNDF(float3 {_S401.x, _S401.z, _S401.y}, alpha_1, _S390.value, _S391.value);
    float3  _S403 = float3 {_S402.x, _S402.z, _S402.y};
    float3  _S404 = tangentToWorld(_S403, n_i_2);
    return _S404;
}

__device__ __forceinline__ float3  sampledHalf(float3  v_4, float3  n_i_3, float alpha_2, AnisotropicFrame frame_1, uint random_state_3)
{
    uint state_2 = random_state_3;
    float3  _S405 = sampleHalfVector(v_4, n_i_3, alpha_2, frame_1, &state_2);
    return _S405;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_0, float3  out_dir_0, float3  n_4, float eta_i_0, float eta_o_0)
{
    float3  _S406 = negate_0(in_dir_0);
    float3  _S407 = negate_0(make_float3 (eta_i_0) * _S406 + make_float3 (eta_o_0) * out_dir_0);
    float3  _S408 = ((((_S407)) * make_float3(rnorm3df(((_S407)).x, ((_S407)).y, ((_S407)).z))));
    float _S409 = sign_0(dot_0(n_4, _S406));
    float _S410 = sign_0(dot_0(_S407, n_4 * make_float3 (_S409)));
    return _S408 * make_float3 (_S410);
}

__device__ __forceinline__ float3  reflectedHalf(float3  in_dir_1, float3  out_dir_1)
{
    float3  _S411 = negate_0(in_dir_1);
    float3  _S412 = _S411 + out_dir_1;
    float3  _S413 = ((((_S412)) * make_float3(rnorm3df(((_S412)).x, ((_S412)).y, ((_S412)).z))));
    return _S413;
}

static __device__ float3  refract_0(float3  i_5, float3  n_5, float eta_0)
{
    float _S414 = dot_0(n_5, i_5);
    float _S415 = 1.0f - eta_0 * eta_0 * (1.0f - _S414 * _S414);
    if(_S415 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_5 - make_float3 (eta_0 * _S414 + (F32_sqrt((_S415)))) * n_5;
}

__device__ float fresnel(float cos_theta_0, float eta_i_1, float eta_o_1)
{
    float _S416 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S417 = eta_i_1 / eta_o_1 * _S416;
    bool _S418 = _S417 < 1.0f;
    float kr_0;
    if(_S418)
    {
        float _S419 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S417 * _S417))))));
        bool _S420 = eta_i_1 == eta_o_1;
        float _S421 = _slang_select(_S420, cos_theta_0,_S419);
        float _S422 = eta_o_1 * cos_theta_0;
        float _S423 = eta_i_1 * _S421;
        float _S424 = (_S422 - _S423) / (_S422 + _S423);
        float _S425 = eta_i_1 * cos_theta_0;
        float _S426 = eta_o_1 * _S421;
        float _S427 = (_S425 - _S426) / (_S425 + _S426);
        float _S428 = (_S424 * _S424 + _S427 * _S427) / 2.0f;
        kr_0 = _S428;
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
    float _S429 = alpha_3 * alpha_3;
    float _S430 = 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S429 + (1.0f - _S429) * n_dot_x_0 * n_dot_x_0))));
    bool _S431 = alpha_3 > 0.0f;
    float _S432 = _slang_select(_S431, _S430,1.0f);
    return _S432;
}

__device__ float anisotropicG1(float3  w_1, float2  alphas_1)
{
    float _S433 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S433 / (_S433 + length_0(make_float3 (alphas_1.x * w_1.x, alphas_1.y * w_1.y, _S433)));
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_2, float3  v_5, float3  n_i_4, float3  ggx_n_0, AnisotropicFrame frame_2, SheenProfile sheen_profile_0, BSDFMaterial material_2, float eta_i_2, float eta_o_2)
{
    float _S434 = dot_0(ggx_n_0, v_5);
    float _S435 = eta_i_2 / eta_o_2;
    float3  _S436 = refract_0(in_dir_2, ggx_n_0, _S435);
    float3  _S437 = ((((_S436)) * make_float3(rnorm3df(((_S436)).x, ((_S436)).y, ((_S436)).z))));
    float _S438 = (F32_min(((F32_sqrt((material_2.specular_level))) * (F32_abs((eta_i_2 - eta_o_2))) / (eta_i_2 + eta_o_2)), (0.9999847412109375f)));
    float _S439 = _S438 * _S438;
    float _S440 = (1.0f + _S438) / (1.0f - _S438);
    float _S441 = (F32_abs((_S434)));
    bool _S442 = eta_i_2 > eta_o_2;
    float _S443 = _slang_select(_S442, _S440,1.0f);
    float _S444 = _slang_select(_S442, 1.0f,_S440);
    float _S445 = fresnel(_S441, _S443, _S444);
    bool _S446 = (eta_i_2 * eta_i_2 * (1.0f - _S434 * _S434)) >= (eta_o_2 * eta_o_2);
    float3  _S447 = material_2.specular_tint * make_float3 (_S439);
    float3  _S448 = _S447 + (make_float3 (1.0f) - _S447) * make_float3 (_S445 - _S439) / make_float3 (1.0f - _S439);
    float3  _S449 = make_float3 (1.0f);
    float3  _S450 = _slang_select(_S446, _S449,_S448);
    float3  _S451 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  scale_1;
    if(sheen_profile_0.on)
    {
        float _S452 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S453 = make_float3 (1.0f) - material_2.sheen * make_float3 (_S452);
        float _S454 = rgb_to_greyscale(material_2.sheen);
        float _S455 = _S454 * _S452;
        float3  _S456 = material_2.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S455;
        sheen_1 = _S456;
        scale_1 = _S453;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S451;
        scale_1 = _S449;
    }
    float _S457 = (F32_abs((material_2.toon.x)));
    bool _S458 = _S457 > 0.0f;
    float toon_component_0;
    float3  toon_1;
    if(_S458)
    {
        float _S459 = (F32_min((_S457), (1.0f)));
        float3  scale_2 = scale_1 * make_float3 (1.0f - _S459);
        float _S460 = rgb_to_greyscale(material_2.albedo);
        float _S461 = _S459 * _S460;
        float3  _S462 = make_float3 (_S459) * material_2.albedo;
        toon_component_0 = _S461;
        toon_1 = _S462;
        scale_1 = scale_2;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S451;
    }
    bool _S463 = (material_2.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S463)
    {
        float _S464 = frame_2.alphas.x;
        float _S465 = (F32_sqrt(((F32_min((_S464), (frame_2.alphas.y))))));
        bool _S466 = _S464 > 0.0f;
        float _S467 = _slang_select(_S466, _S465,material_2.roughness);
        float _S468 = _S467 * _S467;
        float _S469 = (F32_pow((_S468), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S468) / (1.0f + 1.28094995021820068f * _S468);
        bool _S470 = _S468 > 0.0f;
        float _S471 = _slang_select(_S470, _S469,0.0f);
        float _S472 = clamp_1(dot_0(n_i_4, v_5), 0.0f, 1.0f);
        float _S473 = _S468 * _S467;
        float _S474 = (F32_min((1.00064504146575928f - _S467 * (0.00375499995425344f + _S472 * (-0.04133399948477745f + _S472 * (-0.90938502550125122f + _S472 * 0.35275399684906006f))) - _S468 * (0.27602800726890564f + _S472 * (1.27023398876190186f + _S472 * 0.04740000143647194f)) - _S473 * (0.31452900171279907f - _S472 * 0.34830701351165771f) + _S473 * _S467 * 0.27229699492454529f), (1.0f)));
        float3  _S475 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - material_2.albedo * make_float3 (_S471)), make_float3 (1.0f / (F32_max((_S474), (0.0000152587890625f)))));
        rebounce_0 = _S475;
    }
    else
    {
        rebounce_0 = _S449;
    }
    float3  _S476 = mix_0(_S450, material_2.albedo * rebounce_0, material_2.metallic);
    float3  F_1 = _S476 * scale_1;
    float _S477 = rgb_to_greyscale(F_1);
    float3  _S478 = reflect_0(in_dir_2, ggx_n_0);
    float _S479 = material_2.roughness;
    float _S480 = smithG1(_S479 * _S479, (F32_max((dot_0(n_i_4, _S478)), (0.0f))));
    bool _S481 = (frame_2.alphas.x) > 0.0f;
    float G1_l_0;
    if(_S481)
    {
        float3  _S482 = anisotropicLocal(_S478, frame_2.tangent, n_i_4);
        float _S483 = anisotropicG1(_S482, frame_2.alphas);
        G1_l_0 = _S483;
    }
    else
    {
        G1_l_0 = _S480;
    }
    float _S484 = 1.0f - material_2.metallic;
    float3  _S485 = make_float3 ((1.0f - material_2.transmission) * _S484) * (make_float3 (1.0f) - _S450 * make_float3 (G1_l_0)) * scale_1;
    float3  _S486 = make_float3 (material_2.transmission * _S484) * (make_float3 (1.0f) - _S450) * scale_1;
    float _S487 = (F32_max((_S477), (0.0f)));
    float _S488 = rgb_to_greyscale(_S485);
    float _S489 = (F32_max((_S488), (0.0f)));
    float _S490 = rgb_to_greyscale(_S486);
    float _S491 = sign_0(length_0(_S437));
    float _S492 = (F32_max((_S490 * _S491), (0.0f)));
    float _S493 = _S487 + _S489 + _S492 + toon_component_0;
    float _S494 = (F32_min((sheen_component_0), (1.0f)));
    bool _S495 = sheen_component_0 > 0.0f;
    bool _S496;
    if(_S495)
    {
        _S496 = !(_S493 > 0.0f);
    }
    else
    {
        _S496 = false;
    }
    float _S497 = _slang_select(_S496, 1.0f,_S494);
    float _S498 = (1.0f - _S497) / (F32_max((_S493), (0.0000152587890625f)));
    float _S499 = _S489 * _S498;
    float _S500 = _S487 * _S498;
    float _S501 = _S492 * _S498;
    return Weights_x24init_0(_S434, _S437, F_1, 1.0f, _S485, _S486, _S499, _S500, _S501, _S497, toon_component_0 * _S498, sheen_1, toon_1);
}

__device__ float translucentShare(BSDFMaterial material_3)
{
    float _S502 = rgb_to_greyscale(material_3.translucent);
    float _S503 = rgb_to_greyscale(material_3.albedo);
    float _S504 = _S502 / (_S503 + _S502);
    bool _S505 = _S502 > 0.0f;
    float _S506 = _slang_select(_S505, _S504,0.0f);
    return _S506;
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_4, Weights w_2)
{
    float _S507 = translucentShare(material_4);
    float _S508 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S509 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S510 = 1.0f - _S507;
    bool _S511 = n_i_dot_l_0 < 0.0f;
    float _S512 = _slang_select(_S511, _S507,_S510);
    float _S513 = _S509 * _S512;
    bool _S514 = _S507 > 0.0f;
    float _S515 = _slang_select(_S514, _S513,_S508);
    bool _S516 = n_i_dot_v_0 > 0.0f;
    float _S517 = _slang_select(_S516, _S515,0.0f);
    return _S517;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_0, float3  n_i_5, BSDFMaterial material_5, Weights w_3)
{
    float _S518 = translucentShare(material_5);
    bool _S519 = (dot_0(n_i_5, l_0)) < 0.0f;
    float3  _S520 = _slang_select(_S519, material_5.translucent,material_5.albedo);
    float _S521 = 1.0f - _S518;
    float _S522 = _slang_select(_S519, _S518,_S521);
    float3  _S523 = _S520 / make_float3 (_S522);
    bool _S524 = _S518 > 0.0f;
    float3  _S525 = _slang_select(_S524, _S523,material_5.albedo);
    return w_3.diffuse_weight * _S525 / make_float3 (w_3.p_diffuse);
}

__device__ float trowbridgeReitz(float alpha_4, float n_dot_h_0)
{
    float _S526 = alpha_4 * alpha_4;
    float _S527 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S526 * n_dot_h_0 * n_dot_h_0;
    return _S526 / (F32_max((3.14159274101257324f * _S527 * _S527), (1.17549435082228751e-38f)));
}

__device__ float anisotropicD(float3  h_0, float2  alphas_2)
{
    float _S528 = alphas_2.x;
    float _S529 = h_0.x / _S528;
    float _S530 = alphas_2.y;
    float _S531 = h_0.y / _S530;
    float _S532 = h_0.z;
    float _S533 = _S529 * _S529 + _S531 * _S531 + _S532 * _S532;
    return 1.0f / (F32_max((3.14159274101257324f * _S528 * _S530 * _S533 * _S533), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_6, float3  h_1, float3  n_i_6, float n_i_dot_v_1, float alpha_5, AnisotropicFrame frame_3, float v_dot_h_1)
{
    float _S534 = dot_0(n_i_6, h_1);
    float _S535 = smithG1(alpha_5, n_i_dot_v_1);
    float _S536 = _S535 * v_dot_h_1;
    float _S537 = trowbridgeReitz(alpha_5, _S534);
    float _S538 = _S536 * _S537 / n_i_dot_v_1;
    bool _S539 = alpha_5 > 0.0f;
    bool _S540;
    if(_S539)
    {
        _S540 = v_dot_h_1 > 0.0f;
    }
    else
    {
        _S540 = false;
    }
    if(_S540)
    {
        _S540 = _S534 > 0.0f;
    }
    else
    {
        _S540 = false;
    }
    if(_S540)
    {
        _S540 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S540 = false;
    }
    float _S541 = _slang_select(_S540, _S538,0.0f);
    bool _S542 = (frame_3.alphas.x) > 0.0f;
    float pdf_h_0;
    if(_S542)
    {
        float3  _S543 = anisotropicLocal(v_6, frame_3.tangent, n_i_6);
        float _S544 = anisotropicG1(_S543, frame_3.alphas);
        float3  _S545 = anisotropicLocal(h_1, frame_3.tangent, n_i_6);
        float _S546 = anisotropicD(_S545, frame_3.alphas);
        float _S547 = _S544 * _S546;
        float _S548 = _S547 * v_dot_h_1 / n_i_dot_v_1;
        bool _S549 = v_dot_h_1 > 0.0f;
        if(_S549)
        {
            _S540 = _S534 > 0.0f;
        }
        else
        {
            _S540 = false;
        }
        if(_S540)
        {
            _S540 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S540 = false;
        }
        float _S550 = _slang_select(_S540, _S548,0.0f);
        pdf_h_0 = _S550;
    }
    else
    {
        pdf_h_0 = _S541;
    }
    return pdf_h_0;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_1, Weights w_4, float eta_i_3, float eta_o_3)
{
    float _S551 = eta_i_3 * w_4.v_dot_h + eta_o_3 * l_dot_h_0;
    float _S552 = w_4.p_refract * pdf_h_1 * eta_o_3 * eta_o_3 * (F32_abs((l_dot_h_0))) / (_S551 * _S551);
    bool _S553 = eta_i_3 != eta_o_3;
    bool _S554;
    if(_S553)
    {
        _S554 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S554 = false;
    }
    float _S555 = _slang_select(_S554, _S552,0.0f);
    return _S555;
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
    float _S556 = - dot_0(n_i_7, l_1);
    float _S557 = smithG1(alpha_6, (F32_max((_S556), (0.0f))));
    bool _S558 = (frame_4.alphas.x) > 0.0f;
    float G1_l_1;
    if(_S558)
    {
        float3  _S559 = negate_0(n_i_7);
        float3  _S560 = anisotropicLocal(l_1, frame_4.tangent, _S559);
        float _S561 = anisotropicG1(_S560, frame_4.alphas);
        G1_l_1 = _S561;
    }
    else
    {
        G1_l_1 = _S557;
    }
    bool _S562 = (material_6.ior) == 1.0f;
    float _S563 = _slang_select(_S562, 1.0f,G1_l_1);
    return w_5.refract_weight * make_float3 (_S563) * sqrt_0(material_6.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_6)
{
    float _S564 = w_6.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S565 = n_i_dot_l_1 > 0.0f;
    bool _S566;
    if(_S565)
    {
        _S566 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S566 = false;
    }
    float _S567 = _slang_select(_S566, _S564,0.0f);
    return _S567;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_7, float3  n_i_8, BSDFMaterial material_7, Weights w_7)
{
    float3  _S568 = l_2 + v_7;
    float3  _S569 = ((((_S568)) * make_float3(rnorm3df(((_S568)).x, ((_S568)).y, ((_S568)).z))));
    float _S570 = dot_0(n_i_8, _S569);
    float _S571 = (F32_max((dot_0(n_i_8, l_2)), (0.0f)));
    float _S572 = (F32_max((dot_0(n_i_8, v_7)), (0.0f)));
    float _S573 = 1.0f / (F32_max((material_7.sheen_roughness), (0.05000000074505806f)));
    float _S574 = 1.0f - _S570 * _S570;
    float _S575 = (2.0f + _S573) * (F32_pow(((F32_max((_S574), (0.0f)))), (0.5f * _S573))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S571 + _S572 - _S571 * _S572)), (0.0000152587890625f)));
    bool _S576 = (material_7.velvet) > 0.0f;
    float f_1;
    if(_S576)
    {
        float _S577 = (F32_max((material_7.sheen_roughness), (0.00999999977648258f)));
        float _S578 = _S577 * _S577;
        float _S579 = (F32_max((_S574), (0.0000152587890625f)));
        float _S580 = (F32_exp((- _S570 * _S570 / (_S579 * _S578)))) / (3.14159274101257324f * _S578 * _S579 * _S579) * (F32_min((1.0f), (2.0f * _S570 * (F32_min((_S571), (_S572))) / (F32_max(((F32_abs((dot_0(_S569, v_7))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S571 * _S572), (0.0000152587890625f)));
        f_1 = _S580;
    }
    else
    {
        f_1 = _S575;
    }
    return w_7.sheen * make_float3 (f_1 * _S571 * 2.0f * 3.14159274101257324f / w_7.p_sheen_velvet);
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
    float _S581 = (F32_max((1.0f - (t_13 - a_5) / (F32_max((s_0), (0.0000152587890625f)))), (0.0f)));
    bool _S582 = t_13 < a_5;
    float _S583 = _slang_select(_S582, 1.0f,_S581);
    return _S583;
}

__device__ __forceinline__ float toonIntegral(float t_14, float a_6, float s_1, bool glossy_0)
{
    float _S584 = (F32_min((t_14), (a_6)));
    float _S585 = (F32_sin((_S584)));
    float _S586 = _S585 * _S585 / 2.0f;
    float _S587 = 1.0f - (F32_cos((_S584)));
    float _S588 = _slang_select(glossy_0, _S587,_S586);
    bool _S589 = t_14 > a_6;
    bool _S590;
    if(_S589)
    {
        _S590 = s_1 > 0.0f;
    }
    else
    {
        _S590 = false;
    }
    float integral_0;
    if(_S590)
    {
        if(glossy_0)
        {
            float _S591 = (F32_cos((a_6)));
            float _S592 = (F32_cos((t_14)));
            integral_0 = (1.0f + a_6 / s_1) * (_S591 - _S592) - ((F32_sin((t_14))) - t_14 * _S592 - ((F32_sin((a_6))) - a_6 * _S591)) / s_1;
        }
        else
        {
            float _S593 = 2.0f * a_6;
            float _S594 = (F32_cos((_S593)));
            float _S595 = 2.0f * t_14;
            float _S596 = (F32_cos((_S595)));
            integral_0 = (1.0f + a_6 / s_1) * (_S594 - _S596) / 4.0f - ((F32_sin((_S595))) / 8.0f - t_14 * _S596 / 4.0f - ((F32_sin((_S593))) / 8.0f - a_6 * _S594 / 4.0f)) / s_1;
        }
        float integral_1 = _S588 + integral_0;
        integral_0 = integral_1;
    }
    else
    {
        integral_0 = _S588;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_7, float s_2, float b_1, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S597;
    (&_S597)->glossy = glossy_1;
    (&_S597)->a = a_7;
    (&_S597)->s = s_2;
    (&_S597)->b = b_1;
    (&_S597)->norm = norm_0;
    (&_S597)->view = view_0;
    (&_S597)->axis = axis_0;
    return _S597;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_8, float3  n_i_9, BSDFMaterial material_8)
{
    float _S598 = material_8.toon.x;
    bool _S599 = _S598 < 0.0f;
    float _S600 = clamp_1(material_8.toon.y / _S598, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S601 = clamp_1(material_8.toon.z / _S598, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S602 = (F32_min((_S600 + _S601), (1.57079637050628662f)));
    float _S603 = dot_0(n_i_9, v_8);
    float _S604 = toonP((F32_acos(((F32_min((_S603), (1.0f)))))), _S600, _S601);
    float3  _S605 = make_float3 (2.0f * _S603) * n_i_9 - v_8;
    float3  _S606 = ((((_S605)) * make_float3(rnorm3df(((_S605)).x, ((_S605)).y, ((_S605)).z))));
    float3  _S607 = _slang_select(_S599, _S606,n_i_9);
    float _S608 = toonIntegral(_S602, _S600, _S601, _S599);
    return ToonProfile_x24init_0(_S599, _S600, _S601, _S602, 6.28318548202514648f * _S608, _S604, _S607);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_10, ToonProfile profile_1, Weights w_8)
{
    float _S609 = dot_0(n_i_10, l_3);
    float _S610 = dot_0(l_3, profile_1.axis);
    float _S611 = _slang_select(profile_1.glossy, _S610,_S609);
    float _S612 = (F32_acos((clamp_1(_S611, -1.0f, 1.0f))));
    float _S613 = toonP(_S612, profile_1.a, profile_1.s);
    float _S614 = w_8.p_toon * _S613;
    float _S615 = _slang_select(profile_1.glossy, 1.0f,_S609);
    float _S616 = _S614 * _S615 / profile_1.norm;
    bool _S617;
    if(profile_1.glossy)
    {
        _S617 = true;
    }
    else
    {
        _S617 = _S609 > 0.0f;
    }
    float _S618 = _slang_select(_S617, _S616,0.0f);
    return _S618;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_11, ToonProfile profile_2, Weights w_9)
{
    float _S619 = (F32_max((dot_0(n_i_11, l_4)), (0.0f)));
    float _S620 = _slang_select(profile_2.glossy, _S619,profile_2.view);
    return w_9.toon * make_float3 (_S620) / make_float3 (w_9.p_toon);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_2, Weights w_10)
{
    float _S621 = w_10.p_reflect * pdf_h_2 / (4.0f * w_10.v_dot_h);
    bool _S622 = pdf_h_2 > 0.0f;
    float _S623 = _slang_select(_S622, _S621,0.0f);
    return _S623;
}

__device__ __forceinline__ float3  reflectBSDF(float3  l_5, float3  n_i_12, float alpha_7, AnisotropicFrame frame_5, Weights w_11)
{
    float _S624 = dot_0(n_i_12, l_5);
    float _S625 = smithG1(alpha_7, (F32_max((_S624), (0.0f))));
    bool _S626 = (frame_5.alphas.x) > 0.0f;
    float G1_l_2;
    if(_S626)
    {
        float3  _S627 = anisotropicLocal(l_5, frame_5.tangent, n_i_12);
        float _S628 = anisotropicG1(_S627, frame_5.alphas);
        G1_l_2 = _S628;
    }
    else
    {
        G1_l_2 = _S625;
    }
    return make_float3 (w_11.reflect_weight * G1_l_2) * w_11.F / make_float3 (w_11.p_reflect);
}

__device__ __forceinline__ float3  BSDF(float3  in_dir_3, float3  out_dir_2, float3  n_7, BSDFMaterial material_9, float eta_i_4, float eta_o_4, bool refracted_2, uint random_state_4, FixedArray<float3 , 5>  * throughputs_0, FixedArray<float, 5>  * pdfs_0)
{
    float3  ggx_n_1;
    float3  _S629 = negate_0(in_dir_3);
    float _S630 = dot_0(n_7, _S629);
    float _S631 = sign_0(_S630);
    float3  _S632 = n_7 * make_float3 (_S631);
    float _S633 = dot_0(_S632, out_dir_2);
    float _S634 = material_9.roughness;
    float _S635 = _S634 * _S634;
    AnisotropicFrame _S636 = anisotropicFrame(material_9, _S632);
    SheenProfile _S637 = sheenProfile(_S629, _S632, material_9);
    float _S638 = rgb_to_greyscale(material_9.translucent);
    bool _S639 = _S638 > 0.0f;
    bool _S640 = (dot_0(n_7, out_dir_2) * _S630) < 0.0f;
    bool _S641 = (F32_abs((material_9.toon.x))) > 0.0f;
    uint _S642;
    if(_S641)
    {
        _S642 = 5U;
    }
    else
    {
        _S642 = 4U;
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
        float3  _S643 = make_float3 (0.0f);
        (*throughputs_0)[i_9] = _S643;
        (*pdfs_0)[i_9] = 0.0f;
        uint i_10 = i_9 + 1U;
        i_9 = i_10;
    }
    float3  _S644 = make_float3 (0.0f);
    Weights _S645 = Weights_x24init_0(0.0f, _S644, _S644, 0.0f, _S644, _S644, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, _S644, _S644);
    uint half_of_0 = 4294967295U;
    Weights w_12 = _S645;
    float3  ggx_n_2 = _S644;
    i_9 = 0U;
    for(;;)
    {
        if(i_9 < _S642)
        {
        }
        else
        {
            break;
        }
        uint _S646;
        if(i_9 == 3U)
        {
            _S646 = 4U;
        }
        else
        {
            if(i_9 == 4U)
            {
                _S646 = 6U;
            }
            else
            {
                _S646 = i_9;
            }
        }
        bool _S647 = _S646 == 0U;
        bool _S648;
        if(_S647)
        {
            _S648 = _S639;
        }
        else
        {
            _S648 = false;
        }
        bool _S649;
        if(_S648)
        {
            _S649 = _S640;
        }
        else
        {
            _S649 = _S646 == 1U;
        }
        bool _S650 = _S649 != refracted_2;
        if(_S650)
        {
            ggx_n_1 = ggx_n_2;
            uint i_11 = i_9 + 1U;
            ggx_n_2 = ggx_n_1;
            i_9 = i_11;
            continue;
        }
        uint _S651;
        if(_S646 == 6U)
        {
            _S651 = 0U;
        }
        else
        {
            if(_S646 == 4U)
            {
                _S651 = 2U;
            }
            else
            {
                _S651 = _S646;
            }
        }
        bool _S652 = _S651 != half_of_0;
        uint half_of_1;
        Weights w_13;
        if(_S652)
        {
            bool _S653 = _S651 == 0U;
            if(_S653)
            {
                float3  _S654 = sampledHalf(_S629, _S632, _S635, _S636, random_state_4);
                ggx_n_1 = _S654;
            }
            else
            {
                bool _S655 = _S651 == 1U;
                if(_S655)
                {
                    float3  _S656 = refractedHalf(in_dir_3, out_dir_2, n_7, eta_i_4, eta_o_4);
                    ggx_n_1 = _S656;
                }
                else
                {
                    float3  _S657 = reflectedHalf(in_dir_3, out_dir_2);
                    ggx_n_1 = _S657;
                }
            }
            Weights _S658 = lobeWeights(in_dir_3, _S629, _S632, ggx_n_1, _S636, _S637, material_9, eta_i_4, eta_o_4);
            w_13 = _S658;
            half_of_1 = _S651;
        }
        else
        {
            w_13 = w_12;
            ggx_n_1 = ggx_n_2;
            half_of_1 = half_of_0;
        }
        switch(_S646)
        {
        case 0U:
            {
                float _S659 = diffusePDF(_S633, (F32_abs((_S630))), material_9, w_13);
                (*pdfs_0)[int(0)] = _S659;
                float3  _S660 = diffuseBSDF(out_dir_2, _S632, material_9, w_13);
                (*throughputs_0)[int(0)] = _S660;
                break;
            }
        case 1U:
            {
                float _S661 = dot_0(out_dir_2, ggx_n_1);
                float _S662 = vndfPDF(_S629, ggx_n_1, _S632, (F32_abs((_S630))), _S635, _S636, w_13.v_dot_h);
                float _S663 = refractPDF(_S661, _S662, w_13, eta_i_4, eta_o_4);
                (*pdfs_0)[int(1)] = _S663;
                float3  _S664 = refractBSDF(out_dir_2, _S632, _S635, _S636, material_9, w_13);
                (*throughputs_0)[int(1)] = _S664;
                break;
            }
        case 4U:
            {
                float _S665 = sheenVelvetPDF(_S633, (F32_abs((_S630))), w_13);
                (*pdfs_0)[int(3)] = _S665;
                float3  _S666 = sheenVelvetBSDF(out_dir_2, _S629, _S632, material_9, w_13);
                (*throughputs_0)[int(3)] = _S666;
                break;
            }
        case 6U:
            {
                ToonProfile _S667 = toonProfile(_S629, _S632, material_9);
                float _S668 = toonPDF(out_dir_2, _S632, _S667, w_13);
                (*pdfs_0)[int(4)] = _S668;
                float3  _S669 = toonBSDF(out_dir_2, _S632, _S667, w_13);
                (*throughputs_0)[int(4)] = _S669;
                break;
            }
        default:
            {
                float _S670 = vndfPDF(_S629, ggx_n_1, _S632, (F32_abs((_S630))), _S635, _S636, w_13.v_dot_h);
                float _S671 = reflectPDF(_S670, w_13);
                (*pdfs_0)[int(2)] = _S671;
                float3  _S672 = reflectBSDF(out_dir_2, _S632, _S635, _S636, w_13);
                (*throughputs_0)[int(2)] = _S672;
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
    ggx_n_1 = _S644;
    for(;;)
    {
        if(i_9 < 5U)
        {
        }
        else
        {
            break;
        }
        bool _S673 = ((*pdfs_0)[i_9]) > 0.0f;
        if(_S673)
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
    bool _S674 = wrongSide_0(is_inside_2, false, dir_4, surface_1->geometry_n);
    float3  _S675 = BSDF(in_dir_4, dir_4, surface_1->smooth_n, surface_1->material, eta_1.x, eta_1.y, _S674, random_state_5, terms_0, pdfs_1);
    float3  _S676 = make_float3 (0.0f);
    uint i_13 = 0U;
    float3  f_3 = _S676;
    for(;;)
    {
        if(i_13 < 5U)
        {
        }
        else
        {
            break;
        }
        bool _S677 = ((*pdfs_1)[i_13]) > 0.0f;
        if(_S677)
        {
            float3  _S678 = (*terms_0)[i_13] * make_float3 ((*pdfs_1)[i_13]) / make_float3 ((*pdfs_1)[i_13] + pdf_0);
            (*terms_0)[i_13] = _S678;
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
    FKSurface _S679 = surface_2;
    FixedArray<float3 , 5>  terms_1;
    FixedArray<float, 5>  pdfs_2;
    float3  _S680 = skyLobes_0(in_dir_5, dir_5, &_S679, eta_2, is_inside_3, pdf_1, random_state_6, &terms_1, &pdfs_2);
    return _S680;
}

static __device__ SkySample SkySample_x24init_0(float3  dir_6, float3  radiance_0, float3  color_0, uint random_state_7)
{
    SkySample _S681;
    (&_S681)->dir = dir_6;
    (&_S681)->radiance = radiance_0;
    (&_S681)->color = color_0;
    (&_S681)->random_state = random_state_7;
    return _S681;
}

static __device__ SkySample sampleSky_0(FKRay * ray_0, FKSurface * surface_3, float2  eta_3, bool is_inside_4, uint init_random_state_0, uint lobe_state_0, ShadowContext * context_2)
{
    uint2  _S682 = (fcptEnvironmentCdfSize());
    uint2  _S683 = make_uint2 (1U, 0U);
    uint2  _S684 = _S682 - _S683;
    Random _S685 = pcg(init_random_state_0);
    Random _S686 = pcg(_S685.state);
    Random _S687 = pcg(_S686.state);
    Random _S688 = pcg(_S687.state);
    uint _S689 = _S684.x;
    uint _S690 = searchCDF_0(make_uint2 (_S689, 0U), make_uint2 (0U, 1U), _S684.y, _S685.value);
    uint _S691 = searchCDF_0(make_uint2 (0U, _S690), _S683, _S689, _S686.value);
    float2  _S692 = make_float2 ((float)_S684.x, (float)_S684.y);
    float2  _S693 = (make_float2 (float(_S691), float(_S690)) + make_float2 (_S687.value, _S688.value)) / _S692 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S694 = _S693.y;
    float _S695 = (F32_sin((_S694)));
    float _S696 = _S693.x;
    float3  _S697 = skyFrame_0(make_float3 (_S695 * (F32_cos((_S696))), (F32_cos((_S694))), _S695 * (F32_sin((_S696)))));
    float _S698 = environmentPdf_0(_S697);
    float3  _S699 = skyBSDF(ray_0->unit_direction, _S697, *surface_3, eta_3, is_inside_4, _S698, lobe_state_0);
    bool _S700 = !(_S698 > 0.0f);
    bool _S701;
    if(_S700)
    {
        _S701 = true;
    }
    else
    {
        _S701 = all_1(_S699 == make_float3 (0.0f));
    }
    if(_S701)
    {
        float3  _S702 = make_float3 (0.0f);
        return SkySample_x24init_0(_S697, _S702, _S702, _S688.state);
    }
    float3  _S703 = skyRadiance_0(ray_0->origin, surface_3, is_inside_4, _S697, context_2, _S688.state);
    return SkySample_x24init_0(_S697, _S703, _S699 * _S703, _S688.state);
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
    SampleBSDF _S704 = (fcptConnectHair((surface_4->hair), ((&surface_4->material)->albedo), ((&surface_4->material)->specular_tint), (in_dir_6), (light_1->dir)));
    float3  _S705 = _S704.throughput * make_float3 (_S704.pdf);
    float _S706 = light_1->density;
    float _S707 = 1.0f + _S704.pdf * _S704.pdf / (light_1->density * light_1->density);
    bool _S708;
    if(competing_0)
    {
        _S708 = _S706 > 0.0f;
    }
    else
    {
        _S708 = false;
    }
    float _S709 = _slang_select(_S708, _S707,1.0f);
    return _S705 / make_float3 (_S709) * light_1->radiance;
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_7, float3  radiance_1, float density_0, uint random_state_8)
{
    TreeSample _S710;
    (&_S710)->dir = dir_7;
    (&_S710)->radiance = radiance_1;
    (&_S710)->density = density_0;
    (&_S710)->random_state = random_state_8;
    return _S710;
}

__device__ uint pickChild(LightNode first_1, LightNode second_1, float3  p_13, float3  normal_3, float * pick_0, float * probability_3)
{
    float _S711 = importance(first_1, p_13, normal_3);
    float _S712 = importance(second_1, p_13, normal_3);
    float2  _S713 = make_float2 (_S711, _S712);
    bool _S714 = _S711 == 0.0f;
    bool _S715;
    if(_S714)
    {
        _S715 = _S712 == 0.0f;
    }
    else
    {
        _S715 = false;
    }
    if(_S715)
    {
        return 2U;
    }
    float _S716 = _S711 + _S712;
    bool _S717 = _S712 > 0.0f;
    if(_S717)
    {
        _S715 = (*pick_0 * _S716) >= _S711;
    }
    else
    {
        _S715 = false;
    }
    uint _S718 = uint(_S715);
    float _S719 = (F32_min(((*pick_0 * _S716 - float(_S718) * _S711) / _slang_vector_get_element(_S713, _S718)), (0.99999994039535522f)));
    *pick_0 = _S719;
    float _S720 = *probability_3 * (_slang_vector_get_element(_S713, _S718) / _S716);
    *probability_3 = _S720;
    return _S718;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_14, float u1_0, float u2_0)
{
    float3  _S721 = center_1 - p_14;
    float _S722 = radius_1 * radius_1 / dot_0(_S721, _S721);
    float _S723 = u1_0 * _S722 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S722), (0.0f)))))));
    float _S724 = 2.0f * u1_0;
    bool _S725 = _S722 >= 1.0f;
    float _S726 = _slang_select(_S725, _S724,_S723);
    float _S727 = (F32_sqrt(((F32_max((_S726 * (2.0f - _S726)), (0.0f))))));
    float _S728 = 6.28318548202514648f * u2_0;
    float3  _S729 = make_float3 (_S727 * (F32_cos((_S728))), 1.0f - _S726, _S727 * (F32_sin((_S728))));
    float3  _S730 = ((((_S721)) * make_float3(rnorm3df(((_S721)).x, ((_S721)).y, ((_S721)).z))));
    float3  _S731 = tangentToWorld(_S729, _S730);
    return _S731;
}

__device__ float3  pointLightRadiance(float3  color_1, float intensity_0, float radius_2)
{
    return color_1 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S732 = center_2 - ray_1->origin;
    float _S733 = dot_0(_S732, ray_1->unit_direction);
    float _S734 = dot_0(_S732, _S732) - _S733 * _S733;
    float _S735 = radius_3 * radius_3;
    bool _S736 = _S734 > _S735;
    if(_S736)
    {
        return 4.294967296e+09f;
    }
    float _S737 = (F32_sqrt((_S735 - _S734)));
    float _S738 = _S733 - _S737;
    float _S739 = _S733 + _S737;
    bool _S740 = _S738 > 0.0000152587890625f;
    bool _S741;
    if(_S740)
    {
        _S741 = _S738 < max_len_0;
    }
    else
    {
        _S741 = false;
    }
    if(_S741)
    {
        return _S738;
    }
    bool _S742 = _S739 > 0.0000152587890625f;
    if(_S742)
    {
        _S741 = _S739 < max_len_0;
    }
    else
    {
        _S741 = false;
    }
    if(_S741)
    {
        return _S739;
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
    float _S743 = sign_0(dot_0(- dir_8, n_8));
    float3  _S744 = emissive_0 * make_float3 ((F32_max((_S743), (0.0f))));
    bool _S745 = ((true));
    float3  _S746 = _slang_select(_S745, emissive_0,_S744);
    return _S746;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_2, float3  geometry_n_1, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S747 = pcg(init_random_state_1);
    Random _S748 = pcg(_S747.state);
    Random _S749 = pcg(_S748.state);
    float3  _S750 = make_float3 (0.0f);
    TreeSample _S751 = TreeSample_x24init_0(_S750, _S750, 0.0f, _S749.state);
    TreeSample sample_0 = _S751;
    float3  _S752 = _slang_select(sided_0, _S750,smooth_n_2);
    float3  _S753 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_2;
    float pick_1 = _S747.value;
    float probability_4 = 1.0f;
    uint n_9 = 0U;
    for(;;)
    {
        uint4  _S754 = (fcptLightNode((n_9)));
        if((_S754.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S755 = (fcptLightSecond((n_9)));
        uint _S756 = n_9 + 1U;
        LightNode _S757 = (fcptLightBounds((_S756)));
        LightNode _S758 = (fcptLightBounds((_S755)));
        uint _S759 = pickChild(_S757, _S758, origin_4, _S752, &pick_1, &probability_4);
        bool _S760 = _S759 > 1U;
        if(_S760)
        {
            return sample_0;
        }
        bool _S761 = _S759 == 1U;
        uint _S762 = _slang_select(_S761, _S755,_S756);
        n_9 = _S762;
    }
    bool _S763 = n_9 == 0U;
    bool _S764;
    if(_S763)
    {
        LightNode _S765 = (fcptLightBounds((0U)));
        float _S766 = importance(_S765, origin_4, _S752);
        _S764 = !(_S766 > 0.0f);
    }
    else
    {
        _S764 = false;
    }
    if(_S764)
    {
        return sample_0;
    }
    uint4  _S767 = (fcptLightNode((n_9)));
    FKHit _S768 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    bool _S769 = (_S767.x) == 2U;
    float3  emitter_point_0;
    float3  lift_n_0;
    float3  shadow_1;
    FKHit emitter_0;
    if(_S769)
    {
        FKLight _S770 = (fcptLight((_S767.y)));
        if(sided_0)
        {
            float _S771 = sign_0(dot_0(geometry_n_1, _S770.position - origin_4));
            float3  lift_n_1 = smooth_n_2 * make_float3 (_S771);
            float3  _S772 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            emitter_point_0 = _S772;
            lift_n_0 = lift_n_1;
        }
        else
        {
            emitter_point_0 = _S753;
            lift_n_0 = smooth_n_2;
        }
        bool _S773 = (_S770.variance) == 0.0f;
        if(_S773)
        {
            float3  _S774 = _S770.position - emitter_point_0;
            float3  _S775 = ((((_S774)) * make_float3(rnorm3df(((_S774)).x, ((_S774)).y, ((_S774)).z))));
            (&sample_0)->dir = _S775;
            float3  _S776 = _S770.color * make_float3 (_S770.intensity) / make_float3 (dot_0(_S774, _S774) * probability_4);
            (&sample_0)->radiance = _S776;
            shadow_1 = _S774;
        }
        else
        {
            float3  _S777 = sampleSphere(_S770.position, _S770.variance, emitter_point_0, _S748.value, _S749.value);
            (&sample_0)->dir = _S777;
            float _S778 = sphereDensity(_S770.position, _S770.variance, emitter_point_0);
            float _S779 = probability_4 * _S778;
            (&sample_0)->density = _S779;
            float3  _S780 = pointLightRadiance(_S770.color, _S770.intensity, _S770.variance);
            float3  _S781 = _S780 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S781;
            FKRay _S782 = Ray_x24init_0(emitter_point_0, (&sample_0)->dir);
            float _S783 = raySphere_0(_S770.position, _S770.variance, &_S782, 4.294967296e+09f);
            float3  _S784 = (&sample_0)->dir * make_float3 (_S783);
            shadow_1 = _S784;
        }
        emitter_0 = _S768;
        emitter_point_0 = _S750;
    }
    else
    {
        uint _S785 = _S767.y;
        uint _S786 = (fcptTriangleOffset((_S785)));
        uint _S787 = _S786 + _S767.z;
        Matrix<float, 3, 3>  _S788 = (fcptWorldTriangle((_S785), (_S787)));
        float _S789 = (F32_sqrt((_S748.value)));
        float2  _S790 = make_float2 (_S789 * (1.0f - _S749.value), _S789 * _S749.value);
        float3  _S791 = mul_0(make_float3 (1.0f - _S789, _S790.x, _S790.y), _S788);
        if(sided_0)
        {
            float _S792 = sign_0(dot_0(geometry_n_1, _S791 - origin_4));
            float3  lift_n_2 = smooth_n_2 * make_float3 (_S792);
            float3  _S793 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            emitter_point_0 = _S793;
            lift_n_0 = lift_n_2;
        }
        else
        {
            bool _S794 = !((dot_0(smooth_n_2, _S791 - origin_4)) > 0.0f);
            if(_S794)
            {
                return sample_0;
            }
            emitter_point_0 = _S753;
            lift_n_0 = smooth_n_2;
        }
        FKHit emitter_1 = Hit_x24init_0(_S790, _S785, _S787, 0U, 0.0f);
        float3  _S795 = _S791 - emitter_point_0;
        float3  _S796 = ((((_S795)) * make_float3(rnorm3df(((_S795)).x, ((_S795)).y, ((_S795)).z))));
        (&sample_0)->dir = _S796;
        float _S797 = solidAngle(probability_4, cross_0(_S788.rows[int(1)] - _S788.rows[int(0)], _S788.rows[int(2)] - _S788.rows[int(0)]), _S795);
        (&sample_0)->density = _S797;
        bool _S798 = (fcptShadowFirst());
        bool _S799 = !_S798;
        if(_S799)
        {
            FKSurface _S800 = (fcptLightSurfaceAt((emitter_1), (_S791), (_S749.state), ((&sample_0)->dir), (context_3->depth), (length_0(_S791 - origin_4))));
            (&sample_0)->random_state = _S800.random_state;
            float3  _S801 = emitted_0(_S800.material.emissive, (&sample_0)->dir, _S800.smooth_n);
            float3  _S802 = _slang_select(_S800.skip, _S750,_S801);
            float3  _S803 = _S802 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S803;
        }
        shadow_1 = _S795;
        emitter_0 = emitter_1;
        emitter_point_0 = _S791;
    }
    FKHit _S804 = emitter_0;
    float3  _S805 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, _S749.state, &_S804);
    bool _S806 = (fcptShadowFirst());
    if(_S806)
    {
        _S764 = (emitter_0.instance_index) != 4294967295U;
    }
    else
    {
        _S764 = false;
    }
    if(_S764)
    {
        _S764 = !all_1(_S805 == _S750);
    }
    else
    {
        _S764 = false;
    }
    if(_S764)
    {
        FKSurface _S807 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (_S749.state), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S807.random_state;
        float3  _S808 = emitted_0(_S807.material.emissive, (&sample_0)->dir, _S807.smooth_n);
        float3  _S809 = _slang_select(_S807.skip, _S750,_S808);
        float3  _S810 = _S809 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S810;
    }
    float3  _S811 = (&sample_0)->radiance * _S805;
    bool _S812 = all_1(_S805 == _S750);
    float3  _S813 = _slang_select(_S812, _S750,_S811);
    (&sample_0)->radiance = _S813;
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
    float _S814 = 1.0f / (1.0f + b_2 / a_8 * (b_2 / a_8));
    bool _S815 = b_2 > 0.0f;
    float _S816 = _slang_select(_S815, _S814,1.0f);
    return _S816;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_1, float3  light_point_1)
{
    bool _S817 = vertex_0->none;
    if(_S817)
    {
        return 1.0f;
    }
    uint _S818 = (fcptLightSlot((*hit_1)));
    float _S819 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S818, light_point_1);
    float _S820 = powerHeuristic(vertex_0->pdf, _S819);
    return _S820;
}

static __device__ float3  environment_0(float3  dir_9, uint depth_0, uint lobe_0)
{
    uint2  _S821 = (fcptEnvironmentMapSize());
    bool _S822 = all_0(_S821 > make_uint2 (1U));
    if(_S822)
    {
        float3  _S823 = (fcptEnvMapSample((dir_9), (depth_0), (lobe_0)));
        return _S823;
    }
    float3  _S824 = (fcptAmbient());
    return _S824;
}

static __device__ bool environmentMapped_0()
{
    uint2  _S825 = (fcptEnvironmentCdfSize());
    bool _S826 = !all_0(_S825 > make_uint2 (1U));
    if(_S826)
    {
        return false;
    }
    uint2  _S827 = (fcptEnvironmentMapSize());
    return all_0(_S827 > make_uint2 (1U));
}

static __device__ float escapeWeight_0(float pdf_2, float3  dir_10)
{
    bool _S828 = pdf_2 <= 0.0f;
    bool _S829;
    if(_S828)
    {
        _S829 = true;
    }
    else
    {
        bool _S830 = environmentMapped_0();
        _S829 = !_S830;
    }
    if(_S829)
    {
        return 1.0f;
    }
    float _S831 = environmentPdf_0(dir_10);
    return pdf_2 / (pdf_2 + _S831);
}

static __device__ void restir_duplicates_0(uint3  global_invocation_id_1, uint3  local_invocation_id_0, uint local_invocation_index_3)
{
    uint2  _S832 = uint2 {global_invocation_id_1.x, global_invocation_id_1.y};
    int2  _S833 = make_int2 ((int)_S832.x, (int)_S832.y);
    uint _S834 = previousSeed_0(_S833);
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
            uint _S835 = previousSeed_0(_S833 + make_int2 (x_17, y_5));
            bool _S836 = _S835 == _S834;
            uint _S837 = _slang_select(_S836, 1U,0U);
            uint count_3 = count_2 + _S837;
            int x_18 = x_17 + int(1);
            x_17 = x_18;
            count_2 = count_3;
        }
        int y_6 = y_5 + int(1);
        y_5 = y_6;
    }
    float _S838 = float(count_2 - 1U) / 288.0f;
    bool _S839 = _S834 != 0U;
    float _S840 = _slang_select(_S839, _S838,0.0f);
    fcptStoreDuplication((_S833), (make_uint4 ((F32_asuint((_S840))), 0U, 0U, 0U)));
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
    float _S841 = rgb_to_greyscale(abs_0(f_5));
    return _S841;
}

__device__ uint stream(uint seed_3, uint index_0)
{
    uint _S842 = hash(index_0);
    uint _S843 = hash(seed_3 ^ _S842);
    return _S843;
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
    float _S844 = resamplingTarget(weight_0);
    bool _S845 = _S844 > 0.0f;
    bool _S846;
    if(_S845)
    {
        _S846 = _S844 < 3.00000000549775576e+38f;
    }
    else
    {
        _S846 = false;
    }
    bool _S847 = !_S846;
    if(_S847)
    {
        return;
    }
    bool _S848 = sel_2->sums;
    if(_S848)
    {
        float3  _S849 = sel_2->color + weight_0;
        sel_2->color = _S849;
        return;
    }
    float _S850 = sel_2->w_sum + _S844;
    sel_2->w_sum = _S850;
    float3  _S851 = sel_2->color + weight_0;
    sel_2->color = _S851;
    Random _S852 = pcg(sel_2->random_state);
    sel_2->random_state = _S852.state;
    bool _S853 = (_S852.value * sel_2->w_sum) <= _S844;
    if(_S853)
    {
        sel_2->r = candidate_0;
    }
    return;
}

__device__ void offerShifted(Selection * sel_3, Reservoir r_3, Shift shifted_0, float mis_0)
{
    Reservoir candidate_1 = r_3;
    float3  _S854 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_1)->f = _S854;
    float _S855 = r_3.jac * shifted_0.jac;
    (&candidate_1)->jac = _S855;
    offer(sel_3, candidate_1, make_float3 (mis_0) * shifted_0.f * make_float3 (r_3.w));
    return;
}

__device__ Reservoir finalize(Selection sel_4, float c_1)
{
    Reservoir r_4 = sel_4.r;
    float _S856 = resamplingTarget((&r_4)->f);
    float _S857 = sel_4.w_sum / _S856;
    bool _S858 = _S856 > 0.0f;
    float _S859 = _slang_select(_S858, _S857,0.0f);
    (&r_4)->w = _S859;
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
    uint2  _S860 = uint2 {global_invocation_id_2.x, global_invocation_id_2.y};
    int2  _S861 = make_int2 ((int)_S860.x, (int)_S860.y);
    float3  _S862 = make_float3 (0.0f);
    FKHit _S863 = Hit_x24init_0(make_float2 (0.0f), 0U, 0U, 0U, 0.0f);
    Domain _S864 = Domain_x24init_0(_S862, _S862, &_S863, 0.0f, 0.0f);
    Domain dom_4 = _S864;
    bool _S865 = (fcptCurrentDomain((_S861), (&dom_4)));
    bool _S866 = !_S865;
    if(_S866)
    {
        Reservoir _S867 = (Reservoir{});
        fcptStoreReservoirPrevious((_S861), (_S867), ((&dom_4)->hit));
        return;
    }
    Reservoir _S868 = (fcptLoadReservoirTemporal((_S861)));
    uint t_15 = 0U;
    float count_4 = 0.0f;
    float c_sum_0 = _S868.c;
    for(;;)
    {
        uint _S869 = (fcptRestirNeighbours());
        if(t_15 < _S869)
        {
        }
        else
        {
            break;
        }
        int2  _S870 = partner_0(_S861, t_15);
        Domain neighbor_0 = _S864;
        bool _S871 = (fcptCurrentDomain((_S870), (&neighbor_0)));
        if(_S871)
        {
            float count_5 = count_4 + 1.0f;
            uint4  _S872 = (fcptReservoirTemporal((_S870), (0U)));
            float c_sum_1 = c_sum_0 + (U32_asfloat((_S872.w)));
            count_4 = count_5;
            c_sum_0 = c_sum_1;
        }
        uint t_16 = t_15 + 1U;
        t_15 = t_16;
    }
    float _S873 = _S868.c / (F32_max((count_4), (1.0f)));
    float _S874 = resamplingTarget(_S868.f);
    bool _S875 = count_4 == 0.0f;
    float _S876 = _slang_select(_S875, 1.0f,0.0f);
    Selection _S877 = (Selection{});
    Selection sel_5 = _S877;
    uint _S878 = (fcptFrame());
    uint _S879 = hash(_S878);
    uint _S880 = global_invocation_id_2.x;
    uint2  _S881 = (fcptRenderSize());
    uint _S882 = stream(_S879, _S880 + _S881.x * global_invocation_id_2.y);
    uint _S883 = stream(_S882, 195U);
    (&sel_5)->random_state = _S883;
    t_15 = 0U;
    float canonical_mis_0 = _S876;
    for(;;)
    {
        uint _S884 = (fcptRestirNeighbours());
        if(t_15 < _S884)
        {
        }
        else
        {
            break;
        }
        int2  _S885 = partner_0(_S861, t_15);
        Domain neighbor_dom_0 = _S864;
        bool _S886 = (fcptCurrentDomain((_S885), (&neighbor_dom_0)));
        if(_S886)
        {
            Reservoir _S887 = (fcptLoadReservoirTemporal((_S885)));
            uint4  _S888 = (fcptShiftData((_S885), (t_15)));
            float4  _S889 = asfloat_0(_S888);
            uint4  _S890 = (fcptShiftData((_S861), (t_15)));
            float4  _S891 = asfloat_0(_S890);
            float _S892 = (_S887.c + _S873) / c_sum_0;
            bool _S893 = _S874 > 0.0f;
            float canonical_mis_1;
            if(_S893)
            {
                float _S894 = _S892 * _S873 * _S874;
                float _S895 = _S873 * _S874;
                float _S896 = resamplingTarget(float3 {_S891.x, _S891.y, _S891.z});
                float canonical_mis_2 = canonical_mis_0 + _S894 / (_S895 + _S887.c * _S896);
                canonical_mis_1 = canonical_mis_2;
            }
            else
            {
                canonical_mis_1 = canonical_mis_0;
            }
            float _S897 = resamplingTarget(_S887.f);
            float3  _S898 = float3 {_S889.x, _S889.y, _S889.z};
            Shift _S899 = Shift_x24init_0(_S898, _S889.w);
            float _S900 = _S892 * _S887.c * _S897;
            float _S901 = _S887.c * _S897;
            float _S902 = resamplingTarget(_S898);
            offerShifted(&sel_5, _S887, _S899, _S900 / (_S901 + _S873 * _S902));
            canonical_mis_0 = canonical_mis_1;
        }
        uint t_17 = t_15 + 1U;
        t_15 = t_17;
    }
    offerShifted(&sel_5, _S868, Shift_x24init_0(_S868.f, 1.0f), canonical_mis_0);
    Reservoir _S903 = finalize(sel_5, c_sum_0);
    fcptStoreReservoirPrevious((_S861), (_S903), ((&dom_4)->hit));
    fcptStorePreviousLayer((_S861), (5U), (make_uint4 (asuint_0((&(&dom_4)->hit)->uv).x, asuint_0((&(&dom_4)->hit)->uv).y, 0U, 0U)));
    fcptAddColor((_S861), (make_float4 ((&sel_5)->color.x, (&sel_5)->color.y, (&sel_5)->color.z, 0.0f)));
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
    uint _S904 = queuedShift_0(workgroup_id_1, local_invocation_index_4);
    bool _S905 = _S904 != 4294967295U;
    if(_S905)
    {
        uint2  _S906 = make_uint2 (_S904, _S904 >> 14U) & make_uint2 (16383U);
        int2  _S907 = make_int2 ((int)_S906.x, (int)_S906.y);
        ShiftJob _S908 = (ShiftJob{});
        ShiftJob shift_job_0 = _S908;
        Shift _S909 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
        uint _S910 = _S904 >> 28U;
        bool _S911 = spatialJob_0(_S907, _S910, &shift_job_0, true);
        Shift shifted_1;
        if(_S911)
        {
            Domain _S912 = (&shift_job_0)->dom;
            Reservoir _S913 = (&shift_job_0)->r;
            Shift _S914 = passShift_0(&_S912, &_S913);
            shifted_1 = _S914;
        }
        else
        {
            shifted_1 = _S909;
        }
        fcptStoreShiftData((_S907), (_S910), (make_uint4 (asuint_1(shifted_1.f).x, asuint_1(shifted_1.f).y, asuint_1(shifted_1.f).z, (F32_asuint((shifted_1.jac))))));
    }
    return;
}

static __device__ void restir_prepass_0(uint3  global_invocation_id_3, uint local_invocation_index_5)
{
    uint2  _S915 = uint2 {global_invocation_id_3.x, global_invocation_id_3.y};
    int2  _S916 = make_int2 ((int)_S915.x, (int)_S915.y);
    FixedArray<uint, 3>  _S917;
    spatialBins_0(_S916, &_S917);
    FixedArray<uint, 3>  _S918 = _S917;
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
        bool _S919 = (_S918[t_18]) == 40U;
        if(_S919)
        {
            fcptStoreShiftData((_S916), (t_18), (make_uint4 (0U)));
        }
        uint t_19 = t_18 + 1U;
        t_18 = t_19;
    }
    FixedArray<uint, 3>  _S920 = _S918;
    queueShifts_0(_S916, &_S920, global_invocation_id_3, local_invocation_index_5);
    return;
}

static __device__ void restir_count_0(uint3  global_invocation_id_4, uint local_invocation_index_6)
{
    uint2  _S921 = uint2 {global_invocation_id_4.x, global_invocation_id_4.y};
    int2  _S922 = make_int2 ((int)_S921.x, (int)_S921.y);
    FixedArray<uint, 3>  _S923;
    spatialBins_0(_S922, &_S923);
    FixedArray<uint, 3>  _S924 = _S923;
    countShifts_0(&_S924, local_invocation_index_6);
    return;
}

static __device__ void restir_temporal_shift_0(uint3  workgroup_id_2, uint local_invocation_index_7)
{
    uint _S925 = queuedShift_0(workgroup_id_2, local_invocation_index_7);
    bool _S926 = _S925 != 4294967295U;
    if(_S926)
    {
        uint2  _S927 = make_uint2 (_S925, _S925 >> 14U) & make_uint2 (16383U);
        int2  _S928 = make_int2 ((int)_S927.x, (int)_S927.y);
        int2  _S929 = storedNeighbor_0(_S928);
        uint _S930 = _S925 >> 28U;
        Shift _S931 = temporalShiftAt_0(_S928, _S929, _S930);
        fcptStoreTemporalShift((_S928), (_S930), (make_uint4 (asuint_1(_S931.f).x, asuint_1(_S931.f).y, asuint_1(_S931.f).z, (F32_asuint((_S931.jac))))));
    }
    return;
}

static __device__ void restir_temporal_prepass_0(uint3  global_invocation_id_5, uint local_invocation_index_8)
{
    uint2  _S932 = uint2 {global_invocation_id_5.x, global_invocation_id_5.y};
    int2  _S933 = make_int2 ((int)_S932.x, (int)_S932.y);
    FixedArray<uint, 3>  _S934;
    temporalBins_0(_S933, &_S934);
    FixedArray<uint, 3>  _S935 = _S934;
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
        bool _S936 = (_S935[t_20]) == 40U;
        if(_S936)
        {
            fcptStoreTemporalShift((_S933), (t_20), (make_uint4 (0U)));
        }
        uint t_21 = t_20 + 1U;
        t_20 = t_21;
    }
    FixedArray<uint, 3>  _S937 = _S935;
    queueShifts_0(_S933, &_S937, global_invocation_id_5, local_invocation_index_8);
    return;
}

static __device__ void restir_temporal_count_0(uint3  global_invocation_id_6, uint local_invocation_index_9)
{
    uint2  _S938 = uint2 {global_invocation_id_6.x, global_invocation_id_6.y};
    int2  _S939 = make_int2 ((int)_S938.x, (int)_S938.y);
    bool _S940 = (fcptSceneUnchanged());
    bool _S941 = !_S940;
    bool _S942;
    if(_S941)
    {
        uint2  _S943 = (fcptRenderSize());
        int2  _S944 = make_int2 ((int)_S943.x, (int)_S943.y);
        _S942 = all_0(_S939 < _S944);
    }
    else
    {
        _S942 = false;
    }
    if(_S942)
    {
        Reservoir _S945 = (fcptLoadReservoirInitial((_S939)));
        int2  _S946 = sampleNeighbor_0(_S939, _S945.seed);
        fcptStoreTemporalNeighbor((_S939), (_S946));
    }
    FixedArray<uint, 3>  _S947;
    temporalBins_0(_S939, &_S947);
    FixedArray<uint, 3>  _S948 = _S947;
    countShifts_0(&_S948, local_invocation_index_9);
    return;
}

static __device__ float interpolate_0(float a_9, float b_3, float t_22)
{
    return a_9 + (b_3 - a_9) * t_22;
}

static __device__ void restir_temporal_0(uint3  global_invocation_id_7)
{
    uint2  _S949 = uint2 {global_invocation_id_7.x, global_invocation_id_7.y};
    int2  _S950 = make_int2 ((int)_S949.x, (int)_S949.y);
    float3  _S951 = make_float3 (0.0f);
    FKHit _S952 = Hit_x24init_0(make_float2 (0.0f), 0U, 0U, 0U, 0.0f);
    Domain _S953 = Domain_x24init_0(_S951, _S951, &_S952, 0.0f, 0.0f);
    Domain dom_5 = _S953;
    bool _S954 = (fcptCurrentDomain((_S950), (&dom_5)));
    bool _S955 = !_S954;
    if(_S955)
    {
        Reservoir _S956 = (Reservoir{});
        fcptStoreReservoirTemporal((_S950), (_S956), ((&dom_5)->hit));
        return;
    }
    Reservoir _S957 = (fcptLoadReservoirInitial((_S950)));
    bool _S958 = (fcptTemporalQueued());
    bool _S959 = (fcptSceneUnchanged());
    bool _S960;
    if(_S959)
    {
        _S960 = true;
    }
    else
    {
        _S960 = !_S958;
    }
    int2  _S961;
    if(_S960)
    {
        int2  _S962 = sampleNeighbor_0(_S950, _S957.seed);
        _S961 = _S962;
    }
    else
    {
        int2  _S963 = storedNeighbor_0(_S950);
        _S961 = _S963;
    }
    bool _S964 = (_S961.x) >= int(0);
    Reservoir r_5;
    if(_S964)
    {
        Reservoir _S965 = (fcptLoadReservoirPrevious((_S961)));
        uint4  _S966 = (fcptDuplication((_S961)));
        float _S967 = (U32_asfloat((_S966.x)));
        uint _S968 = (fcptRestirDecorrelation());
        bool _S969 = _S968 == 1U;
        float _S970 = _slang_select(_S969, _S967,0.0f);
        float _S971 = interpolate_0(20.0f, 1.0f, (F32_pow((_S970), (0.10000000149011612f))));
        float _S972 = (F32_min((_S965.c), (_S971)));
        bool _S973 = (fcptSceneUnchanged());
        float4  _S974 = make_float4 (_S965.f.x, _S965.f.y, _S965.f.z, 1.0f);
        bool _S975 = !_S973;
        if(_S975)
        {
            _S960 = _S958;
        }
        else
        {
            _S960 = false;
        }
        float4  to_current_0;
        if(_S960)
        {
            uint4  _S976 = (fcptTemporalShift((_S950), (0U)));
            float4  _S977 = asfloat_0(_S976);
            to_current_0 = _S977;
        }
        else
        {
            if(_S975)
            {
                Shift _S978 = temporalShiftAt_0(_S950, _S961, 0U);
                float4  _S979 = make_float4 (_S978.f.x, _S978.f.y, _S978.f.z, _S978.jac);
                to_current_0 = _S979;
            }
            else
            {
                to_current_0 = _S974;
            }
        }
        Domain own_1 = _S953;
        if(_S973)
        {
            _S960 = true;
        }
        else
        {
            bool _S980 = (fcptPreviousScenes());
            bool _S981 = !_S980;
            if(_S981)
            {
                _S960 = (_S957.w) > 0.0f;
            }
            else
            {
                _S960 = false;
            }
            if(_S960)
            {
                bool _S982 = (fcptStoredDomainInitial((_S950), (_S957.seed), (&own_1)));
                _S960 = _S982;
            }
            else
            {
                _S960 = false;
            }
            if(_S960)
            {
                Domain _S983 = (fcptPreviousDomain((_S961), (_S957.seed)));
                Domain _S984 = _S983;
                Domain _S985 = own_1;
                bool _S986 = sameDomain_0(&_S984, &_S985);
                _S960 = _S986;
            }
            else
            {
                _S960 = false;
            }
        }
        float4  _S987 = make_float4 (_S957.f.x, _S957.f.y, _S957.f.z, 1.0f);
        bool _S988 = !_S960;
        if(_S988)
        {
            _S960 = _S958;
        }
        else
        {
            _S960 = false;
        }
        float4  to_previous_0;
        if(_S960)
        {
            uint4  _S989 = (fcptTemporalShift((_S950), (1U)));
            float4  _S990 = asfloat_0(_S989);
            to_previous_0 = _S990;
        }
        else
        {
            if(_S988)
            {
                Shift _S991 = temporalShiftAt_0(_S950, _S961, 1U);
                float4  _S992 = make_float4 (_S991.f.x, _S991.f.y, _S991.f.z, _S991.jac);
                to_previous_0 = _S992;
            }
            else
            {
                to_previous_0 = _S987;
            }
        }
        float _S993 = resamplingTarget(_S957.f);
        float _S994 = resamplingTarget(_S965.f);
        Selection _S995 = (Selection{});
        Selection sel_6 = _S995;
        uint _S996 = (fcptFrame());
        uint _S997 = hash(_S996);
        uint _S998 = global_invocation_id_7.x;
        uint2  _S999 = (fcptRenderSize());
        uint _S1000 = stream(_S997, _S998 + _S999.x * global_invocation_id_7.y);
        uint _S1001 = stream(_S1000, 194U);
        (&sel_6)->random_state = _S1001;
        float _S1002 = _S957.c * _S993;
        float4  _S1003 = to_previous_0;
        float _S1004 = resamplingTarget(float3 {_S1003.x, _S1003.y, _S1003.z});
        float _S1005 = _S1002 / (_S1002 + _S972 * _S1004);
        float _S1006 = _S972 * _S994;
        float4  _S1007 = to_current_0;
        float3  _S1008 = float3 {_S1007.x, _S1007.y, _S1007.z};
        float _S1009 = resamplingTarget(_S1008);
        float _S1010 = _S1006 / (_S1006 + _S957.c * _S1009);
        float2  _S1011 = make_float2 (_S1005, _S1010);
        offerShifted(&sel_6, _S957, Shift_x24init_0(_S957.f, 1.0f), _S1005);
        offerShifted(&sel_6, _S965, Shift_x24init_0(_S1008, to_current_0.w), _S1010);
        Reservoir _S1012 = finalize(sel_6, _S957.c + _S972);
        r_5 = _S1012;
    }
    else
    {
        r_5 = _S957;
    }
    fcptStoreReservoirTemporal((_S950), (r_5), ((&dom_5)->hit));
    return;
}

static __device__ void restir_initial_0(uint3  global_invocation_id_8)
{
    uint2  _S1013 = uint2 {global_invocation_id_8.x, global_invocation_id_8.y};
    int2  _S1014 = make_int2 ((int)_S1013.x, (int)_S1013.y);
    float3  _S1015 = make_float3 (0.0f);
    float2  _S1016 = make_float2 (0.0f);
    FKHit _S1017 = Hit_x24init_0(_S1016, 0U, 0U, 0U, 0.0f);
    Domain _S1018 = Domain_x24init_0(_S1015, _S1015, &_S1017, 0.0f, 0.0f);
    Domain dom_6 = _S1018;
    bool _S1019 = (fcptCurrentDomain((_S1014), (&dom_6)));
    bool _S1020 = !_S1019;
    if(_S1020)
    {
        Reservoir _S1021 = (Reservoir{});
        fcptStoreReservoirInitial((_S1014), (_S1021), ((&dom_6)->hit));
        return;
    }
    uint _S1022 = (fcptFrame());
    uint _S1023 = hash(_S1022);
    uint _S1024 = global_invocation_id_8.x;
    uint2  _S1025 = (fcptRenderSize());
    uint _S1026 = stream(_S1023, _S1024 + _S1025.x * global_invocation_id_8.y);
    Selection _S1027 = (Selection{});
    Selection initial_0 = _S1027;
    uint _S1028 = stream(_S1026, 193U);
    (&initial_0)->random_state = _S1028;
    bool _S1029 = (fcptRestirUsed());
    bool _S1030 = !_S1029;
    (&initial_0)->sums = _S1030;
    uint _S1031 = stream(_S1026, 0U);
    (&(&initial_0)->r)->seed = _S1031;
    FKHit _S1032 = Hit_x24init_0(_S1016, 4294967295U, 0U, 0U, 0.0f);
    uint _S1033 = (fcptSamples());
    float _S1034 = 1.0f / float(_S1033);
    FKHit hit_2 = _S1032;
    uint i_20 = 0U;
    float3  seen_0 = _S1015;
    for(;;)
    {
        uint _S1035 = (fcptSamples());
        if(i_20 < _S1035)
        {
        }
        else
        {
            break;
        }
        Reservoir _S1036 = (Reservoir{});
        Reservoir r_6 = _S1036;
        uint _S1037 = stream(_S1026, i_20);
        (&r_6)->seed = _S1037;
        Domain path_0 = _S1018;
        bool _S1038 = (fcptStoredDomainInitial((_S1014), ((&r_6)->seed), (&path_0)));
        bool _S1039 = !_S1038;
        if(_S1039)
        {
            float3  _S1040 = (fcptMissed((_S1014), (path_0), (_S1034)));
            float3  seen_1 = seen_0 + _S1040;
            seen_0 = seen_1;
            uint i_21 = i_20 + 1U;
            i_20 = i_21;
            continue;
        }
        Domain _S1041 = path_0;
        Reservoir _S1042 = r_6;
        Shift _S1043 = passWalk_0(&_S1041, &_S1042, false, _S1034, &initial_0);
        bool _S1044 = ((&(&initial_0)->r)->seed) == ((&r_6)->seed);
        FKHit hit_3;
        if(_S1044)
        {
            FKHit _S1045 = (&path_0)->hit;
            hit_3 = _S1045;
        }
        else
        {
            hit_3 = hit_2;
        }
        hit_2 = hit_3;
        uint i_21 = i_20 + 1U;
        i_20 = i_21;
    }
    uint _S1046 = (fcptSamples());
    float3  seen_2 = seen_0 + (&initial_0)->glow / make_float3 (float(_S1046));
    float3  _S1047 = seen_2 + (&initial_0)->color;
    bool _S1048 = (&initial_0)->sums;
    float3  _S1049 = _slang_select(_S1048, _S1047,seen_2);
    fcptAddColor((_S1014), (make_float4 (_S1049.x, _S1049.y, _S1049.z, 1.0f)));
    Reservoir _S1050 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S1014), (_S1050), (hit_2));
    return;
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_3, float3  origin_5, float3  smooth_n_3, float3  start_6)
{
    NEEVertex _S1051;
    (&_S1051)->none = none_0;
    (&_S1051)->pdf = pdf_3;
    (&_S1051)->origin = origin_5;
    (&_S1051)->smooth_n = smooth_n_3;
    (&_S1051)->start = start_6;
    return _S1051;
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
    Vertex _S1052;
    (&_S1052)->rough = rough_0;
    (&_S1052)->lobe = lobe_1;
    (&_S1052)->pdf = pdf_4;
    (&_S1052)->cos = cos_0;
    (&_S1052)->inside = inside_0;
    return _S1052;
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
    float3  _S1053 = exp_0((make_float3 (sigma_0) - extinction_0) * make_float3 (distance_2));
    float3  _S1054 = scatter_0 * _S1053 / make_float3 (sigma_0);
    float3  _S1055 = _slang_select(scatters_0, _S1054,_S1053);
    return _S1055;
}

static __device__ uint arrivalLobe_0(uint b_4, uint prev_lobe_0)
{
    bool _S1056 = b_4 > 0U;
    uint _S1057 = _slang_select(_S1056, prev_lobe_0,3U);
    return _S1057;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_0, uint depth_1, uint lobe_2, bool surface_5, float length_2, float width_1, FKHit * own_2, bool fiber_0)
{
    ShadowContext _S1058;
    (&_S1058)->extinction_behind = extinction_behind_0;
    (&_S1058)->extinction_front = extinction_front_0;
    (&_S1058)->fillings = fillings_0;
    (&_S1058)->side = side_0;
    (&_S1058)->depth = depth_1;
    (&_S1058)->lobe = lobe_2;
    (&_S1058)->surface = surface_5;
    (&_S1058)->length = length_2;
    (&_S1058)->width = width_1;
    (&_S1058)->own = *own_2;
    (&_S1058)->fiber = fiber_0;
    return _S1058;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1059 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1059)
    {
        return 0.07957746833562851f;
    }
    float _S1060 = g_0 * g_0;
    return (1.0f - _S1060) * 0.25f * 0.31830987334251404f / (F32_pow((1.0f + _S1060 - 2.0f * g_0 * mu_0), (1.5f)));
}

__device__ float3  safeDivide(float3  a_10, float3  b_5)
{
    float3  _S1061 = a_10 / b_5;
    float3  _S1062 = make_float3 (0.0f);
    bool3  _S1063 = b_5 == _S1062;
    float3  _S1064 = _slang_select(_S1063, _S1062,_S1061);
    return _S1064;
}

static __device__ uint insertBits_0(uint e_2, uint newbits_0, uint offset_1, uint count_6)
{
    uint _S1065 = (1U << count_6) - 1U;
    return (e_2 & (~(_S1065 << offset_1))) | ((newbits_0 & _S1065) << offset_1);
}

__device__ Reservoir withEnd(Reservoir r_7, uint end_type_0, uint end_0, float3  f_6)
{
    Reservoir candidate_2 = r_7;
    uint _S1066 = insertBits_0(r_7.path, end_0, 0U, 5U);
    uint _S1067 = insertBits_0(_S1066, end_type_0, 12U, 3U);
    (&candidate_2)->path = _S1067;
    (&candidate_2)->f = f_6;
    return candidate_2;
}

__device__ float survivalProbability(float3  throughput_0, float density_1)
{
    return (F32_min(((F32_max(((F32_max((throughput_0.x), ((F32_max((throughput_0.y), (throughput_0.z)))))) / density_1), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_9)
{
    Random _S1068 = pcg(random_state_9);
    Random _S1069 = pcg(_S1068.state);
    float _S1070 = 1.0f - 2.0f * _S1068.value;
    float _S1071 = (F32_sqrt(((F32_max((1.0f - _S1070 * _S1070), (0.0f))))));
    float _S1072 = 6.28318548202514648f * _S1069.value;
    return make_float3 (_S1071 * (F32_cos((_S1072))), _S1071 * (F32_sin((_S1072))), _S1070);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_11, uint random_state_10, float * pdf_5)
{
    bool _S1073 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1073)
    {
        *pdf_5 = 0.07957746833562851f;
        float3  _S1074 = isotropic_0(random_state_10);
        return _S1074;
    }
    Random _S1075 = pcg(random_state_10);
    Random _S1076 = pcg(_S1075.state);
    float _S1077 = g_1 * g_1;
    float _S1078 = 2.0f * g_1;
    float _S1079 = (1.0f - _S1077) / (1.0f - g_1 + _S1078 * _S1075.value);
    float _S1080 = clamp_1((1.0f + _S1077 - _S1079 * _S1079) / _S1078, -1.0f, 1.0f);
    float _S1081 = (F32_sqrt(((F32_max((1.0f - _S1080 * _S1080), (0.0f))))));
    float _S1082 = 6.28318548202514648f * _S1076.value;
    float _S1083 = phaseHG_0(g_1, _S1080);
    *pdf_5 = _S1083;
    float3  _S1084 = tangentToWorld(make_float3 (_S1081 * (F32_cos((_S1082))), _S1080, _S1081 * (F32_sin((_S1082)))), dir_11);
    float3  _S1085 = ((((_S1084)) * make_float3(rnorm3df(((_S1084)).x, ((_S1084)).y, ((_S1084)).z))));
    return _S1085;
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_0, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_1, float velvet_0, float3  toon_2, float dispersion_0)
{
    BSDFMaterial _S1086;
    (&_S1086)->albedo = albedo_1;
    (&_S1086)->emissive = emissive_1;
    (&_S1086)->roughness = roughness_0;
    (&_S1086)->metallic = metallic_0;
    (&_S1086)->transmission = transmission_0;
    (&_S1086)->ior = ior_0;
    (&_S1086)->absorption = absorption_0;
    (&_S1086)->specular_tint = specular_tint_0;
    (&_S1086)->specular_level = specular_level_0;
    (&_S1086)->translucent = translucent_0;
    (&_S1086)->sheen = sheen_2;
    (&_S1086)->sheen_roughness = sheen_roughness_0;
    (&_S1086)->anisotropy = anisotropy_0;
    (&_S1086)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1086)->tangent = tangent_1;
    (&_S1086)->velvet = velvet_0;
    (&_S1086)->toon = toon_2;
    (&_S1086)->dispersion = dispersion_0;
    return _S1086;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1087;
    (&_S1087)->scatter = scatter_1;
    (&_S1087)->extinction = extinction_1;
    (&_S1087)->g = g_2;
    return _S1087;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_4, float3  geometry_n_2, float geometry_offset_2, BSDFMaterial * material_10, bool skip_0, uint random_state_11, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0)
{
    FKSurface _S1088;
    (&_S1088)->smooth_n = smooth_n_4;
    (&_S1088)->geometry_n = geometry_n_2;
    (&_S1088)->geometry_offset = geometry_offset_2;
    (&_S1088)->material = *material_10;
    (&_S1088)->skip = skip_0;
    (&_S1088)->random_state = random_state_11;
    (&_S1088)->coverage = coverage_0;
    (&_S1088)->encloses = encloses_0;
    (&_S1088)->volume = *volume_0;
    (&_S1088)->fills = fills_0;
    (&_S1088)->hair = hair_0;
    return _S1088;
}

static __device__ FKSurface emitting_0(FKSurface * surface_6, bool top_0)
{
    FKSurface lower_0 = *surface_6;
    float3  _S1089 = (&surface_6->material)->emissive;
    float3  _S1090 = make_float3 (0.0f);
    bool _S1091 = !top_0;
    float3  _S1092 = _slang_select(_S1091, _S1090,_S1089);
    (&(&lower_0)->material)->emissive = _S1092;
    return lower_0;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_7, float u_1)
{
    float _S1093 = surface_7->coverage;
    bool _S1094 = u_1 < _S1093;
    if(_S1094)
    {
        return *surface_7;
    }
    float3  _S1095 = make_float3 (0.0f);
    float3  _S1096 = make_float3 (1.0f);
    BSDFMaterial _S1097 = Material_x24init_0(_S1095, _S1095, 0.0f, 0.0f, 0.0f, 0.0f, _S1095, _S1096, 1.0f, _S1095, _S1095, 0.5f, 0.0f, 0.0f, _S1095, 0.0f, _S1095, 0.0f);
    BSDFMaterial material_11 = _S1097;
    (&material_11)->albedo = _S1096;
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
    bool _S1098 = transmission_1 > 0.0f;
    bool _S1099;
    if(_S1098)
    {
        _S1099 = true;
    }
    else
    {
        _S1099 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1100 = _slang_select(_S1099, 1.0f,-1.0f);
    return _S1100;
}

static __device__ bool arrivesBehind_0(float3  dir_12, float3  n_10)
{
    return (dot_0(dir_12, n_10)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_8, float3  dir_13)
{
    float3  _S1101 = surface_8->geometry_n;
    float _S1102 = facingSign((&surface_8->material)->transmission, surface_8->geometry_n, dir_13);
    FKSurface faced_0 = *surface_8;
    float3  _S1103 = surface_8->smooth_n * make_float3 (_S1102);
    (&faced_0)->smooth_n = _S1103;
    float3  _S1104 = _S1101 * make_float3 (_S1102);
    (&faced_0)->geometry_n = _S1104;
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
    float3  _S1105 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_3) * log_0(_S1105));
}

__device__ bool dispersive(BSDFMaterial material_12)
{
    bool _S1106 = (material_12.dispersion) > 0.0f;
    bool _S1107;
    if(_S1106)
    {
        _S1107 = (material_12.ior) != 1.0f;
    }
    else
    {
        _S1107 = false;
    }
    return _S1107;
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
        uint _S1108 = (low_1 + high_1 + 1U) / 2U;
        bool _S1109 = (WAVELENGTH_CDF_0[_S1108]) <= u_2;
        if(_S1109)
        {
            low_1 = _S1108;
        }
        else
        {
            uint _S1110 = _S1108 - 1U;
            high_1 = _S1110;
        }
    }
    uint _S1111 = low_1;
    float _S1112 = WAVELENGTH_CDF_0[low_1 + 1U] - WAVELENGTH_CDF_0[low_1];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_1) + (u_2 - WAVELENGTH_CDF_0[_S1111]) / _S1112), _S1112 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_0)
{
    float _S1113 = clamp_1((wavelength_0 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1114 = (U32_min((uint(_S1113)), (79U)));
    uint _S1115 = 3U * _S1114;
    float3  _S1116 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1115], WAVELENGTH_WEIGHTS_0[_S1115 + 1U], WAVELENGTH_WEIGHTS_0[_S1115 + 2U]);
    float3  _S1117 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1115 + 3U], WAVELENGTH_WEIGHTS_0[_S1115 + 4U], WAVELENGTH_WEIGHTS_0[_S1115 + 5U]);
    return _S1116 + (_S1117 - _S1116) * make_float3 (_S1113 - float(_S1114));
}

__device__ float dispersedIor(float ior_1, float dispersion_1, float wavelength_1)
{
    float _S1118 = (ior_1 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    float _S1119 = _S1118 * (1.0f / (wavelength_1 * wavelength_1) - 2.89662933349609375f);
    bool _S1120 = dispersion_1 > 0.0f;
    float _S1121 = _slang_select(_S1120, _S1119,0.0f);
    return ior_1 + _S1121;
}

__device__ float2  vertexEta(BSDFMaterial material_13, float n_dot_v_0)
{
    bool _S1122 = n_dot_v_0 < 0.0f;
    float _S1123 = _slang_select(_S1122, material_13.ior,1.0f);
    float _S1124 = _slang_select(_S1122, 1.0f,material_13.ior);
    return make_float2 (_S1123, _S1124);
}

__device__ bool neeDecision(BSDFMaterial material_14, float n_dot_v_1, float eta_i_5, float eta_o_5)
{
    float _S1125 = fresnel((F32_abs((n_dot_v_1))), eta_i_5, eta_o_5);
    float3  _S1126 = mix_0(make_float3 (_S1125), material_14.albedo, material_14.metallic);
    float _S1127 = rgb_to_greyscale(_S1126);
    float _S1128 = (F32_max(((1.0f - _S1127) * (1.0f - material_14.metallic) * (1.0f - material_14.transmission)), (0.0f)));
    bool _S1129 = _S1128 > 0.03999999910593033f;
    bool _S1130;
    if(_S1129)
    {
        _S1130 = true;
    }
    else
    {
        _S1130 = (material_14.roughness) > 0.10000000149011612f;
    }
    return _S1130;
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_15)
{
    float _S1131 = rgb_to_greyscale(material_15->translucent);
    return _S1131 > 0.0f;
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
    MediumSides _S1132;
    (&_S1132)->behind = *behind_0;
    (&_S1132)->front = *front_0;
    (&_S1132)->fillings = fillings_1;
    (&_S1132)->face = face_1;
    return _S1132;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_9, FKMedium * medium_0, uint filling_0, float3  dir_14, FKMedium * outside_0)
{
    float3  _S1133 = surface_9->geometry_n;
    MediumSides _S1134 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_9->geometry_n);
    MediumSides sides_0 = _S1134;
    bool _S1135 = surface_9->encloses;
    if(_S1135)
    {
        (&sides_0)->behind = surface_9->volume;
        *&((&(&sides_0)->fillings)->x) = surface_9->fills;
        bool _S1136 = (dot_0(dir_14, _S1133)) > 0.0f;
        if(_S1136)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_10, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_15, uint depth_2, uint lobe_3, float length_3, float width_2, FKHit * own_3, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1137 = surface_10->geometry_n;
    ShadowContext _S1138 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_10->geometry_n, depth_2, lobe_3, true, length_3, width_2, own_3, fiber_1);
    bool _S1139 = surface_10->encloses;
    ShadowContext context_4;
    if(_S1139)
    {
        FKSurface faced_1 = *surface_10;
        float3  _S1140 = - _S1137;
        float3  _S1141 = _slang_select(turned_0, _S1140,_S1137);
        (&faced_1)->geometry_n = _S1141;
        FKMedium _S1142 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1143 = faced_1;
        FKMedium _S1144 = _S1142;
        MediumSides _S1145 = mediumSides_0(&_S1143, &_S1144, filling_1, dir_15, outside_1);
        ShadowContext _S1146 = ShadowContext_x24init_0(_S1145.behind.extinction, _S1145.front.extinction, _S1145.fillings, _S1137, depth_2, lobe_3, true, length_3, width_2, own_3, fiber_1);
        if(turned_0)
        {
            uint2  _S1147 = _S1145.fillings;
            ShadowContext _S1148 = ShadowContext_x24init_0(_S1145.front.extinction, _S1145.behind.extinction, uint2 {_S1147.y, _S1147.x}, _S1137, depth_2, lobe_3, true, length_3, width_2, own_3, fiber_1);
            context_4 = _S1148;
        }
        else
        {
            context_4 = _S1146;
        }
    }
    else
    {
        context_4 = _S1138;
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
    float3  _S1149 = light_2->dir;
    bool _S1150 = (dot_0(geometry_n_3, - in_dir_7) * dot_0(geometry_n_3, light_2->dir)) <= 0.0f;
    FixedArray<float3 , 5>  throughputs_1;
    FixedArray<float, 5>  pdfs_3;
    float3  _S1151 = BSDF(in_dir_7, _S1149, smooth_n_5, *material_16, eta_i_6, eta_o_6, _S1150, random_state_12, &throughputs_1, &pdfs_3);
    bool _S1152 = !competing_1;
    bool _S1153;
    if(_S1152)
    {
        _S1153 = true;
    }
    else
    {
        _S1153 = (light_2->density) == 0.0f;
    }
    if(_S1153)
    {
        return _S1151 * light_2->radiance;
    }
    float3  _S1154 = make_float3 (0.0f);
    uint i_26 = 0U;
    float3  weighted_0 = _S1154;
    for(;;)
    {
        if(i_26 < 5U)
        {
        }
        else
        {
            break;
        }
        bool _S1155 = (pdfs_3[i_26]) > 0.0f;
        if(_S1155)
        {
            float _S1156 = light_2->density;
            float _S1157 = pdfs_3[i_26] / light_2->density;
            float3  weighted_1 = weighted_0 + throughputs_1[i_26] * make_float3 (pdfs_3[i_26]) / make_float3 (_S1156 * (1.0f + _S1157 * _S1157));
            weighted_0 = weighted_1;
        }
        uint i_27 = i_26 + 1U;
        i_26 = i_27;
    }
    return weighted_0 * light_2->radiance * make_float3 (light_2->density);
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_1, uint random_state_13, bool refracted_3, uint lobe_4, float pdf_6)
{
    SampleBSDF _S1158;
    (&_S1158)->unit_direction = unit_direction_1;
    (&_S1158)->throughput = throughput_1;
    (&_S1158)->random_state = random_state_13;
    (&_S1158)->refracted = refracted_3;
    (&_S1158)->lobe = lobe_4;
    (&_S1158)->pdf = pdf_6;
    return _S1158;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_9, float3  n_i_13, float n_i_dot_v_3, BSDFMaterial material_17, Weights w_14, uint random_state_14)
{
    float3  _S1159 = make_float3 (1.0f);
    SampleBSDF _S1160 = SampleBSDF_x24init_0(_S1159, _S1159, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S1160;
    Random _S1161 = pcg(random_state_14);
    Random _S1162 = pcg(_S1161.state);
    (&sample_1)->random_state = _S1162.state;
    float _S1163 = _S1161.value;
    float _S1164 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1163 * _S1163))))));
    float _S1165 = 6.28318548202514648f * _S1162.value;
    float3  _S1166 = tangentToWorld(make_float3 (_S1164 * (F32_cos((_S1165))), _S1161.value, _S1164 * (F32_sin((_S1165)))), n_i_13);
    (&sample_1)->unit_direction = _S1166;
    (&sample_1)->lobe = 4U;
    float3  _S1167 = sheenVelvetBSDF((&sample_1)->unit_direction, v_9, n_i_13, material_17, w_14);
    (&sample_1)->throughput = _S1167;
    float _S1168 = sheenVelvetPDF(_S1161.value, n_i_dot_v_3, w_14);
    (&sample_1)->pdf = _S1168;
    return sample_1;
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1169 = (F32_sqrt((random_1_0)));
    float _S1170 = 6.28318548202514648f * random_2_0;
    float _S1171 = _S1169 * (F32_cos((_S1170)));
    float _S1172 = _S1169 * (F32_sin((_S1170)));
    float _S1173 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1171 * _S1171 - _S1172 * _S1172))))));
    return make_float3 (_S1171, _S1173, _S1172);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_3, float3  n_i_14, float n_i_dot_v_4, BSDFMaterial material_18, Weights w_15, uint random_state_15)
{
    float3  _S1174 = make_float3 (1.0f);
    SampleBSDF _S1175 = SampleBSDF_x24init_0(_S1174, _S1174, 0U, false, 0U, 0.0f);
    SampleBSDF sample_2 = _S1175;
    Random _S1176 = pcg(random_state_15);
    Random _S1177 = pcg(_S1176.state);
    (&sample_2)->random_state = _S1177.state;
    float3  _S1178 = sampleCosWeightedHemisphere(_S1176.value, _S1177.value);
    float _S1179 = translucentShare(material_18);
    bool _S1180 = u_3 < (w_15.p_diffuse * _S1179);
    float _S1181 = _S1178.y;
    float _S1182 = - _S1181;
    float _S1183 = _slang_select(_S1180, _S1182,_S1181);
    float3  _S1184 = tangentToWorld(make_float3 (_S1178.x, _S1183, _S1178.z), n_i_14);
    (&sample_2)->unit_direction = _S1184;
    (&sample_2)->refracted = _S1180;
    (&sample_2)->lobe = 0U;
    float3  _S1185 = diffuseBSDF((&sample_2)->unit_direction, n_i_14, material_18, w_15);
    (&sample_2)->throughput = _S1185;
    float _S1186 = diffusePDF(_S1183, n_i_dot_v_4, material_18, w_15);
    (&sample_2)->pdf = _S1186;
    return sample_2;
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_15, ToonProfile profile_3, Weights w_16, uint random_state_16)
{
    float3  _S1187 = make_float3 (1.0f);
    Random _S1188 = pcg(random_state_16);
    Random _S1189 = pcg(_S1188.state);
    float _S1190 = _S1188.value * profile_3.norm / 6.28318548202514648f;
    float _S1191 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1190)))), (1.0f))))));
    float _S1192 = (F32_acos((clamp_1(1.0f - _S1190, -1.0f, 1.0f))));
    float _S1193 = _slang_select(profile_3.glossy, _S1192,_S1191);
    float _S1194 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1195 = _S1193 < (profile_3.a);
    float _S1196 = _slang_select(_S1195, _S1193,_S1194);
    float t_23 = _S1196;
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
        float _S1197 = toonP(t_23, profile_3.a, profile_3.s);
        float _S1198 = _S1197 * (F32_sin((t_23)));
        float _S1199 = (F32_cos((t_23)));
        float _S1200 = _slang_select(profile_3.glossy, 1.0f,_S1199);
        float _S1201 = _S1198 * _S1200;
        float _S1202 = toonIntegral(t_23, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1203 = (_S1202 - _S1190) / _S1201;
        bool _S1204 = _S1201 > 0.0f;
        float _S1205 = _slang_select(_S1204, _S1203,0.0f);
        float _S1206 = clamp_1(t_23 - _S1205, 0.0f, profile_3.b);
        int k_1 = k_0 + int(1);
        t_23 = _S1206;
        k_0 = k_1;
    }
    float _S1207 = 6.28318548202514648f * _S1189.value;
    float _S1208 = (F32_sin((t_23)));
    float3  _S1209 = tangentToWorld(make_float3 (_S1208 * (F32_cos((_S1207))), (F32_cos((t_23))), _S1208 * (F32_sin((_S1207)))), profile_3.axis);
    float3  _S1210 = toonBSDF(_S1209, n_i_15, profile_3, w_16);
    bool _S1211 = (dot_0(n_i_15, _S1209)) < 0.0f;
    float _S1212 = toonPDF(_S1209, n_i_15, profile_3, w_16);
    return SampleBSDF_x24init_0(_S1209, _S1210, _S1189.state, _S1211, 6U, _S1212);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_3, float3  n_i_16, float alpha_8, AnisotropicFrame frame_6, BSDFMaterial material_19, Weights w_17, float pdf_h_3, float eta_i_7, float eta_o_7, uint random_state_17)
{
    float3  _S1213 = make_float3 (1.0f);
    SampleBSDF _S1214 = SampleBSDF_x24init_0(_S1213, _S1213, 0U, false, 0U, 0.0f);
    SampleBSDF sample_3 = _S1214;
    (&sample_3)->unit_direction = w_17.refracted;
    (&sample_3)->random_state = random_state_17;
    (&sample_3)->refracted = true;
    (&sample_3)->lobe = 1U;
    float3  _S1215 = refractBSDF((&sample_3)->unit_direction, n_i_16, alpha_8, frame_6, material_19, w_17);
    (&sample_3)->throughput = _S1215;
    float _S1216 = refractPDF(dot_0((&sample_3)->unit_direction, ggx_n_3), pdf_h_3, w_17, eta_i_7, eta_o_7);
    (&sample_3)->pdf = _S1216;
    return sample_3;
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_8, float3  ggx_n_4, float3  n_i_17, float alpha_9, AnisotropicFrame frame_7, Weights w_18, float pdf_h_4, uint random_state_18)
{
    float3  _S1217 = make_float3 (1.0f);
    SampleBSDF _S1218 = SampleBSDF_x24init_0(_S1217, _S1217, 0U, false, 0U, 0.0f);
    SampleBSDF sample_4 = _S1218;
    float3  _S1219 = reflect_0(in_dir_8, ggx_n_4);
    float3  _S1220 = ((((_S1219)) * make_float3(rnorm3df(((_S1219)).x, ((_S1219)).y, ((_S1219)).z))));
    (&sample_4)->unit_direction = _S1220;
    (&sample_4)->random_state = random_state_18;
    (&sample_4)->lobe = 2U;
    float3  _S1221 = reflectBSDF((&sample_4)->unit_direction, n_i_17, alpha_9, frame_7, w_18);
    (&sample_4)->throughput = _S1221;
    float _S1222 = reflectPDF(pdf_h_4, w_18);
    (&sample_4)->pdf = _S1222;
    return sample_4;
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_9, float3  n_11, BSDFMaterial material_20, float eta_i_8, float eta_o_8, uint random_init_0, float2  screen_space_0)
{
    uint random_state_19 = random_init_0;
    float3  _S1223 = negate_0(in_dir_9);
    float _S1224 = dot_0(n_11, _S1223);
    float _S1225 = sign_0(_S1224);
    float3  n_i_18 = n_11 * make_float3 (_S1225);
    float _S1226 = (F32_abs((_S1224)));
    float _S1227 = material_20.roughness;
    float _S1228 = _S1227 * _S1227;
    AnisotropicFrame _S1229 = anisotropicFrame(material_20, n_i_18);
    SheenProfile _S1230 = sheenProfile(_S1223, n_i_18, material_20);
    float3  _S1231 = sampleHalfVector(_S1223, n_i_18, _S1228, _S1229, &random_state_19);
    Weights _S1232 = lobeWeights(in_dir_9, _S1223, n_i_18, _S1231, _S1229, _S1230, material_20, eta_i_8, eta_o_8);
    Random _S1233 = pcg(random_state_19);
    random_state_19 = _S1233.state;
    bool _S1234 = (_S1233.value) < (_S1232.p_sheen_velvet);
    if(_S1234)
    {
        SampleBSDF _S1235 = sheenVelvetSample(_S1223, n_i_18, _S1226, material_20, _S1232, random_state_19);
        return _S1235;
    }
    float _S1236 = _S1233.value - _S1232.p_sheen_velvet;
    bool _S1237 = _S1236 < (_S1232.p_diffuse);
    if(_S1237)
    {
        SampleBSDF _S1238 = diffuseSample(_S1236, n_i_18, _S1226, material_20, _S1232, random_state_19);
        return _S1238;
    }
    bool _S1239 = _S1236 < (_S1232.p_diffuse + _S1232.p_toon);
    if(_S1239)
    {
        ToonProfile _S1240 = toonProfile(_S1223, n_i_18, material_20);
        SampleBSDF _S1241 = toonSample(n_i_18, _S1240, _S1232, random_state_19);
        return _S1241;
    }
    float _S1242 = vndfPDF(_S1223, _S1231, n_i_18, _S1226, _S1228, _S1229, _S1232.v_dot_h);
    bool _S1243 = (_S1236 - _S1232.p_toon) < (_S1232.p_diffuse + _S1232.p_refract);
    if(_S1243)
    {
        SampleBSDF _S1244 = refractSample(_S1231, n_i_18, _S1228, _S1229, material_20, _S1232, _S1242, eta_i_8, eta_o_8, random_state_19);
        return _S1244;
    }
    SampleBSDF _S1245 = reflectSample(in_dir_9, _S1231, n_i_18, _S1228, _S1229, _S1232, _S1242, random_state_19);
    return _S1245;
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
    bool _S1246;
    bool _S1247;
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
    int _S1248;
    Shift ended_0;
    float density_3;
    float spread_2;
    float width_4;
    float sky_pdf_1;
    float spread_3;
    float width_5;
    uint b_7;
    float3  _S1249 = make_float3 (0.0f);
    Shift _S1250 = Shift_x24init_0(_S1249, 0.0f);
    uint _S1251 = r_8->path;
    uint _S1252 = extractBits_0(r_8->path, 0U, 5U);
    uint _S1253 = extractBits_0(_S1251, 5U, 5U);
    uint _S1254 = extractBits_0(_S1251, 10U, 2U);
    uint _S1255 = extractBits_0(_S1251, 12U, 3U);
    bool passes_0;
    if(replay_1)
    {
        bool _S1256 = _S1255 >= 3U;
        uint _S1257 = _slang_select(_S1256, 1U,0U);
        uint _S1258 = _S1252 + _S1257;
        uint _S1259 = (fcptMaxBounces());
        passes_0 = _S1258 > _S1259;
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        return _S1250;
    }
    uint _S1260 = _S1253 - 1U;
    bool _S1261 = _S1255 == 3U;
    uint _S1262 = _slang_select(_S1261, 1U,0U);
    uint _S1263 = _S1252 + _S1262;
    bool _S1264 = _S1254 == 0U;
    uint _S1265 = _slang_select(_S1264, _S1263,_S1260);
    FKHit _S1266 = (fcptReservoirHit((*r_8)));
    float3  _S1267 = dom_7->x0;
    float3  _S1268 = dom_7->x1 - dom_7->x0;
    float3  _S1269 = ((((_S1268)) * make_float3(rnorm3df(((_S1268)).x, ((_S1268)).y, ((_S1268)).z))));
    FKRay _S1270 = Ray_x24init_0(dom_7->x1, _S1269);
    FKRay ray_2 = _S1270;
    FKHit hit_4 = dom_7->hit;
    float3  scatter_in_0 = _S1249;
    float3  throughput_3 = make_float3 (1.0f);
    float3  weight_1 = throughput_3;
    float3  glowed_0 = _S1249;
    float3  extinction_in_0 = _S1249;
    float g_in_0 = 0.0f;
    uint filling_2 = 4294967295U;
    float _S1271 = dom_7->spread;
    float _S1272 = dom_7->width;
    float _S1273 = length_0(_S1268);
    NEEVertex _S1274 = NEEVertex_x24init_0(true, 0.0f, _S1249, _S1249, _S1249);
    NEEVertex nee_vertex_0 = _S1274;
    Vertex _S1275 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    Vertex prev_0 = _S1275;
    Reservoir _S1276 = (Reservoir{});
    Reservoir chain_0 = _S1276;
    uint _S1277 = r_8->seed;
    (&chain_0)->seed = r_8->seed;
    (&ray_2)->origin = _S1267;
    (&hit_4)->distance = _S1273;
    FKMedium _S1278 = (fcptCameraMedium(((&ray_2)->unit_direction), ((&hit_4)->distance), (&filling_2)));
    uint _S1279 = filling_2;
    bool _S1280 = (fcptVaryingUsed());
    uint _S1281 = _slang_select(_S1280, _S1279,4294967295U);
    filling_2 = _S1281;
    scatter_in_0 = _S1278.scatter;
    extinction_in_0 = _S1278.extinction;
    g_in_0 = _S1278.g;
    Reservoir _S1282 = chain_0;
    uint _S1283 = filling_2;
    for(;;)
    {
        bool _S1284 = (fcptVaryingUsed());
        if(_S1284)
        {
            passes_0 = _S1283 != 4294967295U;
        }
        else
        {
            passes_0 = false;
        }
        if(passes_0)
        {
            float _S1285 = (fcptMajorant((_S1283)));
            spread_1 = _S1285;
        }
        else
        {
            spread_1 = (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f;
        }
        if(replay_1)
        {
            turned_1 = 4294967295U == _S1265;
        }
        else
        {
            turned_1 = false;
        }
        if(turned_1)
        {
            turned_1 = _S1254 == 1U;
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
            ended_0 = _S1250;
            sky_pdf_0 = 0.0f;
            spread_1 = _S1271;
            width_3 = _S1272;
            density_2 = 1.0f;
            throughput_2 = throughput_3;
            b_6 = 4294967295U;
            passes_0 = true;
            break;
        }
        bool _S1286 = (&prev_0)->rough;
        if(_S1286)
        {
            turned_1 = !(spread_1 > 0.0f);
        }
        else
        {
            turned_1 = false;
        }
        (&prev_0)->rough = turned_1;
        uint _S1287 = stream(_S1277, 384U);
        uint tracking_0 = _S1287;
        weight_1 = throughput_3;
        glowed_0 = _S1249;
        b_6 = 4294967295U;
        throughput_2 = throughput_3;
        density_2 = 1.0f;
        threshold_0 = _S1271;
        width_3 = _S1272;
        sky_pdf_0 = 0.0f;
        for(;;)
        {
            if(((&hit_4)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S1248 = int(1);
                break;
            }
            uint _S1288 = b_6 + 320U;
            bool _S1289 = b_6 == 4294967295U;
            uint _S1290 = _slang_select(_S1289, 384U,_S1288);
            uint _S1291 = stream(_S1277, _S1290);
            Random _S1292 = pcg(_S1291);
            float _S1293 = - (F32_log((1.0f - _S1292.value))) / spread_1;
            if(passes_0)
            {
                float3  _S1294 = (&ray_2)->origin;
                float3  _S1295 = (&ray_2)->unit_direction;
                float _S1296 = (&hit_4)->distance;
                uint _S1297 = _slang_select(_S1289, 0U,b_6);
                uint _S1298 = (&prev_0)->lobe;
                uint _S1299 = _slang_select(_S1289, 3U,_S1298);
                float _S1300 = (fcptTrackMedium((_S1283), (_S1294), (_S1295), (_S1296), (&tracking_0), (&weight_1), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1297), (_S1299), (_S1289)));
                wavelength_2 = _S1300;
            }
            else
            {
                wavelength_2 = _S1293;
            }
            bool _S1301 = !(wavelength_2 < ((&hit_4)->distance));
            if(_S1301)
            {
                _S1248 = int(1);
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
                float3  _S1302 = throughput_2 * glowed_0 / make_float3 (density_2);
                float3  _S1303 = sel_7->glow + _S1302;
                sel_7->glow = _S1303;
            }
            else
            {
            }
            glowed_0 = _S1249;
            uint b_8 = b_6 + 1U;
            float3  _S1304 = (&ray_2)->origin + make_float3 (wavelength_2) * (&ray_2)->unit_direction;
            (&ray_2)->origin = _S1304;
            float3  _S1305 = flightWeight_0(scatter_in_0, extinction_in_0, spread_1, wavelength_2, true);
            float3  _S1306 = weight_1;
            float3  _S1307 = _slang_select(passes_0, _S1306,_S1305);
            float3  throughput_4 = throughput_2 * _S1307;
            uint _S1308 = stream(_S1277, b_8 + 320U);
            tracking_0 = _S1308;
            weight_1 = throughput_3;
            float width_6 = width_3 + threshold_0 * wavelength_2;
            float _S1309 = threshold_0 + 3.14159274101257324f;
            bool _S1310 = !replay_1;
            if(_S1310)
            {
                is_inside_5 = true;
            }
            else
            {
                bool _S1311 = b_8 == _S1265;
                if(_S1311)
                {
                    is_inside_5 = !passes_0;
                }
                else
                {
                    is_inside_5 = false;
                }
            }
            TreeSample _S1312 = TreeSample_x24init_0(_S1249, _S1249, 0.0f, 0U);
            if(is_inside_5)
            {
                float3  _S1313 = (&ray_2)->origin;
                float3  _S1314 = (&ray_2)->unit_direction;
                float3  _S1315 = (&ray_2)->unit_direction;
                uint _S1316 = stream(_S1277, b_8 + 64U);
                float3  _S1317 = extinction_in_0;
                float3  _S1318 = extinction_in_0;
                uint2  _S1319 = make_uint2 (_S1283);
                float3  _S1320 = (&ray_2)->unit_direction;
                uint _S1321 = arrivalLobe_0(b_8, (&prev_0)->lobe);
                FKHit _S1322 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1323 = _S1322;
                ShadowContext _S1324 = ShadowContext_x24init_0(_S1317, _S1318, _S1319, _S1320, b_8, _S1321, false, wavelength_2, width_6, &_S1323, false);
                ShadowContext _S1325 = _S1324;
                TreeSample _S1326 = sampleLightTree_0(_S1313, _S1314, _S1315, 0.0f, true, _S1316, &_S1325);
                light_3 = _S1326;
            }
            else
            {
                light_3 = _S1312;
            }
            float _S1327 = phaseHG_0(g_in_0, dot_0((&ray_2)->unit_direction, light_3.dir));
            uint _S1328 = (fcptMaxBounces());
            bool _S1329 = b_8 < _S1328;
            if(_S1329)
            {
                viewed_0 = (light_3.density) > 0.0f;
            }
            else
            {
                viewed_0 = false;
            }
            float _S1330 = _slang_select(viewed_0, _S1327,0.0f);
            float3  _S1331 = throughput_4 * light_3.radiance;
            float _S1332 = powerHeuristic(light_3.density, _S1330);
            float3  _S1333 = _S1331 * make_float3 (_S1327 * _S1332);
            float3  _S1334 = _slang_select(is_inside_5, _S1333,_S1249);
            if(replay_1)
            {
                _S1246 = b_8 == _S1265;
            }
            else
            {
                _S1246 = false;
            }
            if(_S1246)
            {
                bool _S1335 = _S1254 == 2U;
                if(_S1335)
                {
                    float _S1336 = resamplingTarget(_S1334);
                    passes_0 = _S1336 > 0.0f;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    Shift _S1337 = Shift_x24init_0(_S1334, 1.0f);
                    _S1248 = int(0);
                    ended_0 = _S1337;
                    spread_1 = _S1309;
                    wavelength_2 = width_6;
                    chain_throughput_0 = throughput_4;
                    layer_0 = b_8;
                    break;
                }
                _S1248 = int(0);
                ended_0 = _S1250;
                spread_1 = _S1309;
                wavelength_2 = width_6;
                chain_throughput_0 = throughput_4;
                layer_0 = b_8;
                break;
            }
            if(_S1310)
            {
                Reservoir candidate_3 = _S1282;
                uint _S1338 = extractBits_0(_S1282.path, 10U, 2U);
                bool _S1339 = _S1338 == 1U;
                if(_S1339)
                {
                    float3  _S1340 = safeDivide(_S1334, _S1249);
                    (&candidate_3)->radiance = _S1340;
                }
                else
                {
                    uint _S1341 = insertBits_0(0U, b_8 + 1U, 5U, 5U);
                    uint _S1342 = insertBits_0(_S1341, 2U, 10U, 2U);
                    (&candidate_3)->path = _S1342;
                }
                Reservoir _S1343 = withEnd(candidate_3, 0U, b_8, _S1334);
                offer(sel_7, _S1343, _S1334 * make_float3 (scale_3) / make_float3 (density_2));
                float _S1344 = survivalProbability(abs_0(throughput_4), density_2);
                uint _S1345 = stream(_S1277, b_8 + 128U);
                Random _S1346 = pcg(_S1345);
                bool _S1347 = _S1344 < (_S1346.value);
                if(_S1347)
                {
                    _S1247 = true;
                }
                else
                {
                    uint _S1348 = (fcptMaxBounces());
                    _S1247 = b_8 >= _S1348;
                }
                if(_S1247)
                {
                    _S1248 = int(0);
                    ended_0 = _S1250;
                    spread_1 = _S1309;
                    wavelength_2 = width_6;
                    chain_throughput_0 = throughput_4;
                    layer_0 = b_8;
                    break;
                }
                float _S1349 = density_2 * _S1344;
                density_2 = _S1349;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S1350 = stream(_S1277, b_8);
            float3  _S1351 = samplePhase_0(g_in_0, (&ray_2)->unit_direction, _S1350, &phase_pdf_0);
            (&ray_2)->unit_direction = _S1351;
            NEEVertex _S1352 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_2)->origin, _S1249, (&ray_2)->origin);
            nee_vertex_0 = _S1352;
            Vertex _S1353 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_0 = _S1353;
            float _S1354 = (&prev_0)->pdf;
            FKRay _S1355 = ray_2;
            FKHit _S1356 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S1357 = (fcptTraverseInstanceBVH((_S1355), (true), (4.294967296e+09f), (false), (_S1356), (false)));
            hit_4 = _S1357;
            b_6 = b_8;
            throughput_2 = throughput_4;
            threshold_0 = _S1309;
            width_3 = width_6;
            sky_pdf_0 = _S1354;
        }
        if(_S1248 != int(1))
        {
            width_3 = wavelength_2;
            throughput_2 = chain_throughput_0;
            b_6 = layer_0;
            passes_0 = true;
            break;
        }
        ended_0 = _S1250;
        spread_1 = threshold_0;
        passes_0 = false;
        break;
    }
    if(passes_0)
    {
        return ended_0;
    }
    bool _S1358 = b_6 == 4294967295U;
    bool _S1359 = ((&hit_4)->instance_index) == 4294967295U;
    if(_S1359)
    {
        bool _S1360 = !(&nee_vertex_0)->none;
        float _S1361 = _slang_select(_S1360, sky_pdf_0,0.0f);
        float _S1362 = escapeWeight_0(_S1361, (&ray_2)->unit_direction);
        float3  _S1363 = environment_0((&ray_2)->unit_direction, b_6, (&prev_0)->lobe);
        float3  _S1364 = throughput_2 * _S1363;
        if(replay_1)
        {
            bool _S1365 = b_6 == _S1265;
            if(_S1365)
            {
                passes_0 = _S1254 == 3U;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                return Shift_x24init_0(_S1364 * make_float3 (_S1362) / make_float3 (r_8->jac), density_2 / r_8->jac);
            }
            if(_S1264)
            {
                passes_0 = _S1261;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                passes_0 = b_6 == _S1252;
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
                return Shift_x24init_0(_S1364 * make_float3 (_S1362), 1.0f);
            }
            return _S1250;
        }
        Reservoir candidate_4 = chain_0;
        uint _S1366 = extractBits_0((&chain_0)->path, 10U, 2U);
        bool _S1367 = _S1366 == 1U;
        if(_S1367)
        {
            uint _S1368 = extractBits_0((&chain_0)->path, 5U, 5U);
            bool _S1369 = _S1368 == b_6;
            float _S1370 = _slang_select(_S1369, 1.0f,_S1362);
            float3  _S1371 = safeDivide(_S1364 * make_float3 (_S1370), _S1249);
            (&candidate_4)->radiance = _S1371;
        }
        else
        {
            bool _S1372 = (&prev_0)->rough;
            if(_S1372)
            {
                uint _S1373 = insertBits_0(0U, b_6 + 1U, 5U, 5U);
                uint _S1374 = insertBits_0(_S1373, 3U, 10U, 2U);
                uint _S1375 = insertBits_0(_S1374, (&prev_0)->lobe, 15U, 3U);
                bool _S1376 = (&prev_0)->inside;
                uint _S1377 = _slang_select(_S1376, 1U,0U);
                uint _S1378 = insertBits_0(_S1375, _S1377, 22U, 1U);
                (&candidate_4)->path = _S1378;
                (&candidate_4)->jac = (&prev_0)->pdf;
                (&candidate_4)->dir = (&ray_2)->unit_direction;
            }
        }
        float3  _S1379 = _S1364 * make_float3 (_S1362);
        Reservoir _S1380 = withEnd(candidate_4, 3U, b_6, _S1379);
        offer(sel_7, _S1380, _S1379 * make_float3 (scale_3) / make_float3 (density_2));
        return _S1250;
    }
    float3  _S1381 = (&ray_2)->origin + make_float3 ((&hit_4)->distance) * (&ray_2)->unit_direction;
    (&ray_2)->origin = _S1381;
    bool _S1382 = (fcptVaryingUsed());
    if(_S1382)
    {
        passes_0 = filling_2 != 4294967295U;
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        bool _S1383 = !replay_1;
        if(_S1383)
        {
            float3  _S1384 = throughput_2 * glowed_0 / make_float3 (density_2);
            float3  _S1385 = sel_7->glow + _S1384;
            sel_7->glow = _S1385;
        }
        float3  _S1386 = throughput_2 * weight_1;
        throughput_2 = _S1386;
    }
    else
    {
        float3  _S1387 = flightWeight_0(scatter_in_0, extinction_in_0, (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f, (&hit_4)->distance, false);
        float3  _S1388 = throughput_2 * _S1387;
        throughput_2 = _S1388;
    }
    float _S1389 = width_3 + spread_1 * (&hit_4)->distance;
    uint _S1390 = b_6 + 1U;
    b_6 = _S1390;
    layer_0 = 0U;
    width_3 = _S1389;
    passes_0 = false;
    threshold_0 = 0.0f;
    turned_1 = false;
    is_inside_5 = false;
    wavelength_2 = 0.0f;
    chain_throughput_0 = _S1249;
    float3  reconnection_0 = _S1249;
    viewed_0 = _S1358;
    for(;;)
    {
        bool _S1391 = ((&hit_4)->is_point_light) == 1U;
        if(replay_1)
        {
            _S1246 = _S1254 == 1U;
        }
        else
        {
            _S1246 = false;
        }
        if(_S1246)
        {
            _S1247 = b_6 == _S1253;
        }
        else
        {
            _S1247 = false;
        }
        bool _S1392;
        if(_S1247)
        {
            bool _S1393 = ((&hit_4)->instance_index) != (_S1266.instance_index);
            if(_S1393)
            {
                _S1392 = true;
            }
            else
            {
                _S1392 = ((&hit_4)->triangle_index) != (_S1266.triangle_index);
            }
        }
        else
        {
            _S1392 = false;
        }
        if(_S1392)
        {
            return _S1250;
        }
        FKMedium _S1394 = Medium_x24init_0(_S1249, _S1249, 0.0f);
        BSDFMaterial _S1395 = Material_x24init_0(_S1249, _S1249, 0.0f, 0.0f, 0.0f, 0.0f, _S1249, throughput_3, 1.0f, _S1249, _S1249, 0.5f, 0.0f, 0.0f, _S1249, 0.0f, _S1249, 0.0f);
        FKMedium _S1396 = _S1394;
        FKSurface _S1397 = Surface_x24init_0(_S1249, _S1249, 0.0f, &_S1395, false, 0U, 1.0f, false, &_S1396, 4294967295U, _S1249);
        bool _S1398 = !_S1391;
        bool scatter_2;
        bool is_inside_6;
        float geometry_density_0;
        float3  throughput_5;
        float3  front_n_0;
        FKSurface surface_12;
        if(_S1398)
        {
            uint _S1399 = stream(_S1277, b_6);
            uint _S1400 = arrivalLobe_0(b_6, (&prev_0)->lobe);
            FKSurface _S1401 = (fcptSurfaceAtPath((hit_4), ((&ray_2)->origin), (_S1399), (width_3), (layer_0), (b_6), (_S1400), ((&ray_2)->unit_direction)));
            bool _S1402 = !passes_0;
            FKSurface _S1403 = _S1401;
            FKSurface _S1404 = emitting_0(&_S1403, _S1402);
            uint _S1405 = stream(_S1277, b_6 + 256U);
            Random _S1406 = pcg(_S1405);
            FKSurface _S1407 = _S1404;
            FKSurface _S1408 = uncovered_0(&_S1407, _S1406.value);
            float _S1409 = facingSign(_S1408.material.transmission, _S1408.geometry_n, (&ray_2)->unit_direction);
            bool _S1410 = _S1409 < 0.0f;
            bool _S1411 = (_S1408.material.transmission) > 0.0f;
            if(_S1411)
            {
                bool _S1412 = arrivesBehind_0((&ray_2)->unit_direction, _S1408.geometry_n);
                scatter_2 = _S1412;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1413 = _S1408;
            FKSurface _S1414 = facingRay_0(&_S1413, (&ray_2)->unit_direction);
            if(passes_0)
            {
                bool _S1415 = arrivesBehind_0((&ray_2)->unit_direction, _S1414.geometry_n);
                is_inside_6 = _S1415;
            }
            else
            {
                is_inside_6 = scatter_2;
            }
            if(is_inside_6)
            {
                float3  _S1416 = beerLambert((&hit_4)->distance, _S1414.material.absorption);
                float3  _S1417 = throughput_2 * _S1416;
                throughput_5 = _S1417;
            }
            else
            {
                throughput_5 = throughput_2;
            }
            bool _S1418 = !_S1414.skip;
            float geometry_density_1 = (F32_abs((dot_0(_S1414.geometry_n, (&ray_2)->unit_direction)))) / ((&hit_4)->distance * (&hit_4)->distance);
            bool _S1419 = b_6 == _S1390;
            if(_S1419)
            {
                float _S1420 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1420;
            }
            else
            {
                geometry_density_0 = threshold_0;
            }
            float _S1421 = geometry_density_0;
            scatter_2 = _S1418;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S1421;
            surface_12 = _S1414;
            front_n_0 = _S1408.smooth_n;
            turned_1 = _S1410;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            surface_12 = _S1397;
            throughput_5 = throughput_2;
            front_n_0 = _S1249;
            is_inside_6 = is_inside_5;
        }
        bool _S1422;
        if(scatter_2)
        {
            _S1422 = (&prev_0)->rough;
        }
        else
        {
            _S1422 = false;
        }
        bool _S1423;
        if(_S1422)
        {
            _S1423 = ((&prev_0)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S1423 = false;
        }
        FKSurface _S1424 = surface_12;
        FKSurface _S1425 = surface_12;
        float _S1426 = dot_0(surface_12.smooth_n, - (&ray_2)->unit_direction);
        bool _S1427 = (fcptDispersionUsed());
        bool _S1428;
        if(_S1427)
        {
            _S1428 = wavelength_2 == 0.0f;
        }
        else
        {
            _S1428 = false;
        }
        bool _S1429;
        if(_S1428)
        {
            _S1429 = scatter_2;
        }
        else
        {
            _S1429 = false;
        }
        bool _S1430;
        if(_S1429)
        {
            bool _S1431 = dispersive(_S1424.material);
            _S1430 = _S1431;
        }
        else
        {
            _S1430 = false;
        }
        float3  throughput_6;
        if(_S1430)
        {
            uint _S1432 = stream(_S1277, 512U);
            Random _S1433 = pcg(_S1432);
            float2  _S1434 = sampleWavelength(_S1433.value);
            float _S1435 = _S1434.x;
            float3  _S1436 = wavelengthWeights(_S1435);
            float3  _S1437 = throughput_5 * (_S1436 / make_float3 (_S1434.y));
            wavelength_2 = _S1435;
            throughput_6 = _S1437;
        }
        else
        {
            throughput_6 = throughput_5;
        }
        BSDFMaterial refractive_0 = _S1424.material;
        float _S1438 = dispersedIor(_S1424.material.ior, _S1424.material.dispersion, wavelength_2);
        bool _S1439 = wavelength_2 > 0.0f;
        float _S1440 = _slang_select(_S1439, _S1438,_S1424.material.ior);
        (&refractive_0)->ior = _S1440;
        float2  _S1441 = vertexEta(refractive_0, _S1426);
        bool _S1442;
        if(scatter_2)
        {
            uint _S1443 = (fcptMaxBounces());
            bool _S1444 = b_6 >= _S1443;
            if(_S1444)
            {
                _S1442 = true;
            }
            else
            {
                bool _S1445 = neeDecision(_S1424.material, _S1426, _S1441.x, _S1441.y);
                _S1442 = _S1445;
            }
        }
        else
        {
            _S1442 = false;
        }
        bool _S1446;
        if(passes_0)
        {
            _S1446 = true;
        }
        else
        {
            _S1446 = layer_0 != 0U;
        }
        bool nee_0;
        if(_S1446)
        {
            nee_0 = false;
        }
        else
        {
            nee_0 = _S1442;
        }
        bool _S1447 = (fcptHairUsed());
        bool _S1448;
        if(_S1447)
        {
            float3  _S1449 = surface_12.hair;
            _S1448 = (dot_0(_S1449, _S1449)) > 0.0f;
        }
        else
        {
            _S1448 = false;
        }
        bool _S1450;
        if(_S1448)
        {
            _S1450 = true;
        }
        else
        {
            BSDFMaterial _S1451 = _S1424.material;
            bool _S1452 = isTranslucent_0(&_S1451);
            _S1450 = _S1452;
        }
        bool _S1453;
        if(_S1450)
        {
            _S1453 = true;
        }
        else
        {
            bool _S1454 = (_S1424.material.transmission) > 0.0f;
            if(_S1454)
            {
                uint _S1455 = (fcptLayers((hit_4)));
                _S1453 = _S1455 == 1U;
            }
            else
            {
                _S1453 = false;
            }
        }
        float3  _S1456 = emitted_0(_S1424.material.emissive, (&ray_2)->unit_direction, front_n_0);
        float3  emission_0;
        if(_S1391)
        {
            float3  _S1457 = (fcptCalculatePointLightContrib(((&hit_4)->instance_index)));
            emission_0 = _S1457;
        }
        else
        {
            emission_0 = _S1456;
        }
        bool _S1458 = !replay_1;
        bool _S1459;
        if(_S1458)
        {
            _S1459 = true;
        }
        else
        {
            _S1459 = b_6 >= _S1265;
        }
        bool _S1460;
        if(_S1459)
        {
            float _S1461 = rgb_to_greyscale(emission_0);
            _S1460 = _S1461 > 0.0f;
        }
        else
        {
            _S1460 = false;
        }
        float3  emission_1;
        if(_S1460)
        {
            NEEVertex _S1462 = nee_vertex_0;
            FKHit _S1463 = hit_4;
            float _S1464 = emissionWeight_0(&_S1462, &_S1463, (&ray_2)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1464);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1465;
        if(replay_1)
        {
            _S1465 = _S1254 == 1U;
        }
        else
        {
            _S1465 = false;
        }
        bool _S1466;
        if(_S1465)
        {
            _S1466 = b_6 > _S1253;
        }
        else
        {
            _S1466 = false;
        }
        bool _S1467;
        if(_S1466)
        {
            _S1467 = b_6 == _S1252;
        }
        else
        {
            _S1467 = false;
        }
        bool _S1468;
        if(_S1467)
        {
            bool _S1469 = _S1255 == 1U;
            if(_S1469)
            {
                _S1468 = true;
            }
            else
            {
                _S1468 = _S1255 == 2U;
            }
        }
        else
        {
            _S1468 = false;
        }
        if(_S1468)
        {
            bool _S1470 = _S1391 != (_S1255 == 2U);
            if(_S1470)
            {
                return _S1250;
            }
            return Shift_x24init_0(throughput_6 * emission_1 / make_float3 (r_8->jac), density_2 / r_8->jac);
        }
        uint _S1471 = extractBits_0((&chain_0)->path, 10U, 2U);
        bool _S1472 = _S1471 == 1U;
        Reservoir here_0 = chain_0;
        uint _S1473 = insertBits_0(0U, b_6, 5U, 5U);
        uint _S1474 = insertBits_0(_S1473, 1U, 10U, 2U);
        uint _S1475 = insertBits_0(_S1474, (&prev_0)->lobe, 15U, 3U);
        bool _S1476 = (&prev_0)->inside;
        uint _S1477 = _slang_select(_S1476, 1U,0U);
        uint _S1478 = insertBits_0(_S1475, _S1477, 22U, 1U);
        (&here_0)->path = _S1478;
        uint _S1479 = (&here_0)->path;
        uint _S1480 = _slang_select(_S1439, 1U,0U);
        uint _S1481 = insertBits_0(_S1479, _S1480, 23U, 1U);
        (&here_0)->path = _S1481;
        float _S1482 = (&prev_0)->pdf * geometry_density_0;
        (&here_0)->jac = _S1482;
        fcptWithReservoirHit((&here_0), (&hit_4));
        bool _S1483;
        if(replay_1)
        {
            _S1483 = _S1254 == 1U;
        }
        else
        {
            _S1483 = false;
        }
        bool _S1484;
        if(_S1483)
        {
            _S1484 = b_6 == _S1253;
        }
        else
        {
            _S1484 = false;
        }
        bool _S1485 = b_6 == _S1265;
        bool _S1486;
        if(_S1485)
        {
            bool _S1487 = !scatter_2;
            if(_S1487)
            {
                _S1486 = true;
            }
            else
            {
                bool _S1488 = _S1254 != 1U;
                if(_S1488)
                {
                    _S1486 = _S1254 != 3U;
                }
                else
                {
                    _S1486 = false;
                }
            }
        }
        else
        {
            _S1486 = false;
        }
        bool _S1489;
        if(_S1486)
        {
            _S1489 = _S1254 == 2U;
        }
        else
        {
            _S1489 = false;
        }
        bool _S1490;
        if(_S1489)
        {
            _S1490 = !_S1423;
        }
        else
        {
            _S1490 = false;
        }
        bool _S1491;
        if(_S1490)
        {
            _S1491 = _S1255 != 4U;
        }
        else
        {
            _S1491 = false;
        }
        bool _S1492 = _S1253 == _S1252;
        bool _S1493;
        if(_S1492)
        {
            _S1493 = _S1255 == 0U;
        }
        else
        {
            _S1493 = false;
        }
        bool _S1494;
        if(_S1493)
        {
            _S1494 = ((&hit_4)->instance_index) == (_S1266.instance_index);
        }
        else
        {
            _S1494 = false;
        }
        bool _S1495;
        if(_S1494)
        {
            _S1495 = ((&hit_4)->triangle_index) == (_S1266.triangle_index);
        }
        else
        {
            _S1495 = false;
        }
        bool _S1496;
        if(_S1495)
        {
            _S1496 = _S1423;
        }
        else
        {
            _S1496 = false;
        }
        bool _S1497 = _slang_select(_S1484, _S1496,_S1491);
        bool _S1498;
        if(nee_0)
        {
            _S1498 = _slang_select(replay_1, _S1497,scatter_2);
        }
        else
        {
            _S1498 = false;
        }
        TreeSample _S1499 = TreeSample_x24init_0(_S1249, _S1249, 0.0f, 0U);
        uint2  _S1500 = make_uint2 (0U);
        float2  _S1501 = make_float2 (0.0f);
        FKHit _S1502 = Hit_x24init_0(_S1501, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1503 = _S1502;
        ShadowContext _S1504 = ShadowContext_x24init_0(_S1249, _S1249, _S1500, _S1249, 0U, 0U, false, 0.0f, 0.0f, &_S1503, false);
        bool _S1505;
        if(nee_0)
        {
            _S1505 = _S1459;
        }
        else
        {
            _S1505 = false;
        }
        ShadowContext context_5;
        if(_S1505)
        {
            uint _S1506 = arrivalLobe_0(b_6, (&prev_0)->lobe);
            FKMedium _S1507 = (fcptOutsideMedium((hit_4)));
            FKSurface _S1508 = surface_12;
            FKHit _S1509 = hit_4;
            FKMedium _S1510 = _S1507;
            ShadowContext _S1511 = shadowContext_0(&_S1508, turned_1, extinction_in_0, filling_2, (&ray_2)->unit_direction, b_6, _S1506, (&hit_4)->distance, width_3, &_S1509, _S1448, &_S1510);
            context_5 = _S1511;
        }
        else
        {
            context_5 = _S1504;
        }
        float3  throughput_7;
        float3  lit_0;
        if(_S1498)
        {
            float3  _S1512 = (&ray_2)->origin;
            if(_S1448)
            {
                throughput_7 = _S1249;
            }
            else
            {
                throughput_7 = _S1425.smooth_n;
            }
            FKSurface _S1513 = surface_12;
            uint _S1514 = stream(_S1277, b_6 + 64U);
            ShadowContext _S1515 = context_5;
            TreeSample _S1516 = sampleLightTree_0(_S1512, throughput_7, surface_12.geometry_n, surface_12.geometry_offset, _S1453, _S1514, &_S1515);
            bool _S1517 = any_1((_S1516.radiance) != _S1249);
            if(_S1517)
            {
                if(_S1448)
                {
                    uint _S1518 = (fcptMaxBounces());
                    bool _S1519 = b_6 < _S1518;
                    FKSurface _S1520 = surface_12;
                    TreeSample _S1521 = _S1516;
                    float3  _S1522 = hairLight_0(&_S1520, (&ray_2)->unit_direction, &_S1521, _S1519);
                    lit_0 = _S1522;
                }
                else
                {
                    float _S1523 = _S1441.x;
                    float _S1524 = _S1441.y;
                    uint _S1525 = (fcptMaxBounces());
                    bool _S1526 = b_6 < _S1525;
                    TreeSample _S1527 = _S1516;
                    BSDFMaterial _S1528 = _S1424.material;
                    float3  _S1529 = lightBSDF_0((&ray_2)->unit_direction, &_S1527, _S1425.smooth_n, _S1513.geometry_n, &_S1528, _S1523, _S1524, _S1526, surface_12.random_state);
                    lit_0 = _S1529;
                }
            }
            else
            {
                lit_0 = _S1249;
            }
            light_3 = _S1516;
        }
        else
        {
            light_3 = _S1499;
            lit_0 = _S1249;
        }
        bool viewed_1;
        bool refracted_4;
        bool wrong_side_0;
        bool _S1530;
        bool _S1531;
        float density_4;
        if(_S1484)
        {
            bool _S1532 = !_S1423;
            if(_S1532)
            {
                return _S1250;
            }
            uint _S1533 = extractBits_0(_S1251, 23U, 1U);
            bool _S1534 = _S1439 != (_S1533 == 1U);
            if(_S1534)
            {
                return _S1250;
            }
            float3  throughput_8 = throughput_6 * make_float3 (geometry_density_0);
            float density_5 = density_2 * geometry_density_0;
            if(_S1492)
            {
                viewed_1 = _S1255 == 1U;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                return Shift_x24init_0(throughput_8 * emission_1 / make_float3 (r_8->jac), density_5 / r_8->jac);
            }
            if(_S1492)
            {
                refracted_4 = _S1255 == 0U;
            }
            else
            {
                refracted_4 = false;
            }
            if(refracted_4)
            {
                bool _S1535 = !nee_0;
                if(_S1535)
                {
                    passes_0 = true;
                }
                else
                {
                    float _S1536 = rgb_to_greyscale(light_3.radiance);
                    passes_0 = !(_S1536 > 0.0f);
                }
                if(passes_0)
                {
                    return _S1250;
                }
                return Shift_x24init_0(throughput_8 * lit_0 / make_float3 (r_8->jac), density_5 / r_8->jac);
            }
            if(_S1492)
            {
                wrong_side_0 = _S1255 == 4U;
            }
            else
            {
                wrong_side_0 = false;
            }
            if(wrong_side_0)
            {
                bool _S1537 = !nee_0;
                if(_S1537)
                {
                    return _S1250;
                }
                float _S1538 = environmentPdf_0(r_8->dir);
                float3  _S1539 = skyBSDF((&ray_2)->unit_direction, r_8->dir, surface_12, _S1441, is_inside_6, _S1538, surface_12.random_state);
                return Shift_x24init_0(throughput_8 * _S1539 * r_8->radiance / make_float3 (r_8->jac), density_5 / r_8->jac);
            }
            uint _S1540 = extractBits_0(_S1251, 21U, 1U);
            bool _S1541 = nee_0 != (_S1540 == 1U);
            if(_S1541)
            {
                return _S1250;
            }
            throughput_7 = throughput_8;
            density_4 = density_5;
        }
        else
        {
            if(replay_1)
            {
                viewed_1 = _S1485;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                bool _S1542 = !scatter_2;
                if(_S1542)
                {
                    refracted_4 = true;
                }
                else
                {
                    bool _S1543 = _S1254 != 1U;
                    if(_S1543)
                    {
                        refracted_4 = _S1254 != 3U;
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
                bool _S1544 = _S1254 == 2U;
                if(_S1544)
                {
                    passes_0 = nee_0;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1423;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1255 == 4U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    if(_S1448)
                    {
                        return _S1250;
                    }
                    uint _S1545 = stream(_S1277, b_6 + 448U);
                    FKRay _S1546 = ray_2;
                    FKSurface _S1547 = surface_12;
                    ShadowContext _S1548 = context_5;
                    SkySample _S1549 = sampleSky_0(&_S1546, &_S1547, _S1441, is_inside_6, _S1545, surface_12.random_state, &_S1548);
                    return Shift_x24init_0(throughput_6 * _S1549.color, 1.0f);
                }
                if(_S1544)
                {
                    passes_0 = nee_0;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1423;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float _S1550 = rgb_to_greyscale(light_3.radiance);
                    bool _S1551 = !(_S1550 > 0.0f);
                    if(_S1551)
                    {
                        return _S1250;
                    }
                    return Shift_x24init_0(throughput_6 * lit_0, 1.0f);
                }
                if(_S1264)
                {
                    passes_0 = _S1255 == 2U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1391;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    return Shift_x24init_0(throughput_6 * emission_1, 1.0f);
                }
                if(_S1264)
                {
                    passes_0 = _S1255 == 1U;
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
                    passes_0 = !_S1423;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    return Shift_x24init_0(throughput_6 * emission_1, 1.0f);
                }
                return _S1250;
            }
            else
            {
                if(_S1458)
                {
                    wrong_side_0 = scatter_2;
                }
                else
                {
                    wrong_side_0 = false;
                }
                if(wrong_side_0)
                {
                    bool _S1552 = b_6 > 0U;
                    if(_S1552)
                    {
                        Reservoir candidate_5 = chain_0;
                        if(_S1472)
                        {
                            float3  _S1553 = safeDivide(throughput_6 * emission_1, chain_throughput_0);
                            (&candidate_5)->radiance = _S1553;
                        }
                        else
                        {
                            if(_S1423)
                            {
                                candidate_5 = here_0;
                            }
                        }
                        float3  _S1554 = throughput_6 * emission_1;
                        Reservoir _S1555 = withEnd(candidate_5, 1U, b_6, _S1554);
                        offer(sel_7, _S1555, _S1554 * make_float3 (scale_3) / make_float3 (density_2));
                    }
                    else
                    {
                        float3  _S1556 = throughput_6 * emission_1;
                        float3  _S1557 = sel_7->glow + _S1556;
                        sel_7->glow = _S1557;
                    }
                    if(nee_0)
                    {
                        float3  _S1558 = throughput_6 * lit_0;
                        Reservoir candidate_6 = chain_0;
                        if(_S1472)
                        {
                            float3  _S1559 = safeDivide(_S1558, chain_throughput_0);
                            (&candidate_6)->radiance = _S1559;
                        }
                        else
                        {
                            if(_S1423)
                            {
                                candidate_6 = here_0;
                                uint _S1560 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S1560;
                                (&candidate_6)->dir = light_3.dir;
                                (&candidate_6)->radiance = light_3.radiance;
                            }
                            else
                            {
                                uint _S1561 = insertBits_0(0U, b_6 + 1U, 5U, 5U);
                                uint _S1562 = insertBits_0(_S1561, 2U, 10U, 2U);
                                (&candidate_6)->path = _S1562;
                            }
                        }
                        Reservoir _S1563 = withEnd(candidate_6, 0U, b_6, _S1558);
                        offer(sel_7, _S1563, _S1558 * make_float3 (scale_3) / make_float3 (density_2));
                    }
                    if(nee_0)
                    {
                        if(_S1448)
                        {
                            _S1530 = false;
                        }
                        else
                        {
                            bool _S1564 = environmentMapped_0();
                            _S1530 = _S1564;
                        }
                    }
                    else
                    {
                        _S1530 = false;
                    }
                    if(_S1530)
                    {
                        uint _S1565 = (fcptMaxBounces());
                        _S1531 = b_6 < _S1565;
                    }
                    else
                    {
                        _S1531 = false;
                    }
                    if(_S1531)
                    {
                        uint _S1566 = stream(_S1277, b_6 + 448U);
                        FKRay _S1567 = ray_2;
                        FKSurface _S1568 = surface_12;
                        ShadowContext _S1569 = context_5;
                        SkySample _S1570 = sampleSky_0(&_S1567, &_S1568, _S1441, is_inside_6, _S1566, surface_12.random_state, &_S1569);
                        float3  _S1571 = throughput_6 * _S1570.color;
                        Reservoir candidate_7 = chain_0;
                        if(_S1472)
                        {
                            float3  _S1572 = safeDivide(_S1571, chain_throughput_0);
                            (&candidate_7)->radiance = _S1572;
                        }
                        else
                        {
                            if(_S1423)
                            {
                                candidate_7 = here_0;
                                uint _S1573 = insertBits_0((&candidate_7)->path, 1U, 21U, 1U);
                                (&candidate_7)->path = _S1573;
                                (&candidate_7)->dir = _S1570.dir;
                                (&candidate_7)->radiance = _S1570.radiance;
                            }
                            else
                            {
                                uint _S1574 = insertBits_0(0U, b_6 + 1U, 5U, 5U);
                                uint _S1575 = insertBits_0(_S1574, 2U, 10U, 2U);
                                (&candidate_7)->path = _S1575;
                            }
                        }
                        Reservoir _S1576 = withEnd(candidate_7, 4U, b_6, _S1571);
                        offer(sel_7, _S1576, _S1571 * make_float3 (scale_3) / make_float3 (density_2));
                    }
                }
            }
            throughput_7 = throughput_6;
            density_4 = density_2;
        }
        bool _S1577;
        bool _S1578;
        bool _S1579;
        bool straight_0;
        bool _S1580;
        bool _S1581;
        bool _S1582;
        bool _S1583;
        bool _S1584;
        bool _S1585;
        bool _S1586;
        bool _S1587;
        bool _S1588;
        bool _S1589;
        bool _S1590;
        bool _S1591;
        bool _S1592;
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
                viewed_1 = _S1485;
            }
            else
            {
                viewed_1 = false;
            }
            uint _S1593 = extractBits_0(_S1251, 15U, 3U);
            uint _S1594 = extractBits_0(_S1251, 18U, 3U);
            uint _S1595 = _slang_select(_S1484, _S1594,_S1593);
            float3  _S1596 = r_8->dir;
            bool refracted_5 = _S1595 == 1U;
            SampleBSDF _S1597 = SampleBSDF_x24init_0(_S1249, _S1249, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_5 = _S1597;
            float3  reconnection_1;
            if(viewed_1)
            {
                uint _S1598 = extractBits_0(_S1251, 22U, 1U);
                bool _S1599 = is_inside_6 != (_S1598 == 1U);
                if(_S1599)
                {
                    return _S1250;
                }
                bool _S1600 = _S1254 == 1U;
                if(_S1600)
                {
                    float3  _S1601 = (fcptHitPosition((_S1266)));
                    throughput_9 = _S1601;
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
                    BSDFMaterial _S1602 = _S1424.material;
                    bool _S1603 = isTranslucent_0(&_S1602);
                    if(_S1603)
                    {
                        refracted_4 = _S1595 == 0U;
                    }
                    else
                    {
                        refracted_4 = false;
                    }
                    if(refracted_4)
                    {
                        float3  _S1604 = throughput_9 - (&ray_2)->origin;
                        float3  _S1605 = _slang_select(_S1600, _S1604,_S1596);
                        wrong_side_0 = (dot_0(_S1425.smooth_n, _S1605) * _S1426) < 0.0f;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    refracted_4 = wrong_side_0;
                }
                if(_S1600)
                {
                    float3  _S1606 = (&ray_2)->origin;
                    FKSurface _S1607 = surface_12;
                    float3  _S1608 = - _S1425.smooth_n;
                    bool _S1609 = is_inside_6 != refracted_4;
                    float3  _S1610 = _slang_select(_S1609, _S1608,_S1425.smooth_n);
                    float3  _S1611 = throughput_9 - (_S1606 + make_float3 (_S1607.geometry_offset) * _S1610);
                    float3  _S1612 = ((((_S1611)) * make_float3(rnorm3df(((_S1611)).x, ((_S1611)).y, ((_S1611)).z))));
                    reconnection_1 = _S1612;
                }
                else
                {
                    reconnection_1 = _S1596;
                }
                if(_S1448)
                {
                    wrong_side_0 = false;
                }
                else
                {
                    bool _S1613 = wrongSide_0(is_inside_6, refracted_4, reconnection_1, surface_12.geometry_n);
                    wrong_side_0 = _S1613;
                }
                if(wrong_side_0)
                {
                    return _S1250;
                }
                float3  _S1614 = throughput_9;
                throughput_9 = reconnection_1;
                b_9 = _S1595;
                wrong_side_0 = false;
                reconnection_1 = _S1614;
            }
            else
            {
                bool _S1615 = !_S1484;
                if(_S1615)
                {
                    SampleBSDF bsdf_sampled_0;
                    SampleBSDF _S1616;
                    if(_S1448)
                    {
                        SampleBSDF _S1617 = (fcptSampleHair((surface_12.hair), (_S1424.material.albedo), (_S1424.material.specular_tint), ((&ray_2)->unit_direction), (surface_12.random_state)));
                        _S1616 = _S1617;
                    }
                    else
                    {
                        SampleBSDF _S1618 = sampleBSDF((&ray_2)->unit_direction, _S1425.smooth_n, _S1424.material, _S1441.x, _S1441.y, surface_12.random_state, _S1501);
                        _S1616 = _S1618;
                    }
                    bsdf_sampled_0 = _S1616;
                    if(_S1448)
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
                            return _S1250;
                        }
                        break;
                    }
                    if(_S1448)
                    {
                        wrong_side_0 = false;
                    }
                    else
                    {
                        bool _S1619 = wrongSide_0(is_inside_6, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, surface_12.geometry_n);
                        wrong_side_0 = _S1619;
                    }
                    if(wrong_side_0)
                    {
                        _S1530 = (_S1424.material.transmission) > 0.0f;
                    }
                    else
                    {
                        _S1530 = false;
                    }
                    if(_S1530)
                    {
                        SampleBSDF _S1620 = sampleBSDF((&bsdf_sampled_0)->unit_direction, surface_12.geometry_n, _S1424.material, _S1441.x, _S1441.y, (&bsdf_sampled_0)->random_state, _S1501);
                        (&bsdf_sampled_0)->unit_direction = _S1620.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S1620.refracted;
                        (&bsdf_sampled_0)->throughput = _S1620.throughput;
                        (&bsdf_sampled_0)->lobe = _S1620.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S1621 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, surface_12.geometry_n)) * surface_12.geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S1621;
                        }
                    }
                    uint _S1622 = (&bsdf_sampled_0)->lobe;
                    float3  _S1623 = (&bsdf_sampled_0)->unit_direction;
                    bool _S1624 = (&bsdf_sampled_0)->refracted;
                    lobe_5 = bsdf_sampled_0;
                    float _S1625 = (&bsdf_sampled_0)->pdf;
                    float _S1626 = _slang_select(wrong_side_0, 0.0f,_S1625);
                    (&lobe_5)->pdf = _S1626;
                    throughput_9 = _S1623;
                    b_9 = _S1622;
                    refracted_4 = _S1624;
                }
                else
                {
                    throughput_9 = _S1596;
                    b_9 = _S1595;
                    wrong_side_0 = false;
                    refracted_4 = refracted_5;
                }
                reconnection_1 = reconnection_0;
            }
            if(viewed_1)
            {
                _S1530 = true;
            }
            else
            {
                _S1530 = _S1484;
            }
            float3  chain_throughput_1;
            if(_S1530)
            {
                if(_S1448)
                {
                    SampleBSDF _S1627 = (fcptConnectHair((surface_12.hair), (_S1424.material.albedo), (_S1424.material.specular_tint), ((&ray_2)->unit_direction), (throughput_9)));
                    lobe_5 = _S1627;
                }
                else
                {
                    float3  _S1628 = (&ray_2)->unit_direction;
                    float3  _S1629 = negate_0(_S1628);
                    float _S1630 = sign_0(_S1426);
                    float3  _S1631 = _S1425.smooth_n * make_float3 (_S1630);
                    float _S1632 = dot_0(_S1631, throughput_9);
                    float _S1633 = _S1424.material.roughness;
                    float _S1634 = _S1633 * _S1633;
                    AnisotropicFrame _S1635 = anisotropicFrame(_S1424.material, _S1631);
                    SheenProfile _S1636 = sheenProfile(_S1629, _S1631, _S1424.material);
                    float3  _S1637 = reflectedHalf(_S1628, throughput_9);
                    bool _S1638 = b_9 == 1U;
                    if(_S1638)
                    {
                        float3  _S1639 = refractedHalf(_S1628, throughput_9, _S1425.smooth_n, _S1441.x, _S1441.y);
                        throughput_10 = _S1639;
                    }
                    else
                    {
                        throughput_10 = _S1637;
                    }
                    bool _S1640 = b_9 == 0U;
                    if(_S1640)
                    {
                        _S1531 = true;
                    }
                    else
                    {
                        _S1531 = b_9 == 6U;
                    }
                    if(_S1531)
                    {
                        float3  _S1641 = sampledHalf(_S1629, _S1631, _S1634, _S1635, surface_12.random_state);
                        throughput_11 = _S1641;
                    }
                    else
                    {
                        throughput_11 = throughput_10;
                    }
                    float _S1642 = _S1441.x;
                    float _S1643 = _S1441.y;
                    Weights _S1644 = lobeWeights(_S1628, _S1629, _S1631, throughput_11, _S1635, _S1636, _S1424.material, _S1642, _S1643);
                    float _S1645 = (F32_abs((_S1426)));
                    float _S1646 = vndfPDF(_S1629, throughput_11, _S1631, _S1645, _S1634, _S1635, _S1644.v_dot_h);
                    switch(b_9)
                    {
                    case 0U:
                        {
                            float _S1647 = diffusePDF(_S1632, _S1645, _S1424.material, _S1644);
                            float3  _S1648 = diffuseBSDF(throughput_9, _S1631, _S1424.material, _S1644);
                            density_6 = _S1647;
                            chain_throughput_1 = _S1648;
                            break;
                        }
                    case 1U:
                        {
                            float _S1649 = refractPDF(dot_0(throughput_9, throughput_11), _S1646, _S1644, _S1642, _S1643);
                            float3  _S1650 = refractBSDF(throughput_9, _S1631, _S1634, _S1635, _S1424.material, _S1644);
                            density_6 = _S1649;
                            chain_throughput_1 = _S1650;
                            break;
                        }
                    case 4U:
                        {
                            float _S1651 = sheenVelvetPDF(_S1632, _S1645, _S1644);
                            float3  _S1652 = sheenVelvetBSDF(throughput_9, _S1629, _S1631, _S1424.material, _S1644);
                            density_6 = _S1651;
                            chain_throughput_1 = _S1652;
                            break;
                        }
                    case 6U:
                        {
                            ToonProfile _S1653 = toonProfile(_S1629, _S1631, _S1424.material);
                            float _S1654 = toonPDF(throughput_9, _S1631, _S1653, _S1644);
                            float3  _S1655 = toonBSDF(throughput_9, _S1631, _S1653, _S1644);
                            density_6 = _S1654;
                            chain_throughput_1 = _S1655;
                            break;
                        }
                    default:
                        {
                            float _S1656 = reflectPDF(_S1646, _S1644);
                            float3  _S1657 = reflectBSDF(throughput_9, _S1631, _S1634, _S1635, _S1644);
                            density_6 = _S1656;
                            chain_throughput_1 = _S1657;
                            break;
                        }
                    }
                    bool _S1658 = density_6 > 0.0f;
                    if(_S1658)
                    {
                        SampleBSDF _S1659 = SampleBSDF_x24init_0(throughput_9, chain_throughput_1, surface_12.random_state, _S1638, b_9, density_6);
                        lobe_5 = _S1659;
                    }
                }
            }
            bool _S1660 = b_9 == 0U;
            if(_S1660)
            {
                _S1531 = true;
            }
            else
            {
                _S1531 = b_9 == 4U;
            }
            if(_S1531)
            {
                _S1577 = true;
            }
            else
            {
                _S1577 = b_9 == 6U;
            }
            if(_S1448)
            {
                _S1578 = false;
            }
            else
            {
                bool _S1661 = !_S1577;
                if(_S1661)
                {
                    bool _S1662 = (_S1424.material.roughness) == 0.0f;
                    if(_S1662)
                    {
                        _S1578 = true;
                    }
                    else
                    {
                        bool _S1663 = b_9 == 1U;
                        if(_S1663)
                        {
                            _S1578 = (_S1441.x) == (_S1441.y);
                        }
                        else
                        {
                            _S1578 = false;
                        }
                    }
                }
                else
                {
                    _S1578 = false;
                }
            }
            bool _S1664 = !_S1448;
            if(_S1664)
            {
                _S1579 = b_9 == 1U;
            }
            else
            {
                _S1579 = false;
            }
            if(_S1579)
            {
                straight_0 = (_S1424.material.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_0)
            {
                _S1580 = _S1664;
            }
            else
            {
                _S1580 = false;
            }
            if(_S1580)
            {
                _S1581 = b_9 == 1U;
            }
            else
            {
                _S1581 = false;
            }
            if(_S1581)
            {
                _S1582 = (_S1441.x) == (_S1441.y);
            }
            else
            {
                _S1582 = false;
            }
            BSDFMaterial _S1665 = _S1424.material;
            bool _S1666 = isTranslucent_0(&_S1665);
            if(_S1666)
            {
                _S1583 = _S1660;
            }
            else
            {
                _S1583 = false;
            }
            if(_S1583)
            {
                _S1584 = (dot_0(throughput_9, surface_12.geometry_n)) < 0.0f;
            }
            else
            {
                _S1584 = false;
            }
            if(nee_0)
            {
                _S1585 = !_S1578;
            }
            else
            {
                _S1585 = false;
            }
            if(_S1585)
            {
                _S1586 = !wrong_side_0;
            }
            else
            {
                _S1586 = false;
            }
            if(_S1586)
            {
                float _S1667 = (&lobe_5)->pdf;
                float3  _S1668 = (&ray_2)->origin;
                float3  _S1669 = _slang_select(_S1453, _S1249,_S1425.smooth_n);
                float3  _S1670 = (&ray_2)->origin;
                FKSurface _S1671 = surface_12;
                float3  _S1672 = - _S1425.smooth_n;
                float3  _S1673 = _slang_select(_S1584, _S1672,_S1425.smooth_n);
                NEEVertex _S1674 = NEEVertex_x24init_0(false, _S1667, _S1668, _S1669, _S1670 + make_float3 (_S1671.geometry_offset) * _S1673);
                nee_vertex_0 = _S1674;
            }
            else
            {
                if(_S1448)
                {
                    _S1587 = true;
                }
                else
                {
                    bool _S1675 = b_9 != 1U;
                    if(_S1675)
                    {
                        _S1587 = true;
                    }
                    else
                    {
                        _S1587 = (_S1441.x) != (_S1441.y);
                    }
                }
                if(_S1587)
                {
                    (&nee_vertex_0)->none = true;
                }
            }
            bool _S1676 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1676)
            {
                if(_S1577)
                {
                    _S1587 = true;
                }
                else
                {
                    _S1587 = ((&lobe_5)->pdf * (&prev_0)->cos / ((&hit_4)->distance * (&hit_4)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S1587 = false;
            }
            bool _S1677 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1677)
            {
                if(_S1577)
                {
                    _S1588 = true;
                }
                else
                {
                    _S1588 = (_S1424.material.roughness) >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1588 = false;
            }
            if(_S1484)
            {
                bool _S1678 = !_S1587;
                if(_S1678)
                {
                    return _S1250;
                }
                bool _S1679 = _S1255 != 1U;
                if(_S1679)
                {
                    _S1589 = _S1255 != 2U;
                }
                else
                {
                    _S1589 = false;
                }
                if(_S1589)
                {
                    float _S1680 = (&lobe_5)->pdf;
                    float _S1681 = _slang_select(nee_0, _S1680,0.0f);
                    float _S1682 = escapeWeight_0(_S1681, _S1596);
                    if(_S1492)
                    {
                        passes_0 = _S1261;
                    }
                    else
                    {
                        passes_0 = false;
                    }
                    float _S1683 = _slang_select(passes_0, _S1682,1.0f);
                    return Shift_x24init_0(throughput_7 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf)) * r_8->radiance * make_float3 (_S1683) / make_float3 (r_8->jac), density_4 * (&lobe_5)->pdf / r_8->jac);
                }
                float3  _S1684 = throughput_7 * make_float3 ((&lobe_5)->pdf);
                float _S1685 = density_4 * (&lobe_5)->pdf;
                throughput_10 = _S1684;
                density_6 = _S1685;
            }
            else
            {
                throughput_10 = throughput_7;
                density_6 = density_4;
            }
            uint _S1686 = (fcptLayers((hit_4)));
            bool _S1687 = _S1686 > 1U;
            if(_S1687)
            {
                _S1589 = (b_9 == 1U) != passes_0;
            }
            else
            {
                _S1589 = false;
            }
            if(viewed_1)
            {
                _S1590 = _S1589;
            }
            else
            {
                _S1590 = false;
            }
            if(_S1590)
            {
                return _S1250;
            }
            if(replay_1)
            {
                _S1591 = b_6 <= _S1265;
            }
            else
            {
                _S1591 = false;
            }
            if(_S1591)
            {
                _S1592 = _S1423;
            }
            else
            {
                _S1592 = false;
            }
            bool _S1688;
            if(_S1592)
            {
                _S1688 = _S1587;
            }
            else
            {
                _S1688 = false;
            }
            bool _S1689;
            if(_S1688)
            {
                _S1689 = true;
            }
            else
            {
                if(viewed_1)
                {
                    _S1689 = !_S1588;
                }
                else
                {
                    _S1689 = false;
                }
            }
            if(_S1689)
            {
                return _S1250;
            }
            if(viewed_1)
            {
                float3  _S1690 = throughput_10 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf));
                float _S1691 = (&lobe_5)->pdf;
                throughput_11 = _S1690;
                sky_pdf_2 = _S1691;
            }
            else
            {
                float3  _S1692 = throughput_10 * max_0((&lobe_5)->throughput, _S1249);
                throughput_11 = _S1692;
                sky_pdf_2 = density_6;
            }
            bool _S1693;
            if(_S1458)
            {
                _S1693 = !_S1472;
            }
            else
            {
                _S1693 = false;
            }
            bool _S1694;
            if(_S1693)
            {
                _S1694 = _S1423;
            }
            else
            {
                _S1694 = false;
            }
            bool _S1695;
            if(_S1694)
            {
                _S1695 = _S1587;
            }
            else
            {
                _S1695 = false;
            }
            if(_S1695)
            {
                chain_0 = here_0;
                uint _S1696 = insertBits_0((&chain_0)->path, b_9, 18U, 3U);
                uint _S1697 = _slang_select(nee_0, 1U,0U);
                uint _S1698 = insertBits_0(_S1696, _S1697, 21U, 1U);
                (&chain_0)->path = _S1698;
                float _S1699 = (&chain_0)->jac * (&lobe_5)->pdf;
                (&chain_0)->jac = _S1699;
                (&chain_0)->dir = throughput_9;
                chain_throughput_1 = throughput_11;
            }
            else
            {
                chain_throughput_1 = chain_throughput_0;
            }
            FKSurface _S1700 = surface_12;
            Vertex _S1701 = Vertex_x24init_0(_S1588, b_9, (&lobe_5)->pdf, (F32_abs((dot_0(surface_12.geometry_n, throughput_9)))), is_inside_6);
            prev_0 = _S1701;
            float _S1702 = (&lobe_5)->pdf;
            bool _S1703 = b_9 == 1U;
            bool _S1704;
            if(_S1703)
            {
                _S1704 = (_S1441.x) == (_S1441.y);
            }
            else
            {
                _S1704 = false;
            }
            float sky_pdf_3 = _slang_select(_S1704, sky_pdf_0,_S1702);
            float _S1705 = _slang_select(_S1448, 0.0f,sky_pdf_3);
            float _S1706 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_5)->pdf))))), (3.14159274101257324f)));
            bool _S1707 = !_S1578;
            float _S1708 = _slang_select(_S1707, _S1706,0.0f);
            float _S1709 = spread_1 + _S1708;
            bool _S1710;
            if(refracted_4)
            {
                _S1710 = !_S1584;
            }
            else
            {
                _S1710 = false;
            }
            bool is_inside_7;
            if(_S1710)
            {
                bool _S1711 = !is_inside_6;
                is_inside_7 = _S1711;
            }
            else
            {
                is_inside_7 = is_inside_6;
            }
            FKSurface _S1712 = surface_12;
            bool _S1713 = boundsVolume_0(&_S1712);
            bool _S1714;
            if(_S1713)
            {
                _S1714 = !_S1589;
            }
            else
            {
                _S1714 = false;
            }
            if(_S1714)
            {
                FKSurface faced_2 = surface_12;
                float3  _S1715 = - _S1700.geometry_n;
                float3  _S1716 = _slang_select(turned_1, _S1715,_S1700.geometry_n);
                (&faced_2)->geometry_n = _S1716;
                FKMedium _S1717 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S1718 = (fcptOutsideMedium((hit_4)));
                FKSurface _S1719 = faced_2;
                FKMedium _S1720 = _S1717;
                FKMedium _S1721 = _S1718;
                MediumSides _S1722 = mediumSides_0(&_S1719, &_S1720, filling_2, (&ray_2)->unit_direction, &_S1721);
                bool _S1723 = ((dot_0(throughput_9, _S1700.geometry_n)) > 0.0f) == ((dot_0(_S1700.geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S1724 = _slang_select(_S1723, _S1722.front.scatter,_S1722.behind.scatter);
                scatter_in_0 = _S1724;
                float3  _S1725 = _slang_select(_S1723, _S1722.front.extinction,_S1722.behind.extinction);
                extinction_in_0 = _S1725;
                float _S1726 = _slang_select(_S1723, _S1722.front.g,_S1722.behind.g);
                g_in_0 = _S1726;
                uint _S1727 = _S1722.fillings.x;
                uint _S1728 = _S1722.fillings.y;
                uint _S1729 = _slang_select(_S1723, _S1728,_S1727);
                bool _S1730 = (fcptVaryingUsed());
                uint _S1731 = _slang_select(_S1730, _S1729,4294967295U);
                filling_2 = _S1731;
            }
            (&ray_2)->unit_direction = throughput_9;
            bool _S1732 = !_S1589;
            if(_S1732)
            {
                FKSurface _S1733 = surface_12;
                float _S1734 = _slang_select(straight_0, 0.0f,_S1733.geometry_offset);
                float3  _S1735 = - _S1425.smooth_n;
                bool _S1736 = is_inside_7 != _S1584;
                float3  _S1737 = _slang_select(_S1736, _S1735,_S1425.smooth_n);
                float3  _S1738 = (&ray_2)->origin + make_float3 (_S1734) * _S1737;
                (&ray_2)->origin = _S1738;
            }
            throughput_10 = throughput_11;
            chain_throughput_0 = chain_throughput_1;
            density_6 = sky_pdf_2;
            passes_0 = _S1589;
            viewed_1 = _S1582;
            sky_pdf_2 = _S1705;
            spread_4 = _S1709;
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
        float density_7;
        if(_S1458)
        {
            if(_S1391)
            {
                float3  _S1739 = throughput_10 * emission_1;
                Reservoir candidate_8 = chain_0;
                uint _S1740 = extractBits_0((&chain_0)->path, 10U, 2U);
                bool _S1741 = _S1740 == 1U;
                if(_S1741)
                {
                    float3  _S1742 = safeDivide(_S1739, chain_throughput_0);
                    (&candidate_8)->radiance = _S1742;
                }
                Reservoir _S1743 = withEnd(candidate_8, 2U, b_6, _S1739);
                offer(sel_7, _S1743, _S1739 * make_float3 (scale_3) / make_float3 (density_6));
            }
            if(_S1391)
            {
                refracted_4 = true;
            }
            else
            {
                refracted_4 = scatter_2;
            }
            if(refracted_4)
            {
                float _S1744 = survivalProbability(abs_0(throughput_10), density_6);
                density_7 = _S1744;
            }
            else
            {
                density_7 = 1.0f;
            }
            uint _S1745 = stream(_S1277, b_6 + 128U);
            Random _S1746 = pcg(_S1745);
            bool _S1747 = density_7 < (_S1746.value);
            if(_S1747)
            {
                wrong_side_0 = true;
            }
            else
            {
                uint _S1748 = (fcptMaxBounces());
                wrong_side_0 = b_6 >= _S1748;
            }
            if(wrong_side_0)
            {
                break;
            }
            float _S1749 = density_6 * density_7;
            density_7 = _S1749;
        }
        else
        {
            density_7 = density_6;
        }
        uint _S1750 = layer_0 ^ 1U;
        uint _S1751 = _slang_select(passes_0, _S1750,0U);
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
            uint _S1752 = b_9 + 1U;
            b_6 = _S1752;
            layer_0 = _S1751;
            continue;
        }
        FKRay _S1753 = ray_2;
        float _S1754 = distance_1(reconnection_0, (&ray_2)->origin) * 1.0010000467300415f;
        if(replay_1)
        {
            refracted_4 = _S1485;
        }
        else
        {
            refracted_4 = false;
        }
        if(refracted_4)
        {
            wrong_side_0 = _S1254 == 1U;
        }
        else
        {
            wrong_side_0 = false;
        }
        float _S1755 = _slang_select(wrong_side_0, _S1754,4.294967296e+09f);
        bool _S1756 = !_S1448;
        if(straight_0)
        {
            _S1530 = true;
        }
        else
        {
            _S1530 = _S1448;
        }
        FKHit _S1757;
        if(_S1530)
        {
            _S1757 = hit_4;
        }
        else
        {
            _S1757 = _S1502;
        }
        FKHit _S1758 = (fcptTraverseInstanceBVH((_S1753), (_S1398), (_S1755), (_S1756), (_S1757), (viewed_1)));
        hit_4 = _S1758;
        if(replay_1)
        {
            _S1531 = _S1485;
        }
        else
        {
            _S1531 = false;
        }
        if(_S1531)
        {
            _S1577 = _S1254 == 1U;
        }
        else
        {
            _S1577 = false;
        }
        if(_S1577)
        {
            _S1578 = ((&hit_4)->instance_index) == (_S1266.instance_index);
        }
        else
        {
            _S1578 = false;
        }
        if(_S1578)
        {
            _S1579 = ((&hit_4)->triangle_index) == (_S1266.triangle_index);
        }
        else
        {
            _S1579 = false;
        }
        if(_S1579)
        {
            (&hit_4)->uv = _S1266.uv;
            float _S1759 = distance_1(reconnection_0, (&ray_2)->origin);
            (&hit_4)->distance = _S1759;
        }
        if(replay_1)
        {
            _S1580 = _S1485;
        }
        else
        {
            _S1580 = false;
        }
        if(_S1580)
        {
            _S1581 = _S1254 == 3U;
        }
        else
        {
            _S1581 = false;
        }
        if(_S1581)
        {
            _S1582 = ((&hit_4)->instance_index) != 4294967295U;
        }
        else
        {
            _S1582 = false;
        }
        if(_S1582)
        {
            return _S1250;
        }
        Reservoir _S1760 = chain_0;
        uint _S1761 = filling_2;
        for(;;)
        {
            bool _S1762 = (fcptVaryingUsed());
            if(_S1762)
            {
                _S1583 = _S1761 != 4294967295U;
            }
            else
            {
                _S1583 = false;
            }
            float _S1763;
            if(_S1583)
            {
                float _S1764 = (fcptMajorant((_S1761)));
                _S1763 = _S1764;
            }
            else
            {
                _S1763 = (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f;
            }
            if(replay_1)
            {
                _S1584 = _S1485;
            }
            else
            {
                _S1584 = false;
            }
            if(_S1584)
            {
                _S1585 = _S1254 == 1U;
            }
            else
            {
                _S1585 = false;
            }
            if(_S1585)
            {
                _S1586 = _S1763 > 0.0f;
            }
            else
            {
                _S1586 = false;
            }
            if(_S1586)
            {
                ended_0 = _S1250;
                sky_pdf_1 = sky_pdf_2;
                spread_2 = spread_4;
                width_4 = width_3;
                density_3 = density_7;
                throughput_11 = throughput_10;
                b_9 = b_6;
                _S1587 = true;
                break;
            }
            bool _S1765 = (&prev_0)->rough;
            if(_S1765)
            {
                _S1587 = !(_S1763 > 0.0f);
            }
            else
            {
                _S1587 = false;
            }
            (&prev_0)->rough = _S1587;
            uint _S1766 = b_6 + 320U;
            bool _S1767 = b_6 == 4294967295U;
            uint _S1768 = _slang_select(_S1767, 384U,_S1766);
            uint _S1769 = stream(_S1277, _S1768);
            uint tracking_1 = _S1769;
            weight_1 = throughput_3;
            glowed_0 = _S1249;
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
                    _S1248 = int(2);
                    break;
                }
                uint _S1770 = b_9 + 320U;
                bool _S1771 = b_9 == 4294967295U;
                uint _S1772 = _slang_select(_S1771, 384U,_S1770);
                uint _S1773 = stream(_S1277, _S1772);
                Random _S1774 = pcg(_S1773);
                float _S1775 = - (F32_log((1.0f - _S1774.value))) / _S1763;
                if(_S1583)
                {
                    float3  _S1776 = (&ray_2)->origin;
                    float3  _S1777 = (&ray_2)->unit_direction;
                    float _S1778 = (&hit_4)->distance;
                    uint _S1779 = _slang_select(_S1771, 0U,b_9);
                    uint _S1780 = (&prev_0)->lobe;
                    uint _S1781 = _slang_select(_S1771, 3U,_S1780);
                    float _S1782 = (fcptTrackMedium((_S1761), (_S1776), (_S1777), (_S1778), (&tracking_1), (&weight_1), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1779), (_S1781), (_S1771)));
                    spread_3 = _S1782;
                }
                else
                {
                    spread_3 = _S1775;
                }
                bool _S1783 = !(spread_3 < ((&hit_4)->distance));
                if(_S1783)
                {
                    _S1248 = int(2);
                    break;
                }
                if(_S1583)
                {
                    _S1588 = _S1458;
                }
                else
                {
                    _S1588 = false;
                }
                if(_S1588)
                {
                    float3  _S1784 = throughput_11 * glowed_0 / make_float3 (density_3);
                    float3  _S1785 = sel_7->glow + _S1784;
                    sel_7->glow = _S1785;
                }
                else
                {
                }
                glowed_0 = _S1249;
                uint b_10 = b_9 + 1U;
                float3  _S1786 = (&ray_2)->origin + make_float3 (spread_3) * (&ray_2)->unit_direction;
                (&ray_2)->origin = _S1786;
                float3  _S1787 = flightWeight_0(scatter_in_0, extinction_in_0, _S1763, spread_3, true);
                float3  _S1788 = weight_1;
                float3  _S1789 = _slang_select(_S1583, _S1788,_S1787);
                float3  throughput_12 = throughput_11 * _S1789;
                uint _S1790 = stream(_S1277, b_10 + 320U);
                tracking_1 = _S1790;
                weight_1 = throughput_3;
                float width_7 = width_4 + spread_2 * spread_3;
                float _S1791 = spread_2 + 3.14159274101257324f;
                if(_S1458)
                {
                    _S1589 = true;
                }
                else
                {
                    bool _S1792 = b_10 == _S1265;
                    if(_S1792)
                    {
                        _S1589 = !_S1583;
                    }
                    else
                    {
                        _S1589 = false;
                    }
                }
                TreeSample light_4;
                if(_S1589)
                {
                    float3  _S1793 = (&ray_2)->origin;
                    float3  _S1794 = (&ray_2)->unit_direction;
                    float3  _S1795 = (&ray_2)->unit_direction;
                    uint _S1796 = stream(_S1277, b_10 + 64U);
                    float3  _S1797 = extinction_in_0;
                    float3  _S1798 = extinction_in_0;
                    uint2  _S1799 = make_uint2 (_S1761);
                    float3  _S1800 = (&ray_2)->unit_direction;
                    uint _S1801 = arrivalLobe_0(b_10, (&prev_0)->lobe);
                    FKHit _S1802 = _S1502;
                    ShadowContext _S1803 = ShadowContext_x24init_0(_S1797, _S1798, _S1799, _S1800, b_10, _S1801, false, spread_3, width_7, &_S1802, false);
                    ShadowContext _S1804 = _S1803;
                    TreeSample _S1805 = sampleLightTree_0(_S1793, _S1794, _S1795, 0.0f, true, _S1796, &_S1804);
                    light_4 = _S1805;
                }
                else
                {
                    light_4 = _S1499;
                }
                float _S1806 = phaseHG_0(g_in_0, dot_0((&ray_2)->unit_direction, light_4.dir));
                uint _S1807 = (fcptMaxBounces());
                bool _S1808 = b_10 < _S1807;
                if(_S1808)
                {
                    _S1590 = (light_4.density) > 0.0f;
                }
                else
                {
                    _S1590 = false;
                }
                float _S1809 = _slang_select(_S1590, _S1806,0.0f);
                float3  _S1810 = throughput_12 * light_4.radiance;
                float _S1811 = powerHeuristic(light_4.density, _S1809);
                float3  _S1812 = _S1810 * make_float3 (_S1806 * _S1811);
                float3  _S1813 = _slang_select(_S1589, _S1812,_S1249);
                if(replay_1)
                {
                    _S1591 = b_10 == _S1265;
                }
                else
                {
                    _S1591 = false;
                }
                if(_S1591)
                {
                    bool _S1814 = _S1254 == 2U;
                    if(_S1814)
                    {
                        float _S1815 = resamplingTarget(_S1813);
                        _S1592 = _S1815 > 0.0f;
                    }
                    else
                    {
                        _S1592 = false;
                    }
                    if(_S1592)
                    {
                        Shift _S1816 = Shift_x24init_0(_S1813, 1.0f);
                        _S1248 = int(1);
                        ended_0 = _S1816;
                        spread_3 = _S1791;
                        width_5 = width_7;
                        throughput_9 = throughput_12;
                        b_7 = b_10;
                        break;
                    }
                    _S1248 = int(1);
                    ended_0 = _S1250;
                    spread_3 = _S1791;
                    width_5 = width_7;
                    throughput_9 = throughput_12;
                    b_7 = b_10;
                    break;
                }
                if(_S1458)
                {
                    Reservoir candidate_9 = _S1760;
                    uint _S1817 = extractBits_0(_S1760.path, 10U, 2U);
                    bool _S1818 = _S1817 == 1U;
                    if(_S1818)
                    {
                        float3  _S1819 = safeDivide(_S1813, chain_throughput_0);
                        (&candidate_9)->radiance = _S1819;
                    }
                    else
                    {
                        uint _S1820 = insertBits_0(0U, b_10 + 1U, 5U, 5U);
                        uint _S1821 = insertBits_0(_S1820, 2U, 10U, 2U);
                        (&candidate_9)->path = _S1821;
                    }
                    Reservoir _S1822 = withEnd(candidate_9, 0U, b_10, _S1813);
                    offer(sel_7, _S1822, _S1813 * make_float3 (scale_3) / make_float3 (density_3));
                    float _S1823 = survivalProbability(abs_0(throughput_12), density_3);
                    uint _S1824 = stream(_S1277, b_10 + 128U);
                    Random _S1825 = pcg(_S1824);
                    bool _S1826 = _S1823 < (_S1825.value);
                    if(_S1826)
                    {
                        _S1592 = true;
                    }
                    else
                    {
                        uint _S1827 = (fcptMaxBounces());
                        _S1592 = b_10 >= _S1827;
                    }
                    if(_S1592)
                    {
                        _S1248 = int(1);
                        ended_0 = _S1250;
                        spread_3 = _S1791;
                        width_5 = width_7;
                        throughput_9 = throughput_12;
                        b_7 = b_10;
                        break;
                    }
                    float _S1828 = density_3 * _S1823;
                    density_3 = _S1828;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S1829 = stream(_S1277, b_10);
                float3  _S1830 = samplePhase_0(g_in_0, (&ray_2)->unit_direction, _S1829, &phase_pdf_1);
                (&ray_2)->unit_direction = _S1830;
                NEEVertex _S1831 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_2)->origin, _S1249, (&ray_2)->origin);
                nee_vertex_0 = _S1831;
                Vertex _S1832 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_5);
                prev_0 = _S1832;
                float _S1833 = (&prev_0)->pdf;
                FKRay _S1834 = ray_2;
                FKHit _S1835 = (fcptTraverseInstanceBVH((_S1834), (true), (4.294967296e+09f), (false), (_S1502), (false)));
                hit_4 = _S1835;
                b_9 = b_10;
                throughput_11 = throughput_12;
                spread_2 = _S1791;
                width_4 = width_7;
                sky_pdf_1 = _S1833;
            }
            if(_S1248 != int(2))
            {
                spread_2 = spread_3;
                width_4 = width_5;
                throughput_11 = throughput_9;
                b_9 = b_7;
                _S1587 = true;
                break;
            }
            ended_0 = _S1250;
            _S1587 = false;
            break;
        }
        if(_S1587)
        {
            return ended_0;
        }
        if(viewed_1)
        {
            _S1588 = b_9 == b_6;
        }
        else
        {
            _S1588 = false;
        }
        bool _S1836 = ((&hit_4)->instance_index) == 4294967295U;
        if(_S1836)
        {
            bool _S1837 = !(&nee_vertex_0)->none;
            float _S1838 = _slang_select(_S1837, sky_pdf_1,0.0f);
            float _S1839 = escapeWeight_0(_S1838, (&ray_2)->unit_direction);
            float3  _S1840 = environment_0((&ray_2)->unit_direction, b_9, (&prev_0)->lobe);
            float3  _S1841 = throughput_11 * _S1840;
            if(replay_1)
            {
                bool _S1842 = b_9 == _S1265;
                if(_S1842)
                {
                    passes_0 = _S1254 == 3U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    return Shift_x24init_0(_S1841 * make_float3 (_S1839) / make_float3 (r_8->jac), density_3 / r_8->jac);
                }
                if(_S1264)
                {
                    passes_0 = _S1261;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = b_9 == _S1252;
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
                    return Shift_x24init_0(_S1841 * make_float3 (_S1839), 1.0f);
                }
                return _S1250;
            }
            Reservoir candidate_10 = chain_0;
            uint _S1843 = extractBits_0((&chain_0)->path, 10U, 2U);
            bool _S1844 = _S1843 == 1U;
            if(_S1844)
            {
                uint _S1845 = extractBits_0((&chain_0)->path, 5U, 5U);
                bool _S1846 = _S1845 == b_9;
                float _S1847 = _slang_select(_S1846, 1.0f,_S1839);
                float3  _S1848 = safeDivide(_S1841 * make_float3 (_S1847), chain_throughput_0);
                (&candidate_10)->radiance = _S1848;
            }
            else
            {
                bool _S1849 = (&prev_0)->rough;
                if(_S1849)
                {
                    uint _S1850 = insertBits_0(0U, b_9 + 1U, 5U, 5U);
                    uint _S1851 = insertBits_0(_S1850, 3U, 10U, 2U);
                    uint _S1852 = insertBits_0(_S1851, (&prev_0)->lobe, 15U, 3U);
                    bool _S1853 = (&prev_0)->inside;
                    uint _S1854 = _slang_select(_S1853, 1U,0U);
                    uint _S1855 = insertBits_0(_S1852, _S1854, 22U, 1U);
                    (&candidate_10)->path = _S1855;
                    (&candidate_10)->jac = (&prev_0)->pdf;
                    (&candidate_10)->dir = (&ray_2)->unit_direction;
                }
            }
            float3  _S1856 = _S1841 * make_float3 (_S1839);
            Reservoir _S1857 = withEnd(candidate_10, 3U, b_9, _S1856);
            offer(sel_7, _S1857, _S1856 * make_float3 (scale_3) / make_float3 (density_3));
            break;
        }
        float3  _S1858 = (&ray_2)->origin + make_float3 ((&hit_4)->distance) * (&ray_2)->unit_direction;
        (&ray_2)->origin = _S1858;
        bool _S1859 = (fcptVaryingUsed());
        if(_S1859)
        {
            _S1589 = filling_2 != 4294967295U;
        }
        else
        {
            _S1589 = false;
        }
        if(_S1589)
        {
            if(_S1458)
            {
                float3  _S1860 = throughput_11 * glowed_0 / make_float3 (density_3);
                float3  _S1861 = sel_7->glow + _S1860;
                sel_7->glow = _S1861;
            }
            float3  _S1862 = throughput_11 * weight_1;
            throughput_9 = _S1862;
        }
        else
        {
            float3  _S1863 = flightWeight_0(scatter_in_0, extinction_in_0, (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f, (&hit_4)->distance, false);
            float3  _S1864 = throughput_11 * _S1863;
            throughput_9 = _S1864;
        }
        float _S1865 = width_4 + spread_2 * (&hit_4)->distance;
        viewed_0 = _S1588;
        width_3 = _S1865;
        throughput_2 = throughput_9;
        density_2 = density_3;
        sky_pdf_0 = sky_pdf_1;
        spread_1 = spread_2;
        uint _S1752 = b_9 + 1U;
        b_6 = _S1752;
        layer_0 = _S1751;
    }
    return _S1250;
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
    Random _S1866 = pcg(state_3);
    Random _S1867 = pcg(_S1866.state);
    float _S1868 = 6.28318548202514648f * _S1866.value;
    float _S1869 = (F32_sqrt((-2.0f * clamp_1((F32_log((_S1867.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S1867.state, _S1869 * (F32_cos((_S1868))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_4, float3  value_2)
{
    RandomSphere _S1870;
    (&_S1870)->state = state_4;
    (&_S1870)->value = value_2;
    return _S1870;
}

__device__ RandomSphere random_sphere(uint state_5)
{
    Random _S1871 = normal_distribution(state_5);
    Random _S1872 = normal_distribution(_S1871.state);
    Random _S1873 = normal_distribution(_S1872.state);
    float3  _S1874 = make_float3 (_S1871.value, _S1872.value, _S1873.value);
    float3  _S1875 = ((((_S1874)) * make_float3(rnorm3df(((_S1874)).x, ((_S1874)).y, ((_S1874)).z))));
    return RandomSphere_x24init_0(_S1873.state, _S1875);
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_12)
{
    float3  _S1876 = p1_0 - p0_0;
    float3  _S1877 = p2_0 - p0_0;
    float2  _S1878 = uv1_0 - uv0_0;
    float2  _S1879 = uv2_0 - uv0_0;
    float _S1880 = _S1878.x;
    float _S1881 = _S1879.y;
    float _S1882 = _S1878.y;
    float _S1883 = _S1879.x;
    float _S1884 = _S1880 * _S1881 - _S1882 * _S1883;
    float _S1885 = 1.0f / _S1884;
    float3  t_24 = (_S1876 * make_float3 (_S1881) - _S1877 * make_float3 (_S1882)) * make_float3 (_S1885);
    float3  _S1886 = (_S1877 * make_float3 (_S1880) - _S1876 * make_float3 (_S1883)) * make_float3 (_S1885);
    float3  _S1887 = t_24 - n_12 * make_float3 (dot_0(n_12, t_24));
    float3  _S1888 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_12);
    bool _S1889 = (dot_0(_S1887, _S1887)) > 0.0f;
    float3  _S1890 = _slang_select(_S1889, _S1887,_S1888);
    float3  _S1891 = ((((_S1890)) * make_float3(rnorm3df(((_S1890)).x, ((_S1890)).y, ((_S1890)).z))));
    bool _S1892 = (dot_0(cross_0(n_12, _S1891), _S1886)) > 0.0f;
    float3  t_25;
    if(_S1892)
    {
        float3  _S1893 = negate_0(_S1891);
        t_25 = _S1893;
    }
    else
    {
        t_25 = _S1891;
    }
    float3  _S1894 = cross_0(n_12, t_25);
    return makeMatrix<float, 3, 3> (t_25, _S1894, n_12);
}

__device__ float3  tangentToWorldNormalMap(float3  v_10, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_10, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_4, float3  uvw_0, float3  position_1)
{
    float3  _S1895 = t1_0 - t0_0;
    float3  _S1896 = t2_2 - t0_0;
    float3  _S1897 = t2_2 - t1_0;
    float _S1898 = (F32_min((length_0(_S1895)), ((F32_min((length_0(_S1896)), (length_0(_S1897)))))));
    float3  _S1899 = make_float3 (distance_1(position_1, t0_0), distance_1(position_1, t1_0), distance_1(position_1, t2_2));
    float3  _S1900 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S1901 = dot_0(geometry_n_4, _S1900);
    float3  _S1902 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S1903 = dot_0(geometry_n_4, _S1902);
    float3  _S1904 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S1905 = acos_0(abs_0(make_float3 (_S1901, _S1903, dot_0(geometry_n_4, _S1904))));
    float3  _S1906 = clamp_2(tan_0(_S1905), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_1(dot_0(_S1899 * _S1906, uvw_0), 0.0f, _S1898 * 0.125f);
}

__device__ float3  straightThrough(BSDFMaterial material_21)
{
    return make_float3 (material_21.transmission * (1.0f - material_21.metallic)) * sqrt_0(material_21.albedo);
}

__device__ float hairRow(float3  in_dir_10, float3  t_26, float3  out_dir_3, uint p_15, float w_19, float alpha_10, uint nt_0)
{
    uint _S1907 = p_15 % 4U;
    float _S1908 = w_19 * HAIR_WIDTHS_0[_S1907];
    float _S1909 = (F32_asin((clamp_1(dot_0(out_dir_3, t_26), -1.0f, 1.0f)))) - (F32_asin((clamp_1(dot_0(in_dir_10, t_26), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S1907] * alpha_10;
    return ((F32_asinh((_S1909 / _S1908))) / (F32_asinh((3.14159274101257324f / _S1908))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_11, float3  t_27, float3  out_dir_4, uint np_0)
{
    float3  _S1910 = worldToTangent(out_dir_4, t_27);
    float3  _S1911 = worldToTangent(in_dir_11, t_27);
    return (F32_frac((((F32_atan2((_S1910.z), (_S1910.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S1911.z), (1.17549435082228751e-38f - _S1911.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_12, float3  t_28, uint p_16, float row_0, float column_0, float w_20, float alpha_11, uint nt_1, uint np_1)
{
    float3  _S1912 = worldToTangent(in_dir_12, t_28);
    uint _S1913 = p_16 % 4U;
    float _S1914 = w_20 * HAIR_WIDTHS_0[_S1913];
    float _S1915 = (F32_asin((clamp_1(dot_0(in_dir_12, t_28), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S1913] * alpha_11 + _S1914 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S1914))))));
    float _S1916 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S1912.z), (1.17549435082228751e-38f - _S1912.x)));
    float _S1917 = (F32_cos((_S1915)));
    float3  _S1918 = tangentToWorld(make_float3 (_S1917 * (F32_cos((_S1916))), (F32_sin((_S1915))), _S1917 * (F32_sin((_S1916)))), t_28);
    return _S1918;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_13, BSDFMaterial material_22, float coverage_1)
{
    float3  _S1919;
    if((material_22.ior) == 1.0f)
    {
        float3  _S1920 = straightThrough(material_22);
        _S1919 = _S1920;
    }
    else
    {
        _S1919 = make_float3 (0.0f);
    }
    return _S1919 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ Shift walk_hook(Domain dom_8, Reservoir r_9, bool replay_2, float scale_4, Selection * sel_8)
{
    Domain _S1921 = dom_8;
    Reservoir _S1922 = r_9;
    Shift _S1923 = walk_0(&_S1921, &_S1922, replay_2, scale_4, sel_8);
    return _S1923;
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
