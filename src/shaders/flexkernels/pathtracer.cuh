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

__device__ float sine(float c_0)
{
    return (F32_sqrt(((F32_max((1.0f - c_0 * c_0), (0.0f))))));
}

__device__ float cosSubClamped(float sin_a_0, float cos_a_0, float sin_b_0, float cos_b_0)
{
    float _S188 = cos_a_0 * cos_b_0 + sin_a_0 * sin_b_0;
    bool _S189 = cos_a_0 > cos_b_0;
    float _S190 = _slang_select(_S189, 1.0f,_S188);
    return _S190;
}

__device__ float importance(LightNode node_0, float3  p_8, float3  normal_0)
{
    float3  _S191 = (node_0.low + node_0.high) * make_float3 (0.5f);
    float3  _S192 = node_0.high - node_0.low;
    float3  _S193 = p_8 - _S191;
    float3  _S194 = ((((_S193)) * make_float3(rnorm3df(((_S193)).x, ((_S193)).y, ((_S193)).z))));
    float _S195 = dot_0(_S193, _S193);
    float _S196 = dot_0(_S192, _S192) / 4.0f;
    float _S197 = (F32_abs((dot_0(node_0.w, _S194))));
    float _S198 = sine(node_0.cos_theta_o);
    float _S199 = (F32_sqrt(((F32_max((1.0f - _S196 / _S195), (0.0f))))));
    bool _S200 = _S195 < _S196;
    float _S201 = _slang_select(_S200, -1.0f,_S199);
    float _S202 = sine(_S201);
    float _S203 = sine(_S197);
    float _S204 = cosSubClamped(_S203, _S197, _S198, node_0.cos_theta_o);
    float _S205 = sine(_S197);
    float _S206 = _S205 * node_0.cos_theta_o - _S197 * _S198;
    bool _S207 = _S197 > (node_0.cos_theta_o);
    float _S208 = _slang_select(_S207, 0.0f,_S206);
    float _S209 = cosSubClamped(_S208, _S204, _S202, _S201);
    bool _S210 = _S209 <= 0.0f;
    if(_S210)
    {
        return 0.0f;
    }
    float _S211 = - dot_0(_S194, normal_0);
    float _S212 = node_0.phi * _S209 / (F32_max((_S195), (_S196)));
    float _S213 = sine(_S211);
    float _S214 = cosSubClamped(_S213, _S211, _S202, _S201);
    bool _S215 = (dot_0(normal_0, normal_0)) == 0.0f;
    float _S216 = _slang_select(_S215, 1.0f,_S214);
    return (F32_max((_S212 * _S216), (0.0f)));
}

__device__ __forceinline__ float childShare(LightNode first_0, LightNode second_0, float3  p_9, float3  normal_1, uint child_0)
{
    float _S217 = importance(first_0, p_9, normal_1);
    float _S218 = importance(second_0, p_9, normal_1);
    float2  _S219 = make_float2 (_S217, _S218);
    float _S220 = _slang_vector_get_element(_S219, child_0) / (_S217 + _S218);
    bool _S221 = _slang_vector_get_element(_S219, child_0) > 0.0f;
    float _S222 = _slang_select(_S221, _S220,0.0f);
    return _S222;
}

__device__ float sphereDensity(float3  center_0, float radius_0, float3  p_10)
{
    float3  _S223 = center_0 - p_10;
    float _S224 = radius_0 * radius_0 / dot_0(_S223, _S223);
    bool _S225 = _S224 >= 1.0f;
    if(_S225)
    {
        return 0.07957746833562851f;
    }
    return (1.0f + (F32_sqrt((1.0f - _S224)))) / (6.28318548202514648f * _S224);
}

static __device__ float3  cross_0(float3  left_0, float3  right_0)
{
    float _S226 = left_0.y;
    float _S227 = right_0.z;
    float _S228 = left_0.z;
    float _S229 = right_0.y;
    float _S230 = right_0.x;
    float _S231 = left_0.x;
    return make_float3 (_S226 * _S227 - _S228 * _S229, _S228 * _S230 - _S231 * _S227, _S231 * _S229 - _S226 * _S230);
}

__device__ float solidAngle(float probability_0, float3  normal_2, float3  toward_0)
{
    float _S232 = dot_0(toward_0, toward_0);
    return 2.0f * probability_0 * _S232 * (F32_sqrt((_S232))) / (F32_abs((dot_0(normal_2, toward_0))));
}

