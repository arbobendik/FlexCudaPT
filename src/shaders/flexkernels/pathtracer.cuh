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

static __device__ bool previousValid_0(int2  q_1)
{
    bool _S80 = all_0(q_1 >= make_int2 (int(0)));
    bool _S81;
    if(_S80)
    {
        uint2  _S82 = (fcptRenderSize());
        int2  _S83 = make_int2 ((int)_S82.x, (int)_S82.y);
        _S81 = all_0(q_1 < _S83);
    }
    else
    {
        _S81 = false;
    }
    if(_S81)
    {
        uint4  _S84 = (fcptReservoirPrevious((q_1), (0U)));
        _S81 = (U32_asfloat((_S84.w))) > 0.0f;
    }
    else
    {
        _S81 = false;
    }
    return _S81;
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
    bool _S85 = all_1((a_0->x0) == (b_0->x0));
    bool _S86;
    if(_S85)
    {
        _S86 = ((&a_0->hit)->instance_index) == ((&b_0->hit)->instance_index);
    }
    else
    {
        _S86 = false;
    }
    if(_S86)
    {
        _S86 = ((&a_0->hit)->triangle_index) == ((&b_0->hit)->triangle_index);
    }
    else
    {
        _S86 = false;
    }
    if(_S86)
    {
        _S86 = all_0(((&a_0->hit)->uv) == ((&b_0->hit)->uv));
    }
    else
    {
        _S86 = false;
    }
    return _S86;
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

static __device__ int2  temporalNeighbor_0(int2  p_4, Domain * dom_2, uint seed_1)
{
    bool _S87 = previousValid_0(p_4);
    bool _S88;
    if(_S87)
    {
        Domain _S89 = (fcptPreviousDomain((p_4), (seed_1)));
        Domain _S90 = _S89;
        bool _S91 = sameDomain_0(&_S90, dom_2);
        _S88 = _S91;
    }
    else
    {
        _S88 = false;
    }
    if(_S88)
    {
        return p_4;
    }
    uint _S92 = (&dom_2->hit)->instance_index;
    bool _S93 = ((&dom_2->hit)->instance_index) == 4294967295U;
    if(_S93)
    {
        return make_int2 (int(-1));
    }
    float3  _S94 = dom_2->x1;
    float2  _S95 = (fcptPixelOf((dom_2->x1), (true)));
    float2  _S96 = floor_0(_S95);
    int2  _S97 = make_int2 ((int)_S96.x, (int)_S96.y);
    bool _S98 = previousValid_0(_S97);
    bool _S99 = !_S98;
    if(_S99)
    {
        return make_int2 (int(-1));
    }
    uint4  _S100 = (fcptReservoirPrevious((_S97), (0U)));
    Domain _S101 = (fcptPreviousDomain((_S97), (_S100.x)));
    bool _S102 = (_S101.hit.instance_index) == _S92;
    if(_S102)
    {
        float _S103 = distance_1(_S101.x1, _S94);
        float _S104 = (&dom_2->hit)->distance * 8.0f;
        uint2  _S105 = (fcptRenderSize());
        _S88 = _S103 <= (_S104 / float(_S105.x));
    }
    else
    {
        _S88 = false;
    }
    if(_S88)
    {
        return _S97;
    }
    int2  _S106 = p_4 + _S97;
    float2  _S107 = make_float2 ((float)_S106.x, (float)_S106.y);
    float2  _S108 = _S107 + make_float2 (1.0f);
    float2  _S109 = (fcptPixelOf((_S101.x1), (false)));
    float2  _S110 = floor_0(_S108 - _S109);
    int2  _S111 = make_int2 ((int)_S110.x, (int)_S110.y);
    int2  _S112 = make_int2 (int(-1));
    bool _S113 = previousValid_0(_S111);
    int2  _S114 = _slang_select(_S113, _S111,_S112);
    return _S114;
}

static __device__ bool temporalIdentity_0(uint t_6, Domain * source_0, Domain * target_1)
{
    bool _S115 = sameDomain_0(source_0, target_1);
    bool _S116;
    if(_S115)
    {
        bool _S117 = (fcptSceneUnchanged());
        if(_S117)
        {
            _S116 = true;
        }
        else
        {
            bool _S118 = t_6 == 1U;
            if(_S118)
            {
                bool _S119 = (fcptPreviousScenes());
                _S116 = !_S119;
            }
            else
            {
                _S116 = false;
            }
        }
    }
    else
    {
        _S116 = false;
    }
    return _S116;
}

static __device__ bool temporalJob_0(int2  p_5, uint t_7, ShiftJob * job_2, bool target_2)
{
    Reservoir _S120 = (fcptLoadReservoirInitial((p_5)));
    float3  _S121 = make_float3 (0.0f);
    FKHit _S122 = Hit_x24init_0(make_float2 (0.0f), 0U, 0U, 0U, 0.0f);
    Domain _S123 = Domain_x24init_0(_S121, _S121, &_S122, 0.0f, 0.0f);
    Domain dom_3 = _S123;
    bool _S124 = t_7 > 1U;
    bool _S125;
    if(_S124)
    {
        _S125 = true;
    }
    else
    {
        bool _S126 = (fcptStoredDomainInitial((p_5), (_S120.seed), (&dom_3)));
        _S125 = !_S126;
    }
    if(_S125)
    {
        return false;
    }
    Domain _S127 = dom_3;
    int2  _S128 = temporalNeighbor_0(p_5, &_S127, _S120.seed);
    bool _S129 = (_S128.x) < int(0);
    if(_S129)
    {
        return false;
    }
    bool _S130 = t_7 == 0U;
    if(_S130)
    {
        Reservoir _S131 = (fcptLoadReservoirPrevious((_S128)));
        job_2->r = _S131;
        bool _S132 = !target_2;
        if(_S132)
        {
            bool _S133 = (fcptSceneUnchanged());
            _S125 = !_S133;
        }
        else
        {
            _S125 = false;
        }
        if(_S125)
        {
            return ((&job_2->r)->w) > 0.0f;
        }
        bool _S134 = ((&job_2->r)->w) > 0.0f;
        if(_S134)
        {
            bool _S135 = (fcptStoredDomainInitial((p_5), ((&job_2->r)->seed), (&job_2->dom)));
            _S125 = _S135;
        }
        else
        {
            _S125 = false;
        }
        if(_S125)
        {
            Domain _S136 = (fcptPreviousDomain((_S128), ((&job_2->r)->seed)));
            Domain _S137 = _S136;
            Domain _S138 = job_2->dom;
            bool _S139 = temporalIdentity_0(0U, &_S137, &_S138);
            _S125 = !_S139;
        }
        else
        {
            _S125 = false;
        }
        return _S125;
    }
    job_2->r = _S120;
    bool _S140 = !target_2;
    if(_S140)
    {
        bool _S141 = (fcptSceneUnchanged());
        _S125 = !_S141;
    }
    else
    {
        _S125 = false;
    }
    if(_S125)
    {
        bool _S142 = (fcptPreviousScenes());
        _S125 = _S142;
    }
    else
    {
        _S125 = false;
    }
    if(_S125)
    {
        return ((&job_2->r)->w) > 0.0f;
    }
    Domain _S143 = (fcptPreviousDomain((_S128), (_S120.seed)));
    job_2->dom = _S143;
    bool _S144 = ((&job_2->r)->w) > 0.0f;
    if(_S144)
    {
        Domain _S145 = job_2->dom;
        Domain _S146 = dom_3;
        bool _S147 = temporalIdentity_0(1U, &_S145, &_S146);
        _S125 = !_S147;
    }
    else
    {
        _S125 = false;
    }
    return _S125;
}

static __device__ void temporalBins_0(int2  p_6, FixedArray<uint, 3>  * _S148)
{
    FixedArray<uint, 3>  _S149 = { {
        40U, 40U, 40U
    } };
    FixedArray<uint, 3>  bins_2;
    bins_2[int(0)] = 40U;
    bins_2[int(1)] = 40U;
    bins_2[int(2)] = 40U;
    uint t_8 = 0U;
    for(;;)
    {
        if(t_8 < 2U)
        {
        }
        else
        {
            break;
        }
        ShiftJob _S150 = (ShiftJob{});
        ShiftJob job_3 = _S150;
        bool _S151 = temporalJob_0(p_6, t_8, &job_3, false);
        if(_S151)
        {
            Reservoir _S152 = (&job_3)->r;
            uint _S153 = shiftBin_0(&_S152);
            bins_2[t_8] = _S153;
        }
        uint t_9 = t_8 + 1U;
        t_8 = t_9;
    }
    *_S148 = bins_2;
    return;
}

static __device__ void countShifts_0(FixedArray<uint, 3>  * bins_3, uint local_invocation_index_2)
{
    uint t_10 = 0U;
    for(;;)
    {
        if(t_10 < 3U)
        {
        }
        else
        {
            break;
        }
        uint _S154 = (*bins_3)[t_10];
        bool _S155 = ((*bins_3)[t_10]) < 40U;
        if(_S155)
        {
            uint _S156 = (fcptQueueCountAdd((_S154), (1U)));
        }
        uint t_11 = t_10 + 1U;
        t_10 = t_11;
    }
    return;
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
    FKRay _S157;
    (&_S157)->origin = origin_0;
    (&_S157)->unit_direction = unit_direction_0;
    return _S157;
}

static __device__ float3  skyRadiance_0(float3  origin_1, FKSurface * surface_0, bool is_inside_1, float3  dir_1, ShadowContext * context_0, uint random_state_0)
{
    bool _S158 = wrongSide_0(is_inside_1, false, dir_1, surface_0->geometry_n);
    bool _S159 = is_inside_1 != _S158;
    float _S160 = surface_0->geometry_offset;
    float3  _S161 = surface_0->smooth_n;
    float3  _S162 = - surface_0->smooth_n;
    float3  _S163 = _slang_select(_S159, _S162,_S161);
    FKRay _S164 = Ray_x24init_0(origin_1 + make_float3 (_S160) * _S163, dir_1);
    bool _S165 = (dot_0(context_0->side, dir_1)) > 0.0f;
    float3  _S166 = (fcptEnvMapSample((dir_1), (0U), (3U)));
    float3  _S167 = context_0->extinction_behind;
    float3  _S168 = context_0->extinction_front;
    float3  _S169 = _slang_select(_S165, _S168,_S167);
    uint _S170 = context_0->fillings.x;
    uint _S171 = context_0->fillings.y;
    uint _S172 = _slang_select(_S165, _S171,_S170);
    uint _S173 = context_0->depth;
    uint _S174 = context_0->lobe;
    bool _S175 = context_0->surface;
    bool _S176;
    if(_S175)
    {
        _S176 = !context_0->fiber;
    }
    else
    {
        _S176 = false;
    }
    float _S177 = context_0->length;
    float _S178 = context_0->width;
    FKHit _S179 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    float3  _S180 = (fcptShadowTransmittanceIn((_S164), (4.294967296e+09f), (_S169), (_S172), (random_state_0), (_S173), (_S174), (_S176), (_S177), (_S178), (_S179), (_S179)));
    return _S166 * _S180;
}

static __device__ uint searchCDF_0(uint2  start_4, uint2  step_0, uint count_1, float u_0)
{
    uint _S181 = count_1 - 1U;
    uint low_0 = 0U;
    uint high_0 = _S181;
    for(;;)
    {
        if(low_0 < high_0)
        {
        }
        else
        {
            break;
        }
        uint _S182 = (low_0 + high_0) / 2U;
        float4  _S183 = (fcptEnvironmentCdf((start_4 + step_0 * make_uint2 (_S182))));
        bool _S184 = (_S183.x) > u_0;
        if(_S184)
        {
            high_0 = _S182;
        }
        else
        {
            uint _S185 = _S182 + 1U;
            low_0 = _S185;
        }
    }
    return low_0;
}

static __device__ float3  skyFrame_0(float3  dir_2)
{
    float3  _S186 = make_float3 (- dir_2.x, dir_2.z, dir_2.y);
    bool _S187 = ((true));
    float3  _S188 = _slang_select(_S187, _S186,dir_2);
    return _S188;
}

__device__ float shadowLength(float3  shadow_0)
{
    return length_0(shadow_0) * 0.99989998340606689f;
}

static __device__ float3  lightTransmittance_0(float3  origin_2, float3  smooth_n_0, float geometry_offset_0, float3  light_dir_0, ShadowContext * context_1, uint random_state_1, FKHit * light_0)
{
    float3  _S189 = ((((light_dir_0)) * make_float3(rnorm3df(((light_dir_0)).x, ((light_dir_0)).y, ((light_dir_0)).z))));
    bool _S190 = (dot_0(smooth_n_0, _S189)) < 0.0f;
    if(_S190)
    {
        return make_float3 (0.0f);
    }
    float3  _S191 = make_float3 (geometry_offset_0) * smooth_n_0;
    float3  _S192 = origin_2 + _S191;
    FKRay _S193 = Ray_x24init_0(_S192, _S189);
    bool _S194 = (dot_0(context_1->side, light_dir_0 + _S191)) > 0.0f;
    float _S195 = shadowLength(light_dir_0);
    float3  _S196 = context_1->extinction_behind;
    float3  _S197 = context_1->extinction_front;
    float3  _S198 = _slang_select(_S194, _S197,_S196);
    uint _S199 = context_1->fillings.x;
    uint _S200 = context_1->fillings.y;
    uint _S201 = _slang_select(_S194, _S200,_S199);
    uint _S202 = context_1->depth;
    uint _S203 = context_1->lobe;
    bool _S204 = context_1->surface;
    bool _S205;
    if(_S204)
    {
        _S205 = !context_1->fiber;
    }
    else
    {
        _S205 = false;
    }
    float _S206 = context_1->length;
    float _S207 = context_1->width;
    FKHit _S208;
    if(context_1->fiber)
    {
        _S208 = context_1->own;
    }
    else
    {
        _S208 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    }
    float3  _S209 = (fcptShadowTransmittanceIn((_S193), (_S195), (_S198), (_S201), (random_state_1), (_S202), (_S203), (_S205), (_S206), (_S207), (_S208), (*light_0)));
    return _S209;
}

__device__ float sine(float c_0)
{
    return (F32_sqrt(((F32_max((1.0f - c_0 * c_0), (0.0f))))));
}

__device__ float cosSubClamped(float sin_a_0, float cos_a_0, float sin_b_0, float cos_b_0)
{
    float _S210 = cos_a_0 * cos_b_0 + sin_a_0 * sin_b_0;
    bool _S211 = cos_a_0 > cos_b_0;
    float _S212 = _slang_select(_S211, 1.0f,_S210);
    return _S212;
}

__device__ float importance(LightNode node_0, float3  p_7, float3  normal_0)
{
    float3  _S213 = (node_0.low + node_0.high) * make_float3 (0.5f);
    float3  _S214 = node_0.high - node_0.low;
    float3  _S215 = p_7 - _S213;
    float3  _S216 = ((((_S215)) * make_float3(rnorm3df(((_S215)).x, ((_S215)).y, ((_S215)).z))));
    float _S217 = dot_0(_S215, _S215);
    float _S218 = dot_0(_S214, _S214) / 4.0f;
    float _S219 = (F32_abs((dot_0(node_0.w, _S216))));
    float _S220 = sine(node_0.cos_theta_o);
    float _S221 = (F32_sqrt(((F32_max((1.0f - _S218 / _S217), (0.0f))))));
    bool _S222 = _S217 < _S218;
    float _S223 = _slang_select(_S222, -1.0f,_S221);
    float _S224 = sine(_S223);
    float _S225 = sine(_S219);
    float _S226 = cosSubClamped(_S225, _S219, _S220, node_0.cos_theta_o);
    float _S227 = sine(_S219);
    float _S228 = _S227 * node_0.cos_theta_o - _S219 * _S220;
    bool _S229 = _S219 > (node_0.cos_theta_o);
    float _S230 = _slang_select(_S229, 0.0f,_S228);
    float _S231 = cosSubClamped(_S230, _S226, _S224, _S223);
    bool _S232 = _S231 <= 0.0f;
    if(_S232)
    {
        return 0.0f;
    }
    float _S233 = - dot_0(_S216, normal_0);
    float _S234 = node_0.phi * _S231 / (F32_max((_S217), (length_0(_S214) / 2.0f)));
    float _S235 = sine(_S233);
    float _S236 = cosSubClamped(_S235, _S233, _S224, _S223);
    bool _S237 = (dot_0(normal_0, normal_0)) == 0.0f;
    float _S238 = _slang_select(_S237, 1.0f,_S236);
    return (F32_max((_S234 * _S238), (0.0f)));
}

__device__ __forceinline__ float childShare(LightNode first_0, LightNode second_0, float3  p_8, float3  normal_1, uint child_0)
{
    float _S239 = importance(first_0, p_8, normal_1);
    float _S240 = importance(second_0, p_8, normal_1);
    float2  _S241 = make_float2 (_S239, _S240);
    float _S242 = _slang_vector_get_element(_S241, child_0) / (_S239 + _S240);
    bool _S243 = _slang_vector_get_element(_S241, child_0) > 0.0f;
    float _S244 = _slang_select(_S243, _S242,0.0f);
    return _S244;
}

__device__ float sphereDensity(float3  center_0, float radius_0, float3  p_9)
{
    float3  _S245 = center_0 - p_9;
    float _S246 = radius_0 * radius_0 / dot_0(_S245, _S245);
    bool _S247 = _S246 >= 1.0f;
    if(_S247)
    {
        return 0.07957746833562851f;
    }
    return (1.0f + (F32_sqrt((1.0f - _S246)))) / (6.28318548202514648f * _S246);
}

static __device__ float3  cross_0(float3  left_0, float3  right_0)
{
    float _S248 = left_0.y;
    float _S249 = right_0.z;
    float _S250 = left_0.z;
    float _S251 = right_0.y;
    float _S252 = right_0.x;
    float _S253 = left_0.x;
    return make_float3 (_S248 * _S249 - _S250 * _S251, _S250 * _S252 - _S253 * _S249, _S253 * _S251 - _S248 * _S252);
}

__device__ float solidAngle(float probability_0, float3  normal_2, float3  toward_0)
{
    float _S254 = dot_0(toward_0, toward_0);
    return 2.0f * probability_0 * _S254 * (F32_sqrt((_S254))) / (F32_abs((dot_0(normal_2, toward_0))));
}

static __device__ float lightPdf_0(float3  origin_3, float3  smooth_n_1, float3  start_5, uint j_0, float3  light_point_0)
{
    bool _S255 = j_0 == 4294967295U;
    if(_S255)
    {
        return 0.0f;
    }
    uint4  _S256 = (fcptLightTrail((j_0)));
    uint2  _S257 = uint2 {_S256.x, _S256.y};
    uint n_0 = 0U;
    uint2  trail_0 = _S257;
    float probability_1 = 1.0f;
    for(;;)
    {
        uint4  _S258 = (fcptLightNode((n_0)));
        if((_S258.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S259 = (fcptLightSecond((n_0)));
        uint _S260 = n_0 + 1U;
        LightNode _S261 = (fcptLightBounds((_S260)));
        LightNode _S262 = (fcptLightBounds((_S259)));
        uint _S263 = trail_0.x;
        uint _S264 = _S263 & 1U;
        float _S265 = childShare(_S261, _S262, origin_3, smooth_n_1, _S264);
        float probability_2 = probability_1 * _S265;
        bool _S266 = _S264 == 1U;
        uint _S267 = _slang_select(_S266, _S259,_S260);
        uint _S268 = trail_0.y;
        uint2  _S269 = make_uint2 ((_S263 >> 1U) | (_S268 << 31U), _S268 >> 1U);
        n_0 = _S267;
        trail_0 = _S269;
        probability_1 = probability_2;
    }
    bool _S270 = (fcptSlotLeaf((n_0), (j_0)));
    bool _S271 = !_S270;
    bool _S272;
    if(_S271)
    {
        _S272 = true;
    }
    else
    {
        LightNode _S273 = (fcptLightBounds((n_0)));
        float _S274 = importance(_S273, origin_3, smooth_n_1);
        _S272 = !(_S274 > 0.0f);
    }
    if(_S272)
    {
        _S272 = true;
    }
    else
    {
        bool _S275 = (dot_0(smooth_n_1, smooth_n_1)) > 0.0f;
        if(_S275)
        {
            _S272 = !((dot_0(smooth_n_1, light_point_0 - origin_3)) > 0.0f);
        }
        else
        {
            _S272 = false;
        }
    }
    if(_S272)
    {
        return 0.0f;
    }
    uint4  _S276 = (fcptLightNode((n_0)));
    bool _S277 = (_S276.x) == 2U;
    if(_S277)
    {
        FKLight _S278 = (fcptLight((_S276.y)));
        float _S279 = sphereDensity(_S278.position, _S278.variance, start_5);
        return probability_1 * _S279;
    }
    uint _S280 = _S276.y;
    uint _S281 = (fcptTriangleOffset((_S280)));
    Matrix<float, 3, 3>  _S282 = (fcptWorldTriangle((_S280), (_S281 + _S276.z)));
    float _S283 = solidAngle(probability_1, cross_0(_S282.rows[int(1)] - _S282.rows[int(0)], _S282.rows[int(2)] - _S282.rows[int(0)]), light_point_0 - start_5);
    return _S283;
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
    Random _S284;
    (&_S284)->state = state_0;
    (&_S284)->value = value_0;
    return _S284;
}

__device__ Random pcg(uint state_1)
{
    uint _S285 = hash(state_1);
    float value_1 = float(_S285 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S285, value_1);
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
    uint2  _S286 = (fcptEnvironmentCdfSize());
    uint2  _S287 = _S286 - make_uint2 (1U, 0U);
    float3  _S288 = skyFrame_0(dir_3);
    float2  _S289 = make_float2 ((F32_atan2((- _S288.z), (- _S288.x))) / 6.28318548202514648f + 0.5f, (F32_acos((clamp_1(_S288.y, -1.0f, 1.0f)))) / 3.14159274101257324f);
    float2  _S290 = make_float2 ((float)_S287.x, (float)_S287.y);
    float2  _S291 = _S289 * _S290;
    uint2  _S292 = make_uint2 ((uint)_S291.x, (uint)_S291.y);
    uint2  _S293 = min_0(_S292, _S287 - make_uint2 (1U));
    float4  _S294 = (fcptEnvironmentCdf((_S293)));
    float _S295 = _S294.y;
    uint _S296 = _S287.x;
    float4  _S297 = (fcptEnvironmentCdf((make_uint2 (_S296, _S293.y))));
    float _S298 = _S295 * _S297.y;
    return _S298 * float(_S296 * _S287.y) / (19.73921012878417969f * length_1(float2 {_S288.x, _S288.z}));
}

static __device__ float3  negate_0(float3  x_13)
{
    return - x_13;
}

static __device__ float sign_0(float e_1)
{
    bool _S299 = e_1 < 0.0f;
    float _S300 = _slang_select(_S299, -1.0f,0.0f);
    bool _S301 = e_1 > 0.0f;
    float _S302 = _slang_select(_S301, 1.0f,_S300);
    return _S302;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S303;
    (&_S303)->tangent = tangent_0;
    (&_S303)->alphas = alphas_0;
    return _S303;
}

__device__ float3  tangentToWorld(float3  v_0, float3  n_1)
{
    float3  a_1 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S304 = (F32_abs((dot_0(n_1, a_1)))) > 0.9999847412109375f;
    float3  a_2;
    if(_S304)
    {
        float3  _S305 = make_float3 (1.0f, 0.0f, 0.0f);
        a_2 = _S305;
    }
    else
    {
        a_2 = a_1;
    }
    float3  _S306 = cross_0(n_1, a_2);
    float3  _S307 = ((((_S306)) * make_float3(rnorm3df(((_S306)).x, ((_S306)).y, ((_S306)).z))));
    float3  _S308 = cross_0(n_1, _S307);
    return make_float3 (v_0.x) * _S307 + make_float3 (v_0.y) * n_1 + make_float3 (v_0.z) * _S308;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_0, float3  n_i_0)
{
    float _S309 = material_0.roughness;
    float _S310 = _S309 * _S309;
    bool _S311 = (material_0.anisotropy) == 0.0f;
    bool _S312;
    if(_S311)
    {
        _S312 = true;
    }
    else
    {
        _S312 = !(_S310 > 0.0f);
    }
    if(_S312)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    float3  _S313 = material_0.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_0.tangent));
    float3  _S314 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
    bool _S315 = (dot_0(_S313, _S313)) > 0.0f;
    float3  _S316 = _slang_select(_S315, _S313,_S314);
    float3  _S317 = ((((_S316)) * make_float3(rnorm3df(((_S316)).x, ((_S316)).y, ((_S316)).z))));
    float _S318 = 6.28318548202514648f * material_0.anisotropic_rotation;
    float _S319 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_0.anisotropy))))));
    float _S320 = 1.0f / _S319;
    bool _S321 = (material_0.anisotropy) < 0.0f;
    float _S322 = _slang_select(_S321, _S320,_S319);
    return AnisotropicFrame_x24init_0(_S317 * make_float3 ((F32_cos((_S318)))) + cross_0(n_i_0, _S317) * make_float3 ((F32_sin((_S318)))), make_float2 (_S310 / _S322, _S310 * _S322));
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S323;
    (&_S323)->on = on_0;
    (&_S323)->albedo = albedo_0;
    return _S323;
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
    SheenProfile _S324 = SheenProfile_x24init_0(false, 0.0f);
    float _S325 = rgb_to_greyscale(material_1.sheen);
    bool _S326 = _S325 > 0.0f;
    SheenProfile profile_0;
    if(_S326)
    {
        float _S327 = clamp_1((F32_sqrt(((F32_max((dot_0(n_i_1, v_1)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S328 = (U32_min((uint(_S327)), (22U)));
        float _S329 = (F32_sqrt((0.05000000074505806f)));
        float _S330 = (F32_sqrt((0.00999999977648258f)));
        bool _S331 = (material_1.velvet) > 0.0f;
        float _S332 = _slang_select(_S331, _S330,_S329);
        float _S333 = (clamp_1((F32_sqrt(((F32_max((material_1.sheen_roughness), (0.0f)))))), _S332, 1.0f) - _S332) / (1.0f - _S332) * 23.0f;
        uint _S334 = (U32_min((uint(_S333)), (22U)));
        uint _S335 = _S328 * 24U + _S334;
        float _S336 = _S327 - float(_S328);
        float _S337 = _S333 - float(_S334);
        if(_S331)
        {
            uint _S338 = _S335 + 24U;
            float _S339 = VELVET_ALBEDO_0[_S335] + (VELVET_ALBEDO_0[_S338] - VELVET_ALBEDO_0[_S335]) * _S336;
            uint _S340 = _S335 + 1U;
            float _S341 = VELVET_ALBEDO_0[_S340] + (VELVET_ALBEDO_0[_S338 + 1U] - VELVET_ALBEDO_0[_S340]) * _S336;
            SheenProfile _S342 = SheenProfile_x24init_0(true, _S339 + (_S341 - _S339) * _S337);
            profile_0 = _S342;
        }
        else
        {
            uint _S343 = _S335 + 24U;
            float _S344 = SHEEN_ALBEDO_0[_S335] + (SHEEN_ALBEDO_0[_S343] - SHEEN_ALBEDO_0[_S335]) * _S336;
            uint _S345 = _S335 + 1U;
            float _S346 = SHEEN_ALBEDO_0[_S345] + (SHEEN_ALBEDO_0[_S343 + 1U] - SHEEN_ALBEDO_0[_S345]) * _S336;
            SheenProfile _S347 = SheenProfile_x24init_0(true, (F32_exp((_S344 + (_S346 - _S344) * _S337))));
            profile_0 = _S347;
        }
    }
    else
    {
        profile_0 = _S324;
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
    BSDFLobes _S348;
    (&_S348)->v_dot_h = v_dot_h_0;
    (&_S348)->n_dot_h = n_dot_h_0;
    (&_S348)->refracted = refracted_1;
    (&_S348)->F = F_0;
    (&_S348)->F_greyscale = F_greyscale_0;
    (&_S348)->reflect_weight = reflect_weight_0;
    (&_S348)->diffuse_weight = diffuse_weight_0;
    (&_S348)->refract_weight = refract_weight_0;
    (&_S348)->p_diffuse = p_diffuse_0;
    (&_S348)->p_reflect = p_reflect_0;
    (&_S348)->p_refract = p_refract_0;
    (&_S348)->translucent_share = translucent_share_0;
    (&_S348)->sheen = sheen_0;
    (&_S348)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S348)->view = view_0;
    (&_S348)->tangent = tangent_1;
    (&_S348)->alphas = alphas_1;
    (&_S348)->visible = visible_0;
    (&_S348)->p_toon = p_toon_0;
    (&_S348)->toon = toon_0;
    (&_S348)->toon_a = toon_a_0;
    (&_S348)->toon_s = toon_s_0;
    (&_S348)->toon_b = toon_b_0;
    (&_S348)->toon_glossy = toon_glossy_0;
    (&_S348)->toon_norm = toon_norm_0;
    (&_S348)->toon_view = toon_view_0;
    (&_S348)->toon_axis = toon_axis_0;
    return _S348;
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
    float3  _S349 = make_float3 (alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z);
    float3  _S350 = ((((_S349)) * make_float3(rnorm3df(((_S349)).x, ((_S349)).y, ((_S349)).z))));
    float _S351 = _S350.x;
    float _S352 = _S350.y;
    float _S353 = _S351 * _S351 + _S352 * _S352;
    float3  _S354 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S355 = make_float3 (- _S352, _S351, 0.0f);
    float _S356 = (rsqrtf((_S353)));
    float3  _S357 = _S355 * make_float3 (_S356);
    bool _S358 = _S353 > 0.0f;
    float3  _S359 = _slang_select(_S358, _S357,_S354);
    float3  _S360 = cross_0(_S350, _S359);
    float _S361 = (F32_sqrt((U1_0)));
    float _S362 = 6.28318548202514648f * U2_0;
    float _S363 = _S361 * (F32_cos((_S362)));
    float t2_0 = _S361 * (F32_sin((_S362)));
    float _S364 = 0.5f * (1.0f + _S350.z);
    float t2_1 = (1.0f - _S364) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S363 * _S363)))))) + _S364 * t2_0;
    float3  _S365 = make_float3 (_S363) * _S359 + make_float3 (t2_1) * _S360;
    float _S366 = unshared_0(_S363);
    float _S367 = unshared_0(_S363);
    float3  _S368 = _S365 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S366 * _S367 - t2_1 * t2_1))))))) * _S350;
    float3  _S369 = make_float3 (alpha_0 * _S368.x, alpha_0 * _S368.y, (F32_max((0.0f), (_S368.z))));
    float3  _S370 = ((((_S369)) * make_float3(rnorm3df(((_S369)).x, ((_S369)).y, ((_S369)).z))));
    return _S370;
}

