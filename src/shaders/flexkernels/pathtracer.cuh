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
    float _S271 = dot_0(toward_0, toward_0);
    return 2.0f * probability_0 * _S271 * (F32_sqrt((_S271))) / (F32_abs((dot_0(normal_2, toward_0))));
}

static __device__ float lightPdf_0(float3  origin_3, float3  smooth_n_1, float3  start_5, uint j_0, float3  light_point_0)
{
    bool _S272 = j_0 == 4294967295U;
    if(_S272)
    {
        return 0.0f;
    }
    uint4  _S273 = (fcptLightTrail((j_0)));
    uint2  _S274 = uint2 {_S273.x, _S273.y};
    uint n_0 = 0U;
    uint2  trail_0 = _S274;
    float probability_1 = 1.0f;
    for(;;)
    {
        uint4  _S275 = (fcptLightNode((n_0)));
        if((_S275.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S276 = (fcptLightSecond((n_0)));
        uint _S277 = n_0 + 1U;
        LightNode _S278 = (fcptLightBounds((_S277)));
        LightNode _S279 = (fcptLightBounds((_S276)));
        uint _S280 = trail_0.x;
        uint _S281 = _S280 & 1U;
        float _S282 = childShare(_S278, _S279, origin_3, smooth_n_1, _S281);
        float probability_2 = probability_1 * _S282;
        bool _S283 = _S281 == 1U;
        uint _S284 = _slang_select(_S283, _S276,_S277);
        uint _S285 = trail_0.y;
        uint2  _S286 = make_uint2 ((_S280 >> 1U) | (_S285 << 31U), _S285 >> 1U);
        n_0 = _S284;
        trail_0 = _S286;
        probability_1 = probability_2;
    }
    bool _S287 = (fcptSlotLeaf((n_0), (j_0)));
    bool _S288 = !_S287;
    bool _S289;
    if(_S288)
    {
        _S289 = true;
    }
    else
    {
        LightNode _S290 = (fcptLightBounds((n_0)));
        float _S291 = importance(_S290, origin_3, smooth_n_1);
        _S289 = !(_S291 > 0.0f);
    }
    if(_S289)
    {
        _S289 = true;
    }
    else
    {
        bool _S292 = (dot_0(smooth_n_1, smooth_n_1)) > 0.0f;
        if(_S292)
        {
            _S289 = !((dot_0(smooth_n_1, light_point_0 - origin_3)) > 0.0f);
        }
        else
        {
            _S289 = false;
        }
    }
    if(_S289)
    {
        return 0.0f;
    }
    uint4  _S293 = (fcptLightNode((n_0)));
    bool _S294 = (_S293.x) == 2U;
    if(_S294)
    {
        FKLight _S295 = (fcptLight((_S293.y)));
        float _S296 = sphereDensity(_S295.position, _S295.variance, start_5);
        return probability_1 * _S296;
    }
    uint _S297 = _S293.y;
    uint _S298 = (fcptTriangleOffset((_S297)));
    Matrix<float, 3, 3>  _S299 = (fcptWorldTriangle((_S297), (_S298 + _S293.z)));
    float _S300 = solidAngle(probability_1, cross_0(_S299.rows[int(1)] - _S299.rows[int(0)], _S299.rows[int(2)] - _S299.rows[int(0)]), light_point_0 - start_5);
    return _S300;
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
    Random _S301;
    (&_S301)->state = state_0;
    (&_S301)->value = value_0;
    return _S301;
}

__device__ Random pcg(uint state_1)
{
    uint _S302 = hash(state_1);
    float value_1 = float(_S302 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S302, value_1);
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
    uint2  _S303 = (fcptEnvironmentCdfSize());
    uint2  _S304 = _S303 - make_uint2 (1U, 0U);
    float3  _S305 = skyFrame_0(dir_3);
    float2  _S306 = make_float2 ((F32_atan2((- _S305.z), (- _S305.x))) / 6.28318548202514648f + 0.5f, (F32_acos((clamp_1(_S305.y, -1.0f, 1.0f)))) / 3.14159274101257324f);
    float2  _S307 = make_float2 ((float)_S304.x, (float)_S304.y);
    float2  _S308 = _S306 * _S307;
    uint2  _S309 = make_uint2 ((uint)_S308.x, (uint)_S308.y);
    uint2  _S310 = min_0(_S309, _S304 - make_uint2 (1U));
    float4  _S311 = (fcptEnvironmentCdf((_S310)));
    float _S312 = _S311.y;
    uint _S313 = _S304.x;
    float4  _S314 = (fcptEnvironmentCdf((make_uint2 (_S313, _S310.y))));
    float _S315 = _S312 * _S314.y;
    return _S315 * float(_S313 * _S304.y) / (19.73921012878417969f * length_1(float2 {_S305.x, _S305.z}));
}

static __device__ float3  negate_0(float3  x_13)
{
    return - x_13;
}

static __device__ float sign_0(float e_1)
{
    bool _S316 = e_1 < 0.0f;
    float _S317 = _slang_select(_S316, -1.0f,0.0f);
    bool _S318 = e_1 > 0.0f;
    float _S319 = _slang_select(_S318, 1.0f,_S317);
    return _S319;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S320;
    (&_S320)->tangent = tangent_0;
    (&_S320)->alphas = alphas_0;
    return _S320;
}

__device__ float3  tangentToWorld(float3  v_0, float3  n_1)
{
    float3  a_1 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S321 = (F32_abs((dot_0(n_1, a_1)))) > 0.9999847412109375f;
    float3  a_2;
    if(_S321)
    {
        float3  _S322 = make_float3 (1.0f, 0.0f, 0.0f);
        a_2 = _S322;
    }
    else
    {
        a_2 = a_1;
    }
    float3  _S323 = cross_0(n_1, a_2);
    float3  _S324 = ((((_S323)) * make_float3(rnorm3df(((_S323)).x, ((_S323)).y, ((_S323)).z))));
    float3  _S325 = cross_0(n_1, _S324);
    return make_float3 (v_0.x) * _S324 + make_float3 (v_0.y) * n_1 + make_float3 (v_0.z) * _S325;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_0, float3  n_i_0)
{
    float _S326 = material_0.roughness;
    float _S327 = _S326 * _S326;
    bool _S328 = (material_0.anisotropy) == 0.0f;
    bool _S329;
    if(_S328)
    {
        _S329 = true;
    }
    else
    {
        _S329 = !(_S327 > 0.0f);
    }
    if(_S329)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    float3  _S330 = material_0.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_0.tangent));
    float3  _S331 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
    bool _S332 = (dot_0(_S330, _S330)) > 0.0f;
    float3  _S333 = _slang_select(_S332, _S330,_S331);
    float3  _S334 = ((((_S333)) * make_float3(rnorm3df(((_S333)).x, ((_S333)).y, ((_S333)).z))));
    float _S335 = 6.28318548202514648f * material_0.anisotropic_rotation;
    float _S336 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_0.anisotropy))))));
    float _S337 = 1.0f / _S336;
    bool _S338 = (material_0.anisotropy) < 0.0f;
    float _S339 = _slang_select(_S338, _S337,_S336);
    return AnisotropicFrame_x24init_0(_S334 * make_float3 ((F32_cos((_S335)))) + cross_0(n_i_0, _S334) * make_float3 ((F32_sin((_S335)))), make_float2 (_S327 / _S339, _S327 * _S339));
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S340;
    (&_S340)->on = on_0;
    (&_S340)->albedo = albedo_0;
    return _S340;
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
    SheenProfile _S341 = SheenProfile_x24init_0(false, 0.0f);
    float _S342 = rgb_to_greyscale(material_1.sheen);
    bool _S343 = _S342 > 0.0f;
    SheenProfile profile_0;
    if(_S343)
    {
        float _S344 = clamp_1((F32_sqrt(((F32_max((dot_0(n_i_1, v_1)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S345 = (U32_min((uint(_S344)), (22U)));
        float _S346 = (F32_sqrt((0.05000000074505806f)));
        float _S347 = (F32_sqrt((0.00999999977648258f)));
        bool _S348 = (material_1.velvet) > 0.0f;
        float _S349 = _slang_select(_S348, _S347,_S346);
        float _S350 = (clamp_1((F32_sqrt(((F32_max((material_1.sheen_roughness), (0.0f)))))), _S349, 1.0f) - _S349) / (1.0f - _S349) * 23.0f;
        uint _S351 = (U32_min((uint(_S350)), (22U)));
        uint _S352 = _S345 * 24U + _S351;
        float _S353 = _S344 - float(_S345);
        float _S354 = _S350 - float(_S351);
        if(_S348)
        {
            uint _S355 = _S352 + 24U;
            float _S356 = VELVET_ALBEDO_0[_S352] + (VELVET_ALBEDO_0[_S355] - VELVET_ALBEDO_0[_S352]) * _S353;
            uint _S357 = _S352 + 1U;
            float _S358 = VELVET_ALBEDO_0[_S357] + (VELVET_ALBEDO_0[_S355 + 1U] - VELVET_ALBEDO_0[_S357]) * _S353;
            SheenProfile _S359 = SheenProfile_x24init_0(true, _S356 + (_S358 - _S356) * _S354);
            profile_0 = _S359;
        }
        else
        {
            uint _S360 = _S352 + 24U;
            float _S361 = SHEEN_ALBEDO_0[_S352] + (SHEEN_ALBEDO_0[_S360] - SHEEN_ALBEDO_0[_S352]) * _S353;
            uint _S362 = _S352 + 1U;
            float _S363 = SHEEN_ALBEDO_0[_S362] + (SHEEN_ALBEDO_0[_S360 + 1U] - SHEEN_ALBEDO_0[_S362]) * _S353;
            SheenProfile _S364 = SheenProfile_x24init_0(true, (F32_exp((_S361 + (_S363 - _S361) * _S354))));
            profile_0 = _S364;
        }
    }
    else
    {
        profile_0 = _S341;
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
    Weights _S365;
    (&_S365)->v_dot_h = v_dot_h_0;
    (&_S365)->refracted = refracted_1;
    (&_S365)->F = F_0;
    (&_S365)->reflect_weight = reflect_weight_0;
    (&_S365)->diffuse_weight = diffuse_weight_0;
    (&_S365)->refract_weight = refract_weight_0;
    (&_S365)->p_diffuse = p_diffuse_0;
    (&_S365)->p_reflect = p_reflect_0;
    (&_S365)->p_refract = p_refract_0;
    (&_S365)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S365)->p_toon = p_toon_0;
    (&_S365)->sheen = sheen_0;
    (&_S365)->toon = toon_0;
    return _S365;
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
    float3  _S366 = make_float3 (alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z);
    float3  _S367 = ((((_S366)) * make_float3(rnorm3df(((_S366)).x, ((_S366)).y, ((_S366)).z))));
    float _S368 = _S367.x;
    float _S369 = _S367.y;
    float _S370 = _S368 * _S368 + _S369 * _S369;
    float3  _S371 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S372 = make_float3 (- _S369, _S368, 0.0f);
    float _S373 = (rsqrtf((_S370)));
    float3  _S374 = _S372 * make_float3 (_S373);
    bool _S375 = _S370 > 0.0f;
    float3  _S376 = _slang_select(_S375, _S374,_S371);
    float3  _S377 = cross_0(_S367, _S376);
    float _S378 = (F32_sqrt((U1_0)));
    float _S379 = 6.28318548202514648f * U2_0;
    float _S380 = _S378 * (F32_cos((_S379)));
    float t2_0 = _S378 * (F32_sin((_S379)));
    float _S381 = 0.5f * (1.0f + _S367.z);
    float t2_1 = (1.0f - _S381) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S380 * _S380)))))) + _S381 * t2_0;
    float3  _S382 = make_float3 (_S380) * _S376 + make_float3 (t2_1) * _S377;
    float _S383 = unshared_0(_S380);
    float _S384 = unshared_0(_S380);
    float3  _S385 = _S382 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S383 * _S384 - t2_1 * t2_1))))))) * _S367;
    float3  _S386 = make_float3 (alpha_0 * _S385.x, alpha_0 * _S385.y, (F32_max((0.0f), (_S385.z))));
    float3  _S387 = ((((_S386)) * make_float3(rnorm3df(((_S386)).x, ((_S386)).y, ((_S386)).z))));
    return _S387;
}

__device__ float3  worldToTangent(float3  v_2, float3  n_3)
{
    float3  a_3 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S388 = (F32_abs((dot_0(n_3, a_3)))) > 0.9999847412109375f;
    float3  a_4;
    if(_S388)
    {
        float3  _S389 = make_float3 (1.0f, 0.0f, 0.0f);
        a_4 = _S389;
    }
    else
    {
        a_4 = a_3;
    }
    float3  _S390 = cross_0(n_3, a_4);
    float3  _S391 = ((((_S390)) * make_float3(rnorm3df(((_S390)).x, ((_S390)).y, ((_S390)).z))));
    float3  _S392 = cross_0(n_3, _S391);
    return make_float3 (dot_0(v_2, _S391), dot_0(v_2, n_3), dot_0(v_2, _S392));
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_3, float3  n_i_2, float alpha_1, AnisotropicFrame frame_0, uint * random_state_2)
{
    Random _S393 = pcg(*random_state_2);
    Random _S394 = pcg(_S393.state);
    *random_state_2 = _S394.state;
    float _S395 = frame_0.alphas.x;
    bool _S396 = _S395 > 0.0f;
    if(_S396)
    {
        float3  _S397 = anisotropicLocal(v_3, frame_0.tangent, n_i_2);
        float _S398 = frame_0.alphas.y;
        float3  _S399 = make_float3 (_S395 * _S397.x, _S398 * _S397.y, _S397.z);
        float3  _S400 = ((((_S399)) * make_float3(rnorm3df(((_S399)).x, ((_S399)).y, ((_S399)).z))));
        float3  _S401 = sampleGGXVNDF(_S400, 1.0f, _S393.value, _S394.value);
        float3  _S402 = make_float3 (_S395 * _S401.x, _S398 * _S401.y, _S401.z);
        float3  _S403 = ((((_S402)) * make_float3(rnorm3df(((_S402)).x, ((_S402)).y, ((_S402)).z))));
        return make_float3 (_S403.x) * frame_0.tangent + make_float3 (_S403.y) * cross_0(n_i_2, frame_0.tangent) + make_float3 (_S403.z) * n_i_2;
    }
    float3  _S404 = worldToTangent(v_3, n_i_2);
    float3  _S405 = sampleGGXVNDF(float3 {_S404.x, _S404.z, _S404.y}, alpha_1, _S393.value, _S394.value);
    float3  _S406 = float3 {_S405.x, _S405.z, _S405.y};
    float3  _S407 = tangentToWorld(_S406, n_i_2);
    return _S407;
}

__device__ __forceinline__ float3  sampledHalf(float3  v_4, float3  n_i_3, float alpha_2, AnisotropicFrame frame_1, uint random_state_3)
{
    uint state_2 = random_state_3;
    float3  _S408 = sampleHalfVector(v_4, n_i_3, alpha_2, frame_1, &state_2);
    return _S408;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_0, float3  out_dir_0, float3  n_4, float eta_i_0, float eta_o_0)
{
    float3  _S409 = negate_0(in_dir_0);
    float3  _S410 = negate_0(make_float3 (eta_i_0) * _S409 + make_float3 (eta_o_0) * out_dir_0);
    float3  _S411 = ((((_S410)) * make_float3(rnorm3df(((_S410)).x, ((_S410)).y, ((_S410)).z))));
    float _S412 = sign_0(dot_0(n_4, _S409));
    float _S413 = sign_0(dot_0(_S410, n_4 * make_float3 (_S412)));
    return _S411 * make_float3 (_S413);
}

__device__ __forceinline__ float3  reflectedHalf(float3  in_dir_1, float3  out_dir_1)
{
    float3  _S414 = negate_0(in_dir_1);
    float3  _S415 = _S414 + out_dir_1;
    float3  _S416 = ((((_S415)) * make_float3(rnorm3df(((_S415)).x, ((_S415)).y, ((_S415)).z))));
    return _S416;
}

static __device__ float3  refract_0(float3  i_5, float3  n_5, float eta_0)
{
    float _S417 = dot_0(n_5, i_5);
    float _S418 = 1.0f - eta_0 * eta_0 * (1.0f - _S417 * _S417);
    if(_S418 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_5 - make_float3 (eta_0 * _S417 + (F32_sqrt((_S418)))) * n_5;
}

__device__ float fresnel(float cos_theta_0, float eta_i_1, float eta_o_1)
{
    float _S419 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S420 = eta_i_1 / eta_o_1 * _S419;
    bool _S421 = _S420 < 1.0f;
    float kr_0;
    if(_S421)
    {
        float _S422 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S420 * _S420))))));
        bool _S423 = eta_i_1 == eta_o_1;
        float _S424 = _slang_select(_S423, cos_theta_0,_S422);
        float _S425 = eta_o_1 * cos_theta_0;
        float _S426 = eta_i_1 * _S424;
        float _S427 = (_S425 - _S426) / (_S425 + _S426);
        float _S428 = eta_i_1 * cos_theta_0;
        float _S429 = eta_o_1 * _S424;
        float _S430 = (_S428 - _S429) / (_S428 + _S429);
        float _S431 = (_S427 * _S427 + _S430 * _S430) / 2.0f;
        kr_0 = _S431;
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
    float _S432 = alpha_3 * alpha_3;
    float _S433 = 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S432 + (1.0f - _S432) * n_dot_x_0 * n_dot_x_0))));
    bool _S434 = alpha_3 > 0.0f;
    float _S435 = _slang_select(_S434, _S433,1.0f);
    return _S435;
}

__device__ float anisotropicG1(float3  w_1, float2  alphas_1)
{
    float _S436 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S436 / (_S436 + length_0(make_float3 (alphas_1.x * w_1.x, alphas_1.y * w_1.y, _S436)));
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_2, float3  v_5, float3  n_i_4, float3  ggx_n_0, AnisotropicFrame frame_2, SheenProfile sheen_profile_0, BSDFMaterial material_2, float eta_i_2, float eta_o_2)
{
    float _S437 = dot_0(ggx_n_0, v_5);
    float _S438 = eta_i_2 / eta_o_2;
    float3  _S439 = refract_0(in_dir_2, ggx_n_0, _S438);
    float3  _S440 = ((((_S439)) * make_float3(rnorm3df(((_S439)).x, ((_S439)).y, ((_S439)).z))));
    float _S441 = (F32_min(((F32_sqrt((material_2.specular_level))) * (F32_abs((eta_i_2 - eta_o_2))) / (eta_i_2 + eta_o_2)), (0.9999847412109375f)));
    float _S442 = _S441 * _S441;
    float _S443 = (1.0f + _S441) / (1.0f - _S441);
    float _S444 = (F32_abs((_S437)));
    bool _S445 = eta_i_2 > eta_o_2;
    float _S446 = _slang_select(_S445, _S443,1.0f);
    float _S447 = _slang_select(_S445, 1.0f,_S443);
    float _S448 = fresnel(_S444, _S446, _S447);
    bool _S449 = (eta_i_2 * eta_i_2 * (1.0f - _S437 * _S437)) >= (eta_o_2 * eta_o_2);
    float3  _S450 = material_2.specular_tint * make_float3 (_S442);
    float3  _S451 = _S450 + (make_float3 (1.0f) - _S450) * make_float3 (_S448 - _S442) / make_float3 (1.0f - _S442);
    float3  _S452 = make_float3 (1.0f);
    float3  _S453 = _slang_select(_S449, _S452,_S451);
    float3  _S454 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  scale_1;
    if(sheen_profile_0.on)
    {
        float _S455 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S456 = make_float3 (1.0f) - material_2.sheen * make_float3 (_S455);
        float _S457 = rgb_to_greyscale(material_2.sheen);
        float _S458 = _S457 * _S455;
        float3  _S459 = material_2.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S458;
        sheen_1 = _S459;
        scale_1 = _S456;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S454;
        scale_1 = _S452;
    }
    float _S460 = (F32_abs((material_2.toon.x)));
    bool _S461 = _S460 > 0.0f;
    float toon_component_0;
    float3  toon_1;
    if(_S461)
    {
        float _S462 = (F32_min((_S460), (1.0f)));
        float3  scale_2 = scale_1 * make_float3 (1.0f - _S462);
        float _S463 = rgb_to_greyscale(material_2.albedo);
        float _S464 = _S462 * _S463;
        float3  _S465 = make_float3 (_S462) * material_2.albedo;
        toon_component_0 = _S464;
        toon_1 = _S465;
        scale_1 = scale_2;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S454;
    }
    bool _S466 = (material_2.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S466)
    {
        float _S467 = frame_2.alphas.x;
        float _S468 = (F32_sqrt(((F32_min((_S467), (frame_2.alphas.y))))));
        bool _S469 = _S467 > 0.0f;
        float _S470 = _slang_select(_S469, _S468,material_2.roughness);
        float _S471 = _S470 * _S470;
        float _S472 = (F32_pow((_S471), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S471) / (1.0f + 1.28094995021820068f * _S471);
        bool _S473 = _S471 > 0.0f;
        float _S474 = _slang_select(_S473, _S472,0.0f);
        float _S475 = clamp_1(dot_0(n_i_4, v_5), 0.0f, 1.0f);
        float _S476 = _S471 * _S470;
        float _S477 = (F32_min((1.00064504146575928f - _S470 * (0.00375499995425344f + _S475 * (-0.04133399948477745f + _S475 * (-0.90938502550125122f + _S475 * 0.35275399684906006f))) - _S471 * (0.27602800726890564f + _S475 * (1.27023398876190186f + _S475 * 0.04740000143647194f)) - _S476 * (0.31452900171279907f - _S475 * 0.34830701351165771f) + _S476 * _S470 * 0.27229699492454529f), (1.0f)));
        float3  _S478 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - material_2.albedo * make_float3 (_S474)), make_float3 (1.0f / (F32_max((_S477), (0.0000152587890625f)))));
        rebounce_0 = _S478;
    }
    else
    {
        rebounce_0 = _S452;
    }
    float3  _S479 = mix_0(_S453, material_2.albedo * rebounce_0, material_2.metallic);
    float3  F_1 = _S479 * scale_1;
    float _S480 = rgb_to_greyscale(F_1);
    float3  _S481 = reflect_0(in_dir_2, ggx_n_0);
    float _S482 = material_2.roughness;
    float _S483 = smithG1(_S482 * _S482, (F32_max((dot_0(n_i_4, _S481)), (0.0f))));
    bool _S484 = (frame_2.alphas.x) > 0.0f;
    float G1_l_0;
    if(_S484)
    {
        float3  _S485 = anisotropicLocal(_S481, frame_2.tangent, n_i_4);
        float _S486 = anisotropicG1(_S485, frame_2.alphas);
        G1_l_0 = _S486;
    }
    else
    {
        G1_l_0 = _S483;
    }
    float _S487 = 1.0f - material_2.metallic;
    float3  _S488 = make_float3 ((1.0f - material_2.transmission) * _S487) * (make_float3 (1.0f) - _S453 * make_float3 (G1_l_0)) * scale_1;
    float3  _S489 = make_float3 (material_2.transmission * _S487) * (make_float3 (1.0f) - _S453) * scale_1;
    float _S490 = (F32_max((_S480), (0.0f)));
    float _S491 = rgb_to_greyscale(_S488);
    float _S492 = (F32_max((_S491), (0.0f)));
    float _S493 = rgb_to_greyscale(_S489);
    float _S494 = sign_0(length_0(_S440));
    float _S495 = (F32_max((_S493 * _S494), (0.0f)));
    float _S496 = _S490 + _S492 + _S495 + toon_component_0;
    float _S497 = (F32_min((sheen_component_0), (1.0f)));
    bool _S498 = sheen_component_0 > 0.0f;
    bool _S499;
    if(_S498)
    {
        _S499 = !(_S496 > 0.0f);
    }
    else
    {
        _S499 = false;
    }
    float _S500 = _slang_select(_S499, 1.0f,_S497);
    float _S501 = (1.0f - _S500) / (F32_max((_S496), (0.0000152587890625f)));
    float _S502 = _S492 * _S501;
    float _S503 = _S490 * _S501;
    float _S504 = _S495 * _S501;
    return Weights_x24init_0(_S437, _S440, F_1, 1.0f, _S488, _S489, _S502, _S503, _S504, _S500, toon_component_0 * _S501, sheen_1, toon_1);
}

__device__ float translucentShare(BSDFMaterial material_3)
{
    float _S505 = rgb_to_greyscale(material_3.translucent);
    float _S506 = rgb_to_greyscale(material_3.albedo);
    float _S507 = _S505 / (_S506 + _S505);
    bool _S508 = _S505 > 0.0f;
    float _S509 = _slang_select(_S508, _S507,0.0f);
    return _S509;
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_4, Weights w_2)
{
    float _S510 = translucentShare(material_4);
    float _S511 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S512 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S513 = 1.0f - _S510;
    bool _S514 = n_i_dot_l_0 < 0.0f;
    float _S515 = _slang_select(_S514, _S510,_S513);
    float _S516 = _S512 * _S515;
    bool _S517 = _S510 > 0.0f;
    float _S518 = _slang_select(_S517, _S516,_S511);
    bool _S519 = n_i_dot_v_0 > 0.0f;
    float _S520 = _slang_select(_S519, _S518,0.0f);
    return _S520;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_0, float3  n_i_5, BSDFMaterial material_5, Weights w_3)
{
    float _S521 = translucentShare(material_5);
    bool _S522 = (dot_0(n_i_5, l_0)) < 0.0f;
    float3  _S523 = _slang_select(_S522, material_5.translucent,material_5.albedo);
    float _S524 = 1.0f - _S521;
    float _S525 = _slang_select(_S522, _S521,_S524);
    float3  _S526 = _S523 / make_float3 (_S525);
    bool _S527 = _S521 > 0.0f;
    float3  _S528 = _slang_select(_S527, _S526,material_5.albedo);
    return w_3.diffuse_weight * _S528 / make_float3 (w_3.p_diffuse);
}