static __device__ float lightPdf_0(float3  origin_3, float3  smooth_n_1, float3  start_3, uint j_0, float3  light_point_0)
{
    bool _S233 = j_0 == 4294967295U;
    if(_S233)
    {
        return 0.0f;
    }
    uint4  _S234 = (fcptLightTrail((j_0)));
    uint2  _S235 = uint2 {_S234.x, _S234.y};
    uint n_0 = 0U;
    uint2  trail_0 = _S235;
    float probability_1 = 1.0f;
    for(;;)
    {
        uint4  _S236 = (fcptLightNode((n_0)));
        if((_S236.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S237 = (fcptLightSecond((n_0)));
        uint _S238 = n_0 + 1U;
        LightNode _S239 = (fcptLightBounds((_S238)));
        LightNode _S240 = (fcptLightBounds((_S237)));
        uint _S241 = trail_0.x;
        uint _S242 = _S241 & 1U;
        float _S243 = childShare(_S239, _S240, origin_3, smooth_n_1, _S242);
        float probability_2 = probability_1 * _S243;
        bool _S244 = _S242 == 1U;
        uint _S245 = _slang_select(_S244, _S237,_S238);
        uint _S246 = trail_0.y;
        uint2  _S247 = make_uint2 ((_S241 >> 1U) | (_S246 << 31U), _S246 >> 1U);
        n_0 = _S245;
        trail_0 = _S247;
        probability_1 = probability_2;
    }
    bool _S248 = (fcptSlotLeaf((n_0), (j_0)));
    bool _S249 = !_S248;
    bool _S250;
    if(_S249)
    {
        _S250 = true;
    }
    else
    {
        LightNode _S251 = (fcptLightBounds((n_0)));
        float _S252 = importance(_S251, origin_3, smooth_n_1);
        _S250 = !(_S252 > 0.0f);
    }
    if(_S250)
    {
        _S250 = true;
    }
    else
    {
        bool _S253 = (dot_0(smooth_n_1, smooth_n_1)) > 0.0f;
        if(_S253)
        {
            _S250 = !((dot_0(smooth_n_1, light_point_0 - origin_3)) > 0.0f);
        }
        else
        {
            _S250 = false;
        }
    }
    if(_S250)
    {
        return 0.0f;
    }
    uint4  _S254 = (fcptLightNode((n_0)));
    bool _S255 = (fcptLampsUsed());
    if(_S255)
    {
        _S250 = (_S254.x) == 2U;
    }
    else
    {
        _S250 = false;
    }
    uint _S256 = _S254.w;
    bool _S257 = (fcptLampsUsed());
    uint _S258 = _slang_select(_S257, _S256,0U);
    bool _S259;
    if(_S250)
    {
        _S259 = _S258 == 0U;
    }
    else
    {
        _S259 = false;
    }
    if(_S259)
    {
        FKLight _S260 = (fcptLight((_S254.y)));
        float _S261 = sphereDensity(_S260.position, _S260.variance, start_3);
        return probability_1 * _S261;
    }
    bool _S262 = !_S250;
    uint triangle_index_1;
    if(_S262)
    {
        uint _S263 = (fcptTriangleOffset((_S254.y)));
        uint _S264 = _S263 + _S254.z;
        triangle_index_1 = _S264;
    }
    else
    {
        triangle_index_1 = 4294967295U;
    }
    Matrix<float, 3, 3>  _S265 = (fcptWorldTriangle((_S254.y), (triangle_index_1)));
    float3  _S266 = cross_0(_S265.rows[int(1)] - _S265.rows[int(0)], _S265.rows[int(2)] - _S265.rows[int(0)]);
    bool _S267 = _S258 == 1U;
    float _S268 = _slang_select(_S267, 8.0f,1.0f);
    bool _S269 = _S258 == 2U;
    float _S270 = _slang_select(_S269, 6.28318548202514648f,_S268);
    float _S271 = solidAngle(probability_1, _S266 * make_float3 (_S270), light_point_0 - start_3);
    return _S271;
}

static __device__ float3  environment_0(float3  dir_3, uint depth_0, uint lobe_0)
{
    uint2  _S272 = (fcptEnvironmentMapSize());
    bool _S273 = all_0(_S272 > make_uint2 (1U));
    if(_S273)
    {
        float3  _S274 = (fcptEnvMapSample((dir_3), (depth_0), (lobe_0)));
        return _S274;
    }
    float3  _S275 = (fcptAmbient());
    return _S275;
}

static __device__ bool environmentMapped_0()
{
    uint2  _S276 = (fcptEnvironmentCdfSize());
    bool _S277 = !all_0(_S276 > make_uint2 (1U));
    if(_S277)
    {
        return false;
    }
    uint2  _S278 = (fcptEnvironmentMapSize());
    return all_0(_S278 > make_uint2 (1U));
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
    uint2  _S279 = (fcptEnvironmentCdfSize());
    uint2  _S280 = _S279 - make_uint2 (1U, 0U);
    float3  _S281 = skyFrame_0(dir_4);
    float2  _S282 = make_float2 ((F32_atan2((- _S281.z), (- _S281.x))) / 6.28318548202514648f + 0.5f, (F32_acos((clamp_0(_S281.y, -1.0f, 1.0f)))) / 3.14159274101257324f);
    float2  _S283 = make_float2 ((float)_S280.x, (float)_S280.y);
    float2  _S284 = _S282 * _S283;
    uint2  _S285 = make_uint2 ((uint)_S284.x, (uint)_S284.y);
    uint2  _S286 = min_0(_S285, _S280 - make_uint2 (1U));
    float4  _S287 = (fcptEnvironmentCdf((_S286)));
    float _S288 = _S287.y;
    uint _S289 = _S280.x;
    float4  _S290 = (fcptEnvironmentCdf((make_uint2 (_S289, _S286.y))));
    float _S291 = _S288 * _S290.y;
    return _S291 * float(_S289 * _S280.y) / (19.73921012878417969f * length_1(float2 {_S281.x, _S281.z}));
}

static __device__ float escapeWeight_0(float pdf_0, float3  dir_5)
{
    bool _S292 = pdf_0 <= 0.0f;
    bool _S293;
    if(_S292)
    {
        _S293 = true;
    }
    else
    {
        bool _S294 = environmentMapped_0();
        _S293 = !_S294;
    }
    if(_S293)
    {
        return 1.0f;
    }
    float _S295 = environmentPdf_0(dir_5);
    return pdf_0 / (pdf_0 + _S295);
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
    uint _S296 = hash(index_0);
    uint _S297 = hash(seed_3 ^ _S296);
    return _S297;
}

__device__ uint2  noiseOffset(uint k_0, uint size_0)
{
    return ((make_uint2 (k_0 * 3242174889U, k_0 * 2447445414U) >> make_uint2 (16U)) * make_uint2 (size_0)) >> make_uint2 (16U);
}

static __device__ uint noiseTexel_0(uint address_0, uint variable_0)
{
    uint _S298 = address_0 >> 22U;
    uint _S299 = _S298 / 32U;
    uint _S300 = (fkBlueNoiseSize());
    uint _S301 = variable_0 & 2147483647U;
    uint _S302 = stream(_S299, _S301);
    uint2  _S303 = make_uint2 (address_0 & 2047U, (address_0 >> 11U) & 2047U);
    uint2  _S304 = noiseOffset(_S301, _S300);
    uint2  _S305 = _S303 + _S304;
    uint2  _S306 = noiseOffset(4096U + _S299, _S300);
    uint2  _S307 = (_S305 + _S306 + make_uint2 (_S302, _S302 >> 16U)) & make_uint2 (_S300 - 1U);
    uint _S308 = (fkBlueNoise((_S307.x), (_S307.y), ((_S298 + ((_S299 * 2654435769U) >> 27U)) % 32U)));
    return _S308;
}

struct Random
{
    uint state;
    float value;
};

static __device__ Random Random_x24init_0(uint state_0, float value_0)
{
    Random _S309;
    (&_S309)->state = state_0;
    (&_S309)->value = value_0;
    return _S309;
}

__device__ Random pcg(uint state_1)
{
    uint _S310 = hash(state_1);
    float value_1 = float(_S310 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S310, value_1);
}

static __device__ float noiseValue_0(uint rank_0)
{
    return (float(rank_0 & 65535U) + 0.5f) / 6.5536e+04f;
}

__device__ __noinline__ float2  drawPair(uint address_1, uint variable_1)
{
    uint _S311 = noiseTexel_0(address_1, variable_1);
    bool _S312 = _S311 == 4294967295U;
    if(_S312)
    {
        uint _S313 = stream(address_1, variable_1);
        Random _S314 = pcg(_S313);
        Random _S315 = pcg(_S314.state);
        return make_float2 (_S314.value, _S315.value);
    }
    float _S316 = noiseValue_0(_S311);
    float _S317 = noiseValue_0(_S311 >> 16U);
    return make_float2 (_S316, _S317);
}

static __device__ SkySample SkySample_x24init_0(float3  dir_6, float3  radiance_0, float3  color_0, uint random_state_2)
{
    SkySample _S318;
    (&_S318)->dir = dir_6;
    (&_S318)->radiance = radiance_0;
    (&_S318)->color = color_0;
    (&_S318)->random_state = random_state_2;
    return _S318;
}

__device__ static const FixedArray<float, 243>  SPECTRAL_PRIMARIES_0 = { {
    0.028201999142766f, 9.99999997475242708e-07f, 0.97179698944091797f, 0.02820000052452087f, 0.0f, 0.97180002927780151f, 0.02819300070405006f, 0.0f, 0.97180700302124023f, 0.0281750001013279f, 0.0f, 0.9718250036239624f, 0.02813299931585789f, 0.0f, 0.97186702489852905f, 0.02804199978709221f, 0.0f, 0.9719579815864563f, 0.02786399982869625f, 0.0f, 0.97213602066040039f, 0.0275299996137619f, 0.0f, 0.9724699854850769f, 0.02692800015211105f, 0.0f, 0.97307199239730835f, 0.02592499926686287f, 0.0f, 0.97407501935958862f, 0.02444599941372871f, 0.0f, 0.97555398941040039f, 0.02258899994194508f, 0.0f, 0.97741097211837769f, 0.02068600058555603f, 0.0f, 0.97931402921676636f, 0.01939599961042404f, 0.0f, 0.98060399293899536f, 0.01972600072622299f, 0.0f, 0.9802740216255188f, 0.02305700071156025f, 0.0f, 0.97694301605224609f, 0.0282990001142025f, 0.00548999989405274f, 0.96621102094650269f, 0.02276800014078617f, 0.04560500010848045f, 0.93162697553634644f, 0.0118180001154542f, 0.11352799832820892f, 0.87465399503707886f, 0.00192399998195469f, 0.20037899911403656f, 0.79769700765609741f, 0.0f, 0.29692500829696655f, 0.70307499170303345f, 0.0f, 0.40064999461174011f, 0.5993499755859375f, 0.0f, 0.50742298364639282f, 0.49257698655128479f, 0.0f, 0.61289197206497192f, 0.38710799813270569f, 0.0f, 0.71311402320861816f, 0.28688600659370422f, 0.0f, 0.8042140007019043f, 0.1957859992980957f, 0.0f, 0.88220900297164917f, 0.11779099702835083f, 0.0f, 0.94313102960586548f, 0.05686900019645691f, 0.0f, 0.98336499929428101f, 0.01663500070571899f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99855601787567139f, 0.00144400005228817f, 0.0f, 0.97892600297927856f, 0.02107400074601173f, 0.03028500080108643f, 0.92923498153686523f, 0.04047999903559685f, 0.10447199642658234f, 0.84615302085876465f, 0.04937500134110451f, 0.21104000508785248f, 0.73897498846054077f, 0.04998499900102615f, 0.33820000290870667f, 0.61719298362731934f, 0.04460699856281281f, 0.47420701384544373f, 0.49019300937652588f, 0.03559999912977219f, 0.60847699642181396f, 0.3664110004901886f, 0.02511199936270714f, 0.73185497522354126f, 0.25317299365997314f, 0.01497200038284063f, 0.83687901496887207f, 0.15642799437046051f, 0.00669299997389317f, 0.91802400350570679f, 0.08053100109100342f, 0.00144499994348735f, 0.97194302082061768f, 0.02805699966847897f, 0.0f, 0.99879997968673706f, 0.00120000005699694f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999701976776123f, 9.99999997475242708e-07f, 1.99999999495048542e-06f, 0.99999499320983887f, 1.99999999495048542e-06f, 3.00000010611256585e-06f, 0.99999302625656128f, 1.99999999495048542e-06f, 4.99999987368937582e-06f, 0.99998897314071655f, 3.99999998990097083e-06f, 7.00000009601353668e-06f, 0.9999840259552002f, 6.00000021222513169e-06f, 0.00000999999974738f, 0.99997901916503906f, 0.0000079999999798f, 0.00001299999985349f, 0.99997401237487793f, 0.00000999999974738f, 0.0000159999999596f, 0.99997299909591675f, 0.00001200000042445f, 0.00001499999962107f, 0.99996697902679443f, 0.00001499999962107f, 0.00001800000063668f, 0.9999690055847168f, 0.00001499999962107f, 0.0000159999999596f, 0.9999619722366333f, 0.00001700000029814f, 0.00002099999983329f
} };
__device__ float upsample(float3  rgb_0, float wavelength_0)
{
    float _S319 = clamp_0((wavelength_0 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S320 = (U32_min((uint(_S319)), (79U)));
    uint _S321 = 3U * _S320;
    float3  _S322 = make_float3 (SPECTRAL_PRIMARIES_0[_S321], SPECTRAL_PRIMARIES_0[_S321 + 1U], SPECTRAL_PRIMARIES_0[_S321 + 2U]);
    float3  _S323 = make_float3 (SPECTRAL_PRIMARIES_0[_S321 + 3U], SPECTRAL_PRIMARIES_0[_S321 + 4U], SPECTRAL_PRIMARIES_0[_S321 + 5U]);
    return dot_0(rgb_0, _S322 + (_S323 - _S322) * make_float3 (_S319 - float(_S320)));
}

__device__ BSDFMaterial atWavelength(BSDFMaterial material_0, float wavelength_1)
{
    BSDFMaterial at_0 = material_0;
    float _S324 = upsample(material_0.albedo, wavelength_1);
    float3  _S325 = make_float3 (_S324);
    (&at_0)->albedo = _S325;
    float _S326 = upsample(material_0.emissive, wavelength_1);
    float3  _S327 = make_float3 (_S326);
    (&at_0)->emissive = _S327;
    float _S328 = upsample(material_0.absorption, wavelength_1);
    float3  _S329 = make_float3 (_S328);
    (&at_0)->absorption = _S329;
    float _S330 = upsample(material_0.specular_tint, wavelength_1);
    float3  _S331 = make_float3 (_S330);
    (&at_0)->specular_tint = _S331;
    float _S332 = upsample(material_0.translucent, wavelength_1);
    float3  _S333 = make_float3 (_S332);
    (&at_0)->translucent = _S333;
    float _S334 = upsample(material_0.sheen, wavelength_1);
    float3  _S335 = make_float3 (_S334);
    (&at_0)->sheen = _S335;
    float _S336 = upsample(material_0.coat_tint, wavelength_1);
    float3  _S337 = make_float3 (_S336);
    (&at_0)->coat_tint = _S337;
    return at_0;
}

__device__ BSDFMaterial pathMaterial(BSDFMaterial material_1, float wavelength_2)
{
    BSDFMaterial _S338;
    if(wavelength_2 > 0.0f)
    {
        BSDFMaterial _S339 = atWavelength(material_1, wavelength_2);
        _S338 = _S339;
    }
    else
    {
        _S338 = material_1;
    }
    return _S338;
}

static __device__ float3  negate_0(float3  x_12)
{
    return - x_12;
}

static __device__ float sign_0(float e_0)
{
    bool _S340 = e_0 < 0.0f;
    float _S341 = _slang_select(_S340, -1.0f,0.0f);
    bool _S342 = e_0 > 0.0f;
    float _S343 = _slang_select(_S342, 1.0f,_S341);
    return _S343;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S344;
    (&_S344)->tangent = tangent_0;
    (&_S344)->alphas = alphas_0;
    return _S344;
}

__device__ float3  tangentToWorld(float3  v_0, float3  n_1)
{
    float3  a_1 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S345 = (F32_abs((dot_0(n_1, a_1)))) > 0.9999847412109375f;
    float3  a_2;
    if(_S345)
    {
        float3  _S346 = make_float3 (1.0f, 0.0f, 0.0f);
        a_2 = _S346;
    }
    else
    {
        a_2 = a_1;
    }
    float3  _S347 = cross_0(n_1, a_2);
    float3  _S348 = ((((_S347)) * make_float3(rnorm3df(((_S347)).x, ((_S347)).y, ((_S347)).z))));
    float3  _S349 = cross_0(n_1, _S348);
    return make_float3 (v_0.x) * _S348 + make_float3 (v_0.y) * n_1 + make_float3 (v_0.z) * _S349;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_2, float3  n_i_0)
{
    float3  _S350;
    float _S351 = material_2.roughness;
    float _S352 = _S351 * _S351;
    bool _S353 = (material_2.anisotropy) == 0.0f;
    bool _S354;
    if(_S353)
    {
        _S354 = true;
    }
    else
    {
        _S354 = !(_S352 > 0.0f);
    }
    if(_S354)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    for(;;)
    {
        float3  _S355 = material_2.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_2.tangent));
        bool _S356 = (dot_0(_S355, _S355)) > 0.0f;
        if(_S356)
        {
            float3  _S357 = ((((_S355)) * make_float3(rnorm3df(((_S355)).x, ((_S355)).y, ((_S355)).z))));
            _S350 = _S357;
            break;
        }
        float3  _S358 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
        float3  _S359 = ((((_S358)) * make_float3(rnorm3df(((_S358)).x, ((_S358)).y, ((_S358)).z))));
        _S350 = _S359;
        break;
    }
    float _S360 = 6.28318548202514648f * material_2.anisotropic_rotation;
    float _S361 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_2.anisotropy))))));
    float _S362 = 1.0f / _S361;
    bool _S363 = (material_2.anisotropy) < 0.0f;
    float _S364 = _slang_select(_S363, _S362,_S361);
    return AnisotropicFrame_x24init_0(_S350 * make_float3 ((F32_cos((_S360)))) + cross_0(n_i_0, _S350) * make_float3 ((F32_sin((_S360)))), make_float2 (_S352 / _S364, _S352 * _S364));
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S365;
    (&_S365)->on = on_0;
    (&_S365)->albedo = albedo_0;
    return _S365;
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
    SheenProfile _S366 = SheenProfile_x24init_0(false, 0.0f);
    float _S367 = rgb_to_greyscale(material_3.sheen);
    bool _S368 = _S367 > 0.0f;
    SheenProfile profile_0;
    if(_S368)
    {
        float _S369 = clamp_0((F32_sqrt(((F32_max((dot_0(n_i_1, v_1)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S370 = (U32_min((uint(_S369)), (22U)));
        float _S371 = (F32_sqrt((0.05000000074505806f)));
        float _S372 = (F32_sqrt((0.00999999977648258f)));
        bool _S373 = (material_3.velvet) > 0.0f;
        float _S374 = _slang_select(_S373, _S372,_S371);
        float _S375 = (clamp_0((F32_sqrt(((F32_max((material_3.sheen_roughness), (0.0f)))))), _S374, 1.0f) - _S374) / (1.0f - _S374) * 23.0f;
        uint _S376 = (U32_min((uint(_S375)), (22U)));
        uint _S377 = _S370 * 24U + _S376;
        float _S378 = _S369 - float(_S370);
        float _S379 = _S375 - float(_S376);
        if(_S373)
        {
            uint _S380 = _S377 + 24U;
            float _S381 = VELVET_ALBEDO_0[_S377] + (VELVET_ALBEDO_0[_S380] - VELVET_ALBEDO_0[_S377]) * _S378;
            uint _S382 = _S377 + 1U;
            float _S383 = VELVET_ALBEDO_0[_S382] + (VELVET_ALBEDO_0[_S380 + 1U] - VELVET_ALBEDO_0[_S382]) * _S378;
            SheenProfile _S384 = SheenProfile_x24init_0(true, _S381 + (_S383 - _S381) * _S379);
            profile_0 = _S384;
        }
        else
        {
            uint _S385 = _S377 + 24U;
            float _S386 = SHEEN_ALBEDO_0[_S377] + (SHEEN_ALBEDO_0[_S385] - SHEEN_ALBEDO_0[_S377]) * _S378;
            uint _S387 = _S377 + 1U;
            float _S388 = SHEEN_ALBEDO_0[_S387] + (SHEEN_ALBEDO_0[_S385 + 1U] - SHEEN_ALBEDO_0[_S387]) * _S378;
            SheenProfile _S389 = SheenProfile_x24init_0(true, (F32_exp((_S386 + (_S388 - _S386) * _S379))));
            profile_0 = _S389;
        }
    }
    else
    {
        profile_0 = _S366;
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
    CoatFrame _S390;
    (&_S390)->normal = normal_3;
    (&_S390)->alpha = alpha_0;
    (&_S390)->ior = ior_0;
    return _S390;
}

__device__ __forceinline__ CoatFrame coatFrame(BSDFMaterial material_4, float3  n_2)
{
    CoatFrame _S391 = CoatFrame_x24init_0(make_float3 (0.0f), 0.0f, 0.0f);
    bool _S392 = (material_4.coat) > 0.0f;
    CoatFrame frame_0;
    if(_S392)
    {
        float3  _S393 = material_4.coat_normal;
        bool _S394 = (dot_0(_S393, _S393)) > 0.0f;
        float3  n_c_0;
        if(_S394)
        {
            float3  _S395 = material_4.coat_normal;
            float3  _S396 = ((((_S395)) * make_float3(rnorm3df(((_S395)).x, ((_S395)).y, ((_S395)).z))));
            n_c_0 = _S396;
        }
        else
        {
            n_c_0 = n_2;
        }
        float _S397 = sign_0(dot_0(n_c_0, n_2));
        float _S398 = material_4.coat_roughness;
        CoatFrame _S399 = CoatFrame_x24init_0(n_c_0 * make_float3 (_S397), _S398 * _S398, (F32_max((material_4.coat_ior), (1.00999999046325684f))));
        frame_0 = _S399;
    }
    else
    {
        frame_0 = _S391;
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
    float3  _S400 = make_float3 (0.0f);
    bool _S401 = (coat_frame_0.ior) > 0.0f;
    float3  series_0;
    if(_S401)
    {
        float _S402 = coat_frame_0.ior * coat_frame_0.ior;
        float _S403 = _S402 * _S402;
        float _S404 = coat_frame_0.ior - 1.0f;
        float _S405 = coat_frame_0.ior + 1.0f;
        float _S406 = _S402 - 1.0f;
        float _S407 = _S402 + 1.0f;
        float _S408 = _S403 - 1.0f;
        float _S409 = _S407 * _S408;
        float _S410 = 0.5f + _S404 * (3.0f * coat_frame_0.ior + 1.0f) / (6.0f * _S405 * _S405) + _S402 * _S406 * _S406 / (_S407 * _S407 * _S407) * (F32_log((_S404 / _S405))) - 2.0f * _S402 * coat_frame_0.ior * (_S402 + 2.0f * coat_frame_0.ior - 1.0f) / _S409 + 8.0f * _S403 * (_S403 + 1.0f) / (_S409 * _S408) * (F32_log((coat_frame_0.ior)));
        float _S411 = 1.0f - (1.0f - _S410) / _S402;
        float3  _S412 = make_float3 (1.0f) - material_5.albedo;
        float3  _S413 = clamp_1(material_5.albedo + _S412 / make_float3 (21.0f) - (make_float3 (1.0f) - material_5.specular_tint) * (material_5.albedo + _S412 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S400, make_float3 (1.0f));
        float3  _S414 = mix_0(material_5.albedo, _S413, material_5.metallic);
        float3  _S415 = material_5.coat_tint;
        float3  _S416 = _S415 * _S415 * make_float3 (1.0f - _S411) / (make_float3 (1.0f) - _S414 * make_float3 (_S411));
        series_0 = _S416;
    }
    else
    {
        series_0 = _S400;
    }
    return series_0;
}

__device__ __forceinline__ float3  reflectedHalf(float3  in_dir_0, float3  out_dir_0)
{
    float3  _S417 = negate_0(in_dir_0);
    float3  _S418 = _S417 + out_dir_0;
    float3  _S419 = ((((_S418)) * make_float3(rnorm3df(((_S418)).x, ((_S418)).y, ((_S418)).z))));
    return _S419;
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
    float _S420 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S421 = eta_i_0 / eta_o_0 * _S420;
    bool _S422 = _S421 < 1.0f;
    float kr_0;
    if(_S422)
    {
        float _S423 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S421 * _S421))))));
        bool _S424 = eta_i_0 == eta_o_0;
        float _S425 = _slang_select(_S424, cos_theta_0,_S423);
        float _S426 = eta_o_0 * cos_theta_0;
        float _S427 = eta_i_0 * _S425;
        float _S428 = (_S426 - _S427) / (_S426 + _S427);
        float _S429 = eta_i_0 * cos_theta_0;
        float _S430 = eta_o_0 * _S425;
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

static __device__ float3  refract_0(float3  i_7, float3  n_3, float eta_0)
{
    float _S433 = dot_0(n_3, i_7);
    float _S434 = 1.0f - eta_0 * eta_0 * (1.0f - _S433 * _S433);
    if(_S434 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_7 - make_float3 (eta_0 * _S433 + (F32_sqrt((_S434)))) * n_3;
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
    float _S435 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S435 / (_S435 + length_0(make_float3 (alphas_1.x * w_1.x, alphas_1.y * w_1.y, _S435)));
}

__device__ float smithG1(float alpha_1, float n_dot_x_0)
{
    bool _S436 = !(alpha_1 > 0.0f);
    if(_S436)
    {
        return 1.0f;
    }
    float _S437 = alpha_1 * alpha_1;
    return 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S437 + (1.0f - _S437) * n_dot_x_0 * n_dot_x_0))));
}

__device__ float maskingG1(float3  l_0, float3  n_i_2, float side_0, float alpha_2, AnisotropicFrame frame_1)
{
    bool _S438 = (frame_1.alphas.x) > 0.0f;
    if(_S438)
    {
        float3  _S439 = anisotropicLocal(l_0, frame_1.tangent, n_i_2 * make_float3 (side_0));
        float _S440 = anisotropicG1(_S439, frame_1.alphas);
        return _S440;
    }
    float _S441 = smithG1(alpha_2, (F32_max((side_0 * dot_0(n_i_2, l_0)), (0.0f))));
    return _S441;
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
    HalfTerms_0 _S442;
    (&_S442)->v_dot_h_0 = v_dot_h_1;
    (&_S442)->refracted_1 = refracted_2;
    (&_S442)->F_dielectric_0 = F_dielectric_1;
    (&_S442)->G1_l_0 = G1_l_1;
    return _S442;
}

struct CoatLayer_0
{
    float3  coat_0;
    float3  up_0;
    float3  through_0;
};

static __device__ CoatLayer_0 CoatLayer_x24init_0(float3  coat_1, float3  up_1, float3  through_1)
{
    CoatLayer_0 _S443;
    (&_S443)->coat_0 = coat_1;
    (&_S443)->up_0 = up_1;
    (&_S443)->through_0 = through_1;
    return _S443;
}

__device__ __forceinline__ float coatFresnel(float3  in_dir_1, float3  v_2, float3  coat_h_0, CoatFrame coat_frame_1, float eta_i_1, bool behind_0)
{
    float _S444 = dot_0(coat_frame_1.normal, reflect_0(in_dir_1, coat_h_0));
    float _S445 = (F32_abs((dot_0(v_2, coat_h_0))));
    float _S446 = eta_i_1 / coat_frame_1.ior * (F32_sqrt(((F32_max((1.0f - _S445 * _S445), (0.0f))))));
    float _S447 = (F32_sqrt(((F32_max((1.0f - _S446 * _S446), (0.0f))))));
    float _S448 = _slang_select(behind_0, _S447,_S445);
    float _S449 = _slang_select(behind_0, coat_frame_1.ior,1.0f);
    float _S450 = _slang_select(behind_0, 1.0f,coat_frame_1.ior);
    float _S451 = fresnel(_S448, _S449, _S450);
    float _S452 = smithG1(coat_frame_1.alpha, _S444);
    float _S453 = _S451 * _S452;
    bool _S454 = _S444 > 0.0f;
    float _S455 = _slang_select(_S454, _S453,0.0f);
    return _S455;
}

static __device__ Weights Weights_x24init_0(float v_dot_h_2, float3  refracted_3, float3  F_0, float reflect_weight_0, float3  diffuse_weight_0, float3  refract_weight_0, float p_diffuse_0, float p_reflect_0, float p_refract_0, float p_sheen_velvet_0, float p_toon_0, float3  sheen_0, float3  toon_0, float3  coat_2, float p_coat_0, float translucent_share_0)
{
    Weights _S456;
    (&_S456)->v_dot_h = v_dot_h_2;
    (&_S456)->refracted = refracted_3;
    (&_S456)->F = F_0;
    (&_S456)->reflect_weight = reflect_weight_0;
    (&_S456)->diffuse_weight = diffuse_weight_0;
    (&_S456)->refract_weight = refract_weight_0;
    (&_S456)->p_diffuse = p_diffuse_0;
    (&_S456)->p_reflect = p_reflect_0;
    (&_S456)->p_refract = p_refract_0;
    (&_S456)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S456)->p_toon = p_toon_0;
    (&_S456)->sheen = sheen_0;
    (&_S456)->toon = toon_0;
    (&_S456)->coat = coat_2;
    (&_S456)->p_coat = p_coat_0;
    (&_S456)->translucent_share = translucent_share_0;
    return _S456;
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
    float _S457 = rgb_to_greyscale(material_6.translucent);
    float _S458 = rgb_to_greyscale(material_6.albedo);
    float _S459 = _S457 / (_S458 + _S457);
    bool _S460 = _S457 > 0.0f;
    float _S461 = _slang_select(_S460, _S459,0.0f);
    return _S461;
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_2, float3  v_3, float3  n_i_3, float3  h_0, float3  coat_h_1, float3  ggx_n_0, float3  coat_n_0, AnisotropicFrame frame_2, SheenProfile sheen_profile_0, CoatFrame coat_frame_2, float3  coat_series_0, BSDFMaterial material_7, float eta_i_2, float eta_o_1)
{
    float _S462 = (F32_min(((F32_sqrt((material_7.specular_level))) * (F32_abs((eta_i_2 - eta_o_1))) / (eta_i_2 + eta_o_1)), (0.9999847412109375f)));
    float _S463 = _S462 * _S462;
    float _S464 = (1.0f + _S462) / (1.0f - _S462);
    float3  _S465 = make_float3 (1.0f);
    float3  _S466 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  scale_1;
    if(sheen_profile_0.on)
    {
        float _S467 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S468 = make_float3 (1.0f) - material_7.sheen * make_float3 (_S467);
        float _S469 = rgb_to_greyscale(material_7.sheen);
        float _S470 = _S469 * _S467;
        float3  _S471 = material_7.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S470;
        sheen_1 = _S471;
        scale_1 = _S468;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S466;
        scale_1 = _S465;
    }
    float _S472 = (F32_abs((material_7.toon.x)));
    bool _S473 = _S472 > 0.0f;
    float toon_component_0;
    float3  toon_1;
    if(_S473)
    {
        float _S474 = (F32_min((_S472), (1.0f)));
        float3  scale_2 = scale_1 * make_float3 (1.0f - _S474);
        float _S475 = rgb_to_greyscale(material_7.albedo);
        float _S476 = _S474 * _S475;
        float3  _S477 = make_float3 (_S474) * material_7.albedo;
        toon_component_0 = _S476;
        toon_1 = _S477;
        scale_1 = scale_2;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S466;
    }
    bool _S478 = (material_7.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S478)
    {
        float _S479 = frame_2.alphas.x;
        float _S480 = (F32_sqrt(((F32_min((_S479), (frame_2.alphas.y))))));
        bool _S481 = _S479 > 0.0f;
        float _S482 = _slang_select(_S481, _S480,material_7.roughness);
        float _S483 = _S482 * _S482;
        float _S484 = (F32_pow((_S483), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S483) / (1.0f + 1.28094995021820068f * _S483);
        bool _S485 = _S483 > 0.0f;
        float _S486 = _slang_select(_S485, _S484,0.0f);
        float _S487 = clamp_0(dot_0(n_i_3, v_3), 0.0f, 1.0f);
        float _S488 = _S483 * _S482;
        float _S489 = (F32_min((1.00064504146575928f - _S482 * (0.00375499995425344f + _S487 * (-0.04133399948477745f + _S487 * (-0.90938502550125122f + _S487 * 0.35275399684906006f))) - _S483 * (0.27602800726890564f + _S487 * (1.27023398876190186f + _S487 * 0.04740000143647194f)) - _S488 * (0.31452900171279907f - _S487 * 0.34830701351165771f) + _S488 * _S482 * 0.27229699492454529f), (1.0f)));
        float3  _S490 = make_float3 (1.0f) - material_7.albedo;
        float3  _S491 = clamp_1(material_7.albedo + _S490 / make_float3 (21.0f) - (make_float3 (1.0f) - material_7.specular_tint) * (material_7.albedo + _S490 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S466, _S465);
        float3  _S492 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - _S491 * make_float3 (_S486)), make_float3 (1.0f / (F32_max((_S489), (0.0000152587890625f)))));
        rebounce_0 = _S492;
    }
    else
    {
        rebounce_0 = _S465;
    }
    float _S493 = dot_0(h_0, v_3);
    float _S494 = (F32_abs((_S493)));
    bool _S495 = eta_i_2 > eta_o_1;
    float _S496 = _slang_select(_S495, _S464,1.0f);
    float _S497 = _slang_select(_S495, 1.0f,_S464);
    float _S498 = fresnel(_S494, _S496, _S497);
    float _S499 = eta_i_2 * eta_i_2;
    float _S500 = eta_o_1 * eta_o_1;
    bool _S501 = (_S499 * (1.0f - _S493 * _S493)) >= _S500;
    float3  _S502 = material_7.specular_tint * make_float3 (_S463);
    float3  _S503 = make_float3 (1.0f) - _S502;
    float _S504 = 1.0f - _S463;
    float3  _S505 = _S502 + _S503 * make_float3 (_S498 - _S463) / make_float3 (_S504);
    float3  _S506 = _slang_select(_S501, _S465,_S505);
    bool _S507 = (material_7.transmission) > 0.0f;
    bool _S508;
    if(_S507)
    {
        _S508 = !_S501;
    }
    else
    {
        _S508 = false;
    }
    float3  refracted_4;
    if(_S508)
    {
        float _S509 = eta_i_2 / eta_o_1;
        float3  _S510 = refract_0(in_dir_2, h_0, _S509);
        float3  _S511 = ((((_S510)) * make_float3(rnorm3df(((_S510)).x, ((_S510)).y, ((_S510)).z))));
        refracted_4 = _S511;
    }
    else
    {
        refracted_4 = _S466;
    }
    float _S512 = 1.0f - material_7.metallic;
    float _S513 = (1.0f - material_7.transmission) * _S512;
    bool _S514 = _S513 > 0.0f;
    float G1_l_2;
    if(_S514)
    {
        float _S515 = material_7.roughness;
        float _S516 = maskingG1(reflect_0(in_dir_2, h_0), n_i_3, 1.0f, _S515 * _S515, frame_2);
        G1_l_2 = _S516;
    }
    else
    {
        G1_l_2 = 0.0f;
    }
    HalfTerms_0 _S517 = HalfTerms_x24init_0(_S493, refracted_4, _S506, G1_l_2);
    CoatLayer_0 _S518 = CoatLayer_x24init_0(_S466, _S465, _S465);
    bool _S519 = (dot_0(coat_h_1, coat_h_1)) > 0.0f;
    CoatLayer_0 layer_0;
    if(_S519)
    {
        float _S520 = coatFresnel(in_dir_2, v_3, coat_h_1, coat_frame_2, eta_i_2, _S495);
        float _S521 = material_7.coat * _S520;
        float3  _S522 = material_7.coat_tint;
        float3  _S523 = _S522 * _S522;
        float3  _S524 = _slang_select(_S495, _S523,_S465);
        float3  _S525 = make_float3 (_S521) * _S524;
        float _S526 = 1.0f - _S520;
        bool _S527 = !_S495;
        float3  _S528 = _slang_select(_S527, coat_series_0,_S465);
        float3  _S529 = mix_0(_S465, make_float3 (_S526) * _S528, material_7.coat);
        float3  _S530 = mix_0(_S465, make_float3 (_S526) * material_7.coat_tint, material_7.coat);
        CoatLayer_0 _S531 = CoatLayer_x24init_0(_S525, _S529, _S530);
        layer_0 = _S531;
    }
    else
    {
        layer_0 = _S518;
    }
    float3  _S532 = scale_1 * layer_0.coat_0;
    float _S533 = rgb_to_greyscale(_S532);
    float3  F_metal_0;
    if(_S478)
    {
        float _S534 = (F32_min(((F32_abs((_S517.v_dot_h_0)))), (1.0f)));
        float _S535 = 1.0f - _S534;
        float _S536 = _S535 * _S535;
        float3  _S537 = make_float3 (1.0f) - material_7.albedo;
        float3  _S538 = material_7.albedo + _S537 * make_float3 (0.46266436576843262f);
        float3  _S539 = clamp_1(material_7.albedo + _S537 * make_float3 (_S536) * make_float3 (_S536) * make_float3 (_S535) - (make_float3 (1.0f) - material_7.specular_tint) * _S538 * make_float3 (_S534) * make_float3 (_S536) * make_float3 (_S536) * make_float3 (_S536) * make_float3 (17.65138435363769531f), _S466, _S465);
        F_metal_0 = _S539;
    }
    else
    {
        F_metal_0 = _S466;
    }
    float3  _S540 = mix_0(_S517.F_dielectric_0, F_metal_0 * rebounce_0, material_7.metallic);
    CoatLayer_0 _S541 = layer_0;
    float3  F_1 = _S540 * scale_1 * layer_0.up_0;
    float _S542 = rgb_to_greyscale(F_1);
    float3  _S543 = make_float3 (_S513) * (make_float3 (1.0f) - _S517.F_dielectric_0 * make_float3 (_S517.G1_l_0)) * scale_1;
    float3  _S544 = _S543 * _S541.up_0;
    float _S545 = material_7.transmission * _S512;
    float3  _S546 = make_float3 (_S545) * (make_float3 (1.0f) - _S517.F_dielectric_0) * scale_1;
    CoatLayer_0 _S547 = layer_0;
    float3  _S548 = _S546 * layer_0.through_0;
    float _S549 = (F32_max((_S542), (0.0f)));
    float _S550 = rgb_to_greyscale(_S544);
    float _S551 = (F32_max((_S550), (0.0f)));
    float _S552 = rgb_to_greyscale(_S548);
    float _S553 = length_0(_S517.refracted_1);
    float _S554 = sign_0(_S553);
    float _S555 = (F32_max((_S552 * _S554), (0.0f)));
    float _S556 = _S549 + _S551 + _S555 + toon_component_0 + _S533;
    float _S557 = (F32_min((sheen_component_0), (1.0f)));
    bool _S558 = sheen_component_0 > 0.0f;
    if(_S558)
    {
        _S508 = !(_S556 > 0.0f);
    }
    else
    {
        _S508 = false;
    }
    float _S559 = _slang_select(_S508, 1.0f,_S557);
    float _S560 = (1.0f - _S559) / (F32_max((_S556), (0.0000152587890625f)));
    float _S561 = _S551 * _S560;
    float _S562 = _S549 * _S560;
    float _S563 = _S555 * _S560;
    Weights _S564 = Weights_x24init_0(_S517.v_dot_h_0, _S517.refracted_1, F_1, 1.0f, _S544, _S548, _S561, _S562, _S563, _S559, toon_component_0 * _S560, sheen_1, toon_1, _S532, _S533 * _S560, 0.0f);
    bool _S565 = any_1(ggx_n_0 != h_0);
    Weights leaving_0;
    if(_S565)
    {
        float _S566 = dot_0(ggx_n_0, v_3);
        float _S567 = (F32_abs((_S566)));
        float _S568 = _slang_select(_S495, _S464,1.0f);
        float _S569 = _slang_select(_S495, 1.0f,_S464);
        float _S570 = fresnel(_S567, _S568, _S569);
        bool _S571 = (_S499 * (1.0f - _S566 * _S566)) >= _S500;
        float3  _S572 = _S502 + _S503 * make_float3 (_S570 - _S463) / make_float3 (_S504);
        float3  _S573 = _slang_select(_S571, _S465,_S572);
        if(_S507)
        {
            _S508 = !_S571;
        }
        else
        {
            _S508 = false;
        }
        if(_S508)
        {
            float _S574 = eta_i_2 / eta_o_1;
            float3  _S575 = refract_0(in_dir_2, ggx_n_0, _S574);
            float3  _S576 = ((((_S575)) * make_float3(rnorm3df(((_S575)).x, ((_S575)).y, ((_S575)).z))));
            refracted_4 = _S576;
        }
        else
        {
            refracted_4 = _S466;
        }
        if(_S514)
        {
            float _S577 = material_7.roughness;
            float _S578 = maskingG1(reflect_0(in_dir_2, ggx_n_0), n_i_3, 1.0f, _S577 * _S577, frame_2);
            G1_l_2 = _S578;
        }
        else
        {
            G1_l_2 = 0.0f;
        }
        HalfTerms_0 _S579 = HalfTerms_x24init_0(_S566, refracted_4, _S573, G1_l_2);
        float _S580 = rgb_to_greyscale(_S532);
        if(_S478)
        {
            float _S581 = (F32_min(((F32_abs((_S579.v_dot_h_0)))), (1.0f)));
            float _S582 = 1.0f - _S581;
            float _S583 = _S582 * _S582;
            float3  _S584 = make_float3 (1.0f) - material_7.albedo;
            float3  _S585 = material_7.albedo + _S584 * make_float3 (0.46266436576843262f);
            float3  _S586 = clamp_1(material_7.albedo + _S584 * make_float3 (_S583) * make_float3 (_S583) * make_float3 (_S582) - (make_float3 (1.0f) - material_7.specular_tint) * _S585 * make_float3 (_S581) * make_float3 (_S583) * make_float3 (_S583) * make_float3 (_S583) * make_float3 (17.65138435363769531f), _S466, _S465);
            F_metal_0 = _S586;
        }
        else
        {
            F_metal_0 = _S466;
        }
        float3  _S587 = mix_0(_S579.F_dielectric_0, F_metal_0 * rebounce_0, material_7.metallic);
        float3  F_2 = _S587 * scale_1 * _S541.up_0;
        float _S588 = rgb_to_greyscale(F_2);
        float3  _S589 = make_float3 (_S513) * (make_float3 (1.0f) - _S579.F_dielectric_0 * make_float3 (_S579.G1_l_0)) * scale_1 * _S541.up_0;
        float3  _S590 = make_float3 (_S545) * (make_float3 (1.0f) - _S579.F_dielectric_0) * scale_1 * _S547.through_0;
        float _S591 = (F32_max((_S588), (0.0f)));
        float _S592 = rgb_to_greyscale(_S589);
        float _S593 = (F32_max((_S592), (0.0f)));
        float _S594 = rgb_to_greyscale(_S590);
        float _S595 = sign_0(length_0(_S579.refracted_1));
        float _S596 = (F32_max((_S594 * _S595), (0.0f)));
        float _S597 = _S591 + _S593 + _S596 + toon_component_0 + _S580;
        if(_S558)
        {
            _S508 = !(_S597 > 0.0f);
        }
        else
        {
            _S508 = false;
        }
        float _S598 = _slang_select(_S508, 1.0f,_S557);
        float _S599 = (1.0f - _S598) / (F32_max((_S597), (0.0000152587890625f)));
        float _S600 = _S593 * _S599;
        float _S601 = _S591 * _S599;
        float _S602 = _S596 * _S599;
        Weights _S603 = Weights_x24init_0(_S579.v_dot_h_0, _S579.refracted_1, F_2, 1.0f, _S589, _S590, _S600, _S601, _S602, _S598, toon_component_0 * _S599, sheen_1, toon_1, _S532, _S580 * _S599, 0.0f);
        leaving_0 = _S603;
    }
    else
    {
        leaving_0 = _S564;
    }
    bool _S604 = any_1(coat_n_0 != coat_h_1);
    if(_S604)
    {
        _S508 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
    }
    else
    {
        _S508 = false;
    }
    Weights coated_0;
    if(_S508)
    {
        bool _S605 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
        if(_S605)
        {
            float _S606 = coatFresnel(in_dir_2, v_3, coat_n_0, coat_frame_2, eta_i_2, _S495);
            float _S607 = material_7.coat * _S606;
            float3  _S608 = material_7.coat_tint;
            float3  _S609 = _S608 * _S608;
            float3  _S610 = _slang_select(_S495, _S609,_S465);
            float3  _S611 = make_float3 (_S607) * _S610;
            float _S612 = 1.0f - _S606;
            bool _S613 = !_S495;
            float3  _S614 = _slang_select(_S613, coat_series_0,_S465);
            float3  _S615 = mix_0(_S465, make_float3 (_S612) * _S614, material_7.coat);
            float3  _S616 = mix_0(_S465, make_float3 (_S612) * material_7.coat_tint, material_7.coat);
            CoatLayer_0 _S617 = CoatLayer_x24init_0(_S611, _S615, _S616);
            layer_0 = _S617;
        }
        else
        {
            layer_0 = _S518;
        }
        float3  _S618 = scale_1 * layer_0.coat_0;
        float _S619 = rgb_to_greyscale(_S618);
        if(_S478)
        {
            float _S620 = (F32_min(((F32_abs((_S517.v_dot_h_0)))), (1.0f)));
            float _S621 = 1.0f - _S620;
            float _S622 = _S621 * _S621;
            float3  _S623 = make_float3 (1.0f) - material_7.albedo;
            float3  _S624 = material_7.albedo + _S623 * make_float3 (0.46266436576843262f);
            float3  _S625 = clamp_1(material_7.albedo + _S623 * make_float3 (_S622) * make_float3 (_S622) * make_float3 (_S621) - (make_float3 (1.0f) - material_7.specular_tint) * _S624 * make_float3 (_S620) * make_float3 (_S622) * make_float3 (_S622) * make_float3 (_S622) * make_float3 (17.65138435363769531f), _S466, _S465);
            F_metal_0 = _S625;
        }
        else
        {
            F_metal_0 = _S466;
        }
        float3  _S626 = mix_0(_S517.F_dielectric_0, F_metal_0 * rebounce_0, material_7.metallic);
        CoatLayer_0 _S627 = layer_0;
        float3  F_3 = _S626 * scale_1 * layer_0.up_0;
        float _S628 = rgb_to_greyscale(F_3);
        float3  _S629 = _S543 * _S627.up_0;
        float3  _S630 = _S546 * layer_0.through_0;
        float _S631 = (F32_max((_S628), (0.0f)));
        float _S632 = rgb_to_greyscale(_S629);
        float _S633 = (F32_max((_S632), (0.0f)));
        float _S634 = rgb_to_greyscale(_S630);
        float _S635 = sign_0(_S553);
        float _S636 = (F32_max((_S634 * _S635), (0.0f)));
        float _S637 = _S631 + _S633 + _S636 + toon_component_0 + _S619;
        if(_S558)
        {
            _S508 = !(_S637 > 0.0f);
        }
        else
        {
            _S508 = false;
        }
        float _S638 = _slang_select(_S508, 1.0f,_S557);
        float _S639 = (1.0f - _S638) / (F32_max((_S637), (0.0000152587890625f)));
        float _S640 = _S633 * _S639;
        float _S641 = _S631 * _S639;
        float _S642 = _S636 * _S639;
        Weights _S643 = Weights_x24init_0(_S517.v_dot_h_0, _S517.refracted_1, F_3, 1.0f, _S629, _S630, _S640, _S641, _S642, _S638, toon_component_0 * _S639, sheen_1, toon_1, _S618, _S619 * _S639, 0.0f);
        coated_0 = _S643;
    }
    else
    {
        coated_0 = _S564;
    }
    float _S644 = translucentShare(material_7);
    return Weights_x24init_0(leaving_0.v_dot_h, leaving_0.refracted, leaving_0.F, leaving_0.reflect_weight, _S564.diffuse_weight, leaving_0.refract_weight, _S564.p_diffuse, leaving_0.p_reflect, leaving_0.p_refract, _S564.p_sheen_velvet, _S564.p_toon, sheen_1, toon_1, coated_0.coat, coated_0.p_coat, _S644);
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_8, Weights w_2)
{
    float _S645 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S646 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S647 = 1.0f - w_2.translucent_share;
    bool _S648 = n_i_dot_l_0 < 0.0f;
    float _S649 = _slang_select(_S648, w_2.translucent_share,_S647);
    float _S650 = _S646 * _S649;
    bool _S651 = (w_2.translucent_share) > 0.0f;
    float _S652 = _slang_select(_S651, _S650,_S645);
    bool _S653 = n_i_dot_v_0 > 0.0f;
    float _S654 = _slang_select(_S653, _S652,0.0f);
    return _S654;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_1, float3  n_i_4, BSDFMaterial material_9, Weights w_3)
{
    bool _S655 = (dot_0(n_i_4, l_1)) < 0.0f;
    float3  _S656 = _slang_select(_S655, material_9.translucent,material_9.albedo);
    float _S657 = 1.0f - w_3.translucent_share;
    float _S658 = _slang_select(_S655, w_3.translucent_share,_S657);
    float3  _S659 = _S656 / make_float3 (_S658);
    bool _S660 = (w_3.translucent_share) > 0.0f;
    float3  _S661 = _slang_select(_S660, _S659,material_9.albedo);
    return w_3.diffuse_weight * _S661 / make_float3 (w_3.p_diffuse);
}

__device__ float anisotropicD(float3  h_1, float2  alphas_2)
{
    float _S662 = alphas_2.x;
    float _S663 = h_1.x / _S662;
    float _S664 = alphas_2.y;
    float _S665 = h_1.y / _S664;
    float _S666 = h_1.z;
    float _S667 = _S663 * _S663 + _S665 * _S665 + _S666 * _S666;
    return 1.0f / (F32_max((3.14159274101257324f * _S662 * _S664 * _S667 * _S667), (1.17549435082228751e-38f)));
}

__device__ float trowbridgeReitz(float alpha_3, float n_dot_h_0)
{
    float _S668 = alpha_3 * alpha_3;
    float _S669 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S668 * n_dot_h_0 * n_dot_h_0;
    return _S668 / (F32_max((3.14159274101257324f * _S669 * _S669), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_4, float3  h_2, float3  n_i_5, float n_i_dot_v_1, float alpha_4, AnisotropicFrame frame_3, float v_dot_h_3)
{
    float _S670 = dot_0(n_i_5, h_2);
    bool _S671 = (frame_3.alphas.x) > 0.0f;
    bool _S672;
    if(_S671)
    {
        float3  _S673 = anisotropicLocal(v_4, frame_3.tangent, n_i_5);
        float _S674 = anisotropicG1(_S673, frame_3.alphas);
        float3  _S675 = anisotropicLocal(h_2, frame_3.tangent, n_i_5);
        float _S676 = anisotropicD(_S675, frame_3.alphas);
        float _S677 = _S674 * _S676;
        float _S678 = _S677 * v_dot_h_3 / n_i_dot_v_1;
        bool _S679 = v_dot_h_3 > 0.0f;
        if(_S679)
        {
            _S672 = _S670 > 0.0f;
        }
        else
        {
            _S672 = false;
        }
        if(_S672)
        {
            _S672 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S672 = false;
        }
        float _S680 = _slang_select(_S672, _S678,0.0f);
        return _S680;
    }
    float _S681 = smithG1(alpha_4, n_i_dot_v_1);
    float _S682 = _S681 * v_dot_h_3;
    float _S683 = trowbridgeReitz(alpha_4, _S670);
    float _S684 = _S682 * _S683 / n_i_dot_v_1;
    bool _S685 = alpha_4 > 0.0f;
    if(_S685)
    {
        _S672 = v_dot_h_3 > 0.0f;
    }
    else
    {
        _S672 = false;
    }
    if(_S672)
    {
        _S672 = _S670 > 0.0f;
    }
    else
    {
        _S672 = false;
    }
    if(_S672)
    {
        _S672 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S672 = false;
    }
    float _S686 = _slang_select(_S672, _S684,0.0f);
    return _S686;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_0, Weights w_4, float eta_i_3, float eta_o_2)
{
    float _S687 = eta_i_3 * w_4.v_dot_h + eta_o_2 * l_dot_h_0;
    float _S688 = w_4.p_refract * pdf_h_0 * eta_o_2 * eta_o_2 * (F32_abs((l_dot_h_0))) / (_S687 * _S687);
    bool _S689 = eta_i_3 != eta_o_2;
    bool _S690;
    if(_S689)
    {
        _S690 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S690 = false;
    }
    float _S691 = _slang_select(_S690, _S688,0.0f);
    return _S691;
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
    bool _S692 = (material_10.ior) == 1.0f;
    float _S693 = _slang_select(_S692, 1.0f,G1_l_3);
    return w_5.refract_weight * make_float3 (_S693) * sqrt_0(material_10.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_1, Weights w_6)
{
    float _S694 = w_6.p_reflect * pdf_h_1 / (4.0f * w_6.v_dot_h);
    bool _S695 = pdf_h_1 > 0.0f;
    float _S696 = _slang_select(_S695, _S694,0.0f);
    return _S696;
}

__device__ __forceinline__ float3  reflectBSDF(float G1_l_4, Weights w_7)
{
    float3  _S697 = make_float3 (0.0f);
    float3  _S698 = make_float3 (w_7.reflect_weight * G1_l_4) * w_7.F / make_float3 (w_7.p_reflect);
    bool _S699 = (w_7.p_reflect) > 0.0f;
    float3  _S700 = _slang_select(_S699, _S698,_S697);
    return _S700;
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_8)
{
    float _S701 = w_8.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S702 = n_i_dot_l_1 > 0.0f;
    bool _S703;
    if(_S702)
    {
        _S703 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S703 = false;
    }
    float _S704 = _slang_select(_S703, _S701,0.0f);
    return _S704;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_5, float3  h_3, float3  n_i_6, BSDFMaterial material_11, Weights w_9)
{
    float _S705 = dot_0(n_i_6, h_3);
    float _S706 = (F32_max((dot_0(n_i_6, l_2)), (0.0f)));
    float _S707 = (F32_max((dot_0(n_i_6, v_5)), (0.0f)));
    bool _S708 = (material_11.velvet) > 0.0f;
    float f_1;
    if(_S708)
    {
        float _S709 = (F32_max((material_11.sheen_roughness), (0.00999999977648258f)));
        float _S710 = _S709 * _S709;
        float _S711 = (F32_max((1.0f - _S705 * _S705), (0.0000152587890625f)));
        float _S712 = (F32_exp((- _S705 * _S705 / (_S711 * _S710)))) / (3.14159274101257324f * _S710 * _S711 * _S711) * (F32_min((1.0f), (2.0f * _S705 * (F32_min((_S706), (_S707))) / (F32_max(((F32_abs((dot_0(h_3, v_5))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S706 * _S707), (0.0000152587890625f)));
        f_1 = _S712;
    }
    else
    {
        float _S713 = 1.0f / (F32_max((material_11.sheen_roughness), (0.05000000074505806f)));
        float _S714 = (2.0f + _S713) * (F32_pow(((F32_max((1.0f - _S705 * _S705), (0.0f)))), (0.5f * _S713))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S706 + _S707 - _S706 * _S707)), (0.0000152587890625f)));
        f_1 = _S714;
    }
    return w_9.sheen * make_float3 (f_1 * _S706 * 2.0f * 3.14159274101257324f / w_9.p_sheen_velvet);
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
    float _S715 = (F32_max((1.0f - (t_5 - a_3) / (F32_max((s_0), (0.0000152587890625f)))), (0.0f)));
    bool _S716 = t_5 < a_3;
    float _S717 = _slang_select(_S716, 1.0f,_S715);
    return _S717;
}

__device__ __forceinline__ float toonIntegral(float t_6, float a_4, float s_1, bool glossy_0)
{
    float _S718 = (F32_min((t_6), (a_4)));
    float _S719 = (F32_sin((_S718)));
    float _S720 = _S719 * _S719 / 2.0f;
    float _S721 = 1.0f - (F32_cos((_S718)));
    float _S722 = _slang_select(glossy_0, _S721,_S720);
    bool _S723 = t_6 > a_4;
    bool _S724;
    if(_S723)
    {
        _S724 = s_1 > 0.0f;
    }
    else
    {
        _S724 = false;
    }
    float integral_0;
    if(_S724)
    {
        if(glossy_0)
        {
            float _S725 = (F32_cos((a_4)));
            float _S726 = (F32_cos((t_6)));
            integral_0 = (1.0f + a_4 / s_1) * (_S725 - _S726) - ((F32_sin((t_6))) - t_6 * _S726 - ((F32_sin((a_4))) - a_4 * _S725)) / s_1;
        }
        else
        {
            float _S727 = 2.0f * a_4;
            float _S728 = (F32_cos((_S727)));
            float _S729 = 2.0f * t_6;
            float _S730 = (F32_cos((_S729)));
            integral_0 = (1.0f + a_4 / s_1) * (_S728 - _S730) / 4.0f - ((F32_sin((_S729))) / 8.0f - t_6 * _S730 / 4.0f - ((F32_sin((_S727))) / 8.0f - a_4 * _S728 / 4.0f)) / s_1;
        }
        float integral_1 = _S722 + integral_0;
        integral_0 = integral_1;
    }
    else
    {
        integral_0 = _S722;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_5, float s_2, float b_1, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S731;
    (&_S731)->glossy = glossy_1;
    (&_S731)->a = a_5;
    (&_S731)->s = s_2;
    (&_S731)->b = b_1;
    (&_S731)->norm = norm_0;
    (&_S731)->view = view_0;
    (&_S731)->axis = axis_0;
    return _S731;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_6, float3  n_i_7, BSDFMaterial material_12)
{
    float _S732 = material_12.toon.x;
    bool _S733 = _S732 < 0.0f;
    float _S734 = clamp_0(material_12.toon.y / _S732, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S735 = clamp_0(material_12.toon.z / _S732, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S736 = (F32_min((_S734 + _S735), (1.57079637050628662f)));
    float _S737 = dot_0(n_i_7, v_6);
    float _S738 = toonP((F32_acos(((F32_min((_S737), (1.0f)))))), _S734, _S735);
    float3  axis_1;
    if(_S733)
    {
        float3  _S739 = make_float3 (2.0f * _S737) * n_i_7 - v_6;
        float3  _S740 = ((((_S739)) * make_float3(rnorm3df(((_S739)).x, ((_S739)).y, ((_S739)).z))));
        axis_1 = _S740;
    }
    else
    {
        axis_1 = n_i_7;
    }
    float _S741 = toonIntegral(_S736, _S734, _S735, _S733);
    return ToonProfile_x24init_0(_S733, _S734, _S735, _S736, 6.28318548202514648f * _S741, _S738, axis_1);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_8, ToonProfile profile_1, Weights w_10)
{
    float _S742 = dot_0(n_i_8, l_3);
    float _S743 = dot_0(l_3, profile_1.axis);
    float _S744 = _slang_select(profile_1.glossy, _S743,_S742);
    float _S745 = (F32_acos((clamp_0(_S744, -1.0f, 1.0f))));
    float _S746 = toonP(_S745, profile_1.a, profile_1.s);
    float _S747 = w_10.p_toon * _S746;
    float _S748 = _slang_select(profile_1.glossy, 1.0f,_S742);
    float _S749 = _S747 * _S748 / profile_1.norm;
    bool _S750;
    if(profile_1.glossy)
    {
        _S750 = true;
    }
    else
    {
        _S750 = _S742 > 0.0f;
    }
    float _S751 = _slang_select(_S750, _S749,0.0f);
    return _S751;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_9, ToonProfile profile_2, Weights w_11)
{
    float _S752 = (F32_max((dot_0(n_i_9, l_4)), (0.0f)));
    float _S753 = _slang_select(profile_2.glossy, _S752,profile_2.view);
    return w_11.toon * make_float3 (_S753) / make_float3 (w_11.p_toon);
}

__device__ __forceinline__ float coatPDF(float3  v_7, float3  coat_h_2, CoatFrame coat_frame_3, Weights w_12)
{
    bool _S754 = !((coat_frame_3.alpha) > 0.0f);
    if(_S754)
    {
        return 0.0f;
    }
    float _S755 = dot_0(coat_frame_3.normal, v_7);
    float _S756 = smithG1(coat_frame_3.alpha, _S755);
    float _S757 = trowbridgeReitz(coat_frame_3.alpha, dot_0(coat_frame_3.normal, coat_h_2));
    return w_12.p_coat * (_S756 * _S757 / (4.0f * _S755));
}

__device__ __forceinline__ float3  coatBSDF(Weights w_13)
{
    return w_13.coat / make_float3 (w_13.p_coat);
}

__device__ __forceinline__ void BSDF(float3  in_dir_3, float3  out_dir_1, float3  n_6, BSDFMaterial material_13, float eta_i_4, float eta_o_3, bool refracted_5, Facets facets_0, FixedArray<float3 , 6>  * throughputs_0, FixedArray<float, 6>  * pdfs_0)
{
    float3  _S758 = negate_0(in_dir_3);
    float _S759 = dot_0(n_6, _S758);
    float _S760 = sign_0(_S759);
    float3  _S761 = n_6 * make_float3 (_S760);
    float _S762 = dot_0(_S761, out_dir_1);
    float _S763 = material_13.roughness;
    float _S764 = _S763 * _S763;
    AnisotropicFrame _S765 = anisotropicFrame(material_13, _S761);
    SheenProfile _S766 = sheenProfile(_S758, _S761, material_13);
    CoatFrame _S767 = coatFrame(material_13, _S761);
    float3  _S768 = coatSeries(_S767, material_13);
    float _S769 = rgb_to_greyscale(material_13.translucent);
    bool _S770 = _S769 > 0.0f;
    bool _S771 = (dot_0(n_6, out_dir_1) * _S759) < 0.0f;
    bool _S772 = (F32_abs((material_13.toon.x))) > 0.0f;
    float3  _S773 = facets_0.coat_h;
    bool _S774 = (dot_0(_S773, _S773)) > 0.0f;
    bool _S775;
    if(_S770)
    {
        _S775 = _S771;
    }
    else
    {
        _S775 = false;
    }
    bool _S776 = _S775 == refracted_5;
    bool _S777 = !refracted_5;
    if(_S777)
    {
        _S775 = _S772;
    }
    else
    {
        _S775 = false;
    }
    bool _S778;
    if(_S777)
    {
        _S778 = _S774;
    }
    else
    {
        _S778 = false;
    }
    float3  _S779 = make_float3 (0.0f);
    float3  ggx_n_1;
    if(refracted_5)
    {
        float3  _S780 = negate_0(make_float3 (eta_i_4) * _S758 + make_float3 (eta_o_3) * out_dir_1);
        float3  _S781 = ((((_S780)) * make_float3(rnorm3df(((_S780)).x, ((_S780)).y, ((_S780)).z))));
        float _S782 = sign_0(dot_0(_S781, _S761));
        float3  _S783 = _S781 * make_float3 (_S782);
        ggx_n_1 = _S783;
    }
    else
    {
        float3  _S784 = reflectedHalf(in_dir_3, out_dir_1);
        ggx_n_1 = _S784;
    }
    float3  _S785 = _slang_select(_S778, ggx_n_1,_S779);
    Weights _S786 = lobeWeights(in_dir_3, _S758, _S761, facets_0.h, facets_0.coat_h, ggx_n_1, _S785, _S765, _S766, _S767, _S768, material_13, eta_i_4, eta_o_3);
    FixedArray<float3 , 6>  _S787 = { { _S779, _S779, _S779, _S779, _S779, _S779 } };
    (*throughputs_0)[int(0)] = _S779;
    (*throughputs_0)[int(1)] = _S779;
    (*throughputs_0)[int(2)] = _S779;
    (*throughputs_0)[int(3)] = _S779;
    (*throughputs_0)[int(4)] = _S779;
    (*throughputs_0)[int(5)] = _S779;
    FixedArray<float, 6>  _S788 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
    (*pdfs_0)[int(0)] = 0.0f;
    (*pdfs_0)[int(1)] = 0.0f;
    (*pdfs_0)[int(2)] = 0.0f;
    (*pdfs_0)[int(3)] = 0.0f;
    (*pdfs_0)[int(4)] = 0.0f;
    (*pdfs_0)[int(5)] = 0.0f;
    bool _S789;
    if(_S776)
    {
        _S789 = (_S786.p_diffuse) > 0.0f;
    }
    else
    {
        _S789 = false;
    }
    if(_S789)
    {
        float _S790 = diffusePDF(_S762, (F32_abs((_S759))), material_13, _S786);
        (*pdfs_0)[int(0)] = _S790;
        float3  _S791 = diffuseBSDF(out_dir_1, _S761, material_13, _S786);
        (*throughputs_0)[int(0)] = _S791;
    }
    float _S792 = _slang_select(refracted_5, _S786.p_refract,_S786.p_reflect);
    bool _S793 = _S792 > 0.0f;
    if(_S793)
    {
        float _S794 = vndfPDF(_S758, ggx_n_1, _S761, (F32_abs((_S759))), _S764, _S765, _S786.v_dot_h);
        if(refracted_5)
        {
            float _S795 = refractPDF(dot_0(out_dir_1, ggx_n_1), _S794, _S786, eta_i_4, eta_o_3);
            (*pdfs_0)[int(1)] = _S795;
            float _S796 = maskingG1(out_dir_1, _S761, -1.0f, _S764, _S765);
            float3  _S797 = refractBSDF(_S796, material_13, _S786);
            (*throughputs_0)[int(1)] = _S797;
        }
        else
        {
            float _S798 = reflectPDF(_S794, _S786);
            (*pdfs_0)[int(2)] = _S798;
            float _S799 = maskingG1(out_dir_1, _S761, 1.0f, _S764, _S765);
            float3  _S800 = reflectBSDF(_S799, _S786);
            (*throughputs_0)[int(2)] = _S800;
        }
    }
    if(_S777)
    {
        _S789 = (_S786.p_sheen_velvet) > 0.0f;
    }
    else
    {
        _S789 = false;
    }
    if(_S789)
    {
        float _S801 = sheenVelvetPDF(_S762, (F32_abs((_S759))), _S786);
        (*pdfs_0)[int(3)] = _S801;
        float3  _S802 = sheenVelvetBSDF(out_dir_1, _S758, ggx_n_1, _S761, material_13, _S786);
        (*throughputs_0)[int(3)] = _S802;
    }
    if(_S775)
    {
        _S775 = (_S786.p_toon) > 0.0f;
    }
    else
    {
        _S775 = false;
    }
    if(_S775)
    {
        ToonProfile _S803 = toonProfile(_S758, _S761, material_13);
        float _S804 = toonPDF(out_dir_1, _S761, _S803, _S786);
        (*pdfs_0)[int(4)] = _S804;
        float3  _S805 = toonBSDF(out_dir_1, _S761, _S803, _S786);
        (*throughputs_0)[int(4)] = _S805;
    }
    if(_S778)
    {
        _S775 = (_S786.p_coat) > 0.0f;
    }
    else
    {
        _S775 = false;
    }
    if(_S775)
    {
        float _S806 = coatPDF(_S758, _S785, _S767, _S786);
        (*pdfs_0)[int(5)] = _S806;
        float3  _S807 = coatBSDF(_S786);
        (*throughputs_0)[int(5)] = _S807;
    }
    return;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_4, float3  dir_7, FKSurface * surface_1, BSDFMaterial * material_14, float2  eta_1, bool is_inside_2, Facets * facets_1, float pdf_1, FixedArray<float3 , 6>  * terms_0, FixedArray<float, 6>  * pdfs_1)
{
    bool _S808 = wrongSide_0(is_inside_2, false, dir_7, surface_1->geometry_n);
    BSDF(in_dir_4, dir_7, surface_1->smooth_n, *material_14, eta_1.x, eta_1.y, _S808, *facets_1, terms_0, pdfs_1);
    float3  _S809 = make_float3 (0.0f);
    uint i_11 = 0U;
    float3  f_2 = _S809;
    for(;;)
    {
        if(i_11 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S810 = ((*pdfs_1)[i_11]) > 0.0f;
        if(_S810)
        {
            float3  _S811 = (*terms_0)[i_11] * make_float3 ((*pdfs_1)[i_11]) / make_float3 ((*pdfs_1)[i_11] + pdf_1);
            (*terms_0)[i_11] = _S811;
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
    float3  _S812 = make_float3 (0.0f);
    bool shaded_0 = false;
    float3  world_0 = _S812;
    uint i_13 = 0U;
    float3  color_1 = _S812;
    for(;;)
    {
        if(i_13 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S813 = ((*pdfs_2)[i_13]) > 0.0f;
        if(_S813)
        {
            bool _S814 = (fcptWorldReadsPath());
            bool _S815;
            if(_S814)
            {
                _S815 = true;
            }
            else
            {
                _S815 = !shaded_0;
            }
            bool shaded_1;
            float3  world_1;
            if(_S815)
            {
                bool _S816 = i_13 == 5U;
                uint _S817 = _slang_select(_S816, 5U,i_13);
                bool _S818 = i_13 == 4U;
                uint _S819 = _slang_select(_S818, 6U,_S817);
                bool _S820 = i_13 == 3U;
                uint _S821 = _slang_select(_S820, 4U,_S819);
                float3  _S822 = (fcptEnvMapSample((dir_8), (depth_1), (_S821)));
                world_1 = _S822;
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
    uint2  _S823 = (fcptEnvironmentCdfSize());
    uint2  _S824 = make_uint2 (1U, 0U);
    uint2  _S825 = _S823 - _S824;
    float2  _S826 = drawPair(init_random_state_0, 6U);
    float2  _S827 = drawPair(init_random_state_0, 7U);
    uint _S828 = _S825.x;
    uint _S829 = searchCDF_0(make_uint2 (_S828, 0U), make_uint2 (0U, 1U), _S825.y, _S826.x);
    uint _S830 = searchCDF_0(make_uint2 (0U, _S829), _S824, _S828, _S826.y);
    float2  _S831 = make_float2 ((float)_S825.x, (float)_S825.y);
    float2  _S832 = (make_float2 (float(_S830), float(_S829)) + _S827) / _S831 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S833 = _S832.y;
    float _S834 = (F32_sin((_S833)));
    float _S835 = _S832.x;
    float3  _S836 = skyFrame_0(make_float3 (_S834 * (F32_cos((_S835))), (F32_cos((_S833))), _S834 * (F32_sin((_S835)))));
    float _S837 = environmentPdf_0(_S836);
    bool _S838 = !(_S837 > 0.0f);
    if(_S838)
    {
        float3  _S839 = make_float3 (0.0f);
        return SkySample_x24init_0(_S836, _S839, _S839, init_random_state_0);
    }
    BSDFMaterial _S840 = pathMaterial(surface_2->material, wavelength_3);
    BSDFMaterial _S841 = _S840;
    FixedArray<float3 , 6>  terms_2;
    FixedArray<float, 6>  pdfs_3;
    float3  _S842 = skyLobes_0(ray_0->unit_direction, _S836, surface_2, &_S841, eta_2, is_inside_3, facets_2, _S837, &terms_2, &pdfs_3);
    float3  _S843 = make_float3 (0.0f);
    bool _S844 = all_1(_S842 == _S843);
    if(_S844)
    {
        return SkySample_x24init_0(_S836, _S843, _S843, init_random_state_0);
    }
    bool _S845 = (fcptWorldReadsPath());
    float3  seen_0;
    if(_S845)
    {
        uint _S846 = context_2->depth + 1U;
        FixedArray<float3 , 6>  _S847 = terms_2;
        FixedArray<float, 6>  _S848 = pdfs_3;
        float3  _S849 = skyColor_0(_S836, &_S847, &_S848, _S846);
        seen_0 = _S849;
    }
    else
    {
        seen_0 = _S842;
    }
    float3  _S850 = skyRadiance_0(ray_0->origin, surface_2, is_inside_3, _S836, context_2, init_random_state_0);
    return SkySample_x24init_0(_S836, _S850, seen_0 * _S850, init_random_state_0);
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
    SampleBSDF _S851 = (fcptConnectHair((surface_3->hair), ((&surface_3->material)->albedo), ((&surface_3->material)->specular_tint), (in_dir_5), (light_1->dir)));
    float3  _S852 = _S851.throughput * make_float3 (_S851.pdf);
    float _S853 = light_1->density;
    float _S854 = 1.0f + _S851.pdf * _S851.pdf / (light_1->density * light_1->density);
    bool _S855;
    if(competing_0)
    {
        _S855 = _S853 > 0.0f;
    }
    else
    {
        _S855 = false;
    }
    float _S856 = _slang_select(_S855, _S854,1.0f);
    return _S852 / make_float3 (_S856) * light_1->radiance;
}

__device__ __noinline__ Random draw(uint address_2, uint variable_2)
{
    uint _S857 = noiseTexel_0(address_2, variable_2);
    bool _S858 = (variable_2 & 2147483648U) != 0U;
    bool _S859 = _S857 == 4294967295U;
    if(_S859)
    {
        uint _S860 = stream(address_2, variable_2 & 2147483647U);
        Random _S861 = pcg(_S860);
        if(_S858)
        {
            Random _S862 = pcg(_S861.state);
            return Random_x24init_0(address_2, _S862.value);
        }
        return Random_x24init_0(address_2, _S861.value);
    }
    uint _S863 = _slang_select(_S858, 16U,0U);
    float _S864 = noiseValue_0(_S857 >> _S863);
    return Random_x24init_0(address_2, _S864);
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_9, float3  radiance_1, float density_0, uint random_state_3)
{
    TreeSample _S865;
    (&_S865)->dir = dir_9;
    (&_S865)->radiance = radiance_1;
    (&_S865)->density = density_0;
    (&_S865)->random_state = random_state_3;
    return _S865;
}

__device__ uint pickChild(LightNode first_1, LightNode second_1, float3  p_11, float3  normal_4, float * pick_0, float * probability_3)
{
    float _S866 = importance(first_1, p_11, normal_4);
    float _S867 = importance(second_1, p_11, normal_4);
    float2  _S868 = make_float2 (_S866, _S867);
    bool _S869 = _S866 == 0.0f;
    bool _S870;
    if(_S869)
    {
        _S870 = _S867 == 0.0f;
    }
    else
    {
        _S870 = false;
    }
    if(_S870)
    {
        return 2U;
    }
    float _S871 = _S866 + _S867;
    bool _S872 = _S867 > 0.0f;
    if(_S872)
    {
        _S870 = (*pick_0 * _S871) >= _S866;
    }
    else
    {
        _S870 = false;
    }
    uint _S873 = uint(_S870);
    float _S874 = (F32_min(((*pick_0 * _S871 - float(_S873) * _S866) / _slang_vector_get_element(_S868, _S873)), (0.99999994039535522f)));
    *pick_0 = _S874;
    float _S875 = *probability_3 * (_slang_vector_get_element(_S868, _S873) / _S871);
    *probability_3 = _S875;
    return _S873;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_12, float u1_0, float u2_0)
{
    float3  _S876 = center_1 - p_12;
    float _S877 = radius_1 * radius_1 / dot_0(_S876, _S876);
    float _S878 = u1_0 * _S877 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S877), (0.0f)))))));
    float _S879 = 2.0f * u1_0;
    bool _S880 = _S877 >= 1.0f;
    float _S881 = _slang_select(_S880, _S879,_S878);
    float _S882 = (F32_sqrt(((F32_max((_S881 * (2.0f - _S881)), (0.0f))))));
    float _S883 = 6.28318548202514648f * u2_0;
    float3  _S884 = make_float3 (_S882 * (F32_cos((_S883))), 1.0f - _S881, _S882 * (F32_sin((_S883))));
    float3  _S885 = ((((_S876)) * make_float3(rnorm3df(((_S876)).x, ((_S876)).y, ((_S876)).z))));
    float3  _S886 = tangentToWorld(_S884, _S885);
    return _S886;
}

__device__ float3  pointLightRadiance(float3  color_3, float intensity_0, float radius_2)
{
    return color_3 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S887 = center_2 - ray_1->origin;
    float3  _S888 = ray_1->unit_direction;
    float _S889 = dot_0(_S887, ray_1->unit_direction);
    float3  _S890 = _S887 - make_float3 (_S889) * _S888;
    float _S891 = dot_0(_S890, _S890);
    float _S892 = radius_3 * radius_3;
    bool _S893 = _S891 > _S892;
    if(_S893)
    {
        return 4.294967296e+09f;
    }
    float _S894 = (F32_sqrt((_S892 - _S891)));
    float _S895 = _S889 - _S894;
    float _S896 = _S889 + _S894;
    bool _S897 = _S895 > 0.0000152587890625f;
    bool _S898;
    if(_S897)
    {
        _S898 = _S895 < max_len_0;
    }
    else
    {
        _S898 = false;
    }
    if(_S898)
    {
        return _S895;
    }
    bool _S899 = _S896 > 0.0000152587890625f;
    if(_S899)
    {
        _S898 = _S896 < max_len_0;
    }
    else
    {
        _S898 = false;
    }
    if(_S898)
    {
        return _S896;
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
    float _S900 = sign_0(dot_0(- dir_10, n_7));
    float3  _S901 = emissive_0 * make_float3 ((F32_max((_S900), (0.0f))));
    bool _S902 = ((true));
    float3  _S903 = _slang_select(_S902, emissive_0,_S901);
    return _S903;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_2, float3  geometry_n_1, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S904 = draw(init_random_state_1, 4U);
    float3  _S905 = make_float3 (0.0f);
    TreeSample _S906 = TreeSample_x24init_0(_S905, _S905, 0.0f, init_random_state_1);
    TreeSample sample_0 = _S906;
    float3  _S907 = _slang_select(sided_0, _S905,smooth_n_2);
    float3  _S908 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_2;
    float pick_1 = _S904.value;
    float probability_4 = 1.0f;
    uint n_8 = 0U;
    for(;;)
    {
        uint4  _S909 = (fcptLightNode((n_8)));
        if((_S909.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S910 = (fcptLightSecond((n_8)));
        uint _S911 = n_8 + 1U;
        LightNode _S912 = (fcptLightBounds((_S911)));
        LightNode _S913 = (fcptLightBounds((_S910)));
        uint _S914 = pickChild(_S912, _S913, origin_4, _S907, &pick_1, &probability_4);
        bool _S915 = _S914 > 1U;
        if(_S915)
        {
            return sample_0;
        }
        bool _S916 = _S914 == 1U;
        uint _S917 = _slang_select(_S916, _S910,_S911);
        n_8 = _S917;
    }
    bool _S918 = n_8 == 0U;
    bool _S919;
    if(_S918)
    {
        LightNode _S920 = (fcptLightBounds((0U)));
        float _S921 = importance(_S920, origin_4, _S907);
        _S919 = !(_S921 > 0.0f);
    }
    else
    {
        _S919 = false;
    }
    if(_S919)
    {
        return sample_0;
    }
    uint4  _S922 = (fcptLightNode((n_8)));
    bool _S923 = (fcptLampsUsed());
    if(_S923)
    {
        _S919 = (_S922.x) == 2U;
    }
    else
    {
        _S919 = false;
    }
    uint _S924 = _S922.w;
    bool _S925 = (fcptLampsUsed());
    uint _S926 = _slang_select(_S925, _S924,0U);
    float2  _S927 = make_float2 (0.0f);
    FKHit _S928 = Hit_x24init_0(_S927, 4294967295U, 0U, 0U, 0.0f);
    bool _S929;
    if(_S919)
    {
        _S929 = _S926 == 0U;
    }
    else
    {
        _S929 = false;
    }
    float3  start_4;
    float3  lift_n_0;
    float3  shadow_1;
    float3  emitter_point_0;
    FKHit emitter_0;
    if(_S929)
    {
        uint _S930 = _S922.y;
        FKLight _S931 = (fcptLight((_S930)));
        if(sided_0)
        {
            float _S932 = sign_0(dot_0(geometry_n_1, _S931.position - origin_4));
            float3  lift_n_1 = smooth_n_2 * make_float3 (_S932);
            float3  _S933 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            start_4 = _S933;
            lift_n_0 = lift_n_1;
        }
        else
        {
            start_4 = _S908;
            lift_n_0 = smooth_n_2;
        }
        bool _S934 = (_S931.variance) == 0.0f;
        if(_S934)
        {
            float3  _S935 = _S931.position - start_4;
            float3  _S936 = ((((_S935)) * make_float3(rnorm3df(((_S935)).x, ((_S935)).y, ((_S935)).z))));
            (&sample_0)->dir = _S936;
            float3  _S937 = _S931.color * make_float3 (_S931.intensity) / make_float3 (dot_0(_S935, _S935) * probability_4);
            (&sample_0)->radiance = _S937;
            shadow_1 = _S935;
            emitter_0 = _S928;
            emitter_point_0 = _S905;
        }
        else
        {
            float2  _S938 = drawPair(init_random_state_1, 5U);
            float3  _S939 = sampleSphere(_S931.position, _S931.variance, start_4, _S938.x, _S938.y);
            (&sample_0)->dir = _S939;
            float _S940 = sphereDensity(_S931.position, _S931.variance, start_4);
            float _S941 = probability_4 * _S940;
            (&sample_0)->density = _S941;
            float3  _S942 = pointLightRadiance(_S931.color, _S931.intensity, _S931.variance);
            float3  _S943 = _S942 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S943;
            FKRay _S944 = Ray_x24init_0(start_4, (&sample_0)->dir);
            float _S945 = raySphere_0(_S931.position, _S931.variance, &_S944, 4.294967296e+09f);
            float3  shadow_2 = (&sample_0)->dir * make_float3 (_S945);
            FKHit _S946 = Hit_x24init_0(_S927, _S930, 0U, 1U, 0.0f);
            float3  _S947 = start_4 + shadow_2;
            shadow_1 = shadow_2;
            emitter_0 = _S946;
            emitter_point_0 = _S947;
        }
    }
    else
    {
        bool _S948 = !_S919;
        uint triangle_index_2;
        if(_S948)
        {
            uint _S949 = (fcptTriangleOffset((_S922.y)));
            uint _S950 = _S949 + _S922.z;
            triangle_index_2 = _S950;
        }
        else
        {
            triangle_index_2 = 4294967295U;
        }
        uint _S951 = _S922.y;
        Matrix<float, 3, 3>  _S952 = (fcptWorldTriangle((_S951), (triangle_index_2)));
        float2  _S953 = drawPair(init_random_state_1, 5U);
        float _S954 = (F32_sqrt((_S953.x)));
        float _S955 = _S953.y;
        float2  _S956 = make_float2 (_S954 * (1.0f - _S955), _S954 * _S955);
        bool _S957 = _S926 == 1U;
        float2  uv_1;
        if(_S957)
        {
            float2  _S958 = make_float2 (2.0f) * _S953 - make_float2 (1.0f);
            uv_1 = _S958;
        }
        else
        {
            bool _S959 = _S926 == 2U;
            if(_S959)
            {
                float _S960 = 6.28318548202514648f * _S955;
                float2  _S961 = make_float2 (_S954) * make_float2 ((F32_cos((_S960))), (F32_sin((_S960))));
                uv_1 = _S961;
            }
            else
            {
                uv_1 = _S956;
            }
        }
        float _S962 = 1.0f - uv_1.x - uv_1.y;
        float _S963 = 1.0f - _S954;
        bool _S964 = _S926 == 0U;
        float _S965 = _slang_select(_S964, _S963,_S962);
        float3  _S966 = mul_0(make_float3 (_S965, uv_1.x, uv_1.y), _S952);
        float3  _S967 = cross_0(_S952.rows[int(1)] - _S952.rows[int(0)], _S952.rows[int(2)] - _S952.rows[int(0)]);
        if(_S919)
        {
            _S929 = !((dot_0(_S967, _S966 - origin_4)) > 0.0f);
        }
        else
        {
            _S929 = false;
        }
        if(_S929)
        {
            return sample_0;
        }
        if(sided_0)
        {
            float _S968 = sign_0(dot_0(geometry_n_1, _S966 - origin_4));
            float3  lift_n_2 = smooth_n_2 * make_float3 (_S968);
            float3  _S969 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            start_4 = _S969;
            lift_n_0 = lift_n_2;
        }
        else
        {
            bool _S970 = !((dot_0(smooth_n_2, _S966 - origin_4)) > 0.0f);
            if(_S970)
            {
                return sample_0;
            }
            start_4 = _S908;
            lift_n_0 = smooth_n_2;
        }
        FKHit _S971 = Hit_x24init_0(uv_1, _S951, triangle_index_2, uint(_S919), 0.0f);
        float3  _S972 = _S966 - start_4;
        float3  _S973 = ((((_S972)) * make_float3(rnorm3df(((_S972)).x, ((_S972)).y, ((_S972)).z))));
        (&sample_0)->dir = _S973;
        float _S974 = probability_4;
        float _S975 = _slang_select(_S957, 8.0f,1.0f);
        bool _S976 = _S926 == 2U;
        float _S977 = _slang_select(_S976, 6.28318548202514648f,_S975);
        float _S978 = solidAngle(_S974, _S967 * make_float3 (_S977), _S972);
        (&sample_0)->density = _S978;
        shadow_1 = _S972;
        emitter_0 = _S971;
        emitter_point_0 = _S966;
    }
    FKHit _S979 = emitter_0;
    float3  _S980 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, init_random_state_1, &_S979);
    bool _S981 = (emitter_0.instance_index) != 4294967295U;
    if(_S981)
    {
        bool _S982 = (fcptShadowFirst());
        bool _S983 = !_S982;
        if(_S983)
        {
            _S919 = true;
        }
        else
        {
            _S919 = !all_1(_S980 == _S905);
        }
    }
    else
    {
        _S919 = false;
    }
    if(_S919)
    {
        FKSurface _S984 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (init_random_state_1), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S984.random_state;
        float3  _S985 = emitted_0(_S984.material.emissive, (&sample_0)->dir, _S984.smooth_n);
        float3  _S986 = _slang_select(_S984.skip, _S905,_S985);
        float3  _S987 = _S986 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S987;
    }
    float3  _S988 = (&sample_0)->radiance * _S980;
    bool _S989 = all_1(_S980 == _S905);
    float3  _S990 = _slang_select(_S989, _S905,_S988);
    (&sample_0)->radiance = _S990;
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
    float _S991 = 1.0f / (1.0f + b_2 / a_6 * (b_2 / a_6));
    bool _S992 = b_2 > 0.0f;
    float _S993 = _slang_select(_S992, _S991,1.0f);
    return _S993;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_1, float3  light_point_1)
{
    bool _S994 = vertex_0->none;
    if(_S994)
    {
        return 1.0f;
    }
    uint _S995 = (fcptLightSlot((*hit_1)));
    float _S996 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S995, light_point_1);
    float _S997 = powerHeuristic(vertex_0->pdf, _S996);
    return _S997;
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
    bool _S998 = wavelength_4 > 0.0f;
    if(_S998)
    {
        float _S999 = upsample(f_4, wavelength_4);
        return weight_0 * make_float3 (_S999);
    }
    return f_4;
}

static __device__ uint extractBits_0(uint e_1, uint offset_0, uint count_1)
{
    return (e_1 >> offset_0) & ((1U << count_1) - 1U);
}

__device__ float3  safeDivide(float3  a_7, float3  b_3)
{
    float3  _S1000 = a_7 / b_3;
    float3  _S1001 = make_float3 (0.0f);
    bool3  _S1002 = b_3 == _S1001;
    float3  _S1003 = _slang_select(_S1002, _S1001,_S1000);
    return _S1003;
}

static __device__ uint insertBits_0(uint e_2, uint newbits_0, uint offset_1, uint count_2)
{
    uint _S1004 = (1U << count_2) - 1U;
    return (e_2 & (~(_S1004 << offset_1))) | ((newbits_0 & _S1004) << offset_1);
}

__device__ Reservoir withEnd(Reservoir r_2, uint end_type_0, uint end_0, float3  f_5)
{
    Reservoir candidate_0 = r_2;
    uint _S1005 = insertBits_0(r_2.path, end_0, 0U, 5U);
    uint _S1006 = insertBits_0(_S1005, end_type_0, 12U, 3U);
    (&candidate_0)->path = _S1006;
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
    float _S1007 = rgb_to_greyscale(abs_0(f_6));
    return _S1007;
}

__device__ void offer(Selection * sel_2, Reservoir candidate_1, float3  weight_1)
{
    float _S1008 = resamplingTarget(weight_1);
    bool _S1009 = _S1008 > 0.0f;
    bool _S1010;
    if(_S1009)
    {
        _S1010 = _S1008 < 3.00000000549775576e+38f;
    }
    else
    {
        _S1010 = false;
    }
    bool _S1011 = !_S1010;
    if(_S1011)
    {
        return;
    }
    bool _S1012 = sel_2->sums;
    if(_S1012)
    {
        float3  _S1013 = sel_2->color + weight_1;
        sel_2->color = _S1013;
        return;
    }
    float _S1014 = sel_2->w_sum + _S1008;
    sel_2->w_sum = _S1014;
    float3  _S1015 = sel_2->color + weight_1;
    sel_2->color = _S1015;
    Random _S1016 = pcg(sel_2->random_state);
    sel_2->random_state = _S1016.state;
    bool _S1017 = (_S1016.value * sel_2->w_sum) <= _S1008;
    if(_S1017)
    {
        sel_2->r = candidate_1;
    }
    return;
}

static __device__ Shift escape_0(Reservoir * r_3, bool replay_1, uint stop_0, uint rc_0, uint end_1, uint end_type_1, float scale_3, uint strata_0, Reservoir * chain_0, float3  chain_throughput_0, uint b_4, FKRay * ray_2, float3  throughput_0, float density_1, Vertex * prev_0, NEEVertex * nee_vertex_0, float sky_pdf_0, float3  spectral_weight_0, float wavelength_5, Selection * sel_3)
{
    Shift _S1018 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
    bool _S1019 = !nee_vertex_0->none;
    float _S1020 = _slang_select(_S1019, sky_pdf_0,0.0f);
    float3  _S1021 = ray_2->unit_direction;
    float _S1022 = escapeWeight_0(_S1020, ray_2->unit_direction);
    uint _S1023 = prev_0->lobe;
    bool _S1024 = (fcptFlagsEscapes());
    float3  _S1025 = environment_0(_S1021, b_4, (prev_0->lobe) | _slang_select(_S1024, 8U,0U));
    float3  _S1026 = pathColor(throughput_0 * _S1025, spectral_weight_0, wavelength_5);
    if(replay_1)
    {
        bool _S1027 = b_4 == stop_0;
        bool _S1028;
        if(_S1027)
        {
            _S1028 = rc_0 == 3U;
        }
        else
        {
            _S1028 = false;
        }
        if(_S1028)
        {
            return Shift_x24init_0(_S1026 * make_float3 (_S1022) / make_float3 (r_3->jac), density_1 / r_3->jac);
        }
        bool _S1029 = rc_0 == 0U;
        if(_S1029)
        {
            _S1028 = end_type_1 == 3U;
        }
        else
        {
            _S1028 = false;
        }
        if(_S1028)
        {
            _S1028 = b_4 == end_1;
        }
        else
        {
            _S1028 = false;
        }
        if(_S1028)
        {
            _S1028 = !prev_0->rough;
        }
        else
        {
            _S1028 = false;
        }
        if(_S1028)
        {
            return Shift_x24init_0(_S1026 * make_float3 (_S1022), 1.0f);
        }
        return _S1018;
    }
    Reservoir candidate_2 = *chain_0;
    uint _S1030 = chain_0->path;
    uint _S1031 = extractBits_0(chain_0->path, 10U, 2U);
    bool _S1032 = _S1031 == 1U;
    if(_S1032)
    {
        uint _S1033 = extractBits_0(_S1030, 5U, 5U);
        bool _S1034 = _S1033 == b_4;
        float _S1035 = _slang_select(_S1034, 1.0f,_S1022);
        float3  _S1036 = safeDivide(_S1026 * make_float3 (_S1035), chain_throughput_0);
        (&candidate_2)->radiance = _S1036;
    }
    else
    {
        bool _S1037 = prev_0->rough;
        if(_S1037)
        {
            uint _S1038 = insertBits_0(strata_0, b_4 + 1U, 5U, 5U);
            uint _S1039 = insertBits_0(_S1038, 3U, 10U, 2U);
            uint _S1040 = insertBits_0(_S1039, _S1023, 15U, 3U);
            bool _S1041 = prev_0->inside;
            uint _S1042 = _slang_select(_S1041, 1U,0U);
            uint _S1043 = insertBits_0(_S1040, _S1042, 22U, 1U);
            (&candidate_2)->path = _S1043;
            (&candidate_2)->jac = prev_0->pdf;
            (&candidate_2)->dir = _S1021;
        }
    }
    float3  _S1044 = _S1026 * make_float3 (_S1022);
    Reservoir _S1045 = withEnd(candidate_2, 3U, b_4, _S1044);
    offer(sel_3, _S1045, _S1044 * make_float3 (scale_3) / make_float3 (density_1));
    return _S1018;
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

__device__ void offerShifted(Selection * sel_4, Reservoir r_4, Shift shifted_0, float mis_0)
{
    Reservoir candidate_3 = r_4;
    float3  _S1046 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_3)->f = _S1046;
    float _S1047 = r_4.jac * shifted_0.jac;
    (&candidate_3)->jac = _S1047;
    offer(sel_4, candidate_3, make_float3 (mis_0) * shifted_0.f * make_float3 (r_4.w));
    return;
}

__device__ Reservoir finalize(Selection sel_5, float c_1)
{
    Reservoir r_5 = sel_5.r;
    float _S1048 = resamplingTarget((&r_5)->f);
    float _S1049 = sel_5.w_sum / _S1048;
    bool _S1050 = _S1048 > 0.0f;
    float _S1051 = _slang_select(_S1050, _S1049,0.0f);
    (&r_5)->w = _S1051;
    (&r_5)->c = c_1;
    return r_5;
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
    uint2  _S1052 = uint2 {global_invocation_id_0.x, global_invocation_id_0.y};
    int2  _S1053 = make_int2 ((int)_S1052.x, (int)_S1052.y);
    float3  _S1054 = make_float3 (0.0f);
    float2  _S1055 = make_float2 (0.0f);
    FKHit _S1056 = Hit_x24init_0(_S1055, 0U, 0U, 0U, 0.0f);
    Domain _S1057 = Domain_x24init_0(_S1054, _S1054, &_S1056, 0.0f, 0.0f, _S1055);
    Domain dom_5 = _S1057;
    bool _S1058 = (fcptCurrentDomain((_S1053), (&dom_5)));
    bool _S1059 = !_S1058;
    if(_S1059)
    {
        Reservoir _S1060 = (Reservoir{});
        fcptStoreReservoirPrevious((_S1053), (_S1060), ((&dom_5)->hit));
        return;
    }
    Reservoir _S1061 = (fcptLoadReservoirTemporal((_S1053)));
    FixedArray<int2 , 3>  partners_0;
    uint t_7 = 0U;
    uint domains_0 = 0U;
    float count_3 = 0.0f;
    float c_sum_0 = _S1061.c;
    for(;;)
    {
        uint _S1062 = (fcptRestirNeighbours());
        if(t_7 < _S1062)
        {
        }
        else
        {
            break;
        }
        int2  _S1063 = partner_0(_S1053, t_7);
        partners_0[t_7] = _S1063;
        Domain neighbor_0 = _S1057;
        bool _S1064 = (fcptCurrentDomain((_S1063), (&neighbor_0)));
        if(_S1064)
        {
            uint domains_1 = domains_0 | (1U << t_7);
            float count_4 = count_3 + 1.0f;
            uint4  _S1065 = (fcptReservoirTemporal((_S1063), (0U)));
            float c_sum_1 = c_sum_0 + (U32_asfloat((_S1065.w)));
            domains_0 = domains_1;
            count_3 = count_4;
            c_sum_0 = c_sum_1;
        }
        uint t_8 = t_7 + 1U;
        t_7 = t_8;
    }
    float _S1066 = _S1061.c / (F32_max((count_3), (1.0f)));
    float _S1067 = resamplingTarget(_S1061.f);
    bool _S1068 = count_3 == 0.0f;
    float _S1069 = _slang_select(_S1068, 1.0f,0.0f);
    Selection _S1070 = (Selection{});
    Selection sel_6 = _S1070;
    uint _S1071 = (fcptFrame());
    uint _S1072 = hash(_S1071);
    uint _S1073 = global_invocation_id_0.x;
    uint2  _S1074 = (fcptRenderSize());
    uint _S1075 = stream(_S1072, _S1073 + _S1074.x * global_invocation_id_0.y);
    uint _S1076 = stream(_S1075, 195U);
    (&sel_6)->random_state = _S1076;
    t_7 = 0U;
    float canonical_mis_0 = _S1069;
    for(;;)
    {
        uint _S1077 = (fcptRestirNeighbours());
        if(t_7 < _S1077)
        {
        }
        else
        {
            break;
        }
        int2  _S1078 = partners_0[t_7];
        bool _S1079 = ((domains_0 >> t_7) & 1U) != 0U;
        if(_S1079)
        {
            Reservoir _S1080 = (fcptLoadReservoirTemporal((_S1078)));
            uint4  _S1081 = (fcptShiftData((_S1078), (t_7)));
            float4  _S1082 = asfloat_0(_S1081);
            uint4  _S1083 = (fcptShiftData((_S1053), (t_7)));
            float4  _S1084 = asfloat_0(_S1083);
            float _S1085 = (_S1080.c + _S1066) / c_sum_0;
            bool _S1086 = _S1067 > 0.0f;
            float canonical_mis_1;
            if(_S1086)
            {
                float _S1087 = _S1085 * _S1066 * _S1067;
                float _S1088 = _S1066 * _S1067;
                float _S1089 = resamplingTarget(float3 {_S1084.x, _S1084.y, _S1084.z});
                float canonical_mis_2 = canonical_mis_0 + _S1087 / (_S1088 + _S1080.c * _S1089);
                canonical_mis_1 = canonical_mis_2;
            }
            else
            {
                canonical_mis_1 = canonical_mis_0;
            }
            float _S1090 = resamplingTarget(_S1080.f);
            float3  _S1091 = float3 {_S1082.x, _S1082.y, _S1082.z};
            Shift _S1092 = Shift_x24init_0(_S1091, _S1082.w);
            float _S1093 = _S1085 * _S1080.c * _S1090;
            float _S1094 = _S1080.c * _S1090;
            float _S1095 = resamplingTarget(_S1091);
            offerShifted(&sel_6, _S1080, _S1092, _S1093 / (_S1094 + _S1066 * _S1095));
            canonical_mis_0 = canonical_mis_1;
        }
        uint t_9 = t_7 + 1U;
        t_7 = t_9;
    }
    offerShifted(&sel_6, _S1061, Shift_x24init_0(_S1061.f, 1.0f), canonical_mis_0);
    Reservoir _S1096 = finalize(sel_6, c_sum_0);
    fcptStoreReservoirPrevious((_S1053), (_S1096), ((&dom_5)->hit));
    fcptStorePreviousLayer((_S1053), (5U), (make_uint4 (asuint_0((&(&dom_5)->hit)->uv).x, asuint_0((&(&dom_5)->hit)->uv).y, 0U, 0U)));
    fcptAddColor((_S1053), (make_float4 ((&sel_6)->color.x, (&sel_6)->color.y, (&sel_6)->color.z, 0.0f)));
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
    uint _S1097 = queuedShift_0(workgroup_id_1, local_invocation_index_1);
    bool _S1098 = _S1097 != 4294967295U;
    if(_S1098)
    {
        uint2  _S1099 = make_uint2 (_S1097, _S1097 >> 14U) & make_uint2 (16383U);
        int2  _S1100 = make_int2 ((int)_S1099.x, (int)_S1099.y);
        ShiftJob _S1101 = (ShiftJob{});
        ShiftJob shift_job_0 = _S1101;
        Shift _S1102 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
        uint _S1103 = _S1097 >> 28U;
        bool _S1104 = spatialJob_0(_S1100, _S1103, &shift_job_0, true);
        Shift shifted_1;
        if(_S1104)
        {
            Domain _S1105 = (&shift_job_0)->dom;
            Reservoir _S1106 = (&shift_job_0)->r;
            Shift _S1107 = passShift_0(&_S1105, &_S1106);
            shifted_1 = _S1107;
        }
        else
        {
            shifted_1 = _S1102;
        }
        fcptStoreShiftData((_S1100), (_S1103), (make_uint4 (asuint_1(shifted_1.f).x, asuint_1(shifted_1.f).y, asuint_1(shifted_1.f).z, (F32_asuint((shifted_1.jac))))));
    }
    return;
}

static __device__ void restir_temporal_shift_0(uint3  workgroup_id_2, uint local_invocation_index_2)
{
    uint _S1108 = queuedShift_0(workgroup_id_2, local_invocation_index_2);
    bool _S1109 = _S1108 != 4294967295U;
    if(_S1109)
    {
        uint2  _S1110 = make_uint2 (_S1108, _S1108 >> 14U) & make_uint2 (16383U);
        int2  _S1111 = make_int2 ((int)_S1110.x, (int)_S1110.y);
        int2  _S1112 = storedNeighbor_0(_S1111);
        uint _S1113 = _S1108 >> 28U;
        Shift _S1114 = temporalShiftAt_0(_S1111, _S1112, _S1113);
        fcptStoreTemporalShift((_S1111), (_S1113), (make_uint4 (asuint_1(_S1114.f).x, asuint_1(_S1114.f).y, asuint_1(_S1114.f).z, (F32_asuint((_S1114.jac))))));
    }
    return;
}

static __device__ float interpolate_0(float a_8, float b_5, float t_10)
{
    return a_8 + (b_5 - a_8) * t_10;
}

static __device__ void restir_temporal_0(uint3  global_invocation_id_1)
{
    uint2  _S1115 = uint2 {global_invocation_id_1.x, global_invocation_id_1.y};
    int2  _S1116 = make_int2 ((int)_S1115.x, (int)_S1115.y);
    float3  _S1117 = make_float3 (0.0f);
    float2  _S1118 = make_float2 (0.0f);
    FKHit _S1119 = Hit_x24init_0(_S1118, 0U, 0U, 0U, 0.0f);
    Domain _S1120 = Domain_x24init_0(_S1117, _S1117, &_S1119, 0.0f, 0.0f, _S1118);
    Domain dom_6 = _S1120;
    bool _S1121 = (fcptCurrentDomain((_S1116), (&dom_6)));
    bool _S1122 = !_S1121;
    if(_S1122)
    {
        Reservoir _S1123 = (Reservoir{});
        fcptStoreReservoirTemporal((_S1116), (_S1123), ((&dom_6)->hit));
        return;
    }
    Reservoir _S1124 = (fcptLoadReservoirInitial((_S1116)));
    bool _S1125 = (fcptTemporalQueued());
    bool _S1126 = (fcptSceneUnchanged());
    bool _S1127;
    if(_S1126)
    {
        _S1127 = true;
    }
    else
    {
        _S1127 = !_S1125;
    }
    int2  _S1128;
    if(_S1127)
    {
        int2  _S1129 = sampleNeighbor_0(_S1116, _S1124.seed);
        _S1128 = _S1129;
    }
    else
    {
        int2  _S1130 = storedNeighbor_0(_S1116);
        _S1128 = _S1130;
    }
    bool _S1131 = (_S1128.x) >= int(0);
    Reservoir r_6;
    if(_S1131)
    {
        Reservoir _S1132 = (fcptLoadReservoirPrevious((_S1128)));
        float _S1133 = (F32_min((_S1132.c), (20.0f)));
        uint _S1134 = (fcptRestirDecorrelation());
        bool _S1135 = _S1134 == 1U;
        float c_t_0;
        if(_S1135)
        {
            uint4  _S1136 = (fcptDuplication((_S1128)));
            float _S1137 = (U32_asfloat((_S1136.x)));
            float _S1138 = interpolate_0(20.0f, 1.0f, (F32_pow((_S1137), (0.10000000149011612f))));
            float _S1139 = (F32_min((_S1132.c), (_S1138)));
            c_t_0 = _S1139;
        }
        else
        {
            c_t_0 = _S1133;
        }
        bool _S1140 = (fcptSceneUnchanged());
        float4  _S1141 = make_float4 (_S1132.f.x, _S1132.f.y, _S1132.f.z, 1.0f);
        bool _S1142 = !_S1140;
        if(_S1142)
        {
            _S1127 = _S1125;
        }
        else
        {
            _S1127 = false;
        }
        float4  to_current_0;
        if(_S1127)
        {
            uint4  _S1143 = (fcptTemporalShift((_S1116), (0U)));
            float4  _S1144 = asfloat_0(_S1143);
            to_current_0 = _S1144;
        }
        else
        {
            if(_S1142)
            {
                _S1127 = !_S1125;
            }
            else
            {
                _S1127 = false;
            }
            if(_S1127)
            {
                Shift _S1145 = temporalShiftAt_0(_S1116, _S1128, 0U);
                float4  _S1146 = make_float4 (_S1145.f.x, _S1145.f.y, _S1145.f.z, _S1145.jac);
                to_current_0 = _S1146;
            }
            else
            {
                to_current_0 = _S1141;
            }
        }
        Domain own_1 = _S1120;
        if(_S1140)
        {
            _S1127 = true;
        }
        else
        {
            bool _S1147 = (fcptPreviousScenes());
            bool _S1148 = !_S1147;
            if(_S1148)
            {
                _S1127 = (_S1124.w) > 0.0f;
            }
            else
            {
                _S1127 = false;
            }
            if(_S1127)
            {
                bool _S1149 = (fcptStoredDomainInitial((_S1116), (_S1124.seed), (&own_1)));
                _S1127 = _S1149;
            }
            else
            {
                _S1127 = false;
            }
            if(_S1127)
            {
                Domain _S1150 = (fcptPreviousDomain((_S1128), (_S1124.seed)));
                Domain _S1151 = _S1150;
                Domain _S1152 = own_1;
                bool _S1153 = sameDomain_0(&_S1151, &_S1152);
                _S1127 = _S1153;
            }
            else
            {
                _S1127 = false;
            }
        }
        float4  _S1154 = make_float4 (_S1124.f.x, _S1124.f.y, _S1124.f.z, 1.0f);
        bool _S1155 = !_S1127;
        if(_S1155)
        {
            _S1127 = _S1125;
        }
        else
        {
            _S1127 = false;
        }
        float4  to_previous_0;
        if(_S1127)
        {
            uint4  _S1156 = (fcptTemporalShift((_S1116), (1U)));
            float4  _S1157 = asfloat_0(_S1156);
            to_previous_0 = _S1157;
        }
        else
        {
            if(_S1155)
            {
                _S1127 = !_S1125;
            }
            else
            {
                _S1127 = false;
            }
            if(_S1127)
            {
                Shift _S1158 = temporalShiftAt_0(_S1116, _S1128, 1U);
                float4  _S1159 = make_float4 (_S1158.f.x, _S1158.f.y, _S1158.f.z, _S1158.jac);
                to_previous_0 = _S1159;
            }
            else
            {
                to_previous_0 = _S1154;
            }
        }
        float _S1160 = resamplingTarget(_S1124.f);
        float _S1161 = resamplingTarget(_S1132.f);
        Selection _S1162 = (Selection{});
        Selection sel_7 = _S1162;
        uint _S1163 = (fcptFrame());
        uint _S1164 = hash(_S1163);
        uint _S1165 = global_invocation_id_1.x;
        uint2  _S1166 = (fcptRenderSize());
        uint _S1167 = stream(_S1164, _S1165 + _S1166.x * global_invocation_id_1.y);
        uint _S1168 = stream(_S1167, 194U);
        (&sel_7)->random_state = _S1168;
        float _S1169 = _S1124.c * _S1160;
        float4  _S1170 = to_previous_0;
        float _S1171 = resamplingTarget(float3 {_S1170.x, _S1170.y, _S1170.z});
        float _S1172 = _S1169 / (_S1169 + c_t_0 * _S1171);
        float _S1173 = c_t_0 * _S1161;
        float4  _S1174 = to_current_0;
        float3  _S1175 = float3 {_S1174.x, _S1174.y, _S1174.z};
        float _S1176 = resamplingTarget(_S1175);
        float _S1177 = _S1173 / (_S1173 + _S1124.c * _S1176);
        float2  _S1178 = make_float2 (_S1172, _S1177);
        offerShifted(&sel_7, _S1124, Shift_x24init_0(_S1124.f, 1.0f), _S1172);
        offerShifted(&sel_7, _S1132, Shift_x24init_0(_S1175, to_current_0.w), _S1177);
        Reservoir _S1179 = finalize(sel_7, _S1124.c + c_t_0);
        r_6 = _S1179;
    }
    else
    {
        r_6 = _S1124;
    }
    fcptStoreReservoirTemporal((_S1116), (r_6), ((&dom_6)->hit));
    return;
}

__device__ uint noiseOrigin(uint2  p_13, uint k_1)
{
    uint _S1180 = ((p_13.x) >> 11U) | (((p_13.y) >> 11U) << 4U);
    uint _S1181 = 8192U + (k_1 >> 10U) + (_S1180 << 20U);
    uint _S1182 = (fkBlueNoiseSize());
    uint2  _S1183 = noiseOffset(_S1181, _S1182);
    uint2  _S1184 = (p_13 + _S1183) & make_uint2 (2047U);
    return ((_S1184.x) | ((_S1184.y) << 11U)) | ((k_1 & 1023U) << 22U);
}

__device__ uint wavelengthStratum(uint pixel_0, uint n_9)
{
    uint _S1185 = stream(pixel_0, 512U);
    return (_S1185 + n_9 * 2654435769U) >> 25U;
}

static __device__ void restir_initial_0(uint3  global_invocation_id_2)
{
    uint2  _S1186 = uint2 {global_invocation_id_2.x, global_invocation_id_2.y};
    int2  _S1187 = make_int2 ((int)_S1186.x, (int)_S1186.y);
    float3  _S1188 = make_float3 (0.0f);
    float2  _S1189 = make_float2 (0.0f);
    FKHit _S1190 = Hit_x24init_0(_S1189, 0U, 0U, 0U, 0.0f);
    Domain _S1191 = Domain_x24init_0(_S1188, _S1188, &_S1190, 0.0f, 0.0f, _S1189);
    Domain dom_7 = _S1191;
    bool _S1192 = (fcptCurrentDomain((_S1187), (&dom_7)));
    bool _S1193 = !_S1192;
    if(_S1193)
    {
        Reservoir _S1194 = (Reservoir{});
        fcptStoreReservoirInitial((_S1187), (_S1194), ((&dom_7)->hit));
        return;
    }
    uint _S1195 = global_invocation_id_2.x;
    uint2  _S1196 = (fcptRenderSize());
    uint _S1197 = _S1195 + _S1196.x * global_invocation_id_2.y;
    uint _S1198 = (fcptFrame());
    uint _S1199 = hash(_S1198);
    uint _S1200 = stream(_S1199, _S1197);
    Selection _S1201 = (Selection{});
    Selection initial_0 = _S1201;
    uint _S1202 = stream(_S1200, 193U);
    (&initial_0)->random_state = _S1202;
    bool _S1203 = (fcptRestirUsed());
    bool _S1204 = !_S1203;
    (&initial_0)->sums = _S1204;
    uint _S1205 = stream(_S1200, 0U);
    (&(&initial_0)->r)->seed = _S1205;
    FKHit _S1206 = (&dom_7)->hit;
    uint _S1207 = (fcptSamples());
    float _S1208 = 1.0f / float(_S1207);
    FKHit hit_2 = _S1206;
    uint i_20 = 0U;
    float3  seen_1 = _S1188;
    for(;;)
    {
        uint _S1209 = (fcptSamples());
        if(i_20 < _S1209)
        {
        }
        else
        {
            break;
        }
        Reservoir _S1210 = (Reservoir{});
        Reservoir r_7 = _S1210;
        uint _S1211 = (fcptFrame());
        uint _S1212 = (fcptSamples());
        uint _S1213 = _S1211 * _S1212 + i_20;
        uint _S1214 = noiseOrigin(_S1186, _S1213);
        (&r_7)->seed = _S1214;
        uint _S1215 = insertBits_0(0U, 1U, 24U, 1U);
        uint _S1216 = wavelengthStratum(_S1197, _S1213);
        uint _S1217 = insertBits_0(_S1215, _S1216, 25U, 7U);
        (&r_7)->path = _S1217;
        Domain path_0 = dom_7;
        bool _S1218 = seedDomain_0(_S1187, (&r_7)->seed, &path_0);
        bool _S1219 = !_S1218;
        if(_S1219)
        {
            float3  _S1220 = (fcptMissed((_S1187), (path_0), (_S1208)));
            float3  seen_2 = seen_1 + _S1220;
            seen_1 = seen_2;
            uint i_21 = i_20 + 1U;
            i_20 = i_21;
            continue;
        }
        Domain _S1221 = path_0;
        Reservoir _S1222 = r_7;
        Shift _S1223 = passWalk_0(&_S1221, &_S1222, false, _S1208, &initial_0);
        bool _S1224 = ((&(&initial_0)->r)->seed) == ((&r_7)->seed);
        FKHit hit_3;
        if(_S1224)
        {
            FKHit _S1225 = (&path_0)->hit;
            hit_3 = _S1225;
        }
        else
        {
            hit_3 = hit_2;
        }
        hit_2 = hit_3;
        uint i_21 = i_20 + 1U;
        i_20 = i_21;
    }
    uint _S1226 = (fcptSamples());
    float3  seen_3 = seen_1 + (&initial_0)->glow / make_float3 (float(_S1226));
    float3  _S1227 = seen_3 + (&initial_0)->color;
    bool _S1228 = (&initial_0)->sums;
    float3  _S1229 = _slang_select(_S1228, _S1227,seen_3);
    fcptAddColor((_S1187), (make_float4 (_S1229.x, _S1229.y, _S1229.z, 1.0f)));
    Reservoir _S1230 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S1187), (_S1230), (hit_2));
    return;
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_2, float3  origin_5, float3  smooth_n_3, float3  start_5)
{
    NEEVertex _S1231;
    (&_S1231)->none = none_0;
    (&_S1231)->pdf = pdf_2;
    (&_S1231)->origin = origin_5;
    (&_S1231)->smooth_n = smooth_n_3;
    (&_S1231)->start = start_5;
    return _S1231;
}

static __device__ Vertex Vertex_x24init_0(bool rough_0, uint lobe_1, float pdf_3, float cos_0, bool inside_0)
{
    Vertex _S1232;
    (&_S1232)->rough = rough_0;
    (&_S1232)->lobe = lobe_1;
    (&_S1232)->pdf = pdf_3;
    (&_S1232)->cos = cos_0;
    (&_S1232)->inside = inside_0;
    return _S1232;
}

__device__ uint noiseAddress(uint origin_6, uint bounce_0)
{
    uint2  _S1233 = make_uint2 (origin_6 & 2047U, (origin_6 >> 11U) & 2047U);
    uint _S1234 = 64U + bounce_0 * 17U;
    uint _S1235 = (fkBlueNoiseSize());
    uint2  _S1236 = noiseOffset(_S1234, _S1235);
    uint2  _S1237 = (_S1233 + _S1236) & make_uint2 (2047U);
    return ((_S1237.x) | ((_S1237.y) << 11U)) | ((origin_6 >> 22U) << 22U);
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
    float3  _S1238 = exp_0(- scatter_0 * make_float3 (distance_2));
    float3  _S1239 = make_float3 (3.0f) * exp_0(- extinction_0 * make_float3 (distance_2));
    float3  _S1240 = _S1239 / make_float3 (_S1238.x + _S1238.y + _S1238.z);
    float3  _S1241 = scatter_0 * _S1239 / make_float3 (dot_0(scatter_0, _S1238));
    float3  _S1242 = _slang_select(scatters_0, _S1241,_S1240);
    return _S1242;
}

static __device__ uint arrivalLobe_0(uint b_6, uint prev_lobe_0)
{
    bool _S1243 = b_6 > 0U;
    uint _S1244 = _slang_select(_S1243, prev_lobe_0,3U);
    return _S1244;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_1, uint depth_2, uint lobe_2, bool surface_4, float length_2, float width_1, FKHit * own_2, bool fiber_0)
{
    ShadowContext _S1245;
    (&_S1245)->extinction_behind = extinction_behind_0;
    (&_S1245)->extinction_front = extinction_front_0;
    (&_S1245)->fillings = fillings_0;
    (&_S1245)->side = side_1;
    (&_S1245)->depth = depth_2;
    (&_S1245)->lobe = lobe_2;
    (&_S1245)->surface = surface_4;
    (&_S1245)->length = length_2;
    (&_S1245)->width = width_1;
    (&_S1245)->own = *own_2;
    (&_S1245)->fiber = fiber_0;
    return _S1245;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1246 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1246)
    {
        return 0.07957746833562851f;
    }
    float _S1247 = g_0 * g_0;
    float _S1248 = 1.0f + _S1247 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1247) * 0.25f * 0.31830987334251404f / (_S1248 * (F32_sqrt((_S1248))));
}

__device__ float survivalProbability(float3  throughput_1, float density_2)
{
    return (F32_min(((F32_max(((F32_max((throughput_1.x), ((F32_max((throughput_1.y), (throughput_1.z)))))) / density_2), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_4)
{
    float2  _S1249 = drawPair(random_state_4, 11U);
    float _S1250 = 1.0f - 2.0f * _S1249.x;
    float _S1251 = (F32_sqrt(((F32_max((1.0f - _S1250 * _S1250), (0.0f))))));
    float _S1252 = 6.28318548202514648f * _S1249.y;
    return make_float3 (_S1251 * (F32_cos((_S1252))), _S1251 * (F32_sin((_S1252))), _S1250);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_11, uint random_state_5, float * pdf_4)
{
    bool _S1253 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1253)
    {
        *pdf_4 = 0.07957746833562851f;
        float3  _S1254 = isotropic_0(random_state_5);
        return _S1254;
    }
    float2  _S1255 = drawPair(random_state_5, 11U);
    float _S1256 = g_1 * g_1;
    float _S1257 = 2.0f * g_1;
    float _S1258 = (1.0f - _S1256) / (1.0f - g_1 + _S1257 * _S1255.x);
    float _S1259 = clamp_0((1.0f + _S1256 - _S1258 * _S1258) / _S1257, -1.0f, 1.0f);
    float _S1260 = (F32_sqrt(((F32_max((1.0f - _S1259 * _S1259), (0.0f))))));
    float _S1261 = 6.28318548202514648f * _S1255.y;
    float _S1262 = phaseHG_0(g_1, _S1259);
    *pdf_4 = _S1262;
    float3  _S1263 = tangentToWorld(make_float3 (_S1260 * (F32_cos((_S1261))), _S1259, _S1260 * (F32_sin((_S1261)))), dir_11);
    float3  _S1264 = ((((_S1263)) * make_float3(rnorm3df(((_S1263)).x, ((_S1263)).y, ((_S1263)).z))));
    return _S1264;
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_1, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_1, float velvet_0, float3  toon_2, float dispersion_0, float coat_3, float coat_roughness_0, float coat_ior_0, float3  coat_tint_0, float3  coat_normal_0)
{
    BSDFMaterial _S1265;
    (&_S1265)->albedo = albedo_1;
    (&_S1265)->emissive = emissive_1;
    (&_S1265)->roughness = roughness_0;
    (&_S1265)->metallic = metallic_0;
    (&_S1265)->transmission = transmission_0;
    (&_S1265)->ior = ior_1;
    (&_S1265)->absorption = absorption_0;
    (&_S1265)->specular_tint = specular_tint_0;
    (&_S1265)->specular_level = specular_level_0;
    (&_S1265)->translucent = translucent_0;
    (&_S1265)->sheen = sheen_2;
    (&_S1265)->sheen_roughness = sheen_roughness_0;
    (&_S1265)->anisotropy = anisotropy_0;
    (&_S1265)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1265)->tangent = tangent_1;
    (&_S1265)->velvet = velvet_0;
    (&_S1265)->toon = toon_2;
    (&_S1265)->dispersion = dispersion_0;
    (&_S1265)->coat = coat_3;
    (&_S1265)->coat_roughness = coat_roughness_0;
    (&_S1265)->coat_ior = coat_ior_0;
    (&_S1265)->coat_tint = coat_tint_0;
    (&_S1265)->coat_normal = coat_normal_0;
    return _S1265;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1266;
    (&_S1266)->scatter = scatter_1;
    (&_S1266)->extinction = extinction_1;
    (&_S1266)->g = g_2;
    return _S1266;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_4, float3  geometry_n_2, float geometry_offset_2, BSDFMaterial * material_15, bool skip_0, uint random_state_6, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0)
{
    FKSurface _S1267;
    (&_S1267)->smooth_n = smooth_n_4;
    (&_S1267)->geometry_n = geometry_n_2;
    (&_S1267)->geometry_offset = geometry_offset_2;
    (&_S1267)->material = *material_15;
    (&_S1267)->skip = skip_0;
    (&_S1267)->random_state = random_state_6;
    (&_S1267)->coverage = coverage_0;
    (&_S1267)->encloses = encloses_0;
    (&_S1267)->volume = *volume_0;
    (&_S1267)->fills = fills_0;
    (&_S1267)->hair = hair_0;
    return _S1267;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_5, float u_1)
{
    float _S1268 = surface_5->coverage;
    bool _S1269 = u_1 < _S1268;
    if(_S1269)
    {
        return *surface_5;
    }
    float3  _S1270 = make_float3 (0.0f);
    float3  _S1271 = make_float3 (1.0f);
    BSDFMaterial _S1272 = Material_x24init_0(_S1270, _S1270, 0.0f, 0.0f, 0.0f, 0.0f, _S1270, _S1271, 1.0f, _S1270, _S1270, 0.5f, 0.0f, 0.0f, _S1270, 0.0f, _S1270, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1271, _S1270);
    BSDFMaterial material_16 = _S1272;
    (&material_16)->albedo = _S1271;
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
    bool _S1273 = transmission_1 > 0.0f;
    bool _S1274;
    if(_S1273)
    {
        _S1274 = true;
    }
    else
    {
        _S1274 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1275 = _slang_select(_S1274, 1.0f,-1.0f);
    return _S1275;
}

static __device__ bool arrivesBehind_0(float3  dir_12, float3  n_10)
{
    return (dot_0(dir_12, n_10)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_6, float3  dir_13)
{
    float3  _S1276 = surface_6->geometry_n;
    float _S1277 = facingSign((&surface_6->material)->transmission, surface_6->geometry_n, dir_13);
    FKSurface faced_0 = *surface_6;
    float3  _S1278 = surface_6->smooth_n * make_float3 (_S1277);
    (&faced_0)->smooth_n = _S1278;
    float3  _S1279 = _S1276 * make_float3 (_S1277);
    (&faced_0)->geometry_n = _S1279;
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
    float3  _S1280 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_3) * log_0(_S1280));
}

__device__ bool dispersive(BSDFMaterial material_17)
{
    bool _S1281 = (material_17.dispersion) > 0.0f;
    bool _S1282;
    if(_S1281)
    {
        _S1282 = (material_17.ior) != 1.0f;
    }
    else
    {
        _S1282 = false;
    }
    return _S1282;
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
        uint _S1283 = (low_1 + high_1 + 1U) / 2U;
        bool _S1284 = (WAVELENGTH_CDF_0[_S1283]) <= u_2;
        if(_S1284)
        {
            low_1 = _S1283;
        }
        else
        {
            uint _S1285 = _S1283 - 1U;
            high_1 = _S1285;
        }
    }
    uint _S1286 = low_1;
    float _S1287 = WAVELENGTH_CDF_0[low_1 + 1U] - WAVELENGTH_CDF_0[low_1];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_1) + (u_2 - WAVELENGTH_CDF_0[_S1286]) / _S1287), _S1287 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_6)
{
    float _S1288 = clamp_0((wavelength_6 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1289 = (U32_min((uint(_S1288)), (79U)));
    uint _S1290 = 3U * _S1289;
    float3  _S1291 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1290], WAVELENGTH_WEIGHTS_0[_S1290 + 1U], WAVELENGTH_WEIGHTS_0[_S1290 + 2U]);
    float3  _S1292 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1290 + 3U], WAVELENGTH_WEIGHTS_0[_S1290 + 4U], WAVELENGTH_WEIGHTS_0[_S1290 + 5U]);
    return _S1291 + (_S1292 - _S1291) * make_float3 (_S1288 - float(_S1289));
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_18)
{
    float _S1293 = rgb_to_greyscale(material_18->translucent);
    return _S1293 > 0.0f;
}

__device__ float dispersedIor(float ior_2, float dispersion_1, float wavelength_7)
{
    bool _S1294 = !(dispersion_1 > 0.0f);
    if(_S1294)
    {
        return ior_2;
    }
    float _S1295 = (ior_2 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    return ior_2 + _S1295 * (1.0f / (wavelength_7 * wavelength_7) - 2.89662933349609375f);
}

__device__ float2  vertexEta(BSDFMaterial material_19, float n_dot_v_0)
{
    bool _S1296 = n_dot_v_0 < 0.0f;
    float _S1297 = _slang_select(_S1296, material_19.ior,1.0f);
    float _S1298 = _slang_select(_S1296, 1.0f,material_19.ior);
    return make_float2 (_S1297, _S1298);
}

__device__ float2  wavelengthEta(BSDFMaterial material_20, float n_dot_v_1, float wavelength_8)
{
    BSDFMaterial refractive_0 = material_20;
    bool _S1299 = wavelength_8 > 0.0f;
    if(_S1299)
    {
        float _S1300 = dispersedIor(material_20.ior, material_20.dispersion, wavelength_8);
        (&refractive_0)->ior = _S1300;
    }
    float2  _S1301 = vertexEta(refractive_0, n_dot_v_1);
    return _S1301;
}

static __device__ Facets Facets_x24init_0(float3  h_4, float3  coat_h_3)
{
    Facets _S1302;
    (&_S1302)->h = h_4;
    (&_S1302)->coat_h = coat_h_3;
    return _S1302;
}

static __device__ float unshared_0(float x_24)
{
    return x_24;
}

__device__ float3  sampleGGXVNDF(float3  Ve_0, float alpha_5, float U1_0, float U2_0)
{
    float3  _S1303 = make_float3 (alpha_5 * Ve_0.x, alpha_5 * Ve_0.y, Ve_0.z);
    float3  _S1304 = ((((_S1303)) * make_float3(rnorm3df(((_S1303)).x, ((_S1303)).y, ((_S1303)).z))));
    float _S1305 = _S1304.x;
    float _S1306 = _S1304.y;
    float _S1307 = _S1305 * _S1305 + _S1306 * _S1306;
    float3  _S1308 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S1309 = make_float3 (- _S1306, _S1305, 0.0f);
    float _S1310 = (rsqrtf((_S1307)));
    float3  _S1311 = _S1309 * make_float3 (_S1310);
    bool _S1312 = _S1307 > 0.0f;
    float3  _S1313 = _slang_select(_S1312, _S1311,_S1308);
    float3  _S1314 = cross_0(_S1304, _S1313);
    float _S1315 = (F32_sqrt((U1_0)));
    float _S1316 = 6.28318548202514648f * U2_0;
    float _S1317 = _S1315 * (F32_cos((_S1316)));
    float t2_0 = _S1315 * (F32_sin((_S1316)));
    float _S1318 = 0.5f * (1.0f + _S1304.z);
    float t2_1 = (1.0f - _S1318) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S1317 * _S1317)))))) + _S1318 * t2_0;
    float3  _S1319 = make_float3 (_S1317) * _S1313 + make_float3 (t2_1) * _S1314;
    float _S1320 = unshared_0(_S1317);
    float _S1321 = unshared_0(_S1317);
    float3  _S1322 = _S1319 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S1320 * _S1321 - t2_1 * t2_1))))))) * _S1304;
    float3  _S1323 = make_float3 (alpha_5 * _S1322.x, alpha_5 * _S1322.y, (F32_max((0.0f), (_S1322.z))));
    float3  _S1324 = ((((_S1323)) * make_float3(rnorm3df(((_S1323)).x, ((_S1323)).y, ((_S1323)).z))));
    return _S1324;
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_8, float3  n_i_10, float alpha_6, AnisotropicFrame frame_4, uint * random_state_7, uint first_2)
{
    float2  _S1325 = drawPair(*random_state_7, first_2);
    bool _S1326 = !((frame_4.alphas.x) > 0.0f);
    float3  tangent_2;
    float2  alphas_3;
    if(_S1326)
    {
        float3  a_9 = make_float3 (0.0f, 1.0f, 0.0f);
        bool _S1327 = (F32_abs((dot_0(n_i_10, a_9)))) > 0.9999847412109375f;
        if(_S1327)
        {
            float3  _S1328 = make_float3 (1.0f, 0.0f, 0.0f);
            tangent_2 = _S1328;
        }
        else
        {
            tangent_2 = a_9;
        }
        float3  _S1329 = cross_0(n_i_10, tangent_2);
        float3  _S1330 = ((((_S1329)) * make_float3(rnorm3df(((_S1329)).x, ((_S1329)).y, ((_S1329)).z))));
        float2  _S1331 = make_float2 (alpha_6);
        tangent_2 = _S1330;
        alphas_3 = _S1331;
    }
    else
    {
        tangent_2 = frame_4.tangent;
        alphas_3 = frame_4.alphas;
    }
    float3  _S1332 = anisotropicLocal(v_8, tangent_2, n_i_10);
    float _S1333 = alphas_3.x;
    float _S1334 = alphas_3.y;
    float3  _S1335 = sampleGGXVNDF(make_float3 (_S1333 * _S1332.x, _S1334 * _S1332.y, _S1332.z), 1.0f, _S1325.x, _S1325.y);
    float3  _S1336 = make_float3 (_S1333 * _S1335.x, _S1334 * _S1335.y, _S1335.z);
    float3  _S1337 = ((((_S1336)) * make_float3(rnorm3df(((_S1336)).x, ((_S1336)).y, ((_S1336)).z))));
    return make_float3 (_S1337.x) * tangent_2 + make_float3 (_S1337.y) * cross_0(n_i_10, tangent_2) + make_float3 (_S1337.z) * n_i_10;
}

