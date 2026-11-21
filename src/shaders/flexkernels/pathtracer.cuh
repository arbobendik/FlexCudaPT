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

static __device__ float3  environment_0(float3  dir_3, uint depth_0, uint lobe_0)
{
    uint2  _S300 = (fcptEnvironmentMapSize());
    bool _S301 = all_0(_S300 > make_uint2 (1U));
    if(_S301)
    {
        float3  _S302 = (fcptEnvMapSample((dir_3), (depth_0), (lobe_0)));
        return _S302;
    }
    float3  _S303 = (fcptAmbient());
    return _S303;
}

static __device__ bool environmentMapped_0()
{
    uint2  _S304 = (fcptEnvironmentCdfSize());
    bool _S305 = !all_0(_S304 > make_uint2 (1U));
    if(_S305)
    {
        return false;
    }
    uint2  _S306 = (fcptEnvironmentMapSize());
    return all_0(_S306 > make_uint2 (1U));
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
    uint2  _S307 = (fcptEnvironmentCdfSize());
    uint2  _S308 = _S307 - make_uint2 (1U, 0U);
    float3  _S309 = skyFrame_0(dir_4);
    float2  _S310 = make_float2 ((F32_atan2((- _S309.z), (- _S309.x))) / 6.28318548202514648f + 0.5f, (F32_acos((clamp_1(_S309.y, -1.0f, 1.0f)))) / 3.14159274101257324f);
    float2  _S311 = make_float2 ((float)_S308.x, (float)_S308.y);
    float2  _S312 = _S310 * _S311;
    uint2  _S313 = make_uint2 ((uint)_S312.x, (uint)_S312.y);
    uint2  _S314 = min_0(_S313, _S308 - make_uint2 (1U));
    float4  _S315 = (fcptEnvironmentCdf((_S314)));
    float _S316 = _S315.y;
    uint _S317 = _S308.x;
    float4  _S318 = (fcptEnvironmentCdf((make_uint2 (_S317, _S314.y))));
    float _S319 = _S316 * _S318.y;
    return _S319 * float(_S317 * _S308.y) / (19.73921012878417969f * length_1(float2 {_S309.x, _S309.z}));
}

static __device__ float escapeWeight_0(float pdf_0, float3  dir_5)
{
    bool _S320 = pdf_0 <= 0.0f;
    bool _S321;
    if(_S320)
    {
        _S321 = true;
    }
    else
    {
        bool _S322 = environmentMapped_0();
        _S321 = !_S322;
    }
    if(_S321)
    {
        return 1.0f;
    }
    float _S323 = environmentPdf_0(dir_5);
    return pdf_0 / (pdf_0 + _S323);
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
    Random _S324;
    (&_S324)->state = state_0;
    (&_S324)->value = value_0;
    return _S324;
}

__device__ Random pcg(uint state_1)
{
    uint _S325 = hash(state_1);
    float value_1 = float(_S325 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S325, value_1);
}

__device__ static const FixedArray<float, 243>  SPECTRAL_PRIMARIES_0 = { {
    0.028201999142766f, 9.99999997475242708e-07f, 0.97179698944091797f, 0.02820000052452087f, 0.0f, 0.97180002927780151f, 0.02819300070405006f, 0.0f, 0.97180700302124023f, 0.0281750001013279f, 0.0f, 0.9718250036239624f, 0.02813299931585789f, 0.0f, 0.97186702489852905f, 0.02804199978709221f, 0.0f, 0.9719579815864563f, 0.02786399982869625f, 0.0f, 0.97213602066040039f, 0.0275299996137619f, 0.0f, 0.9724699854850769f, 0.02692800015211105f, 0.0f, 0.97307199239730835f, 0.02592499926686287f, 0.0f, 0.97407501935958862f, 0.02444599941372871f, 0.0f, 0.97555398941040039f, 0.02258899994194508f, 0.0f, 0.97741097211837769f, 0.02068600058555603f, 0.0f, 0.97931402921676636f, 0.01939599961042404f, 0.0f, 0.98060399293899536f, 0.01972600072622299f, 0.0f, 0.9802740216255188f, 0.02305700071156025f, 0.0f, 0.97694301605224609f, 0.0282990001142025f, 0.00548999989405274f, 0.96621102094650269f, 0.02276800014078617f, 0.04560500010848045f, 0.93162697553634644f, 0.0118180001154542f, 0.11352799832820892f, 0.87465399503707886f, 0.00192399998195469f, 0.20037899911403656f, 0.79769700765609741f, 0.0f, 0.29692500829696655f, 0.70307499170303345f, 0.0f, 0.40064999461174011f, 0.5993499755859375f, 0.0f, 0.50742298364639282f, 0.49257698655128479f, 0.0f, 0.61289197206497192f, 0.38710799813270569f, 0.0f, 0.71311402320861816f, 0.28688600659370422f, 0.0f, 0.8042140007019043f, 0.1957859992980957f, 0.0f, 0.88220900297164917f, 0.11779099702835083f, 0.0f, 0.94313102960586548f, 0.05686900019645691f, 0.0f, 0.98336499929428101f, 0.01663500070571899f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99855601787567139f, 0.00144400005228817f, 0.0f, 0.97892600297927856f, 0.02107400074601173f, 0.03028500080108643f, 0.92923498153686523f, 0.04047999903559685f, 0.10447199642658234f, 0.84615302085876465f, 0.04937500134110451f, 0.21104000508785248f, 0.73897498846054077f, 0.04998499900102615f, 0.33820000290870667f, 0.61719298362731934f, 0.04460699856281281f, 0.47420701384544373f, 0.49019300937652588f, 0.03559999912977219f, 0.60847699642181396f, 0.3664110004901886f, 0.02511199936270714f, 0.73185497522354126f, 0.25317299365997314f, 0.01497200038284063f, 0.83687901496887207f, 0.15642799437046051f, 0.00669299997389317f, 0.91802400350570679f, 0.08053100109100342f, 0.00144499994348735f, 0.97194302082061768f, 0.02805699966847897f, 0.0f, 0.99879997968673706f, 0.00120000005699694f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999701976776123f, 9.99999997475242708e-07f, 1.99999999495048542e-06f, 0.99999499320983887f, 1.99999999495048542e-06f, 3.00000010611256585e-06f, 0.99999302625656128f, 1.99999999495048542e-06f, 4.99999987368937582e-06f, 0.99998897314071655f, 3.99999998990097083e-06f, 7.00000009601353668e-06f, 0.9999840259552002f, 6.00000021222513169e-06f, 0.00000999999974738f, 0.99997901916503906f, 0.0000079999999798f, 0.00001299999985349f, 0.99997401237487793f, 0.00000999999974738f, 0.0000159999999596f, 0.99997299909591675f, 0.00001200000042445f, 0.00001499999962107f, 0.99996697902679443f, 0.00001499999962107f, 0.00001800000063668f, 0.9999690055847168f, 0.00001499999962107f, 0.0000159999999596f, 0.9999619722366333f, 0.00001700000029814f, 0.00002099999983329f
} };
__device__ float upsample(float3  rgb_0, float wavelength_0)
{
    float _S326 = clamp_1((wavelength_0 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S327 = (U32_min((uint(_S326)), (79U)));
    uint _S328 = 3U * _S327;
    float3  _S329 = make_float3 (SPECTRAL_PRIMARIES_0[_S328], SPECTRAL_PRIMARIES_0[_S328 + 1U], SPECTRAL_PRIMARIES_0[_S328 + 2U]);
    float3  _S330 = make_float3 (SPECTRAL_PRIMARIES_0[_S328 + 3U], SPECTRAL_PRIMARIES_0[_S328 + 4U], SPECTRAL_PRIMARIES_0[_S328 + 5U]);
    return dot_0(rgb_0, _S329 + (_S330 - _S329) * make_float3 (_S326 - float(_S327)));
}

__device__ BSDFMaterial atWavelength(BSDFMaterial material_0, float wavelength_1)
{
    BSDFMaterial at_0 = material_0;
    float _S331 = upsample(material_0.albedo, wavelength_1);
    float3  _S332 = make_float3 (_S331);
    (&at_0)->albedo = _S332;
    float _S333 = upsample(material_0.emissive, wavelength_1);
    float3  _S334 = make_float3 (_S333);
    (&at_0)->emissive = _S334;
    float _S335 = upsample(material_0.absorption, wavelength_1);
    float3  _S336 = make_float3 (_S335);
    (&at_0)->absorption = _S336;
    float _S337 = upsample(material_0.specular_tint, wavelength_1);
    float3  _S338 = make_float3 (_S337);
    (&at_0)->specular_tint = _S338;
    float _S339 = upsample(material_0.translucent, wavelength_1);
    float3  _S340 = make_float3 (_S339);
    (&at_0)->translucent = _S340;
    float _S341 = upsample(material_0.sheen, wavelength_1);
    float3  _S342 = make_float3 (_S341);
    (&at_0)->sheen = _S342;
    return at_0;
}

__device__ BSDFMaterial pathMaterial(BSDFMaterial material_1, float wavelength_2)
{
    BSDFMaterial _S343;
    if(wavelength_2 > 0.0f)
    {
        BSDFMaterial _S344 = atWavelength(material_1, wavelength_2);
        _S343 = _S344;
    }
    else
    {
        _S343 = material_1;
    }
    return _S343;
}

static __device__ float3  negate_0(float3  x_13)
{
    return - x_13;
}

static __device__ float sign_0(float e_1)
{
    bool _S345 = e_1 < 0.0f;
    float _S346 = _slang_select(_S345, -1.0f,0.0f);
    bool _S347 = e_1 > 0.0f;
    float _S348 = _slang_select(_S347, 1.0f,_S346);
    return _S348;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S349;
    (&_S349)->tangent = tangent_0;
    (&_S349)->alphas = alphas_0;
    return _S349;
}

__device__ float3  tangentToWorld(float3  v_0, float3  n_1)
{
    float3  a_1 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S350 = (F32_abs((dot_0(n_1, a_1)))) > 0.9999847412109375f;
    float3  a_2;
    if(_S350)
    {
        float3  _S351 = make_float3 (1.0f, 0.0f, 0.0f);
        a_2 = _S351;
    }
    else
    {
        a_2 = a_1;
    }
    float3  _S352 = cross_0(n_1, a_2);
    float3  _S353 = ((((_S352)) * make_float3(rnorm3df(((_S352)).x, ((_S352)).y, ((_S352)).z))));
    float3  _S354 = cross_0(n_1, _S353);
    return make_float3 (v_0.x) * _S353 + make_float3 (v_0.y) * n_1 + make_float3 (v_0.z) * _S354;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_2, float3  n_i_0)
{
    float _S355 = material_2.roughness;
    float _S356 = _S355 * _S355;
    bool _S357 = (material_2.anisotropy) == 0.0f;
    bool _S358;
    if(_S357)
    {
        _S358 = true;
    }
    else
    {
        _S358 = !(_S356 > 0.0f);
    }
    if(_S358)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    float3  _S359 = material_2.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_2.tangent));
    float3  _S360 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
    bool _S361 = (dot_0(_S359, _S359)) > 0.0f;
    float3  _S362 = _slang_select(_S361, _S359,_S360);
    float3  _S363 = ((((_S362)) * make_float3(rnorm3df(((_S362)).x, ((_S362)).y, ((_S362)).z))));
    float _S364 = 6.28318548202514648f * material_2.anisotropic_rotation;
    float _S365 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_2.anisotropy))))));
    float _S366 = 1.0f / _S365;
    bool _S367 = (material_2.anisotropy) < 0.0f;
    float _S368 = _slang_select(_S367, _S366,_S365);
    return AnisotropicFrame_x24init_0(_S363 * make_float3 ((F32_cos((_S364)))) + cross_0(n_i_0, _S363) * make_float3 ((F32_sin((_S364)))), make_float2 (_S356 / _S368, _S356 * _S368));
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S369;
    (&_S369)->on = on_0;
    (&_S369)->albedo = albedo_0;
    return _S369;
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
    SheenProfile _S370 = SheenProfile_x24init_0(false, 0.0f);
    float _S371 = rgb_to_greyscale(material_3.sheen);
    bool _S372 = _S371 > 0.0f;
    SheenProfile profile_0;
    if(_S372)
    {
        float _S373 = clamp_1((F32_sqrt(((F32_max((dot_0(n_i_1, v_1)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S374 = (U32_min((uint(_S373)), (22U)));
        float _S375 = (F32_sqrt((0.05000000074505806f)));
        float _S376 = (F32_sqrt((0.00999999977648258f)));
        bool _S377 = (material_3.velvet) > 0.0f;
        float _S378 = _slang_select(_S377, _S376,_S375);
        float _S379 = (clamp_1((F32_sqrt(((F32_max((material_3.sheen_roughness), (0.0f)))))), _S378, 1.0f) - _S378) / (1.0f - _S378) * 23.0f;
        uint _S380 = (U32_min((uint(_S379)), (22U)));
        uint _S381 = _S374 * 24U + _S380;
        float _S382 = _S373 - float(_S374);
        float _S383 = _S379 - float(_S380);
        if(_S377)
        {
            uint _S384 = _S381 + 24U;
            float _S385 = VELVET_ALBEDO_0[_S381] + (VELVET_ALBEDO_0[_S384] - VELVET_ALBEDO_0[_S381]) * _S382;
            uint _S386 = _S381 + 1U;
            float _S387 = VELVET_ALBEDO_0[_S386] + (VELVET_ALBEDO_0[_S384 + 1U] - VELVET_ALBEDO_0[_S386]) * _S382;
            SheenProfile _S388 = SheenProfile_x24init_0(true, _S385 + (_S387 - _S385) * _S383);
            profile_0 = _S388;
        }
        else
        {
            uint _S389 = _S381 + 24U;
            float _S390 = SHEEN_ALBEDO_0[_S381] + (SHEEN_ALBEDO_0[_S389] - SHEEN_ALBEDO_0[_S381]) * _S382;
            uint _S391 = _S381 + 1U;
            float _S392 = SHEEN_ALBEDO_0[_S391] + (SHEEN_ALBEDO_0[_S389 + 1U] - SHEEN_ALBEDO_0[_S391]) * _S382;
            SheenProfile _S393 = SheenProfile_x24init_0(true, (F32_exp((_S390 + (_S392 - _S390) * _S383))));
            profile_0 = _S393;
        }
    }
    else
    {
        profile_0 = _S370;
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
    Weights _S394;
    (&_S394)->v_dot_h = v_dot_h_0;
    (&_S394)->refracted = refracted_1;
    (&_S394)->F = F_0;
    (&_S394)->reflect_weight = reflect_weight_0;
    (&_S394)->diffuse_weight = diffuse_weight_0;
    (&_S394)->refract_weight = refract_weight_0;
    (&_S394)->p_diffuse = p_diffuse_0;
    (&_S394)->p_reflect = p_reflect_0;
    (&_S394)->p_refract = p_refract_0;
    (&_S394)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S394)->p_toon = p_toon_0;
    (&_S394)->sheen = sheen_0;
    (&_S394)->toon = toon_0;
    return _S394;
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
    float3  _S395 = make_float3 (alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z);
    float3  _S396 = ((((_S395)) * make_float3(rnorm3df(((_S395)).x, ((_S395)).y, ((_S395)).z))));
    float _S397 = _S396.x;
    float _S398 = _S396.y;
    float _S399 = _S397 * _S397 + _S398 * _S398;
    float3  _S400 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S401 = make_float3 (- _S398, _S397, 0.0f);
    float _S402 = (rsqrtf((_S399)));
    float3  _S403 = _S401 * make_float3 (_S402);
    bool _S404 = _S399 > 0.0f;
    float3  _S405 = _slang_select(_S404, _S403,_S400);
    float3  _S406 = cross_0(_S396, _S405);
    float _S407 = (F32_sqrt((U1_0)));
    float _S408 = 6.28318548202514648f * U2_0;
    float _S409 = _S407 * (F32_cos((_S408)));
    float t2_0 = _S407 * (F32_sin((_S408)));
    float _S410 = 0.5f * (1.0f + _S396.z);
    float t2_1 = (1.0f - _S410) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S409 * _S409)))))) + _S410 * t2_0;
    float3  _S411 = make_float3 (_S409) * _S405 + make_float3 (t2_1) * _S406;
    float _S412 = unshared_0(_S409);
    float _S413 = unshared_0(_S409);
    float3  _S414 = _S411 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S412 * _S413 - t2_1 * t2_1))))))) * _S396;
    float3  _S415 = make_float3 (alpha_0 * _S414.x, alpha_0 * _S414.y, (F32_max((0.0f), (_S414.z))));
    float3  _S416 = ((((_S415)) * make_float3(rnorm3df(((_S415)).x, ((_S415)).y, ((_S415)).z))));
    return _S416;
}

__device__ float3  worldToTangent(float3  v_2, float3  n_3)
{
    float3  a_3 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S417 = (F32_abs((dot_0(n_3, a_3)))) > 0.9999847412109375f;
    float3  a_4;
    if(_S417)
    {
        float3  _S418 = make_float3 (1.0f, 0.0f, 0.0f);
        a_4 = _S418;
    }
    else
    {
        a_4 = a_3;
    }
    float3  _S419 = cross_0(n_3, a_4);
    float3  _S420 = ((((_S419)) * make_float3(rnorm3df(((_S419)).x, ((_S419)).y, ((_S419)).z))));
    float3  _S421 = cross_0(n_3, _S420);
    return make_float3 (dot_0(v_2, _S420), dot_0(v_2, n_3), dot_0(v_2, _S421));
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_3, float3  n_i_2, float alpha_1, AnisotropicFrame frame_0, uint * random_state_2)
{
    Random _S422 = pcg(*random_state_2);
    Random _S423 = pcg(_S422.state);
    *random_state_2 = _S423.state;
    float _S424 = frame_0.alphas.x;
    bool _S425 = _S424 > 0.0f;
    if(_S425)
    {
        float3  _S426 = anisotropicLocal(v_3, frame_0.tangent, n_i_2);
        float _S427 = frame_0.alphas.y;
        float3  _S428 = make_float3 (_S424 * _S426.x, _S427 * _S426.y, _S426.z);
        float3  _S429 = ((((_S428)) * make_float3(rnorm3df(((_S428)).x, ((_S428)).y, ((_S428)).z))));
        float3  _S430 = sampleGGXVNDF(_S429, 1.0f, _S422.value, _S423.value);
        float3  _S431 = make_float3 (_S424 * _S430.x, _S427 * _S430.y, _S430.z);
        float3  _S432 = ((((_S431)) * make_float3(rnorm3df(((_S431)).x, ((_S431)).y, ((_S431)).z))));
        return make_float3 (_S432.x) * frame_0.tangent + make_float3 (_S432.y) * cross_0(n_i_2, frame_0.tangent) + make_float3 (_S432.z) * n_i_2;
    }
    float3  _S433 = worldToTangent(v_3, n_i_2);
    float3  _S434 = sampleGGXVNDF(float3 {_S433.x, _S433.z, _S433.y}, alpha_1, _S422.value, _S423.value);
    float3  _S435 = float3 {_S434.x, _S434.z, _S434.y};
    float3  _S436 = tangentToWorld(_S435, n_i_2);
    return _S436;
}

__device__ __forceinline__ float3  sampledHalf(float3  v_4, float3  n_i_3, float alpha_2, AnisotropicFrame frame_1, uint random_state_3)
{
    uint state_2 = random_state_3;
    float3  _S437 = sampleHalfVector(v_4, n_i_3, alpha_2, frame_1, &state_2);
    return _S437;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_0, float3  out_dir_0, float3  n_4, float eta_i_0, float eta_o_0)
{
    float3  _S438 = negate_0(in_dir_0);
    float3  _S439 = negate_0(make_float3 (eta_i_0) * _S438 + make_float3 (eta_o_0) * out_dir_0);
    float3  _S440 = ((((_S439)) * make_float3(rnorm3df(((_S439)).x, ((_S439)).y, ((_S439)).z))));
    float _S441 = sign_0(dot_0(n_4, _S438));
    float _S442 = sign_0(dot_0(_S439, n_4 * make_float3 (_S441)));
    return _S440 * make_float3 (_S442);
}

__device__ __forceinline__ float3  reflectedHalf(float3  in_dir_1, float3  out_dir_1)
{
    float3  _S443 = negate_0(in_dir_1);
    float3  _S444 = _S443 + out_dir_1;
    float3  _S445 = ((((_S444)) * make_float3(rnorm3df(((_S444)).x, ((_S444)).y, ((_S444)).z))));
    return _S445;
}

static __device__ float3  refract_0(float3  i_5, float3  n_5, float eta_0)
{
    float _S446 = dot_0(n_5, i_5);
    float _S447 = 1.0f - eta_0 * eta_0 * (1.0f - _S446 * _S446);
    if(_S447 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_5 - make_float3 (eta_0 * _S446 + (F32_sqrt((_S447)))) * n_5;
}

__device__ float fresnel(float cos_theta_0, float eta_i_1, float eta_o_1)
{
    float _S448 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S449 = eta_i_1 / eta_o_1 * _S448;
    bool _S450 = _S449 < 1.0f;
    float kr_0;
    if(_S450)
    {
        float _S451 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S449 * _S449))))));
        bool _S452 = eta_i_1 == eta_o_1;
        float _S453 = _slang_select(_S452, cos_theta_0,_S451);
        float _S454 = eta_o_1 * cos_theta_0;
        float _S455 = eta_i_1 * _S453;
        float _S456 = (_S454 - _S455) / (_S454 + _S455);
        float _S457 = eta_i_1 * cos_theta_0;
        float _S458 = eta_o_1 * _S453;
        float _S459 = (_S457 - _S458) / (_S457 + _S458);
        float _S460 = (_S456 * _S456 + _S459 * _S459) / 2.0f;
        kr_0 = _S460;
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
    float _S461 = alpha_3 * alpha_3;
    float _S462 = 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S461 + (1.0f - _S461) * n_dot_x_0 * n_dot_x_0))));
    bool _S463 = alpha_3 > 0.0f;
    float _S464 = _slang_select(_S463, _S462,1.0f);
    return _S464;
}

__device__ float anisotropicG1(float3  w_1, float2  alphas_1)
{
    float _S465 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S465 / (_S465 + length_0(make_float3 (alphas_1.x * w_1.x, alphas_1.y * w_1.y, _S465)));
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_2, float3  v_5, float3  n_i_4, float3  ggx_n_0, AnisotropicFrame frame_2, SheenProfile sheen_profile_0, BSDFMaterial material_4, float eta_i_2, float eta_o_2)
{
    float _S466 = dot_0(ggx_n_0, v_5);
    float _S467 = eta_i_2 / eta_o_2;
    float3  _S468 = refract_0(in_dir_2, ggx_n_0, _S467);
    float3  _S469 = ((((_S468)) * make_float3(rnorm3df(((_S468)).x, ((_S468)).y, ((_S468)).z))));
    float _S470 = (F32_min(((F32_sqrt((material_4.specular_level))) * (F32_abs((eta_i_2 - eta_o_2))) / (eta_i_2 + eta_o_2)), (0.9999847412109375f)));
    float _S471 = _S470 * _S470;
    float _S472 = (1.0f + _S470) / (1.0f - _S470);
    float _S473 = (F32_abs((_S466)));
    bool _S474 = eta_i_2 > eta_o_2;
    float _S475 = _slang_select(_S474, _S472,1.0f);
    float _S476 = _slang_select(_S474, 1.0f,_S472);
    float _S477 = fresnel(_S473, _S475, _S476);
    bool _S478 = (eta_i_2 * eta_i_2 * (1.0f - _S466 * _S466)) >= (eta_o_2 * eta_o_2);
    float3  _S479 = material_4.specular_tint * make_float3 (_S471);
    float3  _S480 = _S479 + (make_float3 (1.0f) - _S479) * make_float3 (_S477 - _S471) / make_float3 (1.0f - _S471);
    float3  _S481 = make_float3 (1.0f);
    float3  _S482 = _slang_select(_S478, _S481,_S480);
    float3  _S483 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  scale_1;
    if(sheen_profile_0.on)
    {
        float _S484 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S485 = make_float3 (1.0f) - material_4.sheen * make_float3 (_S484);
        float _S486 = rgb_to_greyscale(material_4.sheen);
        float _S487 = _S486 * _S484;
        float3  _S488 = material_4.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S487;
        sheen_1 = _S488;
        scale_1 = _S485;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S483;
        scale_1 = _S481;
    }
    float _S489 = (F32_abs((material_4.toon.x)));
    bool _S490 = _S489 > 0.0f;
    float toon_component_0;
    float3  toon_1;
    if(_S490)
    {
        float _S491 = (F32_min((_S489), (1.0f)));
        float3  scale_2 = scale_1 * make_float3 (1.0f - _S491);
        float _S492 = rgb_to_greyscale(material_4.albedo);
        float _S493 = _S491 * _S492;
        float3  _S494 = make_float3 (_S491) * material_4.albedo;
        toon_component_0 = _S493;
        toon_1 = _S494;
        scale_1 = scale_2;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S483;
    }
    bool _S495 = (material_4.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S495)
    {
        float _S496 = frame_2.alphas.x;
        float _S497 = (F32_sqrt(((F32_min((_S496), (frame_2.alphas.y))))));
        bool _S498 = _S496 > 0.0f;
        float _S499 = _slang_select(_S498, _S497,material_4.roughness);
        float _S500 = _S499 * _S499;
        float _S501 = (F32_pow((_S500), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S500) / (1.0f + 1.28094995021820068f * _S500);
        bool _S502 = _S500 > 0.0f;
        float _S503 = _slang_select(_S502, _S501,0.0f);
        float _S504 = clamp_1(dot_0(n_i_4, v_5), 0.0f, 1.0f);
        float _S505 = _S500 * _S499;
        float _S506 = (F32_min((1.00064504146575928f - _S499 * (0.00375499995425344f + _S504 * (-0.04133399948477745f + _S504 * (-0.90938502550125122f + _S504 * 0.35275399684906006f))) - _S500 * (0.27602800726890564f + _S504 * (1.27023398876190186f + _S504 * 0.04740000143647194f)) - _S505 * (0.31452900171279907f - _S504 * 0.34830701351165771f) + _S505 * _S499 * 0.27229699492454529f), (1.0f)));
        float3  _S507 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - material_4.albedo * make_float3 (_S503)), make_float3 (1.0f / (F32_max((_S506), (0.0000152587890625f)))));
        rebounce_0 = _S507;
    }
    else
    {
        rebounce_0 = _S481;
    }
    float3  _S508 = mix_0(_S482, material_4.albedo * rebounce_0, material_4.metallic);
    float3  F_1 = _S508 * scale_1;
    float _S509 = rgb_to_greyscale(F_1);
    float3  _S510 = reflect_0(in_dir_2, ggx_n_0);
    float _S511 = material_4.roughness;
    float _S512 = smithG1(_S511 * _S511, (F32_max((dot_0(n_i_4, _S510)), (0.0f))));
    bool _S513 = (frame_2.alphas.x) > 0.0f;
    float G1_l_0;
    if(_S513)
    {
        float3  _S514 = anisotropicLocal(_S510, frame_2.tangent, n_i_4);
        float _S515 = anisotropicG1(_S514, frame_2.alphas);
        G1_l_0 = _S515;
    }
    else
    {
        G1_l_0 = _S512;
    }
    float _S516 = 1.0f - material_4.metallic;
    float3  _S517 = make_float3 ((1.0f - material_4.transmission) * _S516) * (make_float3 (1.0f) - _S482 * make_float3 (G1_l_0)) * scale_1;
    float3  _S518 = make_float3 (material_4.transmission * _S516) * (make_float3 (1.0f) - _S482) * scale_1;
    float _S519 = (F32_max((_S509), (0.0f)));
    float _S520 = rgb_to_greyscale(_S517);
    float _S521 = (F32_max((_S520), (0.0f)));
    float _S522 = rgb_to_greyscale(_S518);
    float _S523 = sign_0(length_0(_S469));
    float _S524 = (F32_max((_S522 * _S523), (0.0f)));
    float _S525 = _S519 + _S521 + _S524 + toon_component_0;
    float _S526 = (F32_min((sheen_component_0), (1.0f)));
    bool _S527 = sheen_component_0 > 0.0f;
    bool _S528;
    if(_S527)
    {
        _S528 = !(_S525 > 0.0f);
    }
    else
    {
        _S528 = false;
    }
    float _S529 = _slang_select(_S528, 1.0f,_S526);
    float _S530 = (1.0f - _S529) / (F32_max((_S525), (0.0000152587890625f)));
    float _S531 = _S521 * _S530;
    float _S532 = _S519 * _S530;
    float _S533 = _S524 * _S530;
    return Weights_x24init_0(_S466, _S469, F_1, 1.0f, _S517, _S518, _S531, _S532, _S533, _S529, toon_component_0 * _S530, sheen_1, toon_1);
}

