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
    float p_toon;
    float3  toon;
    float toon_a;
    float toon_s;
    float toon_b;
    bool toon_glossy;
    float toon_norm;
    float toon_view;
    float3  toon_axis;
};

static __device__ BSDFLobes BSDFLobes_x24init_0(float v_dot_h_0, float n_dot_h_0, float3  refracted_1, float3  F_0, float F_greyscale_0, float reflect_weight_0, float3  diffuse_weight_0, float3  refract_weight_0, float p_diffuse_0, float p_reflect_0, float p_refract_0, float translucent_share_0, float3  sheen_0, float p_sheen_velvet_0, float3  view_0, float3  tangent_1, float2  alphas_1, float visible_0, float p_toon_0, float3  toon_0, float toon_a_0, float toon_s_0, float toon_b_0, bool toon_glossy_0, float toon_norm_0, float toon_view_0, float3  toon_axis_0)
{
    BSDFLobes _S363;
    (&_S363)->v_dot_h = v_dot_h_0;
    (&_S363)->n_dot_h = n_dot_h_0;
    (&_S363)->refracted = refracted_1;
    (&_S363)->F = F_0;
    (&_S363)->F_greyscale = F_greyscale_0;
    (&_S363)->reflect_weight = reflect_weight_0;
    (&_S363)->diffuse_weight = diffuse_weight_0;
    (&_S363)->refract_weight = refract_weight_0;
    (&_S363)->p_diffuse = p_diffuse_0;
    (&_S363)->p_reflect = p_reflect_0;
    (&_S363)->p_refract = p_refract_0;
    (&_S363)->translucent_share = translucent_share_0;
    (&_S363)->sheen = sheen_0;
    (&_S363)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S363)->view = view_0;
    (&_S363)->tangent = tangent_1;
    (&_S363)->alphas = alphas_1;
    (&_S363)->visible = visible_0;
    (&_S363)->p_toon = p_toon_0;
    (&_S363)->toon = toon_0;
    (&_S363)->toon_a = toon_a_0;
    (&_S363)->toon_s = toon_s_0;
    (&_S363)->toon_b = toon_b_0;
    (&_S363)->toon_glossy = toon_glossy_0;
    (&_S363)->toon_norm = toon_norm_0;
    (&_S363)->toon_view = toon_view_0;
    (&_S363)->toon_axis = toon_axis_0;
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

__device__ float3  sampledHalf(float3  in_dir_0, float3  n_4, BSDFMaterial material_2, uint random_state_3, AnisotropicFrame frame_1)
{
    uint state_2 = random_state_3;
    float3  _S406 = negate_0(in_dir_0);
    float _S407 = sign_0(dot_0(n_4, _S406));
    float _S408 = material_2.roughness;
    float3  _S409 = sampleHalfVector(_S406, n_4 * make_float3 (_S407), _S408 * _S408, frame_1, &state_2);
    return _S409;
}

__device__ float3  refractedHalf(float3  in_dir_1, float3  out_dir_0, float3  n_5, float eta_i_0, float eta_o_0)
{
    float3  _S410 = negate_0(in_dir_1);
    float3  _S411 = negate_0(make_float3 (eta_i_0) * _S410 + make_float3 (eta_o_0) * out_dir_0);
    float3  _S412 = ((((_S411)) * make_float3(rnorm3df(((_S411)).x, ((_S411)).y, ((_S411)).z))));
    float _S413 = sign_0(dot_0(n_5, _S410));
    float _S414 = sign_0(dot_0(_S411, n_5 * make_float3 (_S413)));
    return _S412 * make_float3 (_S414);
}

__device__ float3  reflectedHalf(float3  in_dir_2, float3  out_dir_1)
{
    float3  _S415 = negate_0(in_dir_2);
    float3  _S416 = _S415 + out_dir_1;
    float3  _S417 = ((((_S416)) * make_float3(rnorm3df(((_S416)).x, ((_S416)).y, ((_S416)).z))));
    return _S417;
}

static __device__ float3  refract_0(float3  i_5, float3  n_6, float eta_0)
{
    float _S418 = dot_0(n_6, i_5);
    float _S419 = 1.0f - eta_0 * eta_0 * (1.0f - _S418 * _S418);
    if(_S419 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_5 - make_float3 (eta_0 * _S418 + (F32_sqrt((_S419)))) * n_6;
}

__device__ float fresnel(float cos_theta_0, float eta_i_1, float eta_o_1)
{
    float _S420 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S421 = eta_i_1 / eta_o_1 * _S420;
    bool _S422 = _S421 < 1.0f;
    float kr_0;
    if(_S422)
    {
        float _S423 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S421 * _S421))))));
        bool _S424 = eta_i_1 == eta_o_1;
        float _S425 = _slang_select(_S424, cos_theta_0,_S423);
        float _S426 = eta_o_1 * cos_theta_0;
        float _S427 = eta_i_1 * _S425;
        float _S428 = (_S426 - _S427) / (_S426 + _S427);
        float _S429 = eta_i_1 * cos_theta_0;
        float _S430 = eta_o_1 * _S425;
        float _S431 = (_S429 - _S430) / (_S429 + _S430);
        float _S432 = (_S428 * _S428 + _S431 * _S431) / 2.0f;
        kr_0 = _S432;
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

static __device__ float3  reflect_0(float3  i_7, float3  n_7)
{
    return i_7 - make_float3 (2.0f * dot_0(n_7, i_7)) * n_7;
}

__device__ float smithG1(float alpha_2, float n_dot_x_0)
{
    float _S433 = alpha_2 * alpha_2;
    float _S434 = 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S433 + (1.0f - _S433) * n_dot_x_0 * n_dot_x_0))));
    bool _S435 = alpha_2 > 0.0f;
    float _S436 = _slang_select(_S435, _S434,1.0f);
    return _S436;
}

__device__ float anisotropicG1(float3  w_1, float2  alphas_2)
{
    float _S437 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S437 / (_S437 + length_0(make_float3 (alphas_2.x * w_1.x, alphas_2.y * w_1.y, _S437)));
}