__device__ __forceinline__ float3  coatHalf(float3  v_9, CoatFrame coat_frame_4, uint random_state_8)
{
    bool _S1338 = !((dot_0(coat_frame_4.normal, v_9)) > 0.0f);
    if(_S1338)
    {
        return make_float3 (0.0f);
    }
    uint state_2 = random_state_8;
    float3  _S1339 = sampleHalfVector(v_9, coat_frame_4.normal, coat_frame_4.alpha, AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f)), &state_2, 1U);
    return _S1339;
}

__device__ __forceinline__ Facets drawFacets(float3  in_dir_6, float3  n_11, BSDFMaterial material_21, uint random_state_9)
{
    float3  _S1340 = negate_0(in_dir_6);
    float _S1341 = sign_0(dot_0(n_11, _S1340));
    float3  _S1342 = n_11 * make_float3 (_S1341);
    uint state_3 = random_state_9;
    float _S1343 = material_21.roughness;
    float _S1344 = _S1343 * _S1343;
    AnisotropicFrame _S1345 = anisotropicFrame(material_21, _S1342);
    float3  _S1346 = sampleHalfVector(_S1340, _S1342, _S1344, _S1345, &state_3, 0U);
    CoatFrame _S1347 = coatFrame(material_21, _S1342);
    float3  _S1348 = coatHalf(_S1340, _S1347, random_state_9);
    return Facets_x24init_0(_S1346, _S1348);
}

