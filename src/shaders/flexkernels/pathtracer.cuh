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
    float _S212 = node_0.phi * _S209 / (F32_max((_S195), (length_0(_S192) / 2.0f)));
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
    bool _S255 = (_S254.x) == 2U;
    if(_S255)
    {
        FKLight _S256 = (fcptLight((_S254.y)));
        float _S257 = sphereDensity(_S256.position, _S256.variance, start_3);
        return probability_1 * _S257;
    }
    uint _S258 = _S254.y;
    uint _S259 = (fcptTriangleOffset((_S258)));
    Matrix<float, 3, 3>  _S260 = (fcptWorldTriangle((_S258), (_S259 + _S254.z)));
    float _S261 = solidAngle(probability_1, cross_0(_S260.rows[int(1)] - _S260.rows[int(0)], _S260.rows[int(2)] - _S260.rows[int(0)]), light_point_0 - start_3);
    return _S261;
}

static __device__ float3  environment_0(float3  dir_3, uint depth_0, uint lobe_0)
{
    uint2  _S262 = (fcptEnvironmentMapSize());
    bool _S263 = all_0(_S262 > make_uint2 (1U));
    if(_S263)
    {
        float3  _S264 = (fcptEnvMapSample((dir_3), (depth_0), (lobe_0)));
        return _S264;
    }
    float3  _S265 = (fcptAmbient());
    return _S265;
}

static __device__ bool environmentMapped_0()
{
    uint2  _S266 = (fcptEnvironmentCdfSize());
    bool _S267 = !all_0(_S266 > make_uint2 (1U));
    if(_S267)
    {
        return false;
    }
    uint2  _S268 = (fcptEnvironmentMapSize());
    return all_0(_S268 > make_uint2 (1U));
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
    uint2  _S269 = (fcptEnvironmentCdfSize());
    uint2  _S270 = _S269 - make_uint2 (1U, 0U);
    float3  _S271 = skyFrame_0(dir_4);
    float2  _S272 = make_float2 ((F32_atan2((- _S271.z), (- _S271.x))) / 6.28318548202514648f + 0.5f, (F32_acos((clamp_0(_S271.y, -1.0f, 1.0f)))) / 3.14159274101257324f);
    float2  _S273 = make_float2 ((float)_S270.x, (float)_S270.y);
    float2  _S274 = _S272 * _S273;
    uint2  _S275 = make_uint2 ((uint)_S274.x, (uint)_S274.y);
    uint2  _S276 = min_0(_S275, _S270 - make_uint2 (1U));
    float4  _S277 = (fcptEnvironmentCdf((_S276)));
    float _S278 = _S277.y;
    uint _S279 = _S270.x;
    float4  _S280 = (fcptEnvironmentCdf((make_uint2 (_S279, _S276.y))));
    float _S281 = _S278 * _S280.y;
    return _S281 * float(_S279 * _S270.y) / (19.73921012878417969f * length_1(float2 {_S271.x, _S271.z}));
}

static __device__ float escapeWeight_0(float pdf_0, float3  dir_5)
{
    bool _S282 = pdf_0 <= 0.0f;
    bool _S283;
    if(_S282)
    {
        _S283 = true;
    }
    else
    {
        bool _S284 = environmentMapped_0();
        _S283 = !_S284;
    }
    if(_S283)
    {
        return 1.0f;
    }
    float _S285 = environmentPdf_0(dir_5);
    return pdf_0 / (pdf_0 + _S285);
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
    uint _S286 = hash(index_0);
    uint _S287 = hash(seed_3 ^ _S286);
    return _S287;
}

__device__ uint2  noiseOffset(uint k_0, uint size_0)
{
    return ((make_uint2 (k_0 * 3242174889U, k_0 * 2447445414U) >> make_uint2 (16U)) * make_uint2 (size_0)) >> make_uint2 (16U);
}

static __device__ uint noiseTexel_0(uint address_0, uint variable_0)
{
    uint _S288 = address_0 >> 22U;
    uint _S289 = _S288 / 32U;
    uint _S290 = (fkBlueNoiseSize());
    uint _S291 = variable_0 & 2147483647U;
    uint _S292 = stream(_S289, _S291);
    uint2  _S293 = make_uint2 (address_0 & 2047U, (address_0 >> 11U) & 2047U);
    uint2  _S294 = noiseOffset(_S291, _S290);
    uint2  _S295 = _S293 + _S294;
    uint2  _S296 = noiseOffset(4096U + _S289, _S290);
    uint2  _S297 = (_S295 + _S296 + make_uint2 (_S292, _S292 >> 16U)) & make_uint2 (_S290 - 1U);
    uint _S298 = (fkBlueNoise((_S297.x), (_S297.y), ((_S288 + ((_S289 * 2654435769U) >> 27U)) % 32U)));
    return _S298;
}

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

static __device__ float noiseValue_0(uint rank_0)
{
    return (float(rank_0 & 65535U) + 0.5f) / 6.5536e+04f;
}

__device__ __noinline__ float2  drawPair(uint address_1, uint variable_1)
{
    uint _S301 = noiseTexel_0(address_1, variable_1);
    bool _S302 = _S301 == 4294967295U;
    if(_S302)
    {
        uint _S303 = stream(address_1, variable_1);
        Random _S304 = pcg(_S303);
        Random _S305 = pcg(_S304.state);
        return make_float2 (_S304.value, _S305.value);
    }
    float _S306 = noiseValue_0(_S301);
    float _S307 = noiseValue_0(_S301 >> 16U);
    return make_float2 (_S306, _S307);
}

static __device__ SkySample SkySample_x24init_0(float3  dir_6, float3  radiance_0, float3  color_0, uint random_state_2)
{
    SkySample _S308;
    (&_S308)->dir = dir_6;
    (&_S308)->radiance = radiance_0;
    (&_S308)->color = color_0;
    (&_S308)->random_state = random_state_2;
    return _S308;
}

