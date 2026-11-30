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
    uint _S255 = _S254.x;
    bool _S256 = _S255 == 2U;
    if(_S256)
    {
        _S250 = (_S254.w) == 0U;
    }
    else
    {
        _S250 = false;
    }
    if(_S250)
    {
        FKLight _S257 = (fcptLight((_S254.y)));
        float _S258 = sphereDensity(_S257.position, _S257.variance, start_3);
        return probability_1 * _S258;
    }
    bool _S259 = _S255 != 2U;
    uint triangle_index_1;
    if(_S259)
    {
        uint _S260 = (fcptTriangleOffset((_S254.y)));
        uint _S261 = _S260 + _S254.z;
        triangle_index_1 = _S261;
    }
    else
    {
        triangle_index_1 = 4294967295U;
    }
    Matrix<float, 3, 3>  _S262 = (fcptWorldTriangle((_S254.y), (triangle_index_1)));
    float3  _S263 = cross_0(_S262.rows[int(1)] - _S262.rows[int(0)], _S262.rows[int(2)] - _S262.rows[int(0)]);
    uint _S264 = _S254.w;
    bool _S265 = _S264 == 1U;
    float _S266 = _slang_select(_S265, 8.0f,1.0f);
    bool _S267 = _S264 == 2U;
    float _S268 = _slang_select(_S267, 6.28318548202514648f,_S266);
    float _S269 = solidAngle(probability_1, _S263 * make_float3 (_S268), light_point_0 - start_3);
    return _S269;
}

static __device__ float3  environment_0(float3  dir_3, uint depth_0, uint lobe_0)
{
    uint2  _S270 = (fcptEnvironmentMapSize());
    bool _S271 = all_0(_S270 > make_uint2 (1U));
    if(_S271)
    {
        float3  _S272 = (fcptEnvMapSample((dir_3), (depth_0), (lobe_0)));
        return _S272;
    }
    float3  _S273 = (fcptAmbient());
    return _S273;
}

static __device__ bool environmentMapped_0()
{
    uint2  _S274 = (fcptEnvironmentCdfSize());
    bool _S275 = !all_0(_S274 > make_uint2 (1U));
    if(_S275)
    {
        return false;
    }
    uint2  _S276 = (fcptEnvironmentMapSize());
    return all_0(_S276 > make_uint2 (1U));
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
    uint2  _S277 = (fcptEnvironmentCdfSize());
    uint2  _S278 = _S277 - make_uint2 (1U, 0U);
    float3  _S279 = skyFrame_0(dir_4);
    float2  _S280 = make_float2 ((F32_atan2((- _S279.z), (- _S279.x))) / 6.28318548202514648f + 0.5f, (F32_acos((clamp_0(_S279.y, -1.0f, 1.0f)))) / 3.14159274101257324f);
    float2  _S281 = make_float2 ((float)_S278.x, (float)_S278.y);
    float2  _S282 = _S280 * _S281;
    uint2  _S283 = make_uint2 ((uint)_S282.x, (uint)_S282.y);
    uint2  _S284 = min_0(_S283, _S278 - make_uint2 (1U));
    float4  _S285 = (fcptEnvironmentCdf((_S284)));
    float _S286 = _S285.y;
    uint _S287 = _S278.x;
    float4  _S288 = (fcptEnvironmentCdf((make_uint2 (_S287, _S284.y))));
    float _S289 = _S286 * _S288.y;
    return _S289 * float(_S287 * _S278.y) / (19.73921012878417969f * length_1(float2 {_S279.x, _S279.z}));
}

static __device__ float escapeWeight_0(float pdf_0, float3  dir_5)
{
    bool _S290 = pdf_0 <= 0.0f;
    bool _S291;
    if(_S290)
    {
        _S291 = true;
    }
    else
    {
        bool _S292 = environmentMapped_0();
        _S291 = !_S292;
    }
    if(_S291)
    {
        return 1.0f;
    }
    float _S293 = environmentPdf_0(dir_5);
    return pdf_0 / (pdf_0 + _S293);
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
    uint _S294 = hash(index_0);
    uint _S295 = hash(seed_3 ^ _S294);
    return _S295;
}

__device__ uint2  noiseOffset(uint k_0, uint size_0)
{
    return ((make_uint2 (k_0 * 3242174889U, k_0 * 2447445414U) >> make_uint2 (16U)) * make_uint2 (size_0)) >> make_uint2 (16U);
}

static __device__ uint noiseTexel_0(uint address_0, uint variable_0)
{
    uint _S296 = address_0 >> 22U;
    uint _S297 = _S296 / 32U;
    uint _S298 = (fkBlueNoiseSize());
    uint _S299 = variable_0 & 2147483647U;
    uint _S300 = stream(_S297, _S299);
    uint2  _S301 = make_uint2 (address_0 & 2047U, (address_0 >> 11U) & 2047U);
    uint2  _S302 = noiseOffset(_S299, _S298);
    uint2  _S303 = _S301 + _S302;
    uint2  _S304 = noiseOffset(4096U + _S297, _S298);
    uint2  _S305 = (_S303 + _S304 + make_uint2 (_S300, _S300 >> 16U)) & make_uint2 (_S298 - 1U);
    uint _S306 = (fkBlueNoise((_S305.x), (_S305.y), ((_S296 + ((_S297 * 2654435769U) >> 27U)) % 32U)));
    return _S306;
}

struct Random
{
    uint state;
    float value;
};

static __device__ Random Random_x24init_0(uint state_0, float value_0)
{
    Random _S307;
    (&_S307)->state = state_0;
    (&_S307)->value = value_0;
    return _S307;
}

__device__ Random pcg(uint state_1)
{
    uint _S308 = hash(state_1);
    float value_1 = float(_S308 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S308, value_1);
}

static __device__ float noiseValue_0(uint rank_0)
{
    return (float(rank_0 & 65535U) + 0.5f) / 6.5536e+04f;
}

__device__ __noinline__ float2  drawPair(uint address_1, uint variable_1)
{
    uint _S309 = noiseTexel_0(address_1, variable_1);
    bool _S310 = _S309 == 4294967295U;
    if(_S310)
    {
        uint _S311 = stream(address_1, variable_1);
        Random _S312 = pcg(_S311);
        Random _S313 = pcg(_S312.state);
        return make_float2 (_S312.value, _S313.value);
    }
    float _S314 = noiseValue_0(_S309);
    float _S315 = noiseValue_0(_S309 >> 16U);
    return make_float2 (_S314, _S315);
}

static __device__ SkySample SkySample_x24init_0(float3  dir_6, float3  radiance_0, float3  color_0, uint random_state_2)
{
    SkySample _S316;
    (&_S316)->dir = dir_6;
    (&_S316)->radiance = radiance_0;
    (&_S316)->color = color_0;
    (&_S316)->random_state = random_state_2;
    return _S316;
}

