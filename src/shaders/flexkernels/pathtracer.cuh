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
    Shift _S60;
    (&_S60)->f = f_0;
    (&_S60)->jac = jac_0;
    return _S60;
}

static __device__ Shift passWalk_0(Domain * dom_0, Reservoir * r_1, bool replay_0, float scale_0, Selection * sel_0)
{
    Shift _S61 = (fcptWalk((*dom_0), (*r_1), (replay_0), (scale_0), (sel_0)));
    return _S61;
}

static __device__ Shift passShift_0(Domain * dom_1, Reservoir * r_2)
{
    Selection _S62 = (Selection{});
    Selection sel_1 = _S62;
    bool _S63 = (r_2->w) <= 0.0f;
    if(_S63)
    {
        return Shift_x24init_0(make_float3 (0.0f), 0.0f);
    }
    Shift _S64 = passWalk_0(dom_1, r_2, true, 0.0f, &sel_1);
    return _S64;
}

static __device__ uint queuedShift_0(uint3  workgroup_id_0, uint local_invocation_index_0)
{
    uint _S65 = workgroup_id_0.y * 65535U + workgroup_id_0.x;
    uint bin_0 = 0U;
    uint group_0 = _S65;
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
        uint _S66 = (fcptQueuedShifts((3U + bin_0)));
        uint _S67 = (_S66 + 63U) / 64U;
        bool _S68 = group_0 < _S67;
        if(_S68)
        {
            uint _S69 = group_0 * 64U + local_invocation_index_0;
            bool _S70 = _S69 < _S66;
            if(_S70)
            {
                uint _S71 = (fcptQueuedShifts((83U + start_0 + _S69)));
                return _S71;
            }
            return 4294967295U;
        }
        uint group_1 = group_0 - _S67;
        uint start_1 = start_0 + _S66;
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
        uint _S72 = (*bins_1)[t_4];
        bool _S73 = ((*bins_1)[t_4]) < 40U;
        if(_S73)
        {
            bin_2 = 0U;
            start_2 = 0U;
            for(;;)
            {
                if(bin_2 < _S72)
                {
                }
                else
                {
                    break;
                }
                uint _S74 = (fcptQueueCountLoad((bin_2)));
                uint start_3 = start_2 + _S74;
                uint bin_3 = bin_2 + 1U;
                bin_2 = bin_3;
                start_2 = start_3;
            }
            uint _S75 = (fcptQueueCursorAdd((_S72), (1U)));
            fcptQueueJobStore((start_2 + _S75), ((uint(p_3.x) | (uint(p_3.y) << 14U)) | (t_4 << 28U)));
        }
        uint t_5 = t_4 + 1U;
        t_4 = t_5;
    }
    bool _S76 = all_0(uint2 {global_invocation_id_0.x, global_invocation_id_0.y} == make_uint2 (0U));
    if(_S76)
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
            uint _S77 = (fcptQueueCountLoad((bin_2)));
            uint groups_0 = start_2 + (_S77 + 63U) / 64U;
            uint bin_4 = bin_2 + 1U;
            bin_2 = bin_4;
            start_2 = groups_0;
        }
        fcptQueueDispatchStore(((U32_min((start_2), (65535U)))), ((start_2 + 65534U) / 65535U), (1U));
    }
    return;
}

static __device__ FKHit Hit_x24init_0(float2  uv_0, uint instance_index_0, uint triangle_index_0, uint is_point_light_0, float distance_0)
{
    FKHit _S78;
    (&_S78)->uv = uv_0;
    (&_S78)->instance_index = instance_index_0;
    (&_S78)->triangle_index = triangle_index_0;
    (&_S78)->is_point_light = is_point_light_0;
    (&_S78)->distance = distance_0;
    return _S78;
}

static __device__ Domain Domain_x24init_0(float3  x0_0, float3  x1_0, FKHit * hit_0, float width_0, float spread_0)
{
    Domain _S79;
    (&_S79)->x0 = x0_0;
    (&_S79)->x1 = x1_0;
    (&_S79)->hit = *hit_0;
    (&_S79)->width = width_0;
    (&_S79)->spread = spread_0;
    return _S79;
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
    bool _S80 = all_1((a_0->x0) == (b_0->x0));
    bool _S81;
    if(_S80)
    {
        _S81 = ((&a_0->hit)->instance_index) == ((&b_0->hit)->instance_index);
    }
    else
    {
        _S81 = false;
    }
    if(_S81)
    {
        _S81 = ((&a_0->hit)->triangle_index) == ((&b_0->hit)->triangle_index);
    }
    else
    {
        _S81 = false;
    }
    if(_S81)
    {
        _S81 = all_0(((&a_0->hit)->uv) == ((&b_0->hit)->uv));
    }
    else
    {
        _S81 = false;
    }
    return _S81;
}

static __device__ bool temporalJob_0(int2  p_4, uint t_6, ShiftJob * job_2, bool target_1)
{
    bool _S82 = t_6 > 1U;
    bool _S83;
    if(_S82)
    {
        _S83 = true;
    }
    else
    {
        uint2  _S84 = (fcptRenderSize());
        int2  _S85 = make_int2 ((int)_S84.x, (int)_S84.y);
        _S83 = any_0(p_4 >= _S85);
    }
    if(_S83)
    {
        _S83 = true;
    }
    else
    {
        bool _S86 = (fcptSceneUnchanged());
        _S83 = _S86;
    }
    if(_S83)
    {
        return false;
    }
    int2  _S87 = (fcptLoadTemporalNeighbor((p_4)));
    bool _S88 = (_S87.x) < int(0);
    if(_S88)
    {
        return false;
    }
    bool _S89 = t_6 == 0U;
    if(_S89)
    {
        Reservoir _S90 = (fcptLoadReservoirPrevious((_S87)));
        job_2->r = _S90;
        bool _S91 = ((&job_2->r)->w) > 0.0f;
        if(_S91)
        {
            bool _S92 = !target_1;
            if(_S92)
            {
                _S83 = true;
            }
            else
            {
                bool _S93 = (fcptStoredDomainInitial((p_4), ((&job_2->r)->seed), (&job_2->dom)));
                _S83 = _S93;
            }
        }
        else
        {
            _S83 = false;
        }
        return _S83;
    }
    Reservoir _S94 = (fcptLoadReservoirInitial((p_4)));
    job_2->r = _S94;
    bool _S95 = !target_1;
    if(_S95)
    {
        bool _S96 = (fcptPreviousScenes());
        _S83 = _S96;
    }
    else
    {
        _S83 = false;
    }
    if(_S83)
    {
        return ((&job_2->r)->w) > 0.0f;
    }
    Domain _S97 = (fcptPreviousDomain((_S87), ((&job_2->r)->seed)));
    job_2->dom = _S97;
    float3  _S98 = make_float3 (0.0f);
    FKHit _S99 = Hit_x24init_0(make_float2 (0.0f), 0U, 0U, 0U, 0.0f);
    Domain _S100 = Domain_x24init_0(_S98, _S98, &_S99, 0.0f, 0.0f);
    Domain own_0 = _S100;
    bool _S101 = ((&job_2->r)->w) > 0.0f;
    if(_S101)
    {
        bool _S102 = (fcptPreviousScenes());
        if(_S102)
        {
            _S83 = true;
        }
        else
        {
            bool _S103 = (fcptStoredDomainInitial((p_4), ((&job_2->r)->seed), (&own_0)));
            if(_S103)
            {
                Domain _S104 = job_2->dom;
                Domain _S105 = own_0;
                bool _S106 = sameDomain_0(&_S104, &_S105);
                _S83 = _S106;
            }
            else
            {
                _S83 = false;
            }
            _S83 = !_S83;
        }
    }
    else
    {
        _S83 = false;
    }
    return _S83;
}

static __device__ void temporalBins_0(int2  p_5, FixedArray<uint, 3>  * _S107)
{
    FixedArray<uint, 3>  _S108 = { {
        40U, 40U, 40U
    } };
    FixedArray<uint, 3>  bins_2;
    bins_2[int(0)] = 40U;
    bins_2[int(1)] = 40U;
    bins_2[int(2)] = 40U;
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
        ShiftJob _S109 = (ShiftJob{});
        ShiftJob job_3 = _S109;
        bool _S110 = temporalJob_0(p_5, t_7, &job_3, false);
        if(_S110)
        {
            Reservoir _S111 = (&job_3)->r;
            uint _S112 = shiftBin_0(&_S111);
            bins_2[t_7] = _S112;
        }
        uint t_8 = t_7 + 1U;
        t_7 = t_8;
    }
    *_S107 = bins_2;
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
        uint _S113 = (*bins_3)[t_9];
        bool _S114 = ((*bins_3)[t_9]) < 40U;
        if(_S114)
        {
            uint _S115 = (fcptQueueCountAdd((_S113), (1U)));
        }
        uint t_10 = t_9 + 1U;
        t_9 = t_10;
    }
    return;
}

static __device__ float2  pixelOf_0(float3  position_0, bool previous_0)
{
    float2  _S116 = (fcptPixelOf((position_0), (previous_0)));
    return _S116;
}

static __device__ bool previousValid_0(int2  q_1)
{
    bool _S117 = all_0(q_1 >= make_int2 (int(0)));
    bool _S118;
    if(_S117)
    {
        uint2  _S119 = (fcptRenderSize());
        int2  _S120 = make_int2 ((int)_S119.x, (int)_S119.y);
        _S118 = all_0(q_1 < _S120);
    }
    else
    {
        _S118 = false;
    }
    if(_S118)
    {
        uint4  _S121 = (fcptReservoirPrevious((q_1), (0U)));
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

static __device__ int2  temporalNeighbor_0(int2  p_6, Domain * dom_2, uint seed_1)
{
    bool _S122 = previousValid_0(p_6);
    bool _S123;
    if(_S122)
    {
        Domain _S124 = (fcptPreviousDomain((p_6), (seed_1)));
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
        return p_6;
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
    int2  _S141 = p_6 + _S132;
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

static __device__ int2  sampleNeighbor_0(int2  p_7, uint seed_2)
{
    bool _S150 = (fcptSceneUnchanged());
    if(_S150)
    {
        int2  _S151 = make_int2 (int(-1));
        bool _S152 = previousValid_0(p_7);
        int2  _S153 = _slang_select(_S152, p_7,_S151);
        return _S153;
    }
    float3  _S154 = make_float3 (0.0f);
    FKHit _S155 = Hit_x24init_0(make_float2 (0.0f), 0U, 0U, 0U, 0.0f);
    Domain _S156 = Domain_x24init_0(_S154, _S154, &_S155, 0.0f, 0.0f);
    Domain dom_3 = _S156;
    uint2  _S157 = (fcptRenderSize());
    int2  _S158 = make_int2 ((int)_S157.x, (int)_S157.y);
    bool _S159 = any_0(p_7 >= _S158);
    bool _S160;
    if(_S159)
    {
        _S160 = true;
    }
    else
    {
        bool _S161 = (fcptStoredDomainInitial((p_7), (seed_2), (&dom_3)));
        _S160 = !_S161;
    }
    if(_S160)
    {
        return make_int2 (int(-1));
    }
    Domain _S162 = dom_3;
    int2  _S163 = temporalNeighbor_0(p_7, &_S162, seed_2);
    return _S163;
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
    FKRay _S164;
    (&_S164)->origin = origin_0;
    (&_S164)->unit_direction = unit_direction_0;
    return _S164;
}

static __device__ float3  skyRadiance_0(float3  origin_1, FKSurface * surface_0, bool is_inside_1, float3  dir_1, ShadowContext * context_0, uint random_state_0)
{
    bool _S165 = wrongSide_0(is_inside_1, false, dir_1, surface_0->geometry_n);
    bool _S166 = is_inside_1 != _S165;
    float _S167 = surface_0->geometry_offset;
    float3  _S168 = surface_0->smooth_n;
    float3  _S169 = - surface_0->smooth_n;
    float3  _S170 = _slang_select(_S166, _S169,_S168);
    FKRay _S171 = Ray_x24init_0(origin_1 + make_float3 (_S167) * _S170, dir_1);
    bool _S172 = (dot_0(context_0->side, dir_1)) > 0.0f;
    float3  _S173 = (fcptEnvMapSample((dir_1), (0U), (3U)));
    float3  _S174 = context_0->extinction_behind;
    float3  _S175 = context_0->extinction_front;
    float3  _S176 = _slang_select(_S172, _S175,_S174);
    uint _S177 = context_0->fillings.x;
    uint _S178 = context_0->fillings.y;
    uint _S179 = _slang_select(_S172, _S178,_S177);
    uint _S180 = context_0->depth;
    uint _S181 = context_0->lobe;
    bool _S182 = context_0->surface;
    bool _S183;
    if(_S182)
    {
        _S183 = !context_0->fiber;
    }
    else
    {
        _S183 = false;
    }
    float _S184 = context_0->length;
    float _S185 = context_0->width;
    FKHit _S186 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    float3  _S187 = (fcptShadowTransmittanceIn((_S171), (4.294967296e+09f), (_S176), (_S179), (random_state_0), (_S180), (_S181), (_S183), (_S184), (_S185), (_S186), (_S186)));
    return _S173 * _S187;
}

static __device__ uint searchCDF_0(uint2  start_4, uint2  step_0, uint count_1, float u_0)
{
    uint _S188 = count_1 - 1U;
    uint low_0 = 0U;
    uint high_0 = _S188;
    for(;;)
    {
        if(low_0 < high_0)
        {
        }
        else
        {
            break;
        }
        uint _S189 = (low_0 + high_0) / 2U;
        float4  _S190 = (fcptEnvironmentCdf((start_4 + step_0 * make_uint2 (_S189))));
        bool _S191 = (_S190.x) > u_0;
        if(_S191)
        {
            high_0 = _S189;
        }
        else
        {
            uint _S192 = _S189 + 1U;
            low_0 = _S192;
        }
    }
    return low_0;
}

static __device__ float3  skyFrame_0(float3  dir_2)
{
    float3  _S193 = make_float3 (- dir_2.x, dir_2.z, dir_2.y);
    bool _S194 = ((true));
    float3  _S195 = _slang_select(_S194, _S193,dir_2);
    return _S195;
}

__device__ float shadowLength(float3  shadow_0)
{
    return length_0(shadow_0) * 0.99989998340606689f;
}

static __device__ float3  lightTransmittance_0(float3  origin_2, float3  smooth_n_0, float geometry_offset_0, float3  light_dir_0, ShadowContext * context_1, uint random_state_1, FKHit * light_0)
{
    float3  _S196 = ((((light_dir_0)) * make_float3(rnorm3df(((light_dir_0)).x, ((light_dir_0)).y, ((light_dir_0)).z))));
    bool _S197 = (dot_0(smooth_n_0, _S196)) < 0.0f;
    if(_S197)
    {
        return make_float3 (0.0f);
    }
    float3  _S198 = make_float3 (geometry_offset_0) * smooth_n_0;
    float3  _S199 = origin_2 + _S198;
    FKRay _S200 = Ray_x24init_0(_S199, _S196);
    bool _S201 = (dot_0(context_1->side, light_dir_0 + _S198)) > 0.0f;
    float _S202 = shadowLength(light_dir_0);
    float3  _S203 = context_1->extinction_behind;
    float3  _S204 = context_1->extinction_front;
    float3  _S205 = _slang_select(_S201, _S204,_S203);
    uint _S206 = context_1->fillings.x;
    uint _S207 = context_1->fillings.y;
    uint _S208 = _slang_select(_S201, _S207,_S206);
    uint _S209 = context_1->depth;
    uint _S210 = context_1->lobe;
    bool _S211 = context_1->surface;
    bool _S212;
    if(_S211)
    {
        _S212 = !context_1->fiber;
    }
    else
    {
        _S212 = false;
    }
    float _S213 = context_1->length;
    float _S214 = context_1->width;
    FKHit _S215;
    if(context_1->fiber)
    {
        _S215 = context_1->own;
    }
    else
    {
        _S215 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    }
    float3  _S216 = (fcptShadowTransmittanceIn((_S200), (_S202), (_S205), (_S208), (random_state_1), (_S209), (_S210), (_S212), (_S213), (_S214), (_S215), (*light_0)));
    return _S216;
}

__device__ float sine(float c_0)
{
    return (F32_sqrt(((F32_max((1.0f - c_0 * c_0), (0.0f))))));
}

__device__ float cosSubClamped(float sin_a_0, float cos_a_0, float sin_b_0, float cos_b_0)
{
    float _S217 = cos_a_0 * cos_b_0 + sin_a_0 * sin_b_0;
    bool _S218 = cos_a_0 > cos_b_0;
    float _S219 = _slang_select(_S218, 1.0f,_S217);
    return _S219;
}

__device__ float importance(LightNode node_0, float3  p_8, float3  normal_0)
{
    float3  _S220 = (node_0.low + node_0.high) * make_float3 (0.5f);
    float3  _S221 = node_0.high - node_0.low;
    float3  _S222 = p_8 - _S220;
    float3  _S223 = ((((_S222)) * make_float3(rnorm3df(((_S222)).x, ((_S222)).y, ((_S222)).z))));
    float _S224 = dot_0(_S222, _S222);
    float _S225 = dot_0(_S221, _S221) / 4.0f;
    float _S226 = (F32_abs((dot_0(node_0.w, _S223))));
    float _S227 = sine(node_0.cos_theta_o);
    float _S228 = (F32_sqrt(((F32_max((1.0f - _S225 / _S224), (0.0f))))));
    bool _S229 = _S224 < _S225;
    float _S230 = _slang_select(_S229, -1.0f,_S228);
    float _S231 = sine(_S230);
    float _S232 = sine(_S226);
    float _S233 = cosSubClamped(_S232, _S226, _S227, node_0.cos_theta_o);
    float _S234 = sine(_S226);
    float _S235 = _S234 * node_0.cos_theta_o - _S226 * _S227;
    bool _S236 = _S226 > (node_0.cos_theta_o);
    float _S237 = _slang_select(_S236, 0.0f,_S235);
    float _S238 = cosSubClamped(_S237, _S233, _S231, _S230);
    bool _S239 = _S238 <= 0.0f;
    if(_S239)
    {
        return 0.0f;
    }
    float _S240 = - dot_0(_S223, normal_0);
    float _S241 = node_0.phi * _S238 / (F32_max((_S224), (length_0(_S221) / 2.0f)));
    float _S242 = sine(_S240);
    float _S243 = cosSubClamped(_S242, _S240, _S231, _S230);
    bool _S244 = (dot_0(normal_0, normal_0)) == 0.0f;
    float _S245 = _slang_select(_S244, 1.0f,_S243);
    return (F32_max((_S241 * _S245), (0.0f)));
}

__device__ __forceinline__ float childShare(LightNode first_0, LightNode second_0, float3  p_9, float3  normal_1, uint child_0)
{
    float _S246 = importance(first_0, p_9, normal_1);
    float _S247 = importance(second_0, p_9, normal_1);
    float2  _S248 = make_float2 (_S246, _S247);
    float _S249 = _slang_vector_get_element(_S248, child_0) / (_S246 + _S247);
    bool _S250 = _slang_vector_get_element(_S248, child_0) > 0.0f;
    float _S251 = _slang_select(_S250, _S249,0.0f);
    return _S251;
}

__device__ float sphereDensity(float3  center_0, float radius_0, float3  p_10)
{
    float3  _S252 = center_0 - p_10;
    float _S253 = radius_0 * radius_0 / dot_0(_S252, _S252);
    bool _S254 = _S253 >= 1.0f;
    if(_S254)
    {
        return 0.07957746833562851f;
    }
    return (1.0f + (F32_sqrt((1.0f - _S253)))) / (6.28318548202514648f * _S253);
}

static __device__ float3  cross_0(float3  left_0, float3  right_0)
{
    float _S255 = left_0.y;
    float _S256 = right_0.z;
    float _S257 = left_0.z;
    float _S258 = right_0.y;
    float _S259 = right_0.x;
    float _S260 = left_0.x;
    return make_float3 (_S255 * _S256 - _S257 * _S258, _S257 * _S259 - _S260 * _S256, _S260 * _S258 - _S255 * _S259);
}

__device__ float solidAngle(float probability_0, float3  normal_2, float3  toward_0)
{
    float _S261 = dot_0(toward_0, toward_0);
    return 2.0f * probability_0 * _S261 * (F32_sqrt((_S261))) / (F32_abs((dot_0(normal_2, toward_0))));
}

static __device__ float lightPdf_0(float3  origin_3, float3  smooth_n_1, float3  start_5, uint j_0, float3  light_point_0)
{
    bool _S262 = j_0 == 4294967295U;
    if(_S262)
    {
        return 0.0f;
    }
    uint4  _S263 = (fcptLightTrail((j_0)));
    uint2  _S264 = uint2 {_S263.x, _S263.y};
    uint n_0 = 0U;
    uint2  trail_0 = _S264;
    float probability_1 = 1.0f;
    for(;;)
    {
        uint4  _S265 = (fcptLightNode((n_0)));
        if((_S265.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S266 = (fcptLightSecond((n_0)));
        uint _S267 = n_0 + 1U;
        LightNode _S268 = (fcptLightBounds((_S267)));
        LightNode _S269 = (fcptLightBounds((_S266)));
        uint _S270 = trail_0.x;
        uint _S271 = _S270 & 1U;
        float _S272 = childShare(_S268, _S269, origin_3, smooth_n_1, _S271);
        float probability_2 = probability_1 * _S272;
        bool _S273 = _S271 == 1U;
        uint _S274 = _slang_select(_S273, _S266,_S267);
        uint _S275 = trail_0.y;
        uint2  _S276 = make_uint2 ((_S270 >> 1U) | (_S275 << 31U), _S275 >> 1U);
        n_0 = _S274;
        trail_0 = _S276;
        probability_1 = probability_2;
    }
    bool _S277 = (fcptSlotLeaf((n_0), (j_0)));
    bool _S278 = !_S277;
    bool _S279;
    if(_S278)
    {
        _S279 = true;
    }
    else
    {
        LightNode _S280 = (fcptLightBounds((n_0)));
        float _S281 = importance(_S280, origin_3, smooth_n_1);
        _S279 = !(_S281 > 0.0f);
    }
    if(_S279)
    {
        _S279 = true;
    }
    else
    {
        bool _S282 = (dot_0(smooth_n_1, smooth_n_1)) > 0.0f;
        if(_S282)
        {
            _S279 = !((dot_0(smooth_n_1, light_point_0 - origin_3)) > 0.0f);
        }
        else
        {
            _S279 = false;
        }
    }
    if(_S279)
    {
        return 0.0f;
    }
    uint4  _S283 = (fcptLightNode((n_0)));
    bool _S284 = (_S283.x) == 2U;
    if(_S284)
    {
        FKLight _S285 = (fcptLight((_S283.y)));
        float _S286 = sphereDensity(_S285.position, _S285.variance, start_5);
        return probability_1 * _S286;
    }
    uint _S287 = _S283.y;
    uint _S288 = (fcptTriangleOffset((_S287)));
    Matrix<float, 3, 3>  _S289 = (fcptWorldTriangle((_S287), (_S288 + _S283.z)));
    float _S290 = solidAngle(probability_1, cross_0(_S289.rows[int(1)] - _S289.rows[int(0)], _S289.rows[int(2)] - _S289.rows[int(0)]), light_point_0 - start_5);
    return _S290;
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
    Random _S291;
    (&_S291)->state = state_0;
    (&_S291)->value = value_0;
    return _S291;
}

__device__ Random pcg(uint state_1)
{
    uint _S292 = hash(state_1);
    float value_1 = float(_S292 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S292, value_1);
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
    uint2  _S293 = (fcptEnvironmentCdfSize());
    uint2  _S294 = _S293 - make_uint2 (1U, 0U);
    float3  _S295 = skyFrame_0(dir_3);
    float2  _S296 = make_float2 ((F32_atan2((- _S295.z), (- _S295.x))) / 6.28318548202514648f + 0.5f, (F32_acos((clamp_1(_S295.y, -1.0f, 1.0f)))) / 3.14159274101257324f);
    float2  _S297 = make_float2 ((float)_S294.x, (float)_S294.y);
    float2  _S298 = _S296 * _S297;
    uint2  _S299 = make_uint2 ((uint)_S298.x, (uint)_S298.y);
    uint2  _S300 = min_0(_S299, _S294 - make_uint2 (1U));
    float4  _S301 = (fcptEnvironmentCdf((_S300)));
    float _S302 = _S301.y;
    uint _S303 = _S294.x;
    float4  _S304 = (fcptEnvironmentCdf((make_uint2 (_S303, _S300.y))));
    float _S305 = _S302 * _S304.y;
    return _S305 * float(_S303 * _S294.y) / (19.73921012878417969f * length_1(float2 {_S295.x, _S295.z}));
}

static __device__ float3  negate_0(float3  x_13)
{
    return - x_13;
}

static __device__ float sign_0(float e_1)
{
    bool _S306 = e_1 < 0.0f;
    float _S307 = _slang_select(_S306, -1.0f,0.0f);
    bool _S308 = e_1 > 0.0f;
    float _S309 = _slang_select(_S308, 1.0f,_S307);
    return _S309;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S310;
    (&_S310)->tangent = tangent_0;
    (&_S310)->alphas = alphas_0;
    return _S310;
}

__device__ float3  tangentToWorld(float3  v_0, float3  n_1)
{
    float3  a_1 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S311 = (F32_abs((dot_0(n_1, a_1)))) > 0.9999847412109375f;
    float3  a_2;
    if(_S311)
    {
        float3  _S312 = make_float3 (1.0f, 0.0f, 0.0f);
        a_2 = _S312;
    }
    else
    {
        a_2 = a_1;
    }
    float3  _S313 = cross_0(n_1, a_2);
    float3  _S314 = ((((_S313)) * make_float3(rnorm3df(((_S313)).x, ((_S313)).y, ((_S313)).z))));
    float3  _S315 = cross_0(n_1, _S314);
    return make_float3 (v_0.x) * _S314 + make_float3 (v_0.y) * n_1 + make_float3 (v_0.z) * _S315;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_0, float3  n_i_0)
{
    float _S316 = material_0.roughness;
    float _S317 = _S316 * _S316;
    bool _S318 = (material_0.anisotropy) == 0.0f;
    bool _S319;
    if(_S318)
    {
        _S319 = true;
    }
    else
    {
        _S319 = !(_S317 > 0.0f);
    }
    if(_S319)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    float3  _S320 = material_0.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_0.tangent));
    float3  _S321 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
    bool _S322 = (dot_0(_S320, _S320)) > 0.0f;
    float3  _S323 = _slang_select(_S322, _S320,_S321);
    float3  _S324 = ((((_S323)) * make_float3(rnorm3df(((_S323)).x, ((_S323)).y, ((_S323)).z))));
    float _S325 = 6.28318548202514648f * material_0.anisotropic_rotation;
    float _S326 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_0.anisotropy))))));
    float _S327 = 1.0f / _S326;
    bool _S328 = (material_0.anisotropy) < 0.0f;
    float _S329 = _slang_select(_S328, _S327,_S326);
    return AnisotropicFrame_x24init_0(_S324 * make_float3 ((F32_cos((_S325)))) + cross_0(n_i_0, _S324) * make_float3 ((F32_sin((_S325)))), make_float2 (_S317 / _S329, _S317 * _S329));
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S330;
    (&_S330)->on = on_0;
    (&_S330)->albedo = albedo_0;
    return _S330;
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
    SheenProfile _S331 = SheenProfile_x24init_0(false, 0.0f);
    float _S332 = rgb_to_greyscale(material_1.sheen);
    bool _S333 = _S332 > 0.0f;
    SheenProfile profile_0;
    if(_S333)
    {
        float _S334 = clamp_1((F32_sqrt(((F32_max((dot_0(n_i_1, v_1)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S335 = (U32_min((uint(_S334)), (22U)));
        float _S336 = (F32_sqrt((0.05000000074505806f)));
        float _S337 = (F32_sqrt((0.00999999977648258f)));
        bool _S338 = (material_1.velvet) > 0.0f;
        float _S339 = _slang_select(_S338, _S337,_S336);
        float _S340 = (clamp_1((F32_sqrt(((F32_max((material_1.sheen_roughness), (0.0f)))))), _S339, 1.0f) - _S339) / (1.0f - _S339) * 23.0f;
        uint _S341 = (U32_min((uint(_S340)), (22U)));
        uint _S342 = _S335 * 24U + _S341;
        float _S343 = _S334 - float(_S335);
        float _S344 = _S340 - float(_S341);
        if(_S338)
        {
            uint _S345 = _S342 + 24U;
            float _S346 = VELVET_ALBEDO_0[_S342] + (VELVET_ALBEDO_0[_S345] - VELVET_ALBEDO_0[_S342]) * _S343;
            uint _S347 = _S342 + 1U;
            float _S348 = VELVET_ALBEDO_0[_S347] + (VELVET_ALBEDO_0[_S345 + 1U] - VELVET_ALBEDO_0[_S347]) * _S343;
            SheenProfile _S349 = SheenProfile_x24init_0(true, _S346 + (_S348 - _S346) * _S344);
            profile_0 = _S349;
        }
        else
        {
            uint _S350 = _S342 + 24U;
            float _S351 = SHEEN_ALBEDO_0[_S342] + (SHEEN_ALBEDO_0[_S350] - SHEEN_ALBEDO_0[_S342]) * _S343;
            uint _S352 = _S342 + 1U;
            float _S353 = SHEEN_ALBEDO_0[_S352] + (SHEEN_ALBEDO_0[_S350 + 1U] - SHEEN_ALBEDO_0[_S352]) * _S343;
            SheenProfile _S354 = SheenProfile_x24init_0(true, (F32_exp((_S351 + (_S353 - _S351) * _S344))));
            profile_0 = _S354;
        }
    }
    else
    {
        profile_0 = _S331;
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
    BSDFLobes _S355;
    (&_S355)->v_dot_h = v_dot_h_0;
    (&_S355)->n_dot_h = n_dot_h_0;
    (&_S355)->refracted = refracted_1;
    (&_S355)->F = F_0;
    (&_S355)->F_greyscale = F_greyscale_0;
    (&_S355)->reflect_weight = reflect_weight_0;
    (&_S355)->diffuse_weight = diffuse_weight_0;
    (&_S355)->refract_weight = refract_weight_0;
    (&_S355)->p_diffuse = p_diffuse_0;
    (&_S355)->p_reflect = p_reflect_0;
    (&_S355)->p_refract = p_refract_0;
    (&_S355)->translucent_share = translucent_share_0;
    (&_S355)->sheen = sheen_0;
    (&_S355)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S355)->view = view_0;
    (&_S355)->tangent = tangent_1;
    (&_S355)->alphas = alphas_1;
    (&_S355)->visible = visible_0;
    (&_S355)->p_toon = p_toon_0;
    (&_S355)->toon = toon_0;
    (&_S355)->toon_a = toon_a_0;
    (&_S355)->toon_s = toon_s_0;
    (&_S355)->toon_b = toon_b_0;
    (&_S355)->toon_glossy = toon_glossy_0;
    (&_S355)->toon_norm = toon_norm_0;
    (&_S355)->toon_view = toon_view_0;
    (&_S355)->toon_axis = toon_axis_0;
    return _S355;
}

__device__ float3  anisotropicLocal(float3  w_0, float3  t_11, float3  n_2)
{
    return make_float3 (dot_0(w_0, t_11), dot_0(w_0, cross_0(n_2, t_11)), dot_0(w_0, n_2));
}

static __device__ float unshared_0(float x_14)
{
    return x_14;
}

__device__ float3  sampleGGXVNDF(float3  Ve_0, float alpha_0, float U1_0, float U2_0)
{
    float3  _S356 = make_float3 (alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z);
    float3  _S357 = ((((_S356)) * make_float3(rnorm3df(((_S356)).x, ((_S356)).y, ((_S356)).z))));
    float _S358 = _S357.x;
    float _S359 = _S357.y;
    float _S360 = _S358 * _S358 + _S359 * _S359;
    float3  _S361 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S362 = make_float3 (- _S359, _S358, 0.0f);
    float _S363 = (rsqrtf((_S360)));
    float3  _S364 = _S362 * make_float3 (_S363);
    bool _S365 = _S360 > 0.0f;
    float3  _S366 = _slang_select(_S365, _S364,_S361);
    float3  _S367 = cross_0(_S357, _S366);
    float _S368 = (F32_sqrt((U1_0)));
    float _S369 = 6.28318548202514648f * U2_0;
    float _S370 = _S368 * (F32_cos((_S369)));
    float t2_0 = _S368 * (F32_sin((_S369)));
    float _S371 = 0.5f * (1.0f + _S357.z);
    float t2_1 = (1.0f - _S371) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S370 * _S370)))))) + _S371 * t2_0;
    float3  _S372 = make_float3 (_S370) * _S366 + make_float3 (t2_1) * _S367;
    float _S373 = unshared_0(_S370);
    float _S374 = unshared_0(_S370);
    float3  _S375 = _S372 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S373 * _S374 - t2_1 * t2_1))))))) * _S357;
    float3  _S376 = make_float3 (alpha_0 * _S375.x, alpha_0 * _S375.y, (F32_max((0.0f), (_S375.z))));
    float3  _S377 = ((((_S376)) * make_float3(rnorm3df(((_S376)).x, ((_S376)).y, ((_S376)).z))));
    return _S377;
}

