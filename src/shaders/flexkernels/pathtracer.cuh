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

static __device__ float3  skyRadiance_0(float3  origin_1, FKSurface * surface_0, bool is_inside_1, float3  dir_1, ShadowContext * context_0, uint random_state_0)
{
    bool _S134 = wrongSide_0(is_inside_1, false, dir_1, surface_0->geometry_n);
    bool _S135 = is_inside_1 != _S134;
    float _S136 = surface_0->geometry_offset;
    float3  _S137 = surface_0->smooth_n;
    float3  _S138 = - surface_0->smooth_n;
    float3  _S139 = _slang_select(_S135, _S138,_S137);
    FKRay _S140 = Ray_x24init_0(origin_1 + make_float3 (_S136) * _S139, dir_1);
    bool _S141 = (dot_0(context_0->side, dir_1)) > 0.0f;
    bool _S142 = (fcptWorldReadsPath());
    float3  _S143;
    if(_S142)
    {
        _S143 = make_float3 (1.0f);
    }
    else
    {
        float3  _S144 = (fcptEnvMapSample((dir_1), (0U), (3U)));
        _S143 = _S144;
    }
    float3  _S145 = context_0->extinction_behind;
    float3  _S146 = context_0->extinction_front;
    float3  _S147 = _slang_select(_S141, _S146,_S145);
    uint _S148 = context_0->fillings.x;
    uint _S149 = context_0->fillings.y;
    uint _S150 = _slang_select(_S141, _S149,_S148);
    uint _S151 = context_0->depth;
    uint _S152 = context_0->lobe;
    bool _S153 = context_0->surface;
    bool _S154;
    if(_S153)
    {
        _S154 = !context_0->fiber;
    }
    else
    {
        _S154 = false;
    }
    float _S155 = context_0->length;
    float _S156 = context_0->width;
    FKHit _S157 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    float3  _S158 = (fcptShadowTransmittanceIn((_S140), (4.294967296e+09f), (_S147), (_S150), (random_state_0), (_S151), (_S152), (_S154), (_S155), (_S156), (_S157), (_S157)));
    return _S143 * _S158;
}

static __device__ uint searchCDF_0(uint2  start_2, uint2  step_0, uint count_0, float u_0)
{
    uint _S159 = count_0 - 1U;
    uint low_0 = 0U;
    uint high_0 = _S159;
    for(;;)
    {
        if(low_0 < high_0)
        {
        }
        else
        {
            break;
        }
        uint _S160 = (low_0 + high_0) / 2U;
        float4  _S161 = (fcptEnvironmentCdf((start_2 + step_0 * make_uint2 (_S160))));
        bool _S162 = (_S161.x) > u_0;
        if(_S162)
        {
            high_0 = _S160;
        }
        else
        {
            uint _S163 = _S160 + 1U;
            low_0 = _S163;
        }
    }
    return low_0;
}

static __device__ float3  skyFrame_0(float3  dir_2)
{
    float3  _S164 = make_float3 (- dir_2.x, dir_2.z, dir_2.y);
    bool _S165 = ((true));
    float3  _S166 = _slang_select(_S165, _S164,dir_2);
    return _S166;
}

__device__ float shadowLength(float3  shadow_0)
{
    return length_0(shadow_0) * 0.99989998340606689f;
}

static __device__ float3  lightTransmittance_0(float3  origin_2, float3  smooth_n_0, float geometry_offset_0, float3  light_dir_0, ShadowContext * context_1, uint random_state_1, FKHit * light_0)
{
    float3  _S167 = ((((light_dir_0)) * make_float3(rnorm3df(((light_dir_0)).x, ((light_dir_0)).y, ((light_dir_0)).z))));
    bool _S168 = (dot_0(smooth_n_0, _S167)) < 0.0f;
    if(_S168)
    {
        return make_float3 (0.0f);
    }
    float3  _S169 = make_float3 (geometry_offset_0) * smooth_n_0;
    float3  _S170 = origin_2 + _S169;
    FKRay _S171 = Ray_x24init_0(_S170, _S167);
    bool _S172 = (dot_0(context_1->side, light_dir_0 + _S169)) > 0.0f;
    float _S173 = shadowLength(light_dir_0);
    float3  _S174 = context_1->extinction_behind;
    float3  _S175 = context_1->extinction_front;
    float3  _S176 = _slang_select(_S172, _S175,_S174);
    uint _S177 = context_1->fillings.x;
    uint _S178 = context_1->fillings.y;
    uint _S179 = _slang_select(_S172, _S178,_S177);
    uint _S180 = context_1->depth;
    uint _S181 = context_1->lobe;
    bool _S182 = context_1->surface;
    bool _S183;
    if(_S182)
    {
        _S183 = !context_1->fiber;
    }
    else
    {
        _S183 = false;
    }
    float _S184 = context_1->length;
    float _S185 = context_1->width;
    FKHit _S186;
    if(context_1->fiber)
    {
        _S186 = context_1->own;
    }
    else
    {
        _S186 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    }
    float3  _S187 = (fcptShadowTransmittanceIn((_S171), (_S173), (_S176), (_S179), (random_state_1), (_S180), (_S181), (_S183), (_S184), (_S185), (_S186), (*light_0)));
    return _S187;
}

static __device__ float3  cross_0(float3  left_0, float3  right_0)
{
    float _S188 = left_0.y;
    float _S189 = right_0.z;
    float _S190 = left_0.z;
    float _S191 = right_0.y;
    float _S192 = right_0.x;
    float _S193 = left_0.x;
    return make_float3 (_S188 * _S189 - _S190 * _S191, _S190 * _S192 - _S193 * _S189, _S193 * _S191 - _S188 * _S192);
}

__device__ float3  tangentToWorld(float3  v_0, float3  n_0)
{
    float3  a_1 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S194 = (F32_abs((dot_0(n_0, a_1)))) > 0.9999847412109375f;
    float3  a_2;
    if(_S194)
    {
        float3  _S195 = make_float3 (1.0f, 0.0f, 0.0f);
        a_2 = _S195;
    }
    else
    {
        a_2 = a_1;
    }
    float3  _S196 = cross_0(n_0, a_2);
    float3  _S197 = ((((_S196)) * make_float3(rnorm3df(((_S196)).x, ((_S196)).y, ((_S196)).z))));
    float3  _S198 = cross_0(n_0, _S197);
    return make_float3 (v_0.x) * _S197 + make_float3 (v_0.y) * n_0 + make_float3 (v_0.z) * _S198;
}

__device__ Matrix<float, 3, 3>  softDisk(float3  c_0, float r_2, float3  p_8)
{
    float3  _S199 = c_0 - p_8;
    float3  _S200 = ((((_S199)) * make_float3(rnorm3df(((_S199)).x, ((_S199)).y, ((_S199)).z))));
    float3  _S201 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), _S200);
    float3  _S202 = c_0 + make_float3 (r_2) * _S201;
    float3  _S203 = tangentToWorld(make_float3 (0.0f, 0.0f, 1.0f), _S200);
    return makeMatrix<float, 3, 3> (c_0, _S202, c_0 + make_float3 (r_2) * _S203);
}

static __device__ Matrix<float, 3, 3>  lightShape_0(uint4  leaf_0, uint triangle_index_1, uint shape_0, float3  p_9)
{
    bool _S204 = shape_0 == 3U;
    if(_S204)
    {
        FKLight _S205 = (fcptLight((leaf_0.y)));
        Matrix<float, 3, 3>  _S206 = softDisk(_S205.position, _S205.variance, p_9);
        return _S206;
    }
    Matrix<float, 3, 3>  _S207 = (fcptWorldTriangle((leaf_0.y), (triangle_index_1)));
    return _S207;
}

__device__ float sine(float c_1)
{
    return (F32_sqrt(((F32_max((1.0f - c_1 * c_1), (0.0f))))));
}

__device__ float cosSubClamped(float sin_a_0, float cos_a_0, float sin_b_0, float cos_b_0)
{
    float _S208 = cos_a_0 * cos_b_0 + sin_a_0 * sin_b_0;
    bool _S209 = cos_a_0 > cos_b_0;
    float _S210 = _slang_select(_S209, 1.0f,_S208);
    return _S210;
}

__device__ float importance(LightNode node_0, float3  p_10, float3  normal_0)
{
    float3  _S211 = (node_0.low + node_0.high) * make_float3 (0.5f);
    float3  _S212 = node_0.high - node_0.low;
    float3  _S213 = p_10 - _S211;
    float3  _S214 = ((((_S213)) * make_float3(rnorm3df(((_S213)).x, ((_S213)).y, ((_S213)).z))));
    float _S215 = dot_0(_S213, _S213);
    float _S216 = dot_0(_S212, _S212) / 4.0f;
    float _S217 = (F32_abs((dot_0(node_0.w, _S214))));
    float _S218 = sine(node_0.cos_theta_o);
    float _S219 = (F32_sqrt(((F32_max((1.0f - _S216 / _S215), (0.0f))))));
    bool _S220 = _S215 < _S216;
    float _S221 = _slang_select(_S220, -1.0f,_S219);
    float _S222 = sine(_S221);
    float _S223 = sine(_S217);
    float _S224 = cosSubClamped(_S223, _S217, _S218, node_0.cos_theta_o);
    float _S225 = sine(_S217);
    float _S226 = _S225 * node_0.cos_theta_o - _S217 * _S218;
    bool _S227 = _S217 > (node_0.cos_theta_o);
    float _S228 = _slang_select(_S227, 0.0f,_S226);
    float _S229 = cosSubClamped(_S228, _S224, _S222, _S221);
    bool _S230 = _S229 <= 0.0f;
    if(_S230)
    {
        return 0.0f;
    }
    float _S231 = - dot_0(_S214, normal_0);
    float _S232 = node_0.phi * _S229 / (F32_max((_S215), (_S216)));
    float _S233 = sine(_S231);
    float _S234 = cosSubClamped(_S233, _S231, _S222, _S221);
    bool _S235 = (dot_0(normal_0, normal_0)) == 0.0f;
    float _S236 = _slang_select(_S235, 1.0f,_S234);
    return (F32_max((_S232 * _S236), (0.0f)));
}

__device__ __forceinline__ float childShare(LightNode first_0, LightNode second_0, float3  p_11, float3  normal_1, uint child_0)
{
    float _S237 = importance(first_0, p_11, normal_1);
    float _S238 = importance(second_0, p_11, normal_1);
    float2  _S239 = make_float2 (_S237, _S238);
    float _S240 = _slang_vector_get_element(_S239, child_0) / (_S237 + _S238);
    bool _S241 = _slang_vector_get_element(_S239, child_0) > 0.0f;
    float _S242 = _slang_select(_S241, _S240,0.0f);
    return _S242;
}

__device__ float sphereDensity(float3  center_0, float radius_0, float3  p_12)
{
    float3  _S243 = center_0 - p_12;
    float _S244 = radius_0 * radius_0 / dot_0(_S243, _S243);
    bool _S245 = _S244 >= 1.0f;
    if(_S245)
    {
        return 0.07957746833562851f;
    }
    return (1.0f + (F32_sqrt((1.0f - _S244)))) / (6.28318548202514648f * _S244);
}

__device__ float solidAngle(float probability_0, float3  normal_2, float3  toward_0)
{
    float _S246 = dot_0(toward_0, toward_0);
    return 2.0f * probability_0 * _S246 * (F32_sqrt((_S246))) / (F32_abs((dot_0(normal_2, toward_0))));
}