__device__ static const FixedArray<float, 243>  SPECTRAL_PRIMARIES_0 = { {
    0.028201999142766f, 9.99999997475242708e-07f, 0.97179698944091797f, 0.02820000052452087f, 0.0f, 0.97180002927780151f, 0.02819300070405006f, 0.0f, 0.97180700302124023f, 0.0281750001013279f, 0.0f, 0.9718250036239624f, 0.02813299931585789f, 0.0f, 0.97186702489852905f, 0.02804199978709221f, 0.0f, 0.9719579815864563f, 0.02786399982869625f, 0.0f, 0.97213602066040039f, 0.0275299996137619f, 0.0f, 0.9724699854850769f, 0.02692800015211105f, 0.0f, 0.97307199239730835f, 0.02592499926686287f, 0.0f, 0.97407501935958862f, 0.02444599941372871f, 0.0f, 0.97555398941040039f, 0.02258899994194508f, 0.0f, 0.97741097211837769f, 0.02068600058555603f, 0.0f, 0.97931402921676636f, 0.01939599961042404f, 0.0f, 0.98060399293899536f, 0.01972600072622299f, 0.0f, 0.9802740216255188f, 0.02305700071156025f, 0.0f, 0.97694301605224609f, 0.0282990001142025f, 0.00548999989405274f, 0.96621102094650269f, 0.02276800014078617f, 0.04560500010848045f, 0.93162697553634644f, 0.0118180001154542f, 0.11352799832820892f, 0.87465399503707886f, 0.00192399998195469f, 0.20037899911403656f, 0.79769700765609741f, 0.0f, 0.29692500829696655f, 0.70307499170303345f, 0.0f, 0.40064999461174011f, 0.5993499755859375f, 0.0f, 0.50742298364639282f, 0.49257698655128479f, 0.0f, 0.61289197206497192f, 0.38710799813270569f, 0.0f, 0.71311402320861816f, 0.28688600659370422f, 0.0f, 0.8042140007019043f, 0.1957859992980957f, 0.0f, 0.88220900297164917f, 0.11779099702835083f, 0.0f, 0.94313102960586548f, 0.05686900019645691f, 0.0f, 0.98336499929428101f, 0.01663500070571899f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99855601787567139f, 0.00144400005228817f, 0.0f, 0.97892600297927856f, 0.02107400074601173f, 0.03028500080108643f, 0.92923498153686523f, 0.04047999903559685f, 0.10447199642658234f, 0.84615302085876465f, 0.04937500134110451f, 0.21104000508785248f, 0.73897498846054077f, 0.04998499900102615f, 0.33820000290870667f, 0.61719298362731934f, 0.04460699856281281f, 0.47420701384544373f, 0.49019300937652588f, 0.03559999912977219f, 0.60847699642181396f, 0.3664110004901886f, 0.02511199936270714f, 0.73185497522354126f, 0.25317299365997314f, 0.01497200038284063f, 0.83687901496887207f, 0.15642799437046051f, 0.00669299997389317f, 0.91802400350570679f, 0.08053100109100342f, 0.00144499994348735f, 0.97194302082061768f, 0.02805699966847897f, 0.0f, 0.99879997968673706f, 0.00120000005699694f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999701976776123f, 9.99999997475242708e-07f, 1.99999999495048542e-06f, 0.99999499320983887f, 1.99999999495048542e-06f, 3.00000010611256585e-06f, 0.99999302625656128f, 1.99999999495048542e-06f, 4.99999987368937582e-06f, 0.99998897314071655f, 3.99999998990097083e-06f, 7.00000009601353668e-06f, 0.9999840259552002f, 6.00000021222513169e-06f, 0.00000999999974738f, 0.99997901916503906f, 0.0000079999999798f, 0.00001299999985349f, 0.99997401237487793f, 0.00000999999974738f, 0.0000159999999596f, 0.99997299909591675f, 0.00001200000042445f, 0.00001499999962107f, 0.99996697902679443f, 0.00001499999962107f, 0.00001800000063668f, 0.9999690055847168f, 0.00001499999962107f, 0.0000159999999596f, 0.9999619722366333f, 0.00001700000029814f, 0.00002099999983329f
} };
__device__ float upsample(float3  rgb_0, float wavelength_0)
{
    float _S317 = clamp_0((wavelength_0 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S318 = (U32_min((uint(_S317)), (79U)));
    uint _S319 = 3U * _S318;
    float3  _S320 = make_float3 (SPECTRAL_PRIMARIES_0[_S319], SPECTRAL_PRIMARIES_0[_S319 + 1U], SPECTRAL_PRIMARIES_0[_S319 + 2U]);
    float3  _S321 = make_float3 (SPECTRAL_PRIMARIES_0[_S319 + 3U], SPECTRAL_PRIMARIES_0[_S319 + 4U], SPECTRAL_PRIMARIES_0[_S319 + 5U]);
    return dot_0(rgb_0, _S320 + (_S321 - _S320) * make_float3 (_S317 - float(_S318)));
}

__device__ BSDFMaterial atWavelength(BSDFMaterial material_0, float wavelength_1)
{
    BSDFMaterial at_0 = material_0;
    float _S322 = upsample(material_0.albedo, wavelength_1);
    float3  _S323 = make_float3 (_S322);
    (&at_0)->albedo = _S323;
    float _S324 = upsample(material_0.emissive, wavelength_1);
    float3  _S325 = make_float3 (_S324);
    (&at_0)->emissive = _S325;
    float _S326 = upsample(material_0.absorption, wavelength_1);
    float3  _S327 = make_float3 (_S326);
    (&at_0)->absorption = _S327;
    float _S328 = upsample(material_0.specular_tint, wavelength_1);
    float3  _S329 = make_float3 (_S328);
    (&at_0)->specular_tint = _S329;
    float _S330 = upsample(material_0.translucent, wavelength_1);
    float3  _S331 = make_float3 (_S330);
    (&at_0)->translucent = _S331;
    float _S332 = upsample(material_0.sheen, wavelength_1);
    float3  _S333 = make_float3 (_S332);
    (&at_0)->sheen = _S333;
    float _S334 = upsample(material_0.coat_tint, wavelength_1);
    float3  _S335 = make_float3 (_S334);
    (&at_0)->coat_tint = _S335;
    return at_0;
}

__device__ BSDFMaterial pathMaterial(BSDFMaterial material_1, float wavelength_2)
{
    BSDFMaterial _S336;
    if(wavelength_2 > 0.0f)
    {
        BSDFMaterial _S337 = atWavelength(material_1, wavelength_2);
        _S336 = _S337;
    }
    else
    {
        _S336 = material_1;
    }
    return _S336;
}

static __device__ float3  negate_0(float3  x_12)
{
    return - x_12;
}

static __device__ float sign_0(float e_0)
{
    bool _S338 = e_0 < 0.0f;
    float _S339 = _slang_select(_S338, -1.0f,0.0f);
    bool _S340 = e_0 > 0.0f;
    float _S341 = _slang_select(_S340, 1.0f,_S339);
    return _S341;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S342;
    (&_S342)->tangent = tangent_0;
    (&_S342)->alphas = alphas_0;
    return _S342;
}

__device__ float3  tangentToWorld(float3  v_0, float3  n_1)
{
    float3  a_1 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S343 = (F32_abs((dot_0(n_1, a_1)))) > 0.9999847412109375f;
    float3  a_2;
    if(_S343)
    {
        float3  _S344 = make_float3 (1.0f, 0.0f, 0.0f);
        a_2 = _S344;
    }
    else
    {
        a_2 = a_1;
    }
    float3  _S345 = cross_0(n_1, a_2);
    float3  _S346 = ((((_S345)) * make_float3(rnorm3df(((_S345)).x, ((_S345)).y, ((_S345)).z))));
    float3  _S347 = cross_0(n_1, _S346);
    return make_float3 (v_0.x) * _S346 + make_float3 (v_0.y) * n_1 + make_float3 (v_0.z) * _S347;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_2, float3  n_i_0)
{
    float3  _S348;
    float _S349 = material_2.roughness;
    float _S350 = _S349 * _S349;
    bool _S351 = (material_2.anisotropy) == 0.0f;
    bool _S352;
    if(_S351)
    {
        _S352 = true;
    }
    else
    {
        _S352 = !(_S350 > 0.0f);
    }
    if(_S352)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    for(;;)
    {
        float3  _S353 = material_2.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_2.tangent));
        bool _S354 = (dot_0(_S353, _S353)) > 0.0f;
        if(_S354)
        {
            float3  _S355 = ((((_S353)) * make_float3(rnorm3df(((_S353)).x, ((_S353)).y, ((_S353)).z))));
            _S348 = _S355;
            break;
        }
        float3  _S356 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
        float3  _S357 = ((((_S356)) * make_float3(rnorm3df(((_S356)).x, ((_S356)).y, ((_S356)).z))));
        _S348 = _S357;
        break;
    }
    float _S358 = 6.28318548202514648f * material_2.anisotropic_rotation;
    float _S359 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_2.anisotropy))))));
    float _S360 = 1.0f / _S359;
    bool _S361 = (material_2.anisotropy) < 0.0f;
    float _S362 = _slang_select(_S361, _S360,_S359);
    return AnisotropicFrame_x24init_0(_S348 * make_float3 ((F32_cos((_S358)))) + cross_0(n_i_0, _S348) * make_float3 ((F32_sin((_S358)))), make_float2 (_S350 / _S362, _S350 * _S362));
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S363;
    (&_S363)->on = on_0;
    (&_S363)->albedo = albedo_0;
    return _S363;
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
    SheenProfile _S364 = SheenProfile_x24init_0(false, 0.0f);
    float _S365 = rgb_to_greyscale(material_3.sheen);
    bool _S366 = _S365 > 0.0f;
    SheenProfile profile_0;
    if(_S366)
    {
        float _S367 = clamp_0((F32_sqrt(((F32_max((dot_0(n_i_1, v_1)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S368 = (U32_min((uint(_S367)), (22U)));
        float _S369 = (F32_sqrt((0.05000000074505806f)));
        float _S370 = (F32_sqrt((0.00999999977648258f)));
        bool _S371 = (material_3.velvet) > 0.0f;
        float _S372 = _slang_select(_S371, _S370,_S369);
        float _S373 = (clamp_0((F32_sqrt(((F32_max((material_3.sheen_roughness), (0.0f)))))), _S372, 1.0f) - _S372) / (1.0f - _S372) * 23.0f;
        uint _S374 = (U32_min((uint(_S373)), (22U)));
        uint _S375 = _S368 * 24U + _S374;
        float _S376 = _S367 - float(_S368);
        float _S377 = _S373 - float(_S374);
        if(_S371)
        {
            uint _S378 = _S375 + 24U;
            float _S379 = VELVET_ALBEDO_0[_S375] + (VELVET_ALBEDO_0[_S378] - VELVET_ALBEDO_0[_S375]) * _S376;
            uint _S380 = _S375 + 1U;
            float _S381 = VELVET_ALBEDO_0[_S380] + (VELVET_ALBEDO_0[_S378 + 1U] - VELVET_ALBEDO_0[_S380]) * _S376;
            SheenProfile _S382 = SheenProfile_x24init_0(true, _S379 + (_S381 - _S379) * _S377);
            profile_0 = _S382;
        }
        else
        {
            uint _S383 = _S375 + 24U;
            float _S384 = SHEEN_ALBEDO_0[_S375] + (SHEEN_ALBEDO_0[_S383] - SHEEN_ALBEDO_0[_S375]) * _S376;
            uint _S385 = _S375 + 1U;
            float _S386 = SHEEN_ALBEDO_0[_S385] + (SHEEN_ALBEDO_0[_S383 + 1U] - SHEEN_ALBEDO_0[_S385]) * _S376;
            SheenProfile _S387 = SheenProfile_x24init_0(true, (F32_exp((_S384 + (_S386 - _S384) * _S377))));
            profile_0 = _S387;
        }
    }
    else
    {
        profile_0 = _S364;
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
    CoatFrame _S388;
    (&_S388)->normal = normal_3;
    (&_S388)->alpha = alpha_0;
    (&_S388)->ior = ior_0;
    return _S388;
}

__device__ __forceinline__ CoatFrame coatFrame(BSDFMaterial material_4, float3  n_2)
{
    CoatFrame _S389 = CoatFrame_x24init_0(make_float3 (0.0f), 0.0f, 0.0f);
    bool _S390 = (material_4.coat) > 0.0f;
    CoatFrame frame_0;
    if(_S390)
    {
        float3  _S391 = material_4.coat_normal;
        bool _S392 = (dot_0(_S391, _S391)) > 0.0f;
        float3  n_c_0;
        if(_S392)
        {
            float3  _S393 = material_4.coat_normal;
            float3  _S394 = ((((_S393)) * make_float3(rnorm3df(((_S393)).x, ((_S393)).y, ((_S393)).z))));
            n_c_0 = _S394;
        }
        else
        {
            n_c_0 = n_2;
        }
        float _S395 = sign_0(dot_0(n_c_0, n_2));
        float _S396 = material_4.coat_roughness;
        CoatFrame _S397 = CoatFrame_x24init_0(n_c_0 * make_float3 (_S395), _S396 * _S396, (F32_max((material_4.coat_ior), (1.00999999046325684f))));
        frame_0 = _S397;
    }
    else
    {
        frame_0 = _S389;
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
    float3  _S398 = make_float3 (0.0f);
    bool _S399 = (coat_frame_0.ior) > 0.0f;
    float3  series_0;
    if(_S399)
    {
        float _S400 = coat_frame_0.ior * coat_frame_0.ior;
        float _S401 = _S400 * _S400;
        float _S402 = coat_frame_0.ior - 1.0f;
        float _S403 = coat_frame_0.ior + 1.0f;
        float _S404 = _S400 - 1.0f;
        float _S405 = _S400 + 1.0f;
        float _S406 = _S401 - 1.0f;
        float _S407 = _S405 * _S406;
        float _S408 = 0.5f + _S402 * (3.0f * coat_frame_0.ior + 1.0f) / (6.0f * _S403 * _S403) + _S400 * _S404 * _S404 / (_S405 * _S405 * _S405) * (F32_log((_S402 / _S403))) - 2.0f * _S400 * coat_frame_0.ior * (_S400 + 2.0f * coat_frame_0.ior - 1.0f) / _S407 + 8.0f * _S401 * (_S401 + 1.0f) / (_S407 * _S406) * (F32_log((coat_frame_0.ior)));
        float _S409 = 1.0f - (1.0f - _S408) / _S400;
        float3  _S410 = make_float3 (1.0f) - material_5.albedo;
        float3  _S411 = clamp_1(material_5.albedo + _S410 / make_float3 (21.0f) - (make_float3 (1.0f) - material_5.specular_tint) * (material_5.albedo + _S410 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S398, make_float3 (1.0f));
        float3  _S412 = mix_0(material_5.albedo, _S411, material_5.metallic);
        float3  _S413 = material_5.coat_tint;
        float3  _S414 = _S413 * _S413 * make_float3 (1.0f - _S409) / (make_float3 (1.0f) - _S412 * make_float3 (_S409));
        series_0 = _S414;
    }
    else
    {
        series_0 = _S398;
    }
    return series_0;
}

__device__ __forceinline__ float3  reflectedHalf(float3  in_dir_0, float3  out_dir_0)
{
    float3  _S415 = negate_0(in_dir_0);
    float3  _S416 = _S415 + out_dir_0;
    float3  _S417 = ((((_S416)) * make_float3(rnorm3df(((_S416)).x, ((_S416)).y, ((_S416)).z))));
    return _S417;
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
    float _S418 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S419 = eta_i_0 / eta_o_0 * _S418;
    bool _S420 = _S419 < 1.0f;
    float kr_0;
    if(_S420)
    {
        float _S421 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S419 * _S419))))));
        bool _S422 = eta_i_0 == eta_o_0;
        float _S423 = _slang_select(_S422, cos_theta_0,_S421);
        float _S424 = eta_o_0 * cos_theta_0;
        float _S425 = eta_i_0 * _S423;
        float _S426 = (_S424 - _S425) / (_S424 + _S425);
        float _S427 = eta_i_0 * cos_theta_0;
        float _S428 = eta_o_0 * _S423;
        float _S429 = (_S427 - _S428) / (_S427 + _S428);
        float _S430 = (_S426 * _S426 + _S429 * _S429) / 2.0f;
        kr_0 = _S430;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

static __device__ float3  refract_0(float3  i_7, float3  n_3, float eta_0)
{
    float _S431 = dot_0(n_3, i_7);
    float _S432 = 1.0f - eta_0 * eta_0 * (1.0f - _S431 * _S431);
    if(_S432 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_7 - make_float3 (eta_0 * _S431 + (F32_sqrt((_S432)))) * n_3;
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
    float _S433 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S433 / (_S433 + length_0(make_float3 (alphas_1.x * w_1.x, alphas_1.y * w_1.y, _S433)));
}

__device__ float smithG1(float alpha_1, float n_dot_x_0)
{
    bool _S434 = !(alpha_1 > 0.0f);
    if(_S434)
    {
        return 1.0f;
    }
    float _S435 = alpha_1 * alpha_1;
    return 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S435 + (1.0f - _S435) * n_dot_x_0 * n_dot_x_0))));
}

__device__ float maskingG1(float3  l_0, float3  n_i_2, float side_0, float alpha_2, AnisotropicFrame frame_1)
{
    bool _S436 = (frame_1.alphas.x) > 0.0f;
    if(_S436)
    {
        float3  _S437 = anisotropicLocal(l_0, frame_1.tangent, n_i_2 * make_float3 (side_0));
        float _S438 = anisotropicG1(_S437, frame_1.alphas);
        return _S438;
    }
    float _S439 = smithG1(alpha_2, (F32_max((side_0 * dot_0(n_i_2, l_0)), (0.0f))));
    return _S439;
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
    HalfTerms_0 _S440;
    (&_S440)->v_dot_h_0 = v_dot_h_1;
    (&_S440)->refracted_1 = refracted_2;
    (&_S440)->F_dielectric_0 = F_dielectric_1;
    (&_S440)->G1_l_0 = G1_l_1;
    return _S440;
}

struct CoatLayer_0
{
    float3  coat_0;
    float3  up_0;
    float3  through_0;
};

static __device__ CoatLayer_0 CoatLayer_x24init_0(float3  coat_1, float3  up_1, float3  through_1)
{
    CoatLayer_0 _S441;
    (&_S441)->coat_0 = coat_1;
    (&_S441)->up_0 = up_1;
    (&_S441)->through_0 = through_1;
    return _S441;
}

__device__ __forceinline__ float coatFresnel(float3  in_dir_1, float3  v_2, float3  coat_h_0, CoatFrame coat_frame_1, float eta_i_1, bool behind_0)
{
    float _S442 = dot_0(coat_frame_1.normal, reflect_0(in_dir_1, coat_h_0));
    float _S443 = (F32_abs((dot_0(v_2, coat_h_0))));
    float _S444 = eta_i_1 / coat_frame_1.ior * (F32_sqrt(((F32_max((1.0f - _S443 * _S443), (0.0f))))));
    float _S445 = (F32_sqrt(((F32_max((1.0f - _S444 * _S444), (0.0f))))));
    float _S446 = _slang_select(behind_0, _S445,_S443);
    float _S447 = _slang_select(behind_0, coat_frame_1.ior,1.0f);
    float _S448 = _slang_select(behind_0, 1.0f,coat_frame_1.ior);
    float _S449 = fresnel(_S446, _S447, _S448);
    float _S450 = smithG1(coat_frame_1.alpha, _S442);
    float _S451 = _S449 * _S450;
    bool _S452 = _S442 > 0.0f;
    float _S453 = _slang_select(_S452, _S451,0.0f);
    return _S453;
}

static __device__ Weights Weights_x24init_0(float v_dot_h_2, float3  refracted_3, float3  F_0, float reflect_weight_0, float3  diffuse_weight_0, float3  refract_weight_0, float p_diffuse_0, float p_reflect_0, float p_refract_0, float p_sheen_velvet_0, float p_toon_0, float3  sheen_0, float3  toon_0, float3  coat_2, float p_coat_0, float translucent_share_0)
{
    Weights _S454;
    (&_S454)->v_dot_h = v_dot_h_2;
    (&_S454)->refracted = refracted_3;
    (&_S454)->F = F_0;
    (&_S454)->reflect_weight = reflect_weight_0;
    (&_S454)->diffuse_weight = diffuse_weight_0;
    (&_S454)->refract_weight = refract_weight_0;
    (&_S454)->p_diffuse = p_diffuse_0;
    (&_S454)->p_reflect = p_reflect_0;
    (&_S454)->p_refract = p_refract_0;
    (&_S454)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S454)->p_toon = p_toon_0;
    (&_S454)->sheen = sheen_0;
    (&_S454)->toon = toon_0;
    (&_S454)->coat = coat_2;
    (&_S454)->p_coat = p_coat_0;
    (&_S454)->translucent_share = translucent_share_0;
    return _S454;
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
    float _S455 = rgb_to_greyscale(material_6.translucent);
    float _S456 = rgb_to_greyscale(material_6.albedo);
    float _S457 = _S455 / (_S456 + _S455);
    bool _S458 = _S455 > 0.0f;
    float _S459 = _slang_select(_S458, _S457,0.0f);
    return _S459;
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_2, float3  v_3, float3  n_i_3, float3  h_0, float3  coat_h_1, float3  ggx_n_0, float3  coat_n_0, AnisotropicFrame frame_2, SheenProfile sheen_profile_0, CoatFrame coat_frame_2, float3  coat_series_0, BSDFMaterial material_7, float eta_i_2, float eta_o_1)
{
    float _S460 = (F32_min(((F32_sqrt((material_7.specular_level))) * (F32_abs((eta_i_2 - eta_o_1))) / (eta_i_2 + eta_o_1)), (0.9999847412109375f)));
    float _S461 = _S460 * _S460;
    float _S462 = (1.0f + _S460) / (1.0f - _S460);
    float3  _S463 = make_float3 (1.0f);
    float3  _S464 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  scale_1;
    if(sheen_profile_0.on)
    {
        float _S465 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S466 = make_float3 (1.0f) - material_7.sheen * make_float3 (_S465);
        float _S467 = rgb_to_greyscale(material_7.sheen);
        float _S468 = _S467 * _S465;
        float3  _S469 = material_7.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S468;
        sheen_1 = _S469;
        scale_1 = _S466;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S464;
        scale_1 = _S463;
    }
    float _S470 = (F32_abs((material_7.toon.x)));
    bool _S471 = _S470 > 0.0f;
    float toon_component_0;
    float3  toon_1;
    if(_S471)
    {
        float _S472 = (F32_min((_S470), (1.0f)));
        float3  scale_2 = scale_1 * make_float3 (1.0f - _S472);
        float _S473 = rgb_to_greyscale(material_7.albedo);
        float _S474 = _S472 * _S473;
        float3  _S475 = make_float3 (_S472) * material_7.albedo;
        toon_component_0 = _S474;
        toon_1 = _S475;
        scale_1 = scale_2;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S464;
    }
    bool _S476 = (material_7.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S476)
    {
        float _S477 = frame_2.alphas.x;
        float _S478 = (F32_sqrt(((F32_min((_S477), (frame_2.alphas.y))))));
        bool _S479 = _S477 > 0.0f;
        float _S480 = _slang_select(_S479, _S478,material_7.roughness);
        float _S481 = _S480 * _S480;
        float _S482 = (F32_pow((_S481), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S481) / (1.0f + 1.28094995021820068f * _S481);
        bool _S483 = _S481 > 0.0f;
        float _S484 = _slang_select(_S483, _S482,0.0f);
        float _S485 = clamp_0(dot_0(n_i_3, v_3), 0.0f, 1.0f);
        float _S486 = _S481 * _S480;
        float _S487 = (F32_min((1.00064504146575928f - _S480 * (0.00375499995425344f + _S485 * (-0.04133399948477745f + _S485 * (-0.90938502550125122f + _S485 * 0.35275399684906006f))) - _S481 * (0.27602800726890564f + _S485 * (1.27023398876190186f + _S485 * 0.04740000143647194f)) - _S486 * (0.31452900171279907f - _S485 * 0.34830701351165771f) + _S486 * _S480 * 0.27229699492454529f), (1.0f)));
        float3  _S488 = make_float3 (1.0f) - material_7.albedo;
        float3  _S489 = clamp_1(material_7.albedo + _S488 / make_float3 (21.0f) - (make_float3 (1.0f) - material_7.specular_tint) * (material_7.albedo + _S488 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S464, _S463);
        float3  _S490 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - _S489 * make_float3 (_S484)), make_float3 (1.0f / (F32_max((_S487), (0.0000152587890625f)))));
        rebounce_0 = _S490;
    }
    else
    {
        rebounce_0 = _S463;
    }
    float _S491 = dot_0(h_0, v_3);
    float _S492 = (F32_abs((_S491)));
    bool _S493 = eta_i_2 > eta_o_1;
    float _S494 = _slang_select(_S493, _S462,1.0f);
    float _S495 = _slang_select(_S493, 1.0f,_S462);
    float _S496 = fresnel(_S492, _S494, _S495);
    float _S497 = eta_i_2 * eta_i_2;
    float _S498 = eta_o_1 * eta_o_1;
    bool _S499 = (_S497 * (1.0f - _S491 * _S491)) >= _S498;
    float3  _S500 = material_7.specular_tint * make_float3 (_S461);
    float3  _S501 = make_float3 (1.0f) - _S500;
    float _S502 = 1.0f - _S461;
    float3  _S503 = _S500 + _S501 * make_float3 (_S496 - _S461) / make_float3 (_S502);
    float3  _S504 = _slang_select(_S499, _S463,_S503);
    bool _S505 = (material_7.transmission) > 0.0f;
    bool _S506;
    if(_S505)
    {
        _S506 = !_S499;
    }
    else
    {
        _S506 = false;
    }
    float3  refracted_4;
    if(_S506)
    {
        float _S507 = eta_i_2 / eta_o_1;
        float3  _S508 = refract_0(in_dir_2, h_0, _S507);
        float3  _S509 = ((((_S508)) * make_float3(rnorm3df(((_S508)).x, ((_S508)).y, ((_S508)).z))));
        refracted_4 = _S509;
    }
    else
    {
        refracted_4 = _S464;
    }
    float _S510 = 1.0f - material_7.metallic;
    float _S511 = (1.0f - material_7.transmission) * _S510;
    bool _S512 = _S511 > 0.0f;
    float G1_l_2;
    if(_S512)
    {
        float _S513 = material_7.roughness;
        float _S514 = maskingG1(reflect_0(in_dir_2, h_0), n_i_3, 1.0f, _S513 * _S513, frame_2);
        G1_l_2 = _S514;
    }
    else
    {
        G1_l_2 = 0.0f;
    }
    HalfTerms_0 _S515 = HalfTerms_x24init_0(_S491, refracted_4, _S504, G1_l_2);
    CoatLayer_0 _S516 = CoatLayer_x24init_0(_S464, _S463, _S463);
    bool _S517 = (dot_0(coat_h_1, coat_h_1)) > 0.0f;
    CoatLayer_0 layer_0;
    if(_S517)
    {
        float _S518 = coatFresnel(in_dir_2, v_3, coat_h_1, coat_frame_2, eta_i_2, _S493);
        float _S519 = material_7.coat * _S518;
        float3  _S520 = material_7.coat_tint;
        float3  _S521 = _S520 * _S520;
        float3  _S522 = _slang_select(_S493, _S521,_S463);
        float3  _S523 = make_float3 (_S519) * _S522;
        float _S524 = 1.0f - _S518;
        bool _S525 = !_S493;
        float3  _S526 = _slang_select(_S525, coat_series_0,_S463);
        float3  _S527 = mix_0(_S463, make_float3 (_S524) * _S526, material_7.coat);
        float3  _S528 = mix_0(_S463, make_float3 (_S524) * material_7.coat_tint, material_7.coat);
        CoatLayer_0 _S529 = CoatLayer_x24init_0(_S523, _S527, _S528);
        layer_0 = _S529;
    }
    else
    {
        layer_0 = _S516;
    }
    float3  _S530 = scale_1 * layer_0.coat_0;
    float _S531 = rgb_to_greyscale(_S530);
    float3  F_metal_0;
    if(_S476)
    {
        float _S532 = (F32_min(((F32_abs((_S515.v_dot_h_0)))), (1.0f)));
        float _S533 = 1.0f - _S532;
        float _S534 = _S533 * _S533;
        float3  _S535 = make_float3 (1.0f) - material_7.albedo;
        float3  _S536 = material_7.albedo + _S535 * make_float3 (0.46266436576843262f);
        float3  _S537 = clamp_1(material_7.albedo + _S535 * make_float3 (_S534) * make_float3 (_S534) * make_float3 (_S533) - (make_float3 (1.0f) - material_7.specular_tint) * _S536 * make_float3 (_S532) * make_float3 (_S534) * make_float3 (_S534) * make_float3 (_S534) * make_float3 (17.65138435363769531f), _S464, _S463);
        F_metal_0 = _S537;
    }
    else
    {
        F_metal_0 = _S464;
    }
    float3  _S538 = mix_0(_S515.F_dielectric_0, F_metal_0 * rebounce_0, material_7.metallic);
    CoatLayer_0 _S539 = layer_0;
    float3  F_1 = _S538 * scale_1 * layer_0.up_0;
    float _S540 = rgb_to_greyscale(F_1);
    float3  _S541 = make_float3 (_S511) * (make_float3 (1.0f) - _S515.F_dielectric_0 * make_float3 (_S515.G1_l_0)) * scale_1;
    float3  _S542 = _S541 * _S539.up_0;
    float _S543 = material_7.transmission * _S510;
    float3  _S544 = make_float3 (_S543) * (make_float3 (1.0f) - _S515.F_dielectric_0) * scale_1;
    CoatLayer_0 _S545 = layer_0;
    float3  _S546 = _S544 * layer_0.through_0;
    float _S547 = (F32_max((_S540), (0.0f)));
    float _S548 = rgb_to_greyscale(_S542);
    float _S549 = (F32_max((_S548), (0.0f)));
    float _S550 = rgb_to_greyscale(_S546);
    float _S551 = length_0(_S515.refracted_1);
    float _S552 = sign_0(_S551);
    float _S553 = (F32_max((_S550 * _S552), (0.0f)));
    float _S554 = _S547 + _S549 + _S553 + toon_component_0 + _S531;
    float _S555 = (F32_min((sheen_component_0), (1.0f)));
    bool _S556 = sheen_component_0 > 0.0f;
    if(_S556)
    {
        _S506 = !(_S554 > 0.0f);
    }
    else
    {
        _S506 = false;
    }
    float _S557 = _slang_select(_S506, 1.0f,_S555);
    float _S558 = (1.0f - _S557) / (F32_max((_S554), (0.0000152587890625f)));
    float _S559 = _S549 * _S558;
    float _S560 = _S547 * _S558;
    float _S561 = _S553 * _S558;
    Weights _S562 = Weights_x24init_0(_S515.v_dot_h_0, _S515.refracted_1, F_1, 1.0f, _S542, _S546, _S559, _S560, _S561, _S557, toon_component_0 * _S558, sheen_1, toon_1, _S530, _S531 * _S558, 0.0f);
    bool _S563 = any_1(ggx_n_0 != h_0);
    Weights leaving_0;
    if(_S563)
    {
        float _S564 = dot_0(ggx_n_0, v_3);
        float _S565 = (F32_abs((_S564)));
        float _S566 = _slang_select(_S493, _S462,1.0f);
        float _S567 = _slang_select(_S493, 1.0f,_S462);
        float _S568 = fresnel(_S565, _S566, _S567);
        bool _S569 = (_S497 * (1.0f - _S564 * _S564)) >= _S498;
        float3  _S570 = _S500 + _S501 * make_float3 (_S568 - _S461) / make_float3 (_S502);
        float3  _S571 = _slang_select(_S569, _S463,_S570);
        if(_S505)
        {
            _S506 = !_S569;
        }
        else
        {
            _S506 = false;
        }
        if(_S506)
        {
            float _S572 = eta_i_2 / eta_o_1;
            float3  _S573 = refract_0(in_dir_2, ggx_n_0, _S572);
            float3  _S574 = ((((_S573)) * make_float3(rnorm3df(((_S573)).x, ((_S573)).y, ((_S573)).z))));
            refracted_4 = _S574;
        }
        else
        {
            refracted_4 = _S464;
        }
        if(_S512)
        {
            float _S575 = material_7.roughness;
            float _S576 = maskingG1(reflect_0(in_dir_2, ggx_n_0), n_i_3, 1.0f, _S575 * _S575, frame_2);
            G1_l_2 = _S576;
        }
        else
        {
            G1_l_2 = 0.0f;
        }
        HalfTerms_0 _S577 = HalfTerms_x24init_0(_S564, refracted_4, _S571, G1_l_2);
        float _S578 = rgb_to_greyscale(_S530);
        if(_S476)
        {
            float _S579 = (F32_min(((F32_abs((_S577.v_dot_h_0)))), (1.0f)));
            float _S580 = 1.0f - _S579;
            float _S581 = _S580 * _S580;
            float3  _S582 = make_float3 (1.0f) - material_7.albedo;
            float3  _S583 = material_7.albedo + _S582 * make_float3 (0.46266436576843262f);
            float3  _S584 = clamp_1(material_7.albedo + _S582 * make_float3 (_S581) * make_float3 (_S581) * make_float3 (_S580) - (make_float3 (1.0f) - material_7.specular_tint) * _S583 * make_float3 (_S579) * make_float3 (_S581) * make_float3 (_S581) * make_float3 (_S581) * make_float3 (17.65138435363769531f), _S464, _S463);
            F_metal_0 = _S584;
        }
        else
        {
            F_metal_0 = _S464;
        }
        float3  _S585 = mix_0(_S577.F_dielectric_0, F_metal_0 * rebounce_0, material_7.metallic);
        float3  F_2 = _S585 * scale_1 * _S539.up_0;
        float _S586 = rgb_to_greyscale(F_2);
        float3  _S587 = make_float3 (_S511) * (make_float3 (1.0f) - _S577.F_dielectric_0 * make_float3 (_S577.G1_l_0)) * scale_1 * _S539.up_0;
        float3  _S588 = make_float3 (_S543) * (make_float3 (1.0f) - _S577.F_dielectric_0) * scale_1 * _S545.through_0;
        float _S589 = (F32_max((_S586), (0.0f)));
        float _S590 = rgb_to_greyscale(_S587);
        float _S591 = (F32_max((_S590), (0.0f)));
        float _S592 = rgb_to_greyscale(_S588);
        float _S593 = sign_0(length_0(_S577.refracted_1));
        float _S594 = (F32_max((_S592 * _S593), (0.0f)));
        float _S595 = _S589 + _S591 + _S594 + toon_component_0 + _S578;
        if(_S556)
        {
            _S506 = !(_S595 > 0.0f);
        }
        else
        {
            _S506 = false;
        }
        float _S596 = _slang_select(_S506, 1.0f,_S555);
        float _S597 = (1.0f - _S596) / (F32_max((_S595), (0.0000152587890625f)));
        float _S598 = _S591 * _S597;
        float _S599 = _S589 * _S597;
        float _S600 = _S594 * _S597;
        Weights _S601 = Weights_x24init_0(_S577.v_dot_h_0, _S577.refracted_1, F_2, 1.0f, _S587, _S588, _S598, _S599, _S600, _S596, toon_component_0 * _S597, sheen_1, toon_1, _S530, _S578 * _S597, 0.0f);
        leaving_0 = _S601;
    }
    else
    {
        leaving_0 = _S562;
    }
    bool _S602 = any_1(coat_n_0 != coat_h_1);
    if(_S602)
    {
        _S506 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
    }
    else
    {
        _S506 = false;
    }
    Weights coated_0;
    if(_S506)
    {
        bool _S603 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
        if(_S603)
        {
            float _S604 = coatFresnel(in_dir_2, v_3, coat_n_0, coat_frame_2, eta_i_2, _S493);
            float _S605 = material_7.coat * _S604;
            float3  _S606 = material_7.coat_tint;
            float3  _S607 = _S606 * _S606;
            float3  _S608 = _slang_select(_S493, _S607,_S463);
            float3  _S609 = make_float3 (_S605) * _S608;
            float _S610 = 1.0f - _S604;
            bool _S611 = !_S493;
            float3  _S612 = _slang_select(_S611, coat_series_0,_S463);
            float3  _S613 = mix_0(_S463, make_float3 (_S610) * _S612, material_7.coat);
            float3  _S614 = mix_0(_S463, make_float3 (_S610) * material_7.coat_tint, material_7.coat);
            CoatLayer_0 _S615 = CoatLayer_x24init_0(_S609, _S613, _S614);
            layer_0 = _S615;
        }
        else
        {
            layer_0 = _S516;
        }
        float3  _S616 = scale_1 * layer_0.coat_0;
        float _S617 = rgb_to_greyscale(_S616);
        if(_S476)
        {
            float _S618 = (F32_min(((F32_abs((_S515.v_dot_h_0)))), (1.0f)));
            float _S619 = 1.0f - _S618;
            float _S620 = _S619 * _S619;
            float3  _S621 = make_float3 (1.0f) - material_7.albedo;
            float3  _S622 = material_7.albedo + _S621 * make_float3 (0.46266436576843262f);
            float3  _S623 = clamp_1(material_7.albedo + _S621 * make_float3 (_S620) * make_float3 (_S620) * make_float3 (_S619) - (make_float3 (1.0f) - material_7.specular_tint) * _S622 * make_float3 (_S618) * make_float3 (_S620) * make_float3 (_S620) * make_float3 (_S620) * make_float3 (17.65138435363769531f), _S464, _S463);
            F_metal_0 = _S623;
        }
        else
        {
            F_metal_0 = _S464;
        }
        float3  _S624 = mix_0(_S515.F_dielectric_0, F_metal_0 * rebounce_0, material_7.metallic);
        CoatLayer_0 _S625 = layer_0;
        float3  F_3 = _S624 * scale_1 * layer_0.up_0;
        float _S626 = rgb_to_greyscale(F_3);
        float3  _S627 = _S541 * _S625.up_0;
        float3  _S628 = _S544 * layer_0.through_0;
        float _S629 = (F32_max((_S626), (0.0f)));
        float _S630 = rgb_to_greyscale(_S627);
        float _S631 = (F32_max((_S630), (0.0f)));
        float _S632 = rgb_to_greyscale(_S628);
        float _S633 = sign_0(_S551);
        float _S634 = (F32_max((_S632 * _S633), (0.0f)));
        float _S635 = _S629 + _S631 + _S634 + toon_component_0 + _S617;
        if(_S556)
        {
            _S506 = !(_S635 > 0.0f);
        }
        else
        {
            _S506 = false;
        }
        float _S636 = _slang_select(_S506, 1.0f,_S555);
        float _S637 = (1.0f - _S636) / (F32_max((_S635), (0.0000152587890625f)));
        float _S638 = _S631 * _S637;
        float _S639 = _S629 * _S637;
        float _S640 = _S634 * _S637;
        Weights _S641 = Weights_x24init_0(_S515.v_dot_h_0, _S515.refracted_1, F_3, 1.0f, _S627, _S628, _S638, _S639, _S640, _S636, toon_component_0 * _S637, sheen_1, toon_1, _S616, _S617 * _S637, 0.0f);
        coated_0 = _S641;
    }
    else
    {
        coated_0 = _S562;
    }
    float _S642 = translucentShare(material_7);
    return Weights_x24init_0(leaving_0.v_dot_h, leaving_0.refracted, leaving_0.F, leaving_0.reflect_weight, _S562.diffuse_weight, leaving_0.refract_weight, _S562.p_diffuse, leaving_0.p_reflect, leaving_0.p_refract, _S562.p_sheen_velvet, _S562.p_toon, sheen_1, toon_1, coated_0.coat, coated_0.p_coat, _S642);
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_8, Weights w_2)
{
    float _S643 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S644 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S645 = 1.0f - w_2.translucent_share;
    bool _S646 = n_i_dot_l_0 < 0.0f;
    float _S647 = _slang_select(_S646, w_2.translucent_share,_S645);
    float _S648 = _S644 * _S647;
    bool _S649 = (w_2.translucent_share) > 0.0f;
    float _S650 = _slang_select(_S649, _S648,_S643);
    bool _S651 = n_i_dot_v_0 > 0.0f;
    float _S652 = _slang_select(_S651, _S650,0.0f);
    return _S652;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_1, float3  n_i_4, BSDFMaterial material_9, Weights w_3)
{
    bool _S653 = (dot_0(n_i_4, l_1)) < 0.0f;
    float3  _S654 = _slang_select(_S653, material_9.translucent,material_9.albedo);
    float _S655 = 1.0f - w_3.translucent_share;
    float _S656 = _slang_select(_S653, w_3.translucent_share,_S655);
    float3  _S657 = _S654 / make_float3 (_S656);
    bool _S658 = (w_3.translucent_share) > 0.0f;
    float3  _S659 = _slang_select(_S658, _S657,material_9.albedo);
    return w_3.diffuse_weight * _S659 / make_float3 (w_3.p_diffuse);
}

__device__ float anisotropicD(float3  h_1, float2  alphas_2)
{
    float _S660 = alphas_2.x;
    float _S661 = h_1.x / _S660;
    float _S662 = alphas_2.y;
    float _S663 = h_1.y / _S662;
    float _S664 = h_1.z;
    float _S665 = _S661 * _S661 + _S663 * _S663 + _S664 * _S664;
    return 1.0f / (F32_max((3.14159274101257324f * _S660 * _S662 * _S665 * _S665), (1.17549435082228751e-38f)));
}

__device__ float trowbridgeReitz(float alpha_3, float n_dot_h_0)
{
    float _S666 = alpha_3 * alpha_3;
    float _S667 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S666 * n_dot_h_0 * n_dot_h_0;
    return _S666 / (F32_max((3.14159274101257324f * _S667 * _S667), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_4, float3  h_2, float3  n_i_5, float n_i_dot_v_1, float alpha_4, AnisotropicFrame frame_3, float v_dot_h_3)
{
    float _S668 = dot_0(n_i_5, h_2);
    bool _S669 = (frame_3.alphas.x) > 0.0f;
    bool _S670;
    if(_S669)
    {
        float3  _S671 = anisotropicLocal(v_4, frame_3.tangent, n_i_5);
        float _S672 = anisotropicG1(_S671, frame_3.alphas);
        float3  _S673 = anisotropicLocal(h_2, frame_3.tangent, n_i_5);
        float _S674 = anisotropicD(_S673, frame_3.alphas);
        float _S675 = _S672 * _S674;
        float _S676 = _S675 * v_dot_h_3 / n_i_dot_v_1;
        bool _S677 = v_dot_h_3 > 0.0f;
        if(_S677)
        {
            _S670 = _S668 > 0.0f;
        }
        else
        {
            _S670 = false;
        }
        if(_S670)
        {
            _S670 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S670 = false;
        }
        float _S678 = _slang_select(_S670, _S676,0.0f);
        return _S678;
    }
    float _S679 = smithG1(alpha_4, n_i_dot_v_1);
    float _S680 = _S679 * v_dot_h_3;
    float _S681 = trowbridgeReitz(alpha_4, _S668);
    float _S682 = _S680 * _S681 / n_i_dot_v_1;
    bool _S683 = alpha_4 > 0.0f;
    if(_S683)
    {
        _S670 = v_dot_h_3 > 0.0f;
    }
    else
    {
        _S670 = false;
    }
    if(_S670)
    {
        _S670 = _S668 > 0.0f;
    }
    else
    {
        _S670 = false;
    }
    if(_S670)
    {
        _S670 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S670 = false;
    }
    float _S684 = _slang_select(_S670, _S682,0.0f);
    return _S684;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_0, Weights w_4, float eta_i_3, float eta_o_2)
{
    float _S685 = eta_i_3 * w_4.v_dot_h + eta_o_2 * l_dot_h_0;
    float _S686 = w_4.p_refract * pdf_h_0 * eta_o_2 * eta_o_2 * (F32_abs((l_dot_h_0))) / (_S685 * _S685);
    bool _S687 = eta_i_3 != eta_o_2;
    bool _S688;
    if(_S687)
    {
        _S688 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S688 = false;
    }
    float _S689 = _slang_select(_S688, _S686,0.0f);
    return _S689;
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
    bool _S690 = (material_10.ior) == 1.0f;
    float _S691 = _slang_select(_S690, 1.0f,G1_l_3);
    return w_5.refract_weight * make_float3 (_S691) * sqrt_0(material_10.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_1, Weights w_6)
{
    float _S692 = w_6.p_reflect * pdf_h_1 / (4.0f * w_6.v_dot_h);
    bool _S693 = pdf_h_1 > 0.0f;
    float _S694 = _slang_select(_S693, _S692,0.0f);
    return _S694;
}

__device__ __forceinline__ float3  reflectBSDF(float G1_l_4, Weights w_7)
{
    float3  _S695 = make_float3 (0.0f);
    float3  _S696 = make_float3 (w_7.reflect_weight * G1_l_4) * w_7.F / make_float3 (w_7.p_reflect);
    bool _S697 = (w_7.p_reflect) > 0.0f;
    float3  _S698 = _slang_select(_S697, _S696,_S695);
    return _S698;
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_8)
{
    float _S699 = w_8.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S700 = n_i_dot_l_1 > 0.0f;
    bool _S701;
    if(_S700)
    {
        _S701 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S701 = false;
    }
    float _S702 = _slang_select(_S701, _S699,0.0f);
    return _S702;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_5, float3  h_3, float3  n_i_6, BSDFMaterial material_11, Weights w_9)
{
    float _S703 = dot_0(n_i_6, h_3);
    float _S704 = (F32_max((dot_0(n_i_6, l_2)), (0.0f)));
    float _S705 = (F32_max((dot_0(n_i_6, v_5)), (0.0f)));
    bool _S706 = (material_11.velvet) > 0.0f;
    float f_1;
    if(_S706)
    {
        float _S707 = (F32_max((material_11.sheen_roughness), (0.00999999977648258f)));
        float _S708 = _S707 * _S707;
        float _S709 = (F32_max((1.0f - _S703 * _S703), (0.0000152587890625f)));
        float _S710 = (F32_exp((- _S703 * _S703 / (_S709 * _S708)))) / (3.14159274101257324f * _S708 * _S709 * _S709) * (F32_min((1.0f), (2.0f * _S703 * (F32_min((_S704), (_S705))) / (F32_max(((F32_abs((dot_0(h_3, v_5))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S704 * _S705), (0.0000152587890625f)));
        f_1 = _S710;
    }
    else
    {
        float _S711 = 1.0f / (F32_max((material_11.sheen_roughness), (0.05000000074505806f)));
        float _S712 = (2.0f + _S711) * (F32_pow(((F32_max((1.0f - _S703 * _S703), (0.0f)))), (0.5f * _S711))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S704 + _S705 - _S704 * _S705)), (0.0000152587890625f)));
        f_1 = _S712;
    }
    return w_9.sheen * make_float3 (f_1 * _S704 * 2.0f * 3.14159274101257324f / w_9.p_sheen_velvet);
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
    float _S713 = (F32_max((1.0f - (t_5 - a_3) / (F32_max((s_0), (0.0000152587890625f)))), (0.0f)));
    bool _S714 = t_5 < a_3;
    float _S715 = _slang_select(_S714, 1.0f,_S713);
    return _S715;
}

__device__ __forceinline__ float toonIntegral(float t_6, float a_4, float s_1, bool glossy_0)
{
    float _S716 = (F32_min((t_6), (a_4)));
    float _S717 = (F32_sin((_S716)));
    float _S718 = _S717 * _S717 / 2.0f;
    float _S719 = 1.0f - (F32_cos((_S716)));
    float _S720 = _slang_select(glossy_0, _S719,_S718);
    bool _S721 = t_6 > a_4;
    bool _S722;
    if(_S721)
    {
        _S722 = s_1 > 0.0f;
    }
    else
    {
        _S722 = false;
    }
    float integral_0;
    if(_S722)
    {
        if(glossy_0)
        {
            float _S723 = (F32_cos((a_4)));
            float _S724 = (F32_cos((t_6)));
            integral_0 = (1.0f + a_4 / s_1) * (_S723 - _S724) - ((F32_sin((t_6))) - t_6 * _S724 - ((F32_sin((a_4))) - a_4 * _S723)) / s_1;
        }
        else
        {
            float _S725 = 2.0f * a_4;
            float _S726 = (F32_cos((_S725)));
            float _S727 = 2.0f * t_6;
            float _S728 = (F32_cos((_S727)));
            integral_0 = (1.0f + a_4 / s_1) * (_S726 - _S728) / 4.0f - ((F32_sin((_S727))) / 8.0f - t_6 * _S728 / 4.0f - ((F32_sin((_S725))) / 8.0f - a_4 * _S726 / 4.0f)) / s_1;
        }
        float integral_1 = _S720 + integral_0;
        integral_0 = integral_1;
    }
    else
    {
        integral_0 = _S720;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_5, float s_2, float b_1, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S729;
    (&_S729)->glossy = glossy_1;
    (&_S729)->a = a_5;
    (&_S729)->s = s_2;
    (&_S729)->b = b_1;
    (&_S729)->norm = norm_0;
    (&_S729)->view = view_0;
    (&_S729)->axis = axis_0;
    return _S729;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_6, float3  n_i_7, BSDFMaterial material_12)
{
    float _S730 = material_12.toon.x;
    bool _S731 = _S730 < 0.0f;
    float _S732 = clamp_0(material_12.toon.y / _S730, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S733 = clamp_0(material_12.toon.z / _S730, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S734 = (F32_min((_S732 + _S733), (1.57079637050628662f)));
    float _S735 = dot_0(n_i_7, v_6);
    float _S736 = toonP((F32_acos(((F32_min((_S735), (1.0f)))))), _S732, _S733);
    float3  axis_1;
    if(_S731)
    {
        float3  _S737 = make_float3 (2.0f * _S735) * n_i_7 - v_6;
        float3  _S738 = ((((_S737)) * make_float3(rnorm3df(((_S737)).x, ((_S737)).y, ((_S737)).z))));
        axis_1 = _S738;
    }
    else
    {
        axis_1 = n_i_7;
    }
    float _S739 = toonIntegral(_S734, _S732, _S733, _S731);
    return ToonProfile_x24init_0(_S731, _S732, _S733, _S734, 6.28318548202514648f * _S739, _S736, axis_1);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_8, ToonProfile profile_1, Weights w_10)
{
    float _S740 = dot_0(n_i_8, l_3);
    float _S741 = dot_0(l_3, profile_1.axis);
    float _S742 = _slang_select(profile_1.glossy, _S741,_S740);
    float _S743 = (F32_acos((clamp_0(_S742, -1.0f, 1.0f))));
    float _S744 = toonP(_S743, profile_1.a, profile_1.s);
    float _S745 = w_10.p_toon * _S744;
    float _S746 = _slang_select(profile_1.glossy, 1.0f,_S740);
    float _S747 = _S745 * _S746 / profile_1.norm;
    bool _S748;
    if(profile_1.glossy)
    {
        _S748 = true;
    }
    else
    {
        _S748 = _S740 > 0.0f;
    }
    float _S749 = _slang_select(_S748, _S747,0.0f);
    return _S749;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_9, ToonProfile profile_2, Weights w_11)
{
    float _S750 = (F32_max((dot_0(n_i_9, l_4)), (0.0f)));
    float _S751 = _slang_select(profile_2.glossy, _S750,profile_2.view);
    return w_11.toon * make_float3 (_S751) / make_float3 (w_11.p_toon);
}

__device__ __forceinline__ float coatPDF(float3  v_7, float3  coat_h_2, CoatFrame coat_frame_3, Weights w_12)
{
    bool _S752 = !((coat_frame_3.alpha) > 0.0f);
    if(_S752)
    {
        return 0.0f;
    }
    float _S753 = dot_0(coat_frame_3.normal, v_7);
    float _S754 = smithG1(coat_frame_3.alpha, _S753);
    float _S755 = trowbridgeReitz(coat_frame_3.alpha, dot_0(coat_frame_3.normal, coat_h_2));
    return w_12.p_coat * (_S754 * _S755 / (4.0f * _S753));
}

__device__ __forceinline__ float3  coatBSDF(Weights w_13)
{
    return w_13.coat / make_float3 (w_13.p_coat);
}

__device__ __forceinline__ void BSDF(float3  in_dir_3, float3  out_dir_1, float3  n_6, BSDFMaterial material_13, float eta_i_4, float eta_o_3, bool refracted_5, Facets facets_0, FixedArray<float3 , 6>  * throughputs_0, FixedArray<float, 6>  * pdfs_0)
{
    float3  _S756 = negate_0(in_dir_3);
    float _S757 = dot_0(n_6, _S756);
    float _S758 = sign_0(_S757);
    float3  _S759 = n_6 * make_float3 (_S758);
    float _S760 = dot_0(_S759, out_dir_1);
    float _S761 = material_13.roughness;
    float _S762 = _S761 * _S761;
    AnisotropicFrame _S763 = anisotropicFrame(material_13, _S759);
    SheenProfile _S764 = sheenProfile(_S756, _S759, material_13);
    CoatFrame _S765 = coatFrame(material_13, _S759);
    float3  _S766 = coatSeries(_S765, material_13);
    float _S767 = rgb_to_greyscale(material_13.translucent);
    bool _S768 = _S767 > 0.0f;
    bool _S769 = (dot_0(n_6, out_dir_1) * _S757) < 0.0f;
    bool _S770 = (F32_abs((material_13.toon.x))) > 0.0f;
    float3  _S771 = facets_0.coat_h;
    bool _S772 = (dot_0(_S771, _S771)) > 0.0f;
    bool _S773;
    if(_S768)
    {
        _S773 = _S769;
    }
    else
    {
        _S773 = false;
    }
    bool _S774 = _S773 == refracted_5;
    bool _S775 = !refracted_5;
    if(_S775)
    {
        _S773 = _S770;
    }
    else
    {
        _S773 = false;
    }
    bool _S776;
    if(_S775)
    {
        _S776 = _S772;
    }
    else
    {
        _S776 = false;
    }
    float3  _S777 = make_float3 (0.0f);
    float3  ggx_n_1;
    if(refracted_5)
    {
        float3  _S778 = negate_0(make_float3 (eta_i_4) * _S756 + make_float3 (eta_o_3) * out_dir_1);
        float3  _S779 = ((((_S778)) * make_float3(rnorm3df(((_S778)).x, ((_S778)).y, ((_S778)).z))));
        float _S780 = sign_0(dot_0(_S779, _S759));
        float3  _S781 = _S779 * make_float3 (_S780);
        ggx_n_1 = _S781;
    }
    else
    {
        float3  _S782 = reflectedHalf(in_dir_3, out_dir_1);
        ggx_n_1 = _S782;
    }
    float3  _S783 = _slang_select(_S776, ggx_n_1,_S777);
    Weights _S784 = lobeWeights(in_dir_3, _S756, _S759, facets_0.h, facets_0.coat_h, ggx_n_1, _S783, _S763, _S764, _S765, _S766, material_13, eta_i_4, eta_o_3);
    FixedArray<float3 , 6>  _S785 = { { _S777, _S777, _S777, _S777, _S777, _S777 } };
    (*throughputs_0)[int(0)] = _S777;
    (*throughputs_0)[int(1)] = _S777;
    (*throughputs_0)[int(2)] = _S777;
    (*throughputs_0)[int(3)] = _S777;
    (*throughputs_0)[int(4)] = _S777;
    (*throughputs_0)[int(5)] = _S777;
    FixedArray<float, 6>  _S786 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
    (*pdfs_0)[int(0)] = 0.0f;
    (*pdfs_0)[int(1)] = 0.0f;
    (*pdfs_0)[int(2)] = 0.0f;
    (*pdfs_0)[int(3)] = 0.0f;
    (*pdfs_0)[int(4)] = 0.0f;
    (*pdfs_0)[int(5)] = 0.0f;
    bool _S787;
    if(_S774)
    {
        _S787 = (_S784.p_diffuse) > 0.0f;
    }
    else
    {
        _S787 = false;
    }
    if(_S787)
    {
        float _S788 = diffusePDF(_S760, (F32_abs((_S757))), material_13, _S784);
        (*pdfs_0)[int(0)] = _S788;
        float3  _S789 = diffuseBSDF(out_dir_1, _S759, material_13, _S784);
        (*throughputs_0)[int(0)] = _S789;
    }
    float _S790 = _slang_select(refracted_5, _S784.p_refract,_S784.p_reflect);
    bool _S791 = _S790 > 0.0f;
    if(_S791)
    {
        float _S792 = vndfPDF(_S756, ggx_n_1, _S759, (F32_abs((_S757))), _S762, _S763, _S784.v_dot_h);
        if(refracted_5)
        {
            float _S793 = refractPDF(dot_0(out_dir_1, ggx_n_1), _S792, _S784, eta_i_4, eta_o_3);
            (*pdfs_0)[int(1)] = _S793;
            float _S794 = maskingG1(out_dir_1, _S759, -1.0f, _S762, _S763);
            float3  _S795 = refractBSDF(_S794, material_13, _S784);
            (*throughputs_0)[int(1)] = _S795;
        }
        else
        {
            float _S796 = reflectPDF(_S792, _S784);
            (*pdfs_0)[int(2)] = _S796;
            float _S797 = maskingG1(out_dir_1, _S759, 1.0f, _S762, _S763);
            float3  _S798 = reflectBSDF(_S797, _S784);
            (*throughputs_0)[int(2)] = _S798;
        }
    }
    if(_S775)
    {
        _S787 = (_S784.p_sheen_velvet) > 0.0f;
    }
    else
    {
        _S787 = false;
    }
    if(_S787)
    {
        float _S799 = sheenVelvetPDF(_S760, (F32_abs((_S757))), _S784);
        (*pdfs_0)[int(3)] = _S799;
        float3  _S800 = sheenVelvetBSDF(out_dir_1, _S756, ggx_n_1, _S759, material_13, _S784);
        (*throughputs_0)[int(3)] = _S800;
    }
    if(_S773)
    {
        _S773 = (_S784.p_toon) > 0.0f;
    }
    else
    {
        _S773 = false;
    }
    if(_S773)
    {
        ToonProfile _S801 = toonProfile(_S756, _S759, material_13);
        float _S802 = toonPDF(out_dir_1, _S759, _S801, _S784);
        (*pdfs_0)[int(4)] = _S802;
        float3  _S803 = toonBSDF(out_dir_1, _S759, _S801, _S784);
        (*throughputs_0)[int(4)] = _S803;
    }
    if(_S776)
    {
        _S773 = (_S784.p_coat) > 0.0f;
    }
    else
    {
        _S773 = false;
    }
    if(_S773)
    {
        float _S804 = coatPDF(_S756, _S783, _S765, _S784);
        (*pdfs_0)[int(5)] = _S804;
        float3  _S805 = coatBSDF(_S784);
        (*throughputs_0)[int(5)] = _S805;
    }
    return;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_4, float3  dir_7, FKSurface * surface_1, BSDFMaterial * material_14, float2  eta_1, bool is_inside_2, Facets * facets_1, float pdf_1, FixedArray<float3 , 6>  * terms_0, FixedArray<float, 6>  * pdfs_1)
{
    bool _S806 = wrongSide_0(is_inside_2, false, dir_7, surface_1->geometry_n);
    BSDF(in_dir_4, dir_7, surface_1->smooth_n, *material_14, eta_1.x, eta_1.y, _S806, *facets_1, terms_0, pdfs_1);
    float3  _S807 = make_float3 (0.0f);
    uint i_11 = 0U;
    float3  f_2 = _S807;
    for(;;)
    {
        if(i_11 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S808 = ((*pdfs_1)[i_11]) > 0.0f;
        if(_S808)
        {
            float3  _S809 = (*terms_0)[i_11] * make_float3 ((*pdfs_1)[i_11]) / make_float3 ((*pdfs_1)[i_11] + pdf_1);
            (*terms_0)[i_11] = _S809;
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
    float3  _S810 = make_float3 (0.0f);
    bool shaded_0 = false;
    float3  world_0 = _S810;
    uint i_13 = 0U;
    float3  color_1 = _S810;
    for(;;)
    {
        if(i_13 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S811 = ((*pdfs_2)[i_13]) > 0.0f;
        if(_S811)
        {
            bool _S812 = (fcptWorldReadsPath());
            bool _S813;
            if(_S812)
            {
                _S813 = true;
            }
            else
            {
                _S813 = !shaded_0;
            }
            bool shaded_1;
            float3  world_1;
            if(_S813)
            {
                bool _S814 = i_13 == 5U;
                uint _S815 = _slang_select(_S814, 5U,i_13);
                bool _S816 = i_13 == 4U;
                uint _S817 = _slang_select(_S816, 6U,_S815);
                bool _S818 = i_13 == 3U;
                uint _S819 = _slang_select(_S818, 4U,_S817);
                float3  _S820 = (fcptEnvMapSample((dir_8), (depth_1), (_S819)));
                world_1 = _S820;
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
    uint2  _S821 = (fcptEnvironmentCdfSize());
    uint2  _S822 = make_uint2 (1U, 0U);
    uint2  _S823 = _S821 - _S822;
    float2  _S824 = drawPair(init_random_state_0, 6U);
    float2  _S825 = drawPair(init_random_state_0, 7U);
    uint _S826 = _S823.x;
    uint _S827 = searchCDF_0(make_uint2 (_S826, 0U), make_uint2 (0U, 1U), _S823.y, _S824.x);
    uint _S828 = searchCDF_0(make_uint2 (0U, _S827), _S822, _S826, _S824.y);
    float2  _S829 = make_float2 ((float)_S823.x, (float)_S823.y);
    float2  _S830 = (make_float2 (float(_S828), float(_S827)) + _S825) / _S829 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S831 = _S830.y;
    float _S832 = (F32_sin((_S831)));
    float _S833 = _S830.x;
    float3  _S834 = skyFrame_0(make_float3 (_S832 * (F32_cos((_S833))), (F32_cos((_S831))), _S832 * (F32_sin((_S833)))));
    float _S835 = environmentPdf_0(_S834);
    bool _S836 = !(_S835 > 0.0f);
    if(_S836)
    {
        float3  _S837 = make_float3 (0.0f);
        return SkySample_x24init_0(_S834, _S837, _S837, init_random_state_0);
    }
    BSDFMaterial _S838 = pathMaterial(surface_2->material, wavelength_3);
    BSDFMaterial _S839 = _S838;
    FixedArray<float3 , 6>  terms_2;
    FixedArray<float, 6>  pdfs_3;
    float3  _S840 = skyLobes_0(ray_0->unit_direction, _S834, surface_2, &_S839, eta_2, is_inside_3, facets_2, _S835, &terms_2, &pdfs_3);
    float3  _S841 = make_float3 (0.0f);
    bool _S842 = all_1(_S840 == _S841);
    if(_S842)
    {
        return SkySample_x24init_0(_S834, _S841, _S841, init_random_state_0);
    }
    bool _S843 = (fcptWorldReadsPath());
    float3  seen_0;
    if(_S843)
    {
        uint _S844 = context_2->depth + 1U;
        FixedArray<float3 , 6>  _S845 = terms_2;
        FixedArray<float, 6>  _S846 = pdfs_3;
        float3  _S847 = skyColor_0(_S834, &_S845, &_S846, _S844);
        seen_0 = _S847;
    }
    else
    {
        seen_0 = _S840;
    }
    float3  _S848 = skyRadiance_0(ray_0->origin, surface_2, is_inside_3, _S834, context_2, init_random_state_0);
    return SkySample_x24init_0(_S834, _S848, seen_0 * _S848, init_random_state_0);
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
    SampleBSDF _S849 = (fcptConnectHair((surface_3->hair), ((&surface_3->material)->albedo), ((&surface_3->material)->specular_tint), (in_dir_5), (light_1->dir)));
    float3  _S850 = _S849.throughput * make_float3 (_S849.pdf);
    float _S851 = light_1->density;
    float _S852 = 1.0f + _S849.pdf * _S849.pdf / (light_1->density * light_1->density);
    bool _S853;
    if(competing_0)
    {
        _S853 = _S851 > 0.0f;
    }
    else
    {
        _S853 = false;
    }
    float _S854 = _slang_select(_S853, _S852,1.0f);
    return _S850 / make_float3 (_S854) * light_1->radiance;
}

__device__ __noinline__ Random draw(uint address_2, uint variable_2)
{
    uint _S855 = noiseTexel_0(address_2, variable_2);
    bool _S856 = (variable_2 & 2147483648U) != 0U;
    bool _S857 = _S855 == 4294967295U;
    if(_S857)
    {
        uint _S858 = stream(address_2, variable_2 & 2147483647U);
        Random _S859 = pcg(_S858);
        if(_S856)
        {
            Random _S860 = pcg(_S859.state);
            return Random_x24init_0(address_2, _S860.value);
        }
        return Random_x24init_0(address_2, _S859.value);
    }
    uint _S861 = _slang_select(_S856, 16U,0U);
    float _S862 = noiseValue_0(_S855 >> _S861);
    return Random_x24init_0(address_2, _S862);
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_9, float3  radiance_1, float density_0, uint random_state_3)
{
    TreeSample _S863;
    (&_S863)->dir = dir_9;
    (&_S863)->radiance = radiance_1;
    (&_S863)->density = density_0;
    (&_S863)->random_state = random_state_3;
    return _S863;
}

__device__ uint pickChild(LightNode first_1, LightNode second_1, float3  p_11, float3  normal_4, float * pick_0, float * probability_3)
{
    float _S864 = importance(first_1, p_11, normal_4);
    float _S865 = importance(second_1, p_11, normal_4);
    float2  _S866 = make_float2 (_S864, _S865);
    bool _S867 = _S864 == 0.0f;
    bool _S868;
    if(_S867)
    {
        _S868 = _S865 == 0.0f;
    }
    else
    {
        _S868 = false;
    }
    if(_S868)
    {
        return 2U;
    }
    float _S869 = _S864 + _S865;
    bool _S870 = _S865 > 0.0f;
    if(_S870)
    {
        _S868 = (*pick_0 * _S869) >= _S864;
    }
    else
    {
        _S868 = false;
    }
    uint _S871 = uint(_S868);
    float _S872 = (F32_min(((*pick_0 * _S869 - float(_S871) * _S864) / _slang_vector_get_element(_S866, _S871)), (0.99999994039535522f)));
    *pick_0 = _S872;
    float _S873 = *probability_3 * (_slang_vector_get_element(_S866, _S871) / _S869);
    *probability_3 = _S873;
    return _S871;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_12, float u1_0, float u2_0)
{
    float3  _S874 = center_1 - p_12;
    float _S875 = radius_1 * radius_1 / dot_0(_S874, _S874);
    float _S876 = u1_0 * _S875 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S875), (0.0f)))))));
    float _S877 = 2.0f * u1_0;
    bool _S878 = _S875 >= 1.0f;
    float _S879 = _slang_select(_S878, _S877,_S876);
    float _S880 = (F32_sqrt(((F32_max((_S879 * (2.0f - _S879)), (0.0f))))));
    float _S881 = 6.28318548202514648f * u2_0;
    float3  _S882 = make_float3 (_S880 * (F32_cos((_S881))), 1.0f - _S879, _S880 * (F32_sin((_S881))));
    float3  _S883 = ((((_S874)) * make_float3(rnorm3df(((_S874)).x, ((_S874)).y, ((_S874)).z))));
    float3  _S884 = tangentToWorld(_S882, _S883);
    return _S884;
}

__device__ float3  pointLightRadiance(float3  color_3, float intensity_0, float radius_2)
{
    return color_3 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S885 = center_2 - ray_1->origin;
    float3  _S886 = ray_1->unit_direction;
    float _S887 = dot_0(_S885, ray_1->unit_direction);
    float3  _S888 = _S885 - make_float3 (_S887) * _S886;
    float _S889 = dot_0(_S888, _S888);
    float _S890 = radius_3 * radius_3;
    bool _S891 = _S889 > _S890;
    if(_S891)
    {
        return 4.294967296e+09f;
    }
    float _S892 = (F32_sqrt((_S890 - _S889)));
    float _S893 = _S887 - _S892;
    float _S894 = _S887 + _S892;
    bool _S895 = _S893 > 0.0000152587890625f;
    bool _S896;
    if(_S895)
    {
        _S896 = _S893 < max_len_0;
    }
    else
    {
        _S896 = false;
    }
    if(_S896)
    {
        return _S893;
    }
    bool _S897 = _S894 > 0.0000152587890625f;
    if(_S897)
    {
        _S896 = _S894 < max_len_0;
    }
    else
    {
        _S896 = false;
    }
    if(_S896)
    {
        return _S894;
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
    float _S898 = sign_0(dot_0(- dir_10, n_7));
    float3  _S899 = emissive_0 * make_float3 ((F32_max((_S898), (0.0f))));
    bool _S900 = ((true));
    float3  _S901 = _slang_select(_S900, emissive_0,_S899);
    return _S901;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_2, float3  geometry_n_1, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S902 = draw(init_random_state_1, 4U);
    float3  _S903 = make_float3 (0.0f);
    TreeSample _S904 = TreeSample_x24init_0(_S903, _S903, 0.0f, init_random_state_1);
    TreeSample sample_0 = _S904;
    float3  _S905 = _slang_select(sided_0, _S903,smooth_n_2);
    float3  _S906 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_2;
    float pick_1 = _S902.value;
    float probability_4 = 1.0f;
    uint n_8 = 0U;
    for(;;)
    {
        uint4  _S907 = (fcptLightNode((n_8)));
        if((_S907.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S908 = (fcptLightSecond((n_8)));
        uint _S909 = n_8 + 1U;
        LightNode _S910 = (fcptLightBounds((_S909)));
        LightNode _S911 = (fcptLightBounds((_S908)));
        uint _S912 = pickChild(_S910, _S911, origin_4, _S905, &pick_1, &probability_4);
        bool _S913 = _S912 > 1U;
        if(_S913)
        {
            return sample_0;
        }
        bool _S914 = _S912 == 1U;
        uint _S915 = _slang_select(_S914, _S908,_S909);
        n_8 = _S915;
    }
    bool _S916 = n_8 == 0U;
    bool _S917;
    if(_S916)
    {
        LightNode _S918 = (fcptLightBounds((0U)));
        float _S919 = importance(_S918, origin_4, _S905);
        _S917 = !(_S919 > 0.0f);
    }
    else
    {
        _S917 = false;
    }
    if(_S917)
    {
        return sample_0;
    }
    uint4  _S920 = (fcptLightNode((n_8)));
    float2  _S921 = make_float2 (0.0f);
    FKHit _S922 = Hit_x24init_0(_S921, 4294967295U, 0U, 0U, 0.0f);
    uint _S923 = _S920.x;
    bool _S924 = _S923 == 2U;
    if(_S924)
    {
        _S917 = (_S920.w) == 0U;
    }
    else
    {
        _S917 = false;
    }
    float3  start_4;
    float3  lift_n_0;
    float3  shadow_1;
    float3  emitter_point_0;
    FKHit emitter_0;
    if(_S917)
    {
        uint _S925 = _S920.y;
        FKLight _S926 = (fcptLight((_S925)));
        if(sided_0)
        {
            float _S927 = sign_0(dot_0(geometry_n_1, _S926.position - origin_4));
            float3  lift_n_1 = smooth_n_2 * make_float3 (_S927);
            float3  _S928 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            start_4 = _S928;
            lift_n_0 = lift_n_1;
        }
        else
        {
            start_4 = _S906;
            lift_n_0 = smooth_n_2;
        }
        bool _S929 = (_S926.variance) == 0.0f;
        if(_S929)
        {
            float3  _S930 = _S926.position - start_4;
            float3  _S931 = ((((_S930)) * make_float3(rnorm3df(((_S930)).x, ((_S930)).y, ((_S930)).z))));
            (&sample_0)->dir = _S931;
            float3  _S932 = _S926.color * make_float3 (_S926.intensity) / make_float3 (dot_0(_S930, _S930) * probability_4);
            (&sample_0)->radiance = _S932;
            shadow_1 = _S930;
            emitter_0 = _S922;
            emitter_point_0 = _S903;
        }
        else
        {
            float2  _S933 = drawPair(init_random_state_1, 5U);
            float3  _S934 = sampleSphere(_S926.position, _S926.variance, start_4, _S933.x, _S933.y);
            (&sample_0)->dir = _S934;
            float _S935 = sphereDensity(_S926.position, _S926.variance, start_4);
            float _S936 = probability_4 * _S935;
            (&sample_0)->density = _S936;
            float3  _S937 = pointLightRadiance(_S926.color, _S926.intensity, _S926.variance);
            float3  _S938 = _S937 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S938;
            FKRay _S939 = Ray_x24init_0(start_4, (&sample_0)->dir);
            float _S940 = raySphere_0(_S926.position, _S926.variance, &_S939, 4.294967296e+09f);
            float3  shadow_2 = (&sample_0)->dir * make_float3 (_S940);
            FKHit _S941 = Hit_x24init_0(_S921, _S925, 0U, 1U, 0.0f);
            float3  _S942 = start_4 + shadow_2;
            shadow_1 = shadow_2;
            emitter_0 = _S941;
            emitter_point_0 = _S942;
        }
    }
    else
    {
        bool _S943 = _S923 != 2U;
        uint triangle_index_2;
        if(_S943)
        {
            uint _S944 = (fcptTriangleOffset((_S920.y)));
            uint _S945 = _S944 + _S920.z;
            triangle_index_2 = _S945;
        }
        else
        {
            triangle_index_2 = 4294967295U;
        }
        uint _S946 = _S920.y;
        Matrix<float, 3, 3>  _S947 = (fcptWorldTriangle((_S946), (triangle_index_2)));
        float2  _S948 = drawPair(init_random_state_1, 5U);
        float _S949 = (F32_sqrt((_S948.x)));
        float _S950 = _S948.y;
        float2  _S951 = make_float2 (_S949 * (1.0f - _S950), _S949 * _S950);
        uint _S952 = _S920.w;
        bool _S953 = _S952 == 1U;
        float2  uv_1;
        if(_S953)
        {
            float2  _S954 = make_float2 (2.0f) * _S948 - make_float2 (1.0f);
            uv_1 = _S954;
        }
        else
        {
            bool _S955 = _S952 == 2U;
            if(_S955)
            {
                float _S956 = 6.28318548202514648f * _S950;
                float2  _S957 = make_float2 (_S949) * make_float2 ((F32_cos((_S956))), (F32_sin((_S956))));
                uv_1 = _S957;
            }
            else
            {
                uv_1 = _S951;
            }
        }
        float _S958 = 1.0f - uv_1.x - uv_1.y;
        float _S959 = 1.0f - _S949;
        bool _S960 = _S952 == 0U;
        float _S961 = _slang_select(_S960, _S959,_S958);
        float3  _S962 = mul_0(make_float3 (_S961, uv_1.x, uv_1.y), _S947);
        float3  _S963 = cross_0(_S947.rows[int(1)] - _S947.rows[int(0)], _S947.rows[int(2)] - _S947.rows[int(0)]);
        if(_S924)
        {
            _S917 = !((dot_0(_S963, _S962 - origin_4)) > 0.0f);
        }
        else
        {
            _S917 = false;
        }
        if(_S917)
        {
            return sample_0;
        }
        if(sided_0)
        {
            float _S964 = sign_0(dot_0(geometry_n_1, _S962 - origin_4));
            float3  lift_n_2 = smooth_n_2 * make_float3 (_S964);
            float3  _S965 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            start_4 = _S965;
            lift_n_0 = lift_n_2;
        }
        else
        {
            bool _S966 = !((dot_0(smooth_n_2, _S962 - origin_4)) > 0.0f);
            if(_S966)
            {
                return sample_0;
            }
            start_4 = _S906;
            lift_n_0 = smooth_n_2;
        }
        FKHit _S967 = Hit_x24init_0(uv_1, _S946, triangle_index_2, _S923 / 2U, 0.0f);
        float3  _S968 = _S962 - start_4;
        float3  _S969 = ((((_S968)) * make_float3(rnorm3df(((_S968)).x, ((_S968)).y, ((_S968)).z))));
        (&sample_0)->dir = _S969;
        float _S970 = probability_4;
        float _S971 = _slang_select(_S953, 8.0f,1.0f);
        bool _S972 = _S952 == 2U;
        float _S973 = _slang_select(_S972, 6.28318548202514648f,_S971);
        float _S974 = solidAngle(_S970, _S963 * make_float3 (_S973), _S968);
        (&sample_0)->density = _S974;
        shadow_1 = _S968;
        emitter_0 = _S967;
        emitter_point_0 = _S962;
    }
    FKHit _S975 = emitter_0;
    float3  _S976 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, init_random_state_1, &_S975);
    bool _S977 = (emitter_0.instance_index) != 4294967295U;
    if(_S977)
    {
        bool _S978 = (fcptShadowFirst());
        bool _S979 = !_S978;
        if(_S979)
        {
            _S917 = true;
        }
        else
        {
            _S917 = !all_1(_S976 == _S903);
        }
    }
    else
    {
        _S917 = false;
    }
    if(_S917)
    {
        FKSurface _S980 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (init_random_state_1), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S980.random_state;
        float3  _S981 = emitted_0(_S980.material.emissive, (&sample_0)->dir, _S980.smooth_n);
        float3  _S982 = _slang_select(_S980.skip, _S903,_S981);
        float3  _S983 = _S982 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S983;
    }
    float3  _S984 = (&sample_0)->radiance * _S976;
    bool _S985 = all_1(_S976 == _S903);
    float3  _S986 = _slang_select(_S985, _S903,_S984);
    (&sample_0)->radiance = _S986;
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
    float _S987 = 1.0f / (1.0f + b_2 / a_6 * (b_2 / a_6));
    bool _S988 = b_2 > 0.0f;
    float _S989 = _slang_select(_S988, _S987,1.0f);
    return _S989;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_1, float3  light_point_1)
{
    bool _S990 = vertex_0->none;
    if(_S990)
    {
        return 1.0f;
    }
    uint _S991 = (fcptLightSlot((*hit_1)));
    float _S992 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S991, light_point_1);
    float _S993 = powerHeuristic(vertex_0->pdf, _S992);
    return _S993;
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
    bool _S994 = wavelength_4 > 0.0f;
    if(_S994)
    {
        float _S995 = upsample(f_4, wavelength_4);
        return weight_0 * make_float3 (_S995);
    }
    return f_4;
}

static __device__ uint extractBits_0(uint e_1, uint offset_0, uint count_1)
{
    return (e_1 >> offset_0) & ((1U << count_1) - 1U);
}

__device__ float3  safeDivide(float3  a_7, float3  b_3)
{
    float3  _S996 = a_7 / b_3;
    float3  _S997 = make_float3 (0.0f);
    bool3  _S998 = b_3 == _S997;
    float3  _S999 = _slang_select(_S998, _S997,_S996);
    return _S999;
}

static __device__ uint insertBits_0(uint e_2, uint newbits_0, uint offset_1, uint count_2)
{
    uint _S1000 = (1U << count_2) - 1U;
    return (e_2 & (~(_S1000 << offset_1))) | ((newbits_0 & _S1000) << offset_1);
}

__device__ Reservoir withEnd(Reservoir r_2, uint end_type_0, uint end_0, float3  f_5)
{
    Reservoir candidate_0 = r_2;
    uint _S1001 = insertBits_0(r_2.path, end_0, 0U, 5U);
    uint _S1002 = insertBits_0(_S1001, end_type_0, 12U, 3U);
    (&candidate_0)->path = _S1002;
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
    float _S1003 = rgb_to_greyscale(abs_0(f_6));
    return _S1003;
}

__device__ void offer(Selection * sel_2, Reservoir candidate_1, float3  weight_1)
{
    float _S1004 = resamplingTarget(weight_1);
    bool _S1005 = _S1004 > 0.0f;
    bool _S1006;
    if(_S1005)
    {
        _S1006 = _S1004 < 3.00000000549775576e+38f;
    }
    else
    {
        _S1006 = false;
    }
    bool _S1007 = !_S1006;
    if(_S1007)
    {
        return;
    }
    bool _S1008 = sel_2->sums;
    if(_S1008)
    {
        float3  _S1009 = sel_2->color + weight_1;
        sel_2->color = _S1009;
        return;
    }
    float _S1010 = sel_2->w_sum + _S1004;
    sel_2->w_sum = _S1010;
    float3  _S1011 = sel_2->color + weight_1;
    sel_2->color = _S1011;
    Random _S1012 = pcg(sel_2->random_state);
    sel_2->random_state = _S1012.state;
    bool _S1013 = (_S1012.value * sel_2->w_sum) <= _S1004;
    if(_S1013)
    {
        sel_2->r = candidate_1;
    }
    return;
}

static __device__ Shift escape_0(Reservoir * r_3, bool replay_1, uint stop_0, uint rc_0, uint end_1, uint end_type_1, float scale_3, uint strata_0, Reservoir * chain_0, float3  chain_throughput_0, uint b_4, FKRay * ray_2, float3  throughput_0, float density_1, Vertex * prev_0, NEEVertex * nee_vertex_0, float sky_pdf_0, float3  spectral_weight_0, float wavelength_5, Selection * sel_3)
{
    Shift _S1014 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
    bool _S1015 = !nee_vertex_0->none;
    float _S1016 = _slang_select(_S1015, sky_pdf_0,0.0f);
    float3  _S1017 = ray_2->unit_direction;
    float _S1018 = escapeWeight_0(_S1016, ray_2->unit_direction);
    uint _S1019 = prev_0->lobe;
    bool _S1020 = (fcptFlagsEscapes());
    float3  _S1021 = environment_0(_S1017, b_4, (prev_0->lobe) | _slang_select(_S1020, 8U,0U));
    float3  _S1022 = pathColor(throughput_0 * _S1021, spectral_weight_0, wavelength_5);
    if(replay_1)
    {
        bool _S1023 = b_4 == stop_0;
        bool _S1024;
        if(_S1023)
        {
            _S1024 = rc_0 == 3U;
        }
        else
        {
            _S1024 = false;
        }
        if(_S1024)
        {
            return Shift_x24init_0(_S1022 * make_float3 (_S1018) / make_float3 (r_3->jac), density_1 / r_3->jac);
        }
        bool _S1025 = rc_0 == 0U;
        if(_S1025)
        {
            _S1024 = end_type_1 == 3U;
        }
        else
        {
            _S1024 = false;
        }
        if(_S1024)
        {
            _S1024 = b_4 == end_1;
        }
        else
        {
            _S1024 = false;
        }
        if(_S1024)
        {
            _S1024 = !prev_0->rough;
        }
        else
        {
            _S1024 = false;
        }
        if(_S1024)
        {
            return Shift_x24init_0(_S1022 * make_float3 (_S1018), 1.0f);
        }
        return _S1014;
    }
    Reservoir candidate_2 = *chain_0;
    uint _S1026 = chain_0->path;
    uint _S1027 = extractBits_0(chain_0->path, 10U, 2U);
    bool _S1028 = _S1027 == 1U;
    if(_S1028)
    {
        uint _S1029 = extractBits_0(_S1026, 5U, 5U);
        bool _S1030 = _S1029 == b_4;
        float _S1031 = _slang_select(_S1030, 1.0f,_S1018);
        float3  _S1032 = safeDivide(_S1022 * make_float3 (_S1031), chain_throughput_0);
        (&candidate_2)->radiance = _S1032;
    }
    else
    {
        bool _S1033 = prev_0->rough;
        if(_S1033)
        {
            uint _S1034 = insertBits_0(strata_0, b_4 + 1U, 5U, 5U);
            uint _S1035 = insertBits_0(_S1034, 3U, 10U, 2U);
            uint _S1036 = insertBits_0(_S1035, _S1019, 15U, 3U);
            bool _S1037 = prev_0->inside;
            uint _S1038 = _slang_select(_S1037, 1U,0U);
            uint _S1039 = insertBits_0(_S1036, _S1038, 22U, 1U);
            (&candidate_2)->path = _S1039;
            (&candidate_2)->jac = prev_0->pdf;
            (&candidate_2)->dir = _S1017;
        }
    }
    float3  _S1040 = _S1022 * make_float3 (_S1018);
    Reservoir _S1041 = withEnd(candidate_2, 3U, b_4, _S1040);
    offer(sel_3, _S1041, _S1040 * make_float3 (scale_3) / make_float3 (density_1));
    return _S1014;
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
    float3  _S1042 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_3)->f = _S1042;
    float _S1043 = r_4.jac * shifted_0.jac;
    (&candidate_3)->jac = _S1043;
    offer(sel_4, candidate_3, make_float3 (mis_0) * shifted_0.f * make_float3 (r_4.w));
    return;
}

__device__ Reservoir finalize(Selection sel_5, float c_1)
{
    Reservoir r_5 = sel_5.r;
    float _S1044 = resamplingTarget((&r_5)->f);
    float _S1045 = sel_5.w_sum / _S1044;
    bool _S1046 = _S1044 > 0.0f;
    float _S1047 = _slang_select(_S1046, _S1045,0.0f);
    (&r_5)->w = _S1047;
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
    uint2  _S1048 = uint2 {global_invocation_id_0.x, global_invocation_id_0.y};
    int2  _S1049 = make_int2 ((int)_S1048.x, (int)_S1048.y);
    float3  _S1050 = make_float3 (0.0f);
    float2  _S1051 = make_float2 (0.0f);
    FKHit _S1052 = Hit_x24init_0(_S1051, 0U, 0U, 0U, 0.0f);
    Domain _S1053 = Domain_x24init_0(_S1050, _S1050, &_S1052, 0.0f, 0.0f, _S1051);
    Domain dom_5 = _S1053;
    bool _S1054 = (fcptCurrentDomain((_S1049), (&dom_5)));
    bool _S1055 = !_S1054;
    if(_S1055)
    {
        Reservoir _S1056 = (Reservoir{});
        fcptStoreReservoirPrevious((_S1049), (_S1056), ((&dom_5)->hit));
        return;
    }
    Reservoir _S1057 = (fcptLoadReservoirTemporal((_S1049)));
    FixedArray<int2 , 3>  partners_0;
    uint t_7 = 0U;
    uint domains_0 = 0U;
    float count_3 = 0.0f;
    float c_sum_0 = _S1057.c;
    for(;;)
    {
        uint _S1058 = (fcptRestirNeighbours());
        if(t_7 < _S1058)
        {
        }
        else
        {
            break;
        }
        int2  _S1059 = partner_0(_S1049, t_7);
        partners_0[t_7] = _S1059;
        Domain neighbor_0 = _S1053;
        bool _S1060 = (fcptCurrentDomain((_S1059), (&neighbor_0)));
        if(_S1060)
        {
            uint domains_1 = domains_0 | (1U << t_7);
            float count_4 = count_3 + 1.0f;
            uint4  _S1061 = (fcptReservoirTemporal((_S1059), (0U)));
            float c_sum_1 = c_sum_0 + (U32_asfloat((_S1061.w)));
            domains_0 = domains_1;
            count_3 = count_4;
            c_sum_0 = c_sum_1;
        }
        uint t_8 = t_7 + 1U;
        t_7 = t_8;
    }
    float _S1062 = _S1057.c / (F32_max((count_3), (1.0f)));
    float _S1063 = resamplingTarget(_S1057.f);
    bool _S1064 = count_3 == 0.0f;
    float _S1065 = _slang_select(_S1064, 1.0f,0.0f);
    Selection _S1066 = (Selection{});
    Selection sel_6 = _S1066;
    uint _S1067 = (fcptFrame());
    uint _S1068 = hash(_S1067);
    uint _S1069 = global_invocation_id_0.x;
    uint2  _S1070 = (fcptRenderSize());
    uint _S1071 = stream(_S1068, _S1069 + _S1070.x * global_invocation_id_0.y);
    uint _S1072 = stream(_S1071, 195U);
    (&sel_6)->random_state = _S1072;
    t_7 = 0U;
    float canonical_mis_0 = _S1065;
    for(;;)
    {
        uint _S1073 = (fcptRestirNeighbours());
        if(t_7 < _S1073)
        {
        }
        else
        {
            break;
        }
        int2  _S1074 = partners_0[t_7];
        bool _S1075 = ((domains_0 >> t_7) & 1U) != 0U;
        if(_S1075)
        {
            Reservoir _S1076 = (fcptLoadReservoirTemporal((_S1074)));
            uint4  _S1077 = (fcptShiftData((_S1074), (t_7)));
            float4  _S1078 = asfloat_0(_S1077);
            uint4  _S1079 = (fcptShiftData((_S1049), (t_7)));
            float4  _S1080 = asfloat_0(_S1079);
            float _S1081 = (_S1076.c + _S1062) / c_sum_0;
            bool _S1082 = _S1063 > 0.0f;
            float canonical_mis_1;
            if(_S1082)
            {
                float _S1083 = _S1081 * _S1062 * _S1063;
                float _S1084 = _S1062 * _S1063;
                float _S1085 = resamplingTarget(float3 {_S1080.x, _S1080.y, _S1080.z});
                float canonical_mis_2 = canonical_mis_0 + _S1083 / (_S1084 + _S1076.c * _S1085);
                canonical_mis_1 = canonical_mis_2;
            }
            else
            {
                canonical_mis_1 = canonical_mis_0;
            }
            float _S1086 = resamplingTarget(_S1076.f);
            float3  _S1087 = float3 {_S1078.x, _S1078.y, _S1078.z};
            Shift _S1088 = Shift_x24init_0(_S1087, _S1078.w);
            float _S1089 = _S1081 * _S1076.c * _S1086;
            float _S1090 = _S1076.c * _S1086;
            float _S1091 = resamplingTarget(_S1087);
            offerShifted(&sel_6, _S1076, _S1088, _S1089 / (_S1090 + _S1062 * _S1091));
            canonical_mis_0 = canonical_mis_1;
        }
        uint t_9 = t_7 + 1U;
        t_7 = t_9;
    }
    offerShifted(&sel_6, _S1057, Shift_x24init_0(_S1057.f, 1.0f), canonical_mis_0);
    Reservoir _S1092 = finalize(sel_6, c_sum_0);
    fcptStoreReservoirPrevious((_S1049), (_S1092), ((&dom_5)->hit));
    fcptStorePreviousLayer((_S1049), (5U), (make_uint4 (asuint_0((&(&dom_5)->hit)->uv).x, asuint_0((&(&dom_5)->hit)->uv).y, 0U, 0U)));
    fcptAddColor((_S1049), (make_float4 ((&sel_6)->color.x, (&sel_6)->color.y, (&sel_6)->color.z, 0.0f)));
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
    uint _S1093 = queuedShift_0(workgroup_id_1, local_invocation_index_1);
    bool _S1094 = _S1093 != 4294967295U;
    if(_S1094)
    {
        uint2  _S1095 = make_uint2 (_S1093, _S1093 >> 14U) & make_uint2 (16383U);
        int2  _S1096 = make_int2 ((int)_S1095.x, (int)_S1095.y);
        ShiftJob _S1097 = (ShiftJob{});
        ShiftJob shift_job_0 = _S1097;
        Shift _S1098 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
        uint _S1099 = _S1093 >> 28U;
        bool _S1100 = spatialJob_0(_S1096, _S1099, &shift_job_0, true);
        Shift shifted_1;
        if(_S1100)
        {
            Domain _S1101 = (&shift_job_0)->dom;
            Reservoir _S1102 = (&shift_job_0)->r;
            Shift _S1103 = passShift_0(&_S1101, &_S1102);
            shifted_1 = _S1103;
        }
        else
        {
            shifted_1 = _S1098;
        }
        fcptStoreShiftData((_S1096), (_S1099), (make_uint4 (asuint_1(shifted_1.f).x, asuint_1(shifted_1.f).y, asuint_1(shifted_1.f).z, (F32_asuint((shifted_1.jac))))));
    }
    return;
}

static __device__ void restir_temporal_shift_0(uint3  workgroup_id_2, uint local_invocation_index_2)
{
    uint _S1104 = queuedShift_0(workgroup_id_2, local_invocation_index_2);
    bool _S1105 = _S1104 != 4294967295U;
    if(_S1105)
    {
        uint2  _S1106 = make_uint2 (_S1104, _S1104 >> 14U) & make_uint2 (16383U);
        int2  _S1107 = make_int2 ((int)_S1106.x, (int)_S1106.y);
        int2  _S1108 = storedNeighbor_0(_S1107);
        uint _S1109 = _S1104 >> 28U;
        Shift _S1110 = temporalShiftAt_0(_S1107, _S1108, _S1109);
        fcptStoreTemporalShift((_S1107), (_S1109), (make_uint4 (asuint_1(_S1110.f).x, asuint_1(_S1110.f).y, asuint_1(_S1110.f).z, (F32_asuint((_S1110.jac))))));
    }
    return;
}

static __device__ float interpolate_0(float a_8, float b_5, float t_10)
{
    return a_8 + (b_5 - a_8) * t_10;
}

static __device__ void restir_temporal_0(uint3  global_invocation_id_1)
{
    uint2  _S1111 = uint2 {global_invocation_id_1.x, global_invocation_id_1.y};
    int2  _S1112 = make_int2 ((int)_S1111.x, (int)_S1111.y);
    float3  _S1113 = make_float3 (0.0f);
    float2  _S1114 = make_float2 (0.0f);
    FKHit _S1115 = Hit_x24init_0(_S1114, 0U, 0U, 0U, 0.0f);
    Domain _S1116 = Domain_x24init_0(_S1113, _S1113, &_S1115, 0.0f, 0.0f, _S1114);
    Domain dom_6 = _S1116;
    bool _S1117 = (fcptCurrentDomain((_S1112), (&dom_6)));
    bool _S1118 = !_S1117;
    if(_S1118)
    {
        Reservoir _S1119 = (Reservoir{});
        fcptStoreReservoirTemporal((_S1112), (_S1119), ((&dom_6)->hit));
        return;
    }
    Reservoir _S1120 = (fcptLoadReservoirInitial((_S1112)));
    bool _S1121 = (fcptTemporalQueued());
    bool _S1122 = (fcptSceneUnchanged());
    bool _S1123;
    if(_S1122)
    {
        _S1123 = true;
    }
    else
    {
        _S1123 = !_S1121;
    }
    int2  _S1124;
    if(_S1123)
    {
        int2  _S1125 = sampleNeighbor_0(_S1112, _S1120.seed);
        _S1124 = _S1125;
    }
    else
    {
        int2  _S1126 = storedNeighbor_0(_S1112);
        _S1124 = _S1126;
    }
    bool _S1127 = (_S1124.x) >= int(0);
    Reservoir r_6;
    if(_S1127)
    {
        Reservoir _S1128 = (fcptLoadReservoirPrevious((_S1124)));
        float _S1129 = (F32_min((_S1128.c), (20.0f)));
        uint _S1130 = (fcptRestirDecorrelation());
        bool _S1131 = _S1130 == 1U;
        float c_t_0;
        if(_S1131)
        {
            uint4  _S1132 = (fcptDuplication((_S1124)));
            float _S1133 = (U32_asfloat((_S1132.x)));
            float _S1134 = interpolate_0(20.0f, 1.0f, (F32_pow((_S1133), (0.10000000149011612f))));
            float _S1135 = (F32_min((_S1128.c), (_S1134)));
            c_t_0 = _S1135;
        }
        else
        {
            c_t_0 = _S1129;
        }
        bool _S1136 = (fcptSceneUnchanged());
        float4  _S1137 = make_float4 (_S1128.f.x, _S1128.f.y, _S1128.f.z, 1.0f);
        bool _S1138 = !_S1136;
        if(_S1138)
        {
            _S1123 = _S1121;
        }
        else
        {
            _S1123 = false;
        }
        float4  to_current_0;
        if(_S1123)
        {
            uint4  _S1139 = (fcptTemporalShift((_S1112), (0U)));
            float4  _S1140 = asfloat_0(_S1139);
            to_current_0 = _S1140;
        }
        else
        {
            if(_S1138)
            {
                _S1123 = !_S1121;
            }
            else
            {
                _S1123 = false;
            }
            if(_S1123)
            {
                Shift _S1141 = temporalShiftAt_0(_S1112, _S1124, 0U);
                float4  _S1142 = make_float4 (_S1141.f.x, _S1141.f.y, _S1141.f.z, _S1141.jac);
                to_current_0 = _S1142;
            }
            else
            {
                to_current_0 = _S1137;
            }
        }
        Domain own_1 = _S1116;
        if(_S1136)
        {
            _S1123 = true;
        }
        else
        {
            bool _S1143 = (fcptPreviousScenes());
            bool _S1144 = !_S1143;
            if(_S1144)
            {
                _S1123 = (_S1120.w) > 0.0f;
            }
            else
            {
                _S1123 = false;
            }
            if(_S1123)
            {
                bool _S1145 = (fcptStoredDomainInitial((_S1112), (_S1120.seed), (&own_1)));
                _S1123 = _S1145;
            }
            else
            {
                _S1123 = false;
            }
            if(_S1123)
            {
                Domain _S1146 = (fcptPreviousDomain((_S1124), (_S1120.seed)));
                Domain _S1147 = _S1146;
                Domain _S1148 = own_1;
                bool _S1149 = sameDomain_0(&_S1147, &_S1148);
                _S1123 = _S1149;
            }
            else
            {
                _S1123 = false;
            }
        }
        float4  _S1150 = make_float4 (_S1120.f.x, _S1120.f.y, _S1120.f.z, 1.0f);
        bool _S1151 = !_S1123;
        if(_S1151)
        {
            _S1123 = _S1121;
        }
        else
        {
            _S1123 = false;
        }
        float4  to_previous_0;
        if(_S1123)
        {
            uint4  _S1152 = (fcptTemporalShift((_S1112), (1U)));
            float4  _S1153 = asfloat_0(_S1152);
            to_previous_0 = _S1153;
        }
        else
        {
            if(_S1151)
            {
                _S1123 = !_S1121;
            }
            else
            {
                _S1123 = false;
            }
            if(_S1123)
            {
                Shift _S1154 = temporalShiftAt_0(_S1112, _S1124, 1U);
                float4  _S1155 = make_float4 (_S1154.f.x, _S1154.f.y, _S1154.f.z, _S1154.jac);
                to_previous_0 = _S1155;
            }
            else
            {
                to_previous_0 = _S1150;
            }
        }
        float _S1156 = resamplingTarget(_S1120.f);
        float _S1157 = resamplingTarget(_S1128.f);
        Selection _S1158 = (Selection{});
        Selection sel_7 = _S1158;
        uint _S1159 = (fcptFrame());
        uint _S1160 = hash(_S1159);
        uint _S1161 = global_invocation_id_1.x;
        uint2  _S1162 = (fcptRenderSize());
        uint _S1163 = stream(_S1160, _S1161 + _S1162.x * global_invocation_id_1.y);
        uint _S1164 = stream(_S1163, 194U);
        (&sel_7)->random_state = _S1164;
        float _S1165 = _S1120.c * _S1156;
        float4  _S1166 = to_previous_0;
        float _S1167 = resamplingTarget(float3 {_S1166.x, _S1166.y, _S1166.z});
        float _S1168 = _S1165 / (_S1165 + c_t_0 * _S1167);
        float _S1169 = c_t_0 * _S1157;
        float4  _S1170 = to_current_0;
        float3  _S1171 = float3 {_S1170.x, _S1170.y, _S1170.z};
        float _S1172 = resamplingTarget(_S1171);
        float _S1173 = _S1169 / (_S1169 + _S1120.c * _S1172);
        float2  _S1174 = make_float2 (_S1168, _S1173);
        offerShifted(&sel_7, _S1120, Shift_x24init_0(_S1120.f, 1.0f), _S1168);
        offerShifted(&sel_7, _S1128, Shift_x24init_0(_S1171, to_current_0.w), _S1173);
        Reservoir _S1175 = finalize(sel_7, _S1120.c + c_t_0);
        r_6 = _S1175;
    }
    else
    {
        r_6 = _S1120;
    }
    fcptStoreReservoirTemporal((_S1112), (r_6), ((&dom_6)->hit));
    return;
}

__device__ uint noiseOrigin(uint2  p_13, uint k_1)
{
    uint _S1176 = ((p_13.x) >> 11U) | (((p_13.y) >> 11U) << 4U);
    uint _S1177 = 8192U + (k_1 >> 10U) + (_S1176 << 20U);
    uint _S1178 = (fkBlueNoiseSize());
    uint2  _S1179 = noiseOffset(_S1177, _S1178);
    uint2  _S1180 = (p_13 + _S1179) & make_uint2 (2047U);
    return ((_S1180.x) | ((_S1180.y) << 11U)) | ((k_1 & 1023U) << 22U);
}

__device__ uint wavelengthStratum(uint pixel_0, uint n_9)
{
    uint _S1181 = stream(pixel_0, 512U);
    return (_S1181 + n_9 * 2654435769U) >> 25U;
}

static __device__ void restir_initial_0(uint3  global_invocation_id_2)
{
    uint2  _S1182 = uint2 {global_invocation_id_2.x, global_invocation_id_2.y};
    int2  _S1183 = make_int2 ((int)_S1182.x, (int)_S1182.y);
    float3  _S1184 = make_float3 (0.0f);
    float2  _S1185 = make_float2 (0.0f);
    FKHit _S1186 = Hit_x24init_0(_S1185, 0U, 0U, 0U, 0.0f);
    Domain _S1187 = Domain_x24init_0(_S1184, _S1184, &_S1186, 0.0f, 0.0f, _S1185);
    Domain dom_7 = _S1187;
    bool _S1188 = (fcptCurrentDomain((_S1183), (&dom_7)));
    bool _S1189 = !_S1188;
    if(_S1189)
    {
        Reservoir _S1190 = (Reservoir{});
        fcptStoreReservoirInitial((_S1183), (_S1190), ((&dom_7)->hit));
        return;
    }
    uint _S1191 = global_invocation_id_2.x;
    uint2  _S1192 = (fcptRenderSize());
    uint _S1193 = _S1191 + _S1192.x * global_invocation_id_2.y;
    uint _S1194 = (fcptFrame());
    uint _S1195 = hash(_S1194);
    uint _S1196 = stream(_S1195, _S1193);
    Selection _S1197 = (Selection{});
    Selection initial_0 = _S1197;
    uint _S1198 = stream(_S1196, 193U);
    (&initial_0)->random_state = _S1198;
    bool _S1199 = (fcptRestirUsed());
    bool _S1200 = !_S1199;
    (&initial_0)->sums = _S1200;
    uint _S1201 = stream(_S1196, 0U);
    (&(&initial_0)->r)->seed = _S1201;
    FKHit _S1202 = (&dom_7)->hit;
    uint _S1203 = (fcptSamples());
    float _S1204 = 1.0f / float(_S1203);
    FKHit hit_2 = _S1202;
    uint i_20 = 0U;
    float3  seen_1 = _S1184;
    for(;;)
    {
        uint _S1205 = (fcptSamples());
        if(i_20 < _S1205)
        {
        }
        else
        {
            break;
        }
        Reservoir _S1206 = (Reservoir{});
        Reservoir r_7 = _S1206;
        uint _S1207 = (fcptFrame());
        uint _S1208 = (fcptSamples());
        uint _S1209 = _S1207 * _S1208 + i_20;
        uint _S1210 = noiseOrigin(_S1182, _S1209);
        (&r_7)->seed = _S1210;
        uint _S1211 = insertBits_0(0U, 1U, 24U, 1U);
        uint _S1212 = wavelengthStratum(_S1193, _S1209);
        uint _S1213 = insertBits_0(_S1211, _S1212, 25U, 7U);
        (&r_7)->path = _S1213;
        Domain path_0 = dom_7;
        bool _S1214 = seedDomain_0(_S1183, (&r_7)->seed, &path_0);
        bool _S1215 = !_S1214;
        if(_S1215)
        {
            float3  _S1216 = (fcptMissed((_S1183), (path_0), (_S1204)));
            float3  seen_2 = seen_1 + _S1216;
            seen_1 = seen_2;
            uint i_21 = i_20 + 1U;
            i_20 = i_21;
            continue;
        }
        Domain _S1217 = path_0;
        Reservoir _S1218 = r_7;
        Shift _S1219 = passWalk_0(&_S1217, &_S1218, false, _S1204, &initial_0);
        bool _S1220 = ((&(&initial_0)->r)->seed) == ((&r_7)->seed);
        FKHit hit_3;
        if(_S1220)
        {
            FKHit _S1221 = (&path_0)->hit;
            hit_3 = _S1221;
        }
        else
        {
            hit_3 = hit_2;
        }
        hit_2 = hit_3;
        uint i_21 = i_20 + 1U;
        i_20 = i_21;
    }
    uint _S1222 = (fcptSamples());
    float3  seen_3 = seen_1 + (&initial_0)->glow / make_float3 (float(_S1222));
    float3  _S1223 = seen_3 + (&initial_0)->color;
    bool _S1224 = (&initial_0)->sums;
    float3  _S1225 = _slang_select(_S1224, _S1223,seen_3);
    fcptAddColor((_S1183), (make_float4 (_S1225.x, _S1225.y, _S1225.z, 1.0f)));
    Reservoir _S1226 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S1183), (_S1226), (hit_2));
    return;
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_2, float3  origin_5, float3  smooth_n_3, float3  start_5)
{
    NEEVertex _S1227;
    (&_S1227)->none = none_0;
    (&_S1227)->pdf = pdf_2;
    (&_S1227)->origin = origin_5;
    (&_S1227)->smooth_n = smooth_n_3;
    (&_S1227)->start = start_5;
    return _S1227;
}

static __device__ Vertex Vertex_x24init_0(bool rough_0, uint lobe_1, float pdf_3, float cos_0, bool inside_0)
{
    Vertex _S1228;
    (&_S1228)->rough = rough_0;
    (&_S1228)->lobe = lobe_1;
    (&_S1228)->pdf = pdf_3;
    (&_S1228)->cos = cos_0;
    (&_S1228)->inside = inside_0;
    return _S1228;
}

__device__ uint noiseAddress(uint origin_6, uint bounce_0)
{
    uint2  _S1229 = make_uint2 (origin_6 & 2047U, (origin_6 >> 11U) & 2047U);
    uint _S1230 = 64U + bounce_0 * 17U;
    uint _S1231 = (fkBlueNoiseSize());
    uint2  _S1232 = noiseOffset(_S1230, _S1231);
    uint2  _S1233 = (_S1229 + _S1232) & make_uint2 (2047U);
    return ((_S1233.x) | ((_S1233.y) << 11U)) | ((origin_6 >> 22U) << 22U);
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
    float3  _S1234 = exp_0(- scatter_0 * make_float3 (distance_2));
    float3  _S1235 = make_float3 (3.0f) * exp_0(- extinction_0 * make_float3 (distance_2));
    float3  _S1236 = _S1235 / make_float3 (_S1234.x + _S1234.y + _S1234.z);
    float3  _S1237 = scatter_0 * _S1235 / make_float3 (dot_0(scatter_0, _S1234));
    float3  _S1238 = _slang_select(scatters_0, _S1237,_S1236);
    return _S1238;
}

static __device__ uint arrivalLobe_0(uint b_6, uint prev_lobe_0)
{
    bool _S1239 = b_6 > 0U;
    uint _S1240 = _slang_select(_S1239, prev_lobe_0,3U);
    return _S1240;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_1, uint depth_2, uint lobe_2, bool surface_4, float length_2, float width_1, FKHit * own_2, bool fiber_0)
{
    ShadowContext _S1241;
    (&_S1241)->extinction_behind = extinction_behind_0;
    (&_S1241)->extinction_front = extinction_front_0;
    (&_S1241)->fillings = fillings_0;
    (&_S1241)->side = side_1;
    (&_S1241)->depth = depth_2;
    (&_S1241)->lobe = lobe_2;
    (&_S1241)->surface = surface_4;
    (&_S1241)->length = length_2;
    (&_S1241)->width = width_1;
    (&_S1241)->own = *own_2;
    (&_S1241)->fiber = fiber_0;
    return _S1241;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1242 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1242)
    {
        return 0.07957746833562851f;
    }
    float _S1243 = g_0 * g_0;
    float _S1244 = 1.0f + _S1243 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1243) * 0.25f * 0.31830987334251404f / (_S1244 * (F32_sqrt((_S1244))));
}

__device__ float survivalProbability(float3  throughput_1, float density_2)
{
    return (F32_min(((F32_max(((F32_max((throughput_1.x), ((F32_max((throughput_1.y), (throughput_1.z)))))) / density_2), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_4)
{
    float2  _S1245 = drawPair(random_state_4, 11U);
    float _S1246 = 1.0f - 2.0f * _S1245.x;
    float _S1247 = (F32_sqrt(((F32_max((1.0f - _S1246 * _S1246), (0.0f))))));
    float _S1248 = 6.28318548202514648f * _S1245.y;
    return make_float3 (_S1247 * (F32_cos((_S1248))), _S1247 * (F32_sin((_S1248))), _S1246);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_11, uint random_state_5, float * pdf_4)
{
    bool _S1249 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1249)
    {
        *pdf_4 = 0.07957746833562851f;
        float3  _S1250 = isotropic_0(random_state_5);
        return _S1250;
    }
    float2  _S1251 = drawPair(random_state_5, 11U);
    float _S1252 = g_1 * g_1;
    float _S1253 = 2.0f * g_1;
    float _S1254 = (1.0f - _S1252) / (1.0f - g_1 + _S1253 * _S1251.x);
    float _S1255 = clamp_0((1.0f + _S1252 - _S1254 * _S1254) / _S1253, -1.0f, 1.0f);
    float _S1256 = (F32_sqrt(((F32_max((1.0f - _S1255 * _S1255), (0.0f))))));
    float _S1257 = 6.28318548202514648f * _S1251.y;
    float _S1258 = phaseHG_0(g_1, _S1255);
    *pdf_4 = _S1258;
    float3  _S1259 = tangentToWorld(make_float3 (_S1256 * (F32_cos((_S1257))), _S1255, _S1256 * (F32_sin((_S1257)))), dir_11);
    float3  _S1260 = ((((_S1259)) * make_float3(rnorm3df(((_S1259)).x, ((_S1259)).y, ((_S1259)).z))));
    return _S1260;
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_1, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_1, float velvet_0, float3  toon_2, float dispersion_0, float coat_3, float coat_roughness_0, float coat_ior_0, float3  coat_tint_0, float3  coat_normal_0)
{
    BSDFMaterial _S1261;
    (&_S1261)->albedo = albedo_1;
    (&_S1261)->emissive = emissive_1;
    (&_S1261)->roughness = roughness_0;
    (&_S1261)->metallic = metallic_0;
    (&_S1261)->transmission = transmission_0;
    (&_S1261)->ior = ior_1;
    (&_S1261)->absorption = absorption_0;
    (&_S1261)->specular_tint = specular_tint_0;
    (&_S1261)->specular_level = specular_level_0;
    (&_S1261)->translucent = translucent_0;
    (&_S1261)->sheen = sheen_2;
    (&_S1261)->sheen_roughness = sheen_roughness_0;
    (&_S1261)->anisotropy = anisotropy_0;
    (&_S1261)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1261)->tangent = tangent_1;
    (&_S1261)->velvet = velvet_0;
    (&_S1261)->toon = toon_2;
    (&_S1261)->dispersion = dispersion_0;
    (&_S1261)->coat = coat_3;
    (&_S1261)->coat_roughness = coat_roughness_0;
    (&_S1261)->coat_ior = coat_ior_0;
    (&_S1261)->coat_tint = coat_tint_0;
    (&_S1261)->coat_normal = coat_normal_0;
    return _S1261;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1262;
    (&_S1262)->scatter = scatter_1;
    (&_S1262)->extinction = extinction_1;
    (&_S1262)->g = g_2;
    return _S1262;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_4, float3  geometry_n_2, float geometry_offset_2, BSDFMaterial * material_15, bool skip_0, uint random_state_6, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0)
{
    FKSurface _S1263;
    (&_S1263)->smooth_n = smooth_n_4;
    (&_S1263)->geometry_n = geometry_n_2;
    (&_S1263)->geometry_offset = geometry_offset_2;
    (&_S1263)->material = *material_15;
    (&_S1263)->skip = skip_0;
    (&_S1263)->random_state = random_state_6;
    (&_S1263)->coverage = coverage_0;
    (&_S1263)->encloses = encloses_0;
    (&_S1263)->volume = *volume_0;
    (&_S1263)->fills = fills_0;
    (&_S1263)->hair = hair_0;
    return _S1263;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_5, float u_1)
{
    float _S1264 = surface_5->coverage;
    bool _S1265 = u_1 < _S1264;
    if(_S1265)
    {
        return *surface_5;
    }
    float3  _S1266 = make_float3 (0.0f);
    float3  _S1267 = make_float3 (1.0f);
    BSDFMaterial _S1268 = Material_x24init_0(_S1266, _S1266, 0.0f, 0.0f, 0.0f, 0.0f, _S1266, _S1267, 1.0f, _S1266, _S1266, 0.5f, 0.0f, 0.0f, _S1266, 0.0f, _S1266, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1267, _S1266);
    BSDFMaterial material_16 = _S1268;
    (&material_16)->albedo = _S1267;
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
    bool _S1269 = transmission_1 > 0.0f;
    bool _S1270;
    if(_S1269)
    {
        _S1270 = true;
    }
    else
    {
        _S1270 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1271 = _slang_select(_S1270, 1.0f,-1.0f);
    return _S1271;
}

static __device__ bool arrivesBehind_0(float3  dir_12, float3  n_10)
{
    return (dot_0(dir_12, n_10)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_6, float3  dir_13)
{
    float3  _S1272 = surface_6->geometry_n;
    float _S1273 = facingSign((&surface_6->material)->transmission, surface_6->geometry_n, dir_13);
    FKSurface faced_0 = *surface_6;
    float3  _S1274 = surface_6->smooth_n * make_float3 (_S1273);
    (&faced_0)->smooth_n = _S1274;
    float3  _S1275 = _S1272 * make_float3 (_S1273);
    (&faced_0)->geometry_n = _S1275;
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
    float3  _S1276 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_3) * log_0(_S1276));
}

__device__ bool dispersive(BSDFMaterial material_17)
{
    bool _S1277 = (material_17.dispersion) > 0.0f;
    bool _S1278;
    if(_S1277)
    {
        _S1278 = (material_17.ior) != 1.0f;
    }
    else
    {
        _S1278 = false;
    }
    return _S1278;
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
        uint _S1279 = (low_1 + high_1 + 1U) / 2U;
        bool _S1280 = (WAVELENGTH_CDF_0[_S1279]) <= u_2;
        if(_S1280)
        {
            low_1 = _S1279;
        }
        else
        {
            uint _S1281 = _S1279 - 1U;
            high_1 = _S1281;
        }
    }
    uint _S1282 = low_1;
    float _S1283 = WAVELENGTH_CDF_0[low_1 + 1U] - WAVELENGTH_CDF_0[low_1];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_1) + (u_2 - WAVELENGTH_CDF_0[_S1282]) / _S1283), _S1283 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_6)
{
    float _S1284 = clamp_0((wavelength_6 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1285 = (U32_min((uint(_S1284)), (79U)));
    uint _S1286 = 3U * _S1285;
    float3  _S1287 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1286], WAVELENGTH_WEIGHTS_0[_S1286 + 1U], WAVELENGTH_WEIGHTS_0[_S1286 + 2U]);
    float3  _S1288 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1286 + 3U], WAVELENGTH_WEIGHTS_0[_S1286 + 4U], WAVELENGTH_WEIGHTS_0[_S1286 + 5U]);
    return _S1287 + (_S1288 - _S1287) * make_float3 (_S1284 - float(_S1285));
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_18)
{
    float _S1289 = rgb_to_greyscale(material_18->translucent);
    return _S1289 > 0.0f;
}

__device__ float dispersedIor(float ior_2, float dispersion_1, float wavelength_7)
{
    bool _S1290 = !(dispersion_1 > 0.0f);
    if(_S1290)
    {
        return ior_2;
    }
    float _S1291 = (ior_2 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    return ior_2 + _S1291 * (1.0f / (wavelength_7 * wavelength_7) - 2.89662933349609375f);
}

__device__ float2  vertexEta(BSDFMaterial material_19, float n_dot_v_0)
{
    bool _S1292 = n_dot_v_0 < 0.0f;
    float _S1293 = _slang_select(_S1292, material_19.ior,1.0f);
    float _S1294 = _slang_select(_S1292, 1.0f,material_19.ior);
    return make_float2 (_S1293, _S1294);
}

__device__ float2  wavelengthEta(BSDFMaterial material_20, float n_dot_v_1, float wavelength_8)
{
    BSDFMaterial refractive_0 = material_20;
    bool _S1295 = wavelength_8 > 0.0f;
    if(_S1295)
    {
        float _S1296 = dispersedIor(material_20.ior, material_20.dispersion, wavelength_8);
        (&refractive_0)->ior = _S1296;
    }
    float2  _S1297 = vertexEta(refractive_0, n_dot_v_1);
    return _S1297;
}

static __device__ Facets Facets_x24init_0(float3  h_4, float3  coat_h_3)
{
    Facets _S1298;
    (&_S1298)->h = h_4;
    (&_S1298)->coat_h = coat_h_3;
    return _S1298;
}

static __device__ float unshared_0(float x_24)
{
    return x_24;
}

__device__ float3  sampleGGXVNDF(float3  Ve_0, float alpha_5, float U1_0, float U2_0)
{
    float3  _S1299 = make_float3 (alpha_5 * Ve_0.x, alpha_5 * Ve_0.y, Ve_0.z);
    float3  _S1300 = ((((_S1299)) * make_float3(rnorm3df(((_S1299)).x, ((_S1299)).y, ((_S1299)).z))));
    float _S1301 = _S1300.x;
    float _S1302 = _S1300.y;
    float _S1303 = _S1301 * _S1301 + _S1302 * _S1302;
    float3  _S1304 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S1305 = make_float3 (- _S1302, _S1301, 0.0f);
    float _S1306 = (rsqrtf((_S1303)));
    float3  _S1307 = _S1305 * make_float3 (_S1306);
    bool _S1308 = _S1303 > 0.0f;
    float3  _S1309 = _slang_select(_S1308, _S1307,_S1304);
    float3  _S1310 = cross_0(_S1300, _S1309);
    float _S1311 = (F32_sqrt((U1_0)));
    float _S1312 = 6.28318548202514648f * U2_0;
    float _S1313 = _S1311 * (F32_cos((_S1312)));
    float t2_0 = _S1311 * (F32_sin((_S1312)));
    float _S1314 = 0.5f * (1.0f + _S1300.z);
    float t2_1 = (1.0f - _S1314) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S1313 * _S1313)))))) + _S1314 * t2_0;
    float3  _S1315 = make_float3 (_S1313) * _S1309 + make_float3 (t2_1) * _S1310;
    float _S1316 = unshared_0(_S1313);
    float _S1317 = unshared_0(_S1313);
    float3  _S1318 = _S1315 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S1316 * _S1317 - t2_1 * t2_1))))))) * _S1300;
    float3  _S1319 = make_float3 (alpha_5 * _S1318.x, alpha_5 * _S1318.y, (F32_max((0.0f), (_S1318.z))));
    float3  _S1320 = ((((_S1319)) * make_float3(rnorm3df(((_S1319)).x, ((_S1319)).y, ((_S1319)).z))));
    return _S1320;
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_8, float3  n_i_10, float alpha_6, AnisotropicFrame frame_4, uint * random_state_7, uint first_2)
{
    float2  _S1321 = drawPair(*random_state_7, first_2);
    bool _S1322 = !((frame_4.alphas.x) > 0.0f);
    float3  tangent_2;
    float2  alphas_3;
    if(_S1322)
    {
        float3  a_9 = make_float3 (0.0f, 1.0f, 0.0f);
        bool _S1323 = (F32_abs((dot_0(n_i_10, a_9)))) > 0.9999847412109375f;
        if(_S1323)
        {
            float3  _S1324 = make_float3 (1.0f, 0.0f, 0.0f);
            tangent_2 = _S1324;
        }
        else
        {
            tangent_2 = a_9;
        }
        float3  _S1325 = cross_0(n_i_10, tangent_2);
        float3  _S1326 = ((((_S1325)) * make_float3(rnorm3df(((_S1325)).x, ((_S1325)).y, ((_S1325)).z))));
        float2  _S1327 = make_float2 (alpha_6);
        tangent_2 = _S1326;
        alphas_3 = _S1327;
    }
    else
    {
        tangent_2 = frame_4.tangent;
        alphas_3 = frame_4.alphas;
    }
    float3  _S1328 = anisotropicLocal(v_8, tangent_2, n_i_10);
    float _S1329 = alphas_3.x;
    float _S1330 = alphas_3.y;
    float3  _S1331 = sampleGGXVNDF(make_float3 (_S1329 * _S1328.x, _S1330 * _S1328.y, _S1328.z), 1.0f, _S1321.x, _S1321.y);
    float3  _S1332 = make_float3 (_S1329 * _S1331.x, _S1330 * _S1331.y, _S1331.z);
    float3  _S1333 = ((((_S1332)) * make_float3(rnorm3df(((_S1332)).x, ((_S1332)).y, ((_S1332)).z))));
    return make_float3 (_S1333.x) * tangent_2 + make_float3 (_S1333.y) * cross_0(n_i_10, tangent_2) + make_float3 (_S1333.z) * n_i_10;
}