__device__ static const FixedArray<float, 243>  SPECTRAL_PRIMARIES_0 = { {
    0.028201999142766f, 9.99999997475242708e-07f, 0.97179698944091797f, 0.02820000052452087f, 0.0f, 0.97180002927780151f, 0.02819300070405006f, 0.0f, 0.97180700302124023f, 0.0281750001013279f, 0.0f, 0.9718250036239624f, 0.02813299931585789f, 0.0f, 0.97186702489852905f, 0.02804199978709221f, 0.0f, 0.9719579815864563f, 0.02786399982869625f, 0.0f, 0.97213602066040039f, 0.0275299996137619f, 0.0f, 0.9724699854850769f, 0.02692800015211105f, 0.0f, 0.97307199239730835f, 0.02592499926686287f, 0.0f, 0.97407501935958862f, 0.02444599941372871f, 0.0f, 0.97555398941040039f, 0.02258899994194508f, 0.0f, 0.97741097211837769f, 0.02068600058555603f, 0.0f, 0.97931402921676636f, 0.01939599961042404f, 0.0f, 0.98060399293899536f, 0.01972600072622299f, 0.0f, 0.9802740216255188f, 0.02305700071156025f, 0.0f, 0.97694301605224609f, 0.0282990001142025f, 0.00548999989405274f, 0.96621102094650269f, 0.02276800014078617f, 0.04560500010848045f, 0.93162697553634644f, 0.0118180001154542f, 0.11352799832820892f, 0.87465399503707886f, 0.00192399998195469f, 0.20037899911403656f, 0.79769700765609741f, 0.0f, 0.29692500829696655f, 0.70307499170303345f, 0.0f, 0.40064999461174011f, 0.5993499755859375f, 0.0f, 0.50742298364639282f, 0.49257698655128479f, 0.0f, 0.61289197206497192f, 0.38710799813270569f, 0.0f, 0.71311402320861816f, 0.28688600659370422f, 0.0f, 0.8042140007019043f, 0.1957859992980957f, 0.0f, 0.88220900297164917f, 0.11779099702835083f, 0.0f, 0.94313102960586548f, 0.05686900019645691f, 0.0f, 0.98336499929428101f, 0.01663500070571899f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99855601787567139f, 0.00144400005228817f, 0.0f, 0.97892600297927856f, 0.02107400074601173f, 0.03028500080108643f, 0.92923498153686523f, 0.04047999903559685f, 0.10447199642658234f, 0.84615302085876465f, 0.04937500134110451f, 0.21104000508785248f, 0.73897498846054077f, 0.04998499900102615f, 0.33820000290870667f, 0.61719298362731934f, 0.04460699856281281f, 0.47420701384544373f, 0.49019300937652588f, 0.03559999912977219f, 0.60847699642181396f, 0.3664110004901886f, 0.02511199936270714f, 0.73185497522354126f, 0.25317299365997314f, 0.01497200038284063f, 0.83687901496887207f, 0.15642799437046051f, 0.00669299997389317f, 0.91802400350570679f, 0.08053100109100342f, 0.00144499994348735f, 0.97194302082061768f, 0.02805699966847897f, 0.0f, 0.99879997968673706f, 0.00120000005699694f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999701976776123f, 9.99999997475242708e-07f, 1.99999999495048542e-06f, 0.99999499320983887f, 1.99999999495048542e-06f, 3.00000010611256585e-06f, 0.99999302625656128f, 1.99999999495048542e-06f, 4.99999987368937582e-06f, 0.99998897314071655f, 3.99999998990097083e-06f, 7.00000009601353668e-06f, 0.9999840259552002f, 6.00000021222513169e-06f, 0.00000999999974738f, 0.99997901916503906f, 0.0000079999999798f, 0.00001299999985349f, 0.99997401237487793f, 0.00000999999974738f, 0.0000159999999596f, 0.99997299909591675f, 0.00001200000042445f, 0.00001499999962107f, 0.99996697902679443f, 0.00001499999962107f, 0.00001800000063668f, 0.9999690055847168f, 0.00001499999962107f, 0.0000159999999596f, 0.9999619722366333f, 0.00001700000029814f, 0.00002099999983329f
} };
__device__ float upsample(float3  rgb_0, float wavelength_0)
{
    float _S309 = clamp_0((wavelength_0 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S310 = (U32_min((uint(_S309)), (79U)));
    uint _S311 = 3U * _S310;
    float3  _S312 = make_float3 (SPECTRAL_PRIMARIES_0[_S311], SPECTRAL_PRIMARIES_0[_S311 + 1U], SPECTRAL_PRIMARIES_0[_S311 + 2U]);
    float3  _S313 = make_float3 (SPECTRAL_PRIMARIES_0[_S311 + 3U], SPECTRAL_PRIMARIES_0[_S311 + 4U], SPECTRAL_PRIMARIES_0[_S311 + 5U]);
    return dot_0(rgb_0, _S312 + (_S313 - _S312) * make_float3 (_S309 - float(_S310)));
}

__device__ BSDFMaterial atWavelength(BSDFMaterial material_0, float wavelength_1)
{
    BSDFMaterial at_0 = material_0;
    float _S314 = upsample(material_0.albedo, wavelength_1);
    float3  _S315 = make_float3 (_S314);
    (&at_0)->albedo = _S315;
    float _S316 = upsample(material_0.emissive, wavelength_1);
    float3  _S317 = make_float3 (_S316);
    (&at_0)->emissive = _S317;
    float _S318 = upsample(material_0.absorption, wavelength_1);
    float3  _S319 = make_float3 (_S318);
    (&at_0)->absorption = _S319;
    float _S320 = upsample(material_0.specular_tint, wavelength_1);
    float3  _S321 = make_float3 (_S320);
    (&at_0)->specular_tint = _S321;
    float _S322 = upsample(material_0.translucent, wavelength_1);
    float3  _S323 = make_float3 (_S322);
    (&at_0)->translucent = _S323;
    float _S324 = upsample(material_0.sheen, wavelength_1);
    float3  _S325 = make_float3 (_S324);
    (&at_0)->sheen = _S325;
    float _S326 = upsample(material_0.coat_tint, wavelength_1);
    float3  _S327 = make_float3 (_S326);
    (&at_0)->coat_tint = _S327;
    return at_0;
}

__device__ BSDFMaterial pathMaterial(BSDFMaterial material_1, float wavelength_2)
{
    BSDFMaterial _S328;
    if(wavelength_2 > 0.0f)
    {
        BSDFMaterial _S329 = atWavelength(material_1, wavelength_2);
        _S328 = _S329;
    }
    else
    {
        _S328 = material_1;
    }
    return _S328;
}

static __device__ float3  negate_0(float3  x_12)
{
    return - x_12;
}

static __device__ float sign_0(float e_0)
{
    bool _S330 = e_0 < 0.0f;
    float _S331 = _slang_select(_S330, -1.0f,0.0f);
    bool _S332 = e_0 > 0.0f;
    float _S333 = _slang_select(_S332, 1.0f,_S331);
    return _S333;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S334;
    (&_S334)->tangent = tangent_0;
    (&_S334)->alphas = alphas_0;
    return _S334;
}

__device__ float3  tangentToWorld(float3  v_0, float3  n_1)
{
    float3  a_1 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S335 = (F32_abs((dot_0(n_1, a_1)))) > 0.9999847412109375f;
    float3  a_2;
    if(_S335)
    {
        float3  _S336 = make_float3 (1.0f, 0.0f, 0.0f);
        a_2 = _S336;
    }
    else
    {
        a_2 = a_1;
    }
    float3  _S337 = cross_0(n_1, a_2);
    float3  _S338 = ((((_S337)) * make_float3(rnorm3df(((_S337)).x, ((_S337)).y, ((_S337)).z))));
    float3  _S339 = cross_0(n_1, _S338);
    return make_float3 (v_0.x) * _S338 + make_float3 (v_0.y) * n_1 + make_float3 (v_0.z) * _S339;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_2, float3  n_i_0)
{
    float3  _S340;
    float _S341 = material_2.roughness;
    float _S342 = _S341 * _S341;
    bool _S343 = (material_2.anisotropy) == 0.0f;
    bool _S344;
    if(_S343)
    {
        _S344 = true;
    }
    else
    {
        _S344 = !(_S342 > 0.0f);
    }
    if(_S344)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    for(;;)
    {
        float3  _S345 = material_2.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_2.tangent));
        bool _S346 = (dot_0(_S345, _S345)) > 0.0f;
        if(_S346)
        {
            float3  _S347 = ((((_S345)) * make_float3(rnorm3df(((_S345)).x, ((_S345)).y, ((_S345)).z))));
            _S340 = _S347;
            break;
        }
        float3  _S348 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
        float3  _S349 = ((((_S348)) * make_float3(rnorm3df(((_S348)).x, ((_S348)).y, ((_S348)).z))));
        _S340 = _S349;
        break;
    }
    float _S350 = 6.28318548202514648f * material_2.anisotropic_rotation;
    float _S351 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_2.anisotropy))))));
    float _S352 = 1.0f / _S351;
    bool _S353 = (material_2.anisotropy) < 0.0f;
    float _S354 = _slang_select(_S353, _S352,_S351);
    return AnisotropicFrame_x24init_0(_S340 * make_float3 ((F32_cos((_S350)))) + cross_0(n_i_0, _S340) * make_float3 ((F32_sin((_S350)))), make_float2 (_S342 / _S354, _S342 * _S354));
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S355;
    (&_S355)->on = on_0;
    (&_S355)->albedo = albedo_0;
    return _S355;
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
    SheenProfile _S356 = SheenProfile_x24init_0(false, 0.0f);
    float _S357 = rgb_to_greyscale(material_3.sheen);
    bool _S358 = _S357 > 0.0f;
    SheenProfile profile_0;
    if(_S358)
    {
        float _S359 = clamp_0((F32_sqrt(((F32_max((dot_0(n_i_1, v_1)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S360 = (U32_min((uint(_S359)), (22U)));
        float _S361 = (F32_sqrt((0.05000000074505806f)));
        float _S362 = (F32_sqrt((0.00999999977648258f)));
        bool _S363 = (material_3.velvet) > 0.0f;
        float _S364 = _slang_select(_S363, _S362,_S361);
        float _S365 = (clamp_0((F32_sqrt(((F32_max((material_3.sheen_roughness), (0.0f)))))), _S364, 1.0f) - _S364) / (1.0f - _S364) * 23.0f;
        uint _S366 = (U32_min((uint(_S365)), (22U)));
        uint _S367 = _S360 * 24U + _S366;
        float _S368 = _S359 - float(_S360);
        float _S369 = _S365 - float(_S366);
        if(_S363)
        {
            uint _S370 = _S367 + 24U;
            float _S371 = VELVET_ALBEDO_0[_S367] + (VELVET_ALBEDO_0[_S370] - VELVET_ALBEDO_0[_S367]) * _S368;
            uint _S372 = _S367 + 1U;
            float _S373 = VELVET_ALBEDO_0[_S372] + (VELVET_ALBEDO_0[_S370 + 1U] - VELVET_ALBEDO_0[_S372]) * _S368;
            SheenProfile _S374 = SheenProfile_x24init_0(true, _S371 + (_S373 - _S371) * _S369);
            profile_0 = _S374;
        }
        else
        {
            uint _S375 = _S367 + 24U;
            float _S376 = SHEEN_ALBEDO_0[_S367] + (SHEEN_ALBEDO_0[_S375] - SHEEN_ALBEDO_0[_S367]) * _S368;
            uint _S377 = _S367 + 1U;
            float _S378 = SHEEN_ALBEDO_0[_S377] + (SHEEN_ALBEDO_0[_S375 + 1U] - SHEEN_ALBEDO_0[_S377]) * _S368;
            SheenProfile _S379 = SheenProfile_x24init_0(true, (F32_exp((_S376 + (_S378 - _S376) * _S369))));
            profile_0 = _S379;
        }
    }
    else
    {
        profile_0 = _S356;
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
    CoatFrame _S380;
    (&_S380)->normal = normal_3;
    (&_S380)->alpha = alpha_0;
    (&_S380)->ior = ior_0;
    return _S380;
}

__device__ __forceinline__ CoatFrame coatFrame(BSDFMaterial material_4, float3  n_2)
{
    CoatFrame _S381 = CoatFrame_x24init_0(make_float3 (0.0f), 0.0f, 0.0f);
    bool _S382 = (material_4.coat) > 0.0f;
    CoatFrame frame_0;
    if(_S382)
    {
        float3  _S383 = material_4.coat_normal;
        bool _S384 = (dot_0(_S383, _S383)) > 0.0f;
        float3  n_c_0;
        if(_S384)
        {
            float3  _S385 = material_4.coat_normal;
            float3  _S386 = ((((_S385)) * make_float3(rnorm3df(((_S385)).x, ((_S385)).y, ((_S385)).z))));
            n_c_0 = _S386;
        }
        else
        {
            n_c_0 = n_2;
        }
        float _S387 = sign_0(dot_0(n_c_0, n_2));
        float _S388 = material_4.coat_roughness;
        CoatFrame _S389 = CoatFrame_x24init_0(n_c_0 * make_float3 (_S387), _S388 * _S388, (F32_max((material_4.coat_ior), (1.00999999046325684f))));
        frame_0 = _S389;
    }
    else
    {
        frame_0 = _S381;
    }
    return frame_0;
}

__device__ __forceinline__ float3  coatSeries(CoatFrame coat_frame_0, BSDFMaterial material_5)
{
    float3  _S390 = make_float3 (0.0f);
    bool _S391 = (coat_frame_0.ior) > 0.0f;
    float3  series_0;
    if(_S391)
    {
        float _S392 = coat_frame_0.ior * coat_frame_0.ior;
        float _S393 = _S392 * _S392;
        float _S394 = coat_frame_0.ior - 1.0f;
        float _S395 = coat_frame_0.ior + 1.0f;
        float _S396 = _S392 - 1.0f;
        float _S397 = _S392 + 1.0f;
        float _S398 = _S393 - 1.0f;
        float _S399 = _S397 * _S398;
        float _S400 = 0.5f + _S394 * (3.0f * coat_frame_0.ior + 1.0f) / (6.0f * _S395 * _S395) + _S392 * _S396 * _S396 / (_S397 * _S397 * _S397) * (F32_log((_S394 / _S395))) - 2.0f * _S392 * coat_frame_0.ior * (_S392 + 2.0f * coat_frame_0.ior - 1.0f) / _S399 + 8.0f * _S393 * (_S393 + 1.0f) / (_S399 * _S398) * (F32_log((coat_frame_0.ior)));
        float _S401 = 1.0f - (1.0f - _S400) / _S392;
        float3  _S402 = material_5.coat_tint;
        float3  _S403 = _S402 * _S402 * make_float3 (1.0f - _S401) / (make_float3 (1.0f) - material_5.albedo * make_float3 (_S401));
        series_0 = _S403;
    }
    else
    {
        series_0 = _S390;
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

static __device__ float3  min_1(float3  x_13, float3  y_4)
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
        *_slang_vector_get_element_ptr(&result_5, i_5) = (F32_min((_slang_vector_get_element(x_13, i_5)), (_slang_vector_get_element(y_4, i_5))));
        i_5 = i_5 + int(1);
    }
    return result_5;
}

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

static __device__ float3  refract_0(float3  i_6, float3  n_3, float eta_0)
{
    float _S420 = dot_0(n_3, i_6);
    float _S421 = 1.0f - eta_0 * eta_0 * (1.0f - _S420 * _S420);
    if(_S421 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_6 - make_float3 (eta_0 * _S420 + (F32_sqrt((_S421)))) * n_3;
}

static __device__ float3  reflect_0(float3  i_7, float3  n_4)
{
    return i_7 - make_float3 (2.0f * dot_0(n_4, i_7)) * n_4;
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

static __device__ float3  mix_0(float3  e1_0, float3  e2_0, float e3_0)
{
    return e1_0 * make_float3 (1.0f - e3_0) + e2_0 * make_float3 (e3_0);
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

static __device__ bool any_1(bool3  x_14)
{
    bool result_6 = false;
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
        if(result_6)
        {
            result_6 = true;
        }
        else
        {
            result_6 = (bool((_slang_vector_get_element(x_14, i_8))));
        }
        i_8 = i_8 + int(1);
    }
    return result_6;
}

__device__ float translucentShare(BSDFMaterial material_6)
{
    float _S444 = rgb_to_greyscale(material_6.translucent);
    float _S445 = rgb_to_greyscale(material_6.albedo);
    float _S446 = _S444 / (_S445 + _S444);
    bool _S447 = _S444 > 0.0f;
    float _S448 = _slang_select(_S447, _S446,0.0f);
    return _S448;
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_2, float3  v_3, float3  n_i_3, float3  h_0, float3  coat_h_1, float3  ggx_n_0, float3  coat_n_0, AnisotropicFrame frame_2, SheenProfile sheen_profile_0, CoatFrame coat_frame_2, float3  coat_series_0, BSDFMaterial material_7, float eta_i_2, float eta_o_1)
{
    float _S449 = (F32_min(((F32_sqrt((material_7.specular_level))) * (F32_abs((eta_i_2 - eta_o_1))) / (eta_i_2 + eta_o_1)), (0.9999847412109375f)));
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
        float3  _S455 = make_float3 (1.0f) - material_7.sheen * make_float3 (_S454);
        float _S456 = rgb_to_greyscale(material_7.sheen);
        float _S457 = _S456 * _S454;
        float3  _S458 = material_7.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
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
    float _S459 = (F32_abs((material_7.toon.x)));
    bool _S460 = _S459 > 0.0f;
    float toon_component_0;
    float3  toon_1;
    if(_S460)
    {
        float _S461 = (F32_min((_S459), (1.0f)));
        float3  scale_2 = scale_1 * make_float3 (1.0f - _S461);
        float _S462 = rgb_to_greyscale(material_7.albedo);
        float _S463 = _S461 * _S462;
        float3  _S464 = make_float3 (_S461) * material_7.albedo;
        toon_component_0 = _S463;
        toon_1 = _S464;
        scale_1 = scale_2;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S453;
    }
    bool _S465 = (material_7.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S465)
    {
        float _S466 = frame_2.alphas.x;
        float _S467 = (F32_sqrt(((F32_min((_S466), (frame_2.alphas.y))))));
        bool _S468 = _S466 > 0.0f;
        float _S469 = _slang_select(_S468, _S467,material_7.roughness);
        float _S470 = _S469 * _S469;
        float _S471 = (F32_pow((_S470), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S470) / (1.0f + 1.28094995021820068f * _S470);
        bool _S472 = _S470 > 0.0f;
        float _S473 = _slang_select(_S472, _S471,0.0f);
        float _S474 = clamp_0(dot_0(n_i_3, v_3), 0.0f, 1.0f);
        float _S475 = _S470 * _S469;
        float _S476 = (F32_min((1.00064504146575928f - _S469 * (0.00375499995425344f + _S474 * (-0.04133399948477745f + _S474 * (-0.90938502550125122f + _S474 * 0.35275399684906006f))) - _S470 * (0.27602800726890564f + _S474 * (1.27023398876190186f + _S474 * 0.04740000143647194f)) - _S475 * (0.31452900171279907f - _S474 * 0.34830701351165771f) + _S475 * _S469 * 0.27229699492454529f), (1.0f)));
        float3  _S477 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - material_7.albedo * make_float3 (_S473)), make_float3 (1.0f / (F32_max((_S476), (0.0000152587890625f)))));
        rebounce_0 = _S477;
    }
    else
    {
        rebounce_0 = _S452;
    }
    float _S478 = dot_0(h_0, v_3);
    float _S479 = (F32_abs((_S478)));
    bool _S480 = eta_i_2 > eta_o_1;
    float _S481 = _slang_select(_S480, _S451,1.0f);
    float _S482 = _slang_select(_S480, 1.0f,_S451);
    float _S483 = fresnel(_S479, _S481, _S482);
    float _S484 = eta_i_2 * eta_i_2;
    float _S485 = eta_o_1 * eta_o_1;
    bool _S486 = (_S484 * (1.0f - _S478 * _S478)) >= _S485;
    float3  _S487 = material_7.specular_tint * make_float3 (_S450);
    float3  _S488 = make_float3 (1.0f) - _S487;
    float _S489 = 1.0f - _S450;
    float3  _S490 = _S487 + _S488 * make_float3 (_S483 - _S450) / make_float3 (_S489);
    float3  _S491 = _slang_select(_S486, _S452,_S490);
    bool _S492 = (material_7.transmission) > 0.0f;
    bool _S493;
    if(_S492)
    {
        _S493 = !_S486;
    }
    else
    {
        _S493 = false;
    }
    float3  refracted_4;
    if(_S493)
    {
        float _S494 = eta_i_2 / eta_o_1;
        float3  _S495 = refract_0(in_dir_2, h_0, _S494);
        float3  _S496 = ((((_S495)) * make_float3(rnorm3df(((_S495)).x, ((_S495)).y, ((_S495)).z))));
        refracted_4 = _S496;
    }
    else
    {
        refracted_4 = _S453;
    }
    float _S497 = 1.0f - material_7.metallic;
    float _S498 = (1.0f - material_7.transmission) * _S497;
    bool _S499 = _S498 > 0.0f;
    float G1_l_2;
    if(_S499)
    {
        float _S500 = material_7.roughness;
        float _S501 = maskingG1(reflect_0(in_dir_2, h_0), n_i_3, 1.0f, _S500 * _S500, frame_2);
        G1_l_2 = _S501;
    }
    else
    {
        G1_l_2 = 0.0f;
    }
    HalfTerms_0 _S502 = HalfTerms_x24init_0(_S478, refracted_4, _S491, G1_l_2);
    CoatLayer_0 _S503 = CoatLayer_x24init_0(_S453, _S452, _S452);
    bool _S504 = (dot_0(coat_h_1, coat_h_1)) > 0.0f;
    CoatLayer_0 layer_0;
    if(_S504)
    {
        float _S505 = coatFresnel(in_dir_2, v_3, coat_h_1, coat_frame_2, eta_i_2, _S480);
        float _S506 = material_7.coat * _S505;
        float3  _S507 = material_7.coat_tint;
        float3  _S508 = _S507 * _S507;
        float3  _S509 = _slang_select(_S480, _S508,_S452);
        float3  _S510 = make_float3 (_S506) * _S509;
        float _S511 = 1.0f - _S505;
        bool _S512 = !_S480;
        float3  _S513 = _slang_select(_S512, coat_series_0,_S452);
        float3  _S514 = mix_0(_S452, make_float3 (_S511) * _S513, material_7.coat);
        float3  _S515 = mix_0(_S452, make_float3 (_S511) * material_7.coat_tint, material_7.coat);
        CoatLayer_0 _S516 = CoatLayer_x24init_0(_S510, _S514, _S515);
        layer_0 = _S516;
    }
    else
    {
        layer_0 = _S503;
    }
    float3  _S517 = scale_1 * layer_0.coat_0;
    float _S518 = rgb_to_greyscale(_S517);
    float3  _S519 = material_7.albedo * rebounce_0;
    float3  _S520 = mix_0(_S502.F_dielectric_0, _S519, material_7.metallic);
    CoatLayer_0 _S521 = layer_0;
    float3  F_1 = _S520 * scale_1 * layer_0.up_0;
    float _S522 = rgb_to_greyscale(F_1);
    float3  _S523 = make_float3 (_S498) * (make_float3 (1.0f) - _S502.F_dielectric_0 * make_float3 (_S502.G1_l_0)) * scale_1;
    float3  _S524 = _S523 * _S521.up_0;
    float _S525 = material_7.transmission * _S497;
    float3  _S526 = make_float3 (_S525) * (make_float3 (1.0f) - _S502.F_dielectric_0) * scale_1;
    CoatLayer_0 _S527 = layer_0;
    float3  _S528 = _S526 * layer_0.through_0;
    float _S529 = (F32_max((_S522), (0.0f)));
    float _S530 = rgb_to_greyscale(_S524);
    float _S531 = (F32_max((_S530), (0.0f)));
    float _S532 = rgb_to_greyscale(_S528);
    float _S533 = length_0(_S502.refracted_1);
    float _S534 = sign_0(_S533);
    float _S535 = (F32_max((_S532 * _S534), (0.0f)));
    float _S536 = _S529 + _S531 + _S535 + toon_component_0 + _S518;
    float _S537 = (F32_min((sheen_component_0), (1.0f)));
    bool _S538 = sheen_component_0 > 0.0f;
    if(_S538)
    {
        _S493 = !(_S536 > 0.0f);
    }
    else
    {
        _S493 = false;
    }
    float _S539 = _slang_select(_S493, 1.0f,_S537);
    float _S540 = (1.0f - _S539) / (F32_max((_S536), (0.0000152587890625f)));
    float _S541 = _S531 * _S540;
    float _S542 = _S529 * _S540;
    float _S543 = _S535 * _S540;
    Weights _S544 = Weights_x24init_0(_S502.v_dot_h_0, _S502.refracted_1, F_1, 1.0f, _S524, _S528, _S541, _S542, _S543, _S539, toon_component_0 * _S540, sheen_1, toon_1, _S517, _S518 * _S540, 0.0f);
    bool _S545 = any_1(ggx_n_0 != h_0);
    Weights leaving_0;
    if(_S545)
    {
        float _S546 = dot_0(ggx_n_0, v_3);
        float _S547 = (F32_abs((_S546)));
        float _S548 = _slang_select(_S480, _S451,1.0f);
        float _S549 = _slang_select(_S480, 1.0f,_S451);
        float _S550 = fresnel(_S547, _S548, _S549);
        bool _S551 = (_S484 * (1.0f - _S546 * _S546)) >= _S485;
        float3  _S552 = _S487 + _S488 * make_float3 (_S550 - _S450) / make_float3 (_S489);
        float3  _S553 = _slang_select(_S551, _S452,_S552);
        if(_S492)
        {
            _S493 = !_S551;
        }
        else
        {
            _S493 = false;
        }
        if(_S493)
        {
            float _S554 = eta_i_2 / eta_o_1;
            float3  _S555 = refract_0(in_dir_2, ggx_n_0, _S554);
            float3  _S556 = ((((_S555)) * make_float3(rnorm3df(((_S555)).x, ((_S555)).y, ((_S555)).z))));
            refracted_4 = _S556;
        }
        else
        {
            refracted_4 = _S453;
        }
        if(_S499)
        {
            float _S557 = material_7.roughness;
            float _S558 = maskingG1(reflect_0(in_dir_2, ggx_n_0), n_i_3, 1.0f, _S557 * _S557, frame_2);
            G1_l_2 = _S558;
        }
        else
        {
            G1_l_2 = 0.0f;
        }
        HalfTerms_0 _S559 = HalfTerms_x24init_0(_S546, refracted_4, _S553, G1_l_2);
        float _S560 = rgb_to_greyscale(_S517);
        float3  _S561 = mix_0(_S559.F_dielectric_0, _S519, material_7.metallic);
        float3  F_2 = _S561 * scale_1 * _S521.up_0;
        float _S562 = rgb_to_greyscale(F_2);
        float3  _S563 = make_float3 (_S498) * (make_float3 (1.0f) - _S559.F_dielectric_0 * make_float3 (_S559.G1_l_0)) * scale_1 * _S521.up_0;
        float3  _S564 = make_float3 (_S525) * (make_float3 (1.0f) - _S559.F_dielectric_0) * scale_1 * _S527.through_0;
        float _S565 = (F32_max((_S562), (0.0f)));
        float _S566 = rgb_to_greyscale(_S563);
        float _S567 = (F32_max((_S566), (0.0f)));
        float _S568 = rgb_to_greyscale(_S564);
        float _S569 = sign_0(length_0(_S559.refracted_1));
        float _S570 = (F32_max((_S568 * _S569), (0.0f)));
        float _S571 = _S565 + _S567 + _S570 + toon_component_0 + _S560;
        if(_S538)
        {
            _S493 = !(_S571 > 0.0f);
        }
        else
        {
            _S493 = false;
        }
        float _S572 = _slang_select(_S493, 1.0f,_S537);
        float _S573 = (1.0f - _S572) / (F32_max((_S571), (0.0000152587890625f)));
        float _S574 = _S567 * _S573;
        float _S575 = _S565 * _S573;
        float _S576 = _S570 * _S573;
        Weights _S577 = Weights_x24init_0(_S559.v_dot_h_0, _S559.refracted_1, F_2, 1.0f, _S563, _S564, _S574, _S575, _S576, _S572, toon_component_0 * _S573, sheen_1, toon_1, _S517, _S560 * _S573, 0.0f);
        leaving_0 = _S577;
    }
    else
    {
        leaving_0 = _S544;
    }
    bool _S578 = any_1(coat_n_0 != coat_h_1);
    if(_S578)
    {
        _S493 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
    }
    else
    {
        _S493 = false;
    }
    Weights coated_0;
    if(_S493)
    {
        bool _S579 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
        if(_S579)
        {
            float _S580 = coatFresnel(in_dir_2, v_3, coat_n_0, coat_frame_2, eta_i_2, _S480);
            float _S581 = material_7.coat * _S580;
            float3  _S582 = material_7.coat_tint;
            float3  _S583 = _S582 * _S582;
            float3  _S584 = _slang_select(_S480, _S583,_S452);
            float3  _S585 = make_float3 (_S581) * _S584;
            float _S586 = 1.0f - _S580;
            bool _S587 = !_S480;
            float3  _S588 = _slang_select(_S587, coat_series_0,_S452);
            float3  _S589 = mix_0(_S452, make_float3 (_S586) * _S588, material_7.coat);
            float3  _S590 = mix_0(_S452, make_float3 (_S586) * material_7.coat_tint, material_7.coat);
            CoatLayer_0 _S591 = CoatLayer_x24init_0(_S585, _S589, _S590);
            layer_0 = _S591;
        }
        else
        {
            layer_0 = _S503;
        }
        float3  _S592 = scale_1 * layer_0.coat_0;
        float _S593 = rgb_to_greyscale(_S592);
        float3  _S594 = mix_0(_S502.F_dielectric_0, _S519, material_7.metallic);
        CoatLayer_0 _S595 = layer_0;
        float3  F_3 = _S594 * scale_1 * layer_0.up_0;
        float _S596 = rgb_to_greyscale(F_3);
        float3  _S597 = _S523 * _S595.up_0;
        float3  _S598 = _S526 * layer_0.through_0;
        float _S599 = (F32_max((_S596), (0.0f)));
        float _S600 = rgb_to_greyscale(_S597);
        float _S601 = (F32_max((_S600), (0.0f)));
        float _S602 = rgb_to_greyscale(_S598);
        float _S603 = sign_0(_S533);
        float _S604 = (F32_max((_S602 * _S603), (0.0f)));
        float _S605 = _S599 + _S601 + _S604 + toon_component_0 + _S593;
        if(_S538)
        {
            _S493 = !(_S605 > 0.0f);
        }
        else
        {
            _S493 = false;
        }
        float _S606 = _slang_select(_S493, 1.0f,_S537);
        float _S607 = (1.0f - _S606) / (F32_max((_S605), (0.0000152587890625f)));
        float _S608 = _S601 * _S607;
        float _S609 = _S599 * _S607;
        float _S610 = _S604 * _S607;
        Weights _S611 = Weights_x24init_0(_S502.v_dot_h_0, _S502.refracted_1, F_3, 1.0f, _S597, _S598, _S608, _S609, _S610, _S606, toon_component_0 * _S607, sheen_1, toon_1, _S592, _S593 * _S607, 0.0f);
        coated_0 = _S611;
    }
    else
    {
        coated_0 = _S544;
    }
    float _S612 = translucentShare(material_7);
    return Weights_x24init_0(leaving_0.v_dot_h, leaving_0.refracted, leaving_0.F, leaving_0.reflect_weight, _S544.diffuse_weight, leaving_0.refract_weight, _S544.p_diffuse, leaving_0.p_reflect, leaving_0.p_refract, _S544.p_sheen_velvet, _S544.p_toon, sheen_1, toon_1, coated_0.coat, coated_0.p_coat, _S612);
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_8, Weights w_2)
{
    float _S613 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S614 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S615 = 1.0f - w_2.translucent_share;
    bool _S616 = n_i_dot_l_0 < 0.0f;
    float _S617 = _slang_select(_S616, w_2.translucent_share,_S615);
    float _S618 = _S614 * _S617;
    bool _S619 = (w_2.translucent_share) > 0.0f;
    float _S620 = _slang_select(_S619, _S618,_S613);
    bool _S621 = n_i_dot_v_0 > 0.0f;
    float _S622 = _slang_select(_S621, _S620,0.0f);
    return _S622;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_1, float3  n_i_4, BSDFMaterial material_9, Weights w_3)
{
    bool _S623 = (dot_0(n_i_4, l_1)) < 0.0f;
    float3  _S624 = _slang_select(_S623, material_9.translucent,material_9.albedo);
    float _S625 = 1.0f - w_3.translucent_share;
    float _S626 = _slang_select(_S623, w_3.translucent_share,_S625);
    float3  _S627 = _S624 / make_float3 (_S626);
    bool _S628 = (w_3.translucent_share) > 0.0f;
    float3  _S629 = _slang_select(_S628, _S627,material_9.albedo);
    return w_3.diffuse_weight * _S629 / make_float3 (w_3.p_diffuse);
}

__device__ float anisotropicD(float3  h_1, float2  alphas_2)
{
    float _S630 = alphas_2.x;
    float _S631 = h_1.x / _S630;
    float _S632 = alphas_2.y;
    float _S633 = h_1.y / _S632;
    float _S634 = h_1.z;
    float _S635 = _S631 * _S631 + _S633 * _S633 + _S634 * _S634;
    return 1.0f / (F32_max((3.14159274101257324f * _S630 * _S632 * _S635 * _S635), (1.17549435082228751e-38f)));
}

__device__ float trowbridgeReitz(float alpha_3, float n_dot_h_0)
{
    float _S636 = alpha_3 * alpha_3;
    float _S637 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S636 * n_dot_h_0 * n_dot_h_0;
    return _S636 / (F32_max((3.14159274101257324f * _S637 * _S637), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_4, float3  h_2, float3  n_i_5, float n_i_dot_v_1, float alpha_4, AnisotropicFrame frame_3, float v_dot_h_3)
{
    float _S638 = dot_0(n_i_5, h_2);
    bool _S639 = (frame_3.alphas.x) > 0.0f;
    bool _S640;
    if(_S639)
    {
        float3  _S641 = anisotropicLocal(v_4, frame_3.tangent, n_i_5);
        float _S642 = anisotropicG1(_S641, frame_3.alphas);
        float3  _S643 = anisotropicLocal(h_2, frame_3.tangent, n_i_5);
        float _S644 = anisotropicD(_S643, frame_3.alphas);
        float _S645 = _S642 * _S644;
        float _S646 = _S645 * v_dot_h_3 / n_i_dot_v_1;
        bool _S647 = v_dot_h_3 > 0.0f;
        if(_S647)
        {
            _S640 = _S638 > 0.0f;
        }
        else
        {
            _S640 = false;
        }
        if(_S640)
        {
            _S640 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S640 = false;
        }
        float _S648 = _slang_select(_S640, _S646,0.0f);
        return _S648;
    }
    float _S649 = smithG1(alpha_4, n_i_dot_v_1);
    float _S650 = _S649 * v_dot_h_3;
    float _S651 = trowbridgeReitz(alpha_4, _S638);
    float _S652 = _S650 * _S651 / n_i_dot_v_1;
    bool _S653 = alpha_4 > 0.0f;
    if(_S653)
    {
        _S640 = v_dot_h_3 > 0.0f;
    }
    else
    {
        _S640 = false;
    }
    if(_S640)
    {
        _S640 = _S638 > 0.0f;
    }
    else
    {
        _S640 = false;
    }
    if(_S640)
    {
        _S640 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S640 = false;
    }
    float _S654 = _slang_select(_S640, _S652,0.0f);
    return _S654;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_0, Weights w_4, float eta_i_3, float eta_o_2)
{
    float _S655 = eta_i_3 * w_4.v_dot_h + eta_o_2 * l_dot_h_0;
    float _S656 = w_4.p_refract * pdf_h_0 * eta_o_2 * eta_o_2 * (F32_abs((l_dot_h_0))) / (_S655 * _S655);
    bool _S657 = eta_i_3 != eta_o_2;
    bool _S658;
    if(_S657)
    {
        _S658 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S658 = false;
    }
    float _S659 = _slang_select(_S658, _S656,0.0f);
    return _S659;
}

static __device__ float3  sqrt_0(float3  x_15)
{
    float3  result_7;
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
        *_slang_vector_get_element_ptr(&result_7, i_9) = (F32_sqrt((_slang_vector_get_element(x_15, i_9))));
        i_9 = i_9 + int(1);
    }
    return result_7;
}

__device__ __forceinline__ float3  refractBSDF(float G1_l_3, BSDFMaterial material_10, Weights w_5)
{
    bool _S660 = (material_10.ior) == 1.0f;
    float _S661 = _slang_select(_S660, 1.0f,G1_l_3);
    return w_5.refract_weight * make_float3 (_S661) * sqrt_0(material_10.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_1, Weights w_6)
{
    float _S662 = w_6.p_reflect * pdf_h_1 / (4.0f * w_6.v_dot_h);
    bool _S663 = pdf_h_1 > 0.0f;
    float _S664 = _slang_select(_S663, _S662,0.0f);
    return _S664;
}

__device__ __forceinline__ float3  reflectBSDF(float G1_l_4, Weights w_7)
{
    return make_float3 (w_7.reflect_weight * G1_l_4) * w_7.F / make_float3 (w_7.p_reflect);
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_8)
{
    float _S665 = w_8.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S666 = n_i_dot_l_1 > 0.0f;
    bool _S667;
    if(_S666)
    {
        _S667 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S667 = false;
    }
    float _S668 = _slang_select(_S667, _S665,0.0f);
    return _S668;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_5, float3  h_3, float3  n_i_6, BSDFMaterial material_11, Weights w_9)
{
    float _S669 = dot_0(n_i_6, h_3);
    float _S670 = (F32_max((dot_0(n_i_6, l_2)), (0.0f)));
    float _S671 = (F32_max((dot_0(n_i_6, v_5)), (0.0f)));
    bool _S672 = (material_11.velvet) > 0.0f;
    float f_1;
    if(_S672)
    {
        float _S673 = (F32_max((material_11.sheen_roughness), (0.00999999977648258f)));
        float _S674 = _S673 * _S673;
        float _S675 = (F32_max((1.0f - _S669 * _S669), (0.0000152587890625f)));
        float _S676 = (F32_exp((- _S669 * _S669 / (_S675 * _S674)))) / (3.14159274101257324f * _S674 * _S675 * _S675) * (F32_min((1.0f), (2.0f * _S669 * (F32_min((_S670), (_S671))) / (F32_max(((F32_abs((dot_0(h_3, v_5))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S670 * _S671), (0.0000152587890625f)));
        f_1 = _S676;
    }
    else
    {
        float _S677 = 1.0f / (F32_max((material_11.sheen_roughness), (0.05000000074505806f)));
        float _S678 = (2.0f + _S677) * (F32_pow(((F32_max((1.0f - _S669 * _S669), (0.0f)))), (0.5f * _S677))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S670 + _S671 - _S670 * _S671)), (0.0000152587890625f)));
        f_1 = _S678;
    }
    return w_9.sheen * make_float3 (f_1 * _S670 * 2.0f * 3.14159274101257324f / w_9.p_sheen_velvet);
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
    float _S679 = (F32_max((1.0f - (t_5 - a_3) / (F32_max((s_0), (0.0000152587890625f)))), (0.0f)));
    bool _S680 = t_5 < a_3;
    float _S681 = _slang_select(_S680, 1.0f,_S679);
    return _S681;
}

__device__ __forceinline__ float toonIntegral(float t_6, float a_4, float s_1, bool glossy_0)
{
    float _S682 = (F32_min((t_6), (a_4)));
    float _S683 = (F32_sin((_S682)));
    float _S684 = _S683 * _S683 / 2.0f;
    float _S685 = 1.0f - (F32_cos((_S682)));
    float _S686 = _slang_select(glossy_0, _S685,_S684);
    bool _S687 = t_6 > a_4;
    bool _S688;
    if(_S687)
    {
        _S688 = s_1 > 0.0f;
    }
    else
    {
        _S688 = false;
    }
    float integral_0;
    if(_S688)
    {
        if(glossy_0)
        {
            float _S689 = (F32_cos((a_4)));
            float _S690 = (F32_cos((t_6)));
            integral_0 = (1.0f + a_4 / s_1) * (_S689 - _S690) - ((F32_sin((t_6))) - t_6 * _S690 - ((F32_sin((a_4))) - a_4 * _S689)) / s_1;
        }
        else
        {
            float _S691 = 2.0f * a_4;
            float _S692 = (F32_cos((_S691)));
            float _S693 = 2.0f * t_6;
            float _S694 = (F32_cos((_S693)));
            integral_0 = (1.0f + a_4 / s_1) * (_S692 - _S694) / 4.0f - ((F32_sin((_S693))) / 8.0f - t_6 * _S694 / 4.0f - ((F32_sin((_S691))) / 8.0f - a_4 * _S692 / 4.0f)) / s_1;
        }
        float integral_1 = _S686 + integral_0;
        integral_0 = integral_1;
    }
    else
    {
        integral_0 = _S686;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_5, float s_2, float b_1, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S695;
    (&_S695)->glossy = glossy_1;
    (&_S695)->a = a_5;
    (&_S695)->s = s_2;
    (&_S695)->b = b_1;
    (&_S695)->norm = norm_0;
    (&_S695)->view = view_0;
    (&_S695)->axis = axis_0;
    return _S695;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_6, float3  n_i_7, BSDFMaterial material_12)
{
    float _S696 = material_12.toon.x;
    bool _S697 = _S696 < 0.0f;
    float _S698 = clamp_0(material_12.toon.y / _S696, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S699 = clamp_0(material_12.toon.z / _S696, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S700 = (F32_min((_S698 + _S699), (1.57079637050628662f)));
    float _S701 = dot_0(n_i_7, v_6);
    float _S702 = toonP((F32_acos(((F32_min((_S701), (1.0f)))))), _S698, _S699);
    float3  axis_1;
    if(_S697)
    {
        float3  _S703 = make_float3 (2.0f * _S701) * n_i_7 - v_6;
        float3  _S704 = ((((_S703)) * make_float3(rnorm3df(((_S703)).x, ((_S703)).y, ((_S703)).z))));
        axis_1 = _S704;
    }
    else
    {
        axis_1 = n_i_7;
    }
    float _S705 = toonIntegral(_S700, _S698, _S699, _S697);
    return ToonProfile_x24init_0(_S697, _S698, _S699, _S700, 6.28318548202514648f * _S705, _S702, axis_1);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_8, ToonProfile profile_1, Weights w_10)
{
    float _S706 = dot_0(n_i_8, l_3);
    float _S707 = dot_0(l_3, profile_1.axis);
    float _S708 = _slang_select(profile_1.glossy, _S707,_S706);
    float _S709 = (F32_acos((clamp_0(_S708, -1.0f, 1.0f))));
    float _S710 = toonP(_S709, profile_1.a, profile_1.s);
    float _S711 = w_10.p_toon * _S710;
    float _S712 = _slang_select(profile_1.glossy, 1.0f,_S706);
    float _S713 = _S711 * _S712 / profile_1.norm;
    bool _S714;
    if(profile_1.glossy)
    {
        _S714 = true;
    }
    else
    {
        _S714 = _S706 > 0.0f;
    }
    float _S715 = _slang_select(_S714, _S713,0.0f);
    return _S715;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_9, ToonProfile profile_2, Weights w_11)
{
    float _S716 = (F32_max((dot_0(n_i_9, l_4)), (0.0f)));
    float _S717 = _slang_select(profile_2.glossy, _S716,profile_2.view);
    return w_11.toon * make_float3 (_S717) / make_float3 (w_11.p_toon);
}

__device__ __forceinline__ float coatPDF(float3  v_7, float3  coat_h_2, CoatFrame coat_frame_3, Weights w_12)
{
    bool _S718 = !((coat_frame_3.alpha) > 0.0f);
    if(_S718)
    {
        return 0.0f;
    }
    float _S719 = dot_0(coat_frame_3.normal, v_7);
    float _S720 = smithG1(coat_frame_3.alpha, _S719);
    float _S721 = trowbridgeReitz(coat_frame_3.alpha, dot_0(coat_frame_3.normal, coat_h_2));
    return w_12.p_coat * (_S720 * _S721 / (4.0f * _S719));
}

__device__ __forceinline__ float3  coatBSDF(Weights w_13)
{
    return w_13.coat / make_float3 (w_13.p_coat);
}

__device__ __forceinline__ void BSDF(float3  in_dir_3, float3  out_dir_1, float3  n_6, BSDFMaterial material_13, float eta_i_4, float eta_o_3, bool refracted_5, Facets facets_0, FixedArray<float3 , 6>  * throughputs_0, FixedArray<float, 6>  * pdfs_0)
{
    float3  _S722 = negate_0(in_dir_3);
    float _S723 = dot_0(n_6, _S722);
    float _S724 = sign_0(_S723);
    float3  _S725 = n_6 * make_float3 (_S724);
    float _S726 = dot_0(_S725, out_dir_1);
    float _S727 = material_13.roughness;
    float _S728 = _S727 * _S727;
    AnisotropicFrame _S729 = anisotropicFrame(material_13, _S725);
    SheenProfile _S730 = sheenProfile(_S722, _S725, material_13);
    CoatFrame _S731 = coatFrame(material_13, _S725);
    float3  _S732 = coatSeries(_S731, material_13);
    float _S733 = rgb_to_greyscale(material_13.translucent);
    bool _S734 = _S733 > 0.0f;
    bool _S735 = (dot_0(n_6, out_dir_1) * _S723) < 0.0f;
    bool _S736 = (F32_abs((material_13.toon.x))) > 0.0f;
    float3  _S737 = facets_0.coat_h;
    bool _S738 = (dot_0(_S737, _S737)) > 0.0f;
    bool _S739;
    if(_S734)
    {
        _S739 = _S735;
    }
    else
    {
        _S739 = false;
    }
    bool _S740 = _S739 == refracted_5;
    bool _S741 = !refracted_5;
    if(_S741)
    {
        _S739 = _S736;
    }
    else
    {
        _S739 = false;
    }
    bool _S742;
    if(_S741)
    {
        _S742 = _S738;
    }
    else
    {
        _S742 = false;
    }
    float3  _S743 = make_float3 (0.0f);
    float3  ggx_n_1;
    if(refracted_5)
    {
        float3  _S744 = negate_0(make_float3 (eta_i_4) * _S722 + make_float3 (eta_o_3) * out_dir_1);
        float3  _S745 = ((((_S744)) * make_float3(rnorm3df(((_S744)).x, ((_S744)).y, ((_S744)).z))));
        float _S746 = sign_0(dot_0(_S745, _S725));
        float3  _S747 = _S745 * make_float3 (_S746);
        ggx_n_1 = _S747;
    }
    else
    {
        float3  _S748 = reflectedHalf(in_dir_3, out_dir_1);
        ggx_n_1 = _S748;
    }
    float3  _S749 = _slang_select(_S742, ggx_n_1,_S743);
    Weights _S750 = lobeWeights(in_dir_3, _S722, _S725, facets_0.h, facets_0.coat_h, ggx_n_1, _S749, _S729, _S730, _S731, _S732, material_13, eta_i_4, eta_o_3);
    FixedArray<float3 , 6>  _S751 = { { _S743, _S743, _S743, _S743, _S743, _S743 } };
    (*throughputs_0)[int(0)] = _S743;
    (*throughputs_0)[int(1)] = _S743;
    (*throughputs_0)[int(2)] = _S743;
    (*throughputs_0)[int(3)] = _S743;
    (*throughputs_0)[int(4)] = _S743;
    (*throughputs_0)[int(5)] = _S743;
    FixedArray<float, 6>  _S752 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
    (*pdfs_0)[int(0)] = 0.0f;
    (*pdfs_0)[int(1)] = 0.0f;
    (*pdfs_0)[int(2)] = 0.0f;
    (*pdfs_0)[int(3)] = 0.0f;
    (*pdfs_0)[int(4)] = 0.0f;
    (*pdfs_0)[int(5)] = 0.0f;
    bool _S753;
    if(_S740)
    {
        _S753 = (_S750.p_diffuse) > 0.0f;
    }
    else
    {
        _S753 = false;
    }
    if(_S753)
    {
        float _S754 = diffusePDF(_S726, (F32_abs((_S723))), material_13, _S750);
        (*pdfs_0)[int(0)] = _S754;
        float3  _S755 = diffuseBSDF(out_dir_1, _S725, material_13, _S750);
        (*throughputs_0)[int(0)] = _S755;
    }
    float _S756 = _slang_select(refracted_5, _S750.p_refract,_S750.p_reflect);
    bool _S757 = _S756 > 0.0f;
    if(_S757)
    {
        float _S758 = vndfPDF(_S722, ggx_n_1, _S725, (F32_abs((_S723))), _S728, _S729, _S750.v_dot_h);
        if(refracted_5)
        {
            float _S759 = refractPDF(dot_0(out_dir_1, ggx_n_1), _S758, _S750, eta_i_4, eta_o_3);
            (*pdfs_0)[int(1)] = _S759;
            float _S760 = maskingG1(out_dir_1, _S725, -1.0f, _S728, _S729);
            float3  _S761 = refractBSDF(_S760, material_13, _S750);
            (*throughputs_0)[int(1)] = _S761;
        }
        else
        {
            float _S762 = reflectPDF(_S758, _S750);
            (*pdfs_0)[int(2)] = _S762;
            float _S763 = maskingG1(out_dir_1, _S725, 1.0f, _S728, _S729);
            float3  _S764 = reflectBSDF(_S763, _S750);
            (*throughputs_0)[int(2)] = _S764;
        }
    }
    if(_S741)
    {
        _S753 = (_S750.p_sheen_velvet) > 0.0f;
    }
    else
    {
        _S753 = false;
    }
    if(_S753)
    {
        float _S765 = sheenVelvetPDF(_S726, (F32_abs((_S723))), _S750);
        (*pdfs_0)[int(3)] = _S765;
        float3  _S766 = sheenVelvetBSDF(out_dir_1, _S722, ggx_n_1, _S725, material_13, _S750);
        (*throughputs_0)[int(3)] = _S766;
    }
    if(_S739)
    {
        _S739 = (_S750.p_toon) > 0.0f;
    }
    else
    {
        _S739 = false;
    }
    if(_S739)
    {
        ToonProfile _S767 = toonProfile(_S722, _S725, material_13);
        float _S768 = toonPDF(out_dir_1, _S725, _S767, _S750);
        (*pdfs_0)[int(4)] = _S768;
        float3  _S769 = toonBSDF(out_dir_1, _S725, _S767, _S750);
        (*throughputs_0)[int(4)] = _S769;
    }
    if(_S742)
    {
        _S739 = (_S750.p_coat) > 0.0f;
    }
    else
    {
        _S739 = false;
    }
    if(_S739)
    {
        float _S770 = coatPDF(_S722, _S749, _S731, _S750);
        (*pdfs_0)[int(5)] = _S770;
        float3  _S771 = coatBSDF(_S750);
        (*throughputs_0)[int(5)] = _S771;
    }
    return;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_4, float3  dir_7, FKSurface * surface_1, BSDFMaterial * material_14, float2  eta_1, bool is_inside_2, Facets * facets_1, float pdf_1, FixedArray<float3 , 6>  * terms_0, FixedArray<float, 6>  * pdfs_1)
{
    bool _S772 = wrongSide_0(is_inside_2, false, dir_7, surface_1->geometry_n);
    BSDF(in_dir_4, dir_7, surface_1->smooth_n, *material_14, eta_1.x, eta_1.y, _S772, *facets_1, terms_0, pdfs_1);
    float3  _S773 = make_float3 (0.0f);
    uint i_10 = 0U;
    float3  f_2 = _S773;
    for(;;)
    {
        if(i_10 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S774 = ((*pdfs_1)[i_10]) > 0.0f;
        if(_S774)
        {
            float3  _S775 = (*terms_0)[i_10] * make_float3 ((*pdfs_1)[i_10]) / make_float3 ((*pdfs_1)[i_10] + pdf_1);
            (*terms_0)[i_10] = _S775;
            float3  f_3 = f_2 + (*terms_0)[i_10];
            f_2 = f_3;
        }
        uint i_11 = i_10 + 1U;
        i_10 = i_11;
    }
    return f_2;
}

static __device__ __noinline__ float3  skyColor_0(float3  dir_8, FixedArray<float3 , 6>  * terms_1, FixedArray<float, 6>  * pdfs_2, uint depth_1)
{
    float3  _S776 = make_float3 (0.0f);
    bool shaded_0 = false;
    float3  world_0 = _S776;
    uint i_12 = 0U;
    float3  color_1 = _S776;
    for(;;)
    {
        if(i_12 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S777 = ((*pdfs_2)[i_12]) > 0.0f;
        if(_S777)
        {
            bool _S778 = (fcptWorldReadsPath());
            bool _S779;
            if(_S778)
            {
                _S779 = true;
            }
            else
            {
                _S779 = !shaded_0;
            }
            bool shaded_1;
            float3  world_1;
            if(_S779)
            {
                bool _S780 = i_12 == 5U;
                uint _S781 = _slang_select(_S780, 5U,i_12);
                bool _S782 = i_12 == 4U;
                uint _S783 = _slang_select(_S782, 6U,_S781);
                bool _S784 = i_12 == 3U;
                uint _S785 = _slang_select(_S784, 4U,_S783);
                float3  _S786 = (fcptEnvMapSample((dir_8), (depth_1), (_S785)));
                world_1 = _S786;
                shaded_1 = true;
            }
            else
            {
                world_1 = world_0;
                shaded_1 = shaded_0;
            }
            float3  color_2 = color_1 + (*terms_1)[i_12] * world_1;
            shaded_0 = shaded_1;
            world_0 = world_1;
            color_1 = color_2;
        }
        uint i_13 = i_12 + 1U;
        i_12 = i_13;
    }
    return color_1;
}

static __device__ __forceinline__ SkySample sampleSky_0(FKRay * ray_0, FKSurface * surface_2, float wavelength_3, float2  eta_2, bool is_inside_3, uint init_random_state_0, Facets * facets_2, ShadowContext * context_2)
{
    uint2  _S787 = (fcptEnvironmentCdfSize());
    uint2  _S788 = make_uint2 (1U, 0U);
    uint2  _S789 = _S787 - _S788;
    float2  _S790 = drawPair(init_random_state_0, 6U);
    float2  _S791 = drawPair(init_random_state_0, 7U);
    uint _S792 = _S789.x;
    uint _S793 = searchCDF_0(make_uint2 (_S792, 0U), make_uint2 (0U, 1U), _S789.y, _S790.x);
    uint _S794 = searchCDF_0(make_uint2 (0U, _S793), _S788, _S792, _S790.y);
    float2  _S795 = make_float2 ((float)_S789.x, (float)_S789.y);
    float2  _S796 = (make_float2 (float(_S794), float(_S793)) + _S791) / _S795 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S797 = _S796.y;
    float _S798 = (F32_sin((_S797)));
    float _S799 = _S796.x;
    float3  _S800 = skyFrame_0(make_float3 (_S798 * (F32_cos((_S799))), (F32_cos((_S797))), _S798 * (F32_sin((_S799)))));
    float _S801 = environmentPdf_0(_S800);
    bool _S802 = !(_S801 > 0.0f);
    if(_S802)
    {
        float3  _S803 = make_float3 (0.0f);
        return SkySample_x24init_0(_S800, _S803, _S803, init_random_state_0);
    }
    BSDFMaterial _S804 = pathMaterial(surface_2->material, wavelength_3);
    BSDFMaterial _S805 = _S804;
    FixedArray<float3 , 6>  terms_2;
    FixedArray<float, 6>  pdfs_3;
    float3  _S806 = skyLobes_0(ray_0->unit_direction, _S800, surface_2, &_S805, eta_2, is_inside_3, facets_2, _S801, &terms_2, &pdfs_3);
    float3  _S807 = make_float3 (0.0f);
    bool _S808 = all_1(_S806 == _S807);
    if(_S808)
    {
        return SkySample_x24init_0(_S800, _S807, _S807, init_random_state_0);
    }
    bool _S809 = (fcptWorldReadsPath());
    float3  seen_0;
    if(_S809)
    {
        uint _S810 = context_2->depth + 1U;
        FixedArray<float3 , 6>  _S811 = terms_2;
        FixedArray<float, 6>  _S812 = pdfs_3;
        float3  _S813 = skyColor_0(_S800, &_S811, &_S812, _S810);
        seen_0 = _S813;
    }
    else
    {
        seen_0 = _S806;
    }
    float3  _S814 = skyRadiance_0(ray_0->origin, surface_2, is_inside_3, _S800, context_2, init_random_state_0);
    return SkySample_x24init_0(_S800, _S814, seen_0 * _S814, init_random_state_0);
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
    SampleBSDF _S815 = (fcptConnectHair((surface_3->hair), ((&surface_3->material)->albedo), ((&surface_3->material)->specular_tint), (in_dir_5), (light_1->dir)));
    float3  _S816 = _S815.throughput * make_float3 (_S815.pdf);
    float _S817 = light_1->density;
    float _S818 = 1.0f + _S815.pdf * _S815.pdf / (light_1->density * light_1->density);
    bool _S819;
    if(competing_0)
    {
        _S819 = _S817 > 0.0f;
    }
    else
    {
        _S819 = false;
    }
    float _S820 = _slang_select(_S819, _S818,1.0f);
    return _S816 / make_float3 (_S820) * light_1->radiance;
}

__device__ __noinline__ Random draw(uint address_2, uint variable_2)
{
    uint _S821 = noiseTexel_0(address_2, variable_2);
    bool _S822 = (variable_2 & 2147483648U) != 0U;
    bool _S823 = _S821 == 4294967295U;
    if(_S823)
    {
        uint _S824 = stream(address_2, variable_2 & 2147483647U);
        Random _S825 = pcg(_S824);
        if(_S822)
        {
            Random _S826 = pcg(_S825.state);
            return Random_x24init_0(address_2, _S826.value);
        }
        return Random_x24init_0(address_2, _S825.value);
    }
    uint _S827 = _slang_select(_S822, 16U,0U);
    float _S828 = noiseValue_0(_S821 >> _S827);
    return Random_x24init_0(address_2, _S828);
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_9, float3  radiance_1, float density_0, uint random_state_3)
{
    TreeSample _S829;
    (&_S829)->dir = dir_9;
    (&_S829)->radiance = radiance_1;
    (&_S829)->density = density_0;
    (&_S829)->random_state = random_state_3;
    return _S829;
}

__device__ uint pickChild(LightNode first_1, LightNode second_1, float3  p_11, float3  normal_4, float * pick_0, float * probability_3)
{
    float _S830 = importance(first_1, p_11, normal_4);
    float _S831 = importance(second_1, p_11, normal_4);
    float2  _S832 = make_float2 (_S830, _S831);
    bool _S833 = _S830 == 0.0f;
    bool _S834;
    if(_S833)
    {
        _S834 = _S831 == 0.0f;
    }
    else
    {
        _S834 = false;
    }
    if(_S834)
    {
        return 2U;
    }
    float _S835 = _S830 + _S831;
    bool _S836 = _S831 > 0.0f;
    if(_S836)
    {
        _S834 = (*pick_0 * _S835) >= _S830;
    }
    else
    {
        _S834 = false;
    }
    uint _S837 = uint(_S834);
    float _S838 = (F32_min(((*pick_0 * _S835 - float(_S837) * _S830) / _slang_vector_get_element(_S832, _S837)), (0.99999994039535522f)));
    *pick_0 = _S838;
    float _S839 = *probability_3 * (_slang_vector_get_element(_S832, _S837) / _S835);
    *probability_3 = _S839;
    return _S837;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_12, float u1_0, float u2_0)
{
    float3  _S840 = center_1 - p_12;
    float _S841 = radius_1 * radius_1 / dot_0(_S840, _S840);
    float _S842 = u1_0 * _S841 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S841), (0.0f)))))));
    float _S843 = 2.0f * u1_0;
    bool _S844 = _S841 >= 1.0f;
    float _S845 = _slang_select(_S844, _S843,_S842);
    float _S846 = (F32_sqrt(((F32_max((_S845 * (2.0f - _S845)), (0.0f))))));
    float _S847 = 6.28318548202514648f * u2_0;
    float3  _S848 = make_float3 (_S846 * (F32_cos((_S847))), 1.0f - _S845, _S846 * (F32_sin((_S847))));
    float3  _S849 = ((((_S840)) * make_float3(rnorm3df(((_S840)).x, ((_S840)).y, ((_S840)).z))));
    float3  _S850 = tangentToWorld(_S848, _S849);
    return _S850;
}

__device__ float3  pointLightRadiance(float3  color_3, float intensity_0, float radius_2)
{
    return color_3 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S851 = center_2 - ray_1->origin;
    float _S852 = dot_0(_S851, ray_1->unit_direction);
    float _S853 = dot_0(_S851, _S851) - _S852 * _S852;
    float _S854 = radius_3 * radius_3;
    bool _S855 = _S853 > _S854;
    if(_S855)
    {
        return 4.294967296e+09f;
    }
    float _S856 = (F32_sqrt((_S854 - _S853)));
    float _S857 = _S852 - _S856;
    float _S858 = _S852 + _S856;
    bool _S859 = _S857 > 0.0000152587890625f;
    bool _S860;
    if(_S859)
    {
        _S860 = _S857 < max_len_0;
    }
    else
    {
        _S860 = false;
    }
    if(_S860)
    {
        return _S857;
    }
    bool _S861 = _S858 > 0.0000152587890625f;
    if(_S861)
    {
        _S860 = _S858 < max_len_0;
    }
    else
    {
        _S860 = false;
    }
    if(_S860)
    {
        return _S858;
    }
    return 4.294967296e+09f;
}

static __device__ float3  mul_0(float3  left_1, Matrix<float, 3, 3>  right_1)
{
    float3  result_8;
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
        *_slang_vector_get_element_ptr(&result_8, j_1) = sum_0;
        j_1 = j_1 + int(1);
    }
    return result_8;
}

static __device__ float3  emitted_0(float3  emissive_0, float3  dir_10, float3  n_7)
{
    float _S862 = sign_0(dot_0(- dir_10, n_7));
    float3  _S863 = emissive_0 * make_float3 ((F32_max((_S862), (0.0f))));
    bool _S864 = ((true));
    float3  _S865 = _slang_select(_S864, emissive_0,_S863);
    return _S865;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_2, float3  geometry_n_1, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S866 = draw(init_random_state_1, 4U);
    float3  _S867 = make_float3 (0.0f);
    TreeSample _S868 = TreeSample_x24init_0(_S867, _S867, 0.0f, init_random_state_1);
    TreeSample sample_0 = _S868;
    float3  _S869 = _slang_select(sided_0, _S867,smooth_n_2);
    float3  _S870 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_2;
    float pick_1 = _S866.value;
    float probability_4 = 1.0f;
    uint n_8 = 0U;
    for(;;)
    {
        uint4  _S871 = (fcptLightNode((n_8)));
        if((_S871.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S872 = (fcptLightSecond((n_8)));
        uint _S873 = n_8 + 1U;
        LightNode _S874 = (fcptLightBounds((_S873)));
        LightNode _S875 = (fcptLightBounds((_S872)));
        uint _S876 = pickChild(_S874, _S875, origin_4, _S869, &pick_1, &probability_4);
        bool _S877 = _S876 > 1U;
        if(_S877)
        {
            return sample_0;
        }
        bool _S878 = _S876 == 1U;
        uint _S879 = _slang_select(_S878, _S872,_S873);
        n_8 = _S879;
    }
    bool _S880 = n_8 == 0U;
    bool _S881;
    if(_S880)
    {
        LightNode _S882 = (fcptLightBounds((0U)));
        float _S883 = importance(_S882, origin_4, _S869);
        _S881 = !(_S883 > 0.0f);
    }
    else
    {
        _S881 = false;
    }
    if(_S881)
    {
        return sample_0;
    }
    uint4  _S884 = (fcptLightNode((n_8)));
    FKHit _S885 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    bool _S886 = (_S884.x) == 2U;
    float3  emitter_point_0;
    float3  lift_n_0;
    float3  shadow_1;
    FKHit emitter_0;
    if(_S886)
    {
        FKLight _S887 = (fcptLight((_S884.y)));
        if(sided_0)
        {
            float _S888 = sign_0(dot_0(geometry_n_1, _S887.position - origin_4));
            float3  lift_n_1 = smooth_n_2 * make_float3 (_S888);
            float3  _S889 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            emitter_point_0 = _S889;
            lift_n_0 = lift_n_1;
        }
        else
        {
            emitter_point_0 = _S870;
            lift_n_0 = smooth_n_2;
        }
        bool _S890 = (_S887.variance) == 0.0f;
        if(_S890)
        {
            float3  _S891 = _S887.position - emitter_point_0;
            float3  _S892 = ((((_S891)) * make_float3(rnorm3df(((_S891)).x, ((_S891)).y, ((_S891)).z))));
            (&sample_0)->dir = _S892;
            float3  _S893 = _S887.color * make_float3 (_S887.intensity) / make_float3 (dot_0(_S891, _S891) * probability_4);
            (&sample_0)->radiance = _S893;
            shadow_1 = _S891;
        }
        else
        {
            float2  _S894 = drawPair(init_random_state_1, 5U);
            float3  _S895 = sampleSphere(_S887.position, _S887.variance, emitter_point_0, _S894.x, _S894.y);
            (&sample_0)->dir = _S895;
            float _S896 = sphereDensity(_S887.position, _S887.variance, emitter_point_0);
            float _S897 = probability_4 * _S896;
            (&sample_0)->density = _S897;
            float3  _S898 = pointLightRadiance(_S887.color, _S887.intensity, _S887.variance);
            float3  _S899 = _S898 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S899;
            FKRay _S900 = Ray_x24init_0(emitter_point_0, (&sample_0)->dir);
            float _S901 = raySphere_0(_S887.position, _S887.variance, &_S900, 4.294967296e+09f);
            float3  _S902 = (&sample_0)->dir * make_float3 (_S901);
            shadow_1 = _S902;
        }
        emitter_0 = _S885;
        emitter_point_0 = _S867;
    }
    else
    {
        uint _S903 = _S884.y;
        uint _S904 = (fcptTriangleOffset((_S903)));
        uint _S905 = _S904 + _S884.z;
        Matrix<float, 3, 3>  _S906 = (fcptWorldTriangle((_S903), (_S905)));
        float2  _S907 = drawPair(init_random_state_1, 5U);
        float _S908 = (F32_sqrt((_S907.x)));
        float _S909 = _S907.y;
        float2  _S910 = make_float2 (_S908 * (1.0f - _S909), _S908 * _S909);
        float3  _S911 = mul_0(make_float3 (1.0f - _S908, _S910.x, _S910.y), _S906);
        if(sided_0)
        {
            float _S912 = sign_0(dot_0(geometry_n_1, _S911 - origin_4));
            float3  lift_n_2 = smooth_n_2 * make_float3 (_S912);
            float3  _S913 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            emitter_point_0 = _S913;
            lift_n_0 = lift_n_2;
        }
        else
        {
            bool _S914 = !((dot_0(smooth_n_2, _S911 - origin_4)) > 0.0f);
            if(_S914)
            {
                return sample_0;
            }
            emitter_point_0 = _S870;
            lift_n_0 = smooth_n_2;
        }
        FKHit emitter_1 = Hit_x24init_0(_S910, _S903, _S905, 0U, 0.0f);
        float3  _S915 = _S911 - emitter_point_0;
        float3  _S916 = ((((_S915)) * make_float3(rnorm3df(((_S915)).x, ((_S915)).y, ((_S915)).z))));
        (&sample_0)->dir = _S916;
        float _S917 = solidAngle(probability_4, cross_0(_S906.rows[int(1)] - _S906.rows[int(0)], _S906.rows[int(2)] - _S906.rows[int(0)]), _S915);
        (&sample_0)->density = _S917;
        bool _S918 = (fcptShadowFirst());
        bool _S919 = !_S918;
        if(_S919)
        {
            FKSurface _S920 = (fcptLightSurfaceAt((emitter_1), (_S911), (init_random_state_1), ((&sample_0)->dir), (context_3->depth), (length_0(_S911 - origin_4))));
            (&sample_0)->random_state = _S920.random_state;
            float3  _S921 = emitted_0(_S920.material.emissive, (&sample_0)->dir, _S920.smooth_n);
            float3  _S922 = _slang_select(_S920.skip, _S867,_S921);
            float3  _S923 = _S922 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S923;
        }
        shadow_1 = _S915;
        emitter_0 = emitter_1;
        emitter_point_0 = _S911;
    }
    FKHit _S924 = emitter_0;
    float3  _S925 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, init_random_state_1, &_S924);
    bool _S926 = (fcptShadowFirst());
    if(_S926)
    {
        _S881 = (emitter_0.instance_index) != 4294967295U;
    }
    else
    {
        _S881 = false;
    }
    if(_S881)
    {
        _S881 = !all_1(_S925 == _S867);
    }
    else
    {
        _S881 = false;
    }
    if(_S881)
    {
        FKSurface _S927 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (init_random_state_1), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S927.random_state;
        float3  _S928 = emitted_0(_S927.material.emissive, (&sample_0)->dir, _S927.smooth_n);
        float3  _S929 = _slang_select(_S927.skip, _S867,_S928);
        float3  _S930 = _S929 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S930;
    }
    float3  _S931 = (&sample_0)->radiance * _S925;
    bool _S932 = all_1(_S925 == _S867);
    float3  _S933 = _slang_select(_S932, _S867,_S931);
    (&sample_0)->radiance = _S933;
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
    float _S934 = 1.0f / (1.0f + b_2 / a_6 * (b_2 / a_6));
    bool _S935 = b_2 > 0.0f;
    float _S936 = _slang_select(_S935, _S934,1.0f);
    return _S936;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_1, float3  light_point_1)
{
    bool _S937 = vertex_0->none;
    if(_S937)
    {
        return 1.0f;
    }
    uint _S938 = (fcptLightSlot((*hit_1)));
    float _S939 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S938, light_point_1);
    float _S940 = powerHeuristic(vertex_0->pdf, _S939);
    return _S940;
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
    bool _S941 = wavelength_4 > 0.0f;
    if(_S941)
    {
        float _S942 = upsample(f_4, wavelength_4);
        return weight_0 * make_float3 (_S942);
    }
    return f_4;
}

static __device__ uint extractBits_0(uint e_1, uint offset_0, uint count_1)
{
    return (e_1 >> offset_0) & ((1U << count_1) - 1U);
}

__device__ float3  safeDivide(float3  a_7, float3  b_3)
{
    float3  _S943 = a_7 / b_3;
    float3  _S944 = make_float3 (0.0f);
    bool3  _S945 = b_3 == _S944;
    float3  _S946 = _slang_select(_S945, _S944,_S943);
    return _S946;
}

static __device__ uint insertBits_0(uint e_2, uint newbits_0, uint offset_1, uint count_2)
{
    uint _S947 = (1U << count_2) - 1U;
    return (e_2 & (~(_S947 << offset_1))) | ((newbits_0 & _S947) << offset_1);
}

__device__ Reservoir withEnd(Reservoir r_2, uint end_type_0, uint end_0, float3  f_5)
{
    Reservoir candidate_0 = r_2;
    uint _S948 = insertBits_0(r_2.path, end_0, 0U, 5U);
    uint _S949 = insertBits_0(_S948, end_type_0, 12U, 3U);
    (&candidate_0)->path = _S949;
    (&candidate_0)->f = f_5;
    return candidate_0;
}

static __device__ float3  abs_0(float3  x_16)
{
    float3  result_9;
    int i_15 = int(0);
    for(;;)
    {
        if(i_15 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_9, i_15) = (F32_abs((_slang_vector_get_element(x_16, i_15))));
        i_15 = i_15 + int(1);
    }
    return result_9;
}

__device__ float resamplingTarget(float3  f_6)
{
    float _S950 = rgb_to_greyscale(abs_0(f_6));
    return _S950;
}

__device__ void offer(Selection * sel_2, Reservoir candidate_1, float3  weight_1)
{
    float _S951 = resamplingTarget(weight_1);
    bool _S952 = _S951 > 0.0f;
    bool _S953;
    if(_S952)
    {
        _S953 = _S951 < 3.00000000549775576e+38f;
    }
    else
    {
        _S953 = false;
    }
    bool _S954 = !_S953;
    if(_S954)
    {
        return;
    }
    bool _S955 = sel_2->sums;
    if(_S955)
    {
        float3  _S956 = sel_2->color + weight_1;
        sel_2->color = _S956;
        return;
    }
    float _S957 = sel_2->w_sum + _S951;
    sel_2->w_sum = _S957;
    float3  _S958 = sel_2->color + weight_1;
    sel_2->color = _S958;
    Random _S959 = pcg(sel_2->random_state);
    sel_2->random_state = _S959.state;
    bool _S960 = (_S959.value * sel_2->w_sum) <= _S951;
    if(_S960)
    {
        sel_2->r = candidate_1;
    }
    return;
}

static __device__ Shift escape_0(Reservoir * r_3, bool replay_1, uint stop_0, uint rc_0, uint end_1, uint end_type_1, float scale_3, uint strata_0, Reservoir * chain_0, float3  chain_throughput_0, uint b_4, FKRay * ray_2, float3  throughput_0, float density_1, Vertex * prev_0, NEEVertex * nee_vertex_0, float sky_pdf_0, float3  spectral_weight_0, float wavelength_5, Selection * sel_3)
{
    Shift _S961 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
    bool _S962 = !nee_vertex_0->none;
    float _S963 = _slang_select(_S962, sky_pdf_0,0.0f);
    float3  _S964 = ray_2->unit_direction;
    float _S965 = escapeWeight_0(_S963, ray_2->unit_direction);
    uint _S966 = prev_0->lobe;
    bool _S967 = (fcptFlagsEscapes());
    float3  _S968 = environment_0(_S964, b_4, (prev_0->lobe) | _slang_select(_S967, 8U,0U));
    float3  _S969 = pathColor(throughput_0 * _S968, spectral_weight_0, wavelength_5);
    if(replay_1)
    {
        bool _S970 = b_4 == stop_0;
        bool _S971;
        if(_S970)
        {
            _S971 = rc_0 == 3U;
        }
        else
        {
            _S971 = false;
        }
        if(_S971)
        {
            return Shift_x24init_0(_S969 * make_float3 (_S965) / make_float3 (r_3->jac), density_1 / r_3->jac);
        }
        bool _S972 = rc_0 == 0U;
        if(_S972)
        {
            _S971 = end_type_1 == 3U;
        }
        else
        {
            _S971 = false;
        }
        if(_S971)
        {
            _S971 = b_4 == end_1;
        }
        else
        {
            _S971 = false;
        }
        if(_S971)
        {
            _S971 = !prev_0->rough;
        }
        else
        {
            _S971 = false;
        }
        if(_S971)
        {
            return Shift_x24init_0(_S969 * make_float3 (_S965), 1.0f);
        }
        return _S961;
    }
    Reservoir candidate_2 = *chain_0;
    uint _S973 = chain_0->path;
    uint _S974 = extractBits_0(chain_0->path, 10U, 2U);
    bool _S975 = _S974 == 1U;
    if(_S975)
    {
        uint _S976 = extractBits_0(_S973, 5U, 5U);
        bool _S977 = _S976 == b_4;
        float _S978 = _slang_select(_S977, 1.0f,_S965);
        float3  _S979 = safeDivide(_S969 * make_float3 (_S978), chain_throughput_0);
        (&candidate_2)->radiance = _S979;
    }
    else
    {
        bool _S980 = prev_0->rough;
        if(_S980)
        {
            uint _S981 = insertBits_0(strata_0, b_4 + 1U, 5U, 5U);
            uint _S982 = insertBits_0(_S981, 3U, 10U, 2U);
            uint _S983 = insertBits_0(_S982, _S966, 15U, 3U);
            bool _S984 = prev_0->inside;
            uint _S985 = _slang_select(_S984, 1U,0U);
            uint _S986 = insertBits_0(_S983, _S985, 22U, 1U);
            (&candidate_2)->path = _S986;
            (&candidate_2)->jac = prev_0->pdf;
            (&candidate_2)->dir = _S964;
        }
    }
    float3  _S987 = _S969 * make_float3 (_S965);
    Reservoir _S988 = withEnd(candidate_2, 3U, b_4, _S987);
    offer(sel_3, _S988, _S987 * make_float3 (scale_3) / make_float3 (density_1));
    return _S961;
}

static __device__ float4  asfloat_0(uint4  x_17)
{
    float4  result_10;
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
        *_slang_vector_get_element_ptr(&result_10, i_16) = (U32_asfloat((_slang_vector_get_element(x_17, i_16))));
        i_16 = i_16 + int(1);
    }
    return result_10;
}

__device__ void offerShifted(Selection * sel_4, Reservoir r_4, Shift shifted_0, float mis_0)
{
    Reservoir candidate_3 = r_4;
    float3  _S989 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_3)->f = _S989;
    float _S990 = r_4.jac * shifted_0.jac;
    (&candidate_3)->jac = _S990;
    offer(sel_4, candidate_3, make_float3 (mis_0) * shifted_0.f * make_float3 (r_4.w));
    return;
}

__device__ Reservoir finalize(Selection sel_5, float c_1)
{
    Reservoir r_5 = sel_5.r;
    float _S991 = resamplingTarget((&r_5)->f);
    float _S992 = sel_5.w_sum / _S991;
    bool _S993 = _S991 > 0.0f;
    float _S994 = _slang_select(_S993, _S992,0.0f);
    (&r_5)->w = _S994;
    (&r_5)->c = c_1;
    return r_5;
}

static __device__ uint2  asuint_0(float2  x_18)
{
    uint2  result_11;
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
        *_slang_vector_get_element_ptr(&result_11, i_17) = (F32_asuint((_slang_vector_get_element(x_18, i_17))));
        i_17 = i_17 + int(1);
    }
    return result_11;
}

static __device__ void restir_spatial_0(uint3  global_invocation_id_0)
{
    uint2  _S995 = uint2 {global_invocation_id_0.x, global_invocation_id_0.y};
    int2  _S996 = make_int2 ((int)_S995.x, (int)_S995.y);
    float3  _S997 = make_float3 (0.0f);
    float2  _S998 = make_float2 (0.0f);
    FKHit _S999 = Hit_x24init_0(_S998, 0U, 0U, 0U, 0.0f);
    Domain _S1000 = Domain_x24init_0(_S997, _S997, &_S999, 0.0f, 0.0f, _S998);
    Domain dom_5 = _S1000;
    bool _S1001 = (fcptCurrentDomain((_S996), (&dom_5)));
    bool _S1002 = !_S1001;
    if(_S1002)
    {
        Reservoir _S1003 = (Reservoir{});
        fcptStoreReservoirPrevious((_S996), (_S1003), ((&dom_5)->hit));
        return;
    }
    Reservoir _S1004 = (fcptLoadReservoirTemporal((_S996)));
    FixedArray<int2 , 3>  partners_0;
    uint t_7 = 0U;
    uint domains_0 = 0U;
    float count_3 = 0.0f;
    float c_sum_0 = _S1004.c;
    for(;;)
    {
        uint _S1005 = (fcptRestirNeighbours());
        if(t_7 < _S1005)
        {
        }
        else
        {
            break;
        }
        int2  _S1006 = partner_0(_S996, t_7);
        partners_0[t_7] = _S1006;
        Domain neighbor_0 = _S1000;
        bool _S1007 = (fcptCurrentDomain((_S1006), (&neighbor_0)));
        if(_S1007)
        {
            uint domains_1 = domains_0 | (1U << t_7);
            float count_4 = count_3 + 1.0f;
            uint4  _S1008 = (fcptReservoirTemporal((_S1006), (0U)));
            float c_sum_1 = c_sum_0 + (U32_asfloat((_S1008.w)));
            domains_0 = domains_1;
            count_3 = count_4;
            c_sum_0 = c_sum_1;
        }
        uint t_8 = t_7 + 1U;
        t_7 = t_8;
    }
    float _S1009 = _S1004.c / (F32_max((count_3), (1.0f)));
    float _S1010 = resamplingTarget(_S1004.f);
    bool _S1011 = count_3 == 0.0f;
    float _S1012 = _slang_select(_S1011, 1.0f,0.0f);
    Selection _S1013 = (Selection{});
    Selection sel_6 = _S1013;
    uint _S1014 = (fcptFrame());
    uint _S1015 = hash(_S1014);
    uint _S1016 = global_invocation_id_0.x;
    uint2  _S1017 = (fcptRenderSize());
    uint _S1018 = stream(_S1015, _S1016 + _S1017.x * global_invocation_id_0.y);
    uint _S1019 = stream(_S1018, 195U);
    (&sel_6)->random_state = _S1019;
    t_7 = 0U;
    float canonical_mis_0 = _S1012;
    for(;;)
    {
        uint _S1020 = (fcptRestirNeighbours());
        if(t_7 < _S1020)
        {
        }
        else
        {
            break;
        }
        int2  _S1021 = partners_0[t_7];
        bool _S1022 = ((domains_0 >> t_7) & 1U) != 0U;
        if(_S1022)
        {
            Reservoir _S1023 = (fcptLoadReservoirTemporal((_S1021)));
            uint4  _S1024 = (fcptShiftData((_S1021), (t_7)));
            float4  _S1025 = asfloat_0(_S1024);
            uint4  _S1026 = (fcptShiftData((_S996), (t_7)));
            float4  _S1027 = asfloat_0(_S1026);
            float _S1028 = (_S1023.c + _S1009) / c_sum_0;
            bool _S1029 = _S1010 > 0.0f;
            float canonical_mis_1;
            if(_S1029)
            {
                float _S1030 = _S1028 * _S1009 * _S1010;
                float _S1031 = _S1009 * _S1010;
                float _S1032 = resamplingTarget(float3 {_S1027.x, _S1027.y, _S1027.z});
                float canonical_mis_2 = canonical_mis_0 + _S1030 / (_S1031 + _S1023.c * _S1032);
                canonical_mis_1 = canonical_mis_2;
            }
            else
            {
                canonical_mis_1 = canonical_mis_0;
            }
            float _S1033 = resamplingTarget(_S1023.f);
            float3  _S1034 = float3 {_S1025.x, _S1025.y, _S1025.z};
            Shift _S1035 = Shift_x24init_0(_S1034, _S1025.w);
            float _S1036 = _S1028 * _S1023.c * _S1033;
            float _S1037 = _S1023.c * _S1033;
            float _S1038 = resamplingTarget(_S1034);
            offerShifted(&sel_6, _S1023, _S1035, _S1036 / (_S1037 + _S1009 * _S1038));
            canonical_mis_0 = canonical_mis_1;
        }
        uint t_9 = t_7 + 1U;
        t_7 = t_9;
    }
    offerShifted(&sel_6, _S1004, Shift_x24init_0(_S1004.f, 1.0f), canonical_mis_0);
    Reservoir _S1039 = finalize(sel_6, c_sum_0);
    fcptStoreReservoirPrevious((_S996), (_S1039), ((&dom_5)->hit));
    fcptStorePreviousLayer((_S996), (5U), (make_uint4 (asuint_0((&(&dom_5)->hit)->uv).x, asuint_0((&(&dom_5)->hit)->uv).y, 0U, 0U)));
    fcptAddColor((_S996), (make_float4 ((&sel_6)->color.x, (&sel_6)->color.y, (&sel_6)->color.z, 0.0f)));
    return;
}

static __device__ uint3  asuint_1(float3  x_19)
{
    uint3  result_12;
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
        *_slang_vector_get_element_ptr(&result_12, i_18) = (F32_asuint((_slang_vector_get_element(x_19, i_18))));
        i_18 = i_18 + int(1);
    }
    return result_12;
}

static __device__ void restir_shift_0(uint3  workgroup_id_1, uint local_invocation_index_1)
{
    uint _S1040 = queuedShift_0(workgroup_id_1, local_invocation_index_1);
    bool _S1041 = _S1040 != 4294967295U;
    if(_S1041)
    {
        uint2  _S1042 = make_uint2 (_S1040, _S1040 >> 14U) & make_uint2 (16383U);
        int2  _S1043 = make_int2 ((int)_S1042.x, (int)_S1042.y);
        ShiftJob _S1044 = (ShiftJob{});
        ShiftJob shift_job_0 = _S1044;
        Shift _S1045 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
        uint _S1046 = _S1040 >> 28U;
        bool _S1047 = spatialJob_0(_S1043, _S1046, &shift_job_0, true);
        Shift shifted_1;
        if(_S1047)
        {
            Domain _S1048 = (&shift_job_0)->dom;
            Reservoir _S1049 = (&shift_job_0)->r;
            Shift _S1050 = passShift_0(&_S1048, &_S1049);
            shifted_1 = _S1050;
        }
        else
        {
            shifted_1 = _S1045;
        }
        fcptStoreShiftData((_S1043), (_S1046), (make_uint4 (asuint_1(shifted_1.f).x, asuint_1(shifted_1.f).y, asuint_1(shifted_1.f).z, (F32_asuint((shifted_1.jac))))));
    }
    return;
}

static __device__ void restir_temporal_shift_0(uint3  workgroup_id_2, uint local_invocation_index_2)
{
    uint _S1051 = queuedShift_0(workgroup_id_2, local_invocation_index_2);
    bool _S1052 = _S1051 != 4294967295U;
    if(_S1052)
    {
        uint2  _S1053 = make_uint2 (_S1051, _S1051 >> 14U) & make_uint2 (16383U);
        int2  _S1054 = make_int2 ((int)_S1053.x, (int)_S1053.y);
        int2  _S1055 = storedNeighbor_0(_S1054);
        uint _S1056 = _S1051 >> 28U;
        Shift _S1057 = temporalShiftAt_0(_S1054, _S1055, _S1056);
        fcptStoreTemporalShift((_S1054), (_S1056), (make_uint4 (asuint_1(_S1057.f).x, asuint_1(_S1057.f).y, asuint_1(_S1057.f).z, (F32_asuint((_S1057.jac))))));
    }
    return;
}

static __device__ float interpolate_0(float a_8, float b_5, float t_10)
{
    return a_8 + (b_5 - a_8) * t_10;
}

static __device__ void restir_temporal_0(uint3  global_invocation_id_1)
{
    uint2  _S1058 = uint2 {global_invocation_id_1.x, global_invocation_id_1.y};
    int2  _S1059 = make_int2 ((int)_S1058.x, (int)_S1058.y);
    float3  _S1060 = make_float3 (0.0f);
    float2  _S1061 = make_float2 (0.0f);
    FKHit _S1062 = Hit_x24init_0(_S1061, 0U, 0U, 0U, 0.0f);
    Domain _S1063 = Domain_x24init_0(_S1060, _S1060, &_S1062, 0.0f, 0.0f, _S1061);
    Domain dom_6 = _S1063;
    bool _S1064 = (fcptCurrentDomain((_S1059), (&dom_6)));
    bool _S1065 = !_S1064;
    if(_S1065)
    {
        Reservoir _S1066 = (Reservoir{});
        fcptStoreReservoirTemporal((_S1059), (_S1066), ((&dom_6)->hit));
        return;
    }
    Reservoir _S1067 = (fcptLoadReservoirInitial((_S1059)));
    bool _S1068 = (fcptTemporalQueued());
    bool _S1069 = (fcptSceneUnchanged());
    bool _S1070;
    if(_S1069)
    {
        _S1070 = true;
    }
    else
    {
        _S1070 = !_S1068;
    }
    int2  _S1071;
    if(_S1070)
    {
        int2  _S1072 = sampleNeighbor_0(_S1059, _S1067.seed);
        _S1071 = _S1072;
    }
    else
    {
        int2  _S1073 = storedNeighbor_0(_S1059);
        _S1071 = _S1073;
    }
    bool _S1074 = (_S1071.x) >= int(0);
    Reservoir r_6;
    if(_S1074)
    {
        Reservoir _S1075 = (fcptLoadReservoirPrevious((_S1071)));
        float _S1076 = (F32_min((_S1075.c), (20.0f)));
        uint _S1077 = (fcptRestirDecorrelation());
        bool _S1078 = _S1077 == 1U;
        float c_t_0;
        if(_S1078)
        {
            uint4  _S1079 = (fcptDuplication((_S1071)));
            float _S1080 = (U32_asfloat((_S1079.x)));
            float _S1081 = interpolate_0(20.0f, 1.0f, (F32_pow((_S1080), (0.10000000149011612f))));
            float _S1082 = (F32_min((_S1075.c), (_S1081)));
            c_t_0 = _S1082;
        }
        else
        {
            c_t_0 = _S1076;
        }
        bool _S1083 = (fcptSceneUnchanged());
        float4  _S1084 = make_float4 (_S1075.f.x, _S1075.f.y, _S1075.f.z, 1.0f);
        bool _S1085 = !_S1083;
        if(_S1085)
        {
            _S1070 = _S1068;
        }
        else
        {
            _S1070 = false;
        }
        float4  to_current_0;
        if(_S1070)
        {
            uint4  _S1086 = (fcptTemporalShift((_S1059), (0U)));
            float4  _S1087 = asfloat_0(_S1086);
            to_current_0 = _S1087;
        }
        else
        {
            if(_S1085)
            {
                _S1070 = !_S1068;
            }
            else
            {
                _S1070 = false;
            }
            if(_S1070)
            {
                Shift _S1088 = temporalShiftAt_0(_S1059, _S1071, 0U);
                float4  _S1089 = make_float4 (_S1088.f.x, _S1088.f.y, _S1088.f.z, _S1088.jac);
                to_current_0 = _S1089;
            }
            else
            {
                to_current_0 = _S1084;
            }
        }
        Domain own_1 = _S1063;
        if(_S1083)
        {
            _S1070 = true;
        }
        else
        {
            bool _S1090 = (fcptPreviousScenes());
            bool _S1091 = !_S1090;
            if(_S1091)
            {
                _S1070 = (_S1067.w) > 0.0f;
            }
            else
            {
                _S1070 = false;
            }
            if(_S1070)
            {
                bool _S1092 = (fcptStoredDomainInitial((_S1059), (_S1067.seed), (&own_1)));
                _S1070 = _S1092;
            }
            else
            {
                _S1070 = false;
            }
            if(_S1070)
            {
                Domain _S1093 = (fcptPreviousDomain((_S1071), (_S1067.seed)));
                Domain _S1094 = _S1093;
                Domain _S1095 = own_1;
                bool _S1096 = sameDomain_0(&_S1094, &_S1095);
                _S1070 = _S1096;
            }
            else
            {
                _S1070 = false;
            }
        }
        float4  _S1097 = make_float4 (_S1067.f.x, _S1067.f.y, _S1067.f.z, 1.0f);
        bool _S1098 = !_S1070;
        if(_S1098)
        {
            _S1070 = _S1068;
        }
        else
        {
            _S1070 = false;
        }
        float4  to_previous_0;
        if(_S1070)
        {
            uint4  _S1099 = (fcptTemporalShift((_S1059), (1U)));
            float4  _S1100 = asfloat_0(_S1099);
            to_previous_0 = _S1100;
        }
        else
        {
            if(_S1098)
            {
                _S1070 = !_S1068;
            }
            else
            {
                _S1070 = false;
            }
            if(_S1070)
            {
                Shift _S1101 = temporalShiftAt_0(_S1059, _S1071, 1U);
                float4  _S1102 = make_float4 (_S1101.f.x, _S1101.f.y, _S1101.f.z, _S1101.jac);
                to_previous_0 = _S1102;
            }
            else
            {
                to_previous_0 = _S1097;
            }
        }
        float _S1103 = resamplingTarget(_S1067.f);
        float _S1104 = resamplingTarget(_S1075.f);
        Selection _S1105 = (Selection{});
        Selection sel_7 = _S1105;
        uint _S1106 = (fcptFrame());
        uint _S1107 = hash(_S1106);
        uint _S1108 = global_invocation_id_1.x;
        uint2  _S1109 = (fcptRenderSize());
        uint _S1110 = stream(_S1107, _S1108 + _S1109.x * global_invocation_id_1.y);
        uint _S1111 = stream(_S1110, 194U);
        (&sel_7)->random_state = _S1111;
        float _S1112 = _S1067.c * _S1103;
        float4  _S1113 = to_previous_0;
        float _S1114 = resamplingTarget(float3 {_S1113.x, _S1113.y, _S1113.z});
        float _S1115 = _S1112 / (_S1112 + c_t_0 * _S1114);
        float _S1116 = c_t_0 * _S1104;
        float4  _S1117 = to_current_0;
        float3  _S1118 = float3 {_S1117.x, _S1117.y, _S1117.z};
        float _S1119 = resamplingTarget(_S1118);
        float _S1120 = _S1116 / (_S1116 + _S1067.c * _S1119);
        float2  _S1121 = make_float2 (_S1115, _S1120);
        offerShifted(&sel_7, _S1067, Shift_x24init_0(_S1067.f, 1.0f), _S1115);
        offerShifted(&sel_7, _S1075, Shift_x24init_0(_S1118, to_current_0.w), _S1120);
        Reservoir _S1122 = finalize(sel_7, _S1067.c + c_t_0);
        r_6 = _S1122;
    }
    else
    {
        r_6 = _S1067;
    }
    fcptStoreReservoirTemporal((_S1059), (r_6), ((&dom_6)->hit));
    return;
}

__device__ uint noiseOrigin(uint2  p_13, uint k_1)
{
    uint _S1123 = ((p_13.x) >> 11U) | (((p_13.y) >> 11U) << 4U);
    uint _S1124 = 8192U + (k_1 >> 10U) + (_S1123 << 20U);
    uint _S1125 = (fkBlueNoiseSize());
    uint2  _S1126 = noiseOffset(_S1124, _S1125);
    uint2  _S1127 = (p_13 + _S1126) & make_uint2 (2047U);
    return ((_S1127.x) | ((_S1127.y) << 11U)) | ((k_1 & 1023U) << 22U);
}

__device__ uint wavelengthStratum(uint pixel_0, uint n_9)
{
    uint _S1128 = stream(pixel_0, 512U);
    return (_S1128 + n_9 * 2654435769U) >> 25U;
}

static __device__ void restir_initial_0(uint3  global_invocation_id_2)
{
    uint2  _S1129 = uint2 {global_invocation_id_2.x, global_invocation_id_2.y};
    int2  _S1130 = make_int2 ((int)_S1129.x, (int)_S1129.y);
    float3  _S1131 = make_float3 (0.0f);
    float2  _S1132 = make_float2 (0.0f);
    FKHit _S1133 = Hit_x24init_0(_S1132, 0U, 0U, 0U, 0.0f);
    Domain _S1134 = Domain_x24init_0(_S1131, _S1131, &_S1133, 0.0f, 0.0f, _S1132);
    Domain dom_7 = _S1134;
    bool _S1135 = (fcptCurrentDomain((_S1130), (&dom_7)));
    bool _S1136 = !_S1135;
    if(_S1136)
    {
        Reservoir _S1137 = (Reservoir{});
        fcptStoreReservoirInitial((_S1130), (_S1137), ((&dom_7)->hit));
        return;
    }
    uint _S1138 = global_invocation_id_2.x;
    uint2  _S1139 = (fcptRenderSize());
    uint _S1140 = _S1138 + _S1139.x * global_invocation_id_2.y;
    uint _S1141 = (fcptFrame());
    uint _S1142 = hash(_S1141);
    uint _S1143 = stream(_S1142, _S1140);
    Selection _S1144 = (Selection{});
    Selection initial_0 = _S1144;
    uint _S1145 = stream(_S1143, 193U);
    (&initial_0)->random_state = _S1145;
    bool _S1146 = (fcptRestirUsed());
    bool _S1147 = !_S1146;
    (&initial_0)->sums = _S1147;
    uint _S1148 = stream(_S1143, 0U);
    (&(&initial_0)->r)->seed = _S1148;
    FKHit _S1149 = (&dom_7)->hit;
    uint _S1150 = (fcptSamples());
    float _S1151 = 1.0f / float(_S1150);
    FKHit hit_2 = _S1149;
    uint i_19 = 0U;
    float3  seen_1 = _S1131;
    for(;;)
    {
        uint _S1152 = (fcptSamples());
        if(i_19 < _S1152)
        {
        }
        else
        {
            break;
        }
        Reservoir _S1153 = (Reservoir{});
        Reservoir r_7 = _S1153;
        uint _S1154 = (fcptFrame());
        uint _S1155 = (fcptSamples());
        uint _S1156 = _S1154 * _S1155 + i_19;
        uint _S1157 = noiseOrigin(_S1129, _S1156);
        (&r_7)->seed = _S1157;
        uint _S1158 = insertBits_0(0U, 1U, 24U, 1U);
        uint _S1159 = wavelengthStratum(_S1140, _S1156);
        uint _S1160 = insertBits_0(_S1158, _S1159, 25U, 7U);
        (&r_7)->path = _S1160;
        Domain path_0 = dom_7;
        bool _S1161 = seedDomain_0(_S1130, (&r_7)->seed, &path_0);
        bool _S1162 = !_S1161;
        if(_S1162)
        {
            float3  _S1163 = (fcptMissed((_S1130), (path_0), (_S1151)));
            float3  seen_2 = seen_1 + _S1163;
            seen_1 = seen_2;
            uint i_20 = i_19 + 1U;
            i_19 = i_20;
            continue;
        }
        Domain _S1164 = path_0;
        Reservoir _S1165 = r_7;
        Shift _S1166 = passWalk_0(&_S1164, &_S1165, false, _S1151, &initial_0);
        bool _S1167 = ((&(&initial_0)->r)->seed) == ((&r_7)->seed);
        FKHit hit_3;
        if(_S1167)
        {
            FKHit _S1168 = (&path_0)->hit;
            hit_3 = _S1168;
        }
        else
        {
            hit_3 = hit_2;
        }
        hit_2 = hit_3;
        uint i_20 = i_19 + 1U;
        i_19 = i_20;
    }
    uint _S1169 = (fcptSamples());
    float3  seen_3 = seen_1 + (&initial_0)->glow / make_float3 (float(_S1169));
    float3  _S1170 = seen_3 + (&initial_0)->color;
    bool _S1171 = (&initial_0)->sums;
    float3  _S1172 = _slang_select(_S1171, _S1170,seen_3);
    fcptAddColor((_S1130), (make_float4 (_S1172.x, _S1172.y, _S1172.z, 1.0f)));
    Reservoir _S1173 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S1130), (_S1173), (hit_2));
    return;
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_2, float3  origin_5, float3  smooth_n_3, float3  start_4)
{
    NEEVertex _S1174;
    (&_S1174)->none = none_0;
    (&_S1174)->pdf = pdf_2;
    (&_S1174)->origin = origin_5;
    (&_S1174)->smooth_n = smooth_n_3;
    (&_S1174)->start = start_4;
    return _S1174;
}

static __device__ Vertex Vertex_x24init_0(bool rough_0, uint lobe_1, float pdf_3, float cos_0, bool inside_0)
{
    Vertex _S1175;
    (&_S1175)->rough = rough_0;
    (&_S1175)->lobe = lobe_1;
    (&_S1175)->pdf = pdf_3;
    (&_S1175)->cos = cos_0;
    (&_S1175)->inside = inside_0;
    return _S1175;
}

__device__ uint noiseAddress(uint origin_6, uint bounce_0)
{
    uint2  _S1176 = make_uint2 (origin_6 & 2047U, (origin_6 >> 11U) & 2047U);
    uint _S1177 = 64U + bounce_0 * 17U;
    uint _S1178 = (fkBlueNoiseSize());
    uint2  _S1179 = noiseOffset(_S1177, _S1178);
    uint2  _S1180 = (_S1176 + _S1179) & make_uint2 (2047U);
    return ((_S1180.x) | ((_S1180.y) << 11U)) | ((origin_6 >> 22U) << 22U);
}

static __device__ float3  exp_0(float3  x_20)
{
    float3  result_13;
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
        *_slang_vector_get_element_ptr(&result_13, i_21) = (F32_exp((_slang_vector_get_element(x_20, i_21))));
        i_21 = i_21 + int(1);
    }
    return result_13;
}

static __device__ float3  flightWeight_0(float3  scatter_0, float3  extinction_0, float distance_2, bool scatters_0)
{
    float3  _S1181 = exp_0(- scatter_0 * make_float3 (distance_2));
    float3  _S1182 = make_float3 (3.0f) * exp_0(- extinction_0 * make_float3 (distance_2));
    float3  _S1183 = _S1182 / make_float3 (_S1181.x + _S1181.y + _S1181.z);
    float3  _S1184 = scatter_0 * _S1182 / make_float3 (dot_0(scatter_0, _S1181));
    float3  _S1185 = _slang_select(scatters_0, _S1184,_S1183);
    return _S1185;
}

static __device__ uint arrivalLobe_0(uint b_6, uint prev_lobe_0)
{
    bool _S1186 = b_6 > 0U;
    uint _S1187 = _slang_select(_S1186, prev_lobe_0,3U);
    return _S1187;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_1, uint depth_2, uint lobe_2, bool surface_4, float length_2, float width_1, FKHit * own_2, bool fiber_0)
{
    ShadowContext _S1188;
    (&_S1188)->extinction_behind = extinction_behind_0;
    (&_S1188)->extinction_front = extinction_front_0;
    (&_S1188)->fillings = fillings_0;
    (&_S1188)->side = side_1;
    (&_S1188)->depth = depth_2;
    (&_S1188)->lobe = lobe_2;
    (&_S1188)->surface = surface_4;
    (&_S1188)->length = length_2;
    (&_S1188)->width = width_1;
    (&_S1188)->own = *own_2;
    (&_S1188)->fiber = fiber_0;
    return _S1188;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1189 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1189)
    {
        return 0.07957746833562851f;
    }
    float _S1190 = g_0 * g_0;
    float _S1191 = 1.0f + _S1190 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1190) * 0.25f * 0.31830987334251404f / (_S1191 * (F32_sqrt((_S1191))));
}