__device__ float3  worldToTangent(float3  v_2, float3  n_3)
{
    float3  a_3 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S378 = (F32_abs((dot_0(n_3, a_3)))) > 0.9999847412109375f;
    float3  a_4;
    if(_S378)
    {
        float3  _S379 = make_float3 (1.0f, 0.0f, 0.0f);
        a_4 = _S379;
    }
    else
    {
        a_4 = a_3;
    }
    float3  _S380 = cross_0(n_3, a_4);
    float3  _S381 = ((((_S380)) * make_float3(rnorm3df(((_S380)).x, ((_S380)).y, ((_S380)).z))));
    float3  _S382 = cross_0(n_3, _S381);
    return make_float3 (dot_0(v_2, _S381), dot_0(v_2, n_3), dot_0(v_2, _S382));
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_3, float3  n_i_2, float alpha_1, AnisotropicFrame frame_0, uint * random_state_2)
{
    Random _S383 = pcg(*random_state_2);
    Random _S384 = pcg(_S383.state);
    *random_state_2 = _S384.state;
    float _S385 = frame_0.alphas.x;
    bool _S386 = _S385 > 0.0f;
    if(_S386)
    {
        float3  _S387 = anisotropicLocal(v_3, frame_0.tangent, n_i_2);
        float _S388 = frame_0.alphas.y;
        float3  _S389 = make_float3 (_S385 * _S387.x, _S388 * _S387.y, _S387.z);
        float3  _S390 = ((((_S389)) * make_float3(rnorm3df(((_S389)).x, ((_S389)).y, ((_S389)).z))));
        float3  _S391 = sampleGGXVNDF(_S390, 1.0f, _S383.value, _S384.value);
        float3  _S392 = make_float3 (_S385 * _S391.x, _S388 * _S391.y, _S391.z);
        float3  _S393 = ((((_S392)) * make_float3(rnorm3df(((_S392)).x, ((_S392)).y, ((_S392)).z))));
        return make_float3 (_S393.x) * frame_0.tangent + make_float3 (_S393.y) * cross_0(n_i_2, frame_0.tangent) + make_float3 (_S393.z) * n_i_2;
    }
    float3  _S394 = worldToTangent(v_3, n_i_2);
    float3  _S395 = sampleGGXVNDF(float3 {_S394.x, _S394.z, _S394.y}, alpha_1, _S383.value, _S384.value);
    float3  _S396 = float3 {_S395.x, _S395.z, _S395.y};
    float3  _S397 = tangentToWorld(_S396, n_i_2);
    return _S397;
}

__device__ float3  sampledHalf(float3  in_dir_0, float3  n_4, BSDFMaterial material_2, uint random_state_3, AnisotropicFrame frame_1)
{
    uint state_2 = random_state_3;
    float3  _S398 = negate_0(in_dir_0);
    float _S399 = sign_0(dot_0(n_4, _S398));
    float _S400 = material_2.roughness;
    float3  _S401 = sampleHalfVector(_S398, n_4 * make_float3 (_S399), _S400 * _S400, frame_1, &state_2);
    return _S401;
}

__device__ float3  refractedHalf(float3  in_dir_1, float3  out_dir_0, float3  n_5, float eta_i_0, float eta_o_0)
{
    float3  _S402 = negate_0(in_dir_1);
    float3  _S403 = negate_0(make_float3 (eta_i_0) * _S402 + make_float3 (eta_o_0) * out_dir_0);
    float3  _S404 = ((((_S403)) * make_float3(rnorm3df(((_S403)).x, ((_S403)).y, ((_S403)).z))));
    float _S405 = sign_0(dot_0(n_5, _S402));
    float _S406 = sign_0(dot_0(_S403, n_5 * make_float3 (_S405)));
    return _S404 * make_float3 (_S406);
}

__device__ float3  reflectedHalf(float3  in_dir_2, float3  out_dir_1)
{
    float3  _S407 = negate_0(in_dir_2);
    float3  _S408 = _S407 + out_dir_1;
    float3  _S409 = ((((_S408)) * make_float3(rnorm3df(((_S408)).x, ((_S408)).y, ((_S408)).z))));
    return _S409;
}

static __device__ float3  refract_0(float3  i_5, float3  n_6, float eta_0)
{
    float _S410 = dot_0(n_6, i_5);
    float _S411 = 1.0f - eta_0 * eta_0 * (1.0f - _S410 * _S410);
    if(_S411 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_5 - make_float3 (eta_0 * _S410 + (F32_sqrt((_S411)))) * n_6;
}

__device__ float fresnel(float cos_theta_0, float eta_i_1, float eta_o_1)
{
    float _S412 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S413 = eta_i_1 / eta_o_1 * _S412;
    bool _S414 = _S413 < 1.0f;
    float kr_0;
    if(_S414)
    {
        float _S415 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S413 * _S413))))));
        bool _S416 = eta_i_1 == eta_o_1;
        float _S417 = _slang_select(_S416, cos_theta_0,_S415);
        float _S418 = eta_o_1 * cos_theta_0;
        float _S419 = eta_i_1 * _S417;
        float _S420 = (_S418 - _S419) / (_S418 + _S419);
        float _S421 = eta_i_1 * cos_theta_0;
        float _S422 = eta_o_1 * _S417;
        float _S423 = (_S421 - _S422) / (_S421 + _S422);
        float _S424 = (_S420 * _S420 + _S423 * _S423) / 2.0f;
        kr_0 = _S424;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

static __device__ float3  mix_0(float3  e1_0, float3  e2_0, float e3_0)
{
    return e1_0 * make_float3 (1.0f - e3_0) + e2_0 * make_float3 (e3_0);
}

static __device__ float3  reflect_0(float3  i_6, float3  n_7)
{
    return i_6 - make_float3 (2.0f * dot_0(n_7, i_6)) * n_7;
}

__device__ float smithG1(float alpha_2, float n_dot_x_0)
{
    float _S425 = alpha_2 * alpha_2;
    float _S426 = 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S425 + (1.0f - _S425) * n_dot_x_0 * n_dot_x_0))));
    bool _S427 = alpha_2 > 0.0f;
    float _S428 = _slang_select(_S427, _S426,1.0f);
    return _S428;
}

__device__ float anisotropicG1(float3  w_1, float2  alphas_2)
{
    float _S429 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S429 / (_S429 + length_0(make_float3 (alphas_2.x * w_1.x, alphas_2.y * w_1.y, _S429)));
}