__device__ __forceinline__ float3  coatHalf(float3  v_9, CoatFrame coat_frame_4, uint random_state_8)
{
    bool _S1334 = !((dot_0(coat_frame_4.normal, v_9)) > 0.0f);
    if(_S1334)
    {
        return make_float3 (0.0f);
    }
    uint state_2 = random_state_8;
    float3  _S1335 = sampleHalfVector(v_9, coat_frame_4.normal, coat_frame_4.alpha, AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f)), &state_2, 1U);
    return _S1335;
}

__device__ __forceinline__ Facets drawFacets(float3  in_dir_6, float3  n_11, BSDFMaterial material_21, uint random_state_9)
{
    float3  _S1336 = negate_0(in_dir_6);
    float _S1337 = sign_0(dot_0(n_11, _S1336));
    float3  _S1338 = n_11 * make_float3 (_S1337);
    uint state_3 = random_state_9;
    float _S1339 = material_21.roughness;
    float _S1340 = _S1339 * _S1339;
    AnisotropicFrame _S1341 = anisotropicFrame(material_21, _S1338);
    float3  _S1342 = sampleHalfVector(_S1336, _S1338, _S1340, _S1341, &state_3, 0U);
    CoatFrame _S1343 = coatFrame(material_21, _S1338);
    float3  _S1344 = coatHalf(_S1336, _S1343, random_state_9);
    return Facets_x24init_0(_S1342, _S1344);
}