__device__ bool neeDecision(BSDFMaterial material_22, float n_dot_v_2, float eta_i_5, float eta_o_4)
{
    float _S1349 = fresnel((F32_abs((n_dot_v_2))), eta_i_5, eta_o_4);
    float3  _S1350 = mix_0(make_float3 (_S1349), material_22.albedo, material_22.metallic);
    float _S1351 = rgb_to_greyscale(_S1350);
    float _S1352 = (F32_max(((1.0f - _S1351) * (1.0f - material_22.metallic) * (1.0f - material_22.transmission)), (0.0f)));
    bool _S1353 = _S1352 > 0.03999999910593033f;
    bool _S1354;
    if(_S1353)
    {
        _S1354 = true;
    }
    else
    {
        _S1354 = (material_22.roughness) > 0.10000000149011612f;
    }
    return _S1354;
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
    MediumSides _S1355;
    (&_S1355)->behind = *behind_1;
    (&_S1355)->front = *front_0;
    (&_S1355)->fillings = fillings_1;
    (&_S1355)->face = face_1;
    return _S1355;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_7, FKMedium * medium_0, uint filling_0, float3  dir_14, FKMedium * outside_0)
{
    float3  _S1356 = surface_7->geometry_n;
    MediumSides _S1357 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_7->geometry_n);
    MediumSides sides_0 = _S1357;
    bool _S1358 = surface_7->encloses;
    if(_S1358)
    {
        (&sides_0)->behind = surface_7->volume;
        *&((&(&sides_0)->fillings)->x) = surface_7->fills;
        bool _S1359 = (dot_0(dir_14, _S1356)) > 0.0f;
        if(_S1359)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_8, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_15, uint depth_3, uint lobe_3, float length_3, float width_2, FKHit * own_3, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1360 = surface_8->geometry_n;
    ShadowContext _S1361 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_8->geometry_n, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
    bool _S1362 = surface_8->encloses;
    ShadowContext context_4;
    if(_S1362)
    {
        FKSurface faced_1 = *surface_8;
        float3  _S1363 = - _S1360;
        float3  _S1364 = _slang_select(turned_0, _S1363,_S1360);
        (&faced_1)->geometry_n = _S1364;
        FKMedium _S1365 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1366 = faced_1;
        FKMedium _S1367 = _S1365;
        MediumSides _S1368 = mediumSides_0(&_S1366, &_S1367, filling_1, dir_15, outside_1);
        ShadowContext _S1369 = ShadowContext_x24init_0(_S1368.behind.extinction, _S1368.front.extinction, _S1368.fillings, _S1360, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
        if(turned_0)
        {
            uint2  _S1370 = _S1368.fillings;
            ShadowContext _S1371 = ShadowContext_x24init_0(_S1368.front.extinction, _S1368.behind.extinction, uint2 {_S1370.y, _S1370.x}, _S1360, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
            context_4 = _S1371;
        }
        else
        {
            context_4 = _S1369;
        }
    }
    else
    {
        context_4 = _S1361;
    }
    return context_4;
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_7, TreeSample * light_2, float3  smooth_n_5, float3  geometry_n_3, BSDFMaterial * material_23, float eta_i_6, float eta_o_5, bool competing_1, Facets * facets_3)
{
    float3  _S1372 = light_2->dir;
    bool _S1373 = (dot_0(geometry_n_3, - in_dir_7) * dot_0(geometry_n_3, light_2->dir)) <= 0.0f;
    FixedArray<float3 , 6>  throughputs_1;
    FixedArray<float, 6>  pdfs_4;
    BSDF(in_dir_7, _S1372, smooth_n_5, *material_23, eta_i_6, eta_o_5, _S1373, *facets_3, &throughputs_1, &pdfs_4);
    bool _S1374;
    if(competing_1)
    {
        _S1374 = (light_2->density) != 0.0f;
    }
    else
    {
        _S1374 = false;
    }
    float3  _S1375 = make_float3 (0.0f);
    uint i_24 = 0U;
    float3  f_7 = _S1375;
    for(;;)
    {
        if(i_24 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1376 = (pdfs_4[i_24]) > 0.0f;
        if(_S1376)
        {
            float3  f_8;
            if(_S1374)
            {
                float _S1377 = light_2->density;
                float _S1378 = pdfs_4[i_24] / light_2->density;
                float3  f_9 = f_7 + throughputs_1[i_24] * make_float3 (pdfs_4[i_24]) / make_float3 (_S1377 * (1.0f + _S1378 * _S1378));
                f_8 = f_9;
            }
            else
            {
                float3  f_10 = f_7 + throughputs_1[i_24] * make_float3 (pdfs_4[i_24]);
                f_8 = f_10;
            }
            f_7 = f_8;
        }
        uint i_25 = i_24 + 1U;
        i_24 = i_25;
    }
    float3  _S1379 = f_7 * light_2->radiance;
    float3  _S1380 = _S1379 * make_float3 (light_2->density);
    float3  _S1381 = _slang_select(_S1374, _S1380,_S1379);
    return _S1381;
}

__device__ float3  skyBSDF(float3  in_dir_8, float3  dir_16, FKSurface surface_9, BSDFMaterial material_24, float2  eta_3, bool is_inside_4, Facets facets_4, float pdf_5)
{
    FKSurface _S1382 = surface_9;
    BSDFMaterial _S1383 = material_24;
    Facets _S1384 = facets_4;
    FixedArray<float3 , 6>  terms_3;
    FixedArray<float, 6>  pdfs_5;
    float3  _S1385 = skyLobes_0(in_dir_8, dir_16, &_S1382, &_S1383, eta_3, is_inside_4, &_S1384, pdf_5, &terms_3, &pdfs_5);
    return _S1385;
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_2, uint random_state_10, bool refracted_6, uint lobe_4, float pdf_6)
{
    SampleBSDF _S1386;
    (&_S1386)->unit_direction = unit_direction_1;
    (&_S1386)->throughput = throughput_2;
    (&_S1386)->random_state = random_state_10;
    (&_S1386)->refracted = refracted_6;
    (&_S1386)->lobe = lobe_4;
    (&_S1386)->pdf = pdf_6;
    return _S1386;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_10, float3  n_i_11, float n_i_dot_v_3, BSDFMaterial material_25, Weights w_14, uint random_state_11)
{
    float2  _S1387 = drawPair(random_state_11, 3U);
    float _S1388 = _S1387.x;
    float _S1389 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1388 * _S1388))))));
    float _S1390 = 6.28318548202514648f * _S1387.y;
    float3  _S1391 = tangentToWorld(make_float3 (_S1389 * (F32_cos((_S1390))), _S1388, _S1389 * (F32_sin((_S1390)))), n_i_11);
    float3  _S1392 = _S1391 + v_10;
    float3  _S1393 = ((((_S1392)) * make_float3(rnorm3df(((_S1392)).x, ((_S1392)).y, ((_S1392)).z))));
    float3  _S1394 = sheenVelvetBSDF(_S1391, v_10, _S1393, n_i_11, material_25, w_14);
    float _S1395 = sheenVelvetPDF(_S1388, n_i_dot_v_3, w_14);
    return SampleBSDF_x24init_0(_S1391, _S1394, random_state_11, false, 4U, _S1395);
}