static __device__ float lightPdf_0(float3  origin_3, float3  smooth_n_1, float3  start_3, uint j_0, float3  light_point_0)
{
    bool _S247 = j_0 == 4294967295U;
    if(_S247)
    {
        return 0.0f;
    }
    uint4  _S248 = (fcptLightTrail((j_0)));
    uint2  _S249 = uint2 {_S248.x, _S248.y};
    uint n_1 = 0U;
    uint2  trail_0 = _S249;
    float probability_1 = 1.0f;
    for(;;)
    {
        uint4  _S250 = (fcptLightNode((n_1)));
        if((_S250.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S251 = (fcptLightSecond((n_1)));
        uint _S252 = n_1 + 1U;
        LightNode _S253 = (fcptLightBounds((_S252)));
        LightNode _S254 = (fcptLightBounds((_S251)));
        uint _S255 = trail_0.x;
        uint _S256 = _S255 & 1U;
        float _S257 = childShare(_S253, _S254, origin_3, smooth_n_1, _S256);
        float probability_2 = probability_1 * _S257;
        bool _S258 = _S256 == 1U;
        uint _S259 = _slang_select(_S258, _S251,_S252);
        uint _S260 = trail_0.y;
        uint2  _S261 = make_uint2 ((_S255 >> 1U) | (_S260 << 31U), _S260 >> 1U);
        n_1 = _S259;
        trail_0 = _S261;
        probability_1 = probability_2;
    }
    bool _S262 = (fcptSlotLeaf((n_1), (j_0)));
    bool _S263 = !_S262;
    bool _S264;
    if(_S263)
    {
        _S264 = true;
    }
    else
    {
        LightNode _S265 = (fcptLightBounds((n_1)));
        float _S266 = importance(_S265, origin_3, smooth_n_1);
        _S264 = !(_S266 > 0.0f);
    }
    if(_S264)
    {
        _S264 = true;
    }
    else
    {
        bool _S267 = (dot_0(smooth_n_1, smooth_n_1)) > 0.0f;
        if(_S267)
        {
            _S264 = !((dot_0(smooth_n_1, light_point_0 - origin_3)) > 0.0f);
        }
        else
        {
            _S264 = false;
        }
    }
    if(_S264)
    {
        return 0.0f;
    }
    uint4  _S268 = (fcptLightNode((n_1)));
    bool _S269 = (fcptLampsUsed());
    if(_S269)
    {
        _S264 = (_S268.x) == 2U;
    }
    else
    {
        _S264 = false;
    }
    uint _S270 = _S268.w;
    bool _S271 = (fcptLampsUsed());
    uint _S272 = _slang_select(_S271, _S270,0U);
    bool _S273;
    if(_S264)
    {
        _S273 = _S272 == 0U;
    }
    else
    {
        _S273 = false;
    }
    if(_S273)
    {
        FKLight _S274 = (fcptLight((_S268.y)));
        float _S275 = sphereDensity(_S274.position, _S274.variance, start_3);
        return probability_1 * _S275;
    }
    bool _S276 = !_S264;
    uint triangle_index_2;
    if(_S276)
    {
        uint _S277 = (fcptTriangleOffset((_S268.y)));
        uint _S278 = _S277 + _S268.z;
        triangle_index_2 = _S278;
    }
    else
    {
        triangle_index_2 = 4294967295U;
    }
    Matrix<float, 3, 3>  _S279 = lightShape_0(_S268, triangle_index_2, _S272, start_3);
    float3  _S280 = cross_0(_S279.rows[int(1)] - _S279.rows[int(0)], _S279.rows[int(2)] - _S279.rows[int(0)]);
    bool _S281 = _S272 == 1U;
    float _S282 = _slang_select(_S281, 8.0f,1.0f);
    bool _S283 = _S272 >= 2U;
    float _S284 = _slang_select(_S283, 6.28318548202514648f,_S282);
    float _S285 = solidAngle(probability_1, _S280 * make_float3 (_S284), light_point_0 - start_3);
    return _S285;
}

static __device__ float3  environment_0(float3  dir_3, uint depth_0, uint lobe_0)
{
    uint2  _S286 = (fcptEnvironmentMapSize());
    bool _S287 = all_0(_S286 > make_uint2 (1U));
    if(_S287)
    {
        float3  _S288 = (fcptEnvMapSample((dir_3), (depth_0), (lobe_0)));
        return _S288;
    }
    float3  _S289 = (fcptAmbient());
    return _S289;
}

static __device__ bool environmentMapped_0()
{
    uint2  _S290 = (fcptEnvironmentCdfSize());
    bool _S291 = !all_0(_S290 > make_uint2 (1U));
    if(_S291)
    {
        return false;
    }
    uint2  _S292 = (fcptEnvironmentMapSize());
    return all_0(_S292 > make_uint2 (1U));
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
    uint2  _S293 = (fcptEnvironmentCdfSize());
    uint2  _S294 = _S293 - make_uint2 (1U, 0U);
    float3  _S295 = skyFrame_0(dir_4);
    float2  _S296 = make_float2 ((F32_atan2((- _S295.z), (- _S295.x))) / 6.28318548202514648f + 0.5f, (F32_acos((clamp_0(_S295.y, -1.0f, 1.0f)))) / 3.14159274101257324f);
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

static __device__ float escapeWeight_0(float pdf_0, float3  dir_5)
{
    bool _S306 = pdf_0 <= 0.0f;
    bool _S307;
    if(_S306)
    {
        _S307 = true;
    }
    else
    {
        bool _S308 = environmentMapped_0();
        _S307 = !_S308;
    }
    if(_S307)
    {
        return 1.0f;
    }
    float _S309 = environmentPdf_0(dir_5);
    return pdf_0 / (pdf_0 + _S309);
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
    uint _S310 = hash(index_0);
    uint _S311 = hash(seed_3 ^ _S310);
    return _S311;
}

__device__ uint2  noiseOffset(uint k_0, uint size_0)
{
    return ((make_uint2 (k_0 * 3242174889U, k_0 * 2447445414U) >> make_uint2 (16U)) * make_uint2 (size_0)) >> make_uint2 (16U);
}

static __device__ uint noiseTexel_0(uint address_0, uint variable_0)
{
    uint _S312 = address_0 >> 22U;
    uint _S313 = _S312 / 32U;
    uint _S314 = (fkBlueNoiseSize());
    uint _S315 = variable_0 & 2147483647U;
    uint _S316 = stream(_S313, _S315);
    uint2  _S317 = make_uint2 (address_0 & 2047U, (address_0 >> 11U) & 2047U);
    uint2  _S318 = noiseOffset(_S315, _S314);
    uint2  _S319 = _S317 + _S318;
    uint2  _S320 = noiseOffset(4096U + _S313, _S314);
    uint2  _S321 = (_S319 + _S320 + make_uint2 (_S316, _S316 >> 16U)) & make_uint2 (_S314 - 1U);
    uint _S322 = (fkBlueNoise((_S321.x), (_S321.y), ((_S312 + ((_S313 * 2654435769U) >> 27U)) % 32U)));
    return _S322;
}

struct Random
{
    uint state;
    float value;
};

static __device__ Random Random_x24init_0(uint state_0, float value_0)
{
    Random _S323;
    (&_S323)->state = state_0;
    (&_S323)->value = value_0;
    return _S323;
}

__device__ Random pcg(uint state_1)
{
    uint _S324 = hash(state_1);
    float value_1 = float(_S324 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S324, value_1);
}

static __device__ float noiseValue_0(uint rank_0)
{
    return (float(rank_0 & 65535U) + 0.5f) / 6.5536e+04f;
}

__device__ __noinline__ float2  drawPair(uint address_1, uint variable_1)
{
    uint _S325 = noiseTexel_0(address_1, variable_1);
    bool _S326 = _S325 == 4294967295U;
    if(_S326)
    {
        uint _S327 = stream(address_1, variable_1);
        Random _S328 = pcg(_S327);
        Random _S329 = pcg(_S328.state);
        return make_float2 (_S328.value, _S329.value);
    }
    float _S330 = noiseValue_0(_S325);
    float _S331 = noiseValue_0(_S325 >> 16U);
    return make_float2 (_S330, _S331);
}

static __device__ SkySample SkySample_x24init_0(float3  dir_6, float3  radiance_0, float3  color_0, uint random_state_2)
{
    SkySample _S332;
    (&_S332)->dir = dir_6;
    (&_S332)->radiance = radiance_0;
    (&_S332)->color = color_0;
    (&_S332)->random_state = random_state_2;
    return _S332;
}

__device__ static const FixedArray<float, 243>  SPECTRAL_PRIMARIES_0 = { {
    0.028201999142766f, 9.99999997475242708e-07f, 0.97179698944091797f, 0.02820000052452087f, 0.0f, 0.97180002927780151f, 0.02819300070405006f, 0.0f, 0.97180700302124023f, 0.0281750001013279f, 0.0f, 0.9718250036239624f, 0.02813299931585789f, 0.0f, 0.97186702489852905f, 0.02804199978709221f, 0.0f, 0.9719579815864563f, 0.02786399982869625f, 0.0f, 0.97213602066040039f, 0.0275299996137619f, 0.0f, 0.9724699854850769f, 0.02692800015211105f, 0.0f, 0.97307199239730835f, 0.02592499926686287f, 0.0f, 0.97407501935958862f, 0.02444599941372871f, 0.0f, 0.97555398941040039f, 0.02258899994194508f, 0.0f, 0.97741097211837769f, 0.02068600058555603f, 0.0f, 0.97931402921676636f, 0.01939599961042404f, 0.0f, 0.98060399293899536f, 0.01972600072622299f, 0.0f, 0.9802740216255188f, 0.02305700071156025f, 0.0f, 0.97694301605224609f, 0.0282990001142025f, 0.00548999989405274f, 0.96621102094650269f, 0.02276800014078617f, 0.04560500010848045f, 0.93162697553634644f, 0.0118180001154542f, 0.11352799832820892f, 0.87465399503707886f, 0.00192399998195469f, 0.20037899911403656f, 0.79769700765609741f, 0.0f, 0.29692500829696655f, 0.70307499170303345f, 0.0f, 0.40064999461174011f, 0.5993499755859375f, 0.0f, 0.50742298364639282f, 0.49257698655128479f, 0.0f, 0.61289197206497192f, 0.38710799813270569f, 0.0f, 0.71311402320861816f, 0.28688600659370422f, 0.0f, 0.8042140007019043f, 0.1957859992980957f, 0.0f, 0.88220900297164917f, 0.11779099702835083f, 0.0f, 0.94313102960586548f, 0.05686900019645691f, 0.0f, 0.98336499929428101f, 0.01663500070571899f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99855601787567139f, 0.00144400005228817f, 0.0f, 0.97892600297927856f, 0.02107400074601173f, 0.03028500080108643f, 0.92923498153686523f, 0.04047999903559685f, 0.10447199642658234f, 0.84615302085876465f, 0.04937500134110451f, 0.21104000508785248f, 0.73897498846054077f, 0.04998499900102615f, 0.33820000290870667f, 0.61719298362731934f, 0.04460699856281281f, 0.47420701384544373f, 0.49019300937652588f, 0.03559999912977219f, 0.60847699642181396f, 0.3664110004901886f, 0.02511199936270714f, 0.73185497522354126f, 0.25317299365997314f, 0.01497200038284063f, 0.83687901496887207f, 0.15642799437046051f, 0.00669299997389317f, 0.91802400350570679f, 0.08053100109100342f, 0.00144499994348735f, 0.97194302082061768f, 0.02805699966847897f, 0.0f, 0.99879997968673706f, 0.00120000005699694f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999701976776123f, 9.99999997475242708e-07f, 1.99999999495048542e-06f, 0.99999499320983887f, 1.99999999495048542e-06f, 3.00000010611256585e-06f, 0.99999302625656128f, 1.99999999495048542e-06f, 4.99999987368937582e-06f, 0.99998897314071655f, 3.99999998990097083e-06f, 7.00000009601353668e-06f, 0.9999840259552002f, 6.00000021222513169e-06f, 0.00000999999974738f, 0.99997901916503906f, 0.0000079999999798f, 0.00001299999985349f, 0.99997401237487793f, 0.00000999999974738f, 0.0000159999999596f, 0.99997299909591675f, 0.00001200000042445f, 0.00001499999962107f, 0.99996697902679443f, 0.00001499999962107f, 0.00001800000063668f, 0.9999690055847168f, 0.00001499999962107f, 0.0000159999999596f, 0.9999619722366333f, 0.00001700000029814f, 0.00002099999983329f
} };
__device__ float upsample(float3  rgb_0, float wavelength_0)
{
    float _S333 = clamp_0((wavelength_0 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S334 = (U32_min((uint(_S333)), (79U)));
    uint _S335 = 3U * _S334;
    float3  _S336 = make_float3 (SPECTRAL_PRIMARIES_0[_S335], SPECTRAL_PRIMARIES_0[_S335 + 1U], SPECTRAL_PRIMARIES_0[_S335 + 2U]);
    float3  _S337 = make_float3 (SPECTRAL_PRIMARIES_0[_S335 + 3U], SPECTRAL_PRIMARIES_0[_S335 + 4U], SPECTRAL_PRIMARIES_0[_S335 + 5U]);
    return dot_0(rgb_0, _S336 + (_S337 - _S336) * make_float3 (_S333 - float(_S334)));
}

__device__ BSDFMaterial atWavelength(BSDFMaterial material_0, float wavelength_1)
{
    BSDFMaterial at_0 = material_0;
    float _S338 = upsample(material_0.albedo, wavelength_1);
    float3  _S339 = make_float3 (_S338);
    (&at_0)->albedo = _S339;
    float _S340 = upsample(material_0.emissive, wavelength_1);
    float3  _S341 = make_float3 (_S340);
    (&at_0)->emissive = _S341;
    float _S342 = upsample(material_0.absorption, wavelength_1);
    float3  _S343 = make_float3 (_S342);
    (&at_0)->absorption = _S343;
    float _S344 = upsample(material_0.specular_tint, wavelength_1);
    float3  _S345 = make_float3 (_S344);
    (&at_0)->specular_tint = _S345;
    float _S346 = upsample(material_0.translucent, wavelength_1);
    float3  _S347 = make_float3 (_S346);
    (&at_0)->translucent = _S347;
    float _S348 = upsample(material_0.sheen, wavelength_1);
    float3  _S349 = make_float3 (_S348);
    (&at_0)->sheen = _S349;
    float _S350 = upsample(material_0.coat_tint, wavelength_1);
    float3  _S351 = make_float3 (_S350);
    (&at_0)->coat_tint = _S351;
    return at_0;
}

__device__ BSDFMaterial pathMaterial(BSDFMaterial material_1, float wavelength_2)
{
    BSDFMaterial _S352;
    if(wavelength_2 > 0.0f)
    {
        BSDFMaterial _S353 = atWavelength(material_1, wavelength_2);
        _S352 = _S353;
    }
    else
    {
        _S352 = material_1;
    }
    return _S352;
}

static __device__ float3  negate_0(float3  x_12)
{
    return - x_12;
}

static __device__ float sign_0(float e_0)
{
    bool _S354 = e_0 < 0.0f;
    float _S355 = _slang_select(_S354, -1.0f,0.0f);
    bool _S356 = e_0 > 0.0f;
    float _S357 = _slang_select(_S356, 1.0f,_S355);
    return _S357;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S358;
    (&_S358)->tangent = tangent_0;
    (&_S358)->alphas = alphas_0;
    return _S358;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_2, float3  n_i_0)
{
    float3  _S359;
    float _S360 = material_2.roughness;
    float _S361 = _S360 * _S360;
    bool _S362 = (material_2.anisotropy) == 0.0f;
    bool _S363;
    if(_S362)
    {
        _S363 = true;
    }
    else
    {
        _S363 = !(_S361 > 0.0f);
    }
    if(_S363)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    for(;;)
    {
        float3  _S364 = material_2.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_2.tangent));
        bool _S365 = (dot_0(_S364, _S364)) > 0.0f;
        if(_S365)
        {
            float3  _S366 = ((((_S364)) * make_float3(rnorm3df(((_S364)).x, ((_S364)).y, ((_S364)).z))));
            _S359 = _S366;
            break;
        }
        float3  _S367 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
        float3  _S368 = ((((_S367)) * make_float3(rnorm3df(((_S367)).x, ((_S367)).y, ((_S367)).z))));
        _S359 = _S368;
        break;
    }
    float _S369 = 6.28318548202514648f * material_2.anisotropic_rotation;
    float _S370 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_2.anisotropy))))));
    float _S371 = 1.0f / _S370;
    bool _S372 = (material_2.anisotropy) < 0.0f;
    float _S373 = _slang_select(_S372, _S371,_S370);
    return AnisotropicFrame_x24init_0(_S359 * make_float3 ((F32_cos((_S369)))) + cross_0(n_i_0, _S359) * make_float3 ((F32_sin((_S369)))), make_float2 (_S361 / _S373, _S361 * _S373));
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S374;
    (&_S374)->on = on_0;
    (&_S374)->albedo = albedo_0;
    return _S374;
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
    SheenProfile _S375 = SheenProfile_x24init_0(false, 0.0f);
    float _S376 = rgb_to_greyscale(material_3.sheen);
    bool _S377 = _S376 > 0.0f;
    SheenProfile profile_0;
    if(_S377)
    {
        float _S378 = clamp_0((F32_sqrt(((F32_max((dot_0(n_i_1, v_1)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S379 = (U32_min((uint(_S378)), (22U)));
        float _S380 = (F32_sqrt((0.05000000074505806f)));
        float _S381 = (F32_sqrt((0.00999999977648258f)));
        bool _S382 = (material_3.velvet) > 0.0f;
        float _S383 = _slang_select(_S382, _S381,_S380);
        float _S384 = (clamp_0((F32_sqrt(((F32_max((material_3.sheen_roughness), (0.0f)))))), _S383, 1.0f) - _S383) / (1.0f - _S383) * 23.0f;
        uint _S385 = (U32_min((uint(_S384)), (22U)));
        uint _S386 = _S379 * 24U + _S385;
        float _S387 = _S378 - float(_S379);
        float _S388 = _S384 - float(_S385);
        if(_S382)
        {
            uint _S389 = _S386 + 24U;
            float _S390 = VELVET_ALBEDO_0[_S386] + (VELVET_ALBEDO_0[_S389] - VELVET_ALBEDO_0[_S386]) * _S387;
            uint _S391 = _S386 + 1U;
            float _S392 = VELVET_ALBEDO_0[_S391] + (VELVET_ALBEDO_0[_S389 + 1U] - VELVET_ALBEDO_0[_S391]) * _S387;
            SheenProfile _S393 = SheenProfile_x24init_0(true, _S390 + (_S392 - _S390) * _S388);
            profile_0 = _S393;
        }
        else
        {
            uint _S394 = _S386 + 24U;
            float _S395 = SHEEN_ALBEDO_0[_S386] + (SHEEN_ALBEDO_0[_S394] - SHEEN_ALBEDO_0[_S386]) * _S387;
            uint _S396 = _S386 + 1U;
            float _S397 = SHEEN_ALBEDO_0[_S396] + (SHEEN_ALBEDO_0[_S394 + 1U] - SHEEN_ALBEDO_0[_S396]) * _S387;
            SheenProfile _S398 = SheenProfile_x24init_0(true, (F32_exp((_S395 + (_S397 - _S395) * _S388))));
            profile_0 = _S398;
        }
    }
    else
    {
        profile_0 = _S375;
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
    CoatFrame _S399;
    (&_S399)->normal = normal_3;
    (&_S399)->alpha = alpha_0;
    (&_S399)->ior = ior_0;
    return _S399;
}

__device__ __forceinline__ CoatFrame coatFrame(BSDFMaterial material_4, float3  n_2)
{
    CoatFrame _S400 = CoatFrame_x24init_0(make_float3 (0.0f), 0.0f, 0.0f);
    bool _S401 = (material_4.coat) > 0.0f;
    CoatFrame frame_0;
    if(_S401)
    {
        float3  _S402 = material_4.coat_normal;
        bool _S403 = (dot_0(_S402, _S402)) > 0.0f;
        float3  n_c_0;
        if(_S403)
        {
            float3  _S404 = material_4.coat_normal;
            float3  _S405 = ((((_S404)) * make_float3(rnorm3df(((_S404)).x, ((_S404)).y, ((_S404)).z))));
            n_c_0 = _S405;
        }
        else
        {
            n_c_0 = n_2;
        }
        float _S406 = sign_0(dot_0(n_c_0, n_2));
        float _S407 = material_4.coat_roughness;
        CoatFrame _S408 = CoatFrame_x24init_0(n_c_0 * make_float3 (_S406), _S407 * _S407, (F32_max((material_4.coat_ior), (1.00999999046325684f))));
        frame_0 = _S408;
    }
    else
    {
        frame_0 = _S400;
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

__device__ __forceinline__ float3  coatSeries(CoatFrame coat_frame_0, BSDFMaterial material_5)
{
    float3  _S409 = make_float3 (0.0f);
    bool _S410 = (coat_frame_0.ior) > 0.0f;
    float3  series_0;
    if(_S410)
    {
        float _S411 = coat_frame_0.ior * coat_frame_0.ior;
        float _S412 = _S411 * _S411;
        float _S413 = coat_frame_0.ior - 1.0f;
        float _S414 = coat_frame_0.ior + 1.0f;
        float _S415 = _S411 - 1.0f;
        float _S416 = _S411 + 1.0f;
        float _S417 = _S412 - 1.0f;
        float _S418 = _S416 * _S417;
        float _S419 = 0.5f + _S413 * (3.0f * coat_frame_0.ior + 1.0f) / (6.0f * _S414 * _S414) + _S411 * _S415 * _S415 / (_S416 * _S416 * _S416) * (F32_log((_S413 / _S414))) - 2.0f * _S411 * coat_frame_0.ior * (_S411 + 2.0f * coat_frame_0.ior - 1.0f) / _S418 + 8.0f * _S412 * (_S412 + 1.0f) / (_S418 * _S417) * (F32_log((coat_frame_0.ior)));
        float _S420 = 1.0f - (1.0f - _S419) / _S411;
        float3  _S421 = make_float3 (1.0f) - material_5.albedo;
        float3  _S422 = clamp_1(material_5.albedo + _S421 / make_float3 (21.0f) - (make_float3 (1.0f) - material_5.specular_tint) * (material_5.albedo + _S421 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S409, make_float3 (1.0f));
        float3  _S423 = mix_0(material_5.albedo, _S422, material_5.metallic);
        float3  _S424 = material_5.coat_tint;
        float3  _S425 = _S424 * _S424 * make_float3 (1.0f - _S420) / (make_float3 (1.0f) - _S423 * make_float3 (_S420));
        series_0 = _S425;
    }
    else
    {
        series_0 = _S409;
    }
    return series_0;
}

__device__ __forceinline__ float3  reflectedHalf(float3  in_dir_0, float3  out_dir_0)
{
    float3  _S426 = negate_0(in_dir_0);
    float3  _S427 = _S426 + out_dir_0;
    float3  _S428 = ((((_S427)) * make_float3(rnorm3df(((_S427)).x, ((_S427)).y, ((_S427)).z))));
    return _S428;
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
    float _S429 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S430 = eta_i_0 / eta_o_0 * _S429;
    bool _S431 = _S430 < 1.0f;
    float kr_0;
    if(_S431)
    {
        float _S432 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S430 * _S430))))));
        bool _S433 = eta_i_0 == eta_o_0;
        float _S434 = _slang_select(_S433, cos_theta_0,_S432);
        float _S435 = eta_o_0 * cos_theta_0;
        float _S436 = eta_i_0 * _S434;
        float _S437 = (_S435 - _S436) / (_S435 + _S436);
        float _S438 = eta_i_0 * cos_theta_0;
        float _S439 = eta_o_0 * _S434;
        float _S440 = (_S438 - _S439) / (_S438 + _S439);
        float _S441 = (_S437 * _S437 + _S440 * _S440) / 2.0f;
        kr_0 = _S441;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

static __device__ float3  refract_0(float3  i_7, float3  n_3, float eta_0)
{
    float _S442 = dot_0(n_3, i_7);
    float _S443 = 1.0f - eta_0 * eta_0 * (1.0f - _S442 * _S442);
    if(_S443 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_7 - make_float3 (eta_0 * _S442 + (F32_sqrt((_S443)))) * n_3;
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
    float _S444 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S444 / (_S444 + length_0(make_float3 (alphas_1.x * w_1.x, alphas_1.y * w_1.y, _S444)));
}

__device__ float smithG1(float alpha_1, float n_dot_x_0)
{
    bool _S445 = !(alpha_1 > 0.0f);
    if(_S445)
    {
        return 1.0f;
    }
    float _S446 = alpha_1 * alpha_1;
    return 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S446 + (1.0f - _S446) * n_dot_x_0 * n_dot_x_0))));
}

__device__ float maskingG1(float3  l_0, float3  n_i_2, float side_0, float alpha_2, AnisotropicFrame frame_1)
{
    bool _S447 = (frame_1.alphas.x) > 0.0f;
    if(_S447)
    {
        float3  _S448 = anisotropicLocal(l_0, frame_1.tangent, n_i_2 * make_float3 (side_0));
        float _S449 = anisotropicG1(_S448, frame_1.alphas);
        return _S449;
    }
    float _S450 = smithG1(alpha_2, (F32_max((side_0 * dot_0(n_i_2, l_0)), (0.0f))));
    return _S450;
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
    HalfTerms_0 _S451;
    (&_S451)->v_dot_h_0 = v_dot_h_1;
    (&_S451)->refracted_1 = refracted_2;
    (&_S451)->F_dielectric_0 = F_dielectric_1;
    (&_S451)->G1_l_0 = G1_l_1;
    return _S451;
}

struct CoatLayer_0
{
    float3  coat_0;
    float3  up_0;
    float3  through_0;
};

static __device__ CoatLayer_0 CoatLayer_x24init_0(float3  coat_1, float3  up_1, float3  through_1)
{
    CoatLayer_0 _S452;
    (&_S452)->coat_0 = coat_1;
    (&_S452)->up_0 = up_1;
    (&_S452)->through_0 = through_1;
    return _S452;
}

__device__ __forceinline__ float coatFresnel(float3  in_dir_1, float3  v_2, float3  coat_h_0, CoatFrame coat_frame_1, float eta_i_1, bool behind_0)
{
    float _S453 = dot_0(coat_frame_1.normal, reflect_0(in_dir_1, coat_h_0));
    float _S454 = (F32_abs((dot_0(v_2, coat_h_0))));
    float _S455 = eta_i_1 / coat_frame_1.ior * (F32_sqrt(((F32_max((1.0f - _S454 * _S454), (0.0f))))));
    float _S456 = (F32_sqrt(((F32_max((1.0f - _S455 * _S455), (0.0f))))));
    float _S457 = _slang_select(behind_0, _S456,_S454);
    float _S458 = _slang_select(behind_0, coat_frame_1.ior,1.0f);
    float _S459 = _slang_select(behind_0, 1.0f,coat_frame_1.ior);
    float _S460 = fresnel(_S457, _S458, _S459);
    float _S461 = smithG1(coat_frame_1.alpha, _S453);
    float _S462 = _S460 * _S461;
    bool _S463 = _S453 > 0.0f;
    float _S464 = _slang_select(_S463, _S462,0.0f);
    return _S464;
}

static __device__ Weights Weights_x24init_0(float v_dot_h_2, float3  refracted_3, float3  F_0, float reflect_weight_0, float3  diffuse_weight_0, float3  refract_weight_0, float p_diffuse_0, float p_reflect_0, float p_refract_0, float p_sheen_velvet_0, float p_toon_0, float3  sheen_0, float3  toon_0, float3  coat_2, float p_coat_0, float translucent_share_0)
{
    Weights _S465;
    (&_S465)->v_dot_h = v_dot_h_2;
    (&_S465)->refracted = refracted_3;
    (&_S465)->F = F_0;
    (&_S465)->reflect_weight = reflect_weight_0;
    (&_S465)->diffuse_weight = diffuse_weight_0;
    (&_S465)->refract_weight = refract_weight_0;
    (&_S465)->p_diffuse = p_diffuse_0;
    (&_S465)->p_reflect = p_reflect_0;
    (&_S465)->p_refract = p_refract_0;
    (&_S465)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S465)->p_toon = p_toon_0;
    (&_S465)->sheen = sheen_0;
    (&_S465)->toon = toon_0;
    (&_S465)->coat = coat_2;
    (&_S465)->p_coat = p_coat_0;
    (&_S465)->translucent_share = translucent_share_0;
    return _S465;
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

__device__ float translucentShare(BSDFMaterial material_6)
{
    float _S466 = rgb_to_greyscale(material_6.translucent);
    float _S467 = rgb_to_greyscale(material_6.albedo);
    float _S468 = _S466 / (_S467 + _S466);
    bool _S469 = _S466 > 0.0f;
    float _S470 = _slang_select(_S469, _S468,0.0f);
    return _S470;
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_2, float3  v_3, float3  n_i_3, float3  h_0, float3  coat_h_1, float3  ggx_n_0, float3  coat_n_0, AnisotropicFrame frame_2, SheenProfile sheen_profile_0, CoatFrame coat_frame_2, float3  coat_series_0, BSDFMaterial material_7, float eta_i_2, float eta_o_1)
{
    float _S471 = (F32_min(((F32_sqrt((material_7.specular_level))) * (F32_abs((eta_i_2 - eta_o_1))) / (eta_i_2 + eta_o_1)), (0.9999847412109375f)));
    float _S472 = _S471 * _S471;
    float _S473 = (1.0f + _S471) / (1.0f - _S471);
    float3  _S474 = make_float3 (1.0f);
    float3  _S475 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  scale_1;
    if(sheen_profile_0.on)
    {
        float _S476 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S477 = make_float3 (1.0f) - material_7.sheen * make_float3 (_S476);
        float _S478 = rgb_to_greyscale(material_7.sheen);
        float _S479 = _S478 * _S476;
        float3  _S480 = material_7.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S479;
        sheen_1 = _S480;
        scale_1 = _S477;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S475;
        scale_1 = _S474;
    }
    float _S481 = (F32_abs((material_7.toon.x)));
    bool _S482 = _S481 > 0.0f;
    float toon_component_0;
    float3  toon_1;
    if(_S482)
    {
        float _S483 = (F32_min((_S481), (1.0f)));
        float3  scale_2 = scale_1 * make_float3 (1.0f - _S483);
        float _S484 = rgb_to_greyscale(material_7.albedo);
        float _S485 = _S483 * _S484;
        float3  _S486 = make_float3 (_S483) * material_7.albedo;
        toon_component_0 = _S485;
        toon_1 = _S486;
        scale_1 = scale_2;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S475;
    }
    bool _S487 = (material_7.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S487)
    {
        float _S488 = frame_2.alphas.x;
        float _S489 = (F32_sqrt(((F32_min((_S488), (frame_2.alphas.y))))));
        bool _S490 = _S488 > 0.0f;
        float _S491 = _slang_select(_S490, _S489,material_7.roughness);
        float _S492 = _S491 * _S491;
        float _S493 = (F32_pow((_S492), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S492) / (1.0f + 1.28094995021820068f * _S492);
        bool _S494 = _S492 > 0.0f;
        float _S495 = _slang_select(_S494, _S493,0.0f);
        float _S496 = clamp_0(dot_0(n_i_3, v_3), 0.0f, 1.0f);
        float _S497 = _S492 * _S491;
        float _S498 = (F32_min((1.00064504146575928f - _S491 * (0.00375499995425344f + _S496 * (-0.04133399948477745f + _S496 * (-0.90938502550125122f + _S496 * 0.35275399684906006f))) - _S492 * (0.27602800726890564f + _S496 * (1.27023398876190186f + _S496 * 0.04740000143647194f)) - _S497 * (0.31452900171279907f - _S496 * 0.34830701351165771f) + _S497 * _S491 * 0.27229699492454529f), (1.0f)));
        float3  _S499 = make_float3 (1.0f) - material_7.albedo;
        float3  _S500 = clamp_1(material_7.albedo + _S499 / make_float3 (21.0f) - (make_float3 (1.0f) - material_7.specular_tint) * (material_7.albedo + _S499 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S475, _S474);
        float3  _S501 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - _S500 * make_float3 (_S495)), make_float3 (1.0f / (F32_max((_S498), (0.0000152587890625f)))));
        rebounce_0 = _S501;
    }
    else
    {
        rebounce_0 = _S474;
    }
    float _S502 = dot_0(h_0, v_3);
    float _S503 = (F32_abs((_S502)));
    bool _S504 = eta_i_2 > eta_o_1;
    float _S505 = _slang_select(_S504, _S473,1.0f);
    float _S506 = _slang_select(_S504, 1.0f,_S473);
    float _S507 = fresnel(_S503, _S505, _S506);
    float _S508 = eta_i_2 * eta_i_2;
    float _S509 = eta_o_1 * eta_o_1;
    bool _S510 = (_S508 * (1.0f - _S502 * _S502)) >= _S509;
    float3  _S511 = material_7.specular_tint * make_float3 (_S472);
    float3  _S512 = make_float3 (1.0f) - _S511;
    float _S513 = 1.0f - _S472;
    float3  _S514 = _S511 + _S512 * make_float3 (_S507 - _S472) / make_float3 (_S513);
    float3  _S515 = _slang_select(_S510, _S474,_S514);
    bool _S516 = (material_7.transmission) > 0.0f;
    bool _S517;
    if(_S516)
    {
        _S517 = !_S510;
    }
    else
    {
        _S517 = false;
    }
    float3  refracted_4;
    if(_S517)
    {
        float _S518 = eta_i_2 / eta_o_1;
        float3  _S519 = refract_0(in_dir_2, h_0, _S518);
        float3  _S520 = ((((_S519)) * make_float3(rnorm3df(((_S519)).x, ((_S519)).y, ((_S519)).z))));
        refracted_4 = _S520;
    }
    else
    {
        refracted_4 = _S475;
    }
    float _S521 = 1.0f - material_7.metallic;
    float _S522 = (1.0f - material_7.transmission) * _S521;
    bool _S523 = _S522 > 0.0f;
    float G1_l_2;
    if(_S523)
    {
        float _S524 = material_7.roughness;
        float _S525 = maskingG1(reflect_0(in_dir_2, h_0), n_i_3, 1.0f, _S524 * _S524, frame_2);
        G1_l_2 = _S525;
    }
    else
    {
        G1_l_2 = 0.0f;
    }
    HalfTerms_0 _S526 = HalfTerms_x24init_0(_S502, refracted_4, _S515, G1_l_2);
    CoatLayer_0 _S527 = CoatLayer_x24init_0(_S475, _S474, _S474);
    bool _S528 = (dot_0(coat_h_1, coat_h_1)) > 0.0f;
    CoatLayer_0 layer_0;
    if(_S528)
    {
        float _S529 = coatFresnel(in_dir_2, v_3, coat_h_1, coat_frame_2, eta_i_2, _S504);
        float _S530 = material_7.coat * _S529;
        float3  _S531 = material_7.coat_tint;
        float3  _S532 = _S531 * _S531;
        float3  _S533 = _slang_select(_S504, _S532,_S474);
        float3  _S534 = make_float3 (_S530) * _S533;
        float _S535 = 1.0f - _S529;
        bool _S536 = !_S504;
        float3  _S537 = _slang_select(_S536, coat_series_0,_S474);
        float3  _S538 = mix_0(_S474, make_float3 (_S535) * _S537, material_7.coat);
        float3  _S539 = mix_0(_S474, make_float3 (_S535) * material_7.coat_tint, material_7.coat);
        CoatLayer_0 _S540 = CoatLayer_x24init_0(_S534, _S538, _S539);
        layer_0 = _S540;
    }
    else
    {
        layer_0 = _S527;
    }
    float3  _S541 = scale_1 * layer_0.coat_0;
    float _S542 = rgb_to_greyscale(_S541);
    float3  F_metal_0;
    if(_S487)
    {
        float _S543 = (F32_min(((F32_abs((_S526.v_dot_h_0)))), (1.0f)));
        float _S544 = 1.0f - _S543;
        float _S545 = _S544 * _S544;
        float3  _S546 = make_float3 (1.0f) - material_7.albedo;
        float3  _S547 = material_7.albedo + _S546 * make_float3 (0.46266436576843262f);
        float3  _S548 = clamp_1(material_7.albedo + _S546 * make_float3 (_S545) * make_float3 (_S545) * make_float3 (_S544) - (make_float3 (1.0f) - material_7.specular_tint) * _S547 * make_float3 (_S543) * make_float3 (_S545) * make_float3 (_S545) * make_float3 (_S545) * make_float3 (17.65138435363769531f), _S475, _S474);
        F_metal_0 = _S548;
    }
    else
    {
        F_metal_0 = _S475;
    }
    float3  _S549 = mix_0(_S526.F_dielectric_0, F_metal_0 * rebounce_0, material_7.metallic);
    CoatLayer_0 _S550 = layer_0;
    float3  F_1 = _S549 * scale_1 * layer_0.up_0;
    float _S551 = rgb_to_greyscale(F_1);
    float3  _S552 = make_float3 (_S522) * (make_float3 (1.0f) - _S526.F_dielectric_0 * make_float3 (_S526.G1_l_0)) * scale_1;
    float3  _S553 = _S552 * _S550.up_0;
    float _S554 = material_7.transmission * _S521;
    float3  _S555 = make_float3 (_S554) * (make_float3 (1.0f) - _S526.F_dielectric_0) * scale_1;
    CoatLayer_0 _S556 = layer_0;
    float3  _S557 = _S555 * layer_0.through_0;
    float _S558 = (F32_max((_S551), (0.0f)));
    float _S559 = rgb_to_greyscale(_S553);
    float _S560 = (F32_max((_S559), (0.0f)));
    float _S561 = rgb_to_greyscale(_S557);
    float _S562 = length_0(_S526.refracted_1);
    float _S563 = sign_0(_S562);
    float _S564 = (F32_max((_S561 * _S563), (0.0f)));
    float _S565 = _S558 + _S560 + _S564 + toon_component_0 + _S542;
    float _S566 = (F32_min((sheen_component_0), (1.0f)));
    bool _S567 = sheen_component_0 > 0.0f;
    if(_S567)
    {
        _S517 = !(_S565 > 0.0f);
    }
    else
    {
        _S517 = false;
    }
    float _S568 = _slang_select(_S517, 1.0f,_S566);
    float _S569 = (1.0f - _S568) / (F32_max((_S565), (0.0000152587890625f)));
    float _S570 = _S560 * _S569;
    float _S571 = _S558 * _S569;
    float _S572 = _S564 * _S569;
    Weights _S573 = Weights_x24init_0(_S526.v_dot_h_0, _S526.refracted_1, F_1, 1.0f, _S553, _S557, _S570, _S571, _S572, _S568, toon_component_0 * _S569, sheen_1, toon_1, _S541, _S542 * _S569, 0.0f);
    bool _S574 = any_1(ggx_n_0 != h_0);
    Weights leaving_0;
    if(_S574)
    {
        float _S575 = dot_0(ggx_n_0, v_3);
        float _S576 = (F32_abs((_S575)));
        float _S577 = _slang_select(_S504, _S473,1.0f);
        float _S578 = _slang_select(_S504, 1.0f,_S473);
        float _S579 = fresnel(_S576, _S577, _S578);
        bool _S580 = (_S508 * (1.0f - _S575 * _S575)) >= _S509;
        float3  _S581 = _S511 + _S512 * make_float3 (_S579 - _S472) / make_float3 (_S513);
        float3  _S582 = _slang_select(_S580, _S474,_S581);
        if(_S516)
        {
            _S517 = !_S580;
        }
        else
        {
            _S517 = false;
        }
        if(_S517)
        {
            float _S583 = eta_i_2 / eta_o_1;
            float3  _S584 = refract_0(in_dir_2, ggx_n_0, _S583);
            float3  _S585 = ((((_S584)) * make_float3(rnorm3df(((_S584)).x, ((_S584)).y, ((_S584)).z))));
            refracted_4 = _S585;
        }
        else
        {
            refracted_4 = _S475;
        }
        if(_S523)
        {
            float _S586 = material_7.roughness;
            float _S587 = maskingG1(reflect_0(in_dir_2, ggx_n_0), n_i_3, 1.0f, _S586 * _S586, frame_2);
            G1_l_2 = _S587;
        }
        else
        {
            G1_l_2 = 0.0f;
        }
        HalfTerms_0 _S588 = HalfTerms_x24init_0(_S575, refracted_4, _S582, G1_l_2);
        float _S589 = rgb_to_greyscale(_S541);
        if(_S487)
        {
            float _S590 = (F32_min(((F32_abs((_S588.v_dot_h_0)))), (1.0f)));
            float _S591 = 1.0f - _S590;
            float _S592 = _S591 * _S591;
            float3  _S593 = make_float3 (1.0f) - material_7.albedo;
            float3  _S594 = material_7.albedo + _S593 * make_float3 (0.46266436576843262f);
            float3  _S595 = clamp_1(material_7.albedo + _S593 * make_float3 (_S592) * make_float3 (_S592) * make_float3 (_S591) - (make_float3 (1.0f) - material_7.specular_tint) * _S594 * make_float3 (_S590) * make_float3 (_S592) * make_float3 (_S592) * make_float3 (_S592) * make_float3 (17.65138435363769531f), _S475, _S474);
            F_metal_0 = _S595;
        }
        else
        {
            F_metal_0 = _S475;
        }
        float3  _S596 = mix_0(_S588.F_dielectric_0, F_metal_0 * rebounce_0, material_7.metallic);
        float3  F_2 = _S596 * scale_1 * _S550.up_0;
        float _S597 = rgb_to_greyscale(F_2);
        float3  _S598 = make_float3 (_S522) * (make_float3 (1.0f) - _S588.F_dielectric_0 * make_float3 (_S588.G1_l_0)) * scale_1 * _S550.up_0;
        float3  _S599 = make_float3 (_S554) * (make_float3 (1.0f) - _S588.F_dielectric_0) * scale_1 * _S556.through_0;
        float _S600 = (F32_max((_S597), (0.0f)));
        float _S601 = rgb_to_greyscale(_S598);
        float _S602 = (F32_max((_S601), (0.0f)));
        float _S603 = rgb_to_greyscale(_S599);
        float _S604 = sign_0(length_0(_S588.refracted_1));
        float _S605 = (F32_max((_S603 * _S604), (0.0f)));
        float _S606 = _S600 + _S602 + _S605 + toon_component_0 + _S589;
        if(_S567)
        {
            _S517 = !(_S606 > 0.0f);
        }
        else
        {
            _S517 = false;
        }
        float _S607 = _slang_select(_S517, 1.0f,_S566);
        float _S608 = (1.0f - _S607) / (F32_max((_S606), (0.0000152587890625f)));
        float _S609 = _S602 * _S608;
        float _S610 = _S600 * _S608;
        float _S611 = _S605 * _S608;
        Weights _S612 = Weights_x24init_0(_S588.v_dot_h_0, _S588.refracted_1, F_2, 1.0f, _S598, _S599, _S609, _S610, _S611, _S607, toon_component_0 * _S608, sheen_1, toon_1, _S541, _S589 * _S608, 0.0f);
        leaving_0 = _S612;
    }
    else
    {
        leaving_0 = _S573;
    }
    bool _S613 = any_1(coat_n_0 != coat_h_1);
    if(_S613)
    {
        _S517 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
    }
    else
    {
        _S517 = false;
    }
    Weights coated_0;
    if(_S517)
    {
        bool _S614 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
        if(_S614)
        {
            float _S615 = coatFresnel(in_dir_2, v_3, coat_n_0, coat_frame_2, eta_i_2, _S504);
            float _S616 = material_7.coat * _S615;
            float3  _S617 = material_7.coat_tint;
            float3  _S618 = _S617 * _S617;
            float3  _S619 = _slang_select(_S504, _S618,_S474);
            float3  _S620 = make_float3 (_S616) * _S619;
            float _S621 = 1.0f - _S615;
            bool _S622 = !_S504;
            float3  _S623 = _slang_select(_S622, coat_series_0,_S474);
            float3  _S624 = mix_0(_S474, make_float3 (_S621) * _S623, material_7.coat);
            float3  _S625 = mix_0(_S474, make_float3 (_S621) * material_7.coat_tint, material_7.coat);
            CoatLayer_0 _S626 = CoatLayer_x24init_0(_S620, _S624, _S625);
            layer_0 = _S626;
        }
        else
        {
            layer_0 = _S527;
        }
        float3  _S627 = scale_1 * layer_0.coat_0;
        float _S628 = rgb_to_greyscale(_S627);
        if(_S487)
        {
            float _S629 = (F32_min(((F32_abs((_S526.v_dot_h_0)))), (1.0f)));
            float _S630 = 1.0f - _S629;
            float _S631 = _S630 * _S630;
            float3  _S632 = make_float3 (1.0f) - material_7.albedo;
            float3  _S633 = material_7.albedo + _S632 * make_float3 (0.46266436576843262f);
            float3  _S634 = clamp_1(material_7.albedo + _S632 * make_float3 (_S631) * make_float3 (_S631) * make_float3 (_S630) - (make_float3 (1.0f) - material_7.specular_tint) * _S633 * make_float3 (_S629) * make_float3 (_S631) * make_float3 (_S631) * make_float3 (_S631) * make_float3 (17.65138435363769531f), _S475, _S474);
            F_metal_0 = _S634;
        }
        else
        {
            F_metal_0 = _S475;
        }
        float3  _S635 = mix_0(_S526.F_dielectric_0, F_metal_0 * rebounce_0, material_7.metallic);
        CoatLayer_0 _S636 = layer_0;
        float3  F_3 = _S635 * scale_1 * layer_0.up_0;
        float _S637 = rgb_to_greyscale(F_3);
        float3  _S638 = _S552 * _S636.up_0;
        float3  _S639 = _S555 * layer_0.through_0;
        float _S640 = (F32_max((_S637), (0.0f)));
        float _S641 = rgb_to_greyscale(_S638);
        float _S642 = (F32_max((_S641), (0.0f)));
        float _S643 = rgb_to_greyscale(_S639);
        float _S644 = sign_0(_S562);
        float _S645 = (F32_max((_S643 * _S644), (0.0f)));
        float _S646 = _S640 + _S642 + _S645 + toon_component_0 + _S628;
        if(_S567)
        {
            _S517 = !(_S646 > 0.0f);
        }
        else
        {
            _S517 = false;
        }
        float _S647 = _slang_select(_S517, 1.0f,_S566);
        float _S648 = (1.0f - _S647) / (F32_max((_S646), (0.0000152587890625f)));
        float _S649 = _S642 * _S648;
        float _S650 = _S640 * _S648;
        float _S651 = _S645 * _S648;
        Weights _S652 = Weights_x24init_0(_S526.v_dot_h_0, _S526.refracted_1, F_3, 1.0f, _S638, _S639, _S649, _S650, _S651, _S647, toon_component_0 * _S648, sheen_1, toon_1, _S627, _S628 * _S648, 0.0f);
        coated_0 = _S652;
    }
    else
    {
        coated_0 = _S573;
    }
    float _S653 = translucentShare(material_7);
    return Weights_x24init_0(leaving_0.v_dot_h, leaving_0.refracted, leaving_0.F, leaving_0.reflect_weight, _S573.diffuse_weight, leaving_0.refract_weight, _S573.p_diffuse, leaving_0.p_reflect, leaving_0.p_refract, _S573.p_sheen_velvet, _S573.p_toon, sheen_1, toon_1, coated_0.coat, coated_0.p_coat, _S653);
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_8, Weights w_2)
{
    float _S654 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S655 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S656 = 1.0f - w_2.translucent_share;
    bool _S657 = n_i_dot_l_0 < 0.0f;
    float _S658 = _slang_select(_S657, w_2.translucent_share,_S656);
    float _S659 = _S655 * _S658;
    bool _S660 = (w_2.translucent_share) > 0.0f;
    float _S661 = _slang_select(_S660, _S659,_S654);
    bool _S662 = n_i_dot_v_0 > 0.0f;
    float _S663 = _slang_select(_S662, _S661,0.0f);
    return _S663;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_1, float3  n_i_4, BSDFMaterial material_9, Weights w_3)
{
    bool _S664 = (dot_0(n_i_4, l_1)) < 0.0f;
    float3  _S665 = _slang_select(_S664, material_9.translucent,material_9.albedo);
    float _S666 = 1.0f - w_3.translucent_share;
    float _S667 = _slang_select(_S664, w_3.translucent_share,_S666);
    float3  _S668 = _S665 / make_float3 (_S667);
    bool _S669 = (w_3.translucent_share) > 0.0f;
    float3  _S670 = _slang_select(_S669, _S668,material_9.albedo);
    return w_3.diffuse_weight * _S670 / make_float3 (w_3.p_diffuse);
}

__device__ float anisotropicD(float3  h_1, float2  alphas_2)
{
    float _S671 = alphas_2.x;
    float _S672 = h_1.x / _S671;
    float _S673 = alphas_2.y;
    float _S674 = h_1.y / _S673;
    float _S675 = h_1.z;
    float _S676 = _S672 * _S672 + _S674 * _S674 + _S675 * _S675;
    return 1.0f / (F32_max((3.14159274101257324f * _S671 * _S673 * _S676 * _S676), (1.17549435082228751e-38f)));
}

__device__ float trowbridgeReitz(float alpha_3, float n_dot_h_0)
{
    float _S677 = alpha_3 * alpha_3;
    float _S678 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S677 * n_dot_h_0 * n_dot_h_0;
    return _S677 / (F32_max((3.14159274101257324f * _S678 * _S678), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_4, float3  h_2, float3  n_i_5, float n_i_dot_v_1, float alpha_4, AnisotropicFrame frame_3, float v_dot_h_3)
{
    float _S679 = dot_0(n_i_5, h_2);
    bool _S680 = (frame_3.alphas.x) > 0.0f;
    bool _S681;
    if(_S680)
    {
        float3  _S682 = anisotropicLocal(v_4, frame_3.tangent, n_i_5);
        float _S683 = anisotropicG1(_S682, frame_3.alphas);
        float3  _S684 = anisotropicLocal(h_2, frame_3.tangent, n_i_5);
        float _S685 = anisotropicD(_S684, frame_3.alphas);
        float _S686 = _S683 * _S685;
        float _S687 = _S686 * v_dot_h_3 / n_i_dot_v_1;
        bool _S688 = v_dot_h_3 > 0.0f;
        if(_S688)
        {
            _S681 = _S679 > 0.0f;
        }
        else
        {
            _S681 = false;
        }
        if(_S681)
        {
            _S681 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S681 = false;
        }
        float _S689 = _slang_select(_S681, _S687,0.0f);
        return _S689;
    }
    float _S690 = smithG1(alpha_4, n_i_dot_v_1);
    float _S691 = _S690 * v_dot_h_3;
    float _S692 = trowbridgeReitz(alpha_4, _S679);
    float _S693 = _S691 * _S692 / n_i_dot_v_1;
    bool _S694 = alpha_4 > 0.0f;
    if(_S694)
    {
        _S681 = v_dot_h_3 > 0.0f;
    }
    else
    {
        _S681 = false;
    }
    if(_S681)
    {
        _S681 = _S679 > 0.0f;
    }
    else
    {
        _S681 = false;
    }
    if(_S681)
    {
        _S681 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S681 = false;
    }
    float _S695 = _slang_select(_S681, _S693,0.0f);
    return _S695;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_0, Weights w_4, float eta_i_3, float eta_o_2)
{
    float _S696 = eta_i_3 * w_4.v_dot_h + eta_o_2 * l_dot_h_0;
    float _S697 = w_4.p_refract * pdf_h_0 * eta_o_2 * eta_o_2 * (F32_abs((l_dot_h_0))) / (_S696 * _S696);
    bool _S698 = eta_i_3 != eta_o_2;
    bool _S699;
    if(_S698)
    {
        _S699 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S699 = false;
    }
    float _S700 = _slang_select(_S699, _S697,0.0f);
    return _S700;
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

__device__ __forceinline__ float3  refractBSDF(float G1_l_3, BSDFMaterial material_10, Weights w_5)
{
    bool _S701 = (material_10.ior) == 1.0f;
    float _S702 = _slang_select(_S701, 1.0f,G1_l_3);
    return w_5.refract_weight * make_float3 (_S702) * sqrt_0(material_10.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_1, Weights w_6)
{
    float _S703 = w_6.p_reflect * pdf_h_1 / (4.0f * w_6.v_dot_h);
    bool _S704 = pdf_h_1 > 0.0f;
    float _S705 = _slang_select(_S704, _S703,0.0f);
    return _S705;
}

__device__ __forceinline__ float3  reflectBSDF(float G1_l_4, Weights w_7)
{
    float3  _S706 = make_float3 (0.0f);
    float3  _S707 = make_float3 (w_7.reflect_weight * G1_l_4) * w_7.F / make_float3 (w_7.p_reflect);
    bool _S708 = (w_7.p_reflect) > 0.0f;
    float3  _S709 = _slang_select(_S708, _S707,_S706);
    return _S709;
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_8)
{
    float _S710 = w_8.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S711 = n_i_dot_l_1 > 0.0f;
    bool _S712;
    if(_S711)
    {
        _S712 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S712 = false;
    }
    float _S713 = _slang_select(_S712, _S710,0.0f);
    return _S713;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_5, float3  h_3, float3  n_i_6, BSDFMaterial material_11, Weights w_9)
{
    float _S714 = dot_0(n_i_6, h_3);
    float _S715 = (F32_max((dot_0(n_i_6, l_2)), (0.0f)));
    float _S716 = (F32_max((dot_0(n_i_6, v_5)), (0.0f)));
    bool _S717 = (material_11.velvet) > 0.0f;
    float f_1;
    if(_S717)
    {
        float _S718 = (F32_max((material_11.sheen_roughness), (0.00999999977648258f)));
        float _S719 = _S718 * _S718;
        float _S720 = (F32_max((1.0f - _S714 * _S714), (0.0000152587890625f)));
        float _S721 = (F32_exp((- _S714 * _S714 / (_S720 * _S719)))) / (3.14159274101257324f * _S719 * _S720 * _S720) * (F32_min((1.0f), (2.0f * _S714 * (F32_min((_S715), (_S716))) / (F32_max(((F32_abs((dot_0(h_3, v_5))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S715 * _S716), (0.0000152587890625f)));
        f_1 = _S721;
    }
    else
    {
        float _S722 = 1.0f / (F32_max((material_11.sheen_roughness), (0.05000000074505806f)));
        float _S723 = (2.0f + _S722) * (F32_pow(((F32_max((1.0f - _S714 * _S714), (0.0f)))), (0.5f * _S722))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S715 + _S716 - _S715 * _S716)), (0.0000152587890625f)));
        f_1 = _S723;
    }
    return w_9.sheen * make_float3 (f_1 * _S715 * 2.0f * 3.14159274101257324f / w_9.p_sheen_velvet);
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
    float _S724 = (F32_max((1.0f - (t_5 - a_3) / (F32_max((s_0), (0.0000152587890625f)))), (0.0f)));
    bool _S725 = t_5 < a_3;
    float _S726 = _slang_select(_S725, 1.0f,_S724);
    return _S726;
}

__device__ __forceinline__ float toonIntegral(float t_6, float a_4, float s_1, bool glossy_0)
{
    float _S727 = (F32_min((t_6), (a_4)));
    float _S728 = (F32_sin((_S727)));
    float _S729 = _S728 * _S728 / 2.0f;
    float _S730 = 1.0f - (F32_cos((_S727)));
    float _S731 = _slang_select(glossy_0, _S730,_S729);
    bool _S732 = t_6 > a_4;
    bool _S733;
    if(_S732)
    {
        _S733 = s_1 > 0.0f;
    }
    else
    {
        _S733 = false;
    }
    float integral_0;
    if(_S733)
    {
        if(glossy_0)
        {
            float _S734 = (F32_cos((a_4)));
            float _S735 = (F32_cos((t_6)));
            integral_0 = (1.0f + a_4 / s_1) * (_S734 - _S735) - ((F32_sin((t_6))) - t_6 * _S735 - ((F32_sin((a_4))) - a_4 * _S734)) / s_1;
        }
        else
        {
            float _S736 = 2.0f * a_4;
            float _S737 = (F32_cos((_S736)));
            float _S738 = 2.0f * t_6;
            float _S739 = (F32_cos((_S738)));
            integral_0 = (1.0f + a_4 / s_1) * (_S737 - _S739) / 4.0f - ((F32_sin((_S738))) / 8.0f - t_6 * _S739 / 4.0f - ((F32_sin((_S736))) / 8.0f - a_4 * _S737 / 4.0f)) / s_1;
        }
        float integral_1 = _S731 + integral_0;
        integral_0 = integral_1;
    }
    else
    {
        integral_0 = _S731;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_5, float s_2, float b_1, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S740;
    (&_S740)->glossy = glossy_1;
    (&_S740)->a = a_5;
    (&_S740)->s = s_2;
    (&_S740)->b = b_1;
    (&_S740)->norm = norm_0;
    (&_S740)->view = view_0;
    (&_S740)->axis = axis_0;
    return _S740;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_6, float3  n_i_7, BSDFMaterial material_12)
{
    float _S741 = material_12.toon.x;
    bool _S742 = _S741 < 0.0f;
    float _S743 = clamp_0(material_12.toon.y / _S741, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S744 = clamp_0(material_12.toon.z / _S741, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S745 = (F32_min((_S743 + _S744), (1.57079637050628662f)));
    float _S746 = dot_0(n_i_7, v_6);
    float _S747 = toonP((F32_acos(((F32_min((_S746), (1.0f)))))), _S743, _S744);
    float3  axis_1;
    if(_S742)
    {
        float3  _S748 = make_float3 (2.0f * _S746) * n_i_7 - v_6;
        float3  _S749 = ((((_S748)) * make_float3(rnorm3df(((_S748)).x, ((_S748)).y, ((_S748)).z))));
        axis_1 = _S749;
    }
    else
    {
        axis_1 = n_i_7;
    }
    float _S750 = toonIntegral(_S745, _S743, _S744, _S742);
    return ToonProfile_x24init_0(_S742, _S743, _S744, _S745, 6.28318548202514648f * _S750, _S747, axis_1);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_8, ToonProfile profile_1, Weights w_10)
{
    float _S751 = dot_0(n_i_8, l_3);
    float _S752 = dot_0(l_3, profile_1.axis);
    float _S753 = _slang_select(profile_1.glossy, _S752,_S751);
    float _S754 = (F32_acos((clamp_0(_S753, -1.0f, 1.0f))));
    float _S755 = toonP(_S754, profile_1.a, profile_1.s);
    float _S756 = w_10.p_toon * _S755;
    float _S757 = _slang_select(profile_1.glossy, 1.0f,_S751);
    float _S758 = _S756 * _S757 / profile_1.norm;
    bool _S759;
    if(profile_1.glossy)
    {
        _S759 = true;
    }
    else
    {
        _S759 = _S751 > 0.0f;
    }
    float _S760 = _slang_select(_S759, _S758,0.0f);
    return _S760;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_9, ToonProfile profile_2, Weights w_11)
{
    float _S761 = (F32_max((dot_0(n_i_9, l_4)), (0.0f)));
    float _S762 = _slang_select(profile_2.glossy, _S761,profile_2.view);
    return w_11.toon * make_float3 (_S762) / make_float3 (w_11.p_toon);
}

__device__ __forceinline__ float coatPDF(float3  v_7, float3  coat_h_2, CoatFrame coat_frame_3, Weights w_12)
{
    bool _S763 = !((coat_frame_3.alpha) > 0.0f);
    if(_S763)
    {
        return 0.0f;
    }
    float _S764 = dot_0(coat_frame_3.normal, v_7);
    float _S765 = smithG1(coat_frame_3.alpha, _S764);
    float _S766 = trowbridgeReitz(coat_frame_3.alpha, dot_0(coat_frame_3.normal, coat_h_2));
    return w_12.p_coat * (_S765 * _S766 / (4.0f * _S764));
}

__device__ __forceinline__ float3  coatBSDF(Weights w_13)
{
    return w_13.coat / make_float3 (w_13.p_coat);
}

__device__ __forceinline__ void BSDF(float3  in_dir_3, float3  out_dir_1, float3  n_6, BSDFMaterial material_13, float eta_i_4, float eta_o_3, bool refracted_5, Facets facets_0, FixedArray<float3 , 6>  * throughputs_0, FixedArray<float, 6>  * pdfs_0)
{
    float3  _S767 = negate_0(in_dir_3);
    float _S768 = dot_0(n_6, _S767);
    float _S769 = sign_0(_S768);
    float3  _S770 = n_6 * make_float3 (_S769);
    float _S771 = dot_0(_S770, out_dir_1);
    float _S772 = material_13.roughness;
    float _S773 = _S772 * _S772;
    AnisotropicFrame _S774 = anisotropicFrame(material_13, _S770);
    SheenProfile _S775 = sheenProfile(_S767, _S770, material_13);
    CoatFrame _S776 = coatFrame(material_13, _S770);
    float3  _S777 = coatSeries(_S776, material_13);
    float _S778 = rgb_to_greyscale(material_13.translucent);
    bool _S779 = _S778 > 0.0f;
    bool _S780 = (dot_0(n_6, out_dir_1) * _S768) < 0.0f;
    bool _S781 = (F32_abs((material_13.toon.x))) > 0.0f;
    float3  _S782 = facets_0.coat_h;
    bool _S783 = (dot_0(_S782, _S782)) > 0.0f;
    bool _S784;
    if(_S779)
    {
        _S784 = _S780;
    }
    else
    {
        _S784 = false;
    }
    bool _S785 = _S784 == refracted_5;
    bool _S786 = !refracted_5;
    if(_S786)
    {
        _S784 = _S781;
    }
    else
    {
        _S784 = false;
    }
    bool _S787;
    if(_S786)
    {
        _S787 = _S783;
    }
    else
    {
        _S787 = false;
    }
    float3  _S788 = make_float3 (0.0f);
    float3  ggx_n_1;
    if(refracted_5)
    {
        float3  _S789 = negate_0(make_float3 (eta_i_4) * _S767 + make_float3 (eta_o_3) * out_dir_1);
        float3  _S790 = ((((_S789)) * make_float3(rnorm3df(((_S789)).x, ((_S789)).y, ((_S789)).z))));
        float _S791 = sign_0(dot_0(_S790, _S770));
        float3  _S792 = _S790 * make_float3 (_S791);
        ggx_n_1 = _S792;
    }
    else
    {
        float3  _S793 = reflectedHalf(in_dir_3, out_dir_1);
        ggx_n_1 = _S793;
    }
    float3  _S794 = _slang_select(_S787, ggx_n_1,_S788);
    Weights _S795 = lobeWeights(in_dir_3, _S767, _S770, facets_0.h, facets_0.coat_h, ggx_n_1, _S794, _S774, _S775, _S776, _S777, material_13, eta_i_4, eta_o_3);
    FixedArray<float3 , 6>  _S796 = { { _S788, _S788, _S788, _S788, _S788, _S788 } };
    (*throughputs_0)[int(0)] = _S788;
    (*throughputs_0)[int(1)] = _S788;
    (*throughputs_0)[int(2)] = _S788;
    (*throughputs_0)[int(3)] = _S788;
    (*throughputs_0)[int(4)] = _S788;
    (*throughputs_0)[int(5)] = _S788;
    FixedArray<float, 6>  _S797 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
    (*pdfs_0)[int(0)] = 0.0f;
    (*pdfs_0)[int(1)] = 0.0f;
    (*pdfs_0)[int(2)] = 0.0f;
    (*pdfs_0)[int(3)] = 0.0f;
    (*pdfs_0)[int(4)] = 0.0f;
    (*pdfs_0)[int(5)] = 0.0f;
    bool _S798;
    if(_S785)
    {
        _S798 = (_S795.p_diffuse) > 0.0f;
    }
    else
    {
        _S798 = false;
    }
    if(_S798)
    {
        float _S799 = diffusePDF(_S771, (F32_abs((_S768))), material_13, _S795);
        (*pdfs_0)[int(0)] = _S799;
        float3  _S800 = diffuseBSDF(out_dir_1, _S770, material_13, _S795);
        (*throughputs_0)[int(0)] = _S800;
    }
    float _S801 = _slang_select(refracted_5, _S795.p_refract,_S795.p_reflect);
    bool _S802 = _S801 > 0.0f;
    if(_S802)
    {
        float _S803 = vndfPDF(_S767, ggx_n_1, _S770, (F32_abs((_S768))), _S773, _S774, _S795.v_dot_h);
        if(refracted_5)
        {
            float _S804 = refractPDF(dot_0(out_dir_1, ggx_n_1), _S803, _S795, eta_i_4, eta_o_3);
            (*pdfs_0)[int(1)] = _S804;
            float _S805 = maskingG1(out_dir_1, _S770, -1.0f, _S773, _S774);
            float3  _S806 = refractBSDF(_S805, material_13, _S795);
            (*throughputs_0)[int(1)] = _S806;
        }
        else
        {
            float _S807 = reflectPDF(_S803, _S795);
            (*pdfs_0)[int(2)] = _S807;
            float _S808 = maskingG1(out_dir_1, _S770, 1.0f, _S773, _S774);
            float3  _S809 = reflectBSDF(_S808, _S795);
            (*throughputs_0)[int(2)] = _S809;
        }
    }
    if(_S786)
    {
        _S798 = (_S795.p_sheen_velvet) > 0.0f;
    }
    else
    {
        _S798 = false;
    }
    if(_S798)
    {
        float _S810 = sheenVelvetPDF(_S771, (F32_abs((_S768))), _S795);
        (*pdfs_0)[int(3)] = _S810;
        float3  _S811 = sheenVelvetBSDF(out_dir_1, _S767, ggx_n_1, _S770, material_13, _S795);
        (*throughputs_0)[int(3)] = _S811;
    }
    if(_S784)
    {
        _S784 = (_S795.p_toon) > 0.0f;
    }
    else
    {
        _S784 = false;
    }
    if(_S784)
    {
        ToonProfile _S812 = toonProfile(_S767, _S770, material_13);
        float _S813 = toonPDF(out_dir_1, _S770, _S812, _S795);
        (*pdfs_0)[int(4)] = _S813;
        float3  _S814 = toonBSDF(out_dir_1, _S770, _S812, _S795);
        (*throughputs_0)[int(4)] = _S814;
    }
    if(_S787)
    {
        _S784 = (_S795.p_coat) > 0.0f;
    }
    else
    {
        _S784 = false;
    }
    if(_S784)
    {
        float _S815 = coatPDF(_S767, _S794, _S776, _S795);
        (*pdfs_0)[int(5)] = _S815;
        float3  _S816 = coatBSDF(_S795);
        (*throughputs_0)[int(5)] = _S816;
    }
    return;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_4, float3  dir_7, FKSurface * surface_1, BSDFMaterial * material_14, float2  eta_1, bool is_inside_2, Facets * facets_1, float pdf_1, FixedArray<float3 , 6>  * terms_0, FixedArray<float, 6>  * pdfs_1)
{
    bool _S817 = wrongSide_0(is_inside_2, false, dir_7, surface_1->geometry_n);
    BSDF(in_dir_4, dir_7, surface_1->smooth_n, *material_14, eta_1.x, eta_1.y, _S817, *facets_1, terms_0, pdfs_1);
    float3  _S818 = make_float3 (0.0f);
    uint i_11 = 0U;
    float3  f_2 = _S818;
    for(;;)
    {
        if(i_11 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S819 = ((*pdfs_1)[i_11]) > 0.0f;
        if(_S819)
        {
            float3  _S820 = (*terms_0)[i_11] * make_float3 ((*pdfs_1)[i_11]) / make_float3 ((*pdfs_1)[i_11] + pdf_1);
            (*terms_0)[i_11] = _S820;
            float3  f_3 = f_2 + (*terms_0)[i_11];
            f_2 = f_3;
        }
        uint i_12 = i_11 + 1U;
        i_11 = i_12;
    }
    return f_2;
}

static __device__ __noinline__ float3  skyColor_0(float3  dir_8, FixedArray<float3 , 6>  * terms_1, FixedArray<float, 6>  * pdfs_2, uint depth_1)
{
    float3  _S821 = make_float3 (0.0f);
    bool shaded_0 = false;
    float3  world_0 = _S821;
    uint i_13 = 0U;
    float3  color_1 = _S821;
    for(;;)
    {
        if(i_13 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S822 = ((*pdfs_2)[i_13]) > 0.0f;
        if(_S822)
        {
            bool _S823 = (fcptWorldReadsPath());
            bool _S824;
            if(_S823)
            {
                _S824 = true;
            }
            else
            {
                _S824 = !shaded_0;
            }
            bool shaded_1;
            float3  world_1;
            if(_S824)
            {
                bool _S825 = i_13 == 5U;
                uint _S826 = _slang_select(_S825, 5U,i_13);
                bool _S827 = i_13 == 4U;
                uint _S828 = _slang_select(_S827, 6U,_S826);
                bool _S829 = i_13 == 3U;
                uint _S830 = _slang_select(_S829, 4U,_S828);
                float3  _S831 = (fcptEnvMapSample((dir_8), (depth_1), (_S830)));
                world_1 = _S831;
                shaded_1 = true;
            }
            else
            {
                world_1 = world_0;
                shaded_1 = shaded_0;
            }
            float3  color_2 = color_1 + (*terms_1)[i_13] * world_1;
            shaded_0 = shaded_1;
            world_0 = world_1;
            color_1 = color_2;
        }
        uint i_14 = i_13 + 1U;
        i_13 = i_14;
    }
    return color_1;
}

static __device__ __forceinline__ SkySample sampleSky_0(FKRay * ray_0, FKSurface * surface_2, float wavelength_3, float2  eta_2, bool is_inside_3, uint init_random_state_0, Facets * facets_2, ShadowContext * context_2)
{
    uint2  _S832 = (fcptEnvironmentCdfSize());
    uint2  _S833 = make_uint2 (1U, 0U);
    uint2  _S834 = _S832 - _S833;
    float2  _S835 = drawPair(init_random_state_0, 6U);
    float2  _S836 = drawPair(init_random_state_0, 7U);
    uint _S837 = _S834.x;
    uint _S838 = searchCDF_0(make_uint2 (_S837, 0U), make_uint2 (0U, 1U), _S834.y, _S835.x);
    uint _S839 = searchCDF_0(make_uint2 (0U, _S838), _S833, _S837, _S835.y);
    float2  _S840 = make_float2 ((float)_S834.x, (float)_S834.y);
    float2  _S841 = (make_float2 (float(_S839), float(_S838)) + _S836) / _S840 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S842 = _S841.y;
    float _S843 = (F32_sin((_S842)));
    float _S844 = _S841.x;
    float3  _S845 = skyFrame_0(make_float3 (_S843 * (F32_cos((_S844))), (F32_cos((_S842))), _S843 * (F32_sin((_S844)))));
    float _S846 = environmentPdf_0(_S845);
    bool _S847 = !(_S846 > 0.0f);
    if(_S847)
    {
        float3  _S848 = make_float3 (0.0f);
        return SkySample_x24init_0(_S845, _S848, _S848, init_random_state_0);
    }
    BSDFMaterial _S849 = pathMaterial(surface_2->material, wavelength_3);
    BSDFMaterial _S850 = _S849;
    FixedArray<float3 , 6>  terms_2;
    FixedArray<float, 6>  pdfs_3;
    float3  _S851 = skyLobes_0(ray_0->unit_direction, _S845, surface_2, &_S850, eta_2, is_inside_3, facets_2, _S846, &terms_2, &pdfs_3);
    float3  _S852 = make_float3 (0.0f);
    bool _S853 = all_1(_S851 == _S852);
    if(_S853)
    {
        return SkySample_x24init_0(_S845, _S852, _S852, init_random_state_0);
    }
    bool _S854 = (fcptWorldReadsPath());
    float3  seen_0;
    if(_S854)
    {
        uint _S855 = context_2->depth + 1U;
        FixedArray<float3 , 6>  _S856 = terms_2;
        FixedArray<float, 6>  _S857 = pdfs_3;
        float3  _S858 = skyColor_0(_S845, &_S856, &_S857, _S855);
        seen_0 = _S858;
    }
    else
    {
        seen_0 = _S851;
    }
    float3  _S859 = skyRadiance_0(ray_0->origin, surface_2, is_inside_3, _S845, context_2, init_random_state_0);
    return SkySample_x24init_0(_S845, _S859, seen_0 * _S859, init_random_state_0);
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

static __device__ float3  hairLight_0(FKSurface * surface_3, float3  in_dir_5, TreeSample * light_1, bool competing_0)
{
    SampleBSDF _S860 = (fcptConnectHair((surface_3->hair), ((&surface_3->material)->albedo), ((&surface_3->material)->specular_tint), (in_dir_5), (light_1->dir)));
    float3  _S861 = _S860.throughput * make_float3 (_S860.pdf);
    float _S862 = light_1->density;
    float _S863 = 1.0f + _S860.pdf * _S860.pdf / (light_1->density * light_1->density);
    bool _S864;
    if(competing_0)
    {
        _S864 = _S862 > 0.0f;
    }
    else
    {
        _S864 = false;
    }
    float _S865 = _slang_select(_S864, _S863,1.0f);
    return _S861 / make_float3 (_S865) * light_1->radiance;
}

__device__ __noinline__ Random draw(uint address_2, uint variable_2)
{
    uint _S866 = noiseTexel_0(address_2, variable_2);
    bool _S867 = (variable_2 & 2147483648U) != 0U;
    bool _S868 = _S866 == 4294967295U;
    if(_S868)
    {
        uint _S869 = stream(address_2, variable_2 & 2147483647U);
        Random _S870 = pcg(_S869);
        if(_S867)
        {
            Random _S871 = pcg(_S870.state);
            return Random_x24init_0(address_2, _S871.value);
        }
        return Random_x24init_0(address_2, _S870.value);
    }
    uint _S872 = _slang_select(_S867, 16U,0U);
    float _S873 = noiseValue_0(_S866 >> _S872);
    return Random_x24init_0(address_2, _S873);
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_9, float3  radiance_1, float density_0, uint random_state_3)
{
    TreeSample _S874;
    (&_S874)->dir = dir_9;
    (&_S874)->radiance = radiance_1;
    (&_S874)->density = density_0;
    (&_S874)->random_state = random_state_3;
    return _S874;
}

__device__ uint pickChild(LightNode first_1, LightNode second_1, float3  p_13, float3  normal_4, float * pick_0, float * probability_3)
{
    float _S875 = importance(first_1, p_13, normal_4);
    float _S876 = importance(second_1, p_13, normal_4);
    float2  _S877 = make_float2 (_S875, _S876);
    bool _S878 = _S875 == 0.0f;
    bool _S879;
    if(_S878)
    {
        _S879 = _S876 == 0.0f;
    }
    else
    {
        _S879 = false;
    }
    if(_S879)
    {
        return 2U;
    }
    float _S880 = _S875 + _S876;
    bool _S881 = _S876 > 0.0f;
    if(_S881)
    {
        _S879 = (*pick_0 * _S880) >= _S875;
    }
    else
    {
        _S879 = false;
    }
    uint _S882 = uint(_S879);
    float _S883 = (F32_min(((*pick_0 * _S880 - float(_S882) * _S875) / _slang_vector_get_element(_S877, _S882)), (0.99999994039535522f)));
    *pick_0 = _S883;
    float _S884 = *probability_3 * (_slang_vector_get_element(_S877, _S882) / _S880);
    *probability_3 = _S884;
    return _S882;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_14, float u1_0, float u2_0)
{
    float3  _S885 = center_1 - p_14;
    float _S886 = radius_1 * radius_1 / dot_0(_S885, _S885);
    float _S887 = u1_0 * _S886 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S886), (0.0f)))))));
    float _S888 = 2.0f * u1_0;
    bool _S889 = _S886 >= 1.0f;
    float _S890 = _slang_select(_S889, _S888,_S887);
    float _S891 = (F32_sqrt(((F32_max((_S890 * (2.0f - _S890)), (0.0f))))));
    float _S892 = 6.28318548202514648f * u2_0;
    float3  _S893 = make_float3 (_S891 * (F32_cos((_S892))), 1.0f - _S890, _S891 * (F32_sin((_S892))));
    float3  _S894 = ((((_S885)) * make_float3(rnorm3df(((_S885)).x, ((_S885)).y, ((_S885)).z))));
    float3  _S895 = tangentToWorld(_S893, _S894);
    return _S895;
}

__device__ float3  pointLightRadiance(float3  color_3, float intensity_0, float radius_2)
{
    return color_3 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S896 = center_2 - ray_1->origin;
    float3  _S897 = ray_1->unit_direction;
    float _S898 = dot_0(_S896, ray_1->unit_direction);
    float3  _S899 = _S896 - make_float3 (_S898) * _S897;
    float _S900 = dot_0(_S899, _S899);
    float _S901 = radius_3 * radius_3;
    bool _S902 = _S900 > _S901;
    if(_S902)
    {
        return 4.294967296e+09f;
    }
    float _S903 = (F32_sqrt((_S901 - _S900)));
    float _S904 = _S898 - _S903;
    float _S905 = _S898 + _S903;
    bool _S906 = _S904 > 0.0000152587890625f;
    bool _S907;
    if(_S906)
    {
        _S907 = _S904 < max_len_0;
    }
    else
    {
        _S907 = false;
    }
    if(_S907)
    {
        return _S904;
    }
    bool _S908 = _S905 > 0.0000152587890625f;
    if(_S908)
    {
        _S907 = _S905 < max_len_0;
    }
    else
    {
        _S907 = false;
    }
    if(_S907)
    {
        return _S905;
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
    float _S909 = sign_0(dot_0(- dir_10, n_7));
    float3  _S910 = emissive_0 * make_float3 ((F32_max((_S909), (0.0f))));
    bool _S911 = ((true));
    float3  _S912 = _slang_select(_S911, emissive_0,_S910);
    return _S912;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_2, float3  geometry_n_1, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S913 = draw(init_random_state_1, 4U);
    float3  _S914 = make_float3 (0.0f);
    TreeSample _S915 = TreeSample_x24init_0(_S914, _S914, 0.0f, init_random_state_1);
    TreeSample sample_0 = _S915;
    float3  _S916 = _slang_select(sided_0, _S914,smooth_n_2);
    float3  _S917 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_2;
    float pick_1 = _S913.value;
    float probability_4 = 1.0f;
    uint n_8 = 0U;
    for(;;)
    {
        uint4  _S918 = (fcptLightNode((n_8)));
        if((_S918.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S919 = (fcptLightSecond((n_8)));
        uint _S920 = n_8 + 1U;
        LightNode _S921 = (fcptLightBounds((_S920)));
        LightNode _S922 = (fcptLightBounds((_S919)));
        uint _S923 = pickChild(_S921, _S922, origin_4, _S916, &pick_1, &probability_4);
        bool _S924 = _S923 > 1U;
        if(_S924)
        {
            return sample_0;
        }
        bool _S925 = _S923 == 1U;
        uint _S926 = _slang_select(_S925, _S919,_S920);
        n_8 = _S926;
    }
    bool _S927 = n_8 == 0U;
    bool _S928;
    if(_S927)
    {
        LightNode _S929 = (fcptLightBounds((0U)));
        float _S930 = importance(_S929, origin_4, _S916);
        _S928 = !(_S930 > 0.0f);
    }
    else
    {
        _S928 = false;
    }
    if(_S928)
    {
        return sample_0;
    }
    uint4  _S931 = (fcptLightNode((n_8)));
    bool _S932 = (fcptLampsUsed());
    if(_S932)
    {
        _S928 = (_S931.x) == 2U;
    }
    else
    {
        _S928 = false;
    }
    uint _S933 = _S931.w;
    bool _S934 = (fcptLampsUsed());
    uint _S935 = _slang_select(_S934, _S933,0U);
    float2  _S936 = make_float2 (0.0f);
    FKHit _S937 = Hit_x24init_0(_S936, 4294967295U, 0U, 0U, 0.0f);
    bool _S938;
    if(_S928)
    {
        _S938 = _S935 == 0U;
    }
    else
    {
        _S938 = false;
    }
    float3  start_4;
    float3  lift_n_0;
    float3  shadow_1;
    float3  emitter_point_0;
    FKHit emitter_0;
    if(_S938)
    {
        uint _S939 = _S931.y;
        FKLight _S940 = (fcptLight((_S939)));
        if(sided_0)
        {
            float _S941 = sign_0(dot_0(geometry_n_1, _S940.position - origin_4));
            float3  lift_n_1 = smooth_n_2 * make_float3 (_S941);
            float3  _S942 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            start_4 = _S942;
            lift_n_0 = lift_n_1;
        }
        else
        {
            start_4 = _S917;
            lift_n_0 = smooth_n_2;
        }
        bool _S943 = (_S940.variance) == 0.0f;
        if(_S943)
        {
            float3  _S944 = _S940.position - start_4;
            float3  _S945 = ((((_S944)) * make_float3(rnorm3df(((_S944)).x, ((_S944)).y, ((_S944)).z))));
            (&sample_0)->dir = _S945;
            float3  _S946 = _S940.color * make_float3 (_S940.intensity) / make_float3 (dot_0(_S944, _S944) * probability_4);
            (&sample_0)->radiance = _S946;
            shadow_1 = _S944;
            emitter_0 = _S937;
            emitter_point_0 = _S914;
        }
        else
        {
            float2  _S947 = drawPair(init_random_state_1, 5U);
            float3  _S948 = sampleSphere(_S940.position, _S940.variance, start_4, _S947.x, _S947.y);
            (&sample_0)->dir = _S948;
            float _S949 = sphereDensity(_S940.position, _S940.variance, start_4);
            float _S950 = probability_4 * _S949;
            (&sample_0)->density = _S950;
            float3  _S951 = pointLightRadiance(_S940.color, _S940.intensity, _S940.variance);
            float3  _S952 = _S951 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S952;
            FKRay _S953 = Ray_x24init_0(start_4, (&sample_0)->dir);
            float _S954 = raySphere_0(_S940.position, _S940.variance, &_S953, 4.294967296e+09f);
            float3  shadow_2 = (&sample_0)->dir * make_float3 (_S954);
            FKHit _S955 = Hit_x24init_0(_S936, _S939, 0U, 1U, 0.0f);
            float3  _S956 = start_4 + shadow_2;
            shadow_1 = shadow_2;
            emitter_0 = _S955;
            emitter_point_0 = _S956;
        }
    }
    else
    {
        bool _S957 = !_S928;
        uint triangle_index_3;
        if(_S957)
        {
            uint _S958 = (fcptTriangleOffset((_S931.y)));
            uint _S959 = _S958 + _S931.z;
            triangle_index_3 = _S959;
        }
        else
        {
            triangle_index_3 = 4294967295U;
        }
        bool _S960 = _S935 == 3U;
        if(_S960)
        {
            _S938 = sided_0;
        }
        else
        {
            _S938 = false;
        }
        if(_S938)
        {
            FKLight _S961 = (fcptLight((_S931.y)));
            float _S962 = sign_0(dot_0(geometry_n_1, _S961.position - origin_4));
            float3  lift_n_2 = smooth_n_2 * make_float3 (_S962);
            float3  _S963 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            start_4 = _S963;
            lift_n_0 = lift_n_2;
        }
        else
        {
            start_4 = _S917;
            lift_n_0 = smooth_n_2;
        }
        Matrix<float, 3, 3>  _S964 = lightShape_0(_S931, triangle_index_3, _S935, start_4);
        float2  _S965 = drawPair(init_random_state_1, 5U);
        float _S966 = (F32_sqrt((_S965.x)));
        float _S967 = _S965.y;
        float2  _S968 = make_float2 (_S966 * (1.0f - _S967), _S966 * _S967);
        bool _S969 = _S935 == 1U;
        float2  uv_1;
        if(_S969)
        {
            float2  _S970 = make_float2 (2.0f) * _S965 - make_float2 (1.0f);
            uv_1 = _S970;
        }
        else
        {
            bool _S971 = _S935 >= 2U;
            if(_S971)
            {
                float _S972 = 6.28318548202514648f * _S967;
                float2  _S973 = make_float2 (_S966) * make_float2 ((F32_cos((_S972))), (F32_sin((_S972))));
                uv_1 = _S973;
            }
            else
            {
                uv_1 = _S968;
            }
        }
        float _S974 = 1.0f - uv_1.x - uv_1.y;
        float _S975 = 1.0f - _S966;
        bool _S976 = _S935 == 0U;
        float _S977 = _slang_select(_S976, _S975,_S974);
        float3  _S978 = mul_0(make_float3 (_S977, uv_1.x, uv_1.y), _S964);
        float3  _S979 = cross_0(_S964.rows[int(1)] - _S964.rows[int(0)], _S964.rows[int(2)] - _S964.rows[int(0)]);
        if(_S928)
        {
            _S938 = !((dot_0(_S979, _S978 - origin_4)) > 0.0f);
        }
        else
        {
            _S938 = false;
        }
        if(_S938)
        {
            return sample_0;
        }
        if(sided_0)
        {
            float _S980 = sign_0(dot_0(geometry_n_1, _S978 - origin_4));
            float3  _S981 = smooth_n_2 * make_float3 (_S980);
            float3  _S982 = _slang_select(_S960, lift_n_0,_S981);
            float3  _S983 = origin_4 + make_float3 (geometry_offset_1) * _S982;
            start_4 = _S983;
            lift_n_0 = _S982;
        }
        else
        {
            bool _S984 = !((dot_0(smooth_n_2, _S978 - origin_4)) > 0.0f);
            if(_S984)
            {
                return sample_0;
            }
        }
        FKHit _S985 = Hit_x24init_0(uv_1, _S931.y, triangle_index_3, uint(_S928), 0.0f);
        float3  _S986 = _S978 - start_4;
        float3  _S987 = ((((_S986)) * make_float3(rnorm3df(((_S986)).x, ((_S986)).y, ((_S986)).z))));
        (&sample_0)->dir = _S987;
        float _S988 = probability_4;
        float _S989 = _slang_select(_S969, 8.0f,1.0f);
        bool _S990 = _S935 >= 2U;
        float _S991 = _slang_select(_S990, 6.28318548202514648f,_S989);
        float _S992 = solidAngle(_S988, _S979 * make_float3 (_S991), _S986);
        (&sample_0)->density = _S992;
        shadow_1 = _S986;
        emitter_0 = _S985;
        emitter_point_0 = _S978;
    }
    FKHit _S993 = emitter_0;
    float3  _S994 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, init_random_state_1, &_S993);
    bool _S995 = (emitter_0.instance_index) != 4294967295U;
    if(_S995)
    {
        bool _S996 = (fcptShadowFirst());
        bool _S997 = !_S996;
        if(_S997)
        {
            _S928 = true;
        }
        else
        {
            _S928 = !all_1(_S994 == _S914);
        }
    }
    else
    {
        _S928 = false;
    }
    if(_S928)
    {
        FKSurface _S998 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (init_random_state_1), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S998.random_state;
        float3  _S999 = emitted_0(_S998.material.emissive, (&sample_0)->dir, _S998.smooth_n);
        float3  _S1000 = _slang_select(_S998.skip, _S914,_S999);
        float3  _S1001 = _S1000 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S1001;
    }
    float3  _S1002 = (&sample_0)->radiance * _S994;
    bool _S1003 = all_1(_S994 == _S914);
    float3  _S1004 = _slang_select(_S1003, _S914,_S1002);
    (&sample_0)->radiance = _S1004;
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
    float _S1005 = 1.0f / (1.0f + b_2 / a_6 * (b_2 / a_6));
    bool _S1006 = b_2 > 0.0f;
    float _S1007 = _slang_select(_S1006, _S1005,1.0f);
    return _S1007;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_1, float3  light_point_1)
{
    bool _S1008 = vertex_0->none;
    if(_S1008)
    {
        return 1.0f;
    }
    uint _S1009 = (fcptLightSlot((*hit_1)));
    float _S1010 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S1009, light_point_1);
    float _S1011 = powerHeuristic(vertex_0->pdf, _S1010);
    return _S1011;
}

struct Vertex
{
    bool rough;
    uint lobe;
    float pdf;
    float cos;
    bool inside;
};

__device__ float3  pathColor(float3  f_4, float3  weight_0, float wavelength_4)
{
    bool _S1012 = wavelength_4 > 0.0f;
    if(_S1012)
    {
        float _S1013 = upsample(f_4, wavelength_4);
        return weight_0 * make_float3 (_S1013);
    }
    return f_4;
}

static __device__ uint extractBits_0(uint e_1, uint offset_0, uint count_1)
{
    return (e_1 >> offset_0) & ((1U << count_1) - 1U);
}

__device__ float3  safeDivide(float3  a_7, float3  b_3)
{
    float3  _S1014 = a_7 / b_3;
    float3  _S1015 = make_float3 (0.0f);
    bool3  _S1016 = b_3 == _S1015;
    float3  _S1017 = _slang_select(_S1016, _S1015,_S1014);
    return _S1017;
}

static __device__ uint insertBits_0(uint e_2, uint newbits_0, uint offset_1, uint count_2)
{
    uint _S1018 = (1U << count_2) - 1U;
    return (e_2 & (~(_S1018 << offset_1))) | ((newbits_0 & _S1018) << offset_1);
}

__device__ Reservoir withEnd(Reservoir r_3, uint end_type_0, uint end_0, float3  f_5)
{
    Reservoir candidate_0 = r_3;
    uint _S1019 = insertBits_0(r_3.path, end_0, 0U, 5U);
    uint _S1020 = insertBits_0(_S1019, end_type_0, 12U, 3U);
    (&candidate_0)->path = _S1020;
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
    float _S1021 = rgb_to_greyscale(abs_0(f_6));
    return _S1021;
}

__device__ void offer(Selection * sel_2, Reservoir candidate_1, float3  weight_1)
{
    float _S1022 = resamplingTarget(weight_1);
    bool _S1023 = _S1022 > 0.0f;
    bool _S1024;
    if(_S1023)
    {
        _S1024 = _S1022 < 3.00000000549775576e+38f;
    }
    else
    {
        _S1024 = false;
    }
    bool _S1025 = !_S1024;
    if(_S1025)
    {
        return;
    }
    bool _S1026 = sel_2->sums;
    if(_S1026)
    {
        float3  _S1027 = sel_2->color + weight_1;
        sel_2->color = _S1027;
        return;
    }
    float _S1028 = sel_2->w_sum + _S1022;
    sel_2->w_sum = _S1028;
    float3  _S1029 = sel_2->color + weight_1;
    sel_2->color = _S1029;
    Random _S1030 = pcg(sel_2->random_state);
    sel_2->random_state = _S1030.state;
    bool _S1031 = (_S1030.value * sel_2->w_sum) <= _S1022;
    if(_S1031)
    {
        sel_2->r = candidate_1;
    }
    return;
}

static __device__ Shift escape_0(Reservoir * r_4, bool replay_1, uint stop_0, uint rc_0, uint end_1, uint end_type_1, float scale_3, uint strata_0, Reservoir * chain_0, float3  chain_throughput_0, uint b_4, FKRay * ray_2, float3  throughput_0, float density_1, Vertex * prev_0, NEEVertex * nee_vertex_0, float sky_pdf_0, float3  spectral_weight_0, float wavelength_5, Selection * sel_3)
{
    Shift _S1032 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
    bool _S1033 = !nee_vertex_0->none;
    float _S1034 = _slang_select(_S1033, sky_pdf_0,0.0f);
    float3  _S1035 = ray_2->unit_direction;
    float _S1036 = escapeWeight_0(_S1034, ray_2->unit_direction);
    uint _S1037 = prev_0->lobe;
    bool _S1038 = (fcptFlagsEscapes());
    float3  _S1039 = environment_0(_S1035, b_4, (prev_0->lobe) | _slang_select(_S1038, 8U,0U));
    float3  _S1040 = pathColor(throughput_0 * _S1039, spectral_weight_0, wavelength_5);
    if(replay_1)
    {
        bool _S1041 = b_4 == stop_0;
        bool _S1042;
        if(_S1041)
        {
            _S1042 = rc_0 == 3U;
        }
        else
        {
            _S1042 = false;
        }
        if(_S1042)
        {
            return Shift_x24init_0(_S1040 * make_float3 (_S1036) / make_float3 (r_4->jac), density_1 / r_4->jac);
        }
        bool _S1043 = rc_0 == 0U;
        if(_S1043)
        {
            _S1042 = end_type_1 == 3U;
        }
        else
        {
            _S1042 = false;
        }
        if(_S1042)
        {
            _S1042 = b_4 == end_1;
        }
        else
        {
            _S1042 = false;
        }
        if(_S1042)
        {
            _S1042 = !prev_0->rough;
        }
        else
        {
            _S1042 = false;
        }
        if(_S1042)
        {
            return Shift_x24init_0(_S1040 * make_float3 (_S1036), 1.0f);
        }
        return _S1032;
    }
    Reservoir candidate_2 = *chain_0;
    uint _S1044 = chain_0->path;
    uint _S1045 = extractBits_0(chain_0->path, 10U, 2U);
    bool _S1046 = _S1045 == 1U;
    if(_S1046)
    {
        uint _S1047 = extractBits_0(_S1044, 5U, 5U);
        bool _S1048 = _S1047 == b_4;
        float _S1049 = _slang_select(_S1048, 1.0f,_S1036);
        float3  _S1050 = safeDivide(_S1040 * make_float3 (_S1049), chain_throughput_0);
        (&candidate_2)->radiance = _S1050;
    }
    else
    {
        bool _S1051 = prev_0->rough;
        if(_S1051)
        {
            uint _S1052 = insertBits_0(strata_0, b_4 + 1U, 5U, 5U);
            uint _S1053 = insertBits_0(_S1052, 3U, 10U, 2U);
            uint _S1054 = insertBits_0(_S1053, _S1037, 15U, 3U);
            bool _S1055 = prev_0->inside;
            uint _S1056 = _slang_select(_S1055, 1U,0U);
            uint _S1057 = insertBits_0(_S1054, _S1056, 22U, 1U);
            (&candidate_2)->path = _S1057;
            (&candidate_2)->jac = prev_0->pdf;
            (&candidate_2)->dir = _S1035;
        }
    }
    float3  _S1058 = _S1040 * make_float3 (_S1036);
    Reservoir _S1059 = withEnd(candidate_2, 3U, b_4, _S1058);
    offer(sel_3, _S1059, _S1058 * make_float3 (scale_3) / make_float3 (density_1));
    return _S1032;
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
    float3  _S1060 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_3)->f = _S1060;
    float _S1061 = r_5.jac * shifted_0.jac;
    (&candidate_3)->jac = _S1061;
    offer(sel_4, candidate_3, make_float3 (mis_0) * shifted_0.f * make_float3 (r_5.w));
    return;
}

__device__ Reservoir finalize(Selection sel_5, float c_2)
{
    Reservoir r_6 = sel_5.r;
    float _S1062 = resamplingTarget((&r_6)->f);
    float _S1063 = sel_5.w_sum / _S1062;
    bool _S1064 = _S1062 > 0.0f;
    float _S1065 = _slang_select(_S1064, _S1063,0.0f);
    (&r_6)->w = _S1065;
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
    uint2  _S1066 = uint2 {global_invocation_id_0.x, global_invocation_id_0.y};
    int2  _S1067 = make_int2 ((int)_S1066.x, (int)_S1066.y);
    float3  _S1068 = make_float3 (0.0f);
    float2  _S1069 = make_float2 (0.0f);
    FKHit _S1070 = Hit_x24init_0(_S1069, 0U, 0U, 0U, 0.0f);
    Domain _S1071 = Domain_x24init_0(_S1068, _S1068, &_S1070, 0.0f, 0.0f, _S1069);
    Domain dom_5 = _S1071;
    bool _S1072 = (fcptCurrentDomain((_S1067), (&dom_5)));
    bool _S1073 = !_S1072;
    if(_S1073)
    {
        Reservoir _S1074 = (Reservoir{});
        fcptStoreReservoirPrevious((_S1067), (_S1074), ((&dom_5)->hit));
        return;
    }
    Reservoir _S1075 = (fcptLoadReservoirTemporal((_S1067)));
    FixedArray<int2 , 3>  partners_0;
    uint t_7 = 0U;
    uint domains_0 = 0U;
    float count_3 = 0.0f;
    float c_sum_0 = _S1075.c;
    for(;;)
    {
        uint _S1076 = (fcptRestirNeighbours());
        if(t_7 < _S1076)
        {
        }
        else
        {
            break;
        }
        int2  _S1077 = partner_0(_S1067, t_7);
        partners_0[t_7] = _S1077;
        Domain neighbor_0 = _S1071;
        bool _S1078 = (fcptCurrentDomain((_S1077), (&neighbor_0)));
        if(_S1078)
        {
            uint domains_1 = domains_0 | (1U << t_7);
            float count_4 = count_3 + 1.0f;
            uint4  _S1079 = (fcptReservoirTemporal((_S1077), (0U)));
            float c_sum_1 = c_sum_0 + (U32_asfloat((_S1079.w)));
            domains_0 = domains_1;
            count_3 = count_4;
            c_sum_0 = c_sum_1;
        }
        uint t_8 = t_7 + 1U;
        t_7 = t_8;
    }
    float _S1080 = _S1075.c / (F32_max((count_3), (1.0f)));
    float _S1081 = resamplingTarget(_S1075.f);
    bool _S1082 = count_3 == 0.0f;
    float _S1083 = _slang_select(_S1082, 1.0f,0.0f);
    Selection _S1084 = (Selection{});
    Selection sel_6 = _S1084;
    uint _S1085 = (fcptFrame());
    uint _S1086 = hash(_S1085);
    uint _S1087 = global_invocation_id_0.x;
    uint2  _S1088 = (fcptRenderSize());
    uint _S1089 = stream(_S1086, _S1087 + _S1088.x * global_invocation_id_0.y);
    uint _S1090 = stream(_S1089, 195U);
    (&sel_6)->random_state = _S1090;
    t_7 = 0U;
    float canonical_mis_0 = _S1083;
    for(;;)
    {
        uint _S1091 = (fcptRestirNeighbours());
        if(t_7 < _S1091)
        {
        }
        else
        {
            break;
        }
        int2  _S1092 = partners_0[t_7];
        bool _S1093 = ((domains_0 >> t_7) & 1U) != 0U;
        if(_S1093)
        {
            Reservoir _S1094 = (fcptLoadReservoirTemporal((_S1092)));
            uint4  _S1095 = (fcptShiftData((_S1092), (t_7)));
            float4  _S1096 = asfloat_0(_S1095);
            uint4  _S1097 = (fcptShiftData((_S1067), (t_7)));
            float4  _S1098 = asfloat_0(_S1097);
            float _S1099 = (_S1094.c + _S1080) / c_sum_0;
            bool _S1100 = _S1081 > 0.0f;
            float canonical_mis_1;
            if(_S1100)
            {
                float _S1101 = _S1099 * _S1080 * _S1081;
                float _S1102 = _S1080 * _S1081;
                float _S1103 = resamplingTarget(float3 {_S1098.x, _S1098.y, _S1098.z});
                float canonical_mis_2 = canonical_mis_0 + _S1101 / (_S1102 + _S1094.c * _S1103);
                canonical_mis_1 = canonical_mis_2;
            }
            else
            {
                canonical_mis_1 = canonical_mis_0;
            }
            float _S1104 = resamplingTarget(_S1094.f);
            float3  _S1105 = float3 {_S1096.x, _S1096.y, _S1096.z};
            Shift _S1106 = Shift_x24init_0(_S1105, _S1096.w);
            float _S1107 = _S1099 * _S1094.c * _S1104;
            float _S1108 = _S1094.c * _S1104;
            float _S1109 = resamplingTarget(_S1105);
            offerShifted(&sel_6, _S1094, _S1106, _S1107 / (_S1108 + _S1080 * _S1109));
            canonical_mis_0 = canonical_mis_1;
        }
        uint t_9 = t_7 + 1U;
        t_7 = t_9;
    }
    offerShifted(&sel_6, _S1075, Shift_x24init_0(_S1075.f, 1.0f), canonical_mis_0);
    Reservoir _S1110 = finalize(sel_6, c_sum_0);
    fcptStoreReservoirPrevious((_S1067), (_S1110), ((&dom_5)->hit));
    fcptStorePreviousLayer((_S1067), (5U), (make_uint4 (asuint_0((&(&dom_5)->hit)->uv).x, asuint_0((&(&dom_5)->hit)->uv).y, 0U, 0U)));
    fcptAddColor((_S1067), (make_float4 ((&sel_6)->color.x, (&sel_6)->color.y, (&sel_6)->color.z, 0.0f)));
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
    uint _S1111 = queuedShift_0(workgroup_id_1, local_invocation_index_1);
    bool _S1112 = _S1111 != 4294967295U;
    if(_S1112)
    {
        uint2  _S1113 = make_uint2 (_S1111, _S1111 >> 14U) & make_uint2 (16383U);
        int2  _S1114 = make_int2 ((int)_S1113.x, (int)_S1113.y);
        ShiftJob _S1115 = (ShiftJob{});
        ShiftJob shift_job_0 = _S1115;
        Shift _S1116 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
        uint _S1117 = _S1111 >> 28U;
        bool _S1118 = spatialJob_0(_S1114, _S1117, &shift_job_0, true);
        Shift shifted_1;
        if(_S1118)
        {
            Domain _S1119 = (&shift_job_0)->dom;
            Reservoir _S1120 = (&shift_job_0)->r;
            Shift _S1121 = passShift_0(&_S1119, &_S1120);
            shifted_1 = _S1121;
        }
        else
        {
            shifted_1 = _S1116;
        }
        fcptStoreShiftData((_S1114), (_S1117), (make_uint4 (asuint_1(shifted_1.f).x, asuint_1(shifted_1.f).y, asuint_1(shifted_1.f).z, (F32_asuint((shifted_1.jac))))));
    }
    return;
}

static __device__ void restir_temporal_shift_0(uint3  workgroup_id_2, uint local_invocation_index_2)
{
    uint _S1122 = queuedShift_0(workgroup_id_2, local_invocation_index_2);
    bool _S1123 = _S1122 != 4294967295U;
    if(_S1123)
    {
        uint2  _S1124 = make_uint2 (_S1122, _S1122 >> 14U) & make_uint2 (16383U);
        int2  _S1125 = make_int2 ((int)_S1124.x, (int)_S1124.y);
        int2  _S1126 = storedNeighbor_0(_S1125);
        uint _S1127 = _S1122 >> 28U;
        Shift _S1128 = temporalShiftAt_0(_S1125, _S1126, _S1127);
        fcptStoreTemporalShift((_S1125), (_S1127), (make_uint4 (asuint_1(_S1128.f).x, asuint_1(_S1128.f).y, asuint_1(_S1128.f).z, (F32_asuint((_S1128.jac))))));
    }
    return;
}

static __device__ float interpolate_0(float a_8, float b_5, float t_10)
{
    return a_8 + (b_5 - a_8) * t_10;
}

static __device__ void restir_temporal_0(uint3  global_invocation_id_1)
{
    uint2  _S1129 = uint2 {global_invocation_id_1.x, global_invocation_id_1.y};
    int2  _S1130 = make_int2 ((int)_S1129.x, (int)_S1129.y);
    float3  _S1131 = make_float3 (0.0f);
    float2  _S1132 = make_float2 (0.0f);
    FKHit _S1133 = Hit_x24init_0(_S1132, 0U, 0U, 0U, 0.0f);
    Domain _S1134 = Domain_x24init_0(_S1131, _S1131, &_S1133, 0.0f, 0.0f, _S1132);
    Domain dom_6 = _S1134;
    bool _S1135 = (fcptCurrentDomain((_S1130), (&dom_6)));
    bool _S1136 = !_S1135;
    if(_S1136)
    {
        Reservoir _S1137 = (Reservoir{});
        fcptStoreReservoirTemporal((_S1130), (_S1137), ((&dom_6)->hit));
        return;
    }
    Reservoir _S1138 = (fcptLoadReservoirInitial((_S1130)));
    bool _S1139 = (fcptTemporalQueued());
    bool _S1140 = (fcptSceneUnchanged());
    bool _S1141;
    if(_S1140)
    {
        _S1141 = true;
    }
    else
    {
        _S1141 = !_S1139;
    }
    int2  _S1142;
    if(_S1141)
    {
        int2  _S1143 = sampleNeighbor_0(_S1130, _S1138.seed);
        _S1142 = _S1143;
    }
    else
    {
        int2  _S1144 = storedNeighbor_0(_S1130);
        _S1142 = _S1144;
    }
    bool _S1145 = (_S1142.x) >= int(0);
    Reservoir r_7;
    if(_S1145)
    {
        Reservoir _S1146 = (fcptLoadReservoirPrevious((_S1142)));
        float _S1147 = (F32_min((_S1146.c), (20.0f)));
        uint _S1148 = (fcptRestirDecorrelation());
        bool _S1149 = _S1148 == 1U;
        float c_t_0;
        if(_S1149)
        {
            uint4  _S1150 = (fcptDuplication((_S1142)));
            float _S1151 = (U32_asfloat((_S1150.x)));
            float _S1152 = interpolate_0(20.0f, 1.0f, (F32_pow((_S1151), (0.10000000149011612f))));
            float _S1153 = (F32_min((_S1146.c), (_S1152)));
            c_t_0 = _S1153;
        }
        else
        {
            c_t_0 = _S1147;
        }
        bool _S1154 = (fcptSceneUnchanged());
        float4  _S1155 = make_float4 (_S1146.f.x, _S1146.f.y, _S1146.f.z, 1.0f);
        bool _S1156 = !_S1154;
        if(_S1156)
        {
            _S1141 = _S1139;
        }
        else
        {
            _S1141 = false;
        }
        float4  to_current_0;
        if(_S1141)
        {
            uint4  _S1157 = (fcptTemporalShift((_S1130), (0U)));
            float4  _S1158 = asfloat_0(_S1157);
            to_current_0 = _S1158;
        }
        else
        {
            if(_S1156)
            {
                _S1141 = !_S1139;
            }
            else
            {
                _S1141 = false;
            }
            if(_S1141)
            {
                Shift _S1159 = temporalShiftAt_0(_S1130, _S1142, 0U);
                float4  _S1160 = make_float4 (_S1159.f.x, _S1159.f.y, _S1159.f.z, _S1159.jac);
                to_current_0 = _S1160;
            }
            else
            {
                to_current_0 = _S1155;
            }
        }
        Domain own_1 = _S1134;
        if(_S1154)
        {
            _S1141 = true;
        }
        else
        {
            bool _S1161 = (fcptPreviousScenes());
            bool _S1162 = !_S1161;
            if(_S1162)
            {
                _S1141 = (_S1138.w) > 0.0f;
            }
            else
            {
                _S1141 = false;
            }
            if(_S1141)
            {
                bool _S1163 = (fcptStoredDomainInitial((_S1130), (_S1138.seed), (&own_1)));
                _S1141 = _S1163;
            }
            else
            {
                _S1141 = false;
            }
            if(_S1141)
            {
                Domain _S1164 = (fcptPreviousDomain((_S1142), (_S1138.seed)));
                Domain _S1165 = _S1164;
                Domain _S1166 = own_1;
                bool _S1167 = sameDomain_0(&_S1165, &_S1166);
                _S1141 = _S1167;
            }
            else
            {
                _S1141 = false;
            }
        }
        float4  _S1168 = make_float4 (_S1138.f.x, _S1138.f.y, _S1138.f.z, 1.0f);
        bool _S1169 = !_S1141;
        if(_S1169)
        {
            _S1141 = _S1139;
        }
        else
        {
            _S1141 = false;
        }
        float4  to_previous_0;
        if(_S1141)
        {
            uint4  _S1170 = (fcptTemporalShift((_S1130), (1U)));
            float4  _S1171 = asfloat_0(_S1170);
            to_previous_0 = _S1171;
        }
        else
        {
            if(_S1169)
            {
                _S1141 = !_S1139;
            }
            else
            {
                _S1141 = false;
            }
            if(_S1141)
            {
                Shift _S1172 = temporalShiftAt_0(_S1130, _S1142, 1U);
                float4  _S1173 = make_float4 (_S1172.f.x, _S1172.f.y, _S1172.f.z, _S1172.jac);
                to_previous_0 = _S1173;
            }
            else
            {
                to_previous_0 = _S1168;
            }
        }
        float _S1174 = resamplingTarget(_S1138.f);
        float _S1175 = resamplingTarget(_S1146.f);
        Selection _S1176 = (Selection{});
        Selection sel_7 = _S1176;
        uint _S1177 = (fcptFrame());
        uint _S1178 = hash(_S1177);
        uint _S1179 = global_invocation_id_1.x;
        uint2  _S1180 = (fcptRenderSize());
        uint _S1181 = stream(_S1178, _S1179 + _S1180.x * global_invocation_id_1.y);
        uint _S1182 = stream(_S1181, 194U);
        (&sel_7)->random_state = _S1182;
        float _S1183 = _S1138.c * _S1174;
        float4  _S1184 = to_previous_0;
        float _S1185 = resamplingTarget(float3 {_S1184.x, _S1184.y, _S1184.z});
        float _S1186 = _S1183 / (_S1183 + c_t_0 * _S1185);
        float _S1187 = c_t_0 * _S1175;
        float4  _S1188 = to_current_0;
        float3  _S1189 = float3 {_S1188.x, _S1188.y, _S1188.z};
        float _S1190 = resamplingTarget(_S1189);
        float _S1191 = _S1187 / (_S1187 + _S1138.c * _S1190);
        float2  _S1192 = make_float2 (_S1186, _S1191);
        offerShifted(&sel_7, _S1138, Shift_x24init_0(_S1138.f, 1.0f), _S1186);
        offerShifted(&sel_7, _S1146, Shift_x24init_0(_S1189, to_current_0.w), _S1191);
        Reservoir _S1193 = finalize(sel_7, _S1138.c + c_t_0);
        r_7 = _S1193;
    }
    else
    {
        r_7 = _S1138;
    }
    fcptStoreReservoirTemporal((_S1130), (r_7), ((&dom_6)->hit));
    return;
}

__device__ uint noiseOrigin(uint2  p_15, uint k_1)
{
    uint _S1194 = ((p_15.x) >> 11U) | (((p_15.y) >> 11U) << 4U);
    uint _S1195 = 8192U + (k_1 >> 10U) + (_S1194 << 20U);
    uint _S1196 = (fkBlueNoiseSize());
    uint2  _S1197 = noiseOffset(_S1195, _S1196);
    uint2  _S1198 = (p_15 + _S1197) & make_uint2 (2047U);
    return ((_S1198.x) | ((_S1198.y) << 11U)) | ((k_1 & 1023U) << 22U);
}

__device__ uint wavelengthStratum(uint pixel_0, uint n_9)
{
    uint _S1199 = stream(pixel_0, 512U);
    return (_S1199 + n_9 * 2654435769U) >> 25U;
}

static __device__ void restir_initial_0(uint3  global_invocation_id_2)
{
    uint2  _S1200 = uint2 {global_invocation_id_2.x, global_invocation_id_2.y};
    int2  _S1201 = make_int2 ((int)_S1200.x, (int)_S1200.y);
    float3  _S1202 = make_float3 (0.0f);
    float2  _S1203 = make_float2 (0.0f);
    FKHit _S1204 = Hit_x24init_0(_S1203, 0U, 0U, 0U, 0.0f);
    Domain _S1205 = Domain_x24init_0(_S1202, _S1202, &_S1204, 0.0f, 0.0f, _S1203);
    Domain dom_7 = _S1205;
    bool _S1206 = (fcptCurrentDomain((_S1201), (&dom_7)));
    bool _S1207 = !_S1206;
    if(_S1207)
    {
        Reservoir _S1208 = (Reservoir{});
        fcptStoreReservoirInitial((_S1201), (_S1208), ((&dom_7)->hit));
        return;
    }
    uint _S1209 = global_invocation_id_2.x;
    uint2  _S1210 = (fcptRenderSize());
    uint _S1211 = _S1209 + _S1210.x * global_invocation_id_2.y;
    uint _S1212 = (fcptFrame());
    uint _S1213 = hash(_S1212);
    uint _S1214 = stream(_S1213, _S1211);
    Selection _S1215 = (Selection{});
    Selection initial_0 = _S1215;
    uint _S1216 = stream(_S1214, 193U);
    (&initial_0)->random_state = _S1216;
    bool _S1217 = (fcptRestirUsed());
    bool _S1218 = !_S1217;
    (&initial_0)->sums = _S1218;
    uint _S1219 = stream(_S1214, 0U);
    (&(&initial_0)->r)->seed = _S1219;
    FKHit _S1220 = (&dom_7)->hit;
    uint _S1221 = (fcptSamples());
    float _S1222 = 1.0f / float(_S1221);
    FKHit hit_2 = _S1220;
    uint i_20 = 0U;
    float3  seen_1 = _S1202;
    for(;;)
    {
        uint _S1223 = (fcptSamples());
        if(i_20 < _S1223)
        {
        }
        else
        {
            break;
        }
        Reservoir _S1224 = (Reservoir{});
        Reservoir r_8 = _S1224;
        uint _S1225 = (fcptFrame());
        uint _S1226 = (fcptSamples());
        uint _S1227 = _S1225 * _S1226 + i_20;
        uint _S1228 = noiseOrigin(_S1200, _S1227);
        (&r_8)->seed = _S1228;
        uint _S1229 = insertBits_0(0U, 1U, 24U, 1U);
        uint _S1230 = wavelengthStratum(_S1211, _S1227);
        uint _S1231 = insertBits_0(_S1229, _S1230, 25U, 7U);
        (&r_8)->path = _S1231;
        Domain path_0 = dom_7;
        bool _S1232 = seedDomain_0(_S1201, (&r_8)->seed, &path_0);
        bool _S1233 = !_S1232;
        if(_S1233)
        {
            float3  _S1234 = (fcptMissed((_S1201), (path_0), (_S1222)));
            float3  seen_2 = seen_1 + _S1234;
            seen_1 = seen_2;
            uint i_21 = i_20 + 1U;
            i_20 = i_21;
            continue;
        }
        Domain _S1235 = path_0;
        Reservoir _S1236 = r_8;
        Shift _S1237 = passWalk_0(&_S1235, &_S1236, false, _S1222, &initial_0);
        bool _S1238 = ((&(&initial_0)->r)->seed) == ((&r_8)->seed);
        FKHit hit_3;
        if(_S1238)
        {
            FKHit _S1239 = (&path_0)->hit;
            hit_3 = _S1239;
        }
        else
        {
            hit_3 = hit_2;
        }
        hit_2 = hit_3;
        uint i_21 = i_20 + 1U;
        i_20 = i_21;
    }
    uint _S1240 = (fcptSamples());
    float3  seen_3 = seen_1 + (&initial_0)->glow / make_float3 (float(_S1240));
    float3  _S1241 = seen_3 + (&initial_0)->color;
    bool _S1242 = (&initial_0)->sums;
    float3  _S1243 = _slang_select(_S1242, _S1241,seen_3);
    fcptAddColor((_S1201), (make_float4 (_S1243.x, _S1243.y, _S1243.z, 1.0f)));
    Reservoir _S1244 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S1201), (_S1244), (hit_2));
    return;
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_2, float3  origin_5, float3  smooth_n_3, float3  start_5)
{
    NEEVertex _S1245;
    (&_S1245)->none = none_0;
    (&_S1245)->pdf = pdf_2;
    (&_S1245)->origin = origin_5;
    (&_S1245)->smooth_n = smooth_n_3;
    (&_S1245)->start = start_5;
    return _S1245;
}

static __device__ Vertex Vertex_x24init_0(bool rough_0, uint lobe_1, float pdf_3, float cos_0, bool inside_0)
{
    Vertex _S1246;
    (&_S1246)->rough = rough_0;
    (&_S1246)->lobe = lobe_1;
    (&_S1246)->pdf = pdf_3;
    (&_S1246)->cos = cos_0;
    (&_S1246)->inside = inside_0;
    return _S1246;
}

__device__ uint noiseAddress(uint origin_6, uint bounce_0)
{
    uint2  _S1247 = make_uint2 (origin_6 & 2047U, (origin_6 >> 11U) & 2047U);
    uint _S1248 = 64U + bounce_0 * 17U;
    uint _S1249 = (fkBlueNoiseSize());
    uint2  _S1250 = noiseOffset(_S1248, _S1249);
    uint2  _S1251 = (_S1247 + _S1250) & make_uint2 (2047U);
    return ((_S1251.x) | ((_S1251.y) << 11U)) | ((origin_6 >> 22U) << 22U);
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
    float3  _S1252 = exp_0(- scatter_0 * make_float3 (distance_2));
    float3  _S1253 = make_float3 (3.0f) * exp_0(- extinction_0 * make_float3 (distance_2));
    float3  _S1254 = _S1253 / make_float3 (_S1252.x + _S1252.y + _S1252.z);
    float3  _S1255 = scatter_0 * _S1253 / make_float3 (dot_0(scatter_0, _S1252));
    float3  _S1256 = _slang_select(scatters_0, _S1255,_S1254);
    return _S1256;
}

static __device__ uint arrivalLobe_0(uint b_6, uint prev_lobe_0)
{
    bool _S1257 = b_6 > 0U;
    uint _S1258 = _slang_select(_S1257, prev_lobe_0,3U);
    return _S1258;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_1, uint depth_2, uint lobe_2, bool surface_4, float length_2, float width_1, FKHit * own_2, bool fiber_0)
{
    ShadowContext _S1259;
    (&_S1259)->extinction_behind = extinction_behind_0;
    (&_S1259)->extinction_front = extinction_front_0;
    (&_S1259)->fillings = fillings_0;
    (&_S1259)->side = side_1;
    (&_S1259)->depth = depth_2;
    (&_S1259)->lobe = lobe_2;
    (&_S1259)->surface = surface_4;
    (&_S1259)->length = length_2;
    (&_S1259)->width = width_1;
    (&_S1259)->own = *own_2;
    (&_S1259)->fiber = fiber_0;
    return _S1259;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1260 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1260)
    {
        return 0.07957746833562851f;
    }
    float _S1261 = g_0 * g_0;
    float _S1262 = 1.0f + _S1261 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1261) * 0.25f * 0.31830987334251404f / (_S1262 * (F32_sqrt((_S1262))));
}

__device__ float survivalProbability(float3  throughput_1, float density_2)
{
    return (F32_min(((F32_max(((F32_max((throughput_1.x), ((F32_max((throughput_1.y), (throughput_1.z)))))) / density_2), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_4)
{
    float2  _S1263 = drawPair(random_state_4, 11U);
    float _S1264 = 1.0f - 2.0f * _S1263.x;
    float _S1265 = (F32_sqrt(((F32_max((1.0f - _S1264 * _S1264), (0.0f))))));
    float _S1266 = 6.28318548202514648f * _S1263.y;
    return make_float3 (_S1265 * (F32_cos((_S1266))), _S1265 * (F32_sin((_S1266))), _S1264);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_11, uint random_state_5, float * pdf_4)
{
    bool _S1267 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1267)
    {
        *pdf_4 = 0.07957746833562851f;
        float3  _S1268 = isotropic_0(random_state_5);
        return _S1268;
    }
    float2  _S1269 = drawPair(random_state_5, 11U);
    float _S1270 = g_1 * g_1;
    float _S1271 = 2.0f * g_1;
    float _S1272 = (1.0f - _S1270) / (1.0f - g_1 + _S1271 * _S1269.x);
    float _S1273 = clamp_0((1.0f + _S1270 - _S1272 * _S1272) / _S1271, -1.0f, 1.0f);
    float _S1274 = (F32_sqrt(((F32_max((1.0f - _S1273 * _S1273), (0.0f))))));
    float _S1275 = 6.28318548202514648f * _S1269.y;
    float _S1276 = phaseHG_0(g_1, _S1273);
    *pdf_4 = _S1276;
    float3  _S1277 = tangentToWorld(make_float3 (_S1274 * (F32_cos((_S1275))), _S1273, _S1274 * (F32_sin((_S1275)))), dir_11);
    float3  _S1278 = ((((_S1277)) * make_float3(rnorm3df(((_S1277)).x, ((_S1277)).y, ((_S1277)).z))));
    return _S1278;
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_1, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_1, float velvet_0, float3  toon_2, float dispersion_0, float coat_3, float coat_roughness_0, float coat_ior_0, float3  coat_tint_0, float3  coat_normal_0)
{
    BSDFMaterial _S1279;
    (&_S1279)->albedo = albedo_1;
    (&_S1279)->emissive = emissive_1;
    (&_S1279)->roughness = roughness_0;
    (&_S1279)->metallic = metallic_0;
    (&_S1279)->transmission = transmission_0;
    (&_S1279)->ior = ior_1;
    (&_S1279)->absorption = absorption_0;
    (&_S1279)->specular_tint = specular_tint_0;
    (&_S1279)->specular_level = specular_level_0;
    (&_S1279)->translucent = translucent_0;
    (&_S1279)->sheen = sheen_2;
    (&_S1279)->sheen_roughness = sheen_roughness_0;
    (&_S1279)->anisotropy = anisotropy_0;
    (&_S1279)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1279)->tangent = tangent_1;
    (&_S1279)->velvet = velvet_0;
    (&_S1279)->toon = toon_2;
    (&_S1279)->dispersion = dispersion_0;
    (&_S1279)->coat = coat_3;
    (&_S1279)->coat_roughness = coat_roughness_0;
    (&_S1279)->coat_ior = coat_ior_0;
    (&_S1279)->coat_tint = coat_tint_0;
    (&_S1279)->coat_normal = coat_normal_0;
    return _S1279;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1280;
    (&_S1280)->scatter = scatter_1;
    (&_S1280)->extinction = extinction_1;
    (&_S1280)->g = g_2;
    return _S1280;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_4, float3  geometry_n_2, float geometry_offset_2, BSDFMaterial * material_15, bool skip_0, uint random_state_6, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0, uint closure_offset_0, uint closure_count_0)
{
    FKSurface _S1281;
    (&_S1281)->smooth_n = smooth_n_4;
    (&_S1281)->geometry_n = geometry_n_2;
    (&_S1281)->geometry_offset = geometry_offset_2;
    (&_S1281)->material = *material_15;
    (&_S1281)->skip = skip_0;
    (&_S1281)->random_state = random_state_6;
    (&_S1281)->coverage = coverage_0;
    (&_S1281)->encloses = encloses_0;
    (&_S1281)->volume = *volume_0;
    (&_S1281)->fills = fills_0;
    (&_S1281)->hair = hair_0;
    (&_S1281)->closure_offset = closure_offset_0;
    (&_S1281)->closure_count = closure_count_0;
    return _S1281;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_5, float u_1)
{
    float _S1282 = surface_5->coverage;
    bool _S1283 = u_1 < _S1282;
    if(_S1283)
    {
        return *surface_5;
    }
    float3  _S1284 = make_float3 (0.0f);
    float3  _S1285 = make_float3 (1.0f);
    BSDFMaterial _S1286 = Material_x24init_0(_S1284, _S1284, 0.0f, 0.0f, 0.0f, 0.0f, _S1284, _S1285, 1.0f, _S1284, _S1284, 0.5f, 0.0f, 0.0f, _S1284, 0.0f, _S1284, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1285, _S1284);
    BSDFMaterial material_16 = _S1286;
    (&material_16)->albedo = _S1285;
    (&material_16)->emissive = (&surface_5->material)->emissive;
    (&material_16)->transmission = 1.0f;
    (&material_16)->ior = 1.0f;
    (&material_16)->absorption = (&surface_5->material)->absorption;
    FKSurface through_2 = *surface_5;
    (&through_2)->material = material_16;
    return through_2;
}

__device__ float facingSign(float transmission_1, float3  face_0, float3  direction_0)
{
    bool _S1287 = transmission_1 > 0.0f;
    bool _S1288;
    if(_S1287)
    {
        _S1288 = true;
    }
    else
    {
        _S1288 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1289 = _slang_select(_S1288, 1.0f,-1.0f);
    return _S1289;
}

static __device__ bool arrivesBehind_0(float3  dir_12, float3  n_10)
{
    return (dot_0(dir_12, n_10)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_6, float3  dir_13)
{
    float3  _S1290 = surface_6->geometry_n;
    float _S1291 = facingSign((&surface_6->material)->transmission, surface_6->geometry_n, dir_13);
    FKSurface faced_0 = *surface_6;
    float3  _S1292 = surface_6->smooth_n * make_float3 (_S1291);
    (&faced_0)->smooth_n = _S1292;
    float3  _S1293 = _S1290 * make_float3 (_S1291);
    (&faced_0)->geometry_n = _S1293;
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
    float3  _S1294 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_3) * log_0(_S1294));
}

__device__ bool dispersive(BSDFMaterial material_17)
{
    bool _S1295 = (material_17.dispersion) > 0.0f;
    bool _S1296;
    if(_S1295)
    {
        _S1296 = (material_17.ior) != 1.0f;
    }
    else
    {
        _S1296 = false;
    }
    return _S1296;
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
        uint _S1297 = (low_1 + high_1 + 1U) / 2U;
        bool _S1298 = (WAVELENGTH_CDF_0[_S1297]) <= u_2;
        if(_S1298)
        {
            low_1 = _S1297;
        }
        else
        {
            uint _S1299 = _S1297 - 1U;
            high_1 = _S1299;
        }
    }
    uint _S1300 = low_1;
    float _S1301 = WAVELENGTH_CDF_0[low_1 + 1U] - WAVELENGTH_CDF_0[low_1];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_1) + (u_2 - WAVELENGTH_CDF_0[_S1300]) / _S1301), _S1301 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_6)
{
    float _S1302 = clamp_0((wavelength_6 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1303 = (U32_min((uint(_S1302)), (79U)));
    uint _S1304 = 3U * _S1303;
    float3  _S1305 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1304], WAVELENGTH_WEIGHTS_0[_S1304 + 1U], WAVELENGTH_WEIGHTS_0[_S1304 + 2U]);
    float3  _S1306 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1304 + 3U], WAVELENGTH_WEIGHTS_0[_S1304 + 4U], WAVELENGTH_WEIGHTS_0[_S1304 + 5U]);
    return _S1305 + (_S1306 - _S1305) * make_float3 (_S1302 - float(_S1303));
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_18)
{
    float _S1307 = rgb_to_greyscale(material_18->translucent);
    return _S1307 > 0.0f;
}

__device__ float dispersedIor(float ior_2, float dispersion_1, float wavelength_7)
{
    bool _S1308 = !(dispersion_1 > 0.0f);
    if(_S1308)
    {
        return ior_2;
    }
    float _S1309 = (ior_2 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    return ior_2 + _S1309 * (1.0f / (wavelength_7 * wavelength_7) - 2.89662933349609375f);
}

__device__ float2  vertexEta(BSDFMaterial material_19, float n_dot_v_0)
{
    bool _S1310 = n_dot_v_0 < 0.0f;
    float _S1311 = _slang_select(_S1310, material_19.ior,1.0f);
    float _S1312 = _slang_select(_S1310, 1.0f,material_19.ior);
    return make_float2 (_S1311, _S1312);
}

__device__ float2  wavelengthEta(BSDFMaterial material_20, float n_dot_v_1, float wavelength_8)
{
    BSDFMaterial refractive_0 = material_20;
    bool _S1313 = wavelength_8 > 0.0f;
    if(_S1313)
    {
        float _S1314 = dispersedIor(material_20.ior, material_20.dispersion, wavelength_8);
        (&refractive_0)->ior = _S1314;
    }
    float2  _S1315 = vertexEta(refractive_0, n_dot_v_1);
    return _S1315;
}

static __device__ Facets Facets_x24init_0(float3  h_4, float3  coat_h_3)
{
    Facets _S1316;
    (&_S1316)->h = h_4;
    (&_S1316)->coat_h = coat_h_3;
    return _S1316;
}

static __device__ float unshared_0(float x_24)
{
    return x_24;
}

__device__ float3  sampleGGXVNDF(float3  Ve_0, float alpha_5, float U1_0, float U2_0)
{
    float3  _S1317 = make_float3 (alpha_5 * Ve_0.x, alpha_5 * Ve_0.y, Ve_0.z);
    float3  _S1318 = ((((_S1317)) * make_float3(rnorm3df(((_S1317)).x, ((_S1317)).y, ((_S1317)).z))));
    float _S1319 = _S1318.x;
    float _S1320 = _S1318.y;
    float _S1321 = _S1319 * _S1319 + _S1320 * _S1320;
    float3  _S1322 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S1323 = make_float3 (- _S1320, _S1319, 0.0f);
    float _S1324 = (rsqrtf((_S1321)));
    float3  _S1325 = _S1323 * make_float3 (_S1324);
    bool _S1326 = _S1321 > 0.0f;
    float3  _S1327 = _slang_select(_S1326, _S1325,_S1322);
    float3  _S1328 = cross_0(_S1318, _S1327);
    float _S1329 = (F32_sqrt((U1_0)));
    float _S1330 = 6.28318548202514648f * U2_0;
    float _S1331 = _S1329 * (F32_cos((_S1330)));
    float t2_0 = _S1329 * (F32_sin((_S1330)));
    float _S1332 = 0.5f * (1.0f + _S1318.z);
    float t2_1 = (1.0f - _S1332) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S1331 * _S1331)))))) + _S1332 * t2_0;
    float3  _S1333 = make_float3 (_S1331) * _S1327 + make_float3 (t2_1) * _S1328;
    float _S1334 = unshared_0(_S1331);
    float _S1335 = unshared_0(_S1331);
    float3  _S1336 = _S1333 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S1334 * _S1335 - t2_1 * t2_1))))))) * _S1318;
    float3  _S1337 = make_float3 (alpha_5 * _S1336.x, alpha_5 * _S1336.y, (F32_max((0.0f), (_S1336.z))));
    float3  _S1338 = ((((_S1337)) * make_float3(rnorm3df(((_S1337)).x, ((_S1337)).y, ((_S1337)).z))));
    return _S1338;
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_8, float3  n_i_10, float alpha_6, AnisotropicFrame frame_4, uint * random_state_7, uint first_2)
{
    float2  _S1339 = drawPair(*random_state_7, first_2);
    bool _S1340 = !((frame_4.alphas.x) > 0.0f);
    float3  tangent_2;
    float2  alphas_3;
    if(_S1340)
    {
        float3  a_9 = make_float3 (0.0f, 1.0f, 0.0f);
        bool _S1341 = (F32_abs((dot_0(n_i_10, a_9)))) > 0.9999847412109375f;
        if(_S1341)
        {
            float3  _S1342 = make_float3 (1.0f, 0.0f, 0.0f);
            tangent_2 = _S1342;
        }
        else
        {
            tangent_2 = a_9;
        }
        float3  _S1343 = cross_0(n_i_10, tangent_2);
        float3  _S1344 = ((((_S1343)) * make_float3(rnorm3df(((_S1343)).x, ((_S1343)).y, ((_S1343)).z))));
        float2  _S1345 = make_float2 (alpha_6);
        tangent_2 = _S1344;
        alphas_3 = _S1345;
    }
    else
    {
        tangent_2 = frame_4.tangent;
        alphas_3 = frame_4.alphas;
    }
    float3  _S1346 = anisotropicLocal(v_8, tangent_2, n_i_10);
    float _S1347 = alphas_3.x;
    float _S1348 = alphas_3.y;
    float3  _S1349 = sampleGGXVNDF(make_float3 (_S1347 * _S1346.x, _S1348 * _S1346.y, _S1346.z), 1.0f, _S1339.x, _S1339.y);
    float3  _S1350 = make_float3 (_S1347 * _S1349.x, _S1348 * _S1349.y, _S1349.z);
    float3  _S1351 = ((((_S1350)) * make_float3(rnorm3df(((_S1350)).x, ((_S1350)).y, ((_S1350)).z))));
    return make_float3 (_S1351.x) * tangent_2 + make_float3 (_S1351.y) * cross_0(n_i_10, tangent_2) + make_float3 (_S1351.z) * n_i_10;
}