__device__ float anisotropicD(float3  h_0, float2  alphas_3)
{
    float _S430 = alphas_3.x;
    float _S431 = h_0.x / _S430;
    float _S432 = alphas_3.y;
    float _S433 = h_0.y / _S432;
    float _S434 = h_0.z;
    float _S435 = _S431 * _S431 + _S433 * _S433 + _S434 * _S434;
    return 1.0f / (F32_max((3.14159274101257324f * _S430 * _S432 * _S435 * _S435), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ BSDFLobes bsdfLobes(float3  in_dir_3, float3  v_4, float3  n_i_3, float3  ggx_n_0, BSDFMaterial material_3, float eta_i_2, float eta_o_2, AnisotropicFrame frame_2, SheenProfile sheen_profile_0)
{
    float _S436 = dot_0(ggx_n_0, v_4);
    float _S437 = dot_0(n_i_3, ggx_n_0);
    float _S438 = eta_i_2 / eta_o_2;
    float3  _S439 = refract_0(in_dir_3, ggx_n_0, _S438);
    float3  _S440 = ((((_S439)) * make_float3(rnorm3df(((_S439)).x, ((_S439)).y, ((_S439)).z))));
    float _S441 = (F32_min(((F32_sqrt((material_3.specular_level))) * (F32_abs((eta_i_2 - eta_o_2))) / (eta_i_2 + eta_o_2)), (0.9999847412109375f)));
    float _S442 = _S441 * _S441;
    float _S443 = (1.0f + _S441) / (1.0f - _S441);
    float _S444 = (F32_abs((_S436)));
    bool _S445 = eta_i_2 > eta_o_2;
    float _S446 = _slang_select(_S445, _S443,1.0f);
    float _S447 = _slang_select(_S445, 1.0f,_S443);
    float _S448 = fresnel(_S444, _S446, _S447);
    bool _S449 = (eta_i_2 * eta_i_2 * (1.0f - _S436 * _S436)) >= (eta_o_2 * eta_o_2);
    float3  _S450 = material_3.specular_tint * make_float3 (_S442);
    float3  _S451 = _S450 + (make_float3 (1.0f) - _S450) * make_float3 (_S448 - _S442) / make_float3 (1.0f - _S442);
    float3  _S452 = make_float3 (1.0f);
    float3  _S453 = _slang_select(_S449, _S452,_S451);
    float3  _S454 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  view_1;
    float3  scale_1;
    if(sheen_profile_0.on)
    {
        float _S455 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S456 = make_float3 (1.0f) - material_3.sheen * make_float3 (_S455);
        float _S457 = rgb_to_greyscale(material_3.sheen);
        float _S458 = _S457 * _S455;
        float3  _S459 = material_3.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S458;
        sheen_1 = _S459;
        view_1 = v_4;
        scale_1 = _S456;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S454;
        view_1 = _S454;
        scale_1 = _S452;
    }
    float _S460 = material_3.toon.x;
    bool _S461 = _S460 < 0.0f;
    float _S462 = (F32_abs((_S460)));
    bool _S463 = _S462 > 0.0f;
    float toon_component_0;
    float toon_a_1;
    float toon_s_1;
    float toon_b_1;
    float toon_norm_1;
    float toon_view_1;
    float3  toon_1;
    float3  toon_axis_1;
    bool _S464;
    if(_S463)
    {
        float _S465 = (F32_min((_S462), (1.0f)));
        float3  scale_2 = scale_1 * make_float3 (1.0f - _S465);
        float _S466 = rgb_to_greyscale(material_3.albedo);
        float _S467 = _S465 * _S466;
        float3  _S468 = make_float3 (_S465) * material_3.albedo;
        float toon_a_2 = clamp_1(material_3.toon.y / _S460, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
        float toon_s_2 = clamp_1(material_3.toon.z / _S460, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
        float _S469 = (F32_min((toon_a_2 + toon_s_2), (1.57079637050628662f)));
        if(_S461)
        {
            toon_component_0 = 1.0f - (F32_cos(((F32_min((_S469), (toon_a_2))))));
        }
        else
        {
            float _S470 = (F32_sin(((F32_min((_S469), (toon_a_2))))));
            toon_component_0 = _S470 * _S470 / 2.0f;
        }
        bool _S471 = _S469 > toon_a_2;
        if(_S471)
        {
            _S464 = toon_s_2 > 0.0f;
        }
        else
        {
            _S464 = false;
        }
        if(_S464)
        {
            if(_S461)
            {
                float _S472 = (F32_cos((toon_a_2)));
                float _S473 = (F32_cos((_S469)));
                toon_a_1 = (1.0f + toon_a_2 / toon_s_2) * (_S472 - _S473) - ((F32_sin((_S469))) - _S469 * _S473 - ((F32_sin((toon_a_2))) - toon_a_2 * _S472)) / toon_s_2;
            }
            else
            {
                float _S474 = 2.0f * toon_a_2;
                float _S475 = (F32_cos((_S474)));
                float _S476 = 2.0f * _S469;
                float _S477 = (F32_cos((_S476)));
                toon_a_1 = (1.0f + toon_a_2 / toon_s_2) * (_S475 - _S477) / 4.0f - ((F32_sin((_S476))) / 8.0f - _S469 * _S477 / 4.0f - ((F32_sin((_S474))) / 8.0f - toon_a_2 * _S475 / 4.0f)) / toon_s_2;
            }
            float integral_0 = toon_component_0 + toon_a_1;
            toon_component_0 = integral_0;
        }
        float _S478 = 6.28318548202514648f * toon_component_0;
        float _S479 = dot_0(n_i_3, v_4);
        float _S480 = (F32_acos(((F32_min((_S479), (1.0f))))));
        if(_S480 < toon_a_2)
        {
            toon_component_0 = 1.0f;
        }
        else
        {
            toon_component_0 = (F32_max((1.0f - (_S480 - toon_a_2) / (F32_max((toon_s_2), (0.0000152587890625f)))), (0.0f)));
        }
        if(_S461)
        {
            float3  _S481 = make_float3 (2.0f * _S479) * n_i_3 - v_4;
            float3  _S482 = ((((_S481)) * make_float3(rnorm3df(((_S481)).x, ((_S481)).y, ((_S481)).z))));
            scale_1 = _S482;
        }
        else
        {
            scale_1 = n_i_3;
        }
        float _S483 = toon_component_0;
        toon_component_0 = _S467;
        toon_1 = _S468;
        toon_a_1 = toon_a_2;
        toon_s_1 = toon_s_2;
        toon_b_1 = _S469;
        toon_norm_1 = _S478;
        toon_view_1 = _S483;
        toon_axis_1 = scale_1;
        scale_1 = scale_2;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S454;
        toon_a_1 = 0.0f;
        toon_s_1 = 0.0f;
        toon_b_1 = 0.0f;
        toon_norm_1 = 1.0f;
        toon_view_1 = 0.0f;
        toon_axis_1 = n_i_3;
    }
    float3  _S484 = mix_0(_S453, material_3.albedo, material_3.metallic);
    float3  F_1 = _S484 * scale_1;
    float _S485 = rgb_to_greyscale(F_1);
    float3  _S486 = reflect_0(in_dir_3, ggx_n_0);
    float _S487 = material_3.roughness;
    float _S488 = smithG1(_S487 * _S487, (F32_max((dot_0(n_i_3, _S486)), (0.0f))));
    bool _S489 = (frame_2.alphas.x) > 0.0f;
    float G1_l_0;
    if(_S489)
    {
        float3  _S490 = anisotropicLocal(_S486, frame_2.tangent, n_i_3);
        float _S491 = anisotropicG1(_S490, frame_2.alphas);
        G1_l_0 = _S491;
    }
    else
    {
        G1_l_0 = _S488;
    }
    float _S492 = 1.0f - material_3.metallic;
    float3  _S493 = make_float3 ((1.0f - material_3.transmission) * _S492) * (make_float3 (1.0f) - _S453 * make_float3 (G1_l_0)) * scale_1;
    float3  _S494 = make_float3 (material_3.transmission * _S492) * (make_float3 (1.0f) - _S453) * scale_1;
    float _S495 = (F32_max((_S485), (0.0f)));
    float _S496 = rgb_to_greyscale(_S493);
    float _S497 = (F32_max((_S496), (0.0f)));
    float _S498 = rgb_to_greyscale(_S494);
    float _S499 = sign_0(length_0(_S440));
    float _S500 = (F32_max((_S498 * _S499), (0.0f)));
    float _S501 = _S495 + _S497 + _S500 + toon_component_0;
    float _S502 = (F32_min((sheen_component_0), (1.0f)));
    bool _S503 = sheen_component_0 > 0.0f;
    if(_S503)
    {
        _S464 = !(_S501 > 0.0f);
    }
    else
    {
        _S464 = false;
    }
    float _S504 = _slang_select(_S464, 1.0f,_S502);
    float _S505 = (1.0f - _S504) / (F32_max((_S501), (0.0000152587890625f)));
    float _S506 = _S497 * _S505;
    float _S507 = _S495 * _S505;
    float _S508 = _S500 * _S505;
    float visible_1;
    if(_S489)
    {
        float3  _S509 = anisotropicLocal(v_4, frame_2.tangent, n_i_3);
        float _S510 = anisotropicG1(_S509, frame_2.alphas);
        float3  _S511 = anisotropicLocal(ggx_n_0, frame_2.tangent, n_i_3);
        float _S512 = anisotropicD(_S511, frame_2.alphas);
        float _S513 = _S510 * _S512;
        visible_1 = _S513;
    }
    else
    {
        visible_1 = 0.0f;
    }
    return BSDFLobes_x24init_0(_S436, _S437, _S440, F_1, _S485, 1.0f, _S493, _S494, _S506, _S507, _S508, 0.0f, sheen_1, _S504, view_1, frame_2.tangent, frame_2.alphas, visible_1, toon_component_0 * _S505, toon_1, toon_a_1, toon_s_1, toon_b_1, _S461, toon_norm_1, toon_view_1, toon_axis_1);
}

__device__ float translucentShare(BSDFMaterial material_4)
{
    float _S514 = rgb_to_greyscale(material_4.translucent);
    float _S515 = rgb_to_greyscale(material_4.albedo);
    float _S516 = _S514 / (_S515 + _S514);
    bool _S517 = _S514 > 0.0f;
    float _S518 = _slang_select(_S517, _S516,0.0f);
    return _S518;
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float l_dot_h_0, float n_i_dot_v_0, float alpha_3, BSDFLobes lobes_0, float eta_i_3, float eta_o_3)
{
    float _S519 = lobes_0.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S520 = lobes_0.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S521 = 1.0f - lobes_0.translucent_share;
    bool _S522 = n_i_dot_l_0 < 0.0f;
    float _S523 = _slang_select(_S522, lobes_0.translucent_share,_S521);
    float _S524 = _S520 * _S523;
    bool _S525 = (lobes_0.translucent_share) > 0.0f;
    float _S526 = _slang_select(_S525, _S524,_S519);
    bool _S527 = n_i_dot_v_0 > 0.0f;
    float _S528 = _slang_select(_S527, _S526,0.0f);
    return _S528;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_0, float3  n_i_4, float alpha_4, BSDFMaterial material_5, BSDFLobes lobes_1)
{
    bool _S529 = (dot_0(n_i_4, l_0)) < 0.0f;
    float3  _S530 = _slang_select(_S529, material_5.translucent,material_5.albedo);
    float _S531 = 1.0f - lobes_1.translucent_share;
    float _S532 = _slang_select(_S529, lobes_1.translucent_share,_S531);
    float3  _S533 = _S530 / make_float3 (_S532);
    bool _S534 = (lobes_1.translucent_share) > 0.0f;
    float3  _S535 = _slang_select(_S534, _S533,material_5.albedo);
    return lobes_1.diffuse_weight * _S535 / make_float3 (lobes_1.p_diffuse);
}

__device__ float trowbridgeReitz(float alpha_5, float n_dot_h_1)
{
    float _S536 = alpha_5 * alpha_5;
    float _S537 = (1.0f - n_dot_h_1) * (1.0f + n_dot_h_1) + _S536 * n_dot_h_1 * n_dot_h_1;
    return _S536 / (F32_max((3.14159274101257324f * _S537 * _S537), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float n_i_dot_v_1, float alpha_6, BSDFLobes lobes_2)
{
    float _S538 = smithG1(alpha_6, n_i_dot_v_1);
    float _S539 = _S538 * lobes_2.v_dot_h;
    float _S540 = trowbridgeReitz(alpha_6, lobes_2.n_dot_h);
    float _S541 = _S539 * _S540 / n_i_dot_v_1;
    bool _S542 = alpha_6 > 0.0f;
    bool _S543;
    if(_S542)
    {
        _S543 = (lobes_2.v_dot_h) > 0.0f;
    }
    else
    {
        _S543 = false;
    }
    if(_S543)
    {
        _S543 = (lobes_2.n_dot_h) > 0.0f;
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
    bool _S545 = (lobes_2.alphas.x) > 0.0f;
    float pdf_h_0;
    if(_S545)
    {
        float _S546 = lobes_2.visible * lobes_2.v_dot_h / n_i_dot_v_1;
        bool _S547 = (lobes_2.v_dot_h) > 0.0f;
        if(_S547)
        {
            _S543 = (lobes_2.n_dot_h) > 0.0f;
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
        float _S548 = _slang_select(_S543, _S546,0.0f);
        pdf_h_0 = _S548;
    }
    else
    {
        pdf_h_0 = _S544;
    }
    return pdf_h_0;
}

__device__ __forceinline__ float refractPDF(float n_i_dot_l_1, float l_dot_h_1, float n_i_dot_v_2, float alpha_7, BSDFLobes lobes_3, float eta_i_4, float eta_o_4)
{
    float _S549 = vndfPDF(n_i_dot_v_2, alpha_7, lobes_3);
    float _S550 = eta_i_4 * lobes_3.v_dot_h + eta_o_4 * l_dot_h_1;
    float _S551 = lobes_3.p_refract * _S549 * eta_o_4 * eta_o_4 * (F32_abs((l_dot_h_1))) / (_S550 * _S550);
    bool _S552 = eta_i_4 != eta_o_4;
    bool _S553;
    if(_S552)
    {
        _S553 = l_dot_h_1 < 0.0f;
    }
    else
    {
        _S553 = false;
    }
    float _S554 = _slang_select(_S553, _S551,0.0f);
    return _S554;
}

static __device__ float3  sqrt_0(float3  x_15)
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
        *_slang_vector_get_element_ptr(&result_5, i_7) = (F32_sqrt((_slang_vector_get_element(x_15, i_7))));
        i_7 = i_7 + int(1);
    }
    return result_5;
}

__device__ __forceinline__ float3  refractBSDF(float3  l_1, float3  n_i_5, float alpha_8, BSDFMaterial material_6, BSDFLobes lobes_4)
{
    float _S555 = - dot_0(n_i_5, l_1);
    float _S556 = smithG1(alpha_8, (F32_max((_S555), (0.0f))));
    bool _S557 = (lobes_4.alphas.x) > 0.0f;
    float G1_l_1;
    if(_S557)
    {
        float3  _S558 = negate_0(n_i_5);
        float3  _S559 = anisotropicLocal(l_1, lobes_4.tangent, _S558);
        float _S560 = anisotropicG1(_S559, lobes_4.alphas);
        G1_l_1 = _S560;
    }
    else
    {
        G1_l_1 = _S556;
    }
    return lobes_4.refract_weight * make_float3 (G1_l_1) * sqrt_0(material_6.albedo) / make_float3 (lobes_4.p_refract);
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_2, float l_dot_h_2, float n_i_dot_v_3, float alpha_9, BSDFLobes lobes_5, float eta_i_5, float eta_o_5)
{
    float _S561 = lobes_5.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S562 = n_i_dot_l_2 > 0.0f;
    bool _S563;
    if(_S562)
    {
        _S563 = n_i_dot_v_3 > 0.0f;
    }
    else
    {
        _S563 = false;
    }
    float _S564 = _slang_select(_S563, _S561,0.0f);
    return _S564;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  n_i_6, float alpha_10, BSDFMaterial material_7, BSDFLobes lobes_6)
{
    float3  _S565 = l_2 + lobes_6.view;
    float3  _S566 = ((((_S565)) * make_float3(rnorm3df(((_S565)).x, ((_S565)).y, ((_S565)).z))));
    float _S567 = dot_0(n_i_6, _S566);
    float _S568 = (F32_max((dot_0(n_i_6, l_2)), (0.0f)));
    float _S569 = (F32_max((dot_0(n_i_6, lobes_6.view)), (0.0f)));
    float _S570 = 1.0f / (F32_max((material_7.sheen_roughness), (0.05000000074505806f)));
    float _S571 = 1.0f - _S567 * _S567;
    float _S572 = (2.0f + _S570) * (F32_pow(((F32_max((_S571), (0.0f)))), (0.5f * _S570))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S568 + _S569 - _S568 * _S569)), (0.0000152587890625f)));
    bool _S573 = (material_7.velvet) > 0.0f;
    float f_1;
    if(_S573)
    {
        float _S574 = (F32_max((material_7.sheen_roughness), (0.00999999977648258f)));
        float _S575 = _S574 * _S574;
        float _S576 = (F32_max((_S571), (0.0000152587890625f)));
        float _S577 = (F32_exp((- _S567 * _S567 / (_S576 * _S575)))) / (3.14159274101257324f * _S575 * _S576 * _S576) * (F32_min((1.0f), (2.0f * _S567 * (F32_min((_S568), (_S569))) / (F32_max(((F32_abs((dot_0(_S566, lobes_6.view))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S568 * _S569), (0.0000152587890625f)));
        f_1 = _S577;
    }
    else
    {
        f_1 = _S572;
    }
    return lobes_6.sheen * make_float3 (f_1 * _S568 * 2.0f * 3.14159274101257324f / lobes_6.p_sheen_velvet);
}

__device__ __forceinline__ float toonPDF(float n_i_dot_l_3, float l_dot_h_3, float n_i_dot_v_4, float alpha_11, BSDFLobes lobes_7, float eta_i_6, float eta_o_6)
{
    float _S578 = _slang_select(lobes_7.toon_glossy, l_dot_h_3,n_i_dot_l_3);
    float _S579 = (F32_acos((clamp_1(_S578, -1.0f, 1.0f))));
    float _S580;
    if(_S579 < (lobes_7.toon_a))
    {
        _S580 = 1.0f;
    }
    else
    {
        _S580 = (F32_max((1.0f - (_S579 - lobes_7.toon_a) / (F32_max((lobes_7.toon_s), (0.0000152587890625f)))), (0.0f)));
    }
    float _S581 = lobes_7.p_toon * _S580;
    float _S582 = _slang_select(lobes_7.toon_glossy, 1.0f,n_i_dot_l_3);
    float _S583 = _S581 * _S582 / lobes_7.toon_norm;
    bool _S584;
    if(lobes_7.toon_glossy)
    {
        _S584 = true;
    }
    else
    {
        _S584 = n_i_dot_l_3 > 0.0f;
    }
    float _S585 = _slang_select(_S584, _S583,0.0f);
    return _S585;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_3, float3  n_i_7, float alpha_12, BSDFMaterial material_8, BSDFLobes lobes_8)
{
    float _S586 = (F32_max((dot_0(n_i_7, l_3)), (0.0f)));
    float _S587 = _slang_select(lobes_8.toon_glossy, _S586,lobes_8.toon_view);
    return lobes_8.toon * make_float3 (_S587) / make_float3 (lobes_8.p_toon);
}

__device__ __forceinline__ float reflectPDF(float n_i_dot_l_4, float l_dot_h_4, float n_i_dot_v_5, float alpha_13, BSDFLobes lobes_9, float eta_i_7, float eta_o_7)
{
    float _S588 = vndfPDF(n_i_dot_v_5, alpha_13, lobes_9);
    float _S589 = lobes_9.p_reflect * _S588 / (4.0f * lobes_9.v_dot_h);
    bool _S590 = _S588 > 0.0f;
    float _S591 = _slang_select(_S590, _S589,0.0f);
    return _S591;
}

__device__ __forceinline__ float3  reflectBSDF(float3  l_4, float3  n_i_8, float alpha_14, BSDFMaterial material_9, BSDFLobes lobes_10)
{
    float _S592 = dot_0(n_i_8, l_4);
    float _S593 = smithG1(alpha_14, (F32_max((_S592), (0.0f))));
    bool _S594 = (lobes_10.alphas.x) > 0.0f;
    float G1_l_2;
    if(_S594)
    {
        float3  _S595 = anisotropicLocal(l_4, lobes_10.tangent, n_i_8);
        float _S596 = anisotropicG1(_S595, lobes_10.alphas);
        G1_l_2 = _S596;
    }
    else
    {
        G1_l_2 = _S593;
    }
    return make_float3 (lobes_10.reflect_weight * G1_l_2) * lobes_10.F / make_float3 (lobes_10.p_reflect);
}

__device__ __forceinline__ float3  BSDF(float3  in_dir_4, float3  out_dir_2, float3  n_8, BSDFMaterial material_10, float eta_i_8, float eta_o_8, bool refracted_2, uint random_state_4, FixedArray<float3 , 5>  * throughputs_0, FixedArray<float, 5>  * pdfs_0)
{
    float3  ggx_n_1;
    float3  _S597 = negate_0(in_dir_4);
    float _S598 = dot_0(n_8, _S597);
    float _S599 = sign_0(_S598);
    float3  _S600 = n_8 * make_float3 (_S599);
    AnisotropicFrame _S601 = anisotropicFrame(material_10, _S600);
    float _S602 = dot_0(_S600, out_dir_2);
    float _S603 = material_10.roughness;
    float _S604 = _S603 * _S603;
    SheenProfile _S605 = sheenProfile(_S597, _S600, material_10);
    float _S606 = rgb_to_greyscale(material_10.translucent);
    bool _S607 = _S606 > 0.0f;
    bool _S608 = (dot_0(n_8, out_dir_2) * _S598) < 0.0f;
    uint _S609;
    if((F32_abs((material_10.toon.x))) > 0.0f)
    {
        _S609 = 5U;
    }
    else
    {
        _S609 = 4U;
    }
    uint i_8 = 0U;
    for(;;)
    {
        if(i_8 < 5U)
        {
        }
        else
        {
            break;
        }
        float3  _S610 = make_float3 (0.0f);
        (*throughputs_0)[i_8] = _S610;
        (*pdfs_0)[i_8] = 0.0f;
        uint i_9 = i_8 + 1U;
        i_8 = i_9;
    }
    float3  _S611 = make_float3 (0.0f);
    BSDFLobes _S612 = BSDFLobes_x24init_0(0.0f, 0.0f, _S611, _S611, 0.0f, 0.0f, _S611, _S611, 0.0f, 0.0f, 0.0f, 0.0f, _S611, 0.0f, _S611, _S611, make_float2 (0.0f), 0.0f, 0.0f, _S611, 0.0f, 0.0f, 0.0f, false, 1.0f, 0.0f, _S611);
    BSDFLobes lobe_terms_0 = _S612;
    uint half_of_0 = 4294967295U;
    float3  ggx_n_2 = _S611;
    i_8 = 0U;
    for(;;)
    {
        if(i_8 < _S609)
        {
        }
        else
        {
            break;
        }
        uint _S613;
        if(i_8 == 3U)
        {
            _S613 = 4U;
        }
        else
        {
            if(i_8 == 4U)
            {
                _S613 = 6U;
            }
            else
            {
                _S613 = i_8;
            }
        }
        bool _S614 = _S613 == 0U;
        bool _S615;
        if(_S614)
        {
            _S615 = _S607;
        }
        else
        {
            _S615 = false;
        }
        bool _S616;
        if(_S615)
        {
            _S616 = _S608;
        }
        else
        {
            _S616 = _S613 == 1U;
        }
        bool _S617 = _S616 != refracted_2;
        if(_S617)
        {
            ggx_n_1 = ggx_n_2;
            uint i_10 = i_8 + 1U;
            ggx_n_2 = ggx_n_1;
            i_8 = i_10;
            continue;
        }
        uint _S618;
        if(_S613 == 6U)
        {
            _S618 = 0U;
        }
        else
        {
            if(_S613 == 4U)
            {
                _S618 = 2U;
            }
            else
            {
                _S618 = _S613;
            }
        }
        bool _S619 = _S618 != half_of_0;
        uint half_of_1;
        if(_S619)
        {
            bool _S620 = _S618 == 0U;
            if(_S620)
            {
                float3  _S621 = sampledHalf(in_dir_4, n_8, material_10, random_state_4, _S601);
                ggx_n_1 = _S621;
            }
            else
            {
                bool _S622 = _S618 == 1U;
                if(_S622)
                {
                    float3  _S623 = refractedHalf(in_dir_4, out_dir_2, n_8, eta_i_8, eta_o_8);
                    ggx_n_1 = _S623;
                }
                else
                {
                    float3  _S624 = reflectedHalf(in_dir_4, out_dir_2);
                    ggx_n_1 = _S624;
                }
            }
            float3  _S625 = negate_0(in_dir_4);
            BSDFLobes _S626 = bsdfLobes(in_dir_4, _S625, _S600, ggx_n_1, material_10, eta_i_8, eta_o_8, _S601, _S605);
            lobe_terms_0 = _S626;
            float _S627 = translucentShare(material_10);
            (&lobe_terms_0)->translucent_share = _S627;
            half_of_1 = _S618;
        }
        else
        {
            ggx_n_1 = ggx_n_2;
            half_of_1 = half_of_0;
        }
        switch(_S613)
        {
        case 0U:
            {
                float _S628 = diffusePDF(_S602, 0.0f, (F32_abs((_S598))), _S604, lobe_terms_0, eta_i_8, eta_o_8);
                (*pdfs_0)[int(0)] = _S628;
                float3  _S629 = diffuseBSDF(out_dir_2, _S600, _S604, material_10, lobe_terms_0);
                (*throughputs_0)[int(0)] = _S629;
                break;
            }
        case 1U:
            {
                float _S630 = refractPDF(_S602, dot_0(out_dir_2, ggx_n_1), (F32_abs((_S598))), _S604, lobe_terms_0, eta_i_8, eta_o_8);
                (*pdfs_0)[int(1)] = _S630;
                float3  _S631 = refractBSDF(out_dir_2, _S600, _S604, material_10, lobe_terms_0);
                (*throughputs_0)[int(1)] = _S631;
                break;
            }
        case 4U:
            {
                float _S632 = sheenVelvetPDF(_S602, 0.0f, (F32_abs((_S598))), _S604, lobe_terms_0, eta_i_8, eta_o_8);
                (*pdfs_0)[int(3)] = _S632;
                float3  _S633 = sheenVelvetBSDF(out_dir_2, _S600, _S604, material_10, lobe_terms_0);
                (*throughputs_0)[int(3)] = _S633;
                break;
            }
        case 6U:
            {
                float _S634 = toonPDF(_S602, dot_0(out_dir_2, (&lobe_terms_0)->toon_axis), (F32_abs((_S598))), _S604, lobe_terms_0, eta_i_8, eta_o_8);
                (*pdfs_0)[int(4)] = _S634;
                float3  _S635 = toonBSDF(out_dir_2, _S600, _S604, material_10, lobe_terms_0);
                (*throughputs_0)[int(4)] = _S635;
                break;
            }
        default:
            {
                float _S636 = reflectPDF(_S602, 0.0f, (F32_abs((_S598))), _S604, lobe_terms_0, eta_i_8, eta_o_8);
                (*pdfs_0)[int(2)] = _S636;
                float3  _S637 = reflectBSDF(out_dir_2, _S600, _S604, material_10, lobe_terms_0);
                (*throughputs_0)[int(2)] = _S637;
                break;
            }
        }
        half_of_0 = half_of_1;
        uint i_10 = i_8 + 1U;
        ggx_n_2 = ggx_n_1;
        i_8 = i_10;
    }
    i_8 = 0U;
    ggx_n_1 = _S611;
    for(;;)
    {
        if(i_8 < 5U)
        {
        }
        else
        {
            break;
        }
        bool _S638 = ((*pdfs_0)[i_8]) > 0.0f;
        if(_S638)
        {
            float3  f_2 = ggx_n_1 + (*throughputs_0)[i_8] * make_float3 ((*pdfs_0)[i_8]);
            ggx_n_1 = f_2;
        }
        uint i_11 = i_8 + 1U;
        i_8 = i_11;
    }
    return ggx_n_1;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_5, float3  dir_4, FKSurface * surface_1, float2  eta_1, bool is_inside_2, float pdf_0, uint random_state_5, FixedArray<float3 , 5>  * terms_0, FixedArray<float, 5>  * pdfs_1)
{
    bool _S639 = wrongSide_0(is_inside_2, false, dir_4, surface_1->geometry_n);
    float3  _S640 = BSDF(in_dir_5, dir_4, surface_1->smooth_n, surface_1->material, eta_1.x, eta_1.y, _S639, random_state_5, terms_0, pdfs_1);
    float3  _S641 = make_float3 (0.0f);
    uint i_12 = 0U;
    float3  f_3 = _S641;
    for(;;)
    {
        if(i_12 < 5U)
        {
        }
        else
        {
            break;
        }
        bool _S642 = ((*pdfs_1)[i_12]) > 0.0f;
        if(_S642)
        {
            float3  _S643 = (*terms_0)[i_12] * make_float3 ((*pdfs_1)[i_12]) / make_float3 ((*pdfs_1)[i_12] + pdf_0);
            (*terms_0)[i_12] = _S643;
            float3  f_4 = f_3 + (*terms_0)[i_12];
            f_3 = f_4;
        }
        uint i_13 = i_12 + 1U;
        i_12 = i_13;
    }
    return f_3;
}

__device__ float3  skyBSDF(float3  in_dir_6, float3  dir_5, FKSurface surface_2, float2  eta_2, bool is_inside_3, float pdf_1, uint random_state_6)
{
    FKSurface _S644 = surface_2;
    FixedArray<float3 , 5>  terms_1;
    FixedArray<float, 5>  pdfs_2;
    float3  _S645 = skyLobes_0(in_dir_6, dir_5, &_S644, eta_2, is_inside_3, pdf_1, random_state_6, &terms_1, &pdfs_2);
    return _S645;
}

static __device__ SkySample SkySample_x24init_0(float3  dir_6, float3  radiance_0, float3  color_0, uint random_state_7)
{
    SkySample _S646;
    (&_S646)->dir = dir_6;
    (&_S646)->radiance = radiance_0;
    (&_S646)->color = color_0;
    (&_S646)->random_state = random_state_7;
    return _S646;
}

static __device__ __forceinline__ SkySample sampleSky_0(FKRay * ray_0, FKSurface * surface_3, float2  eta_3, bool is_inside_4, uint init_random_state_0, uint lobe_state_0, ShadowContext * context_2)
{
    uint2  _S647 = (fcptEnvironmentCdfSize());
    uint2  _S648 = make_uint2 (1U, 0U);
    uint2  _S649 = _S647 - _S648;
    Random _S650 = pcg(init_random_state_0);
    Random _S651 = pcg(_S650.state);
    Random _S652 = pcg(_S651.state);
    Random _S653 = pcg(_S652.state);
    uint _S654 = _S649.x;
    uint _S655 = searchCDF_0(make_uint2 (_S654, 0U), make_uint2 (0U, 1U), _S649.y, _S650.value);
    uint _S656 = searchCDF_0(make_uint2 (0U, _S655), _S648, _S654, _S651.value);
    float2  _S657 = make_float2 ((float)_S649.x, (float)_S649.y);
    float2  _S658 = (make_float2 (float(_S656), float(_S655)) + make_float2 (_S652.value, _S653.value)) / _S657 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S659 = _S658.y;
    float _S660 = (F32_sin((_S659)));
    float _S661 = _S658.x;
    float3  _S662 = skyFrame_0(make_float3 (_S660 * (F32_cos((_S661))), (F32_cos((_S659))), _S660 * (F32_sin((_S661)))));
    float _S663 = environmentPdf_0(_S662);
    float3  _S664 = skyBSDF(ray_0->unit_direction, _S662, *surface_3, eta_3, is_inside_4, _S663, lobe_state_0);
    bool _S665 = !(_S663 > 0.0f);
    bool _S666;
    if(_S665)
    {
        _S666 = true;
    }
    else
    {
        _S666 = all_1(_S664 == make_float3 (0.0f));
    }
    if(_S666)
    {
        float3  _S667 = make_float3 (0.0f);
        return SkySample_x24init_0(_S662, _S667, _S667, _S653.state);
    }
    float3  _S668 = skyRadiance_0(ray_0->origin, surface_3, is_inside_4, _S662, context_2, _S653.state);
    return SkySample_x24init_0(_S662, _S668, _S664 * _S668, _S653.state);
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
    SampleBSDF _S669 = (fcptConnectHair((surface_4->hair), ((&surface_4->material)->albedo), ((&surface_4->material)->specular_tint), (in_dir_7), (light_1->dir)));
    float3  _S670 = _S669.throughput * make_float3 (_S669.pdf);
    float _S671 = light_1->density;
    float _S672 = 1.0f + _S669.pdf * _S669.pdf / (light_1->density * light_1->density);
    bool _S673;
    if(competing_0)
    {
        _S673 = _S671 > 0.0f;
    }
    else
    {
        _S673 = false;
    }
    float _S674 = _slang_select(_S673, _S672,1.0f);
    return _S670 / make_float3 (_S674) * light_1->radiance;
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_7, float3  radiance_1, float density_0, uint random_state_8)
{
    TreeSample _S675;
    (&_S675)->dir = dir_7;
    (&_S675)->radiance = radiance_1;
    (&_S675)->density = density_0;
    (&_S675)->random_state = random_state_8;
    return _S675;
}

__device__ uint pickChild(LightNode first_1, LightNode second_1, float3  p_11, float3  normal_3, float * pick_0, float * probability_3)
{
    float _S676 = importance(first_1, p_11, normal_3);
    float _S677 = importance(second_1, p_11, normal_3);
    float2  _S678 = make_float2 (_S676, _S677);
    bool _S679 = _S676 == 0.0f;
    bool _S680;
    if(_S679)
    {
        _S680 = _S677 == 0.0f;
    }
    else
    {
        _S680 = false;
    }
    if(_S680)
    {
        return 2U;
    }
    float _S681 = _S676 + _S677;
    bool _S682 = _S677 > 0.0f;
    if(_S682)
    {
        _S680 = (*pick_0 * _S681) >= _S676;
    }
    else
    {
        _S680 = false;
    }
    uint _S683 = uint(_S680);
    float _S684 = (F32_min(((*pick_0 * _S681 - float(_S683) * _S676) / _slang_vector_get_element(_S678, _S683)), (0.99999994039535522f)));
    *pick_0 = _S684;
    float _S685 = *probability_3 * (_slang_vector_get_element(_S678, _S683) / _S681);
    *probability_3 = _S685;
    return _S683;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_12, float u1_0, float u2_0)
{
    float3  _S686 = center_1 - p_12;
    float _S687 = radius_1 * radius_1 / dot_0(_S686, _S686);
    float _S688 = u1_0 * _S687 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S687), (0.0f)))))));
    float _S689 = 2.0f * u1_0;
    bool _S690 = _S687 >= 1.0f;
    float _S691 = _slang_select(_S690, _S689,_S688);
    float _S692 = (F32_sqrt(((F32_max((_S691 * (2.0f - _S691)), (0.0f))))));
    float _S693 = 6.28318548202514648f * u2_0;
    float3  _S694 = make_float3 (_S692 * (F32_cos((_S693))), 1.0f - _S691, _S692 * (F32_sin((_S693))));
    float3  _S695 = ((((_S686)) * make_float3(rnorm3df(((_S686)).x, ((_S686)).y, ((_S686)).z))));
    float3  _S696 = tangentToWorld(_S694, _S695);
    return _S696;
}

__device__ float3  pointLightRadiance(float3  color_1, float intensity_0, float radius_2)
{
    return color_1 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S697 = center_2 - ray_1->origin;
    float _S698 = dot_0(_S697, ray_1->unit_direction);
    float _S699 = dot_0(_S697, _S697) - _S698 * _S698;
    float _S700 = radius_3 * radius_3;
    bool _S701 = _S699 > _S700;
    if(_S701)
    {
        return 4.294967296e+09f;
    }
    float _S702 = (F32_sqrt((_S700 - _S699)));
    float _S703 = _S698 - _S702;
    float _S704 = _S698 + _S702;
    bool _S705 = _S703 > 0.0000152587890625f;
    bool _S706;
    if(_S705)
    {
        _S706 = _S703 < max_len_0;
    }
    else
    {
        _S706 = false;
    }
    if(_S706)
    {
        return _S703;
    }
    bool _S707 = _S704 > 0.0000152587890625f;
    if(_S707)
    {
        _S706 = _S704 < max_len_0;
    }
    else
    {
        _S706 = false;
    }
    if(_S706)
    {
        return _S704;
    }
    return 4.294967296e+09f;
}

static __device__ float3  mul_0(float3  left_1, Matrix<float, 3, 3>  right_1)
{
    float3  result_6;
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
        int i_14 = int(0);
        float sum_0 = 0.0f;
        for(;;)
        {
            if(i_14 < int(3))
            {
            }
            else
            {
                break;
            }
            float sum_1 = sum_0 + _slang_vector_get_element(left_1, i_14) * _slang_vector_get_element(right_1.rows[i_14], j_1);
            i_14 = i_14 + int(1);
            sum_0 = sum_1;
        }
        *_slang_vector_get_element_ptr(&result_6, j_1) = sum_0;
        j_1 = j_1 + int(1);
    }
    return result_6;
}

static __device__ float3  emitted_0(float3  emissive_0, float3  dir_8, float3  n_9)
{
    float _S708 = sign_0(dot_0(- dir_8, n_9));
    float3  _S709 = emissive_0 * make_float3 ((F32_max((_S708), (0.0f))));
    bool _S710 = ((true));
    float3  _S711 = _slang_select(_S710, emissive_0,_S709);
    return _S711;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_2, float3  geometry_n_1, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S712 = pcg(init_random_state_1);
    Random _S713 = pcg(_S712.state);
    Random _S714 = pcg(_S713.state);
    float3  _S715 = make_float3 (0.0f);
    TreeSample _S716 = TreeSample_x24init_0(_S715, _S715, 0.0f, _S714.state);
    TreeSample sample_0 = _S716;
    float3  _S717 = _slang_select(sided_0, _S715,smooth_n_2);
    float3  _S718 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_2;
    float pick_1 = _S712.value;
    float probability_4 = 1.0f;
    uint n_10 = 0U;
    for(;;)
    {
        uint4  _S719 = (fcptLightNode((n_10)));
        if((_S719.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S720 = (fcptLightSecond((n_10)));
        uint _S721 = n_10 + 1U;
        LightNode _S722 = (fcptLightBounds((_S721)));
        LightNode _S723 = (fcptLightBounds((_S720)));
        uint _S724 = pickChild(_S722, _S723, origin_4, _S717, &pick_1, &probability_4);
        bool _S725 = _S724 > 1U;
        if(_S725)
        {
            return sample_0;
        }
        bool _S726 = _S724 == 1U;
        uint _S727 = _slang_select(_S726, _S720,_S721);
        n_10 = _S727;
    }
    bool _S728 = n_10 == 0U;
    bool _S729;
    if(_S728)
    {
        LightNode _S730 = (fcptLightBounds((0U)));
        float _S731 = importance(_S730, origin_4, _S717);
        _S729 = !(_S731 > 0.0f);
    }
    else
    {
        _S729 = false;
    }
    if(_S729)
    {
        return sample_0;
    }
    uint4  _S732 = (fcptLightNode((n_10)));
    FKHit _S733 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    bool _S734 = (_S732.x) == 2U;
    float3  emitter_point_0;
    float3  lift_n_0;
    float3  shadow_1;
    FKHit emitter_0;
    if(_S734)
    {
        FKLight _S735 = (fcptLight((_S732.y)));
        if(sided_0)
        {
            float _S736 = sign_0(dot_0(geometry_n_1, _S735.position - origin_4));
            float3  lift_n_1 = smooth_n_2 * make_float3 (_S736);
            float3  _S737 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            emitter_point_0 = _S737;
            lift_n_0 = lift_n_1;
        }
        else
        {
            emitter_point_0 = _S718;
            lift_n_0 = smooth_n_2;
        }
        bool _S738 = (_S735.variance) == 0.0f;
        if(_S738)
        {
            float3  _S739 = _S735.position - emitter_point_0;
            float3  _S740 = ((((_S739)) * make_float3(rnorm3df(((_S739)).x, ((_S739)).y, ((_S739)).z))));
            (&sample_0)->dir = _S740;
            float3  _S741 = _S735.color * make_float3 (_S735.intensity) / make_float3 (dot_0(_S739, _S739) * probability_4);
            (&sample_0)->radiance = _S741;
            shadow_1 = _S739;
        }
        else
        {
            float3  _S742 = sampleSphere(_S735.position, _S735.variance, emitter_point_0, _S713.value, _S714.value);
            (&sample_0)->dir = _S742;
            float _S743 = sphereDensity(_S735.position, _S735.variance, emitter_point_0);
            float _S744 = probability_4 * _S743;
            (&sample_0)->density = _S744;
            float3  _S745 = pointLightRadiance(_S735.color, _S735.intensity, _S735.variance);
            float3  _S746 = _S745 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S746;
            FKRay _S747 = Ray_x24init_0(emitter_point_0, (&sample_0)->dir);
            float _S748 = raySphere_0(_S735.position, _S735.variance, &_S747, 4.294967296e+09f);
            float3  _S749 = (&sample_0)->dir * make_float3 (_S748);
            shadow_1 = _S749;
        }
        emitter_0 = _S733;
        emitter_point_0 = _S715;
    }
    else
    {
        uint _S750 = _S732.y;
        uint _S751 = (fcptTriangleOffset((_S750)));
        uint _S752 = _S751 + _S732.z;
        Matrix<float, 3, 3>  _S753 = (fcptWorldTriangle((_S750), (_S752)));
        float _S754 = (F32_sqrt((_S713.value)));
        float2  _S755 = make_float2 (_S754 * (1.0f - _S714.value), _S754 * _S714.value);
        float3  _S756 = mul_0(make_float3 (1.0f - _S754, _S755.x, _S755.y), _S753);
        if(sided_0)
        {
            float _S757 = sign_0(dot_0(geometry_n_1, _S756 - origin_4));
            float3  lift_n_2 = smooth_n_2 * make_float3 (_S757);
            float3  _S758 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            emitter_point_0 = _S758;
            lift_n_0 = lift_n_2;
        }
        else
        {
            bool _S759 = !((dot_0(smooth_n_2, _S756 - origin_4)) > 0.0f);
            if(_S759)
            {
                return sample_0;
            }
            emitter_point_0 = _S718;
            lift_n_0 = smooth_n_2;
        }
        FKHit emitter_1 = Hit_x24init_0(_S755, _S750, _S752, 0U, 0.0f);
        float3  _S760 = _S756 - emitter_point_0;
        float3  _S761 = ((((_S760)) * make_float3(rnorm3df(((_S760)).x, ((_S760)).y, ((_S760)).z))));
        (&sample_0)->dir = _S761;
        float _S762 = solidAngle(probability_4, cross_0(_S753.rows[int(1)] - _S753.rows[int(0)], _S753.rows[int(2)] - _S753.rows[int(0)]), _S760);
        (&sample_0)->density = _S762;
        bool _S763 = (fcptShadowFirst());
        bool _S764 = !_S763;
        if(_S764)
        {
            FKSurface _S765 = (fcptLightSurfaceAt((emitter_1), (_S756), (_S714.state), ((&sample_0)->dir), (context_3->depth), (length_0(_S756 - origin_4))));
            (&sample_0)->random_state = _S765.random_state;
            float3  _S766 = emitted_0(_S765.material.emissive, (&sample_0)->dir, _S765.smooth_n);
            float3  _S767 = _slang_select(_S765.skip, _S715,_S766);
            float3  _S768 = _S767 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S768;
        }
        shadow_1 = _S760;
        emitter_0 = emitter_1;
        emitter_point_0 = _S756;
    }
    FKHit _S769 = emitter_0;
    float3  _S770 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, _S714.state, &_S769);
    bool _S771 = (fcptShadowFirst());
    if(_S771)
    {
        _S729 = (emitter_0.instance_index) != 4294967295U;
    }
    else
    {
        _S729 = false;
    }
    if(_S729)
    {
        _S729 = !all_1(_S770 == _S715);
    }
    else
    {
        _S729 = false;
    }
    if(_S729)
    {
        FKSurface _S772 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (_S714.state), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S772.random_state;
        float3  _S773 = emitted_0(_S772.material.emissive, (&sample_0)->dir, _S772.smooth_n);
        float3  _S774 = _slang_select(_S772.skip, _S715,_S773);
        float3  _S775 = _S774 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S775;
    }
    float3  _S776 = (&sample_0)->radiance * _S770;
    bool _S777 = all_1(_S770 == _S715);
    float3  _S778 = _slang_select(_S777, _S715,_S776);
    (&sample_0)->radiance = _S778;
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
    float _S779 = 1.0f / (1.0f + b_1 / a_5 * (b_1 / a_5));
    bool _S780 = b_1 > 0.0f;
    float _S781 = _slang_select(_S780, _S779,1.0f);
    return _S781;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_1, float3  light_point_1)
{
    bool _S782 = vertex_0->none;
    if(_S782)
    {
        return 1.0f;
    }
    uint _S783 = (fcptLightSlot((*hit_1)));
    float _S784 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S783, light_point_1);
    float _S785 = powerHeuristic(vertex_0->pdf, _S784);
    return _S785;
}

static __device__ float3  environment_0(float3  dir_9, uint depth_0, uint lobe_0)
{
    uint2  _S786 = (fcptEnvironmentMapSize());
    bool _S787 = all_0(_S786 > make_uint2 (1U));
    if(_S787)
    {
        float3  _S788 = (fcptEnvMapSample((dir_9), (depth_0), (lobe_0)));
        return _S788;
    }
    float3  _S789 = (fcptAmbient());
    return _S789;
}

static __device__ bool environmentMapped_0()
{
    uint2  _S790 = (fcptEnvironmentCdfSize());
    bool _S791 = !all_0(_S790 > make_uint2 (1U));
    if(_S791)
    {
        return false;
    }
    uint2  _S792 = (fcptEnvironmentMapSize());
    return all_0(_S792 > make_uint2 (1U));
}

static __device__ float escapeWeight_0(float pdf_2, float3  dir_10)
{
    bool _S793 = pdf_2 <= 0.0f;
    bool _S794;
    if(_S793)
    {
        _S794 = true;
    }
    else
    {
        bool _S795 = environmentMapped_0();
        _S794 = !_S795;
    }
    if(_S794)
    {
        return 1.0f;
    }
    float _S796 = environmentPdf_0(dir_10);
    return pdf_2 / (pdf_2 + _S796);
}

static __device__ void restir_duplicates_0(uint3  global_invocation_id_1, uint3  local_invocation_id_0, uint local_invocation_index_3)
{
    uint2  _S797 = uint2 {global_invocation_id_1.x, global_invocation_id_1.y};
    int2  _S798 = make_int2 ((int)_S797.x, (int)_S797.y);
    uint _S799 = previousSeed_0(_S798);
    int y_4 = int(-8);
    uint count_2 = 0U;
    for(;;)
    {
        if(y_4 <= int(8))
        {
        }
        else
        {
            break;
        }
        int x_16 = int(-8);
        for(;;)
        {
            if(x_16 <= int(8))
            {
            }
            else
            {
                break;
            }
            uint _S800 = previousSeed_0(_S798 + make_int2 (x_16, y_4));
            bool _S801 = _S800 == _S799;
            uint _S802 = _slang_select(_S801, 1U,0U);
            uint count_3 = count_2 + _S802;
            int x_17 = x_16 + int(1);
            x_16 = x_17;
            count_2 = count_3;
        }
        int y_5 = y_4 + int(1);
        y_4 = y_5;
    }
    float _S803 = float(count_2 - 1U) / 288.0f;
    bool _S804 = _S799 != 0U;
    float _S805 = _slang_select(_S804, _S803,0.0f);
    fcptStoreDuplication((_S798), (make_uint4 ((F32_asuint((_S805))), 0U, 0U, 0U)));
    return;
}

__device__ uint stream(uint seed_3, uint index_0)
{
    uint _S806 = hash(index_0);
    uint _S807 = hash(seed_3 ^ _S806);
    return _S807;
}

static __device__ float4  asfloat_0(uint4  x_18)
{
    float4  result_7;
    int i_15 = int(0);
    for(;;)
    {
        if(i_15 < int(4))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_7, i_15) = (U32_asfloat((_slang_vector_get_element(x_18, i_15))));
        i_15 = i_15 + int(1);
    }
    return result_7;
}