__device__ float translucentShare(BSDFMaterial material_5)
{
    float _S534 = rgb_to_greyscale(material_5.translucent);
    float _S535 = rgb_to_greyscale(material_5.albedo);
    float _S536 = _S534 / (_S535 + _S534);
    bool _S537 = _S534 > 0.0f;
    float _S538 = _slang_select(_S537, _S536,0.0f);
    return _S538;
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_6, Weights w_2)
{
    float _S539 = translucentShare(material_6);
    float _S540 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S541 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S542 = 1.0f - _S539;
    bool _S543 = n_i_dot_l_0 < 0.0f;
    float _S544 = _slang_select(_S543, _S539,_S542);
    float _S545 = _S541 * _S544;
    bool _S546 = _S539 > 0.0f;
    float _S547 = _slang_select(_S546, _S545,_S540);
    bool _S548 = n_i_dot_v_0 > 0.0f;
    float _S549 = _slang_select(_S548, _S547,0.0f);
    return _S549;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_0, float3  n_i_5, BSDFMaterial material_7, Weights w_3)
{
    float _S550 = translucentShare(material_7);
    bool _S551 = (dot_0(n_i_5, l_0)) < 0.0f;
    float3  _S552 = _slang_select(_S551, material_7.translucent,material_7.albedo);
    float _S553 = 1.0f - _S550;
    float _S554 = _slang_select(_S551, _S550,_S553);
    float3  _S555 = _S552 / make_float3 (_S554);
    bool _S556 = _S550 > 0.0f;
    float3  _S557 = _slang_select(_S556, _S555,material_7.albedo);
    return w_3.diffuse_weight * _S557 / make_float3 (w_3.p_diffuse);
}

__device__ float trowbridgeReitz(float alpha_4, float n_dot_h_0)
{
    float _S558 = alpha_4 * alpha_4;
    float _S559 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S558 * n_dot_h_0 * n_dot_h_0;
    return _S558 / (F32_max((3.14159274101257324f * _S559 * _S559), (1.17549435082228751e-38f)));
}