__device__ float3  worldToTangent(float3  v_2, float3  n_3)
{
    float3  a_3 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S371 = (F32_abs((dot_0(n_3, a_3)))) > 0.9999847412109375f;
    float3  a_4;
    if(_S371)
    {
        float3  _S372 = make_float3 (1.0f, 0.0f, 0.0f);
        a_4 = _S372;
    }
    else
    {
        a_4 = a_3;
    }
    float3  _S373 = cross_0(n_3, a_4);
    float3  _S374 = ((((_S373)) * make_float3(rnorm3df(((_S373)).x, ((_S373)).y, ((_S373)).z))));
    float3  _S375 = cross_0(n_3, _S374);
    return make_float3 (dot_0(v_2, _S374), dot_0(v_2, n_3), dot_0(v_2, _S375));
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_3, float3  n_i_2, float alpha_1, AnisotropicFrame frame_0, uint * random_state_2)
{
    Random _S376 = pcg(*random_state_2);
    Random _S377 = pcg(_S376.state);
    *random_state_2 = _S377.state;
    float _S378 = frame_0.alphas.x;
    bool _S379 = _S378 > 0.0f;
    if(_S379)
    {
        float3  _S380 = anisotropicLocal(v_3, frame_0.tangent, n_i_2);
        float _S381 = frame_0.alphas.y;
        float3  _S382 = make_float3 (_S378 * _S380.x, _S381 * _S380.y, _S380.z);
        float3  _S383 = ((((_S382)) * make_float3(rnorm3df(((_S382)).x, ((_S382)).y, ((_S382)).z))));
        float3  _S384 = sampleGGXVNDF(_S383, 1.0f, _S376.value, _S377.value);
        float3  _S385 = make_float3 (_S378 * _S384.x, _S381 * _S384.y, _S384.z);
        float3  _S386 = ((((_S385)) * make_float3(rnorm3df(((_S385)).x, ((_S385)).y, ((_S385)).z))));
        return make_float3 (_S386.x) * frame_0.tangent + make_float3 (_S386.y) * cross_0(n_i_2, frame_0.tangent) + make_float3 (_S386.z) * n_i_2;
    }
    float3  _S387 = worldToTangent(v_3, n_i_2);
    float3  _S388 = sampleGGXVNDF(float3 {_S387.x, _S387.z, _S387.y}, alpha_1, _S376.value, _S377.value);
    float3  _S389 = float3 {_S388.x, _S388.z, _S388.y};
    float3  _S390 = tangentToWorld(_S389, n_i_2);
    return _S390;
}

__device__ float3  sampledHalf(float3  in_dir_0, float3  n_4, BSDFMaterial material_2, uint random_state_3, AnisotropicFrame frame_1)
{
    uint state_2 = random_state_3;
    float3  _S391 = negate_0(in_dir_0);
    float _S392 = sign_0(dot_0(n_4, _S391));
    float _S393 = material_2.roughness;
    float3  _S394 = sampleHalfVector(_S391, n_4 * make_float3 (_S392), _S393 * _S393, frame_1, &state_2);
    return _S394;
}

__device__ float3  refractedHalf(float3  in_dir_1, float3  out_dir_0, float3  n_5, float eta_i_0, float eta_o_0)
{
    float3  _S395 = negate_0(in_dir_1);
    float3  _S396 = negate_0(make_float3 (eta_i_0) * _S395 + make_float3 (eta_o_0) * out_dir_0);
    float3  _S397 = ((((_S396)) * make_float3(rnorm3df(((_S396)).x, ((_S396)).y, ((_S396)).z))));
    float _S398 = sign_0(dot_0(n_5, _S395));
    float _S399 = sign_0(dot_0(_S396, n_5 * make_float3 (_S398)));
    return _S397 * make_float3 (_S399);
}

__device__ float3  reflectedHalf(float3  in_dir_2, float3  out_dir_1)
{
    float3  _S400 = negate_0(in_dir_2);
    float3  _S401 = _S400 + out_dir_1;
    float3  _S402 = ((((_S401)) * make_float3(rnorm3df(((_S401)).x, ((_S401)).y, ((_S401)).z))));
    return _S402;
}

static __device__ float3  refract_0(float3  i_5, float3  n_6, float eta_0)
{
    float _S403 = dot_0(n_6, i_5);
    float _S404 = 1.0f - eta_0 * eta_0 * (1.0f - _S403 * _S403);
    if(_S404 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_5 - make_float3 (eta_0 * _S403 + (F32_sqrt((_S404)))) * n_6;
}

__device__ float fresnel(float cos_theta_0, float eta_i_1, float eta_o_1)
{
    float _S405 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S406 = eta_i_1 / eta_o_1 * _S405;
    bool _S407 = _S406 < 1.0f;
    float kr_0;
    if(_S407)
    {
        float _S408 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S406 * _S406))))));
        bool _S409 = eta_i_1 == eta_o_1;
        float _S410 = _slang_select(_S409, cos_theta_0,_S408);
        float _S411 = eta_o_1 * cos_theta_0;
        float _S412 = eta_i_1 * _S410;
        float _S413 = (_S411 - _S412) / (_S411 + _S412);
        float _S414 = eta_i_1 * cos_theta_0;
        float _S415 = eta_o_1 * _S410;
        float _S416 = (_S414 - _S415) / (_S414 + _S415);
        float _S417 = (_S413 * _S413 + _S416 * _S416) / 2.0f;
        kr_0 = _S417;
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
    float _S418 = alpha_2 * alpha_2;
    float _S419 = 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S418 + (1.0f - _S418) * n_dot_x_0 * n_dot_x_0))));
    bool _S420 = alpha_2 > 0.0f;
    float _S421 = _slang_select(_S420, _S419,1.0f);
    return _S421;
}

__device__ float anisotropicG1(float3  w_1, float2  alphas_2)
{
    float _S422 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S422 / (_S422 + length_0(make_float3 (alphas_2.x * w_1.x, alphas_2.y * w_1.y, _S422)));
}