__device__ void offer(Selection * sel_2, Reservoir candidate_0, float3  weight_0)
{
    float _S808 = rgb_to_greyscale(weight_0);
    bool _S809 = _S808 > 0.0f;
    bool _S810;
    if(_S809)
    {
        _S810 = _S808 < 3.00000000549775576e+38f;
    }
    else
    {
        _S810 = false;
    }
    bool _S811 = !_S810;
    if(_S811)
    {
        return;
    }
    bool _S812 = sel_2->sums;
    if(_S812)
    {
        float3  _S813 = sel_2->color + weight_0;
        sel_2->color = _S813;
        return;
    }
    float _S814 = sel_2->w_sum + _S808;
    sel_2->w_sum = _S814;
    float3  _S815 = sel_2->color + weight_0;
    sel_2->color = _S815;
    Random _S816 = pcg(sel_2->random_state);
    sel_2->random_state = _S816.state;
    bool _S817 = (_S816.value * sel_2->w_sum) <= _S808;
    if(_S817)
    {
        sel_2->r = candidate_0;
    }
    return;
}

__device__ void offerShifted(Selection * sel_3, Reservoir r_3, Shift shifted_0, float mis_0)
{
    Reservoir candidate_1 = r_3;
    float3  _S818 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_1)->f = _S818;
    float _S819 = r_3.jac * shifted_0.jac;
    (&candidate_1)->jac = _S819;
    offer(sel_3, candidate_1, make_float3 (mis_0) * shifted_0.f * make_float3 (r_3.w));
    return;
}

__device__ Reservoir finalize(Selection sel_4, float c_1)
{
    Reservoir r_4 = sel_4.r;
    float _S820 = rgb_to_greyscale((&r_4)->f);
    float _S821 = sel_4.w_sum / _S820;
    bool _S822 = _S820 > 0.0f;
    float _S823 = _slang_select(_S822, _S821,0.0f);
    (&r_4)->w = _S823;
    (&r_4)->c = c_1;
    return r_4;
}

static __device__ uint2  asuint_0(float2  x_19)
{
    uint2  result_8;
    int i_16 = int(0);
    for(;;)
    {
        if(i_16 < int(2))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_8, i_16) = (F32_asuint((_slang_vector_get_element(x_19, i_16))));
        i_16 = i_16 + int(1);
    }
    return result_8;
}

static __device__ void restir_spatial_0(uint3  global_invocation_id_2)
{
    uint2  _S824 = uint2 {global_invocation_id_2.x, global_invocation_id_2.y};
    int2  _S825 = make_int2 ((int)_S824.x, (int)_S824.y);
    float3  _S826 = make_float3 (0.0f);
    FKHit _S827 = Hit_x24init_0(make_float2 (0.0f), 0U, 0U, 0U, 0.0f);
    Domain _S828 = Domain_x24init_0(_S826, _S826, &_S827, 0.0f, 0.0f);
    Domain dom_4 = _S828;
    bool _S829 = (fcptCurrentDomain((_S825), (&dom_4)));
    bool _S830 = !_S829;
    if(_S830)
    {
        Reservoir _S831 = (Reservoir{});
        fcptStoreReservoirPrevious((_S825), (_S831), ((&dom_4)->hit));
        return;
    }
    Reservoir _S832 = (fcptLoadReservoirTemporal((_S825)));
    FixedArray<int2 , 3>  partners_0;
    uint t_12 = 0U;
    uint domains_0 = 0U;
    float count_4 = 0.0f;
    float c_sum_0 = _S832.c;
    for(;;)
    {
        uint _S833 = (fcptRestirNeighbours());
        if(t_12 < _S833)
        {
        }
        else
        {
            break;
        }
        int2  _S834 = partner_0(_S825, t_12);
        partners_0[t_12] = _S834;
        Domain neighbor_0 = _S828;
        bool _S835 = (fcptCurrentDomain((_S834), (&neighbor_0)));
        if(_S835)
        {
            uint domains_1 = domains_0 | (1U << t_12);
            float count_5 = count_4 + 1.0f;
            uint4  _S836 = (fcptReservoirTemporal((_S834), (0U)));
            float c_sum_1 = c_sum_0 + (U32_asfloat((_S836.w)));
            domains_0 = domains_1;
            count_4 = count_5;
            c_sum_0 = c_sum_1;
        }
        uint t_13 = t_12 + 1U;
        t_12 = t_13;
    }
    float _S837 = _S832.c / (F32_max((count_4), (1.0f)));
    float _S838 = rgb_to_greyscale(_S832.f);
    bool _S839 = count_4 == 0.0f;
    float _S840 = _slang_select(_S839, 1.0f,0.0f);
    Selection _S841 = (Selection{});
    Selection sel_5 = _S841;
    uint _S842 = (fcptFrame());
    uint _S843 = hash(_S842);
    uint _S844 = global_invocation_id_2.x;
    uint2  _S845 = (fcptRenderSize());
    uint _S846 = stream(_S843, _S844 + _S845.x * global_invocation_id_2.y);
    uint _S847 = stream(_S846, 195U);
    (&sel_5)->random_state = _S847;
    t_12 = 0U;
    float canonical_mis_0 = _S840;
    for(;;)
    {
        uint _S848 = (fcptRestirNeighbours());
        if(t_12 < _S848)
        {
        }
        else
        {
            break;
        }
        int2  _S849 = partners_0[t_12];
        bool _S850 = ((domains_0 >> t_12) & 1U) != 0U;
        if(_S850)
        {
            Reservoir _S851 = (fcptLoadReservoirTemporal((_S849)));
            uint4  _S852 = (fcptShiftData((_S849), (t_12)));
            float4  _S853 = asfloat_0(_S852);
            uint4  _S854 = (fcptShiftData((_S825), (t_12)));
            float4  _S855 = asfloat_0(_S854);
            float _S856 = (_S851.c + _S837) / c_sum_0;
            bool _S857 = _S838 > 0.0f;
            float canonical_mis_1;
            if(_S857)
            {
                float _S858 = _S856 * _S837 * _S838;
                float _S859 = _S837 * _S838;
                float _S860 = rgb_to_greyscale(float3 {_S855.x, _S855.y, _S855.z});
                float canonical_mis_2 = canonical_mis_0 + _S858 / (_S859 + _S851.c * _S860);
                canonical_mis_1 = canonical_mis_2;
            }
            else
            {
                canonical_mis_1 = canonical_mis_0;
            }
            float _S861 = rgb_to_greyscale(_S851.f);
            float3  _S862 = float3 {_S853.x, _S853.y, _S853.z};
            Shift _S863 = Shift_x24init_0(_S862, _S853.w);
            float _S864 = _S856 * _S851.c * _S861;
            float _S865 = _S851.c * _S861;
            float _S866 = rgb_to_greyscale(_S862);
            offerShifted(&sel_5, _S851, _S863, _S864 / (_S865 + _S837 * _S866));
            canonical_mis_0 = canonical_mis_1;
        }
        uint t_14 = t_12 + 1U;
        t_12 = t_14;
    }
    offerShifted(&sel_5, _S832, Shift_x24init_0(_S832.f, 1.0f), canonical_mis_0);
    Reservoir _S867 = finalize(sel_5, c_sum_0);
    fcptStoreReservoirPrevious((_S825), (_S867), ((&dom_4)->hit));
    fcptStorePreviousLayer((_S825), (5U), (make_uint4 (asuint_0((&(&dom_4)->hit)->uv).x, asuint_0((&(&dom_4)->hit)->uv).y, 0U, 0U)));
    fcptAddColor((_S825), (make_float4 ((&sel_5)->color.x, (&sel_5)->color.y, (&sel_5)->color.z, 0.0f)));
    return;
}

static __device__ uint3  asuint_1(float3  x_20)
{
    uint3  result_9;
    int i_17 = int(0);
    for(;;)
    {
        if(i_17 < int(3))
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

static __device__ void restir_shift_0(uint3  workgroup_id_1, uint local_invocation_index_4)
{
    uint _S868 = queuedShift_0(workgroup_id_1, local_invocation_index_4);
    bool _S869 = _S868 != 4294967295U;
    if(_S869)
    {
        uint2  _S870 = make_uint2 (_S868, _S868 >> 14U) & make_uint2 (16383U);
        int2  _S871 = make_int2 ((int)_S870.x, (int)_S870.y);
        ShiftJob _S872 = (ShiftJob{});
        ShiftJob shift_job_0 = _S872;
        Shift _S873 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
        uint _S874 = _S868 >> 28U;
        bool _S875 = spatialJob_0(_S871, _S874, &shift_job_0, true);
        Shift shifted_1;
        if(_S875)
        {
            Domain _S876 = (&shift_job_0)->dom;
            Reservoir _S877 = (&shift_job_0)->r;
            Shift _S878 = passShift_0(&_S876, &_S877);
            shifted_1 = _S878;
        }
        else
        {
            shifted_1 = _S873;
        }
        fcptStoreShiftData((_S871), (_S874), (make_uint4 (asuint_1(shifted_1.f).x, asuint_1(shifted_1.f).y, asuint_1(shifted_1.f).z, (F32_asuint((shifted_1.jac))))));
    }
    return;
}

static __device__ void restir_prepass_0(uint3  global_invocation_id_3, uint local_invocation_index_5)
{
    uint2  _S879 = uint2 {global_invocation_id_3.x, global_invocation_id_3.y};
    int2  _S880 = make_int2 ((int)_S879.x, (int)_S879.y);
    FixedArray<uint, 3>  _S881;
    spatialBins_0(_S880, &_S881);
    FixedArray<uint, 3>  _S882 = _S881;
    uint t_15 = 0U;
    for(;;)
    {
        if(t_15 < 3U)
        {
        }
        else
        {
            break;
        }
        bool _S883 = (_S882[t_15]) == 40U;
        if(_S883)
        {
            fcptStoreShiftData((_S880), (t_15), (make_uint4 (0U)));
        }
        uint t_16 = t_15 + 1U;
        t_15 = t_16;
    }
    FixedArray<uint, 3>  _S884 = _S882;
    queueShifts_0(_S880, &_S884, global_invocation_id_3, local_invocation_index_5);
    return;
}

static __device__ void restir_count_0(uint3  global_invocation_id_4, uint local_invocation_index_6)
{
    uint2  _S885 = uint2 {global_invocation_id_4.x, global_invocation_id_4.y};
    int2  _S886 = make_int2 ((int)_S885.x, (int)_S885.y);
    FixedArray<uint, 3>  _S887;
    spatialBins_0(_S886, &_S887);
    FixedArray<uint, 3>  _S888 = _S887;
    countShifts_0(&_S888, local_invocation_index_6);
    return;
}

static __device__ void restir_temporal_shift_0(uint3  workgroup_id_2, uint local_invocation_index_7)
{
    uint _S889 = queuedShift_0(workgroup_id_2, local_invocation_index_7);
    bool _S890 = _S889 != 4294967295U;
    if(_S890)
    {
        uint2  _S891 = make_uint2 (_S889, _S889 >> 14U) & make_uint2 (16383U);
        int2  _S892 = make_int2 ((int)_S891.x, (int)_S891.y);
        ShiftJob _S893 = (ShiftJob{});
        ShiftJob shift_job_1 = _S893;
        Shift _S894 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
        uint _S895 = _S889 >> 28U;
        bool _S896 = temporalJob_0(_S892, _S895, &shift_job_1, true);
        Shift shifted_2;
        if(_S896)
        {
            if(_S895 == 1U)
            {
                Shift _S897 = (fcptShiftPrevious(((&shift_job_1)->dom), ((&shift_job_1)->r)));
                shifted_2 = _S897;
            }
            else
            {
                Domain _S898 = (&shift_job_1)->dom;
                Reservoir _S899 = (&shift_job_1)->r;
                Shift _S900 = passShift_0(&_S898, &_S899);
                shifted_2 = _S900;
            }
        }
        else
        {
            shifted_2 = _S894;
        }
        fcptStoreTemporalShift((_S892), (_S895), (make_uint4 (asuint_1(shifted_2.f).x, asuint_1(shifted_2.f).y, asuint_1(shifted_2.f).z, (F32_asuint((shifted_2.jac))))));
    }
    return;
}

static __device__ void restir_temporal_prepass_0(uint3  global_invocation_id_5, uint local_invocation_index_8)
{
    uint2  _S901 = uint2 {global_invocation_id_5.x, global_invocation_id_5.y};
    int2  _S902 = make_int2 ((int)_S901.x, (int)_S901.y);
    FixedArray<uint, 3>  _S903;
    temporalBins_0(_S902, &_S903);
    FixedArray<uint, 3>  _S904 = _S903;
    uint t_17 = 0U;
    for(;;)
    {
        if(t_17 < 2U)
        {
        }
        else
        {
            break;
        }
        bool _S905 = (_S904[t_17]) == 40U;
        if(_S905)
        {
            fcptStoreTemporalShift((_S902), (t_17), (make_uint4 (0U)));
        }
        uint t_18 = t_17 + 1U;
        t_17 = t_18;
    }
    FixedArray<uint, 3>  _S906 = _S904;
    queueShifts_0(_S902, &_S906, global_invocation_id_5, local_invocation_index_8);
    return;
}

static __device__ void restir_temporal_count_0(uint3  global_invocation_id_6, uint local_invocation_index_9)
{
    uint2  _S907 = uint2 {global_invocation_id_6.x, global_invocation_id_6.y};
    int2  _S908 = make_int2 ((int)_S907.x, (int)_S907.y);
    bool _S909 = (fcptSceneUnchanged());
    bool _S910 = !_S909;
    bool _S911;
    if(_S910)
    {
        uint2  _S912 = (fcptRenderSize());
        int2  _S913 = make_int2 ((int)_S912.x, (int)_S912.y);
        _S911 = all_0(_S908 < _S913);
    }
    else
    {
        _S911 = false;
    }
    if(_S911)
    {
        Reservoir _S914 = (fcptLoadReservoirInitial((_S908)));
        int2  _S915 = sampleNeighbor_0(_S908, _S914.seed);
        fcptStoreTemporalNeighbor((_S908), (_S915));
    }
    FixedArray<uint, 3>  _S916;
    temporalBins_0(_S908, &_S916);
    FixedArray<uint, 3>  _S917 = _S916;
    countShifts_0(&_S917, local_invocation_index_9);
    return;
}

static __device__ float interpolate_0(float a_6, float b_2, float t_19)
{
    return a_6 + (b_2 - a_6) * t_19;
}

static __device__ void restir_temporal_0(uint3  global_invocation_id_7)
{
    uint2  _S918 = uint2 {global_invocation_id_7.x, global_invocation_id_7.y};
    int2  _S919 = make_int2 ((int)_S918.x, (int)_S918.y);
    float3  _S920 = make_float3 (0.0f);
    FKHit _S921 = Hit_x24init_0(make_float2 (0.0f), 0U, 0U, 0U, 0.0f);
    Domain _S922 = Domain_x24init_0(_S920, _S920, &_S921, 0.0f, 0.0f);
    Domain dom_5 = _S922;
    bool _S923 = (fcptCurrentDomain((_S919), (&dom_5)));
    bool _S924 = !_S923;
    if(_S924)
    {
        Reservoir _S925 = (Reservoir{});
        fcptStoreReservoirTemporal((_S919), (_S925), ((&dom_5)->hit));
        return;
    }
    Reservoir _S926 = (fcptLoadReservoirInitial((_S919)));
    bool _S927 = (fcptSceneUnchanged());
    int2  _S928;
    if(_S927)
    {
        int2  _S929 = sampleNeighbor_0(_S919, _S926.seed);
        _S928 = _S929;
    }
    else
    {
        int2  _S930 = (fcptLoadTemporalNeighbor((_S919)));
        _S928 = _S930;
    }
    bool _S931 = (_S928.x) >= int(0);
    Reservoir r_5;
    if(_S931)
    {
        Reservoir _S932 = (fcptLoadReservoirPrevious((_S928)));
        float _S933 = (F32_min((_S932.c), (20.0f)));
        uint _S934 = (fcptRestirDecorrelation());
        bool _S935 = _S934 == 1U;
        float c_t_0;
        if(_S935)
        {
            uint4  _S936 = (fcptDuplication((_S928)));
            float _S937 = (U32_asfloat((_S936.x)));
            float _S938 = interpolate_0(20.0f, 1.0f, (F32_pow((_S937), (0.10000000149011612f))));
            float _S939 = (F32_min((_S932.c), (_S938)));
            c_t_0 = _S939;
        }
        else
        {
            c_t_0 = _S933;
        }
        bool _S940 = (fcptSceneUnchanged());
        float4  _S941;
        if(_S940)
        {
            _S941 = make_float4 (_S932.f.x, _S932.f.y, _S932.f.z, 1.0f);
        }
        else
        {
            uint4  _S942 = (fcptTemporalShift((_S919), (0U)));
            _S941 = asfloat_0(_S942);
        }
        Domain own_1 = _S922;
        bool _S943;
        if(_S940)
        {
            _S943 = true;
        }
        else
        {
            bool _S944 = (fcptPreviousScenes());
            bool _S945 = !_S944;
            if(_S945)
            {
                _S943 = (_S926.w) > 0.0f;
            }
            else
            {
                _S943 = false;
            }
            if(_S943)
            {
                bool _S946 = (fcptStoredDomainInitial((_S919), (_S926.seed), (&own_1)));
                _S943 = _S946;
            }
            else
            {
                _S943 = false;
            }
            if(_S943)
            {
                Domain _S947 = (fcptPreviousDomain((_S928), (_S926.seed)));
                Domain _S948 = _S947;
                Domain _S949 = own_1;
                bool _S950 = sameDomain_0(&_S948, &_S949);
                _S943 = _S950;
            }
            else
            {
                _S943 = false;
            }
        }
        float4  _S951;
        if(_S943)
        {
            _S951 = make_float4 (_S926.f.x, _S926.f.y, _S926.f.z, 1.0f);
        }
        else
        {
            uint4  _S952 = (fcptTemporalShift((_S919), (1U)));
            _S951 = asfloat_0(_S952);
        }
        float _S953 = rgb_to_greyscale(_S926.f);
        float _S954 = rgb_to_greyscale(_S932.f);
        Selection _S955 = (Selection{});
        Selection sel_6 = _S955;
        uint _S956 = (fcptFrame());
        uint _S957 = hash(_S956);
        uint _S958 = global_invocation_id_7.x;
        uint2  _S959 = (fcptRenderSize());
        uint _S960 = stream(_S957, _S958 + _S959.x * global_invocation_id_7.y);
        uint _S961 = stream(_S960, 194U);
        (&sel_6)->random_state = _S961;
        float _S962 = _S926.c * _S953;
        float4  _S963 = _S951;
        float _S964 = rgb_to_greyscale(float3 {_S963.x, _S963.y, _S963.z});
        float _S965 = _S962 / (_S962 + c_t_0 * _S964);
        float _S966 = c_t_0 * _S954;
        float4  _S967 = _S941;
        float3  _S968 = float3 {_S967.x, _S967.y, _S967.z};
        float _S969 = rgb_to_greyscale(_S968);
        float _S970 = _S966 / (_S966 + _S926.c * _S969);
        float2  _S971 = make_float2 (_S965, _S970);
        offerShifted(&sel_6, _S926, Shift_x24init_0(_S926.f, 1.0f), _S965);
        offerShifted(&sel_6, _S932, Shift_x24init_0(_S968, _S941.w), _S970);
        Reservoir _S972 = finalize(sel_6, _S926.c + c_t_0);
        r_5 = _S972;
    }
    else
    {
        r_5 = _S926;
    }
    fcptStoreReservoirTemporal((_S919), (r_5), ((&dom_5)->hit));
    return;
}

static __device__ void restir_initial_0(uint3  global_invocation_id_8)
{
    uint2  _S973 = uint2 {global_invocation_id_8.x, global_invocation_id_8.y};
    int2  _S974 = make_int2 ((int)_S973.x, (int)_S973.y);
    float3  _S975 = make_float3 (0.0f);
    float2  _S976 = make_float2 (0.0f);
    FKHit _S977 = Hit_x24init_0(_S976, 0U, 0U, 0U, 0.0f);
    Domain _S978 = Domain_x24init_0(_S975, _S975, &_S977, 0.0f, 0.0f);
    Domain dom_6 = _S978;
    bool _S979 = (fcptCurrentDomain((_S974), (&dom_6)));
    bool _S980 = !_S979;
    if(_S980)
    {
        Reservoir _S981 = (Reservoir{});
        fcptStoreReservoirInitial((_S974), (_S981), ((&dom_6)->hit));
        return;
    }
    uint _S982 = (fcptFrame());
    uint _S983 = hash(_S982);
    uint _S984 = global_invocation_id_8.x;
    uint2  _S985 = (fcptRenderSize());
    uint _S986 = stream(_S983, _S984 + _S985.x * global_invocation_id_8.y);
    Selection _S987 = (Selection{});
    Selection initial_0 = _S987;
    uint _S988 = stream(_S986, 193U);
    (&initial_0)->random_state = _S988;
    bool _S989 = (fcptRestirUsed());
    bool _S990 = !_S989;
    (&initial_0)->sums = _S990;
    uint _S991 = stream(_S986, 0U);
    (&(&initial_0)->r)->seed = _S991;
    FKHit _S992 = Hit_x24init_0(_S976, 4294967295U, 0U, 0U, 0.0f);
    uint _S993 = (fcptSamples());
    float _S994 = 1.0f / float(_S993);
    FKHit hit_2 = _S992;
    uint i_18 = 0U;
    for(;;)
    {
        uint _S995 = (fcptSamples());
        if(i_18 < _S995)
        {
        }
        else
        {
            break;
        }
        Reservoir _S996 = (Reservoir{});
        Reservoir r_6 = _S996;
        uint _S997 = stream(_S986, i_18);
        (&r_6)->seed = _S997;
        Domain path_0 = _S978;
        bool _S998 = (fcptStoredDomainInitial((_S974), ((&r_6)->seed), (&path_0)));
        bool _S999 = !_S998;
        if(_S999)
        {
            fcptMissed((_S974), (path_0), (_S994));
            uint i_19 = i_18 + 1U;
            i_18 = i_19;
            continue;
        }
        Domain _S1000 = path_0;
        Reservoir _S1001 = r_6;
        Shift _S1002 = passWalk_0(&_S1000, &_S1001, false, _S994, &initial_0);
        bool _S1003 = ((&(&initial_0)->r)->seed) == ((&r_6)->seed);
        FKHit hit_3;
        if(_S1003)
        {
            FKHit _S1004 = (&path_0)->hit;
            hit_3 = _S1004;
        }
        else
        {
            hit_3 = hit_2;
        }
        hit_2 = hit_3;
        uint i_19 = i_18 + 1U;
        i_18 = i_19;
    }
    float3  _S1005 = (&initial_0)->glow;
    float3  _S1006 = (&initial_0)->color;
    bool _S1007 = (&initial_0)->sums;
    float3  _S1008 = _slang_select(_S1007, _S1006,_S975);
    fcptAddColor((_S974), (make_float4 ((_S1005 + _S1008).x, (_S1005 + _S1008).y, (_S1005 + _S1008).z, 1.0f)));
    Reservoir _S1009 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S974), (_S1009), (hit_2));
    return;
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_3, float3  origin_5, float3  smooth_n_3, float3  start_6)
{
    NEEVertex _S1010;
    (&_S1010)->none = none_0;
    (&_S1010)->pdf = pdf_3;
    (&_S1010)->origin = origin_5;
    (&_S1010)->smooth_n = smooth_n_3;
    (&_S1010)->start = start_6;
    return _S1010;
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
    Vertex _S1011;
    (&_S1011)->rough = rough_0;
    (&_S1011)->lobe = lobe_1;
    (&_S1011)->pdf = pdf_4;
    (&_S1011)->cos = cos_0;
    (&_S1011)->inside = inside_0;
    return _S1011;
}

static __device__ float3  exp_0(float3  x_21)
{
    float3  result_10;
    int i_20 = int(0);
    for(;;)
    {
        if(i_20 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_10, i_20) = (F32_exp((_slang_vector_get_element(x_21, i_20))));
        i_20 = i_20 + int(1);
    }
    return result_10;
}

static __device__ float3  flightWeight_0(float3  scatter_0, float3  extinction_0, float sigma_0, float distance_2, bool scatters_0)
{
    float3  _S1012 = exp_0((make_float3 (sigma_0) - extinction_0) * make_float3 (distance_2));
    float3  _S1013 = scatter_0 * _S1012 / make_float3 (sigma_0);
    float3  _S1014 = _slang_select(scatters_0, _S1013,_S1012);
    return _S1014;
}

static __device__ uint arrivalLobe_0(uint b_3, uint prev_lobe_0)
{
    bool _S1015 = b_3 > 0U;
    uint _S1016 = _slang_select(_S1015, prev_lobe_0,3U);
    return _S1016;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_0, uint depth_1, uint lobe_2, bool surface_5, float length_2, float width_1, FKHit * own_2, bool fiber_0)
{
    ShadowContext _S1017;
    (&_S1017)->extinction_behind = extinction_behind_0;
    (&_S1017)->extinction_front = extinction_front_0;
    (&_S1017)->fillings = fillings_0;
    (&_S1017)->side = side_0;
    (&_S1017)->depth = depth_1;
    (&_S1017)->lobe = lobe_2;
    (&_S1017)->surface = surface_5;
    (&_S1017)->length = length_2;
    (&_S1017)->width = width_1;
    (&_S1017)->own = *own_2;
    (&_S1017)->fiber = fiber_0;
    return _S1017;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1018 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1018)
    {
        return 0.07957746833562851f;
    }
    float _S1019 = g_0 * g_0;
    float _S1020 = 1.0f + _S1019 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1019) * 0.25f * 0.31830987334251404f / (_S1020 * (F32_sqrt((_S1020))));
}

__device__ float3  safeDivide(float3  a_7, float3  b_4)
{
    float3  _S1021 = a_7 / b_4;
    float3  _S1022 = make_float3 (0.0f);
    bool3  _S1023 = b_4 == _S1022;
    float3  _S1024 = _slang_select(_S1023, _S1022,_S1021);
    return _S1024;
}

static __device__ uint insertBits_0(uint e_2, uint newbits_0, uint offset_1, uint count_6)
{
    uint _S1025 = (1U << count_6) - 1U;
    return (e_2 & (~(_S1025 << offset_1))) | ((newbits_0 & _S1025) << offset_1);
}

__device__ Reservoir withEnd(Reservoir r_7, uint end_type_0, uint end_0, float3  f_5)
{
    Reservoir candidate_2 = r_7;
    uint _S1026 = insertBits_0(r_7.path, end_0, 0U, 5U);
    uint _S1027 = insertBits_0(_S1026, end_type_0, 12U, 3U);
    (&candidate_2)->path = _S1027;
    (&candidate_2)->f = f_5;
    return candidate_2;
}