__device__ float anisotropicD(float3  h_0, float2  alphas_3)
{
    float _S438 = alphas_3.x;
    float _S439 = h_0.x / _S438;
    float _S440 = alphas_3.y;
    float _S441 = h_0.y / _S440;
    float _S442 = h_0.z;
    float _S443 = _S439 * _S439 + _S441 * _S441 + _S442 * _S442;
    return 1.0f / (F32_max((3.14159274101257324f * _S438 * _S440 * _S443 * _S443), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ BSDFLobes bsdfLobes(float3  in_dir_3, float3  v_4, float3  n_i_3, float3  ggx_n_0, BSDFMaterial material_3, float eta_i_2, float eta_o_2, AnisotropicFrame frame_2, SheenProfile sheen_profile_0)
{
    float _S444 = dot_0(ggx_n_0, v_4);
    float _S445 = dot_0(n_i_3, ggx_n_0);
    float _S446 = eta_i_2 / eta_o_2;
    float3  _S447 = refract_0(in_dir_3, ggx_n_0, _S446);
    float3  _S448 = ((((_S447)) * make_float3(rnorm3df(((_S447)).x, ((_S447)).y, ((_S447)).z))));
    float _S449 = (F32_min(((F32_sqrt((material_3.specular_level))) * (F32_abs((eta_i_2 - eta_o_2))) / (eta_i_2 + eta_o_2)), (0.9999847412109375f)));
    float _S450 = _S449 * _S449;
    float _S451 = (1.0f + _S449) / (1.0f - _S449);
    float _S452 = (F32_abs((_S444)));
    bool _S453 = eta_i_2 > eta_o_2;
    float _S454 = _slang_select(_S453, _S451,1.0f);
    float _S455 = _slang_select(_S453, 1.0f,_S451);
    float _S456 = fresnel(_S452, _S454, _S455);
    bool _S457 = (eta_i_2 * eta_i_2 * (1.0f - _S444 * _S444)) >= (eta_o_2 * eta_o_2);
    float3  _S458 = material_3.specular_tint * make_float3 (_S450);
    float3  _S459 = _S458 + (make_float3 (1.0f) - _S458) * make_float3 (_S456 - _S450) / make_float3 (1.0f - _S450);
    float3  _S460 = make_float3 (1.0f);
    float3  _S461 = _slang_select(_S457, _S460,_S459);
    float3  _S462 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  view_1;
    float3  scale_1;
    if(sheen_profile_0.on)
    {
        float _S463 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S464 = make_float3 (1.0f) - material_3.sheen * make_float3 (_S463);
        float _S465 = rgb_to_greyscale(material_3.sheen);
        float _S466 = _S465 * _S463;
        float3  _S467 = material_3.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S466;
        sheen_1 = _S467;
        view_1 = v_4;
        scale_1 = _S464;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S462;
        view_1 = _S462;
        scale_1 = _S460;
    }
    float _S468 = material_3.toon.x;
    bool _S469 = _S468 < 0.0f;
    float _S470 = (F32_abs((_S468)));
    bool _S471 = _S470 > 0.0f;
    float toon_component_0;
    float toon_a_1;
    float toon_s_1;
    float toon_b_1;
    float toon_norm_1;
    float toon_view_1;
    float3  toon_1;
    float3  toon_axis_1;
    bool _S472;
    if(_S471)
    {
        float _S473 = (F32_min((_S470), (1.0f)));
        float3  scale_2 = scale_1 * make_float3 (1.0f - _S473);
        float _S474 = rgb_to_greyscale(material_3.albedo);
        float _S475 = _S473 * _S474;
        float3  _S476 = make_float3 (_S473) * material_3.albedo;
        float toon_a_2 = clamp_1(material_3.toon.y / _S468, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
        float toon_s_2 = clamp_1(material_3.toon.z / _S468, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
        float _S477 = (F32_min((toon_a_2 + toon_s_2), (1.57079637050628662f)));
        if(_S469)
        {
            toon_component_0 = 1.0f - (F32_cos(((F32_min((_S477), (toon_a_2))))));
        }
        else
        {
            float _S478 = (F32_sin(((F32_min((_S477), (toon_a_2))))));
            toon_component_0 = _S478 * _S478 / 2.0f;
        }
        bool _S479 = _S477 > toon_a_2;
        if(_S479)
        {
            _S472 = toon_s_2 > 0.0f;
        }
        else
        {
            _S472 = false;
        }
        if(_S472)
        {
            if(_S469)
            {
                float _S480 = (F32_cos((toon_a_2)));
                float _S481 = (F32_cos((_S477)));
                toon_a_1 = (1.0f + toon_a_2 / toon_s_2) * (_S480 - _S481) - ((F32_sin((_S477))) - _S477 * _S481 - ((F32_sin((toon_a_2))) - toon_a_2 * _S480)) / toon_s_2;
            }
            else
            {
                float _S482 = 2.0f * toon_a_2;
                float _S483 = (F32_cos((_S482)));
                float _S484 = 2.0f * _S477;
                float _S485 = (F32_cos((_S484)));
                toon_a_1 = (1.0f + toon_a_2 / toon_s_2) * (_S483 - _S485) / 4.0f - ((F32_sin((_S484))) / 8.0f - _S477 * _S485 / 4.0f - ((F32_sin((_S482))) / 8.0f - toon_a_2 * _S483 / 4.0f)) / toon_s_2;
            }
            float integral_0 = toon_component_0 + toon_a_1;
            toon_component_0 = integral_0;
        }
        float _S486 = 6.28318548202514648f * toon_component_0;
        float _S487 = dot_0(n_i_3, v_4);
        float _S488 = (F32_acos(((F32_min((_S487), (1.0f))))));
        if(_S488 < toon_a_2)
        {
            toon_component_0 = 1.0f;
        }
        else
        {
            toon_component_0 = (F32_max((1.0f - (_S488 - toon_a_2) / (F32_max((toon_s_2), (0.0000152587890625f)))), (0.0f)));
        }
        if(_S469)
        {
            float3  _S489 = make_float3 (2.0f * _S487) * n_i_3 - v_4;
            float3  _S490 = ((((_S489)) * make_float3(rnorm3df(((_S489)).x, ((_S489)).y, ((_S489)).z))));
            scale_1 = _S490;
        }
        else
        {
            scale_1 = n_i_3;
        }
        float _S491 = toon_component_0;
        toon_component_0 = _S475;
        toon_1 = _S476;
        toon_a_1 = toon_a_2;
        toon_s_1 = toon_s_2;
        toon_b_1 = _S477;
        toon_norm_1 = _S486;
        toon_view_1 = _S491;
        toon_axis_1 = scale_1;
        scale_1 = scale_2;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S462;
        toon_a_1 = 0.0f;
        toon_s_1 = 0.0f;
        toon_b_1 = 0.0f;
        toon_norm_1 = 1.0f;
        toon_view_1 = 0.0f;
        toon_axis_1 = n_i_3;
    }
    float _S492 = frame_2.alphas.x;
    float _S493 = (F32_sqrt(((F32_min((_S492), (frame_2.alphas.y))))));
    bool _S494 = _S492 > 0.0f;
    float _S495 = _slang_select(_S494, _S493,material_3.roughness);
    float _S496 = _S495 * _S495;
    float _S497 = (F32_pow((_S496), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S496) / (1.0f + 1.28094995021820068f * _S496);
    bool _S498 = _S496 > 0.0f;
    float _S499 = _slang_select(_S498, _S497,0.0f);
    float _S500 = clamp_1(dot_0(n_i_3, v_4), 0.0f, 1.0f);
    float _S501 = _S496 * _S495;
    float _S502 = (F32_min((1.00064504146575928f - _S495 * (0.00375499995425344f + _S500 * (-0.04133399948477745f + _S500 * (-0.90938502550125122f + _S500 * 0.35275399684906006f))) - _S496 * (0.27602800726890564f + _S500 * (1.27023398876190186f + _S500 * 0.04740000143647194f)) - _S501 * (0.31452900171279907f - _S500 * 0.34830701351165771f) + _S501 * _S495 * 0.27229699492454529f), (1.0f)));
    float3  _S503 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - material_3.albedo * make_float3 (_S499)), make_float3 (1.0f / (F32_max((_S502), (0.0000152587890625f)))));
    float3  _S504 = mix_0(_S461, material_3.albedo * _S503, material_3.metallic);
    float3  F_1 = _S504 * scale_1;
    float _S505 = rgb_to_greyscale(F_1);
    float3  _S506 = reflect_0(in_dir_3, ggx_n_0);
    float _S507 = smithG1(material_3.roughness * material_3.roughness, (F32_max((dot_0(n_i_3, _S506)), (0.0f))));
    float G1_l_0;
    if(_S494)
    {
        float3  _S508 = anisotropicLocal(_S506, frame_2.tangent, n_i_3);
        float _S509 = anisotropicG1(_S508, frame_2.alphas);
        G1_l_0 = _S509;
    }
    else
    {
        G1_l_0 = _S507;
    }
    float _S510 = 1.0f - material_3.metallic;
    float3  _S511 = make_float3 ((1.0f - material_3.transmission) * _S510) * (make_float3 (1.0f) - _S461 * make_float3 (G1_l_0)) * scale_1;
    float3  _S512 = make_float3 (material_3.transmission * _S510) * (make_float3 (1.0f) - _S461) * scale_1;
    float _S513 = (F32_max((_S505), (0.0f)));
    float _S514 = rgb_to_greyscale(_S511);
    float _S515 = (F32_max((_S514), (0.0f)));
    float _S516 = rgb_to_greyscale(_S512);
    float _S517 = sign_0(length_0(_S448));
    float _S518 = (F32_max((_S516 * _S517), (0.0f)));
    float _S519 = _S513 + _S515 + _S518 + toon_component_0;
    float _S520 = (F32_min((sheen_component_0), (1.0f)));
    bool _S521 = sheen_component_0 > 0.0f;
    if(_S521)
    {
        _S472 = !(_S519 > 0.0f);
    }
    else
    {
        _S472 = false;
    }
    float _S522 = _slang_select(_S472, 1.0f,_S520);
    float _S523 = (1.0f - _S522) / (F32_max((_S519), (0.0000152587890625f)));
    float _S524 = _S515 * _S523;
    float _S525 = _S513 * _S523;
    float _S526 = _S518 * _S523;
    float visible_1;
    if(_S494)
    {
        float3  _S527 = anisotropicLocal(v_4, frame_2.tangent, n_i_3);
        float _S528 = anisotropicG1(_S527, frame_2.alphas);
        float3  _S529 = anisotropicLocal(ggx_n_0, frame_2.tangent, n_i_3);
        float _S530 = anisotropicD(_S529, frame_2.alphas);
        float _S531 = _S528 * _S530;
        visible_1 = _S531;
    }
    else
    {
        visible_1 = 0.0f;
    }
    return BSDFLobes_x24init_0(_S444, _S445, _S448, F_1, _S505, 1.0f, _S511, _S512, _S524, _S525, _S526, 0.0f, sheen_1, _S522, view_1, frame_2.tangent, frame_2.alphas, visible_1, toon_component_0 * _S523, toon_1, toon_a_1, toon_s_1, toon_b_1, _S469, toon_norm_1, toon_view_1, toon_axis_1);
}

__device__ float translucentShare(BSDFMaterial material_4)
{
    float _S532 = rgb_to_greyscale(material_4.translucent);
    float _S533 = rgb_to_greyscale(material_4.albedo);
    float _S534 = _S532 / (_S533 + _S532);
    bool _S535 = _S532 > 0.0f;
    float _S536 = _slang_select(_S535, _S534,0.0f);
    return _S536;
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float l_dot_h_0, float n_i_dot_v_0, float alpha_3, BSDFLobes lobes_0, float eta_i_3, float eta_o_3)
{
    float _S537 = lobes_0.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S538 = lobes_0.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S539 = 1.0f - lobes_0.translucent_share;
    bool _S540 = n_i_dot_l_0 < 0.0f;
    float _S541 = _slang_select(_S540, lobes_0.translucent_share,_S539);
    float _S542 = _S538 * _S541;
    bool _S543 = (lobes_0.translucent_share) > 0.0f;
    float _S544 = _slang_select(_S543, _S542,_S537);
    bool _S545 = n_i_dot_v_0 > 0.0f;
    float _S546 = _slang_select(_S545, _S544,0.0f);
    return _S546;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_0, float3  n_i_4, float alpha_4, BSDFMaterial material_5, BSDFLobes lobes_1)
{
    bool _S547 = (dot_0(n_i_4, l_0)) < 0.0f;
    float3  _S548 = _slang_select(_S547, material_5.translucent,material_5.albedo);
    float _S549 = 1.0f - lobes_1.translucent_share;
    float _S550 = _slang_select(_S547, lobes_1.translucent_share,_S549);
    float3  _S551 = _S548 / make_float3 (_S550);
    bool _S552 = (lobes_1.translucent_share) > 0.0f;
    float3  _S553 = _slang_select(_S552, _S551,material_5.albedo);
    return lobes_1.diffuse_weight * _S553 / make_float3 (lobes_1.p_diffuse);
}

__device__ float trowbridgeReitz(float alpha_5, float n_dot_h_1)
{
    float _S554 = alpha_5 * alpha_5;
    float _S555 = (1.0f - n_dot_h_1) * (1.0f + n_dot_h_1) + _S554 * n_dot_h_1 * n_dot_h_1;
    return _S554 / (F32_max((3.14159274101257324f * _S555 * _S555), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float n_i_dot_v_1, float alpha_6, BSDFLobes lobes_2)
{
    float _S556 = smithG1(alpha_6, n_i_dot_v_1);
    float _S557 = _S556 * lobes_2.v_dot_h;
    float _S558 = trowbridgeReitz(alpha_6, lobes_2.n_dot_h);
    float _S559 = _S557 * _S558 / n_i_dot_v_1;
    bool _S560 = alpha_6 > 0.0f;
    bool _S561;
    if(_S560)
    {
        _S561 = (lobes_2.v_dot_h) > 0.0f;
    }
    else
    {
        _S561 = false;
    }
    if(_S561)
    {
        _S561 = (lobes_2.n_dot_h) > 0.0f;
    }
    else
    {
        _S561 = false;
    }
    if(_S561)
    {
        _S561 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S561 = false;
    }
    float _S562 = _slang_select(_S561, _S559,0.0f);
    bool _S563 = (lobes_2.alphas.x) > 0.0f;
    float pdf_h_0;
    if(_S563)
    {
        float _S564 = lobes_2.visible * lobes_2.v_dot_h / n_i_dot_v_1;
        bool _S565 = (lobes_2.v_dot_h) > 0.0f;
        if(_S565)
        {
            _S561 = (lobes_2.n_dot_h) > 0.0f;
        }
        else
        {
            _S561 = false;
        }
        if(_S561)
        {
            _S561 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S561 = false;
        }
        float _S566 = _slang_select(_S561, _S564,0.0f);
        pdf_h_0 = _S566;
    }
    else
    {
        pdf_h_0 = _S562;
    }
    return pdf_h_0;
}

__device__ __forceinline__ float refractPDF(float n_i_dot_l_1, float l_dot_h_1, float n_i_dot_v_2, float alpha_7, BSDFLobes lobes_3, float eta_i_4, float eta_o_4)
{
    float _S567 = vndfPDF(n_i_dot_v_2, alpha_7, lobes_3);
    float _S568 = eta_i_4 * lobes_3.v_dot_h + eta_o_4 * l_dot_h_1;
    float _S569 = lobes_3.p_refract * _S567 * eta_o_4 * eta_o_4 * (F32_abs((l_dot_h_1))) / (_S568 * _S568);
    bool _S570 = eta_i_4 != eta_o_4;
    bool _S571;
    if(_S570)
    {
        _S571 = l_dot_h_1 < 0.0f;
    }
    else
    {
        _S571 = false;
    }
    float _S572 = _slang_select(_S571, _S569,0.0f);
    return _S572;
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

__device__ __forceinline__ float3  refractBSDF(float3  l_1, float3  n_i_5, float alpha_8, BSDFMaterial material_6, BSDFLobes lobes_4)
{
    float _S573 = - dot_0(n_i_5, l_1);
    float _S574 = smithG1(alpha_8, (F32_max((_S573), (0.0f))));
    bool _S575 = (lobes_4.alphas.x) > 0.0f;
    float G1_l_1;
    if(_S575)
    {
        float3  _S576 = negate_0(n_i_5);
        float3  _S577 = anisotropicLocal(l_1, lobes_4.tangent, _S576);
        float _S578 = anisotropicG1(_S577, lobes_4.alphas);
        G1_l_1 = _S578;
    }
    else
    {
        G1_l_1 = _S574;
    }
    return lobes_4.refract_weight * make_float3 (G1_l_1) * sqrt_0(material_6.albedo) / make_float3 (lobes_4.p_refract);
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_2, float l_dot_h_2, float n_i_dot_v_3, float alpha_9, BSDFLobes lobes_5, float eta_i_5, float eta_o_5)
{
    float _S579 = lobes_5.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S580 = n_i_dot_l_2 > 0.0f;
    bool _S581;
    if(_S580)
    {
        _S581 = n_i_dot_v_3 > 0.0f;
    }
    else
    {
        _S581 = false;
    }
    float _S582 = _slang_select(_S581, _S579,0.0f);
    return _S582;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  n_i_6, float alpha_10, BSDFMaterial material_7, BSDFLobes lobes_6)
{
    float3  _S583 = l_2 + lobes_6.view;
    float3  _S584 = ((((_S583)) * make_float3(rnorm3df(((_S583)).x, ((_S583)).y, ((_S583)).z))));
    float _S585 = dot_0(n_i_6, _S584);
    float _S586 = (F32_max((dot_0(n_i_6, l_2)), (0.0f)));
    float _S587 = (F32_max((dot_0(n_i_6, lobes_6.view)), (0.0f)));
    float _S588 = 1.0f / (F32_max((material_7.sheen_roughness), (0.05000000074505806f)));
    float _S589 = 1.0f - _S585 * _S585;
    float _S590 = (2.0f + _S588) * (F32_pow(((F32_max((_S589), (0.0f)))), (0.5f * _S588))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S586 + _S587 - _S586 * _S587)), (0.0000152587890625f)));
    bool _S591 = (material_7.velvet) > 0.0f;
    float f_1;
    if(_S591)
    {
        float _S592 = (F32_max((material_7.sheen_roughness), (0.00999999977648258f)));
        float _S593 = _S592 * _S592;
        float _S594 = (F32_max((_S589), (0.0000152587890625f)));
        float _S595 = (F32_exp((- _S585 * _S585 / (_S594 * _S593)))) / (3.14159274101257324f * _S593 * _S594 * _S594) * (F32_min((1.0f), (2.0f * _S585 * (F32_min((_S586), (_S587))) / (F32_max(((F32_abs((dot_0(_S584, lobes_6.view))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S586 * _S587), (0.0000152587890625f)));
        f_1 = _S595;
    }
    else
    {
        f_1 = _S590;
    }
    return lobes_6.sheen * make_float3 (f_1 * _S586 * 2.0f * 3.14159274101257324f / lobes_6.p_sheen_velvet);
}

__device__ __forceinline__ float toonPDF(float n_i_dot_l_3, float l_dot_h_3, float n_i_dot_v_4, float alpha_11, BSDFLobes lobes_7, float eta_i_6, float eta_o_6)
{
    float _S596 = _slang_select(lobes_7.toon_glossy, l_dot_h_3,n_i_dot_l_3);
    float _S597 = (F32_acos((clamp_1(_S596, -1.0f, 1.0f))));
    float _S598;
    if(_S597 < (lobes_7.toon_a))
    {
        _S598 = 1.0f;
    }
    else
    {
        _S598 = (F32_max((1.0f - (_S597 - lobes_7.toon_a) / (F32_max((lobes_7.toon_s), (0.0000152587890625f)))), (0.0f)));
    }
    float _S599 = lobes_7.p_toon * _S598;
    float _S600 = _slang_select(lobes_7.toon_glossy, 1.0f,n_i_dot_l_3);
    float _S601 = _S599 * _S600 / lobes_7.toon_norm;
    bool _S602;
    if(lobes_7.toon_glossy)
    {
        _S602 = true;
    }
    else
    {
        _S602 = n_i_dot_l_3 > 0.0f;
    }
    float _S603 = _slang_select(_S602, _S601,0.0f);
    return _S603;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_3, float3  n_i_7, float alpha_12, BSDFMaterial material_8, BSDFLobes lobes_8)
{
    float _S604 = (F32_max((dot_0(n_i_7, l_3)), (0.0f)));
    float _S605 = _slang_select(lobes_8.toon_glossy, _S604,lobes_8.toon_view);
    return lobes_8.toon * make_float3 (_S605) / make_float3 (lobes_8.p_toon);
}

__device__ __forceinline__ float reflectPDF(float n_i_dot_l_4, float l_dot_h_4, float n_i_dot_v_5, float alpha_13, BSDFLobes lobes_9, float eta_i_7, float eta_o_7)
{
    float _S606 = vndfPDF(n_i_dot_v_5, alpha_13, lobes_9);
    float _S607 = lobes_9.p_reflect * _S606 / (4.0f * lobes_9.v_dot_h);
    bool _S608 = _S606 > 0.0f;
    float _S609 = _slang_select(_S608, _S607,0.0f);
    return _S609;
}

__device__ __forceinline__ float3  reflectBSDF(float3  l_4, float3  n_i_8, float alpha_14, BSDFMaterial material_9, BSDFLobes lobes_10)
{
    float _S610 = dot_0(n_i_8, l_4);
    float _S611 = smithG1(alpha_14, (F32_max((_S610), (0.0f))));
    bool _S612 = (lobes_10.alphas.x) > 0.0f;
    float G1_l_2;
    if(_S612)
    {
        float3  _S613 = anisotropicLocal(l_4, lobes_10.tangent, n_i_8);
        float _S614 = anisotropicG1(_S613, lobes_10.alphas);
        G1_l_2 = _S614;
    }
    else
    {
        G1_l_2 = _S611;
    }
    return make_float3 (lobes_10.reflect_weight * G1_l_2) * lobes_10.F / make_float3 (lobes_10.p_reflect);
}

__device__ __forceinline__ float3  BSDF(float3  in_dir_4, float3  out_dir_2, float3  n_8, BSDFMaterial material_10, float eta_i_8, float eta_o_8, bool refracted_2, uint random_state_4, FixedArray<float3 , 5>  * throughputs_0, FixedArray<float, 5>  * pdfs_0)
{
    float3  ggx_n_1;
    float3  _S615 = negate_0(in_dir_4);
    float _S616 = dot_0(n_8, _S615);
    float _S617 = sign_0(_S616);
    float3  _S618 = n_8 * make_float3 (_S617);
    AnisotropicFrame _S619 = anisotropicFrame(material_10, _S618);
    float _S620 = dot_0(_S618, out_dir_2);
    float _S621 = material_10.roughness;
    float _S622 = _S621 * _S621;
    SheenProfile _S623 = sheenProfile(_S615, _S618, material_10);
    float _S624 = rgb_to_greyscale(material_10.translucent);
    bool _S625 = _S624 > 0.0f;
    bool _S626 = (dot_0(n_8, out_dir_2) * _S616) < 0.0f;
    uint _S627;
    if((F32_abs((material_10.toon.x))) > 0.0f)
    {
        _S627 = 5U;
    }
    else
    {
        _S627 = 4U;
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
        float3  _S628 = make_float3 (0.0f);
        (*throughputs_0)[i_9] = _S628;
        (*pdfs_0)[i_9] = 0.0f;
        uint i_10 = i_9 + 1U;
        i_9 = i_10;
    }
    float3  _S629 = make_float3 (0.0f);
    BSDFLobes _S630 = BSDFLobes_x24init_0(0.0f, 0.0f, _S629, _S629, 0.0f, 0.0f, _S629, _S629, 0.0f, 0.0f, 0.0f, 0.0f, _S629, 0.0f, _S629, _S629, make_float2 (0.0f), 0.0f, 0.0f, _S629, 0.0f, 0.0f, 0.0f, false, 1.0f, 0.0f, _S629);
    BSDFLobes lobe_terms_0 = _S630;
    uint half_of_0 = 4294967295U;
    float3  ggx_n_2 = _S629;
    i_9 = 0U;
    for(;;)
    {
        if(i_9 < _S627)
        {
        }
        else
        {
            break;
        }
        uint _S631;
        if(i_9 == 3U)
        {
            _S631 = 4U;
        }
        else
        {
            if(i_9 == 4U)
            {
                _S631 = 6U;
            }
            else
            {
                _S631 = i_9;
            }
        }
        bool _S632 = _S631 == 0U;
        bool _S633;
        if(_S632)
        {
            _S633 = _S625;
        }
        else
        {
            _S633 = false;
        }
        bool _S634;
        if(_S633)
        {
            _S634 = _S626;
        }
        else
        {
            _S634 = _S631 == 1U;
        }
        bool _S635 = _S634 != refracted_2;
        if(_S635)
        {
            ggx_n_1 = ggx_n_2;
            uint i_11 = i_9 + 1U;
            ggx_n_2 = ggx_n_1;
            i_9 = i_11;
            continue;
        }
        uint _S636;
        if(_S631 == 6U)
        {
            _S636 = 0U;
        }
        else
        {
            if(_S631 == 4U)
            {
                _S636 = 2U;
            }
            else
            {
                _S636 = _S631;
            }
        }
        bool _S637 = _S636 != half_of_0;
        uint half_of_1;
        if(_S637)
        {
            bool _S638 = _S636 == 0U;
            if(_S638)
            {
                float3  _S639 = sampledHalf(in_dir_4, n_8, material_10, random_state_4, _S619);
                ggx_n_1 = _S639;
            }
            else
            {
                bool _S640 = _S636 == 1U;
                if(_S640)
                {
                    float3  _S641 = refractedHalf(in_dir_4, out_dir_2, n_8, eta_i_8, eta_o_8);
                    ggx_n_1 = _S641;
                }
                else
                {
                    float3  _S642 = reflectedHalf(in_dir_4, out_dir_2);
                    ggx_n_1 = _S642;
                }
            }
            float3  _S643 = negate_0(in_dir_4);
            BSDFLobes _S644 = bsdfLobes(in_dir_4, _S643, _S618, ggx_n_1, material_10, eta_i_8, eta_o_8, _S619, _S623);
            lobe_terms_0 = _S644;
            float _S645 = translucentShare(material_10);
            (&lobe_terms_0)->translucent_share = _S645;
            half_of_1 = _S636;
        }
        else
        {
            ggx_n_1 = ggx_n_2;
            half_of_1 = half_of_0;
        }
        switch(_S631)
        {
        case 0U:
            {
                float _S646 = diffusePDF(_S620, 0.0f, (F32_abs((_S616))), _S622, lobe_terms_0, eta_i_8, eta_o_8);
                (*pdfs_0)[int(0)] = _S646;
                float3  _S647 = diffuseBSDF(out_dir_2, _S618, _S622, material_10, lobe_terms_0);
                (*throughputs_0)[int(0)] = _S647;
                break;
            }
        case 1U:
            {
                float _S648 = refractPDF(_S620, dot_0(out_dir_2, ggx_n_1), (F32_abs((_S616))), _S622, lobe_terms_0, eta_i_8, eta_o_8);
                (*pdfs_0)[int(1)] = _S648;
                float3  _S649 = refractBSDF(out_dir_2, _S618, _S622, material_10, lobe_terms_0);
                (*throughputs_0)[int(1)] = _S649;
                break;
            }
        case 4U:
            {
                float _S650 = sheenVelvetPDF(_S620, 0.0f, (F32_abs((_S616))), _S622, lobe_terms_0, eta_i_8, eta_o_8);
                (*pdfs_0)[int(3)] = _S650;
                float3  _S651 = sheenVelvetBSDF(out_dir_2, _S618, _S622, material_10, lobe_terms_0);
                (*throughputs_0)[int(3)] = _S651;
                break;
            }
        case 6U:
            {
                float _S652 = toonPDF(_S620, dot_0(out_dir_2, (&lobe_terms_0)->toon_axis), (F32_abs((_S616))), _S622, lobe_terms_0, eta_i_8, eta_o_8);
                (*pdfs_0)[int(4)] = _S652;
                float3  _S653 = toonBSDF(out_dir_2, _S618, _S622, material_10, lobe_terms_0);
                (*throughputs_0)[int(4)] = _S653;
                break;
            }
        default:
            {
                float _S654 = reflectPDF(_S620, 0.0f, (F32_abs((_S616))), _S622, lobe_terms_0, eta_i_8, eta_o_8);
                (*pdfs_0)[int(2)] = _S654;
                float3  _S655 = reflectBSDF(out_dir_2, _S618, _S622, material_10, lobe_terms_0);
                (*throughputs_0)[int(2)] = _S655;
                break;
            }
        }
        half_of_0 = half_of_1;
        uint i_11 = i_9 + 1U;
        ggx_n_2 = ggx_n_1;
        i_9 = i_11;
    }
    i_9 = 0U;
    ggx_n_1 = _S629;
    for(;;)
    {
        if(i_9 < 5U)
        {
        }
        else
        {
            break;
        }
        bool _S656 = ((*pdfs_0)[i_9]) > 0.0f;
        if(_S656)
        {
            float3  f_2 = ggx_n_1 + (*throughputs_0)[i_9] * make_float3 ((*pdfs_0)[i_9]);
            ggx_n_1 = f_2;
        }
        uint i_12 = i_9 + 1U;
        i_9 = i_12;
    }
    return ggx_n_1;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_5, float3  dir_4, FKSurface * surface_1, float2  eta_1, bool is_inside_2, float pdf_0, uint random_state_5, FixedArray<float3 , 5>  * terms_0, FixedArray<float, 5>  * pdfs_1)
{
    bool _S657 = wrongSide_0(is_inside_2, false, dir_4, surface_1->geometry_n);
    float3  _S658 = BSDF(in_dir_5, dir_4, surface_1->smooth_n, surface_1->material, eta_1.x, eta_1.y, _S657, random_state_5, terms_0, pdfs_1);
    float3  _S659 = make_float3 (0.0f);
    uint i_13 = 0U;
    float3  f_3 = _S659;
    for(;;)
    {
        if(i_13 < 5U)
        {
        }
        else
        {
            break;
        }
        bool _S660 = ((*pdfs_1)[i_13]) > 0.0f;
        if(_S660)
        {
            float3  _S661 = (*terms_0)[i_13] * make_float3 ((*pdfs_1)[i_13]) / make_float3 ((*pdfs_1)[i_13] + pdf_0);
            (*terms_0)[i_13] = _S661;
            float3  f_4 = f_3 + (*terms_0)[i_13];
            f_3 = f_4;
        }
        uint i_14 = i_13 + 1U;
        i_13 = i_14;
    }
    return f_3;
}

__device__ float3  skyBSDF(float3  in_dir_6, float3  dir_5, FKSurface surface_2, float2  eta_2, bool is_inside_3, float pdf_1, uint random_state_6)
{
    FKSurface _S662 = surface_2;
    FixedArray<float3 , 5>  terms_1;
    FixedArray<float, 5>  pdfs_2;
    float3  _S663 = skyLobes_0(in_dir_6, dir_5, &_S662, eta_2, is_inside_3, pdf_1, random_state_6, &terms_1, &pdfs_2);
    return _S663;
}

static __device__ SkySample SkySample_x24init_0(float3  dir_6, float3  radiance_0, float3  color_0, uint random_state_7)
{
    SkySample _S664;
    (&_S664)->dir = dir_6;
    (&_S664)->radiance = radiance_0;
    (&_S664)->color = color_0;
    (&_S664)->random_state = random_state_7;
    return _S664;
}

static __device__ __forceinline__ SkySample sampleSky_0(FKRay * ray_0, FKSurface * surface_3, float2  eta_3, bool is_inside_4, uint init_random_state_0, uint lobe_state_0, ShadowContext * context_2)
{
    uint2  _S665 = (fcptEnvironmentCdfSize());
    uint2  _S666 = make_uint2 (1U, 0U);
    uint2  _S667 = _S665 - _S666;
    Random _S668 = pcg(init_random_state_0);
    Random _S669 = pcg(_S668.state);
    Random _S670 = pcg(_S669.state);
    Random _S671 = pcg(_S670.state);
    uint _S672 = _S667.x;
    uint _S673 = searchCDF_0(make_uint2 (_S672, 0U), make_uint2 (0U, 1U), _S667.y, _S668.value);
    uint _S674 = searchCDF_0(make_uint2 (0U, _S673), _S666, _S672, _S669.value);
    float2  _S675 = make_float2 ((float)_S667.x, (float)_S667.y);
    float2  _S676 = (make_float2 (float(_S674), float(_S673)) + make_float2 (_S670.value, _S671.value)) / _S675 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S677 = _S676.y;
    float _S678 = (F32_sin((_S677)));
    float _S679 = _S676.x;
    float3  _S680 = skyFrame_0(make_float3 (_S678 * (F32_cos((_S679))), (F32_cos((_S677))), _S678 * (F32_sin((_S679)))));
    float _S681 = environmentPdf_0(_S680);
    float3  _S682 = skyBSDF(ray_0->unit_direction, _S680, *surface_3, eta_3, is_inside_4, _S681, lobe_state_0);
    bool _S683 = !(_S681 > 0.0f);
    bool _S684;
    if(_S683)
    {
        _S684 = true;
    }
    else
    {
        _S684 = all_1(_S682 == make_float3 (0.0f));
    }
    if(_S684)
    {
        float3  _S685 = make_float3 (0.0f);
        return SkySample_x24init_0(_S680, _S685, _S685, _S671.state);
    }
    float3  _S686 = skyRadiance_0(ray_0->origin, surface_3, is_inside_4, _S680, context_2, _S671.state);
    return SkySample_x24init_0(_S680, _S686, _S682 * _S686, _S671.state);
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
    SampleBSDF _S687 = (fcptConnectHair((surface_4->hair), ((&surface_4->material)->albedo), ((&surface_4->material)->specular_tint), (in_dir_7), (light_1->dir)));
    float3  _S688 = _S687.throughput * make_float3 (_S687.pdf);
    float _S689 = light_1->density;
    float _S690 = 1.0f + _S687.pdf * _S687.pdf / (light_1->density * light_1->density);
    bool _S691;
    if(competing_0)
    {
        _S691 = _S689 > 0.0f;
    }
    else
    {
        _S691 = false;
    }
    float _S692 = _slang_select(_S691, _S690,1.0f);
    return _S688 / make_float3 (_S692) * light_1->radiance;
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_7, float3  radiance_1, float density_0, uint random_state_8)
{
    TreeSample _S693;
    (&_S693)->dir = dir_7;
    (&_S693)->radiance = radiance_1;
    (&_S693)->density = density_0;
    (&_S693)->random_state = random_state_8;
    return _S693;
}

__device__ uint pickChild(LightNode first_1, LightNode second_1, float3  p_13, float3  normal_3, float * pick_0, float * probability_3)
{
    float _S694 = importance(first_1, p_13, normal_3);
    float _S695 = importance(second_1, p_13, normal_3);
    float2  _S696 = make_float2 (_S694, _S695);
    bool _S697 = _S694 == 0.0f;
    bool _S698;
    if(_S697)
    {
        _S698 = _S695 == 0.0f;
    }
    else
    {
        _S698 = false;
    }
    if(_S698)
    {
        return 2U;
    }
    float _S699 = _S694 + _S695;
    bool _S700 = _S695 > 0.0f;
    if(_S700)
    {
        _S698 = (*pick_0 * _S699) >= _S694;
    }
    else
    {
        _S698 = false;
    }
    uint _S701 = uint(_S698);
    float _S702 = (F32_min(((*pick_0 * _S699 - float(_S701) * _S694) / _slang_vector_get_element(_S696, _S701)), (0.99999994039535522f)));
    *pick_0 = _S702;
    float _S703 = *probability_3 * (_slang_vector_get_element(_S696, _S701) / _S699);
    *probability_3 = _S703;
    return _S701;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_14, float u1_0, float u2_0)
{
    float3  _S704 = center_1 - p_14;
    float _S705 = radius_1 * radius_1 / dot_0(_S704, _S704);
    float _S706 = u1_0 * _S705 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S705), (0.0f)))))));
    float _S707 = 2.0f * u1_0;
    bool _S708 = _S705 >= 1.0f;
    float _S709 = _slang_select(_S708, _S707,_S706);
    float _S710 = (F32_sqrt(((F32_max((_S709 * (2.0f - _S709)), (0.0f))))));
    float _S711 = 6.28318548202514648f * u2_0;
    float3  _S712 = make_float3 (_S710 * (F32_cos((_S711))), 1.0f - _S709, _S710 * (F32_sin((_S711))));
    float3  _S713 = ((((_S704)) * make_float3(rnorm3df(((_S704)).x, ((_S704)).y, ((_S704)).z))));
    float3  _S714 = tangentToWorld(_S712, _S713);
    return _S714;
}

__device__ float3  pointLightRadiance(float3  color_1, float intensity_0, float radius_2)
{
    return color_1 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S715 = center_2 - ray_1->origin;
    float _S716 = dot_0(_S715, ray_1->unit_direction);
    float _S717 = dot_0(_S715, _S715) - _S716 * _S716;
    float _S718 = radius_3 * radius_3;
    bool _S719 = _S717 > _S718;
    if(_S719)
    {
        return 4.294967296e+09f;
    }
    float _S720 = (F32_sqrt((_S718 - _S717)));
    float _S721 = _S716 - _S720;
    float _S722 = _S716 + _S720;
    bool _S723 = _S721 > 0.0000152587890625f;
    bool _S724;
    if(_S723)
    {
        _S724 = _S721 < max_len_0;
    }
    else
    {
        _S724 = false;
    }
    if(_S724)
    {
        return _S721;
    }
    bool _S725 = _S722 > 0.0000152587890625f;
    if(_S725)
    {
        _S724 = _S722 < max_len_0;
    }
    else
    {
        _S724 = false;
    }
    if(_S724)
    {
        return _S722;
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

static __device__ float3  emitted_0(float3  emissive_0, float3  dir_8, float3  n_9)
{
    float _S726 = sign_0(dot_0(- dir_8, n_9));
    float3  _S727 = emissive_0 * make_float3 ((F32_max((_S726), (0.0f))));
    bool _S728 = ((true));
    float3  _S729 = _slang_select(_S728, emissive_0,_S727);
    return _S729;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_2, float3  geometry_n_1, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S730 = pcg(init_random_state_1);
    Random _S731 = pcg(_S730.state);
    Random _S732 = pcg(_S731.state);
    float3  _S733 = make_float3 (0.0f);
    TreeSample _S734 = TreeSample_x24init_0(_S733, _S733, 0.0f, _S732.state);
    TreeSample sample_0 = _S734;
    float3  _S735 = _slang_select(sided_0, _S733,smooth_n_2);
    float3  _S736 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_2;
    float pick_1 = _S730.value;
    float probability_4 = 1.0f;
    uint n_10 = 0U;
    for(;;)
    {
        uint4  _S737 = (fcptLightNode((n_10)));
        if((_S737.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S738 = (fcptLightSecond((n_10)));
        uint _S739 = n_10 + 1U;
        LightNode _S740 = (fcptLightBounds((_S739)));
        LightNode _S741 = (fcptLightBounds((_S738)));
        uint _S742 = pickChild(_S740, _S741, origin_4, _S735, &pick_1, &probability_4);
        bool _S743 = _S742 > 1U;
        if(_S743)
        {
            return sample_0;
        }
        bool _S744 = _S742 == 1U;
        uint _S745 = _slang_select(_S744, _S738,_S739);
        n_10 = _S745;
    }
    bool _S746 = n_10 == 0U;
    bool _S747;
    if(_S746)
    {
        LightNode _S748 = (fcptLightBounds((0U)));
        float _S749 = importance(_S748, origin_4, _S735);
        _S747 = !(_S749 > 0.0f);
    }
    else
    {
        _S747 = false;
    }
    if(_S747)
    {
        return sample_0;
    }
    uint4  _S750 = (fcptLightNode((n_10)));
    FKHit _S751 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    bool _S752 = (_S750.x) == 2U;
    float3  emitter_point_0;
    float3  lift_n_0;
    float3  shadow_1;
    FKHit emitter_0;
    if(_S752)
    {
        FKLight _S753 = (fcptLight((_S750.y)));
        if(sided_0)
        {
            float _S754 = sign_0(dot_0(geometry_n_1, _S753.position - origin_4));
            float3  lift_n_1 = smooth_n_2 * make_float3 (_S754);
            float3  _S755 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            emitter_point_0 = _S755;
            lift_n_0 = lift_n_1;
        }
        else
        {
            emitter_point_0 = _S736;
            lift_n_0 = smooth_n_2;
        }
        bool _S756 = (_S753.variance) == 0.0f;
        if(_S756)
        {
            float3  _S757 = _S753.position - emitter_point_0;
            float3  _S758 = ((((_S757)) * make_float3(rnorm3df(((_S757)).x, ((_S757)).y, ((_S757)).z))));
            (&sample_0)->dir = _S758;
            float3  _S759 = _S753.color * make_float3 (_S753.intensity) / make_float3 (dot_0(_S757, _S757) * probability_4);
            (&sample_0)->radiance = _S759;
            shadow_1 = _S757;
        }
        else
        {
            float3  _S760 = sampleSphere(_S753.position, _S753.variance, emitter_point_0, _S731.value, _S732.value);
            (&sample_0)->dir = _S760;
            float _S761 = sphereDensity(_S753.position, _S753.variance, emitter_point_0);
            float _S762 = probability_4 * _S761;
            (&sample_0)->density = _S762;
            float3  _S763 = pointLightRadiance(_S753.color, _S753.intensity, _S753.variance);
            float3  _S764 = _S763 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S764;
            FKRay _S765 = Ray_x24init_0(emitter_point_0, (&sample_0)->dir);
            float _S766 = raySphere_0(_S753.position, _S753.variance, &_S765, 4.294967296e+09f);
            float3  _S767 = (&sample_0)->dir * make_float3 (_S766);
            shadow_1 = _S767;
        }
        emitter_0 = _S751;
        emitter_point_0 = _S733;
    }
    else
    {
        uint _S768 = _S750.y;
        uint _S769 = (fcptTriangleOffset((_S768)));
        uint _S770 = _S769 + _S750.z;
        Matrix<float, 3, 3>  _S771 = (fcptWorldTriangle((_S768), (_S770)));
        float _S772 = (F32_sqrt((_S731.value)));
        float2  _S773 = make_float2 (_S772 * (1.0f - _S732.value), _S772 * _S732.value);
        float3  _S774 = mul_0(make_float3 (1.0f - _S772, _S773.x, _S773.y), _S771);
        if(sided_0)
        {
            float _S775 = sign_0(dot_0(geometry_n_1, _S774 - origin_4));
            float3  lift_n_2 = smooth_n_2 * make_float3 (_S775);
            float3  _S776 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            emitter_point_0 = _S776;
            lift_n_0 = lift_n_2;
        }
        else
        {
            bool _S777 = !((dot_0(smooth_n_2, _S774 - origin_4)) > 0.0f);
            if(_S777)
            {
                return sample_0;
            }
            emitter_point_0 = _S736;
            lift_n_0 = smooth_n_2;
        }
        FKHit emitter_1 = Hit_x24init_0(_S773, _S768, _S770, 0U, 0.0f);
        float3  _S778 = _S774 - emitter_point_0;
        float3  _S779 = ((((_S778)) * make_float3(rnorm3df(((_S778)).x, ((_S778)).y, ((_S778)).z))));
        (&sample_0)->dir = _S779;
        float _S780 = solidAngle(probability_4, cross_0(_S771.rows[int(1)] - _S771.rows[int(0)], _S771.rows[int(2)] - _S771.rows[int(0)]), _S778);
        (&sample_0)->density = _S780;
        bool _S781 = (fcptShadowFirst());
        bool _S782 = !_S781;
        if(_S782)
        {
            FKSurface _S783 = (fcptLightSurfaceAt((emitter_1), (_S774), (_S732.state), ((&sample_0)->dir), (context_3->depth), (length_0(_S774 - origin_4))));
            (&sample_0)->random_state = _S783.random_state;
            float3  _S784 = emitted_0(_S783.material.emissive, (&sample_0)->dir, _S783.smooth_n);
            float3  _S785 = _slang_select(_S783.skip, _S733,_S784);
            float3  _S786 = _S785 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S786;
        }
        shadow_1 = _S778;
        emitter_0 = emitter_1;
        emitter_point_0 = _S774;
    }
    FKHit _S787 = emitter_0;
    float3  _S788 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, _S732.state, &_S787);
    bool _S789 = (fcptShadowFirst());
    if(_S789)
    {
        _S747 = (emitter_0.instance_index) != 4294967295U;
    }
    else
    {
        _S747 = false;
    }
    if(_S747)
    {
        _S747 = !all_1(_S788 == _S733);
    }
    else
    {
        _S747 = false;
    }
    if(_S747)
    {
        FKSurface _S790 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (_S732.state), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S790.random_state;
        float3  _S791 = emitted_0(_S790.material.emissive, (&sample_0)->dir, _S790.smooth_n);
        float3  _S792 = _slang_select(_S790.skip, _S733,_S791);
        float3  _S793 = _S792 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S793;
    }
    float3  _S794 = (&sample_0)->radiance * _S788;
    bool _S795 = all_1(_S788 == _S733);
    float3  _S796 = _slang_select(_S795, _S733,_S794);
    (&sample_0)->radiance = _S796;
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

__device__ float powerHeuristic(float a_5, float b_1)
{
    float _S797 = 1.0f / (1.0f + b_1 / a_5 * (b_1 / a_5));
    bool _S798 = b_1 > 0.0f;
    float _S799 = _slang_select(_S798, _S797,1.0f);
    return _S799;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_1, float3  light_point_1)
{
    bool _S800 = vertex_0->none;
    if(_S800)
    {
        return 1.0f;
    }
    uint _S801 = (fcptLightSlot((*hit_1)));
    float _S802 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S801, light_point_1);
    float _S803 = powerHeuristic(vertex_0->pdf, _S802);
    return _S803;
}

static __device__ float3  environment_0(float3  dir_9, uint depth_0, uint lobe_0)
{
    uint2  _S804 = (fcptEnvironmentMapSize());
    bool _S805 = all_0(_S804 > make_uint2 (1U));
    if(_S805)
    {
        float3  _S806 = (fcptEnvMapSample((dir_9), (depth_0), (lobe_0)));
        return _S806;
    }
    float3  _S807 = (fcptAmbient());
    return _S807;
}

static __device__ bool environmentMapped_0()
{
    uint2  _S808 = (fcptEnvironmentCdfSize());
    bool _S809 = !all_0(_S808 > make_uint2 (1U));
    if(_S809)
    {
        return false;
    }
    uint2  _S810 = (fcptEnvironmentMapSize());
    return all_0(_S810 > make_uint2 (1U));
}

static __device__ float escapeWeight_0(float pdf_2, float3  dir_10)
{
    bool _S811 = pdf_2 <= 0.0f;
    bool _S812;
    if(_S811)
    {
        _S812 = true;
    }
    else
    {
        bool _S813 = environmentMapped_0();
        _S812 = !_S813;
    }
    if(_S812)
    {
        return 1.0f;
    }
    float _S814 = environmentPdf_0(dir_10);
    return pdf_2 / (pdf_2 + _S814);
}

static __device__ void restir_duplicates_0(uint3  global_invocation_id_1, uint3  local_invocation_id_0, uint local_invocation_index_3)
{
    uint2  _S815 = uint2 {global_invocation_id_1.x, global_invocation_id_1.y};
    int2  _S816 = make_int2 ((int)_S815.x, (int)_S815.y);
    uint _S817 = previousSeed_0(_S816);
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
            uint _S818 = previousSeed_0(_S816 + make_int2 (x_17, y_5));
            bool _S819 = _S818 == _S817;
            uint _S820 = _slang_select(_S819, 1U,0U);
            uint count_3 = count_2 + _S820;
            int x_18 = x_17 + int(1);
            x_17 = x_18;
            count_2 = count_3;
        }
        int y_6 = y_5 + int(1);
        y_5 = y_6;
    }
    float _S821 = float(count_2 - 1U) / 288.0f;
    bool _S822 = _S817 != 0U;
    float _S823 = _slang_select(_S822, _S821,0.0f);
    fcptStoreDuplication((_S816), (make_uint4 ((F32_asuint((_S823))), 0U, 0U, 0U)));
    return;
}

__device__ uint stream(uint seed_3, uint index_0)
{
    uint _S824 = hash(index_0);
    uint _S825 = hash(seed_3 ^ _S824);
    return _S825;
}

static __device__ float4  asfloat_0(uint4  x_19)
{
    float4  result_8;
    int i_16 = int(0);
    for(;;)
    {
        if(i_16 < int(4))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_8, i_16) = (U32_asfloat((_slang_vector_get_element(x_19, i_16))));
        i_16 = i_16 + int(1);
    }
    return result_8;
}

__device__ void offer(Selection * sel_2, Reservoir candidate_0, float3  weight_0)
{
    float _S826 = rgb_to_greyscale(weight_0);
    bool _S827 = _S826 > 0.0f;
    bool _S828;
    if(_S827)
    {
        _S828 = _S826 < 3.00000000549775576e+38f;
    }
    else
    {
        _S828 = false;
    }
    bool _S829 = !_S828;
    if(_S829)
    {
        return;
    }
    bool _S830 = sel_2->sums;
    if(_S830)
    {
        float3  _S831 = sel_2->color + weight_0;
        sel_2->color = _S831;
        return;
    }
    float _S832 = sel_2->w_sum + _S826;
    sel_2->w_sum = _S832;
    float3  _S833 = sel_2->color + weight_0;
    sel_2->color = _S833;
    Random _S834 = pcg(sel_2->random_state);
    sel_2->random_state = _S834.state;
    bool _S835 = (_S834.value * sel_2->w_sum) <= _S826;
    if(_S835)
    {
        sel_2->r = candidate_0;
    }
    return;
}

__device__ void offerShifted(Selection * sel_3, Reservoir r_3, Shift shifted_0, float mis_0)
{
    Reservoir candidate_1 = r_3;
    float3  _S836 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_1)->f = _S836;
    float _S837 = r_3.jac * shifted_0.jac;
    (&candidate_1)->jac = _S837;
    offer(sel_3, candidate_1, make_float3 (mis_0) * shifted_0.f * make_float3 (r_3.w));
    return;
}

__device__ Reservoir finalize(Selection sel_4, float c_1)
{
    Reservoir r_4 = sel_4.r;
    float _S838 = rgb_to_greyscale((&r_4)->f);
    float _S839 = sel_4.w_sum / _S838;
    bool _S840 = _S838 > 0.0f;
    float _S841 = _slang_select(_S840, _S839,0.0f);
    (&r_4)->w = _S841;
    (&r_4)->c = c_1;
    return r_4;
}

static __device__ uint2  asuint_0(float2  x_20)
{
    uint2  result_9;
    int i_17 = int(0);
    for(;;)
    {
        if(i_17 < int(2))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_9, i_17) = (F32_asuint((_slang_vector_get_element(x_20, i_17))));
        i_17 = i_17 + int(1);
    }
    return result_9;
}

