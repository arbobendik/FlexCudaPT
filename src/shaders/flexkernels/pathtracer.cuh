#pragma once
#define Matrix SlangMatrix
#include "slang-cuda-prelude.h"

__device__ uint hash(uint x_0)
{
    uint _S1 = x_0 * 747796405U + 2891336453U;
    uint _S2 = ((_S1 >> ((_S1 >> 28U) + 4U)) ^ _S1) * 277803737U;
    return (_S2 >> 22U) ^ _S2;
}

static __device__ int2  partner_0(int2  p_0, uint t_0)
{
    FixedArray<int, 3>  sizes_0 = { {
        int(254), int(230), int(210)
    } };
    uint _S3 = (fcptFrame());
    uint _S4 = hash(_S3 * 3U + t_0);
    int2  _S5 = make_int2 (int(1));
    int2  _S6 = make_int2 (int(-1));
    bool2  _S7 = make_bool2 ((_S4 & 1U) != 0U, (_S4 & 2U) != 0U);
    int2  _S8 = _slang_select(_S7, _S6,_S5);
    bool _S9 = (_S4 & 4U) != 0U;
    int2  _S10 = make_int2 (int((_S4 >> 8U) & 255U), int((_S4 >> 16U) & 255U));
    int2  _S11 = int2 {p_0.y, p_0.x};
    int2  _S12 = _slang_select(_S9, _S11,p_0);
    int2  _S13 = _S12 % make_int2 (sizes_0[t_0]);
    int2  _S14 = make_int2 (sizes_0[t_0]) - _S13;
    bool2  _S15 = _S8 < make_int2 (int(0));
    int2  _S16 = _slang_select(_S15, _S14,_S13);
    int2  _S17 = (_S16 + _S10) % make_int2 (sizes_0[t_0]);
    int4  _S18 = (fcptPairing((_S17), (t_0)));
    int2  _S19 = int2 {_S18.x, _S18.y} * _S8;
    int2  _S20 = int2 {_S19.y, _S19.x};
    int2  _S21 = _slang_select(_S9, _S20,_S19);
    return p_0 + _S21;
}

struct Domain
{
    float3  x0;
    float3  x1;
    FKHit hit;
    float width;
    float spread;
    float2  raster;
};

struct ShiftJob
{
    Domain dom;
    Reservoir r;
};

static __device__ bool any_0(bool2  x_1)
{
    bool result_0 = false;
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
            result_0 = true;
        }
        else
        {
            result_0 = (bool((_slang_vector_get_element(x_1, i_0))));
        }
        i_0 = i_0 + int(1);
    }
    return result_0;
}

static __device__ bool all_0(bool2  x_2)
{
    bool result_1 = true;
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
            result_1 = (bool((_slang_vector_get_element(x_2, i_1))));
        }
        else
        {
            result_1 = false;
        }
        i_1 = i_1 + int(1);
    }
    return result_1;
}

static __device__ bool spatialJob_0(int2  p_1, uint t_1, ShiftJob * job_0, bool target_0)
{
    bool _S22 = t_1 > 2U;
    bool _S23;
    if(_S22)
    {
        _S23 = true;
    }
    else
    {
        uint2  _S24 = (fcptRenderSize());
        int2  _S25 = make_int2 ((int)_S24.x, (int)_S24.y);
        _S23 = any_0(p_1 >= _S25);
    }
    if(_S23)
    {
        return false;
    }
    Reservoir _S26 = (fcptLoadReservoirTemporal((p_1)));
    job_0->r = _S26;
    int2  _S27 = partner_0(p_1, t_1);
    bool _S28 = !target_0;
    if(_S28)
    {
        bool _S29 = ((&job_0->r)->w) > 0.0f;
        if(_S29)
        {
            _S23 = all_0(_S27 >= make_int2 (int(0)));
        }
        else
        {
            _S23 = false;
        }
        if(_S23)
        {
            uint2  _S30 = (fcptRenderSize());
            int2  _S31 = make_int2 ((int)_S30.x, (int)_S30.y);
            _S23 = all_0(_S27 < _S31);
        }
        else
        {
            _S23 = false;
        }
        return _S23;
    }
    bool _S32 = ((&job_0->r)->w) > 0.0f;
    if(_S32)
    {
        bool _S33 = (fcptStoredDomainTemporal((_S27), ((&job_0->r)->seed), (&job_0->dom)));
        _S23 = _S33;
    }
    else
    {
        _S23 = false;
    }
    return _S23;
}

static __device__ uint queuedShift_0(uint3  workgroup_id_0, uint local_invocation_index_0)
{
    uint _S34 = workgroup_id_0.y * 65535U + workgroup_id_0.x;
    uint bin_0 = 0U;
    uint group_0 = _S34;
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
        uint _S35 = (fcptQueuedShifts((3U + bin_0)));
        uint _S36 = (_S35 + 63U) / 64U;
        bool _S37 = group_0 < _S36;
        if(_S37)
        {
            uint _S38 = group_0 * 64U + local_invocation_index_0;
            bool _S39 = _S38 < _S35;
            if(_S39)
            {
                uint _S40 = (fcptQueuedShifts((83U + start_0 + _S38)));
                return _S40;
            }
            return 4294967295U;
        }
        uint group_1 = group_0 - _S36;
        uint start_1 = start_0 + _S35;
        uint bin_1 = bin_0 + 1U;
        bin_0 = bin_1;
        group_0 = group_1;
        start_0 = start_1;
    }
    return 4294967295U;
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
    Shift _S41;
    (&_S41)->f = f_0;
    (&_S41)->jac = jac_0;
    return _S41;
}

static __device__ Shift passWalk_0(Domain * dom_0, Reservoir * r_0, bool replay_0, float scale_0, Selection * sel_0)
{
    Shift _S42 = (fcptWalk((*dom_0), (*r_0), (replay_0), (scale_0), (sel_0)));
    return _S42;
}

static __device__ Shift passShift_0(Domain * dom_1, Reservoir * r_1)
{
    Selection _S43 = (Selection{});
    Selection sel_1 = _S43;
    bool _S44 = (r_1->w) <= 0.0f;
    if(_S44)
    {
        return Shift_x24init_0(make_float3 (0.0f), 0.0f);
    }
    Shift _S45 = passWalk_0(dom_1, r_1, true, 0.0f, &sel_1);
    return _S45;
}

static __device__ FKHit Hit_x24init_0(float2  uv_0, uint instance_index_0, uint triangle_index_0, uint is_point_light_0, float distance_0)
{
    FKHit _S46;
    (&_S46)->uv = uv_0;
    (&_S46)->instance_index = instance_index_0;
    (&_S46)->triangle_index = triangle_index_0;
    (&_S46)->is_point_light = is_point_light_0;
    (&_S46)->distance = distance_0;
    return _S46;
}

static __device__ Domain Domain_x24init_0(float3  x0_0, float3  x1_0, FKHit * hit_0, float width_0, float spread_0, float2  raster_0)
{
    Domain _S47;
    (&_S47)->x0 = x0_0;
    (&_S47)->x1 = x1_0;
    (&_S47)->hit = *hit_0;
    (&_S47)->width = width_0;
    (&_S47)->spread = spread_0;
    (&_S47)->raster = raster_0;
    return _S47;
}

static __device__ bool all_1(bool3  x_3)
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
            result_2 = (bool((_slang_vector_get_element(x_3, i_2))));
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
    bool _S48 = all_1((a_0->x0) == (b_0->x0));
    bool _S49;
    if(_S48)
    {
        _S49 = ((&a_0->hit)->instance_index) == ((&b_0->hit)->instance_index);
    }
    else
    {
        _S49 = false;
    }
    if(_S49)
    {
        _S49 = ((&a_0->hit)->triangle_index) == ((&b_0->hit)->triangle_index);
    }
    else
    {
        _S49 = false;
    }
    if(_S49)
    {
        _S49 = all_0(((&a_0->hit)->uv) == ((&b_0->hit)->uv));
    }
    else
    {
        _S49 = false;
    }
    return _S49;
}

static __device__ bool temporalJob_0(int2  p_2, int2  q_0, uint t_2, ShiftJob * job_1, bool target_1)
{
    bool _S50 = t_2 > 1U;
    bool _S51;
    if(_S50)
    {
        _S51 = true;
    }
    else
    {
        uint2  _S52 = (fcptRenderSize());
        int2  _S53 = make_int2 ((int)_S52.x, (int)_S52.y);
        _S51 = any_0(p_2 >= _S53);
    }
    if(_S51)
    {
        _S51 = true;
    }
    else
    {
        bool _S54 = (fcptSceneUnchanged());
        _S51 = _S54;
    }
    if(_S51)
    {
        _S51 = true;
    }
    else
    {
        _S51 = (q_0.x) < int(0);
    }
    if(_S51)
    {
        return false;
    }
    bool _S55 = t_2 == 0U;
    if(_S55)
    {
        Reservoir _S56 = (fcptLoadReservoirPrevious((q_0)));
        job_1->r = _S56;
        bool _S57 = ((&job_1->r)->w) > 0.0f;
        if(_S57)
        {
            bool _S58 = !target_1;
            if(_S58)
            {
                _S51 = true;
            }
            else
            {
                bool _S59 = (fcptStoredDomainInitial((p_2), ((&job_1->r)->seed), (&job_1->dom)));
                _S51 = _S59;
            }
        }
        else
        {
            _S51 = false;
        }
        return _S51;
    }
    Reservoir _S60 = (fcptLoadReservoirInitial((p_2)));
    job_1->r = _S60;
    bool _S61 = !target_1;
    if(_S61)
    {
        bool _S62 = (fcptPreviousScenes());
        _S51 = _S62;
    }
    else
    {
        _S51 = false;
    }
    if(_S51)
    {
        return ((&job_1->r)->w) > 0.0f;
    }
    Domain _S63 = (fcptPreviousDomain((q_0), ((&job_1->r)->seed)));
    job_1->dom = _S63;
    float3  _S64 = make_float3 (0.0f);
    float2  _S65 = make_float2 (0.0f);
    FKHit _S66 = Hit_x24init_0(_S65, 0U, 0U, 0U, 0.0f);
    Domain _S67 = Domain_x24init_0(_S64, _S64, &_S66, 0.0f, 0.0f, _S65);
    Domain own_0 = _S67;
    bool _S68 = ((&job_1->r)->w) > 0.0f;
    if(_S68)
    {
        bool _S69 = (fcptPreviousScenes());
        if(_S69)
        {
            _S51 = true;
        }
        else
        {
            bool _S70 = (fcptStoredDomainInitial((p_2), ((&job_1->r)->seed), (&own_0)));
            if(_S70)
            {
                Domain _S71 = job_1->dom;
                Domain _S72 = own_0;
                bool _S73 = sameDomain_0(&_S71, &_S72);
                _S51 = _S73;
            }
            else
            {
                _S51 = false;
            }
            _S51 = !_S51;
        }
    }
    else
    {
        _S51 = false;
    }
    return _S51;
}

static __device__ float2  pixelOf_0(float3  position_0, bool previous_0)
{
    float2  _S74 = (fcptPixelOf((position_0), (previous_0)));
    return _S74;
}

static __device__ bool previousValid_0(int2  q_1)
{
    bool _S75 = all_0(q_1 >= make_int2 (int(0)));
    bool _S76;
    if(_S75)
    {
        uint2  _S77 = (fcptRenderSize());
        int2  _S78 = make_int2 ((int)_S77.x, (int)_S77.y);
        _S76 = all_0(q_1 < _S78);
    }
    else
    {
        _S76 = false;
    }
    if(_S76)
    {
        uint4  _S79 = (fcptReservoirPrevious((q_1), (0U)));
        _S76 = (U32_asfloat((_S79.w))) > 0.0f;
    }
    else
    {
        _S76 = false;
    }
    return _S76;
}

static __device__ float2  floor_0(float2  x_4)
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
        *_slang_vector_get_element_ptr(&result_3, i_3) = (F32_floor((_slang_vector_get_element(x_4, i_3))));
        i_3 = i_3 + int(1);
    }
    return result_3;
}

static __device__ float dot_0(float3  x_5, float3  y_0)
{
    return x_5.x * y_0.x + x_5.y * y_0.y + x_5.z * y_0.z;
}

static __device__ float length_0(float3  x_6)
{
    return (F32_sqrt((dot_0(x_6, x_6))));
}

static __device__ float distance_1(float3  x_7, float3  y_1)
{
    return length_0(x_7 - y_1);
}

static __device__ int2  temporalNeighbor_0(int2  p_3, Domain * dom_2, uint seed_0)
{
    bool _S80 = previousValid_0(p_3);
    bool _S81;
    if(_S80)
    {
        Domain _S82 = (fcptPreviousDomain((p_3), (seed_0)));
        Domain _S83 = _S82;
        bool _S84 = sameDomain_0(&_S83, dom_2);
        _S81 = _S84;
    }
    else
    {
        _S81 = false;
    }
    if(_S81)
    {
        return p_3;
    }
    uint _S85 = (&dom_2->hit)->instance_index;
    bool _S86 = ((&dom_2->hit)->instance_index) == 4294967295U;
    if(_S86)
    {
        return make_int2 (int(-1));
    }
    float3  _S87 = dom_2->x1;
    float2  _S88 = pixelOf_0(dom_2->x1, true);
    float2  _S89 = floor_0(_S88);
    int2  _S90 = make_int2 ((int)_S89.x, (int)_S89.y);
    bool _S91 = previousValid_0(_S90);
    bool _S92 = !_S91;
    if(_S92)
    {
        return make_int2 (int(-1));
    }
    uint4  _S93 = (fcptReservoirPrevious((_S90), (0U)));
    Domain _S94 = (fcptPreviousDomain((_S90), (_S93.x)));
    bool _S95 = (_S94.hit.instance_index) == _S85;
    if(_S95)
    {
        float _S96 = distance_1(_S94.x1, _S87);
        float _S97 = (&dom_2->hit)->distance * 8.0f;
        uint2  _S98 = (fcptRenderSize());
        _S81 = _S96 <= (_S97 / float(_S98.x));
    }
    else
    {
        _S81 = false;
    }
    if(_S81)
    {
        return _S90;
    }
    int2  _S99 = p_3 + _S90;
    float2  _S100 = make_float2 ((float)_S99.x, (float)_S99.y);
    float2  _S101 = _S100 + make_float2 (1.0f);
    float2  _S102 = pixelOf_0(_S94.x1, false);
    float2  _S103 = floor_0(_S101 - _S102);
    int2  _S104 = make_int2 ((int)_S103.x, (int)_S103.y);
    int2  _S105 = make_int2 (int(-1));
    bool _S106 = previousValid_0(_S104);
    int2  _S107 = _slang_select(_S106, _S104,_S105);
    return _S107;
}

static __device__ Shift temporalShiftAt_0(int2  p_4, int2  q_2, uint t_3)
{
    ShiftJob _S108 = (ShiftJob{});
    ShiftJob job_2 = _S108;
    bool _S109 = temporalJob_0(p_4, q_2, t_3, &job_2, true);
    bool _S110 = !_S109;
    if(_S110)
    {
        return Shift_x24init_0(make_float3 (0.0f), 0.0f);
    }
    Shift _S111;
    if(t_3 == 1U)
    {
        Shift _S112 = (fcptShiftPrevious(((&job_2)->dom), ((&job_2)->r)));
        _S111 = _S112;
    }
    else
    {
        Domain _S113 = (&job_2)->dom;
        Reservoir _S114 = (&job_2)->r;
        Shift _S115 = passShift_0(&_S113, &_S114);
        _S111 = _S115;
    }
    return _S111;
}

static __device__ int2  storedNeighbor_0(int2  p_5)
{
    int2  _S116 = (fcptLoadTemporalNeighbor((p_5)));
    return _S116;
}

static __device__ int2  sampleNeighbor_0(int2  p_6, uint seed_1)
{
    bool _S117 = (fcptSceneUnchanged());
    if(_S117)
    {
        int2  _S118 = make_int2 (int(-1));
        bool _S119 = previousValid_0(p_6);
        int2  _S120 = _slang_select(_S119, p_6,_S118);
        return _S120;
    }
    float3  _S121 = make_float3 (0.0f);
    float2  _S122 = make_float2 (0.0f);
    FKHit _S123 = Hit_x24init_0(_S122, 0U, 0U, 0U, 0.0f);
    Domain _S124 = Domain_x24init_0(_S121, _S121, &_S123, 0.0f, 0.0f, _S122);
    Domain dom_3 = _S124;
    uint2  _S125 = (fcptRenderSize());
    int2  _S126 = make_int2 ((int)_S125.x, (int)_S125.y);
    bool _S127 = any_0(p_6 >= _S126);
    bool _S128;
    if(_S127)
    {
        _S128 = true;
    }
    else
    {
        bool _S129 = (fcptStoredDomainInitial((p_6), (seed_1), (&dom_3)));
        _S128 = !_S129;
    }
    if(_S128)
    {
        return make_int2 (int(-1));
    }
    Domain _S130 = dom_3;
    int2  _S131 = temporalNeighbor_0(p_6, &_S130, seed_1);
    return _S131;
}

static __device__ bool seedDomain_0(int2  p_7, uint seed_2, Domain * dom_4)
{
    bool _S132 = (fcptStoredDomainInitial((p_7), (seed_2), (dom_4)));
    return _S132;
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
    FKRay _S133;
    (&_S133)->origin = origin_0;
    (&_S133)->unit_direction = unit_direction_0;
    return _S133;
}

static __device__ float3  skyRadiance_0(float3  origin_1, float3  smooth_n_0, float3  geometry_n_1, float geometry_offset_0, bool is_inside_1, float3  dir_1, ShadowContext * context_0, uint random_state_0)
{
    bool _S134 = wrongSide_0(is_inside_1, false, dir_1, geometry_n_1);
    bool _S135 = is_inside_1 != _S134;
    float3  _S136 = - smooth_n_0;
    float3  _S137 = _slang_select(_S135, _S136,smooth_n_0);
    FKRay _S138 = Ray_x24init_0(origin_1 + make_float3 (geometry_offset_0) * _S137, dir_1);
    bool _S139 = (dot_0(context_0->side, dir_1)) > 0.0f;
    float3  _S140 = make_float3 (1.0f);
    bool _S141 = (fcptWorldReadsPath());
    bool _S142 = !_S141;
    float3  world_0;
    if(_S142)
    {
        float3  _S143 = (fcptEnvMapSample((dir_1), (0U), (3U)));
        world_0 = _S143;
    }
    else
    {
        world_0 = _S140;
    }
    float3  _S144 = context_0->extinction_behind;
    float3  _S145 = context_0->extinction_front;
    float3  _S146 = _slang_select(_S139, _S145,_S144);
    uint _S147 = context_0->fillings.x;
    uint _S148 = context_0->fillings.y;
    uint _S149 = _slang_select(_S139, _S148,_S147);
    uint _S150 = context_0->depth;
    uint _S151 = context_0->lobe;
    bool _S152 = context_0->surface;
    bool _S153;
    if(_S152)
    {
        _S153 = !context_0->fiber;
    }
    else
    {
        _S153 = false;
    }
    float _S154 = context_0->length;
    float _S155 = context_0->width;
    FKHit _S156 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    float3  _S157 = (fcptShadowTransmittanceIn((_S138), (4.294967296e+09f), (_S146), (_S149), (random_state_0), (_S150), (_S151), (_S153), (_S154), (_S155), (_S156), (_S156)));
    return world_0 * _S157;
}

static __device__ uint searchCDF_0(uint2  start_2, uint2  step_0, uint count_0, float u_0)
{
    uint _S158 = count_0 - 1U;
    uint low_0 = 0U;
    uint high_0 = _S158;
    for(;;)
    {
        if(low_0 < high_0)
        {
        }
        else
        {
            break;
        }
        uint _S159 = (low_0 + high_0) / 2U;
        float4  _S160 = (fcptEnvironmentCdf((start_2 + step_0 * make_uint2 (_S159))));
        bool _S161 = (_S160.x) > u_0;
        if(_S161)
        {
            high_0 = _S159;
        }
        else
        {
            uint _S162 = _S159 + 1U;
            low_0 = _S162;
        }
    }
    return low_0;
}

static __device__ float3  skyFrame_0(float3  dir_2)
{
    float3  _S163 = make_float3 (- dir_2.x, dir_2.z, dir_2.y);
    bool _S164 = ((true));
    float3  _S165 = _slang_select(_S164, _S163,dir_2);
    return _S165;
}

__device__ float shadowLength(float3  shadow_0)
{
    return length_0(shadow_0) * 0.99989998340606689f;
}

static __device__ float3  lightTransmittance_0(float3  origin_2, float3  smooth_n_1, float geometry_offset_1, float3  light_dir_0, ShadowContext * context_1, uint random_state_1, FKHit * light_0)
{
    float3  _S166 = ((((light_dir_0)) * make_float3(rnorm3df(((light_dir_0)).x, ((light_dir_0)).y, ((light_dir_0)).z))));
    bool _S167 = (dot_0(smooth_n_1, _S166)) < 0.0f;
    if(_S167)
    {
        return make_float3 (0.0f);
    }
    float3  _S168 = make_float3 (geometry_offset_1) * smooth_n_1;
    float3  _S169 = origin_2 + _S168;
    FKRay _S170 = Ray_x24init_0(_S169, _S166);
    bool _S171 = (dot_0(context_1->side, light_dir_0 + _S168)) > 0.0f;
    float _S172 = shadowLength(light_dir_0);
    float3  _S173 = context_1->extinction_behind;
    float3  _S174 = context_1->extinction_front;
    float3  _S175 = _slang_select(_S171, _S174,_S173);
    uint _S176 = context_1->fillings.x;
    uint _S177 = context_1->fillings.y;
    uint _S178 = _slang_select(_S171, _S177,_S176);
    uint _S179 = context_1->depth;
    uint _S180 = context_1->lobe;
    bool _S181 = context_1->surface;
    bool _S182;
    if(_S181)
    {
        _S182 = !context_1->fiber;
    }
    else
    {
        _S182 = false;
    }
    float _S183 = context_1->length;
    float _S184 = context_1->width;
    FKHit _S185;
    if(context_1->fiber)
    {
        _S185 = context_1->own;
    }
    else
    {
        _S185 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    }
    float3  _S186 = (fcptShadowTransmittanceIn((_S170), (_S172), (_S175), (_S178), (random_state_1), (_S179), (_S180), (_S182), (_S183), (_S184), (_S185), (*light_0)));
    return _S186;
}

static __device__ float3  cross_0(float3  left_0, float3  right_0)
{
    float _S187 = left_0.y;
    float _S188 = right_0.z;
    float _S189 = left_0.z;
    float _S190 = right_0.y;
    float _S191 = right_0.x;
    float _S192 = left_0.x;
    return make_float3 (_S187 * _S188 - _S189 * _S190, _S189 * _S191 - _S192 * _S188, _S192 * _S190 - _S187 * _S191);
}

__device__ float3  tangentToWorld(float3  v_0, float3  n_0)
{
    float3  a_1 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S193 = (F32_abs((dot_0(n_0, a_1)))) > 0.9999847412109375f;
    float3  a_2;
    if(_S193)
    {
        float3  _S194 = make_float3 (1.0f, 0.0f, 0.0f);
        a_2 = _S194;
    }
    else
    {
        a_2 = a_1;
    }
    float3  _S195 = cross_0(n_0, a_2);
    float3  _S196 = ((((_S195)) * make_float3(rnorm3df(((_S195)).x, ((_S195)).y, ((_S195)).z))));
    float3  _S197 = cross_0(n_0, _S196);
    return make_float3 (v_0.x) * _S196 + make_float3 (v_0.y) * n_0 + make_float3 (v_0.z) * _S197;
}

__device__ Matrix<float, 3, 3>  softDisk(float3  c_0, float r_2, float3  p_8)
{
    float3  _S198 = c_0 - p_8;
    float3  _S199 = ((((_S198)) * make_float3(rnorm3df(((_S198)).x, ((_S198)).y, ((_S198)).z))));
    float3  _S200 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), _S199);
    float3  _S201 = c_0 + make_float3 (r_2) * _S200;
    float3  _S202 = tangentToWorld(make_float3 (0.0f, 0.0f, 1.0f), _S199);
    return makeMatrix<float, 3, 3> (c_0, _S201, c_0 + make_float3 (r_2) * _S202);
}

static __device__ Matrix<float, 3, 3>  lightShape_0(uint4  leaf_0, uint triangle_index_1, uint shape_0, float3  p_9)
{
    bool _S203 = shape_0 == 3U;
    if(_S203)
    {
        FKLight _S204 = (fcptLight((leaf_0.y)));
        Matrix<float, 3, 3>  _S205 = softDisk(_S204.position, _S204.variance, p_9);
        return _S205;
    }
    Matrix<float, 3, 3>  _S206 = (fcptWorldTriangle((leaf_0.y), (triangle_index_1)));
    return _S206;
}

__device__ float sine(float c_1)
{
    return (F32_sqrt(((F32_max((1.0f - c_1 * c_1), (0.0f))))));
}

__device__ float cosSubClamped(float sin_a_0, float cos_a_0, float sin_b_0, float cos_b_0)
{
    float _S207 = cos_a_0 * cos_b_0 + sin_a_0 * sin_b_0;
    bool _S208 = cos_a_0 > cos_b_0;
    float _S209 = _slang_select(_S208, 1.0f,_S207);
    return _S209;
}

__device__ float importance(LightNode node_0, float3  p_10, float3  normal_0)
{
    float3  _S210 = (node_0.low + node_0.high) * make_float3 (0.5f);
    float3  _S211 = node_0.high - node_0.low;
    float3  _S212 = p_10 - _S210;
    float3  _S213 = ((((_S212)) * make_float3(rnorm3df(((_S212)).x, ((_S212)).y, ((_S212)).z))));
    float _S214 = dot_0(_S212, _S212);
    float _S215 = dot_0(_S211, _S211) / 4.0f;
    float _S216 = (F32_abs((dot_0(node_0.w, _S213))));
    float _S217 = sine(node_0.cos_theta_o);
    float _S218 = (F32_sqrt(((F32_max((1.0f - _S215 / _S214), (0.0f))))));
    bool _S219 = _S214 < _S215;
    float _S220 = _slang_select(_S219, -1.0f,_S218);
    float _S221 = sine(_S220);
    float _S222 = sine(_S216);
    float _S223 = cosSubClamped(_S222, _S216, _S217, node_0.cos_theta_o);
    float _S224 = sine(_S216);
    float _S225 = _S224 * node_0.cos_theta_o - _S216 * _S217;
    bool _S226 = _S216 > (node_0.cos_theta_o);
    float _S227 = _slang_select(_S226, 0.0f,_S225);
    float _S228 = cosSubClamped(_S227, _S223, _S221, _S220);
    bool _S229 = _S228 <= 0.0f;
    if(_S229)
    {
        return 0.0f;
    }
    float _S230 = - dot_0(_S213, normal_0);
    float _S231 = node_0.phi * _S228 / (F32_max((_S214), (_S215)));
    float _S232 = sine(_S230);
    float _S233 = cosSubClamped(_S232, _S230, _S221, _S220);
    bool _S234 = (dot_0(normal_0, normal_0)) == 0.0f;
    float _S235 = _slang_select(_S234, 1.0f,_S233);
    return (F32_max((_S231 * _S235), (0.0f)));
}

__device__ __forceinline__ float childShare(LightNode first_0, LightNode second_0, float3  p_11, float3  normal_1, uint child_0)
{
    float _S236 = importance(first_0, p_11, normal_1);
    float _S237 = importance(second_0, p_11, normal_1);
    float2  _S238 = make_float2 (_S236, _S237);
    float _S239 = _slang_vector_get_element(_S238, child_0) / (_S236 + _S237);
    bool _S240 = _slang_vector_get_element(_S238, child_0) > 0.0f;
    float _S241 = _slang_select(_S240, _S239,0.0f);
    return _S241;
}

__device__ float sphereDensity(float3  center_0, float radius_0, float3  p_12)
{
    float3  _S242 = center_0 - p_12;
    float _S243 = radius_0 * radius_0 / dot_0(_S242, _S242);
    bool _S244 = _S243 >= 1.0f;
    if(_S244)
    {
        return 0.07957746833562851f;
    }
    return (1.0f + (F32_sqrt((1.0f - _S243)))) / (6.28318548202514648f * _S243);
}

__device__ float solidAngle(float probability_0, float3  normal_2, float3  toward_0)
{
    float _S245 = dot_0(toward_0, toward_0);
    return 2.0f * probability_0 * _S245 * (F32_sqrt((_S245))) / (F32_abs((dot_0(normal_2, toward_0))));
}

static __device__ float lightPdf_0(float3  origin_3, float3  smooth_n_2, float3  start_3, uint j_0, float3  light_point_0)
{
    bool _S246 = j_0 == 4294967295U;
    if(_S246)
    {
        return 0.0f;
    }
    uint4  _S247 = (fcptLightTrail((j_0)));
    uint2  _S248 = uint2 {_S247.x, _S247.y};
    uint n_1 = 0U;
    uint2  trail_0 = _S248;
    float probability_1 = 1.0f;
    for(;;)
    {
        uint4  _S249 = (fcptLightNode((n_1)));
        if((_S249.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S250 = (fcptLightSecond((n_1)));
        uint _S251 = n_1 + 1U;
        LightNode _S252 = (fcptLightBounds((_S251)));
        LightNode _S253 = (fcptLightBounds((_S250)));
        uint _S254 = trail_0.x;
        uint _S255 = _S254 & 1U;
        float _S256 = childShare(_S252, _S253, origin_3, smooth_n_2, _S255);
        float probability_2 = probability_1 * _S256;
        bool _S257 = _S255 == 1U;
        uint _S258 = _slang_select(_S257, _S250,_S251);
        uint _S259 = trail_0.y;
        uint2  _S260 = make_uint2 ((_S254 >> 1U) | (_S259 << 31U), _S259 >> 1U);
        n_1 = _S258;
        trail_0 = _S260;
        probability_1 = probability_2;
    }
    bool _S261 = (fcptSlotLeaf((n_1), (j_0)));
    bool _S262 = !_S261;
    bool _S263;
    if(_S262)
    {
        _S263 = true;
    }
    else
    {
        LightNode _S264 = (fcptLightBounds((n_1)));
        float _S265 = importance(_S264, origin_3, smooth_n_2);
        _S263 = !(_S265 > 0.0f);
    }
    if(_S263)
    {
        _S263 = true;
    }
    else
    {
        bool _S266 = (dot_0(smooth_n_2, smooth_n_2)) > 0.0f;
        if(_S266)
        {
            _S263 = !((dot_0(smooth_n_2, light_point_0 - origin_3)) > 0.0f);
        }
        else
        {
            _S263 = false;
        }
    }
    if(_S263)
    {
        return 0.0f;
    }
    uint4  _S267 = (fcptLightNode((n_1)));
    bool _S268 = (fcptLampsUsed());
    if(_S268)
    {
        _S263 = (_S267.x) == 2U;
    }
    else
    {
        _S263 = false;
    }
    uint _S269 = _S267.w;
    bool _S270 = (fcptLampsUsed());
    uint _S271 = _slang_select(_S270, _S269,0U);
    bool _S272;
    if(_S263)
    {
        _S272 = _S271 == 0U;
    }
    else
    {
        _S272 = false;
    }
    if(_S272)
    {
        FKLight _S273 = (fcptLight((_S267.y)));
        float _S274 = sphereDensity(_S273.position, _S273.variance, start_3);
        return probability_1 * _S274;
    }
    bool _S275 = !_S263;
    uint triangle_index_2;
    if(_S275)
    {
        uint _S276 = (fcptTriangleOffset((_S267.y)));
        uint _S277 = _S276 + _S267.z;
        triangle_index_2 = _S277;
    }
    else
    {
        triangle_index_2 = 4294967295U;
    }
    Matrix<float, 3, 3>  _S278 = lightShape_0(_S267, triangle_index_2, _S271, start_3);
    float3  _S279 = cross_0(_S278.rows[int(1)] - _S278.rows[int(0)], _S278.rows[int(2)] - _S278.rows[int(0)]);
    bool _S280 = _S271 == 1U;
    float _S281 = _slang_select(_S280, 8.0f,1.0f);
    bool _S282 = _S271 >= 2U;
    float _S283 = _slang_select(_S282, 6.28318548202514648f,_S281);
    float _S284 = solidAngle(probability_1, _S279 * make_float3 (_S283), light_point_0 - start_3);
    return _S284;
}

static __device__ float3  environment_0(float3  dir_3, uint depth_0, uint lobe_0)
{
    uint2  _S285 = (fcptEnvironmentMapSize());
    bool _S286 = all_0(_S285 > make_uint2 (1U));
    if(_S286)
    {
        float3  _S287 = (fcptEnvMapSample((dir_3), (depth_0), (lobe_0)));
        return _S287;
    }
    float3  _S288 = (fcptAmbient());
    return _S288;
}

static __device__ bool environmentMapped_0()
{
    uint2  _S289 = (fcptEnvironmentCdfSize());
    bool _S290 = !all_0(_S289 > make_uint2 (1U));
    if(_S290)
    {
        return false;
    }
    uint2  _S291 = (fcptEnvironmentMapSize());
    return all_0(_S291 > make_uint2 (1U));
}

static __device__ float clamp_0(float x_8, float minBound_0, float maxBound_0)
{
    return (F32_min(((F32_max((x_8), (minBound_0)))), (maxBound_0)));
}

static __device__ uint2  min_0(uint2  x_9, uint2  y_2)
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
        *_slang_vector_get_element_ptr(&result_4, i_4) = (U32_min((_slang_vector_get_element(x_9, i_4)), (_slang_vector_get_element(y_2, i_4))));
        i_4 = i_4 + int(1);
    }
    return result_4;
}

static __device__ float dot_1(float2  x_10, float2  y_3)
{
    return x_10.x * y_3.x + x_10.y * y_3.y;
}

static __device__ float length_1(float2  x_11)
{
    return (F32_sqrt((dot_1(x_11, x_11))));
}

static __device__ float environmentPdf_0(float3  dir_4)
{
    uint2  _S292 = (fcptEnvironmentCdfSize());
    uint2  _S293 = _S292 - make_uint2 (1U, 0U);
    float3  _S294 = skyFrame_0(dir_4);
    float2  _S295 = make_float2 ((F32_atan2((- _S294.z), (- _S294.x))) / 6.28318548202514648f + 0.5f, (F32_acos((clamp_0(_S294.y, -1.0f, 1.0f)))) / 3.14159274101257324f);
    float2  _S296 = make_float2 ((float)_S293.x, (float)_S293.y);
    float2  _S297 = _S295 * _S296;
    uint2  _S298 = make_uint2 ((uint)_S297.x, (uint)_S297.y);
    uint2  _S299 = min_0(_S298, _S293 - make_uint2 (1U));
    float4  _S300 = (fcptEnvironmentCdf((_S299)));
    float _S301 = _S300.y;
    uint _S302 = _S293.x;
    float4  _S303 = (fcptEnvironmentCdf((make_uint2 (_S302, _S299.y))));
    float _S304 = _S301 * _S303.y;
    return _S304 * float(_S302 * _S293.y) / (19.73921012878417969f * length_1(float2 {_S294.x, _S294.z}));
}

static __device__ float escapeWeight_0(float pdf_0, float3  dir_5)
{
    bool _S305 = pdf_0 <= 0.0f;
    bool _S306;
    if(_S305)
    {
        _S306 = true;
    }
    else
    {
        bool _S307 = environmentMapped_0();
        _S306 = !_S307;
    }
    if(_S306)
    {
        return 1.0f;
    }
    float _S308 = environmentPdf_0(dir_5);
    return pdf_0 / (pdf_0 + _S308);
}

struct SkySample
{
    float3  dir;
    float3  radiance;
    float3  color;
    uint random_state;
};

struct Facets
{
    float3  h;
    float3  coat_h;
};

__device__ uint stream(uint seed_3, uint index_0)
{
    uint _S309 = hash(index_0);
    uint _S310 = hash(seed_3 ^ _S309);
    return _S310;
}

__device__ uint2  noiseOffset(uint k_0, uint size_0)
{
    return ((make_uint2 (k_0 * 3242174889U, k_0 * 2447445414U) >> make_uint2 (16U)) * make_uint2 (size_0)) >> make_uint2 (16U);
}

static __device__ uint noiseTexel_0(uint address_0, uint variable_0)
{
    uint _S311 = address_0 >> 22U;
    uint _S312 = _S311 / 32U;
    uint _S313 = (fkBlueNoiseSize());
    uint _S314 = variable_0 & 2147483647U;
    uint _S315 = stream(_S312, _S314);
    uint2  _S316 = make_uint2 (address_0 & 2047U, (address_0 >> 11U) & 2047U);
    uint2  _S317 = noiseOffset(_S314, _S313);
    uint2  _S318 = _S316 + _S317;
    uint2  _S319 = noiseOffset(4096U + _S312, _S313);
    uint2  _S320 = (_S318 + _S319 + make_uint2 (_S315, _S315 >> 16U)) & make_uint2 (_S313 - 1U);
    uint _S321 = (fkBlueNoise((_S320.x), (_S320.y), ((_S311 + ((_S312 * 2654435769U) >> 27U)) % 32U)));
    return _S321;
}

struct Random
{
    uint state;
    float value;
};

static __device__ Random Random_x24init_0(uint state_0, float value_0)
{
    Random _S322;
    (&_S322)->state = state_0;
    (&_S322)->value = value_0;
    return _S322;
}

__device__ Random pcg(uint state_1)
{
    uint _S323 = hash(state_1);
    float value_1 = float(_S323 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S323, value_1);
}

static __device__ float noiseValue_0(uint rank_0)
{
    return (float(rank_0 & 65535U) + 0.5f) / 6.5536e+04f;
}

__device__ __noinline__ float2  drawPair(uint address_1, uint variable_1)
{
    uint _S324 = noiseTexel_0(address_1, variable_1);
    bool _S325 = _S324 == 4294967295U;
    if(_S325)
    {
        uint _S326 = stream(address_1, variable_1);
        Random _S327 = pcg(_S326);
        Random _S328 = pcg(_S327.state);
        return make_float2 (_S327.value, _S328.value);
    }
    float _S329 = noiseValue_0(_S324);
    float _S330 = noiseValue_0(_S324 >> 16U);
    return make_float2 (_S329, _S330);
}

static __device__ SkySample SkySample_x24init_0(float3  dir_6, float3  radiance_0, float3  color_0, uint random_state_2)
{
    SkySample _S331;
    (&_S331)->dir = dir_6;
    (&_S331)->radiance = radiance_0;
    (&_S331)->color = color_0;
    (&_S331)->random_state = random_state_2;
    return _S331;
}

static __device__ float3  negate_0(float3  x_12)
{
    return - x_12;
}

static __device__ float sign_0(float e_0)
{
    bool _S332 = e_0 < 0.0f;
    float _S333 = _slang_select(_S332, -1.0f,0.0f);
    bool _S334 = e_0 > 0.0f;
    float _S335 = _slang_select(_S334, 1.0f,_S333);
    return _S335;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S336;
    (&_S336)->tangent = tangent_0;
    (&_S336)->alphas = alphas_0;
    return _S336;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_0, float3  n_i_0)
{
    float3  _S337;
    float _S338 = material_0.roughness;
    float _S339 = _S338 * _S338;
    bool _S340 = (material_0.anisotropy) == 0.0f;
    bool _S341;
    if(_S340)
    {
        _S341 = true;
    }
    else
    {
        _S341 = !(_S339 > 0.0f);
    }
    if(_S341)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    for(;;)
    {
        float3  _S342 = material_0.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_0.tangent));
        bool _S343 = (dot_0(_S342, _S342)) > 0.0f;
        if(_S343)
        {
            float3  _S344 = ((((_S342)) * make_float3(rnorm3df(((_S342)).x, ((_S342)).y, ((_S342)).z))));
            _S337 = _S344;
            break;
        }
        float3  _S345 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
        float3  _S346 = ((((_S345)) * make_float3(rnorm3df(((_S345)).x, ((_S345)).y, ((_S345)).z))));
        _S337 = _S346;
        break;
    }
    float _S347 = 6.28318548202514648f * material_0.anisotropic_rotation;
    float _S348 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_0.anisotropy))))));
    float _S349 = 1.0f / _S348;
    bool _S350 = (material_0.anisotropy) < 0.0f;
    float _S351 = _slang_select(_S350, _S349,_S348);
    return AnisotropicFrame_x24init_0(_S337 * make_float3 ((F32_cos((_S347)))) + cross_0(n_i_0, _S337) * make_float3 ((F32_sin((_S347)))), make_float2 (_S339 / _S351, _S339 * _S351));
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S352;
    (&_S352)->on = on_0;
    (&_S352)->albedo = albedo_0;
    return _S352;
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
    SheenProfile _S353 = SheenProfile_x24init_0(false, 0.0f);
    float _S354 = rgb_to_greyscale(material_1.sheen);
    bool _S355 = _S354 > 0.0f;
    SheenProfile profile_0;
    if(_S355)
    {
        float _S356 = clamp_0((F32_sqrt(((F32_max((dot_0(n_i_1, v_1)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S357 = (U32_min((uint(_S356)), (22U)));
        float _S358 = (F32_sqrt((0.05000000074505806f)));
        float _S359 = (F32_sqrt((0.00999999977648258f)));
        bool _S360 = (material_1.velvet) > 0.0f;
        float _S361 = _slang_select(_S360, _S359,_S358);
        float _S362 = (clamp_0((F32_sqrt(((F32_max((material_1.sheen_roughness), (0.0f)))))), _S361, 1.0f) - _S361) / (1.0f - _S361) * 23.0f;
        uint _S363 = (U32_min((uint(_S362)), (22U)));
        uint _S364 = _S357 * 24U + _S363;
        float _S365 = _S356 - float(_S357);
        float _S366 = _S362 - float(_S363);
        if(_S360)
        {
            uint _S367 = _S364 + 24U;
            float _S368 = VELVET_ALBEDO_0[_S364] + (VELVET_ALBEDO_0[_S367] - VELVET_ALBEDO_0[_S364]) * _S365;
            uint _S369 = _S364 + 1U;
            float _S370 = VELVET_ALBEDO_0[_S369] + (VELVET_ALBEDO_0[_S367 + 1U] - VELVET_ALBEDO_0[_S369]) * _S365;
            SheenProfile _S371 = SheenProfile_x24init_0(true, _S368 + (_S370 - _S368) * _S366);
            profile_0 = _S371;
        }
        else
        {
            uint _S372 = _S364 + 24U;
            float _S373 = SHEEN_ALBEDO_0[_S364] + (SHEEN_ALBEDO_0[_S372] - SHEEN_ALBEDO_0[_S364]) * _S365;
            uint _S374 = _S364 + 1U;
            float _S375 = SHEEN_ALBEDO_0[_S374] + (SHEEN_ALBEDO_0[_S372 + 1U] - SHEEN_ALBEDO_0[_S374]) * _S365;
            SheenProfile _S376 = SheenProfile_x24init_0(true, (F32_exp((_S373 + (_S375 - _S373) * _S366))));
            profile_0 = _S376;
        }
    }
    else
    {
        profile_0 = _S353;
    }
    return profile_0;
}

struct CoatFrame
{
    float3  normal;
    float alpha;
    float ior;
};

static __device__ CoatFrame CoatFrame_x24init_0(float3  normal_3, float alpha_0, float ior_0)
{
    CoatFrame _S377;
    (&_S377)->normal = normal_3;
    (&_S377)->alpha = alpha_0;
    (&_S377)->ior = ior_0;
    return _S377;
}

__device__ __forceinline__ CoatFrame coatFrame(BSDFMaterial material_2, float3  n_2)
{
    CoatFrame _S378 = CoatFrame_x24init_0(make_float3 (0.0f), 0.0f, 0.0f);
    bool _S379 = (material_2.coat) > 0.0f;
    CoatFrame frame_0;
    if(_S379)
    {
        float3  _S380 = material_2.coat_normal;
        bool _S381 = (dot_0(_S380, _S380)) > 0.0f;
        float3  n_c_0;
        if(_S381)
        {
            float3  _S382 = material_2.coat_normal;
            float3  _S383 = ((((_S382)) * make_float3(rnorm3df(((_S382)).x, ((_S382)).y, ((_S382)).z))));
            n_c_0 = _S383;
        }
        else
        {
            n_c_0 = n_2;
        }
        float _S384 = sign_0(dot_0(n_c_0, n_2));
        float _S385 = material_2.coat_roughness;
        CoatFrame _S386 = CoatFrame_x24init_0(n_c_0 * make_float3 (_S384), _S385 * _S385, (F32_max((material_2.coat_ior), (1.00999999046325684f))));
        frame_0 = _S386;
    }
    else
    {
        frame_0 = _S378;
    }
    return frame_0;
}

static __device__ float3  max_0(float3  x_13, float3  y_4)
{
    float3  result_5;
    int i_5 = int(0);
    for(;;)
    {
        if(i_5 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_5, i_5) = (F32_max((_slang_vector_get_element(x_13, i_5)), (_slang_vector_get_element(y_4, i_5))));
        i_5 = i_5 + int(1);
    }
    return result_5;
}

static __device__ float3  min_1(float3  x_14, float3  y_5)
{
    float3  result_6;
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
        *_slang_vector_get_element_ptr(&result_6, i_6) = (F32_min((_slang_vector_get_element(x_14, i_6)), (_slang_vector_get_element(y_5, i_6))));
        i_6 = i_6 + int(1);
    }
    return result_6;
}

static __device__ float3  clamp_1(float3  x_15, float3  minBound_1, float3  maxBound_1)
{
    return min_1(max_0(x_15, minBound_1), maxBound_1);
}

static __device__ float3  mix_0(float3  e1_0, float3  e2_0, float e3_0)
{
    return e1_0 * make_float3 (1.0f - e3_0) + e2_0 * make_float3 (e3_0);
}

__device__ __forceinline__ float3  coatSeries(CoatFrame coat_frame_0, BSDFMaterial material_3)
{
    float3  _S387 = make_float3 (0.0f);
    bool _S388 = (coat_frame_0.ior) > 0.0f;
    float3  series_0;
    if(_S388)
    {
        float _S389 = coat_frame_0.ior * coat_frame_0.ior;
        float _S390 = _S389 * _S389;
        float _S391 = coat_frame_0.ior - 1.0f;
        float _S392 = coat_frame_0.ior + 1.0f;
        float _S393 = _S389 - 1.0f;
        float _S394 = _S389 + 1.0f;
        float _S395 = _S390 - 1.0f;
        float _S396 = _S394 * _S395;
        float _S397 = 0.5f + _S391 * (3.0f * coat_frame_0.ior + 1.0f) / (6.0f * _S392 * _S392) + _S389 * _S393 * _S393 / (_S394 * _S394 * _S394) * (F32_log((_S391 / _S392))) - 2.0f * _S389 * coat_frame_0.ior * (_S389 + 2.0f * coat_frame_0.ior - 1.0f) / _S396 + 8.0f * _S390 * (_S390 + 1.0f) / (_S396 * _S395) * (F32_log((coat_frame_0.ior)));
        float _S398 = 1.0f - (1.0f - _S397) / _S389;
        float3  _S399 = make_float3 (1.0f) - material_3.albedo;
        float3  _S400 = clamp_1(material_3.albedo + _S399 / make_float3 (21.0f) - (make_float3 (1.0f) - material_3.specular_tint) * (material_3.albedo + _S399 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S387, make_float3 (1.0f));
        float3  _S401 = mix_0(material_3.albedo, _S400, material_3.metallic);
        float3  _S402 = material_3.coat_tint;
        float3  _S403 = _S402 * _S402 * make_float3 (1.0f - _S398) / (make_float3 (1.0f) - _S401 * make_float3 (_S398));
        series_0 = _S403;
    }
    else
    {
        series_0 = _S387;
    }
    return series_0;
}

__device__ __forceinline__ float3  reflectedHalf(float3  in_dir_0, float3  out_dir_0)
{
    float3  _S404 = negate_0(in_dir_0);
    float3  _S405 = _S404 + out_dir_0;
    float3  _S406 = ((((_S405)) * make_float3(rnorm3df(((_S405)).x, ((_S405)).y, ((_S405)).z))));
    return _S406;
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
    float3  coat;
    float p_coat;
    float translucent_share;
};

__device__ float fresnel(float cos_theta_0, float eta_i_0, float eta_o_0)
{
    float _S407 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S408 = eta_i_0 / eta_o_0 * _S407;
    bool _S409 = _S408 < 1.0f;
    float kr_0;
    if(_S409)
    {
        float _S410 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S408 * _S408))))));
        bool _S411 = eta_i_0 == eta_o_0;
        float _S412 = _slang_select(_S411, cos_theta_0,_S410);
        float _S413 = eta_o_0 * cos_theta_0;
        float _S414 = eta_i_0 * _S412;
        float _S415 = (_S413 - _S414) / (_S413 + _S414);
        float _S416 = eta_i_0 * cos_theta_0;
        float _S417 = eta_o_0 * _S412;
        float _S418 = (_S416 - _S417) / (_S416 + _S417);
        float _S419 = (_S415 * _S415 + _S418 * _S418) / 2.0f;
        kr_0 = _S419;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

static __device__ float3  refract_0(float3  i_7, float3  n_3, float eta_0)
{
    float _S420 = dot_0(n_3, i_7);
    float _S421 = 1.0f - eta_0 * eta_0 * (1.0f - _S420 * _S420);
    if(_S421 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_7 - make_float3 (eta_0 * _S420 + (F32_sqrt((_S421)))) * n_3;
}

static __device__ float3  reflect_0(float3  i_8, float3  n_4)
{
    return i_8 - make_float3 (2.0f * dot_0(n_4, i_8)) * n_4;
}

__device__ float3  anisotropicLocal(float3  w_0, float3  t_4, float3  n_5)
{
    return make_float3 (dot_0(w_0, t_4), dot_0(w_0, cross_0(n_5, t_4)), dot_0(w_0, n_5));
}

__device__ float anisotropicG1(float3  w_1, float2  alphas_1)
{
    float _S422 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S422 / (_S422 + length_0(make_float3 (alphas_1.x * w_1.x, alphas_1.y * w_1.y, _S422)));
}

__device__ float smithG1(float alpha_1, float n_dot_x_0)
{
    bool _S423 = !(alpha_1 > 0.0f);
    if(_S423)
    {
        return 1.0f;
    }
    float _S424 = alpha_1 * alpha_1;
    return 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S424 + (1.0f - _S424) * n_dot_x_0 * n_dot_x_0))));
}

__device__ float maskingG1(float3  l_0, float3  n_i_2, float side_0, float alpha_2, AnisotropicFrame frame_1)
{
    bool _S425 = (frame_1.alphas.x) > 0.0f;
    if(_S425)
    {
        float3  _S426 = anisotropicLocal(l_0, frame_1.tangent, n_i_2 * make_float3 (side_0));
        float _S427 = anisotropicG1(_S426, frame_1.alphas);
        return _S427;
    }
    float _S428 = smithG1(alpha_2, (F32_max((side_0 * dot_0(n_i_2, l_0)), (0.0f))));
    return _S428;
}

struct HalfTerms_0
{
    float v_dot_h_0;
    float3  refracted_1;
    float3  F_dielectric_0;
    float G1_l_0;
};

static __device__ HalfTerms_0 HalfTerms_x24init_0(float v_dot_h_1, float3  refracted_2, float3  F_dielectric_1, float G1_l_1)
{
    HalfTerms_0 _S429;
    (&_S429)->v_dot_h_0 = v_dot_h_1;
    (&_S429)->refracted_1 = refracted_2;
    (&_S429)->F_dielectric_0 = F_dielectric_1;
    (&_S429)->G1_l_0 = G1_l_1;
    return _S429;
}

struct CoatLayer_0
{
    float3  coat_0;
    float3  up_0;
    float3  through_0;
};

static __device__ CoatLayer_0 CoatLayer_x24init_0(float3  coat_1, float3  up_1, float3  through_1)
{
    CoatLayer_0 _S430;
    (&_S430)->coat_0 = coat_1;
    (&_S430)->up_0 = up_1;
    (&_S430)->through_0 = through_1;
    return _S430;
}

__device__ __forceinline__ float coatFresnel(float3  in_dir_1, float3  v_2, float3  coat_h_0, CoatFrame coat_frame_1, float eta_i_1, bool behind_0)
{
    float _S431 = dot_0(coat_frame_1.normal, reflect_0(in_dir_1, coat_h_0));
    float _S432 = (F32_abs((dot_0(v_2, coat_h_0))));
    float _S433 = eta_i_1 / coat_frame_1.ior * (F32_sqrt(((F32_max((1.0f - _S432 * _S432), (0.0f))))));
    float _S434 = (F32_sqrt(((F32_max((1.0f - _S433 * _S433), (0.0f))))));
    float _S435 = _slang_select(behind_0, _S434,_S432);
    float _S436 = _slang_select(behind_0, coat_frame_1.ior,1.0f);
    float _S437 = _slang_select(behind_0, 1.0f,coat_frame_1.ior);
    float _S438 = fresnel(_S435, _S436, _S437);
    float _S439 = smithG1(coat_frame_1.alpha, _S431);
    float _S440 = _S438 * _S439;
    bool _S441 = _S431 > 0.0f;
    float _S442 = _slang_select(_S441, _S440,0.0f);
    return _S442;
}

static __device__ Weights Weights_x24init_0(float v_dot_h_2, float3  refracted_3, float3  F_0, float reflect_weight_0, float3  diffuse_weight_0, float3  refract_weight_0, float p_diffuse_0, float p_reflect_0, float p_refract_0, float p_sheen_velvet_0, float p_toon_0, float3  sheen_0, float3  toon_0, float3  coat_2, float p_coat_0, float translucent_share_0)
{
    Weights _S443;
    (&_S443)->v_dot_h = v_dot_h_2;
    (&_S443)->refracted = refracted_3;
    (&_S443)->F = F_0;
    (&_S443)->reflect_weight = reflect_weight_0;
    (&_S443)->diffuse_weight = diffuse_weight_0;
    (&_S443)->refract_weight = refract_weight_0;
    (&_S443)->p_diffuse = p_diffuse_0;
    (&_S443)->p_reflect = p_reflect_0;
    (&_S443)->p_refract = p_refract_0;
    (&_S443)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S443)->p_toon = p_toon_0;
    (&_S443)->sheen = sheen_0;
    (&_S443)->toon = toon_0;
    (&_S443)->coat = coat_2;
    (&_S443)->p_coat = p_coat_0;
    (&_S443)->translucent_share = translucent_share_0;
    return _S443;
}

static __device__ bool any_1(bool3  x_16)
{
    bool result_7 = false;
    int i_9 = int(0);
    for(;;)
    {
        if(i_9 < int(3))
        {
        }
        else
        {
            break;
        }
        if(result_7)
        {
            result_7 = true;
        }
        else
        {
            result_7 = (bool((_slang_vector_get_element(x_16, i_9))));
        }
        i_9 = i_9 + int(1);
    }
    return result_7;
}

__device__ float translucentShare(BSDFMaterial material_4)
{
    float _S444 = rgb_to_greyscale(material_4.translucent);
    float _S445 = rgb_to_greyscale(material_4.albedo);
    float _S446 = _S444 / (_S445 + _S444);
    bool _S447 = _S444 > 0.0f;
    float _S448 = _slang_select(_S447, _S446,0.0f);
    return _S448;
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_2, float3  v_3, float3  n_i_3, float3  h_0, float3  coat_h_1, float3  ggx_n_0, float3  coat_n_0, AnisotropicFrame frame_2, SheenProfile sheen_profile_0, CoatFrame coat_frame_2, float3  coat_series_0, BSDFMaterial material_5, float eta_i_2, float eta_o_1)
{
    float _S449 = (F32_min(((F32_sqrt((material_5.specular_level))) * (F32_abs((eta_i_2 - eta_o_1))) / (eta_i_2 + eta_o_1)), (0.9999847412109375f)));
    float _S450 = _S449 * _S449;
    float _S451 = (1.0f + _S449) / (1.0f - _S449);
    float3  _S452 = make_float3 (1.0f);
    float3  _S453 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  scale_1;
    if(sheen_profile_0.on)
    {
        float _S454 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S455 = make_float3 (1.0f) - material_5.sheen * make_float3 (_S454);
        float _S456 = rgb_to_greyscale(material_5.sheen);
        float _S457 = _S456 * _S454;
        float3  _S458 = material_5.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S457;
        sheen_1 = _S458;
        scale_1 = _S455;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S453;
        scale_1 = _S452;
    }
    float _S459 = (F32_abs((material_5.toon.x)));
    bool _S460 = _S459 > 0.0f;
    float toon_component_0;
    float3  toon_1;
    if(_S460)
    {
        float _S461 = (F32_min((_S459), (1.0f)));
        float3  scale_2 = scale_1 * make_float3 (1.0f - _S461);
        float _S462 = rgb_to_greyscale(material_5.albedo);
        float _S463 = _S461 * _S462;
        float3  _S464 = make_float3 (_S461) * material_5.albedo;
        toon_component_0 = _S463;
        toon_1 = _S464;
        scale_1 = scale_2;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S453;
    }
    bool _S465 = (material_5.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S465)
    {
        float _S466 = frame_2.alphas.x;
        float _S467 = (F32_sqrt(((F32_min((_S466), (frame_2.alphas.y))))));
        bool _S468 = _S466 > 0.0f;
        float _S469 = _slang_select(_S468, _S467,material_5.roughness);
        float _S470 = _S469 * _S469;
        float _S471 = (F32_pow((_S470), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S470) / (1.0f + 1.28094995021820068f * _S470);
        bool _S472 = _S470 > 0.0f;
        float _S473 = _slang_select(_S472, _S471,0.0f);
        float _S474 = clamp_0(dot_0(n_i_3, v_3), 0.0f, 1.0f);
        float _S475 = _S470 * _S469;
        float _S476 = (F32_min((1.00064504146575928f - _S469 * (0.00375499995425344f + _S474 * (-0.04133399948477745f + _S474 * (-0.90938502550125122f + _S474 * 0.35275399684906006f))) - _S470 * (0.27602800726890564f + _S474 * (1.27023398876190186f + _S474 * 0.04740000143647194f)) - _S475 * (0.31452900171279907f - _S474 * 0.34830701351165771f) + _S475 * _S469 * 0.27229699492454529f), (1.0f)));
        float3  _S477 = make_float3 (1.0f) - material_5.albedo;
        float3  _S478 = clamp_1(material_5.albedo + _S477 / make_float3 (21.0f) - (make_float3 (1.0f) - material_5.specular_tint) * (material_5.albedo + _S477 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S453, _S452);
        float3  _S479 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - _S478 * make_float3 (_S473)), make_float3 (1.0f / (F32_max((_S476), (0.0000152587890625f)))));
        rebounce_0 = _S479;
    }
    else
    {
        rebounce_0 = _S452;
    }
    float _S480 = dot_0(h_0, v_3);
    float _S481 = (F32_abs((_S480)));
    bool _S482 = eta_i_2 > eta_o_1;
    float _S483 = _slang_select(_S482, _S451,1.0f);
    float _S484 = _slang_select(_S482, 1.0f,_S451);
    float _S485 = fresnel(_S481, _S483, _S484);
    float _S486 = eta_i_2 * eta_i_2;
    float _S487 = eta_o_1 * eta_o_1;
    bool _S488 = (_S486 * (1.0f - _S480 * _S480)) >= _S487;
    float3  _S489 = material_5.specular_tint * make_float3 (_S450);
    float3  _S490 = make_float3 (1.0f) - _S489;
    float _S491 = 1.0f - _S450;
    float3  _S492 = _S489 + _S490 * make_float3 (_S485 - _S450) / make_float3 (_S491);
    float3  _S493 = _slang_select(_S488, _S452,_S492);
    bool _S494 = (material_5.transmission) > 0.0f;
    bool _S495;
    if(_S494)
    {
        _S495 = !_S488;
    }
    else
    {
        _S495 = false;
    }
    float3  refracted_4;
    if(_S495)
    {
        float _S496 = eta_i_2 / eta_o_1;
        float3  _S497 = refract_0(in_dir_2, h_0, _S496);
        float3  _S498 = ((((_S497)) * make_float3(rnorm3df(((_S497)).x, ((_S497)).y, ((_S497)).z))));
        refracted_4 = _S498;
    }
    else
    {
        refracted_4 = _S453;
    }
    float _S499 = 1.0f - material_5.metallic;
    float _S500 = (1.0f - material_5.transmission) * _S499;
    bool _S501 = _S500 > 0.0f;
    float G1_l_2;
    if(_S501)
    {
        float _S502 = material_5.roughness;
        float _S503 = maskingG1(reflect_0(in_dir_2, h_0), n_i_3, 1.0f, _S502 * _S502, frame_2);
        G1_l_2 = _S503;
    }
    else
    {
        G1_l_2 = 0.0f;
    }
    HalfTerms_0 _S504 = HalfTerms_x24init_0(_S480, refracted_4, _S493, G1_l_2);
    CoatLayer_0 _S505 = CoatLayer_x24init_0(_S453, _S452, _S452);
    bool _S506 = (dot_0(coat_h_1, coat_h_1)) > 0.0f;
    CoatLayer_0 layer_0;
    if(_S506)
    {
        float _S507 = coatFresnel(in_dir_2, v_3, coat_h_1, coat_frame_2, eta_i_2, _S482);
        float _S508 = material_5.coat * _S507;
        float3  _S509 = material_5.coat_tint;
        float3  _S510 = _S509 * _S509;
        float3  _S511 = _slang_select(_S482, _S510,_S452);
        float3  _S512 = make_float3 (_S508) * _S511;
        float _S513 = 1.0f - _S507;
        bool _S514 = !_S482;
        float3  _S515 = _slang_select(_S514, coat_series_0,_S452);
        float3  _S516 = mix_0(_S452, make_float3 (_S513) * _S515, material_5.coat);
        float3  _S517 = mix_0(_S452, make_float3 (_S513) * material_5.coat_tint, material_5.coat);
        CoatLayer_0 _S518 = CoatLayer_x24init_0(_S512, _S516, _S517);
        layer_0 = _S518;
    }
    else
    {
        layer_0 = _S505;
    }
    float3  _S519 = scale_1 * layer_0.coat_0;
    float _S520 = rgb_to_greyscale(_S519);
    float3  F_metal_0;
    if(_S465)
    {
        float _S521 = (F32_min(((F32_abs((_S504.v_dot_h_0)))), (1.0f)));
        float _S522 = 1.0f - _S521;
        float _S523 = _S522 * _S522;
        float3  _S524 = make_float3 (1.0f) - material_5.albedo;
        float3  _S525 = material_5.albedo + _S524 * make_float3 (0.46266436576843262f);
        float3  _S526 = clamp_1(material_5.albedo + _S524 * make_float3 (_S523) * make_float3 (_S523) * make_float3 (_S522) - (make_float3 (1.0f) - material_5.specular_tint) * _S525 * make_float3 (_S521) * make_float3 (_S523) * make_float3 (_S523) * make_float3 (_S523) * make_float3 (17.65138435363769531f), _S453, _S452);
        F_metal_0 = _S526;
    }
    else
    {
        F_metal_0 = _S453;
    }
    float3  _S527 = mix_0(_S504.F_dielectric_0, F_metal_0 * rebounce_0, material_5.metallic);
    CoatLayer_0 _S528 = layer_0;
    float3  F_1 = _S527 * scale_1 * layer_0.up_0;
    float _S529 = rgb_to_greyscale(F_1);
    float3  _S530 = make_float3 (_S500) * (make_float3 (1.0f) - _S504.F_dielectric_0 * make_float3 (_S504.G1_l_0)) * scale_1;
    float3  _S531 = _S530 * _S528.up_0;
    float _S532 = material_5.transmission * _S499;
    float3  _S533 = make_float3 (_S532) * (make_float3 (1.0f) - _S504.F_dielectric_0) * scale_1;
    CoatLayer_0 _S534 = layer_0;
    float3  _S535 = _S533 * layer_0.through_0;
    float _S536 = (F32_max((_S529), (0.0f)));
    float _S537 = rgb_to_greyscale(_S531);
    float _S538 = (F32_max((_S537), (0.0f)));
    float _S539 = rgb_to_greyscale(_S535);
    float _S540 = length_0(_S504.refracted_1);
    float _S541 = sign_0(_S540);
    float _S542 = (F32_max((_S539 * _S541), (0.0f)));
    float _S543 = _S536 + _S538 + _S542 + toon_component_0 + _S520;
    float _S544 = (F32_min((sheen_component_0), (1.0f)));
    bool _S545 = sheen_component_0 > 0.0f;
    if(_S545)
    {
        _S495 = !(_S543 > 0.0f);
    }
    else
    {
        _S495 = false;
    }
    float _S546 = _slang_select(_S495, 1.0f,_S544);
    float _S547 = (1.0f - _S546) / (F32_max((_S543), (0.0000152587890625f)));
    float _S548 = _S538 * _S547;
    float _S549 = _S536 * _S547;
    float _S550 = _S542 * _S547;
    Weights _S551 = Weights_x24init_0(_S504.v_dot_h_0, _S504.refracted_1, F_1, 1.0f, _S531, _S535, _S548, _S549, _S550, _S546, toon_component_0 * _S547, sheen_1, toon_1, _S519, _S520 * _S547, 0.0f);
    bool _S552 = any_1(ggx_n_0 != h_0);
    Weights leaving_0;
    if(_S552)
    {
        float _S553 = dot_0(ggx_n_0, v_3);
        float _S554 = (F32_abs((_S553)));
        float _S555 = _slang_select(_S482, _S451,1.0f);
        float _S556 = _slang_select(_S482, 1.0f,_S451);
        float _S557 = fresnel(_S554, _S555, _S556);
        bool _S558 = (_S486 * (1.0f - _S553 * _S553)) >= _S487;
        float3  _S559 = _S489 + _S490 * make_float3 (_S557 - _S450) / make_float3 (_S491);
        float3  _S560 = _slang_select(_S558, _S452,_S559);
        if(_S494)
        {
            _S495 = !_S558;
        }
        else
        {
            _S495 = false;
        }
        if(_S495)
        {
            float _S561 = eta_i_2 / eta_o_1;
            float3  _S562 = refract_0(in_dir_2, ggx_n_0, _S561);
            float3  _S563 = ((((_S562)) * make_float3(rnorm3df(((_S562)).x, ((_S562)).y, ((_S562)).z))));
            refracted_4 = _S563;
        }
        else
        {
            refracted_4 = _S453;
        }
        if(_S501)
        {
            float _S564 = material_5.roughness;
            float _S565 = maskingG1(reflect_0(in_dir_2, ggx_n_0), n_i_3, 1.0f, _S564 * _S564, frame_2);
            G1_l_2 = _S565;
        }
        else
        {
            G1_l_2 = 0.0f;
        }
        HalfTerms_0 _S566 = HalfTerms_x24init_0(_S553, refracted_4, _S560, G1_l_2);
        float _S567 = rgb_to_greyscale(_S519);
        if(_S465)
        {
            float _S568 = (F32_min(((F32_abs((_S566.v_dot_h_0)))), (1.0f)));
            float _S569 = 1.0f - _S568;
            float _S570 = _S569 * _S569;
            float3  _S571 = make_float3 (1.0f) - material_5.albedo;
            float3  _S572 = material_5.albedo + _S571 * make_float3 (0.46266436576843262f);
            float3  _S573 = clamp_1(material_5.albedo + _S571 * make_float3 (_S570) * make_float3 (_S570) * make_float3 (_S569) - (make_float3 (1.0f) - material_5.specular_tint) * _S572 * make_float3 (_S568) * make_float3 (_S570) * make_float3 (_S570) * make_float3 (_S570) * make_float3 (17.65138435363769531f), _S453, _S452);
            F_metal_0 = _S573;
        }
        else
        {
            F_metal_0 = _S453;
        }
        float3  _S574 = mix_0(_S566.F_dielectric_0, F_metal_0 * rebounce_0, material_5.metallic);
        float3  F_2 = _S574 * scale_1 * _S528.up_0;
        float _S575 = rgb_to_greyscale(F_2);
        float3  _S576 = make_float3 (_S500) * (make_float3 (1.0f) - _S566.F_dielectric_0 * make_float3 (_S566.G1_l_0)) * scale_1 * _S528.up_0;
        float3  _S577 = make_float3 (_S532) * (make_float3 (1.0f) - _S566.F_dielectric_0) * scale_1 * _S534.through_0;
        float _S578 = (F32_max((_S575), (0.0f)));
        float _S579 = rgb_to_greyscale(_S576);
        float _S580 = (F32_max((_S579), (0.0f)));
        float _S581 = rgb_to_greyscale(_S577);
        float _S582 = sign_0(length_0(_S566.refracted_1));
        float _S583 = (F32_max((_S581 * _S582), (0.0f)));
        float _S584 = _S578 + _S580 + _S583 + toon_component_0 + _S567;
        if(_S545)
        {
            _S495 = !(_S584 > 0.0f);
        }
        else
        {
            _S495 = false;
        }
        float _S585 = _slang_select(_S495, 1.0f,_S544);
        float _S586 = (1.0f - _S585) / (F32_max((_S584), (0.0000152587890625f)));
        float _S587 = _S580 * _S586;
        float _S588 = _S578 * _S586;
        float _S589 = _S583 * _S586;
        Weights _S590 = Weights_x24init_0(_S566.v_dot_h_0, _S566.refracted_1, F_2, 1.0f, _S576, _S577, _S587, _S588, _S589, _S585, toon_component_0 * _S586, sheen_1, toon_1, _S519, _S567 * _S586, 0.0f);
        leaving_0 = _S590;
    }
    else
    {
        leaving_0 = _S551;
    }
    bool _S591 = any_1(coat_n_0 != coat_h_1);
    if(_S591)
    {
        _S495 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
    }
    else
    {
        _S495 = false;
    }
    Weights coated_0;
    if(_S495)
    {
        bool _S592 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
        if(_S592)
        {
            float _S593 = coatFresnel(in_dir_2, v_3, coat_n_0, coat_frame_2, eta_i_2, _S482);
            float _S594 = material_5.coat * _S593;
            float3  _S595 = material_5.coat_tint;
            float3  _S596 = _S595 * _S595;
            float3  _S597 = _slang_select(_S482, _S596,_S452);
            float3  _S598 = make_float3 (_S594) * _S597;
            float _S599 = 1.0f - _S593;
            bool _S600 = !_S482;
            float3  _S601 = _slang_select(_S600, coat_series_0,_S452);
            float3  _S602 = mix_0(_S452, make_float3 (_S599) * _S601, material_5.coat);
            float3  _S603 = mix_0(_S452, make_float3 (_S599) * material_5.coat_tint, material_5.coat);
            CoatLayer_0 _S604 = CoatLayer_x24init_0(_S598, _S602, _S603);
            layer_0 = _S604;
        }
        else
        {
            layer_0 = _S505;
        }
        float3  _S605 = scale_1 * layer_0.coat_0;
        float _S606 = rgb_to_greyscale(_S605);
        if(_S465)
        {
            float _S607 = (F32_min(((F32_abs((_S504.v_dot_h_0)))), (1.0f)));
            float _S608 = 1.0f - _S607;
            float _S609 = _S608 * _S608;
            float3  _S610 = make_float3 (1.0f) - material_5.albedo;
            float3  _S611 = material_5.albedo + _S610 * make_float3 (0.46266436576843262f);
            float3  _S612 = clamp_1(material_5.albedo + _S610 * make_float3 (_S609) * make_float3 (_S609) * make_float3 (_S608) - (make_float3 (1.0f) - material_5.specular_tint) * _S611 * make_float3 (_S607) * make_float3 (_S609) * make_float3 (_S609) * make_float3 (_S609) * make_float3 (17.65138435363769531f), _S453, _S452);
            F_metal_0 = _S612;
        }
        else
        {
            F_metal_0 = _S453;
        }
        float3  _S613 = mix_0(_S504.F_dielectric_0, F_metal_0 * rebounce_0, material_5.metallic);
        CoatLayer_0 _S614 = layer_0;
        float3  F_3 = _S613 * scale_1 * layer_0.up_0;
        float _S615 = rgb_to_greyscale(F_3);
        float3  _S616 = _S530 * _S614.up_0;
        float3  _S617 = _S533 * layer_0.through_0;
        float _S618 = (F32_max((_S615), (0.0f)));
        float _S619 = rgb_to_greyscale(_S616);
        float _S620 = (F32_max((_S619), (0.0f)));
        float _S621 = rgb_to_greyscale(_S617);
        float _S622 = sign_0(_S540);
        float _S623 = (F32_max((_S621 * _S622), (0.0f)));
        float _S624 = _S618 + _S620 + _S623 + toon_component_0 + _S606;
        if(_S545)
        {
            _S495 = !(_S624 > 0.0f);
        }
        else
        {
            _S495 = false;
        }
        float _S625 = _slang_select(_S495, 1.0f,_S544);
        float _S626 = (1.0f - _S625) / (F32_max((_S624), (0.0000152587890625f)));
        float _S627 = _S620 * _S626;
        float _S628 = _S618 * _S626;
        float _S629 = _S623 * _S626;
        Weights _S630 = Weights_x24init_0(_S504.v_dot_h_0, _S504.refracted_1, F_3, 1.0f, _S616, _S617, _S627, _S628, _S629, _S625, toon_component_0 * _S626, sheen_1, toon_1, _S605, _S606 * _S626, 0.0f);
        coated_0 = _S630;
    }
    else
    {
        coated_0 = _S551;
    }
    float _S631 = translucentShare(material_5);
    return Weights_x24init_0(leaving_0.v_dot_h, leaving_0.refracted, leaving_0.F, leaving_0.reflect_weight, _S551.diffuse_weight, leaving_0.refract_weight, _S551.p_diffuse, leaving_0.p_reflect, leaving_0.p_refract, _S551.p_sheen_velvet, _S551.p_toon, sheen_1, toon_1, coated_0.coat, coated_0.p_coat, _S631);
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_6, Weights w_2)
{
    float _S632 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S633 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S634 = 1.0f - w_2.translucent_share;
    bool _S635 = n_i_dot_l_0 < 0.0f;
    float _S636 = _slang_select(_S635, w_2.translucent_share,_S634);
    float _S637 = _S633 * _S636;
    bool _S638 = (w_2.translucent_share) > 0.0f;
    float _S639 = _slang_select(_S638, _S637,_S632);
    bool _S640 = n_i_dot_v_0 > 0.0f;
    float _S641 = _slang_select(_S640, _S639,0.0f);
    return _S641;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_1, float3  n_i_4, BSDFMaterial material_7, Weights w_3)
{
    bool _S642 = (dot_0(n_i_4, l_1)) < 0.0f;
    float3  _S643 = _slang_select(_S642, material_7.translucent,material_7.albedo);
    float _S644 = 1.0f - w_3.translucent_share;
    float _S645 = _slang_select(_S642, w_3.translucent_share,_S644);
    float3  _S646 = _S643 / make_float3 (_S645);
    bool _S647 = (w_3.translucent_share) > 0.0f;
    float3  _S648 = _slang_select(_S647, _S646,material_7.albedo);
    return w_3.diffuse_weight * _S648 / make_float3 (w_3.p_diffuse);
}

__device__ float anisotropicD(float3  h_1, float2  alphas_2)
{
    float _S649 = alphas_2.x;
    float _S650 = h_1.x / _S649;
    float _S651 = alphas_2.y;
    float _S652 = h_1.y / _S651;
    float _S653 = h_1.z;
    float _S654 = _S650 * _S650 + _S652 * _S652 + _S653 * _S653;
    return 1.0f / (F32_max((3.14159274101257324f * _S649 * _S651 * _S654 * _S654), (1.17549435082228751e-38f)));
}

__device__ float trowbridgeReitz(float alpha_3, float n_dot_h_0)
{
    float _S655 = alpha_3 * alpha_3;
    float _S656 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S655 * n_dot_h_0 * n_dot_h_0;
    return _S655 / (F32_max((3.14159274101257324f * _S656 * _S656), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_4, float3  h_2, float3  n_i_5, float n_i_dot_v_1, float alpha_4, AnisotropicFrame frame_3, float v_dot_h_3)
{
    float _S657 = dot_0(n_i_5, h_2);
    bool _S658 = (frame_3.alphas.x) > 0.0f;
    bool _S659;
    if(_S658)
    {
        float3  _S660 = anisotropicLocal(v_4, frame_3.tangent, n_i_5);
        float _S661 = anisotropicG1(_S660, frame_3.alphas);
        float3  _S662 = anisotropicLocal(h_2, frame_3.tangent, n_i_5);
        float _S663 = anisotropicD(_S662, frame_3.alphas);
        float _S664 = _S661 * _S663;
        float _S665 = _S664 * v_dot_h_3 / n_i_dot_v_1;
        bool _S666 = v_dot_h_3 > 0.0f;
        if(_S666)
        {
            _S659 = _S657 > 0.0f;
        }
        else
        {
            _S659 = false;
        }
        if(_S659)
        {
            _S659 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S659 = false;
        }
        float _S667 = _slang_select(_S659, _S665,0.0f);
        return _S667;
    }
    float _S668 = smithG1(alpha_4, n_i_dot_v_1);
    float _S669 = _S668 * v_dot_h_3;
    float _S670 = trowbridgeReitz(alpha_4, _S657);
    float _S671 = _S669 * _S670 / n_i_dot_v_1;
    bool _S672 = alpha_4 > 0.0f;
    if(_S672)
    {
        _S659 = v_dot_h_3 > 0.0f;
    }
    else
    {
        _S659 = false;
    }
    if(_S659)
    {
        _S659 = _S657 > 0.0f;
    }
    else
    {
        _S659 = false;
    }
    if(_S659)
    {
        _S659 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S659 = false;
    }
    float _S673 = _slang_select(_S659, _S671,0.0f);
    return _S673;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_0, Weights w_4, float eta_i_3, float eta_o_2)
{
    float _S674 = eta_i_3 * w_4.v_dot_h + eta_o_2 * l_dot_h_0;
    float _S675 = w_4.p_refract * pdf_h_0 * eta_o_2 * eta_o_2 * (F32_abs((l_dot_h_0))) / (_S674 * _S674);
    bool _S676 = eta_i_3 != eta_o_2;
    bool _S677;
    if(_S676)
    {
        _S677 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S677 = false;
    }
    float _S678 = _slang_select(_S677, _S675,0.0f);
    return _S678;
}

static __device__ float3  sqrt_0(float3  x_17)
{
    float3  result_8;
    int i_10 = int(0);
    for(;;)
    {
        if(i_10 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_8, i_10) = (F32_sqrt((_slang_vector_get_element(x_17, i_10))));
        i_10 = i_10 + int(1);
    }
    return result_8;
}

__device__ __forceinline__ float3  refractBSDF(float G1_l_3, BSDFMaterial material_8, Weights w_5)
{
    bool _S679 = (material_8.ior) == 1.0f;
    float _S680 = _slang_select(_S679, 1.0f,G1_l_3);
    return w_5.refract_weight * make_float3 (_S680) * sqrt_0(material_8.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_1, Weights w_6)
{
    float _S681 = w_6.p_reflect * pdf_h_1 / (4.0f * w_6.v_dot_h);
    bool _S682 = pdf_h_1 > 0.0f;
    float _S683 = _slang_select(_S682, _S681,0.0f);
    return _S683;
}

__device__ __forceinline__ float3  reflectBSDF(float G1_l_4, Weights w_7)
{
    float3  _S684 = make_float3 (0.0f);
    float3  _S685 = make_float3 (w_7.reflect_weight * G1_l_4) * w_7.F / make_float3 (w_7.p_reflect);
    bool _S686 = (w_7.p_reflect) > 0.0f;
    float3  _S687 = _slang_select(_S686, _S685,_S684);
    return _S687;
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_8)
{
    float _S688 = w_8.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S689 = n_i_dot_l_1 > 0.0f;
    bool _S690;
    if(_S689)
    {
        _S690 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S690 = false;
    }
    float _S691 = _slang_select(_S690, _S688,0.0f);
    return _S691;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_5, float3  h_3, float3  n_i_6, BSDFMaterial material_9, Weights w_9)
{
    float _S692 = dot_0(n_i_6, h_3);
    float _S693 = (F32_max((dot_0(n_i_6, l_2)), (0.0f)));
    float _S694 = (F32_max((dot_0(n_i_6, v_5)), (0.0f)));
    bool _S695 = (material_9.velvet) > 0.0f;
    float f_1;
    if(_S695)
    {
        float _S696 = (F32_max((material_9.sheen_roughness), (0.00999999977648258f)));
        float _S697 = _S696 * _S696;
        float _S698 = (F32_max((1.0f - _S692 * _S692), (0.0000152587890625f)));
        float _S699 = (F32_exp((- _S692 * _S692 / (_S698 * _S697)))) / (3.14159274101257324f * _S697 * _S698 * _S698) * (F32_min((1.0f), (2.0f * _S692 * (F32_min((_S693), (_S694))) / (F32_max(((F32_abs((dot_0(h_3, v_5))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S693 * _S694), (0.0000152587890625f)));
        f_1 = _S699;
    }
    else
    {
        float _S700 = 1.0f / (F32_max((material_9.sheen_roughness), (0.05000000074505806f)));
        float _S701 = (2.0f + _S700) * (F32_pow(((F32_max((1.0f - _S692 * _S692), (0.0f)))), (0.5f * _S700))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S693 + _S694 - _S693 * _S694)), (0.0000152587890625f)));
        f_1 = _S701;
    }
    return w_9.sheen * make_float3 (f_1 * _S693 * 2.0f * 3.14159274101257324f / w_9.p_sheen_velvet);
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

__device__ __forceinline__ float toonP(float t_5, float a_3, float s_0)
{
    float _S702 = (F32_max((1.0f - (t_5 - a_3) / (F32_max((s_0), (0.0000152587890625f)))), (0.0f)));
    bool _S703 = t_5 < a_3;
    float _S704 = _slang_select(_S703, 1.0f,_S702);
    return _S704;
}

__device__ __forceinline__ float toonIntegral(float t_6, float a_4, float s_1, bool glossy_0)
{
    float _S705 = (F32_min((t_6), (a_4)));
    float _S706 = (F32_sin((_S705)));
    float _S707 = _S706 * _S706 / 2.0f;
    float _S708 = 1.0f - (F32_cos((_S705)));
    float _S709 = _slang_select(glossy_0, _S708,_S707);
    bool _S710 = t_6 > a_4;
    bool _S711;
    if(_S710)
    {
        _S711 = s_1 > 0.0f;
    }
    else
    {
        _S711 = false;
    }
    float integral_0;
    if(_S711)
    {
        if(glossy_0)
        {
            float _S712 = (F32_cos((a_4)));
            float _S713 = (F32_cos((t_6)));
            integral_0 = (1.0f + a_4 / s_1) * (_S712 - _S713) - ((F32_sin((t_6))) - t_6 * _S713 - ((F32_sin((a_4))) - a_4 * _S712)) / s_1;
        }
        else
        {
            float _S714 = 2.0f * a_4;
            float _S715 = (F32_cos((_S714)));
            float _S716 = 2.0f * t_6;
            float _S717 = (F32_cos((_S716)));
            integral_0 = (1.0f + a_4 / s_1) * (_S715 - _S717) / 4.0f - ((F32_sin((_S716))) / 8.0f - t_6 * _S717 / 4.0f - ((F32_sin((_S714))) / 8.0f - a_4 * _S715 / 4.0f)) / s_1;
        }
        float integral_1 = _S709 + integral_0;
        integral_0 = integral_1;
    }
    else
    {
        integral_0 = _S709;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_5, float s_2, float b_1, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S718;
    (&_S718)->glossy = glossy_1;
    (&_S718)->a = a_5;
    (&_S718)->s = s_2;
    (&_S718)->b = b_1;
    (&_S718)->norm = norm_0;
    (&_S718)->view = view_0;
    (&_S718)->axis = axis_0;
    return _S718;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_6, float3  n_i_7, BSDFMaterial material_10)
{
    float _S719 = material_10.toon.x;
    bool _S720 = _S719 < 0.0f;
    float _S721 = clamp_0(material_10.toon.y / _S719, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S722 = clamp_0(material_10.toon.z / _S719, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S723 = (F32_min((_S721 + _S722), (1.57079637050628662f)));
    float _S724 = dot_0(n_i_7, v_6);
    float _S725 = toonP((F32_acos(((F32_min((_S724), (1.0f)))))), _S721, _S722);
    float3  axis_1;
    if(_S720)
    {
        float3  _S726 = make_float3 (2.0f * _S724) * n_i_7 - v_6;
        float3  _S727 = ((((_S726)) * make_float3(rnorm3df(((_S726)).x, ((_S726)).y, ((_S726)).z))));
        axis_1 = _S727;
    }
    else
    {
        axis_1 = n_i_7;
    }
    float _S728 = toonIntegral(_S723, _S721, _S722, _S720);
    return ToonProfile_x24init_0(_S720, _S721, _S722, _S723, 6.28318548202514648f * _S728, _S725, axis_1);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_8, ToonProfile profile_1, Weights w_10)
{
    float _S729 = dot_0(n_i_8, l_3);
    float _S730 = dot_0(l_3, profile_1.axis);
    float _S731 = _slang_select(profile_1.glossy, _S730,_S729);
    float _S732 = (F32_acos((clamp_0(_S731, -1.0f, 1.0f))));
    float _S733 = toonP(_S732, profile_1.a, profile_1.s);
    float _S734 = w_10.p_toon * _S733;
    float _S735 = _slang_select(profile_1.glossy, 1.0f,_S729);
    float _S736 = _S734 * _S735 / profile_1.norm;
    bool _S737;
    if(profile_1.glossy)
    {
        _S737 = true;
    }
    else
    {
        _S737 = _S729 > 0.0f;
    }
    float _S738 = _slang_select(_S737, _S736,0.0f);
    return _S738;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_9, ToonProfile profile_2, Weights w_11)
{
    float _S739 = (F32_max((dot_0(n_i_9, l_4)), (0.0f)));
    float _S740 = _slang_select(profile_2.glossy, _S739,profile_2.view);
    return w_11.toon * make_float3 (_S740) / make_float3 (w_11.p_toon);
}

__device__ __forceinline__ float coatPDF(float3  v_7, float3  coat_h_2, CoatFrame coat_frame_3, Weights w_12)
{
    bool _S741 = !((coat_frame_3.alpha) > 0.0f);
    if(_S741)
    {
        return 0.0f;
    }
    float _S742 = dot_0(coat_frame_3.normal, v_7);
    float _S743 = smithG1(coat_frame_3.alpha, _S742);
    float _S744 = trowbridgeReitz(coat_frame_3.alpha, dot_0(coat_frame_3.normal, coat_h_2));
    return w_12.p_coat * (_S743 * _S744 / (4.0f * _S742));
}

__device__ __forceinline__ float3  coatBSDF(Weights w_13)
{
    return w_13.coat / make_float3 (w_13.p_coat);
}

__device__ __forceinline__ void BSDF(float3  in_dir_3, float3  out_dir_1, float3  n_6, BSDFMaterial material_11, float eta_i_4, float eta_o_3, bool refracted_5, Facets facets_0, FixedArray<float3 , 6>  * throughputs_0, FixedArray<float, 6>  * pdfs_0)
{
    float3  _S745 = negate_0(in_dir_3);
    float _S746 = dot_0(n_6, _S745);
    float _S747 = sign_0(_S746);
    float3  _S748 = n_6 * make_float3 (_S747);
    float _S749 = dot_0(_S748, out_dir_1);
    float _S750 = material_11.roughness;
    float _S751 = _S750 * _S750;
    AnisotropicFrame _S752 = anisotropicFrame(material_11, _S748);
    SheenProfile _S753 = sheenProfile(_S745, _S748, material_11);
    CoatFrame _S754 = coatFrame(material_11, _S748);
    float3  _S755 = coatSeries(_S754, material_11);
    float _S756 = rgb_to_greyscale(material_11.translucent);
    bool _S757 = _S756 > 0.0f;
    bool _S758 = (dot_0(n_6, out_dir_1) * _S746) < 0.0f;
    bool _S759 = (F32_abs((material_11.toon.x))) > 0.0f;
    float3  _S760 = facets_0.coat_h;
    bool _S761 = (dot_0(_S760, _S760)) > 0.0f;
    bool _S762;
    if(_S757)
    {
        _S762 = _S758;
    }
    else
    {
        _S762 = false;
    }
    bool _S763 = _S762 == refracted_5;
    bool _S764 = !refracted_5;
    if(_S764)
    {
        _S762 = _S759;
    }
    else
    {
        _S762 = false;
    }
    bool _S765;
    if(_S764)
    {
        _S765 = _S761;
    }
    else
    {
        _S765 = false;
    }
    float3  _S766 = make_float3 (0.0f);
    float3  ggx_n_1;
    if(refracted_5)
    {
        float3  _S767 = negate_0(make_float3 (eta_i_4) * _S745 + make_float3 (eta_o_3) * out_dir_1);
        float3  _S768 = ((((_S767)) * make_float3(rnorm3df(((_S767)).x, ((_S767)).y, ((_S767)).z))));
        float _S769 = sign_0(dot_0(_S768, _S748));
        float3  _S770 = _S768 * make_float3 (_S769);
        ggx_n_1 = _S770;
    }
    else
    {
        float3  _S771 = reflectedHalf(in_dir_3, out_dir_1);
        ggx_n_1 = _S771;
    }
    float3  _S772 = _slang_select(_S765, ggx_n_1,_S766);
    Weights _S773 = lobeWeights(in_dir_3, _S745, _S748, facets_0.h, facets_0.coat_h, ggx_n_1, _S772, _S752, _S753, _S754, _S755, material_11, eta_i_4, eta_o_3);
    FixedArray<float3 , 6>  _S774 = { { _S766, _S766, _S766, _S766, _S766, _S766 } };
    (*throughputs_0)[int(0)] = _S766;
    (*throughputs_0)[int(1)] = _S766;
    (*throughputs_0)[int(2)] = _S766;
    (*throughputs_0)[int(3)] = _S766;
    (*throughputs_0)[int(4)] = _S766;
    (*throughputs_0)[int(5)] = _S766;
    FixedArray<float, 6>  _S775 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
    (*pdfs_0)[int(0)] = 0.0f;
    (*pdfs_0)[int(1)] = 0.0f;
    (*pdfs_0)[int(2)] = 0.0f;
    (*pdfs_0)[int(3)] = 0.0f;
    (*pdfs_0)[int(4)] = 0.0f;
    (*pdfs_0)[int(5)] = 0.0f;
    bool _S776;
    if(_S763)
    {
        _S776 = (_S773.p_diffuse) > 0.0f;
    }
    else
    {
        _S776 = false;
    }
    if(_S776)
    {
        float _S777 = diffusePDF(_S749, (F32_abs((_S746))), material_11, _S773);
        (*pdfs_0)[int(0)] = _S777;
        float3  _S778 = diffuseBSDF(out_dir_1, _S748, material_11, _S773);
        (*throughputs_0)[int(0)] = _S778;
    }
    float _S779 = _slang_select(refracted_5, _S773.p_refract,_S773.p_reflect);
    bool _S780 = _S779 > 0.0f;
    if(_S780)
    {
        float _S781 = vndfPDF(_S745, ggx_n_1, _S748, (F32_abs((_S746))), _S751, _S752, _S773.v_dot_h);
        if(refracted_5)
        {
            float _S782 = refractPDF(dot_0(out_dir_1, ggx_n_1), _S781, _S773, eta_i_4, eta_o_3);
            (*pdfs_0)[int(1)] = _S782;
            float _S783 = maskingG1(out_dir_1, _S748, -1.0f, _S751, _S752);
            float3  _S784 = refractBSDF(_S783, material_11, _S773);
            (*throughputs_0)[int(1)] = _S784;
        }
        else
        {
            float _S785 = reflectPDF(_S781, _S773);
            (*pdfs_0)[int(2)] = _S785;
            float _S786 = maskingG1(out_dir_1, _S748, 1.0f, _S751, _S752);
            float3  _S787 = reflectBSDF(_S786, _S773);
            (*throughputs_0)[int(2)] = _S787;
        }
    }
    if(_S764)
    {
        _S776 = (_S773.p_sheen_velvet) > 0.0f;
    }
    else
    {
        _S776 = false;
    }
    if(_S776)
    {
        float _S788 = sheenVelvetPDF(_S749, (F32_abs((_S746))), _S773);
        (*pdfs_0)[int(3)] = _S788;
        float3  _S789 = sheenVelvetBSDF(out_dir_1, _S745, ggx_n_1, _S748, material_11, _S773);
        (*throughputs_0)[int(3)] = _S789;
    }
    if(_S762)
    {
        _S762 = (_S773.p_toon) > 0.0f;
    }
    else
    {
        _S762 = false;
    }
    if(_S762)
    {
        ToonProfile _S790 = toonProfile(_S745, _S748, material_11);
        float _S791 = toonPDF(out_dir_1, _S748, _S790, _S773);
        (*pdfs_0)[int(4)] = _S791;
        float3  _S792 = toonBSDF(out_dir_1, _S748, _S790, _S773);
        (*throughputs_0)[int(4)] = _S792;
    }
    if(_S765)
    {
        _S762 = (_S773.p_coat) > 0.0f;
    }
    else
    {
        _S762 = false;
    }
    if(_S762)
    {
        float _S793 = coatPDF(_S745, _S772, _S754, _S773);
        (*pdfs_0)[int(5)] = _S793;
        float3  _S794 = coatBSDF(_S773);
        (*throughputs_0)[int(5)] = _S794;
    }
    return;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_4, float3  dir_7, float3  smooth_n_3, float3  geometry_n_2, BSDFMaterial * material_12, float2  eta_1, bool is_inside_2, Facets * facets_1, float pdf_1, FixedArray<float3 , 6>  * terms_0, uint * active_0)
{
    bool _S795 = wrongSide_0(is_inside_2, false, dir_7, geometry_n_2);
    FixedArray<float, 6>  pdfs_1;
    BSDF(in_dir_4, dir_7, smooth_n_3, *material_12, eta_1.x, eta_1.y, _S795, *facets_1, terms_0, &pdfs_1);
    float3  _S796 = make_float3 (0.0f);
    *active_0 = 0U;
    uint i_11 = 0U;
    float3  f_2 = _S796;
    for(;;)
    {
        if(i_11 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S797 = (pdfs_1[i_11]) > 0.0f;
        if(_S797)
        {
            float3  _S798 = (*terms_0)[i_11] * make_float3 (pdfs_1[i_11]) / make_float3 (pdfs_1[i_11] + pdf_1);
            (*terms_0)[i_11] = _S798;
            float3  f_3 = f_2 + (*terms_0)[i_11];
            uint _S799 = (*active_0) | (1U << i_11);
            *active_0 = _S799;
            f_2 = f_3;
        }
        uint i_12 = i_11 + 1U;
        i_11 = i_12;
    }
    return f_2;
}

static __device__ __noinline__ float3  skyColor_0(float3  dir_8, uint depth_1, uint active_1, float3  t0_0, float3  t1_0, float3  t2_0, float3  t3_0, float3  t4_0, float3  t5_0)
{
    FixedArray<float3 , 6>  _S800 = { {
        t0_0, t1_0, t2_0, t3_0, t4_0, t5_0
    } };
    float3  _S801 = make_float3 (0.0f);
    bool shaded_0 = false;
    float3  world_1 = _S801;
    uint i_13 = 0U;
    float3  color_1 = _S801;
    for(;;)
    {
        if(i_13 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S802 = ((active_1 >> i_13) & 1U) != 0U;
        if(_S802)
        {
            bool _S803 = (fcptWorldReadsPath());
            bool _S804;
            if(_S803)
            {
                _S804 = true;
            }
            else
            {
                _S804 = !shaded_0;
            }
            bool shaded_1;
            float3  world_2;
            if(_S804)
            {
                bool _S805 = i_13 == 5U;
                uint _S806 = _slang_select(_S805, 5U,i_13);
                bool _S807 = i_13 == 4U;
                uint _S808 = _slang_select(_S807, 6U,_S806);
                bool _S809 = i_13 == 3U;
                uint _S810 = _slang_select(_S809, 4U,_S808);
                float3  _S811 = (fcptEnvMapSample((dir_8), (depth_1), (_S810)));
                world_2 = _S811;
                shaded_1 = true;
            }
            else
            {
                world_2 = world_1;
                shaded_1 = shaded_0;
            }
            float3  color_2 = color_1 + _S800[i_13] * world_2;
            shaded_0 = shaded_1;
            world_1 = world_2;
            color_1 = color_2;
        }
        uint i_14 = i_13 + 1U;
        i_13 = i_14;
    }
    return color_1;
}

static __device__ __forceinline__ SkySample sampleSky_0(FKRay * ray_0, float3  smooth_n_4, float3  geometry_n_3, float geometry_offset_2, BSDFMaterial * material_13, float2  eta_2, bool is_inside_3, uint init_random_state_0, Facets * facets_2, ShadowContext * context_2)
{
    uint2  _S812 = (fcptEnvironmentCdfSize());
    uint2  _S813 = make_uint2 (1U, 0U);
    uint2  _S814 = _S812 - _S813;
    float2  _S815 = drawPair(init_random_state_0, 6U);
    float2  _S816 = drawPair(init_random_state_0, 7U);
    uint _S817 = _S814.x;
    uint _S818 = searchCDF_0(make_uint2 (_S817, 0U), make_uint2 (0U, 1U), _S814.y, _S815.x);
    uint _S819 = searchCDF_0(make_uint2 (0U, _S818), _S813, _S817, _S815.y);
    float2  _S820 = make_float2 ((float)_S814.x, (float)_S814.y);
    float2  _S821 = (make_float2 (float(_S819), float(_S818)) + _S816) / _S820 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S822 = _S821.y;
    float _S823 = (F32_sin((_S822)));
    float _S824 = _S821.x;
    float3  _S825 = skyFrame_0(make_float3 (_S823 * (F32_cos((_S824))), (F32_cos((_S822))), _S823 * (F32_sin((_S824)))));
    float _S826 = environmentPdf_0(_S825);
    bool _S827 = !(_S826 > 0.0f);
    if(_S827)
    {
        float3  _S828 = make_float3 (0.0f);
        return SkySample_x24init_0(_S825, _S828, _S828, init_random_state_0);
    }
    FixedArray<float3 , 6>  terms_1;
    uint active_2;
    float3  _S829 = skyLobes_0(ray_0->unit_direction, _S825, smooth_n_4, geometry_n_3, material_13, eta_2, is_inside_3, facets_2, _S826, &terms_1, &active_2);
    float3  _S830 = make_float3 (0.0f);
    bool _S831 = all_1(_S829 == _S830);
    if(_S831)
    {
        return SkySample_x24init_0(_S825, _S830, _S830, init_random_state_0);
    }
    bool _S832 = (fcptWorldReadsPath());
    float3  seen_0;
    if(_S832)
    {
        float3  _S833 = skyColor_0(_S825, context_2->depth + 1U, active_2, terms_1[int(0)], terms_1[int(1)], terms_1[int(2)], terms_1[int(3)], terms_1[int(4)], terms_1[int(5)]);
        seen_0 = _S833;
    }
    else
    {
        seen_0 = _S829;
    }
    float3  _S834 = skyRadiance_0(ray_0->origin, smooth_n_4, geometry_n_3, geometry_offset_2, is_inside_3, _S825, context_2, init_random_state_0);
    return SkySample_x24init_0(_S825, _S834, seen_0 * _S834, init_random_state_0);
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

static __device__ float3  hairLight_0(float3  hair_0, float3  albedo_1, float3  specular_tint_0, float3  in_dir_5, TreeSample * light_1, bool competing_0)
{
    SampleBSDF _S835 = (fcptConnectHair((hair_0), (albedo_1), (specular_tint_0), (in_dir_5), (light_1->dir)));
    float3  _S836 = _S835.throughput * make_float3 (_S835.pdf);
    float _S837 = light_1->density;
    float _S838 = 1.0f + _S835.pdf * _S835.pdf / (light_1->density * light_1->density);
    bool _S839;
    if(competing_0)
    {
        _S839 = _S837 > 0.0f;
    }
    else
    {
        _S839 = false;
    }
    float _S840 = _slang_select(_S839, _S838,1.0f);
    return _S836 / make_float3 (_S840) * light_1->radiance;
}

__device__ __noinline__ Random draw(uint address_2, uint variable_2)
{
    uint _S841 = noiseTexel_0(address_2, variable_2);
    bool _S842 = (variable_2 & 2147483648U) != 0U;
    bool _S843 = _S841 == 4294967295U;
    if(_S843)
    {
        uint _S844 = stream(address_2, variable_2 & 2147483647U);
        Random _S845 = pcg(_S844);
        if(_S842)
        {
            Random _S846 = pcg(_S845.state);
            return Random_x24init_0(address_2, _S846.value);
        }
        return Random_x24init_0(address_2, _S845.value);
    }
    uint _S847 = _slang_select(_S842, 16U,0U);
    float _S848 = noiseValue_0(_S841 >> _S847);
    return Random_x24init_0(address_2, _S848);
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_9, float3  radiance_1, float density_0, uint random_state_3)
{
    TreeSample _S849;
    (&_S849)->dir = dir_9;
    (&_S849)->radiance = radiance_1;
    (&_S849)->density = density_0;
    (&_S849)->random_state = random_state_3;
    return _S849;
}

__device__ uint pickChild(LightNode first_1, LightNode second_1, float3  p_13, float3  normal_4, float * pick_0, float * probability_3)
{
    float _S850 = importance(first_1, p_13, normal_4);
    float _S851 = importance(second_1, p_13, normal_4);
    float2  _S852 = make_float2 (_S850, _S851);
    bool _S853 = _S850 == 0.0f;
    bool _S854;
    if(_S853)
    {
        _S854 = _S851 == 0.0f;
    }
    else
    {
        _S854 = false;
    }
    if(_S854)
    {
        return 2U;
    }
    float _S855 = _S850 + _S851;
    bool _S856 = _S851 > 0.0f;
    if(_S856)
    {
        _S854 = (*pick_0 * _S855) >= _S850;
    }
    else
    {
        _S854 = false;
    }
    uint _S857 = uint(_S854);
    float _S858 = (F32_min(((*pick_0 * _S855 - float(_S857) * _S850) / _slang_vector_get_element(_S852, _S857)), (0.99999994039535522f)));
    *pick_0 = _S858;
    float _S859 = *probability_3 * (_slang_vector_get_element(_S852, _S857) / _S855);
    *probability_3 = _S859;
    return _S857;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_14, float u1_0, float u2_0)
{
    float3  _S860 = center_1 - p_14;
    float _S861 = radius_1 * radius_1 / dot_0(_S860, _S860);
    float _S862 = u1_0 * _S861 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S861), (0.0f)))))));
    float _S863 = 2.0f * u1_0;
    bool _S864 = _S861 >= 1.0f;
    float _S865 = _slang_select(_S864, _S863,_S862);
    float _S866 = (F32_sqrt(((F32_max((_S865 * (2.0f - _S865)), (0.0f))))));
    float _S867 = 6.28318548202514648f * u2_0;
    float3  _S868 = make_float3 (_S866 * (F32_cos((_S867))), 1.0f - _S865, _S866 * (F32_sin((_S867))));
    float3  _S869 = ((((_S860)) * make_float3(rnorm3df(((_S860)).x, ((_S860)).y, ((_S860)).z))));
    float3  _S870 = tangentToWorld(_S868, _S869);
    return _S870;
}

__device__ float3  pointLightRadiance(float3  color_3, float intensity_0, float radius_2)
{
    return color_3 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S871 = center_2 - ray_1->origin;
    float3  _S872 = ray_1->unit_direction;
    float _S873 = dot_0(_S871, ray_1->unit_direction);
    float3  _S874 = _S871 - make_float3 (_S873) * _S872;
    float _S875 = dot_0(_S874, _S874);
    float _S876 = radius_3 * radius_3;
    bool _S877 = _S875 > _S876;
    if(_S877)
    {
        return 4.294967296e+09f;
    }
    float _S878 = (F32_sqrt((_S876 - _S875)));
    float _S879 = _S873 - _S878;
    float _S880 = _S873 + _S878;
    bool _S881 = _S879 > 0.0000152587890625f;
    bool _S882;
    if(_S881)
    {
        _S882 = _S879 < max_len_0;
    }
    else
    {
        _S882 = false;
    }
    if(_S882)
    {
        return _S879;
    }
    bool _S883 = _S880 > 0.0000152587890625f;
    if(_S883)
    {
        _S882 = _S880 < max_len_0;
    }
    else
    {
        _S882 = false;
    }
    if(_S882)
    {
        return _S880;
    }
    return 4.294967296e+09f;
}

static __device__ float3  mul_0(float3  left_1, Matrix<float, 3, 3>  right_1)
{
    float3  result_9;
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
        *_slang_vector_get_element_ptr(&result_9, j_1) = sum_0;
        j_1 = j_1 + int(1);
    }
    return result_9;
}

static __device__ float3  emitted_0(float3  emissive_0, float3  dir_10, float3  n_7)
{
    float _S884 = sign_0(dot_0(- dir_10, n_7));
    float3  _S885 = emissive_0 * make_float3 ((F32_max((_S884), (0.0f))));
    bool _S886 = ((true));
    float3  _S887 = _slang_select(_S886, emissive_0,_S885);
    return _S887;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_5, float3  geometry_n_4, float geometry_offset_3, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S888 = draw(init_random_state_1, 4U);
    float3  _S889 = make_float3 (0.0f);
    TreeSample _S890 = TreeSample_x24init_0(_S889, _S889, 0.0f, init_random_state_1);
    TreeSample sample_0 = _S890;
    float3  _S891 = _slang_select(sided_0, _S889,smooth_n_5);
    float3  _S892 = origin_4 + make_float3 (geometry_offset_3) * smooth_n_5;
    float pick_1 = _S888.value;
    float probability_4 = 1.0f;
    uint n_8 = 0U;
    for(;;)
    {
        uint4  _S893 = (fcptLightNode((n_8)));
        if((_S893.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S894 = (fcptLightSecond((n_8)));
        uint _S895 = n_8 + 1U;
        LightNode _S896 = (fcptLightBounds((_S895)));
        LightNode _S897 = (fcptLightBounds((_S894)));
        uint _S898 = pickChild(_S896, _S897, origin_4, _S891, &pick_1, &probability_4);
        bool _S899 = _S898 > 1U;
        if(_S899)
        {
            return sample_0;
        }
        bool _S900 = _S898 == 1U;
        uint _S901 = _slang_select(_S900, _S894,_S895);
        n_8 = _S901;
    }
    bool _S902 = n_8 == 0U;
    bool _S903;
    if(_S902)
    {
        LightNode _S904 = (fcptLightBounds((0U)));
        float _S905 = importance(_S904, origin_4, _S891);
        _S903 = !(_S905 > 0.0f);
    }
    else
    {
        _S903 = false;
    }
    if(_S903)
    {
        return sample_0;
    }
    uint4  _S906 = (fcptLightNode((n_8)));
    bool _S907 = (fcptLampsUsed());
    if(_S907)
    {
        _S903 = (_S906.x) == 2U;
    }
    else
    {
        _S903 = false;
    }
    uint _S908 = _S906.w;
    bool _S909 = (fcptLampsUsed());
    uint _S910 = _slang_select(_S909, _S908,0U);
    float2  _S911 = make_float2 (0.0f);
    FKHit _S912 = Hit_x24init_0(_S911, 4294967295U, 0U, 0U, 0.0f);
    bool _S913;
    if(_S903)
    {
        _S913 = _S910 == 0U;
    }
    else
    {
        _S913 = false;
    }
    float3  start_4;
    float3  lift_n_0;
    float3  shadow_1;
    float3  emitter_point_0;
    FKHit emitter_0;
    if(_S913)
    {
        uint _S914 = _S906.y;
        FKLight _S915 = (fcptLight((_S914)));
        if(sided_0)
        {
            float _S916 = sign_0(dot_0(geometry_n_4, _S915.position - origin_4));
            float3  lift_n_1 = smooth_n_5 * make_float3 (_S916);
            float3  _S917 = origin_4 + make_float3 (geometry_offset_3) * lift_n_1;
            start_4 = _S917;
            lift_n_0 = lift_n_1;
        }
        else
        {
            start_4 = _S892;
            lift_n_0 = smooth_n_5;
        }
        bool _S918 = (_S915.variance) == 0.0f;
        if(_S918)
        {
            float3  _S919 = _S915.position - start_4;
            float3  _S920 = ((((_S919)) * make_float3(rnorm3df(((_S919)).x, ((_S919)).y, ((_S919)).z))));
            (&sample_0)->dir = _S920;
            float3  _S921 = _S915.color * make_float3 (_S915.intensity) / make_float3 (dot_0(_S919, _S919) * probability_4);
            (&sample_0)->radiance = _S921;
            shadow_1 = _S919;
            emitter_0 = _S912;
            emitter_point_0 = _S889;
        }
        else
        {
            float2  _S922 = drawPair(init_random_state_1, 5U);
            float3  _S923 = sampleSphere(_S915.position, _S915.variance, start_4, _S922.x, _S922.y);
            (&sample_0)->dir = _S923;
            float _S924 = sphereDensity(_S915.position, _S915.variance, start_4);
            float _S925 = probability_4 * _S924;
            (&sample_0)->density = _S925;
            float3  _S926 = pointLightRadiance(_S915.color, _S915.intensity, _S915.variance);
            float3  _S927 = _S926 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S927;
            FKRay _S928 = Ray_x24init_0(start_4, (&sample_0)->dir);
            float _S929 = raySphere_0(_S915.position, _S915.variance, &_S928, 4.294967296e+09f);
            float3  shadow_2 = (&sample_0)->dir * make_float3 (_S929);
            FKHit _S930 = Hit_x24init_0(_S911, _S914, 0U, 1U, 0.0f);
            float3  _S931 = start_4 + shadow_2;
            shadow_1 = shadow_2;
            emitter_0 = _S930;
            emitter_point_0 = _S931;
        }
    }
    else
    {
        bool _S932 = !_S903;
        uint triangle_index_3;
        if(_S932)
        {
            uint _S933 = (fcptTriangleOffset((_S906.y)));
            uint _S934 = _S933 + _S906.z;
            triangle_index_3 = _S934;
        }
        else
        {
            triangle_index_3 = 4294967295U;
        }
        bool _S935 = _S910 == 3U;
        if(_S935)
        {
            _S913 = sided_0;
        }
        else
        {
            _S913 = false;
        }
        if(_S913)
        {
            FKLight _S936 = (fcptLight((_S906.y)));
            float _S937 = sign_0(dot_0(geometry_n_4, _S936.position - origin_4));
            float3  lift_n_2 = smooth_n_5 * make_float3 (_S937);
            float3  _S938 = origin_4 + make_float3 (geometry_offset_3) * lift_n_2;
            start_4 = _S938;
            lift_n_0 = lift_n_2;
        }
        else
        {
            start_4 = _S892;
            lift_n_0 = smooth_n_5;
        }
        Matrix<float, 3, 3>  _S939 = lightShape_0(_S906, triangle_index_3, _S910, start_4);
        float2  _S940 = drawPair(init_random_state_1, 5U);
        float _S941 = (F32_sqrt((_S940.x)));
        float _S942 = _S940.y;
        float2  _S943 = make_float2 (_S941 * (1.0f - _S942), _S941 * _S942);
        bool _S944 = _S910 == 1U;
        float2  uv_1;
        if(_S944)
        {
            float2  _S945 = make_float2 (2.0f) * _S940 - make_float2 (1.0f);
            uv_1 = _S945;
        }
        else
        {
            bool _S946 = _S910 >= 2U;
            if(_S946)
            {
                float _S947 = 6.28318548202514648f * _S942;
                float2  _S948 = make_float2 (_S941) * make_float2 ((F32_cos((_S947))), (F32_sin((_S947))));
                uv_1 = _S948;
            }
            else
            {
                uv_1 = _S943;
            }
        }
        float _S949 = 1.0f - uv_1.x - uv_1.y;
        float _S950 = 1.0f - _S941;
        bool _S951 = _S910 == 0U;
        float _S952 = _slang_select(_S951, _S950,_S949);
        float3  _S953 = mul_0(make_float3 (_S952, uv_1.x, uv_1.y), _S939);
        float3  _S954 = cross_0(_S939.rows[int(1)] - _S939.rows[int(0)], _S939.rows[int(2)] - _S939.rows[int(0)]);
        if(_S903)
        {
            _S913 = !((dot_0(_S954, _S953 - origin_4)) > 0.0f);
        }
        else
        {
            _S913 = false;
        }
        if(_S913)
        {
            return sample_0;
        }
        if(sided_0)
        {
            float _S955 = sign_0(dot_0(geometry_n_4, _S953 - origin_4));
            float3  _S956 = smooth_n_5 * make_float3 (_S955);
            float3  _S957 = _slang_select(_S935, lift_n_0,_S956);
            float3  _S958 = origin_4 + make_float3 (geometry_offset_3) * _S957;
            start_4 = _S958;
            lift_n_0 = _S957;
        }
        else
        {
            bool _S959 = !((dot_0(smooth_n_5, _S953 - origin_4)) > 0.0f);
            if(_S959)
            {
                return sample_0;
            }
        }
        FKHit _S960 = Hit_x24init_0(uv_1, _S906.y, triangle_index_3, uint(_S903), 0.0f);
        float3  _S961 = _S953 - start_4;
        float3  _S962 = ((((_S961)) * make_float3(rnorm3df(((_S961)).x, ((_S961)).y, ((_S961)).z))));
        (&sample_0)->dir = _S962;
        float _S963 = probability_4;
        float _S964 = _slang_select(_S944, 8.0f,1.0f);
        bool _S965 = _S910 >= 2U;
        float _S966 = _slang_select(_S965, 6.28318548202514648f,_S964);
        float _S967 = solidAngle(_S963, _S954 * make_float3 (_S966), _S961);
        (&sample_0)->density = _S967;
        shadow_1 = _S961;
        emitter_0 = _S960;
        emitter_point_0 = _S953;
    }
    FKHit _S968 = emitter_0;
    float3  _S969 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_3, shadow_1, context_3, init_random_state_1, &_S968);
    bool _S970 = (emitter_0.instance_index) != 4294967295U;
    if(_S970)
    {
        bool _S971 = (fcptShadowFirst());
        bool _S972 = !_S971;
        if(_S972)
        {
            _S903 = true;
        }
        else
        {
            _S903 = !all_1(_S969 == _S889);
        }
    }
    else
    {
        _S903 = false;
    }
    if(_S903)
    {
        FKSurface _S973 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (init_random_state_1), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S973.random_state;
        float3  _S974 = emitted_0(_S973.material.emissive, (&sample_0)->dir, _S973.smooth_n);
        float3  _S975 = _slang_select(_S973.skip, _S889,_S974);
        float3  _S976 = _S975 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S976;
    }
    float3  _S977 = (&sample_0)->radiance * _S969;
    bool _S978 = all_1(_S969 == _S889);
    float3  _S979 = _slang_select(_S978, _S889,_S977);
    (&sample_0)->radiance = _S979;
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

__device__ float powerHeuristic(float a_6, float b_2)
{
    float _S980 = 1.0f / (1.0f + b_2 / a_6 * (b_2 / a_6));
    bool _S981 = b_2 > 0.0f;
    float _S982 = _slang_select(_S981, _S980,1.0f);
    return _S982;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_1, float3  light_point_1)
{
    bool _S983 = vertex_0->none;
    if(_S983)
    {
        return 1.0f;
    }
    uint _S984 = (fcptLightSlot((*hit_1)));
    float _S985 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S984, light_point_1);
    float _S986 = powerHeuristic(vertex_0->pdf, _S985);
    return _S986;
}

struct Vertex
{
    bool rough;
    uint lobe;
    float pdf;
    float cos;
    bool inside;
};

__device__ static const FixedArray<float, 243>  SPECTRAL_PRIMARIES_0 = { {
    0.028201999142766f, 9.99999997475242708e-07f, 0.97179698944091797f, 0.02820000052452087f, 0.0f, 0.97180002927780151f, 0.02819300070405006f, 0.0f, 0.97180700302124023f, 0.0281750001013279f, 0.0f, 0.9718250036239624f, 0.02813299931585789f, 0.0f, 0.97186702489852905f, 0.02804199978709221f, 0.0f, 0.9719579815864563f, 0.02786399982869625f, 0.0f, 0.97213602066040039f, 0.0275299996137619f, 0.0f, 0.9724699854850769f, 0.02692800015211105f, 0.0f, 0.97307199239730835f, 0.02592499926686287f, 0.0f, 0.97407501935958862f, 0.02444599941372871f, 0.0f, 0.97555398941040039f, 0.02258899994194508f, 0.0f, 0.97741097211837769f, 0.02068600058555603f, 0.0f, 0.97931402921676636f, 0.01939599961042404f, 0.0f, 0.98060399293899536f, 0.01972600072622299f, 0.0f, 0.9802740216255188f, 0.02305700071156025f, 0.0f, 0.97694301605224609f, 0.0282990001142025f, 0.00548999989405274f, 0.96621102094650269f, 0.02276800014078617f, 0.04560500010848045f, 0.93162697553634644f, 0.0118180001154542f, 0.11352799832820892f, 0.87465399503707886f, 0.00192399998195469f, 0.20037899911403656f, 0.79769700765609741f, 0.0f, 0.29692500829696655f, 0.70307499170303345f, 0.0f, 0.40064999461174011f, 0.5993499755859375f, 0.0f, 0.50742298364639282f, 0.49257698655128479f, 0.0f, 0.61289197206497192f, 0.38710799813270569f, 0.0f, 0.71311402320861816f, 0.28688600659370422f, 0.0f, 0.8042140007019043f, 0.1957859992980957f, 0.0f, 0.88220900297164917f, 0.11779099702835083f, 0.0f, 0.94313102960586548f, 0.05686900019645691f, 0.0f, 0.98336499929428101f, 0.01663500070571899f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99855601787567139f, 0.00144400005228817f, 0.0f, 0.97892600297927856f, 0.02107400074601173f, 0.03028500080108643f, 0.92923498153686523f, 0.04047999903559685f, 0.10447199642658234f, 0.84615302085876465f, 0.04937500134110451f, 0.21104000508785248f, 0.73897498846054077f, 0.04998499900102615f, 0.33820000290870667f, 0.61719298362731934f, 0.04460699856281281f, 0.47420701384544373f, 0.49019300937652588f, 0.03559999912977219f, 0.60847699642181396f, 0.3664110004901886f, 0.02511199936270714f, 0.73185497522354126f, 0.25317299365997314f, 0.01497200038284063f, 0.83687901496887207f, 0.15642799437046051f, 0.00669299997389317f, 0.91802400350570679f, 0.08053100109100342f, 0.00144499994348735f, 0.97194302082061768f, 0.02805699966847897f, 0.0f, 0.99879997968673706f, 0.00120000005699694f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999701976776123f, 9.99999997475242708e-07f, 1.99999999495048542e-06f, 0.99999499320983887f, 1.99999999495048542e-06f, 3.00000010611256585e-06f, 0.99999302625656128f, 1.99999999495048542e-06f, 4.99999987368937582e-06f, 0.99998897314071655f, 3.99999998990097083e-06f, 7.00000009601353668e-06f, 0.9999840259552002f, 6.00000021222513169e-06f, 0.00000999999974738f, 0.99997901916503906f, 0.0000079999999798f, 0.00001299999985349f, 0.99997401237487793f, 0.00000999999974738f, 0.0000159999999596f, 0.99997299909591675f, 0.00001200000042445f, 0.00001499999962107f, 0.99996697902679443f, 0.00001499999962107f, 0.00001800000063668f, 0.9999690055847168f, 0.00001499999962107f, 0.0000159999999596f, 0.9999619722366333f, 0.00001700000029814f, 0.00002099999983329f
} };
__device__ float upsample(float3  rgb_1, float wavelength_0)
{
    float _S987 = clamp_0((wavelength_0 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S988 = (U32_min((uint(_S987)), (79U)));
    uint _S989 = 3U * _S988;
    float3  _S990 = make_float3 (SPECTRAL_PRIMARIES_0[_S989], SPECTRAL_PRIMARIES_0[_S989 + 1U], SPECTRAL_PRIMARIES_0[_S989 + 2U]);
    float3  _S991 = make_float3 (SPECTRAL_PRIMARIES_0[_S989 + 3U], SPECTRAL_PRIMARIES_0[_S989 + 4U], SPECTRAL_PRIMARIES_0[_S989 + 5U]);
    return dot_0(rgb_1, _S990 + (_S991 - _S990) * make_float3 (_S987 - float(_S988)));
}

__device__ float3  pathColor(float3  f_4, float3  weight_0, float wavelength_1)
{
    bool _S992 = wavelength_1 > 0.0f;
    if(_S992)
    {
        float _S993 = upsample(f_4, wavelength_1);
        return weight_0 * make_float3 (_S993);
    }
    return f_4;
}

static __device__ uint extractBits_0(uint e_1, uint offset_0, uint count_1)
{
    return (e_1 >> offset_0) & ((1U << count_1) - 1U);
}

__device__ float3  safeDivide(float3  a_7, float3  b_3)
{
    float3  _S994 = a_7 / b_3;
    float3  _S995 = make_float3 (0.0f);
    bool3  _S996 = b_3 == _S995;
    float3  _S997 = _slang_select(_S996, _S995,_S994);
    return _S997;
}

static __device__ uint insertBits_0(uint e_2, uint newbits_0, uint offset_1, uint count_2)
{
    uint _S998 = (1U << count_2) - 1U;
    return (e_2 & (~(_S998 << offset_1))) | ((newbits_0 & _S998) << offset_1);
}

__device__ Reservoir withEnd(Reservoir r_3, uint end_type_0, uint end_0, float3  f_5)
{
    Reservoir candidate_0 = r_3;
    uint _S999 = insertBits_0(r_3.path, end_0, 0U, 5U);
    uint _S1000 = insertBits_0(_S999, end_type_0, 12U, 3U);
    (&candidate_0)->path = _S1000;
    (&candidate_0)->f = f_5;
    return candidate_0;
}

static __device__ float3  abs_0(float3  x_18)
{
    float3  result_10;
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
        *_slang_vector_get_element_ptr(&result_10, i_16) = (F32_abs((_slang_vector_get_element(x_18, i_16))));
        i_16 = i_16 + int(1);
    }
    return result_10;
}

__device__ float resamplingTarget(float3  f_6)
{
    float _S1001 = rgb_to_greyscale(abs_0(f_6));
    return _S1001;
}

__device__ void offer(Selection * sel_2, Reservoir candidate_1, float3  weight_1)
{
    float _S1002 = resamplingTarget(weight_1);
    bool _S1003 = _S1002 > 0.0f;
    bool _S1004;
    if(_S1003)
    {
        _S1004 = _S1002 < 3.00000000549775576e+38f;
    }
    else
    {
        _S1004 = false;
    }
    bool _S1005 = !_S1004;
    if(_S1005)
    {
        return;
    }
    bool _S1006 = sel_2->sums;
    if(_S1006)
    {
        float3  _S1007 = sel_2->color + weight_1;
        sel_2->color = _S1007;
        return;
    }
    float _S1008 = sel_2->w_sum + _S1002;
    sel_2->w_sum = _S1008;
    float3  _S1009 = sel_2->color + weight_1;
    sel_2->color = _S1009;
    Random _S1010 = pcg(sel_2->random_state);
    sel_2->random_state = _S1010.state;
    bool _S1011 = (_S1010.value * sel_2->w_sum) <= _S1002;
    if(_S1011)
    {
        sel_2->r = candidate_1;
    }
    return;
}

static __device__ Shift escape_0(Reservoir * r_4, bool replay_1, uint stop_0, uint rc_0, uint end_1, uint end_type_1, float scale_3, uint strata_0, Reservoir * chain_0, float3  chain_throughput_0, uint b_4, FKRay * ray_2, float3  throughput_0, float density_1, Vertex * prev_0, NEEVertex * nee_vertex_0, float sky_pdf_0, float3  spectral_weight_0, float wavelength_2, Selection * sel_3)
{
    Shift _S1012 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
    bool _S1013 = !nee_vertex_0->none;
    float _S1014 = _slang_select(_S1013, sky_pdf_0,0.0f);
    float3  _S1015 = ray_2->unit_direction;
    float _S1016 = escapeWeight_0(_S1014, ray_2->unit_direction);
    uint _S1017 = prev_0->lobe;
    bool _S1018 = (fcptFlagsEscapes());
    float3  _S1019 = environment_0(_S1015, b_4, (prev_0->lobe) | _slang_select(_S1018, 8U,0U));
    float3  _S1020 = pathColor(throughput_0 * _S1019, spectral_weight_0, wavelength_2);
    if(replay_1)
    {
        bool _S1021 = b_4 == stop_0;
        bool _S1022;
        if(_S1021)
        {
            _S1022 = rc_0 == 3U;
        }
        else
        {
            _S1022 = false;
        }
        if(_S1022)
        {
            return Shift_x24init_0(_S1020 * make_float3 (_S1016) / make_float3 (r_4->jac), density_1 / r_4->jac);
        }
        bool _S1023 = rc_0 == 0U;
        if(_S1023)
        {
            _S1022 = end_type_1 == 3U;
        }
        else
        {
            _S1022 = false;
        }
        if(_S1022)
        {
            _S1022 = b_4 == end_1;
        }
        else
        {
            _S1022 = false;
        }
        if(_S1022)
        {
            _S1022 = !prev_0->rough;
        }
        else
        {
            _S1022 = false;
        }
        if(_S1022)
        {
            return Shift_x24init_0(_S1020 * make_float3 (_S1016), 1.0f);
        }
        return _S1012;
    }
    Reservoir candidate_2 = *chain_0;
    uint _S1024 = chain_0->path;
    uint _S1025 = extractBits_0(chain_0->path, 10U, 2U);
    bool _S1026 = _S1025 == 1U;
    if(_S1026)
    {
        uint _S1027 = extractBits_0(_S1024, 5U, 5U);
        bool _S1028 = _S1027 == b_4;
        float _S1029 = _slang_select(_S1028, 1.0f,_S1016);
        float3  _S1030 = safeDivide(_S1020 * make_float3 (_S1029), chain_throughput_0);
        (&candidate_2)->radiance = _S1030;
    }
    else
    {
        bool _S1031 = prev_0->rough;
        if(_S1031)
        {
            uint _S1032 = insertBits_0(strata_0, b_4 + 1U, 5U, 5U);
            uint _S1033 = insertBits_0(_S1032, 3U, 10U, 2U);
            uint _S1034 = insertBits_0(_S1033, _S1017, 15U, 3U);
            bool _S1035 = prev_0->inside;
            uint _S1036 = _slang_select(_S1035, 1U,0U);
            uint _S1037 = insertBits_0(_S1034, _S1036, 22U, 1U);
            (&candidate_2)->path = _S1037;
            (&candidate_2)->jac = prev_0->pdf;
            (&candidate_2)->dir = _S1015;
        }
    }
    float3  _S1038 = _S1020 * make_float3 (_S1016);
    Reservoir _S1039 = withEnd(candidate_2, 3U, b_4, _S1038);
    offer(sel_3, _S1039, _S1038 * make_float3 (scale_3) / make_float3 (density_1));
    return _S1012;
}

static __device__ float4  asfloat_0(uint4  x_19)
{
    float4  result_11;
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
        *_slang_vector_get_element_ptr(&result_11, i_17) = (U32_asfloat((_slang_vector_get_element(x_19, i_17))));
        i_17 = i_17 + int(1);
    }
    return result_11;
}

__device__ void offerShifted(Selection * sel_4, Reservoir r_5, Shift shifted_0, float mis_0)
{
    Reservoir candidate_3 = r_5;
    float3  _S1040 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_3)->f = _S1040;
    float _S1041 = r_5.jac * shifted_0.jac;
    (&candidate_3)->jac = _S1041;
    offer(sel_4, candidate_3, make_float3 (mis_0) * shifted_0.f * make_float3 (r_5.w));
    return;
}

__device__ Reservoir finalize(Selection sel_5, float c_2)
{
    Reservoir r_6 = sel_5.r;
    float _S1042 = resamplingTarget((&r_6)->f);
    float _S1043 = sel_5.w_sum / _S1042;
    bool _S1044 = _S1042 > 0.0f;
    float _S1045 = _slang_select(_S1044, _S1043,0.0f);
    (&r_6)->w = _S1045;
    (&r_6)->c = c_2;
    return r_6;
}

static __device__ uint2  asuint_0(float2  x_20)
{
    uint2  result_12;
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
        *_slang_vector_get_element_ptr(&result_12, i_18) = (F32_asuint((_slang_vector_get_element(x_20, i_18))));
        i_18 = i_18 + int(1);
    }
    return result_12;
}

static __device__ void restir_spatial_0(uint3  global_invocation_id_0)
{
    uint2  _S1046 = uint2 {global_invocation_id_0.x, global_invocation_id_0.y};
    int2  _S1047 = make_int2 ((int)_S1046.x, (int)_S1046.y);
    float3  _S1048 = make_float3 (0.0f);
    float2  _S1049 = make_float2 (0.0f);
    FKHit _S1050 = Hit_x24init_0(_S1049, 0U, 0U, 0U, 0.0f);
    Domain _S1051 = Domain_x24init_0(_S1048, _S1048, &_S1050, 0.0f, 0.0f, _S1049);
    Domain dom_5 = _S1051;
    bool _S1052 = (fcptCurrentDomain((_S1047), (&dom_5)));
    bool _S1053 = !_S1052;
    if(_S1053)
    {
        Reservoir _S1054 = (Reservoir{});
        fcptStoreReservoirPrevious((_S1047), (_S1054), ((&dom_5)->hit));
        return;
    }
    Reservoir _S1055 = (fcptLoadReservoirTemporal((_S1047)));
    FixedArray<int2 , 3>  partners_0;
    uint t_7 = 0U;
    uint domains_0 = 0U;
    float count_3 = 0.0f;
    float c_sum_0 = _S1055.c;
    for(;;)
    {
        uint _S1056 = (fcptRestirNeighbours());
        if(t_7 < _S1056)
        {
        }
        else
        {
            break;
        }
        int2  _S1057 = partner_0(_S1047, t_7);
        partners_0[t_7] = _S1057;
        Domain neighbor_0 = _S1051;
        bool _S1058 = (fcptCurrentDomain((_S1057), (&neighbor_0)));
        if(_S1058)
        {
            uint domains_1 = domains_0 | (1U << t_7);
            float count_4 = count_3 + 1.0f;
            uint4  _S1059 = (fcptReservoirTemporal((_S1057), (0U)));
            float c_sum_1 = c_sum_0 + (U32_asfloat((_S1059.w)));
            domains_0 = domains_1;
            count_3 = count_4;
            c_sum_0 = c_sum_1;
        }
        uint t_8 = t_7 + 1U;
        t_7 = t_8;
    }
    float _S1060 = _S1055.c / (F32_max((count_3), (1.0f)));
    float _S1061 = resamplingTarget(_S1055.f);
    bool _S1062 = count_3 == 0.0f;
    float _S1063 = _slang_select(_S1062, 1.0f,0.0f);
    Selection _S1064 = (Selection{});
    Selection sel_6 = _S1064;
    uint _S1065 = (fcptFrame());
    uint _S1066 = hash(_S1065);
    uint _S1067 = global_invocation_id_0.x;
    uint2  _S1068 = (fcptRenderSize());
    uint _S1069 = stream(_S1066, _S1067 + _S1068.x * global_invocation_id_0.y);
    uint _S1070 = stream(_S1069, 195U);
    (&sel_6)->random_state = _S1070;
    t_7 = 0U;
    float canonical_mis_0 = _S1063;
    for(;;)
    {
        uint _S1071 = (fcptRestirNeighbours());
        if(t_7 < _S1071)
        {
        }
        else
        {
            break;
        }
        int2  _S1072 = partners_0[t_7];
        bool _S1073 = ((domains_0 >> t_7) & 1U) != 0U;
        if(_S1073)
        {
            Reservoir _S1074 = (fcptLoadReservoirTemporal((_S1072)));
            uint4  _S1075 = (fcptShiftData((_S1072), (t_7)));
            float4  _S1076 = asfloat_0(_S1075);
            uint4  _S1077 = (fcptShiftData((_S1047), (t_7)));
            float4  _S1078 = asfloat_0(_S1077);
            float _S1079 = (_S1074.c + _S1060) / c_sum_0;
            bool _S1080 = _S1061 > 0.0f;
            float canonical_mis_1;
            if(_S1080)
            {
                float _S1081 = _S1079 * _S1060 * _S1061;
                float _S1082 = _S1060 * _S1061;
                float _S1083 = resamplingTarget(float3 {_S1078.x, _S1078.y, _S1078.z});
                float canonical_mis_2 = canonical_mis_0 + _S1081 / (_S1082 + _S1074.c * _S1083);
                canonical_mis_1 = canonical_mis_2;
            }
            else
            {
                canonical_mis_1 = canonical_mis_0;
            }
            float _S1084 = resamplingTarget(_S1074.f);
            float3  _S1085 = float3 {_S1076.x, _S1076.y, _S1076.z};
            Shift _S1086 = Shift_x24init_0(_S1085, _S1076.w);
            float _S1087 = _S1079 * _S1074.c * _S1084;
            float _S1088 = _S1074.c * _S1084;
            float _S1089 = resamplingTarget(_S1085);
            offerShifted(&sel_6, _S1074, _S1086, _S1087 / (_S1088 + _S1060 * _S1089));
            canonical_mis_0 = canonical_mis_1;
        }
        uint t_9 = t_7 + 1U;
        t_7 = t_9;
    }
    offerShifted(&sel_6, _S1055, Shift_x24init_0(_S1055.f, 1.0f), canonical_mis_0);
    Reservoir _S1090 = finalize(sel_6, c_sum_0);
    fcptStoreReservoirPrevious((_S1047), (_S1090), ((&dom_5)->hit));
    fcptStorePreviousLayer((_S1047), (5U), (make_uint4 (asuint_0((&(&dom_5)->hit)->uv).x, asuint_0((&(&dom_5)->hit)->uv).y, 0U, 0U)));
    fcptAddColor((_S1047), (make_float4 ((&sel_6)->color.x, (&sel_6)->color.y, (&sel_6)->color.z, 0.0f)));
    return;
}

static __device__ uint3  asuint_1(float3  x_21)
{
    uint3  result_13;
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
        *_slang_vector_get_element_ptr(&result_13, i_19) = (F32_asuint((_slang_vector_get_element(x_21, i_19))));
        i_19 = i_19 + int(1);
    }
    return result_13;
}

static __device__ void restir_shift_0(uint3  workgroup_id_1, uint local_invocation_index_1)
{
    uint _S1091 = queuedShift_0(workgroup_id_1, local_invocation_index_1);
    bool _S1092 = _S1091 != 4294967295U;
    if(_S1092)
    {
        uint2  _S1093 = make_uint2 (_S1091, _S1091 >> 14U) & make_uint2 (16383U);
        int2  _S1094 = make_int2 ((int)_S1093.x, (int)_S1093.y);
        ShiftJob _S1095 = (ShiftJob{});
        ShiftJob shift_job_0 = _S1095;
        Shift _S1096 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
        uint _S1097 = _S1091 >> 28U;
        bool _S1098 = spatialJob_0(_S1094, _S1097, &shift_job_0, true);
        Shift shifted_1;
        if(_S1098)
        {
            Domain _S1099 = (&shift_job_0)->dom;
            Reservoir _S1100 = (&shift_job_0)->r;
            Shift _S1101 = passShift_0(&_S1099, &_S1100);
            shifted_1 = _S1101;
        }
        else
        {
            shifted_1 = _S1096;
        }
        fcptStoreShiftData((_S1094), (_S1097), (make_uint4 (asuint_1(shifted_1.f).x, asuint_1(shifted_1.f).y, asuint_1(shifted_1.f).z, (F32_asuint((shifted_1.jac))))));
    }
    return;
}

static __device__ void restir_temporal_shift_0(uint3  workgroup_id_2, uint local_invocation_index_2)
{
    uint _S1102 = queuedShift_0(workgroup_id_2, local_invocation_index_2);
    bool _S1103 = _S1102 != 4294967295U;
    if(_S1103)
    {
        uint2  _S1104 = make_uint2 (_S1102, _S1102 >> 14U) & make_uint2 (16383U);
        int2  _S1105 = make_int2 ((int)_S1104.x, (int)_S1104.y);
        int2  _S1106 = storedNeighbor_0(_S1105);
        uint _S1107 = _S1102 >> 28U;
        Shift _S1108 = temporalShiftAt_0(_S1105, _S1106, _S1107);
        fcptStoreTemporalShift((_S1105), (_S1107), (make_uint4 (asuint_1(_S1108.f).x, asuint_1(_S1108.f).y, asuint_1(_S1108.f).z, (F32_asuint((_S1108.jac))))));
    }
    return;
}

static __device__ float interpolate_0(float a_8, float b_5, float t_10)
{
    return a_8 + (b_5 - a_8) * t_10;
}

static __device__ void restir_temporal_0(uint3  global_invocation_id_1)
{
    uint2  _S1109 = uint2 {global_invocation_id_1.x, global_invocation_id_1.y};
    int2  _S1110 = make_int2 ((int)_S1109.x, (int)_S1109.y);
    float3  _S1111 = make_float3 (0.0f);
    float2  _S1112 = make_float2 (0.0f);
    FKHit _S1113 = Hit_x24init_0(_S1112, 0U, 0U, 0U, 0.0f);
    Domain _S1114 = Domain_x24init_0(_S1111, _S1111, &_S1113, 0.0f, 0.0f, _S1112);
    Domain dom_6 = _S1114;
    bool _S1115 = (fcptCurrentDomain((_S1110), (&dom_6)));
    bool _S1116 = !_S1115;
    if(_S1116)
    {
        Reservoir _S1117 = (Reservoir{});
        fcptStoreReservoirTemporal((_S1110), (_S1117), ((&dom_6)->hit));
        return;
    }
    Reservoir _S1118 = (fcptLoadReservoirInitial((_S1110)));
    bool _S1119 = (fcptTemporalQueued());
    bool _S1120 = (fcptSceneUnchanged());
    bool _S1121;
    if(_S1120)
    {
        _S1121 = true;
    }
    else
    {
        _S1121 = !_S1119;
    }
    int2  _S1122;
    if(_S1121)
    {
        int2  _S1123 = sampleNeighbor_0(_S1110, _S1118.seed);
        _S1122 = _S1123;
    }
    else
    {
        int2  _S1124 = storedNeighbor_0(_S1110);
        _S1122 = _S1124;
    }
    bool _S1125 = (_S1122.x) >= int(0);
    Reservoir r_7;
    if(_S1125)
    {
        Reservoir _S1126 = (fcptLoadReservoirPrevious((_S1122)));
        float _S1127 = (F32_min((_S1126.c), (20.0f)));
        uint _S1128 = (fcptRestirDecorrelation());
        bool _S1129 = _S1128 == 1U;
        float c_t_0;
        if(_S1129)
        {
            uint4  _S1130 = (fcptDuplication((_S1122)));
            float _S1131 = (U32_asfloat((_S1130.x)));
            float _S1132 = interpolate_0(20.0f, 1.0f, (F32_pow((_S1131), (0.10000000149011612f))));
            float _S1133 = (F32_min((_S1126.c), (_S1132)));
            c_t_0 = _S1133;
        }
        else
        {
            c_t_0 = _S1127;
        }
        bool _S1134 = (fcptSceneUnchanged());
        float4  _S1135 = make_float4 (_S1126.f.x, _S1126.f.y, _S1126.f.z, 1.0f);
        bool _S1136 = !_S1134;
        if(_S1136)
        {
            _S1121 = _S1119;
        }
        else
        {
            _S1121 = false;
        }
        float4  to_current_0;
        if(_S1121)
        {
            uint4  _S1137 = (fcptTemporalShift((_S1110), (0U)));
            float4  _S1138 = asfloat_0(_S1137);
            to_current_0 = _S1138;
        }
        else
        {
            if(_S1136)
            {
                _S1121 = !_S1119;
            }
            else
            {
                _S1121 = false;
            }
            if(_S1121)
            {
                Shift _S1139 = temporalShiftAt_0(_S1110, _S1122, 0U);
                float4  _S1140 = make_float4 (_S1139.f.x, _S1139.f.y, _S1139.f.z, _S1139.jac);
                to_current_0 = _S1140;
            }
            else
            {
                to_current_0 = _S1135;
            }
        }
        Domain own_1 = _S1114;
        if(_S1134)
        {
            _S1121 = true;
        }
        else
        {
            bool _S1141 = (fcptPreviousScenes());
            bool _S1142 = !_S1141;
            if(_S1142)
            {
                _S1121 = (_S1118.w) > 0.0f;
            }
            else
            {
                _S1121 = false;
            }
            if(_S1121)
            {
                bool _S1143 = (fcptStoredDomainInitial((_S1110), (_S1118.seed), (&own_1)));
                _S1121 = _S1143;
            }
            else
            {
                _S1121 = false;
            }
            if(_S1121)
            {
                Domain _S1144 = (fcptPreviousDomain((_S1122), (_S1118.seed)));
                Domain _S1145 = _S1144;
                Domain _S1146 = own_1;
                bool _S1147 = sameDomain_0(&_S1145, &_S1146);
                _S1121 = _S1147;
            }
            else
            {
                _S1121 = false;
            }
        }
        float4  _S1148 = make_float4 (_S1118.f.x, _S1118.f.y, _S1118.f.z, 1.0f);
        bool _S1149 = !_S1121;
        if(_S1149)
        {
            _S1121 = _S1119;
        }
        else
        {
            _S1121 = false;
        }
        float4  to_previous_0;
        if(_S1121)
        {
            uint4  _S1150 = (fcptTemporalShift((_S1110), (1U)));
            float4  _S1151 = asfloat_0(_S1150);
            to_previous_0 = _S1151;
        }
        else
        {
            if(_S1149)
            {
                _S1121 = !_S1119;
            }
            else
            {
                _S1121 = false;
            }
            if(_S1121)
            {
                Shift _S1152 = temporalShiftAt_0(_S1110, _S1122, 1U);
                float4  _S1153 = make_float4 (_S1152.f.x, _S1152.f.y, _S1152.f.z, _S1152.jac);
                to_previous_0 = _S1153;
            }
            else
            {
                to_previous_0 = _S1148;
            }
        }
        float _S1154 = resamplingTarget(_S1118.f);
        float _S1155 = resamplingTarget(_S1126.f);
        Selection _S1156 = (Selection{});
        Selection sel_7 = _S1156;
        uint _S1157 = (fcptFrame());
        uint _S1158 = hash(_S1157);
        uint _S1159 = global_invocation_id_1.x;
        uint2  _S1160 = (fcptRenderSize());
        uint _S1161 = stream(_S1158, _S1159 + _S1160.x * global_invocation_id_1.y);
        uint _S1162 = stream(_S1161, 194U);
        (&sel_7)->random_state = _S1162;
        float _S1163 = _S1118.c * _S1154;
        float4  _S1164 = to_previous_0;
        float _S1165 = resamplingTarget(float3 {_S1164.x, _S1164.y, _S1164.z});
        float _S1166 = _S1163 / (_S1163 + c_t_0 * _S1165);
        float _S1167 = c_t_0 * _S1155;
        float4  _S1168 = to_current_0;
        float3  _S1169 = float3 {_S1168.x, _S1168.y, _S1168.z};
        float _S1170 = resamplingTarget(_S1169);
        float _S1171 = _S1167 / (_S1167 + _S1118.c * _S1170);
        float2  _S1172 = make_float2 (_S1166, _S1171);
        offerShifted(&sel_7, _S1118, Shift_x24init_0(_S1118.f, 1.0f), _S1166);
        offerShifted(&sel_7, _S1126, Shift_x24init_0(_S1169, to_current_0.w), _S1171);
        Reservoir _S1173 = finalize(sel_7, _S1118.c + c_t_0);
        r_7 = _S1173;
    }
    else
    {
        r_7 = _S1118;
    }
    fcptStoreReservoirTemporal((_S1110), (r_7), ((&dom_6)->hit));
    return;
}

__device__ uint noiseOrigin(uint2  p_15, uint k_1)
{
    uint _S1174 = ((p_15.x) >> 11U) | (((p_15.y) >> 11U) << 4U);
    uint _S1175 = 8192U + (k_1 >> 10U) + (_S1174 << 20U);
    uint _S1176 = (fkBlueNoiseSize());
    uint2  _S1177 = noiseOffset(_S1175, _S1176);
    uint2  _S1178 = (p_15 + _S1177) & make_uint2 (2047U);
    return ((_S1178.x) | ((_S1178.y) << 11U)) | ((k_1 & 1023U) << 22U);
}

__device__ uint wavelengthStratum(uint pixel_0, uint n_9)
{
    uint _S1179 = stream(pixel_0, 512U);
    return (_S1179 + n_9 * 2654435769U) >> 25U;
}

static __device__ void restir_initial_0(uint3  global_invocation_id_2)
{
    uint2  _S1180 = uint2 {global_invocation_id_2.x, global_invocation_id_2.y};
    int2  _S1181 = make_int2 ((int)_S1180.x, (int)_S1180.y);
    float3  _S1182 = make_float3 (0.0f);
    float2  _S1183 = make_float2 (0.0f);
    FKHit _S1184 = Hit_x24init_0(_S1183, 0U, 0U, 0U, 0.0f);
    Domain _S1185 = Domain_x24init_0(_S1182, _S1182, &_S1184, 0.0f, 0.0f, _S1183);
    Domain dom_7 = _S1185;
    bool _S1186 = (fcptCurrentDomain((_S1181), (&dom_7)));
    bool _S1187 = !_S1186;
    if(_S1187)
    {
        Reservoir _S1188 = (Reservoir{});
        fcptStoreReservoirInitial((_S1181), (_S1188), ((&dom_7)->hit));
        return;
    }
    uint _S1189 = global_invocation_id_2.x;
    uint2  _S1190 = (fcptRenderSize());
    uint _S1191 = _S1189 + _S1190.x * global_invocation_id_2.y;
    uint _S1192 = (fcptFrame());
    uint _S1193 = hash(_S1192);
    uint _S1194 = stream(_S1193, _S1191);
    Selection _S1195 = (Selection{});
    Selection initial_0 = _S1195;
    uint _S1196 = stream(_S1194, 193U);
    (&initial_0)->random_state = _S1196;
    bool _S1197 = (fcptRestirUsed());
    bool _S1198 = !_S1197;
    (&initial_0)->sums = _S1198;
    uint _S1199 = stream(_S1194, 0U);
    (&(&initial_0)->r)->seed = _S1199;
    FKHit _S1200 = (&dom_7)->hit;
    uint _S1201 = (fcptSamples());
    float _S1202 = 1.0f / float(_S1201);
    FKHit hit_2 = _S1200;
    uint i_20 = 0U;
    float3  seen_1 = _S1182;
    for(;;)
    {
        uint _S1203 = (fcptSamples());
        if(i_20 < _S1203)
        {
        }
        else
        {
            break;
        }
        Reservoir _S1204 = (Reservoir{});
        Reservoir r_8 = _S1204;
        uint _S1205 = (fcptFrame());
        uint _S1206 = (fcptSamples());
        uint _S1207 = _S1205 * _S1206 + i_20;
        uint _S1208 = noiseOrigin(_S1180, _S1207);
        (&r_8)->seed = _S1208;
        uint _S1209 = insertBits_0(0U, 1U, 24U, 1U);
        uint _S1210 = wavelengthStratum(_S1191, _S1207);
        uint _S1211 = insertBits_0(_S1209, _S1210, 25U, 7U);
        (&r_8)->path = _S1211;
        Domain path_0 = dom_7;
        bool _S1212 = seedDomain_0(_S1181, (&r_8)->seed, &path_0);
        bool _S1213 = !_S1212;
        if(_S1213)
        {
            float3  _S1214 = (fcptMissed((_S1181), (path_0), (_S1202)));
            float3  seen_2 = seen_1 + _S1214;
            seen_1 = seen_2;
            uint i_21 = i_20 + 1U;
            i_20 = i_21;
            continue;
        }
        Domain _S1215 = path_0;
        Reservoir _S1216 = r_8;
        Shift _S1217 = passWalk_0(&_S1215, &_S1216, false, _S1202, &initial_0);
        bool _S1218 = ((&(&initial_0)->r)->seed) == ((&r_8)->seed);
        FKHit hit_3;
        if(_S1218)
        {
            FKHit _S1219 = (&path_0)->hit;
            hit_3 = _S1219;
        }
        else
        {
            hit_3 = hit_2;
        }
        hit_2 = hit_3;
        uint i_21 = i_20 + 1U;
        i_20 = i_21;
    }
    uint _S1220 = (fcptSamples());
    float3  seen_3 = seen_1 + (&initial_0)->glow / make_float3 (float(_S1220));
    float3  _S1221 = seen_3 + (&initial_0)->color;
    bool _S1222 = (&initial_0)->sums;
    float3  _S1223 = _slang_select(_S1222, _S1221,seen_3);
    fcptAddColor((_S1181), (make_float4 (_S1223.x, _S1223.y, _S1223.z, 1.0f)));
    Reservoir _S1224 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S1181), (_S1224), (hit_2));
    return;
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_2, float3  origin_5, float3  smooth_n_6, float3  start_5)
{
    NEEVertex _S1225;
    (&_S1225)->none = none_0;
    (&_S1225)->pdf = pdf_2;
    (&_S1225)->origin = origin_5;
    (&_S1225)->smooth_n = smooth_n_6;
    (&_S1225)->start = start_5;
    return _S1225;
}

static __device__ Vertex Vertex_x24init_0(bool rough_0, uint lobe_1, float pdf_3, float cos_0, bool inside_0)
{
    Vertex _S1226;
    (&_S1226)->rough = rough_0;
    (&_S1226)->lobe = lobe_1;
    (&_S1226)->pdf = pdf_3;
    (&_S1226)->cos = cos_0;
    (&_S1226)->inside = inside_0;
    return _S1226;
}

__device__ uint noiseAddress(uint origin_6, uint bounce_0)
{
    uint2  _S1227 = make_uint2 (origin_6 & 2047U, (origin_6 >> 11U) & 2047U);
    uint _S1228 = 64U + bounce_0 * 17U;
    uint _S1229 = (fkBlueNoiseSize());
    uint2  _S1230 = noiseOffset(_S1228, _S1229);
    uint2  _S1231 = (_S1227 + _S1230) & make_uint2 (2047U);
    return ((_S1231.x) | ((_S1231.y) << 11U)) | ((origin_6 >> 22U) << 22U);
}

static __device__ float3  exp_0(float3  x_22)
{
    float3  result_14;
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
        *_slang_vector_get_element_ptr(&result_14, i_22) = (F32_exp((_slang_vector_get_element(x_22, i_22))));
        i_22 = i_22 + int(1);
    }
    return result_14;
}

static __device__ float3  flightWeight_0(float3  scatter_0, float3  extinction_0, float distance_2, bool scatters_0)
{
    float3  _S1232 = exp_0(- scatter_0 * make_float3 (distance_2));
    float3  _S1233 = make_float3 (3.0f) * exp_0(- extinction_0 * make_float3 (distance_2));
    float3  _S1234 = _S1233 / make_float3 (_S1232.x + _S1232.y + _S1232.z);
    float3  _S1235 = scatter_0 * _S1233 / make_float3 (dot_0(scatter_0, _S1232));
    float3  _S1236 = _slang_select(scatters_0, _S1235,_S1234);
    return _S1236;
}

static __device__ uint arrivalLobe_0(uint b_6, uint prev_lobe_0)
{
    bool _S1237 = b_6 > 0U;
    uint _S1238 = _slang_select(_S1237, prev_lobe_0,3U);
    return _S1238;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_1, uint depth_2, uint lobe_2, bool surface_0, float length_2, float width_1, FKHit * own_2, bool fiber_0)
{
    ShadowContext _S1239;
    (&_S1239)->extinction_behind = extinction_behind_0;
    (&_S1239)->extinction_front = extinction_front_0;
    (&_S1239)->fillings = fillings_0;
    (&_S1239)->side = side_1;
    (&_S1239)->depth = depth_2;
    (&_S1239)->lobe = lobe_2;
    (&_S1239)->surface = surface_0;
    (&_S1239)->length = length_2;
    (&_S1239)->width = width_1;
    (&_S1239)->own = *own_2;
    (&_S1239)->fiber = fiber_0;
    return _S1239;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1240 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1240)
    {
        return 0.07957746833562851f;
    }
    float _S1241 = g_0 * g_0;
    float _S1242 = 1.0f + _S1241 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1241) * 0.25f * 0.31830987334251404f / (_S1242 * (F32_sqrt((_S1242))));
}

__device__ float survivalProbability(float3  throughput_1, float density_2)
{
    return (F32_min(((F32_max(((F32_max((throughput_1.x), ((F32_max((throughput_1.y), (throughput_1.z)))))) / density_2), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_4)
{
    float2  _S1243 = drawPair(random_state_4, 11U);
    float _S1244 = 1.0f - 2.0f * _S1243.x;
    float _S1245 = (F32_sqrt(((F32_max((1.0f - _S1244 * _S1244), (0.0f))))));
    float _S1246 = 6.28318548202514648f * _S1243.y;
    return make_float3 (_S1245 * (F32_cos((_S1246))), _S1245 * (F32_sin((_S1246))), _S1244);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_11, uint random_state_5, float * pdf_4)
{
    bool _S1247 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1247)
    {
        *pdf_4 = 0.07957746833562851f;
        float3  _S1248 = isotropic_0(random_state_5);
        return _S1248;
    }
    float2  _S1249 = drawPair(random_state_5, 11U);
    float _S1250 = g_1 * g_1;
    float _S1251 = 2.0f * g_1;
    float _S1252 = (1.0f - _S1250) / (1.0f - g_1 + _S1251 * _S1249.x);
    float _S1253 = clamp_0((1.0f + _S1250 - _S1252 * _S1252) / _S1251, -1.0f, 1.0f);
    float _S1254 = (F32_sqrt(((F32_max((1.0f - _S1253 * _S1253), (0.0f))))));
    float _S1255 = 6.28318548202514648f * _S1249.y;
    float _S1256 = phaseHG_0(g_1, _S1253);
    *pdf_4 = _S1256;
    float3  _S1257 = tangentToWorld(make_float3 (_S1254 * (F32_cos((_S1255))), _S1253, _S1254 * (F32_sin((_S1255)))), dir_11);
    float3  _S1258 = ((((_S1257)) * make_float3(rnorm3df(((_S1257)).x, ((_S1257)).y, ((_S1257)).z))));
    return _S1258;
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_2, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_1, float3  absorption_0, float3  specular_tint_1, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_1, float velvet_0, float3  toon_2, float dispersion_0, float coat_3, float coat_roughness_0, float coat_ior_0, float3  coat_tint_0, float3  coat_normal_0)
{
    BSDFMaterial _S1259;
    (&_S1259)->albedo = albedo_2;
    (&_S1259)->emissive = emissive_1;
    (&_S1259)->roughness = roughness_0;
    (&_S1259)->metallic = metallic_0;
    (&_S1259)->transmission = transmission_0;
    (&_S1259)->ior = ior_1;
    (&_S1259)->absorption = absorption_0;
    (&_S1259)->specular_tint = specular_tint_1;
    (&_S1259)->specular_level = specular_level_0;
    (&_S1259)->translucent = translucent_0;
    (&_S1259)->sheen = sheen_2;
    (&_S1259)->sheen_roughness = sheen_roughness_0;
    (&_S1259)->anisotropy = anisotropy_0;
    (&_S1259)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1259)->tangent = tangent_1;
    (&_S1259)->velvet = velvet_0;
    (&_S1259)->toon = toon_2;
    (&_S1259)->dispersion = dispersion_0;
    (&_S1259)->coat = coat_3;
    (&_S1259)->coat_roughness = coat_roughness_0;
    (&_S1259)->coat_ior = coat_ior_0;
    (&_S1259)->coat_tint = coat_tint_0;
    (&_S1259)->coat_normal = coat_normal_0;
    return _S1259;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1260;
    (&_S1260)->scatter = scatter_1;
    (&_S1260)->extinction = extinction_1;
    (&_S1260)->g = g_2;
    return _S1260;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_7, float3  geometry_n_5, float geometry_offset_4, BSDFMaterial * material_14, bool skip_0, uint random_state_6, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_1, uint closure_offset_0, uint closure_count_0)
{
    FKSurface _S1261;
    (&_S1261)->smooth_n = smooth_n_7;
    (&_S1261)->geometry_n = geometry_n_5;
    (&_S1261)->geometry_offset = geometry_offset_4;
    (&_S1261)->material = *material_14;
    (&_S1261)->skip = skip_0;
    (&_S1261)->random_state = random_state_6;
    (&_S1261)->coverage = coverage_0;
    (&_S1261)->encloses = encloses_0;
    (&_S1261)->volume = *volume_0;
    (&_S1261)->fills = fills_0;
    (&_S1261)->hair = hair_1;
    (&_S1261)->closure_offset = closure_offset_0;
    (&_S1261)->closure_count = closure_count_0;
    return _S1261;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_1, float u_1)
{
    float _S1262 = surface_1->coverage;
    bool _S1263 = u_1 < _S1262;
    if(_S1263)
    {
        return *surface_1;
    }
    float3  _S1264 = make_float3 (0.0f);
    float3  _S1265 = make_float3 (1.0f);
    BSDFMaterial _S1266 = Material_x24init_0(_S1264, _S1264, 0.0f, 0.0f, 0.0f, 0.0f, _S1264, _S1265, 1.0f, _S1264, _S1264, 0.5f, 0.0f, 0.0f, _S1264, 0.0f, _S1264, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1265, _S1264);
    BSDFMaterial material_15 = _S1266;
    (&material_15)->albedo = _S1265;
    (&material_15)->emissive = (&surface_1->material)->emissive;
    (&material_15)->transmission = 1.0f;
    (&material_15)->ior = 1.0f;
    (&material_15)->absorption = (&surface_1->material)->absorption;
    FKSurface through_2 = *surface_1;
    (&through_2)->material = material_15;
    return through_2;
}

__device__ float facingSign(float transmission_1, float3  face_0, float3  direction_0)
{
    bool _S1267 = transmission_1 > 0.0f;
    bool _S1268;
    if(_S1267)
    {
        _S1268 = true;
    }
    else
    {
        _S1268 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1269 = _slang_select(_S1268, 1.0f,-1.0f);
    return _S1269;
}

static __device__ bool arrivesBehind_0(float3  dir_12, float3  n_10)
{
    return (dot_0(dir_12, n_10)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_2, float3  dir_13)
{
    float3  _S1270 = surface_2->geometry_n;
    float _S1271 = facingSign((&surface_2->material)->transmission, surface_2->geometry_n, dir_13);
    FKSurface faced_0 = *surface_2;
    float3  _S1272 = surface_2->smooth_n * make_float3 (_S1271);
    (&faced_0)->smooth_n = _S1272;
    float3  _S1273 = _S1270 * make_float3 (_S1271);
    (&faced_0)->geometry_n = _S1273;
    return faced_0;
}

static __device__ float3  log_0(float3  x_23)
{
    float3  result_15;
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
        *_slang_vector_get_element_ptr(&result_15, i_23) = (F32_log((_slang_vector_get_element(x_23, i_23))));
        i_23 = i_23 + int(1);
    }
    return result_15;
}

__device__ float3  beerLambert(float distance_3, float3  absorption_1)
{
    float3  _S1274 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_3) * log_0(_S1274));
}

__device__ bool dispersive(BSDFMaterial material_16)
{
    bool _S1275 = (material_16.dispersion) > 0.0f;
    bool _S1276;
    if(_S1275)
    {
        _S1276 = (material_16.ior) != 1.0f;
    }
    else
    {
        _S1276 = false;
    }
    return _S1276;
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
        uint _S1277 = (low_1 + high_1 + 1U) / 2U;
        bool _S1278 = (WAVELENGTH_CDF_0[_S1277]) <= u_2;
        if(_S1278)
        {
            low_1 = _S1277;
        }
        else
        {
            uint _S1279 = _S1277 - 1U;
            high_1 = _S1279;
        }
    }
    uint _S1280 = low_1;
    float _S1281 = WAVELENGTH_CDF_0[low_1 + 1U] - WAVELENGTH_CDF_0[low_1];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_1) + (u_2 - WAVELENGTH_CDF_0[_S1280]) / _S1281), _S1281 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_3)
{
    float _S1282 = clamp_0((wavelength_3 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1283 = (U32_min((uint(_S1282)), (79U)));
    uint _S1284 = 3U * _S1283;
    float3  _S1285 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1284], WAVELENGTH_WEIGHTS_0[_S1284 + 1U], WAVELENGTH_WEIGHTS_0[_S1284 + 2U]);
    float3  _S1286 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1284 + 3U], WAVELENGTH_WEIGHTS_0[_S1284 + 4U], WAVELENGTH_WEIGHTS_0[_S1284 + 5U]);
    return _S1285 + (_S1286 - _S1285) * make_float3 (_S1282 - float(_S1283));
}

__device__ BSDFMaterial atWavelength(BSDFMaterial material_17, float wavelength_4)
{
    BSDFMaterial at_0 = material_17;
    float _S1287 = upsample(material_17.albedo, wavelength_4);
    float3  _S1288 = make_float3 (_S1287);
    (&at_0)->albedo = _S1288;
    float _S1289 = upsample(material_17.emissive, wavelength_4);
    float3  _S1290 = make_float3 (_S1289);
    (&at_0)->emissive = _S1290;
    float _S1291 = upsample(material_17.absorption, wavelength_4);
    float3  _S1292 = make_float3 (_S1291);
    (&at_0)->absorption = _S1292;
    float _S1293 = upsample(material_17.specular_tint, wavelength_4);
    float3  _S1294 = make_float3 (_S1293);
    (&at_0)->specular_tint = _S1294;
    float _S1295 = upsample(material_17.translucent, wavelength_4);
    float3  _S1296 = make_float3 (_S1295);
    (&at_0)->translucent = _S1296;
    float _S1297 = upsample(material_17.sheen, wavelength_4);
    float3  _S1298 = make_float3 (_S1297);
    (&at_0)->sheen = _S1298;
    float _S1299 = upsample(material_17.coat_tint, wavelength_4);
    float3  _S1300 = make_float3 (_S1299);
    (&at_0)->coat_tint = _S1300;
    return at_0;
}

__device__ BSDFMaterial pathMaterial(BSDFMaterial material_18, float wavelength_5)
{
    BSDFMaterial _S1301;
    if(wavelength_5 > 0.0f)
    {
        BSDFMaterial _S1302 = atWavelength(material_18, wavelength_5);
        _S1301 = _S1302;
    }
    else
    {
        _S1301 = material_18;
    }
    return _S1301;
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_19)
{
    float _S1303 = rgb_to_greyscale(material_19->translucent);
    return _S1303 > 0.0f;
}

__device__ float dispersedIor(float ior_2, float dispersion_1, float wavelength_6)
{
    bool _S1304 = !(dispersion_1 > 0.0f);
    if(_S1304)
    {
        return ior_2;
    }
    float _S1305 = (ior_2 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    return ior_2 + _S1305 * (1.0f / (wavelength_6 * wavelength_6) - 2.89662933349609375f);
}

__device__ float2  vertexEta(BSDFMaterial material_20, float n_dot_v_0)
{
    bool _S1306 = n_dot_v_0 < 0.0f;
    float _S1307 = _slang_select(_S1306, material_20.ior,1.0f);
    float _S1308 = _slang_select(_S1306, 1.0f,material_20.ior);
    return make_float2 (_S1307, _S1308);
}

__device__ float2  wavelengthEta(BSDFMaterial material_21, float n_dot_v_1, float wavelength_7)
{
    BSDFMaterial refractive_0 = material_21;
    bool _S1309 = wavelength_7 > 0.0f;
    if(_S1309)
    {
        float _S1310 = dispersedIor(material_21.ior, material_21.dispersion, wavelength_7);
        (&refractive_0)->ior = _S1310;
    }
    float2  _S1311 = vertexEta(refractive_0, n_dot_v_1);
    return _S1311;
}

static __device__ Facets Facets_x24init_0(float3  h_4, float3  coat_h_3)
{
    Facets _S1312;
    (&_S1312)->h = h_4;
    (&_S1312)->coat_h = coat_h_3;
    return _S1312;
}

static __device__ float unshared_0(float x_24)
{
    return x_24;
}

__device__ float3  sampleGGXVNDF(float3  Ve_0, float alpha_5, float U1_0, float U2_0)
{
    float3  _S1313 = make_float3 (alpha_5 * Ve_0.x, alpha_5 * Ve_0.y, Ve_0.z);
    float3  _S1314 = ((((_S1313)) * make_float3(rnorm3df(((_S1313)).x, ((_S1313)).y, ((_S1313)).z))));
    float _S1315 = _S1314.x;
    float _S1316 = _S1314.y;
    float _S1317 = _S1315 * _S1315 + _S1316 * _S1316;
    float3  _S1318 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S1319 = make_float3 (- _S1316, _S1315, 0.0f);
    float _S1320 = (rsqrtf((_S1317)));
    float3  _S1321 = _S1319 * make_float3 (_S1320);
    bool _S1322 = _S1317 > 0.0f;
    float3  _S1323 = _slang_select(_S1322, _S1321,_S1318);
    float3  _S1324 = cross_0(_S1314, _S1323);
    float _S1325 = (F32_sqrt((U1_0)));
    float _S1326 = 6.28318548202514648f * U2_0;
    float _S1327 = _S1325 * (F32_cos((_S1326)));
    float t2_1 = _S1325 * (F32_sin((_S1326)));
    float _S1328 = 0.5f * (1.0f + _S1314.z);
    float t2_2 = (1.0f - _S1328) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S1327 * _S1327)))))) + _S1328 * t2_1;
    float3  _S1329 = make_float3 (_S1327) * _S1323 + make_float3 (t2_2) * _S1324;
    float _S1330 = unshared_0(_S1327);
    float _S1331 = unshared_0(_S1327);
    float3  _S1332 = _S1329 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S1330 * _S1331 - t2_2 * t2_2))))))) * _S1314;
    float3  _S1333 = make_float3 (alpha_5 * _S1332.x, alpha_5 * _S1332.y, (F32_max((0.0f), (_S1332.z))));
    float3  _S1334 = ((((_S1333)) * make_float3(rnorm3df(((_S1333)).x, ((_S1333)).y, ((_S1333)).z))));
    return _S1334;
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_8, float3  n_i_10, float alpha_6, AnisotropicFrame frame_4, uint * random_state_7, uint first_2)
{
    float2  _S1335 = drawPair(*random_state_7, first_2);
    bool _S1336 = !((frame_4.alphas.x) > 0.0f);
    float3  tangent_2;
    float2  alphas_3;
    if(_S1336)
    {
        float3  a_9 = make_float3 (0.0f, 1.0f, 0.0f);
        bool _S1337 = (F32_abs((dot_0(n_i_10, a_9)))) > 0.9999847412109375f;
        if(_S1337)
        {
            float3  _S1338 = make_float3 (1.0f, 0.0f, 0.0f);
            tangent_2 = _S1338;
        }
        else
        {
            tangent_2 = a_9;
        }
        float3  _S1339 = cross_0(n_i_10, tangent_2);
        float3  _S1340 = ((((_S1339)) * make_float3(rnorm3df(((_S1339)).x, ((_S1339)).y, ((_S1339)).z))));
        float2  _S1341 = make_float2 (alpha_6);
        tangent_2 = _S1340;
        alphas_3 = _S1341;
    }
    else
    {
        tangent_2 = frame_4.tangent;
        alphas_3 = frame_4.alphas;
    }
    float3  _S1342 = anisotropicLocal(v_8, tangent_2, n_i_10);
    float _S1343 = alphas_3.x;
    float _S1344 = alphas_3.y;
    float3  _S1345 = sampleGGXVNDF(make_float3 (_S1343 * _S1342.x, _S1344 * _S1342.y, _S1342.z), 1.0f, _S1335.x, _S1335.y);
    float3  _S1346 = make_float3 (_S1343 * _S1345.x, _S1344 * _S1345.y, _S1345.z);
    float3  _S1347 = ((((_S1346)) * make_float3(rnorm3df(((_S1346)).x, ((_S1346)).y, ((_S1346)).z))));
    return make_float3 (_S1347.x) * tangent_2 + make_float3 (_S1347.y) * cross_0(n_i_10, tangent_2) + make_float3 (_S1347.z) * n_i_10;
}

__device__ __forceinline__ float3  coatHalf(float3  v_9, CoatFrame coat_frame_4, uint random_state_8)
{
    bool _S1348 = !((dot_0(coat_frame_4.normal, v_9)) > 0.0f);
    if(_S1348)
    {
        return make_float3 (0.0f);
    }
    uint state_2 = random_state_8;
    float3  _S1349 = sampleHalfVector(v_9, coat_frame_4.normal, coat_frame_4.alpha, AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f)), &state_2, 1U);
    return _S1349;
}

__device__ __forceinline__ Facets drawFacets(float3  in_dir_6, float3  n_11, BSDFMaterial material_22, uint random_state_9)
{
    float3  _S1350 = negate_0(in_dir_6);
    float _S1351 = sign_0(dot_0(n_11, _S1350));
    float3  _S1352 = n_11 * make_float3 (_S1351);
    uint state_3 = random_state_9;
    float _S1353 = material_22.roughness;
    float _S1354 = _S1353 * _S1353;
    AnisotropicFrame _S1355 = anisotropicFrame(material_22, _S1352);
    float3  _S1356 = sampleHalfVector(_S1350, _S1352, _S1354, _S1355, &state_3, 0U);
    CoatFrame _S1357 = coatFrame(material_22, _S1352);
    float3  _S1358 = coatHalf(_S1350, _S1357, random_state_9);
    return Facets_x24init_0(_S1356, _S1358);
}

static __device__ ClosurePair ClosurePair_x24init_0(BSDFMaterial * a_10, BSDFMaterial * b_7, float wa_0, float wb_0)
{
    ClosurePair _S1359;
    (&_S1359)->a = *a_10;
    (&_S1359)->b = *b_7;
    (&_S1359)->wa = wa_0;
    (&_S1359)->wb = wb_0;
    return _S1359;
}

__device__ bool neeDecision(BSDFMaterial material_23, float n_dot_v_2, float eta_i_5, float eta_o_4)
{
    float _S1360 = fresnel((F32_abs((n_dot_v_2))), eta_i_5, eta_o_4);
    float3  _S1361 = mix_0(make_float3 (_S1360), material_23.albedo, material_23.metallic);
    float _S1362 = rgb_to_greyscale(_S1361);
    float _S1363 = (F32_max(((1.0f - _S1362) * (1.0f - material_23.metallic) * (1.0f - material_23.transmission)), (0.0f)));
    bool _S1364 = _S1363 > 0.03999999910593033f;
    bool _S1365;
    if(_S1364)
    {
        _S1365 = true;
    }
    else
    {
        _S1365 = (material_23.roughness) > 0.10000000149011612f;
    }
    return _S1365;
}

__device__ bool closuresNEE(uint offset_2, uint count_5, float wavelength_8, float n_dot_v_3, float eta_i_6, float eta_o_5)
{
    bool nee_0 = false;
    uint k_2 = 0U;
    for(;;)
    {
        if(k_2 < count_5)
        {
        }
        else
        {
            break;
        }
        if(nee_0)
        {
            nee_0 = true;
        }
        else
        {
            BSDFMaterial _S1366 = (fkClosureMaterial((offset_2), (k_2)));
            BSDFMaterial _S1367 = pathMaterial(_S1366, wavelength_8);
            bool _S1368 = neeDecision(_S1367, n_dot_v_3, eta_i_6, eta_o_5);
            nee_0 = _S1368;
        }
        uint k_3 = k_2 + 1U;
        k_2 = k_3;
    }
    return nee_0;
}

struct MediumSides
{
    FKMedium behind;
    FKMedium front;
    uint2  fillings;
    float3  face;
};

static __device__ MediumSides MediumSides_x24init_0(FKMedium * behind_1, FKMedium * front_0, uint2  fillings_1, float3  face_1)
{
    MediumSides _S1369;
    (&_S1369)->behind = *behind_1;
    (&_S1369)->front = *front_0;
    (&_S1369)->fillings = fillings_1;
    (&_S1369)->face = face_1;
    return _S1369;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_3, FKMedium * medium_0, uint filling_0, float3  dir_14, FKMedium * outside_0)
{
    float3  _S1370 = surface_3->geometry_n;
    MediumSides _S1371 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_3->geometry_n);
    MediumSides sides_0 = _S1371;
    bool _S1372 = surface_3->encloses;
    if(_S1372)
    {
        (&sides_0)->behind = surface_3->volume;
        *&((&(&sides_0)->fillings)->x) = surface_3->fills;
        bool _S1373 = (dot_0(dir_14, _S1370)) > 0.0f;
        if(_S1373)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_4, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_15, uint depth_3, uint lobe_3, float length_3, float width_2, FKHit * own_3, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1374 = surface_4->geometry_n;
    ShadowContext _S1375 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_4->geometry_n, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
    bool _S1376 = surface_4->encloses;
    ShadowContext context_4;
    if(_S1376)
    {
        FKSurface faced_1 = *surface_4;
        float3  _S1377 = - _S1374;
        float3  _S1378 = _slang_select(turned_0, _S1377,_S1374);
        (&faced_1)->geometry_n = _S1378;
        FKMedium _S1379 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1380 = faced_1;
        FKMedium _S1381 = _S1379;
        MediumSides _S1382 = mediumSides_0(&_S1380, &_S1381, filling_1, dir_15, outside_1);
        ShadowContext _S1383 = ShadowContext_x24init_0(_S1382.behind.extinction, _S1382.front.extinction, _S1382.fillings, _S1374, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
        if(turned_0)
        {
            uint2  _S1384 = _S1382.fillings;
            ShadowContext _S1385 = ShadowContext_x24init_0(_S1382.front.extinction, _S1382.behind.extinction, uint2 {_S1384.y, _S1384.x}, _S1374, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
            context_4 = _S1385;
        }
        else
        {
            context_4 = _S1383;
        }
    }
    else
    {
        context_4 = _S1375;
    }
    return context_4;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_7, float3  out_dir_2, float3  n_12, float eta_i_7, float eta_o_6)
{
    float3  _S1386 = negate_0(in_dir_7);
    float3  _S1387 = negate_0(make_float3 (eta_i_7) * _S1386 + make_float3 (eta_o_6) * out_dir_2);
    float3  _S1388 = ((((_S1387)) * make_float3(rnorm3df(((_S1387)).x, ((_S1387)).y, ((_S1387)).z))));
    float _S1389 = sign_0(dot_0(n_12, _S1386));
    float _S1390 = sign_0(dot_0(_S1387, n_12 * make_float3 (_S1389)));
    return _S1388 * make_float3 (_S1390);
}

static __device__ float3  closuresLight2_0(float3  in_dir_8, TreeSample * light_2, float3  smooth_n_8, float3  geometry_n_6, ClosurePair * pair_0, uint random_state_10, float2  eta_3, bool competing_1)
{
    uint i_24;
    float3  f_7;
    float density_3;
    float3  _S1391 = light_2->dir;
    float _S1392 = eta_3.x;
    float _S1393 = eta_3.y;
    bool _S1394 = (dot_0(geometry_n_6, - in_dir_8) * dot_0(geometry_n_6, light_2->dir)) <= 0.0f;
    for(;;)
    {
        float _S1395 = pair_0->wa;
        float _S1396 = pair_0->wb;
        float _S1397 = pair_0->wa + pair_0->wb;
        float3  _S1398 = reflectedHalf(in_dir_8, _S1391);
        float3  _S1399 = refractedHalf(in_dir_8, _S1391, smooth_n_8, _S1392, _S1393);
        float3  _S1400 = _slang_select(_S1394, _S1399,_S1398);
        float3  f_8 = make_float3 (0.0f);
        BSDFMaterial _S1401 = pair_0->a;
        for(;;)
        {
            Facets _S1402 = drawFacets(in_dir_8, smooth_n_8, _S1401, random_state_10);
            float3  _S1403 = reflectedHalf(in_dir_8, _S1391);
            float3  _S1404 = _S1402.coat_h;
            bool _S1405 = (dot_0(_S1404, _S1404)) > 0.0f;
            float3  _S1406 = _slang_select(_S1405, _S1403,f_8);
            FixedArray<float3 , 6>  throughputs_1;
            FixedArray<float, 6>  pdfs_2;
            BSDF(in_dir_8, _S1391, smooth_n_8, _S1401, _S1392, _S1393, _S1394, Facets_x24init_0(_S1400, _S1406), &throughputs_1, &pdfs_2);
            i_24 = 0U;
            f_7 = f_8;
            density_3 = 0.0f;
            for(;;)
            {
                if(i_24 < 6U)
                {
                }
                else
                {
                    break;
                }
                float3  f_9 = f_7 + make_float3 (_S1395) * throughputs_1[i_24] * make_float3 (pdfs_2[i_24]);
                float density_4 = density_3 + _S1395 / _S1397 * pdfs_2[i_24];
                uint i_25 = i_24 + 1U;
                i_24 = i_25;
                f_7 = f_9;
                density_3 = density_4;
            }
            break;
        }
        BSDFMaterial _S1407 = pair_0->b;
        for(;;)
        {
            Facets _S1408 = drawFacets(in_dir_8, smooth_n_8, _S1407, random_state_10);
            float3  _S1409 = reflectedHalf(in_dir_8, _S1391);
            float3  _S1410 = _S1408.coat_h;
            bool _S1411 = (dot_0(_S1410, _S1410)) > 0.0f;
            float3  _S1412 = _slang_select(_S1411, _S1409,f_8);
            FixedArray<float3 , 6>  throughputs_2;
            FixedArray<float, 6>  pdfs_3;
            BSDF(in_dir_8, _S1391, smooth_n_8, _S1407, _S1392, _S1393, _S1394, Facets_x24init_0(_S1400, _S1412), &throughputs_2, &pdfs_3);
            i_24 = 0U;
            for(;;)
            {
                if(i_24 < 6U)
                {
                }
                else
                {
                    break;
                }
                float3  f_10 = f_7 + make_float3 (_S1396) * throughputs_2[i_24] * make_float3 (pdfs_3[i_24]);
                float density_5 = density_3 + _S1396 / _S1397 * pdfs_3[i_24];
                uint i_26 = i_24 + 1U;
                i_24 = i_26;
                f_7 = f_10;
                density_3 = density_5;
            }
            break;
        }
        break;
    }
    float3  _S1413 = f_7 * light_2->radiance;
    float _S1414 = light_2->density;
    float _S1415 = light_2->density * light_2->density;
    float _S1416 = _S1415 / (_S1415 + density_3 * density_3);
    bool _S1417;
    if(competing_1)
    {
        _S1417 = _S1414 != 0.0f;
    }
    else
    {
        _S1417 = false;
    }
    float _S1418 = _slang_select(_S1417, _S1416,1.0f);
    return _S1413 * make_float3 (_S1418);
}

__device__ float3  closuresBSDF(float3  in_dir_9, float3  out_dir_3, float3  n_13, uint offset_3, uint count_6, float wavelength_9, float eta_i_8, float eta_o_7, bool refracted_6, uint random_state_11, float * density_6)
{
    uint k_4 = 0U;
    float total_0 = 0.0f;
    for(;;)
    {
        if(k_4 < count_6)
        {
        }
        else
        {
            break;
        }
        float _S1419 = (fkClosureWeight((offset_3), (k_4)));
        float total_1 = total_0 + _S1419;
        uint k_5 = k_4 + 1U;
        k_4 = k_5;
        total_0 = total_1;
    }
    float3  _S1420 = reflectedHalf(in_dir_9, out_dir_3);
    float3  _S1421 = refractedHalf(in_dir_9, out_dir_3, n_13, eta_i_8, eta_o_7);
    float3  _S1422 = _slang_select(refracted_6, _S1421,_S1420);
    float3  _S1423 = make_float3 (0.0f);
    *density_6 = 0.0f;
    k_4 = 0U;
    float3  f_11 = _S1423;
    for(;;)
    {
        if(k_4 < count_6)
        {
        }
        else
        {
            break;
        }
        BSDFMaterial _S1424 = (fkClosureMaterial((offset_3), (k_4)));
        BSDFMaterial _S1425 = pathMaterial(_S1424, wavelength_9);
        float _S1426 = (fkClosureWeight((offset_3), (k_4)));
        for(;;)
        {
            Facets _S1427 = drawFacets(in_dir_9, n_13, _S1425, random_state_11);
            float3  _S1428 = reflectedHalf(in_dir_9, out_dir_3);
            float3  _S1429 = _S1427.coat_h;
            bool _S1430 = (dot_0(_S1429, _S1429)) > 0.0f;
            float3  _S1431 = _slang_select(_S1430, _S1428,_S1423);
            FixedArray<float3 , 6>  throughputs_3;
            FixedArray<float, 6>  pdfs_4;
            BSDF(in_dir_9, out_dir_3, n_13, _S1425, eta_i_8, eta_o_7, refracted_6, Facets_x24init_0(_S1422, _S1431), &throughputs_3, &pdfs_4);
            uint i_27 = 0U;
            for(;;)
            {
                if(i_27 < 6U)
                {
                }
                else
                {
                    break;
                }
                float3  f_12 = f_11 + make_float3 (_S1426) * throughputs_3[i_27] * make_float3 (pdfs_4[i_27]);
                float _S1432 = *density_6 + _S1426 / total_0 * pdfs_4[i_27];
                *density_6 = _S1432;
                uint i_28 = i_27 + 1U;
                i_27 = i_28;
                f_11 = f_12;
            }
            break;
        }
        uint k_6 = k_4 + 1U;
        k_4 = k_6;
    }
    return f_11;
}

static __device__ float3  closuresLight_0(float3  in_dir_10, TreeSample * light_3, float3  smooth_n_9, float3  geometry_n_7, uint closure_offset_1, uint closure_count_1, uint random_state_12, float wavelength_10, float2  eta_4, bool competing_2)
{
    float3  _S1433 = light_3->dir;
    bool _S1434 = (dot_0(geometry_n_7, - in_dir_10) * dot_0(geometry_n_7, light_3->dir)) <= 0.0f;
    float density_7;
    float3  _S1435 = closuresBSDF(in_dir_10, _S1433, smooth_n_9, closure_offset_1, closure_count_1, wavelength_10, eta_4.x, eta_4.y, _S1434, random_state_12, &density_7);
    bool _S1436;
    if(competing_2)
    {
        _S1436 = (light_3->density) != 0.0f;
    }
    else
    {
        _S1436 = false;
    }
    float3  _S1437 = _S1435 * light_3->radiance;
    float _S1438 = light_3->density * light_3->density;
    float _S1439 = _S1438 / (_S1438 + density_7 * density_7);
    float _S1440 = _slang_select(_S1436, _S1439,1.0f);
    return _S1437 * make_float3 (_S1440);
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_11, TreeSample * light_4, float3  smooth_n_10, float3  geometry_n_8, BSDFMaterial * material_24, float eta_i_9, float eta_o_8, bool competing_3, Facets * facets_3)
{
    float3  _S1441 = light_4->dir;
    bool _S1442 = (dot_0(geometry_n_8, - in_dir_11) * dot_0(geometry_n_8, light_4->dir)) <= 0.0f;
    FixedArray<float3 , 6>  throughputs_4;
    FixedArray<float, 6>  pdfs_5;
    BSDF(in_dir_11, _S1441, smooth_n_10, *material_24, eta_i_9, eta_o_8, _S1442, *facets_3, &throughputs_4, &pdfs_5);
    bool _S1443;
    if(competing_3)
    {
        _S1443 = (light_4->density) != 0.0f;
    }
    else
    {
        _S1443 = false;
    }
    float3  _S1444 = make_float3 (0.0f);
    uint i_29 = 0U;
    float3  f_13 = _S1444;
    for(;;)
    {
        if(i_29 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1445 = (pdfs_5[i_29]) > 0.0f;
        if(_S1445)
        {
            float3  f_14;
            if(_S1443)
            {
                float _S1446 = light_4->density;
                float _S1447 = pdfs_5[i_29] / light_4->density;
                float3  f_15 = f_13 + throughputs_4[i_29] * make_float3 (pdfs_5[i_29]) / make_float3 (_S1446 * (1.0f + _S1447 * _S1447));
                f_14 = f_15;
            }
            else
            {
                float3  f_16 = f_13 + throughputs_4[i_29] * make_float3 (pdfs_5[i_29]);
                f_14 = f_16;
            }
            f_13 = f_14;
        }
        uint i_30 = i_29 + 1U;
        i_29 = i_30;
    }
    float3  _S1448 = f_13 * light_4->radiance;
    float3  _S1449 = _S1448 * make_float3 (light_4->density);
    float3  _S1450 = _slang_select(_S1443, _S1449,_S1448);
    return _S1450;
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_2, uint random_state_13, bool refracted_7, uint lobe_4, float pdf_5)
{
    SampleBSDF _S1451;
    (&_S1451)->unit_direction = unit_direction_1;
    (&_S1451)->throughput = throughput_2;
    (&_S1451)->random_state = random_state_13;
    (&_S1451)->refracted = refracted_7;
    (&_S1451)->lobe = lobe_4;
    (&_S1451)->pdf = pdf_5;
    return _S1451;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_10, float3  n_i_11, float n_i_dot_v_3, BSDFMaterial material_25, Weights w_14, uint random_state_14)
{
    float2  _S1452 = drawPair(random_state_14, 3U);
    float _S1453 = _S1452.x;
    float _S1454 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1453 * _S1453))))));
    float _S1455 = 6.28318548202514648f * _S1452.y;
    float3  _S1456 = tangentToWorld(make_float3 (_S1454 * (F32_cos((_S1455))), _S1453, _S1454 * (F32_sin((_S1455)))), n_i_11);
    float3  _S1457 = _S1456 + v_10;
    float3  _S1458 = ((((_S1457)) * make_float3(rnorm3df(((_S1457)).x, ((_S1457)).y, ((_S1457)).z))));
    float3  _S1459 = sheenVelvetBSDF(_S1456, v_10, _S1458, n_i_11, material_25, w_14);
    float _S1460 = sheenVelvetPDF(_S1453, n_i_dot_v_3, w_14);
    return SampleBSDF_x24init_0(_S1456, _S1459, random_state_14, false, 4U, _S1460);
}

__device__ __forceinline__ SampleBSDF coatSample(float3  in_dir_12, float3  v_11, float3  coat_h_4, CoatFrame coat_frame_5, Weights w_15, uint random_state_15)
{
    float3  _S1461 = reflect_0(in_dir_12, coat_h_4);
    float3  _S1462 = ((((_S1461)) * make_float3(rnorm3df(((_S1461)).x, ((_S1461)).y, ((_S1461)).z))));
    float3  _S1463 = coatBSDF(w_15);
    float _S1464 = coatPDF(v_11, coat_h_4, coat_frame_5, w_15);
    return SampleBSDF_x24init_0(_S1462, _S1463, random_state_15, false, 5U, _S1464);
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1465 = (F32_sqrt((random_1_0)));
    float _S1466 = 6.28318548202514648f * random_2_0;
    float _S1467 = _S1465 * (F32_cos((_S1466)));
    float _S1468 = _S1465 * (F32_sin((_S1466)));
    float _S1469 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1467 * _S1467 - _S1468 * _S1468))))));
    return make_float3 (_S1467, _S1469, _S1468);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_3, float3  n_i_12, float n_i_dot_v_4, BSDFMaterial material_26, Weights w_16, uint random_state_16)
{
    float2  _S1470 = drawPair(random_state_16, 3U);
    float3  _S1471 = sampleCosWeightedHemisphere(_S1470.x, _S1470.y);
    bool _S1472 = u_3 < (w_16.p_diffuse * w_16.translucent_share);
    float _S1473 = _S1471.y;
    float _S1474 = - _S1473;
    float _S1475 = _slang_select(_S1472, _S1474,_S1473);
    float3  _S1476 = tangentToWorld(make_float3 (_S1471.x, _S1475, _S1471.z), n_i_12);
    float3  _S1477 = diffuseBSDF(_S1476, n_i_12, material_26, w_16);
    float _S1478 = diffusePDF(_S1475, n_i_dot_v_4, material_26, w_16);
    return SampleBSDF_x24init_0(_S1476, _S1477, random_state_16, _S1472, 0U, _S1478);
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_13, ToonProfile profile_3, Weights w_17, uint random_state_17)
{
    float2  _S1479 = drawPair(random_state_17, 3U);
    float _S1480 = _S1479.x * profile_3.norm / 6.28318548202514648f;
    float core_0;
    if(profile_3.glossy)
    {
        float _S1481 = (F32_acos((clamp_0(1.0f - _S1480, -1.0f, 1.0f))));
        core_0 = _S1481;
    }
    else
    {
        float _S1482 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1480)))), (1.0f))))));
        core_0 = _S1482;
    }
    float _S1483 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1484 = core_0 < (profile_3.a);
    float _S1485 = _slang_select(_S1484, core_0,_S1483);
    float t_11 = _S1485;
    int k_7 = int(0);
    for(;;)
    {
        if(k_7 < int(8))
        {
        }
        else
        {
            break;
        }
        float _S1486 = toonP(t_11, profile_3.a, profile_3.s);
        float _S1487 = _S1486 * (F32_sin((t_11)));
        float _S1488 = (F32_cos((t_11)));
        float _S1489 = _slang_select(profile_3.glossy, 1.0f,_S1488);
        float _S1490 = _S1487 * _S1489;
        float _S1491 = toonIntegral(t_11, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1492 = (_S1491 - _S1480) / _S1490;
        bool _S1493 = _S1490 > 0.0f;
        float _S1494 = _slang_select(_S1493, _S1492,0.0f);
        float _S1495 = clamp_0(t_11 - _S1494, 0.0f, profile_3.b);
        int k_8 = k_7 + int(1);
        t_11 = _S1495;
        k_7 = k_8;
    }
    float _S1496 = 6.28318548202514648f * _S1479.y;
    float _S1497 = (F32_sin((t_11)));
    float3  _S1498 = tangentToWorld(make_float3 (_S1497 * (F32_cos((_S1496))), (F32_cos((t_11))), _S1497 * (F32_sin((_S1496)))), profile_3.axis);
    float3  _S1499 = toonBSDF(_S1498, n_i_13, profile_3, w_17);
    bool _S1500 = (dot_0(n_i_13, _S1498)) < 0.0f;
    float _S1501 = toonPDF(_S1498, n_i_13, profile_3, w_17);
    return SampleBSDF_x24init_0(_S1498, _S1499, random_state_17, _S1500, 6U, _S1501);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_2, float3  n_i_14, float alpha_7, AnisotropicFrame frame_5, BSDFMaterial material_27, Weights w_18, float pdf_h_2, float eta_i_10, float eta_o_9, uint random_state_18)
{
    float _S1502 = maskingG1(w_18.refracted, n_i_14, -1.0f, alpha_7, frame_5);
    float3  _S1503 = refractBSDF(_S1502, material_27, w_18);
    float _S1504 = refractPDF(dot_0(w_18.refracted, ggx_n_2), pdf_h_2, w_18, eta_i_10, eta_o_9);
    return SampleBSDF_x24init_0(w_18.refracted, _S1503, random_state_18, true, 1U, _S1504);
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_13, float3  ggx_n_3, float3  n_i_15, float alpha_8, AnisotropicFrame frame_6, Weights w_19, float pdf_h_3, uint random_state_19)
{
    float3  _S1505 = reflect_0(in_dir_13, ggx_n_3);
    float3  _S1506 = ((((_S1505)) * make_float3(rnorm3df(((_S1505)).x, ((_S1505)).y, ((_S1505)).z))));
    float _S1507 = maskingG1(_S1506, n_i_15, 1.0f, alpha_8, frame_6);
    float3  _S1508 = reflectBSDF(_S1507, w_19);
    float _S1509 = reflectPDF(pdf_h_3, w_19);
    return SampleBSDF_x24init_0(_S1506, _S1508, random_state_19, false, 2U, _S1509);
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_14, float3  n_14, BSDFMaterial material_28, float eta_i_11, float eta_o_10, Facets facets_4, uint random_init_0, float2  screen_space_0)
{
    float3  _S1510 = negate_0(in_dir_14);
    float _S1511 = dot_0(n_14, _S1510);
    float _S1512 = sign_0(_S1511);
    float3  n_i_16 = n_14 * make_float3 (_S1512);
    float _S1513 = (F32_abs((_S1511)));
    float _S1514 = material_28.roughness;
    float _S1515 = _S1514 * _S1514;
    AnisotropicFrame _S1516 = anisotropicFrame(material_28, n_i_16);
    SheenProfile _S1517 = sheenProfile(_S1510, n_i_16, material_28);
    CoatFrame _S1518 = coatFrame(material_28, n_i_16);
    float3  _S1519 = coatSeries(_S1518, material_28);
    Weights _S1520 = lobeWeights(in_dir_14, _S1510, n_i_16, facets_4.h, facets_4.coat_h, facets_4.h, facets_4.coat_h, _S1516, _S1517, _S1518, _S1519, material_28, eta_i_11, eta_o_10);
    Random _S1521 = draw(random_init_0, 2U);
    bool _S1522 = (_S1521.value) < (_S1520.p_sheen_velvet);
    if(_S1522)
    {
        SampleBSDF _S1523 = sheenVelvetSample(_S1510, n_i_16, _S1513, material_28, _S1520, _S1521.state);
        return _S1523;
    }
    float _S1524 = _S1521.value - _S1520.p_sheen_velvet;
    bool _S1525 = _S1524 < (_S1520.p_coat);
    if(_S1525)
    {
        SampleBSDF _S1526 = coatSample(in_dir_14, _S1510, facets_4.coat_h, _S1518, _S1520, _S1521.state);
        return _S1526;
    }
    float _S1527 = _S1524 - _S1520.p_coat;
    bool _S1528 = _S1527 < (_S1520.p_diffuse);
    if(_S1528)
    {
        SampleBSDF _S1529 = diffuseSample(_S1527, n_i_16, _S1513, material_28, _S1520, _S1521.state);
        return _S1529;
    }
    bool _S1530 = _S1527 < (_S1520.p_diffuse + _S1520.p_toon);
    if(_S1530)
    {
        ToonProfile _S1531 = toonProfile(_S1510, n_i_16, material_28);
        SampleBSDF _S1532 = toonSample(n_i_16, _S1531, _S1520, _S1521.state);
        return _S1532;
    }
    float _S1533 = vndfPDF(_S1510, facets_4.h, n_i_16, _S1513, _S1515, _S1516, _S1520.v_dot_h);
    bool _S1534 = (_S1527 - _S1520.p_toon) < (_S1520.p_diffuse + _S1520.p_refract);
    if(_S1534)
    {
        SampleBSDF _S1535 = refractSample(facets_4.h, n_i_16, _S1515, _S1516, material_28, _S1520, _S1533, eta_i_11, eta_o_10, _S1521.state);
        return _S1535;
    }
    SampleBSDF _S1536 = reflectSample(in_dir_14, facets_4.h, n_i_16, _S1515, _S1516, _S1520, _S1533, _S1521.state);
    return _S1536;
}

__device__ SampleBSDF sampleClosures(float3  in_dir_15, float3  n_15, uint offset_4, uint count_7, float wavelength_11, float eta_i_12, float eta_o_11, uint random_init_1)
{
    bool _S1537;
    uint k_9 = 0U;
    float total_2 = 0.0f;
    for(;;)
    {
        if(k_9 < count_7)
        {
        }
        else
        {
            break;
        }
        float _S1538 = (fkClosureWeight((offset_4), (k_9)));
        float total_3 = total_2 + _S1538;
        uint k_10 = k_9 + 1U;
        k_9 = k_10;
        total_2 = total_3;
    }
    Random _S1539 = draw(random_init_1, 2147483650U);
    float _S1540 = _S1539.value * total_2;
    uint pick_2 = 0U;
    float u_4 = _S1540;
    for(;;)
    {
        uint _S1541 = pick_2 + 1U;
        bool _S1542 = _S1541 < count_7;
        if(_S1542)
        {
            float _S1543 = (fkClosureWeight((offset_4), (pick_2)));
            _S1537 = u_4 >= _S1543;
        }
        else
        {
            _S1537 = false;
        }
        if(_S1537)
        {
        }
        else
        {
            break;
        }
        float _S1544 = (fkClosureWeight((offset_4), (pick_2)));
        float u_5 = u_4 - _S1544;
        pick_2 = _S1541;
        u_4 = u_5;
    }
    BSDFMaterial _S1545 = (fkClosureMaterial((offset_4), (pick_2)));
    BSDFMaterial _S1546 = pathMaterial(_S1545, wavelength_11);
    Facets _S1547 = drawFacets(in_dir_15, n_15, _S1546, random_init_1);
    SampleBSDF _S1548 = sampleBSDF(in_dir_15, n_15, _S1546, eta_i_12, eta_o_11, _S1547, random_init_1, make_float2 (0.0f));
    SampleBSDF sample_1 = _S1548;
    float3  _S1549 = (&sample_1)->throughput * make_float3 (total_2);
    (&sample_1)->throughput = _S1549;
    bool _S1550 = count_7 > 1U;
    if(_S1550)
    {
        _S1537 = ((&sample_1)->pdf) > 0.0f;
    }
    else
    {
        _S1537 = false;
    }
    if(_S1537)
    {
        float density_8;
        float3  _S1551 = closuresBSDF(in_dir_15, (&sample_1)->unit_direction, n_15, offset_4, count_7, wavelength_11, eta_i_12, eta_o_11, (&sample_1)->refracted, random_init_1, &density_8);
        (&sample_1)->pdf = density_8;
    }
    return sample_1;
}

static __device__ bool boundsVolume_0(FKSurface * surface_5)
{
    return surface_5->encloses;
}

static __device__ Shift walk_0(Domain * dom_8, Reservoir * r_9, bool replay_2, float scale_4, Selection * sel_8)
{
    bool turned_1;
    bool is_inside_4;
    bool viewed_0;
    bool _S1552;
    bool _S1553;
    bool _S1554;
    bool _S1555;
    uint b_8;
    uint layer_1;
    float3  spectral_weight_1;
    float3  throughput_3;
    float3  chain_throughput_1;
    float density_9;
    float spread_1;
    float width_3;
    float sky_pdf_1;
    float wavelength_12;
    float threshold_0;
    int _S1556;
    Shift ended_0;
    float density_10;
    float spread_2;
    float width_4;
    float sky_pdf_2;
    float spread_3;
    float width_5;
    float3  _S1557 = make_float3 (0.0f);
    Shift _S1558 = Shift_x24init_0(_S1557, 0.0f);
    uint _S1559 = r_9->path;
    uint _S1560 = extractBits_0(r_9->path, 0U, 5U);
    uint _S1561 = extractBits_0(_S1559, 5U, 5U);
    uint _S1562 = extractBits_0(_S1559, 10U, 2U);
    uint _S1563 = extractBits_0(_S1559, 12U, 3U);
    bool passes_0;
    if(replay_2)
    {
        bool _S1564 = _S1563 == 4U;
        uint _S1565 = _slang_select(_S1564, 1U,0U);
        uint _S1566 = _S1560 + _S1565;
        uint _S1567 = (fcptMaxBounces());
        bool _S1568 = _S1563 == 1U;
        if(_S1568)
        {
            passes_0 = true;
        }
        else
        {
            passes_0 = _S1563 == 2U;
        }
        uint _S1569 = _slang_select(passes_0, 1U,0U);
        passes_0 = _S1566 > (_S1567 + _S1569);
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        return _S1558;
    }
    uint _S1570 = _S1561 - 1U;
    bool _S1571 = _S1563 == 3U;
    uint _S1572 = _slang_select(_S1571, 1U,0U);
    uint _S1573 = _S1560 + _S1572;
    bool _S1574 = _S1562 == 0U;
    uint _S1575 = _slang_select(_S1574, _S1573,_S1570);
    FKHit _S1576 = (fcptReservoirHit((*r_9)));
    float3  _S1577 = dom_8->x0;
    float3  _S1578 = dom_8->x1 - dom_8->x0;
    float3  _S1579 = ((((_S1578)) * make_float3(rnorm3df(((_S1578)).x, ((_S1578)).y, ((_S1578)).z))));
    FKRay _S1580 = Ray_x24init_0(dom_8->x1, _S1579);
    FKRay ray_3 = _S1580;
    FKHit hit_4 = dom_8->hit;
    float3  scatter_in_0 = _S1557;
    float3  throughput_4 = make_float3 (1.0f);
    float3  weight_2 = throughput_4;
    float3  glowed_0 = _S1557;
    float3  extinction_in_0 = _S1557;
    float g_in_0 = 0.0f;
    uint filling_2 = 4294967295U;
    float _S1581 = dom_8->spread;
    float _S1582 = dom_8->width;
    float _S1583 = length_0(_S1578);
    NEEVertex _S1584 = NEEVertex_x24init_0(true, 0.0f, _S1557, _S1557, _S1557);
    NEEVertex nee_vertex_1 = _S1584;
    Vertex _S1585 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    Vertex prev_1 = _S1585;
    Reservoir _S1586 = (Reservoir{});
    Reservoir chain_1 = _S1586;
    uint _S1587 = r_9->seed;
    (&chain_1)->seed = r_9->seed;
    uint _S1588 = extractBits_0(_S1559, 24U, 8U);
    uint _S1589 = insertBits_0(0U, _S1588, 24U, 8U);
    (&chain_1)->path = _S1589;
    (&ray_3)->origin = _S1577;
    (&hit_4)->distance = _S1583;
    FKMedium _S1590 = (fcptCameraMedium(((&ray_3)->unit_direction), ((&hit_4)->distance), (&filling_2)));
    uint _S1591 = filling_2;
    bool _S1592 = (fcptVaryingUsed());
    uint _S1593 = _slang_select(_S1592, _S1591,4294967295U);
    filling_2 = _S1593;
    scatter_in_0 = _S1590.scatter;
    extinction_in_0 = _S1590.extinction;
    g_in_0 = _S1590.g;
    Reservoir _S1594 = chain_1;
    uint _S1595 = filling_2;
    for(;;)
    {
        bool _S1596 = (fcptVaryingUsed());
        if(_S1596)
        {
            passes_0 = _S1595 != 4294967295U;
        }
        else
        {
            passes_0 = false;
        }
        if(passes_0)
        {
            float _S1597 = (fcptMajorant((_S1595)));
            turned_1 = _S1597 > 0.0f;
        }
        else
        {
            turned_1 = any_1(scatter_in_0 > make_float3 (0.0f));
        }
        if(replay_2)
        {
            is_inside_4 = 4294967295U == _S1575;
        }
        else
        {
            is_inside_4 = false;
        }
        if(is_inside_4)
        {
            is_inside_4 = _S1562 == 1U;
        }
        else
        {
            is_inside_4 = false;
        }
        if(is_inside_4)
        {
            is_inside_4 = turned_1;
        }
        else
        {
            is_inside_4 = false;
        }
        if(is_inside_4)
        {
            ended_0 = _S1558;
            sky_pdf_1 = 0.0f;
            spread_1 = _S1581;
            width_3 = _S1582;
            density_9 = 1.0f;
            throughput_3 = throughput_4;
            b_8 = 4294967295U;
            passes_0 = true;
            break;
        }
        bool _S1598 = (&prev_1)->rough;
        if(_S1598)
        {
            is_inside_4 = !turned_1;
        }
        else
        {
            is_inside_4 = false;
        }
        (&prev_1)->rough = is_inside_4;
        uint _S1599 = stream(_S1587, 384U);
        uint tracking_0 = _S1599;
        weight_2 = throughput_4;
        glowed_0 = _S1557;
        b_8 = 4294967295U;
        spectral_weight_1 = throughput_4;
        density_9 = 1.0f;
        spread_1 = _S1581;
        width_3 = _S1582;
        sky_pdf_1 = 0.0f;
        for(;;)
        {
            if(((&hit_4)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S1556 = int(1);
                break;
            }
            float _S1600 = (&hit_4)->distance;
            if(passes_0)
            {
                float3  _S1601 = (&ray_3)->origin;
                float3  _S1602 = (&ray_3)->unit_direction;
                float _S1603 = (&hit_4)->distance;
                bool _S1604 = b_8 == 4294967295U;
                uint _S1605 = _slang_select(_S1604, 0U,b_8);
                uint _S1606 = (&prev_1)->lobe;
                uint _S1607 = _slang_select(_S1604, 3U,_S1606);
                float _S1608 = (fcptTrackMedium((_S1595), (_S1601), (_S1602), (_S1603), (&tracking_0), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1605), (_S1607), (_S1604)));
                wavelength_12 = _S1608;
            }
            else
            {
                if(turned_1)
                {
                    uint _S1609 = noiseAddress(_S1587, b_8);
                    Random _S1610 = draw(_S1609, 10U);
                    float _S1611 = 3.0f * _S1610.value;
                    uint _S1612 = (U32_min((uint(_S1611)), (2U)));
                    float _S1613 = - (F32_log((1.0f - (_S1611 - float(_S1612))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S1612);
                    wavelength_12 = _S1613;
                }
                else
                {
                    wavelength_12 = _S1600;
                }
            }
            bool _S1614 = !(wavelength_12 < ((&hit_4)->distance));
            if(_S1614)
            {
                _S1556 = int(1);
                break;
            }
            fcptScattered((scatter_in_0), (extinction_in_0));
            if(passes_0)
            {
                is_inside_4 = !replay_2;
            }
            else
            {
                is_inside_4 = false;
            }
            if(is_inside_4)
            {
                uint _S1615 = b_8 + 1U;
                uint _S1616 = (fcptMaxBounces());
                viewed_0 = _S1615 <= _S1616;
            }
            else
            {
                viewed_0 = false;
            }
            if(viewed_0)
            {
                float3  _S1617 = pathColor(spectral_weight_1 * glowed_0, throughput_4, 0.0f);
                float3  _S1618 = _S1617 / make_float3 (density_9);
                float3  _S1619 = sel_8->glow + _S1618;
                sel_8->glow = _S1619;
            }
            else
            {
            }
            glowed_0 = _S1557;
            uint b_9 = b_8 + 1U;
            uint _S1620 = (fcptMaxBounces());
            bool _S1621 = b_9 > _S1620;
            if(_S1621)
            {
                _S1556 = int(0);
                ended_0 = _S1558;
                wavelength_12 = spread_1;
                threshold_0 = width_3;
                throughput_3 = spectral_weight_1;
                layer_1 = b_9;
                break;
            }
            float3  _S1622 = (&ray_3)->origin + make_float3 (wavelength_12) * (&ray_3)->unit_direction;
            (&ray_3)->origin = _S1622;
            bool _S1623 = !passes_0;
            if(_S1623)
            {
                float3  _S1624 = flightWeight_0(scatter_in_0, extinction_in_0, wavelength_12, true);
                float3  _S1625 = spectral_weight_1 * _S1624;
                throughput_3 = _S1625;
            }
            else
            {
                float3  _S1626 = spectral_weight_1 * weight_2;
                throughput_3 = _S1626;
            }
            uint _S1627 = stream(_S1587, b_9 + 320U);
            tracking_0 = _S1627;
            weight_2 = throughput_4;
            float width_6 = width_3 + spread_1 * wavelength_12;
            float _S1628 = spread_1 + 3.14159274101257324f;
            bool _S1629 = !replay_2;
            if(_S1629)
            {
                _S1552 = true;
            }
            else
            {
                bool _S1630 = b_9 == _S1575;
                if(_S1630)
                {
                    _S1552 = _S1623;
                }
                else
                {
                    _S1552 = false;
                }
            }
            if(_S1552)
            {
                float3  _S1631 = (&ray_3)->origin;
                float3  _S1632 = (&ray_3)->unit_direction;
                float3  _S1633 = (&ray_3)->unit_direction;
                uint _S1634 = noiseAddress(_S1587, b_9);
                float3  _S1635 = extinction_in_0;
                float3  _S1636 = extinction_in_0;
                uint2  _S1637 = make_uint2 (_S1595);
                float3  _S1638 = (&ray_3)->unit_direction;
                uint _S1639 = arrivalLobe_0(b_9, (&prev_1)->lobe);
                FKHit _S1640 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1641 = _S1640;
                ShadowContext _S1642 = ShadowContext_x24init_0(_S1635, _S1636, _S1637, _S1638, b_9, _S1639, false, wavelength_12, width_6, &_S1641, false);
                ShadowContext _S1643 = _S1642;
                TreeSample _S1644 = sampleLightTree_0(_S1631, _S1632, _S1633, 0.0f, true, _S1634, &_S1643);
                float _S1645 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S1644.dir));
                uint _S1646 = (fcptMaxBounces());
                bool _S1647 = b_9 < _S1646;
                if(_S1647)
                {
                    _S1553 = (_S1644.density) > 0.0f;
                }
                else
                {
                    _S1553 = false;
                }
                float _S1648 = _slang_select(_S1553, _S1645,0.0f);
                float3  _S1649 = throughput_3 * _S1644.radiance;
                float _S1650 = powerHeuristic(_S1644.density, _S1648);
                float3  _S1651 = pathColor(_S1649 * make_float3 (_S1645 * _S1650), throughput_4, 0.0f);
                chain_throughput_1 = _S1651;
            }
            else
            {
                chain_throughput_1 = _S1557;
            }
            if(replay_2)
            {
                _S1553 = b_9 == _S1575;
            }
            else
            {
                _S1553 = false;
            }
            if(_S1553)
            {
                bool _S1652 = _S1562 == 2U;
                if(_S1652)
                {
                    float _S1653 = resamplingTarget(chain_throughput_1);
                    passes_0 = _S1653 > 0.0f;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    Shift _S1654 = Shift_x24init_0(chain_throughput_1, 1.0f);
                    _S1556 = int(0);
                    ended_0 = _S1654;
                    wavelength_12 = _S1628;
                    threshold_0 = width_6;
                    layer_1 = b_9;
                    break;
                }
                _S1556 = int(0);
                ended_0 = _S1558;
                wavelength_12 = _S1628;
                threshold_0 = width_6;
                layer_1 = b_9;
                break;
            }
            if(replay_2)
            {
                uint _S1655 = (fcptMaxBounces());
                _S1554 = b_9 >= _S1655;
            }
            else
            {
                _S1554 = false;
            }
            if(_S1554)
            {
                _S1556 = int(0);
                ended_0 = _S1558;
                wavelength_12 = _S1628;
                threshold_0 = width_6;
                layer_1 = b_9;
                break;
            }
            if(_S1629)
            {
                Reservoir candidate_4 = _S1594;
                uint _S1656 = extractBits_0(_S1594.path, 24U, 8U);
                uint _S1657 = insertBits_0(0U, _S1656, 24U, 8U);
                uint _S1658 = extractBits_0(_S1594.path, 10U, 2U);
                bool _S1659 = _S1658 == 1U;
                if(_S1659)
                {
                    float3  _S1660 = safeDivide(chain_throughput_1, _S1557);
                    (&candidate_4)->radiance = _S1660;
                }
                else
                {
                    uint _S1661 = insertBits_0(_S1657, b_9 + 1U, 5U, 5U);
                    uint _S1662 = insertBits_0(_S1661, 2U, 10U, 2U);
                    (&candidate_4)->path = _S1662;
                }
                Reservoir _S1663 = withEnd(candidate_4, 0U, b_9, chain_throughput_1);
                offer(sel_8, _S1663, chain_throughput_1 * make_float3 (scale_4) / make_float3 (density_9));
                float _S1664 = survivalProbability(abs_0(throughput_3), density_9);
                uint _S1665 = (fcptMaxBounces());
                bool _S1666 = b_9 >= _S1665;
                if(_S1666)
                {
                    _S1555 = true;
                }
                else
                {
                    bool _S1667 = _S1664 < 1.0f;
                    if(_S1667)
                    {
                        uint _S1668 = noiseAddress(_S1587, b_9);
                        Random _S1669 = draw(_S1668, 8U);
                        _S1555 = _S1664 < (_S1669.value);
                    }
                    else
                    {
                        _S1555 = false;
                    }
                }
                if(_S1555)
                {
                    _S1556 = int(0);
                    ended_0 = _S1558;
                    wavelength_12 = _S1628;
                    threshold_0 = width_6;
                    layer_1 = b_9;
                    break;
                }
                float _S1670 = density_9 * _S1664;
                density_9 = _S1670;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S1671 = noiseAddress(_S1587, b_9);
            float3  _S1672 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S1671, &phase_pdf_0);
            (&ray_3)->unit_direction = _S1672;
            NEEVertex _S1673 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_3)->origin, _S1557, (&ray_3)->origin);
            nee_vertex_1 = _S1673;
            Vertex _S1674 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_1 = _S1674;
            float _S1675 = (&prev_1)->pdf;
            FKRay _S1676 = ray_3;
            FKHit _S1677 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S1678 = (fcptTraverseInstanceBVH((_S1676), (true), (4.294967296e+09f), (false), (_S1677), (false)));
            hit_4 = _S1678;
            b_8 = b_9;
            spectral_weight_1 = throughput_3;
            spread_1 = _S1628;
            width_3 = width_6;
            sky_pdf_1 = _S1675;
        }
        if(_S1556 != int(1))
        {
            spread_1 = wavelength_12;
            width_3 = threshold_0;
            b_8 = layer_1;
            passes_0 = true;
            break;
        }
        ended_0 = _S1558;
        throughput_3 = spectral_weight_1;
        passes_0 = false;
        break;
    }
    if(passes_0)
    {
        return ended_0;
    }
    bool _S1679 = b_8 == 4294967295U;
    bool _S1680 = ((&hit_4)->instance_index) == 4294967295U;
    if(_S1680)
    {
        Reservoir _S1681 = chain_1;
        FKRay _S1682 = ray_3;
        Vertex _S1683 = prev_1;
        NEEVertex _S1684 = nee_vertex_1;
        Shift _S1685 = escape_0(r_9, replay_2, _S1575, _S1562, _S1560, _S1563, scale_4, _S1589, &_S1681, _S1557, b_8, &_S1682, throughput_3, density_9, &_S1683, &_S1684, sky_pdf_1, throughput_4, 0.0f, sel_8);
        return _S1685;
    }
    FKHit _S1686 = hit_4;
    uint _S1687 = filling_2;
    float3  _S1688 = scatter_in_0;
    float3  _S1689 = extinction_in_0;
    float3  _S1690 = weight_2;
    float3  _S1691 = glowed_0;
    float3  _S1692 = (&ray_3)->origin + make_float3 (_S1686.distance) * (&ray_3)->unit_direction;
    (&ray_3)->origin = _S1692;
    bool _S1693 = (fcptVaryingUsed());
    if(_S1693)
    {
        passes_0 = _S1687 != 4294967295U;
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        bool _S1694 = !replay_2;
        if(_S1694)
        {
            float3  _S1695 = pathColor(throughput_3 * _S1691, throughput_4, 0.0f);
            float3  _S1696 = _S1695 / make_float3 (density_9);
            float3  _S1697 = sel_8->glow + _S1696;
            sel_8->glow = _S1697;
        }
        else
        {
        }
        float3  _S1698 = throughput_3 * _S1690;
        throughput_3 = _S1698;
    }
    else
    {
        bool _S1699 = any_1(_S1689 > _S1557);
        if(_S1699)
        {
            float3  _S1700 = flightWeight_0(_S1688, _S1689, _S1686.distance, false);
            float3  _S1701 = throughput_3 * _S1700;
            throughput_3 = _S1701;
        }
        else
        {
        }
    }
    float width_7 = width_3 + spread_1 * _S1686.distance;
    float2  _S1702 = dom_8->raster;
    uint _S1703 = b_8 + 1U;
    float2  raster_1 = _S1702;
    b_8 = _S1703;
    layer_1 = 0U;
    width_3 = width_7;
    passes_0 = false;
    wavelength_12 = 0.0f;
    threshold_0 = 0.0f;
    turned_1 = false;
    is_inside_4 = false;
    spectral_weight_1 = throughput_4;
    chain_throughput_1 = _S1557;
    float3  reconnection_0 = _S1557;
    viewed_0 = _S1679;
    for(;;)
    {
        float2  _S1704 = make_float2 (-1.0f);
        bool _S1705 = (fcptLampsUsed());
        if(_S1705)
        {
            _S1552 = ((&hit_4)->is_point_light) == 1U;
        }
        else
        {
            _S1552 = false;
        }
        if(replay_2)
        {
            _S1553 = _S1562 == 1U;
        }
        else
        {
            _S1553 = false;
        }
        if(_S1553)
        {
            _S1554 = b_8 == _S1561;
        }
        else
        {
            _S1554 = false;
        }
        if(_S1554)
        {
            bool _S1706 = ((&hit_4)->instance_index) != (_S1576.instance_index);
            if(_S1706)
            {
                _S1555 = true;
            }
            else
            {
                _S1555 = ((&hit_4)->triangle_index) != (_S1576.triangle_index);
            }
        }
        else
        {
            _S1555 = false;
        }
        if(_S1555)
        {
            return _S1558;
        }
        BSDFMaterial _S1707 = Material_x24init_0(_S1557, _S1557, 0.0f, 0.0f, 0.0f, 0.0f, _S1557, throughput_4, 1.0f, _S1557, _S1557, 0.5f, 0.0f, 0.0f, _S1557, 0.0f, _S1557, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, throughput_4, _S1557);
        FKMedium _S1708 = Medium_x24init_0(_S1557, _S1557, 0.0f);
        BSDFMaterial _S1709 = _S1707;
        FKMedium _S1710 = _S1708;
        FKSurface _S1711 = Surface_x24init_0(_S1557, _S1557, 0.0f, &_S1709, false, 0U, 1.0f, false, &_S1710, 4294967295U, _S1557, 0U, 0U);
        FKSurface surface_6 = _S1711;
        bool _S1712 = !_S1552;
        bool scatter_2;
        bool is_inside_5;
        float3  throughput_5;
        float3  front_n_0;
        float geometry_density_0;
        if(_S1712)
        {
            uint _S1713 = noiseAddress(_S1587, b_8);
            uint _S1714 = arrivalLobe_0(b_8, (&prev_1)->lobe);
            FKSurface _S1715 = (fcptSurfaceAtPath((hit_4), ((&ray_3)->origin), (_S1713), (width_3), (layer_1), (b_8), (_S1714), ((&ray_3)->unit_direction), (raster_1)));
            surface_6 = _S1715;
            float3  _S1716 = (&(&surface_6)->material)->emissive;
            float3  _S1717 = _slang_select(passes_0, _S1557,_S1716);
            (&(&surface_6)->material)->emissive = _S1717;
            uint _S1718 = noiseAddress(_S1587, b_8);
            Random _S1719 = draw(_S1718, 9U);
            FKSurface _S1720 = surface_6;
            FKSurface _S1721 = uncovered_0(&_S1720, _S1719.value);
            surface_6 = _S1721;
            float3  _S1722 = (&surface_6)->smooth_n;
            float _S1723 = facingSign((&(&surface_6)->material)->transmission, (&surface_6)->geometry_n, (&ray_3)->unit_direction);
            bool _S1724 = _S1723 < 0.0f;
            bool _S1725 = ((&(&surface_6)->material)->transmission) > 0.0f;
            if(_S1725)
            {
                bool _S1726 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_6)->geometry_n);
                scatter_2 = _S1726;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1727 = surface_6;
            FKSurface _S1728 = facingRay_0(&_S1727, (&ray_3)->unit_direction);
            surface_6 = _S1728;
            if(passes_0)
            {
                bool _S1729 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_6)->geometry_n);
                is_inside_5 = _S1729;
            }
            else
            {
                is_inside_5 = scatter_2;
            }
            if(is_inside_5)
            {
                float _S1730 = (&hit_4)->distance;
                float3  _S1731 = (&(&surface_6)->material)->absorption;
                float _S1732 = upsample((&(&surface_6)->material)->absorption, wavelength_12);
                float3  _S1733 = make_float3 (_S1732);
                bool _S1734 = wavelength_12 > 0.0f;
                float3  _S1735 = _slang_select(_S1734, _S1733,_S1731);
                float3  _S1736 = beerLambert(_S1730, _S1735);
                float3  _S1737 = throughput_3 * _S1736;
                throughput_5 = _S1737;
            }
            else
            {
                throughput_5 = throughput_3;
            }
            bool _S1738 = !(&surface_6)->skip;
            float geometry_density_1 = (F32_abs((dot_0((&surface_6)->geometry_n, (&ray_3)->unit_direction)))) / ((&hit_4)->distance * (&hit_4)->distance);
            bool _S1739 = b_8 == _S1703;
            if(_S1739)
            {
                float _S1740 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1740;
            }
            else
            {
                geometry_density_0 = threshold_0;
            }
            float _S1741 = geometry_density_0;
            scatter_2 = _S1738;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S1741;
            front_n_0 = _S1722;
            turned_1 = _S1724;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            throughput_5 = throughput_3;
            front_n_0 = _S1557;
            is_inside_5 = is_inside_4;
        }
        bool _S1742;
        if(scatter_2)
        {
            _S1742 = (&prev_1)->rough;
        }
        else
        {
            _S1742 = false;
        }
        bool _S1743;
        if(_S1742)
        {
            _S1743 = ((&prev_1)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S1743 = false;
        }
        float _S1744 = dot_0((&surface_6)->smooth_n, - (&ray_3)->unit_direction);
        bool _S1745 = (fcptDispersionUsed());
        bool _S1746;
        if(_S1745)
        {
            _S1746 = wavelength_12 == 0.0f;
        }
        else
        {
            _S1746 = false;
        }
        bool _S1747;
        if(_S1746)
        {
            _S1747 = scatter_2;
        }
        else
        {
            _S1747 = false;
        }
        bool _S1748;
        if(_S1747)
        {
            bool _S1749 = dispersive((&surface_6)->material);
            _S1748 = _S1749;
        }
        else
        {
            _S1748 = false;
        }
        float3  throughput_6;
        if(_S1748)
        {
            uint _S1750 = stream(_S1587, 512U);
            Random _S1751 = pcg(_S1750);
            uint _S1752 = extractBits_0(_S1559, 25U, 7U);
            float _S1753 = (float(_S1752) + _S1751.value) / 128.0f;
            uint _S1754 = extractBits_0(_S1559, 24U, 1U);
            bool _S1755 = _S1754 == 1U;
            float _S1756 = _slang_select(_S1755, _S1753,_S1751.value);
            float2  _S1757 = sampleWavelength(_S1756);
            float wavelength_13 = _S1757.x;
            float3  _S1758 = wavelengthWeights(wavelength_13);
            float3  _S1759 = _S1758 / make_float3 (_S1757.y);
            float _S1760 = upsample(throughput_5, wavelength_13);
            float3  _S1761 = make_float3 (_S1760);
            float _S1762 = upsample(scatter_in_0, wavelength_13);
            float3  _S1763 = make_float3 (_S1762);
            scatter_in_0 = _S1763;
            float _S1764 = upsample(extinction_in_0, wavelength_13);
            float3  _S1765 = make_float3 (_S1764);
            extinction_in_0 = _S1765;
            wavelength_12 = wavelength_13;
            throughput_6 = _S1761;
            spectral_weight_1 = _S1759;
        }
        else
        {
            throughput_6 = throughput_5;
        }
        BSDFMaterial _S1766 = pathMaterial((&surface_6)->material, wavelength_12);
        bool _S1767 = (fcptHairUsed());
        bool _S1768;
        if(_S1767)
        {
            _S1768 = (dot_0((&surface_6)->hair, (&surface_6)->hair)) > 0.0f;
        }
        else
        {
            _S1768 = false;
        }
        bool _S1769;
        if(_S1768)
        {
            _S1769 = true;
        }
        else
        {
            BSDFMaterial _S1770 = _S1766;
            bool _S1771 = isTranslucent_0(&_S1770);
            _S1769 = _S1771;
        }
        bool _S1772;
        if(_S1769)
        {
            _S1772 = true;
        }
        else
        {
            bool _S1773 = (_S1766.transmission) > 0.0f;
            if(_S1773)
            {
                uint _S1774 = (fcptLayers((hit_4)));
                _S1772 = _S1774 == 1U;
            }
            else
            {
                _S1772 = false;
            }
        }
        float2  _S1775 = wavelengthEta(_S1766, _S1744, wavelength_12);
        Facets facets_5;
        if(_S1768)
        {
            facets_5 = Facets_x24init_0(_S1557, _S1557);
        }
        else
        {
            Facets _S1776 = drawFacets((&ray_3)->unit_direction, (&surface_6)->smooth_n, _S1766, (&surface_6)->random_state);
            facets_5 = _S1776;
        }
        bool _S1777 = (fcptClosuresUsed());
        bool _S1778;
        if(_S1777)
        {
            _S1778 = ((&surface_6)->closure_count) >= 2U;
        }
        else
        {
            _S1778 = false;
        }
        bool _S1779;
        if(scatter_2)
        {
            _S1779 = _S1778;
        }
        else
        {
            _S1779 = false;
        }
        bool _S1780;
        if(_S1779)
        {
            _S1780 = ((&surface_6)->closure_count) == 2U;
        }
        else
        {
            _S1780 = false;
        }
        BSDFMaterial _S1781 = _S1707;
        BSDFMaterial _S1782 = _S1707;
        ClosurePair _S1783 = ClosurePair_x24init_0(&_S1781, &_S1782, 0.0f, 0.0f);
        ClosurePair pair_1 = _S1783;
        if(_S1780)
        {
            uint _S1784 = arrivalLobe_0(b_8, (&prev_1)->lobe);
            ClosurePair _S1785 = (fcptClosurePair((hit_4), (width_3), (b_8), (_S1784), ((&ray_3)->unit_direction), (raster_1)));
            pair_1 = _S1785;
            BSDFMaterial _S1786 = pathMaterial((&pair_1)->a, wavelength_12);
            (&pair_1)->a = _S1786;
            BSDFMaterial _S1787 = pathMaterial((&pair_1)->b, wavelength_12);
            (&pair_1)->b = _S1787;
        }
        bool nee_1;
        if(scatter_2)
        {
            uint _S1788 = (fcptMaxBounces());
            nee_1 = b_8 <= _S1788;
        }
        else
        {
            nee_1 = false;
        }
        bool _S1789;
        if(nee_1)
        {
            _S1789 = _S1780;
        }
        else
        {
            _S1789 = false;
        }
        bool _S1790;
        bool nee_2;
        if(_S1789)
        {
            float _S1791 = _S1775.x;
            float _S1792 = _S1775.y;
            bool _S1793 = neeDecision((&pair_1)->a, _S1744, _S1791, _S1792);
            if(_S1793)
            {
                _S1790 = true;
            }
            else
            {
                bool _S1794 = neeDecision((&pair_1)->b, _S1744, _S1791, _S1792);
                _S1790 = _S1794;
            }
            nee_2 = _S1790;
        }
        else
        {
            if(nee_1)
            {
                _S1790 = _S1778;
            }
            else
            {
                _S1790 = false;
            }
            if(_S1790)
            {
                bool _S1795 = closuresNEE((&surface_6)->closure_offset, (&surface_6)->closure_count, wavelength_12, _S1744, _S1775.x, _S1775.y);
                nee_2 = _S1795;
            }
            else
            {
                if(nee_1)
                {
                    bool _S1796 = neeDecision(_S1766, _S1744, _S1775.x, _S1775.y);
                    nee_2 = _S1796;
                }
                else
                {
                    nee_2 = nee_1;
                }
            }
        }
        if(passes_0)
        {
            _S1790 = true;
        }
        else
        {
            _S1790 = layer_1 != 0U;
        }
        bool nee_3;
        if(_S1790)
        {
            nee_3 = false;
        }
        else
        {
            nee_3 = nee_2;
        }
        float3  _S1797 = emitted_0(_S1766.emissive, (&ray_3)->unit_direction, front_n_0);
        float3  emission_0;
        if(_S1552)
        {
            uint _S1798 = arrivalLobe_0(b_8, (&prev_1)->lobe);
            float3  _S1799 = (fcptCalculatePointLightContrib(((&hit_4)->instance_index), ((&ray_3)->unit_direction), (b_8), (_S1798), ((&hit_4)->distance)));
            emission_0 = _S1799;
        }
        else
        {
            emission_0 = _S1797;
        }
        bool _S1800 = !replay_2;
        bool _S1801;
        if(_S1800)
        {
            _S1801 = true;
        }
        else
        {
            _S1801 = b_8 >= _S1575;
        }
        bool _S1802;
        if(_S1801)
        {
            float _S1803 = rgb_to_greyscale(emission_0);
            _S1802 = _S1803 > 0.0f;
        }
        else
        {
            _S1802 = false;
        }
        float3  emission_1;
        if(_S1802)
        {
            NEEVertex _S1804 = nee_vertex_1;
            FKHit _S1805 = hit_4;
            float _S1806 = emissionWeight_0(&_S1804, &_S1805, (&ray_3)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1806);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1807;
        if(replay_2)
        {
            _S1807 = _S1562 == 1U;
        }
        else
        {
            _S1807 = false;
        }
        bool _S1808;
        if(_S1807)
        {
            _S1808 = b_8 > _S1561;
        }
        else
        {
            _S1808 = false;
        }
        bool _S1809;
        if(_S1808)
        {
            _S1809 = b_8 == _S1560;
        }
        else
        {
            _S1809 = false;
        }
        bool _S1810;
        if(_S1809)
        {
            bool _S1811 = _S1563 == 1U;
            if(_S1811)
            {
                _S1810 = true;
            }
            else
            {
                _S1810 = _S1563 == 2U;
            }
        }
        else
        {
            _S1810 = false;
        }
        if(_S1810)
        {
            bool _S1812 = _S1552 != (_S1563 == 2U);
            if(_S1812)
            {
                return _S1558;
            }
            float3  _S1813 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_12);
            return Shift_x24init_0(_S1813 / make_float3 (r_9->jac), density_9 / r_9->jac);
        }
        uint _S1814 = extractBits_0((&chain_1)->path, 10U, 2U);
        bool _S1815 = _S1814 == 1U;
        Reservoir here_0 = chain_1;
        uint _S1816 = insertBits_0(_S1589, b_8, 5U, 5U);
        uint _S1817 = insertBits_0(_S1816, 1U, 10U, 2U);
        uint _S1818 = insertBits_0(_S1817, (&prev_1)->lobe, 15U, 3U);
        bool _S1819 = (&prev_1)->inside;
        uint _S1820 = _slang_select(_S1819, 1U,0U);
        uint _S1821 = insertBits_0(_S1818, _S1820, 22U, 1U);
        (&here_0)->path = _S1821;
        uint _S1822 = (&here_0)->path;
        bool _S1823 = wavelength_12 > 0.0f;
        uint _S1824 = _slang_select(_S1823, 1U,0U);
        uint _S1825 = insertBits_0(_S1822, _S1824, 23U, 1U);
        (&here_0)->path = _S1825;
        float _S1826 = (&prev_1)->pdf * geometry_density_0;
        (&here_0)->jac = _S1826;
        fcptWithReservoirHit((&here_0), (&hit_4));
        bool _S1827;
        if(replay_2)
        {
            _S1827 = _S1562 == 1U;
        }
        else
        {
            _S1827 = false;
        }
        bool _S1828;
        if(_S1827)
        {
            _S1828 = b_8 == _S1561;
        }
        else
        {
            _S1828 = false;
        }
        bool _S1829 = b_8 == _S1575;
        bool _S1830;
        if(_S1829)
        {
            bool _S1831 = !scatter_2;
            if(_S1831)
            {
                _S1830 = true;
            }
            else
            {
                bool _S1832 = _S1562 != 1U;
                if(_S1832)
                {
                    _S1830 = _S1562 != 3U;
                }
                else
                {
                    _S1830 = false;
                }
            }
        }
        else
        {
            _S1830 = false;
        }
        bool _S1833;
        if(_S1830)
        {
            _S1833 = _S1562 == 2U;
        }
        else
        {
            _S1833 = false;
        }
        bool _S1834;
        if(_S1833)
        {
            _S1834 = !_S1743;
        }
        else
        {
            _S1834 = false;
        }
        bool _S1835;
        if(_S1834)
        {
            _S1835 = _S1563 != 4U;
        }
        else
        {
            _S1835 = false;
        }
        bool _S1836 = _S1561 == _S1560;
        bool _S1837;
        if(_S1836)
        {
            _S1837 = _S1563 == 0U;
        }
        else
        {
            _S1837 = false;
        }
        bool _S1838;
        if(_S1837)
        {
            _S1838 = ((&hit_4)->instance_index) == (_S1576.instance_index);
        }
        else
        {
            _S1838 = false;
        }
        bool _S1839;
        if(_S1838)
        {
            _S1839 = ((&hit_4)->triangle_index) == (_S1576.triangle_index);
        }
        else
        {
            _S1839 = false;
        }
        bool _S1840;
        if(_S1839)
        {
            _S1840 = _S1743;
        }
        else
        {
            _S1840 = false;
        }
        bool _S1841 = _slang_select(_S1828, _S1840,_S1835);
        bool _S1842;
        if(nee_3)
        {
            _S1842 = _slang_select(replay_2, _S1841,scatter_2);
        }
        else
        {
            _S1842 = false;
        }
        TreeSample _S1843 = TreeSample_x24init_0(_S1557, _S1557, 0.0f, 0U);
        uint2  _S1844 = make_uint2 (0U);
        float2  _S1845 = make_float2 (0.0f);
        FKHit _S1846 = Hit_x24init_0(_S1845, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1847 = _S1846;
        ShadowContext _S1848 = ShadowContext_x24init_0(_S1557, _S1557, _S1844, _S1557, 0U, 0U, false, 0.0f, 0.0f, &_S1847, false);
        bool _S1849;
        if(nee_3)
        {
            _S1849 = _S1801;
        }
        else
        {
            _S1849 = false;
        }
        ShadowContext context_5;
        if(_S1849)
        {
            uint _S1850 = arrivalLobe_0(b_8, (&prev_1)->lobe);
            FKMedium _S1851 = (fcptOutsideMedium((hit_4)));
            FKSurface _S1852 = surface_6;
            FKHit _S1853 = hit_4;
            FKMedium _S1854 = _S1851;
            ShadowContext _S1855 = shadowContext_0(&_S1852, turned_1, extinction_in_0, filling_2, (&ray_3)->unit_direction, b_8, _S1850, (&hit_4)->distance, width_3, &_S1853, _S1768, &_S1854);
            context_5 = _S1855;
        }
        else
        {
            context_5 = _S1848;
        }
        float3  throughput_7;
        float3  lit_0;
        TreeSample light_5;
        if(_S1842)
        {
            float3  _S1856 = (&ray_3)->origin;
            if(_S1768)
            {
                throughput_7 = _S1557;
            }
            else
            {
                throughput_7 = (&surface_6)->smooth_n;
            }
            uint _S1857 = noiseAddress(_S1587, b_8);
            ShadowContext _S1858 = context_5;
            TreeSample _S1859 = sampleLightTree_0(_S1856, throughput_7, (&surface_6)->geometry_n, (&surface_6)->geometry_offset, _S1772, _S1857, &_S1858);
            bool _S1860 = any_1((_S1859.radiance) != _S1557);
            if(_S1860)
            {
                uint _S1861 = (fcptMaxBounces());
                bool _S1862 = b_8 < _S1861;
                if(_S1780)
                {
                    if(_S1768)
                    {
                        TreeSample _S1863 = _S1859;
                        float3  _S1864 = hairLight_0((&surface_6)->hair, (&(&surface_6)->material)->albedo, (&(&surface_6)->material)->specular_tint, (&ray_3)->unit_direction, &_S1863, _S1862);
                        lit_0 = _S1864;
                    }
                    else
                    {
                        TreeSample _S1865 = _S1859;
                        ClosurePair _S1866 = pair_1;
                        float3  _S1867 = closuresLight2_0((&ray_3)->unit_direction, &_S1865, (&surface_6)->smooth_n, (&surface_6)->geometry_n, &_S1866, (&surface_6)->random_state, _S1775, _S1862);
                        lit_0 = _S1867;
                    }
                }
                else
                {
                    if(_S1778)
                    {
                        if(_S1768)
                        {
                            TreeSample _S1868 = _S1859;
                            float3  _S1869 = hairLight_0((&surface_6)->hair, (&(&surface_6)->material)->albedo, (&(&surface_6)->material)->specular_tint, (&ray_3)->unit_direction, &_S1868, _S1862);
                            lit_0 = _S1869;
                        }
                        else
                        {
                            TreeSample _S1870 = _S1859;
                            float3  _S1871 = closuresLight_0((&ray_3)->unit_direction, &_S1870, (&surface_6)->smooth_n, (&surface_6)->geometry_n, (&surface_6)->closure_offset, (&surface_6)->closure_count, (&surface_6)->random_state, wavelength_12, _S1775, _S1862);
                            lit_0 = _S1871;
                        }
                    }
                    else
                    {
                        if(_S1768)
                        {
                            TreeSample _S1872 = _S1859;
                            float3  _S1873 = hairLight_0((&surface_6)->hair, (&(&surface_6)->material)->albedo, (&(&surface_6)->material)->specular_tint, (&ray_3)->unit_direction, &_S1872, _S1862);
                            lit_0 = _S1873;
                        }
                        else
                        {
                            float _S1874 = _S1775.x;
                            float _S1875 = _S1775.y;
                            TreeSample _S1876 = _S1859;
                            BSDFMaterial _S1877 = _S1766;
                            Facets _S1878 = facets_5;
                            float3  _S1879 = lightBSDF_0((&ray_3)->unit_direction, &_S1876, (&surface_6)->smooth_n, (&surface_6)->geometry_n, &_S1877, _S1874, _S1875, _S1862, &_S1878);
                            lit_0 = _S1879;
                        }
                    }
                }
            }
            else
            {
                lit_0 = _S1557;
            }
            light_5 = _S1859;
        }
        else
        {
            light_5 = _S1843;
            lit_0 = _S1557;
        }
        bool _S1880;
        bool viewed_1;
        bool refracted_8;
        bool wrong_side_0;
        bool _S1881;
        bool _S1882;
        float density_11;
        if(_S1828)
        {
            bool _S1883 = !_S1743;
            if(_S1883)
            {
                return _S1558;
            }
            uint _S1884 = extractBits_0(_S1559, 23U, 1U);
            bool _S1885 = _S1823 != (_S1884 == 1U);
            if(_S1885)
            {
                return _S1558;
            }
            float3  throughput_8 = throughput_6 * make_float3 (geometry_density_0);
            float density_12 = density_9 * geometry_density_0;
            if(_S1836)
            {
                _S1880 = _S1563 == 1U;
            }
            else
            {
                _S1880 = false;
            }
            if(_S1880)
            {
                float3  _S1886 = pathColor(throughput_8 * emission_1, spectral_weight_1, wavelength_12);
                return Shift_x24init_0(_S1886 / make_float3 (r_9->jac), density_12 / r_9->jac);
            }
            if(_S1836)
            {
                viewed_1 = _S1563 == 0U;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                bool _S1887 = !nee_3;
                if(_S1887)
                {
                    passes_0 = true;
                }
                else
                {
                    float _S1888 = rgb_to_greyscale(light_5.radiance);
                    passes_0 = !(_S1888 > 0.0f);
                }
                if(passes_0)
                {
                    return _S1558;
                }
                float3  _S1889 = pathColor(throughput_8 * lit_0, spectral_weight_1, wavelength_12);
                return Shift_x24init_0(_S1889 / make_float3 (r_9->jac), density_12 / r_9->jac);
            }
            if(_S1836)
            {
                refracted_8 = _S1563 == 4U;
            }
            else
            {
                refracted_8 = false;
            }
            if(refracted_8)
            {
                bool _S1890 = !nee_3;
                if(_S1890)
                {
                    return _S1558;
                }
                if(_S1768)
                {
                    Facets _S1891 = drawFacets((&ray_3)->unit_direction, (&surface_6)->smooth_n, _S1766, (&surface_6)->random_state);
                    facets_5 = _S1891;
                }
                float3  _S1892 = r_9->dir;
                float _S1893 = environmentPdf_0(r_9->dir);
                BSDFMaterial _S1894 = _S1766;
                Facets _S1895 = facets_5;
                FixedArray<float3 , 6>  terms_2;
                uint active_3;
                float3  _S1896 = skyLobes_0((&ray_3)->unit_direction, _S1892, (&surface_6)->smooth_n, (&surface_6)->geometry_n, &_S1894, _S1775, is_inside_5, &_S1895, _S1893, &terms_2, &active_3);
                bool _S1897 = (fcptWorldReadsPath());
                if(_S1897)
                {
                    float3  _S1898 = skyColor_0(_S1892, b_8 + 1U, active_3, terms_2[int(0)], terms_2[int(1)], terms_2[int(2)], terms_2[int(3)], terms_2[int(4)], terms_2[int(5)]);
                    float3  _S1899 = pathColor(throughput_8 * (_S1898 * r_9->radiance), spectral_weight_1, wavelength_12);
                    return Shift_x24init_0(_S1899 / make_float3 (r_9->jac), density_12 / r_9->jac);
                }
                float3  _S1900 = pathColor(throughput_8 * _S1896 * r_9->radiance, spectral_weight_1, wavelength_12);
                return Shift_x24init_0(_S1900 / make_float3 (r_9->jac), density_12 / r_9->jac);
            }
            uint _S1901 = extractBits_0(_S1559, 21U, 1U);
            bool _S1902 = nee_3 != (_S1901 == 1U);
            if(_S1902)
            {
                return _S1558;
            }
            throughput_7 = throughput_8;
            density_11 = density_12;
        }
        else
        {
            if(replay_2)
            {
                _S1880 = _S1829;
            }
            else
            {
                _S1880 = false;
            }
            if(_S1880)
            {
                bool _S1903 = !scatter_2;
                if(_S1903)
                {
                    viewed_1 = true;
                }
                else
                {
                    bool _S1904 = _S1562 != 1U;
                    if(_S1904)
                    {
                        viewed_1 = _S1562 != 3U;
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
                bool _S1905 = _S1562 == 2U;
                if(_S1905)
                {
                    passes_0 = nee_3;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1743;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1563 == 4U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    if(_S1768)
                    {
                        return _S1558;
                    }
                    uint _S1906 = noiseAddress(_S1587, b_8);
                    FKRay _S1907 = ray_3;
                    BSDFMaterial _S1908 = _S1766;
                    Facets _S1909 = facets_5;
                    ShadowContext _S1910 = context_5;
                    SkySample _S1911 = sampleSky_0(&_S1907, (&surface_6)->smooth_n, (&surface_6)->geometry_n, (&surface_6)->geometry_offset, &_S1908, _S1775, is_inside_5, _S1906, &_S1909, &_S1910);
                    float3  _S1912 = pathColor(throughput_6 * _S1911.color, spectral_weight_1, wavelength_12);
                    return Shift_x24init_0(_S1912, 1.0f);
                }
                if(_S1905)
                {
                    passes_0 = nee_3;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1743;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float _S1913 = rgb_to_greyscale(light_5.radiance);
                    bool _S1914 = !(_S1913 > 0.0f);
                    if(_S1914)
                    {
                        return _S1558;
                    }
                    float3  _S1915 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_12);
                    return Shift_x24init_0(_S1915, 1.0f);
                }
                if(_S1574)
                {
                    passes_0 = _S1563 == 2U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1552;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float3  _S1916 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_12);
                    return Shift_x24init_0(_S1916, 1.0f);
                }
                if(_S1574)
                {
                    passes_0 = _S1563 == 1U;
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
                    passes_0 = !_S1743;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float3  _S1917 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_12);
                    return Shift_x24init_0(_S1917, 1.0f);
                }
                return _S1558;
            }
            else
            {
                if(_S1800)
                {
                    refracted_8 = scatter_2;
                }
                else
                {
                    refracted_8 = false;
                }
                if(refracted_8)
                {
                    bool _S1918 = b_8 > 0U;
                    if(_S1918)
                    {
                        Reservoir candidate_5 = chain_1;
                        if(_S1815)
                        {
                            float3  _S1919 = safeDivide(throughput_6 * emission_1, chain_throughput_1);
                            (&candidate_5)->radiance = _S1919;
                        }
                        else
                        {
                            if(_S1743)
                            {
                                candidate_5 = here_0;
                            }
                        }
                        float3  _S1920 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_12);
                        Reservoir _S1921 = withEnd(candidate_5, 1U, b_8, _S1920);
                        offer(sel_8, _S1921, _S1920 * make_float3 (scale_4) / make_float3 (density_9));
                    }
                    else
                    {
                        float3  _S1922 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_12);
                        float3  _S1923 = sel_8->glow + _S1922;
                        sel_8->glow = _S1923;
                    }
                    if(nee_3)
                    {
                        float3  _S1924 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_12);
                        Reservoir candidate_6 = chain_1;
                        if(_S1815)
                        {
                            float3  _S1925 = safeDivide(_S1924, chain_throughput_1);
                            (&candidate_6)->radiance = _S1925;
                        }
                        else
                        {
                            if(_S1743)
                            {
                                candidate_6 = here_0;
                                uint _S1926 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S1926;
                                (&candidate_6)->dir = light_5.dir;
                                (&candidate_6)->radiance = light_5.radiance;
                            }
                            else
                            {
                                uint _S1927 = insertBits_0(_S1589, b_8 + 1U, 5U, 5U);
                                uint _S1928 = insertBits_0(_S1927, 2U, 10U, 2U);
                                (&candidate_6)->path = _S1928;
                            }
                        }
                        Reservoir _S1929 = withEnd(candidate_6, 0U, b_8, _S1924);
                        offer(sel_8, _S1929, _S1924 * make_float3 (scale_4) / make_float3 (density_9));
                    }
                    if(nee_3)
                    {
                        if(_S1768)
                        {
                            wrong_side_0 = false;
                        }
                        else
                        {
                            bool _S1930 = environmentMapped_0();
                            wrong_side_0 = _S1930;
                        }
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        uint _S1931 = (fcptMaxBounces());
                        _S1881 = b_8 < _S1931;
                    }
                    else
                    {
                        _S1881 = false;
                    }
                    if(_S1881)
                    {
                        _S1882 = !_S1778;
                    }
                    else
                    {
                        _S1882 = false;
                    }
                    if(_S1882)
                    {
                        uint _S1932 = noiseAddress(_S1587, b_8);
                        FKRay _S1933 = ray_3;
                        BSDFMaterial _S1934 = _S1766;
                        Facets _S1935 = facets_5;
                        ShadowContext _S1936 = context_5;
                        SkySample _S1937 = sampleSky_0(&_S1933, (&surface_6)->smooth_n, (&surface_6)->geometry_n, (&surface_6)->geometry_offset, &_S1934, _S1775, is_inside_5, _S1932, &_S1935, &_S1936);
                        float3  _S1938 = pathColor(throughput_6 * _S1937.color, spectral_weight_1, wavelength_12);
                        Reservoir candidate_7 = chain_1;
                        if(_S1815)
                        {
                            float3  _S1939 = safeDivide(_S1938, chain_throughput_1);
                            (&candidate_7)->radiance = _S1939;
                        }
                        else
                        {
                            if(_S1743)
                            {
                                candidate_7 = here_0;
                                uint _S1940 = insertBits_0((&candidate_7)->path, 1U, 21U, 1U);
                                (&candidate_7)->path = _S1940;
                                (&candidate_7)->dir = _S1937.dir;
                                (&candidate_7)->radiance = _S1937.radiance;
                            }
                            else
                            {
                                uint _S1941 = insertBits_0(_S1589, b_8 + 1U, 5U, 5U);
                                uint _S1942 = insertBits_0(_S1941, 2U, 10U, 2U);
                                (&candidate_7)->path = _S1942;
                            }
                        }
                        Reservoir _S1943 = withEnd(candidate_7, 4U, b_8, _S1938);
                        offer(sel_8, _S1943, _S1938 * make_float3 (scale_4) / make_float3 (density_9));
                    }
                }
            }
            throughput_7 = throughput_6;
            density_11 = density_9;
        }
        if(scatter_2)
        {
            uint _S1944 = (fcptMaxBounces());
            _S1880 = b_8 <= _S1944;
        }
        else
        {
            _S1880 = false;
        }
        bool _S1945;
        bool _S1946;
        bool _S1947;
        bool straight_0;
        bool _S1948;
        bool _S1949;
        bool _S1950;
        bool _S1951;
        bool _S1952;
        bool _S1953;
        bool _S1954;
        bool _S1955;
        bool _S1956;
        bool _S1957;
        bool _S1958;
        bool _S1959;
        bool _S1960;
        bool _S1961;
        bool _S1962;
        bool _S1963;
        bool _S1964;
        bool _S1965;
        uint b_10;
        uint b_11;
        float3  throughput_9;
        float3  f_17;
        float3  throughput_10;
        float3  throughput_11;
        float density_13;
        float sky_pdf_3;
        float spread_4;
        if(_S1880)
        {
            if(replay_2)
            {
                viewed_1 = _S1829;
            }
            else
            {
                viewed_1 = false;
            }
            uint _S1966 = extractBits_0(_S1559, 15U, 3U);
            uint _S1967 = extractBits_0(_S1559, 18U, 3U);
            uint _S1968 = _slang_select(_S1828, _S1967,_S1966);
            float3  _S1969 = r_9->dir;
            bool refracted_9 = _S1968 == 1U;
            SampleBSDF _S1970 = SampleBSDF_x24init_0(_S1557, _S1557, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_5 = _S1970;
            if(viewed_1)
            {
                uint _S1971 = extractBits_0(_S1559, 22U, 1U);
                bool _S1972 = is_inside_5 != (_S1971 == 1U);
                if(_S1972)
                {
                    return _S1558;
                }
                bool _S1973 = _S1562 == 1U;
                if(_S1973)
                {
                    float3  _S1974 = (fcptHitPosition((_S1576)));
                    throughput_9 = _S1974;
                }
                else
                {
                    throughput_9 = reconnection_0;
                }
                if(refracted_9)
                {
                    refracted_8 = true;
                }
                else
                {
                    BSDFMaterial _S1975 = _S1766;
                    bool _S1976 = isTranslucent_0(&_S1975);
                    if(_S1976)
                    {
                        refracted_8 = _S1968 == 0U;
                    }
                    else
                    {
                        refracted_8 = false;
                    }
                    if(refracted_8)
                    {
                        float3  _S1977 = (&surface_6)->smooth_n;
                        float3  _S1978 = throughput_9 - (&ray_3)->origin;
                        float3  _S1979 = _slang_select(_S1973, _S1978,_S1969);
                        wrong_side_0 = (dot_0(_S1977, _S1979) * _S1744) < 0.0f;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    refracted_8 = wrong_side_0;
                }
                if(_S1973)
                {
                    float3  _S1980 = (&ray_3)->origin;
                    float _S1981 = (&surface_6)->geometry_offset;
                    float3  _S1982 = (&surface_6)->smooth_n;
                    float3  _S1983 = - (&surface_6)->smooth_n;
                    bool _S1984 = is_inside_5 != refracted_8;
                    float3  _S1985 = _slang_select(_S1984, _S1983,_S1982);
                    float3  _S1986 = throughput_9 - (_S1980 + make_float3 (_S1981) * _S1985);
                    float3  _S1987 = ((((_S1986)) * make_float3(rnorm3df(((_S1986)).x, ((_S1986)).y, ((_S1986)).z))));
                    f_17 = _S1987;
                }
                else
                {
                    f_17 = _S1969;
                }
                if(_S1768)
                {
                    wrong_side_0 = false;
                }
                else
                {
                    bool _S1988 = wrongSide_0(is_inside_5, refracted_8, f_17, (&surface_6)->geometry_n);
                    wrong_side_0 = _S1988;
                }
                if(wrong_side_0)
                {
                    return _S1558;
                }
                float3  _S1989 = throughput_9;
                throughput_9 = f_17;
                b_10 = _S1968;
                wrong_side_0 = false;
                f_17 = _S1989;
            }
            else
            {
                bool _S1990 = !_S1828;
                if(_S1990)
                {
                    SampleBSDF bsdf_sampled_0;
                    SampleBSDF _S1991;
                    if(_S1780)
                    {
                        if(_S1768)
                        {
                            SampleBSDF _S1992 = (fcptSampleHair(((&surface_6)->hair), (_S1766.albedo), (_S1766.specular_tint), ((&ray_3)->unit_direction), ((&surface_6)->random_state)));
                            _S1991 = _S1992;
                        }
                        else
                        {
                            float3  _S1993 = (&ray_3)->unit_direction;
                            float3  _S1994 = (&surface_6)->smooth_n;
                            ClosurePair _S1995 = pair_1;
                            float _S1996 = _S1775.x;
                            float _S1997 = _S1775.y;
                            uint _S1998 = (&surface_6)->random_state;
                            float _S1999 = _S1995.wa + _S1995.wb;
                            Random _S2000 = draw(_S1998, 2147483650U);
                            bool _S2001 = (_S2000.value * _S1999) >= (_S1995.wa);
                            BSDFMaterial material_29;
                            if(_S2001)
                            {
                                material_29 = _S1995.b;
                            }
                            else
                            {
                                material_29 = _S1995.a;
                            }
                            Facets _S2002 = drawFacets(_S1993, _S1994, material_29, _S1998);
                            SampleBSDF _S2003 = sampleBSDF(_S1993, _S1994, material_29, _S1996, _S1997, _S2002, _S1998, _S1845);
                            SampleBSDF sample_2 = _S2003;
                            float3  _S2004 = (&sample_2)->throughput * make_float3 (_S1999);
                            (&sample_2)->throughput = _S2004;
                            bool _S2005 = ((&sample_2)->pdf) > 0.0f;
                            if(_S2005)
                            {
                                float3  _S2006 = (&sample_2)->unit_direction;
                                bool _S2007 = (&sample_2)->refracted;
                                float3  _S2008 = reflectedHalf(_S1993, _S2006);
                                float3  _S2009 = refractedHalf(_S1993, _S2006, _S1994, _S1996, _S1997);
                                float3  _S2010 = _slang_select(_S2007, _S2009,_S2008);
                                (&sample_2)->pdf = 0.0f;
                                for(;;)
                                {
                                    Facets _S2011 = drawFacets(_S1993, _S1994, _S1995.a, _S1998);
                                    float3  _S2012 = reflectedHalf(_S1993, _S2006);
                                    float3  _S2013 = _S2011.coat_h;
                                    bool _S2014 = (dot_0(_S2013, _S2013)) > 0.0f;
                                    float3  _S2015 = _slang_select(_S2014, _S2012,_S1557);
                                    FixedArray<float3 , 6>  throughputs_5;
                                    FixedArray<float, 6>  pdfs_6;
                                    BSDF(_S1993, _S2006, _S1994, _S1995.a, _S1996, _S1997, _S2007, Facets_x24init_0(_S2010, _S2015), &throughputs_5, &pdfs_6);
                                    b_10 = 0U;
                                    throughput_9 = _S1557;
                                    for(;;)
                                    {
                                        if(b_10 < 6U)
                                        {
                                        }
                                        else
                                        {
                                            break;
                                        }
                                        float3  f_18 = throughput_9 + make_float3 (_S1995.wa) * throughputs_5[b_10] * make_float3 (pdfs_6[b_10]);
                                        float _S2016 = (&sample_2)->pdf + _S1995.wa / _S1999 * pdfs_6[b_10];
                                        (&sample_2)->pdf = _S2016;
                                        uint i_31 = b_10 + 1U;
                                        b_10 = i_31;
                                        throughput_9 = f_18;
                                    }
                                    break;
                                }
                                for(;;)
                                {
                                    Facets _S2017 = drawFacets(_S1993, _S1994, _S1995.b, _S1998);
                                    float3  _S2018 = reflectedHalf(_S1993, _S2006);
                                    float3  _S2019 = _S2017.coat_h;
                                    bool _S2020 = (dot_0(_S2019, _S2019)) > 0.0f;
                                    float3  _S2021 = _slang_select(_S2020, _S2018,_S1557);
                                    FixedArray<float3 , 6>  throughputs_6;
                                    FixedArray<float, 6>  pdfs_7;
                                    BSDF(_S1993, _S2006, _S1994, _S1995.b, _S1996, _S1997, _S2007, Facets_x24init_0(_S2010, _S2021), &throughputs_6, &pdfs_7);
                                    b_11 = 0U;
                                    f_17 = throughput_9;
                                    for(;;)
                                    {
                                        if(b_11 < 6U)
                                        {
                                        }
                                        else
                                        {
                                            break;
                                        }
                                        float3  f_19 = f_17 + make_float3 (_S1995.wb) * throughputs_6[b_11] * make_float3 (pdfs_7[b_11]);
                                        float _S2022 = (&sample_2)->pdf + _S1995.wb / _S1999 * pdfs_7[b_11];
                                        (&sample_2)->pdf = _S2022;
                                        uint i_32 = b_11 + 1U;
                                        b_11 = i_32;
                                        f_17 = f_19;
                                    }
                                    break;
                                }
                            }
                            SampleBSDF _S2023 = sample_2;
                            _S1991 = _S2023;
                        }
                        bsdf_sampled_0 = _S1991;
                    }
                    else
                    {
                        if(_S1778)
                        {
                            if(_S1768)
                            {
                                SampleBSDF _S2024 = (fcptSampleHair(((&surface_6)->hair), (_S1766.albedo), (_S1766.specular_tint), ((&ray_3)->unit_direction), ((&surface_6)->random_state)));
                                _S1991 = _S2024;
                            }
                            else
                            {
                                SampleBSDF _S2025 = sampleClosures((&ray_3)->unit_direction, (&surface_6)->smooth_n, (&surface_6)->closure_offset, (&surface_6)->closure_count, wavelength_12, _S1775.x, _S1775.y, (&surface_6)->random_state);
                                _S1991 = _S2025;
                            }
                            bsdf_sampled_0 = _S1991;
                        }
                        else
                        {
                            if(_S1768)
                            {
                                SampleBSDF _S2026 = (fcptSampleHair(((&surface_6)->hair), (_S1766.albedo), (_S1766.specular_tint), ((&ray_3)->unit_direction), ((&surface_6)->random_state)));
                                _S1991 = _S2026;
                            }
                            else
                            {
                                SampleBSDF _S2027 = sampleBSDF((&ray_3)->unit_direction, (&surface_6)->smooth_n, _S1766, _S1775.x, _S1775.y, facets_5, (&surface_6)->random_state, _S1845);
                                _S1991 = _S2027;
                            }
                            bsdf_sampled_0 = _S1991;
                        }
                    }
                    if(_S1768)
                    {
                        refracted_8 = !(((&bsdf_sampled_0)->pdf) > 0.0f);
                    }
                    else
                    {
                        refracted_8 = false;
                    }
                    if(refracted_8)
                    {
                        if(replay_2)
                        {
                            return _S1558;
                        }
                        break;
                    }
                    if(_S1768)
                    {
                        wrong_side_0 = false;
                    }
                    else
                    {
                        bool _S2028 = wrongSide_0(is_inside_5, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, (&surface_6)->geometry_n);
                        wrong_side_0 = _S2028;
                    }
                    if(wrong_side_0)
                    {
                        _S1881 = (_S1766.transmission) > 0.0f;
                    }
                    else
                    {
                        _S1881 = false;
                    }
                    if(_S1881)
                    {
                        float _S2029 = _S1775.x;
                        float _S2030 = _S1775.y;
                        Facets _S2031 = drawFacets((&bsdf_sampled_0)->unit_direction, (&surface_6)->geometry_n, _S1766, (&bsdf_sampled_0)->random_state);
                        SampleBSDF _S2032 = sampleBSDF((&bsdf_sampled_0)->unit_direction, (&surface_6)->geometry_n, _S1766, _S2029, _S2030, _S2031, (&bsdf_sampled_0)->random_state, _S1845);
                        (&bsdf_sampled_0)->unit_direction = _S2032.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S2032.refracted;
                        (&bsdf_sampled_0)->throughput = _S2032.throughput;
                        (&bsdf_sampled_0)->lobe = _S2032.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S2033 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, (&surface_6)->geometry_n)) * (&surface_6)->geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S2033;
                        }
                    }
                    uint _S2034 = (&bsdf_sampled_0)->lobe;
                    float3  _S2035 = (&bsdf_sampled_0)->unit_direction;
                    bool _S2036 = (&bsdf_sampled_0)->refracted;
                    lobe_5 = bsdf_sampled_0;
                    float _S2037 = (&bsdf_sampled_0)->pdf;
                    float _S2038 = _slang_select(wrong_side_0, 0.0f,_S2037);
                    (&lobe_5)->pdf = _S2038;
                    throughput_9 = _S2035;
                    b_10 = _S2034;
                    refracted_8 = _S2036;
                }
                else
                {
                    throughput_9 = _S1969;
                    b_10 = _S1968;
                    wrong_side_0 = false;
                    refracted_8 = refracted_9;
                }
                f_17 = reconnection_0;
            }
            if(viewed_1)
            {
                _S1881 = true;
            }
            else
            {
                _S1881 = _S1828;
            }
            if(_S1881)
            {
                if(_S1768)
                {
                    SampleBSDF _S2039 = (fcptConnectHair(((&surface_6)->hair), (_S1766.albedo), (_S1766.specular_tint), ((&ray_3)->unit_direction), (throughput_9)));
                    lobe_5 = _S2039;
                }
                else
                {
                    float3  _S2040 = (&ray_3)->unit_direction;
                    float3  _S2041 = negate_0(_S2040);
                    float _S2042 = sign_0(_S1744);
                    float3  _S2043 = (&surface_6)->smooth_n * make_float3 (_S2042);
                    float _S2044 = dot_0(_S2043, throughput_9);
                    float _S2045 = _S1766.roughness;
                    float _S2046 = _S2045 * _S2045;
                    AnisotropicFrame _S2047 = anisotropicFrame(_S1766, _S2043);
                    SheenProfile _S2048 = sheenProfile(_S2041, _S2043, _S1766);
                    CoatFrame _S2049 = coatFrame(_S1766, _S2043);
                    float3  _S2050 = coatSeries(_S2049, _S1766);
                    float3  _S2051 = reflectedHalf(_S2040, throughput_9);
                    bool _S2052 = b_10 == 1U;
                    if(_S2052)
                    {
                        float3  _S2053 = refractedHalf(_S2040, throughput_9, (&surface_6)->smooth_n, _S1775.x, _S1775.y);
                        throughput_10 = _S2053;
                    }
                    else
                    {
                        throughput_10 = _S2051;
                    }
                    Facets _S2054 = facets_5;
                    float3  _S2055 = facets_5.coat_h;
                    bool _S2056 = (dot_0(_S2055, _S2055)) > 0.0f;
                    float3  _S2057 = _slang_select(_S2056, _S2051,_S1557);
                    float _S2058 = _S1775.x;
                    float _S2059 = _S1775.y;
                    Weights _S2060 = lobeWeights(_S2040, _S2041, _S2043, facets_5.h, _S2054.coat_h, throughput_10, _S2057, _S2047, _S2048, _S2049, _S2050, _S1766, _S2058, _S2059);
                    switch(b_10)
                    {
                    case 0U:
                        {
                            float _S2061 = diffusePDF(_S2044, (F32_abs((_S1744))), _S1766, _S2060);
                            float3  _S2062 = diffuseBSDF(throughput_9, _S2043, _S1766, _S2060);
                            density_13 = _S2061;
                            throughput_11 = _S2062;
                            break;
                        }
                    case 1U:
                        {
                            float _S2063 = dot_0(throughput_9, throughput_10);
                            float _S2064 = vndfPDF(_S2041, throughput_10, _S2043, (F32_abs((_S1744))), _S2046, _S2047, _S2060.v_dot_h);
                            float _S2065 = refractPDF(_S2063, _S2064, _S2060, _S2058, _S2059);
                            float _S2066 = maskingG1(throughput_9, _S2043, -1.0f, _S2046, _S2047);
                            float3  _S2067 = refractBSDF(_S2066, _S1766, _S2060);
                            density_13 = _S2065;
                            throughput_11 = _S2067;
                            break;
                        }
                    case 4U:
                        {
                            float _S2068 = sheenVelvetPDF(_S2044, (F32_abs((_S1744))), _S2060);
                            float3  _S2069 = sheenVelvetBSDF(throughput_9, _S2041, _S2051, _S2043, _S1766, _S2060);
                            density_13 = _S2068;
                            throughput_11 = _S2069;
                            break;
                        }
                    case 5U:
                        {
                            float _S2070 = coatPDF(_S2041, _S2057, _S2049, _S2060);
                            float3  _S2071 = coatBSDF(_S2060);
                            density_13 = _S2070;
                            throughput_11 = _S2071;
                            break;
                        }
                    case 6U:
                        {
                            ToonProfile _S2072 = toonProfile(_S2041, _S2043, _S1766);
                            float _S2073 = toonPDF(throughput_9, _S2043, _S2072, _S2060);
                            float3  _S2074 = toonBSDF(throughput_9, _S2043, _S2072, _S2060);
                            density_13 = _S2073;
                            throughput_11 = _S2074;
                            break;
                        }
                    default:
                        {
                            float _S2075 = vndfPDF(_S2041, throughput_10, _S2043, (F32_abs((_S1744))), _S2046, _S2047, _S2060.v_dot_h);
                            float _S2076 = reflectPDF(_S2075, _S2060);
                            float _S2077 = maskingG1(throughput_9, _S2043, 1.0f, _S2046, _S2047);
                            float3  _S2078 = reflectBSDF(_S2077, _S2060);
                            density_13 = _S2076;
                            throughput_11 = _S2078;
                            break;
                        }
                    }
                    bool _S2079 = density_13 > 0.0f;
                    if(_S2079)
                    {
                        SampleBSDF _S2080 = SampleBSDF_x24init_0(throughput_9, throughput_11, (&surface_6)->random_state, _S2052, b_10, density_13);
                        lobe_5 = _S2080;
                    }
                }
            }
            bool _S2081 = b_10 == 0U;
            if(_S2081)
            {
                _S1882 = true;
            }
            else
            {
                _S1882 = b_10 == 4U;
            }
            if(_S1882)
            {
                _S1945 = true;
            }
            else
            {
                _S1945 = b_10 == 6U;
            }
            bool _S2082 = b_10 == 5U;
            float _S2083 = _slang_select(_S2082, _S1766.coat_roughness,_S1766.roughness);
            if(_S1768)
            {
                _S1946 = false;
            }
            else
            {
                bool _S2084 = !_S1945;
                if(_S2084)
                {
                    bool _S2085 = _S2083 == 0.0f;
                    if(_S2085)
                    {
                        _S1946 = true;
                    }
                    else
                    {
                        bool _S2086 = b_10 == 1U;
                        if(_S2086)
                        {
                            _S1946 = (_S1775.x) == (_S1775.y);
                        }
                        else
                        {
                            _S1946 = false;
                        }
                    }
                }
                else
                {
                    _S1946 = false;
                }
            }
            bool _S2087 = !_S1768;
            if(_S2087)
            {
                _S1947 = b_10 == 1U;
            }
            else
            {
                _S1947 = false;
            }
            if(_S1947)
            {
                straight_0 = (_S1766.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_0)
            {
                _S1948 = _S2087;
            }
            else
            {
                _S1948 = false;
            }
            if(_S1948)
            {
                _S1949 = b_10 == 1U;
            }
            else
            {
                _S1949 = false;
            }
            if(_S1949)
            {
                _S1950 = (_S1775.x) == (_S1775.y);
            }
            else
            {
                _S1950 = false;
            }
            BSDFMaterial _S2088 = _S1766;
            bool _S2089 = isTranslucent_0(&_S2088);
            if(_S2089)
            {
                _S1951 = _S2081;
            }
            else
            {
                _S1951 = false;
            }
            if(_S1951)
            {
                _S1952 = (dot_0(throughput_9, (&surface_6)->geometry_n)) < 0.0f;
            }
            else
            {
                _S1952 = false;
            }
            if(nee_3)
            {
                _S1953 = !_S1946;
            }
            else
            {
                _S1953 = false;
            }
            if(_S1953)
            {
                _S1954 = !wrong_side_0;
            }
            else
            {
                _S1954 = false;
            }
            if(_S1954)
            {
                float _S2090 = (&lobe_5)->pdf;
                float3  _S2091 = (&ray_3)->origin;
                float3  _S2092 = (&surface_6)->smooth_n;
                float3  _S2093 = _slang_select(_S1772, _S1557,_S2092);
                float3  _S2094 = (&ray_3)->origin;
                float _S2095 = (&surface_6)->geometry_offset;
                float3  _S2096 = (&surface_6)->smooth_n;
                float3  _S2097 = - (&surface_6)->smooth_n;
                float3  _S2098 = _slang_select(_S1952, _S2097,_S2096);
                NEEVertex _S2099 = NEEVertex_x24init_0(false, _S2090, _S2091, _S2093, _S2094 + make_float3 (_S2095) * _S2098);
                nee_vertex_1 = _S2099;
            }
            else
            {
                if(_S1768)
                {
                    _S1955 = true;
                }
                else
                {
                    bool _S2100 = b_10 != 1U;
                    if(_S2100)
                    {
                        _S1955 = true;
                    }
                    else
                    {
                        _S1955 = (_S1775.x) != (_S1775.y);
                    }
                }
                if(_S1955)
                {
                    (&nee_vertex_1)->none = true;
                }
            }
            bool _S2101 = !_S1778;
            if(_S2101)
            {
                _S1955 = ((&lobe_5)->pdf) > 0.0f;
            }
            else
            {
                _S1955 = false;
            }
            if(_S1955)
            {
                if(_S1945)
                {
                    _S1956 = true;
                }
                else
                {
                    _S1956 = ((&lobe_5)->pdf * (&prev_1)->cos / ((&hit_4)->distance * (&hit_4)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S1956 = false;
            }
            if(_S2101)
            {
                _S1957 = ((&lobe_5)->pdf) > 0.0f;
            }
            else
            {
                _S1957 = false;
            }
            if(_S1957)
            {
                if(_S1945)
                {
                    _S1958 = true;
                }
                else
                {
                    _S1958 = _S2083 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1958 = false;
            }
            if(_S1828)
            {
                bool _S2102 = !_S1956;
                if(_S2102)
                {
                    return _S1558;
                }
                bool _S2103 = _S1563 != 1U;
                if(_S2103)
                {
                    _S1959 = _S1563 != 2U;
                }
                else
                {
                    _S1959 = false;
                }
                if(_S1959)
                {
                    if(_S1836)
                    {
                        passes_0 = _S1571;
                    }
                    else
                    {
                        passes_0 = false;
                    }
                    if(passes_0)
                    {
                        float _S2104 = (&lobe_5)->pdf;
                        float _S2105 = _slang_select(nee_3, _S2104,0.0f);
                        float _S2106 = escapeWeight_0(_S2105, _S1969);
                        density_13 = _S2106;
                    }
                    else
                    {
                        density_13 = 1.0f;
                    }
                    return Shift_x24init_0(throughput_7 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf)) * r_9->radiance * make_float3 (density_13) / make_float3 (r_9->jac), density_11 * (&lobe_5)->pdf / r_9->jac);
                }
                float3  _S2107 = throughput_7 * make_float3 ((&lobe_5)->pdf);
                float _S2108 = density_11 * (&lobe_5)->pdf;
                throughput_10 = _S2107;
                density_13 = _S2108;
            }
            else
            {
                throughput_10 = throughput_7;
                density_13 = density_11;
            }
            uint _S2109 = (fcptLayers((hit_4)));
            bool _S2110 = _S2109 > 1U;
            if(_S2110)
            {
                _S1959 = (b_10 == 1U) != passes_0;
            }
            else
            {
                _S1959 = false;
            }
            if(viewed_1)
            {
                _S1960 = _S1959;
            }
            else
            {
                _S1960 = false;
            }
            if(_S1960)
            {
                return _S1558;
            }
            if(replay_2)
            {
                _S1961 = b_8 <= _S1575;
            }
            else
            {
                _S1961 = false;
            }
            if(_S1961)
            {
                _S1962 = _S1743;
            }
            else
            {
                _S1962 = false;
            }
            if(_S1962)
            {
                _S1963 = _S1956;
            }
            else
            {
                _S1963 = false;
            }
            if(_S1963)
            {
                _S1964 = true;
            }
            else
            {
                if(viewed_1)
                {
                    _S1964 = !_S1958;
                }
                else
                {
                    _S1964 = false;
                }
            }
            if(_S1964)
            {
                return _S1558;
            }
            if(viewed_1)
            {
                float3  _S2111 = throughput_10 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf));
                float _S2112 = (&lobe_5)->pdf;
                throughput_11 = _S2111;
                sky_pdf_3 = _S2112;
            }
            else
            {
                float3  _S2113 = throughput_10 * max_0((&lobe_5)->throughput, _S1557);
                throughput_11 = _S2113;
                sky_pdf_3 = density_13;
            }
            if(_S1800)
            {
                _S1965 = !_S1815;
            }
            else
            {
                _S1965 = false;
            }
            bool _S2114;
            if(_S1965)
            {
                _S2114 = _S1743;
            }
            else
            {
                _S2114 = false;
            }
            bool _S2115;
            if(_S2114)
            {
                _S2115 = _S1956;
            }
            else
            {
                _S2115 = false;
            }
            float3  chain_throughput_2;
            if(_S2115)
            {
                chain_1 = here_0;
                uint _S2116 = insertBits_0((&chain_1)->path, b_10, 18U, 3U);
                uint _S2117 = _slang_select(nee_3, 1U,0U);
                uint _S2118 = insertBits_0(_S2116, _S2117, 21U, 1U);
                (&chain_1)->path = _S2118;
                float _S2119 = (&chain_1)->jac * (&lobe_5)->pdf;
                (&chain_1)->jac = _S2119;
                (&chain_1)->dir = throughput_9;
                chain_throughput_2 = throughput_11;
            }
            else
            {
                chain_throughput_2 = chain_throughput_1;
            }
            Vertex _S2120 = Vertex_x24init_0(_S1958, b_10, (&lobe_5)->pdf, (F32_abs((dot_0((&surface_6)->geometry_n, throughput_9)))), is_inside_5);
            prev_1 = _S2120;
            float _S2121 = (&lobe_5)->pdf;
            bool _S2122 = b_10 == 1U;
            bool _S2123;
            if(_S2122)
            {
                _S2123 = (_S1775.x) == (_S1775.y);
            }
            else
            {
                _S2123 = false;
            }
            float sky_pdf_4 = _slang_select(_S2123, sky_pdf_1,_S2121);
            float sky_pdf_5 = _slang_select(_S1778, 0.0f,sky_pdf_4);
            float _S2124 = _slang_select(_S1768, 0.0f,sky_pdf_5);
            float _S2125 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_5)->pdf))))), (3.14159274101257324f)));
            bool _S2126 = !_S1946;
            float _S2127 = _slang_select(_S2126, _S2125,0.0f);
            float _S2128 = spread_1 + _S2127;
            bool _S2129;
            if(refracted_8)
            {
                _S2129 = !_S1952;
            }
            else
            {
                _S2129 = false;
            }
            bool is_inside_6;
            if(_S2129)
            {
                bool _S2130 = !is_inside_5;
                is_inside_6 = _S2130;
            }
            else
            {
                is_inside_6 = is_inside_5;
            }
            FKSurface _S2131 = surface_6;
            bool _S2132 = boundsVolume_0(&_S2131);
            bool _S2133;
            if(_S2132)
            {
                _S2133 = !_S1959;
            }
            else
            {
                _S2133 = false;
            }
            if(_S2133)
            {
                FKSurface faced_2 = surface_6;
                float3  _S2134 = (&surface_6)->geometry_n;
                float3  _S2135 = - (&surface_6)->geometry_n;
                float3  _S2136 = _slang_select(turned_1, _S2135,_S2134);
                (&faced_2)->geometry_n = _S2136;
                FKMedium _S2137 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S2138 = (fcptOutsideMedium((hit_4)));
                FKSurface _S2139 = faced_2;
                FKMedium _S2140 = _S2137;
                FKMedium _S2141 = _S2138;
                MediumSides _S2142 = mediumSides_0(&_S2139, &_S2140, filling_2, (&ray_3)->unit_direction, &_S2141);
                bool _S2143 = ((dot_0(throughput_9, (&surface_6)->geometry_n)) > 0.0f) == ((dot_0((&surface_6)->geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S2144 = _slang_select(_S2143, _S2142.front.scatter,_S2142.behind.scatter);
                scatter_in_0 = _S2144;
                float3  _S2145 = scatter_in_0;
                float _S2146 = upsample(scatter_in_0, wavelength_12);
                float3  _S2147 = make_float3 (_S2146);
                float3  _S2148 = _slang_select(_S1823, _S2147,_S2145);
                scatter_in_0 = _S2148;
                float3  _S2149 = _slang_select(_S2143, _S2142.front.extinction,_S2142.behind.extinction);
                extinction_in_0 = _S2149;
                float3  _S2150 = extinction_in_0;
                float _S2151 = upsample(extinction_in_0, wavelength_12);
                float3  _S2152 = make_float3 (_S2151);
                float3  _S2153 = _slang_select(_S1823, _S2152,_S2150);
                extinction_in_0 = _S2153;
                float _S2154 = _slang_select(_S2143, _S2142.front.g,_S2142.behind.g);
                g_in_0 = _S2154;
                uint _S2155 = _S2142.fillings.x;
                uint _S2156 = _S2142.fillings.y;
                uint _S2157 = _slang_select(_S2143, _S2156,_S2155);
                bool _S2158 = (fcptVaryingUsed());
                uint _S2159 = _slang_select(_S2158, _S2157,4294967295U);
                filling_2 = _S2159;
            }
            (&ray_3)->unit_direction = throughput_9;
            bool _S2160 = !_S1959;
            if(_S2160)
            {
                float _S2161 = (&surface_6)->geometry_offset;
                float _S2162 = _slang_select(straight_0, 0.0f,_S2161);
                float3  _S2163 = (&surface_6)->smooth_n;
                float3  _S2164 = - (&surface_6)->smooth_n;
                bool _S2165 = is_inside_6 != _S1952;
                float3  _S2166 = _slang_select(_S2165, _S2164,_S2163);
                float3  _S2167 = (&ray_3)->origin + make_float3 (_S2162) * _S2166;
                (&ray_3)->origin = _S2167;
            }
            throughput_10 = throughput_11;
            chain_throughput_1 = chain_throughput_2;
            density_13 = sky_pdf_3;
            passes_0 = _S1959;
            viewed_1 = _S1950;
            sky_pdf_3 = _S2124;
            spread_4 = _S2128;
            reconnection_0 = f_17;
            is_inside_4 = is_inside_6;
        }
        else
        {
            (&prev_1)->rough = false;
            (&prev_1)->pdf = 0.0f;
            throughput_10 = throughput_7;
            density_13 = density_11;
            passes_0 = false;
            viewed_1 = viewed_0;
            sky_pdf_3 = 0.0f;
            spread_4 = spread_1;
            straight_0 = false;
            is_inside_4 = is_inside_5;
        }
        uint _S2168 = (fcptMaxBounces());
        bool _S2169 = b_8 >= _S2168;
        if(_S2169)
        {
            if(nee_3)
            {
                refracted_8 = true;
            }
            else
            {
                refracted_8 = !scatter_2;
            }
            if(refracted_8)
            {
                wrong_side_0 = true;
            }
            else
            {
                uint _S2170 = (fcptMaxBounces());
                wrong_side_0 = b_8 > _S2170;
            }
            refracted_8 = wrong_side_0;
        }
        else
        {
            refracted_8 = false;
        }
        if(replay_2)
        {
            wrong_side_0 = refracted_8;
        }
        else
        {
            wrong_side_0 = false;
        }
        if(wrong_side_0)
        {
            return _S1558;
        }
        float density_14;
        if(_S1800)
        {
            if(_S1552)
            {
                float3  _S2171 = pathColor(throughput_10 * emission_1, spectral_weight_1, wavelength_12);
                Reservoir candidate_8 = chain_1;
                uint _S2172 = extractBits_0((&chain_1)->path, 10U, 2U);
                bool _S2173 = _S2172 == 1U;
                if(_S2173)
                {
                    float3  _S2174 = safeDivide(_S2171, chain_throughput_1);
                    (&candidate_8)->radiance = _S2174;
                }
                Reservoir _S2175 = withEnd(candidate_8, 2U, b_8, _S2171);
                offer(sel_8, _S2175, _S2171 * make_float3 (scale_4) / make_float3 (density_13));
            }
            if(_S1552)
            {
                _S1881 = true;
            }
            else
            {
                _S1881 = scatter_2;
            }
            if(_S1881)
            {
                float _S2176 = survivalProbability(abs_0(throughput_10), density_13);
                density_14 = _S2176;
            }
            else
            {
                density_14 = 1.0f;
            }
            if(refracted_8)
            {
                _S1882 = true;
            }
            else
            {
                bool _S2177 = density_14 < 1.0f;
                if(_S2177)
                {
                    uint _S2178 = noiseAddress(_S1587, b_8);
                    Random _S2179 = draw(_S2178, 8U);
                    _S1882 = density_14 < (_S2179.value);
                }
                else
                {
                    _S1882 = false;
                }
            }
            if(_S1882)
            {
                break;
            }
            float _S2180 = density_13 * density_14;
            density_14 = _S2180;
        }
        else
        {
            density_14 = density_13;
        }
        uint _S2181 = layer_1 ^ 1U;
        uint _S2182 = _slang_select(passes_0, _S2181,0U);
        if(passes_0)
        {
            (&prev_1)->rough = false;
            (&hit_4)->distance = 0.0f;
            b_10 = b_8;
            viewed_0 = viewed_1;
            throughput_3 = throughput_10;
            density_9 = density_14;
            sky_pdf_1 = sky_pdf_3;
            spread_1 = spread_4;
            uint _S2183 = b_10 + 1U;
            raster_1 = _S1704;
            b_8 = _S2183;
            layer_1 = _S2182;
            continue;
        }
        FKRay _S2184 = ray_3;
        float _S2185 = distance_1(reconnection_0, (&ray_3)->origin) * 1.0010000467300415f;
        if(replay_2)
        {
            _S1881 = _S1829;
        }
        else
        {
            _S1881 = false;
        }
        if(_S1881)
        {
            _S1882 = _S1562 == 1U;
        }
        else
        {
            _S1882 = false;
        }
        float _S2186 = _slang_select(_S1882, _S2185,4.294967296e+09f);
        bool _S2187 = !_S1768;
        if(straight_0)
        {
            _S1945 = true;
        }
        else
        {
            _S1945 = _S1768;
        }
        if(_S1945)
        {
            _S1946 = true;
        }
        else
        {
            _S1946 = _S1552;
        }
        FKHit _S2188;
        if(_S1946)
        {
            _S2188 = hit_4;
        }
        else
        {
            _S2188 = _S1846;
        }
        FKHit _S2189 = (fcptTraverseInstanceBVH((_S2184), (_S1712), (_S2186), (_S2187), (_S2188), (viewed_1)));
        hit_4 = _S2189;
        if(replay_2)
        {
            _S1947 = _S1829;
        }
        else
        {
            _S1947 = false;
        }
        if(_S1947)
        {
            _S1948 = _S1562 == 1U;
        }
        else
        {
            _S1948 = false;
        }
        if(_S1948)
        {
            _S1949 = ((&hit_4)->instance_index) == (_S1576.instance_index);
        }
        else
        {
            _S1949 = false;
        }
        if(_S1949)
        {
            _S1950 = ((&hit_4)->triangle_index) == (_S1576.triangle_index);
        }
        else
        {
            _S1950 = false;
        }
        if(_S1950)
        {
            (&hit_4)->uv = _S1576.uv;
            float _S2190 = distance_1(reconnection_0, (&ray_3)->origin);
            (&hit_4)->distance = _S2190;
        }
        if(replay_2)
        {
            _S1951 = _S1829;
        }
        else
        {
            _S1951 = false;
        }
        if(_S1951)
        {
            _S1952 = _S1562 == 3U;
        }
        else
        {
            _S1952 = false;
        }
        if(_S1952)
        {
            _S1953 = ((&hit_4)->instance_index) != 4294967295U;
        }
        else
        {
            _S1953 = false;
        }
        if(_S1953)
        {
            return _S1558;
        }
        Reservoir _S2191 = chain_1;
        uint _S2192 = filling_2;
        for(;;)
        {
            bool _S2193 = (fcptVaryingUsed());
            if(_S2193)
            {
                _S1954 = _S2192 != 4294967295U;
            }
            else
            {
                _S1954 = false;
            }
            if(_S1954)
            {
                float _S2194 = (fcptMajorant((_S2192)));
                _S1955 = _S2194 > 0.0f;
            }
            else
            {
                _S1955 = any_1(scatter_in_0 > make_float3 (0.0f));
            }
            if(replay_2)
            {
                _S1956 = _S1829;
            }
            else
            {
                _S1956 = false;
            }
            if(_S1956)
            {
                _S1957 = _S1562 == 1U;
            }
            else
            {
                _S1957 = false;
            }
            if(_S1957)
            {
                _S1958 = _S1955;
            }
            else
            {
                _S1958 = false;
            }
            if(_S1958)
            {
                ended_0 = _S1558;
                sky_pdf_2 = sky_pdf_3;
                spread_2 = spread_4;
                width_4 = width_3;
                density_10 = density_14;
                throughput_9 = throughput_10;
                b_10 = b_8;
                _S1959 = true;
                break;
            }
            bool _S2195 = (&prev_1)->rough;
            if(_S2195)
            {
                _S1959 = !_S1955;
            }
            else
            {
                _S1959 = false;
            }
            (&prev_1)->rough = _S1959;
            uint _S2196 = b_8 + 320U;
            bool _S2197 = b_8 == 4294967295U;
            uint _S2198 = _slang_select(_S2197, 384U,_S2196);
            uint _S2199 = stream(_S1587, _S2198);
            uint tracking_1 = _S2199;
            weight_2 = throughput_4;
            glowed_0 = _S1557;
            b_10 = b_8;
            throughput_11 = throughput_10;
            density_10 = density_14;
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
                    _S1556 = int(2);
                    break;
                }
                float _S2200 = (&hit_4)->distance;
                if(_S1954)
                {
                    float3  _S2201 = (&ray_3)->origin;
                    float3  _S2202 = (&ray_3)->unit_direction;
                    float _S2203 = (&hit_4)->distance;
                    bool _S2204 = b_10 == 4294967295U;
                    uint _S2205 = _slang_select(_S2204, 0U,b_10);
                    uint _S2206 = (&prev_1)->lobe;
                    uint _S2207 = _slang_select(_S2204, 3U,_S2206);
                    float _S2208 = (fcptTrackMedium((_S2192), (_S2201), (_S2202), (_S2203), (&tracking_1), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S2205), (_S2207), (_S2204)));
                    spread_3 = _S2208;
                }
                else
                {
                    if(_S1955)
                    {
                        uint _S2209 = noiseAddress(_S1587, b_10);
                        Random _S2210 = draw(_S2209, 10U);
                        float _S2211 = 3.0f * _S2210.value;
                        uint _S2212 = (U32_min((uint(_S2211)), (2U)));
                        float _S2213 = - (F32_log((1.0f - (_S2211 - float(_S2212))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S2212);
                        spread_3 = _S2213;
                    }
                    else
                    {
                        spread_3 = _S2200;
                    }
                }
                bool _S2214 = !(spread_3 < ((&hit_4)->distance));
                if(_S2214)
                {
                    _S1556 = int(2);
                    break;
                }
                fcptScattered((scatter_in_0), (extinction_in_0));
                if(_S1954)
                {
                    _S1960 = _S1800;
                }
                else
                {
                    _S1960 = false;
                }
                if(_S1960)
                {
                    uint _S2215 = b_10 + 1U;
                    uint _S2216 = (fcptMaxBounces());
                    _S1961 = _S2215 <= _S2216;
                }
                else
                {
                    _S1961 = false;
                }
                if(_S1961)
                {
                    float3  _S2217 = pathColor(throughput_11 * glowed_0, spectral_weight_1, wavelength_12);
                    float3  _S2218 = _S2217 / make_float3 (density_10);
                    float3  _S2219 = sel_8->glow + _S2218;
                    sel_8->glow = _S2219;
                }
                else
                {
                }
                glowed_0 = _S1557;
                uint b_12 = b_10 + 1U;
                uint _S2220 = (fcptMaxBounces());
                bool _S2221 = b_12 > _S2220;
                if(_S2221)
                {
                    _S1556 = int(1);
                    ended_0 = _S1558;
                    spread_3 = spread_2;
                    width_5 = width_4;
                    throughput_9 = throughput_11;
                    b_11 = b_12;
                    break;
                }
                float3  _S2222 = (&ray_3)->origin + make_float3 (spread_3) * (&ray_3)->unit_direction;
                (&ray_3)->origin = _S2222;
                bool _S2223 = !_S1954;
                if(_S2223)
                {
                    float3  _S2224 = flightWeight_0(scatter_in_0, extinction_in_0, spread_3, true);
                    float3  _S2225 = throughput_11 * _S2224;
                    throughput_9 = _S2225;
                }
                else
                {
                    if(_S1823)
                    {
                        float _S2226 = upsample(weight_2, wavelength_12);
                        float3  _S2227 = throughput_11 * make_float3 (_S2226);
                        throughput_9 = _S2227;
                    }
                    else
                    {
                        float3  _S2228 = throughput_11 * weight_2;
                        throughput_9 = _S2228;
                    }
                }
                uint _S2229 = stream(_S1587, b_12 + 320U);
                tracking_1 = _S2229;
                weight_2 = throughput_4;
                float width_8 = width_4 + spread_2 * spread_3;
                float _S2230 = spread_2 + 3.14159274101257324f;
                if(_S1800)
                {
                    _S1962 = true;
                }
                else
                {
                    bool _S2231 = b_12 == _S1575;
                    if(_S2231)
                    {
                        _S1962 = _S2223;
                    }
                    else
                    {
                        _S1962 = false;
                    }
                }
                if(_S1962)
                {
                    float3  _S2232 = (&ray_3)->origin;
                    float3  _S2233 = (&ray_3)->unit_direction;
                    float3  _S2234 = (&ray_3)->unit_direction;
                    uint _S2235 = noiseAddress(_S1587, b_12);
                    float3  _S2236 = extinction_in_0;
                    float3  _S2237 = extinction_in_0;
                    uint2  _S2238 = make_uint2 (_S2192);
                    float3  _S2239 = (&ray_3)->unit_direction;
                    uint _S2240 = arrivalLobe_0(b_12, (&prev_1)->lobe);
                    FKHit _S2241 = _S1846;
                    ShadowContext _S2242 = ShadowContext_x24init_0(_S2236, _S2237, _S2238, _S2239, b_12, _S2240, false, spread_3, width_8, &_S2241, false);
                    ShadowContext _S2243 = _S2242;
                    TreeSample _S2244 = sampleLightTree_0(_S2232, _S2233, _S2234, 0.0f, true, _S2235, &_S2243);
                    float _S2245 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S2244.dir));
                    uint _S2246 = (fcptMaxBounces());
                    bool _S2247 = b_12 < _S2246;
                    if(_S2247)
                    {
                        _S1963 = (_S2244.density) > 0.0f;
                    }
                    else
                    {
                        _S1963 = false;
                    }
                    float _S2248 = _slang_select(_S1963, _S2245,0.0f);
                    float3  _S2249 = throughput_9 * _S2244.radiance;
                    float _S2250 = powerHeuristic(_S2244.density, _S2248);
                    float3  _S2251 = pathColor(_S2249 * make_float3 (_S2245 * _S2250), spectral_weight_1, wavelength_12);
                    f_17 = _S2251;
                }
                else
                {
                    f_17 = _S1557;
                }
                if(replay_2)
                {
                    _S1963 = b_12 == _S1575;
                }
                else
                {
                    _S1963 = false;
                }
                if(_S1963)
                {
                    bool _S2252 = _S1562 == 2U;
                    if(_S2252)
                    {
                        float _S2253 = resamplingTarget(f_17);
                        _S1964 = _S2253 > 0.0f;
                    }
                    else
                    {
                        _S1964 = false;
                    }
                    if(_S1964)
                    {
                        Shift _S2254 = Shift_x24init_0(f_17, 1.0f);
                        _S1556 = int(1);
                        ended_0 = _S2254;
                        spread_3 = _S2230;
                        width_5 = width_8;
                        b_11 = b_12;
                        break;
                    }
                    _S1556 = int(1);
                    ended_0 = _S1558;
                    spread_3 = _S2230;
                    width_5 = width_8;
                    b_11 = b_12;
                    break;
                }
                if(replay_2)
                {
                    uint _S2255 = (fcptMaxBounces());
                    _S1964 = b_12 >= _S2255;
                }
                else
                {
                    _S1964 = false;
                }
                if(_S1964)
                {
                    _S1556 = int(1);
                    ended_0 = _S1558;
                    spread_3 = _S2230;
                    width_5 = width_8;
                    b_11 = b_12;
                    break;
                }
                if(_S1800)
                {
                    Reservoir candidate_9 = _S2191;
                    uint _S2256 = extractBits_0(_S2191.path, 24U, 8U);
                    uint _S2257 = insertBits_0(0U, _S2256, 24U, 8U);
                    uint _S2258 = extractBits_0(_S2191.path, 10U, 2U);
                    bool _S2259 = _S2258 == 1U;
                    if(_S2259)
                    {
                        float3  _S2260 = safeDivide(f_17, chain_throughput_1);
                        (&candidate_9)->radiance = _S2260;
                    }
                    else
                    {
                        uint _S2261 = insertBits_0(_S2257, b_12 + 1U, 5U, 5U);
                        uint _S2262 = insertBits_0(_S2261, 2U, 10U, 2U);
                        (&candidate_9)->path = _S2262;
                    }
                    Reservoir _S2263 = withEnd(candidate_9, 0U, b_12, f_17);
                    offer(sel_8, _S2263, f_17 * make_float3 (scale_4) / make_float3 (density_10));
                    float _S2264 = survivalProbability(abs_0(throughput_9), density_10);
                    uint _S2265 = (fcptMaxBounces());
                    bool _S2266 = b_12 >= _S2265;
                    if(_S2266)
                    {
                        _S1965 = true;
                    }
                    else
                    {
                        bool _S2267 = _S2264 < 1.0f;
                        if(_S2267)
                        {
                            uint _S2268 = noiseAddress(_S1587, b_12);
                            Random _S2269 = draw(_S2268, 8U);
                            _S1965 = _S2264 < (_S2269.value);
                        }
                        else
                        {
                            _S1965 = false;
                        }
                    }
                    if(_S1965)
                    {
                        _S1556 = int(1);
                        ended_0 = _S1558;
                        spread_3 = _S2230;
                        width_5 = width_8;
                        b_11 = b_12;
                        break;
                    }
                    float _S2270 = density_10 * _S2264;
                    density_10 = _S2270;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S2271 = noiseAddress(_S1587, b_12);
                float3  _S2272 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S2271, &phase_pdf_1);
                (&ray_3)->unit_direction = _S2272;
                NEEVertex _S2273 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_3)->origin, _S1557, (&ray_3)->origin);
                nee_vertex_1 = _S2273;
                Vertex _S2274 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_4);
                prev_1 = _S2274;
                float _S2275 = (&prev_1)->pdf;
                FKRay _S2276 = ray_3;
                FKHit _S2277 = (fcptTraverseInstanceBVH((_S2276), (true), (4.294967296e+09f), (false), (_S1846), (false)));
                hit_4 = _S2277;
                b_10 = b_12;
                throughput_11 = throughput_9;
                spread_2 = _S2230;
                width_4 = width_8;
                sky_pdf_2 = _S2275;
            }
            if(_S1556 != int(2))
            {
                spread_2 = spread_3;
                width_4 = width_5;
                b_10 = b_11;
                _S1959 = true;
                break;
            }
            ended_0 = _S1558;
            throughput_9 = throughput_11;
            _S1959 = false;
            break;
        }
        if(_S1959)
        {
            return ended_0;
        }
        if(viewed_1)
        {
            _S1960 = b_10 == b_8;
        }
        else
        {
            _S1960 = false;
        }
        bool _S2278 = ((&hit_4)->instance_index) == 4294967295U;
        if(_S2278)
        {
            uint _S2279 = (fcptMaxBounces());
            bool _S2280 = b_10 >= _S2279;
            if(_S2280)
            {
                passes_0 = !straight_0;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                return _S1558;
            }
            Reservoir _S2281 = chain_1;
            FKRay _S2282 = ray_3;
            Vertex _S2283 = prev_1;
            NEEVertex _S2284 = nee_vertex_1;
            Shift _S2285 = escape_0(r_9, replay_2, _S1575, _S1562, _S1560, _S1563, scale_4, _S1589, &_S2281, chain_throughput_1, b_10, &_S2282, throughput_9, density_10, &_S2283, &_S2284, sky_pdf_2, spectral_weight_1, wavelength_12, sel_8);
            return _S2285;
        }
        FKHit _S2286 = hit_4;
        uint _S2287 = filling_2;
        float3  _S2288 = scatter_in_0;
        float3  _S2289 = extinction_in_0;
        float3  _S2290 = weight_2;
        float3  _S2291 = glowed_0;
        uint _S2292 = (fcptMaxBounces());
        bool _S2293 = b_10 >= _S2292;
        float3  _S2294 = _slang_select(_S2293, _S1557,_S2291);
        float3  _S2295 = (&ray_3)->origin + make_float3 (_S2286.distance) * (&ray_3)->unit_direction;
        (&ray_3)->origin = _S2295;
        bool _S2296 = (fcptVaryingUsed());
        if(_S2296)
        {
            _S1961 = _S2287 != 4294967295U;
        }
        else
        {
            _S1961 = false;
        }
        if(_S1961)
        {
            if(_S1800)
            {
                float3  _S2297 = pathColor(throughput_9 * _S2294, spectral_weight_1, wavelength_12);
                float3  _S2298 = _S2297 / make_float3 (density_10);
                float3  _S2299 = sel_8->glow + _S2298;
                sel_8->glow = _S2299;
            }
            else
            {
            }
            float3  _S2300 = throughput_9 * _S2290;
            throughput_11 = _S2300;
        }
        else
        {
            bool _S2301 = any_1(_S2289 > _S1557);
            if(_S2301)
            {
                float3  _S2302 = flightWeight_0(_S2288, _S2289, _S2286.distance, false);
                float3  _S2303 = throughput_9 * _S2302;
                throughput_11 = _S2303;
            }
            else
            {
                throughput_11 = throughput_9;
            }
        }
        float width_9 = width_4 + spread_2 * _S2286.distance;
        viewed_0 = _S1960;
        width_3 = width_9;
        throughput_3 = throughput_11;
        density_9 = density_10;
        sky_pdf_1 = sky_pdf_2;
        spread_1 = spread_2;
        uint _S2183 = b_10 + 1U;
        raster_1 = _S1704;
        b_8 = _S2183;
        layer_1 = _S2182;
    }
    return _S1558;
}

__device__ static const FixedArray<float, 4>  HAIR_TILTS_0 = { {
    -2.0f, 1.0f, 4.0f, 0.0f
} };
__device__ static const FixedArray<float, 4>  HAIR_WIDTHS_0 = { {
    1.0f, 0.5f, 2.0f, 2.0f
} };
static __device__ float3  tan_0(float3  x_25)
{
    float3  result_16;
    int i_33 = int(0);
    for(;;)
    {
        if(i_33 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_16, i_33) = (F32_tan((_slang_vector_get_element(x_25, i_33))));
        i_33 = i_33 + int(1);
    }
    return result_16;
}

static __device__ float3  acos_0(float3  x_26)
{
    float3  result_17;
    int i_34 = int(0);
    for(;;)
    {
        if(i_34 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_17, i_34) = (F32_acos((_slang_vector_get_element(x_26, i_34))));
        i_34 = i_34 + int(1);
    }
    return result_17;
}

__device__ Random normal_distribution(uint state_4)
{
    Random _S2304 = pcg(state_4);
    Random _S2305 = pcg(_S2304.state);
    float _S2306 = 6.28318548202514648f * _S2304.value;
    float _S2307 = (F32_sqrt((-2.0f * clamp_0((F32_log((_S2305.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S2305.state, _S2307 * (F32_cos((_S2306))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_5, float3  value_2)
{
    RandomSphere _S2308;
    (&_S2308)->state = state_5;
    (&_S2308)->value = value_2;
    return _S2308;
}

__device__ RandomSphere random_sphere(uint state_6)
{
    Random _S2309 = normal_distribution(state_6);
    Random _S2310 = normal_distribution(_S2309.state);
    Random _S2311 = normal_distribution(_S2310.state);
    float3  _S2312 = make_float3 (_S2309.value, _S2310.value, _S2311.value);
    float3  _S2313 = ((((_S2312)) * make_float3(rnorm3df(((_S2312)).x, ((_S2312)).y, ((_S2312)).z))));
    return RandomSphere_x24init_0(_S2311.state, _S2313);
}

__device__ float3  worldToTangent(float3  v_12, float3  n_16)
{
    float3  a_11 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S2314 = (F32_abs((dot_0(n_16, a_11)))) > 0.9999847412109375f;
    float3  a_12;
    if(_S2314)
    {
        float3  _S2315 = make_float3 (1.0f, 0.0f, 0.0f);
        a_12 = _S2315;
    }
    else
    {
        a_12 = a_11;
    }
    float3  _S2316 = cross_0(n_16, a_12);
    float3  _S2317 = ((((_S2316)) * make_float3(rnorm3df(((_S2316)).x, ((_S2316)).y, ((_S2316)).z))));
    float3  _S2318 = cross_0(n_16, _S2317);
    return make_float3 (dot_0(v_12, _S2317), dot_0(v_12, n_16), dot_0(v_12, _S2318));
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_17)
{
    float3  t_12;
    float3  _S2319 = p1_0 - p0_0;
    float3  _S2320 = p2_0 - p0_0;
    float2  _S2321 = uv1_0 - uv0_0;
    float2  _S2322 = uv2_0 - uv0_0;
    float _S2323 = _S2321.x;
    float _S2324 = _S2322.y;
    float _S2325 = _S2321.y;
    float _S2326 = _S2322.x;
    float _S2327 = _S2323 * _S2324 - _S2325 * _S2326;
    float _S2328 = 1.0f / _S2327;
    float3  t_13 = (_S2319 * make_float3 (_S2324) - _S2320 * make_float3 (_S2325)) * make_float3 (_S2328);
    float3  _S2329 = (_S2320 * make_float3 (_S2323) - _S2319 * make_float3 (_S2326)) * make_float3 (_S2328);
    for(;;)
    {
        float3  _S2330 = t_13 - n_17 * make_float3 (dot_0(n_17, t_13));
        bool _S2331 = (dot_0(_S2330, _S2330)) > 0.0f;
        if(_S2331)
        {
            float3  _S2332 = ((((_S2330)) * make_float3(rnorm3df(((_S2330)).x, ((_S2330)).y, ((_S2330)).z))));
            t_12 = _S2332;
            break;
        }
        float3  _S2333 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_17);
        float3  _S2334 = ((((_S2333)) * make_float3(rnorm3df(((_S2333)).x, ((_S2333)).y, ((_S2333)).z))));
        t_12 = _S2334;
        break;
    }
    bool _S2335 = (dot_0(cross_0(n_17, t_12), _S2329)) > 0.0f;
    if(_S2335)
    {
        float3  _S2336 = negate_0(t_12);
        t_12 = _S2336;
    }
    float3  _S2337 = cross_0(n_17, t_12);
    return makeMatrix<float, 3, 3> (t_12, _S2337, n_17);
}

__device__ float3  tangentToWorldNormalMap(float3  v_13, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_13, tbn_0);
}

__device__ float geometryOffset(float3  t0_1, float3  t1_1, float3  t2_3, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_9, float3  uvw_0, float3  position_1)
{
    float3  _S2338 = t1_1 - t0_1;
    float3  _S2339 = t2_3 - t0_1;
    float3  _S2340 = t2_3 - t1_1;
    float _S2341 = (F32_min((length_0(_S2338)), ((F32_min((length_0(_S2339)), (length_0(_S2340)))))));
    float3  _S2342 = make_float3 (distance_1(position_1, t0_1), distance_1(position_1, t1_1), distance_1(position_1, t2_3));
    float3  _S2343 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S2344 = dot_0(geometry_n_9, _S2343);
    float3  _S2345 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S2346 = dot_0(geometry_n_9, _S2345);
    float3  _S2347 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S2348 = acos_0(min_1(abs_0(make_float3 (_S2344, _S2346, dot_0(geometry_n_9, _S2347))), make_float3 (1.0f)));
    float3  _S2349 = clamp_1(tan_0(_S2348), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_0(dot_0(_S2342 * _S2349, uvw_0), 0.0f, _S2341 * 0.125f);
}

__device__ bool passesLight(float transmission_2, float3  translucent_1)
{
    bool _S2350 = transmission_2 > 0.0f;
    bool _S2351;
    if(_S2350)
    {
        _S2351 = true;
    }
    else
    {
        float _S2352 = rgb_to_greyscale(translucent_1);
        _S2351 = _S2352 > 0.0f;
    }
    return _S2351;
}

__device__ Weights normalWeights(float3  in_dir_16, float3  n_18, BSDFMaterial material_30, float eta_i_13, float eta_o_12)
{
    float3  _S2353 = negate_0(in_dir_16);
    float _S2354 = sign_0(dot_0(n_18, _S2353));
    float3  _S2355 = n_18 * make_float3 (_S2354);
    CoatFrame _S2356 = coatFrame(material_30, _S2355);
    float3  _S2357 = make_float3 (0.0f);
    bool _S2358 = (material_30.coat) > 0.0f;
    float3  _S2359 = _slang_select(_S2358, _S2356.normal,_S2357);
    AnisotropicFrame _S2360 = anisotropicFrame(material_30, _S2355);
    SheenProfile _S2361 = sheenProfile(_S2353, _S2355, material_30);
    float3  _S2362 = coatSeries(_S2356, material_30);
    Weights _S2363 = lobeWeights(in_dir_16, _S2353, _S2355, _S2355, _S2359, _S2355, _S2359, _S2360, _S2361, _S2356, _S2362, material_30, eta_i_13, eta_o_12);
    return _S2363;
}

__device__ float stratifiedWavelengthU(uint pixel_1, uint n_19, float u_6)
{
    uint _S2364 = wavelengthStratum(pixel_1, n_19);
    return (float(_S2364) + u_6) / 128.0f;
}

__device__ float3  straightThrough(BSDFMaterial material_31)
{
    return make_float3 (material_31.transmission * (1.0f - material_31.metallic)) * sqrt_0(material_31.albedo);
}

__device__ float hairRow(float3  in_dir_17, float3  t_14, float3  out_dir_4, uint p_16, float w_20, float alpha_9, uint nt_0)
{
    uint _S2365 = p_16 % 4U;
    float _S2366 = w_20 * HAIR_WIDTHS_0[_S2365];
    float _S2367 = (F32_asin((clamp_0(dot_0(out_dir_4, t_14), -1.0f, 1.0f)))) - (F32_asin((clamp_0(dot_0(in_dir_17, t_14), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S2365] * alpha_9;
    return ((F32_asinh((_S2367 / _S2366))) / (F32_asinh((3.14159274101257324f / _S2366))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_18, float3  t_15, float3  out_dir_5, uint np_0)
{
    float3  _S2368 = worldToTangent(out_dir_5, t_15);
    float3  _S2369 = worldToTangent(in_dir_18, t_15);
    return (F32_frac((((F32_atan2((_S2368.z), (_S2368.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S2369.z), (1.17549435082228751e-38f - _S2369.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_19, float3  t_16, uint p_17, float row_0, float column_0, float w_21, float alpha_10, uint nt_1, uint np_1)
{
    float3  _S2370 = worldToTangent(in_dir_19, t_16);
    uint _S2371 = p_17 % 4U;
    float _S2372 = w_21 * HAIR_WIDTHS_0[_S2371];
    float _S2373 = (F32_asin((clamp_0(dot_0(in_dir_19, t_16), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S2371] * alpha_10 + _S2372 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S2372))))));
    float _S2374 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S2370.z), (1.17549435082228751e-38f - _S2370.x)));
    float _S2375 = (F32_cos((_S2373)));
    float3  _S2376 = tangentToWorld(make_float3 (_S2375 * (F32_cos((_S2374))), (F32_sin((_S2373))), _S2375 * (F32_sin((_S2374)))), t_16);
    return _S2376;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_20, BSDFMaterial material_32, float coverage_1)
{
    float3  through_3;
    if((material_32.ior) == 1.0f)
    {
        float3  _S2377 = straightThrough(material_32);
        through_3 = _S2377;
    }
    else
    {
        through_3 = make_float3 (0.0f);
    }
    CoatFrame _S2378 = coatFrame(material_32, n_20);
    bool _S2379 = (_S2378.ior) > 0.0f;
    if(_S2379)
    {
        float _S2380 = fresnel((F32_abs((dot_0(_S2378.normal, toward_1)))), 1.0f, _S2378.ior);
        float3  _S2381 = mix_0(make_float3 (1.0f), make_float3 (1.0f - _S2380) * material_32.coat_tint, material_32.coat);
        float3  through_4 = through_3 * _S2381;
        through_3 = through_4;
    }
    return through_3 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ float rayLight(FKLight light_6, float4  a_row_0, float4  b_row_0, FKRay ray_4, float max_len_1)
{
    float3  a_13 = float3 {a_row_0.x, a_row_0.y, a_row_0.z};
    float3  _S2382 = float3 {b_row_0.x, b_row_0.y, b_row_0.z};
    bool _S2383 = !((dot_0(a_13, a_13)) > 0.0f);
    bool _S2384;
    if(_S2383)
    {
        _S2384 = (a_row_0.w) > 0.0f;
    }
    else
    {
        _S2384 = false;
    }
    float3  a_14;
    float3  b_13;
    if(_S2384)
    {
        Matrix<float, 3, 3>  _S2385 = softDisk(light_6.position, light_6.variance, ray_4.origin);
        float3  _S2386 = _S2385.rows[int(1)] - _S2385.rows[int(0)];
        float3  _S2387 = _S2385.rows[int(2)] - _S2385.rows[int(0)];
        a_14 = _S2386;
        b_13 = _S2387;
    }
    else
    {
        a_14 = a_13;
        b_13 = _S2382;
    }
    float _S2388 = dot_0(a_14, a_14);
    bool _S2389 = !(_S2388 > 0.0f);
    if(_S2389)
    {
        FKRay _S2390 = ray_4;
        float _S2391 = raySphere_0(light_6.position, light_6.variance, &_S2390, max_len_1);
        return _S2391;
    }
    float3  _S2392 = cross_0(a_14, b_13);
    float _S2393 = dot_0(ray_4.unit_direction, _S2392);
    bool _S2394 = !(_S2393 > 0.0f);
    if(_S2394)
    {
        return 4.294967296e+09f;
    }
    float _S2395 = dot_0(light_6.position - ray_4.origin, _S2392) / _S2393;
    bool _S2396 = _S2395 > 0.0000152587890625f;
    if(_S2396)
    {
        _S2384 = _S2395 < max_len_1;
    }
    else
    {
        _S2384 = false;
    }
    bool _S2397 = !_S2384;
    if(_S2397)
    {
        return 4.294967296e+09f;
    }
    float3  _S2398 = ray_4.origin + make_float3 (_S2395) * ray_4.unit_direction - light_6.position;
    float _S2399 = dot_0(_S2398, a_14) / _S2388;
    float _S2400 = dot_0(_S2398, b_13) / dot_0(b_13, b_13);
    float2  _S2401 = make_float2 (_S2399, _S2400);
    float _S2402 = (F32_max((_S2399 * _S2399), (_S2400 * _S2400)));
    float _S2403 = dot_1(_S2401, _S2401);
    bool _S2404 = (a_row_0.w) > 0.0f;
    float _S2405 = _slang_select(_S2404, _S2403,_S2402);
    bool _S2406 = _S2405 <= 1.0f;
    float _S2407 = _slang_select(_S2406, _S2395,4.294967296e+09f);
    return _S2407;
}

__device__ float3  skyBSDF(float3  in_dir_20, float3  dir_16, FKSurface surface_7, BSDFMaterial material_33, float2  eta_5, bool is_inside_7, Facets facets_6, float pdf_6)
{
    BSDFMaterial _S2408 = material_33;
    Facets _S2409 = facets_6;
    FixedArray<float3 , 6>  terms_3;
    uint active_4;
    float3  _S2410 = skyLobes_0(in_dir_20, dir_16, surface_7.smooth_n, surface_7.geometry_n, &_S2408, eta_5, is_inside_7, &_S2409, pdf_6, &terms_3, &active_4);
    return _S2410;
}

__device__ Shift walk_hook(Domain dom_9, Reservoir r_10, bool replay_3, float scale_5, Selection * sel_9)
{
    Domain _S2411 = dom_9;
    Reservoir _S2412 = r_10;
    Shift _S2413 = walk_0(&_S2411, &_S2412, replay_3, scale_5, sel_9);
    return _S2413;
}

__device__ void restir_initial_hook(uint3  global_invocation_id_3)
{
    restir_initial_0(global_invocation_id_3);
    return;
}

__device__ void restir_temporal_hook(uint3  global_invocation_id_4)
{
    restir_temporal_0(global_invocation_id_4);
    return;
}

__device__ void restir_temporal_shift_hook(uint3  workgroup_id_3, uint local_invocation_index_3)
{
    restir_temporal_shift_0(workgroup_id_3, local_invocation_index_3);
    return;
}

__device__ void restir_shift_hook(uint3  workgroup_id_4, uint local_invocation_index_4)
{
    restir_shift_0(workgroup_id_4, local_invocation_index_4);
    return;
}

__device__ void restir_spatial_hook(uint3  global_invocation_id_5)
{
    restir_spatial_0(global_invocation_id_5);
    return;
}

__device__ uint noiseWhite(uint x_27, uint y_6, uint t_17, uint size_1)
{
    FixedArray<uint, 4>  ranks_0;
    uint i_35 = 0U;
    for(;;)
    {
        if(i_35 < 4U)
        {
        }
        else
        {
            break;
        }
        uint _S2414 = size_1 - 1U;
        uint _S2415 = (x_27 + size_1 / 2U) & _S2414;
        bool _S2416 = i_35 < 2U;
        uint _S2417 = _slang_select(_S2416, x_27,_S2415);
        uint l_5 = _S2417;
        uint r_11 = y_6;
        uint k_11 = 0U;
        for(;;)
        {
            if(k_11 < 4U)
            {
            }
            else
            {
                break;
            }
            uint _S2418 = hash(((r_11 ^ (t_17 << 16U)) ^ (k_11 << 28U)) ^ ((i_35 & 1U) << 31U));
            uint _S2419 = l_5 ^ (_S2418 & _S2414);
            uint k_12 = k_11 + 1U;
            l_5 = r_11;
            r_11 = _S2419;
            k_11 = k_12;
        }
        uint _S2420 = l_5 + r_11 * size_1;
        uint _S2421 = size_1 * size_1;
        uint _S2422;
        if(_S2421 >= 65536U)
        {
            uint _S2423 = _S2420 / (_S2421 / 65536U);
            _S2422 = _S2423;
        }
        else
        {
            uint _S2424 = 65536U / _S2421;
            _S2422 = _S2420 * _S2424;
        }
        ranks_0[i_35] = _S2422;
        uint i_36 = i_35 + 1U;
        i_35 = i_36;
    }
    bool _S2425 = (ranks_0[int(0)]) == 65535U;
    bool _S2426;
    if(_S2425)
    {
        _S2426 = (ranks_0[int(1)]) == 65535U;
    }
    else
    {
        _S2426 = false;
    }
    bool _S2427 = (ranks_0[int(2)]) == 65535U;
    bool _S2428;
    if(_S2427)
    {
        _S2428 = (ranks_0[int(3)]) == 65535U;
    }
    else
    {
        _S2428 = false;
    }
    if(_S2426)
    {
        _S2426 = (ranks_0[int(3)]) != 65535U;
    }
    else
    {
        _S2426 = false;
    }
    if(_S2426)
    {
        _S2426 = true;
    }
    else
    {
        if(_S2428)
        {
            _S2426 = (ranks_0[int(1)]) != 65535U;
        }
        else
        {
            _S2426 = false;
        }
    }
    uint _S2429 = ranks_0[int(0)];
    uint _S2430 = ranks_0[int(1)];
    uint _S2431 = ranks_0[int(3)];
    uint _S2432 = _slang_select(_S2426, _S2431,_S2430);
    return _S2429 | (_S2432 << 16U);
}

__device__ uint3  noiseBlock(uint sweep_0, uint colour_0, uint block_0, uint size_2)
{
    uint _S2433 = hash(sweep_0 * 7919U + 1U);
    uint _S2434 = size_2 / 16U;
    uint _S2435 = block_0 % _S2434;
    uint _S2436 = block_0 / _S2434;
    uint _S2437 = _S2436 % _S2434;
    uint _S2438 = block_0 / (_S2434 * _S2434);
    uint3  _S2439 = make_uint3 (_S2435, _S2437, _S2438);
    uint3  _S2440 = make_uint3 (colour_0 & 1U, (colour_0 >> 1U) & 1U, colour_0 >> 2U);
    return _S2439 * make_uint3 (16U) + _S2440 * make_uint3 (8U) + make_uint3 (_S2433 & 7U, (_S2433 >> 3U) & 7U, (_S2433 >> 6U) & 7U);
}

#undef Matrix