__device__ __forceinline__ SampleBSDF coatSample(float3  in_dir_9, float3  v_11, float3  coat_h_4, CoatFrame coat_frame_5, Weights w_15, uint random_state_12)
{
    float3  _S1396 = reflect_0(in_dir_9, coat_h_4);
    float3  _S1397 = ((((_S1396)) * make_float3(rnorm3df(((_S1396)).x, ((_S1396)).y, ((_S1396)).z))));
    float3  _S1398 = coatBSDF(w_15);
    float _S1399 = coatPDF(v_11, coat_h_4, coat_frame_5, w_15);
    return SampleBSDF_x24init_0(_S1397, _S1398, random_state_12, false, 5U, _S1399);
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1400 = (F32_sqrt((random_1_0)));
    float _S1401 = 6.28318548202514648f * random_2_0;
    float _S1402 = _S1400 * (F32_cos((_S1401)));
    float _S1403 = _S1400 * (F32_sin((_S1401)));
    float _S1404 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1402 * _S1402 - _S1403 * _S1403))))));
    return make_float3 (_S1402, _S1404, _S1403);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_3, float3  n_i_12, float n_i_dot_v_4, BSDFMaterial material_26, Weights w_16, uint random_state_13)
{
    float2  _S1405 = drawPair(random_state_13, 3U);
    float3  _S1406 = sampleCosWeightedHemisphere(_S1405.x, _S1405.y);
    bool _S1407 = u_3 < (w_16.p_diffuse * w_16.translucent_share);
    float _S1408 = _S1406.y;
    float _S1409 = - _S1408;
    float _S1410 = _slang_select(_S1407, _S1409,_S1408);
    float3  _S1411 = tangentToWorld(make_float3 (_S1406.x, _S1410, _S1406.z), n_i_12);
    float3  _S1412 = diffuseBSDF(_S1411, n_i_12, material_26, w_16);
    float _S1413 = diffusePDF(_S1410, n_i_dot_v_4, material_26, w_16);
    return SampleBSDF_x24init_0(_S1411, _S1412, random_state_13, _S1407, 0U, _S1413);
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_13, ToonProfile profile_3, Weights w_17, uint random_state_14)
{
    float2  _S1414 = drawPair(random_state_14, 3U);
    float _S1415 = _S1414.x * profile_3.norm / 6.28318548202514648f;
    float core_0;
    if(profile_3.glossy)
    {
        float _S1416 = (F32_acos((clamp_0(1.0f - _S1415, -1.0f, 1.0f))));
        core_0 = _S1416;
    }
    else
    {
        float _S1417 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1415)))), (1.0f))))));
        core_0 = _S1417;
    }
    float _S1418 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1419 = core_0 < (profile_3.a);
    float _S1420 = _slang_select(_S1419, core_0,_S1418);
    float t_11 = _S1420;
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
        float _S1421 = toonP(t_11, profile_3.a, profile_3.s);
        float _S1422 = _S1421 * (F32_sin((t_11)));
        float _S1423 = (F32_cos((t_11)));
        float _S1424 = _slang_select(profile_3.glossy, 1.0f,_S1423);
        float _S1425 = _S1422 * _S1424;
        float _S1426 = toonIntegral(t_11, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1427 = (_S1426 - _S1415) / _S1425;
        bool _S1428 = _S1425 > 0.0f;
        float _S1429 = _slang_select(_S1428, _S1427,0.0f);
        float _S1430 = clamp_0(t_11 - _S1429, 0.0f, profile_3.b);
        int k_3 = k_2 + int(1);
        t_11 = _S1430;
        k_2 = k_3;
    }
    float _S1431 = 6.28318548202514648f * _S1414.y;
    float _S1432 = (F32_sin((t_11)));
    float3  _S1433 = tangentToWorld(make_float3 (_S1432 * (F32_cos((_S1431))), (F32_cos((t_11))), _S1432 * (F32_sin((_S1431)))), profile_3.axis);
    float3  _S1434 = toonBSDF(_S1433, n_i_13, profile_3, w_17);
    bool _S1435 = (dot_0(n_i_13, _S1433)) < 0.0f;
    float _S1436 = toonPDF(_S1433, n_i_13, profile_3, w_17);
    return SampleBSDF_x24init_0(_S1433, _S1434, random_state_14, _S1435, 6U, _S1436);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_2, float3  n_i_14, float alpha_7, AnisotropicFrame frame_5, BSDFMaterial material_27, Weights w_18, float pdf_h_2, float eta_i_7, float eta_o_6, uint random_state_15)
{
    float _S1437 = maskingG1(w_18.refracted, n_i_14, -1.0f, alpha_7, frame_5);
    float3  _S1438 = refractBSDF(_S1437, material_27, w_18);
    float _S1439 = refractPDF(dot_0(w_18.refracted, ggx_n_2), pdf_h_2, w_18, eta_i_7, eta_o_6);
    return SampleBSDF_x24init_0(w_18.refracted, _S1438, random_state_15, true, 1U, _S1439);
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_10, float3  ggx_n_3, float3  n_i_15, float alpha_8, AnisotropicFrame frame_6, Weights w_19, float pdf_h_3, uint random_state_16)
{
    float3  _S1440 = reflect_0(in_dir_10, ggx_n_3);
    float3  _S1441 = ((((_S1440)) * make_float3(rnorm3df(((_S1440)).x, ((_S1440)).y, ((_S1440)).z))));
    float _S1442 = maskingG1(_S1441, n_i_15, 1.0f, alpha_8, frame_6);
    float3  _S1443 = reflectBSDF(_S1442, w_19);
    float _S1444 = reflectPDF(pdf_h_3, w_19);
    return SampleBSDF_x24init_0(_S1441, _S1443, random_state_16, false, 2U, _S1444);
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_11, float3  n_12, BSDFMaterial material_28, float eta_i_8, float eta_o_7, Facets facets_5, uint random_init_0, float2  screen_space_0)
{
    float3  _S1445 = negate_0(in_dir_11);
    float _S1446 = dot_0(n_12, _S1445);
    float _S1447 = sign_0(_S1446);
    float3  n_i_16 = n_12 * make_float3 (_S1447);
    float _S1448 = (F32_abs((_S1446)));
    float _S1449 = material_28.roughness;
    float _S1450 = _S1449 * _S1449;
    AnisotropicFrame _S1451 = anisotropicFrame(material_28, n_i_16);
    SheenProfile _S1452 = sheenProfile(_S1445, n_i_16, material_28);
    CoatFrame _S1453 = coatFrame(material_28, n_i_16);
    float3  _S1454 = coatSeries(_S1453, material_28);
    Weights _S1455 = lobeWeights(in_dir_11, _S1445, n_i_16, facets_5.h, facets_5.coat_h, facets_5.h, facets_5.coat_h, _S1451, _S1452, _S1453, _S1454, material_28, eta_i_8, eta_o_7);
    Random _S1456 = draw(random_init_0, 2U);
    bool _S1457 = (_S1456.value) < (_S1455.p_sheen_velvet);
    if(_S1457)
    {
        SampleBSDF _S1458 = sheenVelvetSample(_S1445, n_i_16, _S1448, material_28, _S1455, _S1456.state);
        return _S1458;
    }
    float _S1459 = _S1456.value - _S1455.p_sheen_velvet;
    bool _S1460 = _S1459 < (_S1455.p_coat);
    if(_S1460)
    {
        SampleBSDF _S1461 = coatSample(in_dir_11, _S1445, facets_5.coat_h, _S1453, _S1455, _S1456.state);
        return _S1461;
    }
    float _S1462 = _S1459 - _S1455.p_coat;
    bool _S1463 = _S1462 < (_S1455.p_diffuse);
    if(_S1463)
    {
        SampleBSDF _S1464 = diffuseSample(_S1462, n_i_16, _S1448, material_28, _S1455, _S1456.state);
        return _S1464;
    }
    bool _S1465 = _S1462 < (_S1455.p_diffuse + _S1455.p_toon);
    if(_S1465)
    {
        ToonProfile _S1466 = toonProfile(_S1445, n_i_16, material_28);
        SampleBSDF _S1467 = toonSample(n_i_16, _S1466, _S1455, _S1456.state);
        return _S1467;
    }
    float _S1468 = vndfPDF(_S1445, facets_5.h, n_i_16, _S1448, _S1450, _S1451, _S1455.v_dot_h);
    bool _S1469 = (_S1462 - _S1455.p_toon) < (_S1455.p_diffuse + _S1455.p_refract);
    if(_S1469)
    {
        SampleBSDF _S1470 = refractSample(facets_5.h, n_i_16, _S1450, _S1451, material_28, _S1455, _S1468, eta_i_8, eta_o_7, _S1456.state);
        return _S1470;
    }
    SampleBSDF _S1471 = reflectSample(in_dir_11, facets_5.h, n_i_16, _S1450, _S1451, _S1455, _S1468, _S1456.state);
    return _S1471;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_12, float3  out_dir_2, float3  n_13, float eta_i_9, float eta_o_8)
{
    float3  _S1472 = negate_0(in_dir_12);
    float3  _S1473 = negate_0(make_float3 (eta_i_9) * _S1472 + make_float3 (eta_o_8) * out_dir_2);
    float3  _S1474 = ((((_S1473)) * make_float3(rnorm3df(((_S1473)).x, ((_S1473)).y, ((_S1473)).z))));
    float _S1475 = sign_0(dot_0(n_13, _S1472));
    float _S1476 = sign_0(dot_0(_S1473, n_13 * make_float3 (_S1475)));
    return _S1474 * make_float3 (_S1476);
}

static __device__ bool boundsVolume_0(FKSurface * surface_10)
{
    return surface_10->encloses;
}