__device__ float anisotropicD(float3  h_0, float2  alphas_3)
{
    float _S423 = alphas_3.x;
    float _S424 = h_0.x / _S423;
    float _S425 = alphas_3.y;
    float _S426 = h_0.y / _S425;
    float _S427 = h_0.z;
    float _S428 = _S424 * _S424 + _S426 * _S426 + _S427 * _S427;
    return 1.0f / (F32_max((3.14159274101257324f * _S423 * _S425 * _S428 * _S428), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ BSDFLobes bsdfLobes(float3  in_dir_3, float3  v_4, float3  n_i_3, float3  ggx_n_0, BSDFMaterial material_3, float eta_i_2, float eta_o_2, AnisotropicFrame frame_2, SheenProfile sheen_profile_0)
{
    float _S429 = dot_0(ggx_n_0, v_4);
    float _S430 = dot_0(n_i_3, ggx_n_0);
    float _S431 = eta_i_2 / eta_o_2;
    float3  _S432 = refract_0(in_dir_3, ggx_n_0, _S431);
    float3  _S433 = ((((_S432)) * make_float3(rnorm3df(((_S432)).x, ((_S432)).y, ((_S432)).z))));
    float _S434 = (F32_min(((F32_sqrt((material_3.specular_level))) * (F32_abs((eta_i_2 - eta_o_2))) / (eta_i_2 + eta_o_2)), (0.9999847412109375f)));
    float _S435 = _S434 * _S434;
    float _S436 = (1.0f + _S434) / (1.0f - _S434);
    float _S437 = (F32_abs((_S429)));
    bool _S438 = eta_i_2 > eta_o_2;
    float _S439 = _slang_select(_S438, _S436,1.0f);
    float _S440 = _slang_select(_S438, 1.0f,_S436);
    float _S441 = fresnel(_S437, _S439, _S440);
    bool _S442 = (eta_i_2 * eta_i_2 * (1.0f - _S429 * _S429)) >= (eta_o_2 * eta_o_2);
    float3  _S443 = material_3.specular_tint * make_float3 (_S435);
    float3  _S444 = _S443 + (make_float3 (1.0f) - _S443) * make_float3 (_S441 - _S435) / make_float3 (1.0f - _S435);
    float3  _S445 = make_float3 (1.0f);
    float3  _S446 = _slang_select(_S442, _S445,_S444);
    float3  _S447 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  view_1;
    float3  scale_1;
    if(sheen_profile_0.on)
    {
        float _S448 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S449 = make_float3 (1.0f) - material_3.sheen * make_float3 (_S448);
        float _S450 = rgb_to_greyscale(material_3.sheen);
        float _S451 = _S450 * _S448;
        float3  _S452 = material_3.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S451;
        sheen_1 = _S452;
        view_1 = v_4;
        scale_1 = _S449;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S447;
        view_1 = _S447;
        scale_1 = _S445;
    }
    float _S453 = material_3.toon.x;
    bool _S454 = _S453 < 0.0f;
    float _S455 = (F32_abs((_S453)));
    bool _S456 = _S455 > 0.0f;
    float toon_component_0;
    float toon_a_1;
    float toon_s_1;
    float toon_b_1;
    float toon_norm_1;
    float toon_view_1;
    float3  toon_1;
    float3  toon_axis_1;
    bool _S457;
    if(_S456)
    {
        float _S458 = (F32_min((_S455), (1.0f)));
        float3  scale_2 = scale_1 * make_float3 (1.0f - _S458);
        float _S459 = rgb_to_greyscale(material_3.albedo);
        float _S460 = _S458 * _S459;
        float3  _S461 = make_float3 (_S458) * material_3.albedo;
        float toon_a_2 = clamp_1(material_3.toon.y / _S453, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
        float toon_s_2 = clamp_1(material_3.toon.z / _S453, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
        float _S462 = (F32_min((toon_a_2 + toon_s_2), (1.57079637050628662f)));
        if(_S454)
        {
            toon_component_0 = 1.0f - (F32_cos(((F32_min((_S462), (toon_a_2))))));
        }
        else
        {
            float _S463 = (F32_sin(((F32_min((_S462), (toon_a_2))))));
            toon_component_0 = _S463 * _S463 / 2.0f;
        }
        bool _S464 = _S462 > toon_a_2;
        if(_S464)
        {
            _S457 = toon_s_2 > 0.0f;
        }
        else
        {
            _S457 = false;
        }
        if(_S457)
        {
            if(_S454)
            {
                float _S465 = (F32_cos((toon_a_2)));
                float _S466 = (F32_cos((_S462)));
                toon_a_1 = (1.0f + toon_a_2 / toon_s_2) * (_S465 - _S466) - ((F32_sin((_S462))) - _S462 * _S466 - ((F32_sin((toon_a_2))) - toon_a_2 * _S465)) / toon_s_2;
            }
            else
            {
                float _S467 = 2.0f * toon_a_2;
                float _S468 = (F32_cos((_S467)));
                float _S469 = 2.0f * _S462;
                float _S470 = (F32_cos((_S469)));
                toon_a_1 = (1.0f + toon_a_2 / toon_s_2) * (_S468 - _S470) / 4.0f - ((F32_sin((_S469))) / 8.0f - _S462 * _S470 / 4.0f - ((F32_sin((_S467))) / 8.0f - toon_a_2 * _S468 / 4.0f)) / toon_s_2;
            }
            float integral_0 = toon_component_0 + toon_a_1;
            toon_component_0 = integral_0;
        }
        float _S471 = 6.28318548202514648f * toon_component_0;
        float _S472 = dot_0(n_i_3, v_4);
        float _S473 = (F32_acos(((F32_min((_S472), (1.0f))))));
        if(_S473 < toon_a_2)
        {
            toon_component_0 = 1.0f;
        }
        else
        {
            toon_component_0 = (F32_max((1.0f - (_S473 - toon_a_2) / (F32_max((toon_s_2), (0.0000152587890625f)))), (0.0f)));
        }
        if(_S454)
        {
            float3  _S474 = make_float3 (2.0f * _S472) * n_i_3 - v_4;
            float3  _S475 = ((((_S474)) * make_float3(rnorm3df(((_S474)).x, ((_S474)).y, ((_S474)).z))));
            scale_1 = _S475;
        }
        else
        {
            scale_1 = n_i_3;
        }
        float _S476 = toon_component_0;
        toon_component_0 = _S460;
        toon_1 = _S461;
        toon_a_1 = toon_a_2;
        toon_s_1 = toon_s_2;
        toon_b_1 = _S462;
        toon_norm_1 = _S471;
        toon_view_1 = _S476;
        toon_axis_1 = scale_1;
        scale_1 = scale_2;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S447;
        toon_a_1 = 0.0f;
        toon_s_1 = 0.0f;
        toon_b_1 = 0.0f;
        toon_norm_1 = 1.0f;
        toon_view_1 = 0.0f;
        toon_axis_1 = n_i_3;
    }
    float3  _S477 = mix_0(_S446, material_3.albedo, material_3.metallic);
    float3  F_1 = _S477 * scale_1;
    float _S478 = rgb_to_greyscale(F_1);
    float3  _S479 = reflect_0(in_dir_3, ggx_n_0);
    float _S480 = material_3.roughness;
    float _S481 = smithG1(_S480 * _S480, (F32_max((dot_0(n_i_3, _S479)), (0.0f))));
    bool _S482 = (frame_2.alphas.x) > 0.0f;
    float G1_l_0;
    if(_S482)
    {
        float3  _S483 = anisotropicLocal(_S479, frame_2.tangent, n_i_3);
        float _S484 = anisotropicG1(_S483, frame_2.alphas);
        G1_l_0 = _S484;
    }
    else
    {
        G1_l_0 = _S481;
    }
    float _S485 = 1.0f - material_3.metallic;
    float3  _S486 = make_float3 ((1.0f - material_3.transmission) * _S485) * (make_float3 (1.0f) - _S446 * make_float3 (G1_l_0)) * scale_1;
    float3  _S487 = make_float3 (material_3.transmission * _S485) * (make_float3 (1.0f) - _S446) * scale_1;
    float _S488 = (F32_max((_S478), (0.0f)));
    float _S489 = rgb_to_greyscale(_S486);
    float _S490 = (F32_max((_S489), (0.0f)));
    float _S491 = rgb_to_greyscale(_S487);
    float _S492 = sign_0(length_0(_S433));
    float _S493 = (F32_max((_S491 * _S492), (0.0f)));
    float _S494 = _S488 + _S490 + _S493 + toon_component_0;
    float _S495 = (F32_min((sheen_component_0), (1.0f)));
    bool _S496 = sheen_component_0 > 0.0f;
    if(_S496)
    {
        _S457 = !(_S494 > 0.0f);
    }
    else
    {
        _S457 = false;
    }
    float _S497 = _slang_select(_S457, 1.0f,_S495);
    float _S498 = (1.0f - _S497) / (F32_max((_S494), (0.0000152587890625f)));
    float _S499 = _S490 * _S498;
    float _S500 = _S488 * _S498;
    float _S501 = _S493 * _S498;
    float visible_1;
    if(_S482)
    {
        float3  _S502 = anisotropicLocal(v_4, frame_2.tangent, n_i_3);
        float _S503 = anisotropicG1(_S502, frame_2.alphas);
        float3  _S504 = anisotropicLocal(ggx_n_0, frame_2.tangent, n_i_3);
        float _S505 = anisotropicD(_S504, frame_2.alphas);
        float _S506 = _S503 * _S505;
        visible_1 = _S506;
    }
    else
    {
        visible_1 = 0.0f;
    }
    return BSDFLobes_x24init_0(_S429, _S430, _S433, F_1, _S478, 1.0f, _S486, _S487, _S499, _S500, _S501, 0.0f, sheen_1, _S497, view_1, frame_2.tangent, frame_2.alphas, visible_1, toon_component_0 * _S498, toon_1, toon_a_1, toon_s_1, toon_b_1, _S454, toon_norm_1, toon_view_1, toon_axis_1);
}

__device__ float translucentShare(BSDFMaterial material_4)
{
    float _S507 = rgb_to_greyscale(material_4.translucent);
    float _S508 = rgb_to_greyscale(material_4.albedo);
    float _S509 = _S507 / (_S508 + _S507);
    bool _S510 = _S507 > 0.0f;
    float _S511 = _slang_select(_S510, _S509,0.0f);
    return _S511;
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float l_dot_h_0, float n_i_dot_v_0, float alpha_3, BSDFLobes lobes_0, float eta_i_3, float eta_o_3)
{
    float _S512 = lobes_0.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S513 = lobes_0.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S514 = 1.0f - lobes_0.translucent_share;
    bool _S515 = n_i_dot_l_0 < 0.0f;
    float _S516 = _slang_select(_S515, lobes_0.translucent_share,_S514);
    float _S517 = _S513 * _S516;
    bool _S518 = (lobes_0.translucent_share) > 0.0f;
    float _S519 = _slang_select(_S518, _S517,_S512);
    bool _S520 = n_i_dot_v_0 > 0.0f;
    float _S521 = _slang_select(_S520, _S519,0.0f);
    return _S521;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_0, float3  n_i_4, float alpha_4, BSDFMaterial material_5, BSDFLobes lobes_1)
{
    bool _S522 = (dot_0(n_i_4, l_0)) < 0.0f;
    float3  _S523 = _slang_select(_S522, material_5.translucent,material_5.albedo);
    float _S524 = 1.0f - lobes_1.translucent_share;
    float _S525 = _slang_select(_S522, lobes_1.translucent_share,_S524);
    float3  _S526 = _S523 / make_float3 (_S525);
    bool _S527 = (lobes_1.translucent_share) > 0.0f;
    float3  _S528 = _slang_select(_S527, _S526,material_5.albedo);
    return lobes_1.diffuse_weight * _S528 / make_float3 (lobes_1.p_diffuse);
}

__device__ float trowbridgeReitz(float alpha_5, float n_dot_h_1)
{
    float _S529 = alpha_5 * alpha_5;
    float _S530 = (1.0f - n_dot_h_1) * (1.0f + n_dot_h_1) + _S529 * n_dot_h_1 * n_dot_h_1;
    return _S529 / (F32_max((3.14159274101257324f * _S530 * _S530), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float n_i_dot_v_1, float alpha_6, BSDFLobes lobes_2)
{
    float _S531 = smithG1(alpha_6, n_i_dot_v_1);
    float _S532 = _S531 * lobes_2.v_dot_h;
    float _S533 = trowbridgeReitz(alpha_6, lobes_2.n_dot_h);
    float _S534 = _S532 * _S533 / n_i_dot_v_1;
    bool _S535 = alpha_6 > 0.0f;
    bool _S536;
    if(_S535)
    {
        _S536 = (lobes_2.v_dot_h) > 0.0f;
    }
    else
    {
        _S536 = false;
    }
    if(_S536)
    {
        _S536 = (lobes_2.n_dot_h) > 0.0f;
    }
    else
    {
        _S536 = false;
    }
    if(_S536)
    {
        _S536 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S536 = false;
    }
    float _S537 = _slang_select(_S536, _S534,0.0f);
    bool _S538 = (lobes_2.alphas.x) > 0.0f;
    float pdf_h_0;
    if(_S538)
    {
        float _S539 = lobes_2.visible * lobes_2.v_dot_h / n_i_dot_v_1;
        bool _S540 = (lobes_2.v_dot_h) > 0.0f;
        if(_S540)
        {
            _S536 = (lobes_2.n_dot_h) > 0.0f;
        }
        else
        {
            _S536 = false;
        }
        if(_S536)
        {
            _S536 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S536 = false;
        }
        float _S541 = _slang_select(_S536, _S539,0.0f);
        pdf_h_0 = _S541;
    }
    else
    {
        pdf_h_0 = _S537;
    }
    return pdf_h_0;
}

__device__ __forceinline__ float refractPDF(float n_i_dot_l_1, float l_dot_h_1, float n_i_dot_v_2, float alpha_7, BSDFLobes lobes_3, float eta_i_4, float eta_o_4)
{
    float _S542 = vndfPDF(n_i_dot_v_2, alpha_7, lobes_3);
    float _S543 = eta_i_4 * lobes_3.v_dot_h + eta_o_4 * l_dot_h_1;
    float _S544 = lobes_3.p_refract * _S542 * eta_o_4 * eta_o_4 * (F32_abs((l_dot_h_1))) / (_S543 * _S543);
    bool _S545 = eta_i_4 != eta_o_4;
    bool _S546;
    if(_S545)
    {
        _S546 = l_dot_h_1 < 0.0f;
    }
    else
    {
        _S546 = false;
    }
    float _S547 = _slang_select(_S546, _S544,0.0f);
    return _S547;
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
    float _S548 = - dot_0(n_i_5, l_1);
    float _S549 = smithG1(alpha_8, (F32_max((_S548), (0.0f))));
    bool _S550 = (lobes_4.alphas.x) > 0.0f;
    float G1_l_1;
    if(_S550)
    {
        float3  _S551 = negate_0(n_i_5);
        float3  _S552 = anisotropicLocal(l_1, lobes_4.tangent, _S551);
        float _S553 = anisotropicG1(_S552, lobes_4.alphas);
        G1_l_1 = _S553;
    }
    else
    {
        G1_l_1 = _S549;
    }
    return lobes_4.refract_weight * make_float3 (G1_l_1) * sqrt_0(material_6.albedo) / make_float3 (lobes_4.p_refract);
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_2, float l_dot_h_2, float n_i_dot_v_3, float alpha_9, BSDFLobes lobes_5, float eta_i_5, float eta_o_5)
{
    float _S554 = lobes_5.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S555 = n_i_dot_l_2 > 0.0f;
    bool _S556;
    if(_S555)
    {
        _S556 = n_i_dot_v_3 > 0.0f;
    }
    else
    {
        _S556 = false;
    }
    float _S557 = _slang_select(_S556, _S554,0.0f);
    return _S557;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  n_i_6, float alpha_10, BSDFMaterial material_7, BSDFLobes lobes_6)
{
    float3  _S558 = l_2 + lobes_6.view;
    float3  _S559 = ((((_S558)) * make_float3(rnorm3df(((_S558)).x, ((_S558)).y, ((_S558)).z))));
    float _S560 = dot_0(n_i_6, _S559);
    float _S561 = (F32_max((dot_0(n_i_6, l_2)), (0.0f)));
    float _S562 = (F32_max((dot_0(n_i_6, lobes_6.view)), (0.0f)));
    float _S563 = 1.0f / (F32_max((material_7.sheen_roughness), (0.05000000074505806f)));
    float _S564 = 1.0f - _S560 * _S560;
    float _S565 = (2.0f + _S563) * (F32_pow(((F32_max((_S564), (0.0f)))), (0.5f * _S563))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S561 + _S562 - _S561 * _S562)), (0.0000152587890625f)));
    bool _S566 = (material_7.velvet) > 0.0f;
    float f_1;
    if(_S566)
    {
        float _S567 = (F32_max((material_7.sheen_roughness), (0.00999999977648258f)));
        float _S568 = _S567 * _S567;
        float _S569 = (F32_max((_S564), (0.0000152587890625f)));
        float _S570 = (F32_exp((- _S560 * _S560 / (_S569 * _S568)))) / (3.14159274101257324f * _S568 * _S569 * _S569) * (F32_min((1.0f), (2.0f * _S560 * (F32_min((_S561), (_S562))) / (F32_max(((F32_abs((dot_0(_S559, lobes_6.view))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S561 * _S562), (0.0000152587890625f)));
        f_1 = _S570;
    }
    else
    {
        f_1 = _S565;
    }
    return lobes_6.sheen * make_float3 (f_1 * _S561 * 2.0f * 3.14159274101257324f / lobes_6.p_sheen_velvet);
}

__device__ __forceinline__ float toonPDF(float n_i_dot_l_3, float l_dot_h_3, float n_i_dot_v_4, float alpha_11, BSDFLobes lobes_7, float eta_i_6, float eta_o_6)
{
    float _S571 = _slang_select(lobes_7.toon_glossy, l_dot_h_3,n_i_dot_l_3);
    float _S572 = (F32_acos((clamp_1(_S571, -1.0f, 1.0f))));
    float _S573;
    if(_S572 < (lobes_7.toon_a))
    {
        _S573 = 1.0f;
    }
    else
    {
        _S573 = (F32_max((1.0f - (_S572 - lobes_7.toon_a) / (F32_max((lobes_7.toon_s), (0.0000152587890625f)))), (0.0f)));
    }
    float _S574 = lobes_7.p_toon * _S573;
    float _S575 = _slang_select(lobes_7.toon_glossy, 1.0f,n_i_dot_l_3);
    float _S576 = _S574 * _S575 / lobes_7.toon_norm;
    bool _S577;
    if(lobes_7.toon_glossy)
    {
        _S577 = true;
    }
    else
    {
        _S577 = n_i_dot_l_3 > 0.0f;
    }
    float _S578 = _slang_select(_S577, _S576,0.0f);
    return _S578;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_3, float3  n_i_7, float alpha_12, BSDFMaterial material_8, BSDFLobes lobes_8)
{
    float _S579 = (F32_max((dot_0(n_i_7, l_3)), (0.0f)));
    float _S580 = _slang_select(lobes_8.toon_glossy, _S579,lobes_8.toon_view);
    return lobes_8.toon * make_float3 (_S580) / make_float3 (lobes_8.p_toon);
}

__device__ __forceinline__ float reflectPDF(float n_i_dot_l_4, float l_dot_h_4, float n_i_dot_v_5, float alpha_13, BSDFLobes lobes_9, float eta_i_7, float eta_o_7)
{
    float _S581 = vndfPDF(n_i_dot_v_5, alpha_13, lobes_9);
    float _S582 = lobes_9.p_reflect * _S581 / (4.0f * lobes_9.v_dot_h);
    bool _S583 = _S581 > 0.0f;
    float _S584 = _slang_select(_S583, _S582,0.0f);
    return _S584;
}

__device__ __forceinline__ float3  reflectBSDF(float3  l_4, float3  n_i_8, float alpha_14, BSDFMaterial material_9, BSDFLobes lobes_10)
{
    float _S585 = dot_0(n_i_8, l_4);
    float _S586 = smithG1(alpha_14, (F32_max((_S585), (0.0f))));
    bool _S587 = (lobes_10.alphas.x) > 0.0f;
    float G1_l_2;
    if(_S587)
    {
        float3  _S588 = anisotropicLocal(l_4, lobes_10.tangent, n_i_8);
        float _S589 = anisotropicG1(_S588, lobes_10.alphas);
        G1_l_2 = _S589;
    }
    else
    {
        G1_l_2 = _S586;
    }
    return make_float3 (lobes_10.reflect_weight * G1_l_2) * lobes_10.F / make_float3 (lobes_10.p_reflect);
}

__device__ __forceinline__ float3  BSDF(float3  in_dir_4, float3  out_dir_2, float3  n_8, BSDFMaterial material_10, float eta_i_8, float eta_o_8, bool refracted_2, uint random_state_4, FixedArray<float3 , 5>  * throughputs_0, FixedArray<float, 5>  * pdfs_0)
{
    float3  ggx_n_1;
    float3  _S590 = negate_0(in_dir_4);
    float _S591 = dot_0(n_8, _S590);
    float _S592 = sign_0(_S591);
    float3  _S593 = n_8 * make_float3 (_S592);
    AnisotropicFrame _S594 = anisotropicFrame(material_10, _S593);
    float _S595 = dot_0(_S593, out_dir_2);
    float _S596 = material_10.roughness;
    float _S597 = _S596 * _S596;
    SheenProfile _S598 = sheenProfile(_S590, _S593, material_10);
    float _S599 = rgb_to_greyscale(material_10.translucent);
    bool _S600 = _S599 > 0.0f;
    bool _S601 = (dot_0(n_8, out_dir_2) * _S591) < 0.0f;
    uint _S602;
    if((F32_abs((material_10.toon.x))) > 0.0f)
    {
        _S602 = 5U;
    }
    else
    {
        _S602 = 4U;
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
        float3  _S603 = make_float3 (0.0f);
        (*throughputs_0)[i_8] = _S603;
        (*pdfs_0)[i_8] = 0.0f;
        uint i_9 = i_8 + 1U;
        i_8 = i_9;
    }
    float3  _S604 = make_float3 (0.0f);
    BSDFLobes _S605 = BSDFLobes_x24init_0(0.0f, 0.0f, _S604, _S604, 0.0f, 0.0f, _S604, _S604, 0.0f, 0.0f, 0.0f, 0.0f, _S604, 0.0f, _S604, _S604, make_float2 (0.0f), 0.0f, 0.0f, _S604, 0.0f, 0.0f, 0.0f, false, 1.0f, 0.0f, _S604);
    BSDFLobes lobe_terms_0 = _S605;
    uint half_of_0 = 4294967295U;
    float3  ggx_n_2 = _S604;
    i_8 = 0U;
    for(;;)
    {
        if(i_8 < _S602)
        {
        }
        else
        {
            break;
        }
        uint _S606;
        if(i_8 == 3U)
        {
            _S606 = 4U;
        }
        else
        {
            if(i_8 == 4U)
            {
                _S606 = 6U;
            }
            else
            {
                _S606 = i_8;
            }
        }
        bool _S607 = _S606 == 0U;
        bool _S608;
        if(_S607)
        {
            _S608 = _S600;
        }
        else
        {
            _S608 = false;
        }
        bool _S609;
        if(_S608)
        {
            _S609 = _S601;
        }
        else
        {
            _S609 = _S606 == 1U;
        }
        bool _S610 = _S609 != refracted_2;
        if(_S610)
        {
            ggx_n_1 = ggx_n_2;
            uint i_10 = i_8 + 1U;
            ggx_n_2 = ggx_n_1;
            i_8 = i_10;
            continue;
        }
        uint _S611;
        if(_S606 == 6U)
        {
            _S611 = 0U;
        }
        else
        {
            if(_S606 == 4U)
            {
                _S611 = 2U;
            }
            else
            {
                _S611 = _S606;
            }
        }
        bool _S612 = _S611 != half_of_0;
        uint half_of_1;
        if(_S612)
        {
            bool _S613 = _S611 == 0U;
            if(_S613)
            {
                float3  _S614 = sampledHalf(in_dir_4, n_8, material_10, random_state_4, _S594);
                ggx_n_1 = _S614;
            }
            else
            {
                bool _S615 = _S611 == 1U;
                if(_S615)
                {
                    float3  _S616 = refractedHalf(in_dir_4, out_dir_2, n_8, eta_i_8, eta_o_8);
                    ggx_n_1 = _S616;
                }
                else
                {
                    float3  _S617 = reflectedHalf(in_dir_4, out_dir_2);
                    ggx_n_1 = _S617;
                }
            }
            float3  _S618 = negate_0(in_dir_4);
            BSDFLobes _S619 = bsdfLobes(in_dir_4, _S618, _S593, ggx_n_1, material_10, eta_i_8, eta_o_8, _S594, _S598);
            lobe_terms_0 = _S619;
            float _S620 = translucentShare(material_10);
            (&lobe_terms_0)->translucent_share = _S620;
            half_of_1 = _S611;
        }
        else
        {
            ggx_n_1 = ggx_n_2;
            half_of_1 = half_of_0;
        }
        switch(_S606)
        {
        case 0U:
            {
                float _S621 = diffusePDF(_S595, 0.0f, (F32_abs((_S591))), _S597, lobe_terms_0, eta_i_8, eta_o_8);
                (*pdfs_0)[int(0)] = _S621;
                float3  _S622 = diffuseBSDF(out_dir_2, _S593, _S597, material_10, lobe_terms_0);
                (*throughputs_0)[int(0)] = _S622;
                break;
            }
        case 1U:
            {
                float _S623 = refractPDF(_S595, dot_0(out_dir_2, ggx_n_1), (F32_abs((_S591))), _S597, lobe_terms_0, eta_i_8, eta_o_8);
                (*pdfs_0)[int(1)] = _S623;
                float3  _S624 = refractBSDF(out_dir_2, _S593, _S597, material_10, lobe_terms_0);
                (*throughputs_0)[int(1)] = _S624;
                break;
            }
        case 4U:
            {
                float _S625 = sheenVelvetPDF(_S595, 0.0f, (F32_abs((_S591))), _S597, lobe_terms_0, eta_i_8, eta_o_8);
                (*pdfs_0)[int(3)] = _S625;
                float3  _S626 = sheenVelvetBSDF(out_dir_2, _S593, _S597, material_10, lobe_terms_0);
                (*throughputs_0)[int(3)] = _S626;
                break;
            }
        case 6U:
            {
                float _S627 = toonPDF(_S595, dot_0(out_dir_2, (&lobe_terms_0)->toon_axis), (F32_abs((_S591))), _S597, lobe_terms_0, eta_i_8, eta_o_8);
                (*pdfs_0)[int(4)] = _S627;
                float3  _S628 = toonBSDF(out_dir_2, _S593, _S597, material_10, lobe_terms_0);
                (*throughputs_0)[int(4)] = _S628;
                break;
            }
        default:
            {
                float _S629 = reflectPDF(_S595, 0.0f, (F32_abs((_S591))), _S597, lobe_terms_0, eta_i_8, eta_o_8);
                (*pdfs_0)[int(2)] = _S629;
                float3  _S630 = reflectBSDF(out_dir_2, _S593, _S597, material_10, lobe_terms_0);
                (*throughputs_0)[int(2)] = _S630;
                break;
            }
        }
        half_of_0 = half_of_1;
        uint i_10 = i_8 + 1U;
        ggx_n_2 = ggx_n_1;
        i_8 = i_10;
    }
    i_8 = 0U;
    ggx_n_1 = _S604;
    for(;;)
    {
        if(i_8 < 5U)
        {
        }
        else
        {
            break;
        }
        bool _S631 = ((*pdfs_0)[i_8]) > 0.0f;
        if(_S631)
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
    bool _S632 = wrongSide_0(is_inside_2, false, dir_4, surface_1->geometry_n);
    float3  _S633 = BSDF(in_dir_5, dir_4, surface_1->smooth_n, surface_1->material, eta_1.x, eta_1.y, _S632, random_state_5, terms_0, pdfs_1);
    float3  _S634 = make_float3 (0.0f);
    uint i_12 = 0U;
    float3  f_3 = _S634;
    for(;;)
    {
        if(i_12 < 5U)
        {
        }
        else
        {
            break;
        }
        bool _S635 = ((*pdfs_1)[i_12]) > 0.0f;
        if(_S635)
        {
            float3  _S636 = (*terms_0)[i_12] * make_float3 ((*pdfs_1)[i_12]) / make_float3 ((*pdfs_1)[i_12] + pdf_0);
            (*terms_0)[i_12] = _S636;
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
    FKSurface _S637 = surface_2;
    FixedArray<float3 , 5>  terms_1;
    FixedArray<float, 5>  pdfs_2;
    float3  _S638 = skyLobes_0(in_dir_6, dir_5, &_S637, eta_2, is_inside_3, pdf_1, random_state_6, &terms_1, &pdfs_2);
    return _S638;
}

static __device__ SkySample SkySample_x24init_0(float3  dir_6, float3  radiance_0, float3  color_0, uint random_state_7)
{
    SkySample _S639;
    (&_S639)->dir = dir_6;
    (&_S639)->radiance = radiance_0;
    (&_S639)->color = color_0;
    (&_S639)->random_state = random_state_7;
    return _S639;
}

static __device__ __forceinline__ SkySample sampleSky_0(FKRay * ray_0, FKSurface * surface_3, float2  eta_3, bool is_inside_4, uint init_random_state_0, uint lobe_state_0, ShadowContext * context_2)
{
    uint2  _S640 = (fcptEnvironmentCdfSize());
    uint2  _S641 = make_uint2 (1U, 0U);
    uint2  _S642 = _S640 - _S641;
    Random _S643 = pcg(init_random_state_0);
    Random _S644 = pcg(_S643.state);
    Random _S645 = pcg(_S644.state);
    Random _S646 = pcg(_S645.state);
    uint _S647 = _S642.x;
    uint _S648 = searchCDF_0(make_uint2 (_S647, 0U), make_uint2 (0U, 1U), _S642.y, _S643.value);
    uint _S649 = searchCDF_0(make_uint2 (0U, _S648), _S641, _S647, _S644.value);
    float2  _S650 = make_float2 ((float)_S642.x, (float)_S642.y);
    float2  _S651 = (make_float2 (float(_S649), float(_S648)) + make_float2 (_S645.value, _S646.value)) / _S650 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S652 = _S651.y;
    float _S653 = (F32_sin((_S652)));
    float _S654 = _S651.x;
    float3  _S655 = skyFrame_0(make_float3 (_S653 * (F32_cos((_S654))), (F32_cos((_S652))), _S653 * (F32_sin((_S654)))));
    float _S656 = environmentPdf_0(_S655);
    float3  _S657 = skyBSDF(ray_0->unit_direction, _S655, *surface_3, eta_3, is_inside_4, _S656, lobe_state_0);
    bool _S658 = !(_S656 > 0.0f);
    bool _S659;
    if(_S658)
    {
        _S659 = true;
    }
    else
    {
        _S659 = all_1(_S657 == make_float3 (0.0f));
    }
    if(_S659)
    {
        float3  _S660 = make_float3 (0.0f);
        return SkySample_x24init_0(_S655, _S660, _S660, _S646.state);
    }
    float3  _S661 = skyRadiance_0(ray_0->origin, surface_3, is_inside_4, _S655, context_2, _S646.state);
    return SkySample_x24init_0(_S655, _S661, _S657 * _S661, _S646.state);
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
    SampleBSDF _S662 = (fcptConnectHair((surface_4->hair), ((&surface_4->material)->albedo), ((&surface_4->material)->specular_tint), (in_dir_7), (light_1->dir)));
    float3  _S663 = _S662.throughput * make_float3 (_S662.pdf);
    float _S664 = light_1->density;
    float _S665 = 1.0f + _S662.pdf * _S662.pdf / (light_1->density * light_1->density);
    bool _S666;
    if(competing_0)
    {
        _S666 = _S664 > 0.0f;
    }
    else
    {
        _S666 = false;
    }
    float _S667 = _slang_select(_S666, _S665,1.0f);
    return _S663 / make_float3 (_S667) * light_1->radiance;
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_7, float3  radiance_1, float density_0, uint random_state_8)
{
    TreeSample _S668;
    (&_S668)->dir = dir_7;
    (&_S668)->radiance = radiance_1;
    (&_S668)->density = density_0;
    (&_S668)->random_state = random_state_8;
    return _S668;
}

__device__ uint pickChild(LightNode first_1, LightNode second_1, float3  p_10, float3  normal_3, float * pick_0, float * probability_3)
{
    float _S669 = importance(first_1, p_10, normal_3);
    float _S670 = importance(second_1, p_10, normal_3);
    float2  _S671 = make_float2 (_S669, _S670);
    bool _S672 = _S669 == 0.0f;
    bool _S673;
    if(_S672)
    {
        _S673 = _S670 == 0.0f;
    }
    else
    {
        _S673 = false;
    }
    if(_S673)
    {
        return 2U;
    }
    float _S674 = _S669 + _S670;
    bool _S675 = _S670 > 0.0f;
    if(_S675)
    {
        _S673 = (*pick_0 * _S674) >= _S669;
    }
    else
    {
        _S673 = false;
    }
    uint _S676 = uint(_S673);
    float _S677 = (F32_min(((*pick_0 * _S674 - float(_S676) * _S669) / _slang_vector_get_element(_S671, _S676)), (0.99999994039535522f)));
    *pick_0 = _S677;
    float _S678 = *probability_3 * (_slang_vector_get_element(_S671, _S676) / _S674);
    *probability_3 = _S678;
    return _S676;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_11, float u1_0, float u2_0)
{
    float3  _S679 = center_1 - p_11;
    float _S680 = radius_1 * radius_1 / dot_0(_S679, _S679);
    float _S681 = u1_0 * _S680 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S680), (0.0f)))))));
    float _S682 = 2.0f * u1_0;
    bool _S683 = _S680 >= 1.0f;
    float _S684 = _slang_select(_S683, _S682,_S681);
    float _S685 = (F32_sqrt(((F32_max((_S684 * (2.0f - _S684)), (0.0f))))));
    float _S686 = 6.28318548202514648f * u2_0;
    float3  _S687 = make_float3 (_S685 * (F32_cos((_S686))), 1.0f - _S684, _S685 * (F32_sin((_S686))));
    float3  _S688 = ((((_S679)) * make_float3(rnorm3df(((_S679)).x, ((_S679)).y, ((_S679)).z))));
    float3  _S689 = tangentToWorld(_S687, _S688);
    return _S689;
}

__device__ float3  pointLightRadiance(float3  color_1, float intensity_0, float radius_2)
{
    return color_1 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S690 = center_2 - ray_1->origin;
    float _S691 = dot_0(_S690, ray_1->unit_direction);
    float _S692 = dot_0(_S690, _S690) - _S691 * _S691;
    float _S693 = radius_3 * radius_3;
    bool _S694 = _S692 > _S693;
    if(_S694)
    {
        return 4.294967296e+09f;
    }
    float _S695 = (F32_sqrt((_S693 - _S692)));
    float _S696 = _S691 - _S695;
    float _S697 = _S691 + _S695;
    bool _S698 = _S696 > 0.0000152587890625f;
    bool _S699;
    if(_S698)
    {
        _S699 = _S696 < max_len_0;
    }
    else
    {
        _S699 = false;
    }
    if(_S699)
    {
        return _S696;
    }
    bool _S700 = _S697 > 0.0000152587890625f;
    if(_S700)
    {
        _S699 = _S697 < max_len_0;
    }
    else
    {
        _S699 = false;
    }
    if(_S699)
    {
        return _S697;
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
    float _S701 = sign_0(dot_0(- dir_8, n_9));
    float3  _S702 = emissive_0 * make_float3 ((F32_max((_S701), (0.0f))));
    bool _S703 = ((true));
    float3  _S704 = _slang_select(_S703, emissive_0,_S702);
    return _S704;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_2, float3  geometry_n_1, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S705 = pcg(init_random_state_1);
    Random _S706 = pcg(_S705.state);
    Random _S707 = pcg(_S706.state);
    float3  _S708 = make_float3 (0.0f);
    TreeSample _S709 = TreeSample_x24init_0(_S708, _S708, 0.0f, _S707.state);
    TreeSample sample_0 = _S709;
    float3  _S710 = _slang_select(sided_0, _S708,smooth_n_2);
    float3  _S711 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_2;
    float pick_1 = _S705.value;
    float probability_4 = 1.0f;
    uint n_10 = 0U;
    for(;;)
    {
        uint4  _S712 = (fcptLightNode((n_10)));
        if((_S712.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S713 = (fcptLightSecond((n_10)));
        uint _S714 = n_10 + 1U;
        LightNode _S715 = (fcptLightBounds((_S714)));
        LightNode _S716 = (fcptLightBounds((_S713)));
        uint _S717 = pickChild(_S715, _S716, origin_4, _S710, &pick_1, &probability_4);
        bool _S718 = _S717 > 1U;
        if(_S718)
        {
            return sample_0;
        }
        bool _S719 = _S717 == 1U;
        uint _S720 = _slang_select(_S719, _S713,_S714);
        n_10 = _S720;
    }
    bool _S721 = n_10 == 0U;
    bool _S722;
    if(_S721)
    {
        LightNode _S723 = (fcptLightBounds((0U)));
        float _S724 = importance(_S723, origin_4, _S710);
        _S722 = !(_S724 > 0.0f);
    }
    else
    {
        _S722 = false;
    }
    if(_S722)
    {
        return sample_0;
    }
    uint4  _S725 = (fcptLightNode((n_10)));
    FKHit _S726 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    bool _S727 = (_S725.x) == 2U;
    float3  emitter_point_0;
    float3  lift_n_0;
    float3  shadow_1;
    FKHit emitter_0;
    if(_S727)
    {
        FKLight _S728 = (fcptLight((_S725.y)));
        if(sided_0)
        {
            float _S729 = sign_0(dot_0(geometry_n_1, _S728.position - origin_4));
            float3  lift_n_1 = smooth_n_2 * make_float3 (_S729);
            float3  _S730 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            emitter_point_0 = _S730;
            lift_n_0 = lift_n_1;
        }
        else
        {
            emitter_point_0 = _S711;
            lift_n_0 = smooth_n_2;
        }
        bool _S731 = (_S728.variance) == 0.0f;
        if(_S731)
        {
            float3  _S732 = _S728.position - emitter_point_0;
            float3  _S733 = ((((_S732)) * make_float3(rnorm3df(((_S732)).x, ((_S732)).y, ((_S732)).z))));
            (&sample_0)->dir = _S733;
            float3  _S734 = _S728.color * make_float3 (_S728.intensity) / make_float3 (dot_0(_S732, _S732) * probability_4);
            (&sample_0)->radiance = _S734;
            shadow_1 = _S732;
        }
        else
        {
            float3  _S735 = sampleSphere(_S728.position, _S728.variance, emitter_point_0, _S706.value, _S707.value);
            (&sample_0)->dir = _S735;
            float _S736 = sphereDensity(_S728.position, _S728.variance, emitter_point_0);
            float _S737 = probability_4 * _S736;
            (&sample_0)->density = _S737;
            float3  _S738 = pointLightRadiance(_S728.color, _S728.intensity, _S728.variance);
            float3  _S739 = _S738 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S739;
            FKRay _S740 = Ray_x24init_0(emitter_point_0, (&sample_0)->dir);
            float _S741 = raySphere_0(_S728.position, _S728.variance, &_S740, 4.294967296e+09f);
            float3  _S742 = (&sample_0)->dir * make_float3 (_S741);
            shadow_1 = _S742;
        }
        emitter_0 = _S726;
        emitter_point_0 = _S708;
    }
    else
    {
        uint _S743 = _S725.y;
        uint _S744 = (fcptTriangleOffset((_S743)));
        uint _S745 = _S744 + _S725.z;
        Matrix<float, 3, 3>  _S746 = (fcptWorldTriangle((_S743), (_S745)));
        float _S747 = (F32_sqrt((_S706.value)));
        float2  _S748 = make_float2 (_S747 * (1.0f - _S707.value), _S747 * _S707.value);
        float3  _S749 = mul_0(make_float3 (1.0f - _S747, _S748.x, _S748.y), _S746);
        if(sided_0)
        {
            float _S750 = sign_0(dot_0(geometry_n_1, _S749 - origin_4));
            float3  lift_n_2 = smooth_n_2 * make_float3 (_S750);
            float3  _S751 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            emitter_point_0 = _S751;
            lift_n_0 = lift_n_2;
        }
        else
        {
            bool _S752 = !((dot_0(smooth_n_2, _S749 - origin_4)) > 0.0f);
            if(_S752)
            {
                return sample_0;
            }
            emitter_point_0 = _S711;
            lift_n_0 = smooth_n_2;
        }
        FKHit emitter_1 = Hit_x24init_0(_S748, _S743, _S745, 0U, 0.0f);
        float3  _S753 = _S749 - emitter_point_0;
        float3  _S754 = ((((_S753)) * make_float3(rnorm3df(((_S753)).x, ((_S753)).y, ((_S753)).z))));
        (&sample_0)->dir = _S754;
        float _S755 = solidAngle(probability_4, cross_0(_S746.rows[int(1)] - _S746.rows[int(0)], _S746.rows[int(2)] - _S746.rows[int(0)]), _S753);
        (&sample_0)->density = _S755;
        bool _S756 = (fcptShadowFirst());
        bool _S757 = !_S756;
        if(_S757)
        {
            FKSurface _S758 = (fcptLightSurfaceAt((emitter_1), (_S749), (_S707.state), ((&sample_0)->dir), (context_3->depth), (length_0(_S749 - origin_4))));
            (&sample_0)->random_state = _S758.random_state;
            float3  _S759 = emitted_0(_S758.material.emissive, (&sample_0)->dir, _S758.smooth_n);
            float3  _S760 = _slang_select(_S758.skip, _S708,_S759);
            float3  _S761 = _S760 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S761;
        }
        shadow_1 = _S753;
        emitter_0 = emitter_1;
        emitter_point_0 = _S749;
    }
    FKHit _S762 = emitter_0;
    float3  _S763 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, _S707.state, &_S762);
    bool _S764 = (fcptShadowFirst());
    if(_S764)
    {
        _S722 = (emitter_0.instance_index) != 4294967295U;
    }
    else
    {
        _S722 = false;
    }
    if(_S722)
    {
        _S722 = !all_1(_S763 == _S708);
    }
    else
    {
        _S722 = false;
    }
    if(_S722)
    {
        FKSurface _S765 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (_S707.state), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S765.random_state;
        float3  _S766 = emitted_0(_S765.material.emissive, (&sample_0)->dir, _S765.smooth_n);
        float3  _S767 = _slang_select(_S765.skip, _S708,_S766);
        float3  _S768 = _S767 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S768;
    }
    float3  _S769 = (&sample_0)->radiance * _S763;
    bool _S770 = all_1(_S763 == _S708);
    float3  _S771 = _slang_select(_S770, _S708,_S769);
    (&sample_0)->radiance = _S771;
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
    float _S772 = 1.0f / (1.0f + b_1 / a_5 * (b_1 / a_5));
    bool _S773 = b_1 > 0.0f;
    float _S774 = _slang_select(_S773, _S772,1.0f);
    return _S774;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_1, float3  light_point_1)
{
    bool _S775 = vertex_0->none;
    if(_S775)
    {
        return 1.0f;
    }
    uint _S776 = (fcptLightSlot((*hit_1)));
    float _S777 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S776, light_point_1);
    float _S778 = powerHeuristic(vertex_0->pdf, _S777);
    return _S778;
}

static __device__ float3  environment_0(float3  dir_9, uint depth_0, uint lobe_0)
{
    uint2  _S779 = (fcptEnvironmentMapSize());
    bool _S780 = all_0(_S779 > make_uint2 (1U));
    if(_S780)
    {
        float3  _S781 = (fcptEnvMapSample((dir_9), (depth_0), (lobe_0)));
        return _S781;
    }
    float3  _S782 = (fcptAmbient());
    return _S782;
}

static __device__ bool environmentMapped_0()
{
    uint2  _S783 = (fcptEnvironmentCdfSize());
    bool _S784 = !all_0(_S783 > make_uint2 (1U));
    if(_S784)
    {
        return false;
    }
    uint2  _S785 = (fcptEnvironmentMapSize());
    return all_0(_S785 > make_uint2 (1U));
}

static __device__ float escapeWeight_0(float pdf_2, float3  dir_10)
{
    bool _S786 = pdf_2 <= 0.0f;
    bool _S787;
    if(_S786)
    {
        _S787 = true;
    }
    else
    {
        bool _S788 = environmentMapped_0();
        _S787 = !_S788;
    }
    if(_S787)
    {
        return 1.0f;
    }
    float _S789 = environmentPdf_0(dir_10);
    return pdf_2 / (pdf_2 + _S789);
}

static __device__ void restir_duplicates_0(uint3  global_invocation_id_1, uint3  local_invocation_id_0, uint local_invocation_index_3)
{
    uint2  _S790 = uint2 {global_invocation_id_1.x, global_invocation_id_1.y};
    int2  _S791 = make_int2 ((int)_S790.x, (int)_S790.y);
    uint _S792 = previousSeed_0(_S791);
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
            uint _S793 = previousSeed_0(_S791 + make_int2 (x_16, y_4));
            bool _S794 = _S793 == _S792;
            uint _S795 = _slang_select(_S794, 1U,0U);
            uint count_3 = count_2 + _S795;
            int x_17 = x_16 + int(1);
            x_16 = x_17;
            count_2 = count_3;
        }
        int y_5 = y_4 + int(1);
        y_4 = y_5;
    }
    float _S796 = float(count_2 - 1U) / 288.0f;
    bool _S797 = _S792 != 0U;
    float _S798 = _slang_select(_S797, _S796,0.0f);
    fcptStoreDuplication((_S791), (make_uint4 ((F32_asuint((_S798))), 0U, 0U, 0U)));
    return;
}

__device__ uint stream(uint seed_2, uint index_0)
{
    uint _S799 = hash(index_0);
    uint _S800 = hash(seed_2 ^ _S799);
    return _S800;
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
    float _S801 = rgb_to_greyscale(weight_0);
    bool _S802 = _S801 > 0.0f;
    bool _S803;
    if(_S802)
    {
        _S803 = _S801 < 3.00000000549775576e+38f;
    }
    else
    {
        _S803 = false;
    }
    bool _S804 = !_S803;
    if(_S804)
    {
        return;
    }
    bool _S805 = sel_2->sums;
    if(_S805)
    {
        float3  _S806 = sel_2->color + weight_0;
        sel_2->color = _S806;
        return;
    }
    float _S807 = sel_2->w_sum + _S801;
    sel_2->w_sum = _S807;
    float3  _S808 = sel_2->color + weight_0;
    sel_2->color = _S808;
    Random _S809 = pcg(sel_2->random_state);
    sel_2->random_state = _S809.state;
    bool _S810 = (_S809.value * sel_2->w_sum) <= _S801;
    if(_S810)
    {
        sel_2->r = candidate_0;
    }
    return;
}

__device__ void offerShifted(Selection * sel_3, Reservoir r_3, Shift shifted_0, float mis_0)
{
    Reservoir candidate_1 = r_3;
    float3  _S811 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_1)->f = _S811;
    float _S812 = r_3.jac * shifted_0.jac;
    (&candidate_1)->jac = _S812;
    offer(sel_3, candidate_1, make_float3 (mis_0) * shifted_0.f * make_float3 (r_3.w));
    return;
}

__device__ Reservoir finalize(Selection sel_4, float c_1)
{
    Reservoir r_4 = sel_4.r;
    float _S813 = rgb_to_greyscale((&r_4)->f);
    float _S814 = sel_4.w_sum / _S813;
    bool _S815 = _S813 > 0.0f;
    float _S816 = _slang_select(_S815, _S814,0.0f);
    (&r_4)->w = _S816;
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
    uint2  _S817 = uint2 {global_invocation_id_2.x, global_invocation_id_2.y};
    int2  _S818 = make_int2 ((int)_S817.x, (int)_S817.y);
    float3  _S819 = make_float3 (0.0f);
    FKHit _S820 = Hit_x24init_0(make_float2 (0.0f), 0U, 0U, 0U, 0.0f);
    Domain _S821 = Domain_x24init_0(_S819, _S819, &_S820, 0.0f, 0.0f);
    Domain dom_4 = _S821;
    bool _S822 = (fcptCurrentDomain((_S818), (&dom_4)));
    bool _S823 = !_S822;
    if(_S823)
    {
        Reservoir _S824 = (Reservoir{});
        fcptStoreReservoirPrevious((_S818), (_S824), ((&dom_4)->hit));
        return;
    }
    Reservoir _S825 = (fcptLoadReservoirTemporal((_S818)));
    FixedArray<int2 , 3>  partners_0;
    uint t_13 = 0U;
    uint domains_0 = 0U;
    float count_4 = 0.0f;
    float c_sum_0 = _S825.c;
    for(;;)
    {
        uint _S826 = (fcptRestirNeighbours());
        if(t_13 < _S826)
        {
        }
        else
        {
            break;
        }
        int2  _S827 = partner_0(_S818, t_13);
        partners_0[t_13] = _S827;
        Domain neighbor_0 = _S821;
        bool _S828 = (fcptCurrentDomain((_S827), (&neighbor_0)));
        if(_S828)
        {
            uint domains_1 = domains_0 | (1U << t_13);
            float count_5 = count_4 + 1.0f;
            uint4  _S829 = (fcptReservoirTemporal((_S827), (0U)));
            float c_sum_1 = c_sum_0 + (U32_asfloat((_S829.w)));
            domains_0 = domains_1;
            count_4 = count_5;
            c_sum_0 = c_sum_1;
        }
        uint t_14 = t_13 + 1U;
        t_13 = t_14;
    }
    float _S830 = _S825.c / (F32_max((count_4), (1.0f)));
    float _S831 = rgb_to_greyscale(_S825.f);
    bool _S832 = count_4 == 0.0f;
    float _S833 = _slang_select(_S832, 1.0f,0.0f);
    Selection _S834 = (Selection{});
    Selection sel_5 = _S834;
    uint _S835 = (fcptFrame());
    uint _S836 = hash(_S835);
    uint _S837 = global_invocation_id_2.x;
    uint2  _S838 = (fcptRenderSize());
    uint _S839 = stream(_S836, _S837 + _S838.x * global_invocation_id_2.y);
    uint _S840 = stream(_S839, 195U);
    (&sel_5)->random_state = _S840;
    t_13 = 0U;
    float canonical_mis_0 = _S833;
    for(;;)
    {
        uint _S841 = (fcptRestirNeighbours());
        if(t_13 < _S841)
        {
        }
        else
        {
            break;
        }
        int2  _S842 = partners_0[t_13];
        bool _S843 = ((domains_0 >> t_13) & 1U) != 0U;
        if(_S843)
        {
            Reservoir _S844 = (fcptLoadReservoirTemporal((_S842)));
            uint4  _S845 = (fcptShiftData((_S842), (t_13)));
            float4  _S846 = asfloat_0(_S845);
            uint4  _S847 = (fcptShiftData((_S818), (t_13)));
            float4  _S848 = asfloat_0(_S847);
            float _S849 = (_S844.c + _S830) / c_sum_0;
            bool _S850 = _S831 > 0.0f;
            float canonical_mis_1;
            if(_S850)
            {
                float _S851 = _S849 * _S830 * _S831;
                float _S852 = _S830 * _S831;
                float _S853 = rgb_to_greyscale(float3 {_S848.x, _S848.y, _S848.z});
                float canonical_mis_2 = canonical_mis_0 + _S851 / (_S852 + _S844.c * _S853);
                canonical_mis_1 = canonical_mis_2;
            }
            else
            {
                canonical_mis_1 = canonical_mis_0;
            }
            float _S854 = rgb_to_greyscale(_S844.f);
            float3  _S855 = float3 {_S846.x, _S846.y, _S846.z};
            Shift _S856 = Shift_x24init_0(_S855, _S846.w);
            float _S857 = _S849 * _S844.c * _S854;
            float _S858 = _S844.c * _S854;
            float _S859 = rgb_to_greyscale(_S855);
            offerShifted(&sel_5, _S844, _S856, _S857 / (_S858 + _S830 * _S859));
            canonical_mis_0 = canonical_mis_1;
        }
        uint t_15 = t_13 + 1U;
        t_13 = t_15;
    }
    offerShifted(&sel_5, _S825, Shift_x24init_0(_S825.f, 1.0f), canonical_mis_0);
    Reservoir _S860 = finalize(sel_5, c_sum_0);
    fcptStoreReservoirPrevious((_S818), (_S860), ((&dom_4)->hit));
    fcptStorePreviousLayer((_S818), (5U), (make_uint4 (asuint_0((&(&dom_4)->hit)->uv).x, asuint_0((&(&dom_4)->hit)->uv).y, 0U, 0U)));
    fcptAddColor((_S818), (make_float4 ((&sel_5)->color.x, (&sel_5)->color.y, (&sel_5)->color.z, 0.0f)));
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
    uint _S861 = queuedShift_0(workgroup_id_1, local_invocation_index_4);
    bool _S862 = _S861 != 4294967295U;
    if(_S862)
    {
        uint2  _S863 = make_uint2 (_S861, _S861 >> 14U) & make_uint2 (16383U);
        int2  _S864 = make_int2 ((int)_S863.x, (int)_S863.y);
        ShiftJob _S865 = (ShiftJob{});
        ShiftJob shift_job_0 = _S865;
        Shift _S866 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
        uint _S867 = _S861 >> 28U;
        bool _S868 = spatialJob_0(_S864, _S867, &shift_job_0, true);
        Shift shifted_1;
        if(_S868)
        {
            Domain _S869 = (&shift_job_0)->dom;
            Reservoir _S870 = (&shift_job_0)->r;
            Shift _S871 = passShift_0(&_S869, &_S870);
            shifted_1 = _S871;
        }
        else
        {
            shifted_1 = _S866;
        }
        fcptStoreShiftData((_S864), (_S867), (make_uint4 (asuint_1(shifted_1.f).x, asuint_1(shifted_1.f).y, asuint_1(shifted_1.f).z, (F32_asuint((shifted_1.jac))))));
    }
    return;
}

static __device__ void restir_prepass_0(uint3  global_invocation_id_3, uint local_invocation_index_5)
{
    uint2  _S872 = uint2 {global_invocation_id_3.x, global_invocation_id_3.y};
    int2  _S873 = make_int2 ((int)_S872.x, (int)_S872.y);
    FixedArray<uint, 3>  _S874;
    spatialBins_0(_S873, &_S874);
    FixedArray<uint, 3>  _S875 = _S874;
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
        bool _S876 = (_S875[t_16]) == 40U;
        if(_S876)
        {
            fcptStoreShiftData((_S873), (t_16), (make_uint4 (0U)));
        }
        uint t_17 = t_16 + 1U;
        t_16 = t_17;
    }
    FixedArray<uint, 3>  _S877 = _S875;
    queueShifts_0(_S873, &_S877, global_invocation_id_3, local_invocation_index_5);
    return;
}

static __device__ void restir_count_0(uint3  global_invocation_id_4, uint local_invocation_index_6)
{
    uint2  _S878 = uint2 {global_invocation_id_4.x, global_invocation_id_4.y};
    int2  _S879 = make_int2 ((int)_S878.x, (int)_S878.y);
    FixedArray<uint, 3>  _S880;
    spatialBins_0(_S879, &_S880);
    FixedArray<uint, 3>  _S881 = _S880;
    countShifts_0(&_S881, local_invocation_index_6);
    return;
}

static __device__ void restir_temporal_shift_0(uint3  workgroup_id_2, uint local_invocation_index_7)
{
    uint _S882 = queuedShift_0(workgroup_id_2, local_invocation_index_7);
    bool _S883 = _S882 != 4294967295U;
    if(_S883)
    {
        uint2  _S884 = make_uint2 (_S882, _S882 >> 14U) & make_uint2 (16383U);
        int2  _S885 = make_int2 ((int)_S884.x, (int)_S884.y);
        ShiftJob _S886 = (ShiftJob{});
        ShiftJob shift_job_1 = _S886;
        Shift _S887 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
        uint _S888 = _S882 >> 28U;
        bool _S889 = temporalJob_0(_S885, _S888, &shift_job_1, true);
        Shift shifted_2;
        if(_S889)
        {
            if(_S888 == 1U)
            {
                Shift _S890 = (fcptShiftPrevious(((&shift_job_1)->dom), ((&shift_job_1)->r)));
                shifted_2 = _S890;
            }
            else
            {
                Domain _S891 = (&shift_job_1)->dom;
                Reservoir _S892 = (&shift_job_1)->r;
                Shift _S893 = passShift_0(&_S891, &_S892);
                shifted_2 = _S893;
            }
        }
        else
        {
            shifted_2 = _S887;
        }
        fcptStoreTemporalShift((_S885), (_S888), (make_uint4 (asuint_1(shifted_2.f).x, asuint_1(shifted_2.f).y, asuint_1(shifted_2.f).z, (F32_asuint((shifted_2.jac))))));
    }
    return;
}

static __device__ void restir_temporal_prepass_0(uint3  global_invocation_id_5, uint local_invocation_index_8)
{
    uint2  _S894 = uint2 {global_invocation_id_5.x, global_invocation_id_5.y};
    int2  _S895 = make_int2 ((int)_S894.x, (int)_S894.y);
    FixedArray<uint, 3>  _S896;
    temporalBins_0(_S895, &_S896);
    FixedArray<uint, 3>  _S897 = _S896;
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
        bool _S898 = (_S897[t_18]) == 40U;
        if(_S898)
        {
            fcptStoreTemporalShift((_S895), (t_18), (make_uint4 (0U)));
        }
        uint t_19 = t_18 + 1U;
        t_18 = t_19;
    }
    FixedArray<uint, 3>  _S899 = _S897;
    queueShifts_0(_S895, &_S899, global_invocation_id_5, local_invocation_index_8);
    return;
}

static __device__ void restir_temporal_count_0(uint3  global_invocation_id_6, uint local_invocation_index_9)
{
    uint2  _S900 = uint2 {global_invocation_id_6.x, global_invocation_id_6.y};
    int2  _S901 = make_int2 ((int)_S900.x, (int)_S900.y);
    FixedArray<uint, 3>  _S902;
    temporalBins_0(_S901, &_S902);
    FixedArray<uint, 3>  _S903 = _S902;
    countShifts_0(&_S903, local_invocation_index_9);
    return;
}

static __device__ float interpolate_0(float a_6, float b_2, float t_20)
{
    return a_6 + (b_2 - a_6) * t_20;
}

static __device__ void restir_temporal_0(uint3  global_invocation_id_7)
{
    uint2  _S904 = uint2 {global_invocation_id_7.x, global_invocation_id_7.y};
    int2  _S905 = make_int2 ((int)_S904.x, (int)_S904.y);
    float3  _S906 = make_float3 (0.0f);
    FKHit _S907 = Hit_x24init_0(make_float2 (0.0f), 0U, 0U, 0U, 0.0f);
    Domain _S908 = Domain_x24init_0(_S906, _S906, &_S907, 0.0f, 0.0f);
    Domain dom_5 = _S908;
    bool _S909 = (fcptCurrentDomain((_S905), (&dom_5)));
    bool _S910 = !_S909;
    if(_S910)
    {
        Reservoir _S911 = (Reservoir{});
        fcptStoreReservoirTemporal((_S905), (_S911), ((&dom_5)->hit));
        return;
    }
    Reservoir _S912 = (fcptLoadReservoirInitial((_S905)));
    Domain stored_0 = _S908;
    int2  _S913 = make_int2 (int(-1));
    bool _S914 = (fcptStoredDomainInitial((_S905), (_S912.seed), (&stored_0)));
    int2  q_2;
    if(_S914)
    {
        Domain _S915 = stored_0;
        int2  _S916 = temporalNeighbor_0(_S905, &_S915, _S912.seed);
        q_2 = _S916;
    }
    else
    {
        q_2 = _S913;
    }
    bool _S917 = (q_2.x) >= int(0);
    Reservoir r_5;
    if(_S917)
    {
        Reservoir _S918 = (fcptLoadReservoirPrevious((q_2)));
        float _S919 = (F32_min((_S918.c), (20.0f)));
        uint _S920 = (fcptRestirDecorrelation());
        bool _S921 = _S920 == 1U;
        float c_t_0;
        if(_S921)
        {
            uint4  _S922 = (fcptDuplication((q_2)));
            float _S923 = (U32_asfloat((_S922.x)));
            float _S924 = interpolate_0(20.0f, 1.0f, (F32_pow((_S923), (0.10000000149011612f))));
            float _S925 = (F32_min((_S918.c), (_S924)));
            c_t_0 = _S925;
        }
        else
        {
            c_t_0 = _S919;
        }
        Domain target_3 = _S908;
        bool _S926 = (_S918.w) > 0.0f;
        bool _S927;
        if(_S926)
        {
            bool _S928 = (fcptStoredDomainInitial((_S905), (_S918.seed), (&target_3)));
            _S927 = _S928;
        }
        else
        {
            _S927 = false;
        }
        if(_S927)
        {
            Domain _S929 = (fcptPreviousDomain((q_2), (_S918.seed)));
            Domain _S930 = _S929;
            Domain _S931 = target_3;
            bool _S932 = temporalIdentity_0(0U, &_S930, &_S931);
            _S927 = _S932;
        }
        else
        {
            _S927 = false;
        }
        float4  _S933;
        if(_S927)
        {
            _S933 = make_float4 (_S918.f.x, _S918.f.y, _S918.f.z, 1.0f);
        }
        else
        {
            uint4  _S934 = (fcptTemporalShift((_S905), (0U)));
            _S933 = asfloat_0(_S934);
        }
        bool _S935 = (_S912.w) > 0.0f;
        if(_S935)
        {
            Domain _S936 = (fcptPreviousDomain((q_2), (_S912.seed)));
            Domain _S937 = _S936;
            Domain _S938 = stored_0;
            bool _S939 = temporalIdentity_0(1U, &_S937, &_S938);
            _S927 = _S939;
        }
        else
        {
            _S927 = false;
        }
        float4  _S940;
        if(_S927)
        {
            _S940 = make_float4 (_S912.f.x, _S912.f.y, _S912.f.z, 1.0f);
        }
        else
        {
            uint4  _S941 = (fcptTemporalShift((_S905), (1U)));
            _S940 = asfloat_0(_S941);
        }
        float _S942 = rgb_to_greyscale(_S912.f);
        float _S943 = rgb_to_greyscale(_S918.f);
        Selection _S944 = (Selection{});
        Selection sel_6 = _S944;
        uint _S945 = (fcptFrame());
        uint _S946 = hash(_S945);
        uint _S947 = global_invocation_id_7.x;
        uint2  _S948 = (fcptRenderSize());
        uint _S949 = stream(_S946, _S947 + _S948.x * global_invocation_id_7.y);
        uint _S950 = stream(_S949, 194U);
        (&sel_6)->random_state = _S950;
        float _S951 = _S912.c * _S942;
        float4  _S952 = _S940;
        float _S953 = rgb_to_greyscale(float3 {_S952.x, _S952.y, _S952.z});
        float _S954 = _S951 / (_S951 + c_t_0 * _S953);
        float _S955 = c_t_0 * _S943;
        float4  _S956 = _S933;
        float3  _S957 = float3 {_S956.x, _S956.y, _S956.z};
        float _S958 = rgb_to_greyscale(_S957);
        float _S959 = _S955 / (_S955 + _S912.c * _S958);
        float2  _S960 = make_float2 (_S954, _S959);
        offerShifted(&sel_6, _S912, Shift_x24init_0(_S912.f, 1.0f), _S954);
        offerShifted(&sel_6, _S918, Shift_x24init_0(_S957, _S933.w), _S959);
        Reservoir _S961 = finalize(sel_6, _S912.c + c_t_0);
        r_5 = _S961;
    }
    else
    {
        r_5 = _S912;
    }
    fcptStoreReservoirTemporal((_S905), (r_5), ((&dom_5)->hit));
    return;
}

static __device__ void restir_initial_0(uint3  global_invocation_id_8)
{
    uint2  _S962 = uint2 {global_invocation_id_8.x, global_invocation_id_8.y};
    int2  _S963 = make_int2 ((int)_S962.x, (int)_S962.y);
    float3  _S964 = make_float3 (0.0f);
    float2  _S965 = make_float2 (0.0f);
    FKHit _S966 = Hit_x24init_0(_S965, 0U, 0U, 0U, 0.0f);
    Domain _S967 = Domain_x24init_0(_S964, _S964, &_S966, 0.0f, 0.0f);
    Domain dom_6 = _S967;
    bool _S968 = (fcptCurrentDomain((_S963), (&dom_6)));
    bool _S969 = !_S968;
    if(_S969)
    {
        Reservoir _S970 = (Reservoir{});
        fcptStoreReservoirInitial((_S963), (_S970), ((&dom_6)->hit));
        return;
    }
    uint _S971 = (fcptFrame());
    uint _S972 = hash(_S971);
    uint _S973 = global_invocation_id_8.x;
    uint2  _S974 = (fcptRenderSize());
    uint _S975 = stream(_S972, _S973 + _S974.x * global_invocation_id_8.y);
    Selection _S976 = (Selection{});
    Selection initial_0 = _S976;
    uint _S977 = stream(_S975, 193U);
    (&initial_0)->random_state = _S977;
    bool _S978 = (fcptRestirUsed());
    bool _S979 = !_S978;
    (&initial_0)->sums = _S979;
    uint _S980 = stream(_S975, 0U);
    (&(&initial_0)->r)->seed = _S980;
    FKHit _S981 = Hit_x24init_0(_S965, 4294967295U, 0U, 0U, 0.0f);
    uint _S982 = (fcptSamples());
    float _S983 = 1.0f / float(_S982);
    FKHit hit_2 = _S981;
    uint i_18 = 0U;
    for(;;)
    {
        uint _S984 = (fcptSamples());
        if(i_18 < _S984)
        {
        }
        else
        {
            break;
        }
        Reservoir _S985 = (Reservoir{});
        Reservoir r_6 = _S985;
        uint _S986 = stream(_S975, i_18);
        (&r_6)->seed = _S986;
        Domain path_0 = _S967;
        bool _S987 = (fcptStoredDomainInitial((_S963), ((&r_6)->seed), (&path_0)));
        bool _S988 = !_S987;
        if(_S988)
        {
            fcptMissed((_S963), (path_0), (_S983));
            uint i_19 = i_18 + 1U;
            i_18 = i_19;
            continue;
        }
        Domain _S989 = path_0;
        Reservoir _S990 = r_6;
        Shift _S991 = passWalk_0(&_S989, &_S990, false, _S983, &initial_0);
        bool _S992 = ((&(&initial_0)->r)->seed) == ((&r_6)->seed);
        FKHit hit_3;
        if(_S992)
        {
            FKHit _S993 = (&path_0)->hit;
            hit_3 = _S993;
        }
        else
        {
            hit_3 = hit_2;
        }
        hit_2 = hit_3;
        uint i_19 = i_18 + 1U;
        i_18 = i_19;
    }
    float3  _S994 = (&initial_0)->glow;
    float3  _S995 = (&initial_0)->color;
    bool _S996 = (&initial_0)->sums;
    float3  _S997 = _slang_select(_S996, _S995,_S964);
    fcptAddColor((_S963), (make_float4 ((_S994 + _S997).x, (_S994 + _S997).y, (_S994 + _S997).z, 1.0f)));
    Reservoir _S998 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S963), (_S998), (hit_2));
    return;
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_3, float3  origin_5, float3  smooth_n_3, float3  start_6)
{
    NEEVertex _S999;
    (&_S999)->none = none_0;
    (&_S999)->pdf = pdf_3;
    (&_S999)->origin = origin_5;
    (&_S999)->smooth_n = smooth_n_3;
    (&_S999)->start = start_6;
    return _S999;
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
    Vertex _S1000;
    (&_S1000)->rough = rough_0;
    (&_S1000)->lobe = lobe_1;
    (&_S1000)->pdf = pdf_4;
    (&_S1000)->cos = cos_0;
    (&_S1000)->inside = inside_0;
    return _S1000;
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
    float3  _S1001 = exp_0((make_float3 (sigma_0) - extinction_0) * make_float3 (distance_2));
    float3  _S1002 = scatter_0 * _S1001 / make_float3 (sigma_0);
    float3  _S1003 = _slang_select(scatters_0, _S1002,_S1001);
    return _S1003;
}