static __device__ void restir_spatial_0(uint3  global_invocation_id_2)
{
    uint2  _S842 = uint2 {global_invocation_id_2.x, global_invocation_id_2.y};
    int2  _S843 = make_int2 ((int)_S842.x, (int)_S842.y);
    float3  _S844 = make_float3 (0.0f);
    FKHit _S845 = Hit_x24init_0(make_float2 (0.0f), 0U, 0U, 0U, 0.0f);
    Domain _S846 = Domain_x24init_0(_S844, _S844, &_S845, 0.0f, 0.0f);
    Domain dom_4 = _S846;
    bool _S847 = (fcptCurrentDomain((_S843), (&dom_4)));
    bool _S848 = !_S847;
    if(_S848)
    {
        Reservoir _S849 = (Reservoir{});
        fcptStoreReservoirPrevious((_S843), (_S849), ((&dom_4)->hit));
        return;
    }
    Reservoir _S850 = (fcptLoadReservoirTemporal((_S843)));
    FixedArray<int2 , 3>  partners_0;
    uint t_13 = 0U;
    uint domains_0 = 0U;
    float count_4 = 0.0f;
    float c_sum_0 = _S850.c;
    for(;;)
    {
        uint _S851 = (fcptRestirNeighbours());
        if(t_13 < _S851)
        {
        }
        else
        {
            break;
        }
        int2  _S852 = partner_0(_S843, t_13);
        partners_0[t_13] = _S852;
        Domain neighbor_0 = _S846;
        bool _S853 = (fcptCurrentDomain((_S852), (&neighbor_0)));
        if(_S853)
        {
            uint domains_1 = domains_0 | (1U << t_13);
            float count_5 = count_4 + 1.0f;
            uint4  _S854 = (fcptReservoirTemporal((_S852), (0U)));
            float c_sum_1 = c_sum_0 + (U32_asfloat((_S854.w)));
            domains_0 = domains_1;
            count_4 = count_5;
            c_sum_0 = c_sum_1;
        }
        uint t_14 = t_13 + 1U;
        t_13 = t_14;
    }
    float _S855 = _S850.c / (F32_max((count_4), (1.0f)));
    float _S856 = rgb_to_greyscale(_S850.f);
    bool _S857 = count_4 == 0.0f;
    float _S858 = _slang_select(_S857, 1.0f,0.0f);
    Selection _S859 = (Selection{});
    Selection sel_5 = _S859;
    uint _S860 = (fcptFrame());
    uint _S861 = hash(_S860);
    uint _S862 = global_invocation_id_2.x;
    uint2  _S863 = (fcptRenderSize());
    uint _S864 = stream(_S861, _S862 + _S863.x * global_invocation_id_2.y);
    uint _S865 = stream(_S864, 195U);
    (&sel_5)->random_state = _S865;
    t_13 = 0U;
    float canonical_mis_0 = _S858;
    for(;;)
    {
        uint _S866 = (fcptRestirNeighbours());
        if(t_13 < _S866)
        {
        }
        else
        {
            break;
        }
        int2  _S867 = partners_0[t_13];
        bool _S868 = ((domains_0 >> t_13) & 1U) != 0U;
        if(_S868)
        {
            Reservoir _S869 = (fcptLoadReservoirTemporal((_S867)));
            uint4  _S870 = (fcptShiftData((_S867), (t_13)));
            float4  _S871 = asfloat_0(_S870);
            uint4  _S872 = (fcptShiftData((_S843), (t_13)));
            float4  _S873 = asfloat_0(_S872);
            float _S874 = (_S869.c + _S855) / c_sum_0;
            bool _S875 = _S856 > 0.0f;
            float canonical_mis_1;
            if(_S875)
            {
                float _S876 = _S874 * _S855 * _S856;
                float _S877 = _S855 * _S856;
                float _S878 = rgb_to_greyscale(float3 {_S873.x, _S873.y, _S873.z});
                float canonical_mis_2 = canonical_mis_0 + _S876 / (_S877 + _S869.c * _S878);
                canonical_mis_1 = canonical_mis_2;
            }
            else
            {
                canonical_mis_1 = canonical_mis_0;
            }
            float _S879 = rgb_to_greyscale(_S869.f);
            float3  _S880 = float3 {_S871.x, _S871.y, _S871.z};
            Shift _S881 = Shift_x24init_0(_S880, _S871.w);
            float _S882 = _S874 * _S869.c * _S879;
            float _S883 = _S869.c * _S879;
            float _S884 = rgb_to_greyscale(_S880);
            offerShifted(&sel_5, _S869, _S881, _S882 / (_S883 + _S855 * _S884));
            canonical_mis_0 = canonical_mis_1;
        }
        uint t_15 = t_13 + 1U;
        t_13 = t_15;
    }
    offerShifted(&sel_5, _S850, Shift_x24init_0(_S850.f, 1.0f), canonical_mis_0);
    Reservoir _S885 = finalize(sel_5, c_sum_0);
    fcptStoreReservoirPrevious((_S843), (_S885), ((&dom_4)->hit));
    fcptStorePreviousLayer((_S843), (5U), (make_uint4 (asuint_0((&(&dom_4)->hit)->uv).x, asuint_0((&(&dom_4)->hit)->uv).y, 0U, 0U)));
    fcptAddColor((_S843), (make_float4 ((&sel_5)->color.x, (&sel_5)->color.y, (&sel_5)->color.z, 0.0f)));
    return;
}

static __device__ uint3  asuint_1(float3  x_21)
{
    uint3  result_10;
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
        *_slang_vector_get_element_ptr(&result_10, i_18) = (F32_asuint((_slang_vector_get_element(x_21, i_18))));
        i_18 = i_18 + int(1);
    }
    return result_10;
}

static __device__ void restir_shift_0(uint3  workgroup_id_1, uint local_invocation_index_4)
{
    uint _S886 = queuedShift_0(workgroup_id_1, local_invocation_index_4);
    bool _S887 = _S886 != 4294967295U;
    if(_S887)
    {
        uint2  _S888 = make_uint2 (_S886, _S886 >> 14U) & make_uint2 (16383U);
        int2  _S889 = make_int2 ((int)_S888.x, (int)_S888.y);
        ShiftJob _S890 = (ShiftJob{});
        ShiftJob shift_job_0 = _S890;
        Shift _S891 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
        uint _S892 = _S886 >> 28U;
        bool _S893 = spatialJob_0(_S889, _S892, &shift_job_0, true);
        Shift shifted_1;
        if(_S893)
        {
            Domain _S894 = (&shift_job_0)->dom;
            Reservoir _S895 = (&shift_job_0)->r;
            Shift _S896 = passShift_0(&_S894, &_S895);
            shifted_1 = _S896;
        }
        else
        {
            shifted_1 = _S891;
        }
        fcptStoreShiftData((_S889), (_S892), (make_uint4 (asuint_1(shifted_1.f).x, asuint_1(shifted_1.f).y, asuint_1(shifted_1.f).z, (F32_asuint((shifted_1.jac))))));
    }
    return;
}

static __device__ void restir_prepass_0(uint3  global_invocation_id_3, uint local_invocation_index_5)
{
    uint2  _S897 = uint2 {global_invocation_id_3.x, global_invocation_id_3.y};
    int2  _S898 = make_int2 ((int)_S897.x, (int)_S897.y);
    FixedArray<uint, 3>  _S899;
    spatialBins_0(_S898, &_S899);
    FixedArray<uint, 3>  _S900 = _S899;
    uint t_16 = 0U;
    for(;;)
    {
        if(t_16 < 3U)
        {
        }
        else
        {
            break;
        }
        bool _S901 = (_S900[t_16]) == 40U;
        if(_S901)
        {
            fcptStoreShiftData((_S898), (t_16), (make_uint4 (0U)));
        }
        uint t_17 = t_16 + 1U;
        t_16 = t_17;
    }
    FixedArray<uint, 3>  _S902 = _S900;
    queueShifts_0(_S898, &_S902, global_invocation_id_3, local_invocation_index_5);
    return;
}

static __device__ void restir_count_0(uint3  global_invocation_id_4, uint local_invocation_index_6)
{
    uint2  _S903 = uint2 {global_invocation_id_4.x, global_invocation_id_4.y};
    int2  _S904 = make_int2 ((int)_S903.x, (int)_S903.y);
    FixedArray<uint, 3>  _S905;
    spatialBins_0(_S904, &_S905);
    FixedArray<uint, 3>  _S906 = _S905;
    countShifts_0(&_S906, local_invocation_index_6);
    return;
}

static __device__ void restir_temporal_shift_0(uint3  workgroup_id_2, uint local_invocation_index_7)
{
    uint _S907 = queuedShift_0(workgroup_id_2, local_invocation_index_7);
    bool _S908 = _S907 != 4294967295U;
    if(_S908)
    {
        uint2  _S909 = make_uint2 (_S907, _S907 >> 14U) & make_uint2 (16383U);
        int2  _S910 = make_int2 ((int)_S909.x, (int)_S909.y);
        int2  _S911 = storedNeighbor_0(_S910);
        uint _S912 = _S907 >> 28U;
        Shift _S913 = temporalShiftAt_0(_S910, _S911, _S912);
        fcptStoreTemporalShift((_S910), (_S912), (make_uint4 (asuint_1(_S913.f).x, asuint_1(_S913.f).y, asuint_1(_S913.f).z, (F32_asuint((_S913.jac))))));
    }
    return;
}

static __device__ void restir_temporal_prepass_0(uint3  global_invocation_id_5, uint local_invocation_index_8)
{
    uint2  _S914 = uint2 {global_invocation_id_5.x, global_invocation_id_5.y};
    int2  _S915 = make_int2 ((int)_S914.x, (int)_S914.y);
    FixedArray<uint, 3>  _S916;
    temporalBins_0(_S915, &_S916);
    FixedArray<uint, 3>  _S917 = _S916;
    uint t_18 = 0U;
    for(;;)
    {
        if(t_18 < 2U)
        {
        }
        else
        {
            break;
        }
        bool _S918 = (_S917[t_18]) == 40U;
        if(_S918)
        {
            fcptStoreTemporalShift((_S915), (t_18), (make_uint4 (0U)));
        }
        uint t_19 = t_18 + 1U;
        t_18 = t_19;
    }
    FixedArray<uint, 3>  _S919 = _S917;
    queueShifts_0(_S915, &_S919, global_invocation_id_5, local_invocation_index_8);
    return;
}

static __device__ void restir_temporal_count_0(uint3  global_invocation_id_6, uint local_invocation_index_9)
{
    uint2  _S920 = uint2 {global_invocation_id_6.x, global_invocation_id_6.y};
    int2  _S921 = make_int2 ((int)_S920.x, (int)_S920.y);
    bool _S922 = (fcptSceneUnchanged());
    bool _S923 = !_S922;
    bool _S924;
    if(_S923)
    {
        uint2  _S925 = (fcptRenderSize());
        int2  _S926 = make_int2 ((int)_S925.x, (int)_S925.y);
        _S924 = all_0(_S921 < _S926);
    }
    else
    {
        _S924 = false;
    }
    if(_S924)
    {
        Reservoir _S927 = (fcptLoadReservoirInitial((_S921)));
        int2  _S928 = sampleNeighbor_0(_S921, _S927.seed);
        fcptStoreTemporalNeighbor((_S921), (_S928));
    }
    FixedArray<uint, 3>  _S929;
    temporalBins_0(_S921, &_S929);
    FixedArray<uint, 3>  _S930 = _S929;
    countShifts_0(&_S930, local_invocation_index_9);
    return;
}

static __device__ float interpolate_0(float a_6, float b_2, float t_20)
{
    return a_6 + (b_2 - a_6) * t_20;
}

static __device__ void restir_temporal_0(uint3  global_invocation_id_7)
{
    uint2  _S931 = uint2 {global_invocation_id_7.x, global_invocation_id_7.y};
    int2  _S932 = make_int2 ((int)_S931.x, (int)_S931.y);
    float3  _S933 = make_float3 (0.0f);
    FKHit _S934 = Hit_x24init_0(make_float2 (0.0f), 0U, 0U, 0U, 0.0f);
    Domain _S935 = Domain_x24init_0(_S933, _S933, &_S934, 0.0f, 0.0f);
    Domain dom_5 = _S935;
    bool _S936 = (fcptCurrentDomain((_S932), (&dom_5)));
    bool _S937 = !_S936;
    if(_S937)
    {
        Reservoir _S938 = (Reservoir{});
        fcptStoreReservoirTemporal((_S932), (_S938), ((&dom_5)->hit));
        return;
    }
    Reservoir _S939 = (fcptLoadReservoirInitial((_S932)));
    bool _S940 = (fcptTemporalQueued());
    bool _S941 = (fcptSceneUnchanged());
    bool _S942;
    if(_S941)
    {
        _S942 = true;
    }
    else
    {
        _S942 = !_S940;
    }
    int2  _S943;
    if(_S942)
    {
        int2  _S944 = sampleNeighbor_0(_S932, _S939.seed);
        _S943 = _S944;
    }
    else
    {
        int2  _S945 = (fcptLoadTemporalNeighbor((_S932)));
        _S943 = _S945;
    }
    bool _S946 = (_S943.x) >= int(0);
    Reservoir r_5;
    if(_S946)
    {
        Reservoir _S947 = (fcptLoadReservoirPrevious((_S943)));
        float _S948 = (F32_min((_S947.c), (20.0f)));
        uint _S949 = (fcptRestirDecorrelation());
        bool _S950 = _S949 == 1U;
        float c_t_0;
        if(_S950)
        {
            uint4  _S951 = (fcptDuplication((_S943)));
            float _S952 = (U32_asfloat((_S951.x)));
            float _S953 = interpolate_0(20.0f, 1.0f, (F32_pow((_S952), (0.10000000149011612f))));
            float _S954 = (F32_min((_S947.c), (_S953)));
            c_t_0 = _S954;
        }
        else
        {
            c_t_0 = _S948;
        }
        bool _S955 = (fcptSceneUnchanged());
        float4  _S956 = make_float4 (_S947.f.x, _S947.f.y, _S947.f.z, 1.0f);
        bool _S957 = !_S955;
        if(_S957)
        {
            _S942 = _S940;
        }
        else
        {
            _S942 = false;
        }
        float4  to_current_0;
        if(_S942)
        {
            uint4  _S958 = (fcptTemporalShift((_S932), (0U)));
            float4  _S959 = asfloat_0(_S958);
            to_current_0 = _S959;
        }
        else
        {
            if(_S957)
            {
                _S942 = !_S940;
            }
            else
            {
                _S942 = false;
            }
            if(_S942)
            {
                Shift _S960 = temporalShiftAt_0(_S932, _S943, 0U);
                float4  _S961 = make_float4 (_S960.f.x, _S960.f.y, _S960.f.z, _S960.jac);
                to_current_0 = _S961;
            }
            else
            {
                to_current_0 = _S956;
            }
        }
        Domain own_1 = _S935;
        if(_S955)
        {
            _S942 = true;
        }
        else
        {
            bool _S962 = (fcptPreviousScenes());
            bool _S963 = !_S962;
            if(_S963)
            {
                _S942 = (_S939.w) > 0.0f;
            }
            else
            {
                _S942 = false;
            }
            if(_S942)
            {
                bool _S964 = (fcptStoredDomainInitial((_S932), (_S939.seed), (&own_1)));
                _S942 = _S964;
            }
            else
            {
                _S942 = false;
            }
            if(_S942)
            {
                Domain _S965 = (fcptPreviousDomain((_S943), (_S939.seed)));
                Domain _S966 = _S965;
                Domain _S967 = own_1;
                bool _S968 = sameDomain_0(&_S966, &_S967);
                _S942 = _S968;
            }
            else
            {
                _S942 = false;
            }
        }
        float4  _S969 = make_float4 (_S939.f.x, _S939.f.y, _S939.f.z, 1.0f);
        bool _S970 = !_S942;
        if(_S970)
        {
            _S942 = _S940;
        }
        else
        {
            _S942 = false;
        }
        float4  to_previous_0;
        if(_S942)
        {
            uint4  _S971 = (fcptTemporalShift((_S932), (1U)));
            float4  _S972 = asfloat_0(_S971);
            to_previous_0 = _S972;
        }
        else
        {
            if(_S970)
            {
                _S942 = !_S940;
            }
            else
            {
                _S942 = false;
            }
            if(_S942)
            {
                Shift _S973 = temporalShiftAt_0(_S932, _S943, 1U);
                float4  _S974 = make_float4 (_S973.f.x, _S973.f.y, _S973.f.z, _S973.jac);
                to_previous_0 = _S974;
            }
            else
            {
                to_previous_0 = _S969;
            }
        }
        float _S975 = rgb_to_greyscale(_S939.f);
        float _S976 = rgb_to_greyscale(_S947.f);
        Selection _S977 = (Selection{});
        Selection sel_6 = _S977;
        uint _S978 = (fcptFrame());
        uint _S979 = hash(_S978);
        uint _S980 = global_invocation_id_7.x;
        uint2  _S981 = (fcptRenderSize());
        uint _S982 = stream(_S979, _S980 + _S981.x * global_invocation_id_7.y);
        uint _S983 = stream(_S982, 194U);
        (&sel_6)->random_state = _S983;
        float _S984 = _S939.c * _S975;
        float4  _S985 = to_previous_0;
        float _S986 = rgb_to_greyscale(float3 {_S985.x, _S985.y, _S985.z});
        float _S987 = _S984 / (_S984 + c_t_0 * _S986);
        float _S988 = c_t_0 * _S976;
        float4  _S989 = to_current_0;
        float3  _S990 = float3 {_S989.x, _S989.y, _S989.z};
        float _S991 = rgb_to_greyscale(_S990);
        float _S992 = _S988 / (_S988 + _S939.c * _S991);
        float2  _S993 = make_float2 (_S987, _S992);
        offerShifted(&sel_6, _S939, Shift_x24init_0(_S939.f, 1.0f), _S987);
        offerShifted(&sel_6, _S947, Shift_x24init_0(_S990, to_current_0.w), _S992);
        Reservoir _S994 = finalize(sel_6, _S939.c + c_t_0);
        r_5 = _S994;
    }
    else
    {
        r_5 = _S939;
    }
    fcptStoreReservoirTemporal((_S932), (r_5), ((&dom_5)->hit));
    return;
}