__device__ float anisotropicD(float3  h_0, float2  alphas_2)
{
    float _S560 = alphas_2.x;
    float _S561 = h_0.x / _S560;
    float _S562 = alphas_2.y;
    float _S563 = h_0.y / _S562;
    float _S564 = h_0.z;
    float _S565 = _S561 * _S561 + _S563 * _S563 + _S564 * _S564;
    return 1.0f / (F32_max((3.14159274101257324f * _S560 * _S562 * _S565 * _S565), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_6, float3  h_1, float3  n_i_6, float n_i_dot_v_1, float alpha_5, AnisotropicFrame frame_3, float v_dot_h_1)
{
    float _S566 = dot_0(n_i_6, h_1);
    float _S567 = smithG1(alpha_5, n_i_dot_v_1);
    float _S568 = _S567 * v_dot_h_1;
    float _S569 = trowbridgeReitz(alpha_5, _S566);
    float _S570 = _S568 * _S569 / n_i_dot_v_1;
    bool _S571 = alpha_5 > 0.0f;
    bool _S572;
    if(_S571)
    {
        _S572 = v_dot_h_1 > 0.0f;
    }
    else
    {
        _S572 = false;
    }
    if(_S572)
    {
        _S572 = _S566 > 0.0f;
    }
    else
    {
        _S572 = false;
    }
    if(_S572)
    {
        _S572 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S572 = false;
    }
    float _S573 = _slang_select(_S572, _S570,0.0f);
    bool _S574 = (frame_3.alphas.x) > 0.0f;
    float pdf_h_0;
    if(_S574)
    {
        float3  _S575 = anisotropicLocal(v_6, frame_3.tangent, n_i_6);
        float _S576 = anisotropicG1(_S575, frame_3.alphas);
        float3  _S577 = anisotropicLocal(h_1, frame_3.tangent, n_i_6);
        float _S578 = anisotropicD(_S577, frame_3.alphas);
        float _S579 = _S576 * _S578;
        float _S580 = _S579 * v_dot_h_1 / n_i_dot_v_1;
        bool _S581 = v_dot_h_1 > 0.0f;
        if(_S581)
        {
            _S572 = _S566 > 0.0f;
        }
        else
        {
            _S572 = false;
        }
        if(_S572)
        {
            _S572 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S572 = false;
        }
        float _S582 = _slang_select(_S572, _S580,0.0f);
        pdf_h_0 = _S582;
    }
    else
    {
        pdf_h_0 = _S573;
    }
    return pdf_h_0;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_1, Weights w_4, float eta_i_3, float eta_o_3)
{
    float _S583 = eta_i_3 * w_4.v_dot_h + eta_o_3 * l_dot_h_0;
    float _S584 = w_4.p_refract * pdf_h_1 * eta_o_3 * eta_o_3 * (F32_abs((l_dot_h_0))) / (_S583 * _S583);
    bool _S585 = eta_i_3 != eta_o_3;
    bool _S586;
    if(_S585)
    {
        _S586 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S586 = false;
    }
    float _S587 = _slang_select(_S586, _S584,0.0f);
    return _S587;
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
    float _S588 = - dot_0(n_i_7, l_1);
    float _S589 = smithG1(alpha_6, (F32_max((_S588), (0.0f))));
    bool _S590 = (frame_4.alphas.x) > 0.0f;
    float G1_l_1;
    if(_S590)
    {
        float3  _S591 = negate_0(n_i_7);
        float3  _S592 = anisotropicLocal(l_1, frame_4.tangent, _S591);
        float _S593 = anisotropicG1(_S592, frame_4.alphas);
        G1_l_1 = _S593;
    }
    else
    {
        G1_l_1 = _S589;
    }
    bool _S594 = (material_8.ior) == 1.0f;
    float _S595 = _slang_select(_S594, 1.0f,G1_l_1);
    return w_5.refract_weight * make_float3 (_S595) * sqrt_0(material_8.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_6)
{
    float _S596 = w_6.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S597 = n_i_dot_l_1 > 0.0f;
    bool _S598;
    if(_S597)
    {
        _S598 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S598 = false;
    }
    float _S599 = _slang_select(_S598, _S596,0.0f);
    return _S599;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_7, float3  n_i_8, BSDFMaterial material_9, Weights w_7)
{
    float3  _S600 = l_2 + v_7;
    float3  _S601 = ((((_S600)) * make_float3(rnorm3df(((_S600)).x, ((_S600)).y, ((_S600)).z))));
    float _S602 = dot_0(n_i_8, _S601);
    float _S603 = (F32_max((dot_0(n_i_8, l_2)), (0.0f)));
    float _S604 = (F32_max((dot_0(n_i_8, v_7)), (0.0f)));
    float _S605 = 1.0f / (F32_max((material_9.sheen_roughness), (0.05000000074505806f)));
    float _S606 = 1.0f - _S602 * _S602;
    float _S607 = (2.0f + _S605) * (F32_pow(((F32_max((_S606), (0.0f)))), (0.5f * _S605))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S603 + _S604 - _S603 * _S604)), (0.0000152587890625f)));
    bool _S608 = (material_9.velvet) > 0.0f;
    float f_1;
    if(_S608)
    {
        float _S609 = (F32_max((material_9.sheen_roughness), (0.00999999977648258f)));
        float _S610 = _S609 * _S609;
        float _S611 = (F32_max((_S606), (0.0000152587890625f)));
        float _S612 = (F32_exp((- _S602 * _S602 / (_S611 * _S610)))) / (3.14159274101257324f * _S610 * _S611 * _S611) * (F32_min((1.0f), (2.0f * _S602 * (F32_min((_S603), (_S604))) / (F32_max(((F32_abs((dot_0(_S601, v_7))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S603 * _S604), (0.0000152587890625f)));
        f_1 = _S612;
    }
    else
    {
        f_1 = _S607;
    }
    return w_7.sheen * make_float3 (f_1 * _S603 * 2.0f * 3.14159274101257324f / w_7.p_sheen_velvet);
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
    float _S613 = (F32_max((1.0f - (t_13 - a_5) / (F32_max((s_0), (0.0000152587890625f)))), (0.0f)));
    bool _S614 = t_13 < a_5;
    float _S615 = _slang_select(_S614, 1.0f,_S613);
    return _S615;
}

__device__ __forceinline__ float toonIntegral(float t_14, float a_6, float s_1, bool glossy_0)
{
    float _S616 = (F32_min((t_14), (a_6)));
    float _S617 = (F32_sin((_S616)));
    float _S618 = _S617 * _S617 / 2.0f;
    float _S619 = 1.0f - (F32_cos((_S616)));
    float _S620 = _slang_select(glossy_0, _S619,_S618);
    bool _S621 = t_14 > a_6;
    bool _S622;
    if(_S621)
    {
        _S622 = s_1 > 0.0f;
    }
    else
    {
        _S622 = false;
    }
    float integral_0;
    if(_S622)
    {
        if(glossy_0)
        {
            float _S623 = (F32_cos((a_6)));
            float _S624 = (F32_cos((t_14)));
            integral_0 = (1.0f + a_6 / s_1) * (_S623 - _S624) - ((F32_sin((t_14))) - t_14 * _S624 - ((F32_sin((a_6))) - a_6 * _S623)) / s_1;
        }
        else
        {
            float _S625 = 2.0f * a_6;
            float _S626 = (F32_cos((_S625)));
            float _S627 = 2.0f * t_14;
            float _S628 = (F32_cos((_S627)));
            integral_0 = (1.0f + a_6 / s_1) * (_S626 - _S628) / 4.0f - ((F32_sin((_S627))) / 8.0f - t_14 * _S628 / 4.0f - ((F32_sin((_S625))) / 8.0f - a_6 * _S626 / 4.0f)) / s_1;
        }
        float integral_1 = _S620 + integral_0;
        integral_0 = integral_1;
    }
    else
    {
        integral_0 = _S620;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_7, float s_2, float b_1, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S629;
    (&_S629)->glossy = glossy_1;
    (&_S629)->a = a_7;
    (&_S629)->s = s_2;
    (&_S629)->b = b_1;
    (&_S629)->norm = norm_0;
    (&_S629)->view = view_0;
    (&_S629)->axis = axis_0;
    return _S629;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_8, float3  n_i_9, BSDFMaterial material_10)
{
    float _S630 = material_10.toon.x;
    bool _S631 = _S630 < 0.0f;
    float _S632 = clamp_1(material_10.toon.y / _S630, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S633 = clamp_1(material_10.toon.z / _S630, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S634 = (F32_min((_S632 + _S633), (1.57079637050628662f)));
    float _S635 = dot_0(n_i_9, v_8);
    float _S636 = toonP((F32_acos(((F32_min((_S635), (1.0f)))))), _S632, _S633);
    float3  _S637 = make_float3 (2.0f * _S635) * n_i_9 - v_8;
    float3  _S638 = ((((_S637)) * make_float3(rnorm3df(((_S637)).x, ((_S637)).y, ((_S637)).z))));
    float3  _S639 = _slang_select(_S631, _S638,n_i_9);
    float _S640 = toonIntegral(_S634, _S632, _S633, _S631);
    return ToonProfile_x24init_0(_S631, _S632, _S633, _S634, 6.28318548202514648f * _S640, _S636, _S639);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_10, ToonProfile profile_1, Weights w_8)
{
    float _S641 = dot_0(n_i_10, l_3);
    float _S642 = dot_0(l_3, profile_1.axis);
    float _S643 = _slang_select(profile_1.glossy, _S642,_S641);
    float _S644 = (F32_acos((clamp_1(_S643, -1.0f, 1.0f))));
    float _S645 = toonP(_S644, profile_1.a, profile_1.s);
    float _S646 = w_8.p_toon * _S645;
    float _S647 = _slang_select(profile_1.glossy, 1.0f,_S641);
    float _S648 = _S646 * _S647 / profile_1.norm;
    bool _S649;
    if(profile_1.glossy)
    {
        _S649 = true;
    }
    else
    {
        _S649 = _S641 > 0.0f;
    }
    float _S650 = _slang_select(_S649, _S648,0.0f);
    return _S650;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_11, ToonProfile profile_2, Weights w_9)
{
    float _S651 = (F32_max((dot_0(n_i_11, l_4)), (0.0f)));
    float _S652 = _slang_select(profile_2.glossy, _S651,profile_2.view);
    return w_9.toon * make_float3 (_S652) / make_float3 (w_9.p_toon);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_2, Weights w_10)
{
    float _S653 = w_10.p_reflect * pdf_h_2 / (4.0f * w_10.v_dot_h);
    bool _S654 = pdf_h_2 > 0.0f;
    float _S655 = _slang_select(_S654, _S653,0.0f);
    return _S655;
}

__device__ __forceinline__ float3  reflectBSDF(float3  l_5, float3  n_i_12, float alpha_7, AnisotropicFrame frame_5, Weights w_11)
{
    float _S656 = dot_0(n_i_12, l_5);
    float _S657 = smithG1(alpha_7, (F32_max((_S656), (0.0f))));
    bool _S658 = (frame_5.alphas.x) > 0.0f;
    float G1_l_2;
    if(_S658)
    {
        float3  _S659 = anisotropicLocal(l_5, frame_5.tangent, n_i_12);
        float _S660 = anisotropicG1(_S659, frame_5.alphas);
        G1_l_2 = _S660;
    }
    else
    {
        G1_l_2 = _S657;
    }
    return make_float3 (w_11.reflect_weight * G1_l_2) * w_11.F / make_float3 (w_11.p_reflect);
}

__device__ __forceinline__ float3  BSDF(float3  in_dir_3, float3  out_dir_2, float3  n_7, BSDFMaterial material_11, float eta_i_4, float eta_o_4, bool refracted_2, uint random_state_4, FixedArray<float3 , 5>  * throughputs_0, FixedArray<float, 5>  * pdfs_0)
{
    float3  ggx_n_1;
    float3  _S661 = negate_0(in_dir_3);
    float _S662 = dot_0(n_7, _S661);
    float _S663 = sign_0(_S662);
    float3  _S664 = n_7 * make_float3 (_S663);
    float _S665 = dot_0(_S664, out_dir_2);
    float _S666 = material_11.roughness;
    float _S667 = _S666 * _S666;
    AnisotropicFrame _S668 = anisotropicFrame(material_11, _S664);
    SheenProfile _S669 = sheenProfile(_S661, _S664, material_11);
    float _S670 = rgb_to_greyscale(material_11.translucent);
    bool _S671 = _S670 > 0.0f;
    bool _S672 = (dot_0(n_7, out_dir_2) * _S662) < 0.0f;
    bool _S673 = (F32_abs((material_11.toon.x))) > 0.0f;
    uint _S674;
    if(_S673)
    {
        _S674 = 5U;
    }
    else
    {
        _S674 = 4U;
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
        float3  _S675 = make_float3 (0.0f);
        (*throughputs_0)[i_9] = _S675;
        (*pdfs_0)[i_9] = 0.0f;
        uint i_10 = i_9 + 1U;
        i_9 = i_10;
    }
    float3  _S676 = make_float3 (0.0f);
    Weights _S677 = Weights_x24init_0(0.0f, _S676, _S676, 0.0f, _S676, _S676, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, _S676, _S676);
    uint half_of_0 = 4294967295U;
    Weights w_12 = _S677;
    float3  ggx_n_2 = _S676;
    i_9 = 0U;
    for(;;)
    {
        if(i_9 < _S674)
        {
        }
        else
        {
            break;
        }
        uint _S678;
        if(i_9 == 3U)
        {
            _S678 = 4U;
        }
        else
        {
            if(i_9 == 4U)
            {
                _S678 = 6U;
            }
            else
            {
                _S678 = i_9;
            }
        }
        bool _S679 = _S678 == 0U;
        bool _S680;
        if(_S679)
        {
            _S680 = _S671;
        }
        else
        {
            _S680 = false;
        }
        bool _S681;
        if(_S680)
        {
            _S681 = _S672;
        }
        else
        {
            _S681 = _S678 == 1U;
        }
        bool _S682 = _S681 != refracted_2;
        if(_S682)
        {
            ggx_n_1 = ggx_n_2;
            uint i_11 = i_9 + 1U;
            ggx_n_2 = ggx_n_1;
            i_9 = i_11;
            continue;
        }
        uint _S683;
        if(_S678 == 6U)
        {
            _S683 = 0U;
        }
        else
        {
            if(_S678 == 4U)
            {
                _S683 = 2U;
            }
            else
            {
                _S683 = _S678;
            }
        }
        bool _S684 = _S683 != half_of_0;
        uint half_of_1;
        Weights w_13;
        if(_S684)
        {
            bool _S685 = _S683 == 0U;
            if(_S685)
            {
                float3  _S686 = sampledHalf(_S661, _S664, _S667, _S668, random_state_4);
                ggx_n_1 = _S686;
            }
            else
            {
                bool _S687 = _S683 == 1U;
                if(_S687)
                {
                    float3  _S688 = refractedHalf(in_dir_3, out_dir_2, n_7, eta_i_4, eta_o_4);
                    ggx_n_1 = _S688;
                }
                else
                {
                    float3  _S689 = reflectedHalf(in_dir_3, out_dir_2);
                    ggx_n_1 = _S689;
                }
            }
            Weights _S690 = lobeWeights(in_dir_3, _S661, _S664, ggx_n_1, _S668, _S669, material_11, eta_i_4, eta_o_4);
            w_13 = _S690;
            half_of_1 = _S683;
        }
        else
        {
            w_13 = w_12;
            ggx_n_1 = ggx_n_2;
            half_of_1 = half_of_0;
        }
        switch(_S678)
        {
        case 0U:
            {
                float _S691 = diffusePDF(_S665, (F32_abs((_S662))), material_11, w_13);
                (*pdfs_0)[int(0)] = _S691;
                float3  _S692 = diffuseBSDF(out_dir_2, _S664, material_11, w_13);
                (*throughputs_0)[int(0)] = _S692;
                break;
            }
        case 1U:
            {
                float _S693 = dot_0(out_dir_2, ggx_n_1);
                float _S694 = vndfPDF(_S661, ggx_n_1, _S664, (F32_abs((_S662))), _S667, _S668, w_13.v_dot_h);
                float _S695 = refractPDF(_S693, _S694, w_13, eta_i_4, eta_o_4);
                (*pdfs_0)[int(1)] = _S695;
                float3  _S696 = refractBSDF(out_dir_2, _S664, _S667, _S668, material_11, w_13);
                (*throughputs_0)[int(1)] = _S696;
                break;
            }
        case 4U:
            {
                float _S697 = sheenVelvetPDF(_S665, (F32_abs((_S662))), w_13);
                (*pdfs_0)[int(3)] = _S697;
                float3  _S698 = sheenVelvetBSDF(out_dir_2, _S661, _S664, material_11, w_13);
                (*throughputs_0)[int(3)] = _S698;
                break;
            }
        case 6U:
            {
                ToonProfile _S699 = toonProfile(_S661, _S664, material_11);
                float _S700 = toonPDF(out_dir_2, _S664, _S699, w_13);
                (*pdfs_0)[int(4)] = _S700;
                float3  _S701 = toonBSDF(out_dir_2, _S664, _S699, w_13);
                (*throughputs_0)[int(4)] = _S701;
                break;
            }
        default:
            {
                float _S702 = vndfPDF(_S661, ggx_n_1, _S664, (F32_abs((_S662))), _S667, _S668, w_13.v_dot_h);
                float _S703 = reflectPDF(_S702, w_13);
                (*pdfs_0)[int(2)] = _S703;
                float3  _S704 = reflectBSDF(out_dir_2, _S664, _S667, _S668, w_13);
                (*throughputs_0)[int(2)] = _S704;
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
    ggx_n_1 = _S676;
    for(;;)
    {
        if(i_9 < 5U)
        {
        }
        else
        {
            break;
        }
        bool _S705 = ((*pdfs_0)[i_9]) > 0.0f;
        if(_S705)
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
    bool _S706 = wrongSide_0(is_inside_2, false, dir_6, surface_1->geometry_n);
    float3  _S707 = BSDF(in_dir_4, dir_6, surface_1->smooth_n, *material_12, eta_1.x, eta_1.y, _S706, random_state_5, terms_0, pdfs_1);
    float3  _S708 = make_float3 (0.0f);
    uint i_13 = 0U;
    float3  f_3 = _S708;
    for(;;)
    {
        if(i_13 < 5U)
        {
        }
        else
        {
            break;
        }
        bool _S709 = ((*pdfs_1)[i_13]) > 0.0f;
        if(_S709)
        {
            float3  _S710 = (*terms_0)[i_13] * make_float3 ((*pdfs_1)[i_13]) / make_float3 ((*pdfs_1)[i_13] + pdf_1);
            (*terms_0)[i_13] = _S710;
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
    FKSurface _S711 = surface_2;
    BSDFMaterial _S712 = material_13;
    FixedArray<float3 , 5>  terms_1;
    FixedArray<float, 5>  pdfs_2;
    float3  _S713 = skyLobes_0(in_dir_5, dir_7, &_S711, &_S712, eta_2, is_inside_3, pdf_2, random_state_6, &terms_1, &pdfs_2);
    return _S713;
}

static __device__ SkySample SkySample_x24init_0(float3  dir_8, float3  radiance_0, float3  color_0, uint random_state_7)
{
    SkySample _S714;
    (&_S714)->dir = dir_8;
    (&_S714)->radiance = radiance_0;
    (&_S714)->color = color_0;
    (&_S714)->random_state = random_state_7;
    return _S714;
}

static __device__ __noinline__ float3  skyColor_0(float3  in_dir_6, float3  dir_9, FKSurface * surface_3, float wavelength_3, float2  eta_3, bool is_inside_4, float pdf_3, uint random_state_8, uint depth_1)
{
    BSDFMaterial _S715 = pathMaterial(surface_3->material, wavelength_3);
    BSDFMaterial _S716 = _S715;
    FixedArray<float3 , 5>  terms_2;
    FixedArray<float, 5>  pdfs_3;
    float3  _S717 = skyLobes_0(in_dir_6, dir_9, surface_3, &_S716, eta_3, is_inside_4, pdf_3, random_state_8, &terms_2, &pdfs_3);
    float3  _S718 = make_float3 (0.0f);
    bool shaded_0 = false;
    float3  world_0 = _S718;
    uint i_15 = 0U;
    float3  color_1 = _S718;
    for(;;)
    {
        if(i_15 < 5U)
        {
        }
        else
        {
            break;
        }
        bool _S719 = (pdfs_3[i_15]) > 0.0f;
        if(_S719)
        {
            bool _S720 = (fcptWorldReadsPath());
            bool _S721;
            if(_S720)
            {
                _S721 = true;
            }
            else
            {
                _S721 = !shaded_0;
            }
            bool shaded_1;
            float3  world_1;
            if(_S721)
            {
                uint _S722;
                if(i_15 == 3U)
                {
                    _S722 = 4U;
                }
                else
                {
                    if(i_15 == 4U)
                    {
                        _S722 = 6U;
                    }
                    else
                    {
                        _S722 = i_15;
                    }
                }
                float3  _S723 = (fcptEnvMapSample((dir_9), (depth_1), (_S722)));
                world_1 = _S723;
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

static __device__ SkySample sampleSky_0(FKRay * ray_0, FKSurface * surface_4, float wavelength_4, float2  eta_4, bool is_inside_5, uint init_random_state_0, uint lobe_state_0, ShadowContext * context_2)
{
    uint2  _S724 = (fcptEnvironmentCdfSize());
    uint2  _S725 = make_uint2 (1U, 0U);
    uint2  _S726 = _S724 - _S725;
    Random _S727 = pcg(init_random_state_0);
    Random _S728 = pcg(_S727.state);
    Random _S729 = pcg(_S728.state);
    Random _S730 = pcg(_S729.state);
    uint _S731 = _S726.x;
    uint _S732 = searchCDF_0(make_uint2 (_S731, 0U), make_uint2 (0U, 1U), _S726.y, _S727.value);
    uint _S733 = searchCDF_0(make_uint2 (0U, _S732), _S725, _S731, _S728.value);
    float2  _S734 = make_float2 ((float)_S726.x, (float)_S726.y);
    float2  _S735 = (make_float2 (float(_S733), float(_S732)) + make_float2 (_S729.value, _S730.value)) / _S734 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S736 = _S735.y;
    float _S737 = (F32_sin((_S736)));
    float _S738 = _S735.x;
    float3  _S739 = skyFrame_0(make_float3 (_S737 * (F32_cos((_S738))), (F32_cos((_S736))), _S737 * (F32_sin((_S738)))));
    float _S740 = environmentPdf_0(_S739);
    BSDFMaterial _S741 = pathMaterial(surface_4->material, wavelength_4);
    float3  _S742 = ray_0->unit_direction;
    float3  _S743 = skyBSDF(ray_0->unit_direction, _S739, *surface_4, _S741, eta_4, is_inside_5, _S740, lobe_state_0);
    bool _S744 = !(_S740 > 0.0f);
    bool _S745;
    if(_S744)
    {
        _S745 = true;
    }
    else
    {
        _S745 = all_1(_S743 == make_float3 (0.0f));
    }
    if(_S745)
    {
        float3  _S746 = make_float3 (0.0f);
        return SkySample_x24init_0(_S739, _S746, _S746, _S730.state);
    }
    bool _S747 = (fcptWorldReadsPath());
    float3  seen_0;
    if(_S747)
    {
        float3  _S748 = skyColor_0(_S742, _S739, surface_4, wavelength_4, eta_4, is_inside_5, _S740, lobe_state_0, context_2->depth + 1U);
        seen_0 = _S748;
    }
    else
    {
        seen_0 = _S743;
    }
    float3  _S749 = skyRadiance_0(ray_0->origin, surface_4, is_inside_5, _S739, context_2, _S730.state);
    return SkySample_x24init_0(_S739, _S749, seen_0 * _S749, _S730.state);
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
    SampleBSDF _S750 = (fcptConnectHair((surface_5->hair), ((&surface_5->material)->albedo), ((&surface_5->material)->specular_tint), (in_dir_7), (light_1->dir)));
    float3  _S751 = _S750.throughput * make_float3 (_S750.pdf);
    float _S752 = light_1->density;
    float _S753 = 1.0f + _S750.pdf * _S750.pdf / (light_1->density * light_1->density);
    bool _S754;
    if(competing_0)
    {
        _S754 = _S752 > 0.0f;
    }
    else
    {
        _S754 = false;
    }
    float _S755 = _slang_select(_S754, _S753,1.0f);
    return _S751 / make_float3 (_S755) * light_1->radiance;
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_10, float3  radiance_1, float density_0, uint random_state_9)
{
    TreeSample _S756;
    (&_S756)->dir = dir_10;
    (&_S756)->radiance = radiance_1;
    (&_S756)->density = density_0;
    (&_S756)->random_state = random_state_9;
    return _S756;
}

__device__ uint pickChild(LightNode first_1, LightNode second_1, float3  p_13, float3  normal_3, float * pick_0, float * probability_3)
{
    float _S757 = importance(first_1, p_13, normal_3);
    float _S758 = importance(second_1, p_13, normal_3);
    float2  _S759 = make_float2 (_S757, _S758);
    bool _S760 = _S757 == 0.0f;
    bool _S761;
    if(_S760)
    {
        _S761 = _S758 == 0.0f;
    }
    else
    {
        _S761 = false;
    }
    if(_S761)
    {
        return 2U;
    }
    float _S762 = _S757 + _S758;
    bool _S763 = _S758 > 0.0f;
    if(_S763)
    {
        _S761 = (*pick_0 * _S762) >= _S757;
    }
    else
    {
        _S761 = false;
    }
    uint _S764 = uint(_S761);
    float _S765 = (F32_min(((*pick_0 * _S762 - float(_S764) * _S757) / _slang_vector_get_element(_S759, _S764)), (0.99999994039535522f)));
    *pick_0 = _S765;
    float _S766 = *probability_3 * (_slang_vector_get_element(_S759, _S764) / _S762);
    *probability_3 = _S766;
    return _S764;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_14, float u1_0, float u2_0)
{
    float3  _S767 = center_1 - p_14;
    float _S768 = radius_1 * radius_1 / dot_0(_S767, _S767);
    float _S769 = u1_0 * _S768 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S768), (0.0f)))))));
    float _S770 = 2.0f * u1_0;
    bool _S771 = _S768 >= 1.0f;
    float _S772 = _slang_select(_S771, _S770,_S769);
    float _S773 = (F32_sqrt(((F32_max((_S772 * (2.0f - _S772)), (0.0f))))));
    float _S774 = 6.28318548202514648f * u2_0;
    float3  _S775 = make_float3 (_S773 * (F32_cos((_S774))), 1.0f - _S772, _S773 * (F32_sin((_S774))));
    float3  _S776 = ((((_S767)) * make_float3(rnorm3df(((_S767)).x, ((_S767)).y, ((_S767)).z))));
    float3  _S777 = tangentToWorld(_S775, _S776);
    return _S777;
}

__device__ float3  pointLightRadiance(float3  color_3, float intensity_0, float radius_2)
{
    return color_3 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S778 = center_2 - ray_1->origin;
    float _S779 = dot_0(_S778, ray_1->unit_direction);
    float _S780 = dot_0(_S778, _S778) - _S779 * _S779;
    float _S781 = radius_3 * radius_3;
    bool _S782 = _S780 > _S781;
    if(_S782)
    {
        return 4.294967296e+09f;
    }
    float _S783 = (F32_sqrt((_S781 - _S780)));
    float _S784 = _S779 - _S783;
    float _S785 = _S779 + _S783;
    bool _S786 = _S784 > 0.0000152587890625f;
    bool _S787;
    if(_S786)
    {
        _S787 = _S784 < max_len_0;
    }
    else
    {
        _S787 = false;
    }
    if(_S787)
    {
        return _S784;
    }
    bool _S788 = _S785 > 0.0000152587890625f;
    if(_S788)
    {
        _S787 = _S785 < max_len_0;
    }
    else
    {
        _S787 = false;
    }
    if(_S787)
    {
        return _S785;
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
    float _S789 = sign_0(dot_0(- dir_11, n_8));
    float3  _S790 = emissive_0 * make_float3 ((F32_max((_S789), (0.0f))));
    bool _S791 = ((true));
    float3  _S792 = _slang_select(_S791, emissive_0,_S790);
    return _S792;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_2, float3  geometry_n_1, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S793 = pcg(init_random_state_1);
    Random _S794 = pcg(_S793.state);
    Random _S795 = pcg(_S794.state);
    float3  _S796 = make_float3 (0.0f);
    TreeSample _S797 = TreeSample_x24init_0(_S796, _S796, 0.0f, _S795.state);
    TreeSample sample_0 = _S797;
    float3  _S798 = _slang_select(sided_0, _S796,smooth_n_2);
    float3  _S799 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_2;
    float pick_1 = _S793.value;
    float probability_4 = 1.0f;
    uint n_9 = 0U;
    for(;;)
    {
        uint4  _S800 = (fcptLightNode((n_9)));
        if((_S800.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S801 = (fcptLightSecond((n_9)));
        uint _S802 = n_9 + 1U;
        LightNode _S803 = (fcptLightBounds((_S802)));
        LightNode _S804 = (fcptLightBounds((_S801)));
        uint _S805 = pickChild(_S803, _S804, origin_4, _S798, &pick_1, &probability_4);
        bool _S806 = _S805 > 1U;
        if(_S806)
        {
            return sample_0;
        }
        bool _S807 = _S805 == 1U;
        uint _S808 = _slang_select(_S807, _S801,_S802);
        n_9 = _S808;
    }
    bool _S809 = n_9 == 0U;
    bool _S810;
    if(_S809)
    {
        LightNode _S811 = (fcptLightBounds((0U)));
        float _S812 = importance(_S811, origin_4, _S798);
        _S810 = !(_S812 > 0.0f);
    }
    else
    {
        _S810 = false;
    }
    if(_S810)
    {
        return sample_0;
    }
    uint4  _S813 = (fcptLightNode((n_9)));
    FKHit _S814 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    bool _S815 = (_S813.x) == 2U;
    float3  emitter_point_0;
    float3  lift_n_0;
    float3  shadow_1;
    FKHit emitter_0;
    if(_S815)
    {
        FKLight _S816 = (fcptLight((_S813.y)));
        if(sided_0)
        {
            float _S817 = sign_0(dot_0(geometry_n_1, _S816.position - origin_4));
            float3  lift_n_1 = smooth_n_2 * make_float3 (_S817);
            float3  _S818 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            emitter_point_0 = _S818;
            lift_n_0 = lift_n_1;
        }
        else
        {
            emitter_point_0 = _S799;
            lift_n_0 = smooth_n_2;
        }
        bool _S819 = (_S816.variance) == 0.0f;
        if(_S819)
        {
            float3  _S820 = _S816.position - emitter_point_0;
            float3  _S821 = ((((_S820)) * make_float3(rnorm3df(((_S820)).x, ((_S820)).y, ((_S820)).z))));
            (&sample_0)->dir = _S821;
            float3  _S822 = _S816.color * make_float3 (_S816.intensity) / make_float3 (dot_0(_S820, _S820) * probability_4);
            (&sample_0)->radiance = _S822;
            shadow_1 = _S820;
        }
        else
        {
            float3  _S823 = sampleSphere(_S816.position, _S816.variance, emitter_point_0, _S794.value, _S795.value);
            (&sample_0)->dir = _S823;
            float _S824 = sphereDensity(_S816.position, _S816.variance, emitter_point_0);
            float _S825 = probability_4 * _S824;
            (&sample_0)->density = _S825;
            float3  _S826 = pointLightRadiance(_S816.color, _S816.intensity, _S816.variance);
            float3  _S827 = _S826 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S827;
            FKRay _S828 = Ray_x24init_0(emitter_point_0, (&sample_0)->dir);
            float _S829 = raySphere_0(_S816.position, _S816.variance, &_S828, 4.294967296e+09f);
            float3  _S830 = (&sample_0)->dir * make_float3 (_S829);
            shadow_1 = _S830;
        }
        emitter_0 = _S814;
        emitter_point_0 = _S796;
    }
    else
    {
        uint _S831 = _S813.y;
        uint _S832 = (fcptTriangleOffset((_S831)));
        uint _S833 = _S832 + _S813.z;
        Matrix<float, 3, 3>  _S834 = (fcptWorldTriangle((_S831), (_S833)));
        float _S835 = (F32_sqrt((_S794.value)));
        float2  _S836 = make_float2 (_S835 * (1.0f - _S795.value), _S835 * _S795.value);
        float3  _S837 = mul_0(make_float3 (1.0f - _S835, _S836.x, _S836.y), _S834);
        if(sided_0)
        {
            float _S838 = sign_0(dot_0(geometry_n_1, _S837 - origin_4));
            float3  lift_n_2 = smooth_n_2 * make_float3 (_S838);
            float3  _S839 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            emitter_point_0 = _S839;
            lift_n_0 = lift_n_2;
        }
        else
        {
            bool _S840 = !((dot_0(smooth_n_2, _S837 - origin_4)) > 0.0f);
            if(_S840)
            {
                return sample_0;
            }
            emitter_point_0 = _S799;
            lift_n_0 = smooth_n_2;
        }
        FKHit emitter_1 = Hit_x24init_0(_S836, _S831, _S833, 0U, 0.0f);
        float3  _S841 = _S837 - emitter_point_0;
        float3  _S842 = ((((_S841)) * make_float3(rnorm3df(((_S841)).x, ((_S841)).y, ((_S841)).z))));
        (&sample_0)->dir = _S842;
        float _S843 = solidAngle(probability_4, cross_0(_S834.rows[int(1)] - _S834.rows[int(0)], _S834.rows[int(2)] - _S834.rows[int(0)]), _S841);
        (&sample_0)->density = _S843;
        bool _S844 = (fcptShadowFirst());
        bool _S845 = !_S844;
        if(_S845)
        {
            FKSurface _S846 = (fcptLightSurfaceAt((emitter_1), (_S837), (_S795.state), ((&sample_0)->dir), (context_3->depth), (length_0(_S837 - origin_4))));
            (&sample_0)->random_state = _S846.random_state;
            float3  _S847 = emitted_0(_S846.material.emissive, (&sample_0)->dir, _S846.smooth_n);
            float3  _S848 = _slang_select(_S846.skip, _S796,_S847);
            float3  _S849 = _S848 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S849;
        }
        shadow_1 = _S841;
        emitter_0 = emitter_1;
        emitter_point_0 = _S837;
    }
    FKHit _S850 = emitter_0;
    float3  _S851 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, _S795.state, &_S850);
    bool _S852 = (fcptShadowFirst());
    if(_S852)
    {
        _S810 = (emitter_0.instance_index) != 4294967295U;
    }
    else
    {
        _S810 = false;
    }
    if(_S810)
    {
        _S810 = !all_1(_S851 == _S796);
    }
    else
    {
        _S810 = false;
    }
    if(_S810)
    {
        FKSurface _S853 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (_S795.state), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S853.random_state;
        float3  _S854 = emitted_0(_S853.material.emissive, (&sample_0)->dir, _S853.smooth_n);
        float3  _S855 = _slang_select(_S853.skip, _S796,_S854);
        float3  _S856 = _S855 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S856;
    }
    float3  _S857 = (&sample_0)->radiance * _S851;
    bool _S858 = all_1(_S851 == _S796);
    float3  _S859 = _slang_select(_S858, _S796,_S857);
    (&sample_0)->radiance = _S859;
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
    float _S860 = 1.0f / (1.0f + b_2 / a_8 * (b_2 / a_8));
    bool _S861 = b_2 > 0.0f;
    float _S862 = _slang_select(_S861, _S860,1.0f);
    return _S862;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_1, float3  light_point_1)
{
    bool _S863 = vertex_0->none;
    if(_S863)
    {
        return 1.0f;
    }
    uint _S864 = (fcptLightSlot((*hit_1)));
    float _S865 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S864, light_point_1);
    float _S866 = powerHeuristic(vertex_0->pdf, _S865);
    return _S866;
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
    float _S867 = upsample(f_5, wavelength_5);
    float3  _S868 = weight_0 * make_float3 (_S867);
    bool _S869 = wavelength_5 > 0.0f;
    float3  _S870 = _slang_select(_S869, _S868,f_5);
    return _S870;
}

__device__ float3  safeDivide(float3  a_9, float3  b_3)
{
    float3  _S871 = a_9 / b_3;
    float3  _S872 = make_float3 (0.0f);
    bool3  _S873 = b_3 == _S872;
    float3  _S874 = _slang_select(_S873, _S872,_S871);
    return _S874;
}

static __device__ uint insertBits_0(uint e_2, uint newbits_0, uint offset_1, uint count_2)
{
    uint _S875 = (1U << count_2) - 1U;
    return (e_2 & (~(_S875 << offset_1))) | ((newbits_0 & _S875) << offset_1);
}

__device__ Reservoir withEnd(Reservoir r_3, uint end_type_0, uint end_0, float3  f_6)
{
    Reservoir candidate_0 = r_3;
    uint _S876 = insertBits_0(r_3.path, end_0, 0U, 5U);
    uint _S877 = insertBits_0(_S876, end_type_0, 12U, 3U);
    (&candidate_0)->path = _S877;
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
    float _S878 = rgb_to_greyscale(abs_0(f_7));
    return _S878;
}

__device__ void offer(Selection * sel_2, Reservoir candidate_1, float3  weight_1)
{
    float _S879 = resamplingTarget(weight_1);
    bool _S880 = _S879 > 0.0f;
    bool _S881;
    if(_S880)
    {
        _S881 = _S879 < 3.00000000549775576e+38f;
    }
    else
    {
        _S881 = false;
    }
    bool _S882 = !_S881;
    if(_S882)
    {
        return;
    }
    bool _S883 = sel_2->sums;
    if(_S883)
    {
        float3  _S884 = sel_2->color + weight_1;
        sel_2->color = _S884;
        return;
    }
    float _S885 = sel_2->w_sum + _S879;
    sel_2->w_sum = _S885;
    float3  _S886 = sel_2->color + weight_1;
    sel_2->color = _S886;
    Random _S887 = pcg(sel_2->random_state);
    sel_2->random_state = _S887.state;
    bool _S888 = (_S887.value * sel_2->w_sum) <= _S879;
    if(_S888)
    {
        sel_2->r = candidate_1;
    }
    return;
}

static __device__ Shift escape_0(Reservoir * r_4, bool replay_1, uint stop_0, uint rc_0, uint end_1, uint end_type_1, float scale_3, uint strata_0, Reservoir * chain_0, float3  chain_throughput_0, uint b_4, FKRay * ray_2, float3  throughput_0, float density_1, Vertex * prev_0, NEEVertex * nee_vertex_0, float sky_pdf_0, float3  spectral_weight_0, float wavelength_6, Selection * sel_3)
{
    Shift _S889 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
    bool _S890 = !nee_vertex_0->none;
    float _S891 = _slang_select(_S890, sky_pdf_0,0.0f);
    float3  _S892 = ray_2->unit_direction;
    float _S893 = escapeWeight_0(_S891, ray_2->unit_direction);
    uint _S894 = prev_0->lobe;
    float3  _S895 = environment_0(_S892, b_4, prev_0->lobe);
    float3  _S896 = pathColor(throughput_0 * _S895, spectral_weight_0, wavelength_6);
    if(replay_1)
    {
        bool _S897 = b_4 == stop_0;
        bool _S898;
        if(_S897)
        {
            _S898 = rc_0 == 3U;
        }
        else
        {
            _S898 = false;
        }
        if(_S898)
        {
            return Shift_x24init_0(_S896 * make_float3 (_S893) / make_float3 (r_4->jac), density_1 / r_4->jac);
        }
        bool _S899 = rc_0 == 0U;
        if(_S899)
        {
            _S898 = end_type_1 == 3U;
        }
        else
        {
            _S898 = false;
        }
        if(_S898)
        {
            _S898 = b_4 == end_1;
        }
        else
        {
            _S898 = false;
        }
        if(_S898)
        {
            _S898 = !prev_0->rough;
        }
        else
        {
            _S898 = false;
        }
        if(_S898)
        {
            return Shift_x24init_0(_S896 * make_float3 (_S893), 1.0f);
        }
        return _S889;
    }
    Reservoir candidate_2 = *chain_0;
    uint _S900 = chain_0->path;
    uint _S901 = extractBits_0(chain_0->path, 10U, 2U);
    bool _S902 = _S901 == 1U;
    if(_S902)
    {
        uint _S903 = extractBits_0(_S900, 5U, 5U);
        bool _S904 = _S903 == b_4;
        float _S905 = _slang_select(_S904, 1.0f,_S893);
        float3  _S906 = safeDivide(_S896 * make_float3 (_S905), chain_throughput_0);
        (&candidate_2)->radiance = _S906;
    }
    else
    {
        bool _S907 = prev_0->rough;
        if(_S907)
        {
            uint _S908 = insertBits_0(strata_0, b_4 + 1U, 5U, 5U);
            uint _S909 = insertBits_0(_S908, 3U, 10U, 2U);
            uint _S910 = insertBits_0(_S909, _S894, 15U, 3U);
            bool _S911 = prev_0->inside;
            uint _S912 = _slang_select(_S911, 1U,0U);
            uint _S913 = insertBits_0(_S910, _S912, 22U, 1U);
            (&candidate_2)->path = _S913;
            (&candidate_2)->jac = prev_0->pdf;
            (&candidate_2)->dir = _S892;
        }
    }
    float3  _S914 = _S896 * make_float3 (_S893);
    Reservoir _S915 = withEnd(candidate_2, 3U, b_4, _S914);
    offer(sel_3, _S915, _S914 * make_float3 (scale_3) / make_float3 (density_1));
    return _S889;
}

static __device__ void restir_duplicates_0(uint3  global_invocation_id_1, uint3  local_invocation_id_0, uint local_invocation_index_3)
{
    uint2  _S916 = uint2 {global_invocation_id_1.x, global_invocation_id_1.y};
    int2  _S917 = make_int2 ((int)_S916.x, (int)_S916.y);
    uint _S918 = previousSeed_0(_S917);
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
            uint _S919 = previousSeed_0(_S917 + make_int2 (x_18, y_5));
            bool _S920 = _S919 == _S918;
            uint _S921 = _slang_select(_S920, 1U,0U);
            uint count_4 = count_3 + _S921;
            int x_19 = x_18 + int(1);
            x_18 = x_19;
            count_3 = count_4;
        }
        int y_6 = y_5 + int(1);
        y_5 = y_6;
    }
    float _S922 = float(count_3 - 1U) / 288.0f;
    bool _S923 = _S918 != 0U;
    float _S924 = _slang_select(_S923, _S922,0.0f);
    fcptStoreDuplication((_S917), (make_uint4 ((F32_asuint((_S924))), 0U, 0U, 0U)));
    return;
}

__device__ uint stream(uint seed_3, uint index_0)
{
    uint _S925 = hash(index_0);
    uint _S926 = hash(seed_3 ^ _S925);
    return _S926;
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
    float3  _S927 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_3)->f = _S927;
    float _S928 = r_5.jac * shifted_0.jac;
    (&candidate_3)->jac = _S928;
    offer(sel_4, candidate_3, make_float3 (mis_0) * shifted_0.f * make_float3 (r_5.w));
    return;
}

__device__ Reservoir finalize(Selection sel_5, float c_1)
{
    Reservoir r_6 = sel_5.r;
    float _S929 = resamplingTarget((&r_6)->f);
    float _S930 = sel_5.w_sum / _S929;
    bool _S931 = _S929 > 0.0f;
    float _S932 = _slang_select(_S931, _S930,0.0f);
    (&r_6)->w = _S932;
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
    uint2  _S933 = uint2 {global_invocation_id_2.x, global_invocation_id_2.y};
    int2  _S934 = make_int2 ((int)_S933.x, (int)_S933.y);
    float3  _S935 = make_float3 (0.0f);
    FKHit _S936 = Hit_x24init_0(make_float2 (0.0f), 0U, 0U, 0U, 0.0f);
    Domain _S937 = Domain_x24init_0(_S935, _S935, &_S936, 0.0f, 0.0f);
    Domain dom_4 = _S937;
    bool _S938 = (fcptCurrentDomain((_S934), (&dom_4)));
    bool _S939 = !_S938;
    if(_S939)
    {
        Reservoir _S940 = (Reservoir{});
        fcptStoreReservoirPrevious((_S934), (_S940), ((&dom_4)->hit));
        return;
    }
    Reservoir _S941 = (fcptLoadReservoirTemporal((_S934)));
    uint t_15 = 0U;
    float count_5 = 0.0f;
    float c_sum_0 = _S941.c;
    for(;;)
    {
        uint _S942 = (fcptRestirNeighbours());
        if(t_15 < _S942)
        {
        }
        else
        {
            break;
        }
        int2  _S943 = partner_0(_S934, t_15);
        Domain neighbor_0 = _S937;
        bool _S944 = (fcptCurrentDomain((_S943), (&neighbor_0)));
        if(_S944)
        {
            float count_6 = count_5 + 1.0f;
            uint4  _S945 = (fcptReservoirTemporal((_S943), (0U)));
            float c_sum_1 = c_sum_0 + (U32_asfloat((_S945.w)));
            count_5 = count_6;
            c_sum_0 = c_sum_1;
        }
        uint t_16 = t_15 + 1U;
        t_15 = t_16;
    }
    float _S946 = _S941.c / (F32_max((count_5), (1.0f)));
    float _S947 = resamplingTarget(_S941.f);
    bool _S948 = count_5 == 0.0f;
    float _S949 = _slang_select(_S948, 1.0f,0.0f);
    Selection _S950 = (Selection{});
    Selection sel_6 = _S950;
    uint _S951 = (fcptFrame());
    uint _S952 = hash(_S951);
    uint _S953 = global_invocation_id_2.x;
    uint2  _S954 = (fcptRenderSize());
    uint _S955 = stream(_S952, _S953 + _S954.x * global_invocation_id_2.y);
    uint _S956 = stream(_S955, 195U);
    (&sel_6)->random_state = _S956;
    t_15 = 0U;
    float canonical_mis_0 = _S949;
    for(;;)
    {
        uint _S957 = (fcptRestirNeighbours());
        if(t_15 < _S957)
        {
        }
        else
        {
            break;
        }
        int2  _S958 = partner_0(_S934, t_15);
        Domain neighbor_dom_0 = _S937;
        bool _S959 = (fcptCurrentDomain((_S958), (&neighbor_dom_0)));
        if(_S959)
        {
            Reservoir _S960 = (fcptLoadReservoirTemporal((_S958)));
            uint4  _S961 = (fcptShiftData((_S958), (t_15)));
            float4  _S962 = asfloat_0(_S961);
            uint4  _S963 = (fcptShiftData((_S934), (t_15)));
            float4  _S964 = asfloat_0(_S963);
            float _S965 = (_S960.c + _S946) / c_sum_0;
            bool _S966 = _S947 > 0.0f;
            float canonical_mis_1;
            if(_S966)
            {
                float _S967 = _S965 * _S946 * _S947;
                float _S968 = _S946 * _S947;
                float _S969 = resamplingTarget(float3 {_S964.x, _S964.y, _S964.z});
                float canonical_mis_2 = canonical_mis_0 + _S967 / (_S968 + _S960.c * _S969);
                canonical_mis_1 = canonical_mis_2;
            }
            else
            {
                canonical_mis_1 = canonical_mis_0;
            }
            float _S970 = resamplingTarget(_S960.f);
            float3  _S971 = float3 {_S962.x, _S962.y, _S962.z};
            Shift _S972 = Shift_x24init_0(_S971, _S962.w);
            float _S973 = _S965 * _S960.c * _S970;
            float _S974 = _S960.c * _S970;
            float _S975 = resamplingTarget(_S971);
            offerShifted(&sel_6, _S960, _S972, _S973 / (_S974 + _S946 * _S975));
            canonical_mis_0 = canonical_mis_1;
        }
        uint t_17 = t_15 + 1U;
        t_15 = t_17;
    }
    offerShifted(&sel_6, _S941, Shift_x24init_0(_S941.f, 1.0f), canonical_mis_0);
    Reservoir _S976 = finalize(sel_6, c_sum_0);
    fcptStoreReservoirPrevious((_S934), (_S976), ((&dom_4)->hit));
    fcptStorePreviousLayer((_S934), (5U), (make_uint4 (asuint_0((&(&dom_4)->hit)->uv).x, asuint_0((&(&dom_4)->hit)->uv).y, 0U, 0U)));
    fcptAddColor((_S934), (make_float4 ((&sel_6)->color.x, (&sel_6)->color.y, (&sel_6)->color.z, 0.0f)));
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
    uint _S977 = queuedShift_0(workgroup_id_1, local_invocation_index_4);
    bool _S978 = _S977 != 4294967295U;
    if(_S978)
    {
        uint2  _S979 = make_uint2 (_S977, _S977 >> 14U) & make_uint2 (16383U);
        int2  _S980 = make_int2 ((int)_S979.x, (int)_S979.y);
        ShiftJob _S981 = (ShiftJob{});
        ShiftJob shift_job_0 = _S981;
        Shift _S982 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
        uint _S983 = _S977 >> 28U;
        bool _S984 = spatialJob_0(_S980, _S983, &shift_job_0, true);
        Shift shifted_1;
        if(_S984)
        {
            Domain _S985 = (&shift_job_0)->dom;
            Reservoir _S986 = (&shift_job_0)->r;
            Shift _S987 = passShift_0(&_S985, &_S986);
            shifted_1 = _S987;
        }
        else
        {
            shifted_1 = _S982;
        }
        fcptStoreShiftData((_S980), (_S983), (make_uint4 (asuint_1(shifted_1.f).x, asuint_1(shifted_1.f).y, asuint_1(shifted_1.f).z, (F32_asuint((shifted_1.jac))))));
    }
    return;
}

static __device__ void restir_prepass_0(uint3  global_invocation_id_3, uint local_invocation_index_5)
{
    uint2  _S988 = uint2 {global_invocation_id_3.x, global_invocation_id_3.y};
    int2  _S989 = make_int2 ((int)_S988.x, (int)_S988.y);
    FixedArray<uint, 3>  _S990;
    spatialBins_0(_S989, &_S990);
    FixedArray<uint, 3>  _S991 = _S990;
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
        bool _S992 = (_S991[t_18]) == 40U;
        if(_S992)
        {
            fcptStoreShiftData((_S989), (t_18), (make_uint4 (0U)));
        }
        uint t_19 = t_18 + 1U;
        t_18 = t_19;
    }
    FixedArray<uint, 3>  _S993 = _S991;
    queueShifts_0(_S989, &_S993, global_invocation_id_3, local_invocation_index_5);
    return;
}

static __device__ void restir_count_0(uint3  global_invocation_id_4, uint local_invocation_index_6)
{
    uint2  _S994 = uint2 {global_invocation_id_4.x, global_invocation_id_4.y};
    int2  _S995 = make_int2 ((int)_S994.x, (int)_S994.y);
    FixedArray<uint, 3>  _S996;
    spatialBins_0(_S995, &_S996);
    FixedArray<uint, 3>  _S997 = _S996;
    countShifts_0(&_S997, local_invocation_index_6);
    return;
}

static __device__ void restir_temporal_shift_0(uint3  workgroup_id_2, uint local_invocation_index_7)
{
    uint _S998 = queuedShift_0(workgroup_id_2, local_invocation_index_7);
    bool _S999 = _S998 != 4294967295U;
    if(_S999)
    {
        uint2  _S1000 = make_uint2 (_S998, _S998 >> 14U) & make_uint2 (16383U);
        int2  _S1001 = make_int2 ((int)_S1000.x, (int)_S1000.y);
        int2  _S1002 = storedNeighbor_0(_S1001);
        uint _S1003 = _S998 >> 28U;
        Shift _S1004 = temporalShiftAt_0(_S1001, _S1002, _S1003);
        fcptStoreTemporalShift((_S1001), (_S1003), (make_uint4 (asuint_1(_S1004.f).x, asuint_1(_S1004.f).y, asuint_1(_S1004.f).z, (F32_asuint((_S1004.jac))))));
    }
    return;
}

static __device__ void restir_temporal_prepass_0(uint3  global_invocation_id_5, uint local_invocation_index_8)
{
    uint2  _S1005 = uint2 {global_invocation_id_5.x, global_invocation_id_5.y};
    int2  _S1006 = make_int2 ((int)_S1005.x, (int)_S1005.y);
    FixedArray<uint, 3>  _S1007;
    temporalBins_0(_S1006, &_S1007);
    FixedArray<uint, 3>  _S1008 = _S1007;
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
        bool _S1009 = (_S1008[t_20]) == 40U;
        if(_S1009)
        {
            fcptStoreTemporalShift((_S1006), (t_20), (make_uint4 (0U)));
        }
        uint t_21 = t_20 + 1U;
        t_20 = t_21;
    }
    FixedArray<uint, 3>  _S1010 = _S1008;
    queueShifts_0(_S1006, &_S1010, global_invocation_id_5, local_invocation_index_8);
    return;
}

static __device__ void restir_temporal_count_0(uint3  global_invocation_id_6, uint local_invocation_index_9)
{
    uint2  _S1011 = uint2 {global_invocation_id_6.x, global_invocation_id_6.y};
    int2  _S1012 = make_int2 ((int)_S1011.x, (int)_S1011.y);
    bool _S1013 = (fcptSceneUnchanged());
    bool _S1014 = !_S1013;
    bool _S1015;
    if(_S1014)
    {
        uint2  _S1016 = (fcptRenderSize());
        int2  _S1017 = make_int2 ((int)_S1016.x, (int)_S1016.y);
        _S1015 = all_0(_S1012 < _S1017);
    }
    else
    {
        _S1015 = false;
    }
    if(_S1015)
    {
        Reservoir _S1018 = (fcptLoadReservoirInitial((_S1012)));
        int2  _S1019 = sampleNeighbor_0(_S1012, _S1018.seed);
        fcptStoreTemporalNeighbor((_S1012), (_S1019));
    }
    FixedArray<uint, 3>  _S1020;
    temporalBins_0(_S1012, &_S1020);
    FixedArray<uint, 3>  _S1021 = _S1020;
    countShifts_0(&_S1021, local_invocation_index_9);
    return;
}

static __device__ float interpolate_0(float a_10, float b_5, float t_22)
{
    return a_10 + (b_5 - a_10) * t_22;
}

static __device__ void restir_temporal_0(uint3  global_invocation_id_7)
{
    uint2  _S1022 = uint2 {global_invocation_id_7.x, global_invocation_id_7.y};
    int2  _S1023 = make_int2 ((int)_S1022.x, (int)_S1022.y);
    float3  _S1024 = make_float3 (0.0f);
    FKHit _S1025 = Hit_x24init_0(make_float2 (0.0f), 0U, 0U, 0U, 0.0f);
    Domain _S1026 = Domain_x24init_0(_S1024, _S1024, &_S1025, 0.0f, 0.0f);
    Domain dom_5 = _S1026;
    bool _S1027 = (fcptCurrentDomain((_S1023), (&dom_5)));
    bool _S1028 = !_S1027;
    if(_S1028)
    {
        Reservoir _S1029 = (Reservoir{});
        fcptStoreReservoirTemporal((_S1023), (_S1029), ((&dom_5)->hit));
        return;
    }
    Reservoir _S1030 = (fcptLoadReservoirInitial((_S1023)));
    bool _S1031 = (fcptTemporalQueued());
    bool _S1032 = (fcptSceneUnchanged());
    bool _S1033;
    if(_S1032)
    {
        _S1033 = true;
    }
    else
    {
        _S1033 = !_S1031;
    }
    int2  _S1034;
    if(_S1033)
    {
        int2  _S1035 = sampleNeighbor_0(_S1023, _S1030.seed);
        _S1034 = _S1035;
    }
    else
    {
        int2  _S1036 = storedNeighbor_0(_S1023);
        _S1034 = _S1036;
    }
    bool _S1037 = (_S1034.x) >= int(0);
    Reservoir r_7;
    if(_S1037)
    {
        Reservoir _S1038 = (fcptLoadReservoirPrevious((_S1034)));
        uint4  _S1039 = (fcptDuplication((_S1034)));
        float _S1040 = (U32_asfloat((_S1039.x)));
        uint _S1041 = (fcptRestirDecorrelation());
        bool _S1042 = _S1041 == 1U;
        float _S1043 = _slang_select(_S1042, _S1040,0.0f);
        float _S1044 = interpolate_0(20.0f, 1.0f, (F32_pow((_S1043), (0.10000000149011612f))));
        float _S1045 = (F32_min((_S1038.c), (_S1044)));
        bool _S1046 = (fcptSceneUnchanged());
        float4  _S1047 = make_float4 (_S1038.f.x, _S1038.f.y, _S1038.f.z, 1.0f);
        bool _S1048 = !_S1046;
        if(_S1048)
        {
            _S1033 = _S1031;
        }
        else
        {
            _S1033 = false;
        }
        float4  to_current_0;
        if(_S1033)
        {
            uint4  _S1049 = (fcptTemporalShift((_S1023), (0U)));
            float4  _S1050 = asfloat_0(_S1049);
            to_current_0 = _S1050;
        }
        else
        {
            if(_S1048)
            {
                Shift _S1051 = temporalShiftAt_0(_S1023, _S1034, 0U);
                float4  _S1052 = make_float4 (_S1051.f.x, _S1051.f.y, _S1051.f.z, _S1051.jac);
                to_current_0 = _S1052;
            }
            else
            {
                to_current_0 = _S1047;
            }
        }
        Domain own_1 = _S1026;
        if(_S1046)
        {
            _S1033 = true;
        }
        else
        {
            bool _S1053 = (fcptPreviousScenes());
            bool _S1054 = !_S1053;
            if(_S1054)
            {
                _S1033 = (_S1030.w) > 0.0f;
            }
            else
            {
                _S1033 = false;
            }
            if(_S1033)
            {
                bool _S1055 = (fcptStoredDomainInitial((_S1023), (_S1030.seed), (&own_1)));
                _S1033 = _S1055;
            }
            else
            {
                _S1033 = false;
            }
            if(_S1033)
            {
                Domain _S1056 = (fcptPreviousDomain((_S1034), (_S1030.seed)));
                Domain _S1057 = _S1056;
                Domain _S1058 = own_1;
                bool _S1059 = sameDomain_0(&_S1057, &_S1058);
                _S1033 = _S1059;
            }
            else
            {
                _S1033 = false;
            }
        }
        float4  _S1060 = make_float4 (_S1030.f.x, _S1030.f.y, _S1030.f.z, 1.0f);
        bool _S1061 = !_S1033;
        if(_S1061)
        {
            _S1033 = _S1031;
        }
        else
        {
            _S1033 = false;
        }
        float4  to_previous_0;
        if(_S1033)
        {
            uint4  _S1062 = (fcptTemporalShift((_S1023), (1U)));
            float4  _S1063 = asfloat_0(_S1062);
            to_previous_0 = _S1063;
        }
        else
        {
            if(_S1061)
            {
                Shift _S1064 = temporalShiftAt_0(_S1023, _S1034, 1U);
                float4  _S1065 = make_float4 (_S1064.f.x, _S1064.f.y, _S1064.f.z, _S1064.jac);
                to_previous_0 = _S1065;
            }
            else
            {
                to_previous_0 = _S1060;
            }
        }
        float _S1066 = resamplingTarget(_S1030.f);
        float _S1067 = resamplingTarget(_S1038.f);
        Selection _S1068 = (Selection{});
        Selection sel_7 = _S1068;
        uint _S1069 = (fcptFrame());
        uint _S1070 = hash(_S1069);
        uint _S1071 = global_invocation_id_7.x;
        uint2  _S1072 = (fcptRenderSize());
        uint _S1073 = stream(_S1070, _S1071 + _S1072.x * global_invocation_id_7.y);
        uint _S1074 = stream(_S1073, 194U);
        (&sel_7)->random_state = _S1074;
        float _S1075 = _S1030.c * _S1066;
        float4  _S1076 = to_previous_0;
        float _S1077 = resamplingTarget(float3 {_S1076.x, _S1076.y, _S1076.z});
        float _S1078 = _S1075 / (_S1075 + _S1045 * _S1077);
        float _S1079 = _S1045 * _S1067;
        float4  _S1080 = to_current_0;
        float3  _S1081 = float3 {_S1080.x, _S1080.y, _S1080.z};
        float _S1082 = resamplingTarget(_S1081);
        float _S1083 = _S1079 / (_S1079 + _S1030.c * _S1082);
        float2  _S1084 = make_float2 (_S1078, _S1083);
        offerShifted(&sel_7, _S1030, Shift_x24init_0(_S1030.f, 1.0f), _S1078);
        offerShifted(&sel_7, _S1038, Shift_x24init_0(_S1081, to_current_0.w), _S1083);
        Reservoir _S1085 = finalize(sel_7, _S1030.c + _S1045);
        r_7 = _S1085;
    }
    else
    {
        r_7 = _S1030;
    }
    fcptStoreReservoirTemporal((_S1023), (r_7), ((&dom_5)->hit));
    return;
}

static __device__ void restir_initial_0(uint3  global_invocation_id_8)
{
    uint2  _S1086 = uint2 {global_invocation_id_8.x, global_invocation_id_8.y};
    int2  _S1087 = make_int2 ((int)_S1086.x, (int)_S1086.y);
    float3  _S1088 = make_float3 (0.0f);
    float2  _S1089 = make_float2 (0.0f);
    FKHit _S1090 = Hit_x24init_0(_S1089, 0U, 0U, 0U, 0.0f);
    Domain _S1091 = Domain_x24init_0(_S1088, _S1088, &_S1090, 0.0f, 0.0f);
    Domain dom_6 = _S1091;
    bool _S1092 = (fcptCurrentDomain((_S1087), (&dom_6)));
    bool _S1093 = !_S1092;
    if(_S1093)
    {
        Reservoir _S1094 = (Reservoir{});
        fcptStoreReservoirInitial((_S1087), (_S1094), ((&dom_6)->hit));
        return;
    }
    uint _S1095 = (fcptFrame());
    uint _S1096 = hash(_S1095);
    uint _S1097 = global_invocation_id_8.x;
    uint2  _S1098 = (fcptRenderSize());
    uint _S1099 = global_invocation_id_8.y;
    uint _S1100 = stream(_S1096, _S1097 + _S1098.x * _S1099);
    uint2  _S1101 = (fcptRenderSize());
    uint _S1102 = stream(_S1097 + _S1101.x * _S1099, 512U);
    Selection _S1103 = (Selection{});
    Selection initial_0 = _S1103;
    uint _S1104 = stream(_S1100, 193U);
    (&initial_0)->random_state = _S1104;
    bool _S1105 = (fcptRestirUsed());
    bool _S1106 = !_S1105;
    (&initial_0)->sums = _S1106;
    uint _S1107 = stream(_S1100, 0U);
    (&(&initial_0)->r)->seed = _S1107;
    FKHit _S1108 = Hit_x24init_0(_S1089, 4294967295U, 0U, 0U, 0.0f);
    uint _S1109 = (fcptSamples());
    float _S1110 = 1.0f / float(_S1109);
    FKHit hit_2 = _S1108;
    uint i_22 = 0U;
    float3  seen_1 = _S1088;
    for(;;)
    {
        uint _S1111 = (fcptSamples());
        if(i_22 < _S1111)
        {
        }
        else
        {
            break;
        }
        Reservoir _S1112 = (Reservoir{});
        Reservoir r_8 = _S1112;
        uint _S1113 = stream(_S1100, i_22);
        (&r_8)->seed = _S1113;
        uint _S1114 = (fcptFrame());
        uint _S1115 = (fcptSamples());
        uint _S1116 = _S1114 * _S1115 + i_22;
        uint _S1117 = insertBits_0(0U, 1U, 24U, 1U);
        uint _S1118 = insertBits_0(_S1117, (_S1102 + _S1116 * 2654435769U) >> 25U, 25U, 7U);
        (&r_8)->path = _S1118;
        Domain path_0 = _S1091;
        bool _S1119 = (fcptStoredDomainInitial((_S1087), ((&r_8)->seed), (&path_0)));
        bool _S1120 = !_S1119;
        if(_S1120)
        {
            float3  _S1121 = (fcptMissed((_S1087), (path_0), (_S1110)));
            float3  seen_2 = seen_1 + _S1121;
            seen_1 = seen_2;
            uint i_23 = i_22 + 1U;
            i_22 = i_23;
            continue;
        }
        Domain _S1122 = path_0;
        Reservoir _S1123 = r_8;
        Shift _S1124 = passWalk_0(&_S1122, &_S1123, false, _S1110, &initial_0);
        bool _S1125 = ((&(&initial_0)->r)->seed) == ((&r_8)->seed);
        FKHit hit_3;
        if(_S1125)
        {
            FKHit _S1126 = (&path_0)->hit;
            hit_3 = _S1126;
        }
        else
        {
            hit_3 = hit_2;
        }
        hit_2 = hit_3;
        uint i_23 = i_22 + 1U;
        i_22 = i_23;
    }
    uint _S1127 = (fcptSamples());
    float3  seen_3 = seen_1 + (&initial_0)->glow / make_float3 (float(_S1127));
    float3  _S1128 = seen_3 + (&initial_0)->color;
    bool _S1129 = (&initial_0)->sums;
    float3  _S1130 = _slang_select(_S1129, _S1128,seen_3);
    fcptAddColor((_S1087), (make_float4 (_S1130.x, _S1130.y, _S1130.z, 1.0f)));
    Reservoir _S1131 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S1087), (_S1131), (hit_2));
    return;
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_4, float3  origin_5, float3  smooth_n_3, float3  start_6)
{
    NEEVertex _S1132;
    (&_S1132)->none = none_0;
    (&_S1132)->pdf = pdf_4;
    (&_S1132)->origin = origin_5;
    (&_S1132)->smooth_n = smooth_n_3;
    (&_S1132)->start = start_6;
    return _S1132;
}

static __device__ Vertex Vertex_x24init_0(bool rough_0, uint lobe_1, float pdf_5, float cos_0, bool inside_0)
{
    Vertex _S1133;
    (&_S1133)->rough = rough_0;
    (&_S1133)->lobe = lobe_1;
    (&_S1133)->pdf = pdf_5;
    (&_S1133)->cos = cos_0;
    (&_S1133)->inside = inside_0;
    return _S1133;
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
    float3  _S1134 = exp_0((make_float3 (sigma_0) - extinction_0) * make_float3 (distance_2));
    float3  _S1135 = scatter_0 * _S1134 / make_float3 (sigma_0);
    float3  _S1136 = _slang_select(scatters_0, _S1135,_S1134);
    return _S1136;
}

static __device__ uint arrivalLobe_0(uint b_6, uint prev_lobe_0)
{
    bool _S1137 = b_6 > 0U;
    uint _S1138 = _slang_select(_S1137, prev_lobe_0,3U);
    return _S1138;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_0, uint depth_2, uint lobe_2, bool surface_6, float length_2, float width_1, FKHit * own_2, bool fiber_0)
{
    ShadowContext _S1139;
    (&_S1139)->extinction_behind = extinction_behind_0;
    (&_S1139)->extinction_front = extinction_front_0;
    (&_S1139)->fillings = fillings_0;
    (&_S1139)->side = side_0;
    (&_S1139)->depth = depth_2;
    (&_S1139)->lobe = lobe_2;
    (&_S1139)->surface = surface_6;
    (&_S1139)->length = length_2;
    (&_S1139)->width = width_1;
    (&_S1139)->own = *own_2;
    (&_S1139)->fiber = fiber_0;
    return _S1139;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1140 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1140)
    {
        return 0.07957746833562851f;
    }
    float _S1141 = g_0 * g_0;
    return (1.0f - _S1141) * 0.25f * 0.31830987334251404f / (F32_pow((1.0f + _S1141 - 2.0f * g_0 * mu_0), (1.5f)));
}

__device__ float survivalProbability(float3  throughput_1, float density_2)
{
    return (F32_min(((F32_max(((F32_max((throughput_1.x), ((F32_max((throughput_1.y), (throughput_1.z)))))) / density_2), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_10)
{
    Random _S1142 = pcg(random_state_10);
    Random _S1143 = pcg(_S1142.state);
    float _S1144 = 1.0f - 2.0f * _S1142.value;
    float _S1145 = (F32_sqrt(((F32_max((1.0f - _S1144 * _S1144), (0.0f))))));
    float _S1146 = 6.28318548202514648f * _S1143.value;
    return make_float3 (_S1145 * (F32_cos((_S1146))), _S1145 * (F32_sin((_S1146))), _S1144);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_12, uint random_state_11, float * pdf_6)
{
    bool _S1147 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1147)
    {
        *pdf_6 = 0.07957746833562851f;
        float3  _S1148 = isotropic_0(random_state_11);
        return _S1148;
    }
    Random _S1149 = pcg(random_state_11);
    Random _S1150 = pcg(_S1149.state);
    float _S1151 = g_1 * g_1;
    float _S1152 = 2.0f * g_1;
    float _S1153 = (1.0f - _S1151) / (1.0f - g_1 + _S1152 * _S1149.value);
    float _S1154 = clamp_1((1.0f + _S1151 - _S1153 * _S1153) / _S1152, -1.0f, 1.0f);
    float _S1155 = (F32_sqrt(((F32_max((1.0f - _S1154 * _S1154), (0.0f))))));
    float _S1156 = 6.28318548202514648f * _S1150.value;
    float _S1157 = phaseHG_0(g_1, _S1154);
    *pdf_6 = _S1157;
    float3  _S1158 = tangentToWorld(make_float3 (_S1155 * (F32_cos((_S1156))), _S1154, _S1155 * (F32_sin((_S1156)))), dir_12);
    float3  _S1159 = ((((_S1158)) * make_float3(rnorm3df(((_S1158)).x, ((_S1158)).y, ((_S1158)).z))));
    return _S1159;
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_0, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_1, float velvet_0, float3  toon_2, float dispersion_0)
{
    BSDFMaterial _S1160;
    (&_S1160)->albedo = albedo_1;
    (&_S1160)->emissive = emissive_1;
    (&_S1160)->roughness = roughness_0;
    (&_S1160)->metallic = metallic_0;
    (&_S1160)->transmission = transmission_0;
    (&_S1160)->ior = ior_0;
    (&_S1160)->absorption = absorption_0;
    (&_S1160)->specular_tint = specular_tint_0;
    (&_S1160)->specular_level = specular_level_0;
    (&_S1160)->translucent = translucent_0;
    (&_S1160)->sheen = sheen_2;
    (&_S1160)->sheen_roughness = sheen_roughness_0;
    (&_S1160)->anisotropy = anisotropy_0;
    (&_S1160)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1160)->tangent = tangent_1;
    (&_S1160)->velvet = velvet_0;
    (&_S1160)->toon = toon_2;
    (&_S1160)->dispersion = dispersion_0;
    return _S1160;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1161;
    (&_S1161)->scatter = scatter_1;
    (&_S1161)->extinction = extinction_1;
    (&_S1161)->g = g_2;
    return _S1161;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_4, float3  geometry_n_2, float geometry_offset_2, BSDFMaterial * material_14, bool skip_0, uint random_state_12, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0)
{
    FKSurface _S1162;
    (&_S1162)->smooth_n = smooth_n_4;
    (&_S1162)->geometry_n = geometry_n_2;
    (&_S1162)->geometry_offset = geometry_offset_2;
    (&_S1162)->material = *material_14;
    (&_S1162)->skip = skip_0;
    (&_S1162)->random_state = random_state_12;
    (&_S1162)->coverage = coverage_0;
    (&_S1162)->encloses = encloses_0;
    (&_S1162)->volume = *volume_0;
    (&_S1162)->fills = fills_0;
    (&_S1162)->hair = hair_0;
    return _S1162;
}

static __device__ FKSurface emitting_0(FKSurface * surface_7, bool top_0)
{
    FKSurface lower_0 = *surface_7;
    float3  _S1163 = (&surface_7->material)->emissive;
    float3  _S1164 = make_float3 (0.0f);
    bool _S1165 = !top_0;
    float3  _S1166 = _slang_select(_S1165, _S1164,_S1163);
    (&(&lower_0)->material)->emissive = _S1166;
    return lower_0;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_8, float u_1)
{
    float _S1167 = surface_8->coverage;
    bool _S1168 = u_1 < _S1167;
    if(_S1168)
    {
        return *surface_8;
    }
    float3  _S1169 = make_float3 (0.0f);
    float3  _S1170 = make_float3 (1.0f);
    BSDFMaterial _S1171 = Material_x24init_0(_S1169, _S1169, 0.0f, 0.0f, 0.0f, 0.0f, _S1169, _S1170, 1.0f, _S1169, _S1169, 0.5f, 0.0f, 0.0f, _S1169, 0.0f, _S1169, 0.0f);
    BSDFMaterial material_15 = _S1171;
    (&material_15)->albedo = _S1170;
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
    bool _S1172 = transmission_1 > 0.0f;
    bool _S1173;
    if(_S1172)
    {
        _S1173 = true;
    }
    else
    {
        _S1173 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1174 = _slang_select(_S1173, 1.0f,-1.0f);
    return _S1174;
}

static __device__ bool arrivesBehind_0(float3  dir_13, float3  n_10)
{
    return (dot_0(dir_13, n_10)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_9, float3  dir_14)
{
    float3  _S1175 = surface_9->geometry_n;
    float _S1176 = facingSign((&surface_9->material)->transmission, surface_9->geometry_n, dir_14);
    FKSurface faced_0 = *surface_9;
    float3  _S1177 = surface_9->smooth_n * make_float3 (_S1176);
    (&faced_0)->smooth_n = _S1177;
    float3  _S1178 = _S1175 * make_float3 (_S1176);
    (&faced_0)->geometry_n = _S1178;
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
    float3  _S1179 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_3) * log_0(_S1179));
}

__device__ bool dispersive(BSDFMaterial material_16)
{
    bool _S1180 = (material_16.dispersion) > 0.0f;
    bool _S1181;
    if(_S1180)
    {
        _S1181 = (material_16.ior) != 1.0f;
    }
    else
    {
        _S1181 = false;
    }
    return _S1181;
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
        uint _S1182 = (low_1 + high_1 + 1U) / 2U;
        bool _S1183 = (WAVELENGTH_CDF_0[_S1182]) <= u_2;
        if(_S1183)
        {
            low_1 = _S1182;
        }
        else
        {
            uint _S1184 = _S1182 - 1U;
            high_1 = _S1184;
        }
    }
    uint _S1185 = low_1;
    float _S1186 = WAVELENGTH_CDF_0[low_1 + 1U] - WAVELENGTH_CDF_0[low_1];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_1) + (u_2 - WAVELENGTH_CDF_0[_S1185]) / _S1186), _S1186 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_7)
{
    float _S1187 = clamp_1((wavelength_7 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1188 = (U32_min((uint(_S1187)), (79U)));
    uint _S1189 = 3U * _S1188;
    float3  _S1190 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1189], WAVELENGTH_WEIGHTS_0[_S1189 + 1U], WAVELENGTH_WEIGHTS_0[_S1189 + 2U]);
    float3  _S1191 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1189 + 3U], WAVELENGTH_WEIGHTS_0[_S1189 + 4U], WAVELENGTH_WEIGHTS_0[_S1189 + 5U]);
    return _S1190 + (_S1191 - _S1190) * make_float3 (_S1187 - float(_S1188));
}

__device__ float dispersedIor(float ior_1, float dispersion_1, float wavelength_8)
{
    float _S1192 = (ior_1 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    float _S1193 = _S1192 * (1.0f / (wavelength_8 * wavelength_8) - 2.89662933349609375f);
    bool _S1194 = dispersion_1 > 0.0f;
    float _S1195 = _slang_select(_S1194, _S1193,0.0f);
    return ior_1 + _S1195;
}

__device__ float2  vertexEta(BSDFMaterial material_17, float n_dot_v_0)
{
    bool _S1196 = n_dot_v_0 < 0.0f;
    float _S1197 = _slang_select(_S1196, material_17.ior,1.0f);
    float _S1198 = _slang_select(_S1196, 1.0f,material_17.ior);
    return make_float2 (_S1197, _S1198);
}

__device__ float2  wavelengthEta(BSDFMaterial material_18, float n_dot_v_1, float wavelength_9)
{
    BSDFMaterial refractive_0 = material_18;
    float _S1199 = dispersedIor(material_18.ior, material_18.dispersion, wavelength_9);
    bool _S1200 = wavelength_9 > 0.0f;
    float _S1201 = _slang_select(_S1200, _S1199,material_18.ior);
    (&refractive_0)->ior = _S1201;
    float2  _S1202 = vertexEta(refractive_0, n_dot_v_1);
    return _S1202;
}

__device__ bool neeDecision(BSDFMaterial material_19, float n_dot_v_2, float eta_i_5, float eta_o_5)
{
    float _S1203 = fresnel((F32_abs((n_dot_v_2))), eta_i_5, eta_o_5);
    float3  _S1204 = mix_0(make_float3 (_S1203), material_19.albedo, material_19.metallic);
    float _S1205 = rgb_to_greyscale(_S1204);
    float _S1206 = (F32_max(((1.0f - _S1205) * (1.0f - material_19.metallic) * (1.0f - material_19.transmission)), (0.0f)));
    bool _S1207 = _S1206 > 0.03999999910593033f;
    bool _S1208;
    if(_S1207)
    {
        _S1208 = true;
    }
    else
    {
        _S1208 = (material_19.roughness) > 0.10000000149011612f;
    }
    return _S1208;
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_20)
{
    float _S1209 = rgb_to_greyscale(material_20->translucent);
    return _S1209 > 0.0f;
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
    MediumSides _S1210;
    (&_S1210)->behind = *behind_0;
    (&_S1210)->front = *front_0;
    (&_S1210)->fillings = fillings_1;
    (&_S1210)->face = face_1;
    return _S1210;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_10, FKMedium * medium_0, uint filling_0, float3  dir_15, FKMedium * outside_0)
{
    float3  _S1211 = surface_10->geometry_n;
    MediumSides _S1212 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_10->geometry_n);
    MediumSides sides_0 = _S1212;
    bool _S1213 = surface_10->encloses;
    if(_S1213)
    {
        (&sides_0)->behind = surface_10->volume;
        *&((&(&sides_0)->fillings)->x) = surface_10->fills;
        bool _S1214 = (dot_0(dir_15, _S1211)) > 0.0f;
        if(_S1214)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_11, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_16, uint depth_3, uint lobe_3, float length_3, float width_2, FKHit * own_3, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1215 = surface_11->geometry_n;
    ShadowContext _S1216 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_11->geometry_n, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
    bool _S1217 = surface_11->encloses;
    ShadowContext context_4;
    if(_S1217)
    {
        FKSurface faced_1 = *surface_11;
        float3  _S1218 = - _S1215;
        float3  _S1219 = _slang_select(turned_0, _S1218,_S1215);
        (&faced_1)->geometry_n = _S1219;
        FKMedium _S1220 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1221 = faced_1;
        FKMedium _S1222 = _S1220;
        MediumSides _S1223 = mediumSides_0(&_S1221, &_S1222, filling_1, dir_16, outside_1);
        ShadowContext _S1224 = ShadowContext_x24init_0(_S1223.behind.extinction, _S1223.front.extinction, _S1223.fillings, _S1215, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
        if(turned_0)
        {
            uint2  _S1225 = _S1223.fillings;
            ShadowContext _S1226 = ShadowContext_x24init_0(_S1223.front.extinction, _S1223.behind.extinction, uint2 {_S1225.y, _S1225.x}, _S1215, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
            context_4 = _S1226;
        }
        else
        {
            context_4 = _S1224;
        }
    }
    else
    {
        context_4 = _S1216;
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

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_8, TreeSample * light_2, float3  smooth_n_5, float3  geometry_n_3, BSDFMaterial * material_21, float eta_i_6, float eta_o_6, bool competing_1, uint random_state_13)
{
    float3  _S1227 = light_2->dir;
    bool _S1228 = (dot_0(geometry_n_3, - in_dir_8) * dot_0(geometry_n_3, light_2->dir)) <= 0.0f;
    FixedArray<float3 , 5>  throughputs_1;
    FixedArray<float, 5>  pdfs_4;
    float3  _S1229 = BSDF(in_dir_8, _S1227, smooth_n_5, *material_21, eta_i_6, eta_o_6, _S1228, random_state_13, &throughputs_1, &pdfs_4);
    bool _S1230 = !competing_1;
    bool _S1231;
    if(_S1230)
    {
        _S1231 = true;
    }
    else
    {
        _S1231 = (light_2->density) == 0.0f;
    }
    if(_S1231)
    {
        return _S1229 * light_2->radiance;
    }
    float3  _S1232 = make_float3 (0.0f);
    uint i_28 = 0U;
    float3  weighted_0 = _S1232;
    for(;;)
    {
        if(i_28 < 5U)
        {
        }
        else
        {
            break;
        }
        bool _S1233 = (pdfs_4[i_28]) > 0.0f;
        if(_S1233)
        {
            float _S1234 = light_2->density;
            float _S1235 = pdfs_4[i_28] / light_2->density;
            float3  weighted_1 = weighted_0 + throughputs_1[i_28] * make_float3 (pdfs_4[i_28]) / make_float3 (_S1234 * (1.0f + _S1235 * _S1235));
            weighted_0 = weighted_1;
        }
        uint i_29 = i_28 + 1U;
        i_28 = i_29;
    }
    return weighted_0 * light_2->radiance * make_float3 (light_2->density);
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_2, uint random_state_14, bool refracted_3, uint lobe_4, float pdf_7)
{
    SampleBSDF _S1236;
    (&_S1236)->unit_direction = unit_direction_1;
    (&_S1236)->throughput = throughput_2;
    (&_S1236)->random_state = random_state_14;
    (&_S1236)->refracted = refracted_3;
    (&_S1236)->lobe = lobe_4;
    (&_S1236)->pdf = pdf_7;
    return _S1236;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_9, float3  n_i_13, float n_i_dot_v_3, BSDFMaterial material_22, Weights w_14, uint random_state_15)
{
    float3  _S1237 = make_float3 (1.0f);
    SampleBSDF _S1238 = SampleBSDF_x24init_0(_S1237, _S1237, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S1238;
    Random _S1239 = pcg(random_state_15);
    Random _S1240 = pcg(_S1239.state);
    (&sample_1)->random_state = _S1240.state;
    float _S1241 = _S1239.value;
    float _S1242 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1241 * _S1241))))));
    float _S1243 = 6.28318548202514648f * _S1240.value;
    float3  _S1244 = tangentToWorld(make_float3 (_S1242 * (F32_cos((_S1243))), _S1239.value, _S1242 * (F32_sin((_S1243)))), n_i_13);
    (&sample_1)->unit_direction = _S1244;
    (&sample_1)->lobe = 4U;
    float3  _S1245 = sheenVelvetBSDF((&sample_1)->unit_direction, v_9, n_i_13, material_22, w_14);
    (&sample_1)->throughput = _S1245;
    float _S1246 = sheenVelvetPDF(_S1239.value, n_i_dot_v_3, w_14);
    (&sample_1)->pdf = _S1246;
    return sample_1;
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1247 = (F32_sqrt((random_1_0)));
    float _S1248 = 6.28318548202514648f * random_2_0;
    float _S1249 = _S1247 * (F32_cos((_S1248)));
    float _S1250 = _S1247 * (F32_sin((_S1248)));
    float _S1251 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1249 * _S1249 - _S1250 * _S1250))))));
    return make_float3 (_S1249, _S1251, _S1250);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_3, float3  n_i_14, float n_i_dot_v_4, BSDFMaterial material_23, Weights w_15, uint random_state_16)
{
    float3  _S1252 = make_float3 (1.0f);
    SampleBSDF _S1253 = SampleBSDF_x24init_0(_S1252, _S1252, 0U, false, 0U, 0.0f);
    SampleBSDF sample_2 = _S1253;
    Random _S1254 = pcg(random_state_16);
    Random _S1255 = pcg(_S1254.state);
    (&sample_2)->random_state = _S1255.state;
    float3  _S1256 = sampleCosWeightedHemisphere(_S1254.value, _S1255.value);
    float _S1257 = translucentShare(material_23);
    bool _S1258 = u_3 < (w_15.p_diffuse * _S1257);
    float _S1259 = _S1256.y;
    float _S1260 = - _S1259;
    float _S1261 = _slang_select(_S1258, _S1260,_S1259);
    float3  _S1262 = tangentToWorld(make_float3 (_S1256.x, _S1261, _S1256.z), n_i_14);
    (&sample_2)->unit_direction = _S1262;
    (&sample_2)->refracted = _S1258;
    (&sample_2)->lobe = 0U;
    float3  _S1263 = diffuseBSDF((&sample_2)->unit_direction, n_i_14, material_23, w_15);
    (&sample_2)->throughput = _S1263;
    float _S1264 = diffusePDF(_S1261, n_i_dot_v_4, material_23, w_15);
    (&sample_2)->pdf = _S1264;
    return sample_2;
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_15, ToonProfile profile_3, Weights w_16, uint random_state_17)
{
    float3  _S1265 = make_float3 (1.0f);
    Random _S1266 = pcg(random_state_17);
    Random _S1267 = pcg(_S1266.state);
    float _S1268 = _S1266.value * profile_3.norm / 6.28318548202514648f;
    float _S1269 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1268)))), (1.0f))))));
    float _S1270 = (F32_acos((clamp_1(1.0f - _S1268, -1.0f, 1.0f))));
    float _S1271 = _slang_select(profile_3.glossy, _S1270,_S1269);
    float _S1272 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1273 = _S1271 < (profile_3.a);
    float _S1274 = _slang_select(_S1273, _S1271,_S1272);
    float t_23 = _S1274;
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
        float _S1275 = toonP(t_23, profile_3.a, profile_3.s);
        float _S1276 = _S1275 * (F32_sin((t_23)));
        float _S1277 = (F32_cos((t_23)));
        float _S1278 = _slang_select(profile_3.glossy, 1.0f,_S1277);
        float _S1279 = _S1276 * _S1278;
        float _S1280 = toonIntegral(t_23, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1281 = (_S1280 - _S1268) / _S1279;
        bool _S1282 = _S1279 > 0.0f;
        float _S1283 = _slang_select(_S1282, _S1281,0.0f);
        float _S1284 = clamp_1(t_23 - _S1283, 0.0f, profile_3.b);
        int k_1 = k_0 + int(1);
        t_23 = _S1284;
        k_0 = k_1;
    }
    float _S1285 = 6.28318548202514648f * _S1267.value;
    float _S1286 = (F32_sin((t_23)));
    float3  _S1287 = tangentToWorld(make_float3 (_S1286 * (F32_cos((_S1285))), (F32_cos((t_23))), _S1286 * (F32_sin((_S1285)))), profile_3.axis);
    float3  _S1288 = toonBSDF(_S1287, n_i_15, profile_3, w_16);
    bool _S1289 = (dot_0(n_i_15, _S1287)) < 0.0f;
    float _S1290 = toonPDF(_S1287, n_i_15, profile_3, w_16);
    return SampleBSDF_x24init_0(_S1287, _S1288, _S1267.state, _S1289, 6U, _S1290);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_3, float3  n_i_16, float alpha_8, AnisotropicFrame frame_6, BSDFMaterial material_24, Weights w_17, float pdf_h_3, float eta_i_7, float eta_o_7, uint random_state_18)
{
    float3  _S1291 = make_float3 (1.0f);
    SampleBSDF _S1292 = SampleBSDF_x24init_0(_S1291, _S1291, 0U, false, 0U, 0.0f);
    SampleBSDF sample_3 = _S1292;
    (&sample_3)->unit_direction = w_17.refracted;
    (&sample_3)->random_state = random_state_18;
    (&sample_3)->refracted = true;
    (&sample_3)->lobe = 1U;
    float3  _S1293 = refractBSDF((&sample_3)->unit_direction, n_i_16, alpha_8, frame_6, material_24, w_17);
    (&sample_3)->throughput = _S1293;
    float _S1294 = refractPDF(dot_0((&sample_3)->unit_direction, ggx_n_3), pdf_h_3, w_17, eta_i_7, eta_o_7);
    (&sample_3)->pdf = _S1294;
    return sample_3;
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_9, float3  ggx_n_4, float3  n_i_17, float alpha_9, AnisotropicFrame frame_7, Weights w_18, float pdf_h_4, uint random_state_19)
{
    float3  _S1295 = make_float3 (1.0f);
    SampleBSDF _S1296 = SampleBSDF_x24init_0(_S1295, _S1295, 0U, false, 0U, 0.0f);
    SampleBSDF sample_4 = _S1296;
    float3  _S1297 = reflect_0(in_dir_9, ggx_n_4);
    float3  _S1298 = ((((_S1297)) * make_float3(rnorm3df(((_S1297)).x, ((_S1297)).y, ((_S1297)).z))));
    (&sample_4)->unit_direction = _S1298;
    (&sample_4)->random_state = random_state_19;
    (&sample_4)->lobe = 2U;
    float3  _S1299 = reflectBSDF((&sample_4)->unit_direction, n_i_17, alpha_9, frame_7, w_18);
    (&sample_4)->throughput = _S1299;
    float _S1300 = reflectPDF(pdf_h_4, w_18);
    (&sample_4)->pdf = _S1300;
    return sample_4;
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_10, float3  n_11, BSDFMaterial material_25, float eta_i_8, float eta_o_8, uint random_init_0, float2  screen_space_0)
{
    uint random_state_20 = random_init_0;
    float3  _S1301 = negate_0(in_dir_10);
    float _S1302 = dot_0(n_11, _S1301);
    float _S1303 = sign_0(_S1302);
    float3  n_i_18 = n_11 * make_float3 (_S1303);
    float _S1304 = (F32_abs((_S1302)));
    float _S1305 = material_25.roughness;
    float _S1306 = _S1305 * _S1305;
    AnisotropicFrame _S1307 = anisotropicFrame(material_25, n_i_18);
    SheenProfile _S1308 = sheenProfile(_S1301, n_i_18, material_25);
    float3  _S1309 = sampleHalfVector(_S1301, n_i_18, _S1306, _S1307, &random_state_20);
    Weights _S1310 = lobeWeights(in_dir_10, _S1301, n_i_18, _S1309, _S1307, _S1308, material_25, eta_i_8, eta_o_8);
    Random _S1311 = pcg(random_state_20);
    random_state_20 = _S1311.state;
    bool _S1312 = (_S1311.value) < (_S1310.p_sheen_velvet);
    if(_S1312)
    {
        SampleBSDF _S1313 = sheenVelvetSample(_S1301, n_i_18, _S1304, material_25, _S1310, random_state_20);
        return _S1313;
    }
    float _S1314 = _S1311.value - _S1310.p_sheen_velvet;
    bool _S1315 = _S1314 < (_S1310.p_diffuse);
    if(_S1315)
    {
        SampleBSDF _S1316 = diffuseSample(_S1314, n_i_18, _S1304, material_25, _S1310, random_state_20);
        return _S1316;
    }
    bool _S1317 = _S1314 < (_S1310.p_diffuse + _S1310.p_toon);
    if(_S1317)
    {
        ToonProfile _S1318 = toonProfile(_S1301, n_i_18, material_25);
        SampleBSDF _S1319 = toonSample(n_i_18, _S1318, _S1310, random_state_20);
        return _S1319;
    }
    float _S1320 = vndfPDF(_S1301, _S1309, n_i_18, _S1304, _S1306, _S1307, _S1310.v_dot_h);
    bool _S1321 = (_S1314 - _S1310.p_toon) < (_S1310.p_diffuse + _S1310.p_refract);
    if(_S1321)
    {
        SampleBSDF _S1322 = refractSample(_S1309, n_i_18, _S1306, _S1307, material_25, _S1310, _S1320, eta_i_8, eta_o_8, random_state_20);
        return _S1322;
    }
    SampleBSDF _S1323 = reflectSample(in_dir_10, _S1309, n_i_18, _S1306, _S1307, _S1310, _S1320, random_state_20);
    return _S1323;
}