static __device__ uint arrivalLobe_0(uint b_3, uint prev_lobe_0)
{
    bool _S1004 = b_3 > 0U;
    uint _S1005 = _slang_select(_S1004, prev_lobe_0,3U);
    return _S1005;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_0, uint depth_1, uint lobe_2, bool surface_5, float length_2, float width_1, FKHit * own_0, bool fiber_0)
{
    ShadowContext _S1006;
    (&_S1006)->extinction_behind = extinction_behind_0;
    (&_S1006)->extinction_front = extinction_front_0;
    (&_S1006)->fillings = fillings_0;
    (&_S1006)->side = side_0;
    (&_S1006)->depth = depth_1;
    (&_S1006)->lobe = lobe_2;
    (&_S1006)->surface = surface_5;
    (&_S1006)->length = length_2;
    (&_S1006)->width = width_1;
    (&_S1006)->own = *own_0;
    (&_S1006)->fiber = fiber_0;
    return _S1006;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1007 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1007)
    {
        return 0.07957746833562851f;
    }
    float _S1008 = g_0 * g_0;
    float _S1009 = 1.0f + _S1008 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1008) * 0.25f * 0.31830987334251404f / (_S1009 * (F32_sqrt((_S1009))));
}

__device__ float3  safeDivide(float3  a_7, float3  b_4)
{
    float3  _S1010 = a_7 / b_4;
    float3  _S1011 = make_float3 (0.0f);
    bool3  _S1012 = b_4 == _S1011;
    float3  _S1013 = _slang_select(_S1012, _S1011,_S1010);
    return _S1013;
}

static __device__ uint insertBits_0(uint e_2, uint newbits_0, uint offset_1, uint count_6)
{
    uint _S1014 = (1U << count_6) - 1U;
    return (e_2 & (~(_S1014 << offset_1))) | ((newbits_0 & _S1014) << offset_1);
}

__device__ Reservoir withEnd(Reservoir r_7, uint end_type_0, uint end_0, float3  f_5)
{
    Reservoir candidate_2 = r_7;
    uint _S1015 = insertBits_0(r_7.path, end_0, 0U, 5U);
    uint _S1016 = insertBits_0(_S1015, end_type_0, 12U, 3U);
    (&candidate_2)->path = _S1016;
    (&candidate_2)->f = f_5;
    return candidate_2;
}