__device__ __forceinline__ float3  coatHalf(float3  v_9, CoatFrame coat_frame_4, uint random_state_8)
{
    bool _S1352 = !((dot_0(coat_frame_4.normal, v_9)) > 0.0f);
    if(_S1352)
    {
        return make_float3 (0.0f);
    }
    uint state_2 = random_state_8;
    float3  _S1353 = sampleHalfVector(v_9, coat_frame_4.normal, coat_frame_4.alpha, AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f)), &state_2, 1U);
    return _S1353;
}

__device__ __forceinline__ Facets drawFacets(float3  in_dir_6, float3  n_11, BSDFMaterial material_21, uint random_state_9)
{
    float3  _S1354 = negate_0(in_dir_6);
    float _S1355 = sign_0(dot_0(n_11, _S1354));
    float3  _S1356 = n_11 * make_float3 (_S1355);
    uint state_3 = random_state_9;
    float _S1357 = material_21.roughness;
    float _S1358 = _S1357 * _S1357;
    AnisotropicFrame _S1359 = anisotropicFrame(material_21, _S1356);
    float3  _S1360 = sampleHalfVector(_S1354, _S1356, _S1358, _S1359, &state_3, 0U);
    CoatFrame _S1361 = coatFrame(material_21, _S1356);
    float3  _S1362 = coatHalf(_S1354, _S1361, random_state_9);
    return Facets_x24init_0(_S1360, _S1362);
}