static __device__ Shift walk_0(Domain * dom_8, Reservoir * r_8, bool replay_2, float scale_4, Selection * sel_8)
{
    bool turned_1;
    bool is_inside_5;
    bool viewed_0;
    bool _S1477;
    bool _S1478;
    bool _S1479;
    bool _S1480;
    uint b_7;
    uint layer_1;
    float3  spectral_weight_1;
    float3  throughput_3;
    float3  chain_throughput_1;
    float density_3;
    float spread_1;
    float width_3;
    float sky_pdf_1;
    float wavelength_9;
    float threshold_0;
    int _S1481;
    Shift ended_0;
    float density_4;
    float spread_2;
    float width_4;
    float sky_pdf_2;
    uint b_8;
    float spread_3;
    float width_5;
    float3  _S1482 = make_float3 (0.0f);
    Shift _S1483 = Shift_x24init_0(_S1482, 0.0f);
    uint _S1484 = r_8->path;
    uint _S1485 = extractBits_0(r_8->path, 0U, 5U);
    uint _S1486 = extractBits_0(_S1484, 5U, 5U);
    uint _S1487 = extractBits_0(_S1484, 10U, 2U);
    uint _S1488 = extractBits_0(_S1484, 12U, 3U);
    bool passes_0;
    if(replay_2)
    {
        bool _S1489 = _S1488 == 4U;
        uint _S1490 = _slang_select(_S1489, 1U,0U);
        uint _S1491 = _S1485 + _S1490;
        uint _S1492 = (fcptMaxBounces());
        bool _S1493 = _S1488 == 1U;
        if(_S1493)
        {
            passes_0 = true;
        }
        else
        {
            passes_0 = _S1488 == 2U;
        }
        uint _S1494 = _slang_select(passes_0, 1U,0U);
        passes_0 = _S1491 > (_S1492 + _S1494);
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        return _S1483;
    }
    uint _S1495 = _S1486 - 1U;
    bool _S1496 = _S1488 == 3U;
    uint _S1497 = _slang_select(_S1496, 1U,0U);
    uint _S1498 = _S1485 + _S1497;
    bool _S1499 = _S1487 == 0U;
    uint _S1500 = _slang_select(_S1499, _S1498,_S1495);
    FKHit _S1501 = (fcptReservoirHit((*r_8)));
    float3  _S1502 = dom_8->x0;
    float3  _S1503 = dom_8->x1 - dom_8->x0;
    float3  _S1504 = ((((_S1503)) * make_float3(rnorm3df(((_S1503)).x, ((_S1503)).y, ((_S1503)).z))));
    FKRay _S1505 = Ray_x24init_0(dom_8->x1, _S1504);
    FKRay ray_3 = _S1505;
    FKHit hit_4 = dom_8->hit;
    float3  scatter_in_0 = _S1482;
    float3  throughput_4 = make_float3 (1.0f);
    float3  weight_2 = throughput_4;
    float3  glowed_0 = _S1482;
    float3  extinction_in_0 = _S1482;
    float g_in_0 = 0.0f;
    uint filling_2 = 4294967295U;
    float _S1506 = dom_8->spread;
    float _S1507 = dom_8->width;
    float _S1508 = length_0(_S1503);
    NEEVertex _S1509 = NEEVertex_x24init_0(true, 0.0f, _S1482, _S1482, _S1482);
    NEEVertex nee_vertex_1 = _S1509;
    Vertex _S1510 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    Vertex prev_1 = _S1510;
    Reservoir _S1511 = (Reservoir{});
    Reservoir chain_1 = _S1511;
    uint _S1512 = r_8->seed;
    (&chain_1)->seed = r_8->seed;
    uint _S1513 = extractBits_0(_S1484, 24U, 8U);
    uint _S1514 = insertBits_0(0U, _S1513, 24U, 8U);
    (&chain_1)->path = _S1514;
    (&ray_3)->origin = _S1502;
    (&hit_4)->distance = _S1508;
    FKMedium _S1515 = (fcptCameraMedium(((&ray_3)->unit_direction), ((&hit_4)->distance), (&filling_2)));
    uint _S1516 = filling_2;
    bool _S1517 = (fcptVaryingUsed());
    uint _S1518 = _slang_select(_S1517, _S1516,4294967295U);
    filling_2 = _S1518;
    scatter_in_0 = _S1515.scatter;
    extinction_in_0 = _S1515.extinction;
    g_in_0 = _S1515.g;
    Reservoir _S1519 = chain_1;
    uint _S1520 = filling_2;
    for(;;)
    {
        bool _S1521 = (fcptVaryingUsed());
        if(_S1521)
        {
            passes_0 = _S1520 != 4294967295U;
        }
        else
        {
            passes_0 = false;
        }
        if(passes_0)
        {
            float _S1522 = (fcptMajorant((_S1520)));
            turned_1 = _S1522 > 0.0f;
        }
        else
        {
            turned_1 = any_1(scatter_in_0 > make_float3 (0.0f));
        }
        if(replay_2)
        {
            is_inside_5 = 4294967295U == _S1500;
        }
        else
        {
            is_inside_5 = false;
        }
        if(is_inside_5)
        {
            is_inside_5 = _S1487 == 1U;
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
            ended_0 = _S1483;
            sky_pdf_1 = 0.0f;
            spread_1 = _S1506;
            width_3 = _S1507;
            density_3 = 1.0f;
            throughput_3 = throughput_4;
            b_7 = 4294967295U;
            passes_0 = true;
            break;
        }
        bool _S1523 = (&prev_1)->rough;
        if(_S1523)
        {
            is_inside_5 = !turned_1;
        }
        else
        {
            is_inside_5 = false;
        }
        (&prev_1)->rough = is_inside_5;
        uint _S1524 = stream(_S1512, 384U);
        uint tracking_0 = _S1524;
        weight_2 = throughput_4;
        glowed_0 = _S1482;
        b_7 = 4294967295U;
        spectral_weight_1 = throughput_4;
        density_3 = 1.0f;
        spread_1 = _S1506;
        width_3 = _S1507;
        sky_pdf_1 = 0.0f;
        for(;;)
        {
            if(((&hit_4)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S1481 = int(1);
                break;
            }
            float _S1525 = (&hit_4)->distance;
            if(passes_0)
            {
                float3  _S1526 = (&ray_3)->origin;
                float3  _S1527 = (&ray_3)->unit_direction;
                float _S1528 = (&hit_4)->distance;
                bool _S1529 = b_7 == 4294967295U;
                uint _S1530 = _slang_select(_S1529, 0U,b_7);
                uint _S1531 = (&prev_1)->lobe;
                uint _S1532 = _slang_select(_S1529, 3U,_S1531);
                float _S1533 = (fcptTrackMedium((_S1520), (_S1526), (_S1527), (_S1528), (&tracking_0), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1530), (_S1532), (_S1529)));
                wavelength_9 = _S1533;
            }
            else
            {
                if(turned_1)
                {
                    uint _S1534 = noiseAddress(_S1512, b_7);
                    Random _S1535 = draw(_S1534, 10U);
                    float _S1536 = 3.0f * _S1535.value;
                    uint _S1537 = (U32_min((uint(_S1536)), (2U)));
                    float _S1538 = - (F32_log((1.0f - (_S1536 - float(_S1537))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S1537);
                    wavelength_9 = _S1538;
                }
                else
                {
                    wavelength_9 = _S1525;
                }
            }
            bool _S1539 = !(wavelength_9 < ((&hit_4)->distance));
            if(_S1539)
            {
                _S1481 = int(1);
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
                uint _S1540 = b_7 + 1U;
                uint _S1541 = (fcptMaxBounces());
                viewed_0 = _S1540 <= _S1541;
            }
            else
            {
                viewed_0 = false;
            }
            if(viewed_0)
            {
                float3  _S1542 = pathColor(spectral_weight_1 * glowed_0, throughput_4, 0.0f);
                float3  _S1543 = _S1542 / make_float3 (density_3);
                float3  _S1544 = sel_8->glow + _S1543;
                sel_8->glow = _S1544;
            }
            else
            {
            }
            glowed_0 = _S1482;
            uint b_9 = b_7 + 1U;
            uint _S1545 = (fcptMaxBounces());
            bool _S1546 = b_9 > _S1545;
            if(_S1546)
            {
                _S1481 = int(0);
                ended_0 = _S1483;
                wavelength_9 = spread_1;
                threshold_0 = width_3;
                throughput_3 = spectral_weight_1;
                layer_1 = b_9;
                break;
            }
            float3  _S1547 = (&ray_3)->origin + make_float3 (wavelength_9) * (&ray_3)->unit_direction;
            (&ray_3)->origin = _S1547;
            bool _S1548 = !passes_0;
            if(_S1548)
            {
                float3  _S1549 = flightWeight_0(scatter_in_0, extinction_in_0, wavelength_9, true);
                float3  _S1550 = spectral_weight_1 * _S1549;
                throughput_3 = _S1550;
            }
            else
            {
                float3  _S1551 = spectral_weight_1 * weight_2;
                throughput_3 = _S1551;
            }
            uint _S1552 = stream(_S1512, b_9 + 320U);
            tracking_0 = _S1552;
            weight_2 = throughput_4;
            float width_6 = width_3 + spread_1 * wavelength_9;
            float _S1553 = spread_1 + 3.14159274101257324f;
            bool _S1554 = !replay_2;
            if(_S1554)
            {
                _S1477 = true;
            }
            else
            {
                bool _S1555 = b_9 == _S1500;
                if(_S1555)
                {
                    _S1477 = _S1548;
                }
                else
                {
                    _S1477 = false;
                }
            }
            if(_S1477)
            {
                float3  _S1556 = (&ray_3)->origin;
                float3  _S1557 = (&ray_3)->unit_direction;
                float3  _S1558 = (&ray_3)->unit_direction;
                uint _S1559 = noiseAddress(_S1512, b_9);
                float3  _S1560 = extinction_in_0;
                float3  _S1561 = extinction_in_0;
                uint2  _S1562 = make_uint2 (_S1520);
                float3  _S1563 = (&ray_3)->unit_direction;
                uint _S1564 = arrivalLobe_0(b_9, (&prev_1)->lobe);
                FKHit _S1565 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1566 = _S1565;
                ShadowContext _S1567 = ShadowContext_x24init_0(_S1560, _S1561, _S1562, _S1563, b_9, _S1564, false, wavelength_9, width_6, &_S1566, false);
                ShadowContext _S1568 = _S1567;
                TreeSample _S1569 = sampleLightTree_0(_S1556, _S1557, _S1558, 0.0f, true, _S1559, &_S1568);
                float _S1570 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S1569.dir));
                uint _S1571 = (fcptMaxBounces());
                bool _S1572 = b_9 < _S1571;
                if(_S1572)
                {
                    _S1478 = (_S1569.density) > 0.0f;
                }
                else
                {
                    _S1478 = false;
                }
                float _S1573 = _slang_select(_S1478, _S1570,0.0f);
                float3  _S1574 = throughput_3 * _S1569.radiance;
                float _S1575 = powerHeuristic(_S1569.density, _S1573);
                float3  _S1576 = pathColor(_S1574 * make_float3 (_S1570 * _S1575), throughput_4, 0.0f);
                chain_throughput_1 = _S1576;
            }
            else
            {
                chain_throughput_1 = _S1482;
            }
            if(replay_2)
            {
                _S1478 = b_9 == _S1500;
            }
            else
            {
                _S1478 = false;
            }
            if(_S1478)
            {
                bool _S1577 = _S1487 == 2U;
                if(_S1577)
                {
                    float _S1578 = resamplingTarget(chain_throughput_1);
                    passes_0 = _S1578 > 0.0f;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    Shift _S1579 = Shift_x24init_0(chain_throughput_1, 1.0f);
                    _S1481 = int(0);
                    ended_0 = _S1579;
                    wavelength_9 = _S1553;
                    threshold_0 = width_6;
                    layer_1 = b_9;
                    break;
                }
                _S1481 = int(0);
                ended_0 = _S1483;
                wavelength_9 = _S1553;
                threshold_0 = width_6;
                layer_1 = b_9;
                break;
            }
            if(replay_2)
            {
                uint _S1580 = (fcptMaxBounces());
                _S1479 = b_9 >= _S1580;
            }
            else
            {
                _S1479 = false;
            }
            if(_S1479)
            {
                _S1481 = int(0);
                ended_0 = _S1483;
                wavelength_9 = _S1553;
                threshold_0 = width_6;
                layer_1 = b_9;
                break;
            }
            if(_S1554)
            {
                Reservoir candidate_4 = _S1519;
                uint _S1581 = extractBits_0(_S1519.path, 24U, 8U);
                uint _S1582 = insertBits_0(0U, _S1581, 24U, 8U);
                uint _S1583 = extractBits_0(_S1519.path, 10U, 2U);
                bool _S1584 = _S1583 == 1U;
                if(_S1584)
                {
                    float3  _S1585 = safeDivide(chain_throughput_1, _S1482);
                    (&candidate_4)->radiance = _S1585;
                }
                else
                {
                    uint _S1586 = insertBits_0(_S1582, b_9 + 1U, 5U, 5U);
                    uint _S1587 = insertBits_0(_S1586, 2U, 10U, 2U);
                    (&candidate_4)->path = _S1587;
                }
                Reservoir _S1588 = withEnd(candidate_4, 0U, b_9, chain_throughput_1);
                offer(sel_8, _S1588, chain_throughput_1 * make_float3 (scale_4) / make_float3 (density_3));
                float _S1589 = survivalProbability(abs_0(throughput_3), density_3);
                uint _S1590 = (fcptMaxBounces());
                bool _S1591 = b_9 >= _S1590;
                if(_S1591)
                {
                    _S1480 = true;
                }
                else
                {
                    bool _S1592 = _S1589 < 1.0f;
                    if(_S1592)
                    {
                        uint _S1593 = noiseAddress(_S1512, b_9);
                        Random _S1594 = draw(_S1593, 8U);
                        _S1480 = _S1589 < (_S1594.value);
                    }
                    else
                    {
                        _S1480 = false;
                    }
                }
                if(_S1480)
                {
                    _S1481 = int(0);
                    ended_0 = _S1483;
                    wavelength_9 = _S1553;
                    threshold_0 = width_6;
                    layer_1 = b_9;
                    break;
                }
                float _S1595 = density_3 * _S1589;
                density_3 = _S1595;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S1596 = noiseAddress(_S1512, b_9);
            float3  _S1597 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S1596, &phase_pdf_0);
            (&ray_3)->unit_direction = _S1597;
            NEEVertex _S1598 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_3)->origin, _S1482, (&ray_3)->origin);
            nee_vertex_1 = _S1598;
            Vertex _S1599 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_1 = _S1599;
            float _S1600 = (&prev_1)->pdf;
            FKRay _S1601 = ray_3;
            FKHit _S1602 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S1603 = (fcptTraverseInstanceBVH((_S1601), (true), (4.294967296e+09f), (false), (_S1602), (false)));
            hit_4 = _S1603;
            b_7 = b_9;
            spectral_weight_1 = throughput_3;
            spread_1 = _S1553;
            width_3 = width_6;
            sky_pdf_1 = _S1600;
        }
        if(_S1481 != int(1))
        {
            spread_1 = wavelength_9;
            width_3 = threshold_0;
            b_7 = layer_1;
            passes_0 = true;
            break;
        }
        ended_0 = _S1483;
        throughput_3 = spectral_weight_1;
        passes_0 = false;
        break;
    }
    if(passes_0)
    {
        return ended_0;
    }
    bool _S1604 = b_7 == 4294967295U;
    bool _S1605 = ((&hit_4)->instance_index) == 4294967295U;
    if(_S1605)
    {
        Reservoir _S1606 = chain_1;
        FKRay _S1607 = ray_3;
        Vertex _S1608 = prev_1;
        NEEVertex _S1609 = nee_vertex_1;
        Shift _S1610 = escape_0(r_8, replay_2, _S1500, _S1487, _S1485, _S1488, scale_4, _S1514, &_S1606, _S1482, b_7, &_S1607, throughput_3, density_3, &_S1608, &_S1609, sky_pdf_1, throughput_4, 0.0f, sel_8);
        return _S1610;
    }
    FKHit _S1611 = hit_4;
    uint _S1612 = filling_2;
    float3  _S1613 = scatter_in_0;
    float3  _S1614 = extinction_in_0;
    float3  _S1615 = weight_2;
    float3  _S1616 = glowed_0;
    float3  _S1617 = (&ray_3)->origin + make_float3 (_S1611.distance) * (&ray_3)->unit_direction;
    (&ray_3)->origin = _S1617;
    bool _S1618 = (fcptVaryingUsed());
    if(_S1618)
    {
        passes_0 = _S1612 != 4294967295U;
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        bool _S1619 = !replay_2;
        if(_S1619)
        {
            float3  _S1620 = pathColor(throughput_3 * _S1616, throughput_4, 0.0f);
            float3  _S1621 = _S1620 / make_float3 (density_3);
            float3  _S1622 = sel_8->glow + _S1621;
            sel_8->glow = _S1622;
        }
        else
        {
        }
        float3  _S1623 = throughput_3 * _S1615;
        throughput_3 = _S1623;
    }
    else
    {
        bool _S1624 = any_1(_S1614 > _S1482);
        if(_S1624)
        {
            float3  _S1625 = flightWeight_0(_S1613, _S1614, _S1611.distance, false);
            float3  _S1626 = throughput_3 * _S1625;
            throughput_3 = _S1626;
        }
        else
        {
        }
    }
    float width_7 = width_3 + spread_1 * _S1611.distance;
    float2  _S1627 = dom_8->raster;
    uint _S1628 = b_7 + 1U;
    float2  raster_1 = _S1627;
    b_7 = _S1628;
    layer_1 = 0U;
    width_3 = width_7;
    passes_0 = false;
    wavelength_9 = 0.0f;
    threshold_0 = 0.0f;
    turned_1 = false;
    is_inside_5 = false;
    spectral_weight_1 = throughput_4;
    chain_throughput_1 = _S1482;
    float3  reconnection_0 = _S1482;
    viewed_0 = _S1604;
    for(;;)
    {
        float2  _S1629 = make_float2 (-1.0f);
        bool _S1630 = (fcptLampsUsed());
        if(_S1630)
        {
            _S1477 = ((&hit_4)->is_point_light) == 1U;
        }
        else
        {
            _S1477 = false;
        }
        if(replay_2)
        {
            _S1478 = _S1487 == 1U;
        }
        else
        {
            _S1478 = false;
        }
        if(_S1478)
        {
            _S1479 = b_7 == _S1486;
        }
        else
        {
            _S1479 = false;
        }
        if(_S1479)
        {
            bool _S1631 = ((&hit_4)->instance_index) != (_S1501.instance_index);
            if(_S1631)
            {
                _S1480 = true;
            }
            else
            {
                _S1480 = ((&hit_4)->triangle_index) != (_S1501.triangle_index);
            }
        }
        else
        {
            _S1480 = false;
        }
        if(_S1480)
        {
            return _S1483;
        }
        FKMedium _S1632 = Medium_x24init_0(_S1482, _S1482, 0.0f);
        BSDFMaterial _S1633 = Material_x24init_0(_S1482, _S1482, 0.0f, 0.0f, 0.0f, 0.0f, _S1482, throughput_4, 1.0f, _S1482, _S1482, 0.5f, 0.0f, 0.0f, _S1482, 0.0f, _S1482, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, throughput_4, _S1482);
        FKMedium _S1634 = _S1632;
        FKSurface _S1635 = Surface_x24init_0(_S1482, _S1482, 0.0f, &_S1633, false, 0U, 1.0f, false, &_S1634, 4294967295U, _S1482);
        FKSurface surface_11 = _S1635;
        bool _S1636 = !_S1477;
        bool scatter_2;
        bool is_inside_6;
        float3  throughput_5;
        float3  front_n_0;
        float geometry_density_0;
        if(_S1636)
        {
            uint _S1637 = noiseAddress(_S1512, b_7);
            uint _S1638 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            FKSurface _S1639 = (fcptSurfaceAtPath((hit_4), ((&ray_3)->origin), (_S1637), (width_3), (layer_1), (b_7), (_S1638), ((&ray_3)->unit_direction), (raster_1)));
            surface_11 = _S1639;
            float3  _S1640 = (&(&surface_11)->material)->emissive;
            float3  _S1641 = _slang_select(passes_0, _S1482,_S1640);
            (&(&surface_11)->material)->emissive = _S1641;
            uint _S1642 = noiseAddress(_S1512, b_7);
            Random _S1643 = draw(_S1642, 9U);
            FKSurface _S1644 = surface_11;
            FKSurface _S1645 = uncovered_0(&_S1644, _S1643.value);
            surface_11 = _S1645;
            float3  _S1646 = (&surface_11)->smooth_n;
            float _S1647 = facingSign((&(&surface_11)->material)->transmission, (&surface_11)->geometry_n, (&ray_3)->unit_direction);
            bool _S1648 = _S1647 < 0.0f;
            bool _S1649 = ((&(&surface_11)->material)->transmission) > 0.0f;
            if(_S1649)
            {
                bool _S1650 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                scatter_2 = _S1650;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1651 = surface_11;
            FKSurface _S1652 = facingRay_0(&_S1651, (&ray_3)->unit_direction);
            surface_11 = _S1652;
            if(passes_0)
            {
                bool _S1653 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                is_inside_6 = _S1653;
            }
            else
            {
                is_inside_6 = scatter_2;
            }
            if(is_inside_6)
            {
                float _S1654 = (&hit_4)->distance;
                float3  _S1655 = (&(&surface_11)->material)->absorption;
                float _S1656 = upsample((&(&surface_11)->material)->absorption, wavelength_9);
                float3  _S1657 = make_float3 (_S1656);
                bool _S1658 = wavelength_9 > 0.0f;
                float3  _S1659 = _slang_select(_S1658, _S1657,_S1655);
                float3  _S1660 = beerLambert(_S1654, _S1659);
                float3  _S1661 = throughput_3 * _S1660;
                throughput_5 = _S1661;
            }
            else
            {
                throughput_5 = throughput_3;
            }
            bool _S1662 = !(&surface_11)->skip;
            float geometry_density_1 = (F32_abs((dot_0((&surface_11)->geometry_n, (&ray_3)->unit_direction)))) / ((&hit_4)->distance * (&hit_4)->distance);
            bool _S1663 = b_7 == _S1628;
            if(_S1663)
            {
                float _S1664 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1664;
            }
            else
            {
                geometry_density_0 = threshold_0;
            }
            float _S1665 = geometry_density_0;
            scatter_2 = _S1662;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S1665;
            front_n_0 = _S1646;
            turned_1 = _S1648;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            throughput_5 = throughput_3;
            front_n_0 = _S1482;
            is_inside_6 = is_inside_5;
        }
        bool _S1666;
        if(scatter_2)
        {
            _S1666 = (&prev_1)->rough;
        }
        else
        {
            _S1666 = false;
        }
        bool _S1667;
        if(_S1666)
        {
            _S1667 = ((&prev_1)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S1667 = false;
        }
        float _S1668 = dot_0((&surface_11)->smooth_n, - (&ray_3)->unit_direction);
        bool _S1669 = (fcptDispersionUsed());
        bool _S1670;
        if(_S1669)
        {
            _S1670 = wavelength_9 == 0.0f;
        }
        else
        {
            _S1670 = false;
        }
        bool _S1671;
        if(_S1670)
        {
            _S1671 = scatter_2;
        }
        else
        {
            _S1671 = false;
        }
        bool _S1672;
        if(_S1671)
        {
            bool _S1673 = dispersive((&surface_11)->material);
            _S1672 = _S1673;
        }
        else
        {
            _S1672 = false;
        }
        float3  throughput_6;
        if(_S1672)
        {
            uint _S1674 = stream(_S1512, 512U);
            Random _S1675 = pcg(_S1674);
            uint _S1676 = extractBits_0(_S1484, 25U, 7U);
            float _S1677 = (float(_S1676) + _S1675.value) / 128.0f;
            uint _S1678 = extractBits_0(_S1484, 24U, 1U);
            bool _S1679 = _S1678 == 1U;
            float _S1680 = _slang_select(_S1679, _S1677,_S1675.value);
            float2  _S1681 = sampleWavelength(_S1680);
            float wavelength_10 = _S1681.x;
            float3  _S1682 = wavelengthWeights(wavelength_10);
            float3  _S1683 = _S1682 / make_float3 (_S1681.y);
            float _S1684 = upsample(throughput_5, wavelength_10);
            float3  _S1685 = make_float3 (_S1684);
            float _S1686 = upsample(scatter_in_0, wavelength_10);
            float3  _S1687 = make_float3 (_S1686);
            scatter_in_0 = _S1687;
            float _S1688 = upsample(extinction_in_0, wavelength_10);
            float3  _S1689 = make_float3 (_S1688);
            extinction_in_0 = _S1689;
            wavelength_9 = wavelength_10;
            throughput_6 = _S1685;
            spectral_weight_1 = _S1683;
        }
        else
        {
            throughput_6 = throughput_5;
        }
        BSDFMaterial _S1690 = pathMaterial((&surface_11)->material, wavelength_9);
        bool _S1691 = (fcptHairUsed());
        bool _S1692;
        if(_S1691)
        {
            _S1692 = (dot_0((&surface_11)->hair, (&surface_11)->hair)) > 0.0f;
        }
        else
        {
            _S1692 = false;
        }
        bool _S1693;
        if(_S1692)
        {
            _S1693 = true;
        }
        else
        {
            BSDFMaterial _S1694 = _S1690;
            bool _S1695 = isTranslucent_0(&_S1694);
            _S1693 = _S1695;
        }
        bool _S1696;
        if(_S1693)
        {
            _S1696 = true;
        }
        else
        {
            bool _S1697 = (_S1690.transmission) > 0.0f;
            if(_S1697)
            {
                uint _S1698 = (fcptLayers((hit_4)));
                _S1696 = _S1698 == 1U;
            }
            else
            {
                _S1696 = false;
            }
        }
        float2  _S1699 = wavelengthEta(_S1690, _S1668, wavelength_9);
        Facets facets_6;
        if(_S1692)
        {
            facets_6 = Facets_x24init_0(_S1482, _S1482);
        }
        else
        {
            Facets _S1700 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, _S1690, (&surface_11)->random_state);
            facets_6 = _S1700;
        }
        bool _S1701;
        if(scatter_2)
        {
            uint _S1702 = (fcptMaxBounces());
            _S1701 = b_7 <= _S1702;
        }
        else
        {
            _S1701 = false;
        }
        bool _S1703;
        if(_S1701)
        {
            bool _S1704 = neeDecision(_S1690, _S1668, _S1699.x, _S1699.y);
            _S1703 = _S1704;
        }
        else
        {
            _S1703 = false;
        }
        bool _S1705;
        if(passes_0)
        {
            _S1705 = true;
        }
        else
        {
            _S1705 = layer_1 != 0U;
        }
        bool nee_0;
        if(_S1705)
        {
            nee_0 = false;
        }
        else
        {
            nee_0 = _S1703;
        }
        float3  _S1706 = emitted_0(_S1690.emissive, (&ray_3)->unit_direction, front_n_0);
        float3  emission_0;
        if(_S1477)
        {
            uint _S1707 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            float3  _S1708 = (fcptCalculatePointLightContrib(((&hit_4)->instance_index), ((&ray_3)->unit_direction), (b_7), (_S1707), ((&hit_4)->distance)));
            emission_0 = _S1708;
        }
        else
        {
            emission_0 = _S1706;
        }
        bool _S1709 = !replay_2;
        bool _S1710;
        if(_S1709)
        {
            _S1710 = true;
        }
        else
        {
            _S1710 = b_7 >= _S1500;
        }
        bool _S1711;
        if(_S1710)
        {
            float _S1712 = rgb_to_greyscale(emission_0);
            _S1711 = _S1712 > 0.0f;
        }
        else
        {
            _S1711 = false;
        }
        float3  emission_1;
        if(_S1711)
        {
            NEEVertex _S1713 = nee_vertex_1;
            FKHit _S1714 = hit_4;
            float _S1715 = emissionWeight_0(&_S1713, &_S1714, (&ray_3)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1715);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1716;
        if(replay_2)
        {
            _S1716 = _S1487 == 1U;
        }
        else
        {
            _S1716 = false;
        }
        bool _S1717;
        if(_S1716)
        {
            _S1717 = b_7 > _S1486;
        }
        else
        {
            _S1717 = false;
        }
        bool _S1718;
        if(_S1717)
        {
            _S1718 = b_7 == _S1485;
        }
        else
        {
            _S1718 = false;
        }
        bool _S1719;
        if(_S1718)
        {
            bool _S1720 = _S1488 == 1U;
            if(_S1720)
            {
                _S1719 = true;
            }
            else
            {
                _S1719 = _S1488 == 2U;
            }
        }
        else
        {
            _S1719 = false;
        }
        if(_S1719)
        {
            bool _S1721 = _S1477 != (_S1488 == 2U);
            if(_S1721)
            {
                return _S1483;
            }
            float3  _S1722 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_9);
            return Shift_x24init_0(_S1722 / make_float3 (r_8->jac), density_3 / r_8->jac);
        }
        uint _S1723 = extractBits_0((&chain_1)->path, 10U, 2U);
        bool _S1724 = _S1723 == 1U;
        Reservoir here_0 = chain_1;
        uint _S1725 = insertBits_0(_S1514, b_7, 5U, 5U);
        uint _S1726 = insertBits_0(_S1725, 1U, 10U, 2U);
        uint _S1727 = insertBits_0(_S1726, (&prev_1)->lobe, 15U, 3U);
        bool _S1728 = (&prev_1)->inside;
        uint _S1729 = _slang_select(_S1728, 1U,0U);
        uint _S1730 = insertBits_0(_S1727, _S1729, 22U, 1U);
        (&here_0)->path = _S1730;
        uint _S1731 = (&here_0)->path;
        bool _S1732 = wavelength_9 > 0.0f;
        uint _S1733 = _slang_select(_S1732, 1U,0U);
        uint _S1734 = insertBits_0(_S1731, _S1733, 23U, 1U);
        (&here_0)->path = _S1734;
        float _S1735 = (&prev_1)->pdf * geometry_density_0;
        (&here_0)->jac = _S1735;
        fcptWithReservoirHit((&here_0), (&hit_4));
        bool _S1736;
        if(replay_2)
        {
            _S1736 = _S1487 == 1U;
        }
        else
        {
            _S1736 = false;
        }
        bool _S1737;
        if(_S1736)
        {
            _S1737 = b_7 == _S1486;
        }
        else
        {
            _S1737 = false;
        }
        bool _S1738 = b_7 == _S1500;
        bool _S1739;
        if(_S1738)
        {
            bool _S1740 = !scatter_2;
            if(_S1740)
            {
                _S1739 = true;
            }
            else
            {
                bool _S1741 = _S1487 != 1U;
                if(_S1741)
                {
                    _S1739 = _S1487 != 3U;
                }
                else
                {
                    _S1739 = false;
                }
            }
        }
        else
        {
            _S1739 = false;
        }
        bool _S1742;
        if(_S1739)
        {
            _S1742 = _S1487 == 2U;
        }
        else
        {
            _S1742 = false;
        }
        bool _S1743;
        if(_S1742)
        {
            _S1743 = !_S1667;
        }
        else
        {
            _S1743 = false;
        }
        bool _S1744;
        if(_S1743)
        {
            _S1744 = _S1488 != 4U;
        }
        else
        {
            _S1744 = false;
        }
        bool _S1745 = _S1486 == _S1485;
        bool _S1746;
        if(_S1745)
        {
            _S1746 = _S1488 == 0U;
        }
        else
        {
            _S1746 = false;
        }
        bool _S1747;
        if(_S1746)
        {
            _S1747 = ((&hit_4)->instance_index) == (_S1501.instance_index);
        }
        else
        {
            _S1747 = false;
        }
        bool _S1748;
        if(_S1747)
        {
            _S1748 = ((&hit_4)->triangle_index) == (_S1501.triangle_index);
        }
        else
        {
            _S1748 = false;
        }
        bool _S1749;
        if(_S1748)
        {
            _S1749 = _S1667;
        }
        else
        {
            _S1749 = false;
        }
        bool _S1750 = _slang_select(_S1737, _S1749,_S1744);
        bool _S1751;
        if(nee_0)
        {
            _S1751 = _slang_select(replay_2, _S1750,scatter_2);
        }
        else
        {
            _S1751 = false;
        }
        TreeSample _S1752 = TreeSample_x24init_0(_S1482, _S1482, 0.0f, 0U);
        uint2  _S1753 = make_uint2 (0U);
        float2  _S1754 = make_float2 (0.0f);
        FKHit _S1755 = Hit_x24init_0(_S1754, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1756 = _S1755;
        ShadowContext _S1757 = ShadowContext_x24init_0(_S1482, _S1482, _S1753, _S1482, 0U, 0U, false, 0.0f, 0.0f, &_S1756, false);
        bool _S1758;
        if(nee_0)
        {
            _S1758 = _S1710;
        }
        else
        {
            _S1758 = false;
        }
        ShadowContext context_5;
        if(_S1758)
        {
            uint _S1759 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            FKMedium _S1760 = (fcptOutsideMedium((hit_4)));
            FKSurface _S1761 = surface_11;
            FKHit _S1762 = hit_4;
            FKMedium _S1763 = _S1760;
            ShadowContext _S1764 = shadowContext_0(&_S1761, turned_1, extinction_in_0, filling_2, (&ray_3)->unit_direction, b_7, _S1759, (&hit_4)->distance, width_3, &_S1762, _S1692, &_S1763);
            context_5 = _S1764;
        }
        else
        {
            context_5 = _S1757;
        }
        float3  throughput_7;
        float3  lit_0;
        TreeSample light_3;
        if(_S1751)
        {
            float3  _S1765 = (&ray_3)->origin;
            if(_S1692)
            {
                throughput_7 = _S1482;
            }
            else
            {
                throughput_7 = (&surface_11)->smooth_n;
            }
            uint _S1766 = noiseAddress(_S1512, b_7);
            ShadowContext _S1767 = context_5;
            TreeSample _S1768 = sampleLightTree_0(_S1765, throughput_7, (&surface_11)->geometry_n, (&surface_11)->geometry_offset, _S1696, _S1766, &_S1767);
            bool _S1769 = any_1((_S1768.radiance) != _S1482);
            if(_S1769)
            {
                if(_S1692)
                {
                    uint _S1770 = (fcptMaxBounces());
                    bool _S1771 = b_7 < _S1770;
                    FKSurface _S1772 = surface_11;
                    TreeSample _S1773 = _S1768;
                    float3  _S1774 = hairLight_0(&_S1772, (&ray_3)->unit_direction, &_S1773, _S1771);
                    lit_0 = _S1774;
                }
                else
                {
                    float _S1775 = _S1699.x;
                    float _S1776 = _S1699.y;
                    uint _S1777 = (fcptMaxBounces());
                    bool _S1778 = b_7 < _S1777;
                    TreeSample _S1779 = _S1768;
                    BSDFMaterial _S1780 = _S1690;
                    Facets _S1781 = facets_6;
                    float3  _S1782 = lightBSDF_0((&ray_3)->unit_direction, &_S1779, (&surface_11)->smooth_n, (&surface_11)->geometry_n, &_S1780, _S1775, _S1776, _S1778, &_S1781);
                    lit_0 = _S1782;
                }
            }
            else
            {
                lit_0 = _S1482;
            }
            light_3 = _S1768;
        }
        else
        {
            light_3 = _S1752;
            lit_0 = _S1482;
        }
        bool _S1783;
        bool viewed_1;
        bool refracted_7;
        bool wrong_side_0;
        bool _S1784;
        float density_5;
        if(_S1737)
        {
            bool _S1785 = !_S1667;
            if(_S1785)
            {
                return _S1483;
            }
            uint _S1786 = extractBits_0(_S1484, 23U, 1U);
            bool _S1787 = _S1732 != (_S1786 == 1U);
            if(_S1787)
            {
                return _S1483;
            }
            float3  throughput_8 = throughput_6 * make_float3 (geometry_density_0);
            float density_6 = density_3 * geometry_density_0;
            if(_S1745)
            {
                _S1783 = _S1488 == 1U;
            }
            else
            {
                _S1783 = false;
            }
            if(_S1783)
            {
                float3  _S1788 = pathColor(throughput_8 * emission_1, spectral_weight_1, wavelength_9);
                return Shift_x24init_0(_S1788 / make_float3 (r_8->jac), density_6 / r_8->jac);
            }
            if(_S1745)
            {
                viewed_1 = _S1488 == 0U;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                bool _S1789 = !nee_0;
                if(_S1789)
                {
                    passes_0 = true;
                }
                else
                {
                    float _S1790 = rgb_to_greyscale(light_3.radiance);
                    passes_0 = !(_S1790 > 0.0f);
                }
                if(passes_0)
                {
                    return _S1483;
                }
                float3  _S1791 = pathColor(throughput_8 * lit_0, spectral_weight_1, wavelength_9);
                return Shift_x24init_0(_S1791 / make_float3 (r_8->jac), density_6 / r_8->jac);
            }
            if(_S1745)
            {
                refracted_7 = _S1488 == 4U;
            }
            else
            {
                refracted_7 = false;
            }
            if(refracted_7)
            {
                bool _S1792 = !nee_0;
                if(_S1792)
                {
                    return _S1483;
                }
                if(_S1692)
                {
                    Facets _S1793 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, _S1690, (&surface_11)->random_state);
                    facets_6 = _S1793;
                }
                bool _S1794 = (fcptWorldReadsPath());
                if(_S1794)
                {
                    float3  _S1795 = r_8->dir;
                    float _S1796 = environmentPdf_0(r_8->dir);
                    FKSurface _S1797 = surface_11;
                    BSDFMaterial _S1798 = _S1690;
                    Facets _S1799 = facets_6;
                    FixedArray<float3 , 6>  terms_4;
                    FixedArray<float, 6>  pdfs_6;
                    float3  _S1800 = skyLobes_0((&ray_3)->unit_direction, _S1795, &_S1797, &_S1798, _S1699, is_inside_6, &_S1799, _S1796, &terms_4, &pdfs_6);
                    uint _S1801 = b_7 + 1U;
                    FixedArray<float3 , 6>  _S1802 = terms_4;
                    FixedArray<float, 6>  _S1803 = pdfs_6;
                    float3  _S1804 = skyColor_0(_S1795, &_S1802, &_S1803, _S1801);
                    float3  _S1805 = pathColor(throughput_8 * (_S1804 * r_8->radiance), spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1805 / make_float3 (r_8->jac), density_6 / r_8->jac);
                }
                float _S1806 = environmentPdf_0(r_8->dir);
                float3  _S1807 = skyBSDF((&ray_3)->unit_direction, r_8->dir, surface_11, _S1690, _S1699, is_inside_6, facets_6, _S1806);
                float3  _S1808 = pathColor(throughput_8 * _S1807 * r_8->radiance, spectral_weight_1, wavelength_9);
                return Shift_x24init_0(_S1808 / make_float3 (r_8->jac), density_6 / r_8->jac);
            }
            uint _S1809 = extractBits_0(_S1484, 21U, 1U);
            bool _S1810 = nee_0 != (_S1809 == 1U);
            if(_S1810)
            {
                return _S1483;
            }
            throughput_7 = throughput_8;
            density_5 = density_6;
        }
        else
        {
            if(replay_2)
            {
                _S1783 = _S1738;
            }
            else
            {
                _S1783 = false;
            }
            if(_S1783)
            {
                bool _S1811 = !scatter_2;
                if(_S1811)
                {
                    viewed_1 = true;
                }
                else
                {
                    bool _S1812 = _S1487 != 1U;
                    if(_S1812)
                    {
                        viewed_1 = _S1487 != 3U;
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
                bool _S1813 = _S1487 == 2U;
                if(_S1813)
                {
                    passes_0 = nee_0;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1667;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1488 == 4U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    if(_S1692)
                    {
                        return _S1483;
                    }
                    uint _S1814 = noiseAddress(_S1512, b_7);
                    FKRay _S1815 = ray_3;
                    FKSurface _S1816 = surface_11;
                    Facets _S1817 = facets_6;
                    ShadowContext _S1818 = context_5;
                    SkySample _S1819 = sampleSky_0(&_S1815, &_S1816, wavelength_9, _S1699, is_inside_6, _S1814, &_S1817, &_S1818);
                    float3  _S1820 = pathColor(throughput_6 * _S1819.color, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1820, 1.0f);
                }
                if(_S1813)
                {
                    passes_0 = nee_0;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1667;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float _S1821 = rgb_to_greyscale(light_3.radiance);
                    bool _S1822 = !(_S1821 > 0.0f);
                    if(_S1822)
                    {
                        return _S1483;
                    }
                    float3  _S1823 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1823, 1.0f);
                }
                if(_S1499)
                {
                    passes_0 = _S1488 == 2U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1477;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float3  _S1824 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1824, 1.0f);
                }
                if(_S1499)
                {
                    passes_0 = _S1488 == 1U;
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
                    passes_0 = !_S1667;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float3  _S1825 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1825, 1.0f);
                }
                return _S1483;
            }
            else
            {
                if(_S1709)
                {
                    refracted_7 = scatter_2;
                }
                else
                {
                    refracted_7 = false;
                }
                if(refracted_7)
                {
                    bool _S1826 = b_7 > 0U;
                    if(_S1826)
                    {
                        Reservoir candidate_5 = chain_1;
                        if(_S1724)
                        {
                            float3  _S1827 = safeDivide(throughput_6 * emission_1, chain_throughput_1);
                            (&candidate_5)->radiance = _S1827;
                        }
                        else
                        {
                            if(_S1667)
                            {
                                candidate_5 = here_0;
                            }
                        }
                        float3  _S1828 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_9);
                        Reservoir _S1829 = withEnd(candidate_5, 1U, b_7, _S1828);
                        offer(sel_8, _S1829, _S1828 * make_float3 (scale_4) / make_float3 (density_3));
                    }
                    else
                    {
                        float3  _S1830 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_9);
                        float3  _S1831 = sel_8->glow + _S1830;
                        sel_8->glow = _S1831;
                    }
                    if(nee_0)
                    {
                        float3  _S1832 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_9);
                        Reservoir candidate_6 = chain_1;
                        if(_S1724)
                        {
                            float3  _S1833 = safeDivide(_S1832, chain_throughput_1);
                            (&candidate_6)->radiance = _S1833;
                        }
                        else
                        {
                            if(_S1667)
                            {
                                candidate_6 = here_0;
                                uint _S1834 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S1834;
                                (&candidate_6)->dir = light_3.dir;
                                (&candidate_6)->radiance = light_3.radiance;
                            }
                            else
                            {
                                uint _S1835 = insertBits_0(_S1514, b_7 + 1U, 5U, 5U);
                                uint _S1836 = insertBits_0(_S1835, 2U, 10U, 2U);
                                (&candidate_6)->path = _S1836;
                            }
                        }
                        Reservoir _S1837 = withEnd(candidate_6, 0U, b_7, _S1832);
                        offer(sel_8, _S1837, _S1832 * make_float3 (scale_4) / make_float3 (density_3));
                    }
                    if(nee_0)
                    {
                        if(_S1692)
                        {
                            wrong_side_0 = false;
                        }
                        else
                        {
                            bool _S1838 = environmentMapped_0();
                            wrong_side_0 = _S1838;
                        }
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        uint _S1839 = (fcptMaxBounces());
                        _S1784 = b_7 < _S1839;
                    }
                    else
                    {
                        _S1784 = false;
                    }
                    if(_S1784)
                    {
                        uint _S1840 = noiseAddress(_S1512, b_7);
                        FKRay _S1841 = ray_3;
                        FKSurface _S1842 = surface_11;
                        Facets _S1843 = facets_6;
                        ShadowContext _S1844 = context_5;
                        SkySample _S1845 = sampleSky_0(&_S1841, &_S1842, wavelength_9, _S1699, is_inside_6, _S1840, &_S1843, &_S1844);
                        float3  _S1846 = pathColor(throughput_6 * _S1845.color, spectral_weight_1, wavelength_9);
                        Reservoir candidate_7 = chain_1;
                        if(_S1724)
                        {
                            float3  _S1847 = safeDivide(_S1846, chain_throughput_1);
                            (&candidate_7)->radiance = _S1847;
                        }
                        else
                        {
                            if(_S1667)
                            {
                                candidate_7 = here_0;
                                uint _S1848 = insertBits_0((&candidate_7)->path, 1U, 21U, 1U);
                                (&candidate_7)->path = _S1848;
                                (&candidate_7)->dir = _S1845.dir;
                                (&candidate_7)->radiance = _S1845.radiance;
                            }
                            else
                            {
                                uint _S1849 = insertBits_0(_S1514, b_7 + 1U, 5U, 5U);
                                uint _S1850 = insertBits_0(_S1849, 2U, 10U, 2U);
                                (&candidate_7)->path = _S1850;
                            }
                        }
                        Reservoir _S1851 = withEnd(candidate_7, 4U, b_7, _S1846);
                        offer(sel_8, _S1851, _S1846 * make_float3 (scale_4) / make_float3 (density_3));
                    }
                }
            }
            throughput_7 = throughput_6;
            density_5 = density_3;
        }
        if(scatter_2)
        {
            uint _S1852 = (fcptMaxBounces());
            _S1783 = b_7 <= _S1852;
        }
        else
        {
            _S1783 = false;
        }
        bool _S1853;
        bool _S1854;
        bool _S1855;
        bool _S1856;
        bool straight_0;
        bool _S1857;
        bool _S1858;
        bool _S1859;
        bool _S1860;
        bool _S1861;
        bool _S1862;
        bool _S1863;
        bool _S1864;
        bool _S1865;
        bool _S1866;
        bool _S1867;
        bool _S1868;
        bool _S1869;
        bool _S1870;
        bool _S1871;
        bool _S1872;
        bool _S1873;
        bool _S1874;
        uint b_10;
        float3  throughput_9;
        float3  f_11;
        float3  throughput_10;
        float3  throughput_11;
        float density_7;
        float sky_pdf_3;
        float spread_4;
        if(_S1783)
        {
            if(replay_2)
            {
                viewed_1 = _S1738;
            }
            else
            {
                viewed_1 = false;
            }
            uint _S1875 = extractBits_0(_S1484, 15U, 3U);
            uint _S1876 = extractBits_0(_S1484, 18U, 3U);
            uint _S1877 = _slang_select(_S1737, _S1876,_S1875);
            float3  _S1878 = r_8->dir;
            bool refracted_8 = _S1877 == 1U;
            SampleBSDF _S1879 = SampleBSDF_x24init_0(_S1482, _S1482, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_5 = _S1879;
            if(viewed_1)
            {
                uint _S1880 = extractBits_0(_S1484, 22U, 1U);
                bool _S1881 = is_inside_6 != (_S1880 == 1U);
                if(_S1881)
                {
                    return _S1483;
                }
                bool _S1882 = _S1487 == 1U;
                if(_S1882)
                {
                    float3  _S1883 = (fcptHitPosition((_S1501)));
                    throughput_9 = _S1883;
                }
                else
                {
                    throughput_9 = reconnection_0;
                }
                if(refracted_8)
                {
                    refracted_7 = true;
                }
                else
                {
                    BSDFMaterial _S1884 = _S1690;
                    bool _S1885 = isTranslucent_0(&_S1884);
                    if(_S1885)
                    {
                        refracted_7 = _S1877 == 0U;
                    }
                    else
                    {
                        refracted_7 = false;
                    }
                    if(refracted_7)
                    {
                        float3  _S1886 = (&surface_11)->smooth_n;
                        float3  _S1887 = throughput_9 - (&ray_3)->origin;
                        float3  _S1888 = _slang_select(_S1882, _S1887,_S1878);
                        wrong_side_0 = (dot_0(_S1886, _S1888) * _S1668) < 0.0f;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    refracted_7 = wrong_side_0;
                }
                if(_S1882)
                {
                    float3  _S1889 = (&ray_3)->origin;
                    float _S1890 = (&surface_11)->geometry_offset;
                    float3  _S1891 = (&surface_11)->smooth_n;
                    float3  _S1892 = - (&surface_11)->smooth_n;
                    bool _S1893 = is_inside_6 != refracted_7;
                    float3  _S1894 = _slang_select(_S1893, _S1892,_S1891);
                    float3  _S1895 = throughput_9 - (_S1889 + make_float3 (_S1890) * _S1894);
                    float3  _S1896 = ((((_S1895)) * make_float3(rnorm3df(((_S1895)).x, ((_S1895)).y, ((_S1895)).z))));
                    f_11 = _S1896;
                }
                else
                {
                    f_11 = _S1878;
                }
                if(_S1692)
                {
                    wrong_side_0 = false;
                }
                else
                {
                    bool _S1897 = wrongSide_0(is_inside_6, refracted_7, f_11, (&surface_11)->geometry_n);
                    wrong_side_0 = _S1897;
                }
                if(wrong_side_0)
                {
                    return _S1483;
                }
                float3  _S1898 = throughput_9;
                throughput_9 = f_11;
                b_10 = _S1877;
                wrong_side_0 = false;
                f_11 = _S1898;
            }
            else
            {
                bool _S1899 = !_S1737;
                if(_S1899)
                {
                    SampleBSDF bsdf_sampled_0;
                    SampleBSDF _S1900;
                    if(_S1692)
                    {
                        SampleBSDF _S1901 = (fcptSampleHair(((&surface_11)->hair), (_S1690.albedo), (_S1690.specular_tint), ((&ray_3)->unit_direction), ((&surface_11)->random_state)));
                        _S1900 = _S1901;
                    }
                    else
                    {
                        SampleBSDF _S1902 = sampleBSDF((&ray_3)->unit_direction, (&surface_11)->smooth_n, _S1690, _S1699.x, _S1699.y, facets_6, (&surface_11)->random_state, _S1754);
                        _S1900 = _S1902;
                    }
                    bsdf_sampled_0 = _S1900;
                    if(_S1692)
                    {
                        refracted_7 = !(((&bsdf_sampled_0)->pdf) > 0.0f);
                    }
                    else
                    {
                        refracted_7 = false;
                    }
                    if(refracted_7)
                    {
                        if(replay_2)
                        {
                            return _S1483;
                        }
                        break;
                    }
                    if(_S1692)
                    {
                        wrong_side_0 = false;
                    }
                    else
                    {
                        bool _S1903 = wrongSide_0(is_inside_6, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n);
                        wrong_side_0 = _S1903;
                    }
                    if(wrong_side_0)
                    {
                        _S1784 = (_S1690.transmission) > 0.0f;
                    }
                    else
                    {
                        _S1784 = false;
                    }
                    if(_S1784)
                    {
                        float _S1904 = _S1699.x;
                        float _S1905 = _S1699.y;
                        Facets _S1906 = drawFacets((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, _S1690, (&bsdf_sampled_0)->random_state);
                        SampleBSDF _S1907 = sampleBSDF((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, _S1690, _S1904, _S1905, _S1906, (&bsdf_sampled_0)->random_state, _S1754);
                        (&bsdf_sampled_0)->unit_direction = _S1907.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S1907.refracted;
                        (&bsdf_sampled_0)->throughput = _S1907.throughput;
                        (&bsdf_sampled_0)->lobe = _S1907.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S1908 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n)) * (&surface_11)->geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S1908;
                        }
                    }
                    uint _S1909 = (&bsdf_sampled_0)->lobe;
                    float3  _S1910 = (&bsdf_sampled_0)->unit_direction;
                    bool _S1911 = (&bsdf_sampled_0)->refracted;
                    lobe_5 = bsdf_sampled_0;
                    float _S1912 = (&bsdf_sampled_0)->pdf;
                    float _S1913 = _slang_select(wrong_side_0, 0.0f,_S1912);
                    (&lobe_5)->pdf = _S1913;
                    throughput_9 = _S1910;
                    b_10 = _S1909;
                    refracted_7 = _S1911;
                }
                else
                {
                    throughput_9 = _S1878;
                    b_10 = _S1877;
                    wrong_side_0 = false;
                    refracted_7 = refracted_8;
                }
                f_11 = reconnection_0;
            }
            if(viewed_1)
            {
                _S1784 = true;
            }
            else
            {
                _S1784 = _S1737;
            }
            if(_S1784)
            {
                if(_S1692)
                {
                    SampleBSDF _S1914 = (fcptConnectHair(((&surface_11)->hair), (_S1690.albedo), (_S1690.specular_tint), ((&ray_3)->unit_direction), (throughput_9)));
                    lobe_5 = _S1914;
                }
                else
                {
                    float3  _S1915 = (&ray_3)->unit_direction;
                    float3  _S1916 = negate_0(_S1915);
                    float _S1917 = sign_0(_S1668);
                    float3  _S1918 = (&surface_11)->smooth_n * make_float3 (_S1917);
                    float _S1919 = dot_0(_S1918, throughput_9);
                    float _S1920 = _S1690.roughness;
                    float _S1921 = _S1920 * _S1920;
                    AnisotropicFrame _S1922 = anisotropicFrame(_S1690, _S1918);
                    SheenProfile _S1923 = sheenProfile(_S1916, _S1918, _S1690);
                    CoatFrame _S1924 = coatFrame(_S1690, _S1918);
                    float3  _S1925 = coatSeries(_S1924, _S1690);
                    float3  _S1926 = reflectedHalf(_S1915, throughput_9);
                    bool _S1927 = b_10 == 1U;
                    if(_S1927)
                    {
                        float3  _S1928 = refractedHalf(_S1915, throughput_9, (&surface_11)->smooth_n, _S1699.x, _S1699.y);
                        throughput_10 = _S1928;
                    }
                    else
                    {
                        throughput_10 = _S1926;
                    }
                    Facets _S1929 = facets_6;
                    float3  _S1930 = facets_6.coat_h;
                    bool _S1931 = (dot_0(_S1930, _S1930)) > 0.0f;
                    float3  _S1932 = _slang_select(_S1931, _S1926,_S1482);
                    float _S1933 = _S1699.x;
                    float _S1934 = _S1699.y;
                    Weights _S1935 = lobeWeights(_S1915, _S1916, _S1918, facets_6.h, _S1929.coat_h, throughput_10, _S1932, _S1922, _S1923, _S1924, _S1925, _S1690, _S1933, _S1934);
                    switch(b_10)
                    {
                    case 0U:
                        {
                            float _S1936 = diffusePDF(_S1919, (F32_abs((_S1668))), _S1690, _S1935);
                            float3  _S1937 = diffuseBSDF(throughput_9, _S1918, _S1690, _S1935);
                            density_7 = _S1936;
                            throughput_11 = _S1937;
                            break;
                        }
                    case 1U:
                        {
                            float _S1938 = dot_0(throughput_9, throughput_10);
                            float _S1939 = vndfPDF(_S1916, throughput_10, _S1918, (F32_abs((_S1668))), _S1921, _S1922, _S1935.v_dot_h);
                            float _S1940 = refractPDF(_S1938, _S1939, _S1935, _S1933, _S1934);
                            float _S1941 = maskingG1(throughput_9, _S1918, -1.0f, _S1921, _S1922);
                            float3  _S1942 = refractBSDF(_S1941, _S1690, _S1935);
                            density_7 = _S1940;
                            throughput_11 = _S1942;
                            break;
                        }
                    case 4U:
                        {
                            float _S1943 = sheenVelvetPDF(_S1919, (F32_abs((_S1668))), _S1935);
                            float3  _S1944 = sheenVelvetBSDF(throughput_9, _S1916, _S1926, _S1918, _S1690, _S1935);
                            density_7 = _S1943;
                            throughput_11 = _S1944;
                            break;
                        }
                    case 5U:
                        {
                            float _S1945 = coatPDF(_S1916, _S1932, _S1924, _S1935);
                            float3  _S1946 = coatBSDF(_S1935);
                            density_7 = _S1945;
                            throughput_11 = _S1946;
                            break;
                        }
                    case 6U:
                        {
                            ToonProfile _S1947 = toonProfile(_S1916, _S1918, _S1690);
                            float _S1948 = toonPDF(throughput_9, _S1918, _S1947, _S1935);
                            float3  _S1949 = toonBSDF(throughput_9, _S1918, _S1947, _S1935);
                            density_7 = _S1948;
                            throughput_11 = _S1949;
                            break;
                        }
                    default:
                        {
                            float _S1950 = vndfPDF(_S1916, throughput_10, _S1918, (F32_abs((_S1668))), _S1921, _S1922, _S1935.v_dot_h);
                            float _S1951 = reflectPDF(_S1950, _S1935);
                            float _S1952 = maskingG1(throughput_9, _S1918, 1.0f, _S1921, _S1922);
                            float3  _S1953 = reflectBSDF(_S1952, _S1935);
                            density_7 = _S1951;
                            throughput_11 = _S1953;
                            break;
                        }
                    }
                    bool _S1954 = density_7 > 0.0f;
                    if(_S1954)
                    {
                        SampleBSDF _S1955 = SampleBSDF_x24init_0(throughput_9, throughput_11, (&surface_11)->random_state, _S1927, b_10, density_7);
                        lobe_5 = _S1955;
                    }
                }
            }
            bool _S1956 = b_10 == 0U;
            if(_S1956)
            {
                _S1853 = true;
            }
            else
            {
                _S1853 = b_10 == 4U;
            }
            if(_S1853)
            {
                _S1854 = true;
            }
            else
            {
                _S1854 = b_10 == 6U;
            }
            bool _S1957 = b_10 == 5U;
            float _S1958 = _slang_select(_S1957, _S1690.coat_roughness,_S1690.roughness);
            if(_S1692)
            {
                _S1855 = false;
            }
            else
            {
                bool _S1959 = !_S1854;
                if(_S1959)
                {
                    bool _S1960 = _S1958 == 0.0f;
                    if(_S1960)
                    {
                        _S1855 = true;
                    }
                    else
                    {
                        bool _S1961 = b_10 == 1U;
                        if(_S1961)
                        {
                            _S1855 = (_S1699.x) == (_S1699.y);
                        }
                        else
                        {
                            _S1855 = false;
                        }
                    }
                }
                else
                {
                    _S1855 = false;
                }
            }
            bool _S1962 = !_S1692;
            if(_S1962)
            {
                _S1856 = b_10 == 1U;
            }
            else
            {
                _S1856 = false;
            }
            if(_S1856)
            {
                straight_0 = (_S1690.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_0)
            {
                _S1857 = _S1962;
            }
            else
            {
                _S1857 = false;
            }
            if(_S1857)
            {
                _S1858 = b_10 == 1U;
            }
            else
            {
                _S1858 = false;
            }
            if(_S1858)
            {
                _S1859 = (_S1699.x) == (_S1699.y);
            }
            else
            {
                _S1859 = false;
            }
            BSDFMaterial _S1963 = _S1690;
            bool _S1964 = isTranslucent_0(&_S1963);
            if(_S1964)
            {
                _S1860 = _S1956;
            }
            else
            {
                _S1860 = false;
            }
            if(_S1860)
            {
                _S1861 = (dot_0(throughput_9, (&surface_11)->geometry_n)) < 0.0f;
            }
            else
            {
                _S1861 = false;
            }
            if(nee_0)
            {
                _S1862 = !_S1855;
            }
            else
            {
                _S1862 = false;
            }
            if(_S1862)
            {
                _S1863 = !wrong_side_0;
            }
            else
            {
                _S1863 = false;
            }
            if(_S1863)
            {
                float _S1965 = (&lobe_5)->pdf;
                float3  _S1966 = (&ray_3)->origin;
                float3  _S1967 = (&surface_11)->smooth_n;
                float3  _S1968 = _slang_select(_S1696, _S1482,_S1967);
                float3  _S1969 = (&ray_3)->origin;
                float _S1970 = (&surface_11)->geometry_offset;
                float3  _S1971 = (&surface_11)->smooth_n;
                float3  _S1972 = - (&surface_11)->smooth_n;
                float3  _S1973 = _slang_select(_S1861, _S1972,_S1971);
                NEEVertex _S1974 = NEEVertex_x24init_0(false, _S1965, _S1966, _S1968, _S1969 + make_float3 (_S1970) * _S1973);
                nee_vertex_1 = _S1974;
            }
            else
            {
                if(_S1692)
                {
                    _S1864 = true;
                }
                else
                {
                    bool _S1975 = b_10 != 1U;
                    if(_S1975)
                    {
                        _S1864 = true;
                    }
                    else
                    {
                        _S1864 = (_S1699.x) != (_S1699.y);
                    }
                }
                if(_S1864)
                {
                    (&nee_vertex_1)->none = true;
                }
            }
            bool _S1976 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1976)
            {
                if(_S1854)
                {
                    _S1864 = true;
                }
                else
                {
                    _S1864 = ((&lobe_5)->pdf * (&prev_1)->cos / ((&hit_4)->distance * (&hit_4)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S1864 = false;
            }
            bool _S1977 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1977)
            {
                if(_S1854)
                {
                    _S1865 = true;
                }
                else
                {
                    _S1865 = _S1958 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1865 = false;
            }
            if(_S1737)
            {
                bool _S1978 = !_S1864;
                if(_S1978)
                {
                    return _S1483;
                }
                bool _S1979 = _S1488 != 1U;
                if(_S1979)
                {
                    _S1866 = _S1488 != 2U;
                }
                else
                {
                    _S1866 = false;
                }
                if(_S1866)
                {
                    if(_S1745)
                    {
                        passes_0 = _S1496;
                    }
                    else
                    {
                        passes_0 = false;
                    }
                    if(passes_0)
                    {
                        float _S1980 = (&lobe_5)->pdf;
                        float _S1981 = _slang_select(nee_0, _S1980,0.0f);
                        float _S1982 = escapeWeight_0(_S1981, _S1878);
                        density_7 = _S1982;
                    }
                    else
                    {
                        density_7 = 1.0f;
                    }
                    return Shift_x24init_0(throughput_7 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf)) * r_8->radiance * make_float3 (density_7) / make_float3 (r_8->jac), density_5 * (&lobe_5)->pdf / r_8->jac);
                }
                float3  _S1983 = throughput_7 * make_float3 ((&lobe_5)->pdf);
                float _S1984 = density_5 * (&lobe_5)->pdf;
                throughput_10 = _S1983;
                density_7 = _S1984;
            }
            else
            {
                throughput_10 = throughput_7;
                density_7 = density_5;
            }
            uint _S1985 = (fcptLayers((hit_4)));
            bool _S1986 = _S1985 > 1U;
            if(_S1986)
            {
                _S1866 = (b_10 == 1U) != passes_0;
            }
            else
            {
                _S1866 = false;
            }
            if(viewed_1)
            {
                _S1867 = _S1866;
            }
            else
            {
                _S1867 = false;
            }
            if(_S1867)
            {
                return _S1483;
            }
            if(replay_2)
            {
                _S1868 = b_7 <= _S1500;
            }
            else
            {
                _S1868 = false;
            }
            if(_S1868)
            {
                _S1869 = _S1667;
            }
            else
            {
                _S1869 = false;
            }
            if(_S1869)
            {
                _S1870 = _S1864;
            }
            else
            {
                _S1870 = false;
            }
            if(_S1870)
            {
                _S1871 = true;
            }
            else
            {
                if(viewed_1)
                {
                    _S1871 = !_S1865;
                }
                else
                {
                    _S1871 = false;
                }
            }
            if(_S1871)
            {
                return _S1483;
            }
            if(viewed_1)
            {
                float3  _S1987 = throughput_10 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf));
                float _S1988 = (&lobe_5)->pdf;
                throughput_11 = _S1987;
                sky_pdf_3 = _S1988;
            }
            else
            {
                float3  _S1989 = throughput_10 * max_0((&lobe_5)->throughput, _S1482);
                throughput_11 = _S1989;
                sky_pdf_3 = density_7;
            }
            if(_S1709)
            {
                _S1872 = !_S1724;
            }
            else
            {
                _S1872 = false;
            }
            if(_S1872)
            {
                _S1873 = _S1667;
            }
            else
            {
                _S1873 = false;
            }
            if(_S1873)
            {
                _S1874 = _S1864;
            }
            else
            {
                _S1874 = false;
            }
            float3  chain_throughput_2;
            if(_S1874)
            {
                chain_1 = here_0;
                uint _S1990 = insertBits_0((&chain_1)->path, b_10, 18U, 3U);
                uint _S1991 = _slang_select(nee_0, 1U,0U);
                uint _S1992 = insertBits_0(_S1990, _S1991, 21U, 1U);
                (&chain_1)->path = _S1992;
                float _S1993 = (&chain_1)->jac * (&lobe_5)->pdf;
                (&chain_1)->jac = _S1993;
                (&chain_1)->dir = throughput_9;
                chain_throughput_2 = throughput_11;
            }
            else
            {
                chain_throughput_2 = chain_throughput_1;
            }
            Vertex _S1994 = Vertex_x24init_0(_S1865, b_10, (&lobe_5)->pdf, (F32_abs((dot_0((&surface_11)->geometry_n, throughput_9)))), is_inside_6);
            prev_1 = _S1994;
            float _S1995 = (&lobe_5)->pdf;
            bool _S1996 = b_10 == 1U;
            bool _S1997;
            if(_S1996)
            {
                _S1997 = (_S1699.x) == (_S1699.y);
            }
            else
            {
                _S1997 = false;
            }
            float sky_pdf_4 = _slang_select(_S1997, sky_pdf_1,_S1995);
            float _S1998 = _slang_select(_S1692, 0.0f,sky_pdf_4);
            float _S1999 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_5)->pdf))))), (3.14159274101257324f)));
            bool _S2000 = !_S1855;
            float _S2001 = _slang_select(_S2000, _S1999,0.0f);
            float _S2002 = spread_1 + _S2001;
            bool _S2003;
            if(refracted_7)
            {
                _S2003 = !_S1861;
            }
            else
            {
                _S2003 = false;
            }
            bool is_inside_7;
            if(_S2003)
            {
                bool _S2004 = !is_inside_6;
                is_inside_7 = _S2004;
            }
            else
            {
                is_inside_7 = is_inside_6;
            }
            FKSurface _S2005 = surface_11;
            bool _S2006 = boundsVolume_0(&_S2005);
            bool _S2007;
            if(_S2006)
            {
                _S2007 = !_S1866;
            }
            else
            {
                _S2007 = false;
            }
            if(_S2007)
            {
                FKSurface faced_2 = surface_11;
                float3  _S2008 = (&surface_11)->geometry_n;
                float3  _S2009 = - (&surface_11)->geometry_n;
                float3  _S2010 = _slang_select(turned_1, _S2009,_S2008);
                (&faced_2)->geometry_n = _S2010;
                FKMedium _S2011 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S2012 = (fcptOutsideMedium((hit_4)));
                FKSurface _S2013 = faced_2;
                FKMedium _S2014 = _S2011;
                FKMedium _S2015 = _S2012;
                MediumSides _S2016 = mediumSides_0(&_S2013, &_S2014, filling_2, (&ray_3)->unit_direction, &_S2015);
                bool _S2017 = ((dot_0(throughput_9, (&surface_11)->geometry_n)) > 0.0f) == ((dot_0((&surface_11)->geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S2018 = _slang_select(_S2017, _S2016.front.scatter,_S2016.behind.scatter);
                scatter_in_0 = _S2018;
                float3  _S2019 = scatter_in_0;
                float _S2020 = upsample(scatter_in_0, wavelength_9);
                float3  _S2021 = make_float3 (_S2020);
                float3  _S2022 = _slang_select(_S1732, _S2021,_S2019);
                scatter_in_0 = _S2022;
                float3  _S2023 = _slang_select(_S2017, _S2016.front.extinction,_S2016.behind.extinction);
                extinction_in_0 = _S2023;
                float3  _S2024 = extinction_in_0;
                float _S2025 = upsample(extinction_in_0, wavelength_9);
                float3  _S2026 = make_float3 (_S2025);
                float3  _S2027 = _slang_select(_S1732, _S2026,_S2024);
                extinction_in_0 = _S2027;
                float _S2028 = _slang_select(_S2017, _S2016.front.g,_S2016.behind.g);
                g_in_0 = _S2028;
                uint _S2029 = _S2016.fillings.x;
                uint _S2030 = _S2016.fillings.y;
                uint _S2031 = _slang_select(_S2017, _S2030,_S2029);
                bool _S2032 = (fcptVaryingUsed());
                uint _S2033 = _slang_select(_S2032, _S2031,4294967295U);
                filling_2 = _S2033;
            }
            (&ray_3)->unit_direction = throughput_9;
            bool _S2034 = !_S1866;
            if(_S2034)
            {
                float _S2035 = (&surface_11)->geometry_offset;
                float _S2036 = _slang_select(straight_0, 0.0f,_S2035);
                float3  _S2037 = (&surface_11)->smooth_n;
                float3  _S2038 = - (&surface_11)->smooth_n;
                bool _S2039 = is_inside_7 != _S1861;
                float3  _S2040 = _slang_select(_S2039, _S2038,_S2037);
                float3  _S2041 = (&ray_3)->origin + make_float3 (_S2036) * _S2040;
                (&ray_3)->origin = _S2041;
            }
            throughput_10 = throughput_11;
            chain_throughput_1 = chain_throughput_2;
            density_7 = sky_pdf_3;
            passes_0 = _S1866;
            viewed_1 = _S1859;
            sky_pdf_3 = _S1998;
            spread_4 = _S2002;
            reconnection_0 = f_11;
            is_inside_5 = is_inside_7;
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
            is_inside_5 = is_inside_6;
        }
        uint _S2042 = (fcptMaxBounces());
        bool _S2043 = b_7 >= _S2042;
        if(_S2043)
        {
            if(nee_0)
            {
                refracted_7 = true;
            }
            else
            {
                refracted_7 = !scatter_2;
            }
            if(refracted_7)
            {
                wrong_side_0 = true;
            }
            else
            {
                uint _S2044 = (fcptMaxBounces());
                wrong_side_0 = b_7 > _S2044;
            }
            refracted_7 = wrong_side_0;
        }
        else
        {
            refracted_7 = false;
        }
        if(replay_2)
        {
            wrong_side_0 = refracted_7;
        }
        else
        {
            wrong_side_0 = false;
        }
        if(wrong_side_0)
        {
            return _S1483;
        }
        float density_8;
        if(_S1709)
        {
            if(_S1477)
            {
                float3  _S2045 = pathColor(throughput_10 * emission_1, spectral_weight_1, wavelength_9);
                Reservoir candidate_8 = chain_1;
                uint _S2046 = extractBits_0((&chain_1)->path, 10U, 2U);
                bool _S2047 = _S2046 == 1U;
                if(_S2047)
                {
                    float3  _S2048 = safeDivide(_S2045, chain_throughput_1);
                    (&candidate_8)->radiance = _S2048;
                }
                Reservoir _S2049 = withEnd(candidate_8, 2U, b_7, _S2045);
                offer(sel_8, _S2049, _S2045 * make_float3 (scale_4) / make_float3 (density_7));
            }
            if(_S1477)
            {
                _S1784 = true;
            }
            else
            {
                _S1784 = scatter_2;
            }
            if(_S1784)
            {
                float _S2050 = survivalProbability(abs_0(throughput_10), density_7);
                density_8 = _S2050;
            }
            else
            {
                density_8 = 1.0f;
            }
            if(refracted_7)
            {
                _S1853 = true;
            }
            else
            {
                bool _S2051 = density_8 < 1.0f;
                if(_S2051)
                {
                    uint _S2052 = noiseAddress(_S1512, b_7);
                    Random _S2053 = draw(_S2052, 8U);
                    _S1853 = density_8 < (_S2053.value);
                }
                else
                {
                    _S1853 = false;
                }
            }
            if(_S1853)
            {
                break;
            }
            float _S2054 = density_7 * density_8;
            density_8 = _S2054;
        }
        else
        {
            density_8 = density_7;
        }
        uint _S2055 = layer_1 ^ 1U;
        uint _S2056 = _slang_select(passes_0, _S2055,0U);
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
            uint _S2057 = b_10 + 1U;
            raster_1 = _S1629;
            b_7 = _S2057;
            layer_1 = _S2056;
            continue;
        }
        FKRay _S2058 = ray_3;
        float _S2059 = distance_1(reconnection_0, (&ray_3)->origin) * 1.0010000467300415f;
        if(replay_2)
        {
            _S1784 = _S1738;
        }
        else
        {
            _S1784 = false;
        }
        if(_S1784)
        {
            _S1853 = _S1487 == 1U;
        }
        else
        {
            _S1853 = false;
        }
        float _S2060 = _slang_select(_S1853, _S2059,4.294967296e+09f);
        bool _S2061 = !_S1692;
        if(straight_0)
        {
            _S1854 = true;
        }
        else
        {
            _S1854 = _S1692;
        }
        if(_S1854)
        {
            _S1855 = true;
        }
        else
        {
            _S1855 = _S1477;
        }
        FKHit _S2062;
        if(_S1855)
        {
            _S2062 = hit_4;
        }
        else
        {
            _S2062 = _S1755;
        }
        FKHit _S2063 = (fcptTraverseInstanceBVH((_S2058), (_S1636), (_S2060), (_S2061), (_S2062), (viewed_1)));
        hit_4 = _S2063;
        if(replay_2)
        {
            _S1856 = _S1738;
        }
        else
        {
            _S1856 = false;
        }
        if(_S1856)
        {
            _S1857 = _S1487 == 1U;
        }
        else
        {
            _S1857 = false;
        }
        if(_S1857)
        {
            _S1858 = ((&hit_4)->instance_index) == (_S1501.instance_index);
        }
        else
        {
            _S1858 = false;
        }
        if(_S1858)
        {
            _S1859 = ((&hit_4)->triangle_index) == (_S1501.triangle_index);
        }
        else
        {
            _S1859 = false;
        }
        if(_S1859)
        {
            (&hit_4)->uv = _S1501.uv;
            float _S2064 = distance_1(reconnection_0, (&ray_3)->origin);
            (&hit_4)->distance = _S2064;
        }
        if(replay_2)
        {
            _S1860 = _S1738;
        }
        else
        {
            _S1860 = false;
        }
        if(_S1860)
        {
            _S1861 = _S1487 == 3U;
        }
        else
        {
            _S1861 = false;
        }
        if(_S1861)
        {
            _S1862 = ((&hit_4)->instance_index) != 4294967295U;
        }
        else
        {
            _S1862 = false;
        }
        if(_S1862)
        {
            return _S1483;
        }
        Reservoir _S2065 = chain_1;
        uint _S2066 = filling_2;
        for(;;)
        {
            bool _S2067 = (fcptVaryingUsed());
            if(_S2067)
            {
                _S1863 = _S2066 != 4294967295U;
            }
            else
            {
                _S1863 = false;
            }
            if(_S1863)
            {
                float _S2068 = (fcptMajorant((_S2066)));
                _S1864 = _S2068 > 0.0f;
            }
            else
            {
                _S1864 = any_1(scatter_in_0 > make_float3 (0.0f));
            }
            if(replay_2)
            {
                _S1865 = _S1738;
            }
            else
            {
                _S1865 = false;
            }
            if(_S1865)
            {
                _S1866 = _S1487 == 1U;
            }
            else
            {
                _S1866 = false;
            }
            if(_S1866)
            {
                _S1867 = _S1864;
            }
            else
            {
                _S1867 = false;
            }
            if(_S1867)
            {
                ended_0 = _S1483;
                sky_pdf_2 = sky_pdf_3;
                spread_2 = spread_4;
                width_4 = width_3;
                density_4 = density_8;
                throughput_9 = throughput_10;
                b_10 = b_7;
                _S1868 = true;
                break;
            }
            bool _S2069 = (&prev_1)->rough;
            if(_S2069)
            {
                _S1868 = !_S1864;
            }
            else
            {
                _S1868 = false;
            }
            (&prev_1)->rough = _S1868;
            uint _S2070 = b_7 + 320U;
            bool _S2071 = b_7 == 4294967295U;
            uint _S2072 = _slang_select(_S2071, 384U,_S2070);
            uint _S2073 = stream(_S1512, _S2072);
            uint tracking_1 = _S2073;
            weight_2 = throughput_4;
            glowed_0 = _S1482;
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
                    _S1481 = int(2);
                    break;
                }
                float _S2074 = (&hit_4)->distance;
                if(_S1863)
                {
                    float3  _S2075 = (&ray_3)->origin;
                    float3  _S2076 = (&ray_3)->unit_direction;
                    float _S2077 = (&hit_4)->distance;
                    bool _S2078 = b_10 == 4294967295U;
                    uint _S2079 = _slang_select(_S2078, 0U,b_10);
                    uint _S2080 = (&prev_1)->lobe;
                    uint _S2081 = _slang_select(_S2078, 3U,_S2080);
                    float _S2082 = (fcptTrackMedium((_S2066), (_S2075), (_S2076), (_S2077), (&tracking_1), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S2079), (_S2081), (_S2078)));
                    spread_3 = _S2082;
                }
                else
                {
                    if(_S1864)
                    {
                        uint _S2083 = noiseAddress(_S1512, b_10);
                        Random _S2084 = draw(_S2083, 10U);
                        float _S2085 = 3.0f * _S2084.value;
                        uint _S2086 = (U32_min((uint(_S2085)), (2U)));
                        float _S2087 = - (F32_log((1.0f - (_S2085 - float(_S2086))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S2086);
                        spread_3 = _S2087;
                    }
                    else
                    {
                        spread_3 = _S2074;
                    }
                }
                bool _S2088 = !(spread_3 < ((&hit_4)->distance));
                if(_S2088)
                {
                    _S1481 = int(2);
                    break;
                }
                fcptScattered((scatter_in_0), (extinction_in_0));
                if(_S1863)
                {
                    _S1869 = _S1709;
                }
                else
                {
                    _S1869 = false;
                }
                if(_S1869)
                {
                    uint _S2089 = b_10 + 1U;
                    uint _S2090 = (fcptMaxBounces());
                    _S1870 = _S2089 <= _S2090;
                }
                else
                {
                    _S1870 = false;
                }
                if(_S1870)
                {
                    float3  _S2091 = pathColor(throughput_11 * glowed_0, spectral_weight_1, wavelength_9);
                    float3  _S2092 = _S2091 / make_float3 (density_4);
                    float3  _S2093 = sel_8->glow + _S2092;
                    sel_8->glow = _S2093;
                }
                else
                {
                }
                glowed_0 = _S1482;
                uint b_11 = b_10 + 1U;
                uint _S2094 = (fcptMaxBounces());
                bool _S2095 = b_11 > _S2094;
                if(_S2095)
                {
                    _S1481 = int(1);
                    ended_0 = _S1483;
                    spread_3 = spread_2;
                    width_5 = width_4;
                    throughput_9 = throughput_11;
                    b_8 = b_11;
                    break;
                }
                float3  _S2096 = (&ray_3)->origin + make_float3 (spread_3) * (&ray_3)->unit_direction;
                (&ray_3)->origin = _S2096;
                bool _S2097 = !_S1863;
                if(_S2097)
                {
                    float3  _S2098 = flightWeight_0(scatter_in_0, extinction_in_0, spread_3, true);
                    float3  _S2099 = throughput_11 * _S2098;
                    throughput_9 = _S2099;
                }
                else
                {
                    if(_S1732)
                    {
                        float _S2100 = upsample(weight_2, wavelength_9);
                        float3  _S2101 = throughput_11 * make_float3 (_S2100);
                        throughput_9 = _S2101;
                    }
                    else
                    {
                        float3  _S2102 = throughput_11 * weight_2;
                        throughput_9 = _S2102;
                    }
                }
                uint _S2103 = stream(_S1512, b_11 + 320U);
                tracking_1 = _S2103;
                weight_2 = throughput_4;
                float width_8 = width_4 + spread_2 * spread_3;
                float _S2104 = spread_2 + 3.14159274101257324f;
                if(_S1709)
                {
                    _S1871 = true;
                }
                else
                {
                    bool _S2105 = b_11 == _S1500;
                    if(_S2105)
                    {
                        _S1871 = _S2097;
                    }
                    else
                    {
                        _S1871 = false;
                    }
                }
                if(_S1871)
                {
                    float3  _S2106 = (&ray_3)->origin;
                    float3  _S2107 = (&ray_3)->unit_direction;
                    float3  _S2108 = (&ray_3)->unit_direction;
                    uint _S2109 = noiseAddress(_S1512, b_11);
                    float3  _S2110 = extinction_in_0;
                    float3  _S2111 = extinction_in_0;
                    uint2  _S2112 = make_uint2 (_S2066);
                    float3  _S2113 = (&ray_3)->unit_direction;
                    uint _S2114 = arrivalLobe_0(b_11, (&prev_1)->lobe);
                    FKHit _S2115 = _S1755;
                    ShadowContext _S2116 = ShadowContext_x24init_0(_S2110, _S2111, _S2112, _S2113, b_11, _S2114, false, spread_3, width_8, &_S2115, false);
                    ShadowContext _S2117 = _S2116;
                    TreeSample _S2118 = sampleLightTree_0(_S2106, _S2107, _S2108, 0.0f, true, _S2109, &_S2117);
                    float _S2119 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S2118.dir));
                    uint _S2120 = (fcptMaxBounces());
                    bool _S2121 = b_11 < _S2120;
                    if(_S2121)
                    {
                        _S1872 = (_S2118.density) > 0.0f;
                    }
                    else
                    {
                        _S1872 = false;
                    }
                    float _S2122 = _slang_select(_S1872, _S2119,0.0f);
                    float3  _S2123 = throughput_9 * _S2118.radiance;
                    float _S2124 = powerHeuristic(_S2118.density, _S2122);
                    float3  _S2125 = pathColor(_S2123 * make_float3 (_S2119 * _S2124), spectral_weight_1, wavelength_9);
                    f_11 = _S2125;
                }
                else
                {
                    f_11 = _S1482;
                }
                if(replay_2)
                {
                    _S1872 = b_11 == _S1500;
                }
                else
                {
                    _S1872 = false;
                }
                if(_S1872)
                {
                    bool _S2126 = _S1487 == 2U;
                    if(_S2126)
                    {
                        float _S2127 = resamplingTarget(f_11);
                        _S1873 = _S2127 > 0.0f;
                    }
                    else
                    {
                        _S1873 = false;
                    }
                    if(_S1873)
                    {
                        Shift _S2128 = Shift_x24init_0(f_11, 1.0f);
                        _S1481 = int(1);
                        ended_0 = _S2128;
                        spread_3 = _S2104;
                        width_5 = width_8;
                        b_8 = b_11;
                        break;
                    }
                    _S1481 = int(1);
                    ended_0 = _S1483;
                    spread_3 = _S2104;
                    width_5 = width_8;
                    b_8 = b_11;
                    break;
                }
                if(replay_2)
                {
                    uint _S2129 = (fcptMaxBounces());
                    _S1873 = b_11 >= _S2129;
                }
                else
                {
                    _S1873 = false;
                }
                if(_S1873)
                {
                    _S1481 = int(1);
                    ended_0 = _S1483;
                    spread_3 = _S2104;
                    width_5 = width_8;
                    b_8 = b_11;
                    break;
                }
                if(_S1709)
                {
                    Reservoir candidate_9 = _S2065;
                    uint _S2130 = extractBits_0(_S2065.path, 24U, 8U);
                    uint _S2131 = insertBits_0(0U, _S2130, 24U, 8U);
                    uint _S2132 = extractBits_0(_S2065.path, 10U, 2U);
                    bool _S2133 = _S2132 == 1U;
                    if(_S2133)
                    {
                        float3  _S2134 = safeDivide(f_11, chain_throughput_1);
                        (&candidate_9)->radiance = _S2134;
                    }
                    else
                    {
                        uint _S2135 = insertBits_0(_S2131, b_11 + 1U, 5U, 5U);
                        uint _S2136 = insertBits_0(_S2135, 2U, 10U, 2U);
                        (&candidate_9)->path = _S2136;
                    }
                    Reservoir _S2137 = withEnd(candidate_9, 0U, b_11, f_11);
                    offer(sel_8, _S2137, f_11 * make_float3 (scale_4) / make_float3 (density_4));
                    float _S2138 = survivalProbability(abs_0(throughput_9), density_4);
                    uint _S2139 = (fcptMaxBounces());
                    bool _S2140 = b_11 >= _S2139;
                    if(_S2140)
                    {
                        _S1874 = true;
                    }
                    else
                    {
                        bool _S2141 = _S2138 < 1.0f;
                        if(_S2141)
                        {
                            uint _S2142 = noiseAddress(_S1512, b_11);
                            Random _S2143 = draw(_S2142, 8U);
                            _S1874 = _S2138 < (_S2143.value);
                        }
                        else
                        {
                            _S1874 = false;
                        }
                    }
                    if(_S1874)
                    {
                        _S1481 = int(1);
                        ended_0 = _S1483;
                        spread_3 = _S2104;
                        width_5 = width_8;
                        b_8 = b_11;
                        break;
                    }
                    float _S2144 = density_4 * _S2138;
                    density_4 = _S2144;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S2145 = noiseAddress(_S1512, b_11);
                float3  _S2146 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S2145, &phase_pdf_1);
                (&ray_3)->unit_direction = _S2146;
                NEEVertex _S2147 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_3)->origin, _S1482, (&ray_3)->origin);
                nee_vertex_1 = _S2147;
                Vertex _S2148 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_5);
                prev_1 = _S2148;
                float _S2149 = (&prev_1)->pdf;
                FKRay _S2150 = ray_3;
                FKHit _S2151 = (fcptTraverseInstanceBVH((_S2150), (true), (4.294967296e+09f), (false), (_S1755), (false)));
                hit_4 = _S2151;
                b_10 = b_11;
                throughput_11 = throughput_9;
                spread_2 = _S2104;
                width_4 = width_8;
                sky_pdf_2 = _S2149;
            }
            if(_S1481 != int(2))
            {
                spread_2 = spread_3;
                width_4 = width_5;
                b_10 = b_8;
                _S1868 = true;
                break;
            }
            ended_0 = _S1483;
            throughput_9 = throughput_11;
            _S1868 = false;
            break;
        }
        if(_S1868)
        {
            return ended_0;
        }
        if(viewed_1)
        {
            _S1869 = b_10 == b_7;
        }
        else
        {
            _S1869 = false;
        }
        bool _S2152 = ((&hit_4)->instance_index) == 4294967295U;
        if(_S2152)
        {
            uint _S2153 = (fcptMaxBounces());
            bool _S2154 = b_10 >= _S2153;
            if(_S2154)
            {
                passes_0 = !straight_0;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                return _S1483;
            }
            Reservoir _S2155 = chain_1;
            FKRay _S2156 = ray_3;
            Vertex _S2157 = prev_1;
            NEEVertex _S2158 = nee_vertex_1;
            Shift _S2159 = escape_0(r_8, replay_2, _S1500, _S1487, _S1485, _S1488, scale_4, _S1514, &_S2155, chain_throughput_1, b_10, &_S2156, throughput_9, density_4, &_S2157, &_S2158, sky_pdf_2, spectral_weight_1, wavelength_9, sel_8);
            return _S2159;
        }
        FKHit _S2160 = hit_4;
        uint _S2161 = filling_2;
        float3  _S2162 = scatter_in_0;
        float3  _S2163 = extinction_in_0;
        float3  _S2164 = weight_2;
        float3  _S2165 = glowed_0;
        uint _S2166 = (fcptMaxBounces());
        bool _S2167 = b_10 >= _S2166;
        float3  _S2168 = _slang_select(_S2167, _S1482,_S2165);
        float3  _S2169 = (&ray_3)->origin + make_float3 (_S2160.distance) * (&ray_3)->unit_direction;
        (&ray_3)->origin = _S2169;
        bool _S2170 = (fcptVaryingUsed());
        if(_S2170)
        {
            _S1870 = _S2161 != 4294967295U;
        }
        else
        {
            _S1870 = false;
        }
        if(_S1870)
        {
            if(_S1709)
            {
                float3  _S2171 = pathColor(throughput_9 * _S2168, spectral_weight_1, wavelength_9);
                float3  _S2172 = _S2171 / make_float3 (density_4);
                float3  _S2173 = sel_8->glow + _S2172;
                sel_8->glow = _S2173;
            }
            else
            {
            }
            float3  _S2174 = throughput_9 * _S2164;
            throughput_11 = _S2174;
        }
        else
        {
            bool _S2175 = any_1(_S2163 > _S1482);
            if(_S2175)
            {
                float3  _S2176 = flightWeight_0(_S2162, _S2163, _S2160.distance, false);
                float3  _S2177 = throughput_9 * _S2176;
                throughput_11 = _S2177;
            }
            else
            {
                throughput_11 = throughput_9;
            }
        }
        float width_9 = width_4 + spread_2 * _S2160.distance;
        viewed_0 = _S1869;
        width_3 = width_9;
        throughput_3 = throughput_11;
        density_3 = density_4;
        sky_pdf_1 = sky_pdf_2;
        spread_1 = spread_2;
        uint _S2057 = b_10 + 1U;
        raster_1 = _S1629;
        b_7 = _S2057;
        layer_1 = _S2056;
    }
    return _S1483;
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
        *_slang_vector_get_element_ptr(&result_16, i_26) = (F32_tan((_slang_vector_get_element(x_25, i_26))));
        i_26 = i_26 + int(1);
    }
    return result_16;
}