static __device__ void restir_initial_0(uint3  global_invocation_id_8)
{
    uint2  _S995 = uint2 {global_invocation_id_8.x, global_invocation_id_8.y};
    int2  _S996 = make_int2 ((int)_S995.x, (int)_S995.y);
    float3  _S997 = make_float3 (0.0f);
    float2  _S998 = make_float2 (0.0f);
    FKHit _S999 = Hit_x24init_0(_S998, 0U, 0U, 0U, 0.0f);
    Domain _S1000 = Domain_x24init_0(_S997, _S997, &_S999, 0.0f, 0.0f);
    Domain dom_6 = _S1000;
    bool _S1001 = (fcptCurrentDomain((_S996), (&dom_6)));
    bool _S1002 = !_S1001;
    if(_S1002)
    {
        Reservoir _S1003 = (Reservoir{});
        fcptStoreReservoirInitial((_S996), (_S1003), ((&dom_6)->hit));
        return;
    }
    uint _S1004 = (fcptFrame());
    uint _S1005 = hash(_S1004);
    uint _S1006 = global_invocation_id_8.x;
    uint2  _S1007 = (fcptRenderSize());
    uint _S1008 = stream(_S1005, _S1006 + _S1007.x * global_invocation_id_8.y);
    Selection _S1009 = (Selection{});
    Selection initial_0 = _S1009;
    uint _S1010 = stream(_S1008, 193U);
    (&initial_0)->random_state = _S1010;
    bool _S1011 = (fcptRestirUsed());
    bool _S1012 = !_S1011;
    (&initial_0)->sums = _S1012;
    uint _S1013 = stream(_S1008, 0U);
    (&(&initial_0)->r)->seed = _S1013;
    FKHit _S1014 = Hit_x24init_0(_S998, 4294967295U, 0U, 0U, 0.0f);
    uint _S1015 = (fcptSamples());
    float _S1016 = 1.0f / float(_S1015);
    FKHit hit_2 = _S1014;
    uint i_19 = 0U;
    float3  seen_0 = _S997;
    for(;;)
    {
        uint _S1017 = (fcptSamples());
        if(i_19 < _S1017)
        {
        }
        else
        {
            break;
        }
        Reservoir _S1018 = (Reservoir{});
        Reservoir r_6 = _S1018;
        uint _S1019 = stream(_S1008, i_19);
        (&r_6)->seed = _S1019;
        Domain path_0 = _S1000;
        bool _S1020 = (fcptStoredDomainInitial((_S996), ((&r_6)->seed), (&path_0)));
        bool _S1021 = !_S1020;
        if(_S1021)
        {
            float3  _S1022 = (fcptMissed((_S996), (path_0), (_S1016)));
            float3  seen_1 = seen_0 + _S1022;
            seen_0 = seen_1;
            uint i_20 = i_19 + 1U;
            i_19 = i_20;
            continue;
        }
        Domain _S1023 = path_0;
        Reservoir _S1024 = r_6;
        Shift _S1025 = passWalk_0(&_S1023, &_S1024, false, _S1016, &initial_0);
        bool _S1026 = ((&(&initial_0)->r)->seed) == ((&r_6)->seed);
        FKHit hit_3;
        if(_S1026)
        {
            FKHit _S1027 = (&path_0)->hit;
            hit_3 = _S1027;
        }
        else
        {
            hit_3 = hit_2;
        }
        hit_2 = hit_3;
        uint i_20 = i_19 + 1U;
        i_19 = i_20;
    }
    uint _S1028 = (fcptSamples());
    float3  seen_2 = seen_0 + (&initial_0)->glow / make_float3 (float(_S1028));
    float3  _S1029 = seen_2 + (&initial_0)->color;
    bool _S1030 = (&initial_0)->sums;
    float3  _S1031 = _slang_select(_S1030, _S1029,seen_2);
    fcptAddColor((_S996), (make_float4 (_S1031.x, _S1031.y, _S1031.z, 1.0f)));
    Reservoir _S1032 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S996), (_S1032), (hit_2));
    return;
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_3, float3  origin_5, float3  smooth_n_3, float3  start_6)
{
    NEEVertex _S1033;
    (&_S1033)->none = none_0;
    (&_S1033)->pdf = pdf_3;
    (&_S1033)->origin = origin_5;
    (&_S1033)->smooth_n = smooth_n_3;
    (&_S1033)->start = start_6;
    return _S1033;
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
    Vertex _S1034;
    (&_S1034)->rough = rough_0;
    (&_S1034)->lobe = lobe_1;
    (&_S1034)->pdf = pdf_4;
    (&_S1034)->cos = cos_0;
    (&_S1034)->inside = inside_0;
    return _S1034;
}

static __device__ float3  exp_0(float3  x_22)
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
        *_slang_vector_get_element_ptr(&result_11, i_21) = (F32_exp((_slang_vector_get_element(x_22, i_21))));
        i_21 = i_21 + int(1);
    }
    return result_11;
}

static __device__ float3  flightWeight_0(float3  scatter_0, float3  extinction_0, float sigma_0, float distance_2, bool scatters_0)
{
    float3  _S1035 = exp_0((make_float3 (sigma_0) - extinction_0) * make_float3 (distance_2));
    float3  _S1036 = scatter_0 * _S1035 / make_float3 (sigma_0);
    float3  _S1037 = _slang_select(scatters_0, _S1036,_S1035);
    return _S1037;
}

static __device__ uint arrivalLobe_0(uint b_3, uint prev_lobe_0)
{
    bool _S1038 = b_3 > 0U;
    uint _S1039 = _slang_select(_S1038, prev_lobe_0,3U);
    return _S1039;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_0, uint depth_1, uint lobe_2, bool surface_5, float length_2, float width_1, FKHit * own_2, bool fiber_0)
{
    ShadowContext _S1040;
    (&_S1040)->extinction_behind = extinction_behind_0;
    (&_S1040)->extinction_front = extinction_front_0;
    (&_S1040)->fillings = fillings_0;
    (&_S1040)->side = side_0;
    (&_S1040)->depth = depth_1;
    (&_S1040)->lobe = lobe_2;
    (&_S1040)->surface = surface_5;
    (&_S1040)->length = length_2;
    (&_S1040)->width = width_1;
    (&_S1040)->own = *own_2;
    (&_S1040)->fiber = fiber_0;
    return _S1040;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1041 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1041)
    {
        return 0.07957746833562851f;
    }
    float _S1042 = g_0 * g_0;
    float _S1043 = 1.0f + _S1042 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1042) * 0.25f * 0.31830987334251404f / (_S1043 * (F32_sqrt((_S1043))));
}

__device__ float3  safeDivide(float3  a_7, float3  b_4)
{
    float3  _S1044 = a_7 / b_4;
    float3  _S1045 = make_float3 (0.0f);
    bool3  _S1046 = b_4 == _S1045;
    float3  _S1047 = _slang_select(_S1046, _S1045,_S1044);
    return _S1047;
}

static __device__ uint insertBits_0(uint e_2, uint newbits_0, uint offset_1, uint count_6)
{
    uint _S1048 = (1U << count_6) - 1U;
    return (e_2 & (~(_S1048 << offset_1))) | ((newbits_0 & _S1048) << offset_1);
}

__device__ Reservoir withEnd(Reservoir r_7, uint end_type_0, uint end_0, float3  f_5)
{
    Reservoir candidate_2 = r_7;
    uint _S1049 = insertBits_0(r_7.path, end_0, 0U, 5U);
    uint _S1050 = insertBits_0(_S1049, end_type_0, 12U, 3U);
    (&candidate_2)->path = _S1050;
    (&candidate_2)->f = f_5;
    return candidate_2;
}

__device__ float survivalProbability(float3  throughput_0, float density_1)
{
    return (F32_min(((F32_max(((F32_max((throughput_0.x), ((F32_max((throughput_0.y), (throughput_0.z)))))) / density_1), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_9)
{
    Random _S1051 = pcg(random_state_9);
    Random _S1052 = pcg(_S1051.state);
    float _S1053 = 1.0f - 2.0f * _S1051.value;
    float _S1054 = (F32_sqrt(((F32_max((1.0f - _S1053 * _S1053), (0.0f))))));
    float _S1055 = 6.28318548202514648f * _S1052.value;
    return make_float3 (_S1054 * (F32_cos((_S1055))), _S1054 * (F32_sin((_S1055))), _S1053);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_11, uint random_state_10, float * pdf_5)
{
    bool _S1056 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1056)
    {
        *pdf_5 = 0.07957746833562851f;
        float3  _S1057 = isotropic_0(random_state_10);
        return _S1057;
    }
    Random _S1058 = pcg(random_state_10);
    Random _S1059 = pcg(_S1058.state);
    float _S1060 = g_1 * g_1;
    float _S1061 = 2.0f * g_1;
    float _S1062 = (1.0f - _S1060) / (1.0f - g_1 + _S1061 * _S1058.value);
    float _S1063 = clamp_1((1.0f + _S1060 - _S1062 * _S1062) / _S1061, -1.0f, 1.0f);
    float _S1064 = (F32_sqrt(((F32_max((1.0f - _S1063 * _S1063), (0.0f))))));
    float _S1065 = 6.28318548202514648f * _S1059.value;
    float _S1066 = phaseHG_0(g_1, _S1063);
    *pdf_5 = _S1066;
    float3  _S1067 = tangentToWorld(make_float3 (_S1064 * (F32_cos((_S1065))), _S1063, _S1064 * (F32_sin((_S1065)))), dir_11);
    float3  _S1068 = ((((_S1067)) * make_float3(rnorm3df(((_S1067)).x, ((_S1067)).y, ((_S1067)).z))));
    return _S1068;
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_0, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_2, float velvet_0, float3  toon_2)
{
    BSDFMaterial _S1069;
    (&_S1069)->albedo = albedo_1;
    (&_S1069)->emissive = emissive_1;
    (&_S1069)->roughness = roughness_0;
    (&_S1069)->metallic = metallic_0;
    (&_S1069)->transmission = transmission_0;
    (&_S1069)->ior = ior_0;
    (&_S1069)->absorption = absorption_0;
    (&_S1069)->specular_tint = specular_tint_0;
    (&_S1069)->specular_level = specular_level_0;
    (&_S1069)->translucent = translucent_0;
    (&_S1069)->sheen = sheen_2;
    (&_S1069)->sheen_roughness = sheen_roughness_0;
    (&_S1069)->anisotropy = anisotropy_0;
    (&_S1069)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1069)->tangent = tangent_2;
    (&_S1069)->velvet = velvet_0;
    (&_S1069)->toon = toon_2;
    return _S1069;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1070;
    (&_S1070)->scatter = scatter_1;
    (&_S1070)->extinction = extinction_1;
    (&_S1070)->g = g_2;
    return _S1070;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_4, float3  geometry_n_2, float geometry_offset_2, BSDFMaterial * material_11, bool skip_0, uint random_state_11, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0)
{
    FKSurface _S1071;
    (&_S1071)->smooth_n = smooth_n_4;
    (&_S1071)->geometry_n = geometry_n_2;
    (&_S1071)->geometry_offset = geometry_offset_2;
    (&_S1071)->material = *material_11;
    (&_S1071)->skip = skip_0;
    (&_S1071)->random_state = random_state_11;
    (&_S1071)->coverage = coverage_0;
    (&_S1071)->encloses = encloses_0;
    (&_S1071)->volume = *volume_0;
    (&_S1071)->fills = fills_0;
    (&_S1071)->hair = hair_0;
    return _S1071;
}

static __device__ FKSurface emitting_0(FKSurface * surface_6, bool top_0)
{
    FKSurface lower_0 = *surface_6;
    float3  _S1072 = (&surface_6->material)->emissive;
    float3  _S1073 = make_float3 (0.0f);
    bool _S1074 = !top_0;
    float3  _S1075 = _slang_select(_S1074, _S1073,_S1072);
    (&(&lower_0)->material)->emissive = _S1075;
    return lower_0;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_7, float u_1)
{
    float _S1076 = surface_7->coverage;
    bool _S1077 = u_1 < _S1076;
    if(_S1077)
    {
        return *surface_7;
    }
    float3  _S1078 = make_float3 (0.0f);
    float3  _S1079 = make_float3 (1.0f);
    BSDFMaterial _S1080 = Material_x24init_0(_S1078, _S1078, 0.0f, 0.0f, 0.0f, 0.0f, _S1078, _S1079, 1.0f, _S1078, _S1078, 0.5f, 0.0f, 0.0f, _S1078, 0.0f, _S1078);
    BSDFMaterial material_12 = _S1080;
    (&material_12)->albedo = _S1079;
    (&material_12)->emissive = (&surface_7->material)->emissive;
    (&material_12)->transmission = 1.0f;
    (&material_12)->ior = 1.0f;
    (&material_12)->absorption = (&surface_7->material)->absorption;
    FKSurface through_0 = *surface_7;
    (&through_0)->material = material_12;
    return through_0;
}

__device__ float facingSign(float transmission_1, float3  face_0, float3  direction_0)
{
    bool _S1081 = transmission_1 > 0.0f;
    bool _S1082;
    if(_S1081)
    {
        _S1082 = true;
    }
    else
    {
        _S1082 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1083 = _slang_select(_S1082, 1.0f,-1.0f);
    return _S1083;
}

static __device__ bool arrivesBehind_0(float3  dir_12, float3  n_11)
{
    return (dot_0(dir_12, n_11)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_8, float3  dir_13)
{
    float3  _S1084 = surface_8->geometry_n;
    float _S1085 = facingSign((&surface_8->material)->transmission, surface_8->geometry_n, dir_13);
    FKSurface faced_0 = *surface_8;
    float3  _S1086 = surface_8->smooth_n * make_float3 (_S1085);
    (&faced_0)->smooth_n = _S1086;
    float3  _S1087 = _S1084 * make_float3 (_S1085);
    (&faced_0)->geometry_n = _S1087;
    return faced_0;
}

static __device__ float3  max_0(float3  x_23, float3  y_7)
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
        *_slang_vector_get_element_ptr(&result_12, i_22) = (F32_max((_slang_vector_get_element(x_23, i_22)), (_slang_vector_get_element(y_7, i_22))));
        i_22 = i_22 + int(1);
    }
    return result_12;
}

static __device__ float3  log_0(float3  x_24)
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
        *_slang_vector_get_element_ptr(&result_13, i_23) = (F32_log((_slang_vector_get_element(x_24, i_23))));
        i_23 = i_23 + int(1);
    }
    return result_13;
}

__device__ float3  beerLambert(float distance_3, float3  absorption_1)
{
    float3  _S1088 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_3) * log_0(_S1088));
}

__device__ float2  vertexEta(BSDFMaterial material_13, float n_dot_v_0)
{
    bool _S1089 = n_dot_v_0 < 0.0f;
    float _S1090 = _slang_select(_S1089, material_13.ior,1.0f);
    float _S1091 = _slang_select(_S1089, 1.0f,material_13.ior);
    return make_float2 (_S1090, _S1091);
}

__device__ bool neeDecision(BSDFMaterial material_14, float n_dot_v_1, float eta_i_9, float eta_o_9)
{
    float _S1092 = fresnel((F32_abs((n_dot_v_1))), eta_i_9, eta_o_9);
    float3  _S1093 = mix_0(make_float3 (_S1092), material_14.albedo, material_14.metallic);
    float _S1094 = rgb_to_greyscale(_S1093);
    float _S1095 = (F32_max(((1.0f - _S1094) * (1.0f - material_14.metallic) * (1.0f - material_14.transmission)), (0.0f)));
    bool _S1096 = _S1095 > 0.03999999910593033f;
    bool _S1097;
    if(_S1096)
    {
        _S1097 = true;
    }
    else
    {
        _S1097 = (material_14.roughness) > 0.10000000149011612f;
    }
    return _S1097;
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_15)
{
    float _S1098 = rgb_to_greyscale(material_15->translucent);
    return _S1098 > 0.0f;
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
    MediumSides _S1099;
    (&_S1099)->behind = *behind_0;
    (&_S1099)->front = *front_0;
    (&_S1099)->fillings = fillings_1;
    (&_S1099)->face = face_1;
    return _S1099;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_9, FKMedium * medium_0, uint filling_0, float3  dir_14, FKMedium * outside_0)
{
    float3  _S1100 = surface_9->geometry_n;
    MediumSides _S1101 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_9->geometry_n);
    MediumSides sides_0 = _S1101;
    bool _S1102 = surface_9->encloses;
    if(_S1102)
    {
        (&sides_0)->behind = surface_9->volume;
        *&((&(&sides_0)->fillings)->x) = surface_9->fills;
        bool _S1103 = (dot_0(dir_14, _S1100)) > 0.0f;
        if(_S1103)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_10, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_15, uint depth_2, uint lobe_3, float length_3, float width_2, FKHit * own_3, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1104 = surface_10->geometry_n;
    ShadowContext _S1105 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_10->geometry_n, depth_2, lobe_3, true, length_3, width_2, own_3, fiber_1);
    bool _S1106 = surface_10->encloses;
    ShadowContext context_4;
    if(_S1106)
    {
        FKSurface faced_1 = *surface_10;
        float3  _S1107 = - _S1104;
        float3  _S1108 = _slang_select(turned_0, _S1107,_S1104);
        (&faced_1)->geometry_n = _S1108;
        FKMedium _S1109 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1110 = faced_1;
        FKMedium _S1111 = _S1109;
        MediumSides _S1112 = mediumSides_0(&_S1110, &_S1111, filling_1, dir_15, outside_1);
        ShadowContext _S1113 = ShadowContext_x24init_0(_S1112.behind.extinction, _S1112.front.extinction, _S1112.fillings, _S1104, depth_2, lobe_3, true, length_3, width_2, own_3, fiber_1);
        if(turned_0)
        {
            uint2  _S1114 = _S1112.fillings;
            ShadowContext _S1115 = ShadowContext_x24init_0(_S1112.front.extinction, _S1112.behind.extinction, uint2 {_S1114.y, _S1114.x}, _S1104, depth_2, lobe_3, true, length_3, width_2, own_3, fiber_1);
            context_4 = _S1115;
        }
        else
        {
            context_4 = _S1113;
        }
    }
    else
    {
        context_4 = _S1105;
    }
    return context_4;
}