__device__ float survivalProbability(float3  throughput_1, float density_2)
{
    return (F32_min(((F32_max(((F32_max((throughput_1.x), ((F32_max((throughput_1.y), (throughput_1.z)))))) / density_2), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_4)
{
    float2  _S1192 = drawPair(random_state_4, 11U);
    float _S1193 = 1.0f - 2.0f * _S1192.x;
    float _S1194 = (F32_sqrt(((F32_max((1.0f - _S1193 * _S1193), (0.0f))))));
    float _S1195 = 6.28318548202514648f * _S1192.y;
    return make_float3 (_S1194 * (F32_cos((_S1195))), _S1194 * (F32_sin((_S1195))), _S1193);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_11, uint random_state_5, float * pdf_4)
{
    bool _S1196 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1196)
    {
        *pdf_4 = 0.07957746833562851f;
        float3  _S1197 = isotropic_0(random_state_5);
        return _S1197;
    }
    float2  _S1198 = drawPair(random_state_5, 11U);
    float _S1199 = g_1 * g_1;
    float _S1200 = 2.0f * g_1;
    float _S1201 = (1.0f - _S1199) / (1.0f - g_1 + _S1200 * _S1198.x);
    float _S1202 = clamp_0((1.0f + _S1199 - _S1201 * _S1201) / _S1200, -1.0f, 1.0f);
    float _S1203 = (F32_sqrt(((F32_max((1.0f - _S1202 * _S1202), (0.0f))))));
    float _S1204 = 6.28318548202514648f * _S1198.y;
    float _S1205 = phaseHG_0(g_1, _S1202);
    *pdf_4 = _S1205;
    float3  _S1206 = tangentToWorld(make_float3 (_S1203 * (F32_cos((_S1204))), _S1202, _S1203 * (F32_sin((_S1204)))), dir_11);
    float3  _S1207 = ((((_S1206)) * make_float3(rnorm3df(((_S1206)).x, ((_S1206)).y, ((_S1206)).z))));
    return _S1207;
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_1, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_1, float velvet_0, float3  toon_2, float dispersion_0, float coat_3, float coat_roughness_0, float coat_ior_0, float3  coat_tint_0, float3  coat_normal_0)
{
    BSDFMaterial _S1208;
    (&_S1208)->albedo = albedo_1;
    (&_S1208)->emissive = emissive_1;
    (&_S1208)->roughness = roughness_0;
    (&_S1208)->metallic = metallic_0;
    (&_S1208)->transmission = transmission_0;
    (&_S1208)->ior = ior_1;
    (&_S1208)->absorption = absorption_0;
    (&_S1208)->specular_tint = specular_tint_0;
    (&_S1208)->specular_level = specular_level_0;
    (&_S1208)->translucent = translucent_0;
    (&_S1208)->sheen = sheen_2;
    (&_S1208)->sheen_roughness = sheen_roughness_0;
    (&_S1208)->anisotropy = anisotropy_0;
    (&_S1208)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1208)->tangent = tangent_1;
    (&_S1208)->velvet = velvet_0;
    (&_S1208)->toon = toon_2;
    (&_S1208)->dispersion = dispersion_0;
    (&_S1208)->coat = coat_3;
    (&_S1208)->coat_roughness = coat_roughness_0;
    (&_S1208)->coat_ior = coat_ior_0;
    (&_S1208)->coat_tint = coat_tint_0;
    (&_S1208)->coat_normal = coat_normal_0;
    return _S1208;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1209;
    (&_S1209)->scatter = scatter_1;
    (&_S1209)->extinction = extinction_1;
    (&_S1209)->g = g_2;
    return _S1209;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_4, float3  geometry_n_2, float geometry_offset_2, BSDFMaterial * material_15, bool skip_0, uint random_state_6, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0)
{
    FKSurface _S1210;
    (&_S1210)->smooth_n = smooth_n_4;
    (&_S1210)->geometry_n = geometry_n_2;
    (&_S1210)->geometry_offset = geometry_offset_2;
    (&_S1210)->material = *material_15;
    (&_S1210)->skip = skip_0;
    (&_S1210)->random_state = random_state_6;
    (&_S1210)->coverage = coverage_0;
    (&_S1210)->encloses = encloses_0;
    (&_S1210)->volume = *volume_0;
    (&_S1210)->fills = fills_0;
    (&_S1210)->hair = hair_0;
    return _S1210;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_5, float u_1)
{
    float _S1211 = surface_5->coverage;
    bool _S1212 = u_1 < _S1211;
    if(_S1212)
    {
        return *surface_5;
    }
    float3  _S1213 = make_float3 (0.0f);
    float3  _S1214 = make_float3 (1.0f);
    BSDFMaterial _S1215 = Material_x24init_0(_S1213, _S1213, 0.0f, 0.0f, 0.0f, 0.0f, _S1213, _S1214, 1.0f, _S1213, _S1213, 0.5f, 0.0f, 0.0f, _S1213, 0.0f, _S1213, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1214, _S1213);
    BSDFMaterial material_16 = _S1215;
    (&material_16)->albedo = _S1214;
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
    bool _S1216 = transmission_1 > 0.0f;
    bool _S1217;
    if(_S1216)
    {
        _S1217 = true;
    }
    else
    {
        _S1217 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1218 = _slang_select(_S1217, 1.0f,-1.0f);
    return _S1218;
}

static __device__ bool arrivesBehind_0(float3  dir_12, float3  n_10)
{
    return (dot_0(dir_12, n_10)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_6, float3  dir_13)
{
    float3  _S1219 = surface_6->geometry_n;
    float _S1220 = facingSign((&surface_6->material)->transmission, surface_6->geometry_n, dir_13);
    FKSurface faced_0 = *surface_6;
    float3  _S1221 = surface_6->smooth_n * make_float3 (_S1220);
    (&faced_0)->smooth_n = _S1221;
    float3  _S1222 = _S1219 * make_float3 (_S1220);
    (&faced_0)->geometry_n = _S1222;
    return faced_0;
}

static __device__ float3  max_0(float3  x_21, float3  y_5)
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
        *_slang_vector_get_element_ptr(&result_14, i_22) = (F32_max((_slang_vector_get_element(x_21, i_22)), (_slang_vector_get_element(y_5, i_22))));
        i_22 = i_22 + int(1);
    }
    return result_14;
}

static __device__ float3  log_0(float3  x_22)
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
        *_slang_vector_get_element_ptr(&result_15, i_23) = (F32_log((_slang_vector_get_element(x_22, i_23))));
        i_23 = i_23 + int(1);
    }
    return result_15;
}

__device__ float3  beerLambert(float distance_3, float3  absorption_1)
{
    float3  _S1223 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_3) * log_0(_S1223));
}