__device__ bool neeDecision(BSDFMaterial material_22, float n_dot_v_2, float eta_i_5, float eta_o_4)
{
    float _S1363 = fresnel((F32_abs((n_dot_v_2))), eta_i_5, eta_o_4);
    float3  _S1364 = mix_0(make_float3 (_S1363), material_22.albedo, material_22.metallic);
    float _S1365 = rgb_to_greyscale(_S1364);
    float _S1366 = (F32_max(((1.0f - _S1365) * (1.0f - material_22.metallic) * (1.0f - material_22.transmission)), (0.0f)));
    bool _S1367 = _S1366 > 0.03999999910593033f;
    bool _S1368;
    if(_S1367)
    {
        _S1368 = true;
    }
    else
    {
        _S1368 = (material_22.roughness) > 0.10000000149011612f;
    }
    return _S1368;
}

__device__ bool closuresNEE(uint offset_2, uint count_5, float wavelength_9, float n_dot_v_3, float eta_i_6, float eta_o_5)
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
            BSDFMaterial _S1369 = (fkClosureMaterial((offset_2), (k_2)));
            BSDFMaterial _S1370 = pathMaterial(_S1369, wavelength_9);
            bool _S1371 = neeDecision(_S1370, n_dot_v_3, eta_i_6, eta_o_5);
            nee_0 = _S1371;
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
    MediumSides _S1372;
    (&_S1372)->behind = *behind_1;
    (&_S1372)->front = *front_0;
    (&_S1372)->fillings = fillings_1;
    (&_S1372)->face = face_1;
    return _S1372;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_7, FKMedium * medium_0, uint filling_0, float3  dir_14, FKMedium * outside_0)
{
    float3  _S1373 = surface_7->geometry_n;
    MediumSides _S1374 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_7->geometry_n);
    MediumSides sides_0 = _S1374;
    bool _S1375 = surface_7->encloses;
    if(_S1375)
    {
        (&sides_0)->behind = surface_7->volume;
        *&((&(&sides_0)->fillings)->x) = surface_7->fills;
        bool _S1376 = (dot_0(dir_14, _S1373)) > 0.0f;
        if(_S1376)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_8, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_15, uint depth_3, uint lobe_3, float length_3, float width_2, FKHit * own_3, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1377 = surface_8->geometry_n;
    ShadowContext _S1378 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_8->geometry_n, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
    bool _S1379 = surface_8->encloses;
    ShadowContext context_4;
    if(_S1379)
    {
        FKSurface faced_1 = *surface_8;
        float3  _S1380 = - _S1377;
        float3  _S1381 = _slang_select(turned_0, _S1380,_S1377);
        (&faced_1)->geometry_n = _S1381;
        FKMedium _S1382 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1383 = faced_1;
        FKMedium _S1384 = _S1382;
        MediumSides _S1385 = mediumSides_0(&_S1383, &_S1384, filling_1, dir_15, outside_1);
        ShadowContext _S1386 = ShadowContext_x24init_0(_S1385.behind.extinction, _S1385.front.extinction, _S1385.fillings, _S1377, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
        if(turned_0)
        {
            uint2  _S1387 = _S1385.fillings;
            ShadowContext _S1388 = ShadowContext_x24init_0(_S1385.front.extinction, _S1385.behind.extinction, uint2 {_S1387.y, _S1387.x}, _S1377, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
            context_4 = _S1388;
        }
        else
        {
            context_4 = _S1386;
        }
    }
    else
    {
        context_4 = _S1378;
    }
    return context_4;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_7, float3  out_dir_2, float3  n_12, float eta_i_7, float eta_o_6)
{
    float3  _S1389 = negate_0(in_dir_7);
    float3  _S1390 = negate_0(make_float3 (eta_i_7) * _S1389 + make_float3 (eta_o_6) * out_dir_2);
    float3  _S1391 = ((((_S1390)) * make_float3(rnorm3df(((_S1390)).x, ((_S1390)).y, ((_S1390)).z))));
    float _S1392 = sign_0(dot_0(n_12, _S1389));
    float _S1393 = sign_0(dot_0(_S1390, n_12 * make_float3 (_S1392)));
    return _S1391 * make_float3 (_S1393);
}

__device__ float3  closuresBSDF(float3  in_dir_8, float3  out_dir_3, float3  n_13, uint offset_3, uint count_6, float wavelength_10, float eta_i_8, float eta_o_7, bool refracted_6, uint random_state_10, float * density_3)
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
        float _S1394 = (fkClosureWeight((offset_3), (k_4)));
        float total_1 = total_0 + _S1394;
        uint k_5 = k_4 + 1U;
        k_4 = k_5;
        total_0 = total_1;
    }
    float3  _S1395 = reflectedHalf(in_dir_8, out_dir_3);
    float3  _S1396 = refractedHalf(in_dir_8, out_dir_3, n_13, eta_i_8, eta_o_7);
    float3  _S1397 = _slang_select(refracted_6, _S1396,_S1395);
    float3  _S1398 = make_float3 (0.0f);
    *density_3 = 0.0f;
    k_4 = 0U;
    float3  f_7 = _S1398;
    for(;;)
    {
        if(k_4 < count_6)
        {
        }
        else
        {
            break;
        }
        BSDFMaterial _S1399 = (fkClosureMaterial((offset_3), (k_4)));
        BSDFMaterial _S1400 = pathMaterial(_S1399, wavelength_10);
        Facets _S1401 = drawFacets(in_dir_8, n_13, _S1400, random_state_10);
        float3  _S1402 = _S1401.coat_h;
        bool _S1403 = (dot_0(_S1402, _S1402)) > 0.0f;
        float3  _S1404 = reflectedHalf(in_dir_8, out_dir_3);
        float3  _S1405 = _slang_select(_S1403, _S1404,_S1398);
        Facets _S1406 = Facets_x24init_0(_S1397, _S1405);
        FixedArray<float3 , 6>  throughputs_1;
        FixedArray<float, 6>  pdfs_4;
        BSDF(in_dir_8, out_dir_3, n_13, _S1400, eta_i_8, eta_o_7, refracted_6, _S1406, &throughputs_1, &pdfs_4);
        float _S1407 = (fkClosureWeight((offset_3), (k_4)));
        uint i_24 = 0U;
        for(;;)
        {
            if(i_24 < 6U)
            {
            }
            else
            {
                break;
            }
            float3  f_8 = f_7 + make_float3 (_S1407) * throughputs_1[i_24] * make_float3 (pdfs_4[i_24]);
            float _S1408 = *density_3 + _S1407 / total_0 * pdfs_4[i_24];
            *density_3 = _S1408;
            uint i_25 = i_24 + 1U;
            i_24 = i_25;
            f_7 = f_8;
        }
        uint k_6 = k_4 + 1U;
        k_4 = k_6;
    }
    return f_7;
}