static __device__ bool any_1(bool3  x_25)
{
    bool result_14 = false;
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
        if(result_14)
        {
            result_14 = true;
        }
        else
        {
            result_14 = (bool((_slang_vector_get_element(x_25, i_24))));
        }
        i_24 = i_24 + int(1);
    }
    return result_14;
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_8, TreeSample * light_2, float3  smooth_n_5, float3  geometry_n_3, BSDFMaterial * material_16, float eta_i_10, float eta_o_10, bool competing_1, uint random_state_12)
{
    float3  _S1116 = light_2->dir;
    bool _S1117 = (dot_0(geometry_n_3, - in_dir_8) * dot_0(geometry_n_3, light_2->dir)) <= 0.0f;
    FixedArray<float3 , 5>  throughputs_1;
    FixedArray<float, 5>  pdfs_3;
    float3  _S1118 = BSDF(in_dir_8, _S1116, smooth_n_5, *material_16, eta_i_10, eta_o_10, _S1117, random_state_12, &throughputs_1, &pdfs_3);
    bool _S1119 = !competing_1;
    bool _S1120;
    if(_S1119)
    {
        _S1120 = true;
    }
    else
    {
        _S1120 = (light_2->density) == 0.0f;
    }
    if(_S1120)
    {
        return _S1118 * light_2->radiance;
    }
    float3  _S1121 = make_float3 (0.0f);
    uint i_25 = 0U;
    float3  weighted_0 = _S1121;
    for(;;)
    {
        if(i_25 < 5U)
        {
        }
        else
        {
            break;
        }
        bool _S1122 = (pdfs_3[i_25]) > 0.0f;
        if(_S1122)
        {
            float _S1123 = light_2->density;
            float _S1124 = pdfs_3[i_25] / light_2->density;
            float3  weighted_1 = weighted_0 + throughputs_1[i_25] * make_float3 (pdfs_3[i_25]) / make_float3 (_S1123 * (1.0f + _S1124 * _S1124));
            weighted_0 = weighted_1;
        }
        uint i_26 = i_25 + 1U;
        i_25 = i_26;
    }
    return weighted_0 * light_2->radiance * make_float3 (light_2->density);
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_1, uint random_state_13, bool refracted_3, uint lobe_4, float pdf_6)
{
    SampleBSDF _S1125;
    (&_S1125)->unit_direction = unit_direction_1;
    (&_S1125)->throughput = throughput_1;
    (&_S1125)->random_state = random_state_13;
    (&_S1125)->refracted = refracted_3;
    (&_S1125)->lobe = lobe_4;
    (&_S1125)->pdf = pdf_6;
    return _S1125;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  n_i_9, float n_i_dot_v_6, float alpha_15, BSDFMaterial material_17, BSDFLobes lobes_11, float eta_i_11, float eta_o_11, uint random_state_14)
{
    float3  _S1126 = make_float3 (1.0f);
    SampleBSDF _S1127 = SampleBSDF_x24init_0(_S1126, _S1126, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S1127;
    Random _S1128 = pcg(random_state_14);
    Random _S1129 = pcg(_S1128.state);
    (&sample_1)->random_state = _S1129.state;
    float _S1130 = _S1128.value;
    float _S1131 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1130 * _S1130))))));
    float _S1132 = 6.28318548202514648f * _S1129.value;
    float3  _S1133 = tangentToWorld(make_float3 (_S1131 * (F32_cos((_S1132))), _S1128.value, _S1131 * (F32_sin((_S1132)))), n_i_9);
    (&sample_1)->unit_direction = _S1133;
    (&sample_1)->lobe = 4U;
    float3  _S1134 = sheenVelvetBSDF((&sample_1)->unit_direction, n_i_9, alpha_15, material_17, lobes_11);
    (&sample_1)->throughput = _S1134;
    float _S1135 = sheenVelvetPDF(_S1128.value, 0.0f, n_i_dot_v_6, alpha_15, lobes_11, eta_i_11, eta_o_11);
    (&sample_1)->pdf = _S1135;
    return sample_1;
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1136 = (F32_sqrt((random_1_0)));
    float _S1137 = 6.28318548202514648f * random_2_0;
    float _S1138 = _S1136 * (F32_cos((_S1137)));
    float _S1139 = _S1136 * (F32_sin((_S1137)));
    float _S1140 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1138 * _S1138 - _S1139 * _S1139))))));
    return make_float3 (_S1138, _S1140, _S1139);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_2, float3  n_i_10, float n_i_dot_v_7, float alpha_16, BSDFMaterial material_18, BSDFLobes lobes_12, float eta_i_12, float eta_o_12, uint random_state_15)
{
    float3  _S1141 = make_float3 (1.0f);
    SampleBSDF _S1142 = SampleBSDF_x24init_0(_S1141, _S1141, 0U, false, 0U, 0.0f);
    SampleBSDF sample_2 = _S1142;
    Random _S1143 = pcg(random_state_15);
    Random _S1144 = pcg(_S1143.state);
    (&sample_2)->random_state = _S1144.state;
    float3  _S1145 = sampleCosWeightedHemisphere(_S1143.value, _S1144.value);
    bool _S1146 = u_2 < (lobes_12.p_diffuse * lobes_12.translucent_share);
    float _S1147 = _S1145.y;
    float _S1148 = - _S1147;
    float _S1149 = _slang_select(_S1146, _S1148,_S1147);
    float3  _S1150 = tangentToWorld(make_float3 (_S1145.x, _S1149, _S1145.z), n_i_10);
    (&sample_2)->unit_direction = _S1150;
    (&sample_2)->refracted = _S1146;
    (&sample_2)->lobe = 0U;
    float3  _S1151 = diffuseBSDF((&sample_2)->unit_direction, n_i_10, alpha_16, material_18, lobes_12);
    (&sample_2)->throughput = _S1151;
    float _S1152 = diffusePDF(_S1149, 0.0f, n_i_dot_v_7, alpha_16, lobes_12, eta_i_12, eta_o_12);
    (&sample_2)->pdf = _S1152;
    return sample_2;
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_11, float n_i_dot_v_8, float alpha_17, BSDFMaterial material_19, BSDFLobes lobes_13, float eta_i_13, float eta_o_13, uint random_state_16)
{
    float3  _S1153 = make_float3 (1.0f);
    SampleBSDF _S1154 = SampleBSDF_x24init_0(_S1153, _S1153, 0U, false, 0U, 0.0f);
    SampleBSDF sample_3 = _S1154;
    Random _S1155 = pcg(random_state_16);
    Random _S1156 = pcg(_S1155.state);
    (&sample_3)->random_state = _S1156.state;
    float _S1157 = _S1155.value * lobes_13.toon_norm / 6.28318548202514648f;
    float t_21;
    if(lobes_13.toon_glossy)
    {
        t_21 = (F32_acos((clamp_1(1.0f - _S1157, -1.0f, 1.0f))));
    }
    else
    {
        t_21 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1157)))), (1.0f))))));
    }
    if(t_21 < (lobes_13.toon_a))
    {
    }
    else
    {
        t_21 = (lobes_13.toon_a + lobes_13.toon_b) / 2.0f;
    }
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
        float _S1158;
        if(t_21 < (lobes_13.toon_a))
        {
            _S1158 = 1.0f;
        }
        else
        {
            _S1158 = (F32_max((1.0f - (t_21 - lobes_13.toon_a) / (F32_max((lobes_13.toon_s), (0.0000152587890625f)))), (0.0f)));
        }
        float integral_1;
        if(lobes_13.toon_glossy)
        {
            integral_1 = 1.0f - (F32_cos(((F32_min((t_21), (lobes_13.toon_a))))));
        }
        else
        {
            float _S1159 = (F32_sin(((F32_min((t_21), (lobes_13.toon_a))))));
            integral_1 = _S1159 * _S1159 / 2.0f;
        }
        bool _S1160 = t_21 > (lobes_13.toon_a);
        bool _S1161;
        if(_S1160)
        {
            _S1161 = (lobes_13.toon_s) > 0.0f;
        }
        else
        {
            _S1161 = false;
        }
        float integral_2;
        if(_S1161)
        {
            if(lobes_13.toon_glossy)
            {
                float _S1162 = (F32_cos((lobes_13.toon_a)));
                float _S1163 = (F32_cos((t_21)));
                integral_2 = (1.0f + lobes_13.toon_a / lobes_13.toon_s) * (_S1162 - _S1163) - ((F32_sin((t_21))) - t_21 * _S1163 - ((F32_sin((lobes_13.toon_a))) - lobes_13.toon_a * _S1162)) / lobes_13.toon_s;
            }
            else
            {
                float _S1164 = 2.0f * lobes_13.toon_a;
                float _S1165 = (F32_cos((_S1164)));
                float _S1166 = 2.0f * t_21;
                float _S1167 = (F32_cos((_S1166)));
                integral_2 = (1.0f + lobes_13.toon_a / lobes_13.toon_s) * (_S1165 - _S1167) / 4.0f - ((F32_sin((_S1166))) / 8.0f - t_21 * _S1167 / 4.0f - ((F32_sin((_S1164))) / 8.0f - lobes_13.toon_a * _S1165 / 4.0f)) / lobes_13.toon_s;
            }
            float integral_3 = integral_1 + integral_2;
            integral_2 = integral_3;
        }
        else
        {
            integral_2 = integral_1;
        }
        float _S1168 = _S1158 * (F32_sin((t_21)));
        float _S1169;
        if(lobes_13.toon_glossy)
        {
            _S1169 = 1.0f;
        }
        else
        {
            _S1169 = (F32_cos((t_21)));
        }
        float _S1170 = _S1168 * _S1169;
        float _S1171 = (integral_2 - _S1157) / _S1170;
        bool _S1172 = _S1170 > 0.0f;
        float _S1173 = _slang_select(_S1172, _S1171,0.0f);
        float _S1174 = clamp_1(t_21 - _S1173, 0.0f, lobes_13.toon_b);
        int k_1 = k_0 + int(1);
        t_21 = _S1174;
        k_0 = k_1;
    }
    float _S1175 = 6.28318548202514648f * _S1156.value;
    float _S1176 = (F32_sin((t_21)));
    float3  _S1177 = tangentToWorld(make_float3 (_S1176 * (F32_cos((_S1175))), (F32_cos((t_21))), _S1176 * (F32_sin((_S1175)))), lobes_13.toon_axis);
    (&sample_3)->unit_direction = _S1177;
    bool _S1178 = (dot_0(n_i_11, (&sample_3)->unit_direction)) < 0.0f;
    (&sample_3)->refracted = _S1178;
    (&sample_3)->lobe = 6U;
    float3  _S1179 = toonBSDF((&sample_3)->unit_direction, n_i_11, alpha_17, material_19, lobes_13);
    (&sample_3)->throughput = _S1179;
    float _S1180 = toonPDF(dot_0(n_i_11, (&sample_3)->unit_direction), dot_0((&sample_3)->unit_direction, lobes_13.toon_axis), n_i_dot_v_8, alpha_17, lobes_13, eta_i_13, eta_o_13);
    (&sample_3)->pdf = _S1180;
    return sample_3;
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_3, float3  n_i_12, float n_i_dot_v_9, float alpha_18, BSDFMaterial material_20, BSDFLobes lobes_14, float eta_i_14, float eta_o_14, uint random_state_17)
{
    float3  _S1181 = make_float3 (1.0f);
    SampleBSDF _S1182 = SampleBSDF_x24init_0(_S1181, _S1181, 0U, false, 0U, 0.0f);
    SampleBSDF sample_4 = _S1182;
    (&sample_4)->unit_direction = lobes_14.refracted;
    (&sample_4)->random_state = random_state_17;
    (&sample_4)->refracted = true;
    (&sample_4)->lobe = 1U;
    float3  _S1183 = refractBSDF((&sample_4)->unit_direction, n_i_12, alpha_18, material_20, lobes_14);
    (&sample_4)->throughput = _S1183;
    float _S1184 = refractPDF(0.0f, dot_0((&sample_4)->unit_direction, ggx_n_3), n_i_dot_v_9, alpha_18, lobes_14, eta_i_14, eta_o_14);
    (&sample_4)->pdf = _S1184;
    return sample_4;
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_9, float3  ggx_n_4, float3  n_i_13, float n_i_dot_v_10, float alpha_19, BSDFMaterial material_21, BSDFLobes lobes_15, float eta_i_15, float eta_o_15, uint random_state_18)
{
    float3  _S1185 = make_float3 (1.0f);
    SampleBSDF _S1186 = SampleBSDF_x24init_0(_S1185, _S1185, 0U, false, 0U, 0.0f);
    SampleBSDF sample_5 = _S1186;
    float3  _S1187 = reflect_0(in_dir_9, ggx_n_4);
    float3  _S1188 = ((((_S1187)) * make_float3(rnorm3df(((_S1187)).x, ((_S1187)).y, ((_S1187)).z))));
    (&sample_5)->unit_direction = _S1188;
    (&sample_5)->random_state = random_state_18;
    (&sample_5)->lobe = 2U;
    float3  _S1189 = reflectBSDF((&sample_5)->unit_direction, n_i_13, alpha_19, material_21, lobes_15);
    (&sample_5)->throughput = _S1189;
    float _S1190 = reflectPDF(0.0f, 0.0f, n_i_dot_v_10, alpha_19, lobes_15, eta_i_15, eta_o_15);
    (&sample_5)->pdf = _S1190;
    return sample_5;
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_10, float3  n_12, BSDFMaterial material_22, float eta_i_16, float eta_o_16, uint random_init_0, float2  screen_space_0)
{
    uint random_state_19 = random_init_0;
    float3  _S1191 = negate_0(in_dir_10);
    float _S1192 = dot_0(n_12, _S1191);
    float _S1193 = sign_0(_S1192);
    float3  n_i_14 = n_12 * make_float3 (_S1193);
    float _S1194 = (F32_abs((_S1192)));
    float _S1195 = material_22.roughness;
    float _S1196 = _S1195 * _S1195;
    AnisotropicFrame _S1197 = anisotropicFrame(material_22, n_i_14);
    SheenProfile _S1198 = sheenProfile(_S1191, n_i_14, material_22);
    float3  _S1199 = sampleHalfVector(_S1191, n_i_14, _S1196, _S1197, &random_state_19);
    BSDFLobes _S1200 = bsdfLobes(in_dir_10, _S1191, n_i_14, _S1199, material_22, eta_i_16, eta_o_16, _S1197, _S1198);
    BSDFLobes lobes_16 = _S1200;
    float _S1201 = translucentShare(material_22);
    (&lobes_16)->translucent_share = _S1201;
    Random _S1202 = pcg(random_state_19);
    random_state_19 = _S1202.state;
    bool _S1203 = (_S1202.value) < ((&lobes_16)->p_sheen_velvet);
    if(_S1203)
    {
        SampleBSDF _S1204 = sheenVelvetSample(n_i_14, _S1194, _S1196, material_22, lobes_16, eta_i_16, eta_o_16, random_state_19);
        return _S1204;
    }
    float _S1205 = _S1202.value - (&lobes_16)->p_sheen_velvet;
    bool _S1206 = _S1205 < ((&lobes_16)->p_diffuse);
    if(_S1206)
    {
        SampleBSDF _S1207 = diffuseSample(_S1205, n_i_14, _S1194, _S1196, material_22, lobes_16, eta_i_16, eta_o_16, random_state_19);
        return _S1207;
    }
    bool _S1208 = _S1205 < ((&lobes_16)->p_diffuse + (&lobes_16)->p_toon);
    if(_S1208)
    {
        SampleBSDF _S1209 = toonSample(n_i_14, _S1194, _S1196, material_22, lobes_16, eta_i_16, eta_o_16, random_state_19);
        return _S1209;
    }
    float _S1210 = (&lobes_16)->p_toon;
    bool _S1211 = (_S1205 - _S1210) < ((&lobes_16)->p_diffuse + (&lobes_16)->p_refract);
    if(_S1211)
    {
        SampleBSDF _S1212 = refractSample(_S1199, n_i_14, _S1194, _S1196, material_22, lobes_16, eta_i_16, eta_o_16, random_state_19);
        return _S1212;
    }
    SampleBSDF _S1213 = reflectSample(in_dir_10, _S1199, n_i_14, _S1194, _S1196, material_22, lobes_16, eta_i_16, eta_o_16, random_state_19);
    return _S1213;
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
    bool _S1214;
    bool _S1215;
    bool _S1216;
    bool scatter_2;
    float density_2;
    float threshold_0;
    float width_3;
    float sky_pdf_0;
    float geometry_density_0;
    uint b_5;
    uint layer_0;
    float3  throughput_2;
    float3  chain_throughput_0;
    TreeSample light_3;
    int _S1217;
    Shift ended_0;
    float density_3;
    float spread_2;
    float width_4;
    float sky_pdf_1;
    float spread_3;
    float width_5;
    uint b_6;
    float3  _S1218 = make_float3 (0.0f);
    Shift _S1219 = Shift_x24init_0(_S1218, 0.0f);
    uint _S1220 = r_8->path;
    uint _S1221 = extractBits_0(r_8->path, 0U, 5U);
    uint _S1222 = extractBits_0(_S1220, 5U, 5U);
    uint _S1223 = extractBits_0(_S1220, 10U, 2U);
    uint _S1224 = extractBits_0(_S1220, 12U, 3U);
    bool passes_0;
    if(replay_1)
    {
        bool _S1225 = _S1224 == 4U;
        uint _S1226 = _slang_select(_S1225, 1U,0U);
        uint _S1227 = _S1221 + _S1226;
        uint _S1228 = (fcptMaxBounces());
        bool _S1229 = _S1224 == 1U;
        if(_S1229)
        {
            passes_0 = true;
        }
        else
        {
            passes_0 = _S1224 == 2U;
        }
        uint _S1230 = _slang_select(passes_0, 1U,0U);
        passes_0 = _S1227 > (_S1228 + _S1230);
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        return _S1219;
    }
    uint _S1231 = _S1222 - 1U;
    bool _S1232 = _S1224 == 3U;
    uint _S1233 = _slang_select(_S1232, 1U,0U);
    uint _S1234 = _S1221 + _S1233;
    bool _S1235 = _S1223 == 0U;
    uint _S1236 = _slang_select(_S1235, _S1234,_S1231);
    FKHit _S1237 = (fcptReservoirHit((*r_8)));
    float3  _S1238 = dom_7->x0;
    float3  _S1239 = dom_7->x1 - dom_7->x0;
    float3  _S1240 = ((((_S1239)) * make_float3(rnorm3df(((_S1239)).x, ((_S1239)).y, ((_S1239)).z))));
    FKRay _S1241 = Ray_x24init_0(dom_7->x1, _S1240);
    FKRay ray_2 = _S1241;
    FKHit hit_4 = dom_7->hit;
    float3  scatter_in_0 = _S1218;
    float3  throughput_3 = make_float3 (1.0f);
    float3  weight_1 = throughput_3;
    float3  glowed_0 = _S1218;
    float3  extinction_in_0 = _S1218;
    float g_in_0 = 0.0f;
    uint filling_2 = 4294967295U;
    float _S1242 = dom_7->spread;
    float _S1243 = dom_7->width;
    float _S1244 = length_0(_S1239);
    NEEVertex _S1245 = NEEVertex_x24init_0(true, 0.0f, _S1218, _S1218, _S1218);
    NEEVertex nee_vertex_0 = _S1245;
    Vertex _S1246 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    Vertex prev_0 = _S1246;
    Reservoir _S1247 = (Reservoir{});
    Reservoir chain_0 = _S1247;
    uint _S1248 = r_8->seed;
    (&chain_0)->seed = r_8->seed;
    (&ray_2)->origin = _S1238;
    (&hit_4)->distance = _S1244;
    FKMedium _S1249 = (fcptCameraMedium(((&ray_2)->unit_direction), ((&hit_4)->distance), (&filling_2)));
    uint _S1250 = filling_2;
    bool _S1251 = (fcptVaryingUsed());
    uint _S1252 = _slang_select(_S1251, _S1250,4294967295U);
    filling_2 = _S1252;
    scatter_in_0 = _S1249.scatter;
    extinction_in_0 = _S1249.extinction;
    g_in_0 = _S1249.g;
    Reservoir _S1253 = chain_0;
    uint _S1254 = filling_2;
    for(;;)
    {
        bool _S1255 = (fcptVaryingUsed());
        if(_S1255)
        {
            passes_0 = _S1254 != 4294967295U;
        }
        else
        {
            passes_0 = false;
        }
        if(passes_0)
        {
            float _S1256 = (fcptMajorant((_S1254)));
            spread_1 = _S1256;
        }
        else
        {
            spread_1 = (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f;
        }
        if(replay_1)
        {
            turned_1 = 4294967295U == _S1236;
        }
        else
        {
            turned_1 = false;
        }
        if(turned_1)
        {
            turned_1 = _S1223 == 1U;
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
            ended_0 = _S1219;
            sky_pdf_0 = 0.0f;
            spread_1 = _S1242;
            width_3 = _S1243;
            density_2 = 1.0f;
            throughput_2 = throughput_3;
            b_5 = 4294967295U;
            passes_0 = true;
            break;
        }
        bool _S1257 = (&prev_0)->rough;
        if(_S1257)
        {
            turned_1 = !(spread_1 > 0.0f);
        }
        else
        {
            turned_1 = false;
        }
        (&prev_0)->rough = turned_1;
        uint _S1258 = stream(_S1248, 384U);
        uint tracking_0 = _S1258;
        weight_1 = throughput_3;
        glowed_0 = _S1218;
        b_5 = 4294967295U;
        throughput_2 = throughput_3;
        density_2 = 1.0f;
        threshold_0 = _S1242;
        width_3 = _S1243;
        sky_pdf_0 = 0.0f;
        for(;;)
        {
            if(((&hit_4)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S1217 = int(1);
                break;
            }
            uint _S1259 = b_5 + 320U;
            bool _S1260 = b_5 == 4294967295U;
            uint _S1261 = _slang_select(_S1260, 384U,_S1259);
            uint _S1262 = stream(_S1248, _S1261);
            Random _S1263 = pcg(_S1262);
            float _S1264 = - (F32_log((1.0f - _S1263.value))) / spread_1;
            if(passes_0)
            {
                float3  _S1265 = (&ray_2)->origin;
                float3  _S1266 = (&ray_2)->unit_direction;
                float _S1267 = (&hit_4)->distance;
                uint _S1268 = _slang_select(_S1260, 0U,b_5);
                uint _S1269 = (&prev_0)->lobe;
                uint _S1270 = _slang_select(_S1260, 3U,_S1269);
                float _S1271 = (fcptTrackMedium((_S1254), (_S1265), (_S1266), (_S1267), (&tracking_0), (&weight_1), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1268), (_S1270), (_S1260)));
                geometry_density_0 = _S1271;
            }
            else
            {
                geometry_density_0 = _S1264;
            }
            bool _S1272 = !(geometry_density_0 < ((&hit_4)->distance));
            if(_S1272)
            {
                _S1217 = int(1);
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
                uint _S1273 = b_5 + 1U;
                uint _S1274 = (fcptMaxBounces());
                is_inside_5 = _S1273 <= _S1274;
            }
            else
            {
                is_inside_5 = false;
            }
            if(is_inside_5)
            {
                float3  _S1275 = throughput_2 * glowed_0 / make_float3 (density_2);
                float3  _S1276 = sel_7->glow + _S1275;
                sel_7->glow = _S1276;
            }
            else
            {
            }
            glowed_0 = _S1218;
            uint b_7 = b_5 + 1U;
            uint _S1277 = (fcptMaxBounces());
            bool _S1278 = b_7 > _S1277;
            if(_S1278)
            {
                _S1217 = int(0);
                ended_0 = _S1219;
                spread_1 = threshold_0;
                geometry_density_0 = width_3;
                chain_throughput_0 = throughput_2;
                layer_0 = b_7;
                break;
            }
            float3  _S1279 = (&ray_2)->origin + make_float3 (geometry_density_0) * (&ray_2)->unit_direction;
            (&ray_2)->origin = _S1279;
            float3  _S1280 = flightWeight_0(scatter_in_0, extinction_in_0, spread_1, geometry_density_0, true);
            float3  _S1281 = weight_1;
            float3  _S1282 = _slang_select(passes_0, _S1281,_S1280);
            float3  throughput_4 = throughput_2 * _S1282;
            uint _S1283 = stream(_S1248, b_7 + 320U);
            tracking_0 = _S1283;
            weight_1 = throughput_3;
            float width_6 = width_3 + threshold_0 * geometry_density_0;
            float _S1284 = threshold_0 + 3.14159274101257324f;
            bool _S1285 = !replay_1;
            if(_S1285)
            {
                viewed_0 = true;
            }
            else
            {
                bool _S1286 = b_7 == _S1236;
                if(_S1286)
                {
                    viewed_0 = !passes_0;
                }
                else
                {
                    viewed_0 = false;
                }
            }
            TreeSample _S1287 = TreeSample_x24init_0(_S1218, _S1218, 0.0f, 0U);
            if(viewed_0)
            {
                float3  _S1288 = (&ray_2)->origin;
                float3  _S1289 = (&ray_2)->unit_direction;
                float3  _S1290 = (&ray_2)->unit_direction;
                uint _S1291 = stream(_S1248, b_7 + 64U);
                float3  _S1292 = extinction_in_0;
                float3  _S1293 = extinction_in_0;
                uint2  _S1294 = make_uint2 (_S1254);
                float3  _S1295 = (&ray_2)->unit_direction;
                uint _S1296 = arrivalLobe_0(b_7, (&prev_0)->lobe);
                FKHit _S1297 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1298 = _S1297;
                ShadowContext _S1299 = ShadowContext_x24init_0(_S1292, _S1293, _S1294, _S1295, b_7, _S1296, false, geometry_density_0, width_6, &_S1298, false);
                ShadowContext _S1300 = _S1299;
                TreeSample _S1301 = sampleLightTree_0(_S1288, _S1289, _S1290, 0.0f, true, _S1291, &_S1300);
                light_3 = _S1301;
            }
            else
            {
                light_3 = _S1287;
            }
            float _S1302 = phaseHG_0(g_in_0, dot_0((&ray_2)->unit_direction, light_3.dir));
            uint _S1303 = (fcptMaxBounces());
            bool _S1304 = b_7 < _S1303;
            if(_S1304)
            {
                _S1214 = (light_3.density) > 0.0f;
            }
            else
            {
                _S1214 = false;
            }
            float _S1305 = _slang_select(_S1214, _S1302,0.0f);
            float3  _S1306 = throughput_4 * light_3.radiance;
            float _S1307 = powerHeuristic(light_3.density, _S1305);
            float3  _S1308 = _S1306 * make_float3 (_S1302 * _S1307);
            float3  _S1309 = _slang_select(viewed_0, _S1308,_S1218);
            if(replay_1)
            {
                _S1215 = b_7 == _S1236;
            }
            else
            {
                _S1215 = false;
            }
            if(_S1215)
            {
                bool _S1310 = _S1223 == 2U;
                if(_S1310)
                {
                    float _S1311 = rgb_to_greyscale(_S1309);
                    passes_0 = _S1311 > 0.0f;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    Shift _S1312 = Shift_x24init_0(_S1309, 1.0f);
                    _S1217 = int(0);
                    ended_0 = _S1312;
                    spread_1 = _S1284;
                    geometry_density_0 = width_6;
                    chain_throughput_0 = throughput_4;
                    layer_0 = b_7;
                    break;
                }
                _S1217 = int(0);
                ended_0 = _S1219;
                spread_1 = _S1284;
                geometry_density_0 = width_6;
                chain_throughput_0 = throughput_4;
                layer_0 = b_7;
                break;
            }
            if(replay_1)
            {
                uint _S1313 = (fcptMaxBounces());
                _S1216 = b_7 >= _S1313;
            }
            else
            {
                _S1216 = false;
            }
            if(_S1216)
            {
                _S1217 = int(0);
                ended_0 = _S1219;
                spread_1 = _S1284;
                geometry_density_0 = width_6;
                chain_throughput_0 = throughput_4;
                layer_0 = b_7;
                break;
            }
            if(_S1285)
            {
                Reservoir candidate_3 = _S1253;
                uint _S1314 = extractBits_0(_S1253.path, 10U, 2U);
                bool _S1315 = _S1314 == 1U;
                if(_S1315)
                {
                    float3  _S1316 = safeDivide(_S1309, _S1218);
                    (&candidate_3)->radiance = _S1316;
                }
                else
                {
                    uint _S1317 = insertBits_0(0U, b_7 + 1U, 5U, 5U);
                    uint _S1318 = insertBits_0(_S1317, 2U, 10U, 2U);
                    (&candidate_3)->path = _S1318;
                }
                Reservoir _S1319 = withEnd(candidate_3, 0U, b_7, _S1309);
                offer(sel_7, _S1319, _S1309 * make_float3 (scale_3) / make_float3 (density_2));
                float _S1320 = survivalProbability(throughput_4, density_2);
                uint _S1321 = stream(_S1248, b_7 + 128U);
                Random _S1322 = pcg(_S1321);
                bool _S1323 = _S1320 < (_S1322.value);
                if(_S1323)
                {
                    scatter_2 = true;
                }
                else
                {
                    uint _S1324 = (fcptMaxBounces());
                    scatter_2 = b_7 >= _S1324;
                }
                if(scatter_2)
                {
                    _S1217 = int(0);
                    ended_0 = _S1219;
                    spread_1 = _S1284;
                    geometry_density_0 = width_6;
                    chain_throughput_0 = throughput_4;
                    layer_0 = b_7;
                    break;
                }
                float _S1325 = density_2 * _S1320;
                density_2 = _S1325;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S1326 = stream(_S1248, b_7);
            float3  _S1327 = samplePhase_0(g_in_0, (&ray_2)->unit_direction, _S1326, &phase_pdf_0);
            (&ray_2)->unit_direction = _S1327;
            NEEVertex _S1328 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_2)->origin, _S1218, (&ray_2)->origin);
            nee_vertex_0 = _S1328;
            Vertex _S1329 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_0 = _S1329;
            float _S1330 = (&prev_0)->pdf;
            FKRay _S1331 = ray_2;
            FKHit _S1332 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S1333 = (fcptTraverseInstanceBVH((_S1331), (true), (4.294967296e+09f), (false), (_S1332), (false)));
            hit_4 = _S1333;
            b_5 = b_7;
            throughput_2 = throughput_4;
            threshold_0 = _S1284;
            width_3 = width_6;
            sky_pdf_0 = _S1330;
        }
        if(_S1217 != int(1))
        {
            width_3 = geometry_density_0;
            throughput_2 = chain_throughput_0;
            b_5 = layer_0;
            passes_0 = true;
            break;
        }
        ended_0 = _S1219;
        spread_1 = threshold_0;
        passes_0 = false;
        break;
    }
    if(passes_0)
    {
        return ended_0;
    }
    bool _S1334 = b_5 == 4294967295U;
    bool _S1335 = ((&hit_4)->instance_index) == 4294967295U;
    if(_S1335)
    {
        bool _S1336 = !(&nee_vertex_0)->none;
        float _S1337 = _slang_select(_S1336, sky_pdf_0,0.0f);
        float _S1338 = escapeWeight_0(_S1337, (&ray_2)->unit_direction);
        float3  _S1339 = environment_0((&ray_2)->unit_direction, b_5, (&prev_0)->lobe);
        float3  _S1340 = throughput_2 * _S1339;
        if(replay_1)
        {
            bool _S1341 = b_5 == _S1236;
            if(_S1341)
            {
                passes_0 = _S1223 == 3U;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                return Shift_x24init_0(_S1340 * make_float3 (_S1338) / make_float3 (r_8->jac), density_2 / r_8->jac);
            }
            if(_S1235)
            {
                passes_0 = _S1232;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                passes_0 = b_5 == _S1221;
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
                return Shift_x24init_0(_S1340 * make_float3 (_S1338), 1.0f);
            }
            return _S1219;
        }
        Reservoir candidate_4 = chain_0;
        uint _S1342 = extractBits_0((&chain_0)->path, 10U, 2U);
        bool _S1343 = _S1342 == 1U;
        if(_S1343)
        {
            uint _S1344 = extractBits_0((&chain_0)->path, 5U, 5U);
            bool _S1345 = _S1344 == b_5;
            float _S1346 = _slang_select(_S1345, 1.0f,_S1338);
            float3  _S1347 = safeDivide(_S1340 * make_float3 (_S1346), _S1218);
            (&candidate_4)->radiance = _S1347;
        }
        else
        {
            bool _S1348 = (&prev_0)->rough;
            if(_S1348)
            {
                uint _S1349 = insertBits_0(0U, b_5 + 1U, 5U, 5U);
                uint _S1350 = insertBits_0(_S1349, 3U, 10U, 2U);
                uint _S1351 = insertBits_0(_S1350, (&prev_0)->lobe, 15U, 3U);
                bool _S1352 = (&prev_0)->inside;
                uint _S1353 = _slang_select(_S1352, 1U,0U);
                uint _S1354 = insertBits_0(_S1351, _S1353, 22U, 1U);
                (&candidate_4)->path = _S1354;
                (&candidate_4)->jac = (&prev_0)->pdf;
                (&candidate_4)->dir = (&ray_2)->unit_direction;
            }
        }
        float3  _S1355 = _S1340 * make_float3 (_S1338);
        Reservoir _S1356 = withEnd(candidate_4, 3U, b_5, _S1355);
        offer(sel_7, _S1356, _S1355 * make_float3 (scale_3) / make_float3 (density_2));
        return _S1219;
    }
    float3  _S1357 = (&ray_2)->origin + make_float3 ((&hit_4)->distance) * (&ray_2)->unit_direction;
    (&ray_2)->origin = _S1357;
    bool _S1358 = (fcptVaryingUsed());
    if(_S1358)
    {
        passes_0 = filling_2 != 4294967295U;
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        bool _S1359 = !replay_1;
        if(_S1359)
        {
            float3  _S1360 = throughput_2 * glowed_0 / make_float3 (density_2);
            float3  _S1361 = sel_7->glow + _S1360;
            sel_7->glow = _S1361;
        }
        float3  _S1362 = throughput_2 * weight_1;
        throughput_2 = _S1362;
    }
    else
    {
        float3  _S1363 = flightWeight_0(scatter_in_0, extinction_in_0, (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f, (&hit_4)->distance, false);
        float3  _S1364 = throughput_2 * _S1363;
        throughput_2 = _S1364;
    }
    float _S1365 = width_3 + spread_1 * (&hit_4)->distance;
    uint _S1366 = b_5 + 1U;
    b_5 = _S1366;
    layer_0 = 0U;
    width_3 = _S1365;
    passes_0 = false;
    threshold_0 = 0.0f;
    turned_1 = false;
    is_inside_5 = false;
    chain_throughput_0 = _S1218;
    float3  reconnection_0 = _S1218;
    viewed_0 = _S1334;
    for(;;)
    {
        bool _S1367 = ((&hit_4)->is_point_light) == 1U;
        if(replay_1)
        {
            _S1214 = _S1223 == 1U;
        }
        else
        {
            _S1214 = false;
        }
        if(_S1214)
        {
            _S1215 = b_5 == _S1222;
        }
        else
        {
            _S1215 = false;
        }
        if(_S1215)
        {
            bool _S1368 = ((&hit_4)->instance_index) != (_S1237.instance_index);
            if(_S1368)
            {
                _S1216 = true;
            }
            else
            {
                _S1216 = ((&hit_4)->triangle_index) != (_S1237.triangle_index);
            }
        }
        else
        {
            _S1216 = false;
        }
        if(_S1216)
        {
            return _S1219;
        }
        FKMedium _S1369 = Medium_x24init_0(_S1218, _S1218, 0.0f);
        BSDFMaterial _S1370 = Material_x24init_0(_S1218, _S1218, 0.0f, 0.0f, 0.0f, 0.0f, _S1218, throughput_3, 1.0f, _S1218, _S1218, 0.5f, 0.0f, 0.0f, _S1218, 0.0f, _S1218);
        FKMedium _S1371 = _S1369;
        FKSurface _S1372 = Surface_x24init_0(_S1218, _S1218, 0.0f, &_S1370, false, 0U, 1.0f, false, &_S1371, 4294967295U, _S1218);
        bool _S1373 = !_S1367;
        bool is_inside_6;
        float3  front_n_0;
        float3  throughput_5;
        FKSurface surface_12;
        if(_S1373)
        {
            uint _S1374 = stream(_S1248, b_5);
            uint _S1375 = arrivalLobe_0(b_5, (&prev_0)->lobe);
            FKSurface _S1376 = (fcptSurfaceAtPath((hit_4), ((&ray_2)->origin), (_S1374), (width_3), (layer_0), (b_5), (_S1375), ((&ray_2)->unit_direction)));
            bool _S1377 = !passes_0;
            FKSurface _S1378 = _S1376;
            FKSurface _S1379 = emitting_0(&_S1378, _S1377);
            uint _S1380 = stream(_S1248, b_5 + 256U);
            Random _S1381 = pcg(_S1380);
            FKSurface _S1382 = _S1379;
            FKSurface _S1383 = uncovered_0(&_S1382, _S1381.value);
            float _S1384 = facingSign(_S1383.material.transmission, _S1383.geometry_n, (&ray_2)->unit_direction);
            bool _S1385 = _S1384 < 0.0f;
            bool _S1386 = (_S1383.material.transmission) > 0.0f;
            if(_S1386)
            {
                bool _S1387 = arrivesBehind_0((&ray_2)->unit_direction, _S1383.geometry_n);
                scatter_2 = _S1387;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1388 = _S1383;
            FKSurface _S1389 = facingRay_0(&_S1388, (&ray_2)->unit_direction);
            if(passes_0)
            {
                bool _S1390 = arrivesBehind_0((&ray_2)->unit_direction, _S1389.geometry_n);
                is_inside_6 = _S1390;
            }
            else
            {
                is_inside_6 = scatter_2;
            }
            if(is_inside_6)
            {
                float3  _S1391 = beerLambert((&hit_4)->distance, _S1389.material.absorption);
                float3  _S1392 = throughput_2 * _S1391;
                front_n_0 = _S1392;
            }
            else
            {
                front_n_0 = throughput_2;
            }
            bool _S1393 = !_S1389.skip;
            float geometry_density_1 = (F32_abs((dot_0(_S1389.geometry_n, (&ray_2)->unit_direction)))) / ((&hit_4)->distance * (&hit_4)->distance);
            bool _S1394 = b_5 == _S1366;
            if(_S1394)
            {
                float _S1395 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1395;
            }
            else
            {
                geometry_density_0 = threshold_0;
            }
            float3  _S1396 = front_n_0;
            float _S1397 = geometry_density_0;
            scatter_2 = _S1393;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S1397;
            surface_12 = _S1389;
            front_n_0 = _S1383.smooth_n;
            throughput_5 = _S1396;
            turned_1 = _S1385;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            surface_12 = _S1372;
            front_n_0 = _S1218;
            throughput_5 = throughput_2;
            is_inside_6 = is_inside_5;
        }
        bool _S1398;
        if(scatter_2)
        {
            _S1398 = (&prev_0)->rough;
        }
        else
        {
            _S1398 = false;
        }
        bool _S1399;
        if(_S1398)
        {
            _S1399 = ((&prev_0)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S1399 = false;
        }
        FKSurface _S1400 = surface_12;
        FKSurface _S1401 = surface_12;
        float _S1402 = dot_0(surface_12.smooth_n, - (&ray_2)->unit_direction);
        float2  _S1403 = vertexEta(_S1400.material, _S1402);
        bool _S1404;
        if(scatter_2)
        {
            uint _S1405 = (fcptMaxBounces());
            _S1404 = b_5 <= _S1405;
        }
        else
        {
            _S1404 = false;
        }
        bool _S1406;
        if(_S1404)
        {
            bool _S1407 = neeDecision(_S1400.material, _S1402, _S1403.x, _S1403.y);
            _S1406 = _S1407;
        }
        else
        {
            _S1406 = false;
        }
        bool _S1408;
        if(passes_0)
        {
            _S1408 = true;
        }
        else
        {
            _S1408 = layer_0 != 0U;
        }
        bool nee_0;
        if(_S1408)
        {
            nee_0 = false;
        }
        else
        {
            nee_0 = _S1406;
        }
        bool _S1409 = (fcptHairUsed());
        bool _S1410;
        if(_S1409)
        {
            float3  _S1411 = surface_12.hair;
            _S1410 = (dot_0(_S1411, _S1411)) > 0.0f;
        }
        else
        {
            _S1410 = false;
        }
        bool _S1412;
        if(_S1410)
        {
            _S1412 = true;
        }
        else
        {
            BSDFMaterial _S1413 = _S1400.material;
            bool _S1414 = isTranslucent_0(&_S1413);
            _S1412 = _S1414;
        }
        bool _S1415;
        if(_S1412)
        {
            _S1415 = true;
        }
        else
        {
            bool _S1416 = (_S1400.material.transmission) > 0.0f;
            if(_S1416)
            {
                uint _S1417 = (fcptLayers((hit_4)));
                _S1415 = _S1417 == 1U;
            }
            else
            {
                _S1415 = false;
            }
        }
        float3  _S1418 = emitted_0(_S1400.material.emissive, (&ray_2)->unit_direction, front_n_0);
        float3  emission_0;
        if(_S1367)
        {
            float3  _S1419 = (fcptCalculatePointLightContrib(((&hit_4)->instance_index)));
            emission_0 = _S1419;
        }
        else
        {
            emission_0 = _S1418;
        }
        bool _S1420 = !replay_1;
        bool _S1421;
        if(_S1420)
        {
            _S1421 = true;
        }
        else
        {
            _S1421 = b_5 >= _S1236;
        }
        bool _S1422;
        if(_S1421)
        {
            float _S1423 = rgb_to_greyscale(emission_0);
            _S1422 = _S1423 > 0.0f;
        }
        else
        {
            _S1422 = false;
        }
        float3  emission_1;
        if(_S1422)
        {
            NEEVertex _S1424 = nee_vertex_0;
            FKHit _S1425 = hit_4;
            float _S1426 = emissionWeight_0(&_S1424, &_S1425, (&ray_2)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1426);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1427;
        if(replay_1)
        {
            _S1427 = _S1223 == 1U;
        }
        else
        {
            _S1427 = false;
        }
        bool _S1428;
        if(_S1427)
        {
            _S1428 = b_5 > _S1222;
        }
        else
        {
            _S1428 = false;
        }
        bool _S1429;
        if(_S1428)
        {
            _S1429 = b_5 == _S1221;
        }
        else
        {
            _S1429 = false;
        }
        bool _S1430;
        if(_S1429)
        {
            bool _S1431 = _S1224 == 1U;
            if(_S1431)
            {
                _S1430 = true;
            }
            else
            {
                _S1430 = _S1224 == 2U;
            }
        }
        else
        {
            _S1430 = false;
        }
        if(_S1430)
        {
            bool _S1432 = _S1367 != (_S1224 == 2U);
            if(_S1432)
            {
                return _S1219;
            }
            return Shift_x24init_0(throughput_5 * emission_1 / make_float3 (r_8->jac), density_2 / r_8->jac);
        }
        uint _S1433 = extractBits_0((&chain_0)->path, 10U, 2U);
        bool _S1434 = _S1433 == 1U;
        Reservoir here_0 = chain_0;
        uint _S1435 = insertBits_0(0U, b_5, 5U, 5U);
        uint _S1436 = insertBits_0(_S1435, 1U, 10U, 2U);
        uint _S1437 = insertBits_0(_S1436, (&prev_0)->lobe, 15U, 3U);
        bool _S1438 = (&prev_0)->inside;
        uint _S1439 = _slang_select(_S1438, 1U,0U);
        uint _S1440 = insertBits_0(_S1437, _S1439, 22U, 1U);
        (&here_0)->path = _S1440;
        float _S1441 = (&prev_0)->pdf * geometry_density_0;
        (&here_0)->jac = _S1441;
        fcptWithReservoirHit((&here_0), (&hit_4));
        bool _S1442;
        if(replay_1)
        {
            _S1442 = _S1223 == 1U;
        }
        else
        {
            _S1442 = false;
        }
        bool _S1443;
        if(_S1442)
        {
            _S1443 = b_5 == _S1222;
        }
        else
        {
            _S1443 = false;
        }
        bool _S1444 = b_5 == _S1236;
        bool _S1445;
        if(_S1444)
        {
            bool _S1446 = !scatter_2;
            if(_S1446)
            {
                _S1445 = true;
            }
            else
            {
                bool _S1447 = _S1223 != 1U;
                if(_S1447)
                {
                    _S1445 = _S1223 != 3U;
                }
                else
                {
                    _S1445 = false;
                }
            }
        }
        else
        {
            _S1445 = false;
        }
        bool _S1448;
        if(_S1445)
        {
            _S1448 = _S1223 == 2U;
        }
        else
        {
            _S1448 = false;
        }
        bool _S1449;
        if(_S1448)
        {
            _S1449 = !_S1399;
        }
        else
        {
            _S1449 = false;
        }
        bool _S1450;
        if(_S1449)
        {
            _S1450 = _S1224 != 4U;
        }
        else
        {
            _S1450 = false;
        }
        bool _S1451 = _S1222 == _S1221;
        bool _S1452;
        if(_S1451)
        {
            _S1452 = _S1224 == 0U;
        }
        else
        {
            _S1452 = false;
        }
        bool _S1453;
        if(_S1452)
        {
            _S1453 = ((&hit_4)->instance_index) == (_S1237.instance_index);
        }
        else
        {
            _S1453 = false;
        }
        bool _S1454;
        if(_S1453)
        {
            _S1454 = ((&hit_4)->triangle_index) == (_S1237.triangle_index);
        }
        else
        {
            _S1454 = false;
        }
        bool _S1455;
        if(_S1454)
        {
            _S1455 = _S1399;
        }
        else
        {
            _S1455 = false;
        }
        bool _S1456 = _slang_select(_S1443, _S1455,_S1450);
        bool _S1457;
        if(nee_0)
        {
            _S1457 = _slang_select(replay_1, _S1456,scatter_2);
        }
        else
        {
            _S1457 = false;
        }
        TreeSample _S1458 = TreeSample_x24init_0(_S1218, _S1218, 0.0f, 0U);
        uint2  _S1459 = make_uint2 (0U);
        float2  _S1460 = make_float2 (0.0f);
        FKHit _S1461 = Hit_x24init_0(_S1460, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1462 = _S1461;
        ShadowContext _S1463 = ShadowContext_x24init_0(_S1218, _S1218, _S1459, _S1218, 0U, 0U, false, 0.0f, 0.0f, &_S1462, false);
        bool _S1464;
        if(nee_0)
        {
            _S1464 = _S1421;
        }
        else
        {
            _S1464 = false;
        }
        ShadowContext context_5;
        if(_S1464)
        {
            uint _S1465 = arrivalLobe_0(b_5, (&prev_0)->lobe);
            FKMedium _S1466 = (fcptOutsideMedium((hit_4)));
            FKSurface _S1467 = surface_12;
            FKHit _S1468 = hit_4;
            FKMedium _S1469 = _S1466;
            ShadowContext _S1470 = shadowContext_0(&_S1467, turned_1, extinction_in_0, filling_2, (&ray_2)->unit_direction, b_5, _S1465, (&hit_4)->distance, width_3, &_S1468, _S1410, &_S1469);
            context_5 = _S1470;
        }
        else
        {
            context_5 = _S1463;
        }
        float3  throughput_6;
        float3  lit_0;
        if(_S1457)
        {
            float3  _S1471 = (&ray_2)->origin;
            if(_S1410)
            {
                throughput_6 = _S1218;
            }
            else
            {
                throughput_6 = _S1401.smooth_n;
            }
            FKSurface _S1472 = surface_12;
            uint _S1473 = stream(_S1248, b_5 + 64U);
            ShadowContext _S1474 = context_5;
            TreeSample _S1475 = sampleLightTree_0(_S1471, throughput_6, surface_12.geometry_n, surface_12.geometry_offset, _S1415, _S1473, &_S1474);
            bool _S1476 = any_1((_S1475.radiance) != _S1218);
            if(_S1476)
            {
                if(_S1410)
                {
                    uint _S1477 = (fcptMaxBounces());
                    bool _S1478 = b_5 < _S1477;
                    FKSurface _S1479 = surface_12;
                    TreeSample _S1480 = _S1475;
                    float3  _S1481 = hairLight_0(&_S1479, (&ray_2)->unit_direction, &_S1480, _S1478);
                    lit_0 = _S1481;
                }
                else
                {
                    float _S1482 = _S1403.x;
                    float _S1483 = _S1403.y;
                    uint _S1484 = (fcptMaxBounces());
                    bool _S1485 = b_5 < _S1484;
                    TreeSample _S1486 = _S1475;
                    BSDFMaterial _S1487 = _S1400.material;
                    float3  _S1488 = lightBSDF_0((&ray_2)->unit_direction, &_S1486, _S1401.smooth_n, _S1472.geometry_n, &_S1487, _S1482, _S1483, _S1485, surface_12.random_state);
                    lit_0 = _S1488;
                }
            }
            else
            {
                lit_0 = _S1218;
            }
            light_3 = _S1475;
        }
        else
        {
            light_3 = _S1458;
            lit_0 = _S1218;
        }
        bool _S1489;
        bool viewed_1;
        bool refracted_4;
        bool wrong_side_0;
        bool _S1490;
        float density_4;
        if(_S1443)
        {
            bool _S1491 = !_S1399;
            if(_S1491)
            {
                return _S1219;
            }
            float3  throughput_7 = throughput_5 * make_float3 (geometry_density_0);
            float density_5 = density_2 * geometry_density_0;
            if(_S1451)
            {
                _S1489 = _S1224 == 1U;
            }
            else
            {
                _S1489 = false;
            }
            if(_S1489)
            {
                return Shift_x24init_0(throughput_7 * emission_1 / make_float3 (r_8->jac), density_5 / r_8->jac);
            }
            if(_S1451)
            {
                viewed_1 = _S1224 == 0U;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                bool _S1492 = !nee_0;
                if(_S1492)
                {
                    passes_0 = true;
                }
                else
                {
                    float _S1493 = rgb_to_greyscale(light_3.radiance);
                    passes_0 = !(_S1493 > 0.0f);
                }
                if(passes_0)
                {
                    return _S1219;
                }
                return Shift_x24init_0(throughput_7 * lit_0 / make_float3 (r_8->jac), density_5 / r_8->jac);
            }
            if(_S1451)
            {
                refracted_4 = _S1224 == 4U;
            }
            else
            {
                refracted_4 = false;
            }
            if(refracted_4)
            {
                bool _S1494 = !nee_0;
                if(_S1494)
                {
                    return _S1219;
                }
                float _S1495 = environmentPdf_0(r_8->dir);
                float3  _S1496 = skyBSDF((&ray_2)->unit_direction, r_8->dir, surface_12, _S1403, is_inside_6, _S1495, surface_12.random_state);
                return Shift_x24init_0(throughput_7 * _S1496 * r_8->radiance / make_float3 (r_8->jac), density_5 / r_8->jac);
            }
            uint _S1497 = extractBits_0(_S1220, 21U, 1U);
            bool _S1498 = nee_0 != (_S1497 == 1U);
            if(_S1498)
            {
                return _S1219;
            }
            throughput_6 = throughput_7;
            density_4 = density_5;
        }
        else
        {
            if(replay_1)
            {
                _S1489 = _S1444;
            }
            else
            {
                _S1489 = false;
            }
            if(_S1489)
            {
                bool _S1499 = !scatter_2;
                if(_S1499)
                {
                    viewed_1 = true;
                }
                else
                {
                    bool _S1500 = _S1223 != 1U;
                    if(_S1500)
                    {
                        viewed_1 = _S1223 != 3U;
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
                bool _S1501 = _S1223 == 2U;
                if(_S1501)
                {
                    passes_0 = nee_0;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1399;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1224 == 4U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    if(_S1410)
                    {
                        return _S1219;
                    }
                    uint _S1502 = stream(_S1248, b_5 + 448U);
                    FKRay _S1503 = ray_2;
                    FKSurface _S1504 = surface_12;
                    ShadowContext _S1505 = context_5;
                    SkySample _S1506 = sampleSky_0(&_S1503, &_S1504, _S1403, is_inside_6, _S1502, surface_12.random_state, &_S1505);
                    return Shift_x24init_0(throughput_5 * _S1506.color, 1.0f);
                }
                if(_S1501)
                {
                    passes_0 = nee_0;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1399;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float _S1507 = rgb_to_greyscale(light_3.radiance);
                    bool _S1508 = !(_S1507 > 0.0f);
                    if(_S1508)
                    {
                        return _S1219;
                    }
                    return Shift_x24init_0(throughput_5 * lit_0, 1.0f);
                }
                if(_S1235)
                {
                    passes_0 = _S1224 == 2U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1367;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    return Shift_x24init_0(throughput_5 * emission_1, 1.0f);
                }
                if(_S1235)
                {
                    passes_0 = _S1224 == 1U;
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
                    passes_0 = !_S1399;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    return Shift_x24init_0(throughput_5 * emission_1, 1.0f);
                }
                return _S1219;
            }
            else
            {
                if(_S1420)
                {
                    refracted_4 = scatter_2;
                }
                else
                {
                    refracted_4 = false;
                }
                if(refracted_4)
                {
                    bool _S1509 = b_5 > 0U;
                    if(_S1509)
                    {
                        Reservoir candidate_5 = chain_0;
                        if(_S1434)
                        {
                            float3  _S1510 = safeDivide(throughput_5 * emission_1, chain_throughput_0);
                            (&candidate_5)->radiance = _S1510;
                        }
                        else
                        {
                            if(_S1399)
                            {
                                candidate_5 = here_0;
                            }
                        }
                        float3  _S1511 = throughput_5 * emission_1;
                        Reservoir _S1512 = withEnd(candidate_5, 1U, b_5, _S1511);
                        offer(sel_7, _S1512, _S1511 * make_float3 (scale_3) / make_float3 (density_2));
                    }
                    else
                    {
                        float3  _S1513 = throughput_5 * emission_1;
                        float3  _S1514 = sel_7->glow + _S1513;
                        sel_7->glow = _S1514;
                    }
                    if(nee_0)
                    {
                        float3  _S1515 = throughput_5 * lit_0;
                        Reservoir candidate_6 = chain_0;
                        if(_S1434)
                        {
                            float3  _S1516 = safeDivide(_S1515, chain_throughput_0);
                            (&candidate_6)->radiance = _S1516;
                        }
                        else
                        {
                            if(_S1399)
                            {
                                candidate_6 = here_0;
                                uint _S1517 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S1517;
                                (&candidate_6)->dir = light_3.dir;
                                (&candidate_6)->radiance = light_3.radiance;
                            }
                            else
                            {
                                uint _S1518 = insertBits_0(0U, b_5 + 1U, 5U, 5U);
                                uint _S1519 = insertBits_0(_S1518, 2U, 10U, 2U);
                                (&candidate_6)->path = _S1519;
                            }
                        }
                        Reservoir _S1520 = withEnd(candidate_6, 0U, b_5, _S1515);
                        offer(sel_7, _S1520, _S1515 * make_float3 (scale_3) / make_float3 (density_2));
                    }
                    if(nee_0)
                    {
                        if(_S1410)
                        {
                            wrong_side_0 = false;
                        }
                        else
                        {
                            bool _S1521 = environmentMapped_0();
                            wrong_side_0 = _S1521;
                        }
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        uint _S1522 = (fcptMaxBounces());
                        _S1490 = b_5 < _S1522;
                    }
                    else
                    {
                        _S1490 = false;
                    }
                    if(_S1490)
                    {
                        uint _S1523 = stream(_S1248, b_5 + 448U);
                        FKRay _S1524 = ray_2;
                        FKSurface _S1525 = surface_12;
                        ShadowContext _S1526 = context_5;
                        SkySample _S1527 = sampleSky_0(&_S1524, &_S1525, _S1403, is_inside_6, _S1523, surface_12.random_state, &_S1526);
                        float3  _S1528 = throughput_5 * _S1527.color;
                        Reservoir candidate_7 = chain_0;
                        if(_S1434)
                        {
                            float3  _S1529 = safeDivide(_S1528, chain_throughput_0);
                            (&candidate_7)->radiance = _S1529;
                        }
                        else
                        {
                            if(_S1399)
                            {
                                candidate_7 = here_0;
                                uint _S1530 = insertBits_0((&candidate_7)->path, 1U, 21U, 1U);
                                (&candidate_7)->path = _S1530;
                                (&candidate_7)->dir = _S1527.dir;
                                (&candidate_7)->radiance = _S1527.radiance;
                            }
                            else
                            {
                                uint _S1531 = insertBits_0(0U, b_5 + 1U, 5U, 5U);
                                uint _S1532 = insertBits_0(_S1531, 2U, 10U, 2U);
                                (&candidate_7)->path = _S1532;
                            }
                        }
                        Reservoir _S1533 = withEnd(candidate_7, 4U, b_5, _S1528);
                        offer(sel_7, _S1533, _S1528 * make_float3 (scale_3) / make_float3 (density_2));
                    }
                }
            }
            throughput_6 = throughput_5;
            density_4 = density_2;
        }
        if(scatter_2)
        {
            uint _S1534 = (fcptMaxBounces());
            _S1489 = b_5 <= _S1534;
        }
        else
        {
            _S1489 = false;
        }
        bool _S1535;
        bool _S1536;
        bool _S1537;
        bool _S1538;
        bool straight_0;
        bool _S1539;
        bool _S1540;
        bool _S1541;
        bool _S1542;
        bool _S1543;
        bool _S1544;
        bool _S1545;
        bool _S1546;
        bool _S1547;
        bool _S1548;
        bool _S1549;
        bool _S1550;
        bool _S1551;
        bool _S1552;
        bool _S1553;
        bool _S1554;
        bool _S1555;
        float density_6;
        float sky_pdf_2;
        float spread_4;
        uint b_8;
        float3  throughput_8;
        float3  throughput_9;
        float3  throughput_10;
        if(_S1489)
        {
            if(replay_1)
            {
                viewed_1 = _S1444;
            }
            else
            {
                viewed_1 = false;
            }
            uint _S1556 = extractBits_0(_S1220, 15U, 3U);
            uint _S1557 = extractBits_0(_S1220, 18U, 3U);
            uint _S1558 = _slang_select(_S1443, _S1557,_S1556);
            float3  _S1559 = r_8->dir;
            bool refracted_5 = _S1558 == 1U;
            SampleBSDF _S1560 = SampleBSDF_x24init_0(_S1218, _S1218, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_5 = _S1560;
            float3  reconnection_1;
            if(viewed_1)
            {
                uint _S1561 = extractBits_0(_S1220, 22U, 1U);
                bool _S1562 = is_inside_6 != (_S1561 == 1U);
                if(_S1562)
                {
                    return _S1219;
                }
                bool _S1563 = _S1223 == 1U;
                if(_S1563)
                {
                    float3  _S1564 = (fcptHitPosition((_S1237)));
                    throughput_8 = _S1564;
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
                    BSDFMaterial _S1565 = _S1400.material;
                    bool _S1566 = isTranslucent_0(&_S1565);
                    if(_S1566)
                    {
                        refracted_4 = _S1558 == 0U;
                    }
                    else
                    {
                        refracted_4 = false;
                    }
                    if(refracted_4)
                    {
                        float3  _S1567 = throughput_8 - (&ray_2)->origin;
                        float3  _S1568 = _slang_select(_S1563, _S1567,_S1559);
                        wrong_side_0 = (dot_0(_S1401.smooth_n, _S1568) * _S1402) < 0.0f;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    refracted_4 = wrong_side_0;
                }
                if(_S1563)
                {
                    float3  _S1569 = (&ray_2)->origin;
                    FKSurface _S1570 = surface_12;
                    float3  _S1571 = - _S1401.smooth_n;
                    bool _S1572 = is_inside_6 != refracted_4;
                    float3  _S1573 = _slang_select(_S1572, _S1571,_S1401.smooth_n);
                    float3  _S1574 = throughput_8 - (_S1569 + make_float3 (_S1570.geometry_offset) * _S1573);
                    float3  _S1575 = ((((_S1574)) * make_float3(rnorm3df(((_S1574)).x, ((_S1574)).y, ((_S1574)).z))));
                    reconnection_1 = _S1575;
                }
                else
                {
                    reconnection_1 = _S1559;
                }
                if(_S1410)
                {
                    wrong_side_0 = false;
                }
                else
                {
                    bool _S1576 = wrongSide_0(is_inside_6, refracted_4, reconnection_1, surface_12.geometry_n);
                    wrong_side_0 = _S1576;
                }
                if(wrong_side_0)
                {
                    return _S1219;
                }
                float3  _S1577 = throughput_8;
                throughput_8 = reconnection_1;
                b_8 = _S1558;
                wrong_side_0 = false;
                reconnection_1 = _S1577;
            }
            else
            {
                bool _S1578 = !_S1443;
                if(_S1578)
                {
                    SampleBSDF bsdf_sampled_0;
                    SampleBSDF _S1579;
                    if(_S1410)
                    {
                        SampleBSDF _S1580 = (fcptSampleHair((surface_12.hair), (_S1400.material.albedo), (_S1400.material.specular_tint), ((&ray_2)->unit_direction), (surface_12.random_state)));
                        _S1579 = _S1580;
                    }
                    else
                    {
                        SampleBSDF _S1581 = sampleBSDF((&ray_2)->unit_direction, _S1401.smooth_n, _S1400.material, _S1403.x, _S1403.y, surface_12.random_state, _S1460);
                        _S1579 = _S1581;
                    }
                    bsdf_sampled_0 = _S1579;
                    if(_S1410)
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
                            return _S1219;
                        }
                        break;
                    }
                    if(_S1410)
                    {
                        wrong_side_0 = false;
                    }
                    else
                    {
                        bool _S1582 = wrongSide_0(is_inside_6, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, surface_12.geometry_n);
                        wrong_side_0 = _S1582;
                    }
                    if(wrong_side_0)
                    {
                        _S1490 = (_S1400.material.transmission) > 0.0f;
                    }
                    else
                    {
                        _S1490 = false;
                    }
                    if(_S1490)
                    {
                        SampleBSDF _S1583 = sampleBSDF((&bsdf_sampled_0)->unit_direction, surface_12.geometry_n, _S1400.material, _S1403.x, _S1403.y, (&bsdf_sampled_0)->random_state, _S1460);
                        (&bsdf_sampled_0)->unit_direction = _S1583.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S1583.refracted;
                        (&bsdf_sampled_0)->throughput = _S1583.throughput;
                        (&bsdf_sampled_0)->lobe = _S1583.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S1584 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, surface_12.geometry_n)) * surface_12.geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S1584;
                        }
                    }
                    uint _S1585 = (&bsdf_sampled_0)->lobe;
                    float3  _S1586 = (&bsdf_sampled_0)->unit_direction;
                    bool _S1587 = (&bsdf_sampled_0)->refracted;
                    lobe_5 = bsdf_sampled_0;
                    float _S1588 = (&bsdf_sampled_0)->pdf;
                    float _S1589 = _slang_select(wrong_side_0, 0.0f,_S1588);
                    (&lobe_5)->pdf = _S1589;
                    throughput_8 = _S1586;
                    b_8 = _S1585;
                    refracted_4 = _S1587;
                }
                else
                {
                    throughput_8 = _S1559;
                    b_8 = _S1558;
                    wrong_side_0 = false;
                    refracted_4 = refracted_5;
                }
                reconnection_1 = reconnection_0;
            }
            if(viewed_1)
            {
                _S1490 = true;
            }
            else
            {
                _S1490 = _S1443;
            }
            float3  chain_throughput_1;
            if(_S1490)
            {
                if(_S1410)
                {
                    SampleBSDF _S1590 = (fcptConnectHair((surface_12.hair), (_S1400.material.albedo), (_S1400.material.specular_tint), ((&ray_2)->unit_direction), (throughput_8)));
                    lobe_5 = _S1590;
                }
                else
                {
                    float3  _S1591 = (&ray_2)->unit_direction;
                    float _S1592 = sign_0(_S1402);
                    float3  _S1593 = _S1401.smooth_n * make_float3 (_S1592);
                    float _S1594 = dot_0(_S1593, throughput_8);
                    float _S1595 = _S1400.material.roughness;
                    float _S1596 = _S1595 * _S1595;
                    AnisotropicFrame _S1597 = anisotropicFrame(_S1400.material, _S1593);
                    float3  _S1598 = negate_0(_S1591);
                    SheenProfile _S1599 = sheenProfile(_S1598, _S1593, _S1400.material);
                    float3  _S1600 = reflectedHalf(_S1591, throughput_8);
                    bool _S1601 = b_8 == 1U;
                    if(_S1601)
                    {
                        float3  _S1602 = refractedHalf(_S1591, throughput_8, _S1401.smooth_n, _S1403.x, _S1403.y);
                        throughput_9 = _S1602;
                    }
                    else
                    {
                        throughput_9 = _S1600;
                    }
                    bool _S1603 = b_8 == 0U;
                    if(_S1603)
                    {
                        _S1535 = true;
                    }
                    else
                    {
                        _S1535 = b_8 == 6U;
                    }
                    if(_S1535)
                    {
                        float3  _S1604 = sampledHalf(_S1591, _S1401.smooth_n, _S1400.material, surface_12.random_state, _S1597);
                        throughput_10 = _S1604;
                    }
                    else
                    {
                        throughput_10 = throughput_9;
                    }
                    float3  _S1605 = negate_0(_S1591);
                    float _S1606 = _S1403.x;
                    float _S1607 = _S1403.y;
                    BSDFLobes _S1608 = bsdfLobes(_S1591, _S1605, _S1593, throughput_10, _S1400.material, _S1606, _S1607, _S1597, _S1599);
                    BSDFLobes lobe_terms_1 = _S1608;
                    float _S1609 = translucentShare(_S1400.material);
                    (&lobe_terms_1)->translucent_share = _S1609;
                    switch(b_8)
                    {
                    case 0U:
                        {
                            float _S1610 = diffusePDF(_S1594, 0.0f, (F32_abs((_S1402))), _S1596, lobe_terms_1, _S1606, _S1607);
                            float3  _S1611 = diffuseBSDF(throughput_8, _S1593, _S1596, _S1400.material, lobe_terms_1);
                            density_6 = _S1610;
                            chain_throughput_1 = _S1611;
                            break;
                        }
                    case 1U:
                        {
                            float _S1612 = refractPDF(_S1594, dot_0(throughput_8, throughput_10), (F32_abs((_S1402))), _S1596, lobe_terms_1, _S1606, _S1607);
                            float3  _S1613 = refractBSDF(throughput_8, _S1593, _S1596, _S1400.material, lobe_terms_1);
                            density_6 = _S1612;
                            chain_throughput_1 = _S1613;
                            break;
                        }
                    case 4U:
                        {
                            float _S1614 = sheenVelvetPDF(_S1594, 0.0f, (F32_abs((_S1402))), _S1596, lobe_terms_1, _S1606, _S1607);
                            float3  _S1615 = sheenVelvetBSDF(throughput_8, _S1593, _S1596, _S1400.material, lobe_terms_1);
                            density_6 = _S1614;
                            chain_throughput_1 = _S1615;
                            break;
                        }
                    case 6U:
                        {
                            float _S1616 = toonPDF(_S1594, dot_0(throughput_8, (&lobe_terms_1)->toon_axis), (F32_abs((_S1402))), _S1596, lobe_terms_1, _S1606, _S1607);
                            float3  _S1617 = toonBSDF(throughput_8, _S1593, _S1596, _S1400.material, lobe_terms_1);
                            density_6 = _S1616;
                            chain_throughput_1 = _S1617;
                            break;
                        }
                    default:
                        {
                            float _S1618 = reflectPDF(_S1594, 0.0f, (F32_abs((_S1402))), _S1596, lobe_terms_1, _S1606, _S1607);
                            float3  _S1619 = reflectBSDF(throughput_8, _S1593, _S1596, _S1400.material, lobe_terms_1);
                            density_6 = _S1618;
                            chain_throughput_1 = _S1619;
                            break;
                        }
                    }
                    bool _S1620 = density_6 > 0.0f;
                    if(_S1620)
                    {
                        SampleBSDF _S1621 = SampleBSDF_x24init_0(throughput_8, chain_throughput_1, surface_12.random_state, _S1601, b_8, density_6);
                        lobe_5 = _S1621;
                    }
                }
            }
            bool _S1622 = b_8 == 0U;
            if(_S1622)
            {
                _S1535 = true;
            }
            else
            {
                _S1535 = b_8 == 4U;
            }
            if(_S1535)
            {
                _S1536 = true;
            }
            else
            {
                _S1536 = b_8 == 6U;
            }
            if(_S1410)
            {
                _S1537 = false;
            }
            else
            {
                bool _S1623 = !_S1536;
                if(_S1623)
                {
                    bool _S1624 = (_S1400.material.roughness) == 0.0f;
                    if(_S1624)
                    {
                        _S1537 = true;
                    }
                    else
                    {
                        bool _S1625 = b_8 == 1U;
                        if(_S1625)
                        {
                            _S1537 = (_S1403.x) == (_S1403.y);
                        }
                        else
                        {
                            _S1537 = false;
                        }
                    }
                }
                else
                {
                    _S1537 = false;
                }
            }
            bool _S1626 = !_S1410;
            if(_S1626)
            {
                _S1538 = b_8 == 1U;
            }
            else
            {
                _S1538 = false;
            }
            if(_S1538)
            {
                straight_0 = (_S1400.material.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_0)
            {
                _S1539 = _S1626;
            }
            else
            {
                _S1539 = false;
            }
            if(_S1539)
            {
                _S1540 = b_8 == 1U;
            }
            else
            {
                _S1540 = false;
            }
            if(_S1540)
            {
                _S1541 = (_S1403.x) == (_S1403.y);
            }
            else
            {
                _S1541 = false;
            }
            BSDFMaterial _S1627 = _S1400.material;
            bool _S1628 = isTranslucent_0(&_S1627);
            if(_S1628)
            {
                _S1542 = _S1622;
            }
            else
            {
                _S1542 = false;
            }
            if(_S1542)
            {
                _S1543 = (dot_0(throughput_8, surface_12.geometry_n)) < 0.0f;
            }
            else
            {
                _S1543 = false;
            }
            if(nee_0)
            {
                _S1544 = !_S1537;
            }
            else
            {
                _S1544 = false;
            }
            if(_S1544)
            {
                _S1545 = !wrong_side_0;
            }
            else
            {
                _S1545 = false;
            }
            if(_S1545)
            {
                float _S1629 = (&lobe_5)->pdf;
                float3  _S1630 = (&ray_2)->origin;
                float3  _S1631 = _slang_select(_S1415, _S1218,_S1401.smooth_n);
                float3  _S1632 = (&ray_2)->origin;
                FKSurface _S1633 = surface_12;
                float3  _S1634 = - _S1401.smooth_n;
                float3  _S1635 = _slang_select(_S1543, _S1634,_S1401.smooth_n);
                NEEVertex _S1636 = NEEVertex_x24init_0(false, _S1629, _S1630, _S1631, _S1632 + make_float3 (_S1633.geometry_offset) * _S1635);
                nee_vertex_0 = _S1636;
            }
            else
            {
                if(_S1410)
                {
                    _S1546 = true;
                }
                else
                {
                    bool _S1637 = b_8 != 1U;
                    if(_S1637)
                    {
                        _S1546 = true;
                    }
                    else
                    {
                        _S1546 = (_S1403.x) != (_S1403.y);
                    }
                }
                if(_S1546)
                {
                    (&nee_vertex_0)->none = true;
                }
            }
            bool _S1638 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1638)
            {
                if(_S1536)
                {
                    _S1546 = true;
                }
                else
                {
                    _S1546 = ((&lobe_5)->pdf * (&prev_0)->cos / ((&hit_4)->distance * (&hit_4)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S1546 = false;
            }
            bool _S1639 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1639)
            {
                if(_S1536)
                {
                    _S1547 = true;
                }
                else
                {
                    _S1547 = (_S1400.material.roughness) >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1547 = false;
            }
            if(_S1443)
            {
                bool _S1640 = !_S1546;
                if(_S1640)
                {
                    return _S1219;
                }
                bool _S1641 = _S1224 != 1U;
                if(_S1641)
                {
                    _S1548 = _S1224 != 2U;
                }
                else
                {
                    _S1548 = false;
                }
                if(_S1548)
                {
                    if(_S1451)
                    {
                        passes_0 = _S1232;
                    }
                    else
                    {
                        passes_0 = false;
                    }
                    if(passes_0)
                    {
                        float _S1642 = (&lobe_5)->pdf;
                        float _S1643 = _slang_select(nee_0, _S1642,0.0f);
                        float _S1644 = escapeWeight_0(_S1643, _S1559);
                        density_6 = _S1644;
                    }
                    else
                    {
                        density_6 = 1.0f;
                    }
                    return Shift_x24init_0(throughput_6 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf)) * r_8->radiance * make_float3 (density_6) / make_float3 (r_8->jac), density_4 * (&lobe_5)->pdf / r_8->jac);
                }
                float3  _S1645 = throughput_6 * make_float3 ((&lobe_5)->pdf);
                float _S1646 = density_4 * (&lobe_5)->pdf;
                throughput_9 = _S1645;
                density_6 = _S1646;
            }
            else
            {
                throughput_9 = throughput_6;
                density_6 = density_4;
            }
            uint _S1647 = (fcptLayers((hit_4)));
            bool _S1648 = _S1647 > 1U;
            if(_S1648)
            {
                _S1548 = (b_8 == 1U) != passes_0;
            }
            else
            {
                _S1548 = false;
            }
            if(viewed_1)
            {
                _S1549 = _S1548;
            }
            else
            {
                _S1549 = false;
            }
            if(_S1549)
            {
                return _S1219;
            }
            if(replay_1)
            {
                _S1550 = b_5 <= _S1236;
            }
            else
            {
                _S1550 = false;
            }
            if(_S1550)
            {
                _S1551 = _S1399;
            }
            else
            {
                _S1551 = false;
            }
            if(_S1551)
            {
                _S1552 = _S1546;
            }
            else
            {
                _S1552 = false;
            }
            if(_S1552)
            {
                _S1553 = true;
            }
            else
            {
                if(viewed_1)
                {
                    _S1553 = !_S1547;
                }
                else
                {
                    _S1553 = false;
                }
            }
            if(_S1553)
            {
                return _S1219;
            }
            if(viewed_1)
            {
                float3  _S1649 = throughput_9 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf));
                float _S1650 = (&lobe_5)->pdf;
                throughput_10 = _S1649;
                sky_pdf_2 = _S1650;
            }
            else
            {
                float3  _S1651 = throughput_9 * max_0((&lobe_5)->throughput, _S1218);
                throughput_10 = _S1651;
                sky_pdf_2 = density_6;
            }
            if(_S1420)
            {
                _S1554 = !_S1434;
            }
            else
            {
                _S1554 = false;
            }
            if(_S1554)
            {
                _S1555 = _S1399;
            }
            else
            {
                _S1555 = false;
            }
            bool _S1652;
            if(_S1555)
            {
                _S1652 = _S1546;
            }
            else
            {
                _S1652 = false;
            }
            if(_S1652)
            {
                chain_0 = here_0;
                uint _S1653 = insertBits_0((&chain_0)->path, b_8, 18U, 3U);
                uint _S1654 = _slang_select(nee_0, 1U,0U);
                uint _S1655 = insertBits_0(_S1653, _S1654, 21U, 1U);
                (&chain_0)->path = _S1655;
                float _S1656 = (&chain_0)->jac * (&lobe_5)->pdf;
                (&chain_0)->jac = _S1656;
                (&chain_0)->dir = throughput_8;
                chain_throughput_1 = throughput_10;
            }
            else
            {
                chain_throughput_1 = chain_throughput_0;
            }
            FKSurface _S1657 = surface_12;
            Vertex _S1658 = Vertex_x24init_0(_S1547, b_8, (&lobe_5)->pdf, (F32_abs((dot_0(surface_12.geometry_n, throughput_8)))), is_inside_6);
            prev_0 = _S1658;
            float _S1659 = (&lobe_5)->pdf;
            bool _S1660 = b_8 == 1U;
            bool _S1661;
            if(_S1660)
            {
                _S1661 = (_S1403.x) == (_S1403.y);
            }
            else
            {
                _S1661 = false;
            }
            float sky_pdf_3 = _slang_select(_S1661, sky_pdf_0,_S1659);
            float _S1662 = _slang_select(_S1410, 0.0f,sky_pdf_3);
            float _S1663 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_5)->pdf))))), (3.14159274101257324f)));
            bool _S1664 = !_S1537;
            float _S1665 = _slang_select(_S1664, _S1663,0.0f);
            float _S1666 = spread_1 + _S1665;
            bool _S1667;
            if(refracted_4)
            {
                _S1667 = !_S1543;
            }
            else
            {
                _S1667 = false;
            }
            bool is_inside_7;
            if(_S1667)
            {
                bool _S1668 = !is_inside_6;
                is_inside_7 = _S1668;
            }
            else
            {
                is_inside_7 = is_inside_6;
            }
            FKSurface _S1669 = surface_12;
            bool _S1670 = boundsVolume_0(&_S1669);
            bool _S1671;
            if(_S1670)
            {
                _S1671 = !_S1548;
            }
            else
            {
                _S1671 = false;
            }
            if(_S1671)
            {
                FKSurface faced_2 = surface_12;
                float3  _S1672 = - _S1657.geometry_n;
                float3  _S1673 = _slang_select(turned_1, _S1672,_S1657.geometry_n);
                (&faced_2)->geometry_n = _S1673;
                FKMedium _S1674 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S1675 = (fcptOutsideMedium((hit_4)));
                FKSurface _S1676 = faced_2;
                FKMedium _S1677 = _S1674;
                FKMedium _S1678 = _S1675;
                MediumSides _S1679 = mediumSides_0(&_S1676, &_S1677, filling_2, (&ray_2)->unit_direction, &_S1678);
                bool _S1680 = ((dot_0(throughput_8, _S1657.geometry_n)) > 0.0f) == ((dot_0(_S1657.geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S1681 = _slang_select(_S1680, _S1679.front.scatter,_S1679.behind.scatter);
                scatter_in_0 = _S1681;
                float3  _S1682 = _slang_select(_S1680, _S1679.front.extinction,_S1679.behind.extinction);
                extinction_in_0 = _S1682;
                float _S1683 = _slang_select(_S1680, _S1679.front.g,_S1679.behind.g);
                g_in_0 = _S1683;
                uint _S1684 = _S1679.fillings.x;
                uint _S1685 = _S1679.fillings.y;
                uint _S1686 = _slang_select(_S1680, _S1685,_S1684);
                bool _S1687 = (fcptVaryingUsed());
                uint _S1688 = _slang_select(_S1687, _S1686,4294967295U);
                filling_2 = _S1688;
            }
            (&ray_2)->unit_direction = throughput_8;
            bool _S1689 = !_S1548;
            if(_S1689)
            {
                FKSurface _S1690 = surface_12;
                float _S1691 = _slang_select(straight_0, 0.0f,_S1690.geometry_offset);
                float3  _S1692 = - _S1401.smooth_n;
                bool _S1693 = is_inside_7 != _S1543;
                float3  _S1694 = _slang_select(_S1693, _S1692,_S1401.smooth_n);
                float3  _S1695 = (&ray_2)->origin + make_float3 (_S1691) * _S1694;
                (&ray_2)->origin = _S1695;
            }
            throughput_9 = throughput_10;
            chain_throughput_0 = chain_throughput_1;
            density_6 = sky_pdf_2;
            passes_0 = _S1548;
            viewed_1 = _S1541;
            sky_pdf_2 = _S1662;
            spread_4 = _S1666;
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
            spread_4 = spread_1;
            straight_0 = false;
            is_inside_5 = is_inside_6;
        }
        uint _S1696 = (fcptMaxBounces());
        bool _S1697 = b_5 >= _S1696;
        if(_S1697)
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
                uint _S1698 = (fcptMaxBounces());
                wrong_side_0 = b_5 > _S1698;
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
            return _S1219;
        }
        float density_7;
        if(_S1420)
        {
            if(_S1367)
            {
                float3  _S1699 = throughput_9 * emission_1;
                Reservoir candidate_8 = chain_0;
                uint _S1700 = extractBits_0((&chain_0)->path, 10U, 2U);
                bool _S1701 = _S1700 == 1U;
                if(_S1701)
                {
                    float3  _S1702 = safeDivide(_S1699, chain_throughput_0);
                    (&candidate_8)->radiance = _S1702;
                }
                Reservoir _S1703 = withEnd(candidate_8, 2U, b_5, _S1699);
                offer(sel_7, _S1703, _S1699 * make_float3 (scale_3) / make_float3 (density_6));
            }
            if(_S1367)
            {
                _S1490 = true;
            }
            else
            {
                _S1490 = scatter_2;
            }
            if(_S1490)
            {
                float _S1704 = survivalProbability(throughput_9, density_6);
                density_7 = _S1704;
            }
            else
            {
                density_7 = 1.0f;
            }
            uint _S1705 = stream(_S1248, b_5 + 128U);
            Random _S1706 = pcg(_S1705);
            bool _S1707 = density_7 < (_S1706.value);
            if(_S1707)
            {
                _S1535 = true;
            }
            else
            {
                _S1535 = refracted_4;
            }
            if(_S1535)
            {
                break;
            }
            float _S1708 = density_6 * density_7;
            density_7 = _S1708;
        }
        else
        {
            density_7 = density_6;
        }
        uint _S1709 = layer_0 ^ 1U;
        uint _S1710 = _slang_select(passes_0, _S1709,0U);
        if(passes_0)
        {
            (&prev_0)->rough = false;
            (&hit_4)->distance = 0.0f;
            b_8 = b_5;
            viewed_0 = viewed_1;
            throughput_2 = throughput_9;
            density_2 = density_7;
            sky_pdf_0 = sky_pdf_2;
            spread_1 = spread_4;
            uint _S1711 = b_8 + 1U;
            b_5 = _S1711;
            layer_0 = _S1710;
            continue;
        }
        FKRay _S1712 = ray_2;
        float _S1713 = distance_1(reconnection_0, (&ray_2)->origin) * 1.0010000467300415f;
        if(replay_1)
        {
            _S1490 = _S1444;
        }
        else
        {
            _S1490 = false;
        }
        if(_S1490)
        {
            _S1535 = _S1223 == 1U;
        }
        else
        {
            _S1535 = false;
        }
        float _S1714 = _slang_select(_S1535, _S1713,4.294967296e+09f);
        bool _S1715 = !_S1410;
        if(straight_0)
        {
            _S1536 = true;
        }
        else
        {
            _S1536 = _S1410;
        }
        FKHit _S1716;
        if(_S1536)
        {
            _S1716 = hit_4;
        }
        else
        {
            _S1716 = _S1461;
        }
        FKHit _S1717 = (fcptTraverseInstanceBVH((_S1712), (_S1373), (_S1714), (_S1715), (_S1716), (viewed_1)));
        hit_4 = _S1717;
        if(replay_1)
        {
            _S1537 = _S1444;
        }
        else
        {
            _S1537 = false;
        }
        if(_S1537)
        {
            _S1538 = _S1223 == 1U;
        }
        else
        {
            _S1538 = false;
        }
        if(_S1538)
        {
            _S1539 = ((&hit_4)->instance_index) == (_S1237.instance_index);
        }
        else
        {
            _S1539 = false;
        }
        if(_S1539)
        {
            _S1540 = ((&hit_4)->triangle_index) == (_S1237.triangle_index);
        }
        else
        {
            _S1540 = false;
        }
        if(_S1540)
        {
            (&hit_4)->uv = _S1237.uv;
            float _S1718 = distance_1(reconnection_0, (&ray_2)->origin);
            (&hit_4)->distance = _S1718;
        }
        if(replay_1)
        {
            _S1541 = _S1444;
        }
        else
        {
            _S1541 = false;
        }
        if(_S1541)
        {
            _S1542 = _S1223 == 3U;
        }
        else
        {
            _S1542 = false;
        }
        if(_S1542)
        {
            _S1543 = ((&hit_4)->instance_index) != 4294967295U;
        }
        else
        {
            _S1543 = false;
        }
        if(_S1543)
        {
            return _S1219;
        }
        Reservoir _S1719 = chain_0;
        uint _S1720 = filling_2;
        for(;;)
        {
            bool _S1721 = (fcptVaryingUsed());
            if(_S1721)
            {
                _S1544 = _S1720 != 4294967295U;
            }
            else
            {
                _S1544 = false;
            }
            float _S1722;
            if(_S1544)
            {
                float _S1723 = (fcptMajorant((_S1720)));
                _S1722 = _S1723;
            }
            else
            {
                _S1722 = (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f;
            }
            if(replay_1)
            {
                _S1545 = _S1444;
            }
            else
            {
                _S1545 = false;
            }
            if(_S1545)
            {
                _S1546 = _S1223 == 1U;
            }
            else
            {
                _S1546 = false;
            }
            if(_S1546)
            {
                _S1547 = _S1722 > 0.0f;
            }
            else
            {
                _S1547 = false;
            }
            if(_S1547)
            {
                ended_0 = _S1219;
                sky_pdf_1 = sky_pdf_2;
                spread_2 = spread_4;
                width_4 = width_3;
                density_3 = density_7;
                throughput_10 = throughput_9;
                b_8 = b_5;
                _S1548 = true;
                break;
            }
            bool _S1724 = (&prev_0)->rough;
            if(_S1724)
            {
                _S1548 = !(_S1722 > 0.0f);
            }
            else
            {
                _S1548 = false;
            }
            (&prev_0)->rough = _S1548;
            uint _S1725 = b_5 + 320U;
            bool _S1726 = b_5 == 4294967295U;
            uint _S1727 = _slang_select(_S1726, 384U,_S1725);
            uint _S1728 = stream(_S1248, _S1727);
            uint tracking_1 = _S1728;
            weight_1 = throughput_3;
            glowed_0 = _S1218;
            b_8 = b_5;
            throughput_10 = throughput_9;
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
                    _S1217 = int(2);
                    break;
                }
                uint _S1729 = b_8 + 320U;
                bool _S1730 = b_8 == 4294967295U;
                uint _S1731 = _slang_select(_S1730, 384U,_S1729);
                uint _S1732 = stream(_S1248, _S1731);
                Random _S1733 = pcg(_S1732);
                float _S1734 = - (F32_log((1.0f - _S1733.value))) / _S1722;
                if(_S1544)
                {
                    float3  _S1735 = (&ray_2)->origin;
                    float3  _S1736 = (&ray_2)->unit_direction;
                    float _S1737 = (&hit_4)->distance;
                    uint _S1738 = _slang_select(_S1730, 0U,b_8);
                    uint _S1739 = (&prev_0)->lobe;
                    uint _S1740 = _slang_select(_S1730, 3U,_S1739);
                    float _S1741 = (fcptTrackMedium((_S1720), (_S1735), (_S1736), (_S1737), (&tracking_1), (&weight_1), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1738), (_S1740), (_S1730)));
                    spread_3 = _S1741;
                }
                else
                {
                    spread_3 = _S1734;
                }
                bool _S1742 = !(spread_3 < ((&hit_4)->distance));
                if(_S1742)
                {
                    _S1217 = int(2);
                    break;
                }
                if(_S1544)
                {
                    _S1549 = _S1420;
                }
                else
                {
                    _S1549 = false;
                }
                if(_S1549)
                {
                    uint _S1743 = b_8 + 1U;
                    uint _S1744 = (fcptMaxBounces());
                    _S1550 = _S1743 <= _S1744;
                }
                else
                {
                    _S1550 = false;
                }
                if(_S1550)
                {
                    float3  _S1745 = throughput_10 * glowed_0 / make_float3 (density_3);
                    float3  _S1746 = sel_7->glow + _S1745;
                    sel_7->glow = _S1746;
                }
                else
                {
                }
                glowed_0 = _S1218;
                uint b_9 = b_8 + 1U;
                uint _S1747 = (fcptMaxBounces());
                bool _S1748 = b_9 > _S1747;
                if(_S1748)
                {
                    _S1217 = int(1);
                    ended_0 = _S1219;
                    spread_3 = spread_2;
                    width_5 = width_4;
                    throughput_8 = throughput_10;
                    b_6 = b_9;
                    break;
                }
                float3  _S1749 = (&ray_2)->origin + make_float3 (spread_3) * (&ray_2)->unit_direction;
                (&ray_2)->origin = _S1749;
                float3  _S1750 = flightWeight_0(scatter_in_0, extinction_in_0, _S1722, spread_3, true);
                float3  _S1751 = weight_1;
                float3  _S1752 = _slang_select(_S1544, _S1751,_S1750);
                float3  throughput_11 = throughput_10 * _S1752;
                uint _S1753 = stream(_S1248, b_9 + 320U);
                tracking_1 = _S1753;
                weight_1 = throughput_3;
                float width_7 = width_4 + spread_2 * spread_3;
                float _S1754 = spread_2 + 3.14159274101257324f;
                if(_S1420)
                {
                    _S1551 = true;
                }
                else
                {
                    bool _S1755 = b_9 == _S1236;
                    if(_S1755)
                    {
                        _S1551 = !_S1544;
                    }
                    else
                    {
                        _S1551 = false;
                    }
                }
                TreeSample light_4;
                if(_S1551)
                {
                    float3  _S1756 = (&ray_2)->origin;
                    float3  _S1757 = (&ray_2)->unit_direction;
                    float3  _S1758 = (&ray_2)->unit_direction;
                    uint _S1759 = stream(_S1248, b_9 + 64U);
                    float3  _S1760 = extinction_in_0;
                    float3  _S1761 = extinction_in_0;
                    uint2  _S1762 = make_uint2 (_S1720);
                    float3  _S1763 = (&ray_2)->unit_direction;
                    uint _S1764 = arrivalLobe_0(b_9, (&prev_0)->lobe);
                    FKHit _S1765 = _S1461;
                    ShadowContext _S1766 = ShadowContext_x24init_0(_S1760, _S1761, _S1762, _S1763, b_9, _S1764, false, spread_3, width_7, &_S1765, false);
                    ShadowContext _S1767 = _S1766;
                    TreeSample _S1768 = sampleLightTree_0(_S1756, _S1757, _S1758, 0.0f, true, _S1759, &_S1767);
                    light_4 = _S1768;
                }
                else
                {
                    light_4 = _S1458;
                }
                float _S1769 = phaseHG_0(g_in_0, dot_0((&ray_2)->unit_direction, light_4.dir));
                uint _S1770 = (fcptMaxBounces());
                bool _S1771 = b_9 < _S1770;
                if(_S1771)
                {
                    _S1552 = (light_4.density) > 0.0f;
                }
                else
                {
                    _S1552 = false;
                }
                float _S1772 = _slang_select(_S1552, _S1769,0.0f);
                float3  _S1773 = throughput_11 * light_4.radiance;
                float _S1774 = powerHeuristic(light_4.density, _S1772);
                float3  _S1775 = _S1773 * make_float3 (_S1769 * _S1774);
                float3  _S1776 = _slang_select(_S1551, _S1775,_S1218);
                if(replay_1)
                {
                    _S1553 = b_9 == _S1236;
                }
                else
                {
                    _S1553 = false;
                }
                if(_S1553)
                {
                    bool _S1777 = _S1223 == 2U;
                    if(_S1777)
                    {
                        float _S1778 = rgb_to_greyscale(_S1776);
                        _S1554 = _S1778 > 0.0f;
                    }
                    else
                    {
                        _S1554 = false;
                    }
                    if(_S1554)
                    {
                        Shift _S1779 = Shift_x24init_0(_S1776, 1.0f);
                        _S1217 = int(1);
                        ended_0 = _S1779;
                        spread_3 = _S1754;
                        width_5 = width_7;
                        throughput_8 = throughput_11;
                        b_6 = b_9;
                        break;
                    }
                    _S1217 = int(1);
                    ended_0 = _S1219;
                    spread_3 = _S1754;
                    width_5 = width_7;
                    throughput_8 = throughput_11;
                    b_6 = b_9;
                    break;
                }
                if(replay_1)
                {
                    uint _S1780 = (fcptMaxBounces());
                    _S1554 = b_9 >= _S1780;
                }
                else
                {
                    _S1554 = false;
                }
                if(_S1554)
                {
                    _S1217 = int(1);
                    ended_0 = _S1219;
                    spread_3 = _S1754;
                    width_5 = width_7;
                    throughput_8 = throughput_11;
                    b_6 = b_9;
                    break;
                }
                if(_S1420)
                {
                    Reservoir candidate_9 = _S1719;
                    uint _S1781 = extractBits_0(_S1719.path, 10U, 2U);
                    bool _S1782 = _S1781 == 1U;
                    if(_S1782)
                    {
                        float3  _S1783 = safeDivide(_S1776, chain_throughput_0);
                        (&candidate_9)->radiance = _S1783;
                    }
                    else
                    {
                        uint _S1784 = insertBits_0(0U, b_9 + 1U, 5U, 5U);
                        uint _S1785 = insertBits_0(_S1784, 2U, 10U, 2U);
                        (&candidate_9)->path = _S1785;
                    }
                    Reservoir _S1786 = withEnd(candidate_9, 0U, b_9, _S1776);
                    offer(sel_7, _S1786, _S1776 * make_float3 (scale_3) / make_float3 (density_3));
                    float _S1787 = survivalProbability(throughput_11, density_3);
                    uint _S1788 = stream(_S1248, b_9 + 128U);
                    Random _S1789 = pcg(_S1788);
                    bool _S1790 = _S1787 < (_S1789.value);
                    if(_S1790)
                    {
                        _S1555 = true;
                    }
                    else
                    {
                        uint _S1791 = (fcptMaxBounces());
                        _S1555 = b_9 >= _S1791;
                    }
                    if(_S1555)
                    {
                        _S1217 = int(1);
                        ended_0 = _S1219;
                        spread_3 = _S1754;
                        width_5 = width_7;
                        throughput_8 = throughput_11;
                        b_6 = b_9;
                        break;
                    }
                    float _S1792 = density_3 * _S1787;
                    density_3 = _S1792;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S1793 = stream(_S1248, b_9);
                float3  _S1794 = samplePhase_0(g_in_0, (&ray_2)->unit_direction, _S1793, &phase_pdf_1);
                (&ray_2)->unit_direction = _S1794;
                NEEVertex _S1795 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_2)->origin, _S1218, (&ray_2)->origin);
                nee_vertex_0 = _S1795;
                Vertex _S1796 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_5);
                prev_0 = _S1796;
                float _S1797 = (&prev_0)->pdf;
                FKRay _S1798 = ray_2;
                FKHit _S1799 = (fcptTraverseInstanceBVH((_S1798), (true), (4.294967296e+09f), (false), (_S1461), (false)));
                hit_4 = _S1799;
                b_8 = b_9;
                throughput_10 = throughput_11;
                spread_2 = _S1754;
                width_4 = width_7;
                sky_pdf_1 = _S1797;
            }
            if(_S1217 != int(2))
            {
                spread_2 = spread_3;
                width_4 = width_5;
                throughput_10 = throughput_8;
                b_8 = b_6;
                _S1548 = true;
                break;
            }
            ended_0 = _S1219;
            _S1548 = false;
            break;
        }
        if(_S1548)
        {
            return ended_0;
        }
        if(viewed_1)
        {
            _S1549 = b_8 == b_5;
        }
        else
        {
            _S1549 = false;
        }
        bool _S1800 = ((&hit_4)->instance_index) == 4294967295U;
        if(_S1800)
        {
            bool _S1801 = !(&nee_vertex_0)->none;
            float _S1802 = _slang_select(_S1801, sky_pdf_1,0.0f);
            float _S1803 = escapeWeight_0(_S1802, (&ray_2)->unit_direction);
            float3  _S1804 = environment_0((&ray_2)->unit_direction, b_8, (&prev_0)->lobe);
            float3  _S1805 = throughput_10 * _S1804;
            if(replay_1)
            {
                bool _S1806 = b_8 == _S1236;
                if(_S1806)
                {
                    passes_0 = _S1223 == 3U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    return Shift_x24init_0(_S1805 * make_float3 (_S1803) / make_float3 (r_8->jac), density_3 / r_8->jac);
                }
                if(_S1235)
                {
                    passes_0 = _S1232;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = b_8 == _S1221;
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
                    return Shift_x24init_0(_S1805 * make_float3 (_S1803), 1.0f);
                }
                return _S1219;
            }
            Reservoir candidate_10 = chain_0;
            uint _S1807 = extractBits_0((&chain_0)->path, 10U, 2U);
            bool _S1808 = _S1807 == 1U;
            if(_S1808)
            {
                uint _S1809 = extractBits_0((&chain_0)->path, 5U, 5U);
                bool _S1810 = _S1809 == b_8;
                float _S1811 = _slang_select(_S1810, 1.0f,_S1803);
                float3  _S1812 = safeDivide(_S1805 * make_float3 (_S1811), chain_throughput_0);
                (&candidate_10)->radiance = _S1812;
            }
            else
            {
                bool _S1813 = (&prev_0)->rough;
                if(_S1813)
                {
                    uint _S1814 = insertBits_0(0U, b_8 + 1U, 5U, 5U);
                    uint _S1815 = insertBits_0(_S1814, 3U, 10U, 2U);
                    uint _S1816 = insertBits_0(_S1815, (&prev_0)->lobe, 15U, 3U);
                    bool _S1817 = (&prev_0)->inside;
                    uint _S1818 = _slang_select(_S1817, 1U,0U);
                    uint _S1819 = insertBits_0(_S1816, _S1818, 22U, 1U);
                    (&candidate_10)->path = _S1819;
                    (&candidate_10)->jac = (&prev_0)->pdf;
                    (&candidate_10)->dir = (&ray_2)->unit_direction;
                }
            }
            float3  _S1820 = _S1805 * make_float3 (_S1803);
            Reservoir _S1821 = withEnd(candidate_10, 3U, b_8, _S1820);
            offer(sel_7, _S1821, _S1820 * make_float3 (scale_3) / make_float3 (density_3));
            break;
        }
        float3  _S1822 = (&ray_2)->origin + make_float3 ((&hit_4)->distance) * (&ray_2)->unit_direction;
        (&ray_2)->origin = _S1822;
        bool _S1823 = (fcptVaryingUsed());
        if(_S1823)
        {
            _S1550 = filling_2 != 4294967295U;
        }
        else
        {
            _S1550 = false;
        }
        if(_S1550)
        {
            if(_S1420)
            {
                float3  _S1824 = throughput_10 * glowed_0 / make_float3 (density_3);
                float3  _S1825 = sel_7->glow + _S1824;
                sel_7->glow = _S1825;
            }
            float3  _S1826 = throughput_10 * weight_1;
            throughput_8 = _S1826;
        }
        else
        {
            float3  _S1827 = flightWeight_0(scatter_in_0, extinction_in_0, (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f, (&hit_4)->distance, false);
            float3  _S1828 = throughput_10 * _S1827;
            throughput_8 = _S1828;
        }
        float _S1829 = width_4 + spread_2 * (&hit_4)->distance;
        viewed_0 = _S1549;
        width_3 = _S1829;
        throughput_2 = throughput_8;
        density_2 = density_3;
        sky_pdf_0 = sky_pdf_1;
        spread_1 = spread_2;
        uint _S1711 = b_8 + 1U;
        b_5 = _S1711;
        layer_0 = _S1710;
    }
    return _S1219;
}