__device__ bool dispersive(BSDFMaterial material_17)
{
    bool _S1224 = (material_17.dispersion) > 0.0f;
    bool _S1225;
    if(_S1224)
    {
        _S1225 = (material_17.ior) != 1.0f;
    }
    else
    {
        _S1225 = false;
    }
    return _S1225;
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
        uint _S1226 = (low_1 + high_1 + 1U) / 2U;
        bool _S1227 = (WAVELENGTH_CDF_0[_S1226]) <= u_2;
        if(_S1227)
        {
            low_1 = _S1226;
        }
        else
        {
            uint _S1228 = _S1226 - 1U;
            high_1 = _S1228;
        }
    }
    uint _S1229 = low_1;
    float _S1230 = WAVELENGTH_CDF_0[low_1 + 1U] - WAVELENGTH_CDF_0[low_1];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_1) + (u_2 - WAVELENGTH_CDF_0[_S1229]) / _S1230), _S1230 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_6)
{
    float _S1231 = clamp_0((wavelength_6 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1232 = (U32_min((uint(_S1231)), (79U)));
    uint _S1233 = 3U * _S1232;
    float3  _S1234 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1233], WAVELENGTH_WEIGHTS_0[_S1233 + 1U], WAVELENGTH_WEIGHTS_0[_S1233 + 2U]);
    float3  _S1235 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1233 + 3U], WAVELENGTH_WEIGHTS_0[_S1233 + 4U], WAVELENGTH_WEIGHTS_0[_S1233 + 5U]);
    return _S1234 + (_S1235 - _S1234) * make_float3 (_S1231 - float(_S1232));
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_18)
{
    float _S1236 = rgb_to_greyscale(material_18->translucent);
    return _S1236 > 0.0f;
}

__device__ float dispersedIor(float ior_2, float dispersion_1, float wavelength_7)
{
    bool _S1237 = !(dispersion_1 > 0.0f);
    if(_S1237)
    {
        return ior_2;
    }
    float _S1238 = (ior_2 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    return ior_2 + _S1238 * (1.0f / (wavelength_7 * wavelength_7) - 2.89662933349609375f);
}

__device__ float2  vertexEta(BSDFMaterial material_19, float n_dot_v_0)
{
    bool _S1239 = n_dot_v_0 < 0.0f;
    float _S1240 = _slang_select(_S1239, material_19.ior,1.0f);
    float _S1241 = _slang_select(_S1239, 1.0f,material_19.ior);
    return make_float2 (_S1240, _S1241);
}

__device__ float2  wavelengthEta(BSDFMaterial material_20, float n_dot_v_1, float wavelength_8)
{
    BSDFMaterial refractive_0 = material_20;
    bool _S1242 = wavelength_8 > 0.0f;
    if(_S1242)
    {
        float _S1243 = dispersedIor(material_20.ior, material_20.dispersion, wavelength_8);
        (&refractive_0)->ior = _S1243;
    }
    float2  _S1244 = vertexEta(refractive_0, n_dot_v_1);
    return _S1244;
}

static __device__ Facets Facets_x24init_0(float3  h_4, float3  coat_h_3)
{
    Facets _S1245;
    (&_S1245)->h = h_4;
    (&_S1245)->coat_h = coat_h_3;
    return _S1245;
}

static __device__ float unshared_0(float x_23)
{
    return x_23;
}

__device__ float3  sampleGGXVNDF(float3  Ve_0, float alpha_5, float U1_0, float U2_0)
{
    float3  _S1246 = make_float3 (alpha_5 * Ve_0.x, alpha_5 * Ve_0.y, Ve_0.z);
    float3  _S1247 = ((((_S1246)) * make_float3(rnorm3df(((_S1246)).x, ((_S1246)).y, ((_S1246)).z))));
    float _S1248 = _S1247.x;
    float _S1249 = _S1247.y;
    float _S1250 = _S1248 * _S1248 + _S1249 * _S1249;
    float3  _S1251 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S1252 = make_float3 (- _S1249, _S1248, 0.0f);
    float _S1253 = (rsqrtf((_S1250)));
    float3  _S1254 = _S1252 * make_float3 (_S1253);
    bool _S1255 = _S1250 > 0.0f;
    float3  _S1256 = _slang_select(_S1255, _S1254,_S1251);
    float3  _S1257 = cross_0(_S1247, _S1256);
    float _S1258 = (F32_sqrt((U1_0)));
    float _S1259 = 6.28318548202514648f * U2_0;
    float _S1260 = _S1258 * (F32_cos((_S1259)));
    float t2_0 = _S1258 * (F32_sin((_S1259)));
    float _S1261 = 0.5f * (1.0f + _S1247.z);
    float t2_1 = (1.0f - _S1261) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S1260 * _S1260)))))) + _S1261 * t2_0;
    float3  _S1262 = make_float3 (_S1260) * _S1256 + make_float3 (t2_1) * _S1257;
    float _S1263 = unshared_0(_S1260);
    float _S1264 = unshared_0(_S1260);
    float3  _S1265 = _S1262 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S1263 * _S1264 - t2_1 * t2_1))))))) * _S1247;
    float3  _S1266 = make_float3 (alpha_5 * _S1265.x, alpha_5 * _S1265.y, (F32_max((0.0f), (_S1265.z))));
    float3  _S1267 = ((((_S1266)) * make_float3(rnorm3df(((_S1266)).x, ((_S1266)).y, ((_S1266)).z))));
    return _S1267;
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_8, float3  n_i_10, float alpha_6, AnisotropicFrame frame_4, uint * random_state_7, uint first_2)
{
    float2  _S1268 = drawPair(*random_state_7, first_2);
    bool _S1269 = !((frame_4.alphas.x) > 0.0f);
    float3  tangent_2;
    float2  alphas_3;
    if(_S1269)
    {
        float3  a_9 = make_float3 (0.0f, 1.0f, 0.0f);
        bool _S1270 = (F32_abs((dot_0(n_i_10, a_9)))) > 0.9999847412109375f;
        if(_S1270)
        {
            float3  _S1271 = make_float3 (1.0f, 0.0f, 0.0f);
            tangent_2 = _S1271;
        }
        else
        {
            tangent_2 = a_9;
        }
        float3  _S1272 = cross_0(n_i_10, tangent_2);
        float3  _S1273 = ((((_S1272)) * make_float3(rnorm3df(((_S1272)).x, ((_S1272)).y, ((_S1272)).z))));
        float2  _S1274 = make_float2 (alpha_6);
        tangent_2 = _S1273;
        alphas_3 = _S1274;
    }
    else
    {
        tangent_2 = frame_4.tangent;
        alphas_3 = frame_4.alphas;
    }
    float3  _S1275 = anisotropicLocal(v_8, tangent_2, n_i_10);
    float _S1276 = alphas_3.x;
    float _S1277 = alphas_3.y;
    float3  _S1278 = sampleGGXVNDF(make_float3 (_S1276 * _S1275.x, _S1277 * _S1275.y, _S1275.z), 1.0f, _S1268.x, _S1268.y);
    float3  _S1279 = make_float3 (_S1276 * _S1278.x, _S1277 * _S1278.y, _S1278.z);
    float3  _S1280 = ((((_S1279)) * make_float3(rnorm3df(((_S1279)).x, ((_S1279)).y, ((_S1279)).z))));
    return make_float3 (_S1280.x) * tangent_2 + make_float3 (_S1280.y) * cross_0(n_i_10, tangent_2) + make_float3 (_S1280.z) * n_i_10;
}