__device__ bool neeDecision(BSDFMaterial material_22, float n_dot_v_2, float eta_i_5, float eta_o_4)
{
    float _S1345 = fresnel((F32_abs((n_dot_v_2))), eta_i_5, eta_o_4);
    float3  _S1346 = mix_0(make_float3 (_S1345), material_22.albedo, material_22.metallic);
    float _S1347 = rgb_to_greyscale(_S1346);
    float _S1348 = (F32_max(((1.0f - _S1347) * (1.0f - material_22.metallic) * (1.0f - material_22.transmission)), (0.0f)));
    bool _S1349 = _S1348 > 0.03999999910593033f;
    bool _S1350;
    if(_S1349)
    {
        _S1350 = true;
    }
    else
    {
        _S1350 = (material_22.roughness) > 0.10000000149011612f;
    }
    return _S1350;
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
    MediumSides _S1351;
    (&_S1351)->behind = *behind_1;
    (&_S1351)->front = *front_0;
    (&_S1351)->fillings = fillings_1;
    (&_S1351)->face = face_1;
    return _S1351;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_7, FKMedium * medium_0, uint filling_0, float3  dir_14, FKMedium * outside_0)
{
    float3  _S1352 = surface_7->geometry_n;
    MediumSides _S1353 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_7->geometry_n);
    MediumSides sides_0 = _S1353;
    bool _S1354 = surface_7->encloses;
    if(_S1354)
    {
        (&sides_0)->behind = surface_7->volume;
        *&((&(&sides_0)->fillings)->x) = surface_7->fills;
        bool _S1355 = (dot_0(dir_14, _S1352)) > 0.0f;
        if(_S1355)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_8, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_15, uint depth_3, uint lobe_3, float length_3, float width_2, FKHit * own_3, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1356 = surface_8->geometry_n;
    ShadowContext _S1357 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_8->geometry_n, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
    bool _S1358 = surface_8->encloses;
    ShadowContext context_4;
    if(_S1358)
    {
        FKSurface faced_1 = *surface_8;
        float3  _S1359 = - _S1356;
        float3  _S1360 = _slang_select(turned_0, _S1359,_S1356);
        (&faced_1)->geometry_n = _S1360;
        FKMedium _S1361 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1362 = faced_1;
        FKMedium _S1363 = _S1361;
        MediumSides _S1364 = mediumSides_0(&_S1362, &_S1363, filling_1, dir_15, outside_1);
        ShadowContext _S1365 = ShadowContext_x24init_0(_S1364.behind.extinction, _S1364.front.extinction, _S1364.fillings, _S1356, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
        if(turned_0)
        {
            uint2  _S1366 = _S1364.fillings;
            ShadowContext _S1367 = ShadowContext_x24init_0(_S1364.front.extinction, _S1364.behind.extinction, uint2 {_S1366.y, _S1366.x}, _S1356, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
            context_4 = _S1367;
        }
        else
        {
            context_4 = _S1365;
        }
    }
    else
    {
        context_4 = _S1357;
    }
    return context_4;
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_7, TreeSample * light_2, float3  smooth_n_5, float3  geometry_n_3, BSDFMaterial * material_23, float eta_i_6, float eta_o_5, bool competing_1, Facets * facets_3)
{
    float3  _S1368 = light_2->dir;
    bool _S1369 = (dot_0(geometry_n_3, - in_dir_7) * dot_0(geometry_n_3, light_2->dir)) <= 0.0f;
    FixedArray<float3 , 6>  throughputs_1;
    FixedArray<float, 6>  pdfs_4;
    BSDF(in_dir_7, _S1368, smooth_n_5, *material_23, eta_i_6, eta_o_5, _S1369, *facets_3, &throughputs_1, &pdfs_4);
    bool _S1370;
    if(competing_1)
    {
        _S1370 = (light_2->density) != 0.0f;
    }
    else
    {
        _S1370 = false;
    }
    float3  _S1371 = make_float3 (0.0f);
    uint i_24 = 0U;
    float3  f_7 = _S1371;
    for(;;)
    {
        if(i_24 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1372 = (pdfs_4[i_24]) > 0.0f;
        if(_S1372)
        {
            float3  f_8;
            if(_S1370)
            {
                float _S1373 = light_2->density;
                float _S1374 = pdfs_4[i_24] / light_2->density;
                float3  f_9 = f_7 + throughputs_1[i_24] * make_float3 (pdfs_4[i_24]) / make_float3 (_S1373 * (1.0f + _S1374 * _S1374));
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
    float3  _S1375 = f_7 * light_2->radiance;
    float3  _S1376 = _S1375 * make_float3 (light_2->density);
    float3  _S1377 = _slang_select(_S1370, _S1376,_S1375);
    return _S1377;
}

__device__ float3  skyBSDF(float3  in_dir_8, float3  dir_16, FKSurface surface_9, BSDFMaterial material_24, float2  eta_3, bool is_inside_4, Facets facets_4, float pdf_5)
{
    FKSurface _S1378 = surface_9;
    BSDFMaterial _S1379 = material_24;
    Facets _S1380 = facets_4;
    FixedArray<float3 , 6>  terms_3;
    FixedArray<float, 6>  pdfs_5;
    float3  _S1381 = skyLobes_0(in_dir_8, dir_16, &_S1378, &_S1379, eta_3, is_inside_4, &_S1380, pdf_5, &terms_3, &pdfs_5);
    return _S1381;
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_2, uint random_state_10, bool refracted_6, uint lobe_4, float pdf_6)
{
    SampleBSDF _S1382;
    (&_S1382)->unit_direction = unit_direction_1;
    (&_S1382)->throughput = throughput_2;
    (&_S1382)->random_state = random_state_10;
    (&_S1382)->refracted = refracted_6;
    (&_S1382)->lobe = lobe_4;
    (&_S1382)->pdf = pdf_6;
    return _S1382;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_10, float3  n_i_11, float n_i_dot_v_3, BSDFMaterial material_25, Weights w_14, uint random_state_11)
{
    float2  _S1383 = drawPair(random_state_11, 3U);
    float _S1384 = _S1383.x;
    float _S1385 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1384 * _S1384))))));
    float _S1386 = 6.28318548202514648f * _S1383.y;
    float3  _S1387 = tangentToWorld(make_float3 (_S1385 * (F32_cos((_S1386))), _S1384, _S1385 * (F32_sin((_S1386)))), n_i_11);
    float3  _S1388 = _S1387 + v_10;
    float3  _S1389 = ((((_S1388)) * make_float3(rnorm3df(((_S1388)).x, ((_S1388)).y, ((_S1388)).z))));
    float3  _S1390 = sheenVelvetBSDF(_S1387, v_10, _S1389, n_i_11, material_25, w_14);
    float _S1391 = sheenVelvetPDF(_S1384, n_i_dot_v_3, w_14);
    return SampleBSDF_x24init_0(_S1387, _S1390, random_state_11, false, 4U, _S1391);
}