__device__ float survivalProbability(float3  throughput_0, float density_1)
{
    return (F32_min(((F32_max(((F32_max((throughput_0.x), ((F32_max((throughput_0.y), (throughput_0.z)))))) / density_1), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_9)
{
    Random _S1028 = pcg(random_state_9);
    Random _S1029 = pcg(_S1028.state);
    float _S1030 = 1.0f - 2.0f * _S1028.value;
    float _S1031 = (F32_sqrt(((F32_max((1.0f - _S1030 * _S1030), (0.0f))))));
    float _S1032 = 6.28318548202514648f * _S1029.value;
    return make_float3 (_S1031 * (F32_cos((_S1032))), _S1031 * (F32_sin((_S1032))), _S1030);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_11, uint random_state_10, float * pdf_5)
{
    bool _S1033 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1033)
    {
        *pdf_5 = 0.07957746833562851f;
        float3  _S1034 = isotropic_0(random_state_10);
        return _S1034;
    }
    Random _S1035 = pcg(random_state_10);
    Random _S1036 = pcg(_S1035.state);
    float _S1037 = g_1 * g_1;
    float _S1038 = 2.0f * g_1;
    float _S1039 = (1.0f - _S1037) / (1.0f - g_1 + _S1038 * _S1035.value);
    float _S1040 = clamp_1((1.0f + _S1037 - _S1039 * _S1039) / _S1038, -1.0f, 1.0f);
    float _S1041 = (F32_sqrt(((F32_max((1.0f - _S1040 * _S1040), (0.0f))))));
    float _S1042 = 6.28318548202514648f * _S1036.value;
    float _S1043 = phaseHG_0(g_1, _S1040);
    *pdf_5 = _S1043;
    float3  _S1044 = tangentToWorld(make_float3 (_S1041 * (F32_cos((_S1042))), _S1040, _S1041 * (F32_sin((_S1042)))), dir_11);
    float3  _S1045 = ((((_S1044)) * make_float3(rnorm3df(((_S1044)).x, ((_S1044)).y, ((_S1044)).z))));
    return _S1045;
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_0, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_2, float velvet_0, float3  toon_2)
{
    BSDFMaterial _S1046;
    (&_S1046)->albedo = albedo_1;
    (&_S1046)->emissive = emissive_1;
    (&_S1046)->roughness = roughness_0;
    (&_S1046)->metallic = metallic_0;
    (&_S1046)->transmission = transmission_0;
    (&_S1046)->ior = ior_0;
    (&_S1046)->absorption = absorption_0;
    (&_S1046)->specular_tint = specular_tint_0;
    (&_S1046)->specular_level = specular_level_0;
    (&_S1046)->translucent = translucent_0;
    (&_S1046)->sheen = sheen_2;
    (&_S1046)->sheen_roughness = sheen_roughness_0;
    (&_S1046)->anisotropy = anisotropy_0;
    (&_S1046)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1046)->tangent = tangent_2;
    (&_S1046)->velvet = velvet_0;
    (&_S1046)->toon = toon_2;
    return _S1046;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1047;
    (&_S1047)->scatter = scatter_1;
    (&_S1047)->extinction = extinction_1;
    (&_S1047)->g = g_2;
    return _S1047;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_4, float3  geometry_n_2, float geometry_offset_2, BSDFMaterial * material_11, bool skip_0, uint random_state_11, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0)
{
    FKSurface _S1048;
    (&_S1048)->smooth_n = smooth_n_4;
    (&_S1048)->geometry_n = geometry_n_2;
    (&_S1048)->geometry_offset = geometry_offset_2;
    (&_S1048)->material = *material_11;
    (&_S1048)->skip = skip_0;
    (&_S1048)->random_state = random_state_11;
    (&_S1048)->coverage = coverage_0;
    (&_S1048)->encloses = encloses_0;
    (&_S1048)->volume = *volume_0;
    (&_S1048)->fills = fills_0;
    (&_S1048)->hair = hair_0;
    return _S1048;
}

static __device__ FKSurface emitting_0(FKSurface * surface_6, bool top_0)
{
    FKSurface lower_0 = *surface_6;
    float3  _S1049 = (&surface_6->material)->emissive;
    float3  _S1050 = make_float3 (0.0f);
    bool _S1051 = !top_0;
    float3  _S1052 = _slang_select(_S1051, _S1050,_S1049);
    (&(&lower_0)->material)->emissive = _S1052;
    return lower_0;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_7, float u_1)
{
    float _S1053 = surface_7->coverage;
    bool _S1054 = u_1 < _S1053;
    if(_S1054)
    {
        return *surface_7;
    }
    float3  _S1055 = make_float3 (0.0f);
    float3  _S1056 = make_float3 (1.0f);
    BSDFMaterial _S1057 = Material_x24init_0(_S1055, _S1055, 0.0f, 0.0f, 0.0f, 0.0f, _S1055, _S1056, 1.0f, _S1055, _S1055, 0.5f, 0.0f, 0.0f, _S1055, 0.0f, _S1055);
    BSDFMaterial material_12 = _S1057;
    (&material_12)->albedo = _S1056;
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
    bool _S1058 = transmission_1 > 0.0f;
    bool _S1059;
    if(_S1058)
    {
        _S1059 = true;
    }
    else
    {
        _S1059 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1060 = _slang_select(_S1059, 1.0f,-1.0f);
    return _S1060;
}

static __device__ bool arrivesBehind_0(float3  dir_12, float3  n_11)
{
    return (dot_0(dir_12, n_11)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_8, float3  dir_13)
{
    float3  _S1061 = surface_8->geometry_n;
    float _S1062 = facingSign((&surface_8->material)->transmission, surface_8->geometry_n, dir_13);
    FKSurface faced_0 = *surface_8;
    float3  _S1063 = surface_8->smooth_n * make_float3 (_S1062);
    (&faced_0)->smooth_n = _S1063;
    float3  _S1064 = _S1061 * make_float3 (_S1062);
    (&faced_0)->geometry_n = _S1064;
    return faced_0;
}

static __device__ float3  max_0(float3  x_22, float3  y_6)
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
        *_slang_vector_get_element_ptr(&result_11, i_21) = (F32_max((_slang_vector_get_element(x_22, i_21)), (_slang_vector_get_element(y_6, i_21))));
        i_21 = i_21 + int(1);
    }
    return result_11;
}

static __device__ float3  log_0(float3  x_23)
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
        *_slang_vector_get_element_ptr(&result_12, i_22) = (F32_log((_slang_vector_get_element(x_23, i_22))));
        i_22 = i_22 + int(1);
    }
    return result_12;
}

__device__ float3  beerLambert(float distance_3, float3  absorption_1)
{
    float3  _S1065 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_3) * log_0(_S1065));
}

__device__ float2  vertexEta(BSDFMaterial material_13, float n_dot_v_0)
{
    bool _S1066 = n_dot_v_0 < 0.0f;
    float _S1067 = _slang_select(_S1066, material_13.ior,1.0f);
    float _S1068 = _slang_select(_S1066, 1.0f,material_13.ior);
    return make_float2 (_S1067, _S1068);
}

__device__ bool neeDecision(BSDFMaterial material_14, float n_dot_v_1, float eta_i_9, float eta_o_9)
{
    float _S1069 = fresnel((F32_abs((n_dot_v_1))), eta_i_9, eta_o_9);
    float3  _S1070 = mix_0(make_float3 (_S1069), material_14.albedo, material_14.metallic);
    float _S1071 = rgb_to_greyscale(_S1070);
    float _S1072 = (F32_max(((1.0f - _S1071) * (1.0f - material_14.metallic) * (1.0f - material_14.transmission)), (0.0f)));
    bool _S1073 = _S1072 > 0.03999999910593033f;
    bool _S1074;
    if(_S1073)
    {
        _S1074 = true;
    }
    else
    {
        _S1074 = (material_14.roughness) > 0.10000000149011612f;
    }
    return _S1074;
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_15)
{
    float _S1075 = rgb_to_greyscale(material_15->translucent);
    return _S1075 > 0.0f;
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
    MediumSides _S1076;
    (&_S1076)->behind = *behind_0;
    (&_S1076)->front = *front_0;
    (&_S1076)->fillings = fillings_1;
    (&_S1076)->face = face_1;
    return _S1076;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_9, FKMedium * medium_0, uint filling_0, float3  dir_14, FKMedium * outside_0)
{
    float3  _S1077 = surface_9->geometry_n;
    MediumSides _S1078 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_9->geometry_n);
    MediumSides sides_0 = _S1078;
    bool _S1079 = surface_9->encloses;
    if(_S1079)
    {
        (&sides_0)->behind = surface_9->volume;
        *&((&(&sides_0)->fillings)->x) = surface_9->fills;
        bool _S1080 = (dot_0(dir_14, _S1077)) > 0.0f;
        if(_S1080)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_10, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_15, uint depth_2, uint lobe_3, float length_3, float width_2, FKHit * own_3, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1081 = surface_10->geometry_n;
    ShadowContext _S1082 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_10->geometry_n, depth_2, lobe_3, true, length_3, width_2, own_3, fiber_1);
    bool _S1083 = surface_10->encloses;
    ShadowContext context_4;
    if(_S1083)
    {
        FKSurface faced_1 = *surface_10;
        float3  _S1084 = - _S1081;
        float3  _S1085 = _slang_select(turned_0, _S1084,_S1081);
        (&faced_1)->geometry_n = _S1085;
        FKMedium _S1086 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1087 = faced_1;
        FKMedium _S1088 = _S1086;
        MediumSides _S1089 = mediumSides_0(&_S1087, &_S1088, filling_1, dir_15, outside_1);
        ShadowContext _S1090 = ShadowContext_x24init_0(_S1089.behind.extinction, _S1089.front.extinction, _S1089.fillings, _S1081, depth_2, lobe_3, true, length_3, width_2, own_3, fiber_1);
        if(turned_0)
        {
            uint2  _S1091 = _S1089.fillings;
            ShadowContext _S1092 = ShadowContext_x24init_0(_S1089.front.extinction, _S1089.behind.extinction, uint2 {_S1091.y, _S1091.x}, _S1081, depth_2, lobe_3, true, length_3, width_2, own_3, fiber_1);
            context_4 = _S1092;
        }
        else
        {
            context_4 = _S1090;
        }
    }
    else
    {
        context_4 = _S1082;
    }
    return context_4;
}