static __device__ bool boundsVolume_0(FKSurface * surface_12)
{
    return surface_12->encloses;
}

static __device__ Shift walk_0(Domain * dom_7, Reservoir * r_9, bool replay_2, float scale_4, Selection * sel_8)
{
    float spread_1;
    bool turned_1;
    bool is_inside_6;
    bool viewed_0;
    bool _S1324;
    bool _S1325;
    float density_3;
    float wavelength_10;
    float width_3;
    float sky_pdf_1;
    float threshold_0;
    uint b_7;
    uint layer_0;
    float3  throughput_3;
    float3  spectral_weight_1;
    TreeSample light_3;
    int _S1326;
    Shift ended_0;
    float density_4;
    float spread_2;
    float width_4;
    float sky_pdf_2;
    float spread_3;
    float width_5;
    uint b_8;
    float3  _S1327 = make_float3 (0.0f);
    Shift _S1328 = Shift_x24init_0(_S1327, 0.0f);
    uint _S1329 = r_9->path;
    uint _S1330 = extractBits_0(r_9->path, 0U, 5U);
    uint _S1331 = extractBits_0(_S1329, 5U, 5U);
    uint _S1332 = extractBits_0(_S1329, 10U, 2U);
    uint _S1333 = extractBits_0(_S1329, 12U, 3U);
    bool passes_0;
    if(replay_2)
    {
        bool _S1334 = _S1333 >= 3U;
        uint _S1335 = _slang_select(_S1334, 1U,0U);
        uint _S1336 = _S1330 + _S1335;
        uint _S1337 = (fcptMaxBounces());
        passes_0 = _S1336 > _S1337;
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        return _S1328;
    }
    uint _S1338 = _S1331 - 1U;
    bool _S1339 = _S1333 == 3U;
    uint _S1340 = _slang_select(_S1339, 1U,0U);
    uint _S1341 = _S1330 + _S1340;
    bool _S1342 = _S1332 == 0U;
    uint _S1343 = _slang_select(_S1342, _S1341,_S1338);
    FKHit _S1344 = (fcptReservoirHit((*r_9)));
    float3  _S1345 = dom_7->x0;
    float3  _S1346 = dom_7->x1 - dom_7->x0;
    float3  _S1347 = ((((_S1346)) * make_float3(rnorm3df(((_S1346)).x, ((_S1346)).y, ((_S1346)).z))));
    FKRay _S1348 = Ray_x24init_0(dom_7->x1, _S1347);
    FKRay ray_3 = _S1348;
    FKHit hit_4 = dom_7->hit;
    float3  scatter_in_0 = _S1327;
    float3  throughput_4 = make_float3 (1.0f);
    float3  weight_2 = throughput_4;
    float3  glowed_0 = _S1327;
    float3  extinction_in_0 = _S1327;
    float g_in_0 = 0.0f;
    uint filling_2 = 4294967295U;
    float _S1349 = dom_7->spread;
    float _S1350 = dom_7->width;
    float _S1351 = length_0(_S1346);
    NEEVertex _S1352 = NEEVertex_x24init_0(true, 0.0f, _S1327, _S1327, _S1327);
    NEEVertex nee_vertex_1 = _S1352;
    Vertex _S1353 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    Vertex prev_1 = _S1353;
    Reservoir _S1354 = (Reservoir{});
    Reservoir chain_1 = _S1354;
    uint _S1355 = r_9->seed;
    (&chain_1)->seed = r_9->seed;
    uint _S1356 = extractBits_0(_S1329, 24U, 8U);
    uint _S1357 = insertBits_0(0U, _S1356, 24U, 8U);
    (&chain_1)->path = _S1357;
    (&ray_3)->origin = _S1345;
    (&hit_4)->distance = _S1351;
    FKMedium _S1358 = (fcptCameraMedium(((&ray_3)->unit_direction), ((&hit_4)->distance), (&filling_2)));
    uint _S1359 = filling_2;
    bool _S1360 = (fcptVaryingUsed());
    uint _S1361 = _slang_select(_S1360, _S1359,4294967295U);
    filling_2 = _S1361;
    scatter_in_0 = _S1358.scatter;
    extinction_in_0 = _S1358.extinction;
    g_in_0 = _S1358.g;
    Reservoir _S1362 = chain_1;
    uint _S1363 = filling_2;
    for(;;)
    {
        bool _S1364 = (fcptVaryingUsed());
        if(_S1364)
        {
            passes_0 = _S1363 != 4294967295U;
        }
        else
        {
            passes_0 = false;
        }
        if(passes_0)
        {
            float _S1365 = (fcptMajorant((_S1363)));
            spread_1 = _S1365;
        }
        else
        {
            spread_1 = (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f;
        }
        if(replay_2)
        {
            turned_1 = 4294967295U == _S1343;
        }
        else
        {
            turned_1 = false;
        }
        if(turned_1)
        {
            turned_1 = _S1332 == 1U;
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
            ended_0 = _S1328;
            sky_pdf_1 = 0.0f;
            spread_1 = _S1349;
            width_3 = _S1350;
            density_3 = 1.0f;
            throughput_3 = throughput_4;
            b_7 = 4294967295U;
            passes_0 = true;
            break;
        }
        bool _S1366 = (&prev_1)->rough;
        if(_S1366)
        {
            turned_1 = !(spread_1 > 0.0f);
        }
        else
        {
            turned_1 = false;
        }
        (&prev_1)->rough = turned_1;
        uint _S1367 = stream(_S1355, 384U);
        uint tracking_0 = _S1367;
        weight_2 = throughput_4;
        glowed_0 = _S1327;
        b_7 = 4294967295U;
        throughput_3 = throughput_4;
        density_3 = 1.0f;
        wavelength_10 = _S1349;
        width_3 = _S1350;
        sky_pdf_1 = 0.0f;
        for(;;)
        {
            if(((&hit_4)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S1326 = int(1);
                break;
            }
            uint _S1368 = b_7 + 320U;
            bool _S1369 = b_7 == 4294967295U;
            uint _S1370 = _slang_select(_S1369, 384U,_S1368);
            uint _S1371 = stream(_S1355, _S1370);
            Random _S1372 = pcg(_S1371);
            float _S1373 = - (F32_log((1.0f - _S1372.value))) / spread_1;
            if(passes_0)
            {
                float3  _S1374 = (&ray_3)->origin;
                float3  _S1375 = (&ray_3)->unit_direction;
                float _S1376 = (&hit_4)->distance;
                uint _S1377 = _slang_select(_S1369, 0U,b_7);
                uint _S1378 = (&prev_1)->lobe;
                uint _S1379 = _slang_select(_S1369, 3U,_S1378);
                float _S1380 = (fcptTrackMedium((_S1363), (_S1374), (_S1375), (_S1376), (&tracking_0), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1377), (_S1379), (_S1369)));
                threshold_0 = _S1380;
            }
            else
            {
                threshold_0 = _S1373;
            }
            bool _S1381 = !(threshold_0 < ((&hit_4)->distance));
            if(_S1381)
            {
                _S1326 = int(1);
                break;
            }
            if(passes_0)
            {
                turned_1 = !replay_2;
            }
            else
            {
                turned_1 = false;
            }
            if(turned_1)
            {
                float3  _S1382 = pathColor(throughput_3 * glowed_0, throughput_4, 0.0f);
                float3  _S1383 = _S1382 / make_float3 (density_3);
                float3  _S1384 = sel_8->glow + _S1383;
                sel_8->glow = _S1384;
            }
            else
            {
            }
            glowed_0 = _S1327;
            uint b_9 = b_7 + 1U;
            float3  _S1385 = (&ray_3)->origin + make_float3 (threshold_0) * (&ray_3)->unit_direction;
            (&ray_3)->origin = _S1385;
            float3  _S1386 = flightWeight_0(scatter_in_0, extinction_in_0, spread_1, threshold_0, true);
            float3  _S1387 = weight_2;
            float _S1388 = upsample(weight_2, 0.0f);
            float3  _S1389 = make_float3 (_S1388);
            float3  _S1390 = _slang_select(false, _S1389,_S1387);
            float3  _S1391 = _slang_select(passes_0, _S1390,_S1386);
            float3  throughput_5 = throughput_3 * _S1391;
            uint _S1392 = stream(_S1355, b_9 + 320U);
            tracking_0 = _S1392;
            weight_2 = throughput_4;
            float width_6 = width_3 + wavelength_10 * threshold_0;
            float _S1393 = wavelength_10 + 3.14159274101257324f;
            bool _S1394 = !replay_2;
            if(_S1394)
            {
                is_inside_6 = true;
            }
            else
            {
                bool _S1395 = b_9 == _S1343;
                if(_S1395)
                {
                    is_inside_6 = !passes_0;
                }
                else
                {
                    is_inside_6 = false;
                }
            }
            TreeSample _S1396 = TreeSample_x24init_0(_S1327, _S1327, 0.0f, 0U);
            if(is_inside_6)
            {
                float3  _S1397 = (&ray_3)->origin;
                float3  _S1398 = (&ray_3)->unit_direction;
                float3  _S1399 = (&ray_3)->unit_direction;
                uint _S1400 = stream(_S1355, b_9 + 64U);
                float3  _S1401 = extinction_in_0;
                float3  _S1402 = extinction_in_0;
                uint2  _S1403 = make_uint2 (_S1363);
                float3  _S1404 = (&ray_3)->unit_direction;
                uint _S1405 = arrivalLobe_0(b_9, (&prev_1)->lobe);
                FKHit _S1406 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1407 = _S1406;
                ShadowContext _S1408 = ShadowContext_x24init_0(_S1401, _S1402, _S1403, _S1404, b_9, _S1405, false, threshold_0, width_6, &_S1407, false);
                ShadowContext _S1409 = _S1408;
                TreeSample _S1410 = sampleLightTree_0(_S1397, _S1398, _S1399, 0.0f, true, _S1400, &_S1409);
                light_3 = _S1410;
            }
            else
            {
                light_3 = _S1396;
            }
            float _S1411 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, light_3.dir));
            uint _S1412 = (fcptMaxBounces());
            bool _S1413 = b_9 < _S1412;
            if(_S1413)
            {
                viewed_0 = (light_3.density) > 0.0f;
            }
            else
            {
                viewed_0 = false;
            }
            float _S1414 = _slang_select(viewed_0, _S1411,0.0f);
            float3  _S1415 = throughput_5 * light_3.radiance;
            float _S1416 = powerHeuristic(light_3.density, _S1414);
            float3  _S1417 = pathColor(_S1415 * make_float3 (_S1411 * _S1416), throughput_4, 0.0f);
            float3  _S1418 = _slang_select(is_inside_6, _S1417,_S1327);
            if(replay_2)
            {
                _S1324 = b_9 == _S1343;
            }
            else
            {
                _S1324 = false;
            }
            if(_S1324)
            {
                bool _S1419 = _S1332 == 2U;
                if(_S1419)
                {
                    float _S1420 = resamplingTarget(_S1418);
                    passes_0 = _S1420 > 0.0f;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    Shift _S1421 = Shift_x24init_0(_S1418, 1.0f);
                    _S1326 = int(0);
                    ended_0 = _S1421;
                    spread_1 = _S1393;
                    threshold_0 = width_6;
                    spectral_weight_1 = throughput_5;
                    layer_0 = b_9;
                    break;
                }
                _S1326 = int(0);
                ended_0 = _S1328;
                spread_1 = _S1393;
                threshold_0 = width_6;
                spectral_weight_1 = throughput_5;
                layer_0 = b_9;
                break;
            }
            if(_S1394)
            {
                Reservoir candidate_4 = _S1362;
                uint _S1422 = extractBits_0(_S1362.path, 24U, 8U);
                uint _S1423 = insertBits_0(0U, _S1422, 24U, 8U);
                uint _S1424 = extractBits_0(_S1362.path, 10U, 2U);
                bool _S1425 = _S1424 == 1U;
                if(_S1425)
                {
                    float3  _S1426 = safeDivide(_S1418, _S1327);
                    (&candidate_4)->radiance = _S1426;
                }
                else
                {
                    uint _S1427 = insertBits_0(_S1423, b_9 + 1U, 5U, 5U);
                    uint _S1428 = insertBits_0(_S1427, 2U, 10U, 2U);
                    (&candidate_4)->path = _S1428;
                }
                Reservoir _S1429 = withEnd(candidate_4, 0U, b_9, _S1418);
                offer(sel_8, _S1429, _S1418 * make_float3 (scale_4) / make_float3 (density_3));
                float _S1430 = survivalProbability(abs_0(throughput_5), density_3);
                uint _S1431 = stream(_S1355, b_9 + 128U);
                Random _S1432 = pcg(_S1431);
                bool _S1433 = _S1430 < (_S1432.value);
                if(_S1433)
                {
                    _S1325 = true;
                }
                else
                {
                    uint _S1434 = (fcptMaxBounces());
                    _S1325 = b_9 >= _S1434;
                }
                if(_S1325)
                {
                    _S1326 = int(0);
                    ended_0 = _S1328;
                    spread_1 = _S1393;
                    threshold_0 = width_6;
                    spectral_weight_1 = throughput_5;
                    layer_0 = b_9;
                    break;
                }
                float _S1435 = density_3 * _S1430;
                density_3 = _S1435;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S1436 = stream(_S1355, b_9);
            float3  _S1437 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S1436, &phase_pdf_0);
            (&ray_3)->unit_direction = _S1437;
            NEEVertex _S1438 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_3)->origin, _S1327, (&ray_3)->origin);
            nee_vertex_1 = _S1438;
            Vertex _S1439 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_1 = _S1439;
            float _S1440 = (&prev_1)->pdf;
            FKRay _S1441 = ray_3;
            FKHit _S1442 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S1443 = (fcptTraverseInstanceBVH((_S1441), (true), (4.294967296e+09f), (false), (_S1442), (false)));
            hit_4 = _S1443;
            b_7 = b_9;
            throughput_3 = throughput_5;
            wavelength_10 = _S1393;
            width_3 = width_6;
            sky_pdf_1 = _S1440;
        }
        if(_S1326 != int(1))
        {
            width_3 = threshold_0;
            throughput_3 = spectral_weight_1;
            b_7 = layer_0;
            passes_0 = true;
            break;
        }
        ended_0 = _S1328;
        spread_1 = wavelength_10;
        passes_0 = false;
        break;
    }
    if(passes_0)
    {
        return ended_0;
    }
    bool _S1444 = b_7 == 4294967295U;
    bool _S1445 = ((&hit_4)->instance_index) == 4294967295U;
    if(_S1445)
    {
        Reservoir _S1446 = chain_1;
        FKRay _S1447 = ray_3;
        Vertex _S1448 = prev_1;
        NEEVertex _S1449 = nee_vertex_1;
        Shift _S1450 = escape_0(r_9, replay_2, _S1343, _S1332, _S1330, _S1333, scale_4, _S1357, &_S1446, _S1327, b_7, &_S1447, throughput_3, density_3, &_S1448, &_S1449, sky_pdf_1, throughput_4, 0.0f, sel_8);
        return _S1450;
    }
    float3  _S1451 = (&ray_3)->origin + make_float3 ((&hit_4)->distance) * (&ray_3)->unit_direction;
    (&ray_3)->origin = _S1451;
    bool _S1452 = (fcptVaryingUsed());
    if(_S1452)
    {
        passes_0 = filling_2 != 4294967295U;
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        bool _S1453 = !replay_2;
        if(_S1453)
        {
            float3  _S1454 = pathColor(throughput_3 * glowed_0, throughput_4, 0.0f);
            float3  _S1455 = _S1454 / make_float3 (density_3);
            float3  _S1456 = sel_8->glow + _S1455;
            sel_8->glow = _S1456;
        }
        float3  _S1457 = throughput_3 * weight_2;
        throughput_3 = _S1457;
    }
    else
    {
        float3  _S1458 = flightWeight_0(scatter_in_0, extinction_in_0, (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f, (&hit_4)->distance, false);
        float3  _S1459 = throughput_3 * _S1458;
        throughput_3 = _S1459;
    }
    float _S1460 = width_3 + spread_1 * (&hit_4)->distance;
    uint _S1461 = b_7 + 1U;
    b_7 = _S1461;
    layer_0 = 0U;
    width_3 = _S1460;
    passes_0 = false;
    wavelength_10 = 0.0f;
    threshold_0 = 0.0f;
    turned_1 = false;
    is_inside_6 = false;
    spectral_weight_1 = throughput_4;
    float3  chain_throughput_1 = _S1327;
    float3  reconnection_0 = _S1327;
    viewed_0 = _S1444;
    for(;;)
    {
        bool _S1462 = ((&hit_4)->is_point_light) == 1U;
        if(replay_2)
        {
            _S1324 = _S1332 == 1U;
        }
        else
        {
            _S1324 = false;
        }
        if(_S1324)
        {
            _S1325 = b_7 == _S1331;
        }
        else
        {
            _S1325 = false;
        }
        bool _S1463;
        if(_S1325)
        {
            bool _S1464 = ((&hit_4)->instance_index) != (_S1344.instance_index);
            if(_S1464)
            {
                _S1463 = true;
            }
            else
            {
                _S1463 = ((&hit_4)->triangle_index) != (_S1344.triangle_index);
            }
        }
        else
        {
            _S1463 = false;
        }
        if(_S1463)
        {
            return _S1328;
        }
        FKMedium _S1465 = Medium_x24init_0(_S1327, _S1327, 0.0f);
        BSDFMaterial _S1466 = Material_x24init_0(_S1327, _S1327, 0.0f, 0.0f, 0.0f, 0.0f, _S1327, throughput_4, 1.0f, _S1327, _S1327, 0.5f, 0.0f, 0.0f, _S1327, 0.0f, _S1327, 0.0f);
        FKMedium _S1467 = _S1465;
        FKSurface _S1468 = Surface_x24init_0(_S1327, _S1327, 0.0f, &_S1466, false, 0U, 1.0f, false, &_S1467, 4294967295U, _S1327);
        bool _S1469 = !_S1462;
        bool scatter_2;
        bool is_inside_7;
        float geometry_density_0;
        float3  throughput_6;
        float3  front_n_0;
        FKSurface surface_13;
        if(_S1469)
        {
            uint _S1470 = stream(_S1355, b_7);
            uint _S1471 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            FKSurface _S1472 = (fcptSurfaceAtPath((hit_4), ((&ray_3)->origin), (_S1470), (width_3), (layer_0), (b_7), (_S1471), ((&ray_3)->unit_direction)));
            bool _S1473 = !passes_0;
            FKSurface _S1474 = _S1472;
            FKSurface _S1475 = emitting_0(&_S1474, _S1473);
            uint _S1476 = stream(_S1355, b_7 + 256U);
            Random _S1477 = pcg(_S1476);
            FKSurface _S1478 = _S1475;
            FKSurface _S1479 = uncovered_0(&_S1478, _S1477.value);
            float _S1480 = facingSign(_S1479.material.transmission, _S1479.geometry_n, (&ray_3)->unit_direction);
            bool _S1481 = _S1480 < 0.0f;
            bool _S1482 = (_S1479.material.transmission) > 0.0f;
            if(_S1482)
            {
                bool _S1483 = arrivesBehind_0((&ray_3)->unit_direction, _S1479.geometry_n);
                scatter_2 = _S1483;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1484 = _S1479;
            FKSurface _S1485 = facingRay_0(&_S1484, (&ray_3)->unit_direction);
            if(passes_0)
            {
                bool _S1486 = arrivesBehind_0((&ray_3)->unit_direction, _S1485.geometry_n);
                is_inside_7 = _S1486;
            }
            else
            {
                is_inside_7 = scatter_2;
            }
            if(is_inside_7)
            {
                float _S1487 = (&hit_4)->distance;
                float _S1488 = upsample(_S1485.material.absorption, wavelength_10);
                float3  _S1489 = make_float3 (_S1488);
                bool _S1490 = wavelength_10 > 0.0f;
                float3  _S1491 = _slang_select(_S1490, _S1489,_S1485.material.absorption);
                float3  _S1492 = beerLambert(_S1487, _S1491);
                float3  _S1493 = throughput_3 * _S1492;
                throughput_6 = _S1493;
            }
            else
            {
                throughput_6 = throughput_3;
            }
            bool _S1494 = !_S1485.skip;
            float geometry_density_1 = (F32_abs((dot_0(_S1485.geometry_n, (&ray_3)->unit_direction)))) / ((&hit_4)->distance * (&hit_4)->distance);
            bool _S1495 = b_7 == _S1461;
            if(_S1495)
            {
                float _S1496 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1496;
            }
            else
            {
                geometry_density_0 = threshold_0;
            }
            float _S1497 = geometry_density_0;
            scatter_2 = _S1494;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S1497;
            surface_13 = _S1485;
            front_n_0 = _S1479.smooth_n;
            turned_1 = _S1481;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            surface_13 = _S1468;
            throughput_6 = throughput_3;
            front_n_0 = _S1327;
            is_inside_7 = is_inside_6;
        }
        bool _S1498;
        if(scatter_2)
        {
            _S1498 = (&prev_1)->rough;
        }
        else
        {
            _S1498 = false;
        }
        bool _S1499;
        if(_S1498)
        {
            _S1499 = ((&prev_1)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S1499 = false;
        }
        FKSurface _S1500 = surface_13;
        float _S1501 = dot_0(surface_13.smooth_n, - (&ray_3)->unit_direction);
        bool _S1502 = (fcptDispersionUsed());
        bool _S1503;
        if(_S1502)
        {
            _S1503 = wavelength_10 == 0.0f;
        }
        else
        {
            _S1503 = false;
        }
        bool _S1504;
        if(_S1503)
        {
            _S1504 = scatter_2;
        }
        else
        {
            _S1504 = false;
        }
        bool _S1505;
        if(_S1504)
        {
            bool _S1506 = dispersive(surface_13.material);
            _S1505 = _S1506;
        }
        else
        {
            _S1505 = false;
        }
        float3  throughput_7;
        if(_S1505)
        {
            uint _S1507 = stream(_S1355, 512U);
            Random _S1508 = pcg(_S1507);
            uint _S1509 = extractBits_0(_S1329, 25U, 7U);
            float _S1510 = (float(_S1509) + _S1508.value) / 128.0f;
            uint _S1511 = extractBits_0(_S1329, 24U, 1U);
            bool _S1512 = _S1511 == 1U;
            float _S1513 = _slang_select(_S1512, _S1510,_S1508.value);
            float2  _S1514 = sampleWavelength(_S1513);
            float wavelength_11 = _S1514.x;
            float3  _S1515 = wavelengthWeights(wavelength_11);
            float3  _S1516 = _S1515 / make_float3 (_S1514.y);
            float _S1517 = upsample(throughput_6, wavelength_11);
            float3  _S1518 = make_float3 (_S1517);
            float _S1519 = upsample(scatter_in_0, wavelength_11);
            float3  _S1520 = make_float3 (_S1519);
            scatter_in_0 = _S1520;
            float _S1521 = upsample(extinction_in_0, wavelength_11);
            float3  _S1522 = make_float3 (_S1521);
            extinction_in_0 = _S1522;
            wavelength_10 = wavelength_11;
            throughput_7 = _S1518;
            spectral_weight_1 = _S1516;
        }
        else
        {
            throughput_7 = throughput_6;
        }
        BSDFMaterial _S1523 = pathMaterial(surface_13.material, wavelength_10);
        float2  _S1524 = wavelengthEta(_S1523, _S1501, wavelength_10);
        bool _S1525;
        if(scatter_2)
        {
            uint _S1526 = (fcptMaxBounces());
            bool _S1527 = b_7 >= _S1526;
            if(_S1527)
            {
                _S1525 = true;
            }
            else
            {
                bool _S1528 = neeDecision(_S1523, _S1501, _S1524.x, _S1524.y);
                _S1525 = _S1528;
            }
        }
        else
        {
            _S1525 = false;
        }
        bool _S1529;
        if(passes_0)
        {
            _S1529 = true;
        }
        else
        {
            _S1529 = layer_0 != 0U;
        }
        bool nee_0;
        if(_S1529)
        {
            nee_0 = false;
        }
        else
        {
            nee_0 = _S1525;
        }
        bool _S1530 = (fcptHairUsed());
        bool _S1531;
        if(_S1530)
        {
            float3  _S1532 = surface_13.hair;
            _S1531 = (dot_0(_S1532, _S1532)) > 0.0f;
        }
        else
        {
            _S1531 = false;
        }
        bool _S1533;
        if(_S1531)
        {
            _S1533 = true;
        }
        else
        {
            BSDFMaterial _S1534 = _S1523;
            bool _S1535 = isTranslucent_0(&_S1534);
            _S1533 = _S1535;
        }
        bool _S1536;
        if(_S1533)
        {
            _S1536 = true;
        }
        else
        {
            bool _S1537 = (_S1523.transmission) > 0.0f;
            if(_S1537)
            {
                uint _S1538 = (fcptLayers((hit_4)));
                _S1536 = _S1538 == 1U;
            }
            else
            {
                _S1536 = false;
            }
        }
        float3  _S1539 = emitted_0(_S1523.emissive, (&ray_3)->unit_direction, front_n_0);
        float3  emission_0;
        if(_S1462)
        {
            float3  _S1540 = (fcptCalculatePointLightContrib(((&hit_4)->instance_index)));
            emission_0 = _S1540;
        }
        else
        {
            emission_0 = _S1539;
        }
        bool _S1541 = !replay_2;
        bool _S1542;
        if(_S1541)
        {
            _S1542 = true;
        }
        else
        {
            _S1542 = b_7 >= _S1343;
        }
        bool _S1543;
        if(_S1542)
        {
            float _S1544 = rgb_to_greyscale(emission_0);
            _S1543 = _S1544 > 0.0f;
        }
        else
        {
            _S1543 = false;
        }
        float3  emission_1;
        if(_S1543)
        {
            NEEVertex _S1545 = nee_vertex_1;
            FKHit _S1546 = hit_4;
            float _S1547 = emissionWeight_0(&_S1545, &_S1546, (&ray_3)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1547);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1548;
        if(replay_2)
        {
            _S1548 = _S1332 == 1U;
        }
        else
        {
            _S1548 = false;
        }
        bool _S1549;
        if(_S1548)
        {
            _S1549 = b_7 > _S1331;
        }
        else
        {
            _S1549 = false;
        }
        bool _S1550;
        if(_S1549)
        {
            _S1550 = b_7 == _S1330;
        }
        else
        {
            _S1550 = false;
        }
        bool _S1551;
        if(_S1550)
        {
            bool _S1552 = _S1333 == 1U;
            if(_S1552)
            {
                _S1551 = true;
            }
            else
            {
                _S1551 = _S1333 == 2U;
            }
        }
        else
        {
            _S1551 = false;
        }
        if(_S1551)
        {
            bool _S1553 = _S1462 != (_S1333 == 2U);
            if(_S1553)
            {
                return _S1328;
            }
            float3  _S1554 = pathColor(throughput_7 * emission_1, spectral_weight_1, wavelength_10);
            return Shift_x24init_0(_S1554 / make_float3 (r_9->jac), density_3 / r_9->jac);
        }
        uint _S1555 = extractBits_0((&chain_1)->path, 10U, 2U);
        bool _S1556 = _S1555 == 1U;
        Reservoir here_0 = chain_1;
        uint _S1557 = insertBits_0(_S1357, b_7, 5U, 5U);
        uint _S1558 = insertBits_0(_S1557, 1U, 10U, 2U);
        uint _S1559 = insertBits_0(_S1558, (&prev_1)->lobe, 15U, 3U);
        bool _S1560 = (&prev_1)->inside;
        uint _S1561 = _slang_select(_S1560, 1U,0U);
        uint _S1562 = insertBits_0(_S1559, _S1561, 22U, 1U);
        (&here_0)->path = _S1562;
        uint _S1563 = (&here_0)->path;
        bool _S1564 = wavelength_10 > 0.0f;
        uint _S1565 = _slang_select(_S1564, 1U,0U);
        uint _S1566 = insertBits_0(_S1563, _S1565, 23U, 1U);
        (&here_0)->path = _S1566;
        float _S1567 = (&prev_1)->pdf * geometry_density_0;
        (&here_0)->jac = _S1567;
        fcptWithReservoirHit((&here_0), (&hit_4));
        bool _S1568;
        if(replay_2)
        {
            _S1568 = _S1332 == 1U;
        }
        else
        {
            _S1568 = false;
        }
        bool _S1569;
        if(_S1568)
        {
            _S1569 = b_7 == _S1331;
        }
        else
        {
            _S1569 = false;
        }
        bool _S1570 = b_7 == _S1343;
        bool _S1571;
        if(_S1570)
        {
            bool _S1572 = !scatter_2;
            if(_S1572)
            {
                _S1571 = true;
            }
            else
            {
                bool _S1573 = _S1332 != 1U;
                if(_S1573)
                {
                    _S1571 = _S1332 != 3U;
                }
                else
                {
                    _S1571 = false;
                }
            }
        }
        else
        {
            _S1571 = false;
        }
        bool _S1574;
        if(_S1571)
        {
            _S1574 = _S1332 == 2U;
        }
        else
        {
            _S1574 = false;
        }
        bool _S1575;
        if(_S1574)
        {
            _S1575 = !_S1499;
        }
        else
        {
            _S1575 = false;
        }
        bool _S1576;
        if(_S1575)
        {
            _S1576 = _S1333 != 4U;
        }
        else
        {
            _S1576 = false;
        }
        bool _S1577 = _S1331 == _S1330;
        bool _S1578;
        if(_S1577)
        {
            _S1578 = _S1333 == 0U;
        }
        else
        {
            _S1578 = false;
        }
        bool _S1579;
        if(_S1578)
        {
            _S1579 = ((&hit_4)->instance_index) == (_S1344.instance_index);
        }
        else
        {
            _S1579 = false;
        }
        bool _S1580;
        if(_S1579)
        {
            _S1580 = ((&hit_4)->triangle_index) == (_S1344.triangle_index);
        }
        else
        {
            _S1580 = false;
        }
        bool _S1581;
        if(_S1580)
        {
            _S1581 = _S1499;
        }
        else
        {
            _S1581 = false;
        }
        bool _S1582 = _slang_select(_S1569, _S1581,_S1576);
        bool _S1583;
        if(nee_0)
        {
            _S1583 = _slang_select(replay_2, _S1582,scatter_2);
        }
        else
        {
            _S1583 = false;
        }
        TreeSample _S1584 = TreeSample_x24init_0(_S1327, _S1327, 0.0f, 0U);
        uint2  _S1585 = make_uint2 (0U);
        float2  _S1586 = make_float2 (0.0f);
        FKHit _S1587 = Hit_x24init_0(_S1586, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1588 = _S1587;
        ShadowContext _S1589 = ShadowContext_x24init_0(_S1327, _S1327, _S1585, _S1327, 0U, 0U, false, 0.0f, 0.0f, &_S1588, false);
        bool _S1590;
        if(nee_0)
        {
            _S1590 = _S1542;
        }
        else
        {
            _S1590 = false;
        }
        ShadowContext context_5;
        if(_S1590)
        {
            uint _S1591 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            FKMedium _S1592 = (fcptOutsideMedium((hit_4)));
            FKSurface _S1593 = surface_13;
            FKHit _S1594 = hit_4;
            FKMedium _S1595 = _S1592;
            ShadowContext _S1596 = shadowContext_0(&_S1593, turned_1, extinction_in_0, filling_2, (&ray_3)->unit_direction, b_7, _S1591, (&hit_4)->distance, width_3, &_S1594, _S1531, &_S1595);
            context_5 = _S1596;
        }
        else
        {
            context_5 = _S1589;
        }
        float3  throughput_8;
        float3  lit_0;
        if(_S1583)
        {
            float3  _S1597 = (&ray_3)->origin;
            if(_S1531)
            {
                throughput_8 = _S1327;
            }
            else
            {
                throughput_8 = _S1500.smooth_n;
            }
            FKSurface _S1598 = surface_13;
            uint _S1599 = stream(_S1355, b_7 + 64U);
            ShadowContext _S1600 = context_5;
            TreeSample _S1601 = sampleLightTree_0(_S1597, throughput_8, surface_13.geometry_n, surface_13.geometry_offset, _S1536, _S1599, &_S1600);
            bool _S1602 = any_1((_S1601.radiance) != _S1327);
            if(_S1602)
            {
                if(_S1531)
                {
                    uint _S1603 = (fcptMaxBounces());
                    bool _S1604 = b_7 < _S1603;
                    FKSurface _S1605 = surface_13;
                    TreeSample _S1606 = _S1601;
                    float3  _S1607 = hairLight_0(&_S1605, (&ray_3)->unit_direction, &_S1606, _S1604);
                    lit_0 = _S1607;
                }
                else
                {
                    float _S1608 = _S1524.x;
                    float _S1609 = _S1524.y;
                    uint _S1610 = (fcptMaxBounces());
                    bool _S1611 = b_7 < _S1610;
                    TreeSample _S1612 = _S1601;
                    BSDFMaterial _S1613 = _S1523;
                    float3  _S1614 = lightBSDF_0((&ray_3)->unit_direction, &_S1612, _S1500.smooth_n, _S1598.geometry_n, &_S1613, _S1608, _S1609, _S1611, surface_13.random_state);
                    lit_0 = _S1614;
                }
            }
            else
            {
                lit_0 = _S1327;
            }
            light_3 = _S1601;
        }
        else
        {
            light_3 = _S1584;
            lit_0 = _S1327;
        }
        bool viewed_1;
        bool refracted_4;
        bool wrong_side_0;
        bool _S1615;
        bool _S1616;
        float density_5;
        if(_S1569)
        {
            bool _S1617 = !_S1499;
            if(_S1617)
            {
                return _S1328;
            }
            uint _S1618 = extractBits_0(_S1329, 23U, 1U);
            bool _S1619 = _S1564 != (_S1618 == 1U);
            if(_S1619)
            {
                return _S1328;
            }
            float3  throughput_9 = throughput_7 * make_float3 (geometry_density_0);
            float density_6 = density_3 * geometry_density_0;
            if(_S1577)
            {
                viewed_1 = _S1333 == 1U;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                float3  _S1620 = pathColor(throughput_9 * emission_1, spectral_weight_1, wavelength_10);
                return Shift_x24init_0(_S1620 / make_float3 (r_9->jac), density_6 / r_9->jac);
            }
            if(_S1577)
            {
                refracted_4 = _S1333 == 0U;
            }
            else
            {
                refracted_4 = false;
            }
            if(refracted_4)
            {
                bool _S1621 = !nee_0;
                if(_S1621)
                {
                    passes_0 = true;
                }
                else
                {
                    float _S1622 = rgb_to_greyscale(light_3.radiance);
                    passes_0 = !(_S1622 > 0.0f);
                }
                if(passes_0)
                {
                    return _S1328;
                }
                float3  _S1623 = pathColor(throughput_9 * lit_0, spectral_weight_1, wavelength_10);
                return Shift_x24init_0(_S1623 / make_float3 (r_9->jac), density_6 / r_9->jac);
            }
            if(_S1577)
            {
                wrong_side_0 = _S1333 == 4U;
            }
            else
            {
                wrong_side_0 = false;
            }
            if(wrong_side_0)
            {
                bool _S1624 = !nee_0;
                if(_S1624)
                {
                    return _S1328;
                }
                bool _S1625 = (fcptWorldReadsPath());
                if(_S1625)
                {
                    float _S1626 = environmentPdf_0(r_9->dir);
                    uint _S1627 = b_7 + 1U;
                    FKSurface _S1628 = surface_13;
                    float3  _S1629 = skyColor_0((&ray_3)->unit_direction, r_9->dir, &_S1628, wavelength_10, _S1524, is_inside_7, _S1626, surface_13.random_state, _S1627);
                    float3  _S1630 = pathColor(throughput_9 * (_S1629 * r_9->radiance), spectral_weight_1, wavelength_10);
                    return Shift_x24init_0(_S1630 / make_float3 (r_9->jac), density_6 / r_9->jac);
                }
                float _S1631 = environmentPdf_0(r_9->dir);
                float3  _S1632 = skyBSDF((&ray_3)->unit_direction, r_9->dir, surface_13, _S1523, _S1524, is_inside_7, _S1631, surface_13.random_state);
                float3  _S1633 = pathColor(throughput_9 * _S1632 * r_9->radiance, spectral_weight_1, wavelength_10);
                return Shift_x24init_0(_S1633 / make_float3 (r_9->jac), density_6 / r_9->jac);
            }
            uint _S1634 = extractBits_0(_S1329, 21U, 1U);
            bool _S1635 = nee_0 != (_S1634 == 1U);
            if(_S1635)
            {
                return _S1328;
            }
            throughput_8 = throughput_9;
            density_5 = density_6;
        }
        else
        {
            if(replay_2)
            {
                viewed_1 = _S1570;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                bool _S1636 = !scatter_2;
                if(_S1636)
                {
                    refracted_4 = true;
                }
                else
                {
                    bool _S1637 = _S1332 != 1U;
                    if(_S1637)
                    {
                        refracted_4 = _S1332 != 3U;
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
                bool _S1638 = _S1332 == 2U;
                if(_S1638)
                {
                    passes_0 = nee_0;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1499;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1333 == 4U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    if(_S1531)
                    {
                        return _S1328;
                    }
                    uint _S1639 = stream(_S1355, b_7 + 448U);
                    FKRay _S1640 = ray_3;
                    FKSurface _S1641 = surface_13;
                    ShadowContext _S1642 = context_5;
                    SkySample _S1643 = sampleSky_0(&_S1640, &_S1641, wavelength_10, _S1524, is_inside_7, _S1639, surface_13.random_state, &_S1642);
                    float3  _S1644 = pathColor(throughput_7 * _S1643.color, spectral_weight_1, wavelength_10);
                    return Shift_x24init_0(_S1644, 1.0f);
                }
                if(_S1638)
                {
                    passes_0 = nee_0;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1499;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float _S1645 = rgb_to_greyscale(light_3.radiance);
                    bool _S1646 = !(_S1645 > 0.0f);
                    if(_S1646)
                    {
                        return _S1328;
                    }
                    float3  _S1647 = pathColor(throughput_7 * lit_0, spectral_weight_1, wavelength_10);
                    return Shift_x24init_0(_S1647, 1.0f);
                }
                if(_S1342)
                {
                    passes_0 = _S1333 == 2U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1462;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float3  _S1648 = pathColor(throughput_7 * emission_1, spectral_weight_1, wavelength_10);
                    return Shift_x24init_0(_S1648, 1.0f);
                }
                if(_S1342)
                {
                    passes_0 = _S1333 == 1U;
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
                    passes_0 = !_S1499;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float3  _S1649 = pathColor(throughput_7 * emission_1, spectral_weight_1, wavelength_10);
                    return Shift_x24init_0(_S1649, 1.0f);
                }
                return _S1328;
            }
            else
            {
                if(_S1541)
                {
                    wrong_side_0 = scatter_2;
                }
                else
                {
                    wrong_side_0 = false;
                }
                if(wrong_side_0)
                {
                    bool _S1650 = b_7 > 0U;
                    if(_S1650)
                    {
                        Reservoir candidate_5 = chain_1;
                        if(_S1556)
                        {
                            float3  _S1651 = safeDivide(throughput_7 * emission_1, chain_throughput_1);
                            (&candidate_5)->radiance = _S1651;
                        }
                        else
                        {
                            if(_S1499)
                            {
                                candidate_5 = here_0;
                            }
                        }
                        float3  _S1652 = pathColor(throughput_7 * emission_1, spectral_weight_1, wavelength_10);
                        Reservoir _S1653 = withEnd(candidate_5, 1U, b_7, _S1652);
                        offer(sel_8, _S1653, _S1652 * make_float3 (scale_4) / make_float3 (density_3));
                    }
                    else
                    {
                        float3  _S1654 = pathColor(throughput_7 * emission_1, spectral_weight_1, wavelength_10);
                        float3  _S1655 = sel_8->glow + _S1654;
                        sel_8->glow = _S1655;
                    }
                    if(nee_0)
                    {
                        float3  _S1656 = pathColor(throughput_7 * lit_0, spectral_weight_1, wavelength_10);
                        Reservoir candidate_6 = chain_1;
                        if(_S1556)
                        {
                            float3  _S1657 = safeDivide(_S1656, chain_throughput_1);
                            (&candidate_6)->radiance = _S1657;
                        }
                        else
                        {
                            if(_S1499)
                            {
                                candidate_6 = here_0;
                                uint _S1658 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S1658;
                                (&candidate_6)->dir = light_3.dir;
                                (&candidate_6)->radiance = light_3.radiance;
                            }
                            else
                            {
                                uint _S1659 = insertBits_0(_S1357, b_7 + 1U, 5U, 5U);
                                uint _S1660 = insertBits_0(_S1659, 2U, 10U, 2U);
                                (&candidate_6)->path = _S1660;
                            }
                        }
                        Reservoir _S1661 = withEnd(candidate_6, 0U, b_7, _S1656);
                        offer(sel_8, _S1661, _S1656 * make_float3 (scale_4) / make_float3 (density_3));
                    }
                    if(nee_0)
                    {
                        if(_S1531)
                        {
                            _S1615 = false;
                        }
                        else
                        {
                            bool _S1662 = environmentMapped_0();
                            _S1615 = _S1662;
                        }
                    }
                    else
                    {
                        _S1615 = false;
                    }
                    if(_S1615)
                    {
                        uint _S1663 = (fcptMaxBounces());
                        _S1616 = b_7 < _S1663;
                    }
                    else
                    {
                        _S1616 = false;
                    }
                    if(_S1616)
                    {
                        uint _S1664 = stream(_S1355, b_7 + 448U);
                        FKRay _S1665 = ray_3;
                        FKSurface _S1666 = surface_13;
                        ShadowContext _S1667 = context_5;
                        SkySample _S1668 = sampleSky_0(&_S1665, &_S1666, wavelength_10, _S1524, is_inside_7, _S1664, surface_13.random_state, &_S1667);
                        float3  _S1669 = pathColor(throughput_7 * _S1668.color, spectral_weight_1, wavelength_10);
                        Reservoir candidate_7 = chain_1;
                        if(_S1556)
                        {
                            float3  _S1670 = safeDivide(_S1669, chain_throughput_1);
                            (&candidate_7)->radiance = _S1670;
                        }
                        else
                        {
                            if(_S1499)
                            {
                                candidate_7 = here_0;
                                uint _S1671 = insertBits_0((&candidate_7)->path, 1U, 21U, 1U);
                                (&candidate_7)->path = _S1671;
                                (&candidate_7)->dir = _S1668.dir;
                                (&candidate_7)->radiance = _S1668.radiance;
                            }
                            else
                            {
                                uint _S1672 = insertBits_0(_S1357, b_7 + 1U, 5U, 5U);
                                uint _S1673 = insertBits_0(_S1672, 2U, 10U, 2U);
                                (&candidate_7)->path = _S1673;
                            }
                        }
                        Reservoir _S1674 = withEnd(candidate_7, 4U, b_7, _S1669);
                        offer(sel_8, _S1674, _S1669 * make_float3 (scale_4) / make_float3 (density_3));
                    }
                }
            }
            throughput_8 = throughput_7;
            density_5 = density_3;
        }
        bool _S1675;
        bool _S1676;
        bool _S1677;
        bool straight_0;
        bool _S1678;
        bool _S1679;
        bool _S1680;
        bool _S1681;
        bool _S1682;
        bool _S1683;
        bool _S1684;
        bool _S1685;
        bool _S1686;
        bool _S1687;
        bool _S1688;
        bool _S1689;
        bool _S1690;
        float density_7;
        float sky_pdf_3;
        float spread_4;
        uint b_10;
        float3  throughput_10;
        float3  throughput_11;
        float3  throughput_12;
        if(scatter_2)
        {
            if(replay_2)
            {
                viewed_1 = _S1570;
            }
            else
            {
                viewed_1 = false;
            }
            uint _S1691 = extractBits_0(_S1329, 15U, 3U);
            uint _S1692 = extractBits_0(_S1329, 18U, 3U);
            uint _S1693 = _slang_select(_S1569, _S1692,_S1691);
            float3  _S1694 = r_9->dir;
            bool refracted_5 = _S1693 == 1U;
            SampleBSDF _S1695 = SampleBSDF_x24init_0(_S1327, _S1327, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_5 = _S1695;
            float3  reconnection_1;
            if(viewed_1)
            {
                uint _S1696 = extractBits_0(_S1329, 22U, 1U);
                bool _S1697 = is_inside_7 != (_S1696 == 1U);
                if(_S1697)
                {
                    return _S1328;
                }
                bool _S1698 = _S1332 == 1U;
                if(_S1698)
                {
                    float3  _S1699 = (fcptHitPosition((_S1344)));
                    throughput_10 = _S1699;
                }
                else
                {
                    throughput_10 = reconnection_0;
                }
                if(refracted_5)
                {
                    refracted_4 = true;
                }
                else
                {
                    BSDFMaterial _S1700 = _S1523;
                    bool _S1701 = isTranslucent_0(&_S1700);
                    if(_S1701)
                    {
                        refracted_4 = _S1693 == 0U;
                    }
                    else
                    {
                        refracted_4 = false;
                    }
                    if(refracted_4)
                    {
                        float3  _S1702 = throughput_10 - (&ray_3)->origin;
                        float3  _S1703 = _slang_select(_S1698, _S1702,_S1694);
                        wrong_side_0 = (dot_0(_S1500.smooth_n, _S1703) * _S1501) < 0.0f;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    refracted_4 = wrong_side_0;
                }
                if(_S1698)
                {
                    float3  _S1704 = (&ray_3)->origin;
                    FKSurface _S1705 = surface_13;
                    float3  _S1706 = - _S1500.smooth_n;
                    bool _S1707 = is_inside_7 != refracted_4;
                    float3  _S1708 = _slang_select(_S1707, _S1706,_S1500.smooth_n);
                    float3  _S1709 = throughput_10 - (_S1704 + make_float3 (_S1705.geometry_offset) * _S1708);
                    float3  _S1710 = ((((_S1709)) * make_float3(rnorm3df(((_S1709)).x, ((_S1709)).y, ((_S1709)).z))));
                    reconnection_1 = _S1710;
                }
                else
                {
                    reconnection_1 = _S1694;
                }
                if(_S1531)
                {
                    wrong_side_0 = false;
                }
                else
                {
                    bool _S1711 = wrongSide_0(is_inside_7, refracted_4, reconnection_1, surface_13.geometry_n);
                    wrong_side_0 = _S1711;
                }
                if(wrong_side_0)
                {
                    return _S1328;
                }
                float3  _S1712 = throughput_10;
                throughput_10 = reconnection_1;
                b_10 = _S1693;
                wrong_side_0 = false;
                reconnection_1 = _S1712;
            }
            else
            {
                bool _S1713 = !_S1569;
                if(_S1713)
                {
                    SampleBSDF bsdf_sampled_0;
                    SampleBSDF _S1714;
                    if(_S1531)
                    {
                        SampleBSDF _S1715 = (fcptSampleHair((surface_13.hair), (_S1523.albedo), (_S1523.specular_tint), ((&ray_3)->unit_direction), (surface_13.random_state)));
                        _S1714 = _S1715;
                    }
                    else
                    {
                        SampleBSDF _S1716 = sampleBSDF((&ray_3)->unit_direction, _S1500.smooth_n, _S1523, _S1524.x, _S1524.y, surface_13.random_state, _S1586);
                        _S1714 = _S1716;
                    }
                    bsdf_sampled_0 = _S1714;
                    if(_S1531)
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
                            return _S1328;
                        }
                        break;
                    }
                    if(_S1531)
                    {
                        wrong_side_0 = false;
                    }
                    else
                    {
                        bool _S1717 = wrongSide_0(is_inside_7, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, surface_13.geometry_n);
                        wrong_side_0 = _S1717;
                    }
                    if(wrong_side_0)
                    {
                        _S1615 = (_S1523.transmission) > 0.0f;
                    }
                    else
                    {
                        _S1615 = false;
                    }
                    if(_S1615)
                    {
                        SampleBSDF _S1718 = sampleBSDF((&bsdf_sampled_0)->unit_direction, surface_13.geometry_n, _S1523, _S1524.x, _S1524.y, (&bsdf_sampled_0)->random_state, _S1586);
                        (&bsdf_sampled_0)->unit_direction = _S1718.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S1718.refracted;
                        (&bsdf_sampled_0)->throughput = _S1718.throughput;
                        (&bsdf_sampled_0)->lobe = _S1718.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S1719 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, surface_13.geometry_n)) * surface_13.geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S1719;
                        }
                    }
                    uint _S1720 = (&bsdf_sampled_0)->lobe;
                    float3  _S1721 = (&bsdf_sampled_0)->unit_direction;
                    bool _S1722 = (&bsdf_sampled_0)->refracted;
                    lobe_5 = bsdf_sampled_0;
                    float _S1723 = (&bsdf_sampled_0)->pdf;
                    float _S1724 = _slang_select(wrong_side_0, 0.0f,_S1723);
                    (&lobe_5)->pdf = _S1724;
                    throughput_10 = _S1721;
                    b_10 = _S1720;
                    refracted_4 = _S1722;
                }
                else
                {
                    throughput_10 = _S1694;
                    b_10 = _S1693;
                    wrong_side_0 = false;
                    refracted_4 = refracted_5;
                }
                reconnection_1 = reconnection_0;
            }
            if(viewed_1)
            {
                _S1615 = true;
            }
            else
            {
                _S1615 = _S1569;
            }
            float3  chain_throughput_2;
            if(_S1615)
            {
                if(_S1531)
                {
                    SampleBSDF _S1725 = (fcptConnectHair((surface_13.hair), (_S1523.albedo), (_S1523.specular_tint), ((&ray_3)->unit_direction), (throughput_10)));
                    lobe_5 = _S1725;
                }
                else
                {
                    float3  _S1726 = (&ray_3)->unit_direction;
                    float3  _S1727 = negate_0(_S1726);
                    float _S1728 = sign_0(_S1501);
                    float3  _S1729 = _S1500.smooth_n * make_float3 (_S1728);
                    float _S1730 = dot_0(_S1729, throughput_10);
                    float _S1731 = _S1523.roughness;
                    float _S1732 = _S1731 * _S1731;
                    AnisotropicFrame _S1733 = anisotropicFrame(_S1523, _S1729);
                    SheenProfile _S1734 = sheenProfile(_S1727, _S1729, _S1523);
                    float3  _S1735 = reflectedHalf(_S1726, throughput_10);
                    bool _S1736 = b_10 == 1U;
                    if(_S1736)
                    {
                        float3  _S1737 = refractedHalf(_S1726, throughput_10, _S1500.smooth_n, _S1524.x, _S1524.y);
                        throughput_11 = _S1737;
                    }
                    else
                    {
                        throughput_11 = _S1735;
                    }
                    bool _S1738 = b_10 == 0U;
                    if(_S1738)
                    {
                        _S1616 = true;
                    }
                    else
                    {
                        _S1616 = b_10 == 6U;
                    }
                    if(_S1616)
                    {
                        float3  _S1739 = sampledHalf(_S1727, _S1729, _S1732, _S1733, surface_13.random_state);
                        throughput_12 = _S1739;
                    }
                    else
                    {
                        throughput_12 = throughput_11;
                    }
                    float _S1740 = _S1524.x;
                    float _S1741 = _S1524.y;
                    Weights _S1742 = lobeWeights(_S1726, _S1727, _S1729, throughput_12, _S1733, _S1734, _S1523, _S1740, _S1741);
                    float _S1743 = (F32_abs((_S1501)));
                    float _S1744 = vndfPDF(_S1727, throughput_12, _S1729, _S1743, _S1732, _S1733, _S1742.v_dot_h);
                    switch(b_10)
                    {
                    case 0U:
                        {
                            float _S1745 = diffusePDF(_S1730, _S1743, _S1523, _S1742);
                            float3  _S1746 = diffuseBSDF(throughput_10, _S1729, _S1523, _S1742);
                            density_7 = _S1745;
                            chain_throughput_2 = _S1746;
                            break;
                        }
                    case 1U:
                        {
                            float _S1747 = refractPDF(dot_0(throughput_10, throughput_12), _S1744, _S1742, _S1740, _S1741);
                            float3  _S1748 = refractBSDF(throughput_10, _S1729, _S1732, _S1733, _S1523, _S1742);
                            density_7 = _S1747;
                            chain_throughput_2 = _S1748;
                            break;
                        }
                    case 4U:
                        {
                            float _S1749 = sheenVelvetPDF(_S1730, _S1743, _S1742);
                            float3  _S1750 = sheenVelvetBSDF(throughput_10, _S1727, _S1729, _S1523, _S1742);
                            density_7 = _S1749;
                            chain_throughput_2 = _S1750;
                            break;
                        }
                    case 6U:
                        {
                            ToonProfile _S1751 = toonProfile(_S1727, _S1729, _S1523);
                            float _S1752 = toonPDF(throughput_10, _S1729, _S1751, _S1742);
                            float3  _S1753 = toonBSDF(throughput_10, _S1729, _S1751, _S1742);
                            density_7 = _S1752;
                            chain_throughput_2 = _S1753;
                            break;
                        }
                    default:
                        {
                            float _S1754 = reflectPDF(_S1744, _S1742);
                            float3  _S1755 = reflectBSDF(throughput_10, _S1729, _S1732, _S1733, _S1742);
                            density_7 = _S1754;
                            chain_throughput_2 = _S1755;
                            break;
                        }
                    }
                    bool _S1756 = density_7 > 0.0f;
                    if(_S1756)
                    {
                        SampleBSDF _S1757 = SampleBSDF_x24init_0(throughput_10, chain_throughput_2, surface_13.random_state, _S1736, b_10, density_7);
                        lobe_5 = _S1757;
                    }
                }
            }
            bool _S1758 = b_10 == 0U;
            if(_S1758)
            {
                _S1616 = true;
            }
            else
            {
                _S1616 = b_10 == 4U;
            }
            if(_S1616)
            {
                _S1675 = true;
            }
            else
            {
                _S1675 = b_10 == 6U;
            }
            if(_S1531)
            {
                _S1676 = false;
            }
            else
            {
                bool _S1759 = !_S1675;
                if(_S1759)
                {
                    bool _S1760 = (_S1523.roughness) == 0.0f;
                    if(_S1760)
                    {
                        _S1676 = true;
                    }
                    else
                    {
                        bool _S1761 = b_10 == 1U;
                        if(_S1761)
                        {
                            _S1676 = (_S1524.x) == (_S1524.y);
                        }
                        else
                        {
                            _S1676 = false;
                        }
                    }
                }
                else
                {
                    _S1676 = false;
                }
            }
            bool _S1762 = !_S1531;
            if(_S1762)
            {
                _S1677 = b_10 == 1U;
            }
            else
            {
                _S1677 = false;
            }
            if(_S1677)
            {
                straight_0 = (_S1523.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_0)
            {
                _S1678 = _S1762;
            }
            else
            {
                _S1678 = false;
            }
            if(_S1678)
            {
                _S1679 = b_10 == 1U;
            }
            else
            {
                _S1679 = false;
            }
            if(_S1679)
            {
                _S1680 = (_S1524.x) == (_S1524.y);
            }
            else
            {
                _S1680 = false;
            }
            BSDFMaterial _S1763 = _S1523;
            bool _S1764 = isTranslucent_0(&_S1763);
            if(_S1764)
            {
                _S1681 = _S1758;
            }
            else
            {
                _S1681 = false;
            }
            if(_S1681)
            {
                _S1682 = (dot_0(throughput_10, surface_13.geometry_n)) < 0.0f;
            }
            else
            {
                _S1682 = false;
            }
            if(nee_0)
            {
                _S1683 = !_S1676;
            }
            else
            {
                _S1683 = false;
            }
            if(_S1683)
            {
                _S1684 = !wrong_side_0;
            }
            else
            {
                _S1684 = false;
            }
            if(_S1684)
            {
                float _S1765 = (&lobe_5)->pdf;
                float3  _S1766 = (&ray_3)->origin;
                float3  _S1767 = _slang_select(_S1536, _S1327,_S1500.smooth_n);
                float3  _S1768 = (&ray_3)->origin;
                FKSurface _S1769 = surface_13;
                float3  _S1770 = - _S1500.smooth_n;
                float3  _S1771 = _slang_select(_S1682, _S1770,_S1500.smooth_n);
                NEEVertex _S1772 = NEEVertex_x24init_0(false, _S1765, _S1766, _S1767, _S1768 + make_float3 (_S1769.geometry_offset) * _S1771);
                nee_vertex_1 = _S1772;
            }
            else
            {
                if(_S1531)
                {
                    _S1685 = true;
                }
                else
                {
                    bool _S1773 = b_10 != 1U;
                    if(_S1773)
                    {
                        _S1685 = true;
                    }
                    else
                    {
                        _S1685 = (_S1524.x) != (_S1524.y);
                    }
                }
                if(_S1685)
                {
                    (&nee_vertex_1)->none = true;
                }
            }
            bool _S1774 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1774)
            {
                if(_S1675)
                {
                    _S1685 = true;
                }
                else
                {
                    _S1685 = ((&lobe_5)->pdf * (&prev_1)->cos / ((&hit_4)->distance * (&hit_4)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S1685 = false;
            }
            bool _S1775 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1775)
            {
                if(_S1675)
                {
                    _S1686 = true;
                }
                else
                {
                    _S1686 = (_S1523.roughness) >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1686 = false;
            }
            if(_S1569)
            {
                bool _S1776 = !_S1685;
                if(_S1776)
                {
                    return _S1328;
                }
                bool _S1777 = _S1333 != 1U;
                if(_S1777)
                {
                    _S1687 = _S1333 != 2U;
                }
                else
                {
                    _S1687 = false;
                }
                if(_S1687)
                {
                    float _S1778 = (&lobe_5)->pdf;
                    float _S1779 = _slang_select(nee_0, _S1778,0.0f);
                    float _S1780 = escapeWeight_0(_S1779, _S1694);
                    if(_S1577)
                    {
                        passes_0 = _S1339;
                    }
                    else
                    {
                        passes_0 = false;
                    }
                    float _S1781 = _slang_select(passes_0, _S1780,1.0f);
                    return Shift_x24init_0(throughput_8 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf)) * r_9->radiance * make_float3 (_S1781) / make_float3 (r_9->jac), density_5 * (&lobe_5)->pdf / r_9->jac);
                }
                float3  _S1782 = throughput_8 * make_float3 ((&lobe_5)->pdf);
                float _S1783 = density_5 * (&lobe_5)->pdf;
                throughput_11 = _S1782;
                density_7 = _S1783;
            }
            else
            {
                throughput_11 = throughput_8;
                density_7 = density_5;
            }
            uint _S1784 = (fcptLayers((hit_4)));
            bool _S1785 = _S1784 > 1U;
            if(_S1785)
            {
                _S1687 = (b_10 == 1U) != passes_0;
            }
            else
            {
                _S1687 = false;
            }
            if(viewed_1)
            {
                _S1688 = _S1687;
            }
            else
            {
                _S1688 = false;
            }
            if(_S1688)
            {
                return _S1328;
            }
            if(replay_2)
            {
                _S1689 = b_7 <= _S1343;
            }
            else
            {
                _S1689 = false;
            }
            if(_S1689)
            {
                _S1690 = _S1499;
            }
            else
            {
                _S1690 = false;
            }
            bool _S1786;
            if(_S1690)
            {
                _S1786 = _S1685;
            }
            else
            {
                _S1786 = false;
            }
            bool _S1787;
            if(_S1786)
            {
                _S1787 = true;
            }
            else
            {
                if(viewed_1)
                {
                    _S1787 = !_S1686;
                }
                else
                {
                    _S1787 = false;
                }
            }
            if(_S1787)
            {
                return _S1328;
            }
            if(viewed_1)
            {
                float3  _S1788 = throughput_11 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf));
                float _S1789 = (&lobe_5)->pdf;
                throughput_12 = _S1788;
                sky_pdf_3 = _S1789;
            }
            else
            {
                float3  _S1790 = throughput_11 * max_0((&lobe_5)->throughput, _S1327);
                throughput_12 = _S1790;
                sky_pdf_3 = density_7;
            }
            bool _S1791;
            if(_S1541)
            {
                _S1791 = !_S1556;
            }
            else
            {
                _S1791 = false;
            }
            bool _S1792;
            if(_S1791)
            {
                _S1792 = _S1499;
            }
            else
            {
                _S1792 = false;
            }
            bool _S1793;
            if(_S1792)
            {
                _S1793 = _S1685;
            }
            else
            {
                _S1793 = false;
            }
            if(_S1793)
            {
                chain_1 = here_0;
                uint _S1794 = insertBits_0((&chain_1)->path, b_10, 18U, 3U);
                uint _S1795 = _slang_select(nee_0, 1U,0U);
                uint _S1796 = insertBits_0(_S1794, _S1795, 21U, 1U);
                (&chain_1)->path = _S1796;
                float _S1797 = (&chain_1)->jac * (&lobe_5)->pdf;
                (&chain_1)->jac = _S1797;
                (&chain_1)->dir = throughput_10;
                chain_throughput_2 = throughput_12;
            }
            else
            {
                chain_throughput_2 = chain_throughput_1;
            }
            FKSurface _S1798 = surface_13;
            Vertex _S1799 = Vertex_x24init_0(_S1686, b_10, (&lobe_5)->pdf, (F32_abs((dot_0(surface_13.geometry_n, throughput_10)))), is_inside_7);
            prev_1 = _S1799;
            float _S1800 = (&lobe_5)->pdf;
            bool _S1801 = b_10 == 1U;
            bool _S1802;
            if(_S1801)
            {
                _S1802 = (_S1524.x) == (_S1524.y);
            }
            else
            {
                _S1802 = false;
            }
            float sky_pdf_4 = _slang_select(_S1802, sky_pdf_1,_S1800);
            float _S1803 = _slang_select(_S1531, 0.0f,sky_pdf_4);
            float _S1804 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_5)->pdf))))), (3.14159274101257324f)));
            bool _S1805 = !_S1676;
            float _S1806 = _slang_select(_S1805, _S1804,0.0f);
            float _S1807 = spread_1 + _S1806;
            bool _S1808;
            if(refracted_4)
            {
                _S1808 = !_S1682;
            }
            else
            {
                _S1808 = false;
            }
            bool is_inside_8;
            if(_S1808)
            {
                bool _S1809 = !is_inside_7;
                is_inside_8 = _S1809;
            }
            else
            {
                is_inside_8 = is_inside_7;
            }
            FKSurface _S1810 = surface_13;
            bool _S1811 = boundsVolume_0(&_S1810);
            bool _S1812;
            if(_S1811)
            {
                _S1812 = !_S1687;
            }
            else
            {
                _S1812 = false;
            }
            if(_S1812)
            {
                FKSurface faced_2 = surface_13;
                float3  _S1813 = - _S1798.geometry_n;
                float3  _S1814 = _slang_select(turned_1, _S1813,_S1798.geometry_n);
                (&faced_2)->geometry_n = _S1814;
                FKMedium _S1815 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S1816 = (fcptOutsideMedium((hit_4)));
                FKSurface _S1817 = faced_2;
                FKMedium _S1818 = _S1815;
                FKMedium _S1819 = _S1816;
                MediumSides _S1820 = mediumSides_0(&_S1817, &_S1818, filling_2, (&ray_3)->unit_direction, &_S1819);
                bool _S1821 = ((dot_0(throughput_10, _S1798.geometry_n)) > 0.0f) == ((dot_0(_S1798.geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S1822 = _slang_select(_S1821, _S1820.front.scatter,_S1820.behind.scatter);
                scatter_in_0 = _S1822;
                float3  _S1823 = scatter_in_0;
                float _S1824 = upsample(scatter_in_0, wavelength_10);
                float3  _S1825 = make_float3 (_S1824);
                float3  _S1826 = _slang_select(_S1564, _S1825,_S1823);
                scatter_in_0 = _S1826;
                float3  _S1827 = _slang_select(_S1821, _S1820.front.extinction,_S1820.behind.extinction);
                extinction_in_0 = _S1827;
                float3  _S1828 = extinction_in_0;
                float _S1829 = upsample(extinction_in_0, wavelength_10);
                float3  _S1830 = make_float3 (_S1829);
                float3  _S1831 = _slang_select(_S1564, _S1830,_S1828);
                extinction_in_0 = _S1831;
                float _S1832 = _slang_select(_S1821, _S1820.front.g,_S1820.behind.g);
                g_in_0 = _S1832;
                uint _S1833 = _S1820.fillings.x;
                uint _S1834 = _S1820.fillings.y;
                uint _S1835 = _slang_select(_S1821, _S1834,_S1833);
                bool _S1836 = (fcptVaryingUsed());
                uint _S1837 = _slang_select(_S1836, _S1835,4294967295U);
                filling_2 = _S1837;
            }
            (&ray_3)->unit_direction = throughput_10;
            bool _S1838 = !_S1687;
            if(_S1838)
            {
                FKSurface _S1839 = surface_13;
                float _S1840 = _slang_select(straight_0, 0.0f,_S1839.geometry_offset);
                float3  _S1841 = - _S1500.smooth_n;
                bool _S1842 = is_inside_8 != _S1682;
                float3  _S1843 = _slang_select(_S1842, _S1841,_S1500.smooth_n);
                float3  _S1844 = (&ray_3)->origin + make_float3 (_S1840) * _S1843;
                (&ray_3)->origin = _S1844;
            }
            throughput_11 = throughput_12;
            chain_throughput_1 = chain_throughput_2;
            density_7 = sky_pdf_3;
            passes_0 = _S1687;
            viewed_1 = _S1680;
            sky_pdf_3 = _S1803;
            spread_4 = _S1807;
            reconnection_0 = reconnection_1;
            is_inside_6 = is_inside_8;
        }
        else
        {
            (&prev_1)->rough = false;
            (&prev_1)->pdf = 0.0f;
            throughput_11 = throughput_8;
            density_7 = density_5;
            passes_0 = false;
            viewed_1 = viewed_0;
            sky_pdf_3 = 0.0f;
            spread_4 = spread_1;
            straight_0 = false;
            is_inside_6 = is_inside_7;
        }
        float density_8;
        if(_S1541)
        {
            if(_S1462)
            {
                float3  _S1845 = pathColor(throughput_11 * emission_1, spectral_weight_1, wavelength_10);
                Reservoir candidate_8 = chain_1;
                uint _S1846 = extractBits_0((&chain_1)->path, 10U, 2U);
                bool _S1847 = _S1846 == 1U;
                if(_S1847)
                {
                    float3  _S1848 = safeDivide(_S1845, chain_throughput_1);
                    (&candidate_8)->radiance = _S1848;
                }
                Reservoir _S1849 = withEnd(candidate_8, 2U, b_7, _S1845);
                offer(sel_8, _S1849, _S1845 * make_float3 (scale_4) / make_float3 (density_7));
            }
            if(_S1462)
            {
                refracted_4 = true;
            }
            else
            {
                refracted_4 = scatter_2;
            }
            if(refracted_4)
            {
                float _S1850 = survivalProbability(abs_0(throughput_11), density_7);
                density_8 = _S1850;
            }
            else
            {
                density_8 = 1.0f;
            }
            uint _S1851 = stream(_S1355, b_7 + 128U);
            Random _S1852 = pcg(_S1851);
            bool _S1853 = density_8 < (_S1852.value);
            if(_S1853)
            {
                wrong_side_0 = true;
            }
            else
            {
                uint _S1854 = (fcptMaxBounces());
                wrong_side_0 = b_7 >= _S1854;
            }
            if(wrong_side_0)
            {
                break;
            }
            float _S1855 = density_7 * density_8;
            density_8 = _S1855;
        }
        else
        {
            density_8 = density_7;
        }
        uint _S1856 = layer_0 ^ 1U;
        uint _S1857 = _slang_select(passes_0, _S1856,0U);
        if(passes_0)
        {
            (&prev_1)->rough = false;
            (&hit_4)->distance = 0.0f;
            b_10 = b_7;
            viewed_0 = viewed_1;
            throughput_3 = throughput_11;
            density_3 = density_8;
            sky_pdf_1 = sky_pdf_3;
            spread_1 = spread_4;
            uint _S1858 = b_10 + 1U;
            b_7 = _S1858;
            layer_0 = _S1857;
            continue;
        }
        FKRay _S1859 = ray_3;
        float _S1860 = distance_1(reconnection_0, (&ray_3)->origin) * 1.0010000467300415f;
        if(replay_2)
        {
            refracted_4 = _S1570;
        }
        else
        {
            refracted_4 = false;
        }
        if(refracted_4)
        {
            wrong_side_0 = _S1332 == 1U;
        }
        else
        {
            wrong_side_0 = false;
        }
        float _S1861 = _slang_select(wrong_side_0, _S1860,4.294967296e+09f);
        bool _S1862 = !_S1531;
        if(straight_0)
        {
            _S1615 = true;
        }
        else
        {
            _S1615 = _S1531;
        }
        FKHit _S1863;
        if(_S1615)
        {
            _S1863 = hit_4;
        }
        else
        {
            _S1863 = _S1587;
        }
        FKHit _S1864 = (fcptTraverseInstanceBVH((_S1859), (_S1469), (_S1861), (_S1862), (_S1863), (viewed_1)));
        hit_4 = _S1864;
        if(replay_2)
        {
            _S1616 = _S1570;
        }
        else
        {
            _S1616 = false;
        }
        if(_S1616)
        {
            _S1675 = _S1332 == 1U;
        }
        else
        {
            _S1675 = false;
        }
        if(_S1675)
        {
            _S1676 = ((&hit_4)->instance_index) == (_S1344.instance_index);
        }
        else
        {
            _S1676 = false;
        }
        if(_S1676)
        {
            _S1677 = ((&hit_4)->triangle_index) == (_S1344.triangle_index);
        }
        else
        {
            _S1677 = false;
        }
        if(_S1677)
        {
            (&hit_4)->uv = _S1344.uv;
            float _S1865 = distance_1(reconnection_0, (&ray_3)->origin);
            (&hit_4)->distance = _S1865;
        }
        if(replay_2)
        {
            _S1678 = _S1570;
        }
        else
        {
            _S1678 = false;
        }
        if(_S1678)
        {
            _S1679 = _S1332 == 3U;
        }
        else
        {
            _S1679 = false;
        }
        if(_S1679)
        {
            _S1680 = ((&hit_4)->instance_index) != 4294967295U;
        }
        else
        {
            _S1680 = false;
        }
        if(_S1680)
        {
            return _S1328;
        }
        Reservoir _S1866 = chain_1;
        uint _S1867 = filling_2;
        for(;;)
        {
            bool _S1868 = (fcptVaryingUsed());
            if(_S1868)
            {
                _S1681 = _S1867 != 4294967295U;
            }
            else
            {
                _S1681 = false;
            }
            float _S1869;
            if(_S1681)
            {
                float _S1870 = (fcptMajorant((_S1867)));
                _S1869 = _S1870;
            }
            else
            {
                _S1869 = (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f;
            }
            if(replay_2)
            {
                _S1682 = _S1570;
            }
            else
            {
                _S1682 = false;
            }
            if(_S1682)
            {
                _S1683 = _S1332 == 1U;
            }
            else
            {
                _S1683 = false;
            }
            if(_S1683)
            {
                _S1684 = _S1869 > 0.0f;
            }
            else
            {
                _S1684 = false;
            }
            if(_S1684)
            {
                ended_0 = _S1328;
                sky_pdf_2 = sky_pdf_3;
                spread_2 = spread_4;
                width_4 = width_3;
                density_4 = density_8;
                throughput_12 = throughput_11;
                b_10 = b_7;
                _S1685 = true;
                break;
            }
            bool _S1871 = (&prev_1)->rough;
            if(_S1871)
            {
                _S1685 = !(_S1869 > 0.0f);
            }
            else
            {
                _S1685 = false;
            }
            (&prev_1)->rough = _S1685;
            uint _S1872 = b_7 + 320U;
            bool _S1873 = b_7 == 4294967295U;
            uint _S1874 = _slang_select(_S1873, 384U,_S1872);
            uint _S1875 = stream(_S1355, _S1874);
            uint tracking_1 = _S1875;
            weight_2 = throughput_4;
            glowed_0 = _S1327;
            b_10 = b_7;
            throughput_12 = throughput_11;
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
                    _S1326 = int(2);
                    break;
                }
                uint _S1876 = b_10 + 320U;
                bool _S1877 = b_10 == 4294967295U;
                uint _S1878 = _slang_select(_S1877, 384U,_S1876);
                uint _S1879 = stream(_S1355, _S1878);
                Random _S1880 = pcg(_S1879);
                float _S1881 = - (F32_log((1.0f - _S1880.value))) / _S1869;
                if(_S1681)
                {
                    float3  _S1882 = (&ray_3)->origin;
                    float3  _S1883 = (&ray_3)->unit_direction;
                    float _S1884 = (&hit_4)->distance;
                    uint _S1885 = _slang_select(_S1877, 0U,b_10);
                    uint _S1886 = (&prev_1)->lobe;
                    uint _S1887 = _slang_select(_S1877, 3U,_S1886);
                    float _S1888 = (fcptTrackMedium((_S1867), (_S1882), (_S1883), (_S1884), (&tracking_1), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1885), (_S1887), (_S1877)));
                    spread_3 = _S1888;
                }
                else
                {
                    spread_3 = _S1881;
                }
                bool _S1889 = !(spread_3 < ((&hit_4)->distance));
                if(_S1889)
                {
                    _S1326 = int(2);
                    break;
                }
                if(_S1681)
                {
                    _S1686 = _S1541;
                }
                else
                {
                    _S1686 = false;
                }
                if(_S1686)
                {
                    float3  _S1890 = pathColor(throughput_12 * glowed_0, spectral_weight_1, wavelength_10);
                    float3  _S1891 = _S1890 / make_float3 (density_4);
                    float3  _S1892 = sel_8->glow + _S1891;
                    sel_8->glow = _S1892;
                }
                else
                {
                }
                glowed_0 = _S1327;
                uint b_11 = b_10 + 1U;
                float3  _S1893 = (&ray_3)->origin + make_float3 (spread_3) * (&ray_3)->unit_direction;
                (&ray_3)->origin = _S1893;
                float3  _S1894 = flightWeight_0(scatter_in_0, extinction_in_0, _S1869, spread_3, true);
                float3  _S1895 = weight_2;
                float _S1896 = upsample(weight_2, wavelength_10);
                float3  _S1897 = make_float3 (_S1896);
                float3  _S1898 = _slang_select(_S1564, _S1897,_S1895);
                float3  _S1899 = _slang_select(_S1681, _S1898,_S1894);
                float3  throughput_13 = throughput_12 * _S1899;
                uint _S1900 = stream(_S1355, b_11 + 320U);
                tracking_1 = _S1900;
                weight_2 = throughput_4;
                float width_7 = width_4 + spread_2 * spread_3;
                float _S1901 = spread_2 + 3.14159274101257324f;
                if(_S1541)
                {
                    _S1687 = true;
                }
                else
                {
                    bool _S1902 = b_11 == _S1343;
                    if(_S1902)
                    {
                        _S1687 = !_S1681;
                    }
                    else
                    {
                        _S1687 = false;
                    }
                }
                TreeSample light_4;
                if(_S1687)
                {
                    float3  _S1903 = (&ray_3)->origin;
                    float3  _S1904 = (&ray_3)->unit_direction;
                    float3  _S1905 = (&ray_3)->unit_direction;
                    uint _S1906 = stream(_S1355, b_11 + 64U);
                    float3  _S1907 = extinction_in_0;
                    float3  _S1908 = extinction_in_0;
                    uint2  _S1909 = make_uint2 (_S1867);
                    float3  _S1910 = (&ray_3)->unit_direction;
                    uint _S1911 = arrivalLobe_0(b_11, (&prev_1)->lobe);
                    FKHit _S1912 = _S1587;
                    ShadowContext _S1913 = ShadowContext_x24init_0(_S1907, _S1908, _S1909, _S1910, b_11, _S1911, false, spread_3, width_7, &_S1912, false);
                    ShadowContext _S1914 = _S1913;
                    TreeSample _S1915 = sampleLightTree_0(_S1903, _S1904, _S1905, 0.0f, true, _S1906, &_S1914);
                    light_4 = _S1915;
                }
                else
                {
                    light_4 = _S1584;
                }
                float _S1916 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, light_4.dir));
                uint _S1917 = (fcptMaxBounces());
                bool _S1918 = b_11 < _S1917;
                if(_S1918)
                {
                    _S1688 = (light_4.density) > 0.0f;
                }
                else
                {
                    _S1688 = false;
                }
                float _S1919 = _slang_select(_S1688, _S1916,0.0f);
                float3  _S1920 = throughput_13 * light_4.radiance;
                float _S1921 = powerHeuristic(light_4.density, _S1919);
                float3  _S1922 = pathColor(_S1920 * make_float3 (_S1916 * _S1921), spectral_weight_1, wavelength_10);
                float3  _S1923 = _slang_select(_S1687, _S1922,_S1327);
                if(replay_2)
                {
                    _S1689 = b_11 == _S1343;
                }
                else
                {
                    _S1689 = false;
                }
                if(_S1689)
                {
                    bool _S1924 = _S1332 == 2U;
                    if(_S1924)
                    {
                        float _S1925 = resamplingTarget(_S1923);
                        _S1690 = _S1925 > 0.0f;
                    }
                    else
                    {
                        _S1690 = false;
                    }
                    if(_S1690)
                    {
                        Shift _S1926 = Shift_x24init_0(_S1923, 1.0f);
                        _S1326 = int(1);
                        ended_0 = _S1926;
                        spread_3 = _S1901;
                        width_5 = width_7;
                        throughput_10 = throughput_13;
                        b_8 = b_11;
                        break;
                    }
                    _S1326 = int(1);
                    ended_0 = _S1328;
                    spread_3 = _S1901;
                    width_5 = width_7;
                    throughput_10 = throughput_13;
                    b_8 = b_11;
                    break;
                }
                if(_S1541)
                {
                    Reservoir candidate_9 = _S1866;
                    uint _S1927 = extractBits_0(_S1866.path, 24U, 8U);
                    uint _S1928 = insertBits_0(0U, _S1927, 24U, 8U);
                    uint _S1929 = extractBits_0(_S1866.path, 10U, 2U);
                    bool _S1930 = _S1929 == 1U;
                    if(_S1930)
                    {
                        float3  _S1931 = safeDivide(_S1923, chain_throughput_1);
                        (&candidate_9)->radiance = _S1931;
                    }
                    else
                    {
                        uint _S1932 = insertBits_0(_S1928, b_11 + 1U, 5U, 5U);
                        uint _S1933 = insertBits_0(_S1932, 2U, 10U, 2U);
                        (&candidate_9)->path = _S1933;
                    }
                    Reservoir _S1934 = withEnd(candidate_9, 0U, b_11, _S1923);
                    offer(sel_8, _S1934, _S1923 * make_float3 (scale_4) / make_float3 (density_4));
                    float _S1935 = survivalProbability(abs_0(throughput_13), density_4);
                    uint _S1936 = stream(_S1355, b_11 + 128U);
                    Random _S1937 = pcg(_S1936);
                    bool _S1938 = _S1935 < (_S1937.value);
                    if(_S1938)
                    {
                        _S1690 = true;
                    }
                    else
                    {
                        uint _S1939 = (fcptMaxBounces());
                        _S1690 = b_11 >= _S1939;
                    }
                    if(_S1690)
                    {
                        _S1326 = int(1);
                        ended_0 = _S1328;
                        spread_3 = _S1901;
                        width_5 = width_7;
                        throughput_10 = throughput_13;
                        b_8 = b_11;
                        break;
                    }
                    float _S1940 = density_4 * _S1935;
                    density_4 = _S1940;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S1941 = stream(_S1355, b_11);
                float3  _S1942 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S1941, &phase_pdf_1);
                (&ray_3)->unit_direction = _S1942;
                NEEVertex _S1943 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_3)->origin, _S1327, (&ray_3)->origin);
                nee_vertex_1 = _S1943;
                Vertex _S1944 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_6);
                prev_1 = _S1944;
                float _S1945 = (&prev_1)->pdf;
                FKRay _S1946 = ray_3;
                FKHit _S1947 = (fcptTraverseInstanceBVH((_S1946), (true), (4.294967296e+09f), (false), (_S1587), (false)));
                hit_4 = _S1947;
                b_10 = b_11;
                throughput_12 = throughput_13;
                spread_2 = _S1901;
                width_4 = width_7;
                sky_pdf_2 = _S1945;
            }
            if(_S1326 != int(2))
            {
                spread_2 = spread_3;
                width_4 = width_5;
                throughput_12 = throughput_10;
                b_10 = b_8;
                _S1685 = true;
                break;
            }
            ended_0 = _S1328;
            _S1685 = false;
            break;
        }
        if(_S1685)
        {
            return ended_0;
        }
        if(viewed_1)
        {
            _S1686 = b_10 == b_7;
        }
        else
        {
            _S1686 = false;
        }
        bool _S1948 = ((&hit_4)->instance_index) == 4294967295U;
        if(_S1948)
        {
            Reservoir _S1949 = chain_1;
            FKRay _S1950 = ray_3;
            Vertex _S1951 = prev_1;
            NEEVertex _S1952 = nee_vertex_1;
            Shift _S1953 = escape_0(r_9, replay_2, _S1343, _S1332, _S1330, _S1333, scale_4, _S1357, &_S1949, chain_throughput_1, b_10, &_S1950, throughput_12, density_4, &_S1951, &_S1952, sky_pdf_2, spectral_weight_1, wavelength_10, sel_8);
            return _S1953;
        }
        float3  _S1954 = (&ray_3)->origin + make_float3 ((&hit_4)->distance) * (&ray_3)->unit_direction;
        (&ray_3)->origin = _S1954;
        bool _S1955 = (fcptVaryingUsed());
        if(_S1955)
        {
            _S1687 = filling_2 != 4294967295U;
        }
        else
        {
            _S1687 = false;
        }
        if(_S1687)
        {
            if(_S1541)
            {
                float3  _S1956 = pathColor(throughput_12 * glowed_0, spectral_weight_1, wavelength_10);
                float3  _S1957 = _S1956 / make_float3 (density_4);
                float3  _S1958 = sel_8->glow + _S1957;
                sel_8->glow = _S1958;
            }
            float3  _S1959 = throughput_12 * weight_2;
            throughput_10 = _S1959;
        }
        else
        {
            float3  _S1960 = flightWeight_0(scatter_in_0, extinction_in_0, (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f, (&hit_4)->distance, false);
            float3  _S1961 = throughput_12 * _S1960;
            throughput_10 = _S1961;
        }
        float _S1962 = width_4 + spread_2 * (&hit_4)->distance;
        viewed_0 = _S1686;
        width_3 = _S1962;
        throughput_3 = throughput_10;
        density_3 = density_4;
        sky_pdf_1 = sky_pdf_2;
        spread_1 = spread_2;
        uint _S1858 = b_10 + 1U;
        b_7 = _S1858;
        layer_0 = _S1857;
    }
    return _S1328;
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
    Random _S1963 = pcg(state_3);
    Random _S1964 = pcg(_S1963.state);
    float _S1965 = 6.28318548202514648f * _S1963.value;
    float _S1966 = (F32_sqrt((-2.0f * clamp_1((F32_log((_S1964.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S1964.state, _S1966 * (F32_cos((_S1965))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_4, float3  value_2)
{
    RandomSphere _S1967;
    (&_S1967)->state = state_4;
    (&_S1967)->value = value_2;
    return _S1967;
}

__device__ RandomSphere random_sphere(uint state_5)
{
    Random _S1968 = normal_distribution(state_5);
    Random _S1969 = normal_distribution(_S1968.state);
    Random _S1970 = normal_distribution(_S1969.state);
    float3  _S1971 = make_float3 (_S1968.value, _S1969.value, _S1970.value);
    float3  _S1972 = ((((_S1971)) * make_float3(rnorm3df(((_S1971)).x, ((_S1971)).y, ((_S1971)).z))));
    return RandomSphere_x24init_0(_S1970.state, _S1972);
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_12)
{
    float3  _S1973 = p1_0 - p0_0;
    float3  _S1974 = p2_0 - p0_0;
    float2  _S1975 = uv1_0 - uv0_0;
    float2  _S1976 = uv2_0 - uv0_0;
    float _S1977 = _S1975.x;
    float _S1978 = _S1976.y;
    float _S1979 = _S1975.y;
    float _S1980 = _S1976.x;
    float _S1981 = _S1977 * _S1978 - _S1979 * _S1980;
    float _S1982 = 1.0f / _S1981;
    float3  t_24 = (_S1973 * make_float3 (_S1978) - _S1974 * make_float3 (_S1979)) * make_float3 (_S1982);
    float3  _S1983 = (_S1974 * make_float3 (_S1977) - _S1973 * make_float3 (_S1980)) * make_float3 (_S1982);
    float3  _S1984 = t_24 - n_12 * make_float3 (dot_0(n_12, t_24));
    float3  _S1985 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_12);
    bool _S1986 = (dot_0(_S1984, _S1984)) > 0.0f;
    float3  _S1987 = _slang_select(_S1986, _S1984,_S1985);
    float3  _S1988 = ((((_S1987)) * make_float3(rnorm3df(((_S1987)).x, ((_S1987)).y, ((_S1987)).z))));
    bool _S1989 = (dot_0(cross_0(n_12, _S1988), _S1983)) > 0.0f;
    float3  t_25;
    if(_S1989)
    {
        float3  _S1990 = negate_0(_S1988);
        t_25 = _S1990;
    }
    else
    {
        t_25 = _S1988;
    }
    float3  _S1991 = cross_0(n_12, t_25);
    return makeMatrix<float, 3, 3> (t_25, _S1991, n_12);
}

__device__ float3  tangentToWorldNormalMap(float3  v_10, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_10, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_4, float3  uvw_0, float3  position_1)
{
    float3  _S1992 = t1_0 - t0_0;
    float3  _S1993 = t2_2 - t0_0;
    float3  _S1994 = t2_2 - t1_0;
    float _S1995 = (F32_min((length_0(_S1992)), ((F32_min((length_0(_S1993)), (length_0(_S1994)))))));
    float3  _S1996 = make_float3 (distance_1(position_1, t0_0), distance_1(position_1, t1_0), distance_1(position_1, t2_2));
    float3  _S1997 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S1998 = dot_0(geometry_n_4, _S1997);
    float3  _S1999 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S2000 = dot_0(geometry_n_4, _S1999);
    float3  _S2001 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S2002 = acos_0(abs_0(make_float3 (_S1998, _S2000, dot_0(geometry_n_4, _S2001))));
    float3  _S2003 = clamp_2(tan_0(_S2002), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_1(dot_0(_S1996 * _S2003, uvw_0), 0.0f, _S1995 * 0.125f);
}

__device__ float3  straightThrough(BSDFMaterial material_26)
{
    return make_float3 (material_26.transmission * (1.0f - material_26.metallic)) * sqrt_0(material_26.albedo);
}

__device__ float hairRow(float3  in_dir_11, float3  t_26, float3  out_dir_3, uint p_15, float w_19, float alpha_10, uint nt_0)
{
    uint _S2004 = p_15 % 4U;
    float _S2005 = w_19 * HAIR_WIDTHS_0[_S2004];
    float _S2006 = (F32_asin((clamp_1(dot_0(out_dir_3, t_26), -1.0f, 1.0f)))) - (F32_asin((clamp_1(dot_0(in_dir_11, t_26), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S2004] * alpha_10;
    return ((F32_asinh((_S2006 / _S2005))) / (F32_asinh((3.14159274101257324f / _S2005))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_12, float3  t_27, float3  out_dir_4, uint np_0)
{
    float3  _S2007 = worldToTangent(out_dir_4, t_27);
    float3  _S2008 = worldToTangent(in_dir_12, t_27);
    return (F32_frac((((F32_atan2((_S2007.z), (_S2007.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S2008.z), (1.17549435082228751e-38f - _S2008.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_13, float3  t_28, uint p_16, float row_0, float column_0, float w_20, float alpha_11, uint nt_1, uint np_1)
{
    float3  _S2009 = worldToTangent(in_dir_13, t_28);
    uint _S2010 = p_16 % 4U;
    float _S2011 = w_20 * HAIR_WIDTHS_0[_S2010];
    float _S2012 = (F32_asin((clamp_1(dot_0(in_dir_13, t_28), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S2010] * alpha_11 + _S2011 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S2011))))));
    float _S2013 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S2009.z), (1.17549435082228751e-38f - _S2009.x)));
    float _S2014 = (F32_cos((_S2012)));
    float3  _S2015 = tangentToWorld(make_float3 (_S2014 * (F32_cos((_S2013))), (F32_sin((_S2012))), _S2014 * (F32_sin((_S2013)))), t_28);
    return _S2015;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_13, BSDFMaterial material_27, float coverage_1)
{
    float3  _S2016;
    if((material_27.ior) == 1.0f)
    {
        float3  _S2017 = straightThrough(material_27);
        _S2016 = _S2017;
    }
    else
    {
        _S2016 = make_float3 (0.0f);
    }
    return _S2016 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ Shift walk_hook(Domain dom_8, Reservoir r_10, bool replay_3, float scale_5, Selection * sel_9)
{
    Domain _S2018 = dom_8;
    Reservoir _S2019 = r_10;
    Shift _S2020 = walk_0(&_S2018, &_S2019, replay_3, scale_5, sel_9);
    return _S2020;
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