__device__ static const FixedArray<float, 4>  HAIR_TILTS_0 = { {
    -2.0f, 1.0f, 4.0f, 0.0f
} };
__device__ static const FixedArray<float, 4>  HAIR_WIDTHS_0 = { {
    1.0f, 0.5f, 2.0f, 2.0f
} };
static __device__ float3  clamp_2(float3  x_26, float3  minBound_2, float3  maxBound_2)
{
    return min_1(max_0(x_26, minBound_2), maxBound_2);
}

static __device__ float3  tan_0(float3  x_27)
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
        *_slang_vector_get_element_ptr(&result_15, i_27) = (F32_tan((_slang_vector_get_element(x_27, i_27))));
        i_27 = i_27 + int(1);
    }
    return result_15;
}

static __device__ float3  acos_0(float3  x_28)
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
        *_slang_vector_get_element_ptr(&result_16, i_28) = (F32_acos((_slang_vector_get_element(x_28, i_28))));
        i_28 = i_28 + int(1);
    }
    return result_16;
}

static __device__ float3  abs_0(float3  x_29)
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
        *_slang_vector_get_element_ptr(&result_17, i_29) = (F32_abs((_slang_vector_get_element(x_29, i_29))));
        i_29 = i_29 + int(1);
    }
    return result_17;
}