__device__ __forceinline__ float3  coatHalf(float3  v_9, CoatFrame coat_frame_4, uint random_state_8)
{
    bool _S1281 = !((dot_0(coat_frame_4.normal, v_9)) > 0.0f);
    if(_S1281)
    {
        return make_float3 (0.0f);
    }
    uint state_2 = random_state_8;
    float3  _S1282 = sampleHalfVector(v_9, coat_frame_4.normal, coat_frame_4.alpha, AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f)), &state_2, 1U);
    return _S1282;
}

__device__ __forceinline__ Facets drawFacets(float3  in_dir_6, float3  n_11, BSDFMaterial material_21, uint random_state_9)
{
    float3  _S1283 = negate_0(in_dir_6);
    float _S1284 = sign_0(dot_0(n_11, _S1283));
    float3  _S1285 = n_11 * make_float3 (_S1284);
    uint state_3 = random_state_9;
    float _S1286 = material_21.roughness;
    float _S1287 = _S1286 * _S1286;
    AnisotropicFrame _S1288 = anisotropicFrame(material_21, _S1285);
    float3  _S1289 = sampleHalfVector(_S1283, _S1285, _S1287, _S1288, &state_3, 0U);
    CoatFrame _S1290 = coatFrame(material_21, _S1285);
    float3  _S1291 = coatHalf(_S1283, _S1290, random_state_9);
    return Facets_x24init_0(_S1289, _S1291);
}

__device__ bool neeDecision(BSDFMaterial material_22, float n_dot_v_2, float eta_i_5, float eta_o_4)
{
    float _S1292 = fresnel((F32_abs((n_dot_v_2))), eta_i_5, eta_o_4);
    float3  _S1293 = mix_0(make_float3 (_S1292), material_22.albedo, material_22.metallic);
    float _S1294 = rgb_to_greyscale(_S1293);
    float _S1295 = (F32_max(((1.0f - _S1294) * (1.0f - material_22.metallic) * (1.0f - material_22.transmission)), (0.0f)));
    bool _S1296 = _S1295 > 0.03999999910593033f;
    bool _S1297;
    if(_S1296)
    {
        _S1297 = true;
    }
    else
    {
        _S1297 = (material_22.roughness) > 0.10000000149011612f;
    }
    return _S1297;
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
    MediumSides _S1298;
    (&_S1298)->behind = *behind_1;
    (&_S1298)->front = *front_0;
    (&_S1298)->fillings = fillings_1;
    (&_S1298)->face = face_1;
    return _S1298;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_7, FKMedium * medium_0, uint filling_0, float3  dir_14, FKMedium * outside_0)
{
    float3  _S1299 = surface_7->geometry_n;
    MediumSides _S1300 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_7->geometry_n);
    MediumSides sides_0 = _S1300;
    bool _S1301 = surface_7->encloses;
    if(_S1301)
    {
        (&sides_0)->behind = surface_7->volume;
        *&((&(&sides_0)->fillings)->x) = surface_7->fills;
        bool _S1302 = (dot_0(dir_14, _S1299)) > 0.0f;
        if(_S1302)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_8, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_15, uint depth_3, uint lobe_3, float length_3, float width_2, FKHit * own_3, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1303 = surface_8->geometry_n;
    ShadowContext _S1304 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_8->geometry_n, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
    bool _S1305 = surface_8->encloses;
    ShadowContext context_4;
    if(_S1305)
    {
        FKSurface faced_1 = *surface_8;
        float3  _S1306 = - _S1303;
        float3  _S1307 = _slang_select(turned_0, _S1306,_S1303);
        (&faced_1)->geometry_n = _S1307;
        FKMedium _S1308 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1309 = faced_1;
        FKMedium _S1310 = _S1308;
        MediumSides _S1311 = mediumSides_0(&_S1309, &_S1310, filling_1, dir_15, outside_1);
        ShadowContext _S1312 = ShadowContext_x24init_0(_S1311.behind.extinction, _S1311.front.extinction, _S1311.fillings, _S1303, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
        if(turned_0)
        {
            uint2  _S1313 = _S1311.fillings;
            ShadowContext _S1314 = ShadowContext_x24init_0(_S1311.front.extinction, _S1311.behind.extinction, uint2 {_S1313.y, _S1313.x}, _S1303, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
            context_4 = _S1314;
        }
        else
        {
            context_4 = _S1312;
        }
    }
    else
    {
        context_4 = _S1304;
    }
    return context_4;
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_7, TreeSample * light_2, float3  smooth_n_5, float3  geometry_n_3, BSDFMaterial * material_23, float eta_i_6, float eta_o_5, bool competing_1, Facets * facets_3)
{
    float3  _S1315 = light_2->dir;
    bool _S1316 = (dot_0(geometry_n_3, - in_dir_7) * dot_0(geometry_n_3, light_2->dir)) <= 0.0f;
    FixedArray<float3 , 6>  throughputs_1;
    FixedArray<float, 6>  pdfs_4;
    BSDF(in_dir_7, _S1315, smooth_n_5, *material_23, eta_i_6, eta_o_5, _S1316, *facets_3, &throughputs_1, &pdfs_4);
    bool _S1317;
    if(competing_1)
    {
        _S1317 = (light_2->density) != 0.0f;
    }
    else
    {
        _S1317 = false;
    }
    float3  _S1318 = make_float3 (0.0f);
    uint i_24 = 0U;
    float3  f_7 = _S1318;
    for(;;)
    {
        if(i_24 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1319 = (pdfs_4[i_24]) > 0.0f;
        if(_S1319)
        {
            float3  f_8;
            if(_S1317)
            {
                float _S1320 = light_2->density;
                float _S1321 = pdfs_4[i_24] / light_2->density;
                float3  f_9 = f_7 + throughputs_1[i_24] * make_float3 (pdfs_4[i_24]) / make_float3 (_S1320 * (1.0f + _S1321 * _S1321));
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
    float3  _S1322 = f_7 * light_2->radiance;
    float3  _S1323 = _S1322 * make_float3 (light_2->density);
    float3  _S1324 = _slang_select(_S1317, _S1323,_S1322);
    return _S1324;
}

__device__ float3  skyBSDF(float3  in_dir_8, float3  dir_16, FKSurface surface_9, BSDFMaterial material_24, float2  eta_3, bool is_inside_4, Facets facets_4, float pdf_5)
{
    FKSurface _S1325 = surface_9;
    BSDFMaterial _S1326 = material_24;
    Facets _S1327 = facets_4;
    FixedArray<float3 , 6>  terms_3;
    FixedArray<float, 6>  pdfs_5;
    float3  _S1328 = skyLobes_0(in_dir_8, dir_16, &_S1325, &_S1326, eta_3, is_inside_4, &_S1327, pdf_5, &terms_3, &pdfs_5);
    return _S1328;
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_2, uint random_state_10, bool refracted_6, uint lobe_4, float pdf_6)
{
    SampleBSDF _S1329;
    (&_S1329)->unit_direction = unit_direction_1;
    (&_S1329)->throughput = throughput_2;
    (&_S1329)->random_state = random_state_10;
    (&_S1329)->refracted = refracted_6;
    (&_S1329)->lobe = lobe_4;
    (&_S1329)->pdf = pdf_6;
    return _S1329;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_10, float3  n_i_11, float n_i_dot_v_3, BSDFMaterial material_25, Weights w_14, uint random_state_11)
{
    float2  _S1330 = drawPair(random_state_11, 3U);
    float _S1331 = _S1330.x;
    float _S1332 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1331 * _S1331))))));
    float _S1333 = 6.28318548202514648f * _S1330.y;
    float3  _S1334 = tangentToWorld(make_float3 (_S1332 * (F32_cos((_S1333))), _S1331, _S1332 * (F32_sin((_S1333)))), n_i_11);
    float3  _S1335 = _S1334 + v_10;
    float3  _S1336 = ((((_S1335)) * make_float3(rnorm3df(((_S1335)).x, ((_S1335)).y, ((_S1335)).z))));
    float3  _S1337 = sheenVelvetBSDF(_S1334, v_10, _S1336, n_i_11, material_25, w_14);
    float _S1338 = sheenVelvetPDF(_S1331, n_i_dot_v_3, w_14);
    return SampleBSDF_x24init_0(_S1334, _S1337, random_state_11, false, 4U, _S1338);
}