static __device__ float3  closuresLight_0(float3  in_dir_9, TreeSample * light_2, FKSurface * surface_9, float wavelength_11, float2  eta_3, bool competing_1)
{
    float3  _S1409 = light_2->dir;
    bool _S1410 = (dot_0(surface_9->geometry_n, - in_dir_9) * dot_0(surface_9->geometry_n, light_2->dir)) <= 0.0f;
    float density_4;
    float3  _S1411 = closuresBSDF(in_dir_9, _S1409, surface_9->smooth_n, surface_9->closure_offset, surface_9->closure_count, wavelength_11, eta_3.x, eta_3.y, _S1410, surface_9->random_state, &density_4);
    bool _S1412;
    if(competing_1)
    {
        _S1412 = (light_2->density) != 0.0f;
    }
    else
    {
        _S1412 = false;
    }
    float3  _S1413 = _S1411 * light_2->radiance;
    float _S1414 = light_2->density * light_2->density;
    float _S1415 = _S1414 / (_S1414 + density_4 * density_4);
    float _S1416 = _slang_select(_S1412, _S1415,1.0f);
    return _S1413 * make_float3 (_S1416);
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_10, TreeSample * light_3, float3  smooth_n_5, float3  geometry_n_3, BSDFMaterial * material_23, float eta_i_9, float eta_o_8, bool competing_2, Facets * facets_3)
{
    float3  _S1417 = light_3->dir;
    bool _S1418 = (dot_0(geometry_n_3, - in_dir_10) * dot_0(geometry_n_3, light_3->dir)) <= 0.0f;
    FixedArray<float3 , 6>  throughputs_2;
    FixedArray<float, 6>  pdfs_5;
    BSDF(in_dir_10, _S1417, smooth_n_5, *material_23, eta_i_9, eta_o_8, _S1418, *facets_3, &throughputs_2, &pdfs_5);
    bool _S1419;
    if(competing_2)
    {
        _S1419 = (light_3->density) != 0.0f;
    }
    else
    {
        _S1419 = false;
    }
    float3  _S1420 = make_float3 (0.0f);
    uint i_26 = 0U;
    float3  f_9 = _S1420;
    for(;;)
    {
        if(i_26 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1421 = (pdfs_5[i_26]) > 0.0f;
        if(_S1421)
        {
            float3  f_10;
            if(_S1419)
            {
                float _S1422 = light_3->density;
                float _S1423 = pdfs_5[i_26] / light_3->density;
                float3  f_11 = f_9 + throughputs_2[i_26] * make_float3 (pdfs_5[i_26]) / make_float3 (_S1422 * (1.0f + _S1423 * _S1423));
                f_10 = f_11;
            }
            else
            {
                float3  f_12 = f_9 + throughputs_2[i_26] * make_float3 (pdfs_5[i_26]);
                f_10 = f_12;
            }
            f_9 = f_10;
        }
        uint i_27 = i_26 + 1U;
        i_26 = i_27;
    }
    float3  _S1424 = f_9 * light_3->radiance;
    float3  _S1425 = _S1424 * make_float3 (light_3->density);
    float3  _S1426 = _slang_select(_S1419, _S1425,_S1424);
    return _S1426;
}

__device__ float3  skyBSDF(float3  in_dir_11, float3  dir_16, FKSurface surface_10, BSDFMaterial material_24, float2  eta_4, bool is_inside_4, Facets facets_4, float pdf_5)
{
    FKSurface _S1427 = surface_10;
    BSDFMaterial _S1428 = material_24;
    Facets _S1429 = facets_4;
    FixedArray<float3 , 6>  terms_3;
    FixedArray<float, 6>  pdfs_6;
    float3  _S1430 = skyLobes_0(in_dir_11, dir_16, &_S1427, &_S1428, eta_4, is_inside_4, &_S1429, pdf_5, &terms_3, &pdfs_6);
    return _S1430;
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_2, uint random_state_11, bool refracted_7, uint lobe_4, float pdf_6)
{
    SampleBSDF _S1431;
    (&_S1431)->unit_direction = unit_direction_1;
    (&_S1431)->throughput = throughput_2;
    (&_S1431)->random_state = random_state_11;
    (&_S1431)->refracted = refracted_7;
    (&_S1431)->lobe = lobe_4;
    (&_S1431)->pdf = pdf_6;
    return _S1431;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_10, float3  n_i_11, float n_i_dot_v_3, BSDFMaterial material_25, Weights w_14, uint random_state_12)
{
    float2  _S1432 = drawPair(random_state_12, 3U);
    float _S1433 = _S1432.x;
    float _S1434 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1433 * _S1433))))));
    float _S1435 = 6.28318548202514648f * _S1432.y;
    float3  _S1436 = tangentToWorld(make_float3 (_S1434 * (F32_cos((_S1435))), _S1433, _S1434 * (F32_sin((_S1435)))), n_i_11);
    float3  _S1437 = _S1436 + v_10;
    float3  _S1438 = ((((_S1437)) * make_float3(rnorm3df(((_S1437)).x, ((_S1437)).y, ((_S1437)).z))));
    float3  _S1439 = sheenVelvetBSDF(_S1436, v_10, _S1438, n_i_11, material_25, w_14);
    float _S1440 = sheenVelvetPDF(_S1433, n_i_dot_v_3, w_14);
    return SampleBSDF_x24init_0(_S1436, _S1439, random_state_12, false, 4U, _S1440);
}

__device__ __forceinline__ SampleBSDF coatSample(float3  in_dir_12, float3  v_11, float3  coat_h_4, CoatFrame coat_frame_5, Weights w_15, uint random_state_13)
{
    float3  _S1441 = reflect_0(in_dir_12, coat_h_4);
    float3  _S1442 = ((((_S1441)) * make_float3(rnorm3df(((_S1441)).x, ((_S1441)).y, ((_S1441)).z))));
    float3  _S1443 = coatBSDF(w_15);
    float _S1444 = coatPDF(v_11, coat_h_4, coat_frame_5, w_15);
    return SampleBSDF_x24init_0(_S1442, _S1443, random_state_13, false, 5U, _S1444);
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1445 = (F32_sqrt((random_1_0)));
    float _S1446 = 6.28318548202514648f * random_2_0;
    float _S1447 = _S1445 * (F32_cos((_S1446)));
    float _S1448 = _S1445 * (F32_sin((_S1446)));
    float _S1449 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1447 * _S1447 - _S1448 * _S1448))))));
    return make_float3 (_S1447, _S1449, _S1448);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_3, float3  n_i_12, float n_i_dot_v_4, BSDFMaterial material_26, Weights w_16, uint random_state_14)
{
    float2  _S1450 = drawPair(random_state_14, 3U);
    float3  _S1451 = sampleCosWeightedHemisphere(_S1450.x, _S1450.y);
    bool _S1452 = u_3 < (w_16.p_diffuse * w_16.translucent_share);
    float _S1453 = _S1451.y;
    float _S1454 = - _S1453;
    float _S1455 = _slang_select(_S1452, _S1454,_S1453);
    float3  _S1456 = tangentToWorld(make_float3 (_S1451.x, _S1455, _S1451.z), n_i_12);
    float3  _S1457 = diffuseBSDF(_S1456, n_i_12, material_26, w_16);
    float _S1458 = diffusePDF(_S1455, n_i_dot_v_4, material_26, w_16);
    return SampleBSDF_x24init_0(_S1456, _S1457, random_state_14, _S1452, 0U, _S1458);
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_13, ToonProfile profile_3, Weights w_17, uint random_state_15)
{
    float2  _S1459 = drawPair(random_state_15, 3U);
    float _S1460 = _S1459.x * profile_3.norm / 6.28318548202514648f;
    float core_0;
    if(profile_3.glossy)
    {
        float _S1461 = (F32_acos((clamp_0(1.0f - _S1460, -1.0f, 1.0f))));
        core_0 = _S1461;
    }
    else
    {
        float _S1462 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1460)))), (1.0f))))));
        core_0 = _S1462;
    }
    float _S1463 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1464 = core_0 < (profile_3.a);
    float _S1465 = _slang_select(_S1464, core_0,_S1463);
    float t_11 = _S1465;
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
        float _S1466 = toonP(t_11, profile_3.a, profile_3.s);
        float _S1467 = _S1466 * (F32_sin((t_11)));
        float _S1468 = (F32_cos((t_11)));
        float _S1469 = _slang_select(profile_3.glossy, 1.0f,_S1468);
        float _S1470 = _S1467 * _S1469;
        float _S1471 = toonIntegral(t_11, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1472 = (_S1471 - _S1460) / _S1470;
        bool _S1473 = _S1470 > 0.0f;
        float _S1474 = _slang_select(_S1473, _S1472,0.0f);
        float _S1475 = clamp_0(t_11 - _S1474, 0.0f, profile_3.b);
        int k_8 = k_7 + int(1);
        t_11 = _S1475;
        k_7 = k_8;
    }
    float _S1476 = 6.28318548202514648f * _S1459.y;
    float _S1477 = (F32_sin((t_11)));
    float3  _S1478 = tangentToWorld(make_float3 (_S1477 * (F32_cos((_S1476))), (F32_cos((t_11))), _S1477 * (F32_sin((_S1476)))), profile_3.axis);
    float3  _S1479 = toonBSDF(_S1478, n_i_13, profile_3, w_17);
    bool _S1480 = (dot_0(n_i_13, _S1478)) < 0.0f;
    float _S1481 = toonPDF(_S1478, n_i_13, profile_3, w_17);
    return SampleBSDF_x24init_0(_S1478, _S1479, random_state_15, _S1480, 6U, _S1481);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_2, float3  n_i_14, float alpha_7, AnisotropicFrame frame_5, BSDFMaterial material_27, Weights w_18, float pdf_h_2, float eta_i_10, float eta_o_9, uint random_state_16)
{
    float _S1482 = maskingG1(w_18.refracted, n_i_14, -1.0f, alpha_7, frame_5);
    float3  _S1483 = refractBSDF(_S1482, material_27, w_18);
    float _S1484 = refractPDF(dot_0(w_18.refracted, ggx_n_2), pdf_h_2, w_18, eta_i_10, eta_o_9);
    return SampleBSDF_x24init_0(w_18.refracted, _S1483, random_state_16, true, 1U, _S1484);
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_13, float3  ggx_n_3, float3  n_i_15, float alpha_8, AnisotropicFrame frame_6, Weights w_19, float pdf_h_3, uint random_state_17)
{
    float3  _S1485 = reflect_0(in_dir_13, ggx_n_3);
    float3  _S1486 = ((((_S1485)) * make_float3(rnorm3df(((_S1485)).x, ((_S1485)).y, ((_S1485)).z))));
    float _S1487 = maskingG1(_S1486, n_i_15, 1.0f, alpha_8, frame_6);
    float3  _S1488 = reflectBSDF(_S1487, w_19);
    float _S1489 = reflectPDF(pdf_h_3, w_19);
    return SampleBSDF_x24init_0(_S1486, _S1488, random_state_17, false, 2U, _S1489);
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_14, float3  n_14, BSDFMaterial material_28, float eta_i_11, float eta_o_10, Facets facets_5, uint random_init_0, float2  screen_space_0)
{
    float3  _S1490 = negate_0(in_dir_14);
    float _S1491 = dot_0(n_14, _S1490);
    float _S1492 = sign_0(_S1491);
    float3  n_i_16 = n_14 * make_float3 (_S1492);
    float _S1493 = (F32_abs((_S1491)));
    float _S1494 = material_28.roughness;
    float _S1495 = _S1494 * _S1494;
    AnisotropicFrame _S1496 = anisotropicFrame(material_28, n_i_16);
    SheenProfile _S1497 = sheenProfile(_S1490, n_i_16, material_28);
    CoatFrame _S1498 = coatFrame(material_28, n_i_16);
    float3  _S1499 = coatSeries(_S1498, material_28);
    Weights _S1500 = lobeWeights(in_dir_14, _S1490, n_i_16, facets_5.h, facets_5.coat_h, facets_5.h, facets_5.coat_h, _S1496, _S1497, _S1498, _S1499, material_28, eta_i_11, eta_o_10);
    Random _S1501 = draw(random_init_0, 2U);
    bool _S1502 = (_S1501.value) < (_S1500.p_sheen_velvet);
    if(_S1502)
    {
        SampleBSDF _S1503 = sheenVelvetSample(_S1490, n_i_16, _S1493, material_28, _S1500, _S1501.state);
        return _S1503;
    }
    float _S1504 = _S1501.value - _S1500.p_sheen_velvet;
    bool _S1505 = _S1504 < (_S1500.p_coat);
    if(_S1505)
    {
        SampleBSDF _S1506 = coatSample(in_dir_14, _S1490, facets_5.coat_h, _S1498, _S1500, _S1501.state);
        return _S1506;
    }
    float _S1507 = _S1504 - _S1500.p_coat;
    bool _S1508 = _S1507 < (_S1500.p_diffuse);
    if(_S1508)
    {
        SampleBSDF _S1509 = diffuseSample(_S1507, n_i_16, _S1493, material_28, _S1500, _S1501.state);
        return _S1509;
    }
    bool _S1510 = _S1507 < (_S1500.p_diffuse + _S1500.p_toon);
    if(_S1510)
    {
        ToonProfile _S1511 = toonProfile(_S1490, n_i_16, material_28);
        SampleBSDF _S1512 = toonSample(n_i_16, _S1511, _S1500, _S1501.state);
        return _S1512;
    }
    float _S1513 = vndfPDF(_S1490, facets_5.h, n_i_16, _S1493, _S1495, _S1496, _S1500.v_dot_h);
    bool _S1514 = (_S1507 - _S1500.p_toon) < (_S1500.p_diffuse + _S1500.p_refract);
    if(_S1514)
    {
        SampleBSDF _S1515 = refractSample(facets_5.h, n_i_16, _S1495, _S1496, material_28, _S1500, _S1513, eta_i_11, eta_o_10, _S1501.state);
        return _S1515;
    }
    SampleBSDF _S1516 = reflectSample(in_dir_14, facets_5.h, n_i_16, _S1495, _S1496, _S1500, _S1513, _S1501.state);
    return _S1516;
}

__device__ SampleBSDF sampleClosures(float3  in_dir_15, float3  n_15, uint offset_4, uint count_7, float wavelength_12, float eta_i_12, float eta_o_11, uint random_init_1)
{
    bool _S1517;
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
        float _S1518 = (fkClosureWeight((offset_4), (k_9)));
        float total_3 = total_2 + _S1518;
        uint k_10 = k_9 + 1U;
        k_9 = k_10;
        total_2 = total_3;
    }
    Random _S1519 = draw(random_init_1, 2147483650U);
    float _S1520 = _S1519.value * total_2;
    uint pick_2 = 0U;
    float u_4 = _S1520;
    for(;;)
    {
        uint _S1521 = pick_2 + 1U;
        bool _S1522 = _S1521 < count_7;
        if(_S1522)
        {
            float _S1523 = (fkClosureWeight((offset_4), (pick_2)));
            _S1517 = u_4 >= _S1523;
        }
        else
        {
            _S1517 = false;
        }
        if(_S1517)
        {
        }
        else
        {
            break;
        }
        float _S1524 = (fkClosureWeight((offset_4), (pick_2)));
        float u_5 = u_4 - _S1524;
        pick_2 = _S1521;
        u_4 = u_5;
    }
    BSDFMaterial _S1525 = (fkClosureMaterial((offset_4), (pick_2)));
    BSDFMaterial _S1526 = pathMaterial(_S1525, wavelength_12);
    Facets _S1527 = drawFacets(in_dir_15, n_15, _S1526, random_init_1);
    SampleBSDF _S1528 = sampleBSDF(in_dir_15, n_15, _S1526, eta_i_12, eta_o_11, _S1527, random_init_1, make_float2 (0.0f));
    SampleBSDF sample_1 = _S1528;
    float3  _S1529 = (&sample_1)->throughput * make_float3 (total_2);
    (&sample_1)->throughput = _S1529;
    bool _S1530 = count_7 > 1U;
    if(_S1530)
    {
        _S1517 = ((&sample_1)->pdf) > 0.0f;
    }
    else
    {
        _S1517 = false;
    }
    if(_S1517)
    {
        float density_5;
        float3  _S1531 = closuresBSDF(in_dir_15, (&sample_1)->unit_direction, n_15, offset_4, count_7, wavelength_12, eta_i_12, eta_o_11, (&sample_1)->refracted, random_init_1, &density_5);
        (&sample_1)->pdf = density_5;
    }
    return sample_1;
}

static __device__ bool boundsVolume_0(FKSurface * surface_11)
{
    return surface_11->encloses;
}