static __device__ bool any_1(bool3  x_24)
{
    bool result_13 = false;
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
        if(result_13)
        {
            result_13 = true;
        }
        else
        {
            result_13 = (bool((_slang_vector_get_element(x_24, i_23))));
        }
        i_23 = i_23 + int(1);
    }
    return result_13;
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_8, TreeSample * light_2, float3  smooth_n_5, float3  geometry_n_3, BSDFMaterial * material_16, float eta_i_10, float eta_o_10, bool competing_1, uint random_state_12)
{
    float3  _S1093 = light_2->dir;
    bool _S1094 = (dot_0(geometry_n_3, - in_dir_8) * dot_0(geometry_n_3, light_2->dir)) <= 0.0f;
    FixedArray<float3 , 5>  throughputs_1;
    FixedArray<float, 5>  pdfs_3;
    float3  _S1095 = BSDF(in_dir_8, _S1093, smooth_n_5, *material_16, eta_i_10, eta_o_10, _S1094, random_state_12, &throughputs_1, &pdfs_3);
    bool _S1096 = !competing_1;
    bool _S1097;
    if(_S1096)
    {
        _S1097 = true;
    }
    else
    {
        _S1097 = (light_2->density) == 0.0f;
    }
    if(_S1097)
    {
        return _S1095 * light_2->radiance;
    }
    float3  _S1098 = make_float3 (0.0f);
    uint i_24 = 0U;
    float3  weighted_0 = _S1098;
    for(;;)
    {
        if(i_24 < 5U)
        {
        }
        else
        {
            break;
        }
        bool _S1099 = (pdfs_3[i_24]) > 0.0f;
        if(_S1099)
        {
            float _S1100 = light_2->density;
            float _S1101 = pdfs_3[i_24] / light_2->density;
            float3  weighted_1 = weighted_0 + throughputs_1[i_24] * make_float3 (pdfs_3[i_24]) / make_float3 (_S1100 * (1.0f + _S1101 * _S1101));
            weighted_0 = weighted_1;
        }
        uint i_25 = i_24 + 1U;
        i_24 = i_25;
    }
    return weighted_0 * light_2->radiance * make_float3 (light_2->density);
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_1, uint random_state_13, bool refracted_3, uint lobe_4, float pdf_6)
{
    SampleBSDF _S1102;
    (&_S1102)->unit_direction = unit_direction_1;
    (&_S1102)->throughput = throughput_1;
    (&_S1102)->random_state = random_state_13;
    (&_S1102)->refracted = refracted_3;
    (&_S1102)->lobe = lobe_4;
    (&_S1102)->pdf = pdf_6;
    return _S1102;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  n_i_9, float n_i_dot_v_6, float alpha_15, BSDFMaterial material_17, BSDFLobes lobes_11, float eta_i_11, float eta_o_11, uint random_state_14)
{
    float3  _S1103 = make_float3 (1.0f);
    SampleBSDF _S1104 = SampleBSDF_x24init_0(_S1103, _S1103, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S1104;
    Random _S1105 = pcg(random_state_14);
    Random _S1106 = pcg(_S1105.state);
    (&sample_1)->random_state = _S1106.state;
    float _S1107 = _S1105.value;
    float _S1108 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1107 * _S1107))))));
    float _S1109 = 6.28318548202514648f * _S1106.value;
    float3  _S1110 = tangentToWorld(make_float3 (_S1108 * (F32_cos((_S1109))), _S1105.value, _S1108 * (F32_sin((_S1109)))), n_i_9);
    (&sample_1)->unit_direction = _S1110;
    (&sample_1)->lobe = 4U;
    float3  _S1111 = sheenVelvetBSDF((&sample_1)->unit_direction, n_i_9, alpha_15, material_17, lobes_11);
    (&sample_1)->throughput = _S1111;
    float _S1112 = sheenVelvetPDF(_S1105.value, 0.0f, n_i_dot_v_6, alpha_15, lobes_11, eta_i_11, eta_o_11);
    (&sample_1)->pdf = _S1112;
    return sample_1;
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1113 = (F32_sqrt((random_1_0)));
    float _S1114 = 6.28318548202514648f * random_2_0;
    float _S1115 = _S1113 * (F32_cos((_S1114)));
    float _S1116 = _S1113 * (F32_sin((_S1114)));
    float _S1117 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1115 * _S1115 - _S1116 * _S1116))))));
    return make_float3 (_S1115, _S1117, _S1116);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_2, float3  n_i_10, float n_i_dot_v_7, float alpha_16, BSDFMaterial material_18, BSDFLobes lobes_12, float eta_i_12, float eta_o_12, uint random_state_15)
{
    float3  _S1118 = make_float3 (1.0f);
    SampleBSDF _S1119 = SampleBSDF_x24init_0(_S1118, _S1118, 0U, false, 0U, 0.0f);
    SampleBSDF sample_2 = _S1119;
    Random _S1120 = pcg(random_state_15);
    Random _S1121 = pcg(_S1120.state);
    (&sample_2)->random_state = _S1121.state;
    float3  _S1122 = sampleCosWeightedHemisphere(_S1120.value, _S1121.value);
    bool _S1123 = u_2 < (lobes_12.p_diffuse * lobes_12.translucent_share);
    float _S1124 = _S1122.y;
    float _S1125 = - _S1124;
    float _S1126 = _slang_select(_S1123, _S1125,_S1124);
    float3  _S1127 = tangentToWorld(make_float3 (_S1122.x, _S1126, _S1122.z), n_i_10);
    (&sample_2)->unit_direction = _S1127;
    (&sample_2)->refracted = _S1123;
    (&sample_2)->lobe = 0U;
    float3  _S1128 = diffuseBSDF((&sample_2)->unit_direction, n_i_10, alpha_16, material_18, lobes_12);
    (&sample_2)->throughput = _S1128;
    float _S1129 = diffusePDF(_S1126, 0.0f, n_i_dot_v_7, alpha_16, lobes_12, eta_i_12, eta_o_12);
    (&sample_2)->pdf = _S1129;
    return sample_2;
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_11, float n_i_dot_v_8, float alpha_17, BSDFMaterial material_19, BSDFLobes lobes_13, float eta_i_13, float eta_o_13, uint random_state_16)
{
    float3  _S1130 = make_float3 (1.0f);
    SampleBSDF _S1131 = SampleBSDF_x24init_0(_S1130, _S1130, 0U, false, 0U, 0.0f);
    SampleBSDF sample_3 = _S1131;
    Random _S1132 = pcg(random_state_16);
    Random _S1133 = pcg(_S1132.state);
    (&sample_3)->random_state = _S1133.state;
    float _S1134 = _S1132.value * lobes_13.toon_norm / 6.28318548202514648f;
    float t_20;
    if(lobes_13.toon_glossy)
    {
        t_20 = (F32_acos((clamp_1(1.0f - _S1134, -1.0f, 1.0f))));
    }
    else
    {
        t_20 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1134)))), (1.0f))))));
    }
    if(t_20 < (lobes_13.toon_a))
    {
    }
    else
    {
        t_20 = (lobes_13.toon_a + lobes_13.toon_b) / 2.0f;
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
        float _S1135;
        if(t_20 < (lobes_13.toon_a))
        {
            _S1135 = 1.0f;
        }
        else
        {
            _S1135 = (F32_max((1.0f - (t_20 - lobes_13.toon_a) / (F32_max((lobes_13.toon_s), (0.0000152587890625f)))), (0.0f)));
        }
        float integral_1;
        if(lobes_13.toon_glossy)
        {
            integral_1 = 1.0f - (F32_cos(((F32_min((t_20), (lobes_13.toon_a))))));
        }
        else
        {
            float _S1136 = (F32_sin(((F32_min((t_20), (lobes_13.toon_a))))));
            integral_1 = _S1136 * _S1136 / 2.0f;
        }
        bool _S1137 = t_20 > (lobes_13.toon_a);
        bool _S1138;
        if(_S1137)
        {
            _S1138 = (lobes_13.toon_s) > 0.0f;
        }
        else
        {
            _S1138 = false;
        }
        float integral_2;
        if(_S1138)
        {
            if(lobes_13.toon_glossy)
            {
                float _S1139 = (F32_cos((lobes_13.toon_a)));
                float _S1140 = (F32_cos((t_20)));
                integral_2 = (1.0f + lobes_13.toon_a / lobes_13.toon_s) * (_S1139 - _S1140) - ((F32_sin((t_20))) - t_20 * _S1140 - ((F32_sin((lobes_13.toon_a))) - lobes_13.toon_a * _S1139)) / lobes_13.toon_s;
            }
            else
            {
                float _S1141 = 2.0f * lobes_13.toon_a;
                float _S1142 = (F32_cos((_S1141)));
                float _S1143 = 2.0f * t_20;
                float _S1144 = (F32_cos((_S1143)));
                integral_2 = (1.0f + lobes_13.toon_a / lobes_13.toon_s) * (_S1142 - _S1144) / 4.0f - ((F32_sin((_S1143))) / 8.0f - t_20 * _S1144 / 4.0f - ((F32_sin((_S1141))) / 8.0f - lobes_13.toon_a * _S1142 / 4.0f)) / lobes_13.toon_s;
            }
            float integral_3 = integral_1 + integral_2;
            integral_2 = integral_3;
        }
        else
        {
            integral_2 = integral_1;
        }
        float _S1145 = _S1135 * (F32_sin((t_20)));
        float _S1146;
        if(lobes_13.toon_glossy)
        {
            _S1146 = 1.0f;
        }
        else
        {
            _S1146 = (F32_cos((t_20)));
        }
        float _S1147 = _S1145 * _S1146;
        float _S1148 = (integral_2 - _S1134) / _S1147;
        bool _S1149 = _S1147 > 0.0f;
        float _S1150 = _slang_select(_S1149, _S1148,0.0f);
        float _S1151 = clamp_1(t_20 - _S1150, 0.0f, lobes_13.toon_b);
        int k_1 = k_0 + int(1);
        t_20 = _S1151;
        k_0 = k_1;
    }
    float _S1152 = 6.28318548202514648f * _S1133.value;
    float _S1153 = (F32_sin((t_20)));
    float3  _S1154 = tangentToWorld(make_float3 (_S1153 * (F32_cos((_S1152))), (F32_cos((t_20))), _S1153 * (F32_sin((_S1152)))), lobes_13.toon_axis);
    (&sample_3)->unit_direction = _S1154;
    bool _S1155 = (dot_0(n_i_11, (&sample_3)->unit_direction)) < 0.0f;
    (&sample_3)->refracted = _S1155;
    (&sample_3)->lobe = 6U;
    float3  _S1156 = toonBSDF((&sample_3)->unit_direction, n_i_11, alpha_17, material_19, lobes_13);
    (&sample_3)->throughput = _S1156;
    float _S1157 = toonPDF(dot_0(n_i_11, (&sample_3)->unit_direction), dot_0((&sample_3)->unit_direction, lobes_13.toon_axis), n_i_dot_v_8, alpha_17, lobes_13, eta_i_13, eta_o_13);
    (&sample_3)->pdf = _S1157;
    return sample_3;
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_3, float3  n_i_12, float n_i_dot_v_9, float alpha_18, BSDFMaterial material_20, BSDFLobes lobes_14, float eta_i_14, float eta_o_14, uint random_state_17)
{
    float3  _S1158 = make_float3 (1.0f);
    SampleBSDF _S1159 = SampleBSDF_x24init_0(_S1158, _S1158, 0U, false, 0U, 0.0f);
    SampleBSDF sample_4 = _S1159;
    (&sample_4)->unit_direction = lobes_14.refracted;
    (&sample_4)->random_state = random_state_17;
    (&sample_4)->refracted = true;
    (&sample_4)->lobe = 1U;
    float3  _S1160 = refractBSDF((&sample_4)->unit_direction, n_i_12, alpha_18, material_20, lobes_14);
    (&sample_4)->throughput = _S1160;
    float _S1161 = refractPDF(0.0f, dot_0((&sample_4)->unit_direction, ggx_n_3), n_i_dot_v_9, alpha_18, lobes_14, eta_i_14, eta_o_14);
    (&sample_4)->pdf = _S1161;
    return sample_4;
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_9, float3  ggx_n_4, float3  n_i_13, float n_i_dot_v_10, float alpha_19, BSDFMaterial material_21, BSDFLobes lobes_15, float eta_i_15, float eta_o_15, uint random_state_18)
{
    float3  _S1162 = make_float3 (1.0f);
    SampleBSDF _S1163 = SampleBSDF_x24init_0(_S1162, _S1162, 0U, false, 0U, 0.0f);
    SampleBSDF sample_5 = _S1163;
    float3  _S1164 = reflect_0(in_dir_9, ggx_n_4);
    float3  _S1165 = ((((_S1164)) * make_float3(rnorm3df(((_S1164)).x, ((_S1164)).y, ((_S1164)).z))));
    (&sample_5)->unit_direction = _S1165;
    (&sample_5)->random_state = random_state_18;
    (&sample_5)->lobe = 2U;
    float3  _S1166 = reflectBSDF((&sample_5)->unit_direction, n_i_13, alpha_19, material_21, lobes_15);
    (&sample_5)->throughput = _S1166;
    float _S1167 = reflectPDF(0.0f, 0.0f, n_i_dot_v_10, alpha_19, lobes_15, eta_i_15, eta_o_15);
    (&sample_5)->pdf = _S1167;
    return sample_5;
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_10, float3  n_12, BSDFMaterial material_22, float eta_i_16, float eta_o_16, uint random_init_0, float2  screen_space_0)
{
    uint random_state_19 = random_init_0;
    float3  _S1168 = negate_0(in_dir_10);
    float _S1169 = dot_0(n_12, _S1168);
    float _S1170 = sign_0(_S1169);
    float3  n_i_14 = n_12 * make_float3 (_S1170);
    float _S1171 = (F32_abs((_S1169)));
    float _S1172 = material_22.roughness;
    float _S1173 = _S1172 * _S1172;
    AnisotropicFrame _S1174 = anisotropicFrame(material_22, n_i_14);
    SheenProfile _S1175 = sheenProfile(_S1168, n_i_14, material_22);
    float3  _S1176 = sampleHalfVector(_S1168, n_i_14, _S1173, _S1174, &random_state_19);
    BSDFLobes _S1177 = bsdfLobes(in_dir_10, _S1168, n_i_14, _S1176, material_22, eta_i_16, eta_o_16, _S1174, _S1175);
    BSDFLobes lobes_16 = _S1177;
    float _S1178 = translucentShare(material_22);
    (&lobes_16)->translucent_share = _S1178;
    Random _S1179 = pcg(random_state_19);
    random_state_19 = _S1179.state;
    bool _S1180 = (_S1179.value) < ((&lobes_16)->p_sheen_velvet);
    if(_S1180)
    {
        SampleBSDF _S1181 = sheenVelvetSample(n_i_14, _S1171, _S1173, material_22, lobes_16, eta_i_16, eta_o_16, random_state_19);
        return _S1181;
    }
    float _S1182 = _S1179.value - (&lobes_16)->p_sheen_velvet;
    bool _S1183 = _S1182 < ((&lobes_16)->p_diffuse);
    if(_S1183)
    {
        SampleBSDF _S1184 = diffuseSample(_S1182, n_i_14, _S1171, _S1173, material_22, lobes_16, eta_i_16, eta_o_16, random_state_19);
        return _S1184;
    }
    bool _S1185 = _S1182 < ((&lobes_16)->p_diffuse + (&lobes_16)->p_toon);
    if(_S1185)
    {
        SampleBSDF _S1186 = toonSample(n_i_14, _S1171, _S1173, material_22, lobes_16, eta_i_16, eta_o_16, random_state_19);
        return _S1186;
    }
    float _S1187 = (&lobes_16)->p_toon;
    bool _S1188 = (_S1182 - _S1187) < ((&lobes_16)->p_diffuse + (&lobes_16)->p_refract);
    if(_S1188)
    {
        SampleBSDF _S1189 = refractSample(_S1176, n_i_14, _S1171, _S1173, material_22, lobes_16, eta_i_16, eta_o_16, random_state_19);
        return _S1189;
    }
    SampleBSDF _S1190 = reflectSample(in_dir_10, _S1176, n_i_14, _S1171, _S1173, material_22, lobes_16, eta_i_16, eta_o_16, random_state_19);
    return _S1190;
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
    bool _S1191;
    bool _S1192;
    bool _S1193;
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
    int _S1194;
    Shift ended_0;
    float density_3;
    float spread_2;
    float width_4;
    float sky_pdf_1;
    float spread_3;
    float width_5;
    uint b_6;
    float3  _S1195 = make_float3 (0.0f);
    Shift _S1196 = Shift_x24init_0(_S1195, 0.0f);
    uint _S1197 = r_8->path;
    uint _S1198 = extractBits_0(r_8->path, 0U, 5U);
    uint _S1199 = extractBits_0(_S1197, 5U, 5U);
    uint _S1200 = extractBits_0(_S1197, 10U, 2U);
    uint _S1201 = extractBits_0(_S1197, 12U, 3U);
    bool passes_0;
    if(replay_1)
    {
        bool _S1202 = _S1201 == 4U;
        uint _S1203 = _slang_select(_S1202, 1U,0U);
        uint _S1204 = _S1198 + _S1203;
        uint _S1205 = (fcptMaxBounces());
        bool _S1206 = _S1201 == 1U;
        if(_S1206)
        {
            passes_0 = true;
        }
        else
        {
            passes_0 = _S1201 == 2U;
        }
        uint _S1207 = _slang_select(passes_0, 1U,0U);
        passes_0 = _S1204 > (_S1205 + _S1207);
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        return _S1196;
    }
    uint _S1208 = _S1199 - 1U;
    bool _S1209 = _S1201 == 3U;
    uint _S1210 = _slang_select(_S1209, 1U,0U);
    uint _S1211 = _S1198 + _S1210;
    bool _S1212 = _S1200 == 0U;
    uint _S1213 = _slang_select(_S1212, _S1211,_S1208);
    FKHit _S1214 = (fcptReservoirHit((*r_8)));
    float3  _S1215 = dom_7->x0;
    float3  _S1216 = dom_7->x1 - dom_7->x0;
    float3  _S1217 = ((((_S1216)) * make_float3(rnorm3df(((_S1216)).x, ((_S1216)).y, ((_S1216)).z))));
    FKRay _S1218 = Ray_x24init_0(dom_7->x1, _S1217);
    FKRay ray_2 = _S1218;
    FKHit hit_4 = dom_7->hit;
    float3  scatter_in_0 = _S1195;
    float3  throughput_3 = make_float3 (1.0f);
    float3  weight_1 = throughput_3;
    float3  glowed_0 = _S1195;
    float3  extinction_in_0 = _S1195;
    float g_in_0 = 0.0f;
    uint filling_2 = 4294967295U;
    float _S1219 = dom_7->spread;
    float _S1220 = dom_7->width;
    float _S1221 = length_0(_S1216);
    NEEVertex _S1222 = NEEVertex_x24init_0(true, 0.0f, _S1195, _S1195, _S1195);
    NEEVertex nee_vertex_0 = _S1222;
    Vertex _S1223 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    Vertex prev_0 = _S1223;
    Reservoir _S1224 = (Reservoir{});
    Reservoir chain_0 = _S1224;
    uint _S1225 = r_8->seed;
    (&chain_0)->seed = r_8->seed;
    (&ray_2)->origin = _S1215;
    (&hit_4)->distance = _S1221;
    FKMedium _S1226 = (fcptCameraMedium(((&ray_2)->unit_direction), ((&hit_4)->distance), (&filling_2)));
    uint _S1227 = filling_2;
    bool _S1228 = (fcptVaryingUsed());
    uint _S1229 = _slang_select(_S1228, _S1227,4294967295U);
    filling_2 = _S1229;
    scatter_in_0 = _S1226.scatter;
    extinction_in_0 = _S1226.extinction;
    g_in_0 = _S1226.g;
    Reservoir _S1230 = chain_0;
    uint _S1231 = filling_2;
    for(;;)
    {
        bool _S1232 = (fcptVaryingUsed());
        if(_S1232)
        {
            passes_0 = _S1231 != 4294967295U;
        }
        else
        {
            passes_0 = false;
        }
        if(passes_0)
        {
            float _S1233 = (fcptMajorant((_S1231)));
            spread_1 = _S1233;
        }
        else
        {
            spread_1 = (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f;
        }
        if(replay_1)
        {
            turned_1 = 4294967295U == _S1213;
        }
        else
        {
            turned_1 = false;
        }
        if(turned_1)
        {
            turned_1 = _S1200 == 1U;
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
            ended_0 = _S1196;
            sky_pdf_0 = 0.0f;
            spread_1 = _S1219;
            width_3 = _S1220;
            density_2 = 1.0f;
            throughput_2 = throughput_3;
            b_5 = 4294967295U;
            passes_0 = true;
            break;
        }
        bool _S1234 = (&prev_0)->rough;
        if(_S1234)
        {
            turned_1 = !(spread_1 > 0.0f);
        }
        else
        {
            turned_1 = false;
        }
        (&prev_0)->rough = turned_1;
        uint _S1235 = stream(_S1225, 384U);
        uint tracking_0 = _S1235;
        weight_1 = throughput_3;
        glowed_0 = _S1195;
        b_5 = 4294967295U;
        throughput_2 = throughput_3;
        density_2 = 1.0f;
        threshold_0 = _S1219;
        width_3 = _S1220;
        sky_pdf_0 = 0.0f;
        for(;;)
        {
            if(((&hit_4)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S1194 = int(1);
                break;
            }
            uint _S1236 = b_5 + 320U;
            bool _S1237 = b_5 == 4294967295U;
            uint _S1238 = _slang_select(_S1237, 384U,_S1236);
            uint _S1239 = stream(_S1225, _S1238);
            Random _S1240 = pcg(_S1239);
            float _S1241 = - (F32_log((1.0f - _S1240.value))) / spread_1;
            if(passes_0)
            {
                float3  _S1242 = (&ray_2)->origin;
                float3  _S1243 = (&ray_2)->unit_direction;
                float _S1244 = (&hit_4)->distance;
                uint _S1245 = _slang_select(_S1237, 0U,b_5);
                uint _S1246 = (&prev_0)->lobe;
                uint _S1247 = _slang_select(_S1237, 3U,_S1246);
                float _S1248 = (fcptTrackMedium((_S1231), (_S1242), (_S1243), (_S1244), (&tracking_0), (&weight_1), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1245), (_S1247), (_S1237)));
                geometry_density_0 = _S1248;
            }
            else
            {
                geometry_density_0 = _S1241;
            }
            bool _S1249 = !(geometry_density_0 < ((&hit_4)->distance));
            if(_S1249)
            {
                _S1194 = int(1);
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
                uint _S1250 = b_5 + 1U;
                uint _S1251 = (fcptMaxBounces());
                is_inside_5 = _S1250 <= _S1251;
            }
            else
            {
                is_inside_5 = false;
            }
            if(is_inside_5)
            {
                float3  _S1252 = throughput_2 * glowed_0 / make_float3 (density_2);
                float3  _S1253 = sel_7->glow + _S1252;
                sel_7->glow = _S1253;
            }
            else
            {
            }
            glowed_0 = _S1195;
            uint b_7 = b_5 + 1U;
            uint _S1254 = (fcptMaxBounces());
            bool _S1255 = b_7 > _S1254;
            if(_S1255)
            {
                _S1194 = int(0);
                ended_0 = _S1196;
                spread_1 = threshold_0;
                geometry_density_0 = width_3;
                chain_throughput_0 = throughput_2;
                layer_0 = b_7;
                break;
            }
            float3  _S1256 = (&ray_2)->origin + make_float3 (geometry_density_0) * (&ray_2)->unit_direction;
            (&ray_2)->origin = _S1256;
            float3  _S1257 = flightWeight_0(scatter_in_0, extinction_in_0, spread_1, geometry_density_0, true);
            float3  _S1258 = weight_1;
            float3  _S1259 = _slang_select(passes_0, _S1258,_S1257);
            float3  throughput_4 = throughput_2 * _S1259;
            uint _S1260 = stream(_S1225, b_7 + 320U);
            tracking_0 = _S1260;
            weight_1 = throughput_3;
            float width_6 = width_3 + threshold_0 * geometry_density_0;
            float _S1261 = threshold_0 + 3.14159274101257324f;
            bool _S1262 = !replay_1;
            if(_S1262)
            {
                viewed_0 = true;
            }
            else
            {
                bool _S1263 = b_7 == _S1213;
                if(_S1263)
                {
                    viewed_0 = !passes_0;
                }
                else
                {
                    viewed_0 = false;
                }
            }
            TreeSample _S1264 = TreeSample_x24init_0(_S1195, _S1195, 0.0f, 0U);
            if(viewed_0)
            {
                float3  _S1265 = (&ray_2)->origin;
                float3  _S1266 = (&ray_2)->unit_direction;
                float3  _S1267 = (&ray_2)->unit_direction;
                uint _S1268 = stream(_S1225, b_7 + 64U);
                float3  _S1269 = extinction_in_0;
                float3  _S1270 = extinction_in_0;
                uint2  _S1271 = make_uint2 (_S1231);
                float3  _S1272 = (&ray_2)->unit_direction;
                uint _S1273 = arrivalLobe_0(b_7, (&prev_0)->lobe);
                FKHit _S1274 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1275 = _S1274;
                ShadowContext _S1276 = ShadowContext_x24init_0(_S1269, _S1270, _S1271, _S1272, b_7, _S1273, false, geometry_density_0, width_6, &_S1275, false);
                ShadowContext _S1277 = _S1276;
                TreeSample _S1278 = sampleLightTree_0(_S1265, _S1266, _S1267, 0.0f, true, _S1268, &_S1277);
                light_3 = _S1278;
            }
            else
            {
                light_3 = _S1264;
            }
            float _S1279 = phaseHG_0(g_in_0, dot_0((&ray_2)->unit_direction, light_3.dir));
            uint _S1280 = (fcptMaxBounces());
            bool _S1281 = b_7 < _S1280;
            if(_S1281)
            {
                _S1191 = (light_3.density) > 0.0f;
            }
            else
            {
                _S1191 = false;
            }
            float _S1282 = _slang_select(_S1191, _S1279,0.0f);
            float3  _S1283 = throughput_4 * light_3.radiance;
            float _S1284 = powerHeuristic(light_3.density, _S1282);
            float3  _S1285 = _S1283 * make_float3 (_S1279 * _S1284);
            float3  _S1286 = _slang_select(viewed_0, _S1285,_S1195);
            if(replay_1)
            {
                _S1192 = b_7 == _S1213;
            }
            else
            {
                _S1192 = false;
            }
            if(_S1192)
            {
                bool _S1287 = _S1200 == 2U;
                if(_S1287)
                {
                    float _S1288 = rgb_to_greyscale(_S1286);
                    passes_0 = _S1288 > 0.0f;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    Shift _S1289 = Shift_x24init_0(_S1286, 1.0f);
                    _S1194 = int(0);
                    ended_0 = _S1289;
                    spread_1 = _S1261;
                    geometry_density_0 = width_6;
                    chain_throughput_0 = throughput_4;
                    layer_0 = b_7;
                    break;
                }
                _S1194 = int(0);
                ended_0 = _S1196;
                spread_1 = _S1261;
                geometry_density_0 = width_6;
                chain_throughput_0 = throughput_4;
                layer_0 = b_7;
                break;
            }
            if(replay_1)
            {
                uint _S1290 = (fcptMaxBounces());
                _S1193 = b_7 >= _S1290;
            }
            else
            {
                _S1193 = false;
            }
            if(_S1193)
            {
                _S1194 = int(0);
                ended_0 = _S1196;
                spread_1 = _S1261;
                geometry_density_0 = width_6;
                chain_throughput_0 = throughput_4;
                layer_0 = b_7;
                break;
            }
            if(_S1262)
            {
                Reservoir candidate_3 = _S1230;
                uint _S1291 = extractBits_0(_S1230.path, 10U, 2U);
                bool _S1292 = _S1291 == 1U;
                if(_S1292)
                {
                    float3  _S1293 = safeDivide(_S1286, _S1195);
                    (&candidate_3)->radiance = _S1293;
                }
                else
                {
                    uint _S1294 = insertBits_0(0U, b_7 + 1U, 5U, 5U);
                    uint _S1295 = insertBits_0(_S1294, 2U, 10U, 2U);
                    (&candidate_3)->path = _S1295;
                }
                Reservoir _S1296 = withEnd(candidate_3, 0U, b_7, _S1286);
                offer(sel_7, _S1296, _S1286 * make_float3 (scale_3) / make_float3 (density_2));
                float _S1297 = survivalProbability(throughput_4, density_2);
                uint _S1298 = stream(_S1225, b_7 + 128U);
                Random _S1299 = pcg(_S1298);
                bool _S1300 = _S1297 < (_S1299.value);
                if(_S1300)
                {
                    scatter_2 = true;
                }
                else
                {
                    uint _S1301 = (fcptMaxBounces());
                    scatter_2 = b_7 >= _S1301;
                }
                if(scatter_2)
                {
                    _S1194 = int(0);
                    ended_0 = _S1196;
                    spread_1 = _S1261;
                    geometry_density_0 = width_6;
                    chain_throughput_0 = throughput_4;
                    layer_0 = b_7;
                    break;
                }
                float _S1302 = density_2 * _S1297;
                density_2 = _S1302;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S1303 = stream(_S1225, b_7);
            float3  _S1304 = samplePhase_0(g_in_0, (&ray_2)->unit_direction, _S1303, &phase_pdf_0);
            (&ray_2)->unit_direction = _S1304;
            NEEVertex _S1305 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_2)->origin, _S1195, (&ray_2)->origin);
            nee_vertex_0 = _S1305;
            Vertex _S1306 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_0 = _S1306;
            float _S1307 = (&prev_0)->pdf;
            FKRay _S1308 = ray_2;
            FKHit _S1309 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S1310 = (fcptTraverseInstanceBVH((_S1308), (true), (4.294967296e+09f), (false), (_S1309), (false)));
            hit_4 = _S1310;
            b_5 = b_7;
            throughput_2 = throughput_4;
            threshold_0 = _S1261;
            width_3 = width_6;
            sky_pdf_0 = _S1307;
        }
        if(_S1194 != int(1))
        {
            width_3 = geometry_density_0;
            throughput_2 = chain_throughput_0;
            b_5 = layer_0;
            passes_0 = true;
            break;
        }
        ended_0 = _S1196;
        spread_1 = threshold_0;
        passes_0 = false;
        break;
    }
    if(passes_0)
    {
        return ended_0;
    }
    bool _S1311 = b_5 == 4294967295U;
    bool _S1312 = ((&hit_4)->instance_index) == 4294967295U;
    if(_S1312)
    {
        bool _S1313 = !(&nee_vertex_0)->none;
        float _S1314 = _slang_select(_S1313, sky_pdf_0,0.0f);
        float _S1315 = escapeWeight_0(_S1314, (&ray_2)->unit_direction);
        float3  _S1316 = environment_0((&ray_2)->unit_direction, b_5, (&prev_0)->lobe);
        float3  _S1317 = throughput_2 * _S1316;
        if(replay_1)
        {
            bool _S1318 = b_5 == _S1213;
            if(_S1318)
            {
                passes_0 = _S1200 == 3U;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                return Shift_x24init_0(_S1317 * make_float3 (_S1315) / make_float3 (r_8->jac), density_2 / r_8->jac);
            }
            if(_S1212)
            {
                passes_0 = _S1209;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                passes_0 = b_5 == _S1198;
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
                return Shift_x24init_0(_S1317 * make_float3 (_S1315), 1.0f);
            }
            return _S1196;
        }
        Reservoir candidate_4 = chain_0;
        uint _S1319 = extractBits_0((&chain_0)->path, 10U, 2U);
        bool _S1320 = _S1319 == 1U;
        if(_S1320)
        {
            uint _S1321 = extractBits_0((&chain_0)->path, 5U, 5U);
            bool _S1322 = _S1321 == b_5;
            float _S1323 = _slang_select(_S1322, 1.0f,_S1315);
            float3  _S1324 = safeDivide(_S1317 * make_float3 (_S1323), _S1195);
            (&candidate_4)->radiance = _S1324;
        }
        else
        {
            bool _S1325 = (&prev_0)->rough;
            if(_S1325)
            {
                uint _S1326 = insertBits_0(0U, b_5 + 1U, 5U, 5U);
                uint _S1327 = insertBits_0(_S1326, 3U, 10U, 2U);
                uint _S1328 = insertBits_0(_S1327, (&prev_0)->lobe, 15U, 3U);
                bool _S1329 = (&prev_0)->inside;
                uint _S1330 = _slang_select(_S1329, 1U,0U);
                uint _S1331 = insertBits_0(_S1328, _S1330, 22U, 1U);
                (&candidate_4)->path = _S1331;
                (&candidate_4)->jac = (&prev_0)->pdf;
                (&candidate_4)->dir = (&ray_2)->unit_direction;
            }
        }
        float3  _S1332 = _S1317 * make_float3 (_S1315);
        Reservoir _S1333 = withEnd(candidate_4, 3U, b_5, _S1332);
        offer(sel_7, _S1333, _S1332 * make_float3 (scale_3) / make_float3 (density_2));
        return _S1196;
    }
    float3  _S1334 = (&ray_2)->origin + make_float3 ((&hit_4)->distance) * (&ray_2)->unit_direction;
    (&ray_2)->origin = _S1334;
    bool _S1335 = (fcptVaryingUsed());
    if(_S1335)
    {
        passes_0 = filling_2 != 4294967295U;
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        bool _S1336 = !replay_1;
        if(_S1336)
        {
            float3  _S1337 = throughput_2 * glowed_0 / make_float3 (density_2);
            float3  _S1338 = sel_7->glow + _S1337;
            sel_7->glow = _S1338;
        }
        float3  _S1339 = throughput_2 * weight_1;
        throughput_2 = _S1339;
    }
    else
    {
        float3  _S1340 = flightWeight_0(scatter_in_0, extinction_in_0, (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f, (&hit_4)->distance, false);
        float3  _S1341 = throughput_2 * _S1340;
        throughput_2 = _S1341;
    }
    float _S1342 = width_3 + spread_1 * (&hit_4)->distance;
    uint _S1343 = b_5 + 1U;
    b_5 = _S1343;
    layer_0 = 0U;
    width_3 = _S1342;
    passes_0 = false;
    threshold_0 = 0.0f;
    turned_1 = false;
    is_inside_5 = false;
    chain_throughput_0 = _S1195;
    float3  reconnection_0 = _S1195;
    viewed_0 = _S1311;
    for(;;)
    {
        bool _S1344 = ((&hit_4)->is_point_light) == 1U;
        if(replay_1)
        {
            _S1191 = _S1200 == 1U;
        }
        else
        {
            _S1191 = false;
        }
        if(_S1191)
        {
            _S1192 = b_5 == _S1199;
        }
        else
        {
            _S1192 = false;
        }
        if(_S1192)
        {
            bool _S1345 = ((&hit_4)->instance_index) != (_S1214.instance_index);
            if(_S1345)
            {
                _S1193 = true;
            }
            else
            {
                _S1193 = ((&hit_4)->triangle_index) != (_S1214.triangle_index);
            }
        }
        else
        {
            _S1193 = false;
        }
        if(_S1193)
        {
            return _S1196;
        }
        FKMedium _S1346 = Medium_x24init_0(_S1195, _S1195, 0.0f);
        BSDFMaterial _S1347 = Material_x24init_0(_S1195, _S1195, 0.0f, 0.0f, 0.0f, 0.0f, _S1195, throughput_3, 1.0f, _S1195, _S1195, 0.5f, 0.0f, 0.0f, _S1195, 0.0f, _S1195);
        FKMedium _S1348 = _S1346;
        FKSurface _S1349 = Surface_x24init_0(_S1195, _S1195, 0.0f, &_S1347, false, 0U, 1.0f, false, &_S1348, 4294967295U, _S1195);
        bool _S1350 = !_S1344;
        bool is_inside_6;
        float3  front_n_0;
        float3  throughput_5;
        FKSurface surface_12;
        if(_S1350)
        {
            uint _S1351 = stream(_S1225, b_5);
            uint _S1352 = arrivalLobe_0(b_5, (&prev_0)->lobe);
            FKSurface _S1353 = (fcptSurfaceAtPath((hit_4), ((&ray_2)->origin), (_S1351), (width_3), (layer_0), (b_5), (_S1352), ((&ray_2)->unit_direction)));
            bool _S1354 = !passes_0;
            FKSurface _S1355 = _S1353;
            FKSurface _S1356 = emitting_0(&_S1355, _S1354);
            uint _S1357 = stream(_S1225, b_5 + 256U);
            Random _S1358 = pcg(_S1357);
            FKSurface _S1359 = _S1356;
            FKSurface _S1360 = uncovered_0(&_S1359, _S1358.value);
            float _S1361 = facingSign(_S1360.material.transmission, _S1360.geometry_n, (&ray_2)->unit_direction);
            bool _S1362 = _S1361 < 0.0f;
            bool _S1363 = (_S1360.material.transmission) > 0.0f;
            if(_S1363)
            {
                bool _S1364 = arrivesBehind_0((&ray_2)->unit_direction, _S1360.geometry_n);
                scatter_2 = _S1364;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1365 = _S1360;
            FKSurface _S1366 = facingRay_0(&_S1365, (&ray_2)->unit_direction);
            if(passes_0)
            {
                bool _S1367 = arrivesBehind_0((&ray_2)->unit_direction, _S1366.geometry_n);
                is_inside_6 = _S1367;
            }
            else
            {
                is_inside_6 = scatter_2;
            }
            if(is_inside_6)
            {
                float3  _S1368 = beerLambert((&hit_4)->distance, _S1366.material.absorption);
                float3  _S1369 = throughput_2 * _S1368;
                front_n_0 = _S1369;
            }
            else
            {
                front_n_0 = throughput_2;
            }
            bool _S1370 = !_S1366.skip;
            float geometry_density_1 = (F32_abs((dot_0(_S1366.geometry_n, (&ray_2)->unit_direction)))) / ((&hit_4)->distance * (&hit_4)->distance);
            bool _S1371 = b_5 == _S1343;
            if(_S1371)
            {
                float _S1372 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1372;
            }
            else
            {
                geometry_density_0 = threshold_0;
            }
            float3  _S1373 = front_n_0;
            float _S1374 = geometry_density_0;
            scatter_2 = _S1370;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S1374;
            surface_12 = _S1366;
            front_n_0 = _S1360.smooth_n;
            throughput_5 = _S1373;
            turned_1 = _S1362;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            surface_12 = _S1349;
            front_n_0 = _S1195;
            throughput_5 = throughput_2;
            is_inside_6 = is_inside_5;
        }
        bool _S1375;
        if(scatter_2)
        {
            _S1375 = (&prev_0)->rough;
        }
        else
        {
            _S1375 = false;
        }
        bool _S1376;
        if(_S1375)
        {
            _S1376 = ((&prev_0)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S1376 = false;
        }
        FKSurface _S1377 = surface_12;
        FKSurface _S1378 = surface_12;
        float _S1379 = dot_0(surface_12.smooth_n, - (&ray_2)->unit_direction);
        float2  _S1380 = vertexEta(_S1377.material, _S1379);
        bool _S1381;
        if(scatter_2)
        {
            uint _S1382 = (fcptMaxBounces());
            _S1381 = b_5 <= _S1382;
        }
        else
        {
            _S1381 = false;
        }
        bool _S1383;
        if(_S1381)
        {
            bool _S1384 = neeDecision(_S1377.material, _S1379, _S1380.x, _S1380.y);
            _S1383 = _S1384;
        }
        else
        {
            _S1383 = false;
        }
        bool _S1385;
        if(passes_0)
        {
            _S1385 = true;
        }
        else
        {
            _S1385 = layer_0 != 0U;
        }
        bool nee_0;
        if(_S1385)
        {
            nee_0 = false;
        }
        else
        {
            nee_0 = _S1383;
        }
        bool _S1386 = (fcptHairUsed());
        bool _S1387;
        if(_S1386)
        {
            float3  _S1388 = surface_12.hair;
            _S1387 = (dot_0(_S1388, _S1388)) > 0.0f;
        }
        else
        {
            _S1387 = false;
        }
        bool _S1389;
        if(_S1387)
        {
            _S1389 = true;
        }
        else
        {
            BSDFMaterial _S1390 = _S1377.material;
            bool _S1391 = isTranslucent_0(&_S1390);
            _S1389 = _S1391;
        }
        bool _S1392;
        if(_S1389)
        {
            _S1392 = true;
        }
        else
        {
            bool _S1393 = (_S1377.material.transmission) > 0.0f;
            if(_S1393)
            {
                uint _S1394 = (fcptLayers((hit_4)));
                _S1392 = _S1394 == 1U;
            }
            else
            {
                _S1392 = false;
            }
        }
        float3  _S1395 = emitted_0(_S1377.material.emissive, (&ray_2)->unit_direction, front_n_0);
        float3  emission_0;
        if(_S1344)
        {
            float3  _S1396 = (fcptCalculatePointLightContrib(((&hit_4)->instance_index)));
            emission_0 = _S1396;
        }
        else
        {
            emission_0 = _S1395;
        }
        bool _S1397 = !replay_1;
        bool _S1398;
        if(_S1397)
        {
            _S1398 = true;
        }
        else
        {
            _S1398 = b_5 >= _S1213;
        }
        bool _S1399;
        if(_S1398)
        {
            float _S1400 = rgb_to_greyscale(emission_0);
            _S1399 = _S1400 > 0.0f;
        }
        else
        {
            _S1399 = false;
        }
        float3  emission_1;
        if(_S1399)
        {
            NEEVertex _S1401 = nee_vertex_0;
            FKHit _S1402 = hit_4;
            float _S1403 = emissionWeight_0(&_S1401, &_S1402, (&ray_2)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1403);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1404;
        if(replay_1)
        {
            _S1404 = _S1200 == 1U;
        }
        else
        {
            _S1404 = false;
        }
        bool _S1405;
        if(_S1404)
        {
            _S1405 = b_5 > _S1199;
        }
        else
        {
            _S1405 = false;
        }
        bool _S1406;
        if(_S1405)
        {
            _S1406 = b_5 == _S1198;
        }
        else
        {
            _S1406 = false;
        }
        bool _S1407;
        if(_S1406)
        {
            bool _S1408 = _S1201 == 1U;
            if(_S1408)
            {
                _S1407 = true;
            }
            else
            {
                _S1407 = _S1201 == 2U;
            }
        }
        else
        {
            _S1407 = false;
        }
        if(_S1407)
        {
            bool _S1409 = _S1344 != (_S1201 == 2U);
            if(_S1409)
            {
                return _S1196;
            }
            return Shift_x24init_0(throughput_5 * emission_1 / make_float3 (r_8->jac), density_2 / r_8->jac);
        }
        uint _S1410 = extractBits_0((&chain_0)->path, 10U, 2U);
        bool _S1411 = _S1410 == 1U;
        Reservoir here_0 = chain_0;
        uint _S1412 = insertBits_0(0U, b_5, 5U, 5U);
        uint _S1413 = insertBits_0(_S1412, 1U, 10U, 2U);
        uint _S1414 = insertBits_0(_S1413, (&prev_0)->lobe, 15U, 3U);
        bool _S1415 = (&prev_0)->inside;
        uint _S1416 = _slang_select(_S1415, 1U,0U);
        uint _S1417 = insertBits_0(_S1414, _S1416, 22U, 1U);
        (&here_0)->path = _S1417;
        float _S1418 = (&prev_0)->pdf * geometry_density_0;
        (&here_0)->jac = _S1418;
        fcptWithReservoirHit((&here_0), (&hit_4));
        bool _S1419;
        if(replay_1)
        {
            _S1419 = _S1200 == 1U;
        }
        else
        {
            _S1419 = false;
        }
        bool _S1420;
        if(_S1419)
        {
            _S1420 = b_5 == _S1199;
        }
        else
        {
            _S1420 = false;
        }
        bool _S1421 = b_5 == _S1213;
        bool _S1422;
        if(_S1421)
        {
            bool _S1423 = !scatter_2;
            if(_S1423)
            {
                _S1422 = true;
            }
            else
            {
                bool _S1424 = _S1200 != 1U;
                if(_S1424)
                {
                    _S1422 = _S1200 != 3U;
                }
                else
                {
                    _S1422 = false;
                }
            }
        }
        else
        {
            _S1422 = false;
        }
        bool _S1425;
        if(_S1422)
        {
            _S1425 = _S1200 == 2U;
        }
        else
        {
            _S1425 = false;
        }
        bool _S1426;
        if(_S1425)
        {
            _S1426 = !_S1376;
        }
        else
        {
            _S1426 = false;
        }
        bool _S1427;
        if(_S1426)
        {
            _S1427 = _S1201 != 4U;
        }
        else
        {
            _S1427 = false;
        }
        bool _S1428 = _S1199 == _S1198;
        bool _S1429;
        if(_S1428)
        {
            _S1429 = _S1201 == 0U;
        }
        else
        {
            _S1429 = false;
        }
        bool _S1430;
        if(_S1429)
        {
            _S1430 = ((&hit_4)->instance_index) == (_S1214.instance_index);
        }
        else
        {
            _S1430 = false;
        }
        bool _S1431;
        if(_S1430)
        {
            _S1431 = ((&hit_4)->triangle_index) == (_S1214.triangle_index);
        }
        else
        {
            _S1431 = false;
        }
        bool _S1432;
        if(_S1431)
        {
            _S1432 = _S1376;
        }
        else
        {
            _S1432 = false;
        }
        bool _S1433 = _slang_select(_S1420, _S1432,_S1427);
        bool _S1434;
        if(nee_0)
        {
            _S1434 = _slang_select(replay_1, _S1433,scatter_2);
        }
        else
        {
            _S1434 = false;
        }
        TreeSample _S1435 = TreeSample_x24init_0(_S1195, _S1195, 0.0f, 0U);
        uint2  _S1436 = make_uint2 (0U);
        float2  _S1437 = make_float2 (0.0f);
        FKHit _S1438 = Hit_x24init_0(_S1437, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1439 = _S1438;
        ShadowContext _S1440 = ShadowContext_x24init_0(_S1195, _S1195, _S1436, _S1195, 0U, 0U, false, 0.0f, 0.0f, &_S1439, false);
        bool _S1441;
        if(nee_0)
        {
            _S1441 = _S1398;
        }
        else
        {
            _S1441 = false;
        }
        ShadowContext context_5;
        if(_S1441)
        {
            uint _S1442 = arrivalLobe_0(b_5, (&prev_0)->lobe);
            FKMedium _S1443 = (fcptOutsideMedium((hit_4)));
            FKSurface _S1444 = surface_12;
            FKHit _S1445 = hit_4;
            FKMedium _S1446 = _S1443;
            ShadowContext _S1447 = shadowContext_0(&_S1444, turned_1, extinction_in_0, filling_2, (&ray_2)->unit_direction, b_5, _S1442, (&hit_4)->distance, width_3, &_S1445, _S1387, &_S1446);
            context_5 = _S1447;
        }
        else
        {
            context_5 = _S1440;
        }
        float3  throughput_6;
        float3  lit_0;
        if(_S1434)
        {
            float3  _S1448 = (&ray_2)->origin;
            if(_S1387)
            {
                throughput_6 = _S1195;
            }
            else
            {
                throughput_6 = _S1378.smooth_n;
            }
            FKSurface _S1449 = surface_12;
            uint _S1450 = stream(_S1225, b_5 + 64U);
            ShadowContext _S1451 = context_5;
            TreeSample _S1452 = sampleLightTree_0(_S1448, throughput_6, surface_12.geometry_n, surface_12.geometry_offset, _S1392, _S1450, &_S1451);
            bool _S1453 = any_1((_S1452.radiance) != _S1195);
            if(_S1453)
            {
                if(_S1387)
                {
                    uint _S1454 = (fcptMaxBounces());
                    bool _S1455 = b_5 < _S1454;
                    FKSurface _S1456 = surface_12;
                    TreeSample _S1457 = _S1452;
                    float3  _S1458 = hairLight_0(&_S1456, (&ray_2)->unit_direction, &_S1457, _S1455);
                    lit_0 = _S1458;
                }
                else
                {
                    float _S1459 = _S1380.x;
                    float _S1460 = _S1380.y;
                    uint _S1461 = (fcptMaxBounces());
                    bool _S1462 = b_5 < _S1461;
                    TreeSample _S1463 = _S1452;
                    BSDFMaterial _S1464 = _S1377.material;
                    float3  _S1465 = lightBSDF_0((&ray_2)->unit_direction, &_S1463, _S1378.smooth_n, _S1449.geometry_n, &_S1464, _S1459, _S1460, _S1462, surface_12.random_state);
                    lit_0 = _S1465;
                }
            }
            else
            {
                lit_0 = _S1195;
            }
            light_3 = _S1452;
        }
        else
        {
            light_3 = _S1435;
            lit_0 = _S1195;
        }
        bool _S1466;
        bool viewed_1;
        bool refracted_4;
        bool wrong_side_0;
        bool _S1467;
        float density_4;
        if(_S1420)
        {
            bool _S1468 = !_S1376;
            if(_S1468)
            {
                return _S1196;
            }
            float3  throughput_7 = throughput_5 * make_float3 (geometry_density_0);
            float density_5 = density_2 * geometry_density_0;
            if(_S1428)
            {
                _S1466 = _S1201 == 1U;
            }
            else
            {
                _S1466 = false;
            }
            if(_S1466)
            {
                return Shift_x24init_0(throughput_7 * emission_1 / make_float3 (r_8->jac), density_5 / r_8->jac);
            }
            if(_S1428)
            {
                viewed_1 = _S1201 == 0U;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                bool _S1469 = !nee_0;
                if(_S1469)
                {
                    passes_0 = true;
                }
                else
                {
                    float _S1470 = rgb_to_greyscale(light_3.radiance);
                    passes_0 = !(_S1470 > 0.0f);
                }
                if(passes_0)
                {
                    return _S1196;
                }
                return Shift_x24init_0(throughput_7 * lit_0 / make_float3 (r_8->jac), density_5 / r_8->jac);
            }
            if(_S1428)
            {
                refracted_4 = _S1201 == 4U;
            }
            else
            {
                refracted_4 = false;
            }
            if(refracted_4)
            {
                bool _S1471 = !nee_0;
                if(_S1471)
                {
                    return _S1196;
                }
                float _S1472 = environmentPdf_0(r_8->dir);
                float3  _S1473 = skyBSDF((&ray_2)->unit_direction, r_8->dir, surface_12, _S1380, is_inside_6, _S1472, surface_12.random_state);
                return Shift_x24init_0(throughput_7 * _S1473 * r_8->radiance / make_float3 (r_8->jac), density_5 / r_8->jac);
            }
            uint _S1474 = extractBits_0(_S1197, 21U, 1U);
            bool _S1475 = nee_0 != (_S1474 == 1U);
            if(_S1475)
            {
                return _S1196;
            }
            throughput_6 = throughput_7;
            density_4 = density_5;
        }
        else
        {
            if(replay_1)
            {
                _S1466 = _S1421;
            }
            else
            {
                _S1466 = false;
            }
            if(_S1466)
            {
                bool _S1476 = !scatter_2;
                if(_S1476)
                {
                    viewed_1 = true;
                }
                else
                {
                    bool _S1477 = _S1200 != 1U;
                    if(_S1477)
                    {
                        viewed_1 = _S1200 != 3U;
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
                bool _S1478 = _S1200 == 2U;
                if(_S1478)
                {
                    passes_0 = nee_0;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1376;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1201 == 4U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    if(_S1387)
                    {
                        return _S1196;
                    }
                    uint _S1479 = stream(_S1225, b_5 + 448U);
                    FKRay _S1480 = ray_2;
                    FKSurface _S1481 = surface_12;
                    ShadowContext _S1482 = context_5;
                    SkySample _S1483 = sampleSky_0(&_S1480, &_S1481, _S1380, is_inside_6, _S1479, surface_12.random_state, &_S1482);
                    return Shift_x24init_0(throughput_5 * _S1483.color, 1.0f);
                }
                if(_S1478)
                {
                    passes_0 = nee_0;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1376;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float _S1484 = rgb_to_greyscale(light_3.radiance);
                    bool _S1485 = !(_S1484 > 0.0f);
                    if(_S1485)
                    {
                        return _S1196;
                    }
                    return Shift_x24init_0(throughput_5 * lit_0, 1.0f);
                }
                if(_S1212)
                {
                    passes_0 = _S1201 == 2U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1344;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    return Shift_x24init_0(throughput_5 * emission_1, 1.0f);
                }
                if(_S1212)
                {
                    passes_0 = _S1201 == 1U;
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
                    passes_0 = !_S1376;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    return Shift_x24init_0(throughput_5 * emission_1, 1.0f);
                }
                return _S1196;
            }
            else
            {
                if(_S1397)
                {
                    refracted_4 = scatter_2;
                }
                else
                {
                    refracted_4 = false;
                }
                if(refracted_4)
                {
                    bool _S1486 = b_5 > 0U;
                    if(_S1486)
                    {
                        Reservoir candidate_5 = chain_0;
                        if(_S1411)
                        {
                            float3  _S1487 = safeDivide(throughput_5 * emission_1, chain_throughput_0);
                            (&candidate_5)->radiance = _S1487;
                        }
                        else
                        {
                            if(_S1376)
                            {
                                candidate_5 = here_0;
                            }
                        }
                        float3  _S1488 = throughput_5 * emission_1;
                        Reservoir _S1489 = withEnd(candidate_5, 1U, b_5, _S1488);
                        offer(sel_7, _S1489, _S1488 * make_float3 (scale_3) / make_float3 (density_2));
                    }
                    else
                    {
                        float3  _S1490 = throughput_5 * emission_1;
                        float3  _S1491 = sel_7->glow + _S1490;
                        sel_7->glow = _S1491;
                    }
                    if(nee_0)
                    {
                        float3  _S1492 = throughput_5 * lit_0;
                        Reservoir candidate_6 = chain_0;
                        if(_S1411)
                        {
                            float3  _S1493 = safeDivide(_S1492, chain_throughput_0);
                            (&candidate_6)->radiance = _S1493;
                        }
                        else
                        {
                            if(_S1376)
                            {
                                candidate_6 = here_0;
                                uint _S1494 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S1494;
                                (&candidate_6)->dir = light_3.dir;
                                (&candidate_6)->radiance = light_3.radiance;
                            }
                            else
                            {
                                uint _S1495 = insertBits_0(0U, b_5 + 1U, 5U, 5U);
                                uint _S1496 = insertBits_0(_S1495, 2U, 10U, 2U);
                                (&candidate_6)->path = _S1496;
                            }
                        }
                        Reservoir _S1497 = withEnd(candidate_6, 0U, b_5, _S1492);
                        offer(sel_7, _S1497, _S1492 * make_float3 (scale_3) / make_float3 (density_2));
                    }
                    if(nee_0)
                    {
                        if(_S1387)
                        {
                            wrong_side_0 = false;
                        }
                        else
                        {
                            bool _S1498 = environmentMapped_0();
                            wrong_side_0 = _S1498;
                        }
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        uint _S1499 = (fcptMaxBounces());
                        _S1467 = b_5 < _S1499;
                    }
                    else
                    {
                        _S1467 = false;
                    }
                    if(_S1467)
                    {
                        uint _S1500 = stream(_S1225, b_5 + 448U);
                        FKRay _S1501 = ray_2;
                        FKSurface _S1502 = surface_12;
                        ShadowContext _S1503 = context_5;
                        SkySample _S1504 = sampleSky_0(&_S1501, &_S1502, _S1380, is_inside_6, _S1500, surface_12.random_state, &_S1503);
                        float3  _S1505 = throughput_5 * _S1504.color;
                        Reservoir candidate_7 = chain_0;
                        if(_S1411)
                        {
                            float3  _S1506 = safeDivide(_S1505, chain_throughput_0);
                            (&candidate_7)->radiance = _S1506;
                        }
                        else
                        {
                            if(_S1376)
                            {
                                candidate_7 = here_0;
                                uint _S1507 = insertBits_0((&candidate_7)->path, 1U, 21U, 1U);
                                (&candidate_7)->path = _S1507;
                                (&candidate_7)->dir = _S1504.dir;
                                (&candidate_7)->radiance = _S1504.radiance;
                            }
                            else
                            {
                                uint _S1508 = insertBits_0(0U, b_5 + 1U, 5U, 5U);
                                uint _S1509 = insertBits_0(_S1508, 2U, 10U, 2U);
                                (&candidate_7)->path = _S1509;
                            }
                        }
                        Reservoir _S1510 = withEnd(candidate_7, 4U, b_5, _S1505);
                        offer(sel_7, _S1510, _S1505 * make_float3 (scale_3) / make_float3 (density_2));
                    }
                }
            }
            throughput_6 = throughput_5;
            density_4 = density_2;
        }
        if(scatter_2)
        {
            uint _S1511 = (fcptMaxBounces());
            _S1466 = b_5 <= _S1511;
        }
        else
        {
            _S1466 = false;
        }
        bool _S1512;
        bool _S1513;
        bool _S1514;
        bool _S1515;
        bool straight_0;
        bool _S1516;
        bool _S1517;
        bool _S1518;
        bool _S1519;
        bool _S1520;
        bool _S1521;
        bool _S1522;
        bool _S1523;
        bool _S1524;
        bool _S1525;
        bool _S1526;
        bool _S1527;
        bool _S1528;
        bool _S1529;
        bool _S1530;
        bool _S1531;
        bool _S1532;
        float density_6;
        float sky_pdf_2;
        float spread_4;
        uint b_8;
        float3  throughput_8;
        float3  throughput_9;
        float3  throughput_10;
        if(_S1466)
        {
            if(replay_1)
            {
                viewed_1 = _S1421;
            }
            else
            {
                viewed_1 = false;
            }
            uint _S1533 = extractBits_0(_S1197, 15U, 3U);
            uint _S1534 = extractBits_0(_S1197, 18U, 3U);
            uint _S1535 = _slang_select(_S1420, _S1534,_S1533);
            float3  _S1536 = r_8->dir;
            bool refracted_5 = _S1535 == 1U;
            SampleBSDF _S1537 = SampleBSDF_x24init_0(_S1195, _S1195, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_5 = _S1537;
            float3  reconnection_1;
            if(viewed_1)
            {
                uint _S1538 = extractBits_0(_S1197, 22U, 1U);
                bool _S1539 = is_inside_6 != (_S1538 == 1U);
                if(_S1539)
                {
                    return _S1196;
                }
                bool _S1540 = _S1200 == 1U;
                if(_S1540)
                {
                    float3  _S1541 = (fcptHitPosition((_S1214)));
                    throughput_8 = _S1541;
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
                    BSDFMaterial _S1542 = _S1377.material;
                    bool _S1543 = isTranslucent_0(&_S1542);
                    if(_S1543)
                    {
                        refracted_4 = _S1535 == 0U;
                    }
                    else
                    {
                        refracted_4 = false;
                    }
                    if(refracted_4)
                    {
                        float3  _S1544 = throughput_8 - (&ray_2)->origin;
                        float3  _S1545 = _slang_select(_S1540, _S1544,_S1536);
                        wrong_side_0 = (dot_0(_S1378.smooth_n, _S1545) * _S1379) < 0.0f;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    refracted_4 = wrong_side_0;
                }
                if(_S1540)
                {
                    float3  _S1546 = (&ray_2)->origin;
                    FKSurface _S1547 = surface_12;
                    float3  _S1548 = - _S1378.smooth_n;
                    bool _S1549 = is_inside_6 != refracted_4;
                    float3  _S1550 = _slang_select(_S1549, _S1548,_S1378.smooth_n);
                    float3  _S1551 = throughput_8 - (_S1546 + make_float3 (_S1547.geometry_offset) * _S1550);
                    float3  _S1552 = ((((_S1551)) * make_float3(rnorm3df(((_S1551)).x, ((_S1551)).y, ((_S1551)).z))));
                    reconnection_1 = _S1552;
                }
                else
                {
                    reconnection_1 = _S1536;
                }
                if(_S1387)
                {
                    wrong_side_0 = false;
                }
                else
                {
                    bool _S1553 = wrongSide_0(is_inside_6, refracted_4, reconnection_1, surface_12.geometry_n);
                    wrong_side_0 = _S1553;
                }
                if(wrong_side_0)
                {
                    return _S1196;
                }
                float3  _S1554 = throughput_8;
                throughput_8 = reconnection_1;
                b_8 = _S1535;
                wrong_side_0 = false;
                reconnection_1 = _S1554;
            }
            else
            {
                bool _S1555 = !_S1420;
                if(_S1555)
                {
                    SampleBSDF bsdf_sampled_0;
                    SampleBSDF _S1556;
                    if(_S1387)
                    {
                        SampleBSDF _S1557 = (fcptSampleHair((surface_12.hair), (_S1377.material.albedo), (_S1377.material.specular_tint), ((&ray_2)->unit_direction), (surface_12.random_state)));
                        _S1556 = _S1557;
                    }
                    else
                    {
                        SampleBSDF _S1558 = sampleBSDF((&ray_2)->unit_direction, _S1378.smooth_n, _S1377.material, _S1380.x, _S1380.y, surface_12.random_state, _S1437);
                        _S1556 = _S1558;
                    }
                    bsdf_sampled_0 = _S1556;
                    if(_S1387)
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
                            return _S1196;
                        }
                        break;
                    }
                    if(_S1387)
                    {
                        wrong_side_0 = false;
                    }
                    else
                    {
                        bool _S1559 = wrongSide_0(is_inside_6, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, surface_12.geometry_n);
                        wrong_side_0 = _S1559;
                    }
                    if(wrong_side_0)
                    {
                        _S1467 = (_S1377.material.transmission) > 0.0f;
                    }
                    else
                    {
                        _S1467 = false;
                    }
                    if(_S1467)
                    {
                        SampleBSDF _S1560 = sampleBSDF((&bsdf_sampled_0)->unit_direction, surface_12.geometry_n, _S1377.material, _S1380.x, _S1380.y, (&bsdf_sampled_0)->random_state, _S1437);
                        (&bsdf_sampled_0)->unit_direction = _S1560.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S1560.refracted;
                        (&bsdf_sampled_0)->throughput = _S1560.throughput;
                        (&bsdf_sampled_0)->lobe = _S1560.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S1561 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, surface_12.geometry_n)) * surface_12.geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S1561;
                        }
                    }
                    uint _S1562 = (&bsdf_sampled_0)->lobe;
                    float3  _S1563 = (&bsdf_sampled_0)->unit_direction;
                    bool _S1564 = (&bsdf_sampled_0)->refracted;
                    lobe_5 = bsdf_sampled_0;
                    float _S1565 = (&bsdf_sampled_0)->pdf;
                    float _S1566 = _slang_select(wrong_side_0, 0.0f,_S1565);
                    (&lobe_5)->pdf = _S1566;
                    throughput_8 = _S1563;
                    b_8 = _S1562;
                    refracted_4 = _S1564;
                }
                else
                {
                    throughput_8 = _S1536;
                    b_8 = _S1535;
                    wrong_side_0 = false;
                    refracted_4 = refracted_5;
                }
                reconnection_1 = reconnection_0;
            }
            if(viewed_1)
            {
                _S1467 = true;
            }
            else
            {
                _S1467 = _S1420;
            }
            float3  chain_throughput_1;
            if(_S1467)
            {
                if(_S1387)
                {
                    SampleBSDF _S1567 = (fcptConnectHair((surface_12.hair), (_S1377.material.albedo), (_S1377.material.specular_tint), ((&ray_2)->unit_direction), (throughput_8)));
                    lobe_5 = _S1567;
                }
                else
                {
                    float3  _S1568 = (&ray_2)->unit_direction;
                    float _S1569 = sign_0(_S1379);
                    float3  _S1570 = _S1378.smooth_n * make_float3 (_S1569);
                    float _S1571 = dot_0(_S1570, throughput_8);
                    float _S1572 = _S1377.material.roughness;
                    float _S1573 = _S1572 * _S1572;
                    AnisotropicFrame _S1574 = anisotropicFrame(_S1377.material, _S1570);
                    float3  _S1575 = negate_0(_S1568);
                    SheenProfile _S1576 = sheenProfile(_S1575, _S1570, _S1377.material);
                    float3  _S1577 = reflectedHalf(_S1568, throughput_8);
                    bool _S1578 = b_8 == 1U;
                    if(_S1578)
                    {
                        float3  _S1579 = refractedHalf(_S1568, throughput_8, _S1378.smooth_n, _S1380.x, _S1380.y);
                        throughput_9 = _S1579;
                    }
                    else
                    {
                        throughput_9 = _S1577;
                    }
                    bool _S1580 = b_8 == 0U;
                    if(_S1580)
                    {
                        _S1512 = true;
                    }
                    else
                    {
                        _S1512 = b_8 == 6U;
                    }
                    if(_S1512)
                    {
                        float3  _S1581 = sampledHalf(_S1568, _S1378.smooth_n, _S1377.material, surface_12.random_state, _S1574);
                        throughput_10 = _S1581;
                    }
                    else
                    {
                        throughput_10 = throughput_9;
                    }
                    float3  _S1582 = negate_0(_S1568);
                    float _S1583 = _S1380.x;
                    float _S1584 = _S1380.y;
                    BSDFLobes _S1585 = bsdfLobes(_S1568, _S1582, _S1570, throughput_10, _S1377.material, _S1583, _S1584, _S1574, _S1576);
                    BSDFLobes lobe_terms_1 = _S1585;
                    float _S1586 = translucentShare(_S1377.material);
                    (&lobe_terms_1)->translucent_share = _S1586;
                    switch(b_8)
                    {
                    case 0U:
                        {
                            float _S1587 = diffusePDF(_S1571, 0.0f, (F32_abs((_S1379))), _S1573, lobe_terms_1, _S1583, _S1584);
                            float3  _S1588 = diffuseBSDF(throughput_8, _S1570, _S1573, _S1377.material, lobe_terms_1);
                            density_6 = _S1587;
                            chain_throughput_1 = _S1588;
                            break;
                        }
                    case 1U:
                        {
                            float _S1589 = refractPDF(_S1571, dot_0(throughput_8, throughput_10), (F32_abs((_S1379))), _S1573, lobe_terms_1, _S1583, _S1584);
                            float3  _S1590 = refractBSDF(throughput_8, _S1570, _S1573, _S1377.material, lobe_terms_1);
                            density_6 = _S1589;
                            chain_throughput_1 = _S1590;
                            break;
                        }
                    case 4U:
                        {
                            float _S1591 = sheenVelvetPDF(_S1571, 0.0f, (F32_abs((_S1379))), _S1573, lobe_terms_1, _S1583, _S1584);
                            float3  _S1592 = sheenVelvetBSDF(throughput_8, _S1570, _S1573, _S1377.material, lobe_terms_1);
                            density_6 = _S1591;
                            chain_throughput_1 = _S1592;
                            break;
                        }
                    case 6U:
                        {
                            float _S1593 = toonPDF(_S1571, dot_0(throughput_8, (&lobe_terms_1)->toon_axis), (F32_abs((_S1379))), _S1573, lobe_terms_1, _S1583, _S1584);
                            float3  _S1594 = toonBSDF(throughput_8, _S1570, _S1573, _S1377.material, lobe_terms_1);
                            density_6 = _S1593;
                            chain_throughput_1 = _S1594;
                            break;
                        }
                    default:
                        {
                            float _S1595 = reflectPDF(_S1571, 0.0f, (F32_abs((_S1379))), _S1573, lobe_terms_1, _S1583, _S1584);
                            float3  _S1596 = reflectBSDF(throughput_8, _S1570, _S1573, _S1377.material, lobe_terms_1);
                            density_6 = _S1595;
                            chain_throughput_1 = _S1596;
                            break;
                        }
                    }
                    bool _S1597 = density_6 > 0.0f;
                    if(_S1597)
                    {
                        SampleBSDF _S1598 = SampleBSDF_x24init_0(throughput_8, chain_throughput_1, surface_12.random_state, _S1578, b_8, density_6);
                        lobe_5 = _S1598;
                    }
                }
            }
            bool _S1599 = b_8 == 0U;
            if(_S1599)
            {
                _S1512 = true;
            }
            else
            {
                _S1512 = b_8 == 4U;
            }
            if(_S1512)
            {
                _S1513 = true;
            }
            else
            {
                _S1513 = b_8 == 6U;
            }
            if(_S1387)
            {
                _S1514 = false;
            }
            else
            {
                bool _S1600 = !_S1513;
                if(_S1600)
                {
                    bool _S1601 = (_S1377.material.roughness) == 0.0f;
                    if(_S1601)
                    {
                        _S1514 = true;
                    }
                    else
                    {
                        bool _S1602 = b_8 == 1U;
                        if(_S1602)
                        {
                            _S1514 = (_S1380.x) == (_S1380.y);
                        }
                        else
                        {
                            _S1514 = false;
                        }
                    }
                }
                else
                {
                    _S1514 = false;
                }
            }
            bool _S1603 = !_S1387;
            if(_S1603)
            {
                _S1515 = b_8 == 1U;
            }
            else
            {
                _S1515 = false;
            }
            if(_S1515)
            {
                straight_0 = (_S1377.material.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_0)
            {
                _S1516 = _S1603;
            }
            else
            {
                _S1516 = false;
            }
            if(_S1516)
            {
                _S1517 = b_8 == 1U;
            }
            else
            {
                _S1517 = false;
            }
            if(_S1517)
            {
                _S1518 = (_S1380.x) == (_S1380.y);
            }
            else
            {
                _S1518 = false;
            }
            BSDFMaterial _S1604 = _S1377.material;
            bool _S1605 = isTranslucent_0(&_S1604);
            if(_S1605)
            {
                _S1519 = _S1599;
            }
            else
            {
                _S1519 = false;
            }
            if(_S1519)
            {
                _S1520 = (dot_0(throughput_8, surface_12.geometry_n)) < 0.0f;
            }
            else
            {
                _S1520 = false;
            }
            if(nee_0)
            {
                _S1521 = !_S1514;
            }
            else
            {
                _S1521 = false;
            }
            if(_S1521)
            {
                _S1522 = !wrong_side_0;
            }
            else
            {
                _S1522 = false;
            }
            if(_S1522)
            {
                float _S1606 = (&lobe_5)->pdf;
                float3  _S1607 = (&ray_2)->origin;
                float3  _S1608 = _slang_select(_S1392, _S1195,_S1378.smooth_n);
                float3  _S1609 = (&ray_2)->origin;
                FKSurface _S1610 = surface_12;
                float3  _S1611 = - _S1378.smooth_n;
                float3  _S1612 = _slang_select(_S1520, _S1611,_S1378.smooth_n);
                NEEVertex _S1613 = NEEVertex_x24init_0(false, _S1606, _S1607, _S1608, _S1609 + make_float3 (_S1610.geometry_offset) * _S1612);
                nee_vertex_0 = _S1613;
            }
            else
            {
                if(_S1387)
                {
                    _S1523 = true;
                }
                else
                {
                    bool _S1614 = b_8 != 1U;
                    if(_S1614)
                    {
                        _S1523 = true;
                    }
                    else
                    {
                        _S1523 = (_S1380.x) != (_S1380.y);
                    }
                }
                if(_S1523)
                {
                    (&nee_vertex_0)->none = true;
                }
            }
            bool _S1615 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1615)
            {
                if(_S1513)
                {
                    _S1523 = true;
                }
                else
                {
                    _S1523 = ((&lobe_5)->pdf * (&prev_0)->cos / ((&hit_4)->distance * (&hit_4)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S1523 = false;
            }
            bool _S1616 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1616)
            {
                if(_S1513)
                {
                    _S1524 = true;
                }
                else
                {
                    _S1524 = (_S1377.material.roughness) >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1524 = false;
            }
            if(_S1420)
            {
                bool _S1617 = !_S1523;
                if(_S1617)
                {
                    return _S1196;
                }
                bool _S1618 = _S1201 != 1U;
                if(_S1618)
                {
                    _S1525 = _S1201 != 2U;
                }
                else
                {
                    _S1525 = false;
                }
                if(_S1525)
                {
                    if(_S1428)
                    {
                        passes_0 = _S1209;
                    }
                    else
                    {
                        passes_0 = false;
                    }
                    if(passes_0)
                    {
                        float _S1619 = (&lobe_5)->pdf;
                        float _S1620 = _slang_select(nee_0, _S1619,0.0f);
                        float _S1621 = escapeWeight_0(_S1620, _S1536);
                        density_6 = _S1621;
                    }
                    else
                    {
                        density_6 = 1.0f;
                    }
                    return Shift_x24init_0(throughput_6 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf)) * r_8->radiance * make_float3 (density_6) / make_float3 (r_8->jac), density_4 * (&lobe_5)->pdf / r_8->jac);
                }
                float3  _S1622 = throughput_6 * make_float3 ((&lobe_5)->pdf);
                float _S1623 = density_4 * (&lobe_5)->pdf;
                throughput_9 = _S1622;
                density_6 = _S1623;
            }
            else
            {
                throughput_9 = throughput_6;
                density_6 = density_4;
            }
            uint _S1624 = (fcptLayers((hit_4)));
            bool _S1625 = _S1624 > 1U;
            if(_S1625)
            {
                _S1525 = (b_8 == 1U) != passes_0;
            }
            else
            {
                _S1525 = false;
            }
            if(viewed_1)
            {
                _S1526 = _S1525;
            }
            else
            {
                _S1526 = false;
            }
            if(_S1526)
            {
                return _S1196;
            }
            if(replay_1)
            {
                _S1527 = b_5 <= _S1213;
            }
            else
            {
                _S1527 = false;
            }
            if(_S1527)
            {
                _S1528 = _S1376;
            }
            else
            {
                _S1528 = false;
            }
            if(_S1528)
            {
                _S1529 = _S1523;
            }
            else
            {
                _S1529 = false;
            }
            if(_S1529)
            {
                _S1530 = true;
            }
            else
            {
                if(viewed_1)
                {
                    _S1530 = !_S1524;
                }
                else
                {
                    _S1530 = false;
                }
            }
            if(_S1530)
            {
                return _S1196;
            }
            if(viewed_1)
            {
                float3  _S1626 = throughput_9 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf));
                float _S1627 = (&lobe_5)->pdf;
                throughput_10 = _S1626;
                sky_pdf_2 = _S1627;
            }
            else
            {
                float3  _S1628 = throughput_9 * max_0((&lobe_5)->throughput, _S1195);
                throughput_10 = _S1628;
                sky_pdf_2 = density_6;
            }
            if(_S1397)
            {
                _S1531 = !_S1411;
            }
            else
            {
                _S1531 = false;
            }
            if(_S1531)
            {
                _S1532 = _S1376;
            }
            else
            {
                _S1532 = false;
            }
            bool _S1629;
            if(_S1532)
            {
                _S1629 = _S1523;
            }
            else
            {
                _S1629 = false;
            }
            if(_S1629)
            {
                chain_0 = here_0;
                uint _S1630 = insertBits_0((&chain_0)->path, b_8, 18U, 3U);
                uint _S1631 = _slang_select(nee_0, 1U,0U);
                uint _S1632 = insertBits_0(_S1630, _S1631, 21U, 1U);
                (&chain_0)->path = _S1632;
                float _S1633 = (&chain_0)->jac * (&lobe_5)->pdf;
                (&chain_0)->jac = _S1633;
                (&chain_0)->dir = throughput_8;
                chain_throughput_1 = throughput_10;
            }
            else
            {
                chain_throughput_1 = chain_throughput_0;
            }
            FKSurface _S1634 = surface_12;
            Vertex _S1635 = Vertex_x24init_0(_S1524, b_8, (&lobe_5)->pdf, (F32_abs((dot_0(surface_12.geometry_n, throughput_8)))), is_inside_6);
            prev_0 = _S1635;
            float _S1636 = (&lobe_5)->pdf;
            bool _S1637 = b_8 == 1U;
            bool _S1638;
            if(_S1637)
            {
                _S1638 = (_S1380.x) == (_S1380.y);
            }
            else
            {
                _S1638 = false;
            }
            float sky_pdf_3 = _slang_select(_S1638, sky_pdf_0,_S1636);
            float _S1639 = _slang_select(_S1387, 0.0f,sky_pdf_3);
            float _S1640 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_5)->pdf))))), (3.14159274101257324f)));
            bool _S1641 = !_S1514;
            float _S1642 = _slang_select(_S1641, _S1640,0.0f);
            float _S1643 = spread_1 + _S1642;
            bool _S1644;
            if(refracted_4)
            {
                _S1644 = !_S1520;
            }
            else
            {
                _S1644 = false;
            }
            bool is_inside_7;
            if(_S1644)
            {
                bool _S1645 = !is_inside_6;
                is_inside_7 = _S1645;
            }
            else
            {
                is_inside_7 = is_inside_6;
            }
            FKSurface _S1646 = surface_12;
            bool _S1647 = boundsVolume_0(&_S1646);
            bool _S1648;
            if(_S1647)
            {
                _S1648 = !_S1525;
            }
            else
            {
                _S1648 = false;
            }
            if(_S1648)
            {
                FKSurface faced_2 = surface_12;
                float3  _S1649 = - _S1634.geometry_n;
                float3  _S1650 = _slang_select(turned_1, _S1649,_S1634.geometry_n);
                (&faced_2)->geometry_n = _S1650;
                FKMedium _S1651 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S1652 = (fcptOutsideMedium((hit_4)));
                FKSurface _S1653 = faced_2;
                FKMedium _S1654 = _S1651;
                FKMedium _S1655 = _S1652;
                MediumSides _S1656 = mediumSides_0(&_S1653, &_S1654, filling_2, (&ray_2)->unit_direction, &_S1655);
                bool _S1657 = ((dot_0(throughput_8, _S1634.geometry_n)) > 0.0f) == ((dot_0(_S1634.geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S1658 = _slang_select(_S1657, _S1656.front.scatter,_S1656.behind.scatter);
                scatter_in_0 = _S1658;
                float3  _S1659 = _slang_select(_S1657, _S1656.front.extinction,_S1656.behind.extinction);
                extinction_in_0 = _S1659;
                float _S1660 = _slang_select(_S1657, _S1656.front.g,_S1656.behind.g);
                g_in_0 = _S1660;
                uint _S1661 = _S1656.fillings.x;
                uint _S1662 = _S1656.fillings.y;
                uint _S1663 = _slang_select(_S1657, _S1662,_S1661);
                bool _S1664 = (fcptVaryingUsed());
                uint _S1665 = _slang_select(_S1664, _S1663,4294967295U);
                filling_2 = _S1665;
            }
            (&ray_2)->unit_direction = throughput_8;
            bool _S1666 = !_S1525;
            if(_S1666)
            {
                FKSurface _S1667 = surface_12;
                float _S1668 = _slang_select(straight_0, 0.0f,_S1667.geometry_offset);
                float3  _S1669 = - _S1378.smooth_n;
                bool _S1670 = is_inside_7 != _S1520;
                float3  _S1671 = _slang_select(_S1670, _S1669,_S1378.smooth_n);
                float3  _S1672 = (&ray_2)->origin + make_float3 (_S1668) * _S1671;
                (&ray_2)->origin = _S1672;
            }
            throughput_9 = throughput_10;
            chain_throughput_0 = chain_throughput_1;
            density_6 = sky_pdf_2;
            passes_0 = _S1525;
            viewed_1 = _S1518;
            sky_pdf_2 = _S1639;
            spread_4 = _S1643;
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
        uint _S1673 = (fcptMaxBounces());
        bool _S1674 = b_5 >= _S1673;
        if(_S1674)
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
                uint _S1675 = (fcptMaxBounces());
                wrong_side_0 = b_5 > _S1675;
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
            return _S1196;
        }
        float density_7;
        if(_S1397)
        {
            if(_S1344)
            {
                float3  _S1676 = throughput_9 * emission_1;
                Reservoir candidate_8 = chain_0;
                uint _S1677 = extractBits_0((&chain_0)->path, 10U, 2U);
                bool _S1678 = _S1677 == 1U;
                if(_S1678)
                {
                    float3  _S1679 = safeDivide(_S1676, chain_throughput_0);
                    (&candidate_8)->radiance = _S1679;
                }
                Reservoir _S1680 = withEnd(candidate_8, 2U, b_5, _S1676);
                offer(sel_7, _S1680, _S1676 * make_float3 (scale_3) / make_float3 (density_6));
            }
            if(_S1344)
            {
                _S1467 = true;
            }
            else
            {
                _S1467 = scatter_2;
            }
            if(_S1467)
            {
                float _S1681 = survivalProbability(throughput_9, density_6);
                density_7 = _S1681;
            }
            else
            {
                density_7 = 1.0f;
            }
            uint _S1682 = stream(_S1225, b_5 + 128U);
            Random _S1683 = pcg(_S1682);
            bool _S1684 = density_7 < (_S1683.value);
            if(_S1684)
            {
                _S1512 = true;
            }
            else
            {
                _S1512 = refracted_4;
            }
            if(_S1512)
            {
                break;
            }
            float _S1685 = density_6 * density_7;
            density_7 = _S1685;
        }
        else
        {
            density_7 = density_6;
        }
        uint _S1686 = layer_0 ^ 1U;
        uint _S1687 = _slang_select(passes_0, _S1686,0U);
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
            uint _S1688 = b_8 + 1U;
            b_5 = _S1688;
            layer_0 = _S1687;
            continue;
        }
        FKRay _S1689 = ray_2;
        float _S1690 = distance_1(reconnection_0, (&ray_2)->origin) * 1.0010000467300415f;
        if(replay_1)
        {
            _S1467 = _S1421;
        }
        else
        {
            _S1467 = false;
        }
        if(_S1467)
        {
            _S1512 = _S1200 == 1U;
        }
        else
        {
            _S1512 = false;
        }
        float _S1691 = _slang_select(_S1512, _S1690,4.294967296e+09f);
        bool _S1692 = !_S1387;
        if(straight_0)
        {
            _S1513 = true;
        }
        else
        {
            _S1513 = _S1387;
        }
        FKHit _S1693;
        if(_S1513)
        {
            _S1693 = hit_4;
        }
        else
        {
            _S1693 = _S1438;
        }
        FKHit _S1694 = (fcptTraverseInstanceBVH((_S1689), (_S1350), (_S1691), (_S1692), (_S1693), (viewed_1)));
        hit_4 = _S1694;
        if(replay_1)
        {
            _S1514 = _S1421;
        }
        else
        {
            _S1514 = false;
        }
        if(_S1514)
        {
            _S1515 = _S1200 == 1U;
        }
        else
        {
            _S1515 = false;
        }
        if(_S1515)
        {
            _S1516 = ((&hit_4)->instance_index) == (_S1214.instance_index);
        }
        else
        {
            _S1516 = false;
        }
        if(_S1516)
        {
            _S1517 = ((&hit_4)->triangle_index) == (_S1214.triangle_index);
        }
        else
        {
            _S1517 = false;
        }
        if(_S1517)
        {
            (&hit_4)->uv = _S1214.uv;
            float _S1695 = distance_1(reconnection_0, (&ray_2)->origin);
            (&hit_4)->distance = _S1695;
        }
        if(replay_1)
        {
            _S1518 = _S1421;
        }
        else
        {
            _S1518 = false;
        }
        if(_S1518)
        {
            _S1519 = _S1200 == 3U;
        }
        else
        {
            _S1519 = false;
        }
        if(_S1519)
        {
            _S1520 = ((&hit_4)->instance_index) != 4294967295U;
        }
        else
        {
            _S1520 = false;
        }
        if(_S1520)
        {
            return _S1196;
        }
        Reservoir _S1696 = chain_0;
        uint _S1697 = filling_2;
        for(;;)
        {
            bool _S1698 = (fcptVaryingUsed());
            if(_S1698)
            {
                _S1521 = _S1697 != 4294967295U;
            }
            else
            {
                _S1521 = false;
            }
            float _S1699;
            if(_S1521)
            {
                float _S1700 = (fcptMajorant((_S1697)));
                _S1699 = _S1700;
            }
            else
            {
                _S1699 = (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f;
            }
            if(replay_1)
            {
                _S1522 = _S1421;
            }
            else
            {
                _S1522 = false;
            }
            if(_S1522)
            {
                _S1523 = _S1200 == 1U;
            }
            else
            {
                _S1523 = false;
            }
            if(_S1523)
            {
                _S1524 = _S1699 > 0.0f;
            }
            else
            {
                _S1524 = false;
            }
            if(_S1524)
            {
                ended_0 = _S1196;
                sky_pdf_1 = sky_pdf_2;
                spread_2 = spread_4;
                width_4 = width_3;
                density_3 = density_7;
                throughput_10 = throughput_9;
                b_8 = b_5;
                _S1525 = true;
                break;
            }
            bool _S1701 = (&prev_0)->rough;
            if(_S1701)
            {
                _S1525 = !(_S1699 > 0.0f);
            }
            else
            {
                _S1525 = false;
            }
            (&prev_0)->rough = _S1525;
            uint _S1702 = b_5 + 320U;
            bool _S1703 = b_5 == 4294967295U;
            uint _S1704 = _slang_select(_S1703, 384U,_S1702);
            uint _S1705 = stream(_S1225, _S1704);
            uint tracking_1 = _S1705;
            weight_1 = throughput_3;
            glowed_0 = _S1195;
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
                    _S1194 = int(2);
                    break;
                }
                uint _S1706 = b_8 + 320U;
                bool _S1707 = b_8 == 4294967295U;
                uint _S1708 = _slang_select(_S1707, 384U,_S1706);
                uint _S1709 = stream(_S1225, _S1708);
                Random _S1710 = pcg(_S1709);
                float _S1711 = - (F32_log((1.0f - _S1710.value))) / _S1699;
                if(_S1521)
                {
                    float3  _S1712 = (&ray_2)->origin;
                    float3  _S1713 = (&ray_2)->unit_direction;
                    float _S1714 = (&hit_4)->distance;
                    uint _S1715 = _slang_select(_S1707, 0U,b_8);
                    uint _S1716 = (&prev_0)->lobe;
                    uint _S1717 = _slang_select(_S1707, 3U,_S1716);
                    float _S1718 = (fcptTrackMedium((_S1697), (_S1712), (_S1713), (_S1714), (&tracking_1), (&weight_1), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1715), (_S1717), (_S1707)));
                    spread_3 = _S1718;
                }
                else
                {
                    spread_3 = _S1711;
                }
                bool _S1719 = !(spread_3 < ((&hit_4)->distance));
                if(_S1719)
                {
                    _S1194 = int(2);
                    break;
                }
                if(_S1521)
                {
                    _S1526 = _S1397;
                }
                else
                {
                    _S1526 = false;
                }
                if(_S1526)
                {
                    uint _S1720 = b_8 + 1U;
                    uint _S1721 = (fcptMaxBounces());
                    _S1527 = _S1720 <= _S1721;
                }
                else
                {
                    _S1527 = false;
                }
                if(_S1527)
                {
                    float3  _S1722 = throughput_10 * glowed_0 / make_float3 (density_3);
                    float3  _S1723 = sel_7->glow + _S1722;
                    sel_7->glow = _S1723;
                }
                else
                {
                }
                glowed_0 = _S1195;
                uint b_9 = b_8 + 1U;
                uint _S1724 = (fcptMaxBounces());
                bool _S1725 = b_9 > _S1724;
                if(_S1725)
                {
                    _S1194 = int(1);
                    ended_0 = _S1196;
                    spread_3 = spread_2;
                    width_5 = width_4;
                    throughput_8 = throughput_10;
                    b_6 = b_9;
                    break;
                }
                float3  _S1726 = (&ray_2)->origin + make_float3 (spread_3) * (&ray_2)->unit_direction;
                (&ray_2)->origin = _S1726;
                float3  _S1727 = flightWeight_0(scatter_in_0, extinction_in_0, _S1699, spread_3, true);
                float3  _S1728 = weight_1;
                float3  _S1729 = _slang_select(_S1521, _S1728,_S1727);
                float3  throughput_11 = throughput_10 * _S1729;
                uint _S1730 = stream(_S1225, b_9 + 320U);
                tracking_1 = _S1730;
                weight_1 = throughput_3;
                float width_7 = width_4 + spread_2 * spread_3;
                float _S1731 = spread_2 + 3.14159274101257324f;
                if(_S1397)
                {
                    _S1528 = true;
                }
                else
                {
                    bool _S1732 = b_9 == _S1213;
                    if(_S1732)
                    {
                        _S1528 = !_S1521;
                    }
                    else
                    {
                        _S1528 = false;
                    }
                }
                TreeSample light_4;
                if(_S1528)
                {
                    float3  _S1733 = (&ray_2)->origin;
                    float3  _S1734 = (&ray_2)->unit_direction;
                    float3  _S1735 = (&ray_2)->unit_direction;
                    uint _S1736 = stream(_S1225, b_9 + 64U);
                    float3  _S1737 = extinction_in_0;
                    float3  _S1738 = extinction_in_0;
                    uint2  _S1739 = make_uint2 (_S1697);
                    float3  _S1740 = (&ray_2)->unit_direction;
                    uint _S1741 = arrivalLobe_0(b_9, (&prev_0)->lobe);
                    FKHit _S1742 = _S1438;
                    ShadowContext _S1743 = ShadowContext_x24init_0(_S1737, _S1738, _S1739, _S1740, b_9, _S1741, false, spread_3, width_7, &_S1742, false);
                    ShadowContext _S1744 = _S1743;
                    TreeSample _S1745 = sampleLightTree_0(_S1733, _S1734, _S1735, 0.0f, true, _S1736, &_S1744);
                    light_4 = _S1745;
                }
                else
                {
                    light_4 = _S1435;
                }
                float _S1746 = phaseHG_0(g_in_0, dot_0((&ray_2)->unit_direction, light_4.dir));
                uint _S1747 = (fcptMaxBounces());
                bool _S1748 = b_9 < _S1747;
                if(_S1748)
                {
                    _S1529 = (light_4.density) > 0.0f;
                }
                else
                {
                    _S1529 = false;
                }
                float _S1749 = _slang_select(_S1529, _S1746,0.0f);
                float3  _S1750 = throughput_11 * light_4.radiance;
                float _S1751 = powerHeuristic(light_4.density, _S1749);
                float3  _S1752 = _S1750 * make_float3 (_S1746 * _S1751);
                float3  _S1753 = _slang_select(_S1528, _S1752,_S1195);
                if(replay_1)
                {
                    _S1530 = b_9 == _S1213;
                }
                else
                {
                    _S1530 = false;
                }
                if(_S1530)
                {
                    bool _S1754 = _S1200 == 2U;
                    if(_S1754)
                    {
                        float _S1755 = rgb_to_greyscale(_S1753);
                        _S1531 = _S1755 > 0.0f;
                    }
                    else
                    {
                        _S1531 = false;
                    }
                    if(_S1531)
                    {
                        Shift _S1756 = Shift_x24init_0(_S1753, 1.0f);
                        _S1194 = int(1);
                        ended_0 = _S1756;
                        spread_3 = _S1731;
                        width_5 = width_7;
                        throughput_8 = throughput_11;
                        b_6 = b_9;
                        break;
                    }
                    _S1194 = int(1);
                    ended_0 = _S1196;
                    spread_3 = _S1731;
                    width_5 = width_7;
                    throughput_8 = throughput_11;
                    b_6 = b_9;
                    break;
                }
                if(replay_1)
                {
                    uint _S1757 = (fcptMaxBounces());
                    _S1531 = b_9 >= _S1757;
                }
                else
                {
                    _S1531 = false;
                }
                if(_S1531)
                {
                    _S1194 = int(1);
                    ended_0 = _S1196;
                    spread_3 = _S1731;
                    width_5 = width_7;
                    throughput_8 = throughput_11;
                    b_6 = b_9;
                    break;
                }
                if(_S1397)
                {
                    Reservoir candidate_9 = _S1696;
                    uint _S1758 = extractBits_0(_S1696.path, 10U, 2U);
                    bool _S1759 = _S1758 == 1U;
                    if(_S1759)
                    {
                        float3  _S1760 = safeDivide(_S1753, chain_throughput_0);
                        (&candidate_9)->radiance = _S1760;
                    }
                    else
                    {
                        uint _S1761 = insertBits_0(0U, b_9 + 1U, 5U, 5U);
                        uint _S1762 = insertBits_0(_S1761, 2U, 10U, 2U);
                        (&candidate_9)->path = _S1762;
                    }
                    Reservoir _S1763 = withEnd(candidate_9, 0U, b_9, _S1753);
                    offer(sel_7, _S1763, _S1753 * make_float3 (scale_3) / make_float3 (density_3));
                    float _S1764 = survivalProbability(throughput_11, density_3);
                    uint _S1765 = stream(_S1225, b_9 + 128U);
                    Random _S1766 = pcg(_S1765);
                    bool _S1767 = _S1764 < (_S1766.value);
                    if(_S1767)
                    {
                        _S1532 = true;
                    }
                    else
                    {
                        uint _S1768 = (fcptMaxBounces());
                        _S1532 = b_9 >= _S1768;
                    }
                    if(_S1532)
                    {
                        _S1194 = int(1);
                        ended_0 = _S1196;
                        spread_3 = _S1731;
                        width_5 = width_7;
                        throughput_8 = throughput_11;
                        b_6 = b_9;
                        break;
                    }
                    float _S1769 = density_3 * _S1764;
                    density_3 = _S1769;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S1770 = stream(_S1225, b_9);
                float3  _S1771 = samplePhase_0(g_in_0, (&ray_2)->unit_direction, _S1770, &phase_pdf_1);
                (&ray_2)->unit_direction = _S1771;
                NEEVertex _S1772 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_2)->origin, _S1195, (&ray_2)->origin);
                nee_vertex_0 = _S1772;
                Vertex _S1773 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_5);
                prev_0 = _S1773;
                float _S1774 = (&prev_0)->pdf;
                FKRay _S1775 = ray_2;
                FKHit _S1776 = (fcptTraverseInstanceBVH((_S1775), (true), (4.294967296e+09f), (false), (_S1438), (false)));
                hit_4 = _S1776;
                b_8 = b_9;
                throughput_10 = throughput_11;
                spread_2 = _S1731;
                width_4 = width_7;
                sky_pdf_1 = _S1774;
            }
            if(_S1194 != int(2))
            {
                spread_2 = spread_3;
                width_4 = width_5;
                throughput_10 = throughput_8;
                b_8 = b_6;
                _S1525 = true;
                break;
            }
            ended_0 = _S1196;
            _S1525 = false;
            break;
        }
        if(_S1525)
        {
            return ended_0;
        }
        if(viewed_1)
        {
            _S1526 = b_8 == b_5;
        }
        else
        {
            _S1526 = false;
        }
        bool _S1777 = ((&hit_4)->instance_index) == 4294967295U;
        if(_S1777)
        {
            bool _S1778 = !(&nee_vertex_0)->none;
            float _S1779 = _slang_select(_S1778, sky_pdf_1,0.0f);
            float _S1780 = escapeWeight_0(_S1779, (&ray_2)->unit_direction);
            float3  _S1781 = environment_0((&ray_2)->unit_direction, b_8, (&prev_0)->lobe);
            float3  _S1782 = throughput_10 * _S1781;
            if(replay_1)
            {
                bool _S1783 = b_8 == _S1213;
                if(_S1783)
                {
                    passes_0 = _S1200 == 3U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    return Shift_x24init_0(_S1782 * make_float3 (_S1780) / make_float3 (r_8->jac), density_3 / r_8->jac);
                }
                if(_S1212)
                {
                    passes_0 = _S1209;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = b_8 == _S1198;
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
                    return Shift_x24init_0(_S1782 * make_float3 (_S1780), 1.0f);
                }
                return _S1196;
            }
            Reservoir candidate_10 = chain_0;
            uint _S1784 = extractBits_0((&chain_0)->path, 10U, 2U);
            bool _S1785 = _S1784 == 1U;
            if(_S1785)
            {
                uint _S1786 = extractBits_0((&chain_0)->path, 5U, 5U);
                bool _S1787 = _S1786 == b_8;
                float _S1788 = _slang_select(_S1787, 1.0f,_S1780);
                float3  _S1789 = safeDivide(_S1782 * make_float3 (_S1788), chain_throughput_0);
                (&candidate_10)->radiance = _S1789;
            }
            else
            {
                bool _S1790 = (&prev_0)->rough;
                if(_S1790)
                {
                    uint _S1791 = insertBits_0(0U, b_8 + 1U, 5U, 5U);
                    uint _S1792 = insertBits_0(_S1791, 3U, 10U, 2U);
                    uint _S1793 = insertBits_0(_S1792, (&prev_0)->lobe, 15U, 3U);
                    bool _S1794 = (&prev_0)->inside;
                    uint _S1795 = _slang_select(_S1794, 1U,0U);
                    uint _S1796 = insertBits_0(_S1793, _S1795, 22U, 1U);
                    (&candidate_10)->path = _S1796;
                    (&candidate_10)->jac = (&prev_0)->pdf;
                    (&candidate_10)->dir = (&ray_2)->unit_direction;
                }
            }
            float3  _S1797 = _S1782 * make_float3 (_S1780);
            Reservoir _S1798 = withEnd(candidate_10, 3U, b_8, _S1797);
            offer(sel_7, _S1798, _S1797 * make_float3 (scale_3) / make_float3 (density_3));
            break;
        }
        float3  _S1799 = (&ray_2)->origin + make_float3 ((&hit_4)->distance) * (&ray_2)->unit_direction;
        (&ray_2)->origin = _S1799;
        bool _S1800 = (fcptVaryingUsed());
        if(_S1800)
        {
            _S1527 = filling_2 != 4294967295U;
        }
        else
        {
            _S1527 = false;
        }
        if(_S1527)
        {
            if(_S1397)
            {
                float3  _S1801 = throughput_10 * glowed_0 / make_float3 (density_3);
                float3  _S1802 = sel_7->glow + _S1801;
                sel_7->glow = _S1802;
            }
            float3  _S1803 = throughput_10 * weight_1;
            throughput_8 = _S1803;
        }
        else
        {
            float3  _S1804 = flightWeight_0(scatter_in_0, extinction_in_0, (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f, (&hit_4)->distance, false);
            float3  _S1805 = throughput_10 * _S1804;
            throughput_8 = _S1805;
        }
        float _S1806 = width_4 + spread_2 * (&hit_4)->distance;
        viewed_0 = _S1526;
        width_3 = _S1806;
        throughput_2 = throughput_8;
        density_2 = density_3;
        sky_pdf_0 = sky_pdf_1;
        spread_1 = spread_2;
        uint _S1688 = b_8 + 1U;
        b_5 = _S1688;
        layer_0 = _S1687;
    }
    return _S1196;
}