__device__ Random normal_distribution(uint state_3)
{
    Random _S1830 = pcg(state_3);
    Random _S1831 = pcg(_S1830.state);
    float _S1832 = 6.28318548202514648f * _S1830.value;
    float _S1833 = (F32_sqrt((-2.0f * clamp_1((F32_log((_S1831.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S1831.state, _S1833 * (F32_cos((_S1832))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_4, float3  value_2)
{
    RandomSphere _S1834;
    (&_S1834)->state = state_4;
    (&_S1834)->value = value_2;
    return _S1834;
}

__device__ RandomSphere random_sphere(uint state_5)
{
    Random _S1835 = normal_distribution(state_5);
    Random _S1836 = normal_distribution(_S1835.state);
    Random _S1837 = normal_distribution(_S1836.state);
    float3  _S1838 = make_float3 (_S1835.value, _S1836.value, _S1837.value);
    float3  _S1839 = ((((_S1838)) * make_float3(rnorm3df(((_S1838)).x, ((_S1838)).y, ((_S1838)).z))));
    return RandomSphere_x24init_0(_S1837.state, _S1839);
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_13)
{
    float3  _S1840 = p1_0 - p0_0;
    float3  _S1841 = p2_0 - p0_0;
    float2  _S1842 = uv1_0 - uv0_0;
    float2  _S1843 = uv2_0 - uv0_0;
    float _S1844 = _S1842.x;
    float _S1845 = _S1843.y;
    float _S1846 = _S1842.y;
    float _S1847 = _S1843.x;
    float _S1848 = _S1844 * _S1845 - _S1846 * _S1847;
    float _S1849 = 1.0f / _S1848;
    float3  t_22 = (_S1840 * make_float3 (_S1845) - _S1841 * make_float3 (_S1846)) * make_float3 (_S1849);
    float3  _S1850 = (_S1841 * make_float3 (_S1844) - _S1840 * make_float3 (_S1847)) * make_float3 (_S1849);
    float3  _S1851 = t_22 - n_13 * make_float3 (dot_0(n_13, t_22));
    float3  _S1852 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_13);
    bool _S1853 = (dot_0(_S1851, _S1851)) > 0.0f;
    float3  _S1854 = _slang_select(_S1853, _S1851,_S1852);
    float3  _S1855 = ((((_S1854)) * make_float3(rnorm3df(((_S1854)).x, ((_S1854)).y, ((_S1854)).z))));
    bool _S1856 = (dot_0(cross_0(n_13, _S1855), _S1850)) > 0.0f;
    float3  t_23;
    if(_S1856)
    {
        float3  _S1857 = negate_0(_S1855);
        t_23 = _S1857;
    }
    else
    {
        t_23 = _S1855;
    }
    float3  _S1858 = cross_0(n_13, t_23);
    return makeMatrix<float, 3, 3> (t_23, _S1858, n_13);
}

__device__ float3  tangentToWorldNormalMap(float3  v_5, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_5, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_4, float3  uvw_0, float3  position_1)
{
    float3  _S1859 = t1_0 - t0_0;
    float3  _S1860 = t2_2 - t0_0;
    float3  _S1861 = t2_2 - t1_0;
    float _S1862 = (F32_min((length_0(_S1859)), ((F32_min((length_0(_S1860)), (length_0(_S1861)))))));
    float3  _S1863 = make_float3 (distance_1(position_1, t0_0), distance_1(position_1, t1_0), distance_1(position_1, t2_2));
    float3  _S1864 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S1865 = dot_0(geometry_n_4, _S1864);
    float3  _S1866 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S1867 = dot_0(geometry_n_4, _S1866);
    float3  _S1868 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S1869 = acos_0(min_1(abs_0(make_float3 (_S1865, _S1867, dot_0(geometry_n_4, _S1868))), make_float3 (1.0f)));
    float3  _S1870 = clamp_2(tan_0(_S1869), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_1(dot_0(_S1863 * _S1870, uvw_0), 0.0f, _S1862 * 0.125f);
}

__device__ float3  straightThrough(BSDFMaterial material_23)
{
    return make_float3 (material_23.transmission * (1.0f - material_23.metallic)) * sqrt_0(material_23.albedo);
}

__device__ float hairRow(float3  in_dir_11, float3  t_24, float3  out_dir_3, uint p_15, float w_2, float alpha_20, uint nt_0)
{
    uint _S1871 = p_15 % 4U;
    float _S1872 = w_2 * HAIR_WIDTHS_0[_S1871];
    float _S1873 = (F32_asin((clamp_1(dot_0(out_dir_3, t_24), -1.0f, 1.0f)))) - (F32_asin((clamp_1(dot_0(in_dir_11, t_24), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S1871] * alpha_20;
    return ((F32_asinh((_S1873 / _S1872))) / (F32_asinh((3.14159274101257324f / _S1872))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_12, float3  t_25, float3  out_dir_4, uint np_0)
{
    float3  _S1874 = worldToTangent(out_dir_4, t_25);
    float3  _S1875 = worldToTangent(in_dir_12, t_25);
    return (F32_frac((((F32_atan2((_S1874.z), (_S1874.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S1875.z), (1.17549435082228751e-38f - _S1875.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_13, float3  t_26, uint p_16, float row_0, float column_0, float w_3, float alpha_21, uint nt_1, uint np_1)
{
    float3  _S1876 = worldToTangent(in_dir_13, t_26);
    uint _S1877 = p_16 % 4U;
    float _S1878 = w_3 * HAIR_WIDTHS_0[_S1877];
    float _S1879 = (F32_asin((clamp_1(dot_0(in_dir_13, t_26), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S1877] * alpha_21 + _S1878 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S1878))))));
    float _S1880 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S1876.z), (1.17549435082228751e-38f - _S1876.x)));
    float _S1881 = (F32_cos((_S1879)));
    float3  _S1882 = tangentToWorld(make_float3 (_S1881 * (F32_cos((_S1880))), (F32_sin((_S1879))), _S1881 * (F32_sin((_S1880)))), t_26);
    return _S1882;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_14, BSDFMaterial material_24, float coverage_1)
{
    float3  _S1883;
    if((material_24.ior) == 1.0f)
    {
        float3  _S1884 = straightThrough(material_24);
        _S1883 = _S1884;
    }
    else
    {
        _S1883 = make_float3 (0.0f);
    }
    return _S1883 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ Shift walk_hook(Domain dom_8, Reservoir r_9, bool replay_2, float scale_4, Selection * sel_8)
{
    Domain _S1885 = dom_8;
    Reservoir _S1886 = r_9;
    Shift _S1887 = walk_0(&_S1885, &_S1886, replay_2, scale_4, sel_8);
    return _S1887;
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