__device__ __forceinline__ SampleBSDF coatSample(float3  in_dir_9, float3  v_11, float3  coat_h_4, CoatFrame coat_frame_5, Weights w_15, uint random_state_12)
{
    float3  _S1339 = reflect_0(in_dir_9, coat_h_4);
    float3  _S1340 = ((((_S1339)) * make_float3(rnorm3df(((_S1339)).x, ((_S1339)).y, ((_S1339)).z))));
    float3  _S1341 = coatBSDF(w_15);
    float _S1342 = coatPDF(v_11, coat_h_4, coat_frame_5, w_15);
    return SampleBSDF_x24init_0(_S1340, _S1341, random_state_12, false, 5U, _S1342);
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1343 = (F32_sqrt((random_1_0)));
    float _S1344 = 6.28318548202514648f * random_2_0;
    float _S1345 = _S1343 * (F32_cos((_S1344)));
    float _S1346 = _S1343 * (F32_sin((_S1344)));
    float _S1347 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1345 * _S1345 - _S1346 * _S1346))))));
    return make_float3 (_S1345, _S1347, _S1346);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_3, float3  n_i_12, float n_i_dot_v_4, BSDFMaterial material_26, Weights w_16, uint random_state_13)
{
    float2  _S1348 = drawPair(random_state_13, 3U);
    float3  _S1349 = sampleCosWeightedHemisphere(_S1348.x, _S1348.y);
    bool _S1350 = u_3 < (w_16.p_diffuse * w_16.translucent_share);
    float _S1351 = _S1349.y;
    float _S1352 = - _S1351;
    float _S1353 = _slang_select(_S1350, _S1352,_S1351);
    float3  _S1354 = tangentToWorld(make_float3 (_S1349.x, _S1353, _S1349.z), n_i_12);
    float3  _S1355 = diffuseBSDF(_S1354, n_i_12, material_26, w_16);
    float _S1356 = diffusePDF(_S1353, n_i_dot_v_4, material_26, w_16);
    return SampleBSDF_x24init_0(_S1354, _S1355, random_state_13, _S1350, 0U, _S1356);
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_13, ToonProfile profile_3, Weights w_17, uint random_state_14)
{
    float2  _S1357 = drawPair(random_state_14, 3U);
    float _S1358 = _S1357.x * profile_3.norm / 6.28318548202514648f;
    float core_0;
    if(profile_3.glossy)
    {
        float _S1359 = (F32_acos((clamp_0(1.0f - _S1358, -1.0f, 1.0f))));
        core_0 = _S1359;
    }
    else
    {
        float _S1360 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1358)))), (1.0f))))));
        core_0 = _S1360;
    }
    float _S1361 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1362 = core_0 < (profile_3.a);
    float _S1363 = _slang_select(_S1362, core_0,_S1361);
    float t_11 = _S1363;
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
        float _S1364 = toonP(t_11, profile_3.a, profile_3.s);
        float _S1365 = _S1364 * (F32_sin((t_11)));
        float _S1366 = (F32_cos((t_11)));
        float _S1367 = _slang_select(profile_3.glossy, 1.0f,_S1366);
        float _S1368 = _S1365 * _S1367;
        float _S1369 = toonIntegral(t_11, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1370 = (_S1369 - _S1358) / _S1368;
        bool _S1371 = _S1368 > 0.0f;
        float _S1372 = _slang_select(_S1371, _S1370,0.0f);
        float _S1373 = clamp_0(t_11 - _S1372, 0.0f, profile_3.b);
        int k_3 = k_2 + int(1);
        t_11 = _S1373;
        k_2 = k_3;
    }
    float _S1374 = 6.28318548202514648f * _S1357.y;
    float _S1375 = (F32_sin((t_11)));
    float3  _S1376 = tangentToWorld(make_float3 (_S1375 * (F32_cos((_S1374))), (F32_cos((t_11))), _S1375 * (F32_sin((_S1374)))), profile_3.axis);
    float3  _S1377 = toonBSDF(_S1376, n_i_13, profile_3, w_17);
    bool _S1378 = (dot_0(n_i_13, _S1376)) < 0.0f;
    float _S1379 = toonPDF(_S1376, n_i_13, profile_3, w_17);
    return SampleBSDF_x24init_0(_S1376, _S1377, random_state_14, _S1378, 6U, _S1379);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_2, float3  n_i_14, float alpha_7, AnisotropicFrame frame_5, BSDFMaterial material_27, Weights w_18, float pdf_h_2, float eta_i_7, float eta_o_6, uint random_state_15)
{
    float _S1380 = maskingG1(w_18.refracted, n_i_14, -1.0f, alpha_7, frame_5);
    float3  _S1381 = refractBSDF(_S1380, material_27, w_18);
    float _S1382 = refractPDF(dot_0(w_18.refracted, ggx_n_2), pdf_h_2, w_18, eta_i_7, eta_o_6);
    return SampleBSDF_x24init_0(w_18.refracted, _S1381, random_state_15, true, 1U, _S1382);
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_10, float3  ggx_n_3, float3  n_i_15, float alpha_8, AnisotropicFrame frame_6, Weights w_19, float pdf_h_3, uint random_state_16)
{
    float3  _S1383 = reflect_0(in_dir_10, ggx_n_3);
    float3  _S1384 = ((((_S1383)) * make_float3(rnorm3df(((_S1383)).x, ((_S1383)).y, ((_S1383)).z))));
    float _S1385 = maskingG1(_S1384, n_i_15, 1.0f, alpha_8, frame_6);
    float3  _S1386 = reflectBSDF(_S1385, w_19);
    float _S1387 = reflectPDF(pdf_h_3, w_19);
    return SampleBSDF_x24init_0(_S1384, _S1386, random_state_16, false, 2U, _S1387);
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_11, float3  n_12, BSDFMaterial material_28, float eta_i_8, float eta_o_7, Facets facets_5, uint random_init_0, float2  screen_space_0)
{
    float3  _S1388 = negate_0(in_dir_11);
    float _S1389 = dot_0(n_12, _S1388);
    float _S1390 = sign_0(_S1389);
    float3  n_i_16 = n_12 * make_float3 (_S1390);
    float _S1391 = (F32_abs((_S1389)));
    float _S1392 = material_28.roughness;
    float _S1393 = _S1392 * _S1392;
    AnisotropicFrame _S1394 = anisotropicFrame(material_28, n_i_16);
    SheenProfile _S1395 = sheenProfile(_S1388, n_i_16, material_28);
    CoatFrame _S1396 = coatFrame(material_28, n_i_16);
    float3  _S1397 = coatSeries(_S1396, material_28);
    Weights _S1398 = lobeWeights(in_dir_11, _S1388, n_i_16, facets_5.h, facets_5.coat_h, facets_5.h, facets_5.coat_h, _S1394, _S1395, _S1396, _S1397, material_28, eta_i_8, eta_o_7);
    Random _S1399 = draw(random_init_0, 2U);
    bool _S1400 = (_S1399.value) < (_S1398.p_sheen_velvet);
    if(_S1400)
    {
        SampleBSDF _S1401 = sheenVelvetSample(_S1388, n_i_16, _S1391, material_28, _S1398, _S1399.state);
        return _S1401;
    }
    float _S1402 = _S1399.value - _S1398.p_sheen_velvet;
    bool _S1403 = _S1402 < (_S1398.p_coat);
    if(_S1403)
    {
        SampleBSDF _S1404 = coatSample(in_dir_11, _S1388, facets_5.coat_h, _S1396, _S1398, _S1399.state);
        return _S1404;
    }
    float _S1405 = _S1402 - _S1398.p_coat;
    bool _S1406 = _S1405 < (_S1398.p_diffuse);
    if(_S1406)
    {
        SampleBSDF _S1407 = diffuseSample(_S1405, n_i_16, _S1391, material_28, _S1398, _S1399.state);
        return _S1407;
    }
    bool _S1408 = _S1405 < (_S1398.p_diffuse + _S1398.p_toon);
    if(_S1408)
    {
        ToonProfile _S1409 = toonProfile(_S1388, n_i_16, material_28);
        SampleBSDF _S1410 = toonSample(n_i_16, _S1409, _S1398, _S1399.state);
        return _S1410;
    }
    float _S1411 = vndfPDF(_S1388, facets_5.h, n_i_16, _S1391, _S1393, _S1394, _S1398.v_dot_h);
    bool _S1412 = (_S1405 - _S1398.p_toon) < (_S1398.p_diffuse + _S1398.p_refract);
    if(_S1412)
    {
        SampleBSDF _S1413 = refractSample(facets_5.h, n_i_16, _S1393, _S1394, material_28, _S1398, _S1411, eta_i_8, eta_o_7, _S1399.state);
        return _S1413;
    }
    SampleBSDF _S1414 = reflectSample(in_dir_11, facets_5.h, n_i_16, _S1393, _S1394, _S1398, _S1411, _S1399.state);
    return _S1414;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_12, float3  out_dir_2, float3  n_13, float eta_i_9, float eta_o_8)
{
    float3  _S1415 = negate_0(in_dir_12);
    float3  _S1416 = negate_0(make_float3 (eta_i_9) * _S1415 + make_float3 (eta_o_8) * out_dir_2);
    float3  _S1417 = ((((_S1416)) * make_float3(rnorm3df(((_S1416)).x, ((_S1416)).y, ((_S1416)).z))));
    float _S1418 = sign_0(dot_0(n_13, _S1415));
    float _S1419 = sign_0(dot_0(_S1416, n_13 * make_float3 (_S1418)));
    return _S1417 * make_float3 (_S1419);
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
    bool _S1420;
    bool _S1421;
    bool _S1422;
    bool scatter_2;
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
    int _S1423;
    Shift ended_0;
    float density_4;
    float spread_2;
    float width_4;
    float sky_pdf_2;
    uint b_8;
    float spread_3;
    float width_5;
    float3  _S1424 = make_float3 (0.0f);
    Shift _S1425 = Shift_x24init_0(_S1424, 0.0f);
    uint _S1426 = r_8->path;
    uint _S1427 = extractBits_0(r_8->path, 0U, 5U);
    uint _S1428 = extractBits_0(_S1426, 5U, 5U);
    uint _S1429 = extractBits_0(_S1426, 10U, 2U);
    uint _S1430 = extractBits_0(_S1426, 12U, 3U);
    bool passes_0;
    if(replay_2)
    {
        bool _S1431 = _S1430 == 4U;
        uint _S1432 = _slang_select(_S1431, 1U,0U);
        uint _S1433 = _S1427 + _S1432;
        uint _S1434 = (fcptMaxBounces());
        bool _S1435 = _S1430 == 1U;
        if(_S1435)
        {
            passes_0 = true;
        }
        else
        {
            passes_0 = _S1430 == 2U;
        }
        uint _S1436 = _slang_select(passes_0, 1U,0U);
        passes_0 = _S1433 > (_S1434 + _S1436);
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        return _S1425;
    }
    uint _S1437 = _S1428 - 1U;
    bool _S1438 = _S1430 == 3U;
    uint _S1439 = _slang_select(_S1438, 1U,0U);
    uint _S1440 = _S1427 + _S1439;
    bool _S1441 = _S1429 == 0U;
    uint _S1442 = _slang_select(_S1441, _S1440,_S1437);
    FKHit _S1443 = (fcptReservoirHit((*r_8)));
    float3  _S1444 = dom_8->x0;
    float3  _S1445 = dom_8->x1 - dom_8->x0;
    float3  _S1446 = ((((_S1445)) * make_float3(rnorm3df(((_S1445)).x, ((_S1445)).y, ((_S1445)).z))));
    FKRay _S1447 = Ray_x24init_0(dom_8->x1, _S1446);
    FKRay ray_3 = _S1447;
    FKHit hit_4 = dom_8->hit;
    float3  scatter_in_0 = _S1424;
    float3  throughput_4 = make_float3 (1.0f);
    float3  weight_2 = throughput_4;
    float3  glowed_0 = _S1424;
    float3  extinction_in_0 = _S1424;
    float g_in_0 = 0.0f;
    uint filling_2 = 4294967295U;
    float _S1448 = dom_8->spread;
    float _S1449 = dom_8->width;
    float _S1450 = length_0(_S1445);
    NEEVertex _S1451 = NEEVertex_x24init_0(true, 0.0f, _S1424, _S1424, _S1424);
    NEEVertex nee_vertex_1 = _S1451;
    Vertex _S1452 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    Vertex prev_1 = _S1452;
    Reservoir _S1453 = (Reservoir{});
    Reservoir chain_1 = _S1453;
    uint _S1454 = r_8->seed;
    (&chain_1)->seed = r_8->seed;
    uint _S1455 = extractBits_0(_S1426, 24U, 8U);
    uint _S1456 = insertBits_0(0U, _S1455, 24U, 8U);
    (&chain_1)->path = _S1456;
    (&ray_3)->origin = _S1444;
    (&hit_4)->distance = _S1450;
    FKMedium _S1457 = (fcptCameraMedium(((&ray_3)->unit_direction), ((&hit_4)->distance), (&filling_2)));
    uint _S1458 = filling_2;
    bool _S1459 = (fcptVaryingUsed());
    uint _S1460 = _slang_select(_S1459, _S1458,4294967295U);
    filling_2 = _S1460;
    scatter_in_0 = _S1457.scatter;
    extinction_in_0 = _S1457.extinction;
    g_in_0 = _S1457.g;
    Reservoir _S1461 = chain_1;
    uint _S1462 = filling_2;
    for(;;)
    {
        bool _S1463 = (fcptVaryingUsed());
        if(_S1463)
        {
            passes_0 = _S1462 != 4294967295U;
        }
        else
        {
            passes_0 = false;
        }
        if(passes_0)
        {
            float _S1464 = (fcptMajorant((_S1462)));
            turned_1 = _S1464 > 0.0f;
        }
        else
        {
            turned_1 = any_1(scatter_in_0 > make_float3 (0.0f));
        }
        if(replay_2)
        {
            is_inside_5 = 4294967295U == _S1442;
        }
        else
        {
            is_inside_5 = false;
        }
        if(is_inside_5)
        {
            is_inside_5 = _S1429 == 1U;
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
            ended_0 = _S1425;
            sky_pdf_1 = 0.0f;
            spread_1 = _S1448;
            width_3 = _S1449;
            density_3 = 1.0f;
            throughput_3 = throughput_4;
            b_7 = 4294967295U;
            passes_0 = true;
            break;
        }
        bool _S1465 = (&prev_1)->rough;
        if(_S1465)
        {
            is_inside_5 = !turned_1;
        }
        else
        {
            is_inside_5 = false;
        }
        (&prev_1)->rough = is_inside_5;
        uint _S1466 = stream(_S1454, 384U);
        uint tracking_0 = _S1466;
        weight_2 = throughput_4;
        glowed_0 = _S1424;
        b_7 = 4294967295U;
        spectral_weight_1 = throughput_4;
        density_3 = 1.0f;
        spread_1 = _S1448;
        width_3 = _S1449;
        sky_pdf_1 = 0.0f;
        for(;;)
        {
            if(((&hit_4)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S1423 = int(1);
                break;
            }
            float _S1467 = (&hit_4)->distance;
            if(passes_0)
            {
                float3  _S1468 = (&ray_3)->origin;
                float3  _S1469 = (&ray_3)->unit_direction;
                float _S1470 = (&hit_4)->distance;
                bool _S1471 = b_7 == 4294967295U;
                uint _S1472 = _slang_select(_S1471, 0U,b_7);
                uint _S1473 = (&prev_1)->lobe;
                uint _S1474 = _slang_select(_S1471, 3U,_S1473);
                float _S1475 = (fcptTrackMedium((_S1462), (_S1468), (_S1469), (_S1470), (&tracking_0), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1472), (_S1474), (_S1471)));
                wavelength_9 = _S1475;
            }
            else
            {
                if(turned_1)
                {
                    uint _S1476 = noiseAddress(_S1454, b_7);
                    Random _S1477 = draw(_S1476, 10U);
                    float _S1478 = 3.0f * _S1477.value;
                    uint _S1479 = (U32_min((uint(_S1478)), (2U)));
                    float _S1480 = - (F32_log((1.0f - (_S1478 - float(_S1479))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S1479);
                    wavelength_9 = _S1480;
                }
                else
                {
                    wavelength_9 = _S1467;
                }
            }
            bool _S1481 = !(wavelength_9 < ((&hit_4)->distance));
            if(_S1481)
            {
                _S1423 = int(1);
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
                uint _S1482 = b_7 + 1U;
                uint _S1483 = (fcptMaxBounces());
                viewed_0 = _S1482 <= _S1483;
            }
            else
            {
                viewed_0 = false;
            }
            if(viewed_0)
            {
                float3  _S1484 = pathColor(spectral_weight_1 * glowed_0, throughput_4, 0.0f);
                float3  _S1485 = _S1484 / make_float3 (density_3);
                float3  _S1486 = sel_8->glow + _S1485;
                sel_8->glow = _S1486;
            }
            else
            {
            }
            glowed_0 = _S1424;
            uint b_9 = b_7 + 1U;
            uint _S1487 = (fcptMaxBounces());
            bool _S1488 = b_9 > _S1487;
            if(_S1488)
            {
                _S1423 = int(0);
                ended_0 = _S1425;
                wavelength_9 = spread_1;
                threshold_0 = width_3;
                throughput_3 = spectral_weight_1;
                layer_1 = b_9;
                break;
            }
            float3  _S1489 = (&ray_3)->origin + make_float3 (wavelength_9) * (&ray_3)->unit_direction;
            (&ray_3)->origin = _S1489;
            bool _S1490 = !passes_0;
            if(_S1490)
            {
                float3  _S1491 = flightWeight_0(scatter_in_0, extinction_in_0, wavelength_9, true);
                float3  _S1492 = spectral_weight_1 * _S1491;
                throughput_3 = _S1492;
            }
            else
            {
                float3  _S1493 = spectral_weight_1 * weight_2;
                throughput_3 = _S1493;
            }
            uint _S1494 = stream(_S1454, b_9 + 320U);
            tracking_0 = _S1494;
            weight_2 = throughput_4;
            float width_6 = width_3 + spread_1 * wavelength_9;
            float _S1495 = spread_1 + 3.14159274101257324f;
            bool _S1496 = !replay_2;
            if(_S1496)
            {
                _S1420 = true;
            }
            else
            {
                bool _S1497 = b_9 == _S1442;
                if(_S1497)
                {
                    _S1420 = _S1490;
                }
                else
                {
                    _S1420 = false;
                }
            }
            if(_S1420)
            {
                float3  _S1498 = (&ray_3)->origin;
                float3  _S1499 = (&ray_3)->unit_direction;
                float3  _S1500 = (&ray_3)->unit_direction;
                uint _S1501 = noiseAddress(_S1454, b_9);
                float3  _S1502 = extinction_in_0;
                float3  _S1503 = extinction_in_0;
                uint2  _S1504 = make_uint2 (_S1462);
                float3  _S1505 = (&ray_3)->unit_direction;
                uint _S1506 = arrivalLobe_0(b_9, (&prev_1)->lobe);
                FKHit _S1507 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1508 = _S1507;
                ShadowContext _S1509 = ShadowContext_x24init_0(_S1502, _S1503, _S1504, _S1505, b_9, _S1506, false, wavelength_9, width_6, &_S1508, false);
                ShadowContext _S1510 = _S1509;
                TreeSample _S1511 = sampleLightTree_0(_S1498, _S1499, _S1500, 0.0f, true, _S1501, &_S1510);
                float _S1512 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S1511.dir));
                uint _S1513 = (fcptMaxBounces());
                bool _S1514 = b_9 < _S1513;
                if(_S1514)
                {
                    _S1421 = (_S1511.density) > 0.0f;
                }
                else
                {
                    _S1421 = false;
                }
                float _S1515 = _slang_select(_S1421, _S1512,0.0f);
                float3  _S1516 = throughput_3 * _S1511.radiance;
                float _S1517 = powerHeuristic(_S1511.density, _S1515);
                float3  _S1518 = pathColor(_S1516 * make_float3 (_S1512 * _S1517), throughput_4, 0.0f);
                chain_throughput_1 = _S1518;
            }
            else
            {
                chain_throughput_1 = _S1424;
            }
            if(replay_2)
            {
                _S1421 = b_9 == _S1442;
            }
            else
            {
                _S1421 = false;
            }
            if(_S1421)
            {
                bool _S1519 = _S1429 == 2U;
                if(_S1519)
                {
                    float _S1520 = resamplingTarget(chain_throughput_1);
                    passes_0 = _S1520 > 0.0f;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    Shift _S1521 = Shift_x24init_0(chain_throughput_1, 1.0f);
                    _S1423 = int(0);
                    ended_0 = _S1521;
                    wavelength_9 = _S1495;
                    threshold_0 = width_6;
                    layer_1 = b_9;
                    break;
                }
                _S1423 = int(0);
                ended_0 = _S1425;
                wavelength_9 = _S1495;
                threshold_0 = width_6;
                layer_1 = b_9;
                break;
            }
            if(replay_2)
            {
                uint _S1522 = (fcptMaxBounces());
                _S1422 = b_9 >= _S1522;
            }
            else
            {
                _S1422 = false;
            }
            if(_S1422)
            {
                _S1423 = int(0);
                ended_0 = _S1425;
                wavelength_9 = _S1495;
                threshold_0 = width_6;
                layer_1 = b_9;
                break;
            }
            if(_S1496)
            {
                Reservoir candidate_4 = _S1461;
                uint _S1523 = extractBits_0(_S1461.path, 24U, 8U);
                uint _S1524 = insertBits_0(0U, _S1523, 24U, 8U);
                uint _S1525 = extractBits_0(_S1461.path, 10U, 2U);
                bool _S1526 = _S1525 == 1U;
                if(_S1526)
                {
                    float3  _S1527 = safeDivide(chain_throughput_1, _S1424);
                    (&candidate_4)->radiance = _S1527;
                }
                else
                {
                    uint _S1528 = insertBits_0(_S1524, b_9 + 1U, 5U, 5U);
                    uint _S1529 = insertBits_0(_S1528, 2U, 10U, 2U);
                    (&candidate_4)->path = _S1529;
                }
                Reservoir _S1530 = withEnd(candidate_4, 0U, b_9, chain_throughput_1);
                offer(sel_8, _S1530, chain_throughput_1 * make_float3 (scale_4) / make_float3 (density_3));
                float _S1531 = survivalProbability(abs_0(throughput_3), density_3);
                uint _S1532 = (fcptMaxBounces());
                bool _S1533 = b_9 >= _S1532;
                if(_S1533)
                {
                    scatter_2 = true;
                }
                else
                {
                    bool _S1534 = _S1531 < 1.0f;
                    if(_S1534)
                    {
                        uint _S1535 = noiseAddress(_S1454, b_9);
                        Random _S1536 = draw(_S1535, 8U);
                        scatter_2 = _S1531 < (_S1536.value);
                    }
                    else
                    {
                        scatter_2 = false;
                    }
                }
                if(scatter_2)
                {
                    _S1423 = int(0);
                    ended_0 = _S1425;
                    wavelength_9 = _S1495;
                    threshold_0 = width_6;
                    layer_1 = b_9;
                    break;
                }
                float _S1537 = density_3 * _S1531;
                density_3 = _S1537;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S1538 = noiseAddress(_S1454, b_9);
            float3  _S1539 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S1538, &phase_pdf_0);
            (&ray_3)->unit_direction = _S1539;
            NEEVertex _S1540 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_3)->origin, _S1424, (&ray_3)->origin);
            nee_vertex_1 = _S1540;
            Vertex _S1541 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_1 = _S1541;
            float _S1542 = (&prev_1)->pdf;
            FKRay _S1543 = ray_3;
            FKHit _S1544 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S1545 = (fcptTraverseInstanceBVH((_S1543), (true), (4.294967296e+09f), (false), (_S1544), (false)));
            hit_4 = _S1545;
            b_7 = b_9;
            spectral_weight_1 = throughput_3;
            spread_1 = _S1495;
            width_3 = width_6;
            sky_pdf_1 = _S1542;
        }
        if(_S1423 != int(1))
        {
            spread_1 = wavelength_9;
            width_3 = threshold_0;
            b_7 = layer_1;
            passes_0 = true;
            break;
        }
        ended_0 = _S1425;
        throughput_3 = spectral_weight_1;
        passes_0 = false;
        break;
    }
    if(passes_0)
    {
        return ended_0;
    }
    bool _S1546 = b_7 == 4294967295U;
    bool _S1547 = ((&hit_4)->instance_index) == 4294967295U;
    if(_S1547)
    {
        Reservoir _S1548 = chain_1;
        FKRay _S1549 = ray_3;
        Vertex _S1550 = prev_1;
        NEEVertex _S1551 = nee_vertex_1;
        Shift _S1552 = escape_0(r_8, replay_2, _S1442, _S1429, _S1427, _S1430, scale_4, _S1456, &_S1548, _S1424, b_7, &_S1549, throughput_3, density_3, &_S1550, &_S1551, sky_pdf_1, throughput_4, 0.0f, sel_8);
        return _S1552;
    }
    FKHit _S1553 = hit_4;
    uint _S1554 = filling_2;
    float3  _S1555 = scatter_in_0;
    float3  _S1556 = extinction_in_0;
    float3  _S1557 = weight_2;
    float3  _S1558 = glowed_0;
    float3  _S1559 = (&ray_3)->origin + make_float3 (_S1553.distance) * (&ray_3)->unit_direction;
    (&ray_3)->origin = _S1559;
    bool _S1560 = (fcptVaryingUsed());
    if(_S1560)
    {
        passes_0 = _S1554 != 4294967295U;
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        bool _S1561 = !replay_2;
        if(_S1561)
        {
            float3  _S1562 = pathColor(throughput_3 * _S1558, throughput_4, 0.0f);
            float3  _S1563 = _S1562 / make_float3 (density_3);
            float3  _S1564 = sel_8->glow + _S1563;
            sel_8->glow = _S1564;
        }
        else
        {
        }
        float3  _S1565 = throughput_3 * _S1557;
        throughput_3 = _S1565;
    }
    else
    {
        bool _S1566 = any_1(_S1556 > _S1424);
        if(_S1566)
        {
            float3  _S1567 = flightWeight_0(_S1555, _S1556, _S1553.distance, false);
            float3  _S1568 = throughput_3 * _S1567;
            throughput_3 = _S1568;
        }
        else
        {
        }
    }
    float width_7 = width_3 + spread_1 * _S1553.distance;
    float2  _S1569 = dom_8->raster;
    uint _S1570 = b_7 + 1U;
    float2  raster_1 = _S1569;
    b_7 = _S1570;
    layer_1 = 0U;
    width_3 = width_7;
    passes_0 = false;
    wavelength_9 = 0.0f;
    threshold_0 = 0.0f;
    turned_1 = false;
    is_inside_5 = false;
    spectral_weight_1 = throughput_4;
    chain_throughput_1 = _S1424;
    float3  reconnection_0 = _S1424;
    viewed_0 = _S1546;
    for(;;)
    {
        float2  _S1571 = make_float2 (-1.0f);
        bool _S1572 = ((&hit_4)->is_point_light) == 1U;
        if(replay_2)
        {
            _S1420 = _S1429 == 1U;
        }
        else
        {
            _S1420 = false;
        }
        if(_S1420)
        {
            _S1421 = b_7 == _S1428;
        }
        else
        {
            _S1421 = false;
        }
        if(_S1421)
        {
            bool _S1573 = ((&hit_4)->instance_index) != (_S1443.instance_index);
            if(_S1573)
            {
                _S1422 = true;
            }
            else
            {
                _S1422 = ((&hit_4)->triangle_index) != (_S1443.triangle_index);
            }
        }
        else
        {
            _S1422 = false;
        }
        if(_S1422)
        {
            return _S1425;
        }
        FKMedium _S1574 = Medium_x24init_0(_S1424, _S1424, 0.0f);
        BSDFMaterial _S1575 = Material_x24init_0(_S1424, _S1424, 0.0f, 0.0f, 0.0f, 0.0f, _S1424, throughput_4, 1.0f, _S1424, _S1424, 0.5f, 0.0f, 0.0f, _S1424, 0.0f, _S1424, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, throughput_4, _S1424);
        FKMedium _S1576 = _S1574;
        FKSurface _S1577 = Surface_x24init_0(_S1424, _S1424, 0.0f, &_S1575, false, 0U, 1.0f, false, &_S1576, 4294967295U, _S1424);
        FKSurface surface_11 = _S1577;
        bool _S1578 = !_S1572;
        bool is_inside_6;
        float3  throughput_5;
        float3  front_n_0;
        float geometry_density_0;
        if(_S1578)
        {
            uint _S1579 = noiseAddress(_S1454, b_7);
            uint _S1580 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            FKSurface _S1581 = (fcptSurfaceAtPath((hit_4), ((&ray_3)->origin), (_S1579), (width_3), (layer_1), (b_7), (_S1580), ((&ray_3)->unit_direction), (raster_1)));
            surface_11 = _S1581;
            float3  _S1582 = (&(&surface_11)->material)->emissive;
            float3  _S1583 = _slang_select(passes_0, _S1424,_S1582);
            (&(&surface_11)->material)->emissive = _S1583;
            uint _S1584 = noiseAddress(_S1454, b_7);
            Random _S1585 = draw(_S1584, 9U);
            FKSurface _S1586 = surface_11;
            FKSurface _S1587 = uncovered_0(&_S1586, _S1585.value);
            surface_11 = _S1587;
            float3  _S1588 = (&surface_11)->smooth_n;
            float _S1589 = facingSign((&(&surface_11)->material)->transmission, (&surface_11)->geometry_n, (&ray_3)->unit_direction);
            bool _S1590 = _S1589 < 0.0f;
            bool _S1591 = ((&(&surface_11)->material)->transmission) > 0.0f;
            if(_S1591)
            {
                bool _S1592 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                scatter_2 = _S1592;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1593 = surface_11;
            FKSurface _S1594 = facingRay_0(&_S1593, (&ray_3)->unit_direction);
            surface_11 = _S1594;
            if(passes_0)
            {
                bool _S1595 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                is_inside_6 = _S1595;
            }
            else
            {
                is_inside_6 = scatter_2;
            }
            if(is_inside_6)
            {
                float _S1596 = (&hit_4)->distance;
                float3  _S1597 = (&(&surface_11)->material)->absorption;
                float _S1598 = upsample((&(&surface_11)->material)->absorption, wavelength_9);
                float3  _S1599 = make_float3 (_S1598);
                bool _S1600 = wavelength_9 > 0.0f;
                float3  _S1601 = _slang_select(_S1600, _S1599,_S1597);
                float3  _S1602 = beerLambert(_S1596, _S1601);
                float3  _S1603 = throughput_3 * _S1602;
                throughput_5 = _S1603;
            }
            else
            {
                throughput_5 = throughput_3;
            }
            bool _S1604 = !(&surface_11)->skip;
            float geometry_density_1 = (F32_abs((dot_0((&surface_11)->geometry_n, (&ray_3)->unit_direction)))) / ((&hit_4)->distance * (&hit_4)->distance);
            bool _S1605 = b_7 == _S1570;
            if(_S1605)
            {
                float _S1606 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1606;
            }
            else
            {
                geometry_density_0 = threshold_0;
            }
            float _S1607 = geometry_density_0;
            scatter_2 = _S1604;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S1607;
            front_n_0 = _S1588;
            turned_1 = _S1590;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            throughput_5 = throughput_3;
            front_n_0 = _S1424;
            is_inside_6 = is_inside_5;
        }
        bool _S1608;
        if(scatter_2)
        {
            _S1608 = (&prev_1)->rough;
        }
        else
        {
            _S1608 = false;
        }
        bool _S1609;
        if(_S1608)
        {
            _S1609 = ((&prev_1)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S1609 = false;
        }
        float _S1610 = dot_0((&surface_11)->smooth_n, - (&ray_3)->unit_direction);
        bool _S1611 = (fcptDispersionUsed());
        bool _S1612;
        if(_S1611)
        {
            _S1612 = wavelength_9 == 0.0f;
        }
        else
        {
            _S1612 = false;
        }
        bool _S1613;
        if(_S1612)
        {
            _S1613 = scatter_2;
        }
        else
        {
            _S1613 = false;
        }
        bool _S1614;
        if(_S1613)
        {
            bool _S1615 = dispersive((&surface_11)->material);
            _S1614 = _S1615;
        }
        else
        {
            _S1614 = false;
        }
        float3  throughput_6;
        if(_S1614)
        {
            uint _S1616 = stream(_S1454, 512U);
            Random _S1617 = pcg(_S1616);
            uint _S1618 = extractBits_0(_S1426, 25U, 7U);
            float _S1619 = (float(_S1618) + _S1617.value) / 128.0f;
            uint _S1620 = extractBits_0(_S1426, 24U, 1U);
            bool _S1621 = _S1620 == 1U;
            float _S1622 = _slang_select(_S1621, _S1619,_S1617.value);
            float2  _S1623 = sampleWavelength(_S1622);
            float wavelength_10 = _S1623.x;
            float3  _S1624 = wavelengthWeights(wavelength_10);
            float3  _S1625 = _S1624 / make_float3 (_S1623.y);
            float _S1626 = upsample(throughput_5, wavelength_10);
            float3  _S1627 = make_float3 (_S1626);
            float _S1628 = upsample(scatter_in_0, wavelength_10);
            float3  _S1629 = make_float3 (_S1628);
            scatter_in_0 = _S1629;
            float _S1630 = upsample(extinction_in_0, wavelength_10);
            float3  _S1631 = make_float3 (_S1630);
            extinction_in_0 = _S1631;
            wavelength_9 = wavelength_10;
            throughput_6 = _S1627;
            spectral_weight_1 = _S1625;
        }
        else
        {
            throughput_6 = throughput_5;
        }
        BSDFMaterial _S1632 = pathMaterial((&surface_11)->material, wavelength_9);
        bool _S1633 = (fcptHairUsed());
        bool _S1634;
        if(_S1633)
        {
            _S1634 = (dot_0((&surface_11)->hair, (&surface_11)->hair)) > 0.0f;
        }
        else
        {
            _S1634 = false;
        }
        bool _S1635;
        if(_S1634)
        {
            _S1635 = true;
        }
        else
        {
            BSDFMaterial _S1636 = _S1632;
            bool _S1637 = isTranslucent_0(&_S1636);
            _S1635 = _S1637;
        }
        bool _S1638;
        if(_S1635)
        {
            _S1638 = true;
        }
        else
        {
            bool _S1639 = (_S1632.transmission) > 0.0f;
            if(_S1639)
            {
                uint _S1640 = (fcptLayers((hit_4)));
                _S1638 = _S1640 == 1U;
            }
            else
            {
                _S1638 = false;
            }
        }
        float2  _S1641 = wavelengthEta(_S1632, _S1610, wavelength_9);
        Facets facets_6;
        if(_S1634)
        {
            facets_6 = Facets_x24init_0(_S1424, _S1424);
        }
        else
        {
            Facets _S1642 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, _S1632, (&surface_11)->random_state);
            facets_6 = _S1642;
        }
        bool _S1643;
        if(scatter_2)
        {
            uint _S1644 = (fcptMaxBounces());
            _S1643 = b_7 <= _S1644;
        }
        else
        {
            _S1643 = false;
        }
        bool _S1645;
        if(_S1643)
        {
            bool _S1646 = neeDecision(_S1632, _S1610, _S1641.x, _S1641.y);
            _S1645 = _S1646;
        }
        else
        {
            _S1645 = false;
        }
        bool _S1647;
        if(passes_0)
        {
            _S1647 = true;
        }
        else
        {
            _S1647 = layer_1 != 0U;
        }
        bool nee_0;
        if(_S1647)
        {
            nee_0 = false;
        }
        else
        {
            nee_0 = _S1645;
        }
        float3  _S1648 = emitted_0(_S1632.emissive, (&ray_3)->unit_direction, front_n_0);
        float3  emission_0;
        if(_S1572)
        {
            float3  _S1649 = (fcptCalculatePointLightContrib(((&hit_4)->instance_index)));
            emission_0 = _S1649;
        }
        else
        {
            emission_0 = _S1648;
        }
        bool _S1650 = !replay_2;
        bool _S1651;
        if(_S1650)
        {
            _S1651 = true;
        }
        else
        {
            _S1651 = b_7 >= _S1442;
        }
        bool _S1652;
        if(_S1651)
        {
            float _S1653 = rgb_to_greyscale(emission_0);
            _S1652 = _S1653 > 0.0f;
        }
        else
        {
            _S1652 = false;
        }
        float3  emission_1;
        if(_S1652)
        {
            NEEVertex _S1654 = nee_vertex_1;
            FKHit _S1655 = hit_4;
            float _S1656 = emissionWeight_0(&_S1654, &_S1655, (&ray_3)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1656);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1657;
        if(replay_2)
        {
            _S1657 = _S1429 == 1U;
        }
        else
        {
            _S1657 = false;
        }
        bool _S1658;
        if(_S1657)
        {
            _S1658 = b_7 > _S1428;
        }
        else
        {
            _S1658 = false;
        }
        bool _S1659;
        if(_S1658)
        {
            _S1659 = b_7 == _S1427;
        }
        else
        {
            _S1659 = false;
        }
        bool _S1660;
        if(_S1659)
        {
            bool _S1661 = _S1430 == 1U;
            if(_S1661)
            {
                _S1660 = true;
            }
            else
            {
                _S1660 = _S1430 == 2U;
            }
        }
        else
        {
            _S1660 = false;
        }
        if(_S1660)
        {
            bool _S1662 = _S1572 != (_S1430 == 2U);
            if(_S1662)
            {
                return _S1425;
            }
            float3  _S1663 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_9);
            return Shift_x24init_0(_S1663 / make_float3 (r_8->jac), density_3 / r_8->jac);
        }
        uint _S1664 = extractBits_0((&chain_1)->path, 10U, 2U);
        bool _S1665 = _S1664 == 1U;
        Reservoir here_0 = chain_1;
        uint _S1666 = insertBits_0(_S1456, b_7, 5U, 5U);
        uint _S1667 = insertBits_0(_S1666, 1U, 10U, 2U);
        uint _S1668 = insertBits_0(_S1667, (&prev_1)->lobe, 15U, 3U);
        bool _S1669 = (&prev_1)->inside;
        uint _S1670 = _slang_select(_S1669, 1U,0U);
        uint _S1671 = insertBits_0(_S1668, _S1670, 22U, 1U);
        (&here_0)->path = _S1671;
        uint _S1672 = (&here_0)->path;
        bool _S1673 = wavelength_9 > 0.0f;
        uint _S1674 = _slang_select(_S1673, 1U,0U);
        uint _S1675 = insertBits_0(_S1672, _S1674, 23U, 1U);
        (&here_0)->path = _S1675;
        float _S1676 = (&prev_1)->pdf * geometry_density_0;
        (&here_0)->jac = _S1676;
        fcptWithReservoirHit((&here_0), (&hit_4));
        bool _S1677;
        if(replay_2)
        {
            _S1677 = _S1429 == 1U;
        }
        else
        {
            _S1677 = false;
        }
        bool _S1678;
        if(_S1677)
        {
            _S1678 = b_7 == _S1428;
        }
        else
        {
            _S1678 = false;
        }
        bool _S1679 = b_7 == _S1442;
        bool _S1680;
        if(_S1679)
        {
            bool _S1681 = !scatter_2;
            if(_S1681)
            {
                _S1680 = true;
            }
            else
            {
                bool _S1682 = _S1429 != 1U;
                if(_S1682)
                {
                    _S1680 = _S1429 != 3U;
                }
                else
                {
                    _S1680 = false;
                }
            }
        }
        else
        {
            _S1680 = false;
        }
        bool _S1683;
        if(_S1680)
        {
            _S1683 = _S1429 == 2U;
        }
        else
        {
            _S1683 = false;
        }
        bool _S1684;
        if(_S1683)
        {
            _S1684 = !_S1609;
        }
        else
        {
            _S1684 = false;
        }
        bool _S1685;
        if(_S1684)
        {
            _S1685 = _S1430 != 4U;
        }
        else
        {
            _S1685 = false;
        }
        bool _S1686 = _S1428 == _S1427;
        bool _S1687;
        if(_S1686)
        {
            _S1687 = _S1430 == 0U;
        }
        else
        {
            _S1687 = false;
        }
        bool _S1688;
        if(_S1687)
        {
            _S1688 = ((&hit_4)->instance_index) == (_S1443.instance_index);
        }
        else
        {
            _S1688 = false;
        }
        bool _S1689;
        if(_S1688)
        {
            _S1689 = ((&hit_4)->triangle_index) == (_S1443.triangle_index);
        }
        else
        {
            _S1689 = false;
        }
        bool _S1690;
        if(_S1689)
        {
            _S1690 = _S1609;
        }
        else
        {
            _S1690 = false;
        }
        bool _S1691 = _slang_select(_S1678, _S1690,_S1685);
        bool _S1692;
        if(nee_0)
        {
            _S1692 = _slang_select(replay_2, _S1691,scatter_2);
        }
        else
        {
            _S1692 = false;
        }
        TreeSample _S1693 = TreeSample_x24init_0(_S1424, _S1424, 0.0f, 0U);
        uint2  _S1694 = make_uint2 (0U);
        float2  _S1695 = make_float2 (0.0f);
        FKHit _S1696 = Hit_x24init_0(_S1695, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1697 = _S1696;
        ShadowContext _S1698 = ShadowContext_x24init_0(_S1424, _S1424, _S1694, _S1424, 0U, 0U, false, 0.0f, 0.0f, &_S1697, false);
        bool _S1699;
        if(nee_0)
        {
            _S1699 = _S1651;
        }
        else
        {
            _S1699 = false;
        }
        ShadowContext context_5;
        if(_S1699)
        {
            uint _S1700 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            FKMedium _S1701 = (fcptOutsideMedium((hit_4)));
            FKSurface _S1702 = surface_11;
            FKHit _S1703 = hit_4;
            FKMedium _S1704 = _S1701;
            ShadowContext _S1705 = shadowContext_0(&_S1702, turned_1, extinction_in_0, filling_2, (&ray_3)->unit_direction, b_7, _S1700, (&hit_4)->distance, width_3, &_S1703, _S1634, &_S1704);
            context_5 = _S1705;
        }
        else
        {
            context_5 = _S1698;
        }
        float3  throughput_7;
        float3  lit_0;
        TreeSample light_3;
        if(_S1692)
        {
            float3  _S1706 = (&ray_3)->origin;
            if(_S1634)
            {
                throughput_7 = _S1424;
            }
            else
            {
                throughput_7 = (&surface_11)->smooth_n;
            }
            uint _S1707 = noiseAddress(_S1454, b_7);
            ShadowContext _S1708 = context_5;
            TreeSample _S1709 = sampleLightTree_0(_S1706, throughput_7, (&surface_11)->geometry_n, (&surface_11)->geometry_offset, _S1638, _S1707, &_S1708);
            bool _S1710 = any_1((_S1709.radiance) != _S1424);
            if(_S1710)
            {
                if(_S1634)
                {
                    uint _S1711 = (fcptMaxBounces());
                    bool _S1712 = b_7 < _S1711;
                    FKSurface _S1713 = surface_11;
                    TreeSample _S1714 = _S1709;
                    float3  _S1715 = hairLight_0(&_S1713, (&ray_3)->unit_direction, &_S1714, _S1712);
                    lit_0 = _S1715;
                }
                else
                {
                    float _S1716 = _S1641.x;
                    float _S1717 = _S1641.y;
                    uint _S1718 = (fcptMaxBounces());
                    bool _S1719 = b_7 < _S1718;
                    TreeSample _S1720 = _S1709;
                    BSDFMaterial _S1721 = _S1632;
                    Facets _S1722 = facets_6;
                    float3  _S1723 = lightBSDF_0((&ray_3)->unit_direction, &_S1720, (&surface_11)->smooth_n, (&surface_11)->geometry_n, &_S1721, _S1716, _S1717, _S1719, &_S1722);
                    lit_0 = _S1723;
                }
            }
            else
            {
                lit_0 = _S1424;
            }
            light_3 = _S1709;
        }
        else
        {
            light_3 = _S1693;
            lit_0 = _S1424;
        }
        bool _S1724;
        bool viewed_1;
        bool refracted_7;
        bool wrong_side_0;
        bool _S1725;
        float density_5;
        if(_S1678)
        {
            bool _S1726 = !_S1609;
            if(_S1726)
            {
                return _S1425;
            }
            uint _S1727 = extractBits_0(_S1426, 23U, 1U);
            bool _S1728 = _S1673 != (_S1727 == 1U);
            if(_S1728)
            {
                return _S1425;
            }
            float3  throughput_8 = throughput_6 * make_float3 (geometry_density_0);
            float density_6 = density_3 * geometry_density_0;
            if(_S1686)
            {
                _S1724 = _S1430 == 1U;
            }
            else
            {
                _S1724 = false;
            }
            if(_S1724)
            {
                float3  _S1729 = pathColor(throughput_8 * emission_1, spectral_weight_1, wavelength_9);
                return Shift_x24init_0(_S1729 / make_float3 (r_8->jac), density_6 / r_8->jac);
            }
            if(_S1686)
            {
                viewed_1 = _S1430 == 0U;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                bool _S1730 = !nee_0;
                if(_S1730)
                {
                    passes_0 = true;
                }
                else
                {
                    float _S1731 = rgb_to_greyscale(light_3.radiance);
                    passes_0 = !(_S1731 > 0.0f);
                }
                if(passes_0)
                {
                    return _S1425;
                }
                float3  _S1732 = pathColor(throughput_8 * lit_0, spectral_weight_1, wavelength_9);
                return Shift_x24init_0(_S1732 / make_float3 (r_8->jac), density_6 / r_8->jac);
            }
            if(_S1686)
            {
                refracted_7 = _S1430 == 4U;
            }
            else
            {
                refracted_7 = false;
            }
            if(refracted_7)
            {
                bool _S1733 = !nee_0;
                if(_S1733)
                {
                    return _S1425;
                }
                if(_S1634)
                {
                    Facets _S1734 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, _S1632, (&surface_11)->random_state);
                    facets_6 = _S1734;
                }
                bool _S1735 = (fcptWorldReadsPath());
                if(_S1735)
                {
                    float3  _S1736 = r_8->dir;
                    float _S1737 = environmentPdf_0(r_8->dir);
                    FKSurface _S1738 = surface_11;
                    BSDFMaterial _S1739 = _S1632;
                    Facets _S1740 = facets_6;
                    FixedArray<float3 , 6>  terms_4;
                    FixedArray<float, 6>  pdfs_6;
                    float3  _S1741 = skyLobes_0((&ray_3)->unit_direction, _S1736, &_S1738, &_S1739, _S1641, is_inside_6, &_S1740, _S1737, &terms_4, &pdfs_6);
                    uint _S1742 = b_7 + 1U;
                    FixedArray<float3 , 6>  _S1743 = terms_4;
                    FixedArray<float, 6>  _S1744 = pdfs_6;
                    float3  _S1745 = skyColor_0(_S1736, &_S1743, &_S1744, _S1742);
                    float3  _S1746 = pathColor(throughput_8 * (_S1745 * r_8->radiance), spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1746 / make_float3 (r_8->jac), density_6 / r_8->jac);
                }
                float _S1747 = environmentPdf_0(r_8->dir);
                float3  _S1748 = skyBSDF((&ray_3)->unit_direction, r_8->dir, surface_11, _S1632, _S1641, is_inside_6, facets_6, _S1747);
                float3  _S1749 = pathColor(throughput_8 * _S1748 * r_8->radiance, spectral_weight_1, wavelength_9);
                return Shift_x24init_0(_S1749 / make_float3 (r_8->jac), density_6 / r_8->jac);
            }
            uint _S1750 = extractBits_0(_S1426, 21U, 1U);
            bool _S1751 = nee_0 != (_S1750 == 1U);
            if(_S1751)
            {
                return _S1425;
            }
            throughput_7 = throughput_8;
            density_5 = density_6;
        }
        else
        {
            if(replay_2)
            {
                _S1724 = _S1679;
            }
            else
            {
                _S1724 = false;
            }
            if(_S1724)
            {
                bool _S1752 = !scatter_2;
                if(_S1752)
                {
                    viewed_1 = true;
                }
                else
                {
                    bool _S1753 = _S1429 != 1U;
                    if(_S1753)
                    {
                        viewed_1 = _S1429 != 3U;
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
                bool _S1754 = _S1429 == 2U;
                if(_S1754)
                {
                    passes_0 = nee_0;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1609;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1430 == 4U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    if(_S1634)
                    {
                        return _S1425;
                    }
                    uint _S1755 = noiseAddress(_S1454, b_7);
                    FKRay _S1756 = ray_3;
                    FKSurface _S1757 = surface_11;
                    Facets _S1758 = facets_6;
                    ShadowContext _S1759 = context_5;
                    SkySample _S1760 = sampleSky_0(&_S1756, &_S1757, wavelength_9, _S1641, is_inside_6, _S1755, &_S1758, &_S1759);
                    float3  _S1761 = pathColor(throughput_6 * _S1760.color, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1761, 1.0f);
                }
                if(_S1754)
                {
                    passes_0 = nee_0;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1609;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float _S1762 = rgb_to_greyscale(light_3.radiance);
                    bool _S1763 = !(_S1762 > 0.0f);
                    if(_S1763)
                    {
                        return _S1425;
                    }
                    float3  _S1764 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1764, 1.0f);
                }
                if(_S1441)
                {
                    passes_0 = _S1430 == 2U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1572;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float3  _S1765 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1765, 1.0f);
                }
                if(_S1441)
                {
                    passes_0 = _S1430 == 1U;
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
                    passes_0 = !_S1609;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float3  _S1766 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1766, 1.0f);
                }
                return _S1425;
            }
            else
            {
                if(_S1650)
                {
                    refracted_7 = scatter_2;
                }
                else
                {
                    refracted_7 = false;
                }
                if(refracted_7)
                {
                    bool _S1767 = b_7 > 0U;
                    if(_S1767)
                    {
                        Reservoir candidate_5 = chain_1;
                        if(_S1665)
                        {
                            float3  _S1768 = safeDivide(throughput_6 * emission_1, chain_throughput_1);
                            (&candidate_5)->radiance = _S1768;
                        }
                        else
                        {
                            if(_S1609)
                            {
                                candidate_5 = here_0;
                            }
                        }
                        float3  _S1769 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_9);
                        Reservoir _S1770 = withEnd(candidate_5, 1U, b_7, _S1769);
                        offer(sel_8, _S1770, _S1769 * make_float3 (scale_4) / make_float3 (density_3));
                    }
                    else
                    {
                        float3  _S1771 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_9);
                        float3  _S1772 = sel_8->glow + _S1771;
                        sel_8->glow = _S1772;
                    }
                    if(nee_0)
                    {
                        float3  _S1773 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_9);
                        Reservoir candidate_6 = chain_1;
                        if(_S1665)
                        {
                            float3  _S1774 = safeDivide(_S1773, chain_throughput_1);
                            (&candidate_6)->radiance = _S1774;
                        }
                        else
                        {
                            if(_S1609)
                            {
                                candidate_6 = here_0;
                                uint _S1775 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S1775;
                                (&candidate_6)->dir = light_3.dir;
                                (&candidate_6)->radiance = light_3.radiance;
                            }
                            else
                            {
                                uint _S1776 = insertBits_0(_S1456, b_7 + 1U, 5U, 5U);
                                uint _S1777 = insertBits_0(_S1776, 2U, 10U, 2U);
                                (&candidate_6)->path = _S1777;
                            }
                        }
                        Reservoir _S1778 = withEnd(candidate_6, 0U, b_7, _S1773);
                        offer(sel_8, _S1778, _S1773 * make_float3 (scale_4) / make_float3 (density_3));
                    }
                    if(nee_0)
                    {
                        if(_S1634)
                        {
                            wrong_side_0 = false;
                        }
                        else
                        {
                            bool _S1779 = environmentMapped_0();
                            wrong_side_0 = _S1779;
                        }
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        uint _S1780 = (fcptMaxBounces());
                        _S1725 = b_7 < _S1780;
                    }
                    else
                    {
                        _S1725 = false;
                    }
                    if(_S1725)
                    {
                        uint _S1781 = noiseAddress(_S1454, b_7);
                        FKRay _S1782 = ray_3;
                        FKSurface _S1783 = surface_11;
                        Facets _S1784 = facets_6;
                        ShadowContext _S1785 = context_5;
                        SkySample _S1786 = sampleSky_0(&_S1782, &_S1783, wavelength_9, _S1641, is_inside_6, _S1781, &_S1784, &_S1785);
                        float3  _S1787 = pathColor(throughput_6 * _S1786.color, spectral_weight_1, wavelength_9);
                        Reservoir candidate_7 = chain_1;
                        if(_S1665)
                        {
                            float3  _S1788 = safeDivide(_S1787, chain_throughput_1);
                            (&candidate_7)->radiance = _S1788;
                        }
                        else
                        {
                            if(_S1609)
                            {
                                candidate_7 = here_0;
                                uint _S1789 = insertBits_0((&candidate_7)->path, 1U, 21U, 1U);
                                (&candidate_7)->path = _S1789;
                                (&candidate_7)->dir = _S1786.dir;
                                (&candidate_7)->radiance = _S1786.radiance;
                            }
                            else
                            {
                                uint _S1790 = insertBits_0(_S1456, b_7 + 1U, 5U, 5U);
                                uint _S1791 = insertBits_0(_S1790, 2U, 10U, 2U);
                                (&candidate_7)->path = _S1791;
                            }
                        }
                        Reservoir _S1792 = withEnd(candidate_7, 4U, b_7, _S1787);
                        offer(sel_8, _S1792, _S1787 * make_float3 (scale_4) / make_float3 (density_3));
                    }
                }
            }
            throughput_7 = throughput_6;
            density_5 = density_3;
        }
        if(scatter_2)
        {
            uint _S1793 = (fcptMaxBounces());
            _S1724 = b_7 <= _S1793;
        }
        else
        {
            _S1724 = false;
        }
        bool _S1794;
        bool _S1795;
        bool _S1796;
        bool _S1797;
        bool straight_0;
        bool _S1798;
        bool _S1799;
        bool _S1800;
        bool _S1801;
        bool _S1802;
        bool _S1803;
        bool _S1804;
        bool _S1805;
        bool _S1806;
        bool _S1807;
        bool _S1808;
        bool _S1809;
        bool _S1810;
        bool _S1811;
        bool _S1812;
        bool _S1813;
        bool _S1814;
        uint b_10;
        float3  throughput_9;
        float3  f_11;
        float3  throughput_10;
        float3  throughput_11;
        float density_7;
        float sky_pdf_3;
        float spread_4;
        if(_S1724)
        {
            if(replay_2)
            {
                viewed_1 = _S1679;
            }
            else
            {
                viewed_1 = false;
            }
            uint _S1815 = extractBits_0(_S1426, 15U, 3U);
            uint _S1816 = extractBits_0(_S1426, 18U, 3U);
            uint _S1817 = _slang_select(_S1678, _S1816,_S1815);
            float3  _S1818 = r_8->dir;
            bool refracted_8 = _S1817 == 1U;
            SampleBSDF _S1819 = SampleBSDF_x24init_0(_S1424, _S1424, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_5 = _S1819;
            if(viewed_1)
            {
                uint _S1820 = extractBits_0(_S1426, 22U, 1U);
                bool _S1821 = is_inside_6 != (_S1820 == 1U);
                if(_S1821)
                {
                    return _S1425;
                }
                bool _S1822 = _S1429 == 1U;
                if(_S1822)
                {
                    float3  _S1823 = (fcptHitPosition((_S1443)));
                    throughput_9 = _S1823;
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
                    BSDFMaterial _S1824 = _S1632;
                    bool _S1825 = isTranslucent_0(&_S1824);
                    if(_S1825)
                    {
                        refracted_7 = _S1817 == 0U;
                    }
                    else
                    {
                        refracted_7 = false;
                    }
                    if(refracted_7)
                    {
                        float3  _S1826 = (&surface_11)->smooth_n;
                        float3  _S1827 = throughput_9 - (&ray_3)->origin;
                        float3  _S1828 = _slang_select(_S1822, _S1827,_S1818);
                        wrong_side_0 = (dot_0(_S1826, _S1828) * _S1610) < 0.0f;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    refracted_7 = wrong_side_0;
                }
                if(_S1822)
                {
                    float3  _S1829 = (&ray_3)->origin;
                    float _S1830 = (&surface_11)->geometry_offset;
                    float3  _S1831 = (&surface_11)->smooth_n;
                    float3  _S1832 = - (&surface_11)->smooth_n;
                    bool _S1833 = is_inside_6 != refracted_7;
                    float3  _S1834 = _slang_select(_S1833, _S1832,_S1831);
                    float3  _S1835 = throughput_9 - (_S1829 + make_float3 (_S1830) * _S1834);
                    float3  _S1836 = ((((_S1835)) * make_float3(rnorm3df(((_S1835)).x, ((_S1835)).y, ((_S1835)).z))));
                    f_11 = _S1836;
                }
                else
                {
                    f_11 = _S1818;
                }
                if(_S1634)
                {
                    wrong_side_0 = false;
                }
                else
                {
                    bool _S1837 = wrongSide_0(is_inside_6, refracted_7, f_11, (&surface_11)->geometry_n);
                    wrong_side_0 = _S1837;
                }
                if(wrong_side_0)
                {
                    return _S1425;
                }
                float3  _S1838 = throughput_9;
                throughput_9 = f_11;
                b_10 = _S1817;
                wrong_side_0 = false;
                f_11 = _S1838;
            }
            else
            {
                bool _S1839 = !_S1678;
                if(_S1839)
                {
                    SampleBSDF bsdf_sampled_0;
                    SampleBSDF _S1840;
                    if(_S1634)
                    {
                        SampleBSDF _S1841 = (fcptSampleHair(((&surface_11)->hair), (_S1632.albedo), (_S1632.specular_tint), ((&ray_3)->unit_direction), ((&surface_11)->random_state)));
                        _S1840 = _S1841;
                    }
                    else
                    {
                        SampleBSDF _S1842 = sampleBSDF((&ray_3)->unit_direction, (&surface_11)->smooth_n, _S1632, _S1641.x, _S1641.y, facets_6, (&surface_11)->random_state, _S1695);
                        _S1840 = _S1842;
                    }
                    bsdf_sampled_0 = _S1840;
                    if(_S1634)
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
                            return _S1425;
                        }
                        break;
                    }
                    if(_S1634)
                    {
                        wrong_side_0 = false;
                    }
                    else
                    {
                        bool _S1843 = wrongSide_0(is_inside_6, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n);
                        wrong_side_0 = _S1843;
                    }
                    if(wrong_side_0)
                    {
                        _S1725 = (_S1632.transmission) > 0.0f;
                    }
                    else
                    {
                        _S1725 = false;
                    }
                    if(_S1725)
                    {
                        float _S1844 = _S1641.x;
                        float _S1845 = _S1641.y;
                        Facets _S1846 = drawFacets((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, _S1632, (&bsdf_sampled_0)->random_state);
                        SampleBSDF _S1847 = sampleBSDF((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, _S1632, _S1844, _S1845, _S1846, (&bsdf_sampled_0)->random_state, _S1695);
                        (&bsdf_sampled_0)->unit_direction = _S1847.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S1847.refracted;
                        (&bsdf_sampled_0)->throughput = _S1847.throughput;
                        (&bsdf_sampled_0)->lobe = _S1847.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S1848 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n)) * (&surface_11)->geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S1848;
                        }
                    }
                    uint _S1849 = (&bsdf_sampled_0)->lobe;
                    float3  _S1850 = (&bsdf_sampled_0)->unit_direction;
                    bool _S1851 = (&bsdf_sampled_0)->refracted;
                    lobe_5 = bsdf_sampled_0;
                    float _S1852 = (&bsdf_sampled_0)->pdf;
                    float _S1853 = _slang_select(wrong_side_0, 0.0f,_S1852);
                    (&lobe_5)->pdf = _S1853;
                    throughput_9 = _S1850;
                    b_10 = _S1849;
                    refracted_7 = _S1851;
                }
                else
                {
                    throughput_9 = _S1818;
                    b_10 = _S1817;
                    wrong_side_0 = false;
                    refracted_7 = refracted_8;
                }
                f_11 = reconnection_0;
            }
            if(viewed_1)
            {
                _S1725 = true;
            }
            else
            {
                _S1725 = _S1678;
            }
            if(_S1725)
            {
                if(_S1634)
                {
                    SampleBSDF _S1854 = (fcptConnectHair(((&surface_11)->hair), (_S1632.albedo), (_S1632.specular_tint), ((&ray_3)->unit_direction), (throughput_9)));
                    lobe_5 = _S1854;
                }
                else
                {
                    float3  _S1855 = (&ray_3)->unit_direction;
                    float3  _S1856 = negate_0(_S1855);
                    float _S1857 = sign_0(_S1610);
                    float3  _S1858 = (&surface_11)->smooth_n * make_float3 (_S1857);
                    float _S1859 = dot_0(_S1858, throughput_9);
                    float _S1860 = _S1632.roughness;
                    float _S1861 = _S1860 * _S1860;
                    AnisotropicFrame _S1862 = anisotropicFrame(_S1632, _S1858);
                    SheenProfile _S1863 = sheenProfile(_S1856, _S1858, _S1632);
                    CoatFrame _S1864 = coatFrame(_S1632, _S1858);
                    float3  _S1865 = coatSeries(_S1864, _S1632);
                    float3  _S1866 = reflectedHalf(_S1855, throughput_9);
                    bool _S1867 = b_10 == 1U;
                    if(_S1867)
                    {
                        float3  _S1868 = refractedHalf(_S1855, throughput_9, (&surface_11)->smooth_n, _S1641.x, _S1641.y);
                        throughput_10 = _S1868;
                    }
                    else
                    {
                        throughput_10 = _S1866;
                    }
                    Facets _S1869 = facets_6;
                    float3  _S1870 = facets_6.coat_h;
                    bool _S1871 = (dot_0(_S1870, _S1870)) > 0.0f;
                    float3  _S1872 = _slang_select(_S1871, _S1866,_S1424);
                    float _S1873 = _S1641.x;
                    float _S1874 = _S1641.y;
                    Weights _S1875 = lobeWeights(_S1855, _S1856, _S1858, facets_6.h, _S1869.coat_h, throughput_10, _S1872, _S1862, _S1863, _S1864, _S1865, _S1632, _S1873, _S1874);
                    switch(b_10)
                    {
                    case 0U:
                        {
                            float _S1876 = diffusePDF(_S1859, (F32_abs((_S1610))), _S1632, _S1875);
                            float3  _S1877 = diffuseBSDF(throughput_9, _S1858, _S1632, _S1875);
                            density_7 = _S1876;
                            throughput_11 = _S1877;
                            break;
                        }
                    case 1U:
                        {
                            float _S1878 = dot_0(throughput_9, throughput_10);
                            float _S1879 = vndfPDF(_S1856, throughput_10, _S1858, (F32_abs((_S1610))), _S1861, _S1862, _S1875.v_dot_h);
                            float _S1880 = refractPDF(_S1878, _S1879, _S1875, _S1873, _S1874);
                            float _S1881 = maskingG1(throughput_9, _S1858, -1.0f, _S1861, _S1862);
                            float3  _S1882 = refractBSDF(_S1881, _S1632, _S1875);
                            density_7 = _S1880;
                            throughput_11 = _S1882;
                            break;
                        }
                    case 4U:
                        {
                            float _S1883 = sheenVelvetPDF(_S1859, (F32_abs((_S1610))), _S1875);
                            float3  _S1884 = sheenVelvetBSDF(throughput_9, _S1856, _S1866, _S1858, _S1632, _S1875);
                            density_7 = _S1883;
                            throughput_11 = _S1884;
                            break;
                        }
                    case 5U:
                        {
                            float _S1885 = coatPDF(_S1856, _S1872, _S1864, _S1875);
                            float3  _S1886 = coatBSDF(_S1875);
                            density_7 = _S1885;
                            throughput_11 = _S1886;
                            break;
                        }
                    case 6U:
                        {
                            ToonProfile _S1887 = toonProfile(_S1856, _S1858, _S1632);
                            float _S1888 = toonPDF(throughput_9, _S1858, _S1887, _S1875);
                            float3  _S1889 = toonBSDF(throughput_9, _S1858, _S1887, _S1875);
                            density_7 = _S1888;
                            throughput_11 = _S1889;
                            break;
                        }
                    default:
                        {
                            float _S1890 = vndfPDF(_S1856, throughput_10, _S1858, (F32_abs((_S1610))), _S1861, _S1862, _S1875.v_dot_h);
                            float _S1891 = reflectPDF(_S1890, _S1875);
                            float _S1892 = maskingG1(throughput_9, _S1858, 1.0f, _S1861, _S1862);
                            float3  _S1893 = reflectBSDF(_S1892, _S1875);
                            density_7 = _S1891;
                            throughput_11 = _S1893;
                            break;
                        }
                    }
                    bool _S1894 = density_7 > 0.0f;
                    if(_S1894)
                    {
                        SampleBSDF _S1895 = SampleBSDF_x24init_0(throughput_9, throughput_11, (&surface_11)->random_state, _S1867, b_10, density_7);
                        lobe_5 = _S1895;
                    }
                }
            }
            bool _S1896 = b_10 == 0U;
            if(_S1896)
            {
                _S1794 = true;
            }
            else
            {
                _S1794 = b_10 == 4U;
            }
            if(_S1794)
            {
                _S1795 = true;
            }
            else
            {
                _S1795 = b_10 == 6U;
            }
            bool _S1897 = b_10 == 5U;
            float _S1898 = _slang_select(_S1897, _S1632.coat_roughness,_S1632.roughness);
            if(_S1634)
            {
                _S1796 = false;
            }
            else
            {
                bool _S1899 = !_S1795;
                if(_S1899)
                {
                    bool _S1900 = _S1898 == 0.0f;
                    if(_S1900)
                    {
                        _S1796 = true;
                    }
                    else
                    {
                        bool _S1901 = b_10 == 1U;
                        if(_S1901)
                        {
                            _S1796 = (_S1641.x) == (_S1641.y);
                        }
                        else
                        {
                            _S1796 = false;
                        }
                    }
                }
                else
                {
                    _S1796 = false;
                }
            }
            bool _S1902 = !_S1634;
            if(_S1902)
            {
                _S1797 = b_10 == 1U;
            }
            else
            {
                _S1797 = false;
            }
            if(_S1797)
            {
                straight_0 = (_S1632.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_0)
            {
                _S1798 = _S1902;
            }
            else
            {
                _S1798 = false;
            }
            if(_S1798)
            {
                _S1799 = b_10 == 1U;
            }
            else
            {
                _S1799 = false;
            }
            if(_S1799)
            {
                _S1800 = (_S1641.x) == (_S1641.y);
            }
            else
            {
                _S1800 = false;
            }
            BSDFMaterial _S1903 = _S1632;
            bool _S1904 = isTranslucent_0(&_S1903);
            if(_S1904)
            {
                _S1801 = _S1896;
            }
            else
            {
                _S1801 = false;
            }
            if(_S1801)
            {
                _S1802 = (dot_0(throughput_9, (&surface_11)->geometry_n)) < 0.0f;
            }
            else
            {
                _S1802 = false;
            }
            if(nee_0)
            {
                _S1803 = !_S1796;
            }
            else
            {
                _S1803 = false;
            }
            if(_S1803)
            {
                _S1804 = !wrong_side_0;
            }
            else
            {
                _S1804 = false;
            }
            if(_S1804)
            {
                float _S1905 = (&lobe_5)->pdf;
                float3  _S1906 = (&ray_3)->origin;
                float3  _S1907 = (&surface_11)->smooth_n;
                float3  _S1908 = _slang_select(_S1638, _S1424,_S1907);
                float3  _S1909 = (&ray_3)->origin;
                float _S1910 = (&surface_11)->geometry_offset;
                float3  _S1911 = (&surface_11)->smooth_n;
                float3  _S1912 = - (&surface_11)->smooth_n;
                float3  _S1913 = _slang_select(_S1802, _S1912,_S1911);
                NEEVertex _S1914 = NEEVertex_x24init_0(false, _S1905, _S1906, _S1908, _S1909 + make_float3 (_S1910) * _S1913);
                nee_vertex_1 = _S1914;
            }
            else
            {
                if(_S1634)
                {
                    _S1805 = true;
                }
                else
                {
                    bool _S1915 = b_10 != 1U;
                    if(_S1915)
                    {
                        _S1805 = true;
                    }
                    else
                    {
                        _S1805 = (_S1641.x) != (_S1641.y);
                    }
                }
                if(_S1805)
                {
                    (&nee_vertex_1)->none = true;
                }
            }
            bool _S1916 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1916)
            {
                if(_S1795)
                {
                    _S1805 = true;
                }
                else
                {
                    _S1805 = ((&lobe_5)->pdf * (&prev_1)->cos / ((&hit_4)->distance * (&hit_4)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S1805 = false;
            }
            bool _S1917 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1917)
            {
                if(_S1795)
                {
                    _S1806 = true;
                }
                else
                {
                    _S1806 = _S1898 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1806 = false;
            }
            if(_S1678)
            {
                bool _S1918 = !_S1805;
                if(_S1918)
                {
                    return _S1425;
                }
                bool _S1919 = _S1430 != 1U;
                if(_S1919)
                {
                    _S1807 = _S1430 != 2U;
                }
                else
                {
                    _S1807 = false;
                }
                if(_S1807)
                {
                    if(_S1686)
                    {
                        passes_0 = _S1438;
                    }
                    else
                    {
                        passes_0 = false;
                    }
                    if(passes_0)
                    {
                        float _S1920 = (&lobe_5)->pdf;
                        float _S1921 = _slang_select(nee_0, _S1920,0.0f);
                        float _S1922 = escapeWeight_0(_S1921, _S1818);
                        density_7 = _S1922;
                    }
                    else
                    {
                        density_7 = 1.0f;
                    }
                    return Shift_x24init_0(throughput_7 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf)) * r_8->radiance * make_float3 (density_7) / make_float3 (r_8->jac), density_5 * (&lobe_5)->pdf / r_8->jac);
                }
                float3  _S1923 = throughput_7 * make_float3 ((&lobe_5)->pdf);
                float _S1924 = density_5 * (&lobe_5)->pdf;
                throughput_10 = _S1923;
                density_7 = _S1924;
            }
            else
            {
                throughput_10 = throughput_7;
                density_7 = density_5;
            }
            uint _S1925 = (fcptLayers((hit_4)));
            bool _S1926 = _S1925 > 1U;
            if(_S1926)
            {
                _S1807 = (b_10 == 1U) != passes_0;
            }
            else
            {
                _S1807 = false;
            }
            if(viewed_1)
            {
                _S1808 = _S1807;
            }
            else
            {
                _S1808 = false;
            }
            if(_S1808)
            {
                return _S1425;
            }
            if(replay_2)
            {
                _S1809 = b_7 <= _S1442;
            }
            else
            {
                _S1809 = false;
            }
            if(_S1809)
            {
                _S1810 = _S1609;
            }
            else
            {
                _S1810 = false;
            }
            if(_S1810)
            {
                _S1811 = _S1805;
            }
            else
            {
                _S1811 = false;
            }
            if(_S1811)
            {
                _S1812 = true;
            }
            else
            {
                if(viewed_1)
                {
                    _S1812 = !_S1806;
                }
                else
                {
                    _S1812 = false;
                }
            }
            if(_S1812)
            {
                return _S1425;
            }
            if(viewed_1)
            {
                float3  _S1927 = throughput_10 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf));
                float _S1928 = (&lobe_5)->pdf;
                throughput_11 = _S1927;
                sky_pdf_3 = _S1928;
            }
            else
            {
                float3  _S1929 = throughput_10 * max_0((&lobe_5)->throughput, _S1424);
                throughput_11 = _S1929;
                sky_pdf_3 = density_7;
            }
            if(_S1650)
            {
                _S1813 = !_S1665;
            }
            else
            {
                _S1813 = false;
            }
            if(_S1813)
            {
                _S1814 = _S1609;
            }
            else
            {
                _S1814 = false;
            }
            bool _S1930;
            if(_S1814)
            {
                _S1930 = _S1805;
            }
            else
            {
                _S1930 = false;
            }
            float3  chain_throughput_2;
            if(_S1930)
            {
                chain_1 = here_0;
                uint _S1931 = insertBits_0((&chain_1)->path, b_10, 18U, 3U);
                uint _S1932 = _slang_select(nee_0, 1U,0U);
                uint _S1933 = insertBits_0(_S1931, _S1932, 21U, 1U);
                (&chain_1)->path = _S1933;
                float _S1934 = (&chain_1)->jac * (&lobe_5)->pdf;
                (&chain_1)->jac = _S1934;
                (&chain_1)->dir = throughput_9;
                chain_throughput_2 = throughput_11;
            }
            else
            {
                chain_throughput_2 = chain_throughput_1;
            }
            Vertex _S1935 = Vertex_x24init_0(_S1806, b_10, (&lobe_5)->pdf, (F32_abs((dot_0((&surface_11)->geometry_n, throughput_9)))), is_inside_6);
            prev_1 = _S1935;
            float _S1936 = (&lobe_5)->pdf;
            bool _S1937 = b_10 == 1U;
            bool _S1938;
            if(_S1937)
            {
                _S1938 = (_S1641.x) == (_S1641.y);
            }
            else
            {
                _S1938 = false;
            }
            float sky_pdf_4 = _slang_select(_S1938, sky_pdf_1,_S1936);
            float _S1939 = _slang_select(_S1634, 0.0f,sky_pdf_4);
            float _S1940 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_5)->pdf))))), (3.14159274101257324f)));
            bool _S1941 = !_S1796;
            float _S1942 = _slang_select(_S1941, _S1940,0.0f);
            float _S1943 = spread_1 + _S1942;
            bool _S1944;
            if(refracted_7)
            {
                _S1944 = !_S1802;
            }
            else
            {
                _S1944 = false;
            }
            bool is_inside_7;
            if(_S1944)
            {
                bool _S1945 = !is_inside_6;
                is_inside_7 = _S1945;
            }
            else
            {
                is_inside_7 = is_inside_6;
            }
            FKSurface _S1946 = surface_11;
            bool _S1947 = boundsVolume_0(&_S1946);
            bool _S1948;
            if(_S1947)
            {
                _S1948 = !_S1807;
            }
            else
            {
                _S1948 = false;
            }
            if(_S1948)
            {
                FKSurface faced_2 = surface_11;
                float3  _S1949 = (&surface_11)->geometry_n;
                float3  _S1950 = - (&surface_11)->geometry_n;
                float3  _S1951 = _slang_select(turned_1, _S1950,_S1949);
                (&faced_2)->geometry_n = _S1951;
                FKMedium _S1952 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S1953 = (fcptOutsideMedium((hit_4)));
                FKSurface _S1954 = faced_2;
                FKMedium _S1955 = _S1952;
                FKMedium _S1956 = _S1953;
                MediumSides _S1957 = mediumSides_0(&_S1954, &_S1955, filling_2, (&ray_3)->unit_direction, &_S1956);
                bool _S1958 = ((dot_0(throughput_9, (&surface_11)->geometry_n)) > 0.0f) == ((dot_0((&surface_11)->geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S1959 = _slang_select(_S1958, _S1957.front.scatter,_S1957.behind.scatter);
                scatter_in_0 = _S1959;
                float3  _S1960 = scatter_in_0;
                float _S1961 = upsample(scatter_in_0, wavelength_9);
                float3  _S1962 = make_float3 (_S1961);
                float3  _S1963 = _slang_select(_S1673, _S1962,_S1960);
                scatter_in_0 = _S1963;
                float3  _S1964 = _slang_select(_S1958, _S1957.front.extinction,_S1957.behind.extinction);
                extinction_in_0 = _S1964;
                float3  _S1965 = extinction_in_0;
                float _S1966 = upsample(extinction_in_0, wavelength_9);
                float3  _S1967 = make_float3 (_S1966);
                float3  _S1968 = _slang_select(_S1673, _S1967,_S1965);
                extinction_in_0 = _S1968;
                float _S1969 = _slang_select(_S1958, _S1957.front.g,_S1957.behind.g);
                g_in_0 = _S1969;
                uint _S1970 = _S1957.fillings.x;
                uint _S1971 = _S1957.fillings.y;
                uint _S1972 = _slang_select(_S1958, _S1971,_S1970);
                bool _S1973 = (fcptVaryingUsed());
                uint _S1974 = _slang_select(_S1973, _S1972,4294967295U);
                filling_2 = _S1974;
            }
            (&ray_3)->unit_direction = throughput_9;
            bool _S1975 = !_S1807;
            if(_S1975)
            {
                float _S1976 = (&surface_11)->geometry_offset;
                float _S1977 = _slang_select(straight_0, 0.0f,_S1976);
                float3  _S1978 = (&surface_11)->smooth_n;
                float3  _S1979 = - (&surface_11)->smooth_n;
                bool _S1980 = is_inside_7 != _S1802;
                float3  _S1981 = _slang_select(_S1980, _S1979,_S1978);
                float3  _S1982 = (&ray_3)->origin + make_float3 (_S1977) * _S1981;
                (&ray_3)->origin = _S1982;
            }
            throughput_10 = throughput_11;
            chain_throughput_1 = chain_throughput_2;
            density_7 = sky_pdf_3;
            passes_0 = _S1807;
            viewed_1 = _S1800;
            sky_pdf_3 = _S1939;
            spread_4 = _S1943;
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
        uint _S1983 = (fcptMaxBounces());
        bool _S1984 = b_7 >= _S1983;
        if(_S1984)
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
                uint _S1985 = (fcptMaxBounces());
                wrong_side_0 = b_7 > _S1985;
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
            return _S1425;
        }
        float density_8;
        if(_S1650)
        {
            if(_S1572)
            {
                float3  _S1986 = pathColor(throughput_10 * emission_1, spectral_weight_1, wavelength_9);
                Reservoir candidate_8 = chain_1;
                uint _S1987 = extractBits_0((&chain_1)->path, 10U, 2U);
                bool _S1988 = _S1987 == 1U;
                if(_S1988)
                {
                    float3  _S1989 = safeDivide(_S1986, chain_throughput_1);
                    (&candidate_8)->radiance = _S1989;
                }
                Reservoir _S1990 = withEnd(candidate_8, 2U, b_7, _S1986);
                offer(sel_8, _S1990, _S1986 * make_float3 (scale_4) / make_float3 (density_7));
            }
            if(_S1572)
            {
                _S1725 = true;
            }
            else
            {
                _S1725 = scatter_2;
            }
            if(_S1725)
            {
                float _S1991 = survivalProbability(abs_0(throughput_10), density_7);
                density_8 = _S1991;
            }
            else
            {
                density_8 = 1.0f;
            }
            if(refracted_7)
            {
                _S1794 = true;
            }
            else
            {
                bool _S1992 = density_8 < 1.0f;
                if(_S1992)
                {
                    uint _S1993 = noiseAddress(_S1454, b_7);
                    Random _S1994 = draw(_S1993, 8U);
                    _S1794 = density_8 < (_S1994.value);
                }
                else
                {
                    _S1794 = false;
                }
            }
            if(_S1794)
            {
                break;
            }
            float _S1995 = density_7 * density_8;
            density_8 = _S1995;
        }
        else
        {
            density_8 = density_7;
        }
        uint _S1996 = layer_1 ^ 1U;
        uint _S1997 = _slang_select(passes_0, _S1996,0U);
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
            uint _S1998 = b_10 + 1U;
            raster_1 = _S1571;
            b_7 = _S1998;
            layer_1 = _S1997;
            continue;
        }
        FKRay _S1999 = ray_3;
        float _S2000 = distance_1(reconnection_0, (&ray_3)->origin) * 1.0010000467300415f;
        if(replay_2)
        {
            _S1725 = _S1679;
        }
        else
        {
            _S1725 = false;
        }
        if(_S1725)
        {
            _S1794 = _S1429 == 1U;
        }
        else
        {
            _S1794 = false;
        }
        float _S2001 = _slang_select(_S1794, _S2000,4.294967296e+09f);
        bool _S2002 = !_S1634;
        if(straight_0)
        {
            _S1795 = true;
        }
        else
        {
            _S1795 = _S1634;
        }
        FKHit _S2003;
        if(_S1795)
        {
            _S2003 = hit_4;
        }
        else
        {
            _S2003 = _S1696;
        }
        FKHit _S2004 = (fcptTraverseInstanceBVH((_S1999), (_S1578), (_S2001), (_S2002), (_S2003), (viewed_1)));
        hit_4 = _S2004;
        if(replay_2)
        {
            _S1796 = _S1679;
        }
        else
        {
            _S1796 = false;
        }
        if(_S1796)
        {
            _S1797 = _S1429 == 1U;
        }
        else
        {
            _S1797 = false;
        }
        if(_S1797)
        {
            _S1798 = ((&hit_4)->instance_index) == (_S1443.instance_index);
        }
        else
        {
            _S1798 = false;
        }
        if(_S1798)
        {
            _S1799 = ((&hit_4)->triangle_index) == (_S1443.triangle_index);
        }
        else
        {
            _S1799 = false;
        }
        if(_S1799)
        {
            (&hit_4)->uv = _S1443.uv;
            float _S2005 = distance_1(reconnection_0, (&ray_3)->origin);
            (&hit_4)->distance = _S2005;
        }
        if(replay_2)
        {
            _S1800 = _S1679;
        }
        else
        {
            _S1800 = false;
        }
        if(_S1800)
        {
            _S1801 = _S1429 == 3U;
        }
        else
        {
            _S1801 = false;
        }
        if(_S1801)
        {
            _S1802 = ((&hit_4)->instance_index) != 4294967295U;
        }
        else
        {
            _S1802 = false;
        }
        if(_S1802)
        {
            return _S1425;
        }
        Reservoir _S2006 = chain_1;
        uint _S2007 = filling_2;
        for(;;)
        {
            bool _S2008 = (fcptVaryingUsed());
            if(_S2008)
            {
                _S1803 = _S2007 != 4294967295U;
            }
            else
            {
                _S1803 = false;
            }
            if(_S1803)
            {
                float _S2009 = (fcptMajorant((_S2007)));
                _S1804 = _S2009 > 0.0f;
            }
            else
            {
                _S1804 = any_1(scatter_in_0 > make_float3 (0.0f));
            }
            if(replay_2)
            {
                _S1805 = _S1679;
            }
            else
            {
                _S1805 = false;
            }
            if(_S1805)
            {
                _S1806 = _S1429 == 1U;
            }
            else
            {
                _S1806 = false;
            }
            if(_S1806)
            {
                _S1807 = _S1804;
            }
            else
            {
                _S1807 = false;
            }
            if(_S1807)
            {
                ended_0 = _S1425;
                sky_pdf_2 = sky_pdf_3;
                spread_2 = spread_4;
                width_4 = width_3;
                density_4 = density_8;
                throughput_9 = throughput_10;
                b_10 = b_7;
                _S1808 = true;
                break;
            }
            bool _S2010 = (&prev_1)->rough;
            if(_S2010)
            {
                _S1808 = !_S1804;
            }
            else
            {
                _S1808 = false;
            }
            (&prev_1)->rough = _S1808;
            uint _S2011 = b_7 + 320U;
            bool _S2012 = b_7 == 4294967295U;
            uint _S2013 = _slang_select(_S2012, 384U,_S2011);
            uint _S2014 = stream(_S1454, _S2013);
            uint tracking_1 = _S2014;
            weight_2 = throughput_4;
            glowed_0 = _S1424;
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
                    _S1423 = int(2);
                    break;
                }
                float _S2015 = (&hit_4)->distance;
                if(_S1803)
                {
                    float3  _S2016 = (&ray_3)->origin;
                    float3  _S2017 = (&ray_3)->unit_direction;
                    float _S2018 = (&hit_4)->distance;
                    bool _S2019 = b_10 == 4294967295U;
                    uint _S2020 = _slang_select(_S2019, 0U,b_10);
                    uint _S2021 = (&prev_1)->lobe;
                    uint _S2022 = _slang_select(_S2019, 3U,_S2021);
                    float _S2023 = (fcptTrackMedium((_S2007), (_S2016), (_S2017), (_S2018), (&tracking_1), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S2020), (_S2022), (_S2019)));
                    spread_3 = _S2023;
                }
                else
                {
                    if(_S1804)
                    {
                        uint _S2024 = noiseAddress(_S1454, b_10);
                        Random _S2025 = draw(_S2024, 10U);
                        float _S2026 = 3.0f * _S2025.value;
                        uint _S2027 = (U32_min((uint(_S2026)), (2U)));
                        float _S2028 = - (F32_log((1.0f - (_S2026 - float(_S2027))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S2027);
                        spread_3 = _S2028;
                    }
                    else
                    {
                        spread_3 = _S2015;
                    }
                }
                bool _S2029 = !(spread_3 < ((&hit_4)->distance));
                if(_S2029)
                {
                    _S1423 = int(2);
                    break;
                }
                fcptScattered((scatter_in_0), (extinction_in_0));
                if(_S1803)
                {
                    _S1809 = _S1650;
                }
                else
                {
                    _S1809 = false;
                }
                if(_S1809)
                {
                    uint _S2030 = b_10 + 1U;
                    uint _S2031 = (fcptMaxBounces());
                    _S1810 = _S2030 <= _S2031;
                }
                else
                {
                    _S1810 = false;
                }
                if(_S1810)
                {
                    float3  _S2032 = pathColor(throughput_11 * glowed_0, spectral_weight_1, wavelength_9);
                    float3  _S2033 = _S2032 / make_float3 (density_4);
                    float3  _S2034 = sel_8->glow + _S2033;
                    sel_8->glow = _S2034;
                }
                else
                {
                }
                glowed_0 = _S1424;
                uint b_11 = b_10 + 1U;
                uint _S2035 = (fcptMaxBounces());
                bool _S2036 = b_11 > _S2035;
                if(_S2036)
                {
                    _S1423 = int(1);
                    ended_0 = _S1425;
                    spread_3 = spread_2;
                    width_5 = width_4;
                    throughput_9 = throughput_11;
                    b_8 = b_11;
                    break;
                }
                float3  _S2037 = (&ray_3)->origin + make_float3 (spread_3) * (&ray_3)->unit_direction;
                (&ray_3)->origin = _S2037;
                bool _S2038 = !_S1803;
                if(_S2038)
                {
                    float3  _S2039 = flightWeight_0(scatter_in_0, extinction_in_0, spread_3, true);
                    float3  _S2040 = throughput_11 * _S2039;
                    throughput_9 = _S2040;
                }
                else
                {
                    if(_S1673)
                    {
                        float _S2041 = upsample(weight_2, wavelength_9);
                        float3  _S2042 = throughput_11 * make_float3 (_S2041);
                        throughput_9 = _S2042;
                    }
                    else
                    {
                        float3  _S2043 = throughput_11 * weight_2;
                        throughput_9 = _S2043;
                    }
                }
                uint _S2044 = stream(_S1454, b_11 + 320U);
                tracking_1 = _S2044;
                weight_2 = throughput_4;
                float width_8 = width_4 + spread_2 * spread_3;
                float _S2045 = spread_2 + 3.14159274101257324f;
                if(_S1650)
                {
                    _S1811 = true;
                }
                else
                {
                    bool _S2046 = b_11 == _S1442;
                    if(_S2046)
                    {
                        _S1811 = _S2038;
                    }
                    else
                    {
                        _S1811 = false;
                    }
                }
                if(_S1811)
                {
                    float3  _S2047 = (&ray_3)->origin;
                    float3  _S2048 = (&ray_3)->unit_direction;
                    float3  _S2049 = (&ray_3)->unit_direction;
                    uint _S2050 = noiseAddress(_S1454, b_11);
                    float3  _S2051 = extinction_in_0;
                    float3  _S2052 = extinction_in_0;
                    uint2  _S2053 = make_uint2 (_S2007);
                    float3  _S2054 = (&ray_3)->unit_direction;
                    uint _S2055 = arrivalLobe_0(b_11, (&prev_1)->lobe);
                    FKHit _S2056 = _S1696;
                    ShadowContext _S2057 = ShadowContext_x24init_0(_S2051, _S2052, _S2053, _S2054, b_11, _S2055, false, spread_3, width_8, &_S2056, false);
                    ShadowContext _S2058 = _S2057;
                    TreeSample _S2059 = sampleLightTree_0(_S2047, _S2048, _S2049, 0.0f, true, _S2050, &_S2058);
                    float _S2060 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S2059.dir));
                    uint _S2061 = (fcptMaxBounces());
                    bool _S2062 = b_11 < _S2061;
                    if(_S2062)
                    {
                        _S1812 = (_S2059.density) > 0.0f;
                    }
                    else
                    {
                        _S1812 = false;
                    }
                    float _S2063 = _slang_select(_S1812, _S2060,0.0f);
                    float3  _S2064 = throughput_9 * _S2059.radiance;
                    float _S2065 = powerHeuristic(_S2059.density, _S2063);
                    float3  _S2066 = pathColor(_S2064 * make_float3 (_S2060 * _S2065), spectral_weight_1, wavelength_9);
                    f_11 = _S2066;
                }
                else
                {
                    f_11 = _S1424;
                }
                if(replay_2)
                {
                    _S1812 = b_11 == _S1442;
                }
                else
                {
                    _S1812 = false;
                }
                if(_S1812)
                {
                    bool _S2067 = _S1429 == 2U;
                    if(_S2067)
                    {
                        float _S2068 = resamplingTarget(f_11);
                        _S1813 = _S2068 > 0.0f;
                    }
                    else
                    {
                        _S1813 = false;
                    }
                    if(_S1813)
                    {
                        Shift _S2069 = Shift_x24init_0(f_11, 1.0f);
                        _S1423 = int(1);
                        ended_0 = _S2069;
                        spread_3 = _S2045;
                        width_5 = width_8;
                        b_8 = b_11;
                        break;
                    }
                    _S1423 = int(1);
                    ended_0 = _S1425;
                    spread_3 = _S2045;
                    width_5 = width_8;
                    b_8 = b_11;
                    break;
                }
                if(replay_2)
                {
                    uint _S2070 = (fcptMaxBounces());
                    _S1813 = b_11 >= _S2070;
                }
                else
                {
                    _S1813 = false;
                }
                if(_S1813)
                {
                    _S1423 = int(1);
                    ended_0 = _S1425;
                    spread_3 = _S2045;
                    width_5 = width_8;
                    b_8 = b_11;
                    break;
                }
                if(_S1650)
                {
                    Reservoir candidate_9 = _S2006;
                    uint _S2071 = extractBits_0(_S2006.path, 24U, 8U);
                    uint _S2072 = insertBits_0(0U, _S2071, 24U, 8U);
                    uint _S2073 = extractBits_0(_S2006.path, 10U, 2U);
                    bool _S2074 = _S2073 == 1U;
                    if(_S2074)
                    {
                        float3  _S2075 = safeDivide(f_11, chain_throughput_1);
                        (&candidate_9)->radiance = _S2075;
                    }
                    else
                    {
                        uint _S2076 = insertBits_0(_S2072, b_11 + 1U, 5U, 5U);
                        uint _S2077 = insertBits_0(_S2076, 2U, 10U, 2U);
                        (&candidate_9)->path = _S2077;
                    }
                    Reservoir _S2078 = withEnd(candidate_9, 0U, b_11, f_11);
                    offer(sel_8, _S2078, f_11 * make_float3 (scale_4) / make_float3 (density_4));
                    float _S2079 = survivalProbability(abs_0(throughput_9), density_4);
                    uint _S2080 = (fcptMaxBounces());
                    bool _S2081 = b_11 >= _S2080;
                    if(_S2081)
                    {
                        _S1814 = true;
                    }
                    else
                    {
                        bool _S2082 = _S2079 < 1.0f;
                        if(_S2082)
                        {
                            uint _S2083 = noiseAddress(_S1454, b_11);
                            Random _S2084 = draw(_S2083, 8U);
                            _S1814 = _S2079 < (_S2084.value);
                        }
                        else
                        {
                            _S1814 = false;
                        }
                    }
                    if(_S1814)
                    {
                        _S1423 = int(1);
                        ended_0 = _S1425;
                        spread_3 = _S2045;
                        width_5 = width_8;
                        b_8 = b_11;
                        break;
                    }
                    float _S2085 = density_4 * _S2079;
                    density_4 = _S2085;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S2086 = noiseAddress(_S1454, b_11);
                float3  _S2087 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S2086, &phase_pdf_1);
                (&ray_3)->unit_direction = _S2087;
                NEEVertex _S2088 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_3)->origin, _S1424, (&ray_3)->origin);
                nee_vertex_1 = _S2088;
                Vertex _S2089 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_5);
                prev_1 = _S2089;
                float _S2090 = (&prev_1)->pdf;
                FKRay _S2091 = ray_3;
                FKHit _S2092 = (fcptTraverseInstanceBVH((_S2091), (true), (4.294967296e+09f), (false), (_S1696), (false)));
                hit_4 = _S2092;
                b_10 = b_11;
                throughput_11 = throughput_9;
                spread_2 = _S2045;
                width_4 = width_8;
                sky_pdf_2 = _S2090;
            }
            if(_S1423 != int(2))
            {
                spread_2 = spread_3;
                width_4 = width_5;
                b_10 = b_8;
                _S1808 = true;
                break;
            }
            ended_0 = _S1425;
            throughput_9 = throughput_11;
            _S1808 = false;
            break;
        }
        if(_S1808)
        {
            return ended_0;
        }
        if(viewed_1)
        {
            _S1809 = b_10 == b_7;
        }
        else
        {
            _S1809 = false;
        }
        bool _S2093 = ((&hit_4)->instance_index) == 4294967295U;
        if(_S2093)
        {
            uint _S2094 = (fcptMaxBounces());
            bool _S2095 = b_10 >= _S2094;
            if(_S2095)
            {
                passes_0 = !straight_0;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                return _S1425;
            }
            Reservoir _S2096 = chain_1;
            FKRay _S2097 = ray_3;
            Vertex _S2098 = prev_1;
            NEEVertex _S2099 = nee_vertex_1;
            Shift _S2100 = escape_0(r_8, replay_2, _S1442, _S1429, _S1427, _S1430, scale_4, _S1456, &_S2096, chain_throughput_1, b_10, &_S2097, throughput_9, density_4, &_S2098, &_S2099, sky_pdf_2, spectral_weight_1, wavelength_9, sel_8);
            return _S2100;
        }
        FKHit _S2101 = hit_4;
        uint _S2102 = filling_2;
        float3  _S2103 = scatter_in_0;
        float3  _S2104 = extinction_in_0;
        float3  _S2105 = weight_2;
        float3  _S2106 = glowed_0;
        uint _S2107 = (fcptMaxBounces());
        bool _S2108 = b_10 >= _S2107;
        float3  _S2109 = _slang_select(_S2108, _S1424,_S2106);
        float3  _S2110 = (&ray_3)->origin + make_float3 (_S2101.distance) * (&ray_3)->unit_direction;
        (&ray_3)->origin = _S2110;
        bool _S2111 = (fcptVaryingUsed());
        if(_S2111)
        {
            _S1810 = _S2102 != 4294967295U;
        }
        else
        {
            _S1810 = false;
        }
        if(_S1810)
        {
            if(_S1650)
            {
                float3  _S2112 = pathColor(throughput_9 * _S2109, spectral_weight_1, wavelength_9);
                float3  _S2113 = _S2112 / make_float3 (density_4);
                float3  _S2114 = sel_8->glow + _S2113;
                sel_8->glow = _S2114;
            }
            else
            {
            }
            float3  _S2115 = throughput_9 * _S2105;
            throughput_11 = _S2115;
        }
        else
        {
            bool _S2116 = any_1(_S2104 > _S1424);
            if(_S2116)
            {
                float3  _S2117 = flightWeight_0(_S2103, _S2104, _S2101.distance, false);
                float3  _S2118 = throughput_9 * _S2117;
                throughput_11 = _S2118;
            }
            else
            {
                throughput_11 = throughput_9;
            }
        }
        float width_9 = width_4 + spread_2 * _S2101.distance;
        viewed_0 = _S1809;
        width_3 = width_9;
        throughput_3 = throughput_11;
        density_3 = density_4;
        sky_pdf_1 = sky_pdf_2;
        spread_1 = spread_2;
        uint _S1998 = b_10 + 1U;
        raster_1 = _S1571;
        b_7 = _S1998;
        layer_1 = _S1997;
    }
    return _S1425;
}