__device__ float trowbridgeReitz(float alpha_4, float n_dot_h_0)
{
    float _S529 = alpha_4 * alpha_4;
    float _S530 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S529 * n_dot_h_0 * n_dot_h_0;
    return _S529 / (F32_max((3.14159274101257324f * _S530 * _S530), (1.17549435082228751e-38f)));
}

__device__ float anisotropicD(float3  h_0, float2  alphas_2)
{
    float _S531 = alphas_2.x;
    float _S532 = h_0.x / _S531;
    float _S533 = alphas_2.y;
    float _S534 = h_0.y / _S533;
    float _S535 = h_0.z;
    float _S536 = _S532 * _S532 + _S534 * _S534 + _S535 * _S535;
    return 1.0f / (F32_max((3.14159274101257324f * _S531 * _S533 * _S536 * _S536), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_6, float3  h_1, float3  n_i_6, float n_i_dot_v_1, float alpha_5, AnisotropicFrame frame_3, float v_dot_h_1)
{
    float _S537 = dot_0(n_i_6, h_1);
    float _S538 = smithG1(alpha_5, n_i_dot_v_1);
    float _S539 = _S538 * v_dot_h_1;
    float _S540 = trowbridgeReitz(alpha_5, _S537);
    float _S541 = _S539 * _S540 / n_i_dot_v_1;
    bool _S542 = alpha_5 > 0.0f;
    bool _S543;
    if(_S542)
    {
        _S543 = v_dot_h_1 > 0.0f;
    }
    else
    {
        _S543 = false;
    }
    if(_S543)
    {
        _S543 = _S537 > 0.0f;
    }
    else
    {
        _S543 = false;
    }
    if(_S543)
    {
        _S543 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S543 = false;
    }
    float _S544 = _slang_select(_S543, _S541,0.0f);
    bool _S545 = (frame_3.alphas.x) > 0.0f;
    float pdf_h_0;
    if(_S545)
    {
        float3  _S546 = anisotropicLocal(v_6, frame_3.tangent, n_i_6);
        float _S547 = anisotropicG1(_S546, frame_3.alphas);
        float3  _S548 = anisotropicLocal(h_1, frame_3.tangent, n_i_6);
        float _S549 = anisotropicD(_S548, frame_3.alphas);
        float _S550 = _S547 * _S549;
        float _S551 = _S550 * v_dot_h_1 / n_i_dot_v_1;
        bool _S552 = v_dot_h_1 > 0.0f;
        if(_S552)
        {
            _S543 = _S537 > 0.0f;
        }
        else
        {
            _S543 = false;
        }
        if(_S543)
        {
            _S543 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S543 = false;
        }
        float _S553 = _slang_select(_S543, _S551,0.0f);
        pdf_h_0 = _S553;
    }
    else
    {
        pdf_h_0 = _S544;
    }
    return pdf_h_0;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_1, Weights w_4, float eta_i_3, float eta_o_3)
{
    float _S554 = eta_i_3 * w_4.v_dot_h + eta_o_3 * l_dot_h_0;
    float _S555 = w_4.p_refract * pdf_h_1 * eta_o_3 * eta_o_3 * (F32_abs((l_dot_h_0))) / (_S554 * _S554);
    bool _S556 = eta_i_3 != eta_o_3;
    bool _S557;
    if(_S556)
    {
        _S557 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S557 = false;
    }
    float _S558 = _slang_select(_S557, _S555,0.0f);
    return _S558;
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
    float _S559 = - dot_0(n_i_7, l_1);
    float _S560 = smithG1(alpha_6, (F32_max((_S559), (0.0f))));
    bool _S561 = (frame_4.alphas.x) > 0.0f;
    float G1_l_1;
    if(_S561)
    {
        float3  _S562 = negate_0(n_i_7);
        float3  _S563 = anisotropicLocal(l_1, frame_4.tangent, _S562);
        float _S564 = anisotropicG1(_S563, frame_4.alphas);
        G1_l_1 = _S564;
    }
    else
    {
        G1_l_1 = _S560;
    }
    bool _S565 = (material_6.ior) == 1.0f;
    float _S566 = _slang_select(_S565, 1.0f,G1_l_1);
    return w_5.refract_weight * make_float3 (_S566) * sqrt_0(material_6.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_6)
{
    float _S567 = w_6.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S568 = n_i_dot_l_1 > 0.0f;
    bool _S569;
    if(_S568)
    {
        _S569 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S569 = false;
    }
    float _S570 = _slang_select(_S569, _S567,0.0f);
    return _S570;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_7, float3  n_i_8, BSDFMaterial material_7, Weights w_7)
{
    float3  _S571 = l_2 + v_7;
    float3  _S572 = ((((_S571)) * make_float3(rnorm3df(((_S571)).x, ((_S571)).y, ((_S571)).z))));
    float _S573 = dot_0(n_i_8, _S572);
    float _S574 = (F32_max((dot_0(n_i_8, l_2)), (0.0f)));
    float _S575 = (F32_max((dot_0(n_i_8, v_7)), (0.0f)));
    float _S576 = 1.0f / (F32_max((material_7.sheen_roughness), (0.05000000074505806f)));
    float _S577 = 1.0f - _S573 * _S573;
    float _S578 = (2.0f + _S576) * (F32_pow(((F32_max((_S577), (0.0f)))), (0.5f * _S576))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S574 + _S575 - _S574 * _S575)), (0.0000152587890625f)));
    bool _S579 = (material_7.velvet) > 0.0f;
    float f_1;
    if(_S579)
    {
        float _S580 = (F32_max((material_7.sheen_roughness), (0.00999999977648258f)));
        float _S581 = _S580 * _S580;
        float _S582 = (F32_max((_S577), (0.0000152587890625f)));
        float _S583 = (F32_exp((- _S573 * _S573 / (_S582 * _S581)))) / (3.14159274101257324f * _S581 * _S582 * _S582) * (F32_min((1.0f), (2.0f * _S573 * (F32_min((_S574), (_S575))) / (F32_max(((F32_abs((dot_0(_S572, v_7))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S574 * _S575), (0.0000152587890625f)));
        f_1 = _S583;
    }
    else
    {
        f_1 = _S578;
    }
    return w_7.sheen * make_float3 (f_1 * _S574 * 2.0f * 3.14159274101257324f / w_7.p_sheen_velvet);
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
    float _S584 = (F32_max((1.0f - (t_13 - a_5) / (F32_max((s_0), (0.0000152587890625f)))), (0.0f)));
    bool _S585 = t_13 < a_5;
    float _S586 = _slang_select(_S585, 1.0f,_S584);
    return _S586;
}

__device__ __forceinline__ float toonIntegral(float t_14, float a_6, float s_1, bool glossy_0)
{
    float _S587 = (F32_min((t_14), (a_6)));
    float _S588 = (F32_sin((_S587)));
    float _S589 = _S588 * _S588 / 2.0f;
    float _S590 = 1.0f - (F32_cos((_S587)));
    float _S591 = _slang_select(glossy_0, _S590,_S589);
    bool _S592 = t_14 > a_6;
    bool _S593;
    if(_S592)
    {
        _S593 = s_1 > 0.0f;
    }
    else
    {
        _S593 = false;
    }
    float integral_0;
    if(_S593)
    {
        if(glossy_0)
        {
            float _S594 = (F32_cos((a_6)));
            float _S595 = (F32_cos((t_14)));
            integral_0 = (1.0f + a_6 / s_1) * (_S594 - _S595) - ((F32_sin((t_14))) - t_14 * _S595 - ((F32_sin((a_6))) - a_6 * _S594)) / s_1;
        }
        else
        {
            float _S596 = 2.0f * a_6;
            float _S597 = (F32_cos((_S596)));
            float _S598 = 2.0f * t_14;
            float _S599 = (F32_cos((_S598)));
            integral_0 = (1.0f + a_6 / s_1) * (_S597 - _S599) / 4.0f - ((F32_sin((_S598))) / 8.0f - t_14 * _S599 / 4.0f - ((F32_sin((_S596))) / 8.0f - a_6 * _S597 / 4.0f)) / s_1;
        }
        float integral_1 = _S591 + integral_0;
        integral_0 = integral_1;
    }
    else
    {
        integral_0 = _S591;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_7, float s_2, float b_1, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S600;
    (&_S600)->glossy = glossy_1;
    (&_S600)->a = a_7;
    (&_S600)->s = s_2;
    (&_S600)->b = b_1;
    (&_S600)->norm = norm_0;
    (&_S600)->view = view_0;
    (&_S600)->axis = axis_0;
    return _S600;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_8, float3  n_i_9, BSDFMaterial material_8)
{
    float _S601 = material_8.toon.x;
    bool _S602 = _S601 < 0.0f;
    float _S603 = clamp_1(material_8.toon.y / _S601, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S604 = clamp_1(material_8.toon.z / _S601, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S605 = (F32_min((_S603 + _S604), (1.57079637050628662f)));
    float _S606 = dot_0(n_i_9, v_8);
    float _S607 = toonP((F32_acos(((F32_min((_S606), (1.0f)))))), _S603, _S604);
    float3  _S608 = make_float3 (2.0f * _S606) * n_i_9 - v_8;
    float3  _S609 = ((((_S608)) * make_float3(rnorm3df(((_S608)).x, ((_S608)).y, ((_S608)).z))));
    float3  _S610 = _slang_select(_S602, _S609,n_i_9);
    float _S611 = toonIntegral(_S605, _S603, _S604, _S602);
    return ToonProfile_x24init_0(_S602, _S603, _S604, _S605, 6.28318548202514648f * _S611, _S607, _S610);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_10, ToonProfile profile_1, Weights w_8)
{
    float _S612 = dot_0(n_i_10, l_3);
    float _S613 = dot_0(l_3, profile_1.axis);
    float _S614 = _slang_select(profile_1.glossy, _S613,_S612);
    float _S615 = (F32_acos((clamp_1(_S614, -1.0f, 1.0f))));
    float _S616 = toonP(_S615, profile_1.a, profile_1.s);
    float _S617 = w_8.p_toon * _S616;
    float _S618 = _slang_select(profile_1.glossy, 1.0f,_S612);
    float _S619 = _S617 * _S618 / profile_1.norm;
    bool _S620;
    if(profile_1.glossy)
    {
        _S620 = true;
    }
    else
    {
        _S620 = _S612 > 0.0f;
    }
    float _S621 = _slang_select(_S620, _S619,0.0f);
    return _S621;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_11, ToonProfile profile_2, Weights w_9)
{
    float _S622 = (F32_max((dot_0(n_i_11, l_4)), (0.0f)));
    float _S623 = _slang_select(profile_2.glossy, _S622,profile_2.view);
    return w_9.toon * make_float3 (_S623) / make_float3 (w_9.p_toon);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_2, Weights w_10)
{
    float _S624 = w_10.p_reflect * pdf_h_2 / (4.0f * w_10.v_dot_h);
    bool _S625 = pdf_h_2 > 0.0f;
    float _S626 = _slang_select(_S625, _S624,0.0f);
    return _S626;
}

__device__ __forceinline__ float3  reflectBSDF(float3  l_5, float3  n_i_12, float alpha_7, AnisotropicFrame frame_5, Weights w_11)
{
    float _S627 = dot_0(n_i_12, l_5);
    float _S628 = smithG1(alpha_7, (F32_max((_S627), (0.0f))));
    bool _S629 = (frame_5.alphas.x) > 0.0f;
    float G1_l_2;
    if(_S629)
    {
        float3  _S630 = anisotropicLocal(l_5, frame_5.tangent, n_i_12);
        float _S631 = anisotropicG1(_S630, frame_5.alphas);
        G1_l_2 = _S631;
    }
    else
    {
        G1_l_2 = _S628;
    }
    return make_float3 (w_11.reflect_weight * G1_l_2) * w_11.F / make_float3 (w_11.p_reflect);
}

__device__ __forceinline__ float3  BSDF(float3  in_dir_3, float3  out_dir_2, float3  n_7, BSDFMaterial material_9, float eta_i_4, float eta_o_4, bool refracted_2, uint random_state_4, FixedArray<float3 , 5>  * throughputs_0, FixedArray<float, 5>  * pdfs_0)
{
    float3  ggx_n_1;
    float3  _S632 = negate_0(in_dir_3);
    float _S633 = dot_0(n_7, _S632);
    float _S634 = sign_0(_S633);
    float3  _S635 = n_7 * make_float3 (_S634);
    float _S636 = dot_0(_S635, out_dir_2);
    float _S637 = material_9.roughness;
    float _S638 = _S637 * _S637;
    AnisotropicFrame _S639 = anisotropicFrame(material_9, _S635);
    SheenProfile _S640 = sheenProfile(_S632, _S635, material_9);
    float _S641 = rgb_to_greyscale(material_9.translucent);
    bool _S642 = _S641 > 0.0f;
    bool _S643 = (dot_0(n_7, out_dir_2) * _S633) < 0.0f;
    bool _S644 = (F32_abs((material_9.toon.x))) > 0.0f;
    uint _S645;
    if(_S644)
    {
        _S645 = 5U;
    }
    else
    {
        _S645 = 4U;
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
        float3  _S646 = make_float3 (0.0f);
        (*throughputs_0)[i_9] = _S646;
        (*pdfs_0)[i_9] = 0.0f;
        uint i_10 = i_9 + 1U;
        i_9 = i_10;
    }
    float3  _S647 = make_float3 (0.0f);
    Weights _S648 = Weights_x24init_0(0.0f, _S647, _S647, 0.0f, _S647, _S647, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, _S647, _S647);
    uint half_of_0 = 4294967295U;
    Weights w_12 = _S648;
    float3  ggx_n_2 = _S647;
    i_9 = 0U;
    for(;;)
    {
        if(i_9 < _S645)
        {
        }
        else
        {
            break;
        }
        uint _S649;
        if(i_9 == 3U)
        {
            _S649 = 4U;
        }
        else
        {
            if(i_9 == 4U)
            {
                _S649 = 6U;
            }
            else
            {
                _S649 = i_9;
            }
        }
        bool _S650 = _S649 == 0U;
        bool _S651;
        if(_S650)
        {
            _S651 = _S642;
        }
        else
        {
            _S651 = false;
        }
        bool _S652;
        if(_S651)
        {
            _S652 = _S643;
        }
        else
        {
            _S652 = _S649 == 1U;
        }
        bool _S653 = _S652 != refracted_2;
        if(_S653)
        {
            ggx_n_1 = ggx_n_2;
            uint i_11 = i_9 + 1U;
            ggx_n_2 = ggx_n_1;
            i_9 = i_11;
            continue;
        }
        uint _S654;
        if(_S649 == 6U)
        {
            _S654 = 0U;
        }
        else
        {
            if(_S649 == 4U)
            {
                _S654 = 2U;
            }
            else
            {
                _S654 = _S649;
            }
        }
        bool _S655 = _S654 != half_of_0;
        uint half_of_1;
        Weights w_13;
        if(_S655)
        {
            bool _S656 = _S654 == 0U;
            if(_S656)
            {
                float3  _S657 = sampledHalf(_S632, _S635, _S638, _S639, random_state_4);
                ggx_n_1 = _S657;
            }
            else
            {
                bool _S658 = _S654 == 1U;
                if(_S658)
                {
                    float3  _S659 = refractedHalf(in_dir_3, out_dir_2, n_7, eta_i_4, eta_o_4);
                    ggx_n_1 = _S659;
                }
                else
                {
                    float3  _S660 = reflectedHalf(in_dir_3, out_dir_2);
                    ggx_n_1 = _S660;
                }
            }
            Weights _S661 = lobeWeights(in_dir_3, _S632, _S635, ggx_n_1, _S639, _S640, material_9, eta_i_4, eta_o_4);
            w_13 = _S661;
            half_of_1 = _S654;
        }
        else
        {
            w_13 = w_12;
            ggx_n_1 = ggx_n_2;
            half_of_1 = half_of_0;
        }
        switch(_S649)
        {
        case 0U:
            {
                float _S662 = diffusePDF(_S636, (F32_abs((_S633))), material_9, w_13);
                (*pdfs_0)[int(0)] = _S662;
                float3  _S663 = diffuseBSDF(out_dir_2, _S635, material_9, w_13);
                (*throughputs_0)[int(0)] = _S663;
                break;
            }
        case 1U:
            {
                float _S664 = dot_0(out_dir_2, ggx_n_1);
                float _S665 = vndfPDF(_S632, ggx_n_1, _S635, (F32_abs((_S633))), _S638, _S639, w_13.v_dot_h);
                float _S666 = refractPDF(_S664, _S665, w_13, eta_i_4, eta_o_4);
                (*pdfs_0)[int(1)] = _S666;
                float3  _S667 = refractBSDF(out_dir_2, _S635, _S638, _S639, material_9, w_13);
                (*throughputs_0)[int(1)] = _S667;
                break;
            }
        case 4U:
            {
                float _S668 = sheenVelvetPDF(_S636, (F32_abs((_S633))), w_13);
                (*pdfs_0)[int(3)] = _S668;
                float3  _S669 = sheenVelvetBSDF(out_dir_2, _S632, _S635, material_9, w_13);
                (*throughputs_0)[int(3)] = _S669;
                break;
            }
        case 6U:
            {
                ToonProfile _S670 = toonProfile(_S632, _S635, material_9);
                float _S671 = toonPDF(out_dir_2, _S635, _S670, w_13);
                (*pdfs_0)[int(4)] = _S671;
                float3  _S672 = toonBSDF(out_dir_2, _S635, _S670, w_13);
                (*throughputs_0)[int(4)] = _S672;
                break;
            }
        default:
            {
                float _S673 = vndfPDF(_S632, ggx_n_1, _S635, (F32_abs((_S633))), _S638, _S639, w_13.v_dot_h);
                float _S674 = reflectPDF(_S673, w_13);
                (*pdfs_0)[int(2)] = _S674;
                float3  _S675 = reflectBSDF(out_dir_2, _S635, _S638, _S639, w_13);
                (*throughputs_0)[int(2)] = _S675;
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
    ggx_n_1 = _S647;
    for(;;)
    {
        if(i_9 < 5U)
        {
        }
        else
        {
            break;
        }
        bool _S676 = ((*pdfs_0)[i_9]) > 0.0f;
        if(_S676)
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
    bool _S677 = wrongSide_0(is_inside_2, false, dir_4, surface_1->geometry_n);
    float3  _S678 = BSDF(in_dir_4, dir_4, surface_1->smooth_n, surface_1->material, eta_1.x, eta_1.y, _S677, random_state_5, terms_0, pdfs_1);
    float3  _S679 = make_float3 (0.0f);
    uint i_13 = 0U;
    float3  f_3 = _S679;
    for(;;)
    {
        if(i_13 < 5U)
        {
        }
        else
        {
            break;
        }
        bool _S680 = ((*pdfs_1)[i_13]) > 0.0f;
        if(_S680)
        {
            float3  _S681 = (*terms_0)[i_13] * make_float3 ((*pdfs_1)[i_13]) / make_float3 ((*pdfs_1)[i_13] + pdf_0);
            (*terms_0)[i_13] = _S681;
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
    FKSurface _S682 = surface_2;
    FixedArray<float3 , 5>  terms_1;
    FixedArray<float, 5>  pdfs_2;
    float3  _S683 = skyLobes_0(in_dir_5, dir_5, &_S682, eta_2, is_inside_3, pdf_1, random_state_6, &terms_1, &pdfs_2);
    return _S683;
}

static __device__ SkySample SkySample_x24init_0(float3  dir_6, float3  radiance_0, float3  color_0, uint random_state_7)
{
    SkySample _S684;
    (&_S684)->dir = dir_6;
    (&_S684)->radiance = radiance_0;
    (&_S684)->color = color_0;
    (&_S684)->random_state = random_state_7;
    return _S684;
}

static __device__ __noinline__ float3  skyColor_0(float3  in_dir_6, float3  dir_7, FKSurface * surface_3, float2  eta_3, bool is_inside_4, float pdf_2, uint random_state_8, uint depth_0)
{
    FixedArray<float3 , 5>  terms_2;
    FixedArray<float, 5>  pdfs_3;
    float3  _S685 = skyLobes_0(in_dir_6, dir_7, surface_3, eta_3, is_inside_4, pdf_2, random_state_8, &terms_2, &pdfs_3);
    float3  _S686 = make_float3 (0.0f);
    bool shaded_0 = false;
    float3  world_0 = _S686;
    uint i_15 = 0U;
    float3  color_1 = _S686;
    for(;;)
    {
        if(i_15 < 5U)
        {
        }
        else
        {
            break;
        }
        bool _S687 = (pdfs_3[i_15]) > 0.0f;
        if(_S687)
        {
            bool _S688 = (fcptWorldReadsPath());
            bool _S689;
            if(_S688)
            {
                _S689 = true;
            }
            else
            {
                _S689 = !shaded_0;
            }
            bool shaded_1;
            float3  world_1;
            if(_S689)
            {
                uint _S690;
                if(i_15 == 3U)
                {
                    _S690 = 4U;
                }
                else
                {
                    if(i_15 == 4U)
                    {
                        _S690 = 6U;
                    }
                    else
                    {
                        _S690 = i_15;
                    }
                }
                float3  _S691 = (fcptEnvMapSample((dir_7), (depth_0), (_S690)));
                world_1 = _S691;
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

static __device__ __forceinline__ SkySample sampleSky_0(FKRay * ray_0, FKSurface * surface_4, float2  eta_4, bool is_inside_5, uint init_random_state_0, uint lobe_state_0, ShadowContext * context_2)
{
    uint2  _S692 = (fcptEnvironmentCdfSize());
    uint2  _S693 = make_uint2 (1U, 0U);
    uint2  _S694 = _S692 - _S693;
    Random _S695 = pcg(init_random_state_0);
    Random _S696 = pcg(_S695.state);
    Random _S697 = pcg(_S696.state);
    Random _S698 = pcg(_S697.state);
    uint _S699 = _S694.x;
    uint _S700 = searchCDF_0(make_uint2 (_S699, 0U), make_uint2 (0U, 1U), _S694.y, _S695.value);
    uint _S701 = searchCDF_0(make_uint2 (0U, _S700), _S693, _S699, _S696.value);
    float2  _S702 = make_float2 ((float)_S694.x, (float)_S694.y);
    float2  _S703 = (make_float2 (float(_S701), float(_S700)) + make_float2 (_S697.value, _S698.value)) / _S702 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S704 = _S703.y;
    float _S705 = (F32_sin((_S704)));
    float _S706 = _S703.x;
    float3  _S707 = skyFrame_0(make_float3 (_S705 * (F32_cos((_S706))), (F32_cos((_S704))), _S705 * (F32_sin((_S706)))));
    float _S708 = environmentPdf_0(_S707);
    float3  _S709 = ray_0->unit_direction;
    float3  _S710 = skyBSDF(ray_0->unit_direction, _S707, *surface_4, eta_4, is_inside_5, _S708, lobe_state_0);
    bool _S711 = !(_S708 > 0.0f);
    bool _S712;
    if(_S711)
    {
        _S712 = true;
    }
    else
    {
        _S712 = all_1(_S710 == make_float3 (0.0f));
    }
    if(_S712)
    {
        float3  _S713 = make_float3 (0.0f);
        return SkySample_x24init_0(_S707, _S713, _S713, _S698.state);
    }
    bool _S714 = (fcptWorldReadsPath());
    float3  seen_0;
    if(_S714)
    {
        float3  _S715 = skyColor_0(_S709, _S707, surface_4, eta_4, is_inside_5, _S708, lobe_state_0, context_2->depth + 1U);
        seen_0 = _S715;
    }
    else
    {
        seen_0 = _S710;
    }
    float3  _S716 = skyRadiance_0(ray_0->origin, surface_4, is_inside_5, _S707, context_2, _S698.state);
    return SkySample_x24init_0(_S707, _S716, seen_0 * _S716, _S698.state);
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
    SampleBSDF _S717 = (fcptConnectHair((surface_5->hair), ((&surface_5->material)->albedo), ((&surface_5->material)->specular_tint), (in_dir_7), (light_1->dir)));
    float3  _S718 = _S717.throughput * make_float3 (_S717.pdf);
    float _S719 = light_1->density;
    float _S720 = 1.0f + _S717.pdf * _S717.pdf / (light_1->density * light_1->density);
    bool _S721;
    if(competing_0)
    {
        _S721 = _S719 > 0.0f;
    }
    else
    {
        _S721 = false;
    }
    float _S722 = _slang_select(_S721, _S720,1.0f);
    return _S718 / make_float3 (_S722) * light_1->radiance;
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_8, float3  radiance_1, float density_0, uint random_state_9)
{
    TreeSample _S723;
    (&_S723)->dir = dir_8;
    (&_S723)->radiance = radiance_1;
    (&_S723)->density = density_0;
    (&_S723)->random_state = random_state_9;
    return _S723;
}

__device__ uint pickChild(LightNode first_1, LightNode second_1, float3  p_13, float3  normal_3, float * pick_0, float * probability_3)
{
    float _S724 = importance(first_1, p_13, normal_3);
    float _S725 = importance(second_1, p_13, normal_3);
    float2  _S726 = make_float2 (_S724, _S725);
    bool _S727 = _S724 == 0.0f;
    bool _S728;
    if(_S727)
    {
        _S728 = _S725 == 0.0f;
    }
    else
    {
        _S728 = false;
    }
    if(_S728)
    {
        return 2U;
    }
    float _S729 = _S724 + _S725;
    bool _S730 = _S725 > 0.0f;
    if(_S730)
    {
        _S728 = (*pick_0 * _S729) >= _S724;
    }
    else
    {
        _S728 = false;
    }
    uint _S731 = uint(_S728);
    float _S732 = (F32_min(((*pick_0 * _S729 - float(_S731) * _S724) / _slang_vector_get_element(_S726, _S731)), (0.99999994039535522f)));
    *pick_0 = _S732;
    float _S733 = *probability_3 * (_slang_vector_get_element(_S726, _S731) / _S729);
    *probability_3 = _S733;
    return _S731;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_14, float u1_0, float u2_0)
{
    float3  _S734 = center_1 - p_14;
    float _S735 = radius_1 * radius_1 / dot_0(_S734, _S734);
    float _S736 = u1_0 * _S735 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S735), (0.0f)))))));
    float _S737 = 2.0f * u1_0;
    bool _S738 = _S735 >= 1.0f;
    float _S739 = _slang_select(_S738, _S737,_S736);
    float _S740 = (F32_sqrt(((F32_max((_S739 * (2.0f - _S739)), (0.0f))))));
    float _S741 = 6.28318548202514648f * u2_0;
    float3  _S742 = make_float3 (_S740 * (F32_cos((_S741))), 1.0f - _S739, _S740 * (F32_sin((_S741))));
    float3  _S743 = ((((_S734)) * make_float3(rnorm3df(((_S734)).x, ((_S734)).y, ((_S734)).z))));
    float3  _S744 = tangentToWorld(_S742, _S743);
    return _S744;
}

__device__ float3  pointLightRadiance(float3  color_3, float intensity_0, float radius_2)
{
    return color_3 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S745 = center_2 - ray_1->origin;
    float _S746 = dot_0(_S745, ray_1->unit_direction);
    float _S747 = dot_0(_S745, _S745) - _S746 * _S746;
    float _S748 = radius_3 * radius_3;
    bool _S749 = _S747 > _S748;
    if(_S749)
    {
        return 4.294967296e+09f;
    }
    float _S750 = (F32_sqrt((_S748 - _S747)));
    float _S751 = _S746 - _S750;
    float _S752 = _S746 + _S750;
    bool _S753 = _S751 > 0.0000152587890625f;
    bool _S754;
    if(_S753)
    {
        _S754 = _S751 < max_len_0;
    }
    else
    {
        _S754 = false;
    }
    if(_S754)
    {
        return _S751;
    }
    bool _S755 = _S752 > 0.0000152587890625f;
    if(_S755)
    {
        _S754 = _S752 < max_len_0;
    }
    else
    {
        _S754 = false;
    }
    if(_S754)
    {
        return _S752;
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
    float _S756 = sign_0(dot_0(- dir_9, n_8));
    float3  _S757 = emissive_0 * make_float3 ((F32_max((_S756), (0.0f))));
    bool _S758 = ((true));
    float3  _S759 = _slang_select(_S758, emissive_0,_S757);
    return _S759;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_2, float3  geometry_n_1, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S760 = pcg(init_random_state_1);
    Random _S761 = pcg(_S760.state);
    Random _S762 = pcg(_S761.state);
    float3  _S763 = make_float3 (0.0f);
    TreeSample _S764 = TreeSample_x24init_0(_S763, _S763, 0.0f, _S762.state);
    TreeSample sample_0 = _S764;
    float3  _S765 = _slang_select(sided_0, _S763,smooth_n_2);
    float3  _S766 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_2;
    float pick_1 = _S760.value;
    float probability_4 = 1.0f;
    uint n_9 = 0U;
    for(;;)
    {
        uint4  _S767 = (fcptLightNode((n_9)));
        if((_S767.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S768 = (fcptLightSecond((n_9)));
        uint _S769 = n_9 + 1U;
        LightNode _S770 = (fcptLightBounds((_S769)));
        LightNode _S771 = (fcptLightBounds((_S768)));
        uint _S772 = pickChild(_S770, _S771, origin_4, _S765, &pick_1, &probability_4);
        bool _S773 = _S772 > 1U;
        if(_S773)
        {
            return sample_0;
        }
        bool _S774 = _S772 == 1U;
        uint _S775 = _slang_select(_S774, _S768,_S769);
        n_9 = _S775;
    }
    bool _S776 = n_9 == 0U;
    bool _S777;
    if(_S776)
    {
        LightNode _S778 = (fcptLightBounds((0U)));
        float _S779 = importance(_S778, origin_4, _S765);
        _S777 = !(_S779 > 0.0f);
    }
    else
    {
        _S777 = false;
    }
    if(_S777)
    {
        return sample_0;
    }
    uint4  _S780 = (fcptLightNode((n_9)));
    FKHit _S781 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    bool _S782 = (_S780.x) == 2U;
    float3  emitter_point_0;
    float3  lift_n_0;
    float3  shadow_1;
    FKHit emitter_0;
    if(_S782)
    {
        FKLight _S783 = (fcptLight((_S780.y)));
        if(sided_0)
        {
            float _S784 = sign_0(dot_0(geometry_n_1, _S783.position - origin_4));
            float3  lift_n_1 = smooth_n_2 * make_float3 (_S784);
            float3  _S785 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            emitter_point_0 = _S785;
            lift_n_0 = lift_n_1;
        }
        else
        {
            emitter_point_0 = _S766;
            lift_n_0 = smooth_n_2;
        }
        bool _S786 = (_S783.variance) == 0.0f;
        if(_S786)
        {
            float3  _S787 = _S783.position - emitter_point_0;
            float3  _S788 = ((((_S787)) * make_float3(rnorm3df(((_S787)).x, ((_S787)).y, ((_S787)).z))));
            (&sample_0)->dir = _S788;
            float3  _S789 = _S783.color * make_float3 (_S783.intensity) / make_float3 (dot_0(_S787, _S787) * probability_4);
            (&sample_0)->radiance = _S789;
            shadow_1 = _S787;
        }
        else
        {
            float3  _S790 = sampleSphere(_S783.position, _S783.variance, emitter_point_0, _S761.value, _S762.value);
            (&sample_0)->dir = _S790;
            float _S791 = sphereDensity(_S783.position, _S783.variance, emitter_point_0);
            float _S792 = probability_4 * _S791;
            (&sample_0)->density = _S792;
            float3  _S793 = pointLightRadiance(_S783.color, _S783.intensity, _S783.variance);
            float3  _S794 = _S793 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S794;
            FKRay _S795 = Ray_x24init_0(emitter_point_0, (&sample_0)->dir);
            float _S796 = raySphere_0(_S783.position, _S783.variance, &_S795, 4.294967296e+09f);
            float3  _S797 = (&sample_0)->dir * make_float3 (_S796);
            shadow_1 = _S797;
        }
        emitter_0 = _S781;
        emitter_point_0 = _S763;
    }
    else
    {
        uint _S798 = _S780.y;
        uint _S799 = (fcptTriangleOffset((_S798)));
        uint _S800 = _S799 + _S780.z;
        Matrix<float, 3, 3>  _S801 = (fcptWorldTriangle((_S798), (_S800)));
        float _S802 = (F32_sqrt((_S761.value)));
        float2  _S803 = make_float2 (_S802 * (1.0f - _S762.value), _S802 * _S762.value);
        float3  _S804 = mul_0(make_float3 (1.0f - _S802, _S803.x, _S803.y), _S801);
        if(sided_0)
        {
            float _S805 = sign_0(dot_0(geometry_n_1, _S804 - origin_4));
            float3  lift_n_2 = smooth_n_2 * make_float3 (_S805);
            float3  _S806 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            emitter_point_0 = _S806;
            lift_n_0 = lift_n_2;
        }
        else
        {
            bool _S807 = !((dot_0(smooth_n_2, _S804 - origin_4)) > 0.0f);
            if(_S807)
            {
                return sample_0;
            }
            emitter_point_0 = _S766;
            lift_n_0 = smooth_n_2;
        }
        FKHit emitter_1 = Hit_x24init_0(_S803, _S798, _S800, 0U, 0.0f);
        float3  _S808 = _S804 - emitter_point_0;
        float3  _S809 = ((((_S808)) * make_float3(rnorm3df(((_S808)).x, ((_S808)).y, ((_S808)).z))));
        (&sample_0)->dir = _S809;
        float _S810 = solidAngle(probability_4, cross_0(_S801.rows[int(1)] - _S801.rows[int(0)], _S801.rows[int(2)] - _S801.rows[int(0)]), _S808);
        (&sample_0)->density = _S810;
        bool _S811 = (fcptShadowFirst());
        bool _S812 = !_S811;
        if(_S812)
        {
            FKSurface _S813 = (fcptLightSurfaceAt((emitter_1), (_S804), (_S762.state), ((&sample_0)->dir), (context_3->depth), (length_0(_S804 - origin_4))));
            (&sample_0)->random_state = _S813.random_state;
            float3  _S814 = emitted_0(_S813.material.emissive, (&sample_0)->dir, _S813.smooth_n);
            float3  _S815 = _slang_select(_S813.skip, _S763,_S814);
            float3  _S816 = _S815 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S816;
        }
        shadow_1 = _S808;
        emitter_0 = emitter_1;
        emitter_point_0 = _S804;
    }
    FKHit _S817 = emitter_0;
    float3  _S818 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, _S762.state, &_S817);
    bool _S819 = (fcptShadowFirst());
    if(_S819)
    {
        _S777 = (emitter_0.instance_index) != 4294967295U;
    }
    else
    {
        _S777 = false;
    }
    if(_S777)
    {
        _S777 = !all_1(_S818 == _S763);
    }
    else
    {
        _S777 = false;
    }
    if(_S777)
    {
        FKSurface _S820 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (_S762.state), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S820.random_state;
        float3  _S821 = emitted_0(_S820.material.emissive, (&sample_0)->dir, _S820.smooth_n);
        float3  _S822 = _slang_select(_S820.skip, _S763,_S821);
        float3  _S823 = _S822 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S823;
    }
    float3  _S824 = (&sample_0)->radiance * _S818;
    bool _S825 = all_1(_S818 == _S763);
    float3  _S826 = _slang_select(_S825, _S763,_S824);
    (&sample_0)->radiance = _S826;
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
    float _S827 = 1.0f / (1.0f + b_2 / a_8 * (b_2 / a_8));
    bool _S828 = b_2 > 0.0f;
    float _S829 = _slang_select(_S828, _S827,1.0f);
    return _S829;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_1, float3  light_point_1)
{
    bool _S830 = vertex_0->none;
    if(_S830)
    {
        return 1.0f;
    }
    uint _S831 = (fcptLightSlot((*hit_1)));
    float _S832 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S831, light_point_1);
    float _S833 = powerHeuristic(vertex_0->pdf, _S832);
    return _S833;
}

static __device__ float3  environment_0(float3  dir_10, uint depth_1, uint lobe_0)
{
    uint2  _S834 = (fcptEnvironmentMapSize());
    bool _S835 = all_0(_S834 > make_uint2 (1U));
    if(_S835)
    {
        float3  _S836 = (fcptEnvMapSample((dir_10), (depth_1), (lobe_0)));
        return _S836;
    }
    float3  _S837 = (fcptAmbient());
    return _S837;
}

static __device__ bool environmentMapped_0()
{
    uint2  _S838 = (fcptEnvironmentCdfSize());
    bool _S839 = !all_0(_S838 > make_uint2 (1U));
    if(_S839)
    {
        return false;
    }
    uint2  _S840 = (fcptEnvironmentMapSize());
    return all_0(_S840 > make_uint2 (1U));
}

static __device__ float escapeWeight_0(float pdf_3, float3  dir_11)
{
    bool _S841 = pdf_3 <= 0.0f;
    bool _S842;
    if(_S841)
    {
        _S842 = true;
    }
    else
    {
        bool _S843 = environmentMapped_0();
        _S842 = !_S843;
    }
    if(_S842)
    {
        return 1.0f;
    }
    float _S844 = environmentPdf_0(dir_11);
    return pdf_3 / (pdf_3 + _S844);
}

static __device__ void restir_duplicates_0(uint3  global_invocation_id_1, uint3  local_invocation_id_0, uint local_invocation_index_3)
{
    uint2  _S845 = uint2 {global_invocation_id_1.x, global_invocation_id_1.y};
    int2  _S846 = make_int2 ((int)_S845.x, (int)_S845.y);
    uint _S847 = previousSeed_0(_S846);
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
            uint _S848 = previousSeed_0(_S846 + make_int2 (x_17, y_5));
            bool _S849 = _S848 == _S847;
            uint _S850 = _slang_select(_S849, 1U,0U);
            uint count_3 = count_2 + _S850;
            int x_18 = x_17 + int(1);
            x_17 = x_18;
            count_2 = count_3;
        }
        int y_6 = y_5 + int(1);
        y_5 = y_6;
    }
    float _S851 = float(count_2 - 1U) / 288.0f;
    bool _S852 = _S847 != 0U;
    float _S853 = _slang_select(_S852, _S851,0.0f);
    fcptStoreDuplication((_S846), (make_uint4 ((F32_asuint((_S853))), 0U, 0U, 0U)));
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
    float _S854 = rgb_to_greyscale(abs_0(f_5));
    return _S854;
}

__device__ uint stream(uint seed_3, uint index_0)
{
    uint _S855 = hash(index_0);
    uint _S856 = hash(seed_3 ^ _S855);
    return _S856;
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
    float _S857 = resamplingTarget(weight_0);
    bool _S858 = _S857 > 0.0f;
    bool _S859;
    if(_S858)
    {
        _S859 = _S857 < 3.00000000549775576e+38f;
    }
    else
    {
        _S859 = false;
    }
    bool _S860 = !_S859;
    if(_S860)
    {
        return;
    }
    bool _S861 = sel_2->sums;
    if(_S861)
    {
        float3  _S862 = sel_2->color + weight_0;
        sel_2->color = _S862;
        return;
    }
    float _S863 = sel_2->w_sum + _S857;
    sel_2->w_sum = _S863;
    float3  _S864 = sel_2->color + weight_0;
    sel_2->color = _S864;
    Random _S865 = pcg(sel_2->random_state);
    sel_2->random_state = _S865.state;
    bool _S866 = (_S865.value * sel_2->w_sum) <= _S857;
    if(_S866)
    {
        sel_2->r = candidate_0;
    }
    return;
}

__device__ void offerShifted(Selection * sel_3, Reservoir r_3, Shift shifted_0, float mis_0)
{
    Reservoir candidate_1 = r_3;
    float3  _S867 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_1)->f = _S867;
    float _S868 = r_3.jac * shifted_0.jac;
    (&candidate_1)->jac = _S868;
    offer(sel_3, candidate_1, make_float3 (mis_0) * shifted_0.f * make_float3 (r_3.w));
    return;
}

__device__ Reservoir finalize(Selection sel_4, float c_1)
{
    Reservoir r_4 = sel_4.r;
    float _S869 = resamplingTarget((&r_4)->f);
    float _S870 = sel_4.w_sum / _S869;
    bool _S871 = _S869 > 0.0f;
    float _S872 = _slang_select(_S871, _S870,0.0f);
    (&r_4)->w = _S872;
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
    uint2  _S873 = uint2 {global_invocation_id_2.x, global_invocation_id_2.y};
    int2  _S874 = make_int2 ((int)_S873.x, (int)_S873.y);
    float3  _S875 = make_float3 (0.0f);
    FKHit _S876 = Hit_x24init_0(make_float2 (0.0f), 0U, 0U, 0U, 0.0f);
    Domain _S877 = Domain_x24init_0(_S875, _S875, &_S876, 0.0f, 0.0f);
    Domain dom_4 = _S877;
    bool _S878 = (fcptCurrentDomain((_S874), (&dom_4)));
    bool _S879 = !_S878;
    if(_S879)
    {
        Reservoir _S880 = (Reservoir{});
        fcptStoreReservoirPrevious((_S874), (_S880), ((&dom_4)->hit));
        return;
    }
    Reservoir _S881 = (fcptLoadReservoirTemporal((_S874)));
    FixedArray<int2 , 3>  partners_0;
    uint t_15 = 0U;
    uint domains_0 = 0U;
    float count_4 = 0.0f;
    float c_sum_0 = _S881.c;
    for(;;)
    {
        uint _S882 = (fcptRestirNeighbours());
        if(t_15 < _S882)
        {
        }
        else
        {
            break;
        }
        int2  _S883 = partner_0(_S874, t_15);
        partners_0[t_15] = _S883;
        Domain neighbor_0 = _S877;
        bool _S884 = (fcptCurrentDomain((_S883), (&neighbor_0)));
        if(_S884)
        {
            uint domains_1 = domains_0 | (1U << t_15);
            float count_5 = count_4 + 1.0f;
            uint4  _S885 = (fcptReservoirTemporal((_S883), (0U)));
            float c_sum_1 = c_sum_0 + (U32_asfloat((_S885.w)));
            domains_0 = domains_1;
            count_4 = count_5;
            c_sum_0 = c_sum_1;
        }
        uint t_16 = t_15 + 1U;
        t_15 = t_16;
    }
    float _S886 = _S881.c / (F32_max((count_4), (1.0f)));
    float _S887 = resamplingTarget(_S881.f);
    bool _S888 = count_4 == 0.0f;
    float _S889 = _slang_select(_S888, 1.0f,0.0f);
    Selection _S890 = (Selection{});
    Selection sel_5 = _S890;
    uint _S891 = (fcptFrame());
    uint _S892 = hash(_S891);
    uint _S893 = global_invocation_id_2.x;
    uint2  _S894 = (fcptRenderSize());
    uint _S895 = stream(_S892, _S893 + _S894.x * global_invocation_id_2.y);
    uint _S896 = stream(_S895, 195U);
    (&sel_5)->random_state = _S896;
    t_15 = 0U;
    float canonical_mis_0 = _S889;
    for(;;)
    {
        uint _S897 = (fcptRestirNeighbours());
        if(t_15 < _S897)
        {
        }
        else
        {
            break;
        }
        int2  _S898 = partners_0[t_15];
        bool _S899 = ((domains_0 >> t_15) & 1U) != 0U;
        if(_S899)
        {
            Reservoir _S900 = (fcptLoadReservoirTemporal((_S898)));
            uint4  _S901 = (fcptShiftData((_S898), (t_15)));
            float4  _S902 = asfloat_0(_S901);
            uint4  _S903 = (fcptShiftData((_S874), (t_15)));
            float4  _S904 = asfloat_0(_S903);
            float _S905 = (_S900.c + _S886) / c_sum_0;
            bool _S906 = _S887 > 0.0f;
            float canonical_mis_1;
            if(_S906)
            {
                float _S907 = _S905 * _S886 * _S887;
                float _S908 = _S886 * _S887;
                float _S909 = resamplingTarget(float3 {_S904.x, _S904.y, _S904.z});
                float canonical_mis_2 = canonical_mis_0 + _S907 / (_S908 + _S900.c * _S909);
                canonical_mis_1 = canonical_mis_2;
            }
            else
            {
                canonical_mis_1 = canonical_mis_0;
            }
            float _S910 = resamplingTarget(_S900.f);
            float3  _S911 = float3 {_S902.x, _S902.y, _S902.z};
            Shift _S912 = Shift_x24init_0(_S911, _S902.w);
            float _S913 = _S905 * _S900.c * _S910;
            float _S914 = _S900.c * _S910;
            float _S915 = resamplingTarget(_S911);
            offerShifted(&sel_5, _S900, _S912, _S913 / (_S914 + _S886 * _S915));
            canonical_mis_0 = canonical_mis_1;
        }
        uint t_17 = t_15 + 1U;
        t_15 = t_17;
    }
    offerShifted(&sel_5, _S881, Shift_x24init_0(_S881.f, 1.0f), canonical_mis_0);
    Reservoir _S916 = finalize(sel_5, c_sum_0);
    fcptStoreReservoirPrevious((_S874), (_S916), ((&dom_4)->hit));
    fcptStorePreviousLayer((_S874), (5U), (make_uint4 (asuint_0((&(&dom_4)->hit)->uv).x, asuint_0((&(&dom_4)->hit)->uv).y, 0U, 0U)));
    fcptAddColor((_S874), (make_float4 ((&sel_5)->color.x, (&sel_5)->color.y, (&sel_5)->color.z, 0.0f)));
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
    uint _S917 = queuedShift_0(workgroup_id_1, local_invocation_index_4);
    bool _S918 = _S917 != 4294967295U;
    if(_S918)
    {
        uint2  _S919 = make_uint2 (_S917, _S917 >> 14U) & make_uint2 (16383U);
        int2  _S920 = make_int2 ((int)_S919.x, (int)_S919.y);
        ShiftJob _S921 = (ShiftJob{});
        ShiftJob shift_job_0 = _S921;
        Shift _S922 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
        uint _S923 = _S917 >> 28U;
        bool _S924 = spatialJob_0(_S920, _S923, &shift_job_0, true);
        Shift shifted_1;
        if(_S924)
        {
            Domain _S925 = (&shift_job_0)->dom;
            Reservoir _S926 = (&shift_job_0)->r;
            Shift _S927 = passShift_0(&_S925, &_S926);
            shifted_1 = _S927;
        }
        else
        {
            shifted_1 = _S922;
        }
        fcptStoreShiftData((_S920), (_S923), (make_uint4 (asuint_1(shifted_1.f).x, asuint_1(shifted_1.f).y, asuint_1(shifted_1.f).z, (F32_asuint((shifted_1.jac))))));
    }
    return;
}

static __device__ void restir_prepass_0(uint3  global_invocation_id_3, uint local_invocation_index_5)
{
    uint2  _S928 = uint2 {global_invocation_id_3.x, global_invocation_id_3.y};
    int2  _S929 = make_int2 ((int)_S928.x, (int)_S928.y);
    FixedArray<uint, 3>  _S930;
    spatialBins_0(_S929, &_S930);
    FixedArray<uint, 3>  _S931 = _S930;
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
        bool _S932 = (_S931[t_18]) == 40U;
        if(_S932)
        {
            fcptStoreShiftData((_S929), (t_18), (make_uint4 (0U)));
        }
        uint t_19 = t_18 + 1U;
        t_18 = t_19;
    }
    FixedArray<uint, 3>  _S933 = _S931;
    queueShifts_0(_S929, &_S933, global_invocation_id_3, local_invocation_index_5);
    return;
}

static __device__ void restir_count_0(uint3  global_invocation_id_4, uint local_invocation_index_6)
{
    uint2  _S934 = uint2 {global_invocation_id_4.x, global_invocation_id_4.y};
    int2  _S935 = make_int2 ((int)_S934.x, (int)_S934.y);
    FixedArray<uint, 3>  _S936;
    spatialBins_0(_S935, &_S936);
    FixedArray<uint, 3>  _S937 = _S936;
    countShifts_0(&_S937, local_invocation_index_6);
    return;
}

static __device__ void restir_temporal_shift_0(uint3  workgroup_id_2, uint local_invocation_index_7)
{
    uint _S938 = queuedShift_0(workgroup_id_2, local_invocation_index_7);
    bool _S939 = _S938 != 4294967295U;
    if(_S939)
    {
        uint2  _S940 = make_uint2 (_S938, _S938 >> 14U) & make_uint2 (16383U);
        int2  _S941 = make_int2 ((int)_S940.x, (int)_S940.y);
        int2  _S942 = storedNeighbor_0(_S941);
        uint _S943 = _S938 >> 28U;
        Shift _S944 = temporalShiftAt_0(_S941, _S942, _S943);
        fcptStoreTemporalShift((_S941), (_S943), (make_uint4 (asuint_1(_S944.f).x, asuint_1(_S944.f).y, asuint_1(_S944.f).z, (F32_asuint((_S944.jac))))));
    }
    return;
}

static __device__ void restir_temporal_prepass_0(uint3  global_invocation_id_5, uint local_invocation_index_8)
{
    uint2  _S945 = uint2 {global_invocation_id_5.x, global_invocation_id_5.y};
    int2  _S946 = make_int2 ((int)_S945.x, (int)_S945.y);
    FixedArray<uint, 3>  _S947;
    temporalBins_0(_S946, &_S947);
    FixedArray<uint, 3>  _S948 = _S947;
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
        bool _S949 = (_S948[t_20]) == 40U;
        if(_S949)
        {
            fcptStoreTemporalShift((_S946), (t_20), (make_uint4 (0U)));
        }
        uint t_21 = t_20 + 1U;
        t_20 = t_21;
    }
    FixedArray<uint, 3>  _S950 = _S948;
    queueShifts_0(_S946, &_S950, global_invocation_id_5, local_invocation_index_8);
    return;
}

static __device__ void restir_temporal_count_0(uint3  global_invocation_id_6, uint local_invocation_index_9)
{
    uint2  _S951 = uint2 {global_invocation_id_6.x, global_invocation_id_6.y};
    int2  _S952 = make_int2 ((int)_S951.x, (int)_S951.y);
    bool _S953 = (fcptSceneUnchanged());
    bool _S954 = !_S953;
    bool _S955;
    if(_S954)
    {
        uint2  _S956 = (fcptRenderSize());
        int2  _S957 = make_int2 ((int)_S956.x, (int)_S956.y);
        _S955 = all_0(_S952 < _S957);
    }
    else
    {
        _S955 = false;
    }
    if(_S955)
    {
        Reservoir _S958 = (fcptLoadReservoirInitial((_S952)));
        int2  _S959 = sampleNeighbor_0(_S952, _S958.seed);
        fcptStoreTemporalNeighbor((_S952), (_S959));
    }
    FixedArray<uint, 3>  _S960;
    temporalBins_0(_S952, &_S960);
    FixedArray<uint, 3>  _S961 = _S960;
    countShifts_0(&_S961, local_invocation_index_9);
    return;
}

static __device__ float interpolate_0(float a_9, float b_3, float t_22)
{
    return a_9 + (b_3 - a_9) * t_22;
}

static __device__ void restir_temporal_0(uint3  global_invocation_id_7)
{
    uint2  _S962 = uint2 {global_invocation_id_7.x, global_invocation_id_7.y};
    int2  _S963 = make_int2 ((int)_S962.x, (int)_S962.y);
    float3  _S964 = make_float3 (0.0f);
    FKHit _S965 = Hit_x24init_0(make_float2 (0.0f), 0U, 0U, 0U, 0.0f);
    Domain _S966 = Domain_x24init_0(_S964, _S964, &_S965, 0.0f, 0.0f);
    Domain dom_5 = _S966;
    bool _S967 = (fcptCurrentDomain((_S963), (&dom_5)));
    bool _S968 = !_S967;
    if(_S968)
    {
        Reservoir _S969 = (Reservoir{});
        fcptStoreReservoirTemporal((_S963), (_S969), ((&dom_5)->hit));
        return;
    }
    Reservoir _S970 = (fcptLoadReservoirInitial((_S963)));
    bool _S971 = (fcptTemporalQueued());
    bool _S972 = (fcptSceneUnchanged());
    bool _S973;
    if(_S972)
    {
        _S973 = true;
    }
    else
    {
        _S973 = !_S971;
    }
    int2  _S974;
    if(_S973)
    {
        int2  _S975 = sampleNeighbor_0(_S963, _S970.seed);
        _S974 = _S975;
    }
    else
    {
        int2  _S976 = storedNeighbor_0(_S963);
        _S974 = _S976;
    }
    bool _S977 = (_S974.x) >= int(0);
    Reservoir r_5;
    if(_S977)
    {
        Reservoir _S978 = (fcptLoadReservoirPrevious((_S974)));
        float _S979 = (F32_min((_S978.c), (20.0f)));
        uint _S980 = (fcptRestirDecorrelation());
        bool _S981 = _S980 == 1U;
        float c_t_0;
        if(_S981)
        {
            uint4  _S982 = (fcptDuplication((_S974)));
            float _S983 = (U32_asfloat((_S982.x)));
            float _S984 = interpolate_0(20.0f, 1.0f, (F32_pow((_S983), (0.10000000149011612f))));
            float _S985 = (F32_min((_S978.c), (_S984)));
            c_t_0 = _S985;
        }
        else
        {
            c_t_0 = _S979;
        }
        bool _S986 = (fcptSceneUnchanged());
        float4  _S987 = make_float4 (_S978.f.x, _S978.f.y, _S978.f.z, 1.0f);
        bool _S988 = !_S986;
        if(_S988)
        {
            _S973 = _S971;
        }
        else
        {
            _S973 = false;
        }
        float4  to_current_0;
        if(_S973)
        {
            uint4  _S989 = (fcptTemporalShift((_S963), (0U)));
            float4  _S990 = asfloat_0(_S989);
            to_current_0 = _S990;
        }
        else
        {
            if(_S988)
            {
                _S973 = !_S971;
            }
            else
            {
                _S973 = false;
            }
            if(_S973)
            {
                Shift _S991 = temporalShiftAt_0(_S963, _S974, 0U);
                float4  _S992 = make_float4 (_S991.f.x, _S991.f.y, _S991.f.z, _S991.jac);
                to_current_0 = _S992;
            }
            else
            {
                to_current_0 = _S987;
            }
        }
        Domain own_1 = _S966;
        if(_S986)
        {
            _S973 = true;
        }
        else
        {
            bool _S993 = (fcptPreviousScenes());
            bool _S994 = !_S993;
            if(_S994)
            {
                _S973 = (_S970.w) > 0.0f;
            }
            else
            {
                _S973 = false;
            }
            if(_S973)
            {
                bool _S995 = (fcptStoredDomainInitial((_S963), (_S970.seed), (&own_1)));
                _S973 = _S995;
            }
            else
            {
                _S973 = false;
            }
            if(_S973)
            {
                Domain _S996 = (fcptPreviousDomain((_S974), (_S970.seed)));
                Domain _S997 = _S996;
                Domain _S998 = own_1;
                bool _S999 = sameDomain_0(&_S997, &_S998);
                _S973 = _S999;
            }
            else
            {
                _S973 = false;
            }
        }
        float4  _S1000 = make_float4 (_S970.f.x, _S970.f.y, _S970.f.z, 1.0f);
        bool _S1001 = !_S973;
        if(_S1001)
        {
            _S973 = _S971;
        }
        else
        {
            _S973 = false;
        }
        float4  to_previous_0;
        if(_S973)
        {
            uint4  _S1002 = (fcptTemporalShift((_S963), (1U)));
            float4  _S1003 = asfloat_0(_S1002);
            to_previous_0 = _S1003;
        }
        else
        {
            if(_S1001)
            {
                _S973 = !_S971;
            }
            else
            {
                _S973 = false;
            }
            if(_S973)
            {
                Shift _S1004 = temporalShiftAt_0(_S963, _S974, 1U);
                float4  _S1005 = make_float4 (_S1004.f.x, _S1004.f.y, _S1004.f.z, _S1004.jac);
                to_previous_0 = _S1005;
            }
            else
            {
                to_previous_0 = _S1000;
            }
        }
        float _S1006 = resamplingTarget(_S970.f);
        float _S1007 = resamplingTarget(_S978.f);
        Selection _S1008 = (Selection{});
        Selection sel_6 = _S1008;
        uint _S1009 = (fcptFrame());
        uint _S1010 = hash(_S1009);
        uint _S1011 = global_invocation_id_7.x;
        uint2  _S1012 = (fcptRenderSize());
        uint _S1013 = stream(_S1010, _S1011 + _S1012.x * global_invocation_id_7.y);
        uint _S1014 = stream(_S1013, 194U);
        (&sel_6)->random_state = _S1014;
        float _S1015 = _S970.c * _S1006;
        float4  _S1016 = to_previous_0;
        float _S1017 = resamplingTarget(float3 {_S1016.x, _S1016.y, _S1016.z});
        float _S1018 = _S1015 / (_S1015 + c_t_0 * _S1017);
        float _S1019 = c_t_0 * _S1007;
        float4  _S1020 = to_current_0;
        float3  _S1021 = float3 {_S1020.x, _S1020.y, _S1020.z};
        float _S1022 = resamplingTarget(_S1021);
        float _S1023 = _S1019 / (_S1019 + _S970.c * _S1022);
        float2  _S1024 = make_float2 (_S1018, _S1023);
        offerShifted(&sel_6, _S970, Shift_x24init_0(_S970.f, 1.0f), _S1018);
        offerShifted(&sel_6, _S978, Shift_x24init_0(_S1021, to_current_0.w), _S1023);
        Reservoir _S1025 = finalize(sel_6, _S970.c + c_t_0);
        r_5 = _S1025;
    }
    else
    {
        r_5 = _S970;
    }
    fcptStoreReservoirTemporal((_S963), (r_5), ((&dom_5)->hit));
    return;
}

static __device__ void restir_initial_0(uint3  global_invocation_id_8)
{
    uint2  _S1026 = uint2 {global_invocation_id_8.x, global_invocation_id_8.y};
    int2  _S1027 = make_int2 ((int)_S1026.x, (int)_S1026.y);
    float3  _S1028 = make_float3 (0.0f);
    float2  _S1029 = make_float2 (0.0f);
    FKHit _S1030 = Hit_x24init_0(_S1029, 0U, 0U, 0U, 0.0f);
    Domain _S1031 = Domain_x24init_0(_S1028, _S1028, &_S1030, 0.0f, 0.0f);
    Domain dom_6 = _S1031;
    bool _S1032 = (fcptCurrentDomain((_S1027), (&dom_6)));
    bool _S1033 = !_S1032;
    if(_S1033)
    {
        Reservoir _S1034 = (Reservoir{});
        fcptStoreReservoirInitial((_S1027), (_S1034), ((&dom_6)->hit));
        return;
    }
    uint _S1035 = (fcptFrame());
    uint _S1036 = hash(_S1035);
    uint _S1037 = global_invocation_id_8.x;
    uint2  _S1038 = (fcptRenderSize());
    uint _S1039 = stream(_S1036, _S1037 + _S1038.x * global_invocation_id_8.y);
    Selection _S1040 = (Selection{});
    Selection initial_0 = _S1040;
    uint _S1041 = stream(_S1039, 193U);
    (&initial_0)->random_state = _S1041;
    bool _S1042 = (fcptRestirUsed());
    bool _S1043 = !_S1042;
    (&initial_0)->sums = _S1043;
    uint _S1044 = stream(_S1039, 0U);
    (&(&initial_0)->r)->seed = _S1044;
    FKHit _S1045 = Hit_x24init_0(_S1029, 4294967295U, 0U, 0U, 0.0f);
    uint _S1046 = (fcptSamples());
    float _S1047 = 1.0f / float(_S1046);
    FKHit hit_2 = _S1045;
    uint i_22 = 0U;
    float3  seen_1 = _S1028;
    for(;;)
    {
        uint _S1048 = (fcptSamples());
        if(i_22 < _S1048)
        {
        }
        else
        {
            break;
        }
        Reservoir _S1049 = (Reservoir{});
        Reservoir r_6 = _S1049;
        uint _S1050 = stream(_S1039, i_22);
        (&r_6)->seed = _S1050;
        Domain path_0 = _S1031;
        bool _S1051 = (fcptStoredDomainInitial((_S1027), ((&r_6)->seed), (&path_0)));
        bool _S1052 = !_S1051;
        if(_S1052)
        {
            float3  _S1053 = (fcptMissed((_S1027), (path_0), (_S1047)));
            float3  seen_2 = seen_1 + _S1053;
            seen_1 = seen_2;
            uint i_23 = i_22 + 1U;
            i_22 = i_23;
            continue;
        }
        Domain _S1054 = path_0;
        Reservoir _S1055 = r_6;
        Shift _S1056 = passWalk_0(&_S1054, &_S1055, false, _S1047, &initial_0);
        bool _S1057 = ((&(&initial_0)->r)->seed) == ((&r_6)->seed);
        FKHit hit_3;
        if(_S1057)
        {
            FKHit _S1058 = (&path_0)->hit;
            hit_3 = _S1058;
        }
        else
        {
            hit_3 = hit_2;
        }
        hit_2 = hit_3;
        uint i_23 = i_22 + 1U;
        i_22 = i_23;
    }
    uint _S1059 = (fcptSamples());
    float3  seen_3 = seen_1 + (&initial_0)->glow / make_float3 (float(_S1059));
    float3  _S1060 = seen_3 + (&initial_0)->color;
    bool _S1061 = (&initial_0)->sums;
    float3  _S1062 = _slang_select(_S1061, _S1060,seen_3);
    fcptAddColor((_S1027), (make_float4 (_S1062.x, _S1062.y, _S1062.z, 1.0f)));
    Reservoir _S1063 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S1027), (_S1063), (hit_2));
    return;
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_4, float3  origin_5, float3  smooth_n_3, float3  start_6)
{
    NEEVertex _S1064;
    (&_S1064)->none = none_0;
    (&_S1064)->pdf = pdf_4;
    (&_S1064)->origin = origin_5;
    (&_S1064)->smooth_n = smooth_n_3;
    (&_S1064)->start = start_6;
    return _S1064;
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
    Vertex _S1065;
    (&_S1065)->rough = rough_0;
    (&_S1065)->lobe = lobe_1;
    (&_S1065)->pdf = pdf_5;
    (&_S1065)->cos = cos_0;
    (&_S1065)->inside = inside_0;
    return _S1065;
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
    float3  _S1066 = exp_0((make_float3 (sigma_0) - extinction_0) * make_float3 (distance_2));
    float3  _S1067 = scatter_0 * _S1066 / make_float3 (sigma_0);
    float3  _S1068 = _slang_select(scatters_0, _S1067,_S1066);
    return _S1068;
}

static __device__ uint arrivalLobe_0(uint b_4, uint prev_lobe_0)
{
    bool _S1069 = b_4 > 0U;
    uint _S1070 = _slang_select(_S1069, prev_lobe_0,3U);
    return _S1070;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_0, uint depth_2, uint lobe_2, bool surface_6, float length_2, float width_1, FKHit * own_2, bool fiber_0)
{
    ShadowContext _S1071;
    (&_S1071)->extinction_behind = extinction_behind_0;
    (&_S1071)->extinction_front = extinction_front_0;
    (&_S1071)->fillings = fillings_0;
    (&_S1071)->side = side_0;
    (&_S1071)->depth = depth_2;
    (&_S1071)->lobe = lobe_2;
    (&_S1071)->surface = surface_6;
    (&_S1071)->length = length_2;
    (&_S1071)->width = width_1;
    (&_S1071)->own = *own_2;
    (&_S1071)->fiber = fiber_0;
    return _S1071;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1072 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1072)
    {
        return 0.07957746833562851f;
    }
    float _S1073 = g_0 * g_0;
    float _S1074 = 1.0f + _S1073 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1073) * 0.25f * 0.31830987334251404f / (_S1074 * (F32_sqrt((_S1074))));
}

__device__ float3  safeDivide(float3  a_10, float3  b_5)
{
    float3  _S1075 = a_10 / b_5;
    float3  _S1076 = make_float3 (0.0f);
    bool3  _S1077 = b_5 == _S1076;
    float3  _S1078 = _slang_select(_S1077, _S1076,_S1075);
    return _S1078;
}

static __device__ uint insertBits_0(uint e_2, uint newbits_0, uint offset_1, uint count_6)
{
    uint _S1079 = (1U << count_6) - 1U;
    return (e_2 & (~(_S1079 << offset_1))) | ((newbits_0 & _S1079) << offset_1);
}

__device__ Reservoir withEnd(Reservoir r_7, uint end_type_0, uint end_0, float3  f_6)
{
    Reservoir candidate_2 = r_7;
    uint _S1080 = insertBits_0(r_7.path, end_0, 0U, 5U);
    uint _S1081 = insertBits_0(_S1080, end_type_0, 12U, 3U);
    (&candidate_2)->path = _S1081;
    (&candidate_2)->f = f_6;
    return candidate_2;
}

__device__ float survivalProbability(float3  throughput_0, float density_1)
{
    return (F32_min(((F32_max(((F32_max((throughput_0.x), ((F32_max((throughput_0.y), (throughput_0.z)))))) / density_1), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_10)
{
    Random _S1082 = pcg(random_state_10);
    Random _S1083 = pcg(_S1082.state);
    float _S1084 = 1.0f - 2.0f * _S1082.value;
    float _S1085 = (F32_sqrt(((F32_max((1.0f - _S1084 * _S1084), (0.0f))))));
    float _S1086 = 6.28318548202514648f * _S1083.value;
    return make_float3 (_S1085 * (F32_cos((_S1086))), _S1085 * (F32_sin((_S1086))), _S1084);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_12, uint random_state_11, float * pdf_6)
{
    bool _S1087 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1087)
    {
        *pdf_6 = 0.07957746833562851f;
        float3  _S1088 = isotropic_0(random_state_11);
        return _S1088;
    }
    Random _S1089 = pcg(random_state_11);
    Random _S1090 = pcg(_S1089.state);
    float _S1091 = g_1 * g_1;
    float _S1092 = 2.0f * g_1;
    float _S1093 = (1.0f - _S1091) / (1.0f - g_1 + _S1092 * _S1089.value);
    float _S1094 = clamp_1((1.0f + _S1091 - _S1093 * _S1093) / _S1092, -1.0f, 1.0f);
    float _S1095 = (F32_sqrt(((F32_max((1.0f - _S1094 * _S1094), (0.0f))))));
    float _S1096 = 6.28318548202514648f * _S1090.value;
    float _S1097 = phaseHG_0(g_1, _S1094);
    *pdf_6 = _S1097;
    float3  _S1098 = tangentToWorld(make_float3 (_S1095 * (F32_cos((_S1096))), _S1094, _S1095 * (F32_sin((_S1096)))), dir_12);
    float3  _S1099 = ((((_S1098)) * make_float3(rnorm3df(((_S1098)).x, ((_S1098)).y, ((_S1098)).z))));
    return _S1099;
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_0, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_1, float velvet_0, float3  toon_2, float dispersion_0)
{
    BSDFMaterial _S1100;
    (&_S1100)->albedo = albedo_1;
    (&_S1100)->emissive = emissive_1;
    (&_S1100)->roughness = roughness_0;
    (&_S1100)->metallic = metallic_0;
    (&_S1100)->transmission = transmission_0;
    (&_S1100)->ior = ior_0;
    (&_S1100)->absorption = absorption_0;
    (&_S1100)->specular_tint = specular_tint_0;
    (&_S1100)->specular_level = specular_level_0;
    (&_S1100)->translucent = translucent_0;
    (&_S1100)->sheen = sheen_2;
    (&_S1100)->sheen_roughness = sheen_roughness_0;
    (&_S1100)->anisotropy = anisotropy_0;
    (&_S1100)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1100)->tangent = tangent_1;
    (&_S1100)->velvet = velvet_0;
    (&_S1100)->toon = toon_2;
    (&_S1100)->dispersion = dispersion_0;
    return _S1100;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1101;
    (&_S1101)->scatter = scatter_1;
    (&_S1101)->extinction = extinction_1;
    (&_S1101)->g = g_2;
    return _S1101;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_4, float3  geometry_n_2, float geometry_offset_2, BSDFMaterial * material_10, bool skip_0, uint random_state_12, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0)
{
    FKSurface _S1102;
    (&_S1102)->smooth_n = smooth_n_4;
    (&_S1102)->geometry_n = geometry_n_2;
    (&_S1102)->geometry_offset = geometry_offset_2;
    (&_S1102)->material = *material_10;
    (&_S1102)->skip = skip_0;
    (&_S1102)->random_state = random_state_12;
    (&_S1102)->coverage = coverage_0;
    (&_S1102)->encloses = encloses_0;
    (&_S1102)->volume = *volume_0;
    (&_S1102)->fills = fills_0;
    (&_S1102)->hair = hair_0;
    return _S1102;
}

static __device__ FKSurface emitting_0(FKSurface * surface_7, bool top_0)
{
    FKSurface lower_0 = *surface_7;
    float3  _S1103 = (&surface_7->material)->emissive;
    float3  _S1104 = make_float3 (0.0f);
    bool _S1105 = !top_0;
    float3  _S1106 = _slang_select(_S1105, _S1104,_S1103);
    (&(&lower_0)->material)->emissive = _S1106;
    return lower_0;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_8, float u_1)
{
    float _S1107 = surface_8->coverage;
    bool _S1108 = u_1 < _S1107;
    if(_S1108)
    {
        return *surface_8;
    }
    float3  _S1109 = make_float3 (0.0f);
    float3  _S1110 = make_float3 (1.0f);
    BSDFMaterial _S1111 = Material_x24init_0(_S1109, _S1109, 0.0f, 0.0f, 0.0f, 0.0f, _S1109, _S1110, 1.0f, _S1109, _S1109, 0.5f, 0.0f, 0.0f, _S1109, 0.0f, _S1109, 0.0f);
    BSDFMaterial material_11 = _S1111;
    (&material_11)->albedo = _S1110;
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
    bool _S1112 = transmission_1 > 0.0f;
    bool _S1113;
    if(_S1112)
    {
        _S1113 = true;
    }
    else
    {
        _S1113 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1114 = _slang_select(_S1113, 1.0f,-1.0f);
    return _S1114;
}

static __device__ bool arrivesBehind_0(float3  dir_13, float3  n_10)
{
    return (dot_0(dir_13, n_10)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_9, float3  dir_14)
{
    float3  _S1115 = surface_9->geometry_n;
    float _S1116 = facingSign((&surface_9->material)->transmission, surface_9->geometry_n, dir_14);
    FKSurface faced_0 = *surface_9;
    float3  _S1117 = surface_9->smooth_n * make_float3 (_S1116);
    (&faced_0)->smooth_n = _S1117;
    float3  _S1118 = _S1115 * make_float3 (_S1116);
    (&faced_0)->geometry_n = _S1118;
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
    float3  _S1119 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_3) * log_0(_S1119));
}

__device__ bool dispersive(BSDFMaterial material_12)
{
    bool _S1120 = (material_12.dispersion) > 0.0f;
    bool _S1121;
    if(_S1120)
    {
        _S1121 = (material_12.ior) != 1.0f;
    }
    else
    {
        _S1121 = false;
    }
    return _S1121;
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
        uint _S1122 = (low_1 + high_1 + 1U) / 2U;
        bool _S1123 = (WAVELENGTH_CDF_0[_S1122]) <= u_2;
        if(_S1123)
        {
            low_1 = _S1122;
        }
        else
        {
            uint _S1124 = _S1122 - 1U;
            high_1 = _S1124;
        }
    }
    uint _S1125 = low_1;
    float _S1126 = WAVELENGTH_CDF_0[low_1 + 1U] - WAVELENGTH_CDF_0[low_1];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_1) + (u_2 - WAVELENGTH_CDF_0[_S1125]) / _S1126), _S1126 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_0)
{
    float _S1127 = clamp_1((wavelength_0 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1128 = (U32_min((uint(_S1127)), (79U)));
    uint _S1129 = 3U * _S1128;
    float3  _S1130 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1129], WAVELENGTH_WEIGHTS_0[_S1129 + 1U], WAVELENGTH_WEIGHTS_0[_S1129 + 2U]);
    float3  _S1131 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1129 + 3U], WAVELENGTH_WEIGHTS_0[_S1129 + 4U], WAVELENGTH_WEIGHTS_0[_S1129 + 5U]);
    return _S1130 + (_S1131 - _S1130) * make_float3 (_S1127 - float(_S1128));
}

__device__ float dispersedIor(float ior_1, float dispersion_1, float wavelength_1)
{
    float _S1132 = (ior_1 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    float _S1133 = _S1132 * (1.0f / (wavelength_1 * wavelength_1) - 2.89662933349609375f);
    bool _S1134 = dispersion_1 > 0.0f;
    float _S1135 = _slang_select(_S1134, _S1133,0.0f);
    return ior_1 + _S1135;
}

__device__ float2  vertexEta(BSDFMaterial material_13, float n_dot_v_0)
{
    bool _S1136 = n_dot_v_0 < 0.0f;
    float _S1137 = _slang_select(_S1136, material_13.ior,1.0f);
    float _S1138 = _slang_select(_S1136, 1.0f,material_13.ior);
    return make_float2 (_S1137, _S1138);
}

__device__ bool neeDecision(BSDFMaterial material_14, float n_dot_v_1, float eta_i_5, float eta_o_5)
{
    float _S1139 = fresnel((F32_abs((n_dot_v_1))), eta_i_5, eta_o_5);
    float3  _S1140 = mix_0(make_float3 (_S1139), material_14.albedo, material_14.metallic);
    float _S1141 = rgb_to_greyscale(_S1140);
    float _S1142 = (F32_max(((1.0f - _S1141) * (1.0f - material_14.metallic) * (1.0f - material_14.transmission)), (0.0f)));
    bool _S1143 = _S1142 > 0.03999999910593033f;
    bool _S1144;
    if(_S1143)
    {
        _S1144 = true;
    }
    else
    {
        _S1144 = (material_14.roughness) > 0.10000000149011612f;
    }
    return _S1144;
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_15)
{
    float _S1145 = rgb_to_greyscale(material_15->translucent);
    return _S1145 > 0.0f;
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
    MediumSides _S1146;
    (&_S1146)->behind = *behind_0;
    (&_S1146)->front = *front_0;
    (&_S1146)->fillings = fillings_1;
    (&_S1146)->face = face_1;
    return _S1146;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_10, FKMedium * medium_0, uint filling_0, float3  dir_15, FKMedium * outside_0)
{
    float3  _S1147 = surface_10->geometry_n;
    MediumSides _S1148 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_10->geometry_n);
    MediumSides sides_0 = _S1148;
    bool _S1149 = surface_10->encloses;
    if(_S1149)
    {
        (&sides_0)->behind = surface_10->volume;
        *&((&(&sides_0)->fillings)->x) = surface_10->fills;
        bool _S1150 = (dot_0(dir_15, _S1147)) > 0.0f;
        if(_S1150)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_11, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_16, uint depth_3, uint lobe_3, float length_3, float width_2, FKHit * own_3, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1151 = surface_11->geometry_n;
    ShadowContext _S1152 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_11->geometry_n, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
    bool _S1153 = surface_11->encloses;
    ShadowContext context_4;
    if(_S1153)
    {
        FKSurface faced_1 = *surface_11;
        float3  _S1154 = - _S1151;
        float3  _S1155 = _slang_select(turned_0, _S1154,_S1151);
        (&faced_1)->geometry_n = _S1155;
        FKMedium _S1156 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1157 = faced_1;
        FKMedium _S1158 = _S1156;
        MediumSides _S1159 = mediumSides_0(&_S1157, &_S1158, filling_1, dir_16, outside_1);
        ShadowContext _S1160 = ShadowContext_x24init_0(_S1159.behind.extinction, _S1159.front.extinction, _S1159.fillings, _S1151, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
        if(turned_0)
        {
            uint2  _S1161 = _S1159.fillings;
            ShadowContext _S1162 = ShadowContext_x24init_0(_S1159.front.extinction, _S1159.behind.extinction, uint2 {_S1161.y, _S1161.x}, _S1151, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
            context_4 = _S1162;
        }
        else
        {
            context_4 = _S1160;
        }
    }
    else
    {
        context_4 = _S1152;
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
    float3  _S1163 = light_2->dir;
    bool _S1164 = (dot_0(geometry_n_3, - in_dir_8) * dot_0(geometry_n_3, light_2->dir)) <= 0.0f;
    FixedArray<float3 , 5>  throughputs_1;
    FixedArray<float, 5>  pdfs_4;
    float3  _S1165 = BSDF(in_dir_8, _S1163, smooth_n_5, *material_16, eta_i_6, eta_o_6, _S1164, random_state_13, &throughputs_1, &pdfs_4);
    bool _S1166 = !competing_1;
    bool _S1167;
    if(_S1166)
    {
        _S1167 = true;
    }
    else
    {
        _S1167 = (light_2->density) == 0.0f;
    }
    if(_S1167)
    {
        return _S1165 * light_2->radiance;
    }
    float3  _S1168 = make_float3 (0.0f);
    uint i_28 = 0U;
    float3  weighted_0 = _S1168;
    for(;;)
    {
        if(i_28 < 5U)
        {
        }
        else
        {
            break;
        }
        bool _S1169 = (pdfs_4[i_28]) > 0.0f;
        if(_S1169)
        {
            float _S1170 = light_2->density;
            float _S1171 = pdfs_4[i_28] / light_2->density;
            float3  weighted_1 = weighted_0 + throughputs_1[i_28] * make_float3 (pdfs_4[i_28]) / make_float3 (_S1170 * (1.0f + _S1171 * _S1171));
            weighted_0 = weighted_1;
        }
        uint i_29 = i_28 + 1U;
        i_28 = i_29;
    }
    return weighted_0 * light_2->radiance * make_float3 (light_2->density);
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_1, uint random_state_14, bool refracted_3, uint lobe_4, float pdf_7)
{
    SampleBSDF _S1172;
    (&_S1172)->unit_direction = unit_direction_1;
    (&_S1172)->throughput = throughput_1;
    (&_S1172)->random_state = random_state_14;
    (&_S1172)->refracted = refracted_3;
    (&_S1172)->lobe = lobe_4;
    (&_S1172)->pdf = pdf_7;
    return _S1172;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_9, float3  n_i_13, float n_i_dot_v_3, BSDFMaterial material_17, Weights w_14, uint random_state_15)
{
    float3  _S1173 = make_float3 (1.0f);
    SampleBSDF _S1174 = SampleBSDF_x24init_0(_S1173, _S1173, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S1174;
    Random _S1175 = pcg(random_state_15);
    Random _S1176 = pcg(_S1175.state);
    (&sample_1)->random_state = _S1176.state;
    float _S1177 = _S1175.value;
    float _S1178 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1177 * _S1177))))));
    float _S1179 = 6.28318548202514648f * _S1176.value;
    float3  _S1180 = tangentToWorld(make_float3 (_S1178 * (F32_cos((_S1179))), _S1175.value, _S1178 * (F32_sin((_S1179)))), n_i_13);
    (&sample_1)->unit_direction = _S1180;
    (&sample_1)->lobe = 4U;
    float3  _S1181 = sheenVelvetBSDF((&sample_1)->unit_direction, v_9, n_i_13, material_17, w_14);
    (&sample_1)->throughput = _S1181;
    float _S1182 = sheenVelvetPDF(_S1175.value, n_i_dot_v_3, w_14);
    (&sample_1)->pdf = _S1182;
    return sample_1;
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1183 = (F32_sqrt((random_1_0)));
    float _S1184 = 6.28318548202514648f * random_2_0;
    float _S1185 = _S1183 * (F32_cos((_S1184)));
    float _S1186 = _S1183 * (F32_sin((_S1184)));
    float _S1187 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1185 * _S1185 - _S1186 * _S1186))))));
    return make_float3 (_S1185, _S1187, _S1186);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_3, float3  n_i_14, float n_i_dot_v_4, BSDFMaterial material_18, Weights w_15, uint random_state_16)
{
    float3  _S1188 = make_float3 (1.0f);
    SampleBSDF _S1189 = SampleBSDF_x24init_0(_S1188, _S1188, 0U, false, 0U, 0.0f);
    SampleBSDF sample_2 = _S1189;
    Random _S1190 = pcg(random_state_16);
    Random _S1191 = pcg(_S1190.state);
    (&sample_2)->random_state = _S1191.state;
    float3  _S1192 = sampleCosWeightedHemisphere(_S1190.value, _S1191.value);
    float _S1193 = translucentShare(material_18);
    bool _S1194 = u_3 < (w_15.p_diffuse * _S1193);
    float _S1195 = _S1192.y;
    float _S1196 = - _S1195;
    float _S1197 = _slang_select(_S1194, _S1196,_S1195);
    float3  _S1198 = tangentToWorld(make_float3 (_S1192.x, _S1197, _S1192.z), n_i_14);
    (&sample_2)->unit_direction = _S1198;
    (&sample_2)->refracted = _S1194;
    (&sample_2)->lobe = 0U;
    float3  _S1199 = diffuseBSDF((&sample_2)->unit_direction, n_i_14, material_18, w_15);
    (&sample_2)->throughput = _S1199;
    float _S1200 = diffusePDF(_S1197, n_i_dot_v_4, material_18, w_15);
    (&sample_2)->pdf = _S1200;
    return sample_2;
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_15, ToonProfile profile_3, Weights w_16, uint random_state_17)
{
    float3  _S1201 = make_float3 (1.0f);
    Random _S1202 = pcg(random_state_17);
    Random _S1203 = pcg(_S1202.state);
    float _S1204 = _S1202.value * profile_3.norm / 6.28318548202514648f;
    float _S1205 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1204)))), (1.0f))))));
    float _S1206 = (F32_acos((clamp_1(1.0f - _S1204, -1.0f, 1.0f))));
    float _S1207 = _slang_select(profile_3.glossy, _S1206,_S1205);
    float _S1208 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1209 = _S1207 < (profile_3.a);
    float _S1210 = _slang_select(_S1209, _S1207,_S1208);
    float t_23 = _S1210;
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
        float _S1211 = toonP(t_23, profile_3.a, profile_3.s);
        float _S1212 = _S1211 * (F32_sin((t_23)));
        float _S1213 = (F32_cos((t_23)));
        float _S1214 = _slang_select(profile_3.glossy, 1.0f,_S1213);
        float _S1215 = _S1212 * _S1214;
        float _S1216 = toonIntegral(t_23, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1217 = (_S1216 - _S1204) / _S1215;
        bool _S1218 = _S1215 > 0.0f;
        float _S1219 = _slang_select(_S1218, _S1217,0.0f);
        float _S1220 = clamp_1(t_23 - _S1219, 0.0f, profile_3.b);
        int k_1 = k_0 + int(1);
        t_23 = _S1220;
        k_0 = k_1;
    }
    float _S1221 = 6.28318548202514648f * _S1203.value;
    float _S1222 = (F32_sin((t_23)));
    float3  _S1223 = tangentToWorld(make_float3 (_S1222 * (F32_cos((_S1221))), (F32_cos((t_23))), _S1222 * (F32_sin((_S1221)))), profile_3.axis);
    float3  _S1224 = toonBSDF(_S1223, n_i_15, profile_3, w_16);
    bool _S1225 = (dot_0(n_i_15, _S1223)) < 0.0f;
    float _S1226 = toonPDF(_S1223, n_i_15, profile_3, w_16);
    return SampleBSDF_x24init_0(_S1223, _S1224, _S1203.state, _S1225, 6U, _S1226);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_3, float3  n_i_16, float alpha_8, AnisotropicFrame frame_6, BSDFMaterial material_19, Weights w_17, float pdf_h_3, float eta_i_7, float eta_o_7, uint random_state_18)
{
    float3  _S1227 = make_float3 (1.0f);
    SampleBSDF _S1228 = SampleBSDF_x24init_0(_S1227, _S1227, 0U, false, 0U, 0.0f);
    SampleBSDF sample_3 = _S1228;
    (&sample_3)->unit_direction = w_17.refracted;
    (&sample_3)->random_state = random_state_18;
    (&sample_3)->refracted = true;
    (&sample_3)->lobe = 1U;
    float3  _S1229 = refractBSDF((&sample_3)->unit_direction, n_i_16, alpha_8, frame_6, material_19, w_17);
    (&sample_3)->throughput = _S1229;
    float _S1230 = refractPDF(dot_0((&sample_3)->unit_direction, ggx_n_3), pdf_h_3, w_17, eta_i_7, eta_o_7);
    (&sample_3)->pdf = _S1230;
    return sample_3;
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_9, float3  ggx_n_4, float3  n_i_17, float alpha_9, AnisotropicFrame frame_7, Weights w_18, float pdf_h_4, uint random_state_19)
{
    float3  _S1231 = make_float3 (1.0f);
    SampleBSDF _S1232 = SampleBSDF_x24init_0(_S1231, _S1231, 0U, false, 0U, 0.0f);
    SampleBSDF sample_4 = _S1232;
    float3  _S1233 = reflect_0(in_dir_9, ggx_n_4);
    float3  _S1234 = ((((_S1233)) * make_float3(rnorm3df(((_S1233)).x, ((_S1233)).y, ((_S1233)).z))));
    (&sample_4)->unit_direction = _S1234;
    (&sample_4)->random_state = random_state_19;
    (&sample_4)->lobe = 2U;
    float3  _S1235 = reflectBSDF((&sample_4)->unit_direction, n_i_17, alpha_9, frame_7, w_18);
    (&sample_4)->throughput = _S1235;
    float _S1236 = reflectPDF(pdf_h_4, w_18);
    (&sample_4)->pdf = _S1236;
    return sample_4;
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_10, float3  n_11, BSDFMaterial material_20, float eta_i_8, float eta_o_8, uint random_init_0, float2  screen_space_0)
{
    uint random_state_20 = random_init_0;
    float3  _S1237 = negate_0(in_dir_10);
    float _S1238 = dot_0(n_11, _S1237);
    float _S1239 = sign_0(_S1238);
    float3  n_i_18 = n_11 * make_float3 (_S1239);
    float _S1240 = (F32_abs((_S1238)));
    float _S1241 = material_20.roughness;
    float _S1242 = _S1241 * _S1241;
    AnisotropicFrame _S1243 = anisotropicFrame(material_20, n_i_18);
    SheenProfile _S1244 = sheenProfile(_S1237, n_i_18, material_20);
    float3  _S1245 = sampleHalfVector(_S1237, n_i_18, _S1242, _S1243, &random_state_20);
    Weights _S1246 = lobeWeights(in_dir_10, _S1237, n_i_18, _S1245, _S1243, _S1244, material_20, eta_i_8, eta_o_8);
    Random _S1247 = pcg(random_state_20);
    random_state_20 = _S1247.state;
    bool _S1248 = (_S1247.value) < (_S1246.p_sheen_velvet);
    if(_S1248)
    {
        SampleBSDF _S1249 = sheenVelvetSample(_S1237, n_i_18, _S1240, material_20, _S1246, random_state_20);
        return _S1249;
    }
    float _S1250 = _S1247.value - _S1246.p_sheen_velvet;
    bool _S1251 = _S1250 < (_S1246.p_diffuse);
    if(_S1251)
    {
        SampleBSDF _S1252 = diffuseSample(_S1250, n_i_18, _S1240, material_20, _S1246, random_state_20);
        return _S1252;
    }
    bool _S1253 = _S1250 < (_S1246.p_diffuse + _S1246.p_toon);
    if(_S1253)
    {
        ToonProfile _S1254 = toonProfile(_S1237, n_i_18, material_20);
        SampleBSDF _S1255 = toonSample(n_i_18, _S1254, _S1246, random_state_20);
        return _S1255;
    }
    float _S1256 = vndfPDF(_S1237, _S1245, n_i_18, _S1240, _S1242, _S1243, _S1246.v_dot_h);
    bool _S1257 = (_S1250 - _S1246.p_toon) < (_S1246.p_diffuse + _S1246.p_refract);
    if(_S1257)
    {
        SampleBSDF _S1258 = refractSample(_S1245, n_i_18, _S1242, _S1243, material_20, _S1246, _S1256, eta_i_8, eta_o_8, random_state_20);
        return _S1258;
    }
    SampleBSDF _S1259 = reflectSample(in_dir_10, _S1245, n_i_18, _S1242, _S1243, _S1246, _S1256, random_state_20);
    return _S1259;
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
    bool _S1260;
    bool _S1261;
    bool _S1262;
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
    int _S1263;
    Shift ended_0;
    float density_3;
    float spread_2;
    float width_4;
    float sky_pdf_1;
    float spread_3;
    float width_5;
    uint b_7;
    float3  _S1264 = make_float3 (0.0f);
    Shift _S1265 = Shift_x24init_0(_S1264, 0.0f);
    uint _S1266 = r_8->path;
    uint _S1267 = extractBits_0(r_8->path, 0U, 5U);
    uint _S1268 = extractBits_0(_S1266, 5U, 5U);
    uint _S1269 = extractBits_0(_S1266, 10U, 2U);
    uint _S1270 = extractBits_0(_S1266, 12U, 3U);
    bool passes_0;
    if(replay_1)
    {
        bool _S1271 = _S1270 == 4U;
        uint _S1272 = _slang_select(_S1271, 1U,0U);
        uint _S1273 = _S1267 + _S1272;
        uint _S1274 = (fcptMaxBounces());
        bool _S1275 = _S1270 == 1U;
        if(_S1275)
        {
            passes_0 = true;
        }
        else
        {
            passes_0 = _S1270 == 2U;
        }
        uint _S1276 = _slang_select(passes_0, 1U,0U);
        passes_0 = _S1273 > (_S1274 + _S1276);
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        return _S1265;
    }
    uint _S1277 = _S1268 - 1U;
    bool _S1278 = _S1270 == 3U;
    uint _S1279 = _slang_select(_S1278, 1U,0U);
    uint _S1280 = _S1267 + _S1279;
    bool _S1281 = _S1269 == 0U;
    uint _S1282 = _slang_select(_S1281, _S1280,_S1277);
    FKHit _S1283 = (fcptReservoirHit((*r_8)));
    float3  _S1284 = dom_7->x0;
    float3  _S1285 = dom_7->x1 - dom_7->x0;
    float3  _S1286 = ((((_S1285)) * make_float3(rnorm3df(((_S1285)).x, ((_S1285)).y, ((_S1285)).z))));
    FKRay _S1287 = Ray_x24init_0(dom_7->x1, _S1286);
    FKRay ray_2 = _S1287;
    FKHit hit_4 = dom_7->hit;
    float3  scatter_in_0 = _S1264;
    float3  throughput_3 = make_float3 (1.0f);
    float3  weight_1 = throughput_3;
    float3  glowed_0 = _S1264;
    float3  extinction_in_0 = _S1264;
    float g_in_0 = 0.0f;
    uint filling_2 = 4294967295U;
    float _S1288 = dom_7->spread;
    float _S1289 = dom_7->width;
    float _S1290 = length_0(_S1285);
    NEEVertex _S1291 = NEEVertex_x24init_0(true, 0.0f, _S1264, _S1264, _S1264);
    NEEVertex nee_vertex_0 = _S1291;
    Vertex _S1292 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    Vertex prev_0 = _S1292;
    Reservoir _S1293 = (Reservoir{});
    Reservoir chain_0 = _S1293;
    uint _S1294 = r_8->seed;
    (&chain_0)->seed = r_8->seed;
    (&ray_2)->origin = _S1284;
    (&hit_4)->distance = _S1290;
    FKMedium _S1295 = (fcptCameraMedium(((&ray_2)->unit_direction), ((&hit_4)->distance), (&filling_2)));
    uint _S1296 = filling_2;
    bool _S1297 = (fcptVaryingUsed());
    uint _S1298 = _slang_select(_S1297, _S1296,4294967295U);
    filling_2 = _S1298;
    scatter_in_0 = _S1295.scatter;
    extinction_in_0 = _S1295.extinction;
    g_in_0 = _S1295.g;
    Reservoir _S1299 = chain_0;
    uint _S1300 = filling_2;
    for(;;)
    {
        bool _S1301 = (fcptVaryingUsed());
        if(_S1301)
        {
            passes_0 = _S1300 != 4294967295U;
        }
        else
        {
            passes_0 = false;
        }
        if(passes_0)
        {
            float _S1302 = (fcptMajorant((_S1300)));
            spread_1 = _S1302;
        }
        else
        {
            spread_1 = (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f;
        }
        if(replay_1)
        {
            turned_1 = 4294967295U == _S1282;
        }
        else
        {
            turned_1 = false;
        }
        if(turned_1)
        {
            turned_1 = _S1269 == 1U;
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
            ended_0 = _S1265;
            sky_pdf_0 = 0.0f;
            spread_1 = _S1288;
            width_3 = _S1289;
            density_2 = 1.0f;
            throughput_2 = throughput_3;
            b_6 = 4294967295U;
            passes_0 = true;
            break;
        }
        bool _S1303 = (&prev_0)->rough;
        if(_S1303)
        {
            turned_1 = !(spread_1 > 0.0f);
        }
        else
        {
            turned_1 = false;
        }
        (&prev_0)->rough = turned_1;
        uint _S1304 = stream(_S1294, 384U);
        uint tracking_0 = _S1304;
        weight_1 = throughput_3;
        glowed_0 = _S1264;
        b_6 = 4294967295U;
        throughput_2 = throughput_3;
        density_2 = 1.0f;
        threshold_0 = _S1288;
        width_3 = _S1289;
        sky_pdf_0 = 0.0f;
        for(;;)
        {
            if(((&hit_4)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S1263 = int(1);
                break;
            }
            uint _S1305 = b_6 + 320U;
            bool _S1306 = b_6 == 4294967295U;
            uint _S1307 = _slang_select(_S1306, 384U,_S1305);
            uint _S1308 = stream(_S1294, _S1307);
            Random _S1309 = pcg(_S1308);
            float _S1310 = - (F32_log((1.0f - _S1309.value))) / spread_1;
            if(passes_0)
            {
                float3  _S1311 = (&ray_2)->origin;
                float3  _S1312 = (&ray_2)->unit_direction;
                float _S1313 = (&hit_4)->distance;
                uint _S1314 = _slang_select(_S1306, 0U,b_6);
                uint _S1315 = (&prev_0)->lobe;
                uint _S1316 = _slang_select(_S1306, 3U,_S1315);
                float _S1317 = (fcptTrackMedium((_S1300), (_S1311), (_S1312), (_S1313), (&tracking_0), (&weight_1), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1314), (_S1316), (_S1306)));
                wavelength_2 = _S1317;
            }
            else
            {
                wavelength_2 = _S1310;
            }
            bool _S1318 = !(wavelength_2 < ((&hit_4)->distance));
            if(_S1318)
            {
                _S1263 = int(1);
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
                uint _S1319 = b_6 + 1U;
                uint _S1320 = (fcptMaxBounces());
                is_inside_6 = _S1319 <= _S1320;
            }
            else
            {
                is_inside_6 = false;
            }
            if(is_inside_6)
            {
                float3  _S1321 = throughput_2 * glowed_0 / make_float3 (density_2);
                float3  _S1322 = sel_7->glow + _S1321;
                sel_7->glow = _S1322;
            }
            else
            {
            }
            glowed_0 = _S1264;
            uint b_8 = b_6 + 1U;
            uint _S1323 = (fcptMaxBounces());
            bool _S1324 = b_8 > _S1323;
            if(_S1324)
            {
                _S1263 = int(0);
                ended_0 = _S1265;
                spread_1 = threshold_0;
                wavelength_2 = width_3;
                chain_throughput_0 = throughput_2;
                layer_0 = b_8;
                break;
            }
            float3  _S1325 = (&ray_2)->origin + make_float3 (wavelength_2) * (&ray_2)->unit_direction;
            (&ray_2)->origin = _S1325;
            float3  _S1326 = flightWeight_0(scatter_in_0, extinction_in_0, spread_1, wavelength_2, true);
            float3  _S1327 = weight_1;
            float3  _S1328 = _slang_select(passes_0, _S1327,_S1326);
            float3  throughput_4 = throughput_2 * _S1328;
            uint _S1329 = stream(_S1294, b_8 + 320U);
            tracking_0 = _S1329;
            weight_1 = throughput_3;
            float width_6 = width_3 + threshold_0 * wavelength_2;
            float _S1330 = threshold_0 + 3.14159274101257324f;
            bool _S1331 = !replay_1;
            if(_S1331)
            {
                viewed_0 = true;
            }
            else
            {
                bool _S1332 = b_8 == _S1282;
                if(_S1332)
                {
                    viewed_0 = !passes_0;
                }
                else
                {
                    viewed_0 = false;
                }
            }
            TreeSample _S1333 = TreeSample_x24init_0(_S1264, _S1264, 0.0f, 0U);
            if(viewed_0)
            {
                float3  _S1334 = (&ray_2)->origin;
                float3  _S1335 = (&ray_2)->unit_direction;
                float3  _S1336 = (&ray_2)->unit_direction;
                uint _S1337 = stream(_S1294, b_8 + 64U);
                float3  _S1338 = extinction_in_0;
                float3  _S1339 = extinction_in_0;
                uint2  _S1340 = make_uint2 (_S1300);
                float3  _S1341 = (&ray_2)->unit_direction;
                uint _S1342 = arrivalLobe_0(b_8, (&prev_0)->lobe);
                FKHit _S1343 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1344 = _S1343;
                ShadowContext _S1345 = ShadowContext_x24init_0(_S1338, _S1339, _S1340, _S1341, b_8, _S1342, false, wavelength_2, width_6, &_S1344, false);
                ShadowContext _S1346 = _S1345;
                TreeSample _S1347 = sampleLightTree_0(_S1334, _S1335, _S1336, 0.0f, true, _S1337, &_S1346);
                light_3 = _S1347;
            }
            else
            {
                light_3 = _S1333;
            }
            float _S1348 = phaseHG_0(g_in_0, dot_0((&ray_2)->unit_direction, light_3.dir));
            uint _S1349 = (fcptMaxBounces());
            bool _S1350 = b_8 < _S1349;
            if(_S1350)
            {
                _S1260 = (light_3.density) > 0.0f;
            }
            else
            {
                _S1260 = false;
            }
            float _S1351 = _slang_select(_S1260, _S1348,0.0f);
            float3  _S1352 = throughput_4 * light_3.radiance;
            float _S1353 = powerHeuristic(light_3.density, _S1351);
            float3  _S1354 = _S1352 * make_float3 (_S1348 * _S1353);
            float3  _S1355 = _slang_select(viewed_0, _S1354,_S1264);
            if(replay_1)
            {
                _S1261 = b_8 == _S1282;
            }
            else
            {
                _S1261 = false;
            }
            if(_S1261)
            {
                bool _S1356 = _S1269 == 2U;
                if(_S1356)
                {
                    float _S1357 = resamplingTarget(_S1355);
                    passes_0 = _S1357 > 0.0f;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    Shift _S1358 = Shift_x24init_0(_S1355, 1.0f);
                    _S1263 = int(0);
                    ended_0 = _S1358;
                    spread_1 = _S1330;
                    wavelength_2 = width_6;
                    chain_throughput_0 = throughput_4;
                    layer_0 = b_8;
                    break;
                }
                _S1263 = int(0);
                ended_0 = _S1265;
                spread_1 = _S1330;
                wavelength_2 = width_6;
                chain_throughput_0 = throughput_4;
                layer_0 = b_8;
                break;
            }
            if(replay_1)
            {
                uint _S1359 = (fcptMaxBounces());
                _S1262 = b_8 >= _S1359;
            }
            else
            {
                _S1262 = false;
            }
            if(_S1262)
            {
                _S1263 = int(0);
                ended_0 = _S1265;
                spread_1 = _S1330;
                wavelength_2 = width_6;
                chain_throughput_0 = throughput_4;
                layer_0 = b_8;
                break;
            }
            if(_S1331)
            {
                Reservoir candidate_3 = _S1299;
                uint _S1360 = extractBits_0(_S1299.path, 10U, 2U);
                bool _S1361 = _S1360 == 1U;
                if(_S1361)
                {
                    float3  _S1362 = safeDivide(_S1355, _S1264);
                    (&candidate_3)->radiance = _S1362;
                }
                else
                {
                    uint _S1363 = insertBits_0(0U, b_8 + 1U, 5U, 5U);
                    uint _S1364 = insertBits_0(_S1363, 2U, 10U, 2U);
                    (&candidate_3)->path = _S1364;
                }
                Reservoir _S1365 = withEnd(candidate_3, 0U, b_8, _S1355);
                offer(sel_7, _S1365, _S1355 * make_float3 (scale_3) / make_float3 (density_2));
                float _S1366 = survivalProbability(abs_0(throughput_4), density_2);
                uint _S1367 = stream(_S1294, b_8 + 128U);
                Random _S1368 = pcg(_S1367);
                bool _S1369 = _S1366 < (_S1368.value);
                if(_S1369)
                {
                    scatter_2 = true;
                }
                else
                {
                    uint _S1370 = (fcptMaxBounces());
                    scatter_2 = b_8 >= _S1370;
                }
                if(scatter_2)
                {
                    _S1263 = int(0);
                    ended_0 = _S1265;
                    spread_1 = _S1330;
                    wavelength_2 = width_6;
                    chain_throughput_0 = throughput_4;
                    layer_0 = b_8;
                    break;
                }
                float _S1371 = density_2 * _S1366;
                density_2 = _S1371;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S1372 = stream(_S1294, b_8);
            float3  _S1373 = samplePhase_0(g_in_0, (&ray_2)->unit_direction, _S1372, &phase_pdf_0);
            (&ray_2)->unit_direction = _S1373;
            NEEVertex _S1374 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_2)->origin, _S1264, (&ray_2)->origin);
            nee_vertex_0 = _S1374;
            Vertex _S1375 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_0 = _S1375;
            float _S1376 = (&prev_0)->pdf;
            FKRay _S1377 = ray_2;
            FKHit _S1378 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S1379 = (fcptTraverseInstanceBVH((_S1377), (true), (4.294967296e+09f), (false), (_S1378), (false)));
            hit_4 = _S1379;
            b_6 = b_8;
            throughput_2 = throughput_4;
            threshold_0 = _S1330;
            width_3 = width_6;
            sky_pdf_0 = _S1376;
        }
        if(_S1263 != int(1))
        {
            width_3 = wavelength_2;
            throughput_2 = chain_throughput_0;
            b_6 = layer_0;
            passes_0 = true;
            break;
        }
        ended_0 = _S1265;
        spread_1 = threshold_0;
        passes_0 = false;
        break;
    }
    if(passes_0)
    {
        return ended_0;
    }
    bool _S1380 = b_6 == 4294967295U;
    bool _S1381 = ((&hit_4)->instance_index) == 4294967295U;
    if(_S1381)
    {
        bool _S1382 = !(&nee_vertex_0)->none;
        float _S1383 = _slang_select(_S1382, sky_pdf_0,0.0f);
        float _S1384 = escapeWeight_0(_S1383, (&ray_2)->unit_direction);
        float3  _S1385 = environment_0((&ray_2)->unit_direction, b_6, (&prev_0)->lobe);
        float3  _S1386 = throughput_2 * _S1385;
        if(replay_1)
        {
            bool _S1387 = b_6 == _S1282;
            if(_S1387)
            {
                passes_0 = _S1269 == 3U;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                return Shift_x24init_0(_S1386 * make_float3 (_S1384) / make_float3 (r_8->jac), density_2 / r_8->jac);
            }
            if(_S1281)
            {
                passes_0 = _S1278;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                passes_0 = b_6 == _S1267;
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
                return Shift_x24init_0(_S1386 * make_float3 (_S1384), 1.0f);
            }
            return _S1265;
        }
        Reservoir candidate_4 = chain_0;
        uint _S1388 = extractBits_0((&chain_0)->path, 10U, 2U);
        bool _S1389 = _S1388 == 1U;
        if(_S1389)
        {
            uint _S1390 = extractBits_0((&chain_0)->path, 5U, 5U);
            bool _S1391 = _S1390 == b_6;
            float _S1392 = _slang_select(_S1391, 1.0f,_S1384);
            float3  _S1393 = safeDivide(_S1386 * make_float3 (_S1392), _S1264);
            (&candidate_4)->radiance = _S1393;
        }
        else
        {
            bool _S1394 = (&prev_0)->rough;
            if(_S1394)
            {
                uint _S1395 = insertBits_0(0U, b_6 + 1U, 5U, 5U);
                uint _S1396 = insertBits_0(_S1395, 3U, 10U, 2U);
                uint _S1397 = insertBits_0(_S1396, (&prev_0)->lobe, 15U, 3U);
                bool _S1398 = (&prev_0)->inside;
                uint _S1399 = _slang_select(_S1398, 1U,0U);
                uint _S1400 = insertBits_0(_S1397, _S1399, 22U, 1U);
                (&candidate_4)->path = _S1400;
                (&candidate_4)->jac = (&prev_0)->pdf;
                (&candidate_4)->dir = (&ray_2)->unit_direction;
            }
        }
        float3  _S1401 = _S1386 * make_float3 (_S1384);
        Reservoir _S1402 = withEnd(candidate_4, 3U, b_6, _S1401);
        offer(sel_7, _S1402, _S1401 * make_float3 (scale_3) / make_float3 (density_2));
        return _S1265;
    }
    float3  _S1403 = (&ray_2)->origin + make_float3 ((&hit_4)->distance) * (&ray_2)->unit_direction;
    (&ray_2)->origin = _S1403;
    bool _S1404 = (fcptVaryingUsed());
    if(_S1404)
    {
        passes_0 = filling_2 != 4294967295U;
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        bool _S1405 = !replay_1;
        if(_S1405)
        {
            float3  _S1406 = throughput_2 * glowed_0 / make_float3 (density_2);
            float3  _S1407 = sel_7->glow + _S1406;
            sel_7->glow = _S1407;
        }
        float3  _S1408 = throughput_2 * weight_1;
        throughput_2 = _S1408;
    }
    else
    {
        float3  _S1409 = flightWeight_0(scatter_in_0, extinction_in_0, (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f, (&hit_4)->distance, false);
        float3  _S1410 = throughput_2 * _S1409;
        throughput_2 = _S1410;
    }
    float _S1411 = width_3 + spread_1 * (&hit_4)->distance;
    uint _S1412 = b_6 + 1U;
    b_6 = _S1412;
    layer_0 = 0U;
    width_3 = _S1411;
    passes_0 = false;
    threshold_0 = 0.0f;
    turned_1 = false;
    is_inside_6 = false;
    wavelength_2 = 0.0f;
    chain_throughput_0 = _S1264;
    float3  reconnection_0 = _S1264;
    viewed_0 = _S1380;
    for(;;)
    {
        bool _S1413 = ((&hit_4)->is_point_light) == 1U;
        if(replay_1)
        {
            _S1260 = _S1269 == 1U;
        }
        else
        {
            _S1260 = false;
        }
        if(_S1260)
        {
            _S1261 = b_6 == _S1268;
        }
        else
        {
            _S1261 = false;
        }
        if(_S1261)
        {
            bool _S1414 = ((&hit_4)->instance_index) != (_S1283.instance_index);
            if(_S1414)
            {
                _S1262 = true;
            }
            else
            {
                _S1262 = ((&hit_4)->triangle_index) != (_S1283.triangle_index);
            }
        }
        else
        {
            _S1262 = false;
        }
        if(_S1262)
        {
            return _S1265;
        }
        FKMedium _S1415 = Medium_x24init_0(_S1264, _S1264, 0.0f);
        BSDFMaterial _S1416 = Material_x24init_0(_S1264, _S1264, 0.0f, 0.0f, 0.0f, 0.0f, _S1264, throughput_3, 1.0f, _S1264, _S1264, 0.5f, 0.0f, 0.0f, _S1264, 0.0f, _S1264, 0.0f);
        FKMedium _S1417 = _S1415;
        FKSurface _S1418 = Surface_x24init_0(_S1264, _S1264, 0.0f, &_S1416, false, 0U, 1.0f, false, &_S1417, 4294967295U, _S1264);
        bool _S1419 = !_S1413;
        bool is_inside_7;
        float geometry_density_0;
        float3  throughput_5;
        float3  front_n_0;
        FKSurface surface_13;
        if(_S1419)
        {
            uint _S1420 = stream(_S1294, b_6);
            uint _S1421 = arrivalLobe_0(b_6, (&prev_0)->lobe);
            FKSurface _S1422 = (fcptSurfaceAtPath((hit_4), ((&ray_2)->origin), (_S1420), (width_3), (layer_0), (b_6), (_S1421), ((&ray_2)->unit_direction)));
            bool _S1423 = !passes_0;
            FKSurface _S1424 = _S1422;
            FKSurface _S1425 = emitting_0(&_S1424, _S1423);
            uint _S1426 = stream(_S1294, b_6 + 256U);
            Random _S1427 = pcg(_S1426);
            FKSurface _S1428 = _S1425;
            FKSurface _S1429 = uncovered_0(&_S1428, _S1427.value);
            float _S1430 = facingSign(_S1429.material.transmission, _S1429.geometry_n, (&ray_2)->unit_direction);
            bool _S1431 = _S1430 < 0.0f;
            bool _S1432 = (_S1429.material.transmission) > 0.0f;
            if(_S1432)
            {
                bool _S1433 = arrivesBehind_0((&ray_2)->unit_direction, _S1429.geometry_n);
                scatter_2 = _S1433;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1434 = _S1429;
            FKSurface _S1435 = facingRay_0(&_S1434, (&ray_2)->unit_direction);
            if(passes_0)
            {
                bool _S1436 = arrivesBehind_0((&ray_2)->unit_direction, _S1435.geometry_n);
                is_inside_7 = _S1436;
            }
            else
            {
                is_inside_7 = scatter_2;
            }
            if(is_inside_7)
            {
                float3  _S1437 = beerLambert((&hit_4)->distance, _S1435.material.absorption);
                float3  _S1438 = throughput_2 * _S1437;
                throughput_5 = _S1438;
            }
            else
            {
                throughput_5 = throughput_2;
            }
            bool _S1439 = !_S1435.skip;
            float geometry_density_1 = (F32_abs((dot_0(_S1435.geometry_n, (&ray_2)->unit_direction)))) / ((&hit_4)->distance * (&hit_4)->distance);
            bool _S1440 = b_6 == _S1412;
            if(_S1440)
            {
                float _S1441 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1441;
            }
            else
            {
                geometry_density_0 = threshold_0;
            }
            float _S1442 = geometry_density_0;
            scatter_2 = _S1439;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S1442;
            surface_13 = _S1435;
            front_n_0 = _S1429.smooth_n;
            turned_1 = _S1431;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            surface_13 = _S1418;
            throughput_5 = throughput_2;
            front_n_0 = _S1264;
            is_inside_7 = is_inside_6;
        }
        bool _S1443;
        if(scatter_2)
        {
            _S1443 = (&prev_0)->rough;
        }
        else
        {
            _S1443 = false;
        }
        bool _S1444;
        if(_S1443)
        {
            _S1444 = ((&prev_0)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S1444 = false;
        }
        FKSurface _S1445 = surface_13;
        FKSurface _S1446 = surface_13;
        float _S1447 = dot_0(surface_13.smooth_n, - (&ray_2)->unit_direction);
        bool _S1448 = (fcptDispersionUsed());
        bool _S1449;
        if(_S1448)
        {
            _S1449 = wavelength_2 == 0.0f;
        }
        else
        {
            _S1449 = false;
        }
        bool _S1450;
        if(_S1449)
        {
            _S1450 = scatter_2;
        }
        else
        {
            _S1450 = false;
        }
        bool _S1451;
        if(_S1450)
        {
            bool _S1452 = dispersive(_S1445.material);
            _S1451 = _S1452;
        }
        else
        {
            _S1451 = false;
        }
        float3  throughput_6;
        if(_S1451)
        {
            uint _S1453 = stream(_S1294, 512U);
            Random _S1454 = pcg(_S1453);
            float2  _S1455 = sampleWavelength(_S1454.value);
            float _S1456 = _S1455.x;
            float3  _S1457 = wavelengthWeights(_S1456);
            float3  _S1458 = throughput_5 * (_S1457 / make_float3 (_S1455.y));
            wavelength_2 = _S1456;
            throughput_6 = _S1458;
        }
        else
        {
            throughput_6 = throughput_5;
        }
        BSDFMaterial refractive_0 = _S1445.material;
        float _S1459 = dispersedIor(_S1445.material.ior, _S1445.material.dispersion, wavelength_2);
        bool _S1460 = wavelength_2 > 0.0f;
        float _S1461 = _slang_select(_S1460, _S1459,_S1445.material.ior);
        (&refractive_0)->ior = _S1461;
        float2  _S1462 = vertexEta(refractive_0, _S1447);
        bool _S1463;
        if(scatter_2)
        {
            uint _S1464 = (fcptMaxBounces());
            _S1463 = b_6 <= _S1464;
        }
        else
        {
            _S1463 = false;
        }
        bool _S1465;
        if(_S1463)
        {
            bool _S1466 = neeDecision(_S1445.material, _S1447, _S1462.x, _S1462.y);
            _S1465 = _S1466;
        }
        else
        {
            _S1465 = false;
        }
        bool _S1467;
        if(passes_0)
        {
            _S1467 = true;
        }
        else
        {
            _S1467 = layer_0 != 0U;
        }
        bool nee_0;
        if(_S1467)
        {
            nee_0 = false;
        }
        else
        {
            nee_0 = _S1465;
        }
        bool _S1468 = (fcptHairUsed());
        bool _S1469;
        if(_S1468)
        {
            float3  _S1470 = surface_13.hair;
            _S1469 = (dot_0(_S1470, _S1470)) > 0.0f;
        }
        else
        {
            _S1469 = false;
        }
        bool _S1471;
        if(_S1469)
        {
            _S1471 = true;
        }
        else
        {
            BSDFMaterial _S1472 = _S1445.material;
            bool _S1473 = isTranslucent_0(&_S1472);
            _S1471 = _S1473;
        }
        bool _S1474;
        if(_S1471)
        {
            _S1474 = true;
        }
        else
        {
            bool _S1475 = (_S1445.material.transmission) > 0.0f;
            if(_S1475)
            {
                uint _S1476 = (fcptLayers((hit_4)));
                _S1474 = _S1476 == 1U;
            }
            else
            {
                _S1474 = false;
            }
        }
        float3  _S1477 = emitted_0(_S1445.material.emissive, (&ray_2)->unit_direction, front_n_0);
        float3  emission_0;
        if(_S1413)
        {
            float3  _S1478 = (fcptCalculatePointLightContrib(((&hit_4)->instance_index)));
            emission_0 = _S1478;
        }
        else
        {
            emission_0 = _S1477;
        }
        bool _S1479 = !replay_1;
        bool _S1480;
        if(_S1479)
        {
            _S1480 = true;
        }
        else
        {
            _S1480 = b_6 >= _S1282;
        }
        bool _S1481;
        if(_S1480)
        {
            float _S1482 = rgb_to_greyscale(emission_0);
            _S1481 = _S1482 > 0.0f;
        }
        else
        {
            _S1481 = false;
        }
        float3  emission_1;
        if(_S1481)
        {
            NEEVertex _S1483 = nee_vertex_0;
            FKHit _S1484 = hit_4;
            float _S1485 = emissionWeight_0(&_S1483, &_S1484, (&ray_2)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1485);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1486;
        if(replay_1)
        {
            _S1486 = _S1269 == 1U;
        }
        else
        {
            _S1486 = false;
        }
        bool _S1487;
        if(_S1486)
        {
            _S1487 = b_6 > _S1268;
        }
        else
        {
            _S1487 = false;
        }
        bool _S1488;
        if(_S1487)
        {
            _S1488 = b_6 == _S1267;
        }
        else
        {
            _S1488 = false;
        }
        bool _S1489;
        if(_S1488)
        {
            bool _S1490 = _S1270 == 1U;
            if(_S1490)
            {
                _S1489 = true;
            }
            else
            {
                _S1489 = _S1270 == 2U;
            }
        }
        else
        {
            _S1489 = false;
        }
        if(_S1489)
        {
            bool _S1491 = _S1413 != (_S1270 == 2U);
            if(_S1491)
            {
                return _S1265;
            }
            return Shift_x24init_0(throughput_6 * emission_1 / make_float3 (r_8->jac), density_2 / r_8->jac);
        }
        uint _S1492 = extractBits_0((&chain_0)->path, 10U, 2U);
        bool _S1493 = _S1492 == 1U;
        Reservoir here_0 = chain_0;
        uint _S1494 = insertBits_0(0U, b_6, 5U, 5U);
        uint _S1495 = insertBits_0(_S1494, 1U, 10U, 2U);
        uint _S1496 = insertBits_0(_S1495, (&prev_0)->lobe, 15U, 3U);
        bool _S1497 = (&prev_0)->inside;
        uint _S1498 = _slang_select(_S1497, 1U,0U);
        uint _S1499 = insertBits_0(_S1496, _S1498, 22U, 1U);
        (&here_0)->path = _S1499;
        uint _S1500 = (&here_0)->path;
        uint _S1501 = _slang_select(_S1460, 1U,0U);
        uint _S1502 = insertBits_0(_S1500, _S1501, 23U, 1U);
        (&here_0)->path = _S1502;
        float _S1503 = (&prev_0)->pdf * geometry_density_0;
        (&here_0)->jac = _S1503;
        fcptWithReservoirHit((&here_0), (&hit_4));
        bool _S1504;
        if(replay_1)
        {
            _S1504 = _S1269 == 1U;
        }
        else
        {
            _S1504 = false;
        }
        bool _S1505;
        if(_S1504)
        {
            _S1505 = b_6 == _S1268;
        }
        else
        {
            _S1505 = false;
        }
        bool _S1506 = b_6 == _S1282;
        bool _S1507;
        if(_S1506)
        {
            bool _S1508 = !scatter_2;
            if(_S1508)
            {
                _S1507 = true;
            }
            else
            {
                bool _S1509 = _S1269 != 1U;
                if(_S1509)
                {
                    _S1507 = _S1269 != 3U;
                }
                else
                {
                    _S1507 = false;
                }
            }
        }
        else
        {
            _S1507 = false;
        }
        bool _S1510;
        if(_S1507)
        {
            _S1510 = _S1269 == 2U;
        }
        else
        {
            _S1510 = false;
        }
        bool _S1511;
        if(_S1510)
        {
            _S1511 = !_S1444;
        }
        else
        {
            _S1511 = false;
        }
        bool _S1512;
        if(_S1511)
        {
            _S1512 = _S1270 != 4U;
        }
        else
        {
            _S1512 = false;
        }
        bool _S1513 = _S1268 == _S1267;
        bool _S1514;
        if(_S1513)
        {
            _S1514 = _S1270 == 0U;
        }
        else
        {
            _S1514 = false;
        }
        bool _S1515;
        if(_S1514)
        {
            _S1515 = ((&hit_4)->instance_index) == (_S1283.instance_index);
        }
        else
        {
            _S1515 = false;
        }
        bool _S1516;
        if(_S1515)
        {
            _S1516 = ((&hit_4)->triangle_index) == (_S1283.triangle_index);
        }
        else
        {
            _S1516 = false;
        }
        bool _S1517;
        if(_S1516)
        {
            _S1517 = _S1444;
        }
        else
        {
            _S1517 = false;
        }
        bool _S1518 = _slang_select(_S1505, _S1517,_S1512);
        bool _S1519;
        if(nee_0)
        {
            _S1519 = _slang_select(replay_1, _S1518,scatter_2);
        }
        else
        {
            _S1519 = false;
        }
        TreeSample _S1520 = TreeSample_x24init_0(_S1264, _S1264, 0.0f, 0U);
        uint2  _S1521 = make_uint2 (0U);
        float2  _S1522 = make_float2 (0.0f);
        FKHit _S1523 = Hit_x24init_0(_S1522, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1524 = _S1523;
        ShadowContext _S1525 = ShadowContext_x24init_0(_S1264, _S1264, _S1521, _S1264, 0U, 0U, false, 0.0f, 0.0f, &_S1524, false);
        bool _S1526;
        if(nee_0)
        {
            _S1526 = _S1480;
        }
        else
        {
            _S1526 = false;
        }
        ShadowContext context_5;
        if(_S1526)
        {
            uint _S1527 = arrivalLobe_0(b_6, (&prev_0)->lobe);
            FKMedium _S1528 = (fcptOutsideMedium((hit_4)));
            FKSurface _S1529 = surface_13;
            FKHit _S1530 = hit_4;
            FKMedium _S1531 = _S1528;
            ShadowContext _S1532 = shadowContext_0(&_S1529, turned_1, extinction_in_0, filling_2, (&ray_2)->unit_direction, b_6, _S1527, (&hit_4)->distance, width_3, &_S1530, _S1469, &_S1531);
            context_5 = _S1532;
        }
        else
        {
            context_5 = _S1525;
        }
        float3  throughput_7;
        float3  lit_0;
        if(_S1519)
        {
            float3  _S1533 = (&ray_2)->origin;
            if(_S1469)
            {
                throughput_7 = _S1264;
            }
            else
            {
                throughput_7 = _S1446.smooth_n;
            }
            FKSurface _S1534 = surface_13;
            uint _S1535 = stream(_S1294, b_6 + 64U);
            ShadowContext _S1536 = context_5;
            TreeSample _S1537 = sampleLightTree_0(_S1533, throughput_7, surface_13.geometry_n, surface_13.geometry_offset, _S1474, _S1535, &_S1536);
            bool _S1538 = any_1((_S1537.radiance) != _S1264);
            if(_S1538)
            {
                if(_S1469)
                {
                    uint _S1539 = (fcptMaxBounces());
                    bool _S1540 = b_6 < _S1539;
                    FKSurface _S1541 = surface_13;
                    TreeSample _S1542 = _S1537;
                    float3  _S1543 = hairLight_0(&_S1541, (&ray_2)->unit_direction, &_S1542, _S1540);
                    lit_0 = _S1543;
                }
                else
                {
                    float _S1544 = _S1462.x;
                    float _S1545 = _S1462.y;
                    uint _S1546 = (fcptMaxBounces());
                    bool _S1547 = b_6 < _S1546;
                    TreeSample _S1548 = _S1537;
                    BSDFMaterial _S1549 = _S1445.material;
                    float3  _S1550 = lightBSDF_0((&ray_2)->unit_direction, &_S1548, _S1446.smooth_n, _S1534.geometry_n, &_S1549, _S1544, _S1545, _S1547, surface_13.random_state);
                    lit_0 = _S1550;
                }
            }
            else
            {
                lit_0 = _S1264;
            }
            light_3 = _S1537;
        }
        else
        {
            light_3 = _S1520;
            lit_0 = _S1264;
        }
        bool _S1551;
        bool viewed_1;
        bool refracted_4;
        bool wrong_side_0;
        bool _S1552;
        float density_4;
        if(_S1505)
        {
            bool _S1553 = !_S1444;
            if(_S1553)
            {
                return _S1265;
            }
            uint _S1554 = extractBits_0(_S1266, 23U, 1U);
            bool _S1555 = _S1460 != (_S1554 == 1U);
            if(_S1555)
            {
                return _S1265;
            }
            float3  throughput_8 = throughput_6 * make_float3 (geometry_density_0);
            float density_5 = density_2 * geometry_density_0;
            if(_S1513)
            {
                _S1551 = _S1270 == 1U;
            }
            else
            {
                _S1551 = false;
            }
            if(_S1551)
            {
                return Shift_x24init_0(throughput_8 * emission_1 / make_float3 (r_8->jac), density_5 / r_8->jac);
            }
            if(_S1513)
            {
                viewed_1 = _S1270 == 0U;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                bool _S1556 = !nee_0;
                if(_S1556)
                {
                    passes_0 = true;
                }
                else
                {
                    float _S1557 = rgb_to_greyscale(light_3.radiance);
                    passes_0 = !(_S1557 > 0.0f);
                }
                if(passes_0)
                {
                    return _S1265;
                }
                return Shift_x24init_0(throughput_8 * lit_0 / make_float3 (r_8->jac), density_5 / r_8->jac);
            }
            if(_S1513)
            {
                refracted_4 = _S1270 == 4U;
            }
            else
            {
                refracted_4 = false;
            }
            if(refracted_4)
            {
                bool _S1558 = !nee_0;
                if(_S1558)
                {
                    return _S1265;
                }
                bool _S1559 = (fcptWorldReadsPath());
                if(_S1559)
                {
                    float _S1560 = environmentPdf_0(r_8->dir);
                    uint _S1561 = b_6 + 1U;
                    FKSurface _S1562 = surface_13;
                    float3  _S1563 = skyColor_0((&ray_2)->unit_direction, r_8->dir, &_S1562, _S1462, is_inside_7, _S1560, surface_13.random_state, _S1561);
                    return Shift_x24init_0(throughput_8 * (_S1563 * r_8->radiance) / make_float3 (r_8->jac), density_5 / r_8->jac);
                }
                float _S1564 = environmentPdf_0(r_8->dir);
                float3  _S1565 = skyBSDF((&ray_2)->unit_direction, r_8->dir, surface_13, _S1462, is_inside_7, _S1564, surface_13.random_state);
                return Shift_x24init_0(throughput_8 * _S1565 * r_8->radiance / make_float3 (r_8->jac), density_5 / r_8->jac);
            }
            uint _S1566 = extractBits_0(_S1266, 21U, 1U);
            bool _S1567 = nee_0 != (_S1566 == 1U);
            if(_S1567)
            {
                return _S1265;
            }
            throughput_7 = throughput_8;
            density_4 = density_5;
        }
        else
        {
            if(replay_1)
            {
                _S1551 = _S1506;
            }
            else
            {
                _S1551 = false;
            }
            if(_S1551)
            {
                bool _S1568 = !scatter_2;
                if(_S1568)
                {
                    viewed_1 = true;
                }
                else
                {
                    bool _S1569 = _S1269 != 1U;
                    if(_S1569)
                    {
                        viewed_1 = _S1269 != 3U;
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
                bool _S1570 = _S1269 == 2U;
                if(_S1570)
                {
                    passes_0 = nee_0;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1444;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1270 == 4U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    if(_S1469)
                    {
                        return _S1265;
                    }
                    uint _S1571 = stream(_S1294, b_6 + 448U);
                    FKRay _S1572 = ray_2;
                    FKSurface _S1573 = surface_13;
                    ShadowContext _S1574 = context_5;
                    SkySample _S1575 = sampleSky_0(&_S1572, &_S1573, _S1462, is_inside_7, _S1571, surface_13.random_state, &_S1574);
                    return Shift_x24init_0(throughput_6 * _S1575.color, 1.0f);
                }
                if(_S1570)
                {
                    passes_0 = nee_0;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1444;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float _S1576 = rgb_to_greyscale(light_3.radiance);
                    bool _S1577 = !(_S1576 > 0.0f);
                    if(_S1577)
                    {
                        return _S1265;
                    }
                    return Shift_x24init_0(throughput_6 * lit_0, 1.0f);
                }
                if(_S1281)
                {
                    passes_0 = _S1270 == 2U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1413;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    return Shift_x24init_0(throughput_6 * emission_1, 1.0f);
                }
                if(_S1281)
                {
                    passes_0 = _S1270 == 1U;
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
                    passes_0 = !_S1444;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    return Shift_x24init_0(throughput_6 * emission_1, 1.0f);
                }
                return _S1265;
            }
            else
            {
                if(_S1479)
                {
                    refracted_4 = scatter_2;
                }
                else
                {
                    refracted_4 = false;
                }
                if(refracted_4)
                {
                    bool _S1578 = b_6 > 0U;
                    if(_S1578)
                    {
                        Reservoir candidate_5 = chain_0;
                        if(_S1493)
                        {
                            float3  _S1579 = safeDivide(throughput_6 * emission_1, chain_throughput_0);
                            (&candidate_5)->radiance = _S1579;
                        }
                        else
                        {
                            if(_S1444)
                            {
                                candidate_5 = here_0;
                            }
                        }
                        float3  _S1580 = throughput_6 * emission_1;
                        Reservoir _S1581 = withEnd(candidate_5, 1U, b_6, _S1580);
                        offer(sel_7, _S1581, _S1580 * make_float3 (scale_3) / make_float3 (density_2));
                    }
                    else
                    {
                        float3  _S1582 = throughput_6 * emission_1;
                        float3  _S1583 = sel_7->glow + _S1582;
                        sel_7->glow = _S1583;
                    }
                    if(nee_0)
                    {
                        float3  _S1584 = throughput_6 * lit_0;
                        Reservoir candidate_6 = chain_0;
                        if(_S1493)
                        {
                            float3  _S1585 = safeDivide(_S1584, chain_throughput_0);
                            (&candidate_6)->radiance = _S1585;
                        }
                        else
                        {
                            if(_S1444)
                            {
                                candidate_6 = here_0;
                                uint _S1586 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S1586;
                                (&candidate_6)->dir = light_3.dir;
                                (&candidate_6)->radiance = light_3.radiance;
                            }
                            else
                            {
                                uint _S1587 = insertBits_0(0U, b_6 + 1U, 5U, 5U);
                                uint _S1588 = insertBits_0(_S1587, 2U, 10U, 2U);
                                (&candidate_6)->path = _S1588;
                            }
                        }
                        Reservoir _S1589 = withEnd(candidate_6, 0U, b_6, _S1584);
                        offer(sel_7, _S1589, _S1584 * make_float3 (scale_3) / make_float3 (density_2));
                    }
                    if(nee_0)
                    {
                        if(_S1469)
                        {
                            wrong_side_0 = false;
                        }
                        else
                        {
                            bool _S1590 = environmentMapped_0();
                            wrong_side_0 = _S1590;
                        }
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        uint _S1591 = (fcptMaxBounces());
                        _S1552 = b_6 < _S1591;
                    }
                    else
                    {
                        _S1552 = false;
                    }
                    if(_S1552)
                    {
                        uint _S1592 = stream(_S1294, b_6 + 448U);
                        FKRay _S1593 = ray_2;
                        FKSurface _S1594 = surface_13;
                        ShadowContext _S1595 = context_5;
                        SkySample _S1596 = sampleSky_0(&_S1593, &_S1594, _S1462, is_inside_7, _S1592, surface_13.random_state, &_S1595);
                        float3  _S1597 = throughput_6 * _S1596.color;
                        Reservoir candidate_7 = chain_0;
                        if(_S1493)
                        {
                            float3  _S1598 = safeDivide(_S1597, chain_throughput_0);
                            (&candidate_7)->radiance = _S1598;
                        }
                        else
                        {
                            if(_S1444)
                            {
                                candidate_7 = here_0;
                                uint _S1599 = insertBits_0((&candidate_7)->path, 1U, 21U, 1U);
                                (&candidate_7)->path = _S1599;
                                (&candidate_7)->dir = _S1596.dir;
                                (&candidate_7)->radiance = _S1596.radiance;
                            }
                            else
                            {
                                uint _S1600 = insertBits_0(0U, b_6 + 1U, 5U, 5U);
                                uint _S1601 = insertBits_0(_S1600, 2U, 10U, 2U);
                                (&candidate_7)->path = _S1601;
                            }
                        }
                        Reservoir _S1602 = withEnd(candidate_7, 4U, b_6, _S1597);
                        offer(sel_7, _S1602, _S1597 * make_float3 (scale_3) / make_float3 (density_2));
                    }
                }
            }
            throughput_7 = throughput_6;
            density_4 = density_2;
        }
        if(scatter_2)
        {
            uint _S1603 = (fcptMaxBounces());
            _S1551 = b_6 <= _S1603;
        }
        else
        {
            _S1551 = false;
        }
        bool _S1604;
        bool _S1605;
        bool _S1606;
        bool _S1607;
        bool straight_0;
        bool _S1608;
        bool _S1609;
        bool _S1610;
        bool _S1611;
        bool _S1612;
        bool _S1613;
        bool _S1614;
        bool _S1615;
        bool _S1616;
        bool _S1617;
        bool _S1618;
        bool _S1619;
        bool _S1620;
        bool _S1621;
        bool _S1622;
        bool _S1623;
        bool _S1624;
        float density_6;
        float sky_pdf_2;
        float spread_4;
        uint b_9;
        float3  throughput_9;
        float3  throughput_10;
        float3  throughput_11;
        if(_S1551)
        {
            if(replay_1)
            {
                viewed_1 = _S1506;
            }
            else
            {
                viewed_1 = false;
            }
            uint _S1625 = extractBits_0(_S1266, 15U, 3U);
            uint _S1626 = extractBits_0(_S1266, 18U, 3U);
            uint _S1627 = _slang_select(_S1505, _S1626,_S1625);
            float3  _S1628 = r_8->dir;
            bool refracted_5 = _S1627 == 1U;
            SampleBSDF _S1629 = SampleBSDF_x24init_0(_S1264, _S1264, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_5 = _S1629;
            float3  reconnection_1;
            if(viewed_1)
            {
                uint _S1630 = extractBits_0(_S1266, 22U, 1U);
                bool _S1631 = is_inside_7 != (_S1630 == 1U);
                if(_S1631)
                {
                    return _S1265;
                }
                bool _S1632 = _S1269 == 1U;
                if(_S1632)
                {
                    float3  _S1633 = (fcptHitPosition((_S1283)));
                    throughput_9 = _S1633;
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
                    BSDFMaterial _S1634 = _S1445.material;
                    bool _S1635 = isTranslucent_0(&_S1634);
                    if(_S1635)
                    {
                        refracted_4 = _S1627 == 0U;
                    }
                    else
                    {
                        refracted_4 = false;
                    }
                    if(refracted_4)
                    {
                        float3  _S1636 = throughput_9 - (&ray_2)->origin;
                        float3  _S1637 = _slang_select(_S1632, _S1636,_S1628);
                        wrong_side_0 = (dot_0(_S1446.smooth_n, _S1637) * _S1447) < 0.0f;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    refracted_4 = wrong_side_0;
                }
                if(_S1632)
                {
                    float3  _S1638 = (&ray_2)->origin;
                    FKSurface _S1639 = surface_13;
                    float3  _S1640 = - _S1446.smooth_n;
                    bool _S1641 = is_inside_7 != refracted_4;
                    float3  _S1642 = _slang_select(_S1641, _S1640,_S1446.smooth_n);
                    float3  _S1643 = throughput_9 - (_S1638 + make_float3 (_S1639.geometry_offset) * _S1642);
                    float3  _S1644 = ((((_S1643)) * make_float3(rnorm3df(((_S1643)).x, ((_S1643)).y, ((_S1643)).z))));
                    reconnection_1 = _S1644;
                }
                else
                {
                    reconnection_1 = _S1628;
                }
                if(_S1469)
                {
                    wrong_side_0 = false;
                }
                else
                {
                    bool _S1645 = wrongSide_0(is_inside_7, refracted_4, reconnection_1, surface_13.geometry_n);
                    wrong_side_0 = _S1645;
                }
                if(wrong_side_0)
                {
                    return _S1265;
                }
                float3  _S1646 = throughput_9;
                throughput_9 = reconnection_1;
                b_9 = _S1627;
                wrong_side_0 = false;
                reconnection_1 = _S1646;
            }
            else
            {
                bool _S1647 = !_S1505;
                if(_S1647)
                {
                    SampleBSDF bsdf_sampled_0;
                    SampleBSDF _S1648;
                    if(_S1469)
                    {
                        SampleBSDF _S1649 = (fcptSampleHair((surface_13.hair), (_S1445.material.albedo), (_S1445.material.specular_tint), ((&ray_2)->unit_direction), (surface_13.random_state)));
                        _S1648 = _S1649;
                    }
                    else
                    {
                        SampleBSDF _S1650 = sampleBSDF((&ray_2)->unit_direction, _S1446.smooth_n, _S1445.material, _S1462.x, _S1462.y, surface_13.random_state, _S1522);
                        _S1648 = _S1650;
                    }
                    bsdf_sampled_0 = _S1648;
                    if(_S1469)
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
                            return _S1265;
                        }
                        break;
                    }
                    if(_S1469)
                    {
                        wrong_side_0 = false;
                    }
                    else
                    {
                        bool _S1651 = wrongSide_0(is_inside_7, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, surface_13.geometry_n);
                        wrong_side_0 = _S1651;
                    }
                    if(wrong_side_0)
                    {
                        _S1552 = (_S1445.material.transmission) > 0.0f;
                    }
                    else
                    {
                        _S1552 = false;
                    }
                    if(_S1552)
                    {
                        SampleBSDF _S1652 = sampleBSDF((&bsdf_sampled_0)->unit_direction, surface_13.geometry_n, _S1445.material, _S1462.x, _S1462.y, (&bsdf_sampled_0)->random_state, _S1522);
                        (&bsdf_sampled_0)->unit_direction = _S1652.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S1652.refracted;
                        (&bsdf_sampled_0)->throughput = _S1652.throughput;
                        (&bsdf_sampled_0)->lobe = _S1652.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S1653 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, surface_13.geometry_n)) * surface_13.geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S1653;
                        }
                    }
                    uint _S1654 = (&bsdf_sampled_0)->lobe;
                    float3  _S1655 = (&bsdf_sampled_0)->unit_direction;
                    bool _S1656 = (&bsdf_sampled_0)->refracted;
                    lobe_5 = bsdf_sampled_0;
                    float _S1657 = (&bsdf_sampled_0)->pdf;
                    float _S1658 = _slang_select(wrong_side_0, 0.0f,_S1657);
                    (&lobe_5)->pdf = _S1658;
                    throughput_9 = _S1655;
                    b_9 = _S1654;
                    refracted_4 = _S1656;
                }
                else
                {
                    throughput_9 = _S1628;
                    b_9 = _S1627;
                    wrong_side_0 = false;
                    refracted_4 = refracted_5;
                }
                reconnection_1 = reconnection_0;
            }
            if(viewed_1)
            {
                _S1552 = true;
            }
            else
            {
                _S1552 = _S1505;
            }
            float3  chain_throughput_1;
            if(_S1552)
            {
                if(_S1469)
                {
                    SampleBSDF _S1659 = (fcptConnectHair((surface_13.hair), (_S1445.material.albedo), (_S1445.material.specular_tint), ((&ray_2)->unit_direction), (throughput_9)));
                    lobe_5 = _S1659;
                }
                else
                {
                    float3  _S1660 = (&ray_2)->unit_direction;
                    float3  _S1661 = negate_0(_S1660);
                    float _S1662 = sign_0(_S1447);
                    float3  _S1663 = _S1446.smooth_n * make_float3 (_S1662);
                    float _S1664 = dot_0(_S1663, throughput_9);
                    float _S1665 = _S1445.material.roughness;
                    float _S1666 = _S1665 * _S1665;
                    AnisotropicFrame _S1667 = anisotropicFrame(_S1445.material, _S1663);
                    SheenProfile _S1668 = sheenProfile(_S1661, _S1663, _S1445.material);
                    float3  _S1669 = reflectedHalf(_S1660, throughput_9);
                    bool _S1670 = b_9 == 1U;
                    if(_S1670)
                    {
                        float3  _S1671 = refractedHalf(_S1660, throughput_9, _S1446.smooth_n, _S1462.x, _S1462.y);
                        throughput_10 = _S1671;
                    }
                    else
                    {
                        throughput_10 = _S1669;
                    }
                    bool _S1672 = b_9 == 0U;
                    if(_S1672)
                    {
                        _S1604 = true;
                    }
                    else
                    {
                        _S1604 = b_9 == 6U;
                    }
                    if(_S1604)
                    {
                        float3  _S1673 = sampledHalf(_S1661, _S1663, _S1666, _S1667, surface_13.random_state);
                        throughput_11 = _S1673;
                    }
                    else
                    {
                        throughput_11 = throughput_10;
                    }
                    float _S1674 = _S1462.x;
                    float _S1675 = _S1462.y;
                    Weights _S1676 = lobeWeights(_S1660, _S1661, _S1663, throughput_11, _S1667, _S1668, _S1445.material, _S1674, _S1675);
                    float _S1677 = (F32_abs((_S1447)));
                    float _S1678 = vndfPDF(_S1661, throughput_11, _S1663, _S1677, _S1666, _S1667, _S1676.v_dot_h);
                    switch(b_9)
                    {
                    case 0U:
                        {
                            float _S1679 = diffusePDF(_S1664, _S1677, _S1445.material, _S1676);
                            float3  _S1680 = diffuseBSDF(throughput_9, _S1663, _S1445.material, _S1676);
                            density_6 = _S1679;
                            chain_throughput_1 = _S1680;
                            break;
                        }
                    case 1U:
                        {
                            float _S1681 = refractPDF(dot_0(throughput_9, throughput_11), _S1678, _S1676, _S1674, _S1675);
                            float3  _S1682 = refractBSDF(throughput_9, _S1663, _S1666, _S1667, _S1445.material, _S1676);
                            density_6 = _S1681;
                            chain_throughput_1 = _S1682;
                            break;
                        }
                    case 4U:
                        {
                            float _S1683 = sheenVelvetPDF(_S1664, _S1677, _S1676);
                            float3  _S1684 = sheenVelvetBSDF(throughput_9, _S1661, _S1663, _S1445.material, _S1676);
                            density_6 = _S1683;
                            chain_throughput_1 = _S1684;
                            break;
                        }
                    case 6U:
                        {
                            ToonProfile _S1685 = toonProfile(_S1661, _S1663, _S1445.material);
                            float _S1686 = toonPDF(throughput_9, _S1663, _S1685, _S1676);
                            float3  _S1687 = toonBSDF(throughput_9, _S1663, _S1685, _S1676);
                            density_6 = _S1686;
                            chain_throughput_1 = _S1687;
                            break;
                        }
                    default:
                        {
                            float _S1688 = reflectPDF(_S1678, _S1676);
                            float3  _S1689 = reflectBSDF(throughput_9, _S1663, _S1666, _S1667, _S1676);
                            density_6 = _S1688;
                            chain_throughput_1 = _S1689;
                            break;
                        }
                    }
                    bool _S1690 = density_6 > 0.0f;
                    if(_S1690)
                    {
                        SampleBSDF _S1691 = SampleBSDF_x24init_0(throughput_9, chain_throughput_1, surface_13.random_state, _S1670, b_9, density_6);
                        lobe_5 = _S1691;
                    }
                }
            }
            bool _S1692 = b_9 == 0U;
            if(_S1692)
            {
                _S1604 = true;
            }
            else
            {
                _S1604 = b_9 == 4U;
            }
            if(_S1604)
            {
                _S1605 = true;
            }
            else
            {
                _S1605 = b_9 == 6U;
            }
            if(_S1469)
            {
                _S1606 = false;
            }
            else
            {
                bool _S1693 = !_S1605;
                if(_S1693)
                {
                    bool _S1694 = (_S1445.material.roughness) == 0.0f;
                    if(_S1694)
                    {
                        _S1606 = true;
                    }
                    else
                    {
                        bool _S1695 = b_9 == 1U;
                        if(_S1695)
                        {
                            _S1606 = (_S1462.x) == (_S1462.y);
                        }
                        else
                        {
                            _S1606 = false;
                        }
                    }
                }
                else
                {
                    _S1606 = false;
                }
            }
            bool _S1696 = !_S1469;
            if(_S1696)
            {
                _S1607 = b_9 == 1U;
            }
            else
            {
                _S1607 = false;
            }
            if(_S1607)
            {
                straight_0 = (_S1445.material.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_0)
            {
                _S1608 = _S1696;
            }
            else
            {
                _S1608 = false;
            }
            if(_S1608)
            {
                _S1609 = b_9 == 1U;
            }
            else
            {
                _S1609 = false;
            }
            if(_S1609)
            {
                _S1610 = (_S1462.x) == (_S1462.y);
            }
            else
            {
                _S1610 = false;
            }
            BSDFMaterial _S1697 = _S1445.material;
            bool _S1698 = isTranslucent_0(&_S1697);
            if(_S1698)
            {
                _S1611 = _S1692;
            }
            else
            {
                _S1611 = false;
            }
            if(_S1611)
            {
                _S1612 = (dot_0(throughput_9, surface_13.geometry_n)) < 0.0f;
            }
            else
            {
                _S1612 = false;
            }
            if(nee_0)
            {
                _S1613 = !_S1606;
            }
            else
            {
                _S1613 = false;
            }
            if(_S1613)
            {
                _S1614 = !wrong_side_0;
            }
            else
            {
                _S1614 = false;
            }
            if(_S1614)
            {
                float _S1699 = (&lobe_5)->pdf;
                float3  _S1700 = (&ray_2)->origin;
                float3  _S1701 = _slang_select(_S1474, _S1264,_S1446.smooth_n);
                float3  _S1702 = (&ray_2)->origin;
                FKSurface _S1703 = surface_13;
                float3  _S1704 = - _S1446.smooth_n;
                float3  _S1705 = _slang_select(_S1612, _S1704,_S1446.smooth_n);
                NEEVertex _S1706 = NEEVertex_x24init_0(false, _S1699, _S1700, _S1701, _S1702 + make_float3 (_S1703.geometry_offset) * _S1705);
                nee_vertex_0 = _S1706;
            }
            else
            {
                if(_S1469)
                {
                    _S1615 = true;
                }
                else
                {
                    bool _S1707 = b_9 != 1U;
                    if(_S1707)
                    {
                        _S1615 = true;
                    }
                    else
                    {
                        _S1615 = (_S1462.x) != (_S1462.y);
                    }
                }
                if(_S1615)
                {
                    (&nee_vertex_0)->none = true;
                }
            }
            bool _S1708 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1708)
            {
                if(_S1605)
                {
                    _S1615 = true;
                }
                else
                {
                    _S1615 = ((&lobe_5)->pdf * (&prev_0)->cos / ((&hit_4)->distance * (&hit_4)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S1615 = false;
            }
            bool _S1709 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1709)
            {
                if(_S1605)
                {
                    _S1616 = true;
                }
                else
                {
                    _S1616 = (_S1445.material.roughness) >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1616 = false;
            }
            if(_S1505)
            {
                bool _S1710 = !_S1615;
                if(_S1710)
                {
                    return _S1265;
                }
                bool _S1711 = _S1270 != 1U;
                if(_S1711)
                {
                    _S1617 = _S1270 != 2U;
                }
                else
                {
                    _S1617 = false;
                }
                if(_S1617)
                {
                    if(_S1513)
                    {
                        passes_0 = _S1278;
                    }
                    else
                    {
                        passes_0 = false;
                    }
                    if(passes_0)
                    {
                        float _S1712 = (&lobe_5)->pdf;
                        float _S1713 = _slang_select(nee_0, _S1712,0.0f);
                        float _S1714 = escapeWeight_0(_S1713, _S1628);
                        density_6 = _S1714;
                    }
                    else
                    {
                        density_6 = 1.0f;
                    }
                    return Shift_x24init_0(throughput_7 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf)) * r_8->radiance * make_float3 (density_6) / make_float3 (r_8->jac), density_4 * (&lobe_5)->pdf / r_8->jac);
                }
                float3  _S1715 = throughput_7 * make_float3 ((&lobe_5)->pdf);
                float _S1716 = density_4 * (&lobe_5)->pdf;
                throughput_10 = _S1715;
                density_6 = _S1716;
            }
            else
            {
                throughput_10 = throughput_7;
                density_6 = density_4;
            }
            uint _S1717 = (fcptLayers((hit_4)));
            bool _S1718 = _S1717 > 1U;
            if(_S1718)
            {
                _S1617 = (b_9 == 1U) != passes_0;
            }
            else
            {
                _S1617 = false;
            }
            if(viewed_1)
            {
                _S1618 = _S1617;
            }
            else
            {
                _S1618 = false;
            }
            if(_S1618)
            {
                return _S1265;
            }
            if(replay_1)
            {
                _S1619 = b_6 <= _S1282;
            }
            else
            {
                _S1619 = false;
            }
            if(_S1619)
            {
                _S1620 = _S1444;
            }
            else
            {
                _S1620 = false;
            }
            if(_S1620)
            {
                _S1621 = _S1615;
            }
            else
            {
                _S1621 = false;
            }
            if(_S1621)
            {
                _S1622 = true;
            }
            else
            {
                if(viewed_1)
                {
                    _S1622 = !_S1616;
                }
                else
                {
                    _S1622 = false;
                }
            }
            if(_S1622)
            {
                return _S1265;
            }
            if(viewed_1)
            {
                float3  _S1719 = throughput_10 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf));
                float _S1720 = (&lobe_5)->pdf;
                throughput_11 = _S1719;
                sky_pdf_2 = _S1720;
            }
            else
            {
                float3  _S1721 = throughput_10 * max_0((&lobe_5)->throughput, _S1264);
                throughput_11 = _S1721;
                sky_pdf_2 = density_6;
            }
            if(_S1479)
            {
                _S1623 = !_S1493;
            }
            else
            {
                _S1623 = false;
            }
            if(_S1623)
            {
                _S1624 = _S1444;
            }
            else
            {
                _S1624 = false;
            }
            bool _S1722;
            if(_S1624)
            {
                _S1722 = _S1615;
            }
            else
            {
                _S1722 = false;
            }
            if(_S1722)
            {
                chain_0 = here_0;
                uint _S1723 = insertBits_0((&chain_0)->path, b_9, 18U, 3U);
                uint _S1724 = _slang_select(nee_0, 1U,0U);
                uint _S1725 = insertBits_0(_S1723, _S1724, 21U, 1U);
                (&chain_0)->path = _S1725;
                float _S1726 = (&chain_0)->jac * (&lobe_5)->pdf;
                (&chain_0)->jac = _S1726;
                (&chain_0)->dir = throughput_9;
                chain_throughput_1 = throughput_11;
            }
            else
            {
                chain_throughput_1 = chain_throughput_0;
            }
            FKSurface _S1727 = surface_13;
            Vertex _S1728 = Vertex_x24init_0(_S1616, b_9, (&lobe_5)->pdf, (F32_abs((dot_0(surface_13.geometry_n, throughput_9)))), is_inside_7);
            prev_0 = _S1728;
            float _S1729 = (&lobe_5)->pdf;
            bool _S1730 = b_9 == 1U;
            bool _S1731;
            if(_S1730)
            {
                _S1731 = (_S1462.x) == (_S1462.y);
            }
            else
            {
                _S1731 = false;
            }
            float sky_pdf_3 = _slang_select(_S1731, sky_pdf_0,_S1729);
            float _S1732 = _slang_select(_S1469, 0.0f,sky_pdf_3);
            float _S1733 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_5)->pdf))))), (3.14159274101257324f)));
            bool _S1734 = !_S1606;
            float _S1735 = _slang_select(_S1734, _S1733,0.0f);
            float _S1736 = spread_1 + _S1735;
            bool _S1737;
            if(refracted_4)
            {
                _S1737 = !_S1612;
            }
            else
            {
                _S1737 = false;
            }
            bool is_inside_8;
            if(_S1737)
            {
                bool _S1738 = !is_inside_7;
                is_inside_8 = _S1738;
            }
            else
            {
                is_inside_8 = is_inside_7;
            }
            FKSurface _S1739 = surface_13;
            bool _S1740 = boundsVolume_0(&_S1739);
            bool _S1741;
            if(_S1740)
            {
                _S1741 = !_S1617;
            }
            else
            {
                _S1741 = false;
            }
            if(_S1741)
            {
                FKSurface faced_2 = surface_13;
                float3  _S1742 = - _S1727.geometry_n;
                float3  _S1743 = _slang_select(turned_1, _S1742,_S1727.geometry_n);
                (&faced_2)->geometry_n = _S1743;
                FKMedium _S1744 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S1745 = (fcptOutsideMedium((hit_4)));
                FKSurface _S1746 = faced_2;
                FKMedium _S1747 = _S1744;
                FKMedium _S1748 = _S1745;
                MediumSides _S1749 = mediumSides_0(&_S1746, &_S1747, filling_2, (&ray_2)->unit_direction, &_S1748);
                bool _S1750 = ((dot_0(throughput_9, _S1727.geometry_n)) > 0.0f) == ((dot_0(_S1727.geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S1751 = _slang_select(_S1750, _S1749.front.scatter,_S1749.behind.scatter);
                scatter_in_0 = _S1751;
                float3  _S1752 = _slang_select(_S1750, _S1749.front.extinction,_S1749.behind.extinction);
                extinction_in_0 = _S1752;
                float _S1753 = _slang_select(_S1750, _S1749.front.g,_S1749.behind.g);
                g_in_0 = _S1753;
                uint _S1754 = _S1749.fillings.x;
                uint _S1755 = _S1749.fillings.y;
                uint _S1756 = _slang_select(_S1750, _S1755,_S1754);
                bool _S1757 = (fcptVaryingUsed());
                uint _S1758 = _slang_select(_S1757, _S1756,4294967295U);
                filling_2 = _S1758;
            }
            (&ray_2)->unit_direction = throughput_9;
            bool _S1759 = !_S1617;
            if(_S1759)
            {
                FKSurface _S1760 = surface_13;
                float _S1761 = _slang_select(straight_0, 0.0f,_S1760.geometry_offset);
                float3  _S1762 = - _S1446.smooth_n;
                bool _S1763 = is_inside_8 != _S1612;
                float3  _S1764 = _slang_select(_S1763, _S1762,_S1446.smooth_n);
                float3  _S1765 = (&ray_2)->origin + make_float3 (_S1761) * _S1764;
                (&ray_2)->origin = _S1765;
            }
            throughput_10 = throughput_11;
            chain_throughput_0 = chain_throughput_1;
            density_6 = sky_pdf_2;
            passes_0 = _S1617;
            viewed_1 = _S1610;
            sky_pdf_2 = _S1732;
            spread_4 = _S1736;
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
        uint _S1766 = (fcptMaxBounces());
        bool _S1767 = b_6 >= _S1766;
        if(_S1767)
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
                uint _S1768 = (fcptMaxBounces());
                wrong_side_0 = b_6 > _S1768;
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
            return _S1265;
        }
        float density_7;
        if(_S1479)
        {
            if(_S1413)
            {
                float3  _S1769 = throughput_10 * emission_1;
                Reservoir candidate_8 = chain_0;
                uint _S1770 = extractBits_0((&chain_0)->path, 10U, 2U);
                bool _S1771 = _S1770 == 1U;
                if(_S1771)
                {
                    float3  _S1772 = safeDivide(_S1769, chain_throughput_0);
                    (&candidate_8)->radiance = _S1772;
                }
                Reservoir _S1773 = withEnd(candidate_8, 2U, b_6, _S1769);
                offer(sel_7, _S1773, _S1769 * make_float3 (scale_3) / make_float3 (density_6));
            }
            if(_S1413)
            {
                _S1552 = true;
            }
            else
            {
                _S1552 = scatter_2;
            }
            if(_S1552)
            {
                float _S1774 = survivalProbability(abs_0(throughput_10), density_6);
                density_7 = _S1774;
            }
            else
            {
                density_7 = 1.0f;
            }
            uint _S1775 = stream(_S1294, b_6 + 128U);
            Random _S1776 = pcg(_S1775);
            bool _S1777 = density_7 < (_S1776.value);
            if(_S1777)
            {
                _S1604 = true;
            }
            else
            {
                _S1604 = refracted_4;
            }
            if(_S1604)
            {
                break;
            }
            float _S1778 = density_6 * density_7;
            density_7 = _S1778;
        }
        else
        {
            density_7 = density_6;
        }
        uint _S1779 = layer_0 ^ 1U;
        uint _S1780 = _slang_select(passes_0, _S1779,0U);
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
            uint _S1781 = b_9 + 1U;
            b_6 = _S1781;
            layer_0 = _S1780;
            continue;
        }
        FKRay _S1782 = ray_2;
        float _S1783 = distance_1(reconnection_0, (&ray_2)->origin) * 1.0010000467300415f;
        if(replay_1)
        {
            _S1552 = _S1506;
        }
        else
        {
            _S1552 = false;
        }
        if(_S1552)
        {
            _S1604 = _S1269 == 1U;
        }
        else
        {
            _S1604 = false;
        }
        float _S1784 = _slang_select(_S1604, _S1783,4.294967296e+09f);
        bool _S1785 = !_S1469;
        if(straight_0)
        {
            _S1605 = true;
        }
        else
        {
            _S1605 = _S1469;
        }
        FKHit _S1786;
        if(_S1605)
        {
            _S1786 = hit_4;
        }
        else
        {
            _S1786 = _S1523;
        }
        FKHit _S1787 = (fcptTraverseInstanceBVH((_S1782), (_S1419), (_S1784), (_S1785), (_S1786), (viewed_1)));
        hit_4 = _S1787;
        if(replay_1)
        {
            _S1606 = _S1506;
        }
        else
        {
            _S1606 = false;
        }
        if(_S1606)
        {
            _S1607 = _S1269 == 1U;
        }
        else
        {
            _S1607 = false;
        }
        if(_S1607)
        {
            _S1608 = ((&hit_4)->instance_index) == (_S1283.instance_index);
        }
        else
        {
            _S1608 = false;
        }
        if(_S1608)
        {
            _S1609 = ((&hit_4)->triangle_index) == (_S1283.triangle_index);
        }
        else
        {
            _S1609 = false;
        }
        if(_S1609)
        {
            (&hit_4)->uv = _S1283.uv;
            float _S1788 = distance_1(reconnection_0, (&ray_2)->origin);
            (&hit_4)->distance = _S1788;
        }
        if(replay_1)
        {
            _S1610 = _S1506;
        }
        else
        {
            _S1610 = false;
        }
        if(_S1610)
        {
            _S1611 = _S1269 == 3U;
        }
        else
        {
            _S1611 = false;
        }
        if(_S1611)
        {
            _S1612 = ((&hit_4)->instance_index) != 4294967295U;
        }
        else
        {
            _S1612 = false;
        }
        if(_S1612)
        {
            return _S1265;
        }
        Reservoir _S1789 = chain_0;
        uint _S1790 = filling_2;
        for(;;)
        {
            bool _S1791 = (fcptVaryingUsed());
            if(_S1791)
            {
                _S1613 = _S1790 != 4294967295U;
            }
            else
            {
                _S1613 = false;
            }
            float _S1792;
            if(_S1613)
            {
                float _S1793 = (fcptMajorant((_S1790)));
                _S1792 = _S1793;
            }
            else
            {
                _S1792 = (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f;
            }
            if(replay_1)
            {
                _S1614 = _S1506;
            }
            else
            {
                _S1614 = false;
            }
            if(_S1614)
            {
                _S1615 = _S1269 == 1U;
            }
            else
            {
                _S1615 = false;
            }
            if(_S1615)
            {
                _S1616 = _S1792 > 0.0f;
            }
            else
            {
                _S1616 = false;
            }
            if(_S1616)
            {
                ended_0 = _S1265;
                sky_pdf_1 = sky_pdf_2;
                spread_2 = spread_4;
                width_4 = width_3;
                density_3 = density_7;
                throughput_11 = throughput_10;
                b_9 = b_6;
                _S1617 = true;
                break;
            }
            bool _S1794 = (&prev_0)->rough;
            if(_S1794)
            {
                _S1617 = !(_S1792 > 0.0f);
            }
            else
            {
                _S1617 = false;
            }
            (&prev_0)->rough = _S1617;
            uint _S1795 = b_6 + 320U;
            bool _S1796 = b_6 == 4294967295U;
            uint _S1797 = _slang_select(_S1796, 384U,_S1795);
            uint _S1798 = stream(_S1294, _S1797);
            uint tracking_1 = _S1798;
            weight_1 = throughput_3;
            glowed_0 = _S1264;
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
                    _S1263 = int(2);
                    break;
                }
                uint _S1799 = b_9 + 320U;
                bool _S1800 = b_9 == 4294967295U;
                uint _S1801 = _slang_select(_S1800, 384U,_S1799);
                uint _S1802 = stream(_S1294, _S1801);
                Random _S1803 = pcg(_S1802);
                float _S1804 = - (F32_log((1.0f - _S1803.value))) / _S1792;
                if(_S1613)
                {
                    float3  _S1805 = (&ray_2)->origin;
                    float3  _S1806 = (&ray_2)->unit_direction;
                    float _S1807 = (&hit_4)->distance;
                    uint _S1808 = _slang_select(_S1800, 0U,b_9);
                    uint _S1809 = (&prev_0)->lobe;
                    uint _S1810 = _slang_select(_S1800, 3U,_S1809);
                    float _S1811 = (fcptTrackMedium((_S1790), (_S1805), (_S1806), (_S1807), (&tracking_1), (&weight_1), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1808), (_S1810), (_S1800)));
                    spread_3 = _S1811;
                }
                else
                {
                    spread_3 = _S1804;
                }
                bool _S1812 = !(spread_3 < ((&hit_4)->distance));
                if(_S1812)
                {
                    _S1263 = int(2);
                    break;
                }
                if(_S1613)
                {
                    _S1618 = _S1479;
                }
                else
                {
                    _S1618 = false;
                }
                if(_S1618)
                {
                    uint _S1813 = b_9 + 1U;
                    uint _S1814 = (fcptMaxBounces());
                    _S1619 = _S1813 <= _S1814;
                }
                else
                {
                    _S1619 = false;
                }
                if(_S1619)
                {
                    float3  _S1815 = throughput_11 * glowed_0 / make_float3 (density_3);
                    float3  _S1816 = sel_7->glow + _S1815;
                    sel_7->glow = _S1816;
                }
                else
                {
                }
                glowed_0 = _S1264;
                uint b_10 = b_9 + 1U;
                uint _S1817 = (fcptMaxBounces());
                bool _S1818 = b_10 > _S1817;
                if(_S1818)
                {
                    _S1263 = int(1);
                    ended_0 = _S1265;
                    spread_3 = spread_2;
                    width_5 = width_4;
                    throughput_9 = throughput_11;
                    b_7 = b_10;
                    break;
                }
                float3  _S1819 = (&ray_2)->origin + make_float3 (spread_3) * (&ray_2)->unit_direction;
                (&ray_2)->origin = _S1819;
                float3  _S1820 = flightWeight_0(scatter_in_0, extinction_in_0, _S1792, spread_3, true);
                float3  _S1821 = weight_1;
                float3  _S1822 = _slang_select(_S1613, _S1821,_S1820);
                float3  throughput_12 = throughput_11 * _S1822;
                uint _S1823 = stream(_S1294, b_10 + 320U);
                tracking_1 = _S1823;
                weight_1 = throughput_3;
                float width_7 = width_4 + spread_2 * spread_3;
                float _S1824 = spread_2 + 3.14159274101257324f;
                if(_S1479)
                {
                    _S1620 = true;
                }
                else
                {
                    bool _S1825 = b_10 == _S1282;
                    if(_S1825)
                    {
                        _S1620 = !_S1613;
                    }
                    else
                    {
                        _S1620 = false;
                    }
                }
                TreeSample light_4;
                if(_S1620)
                {
                    float3  _S1826 = (&ray_2)->origin;
                    float3  _S1827 = (&ray_2)->unit_direction;
                    float3  _S1828 = (&ray_2)->unit_direction;
                    uint _S1829 = stream(_S1294, b_10 + 64U);
                    float3  _S1830 = extinction_in_0;
                    float3  _S1831 = extinction_in_0;
                    uint2  _S1832 = make_uint2 (_S1790);
                    float3  _S1833 = (&ray_2)->unit_direction;
                    uint _S1834 = arrivalLobe_0(b_10, (&prev_0)->lobe);
                    FKHit _S1835 = _S1523;
                    ShadowContext _S1836 = ShadowContext_x24init_0(_S1830, _S1831, _S1832, _S1833, b_10, _S1834, false, spread_3, width_7, &_S1835, false);
                    ShadowContext _S1837 = _S1836;
                    TreeSample _S1838 = sampleLightTree_0(_S1826, _S1827, _S1828, 0.0f, true, _S1829, &_S1837);
                    light_4 = _S1838;
                }
                else
                {
                    light_4 = _S1520;
                }
                float _S1839 = phaseHG_0(g_in_0, dot_0((&ray_2)->unit_direction, light_4.dir));
                uint _S1840 = (fcptMaxBounces());
                bool _S1841 = b_10 < _S1840;
                if(_S1841)
                {
                    _S1621 = (light_4.density) > 0.0f;
                }
                else
                {
                    _S1621 = false;
                }
                float _S1842 = _slang_select(_S1621, _S1839,0.0f);
                float3  _S1843 = throughput_12 * light_4.radiance;
                float _S1844 = powerHeuristic(light_4.density, _S1842);
                float3  _S1845 = _S1843 * make_float3 (_S1839 * _S1844);
                float3  _S1846 = _slang_select(_S1620, _S1845,_S1264);
                if(replay_1)
                {
                    _S1622 = b_10 == _S1282;
                }
                else
                {
                    _S1622 = false;
                }
                if(_S1622)
                {
                    bool _S1847 = _S1269 == 2U;
                    if(_S1847)
                    {
                        float _S1848 = resamplingTarget(_S1846);
                        _S1623 = _S1848 > 0.0f;
                    }
                    else
                    {
                        _S1623 = false;
                    }
                    if(_S1623)
                    {
                        Shift _S1849 = Shift_x24init_0(_S1846, 1.0f);
                        _S1263 = int(1);
                        ended_0 = _S1849;
                        spread_3 = _S1824;
                        width_5 = width_7;
                        throughput_9 = throughput_12;
                        b_7 = b_10;
                        break;
                    }
                    _S1263 = int(1);
                    ended_0 = _S1265;
                    spread_3 = _S1824;
                    width_5 = width_7;
                    throughput_9 = throughput_12;
                    b_7 = b_10;
                    break;
                }
                if(replay_1)
                {
                    uint _S1850 = (fcptMaxBounces());
                    _S1623 = b_10 >= _S1850;
                }
                else
                {
                    _S1623 = false;
                }
                if(_S1623)
                {
                    _S1263 = int(1);
                    ended_0 = _S1265;
                    spread_3 = _S1824;
                    width_5 = width_7;
                    throughput_9 = throughput_12;
                    b_7 = b_10;
                    break;
                }
                if(_S1479)
                {
                    Reservoir candidate_9 = _S1789;
                    uint _S1851 = extractBits_0(_S1789.path, 10U, 2U);
                    bool _S1852 = _S1851 == 1U;
                    if(_S1852)
                    {
                        float3  _S1853 = safeDivide(_S1846, chain_throughput_0);
                        (&candidate_9)->radiance = _S1853;
                    }
                    else
                    {
                        uint _S1854 = insertBits_0(0U, b_10 + 1U, 5U, 5U);
                        uint _S1855 = insertBits_0(_S1854, 2U, 10U, 2U);
                        (&candidate_9)->path = _S1855;
                    }
                    Reservoir _S1856 = withEnd(candidate_9, 0U, b_10, _S1846);
                    offer(sel_7, _S1856, _S1846 * make_float3 (scale_3) / make_float3 (density_3));
                    float _S1857 = survivalProbability(abs_0(throughput_12), density_3);
                    uint _S1858 = stream(_S1294, b_10 + 128U);
                    Random _S1859 = pcg(_S1858);
                    bool _S1860 = _S1857 < (_S1859.value);
                    if(_S1860)
                    {
                        _S1624 = true;
                    }
                    else
                    {
                        uint _S1861 = (fcptMaxBounces());
                        _S1624 = b_10 >= _S1861;
                    }
                    if(_S1624)
                    {
                        _S1263 = int(1);
                        ended_0 = _S1265;
                        spread_3 = _S1824;
                        width_5 = width_7;
                        throughput_9 = throughput_12;
                        b_7 = b_10;
                        break;
                    }
                    float _S1862 = density_3 * _S1857;
                    density_3 = _S1862;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S1863 = stream(_S1294, b_10);
                float3  _S1864 = samplePhase_0(g_in_0, (&ray_2)->unit_direction, _S1863, &phase_pdf_1);
                (&ray_2)->unit_direction = _S1864;
                NEEVertex _S1865 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_2)->origin, _S1264, (&ray_2)->origin);
                nee_vertex_0 = _S1865;
                Vertex _S1866 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_6);
                prev_0 = _S1866;
                float _S1867 = (&prev_0)->pdf;
                FKRay _S1868 = ray_2;
                FKHit _S1869 = (fcptTraverseInstanceBVH((_S1868), (true), (4.294967296e+09f), (false), (_S1523), (false)));
                hit_4 = _S1869;
                b_9 = b_10;
                throughput_11 = throughput_12;
                spread_2 = _S1824;
                width_4 = width_7;
                sky_pdf_1 = _S1867;
            }
            if(_S1263 != int(2))
            {
                spread_2 = spread_3;
                width_4 = width_5;
                throughput_11 = throughput_9;
                b_9 = b_7;
                _S1617 = true;
                break;
            }
            ended_0 = _S1265;
            _S1617 = false;
            break;
        }
        if(_S1617)
        {
            return ended_0;
        }
        if(viewed_1)
        {
            _S1618 = b_9 == b_6;
        }
        else
        {
            _S1618 = false;
        }
        bool _S1870 = ((&hit_4)->instance_index) == 4294967295U;
        if(_S1870)
        {
            bool _S1871 = !(&nee_vertex_0)->none;
            float _S1872 = _slang_select(_S1871, sky_pdf_1,0.0f);
            float _S1873 = escapeWeight_0(_S1872, (&ray_2)->unit_direction);
            float3  _S1874 = environment_0((&ray_2)->unit_direction, b_9, (&prev_0)->lobe);
            float3  _S1875 = throughput_11 * _S1874;
            if(replay_1)
            {
                bool _S1876 = b_9 == _S1282;
                if(_S1876)
                {
                    passes_0 = _S1269 == 3U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    return Shift_x24init_0(_S1875 * make_float3 (_S1873) / make_float3 (r_8->jac), density_3 / r_8->jac);
                }
                if(_S1281)
                {
                    passes_0 = _S1278;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = b_9 == _S1267;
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
                    return Shift_x24init_0(_S1875 * make_float3 (_S1873), 1.0f);
                }
                return _S1265;
            }
            Reservoir candidate_10 = chain_0;
            uint _S1877 = extractBits_0((&chain_0)->path, 10U, 2U);
            bool _S1878 = _S1877 == 1U;
            if(_S1878)
            {
                uint _S1879 = extractBits_0((&chain_0)->path, 5U, 5U);
                bool _S1880 = _S1879 == b_9;
                float _S1881 = _slang_select(_S1880, 1.0f,_S1873);
                float3  _S1882 = safeDivide(_S1875 * make_float3 (_S1881), chain_throughput_0);
                (&candidate_10)->radiance = _S1882;
            }
            else
            {
                bool _S1883 = (&prev_0)->rough;
                if(_S1883)
                {
                    uint _S1884 = insertBits_0(0U, b_9 + 1U, 5U, 5U);
                    uint _S1885 = insertBits_0(_S1884, 3U, 10U, 2U);
                    uint _S1886 = insertBits_0(_S1885, (&prev_0)->lobe, 15U, 3U);
                    bool _S1887 = (&prev_0)->inside;
                    uint _S1888 = _slang_select(_S1887, 1U,0U);
                    uint _S1889 = insertBits_0(_S1886, _S1888, 22U, 1U);
                    (&candidate_10)->path = _S1889;
                    (&candidate_10)->jac = (&prev_0)->pdf;
                    (&candidate_10)->dir = (&ray_2)->unit_direction;
                }
            }
            float3  _S1890 = _S1875 * make_float3 (_S1873);
            Reservoir _S1891 = withEnd(candidate_10, 3U, b_9, _S1890);
            offer(sel_7, _S1891, _S1890 * make_float3 (scale_3) / make_float3 (density_3));
            break;
        }
        float3  _S1892 = (&ray_2)->origin + make_float3 ((&hit_4)->distance) * (&ray_2)->unit_direction;
        (&ray_2)->origin = _S1892;
        bool _S1893 = (fcptVaryingUsed());
        if(_S1893)
        {
            _S1619 = filling_2 != 4294967295U;
        }
        else
        {
            _S1619 = false;
        }
        if(_S1619)
        {
            if(_S1479)
            {
                float3  _S1894 = throughput_11 * glowed_0 / make_float3 (density_3);
                float3  _S1895 = sel_7->glow + _S1894;
                sel_7->glow = _S1895;
            }
            float3  _S1896 = throughput_11 * weight_1;
            throughput_9 = _S1896;
        }
        else
        {
            float3  _S1897 = flightWeight_0(scatter_in_0, extinction_in_0, (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f, (&hit_4)->distance, false);
            float3  _S1898 = throughput_11 * _S1897;
            throughput_9 = _S1898;
        }
        float _S1899 = width_4 + spread_2 * (&hit_4)->distance;
        viewed_0 = _S1618;
        width_3 = _S1899;
        throughput_2 = throughput_9;
        density_2 = density_3;
        sky_pdf_0 = sky_pdf_1;
        spread_1 = spread_2;
        uint _S1781 = b_9 + 1U;
        b_6 = _S1781;
        layer_0 = _S1780;
    }
    return _S1265;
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
    Random _S1900 = pcg(state_3);
    Random _S1901 = pcg(_S1900.state);
    float _S1902 = 6.28318548202514648f * _S1900.value;
    float _S1903 = (F32_sqrt((-2.0f * clamp_1((F32_log((_S1901.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S1901.state, _S1903 * (F32_cos((_S1902))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_4, float3  value_2)
{
    RandomSphere _S1904;
    (&_S1904)->state = state_4;
    (&_S1904)->value = value_2;
    return _S1904;
}

__device__ RandomSphere random_sphere(uint state_5)
{
    Random _S1905 = normal_distribution(state_5);
    Random _S1906 = normal_distribution(_S1905.state);
    Random _S1907 = normal_distribution(_S1906.state);
    float3  _S1908 = make_float3 (_S1905.value, _S1906.value, _S1907.value);
    float3  _S1909 = ((((_S1908)) * make_float3(rnorm3df(((_S1908)).x, ((_S1908)).y, ((_S1908)).z))));
    return RandomSphere_x24init_0(_S1907.state, _S1909);
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_12)
{
    float3  _S1910 = p1_0 - p0_0;
    float3  _S1911 = p2_0 - p0_0;
    float2  _S1912 = uv1_0 - uv0_0;
    float2  _S1913 = uv2_0 - uv0_0;
    float _S1914 = _S1912.x;
    float _S1915 = _S1913.y;
    float _S1916 = _S1912.y;
    float _S1917 = _S1913.x;
    float _S1918 = _S1914 * _S1915 - _S1916 * _S1917;
    float _S1919 = 1.0f / _S1918;
    float3  t_24 = (_S1910 * make_float3 (_S1915) - _S1911 * make_float3 (_S1916)) * make_float3 (_S1919);
    float3  _S1920 = (_S1911 * make_float3 (_S1914) - _S1910 * make_float3 (_S1917)) * make_float3 (_S1919);
    float3  _S1921 = t_24 - n_12 * make_float3 (dot_0(n_12, t_24));
    float3  _S1922 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_12);
    bool _S1923 = (dot_0(_S1921, _S1921)) > 0.0f;
    float3  _S1924 = _slang_select(_S1923, _S1921,_S1922);
    float3  _S1925 = ((((_S1924)) * make_float3(rnorm3df(((_S1924)).x, ((_S1924)).y, ((_S1924)).z))));
    bool _S1926 = (dot_0(cross_0(n_12, _S1925), _S1920)) > 0.0f;
    float3  t_25;
    if(_S1926)
    {
        float3  _S1927 = negate_0(_S1925);
        t_25 = _S1927;
    }
    else
    {
        t_25 = _S1925;
    }
    float3  _S1928 = cross_0(n_12, t_25);
    return makeMatrix<float, 3, 3> (t_25, _S1928, n_12);
}

__device__ float3  tangentToWorldNormalMap(float3  v_10, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_10, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_4, float3  uvw_0, float3  position_1)
{
    float3  _S1929 = t1_0 - t0_0;
    float3  _S1930 = t2_2 - t0_0;
    float3  _S1931 = t2_2 - t1_0;
    float _S1932 = (F32_min((length_0(_S1929)), ((F32_min((length_0(_S1930)), (length_0(_S1931)))))));
    float3  _S1933 = make_float3 (distance_1(position_1, t0_0), distance_1(position_1, t1_0), distance_1(position_1, t2_2));
    float3  _S1934 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S1935 = dot_0(geometry_n_4, _S1934);
    float3  _S1936 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S1937 = dot_0(geometry_n_4, _S1936);
    float3  _S1938 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S1939 = acos_0(min_1(abs_0(make_float3 (_S1935, _S1937, dot_0(geometry_n_4, _S1938))), make_float3 (1.0f)));
    float3  _S1940 = clamp_2(tan_0(_S1939), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_1(dot_0(_S1933 * _S1940, uvw_0), 0.0f, _S1932 * 0.125f);
}

__device__ float3  straightThrough(BSDFMaterial material_21)
{
    return make_float3 (material_21.transmission * (1.0f - material_21.metallic)) * sqrt_0(material_21.albedo);
}

__device__ float hairRow(float3  in_dir_11, float3  t_26, float3  out_dir_3, uint p_15, float w_19, float alpha_10, uint nt_0)
{
    uint _S1941 = p_15 % 4U;
    float _S1942 = w_19 * HAIR_WIDTHS_0[_S1941];
    float _S1943 = (F32_asin((clamp_1(dot_0(out_dir_3, t_26), -1.0f, 1.0f)))) - (F32_asin((clamp_1(dot_0(in_dir_11, t_26), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S1941] * alpha_10;
    return ((F32_asinh((_S1943 / _S1942))) / (F32_asinh((3.14159274101257324f / _S1942))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_12, float3  t_27, float3  out_dir_4, uint np_0)
{
    float3  _S1944 = worldToTangent(out_dir_4, t_27);
    float3  _S1945 = worldToTangent(in_dir_12, t_27);
    return (F32_frac((((F32_atan2((_S1944.z), (_S1944.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S1945.z), (1.17549435082228751e-38f - _S1945.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_13, float3  t_28, uint p_16, float row_0, float column_0, float w_20, float alpha_11, uint nt_1, uint np_1)
{
    float3  _S1946 = worldToTangent(in_dir_13, t_28);
    uint _S1947 = p_16 % 4U;
    float _S1948 = w_20 * HAIR_WIDTHS_0[_S1947];
    float _S1949 = (F32_asin((clamp_1(dot_0(in_dir_13, t_28), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S1947] * alpha_11 + _S1948 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S1948))))));
    float _S1950 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S1946.z), (1.17549435082228751e-38f - _S1946.x)));
    float _S1951 = (F32_cos((_S1949)));
    float3  _S1952 = tangentToWorld(make_float3 (_S1951 * (F32_cos((_S1950))), (F32_sin((_S1949))), _S1951 * (F32_sin((_S1950)))), t_28);
    return _S1952;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_13, BSDFMaterial material_22, float coverage_1)
{
    float3  _S1953;
    if((material_22.ior) == 1.0f)
    {
        float3  _S1954 = straightThrough(material_22);
        _S1953 = _S1954;
    }
    else
    {
        _S1953 = make_float3 (0.0f);
    }
    return _S1953 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ Shift walk_hook(Domain dom_8, Reservoir r_9, bool replay_2, float scale_4, Selection * sel_8)
{
    Domain _S1955 = dom_8;
    Reservoir _S1956 = r_9;
    Shift _S1957 = walk_0(&_S1955, &_S1956, replay_2, scale_4, sel_8);
    return _S1957;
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