static __device__ Shift walk_0(Domain * dom_8, Reservoir * r_9, bool replay_2, float scale_4, Selection * sel_8)
{
    bool turned_1;
    bool is_inside_5;
    bool viewed_0;
    bool _S1532;
    bool _S1533;
    bool _S1534;
    bool _S1535;
    uint b_7;
    uint layer_1;
    float3  spectral_weight_1;
    float3  throughput_3;
    float3  chain_throughput_1;
    float density_6;
    float spread_1;
    float width_3;
    float sky_pdf_1;
    float wavelength_13;
    float threshold_0;
    int _S1536;
    Shift ended_0;
    float density_7;
    float spread_2;
    float width_4;
    float sky_pdf_2;
    uint b_8;
    float spread_3;
    float width_5;
    float3  _S1537 = make_float3 (0.0f);
    Shift _S1538 = Shift_x24init_0(_S1537, 0.0f);
    uint _S1539 = r_9->path;
    uint _S1540 = extractBits_0(r_9->path, 0U, 5U);
    uint _S1541 = extractBits_0(_S1539, 5U, 5U);
    uint _S1542 = extractBits_0(_S1539, 10U, 2U);
    uint _S1543 = extractBits_0(_S1539, 12U, 3U);
    bool passes_0;
    if(replay_2)
    {
        bool _S1544 = _S1543 == 4U;
        uint _S1545 = _slang_select(_S1544, 1U,0U);
        uint _S1546 = _S1540 + _S1545;
        uint _S1547 = (fcptMaxBounces());
        bool _S1548 = _S1543 == 1U;
        if(_S1548)
        {
            passes_0 = true;
        }
        else
        {
            passes_0 = _S1543 == 2U;
        }
        uint _S1549 = _slang_select(passes_0, 1U,0U);
        passes_0 = _S1546 > (_S1547 + _S1549);
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        return _S1538;
    }
    uint _S1550 = _S1541 - 1U;
    bool _S1551 = _S1543 == 3U;
    uint _S1552 = _slang_select(_S1551, 1U,0U);
    uint _S1553 = _S1540 + _S1552;
    bool _S1554 = _S1542 == 0U;
    uint _S1555 = _slang_select(_S1554, _S1553,_S1550);
    FKHit _S1556 = (fcptReservoirHit((*r_9)));
    float3  _S1557 = dom_8->x0;
    float3  _S1558 = dom_8->x1 - dom_8->x0;
    float3  _S1559 = ((((_S1558)) * make_float3(rnorm3df(((_S1558)).x, ((_S1558)).y, ((_S1558)).z))));
    FKRay _S1560 = Ray_x24init_0(dom_8->x1, _S1559);
    FKRay ray_3 = _S1560;
    FKHit hit_4 = dom_8->hit;
    float3  scatter_in_0 = _S1537;
    float3  throughput_4 = make_float3 (1.0f);
    float3  weight_2 = throughput_4;
    float3  glowed_0 = _S1537;
    float3  extinction_in_0 = _S1537;
    float g_in_0 = 0.0f;
    uint filling_2 = 4294967295U;
    float _S1561 = dom_8->spread;
    float _S1562 = dom_8->width;
    float _S1563 = length_0(_S1558);
    NEEVertex _S1564 = NEEVertex_x24init_0(true, 0.0f, _S1537, _S1537, _S1537);
    NEEVertex nee_vertex_1 = _S1564;
    Vertex _S1565 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    Vertex prev_1 = _S1565;
    Reservoir _S1566 = (Reservoir{});
    Reservoir chain_1 = _S1566;
    uint _S1567 = r_9->seed;
    (&chain_1)->seed = r_9->seed;
    uint _S1568 = extractBits_0(_S1539, 24U, 8U);
    uint _S1569 = insertBits_0(0U, _S1568, 24U, 8U);
    (&chain_1)->path = _S1569;
    (&ray_3)->origin = _S1557;
    (&hit_4)->distance = _S1563;
    FKMedium _S1570 = (fcptCameraMedium(((&ray_3)->unit_direction), ((&hit_4)->distance), (&filling_2)));
    uint _S1571 = filling_2;
    bool _S1572 = (fcptVaryingUsed());
    uint _S1573 = _slang_select(_S1572, _S1571,4294967295U);
    filling_2 = _S1573;
    scatter_in_0 = _S1570.scatter;
    extinction_in_0 = _S1570.extinction;
    g_in_0 = _S1570.g;
    Reservoir _S1574 = chain_1;
    uint _S1575 = filling_2;
    for(;;)
    {
        bool _S1576 = (fcptVaryingUsed());
        if(_S1576)
        {
            passes_0 = _S1575 != 4294967295U;
        }
        else
        {
            passes_0 = false;
        }
        if(passes_0)
        {
            float _S1577 = (fcptMajorant((_S1575)));
            turned_1 = _S1577 > 0.0f;
        }
        else
        {
            turned_1 = any_1(scatter_in_0 > make_float3 (0.0f));
        }
        if(replay_2)
        {
            is_inside_5 = 4294967295U == _S1555;
        }
        else
        {
            is_inside_5 = false;
        }
        if(is_inside_5)
        {
            is_inside_5 = _S1542 == 1U;
        }
        else
        {
            is_inside_5 = false;
        }
        if(is_inside_5)
        {
            is_inside_5 = turned_1;
        }
        else
        {
            is_inside_5 = false;
        }
        if(is_inside_5)
        {
            ended_0 = _S1538;
            sky_pdf_1 = 0.0f;
            spread_1 = _S1561;
            width_3 = _S1562;
            density_6 = 1.0f;
            throughput_3 = throughput_4;
            b_7 = 4294967295U;
            passes_0 = true;
            break;
        }
        bool _S1578 = (&prev_1)->rough;
        if(_S1578)
        {
            is_inside_5 = !turned_1;
        }
        else
        {
            is_inside_5 = false;
        }
        (&prev_1)->rough = is_inside_5;
        uint _S1579 = stream(_S1567, 384U);
        uint tracking_0 = _S1579;
        weight_2 = throughput_4;
        glowed_0 = _S1537;
        b_7 = 4294967295U;
        spectral_weight_1 = throughput_4;
        density_6 = 1.0f;
        spread_1 = _S1561;
        width_3 = _S1562;
        sky_pdf_1 = 0.0f;
        for(;;)
        {
            if(((&hit_4)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S1536 = int(1);
                break;
            }
            float _S1580 = (&hit_4)->distance;
            if(passes_0)
            {
                float3  _S1581 = (&ray_3)->origin;
                float3  _S1582 = (&ray_3)->unit_direction;
                float _S1583 = (&hit_4)->distance;
                bool _S1584 = b_7 == 4294967295U;
                uint _S1585 = _slang_select(_S1584, 0U,b_7);
                uint _S1586 = (&prev_1)->lobe;
                uint _S1587 = _slang_select(_S1584, 3U,_S1586);
                float _S1588 = (fcptTrackMedium((_S1575), (_S1581), (_S1582), (_S1583), (&tracking_0), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1585), (_S1587), (_S1584)));
                wavelength_13 = _S1588;
            }
            else
            {
                if(turned_1)
                {
                    uint _S1589 = noiseAddress(_S1567, b_7);
                    Random _S1590 = draw(_S1589, 10U);
                    float _S1591 = 3.0f * _S1590.value;
                    uint _S1592 = (U32_min((uint(_S1591)), (2U)));
                    float _S1593 = - (F32_log((1.0f - (_S1591 - float(_S1592))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S1592);
                    wavelength_13 = _S1593;
                }
                else
                {
                    wavelength_13 = _S1580;
                }
            }
            bool _S1594 = !(wavelength_13 < ((&hit_4)->distance));
            if(_S1594)
            {
                _S1536 = int(1);
                break;
            }
            fcptScattered((scatter_in_0), (extinction_in_0));
            if(passes_0)
            {
                is_inside_5 = !replay_2;
            }
            else
            {
                is_inside_5 = false;
            }
            if(is_inside_5)
            {
                uint _S1595 = b_7 + 1U;
                uint _S1596 = (fcptMaxBounces());
                viewed_0 = _S1595 <= _S1596;
            }
            else
            {
                viewed_0 = false;
            }
            if(viewed_0)
            {
                float3  _S1597 = pathColor(spectral_weight_1 * glowed_0, throughput_4, 0.0f);
                float3  _S1598 = _S1597 / make_float3 (density_6);
                float3  _S1599 = sel_8->glow + _S1598;
                sel_8->glow = _S1599;
            }
            else
            {
            }
            glowed_0 = _S1537;
            uint b_9 = b_7 + 1U;
            uint _S1600 = (fcptMaxBounces());
            bool _S1601 = b_9 > _S1600;
            if(_S1601)
            {
                _S1536 = int(0);
                ended_0 = _S1538;
                wavelength_13 = spread_1;
                threshold_0 = width_3;
                throughput_3 = spectral_weight_1;
                layer_1 = b_9;
                break;
            }
            float3  _S1602 = (&ray_3)->origin + make_float3 (wavelength_13) * (&ray_3)->unit_direction;
            (&ray_3)->origin = _S1602;
            bool _S1603 = !passes_0;
            if(_S1603)
            {
                float3  _S1604 = flightWeight_0(scatter_in_0, extinction_in_0, wavelength_13, true);
                float3  _S1605 = spectral_weight_1 * _S1604;
                throughput_3 = _S1605;
            }
            else
            {
                float3  _S1606 = spectral_weight_1 * weight_2;
                throughput_3 = _S1606;
            }
            uint _S1607 = stream(_S1567, b_9 + 320U);
            tracking_0 = _S1607;
            weight_2 = throughput_4;
            float width_6 = width_3 + spread_1 * wavelength_13;
            float _S1608 = spread_1 + 3.14159274101257324f;
            bool _S1609 = !replay_2;
            if(_S1609)
            {
                _S1532 = true;
            }
            else
            {
                bool _S1610 = b_9 == _S1555;
                if(_S1610)
                {
                    _S1532 = _S1603;
                }
                else
                {
                    _S1532 = false;
                }
            }
            if(_S1532)
            {
                float3  _S1611 = (&ray_3)->origin;
                float3  _S1612 = (&ray_3)->unit_direction;
                float3  _S1613 = (&ray_3)->unit_direction;
                uint _S1614 = noiseAddress(_S1567, b_9);
                float3  _S1615 = extinction_in_0;
                float3  _S1616 = extinction_in_0;
                uint2  _S1617 = make_uint2 (_S1575);
                float3  _S1618 = (&ray_3)->unit_direction;
                uint _S1619 = arrivalLobe_0(b_9, (&prev_1)->lobe);
                FKHit _S1620 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1621 = _S1620;
                ShadowContext _S1622 = ShadowContext_x24init_0(_S1615, _S1616, _S1617, _S1618, b_9, _S1619, false, wavelength_13, width_6, &_S1621, false);
                ShadowContext _S1623 = _S1622;
                TreeSample _S1624 = sampleLightTree_0(_S1611, _S1612, _S1613, 0.0f, true, _S1614, &_S1623);
                float _S1625 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S1624.dir));
                uint _S1626 = (fcptMaxBounces());
                bool _S1627 = b_9 < _S1626;
                if(_S1627)
                {
                    _S1533 = (_S1624.density) > 0.0f;
                }
                else
                {
                    _S1533 = false;
                }
                float _S1628 = _slang_select(_S1533, _S1625,0.0f);
                float3  _S1629 = throughput_3 * _S1624.radiance;
                float _S1630 = powerHeuristic(_S1624.density, _S1628);
                float3  _S1631 = pathColor(_S1629 * make_float3 (_S1625 * _S1630), throughput_4, 0.0f);
                chain_throughput_1 = _S1631;
            }
            else
            {
                chain_throughput_1 = _S1537;
            }
            if(replay_2)
            {
                _S1533 = b_9 == _S1555;
            }
            else
            {
                _S1533 = false;
            }
            if(_S1533)
            {
                bool _S1632 = _S1542 == 2U;
                if(_S1632)
                {
                    float _S1633 = resamplingTarget(chain_throughput_1);
                    passes_0 = _S1633 > 0.0f;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    Shift _S1634 = Shift_x24init_0(chain_throughput_1, 1.0f);
                    _S1536 = int(0);
                    ended_0 = _S1634;
                    wavelength_13 = _S1608;
                    threshold_0 = width_6;
                    layer_1 = b_9;
                    break;
                }
                _S1536 = int(0);
                ended_0 = _S1538;
                wavelength_13 = _S1608;
                threshold_0 = width_6;
                layer_1 = b_9;
                break;
            }
            if(replay_2)
            {
                uint _S1635 = (fcptMaxBounces());
                _S1534 = b_9 >= _S1635;
            }
            else
            {
                _S1534 = false;
            }
            if(_S1534)
            {
                _S1536 = int(0);
                ended_0 = _S1538;
                wavelength_13 = _S1608;
                threshold_0 = width_6;
                layer_1 = b_9;
                break;
            }
            if(_S1609)
            {
                Reservoir candidate_4 = _S1574;
                uint _S1636 = extractBits_0(_S1574.path, 24U, 8U);
                uint _S1637 = insertBits_0(0U, _S1636, 24U, 8U);
                uint _S1638 = extractBits_0(_S1574.path, 10U, 2U);
                bool _S1639 = _S1638 == 1U;
                if(_S1639)
                {
                    float3  _S1640 = safeDivide(chain_throughput_1, _S1537);
                    (&candidate_4)->radiance = _S1640;
                }
                else
                {
                    uint _S1641 = insertBits_0(_S1637, b_9 + 1U, 5U, 5U);
                    uint _S1642 = insertBits_0(_S1641, 2U, 10U, 2U);
                    (&candidate_4)->path = _S1642;
                }
                Reservoir _S1643 = withEnd(candidate_4, 0U, b_9, chain_throughput_1);
                offer(sel_8, _S1643, chain_throughput_1 * make_float3 (scale_4) / make_float3 (density_6));
                float _S1644 = survivalProbability(abs_0(throughput_3), density_6);
                uint _S1645 = (fcptMaxBounces());
                bool _S1646 = b_9 >= _S1645;
                if(_S1646)
                {
                    _S1535 = true;
                }
                else
                {
                    bool _S1647 = _S1644 < 1.0f;
                    if(_S1647)
                    {
                        uint _S1648 = noiseAddress(_S1567, b_9);
                        Random _S1649 = draw(_S1648, 8U);
                        _S1535 = _S1644 < (_S1649.value);
                    }
                    else
                    {
                        _S1535 = false;
                    }
                }
                if(_S1535)
                {
                    _S1536 = int(0);
                    ended_0 = _S1538;
                    wavelength_13 = _S1608;
                    threshold_0 = width_6;
                    layer_1 = b_9;
                    break;
                }
                float _S1650 = density_6 * _S1644;
                density_6 = _S1650;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S1651 = noiseAddress(_S1567, b_9);
            float3  _S1652 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S1651, &phase_pdf_0);
            (&ray_3)->unit_direction = _S1652;
            NEEVertex _S1653 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_3)->origin, _S1537, (&ray_3)->origin);
            nee_vertex_1 = _S1653;
            Vertex _S1654 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_1 = _S1654;
            float _S1655 = (&prev_1)->pdf;
            FKRay _S1656 = ray_3;
            FKHit _S1657 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S1658 = (fcptTraverseInstanceBVH((_S1656), (true), (4.294967296e+09f), (false), (_S1657), (false)));
            hit_4 = _S1658;
            b_7 = b_9;
            spectral_weight_1 = throughput_3;
            spread_1 = _S1608;
            width_3 = width_6;
            sky_pdf_1 = _S1655;
        }
        if(_S1536 != int(1))
        {
            spread_1 = wavelength_13;
            width_3 = threshold_0;
            b_7 = layer_1;
            passes_0 = true;
            break;
        }
        ended_0 = _S1538;
        throughput_3 = spectral_weight_1;
        passes_0 = false;
        break;
    }
    if(passes_0)
    {
        return ended_0;
    }
    bool _S1659 = b_7 == 4294967295U;
    bool _S1660 = ((&hit_4)->instance_index) == 4294967295U;
    if(_S1660)
    {
        Reservoir _S1661 = chain_1;
        FKRay _S1662 = ray_3;
        Vertex _S1663 = prev_1;
        NEEVertex _S1664 = nee_vertex_1;
        Shift _S1665 = escape_0(r_9, replay_2, _S1555, _S1542, _S1540, _S1543, scale_4, _S1569, &_S1661, _S1537, b_7, &_S1662, throughput_3, density_6, &_S1663, &_S1664, sky_pdf_1, throughput_4, 0.0f, sel_8);
        return _S1665;
    }
    FKHit _S1666 = hit_4;
    uint _S1667 = filling_2;
    float3  _S1668 = scatter_in_0;
    float3  _S1669 = extinction_in_0;
    float3  _S1670 = weight_2;
    float3  _S1671 = glowed_0;
    float3  _S1672 = (&ray_3)->origin + make_float3 (_S1666.distance) * (&ray_3)->unit_direction;
    (&ray_3)->origin = _S1672;
    bool _S1673 = (fcptVaryingUsed());
    if(_S1673)
    {
        passes_0 = _S1667 != 4294967295U;
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        bool _S1674 = !replay_2;
        if(_S1674)
        {
            float3  _S1675 = pathColor(throughput_3 * _S1671, throughput_4, 0.0f);
            float3  _S1676 = _S1675 / make_float3 (density_6);
            float3  _S1677 = sel_8->glow + _S1676;
            sel_8->glow = _S1677;
        }
        else
        {
        }
        float3  _S1678 = throughput_3 * _S1670;
        throughput_3 = _S1678;
    }
    else
    {
        bool _S1679 = any_1(_S1669 > _S1537);
        if(_S1679)
        {
            float3  _S1680 = flightWeight_0(_S1668, _S1669, _S1666.distance, false);
            float3  _S1681 = throughput_3 * _S1680;
            throughput_3 = _S1681;
        }
        else
        {
        }
    }
    float width_7 = width_3 + spread_1 * _S1666.distance;
    float2  _S1682 = dom_8->raster;
    uint _S1683 = b_7 + 1U;
    float2  raster_1 = _S1682;
    b_7 = _S1683;
    layer_1 = 0U;
    width_3 = width_7;
    passes_0 = false;
    wavelength_13 = 0.0f;
    threshold_0 = 0.0f;
    turned_1 = false;
    is_inside_5 = false;
    spectral_weight_1 = throughput_4;
    chain_throughput_1 = _S1537;
    float3  reconnection_0 = _S1537;
    viewed_0 = _S1659;
    for(;;)
    {
        float2  _S1684 = make_float2 (-1.0f);
        bool _S1685 = (fcptLampsUsed());
        if(_S1685)
        {
            _S1532 = ((&hit_4)->is_point_light) == 1U;
        }
        else
        {
            _S1532 = false;
        }
        if(replay_2)
        {
            _S1533 = _S1542 == 1U;
        }
        else
        {
            _S1533 = false;
        }
        if(_S1533)
        {
            _S1534 = b_7 == _S1541;
        }
        else
        {
            _S1534 = false;
        }
        if(_S1534)
        {
            bool _S1686 = ((&hit_4)->instance_index) != (_S1556.instance_index);
            if(_S1686)
            {
                _S1535 = true;
            }
            else
            {
                _S1535 = ((&hit_4)->triangle_index) != (_S1556.triangle_index);
            }
        }
        else
        {
            _S1535 = false;
        }
        if(_S1535)
        {
            return _S1538;
        }
        FKMedium _S1687 = Medium_x24init_0(_S1537, _S1537, 0.0f);
        BSDFMaterial _S1688 = Material_x24init_0(_S1537, _S1537, 0.0f, 0.0f, 0.0f, 0.0f, _S1537, throughput_4, 1.0f, _S1537, _S1537, 0.5f, 0.0f, 0.0f, _S1537, 0.0f, _S1537, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, throughput_4, _S1537);
        FKMedium _S1689 = _S1687;
        FKSurface _S1690 = Surface_x24init_0(_S1537, _S1537, 0.0f, &_S1688, false, 0U, 1.0f, false, &_S1689, 4294967295U, _S1537, 0U, 0U);
        FKSurface surface_12 = _S1690;
        bool _S1691 = !_S1532;
        bool scatter_2;
        bool is_inside_6;
        float3  throughput_5;
        float3  front_n_0;
        float geometry_density_0;
        if(_S1691)
        {
            uint _S1692 = noiseAddress(_S1567, b_7);
            uint _S1693 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            FKSurface _S1694 = (fcptSurfaceAtPath((hit_4), ((&ray_3)->origin), (_S1692), (width_3), (layer_1), (b_7), (_S1693), ((&ray_3)->unit_direction), (raster_1)));
            surface_12 = _S1694;
            float3  _S1695 = (&(&surface_12)->material)->emissive;
            float3  _S1696 = _slang_select(passes_0, _S1537,_S1695);
            (&(&surface_12)->material)->emissive = _S1696;
            uint _S1697 = noiseAddress(_S1567, b_7);
            Random _S1698 = draw(_S1697, 9U);
            FKSurface _S1699 = surface_12;
            FKSurface _S1700 = uncovered_0(&_S1699, _S1698.value);
            surface_12 = _S1700;
            float3  _S1701 = (&surface_12)->smooth_n;
            float _S1702 = facingSign((&(&surface_12)->material)->transmission, (&surface_12)->geometry_n, (&ray_3)->unit_direction);
            bool _S1703 = _S1702 < 0.0f;
            bool _S1704 = ((&(&surface_12)->material)->transmission) > 0.0f;
            if(_S1704)
            {
                bool _S1705 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_12)->geometry_n);
                scatter_2 = _S1705;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1706 = surface_12;
            FKSurface _S1707 = facingRay_0(&_S1706, (&ray_3)->unit_direction);
            surface_12 = _S1707;
            if(passes_0)
            {
                bool _S1708 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_12)->geometry_n);
                is_inside_6 = _S1708;
            }
            else
            {
                is_inside_6 = scatter_2;
            }
            if(is_inside_6)
            {
                float _S1709 = (&hit_4)->distance;
                float3  _S1710 = (&(&surface_12)->material)->absorption;
                float _S1711 = upsample((&(&surface_12)->material)->absorption, wavelength_13);
                float3  _S1712 = make_float3 (_S1711);
                bool _S1713 = wavelength_13 > 0.0f;
                float3  _S1714 = _slang_select(_S1713, _S1712,_S1710);
                float3  _S1715 = beerLambert(_S1709, _S1714);
                float3  _S1716 = throughput_3 * _S1715;
                throughput_5 = _S1716;
            }
            else
            {
                throughput_5 = throughput_3;
            }
            bool _S1717 = !(&surface_12)->skip;
            float geometry_density_1 = (F32_abs((dot_0((&surface_12)->geometry_n, (&ray_3)->unit_direction)))) / ((&hit_4)->distance * (&hit_4)->distance);
            bool _S1718 = b_7 == _S1683;
            if(_S1718)
            {
                float _S1719 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1719;
            }
            else
            {
                geometry_density_0 = threshold_0;
            }
            float _S1720 = geometry_density_0;
            scatter_2 = _S1717;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S1720;
            front_n_0 = _S1701;
            turned_1 = _S1703;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            throughput_5 = throughput_3;
            front_n_0 = _S1537;
            is_inside_6 = is_inside_5;
        }
        bool _S1721;
        if(scatter_2)
        {
            _S1721 = (&prev_1)->rough;
        }
        else
        {
            _S1721 = false;
        }
        bool _S1722;
        if(_S1721)
        {
            _S1722 = ((&prev_1)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S1722 = false;
        }
        float _S1723 = dot_0((&surface_12)->smooth_n, - (&ray_3)->unit_direction);
        bool _S1724 = (fcptDispersionUsed());
        bool _S1725;
        if(_S1724)
        {
            _S1725 = wavelength_13 == 0.0f;
        }
        else
        {
            _S1725 = false;
        }
        bool _S1726;
        if(_S1725)
        {
            _S1726 = scatter_2;
        }
        else
        {
            _S1726 = false;
        }
        bool _S1727;
        if(_S1726)
        {
            bool _S1728 = dispersive((&surface_12)->material);
            _S1727 = _S1728;
        }
        else
        {
            _S1727 = false;
        }
        float3  throughput_6;
        if(_S1727)
        {
            uint _S1729 = stream(_S1567, 512U);
            Random _S1730 = pcg(_S1729);
            uint _S1731 = extractBits_0(_S1539, 25U, 7U);
            float _S1732 = (float(_S1731) + _S1730.value) / 128.0f;
            uint _S1733 = extractBits_0(_S1539, 24U, 1U);
            bool _S1734 = _S1733 == 1U;
            float _S1735 = _slang_select(_S1734, _S1732,_S1730.value);
            float2  _S1736 = sampleWavelength(_S1735);
            float wavelength_14 = _S1736.x;
            float3  _S1737 = wavelengthWeights(wavelength_14);
            float3  _S1738 = _S1737 / make_float3 (_S1736.y);
            float _S1739 = upsample(throughput_5, wavelength_14);
            float3  _S1740 = make_float3 (_S1739);
            float _S1741 = upsample(scatter_in_0, wavelength_14);
            float3  _S1742 = make_float3 (_S1741);
            scatter_in_0 = _S1742;
            float _S1743 = upsample(extinction_in_0, wavelength_14);
            float3  _S1744 = make_float3 (_S1743);
            extinction_in_0 = _S1744;
            wavelength_13 = wavelength_14;
            throughput_6 = _S1740;
            spectral_weight_1 = _S1738;
        }
        else
        {
            throughput_6 = throughput_5;
        }
        BSDFMaterial _S1745 = pathMaterial((&surface_12)->material, wavelength_13);
        bool _S1746 = (fcptHairUsed());
        bool _S1747;
        if(_S1746)
        {
            _S1747 = (dot_0((&surface_12)->hair, (&surface_12)->hair)) > 0.0f;
        }
        else
        {
            _S1747 = false;
        }
        bool _S1748;
        if(_S1747)
        {
            _S1748 = true;
        }
        else
        {
            BSDFMaterial _S1749 = _S1745;
            bool _S1750 = isTranslucent_0(&_S1749);
            _S1748 = _S1750;
        }
        bool _S1751;
        if(_S1748)
        {
            _S1751 = true;
        }
        else
        {
            bool _S1752 = (_S1745.transmission) > 0.0f;
            if(_S1752)
            {
                uint _S1753 = (fcptLayers((hit_4)));
                _S1751 = _S1753 == 1U;
            }
            else
            {
                _S1751 = false;
            }
        }
        float2  _S1754 = wavelengthEta(_S1745, _S1723, wavelength_13);
        Facets facets_6;
        if(_S1747)
        {
            facets_6 = Facets_x24init_0(_S1537, _S1537);
        }
        else
        {
            Facets _S1755 = drawFacets((&ray_3)->unit_direction, (&surface_12)->smooth_n, _S1745, (&surface_12)->random_state);
            facets_6 = _S1755;
        }
        bool _S1756 = ((&surface_12)->closure_count) >= 2U;
        bool nee_1;
        if(scatter_2)
        {
            uint _S1757 = (fcptMaxBounces());
            nee_1 = b_7 <= _S1757;
        }
        else
        {
            nee_1 = false;
        }
        bool _S1758;
        if(nee_1)
        {
            _S1758 = _S1756;
        }
        else
        {
            _S1758 = false;
        }
        bool nee_2;
        if(_S1758)
        {
            bool _S1759 = closuresNEE((&surface_12)->closure_offset, (&surface_12)->closure_count, wavelength_13, _S1723, _S1754.x, _S1754.y);
            nee_2 = _S1759;
        }
        else
        {
            if(nee_1)
            {
                bool _S1760 = neeDecision(_S1745, _S1723, _S1754.x, _S1754.y);
                nee_2 = _S1760;
            }
            else
            {
                nee_2 = nee_1;
            }
        }
        bool _S1761;
        if(passes_0)
        {
            _S1761 = true;
        }
        else
        {
            _S1761 = layer_1 != 0U;
        }
        bool nee_3;
        if(_S1761)
        {
            nee_3 = false;
        }
        else
        {
            nee_3 = nee_2;
        }
        float3  _S1762 = emitted_0(_S1745.emissive, (&ray_3)->unit_direction, front_n_0);
        float3  emission_0;
        if(_S1532)
        {
            uint _S1763 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            float3  _S1764 = (fcptCalculatePointLightContrib(((&hit_4)->instance_index), ((&ray_3)->unit_direction), (b_7), (_S1763), ((&hit_4)->distance)));
            emission_0 = _S1764;
        }
        else
        {
            emission_0 = _S1762;
        }
        bool _S1765 = !replay_2;
        bool _S1766;
        if(_S1765)
        {
            _S1766 = true;
        }
        else
        {
            _S1766 = b_7 >= _S1555;
        }
        bool _S1767;
        if(_S1766)
        {
            float _S1768 = rgb_to_greyscale(emission_0);
            _S1767 = _S1768 > 0.0f;
        }
        else
        {
            _S1767 = false;
        }
        float3  emission_1;
        if(_S1767)
        {
            NEEVertex _S1769 = nee_vertex_1;
            FKHit _S1770 = hit_4;
            float _S1771 = emissionWeight_0(&_S1769, &_S1770, (&ray_3)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1771);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1772;
        if(replay_2)
        {
            _S1772 = _S1542 == 1U;
        }
        else
        {
            _S1772 = false;
        }
        bool _S1773;
        if(_S1772)
        {
            _S1773 = b_7 > _S1541;
        }
        else
        {
            _S1773 = false;
        }
        bool _S1774;
        if(_S1773)
        {
            _S1774 = b_7 == _S1540;
        }
        else
        {
            _S1774 = false;
        }
        bool _S1775;
        if(_S1774)
        {
            bool _S1776 = _S1543 == 1U;
            if(_S1776)
            {
                _S1775 = true;
            }
            else
            {
                _S1775 = _S1543 == 2U;
            }
        }
        else
        {
            _S1775 = false;
        }
        if(_S1775)
        {
            bool _S1777 = _S1532 != (_S1543 == 2U);
            if(_S1777)
            {
                return _S1538;
            }
            float3  _S1778 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_13);
            return Shift_x24init_0(_S1778 / make_float3 (r_9->jac), density_6 / r_9->jac);
        }
        uint _S1779 = extractBits_0((&chain_1)->path, 10U, 2U);
        bool _S1780 = _S1779 == 1U;
        Reservoir here_0 = chain_1;
        uint _S1781 = insertBits_0(_S1569, b_7, 5U, 5U);
        uint _S1782 = insertBits_0(_S1781, 1U, 10U, 2U);
        uint _S1783 = insertBits_0(_S1782, (&prev_1)->lobe, 15U, 3U);
        bool _S1784 = (&prev_1)->inside;
        uint _S1785 = _slang_select(_S1784, 1U,0U);
        uint _S1786 = insertBits_0(_S1783, _S1785, 22U, 1U);
        (&here_0)->path = _S1786;
        uint _S1787 = (&here_0)->path;
        bool _S1788 = wavelength_13 > 0.0f;
        uint _S1789 = _slang_select(_S1788, 1U,0U);
        uint _S1790 = insertBits_0(_S1787, _S1789, 23U, 1U);
        (&here_0)->path = _S1790;
        float _S1791 = (&prev_1)->pdf * geometry_density_0;
        (&here_0)->jac = _S1791;
        fcptWithReservoirHit((&here_0), (&hit_4));
        bool _S1792;
        if(replay_2)
        {
            _S1792 = _S1542 == 1U;
        }
        else
        {
            _S1792 = false;
        }
        bool _S1793;
        if(_S1792)
        {
            _S1793 = b_7 == _S1541;
        }
        else
        {
            _S1793 = false;
        }
        bool _S1794 = b_7 == _S1555;
        bool _S1795;
        if(_S1794)
        {
            bool _S1796 = !scatter_2;
            if(_S1796)
            {
                _S1795 = true;
            }
            else
            {
                bool _S1797 = _S1542 != 1U;
                if(_S1797)
                {
                    _S1795 = _S1542 != 3U;
                }
                else
                {
                    _S1795 = false;
                }
            }
        }
        else
        {
            _S1795 = false;
        }
        bool _S1798;
        if(_S1795)
        {
            _S1798 = _S1542 == 2U;
        }
        else
        {
            _S1798 = false;
        }
        bool _S1799;
        if(_S1798)
        {
            _S1799 = !_S1722;
        }
        else
        {
            _S1799 = false;
        }
        bool _S1800;
        if(_S1799)
        {
            _S1800 = _S1543 != 4U;
        }
        else
        {
            _S1800 = false;
        }
        bool _S1801 = _S1541 == _S1540;
        bool _S1802;
        if(_S1801)
        {
            _S1802 = _S1543 == 0U;
        }
        else
        {
            _S1802 = false;
        }
        bool _S1803;
        if(_S1802)
        {
            _S1803 = ((&hit_4)->instance_index) == (_S1556.instance_index);
        }
        else
        {
            _S1803 = false;
        }
        bool _S1804;
        if(_S1803)
        {
            _S1804 = ((&hit_4)->triangle_index) == (_S1556.triangle_index);
        }
        else
        {
            _S1804 = false;
        }
        bool _S1805;
        if(_S1804)
        {
            _S1805 = _S1722;
        }
        else
        {
            _S1805 = false;
        }
        bool _S1806 = _slang_select(_S1793, _S1805,_S1800);
        bool _S1807;
        if(nee_3)
        {
            _S1807 = _slang_select(replay_2, _S1806,scatter_2);
        }
        else
        {
            _S1807 = false;
        }
        TreeSample _S1808 = TreeSample_x24init_0(_S1537, _S1537, 0.0f, 0U);
        uint2  _S1809 = make_uint2 (0U);
        float2  _S1810 = make_float2 (0.0f);
        FKHit _S1811 = Hit_x24init_0(_S1810, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1812 = _S1811;
        ShadowContext _S1813 = ShadowContext_x24init_0(_S1537, _S1537, _S1809, _S1537, 0U, 0U, false, 0.0f, 0.0f, &_S1812, false);
        bool _S1814;
        if(nee_3)
        {
            _S1814 = _S1766;
        }
        else
        {
            _S1814 = false;
        }
        ShadowContext context_5;
        if(_S1814)
        {
            uint _S1815 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            FKMedium _S1816 = (fcptOutsideMedium((hit_4)));
            FKSurface _S1817 = surface_12;
            FKHit _S1818 = hit_4;
            FKMedium _S1819 = _S1816;
            ShadowContext _S1820 = shadowContext_0(&_S1817, turned_1, extinction_in_0, filling_2, (&ray_3)->unit_direction, b_7, _S1815, (&hit_4)->distance, width_3, &_S1818, _S1747, &_S1819);
            context_5 = _S1820;
        }
        else
        {
            context_5 = _S1813;
        }
        float3  throughput_7;
        float3  lit_0;
        TreeSample light_4;
        if(_S1807)
        {
            float3  _S1821 = (&ray_3)->origin;
            if(_S1747)
            {
                throughput_7 = _S1537;
            }
            else
            {
                throughput_7 = (&surface_12)->smooth_n;
            }
            uint _S1822 = noiseAddress(_S1567, b_7);
            ShadowContext _S1823 = context_5;
            TreeSample _S1824 = sampleLightTree_0(_S1821, throughput_7, (&surface_12)->geometry_n, (&surface_12)->geometry_offset, _S1751, _S1822, &_S1823);
            bool _S1825 = any_1((_S1824.radiance) != _S1537);
            if(_S1825)
            {
                uint _S1826 = (fcptMaxBounces());
                bool _S1827 = b_7 < _S1826;
                if(_S1756)
                {
                    if(_S1747)
                    {
                        FKSurface _S1828 = surface_12;
                        TreeSample _S1829 = _S1824;
                        float3  _S1830 = hairLight_0(&_S1828, (&ray_3)->unit_direction, &_S1829, _S1827);
                        lit_0 = _S1830;
                    }
                    else
                    {
                        TreeSample _S1831 = _S1824;
                        FKSurface _S1832 = surface_12;
                        float3  _S1833 = closuresLight_0((&ray_3)->unit_direction, &_S1831, &_S1832, wavelength_13, _S1754, _S1827);
                        lit_0 = _S1833;
                    }
                }
                else
                {
                    if(_S1747)
                    {
                        FKSurface _S1834 = surface_12;
                        TreeSample _S1835 = _S1824;
                        float3  _S1836 = hairLight_0(&_S1834, (&ray_3)->unit_direction, &_S1835, _S1827);
                        lit_0 = _S1836;
                    }
                    else
                    {
                        float _S1837 = _S1754.x;
                        float _S1838 = _S1754.y;
                        TreeSample _S1839 = _S1824;
                        BSDFMaterial _S1840 = _S1745;
                        Facets _S1841 = facets_6;
                        float3  _S1842 = lightBSDF_0((&ray_3)->unit_direction, &_S1839, (&surface_12)->smooth_n, (&surface_12)->geometry_n, &_S1840, _S1837, _S1838, _S1827, &_S1841);
                        lit_0 = _S1842;
                    }
                }
            }
            else
            {
                lit_0 = _S1537;
            }
            light_4 = _S1824;
        }
        else
        {
            light_4 = _S1808;
            lit_0 = _S1537;
        }
        bool _S1843;
        bool viewed_1;
        bool refracted_8;
        bool wrong_side_0;
        bool _S1844;
        bool _S1845;
        float density_8;
        if(_S1793)
        {
            bool _S1846 = !_S1722;
            if(_S1846)
            {
                return _S1538;
            }
            uint _S1847 = extractBits_0(_S1539, 23U, 1U);
            bool _S1848 = _S1788 != (_S1847 == 1U);
            if(_S1848)
            {
                return _S1538;
            }
            float3  throughput_8 = throughput_6 * make_float3 (geometry_density_0);
            float density_9 = density_6 * geometry_density_0;
            if(_S1801)
            {
                _S1843 = _S1543 == 1U;
            }
            else
            {
                _S1843 = false;
            }
            if(_S1843)
            {
                float3  _S1849 = pathColor(throughput_8 * emission_1, spectral_weight_1, wavelength_13);
                return Shift_x24init_0(_S1849 / make_float3 (r_9->jac), density_9 / r_9->jac);
            }
            if(_S1801)
            {
                viewed_1 = _S1543 == 0U;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                bool _S1850 = !nee_3;
                if(_S1850)
                {
                    passes_0 = true;
                }
                else
                {
                    float _S1851 = rgb_to_greyscale(light_4.radiance);
                    passes_0 = !(_S1851 > 0.0f);
                }
                if(passes_0)
                {
                    return _S1538;
                }
                float3  _S1852 = pathColor(throughput_8 * lit_0, spectral_weight_1, wavelength_13);
                return Shift_x24init_0(_S1852 / make_float3 (r_9->jac), density_9 / r_9->jac);
            }
            if(_S1801)
            {
                refracted_8 = _S1543 == 4U;
            }
            else
            {
                refracted_8 = false;
            }
            if(refracted_8)
            {
                bool _S1853 = !nee_3;
                if(_S1853)
                {
                    return _S1538;
                }
                if(_S1747)
                {
                    Facets _S1854 = drawFacets((&ray_3)->unit_direction, (&surface_12)->smooth_n, _S1745, (&surface_12)->random_state);
                    facets_6 = _S1854;
                }
                bool _S1855 = (fcptWorldReadsPath());
                if(_S1855)
                {
                    float3  _S1856 = r_9->dir;
                    float _S1857 = environmentPdf_0(r_9->dir);
                    FKSurface _S1858 = surface_12;
                    BSDFMaterial _S1859 = _S1745;
                    Facets _S1860 = facets_6;
                    FixedArray<float3 , 6>  terms_4;
                    FixedArray<float, 6>  pdfs_7;
                    float3  _S1861 = skyLobes_0((&ray_3)->unit_direction, _S1856, &_S1858, &_S1859, _S1754, is_inside_6, &_S1860, _S1857, &terms_4, &pdfs_7);
                    uint _S1862 = b_7 + 1U;
                    FixedArray<float3 , 6>  _S1863 = terms_4;
                    FixedArray<float, 6>  _S1864 = pdfs_7;
                    float3  _S1865 = skyColor_0(_S1856, &_S1863, &_S1864, _S1862);
                    float3  _S1866 = pathColor(throughput_8 * (_S1865 * r_9->radiance), spectral_weight_1, wavelength_13);
                    return Shift_x24init_0(_S1866 / make_float3 (r_9->jac), density_9 / r_9->jac);
                }
                float _S1867 = environmentPdf_0(r_9->dir);
                float3  _S1868 = skyBSDF((&ray_3)->unit_direction, r_9->dir, surface_12, _S1745, _S1754, is_inside_6, facets_6, _S1867);
                float3  _S1869 = pathColor(throughput_8 * _S1868 * r_9->radiance, spectral_weight_1, wavelength_13);
                return Shift_x24init_0(_S1869 / make_float3 (r_9->jac), density_9 / r_9->jac);
            }
            uint _S1870 = extractBits_0(_S1539, 21U, 1U);
            bool _S1871 = nee_3 != (_S1870 == 1U);
            if(_S1871)
            {
                return _S1538;
            }
            throughput_7 = throughput_8;
            density_8 = density_9;
        }
        else
        {
            if(replay_2)
            {
                _S1843 = _S1794;
            }
            else
            {
                _S1843 = false;
            }
            if(_S1843)
            {
                bool _S1872 = !scatter_2;
                if(_S1872)
                {
                    viewed_1 = true;
                }
                else
                {
                    bool _S1873 = _S1542 != 1U;
                    if(_S1873)
                    {
                        viewed_1 = _S1542 != 3U;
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
                bool _S1874 = _S1542 == 2U;
                if(_S1874)
                {
                    passes_0 = nee_3;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1722;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1543 == 4U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    if(_S1747)
                    {
                        return _S1538;
                    }
                    uint _S1875 = noiseAddress(_S1567, b_7);
                    FKRay _S1876 = ray_3;
                    FKSurface _S1877 = surface_12;
                    Facets _S1878 = facets_6;
                    ShadowContext _S1879 = context_5;
                    SkySample _S1880 = sampleSky_0(&_S1876, &_S1877, wavelength_13, _S1754, is_inside_6, _S1875, &_S1878, &_S1879);
                    float3  _S1881 = pathColor(throughput_6 * _S1880.color, spectral_weight_1, wavelength_13);
                    return Shift_x24init_0(_S1881, 1.0f);
                }
                if(_S1874)
                {
                    passes_0 = nee_3;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1722;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float _S1882 = rgb_to_greyscale(light_4.radiance);
                    bool _S1883 = !(_S1882 > 0.0f);
                    if(_S1883)
                    {
                        return _S1538;
                    }
                    float3  _S1884 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_13);
                    return Shift_x24init_0(_S1884, 1.0f);
                }
                if(_S1554)
                {
                    passes_0 = _S1543 == 2U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1532;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float3  _S1885 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_13);
                    return Shift_x24init_0(_S1885, 1.0f);
                }
                if(_S1554)
                {
                    passes_0 = _S1543 == 1U;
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
                    passes_0 = !_S1722;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float3  _S1886 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_13);
                    return Shift_x24init_0(_S1886, 1.0f);
                }
                return _S1538;
            }
            else
            {
                if(_S1765)
                {
                    refracted_8 = scatter_2;
                }
                else
                {
                    refracted_8 = false;
                }
                if(refracted_8)
                {
                    bool _S1887 = b_7 > 0U;
                    if(_S1887)
                    {
                        Reservoir candidate_5 = chain_1;
                        if(_S1780)
                        {
                            float3  _S1888 = safeDivide(throughput_6 * emission_1, chain_throughput_1);
                            (&candidate_5)->radiance = _S1888;
                        }
                        else
                        {
                            if(_S1722)
                            {
                                candidate_5 = here_0;
                            }
                        }
                        float3  _S1889 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_13);
                        Reservoir _S1890 = withEnd(candidate_5, 1U, b_7, _S1889);
                        offer(sel_8, _S1890, _S1889 * make_float3 (scale_4) / make_float3 (density_6));
                    }
                    else
                    {
                        float3  _S1891 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_13);
                        float3  _S1892 = sel_8->glow + _S1891;
                        sel_8->glow = _S1892;
                    }
                    if(nee_3)
                    {
                        float3  _S1893 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_13);
                        Reservoir candidate_6 = chain_1;
                        if(_S1780)
                        {
                            float3  _S1894 = safeDivide(_S1893, chain_throughput_1);
                            (&candidate_6)->radiance = _S1894;
                        }
                        else
                        {
                            if(_S1722)
                            {
                                candidate_6 = here_0;
                                uint _S1895 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S1895;
                                (&candidate_6)->dir = light_4.dir;
                                (&candidate_6)->radiance = light_4.radiance;
                            }
                            else
                            {
                                uint _S1896 = insertBits_0(_S1569, b_7 + 1U, 5U, 5U);
                                uint _S1897 = insertBits_0(_S1896, 2U, 10U, 2U);
                                (&candidate_6)->path = _S1897;
                            }
                        }
                        Reservoir _S1898 = withEnd(candidate_6, 0U, b_7, _S1893);
                        offer(sel_8, _S1898, _S1893 * make_float3 (scale_4) / make_float3 (density_6));
                    }
                    if(nee_3)
                    {
                        if(_S1747)
                        {
                            wrong_side_0 = false;
                        }
                        else
                        {
                            bool _S1899 = environmentMapped_0();
                            wrong_side_0 = _S1899;
                        }
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        uint _S1900 = (fcptMaxBounces());
                        _S1844 = b_7 < _S1900;
                    }
                    else
                    {
                        _S1844 = false;
                    }
                    if(_S1844)
                    {
                        _S1845 = !_S1756;
                    }
                    else
                    {
                        _S1845 = false;
                    }
                    if(_S1845)
                    {
                        uint _S1901 = noiseAddress(_S1567, b_7);
                        FKRay _S1902 = ray_3;
                        FKSurface _S1903 = surface_12;
                        Facets _S1904 = facets_6;
                        ShadowContext _S1905 = context_5;
                        SkySample _S1906 = sampleSky_0(&_S1902, &_S1903, wavelength_13, _S1754, is_inside_6, _S1901, &_S1904, &_S1905);
                        float3  _S1907 = pathColor(throughput_6 * _S1906.color, spectral_weight_1, wavelength_13);
                        Reservoir candidate_7 = chain_1;
                        if(_S1780)
                        {
                            float3  _S1908 = safeDivide(_S1907, chain_throughput_1);
                            (&candidate_7)->radiance = _S1908;
                        }
                        else
                        {
                            if(_S1722)
                            {
                                candidate_7 = here_0;
                                uint _S1909 = insertBits_0((&candidate_7)->path, 1U, 21U, 1U);
                                (&candidate_7)->path = _S1909;
                                (&candidate_7)->dir = _S1906.dir;
                                (&candidate_7)->radiance = _S1906.radiance;
                            }
                            else
                            {
                                uint _S1910 = insertBits_0(_S1569, b_7 + 1U, 5U, 5U);
                                uint _S1911 = insertBits_0(_S1910, 2U, 10U, 2U);
                                (&candidate_7)->path = _S1911;
                            }
                        }
                        Reservoir _S1912 = withEnd(candidate_7, 4U, b_7, _S1907);
                        offer(sel_8, _S1912, _S1907 * make_float3 (scale_4) / make_float3 (density_6));
                    }
                }
            }
            throughput_7 = throughput_6;
            density_8 = density_6;
        }
        if(scatter_2)
        {
            uint _S1913 = (fcptMaxBounces());
            _S1843 = b_7 <= _S1913;
        }
        else
        {
            _S1843 = false;
        }
        bool _S1914;
        bool _S1915;
        bool _S1916;
        bool straight_0;
        bool _S1917;
        bool _S1918;
        bool _S1919;
        bool _S1920;
        bool _S1921;
        bool _S1922;
        bool _S1923;
        bool _S1924;
        bool _S1925;
        bool _S1926;
        bool _S1927;
        bool _S1928;
        bool _S1929;
        bool _S1930;
        bool _S1931;
        bool _S1932;
        bool _S1933;
        bool _S1934;
        uint b_10;
        float3  throughput_9;
        float3  f_13;
        float3  throughput_10;
        float3  throughput_11;
        float density_10;
        float sky_pdf_3;
        float spread_4;
        if(_S1843)
        {
            if(replay_2)
            {
                viewed_1 = _S1794;
            }
            else
            {
                viewed_1 = false;
            }
            uint _S1935 = extractBits_0(_S1539, 15U, 3U);
            uint _S1936 = extractBits_0(_S1539, 18U, 3U);
            uint _S1937 = _slang_select(_S1793, _S1936,_S1935);
            float3  _S1938 = r_9->dir;
            bool refracted_9 = _S1937 == 1U;
            SampleBSDF _S1939 = SampleBSDF_x24init_0(_S1537, _S1537, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_5 = _S1939;
            if(viewed_1)
            {
                uint _S1940 = extractBits_0(_S1539, 22U, 1U);
                bool _S1941 = is_inside_6 != (_S1940 == 1U);
                if(_S1941)
                {
                    return _S1538;
                }
                bool _S1942 = _S1542 == 1U;
                if(_S1942)
                {
                    float3  _S1943 = (fcptHitPosition((_S1556)));
                    throughput_9 = _S1943;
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
                    BSDFMaterial _S1944 = _S1745;
                    bool _S1945 = isTranslucent_0(&_S1944);
                    if(_S1945)
                    {
                        refracted_8 = _S1937 == 0U;
                    }
                    else
                    {
                        refracted_8 = false;
                    }
                    if(refracted_8)
                    {
                        float3  _S1946 = (&surface_12)->smooth_n;
                        float3  _S1947 = throughput_9 - (&ray_3)->origin;
                        float3  _S1948 = _slang_select(_S1942, _S1947,_S1938);
                        wrong_side_0 = (dot_0(_S1946, _S1948) * _S1723) < 0.0f;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    refracted_8 = wrong_side_0;
                }
                if(_S1942)
                {
                    float3  _S1949 = (&ray_3)->origin;
                    float _S1950 = (&surface_12)->geometry_offset;
                    float3  _S1951 = (&surface_12)->smooth_n;
                    float3  _S1952 = - (&surface_12)->smooth_n;
                    bool _S1953 = is_inside_6 != refracted_8;
                    float3  _S1954 = _slang_select(_S1953, _S1952,_S1951);
                    float3  _S1955 = throughput_9 - (_S1949 + make_float3 (_S1950) * _S1954);
                    float3  _S1956 = ((((_S1955)) * make_float3(rnorm3df(((_S1955)).x, ((_S1955)).y, ((_S1955)).z))));
                    f_13 = _S1956;
                }
                else
                {
                    f_13 = _S1938;
                }
                if(_S1747)
                {
                    wrong_side_0 = false;
                }
                else
                {
                    bool _S1957 = wrongSide_0(is_inside_6, refracted_8, f_13, (&surface_12)->geometry_n);
                    wrong_side_0 = _S1957;
                }
                if(wrong_side_0)
                {
                    return _S1538;
                }
                float3  _S1958 = throughput_9;
                throughput_9 = f_13;
                b_10 = _S1937;
                wrong_side_0 = false;
                f_13 = _S1958;
            }
            else
            {
                bool _S1959 = !_S1793;
                if(_S1959)
                {
                    SampleBSDF bsdf_sampled_0;
                    SampleBSDF _S1960;
                    if(_S1756)
                    {
                        if(_S1747)
                        {
                            SampleBSDF _S1961 = (fcptSampleHair(((&surface_12)->hair), (_S1745.albedo), (_S1745.specular_tint), ((&ray_3)->unit_direction), ((&surface_12)->random_state)));
                            _S1960 = _S1961;
                        }
                        else
                        {
                            SampleBSDF _S1962 = sampleClosures((&ray_3)->unit_direction, (&surface_12)->smooth_n, (&surface_12)->closure_offset, (&surface_12)->closure_count, wavelength_13, _S1754.x, _S1754.y, (&surface_12)->random_state);
                            _S1960 = _S1962;
                        }
                        bsdf_sampled_0 = _S1960;
                    }
                    else
                    {
                        if(_S1747)
                        {
                            SampleBSDF _S1963 = (fcptSampleHair(((&surface_12)->hair), (_S1745.albedo), (_S1745.specular_tint), ((&ray_3)->unit_direction), ((&surface_12)->random_state)));
                            _S1960 = _S1963;
                        }
                        else
                        {
                            SampleBSDF _S1964 = sampleBSDF((&ray_3)->unit_direction, (&surface_12)->smooth_n, _S1745, _S1754.x, _S1754.y, facets_6, (&surface_12)->random_state, _S1810);
                            _S1960 = _S1964;
                        }
                        bsdf_sampled_0 = _S1960;
                    }
                    if(_S1747)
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
                            return _S1538;
                        }
                        break;
                    }
                    if(_S1747)
                    {
                        wrong_side_0 = false;
                    }
                    else
                    {
                        bool _S1965 = wrongSide_0(is_inside_6, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, (&surface_12)->geometry_n);
                        wrong_side_0 = _S1965;
                    }
                    if(wrong_side_0)
                    {
                        _S1844 = (_S1745.transmission) > 0.0f;
                    }
                    else
                    {
                        _S1844 = false;
                    }
                    if(_S1844)
                    {
                        float _S1966 = _S1754.x;
                        float _S1967 = _S1754.y;
                        Facets _S1968 = drawFacets((&bsdf_sampled_0)->unit_direction, (&surface_12)->geometry_n, _S1745, (&bsdf_sampled_0)->random_state);
                        SampleBSDF _S1969 = sampleBSDF((&bsdf_sampled_0)->unit_direction, (&surface_12)->geometry_n, _S1745, _S1966, _S1967, _S1968, (&bsdf_sampled_0)->random_state, _S1810);
                        (&bsdf_sampled_0)->unit_direction = _S1969.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S1969.refracted;
                        (&bsdf_sampled_0)->throughput = _S1969.throughput;
                        (&bsdf_sampled_0)->lobe = _S1969.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S1970 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, (&surface_12)->geometry_n)) * (&surface_12)->geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S1970;
                        }
                    }
                    uint _S1971 = (&bsdf_sampled_0)->lobe;
                    float3  _S1972 = (&bsdf_sampled_0)->unit_direction;
                    bool _S1973 = (&bsdf_sampled_0)->refracted;
                    lobe_5 = bsdf_sampled_0;
                    float _S1974 = (&bsdf_sampled_0)->pdf;
                    float _S1975 = _slang_select(wrong_side_0, 0.0f,_S1974);
                    (&lobe_5)->pdf = _S1975;
                    throughput_9 = _S1972;
                    b_10 = _S1971;
                    refracted_8 = _S1973;
                }
                else
                {
                    throughput_9 = _S1938;
                    b_10 = _S1937;
                    wrong_side_0 = false;
                    refracted_8 = refracted_9;
                }
                f_13 = reconnection_0;
            }
            if(viewed_1)
            {
                _S1844 = true;
            }
            else
            {
                _S1844 = _S1793;
            }
            if(_S1844)
            {
                if(_S1747)
                {
                    SampleBSDF _S1976 = (fcptConnectHair(((&surface_12)->hair), (_S1745.albedo), (_S1745.specular_tint), ((&ray_3)->unit_direction), (throughput_9)));
                    lobe_5 = _S1976;
                }
                else
                {
                    float3  _S1977 = (&ray_3)->unit_direction;
                    float3  _S1978 = negate_0(_S1977);
                    float _S1979 = sign_0(_S1723);
                    float3  _S1980 = (&surface_12)->smooth_n * make_float3 (_S1979);
                    float _S1981 = dot_0(_S1980, throughput_9);
                    float _S1982 = _S1745.roughness;
                    float _S1983 = _S1982 * _S1982;
                    AnisotropicFrame _S1984 = anisotropicFrame(_S1745, _S1980);
                    SheenProfile _S1985 = sheenProfile(_S1978, _S1980, _S1745);
                    CoatFrame _S1986 = coatFrame(_S1745, _S1980);
                    float3  _S1987 = coatSeries(_S1986, _S1745);
                    float3  _S1988 = reflectedHalf(_S1977, throughput_9);
                    bool _S1989 = b_10 == 1U;
                    if(_S1989)
                    {
                        float3  _S1990 = refractedHalf(_S1977, throughput_9, (&surface_12)->smooth_n, _S1754.x, _S1754.y);
                        throughput_10 = _S1990;
                    }
                    else
                    {
                        throughput_10 = _S1988;
                    }
                    Facets _S1991 = facets_6;
                    float3  _S1992 = facets_6.coat_h;
                    bool _S1993 = (dot_0(_S1992, _S1992)) > 0.0f;
                    float3  _S1994 = _slang_select(_S1993, _S1988,_S1537);
                    float _S1995 = _S1754.x;
                    float _S1996 = _S1754.y;
                    Weights _S1997 = lobeWeights(_S1977, _S1978, _S1980, facets_6.h, _S1991.coat_h, throughput_10, _S1994, _S1984, _S1985, _S1986, _S1987, _S1745, _S1995, _S1996);
                    switch(b_10)
                    {
                    case 0U:
                        {
                            float _S1998 = diffusePDF(_S1981, (F32_abs((_S1723))), _S1745, _S1997);
                            float3  _S1999 = diffuseBSDF(throughput_9, _S1980, _S1745, _S1997);
                            density_10 = _S1998;
                            throughput_11 = _S1999;
                            break;
                        }
                    case 1U:
                        {
                            float _S2000 = dot_0(throughput_9, throughput_10);
                            float _S2001 = vndfPDF(_S1978, throughput_10, _S1980, (F32_abs((_S1723))), _S1983, _S1984, _S1997.v_dot_h);
                            float _S2002 = refractPDF(_S2000, _S2001, _S1997, _S1995, _S1996);
                            float _S2003 = maskingG1(throughput_9, _S1980, -1.0f, _S1983, _S1984);
                            float3  _S2004 = refractBSDF(_S2003, _S1745, _S1997);
                            density_10 = _S2002;
                            throughput_11 = _S2004;
                            break;
                        }
                    case 4U:
                        {
                            float _S2005 = sheenVelvetPDF(_S1981, (F32_abs((_S1723))), _S1997);
                            float3  _S2006 = sheenVelvetBSDF(throughput_9, _S1978, _S1988, _S1980, _S1745, _S1997);
                            density_10 = _S2005;
                            throughput_11 = _S2006;
                            break;
                        }
                    case 5U:
                        {
                            float _S2007 = coatPDF(_S1978, _S1994, _S1986, _S1997);
                            float3  _S2008 = coatBSDF(_S1997);
                            density_10 = _S2007;
                            throughput_11 = _S2008;
                            break;
                        }
                    case 6U:
                        {
                            ToonProfile _S2009 = toonProfile(_S1978, _S1980, _S1745);
                            float _S2010 = toonPDF(throughput_9, _S1980, _S2009, _S1997);
                            float3  _S2011 = toonBSDF(throughput_9, _S1980, _S2009, _S1997);
                            density_10 = _S2010;
                            throughput_11 = _S2011;
                            break;
                        }
                    default:
                        {
                            float _S2012 = vndfPDF(_S1978, throughput_10, _S1980, (F32_abs((_S1723))), _S1983, _S1984, _S1997.v_dot_h);
                            float _S2013 = reflectPDF(_S2012, _S1997);
                            float _S2014 = maskingG1(throughput_9, _S1980, 1.0f, _S1983, _S1984);
                            float3  _S2015 = reflectBSDF(_S2014, _S1997);
                            density_10 = _S2013;
                            throughput_11 = _S2015;
                            break;
                        }
                    }
                    bool _S2016 = density_10 > 0.0f;
                    if(_S2016)
                    {
                        SampleBSDF _S2017 = SampleBSDF_x24init_0(throughput_9, throughput_11, (&surface_12)->random_state, _S1989, b_10, density_10);
                        lobe_5 = _S2017;
                    }
                }
            }
            bool _S2018 = b_10 == 0U;
            if(_S2018)
            {
                _S1845 = true;
            }
            else
            {
                _S1845 = b_10 == 4U;
            }
            if(_S1845)
            {
                _S1914 = true;
            }
            else
            {
                _S1914 = b_10 == 6U;
            }
            bool _S2019 = b_10 == 5U;
            float _S2020 = _slang_select(_S2019, _S1745.coat_roughness,_S1745.roughness);
            if(_S1747)
            {
                _S1915 = false;
            }
            else
            {
                bool _S2021 = !_S1914;
                if(_S2021)
                {
                    bool _S2022 = _S2020 == 0.0f;
                    if(_S2022)
                    {
                        _S1915 = true;
                    }
                    else
                    {
                        bool _S2023 = b_10 == 1U;
                        if(_S2023)
                        {
                            _S1915 = (_S1754.x) == (_S1754.y);
                        }
                        else
                        {
                            _S1915 = false;
                        }
                    }
                }
                else
                {
                    _S1915 = false;
                }
            }
            bool _S2024 = !_S1747;
            if(_S2024)
            {
                _S1916 = b_10 == 1U;
            }
            else
            {
                _S1916 = false;
            }
            if(_S1916)
            {
                straight_0 = (_S1745.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_0)
            {
                _S1917 = _S2024;
            }
            else
            {
                _S1917 = false;
            }
            if(_S1917)
            {
                _S1918 = b_10 == 1U;
            }
            else
            {
                _S1918 = false;
            }
            if(_S1918)
            {
                _S1919 = (_S1754.x) == (_S1754.y);
            }
            else
            {
                _S1919 = false;
            }
            BSDFMaterial _S2025 = _S1745;
            bool _S2026 = isTranslucent_0(&_S2025);
            if(_S2026)
            {
                _S1920 = _S2018;
            }
            else
            {
                _S1920 = false;
            }
            if(_S1920)
            {
                _S1921 = (dot_0(throughput_9, (&surface_12)->geometry_n)) < 0.0f;
            }
            else
            {
                _S1921 = false;
            }
            if(nee_3)
            {
                _S1922 = !_S1915;
            }
            else
            {
                _S1922 = false;
            }
            if(_S1922)
            {
                _S1923 = !wrong_side_0;
            }
            else
            {
                _S1923 = false;
            }
            if(_S1923)
            {
                float _S2027 = (&lobe_5)->pdf;
                float3  _S2028 = (&ray_3)->origin;
                float3  _S2029 = (&surface_12)->smooth_n;
                float3  _S2030 = _slang_select(_S1751, _S1537,_S2029);
                float3  _S2031 = (&ray_3)->origin;
                float _S2032 = (&surface_12)->geometry_offset;
                float3  _S2033 = (&surface_12)->smooth_n;
                float3  _S2034 = - (&surface_12)->smooth_n;
                float3  _S2035 = _slang_select(_S1921, _S2034,_S2033);
                NEEVertex _S2036 = NEEVertex_x24init_0(false, _S2027, _S2028, _S2030, _S2031 + make_float3 (_S2032) * _S2035);
                nee_vertex_1 = _S2036;
            }
            else
            {
                if(_S1747)
                {
                    _S1924 = true;
                }
                else
                {
                    bool _S2037 = b_10 != 1U;
                    if(_S2037)
                    {
                        _S1924 = true;
                    }
                    else
                    {
                        _S1924 = (_S1754.x) != (_S1754.y);
                    }
                }
                if(_S1924)
                {
                    (&nee_vertex_1)->none = true;
                }
            }
            bool _S2038 = !_S1756;
            if(_S2038)
            {
                _S1924 = ((&lobe_5)->pdf) > 0.0f;
            }
            else
            {
                _S1924 = false;
            }
            if(_S1924)
            {
                if(_S1914)
                {
                    _S1925 = true;
                }
                else
                {
                    _S1925 = ((&lobe_5)->pdf * (&prev_1)->cos / ((&hit_4)->distance * (&hit_4)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S1925 = false;
            }
            if(_S2038)
            {
                _S1926 = ((&lobe_5)->pdf) > 0.0f;
            }
            else
            {
                _S1926 = false;
            }
            if(_S1926)
            {
                if(_S1914)
                {
                    _S1927 = true;
                }
                else
                {
                    _S1927 = _S2020 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1927 = false;
            }
            if(_S1793)
            {
                bool _S2039 = !_S1925;
                if(_S2039)
                {
                    return _S1538;
                }
                bool _S2040 = _S1543 != 1U;
                if(_S2040)
                {
                    _S1928 = _S1543 != 2U;
                }
                else
                {
                    _S1928 = false;
                }
                if(_S1928)
                {
                    if(_S1801)
                    {
                        passes_0 = _S1551;
                    }
                    else
                    {
                        passes_0 = false;
                    }
                    if(passes_0)
                    {
                        float _S2041 = (&lobe_5)->pdf;
                        float _S2042 = _slang_select(nee_3, _S2041,0.0f);
                        float _S2043 = escapeWeight_0(_S2042, _S1938);
                        density_10 = _S2043;
                    }
                    else
                    {
                        density_10 = 1.0f;
                    }
                    return Shift_x24init_0(throughput_7 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf)) * r_9->radiance * make_float3 (density_10) / make_float3 (r_9->jac), density_8 * (&lobe_5)->pdf / r_9->jac);
                }
                float3  _S2044 = throughput_7 * make_float3 ((&lobe_5)->pdf);
                float _S2045 = density_8 * (&lobe_5)->pdf;
                throughput_10 = _S2044;
                density_10 = _S2045;
            }
            else
            {
                throughput_10 = throughput_7;
                density_10 = density_8;
            }
            uint _S2046 = (fcptLayers((hit_4)));
            bool _S2047 = _S2046 > 1U;
            if(_S2047)
            {
                _S1928 = (b_10 == 1U) != passes_0;
            }
            else
            {
                _S1928 = false;
            }
            if(viewed_1)
            {
                _S1929 = _S1928;
            }
            else
            {
                _S1929 = false;
            }
            if(_S1929)
            {
                return _S1538;
            }
            if(replay_2)
            {
                _S1930 = b_7 <= _S1555;
            }
            else
            {
                _S1930 = false;
            }
            if(_S1930)
            {
                _S1931 = _S1722;
            }
            else
            {
                _S1931 = false;
            }
            if(_S1931)
            {
                _S1932 = _S1925;
            }
            else
            {
                _S1932 = false;
            }
            if(_S1932)
            {
                _S1933 = true;
            }
            else
            {
                if(viewed_1)
                {
                    _S1933 = !_S1927;
                }
                else
                {
                    _S1933 = false;
                }
            }
            if(_S1933)
            {
                return _S1538;
            }
            if(viewed_1)
            {
                float3  _S2048 = throughput_10 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf));
                float _S2049 = (&lobe_5)->pdf;
                throughput_11 = _S2048;
                sky_pdf_3 = _S2049;
            }
            else
            {
                float3  _S2050 = throughput_10 * max_0((&lobe_5)->throughput, _S1537);
                throughput_11 = _S2050;
                sky_pdf_3 = density_10;
            }
            if(_S1765)
            {
                _S1934 = !_S1780;
            }
            else
            {
                _S1934 = false;
            }
            bool _S2051;
            if(_S1934)
            {
                _S2051 = _S1722;
            }
            else
            {
                _S2051 = false;
            }
            bool _S2052;
            if(_S2051)
            {
                _S2052 = _S1925;
            }
            else
            {
                _S2052 = false;
            }
            float3  chain_throughput_2;
            if(_S2052)
            {
                chain_1 = here_0;
                uint _S2053 = insertBits_0((&chain_1)->path, b_10, 18U, 3U);
                uint _S2054 = _slang_select(nee_3, 1U,0U);
                uint _S2055 = insertBits_0(_S2053, _S2054, 21U, 1U);
                (&chain_1)->path = _S2055;
                float _S2056 = (&chain_1)->jac * (&lobe_5)->pdf;
                (&chain_1)->jac = _S2056;
                (&chain_1)->dir = throughput_9;
                chain_throughput_2 = throughput_11;
            }
            else
            {
                chain_throughput_2 = chain_throughput_1;
            }
            Vertex _S2057 = Vertex_x24init_0(_S1927, b_10, (&lobe_5)->pdf, (F32_abs((dot_0((&surface_12)->geometry_n, throughput_9)))), is_inside_6);
            prev_1 = _S2057;
            float _S2058 = (&lobe_5)->pdf;
            bool _S2059 = b_10 == 1U;
            bool _S2060;
            if(_S2059)
            {
                _S2060 = (_S1754.x) == (_S1754.y);
            }
            else
            {
                _S2060 = false;
            }
            float sky_pdf_4 = _slang_select(_S2060, sky_pdf_1,_S2058);
            float sky_pdf_5 = _slang_select(_S1756, 0.0f,sky_pdf_4);
            float _S2061 = _slang_select(_S1747, 0.0f,sky_pdf_5);
            float _S2062 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_5)->pdf))))), (3.14159274101257324f)));
            bool _S2063 = !_S1915;
            float _S2064 = _slang_select(_S2063, _S2062,0.0f);
            float _S2065 = spread_1 + _S2064;
            bool _S2066;
            if(refracted_8)
            {
                _S2066 = !_S1921;
            }
            else
            {
                _S2066 = false;
            }
            bool is_inside_7;
            if(_S2066)
            {
                bool _S2067 = !is_inside_6;
                is_inside_7 = _S2067;
            }
            else
            {
                is_inside_7 = is_inside_6;
            }
            FKSurface _S2068 = surface_12;
            bool _S2069 = boundsVolume_0(&_S2068);
            bool _S2070;
            if(_S2069)
            {
                _S2070 = !_S1928;
            }
            else
            {
                _S2070 = false;
            }
            if(_S2070)
            {
                FKSurface faced_2 = surface_12;
                float3  _S2071 = (&surface_12)->geometry_n;
                float3  _S2072 = - (&surface_12)->geometry_n;
                float3  _S2073 = _slang_select(turned_1, _S2072,_S2071);
                (&faced_2)->geometry_n = _S2073;
                FKMedium _S2074 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S2075 = (fcptOutsideMedium((hit_4)));
                FKSurface _S2076 = faced_2;
                FKMedium _S2077 = _S2074;
                FKMedium _S2078 = _S2075;
                MediumSides _S2079 = mediumSides_0(&_S2076, &_S2077, filling_2, (&ray_3)->unit_direction, &_S2078);
                bool _S2080 = ((dot_0(throughput_9, (&surface_12)->geometry_n)) > 0.0f) == ((dot_0((&surface_12)->geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S2081 = _slang_select(_S2080, _S2079.front.scatter,_S2079.behind.scatter);
                scatter_in_0 = _S2081;
                float3  _S2082 = scatter_in_0;
                float _S2083 = upsample(scatter_in_0, wavelength_13);
                float3  _S2084 = make_float3 (_S2083);
                float3  _S2085 = _slang_select(_S1788, _S2084,_S2082);
                scatter_in_0 = _S2085;
                float3  _S2086 = _slang_select(_S2080, _S2079.front.extinction,_S2079.behind.extinction);
                extinction_in_0 = _S2086;
                float3  _S2087 = extinction_in_0;
                float _S2088 = upsample(extinction_in_0, wavelength_13);
                float3  _S2089 = make_float3 (_S2088);
                float3  _S2090 = _slang_select(_S1788, _S2089,_S2087);
                extinction_in_0 = _S2090;
                float _S2091 = _slang_select(_S2080, _S2079.front.g,_S2079.behind.g);
                g_in_0 = _S2091;
                uint _S2092 = _S2079.fillings.x;
                uint _S2093 = _S2079.fillings.y;
                uint _S2094 = _slang_select(_S2080, _S2093,_S2092);
                bool _S2095 = (fcptVaryingUsed());
                uint _S2096 = _slang_select(_S2095, _S2094,4294967295U);
                filling_2 = _S2096;
            }
            (&ray_3)->unit_direction = throughput_9;
            bool _S2097 = !_S1928;
            if(_S2097)
            {
                float _S2098 = (&surface_12)->geometry_offset;
                float _S2099 = _slang_select(straight_0, 0.0f,_S2098);
                float3  _S2100 = (&surface_12)->smooth_n;
                float3  _S2101 = - (&surface_12)->smooth_n;
                bool _S2102 = is_inside_7 != _S1921;
                float3  _S2103 = _slang_select(_S2102, _S2101,_S2100);
                float3  _S2104 = (&ray_3)->origin + make_float3 (_S2099) * _S2103;
                (&ray_3)->origin = _S2104;
            }
            throughput_10 = throughput_11;
            chain_throughput_1 = chain_throughput_2;
            density_10 = sky_pdf_3;
            passes_0 = _S1928;
            viewed_1 = _S1919;
            sky_pdf_3 = _S2061;
            spread_4 = _S2065;
            reconnection_0 = f_13;
            is_inside_5 = is_inside_7;
        }
        else
        {
            (&prev_1)->rough = false;
            (&prev_1)->pdf = 0.0f;
            throughput_10 = throughput_7;
            density_10 = density_8;
            passes_0 = false;
            viewed_1 = viewed_0;
            sky_pdf_3 = 0.0f;
            spread_4 = spread_1;
            straight_0 = false;
            is_inside_5 = is_inside_6;
        }
        uint _S2105 = (fcptMaxBounces());
        bool _S2106 = b_7 >= _S2105;
        if(_S2106)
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
                uint _S2107 = (fcptMaxBounces());
                wrong_side_0 = b_7 > _S2107;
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
            return _S1538;
        }
        float density_11;
        if(_S1765)
        {
            if(_S1532)
            {
                float3  _S2108 = pathColor(throughput_10 * emission_1, spectral_weight_1, wavelength_13);
                Reservoir candidate_8 = chain_1;
                uint _S2109 = extractBits_0((&chain_1)->path, 10U, 2U);
                bool _S2110 = _S2109 == 1U;
                if(_S2110)
                {
                    float3  _S2111 = safeDivide(_S2108, chain_throughput_1);
                    (&candidate_8)->radiance = _S2111;
                }
                Reservoir _S2112 = withEnd(candidate_8, 2U, b_7, _S2108);
                offer(sel_8, _S2112, _S2108 * make_float3 (scale_4) / make_float3 (density_10));
            }
            if(_S1532)
            {
                _S1844 = true;
            }
            else
            {
                _S1844 = scatter_2;
            }
            if(_S1844)
            {
                float _S2113 = survivalProbability(abs_0(throughput_10), density_10);
                density_11 = _S2113;
            }
            else
            {
                density_11 = 1.0f;
            }
            if(refracted_8)
            {
                _S1845 = true;
            }
            else
            {
                bool _S2114 = density_11 < 1.0f;
                if(_S2114)
                {
                    uint _S2115 = noiseAddress(_S1567, b_7);
                    Random _S2116 = draw(_S2115, 8U);
                    _S1845 = density_11 < (_S2116.value);
                }
                else
                {
                    _S1845 = false;
                }
            }
            if(_S1845)
            {
                break;
            }
            float _S2117 = density_10 * density_11;
            density_11 = _S2117;
        }
        else
        {
            density_11 = density_10;
        }
        uint _S2118 = layer_1 ^ 1U;
        uint _S2119 = _slang_select(passes_0, _S2118,0U);
        if(passes_0)
        {
            (&prev_1)->rough = false;
            (&hit_4)->distance = 0.0f;
            b_10 = b_7;
            viewed_0 = viewed_1;
            throughput_3 = throughput_10;
            density_6 = density_11;
            sky_pdf_1 = sky_pdf_3;
            spread_1 = spread_4;
            uint _S2120 = b_10 + 1U;
            raster_1 = _S1684;
            b_7 = _S2120;
            layer_1 = _S2119;
            continue;
        }
        FKRay _S2121 = ray_3;
        float _S2122 = distance_1(reconnection_0, (&ray_3)->origin) * 1.0010000467300415f;
        if(replay_2)
        {
            _S1844 = _S1794;
        }
        else
        {
            _S1844 = false;
        }
        if(_S1844)
        {
            _S1845 = _S1542 == 1U;
        }
        else
        {
            _S1845 = false;
        }
        float _S2123 = _slang_select(_S1845, _S2122,4.294967296e+09f);
        bool _S2124 = !_S1747;
        if(straight_0)
        {
            _S1914 = true;
        }
        else
        {
            _S1914 = _S1747;
        }
        if(_S1914)
        {
            _S1915 = true;
        }
        else
        {
            _S1915 = _S1532;
        }
        FKHit _S2125;
        if(_S1915)
        {
            _S2125 = hit_4;
        }
        else
        {
            _S2125 = _S1811;
        }
        FKHit _S2126 = (fcptTraverseInstanceBVH((_S2121), (_S1691), (_S2123), (_S2124), (_S2125), (viewed_1)));
        hit_4 = _S2126;
        if(replay_2)
        {
            _S1916 = _S1794;
        }
        else
        {
            _S1916 = false;
        }
        if(_S1916)
        {
            _S1917 = _S1542 == 1U;
        }
        else
        {
            _S1917 = false;
        }
        if(_S1917)
        {
            _S1918 = ((&hit_4)->instance_index) == (_S1556.instance_index);
        }
        else
        {
            _S1918 = false;
        }
        if(_S1918)
        {
            _S1919 = ((&hit_4)->triangle_index) == (_S1556.triangle_index);
        }
        else
        {
            _S1919 = false;
        }
        if(_S1919)
        {
            (&hit_4)->uv = _S1556.uv;
            float _S2127 = distance_1(reconnection_0, (&ray_3)->origin);
            (&hit_4)->distance = _S2127;
        }
        if(replay_2)
        {
            _S1920 = _S1794;
        }
        else
        {
            _S1920 = false;
        }
        if(_S1920)
        {
            _S1921 = _S1542 == 3U;
        }
        else
        {
            _S1921 = false;
        }
        if(_S1921)
        {
            _S1922 = ((&hit_4)->instance_index) != 4294967295U;
        }
        else
        {
            _S1922 = false;
        }
        if(_S1922)
        {
            return _S1538;
        }
        Reservoir _S2128 = chain_1;
        uint _S2129 = filling_2;
        for(;;)
        {
            bool _S2130 = (fcptVaryingUsed());
            if(_S2130)
            {
                _S1923 = _S2129 != 4294967295U;
            }
            else
            {
                _S1923 = false;
            }
            if(_S1923)
            {
                float _S2131 = (fcptMajorant((_S2129)));
                _S1924 = _S2131 > 0.0f;
            }
            else
            {
                _S1924 = any_1(scatter_in_0 > make_float3 (0.0f));
            }
            if(replay_2)
            {
                _S1925 = _S1794;
            }
            else
            {
                _S1925 = false;
            }
            if(_S1925)
            {
                _S1926 = _S1542 == 1U;
            }
            else
            {
                _S1926 = false;
            }
            if(_S1926)
            {
                _S1927 = _S1924;
            }
            else
            {
                _S1927 = false;
            }
            if(_S1927)
            {
                ended_0 = _S1538;
                sky_pdf_2 = sky_pdf_3;
                spread_2 = spread_4;
                width_4 = width_3;
                density_7 = density_11;
                throughput_9 = throughput_10;
                b_10 = b_7;
                _S1928 = true;
                break;
            }
            bool _S2132 = (&prev_1)->rough;
            if(_S2132)
            {
                _S1928 = !_S1924;
            }
            else
            {
                _S1928 = false;
            }
            (&prev_1)->rough = _S1928;
            uint _S2133 = b_7 + 320U;
            bool _S2134 = b_7 == 4294967295U;
            uint _S2135 = _slang_select(_S2134, 384U,_S2133);
            uint _S2136 = stream(_S1567, _S2135);
            uint tracking_1 = _S2136;
            weight_2 = throughput_4;
            glowed_0 = _S1537;
            b_10 = b_7;
            throughput_11 = throughput_10;
            density_7 = density_11;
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
                    _S1536 = int(2);
                    break;
                }
                float _S2137 = (&hit_4)->distance;
                if(_S1923)
                {
                    float3  _S2138 = (&ray_3)->origin;
                    float3  _S2139 = (&ray_3)->unit_direction;
                    float _S2140 = (&hit_4)->distance;
                    bool _S2141 = b_10 == 4294967295U;
                    uint _S2142 = _slang_select(_S2141, 0U,b_10);
                    uint _S2143 = (&prev_1)->lobe;
                    uint _S2144 = _slang_select(_S2141, 3U,_S2143);
                    float _S2145 = (fcptTrackMedium((_S2129), (_S2138), (_S2139), (_S2140), (&tracking_1), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S2142), (_S2144), (_S2141)));
                    spread_3 = _S2145;
                }
                else
                {
                    if(_S1924)
                    {
                        uint _S2146 = noiseAddress(_S1567, b_10);
                        Random _S2147 = draw(_S2146, 10U);
                        float _S2148 = 3.0f * _S2147.value;
                        uint _S2149 = (U32_min((uint(_S2148)), (2U)));
                        float _S2150 = - (F32_log((1.0f - (_S2148 - float(_S2149))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S2149);
                        spread_3 = _S2150;
                    }
                    else
                    {
                        spread_3 = _S2137;
                    }
                }
                bool _S2151 = !(spread_3 < ((&hit_4)->distance));
                if(_S2151)
                {
                    _S1536 = int(2);
                    break;
                }
                fcptScattered((scatter_in_0), (extinction_in_0));
                if(_S1923)
                {
                    _S1929 = _S1765;
                }
                else
                {
                    _S1929 = false;
                }
                if(_S1929)
                {
                    uint _S2152 = b_10 + 1U;
                    uint _S2153 = (fcptMaxBounces());
                    _S1930 = _S2152 <= _S2153;
                }
                else
                {
                    _S1930 = false;
                }
                if(_S1930)
                {
                    float3  _S2154 = pathColor(throughput_11 * glowed_0, spectral_weight_1, wavelength_13);
                    float3  _S2155 = _S2154 / make_float3 (density_7);
                    float3  _S2156 = sel_8->glow + _S2155;
                    sel_8->glow = _S2156;
                }
                else
                {
                }
                glowed_0 = _S1537;
                uint b_11 = b_10 + 1U;
                uint _S2157 = (fcptMaxBounces());
                bool _S2158 = b_11 > _S2157;
                if(_S2158)
                {
                    _S1536 = int(1);
                    ended_0 = _S1538;
                    spread_3 = spread_2;
                    width_5 = width_4;
                    throughput_9 = throughput_11;
                    b_8 = b_11;
                    break;
                }
                float3  _S2159 = (&ray_3)->origin + make_float3 (spread_3) * (&ray_3)->unit_direction;
                (&ray_3)->origin = _S2159;
                bool _S2160 = !_S1923;
                if(_S2160)
                {
                    float3  _S2161 = flightWeight_0(scatter_in_0, extinction_in_0, spread_3, true);
                    float3  _S2162 = throughput_11 * _S2161;
                    throughput_9 = _S2162;
                }
                else
                {
                    if(_S1788)
                    {
                        float _S2163 = upsample(weight_2, wavelength_13);
                        float3  _S2164 = throughput_11 * make_float3 (_S2163);
                        throughput_9 = _S2164;
                    }
                    else
                    {
                        float3  _S2165 = throughput_11 * weight_2;
                        throughput_9 = _S2165;
                    }
                }
                uint _S2166 = stream(_S1567, b_11 + 320U);
                tracking_1 = _S2166;
                weight_2 = throughput_4;
                float width_8 = width_4 + spread_2 * spread_3;
                float _S2167 = spread_2 + 3.14159274101257324f;
                if(_S1765)
                {
                    _S1931 = true;
                }
                else
                {
                    bool _S2168 = b_11 == _S1555;
                    if(_S2168)
                    {
                        _S1931 = _S2160;
                    }
                    else
                    {
                        _S1931 = false;
                    }
                }
                if(_S1931)
                {
                    float3  _S2169 = (&ray_3)->origin;
                    float3  _S2170 = (&ray_3)->unit_direction;
                    float3  _S2171 = (&ray_3)->unit_direction;
                    uint _S2172 = noiseAddress(_S1567, b_11);
                    float3  _S2173 = extinction_in_0;
                    float3  _S2174 = extinction_in_0;
                    uint2  _S2175 = make_uint2 (_S2129);
                    float3  _S2176 = (&ray_3)->unit_direction;
                    uint _S2177 = arrivalLobe_0(b_11, (&prev_1)->lobe);
                    FKHit _S2178 = _S1811;
                    ShadowContext _S2179 = ShadowContext_x24init_0(_S2173, _S2174, _S2175, _S2176, b_11, _S2177, false, spread_3, width_8, &_S2178, false);
                    ShadowContext _S2180 = _S2179;
                    TreeSample _S2181 = sampleLightTree_0(_S2169, _S2170, _S2171, 0.0f, true, _S2172, &_S2180);
                    float _S2182 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S2181.dir));
                    uint _S2183 = (fcptMaxBounces());
                    bool _S2184 = b_11 < _S2183;
                    if(_S2184)
                    {
                        _S1932 = (_S2181.density) > 0.0f;
                    }
                    else
                    {
                        _S1932 = false;
                    }
                    float _S2185 = _slang_select(_S1932, _S2182,0.0f);
                    float3  _S2186 = throughput_9 * _S2181.radiance;
                    float _S2187 = powerHeuristic(_S2181.density, _S2185);
                    float3  _S2188 = pathColor(_S2186 * make_float3 (_S2182 * _S2187), spectral_weight_1, wavelength_13);
                    f_13 = _S2188;
                }
                else
                {
                    f_13 = _S1537;
                }
                if(replay_2)
                {
                    _S1932 = b_11 == _S1555;
                }
                else
                {
                    _S1932 = false;
                }
                if(_S1932)
                {
                    bool _S2189 = _S1542 == 2U;
                    if(_S2189)
                    {
                        float _S2190 = resamplingTarget(f_13);
                        _S1933 = _S2190 > 0.0f;
                    }
                    else
                    {
                        _S1933 = false;
                    }
                    if(_S1933)
                    {
                        Shift _S2191 = Shift_x24init_0(f_13, 1.0f);
                        _S1536 = int(1);
                        ended_0 = _S2191;
                        spread_3 = _S2167;
                        width_5 = width_8;
                        b_8 = b_11;
                        break;
                    }
                    _S1536 = int(1);
                    ended_0 = _S1538;
                    spread_3 = _S2167;
                    width_5 = width_8;
                    b_8 = b_11;
                    break;
                }
                if(replay_2)
                {
                    uint _S2192 = (fcptMaxBounces());
                    _S1933 = b_11 >= _S2192;
                }
                else
                {
                    _S1933 = false;
                }
                if(_S1933)
                {
                    _S1536 = int(1);
                    ended_0 = _S1538;
                    spread_3 = _S2167;
                    width_5 = width_8;
                    b_8 = b_11;
                    break;
                }
                if(_S1765)
                {
                    Reservoir candidate_9 = _S2128;
                    uint _S2193 = extractBits_0(_S2128.path, 24U, 8U);
                    uint _S2194 = insertBits_0(0U, _S2193, 24U, 8U);
                    uint _S2195 = extractBits_0(_S2128.path, 10U, 2U);
                    bool _S2196 = _S2195 == 1U;
                    if(_S2196)
                    {
                        float3  _S2197 = safeDivide(f_13, chain_throughput_1);
                        (&candidate_9)->radiance = _S2197;
                    }
                    else
                    {
                        uint _S2198 = insertBits_0(_S2194, b_11 + 1U, 5U, 5U);
                        uint _S2199 = insertBits_0(_S2198, 2U, 10U, 2U);
                        (&candidate_9)->path = _S2199;
                    }
                    Reservoir _S2200 = withEnd(candidate_9, 0U, b_11, f_13);
                    offer(sel_8, _S2200, f_13 * make_float3 (scale_4) / make_float3 (density_7));
                    float _S2201 = survivalProbability(abs_0(throughput_9), density_7);
                    uint _S2202 = (fcptMaxBounces());
                    bool _S2203 = b_11 >= _S2202;
                    if(_S2203)
                    {
                        _S1934 = true;
                    }
                    else
                    {
                        bool _S2204 = _S2201 < 1.0f;
                        if(_S2204)
                        {
                            uint _S2205 = noiseAddress(_S1567, b_11);
                            Random _S2206 = draw(_S2205, 8U);
                            _S1934 = _S2201 < (_S2206.value);
                        }
                        else
                        {
                            _S1934 = false;
                        }
                    }
                    if(_S1934)
                    {
                        _S1536 = int(1);
                        ended_0 = _S1538;
                        spread_3 = _S2167;
                        width_5 = width_8;
                        b_8 = b_11;
                        break;
                    }
                    float _S2207 = density_7 * _S2201;
                    density_7 = _S2207;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S2208 = noiseAddress(_S1567, b_11);
                float3  _S2209 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S2208, &phase_pdf_1);
                (&ray_3)->unit_direction = _S2209;
                NEEVertex _S2210 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_3)->origin, _S1537, (&ray_3)->origin);
                nee_vertex_1 = _S2210;
                Vertex _S2211 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_5);
                prev_1 = _S2211;
                float _S2212 = (&prev_1)->pdf;
                FKRay _S2213 = ray_3;
                FKHit _S2214 = (fcptTraverseInstanceBVH((_S2213), (true), (4.294967296e+09f), (false), (_S1811), (false)));
                hit_4 = _S2214;
                b_10 = b_11;
                throughput_11 = throughput_9;
                spread_2 = _S2167;
                width_4 = width_8;
                sky_pdf_2 = _S2212;
            }
            if(_S1536 != int(2))
            {
                spread_2 = spread_3;
                width_4 = width_5;
                b_10 = b_8;
                _S1928 = true;
                break;
            }
            ended_0 = _S1538;
            throughput_9 = throughput_11;
            _S1928 = false;
            break;
        }
        if(_S1928)
        {
            return ended_0;
        }
        if(viewed_1)
        {
            _S1929 = b_10 == b_7;
        }
        else
        {
            _S1929 = false;
        }
        bool _S2215 = ((&hit_4)->instance_index) == 4294967295U;
        if(_S2215)
        {
            uint _S2216 = (fcptMaxBounces());
            bool _S2217 = b_10 >= _S2216;
            if(_S2217)
            {
                passes_0 = !straight_0;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                return _S1538;
            }
            Reservoir _S2218 = chain_1;
            FKRay _S2219 = ray_3;
            Vertex _S2220 = prev_1;
            NEEVertex _S2221 = nee_vertex_1;
            Shift _S2222 = escape_0(r_9, replay_2, _S1555, _S1542, _S1540, _S1543, scale_4, _S1569, &_S2218, chain_throughput_1, b_10, &_S2219, throughput_9, density_7, &_S2220, &_S2221, sky_pdf_2, spectral_weight_1, wavelength_13, sel_8);
            return _S2222;
        }
        FKHit _S2223 = hit_4;
        uint _S2224 = filling_2;
        float3  _S2225 = scatter_in_0;
        float3  _S2226 = extinction_in_0;
        float3  _S2227 = weight_2;
        float3  _S2228 = glowed_0;
        uint _S2229 = (fcptMaxBounces());
        bool _S2230 = b_10 >= _S2229;
        float3  _S2231 = _slang_select(_S2230, _S1537,_S2228);
        float3  _S2232 = (&ray_3)->origin + make_float3 (_S2223.distance) * (&ray_3)->unit_direction;
        (&ray_3)->origin = _S2232;
        bool _S2233 = (fcptVaryingUsed());
        if(_S2233)
        {
            _S1930 = _S2224 != 4294967295U;
        }
        else
        {
            _S1930 = false;
        }
        if(_S1930)
        {
            if(_S1765)
            {
                float3  _S2234 = pathColor(throughput_9 * _S2231, spectral_weight_1, wavelength_13);
                float3  _S2235 = _S2234 / make_float3 (density_7);
                float3  _S2236 = sel_8->glow + _S2235;
                sel_8->glow = _S2236;
            }
            else
            {
            }
            float3  _S2237 = throughput_9 * _S2227;
            throughput_11 = _S2237;
        }
        else
        {
            bool _S2238 = any_1(_S2226 > _S1537);
            if(_S2238)
            {
                float3  _S2239 = flightWeight_0(_S2225, _S2226, _S2223.distance, false);
                float3  _S2240 = throughput_9 * _S2239;
                throughput_11 = _S2240;
            }
            else
            {
                throughput_11 = throughput_9;
            }
        }
        float width_9 = width_4 + spread_2 * _S2223.distance;
        viewed_0 = _S1929;
        width_3 = width_9;
        throughput_3 = throughput_11;
        density_6 = density_7;
        sky_pdf_1 = sky_pdf_2;
        spread_1 = spread_2;
        uint _S2120 = b_10 + 1U;
        raster_1 = _S1684;
        b_7 = _S2120;
        layer_1 = _S2119;
    }
    return _S1538;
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
        *_slang_vector_get_element_ptr(&result_16, i_28) = (F32_tan((_slang_vector_get_element(x_25, i_28))));
        i_28 = i_28 + int(1);
    }
    return result_16;
}