static __device__ float3  acos_0(float3  x_26)
{
    float3  result_17;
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
        *_slang_vector_get_element_ptr(&result_17, i_27) = (F32_acos((_slang_vector_get_element(x_26, i_27))));
        i_27 = i_27 + int(1);
    }
    return result_17;
}

__device__ Random normal_distribution(uint state_4)
{
    Random _S2178 = pcg(state_4);
    Random _S2179 = pcg(_S2178.state);
    float _S2180 = 6.28318548202514648f * _S2178.value;
    float _S2181 = (F32_sqrt((-2.0f * clamp_0((F32_log((_S2179.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S2179.state, _S2181 * (F32_cos((_S2180))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_5, float3  value_2)
{
    RandomSphere _S2182;
    (&_S2182)->state = state_5;
    (&_S2182)->value = value_2;
    return _S2182;
}

__device__ RandomSphere random_sphere(uint state_6)
{
    Random _S2183 = normal_distribution(state_6);
    Random _S2184 = normal_distribution(_S2183.state);
    Random _S2185 = normal_distribution(_S2184.state);
    float3  _S2186 = make_float3 (_S2183.value, _S2184.value, _S2185.value);
    float3  _S2187 = ((((_S2186)) * make_float3(rnorm3df(((_S2186)).x, ((_S2186)).y, ((_S2186)).z))));
    return RandomSphere_x24init_0(_S2185.state, _S2187);
}

__device__ float3  worldToTangent(float3  v_12, float3  n_14)
{
    float3  a_10 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S2188 = (F32_abs((dot_0(n_14, a_10)))) > 0.9999847412109375f;
    float3  a_11;
    if(_S2188)
    {
        float3  _S2189 = make_float3 (1.0f, 0.0f, 0.0f);
        a_11 = _S2189;
    }
    else
    {
        a_11 = a_10;
    }
    float3  _S2190 = cross_0(n_14, a_11);
    float3  _S2191 = ((((_S2190)) * make_float3(rnorm3df(((_S2190)).x, ((_S2190)).y, ((_S2190)).z))));
    float3  _S2192 = cross_0(n_14, _S2191);
    return make_float3 (dot_0(v_12, _S2191), dot_0(v_12, n_14), dot_0(v_12, _S2192));
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_15)
{
    float3  t_12;
    float3  _S2193 = p1_0 - p0_0;
    float3  _S2194 = p2_0 - p0_0;
    float2  _S2195 = uv1_0 - uv0_0;
    float2  _S2196 = uv2_0 - uv0_0;
    float _S2197 = _S2195.x;
    float _S2198 = _S2196.y;
    float _S2199 = _S2195.y;
    float _S2200 = _S2196.x;
    float _S2201 = _S2197 * _S2198 - _S2199 * _S2200;
    float _S2202 = 1.0f / _S2201;
    float3  t_13 = (_S2193 * make_float3 (_S2198) - _S2194 * make_float3 (_S2199)) * make_float3 (_S2202);
    float3  _S2203 = (_S2194 * make_float3 (_S2197) - _S2193 * make_float3 (_S2200)) * make_float3 (_S2202);
    for(;;)
    {
        float3  _S2204 = t_13 - n_15 * make_float3 (dot_0(n_15, t_13));
        bool _S2205 = (dot_0(_S2204, _S2204)) > 0.0f;
        if(_S2205)
        {
            float3  _S2206 = ((((_S2204)) * make_float3(rnorm3df(((_S2204)).x, ((_S2204)).y, ((_S2204)).z))));
            t_12 = _S2206;
            break;
        }
        float3  _S2207 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_15);
        float3  _S2208 = ((((_S2207)) * make_float3(rnorm3df(((_S2207)).x, ((_S2207)).y, ((_S2207)).z))));
        t_12 = _S2208;
        break;
    }
    bool _S2209 = (dot_0(cross_0(n_15, t_12), _S2203)) > 0.0f;
    if(_S2209)
    {
        float3  _S2210 = negate_0(t_12);
        t_12 = _S2210;
    }
    float3  _S2211 = cross_0(n_15, t_12);
    return makeMatrix<float, 3, 3> (t_12, _S2211, n_15);
}

__device__ float3  tangentToWorldNormalMap(float3  v_13, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_13, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_4, float3  uvw_0, float3  position_1)
{
    float3  _S2212 = t1_0 - t0_0;
    float3  _S2213 = t2_2 - t0_0;
    float3  _S2214 = t2_2 - t1_0;
    float _S2215 = (F32_min((length_0(_S2212)), ((F32_min((length_0(_S2213)), (length_0(_S2214)))))));
    float3  _S2216 = make_float3 (distance_1(position_1, t0_0), distance_1(position_1, t1_0), distance_1(position_1, t2_2));
    float3  _S2217 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S2218 = dot_0(geometry_n_4, _S2217);
    float3  _S2219 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S2220 = dot_0(geometry_n_4, _S2219);
    float3  _S2221 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S2222 = acos_0(min_1(abs_0(make_float3 (_S2218, _S2220, dot_0(geometry_n_4, _S2221))), make_float3 (1.0f)));
    float3  _S2223 = clamp_1(tan_0(_S2222), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_0(dot_0(_S2216 * _S2223, uvw_0), 0.0f, _S2215 * 0.125f);
}

__device__ bool passesLight(float transmission_2, float3  translucent_1)
{
    bool _S2224 = transmission_2 > 0.0f;
    bool _S2225;
    if(_S2224)
    {
        _S2225 = true;
    }
    else
    {
        float _S2226 = rgb_to_greyscale(translucent_1);
        _S2225 = _S2226 > 0.0f;
    }
    return _S2225;
}

__device__ Weights normalWeights(float3  in_dir_13, float3  n_16, BSDFMaterial material_29, float eta_i_10, float eta_o_9)
{
    float3  _S2227 = negate_0(in_dir_13);
    float _S2228 = sign_0(dot_0(n_16, _S2227));
    float3  _S2229 = n_16 * make_float3 (_S2228);
    CoatFrame _S2230 = coatFrame(material_29, _S2229);
    float3  _S2231 = make_float3 (0.0f);
    bool _S2232 = (material_29.coat) > 0.0f;
    float3  _S2233 = _slang_select(_S2232, _S2230.normal,_S2231);
    AnisotropicFrame _S2234 = anisotropicFrame(material_29, _S2229);
    SheenProfile _S2235 = sheenProfile(_S2227, _S2229, material_29);
    float3  _S2236 = coatSeries(_S2230, material_29);
    Weights _S2237 = lobeWeights(in_dir_13, _S2227, _S2229, _S2229, _S2233, _S2229, _S2233, _S2234, _S2235, _S2230, _S2236, material_29, eta_i_10, eta_o_9);
    return _S2237;
}

__device__ float stratifiedWavelengthU(uint pixel_1, uint n_17, float u_4)
{
    uint _S2238 = wavelengthStratum(pixel_1, n_17);
    return (float(_S2238) + u_4) / 128.0f;
}

__device__ float3  straightThrough(BSDFMaterial material_30)
{
    return make_float3 (material_30.transmission * (1.0f - material_30.metallic)) * sqrt_0(material_30.albedo);
}

__device__ float hairRow(float3  in_dir_14, float3  t_14, float3  out_dir_3, uint p_14, float w_20, float alpha_9, uint nt_0)
{
    uint _S2239 = p_14 % 4U;
    float _S2240 = w_20 * HAIR_WIDTHS_0[_S2239];
    float _S2241 = (F32_asin((clamp_0(dot_0(out_dir_3, t_14), -1.0f, 1.0f)))) - (F32_asin((clamp_0(dot_0(in_dir_14, t_14), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S2239] * alpha_9;
    return ((F32_asinh((_S2241 / _S2240))) / (F32_asinh((3.14159274101257324f / _S2240))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_15, float3  t_15, float3  out_dir_4, uint np_0)
{
    float3  _S2242 = worldToTangent(out_dir_4, t_15);
    float3  _S2243 = worldToTangent(in_dir_15, t_15);
    return (F32_frac((((F32_atan2((_S2242.z), (_S2242.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S2243.z), (1.17549435082228751e-38f - _S2243.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_16, float3  t_16, uint p_15, float row_0, float column_0, float w_21, float alpha_10, uint nt_1, uint np_1)
{
    float3  _S2244 = worldToTangent(in_dir_16, t_16);
    uint _S2245 = p_15 % 4U;
    float _S2246 = w_21 * HAIR_WIDTHS_0[_S2245];
    float _S2247 = (F32_asin((clamp_0(dot_0(in_dir_16, t_16), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S2245] * alpha_10 + _S2246 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S2246))))));
    float _S2248 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S2244.z), (1.17549435082228751e-38f - _S2244.x)));
    float _S2249 = (F32_cos((_S2247)));
    float3  _S2250 = tangentToWorld(make_float3 (_S2249 * (F32_cos((_S2248))), (F32_sin((_S2247))), _S2249 * (F32_sin((_S2248)))), t_16);
    return _S2250;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_18, BSDFMaterial material_31, float coverage_1)
{
    float3  through_3;
    if((material_31.ior) == 1.0f)
    {
        float3  _S2251 = straightThrough(material_31);
        through_3 = _S2251;
    }
    else
    {
        through_3 = make_float3 (0.0f);
    }
    CoatFrame _S2252 = coatFrame(material_31, n_18);
    bool _S2253 = (_S2252.ior) > 0.0f;
    if(_S2253)
    {
        float _S2254 = fresnel((F32_abs((dot_0(_S2252.normal, toward_1)))), 1.0f, _S2252.ior);
        float3  _S2255 = mix_0(make_float3 (1.0f), make_float3 (1.0f - _S2254) * material_31.coat_tint, material_31.coat);
        float3  through_4 = through_3 * _S2255;
        through_3 = through_4;
    }
    return through_3 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ float rayLight(FKLight light_4, float4  a_12, float4  b_12, FKRay ray_4, float max_len_1)
{
    float3  _S2256 = float3 {a_12.x, a_12.y, a_12.z};
    float _S2257 = dot_0(_S2256, _S2256);
    bool _S2258 = !(_S2257 > 0.0f);
    if(_S2258)
    {
        FKRay _S2259 = ray_4;
        float _S2260 = raySphere_0(light_4.position, light_4.variance, &_S2259, max_len_1);
        return _S2260;
    }
    float3  _S2261 = float3 {b_12.x, b_12.y, b_12.z};
    float3  _S2262 = cross_0(_S2256, _S2261);
    float _S2263 = dot_0(ray_4.unit_direction, _S2262);
    bool _S2264 = !(_S2263 > 0.0f);
    if(_S2264)
    {
        return 4.294967296e+09f;
    }
    float _S2265 = dot_0(light_4.position - ray_4.origin, _S2262) / _S2263;
    bool _S2266 = _S2265 > 0.0000152587890625f;
    bool _S2267;
    if(_S2266)
    {
        _S2267 = _S2265 < max_len_1;
    }
    else
    {
        _S2267 = false;
    }
    bool _S2268 = !_S2267;
    if(_S2268)
    {
        return 4.294967296e+09f;
    }
    float3  _S2269 = ray_4.origin + make_float3 (_S2265) * ray_4.unit_direction - light_4.position;
    float _S2270 = dot_0(_S2269, _S2256) / _S2257;
    float _S2271 = dot_0(_S2269, _S2261) / dot_0(_S2261, _S2261);
    float2  _S2272 = make_float2 (_S2270, _S2271);
    float _S2273 = (F32_max((_S2270 * _S2270), (_S2271 * _S2271)));
    float _S2274 = dot_1(_S2272, _S2272);
    bool _S2275 = (a_12.w) > 0.0f;
    float _S2276 = _slang_select(_S2275, _S2274,_S2273);
    bool _S2277 = _S2276 <= 1.0f;
    float _S2278 = _slang_select(_S2277, _S2265,4.294967296e+09f);
    return _S2278;
}

__device__ Shift walk_hook(Domain dom_9, Reservoir r_9, bool replay_3, float scale_5, Selection * sel_9)
{
    Domain _S2279 = dom_9;
    Reservoir _S2280 = r_9;
    Shift _S2281 = walk_0(&_S2279, &_S2280, replay_3, scale_5, sel_9);
    return _S2281;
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
    uint i_28 = 0U;
    for(;;)
    {
        if(i_28 < 4U)
        {
        }
        else
        {
            break;
        }
        uint _S2282 = size_1 - 1U;
        uint _S2283 = (x_27 + size_1 / 2U) & _S2282;
        bool _S2284 = i_28 < 2U;
        uint _S2285 = _slang_select(_S2284, x_27,_S2283);
        uint l_5 = _S2285;
        uint r_10 = y_6;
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
            uint _S2286 = hash(((r_10 ^ (t_17 << 16U)) ^ (k_4 << 28U)) ^ ((i_28 & 1U) << 31U));
            uint _S2287 = l_5 ^ (_S2286 & _S2282);
            uint k_5 = k_4 + 1U;
            l_5 = r_10;
            r_10 = _S2287;
            k_4 = k_5;
        }
        uint _S2288 = l_5 + r_10 * size_1;
        uint _S2289 = size_1 * size_1;
        uint _S2290;
        if(_S2289 >= 65536U)
        {
            uint _S2291 = _S2288 / (_S2289 / 65536U);
            _S2290 = _S2291;
        }
        else
        {
            uint _S2292 = 65536U / _S2289;
            _S2290 = _S2288 * _S2292;
        }
        ranks_0[i_28] = _S2290;
        uint i_29 = i_28 + 1U;
        i_28 = i_29;
    }
    bool _S2293 = (ranks_0[int(0)]) == 65535U;
    bool _S2294;
    if(_S2293)
    {
        _S2294 = (ranks_0[int(1)]) == 65535U;
    }
    else
    {
        _S2294 = false;
    }
    bool _S2295 = (ranks_0[int(2)]) == 65535U;
    bool _S2296;
    if(_S2295)
    {
        _S2296 = (ranks_0[int(3)]) == 65535U;
    }
    else
    {
        _S2296 = false;
    }
    if(_S2294)
    {
        _S2294 = (ranks_0[int(3)]) != 65535U;
    }
    else
    {
        _S2294 = false;
    }
    if(_S2294)
    {
        _S2294 = true;
    }
    else
    {
        if(_S2296)
        {
            _S2294 = (ranks_0[int(1)]) != 65535U;
        }
        else
        {
            _S2294 = false;
        }
    }
    uint _S2297 = ranks_0[int(0)];
    uint _S2298 = ranks_0[int(1)];
    uint _S2299 = ranks_0[int(3)];
    uint _S2300 = _slang_select(_S2294, _S2299,_S2298);
    return _S2297 | (_S2300 << 16U);
}

__device__ uint3  noiseBlock(uint sweep_0, uint colour_0, uint block_0, uint size_2)
{
    uint _S2301 = hash(sweep_0 * 7919U + 1U);
    uint _S2302 = size_2 / 16U;
    uint _S2303 = block_0 % _S2302;
    uint _S2304 = block_0 / _S2302;
    uint _S2305 = _S2304 % _S2302;
    uint _S2306 = block_0 / (_S2302 * _S2302);
    uint3  _S2307 = make_uint3 (_S2303, _S2305, _S2306);
    uint3  _S2308 = make_uint3 (colour_0 & 1U, (colour_0 >> 1U) & 1U, colour_0 >> 2U);
    return _S2307 * make_uint3 (16U) + _S2308 * make_uint3 (8U) + make_uint3 (_S2301 & 7U, (_S2301 >> 3U) & 7U, (_S2301 >> 6U) & 7U);
}

#undef Matrix