__device__ static const FixedArray<float, 4>  HAIR_TILTS_0 = { {
    -2.0f, 1.0f, 4.0f, 0.0f
} };
__device__ static const FixedArray<float, 4>  HAIR_WIDTHS_0 = { {
    1.0f, 0.5f, 2.0f, 2.0f
} };
static __device__ float3  min_1(float3  x_25, float3  y_7)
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
        *_slang_vector_get_element_ptr(&result_14, i_26) = (F32_min((_slang_vector_get_element(x_25, i_26)), (_slang_vector_get_element(y_7, i_26))));
        i_26 = i_26 + int(1);
    }
    return result_14;
}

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
    Random _S1807 = pcg(state_3);
    Random _S1808 = pcg(_S1807.state);
    float _S1809 = 6.28318548202514648f * _S1807.value;
    float _S1810 = (F32_sqrt((-2.0f * clamp_1((F32_log((_S1808.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S1808.state, _S1810 * (F32_cos((_S1809))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_4, float3  value_2)
{
    RandomSphere _S1811;
    (&_S1811)->state = state_4;
    (&_S1811)->value = value_2;
    return _S1811;
}

__device__ RandomSphere random_sphere(uint state_5)
{
    Random _S1812 = normal_distribution(state_5);
    Random _S1813 = normal_distribution(_S1812.state);
    Random _S1814 = normal_distribution(_S1813.state);
    float3  _S1815 = make_float3 (_S1812.value, _S1813.value, _S1814.value);
    float3  _S1816 = ((((_S1815)) * make_float3(rnorm3df(((_S1815)).x, ((_S1815)).y, ((_S1815)).z))));
    return RandomSphere_x24init_0(_S1814.state, _S1816);
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_13)
{
    float3  _S1817 = p1_0 - p0_0;
    float3  _S1818 = p2_0 - p0_0;
    float2  _S1819 = uv1_0 - uv0_0;
    float2  _S1820 = uv2_0 - uv0_0;
    float _S1821 = _S1819.x;
    float _S1822 = _S1820.y;
    float _S1823 = _S1819.y;
    float _S1824 = _S1820.x;
    float _S1825 = _S1821 * _S1822 - _S1823 * _S1824;
    float _S1826 = 1.0f / _S1825;
    float3  t_21 = (_S1817 * make_float3 (_S1822) - _S1818 * make_float3 (_S1823)) * make_float3 (_S1826);
    float3  _S1827 = (_S1818 * make_float3 (_S1821) - _S1817 * make_float3 (_S1824)) * make_float3 (_S1826);
    float3  _S1828 = t_21 - n_13 * make_float3 (dot_0(n_13, t_21));
    float3  _S1829 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_13);
    bool _S1830 = (dot_0(_S1828, _S1828)) > 0.0f;
    float3  _S1831 = _slang_select(_S1830, _S1828,_S1829);
    float3  _S1832 = ((((_S1831)) * make_float3(rnorm3df(((_S1831)).x, ((_S1831)).y, ((_S1831)).z))));
    bool _S1833 = (dot_0(cross_0(n_13, _S1832), _S1827)) > 0.0f;
    float3  t_22;
    if(_S1833)
    {
        float3  _S1834 = negate_0(_S1832);
        t_22 = _S1834;
    }
    else
    {
        t_22 = _S1832;
    }
    float3  _S1835 = cross_0(n_13, t_22);
    return makeMatrix<float, 3, 3> (t_22, _S1835, n_13);
}

__device__ float3  tangentToWorldNormalMap(float3  v_5, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_5, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_4, float3  uvw_0, float3  position_1)
{
    float3  _S1836 = t1_0 - t0_0;
    float3  _S1837 = t2_2 - t0_0;
    float3  _S1838 = t2_2 - t1_0;
    float _S1839 = (F32_min((length_0(_S1836)), ((F32_min((length_0(_S1837)), (length_0(_S1838)))))));
    float3  _S1840 = make_float3 (distance_1(position_1, t0_0), distance_1(position_1, t1_0), distance_1(position_1, t2_2));
    float3  _S1841 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S1842 = dot_0(geometry_n_4, _S1841);
    float3  _S1843 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S1844 = dot_0(geometry_n_4, _S1843);
    float3  _S1845 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S1846 = acos_0(min_1(abs_0(make_float3 (_S1842, _S1844, dot_0(geometry_n_4, _S1845))), make_float3 (1.0f)));
    float3  _S1847 = clamp_2(tan_0(_S1846), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_1(dot_0(_S1840 * _S1847, uvw_0), 0.0f, _S1839 * 0.125f);
}

__device__ float3  straightThrough(BSDFMaterial material_23)
{
    return make_float3 (material_23.transmission * (1.0f - material_23.metallic)) * sqrt_0(material_23.albedo);
}

__device__ float hairRow(float3  in_dir_11, float3  t_23, float3  out_dir_3, uint p_13, float w_2, float alpha_20, uint nt_0)
{
    uint _S1848 = p_13 % 4U;
    float _S1849 = w_2 * HAIR_WIDTHS_0[_S1848];
    float _S1850 = (F32_asin((clamp_1(dot_0(out_dir_3, t_23), -1.0f, 1.0f)))) - (F32_asin((clamp_1(dot_0(in_dir_11, t_23), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S1848] * alpha_20;
    return ((F32_asinh((_S1850 / _S1849))) / (F32_asinh((3.14159274101257324f / _S1849))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_12, float3  t_24, float3  out_dir_4, uint np_0)
{
    float3  _S1851 = worldToTangent(out_dir_4, t_24);
    float3  _S1852 = worldToTangent(in_dir_12, t_24);
    return (F32_frac((((F32_atan2((_S1851.z), (_S1851.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S1852.z), (1.17549435082228751e-38f - _S1852.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_13, float3  t_25, uint p_14, float row_0, float column_0, float w_3, float alpha_21, uint nt_1, uint np_1)
{
    float3  _S1853 = worldToTangent(in_dir_13, t_25);
    uint _S1854 = p_14 % 4U;
    float _S1855 = w_3 * HAIR_WIDTHS_0[_S1854];
    float _S1856 = (F32_asin((clamp_1(dot_0(in_dir_13, t_25), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S1854] * alpha_21 + _S1855 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S1855))))));
    float _S1857 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S1853.z), (1.17549435082228751e-38f - _S1853.x)));
    float _S1858 = (F32_cos((_S1856)));
    float3  _S1859 = tangentToWorld(make_float3 (_S1858 * (F32_cos((_S1857))), (F32_sin((_S1856))), _S1858 * (F32_sin((_S1857)))), t_25);
    return _S1859;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_14, BSDFMaterial material_24, float coverage_1)
{
    float3  _S1860;
    if((material_24.ior) == 1.0f)
    {
        float3  _S1861 = straightThrough(material_24);
        _S1860 = _S1861;
    }
    else
    {
        _S1860 = make_float3 (0.0f);
    }
    return _S1860 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ Shift walk_hook(Domain dom_8, Reservoir r_9, bool replay_2, float scale_4, Selection * sel_8)
{
    Domain _S1862 = dom_8;
    Reservoir _S1863 = r_9;
    Shift _S1864 = walk_0(&_S1862, &_S1863, replay_2, scale_4, sel_8);
    return _S1864;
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