__device__ static const FixedArray<float, 4>  HAIR_TILTS_0 = { {
    -2.0f, 1.0f, 4.0f, 0.0f
} };
__device__ static const FixedArray<float, 4>  HAIR_WIDTHS_0 = { {
    1.0f, 0.5f, 2.0f, 2.0f
} };
static __device__ float3  clamp_1(float3  x_24, float3  minBound_1, float3  maxBound_1)
{
    return min_1(max_0(x_24, minBound_1), maxBound_1);
}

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
    Random _S2119 = pcg(state_4);
    Random _S2120 = pcg(_S2119.state);
    float _S2121 = 6.28318548202514648f * _S2119.value;
    float _S2122 = (F32_sqrt((-2.0f * clamp_0((F32_log((_S2120.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S2120.state, _S2122 * (F32_cos((_S2121))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_5, float3  value_2)
{
    RandomSphere _S2123;
    (&_S2123)->state = state_5;
    (&_S2123)->value = value_2;
    return _S2123;
}

__device__ RandomSphere random_sphere(uint state_6)
{
    Random _S2124 = normal_distribution(state_6);
    Random _S2125 = normal_distribution(_S2124.state);
    Random _S2126 = normal_distribution(_S2125.state);
    float3  _S2127 = make_float3 (_S2124.value, _S2125.value, _S2126.value);
    float3  _S2128 = ((((_S2127)) * make_float3(rnorm3df(((_S2127)).x, ((_S2127)).y, ((_S2127)).z))));
    return RandomSphere_x24init_0(_S2126.state, _S2128);
}

__device__ float3  worldToTangent(float3  v_12, float3  n_14)
{
    float3  a_10 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S2129 = (F32_abs((dot_0(n_14, a_10)))) > 0.9999847412109375f;
    float3  a_11;
    if(_S2129)
    {
        float3  _S2130 = make_float3 (1.0f, 0.0f, 0.0f);
        a_11 = _S2130;
    }
    else
    {
        a_11 = a_10;
    }
    float3  _S2131 = cross_0(n_14, a_11);
    float3  _S2132 = ((((_S2131)) * make_float3(rnorm3df(((_S2131)).x, ((_S2131)).y, ((_S2131)).z))));
    float3  _S2133 = cross_0(n_14, _S2132);
    return make_float3 (dot_0(v_12, _S2132), dot_0(v_12, n_14), dot_0(v_12, _S2133));
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_15)
{
    float3  t_12;
    float3  _S2134 = p1_0 - p0_0;
    float3  _S2135 = p2_0 - p0_0;
    float2  _S2136 = uv1_0 - uv0_0;
    float2  _S2137 = uv2_0 - uv0_0;
    float _S2138 = _S2136.x;
    float _S2139 = _S2137.y;
    float _S2140 = _S2136.y;
    float _S2141 = _S2137.x;
    float _S2142 = _S2138 * _S2139 - _S2140 * _S2141;
    float _S2143 = 1.0f / _S2142;
    float3  t_13 = (_S2134 * make_float3 (_S2139) - _S2135 * make_float3 (_S2140)) * make_float3 (_S2143);
    float3  _S2144 = (_S2135 * make_float3 (_S2138) - _S2134 * make_float3 (_S2141)) * make_float3 (_S2143);
    for(;;)
    {
        float3  _S2145 = t_13 - n_15 * make_float3 (dot_0(n_15, t_13));
        bool _S2146 = (dot_0(_S2145, _S2145)) > 0.0f;
        if(_S2146)
        {
            float3  _S2147 = ((((_S2145)) * make_float3(rnorm3df(((_S2145)).x, ((_S2145)).y, ((_S2145)).z))));
            t_12 = _S2147;
            break;
        }
        float3  _S2148 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_15);
        float3  _S2149 = ((((_S2148)) * make_float3(rnorm3df(((_S2148)).x, ((_S2148)).y, ((_S2148)).z))));
        t_12 = _S2149;
        break;
    }
    bool _S2150 = (dot_0(cross_0(n_15, t_12), _S2144)) > 0.0f;
    if(_S2150)
    {
        float3  _S2151 = negate_0(t_12);
        t_12 = _S2151;
    }
    float3  _S2152 = cross_0(n_15, t_12);
    return makeMatrix<float, 3, 3> (t_12, _S2152, n_15);
}

__device__ float3  tangentToWorldNormalMap(float3  v_13, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_13, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_4, float3  uvw_0, float3  position_1)
{
    float3  _S2153 = t1_0 - t0_0;
    float3  _S2154 = t2_2 - t0_0;
    float3  _S2155 = t2_2 - t1_0;
    float _S2156 = (F32_min((length_0(_S2153)), ((F32_min((length_0(_S2154)), (length_0(_S2155)))))));
    float3  _S2157 = make_float3 (distance_1(position_1, t0_0), distance_1(position_1, t1_0), distance_1(position_1, t2_2));
    float3  _S2158 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S2159 = dot_0(geometry_n_4, _S2158);
    float3  _S2160 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S2161 = dot_0(geometry_n_4, _S2160);
    float3  _S2162 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S2163 = acos_0(min_1(abs_0(make_float3 (_S2159, _S2161, dot_0(geometry_n_4, _S2162))), make_float3 (1.0f)));
    float3  _S2164 = clamp_1(tan_0(_S2163), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_0(dot_0(_S2157 * _S2164, uvw_0), 0.0f, _S2156 * 0.125f);
}

__device__ bool passesLight(float transmission_2, float3  translucent_1)
{
    bool _S2165 = transmission_2 > 0.0f;
    bool _S2166;
    if(_S2165)
    {
        _S2166 = true;
    }
    else
    {
        float _S2167 = rgb_to_greyscale(translucent_1);
        _S2166 = _S2167 > 0.0f;
    }
    return _S2166;
}

__device__ Weights normalWeights(float3  in_dir_13, float3  n_16, BSDFMaterial material_29, float eta_i_10, float eta_o_9)
{
    float3  _S2168 = negate_0(in_dir_13);
    float _S2169 = sign_0(dot_0(n_16, _S2168));
    float3  _S2170 = n_16 * make_float3 (_S2169);
    CoatFrame _S2171 = coatFrame(material_29, _S2170);
    float3  _S2172 = make_float3 (0.0f);
    bool _S2173 = (material_29.coat) > 0.0f;
    float3  _S2174 = _slang_select(_S2173, _S2171.normal,_S2172);
    AnisotropicFrame _S2175 = anisotropicFrame(material_29, _S2170);
    SheenProfile _S2176 = sheenProfile(_S2168, _S2170, material_29);
    float3  _S2177 = coatSeries(_S2171, material_29);
    Weights _S2178 = lobeWeights(in_dir_13, _S2168, _S2170, _S2170, _S2174, _S2170, _S2174, _S2175, _S2176, _S2171, _S2177, material_29, eta_i_10, eta_o_9);
    return _S2178;
}

__device__ float stratifiedWavelengthU(uint pixel_1, uint n_17, float u_4)
{
    uint _S2179 = wavelengthStratum(pixel_1, n_17);
    return (float(_S2179) + u_4) / 128.0f;
}

__device__ float3  straightThrough(BSDFMaterial material_30)
{
    return make_float3 (material_30.transmission * (1.0f - material_30.metallic)) * sqrt_0(material_30.albedo);
}

__device__ float hairRow(float3  in_dir_14, float3  t_14, float3  out_dir_3, uint p_14, float w_20, float alpha_9, uint nt_0)
{
    uint _S2180 = p_14 % 4U;
    float _S2181 = w_20 * HAIR_WIDTHS_0[_S2180];
    float _S2182 = (F32_asin((clamp_0(dot_0(out_dir_3, t_14), -1.0f, 1.0f)))) - (F32_asin((clamp_0(dot_0(in_dir_14, t_14), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S2180] * alpha_9;
    return ((F32_asinh((_S2182 / _S2181))) / (F32_asinh((3.14159274101257324f / _S2181))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_15, float3  t_15, float3  out_dir_4, uint np_0)
{
    float3  _S2183 = worldToTangent(out_dir_4, t_15);
    float3  _S2184 = worldToTangent(in_dir_15, t_15);
    return (F32_frac((((F32_atan2((_S2183.z), (_S2183.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S2184.z), (1.17549435082228751e-38f - _S2184.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_16, float3  t_16, uint p_15, float row_0, float column_0, float w_21, float alpha_10, uint nt_1, uint np_1)
{
    float3  _S2185 = worldToTangent(in_dir_16, t_16);
    uint _S2186 = p_15 % 4U;
    float _S2187 = w_21 * HAIR_WIDTHS_0[_S2186];
    float _S2188 = (F32_asin((clamp_0(dot_0(in_dir_16, t_16), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S2186] * alpha_10 + _S2187 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S2187))))));
    float _S2189 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S2185.z), (1.17549435082228751e-38f - _S2185.x)));
    float _S2190 = (F32_cos((_S2188)));
    float3  _S2191 = tangentToWorld(make_float3 (_S2190 * (F32_cos((_S2189))), (F32_sin((_S2188))), _S2190 * (F32_sin((_S2189)))), t_16);
    return _S2191;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_18, BSDFMaterial material_31, float coverage_1)
{
    float3  through_3;
    if((material_31.ior) == 1.0f)
    {
        float3  _S2192 = straightThrough(material_31);
        through_3 = _S2192;
    }
    else
    {
        through_3 = make_float3 (0.0f);
    }
    CoatFrame _S2193 = coatFrame(material_31, n_18);
    bool _S2194 = (_S2193.ior) > 0.0f;
    if(_S2194)
    {
        float _S2195 = fresnel((F32_abs((dot_0(_S2193.normal, toward_1)))), 1.0f, _S2193.ior);
        float3  _S2196 = mix_0(make_float3 (1.0f), make_float3 (1.0f - _S2195) * material_31.coat_tint, material_31.coat);
        float3  through_4 = through_3 * _S2196;
        through_3 = through_4;
    }
    return through_3 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ Shift walk_hook(Domain dom_9, Reservoir r_9, bool replay_3, float scale_5, Selection * sel_9)
{
    Domain _S2197 = dom_9;
    Reservoir _S2198 = r_9;
    Shift _S2199 = walk_0(&_S2197, &_S2198, replay_3, scale_5, sel_9);
    return _S2199;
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
        uint _S2200 = size_1 - 1U;
        uint _S2201 = (x_27 + size_1 / 2U) & _S2200;
        bool _S2202 = i_28 < 2U;
        uint _S2203 = _slang_select(_S2202, x_27,_S2201);
        uint l_5 = _S2203;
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
            uint _S2204 = hash(((r_10 ^ (t_17 << 16U)) ^ (k_4 << 28U)) ^ ((i_28 & 1U) << 31U));
            uint _S2205 = l_5 ^ (_S2204 & _S2200);
            uint k_5 = k_4 + 1U;
            l_5 = r_10;
            r_10 = _S2205;
            k_4 = k_5;
        }
        uint _S2206 = l_5 + r_10 * size_1;
        uint _S2207 = size_1 * size_1;
        uint _S2208;
        if(_S2207 >= 65536U)
        {
            uint _S2209 = _S2206 / (_S2207 / 65536U);
            _S2208 = _S2209;
        }
        else
        {
            uint _S2210 = 65536U / _S2207;
            _S2208 = _S2206 * _S2210;
        }
        ranks_0[i_28] = _S2208;
        uint i_29 = i_28 + 1U;
        i_28 = i_29;
    }
    bool _S2211 = (ranks_0[int(0)]) == 65535U;
    bool _S2212;
    if(_S2211)
    {
        _S2212 = (ranks_0[int(1)]) == 65535U;
    }
    else
    {
        _S2212 = false;
    }
    bool _S2213 = (ranks_0[int(2)]) == 65535U;
    bool _S2214;
    if(_S2213)
    {
        _S2214 = (ranks_0[int(3)]) == 65535U;
    }
    else
    {
        _S2214 = false;
    }
    if(_S2212)
    {
        _S2212 = (ranks_0[int(3)]) != 65535U;
    }
    else
    {
        _S2212 = false;
    }
    if(_S2212)
    {
        _S2212 = true;
    }
    else
    {
        if(_S2214)
        {
            _S2212 = (ranks_0[int(1)]) != 65535U;
        }
        else
        {
            _S2212 = false;
        }
    }
    uint _S2215 = ranks_0[int(0)];
    uint _S2216 = ranks_0[int(1)];
    uint _S2217 = ranks_0[int(3)];
    uint _S2218 = _slang_select(_S2212, _S2217,_S2216);
    return _S2215 | (_S2218 << 16U);
}

__device__ uint3  noiseBlock(uint sweep_0, uint colour_0, uint block_0, uint size_2)
{
    uint _S2219 = hash(sweep_0 * 7919U + 1U);
    uint _S2220 = size_2 / 16U;
    uint _S2221 = block_0 % _S2220;
    uint _S2222 = block_0 / _S2220;
    uint _S2223 = _S2222 % _S2220;
    uint _S2224 = block_0 / (_S2220 * _S2220);
    uint3  _S2225 = make_uint3 (_S2221, _S2223, _S2224);
    uint3  _S2226 = make_uint3 (colour_0 & 1U, (colour_0 >> 1U) & 1U, colour_0 >> 2U);
    return _S2225 * make_uint3 (16U) + _S2226 * make_uint3 (8U) + make_uint3 (_S2219 & 7U, (_S2219 >> 3U) & 7U, (_S2219 >> 6U) & 7U);
}

#undef Matrix