static __device__ float3  acos_0(float3  x_26)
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
        *_slang_vector_get_element_ptr(&result_17, i_29) = (F32_acos((_slang_vector_get_element(x_26, i_29))));
        i_29 = i_29 + int(1);
    }
    return result_17;
}

__device__ Random normal_distribution(uint state_4)
{
    Random _S2241 = pcg(state_4);
    Random _S2242 = pcg(_S2241.state);
    float _S2243 = 6.28318548202514648f * _S2241.value;
    float _S2244 = (F32_sqrt((-2.0f * clamp_0((F32_log((_S2242.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S2242.state, _S2244 * (F32_cos((_S2243))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_5, float3  value_2)
{
    RandomSphere _S2245;
    (&_S2245)->state = state_5;
    (&_S2245)->value = value_2;
    return _S2245;
}

__device__ RandomSphere random_sphere(uint state_6)
{
    Random _S2246 = normal_distribution(state_6);
    Random _S2247 = normal_distribution(_S2246.state);
    Random _S2248 = normal_distribution(_S2247.state);
    float3  _S2249 = make_float3 (_S2246.value, _S2247.value, _S2248.value);
    float3  _S2250 = ((((_S2249)) * make_float3(rnorm3df(((_S2249)).x, ((_S2249)).y, ((_S2249)).z))));
    return RandomSphere_x24init_0(_S2248.state, _S2250);
}

__device__ float3  worldToTangent(float3  v_12, float3  n_16)
{
    float3  a_10 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S2251 = (F32_abs((dot_0(n_16, a_10)))) > 0.9999847412109375f;
    float3  a_11;
    if(_S2251)
    {
        float3  _S2252 = make_float3 (1.0f, 0.0f, 0.0f);
        a_11 = _S2252;
    }
    else
    {
        a_11 = a_10;
    }
    float3  _S2253 = cross_0(n_16, a_11);
    float3  _S2254 = ((((_S2253)) * make_float3(rnorm3df(((_S2253)).x, ((_S2253)).y, ((_S2253)).z))));
    float3  _S2255 = cross_0(n_16, _S2254);
    return make_float3 (dot_0(v_12, _S2254), dot_0(v_12, n_16), dot_0(v_12, _S2255));
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_17)
{
    float3  t_12;
    float3  _S2256 = p1_0 - p0_0;
    float3  _S2257 = p2_0 - p0_0;
    float2  _S2258 = uv1_0 - uv0_0;
    float2  _S2259 = uv2_0 - uv0_0;
    float _S2260 = _S2258.x;
    float _S2261 = _S2259.y;
    float _S2262 = _S2258.y;
    float _S2263 = _S2259.x;
    float _S2264 = _S2260 * _S2261 - _S2262 * _S2263;
    float _S2265 = 1.0f / _S2264;
    float3  t_13 = (_S2256 * make_float3 (_S2261) - _S2257 * make_float3 (_S2262)) * make_float3 (_S2265);
    float3  _S2266 = (_S2257 * make_float3 (_S2260) - _S2256 * make_float3 (_S2263)) * make_float3 (_S2265);
    for(;;)
    {
        float3  _S2267 = t_13 - n_17 * make_float3 (dot_0(n_17, t_13));
        bool _S2268 = (dot_0(_S2267, _S2267)) > 0.0f;
        if(_S2268)
        {
            float3  _S2269 = ((((_S2267)) * make_float3(rnorm3df(((_S2267)).x, ((_S2267)).y, ((_S2267)).z))));
            t_12 = _S2269;
            break;
        }
        float3  _S2270 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_17);
        float3  _S2271 = ((((_S2270)) * make_float3(rnorm3df(((_S2270)).x, ((_S2270)).y, ((_S2270)).z))));
        t_12 = _S2271;
        break;
    }
    bool _S2272 = (dot_0(cross_0(n_17, t_12), _S2266)) > 0.0f;
    if(_S2272)
    {
        float3  _S2273 = negate_0(t_12);
        t_12 = _S2273;
    }
    float3  _S2274 = cross_0(n_17, t_12);
    return makeMatrix<float, 3, 3> (t_12, _S2274, n_17);
}

__device__ float3  tangentToWorldNormalMap(float3  v_13, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_13, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_4, float3  uvw_0, float3  position_1)
{
    float3  _S2275 = t1_0 - t0_0;
    float3  _S2276 = t2_2 - t0_0;
    float3  _S2277 = t2_2 - t1_0;
    float _S2278 = (F32_min((length_0(_S2275)), ((F32_min((length_0(_S2276)), (length_0(_S2277)))))));
    float3  _S2279 = make_float3 (distance_1(position_1, t0_0), distance_1(position_1, t1_0), distance_1(position_1, t2_2));
    float3  _S2280 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S2281 = dot_0(geometry_n_4, _S2280);
    float3  _S2282 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S2283 = dot_0(geometry_n_4, _S2282);
    float3  _S2284 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S2285 = acos_0(min_1(abs_0(make_float3 (_S2281, _S2283, dot_0(geometry_n_4, _S2284))), make_float3 (1.0f)));
    float3  _S2286 = clamp_1(tan_0(_S2285), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_0(dot_0(_S2279 * _S2286, uvw_0), 0.0f, _S2278 * 0.125f);
}

__device__ bool passesLight(float transmission_2, float3  translucent_1)
{
    bool _S2287 = transmission_2 > 0.0f;
    bool _S2288;
    if(_S2287)
    {
        _S2288 = true;
    }
    else
    {
        float _S2289 = rgb_to_greyscale(translucent_1);
        _S2288 = _S2289 > 0.0f;
    }
    return _S2288;
}

__device__ Weights normalWeights(float3  in_dir_16, float3  n_18, BSDFMaterial material_29, float eta_i_13, float eta_o_12)
{
    float3  _S2290 = negate_0(in_dir_16);
    float _S2291 = sign_0(dot_0(n_18, _S2290));
    float3  _S2292 = n_18 * make_float3 (_S2291);
    CoatFrame _S2293 = coatFrame(material_29, _S2292);
    float3  _S2294 = make_float3 (0.0f);
    bool _S2295 = (material_29.coat) > 0.0f;
    float3  _S2296 = _slang_select(_S2295, _S2293.normal,_S2294);
    AnisotropicFrame _S2297 = anisotropicFrame(material_29, _S2292);
    SheenProfile _S2298 = sheenProfile(_S2290, _S2292, material_29);
    float3  _S2299 = coatSeries(_S2293, material_29);
    Weights _S2300 = lobeWeights(in_dir_16, _S2290, _S2292, _S2292, _S2296, _S2292, _S2296, _S2297, _S2298, _S2293, _S2299, material_29, eta_i_13, eta_o_12);
    return _S2300;
}

__device__ float stratifiedWavelengthU(uint pixel_1, uint n_19, float u_6)
{
    uint _S2301 = wavelengthStratum(pixel_1, n_19);
    return (float(_S2301) + u_6) / 128.0f;
}

__device__ float3  straightThrough(BSDFMaterial material_30)
{
    return make_float3 (material_30.transmission * (1.0f - material_30.metallic)) * sqrt_0(material_30.albedo);
}

__device__ float hairRow(float3  in_dir_17, float3  t_14, float3  out_dir_4, uint p_16, float w_20, float alpha_9, uint nt_0)
{
    uint _S2302 = p_16 % 4U;
    float _S2303 = w_20 * HAIR_WIDTHS_0[_S2302];
    float _S2304 = (F32_asin((clamp_0(dot_0(out_dir_4, t_14), -1.0f, 1.0f)))) - (F32_asin((clamp_0(dot_0(in_dir_17, t_14), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S2302] * alpha_9;
    return ((F32_asinh((_S2304 / _S2303))) / (F32_asinh((3.14159274101257324f / _S2303))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_18, float3  t_15, float3  out_dir_5, uint np_0)
{
    float3  _S2305 = worldToTangent(out_dir_5, t_15);
    float3  _S2306 = worldToTangent(in_dir_18, t_15);
    return (F32_frac((((F32_atan2((_S2305.z), (_S2305.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S2306.z), (1.17549435082228751e-38f - _S2306.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_19, float3  t_16, uint p_17, float row_0, float column_0, float w_21, float alpha_10, uint nt_1, uint np_1)
{
    float3  _S2307 = worldToTangent(in_dir_19, t_16);
    uint _S2308 = p_17 % 4U;
    float _S2309 = w_21 * HAIR_WIDTHS_0[_S2308];
    float _S2310 = (F32_asin((clamp_0(dot_0(in_dir_19, t_16), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S2308] * alpha_10 + _S2309 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S2309))))));
    float _S2311 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S2307.z), (1.17549435082228751e-38f - _S2307.x)));
    float _S2312 = (F32_cos((_S2310)));
    float3  _S2313 = tangentToWorld(make_float3 (_S2312 * (F32_cos((_S2311))), (F32_sin((_S2310))), _S2312 * (F32_sin((_S2311)))), t_16);
    return _S2313;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_20, BSDFMaterial material_31, float coverage_1)
{
    float3  through_3;
    if((material_31.ior) == 1.0f)
    {
        float3  _S2314 = straightThrough(material_31);
        through_3 = _S2314;
    }
    else
    {
        through_3 = make_float3 (0.0f);
    }
    CoatFrame _S2315 = coatFrame(material_31, n_20);
    bool _S2316 = (_S2315.ior) > 0.0f;
    if(_S2316)
    {
        float _S2317 = fresnel((F32_abs((dot_0(_S2315.normal, toward_1)))), 1.0f, _S2315.ior);
        float3  _S2318 = mix_0(make_float3 (1.0f), make_float3 (1.0f - _S2317) * material_31.coat_tint, material_31.coat);
        float3  through_4 = through_3 * _S2318;
        through_3 = through_4;
    }
    return through_3 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ float rayLight(FKLight light_5, float4  a_row_0, float4  b_row_0, FKRay ray_4, float max_len_1)
{
    float3  a_12 = float3 {a_row_0.x, a_row_0.y, a_row_0.z};
    float3  _S2319 = float3 {b_row_0.x, b_row_0.y, b_row_0.z};
    bool _S2320 = !((dot_0(a_12, a_12)) > 0.0f);
    bool _S2321;
    if(_S2320)
    {
        _S2321 = (a_row_0.w) > 0.0f;
    }
    else
    {
        _S2321 = false;
    }
    float3  a_13;
    float3  b_12;
    if(_S2321)
    {
        Matrix<float, 3, 3>  _S2322 = softDisk(light_5.position, light_5.variance, ray_4.origin);
        float3  _S2323 = _S2322.rows[int(1)] - _S2322.rows[int(0)];
        float3  _S2324 = _S2322.rows[int(2)] - _S2322.rows[int(0)];
        a_13 = _S2323;
        b_12 = _S2324;
    }
    else
    {
        a_13 = a_12;
        b_12 = _S2319;
    }
    float _S2325 = dot_0(a_13, a_13);
    bool _S2326 = !(_S2325 > 0.0f);
    if(_S2326)
    {
        FKRay _S2327 = ray_4;
        float _S2328 = raySphere_0(light_5.position, light_5.variance, &_S2327, max_len_1);
        return _S2328;
    }
    float3  _S2329 = cross_0(a_13, b_12);
    float _S2330 = dot_0(ray_4.unit_direction, _S2329);
    bool _S2331 = !(_S2330 > 0.0f);
    if(_S2331)
    {
        return 4.294967296e+09f;
    }
    float _S2332 = dot_0(light_5.position - ray_4.origin, _S2329) / _S2330;
    bool _S2333 = _S2332 > 0.0000152587890625f;
    if(_S2333)
    {
        _S2321 = _S2332 < max_len_1;
    }
    else
    {
        _S2321 = false;
    }
    bool _S2334 = !_S2321;
    if(_S2334)
    {
        return 4.294967296e+09f;
    }
    float3  _S2335 = ray_4.origin + make_float3 (_S2332) * ray_4.unit_direction - light_5.position;
    float _S2336 = dot_0(_S2335, a_13) / _S2325;
    float _S2337 = dot_0(_S2335, b_12) / dot_0(b_12, b_12);
    float2  _S2338 = make_float2 (_S2336, _S2337);
    float _S2339 = (F32_max((_S2336 * _S2336), (_S2337 * _S2337)));
    float _S2340 = dot_1(_S2338, _S2338);
    bool _S2341 = (a_row_0.w) > 0.0f;
    float _S2342 = _slang_select(_S2341, _S2340,_S2339);
    bool _S2343 = _S2342 <= 1.0f;
    float _S2344 = _slang_select(_S2343, _S2332,4.294967296e+09f);
    return _S2344;
}

__device__ Shift walk_hook(Domain dom_9, Reservoir r_10, bool replay_3, float scale_5, Selection * sel_9)
{
    Domain _S2345 = dom_9;
    Reservoir _S2346 = r_10;
    Shift _S2347 = walk_0(&_S2345, &_S2346, replay_3, scale_5, sel_9);
    return _S2347;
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
    uint i_30 = 0U;
    for(;;)
    {
        if(i_30 < 4U)
        {
        }
        else
        {
            break;
        }
        uint _S2348 = size_1 - 1U;
        uint _S2349 = (x_27 + size_1 / 2U) & _S2348;
        bool _S2350 = i_30 < 2U;
        uint _S2351 = _slang_select(_S2350, x_27,_S2349);
        uint l_5 = _S2351;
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
            uint _S2352 = hash(((r_11 ^ (t_17 << 16U)) ^ (k_11 << 28U)) ^ ((i_30 & 1U) << 31U));
            uint _S2353 = l_5 ^ (_S2352 & _S2348);
            uint k_12 = k_11 + 1U;
            l_5 = r_11;
            r_11 = _S2353;
            k_11 = k_12;
        }
        uint _S2354 = l_5 + r_11 * size_1;
        uint _S2355 = size_1 * size_1;
        uint _S2356;
        if(_S2355 >= 65536U)
        {
            uint _S2357 = _S2354 / (_S2355 / 65536U);
            _S2356 = _S2357;
        }
        else
        {
            uint _S2358 = 65536U / _S2355;
            _S2356 = _S2354 * _S2358;
        }
        ranks_0[i_30] = _S2356;
        uint i_31 = i_30 + 1U;
        i_30 = i_31;
    }
    bool _S2359 = (ranks_0[int(0)]) == 65535U;
    bool _S2360;
    if(_S2359)
    {
        _S2360 = (ranks_0[int(1)]) == 65535U;
    }
    else
    {
        _S2360 = false;
    }
    bool _S2361 = (ranks_0[int(2)]) == 65535U;
    bool _S2362;
    if(_S2361)
    {
        _S2362 = (ranks_0[int(3)]) == 65535U;
    }
    else
    {
        _S2362 = false;
    }
    if(_S2360)
    {
        _S2360 = (ranks_0[int(3)]) != 65535U;
    }
    else
    {
        _S2360 = false;
    }
    if(_S2360)
    {
        _S2360 = true;
    }
    else
    {
        if(_S2362)
        {
            _S2360 = (ranks_0[int(1)]) != 65535U;
        }
        else
        {
            _S2360 = false;
        }
    }
    uint _S2363 = ranks_0[int(0)];
    uint _S2364 = ranks_0[int(1)];
    uint _S2365 = ranks_0[int(3)];
    uint _S2366 = _slang_select(_S2360, _S2365,_S2364);
    return _S2363 | (_S2366 << 16U);
}

__device__ uint3  noiseBlock(uint sweep_0, uint colour_0, uint block_0, uint size_2)
{
    uint _S2367 = hash(sweep_0 * 7919U + 1U);
    uint _S2368 = size_2 / 16U;
    uint _S2369 = block_0 % _S2368;
    uint _S2370 = block_0 / _S2368;
    uint _S2371 = _S2370 % _S2368;
    uint _S2372 = block_0 / (_S2368 * _S2368);
    uint3  _S2373 = make_uint3 (_S2369, _S2371, _S2372);
    uint3  _S2374 = make_uint3 (colour_0 & 1U, (colour_0 >> 1U) & 1U, colour_0 >> 2U);
    return _S2373 * make_uint3 (16U) + _S2374 * make_uint3 (8U) + make_uint3 (_S2367 & 7U, (_S2367 >> 3U) & 7U, (_S2367 >> 6U) & 7U);
}

#undef Matrix