__device__ float survivalProbability(float3  throughput_0, float density_1)
{
    return (F32_min(((F32_max(((F32_max((throughput_0.x), ((F32_max((throughput_0.y), (throughput_0.z)))))) / density_1), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_9)
{
    Random _S1017 = pcg(random_state_9);
    Random _S1018 = pcg(_S1017.state);
    float _S1019 = 1.0f - 2.0f * _S1017.value;
    float _S1020 = (F32_sqrt(((F32_max((1.0f - _S1019 * _S1019), (0.0f))))));
    float _S1021 = 6.28318548202514648f * _S1018.value;
    return make_float3 (_S1020 * (F32_cos((_S1021))), _S1020 * (F32_sin((_S1021))), _S1019);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_11, uint random_state_10, float * pdf_5)
{
    bool _S1022 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1022)
    {
        *pdf_5 = 0.07957746833562851f;
        float3  _S1023 = isotropic_0(random_state_10);
        return _S1023;
    }
    Random _S1024 = pcg(random_state_10);
    Random _S1025 = pcg(_S1024.state);
    float _S1026 = g_1 * g_1;
    float _S1027 = 2.0f * g_1;
    float _S1028 = (1.0f - _S1026) / (1.0f - g_1 + _S1027 * _S1024.value);
    float _S1029 = clamp_1((1.0f + _S1026 - _S1028 * _S1028) / _S1027, -1.0f, 1.0f);
    float _S1030 = (F32_sqrt(((F32_max((1.0f - _S1029 * _S1029), (0.0f))))));
    float _S1031 = 6.28318548202514648f * _S1025.value;
    float _S1032 = phaseHG_0(g_1, _S1029);
    *pdf_5 = _S1032;
    float3  _S1033 = tangentToWorld(make_float3 (_S1030 * (F32_cos((_S1031))), _S1029, _S1030 * (F32_sin((_S1031)))), dir_11);
    float3  _S1034 = ((((_S1033)) * make_float3(rnorm3df(((_S1033)).x, ((_S1033)).y, ((_S1033)).z))));
    return _S1034;
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_0, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_2, float velvet_0, float3  toon_2)
{
    BSDFMaterial _S1035;
    (&_S1035)->albedo = albedo_1;
    (&_S1035)->emissive = emissive_1;
    (&_S1035)->roughness = roughness_0;
    (&_S1035)->metallic = metallic_0;
    (&_S1035)->transmission = transmission_0;
    (&_S1035)->ior = ior_0;
    (&_S1035)->absorption = absorption_0;
    (&_S1035)->specular_tint = specular_tint_0;
    (&_S1035)->specular_level = specular_level_0;
    (&_S1035)->translucent = translucent_0;
    (&_S1035)->sheen = sheen_2;
    (&_S1035)->sheen_roughness = sheen_roughness_0;
    (&_S1035)->anisotropy = anisotropy_0;
    (&_S1035)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1035)->tangent = tangent_2;
    (&_S1035)->velvet = velvet_0;
    (&_S1035)->toon = toon_2;
    return _S1035;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1036;
    (&_S1036)->scatter = scatter_1;
    (&_S1036)->extinction = extinction_1;
    (&_S1036)->g = g_2;
    return _S1036;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_4, float3  geometry_n_2, float geometry_offset_2, BSDFMaterial * material_11, bool skip_0, uint random_state_11, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0)
{
    FKSurface _S1037;
    (&_S1037)->smooth_n = smooth_n_4;
    (&_S1037)->geometry_n = geometry_n_2;
    (&_S1037)->geometry_offset = geometry_offset_2;
    (&_S1037)->material = *material_11;
    (&_S1037)->skip = skip_0;
    (&_S1037)->random_state = random_state_11;
    (&_S1037)->coverage = coverage_0;
    (&_S1037)->encloses = encloses_0;
    (&_S1037)->volume = *volume_0;
    (&_S1037)->fills = fills_0;
    (&_S1037)->hair = hair_0;
    return _S1037;
}

static __device__ FKSurface emitting_0(FKSurface * surface_6, bool top_0)
{
    FKSurface lower_0 = *surface_6;
    float3  _S1038 = (&surface_6->material)->emissive;
    float3  _S1039 = make_float3 (0.0f);
    bool _S1040 = !top_0;
    float3  _S1041 = _slang_select(_S1040, _S1039,_S1038);
    (&(&lower_0)->material)->emissive = _S1041;
    return lower_0;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_7, float u_1)
{
    float _S1042 = surface_7->coverage;
    bool _S1043 = u_1 < _S1042;
    if(_S1043)
    {
        return *surface_7;
    }
    float3  _S1044 = make_float3 (0.0f);
    float3  _S1045 = make_float3 (1.0f);
    BSDFMaterial _S1046 = Material_x24init_0(_S1044, _S1044, 0.0f, 0.0f, 0.0f, 0.0f, _S1044, _S1045, 1.0f, _S1044, _S1044, 0.5f, 0.0f, 0.0f, _S1044, 0.0f, _S1044);
    BSDFMaterial material_12 = _S1046;
    (&material_12)->albedo = _S1045;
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
    bool _S1047 = transmission_1 > 0.0f;
    bool _S1048;
    if(_S1047)
    {
        _S1048 = true;
    }
    else
    {
        _S1048 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1049 = _slang_select(_S1048, 1.0f,-1.0f);
    return _S1049;
}

static __device__ bool arrivesBehind_0(float3  dir_12, float3  n_11)
{
    return (dot_0(dir_12, n_11)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_8, float3  dir_13)
{
    float3  _S1050 = surface_8->geometry_n;
    float _S1051 = facingSign((&surface_8->material)->transmission, surface_8->geometry_n, dir_13);
    FKSurface faced_0 = *surface_8;
    float3  _S1052 = surface_8->smooth_n * make_float3 (_S1051);
    (&faced_0)->smooth_n = _S1052;
    float3  _S1053 = _S1050 * make_float3 (_S1051);
    (&faced_0)->geometry_n = _S1053;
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
    float3  _S1054 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_3) * log_0(_S1054));
}

__device__ float2  vertexEta(BSDFMaterial material_13, float n_dot_v_0)
{
    bool _S1055 = n_dot_v_0 < 0.0f;
    float _S1056 = _slang_select(_S1055, material_13.ior,1.0f);
    float _S1057 = _slang_select(_S1055, 1.0f,material_13.ior);
    return make_float2 (_S1056, _S1057);
}

__device__ bool neeDecision(BSDFMaterial material_14, float n_dot_v_1, float eta_i_9, float eta_o_9)
{
    float _S1058 = fresnel((F32_abs((n_dot_v_1))), eta_i_9, eta_o_9);
    float3  _S1059 = mix_0(make_float3 (_S1058), material_14.albedo, material_14.metallic);
    float _S1060 = rgb_to_greyscale(_S1059);
    float _S1061 = (F32_max(((1.0f - _S1060) * (1.0f - material_14.metallic) * (1.0f - material_14.transmission)), (0.0f)));
    bool _S1062 = _S1061 > 0.03999999910593033f;
    bool _S1063;
    if(_S1062)
    {
        _S1063 = true;
    }
    else
    {
        _S1063 = (material_14.roughness) > 0.10000000149011612f;
    }
    return _S1063;
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_15)
{
    float _S1064 = rgb_to_greyscale(material_15->translucent);
    return _S1064 > 0.0f;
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
    MediumSides _S1065;
    (&_S1065)->behind = *behind_0;
    (&_S1065)->front = *front_0;
    (&_S1065)->fillings = fillings_1;
    (&_S1065)->face = face_1;
    return _S1065;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_9, FKMedium * medium_0, uint filling_0, float3  dir_14, FKMedium * outside_0)
{
    float3  _S1066 = surface_9->geometry_n;
    MediumSides _S1067 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_9->geometry_n);
    MediumSides sides_0 = _S1067;
    bool _S1068 = surface_9->encloses;
    if(_S1068)
    {
        (&sides_0)->behind = surface_9->volume;
        *&((&(&sides_0)->fillings)->x) = surface_9->fills;
        bool _S1069 = (dot_0(dir_14, _S1066)) > 0.0f;
        if(_S1069)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_10, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_15, uint depth_2, uint lobe_3, float length_3, float width_2, FKHit * own_1, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1070 = surface_10->geometry_n;
    ShadowContext _S1071 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_10->geometry_n, depth_2, lobe_3, true, length_3, width_2, own_1, fiber_1);
    bool _S1072 = surface_10->encloses;
    ShadowContext context_4;
    if(_S1072)
    {
        FKSurface faced_1 = *surface_10;
        float3  _S1073 = - _S1070;
        float3  _S1074 = _slang_select(turned_0, _S1073,_S1070);
        (&faced_1)->geometry_n = _S1074;
        FKMedium _S1075 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1076 = faced_1;
        FKMedium _S1077 = _S1075;
        MediumSides _S1078 = mediumSides_0(&_S1076, &_S1077, filling_1, dir_15, outside_1);
        ShadowContext _S1079 = ShadowContext_x24init_0(_S1078.behind.extinction, _S1078.front.extinction, _S1078.fillings, _S1070, depth_2, lobe_3, true, length_3, width_2, own_1, fiber_1);
        if(turned_0)
        {
            uint2  _S1080 = _S1078.fillings;
            ShadowContext _S1081 = ShadowContext_x24init_0(_S1078.front.extinction, _S1078.behind.extinction, uint2 {_S1080.y, _S1080.x}, _S1070, depth_2, lobe_3, true, length_3, width_2, own_1, fiber_1);
            context_4 = _S1081;
        }
        else
        {
            context_4 = _S1079;
        }
    }
    else
    {
        context_4 = _S1071;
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
    float3  _S1082 = light_2->dir;
    bool _S1083 = (dot_0(geometry_n_3, - in_dir_8) * dot_0(geometry_n_3, light_2->dir)) <= 0.0f;
    FixedArray<float3 , 5>  throughputs_1;
    FixedArray<float, 5>  pdfs_3;
    float3  _S1084 = BSDF(in_dir_8, _S1082, smooth_n_5, *material_16, eta_i_10, eta_o_10, _S1083, random_state_12, &throughputs_1, &pdfs_3);
    bool _S1085 = !competing_1;
    bool _S1086;
    if(_S1085)
    {
        _S1086 = true;
    }
    else
    {
        _S1086 = (light_2->density) == 0.0f;
    }
    if(_S1086)
    {
        return _S1084 * light_2->radiance;
    }
    float3  _S1087 = make_float3 (0.0f);
    uint i_24 = 0U;
    float3  weighted_0 = _S1087;
    for(;;)
    {
        if(i_24 < 5U)
        {
        }
        else
        {
            break;
        }
        bool _S1088 = (pdfs_3[i_24]) > 0.0f;
        if(_S1088)
        {
            float _S1089 = light_2->density;
            float _S1090 = pdfs_3[i_24] / light_2->density;
            float3  weighted_1 = weighted_0 + throughputs_1[i_24] * make_float3 (pdfs_3[i_24]) / make_float3 (_S1089 * (1.0f + _S1090 * _S1090));
            weighted_0 = weighted_1;
        }
        uint i_25 = i_24 + 1U;
        i_24 = i_25;
    }
    return weighted_0 * light_2->radiance * make_float3 (light_2->density);
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_1, uint random_state_13, bool refracted_3, uint lobe_4, float pdf_6)
{
    SampleBSDF _S1091;
    (&_S1091)->unit_direction = unit_direction_1;
    (&_S1091)->throughput = throughput_1;
    (&_S1091)->random_state = random_state_13;
    (&_S1091)->refracted = refracted_3;
    (&_S1091)->lobe = lobe_4;
    (&_S1091)->pdf = pdf_6;
    return _S1091;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  n_i_9, float n_i_dot_v_6, float alpha_15, BSDFMaterial material_17, BSDFLobes lobes_11, float eta_i_11, float eta_o_11, uint random_state_14)
{
    float3  _S1092 = make_float3 (1.0f);
    SampleBSDF _S1093 = SampleBSDF_x24init_0(_S1092, _S1092, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S1093;
    Random _S1094 = pcg(random_state_14);
    Random _S1095 = pcg(_S1094.state);
    (&sample_1)->random_state = _S1095.state;
    float _S1096 = _S1094.value;
    float _S1097 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1096 * _S1096))))));
    float _S1098 = 6.28318548202514648f * _S1095.value;
    float3  _S1099 = tangentToWorld(make_float3 (_S1097 * (F32_cos((_S1098))), _S1094.value, _S1097 * (F32_sin((_S1098)))), n_i_9);
    (&sample_1)->unit_direction = _S1099;
    (&sample_1)->lobe = 4U;
    float3  _S1100 = sheenVelvetBSDF((&sample_1)->unit_direction, n_i_9, alpha_15, material_17, lobes_11);
    (&sample_1)->throughput = _S1100;
    float _S1101 = sheenVelvetPDF(_S1094.value, 0.0f, n_i_dot_v_6, alpha_15, lobes_11, eta_i_11, eta_o_11);
    (&sample_1)->pdf = _S1101;
    return sample_1;
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1102 = (F32_sqrt((random_1_0)));
    float _S1103 = 6.28318548202514648f * random_2_0;
    float _S1104 = _S1102 * (F32_cos((_S1103)));
    float _S1105 = _S1102 * (F32_sin((_S1103)));
    float _S1106 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1104 * _S1104 - _S1105 * _S1105))))));
    return make_float3 (_S1104, _S1106, _S1105);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_2, float3  n_i_10, float n_i_dot_v_7, float alpha_16, BSDFMaterial material_18, BSDFLobes lobes_12, float eta_i_12, float eta_o_12, uint random_state_15)
{
    float3  _S1107 = make_float3 (1.0f);
    SampleBSDF _S1108 = SampleBSDF_x24init_0(_S1107, _S1107, 0U, false, 0U, 0.0f);
    SampleBSDF sample_2 = _S1108;
    Random _S1109 = pcg(random_state_15);
    Random _S1110 = pcg(_S1109.state);
    (&sample_2)->random_state = _S1110.state;
    float3  _S1111 = sampleCosWeightedHemisphere(_S1109.value, _S1110.value);
    bool _S1112 = u_2 < (lobes_12.p_diffuse * lobes_12.translucent_share);
    float _S1113 = _S1111.y;
    float _S1114 = - _S1113;
    float _S1115 = _slang_select(_S1112, _S1114,_S1113);
    float3  _S1116 = tangentToWorld(make_float3 (_S1111.x, _S1115, _S1111.z), n_i_10);
    (&sample_2)->unit_direction = _S1116;
    (&sample_2)->refracted = _S1112;
    (&sample_2)->lobe = 0U;
    float3  _S1117 = diffuseBSDF((&sample_2)->unit_direction, n_i_10, alpha_16, material_18, lobes_12);
    (&sample_2)->throughput = _S1117;
    float _S1118 = diffusePDF(_S1115, 0.0f, n_i_dot_v_7, alpha_16, lobes_12, eta_i_12, eta_o_12);
    (&sample_2)->pdf = _S1118;
    return sample_2;
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_11, float n_i_dot_v_8, float alpha_17, BSDFMaterial material_19, BSDFLobes lobes_13, float eta_i_13, float eta_o_13, uint random_state_16)
{
    float3  _S1119 = make_float3 (1.0f);
    SampleBSDF _S1120 = SampleBSDF_x24init_0(_S1119, _S1119, 0U, false, 0U, 0.0f);
    SampleBSDF sample_3 = _S1120;
    Random _S1121 = pcg(random_state_16);
    Random _S1122 = pcg(_S1121.state);
    (&sample_3)->random_state = _S1122.state;
    float _S1123 = _S1121.value * lobes_13.toon_norm / 6.28318548202514648f;
    float t_21;
    if(lobes_13.toon_glossy)
    {
        t_21 = (F32_acos((clamp_1(1.0f - _S1123, -1.0f, 1.0f))));
    }
    else
    {
        t_21 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1123)))), (1.0f))))));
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
        float _S1124;
        if(t_21 < (lobes_13.toon_a))
        {
            _S1124 = 1.0f;
        }
        else
        {
            _S1124 = (F32_max((1.0f - (t_21 - lobes_13.toon_a) / (F32_max((lobes_13.toon_s), (0.0000152587890625f)))), (0.0f)));
        }
        float integral_1;
        if(lobes_13.toon_glossy)
        {
            integral_1 = 1.0f - (F32_cos(((F32_min((t_21), (lobes_13.toon_a))))));
        }
        else
        {
            float _S1125 = (F32_sin(((F32_min((t_21), (lobes_13.toon_a))))));
            integral_1 = _S1125 * _S1125 / 2.0f;
        }
        bool _S1126 = t_21 > (lobes_13.toon_a);
        bool _S1127;
        if(_S1126)
        {
            _S1127 = (lobes_13.toon_s) > 0.0f;
        }
        else
        {
            _S1127 = false;
        }
        float integral_2;
        if(_S1127)
        {
            if(lobes_13.toon_glossy)
            {
                float _S1128 = (F32_cos((lobes_13.toon_a)));
                float _S1129 = (F32_cos((t_21)));
                integral_2 = (1.0f + lobes_13.toon_a / lobes_13.toon_s) * (_S1128 - _S1129) - ((F32_sin((t_21))) - t_21 * _S1129 - ((F32_sin((lobes_13.toon_a))) - lobes_13.toon_a * _S1128)) / lobes_13.toon_s;
            }
            else
            {
                float _S1130 = 2.0f * lobes_13.toon_a;
                float _S1131 = (F32_cos((_S1130)));
                float _S1132 = 2.0f * t_21;
                float _S1133 = (F32_cos((_S1132)));
                integral_2 = (1.0f + lobes_13.toon_a / lobes_13.toon_s) * (_S1131 - _S1133) / 4.0f - ((F32_sin((_S1132))) / 8.0f - t_21 * _S1133 / 4.0f - ((F32_sin((_S1130))) / 8.0f - lobes_13.toon_a * _S1131 / 4.0f)) / lobes_13.toon_s;
            }
            float integral_3 = integral_1 + integral_2;
            integral_2 = integral_3;
        }
        else
        {
            integral_2 = integral_1;
        }
        float _S1134 = _S1124 * (F32_sin((t_21)));
        float _S1135;
        if(lobes_13.toon_glossy)
        {
            _S1135 = 1.0f;
        }
        else
        {
            _S1135 = (F32_cos((t_21)));
        }
        float _S1136 = _S1134 * _S1135;
        float _S1137 = (integral_2 - _S1123) / _S1136;
        bool _S1138 = _S1136 > 0.0f;
        float _S1139 = _slang_select(_S1138, _S1137,0.0f);
        float _S1140 = clamp_1(t_21 - _S1139, 0.0f, lobes_13.toon_b);
        int k_1 = k_0 + int(1);
        t_21 = _S1140;
        k_0 = k_1;
    }
    float _S1141 = 6.28318548202514648f * _S1122.value;
    float _S1142 = (F32_sin((t_21)));
    float3  _S1143 = tangentToWorld(make_float3 (_S1142 * (F32_cos((_S1141))), (F32_cos((t_21))), _S1142 * (F32_sin((_S1141)))), lobes_13.toon_axis);
    (&sample_3)->unit_direction = _S1143;
    bool _S1144 = (dot_0(n_i_11, (&sample_3)->unit_direction)) < 0.0f;
    (&sample_3)->refracted = _S1144;
    (&sample_3)->lobe = 6U;
    float3  _S1145 = toonBSDF((&sample_3)->unit_direction, n_i_11, alpha_17, material_19, lobes_13);
    (&sample_3)->throughput = _S1145;
    float _S1146 = toonPDF(dot_0(n_i_11, (&sample_3)->unit_direction), dot_0((&sample_3)->unit_direction, lobes_13.toon_axis), n_i_dot_v_8, alpha_17, lobes_13, eta_i_13, eta_o_13);
    (&sample_3)->pdf = _S1146;
    return sample_3;
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_3, float3  n_i_12, float n_i_dot_v_9, float alpha_18, BSDFMaterial material_20, BSDFLobes lobes_14, float eta_i_14, float eta_o_14, uint random_state_17)
{
    float3  _S1147 = make_float3 (1.0f);
    SampleBSDF _S1148 = SampleBSDF_x24init_0(_S1147, _S1147, 0U, false, 0U, 0.0f);
    SampleBSDF sample_4 = _S1148;
    (&sample_4)->unit_direction = lobes_14.refracted;
    (&sample_4)->random_state = random_state_17;
    (&sample_4)->refracted = true;
    (&sample_4)->lobe = 1U;
    float3  _S1149 = refractBSDF((&sample_4)->unit_direction, n_i_12, alpha_18, material_20, lobes_14);
    (&sample_4)->throughput = _S1149;
    float _S1150 = refractPDF(0.0f, dot_0((&sample_4)->unit_direction, ggx_n_3), n_i_dot_v_9, alpha_18, lobes_14, eta_i_14, eta_o_14);
    (&sample_4)->pdf = _S1150;
    return sample_4;
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_9, float3  ggx_n_4, float3  n_i_13, float n_i_dot_v_10, float alpha_19, BSDFMaterial material_21, BSDFLobes lobes_15, float eta_i_15, float eta_o_15, uint random_state_18)
{
    float3  _S1151 = make_float3 (1.0f);
    SampleBSDF _S1152 = SampleBSDF_x24init_0(_S1151, _S1151, 0U, false, 0U, 0.0f);
    SampleBSDF sample_5 = _S1152;
    float3  _S1153 = reflect_0(in_dir_9, ggx_n_4);
    float3  _S1154 = ((((_S1153)) * make_float3(rnorm3df(((_S1153)).x, ((_S1153)).y, ((_S1153)).z))));
    (&sample_5)->unit_direction = _S1154;
    (&sample_5)->random_state = random_state_18;
    (&sample_5)->lobe = 2U;
    float3  _S1155 = reflectBSDF((&sample_5)->unit_direction, n_i_13, alpha_19, material_21, lobes_15);
    (&sample_5)->throughput = _S1155;
    float _S1156 = reflectPDF(0.0f, 0.0f, n_i_dot_v_10, alpha_19, lobes_15, eta_i_15, eta_o_15);
    (&sample_5)->pdf = _S1156;
    return sample_5;
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_10, float3  n_12, BSDFMaterial material_22, float eta_i_16, float eta_o_16, uint random_init_0, float2  screen_space_0)
{
    uint random_state_19 = random_init_0;
    float3  _S1157 = negate_0(in_dir_10);
    float _S1158 = dot_0(n_12, _S1157);
    float _S1159 = sign_0(_S1158);
    float3  n_i_14 = n_12 * make_float3 (_S1159);
    float _S1160 = (F32_abs((_S1158)));
    float _S1161 = material_22.roughness;
    float _S1162 = _S1161 * _S1161;
    AnisotropicFrame _S1163 = anisotropicFrame(material_22, n_i_14);
    SheenProfile _S1164 = sheenProfile(_S1157, n_i_14, material_22);
    float3  _S1165 = sampleHalfVector(_S1157, n_i_14, _S1162, _S1163, &random_state_19);
    BSDFLobes _S1166 = bsdfLobes(in_dir_10, _S1157, n_i_14, _S1165, material_22, eta_i_16, eta_o_16, _S1163, _S1164);
    BSDFLobes lobes_16 = _S1166;
    float _S1167 = translucentShare(material_22);
    (&lobes_16)->translucent_share = _S1167;
    Random _S1168 = pcg(random_state_19);
    random_state_19 = _S1168.state;
    bool _S1169 = (_S1168.value) < ((&lobes_16)->p_sheen_velvet);
    if(_S1169)
    {
        SampleBSDF _S1170 = sheenVelvetSample(n_i_14, _S1160, _S1162, material_22, lobes_16, eta_i_16, eta_o_16, random_state_19);
        return _S1170;
    }
    float _S1171 = _S1168.value - (&lobes_16)->p_sheen_velvet;
    bool _S1172 = _S1171 < ((&lobes_16)->p_diffuse);
    if(_S1172)
    {
        SampleBSDF _S1173 = diffuseSample(_S1171, n_i_14, _S1160, _S1162, material_22, lobes_16, eta_i_16, eta_o_16, random_state_19);
        return _S1173;
    }
    bool _S1174 = _S1171 < ((&lobes_16)->p_diffuse + (&lobes_16)->p_toon);
    if(_S1174)
    {
        SampleBSDF _S1175 = toonSample(n_i_14, _S1160, _S1162, material_22, lobes_16, eta_i_16, eta_o_16, random_state_19);
        return _S1175;
    }
    float _S1176 = (&lobes_16)->p_toon;
    bool _S1177 = (_S1171 - _S1176) < ((&lobes_16)->p_diffuse + (&lobes_16)->p_refract);
    if(_S1177)
    {
        SampleBSDF _S1178 = refractSample(_S1165, n_i_14, _S1160, _S1162, material_22, lobes_16, eta_i_16, eta_o_16, random_state_19);
        return _S1178;
    }
    SampleBSDF _S1179 = reflectSample(in_dir_10, _S1165, n_i_14, _S1160, _S1162, material_22, lobes_16, eta_i_16, eta_o_16, random_state_19);
    return _S1179;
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
    bool _S1180;
    bool _S1181;
    bool _S1182;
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
    int _S1183;
    Shift ended_0;
    float density_3;
    float spread_2;
    float width_4;
    float sky_pdf_1;
    float spread_3;
    float width_5;
    uint b_6;
    float3  _S1184 = make_float3 (0.0f);
    Shift _S1185 = Shift_x24init_0(_S1184, 0.0f);
    uint _S1186 = r_8->path;
    uint _S1187 = extractBits_0(r_8->path, 0U, 5U);
    uint _S1188 = extractBits_0(_S1186, 5U, 5U);
    uint _S1189 = extractBits_0(_S1186, 10U, 2U);
    uint _S1190 = extractBits_0(_S1186, 12U, 3U);
    bool passes_0;
    if(replay_1)
    {
        bool _S1191 = _S1190 == 4U;
        uint _S1192 = _slang_select(_S1191, 1U,0U);
        uint _S1193 = _S1187 + _S1192;
        uint _S1194 = (fcptMaxBounces());
        bool _S1195 = _S1190 == 1U;
        if(_S1195)
        {
            passes_0 = true;
        }
        else
        {
            passes_0 = _S1190 == 2U;
        }
        uint _S1196 = _slang_select(passes_0, 1U,0U);
        passes_0 = _S1193 > (_S1194 + _S1196);
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        return _S1185;
    }
    uint _S1197 = _S1188 - 1U;
    bool _S1198 = _S1190 == 3U;
    uint _S1199 = _slang_select(_S1198, 1U,0U);
    uint _S1200 = _S1187 + _S1199;
    bool _S1201 = _S1189 == 0U;
    uint _S1202 = _slang_select(_S1201, _S1200,_S1197);
    FKHit _S1203 = (fcptReservoirHit((*r_8)));
    float3  _S1204 = dom_7->x0;
    float3  _S1205 = dom_7->x1 - dom_7->x0;
    float3  _S1206 = ((((_S1205)) * make_float3(rnorm3df(((_S1205)).x, ((_S1205)).y, ((_S1205)).z))));
    FKRay _S1207 = Ray_x24init_0(dom_7->x1, _S1206);
    FKRay ray_2 = _S1207;
    FKHit hit_4 = dom_7->hit;
    float3  scatter_in_0 = _S1184;
    float3  throughput_3 = make_float3 (1.0f);
    float3  weight_1 = throughput_3;
    float3  glowed_0 = _S1184;
    float3  extinction_in_0 = _S1184;
    float g_in_0 = 0.0f;
    uint filling_2 = 4294967295U;
    float _S1208 = dom_7->spread;
    float _S1209 = dom_7->width;
    float _S1210 = length_0(_S1205);
    NEEVertex _S1211 = NEEVertex_x24init_0(true, 0.0f, _S1184, _S1184, _S1184);
    NEEVertex nee_vertex_0 = _S1211;
    Vertex _S1212 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    Vertex prev_0 = _S1212;
    Reservoir _S1213 = (Reservoir{});
    Reservoir chain_0 = _S1213;
    uint _S1214 = r_8->seed;
    (&chain_0)->seed = r_8->seed;
    (&ray_2)->origin = _S1204;
    (&hit_4)->distance = _S1210;
    FKMedium _S1215 = (fcptCameraMedium(((&ray_2)->unit_direction), ((&hit_4)->distance), (&filling_2)));
    uint _S1216 = filling_2;
    bool _S1217 = (fcptVaryingUsed());
    uint _S1218 = _slang_select(_S1217, _S1216,4294967295U);
    filling_2 = _S1218;
    scatter_in_0 = _S1215.scatter;
    extinction_in_0 = _S1215.extinction;
    g_in_0 = _S1215.g;
    Reservoir _S1219 = chain_0;
    uint _S1220 = filling_2;
    for(;;)
    {
        bool _S1221 = (fcptVaryingUsed());
        if(_S1221)
        {
            passes_0 = _S1220 != 4294967295U;
        }
        else
        {
            passes_0 = false;
        }
        if(passes_0)
        {
            float _S1222 = (fcptMajorant((_S1220)));
            spread_1 = _S1222;
        }
        else
        {
            spread_1 = (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f;
        }
        if(replay_1)
        {
            turned_1 = 4294967295U == _S1202;
        }
        else
        {
            turned_1 = false;
        }
        if(turned_1)
        {
            turned_1 = _S1189 == 1U;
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
            ended_0 = _S1185;
            sky_pdf_0 = 0.0f;
            spread_1 = _S1208;
            width_3 = _S1209;
            density_2 = 1.0f;
            throughput_2 = throughput_3;
            b_5 = 4294967295U;
            passes_0 = true;
            break;
        }
        bool _S1223 = (&prev_0)->rough;
        if(_S1223)
        {
            turned_1 = !(spread_1 > 0.0f);
        }
        else
        {
            turned_1 = false;
        }
        (&prev_0)->rough = turned_1;
        uint _S1224 = stream(_S1214, 384U);
        uint tracking_0 = _S1224;
        weight_1 = throughput_3;
        glowed_0 = _S1184;
        b_5 = 4294967295U;
        throughput_2 = throughput_3;
        density_2 = 1.0f;
        threshold_0 = _S1208;
        width_3 = _S1209;
        sky_pdf_0 = 0.0f;
        for(;;)
        {
            if(((&hit_4)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S1183 = int(1);
                break;
            }
            uint _S1225 = b_5 + 320U;
            bool _S1226 = b_5 == 4294967295U;
            uint _S1227 = _slang_select(_S1226, 384U,_S1225);
            uint _S1228 = stream(_S1214, _S1227);
            Random _S1229 = pcg(_S1228);
            float _S1230 = - (F32_log((1.0f - _S1229.value))) / spread_1;
            if(passes_0)
            {
                float3  _S1231 = (&ray_2)->origin;
                float3  _S1232 = (&ray_2)->unit_direction;
                float _S1233 = (&hit_4)->distance;
                uint _S1234 = _slang_select(_S1226, 0U,b_5);
                uint _S1235 = (&prev_0)->lobe;
                uint _S1236 = _slang_select(_S1226, 3U,_S1235);
                float _S1237 = (fcptTrackMedium((_S1220), (_S1231), (_S1232), (_S1233), (&tracking_0), (&weight_1), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1234), (_S1236), (_S1226)));
                geometry_density_0 = _S1237;
            }
            else
            {
                geometry_density_0 = _S1230;
            }
            bool _S1238 = !(geometry_density_0 < ((&hit_4)->distance));
            if(_S1238)
            {
                _S1183 = int(1);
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
                uint _S1239 = b_5 + 1U;
                uint _S1240 = (fcptMaxBounces());
                is_inside_5 = _S1239 <= _S1240;
            }
            else
            {
                is_inside_5 = false;
            }
            if(is_inside_5)
            {
                float3  _S1241 = throughput_2 * glowed_0 / make_float3 (density_2);
                float3  _S1242 = sel_7->glow + _S1241;
                sel_7->glow = _S1242;
            }
            else
            {
            }
            glowed_0 = _S1184;
            uint b_7 = b_5 + 1U;
            uint _S1243 = (fcptMaxBounces());
            bool _S1244 = b_7 > _S1243;
            if(_S1244)
            {
                _S1183 = int(0);
                ended_0 = _S1185;
                spread_1 = threshold_0;
                geometry_density_0 = width_3;
                chain_throughput_0 = throughput_2;
                layer_0 = b_7;
                break;
            }
            float3  _S1245 = (&ray_2)->origin + make_float3 (geometry_density_0) * (&ray_2)->unit_direction;
            (&ray_2)->origin = _S1245;
            float3  _S1246 = flightWeight_0(scatter_in_0, extinction_in_0, spread_1, geometry_density_0, true);
            float3  _S1247 = weight_1;
            float3  _S1248 = _slang_select(passes_0, _S1247,_S1246);
            float3  throughput_4 = throughput_2 * _S1248;
            uint _S1249 = stream(_S1214, b_7 + 320U);
            tracking_0 = _S1249;
            weight_1 = throughput_3;
            float width_6 = width_3 + threshold_0 * geometry_density_0;
            float _S1250 = threshold_0 + 3.14159274101257324f;
            bool _S1251 = !replay_1;
            if(_S1251)
            {
                viewed_0 = true;
            }
            else
            {
                bool _S1252 = b_7 == _S1202;
                if(_S1252)
                {
                    viewed_0 = !passes_0;
                }
                else
                {
                    viewed_0 = false;
                }
            }
            TreeSample _S1253 = TreeSample_x24init_0(_S1184, _S1184, 0.0f, 0U);
            if(viewed_0)
            {
                float3  _S1254 = (&ray_2)->origin;
                float3  _S1255 = (&ray_2)->unit_direction;
                float3  _S1256 = (&ray_2)->unit_direction;
                uint _S1257 = stream(_S1214, b_7 + 64U);
                float3  _S1258 = extinction_in_0;
                float3  _S1259 = extinction_in_0;
                uint2  _S1260 = make_uint2 (_S1220);
                float3  _S1261 = (&ray_2)->unit_direction;
                uint _S1262 = arrivalLobe_0(b_7, (&prev_0)->lobe);
                FKHit _S1263 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1264 = _S1263;
                ShadowContext _S1265 = ShadowContext_x24init_0(_S1258, _S1259, _S1260, _S1261, b_7, _S1262, false, geometry_density_0, width_6, &_S1264, false);
                ShadowContext _S1266 = _S1265;
                TreeSample _S1267 = sampleLightTree_0(_S1254, _S1255, _S1256, 0.0f, true, _S1257, &_S1266);
                light_3 = _S1267;
            }
            else
            {
                light_3 = _S1253;
            }
            float _S1268 = phaseHG_0(g_in_0, dot_0((&ray_2)->unit_direction, light_3.dir));
            uint _S1269 = (fcptMaxBounces());
            bool _S1270 = b_7 < _S1269;
            if(_S1270)
            {
                _S1180 = (light_3.density) > 0.0f;
            }
            else
            {
                _S1180 = false;
            }
            float _S1271 = _slang_select(_S1180, _S1268,0.0f);
            float3  _S1272 = throughput_4 * light_3.radiance;
            float _S1273 = powerHeuristic(light_3.density, _S1271);
            float3  _S1274 = _S1272 * make_float3 (_S1268 * _S1273);
            float3  _S1275 = _slang_select(viewed_0, _S1274,_S1184);
            if(replay_1)
            {
                _S1181 = b_7 == _S1202;
            }
            else
            {
                _S1181 = false;
            }
            if(_S1181)
            {
                bool _S1276 = _S1189 == 2U;
                if(_S1276)
                {
                    float _S1277 = rgb_to_greyscale(_S1275);
                    passes_0 = _S1277 > 0.0f;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    Shift _S1278 = Shift_x24init_0(_S1275, 1.0f);
                    _S1183 = int(0);
                    ended_0 = _S1278;
                    spread_1 = _S1250;
                    geometry_density_0 = width_6;
                    chain_throughput_0 = throughput_4;
                    layer_0 = b_7;
                    break;
                }
                _S1183 = int(0);
                ended_0 = _S1185;
                spread_1 = _S1250;
                geometry_density_0 = width_6;
                chain_throughput_0 = throughput_4;
                layer_0 = b_7;
                break;
            }
            if(replay_1)
            {
                uint _S1279 = (fcptMaxBounces());
                _S1182 = b_7 >= _S1279;
            }
            else
            {
                _S1182 = false;
            }
            if(_S1182)
            {
                _S1183 = int(0);
                ended_0 = _S1185;
                spread_1 = _S1250;
                geometry_density_0 = width_6;
                chain_throughput_0 = throughput_4;
                layer_0 = b_7;
                break;
            }
            if(_S1251)
            {
                Reservoir candidate_3 = _S1219;
                uint _S1280 = extractBits_0(_S1219.path, 10U, 2U);
                bool _S1281 = _S1280 == 1U;
                if(_S1281)
                {
                    float3  _S1282 = safeDivide(_S1275, _S1184);
                    (&candidate_3)->radiance = _S1282;
                }
                else
                {
                    uint _S1283 = insertBits_0(0U, b_7 + 1U, 5U, 5U);
                    uint _S1284 = insertBits_0(_S1283, 2U, 10U, 2U);
                    (&candidate_3)->path = _S1284;
                }
                Reservoir _S1285 = withEnd(candidate_3, 0U, b_7, _S1275);
                offer(sel_7, _S1285, _S1275 * make_float3 (scale_3) / make_float3 (density_2));
                float _S1286 = survivalProbability(throughput_4, density_2);
                uint _S1287 = stream(_S1214, b_7 + 128U);
                Random _S1288 = pcg(_S1287);
                bool _S1289 = _S1286 < (_S1288.value);
                if(_S1289)
                {
                    scatter_2 = true;
                }
                else
                {
                    uint _S1290 = (fcptMaxBounces());
                    scatter_2 = b_7 >= _S1290;
                }
                if(scatter_2)
                {
                    _S1183 = int(0);
                    ended_0 = _S1185;
                    spread_1 = _S1250;
                    geometry_density_0 = width_6;
                    chain_throughput_0 = throughput_4;
                    layer_0 = b_7;
                    break;
                }
                float _S1291 = density_2 * _S1286;
                density_2 = _S1291;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S1292 = stream(_S1214, b_7);
            float3  _S1293 = samplePhase_0(g_in_0, (&ray_2)->unit_direction, _S1292, &phase_pdf_0);
            (&ray_2)->unit_direction = _S1293;
            NEEVertex _S1294 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_2)->origin, _S1184, (&ray_2)->origin);
            nee_vertex_0 = _S1294;
            Vertex _S1295 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_0 = _S1295;
            float _S1296 = (&prev_0)->pdf;
            FKRay _S1297 = ray_2;
            FKHit _S1298 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S1299 = (fcptTraverseInstanceBVH((_S1297), (true), (4.294967296e+09f), (false), (_S1298), (false)));
            hit_4 = _S1299;
            b_5 = b_7;
            throughput_2 = throughput_4;
            threshold_0 = _S1250;
            width_3 = width_6;
            sky_pdf_0 = _S1296;
        }
        if(_S1183 != int(1))
        {
            width_3 = geometry_density_0;
            throughput_2 = chain_throughput_0;
            b_5 = layer_0;
            passes_0 = true;
            break;
        }
        ended_0 = _S1185;
        spread_1 = threshold_0;
        passes_0 = false;
        break;
    }
    if(passes_0)
    {
        return ended_0;
    }
    bool _S1300 = b_5 == 4294967295U;
    bool _S1301 = ((&hit_4)->instance_index) == 4294967295U;
    if(_S1301)
    {
        bool _S1302 = !(&nee_vertex_0)->none;
        float _S1303 = _slang_select(_S1302, sky_pdf_0,0.0f);
        float _S1304 = escapeWeight_0(_S1303, (&ray_2)->unit_direction);
        float3  _S1305 = environment_0((&ray_2)->unit_direction, b_5, (&prev_0)->lobe);
        float3  _S1306 = throughput_2 * _S1305;
        if(replay_1)
        {
            bool _S1307 = b_5 == _S1202;
            if(_S1307)
            {
                passes_0 = _S1189 == 3U;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                return Shift_x24init_0(_S1306 * make_float3 (_S1304) / make_float3 (r_8->jac), density_2 / r_8->jac);
            }
            if(_S1201)
            {
                passes_0 = _S1198;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                passes_0 = b_5 == _S1187;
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
                return Shift_x24init_0(_S1306 * make_float3 (_S1304), 1.0f);
            }
            return _S1185;
        }
        Reservoir candidate_4 = chain_0;
        uint _S1308 = extractBits_0((&chain_0)->path, 10U, 2U);
        bool _S1309 = _S1308 == 1U;
        if(_S1309)
        {
            uint _S1310 = extractBits_0((&chain_0)->path, 5U, 5U);
            bool _S1311 = _S1310 == b_5;
            float _S1312 = _slang_select(_S1311, 1.0f,_S1304);
            float3  _S1313 = safeDivide(_S1306 * make_float3 (_S1312), _S1184);
            (&candidate_4)->radiance = _S1313;
        }
        else
        {
            bool _S1314 = (&prev_0)->rough;
            if(_S1314)
            {
                uint _S1315 = insertBits_0(0U, b_5 + 1U, 5U, 5U);
                uint _S1316 = insertBits_0(_S1315, 3U, 10U, 2U);
                uint _S1317 = insertBits_0(_S1316, (&prev_0)->lobe, 15U, 3U);
                bool _S1318 = (&prev_0)->inside;
                uint _S1319 = _slang_select(_S1318, 1U,0U);
                uint _S1320 = insertBits_0(_S1317, _S1319, 22U, 1U);
                (&candidate_4)->path = _S1320;
                (&candidate_4)->jac = (&prev_0)->pdf;
                (&candidate_4)->dir = (&ray_2)->unit_direction;
            }
        }
        float3  _S1321 = _S1306 * make_float3 (_S1304);
        Reservoir _S1322 = withEnd(candidate_4, 3U, b_5, _S1321);
        offer(sel_7, _S1322, _S1321 * make_float3 (scale_3) / make_float3 (density_2));
        return _S1185;
    }
    float3  _S1323 = (&ray_2)->origin + make_float3 ((&hit_4)->distance) * (&ray_2)->unit_direction;
    (&ray_2)->origin = _S1323;
    bool _S1324 = (fcptVaryingUsed());
    if(_S1324)
    {
        passes_0 = filling_2 != 4294967295U;
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        bool _S1325 = !replay_1;
        if(_S1325)
        {
            float3  _S1326 = throughput_2 * glowed_0 / make_float3 (density_2);
            float3  _S1327 = sel_7->glow + _S1326;
            sel_7->glow = _S1327;
        }
        float3  _S1328 = throughput_2 * weight_1;
        throughput_2 = _S1328;
    }
    else
    {
        float3  _S1329 = flightWeight_0(scatter_in_0, extinction_in_0, (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f, (&hit_4)->distance, false);
        float3  _S1330 = throughput_2 * _S1329;
        throughput_2 = _S1330;
    }
    float _S1331 = width_3 + spread_1 * (&hit_4)->distance;
    uint _S1332 = b_5 + 1U;
    b_5 = _S1332;
    layer_0 = 0U;
    width_3 = _S1331;
    passes_0 = false;
    threshold_0 = 0.0f;
    turned_1 = false;
    is_inside_5 = false;
    chain_throughput_0 = _S1184;
    float3  reconnection_0 = _S1184;
    viewed_0 = _S1300;
    for(;;)
    {
        bool _S1333 = ((&hit_4)->is_point_light) == 1U;
        if(replay_1)
        {
            _S1180 = _S1189 == 1U;
        }
        else
        {
            _S1180 = false;
        }
        if(_S1180)
        {
            _S1181 = b_5 == _S1188;
        }
        else
        {
            _S1181 = false;
        }
        if(_S1181)
        {
            bool _S1334 = ((&hit_4)->instance_index) != (_S1203.instance_index);
            if(_S1334)
            {
                _S1182 = true;
            }
            else
            {
                _S1182 = ((&hit_4)->triangle_index) != (_S1203.triangle_index);
            }
        }
        else
        {
            _S1182 = false;
        }
        if(_S1182)
        {
            return _S1185;
        }
        FKMedium _S1335 = Medium_x24init_0(_S1184, _S1184, 0.0f);
        BSDFMaterial _S1336 = Material_x24init_0(_S1184, _S1184, 0.0f, 0.0f, 0.0f, 0.0f, _S1184, throughput_3, 1.0f, _S1184, _S1184, 0.5f, 0.0f, 0.0f, _S1184, 0.0f, _S1184);
        FKMedium _S1337 = _S1335;
        FKSurface _S1338 = Surface_x24init_0(_S1184, _S1184, 0.0f, &_S1336, false, 0U, 1.0f, false, &_S1337, 4294967295U, _S1184);
        bool _S1339 = !_S1333;
        bool is_inside_6;
        float3  front_n_0;
        float3  throughput_5;
        FKSurface surface_12;
        if(_S1339)
        {
            uint _S1340 = stream(_S1214, b_5);
            uint _S1341 = arrivalLobe_0(b_5, (&prev_0)->lobe);
            FKSurface _S1342 = (fcptSurfaceAtPath((hit_4), ((&ray_2)->origin), (_S1340), (width_3), (layer_0), (b_5), (_S1341), ((&ray_2)->unit_direction)));
            bool _S1343 = !passes_0;
            FKSurface _S1344 = _S1342;
            FKSurface _S1345 = emitting_0(&_S1344, _S1343);
            uint _S1346 = stream(_S1214, b_5 + 256U);
            Random _S1347 = pcg(_S1346);
            FKSurface _S1348 = _S1345;
            FKSurface _S1349 = uncovered_0(&_S1348, _S1347.value);
            float _S1350 = facingSign(_S1349.material.transmission, _S1349.geometry_n, (&ray_2)->unit_direction);
            bool _S1351 = _S1350 < 0.0f;
            bool _S1352 = (_S1349.material.transmission) > 0.0f;
            if(_S1352)
            {
                bool _S1353 = arrivesBehind_0((&ray_2)->unit_direction, _S1349.geometry_n);
                scatter_2 = _S1353;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1354 = _S1349;
            FKSurface _S1355 = facingRay_0(&_S1354, (&ray_2)->unit_direction);
            if(passes_0)
            {
                bool _S1356 = arrivesBehind_0((&ray_2)->unit_direction, _S1355.geometry_n);
                is_inside_6 = _S1356;
            }
            else
            {
                is_inside_6 = scatter_2;
            }
            if(is_inside_6)
            {
                float3  _S1357 = beerLambert((&hit_4)->distance, _S1355.material.absorption);
                float3  _S1358 = throughput_2 * _S1357;
                front_n_0 = _S1358;
            }
            else
            {
                front_n_0 = throughput_2;
            }
            bool _S1359 = !_S1355.skip;
            float geometry_density_1 = (F32_abs((dot_0(_S1355.geometry_n, (&ray_2)->unit_direction)))) / ((&hit_4)->distance * (&hit_4)->distance);
            bool _S1360 = b_5 == _S1332;
            if(_S1360)
            {
                float _S1361 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1361;
            }
            else
            {
                geometry_density_0 = threshold_0;
            }
            float3  _S1362 = front_n_0;
            float _S1363 = geometry_density_0;
            scatter_2 = _S1359;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S1363;
            surface_12 = _S1355;
            front_n_0 = _S1349.smooth_n;
            throughput_5 = _S1362;
            turned_1 = _S1351;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            surface_12 = _S1338;
            front_n_0 = _S1184;
            throughput_5 = throughput_2;
            is_inside_6 = is_inside_5;
        }
        bool _S1364;
        if(scatter_2)
        {
            _S1364 = (&prev_0)->rough;
        }
        else
        {
            _S1364 = false;
        }
        bool _S1365;
        if(_S1364)
        {
            _S1365 = ((&prev_0)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S1365 = false;
        }
        FKSurface _S1366 = surface_12;
        FKSurface _S1367 = surface_12;
        float _S1368 = dot_0(surface_12.smooth_n, - (&ray_2)->unit_direction);
        float2  _S1369 = vertexEta(_S1366.material, _S1368);
        bool _S1370;
        if(scatter_2)
        {
            uint _S1371 = (fcptMaxBounces());
            _S1370 = b_5 <= _S1371;
        }
        else
        {
            _S1370 = false;
        }
        bool _S1372;
        if(_S1370)
        {
            bool _S1373 = neeDecision(_S1366.material, _S1368, _S1369.x, _S1369.y);
            _S1372 = _S1373;
        }
        else
        {
            _S1372 = false;
        }
        bool _S1374;
        if(passes_0)
        {
            _S1374 = true;
        }
        else
        {
            _S1374 = layer_0 != 0U;
        }
        bool nee_0;
        if(_S1374)
        {
            nee_0 = false;
        }
        else
        {
            nee_0 = _S1372;
        }
        bool _S1375 = (fcptHairUsed());
        bool _S1376;
        if(_S1375)
        {
            float3  _S1377 = surface_12.hair;
            _S1376 = (dot_0(_S1377, _S1377)) > 0.0f;
        }
        else
        {
            _S1376 = false;
        }
        bool _S1378;
        if(_S1376)
        {
            _S1378 = true;
        }
        else
        {
            BSDFMaterial _S1379 = _S1366.material;
            bool _S1380 = isTranslucent_0(&_S1379);
            _S1378 = _S1380;
        }
        bool _S1381;
        if(_S1378)
        {
            _S1381 = true;
        }
        else
        {
            bool _S1382 = (_S1366.material.transmission) > 0.0f;
            if(_S1382)
            {
                uint _S1383 = (fcptLayers((hit_4)));
                _S1381 = _S1383 == 1U;
            }
            else
            {
                _S1381 = false;
            }
        }
        float3  _S1384 = emitted_0(_S1366.material.emissive, (&ray_2)->unit_direction, front_n_0);
        float3  emission_0;
        if(_S1333)
        {
            float3  _S1385 = (fcptCalculatePointLightContrib(((&hit_4)->instance_index)));
            emission_0 = _S1385;
        }
        else
        {
            emission_0 = _S1384;
        }
        bool _S1386 = !replay_1;
        bool _S1387;
        if(_S1386)
        {
            _S1387 = true;
        }
        else
        {
            _S1387 = b_5 >= _S1202;
        }
        bool _S1388;
        if(_S1387)
        {
            float _S1389 = rgb_to_greyscale(emission_0);
            _S1388 = _S1389 > 0.0f;
        }
        else
        {
            _S1388 = false;
        }
        float3  emission_1;
        if(_S1388)
        {
            NEEVertex _S1390 = nee_vertex_0;
            FKHit _S1391 = hit_4;
            float _S1392 = emissionWeight_0(&_S1390, &_S1391, (&ray_2)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1392);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1393;
        if(replay_1)
        {
            _S1393 = _S1189 == 1U;
        }
        else
        {
            _S1393 = false;
        }
        bool _S1394;
        if(_S1393)
        {
            _S1394 = b_5 > _S1188;
        }
        else
        {
            _S1394 = false;
        }
        bool _S1395;
        if(_S1394)
        {
            _S1395 = b_5 == _S1187;
        }
        else
        {
            _S1395 = false;
        }
        bool _S1396;
        if(_S1395)
        {
            bool _S1397 = _S1190 == 1U;
            if(_S1397)
            {
                _S1396 = true;
            }
            else
            {
                _S1396 = _S1190 == 2U;
            }
        }
        else
        {
            _S1396 = false;
        }
        if(_S1396)
        {
            bool _S1398 = _S1333 != (_S1190 == 2U);
            if(_S1398)
            {
                return _S1185;
            }
            return Shift_x24init_0(throughput_5 * emission_1 / make_float3 (r_8->jac), density_2 / r_8->jac);
        }
        uint _S1399 = extractBits_0((&chain_0)->path, 10U, 2U);
        bool _S1400 = _S1399 == 1U;
        Reservoir here_0 = chain_0;
        uint _S1401 = insertBits_0(0U, b_5, 5U, 5U);
        uint _S1402 = insertBits_0(_S1401, 1U, 10U, 2U);
        uint _S1403 = insertBits_0(_S1402, (&prev_0)->lobe, 15U, 3U);
        bool _S1404 = (&prev_0)->inside;
        uint _S1405 = _slang_select(_S1404, 1U,0U);
        uint _S1406 = insertBits_0(_S1403, _S1405, 22U, 1U);
        (&here_0)->path = _S1406;
        float _S1407 = (&prev_0)->pdf * geometry_density_0;
        (&here_0)->jac = _S1407;
        fcptWithReservoirHit((&here_0), (&hit_4));
        bool _S1408;
        if(replay_1)
        {
            _S1408 = _S1189 == 1U;
        }
        else
        {
            _S1408 = false;
        }
        bool _S1409;
        if(_S1408)
        {
            _S1409 = b_5 == _S1188;
        }
        else
        {
            _S1409 = false;
        }
        bool _S1410 = b_5 == _S1202;
        bool _S1411;
        if(_S1410)
        {
            bool _S1412 = !scatter_2;
            if(_S1412)
            {
                _S1411 = true;
            }
            else
            {
                bool _S1413 = _S1189 != 1U;
                if(_S1413)
                {
                    _S1411 = _S1189 != 3U;
                }
                else
                {
                    _S1411 = false;
                }
            }
        }
        else
        {
            _S1411 = false;
        }
        bool _S1414;
        if(_S1411)
        {
            _S1414 = _S1189 == 2U;
        }
        else
        {
            _S1414 = false;
        }
        bool _S1415;
        if(_S1414)
        {
            _S1415 = !_S1365;
        }
        else
        {
            _S1415 = false;
        }
        bool _S1416;
        if(_S1415)
        {
            _S1416 = _S1190 != 4U;
        }
        else
        {
            _S1416 = false;
        }
        bool _S1417 = _S1188 == _S1187;
        bool _S1418;
        if(_S1417)
        {
            _S1418 = _S1190 == 0U;
        }
        else
        {
            _S1418 = false;
        }
        bool _S1419;
        if(_S1418)
        {
            _S1419 = ((&hit_4)->instance_index) == (_S1203.instance_index);
        }
        else
        {
            _S1419 = false;
        }
        bool _S1420;
        if(_S1419)
        {
            _S1420 = ((&hit_4)->triangle_index) == (_S1203.triangle_index);
        }
        else
        {
            _S1420 = false;
        }
        bool _S1421;
        if(_S1420)
        {
            _S1421 = _S1365;
        }
        else
        {
            _S1421 = false;
        }
        bool _S1422 = _slang_select(_S1409, _S1421,_S1416);
        bool _S1423;
        if(nee_0)
        {
            _S1423 = _slang_select(replay_1, _S1422,scatter_2);
        }
        else
        {
            _S1423 = false;
        }
        TreeSample _S1424 = TreeSample_x24init_0(_S1184, _S1184, 0.0f, 0U);
        uint2  _S1425 = make_uint2 (0U);
        float2  _S1426 = make_float2 (0.0f);
        FKHit _S1427 = Hit_x24init_0(_S1426, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1428 = _S1427;
        ShadowContext _S1429 = ShadowContext_x24init_0(_S1184, _S1184, _S1425, _S1184, 0U, 0U, false, 0.0f, 0.0f, &_S1428, false);
        bool _S1430;
        if(nee_0)
        {
            _S1430 = _S1387;
        }
        else
        {
            _S1430 = false;
        }
        ShadowContext context_5;
        if(_S1430)
        {
            uint _S1431 = arrivalLobe_0(b_5, (&prev_0)->lobe);
            FKMedium _S1432 = (fcptOutsideMedium((hit_4)));
            FKSurface _S1433 = surface_12;
            FKHit _S1434 = hit_4;
            FKMedium _S1435 = _S1432;
            ShadowContext _S1436 = shadowContext_0(&_S1433, turned_1, extinction_in_0, filling_2, (&ray_2)->unit_direction, b_5, _S1431, (&hit_4)->distance, width_3, &_S1434, _S1376, &_S1435);
            context_5 = _S1436;
        }
        else
        {
            context_5 = _S1429;
        }
        float3  throughput_6;
        float3  lit_0;
        if(_S1423)
        {
            float3  _S1437 = (&ray_2)->origin;
            if(_S1376)
            {
                throughput_6 = _S1184;
            }
            else
            {
                throughput_6 = _S1367.smooth_n;
            }
            FKSurface _S1438 = surface_12;
            uint _S1439 = stream(_S1214, b_5 + 64U);
            ShadowContext _S1440 = context_5;
            TreeSample _S1441 = sampleLightTree_0(_S1437, throughput_6, surface_12.geometry_n, surface_12.geometry_offset, _S1381, _S1439, &_S1440);
            bool _S1442 = any_1((_S1441.radiance) != _S1184);
            if(_S1442)
            {
                if(_S1376)
                {
                    uint _S1443 = (fcptMaxBounces());
                    bool _S1444 = b_5 < _S1443;
                    FKSurface _S1445 = surface_12;
                    TreeSample _S1446 = _S1441;
                    float3  _S1447 = hairLight_0(&_S1445, (&ray_2)->unit_direction, &_S1446, _S1444);
                    lit_0 = _S1447;
                }
                else
                {
                    float _S1448 = _S1369.x;
                    float _S1449 = _S1369.y;
                    uint _S1450 = (fcptMaxBounces());
                    bool _S1451 = b_5 < _S1450;
                    TreeSample _S1452 = _S1441;
                    BSDFMaterial _S1453 = _S1366.material;
                    float3  _S1454 = lightBSDF_0((&ray_2)->unit_direction, &_S1452, _S1367.smooth_n, _S1438.geometry_n, &_S1453, _S1448, _S1449, _S1451, surface_12.random_state);
                    lit_0 = _S1454;
                }
            }
            else
            {
                lit_0 = _S1184;
            }
            light_3 = _S1441;
        }
        else
        {
            light_3 = _S1424;
            lit_0 = _S1184;
        }
        bool _S1455;
        bool viewed_1;
        bool refracted_4;
        bool wrong_side_0;
        bool _S1456;
        float density_4;
        if(_S1409)
        {
            bool _S1457 = !_S1365;
            if(_S1457)
            {
                return _S1185;
            }
            float3  throughput_7 = throughput_5 * make_float3 (geometry_density_0);
            float density_5 = density_2 * geometry_density_0;
            if(_S1417)
            {
                _S1455 = _S1190 == 1U;
            }
            else
            {
                _S1455 = false;
            }
            if(_S1455)
            {
                return Shift_x24init_0(throughput_7 * emission_1 / make_float3 (r_8->jac), density_5 / r_8->jac);
            }
            if(_S1417)
            {
                viewed_1 = _S1190 == 0U;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                bool _S1458 = !nee_0;
                if(_S1458)
                {
                    passes_0 = true;
                }
                else
                {
                    float _S1459 = rgb_to_greyscale(light_3.radiance);
                    passes_0 = !(_S1459 > 0.0f);
                }
                if(passes_0)
                {
                    return _S1185;
                }
                return Shift_x24init_0(throughput_7 * lit_0 / make_float3 (r_8->jac), density_5 / r_8->jac);
            }
            if(_S1417)
            {
                refracted_4 = _S1190 == 4U;
            }
            else
            {
                refracted_4 = false;
            }
            if(refracted_4)
            {
                bool _S1460 = !nee_0;
                if(_S1460)
                {
                    return _S1185;
                }
                float _S1461 = environmentPdf_0(r_8->dir);
                float3  _S1462 = skyBSDF((&ray_2)->unit_direction, r_8->dir, surface_12, _S1369, is_inside_6, _S1461, surface_12.random_state);
                return Shift_x24init_0(throughput_7 * _S1462 * r_8->radiance / make_float3 (r_8->jac), density_5 / r_8->jac);
            }
            uint _S1463 = extractBits_0(_S1186, 21U, 1U);
            bool _S1464 = nee_0 != (_S1463 == 1U);
            if(_S1464)
            {
                return _S1185;
            }
            throughput_6 = throughput_7;
            density_4 = density_5;
        }
        else
        {
            if(replay_1)
            {
                _S1455 = _S1410;
            }
            else
            {
                _S1455 = false;
            }
            if(_S1455)
            {
                bool _S1465 = !scatter_2;
                if(_S1465)
                {
                    viewed_1 = true;
                }
                else
                {
                    bool _S1466 = _S1189 != 1U;
                    if(_S1466)
                    {
                        viewed_1 = _S1189 != 3U;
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
                bool _S1467 = _S1189 == 2U;
                if(_S1467)
                {
                    passes_0 = nee_0;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1365;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1190 == 4U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    if(_S1376)
                    {
                        return _S1185;
                    }
                    uint _S1468 = stream(_S1214, b_5 + 448U);
                    FKRay _S1469 = ray_2;
                    FKSurface _S1470 = surface_12;
                    ShadowContext _S1471 = context_5;
                    SkySample _S1472 = sampleSky_0(&_S1469, &_S1470, _S1369, is_inside_6, _S1468, surface_12.random_state, &_S1471);
                    return Shift_x24init_0(throughput_5 * _S1472.color, 1.0f);
                }
                if(_S1467)
                {
                    passes_0 = nee_0;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1365;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float _S1473 = rgb_to_greyscale(light_3.radiance);
                    bool _S1474 = !(_S1473 > 0.0f);
                    if(_S1474)
                    {
                        return _S1185;
                    }
                    return Shift_x24init_0(throughput_5 * lit_0, 1.0f);
                }
                if(_S1201)
                {
                    passes_0 = _S1190 == 2U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1333;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    return Shift_x24init_0(throughput_5 * emission_1, 1.0f);
                }
                if(_S1201)
                {
                    passes_0 = _S1190 == 1U;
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
                    passes_0 = !_S1365;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    return Shift_x24init_0(throughput_5 * emission_1, 1.0f);
                }
                return _S1185;
            }
            else
            {
                if(_S1386)
                {
                    refracted_4 = scatter_2;
                }
                else
                {
                    refracted_4 = false;
                }
                if(refracted_4)
                {
                    bool _S1475 = b_5 > 0U;
                    if(_S1475)
                    {
                        Reservoir candidate_5 = chain_0;
                        if(_S1400)
                        {
                            float3  _S1476 = safeDivide(throughput_5 * emission_1, chain_throughput_0);
                            (&candidate_5)->radiance = _S1476;
                        }
                        else
                        {
                            if(_S1365)
                            {
                                candidate_5 = here_0;
                            }
                        }
                        float3  _S1477 = throughput_5 * emission_1;
                        Reservoir _S1478 = withEnd(candidate_5, 1U, b_5, _S1477);
                        offer(sel_7, _S1478, _S1477 * make_float3 (scale_3) / make_float3 (density_2));
                    }
                    else
                    {
                        float3  _S1479 = throughput_5 * emission_1;
                        float3  _S1480 = sel_7->glow + _S1479;
                        sel_7->glow = _S1480;
                    }
                    if(nee_0)
                    {
                        float3  _S1481 = throughput_5 * lit_0;
                        Reservoir candidate_6 = chain_0;
                        if(_S1400)
                        {
                            float3  _S1482 = safeDivide(_S1481, chain_throughput_0);
                            (&candidate_6)->radiance = _S1482;
                        }
                        else
                        {
                            if(_S1365)
                            {
                                candidate_6 = here_0;
                                uint _S1483 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S1483;
                                (&candidate_6)->dir = light_3.dir;
                                (&candidate_6)->radiance = light_3.radiance;
                            }
                            else
                            {
                                uint _S1484 = insertBits_0(0U, b_5 + 1U, 5U, 5U);
                                uint _S1485 = insertBits_0(_S1484, 2U, 10U, 2U);
                                (&candidate_6)->path = _S1485;
                            }
                        }
                        Reservoir _S1486 = withEnd(candidate_6, 0U, b_5, _S1481);
                        offer(sel_7, _S1486, _S1481 * make_float3 (scale_3) / make_float3 (density_2));
                    }
                    if(nee_0)
                    {
                        if(_S1376)
                        {
                            wrong_side_0 = false;
                        }
                        else
                        {
                            bool _S1487 = environmentMapped_0();
                            wrong_side_0 = _S1487;
                        }
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        uint _S1488 = (fcptMaxBounces());
                        _S1456 = b_5 < _S1488;
                    }
                    else
                    {
                        _S1456 = false;
                    }
                    if(_S1456)
                    {
                        uint _S1489 = stream(_S1214, b_5 + 448U);
                        FKRay _S1490 = ray_2;
                        FKSurface _S1491 = surface_12;
                        ShadowContext _S1492 = context_5;
                        SkySample _S1493 = sampleSky_0(&_S1490, &_S1491, _S1369, is_inside_6, _S1489, surface_12.random_state, &_S1492);
                        float3  _S1494 = throughput_5 * _S1493.color;
                        Reservoir candidate_7 = chain_0;
                        if(_S1400)
                        {
                            float3  _S1495 = safeDivide(_S1494, chain_throughput_0);
                            (&candidate_7)->radiance = _S1495;
                        }
                        else
                        {
                            if(_S1365)
                            {
                                candidate_7 = here_0;
                                uint _S1496 = insertBits_0((&candidate_7)->path, 1U, 21U, 1U);
                                (&candidate_7)->path = _S1496;
                                (&candidate_7)->dir = _S1493.dir;
                                (&candidate_7)->radiance = _S1493.radiance;
                            }
                            else
                            {
                                uint _S1497 = insertBits_0(0U, b_5 + 1U, 5U, 5U);
                                uint _S1498 = insertBits_0(_S1497, 2U, 10U, 2U);
                                (&candidate_7)->path = _S1498;
                            }
                        }
                        Reservoir _S1499 = withEnd(candidate_7, 4U, b_5, _S1494);
                        offer(sel_7, _S1499, _S1494 * make_float3 (scale_3) / make_float3 (density_2));
                    }
                }
            }
            throughput_6 = throughput_5;
            density_4 = density_2;
        }
        if(scatter_2)
        {
            uint _S1500 = (fcptMaxBounces());
            _S1455 = b_5 <= _S1500;
        }
        else
        {
            _S1455 = false;
        }
        bool _S1501;
        bool _S1502;
        bool _S1503;
        bool _S1504;
        bool straight_0;
        bool _S1505;
        bool _S1506;
        bool _S1507;
        bool _S1508;
        bool _S1509;
        bool _S1510;
        bool _S1511;
        bool _S1512;
        bool _S1513;
        bool _S1514;
        bool _S1515;
        bool _S1516;
        bool _S1517;
        bool _S1518;
        bool _S1519;
        bool _S1520;
        bool _S1521;
        float density_6;
        float sky_pdf_2;
        float spread_4;
        uint b_8;
        float3  throughput_8;
        float3  throughput_9;
        float3  throughput_10;
        if(_S1455)
        {
            if(replay_1)
            {
                viewed_1 = _S1410;
            }
            else
            {
                viewed_1 = false;
            }
            uint _S1522 = extractBits_0(_S1186, 15U, 3U);
            uint _S1523 = extractBits_0(_S1186, 18U, 3U);
            uint _S1524 = _slang_select(_S1409, _S1523,_S1522);
            float3  _S1525 = r_8->dir;
            bool refracted_5 = _S1524 == 1U;
            SampleBSDF _S1526 = SampleBSDF_x24init_0(_S1184, _S1184, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_5 = _S1526;
            float3  reconnection_1;
            if(viewed_1)
            {
                uint _S1527 = extractBits_0(_S1186, 22U, 1U);
                bool _S1528 = is_inside_6 != (_S1527 == 1U);
                if(_S1528)
                {
                    return _S1185;
                }
                bool _S1529 = _S1189 == 1U;
                if(_S1529)
                {
                    float3  _S1530 = (fcptHitPosition((_S1203)));
                    throughput_8 = _S1530;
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
                    BSDFMaterial _S1531 = _S1366.material;
                    bool _S1532 = isTranslucent_0(&_S1531);
                    if(_S1532)
                    {
                        refracted_4 = _S1524 == 0U;
                    }
                    else
                    {
                        refracted_4 = false;
                    }
                    if(refracted_4)
                    {
                        float3  _S1533 = throughput_8 - (&ray_2)->origin;
                        float3  _S1534 = _slang_select(_S1529, _S1533,_S1525);
                        wrong_side_0 = (dot_0(_S1367.smooth_n, _S1534) * _S1368) < 0.0f;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    refracted_4 = wrong_side_0;
                }
                if(_S1529)
                {
                    float3  _S1535 = (&ray_2)->origin;
                    FKSurface _S1536 = surface_12;
                    float3  _S1537 = - _S1367.smooth_n;
                    bool _S1538 = is_inside_6 != refracted_4;
                    float3  _S1539 = _slang_select(_S1538, _S1537,_S1367.smooth_n);
                    float3  _S1540 = throughput_8 - (_S1535 + make_float3 (_S1536.geometry_offset) * _S1539);
                    float3  _S1541 = ((((_S1540)) * make_float3(rnorm3df(((_S1540)).x, ((_S1540)).y, ((_S1540)).z))));
                    reconnection_1 = _S1541;
                }
                else
                {
                    reconnection_1 = _S1525;
                }
                if(_S1376)
                {
                    wrong_side_0 = false;
                }
                else
                {
                    bool _S1542 = wrongSide_0(is_inside_6, refracted_4, reconnection_1, surface_12.geometry_n);
                    wrong_side_0 = _S1542;
                }
                if(wrong_side_0)
                {
                    return _S1185;
                }
                float3  _S1543 = throughput_8;
                throughput_8 = reconnection_1;
                b_8 = _S1524;
                wrong_side_0 = false;
                reconnection_1 = _S1543;
            }
            else
            {
                bool _S1544 = !_S1409;
                if(_S1544)
                {
                    SampleBSDF bsdf_sampled_0;
                    SampleBSDF _S1545;
                    if(_S1376)
                    {
                        SampleBSDF _S1546 = (fcptSampleHair((surface_12.hair), (_S1366.material.albedo), (_S1366.material.specular_tint), ((&ray_2)->unit_direction), (surface_12.random_state)));
                        _S1545 = _S1546;
                    }
                    else
                    {
                        SampleBSDF _S1547 = sampleBSDF((&ray_2)->unit_direction, _S1367.smooth_n, _S1366.material, _S1369.x, _S1369.y, surface_12.random_state, _S1426);
                        _S1545 = _S1547;
                    }
                    bsdf_sampled_0 = _S1545;
                    if(_S1376)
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
                            return _S1185;
                        }
                        break;
                    }
                    if(_S1376)
                    {
                        wrong_side_0 = false;
                    }
                    else
                    {
                        bool _S1548 = wrongSide_0(is_inside_6, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, surface_12.geometry_n);
                        wrong_side_0 = _S1548;
                    }
                    if(wrong_side_0)
                    {
                        _S1456 = (_S1366.material.transmission) > 0.0f;
                    }
                    else
                    {
                        _S1456 = false;
                    }
                    if(_S1456)
                    {
                        SampleBSDF _S1549 = sampleBSDF((&bsdf_sampled_0)->unit_direction, surface_12.geometry_n, _S1366.material, _S1369.x, _S1369.y, (&bsdf_sampled_0)->random_state, _S1426);
                        (&bsdf_sampled_0)->unit_direction = _S1549.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S1549.refracted;
                        (&bsdf_sampled_0)->throughput = _S1549.throughput;
                        (&bsdf_sampled_0)->lobe = _S1549.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S1550 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, surface_12.geometry_n)) * surface_12.geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S1550;
                        }
                    }
                    uint _S1551 = (&bsdf_sampled_0)->lobe;
                    float3  _S1552 = (&bsdf_sampled_0)->unit_direction;
                    bool _S1553 = (&bsdf_sampled_0)->refracted;
                    lobe_5 = bsdf_sampled_0;
                    float _S1554 = (&bsdf_sampled_0)->pdf;
                    float _S1555 = _slang_select(wrong_side_0, 0.0f,_S1554);
                    (&lobe_5)->pdf = _S1555;
                    throughput_8 = _S1552;
                    b_8 = _S1551;
                    refracted_4 = _S1553;
                }
                else
                {
                    throughput_8 = _S1525;
                    b_8 = _S1524;
                    wrong_side_0 = false;
                    refracted_4 = refracted_5;
                }
                reconnection_1 = reconnection_0;
            }
            if(viewed_1)
            {
                _S1456 = true;
            }
            else
            {
                _S1456 = _S1409;
            }
            float3  chain_throughput_1;
            if(_S1456)
            {
                if(_S1376)
                {
                    SampleBSDF _S1556 = (fcptConnectHair((surface_12.hair), (_S1366.material.albedo), (_S1366.material.specular_tint), ((&ray_2)->unit_direction), (throughput_8)));
                    lobe_5 = _S1556;
                }
                else
                {
                    float3  _S1557 = (&ray_2)->unit_direction;
                    float _S1558 = sign_0(_S1368);
                    float3  _S1559 = _S1367.smooth_n * make_float3 (_S1558);
                    float _S1560 = dot_0(_S1559, throughput_8);
                    float _S1561 = _S1366.material.roughness;
                    float _S1562 = _S1561 * _S1561;
                    AnisotropicFrame _S1563 = anisotropicFrame(_S1366.material, _S1559);
                    float3  _S1564 = negate_0(_S1557);
                    SheenProfile _S1565 = sheenProfile(_S1564, _S1559, _S1366.material);
                    float3  _S1566 = reflectedHalf(_S1557, throughput_8);
                    bool _S1567 = b_8 == 1U;
                    if(_S1567)
                    {
                        float3  _S1568 = refractedHalf(_S1557, throughput_8, _S1367.smooth_n, _S1369.x, _S1369.y);
                        throughput_9 = _S1568;
                    }
                    else
                    {
                        throughput_9 = _S1566;
                    }
                    bool _S1569 = b_8 == 0U;
                    if(_S1569)
                    {
                        _S1501 = true;
                    }
                    else
                    {
                        _S1501 = b_8 == 6U;
                    }
                    if(_S1501)
                    {
                        float3  _S1570 = sampledHalf(_S1557, _S1367.smooth_n, _S1366.material, surface_12.random_state, _S1563);
                        throughput_10 = _S1570;
                    }
                    else
                    {
                        throughput_10 = throughput_9;
                    }
                    float3  _S1571 = negate_0(_S1557);
                    float _S1572 = _S1369.x;
                    float _S1573 = _S1369.y;
                    BSDFLobes _S1574 = bsdfLobes(_S1557, _S1571, _S1559, throughput_10, _S1366.material, _S1572, _S1573, _S1563, _S1565);
                    BSDFLobes lobe_terms_1 = _S1574;
                    float _S1575 = translucentShare(_S1366.material);
                    (&lobe_terms_1)->translucent_share = _S1575;
                    switch(b_8)
                    {
                    case 0U:
                        {
                            float _S1576 = diffusePDF(_S1560, 0.0f, (F32_abs((_S1368))), _S1562, lobe_terms_1, _S1572, _S1573);
                            float3  _S1577 = diffuseBSDF(throughput_8, _S1559, _S1562, _S1366.material, lobe_terms_1);
                            density_6 = _S1576;
                            chain_throughput_1 = _S1577;
                            break;
                        }
                    case 1U:
                        {
                            float _S1578 = refractPDF(_S1560, dot_0(throughput_8, throughput_10), (F32_abs((_S1368))), _S1562, lobe_terms_1, _S1572, _S1573);
                            float3  _S1579 = refractBSDF(throughput_8, _S1559, _S1562, _S1366.material, lobe_terms_1);
                            density_6 = _S1578;
                            chain_throughput_1 = _S1579;
                            break;
                        }
                    case 4U:
                        {
                            float _S1580 = sheenVelvetPDF(_S1560, 0.0f, (F32_abs((_S1368))), _S1562, lobe_terms_1, _S1572, _S1573);
                            float3  _S1581 = sheenVelvetBSDF(throughput_8, _S1559, _S1562, _S1366.material, lobe_terms_1);
                            density_6 = _S1580;
                            chain_throughput_1 = _S1581;
                            break;
                        }
                    case 6U:
                        {
                            float _S1582 = toonPDF(_S1560, dot_0(throughput_8, (&lobe_terms_1)->toon_axis), (F32_abs((_S1368))), _S1562, lobe_terms_1, _S1572, _S1573);
                            float3  _S1583 = toonBSDF(throughput_8, _S1559, _S1562, _S1366.material, lobe_terms_1);
                            density_6 = _S1582;
                            chain_throughput_1 = _S1583;
                            break;
                        }
                    default:
                        {
                            float _S1584 = reflectPDF(_S1560, 0.0f, (F32_abs((_S1368))), _S1562, lobe_terms_1, _S1572, _S1573);
                            float3  _S1585 = reflectBSDF(throughput_8, _S1559, _S1562, _S1366.material, lobe_terms_1);
                            density_6 = _S1584;
                            chain_throughput_1 = _S1585;
                            break;
                        }
                    }
                    bool _S1586 = density_6 > 0.0f;
                    if(_S1586)
                    {
                        SampleBSDF _S1587 = SampleBSDF_x24init_0(throughput_8, chain_throughput_1, surface_12.random_state, _S1567, b_8, density_6);
                        lobe_5 = _S1587;
                    }
                }
            }
            bool _S1588 = b_8 == 0U;
            if(_S1588)
            {
                _S1501 = true;
            }
            else
            {
                _S1501 = b_8 == 4U;
            }
            if(_S1501)
            {
                _S1502 = true;
            }
            else
            {
                _S1502 = b_8 == 6U;
            }
            if(_S1376)
            {
                _S1503 = false;
            }
            else
            {
                bool _S1589 = !_S1502;
                if(_S1589)
                {
                    bool _S1590 = (_S1366.material.roughness) == 0.0f;
                    if(_S1590)
                    {
                        _S1503 = true;
                    }
                    else
                    {
                        bool _S1591 = b_8 == 1U;
                        if(_S1591)
                        {
                            _S1503 = (_S1369.x) == (_S1369.y);
                        }
                        else
                        {
                            _S1503 = false;
                        }
                    }
                }
                else
                {
                    _S1503 = false;
                }
            }
            bool _S1592 = !_S1376;
            if(_S1592)
            {
                _S1504 = b_8 == 1U;
            }
            else
            {
                _S1504 = false;
            }
            if(_S1504)
            {
                straight_0 = (_S1366.material.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_0)
            {
                _S1505 = _S1592;
            }
            else
            {
                _S1505 = false;
            }
            if(_S1505)
            {
                _S1506 = b_8 == 1U;
            }
            else
            {
                _S1506 = false;
            }
            if(_S1506)
            {
                _S1507 = (_S1369.x) == (_S1369.y);
            }
            else
            {
                _S1507 = false;
            }
            BSDFMaterial _S1593 = _S1366.material;
            bool _S1594 = isTranslucent_0(&_S1593);
            if(_S1594)
            {
                _S1508 = _S1588;
            }
            else
            {
                _S1508 = false;
            }
            if(_S1508)
            {
                _S1509 = (dot_0(throughput_8, surface_12.geometry_n)) < 0.0f;
            }
            else
            {
                _S1509 = false;
            }
            if(nee_0)
            {
                _S1510 = !_S1503;
            }
            else
            {
                _S1510 = false;
            }
            if(_S1510)
            {
                _S1511 = !wrong_side_0;
            }
            else
            {
                _S1511 = false;
            }
            if(_S1511)
            {
                float _S1595 = (&lobe_5)->pdf;
                float3  _S1596 = (&ray_2)->origin;
                float3  _S1597 = _slang_select(_S1381, _S1184,_S1367.smooth_n);
                float3  _S1598 = (&ray_2)->origin;
                FKSurface _S1599 = surface_12;
                float3  _S1600 = - _S1367.smooth_n;
                float3  _S1601 = _slang_select(_S1509, _S1600,_S1367.smooth_n);
                NEEVertex _S1602 = NEEVertex_x24init_0(false, _S1595, _S1596, _S1597, _S1598 + make_float3 (_S1599.geometry_offset) * _S1601);
                nee_vertex_0 = _S1602;
            }
            else
            {
                if(_S1376)
                {
                    _S1512 = true;
                }
                else
                {
                    bool _S1603 = b_8 != 1U;
                    if(_S1603)
                    {
                        _S1512 = true;
                    }
                    else
                    {
                        _S1512 = (_S1369.x) != (_S1369.y);
                    }
                }
                if(_S1512)
                {
                    (&nee_vertex_0)->none = true;
                }
            }
            bool _S1604 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1604)
            {
                if(_S1502)
                {
                    _S1512 = true;
                }
                else
                {
                    _S1512 = ((&lobe_5)->pdf * (&prev_0)->cos / ((&hit_4)->distance * (&hit_4)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S1512 = false;
            }
            bool _S1605 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1605)
            {
                if(_S1502)
                {
                    _S1513 = true;
                }
                else
                {
                    _S1513 = (_S1366.material.roughness) >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1513 = false;
            }
            if(_S1409)
            {
                bool _S1606 = !_S1512;
                if(_S1606)
                {
                    return _S1185;
                }
                bool _S1607 = _S1190 != 1U;
                if(_S1607)
                {
                    _S1514 = _S1190 != 2U;
                }
                else
                {
                    _S1514 = false;
                }
                if(_S1514)
                {
                    if(_S1417)
                    {
                        passes_0 = _S1198;
                    }
                    else
                    {
                        passes_0 = false;
                    }
                    if(passes_0)
                    {
                        float _S1608 = (&lobe_5)->pdf;
                        float _S1609 = _slang_select(nee_0, _S1608,0.0f);
                        float _S1610 = escapeWeight_0(_S1609, _S1525);
                        density_6 = _S1610;
                    }
                    else
                    {
                        density_6 = 1.0f;
                    }
                    return Shift_x24init_0(throughput_6 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf)) * r_8->radiance * make_float3 (density_6) / make_float3 (r_8->jac), density_4 * (&lobe_5)->pdf / r_8->jac);
                }
                float3  _S1611 = throughput_6 * make_float3 ((&lobe_5)->pdf);
                float _S1612 = density_4 * (&lobe_5)->pdf;
                throughput_9 = _S1611;
                density_6 = _S1612;
            }
            else
            {
                throughput_9 = throughput_6;
                density_6 = density_4;
            }
            uint _S1613 = (fcptLayers((hit_4)));
            bool _S1614 = _S1613 > 1U;
            if(_S1614)
            {
                _S1514 = (b_8 == 1U) != passes_0;
            }
            else
            {
                _S1514 = false;
            }
            if(viewed_1)
            {
                _S1515 = _S1514;
            }
            else
            {
                _S1515 = false;
            }
            if(_S1515)
            {
                return _S1185;
            }
            if(replay_1)
            {
                _S1516 = b_5 <= _S1202;
            }
            else
            {
                _S1516 = false;
            }
            if(_S1516)
            {
                _S1517 = _S1365;
            }
            else
            {
                _S1517 = false;
            }
            if(_S1517)
            {
                _S1518 = _S1512;
            }
            else
            {
                _S1518 = false;
            }
            if(_S1518)
            {
                _S1519 = true;
            }
            else
            {
                if(viewed_1)
                {
                    _S1519 = !_S1513;
                }
                else
                {
                    _S1519 = false;
                }
            }
            if(_S1519)
            {
                return _S1185;
            }
            if(viewed_1)
            {
                float3  _S1615 = throughput_9 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf));
                float _S1616 = (&lobe_5)->pdf;
                throughput_10 = _S1615;
                sky_pdf_2 = _S1616;
            }
            else
            {
                float3  _S1617 = throughput_9 * max_0((&lobe_5)->throughput, _S1184);
                throughput_10 = _S1617;
                sky_pdf_2 = density_6;
            }
            if(_S1386)
            {
                _S1520 = !_S1400;
            }
            else
            {
                _S1520 = false;
            }
            if(_S1520)
            {
                _S1521 = _S1365;
            }
            else
            {
                _S1521 = false;
            }
            bool _S1618;
            if(_S1521)
            {
                _S1618 = _S1512;
            }
            else
            {
                _S1618 = false;
            }
            if(_S1618)
            {
                chain_0 = here_0;
                uint _S1619 = insertBits_0((&chain_0)->path, b_8, 18U, 3U);
                uint _S1620 = _slang_select(nee_0, 1U,0U);
                uint _S1621 = insertBits_0(_S1619, _S1620, 21U, 1U);
                (&chain_0)->path = _S1621;
                float _S1622 = (&chain_0)->jac * (&lobe_5)->pdf;
                (&chain_0)->jac = _S1622;
                (&chain_0)->dir = throughput_8;
                chain_throughput_1 = throughput_10;
            }
            else
            {
                chain_throughput_1 = chain_throughput_0;
            }
            FKSurface _S1623 = surface_12;
            Vertex _S1624 = Vertex_x24init_0(_S1513, b_8, (&lobe_5)->pdf, (F32_abs((dot_0(surface_12.geometry_n, throughput_8)))), is_inside_6);
            prev_0 = _S1624;
            float _S1625 = (&lobe_5)->pdf;
            bool _S1626 = b_8 == 1U;
            bool _S1627;
            if(_S1626)
            {
                _S1627 = (_S1369.x) == (_S1369.y);
            }
            else
            {
                _S1627 = false;
            }
            float sky_pdf_3 = _slang_select(_S1627, sky_pdf_0,_S1625);
            float _S1628 = _slang_select(_S1376, 0.0f,sky_pdf_3);
            float _S1629 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_5)->pdf))))), (3.14159274101257324f)));
            bool _S1630 = !_S1503;
            float _S1631 = _slang_select(_S1630, _S1629,0.0f);
            float _S1632 = spread_1 + _S1631;
            bool _S1633;
            if(refracted_4)
            {
                _S1633 = !_S1509;
            }
            else
            {
                _S1633 = false;
            }
            bool is_inside_7;
            if(_S1633)
            {
                bool _S1634 = !is_inside_6;
                is_inside_7 = _S1634;
            }
            else
            {
                is_inside_7 = is_inside_6;
            }
            FKSurface _S1635 = surface_12;
            bool _S1636 = boundsVolume_0(&_S1635);
            bool _S1637;
            if(_S1636)
            {
                _S1637 = !_S1514;
            }
            else
            {
                _S1637 = false;
            }
            if(_S1637)
            {
                FKSurface faced_2 = surface_12;
                float3  _S1638 = - _S1623.geometry_n;
                float3  _S1639 = _slang_select(turned_1, _S1638,_S1623.geometry_n);
                (&faced_2)->geometry_n = _S1639;
                FKMedium _S1640 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S1641 = (fcptOutsideMedium((hit_4)));
                FKSurface _S1642 = faced_2;
                FKMedium _S1643 = _S1640;
                FKMedium _S1644 = _S1641;
                MediumSides _S1645 = mediumSides_0(&_S1642, &_S1643, filling_2, (&ray_2)->unit_direction, &_S1644);
                bool _S1646 = ((dot_0(throughput_8, _S1623.geometry_n)) > 0.0f) == ((dot_0(_S1623.geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S1647 = _slang_select(_S1646, _S1645.front.scatter,_S1645.behind.scatter);
                scatter_in_0 = _S1647;
                float3  _S1648 = _slang_select(_S1646, _S1645.front.extinction,_S1645.behind.extinction);
                extinction_in_0 = _S1648;
                float _S1649 = _slang_select(_S1646, _S1645.front.g,_S1645.behind.g);
                g_in_0 = _S1649;
                uint _S1650 = _S1645.fillings.x;
                uint _S1651 = _S1645.fillings.y;
                uint _S1652 = _slang_select(_S1646, _S1651,_S1650);
                bool _S1653 = (fcptVaryingUsed());
                uint _S1654 = _slang_select(_S1653, _S1652,4294967295U);
                filling_2 = _S1654;
            }
            (&ray_2)->unit_direction = throughput_8;
            bool _S1655 = !_S1514;
            if(_S1655)
            {
                FKSurface _S1656 = surface_12;
                float _S1657 = _slang_select(straight_0, 0.0f,_S1656.geometry_offset);
                float3  _S1658 = - _S1367.smooth_n;
                bool _S1659 = is_inside_7 != _S1509;
                float3  _S1660 = _slang_select(_S1659, _S1658,_S1367.smooth_n);
                float3  _S1661 = (&ray_2)->origin + make_float3 (_S1657) * _S1660;
                (&ray_2)->origin = _S1661;
            }
            throughput_9 = throughput_10;
            chain_throughput_0 = chain_throughput_1;
            density_6 = sky_pdf_2;
            passes_0 = _S1514;
            viewed_1 = _S1507;
            sky_pdf_2 = _S1628;
            spread_4 = _S1632;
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
        uint _S1662 = (fcptMaxBounces());
        bool _S1663 = b_5 >= _S1662;
        if(_S1663)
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
                uint _S1664 = (fcptMaxBounces());
                wrong_side_0 = b_5 > _S1664;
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
            return _S1185;
        }
        float density_7;
        if(_S1386)
        {
            if(_S1333)
            {
                float3  _S1665 = throughput_9 * emission_1;
                Reservoir candidate_8 = chain_0;
                uint _S1666 = extractBits_0((&chain_0)->path, 10U, 2U);
                bool _S1667 = _S1666 == 1U;
                if(_S1667)
                {
                    float3  _S1668 = safeDivide(_S1665, chain_throughput_0);
                    (&candidate_8)->radiance = _S1668;
                }
                Reservoir _S1669 = withEnd(candidate_8, 2U, b_5, _S1665);
                offer(sel_7, _S1669, _S1665 * make_float3 (scale_3) / make_float3 (density_6));
            }
            if(_S1333)
            {
                _S1456 = true;
            }
            else
            {
                _S1456 = scatter_2;
            }
            if(_S1456)
            {
                float _S1670 = survivalProbability(throughput_9, density_6);
                density_7 = _S1670;
            }
            else
            {
                density_7 = 1.0f;
            }
            uint _S1671 = stream(_S1214, b_5 + 128U);
            Random _S1672 = pcg(_S1671);
            bool _S1673 = density_7 < (_S1672.value);
            if(_S1673)
            {
                _S1501 = true;
            }
            else
            {
                _S1501 = refracted_4;
            }
            if(_S1501)
            {
                break;
            }
            float _S1674 = density_6 * density_7;
            density_7 = _S1674;
        }
        else
        {
            density_7 = density_6;
        }
        uint _S1675 = layer_0 ^ 1U;
        uint _S1676 = _slang_select(passes_0, _S1675,0U);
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
            uint _S1677 = b_8 + 1U;
            b_5 = _S1677;
            layer_0 = _S1676;
            continue;
        }
        FKRay _S1678 = ray_2;
        float _S1679 = distance_1(reconnection_0, (&ray_2)->origin) * 1.0010000467300415f;
        if(replay_1)
        {
            _S1456 = _S1410;
        }
        else
        {
            _S1456 = false;
        }
        if(_S1456)
        {
            _S1501 = _S1189 == 1U;
        }
        else
        {
            _S1501 = false;
        }
        float _S1680 = _slang_select(_S1501, _S1679,4.294967296e+09f);
        bool _S1681 = !_S1376;
        if(straight_0)
        {
            _S1502 = true;
        }
        else
        {
            _S1502 = _S1376;
        }
        FKHit _S1682;
        if(_S1502)
        {
            _S1682 = hit_4;
        }
        else
        {
            _S1682 = _S1427;
        }
        FKHit _S1683 = (fcptTraverseInstanceBVH((_S1678), (_S1339), (_S1680), (_S1681), (_S1682), (viewed_1)));
        hit_4 = _S1683;
        if(replay_1)
        {
            _S1503 = _S1410;
        }
        else
        {
            _S1503 = false;
        }
        if(_S1503)
        {
            _S1504 = _S1189 == 1U;
        }
        else
        {
            _S1504 = false;
        }
        if(_S1504)
        {
            _S1505 = ((&hit_4)->instance_index) == (_S1203.instance_index);
        }
        else
        {
            _S1505 = false;
        }
        if(_S1505)
        {
            _S1506 = ((&hit_4)->triangle_index) == (_S1203.triangle_index);
        }
        else
        {
            _S1506 = false;
        }
        if(_S1506)
        {
            (&hit_4)->uv = _S1203.uv;
            float _S1684 = distance_1(reconnection_0, (&ray_2)->origin);
            (&hit_4)->distance = _S1684;
        }
        if(replay_1)
        {
            _S1507 = _S1410;
        }
        else
        {
            _S1507 = false;
        }
        if(_S1507)
        {
            _S1508 = _S1189 == 3U;
        }
        else
        {
            _S1508 = false;
        }
        if(_S1508)
        {
            _S1509 = ((&hit_4)->instance_index) != 4294967295U;
        }
        else
        {
            _S1509 = false;
        }
        if(_S1509)
        {
            return _S1185;
        }
        Reservoir _S1685 = chain_0;
        uint _S1686 = filling_2;
        for(;;)
        {
            bool _S1687 = (fcptVaryingUsed());
            if(_S1687)
            {
                _S1510 = _S1686 != 4294967295U;
            }
            else
            {
                _S1510 = false;
            }
            float _S1688;
            if(_S1510)
            {
                float _S1689 = (fcptMajorant((_S1686)));
                _S1688 = _S1689;
            }
            else
            {
                _S1688 = (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f;
            }
            if(replay_1)
            {
                _S1511 = _S1410;
            }
            else
            {
                _S1511 = false;
            }
            if(_S1511)
            {
                _S1512 = _S1189 == 1U;
            }
            else
            {
                _S1512 = false;
            }
            if(_S1512)
            {
                _S1513 = _S1688 > 0.0f;
            }
            else
            {
                _S1513 = false;
            }
            if(_S1513)
            {
                ended_0 = _S1185;
                sky_pdf_1 = sky_pdf_2;
                spread_2 = spread_4;
                width_4 = width_3;
                density_3 = density_7;
                throughput_10 = throughput_9;
                b_8 = b_5;
                _S1514 = true;
                break;
            }
            bool _S1690 = (&prev_0)->rough;
            if(_S1690)
            {
                _S1514 = !(_S1688 > 0.0f);
            }
            else
            {
                _S1514 = false;
            }
            (&prev_0)->rough = _S1514;
            uint _S1691 = b_5 + 320U;
            bool _S1692 = b_5 == 4294967295U;
            uint _S1693 = _slang_select(_S1692, 384U,_S1691);
            uint _S1694 = stream(_S1214, _S1693);
            uint tracking_1 = _S1694;
            weight_1 = throughput_3;
            glowed_0 = _S1184;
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
                    _S1183 = int(2);
                    break;
                }
                uint _S1695 = b_8 + 320U;
                bool _S1696 = b_8 == 4294967295U;
                uint _S1697 = _slang_select(_S1696, 384U,_S1695);
                uint _S1698 = stream(_S1214, _S1697);
                Random _S1699 = pcg(_S1698);
                float _S1700 = - (F32_log((1.0f - _S1699.value))) / _S1688;
                if(_S1510)
                {
                    float3  _S1701 = (&ray_2)->origin;
                    float3  _S1702 = (&ray_2)->unit_direction;
                    float _S1703 = (&hit_4)->distance;
                    uint _S1704 = _slang_select(_S1696, 0U,b_8);
                    uint _S1705 = (&prev_0)->lobe;
                    uint _S1706 = _slang_select(_S1696, 3U,_S1705);
                    float _S1707 = (fcptTrackMedium((_S1686), (_S1701), (_S1702), (_S1703), (&tracking_1), (&weight_1), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1704), (_S1706), (_S1696)));
                    spread_3 = _S1707;
                }
                else
                {
                    spread_3 = _S1700;
                }
                bool _S1708 = !(spread_3 < ((&hit_4)->distance));
                if(_S1708)
                {
                    _S1183 = int(2);
                    break;
                }
                if(_S1510)
                {
                    _S1515 = _S1386;
                }
                else
                {
                    _S1515 = false;
                }
                if(_S1515)
                {
                    uint _S1709 = b_8 + 1U;
                    uint _S1710 = (fcptMaxBounces());
                    _S1516 = _S1709 <= _S1710;
                }
                else
                {
                    _S1516 = false;
                }
                if(_S1516)
                {
                    float3  _S1711 = throughput_10 * glowed_0 / make_float3 (density_3);
                    float3  _S1712 = sel_7->glow + _S1711;
                    sel_7->glow = _S1712;
                }
                else
                {
                }
                glowed_0 = _S1184;
                uint b_9 = b_8 + 1U;
                uint _S1713 = (fcptMaxBounces());
                bool _S1714 = b_9 > _S1713;
                if(_S1714)
                {
                    _S1183 = int(1);
                    ended_0 = _S1185;
                    spread_3 = spread_2;
                    width_5 = width_4;
                    throughput_8 = throughput_10;
                    b_6 = b_9;
                    break;
                }
                float3  _S1715 = (&ray_2)->origin + make_float3 (spread_3) * (&ray_2)->unit_direction;
                (&ray_2)->origin = _S1715;
                float3  _S1716 = flightWeight_0(scatter_in_0, extinction_in_0, _S1688, spread_3, true);
                float3  _S1717 = weight_1;
                float3  _S1718 = _slang_select(_S1510, _S1717,_S1716);
                float3  throughput_11 = throughput_10 * _S1718;
                uint _S1719 = stream(_S1214, b_9 + 320U);
                tracking_1 = _S1719;
                weight_1 = throughput_3;
                float width_7 = width_4 + spread_2 * spread_3;
                float _S1720 = spread_2 + 3.14159274101257324f;
                if(_S1386)
                {
                    _S1517 = true;
                }
                else
                {
                    bool _S1721 = b_9 == _S1202;
                    if(_S1721)
                    {
                        _S1517 = !_S1510;
                    }
                    else
                    {
                        _S1517 = false;
                    }
                }
                TreeSample light_4;
                if(_S1517)
                {
                    float3  _S1722 = (&ray_2)->origin;
                    float3  _S1723 = (&ray_2)->unit_direction;
                    float3  _S1724 = (&ray_2)->unit_direction;
                    uint _S1725 = stream(_S1214, b_9 + 64U);
                    float3  _S1726 = extinction_in_0;
                    float3  _S1727 = extinction_in_0;
                    uint2  _S1728 = make_uint2 (_S1686);
                    float3  _S1729 = (&ray_2)->unit_direction;
                    uint _S1730 = arrivalLobe_0(b_9, (&prev_0)->lobe);
                    FKHit _S1731 = _S1427;
                    ShadowContext _S1732 = ShadowContext_x24init_0(_S1726, _S1727, _S1728, _S1729, b_9, _S1730, false, spread_3, width_7, &_S1731, false);
                    ShadowContext _S1733 = _S1732;
                    TreeSample _S1734 = sampleLightTree_0(_S1722, _S1723, _S1724, 0.0f, true, _S1725, &_S1733);
                    light_4 = _S1734;
                }
                else
                {
                    light_4 = _S1424;
                }
                float _S1735 = phaseHG_0(g_in_0, dot_0((&ray_2)->unit_direction, light_4.dir));
                uint _S1736 = (fcptMaxBounces());
                bool _S1737 = b_9 < _S1736;
                if(_S1737)
                {
                    _S1518 = (light_4.density) > 0.0f;
                }
                else
                {
                    _S1518 = false;
                }
                float _S1738 = _slang_select(_S1518, _S1735,0.0f);
                float3  _S1739 = throughput_11 * light_4.radiance;
                float _S1740 = powerHeuristic(light_4.density, _S1738);
                float3  _S1741 = _S1739 * make_float3 (_S1735 * _S1740);
                float3  _S1742 = _slang_select(_S1517, _S1741,_S1184);
                if(replay_1)
                {
                    _S1519 = b_9 == _S1202;
                }
                else
                {
                    _S1519 = false;
                }
                if(_S1519)
                {
                    bool _S1743 = _S1189 == 2U;
                    if(_S1743)
                    {
                        float _S1744 = rgb_to_greyscale(_S1742);
                        _S1520 = _S1744 > 0.0f;
                    }
                    else
                    {
                        _S1520 = false;
                    }
                    if(_S1520)
                    {
                        Shift _S1745 = Shift_x24init_0(_S1742, 1.0f);
                        _S1183 = int(1);
                        ended_0 = _S1745;
                        spread_3 = _S1720;
                        width_5 = width_7;
                        throughput_8 = throughput_11;
                        b_6 = b_9;
                        break;
                    }
                    _S1183 = int(1);
                    ended_0 = _S1185;
                    spread_3 = _S1720;
                    width_5 = width_7;
                    throughput_8 = throughput_11;
                    b_6 = b_9;
                    break;
                }
                if(replay_1)
                {
                    uint _S1746 = (fcptMaxBounces());
                    _S1520 = b_9 >= _S1746;
                }
                else
                {
                    _S1520 = false;
                }
                if(_S1520)
                {
                    _S1183 = int(1);
                    ended_0 = _S1185;
                    spread_3 = _S1720;
                    width_5 = width_7;
                    throughput_8 = throughput_11;
                    b_6 = b_9;
                    break;
                }
                if(_S1386)
                {
                    Reservoir candidate_9 = _S1685;
                    uint _S1747 = extractBits_0(_S1685.path, 10U, 2U);
                    bool _S1748 = _S1747 == 1U;
                    if(_S1748)
                    {
                        float3  _S1749 = safeDivide(_S1742, chain_throughput_0);
                        (&candidate_9)->radiance = _S1749;
                    }
                    else
                    {
                        uint _S1750 = insertBits_0(0U, b_9 + 1U, 5U, 5U);
                        uint _S1751 = insertBits_0(_S1750, 2U, 10U, 2U);
                        (&candidate_9)->path = _S1751;
                    }
                    Reservoir _S1752 = withEnd(candidate_9, 0U, b_9, _S1742);
                    offer(sel_7, _S1752, _S1742 * make_float3 (scale_3) / make_float3 (density_3));
                    float _S1753 = survivalProbability(throughput_11, density_3);
                    uint _S1754 = stream(_S1214, b_9 + 128U);
                    Random _S1755 = pcg(_S1754);
                    bool _S1756 = _S1753 < (_S1755.value);
                    if(_S1756)
                    {
                        _S1521 = true;
                    }
                    else
                    {
                        uint _S1757 = (fcptMaxBounces());
                        _S1521 = b_9 >= _S1757;
                    }
                    if(_S1521)
                    {
                        _S1183 = int(1);
                        ended_0 = _S1185;
                        spread_3 = _S1720;
                        width_5 = width_7;
                        throughput_8 = throughput_11;
                        b_6 = b_9;
                        break;
                    }
                    float _S1758 = density_3 * _S1753;
                    density_3 = _S1758;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S1759 = stream(_S1214, b_9);
                float3  _S1760 = samplePhase_0(g_in_0, (&ray_2)->unit_direction, _S1759, &phase_pdf_1);
                (&ray_2)->unit_direction = _S1760;
                NEEVertex _S1761 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_2)->origin, _S1184, (&ray_2)->origin);
                nee_vertex_0 = _S1761;
                Vertex _S1762 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_5);
                prev_0 = _S1762;
                float _S1763 = (&prev_0)->pdf;
                FKRay _S1764 = ray_2;
                FKHit _S1765 = (fcptTraverseInstanceBVH((_S1764), (true), (4.294967296e+09f), (false), (_S1427), (false)));
                hit_4 = _S1765;
                b_8 = b_9;
                throughput_10 = throughput_11;
                spread_2 = _S1720;
                width_4 = width_7;
                sky_pdf_1 = _S1763;
            }
            if(_S1183 != int(2))
            {
                spread_2 = spread_3;
                width_4 = width_5;
                throughput_10 = throughput_8;
                b_8 = b_6;
                _S1514 = true;
                break;
            }
            ended_0 = _S1185;
            _S1514 = false;
            break;
        }
        if(_S1514)
        {
            return ended_0;
        }
        if(viewed_1)
        {
            _S1515 = b_8 == b_5;
        }
        else
        {
            _S1515 = false;
        }
        bool _S1766 = ((&hit_4)->instance_index) == 4294967295U;
        if(_S1766)
        {
            bool _S1767 = !(&nee_vertex_0)->none;
            float _S1768 = _slang_select(_S1767, sky_pdf_1,0.0f);
            float _S1769 = escapeWeight_0(_S1768, (&ray_2)->unit_direction);
            float3  _S1770 = environment_0((&ray_2)->unit_direction, b_8, (&prev_0)->lobe);
            float3  _S1771 = throughput_10 * _S1770;
            if(replay_1)
            {
                bool _S1772 = b_8 == _S1202;
                if(_S1772)
                {
                    passes_0 = _S1189 == 3U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    return Shift_x24init_0(_S1771 * make_float3 (_S1769) / make_float3 (r_8->jac), density_3 / r_8->jac);
                }
                if(_S1201)
                {
                    passes_0 = _S1198;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = b_8 == _S1187;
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
                    return Shift_x24init_0(_S1771 * make_float3 (_S1769), 1.0f);
                }
                return _S1185;
            }
            Reservoir candidate_10 = chain_0;
            uint _S1773 = extractBits_0((&chain_0)->path, 10U, 2U);
            bool _S1774 = _S1773 == 1U;
            if(_S1774)
            {
                uint _S1775 = extractBits_0((&chain_0)->path, 5U, 5U);
                bool _S1776 = _S1775 == b_8;
                float _S1777 = _slang_select(_S1776, 1.0f,_S1769);
                float3  _S1778 = safeDivide(_S1771 * make_float3 (_S1777), chain_throughput_0);
                (&candidate_10)->radiance = _S1778;
            }
            else
            {
                bool _S1779 = (&prev_0)->rough;
                if(_S1779)
                {
                    uint _S1780 = insertBits_0(0U, b_8 + 1U, 5U, 5U);
                    uint _S1781 = insertBits_0(_S1780, 3U, 10U, 2U);
                    uint _S1782 = insertBits_0(_S1781, (&prev_0)->lobe, 15U, 3U);
                    bool _S1783 = (&prev_0)->inside;
                    uint _S1784 = _slang_select(_S1783, 1U,0U);
                    uint _S1785 = insertBits_0(_S1782, _S1784, 22U, 1U);
                    (&candidate_10)->path = _S1785;
                    (&candidate_10)->jac = (&prev_0)->pdf;
                    (&candidate_10)->dir = (&ray_2)->unit_direction;
                }
            }
            float3  _S1786 = _S1771 * make_float3 (_S1769);
            Reservoir _S1787 = withEnd(candidate_10, 3U, b_8, _S1786);
            offer(sel_7, _S1787, _S1786 * make_float3 (scale_3) / make_float3 (density_3));
            break;
        }
        float3  _S1788 = (&ray_2)->origin + make_float3 ((&hit_4)->distance) * (&ray_2)->unit_direction;
        (&ray_2)->origin = _S1788;
        bool _S1789 = (fcptVaryingUsed());
        if(_S1789)
        {
            _S1516 = filling_2 != 4294967295U;
        }
        else
        {
            _S1516 = false;
        }
        if(_S1516)
        {
            if(_S1386)
            {
                float3  _S1790 = throughput_10 * glowed_0 / make_float3 (density_3);
                float3  _S1791 = sel_7->glow + _S1790;
                sel_7->glow = _S1791;
            }
            float3  _S1792 = throughput_10 * weight_1;
            throughput_8 = _S1792;
        }
        else
        {
            float3  _S1793 = flightWeight_0(scatter_in_0, extinction_in_0, (scatter_in_0.x + scatter_in_0.y + scatter_in_0.z) / 3.0f, (&hit_4)->distance, false);
            float3  _S1794 = throughput_10 * _S1793;
            throughput_8 = _S1794;
        }
        float _S1795 = width_4 + spread_2 * (&hit_4)->distance;
        viewed_0 = _S1515;
        width_3 = _S1795;
        throughput_2 = throughput_8;
        density_2 = density_3;
        sky_pdf_0 = sky_pdf_1;
        spread_1 = spread_2;
        uint _S1677 = b_8 + 1U;
        b_5 = _S1677;
        layer_0 = _S1676;
    }
    return _S1185;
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
    Random _S1796 = pcg(state_3);
    Random _S1797 = pcg(_S1796.state);
    float _S1798 = 6.28318548202514648f * _S1796.value;
    float _S1799 = (F32_sqrt((-2.0f * clamp_1((F32_log((_S1797.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S1797.state, _S1799 * (F32_cos((_S1798))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_4, float3  value_2)
{
    RandomSphere _S1800;
    (&_S1800)->state = state_4;
    (&_S1800)->value = value_2;
    return _S1800;
}

__device__ RandomSphere random_sphere(uint state_5)
{
    Random _S1801 = normal_distribution(state_5);
    Random _S1802 = normal_distribution(_S1801.state);
    Random _S1803 = normal_distribution(_S1802.state);
    float3  _S1804 = make_float3 (_S1801.value, _S1802.value, _S1803.value);
    float3  _S1805 = ((((_S1804)) * make_float3(rnorm3df(((_S1804)).x, ((_S1804)).y, ((_S1804)).z))));
    return RandomSphere_x24init_0(_S1803.state, _S1805);
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_13)
{
    float3  _S1806 = p1_0 - p0_0;
    float3  _S1807 = p2_0 - p0_0;
    float2  _S1808 = uv1_0 - uv0_0;
    float2  _S1809 = uv2_0 - uv0_0;
    float _S1810 = _S1808.x;
    float _S1811 = _S1809.y;
    float _S1812 = _S1808.y;
    float _S1813 = _S1809.x;
    float _S1814 = _S1810 * _S1811 - _S1812 * _S1813;
    float _S1815 = 1.0f / _S1814;
    float3  t_22 = (_S1806 * make_float3 (_S1811) - _S1807 * make_float3 (_S1812)) * make_float3 (_S1815);
    float3  _S1816 = (_S1807 * make_float3 (_S1810) - _S1806 * make_float3 (_S1813)) * make_float3 (_S1815);
    float3  _S1817 = t_22 - n_13 * make_float3 (dot_0(n_13, t_22));
    float3  _S1818 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_13);
    bool _S1819 = (dot_0(_S1817, _S1817)) > 0.0f;
    float3  _S1820 = _slang_select(_S1819, _S1817,_S1818);
    float3  _S1821 = ((((_S1820)) * make_float3(rnorm3df(((_S1820)).x, ((_S1820)).y, ((_S1820)).z))));
    bool _S1822 = (dot_0(cross_0(n_13, _S1821), _S1816)) > 0.0f;
    float3  t_23;
    if(_S1822)
    {
        float3  _S1823 = negate_0(_S1821);
        t_23 = _S1823;
    }
    else
    {
        t_23 = _S1821;
    }
    float3  _S1824 = cross_0(n_13, t_23);
    return makeMatrix<float, 3, 3> (t_23, _S1824, n_13);
}

__device__ float3  tangentToWorldNormalMap(float3  v_5, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_5, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_4, float3  uvw_0, float3  position_0)
{
    float3  _S1825 = t1_0 - t0_0;
    float3  _S1826 = t2_2 - t0_0;
    float3  _S1827 = t2_2 - t1_0;
    float _S1828 = (F32_min((length_0(_S1825)), ((F32_min((length_0(_S1826)), (length_0(_S1827)))))));
    float3  _S1829 = make_float3 (distance_1(position_0, t0_0), distance_1(position_0, t1_0), distance_1(position_0, t2_2));
    float3  _S1830 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S1831 = dot_0(geometry_n_4, _S1830);
    float3  _S1832 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S1833 = dot_0(geometry_n_4, _S1832);
    float3  _S1834 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S1835 = acos_0(min_1(abs_0(make_float3 (_S1831, _S1833, dot_0(geometry_n_4, _S1834))), make_float3 (1.0f)));
    float3  _S1836 = clamp_2(tan_0(_S1835), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_1(dot_0(_S1829 * _S1836, uvw_0), 0.0f, _S1828 * 0.125f);
}

__device__ float3  straightThrough(BSDFMaterial material_23)
{
    return make_float3 (material_23.transmission * (1.0f - material_23.metallic)) * sqrt_0(material_23.albedo);
}

__device__ float hairRow(float3  in_dir_11, float3  t_24, float3  out_dir_3, uint p_12, float w_2, float alpha_20, uint nt_0)
{
    uint _S1837 = p_12 % 4U;
    float _S1838 = w_2 * HAIR_WIDTHS_0[_S1837];
    float _S1839 = (F32_asin((clamp_1(dot_0(out_dir_3, t_24), -1.0f, 1.0f)))) - (F32_asin((clamp_1(dot_0(in_dir_11, t_24), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S1837] * alpha_20;
    return ((F32_asinh((_S1839 / _S1838))) / (F32_asinh((3.14159274101257324f / _S1838))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_12, float3  t_25, float3  out_dir_4, uint np_0)
{
    float3  _S1840 = worldToTangent(out_dir_4, t_25);
    float3  _S1841 = worldToTangent(in_dir_12, t_25);
    return (F32_frac((((F32_atan2((_S1840.z), (_S1840.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S1841.z), (1.17549435082228751e-38f - _S1841.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_13, float3  t_26, uint p_13, float row_0, float column_0, float w_3, float alpha_21, uint nt_1, uint np_1)
{
    float3  _S1842 = worldToTangent(in_dir_13, t_26);
    uint _S1843 = p_13 % 4U;
    float _S1844 = w_3 * HAIR_WIDTHS_0[_S1843];
    float _S1845 = (F32_asin((clamp_1(dot_0(in_dir_13, t_26), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S1843] * alpha_21 + _S1844 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S1844))))));
    float _S1846 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S1842.z), (1.17549435082228751e-38f - _S1842.x)));
    float _S1847 = (F32_cos((_S1845)));
    float3  _S1848 = tangentToWorld(make_float3 (_S1847 * (F32_cos((_S1846))), (F32_sin((_S1845))), _S1847 * (F32_sin((_S1846)))), t_26);
    return _S1848;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_14, BSDFMaterial material_24, float coverage_1)
{
    float3  _S1849;
    if((material_24.ior) == 1.0f)
    {
        float3  _S1850 = straightThrough(material_24);
        _S1849 = _S1850;
    }
    else
    {
        _S1849 = make_float3 (0.0f);
    }
    return _S1849 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ Shift walk_hook(Domain dom_8, Reservoir r_9, bool replay_2, float scale_4, Selection * sel_8)
{
    Domain _S1851 = dom_8;
    Reservoir _S1852 = r_9;
    Shift _S1853 = walk_0(&_S1851, &_S1852, replay_2, scale_4, sel_8);
    return _S1853;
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