__device__ __forceinline__ SampleBSDF coatSample(float3  in_dir_9, float3  v_11, float3  coat_h_4, CoatFrame coat_frame_5, Weights w_15, uint random_state_12)
{
    float3  _S1392 = reflect_0(in_dir_9, coat_h_4);
    float3  _S1393 = ((((_S1392)) * make_float3(rnorm3df(((_S1392)).x, ((_S1392)).y, ((_S1392)).z))));
    float3  _S1394 = coatBSDF(w_15);
    float _S1395 = coatPDF(v_11, coat_h_4, coat_frame_5, w_15);
    return SampleBSDF_x24init_0(_S1393, _S1394, random_state_12, false, 5U, _S1395);
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1396 = (F32_sqrt((random_1_0)));
    float _S1397 = 6.28318548202514648f * random_2_0;
    float _S1398 = _S1396 * (F32_cos((_S1397)));
    float _S1399 = _S1396 * (F32_sin((_S1397)));
    float _S1400 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1398 * _S1398 - _S1399 * _S1399))))));
    return make_float3 (_S1398, _S1400, _S1399);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_3, float3  n_i_12, float n_i_dot_v_4, BSDFMaterial material_26, Weights w_16, uint random_state_13)
{
    float2  _S1401 = drawPair(random_state_13, 3U);
    float3  _S1402 = sampleCosWeightedHemisphere(_S1401.x, _S1401.y);
    bool _S1403 = u_3 < (w_16.p_diffuse * w_16.translucent_share);
    float _S1404 = _S1402.y;
    float _S1405 = - _S1404;
    float _S1406 = _slang_select(_S1403, _S1405,_S1404);
    float3  _S1407 = tangentToWorld(make_float3 (_S1402.x, _S1406, _S1402.z), n_i_12);
    float3  _S1408 = diffuseBSDF(_S1407, n_i_12, material_26, w_16);
    float _S1409 = diffusePDF(_S1406, n_i_dot_v_4, material_26, w_16);
    return SampleBSDF_x24init_0(_S1407, _S1408, random_state_13, _S1403, 0U, _S1409);
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_13, ToonProfile profile_3, Weights w_17, uint random_state_14)
{
    float2  _S1410 = drawPair(random_state_14, 3U);
    float _S1411 = _S1410.x * profile_3.norm / 6.28318548202514648f;
    float core_0;
    if(profile_3.glossy)
    {
        float _S1412 = (F32_acos((clamp_0(1.0f - _S1411, -1.0f, 1.0f))));
        core_0 = _S1412;
    }
    else
    {
        float _S1413 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1411)))), (1.0f))))));
        core_0 = _S1413;
    }
    float _S1414 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1415 = core_0 < (profile_3.a);
    float _S1416 = _slang_select(_S1415, core_0,_S1414);
    float t_11 = _S1416;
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
        float _S1417 = toonP(t_11, profile_3.a, profile_3.s);
        float _S1418 = _S1417 * (F32_sin((t_11)));
        float _S1419 = (F32_cos((t_11)));
        float _S1420 = _slang_select(profile_3.glossy, 1.0f,_S1419);
        float _S1421 = _S1418 * _S1420;
        float _S1422 = toonIntegral(t_11, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1423 = (_S1422 - _S1411) / _S1421;
        bool _S1424 = _S1421 > 0.0f;
        float _S1425 = _slang_select(_S1424, _S1423,0.0f);
        float _S1426 = clamp_0(t_11 - _S1425, 0.0f, profile_3.b);
        int k_3 = k_2 + int(1);
        t_11 = _S1426;
        k_2 = k_3;
    }
    float _S1427 = 6.28318548202514648f * _S1410.y;
    float _S1428 = (F32_sin((t_11)));
    float3  _S1429 = tangentToWorld(make_float3 (_S1428 * (F32_cos((_S1427))), (F32_cos((t_11))), _S1428 * (F32_sin((_S1427)))), profile_3.axis);
    float3  _S1430 = toonBSDF(_S1429, n_i_13, profile_3, w_17);
    bool _S1431 = (dot_0(n_i_13, _S1429)) < 0.0f;
    float _S1432 = toonPDF(_S1429, n_i_13, profile_3, w_17);
    return SampleBSDF_x24init_0(_S1429, _S1430, random_state_14, _S1431, 6U, _S1432);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_2, float3  n_i_14, float alpha_7, AnisotropicFrame frame_5, BSDFMaterial material_27, Weights w_18, float pdf_h_2, float eta_i_7, float eta_o_6, uint random_state_15)
{
    float _S1433 = maskingG1(w_18.refracted, n_i_14, -1.0f, alpha_7, frame_5);
    float3  _S1434 = refractBSDF(_S1433, material_27, w_18);
    float _S1435 = refractPDF(dot_0(w_18.refracted, ggx_n_2), pdf_h_2, w_18, eta_i_7, eta_o_6);
    return SampleBSDF_x24init_0(w_18.refracted, _S1434, random_state_15, true, 1U, _S1435);
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_10, float3  ggx_n_3, float3  n_i_15, float alpha_8, AnisotropicFrame frame_6, Weights w_19, float pdf_h_3, uint random_state_16)
{
    float3  _S1436 = reflect_0(in_dir_10, ggx_n_3);
    float3  _S1437 = ((((_S1436)) * make_float3(rnorm3df(((_S1436)).x, ((_S1436)).y, ((_S1436)).z))));
    float _S1438 = maskingG1(_S1437, n_i_15, 1.0f, alpha_8, frame_6);
    float3  _S1439 = reflectBSDF(_S1438, w_19);
    float _S1440 = reflectPDF(pdf_h_3, w_19);
    return SampleBSDF_x24init_0(_S1437, _S1439, random_state_16, false, 2U, _S1440);
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_11, float3  n_12, BSDFMaterial material_28, float eta_i_8, float eta_o_7, Facets facets_5, uint random_init_0, float2  screen_space_0)
{
    float3  _S1441 = negate_0(in_dir_11);
    float _S1442 = dot_0(n_12, _S1441);
    float _S1443 = sign_0(_S1442);
    float3  n_i_16 = n_12 * make_float3 (_S1443);
    float _S1444 = (F32_abs((_S1442)));
    float _S1445 = material_28.roughness;
    float _S1446 = _S1445 * _S1445;
    AnisotropicFrame _S1447 = anisotropicFrame(material_28, n_i_16);
    SheenProfile _S1448 = sheenProfile(_S1441, n_i_16, material_28);
    CoatFrame _S1449 = coatFrame(material_28, n_i_16);
    float3  _S1450 = coatSeries(_S1449, material_28);
    Weights _S1451 = lobeWeights(in_dir_11, _S1441, n_i_16, facets_5.h, facets_5.coat_h, facets_5.h, facets_5.coat_h, _S1447, _S1448, _S1449, _S1450, material_28, eta_i_8, eta_o_7);
    Random _S1452 = draw(random_init_0, 2U);
    bool _S1453 = (_S1452.value) < (_S1451.p_sheen_velvet);
    if(_S1453)
    {
        SampleBSDF _S1454 = sheenVelvetSample(_S1441, n_i_16, _S1444, material_28, _S1451, _S1452.state);
        return _S1454;
    }
    float _S1455 = _S1452.value - _S1451.p_sheen_velvet;
    bool _S1456 = _S1455 < (_S1451.p_coat);
    if(_S1456)
    {
        SampleBSDF _S1457 = coatSample(in_dir_11, _S1441, facets_5.coat_h, _S1449, _S1451, _S1452.state);
        return _S1457;
    }
    float _S1458 = _S1455 - _S1451.p_coat;
    bool _S1459 = _S1458 < (_S1451.p_diffuse);
    if(_S1459)
    {
        SampleBSDF _S1460 = diffuseSample(_S1458, n_i_16, _S1444, material_28, _S1451, _S1452.state);
        return _S1460;
    }
    bool _S1461 = _S1458 < (_S1451.p_diffuse + _S1451.p_toon);
    if(_S1461)
    {
        ToonProfile _S1462 = toonProfile(_S1441, n_i_16, material_28);
        SampleBSDF _S1463 = toonSample(n_i_16, _S1462, _S1451, _S1452.state);
        return _S1463;
    }
    float _S1464 = vndfPDF(_S1441, facets_5.h, n_i_16, _S1444, _S1446, _S1447, _S1451.v_dot_h);
    bool _S1465 = (_S1458 - _S1451.p_toon) < (_S1451.p_diffuse + _S1451.p_refract);
    if(_S1465)
    {
        SampleBSDF _S1466 = refractSample(facets_5.h, n_i_16, _S1446, _S1447, material_28, _S1451, _S1464, eta_i_8, eta_o_7, _S1452.state);
        return _S1466;
    }
    SampleBSDF _S1467 = reflectSample(in_dir_11, facets_5.h, n_i_16, _S1446, _S1447, _S1451, _S1464, _S1452.state);
    return _S1467;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_12, float3  out_dir_2, float3  n_13, float eta_i_9, float eta_o_8)
{
    float3  _S1468 = negate_0(in_dir_12);
    float3  _S1469 = negate_0(make_float3 (eta_i_9) * _S1468 + make_float3 (eta_o_8) * out_dir_2);
    float3  _S1470 = ((((_S1469)) * make_float3(rnorm3df(((_S1469)).x, ((_S1469)).y, ((_S1469)).z))));
    float _S1471 = sign_0(dot_0(n_13, _S1468));
    float _S1472 = sign_0(dot_0(_S1469, n_13 * make_float3 (_S1471)));
    return _S1470 * make_float3 (_S1472);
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
    bool _S1473;
    bool _S1474;
    bool _S1475;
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
    int _S1476;
    Shift ended_0;
    float density_4;
    float spread_2;
    float width_4;
    float sky_pdf_2;
    uint b_8;
    float spread_3;
    float width_5;
    float3  _S1477 = make_float3 (0.0f);
    Shift _S1478 = Shift_x24init_0(_S1477, 0.0f);
    uint _S1479 = r_8->path;
    uint _S1480 = extractBits_0(r_8->path, 0U, 5U);
    uint _S1481 = extractBits_0(_S1479, 5U, 5U);
    uint _S1482 = extractBits_0(_S1479, 10U, 2U);
    uint _S1483 = extractBits_0(_S1479, 12U, 3U);
    bool passes_0;
    if(replay_2)
    {
        bool _S1484 = _S1483 == 4U;
        uint _S1485 = _slang_select(_S1484, 1U,0U);
        uint _S1486 = _S1480 + _S1485;
        uint _S1487 = (fcptMaxBounces());
        bool _S1488 = _S1483 == 1U;
        if(_S1488)
        {
            passes_0 = true;
        }
        else
        {
            passes_0 = _S1483 == 2U;
        }
        uint _S1489 = _slang_select(passes_0, 1U,0U);
        passes_0 = _S1486 > (_S1487 + _S1489);
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        return _S1478;
    }
    uint _S1490 = _S1481 - 1U;
    bool _S1491 = _S1483 == 3U;
    uint _S1492 = _slang_select(_S1491, 1U,0U);
    uint _S1493 = _S1480 + _S1492;
    bool _S1494 = _S1482 == 0U;
    uint _S1495 = _slang_select(_S1494, _S1493,_S1490);
    FKHit _S1496 = (fcptReservoirHit((*r_8)));
    float3  _S1497 = dom_8->x0;
    float3  _S1498 = dom_8->x1 - dom_8->x0;
    float3  _S1499 = ((((_S1498)) * make_float3(rnorm3df(((_S1498)).x, ((_S1498)).y, ((_S1498)).z))));
    FKRay _S1500 = Ray_x24init_0(dom_8->x1, _S1499);
    FKRay ray_3 = _S1500;
    FKHit hit_4 = dom_8->hit;
    float3  scatter_in_0 = _S1477;
    float3  throughput_4 = make_float3 (1.0f);
    float3  weight_2 = throughput_4;
    float3  glowed_0 = _S1477;
    float3  extinction_in_0 = _S1477;
    float g_in_0 = 0.0f;
    uint filling_2 = 4294967295U;
    float _S1501 = dom_8->spread;
    float _S1502 = dom_8->width;
    float _S1503 = length_0(_S1498);
    NEEVertex _S1504 = NEEVertex_x24init_0(true, 0.0f, _S1477, _S1477, _S1477);
    NEEVertex nee_vertex_1 = _S1504;
    Vertex _S1505 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    Vertex prev_1 = _S1505;
    Reservoir _S1506 = (Reservoir{});
    Reservoir chain_1 = _S1506;
    uint _S1507 = r_8->seed;
    (&chain_1)->seed = r_8->seed;
    uint _S1508 = extractBits_0(_S1479, 24U, 8U);
    uint _S1509 = insertBits_0(0U, _S1508, 24U, 8U);
    (&chain_1)->path = _S1509;
    (&ray_3)->origin = _S1497;
    (&hit_4)->distance = _S1503;
    FKMedium _S1510 = (fcptCameraMedium(((&ray_3)->unit_direction), ((&hit_4)->distance), (&filling_2)));
    uint _S1511 = filling_2;
    bool _S1512 = (fcptVaryingUsed());
    uint _S1513 = _slang_select(_S1512, _S1511,4294967295U);
    filling_2 = _S1513;
    scatter_in_0 = _S1510.scatter;
    extinction_in_0 = _S1510.extinction;
    g_in_0 = _S1510.g;
    Reservoir _S1514 = chain_1;
    uint _S1515 = filling_2;
    for(;;)
    {
        bool _S1516 = (fcptVaryingUsed());
        if(_S1516)
        {
            passes_0 = _S1515 != 4294967295U;
        }
        else
        {
            passes_0 = false;
        }
        if(passes_0)
        {
            float _S1517 = (fcptMajorant((_S1515)));
            turned_1 = _S1517 > 0.0f;
        }
        else
        {
            turned_1 = any_1(scatter_in_0 > make_float3 (0.0f));
        }
        if(replay_2)
        {
            is_inside_5 = 4294967295U == _S1495;
        }
        else
        {
            is_inside_5 = false;
        }
        if(is_inside_5)
        {
            is_inside_5 = _S1482 == 1U;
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
            ended_0 = _S1478;
            sky_pdf_1 = 0.0f;
            spread_1 = _S1501;
            width_3 = _S1502;
            density_3 = 1.0f;
            throughput_3 = throughput_4;
            b_7 = 4294967295U;
            passes_0 = true;
            break;
        }
        bool _S1518 = (&prev_1)->rough;
        if(_S1518)
        {
            is_inside_5 = !turned_1;
        }
        else
        {
            is_inside_5 = false;
        }
        (&prev_1)->rough = is_inside_5;
        uint _S1519 = stream(_S1507, 384U);
        uint tracking_0 = _S1519;
        weight_2 = throughput_4;
        glowed_0 = _S1477;
        b_7 = 4294967295U;
        spectral_weight_1 = throughput_4;
        density_3 = 1.0f;
        spread_1 = _S1501;
        width_3 = _S1502;
        sky_pdf_1 = 0.0f;
        for(;;)
        {
            if(((&hit_4)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S1476 = int(1);
                break;
            }
            float _S1520 = (&hit_4)->distance;
            if(passes_0)
            {
                float3  _S1521 = (&ray_3)->origin;
                float3  _S1522 = (&ray_3)->unit_direction;
                float _S1523 = (&hit_4)->distance;
                bool _S1524 = b_7 == 4294967295U;
                uint _S1525 = _slang_select(_S1524, 0U,b_7);
                uint _S1526 = (&prev_1)->lobe;
                uint _S1527 = _slang_select(_S1524, 3U,_S1526);
                float _S1528 = (fcptTrackMedium((_S1515), (_S1521), (_S1522), (_S1523), (&tracking_0), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1525), (_S1527), (_S1524)));
                wavelength_9 = _S1528;
            }
            else
            {
                if(turned_1)
                {
                    uint _S1529 = noiseAddress(_S1507, b_7);
                    Random _S1530 = draw(_S1529, 10U);
                    float _S1531 = 3.0f * _S1530.value;
                    uint _S1532 = (U32_min((uint(_S1531)), (2U)));
                    float _S1533 = - (F32_log((1.0f - (_S1531 - float(_S1532))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S1532);
                    wavelength_9 = _S1533;
                }
                else
                {
                    wavelength_9 = _S1520;
                }
            }
            bool _S1534 = !(wavelength_9 < ((&hit_4)->distance));
            if(_S1534)
            {
                _S1476 = int(1);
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
                uint _S1535 = b_7 + 1U;
                uint _S1536 = (fcptMaxBounces());
                viewed_0 = _S1535 <= _S1536;
            }
            else
            {
                viewed_0 = false;
            }
            if(viewed_0)
            {
                float3  _S1537 = pathColor(spectral_weight_1 * glowed_0, throughput_4, 0.0f);
                float3  _S1538 = _S1537 / make_float3 (density_3);
                float3  _S1539 = sel_8->glow + _S1538;
                sel_8->glow = _S1539;
            }
            else
            {
            }
            glowed_0 = _S1477;
            uint b_9 = b_7 + 1U;
            uint _S1540 = (fcptMaxBounces());
            bool _S1541 = b_9 > _S1540;
            if(_S1541)
            {
                _S1476 = int(0);
                ended_0 = _S1478;
                wavelength_9 = spread_1;
                threshold_0 = width_3;
                throughput_3 = spectral_weight_1;
                layer_1 = b_9;
                break;
            }
            float3  _S1542 = (&ray_3)->origin + make_float3 (wavelength_9) * (&ray_3)->unit_direction;
            (&ray_3)->origin = _S1542;
            bool _S1543 = !passes_0;
            if(_S1543)
            {
                float3  _S1544 = flightWeight_0(scatter_in_0, extinction_in_0, wavelength_9, true);
                float3  _S1545 = spectral_weight_1 * _S1544;
                throughput_3 = _S1545;
            }
            else
            {
                float3  _S1546 = spectral_weight_1 * weight_2;
                throughput_3 = _S1546;
            }
            uint _S1547 = stream(_S1507, b_9 + 320U);
            tracking_0 = _S1547;
            weight_2 = throughput_4;
            float width_6 = width_3 + spread_1 * wavelength_9;
            float _S1548 = spread_1 + 3.14159274101257324f;
            bool _S1549 = !replay_2;
            if(_S1549)
            {
                _S1473 = true;
            }
            else
            {
                bool _S1550 = b_9 == _S1495;
                if(_S1550)
                {
                    _S1473 = _S1543;
                }
                else
                {
                    _S1473 = false;
                }
            }
            if(_S1473)
            {
                float3  _S1551 = (&ray_3)->origin;
                float3  _S1552 = (&ray_3)->unit_direction;
                float3  _S1553 = (&ray_3)->unit_direction;
                uint _S1554 = noiseAddress(_S1507, b_9);
                float3  _S1555 = extinction_in_0;
                float3  _S1556 = extinction_in_0;
                uint2  _S1557 = make_uint2 (_S1515);
                float3  _S1558 = (&ray_3)->unit_direction;
                uint _S1559 = arrivalLobe_0(b_9, (&prev_1)->lobe);
                FKHit _S1560 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1561 = _S1560;
                ShadowContext _S1562 = ShadowContext_x24init_0(_S1555, _S1556, _S1557, _S1558, b_9, _S1559, false, wavelength_9, width_6, &_S1561, false);
                ShadowContext _S1563 = _S1562;
                TreeSample _S1564 = sampleLightTree_0(_S1551, _S1552, _S1553, 0.0f, true, _S1554, &_S1563);
                float _S1565 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S1564.dir));
                uint _S1566 = (fcptMaxBounces());
                bool _S1567 = b_9 < _S1566;
                if(_S1567)
                {
                    _S1474 = (_S1564.density) > 0.0f;
                }
                else
                {
                    _S1474 = false;
                }
                float _S1568 = _slang_select(_S1474, _S1565,0.0f);
                float3  _S1569 = throughput_3 * _S1564.radiance;
                float _S1570 = powerHeuristic(_S1564.density, _S1568);
                float3  _S1571 = pathColor(_S1569 * make_float3 (_S1565 * _S1570), throughput_4, 0.0f);
                chain_throughput_1 = _S1571;
            }
            else
            {
                chain_throughput_1 = _S1477;
            }
            if(replay_2)
            {
                _S1474 = b_9 == _S1495;
            }
            else
            {
                _S1474 = false;
            }
            if(_S1474)
            {
                bool _S1572 = _S1482 == 2U;
                if(_S1572)
                {
                    float _S1573 = resamplingTarget(chain_throughput_1);
                    passes_0 = _S1573 > 0.0f;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    Shift _S1574 = Shift_x24init_0(chain_throughput_1, 1.0f);
                    _S1476 = int(0);
                    ended_0 = _S1574;
                    wavelength_9 = _S1548;
                    threshold_0 = width_6;
                    layer_1 = b_9;
                    break;
                }
                _S1476 = int(0);
                ended_0 = _S1478;
                wavelength_9 = _S1548;
                threshold_0 = width_6;
                layer_1 = b_9;
                break;
            }
            if(replay_2)
            {
                uint _S1575 = (fcptMaxBounces());
                _S1475 = b_9 >= _S1575;
            }
            else
            {
                _S1475 = false;
            }
            if(_S1475)
            {
                _S1476 = int(0);
                ended_0 = _S1478;
                wavelength_9 = _S1548;
                threshold_0 = width_6;
                layer_1 = b_9;
                break;
            }
            if(_S1549)
            {
                Reservoir candidate_4 = _S1514;
                uint _S1576 = extractBits_0(_S1514.path, 24U, 8U);
                uint _S1577 = insertBits_0(0U, _S1576, 24U, 8U);
                uint _S1578 = extractBits_0(_S1514.path, 10U, 2U);
                bool _S1579 = _S1578 == 1U;
                if(_S1579)
                {
                    float3  _S1580 = safeDivide(chain_throughput_1, _S1477);
                    (&candidate_4)->radiance = _S1580;
                }
                else
                {
                    uint _S1581 = insertBits_0(_S1577, b_9 + 1U, 5U, 5U);
                    uint _S1582 = insertBits_0(_S1581, 2U, 10U, 2U);
                    (&candidate_4)->path = _S1582;
                }
                Reservoir _S1583 = withEnd(candidate_4, 0U, b_9, chain_throughput_1);
                offer(sel_8, _S1583, chain_throughput_1 * make_float3 (scale_4) / make_float3 (density_3));
                float _S1584 = survivalProbability(abs_0(throughput_3), density_3);
                uint _S1585 = (fcptMaxBounces());
                bool _S1586 = b_9 >= _S1585;
                if(_S1586)
                {
                    scatter_2 = true;
                }
                else
                {
                    bool _S1587 = _S1584 < 1.0f;
                    if(_S1587)
                    {
                        uint _S1588 = noiseAddress(_S1507, b_9);
                        Random _S1589 = draw(_S1588, 8U);
                        scatter_2 = _S1584 < (_S1589.value);
                    }
                    else
                    {
                        scatter_2 = false;
                    }
                }
                if(scatter_2)
                {
                    _S1476 = int(0);
                    ended_0 = _S1478;
                    wavelength_9 = _S1548;
                    threshold_0 = width_6;
                    layer_1 = b_9;
                    break;
                }
                float _S1590 = density_3 * _S1584;
                density_3 = _S1590;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S1591 = noiseAddress(_S1507, b_9);
            float3  _S1592 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S1591, &phase_pdf_0);
            (&ray_3)->unit_direction = _S1592;
            NEEVertex _S1593 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_3)->origin, _S1477, (&ray_3)->origin);
            nee_vertex_1 = _S1593;
            Vertex _S1594 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_1 = _S1594;
            float _S1595 = (&prev_1)->pdf;
            FKRay _S1596 = ray_3;
            FKHit _S1597 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S1598 = (fcptTraverseInstanceBVH((_S1596), (true), (4.294967296e+09f), (false), (_S1597), (false)));
            hit_4 = _S1598;
            b_7 = b_9;
            spectral_weight_1 = throughput_3;
            spread_1 = _S1548;
            width_3 = width_6;
            sky_pdf_1 = _S1595;
        }
        if(_S1476 != int(1))
        {
            spread_1 = wavelength_9;
            width_3 = threshold_0;
            b_7 = layer_1;
            passes_0 = true;
            break;
        }
        ended_0 = _S1478;
        throughput_3 = spectral_weight_1;
        passes_0 = false;
        break;
    }
    if(passes_0)
    {
        return ended_0;
    }
    bool _S1599 = b_7 == 4294967295U;
    bool _S1600 = ((&hit_4)->instance_index) == 4294967295U;
    if(_S1600)
    {
        Reservoir _S1601 = chain_1;
        FKRay _S1602 = ray_3;
        Vertex _S1603 = prev_1;
        NEEVertex _S1604 = nee_vertex_1;
        Shift _S1605 = escape_0(r_8, replay_2, _S1495, _S1482, _S1480, _S1483, scale_4, _S1509, &_S1601, _S1477, b_7, &_S1602, throughput_3, density_3, &_S1603, &_S1604, sky_pdf_1, throughput_4, 0.0f, sel_8);
        return _S1605;
    }
    FKHit _S1606 = hit_4;
    uint _S1607 = filling_2;
    float3  _S1608 = scatter_in_0;
    float3  _S1609 = extinction_in_0;
    float3  _S1610 = weight_2;
    float3  _S1611 = glowed_0;
    float3  _S1612 = (&ray_3)->origin + make_float3 (_S1606.distance) * (&ray_3)->unit_direction;
    (&ray_3)->origin = _S1612;
    bool _S1613 = (fcptVaryingUsed());
    if(_S1613)
    {
        passes_0 = _S1607 != 4294967295U;
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        bool _S1614 = !replay_2;
        if(_S1614)
        {
            float3  _S1615 = pathColor(throughput_3 * _S1611, throughput_4, 0.0f);
            float3  _S1616 = _S1615 / make_float3 (density_3);
            float3  _S1617 = sel_8->glow + _S1616;
            sel_8->glow = _S1617;
        }
        else
        {
        }
        float3  _S1618 = throughput_3 * _S1610;
        throughput_3 = _S1618;
    }
    else
    {
        bool _S1619 = any_1(_S1609 > _S1477);
        if(_S1619)
        {
            float3  _S1620 = flightWeight_0(_S1608, _S1609, _S1606.distance, false);
            float3  _S1621 = throughput_3 * _S1620;
            throughput_3 = _S1621;
        }
        else
        {
        }
    }
    float width_7 = width_3 + spread_1 * _S1606.distance;
    float2  _S1622 = dom_8->raster;
    uint _S1623 = b_7 + 1U;
    float2  raster_1 = _S1622;
    b_7 = _S1623;
    layer_1 = 0U;
    width_3 = width_7;
    passes_0 = false;
    wavelength_9 = 0.0f;
    threshold_0 = 0.0f;
    turned_1 = false;
    is_inside_5 = false;
    spectral_weight_1 = throughput_4;
    chain_throughput_1 = _S1477;
    float3  reconnection_0 = _S1477;
    viewed_0 = _S1599;
    for(;;)
    {
        float2  _S1624 = make_float2 (-1.0f);
        bool _S1625 = ((&hit_4)->is_point_light) == 1U;
        if(replay_2)
        {
            _S1473 = _S1482 == 1U;
        }
        else
        {
            _S1473 = false;
        }
        if(_S1473)
        {
            _S1474 = b_7 == _S1481;
        }
        else
        {
            _S1474 = false;
        }
        if(_S1474)
        {
            bool _S1626 = ((&hit_4)->instance_index) != (_S1496.instance_index);
            if(_S1626)
            {
                _S1475 = true;
            }
            else
            {
                _S1475 = ((&hit_4)->triangle_index) != (_S1496.triangle_index);
            }
        }
        else
        {
            _S1475 = false;
        }
        if(_S1475)
        {
            return _S1478;
        }
        FKMedium _S1627 = Medium_x24init_0(_S1477, _S1477, 0.0f);
        BSDFMaterial _S1628 = Material_x24init_0(_S1477, _S1477, 0.0f, 0.0f, 0.0f, 0.0f, _S1477, throughput_4, 1.0f, _S1477, _S1477, 0.5f, 0.0f, 0.0f, _S1477, 0.0f, _S1477, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, throughput_4, _S1477);
        FKMedium _S1629 = _S1627;
        FKSurface _S1630 = Surface_x24init_0(_S1477, _S1477, 0.0f, &_S1628, false, 0U, 1.0f, false, &_S1629, 4294967295U, _S1477);
        FKSurface surface_11 = _S1630;
        bool _S1631 = !_S1625;
        bool is_inside_6;
        float3  throughput_5;
        float3  front_n_0;
        float geometry_density_0;
        if(_S1631)
        {
            uint _S1632 = noiseAddress(_S1507, b_7);
            uint _S1633 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            FKSurface _S1634 = (fcptSurfaceAtPath((hit_4), ((&ray_3)->origin), (_S1632), (width_3), (layer_1), (b_7), (_S1633), ((&ray_3)->unit_direction), (raster_1)));
            surface_11 = _S1634;
            float3  _S1635 = (&(&surface_11)->material)->emissive;
            float3  _S1636 = _slang_select(passes_0, _S1477,_S1635);
            (&(&surface_11)->material)->emissive = _S1636;
            uint _S1637 = noiseAddress(_S1507, b_7);
            Random _S1638 = draw(_S1637, 9U);
            FKSurface _S1639 = surface_11;
            FKSurface _S1640 = uncovered_0(&_S1639, _S1638.value);
            surface_11 = _S1640;
            float3  _S1641 = (&surface_11)->smooth_n;
            float _S1642 = facingSign((&(&surface_11)->material)->transmission, (&surface_11)->geometry_n, (&ray_3)->unit_direction);
            bool _S1643 = _S1642 < 0.0f;
            bool _S1644 = ((&(&surface_11)->material)->transmission) > 0.0f;
            if(_S1644)
            {
                bool _S1645 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                scatter_2 = _S1645;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1646 = surface_11;
            FKSurface _S1647 = facingRay_0(&_S1646, (&ray_3)->unit_direction);
            surface_11 = _S1647;
            if(passes_0)
            {
                bool _S1648 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                is_inside_6 = _S1648;
            }
            else
            {
                is_inside_6 = scatter_2;
            }
            if(is_inside_6)
            {
                float _S1649 = (&hit_4)->distance;
                float3  _S1650 = (&(&surface_11)->material)->absorption;
                float _S1651 = upsample((&(&surface_11)->material)->absorption, wavelength_9);
                float3  _S1652 = make_float3 (_S1651);
                bool _S1653 = wavelength_9 > 0.0f;
                float3  _S1654 = _slang_select(_S1653, _S1652,_S1650);
                float3  _S1655 = beerLambert(_S1649, _S1654);
                float3  _S1656 = throughput_3 * _S1655;
                throughput_5 = _S1656;
            }
            else
            {
                throughput_5 = throughput_3;
            }
            bool _S1657 = !(&surface_11)->skip;
            float geometry_density_1 = (F32_abs((dot_0((&surface_11)->geometry_n, (&ray_3)->unit_direction)))) / ((&hit_4)->distance * (&hit_4)->distance);
            bool _S1658 = b_7 == _S1623;
            if(_S1658)
            {
                float _S1659 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1659;
            }
            else
            {
                geometry_density_0 = threshold_0;
            }
            float _S1660 = geometry_density_0;
            scatter_2 = _S1657;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S1660;
            front_n_0 = _S1641;
            turned_1 = _S1643;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            throughput_5 = throughput_3;
            front_n_0 = _S1477;
            is_inside_6 = is_inside_5;
        }
        bool _S1661;
        if(scatter_2)
        {
            _S1661 = (&prev_1)->rough;
        }
        else
        {
            _S1661 = false;
        }
        bool _S1662;
        if(_S1661)
        {
            _S1662 = ((&prev_1)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S1662 = false;
        }
        float _S1663 = dot_0((&surface_11)->smooth_n, - (&ray_3)->unit_direction);
        bool _S1664 = (fcptDispersionUsed());
        bool _S1665;
        if(_S1664)
        {
            _S1665 = wavelength_9 == 0.0f;
        }
        else
        {
            _S1665 = false;
        }
        bool _S1666;
        if(_S1665)
        {
            _S1666 = scatter_2;
        }
        else
        {
            _S1666 = false;
        }
        bool _S1667;
        if(_S1666)
        {
            bool _S1668 = dispersive((&surface_11)->material);
            _S1667 = _S1668;
        }
        else
        {
            _S1667 = false;
        }
        float3  throughput_6;
        if(_S1667)
        {
            uint _S1669 = stream(_S1507, 512U);
            Random _S1670 = pcg(_S1669);
            uint _S1671 = extractBits_0(_S1479, 25U, 7U);
            float _S1672 = (float(_S1671) + _S1670.value) / 128.0f;
            uint _S1673 = extractBits_0(_S1479, 24U, 1U);
            bool _S1674 = _S1673 == 1U;
            float _S1675 = _slang_select(_S1674, _S1672,_S1670.value);
            float2  _S1676 = sampleWavelength(_S1675);
            float wavelength_10 = _S1676.x;
            float3  _S1677 = wavelengthWeights(wavelength_10);
            float3  _S1678 = _S1677 / make_float3 (_S1676.y);
            float _S1679 = upsample(throughput_5, wavelength_10);
            float3  _S1680 = make_float3 (_S1679);
            float _S1681 = upsample(scatter_in_0, wavelength_10);
            float3  _S1682 = make_float3 (_S1681);
            scatter_in_0 = _S1682;
            float _S1683 = upsample(extinction_in_0, wavelength_10);
            float3  _S1684 = make_float3 (_S1683);
            extinction_in_0 = _S1684;
            wavelength_9 = wavelength_10;
            throughput_6 = _S1680;
            spectral_weight_1 = _S1678;
        }
        else
        {
            throughput_6 = throughput_5;
        }
        BSDFMaterial _S1685 = pathMaterial((&surface_11)->material, wavelength_9);
        bool _S1686 = (fcptHairUsed());
        bool _S1687;
        if(_S1686)
        {
            _S1687 = (dot_0((&surface_11)->hair, (&surface_11)->hair)) > 0.0f;
        }
        else
        {
            _S1687 = false;
        }
        bool _S1688;
        if(_S1687)
        {
            _S1688 = true;
        }
        else
        {
            BSDFMaterial _S1689 = _S1685;
            bool _S1690 = isTranslucent_0(&_S1689);
            _S1688 = _S1690;
        }
        bool _S1691;
        if(_S1688)
        {
            _S1691 = true;
        }
        else
        {
            bool _S1692 = (_S1685.transmission) > 0.0f;
            if(_S1692)
            {
                uint _S1693 = (fcptLayers((hit_4)));
                _S1691 = _S1693 == 1U;
            }
            else
            {
                _S1691 = false;
            }
        }
        float2  _S1694 = wavelengthEta(_S1685, _S1663, wavelength_9);
        Facets facets_6;
        if(_S1687)
        {
            facets_6 = Facets_x24init_0(_S1477, _S1477);
        }
        else
        {
            Facets _S1695 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, _S1685, (&surface_11)->random_state);
            facets_6 = _S1695;
        }
        bool _S1696;
        if(scatter_2)
        {
            uint _S1697 = (fcptMaxBounces());
            _S1696 = b_7 <= _S1697;
        }
        else
        {
            _S1696 = false;
        }
        bool _S1698;
        if(_S1696)
        {
            bool _S1699 = neeDecision(_S1685, _S1663, _S1694.x, _S1694.y);
            _S1698 = _S1699;
        }
        else
        {
            _S1698 = false;
        }
        bool _S1700;
        if(passes_0)
        {
            _S1700 = true;
        }
        else
        {
            _S1700 = layer_1 != 0U;
        }
        bool nee_0;
        if(_S1700)
        {
            nee_0 = false;
        }
        else
        {
            nee_0 = _S1698;
        }
        float3  _S1701 = emitted_0(_S1685.emissive, (&ray_3)->unit_direction, front_n_0);
        float3  emission_0;
        if(_S1625)
        {
            uint _S1702 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            float3  _S1703 = (fcptCalculatePointLightContrib(((&hit_4)->instance_index), ((&ray_3)->unit_direction), (b_7), (_S1702), ((&hit_4)->distance)));
            emission_0 = _S1703;
        }
        else
        {
            emission_0 = _S1701;
        }
        bool _S1704 = !replay_2;
        bool _S1705;
        if(_S1704)
        {
            _S1705 = true;
        }
        else
        {
            _S1705 = b_7 >= _S1495;
        }
        bool _S1706;
        if(_S1705)
        {
            float _S1707 = rgb_to_greyscale(emission_0);
            _S1706 = _S1707 > 0.0f;
        }
        else
        {
            _S1706 = false;
        }
        float3  emission_1;
        if(_S1706)
        {
            NEEVertex _S1708 = nee_vertex_1;
            FKHit _S1709 = hit_4;
            float _S1710 = emissionWeight_0(&_S1708, &_S1709, (&ray_3)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1710);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1711;
        if(replay_2)
        {
            _S1711 = _S1482 == 1U;
        }
        else
        {
            _S1711 = false;
        }
        bool _S1712;
        if(_S1711)
        {
            _S1712 = b_7 > _S1481;
        }
        else
        {
            _S1712 = false;
        }
        bool _S1713;
        if(_S1712)
        {
            _S1713 = b_7 == _S1480;
        }
        else
        {
            _S1713 = false;
        }
        bool _S1714;
        if(_S1713)
        {
            bool _S1715 = _S1483 == 1U;
            if(_S1715)
            {
                _S1714 = true;
            }
            else
            {
                _S1714 = _S1483 == 2U;
            }
        }
        else
        {
            _S1714 = false;
        }
        if(_S1714)
        {
            bool _S1716 = _S1625 != (_S1483 == 2U);
            if(_S1716)
            {
                return _S1478;
            }
            float3  _S1717 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_9);
            return Shift_x24init_0(_S1717 / make_float3 (r_8->jac), density_3 / r_8->jac);
        }
        uint _S1718 = extractBits_0((&chain_1)->path, 10U, 2U);
        bool _S1719 = _S1718 == 1U;
        Reservoir here_0 = chain_1;
        uint _S1720 = insertBits_0(_S1509, b_7, 5U, 5U);
        uint _S1721 = insertBits_0(_S1720, 1U, 10U, 2U);
        uint _S1722 = insertBits_0(_S1721, (&prev_1)->lobe, 15U, 3U);
        bool _S1723 = (&prev_1)->inside;
        uint _S1724 = _slang_select(_S1723, 1U,0U);
        uint _S1725 = insertBits_0(_S1722, _S1724, 22U, 1U);
        (&here_0)->path = _S1725;
        uint _S1726 = (&here_0)->path;
        bool _S1727 = wavelength_9 > 0.0f;
        uint _S1728 = _slang_select(_S1727, 1U,0U);
        uint _S1729 = insertBits_0(_S1726, _S1728, 23U, 1U);
        (&here_0)->path = _S1729;
        float _S1730 = (&prev_1)->pdf * geometry_density_0;
        (&here_0)->jac = _S1730;
        fcptWithReservoirHit((&here_0), (&hit_4));
        bool _S1731;
        if(replay_2)
        {
            _S1731 = _S1482 == 1U;
        }
        else
        {
            _S1731 = false;
        }
        bool _S1732;
        if(_S1731)
        {
            _S1732 = b_7 == _S1481;
        }
        else
        {
            _S1732 = false;
        }
        bool _S1733 = b_7 == _S1495;
        bool _S1734;
        if(_S1733)
        {
            bool _S1735 = !scatter_2;
            if(_S1735)
            {
                _S1734 = true;
            }
            else
            {
                bool _S1736 = _S1482 != 1U;
                if(_S1736)
                {
                    _S1734 = _S1482 != 3U;
                }
                else
                {
                    _S1734 = false;
                }
            }
        }
        else
        {
            _S1734 = false;
        }
        bool _S1737;
        if(_S1734)
        {
            _S1737 = _S1482 == 2U;
        }
        else
        {
            _S1737 = false;
        }
        bool _S1738;
        if(_S1737)
        {
            _S1738 = !_S1662;
        }
        else
        {
            _S1738 = false;
        }
        bool _S1739;
        if(_S1738)
        {
            _S1739 = _S1483 != 4U;
        }
        else
        {
            _S1739 = false;
        }
        bool _S1740 = _S1481 == _S1480;
        bool _S1741;
        if(_S1740)
        {
            _S1741 = _S1483 == 0U;
        }
        else
        {
            _S1741 = false;
        }
        bool _S1742;
        if(_S1741)
        {
            _S1742 = ((&hit_4)->instance_index) == (_S1496.instance_index);
        }
        else
        {
            _S1742 = false;
        }
        bool _S1743;
        if(_S1742)
        {
            _S1743 = ((&hit_4)->triangle_index) == (_S1496.triangle_index);
        }
        else
        {
            _S1743 = false;
        }
        bool _S1744;
        if(_S1743)
        {
            _S1744 = _S1662;
        }
        else
        {
            _S1744 = false;
        }
        bool _S1745 = _slang_select(_S1732, _S1744,_S1739);
        bool _S1746;
        if(nee_0)
        {
            _S1746 = _slang_select(replay_2, _S1745,scatter_2);
        }
        else
        {
            _S1746 = false;
        }
        TreeSample _S1747 = TreeSample_x24init_0(_S1477, _S1477, 0.0f, 0U);
        uint2  _S1748 = make_uint2 (0U);
        float2  _S1749 = make_float2 (0.0f);
        FKHit _S1750 = Hit_x24init_0(_S1749, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1751 = _S1750;
        ShadowContext _S1752 = ShadowContext_x24init_0(_S1477, _S1477, _S1748, _S1477, 0U, 0U, false, 0.0f, 0.0f, &_S1751, false);
        bool _S1753;
        if(nee_0)
        {
            _S1753 = _S1705;
        }
        else
        {
            _S1753 = false;
        }
        ShadowContext context_5;
        if(_S1753)
        {
            uint _S1754 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            FKMedium _S1755 = (fcptOutsideMedium((hit_4)));
            FKSurface _S1756 = surface_11;
            FKHit _S1757 = hit_4;
            FKMedium _S1758 = _S1755;
            ShadowContext _S1759 = shadowContext_0(&_S1756, turned_1, extinction_in_0, filling_2, (&ray_3)->unit_direction, b_7, _S1754, (&hit_4)->distance, width_3, &_S1757, _S1687, &_S1758);
            context_5 = _S1759;
        }
        else
        {
            context_5 = _S1752;
        }
        float3  throughput_7;
        float3  lit_0;
        TreeSample light_3;
        if(_S1746)
        {
            float3  _S1760 = (&ray_3)->origin;
            if(_S1687)
            {
                throughput_7 = _S1477;
            }
            else
            {
                throughput_7 = (&surface_11)->smooth_n;
            }
            uint _S1761 = noiseAddress(_S1507, b_7);
            ShadowContext _S1762 = context_5;
            TreeSample _S1763 = sampleLightTree_0(_S1760, throughput_7, (&surface_11)->geometry_n, (&surface_11)->geometry_offset, _S1691, _S1761, &_S1762);
            bool _S1764 = any_1((_S1763.radiance) != _S1477);
            if(_S1764)
            {
                if(_S1687)
                {
                    uint _S1765 = (fcptMaxBounces());
                    bool _S1766 = b_7 < _S1765;
                    FKSurface _S1767 = surface_11;
                    TreeSample _S1768 = _S1763;
                    float3  _S1769 = hairLight_0(&_S1767, (&ray_3)->unit_direction, &_S1768, _S1766);
                    lit_0 = _S1769;
                }
                else
                {
                    float _S1770 = _S1694.x;
                    float _S1771 = _S1694.y;
                    uint _S1772 = (fcptMaxBounces());
                    bool _S1773 = b_7 < _S1772;
                    TreeSample _S1774 = _S1763;
                    BSDFMaterial _S1775 = _S1685;
                    Facets _S1776 = facets_6;
                    float3  _S1777 = lightBSDF_0((&ray_3)->unit_direction, &_S1774, (&surface_11)->smooth_n, (&surface_11)->geometry_n, &_S1775, _S1770, _S1771, _S1773, &_S1776);
                    lit_0 = _S1777;
                }
            }
            else
            {
                lit_0 = _S1477;
            }
            light_3 = _S1763;
        }
        else
        {
            light_3 = _S1747;
            lit_0 = _S1477;
        }
        bool _S1778;
        bool viewed_1;
        bool refracted_7;
        bool wrong_side_0;
        bool _S1779;
        float density_5;
        if(_S1732)
        {
            bool _S1780 = !_S1662;
            if(_S1780)
            {
                return _S1478;
            }
            uint _S1781 = extractBits_0(_S1479, 23U, 1U);
            bool _S1782 = _S1727 != (_S1781 == 1U);
            if(_S1782)
            {
                return _S1478;
            }
            float3  throughput_8 = throughput_6 * make_float3 (geometry_density_0);
            float density_6 = density_3 * geometry_density_0;
            if(_S1740)
            {
                _S1778 = _S1483 == 1U;
            }
            else
            {
                _S1778 = false;
            }
            if(_S1778)
            {
                float3  _S1783 = pathColor(throughput_8 * emission_1, spectral_weight_1, wavelength_9);
                return Shift_x24init_0(_S1783 / make_float3 (r_8->jac), density_6 / r_8->jac);
            }
            if(_S1740)
            {
                viewed_1 = _S1483 == 0U;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                bool _S1784 = !nee_0;
                if(_S1784)
                {
                    passes_0 = true;
                }
                else
                {
                    float _S1785 = rgb_to_greyscale(light_3.radiance);
                    passes_0 = !(_S1785 > 0.0f);
                }
                if(passes_0)
                {
                    return _S1478;
                }
                float3  _S1786 = pathColor(throughput_8 * lit_0, spectral_weight_1, wavelength_9);
                return Shift_x24init_0(_S1786 / make_float3 (r_8->jac), density_6 / r_8->jac);
            }
            if(_S1740)
            {
                refracted_7 = _S1483 == 4U;
            }
            else
            {
                refracted_7 = false;
            }
            if(refracted_7)
            {
                bool _S1787 = !nee_0;
                if(_S1787)
                {
                    return _S1478;
                }
                if(_S1687)
                {
                    Facets _S1788 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, _S1685, (&surface_11)->random_state);
                    facets_6 = _S1788;
                }
                bool _S1789 = (fcptWorldReadsPath());
                if(_S1789)
                {
                    float3  _S1790 = r_8->dir;
                    float _S1791 = environmentPdf_0(r_8->dir);
                    FKSurface _S1792 = surface_11;
                    BSDFMaterial _S1793 = _S1685;
                    Facets _S1794 = facets_6;
                    FixedArray<float3 , 6>  terms_4;
                    FixedArray<float, 6>  pdfs_6;
                    float3  _S1795 = skyLobes_0((&ray_3)->unit_direction, _S1790, &_S1792, &_S1793, _S1694, is_inside_6, &_S1794, _S1791, &terms_4, &pdfs_6);
                    uint _S1796 = b_7 + 1U;
                    FixedArray<float3 , 6>  _S1797 = terms_4;
                    FixedArray<float, 6>  _S1798 = pdfs_6;
                    float3  _S1799 = skyColor_0(_S1790, &_S1797, &_S1798, _S1796);
                    float3  _S1800 = pathColor(throughput_8 * (_S1799 * r_8->radiance), spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1800 / make_float3 (r_8->jac), density_6 / r_8->jac);
                }
                float _S1801 = environmentPdf_0(r_8->dir);
                float3  _S1802 = skyBSDF((&ray_3)->unit_direction, r_8->dir, surface_11, _S1685, _S1694, is_inside_6, facets_6, _S1801);
                float3  _S1803 = pathColor(throughput_8 * _S1802 * r_8->radiance, spectral_weight_1, wavelength_9);
                return Shift_x24init_0(_S1803 / make_float3 (r_8->jac), density_6 / r_8->jac);
            }
            uint _S1804 = extractBits_0(_S1479, 21U, 1U);
            bool _S1805 = nee_0 != (_S1804 == 1U);
            if(_S1805)
            {
                return _S1478;
            }
            throughput_7 = throughput_8;
            density_5 = density_6;
        }
        else
        {
            if(replay_2)
            {
                _S1778 = _S1733;
            }
            else
            {
                _S1778 = false;
            }
            if(_S1778)
            {
                bool _S1806 = !scatter_2;
                if(_S1806)
                {
                    viewed_1 = true;
                }
                else
                {
                    bool _S1807 = _S1482 != 1U;
                    if(_S1807)
                    {
                        viewed_1 = _S1482 != 3U;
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
                bool _S1808 = _S1482 == 2U;
                if(_S1808)
                {
                    passes_0 = nee_0;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1662;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1483 == 4U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    if(_S1687)
                    {
                        return _S1478;
                    }
                    uint _S1809 = noiseAddress(_S1507, b_7);
                    FKRay _S1810 = ray_3;
                    FKSurface _S1811 = surface_11;
                    Facets _S1812 = facets_6;
                    ShadowContext _S1813 = context_5;
                    SkySample _S1814 = sampleSky_0(&_S1810, &_S1811, wavelength_9, _S1694, is_inside_6, _S1809, &_S1812, &_S1813);
                    float3  _S1815 = pathColor(throughput_6 * _S1814.color, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1815, 1.0f);
                }
                if(_S1808)
                {
                    passes_0 = nee_0;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1662;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float _S1816 = rgb_to_greyscale(light_3.radiance);
                    bool _S1817 = !(_S1816 > 0.0f);
                    if(_S1817)
                    {
                        return _S1478;
                    }
                    float3  _S1818 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1818, 1.0f);
                }
                if(_S1494)
                {
                    passes_0 = _S1483 == 2U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1625;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float3  _S1819 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1819, 1.0f);
                }
                if(_S1494)
                {
                    passes_0 = _S1483 == 1U;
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
                    passes_0 = !_S1662;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float3  _S1820 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1820, 1.0f);
                }
                return _S1478;
            }
            else
            {
                if(_S1704)
                {
                    refracted_7 = scatter_2;
                }
                else
                {
                    refracted_7 = false;
                }
                if(refracted_7)
                {
                    bool _S1821 = b_7 > 0U;
                    if(_S1821)
                    {
                        Reservoir candidate_5 = chain_1;
                        if(_S1719)
                        {
                            float3  _S1822 = safeDivide(throughput_6 * emission_1, chain_throughput_1);
                            (&candidate_5)->radiance = _S1822;
                        }
                        else
                        {
                            if(_S1662)
                            {
                                candidate_5 = here_0;
                            }
                        }
                        float3  _S1823 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_9);
                        Reservoir _S1824 = withEnd(candidate_5, 1U, b_7, _S1823);
                        offer(sel_8, _S1824, _S1823 * make_float3 (scale_4) / make_float3 (density_3));
                    }
                    else
                    {
                        float3  _S1825 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_9);
                        float3  _S1826 = sel_8->glow + _S1825;
                        sel_8->glow = _S1826;
                    }
                    if(nee_0)
                    {
                        float3  _S1827 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_9);
                        Reservoir candidate_6 = chain_1;
                        if(_S1719)
                        {
                            float3  _S1828 = safeDivide(_S1827, chain_throughput_1);
                            (&candidate_6)->radiance = _S1828;
                        }
                        else
                        {
                            if(_S1662)
                            {
                                candidate_6 = here_0;
                                uint _S1829 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S1829;
                                (&candidate_6)->dir = light_3.dir;
                                (&candidate_6)->radiance = light_3.radiance;
                            }
                            else
                            {
                                uint _S1830 = insertBits_0(_S1509, b_7 + 1U, 5U, 5U);
                                uint _S1831 = insertBits_0(_S1830, 2U, 10U, 2U);
                                (&candidate_6)->path = _S1831;
                            }
                        }
                        Reservoir _S1832 = withEnd(candidate_6, 0U, b_7, _S1827);
                        offer(sel_8, _S1832, _S1827 * make_float3 (scale_4) / make_float3 (density_3));
                    }
                    if(nee_0)
                    {
                        if(_S1687)
                        {
                            wrong_side_0 = false;
                        }
                        else
                        {
                            bool _S1833 = environmentMapped_0();
                            wrong_side_0 = _S1833;
                        }
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        uint _S1834 = (fcptMaxBounces());
                        _S1779 = b_7 < _S1834;
                    }
                    else
                    {
                        _S1779 = false;
                    }
                    if(_S1779)
                    {
                        uint _S1835 = noiseAddress(_S1507, b_7);
                        FKRay _S1836 = ray_3;
                        FKSurface _S1837 = surface_11;
                        Facets _S1838 = facets_6;
                        ShadowContext _S1839 = context_5;
                        SkySample _S1840 = sampleSky_0(&_S1836, &_S1837, wavelength_9, _S1694, is_inside_6, _S1835, &_S1838, &_S1839);
                        float3  _S1841 = pathColor(throughput_6 * _S1840.color, spectral_weight_1, wavelength_9);
                        Reservoir candidate_7 = chain_1;
                        if(_S1719)
                        {
                            float3  _S1842 = safeDivide(_S1841, chain_throughput_1);
                            (&candidate_7)->radiance = _S1842;
                        }
                        else
                        {
                            if(_S1662)
                            {
                                candidate_7 = here_0;
                                uint _S1843 = insertBits_0((&candidate_7)->path, 1U, 21U, 1U);
                                (&candidate_7)->path = _S1843;
                                (&candidate_7)->dir = _S1840.dir;
                                (&candidate_7)->radiance = _S1840.radiance;
                            }
                            else
                            {
                                uint _S1844 = insertBits_0(_S1509, b_7 + 1U, 5U, 5U);
                                uint _S1845 = insertBits_0(_S1844, 2U, 10U, 2U);
                                (&candidate_7)->path = _S1845;
                            }
                        }
                        Reservoir _S1846 = withEnd(candidate_7, 4U, b_7, _S1841);
                        offer(sel_8, _S1846, _S1841 * make_float3 (scale_4) / make_float3 (density_3));
                    }
                }
            }
            throughput_7 = throughput_6;
            density_5 = density_3;
        }
        if(scatter_2)
        {
            uint _S1847 = (fcptMaxBounces());
            _S1778 = b_7 <= _S1847;
        }
        else
        {
            _S1778 = false;
        }
        bool _S1848;
        bool _S1849;
        bool _S1850;
        bool _S1851;
        bool straight_0;
        bool _S1852;
        bool _S1853;
        bool _S1854;
        bool _S1855;
        bool _S1856;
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
        uint b_10;
        float3  throughput_9;
        float3  f_11;
        float3  throughput_10;
        float3  throughput_11;
        float density_7;
        float sky_pdf_3;
        float spread_4;
        if(_S1778)
        {
            if(replay_2)
            {
                viewed_1 = _S1733;
            }
            else
            {
                viewed_1 = false;
            }
            uint _S1870 = extractBits_0(_S1479, 15U, 3U);
            uint _S1871 = extractBits_0(_S1479, 18U, 3U);
            uint _S1872 = _slang_select(_S1732, _S1871,_S1870);
            float3  _S1873 = r_8->dir;
            bool refracted_8 = _S1872 == 1U;
            SampleBSDF _S1874 = SampleBSDF_x24init_0(_S1477, _S1477, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_5 = _S1874;
            if(viewed_1)
            {
                uint _S1875 = extractBits_0(_S1479, 22U, 1U);
                bool _S1876 = is_inside_6 != (_S1875 == 1U);
                if(_S1876)
                {
                    return _S1478;
                }
                bool _S1877 = _S1482 == 1U;
                if(_S1877)
                {
                    float3  _S1878 = (fcptHitPosition((_S1496)));
                    throughput_9 = _S1878;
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
                    BSDFMaterial _S1879 = _S1685;
                    bool _S1880 = isTranslucent_0(&_S1879);
                    if(_S1880)
                    {
                        refracted_7 = _S1872 == 0U;
                    }
                    else
                    {
                        refracted_7 = false;
                    }
                    if(refracted_7)
                    {
                        float3  _S1881 = (&surface_11)->smooth_n;
                        float3  _S1882 = throughput_9 - (&ray_3)->origin;
                        float3  _S1883 = _slang_select(_S1877, _S1882,_S1873);
                        wrong_side_0 = (dot_0(_S1881, _S1883) * _S1663) < 0.0f;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    refracted_7 = wrong_side_0;
                }
                if(_S1877)
                {
                    float3  _S1884 = (&ray_3)->origin;
                    float _S1885 = (&surface_11)->geometry_offset;
                    float3  _S1886 = (&surface_11)->smooth_n;
                    float3  _S1887 = - (&surface_11)->smooth_n;
                    bool _S1888 = is_inside_6 != refracted_7;
                    float3  _S1889 = _slang_select(_S1888, _S1887,_S1886);
                    float3  _S1890 = throughput_9 - (_S1884 + make_float3 (_S1885) * _S1889);
                    float3  _S1891 = ((((_S1890)) * make_float3(rnorm3df(((_S1890)).x, ((_S1890)).y, ((_S1890)).z))));
                    f_11 = _S1891;
                }
                else
                {
                    f_11 = _S1873;
                }
                if(_S1687)
                {
                    wrong_side_0 = false;
                }
                else
                {
                    bool _S1892 = wrongSide_0(is_inside_6, refracted_7, f_11, (&surface_11)->geometry_n);
                    wrong_side_0 = _S1892;
                }
                if(wrong_side_0)
                {
                    return _S1478;
                }
                float3  _S1893 = throughput_9;
                throughput_9 = f_11;
                b_10 = _S1872;
                wrong_side_0 = false;
                f_11 = _S1893;
            }
            else
            {
                bool _S1894 = !_S1732;
                if(_S1894)
                {
                    SampleBSDF bsdf_sampled_0;
                    SampleBSDF _S1895;
                    if(_S1687)
                    {
                        SampleBSDF _S1896 = (fcptSampleHair(((&surface_11)->hair), (_S1685.albedo), (_S1685.specular_tint), ((&ray_3)->unit_direction), ((&surface_11)->random_state)));
                        _S1895 = _S1896;
                    }
                    else
                    {
                        SampleBSDF _S1897 = sampleBSDF((&ray_3)->unit_direction, (&surface_11)->smooth_n, _S1685, _S1694.x, _S1694.y, facets_6, (&surface_11)->random_state, _S1749);
                        _S1895 = _S1897;
                    }
                    bsdf_sampled_0 = _S1895;
                    if(_S1687)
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
                            return _S1478;
                        }
                        break;
                    }
                    if(_S1687)
                    {
                        wrong_side_0 = false;
                    }
                    else
                    {
                        bool _S1898 = wrongSide_0(is_inside_6, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n);
                        wrong_side_0 = _S1898;
                    }
                    if(wrong_side_0)
                    {
                        _S1779 = (_S1685.transmission) > 0.0f;
                    }
                    else
                    {
                        _S1779 = false;
                    }
                    if(_S1779)
                    {
                        float _S1899 = _S1694.x;
                        float _S1900 = _S1694.y;
                        Facets _S1901 = drawFacets((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, _S1685, (&bsdf_sampled_0)->random_state);
                        SampleBSDF _S1902 = sampleBSDF((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, _S1685, _S1899, _S1900, _S1901, (&bsdf_sampled_0)->random_state, _S1749);
                        (&bsdf_sampled_0)->unit_direction = _S1902.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S1902.refracted;
                        (&bsdf_sampled_0)->throughput = _S1902.throughput;
                        (&bsdf_sampled_0)->lobe = _S1902.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S1903 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n)) * (&surface_11)->geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S1903;
                        }
                    }
                    uint _S1904 = (&bsdf_sampled_0)->lobe;
                    float3  _S1905 = (&bsdf_sampled_0)->unit_direction;
                    bool _S1906 = (&bsdf_sampled_0)->refracted;
                    lobe_5 = bsdf_sampled_0;
                    float _S1907 = (&bsdf_sampled_0)->pdf;
                    float _S1908 = _slang_select(wrong_side_0, 0.0f,_S1907);
                    (&lobe_5)->pdf = _S1908;
                    throughput_9 = _S1905;
                    b_10 = _S1904;
                    refracted_7 = _S1906;
                }
                else
                {
                    throughput_9 = _S1873;
                    b_10 = _S1872;
                    wrong_side_0 = false;
                    refracted_7 = refracted_8;
                }
                f_11 = reconnection_0;
            }
            if(viewed_1)
            {
                _S1779 = true;
            }
            else
            {
                _S1779 = _S1732;
            }
            if(_S1779)
            {
                if(_S1687)
                {
                    SampleBSDF _S1909 = (fcptConnectHair(((&surface_11)->hair), (_S1685.albedo), (_S1685.specular_tint), ((&ray_3)->unit_direction), (throughput_9)));
                    lobe_5 = _S1909;
                }
                else
                {
                    float3  _S1910 = (&ray_3)->unit_direction;
                    float3  _S1911 = negate_0(_S1910);
                    float _S1912 = sign_0(_S1663);
                    float3  _S1913 = (&surface_11)->smooth_n * make_float3 (_S1912);
                    float _S1914 = dot_0(_S1913, throughput_9);
                    float _S1915 = _S1685.roughness;
                    float _S1916 = _S1915 * _S1915;
                    AnisotropicFrame _S1917 = anisotropicFrame(_S1685, _S1913);
                    SheenProfile _S1918 = sheenProfile(_S1911, _S1913, _S1685);
                    CoatFrame _S1919 = coatFrame(_S1685, _S1913);
                    float3  _S1920 = coatSeries(_S1919, _S1685);
                    float3  _S1921 = reflectedHalf(_S1910, throughput_9);
                    bool _S1922 = b_10 == 1U;
                    if(_S1922)
                    {
                        float3  _S1923 = refractedHalf(_S1910, throughput_9, (&surface_11)->smooth_n, _S1694.x, _S1694.y);
                        throughput_10 = _S1923;
                    }
                    else
                    {
                        throughput_10 = _S1921;
                    }
                    Facets _S1924 = facets_6;
                    float3  _S1925 = facets_6.coat_h;
                    bool _S1926 = (dot_0(_S1925, _S1925)) > 0.0f;
                    float3  _S1927 = _slang_select(_S1926, _S1921,_S1477);
                    float _S1928 = _S1694.x;
                    float _S1929 = _S1694.y;
                    Weights _S1930 = lobeWeights(_S1910, _S1911, _S1913, facets_6.h, _S1924.coat_h, throughput_10, _S1927, _S1917, _S1918, _S1919, _S1920, _S1685, _S1928, _S1929);
                    switch(b_10)
                    {
                    case 0U:
                        {
                            float _S1931 = diffusePDF(_S1914, (F32_abs((_S1663))), _S1685, _S1930);
                            float3  _S1932 = diffuseBSDF(throughput_9, _S1913, _S1685, _S1930);
                            density_7 = _S1931;
                            throughput_11 = _S1932;
                            break;
                        }
                    case 1U:
                        {
                            float _S1933 = dot_0(throughput_9, throughput_10);
                            float _S1934 = vndfPDF(_S1911, throughput_10, _S1913, (F32_abs((_S1663))), _S1916, _S1917, _S1930.v_dot_h);
                            float _S1935 = refractPDF(_S1933, _S1934, _S1930, _S1928, _S1929);
                            float _S1936 = maskingG1(throughput_9, _S1913, -1.0f, _S1916, _S1917);
                            float3  _S1937 = refractBSDF(_S1936, _S1685, _S1930);
                            density_7 = _S1935;
                            throughput_11 = _S1937;
                            break;
                        }
                    case 4U:
                        {
                            float _S1938 = sheenVelvetPDF(_S1914, (F32_abs((_S1663))), _S1930);
                            float3  _S1939 = sheenVelvetBSDF(throughput_9, _S1911, _S1921, _S1913, _S1685, _S1930);
                            density_7 = _S1938;
                            throughput_11 = _S1939;
                            break;
                        }
                    case 5U:
                        {
                            float _S1940 = coatPDF(_S1911, _S1927, _S1919, _S1930);
                            float3  _S1941 = coatBSDF(_S1930);
                            density_7 = _S1940;
                            throughput_11 = _S1941;
                            break;
                        }
                    case 6U:
                        {
                            ToonProfile _S1942 = toonProfile(_S1911, _S1913, _S1685);
                            float _S1943 = toonPDF(throughput_9, _S1913, _S1942, _S1930);
                            float3  _S1944 = toonBSDF(throughput_9, _S1913, _S1942, _S1930);
                            density_7 = _S1943;
                            throughput_11 = _S1944;
                            break;
                        }
                    default:
                        {
                            float _S1945 = vndfPDF(_S1911, throughput_10, _S1913, (F32_abs((_S1663))), _S1916, _S1917, _S1930.v_dot_h);
                            float _S1946 = reflectPDF(_S1945, _S1930);
                            float _S1947 = maskingG1(throughput_9, _S1913, 1.0f, _S1916, _S1917);
                            float3  _S1948 = reflectBSDF(_S1947, _S1930);
                            density_7 = _S1946;
                            throughput_11 = _S1948;
                            break;
                        }
                    }
                    bool _S1949 = density_7 > 0.0f;
                    if(_S1949)
                    {
                        SampleBSDF _S1950 = SampleBSDF_x24init_0(throughput_9, throughput_11, (&surface_11)->random_state, _S1922, b_10, density_7);
                        lobe_5 = _S1950;
                    }
                }
            }
            bool _S1951 = b_10 == 0U;
            if(_S1951)
            {
                _S1848 = true;
            }
            else
            {
                _S1848 = b_10 == 4U;
            }
            if(_S1848)
            {
                _S1849 = true;
            }
            else
            {
                _S1849 = b_10 == 6U;
            }
            bool _S1952 = b_10 == 5U;
            float _S1953 = _slang_select(_S1952, _S1685.coat_roughness,_S1685.roughness);
            if(_S1687)
            {
                _S1850 = false;
            }
            else
            {
                bool _S1954 = !_S1849;
                if(_S1954)
                {
                    bool _S1955 = _S1953 == 0.0f;
                    if(_S1955)
                    {
                        _S1850 = true;
                    }
                    else
                    {
                        bool _S1956 = b_10 == 1U;
                        if(_S1956)
                        {
                            _S1850 = (_S1694.x) == (_S1694.y);
                        }
                        else
                        {
                            _S1850 = false;
                        }
                    }
                }
                else
                {
                    _S1850 = false;
                }
            }
            bool _S1957 = !_S1687;
            if(_S1957)
            {
                _S1851 = b_10 == 1U;
            }
            else
            {
                _S1851 = false;
            }
            if(_S1851)
            {
                straight_0 = (_S1685.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_0)
            {
                _S1852 = _S1957;
            }
            else
            {
                _S1852 = false;
            }
            if(_S1852)
            {
                _S1853 = b_10 == 1U;
            }
            else
            {
                _S1853 = false;
            }
            if(_S1853)
            {
                _S1854 = (_S1694.x) == (_S1694.y);
            }
            else
            {
                _S1854 = false;
            }
            BSDFMaterial _S1958 = _S1685;
            bool _S1959 = isTranslucent_0(&_S1958);
            if(_S1959)
            {
                _S1855 = _S1951;
            }
            else
            {
                _S1855 = false;
            }
            if(_S1855)
            {
                _S1856 = (dot_0(throughput_9, (&surface_11)->geometry_n)) < 0.0f;
            }
            else
            {
                _S1856 = false;
            }
            if(nee_0)
            {
                _S1857 = !_S1850;
            }
            else
            {
                _S1857 = false;
            }
            if(_S1857)
            {
                _S1858 = !wrong_side_0;
            }
            else
            {
                _S1858 = false;
            }
            if(_S1858)
            {
                float _S1960 = (&lobe_5)->pdf;
                float3  _S1961 = (&ray_3)->origin;
                float3  _S1962 = (&surface_11)->smooth_n;
                float3  _S1963 = _slang_select(_S1691, _S1477,_S1962);
                float3  _S1964 = (&ray_3)->origin;
                float _S1965 = (&surface_11)->geometry_offset;
                float3  _S1966 = (&surface_11)->smooth_n;
                float3  _S1967 = - (&surface_11)->smooth_n;
                float3  _S1968 = _slang_select(_S1856, _S1967,_S1966);
                NEEVertex _S1969 = NEEVertex_x24init_0(false, _S1960, _S1961, _S1963, _S1964 + make_float3 (_S1965) * _S1968);
                nee_vertex_1 = _S1969;
            }
            else
            {
                if(_S1687)
                {
                    _S1859 = true;
                }
                else
                {
                    bool _S1970 = b_10 != 1U;
                    if(_S1970)
                    {
                        _S1859 = true;
                    }
                    else
                    {
                        _S1859 = (_S1694.x) != (_S1694.y);
                    }
                }
                if(_S1859)
                {
                    (&nee_vertex_1)->none = true;
                }
            }
            bool _S1971 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1971)
            {
                if(_S1849)
                {
                    _S1859 = true;
                }
                else
                {
                    _S1859 = ((&lobe_5)->pdf * (&prev_1)->cos / ((&hit_4)->distance * (&hit_4)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S1859 = false;
            }
            bool _S1972 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1972)
            {
                if(_S1849)
                {
                    _S1860 = true;
                }
                else
                {
                    _S1860 = _S1953 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1860 = false;
            }
            if(_S1732)
            {
                bool _S1973 = !_S1859;
                if(_S1973)
                {
                    return _S1478;
                }
                bool _S1974 = _S1483 != 1U;
                if(_S1974)
                {
                    _S1861 = _S1483 != 2U;
                }
                else
                {
                    _S1861 = false;
                }
                if(_S1861)
                {
                    if(_S1740)
                    {
                        passes_0 = _S1491;
                    }
                    else
                    {
                        passes_0 = false;
                    }
                    if(passes_0)
                    {
                        float _S1975 = (&lobe_5)->pdf;
                        float _S1976 = _slang_select(nee_0, _S1975,0.0f);
                        float _S1977 = escapeWeight_0(_S1976, _S1873);
                        density_7 = _S1977;
                    }
                    else
                    {
                        density_7 = 1.0f;
                    }
                    return Shift_x24init_0(throughput_7 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf)) * r_8->radiance * make_float3 (density_7) / make_float3 (r_8->jac), density_5 * (&lobe_5)->pdf / r_8->jac);
                }
                float3  _S1978 = throughput_7 * make_float3 ((&lobe_5)->pdf);
                float _S1979 = density_5 * (&lobe_5)->pdf;
                throughput_10 = _S1978;
                density_7 = _S1979;
            }
            else
            {
                throughput_10 = throughput_7;
                density_7 = density_5;
            }
            uint _S1980 = (fcptLayers((hit_4)));
            bool _S1981 = _S1980 > 1U;
            if(_S1981)
            {
                _S1861 = (b_10 == 1U) != passes_0;
            }
            else
            {
                _S1861 = false;
            }
            if(viewed_1)
            {
                _S1862 = _S1861;
            }
            else
            {
                _S1862 = false;
            }
            if(_S1862)
            {
                return _S1478;
            }
            if(replay_2)
            {
                _S1863 = b_7 <= _S1495;
            }
            else
            {
                _S1863 = false;
            }
            if(_S1863)
            {
                _S1864 = _S1662;
            }
            else
            {
                _S1864 = false;
            }
            if(_S1864)
            {
                _S1865 = _S1859;
            }
            else
            {
                _S1865 = false;
            }
            if(_S1865)
            {
                _S1866 = true;
            }
            else
            {
                if(viewed_1)
                {
                    _S1866 = !_S1860;
                }
                else
                {
                    _S1866 = false;
                }
            }
            if(_S1866)
            {
                return _S1478;
            }
            if(viewed_1)
            {
                float3  _S1982 = throughput_10 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf));
                float _S1983 = (&lobe_5)->pdf;
                throughput_11 = _S1982;
                sky_pdf_3 = _S1983;
            }
            else
            {
                float3  _S1984 = throughput_10 * max_0((&lobe_5)->throughput, _S1477);
                throughput_11 = _S1984;
                sky_pdf_3 = density_7;
            }
            if(_S1704)
            {
                _S1867 = !_S1719;
            }
            else
            {
                _S1867 = false;
            }
            if(_S1867)
            {
                _S1868 = _S1662;
            }
            else
            {
                _S1868 = false;
            }
            if(_S1868)
            {
                _S1869 = _S1859;
            }
            else
            {
                _S1869 = false;
            }
            float3  chain_throughput_2;
            if(_S1869)
            {
                chain_1 = here_0;
                uint _S1985 = insertBits_0((&chain_1)->path, b_10, 18U, 3U);
                uint _S1986 = _slang_select(nee_0, 1U,0U);
                uint _S1987 = insertBits_0(_S1985, _S1986, 21U, 1U);
                (&chain_1)->path = _S1987;
                float _S1988 = (&chain_1)->jac * (&lobe_5)->pdf;
                (&chain_1)->jac = _S1988;
                (&chain_1)->dir = throughput_9;
                chain_throughput_2 = throughput_11;
            }
            else
            {
                chain_throughput_2 = chain_throughput_1;
            }
            Vertex _S1989 = Vertex_x24init_0(_S1860, b_10, (&lobe_5)->pdf, (F32_abs((dot_0((&surface_11)->geometry_n, throughput_9)))), is_inside_6);
            prev_1 = _S1989;
            float _S1990 = (&lobe_5)->pdf;
            bool _S1991 = b_10 == 1U;
            bool _S1992;
            if(_S1991)
            {
                _S1992 = (_S1694.x) == (_S1694.y);
            }
            else
            {
                _S1992 = false;
            }
            float sky_pdf_4 = _slang_select(_S1992, sky_pdf_1,_S1990);
            float _S1993 = _slang_select(_S1687, 0.0f,sky_pdf_4);
            float _S1994 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_5)->pdf))))), (3.14159274101257324f)));
            bool _S1995 = !_S1850;
            float _S1996 = _slang_select(_S1995, _S1994,0.0f);
            float _S1997 = spread_1 + _S1996;
            bool _S1998;
            if(refracted_7)
            {
                _S1998 = !_S1856;
            }
            else
            {
                _S1998 = false;
            }
            bool is_inside_7;
            if(_S1998)
            {
                bool _S1999 = !is_inside_6;
                is_inside_7 = _S1999;
            }
            else
            {
                is_inside_7 = is_inside_6;
            }
            FKSurface _S2000 = surface_11;
            bool _S2001 = boundsVolume_0(&_S2000);
            bool _S2002;
            if(_S2001)
            {
                _S2002 = !_S1861;
            }
            else
            {
                _S2002 = false;
            }
            if(_S2002)
            {
                FKSurface faced_2 = surface_11;
                float3  _S2003 = (&surface_11)->geometry_n;
                float3  _S2004 = - (&surface_11)->geometry_n;
                float3  _S2005 = _slang_select(turned_1, _S2004,_S2003);
                (&faced_2)->geometry_n = _S2005;
                FKMedium _S2006 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S2007 = (fcptOutsideMedium((hit_4)));
                FKSurface _S2008 = faced_2;
                FKMedium _S2009 = _S2006;
                FKMedium _S2010 = _S2007;
                MediumSides _S2011 = mediumSides_0(&_S2008, &_S2009, filling_2, (&ray_3)->unit_direction, &_S2010);
                bool _S2012 = ((dot_0(throughput_9, (&surface_11)->geometry_n)) > 0.0f) == ((dot_0((&surface_11)->geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S2013 = _slang_select(_S2012, _S2011.front.scatter,_S2011.behind.scatter);
                scatter_in_0 = _S2013;
                float3  _S2014 = scatter_in_0;
                float _S2015 = upsample(scatter_in_0, wavelength_9);
                float3  _S2016 = make_float3 (_S2015);
                float3  _S2017 = _slang_select(_S1727, _S2016,_S2014);
                scatter_in_0 = _S2017;
                float3  _S2018 = _slang_select(_S2012, _S2011.front.extinction,_S2011.behind.extinction);
                extinction_in_0 = _S2018;
                float3  _S2019 = extinction_in_0;
                float _S2020 = upsample(extinction_in_0, wavelength_9);
                float3  _S2021 = make_float3 (_S2020);
                float3  _S2022 = _slang_select(_S1727, _S2021,_S2019);
                extinction_in_0 = _S2022;
                float _S2023 = _slang_select(_S2012, _S2011.front.g,_S2011.behind.g);
                g_in_0 = _S2023;
                uint _S2024 = _S2011.fillings.x;
                uint _S2025 = _S2011.fillings.y;
                uint _S2026 = _slang_select(_S2012, _S2025,_S2024);
                bool _S2027 = (fcptVaryingUsed());
                uint _S2028 = _slang_select(_S2027, _S2026,4294967295U);
                filling_2 = _S2028;
            }
            (&ray_3)->unit_direction = throughput_9;
            bool _S2029 = !_S1861;
            if(_S2029)
            {
                float _S2030 = (&surface_11)->geometry_offset;
                float _S2031 = _slang_select(straight_0, 0.0f,_S2030);
                float3  _S2032 = (&surface_11)->smooth_n;
                float3  _S2033 = - (&surface_11)->smooth_n;
                bool _S2034 = is_inside_7 != _S1856;
                float3  _S2035 = _slang_select(_S2034, _S2033,_S2032);
                float3  _S2036 = (&ray_3)->origin + make_float3 (_S2031) * _S2035;
                (&ray_3)->origin = _S2036;
            }
            throughput_10 = throughput_11;
            chain_throughput_1 = chain_throughput_2;
            density_7 = sky_pdf_3;
            passes_0 = _S1861;
            viewed_1 = _S1854;
            sky_pdf_3 = _S1993;
            spread_4 = _S1997;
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
        uint _S2037 = (fcptMaxBounces());
        bool _S2038 = b_7 >= _S2037;
        if(_S2038)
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
                uint _S2039 = (fcptMaxBounces());
                wrong_side_0 = b_7 > _S2039;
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
            return _S1478;
        }
        float density_8;
        if(_S1704)
        {
            if(_S1625)
            {
                float3  _S2040 = pathColor(throughput_10 * emission_1, spectral_weight_1, wavelength_9);
                Reservoir candidate_8 = chain_1;
                uint _S2041 = extractBits_0((&chain_1)->path, 10U, 2U);
                bool _S2042 = _S2041 == 1U;
                if(_S2042)
                {
                    float3  _S2043 = safeDivide(_S2040, chain_throughput_1);
                    (&candidate_8)->radiance = _S2043;
                }
                Reservoir _S2044 = withEnd(candidate_8, 2U, b_7, _S2040);
                offer(sel_8, _S2044, _S2040 * make_float3 (scale_4) / make_float3 (density_7));
            }
            if(_S1625)
            {
                _S1779 = true;
            }
            else
            {
                _S1779 = scatter_2;
            }
            if(_S1779)
            {
                float _S2045 = survivalProbability(abs_0(throughput_10), density_7);
                density_8 = _S2045;
            }
            else
            {
                density_8 = 1.0f;
            }
            if(refracted_7)
            {
                _S1848 = true;
            }
            else
            {
                bool _S2046 = density_8 < 1.0f;
                if(_S2046)
                {
                    uint _S2047 = noiseAddress(_S1507, b_7);
                    Random _S2048 = draw(_S2047, 8U);
                    _S1848 = density_8 < (_S2048.value);
                }
                else
                {
                    _S1848 = false;
                }
            }
            if(_S1848)
            {
                break;
            }
            float _S2049 = density_7 * density_8;
            density_8 = _S2049;
        }
        else
        {
            density_8 = density_7;
        }
        uint _S2050 = layer_1 ^ 1U;
        uint _S2051 = _slang_select(passes_0, _S2050,0U);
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
            uint _S2052 = b_10 + 1U;
            raster_1 = _S1624;
            b_7 = _S2052;
            layer_1 = _S2051;
            continue;
        }
        FKRay _S2053 = ray_3;
        float _S2054 = distance_1(reconnection_0, (&ray_3)->origin) * 1.0010000467300415f;
        if(replay_2)
        {
            _S1779 = _S1733;
        }
        else
        {
            _S1779 = false;
        }
        if(_S1779)
        {
            _S1848 = _S1482 == 1U;
        }
        else
        {
            _S1848 = false;
        }
        float _S2055 = _slang_select(_S1848, _S2054,4.294967296e+09f);
        bool _S2056 = !_S1687;
        if(straight_0)
        {
            _S1849 = true;
        }
        else
        {
            _S1849 = _S1687;
        }
        if(_S1849)
        {
            _S1850 = true;
        }
        else
        {
            _S1850 = _S1625;
        }
        FKHit _S2057;
        if(_S1850)
        {
            _S2057 = hit_4;
        }
        else
        {
            _S2057 = _S1750;
        }
        FKHit _S2058 = (fcptTraverseInstanceBVH((_S2053), (_S1631), (_S2055), (_S2056), (_S2057), (viewed_1)));
        hit_4 = _S2058;
        if(replay_2)
        {
            _S1851 = _S1733;
        }
        else
        {
            _S1851 = false;
        }
        if(_S1851)
        {
            _S1852 = _S1482 == 1U;
        }
        else
        {
            _S1852 = false;
        }
        if(_S1852)
        {
            _S1853 = ((&hit_4)->instance_index) == (_S1496.instance_index);
        }
        else
        {
            _S1853 = false;
        }
        if(_S1853)
        {
            _S1854 = ((&hit_4)->triangle_index) == (_S1496.triangle_index);
        }
        else
        {
            _S1854 = false;
        }
        if(_S1854)
        {
            (&hit_4)->uv = _S1496.uv;
            float _S2059 = distance_1(reconnection_0, (&ray_3)->origin);
            (&hit_4)->distance = _S2059;
        }
        if(replay_2)
        {
            _S1855 = _S1733;
        }
        else
        {
            _S1855 = false;
        }
        if(_S1855)
        {
            _S1856 = _S1482 == 3U;
        }
        else
        {
            _S1856 = false;
        }
        if(_S1856)
        {
            _S1857 = ((&hit_4)->instance_index) != 4294967295U;
        }
        else
        {
            _S1857 = false;
        }
        if(_S1857)
        {
            return _S1478;
        }
        Reservoir _S2060 = chain_1;
        uint _S2061 = filling_2;
        for(;;)
        {
            bool _S2062 = (fcptVaryingUsed());
            if(_S2062)
            {
                _S1858 = _S2061 != 4294967295U;
            }
            else
            {
                _S1858 = false;
            }
            if(_S1858)
            {
                float _S2063 = (fcptMajorant((_S2061)));
                _S1859 = _S2063 > 0.0f;
            }
            else
            {
                _S1859 = any_1(scatter_in_0 > make_float3 (0.0f));
            }
            if(replay_2)
            {
                _S1860 = _S1733;
            }
            else
            {
                _S1860 = false;
            }
            if(_S1860)
            {
                _S1861 = _S1482 == 1U;
            }
            else
            {
                _S1861 = false;
            }
            if(_S1861)
            {
                _S1862 = _S1859;
            }
            else
            {
                _S1862 = false;
            }
            if(_S1862)
            {
                ended_0 = _S1478;
                sky_pdf_2 = sky_pdf_3;
                spread_2 = spread_4;
                width_4 = width_3;
                density_4 = density_8;
                throughput_9 = throughput_10;
                b_10 = b_7;
                _S1863 = true;
                break;
            }
            bool _S2064 = (&prev_1)->rough;
            if(_S2064)
            {
                _S1863 = !_S1859;
            }
            else
            {
                _S1863 = false;
            }
            (&prev_1)->rough = _S1863;
            uint _S2065 = b_7 + 320U;
            bool _S2066 = b_7 == 4294967295U;
            uint _S2067 = _slang_select(_S2066, 384U,_S2065);
            uint _S2068 = stream(_S1507, _S2067);
            uint tracking_1 = _S2068;
            weight_2 = throughput_4;
            glowed_0 = _S1477;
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
                    _S1476 = int(2);
                    break;
                }
                float _S2069 = (&hit_4)->distance;
                if(_S1858)
                {
                    float3  _S2070 = (&ray_3)->origin;
                    float3  _S2071 = (&ray_3)->unit_direction;
                    float _S2072 = (&hit_4)->distance;
                    bool _S2073 = b_10 == 4294967295U;
                    uint _S2074 = _slang_select(_S2073, 0U,b_10);
                    uint _S2075 = (&prev_1)->lobe;
                    uint _S2076 = _slang_select(_S2073, 3U,_S2075);
                    float _S2077 = (fcptTrackMedium((_S2061), (_S2070), (_S2071), (_S2072), (&tracking_1), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S2074), (_S2076), (_S2073)));
                    spread_3 = _S2077;
                }
                else
                {
                    if(_S1859)
                    {
                        uint _S2078 = noiseAddress(_S1507, b_10);
                        Random _S2079 = draw(_S2078, 10U);
                        float _S2080 = 3.0f * _S2079.value;
                        uint _S2081 = (U32_min((uint(_S2080)), (2U)));
                        float _S2082 = - (F32_log((1.0f - (_S2080 - float(_S2081))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S2081);
                        spread_3 = _S2082;
                    }
                    else
                    {
                        spread_3 = _S2069;
                    }
                }
                bool _S2083 = !(spread_3 < ((&hit_4)->distance));
                if(_S2083)
                {
                    _S1476 = int(2);
                    break;
                }
                fcptScattered((scatter_in_0), (extinction_in_0));
                if(_S1858)
                {
                    _S1864 = _S1704;
                }
                else
                {
                    _S1864 = false;
                }
                if(_S1864)
                {
                    uint _S2084 = b_10 + 1U;
                    uint _S2085 = (fcptMaxBounces());
                    _S1865 = _S2084 <= _S2085;
                }
                else
                {
                    _S1865 = false;
                }
                if(_S1865)
                {
                    float3  _S2086 = pathColor(throughput_11 * glowed_0, spectral_weight_1, wavelength_9);
                    float3  _S2087 = _S2086 / make_float3 (density_4);
                    float3  _S2088 = sel_8->glow + _S2087;
                    sel_8->glow = _S2088;
                }
                else
                {
                }
                glowed_0 = _S1477;
                uint b_11 = b_10 + 1U;
                uint _S2089 = (fcptMaxBounces());
                bool _S2090 = b_11 > _S2089;
                if(_S2090)
                {
                    _S1476 = int(1);
                    ended_0 = _S1478;
                    spread_3 = spread_2;
                    width_5 = width_4;
                    throughput_9 = throughput_11;
                    b_8 = b_11;
                    break;
                }
                float3  _S2091 = (&ray_3)->origin + make_float3 (spread_3) * (&ray_3)->unit_direction;
                (&ray_3)->origin = _S2091;
                bool _S2092 = !_S1858;
                if(_S2092)
                {
                    float3  _S2093 = flightWeight_0(scatter_in_0, extinction_in_0, spread_3, true);
                    float3  _S2094 = throughput_11 * _S2093;
                    throughput_9 = _S2094;
                }
                else
                {
                    if(_S1727)
                    {
                        float _S2095 = upsample(weight_2, wavelength_9);
                        float3  _S2096 = throughput_11 * make_float3 (_S2095);
                        throughput_9 = _S2096;
                    }
                    else
                    {
                        float3  _S2097 = throughput_11 * weight_2;
                        throughput_9 = _S2097;
                    }
                }
                uint _S2098 = stream(_S1507, b_11 + 320U);
                tracking_1 = _S2098;
                weight_2 = throughput_4;
                float width_8 = width_4 + spread_2 * spread_3;
                float _S2099 = spread_2 + 3.14159274101257324f;
                if(_S1704)
                {
                    _S1866 = true;
                }
                else
                {
                    bool _S2100 = b_11 == _S1495;
                    if(_S2100)
                    {
                        _S1866 = _S2092;
                    }
                    else
                    {
                        _S1866 = false;
                    }
                }
                if(_S1866)
                {
                    float3  _S2101 = (&ray_3)->origin;
                    float3  _S2102 = (&ray_3)->unit_direction;
                    float3  _S2103 = (&ray_3)->unit_direction;
                    uint _S2104 = noiseAddress(_S1507, b_11);
                    float3  _S2105 = extinction_in_0;
                    float3  _S2106 = extinction_in_0;
                    uint2  _S2107 = make_uint2 (_S2061);
                    float3  _S2108 = (&ray_3)->unit_direction;
                    uint _S2109 = arrivalLobe_0(b_11, (&prev_1)->lobe);
                    FKHit _S2110 = _S1750;
                    ShadowContext _S2111 = ShadowContext_x24init_0(_S2105, _S2106, _S2107, _S2108, b_11, _S2109, false, spread_3, width_8, &_S2110, false);
                    ShadowContext _S2112 = _S2111;
                    TreeSample _S2113 = sampleLightTree_0(_S2101, _S2102, _S2103, 0.0f, true, _S2104, &_S2112);
                    float _S2114 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S2113.dir));
                    uint _S2115 = (fcptMaxBounces());
                    bool _S2116 = b_11 < _S2115;
                    if(_S2116)
                    {
                        _S1867 = (_S2113.density) > 0.0f;
                    }
                    else
                    {
                        _S1867 = false;
                    }
                    float _S2117 = _slang_select(_S1867, _S2114,0.0f);
                    float3  _S2118 = throughput_9 * _S2113.radiance;
                    float _S2119 = powerHeuristic(_S2113.density, _S2117);
                    float3  _S2120 = pathColor(_S2118 * make_float3 (_S2114 * _S2119), spectral_weight_1, wavelength_9);
                    f_11 = _S2120;
                }
                else
                {
                    f_11 = _S1477;
                }
                if(replay_2)
                {
                    _S1867 = b_11 == _S1495;
                }
                else
                {
                    _S1867 = false;
                }
                if(_S1867)
                {
                    bool _S2121 = _S1482 == 2U;
                    if(_S2121)
                    {
                        float _S2122 = resamplingTarget(f_11);
                        _S1868 = _S2122 > 0.0f;
                    }
                    else
                    {
                        _S1868 = false;
                    }
                    if(_S1868)
                    {
                        Shift _S2123 = Shift_x24init_0(f_11, 1.0f);
                        _S1476 = int(1);
                        ended_0 = _S2123;
                        spread_3 = _S2099;
                        width_5 = width_8;
                        b_8 = b_11;
                        break;
                    }
                    _S1476 = int(1);
                    ended_0 = _S1478;
                    spread_3 = _S2099;
                    width_5 = width_8;
                    b_8 = b_11;
                    break;
                }
                if(replay_2)
                {
                    uint _S2124 = (fcptMaxBounces());
                    _S1868 = b_11 >= _S2124;
                }
                else
                {
                    _S1868 = false;
                }
                if(_S1868)
                {
                    _S1476 = int(1);
                    ended_0 = _S1478;
                    spread_3 = _S2099;
                    width_5 = width_8;
                    b_8 = b_11;
                    break;
                }
                if(_S1704)
                {
                    Reservoir candidate_9 = _S2060;
                    uint _S2125 = extractBits_0(_S2060.path, 24U, 8U);
                    uint _S2126 = insertBits_0(0U, _S2125, 24U, 8U);
                    uint _S2127 = extractBits_0(_S2060.path, 10U, 2U);
                    bool _S2128 = _S2127 == 1U;
                    if(_S2128)
                    {
                        float3  _S2129 = safeDivide(f_11, chain_throughput_1);
                        (&candidate_9)->radiance = _S2129;
                    }
                    else
                    {
                        uint _S2130 = insertBits_0(_S2126, b_11 + 1U, 5U, 5U);
                        uint _S2131 = insertBits_0(_S2130, 2U, 10U, 2U);
                        (&candidate_9)->path = _S2131;
                    }
                    Reservoir _S2132 = withEnd(candidate_9, 0U, b_11, f_11);
                    offer(sel_8, _S2132, f_11 * make_float3 (scale_4) / make_float3 (density_4));
                    float _S2133 = survivalProbability(abs_0(throughput_9), density_4);
                    uint _S2134 = (fcptMaxBounces());
                    bool _S2135 = b_11 >= _S2134;
                    if(_S2135)
                    {
                        _S1869 = true;
                    }
                    else
                    {
                        bool _S2136 = _S2133 < 1.0f;
                        if(_S2136)
                        {
                            uint _S2137 = noiseAddress(_S1507, b_11);
                            Random _S2138 = draw(_S2137, 8U);
                            _S1869 = _S2133 < (_S2138.value);
                        }
                        else
                        {
                            _S1869 = false;
                        }
                    }
                    if(_S1869)
                    {
                        _S1476 = int(1);
                        ended_0 = _S1478;
                        spread_3 = _S2099;
                        width_5 = width_8;
                        b_8 = b_11;
                        break;
                    }
                    float _S2139 = density_4 * _S2133;
                    density_4 = _S2139;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S2140 = noiseAddress(_S1507, b_11);
                float3  _S2141 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S2140, &phase_pdf_1);
                (&ray_3)->unit_direction = _S2141;
                NEEVertex _S2142 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_3)->origin, _S1477, (&ray_3)->origin);
                nee_vertex_1 = _S2142;
                Vertex _S2143 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_5);
                prev_1 = _S2143;
                float _S2144 = (&prev_1)->pdf;
                FKRay _S2145 = ray_3;
                FKHit _S2146 = (fcptTraverseInstanceBVH((_S2145), (true), (4.294967296e+09f), (false), (_S1750), (false)));
                hit_4 = _S2146;
                b_10 = b_11;
                throughput_11 = throughput_9;
                spread_2 = _S2099;
                width_4 = width_8;
                sky_pdf_2 = _S2144;
            }
            if(_S1476 != int(2))
            {
                spread_2 = spread_3;
                width_4 = width_5;
                b_10 = b_8;
                _S1863 = true;
                break;
            }
            ended_0 = _S1478;
            throughput_9 = throughput_11;
            _S1863 = false;
            break;
        }
        if(_S1863)
        {
            return ended_0;
        }
        if(viewed_1)
        {
            _S1864 = b_10 == b_7;
        }
        else
        {
            _S1864 = false;
        }
        bool _S2147 = ((&hit_4)->instance_index) == 4294967295U;
        if(_S2147)
        {
            uint _S2148 = (fcptMaxBounces());
            bool _S2149 = b_10 >= _S2148;
            if(_S2149)
            {
                passes_0 = !straight_0;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                return _S1478;
            }
            Reservoir _S2150 = chain_1;
            FKRay _S2151 = ray_3;
            Vertex _S2152 = prev_1;
            NEEVertex _S2153 = nee_vertex_1;
            Shift _S2154 = escape_0(r_8, replay_2, _S1495, _S1482, _S1480, _S1483, scale_4, _S1509, &_S2150, chain_throughput_1, b_10, &_S2151, throughput_9, density_4, &_S2152, &_S2153, sky_pdf_2, spectral_weight_1, wavelength_9, sel_8);
            return _S2154;
        }
        FKHit _S2155 = hit_4;
        uint _S2156 = filling_2;
        float3  _S2157 = scatter_in_0;
        float3  _S2158 = extinction_in_0;
        float3  _S2159 = weight_2;
        float3  _S2160 = glowed_0;
        uint _S2161 = (fcptMaxBounces());
        bool _S2162 = b_10 >= _S2161;
        float3  _S2163 = _slang_select(_S2162, _S1477,_S2160);
        float3  _S2164 = (&ray_3)->origin + make_float3 (_S2155.distance) * (&ray_3)->unit_direction;
        (&ray_3)->origin = _S2164;
        bool _S2165 = (fcptVaryingUsed());
        if(_S2165)
        {
            _S1865 = _S2156 != 4294967295U;
        }
        else
        {
            _S1865 = false;
        }
        if(_S1865)
        {
            if(_S1704)
            {
                float3  _S2166 = pathColor(throughput_9 * _S2163, spectral_weight_1, wavelength_9);
                float3  _S2167 = _S2166 / make_float3 (density_4);
                float3  _S2168 = sel_8->glow + _S2167;
                sel_8->glow = _S2168;
            }
            else
            {
            }
            float3  _S2169 = throughput_9 * _S2159;
            throughput_11 = _S2169;
        }
        else
        {
            bool _S2170 = any_1(_S2158 > _S1477);
            if(_S2170)
            {
                float3  _S2171 = flightWeight_0(_S2157, _S2158, _S2155.distance, false);
                float3  _S2172 = throughput_9 * _S2171;
                throughput_11 = _S2172;
            }
            else
            {
                throughput_11 = throughput_9;
            }
        }
        float width_9 = width_4 + spread_2 * _S2155.distance;
        viewed_0 = _S1864;
        width_3 = width_9;
        throughput_3 = throughput_11;
        density_3 = density_4;
        sky_pdf_1 = sky_pdf_2;
        spread_1 = spread_2;
        uint _S2052 = b_10 + 1U;
        raster_1 = _S1624;
        b_7 = _S2052;
        layer_1 = _S2051;
    }
    return _S1478;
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
    Random _S2173 = pcg(state_4);
    Random _S2174 = pcg(_S2173.state);
    float _S2175 = 6.28318548202514648f * _S2173.value;
    float _S2176 = (F32_sqrt((-2.0f * clamp_0((F32_log((_S2174.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S2174.state, _S2176 * (F32_cos((_S2175))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_5, float3  value_2)
{
    RandomSphere _S2177;
    (&_S2177)->state = state_5;
    (&_S2177)->value = value_2;
    return _S2177;
}

__device__ RandomSphere random_sphere(uint state_6)
{
    Random _S2178 = normal_distribution(state_6);
    Random _S2179 = normal_distribution(_S2178.state);
    Random _S2180 = normal_distribution(_S2179.state);
    float3  _S2181 = make_float3 (_S2178.value, _S2179.value, _S2180.value);
    float3  _S2182 = ((((_S2181)) * make_float3(rnorm3df(((_S2181)).x, ((_S2181)).y, ((_S2181)).z))));
    return RandomSphere_x24init_0(_S2180.state, _S2182);
}

__device__ float3  worldToTangent(float3  v_12, float3  n_14)
{
    float3  a_10 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S2183 = (F32_abs((dot_0(n_14, a_10)))) > 0.9999847412109375f;
    float3  a_11;
    if(_S2183)
    {
        float3  _S2184 = make_float3 (1.0f, 0.0f, 0.0f);
        a_11 = _S2184;
    }
    else
    {
        a_11 = a_10;
    }
    float3  _S2185 = cross_0(n_14, a_11);
    float3  _S2186 = ((((_S2185)) * make_float3(rnorm3df(((_S2185)).x, ((_S2185)).y, ((_S2185)).z))));
    float3  _S2187 = cross_0(n_14, _S2186);
    return make_float3 (dot_0(v_12, _S2186), dot_0(v_12, n_14), dot_0(v_12, _S2187));
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_15)
{
    float3  t_12;
    float3  _S2188 = p1_0 - p0_0;
    float3  _S2189 = p2_0 - p0_0;
    float2  _S2190 = uv1_0 - uv0_0;
    float2  _S2191 = uv2_0 - uv0_0;
    float _S2192 = _S2190.x;
    float _S2193 = _S2191.y;
    float _S2194 = _S2190.y;
    float _S2195 = _S2191.x;
    float _S2196 = _S2192 * _S2193 - _S2194 * _S2195;
    float _S2197 = 1.0f / _S2196;
    float3  t_13 = (_S2188 * make_float3 (_S2193) - _S2189 * make_float3 (_S2194)) * make_float3 (_S2197);
    float3  _S2198 = (_S2189 * make_float3 (_S2192) - _S2188 * make_float3 (_S2195)) * make_float3 (_S2197);
    for(;;)
    {
        float3  _S2199 = t_13 - n_15 * make_float3 (dot_0(n_15, t_13));
        bool _S2200 = (dot_0(_S2199, _S2199)) > 0.0f;
        if(_S2200)
        {
            float3  _S2201 = ((((_S2199)) * make_float3(rnorm3df(((_S2199)).x, ((_S2199)).y, ((_S2199)).z))));
            t_12 = _S2201;
            break;
        }
        float3  _S2202 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_15);
        float3  _S2203 = ((((_S2202)) * make_float3(rnorm3df(((_S2202)).x, ((_S2202)).y, ((_S2202)).z))));
        t_12 = _S2203;
        break;
    }
    bool _S2204 = (dot_0(cross_0(n_15, t_12), _S2198)) > 0.0f;
    if(_S2204)
    {
        float3  _S2205 = negate_0(t_12);
        t_12 = _S2205;
    }
    float3  _S2206 = cross_0(n_15, t_12);
    return makeMatrix<float, 3, 3> (t_12, _S2206, n_15);
}

__device__ float3  tangentToWorldNormalMap(float3  v_13, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_13, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_4, float3  uvw_0, float3  position_1)
{
    float3  _S2207 = t1_0 - t0_0;
    float3  _S2208 = t2_2 - t0_0;
    float3  _S2209 = t2_2 - t1_0;
    float _S2210 = (F32_min((length_0(_S2207)), ((F32_min((length_0(_S2208)), (length_0(_S2209)))))));
    float3  _S2211 = make_float3 (distance_1(position_1, t0_0), distance_1(position_1, t1_0), distance_1(position_1, t2_2));
    float3  _S2212 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S2213 = dot_0(geometry_n_4, _S2212);
    float3  _S2214 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S2215 = dot_0(geometry_n_4, _S2214);
    float3  _S2216 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S2217 = acos_0(min_1(abs_0(make_float3 (_S2213, _S2215, dot_0(geometry_n_4, _S2216))), make_float3 (1.0f)));
    float3  _S2218 = clamp_1(tan_0(_S2217), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_0(dot_0(_S2211 * _S2218, uvw_0), 0.0f, _S2210 * 0.125f);
}

__device__ bool passesLight(float transmission_2, float3  translucent_1)
{
    bool _S2219 = transmission_2 > 0.0f;
    bool _S2220;
    if(_S2219)
    {
        _S2220 = true;
    }
    else
    {
        float _S2221 = rgb_to_greyscale(translucent_1);
        _S2220 = _S2221 > 0.0f;
    }
    return _S2220;
}

__device__ Weights normalWeights(float3  in_dir_13, float3  n_16, BSDFMaterial material_29, float eta_i_10, float eta_o_9)
{
    float3  _S2222 = negate_0(in_dir_13);
    float _S2223 = sign_0(dot_0(n_16, _S2222));
    float3  _S2224 = n_16 * make_float3 (_S2223);
    CoatFrame _S2225 = coatFrame(material_29, _S2224);
    float3  _S2226 = make_float3 (0.0f);
    bool _S2227 = (material_29.coat) > 0.0f;
    float3  _S2228 = _slang_select(_S2227, _S2225.normal,_S2226);
    AnisotropicFrame _S2229 = anisotropicFrame(material_29, _S2224);
    SheenProfile _S2230 = sheenProfile(_S2222, _S2224, material_29);
    float3  _S2231 = coatSeries(_S2225, material_29);
    Weights _S2232 = lobeWeights(in_dir_13, _S2222, _S2224, _S2224, _S2228, _S2224, _S2228, _S2229, _S2230, _S2225, _S2231, material_29, eta_i_10, eta_o_9);
    return _S2232;
}

__device__ float stratifiedWavelengthU(uint pixel_1, uint n_17, float u_4)
{
    uint _S2233 = wavelengthStratum(pixel_1, n_17);
    return (float(_S2233) + u_4) / 128.0f;
}

__device__ float3  straightThrough(BSDFMaterial material_30)
{
    return make_float3 (material_30.transmission * (1.0f - material_30.metallic)) * sqrt_0(material_30.albedo);
}

__device__ float hairRow(float3  in_dir_14, float3  t_14, float3  out_dir_3, uint p_14, float w_20, float alpha_9, uint nt_0)
{
    uint _S2234 = p_14 % 4U;
    float _S2235 = w_20 * HAIR_WIDTHS_0[_S2234];
    float _S2236 = (F32_asin((clamp_0(dot_0(out_dir_3, t_14), -1.0f, 1.0f)))) - (F32_asin((clamp_0(dot_0(in_dir_14, t_14), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S2234] * alpha_9;
    return ((F32_asinh((_S2236 / _S2235))) / (F32_asinh((3.14159274101257324f / _S2235))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_15, float3  t_15, float3  out_dir_4, uint np_0)
{
    float3  _S2237 = worldToTangent(out_dir_4, t_15);
    float3  _S2238 = worldToTangent(in_dir_15, t_15);
    return (F32_frac((((F32_atan2((_S2237.z), (_S2237.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S2238.z), (1.17549435082228751e-38f - _S2238.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_16, float3  t_16, uint p_15, float row_0, float column_0, float w_21, float alpha_10, uint nt_1, uint np_1)
{
    float3  _S2239 = worldToTangent(in_dir_16, t_16);
    uint _S2240 = p_15 % 4U;
    float _S2241 = w_21 * HAIR_WIDTHS_0[_S2240];
    float _S2242 = (F32_asin((clamp_0(dot_0(in_dir_16, t_16), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S2240] * alpha_10 + _S2241 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S2241))))));
    float _S2243 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S2239.z), (1.17549435082228751e-38f - _S2239.x)));
    float _S2244 = (F32_cos((_S2242)));
    float3  _S2245 = tangentToWorld(make_float3 (_S2244 * (F32_cos((_S2243))), (F32_sin((_S2242))), _S2244 * (F32_sin((_S2243)))), t_16);
    return _S2245;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_18, BSDFMaterial material_31, float coverage_1)
{
    float3  through_3;
    if((material_31.ior) == 1.0f)
    {
        float3  _S2246 = straightThrough(material_31);
        through_3 = _S2246;
    }
    else
    {
        through_3 = make_float3 (0.0f);
    }
    CoatFrame _S2247 = coatFrame(material_31, n_18);
    bool _S2248 = (_S2247.ior) > 0.0f;
    if(_S2248)
    {
        float _S2249 = fresnel((F32_abs((dot_0(_S2247.normal, toward_1)))), 1.0f, _S2247.ior);
        float3  _S2250 = mix_0(make_float3 (1.0f), make_float3 (1.0f - _S2249) * material_31.coat_tint, material_31.coat);
        float3  through_4 = through_3 * _S2250;
        through_3 = through_4;
    }
    return through_3 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ float rayLight(FKLight light_4, float4  a_12, float4  b_12, FKRay ray_4, float max_len_1)
{
    float3  _S2251 = float3 {a_12.x, a_12.y, a_12.z};
    float _S2252 = dot_0(_S2251, _S2251);
    bool _S2253 = !(_S2252 > 0.0f);
    if(_S2253)
    {
        FKRay _S2254 = ray_4;
        float _S2255 = raySphere_0(light_4.position, light_4.variance, &_S2254, max_len_1);
        return _S2255;
    }
    float3  _S2256 = float3 {b_12.x, b_12.y, b_12.z};
    float3  _S2257 = cross_0(_S2251, _S2256);
    float _S2258 = dot_0(ray_4.unit_direction, _S2257);
    bool _S2259 = !(_S2258 > 0.0f);
    if(_S2259)
    {
        return 4.294967296e+09f;
    }
    float _S2260 = dot_0(light_4.position - ray_4.origin, _S2257) / _S2258;
    bool _S2261 = _S2260 > 0.0000152587890625f;
    bool _S2262;
    if(_S2261)
    {
        _S2262 = _S2260 < max_len_1;
    }
    else
    {
        _S2262 = false;
    }
    bool _S2263 = !_S2262;
    if(_S2263)
    {
        return 4.294967296e+09f;
    }
    float3  _S2264 = ray_4.origin + make_float3 (_S2260) * ray_4.unit_direction - light_4.position;
    float _S2265 = dot_0(_S2264, _S2251) / _S2252;
    float _S2266 = dot_0(_S2264, _S2256) / dot_0(_S2256, _S2256);
    float2  _S2267 = make_float2 (_S2265, _S2266);
    float _S2268 = (F32_max((_S2265 * _S2265), (_S2266 * _S2266)));
    float _S2269 = dot_1(_S2267, _S2267);
    bool _S2270 = (a_12.w) > 0.0f;
    float _S2271 = _slang_select(_S2270, _S2269,_S2268);
    bool _S2272 = _S2271 <= 1.0f;
    float _S2273 = _slang_select(_S2272, _S2260,4.294967296e+09f);
    return _S2273;
}

__device__ Shift walk_hook(Domain dom_9, Reservoir r_9, bool replay_3, float scale_5, Selection * sel_9)
{
    Domain _S2274 = dom_9;
    Reservoir _S2275 = r_9;
    Shift _S2276 = walk_0(&_S2274, &_S2275, replay_3, scale_5, sel_9);
    return _S2276;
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
        uint _S2277 = size_1 - 1U;
        uint _S2278 = (x_27 + size_1 / 2U) & _S2277;
        bool _S2279 = i_28 < 2U;
        uint _S2280 = _slang_select(_S2279, x_27,_S2278);
        uint l_5 = _S2280;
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
            uint _S2281 = hash(((r_10 ^ (t_17 << 16U)) ^ (k_4 << 28U)) ^ ((i_28 & 1U) << 31U));
            uint _S2282 = l_5 ^ (_S2281 & _S2277);
            uint k_5 = k_4 + 1U;
            l_5 = r_10;
            r_10 = _S2282;
            k_4 = k_5;
        }
        uint _S2283 = l_5 + r_10 * size_1;
        uint _S2284 = size_1 * size_1;
        uint _S2285;
        if(_S2284 >= 65536U)
        {
            uint _S2286 = _S2283 / (_S2284 / 65536U);
            _S2285 = _S2286;
        }
        else
        {
            uint _S2287 = 65536U / _S2284;
            _S2285 = _S2283 * _S2287;
        }
        ranks_0[i_28] = _S2285;
        uint i_29 = i_28 + 1U;
        i_28 = i_29;
    }
    bool _S2288 = (ranks_0[int(0)]) == 65535U;
    bool _S2289;
    if(_S2288)
    {
        _S2289 = (ranks_0[int(1)]) == 65535U;
    }
    else
    {
        _S2289 = false;
    }
    bool _S2290 = (ranks_0[int(2)]) == 65535U;
    bool _S2291;
    if(_S2290)
    {
        _S2291 = (ranks_0[int(3)]) == 65535U;
    }
    else
    {
        _S2291 = false;
    }
    if(_S2289)
    {
        _S2289 = (ranks_0[int(3)]) != 65535U;
    }
    else
    {
        _S2289 = false;
    }
    if(_S2289)
    {
        _S2289 = true;
    }
    else
    {
        if(_S2291)
        {
            _S2289 = (ranks_0[int(1)]) != 65535U;
        }
        else
        {
            _S2289 = false;
        }
    }
    uint _S2292 = ranks_0[int(0)];
    uint _S2293 = ranks_0[int(1)];
    uint _S2294 = ranks_0[int(3)];
    uint _S2295 = _slang_select(_S2289, _S2294,_S2293);
    return _S2292 | (_S2295 << 16U);
}

__device__ uint3  noiseBlock(uint sweep_0, uint colour_0, uint block_0, uint size_2)
{
    uint _S2296 = hash(sweep_0 * 7919U + 1U);
    uint _S2297 = size_2 / 16U;
    uint _S2298 = block_0 % _S2297;
    uint _S2299 = block_0 / _S2297;
    uint _S2300 = _S2299 % _S2297;
    uint _S2301 = block_0 / (_S2297 * _S2297);
    uint3  _S2302 = make_uint3 (_S2298, _S2300, _S2301);
    uint3  _S2303 = make_uint3 (colour_0 & 1U, (colour_0 >> 1U) & 1U, colour_0 >> 2U);
    return _S2302 * make_uint3 (16U) + _S2303 * make_uint3 (8U) + make_uint3 (_S2296 & 7U, (_S2296 >> 3U) & 7U, (_S2296 >> 6U) & 7U);
}

#undef Matrix
