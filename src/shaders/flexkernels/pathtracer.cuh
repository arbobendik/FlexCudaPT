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

static __device__ Domain Domain_x24init_0(float3  x0_0, float3  x1_0, FKHit * hit_0, float width_0, float spread_0)
{
    Domain _S47;
    (&_S47)->x0 = x0_0;
    (&_S47)->x1 = x1_0;
    (&_S47)->hit = *hit_0;
    (&_S47)->width = width_0;
    (&_S47)->spread = spread_0;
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
    FKHit _S65 = Hit_x24init_0(make_float2 (0.0f), 0U, 0U, 0U, 0.0f);
    Domain _S66 = Domain_x24init_0(_S64, _S64, &_S65, 0.0f, 0.0f);
    Domain own_0 = _S66;
    bool _S67 = ((&job_1->r)->w) > 0.0f;
    if(_S67)
    {
        bool _S68 = (fcptPreviousScenes());
        if(_S68)
        {
            _S51 = true;
        }
        else
        {
            bool _S69 = (fcptStoredDomainInitial((p_2), ((&job_1->r)->seed), (&own_0)));
            if(_S69)
            {
                Domain _S70 = job_1->dom;
                Domain _S71 = own_0;
                bool _S72 = sameDomain_0(&_S70, &_S71);
                _S51 = _S72;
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
    float2  _S73 = (fcptPixelOf((position_0), (previous_0)));
    return _S73;
}

static __device__ bool previousValid_0(int2  q_1)
{
    bool _S74 = all_0(q_1 >= make_int2 (int(0)));
    bool _S75;
    if(_S74)
    {
        uint2  _S76 = (fcptRenderSize());
        int2  _S77 = make_int2 ((int)_S76.x, (int)_S76.y);
        _S75 = all_0(q_1 < _S77);
    }
    else
    {
        _S75 = false;
    }
    if(_S75)
    {
        uint4  _S78 = (fcptReservoirPrevious((q_1), (0U)));
        _S75 = (U32_asfloat((_S78.w))) > 0.0f;
    }
    else
    {
        _S75 = false;
    }
    return _S75;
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
    bool _S79 = previousValid_0(p_3);
    bool _S80;
    if(_S79)
    {
        Domain _S81 = (fcptPreviousDomain((p_3), (seed_0)));
        Domain _S82 = _S81;
        bool _S83 = sameDomain_0(&_S82, dom_2);
        _S80 = _S83;
    }
    else
    {
        _S80 = false;
    }
    if(_S80)
    {
        return p_3;
    }
    uint _S84 = (&dom_2->hit)->instance_index;
    bool _S85 = ((&dom_2->hit)->instance_index) == 4294967295U;
    if(_S85)
    {
        return make_int2 (int(-1));
    }
    float3  _S86 = dom_2->x1;
    float2  _S87 = pixelOf_0(dom_2->x1, true);
    float2  _S88 = floor_0(_S87);
    int2  _S89 = make_int2 ((int)_S88.x, (int)_S88.y);
    bool _S90 = previousValid_0(_S89);
    bool _S91 = !_S90;
    if(_S91)
    {
        return make_int2 (int(-1));
    }
    uint4  _S92 = (fcptReservoirPrevious((_S89), (0U)));
    Domain _S93 = (fcptPreviousDomain((_S89), (_S92.x)));
    bool _S94 = (_S93.hit.instance_index) == _S84;
    if(_S94)
    {
        float _S95 = distance_1(_S93.x1, _S86);
        float _S96 = (&dom_2->hit)->distance * 8.0f;
        uint2  _S97 = (fcptRenderSize());
        _S80 = _S95 <= (_S96 / float(_S97.x));
    }
    else
    {
        _S80 = false;
    }
    if(_S80)
    {
        return _S89;
    }
    int2  _S98 = p_3 + _S89;
    float2  _S99 = make_float2 ((float)_S98.x, (float)_S98.y);
    float2  _S100 = _S99 + make_float2 (1.0f);
    float2  _S101 = pixelOf_0(_S93.x1, false);
    float2  _S102 = floor_0(_S100 - _S101);
    int2  _S103 = make_int2 ((int)_S102.x, (int)_S102.y);
    int2  _S104 = make_int2 (int(-1));
    bool _S105 = previousValid_0(_S103);
    int2  _S106 = _slang_select(_S105, _S103,_S104);
    return _S106;
}

static __device__ Shift temporalShiftAt_0(int2  p_4, int2  q_2, uint t_3)
{
    ShiftJob _S107 = (ShiftJob{});
    ShiftJob job_2 = _S107;
    bool _S108 = temporalJob_0(p_4, q_2, t_3, &job_2, true);
    bool _S109 = !_S108;
    if(_S109)
    {
        return Shift_x24init_0(make_float3 (0.0f), 0.0f);
    }
    Shift _S110;
    if(t_3 == 1U)
    {
        Shift _S111 = (fcptShiftPrevious(((&job_2)->dom), ((&job_2)->r)));
        _S110 = _S111;
    }
    else
    {
        Domain _S112 = (&job_2)->dom;
        Reservoir _S113 = (&job_2)->r;
        Shift _S114 = passShift_0(&_S112, &_S113);
        _S110 = _S114;
    }
    return _S110;
}

static __device__ int2  storedNeighbor_0(int2  p_5)
{
    int2  _S115 = (fcptLoadTemporalNeighbor((p_5)));
    return _S115;
}

static __device__ int2  sampleNeighbor_0(int2  p_6, uint seed_1)
{
    bool _S116 = (fcptSceneUnchanged());
    if(_S116)
    {
        int2  _S117 = make_int2 (int(-1));
        bool _S118 = previousValid_0(p_6);
        int2  _S119 = _slang_select(_S118, p_6,_S117);
        return _S119;
    }
    float3  _S120 = make_float3 (0.0f);
    FKHit _S121 = Hit_x24init_0(make_float2 (0.0f), 0U, 0U, 0U, 0.0f);
    Domain _S122 = Domain_x24init_0(_S120, _S120, &_S121, 0.0f, 0.0f);
    Domain dom_3 = _S122;
    uint2  _S123 = (fcptRenderSize());
    int2  _S124 = make_int2 ((int)_S123.x, (int)_S123.y);
    bool _S125 = any_0(p_6 >= _S124);
    bool _S126;
    if(_S125)
    {
        _S126 = true;
    }
    else
    {
        bool _S127 = (fcptStoredDomainInitial((p_6), (seed_1), (&dom_3)));
        _S126 = !_S127;
    }
    if(_S126)
    {
        return make_int2 (int(-1));
    }
    Domain _S128 = dom_3;
    int2  _S129 = temporalNeighbor_0(p_6, &_S128, seed_1);
    return _S129;
}

static __device__ bool seedDomain_0(int2  p_7, uint seed_2, Domain * dom_4)
{
    bool _S130 = (fcptStoredDomainInitial((p_7), (seed_2), (dom_4)));
    return _S130;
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
    FKRay _S131;
    (&_S131)->origin = origin_0;
    (&_S131)->unit_direction = unit_direction_0;
    return _S131;
}

static __device__ float3  skyRadiance_0(float3  origin_1, FKSurface * surface_0, bool is_inside_1, float3  dir_1, ShadowContext * context_0, uint random_state_0)
{
    bool _S132 = wrongSide_0(is_inside_1, false, dir_1, surface_0->geometry_n);
    bool _S133 = is_inside_1 != _S132;
    float _S134 = surface_0->geometry_offset;
    float3  _S135 = surface_0->smooth_n;
    float3  _S136 = - surface_0->smooth_n;
    float3  _S137 = _slang_select(_S133, _S136,_S135);
    FKRay _S138 = Ray_x24init_0(origin_1 + make_float3 (_S134) * _S137, dir_1);
    bool _S139 = (dot_0(context_0->side, dir_1)) > 0.0f;
    bool _S140 = (fcptWorldReadsPath());
    float3  _S141;
    if(_S140)
    {
        _S141 = make_float3 (1.0f);
    }
    else
    {
        float3  _S142 = (fcptEnvMapSample((dir_1), (0U), (3U)));
        _S141 = _S142;
    }
    float3  _S143 = context_0->extinction_behind;
    float3  _S144 = context_0->extinction_front;
    float3  _S145 = _slang_select(_S139, _S144,_S143);
    uint _S146 = context_0->fillings.x;
    uint _S147 = context_0->fillings.y;
    uint _S148 = _slang_select(_S139, _S147,_S146);
    uint _S149 = context_0->depth;
    uint _S150 = context_0->lobe;
    bool _S151 = context_0->surface;
    bool _S152;
    if(_S151)
    {
        _S152 = !context_0->fiber;
    }
    else
    {
        _S152 = false;
    }
    float _S153 = context_0->length;
    float _S154 = context_0->width;
    FKHit _S155 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    float3  _S156 = (fcptShadowTransmittanceIn((_S138), (4.294967296e+09f), (_S145), (_S148), (random_state_0), (_S149), (_S150), (_S152), (_S153), (_S154), (_S155), (_S155)));
    return _S141 * _S156;
}

static __device__ uint searchCDF_0(uint2  start_2, uint2  step_0, uint count_0, float u_0)
{
    uint _S157 = count_0 - 1U;
    uint low_0 = 0U;
    uint high_0 = _S157;
    for(;;)
    {
        if(low_0 < high_0)
        {
        }
        else
        {
            break;
        }
        uint _S158 = (low_0 + high_0) / 2U;
        float4  _S159 = (fcptEnvironmentCdf((start_2 + step_0 * make_uint2 (_S158))));
        bool _S160 = (_S159.x) > u_0;
        if(_S160)
        {
            high_0 = _S158;
        }
        else
        {
            uint _S161 = _S158 + 1U;
            low_0 = _S161;
        }
    }
    return low_0;
}

static __device__ float3  skyFrame_0(float3  dir_2)
{
    float3  _S162 = make_float3 (- dir_2.x, dir_2.z, dir_2.y);
    bool _S163 = ((true));
    float3  _S164 = _slang_select(_S163, _S162,dir_2);
    return _S164;
}

__device__ float shadowLength(float3  shadow_0)
{
    return length_0(shadow_0) * 0.99989998340606689f;
}

static __device__ float3  lightTransmittance_0(float3  origin_2, float3  smooth_n_0, float geometry_offset_0, float3  light_dir_0, ShadowContext * context_1, uint random_state_1, FKHit * light_0)
{
    float3  _S165 = ((((light_dir_0)) * make_float3(rnorm3df(((light_dir_0)).x, ((light_dir_0)).y, ((light_dir_0)).z))));
    bool _S166 = (dot_0(smooth_n_0, _S165)) < 0.0f;
    if(_S166)
    {
        return make_float3 (0.0f);
    }
    float3  _S167 = make_float3 (geometry_offset_0) * smooth_n_0;
    float3  _S168 = origin_2 + _S167;
    FKRay _S169 = Ray_x24init_0(_S168, _S165);
    bool _S170 = (dot_0(context_1->side, light_dir_0 + _S167)) > 0.0f;
    float _S171 = shadowLength(light_dir_0);
    float3  _S172 = context_1->extinction_behind;
    float3  _S173 = context_1->extinction_front;
    float3  _S174 = _slang_select(_S170, _S173,_S172);
    uint _S175 = context_1->fillings.x;
    uint _S176 = context_1->fillings.y;
    uint _S177 = _slang_select(_S170, _S176,_S175);
    uint _S178 = context_1->depth;
    uint _S179 = context_1->lobe;
    bool _S180 = context_1->surface;
    bool _S181;
    if(_S180)
    {
        _S181 = !context_1->fiber;
    }
    else
    {
        _S181 = false;
    }
    float _S182 = context_1->length;
    float _S183 = context_1->width;
    FKHit _S184;
    if(context_1->fiber)
    {
        _S184 = context_1->own;
    }
    else
    {
        _S184 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    }
    float3  _S185 = (fcptShadowTransmittanceIn((_S169), (_S171), (_S174), (_S177), (random_state_1), (_S178), (_S179), (_S181), (_S182), (_S183), (_S184), (*light_0)));
    return _S185;
}

__device__ float sine(float c_0)
{
    return (F32_sqrt(((F32_max((1.0f - c_0 * c_0), (0.0f))))));
}

__device__ float cosSubClamped(float sin_a_0, float cos_a_0, float sin_b_0, float cos_b_0)
{
    float _S186 = cos_a_0 * cos_b_0 + sin_a_0 * sin_b_0;
    bool _S187 = cos_a_0 > cos_b_0;
    float _S188 = _slang_select(_S187, 1.0f,_S186);
    return _S188;
}

__device__ float importance(LightNode node_0, float3  p_8, float3  normal_0)
{
    float3  _S189 = (node_0.low + node_0.high) * make_float3 (0.5f);
    float3  _S190 = node_0.high - node_0.low;
    float3  _S191 = p_8 - _S189;
    float3  _S192 = ((((_S191)) * make_float3(rnorm3df(((_S191)).x, ((_S191)).y, ((_S191)).z))));
    float _S193 = dot_0(_S191, _S191);
    float _S194 = dot_0(_S190, _S190) / 4.0f;
    float _S195 = (F32_abs((dot_0(node_0.w, _S192))));
    float _S196 = sine(node_0.cos_theta_o);
    float _S197 = (F32_sqrt(((F32_max((1.0f - _S194 / _S193), (0.0f))))));
    bool _S198 = _S193 < _S194;
    float _S199 = _slang_select(_S198, -1.0f,_S197);
    float _S200 = sine(_S199);
    float _S201 = sine(_S195);
    float _S202 = cosSubClamped(_S201, _S195, _S196, node_0.cos_theta_o);
    float _S203 = sine(_S195);
    float _S204 = _S203 * node_0.cos_theta_o - _S195 * _S196;
    bool _S205 = _S195 > (node_0.cos_theta_o);
    float _S206 = _slang_select(_S205, 0.0f,_S204);
    float _S207 = cosSubClamped(_S206, _S202, _S200, _S199);
    bool _S208 = _S207 <= 0.0f;
    if(_S208)
    {
        return 0.0f;
    }
    float _S209 = - dot_0(_S192, normal_0);
    float _S210 = node_0.phi * _S207 / (F32_max((_S193), (_S194)));
    float _S211 = sine(_S209);
    float _S212 = cosSubClamped(_S211, _S209, _S200, _S199);
    bool _S213 = (dot_0(normal_0, normal_0)) == 0.0f;
    float _S214 = _slang_select(_S213, 1.0f,_S212);
    return (F32_max((_S210 * _S214), (0.0f)));
}

__device__ __forceinline__ float childShare(LightNode first_0, LightNode second_0, float3  p_9, float3  normal_1, uint child_0)
{
    float _S215 = importance(first_0, p_9, normal_1);
    float _S216 = importance(second_0, p_9, normal_1);
    float2  _S217 = make_float2 (_S215, _S216);
    float _S218 = _slang_vector_get_element(_S217, child_0) / (_S215 + _S216);
    bool _S219 = _slang_vector_get_element(_S217, child_0) > 0.0f;
    float _S220 = _slang_select(_S219, _S218,0.0f);
    return _S220;
}

__device__ float sphereDensity(float3  center_0, float radius_0, float3  p_10)
{
    float3  _S221 = center_0 - p_10;
    float _S222 = radius_0 * radius_0 / dot_0(_S221, _S221);
    bool _S223 = _S222 >= 1.0f;
    if(_S223)
    {
        return 0.07957746833562851f;
    }
    return (1.0f + (F32_sqrt((1.0f - _S222)))) / (6.28318548202514648f * _S222);
}

static __device__ float3  cross_0(float3  left_0, float3  right_0)
{
    float _S224 = left_0.y;
    float _S225 = right_0.z;
    float _S226 = left_0.z;
    float _S227 = right_0.y;
    float _S228 = right_0.x;
    float _S229 = left_0.x;
    return make_float3 (_S224 * _S225 - _S226 * _S227, _S226 * _S228 - _S229 * _S225, _S229 * _S227 - _S224 * _S228);
}

__device__ float solidAngle(float probability_0, float3  normal_2, float3  toward_0)
{
    float _S230 = dot_0(toward_0, toward_0);
    return 2.0f * probability_0 * _S230 * (F32_sqrt((_S230))) / (F32_abs((dot_0(normal_2, toward_0))));
}

static __device__ float lightPdf_0(float3  origin_3, float3  smooth_n_1, float3  start_3, uint j_0, float3  light_point_0)
{
    bool _S231 = j_0 == 4294967295U;
    if(_S231)
    {
        return 0.0f;
    }
    uint4  _S232 = (fcptLightTrail((j_0)));
    uint2  _S233 = uint2 {_S232.x, _S232.y};
    uint n_0 = 0U;
    uint2  trail_0 = _S233;
    float probability_1 = 1.0f;
    for(;;)
    {
        uint4  _S234 = (fcptLightNode((n_0)));
        if((_S234.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S235 = (fcptLightSecond((n_0)));
        uint _S236 = n_0 + 1U;
        LightNode _S237 = (fcptLightBounds((_S236)));
        LightNode _S238 = (fcptLightBounds((_S235)));
        uint _S239 = trail_0.x;
        uint _S240 = _S239 & 1U;
        float _S241 = childShare(_S237, _S238, origin_3, smooth_n_1, _S240);
        float probability_2 = probability_1 * _S241;
        bool _S242 = _S240 == 1U;
        uint _S243 = _slang_select(_S242, _S235,_S236);
        uint _S244 = trail_0.y;
        uint2  _S245 = make_uint2 ((_S239 >> 1U) | (_S244 << 31U), _S244 >> 1U);
        n_0 = _S243;
        trail_0 = _S245;
        probability_1 = probability_2;
    }
    bool _S246 = (fcptSlotLeaf((n_0), (j_0)));
    bool _S247 = !_S246;
    bool _S248;
    if(_S247)
    {
        _S248 = true;
    }
    else
    {
        LightNode _S249 = (fcptLightBounds((n_0)));
        float _S250 = importance(_S249, origin_3, smooth_n_1);
        _S248 = !(_S250 > 0.0f);
    }
    if(_S248)
    {
        _S248 = true;
    }
    else
    {
        bool _S251 = (dot_0(smooth_n_1, smooth_n_1)) > 0.0f;
        if(_S251)
        {
            _S248 = !((dot_0(smooth_n_1, light_point_0 - origin_3)) > 0.0f);
        }
        else
        {
            _S248 = false;
        }
    }
    if(_S248)
    {
        return 0.0f;
    }
    uint4  _S252 = (fcptLightNode((n_0)));
    uint _S253 = _S252.x;
    bool _S254 = _S253 == 2U;
    if(_S254)
    {
        _S248 = (_S252.w) == 0U;
    }
    else
    {
        _S248 = false;
    }
    if(_S248)
    {
        FKLight _S255 = (fcptLight((_S252.y)));
        float _S256 = sphereDensity(_S255.position, _S255.variance, start_3);
        return probability_1 * _S256;
    }
    bool _S257 = _S253 != 2U;
    uint triangle_index_1;
    if(_S257)
    {
        uint _S258 = (fcptTriangleOffset((_S252.y)));
        uint _S259 = _S258 + _S252.z;
        triangle_index_1 = _S259;
    }
    else
    {
        triangle_index_1 = 4294967295U;
    }
    Matrix<float, 3, 3>  _S260 = (fcptWorldTriangle((_S252.y), (triangle_index_1)));
    float3  _S261 = cross_0(_S260.rows[int(1)] - _S260.rows[int(0)], _S260.rows[int(2)] - _S260.rows[int(0)]);
    uint _S262 = _S252.w;
    bool _S263 = _S262 == 1U;
    float _S264 = _slang_select(_S263, 8.0f,1.0f);
    bool _S265 = _S262 == 2U;
    float _S266 = _slang_select(_S265, 6.28318548202514648f,_S264);
    float _S267 = solidAngle(probability_1, _S261 * make_float3 (_S266), light_point_0 - start_3);
    return _S267;
}

static __device__ float3  environment_0(float3  dir_3, uint depth_0, uint lobe_0)
{
    uint2  _S268 = (fcptEnvironmentMapSize());
    bool _S269 = all_0(_S268 > make_uint2 (1U));
    if(_S269)
    {
        float3  _S270 = (fcptEnvMapSample((dir_3), (depth_0), (lobe_0)));
        return _S270;
    }
    float3  _S271 = (fcptAmbient());
    return _S271;
}

static __device__ bool environmentMapped_0()
{
    uint2  _S272 = (fcptEnvironmentCdfSize());
    bool _S273 = !all_0(_S272 > make_uint2 (1U));
    if(_S273)
    {
        return false;
    }
    uint2  _S274 = (fcptEnvironmentMapSize());
    return all_0(_S274 > make_uint2 (1U));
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
    uint2  _S275 = (fcptEnvironmentCdfSize());
    uint2  _S276 = _S275 - make_uint2 (1U, 0U);
    float3  _S277 = skyFrame_0(dir_4);
    float2  _S278 = make_float2 ((F32_atan2((- _S277.z), (- _S277.x))) / 6.28318548202514648f + 0.5f, (F32_acos((clamp_0(_S277.y, -1.0f, 1.0f)))) / 3.14159274101257324f);
    float2  _S279 = make_float2 ((float)_S276.x, (float)_S276.y);
    float2  _S280 = _S278 * _S279;
    uint2  _S281 = make_uint2 ((uint)_S280.x, (uint)_S280.y);
    uint2  _S282 = min_0(_S281, _S276 - make_uint2 (1U));
    float4  _S283 = (fcptEnvironmentCdf((_S282)));
    float _S284 = _S283.y;
    uint _S285 = _S276.x;
    float4  _S286 = (fcptEnvironmentCdf((make_uint2 (_S285, _S282.y))));
    float _S287 = _S284 * _S286.y;
    return _S287 * float(_S285 * _S276.y) / (19.73921012878417969f * length_1(float2 {_S277.x, _S277.z}));
}

static __device__ float escapeWeight_0(float pdf_0, float3  dir_5)
{
    bool _S288 = pdf_0 <= 0.0f;
    bool _S289;
    if(_S288)
    {
        _S289 = true;
    }
    else
    {
        bool _S290 = environmentMapped_0();
        _S289 = !_S290;
    }
    if(_S289)
    {
        return 1.0f;
    }
    float _S291 = environmentPdf_0(dir_5);
    return pdf_0 / (pdf_0 + _S291);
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
    uint _S292 = hash(index_0);
    uint _S293 = hash(seed_3 ^ _S292);
    return _S293;
}

__device__ uint2  noiseOffset(uint k_0, uint size_0)
{
    return ((make_uint2 (k_0 * 3242174889U, k_0 * 2447445414U) >> make_uint2 (16U)) * make_uint2 (size_0)) >> make_uint2 (16U);
}

static __device__ uint noiseTexel_0(uint address_0, uint variable_0)
{
    uint _S294 = address_0 >> 22U;
    uint _S295 = _S294 / 32U;
    uint _S296 = (fkBlueNoiseSize());
    uint _S297 = variable_0 & 2147483647U;
    uint _S298 = stream(_S295, _S297);
    uint2  _S299 = make_uint2 (address_0 & 2047U, (address_0 >> 11U) & 2047U);
    uint2  _S300 = noiseOffset(_S297, _S296);
    uint2  _S301 = _S299 + _S300;
    uint2  _S302 = noiseOffset(4096U + _S295, _S296);
    uint2  _S303 = (_S301 + _S302 + make_uint2 (_S298, _S298 >> 16U)) & make_uint2 (_S296 - 1U);
    uint _S304 = (fkBlueNoise((_S303.x), (_S303.y), ((_S294 + ((_S295 * 2654435769U) >> 27U)) % 32U)));
    return _S304;
}

struct Random
{
    uint state;
    float value;
};

static __device__ Random Random_x24init_0(uint state_0, float value_0)
{
    Random _S305;
    (&_S305)->state = state_0;
    (&_S305)->value = value_0;
    return _S305;
}

__device__ Random pcg(uint state_1)
{
    uint _S306 = hash(state_1);
    float value_1 = float(_S306 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S306, value_1);
}

static __device__ float noiseValue_0(uint rank_0)
{
    return (float(rank_0 & 65535U) + 0.5f) / 6.5536e+04f;
}

__device__ __noinline__ float2  drawPair(uint address_1, uint variable_1)
{
    uint _S307 = noiseTexel_0(address_1, variable_1);
    bool _S308 = _S307 == 4294967295U;
    if(_S308)
    {
        uint _S309 = stream(address_1, variable_1);
        Random _S310 = pcg(_S309);
        Random _S311 = pcg(_S310.state);
        return make_float2 (_S310.value, _S311.value);
    }
    float _S312 = noiseValue_0(_S307);
    float _S313 = noiseValue_0(_S307 >> 16U);
    return make_float2 (_S312, _S313);
}

static __device__ SkySample SkySample_x24init_0(float3  dir_6, float3  radiance_0, float3  color_0, uint random_state_2)
{
    SkySample _S314;
    (&_S314)->dir = dir_6;
    (&_S314)->radiance = radiance_0;
    (&_S314)->color = color_0;
    (&_S314)->random_state = random_state_2;
    return _S314;
}

__device__ static const FixedArray<float, 243>  SPECTRAL_PRIMARIES_0 = { {
    0.028201999142766f, 9.99999997475242708e-07f, 0.97179698944091797f, 0.02820000052452087f, 0.0f, 0.97180002927780151f, 0.02819300070405006f, 0.0f, 0.97180700302124023f, 0.0281750001013279f, 0.0f, 0.9718250036239624f, 0.02813299931585789f, 0.0f, 0.97186702489852905f, 0.02804199978709221f, 0.0f, 0.9719579815864563f, 0.02786399982869625f, 0.0f, 0.97213602066040039f, 0.0275299996137619f, 0.0f, 0.9724699854850769f, 0.02692800015211105f, 0.0f, 0.97307199239730835f, 0.02592499926686287f, 0.0f, 0.97407501935958862f, 0.02444599941372871f, 0.0f, 0.97555398941040039f, 0.02258899994194508f, 0.0f, 0.97741097211837769f, 0.02068600058555603f, 0.0f, 0.97931402921676636f, 0.01939599961042404f, 0.0f, 0.98060399293899536f, 0.01972600072622299f, 0.0f, 0.9802740216255188f, 0.02305700071156025f, 0.0f, 0.97694301605224609f, 0.0282990001142025f, 0.00548999989405274f, 0.96621102094650269f, 0.02276800014078617f, 0.04560500010848045f, 0.93162697553634644f, 0.0118180001154542f, 0.11352799832820892f, 0.87465399503707886f, 0.00192399998195469f, 0.20037899911403656f, 0.79769700765609741f, 0.0f, 0.29692500829696655f, 0.70307499170303345f, 0.0f, 0.40064999461174011f, 0.5993499755859375f, 0.0f, 0.50742298364639282f, 0.49257698655128479f, 0.0f, 0.61289197206497192f, 0.38710799813270569f, 0.0f, 0.71311402320861816f, 0.28688600659370422f, 0.0f, 0.8042140007019043f, 0.1957859992980957f, 0.0f, 0.88220900297164917f, 0.11779099702835083f, 0.0f, 0.94313102960586548f, 0.05686900019645691f, 0.0f, 0.98336499929428101f, 0.01663500070571899f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99855601787567139f, 0.00144400005228817f, 0.0f, 0.97892600297927856f, 0.02107400074601173f, 0.03028500080108643f, 0.92923498153686523f, 0.04047999903559685f, 0.10447199642658234f, 0.84615302085876465f, 0.04937500134110451f, 0.21104000508785248f, 0.73897498846054077f, 0.04998499900102615f, 0.33820000290870667f, 0.61719298362731934f, 0.04460699856281281f, 0.47420701384544373f, 0.49019300937652588f, 0.03559999912977219f, 0.60847699642181396f, 0.3664110004901886f, 0.02511199936270714f, 0.73185497522354126f, 0.25317299365997314f, 0.01497200038284063f, 0.83687901496887207f, 0.15642799437046051f, 0.00669299997389317f, 0.91802400350570679f, 0.08053100109100342f, 0.00144499994348735f, 0.97194302082061768f, 0.02805699966847897f, 0.0f, 0.99879997968673706f, 0.00120000005699694f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999701976776123f, 9.99999997475242708e-07f, 1.99999999495048542e-06f, 0.99999499320983887f, 1.99999999495048542e-06f, 3.00000010611256585e-06f, 0.99999302625656128f, 1.99999999495048542e-06f, 4.99999987368937582e-06f, 0.99998897314071655f, 3.99999998990097083e-06f, 7.00000009601353668e-06f, 0.9999840259552002f, 6.00000021222513169e-06f, 0.00000999999974738f, 0.99997901916503906f, 0.0000079999999798f, 0.00001299999985349f, 0.99997401237487793f, 0.00000999999974738f, 0.0000159999999596f, 0.99997299909591675f, 0.00001200000042445f, 0.00001499999962107f, 0.99996697902679443f, 0.00001499999962107f, 0.00001800000063668f, 0.9999690055847168f, 0.00001499999962107f, 0.0000159999999596f, 0.9999619722366333f, 0.00001700000029814f, 0.00002099999983329f
} };
__device__ float upsample(float3  rgb_0, float wavelength_0)
{
    float _S315 = clamp_0((wavelength_0 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S316 = (U32_min((uint(_S315)), (79U)));
    uint _S317 = 3U * _S316;
    float3  _S318 = make_float3 (SPECTRAL_PRIMARIES_0[_S317], SPECTRAL_PRIMARIES_0[_S317 + 1U], SPECTRAL_PRIMARIES_0[_S317 + 2U]);
    float3  _S319 = make_float3 (SPECTRAL_PRIMARIES_0[_S317 + 3U], SPECTRAL_PRIMARIES_0[_S317 + 4U], SPECTRAL_PRIMARIES_0[_S317 + 5U]);
    return dot_0(rgb_0, _S318 + (_S319 - _S318) * make_float3 (_S315 - float(_S316)));
}

__device__ BSDFMaterial atWavelength(BSDFMaterial material_0, float wavelength_1)
{
    BSDFMaterial at_0 = material_0;
    float _S320 = upsample(material_0.albedo, wavelength_1);
    float3  _S321 = make_float3 (_S320);
    (&at_0)->albedo = _S321;
    float _S322 = upsample(material_0.emissive, wavelength_1);
    float3  _S323 = make_float3 (_S322);
    (&at_0)->emissive = _S323;
    float _S324 = upsample(material_0.absorption, wavelength_1);
    float3  _S325 = make_float3 (_S324);
    (&at_0)->absorption = _S325;
    float _S326 = upsample(material_0.specular_tint, wavelength_1);
    float3  _S327 = make_float3 (_S326);
    (&at_0)->specular_tint = _S327;
    float _S328 = upsample(material_0.translucent, wavelength_1);
    float3  _S329 = make_float3 (_S328);
    (&at_0)->translucent = _S329;
    float _S330 = upsample(material_0.sheen, wavelength_1);
    float3  _S331 = make_float3 (_S330);
    (&at_0)->sheen = _S331;
    float _S332 = upsample(material_0.coat_tint, wavelength_1);
    float3  _S333 = make_float3 (_S332);
    (&at_0)->coat_tint = _S333;
    return at_0;
}

__device__ BSDFMaterial pathMaterial(BSDFMaterial material_1, float wavelength_2)
{
    BSDFMaterial _S334;
    if(wavelength_2 > 0.0f)
    {
        BSDFMaterial _S335 = atWavelength(material_1, wavelength_2);
        _S334 = _S335;
    }
    else
    {
        _S334 = material_1;
    }
    return _S334;
}

static __device__ float3  negate_0(float3  x_12)
{
    return - x_12;
}

static __device__ float sign_0(float e_0)
{
    bool _S336 = e_0 < 0.0f;
    float _S337 = _slang_select(_S336, -1.0f,0.0f);
    bool _S338 = e_0 > 0.0f;
    float _S339 = _slang_select(_S338, 1.0f,_S337);
    return _S339;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S340;
    (&_S340)->tangent = tangent_0;
    (&_S340)->alphas = alphas_0;
    return _S340;
}

__device__ float3  tangentToWorld(float3  v_0, float3  n_1)
{
    float3  a_1 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S341 = (F32_abs((dot_0(n_1, a_1)))) > 0.9999847412109375f;
    float3  a_2;
    if(_S341)
    {
        float3  _S342 = make_float3 (1.0f, 0.0f, 0.0f);
        a_2 = _S342;
    }
    else
    {
        a_2 = a_1;
    }
    float3  _S343 = cross_0(n_1, a_2);
    float3  _S344 = ((((_S343)) * make_float3(rnorm3df(((_S343)).x, ((_S343)).y, ((_S343)).z))));
    float3  _S345 = cross_0(n_1, _S344);
    return make_float3 (v_0.x) * _S344 + make_float3 (v_0.y) * n_1 + make_float3 (v_0.z) * _S345;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_2, float3  n_i_0)
{
    float3  _S346;
    float _S347 = material_2.roughness;
    float _S348 = _S347 * _S347;
    bool _S349 = (material_2.anisotropy) == 0.0f;
    bool _S350;
    if(_S349)
    {
        _S350 = true;
    }
    else
    {
        _S350 = !(_S348 > 0.0f);
    }
    if(_S350)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    for(;;)
    {
        float3  _S351 = material_2.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_2.tangent));
        bool _S352 = (dot_0(_S351, _S351)) > 0.0f;
        if(_S352)
        {
            float3  _S353 = ((((_S351)) * make_float3(rnorm3df(((_S351)).x, ((_S351)).y, ((_S351)).z))));
            _S346 = _S353;
            break;
        }
        float3  _S354 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
        float3  _S355 = ((((_S354)) * make_float3(rnorm3df(((_S354)).x, ((_S354)).y, ((_S354)).z))));
        _S346 = _S355;
        break;
    }
    float _S356 = 6.28318548202514648f * material_2.anisotropic_rotation;
    float _S357 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_2.anisotropy))))));
    float _S358 = 1.0f / _S357;
    bool _S359 = (material_2.anisotropy) < 0.0f;
    float _S360 = _slang_select(_S359, _S358,_S357);
    return AnisotropicFrame_x24init_0(_S346 * make_float3 ((F32_cos((_S356)))) + cross_0(n_i_0, _S346) * make_float3 ((F32_sin((_S356)))), make_float2 (_S348 / _S360, _S348 * _S360));
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S361;
    (&_S361)->on = on_0;
    (&_S361)->albedo = albedo_0;
    return _S361;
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
    SheenProfile _S362 = SheenProfile_x24init_0(false, 0.0f);
    float _S363 = rgb_to_greyscale(material_3.sheen);
    bool _S364 = _S363 > 0.0f;
    SheenProfile profile_0;
    if(_S364)
    {
        float _S365 = clamp_0((F32_sqrt(((F32_max((dot_0(n_i_1, v_1)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S366 = (U32_min((uint(_S365)), (22U)));
        float _S367 = (F32_sqrt((0.05000000074505806f)));
        float _S368 = (F32_sqrt((0.00999999977648258f)));
        bool _S369 = (material_3.velvet) > 0.0f;
        float _S370 = _slang_select(_S369, _S368,_S367);
        float _S371 = (clamp_0((F32_sqrt(((F32_max((material_3.sheen_roughness), (0.0f)))))), _S370, 1.0f) - _S370) / (1.0f - _S370) * 23.0f;
        uint _S372 = (U32_min((uint(_S371)), (22U)));
        uint _S373 = _S366 * 24U + _S372;
        float _S374 = _S365 - float(_S366);
        float _S375 = _S371 - float(_S372);
        if(_S369)
        {
            uint _S376 = _S373 + 24U;
            float _S377 = VELVET_ALBEDO_0[_S373] + (VELVET_ALBEDO_0[_S376] - VELVET_ALBEDO_0[_S373]) * _S374;
            uint _S378 = _S373 + 1U;
            float _S379 = VELVET_ALBEDO_0[_S378] + (VELVET_ALBEDO_0[_S376 + 1U] - VELVET_ALBEDO_0[_S378]) * _S374;
            SheenProfile _S380 = SheenProfile_x24init_0(true, _S377 + (_S379 - _S377) * _S375);
            profile_0 = _S380;
        }
        else
        {
            uint _S381 = _S373 + 24U;
            float _S382 = SHEEN_ALBEDO_0[_S373] + (SHEEN_ALBEDO_0[_S381] - SHEEN_ALBEDO_0[_S373]) * _S374;
            uint _S383 = _S373 + 1U;
            float _S384 = SHEEN_ALBEDO_0[_S383] + (SHEEN_ALBEDO_0[_S381 + 1U] - SHEEN_ALBEDO_0[_S383]) * _S374;
            SheenProfile _S385 = SheenProfile_x24init_0(true, (F32_exp((_S382 + (_S384 - _S382) * _S375))));
            profile_0 = _S385;
        }
    }
    else
    {
        profile_0 = _S362;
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
    CoatFrame _S386;
    (&_S386)->normal = normal_3;
    (&_S386)->alpha = alpha_0;
    (&_S386)->ior = ior_0;
    return _S386;
}

__device__ __forceinline__ CoatFrame coatFrame(BSDFMaterial material_4, float3  n_2)
{
    CoatFrame _S387 = CoatFrame_x24init_0(make_float3 (0.0f), 0.0f, 0.0f);
    bool _S388 = (material_4.coat) > 0.0f;
    CoatFrame frame_0;
    if(_S388)
    {
        float3  _S389 = material_4.coat_normal;
        bool _S390 = (dot_0(_S389, _S389)) > 0.0f;
        float3  n_c_0;
        if(_S390)
        {
            float3  _S391 = material_4.coat_normal;
            float3  _S392 = ((((_S391)) * make_float3(rnorm3df(((_S391)).x, ((_S391)).y, ((_S391)).z))));
            n_c_0 = _S392;
        }
        else
        {
            n_c_0 = n_2;
        }
        float _S393 = sign_0(dot_0(n_c_0, n_2));
        float _S394 = material_4.coat_roughness;
        CoatFrame _S395 = CoatFrame_x24init_0(n_c_0 * make_float3 (_S393), _S394 * _S394, (F32_max((material_4.coat_ior), (1.00999999046325684f))));
        frame_0 = _S395;
    }
    else
    {
        frame_0 = _S387;
    }
    return frame_0;
}

__device__ __forceinline__ float3  coatSeries(CoatFrame coat_frame_0, BSDFMaterial material_5)
{
    float3  _S396 = make_float3 (0.0f);
    bool _S397 = (coat_frame_0.ior) > 0.0f;
    float3  series_0;
    if(_S397)
    {
        float _S398 = coat_frame_0.ior * coat_frame_0.ior;
        float _S399 = _S398 * _S398;
        float _S400 = coat_frame_0.ior - 1.0f;
        float _S401 = coat_frame_0.ior + 1.0f;
        float _S402 = _S398 - 1.0f;
        float _S403 = _S398 + 1.0f;
        float _S404 = _S399 - 1.0f;
        float _S405 = _S403 * _S404;
        float _S406 = 0.5f + _S400 * (3.0f * coat_frame_0.ior + 1.0f) / (6.0f * _S401 * _S401) + _S398 * _S402 * _S402 / (_S403 * _S403 * _S403) * (F32_log((_S400 / _S401))) - 2.0f * _S398 * coat_frame_0.ior * (_S398 + 2.0f * coat_frame_0.ior - 1.0f) / _S405 + 8.0f * _S399 * (_S399 + 1.0f) / (_S405 * _S404) * (F32_log((coat_frame_0.ior)));
        float _S407 = 1.0f - (1.0f - _S406) / _S398;
        float3  _S408 = material_5.coat_tint;
        float3  _S409 = _S408 * _S408 * make_float3 (1.0f - _S407) / (make_float3 (1.0f) - material_5.albedo * make_float3 (_S407));
        series_0 = _S409;
    }
    else
    {
        series_0 = _S396;
    }
    return series_0;
}

__device__ __forceinline__ float3  reflectedHalf(float3  in_dir_0, float3  out_dir_0)
{
    float3  _S410 = negate_0(in_dir_0);
    float3  _S411 = _S410 + out_dir_0;
    float3  _S412 = ((((_S411)) * make_float3(rnorm3df(((_S411)).x, ((_S411)).y, ((_S411)).z))));
    return _S412;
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
    float _S413 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S414 = eta_i_0 / eta_o_0 * _S413;
    bool _S415 = _S414 < 1.0f;
    float kr_0;
    if(_S415)
    {
        float _S416 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S414 * _S414))))));
        bool _S417 = eta_i_0 == eta_o_0;
        float _S418 = _slang_select(_S417, cos_theta_0,_S416);
        float _S419 = eta_o_0 * cos_theta_0;
        float _S420 = eta_i_0 * _S418;
        float _S421 = (_S419 - _S420) / (_S419 + _S420);
        float _S422 = eta_i_0 * cos_theta_0;
        float _S423 = eta_o_0 * _S418;
        float _S424 = (_S422 - _S423) / (_S422 + _S423);
        float _S425 = (_S421 * _S421 + _S424 * _S424) / 2.0f;
        kr_0 = _S425;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

static __device__ float3  refract_0(float3  i_6, float3  n_3, float eta_0)
{
    float _S426 = dot_0(n_3, i_6);
    float _S427 = 1.0f - eta_0 * eta_0 * (1.0f - _S426 * _S426);
    if(_S427 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_6 - make_float3 (eta_0 * _S426 + (F32_sqrt((_S427)))) * n_3;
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
    float _S428 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S428 / (_S428 + length_0(make_float3 (alphas_1.x * w_1.x, alphas_1.y * w_1.y, _S428)));
}

__device__ float smithG1(float alpha_1, float n_dot_x_0)
{
    bool _S429 = !(alpha_1 > 0.0f);
    if(_S429)
    {
        return 1.0f;
    }
    float _S430 = alpha_1 * alpha_1;
    return 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S430 + (1.0f - _S430) * n_dot_x_0 * n_dot_x_0))));
}

__device__ float maskingG1(float3  l_0, float3  n_i_2, float side_0, float alpha_2, AnisotropicFrame frame_1)
{
    bool _S431 = (frame_1.alphas.x) > 0.0f;
    if(_S431)
    {
        float3  _S432 = anisotropicLocal(l_0, frame_1.tangent, n_i_2 * make_float3 (side_0));
        float _S433 = anisotropicG1(_S432, frame_1.alphas);
        return _S433;
    }
    float _S434 = smithG1(alpha_2, (F32_max((side_0 * dot_0(n_i_2, l_0)), (0.0f))));
    return _S434;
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
    HalfTerms_0 _S435;
    (&_S435)->v_dot_h_0 = v_dot_h_1;
    (&_S435)->refracted_1 = refracted_2;
    (&_S435)->F_dielectric_0 = F_dielectric_1;
    (&_S435)->G1_l_0 = G1_l_1;
    return _S435;
}

struct CoatLayer_0
{
    float3  coat_0;
    float3  up_0;
    float3  through_0;
};

static __device__ CoatLayer_0 CoatLayer_x24init_0(float3  coat_1, float3  up_1, float3  through_1)
{
    CoatLayer_0 _S436;
    (&_S436)->coat_0 = coat_1;
    (&_S436)->up_0 = up_1;
    (&_S436)->through_0 = through_1;
    return _S436;
}

__device__ __forceinline__ float coatFresnel(float3  in_dir_1, float3  v_2, float3  coat_h_0, CoatFrame coat_frame_1, float eta_i_1, bool behind_0)
{
    float _S437 = dot_0(coat_frame_1.normal, reflect_0(in_dir_1, coat_h_0));
    float _S438 = (F32_abs((dot_0(v_2, coat_h_0))));
    float _S439 = eta_i_1 / coat_frame_1.ior * (F32_sqrt(((F32_max((1.0f - _S438 * _S438), (0.0f))))));
    float _S440 = (F32_sqrt(((F32_max((1.0f - _S439 * _S439), (0.0f))))));
    float _S441 = _slang_select(behind_0, _S440,_S438);
    float _S442 = _slang_select(behind_0, coat_frame_1.ior,1.0f);
    float _S443 = _slang_select(behind_0, 1.0f,coat_frame_1.ior);
    float _S444 = fresnel(_S441, _S442, _S443);
    float _S445 = smithG1(coat_frame_1.alpha, _S437);
    float _S446 = _S444 * _S445;
    bool _S447 = _S437 > 0.0f;
    float _S448 = _slang_select(_S447, _S446,0.0f);
    return _S448;
}

static __device__ float3  mix_0(float3  e1_0, float3  e2_0, float e3_0)
{
    return e1_0 * make_float3 (1.0f - e3_0) + e2_0 * make_float3 (e3_0);
}

static __device__ Weights Weights_x24init_0(float v_dot_h_2, float3  refracted_3, float3  F_0, float reflect_weight_0, float3  diffuse_weight_0, float3  refract_weight_0, float p_diffuse_0, float p_reflect_0, float p_refract_0, float p_sheen_velvet_0, float p_toon_0, float3  sheen_0, float3  toon_0, float3  coat_2, float p_coat_0, float translucent_share_0)
{
    Weights _S449;
    (&_S449)->v_dot_h = v_dot_h_2;
    (&_S449)->refracted = refracted_3;
    (&_S449)->F = F_0;
    (&_S449)->reflect_weight = reflect_weight_0;
    (&_S449)->diffuse_weight = diffuse_weight_0;
    (&_S449)->refract_weight = refract_weight_0;
    (&_S449)->p_diffuse = p_diffuse_0;
    (&_S449)->p_reflect = p_reflect_0;
    (&_S449)->p_refract = p_refract_0;
    (&_S449)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S449)->p_toon = p_toon_0;
    (&_S449)->sheen = sheen_0;
    (&_S449)->toon = toon_0;
    (&_S449)->coat = coat_2;
    (&_S449)->p_coat = p_coat_0;
    (&_S449)->translucent_share = translucent_share_0;
    return _S449;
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
    float _S450 = rgb_to_greyscale(material_6.translucent);
    float _S451 = rgb_to_greyscale(material_6.albedo);
    float _S452 = _S450 / (_S451 + _S450);
    bool _S453 = _S450 > 0.0f;
    float _S454 = _slang_select(_S453, _S452,0.0f);
    return _S454;
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_2, float3  v_3, float3  n_i_3, float3  h_0, float3  coat_h_1, float3  ggx_n_0, float3  coat_n_0, AnisotropicFrame frame_2, SheenProfile sheen_profile_0, CoatFrame coat_frame_2, float3  coat_series_0, BSDFMaterial material_7, float eta_i_2, float eta_o_1)
{
    float _S455 = (F32_min(((F32_sqrt((material_7.specular_level))) * (F32_abs((eta_i_2 - eta_o_1))) / (eta_i_2 + eta_o_1)), (0.9999847412109375f)));
    float _S456 = _S455 * _S455;
    float _S457 = (1.0f + _S455) / (1.0f - _S455);
    float3  _S458 = make_float3 (1.0f);
    float3  _S459 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  scale_1;
    if(sheen_profile_0.on)
    {
        float _S460 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S461 = make_float3 (1.0f) - material_7.sheen * make_float3 (_S460);
        float _S462 = rgb_to_greyscale(material_7.sheen);
        float _S463 = _S462 * _S460;
        float3  _S464 = material_7.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S463;
        sheen_1 = _S464;
        scale_1 = _S461;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S459;
        scale_1 = _S458;
    }
    float _S465 = (F32_abs((material_7.toon.x)));
    bool _S466 = _S465 > 0.0f;
    float toon_component_0;
    float3  toon_1;
    if(_S466)
    {
        float _S467 = (F32_min((_S465), (1.0f)));
        float3  scale_2 = scale_1 * make_float3 (1.0f - _S467);
        float _S468 = rgb_to_greyscale(material_7.albedo);
        float _S469 = _S467 * _S468;
        float3  _S470 = make_float3 (_S467) * material_7.albedo;
        toon_component_0 = _S469;
        toon_1 = _S470;
        scale_1 = scale_2;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S459;
    }
    bool _S471 = (material_7.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S471)
    {
        float _S472 = frame_2.alphas.x;
        float _S473 = (F32_sqrt(((F32_min((_S472), (frame_2.alphas.y))))));
        bool _S474 = _S472 > 0.0f;
        float _S475 = _slang_select(_S474, _S473,material_7.roughness);
        float _S476 = _S475 * _S475;
        float _S477 = (F32_pow((_S476), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S476) / (1.0f + 1.28094995021820068f * _S476);
        bool _S478 = _S476 > 0.0f;
        float _S479 = _slang_select(_S478, _S477,0.0f);
        float _S480 = clamp_0(dot_0(n_i_3, v_3), 0.0f, 1.0f);
        float _S481 = _S476 * _S475;
        float _S482 = (F32_min((1.00064504146575928f - _S475 * (0.00375499995425344f + _S480 * (-0.04133399948477745f + _S480 * (-0.90938502550125122f + _S480 * 0.35275399684906006f))) - _S476 * (0.27602800726890564f + _S480 * (1.27023398876190186f + _S480 * 0.04740000143647194f)) - _S481 * (0.31452900171279907f - _S480 * 0.34830701351165771f) + _S481 * _S475 * 0.27229699492454529f), (1.0f)));
        float3  _S483 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - material_7.albedo * make_float3 (_S479)), make_float3 (1.0f / (F32_max((_S482), (0.0000152587890625f)))));
        rebounce_0 = _S483;
    }
    else
    {
        rebounce_0 = _S458;
    }
    float _S484 = dot_0(h_0, v_3);
    float _S485 = (F32_abs((_S484)));
    bool _S486 = eta_i_2 > eta_o_1;
    float _S487 = _slang_select(_S486, _S457,1.0f);
    float _S488 = _slang_select(_S486, 1.0f,_S457);
    float _S489 = fresnel(_S485, _S487, _S488);
    float _S490 = eta_i_2 * eta_i_2;
    float _S491 = eta_o_1 * eta_o_1;
    bool _S492 = (_S490 * (1.0f - _S484 * _S484)) >= _S491;
    float3  _S493 = material_7.specular_tint * make_float3 (_S456);
    float3  _S494 = make_float3 (1.0f) - _S493;
    float _S495 = 1.0f - _S456;
    float3  _S496 = _S493 + _S494 * make_float3 (_S489 - _S456) / make_float3 (_S495);
    float3  _S497 = _slang_select(_S492, _S458,_S496);
    bool _S498 = (material_7.transmission) > 0.0f;
    bool _S499;
    if(_S498)
    {
        _S499 = !_S492;
    }
    else
    {
        _S499 = false;
    }
    float3  refracted_4;
    if(_S499)
    {
        float _S500 = eta_i_2 / eta_o_1;
        float3  _S501 = refract_0(in_dir_2, h_0, _S500);
        float3  _S502 = ((((_S501)) * make_float3(rnorm3df(((_S501)).x, ((_S501)).y, ((_S501)).z))));
        refracted_4 = _S502;
    }
    else
    {
        refracted_4 = _S459;
    }
    float _S503 = 1.0f - material_7.metallic;
    float _S504 = (1.0f - material_7.transmission) * _S503;
    bool _S505 = _S504 > 0.0f;
    float G1_l_2;
    if(_S505)
    {
        float _S506 = material_7.roughness;
        float _S507 = maskingG1(reflect_0(in_dir_2, h_0), n_i_3, 1.0f, _S506 * _S506, frame_2);
        G1_l_2 = _S507;
    }
    else
    {
        G1_l_2 = 0.0f;
    }
    HalfTerms_0 _S508 = HalfTerms_x24init_0(_S484, refracted_4, _S497, G1_l_2);
    CoatLayer_0 _S509 = CoatLayer_x24init_0(_S459, _S458, _S458);
    bool _S510 = (dot_0(coat_h_1, coat_h_1)) > 0.0f;
    CoatLayer_0 layer_0;
    if(_S510)
    {
        float _S511 = coatFresnel(in_dir_2, v_3, coat_h_1, coat_frame_2, eta_i_2, _S486);
        float _S512 = material_7.coat * _S511;
        float3  _S513 = material_7.coat_tint;
        float3  _S514 = _S513 * _S513;
        float3  _S515 = _slang_select(_S486, _S514,_S458);
        float3  _S516 = make_float3 (_S512) * _S515;
        float _S517 = 1.0f - _S511;
        bool _S518 = !_S486;
        float3  _S519 = _slang_select(_S518, coat_series_0,_S458);
        float3  _S520 = mix_0(_S458, make_float3 (_S517) * _S519, material_7.coat);
        float3  _S521 = mix_0(_S458, make_float3 (_S517) * material_7.coat_tint, material_7.coat);
        CoatLayer_0 _S522 = CoatLayer_x24init_0(_S516, _S520, _S521);
        layer_0 = _S522;
    }
    else
    {
        layer_0 = _S509;
    }
    float3  _S523 = scale_1 * layer_0.coat_0;
    float _S524 = rgb_to_greyscale(_S523);
    float3  _S525 = material_7.albedo * rebounce_0;
    float3  _S526 = mix_0(_S508.F_dielectric_0, _S525, material_7.metallic);
    CoatLayer_0 _S527 = layer_0;
    float3  F_1 = _S526 * scale_1 * layer_0.up_0;
    float _S528 = rgb_to_greyscale(F_1);
    float3  _S529 = make_float3 (_S504) * (make_float3 (1.0f) - _S508.F_dielectric_0 * make_float3 (_S508.G1_l_0)) * scale_1;
    float3  _S530 = _S529 * _S527.up_0;
    float _S531 = material_7.transmission * _S503;
    float3  _S532 = make_float3 (_S531) * (make_float3 (1.0f) - _S508.F_dielectric_0) * scale_1;
    CoatLayer_0 _S533 = layer_0;
    float3  _S534 = _S532 * layer_0.through_0;
    float _S535 = (F32_max((_S528), (0.0f)));
    float _S536 = rgb_to_greyscale(_S530);
    float _S537 = (F32_max((_S536), (0.0f)));
    float _S538 = rgb_to_greyscale(_S534);
    float _S539 = length_0(_S508.refracted_1);
    float _S540 = sign_0(_S539);
    float _S541 = (F32_max((_S538 * _S540), (0.0f)));
    float _S542 = _S535 + _S537 + _S541 + toon_component_0 + _S524;
    float _S543 = (F32_min((sheen_component_0), (1.0f)));
    bool _S544 = sheen_component_0 > 0.0f;
    if(_S544)
    {
        _S499 = !(_S542 > 0.0f);
    }
    else
    {
        _S499 = false;
    }
    float _S545 = _slang_select(_S499, 1.0f,_S543);
    float _S546 = (1.0f - _S545) / (F32_max((_S542), (0.0000152587890625f)));
    float _S547 = _S537 * _S546;
    float _S548 = _S535 * _S546;
    float _S549 = _S541 * _S546;
    Weights _S550 = Weights_x24init_0(_S508.v_dot_h_0, _S508.refracted_1, F_1, 1.0f, _S530, _S534, _S547, _S548, _S549, _S545, toon_component_0 * _S546, sheen_1, toon_1, _S523, _S524 * _S546, 0.0f);
    bool _S551 = any_1(ggx_n_0 != h_0);
    Weights leaving_0;
    if(_S551)
    {
        float _S552 = dot_0(ggx_n_0, v_3);
        float _S553 = (F32_abs((_S552)));
        float _S554 = _slang_select(_S486, _S457,1.0f);
        float _S555 = _slang_select(_S486, 1.0f,_S457);
        float _S556 = fresnel(_S553, _S554, _S555);
        bool _S557 = (_S490 * (1.0f - _S552 * _S552)) >= _S491;
        float3  _S558 = _S493 + _S494 * make_float3 (_S556 - _S456) / make_float3 (_S495);
        float3  _S559 = _slang_select(_S557, _S458,_S558);
        if(_S498)
        {
            _S499 = !_S557;
        }
        else
        {
            _S499 = false;
        }
        if(_S499)
        {
            float _S560 = eta_i_2 / eta_o_1;
            float3  _S561 = refract_0(in_dir_2, ggx_n_0, _S560);
            float3  _S562 = ((((_S561)) * make_float3(rnorm3df(((_S561)).x, ((_S561)).y, ((_S561)).z))));
            refracted_4 = _S562;
        }
        else
        {
            refracted_4 = _S459;
        }
        if(_S505)
        {
            float _S563 = material_7.roughness;
            float _S564 = maskingG1(reflect_0(in_dir_2, ggx_n_0), n_i_3, 1.0f, _S563 * _S563, frame_2);
            G1_l_2 = _S564;
        }
        else
        {
            G1_l_2 = 0.0f;
        }
        HalfTerms_0 _S565 = HalfTerms_x24init_0(_S552, refracted_4, _S559, G1_l_2);
        float _S566 = rgb_to_greyscale(_S523);
        float3  _S567 = mix_0(_S565.F_dielectric_0, _S525, material_7.metallic);
        float3  F_2 = _S567 * scale_1 * _S527.up_0;
        float _S568 = rgb_to_greyscale(F_2);
        float3  _S569 = make_float3 (_S504) * (make_float3 (1.0f) - _S565.F_dielectric_0 * make_float3 (_S565.G1_l_0)) * scale_1 * _S527.up_0;
        float3  _S570 = make_float3 (_S531) * (make_float3 (1.0f) - _S565.F_dielectric_0) * scale_1 * _S533.through_0;
        float _S571 = (F32_max((_S568), (0.0f)));
        float _S572 = rgb_to_greyscale(_S569);
        float _S573 = (F32_max((_S572), (0.0f)));
        float _S574 = rgb_to_greyscale(_S570);
        float _S575 = sign_0(length_0(_S565.refracted_1));
        float _S576 = (F32_max((_S574 * _S575), (0.0f)));
        float _S577 = _S571 + _S573 + _S576 + toon_component_0 + _S566;
        if(_S544)
        {
            _S499 = !(_S577 > 0.0f);
        }
        else
        {
            _S499 = false;
        }
        float _S578 = _slang_select(_S499, 1.0f,_S543);
        float _S579 = (1.0f - _S578) / (F32_max((_S577), (0.0000152587890625f)));
        float _S580 = _S573 * _S579;
        float _S581 = _S571 * _S579;
        float _S582 = _S576 * _S579;
        Weights _S583 = Weights_x24init_0(_S565.v_dot_h_0, _S565.refracted_1, F_2, 1.0f, _S569, _S570, _S580, _S581, _S582, _S578, toon_component_0 * _S579, sheen_1, toon_1, _S523, _S566 * _S579, 0.0f);
        leaving_0 = _S583;
    }
    else
    {
        leaving_0 = _S550;
    }
    bool _S584 = any_1(coat_n_0 != coat_h_1);
    if(_S584)
    {
        _S499 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
    }
    else
    {
        _S499 = false;
    }
    Weights coated_0;
    if(_S499)
    {
        bool _S585 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
        if(_S585)
        {
            float _S586 = coatFresnel(in_dir_2, v_3, coat_n_0, coat_frame_2, eta_i_2, _S486);
            float _S587 = material_7.coat * _S586;
            float3  _S588 = material_7.coat_tint;
            float3  _S589 = _S588 * _S588;
            float3  _S590 = _slang_select(_S486, _S589,_S458);
            float3  _S591 = make_float3 (_S587) * _S590;
            float _S592 = 1.0f - _S586;
            bool _S593 = !_S486;
            float3  _S594 = _slang_select(_S593, coat_series_0,_S458);
            float3  _S595 = mix_0(_S458, make_float3 (_S592) * _S594, material_7.coat);
            float3  _S596 = mix_0(_S458, make_float3 (_S592) * material_7.coat_tint, material_7.coat);
            CoatLayer_0 _S597 = CoatLayer_x24init_0(_S591, _S595, _S596);
            layer_0 = _S597;
        }
        else
        {
            layer_0 = _S509;
        }
        float3  _S598 = scale_1 * layer_0.coat_0;
        float _S599 = rgb_to_greyscale(_S598);
        float3  _S600 = mix_0(_S508.F_dielectric_0, _S525, material_7.metallic);
        CoatLayer_0 _S601 = layer_0;
        float3  F_3 = _S600 * scale_1 * layer_0.up_0;
        float _S602 = rgb_to_greyscale(F_3);
        float3  _S603 = _S529 * _S601.up_0;
        float3  _S604 = _S532 * layer_0.through_0;
        float _S605 = (F32_max((_S602), (0.0f)));
        float _S606 = rgb_to_greyscale(_S603);
        float _S607 = (F32_max((_S606), (0.0f)));
        float _S608 = rgb_to_greyscale(_S604);
        float _S609 = sign_0(_S539);
        float _S610 = (F32_max((_S608 * _S609), (0.0f)));
        float _S611 = _S605 + _S607 + _S610 + toon_component_0 + _S599;
        if(_S544)
        {
            _S499 = !(_S611 > 0.0f);
        }
        else
        {
            _S499 = false;
        }
        float _S612 = _slang_select(_S499, 1.0f,_S543);
        float _S613 = (1.0f - _S612) / (F32_max((_S611), (0.0000152587890625f)));
        float _S614 = _S607 * _S613;
        float _S615 = _S605 * _S613;
        float _S616 = _S610 * _S613;
        Weights _S617 = Weights_x24init_0(_S508.v_dot_h_0, _S508.refracted_1, F_3, 1.0f, _S603, _S604, _S614, _S615, _S616, _S612, toon_component_0 * _S613, sheen_1, toon_1, _S598, _S599 * _S613, 0.0f);
        coated_0 = _S617;
    }
    else
    {
        coated_0 = _S550;
    }
    float _S618 = translucentShare(material_7);
    return Weights_x24init_0(leaving_0.v_dot_h, leaving_0.refracted, leaving_0.F, leaving_0.reflect_weight, _S550.diffuse_weight, leaving_0.refract_weight, _S550.p_diffuse, leaving_0.p_reflect, leaving_0.p_refract, _S550.p_sheen_velvet, _S550.p_toon, sheen_1, toon_1, coated_0.coat, coated_0.p_coat, _S618);
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_8, Weights w_2)
{
    float _S619 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S620 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S621 = 1.0f - w_2.translucent_share;
    bool _S622 = n_i_dot_l_0 < 0.0f;
    float _S623 = _slang_select(_S622, w_2.translucent_share,_S621);
    float _S624 = _S620 * _S623;
    bool _S625 = (w_2.translucent_share) > 0.0f;
    float _S626 = _slang_select(_S625, _S624,_S619);
    bool _S627 = n_i_dot_v_0 > 0.0f;
    float _S628 = _slang_select(_S627, _S626,0.0f);
    return _S628;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_1, float3  n_i_4, BSDFMaterial material_9, Weights w_3)
{
    bool _S629 = (dot_0(n_i_4, l_1)) < 0.0f;
    float3  _S630 = _slang_select(_S629, material_9.translucent,material_9.albedo);
    float _S631 = 1.0f - w_3.translucent_share;
    float _S632 = _slang_select(_S629, w_3.translucent_share,_S631);
    float3  _S633 = _S630 / make_float3 (_S632);
    bool _S634 = (w_3.translucent_share) > 0.0f;
    float3  _S635 = _slang_select(_S634, _S633,material_9.albedo);
    return w_3.diffuse_weight * _S635 / make_float3 (w_3.p_diffuse);
}

__device__ float anisotropicD(float3  h_1, float2  alphas_2)
{
    float _S636 = alphas_2.x;
    float _S637 = h_1.x / _S636;
    float _S638 = alphas_2.y;
    float _S639 = h_1.y / _S638;
    float _S640 = h_1.z;
    float _S641 = _S637 * _S637 + _S639 * _S639 + _S640 * _S640;
    return 1.0f / (F32_max((3.14159274101257324f * _S636 * _S638 * _S641 * _S641), (1.17549435082228751e-38f)));
}

__device__ float trowbridgeReitz(float alpha_3, float n_dot_h_0)
{
    float _S642 = alpha_3 * alpha_3;
    float _S643 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S642 * n_dot_h_0 * n_dot_h_0;
    return _S642 / (F32_max((3.14159274101257324f * _S643 * _S643), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_4, float3  h_2, float3  n_i_5, float n_i_dot_v_1, float alpha_4, AnisotropicFrame frame_3, float v_dot_h_3)
{
    float _S644 = dot_0(n_i_5, h_2);
    bool _S645 = (frame_3.alphas.x) > 0.0f;
    bool _S646;
    if(_S645)
    {
        float3  _S647 = anisotropicLocal(v_4, frame_3.tangent, n_i_5);
        float _S648 = anisotropicG1(_S647, frame_3.alphas);
        float3  _S649 = anisotropicLocal(h_2, frame_3.tangent, n_i_5);
        float _S650 = anisotropicD(_S649, frame_3.alphas);
        float _S651 = _S648 * _S650;
        float _S652 = _S651 * v_dot_h_3 / n_i_dot_v_1;
        bool _S653 = v_dot_h_3 > 0.0f;
        if(_S653)
        {
            _S646 = _S644 > 0.0f;
        }
        else
        {
            _S646 = false;
        }
        if(_S646)
        {
            _S646 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S646 = false;
        }
        float _S654 = _slang_select(_S646, _S652,0.0f);
        return _S654;
    }
    float _S655 = smithG1(alpha_4, n_i_dot_v_1);
    float _S656 = _S655 * v_dot_h_3;
    float _S657 = trowbridgeReitz(alpha_4, _S644);
    float _S658 = _S656 * _S657 / n_i_dot_v_1;
    bool _S659 = alpha_4 > 0.0f;
    if(_S659)
    {
        _S646 = v_dot_h_3 > 0.0f;
    }
    else
    {
        _S646 = false;
    }
    if(_S646)
    {
        _S646 = _S644 > 0.0f;
    }
    else
    {
        _S646 = false;
    }
    if(_S646)
    {
        _S646 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S646 = false;
    }
    float _S660 = _slang_select(_S646, _S658,0.0f);
    return _S660;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_0, Weights w_4, float eta_i_3, float eta_o_2)
{
    float _S661 = eta_i_3 * w_4.v_dot_h + eta_o_2 * l_dot_h_0;
    float _S662 = w_4.p_refract * pdf_h_0 * eta_o_2 * eta_o_2 * (F32_abs((l_dot_h_0))) / (_S661 * _S661);
    bool _S663 = eta_i_3 != eta_o_2;
    bool _S664;
    if(_S663)
    {
        _S664 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S664 = false;
    }
    float _S665 = _slang_select(_S664, _S662,0.0f);
    return _S665;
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
    bool _S666 = (material_10.ior) == 1.0f;
    float _S667 = _slang_select(_S666, 1.0f,G1_l_3);
    return w_5.refract_weight * make_float3 (_S667) * sqrt_0(material_10.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_1, Weights w_6)
{
    float _S668 = w_6.p_reflect * pdf_h_1 / (4.0f * w_6.v_dot_h);
    bool _S669 = pdf_h_1 > 0.0f;
    float _S670 = _slang_select(_S669, _S668,0.0f);
    return _S670;
}

__device__ __forceinline__ float3  reflectBSDF(float G1_l_4, Weights w_7)
{
    return make_float3 (w_7.reflect_weight * G1_l_4) * w_7.F / make_float3 (w_7.p_reflect);
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_8)
{
    float _S671 = w_8.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S672 = n_i_dot_l_1 > 0.0f;
    bool _S673;
    if(_S672)
    {
        _S673 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S673 = false;
    }
    float _S674 = _slang_select(_S673, _S671,0.0f);
    return _S674;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_5, float3  h_3, float3  n_i_6, BSDFMaterial material_11, Weights w_9)
{
    float _S675 = dot_0(n_i_6, h_3);
    float _S676 = (F32_max((dot_0(n_i_6, l_2)), (0.0f)));
    float _S677 = (F32_max((dot_0(n_i_6, v_5)), (0.0f)));
    bool _S678 = (material_11.velvet) > 0.0f;
    float f_1;
    if(_S678)
    {
        float _S679 = (F32_max((material_11.sheen_roughness), (0.00999999977648258f)));
        float _S680 = _S679 * _S679;
        float _S681 = (F32_max((1.0f - _S675 * _S675), (0.0000152587890625f)));
        float _S682 = (F32_exp((- _S675 * _S675 / (_S681 * _S680)))) / (3.14159274101257324f * _S680 * _S681 * _S681) * (F32_min((1.0f), (2.0f * _S675 * (F32_min((_S676), (_S677))) / (F32_max(((F32_abs((dot_0(h_3, v_5))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S676 * _S677), (0.0000152587890625f)));
        f_1 = _S682;
    }
    else
    {
        float _S683 = 1.0f / (F32_max((material_11.sheen_roughness), (0.05000000074505806f)));
        float _S684 = (2.0f + _S683) * (F32_pow(((F32_max((1.0f - _S675 * _S675), (0.0f)))), (0.5f * _S683))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S676 + _S677 - _S676 * _S677)), (0.0000152587890625f)));
        f_1 = _S684;
    }
    return w_9.sheen * make_float3 (f_1 * _S676 * 2.0f * 3.14159274101257324f / w_9.p_sheen_velvet);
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
    float _S685 = (F32_max((1.0f - (t_5 - a_3) / (F32_max((s_0), (0.0000152587890625f)))), (0.0f)));
    bool _S686 = t_5 < a_3;
    float _S687 = _slang_select(_S686, 1.0f,_S685);
    return _S687;
}

__device__ __forceinline__ float toonIntegral(float t_6, float a_4, float s_1, bool glossy_0)
{
    float _S688 = (F32_min((t_6), (a_4)));
    float _S689 = (F32_sin((_S688)));
    float _S690 = _S689 * _S689 / 2.0f;
    float _S691 = 1.0f - (F32_cos((_S688)));
    float _S692 = _slang_select(glossy_0, _S691,_S690);
    bool _S693 = t_6 > a_4;
    bool _S694;
    if(_S693)
    {
        _S694 = s_1 > 0.0f;
    }
    else
    {
        _S694 = false;
    }
    float integral_0;
    if(_S694)
    {
        if(glossy_0)
        {
            float _S695 = (F32_cos((a_4)));
            float _S696 = (F32_cos((t_6)));
            integral_0 = (1.0f + a_4 / s_1) * (_S695 - _S696) - ((F32_sin((t_6))) - t_6 * _S696 - ((F32_sin((a_4))) - a_4 * _S695)) / s_1;
        }
        else
        {
            float _S697 = 2.0f * a_4;
            float _S698 = (F32_cos((_S697)));
            float _S699 = 2.0f * t_6;
            float _S700 = (F32_cos((_S699)));
            integral_0 = (1.0f + a_4 / s_1) * (_S698 - _S700) / 4.0f - ((F32_sin((_S699))) / 8.0f - t_6 * _S700 / 4.0f - ((F32_sin((_S697))) / 8.0f - a_4 * _S698 / 4.0f)) / s_1;
        }
        float integral_1 = _S692 + integral_0;
        integral_0 = integral_1;
    }
    else
    {
        integral_0 = _S692;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_5, float s_2, float b_1, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S701;
    (&_S701)->glossy = glossy_1;
    (&_S701)->a = a_5;
    (&_S701)->s = s_2;
    (&_S701)->b = b_1;
    (&_S701)->norm = norm_0;
    (&_S701)->view = view_0;
    (&_S701)->axis = axis_0;
    return _S701;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_6, float3  n_i_7, BSDFMaterial material_12)
{
    float _S702 = material_12.toon.x;
    bool _S703 = _S702 < 0.0f;
    float _S704 = clamp_0(material_12.toon.y / _S702, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S705 = clamp_0(material_12.toon.z / _S702, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S706 = (F32_min((_S704 + _S705), (1.57079637050628662f)));
    float _S707 = dot_0(n_i_7, v_6);
    float _S708 = toonP((F32_acos(((F32_min((_S707), (1.0f)))))), _S704, _S705);
    float3  axis_1;
    if(_S703)
    {
        float3  _S709 = make_float3 (2.0f * _S707) * n_i_7 - v_6;
        float3  _S710 = ((((_S709)) * make_float3(rnorm3df(((_S709)).x, ((_S709)).y, ((_S709)).z))));
        axis_1 = _S710;
    }
    else
    {
        axis_1 = n_i_7;
    }
    float _S711 = toonIntegral(_S706, _S704, _S705, _S703);
    return ToonProfile_x24init_0(_S703, _S704, _S705, _S706, 6.28318548202514648f * _S711, _S708, axis_1);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_8, ToonProfile profile_1, Weights w_10)
{
    float _S712 = dot_0(n_i_8, l_3);
    float _S713 = dot_0(l_3, profile_1.axis);
    float _S714 = _slang_select(profile_1.glossy, _S713,_S712);
    float _S715 = (F32_acos((clamp_0(_S714, -1.0f, 1.0f))));
    float _S716 = toonP(_S715, profile_1.a, profile_1.s);
    float _S717 = w_10.p_toon * _S716;
    float _S718 = _slang_select(profile_1.glossy, 1.0f,_S712);
    float _S719 = _S717 * _S718 / profile_1.norm;
    bool _S720;
    if(profile_1.glossy)
    {
        _S720 = true;
    }
    else
    {
        _S720 = _S712 > 0.0f;
    }
    float _S721 = _slang_select(_S720, _S719,0.0f);
    return _S721;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_9, ToonProfile profile_2, Weights w_11)
{
    float _S722 = (F32_max((dot_0(n_i_9, l_4)), (0.0f)));
    float _S723 = _slang_select(profile_2.glossy, _S722,profile_2.view);
    return w_11.toon * make_float3 (_S723) / make_float3 (w_11.p_toon);
}

__device__ __forceinline__ float coatPDF(float3  v_7, float3  coat_h_2, CoatFrame coat_frame_3, Weights w_12)
{
    bool _S724 = !((coat_frame_3.alpha) > 0.0f);
    if(_S724)
    {
        return 0.0f;
    }
    float _S725 = dot_0(coat_frame_3.normal, v_7);
    float _S726 = smithG1(coat_frame_3.alpha, _S725);
    float _S727 = trowbridgeReitz(coat_frame_3.alpha, dot_0(coat_frame_3.normal, coat_h_2));
    return w_12.p_coat * (_S726 * _S727 / (4.0f * _S725));
}

__device__ __forceinline__ float3  coatBSDF(Weights w_13)
{
    return w_13.coat / make_float3 (w_13.p_coat);
}

__device__ __forceinline__ void BSDF(float3  in_dir_3, float3  out_dir_1, float3  n_6, BSDFMaterial material_13, float eta_i_4, float eta_o_3, bool refracted_5, Facets facets_0, FixedArray<float3 , 6>  * throughputs_0, FixedArray<float, 6>  * pdfs_0)
{
    float3  _S728 = negate_0(in_dir_3);
    float _S729 = dot_0(n_6, _S728);
    float _S730 = sign_0(_S729);
    float3  _S731 = n_6 * make_float3 (_S730);
    float _S732 = dot_0(_S731, out_dir_1);
    float _S733 = material_13.roughness;
    float _S734 = _S733 * _S733;
    AnisotropicFrame _S735 = anisotropicFrame(material_13, _S731);
    SheenProfile _S736 = sheenProfile(_S728, _S731, material_13);
    CoatFrame _S737 = coatFrame(material_13, _S731);
    float3  _S738 = coatSeries(_S737, material_13);
    float _S739 = rgb_to_greyscale(material_13.translucent);
    bool _S740 = _S739 > 0.0f;
    bool _S741 = (dot_0(n_6, out_dir_1) * _S729) < 0.0f;
    bool _S742 = (F32_abs((material_13.toon.x))) > 0.0f;
    float3  _S743 = facets_0.coat_h;
    bool _S744 = (dot_0(_S743, _S743)) > 0.0f;
    bool _S745;
    if(_S740)
    {
        _S745 = _S741;
    }
    else
    {
        _S745 = false;
    }
    bool _S746 = _S745 == refracted_5;
    bool _S747 = !refracted_5;
    if(_S747)
    {
        _S745 = _S742;
    }
    else
    {
        _S745 = false;
    }
    bool _S748;
    if(_S747)
    {
        _S748 = _S744;
    }
    else
    {
        _S748 = false;
    }
    float3  _S749 = make_float3 (0.0f);
    float3  ggx_n_1;
    if(refracted_5)
    {
        float3  _S750 = negate_0(make_float3 (eta_i_4) * _S728 + make_float3 (eta_o_3) * out_dir_1);
        float3  _S751 = ((((_S750)) * make_float3(rnorm3df(((_S750)).x, ((_S750)).y, ((_S750)).z))));
        float _S752 = sign_0(dot_0(_S751, _S731));
        float3  _S753 = _S751 * make_float3 (_S752);
        ggx_n_1 = _S753;
    }
    else
    {
        float3  _S754 = reflectedHalf(in_dir_3, out_dir_1);
        ggx_n_1 = _S754;
    }
    float3  _S755 = _slang_select(_S748, ggx_n_1,_S749);
    Weights _S756 = lobeWeights(in_dir_3, _S728, _S731, facets_0.h, facets_0.coat_h, ggx_n_1, _S755, _S735, _S736, _S737, _S738, material_13, eta_i_4, eta_o_3);
    FixedArray<float3 , 6>  _S757 = { { _S749, _S749, _S749, _S749, _S749, _S749 } };
    (*throughputs_0)[int(0)] = _S749;
    (*throughputs_0)[int(1)] = _S749;
    (*throughputs_0)[int(2)] = _S749;
    (*throughputs_0)[int(3)] = _S749;
    (*throughputs_0)[int(4)] = _S749;
    (*throughputs_0)[int(5)] = _S749;
    FixedArray<float, 6>  _S758 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
    (*pdfs_0)[int(0)] = 0.0f;
    (*pdfs_0)[int(1)] = 0.0f;
    (*pdfs_0)[int(2)] = 0.0f;
    (*pdfs_0)[int(3)] = 0.0f;
    (*pdfs_0)[int(4)] = 0.0f;
    (*pdfs_0)[int(5)] = 0.0f;
    bool _S759;
    if(_S746)
    {
        _S759 = (_S756.p_diffuse) > 0.0f;
    }
    else
    {
        _S759 = false;
    }
    if(_S759)
    {
        float _S760 = diffusePDF(_S732, (F32_abs((_S729))), material_13, _S756);
        (*pdfs_0)[int(0)] = _S760;
        float3  _S761 = diffuseBSDF(out_dir_1, _S731, material_13, _S756);
        (*throughputs_0)[int(0)] = _S761;
    }
    float _S762 = _slang_select(refracted_5, _S756.p_refract,_S756.p_reflect);
    bool _S763 = _S762 > 0.0f;
    if(_S763)
    {
        float _S764 = vndfPDF(_S728, ggx_n_1, _S731, (F32_abs((_S729))), _S734, _S735, _S756.v_dot_h);
        if(refracted_5)
        {
            float _S765 = refractPDF(dot_0(out_dir_1, ggx_n_1), _S764, _S756, eta_i_4, eta_o_3);
            (*pdfs_0)[int(1)] = _S765;
            float _S766 = maskingG1(out_dir_1, _S731, -1.0f, _S734, _S735);
            float3  _S767 = refractBSDF(_S766, material_13, _S756);
            (*throughputs_0)[int(1)] = _S767;
        }
        else
        {
            float _S768 = reflectPDF(_S764, _S756);
            (*pdfs_0)[int(2)] = _S768;
            float _S769 = maskingG1(out_dir_1, _S731, 1.0f, _S734, _S735);
            float3  _S770 = reflectBSDF(_S769, _S756);
            (*throughputs_0)[int(2)] = _S770;
        }
    }
    if(_S747)
    {
        _S759 = (_S756.p_sheen_velvet) > 0.0f;
    }
    else
    {
        _S759 = false;
    }
    if(_S759)
    {
        float _S771 = sheenVelvetPDF(_S732, (F32_abs((_S729))), _S756);
        (*pdfs_0)[int(3)] = _S771;
        float3  _S772 = sheenVelvetBSDF(out_dir_1, _S728, ggx_n_1, _S731, material_13, _S756);
        (*throughputs_0)[int(3)] = _S772;
    }
    if(_S745)
    {
        _S745 = (_S756.p_toon) > 0.0f;
    }
    else
    {
        _S745 = false;
    }
    if(_S745)
    {
        ToonProfile _S773 = toonProfile(_S728, _S731, material_13);
        float _S774 = toonPDF(out_dir_1, _S731, _S773, _S756);
        (*pdfs_0)[int(4)] = _S774;
        float3  _S775 = toonBSDF(out_dir_1, _S731, _S773, _S756);
        (*throughputs_0)[int(4)] = _S775;
    }
    if(_S748)
    {
        _S745 = (_S756.p_coat) > 0.0f;
    }
    else
    {
        _S745 = false;
    }
    if(_S745)
    {
        float _S776 = coatPDF(_S728, _S755, _S737, _S756);
        (*pdfs_0)[int(5)] = _S776;
        float3  _S777 = coatBSDF(_S756);
        (*throughputs_0)[int(5)] = _S777;
    }
    return;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_4, float3  dir_7, FKSurface * surface_1, BSDFMaterial * material_14, float2  eta_1, bool is_inside_2, Facets * facets_1, float pdf_1, FixedArray<float3 , 6>  * terms_0, FixedArray<float, 6>  * pdfs_1)
{
    bool _S778 = wrongSide_0(is_inside_2, false, dir_7, surface_1->geometry_n);
    BSDF(in_dir_4, dir_7, surface_1->smooth_n, *material_14, eta_1.x, eta_1.y, _S778, *facets_1, terms_0, pdfs_1);
    float3  _S779 = make_float3 (0.0f);
    uint i_10 = 0U;
    float3  f_2 = _S779;
    for(;;)
    {
        if(i_10 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S780 = ((*pdfs_1)[i_10]) > 0.0f;
        if(_S780)
        {
            float3  _S781 = (*terms_0)[i_10] * make_float3 ((*pdfs_1)[i_10]) / make_float3 ((*pdfs_1)[i_10] + pdf_1);
            (*terms_0)[i_10] = _S781;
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
    float3  _S782 = make_float3 (0.0f);
    bool shaded_0 = false;
    float3  world_0 = _S782;
    uint i_12 = 0U;
    float3  color_1 = _S782;
    for(;;)
    {
        if(i_12 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S783 = ((*pdfs_2)[i_12]) > 0.0f;
        if(_S783)
        {
            bool _S784 = (fcptWorldReadsPath());
            bool _S785;
            if(_S784)
            {
                _S785 = true;
            }
            else
            {
                _S785 = !shaded_0;
            }
            bool shaded_1;
            float3  world_1;
            if(_S785)
            {
                bool _S786 = i_12 == 5U;
                uint _S787 = _slang_select(_S786, 5U,i_12);
                bool _S788 = i_12 == 4U;
                uint _S789 = _slang_select(_S788, 6U,_S787);
                bool _S790 = i_12 == 3U;
                uint _S791 = _slang_select(_S790, 4U,_S789);
                float3  _S792 = (fcptEnvMapSample((dir_8), (depth_1), (_S791)));
                world_1 = _S792;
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
    uint2  _S793 = (fcptEnvironmentCdfSize());
    uint2  _S794 = make_uint2 (1U, 0U);
    uint2  _S795 = _S793 - _S794;
    float2  _S796 = drawPair(init_random_state_0, 6U);
    float2  _S797 = drawPair(init_random_state_0, 7U);
    uint _S798 = _S795.x;
    uint _S799 = searchCDF_0(make_uint2 (_S798, 0U), make_uint2 (0U, 1U), _S795.y, _S796.x);
    uint _S800 = searchCDF_0(make_uint2 (0U, _S799), _S794, _S798, _S796.y);
    float2  _S801 = make_float2 ((float)_S795.x, (float)_S795.y);
    float2  _S802 = (make_float2 (float(_S800), float(_S799)) + _S797) / _S801 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S803 = _S802.y;
    float _S804 = (F32_sin((_S803)));
    float _S805 = _S802.x;
    float3  _S806 = skyFrame_0(make_float3 (_S804 * (F32_cos((_S805))), (F32_cos((_S803))), _S804 * (F32_sin((_S805)))));
    float _S807 = environmentPdf_0(_S806);
    bool _S808 = !(_S807 > 0.0f);
    if(_S808)
    {
        float3  _S809 = make_float3 (0.0f);
        return SkySample_x24init_0(_S806, _S809, _S809, init_random_state_0);
    }
    BSDFMaterial _S810 = pathMaterial(surface_2->material, wavelength_3);
    BSDFMaterial _S811 = _S810;
    FixedArray<float3 , 6>  terms_2;
    FixedArray<float, 6>  pdfs_3;
    float3  _S812 = skyLobes_0(ray_0->unit_direction, _S806, surface_2, &_S811, eta_2, is_inside_3, facets_2, _S807, &terms_2, &pdfs_3);
    float3  _S813 = make_float3 (0.0f);
    bool _S814 = all_1(_S812 == _S813);
    if(_S814)
    {
        return SkySample_x24init_0(_S806, _S813, _S813, init_random_state_0);
    }
    bool _S815 = (fcptWorldReadsPath());
    float3  seen_0;
    if(_S815)
    {
        uint _S816 = context_2->depth + 1U;
        FixedArray<float3 , 6>  _S817 = terms_2;
        FixedArray<float, 6>  _S818 = pdfs_3;
        float3  _S819 = skyColor_0(_S806, &_S817, &_S818, _S816);
        seen_0 = _S819;
    }
    else
    {
        seen_0 = _S812;
    }
    float3  _S820 = skyRadiance_0(ray_0->origin, surface_2, is_inside_3, _S806, context_2, init_random_state_0);
    return SkySample_x24init_0(_S806, _S820, seen_0 * _S820, init_random_state_0);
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
    SampleBSDF _S821 = (fcptConnectHair((surface_3->hair), ((&surface_3->material)->albedo), ((&surface_3->material)->specular_tint), (in_dir_5), (light_1->dir)));
    float3  _S822 = _S821.throughput * make_float3 (_S821.pdf);
    float _S823 = light_1->density;
    float _S824 = 1.0f + _S821.pdf * _S821.pdf / (light_1->density * light_1->density);
    bool _S825;
    if(competing_0)
    {
        _S825 = _S823 > 0.0f;
    }
    else
    {
        _S825 = false;
    }
    float _S826 = _slang_select(_S825, _S824,1.0f);
    return _S822 / make_float3 (_S826) * light_1->radiance;
}

__device__ __noinline__ Random draw(uint address_2, uint variable_2)
{
    uint _S827 = noiseTexel_0(address_2, variable_2);
    bool _S828 = (variable_2 & 2147483648U) != 0U;
    bool _S829 = _S827 == 4294967295U;
    if(_S829)
    {
        uint _S830 = stream(address_2, variable_2 & 2147483647U);
        Random _S831 = pcg(_S830);
        if(_S828)
        {
            Random _S832 = pcg(_S831.state);
            return Random_x24init_0(address_2, _S832.value);
        }
        return Random_x24init_0(address_2, _S831.value);
    }
    uint _S833 = _slang_select(_S828, 16U,0U);
    float _S834 = noiseValue_0(_S827 >> _S833);
    return Random_x24init_0(address_2, _S834);
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_9, float3  radiance_1, float density_0, uint random_state_3)
{
    TreeSample _S835;
    (&_S835)->dir = dir_9;
    (&_S835)->radiance = radiance_1;
    (&_S835)->density = density_0;
    (&_S835)->random_state = random_state_3;
    return _S835;
}

__device__ uint pickChild(LightNode first_1, LightNode second_1, float3  p_11, float3  normal_4, float * pick_0, float * probability_3)
{
    float _S836 = importance(first_1, p_11, normal_4);
    float _S837 = importance(second_1, p_11, normal_4);
    float2  _S838 = make_float2 (_S836, _S837);
    bool _S839 = _S836 == 0.0f;
    bool _S840;
    if(_S839)
    {
        _S840 = _S837 == 0.0f;
    }
    else
    {
        _S840 = false;
    }
    if(_S840)
    {
        return 2U;
    }
    float _S841 = _S836 + _S837;
    bool _S842 = _S837 > 0.0f;
    if(_S842)
    {
        _S840 = (*pick_0 * _S841) >= _S836;
    }
    else
    {
        _S840 = false;
    }
    uint _S843 = uint(_S840);
    float _S844 = (F32_min(((*pick_0 * _S841 - float(_S843) * _S836) / _slang_vector_get_element(_S838, _S843)), (0.99999994039535522f)));
    *pick_0 = _S844;
    float _S845 = *probability_3 * (_slang_vector_get_element(_S838, _S843) / _S841);
    *probability_3 = _S845;
    return _S843;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_12, float u1_0, float u2_0)
{
    float3  _S846 = center_1 - p_12;
    float _S847 = radius_1 * radius_1 / dot_0(_S846, _S846);
    float _S848 = u1_0 * _S847 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S847), (0.0f)))))));
    float _S849 = 2.0f * u1_0;
    bool _S850 = _S847 >= 1.0f;
    float _S851 = _slang_select(_S850, _S849,_S848);
    float _S852 = (F32_sqrt(((F32_max((_S851 * (2.0f - _S851)), (0.0f))))));
    float _S853 = 6.28318548202514648f * u2_0;
    float3  _S854 = make_float3 (_S852 * (F32_cos((_S853))), 1.0f - _S851, _S852 * (F32_sin((_S853))));
    float3  _S855 = ((((_S846)) * make_float3(rnorm3df(((_S846)).x, ((_S846)).y, ((_S846)).z))));
    float3  _S856 = tangentToWorld(_S854, _S855);
    return _S856;
}

__device__ float3  pointLightRadiance(float3  color_3, float intensity_0, float radius_2)
{
    return color_3 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S857 = center_2 - ray_1->origin;
    float3  _S858 = ray_1->unit_direction;
    float _S859 = dot_0(_S857, ray_1->unit_direction);
    float3  _S860 = _S857 - make_float3 (_S859) * _S858;
    float _S861 = dot_0(_S860, _S860);
    float _S862 = radius_3 * radius_3;
    bool _S863 = _S861 > _S862;
    if(_S863)
    {
        return 4.294967296e+09f;
    }
    float _S864 = (F32_sqrt((_S862 - _S861)));
    float _S865 = _S859 - _S864;
    float _S866 = _S859 + _S864;
    bool _S867 = _S865 > 0.0000152587890625f;
    bool _S868;
    if(_S867)
    {
        _S868 = _S865 < max_len_0;
    }
    else
    {
        _S868 = false;
    }
    if(_S868)
    {
        return _S865;
    }
    bool _S869 = _S866 > 0.0000152587890625f;
    if(_S869)
    {
        _S868 = _S866 < max_len_0;
    }
    else
    {
        _S868 = false;
    }
    if(_S868)
    {
        return _S866;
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
    float _S870 = sign_0(dot_0(- dir_10, n_7));
    float3  _S871 = emissive_0 * make_float3 ((F32_max((_S870), (0.0f))));
    bool _S872 = ((true));
    float3  _S873 = _slang_select(_S872, emissive_0,_S871);
    return _S873;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_2, float3  geometry_n_1, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S874 = draw(init_random_state_1, 4U);
    float3  _S875 = make_float3 (0.0f);
    TreeSample _S876 = TreeSample_x24init_0(_S875, _S875, 0.0f, init_random_state_1);
    TreeSample sample_0 = _S876;
    float3  _S877 = _slang_select(sided_0, _S875,smooth_n_2);
    float3  _S878 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_2;
    float pick_1 = _S874.value;
    float probability_4 = 1.0f;
    uint n_8 = 0U;
    for(;;)
    {
        uint4  _S879 = (fcptLightNode((n_8)));
        if((_S879.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S880 = (fcptLightSecond((n_8)));
        uint _S881 = n_8 + 1U;
        LightNode _S882 = (fcptLightBounds((_S881)));
        LightNode _S883 = (fcptLightBounds((_S880)));
        uint _S884 = pickChild(_S882, _S883, origin_4, _S877, &pick_1, &probability_4);
        bool _S885 = _S884 > 1U;
        if(_S885)
        {
            return sample_0;
        }
        bool _S886 = _S884 == 1U;
        uint _S887 = _slang_select(_S886, _S880,_S881);
        n_8 = _S887;
    }
    bool _S888 = n_8 == 0U;
    bool _S889;
    if(_S888)
    {
        LightNode _S890 = (fcptLightBounds((0U)));
        float _S891 = importance(_S890, origin_4, _S877);
        _S889 = !(_S891 > 0.0f);
    }
    else
    {
        _S889 = false;
    }
    if(_S889)
    {
        return sample_0;
    }
    uint4  _S892 = (fcptLightNode((n_8)));
    float2  _S893 = make_float2 (0.0f);
    FKHit _S894 = Hit_x24init_0(_S893, 4294967295U, 0U, 0U, 0.0f);
    uint _S895 = _S892.x;
    bool _S896 = _S895 == 2U;
    if(_S896)
    {
        _S889 = (_S892.w) == 0U;
    }
    else
    {
        _S889 = false;
    }
    float3  start_4;
    float3  lift_n_0;
    float3  shadow_1;
    float3  emitter_point_0;
    FKHit emitter_0;
    if(_S889)
    {
        uint _S897 = _S892.y;
        FKLight _S898 = (fcptLight((_S897)));
        if(sided_0)
        {
            float _S899 = sign_0(dot_0(geometry_n_1, _S898.position - origin_4));
            float3  lift_n_1 = smooth_n_2 * make_float3 (_S899);
            float3  _S900 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            start_4 = _S900;
            lift_n_0 = lift_n_1;
        }
        else
        {
            start_4 = _S878;
            lift_n_0 = smooth_n_2;
        }
        bool _S901 = (_S898.variance) == 0.0f;
        if(_S901)
        {
            float3  _S902 = _S898.position - start_4;
            float3  _S903 = ((((_S902)) * make_float3(rnorm3df(((_S902)).x, ((_S902)).y, ((_S902)).z))));
            (&sample_0)->dir = _S903;
            float3  _S904 = _S898.color * make_float3 (_S898.intensity) / make_float3 (dot_0(_S902, _S902) * probability_4);
            (&sample_0)->radiance = _S904;
            shadow_1 = _S902;
            emitter_0 = _S894;
            emitter_point_0 = _S875;
        }
        else
        {
            float2  _S905 = drawPair(init_random_state_1, 5U);
            float3  _S906 = sampleSphere(_S898.position, _S898.variance, start_4, _S905.x, _S905.y);
            (&sample_0)->dir = _S906;
            float _S907 = sphereDensity(_S898.position, _S898.variance, start_4);
            float _S908 = probability_4 * _S907;
            (&sample_0)->density = _S908;
            float3  _S909 = pointLightRadiance(_S898.color, _S898.intensity, _S898.variance);
            float3  _S910 = _S909 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S910;
            FKRay _S911 = Ray_x24init_0(start_4, (&sample_0)->dir);
            float _S912 = raySphere_0(_S898.position, _S898.variance, &_S911, 4.294967296e+09f);
            float3  shadow_2 = (&sample_0)->dir * make_float3 (_S912);
            FKHit _S913 = Hit_x24init_0(_S893, _S897, 0U, 1U, 0.0f);
            float3  _S914 = start_4 + shadow_2;
            shadow_1 = shadow_2;
            emitter_0 = _S913;
            emitter_point_0 = _S914;
        }
    }
    else
    {
        bool _S915 = _S895 != 2U;
        uint triangle_index_2;
        if(_S915)
        {
            uint _S916 = (fcptTriangleOffset((_S892.y)));
            uint _S917 = _S916 + _S892.z;
            triangle_index_2 = _S917;
        }
        else
        {
            triangle_index_2 = 4294967295U;
        }
        uint _S918 = _S892.y;
        Matrix<float, 3, 3>  _S919 = (fcptWorldTriangle((_S918), (triangle_index_2)));
        float2  _S920 = drawPair(init_random_state_1, 5U);
        float _S921 = (F32_sqrt((_S920.x)));
        float _S922 = _S920.y;
        float2  _S923 = make_float2 (_S921 * (1.0f - _S922), _S921 * _S922);
        uint _S924 = _S892.w;
        bool _S925 = _S924 == 1U;
        float2  uv_1;
        if(_S925)
        {
            float2  _S926 = make_float2 (2.0f) * _S920 - make_float2 (1.0f);
            uv_1 = _S926;
        }
        else
        {
            bool _S927 = _S924 == 2U;
            if(_S927)
            {
                float _S928 = 6.28318548202514648f * _S922;
                float2  _S929 = make_float2 (_S921) * make_float2 ((F32_cos((_S928))), (F32_sin((_S928))));
                uv_1 = _S929;
            }
            else
            {
                uv_1 = _S923;
            }
        }
        float _S930 = 1.0f - uv_1.x - uv_1.y;
        float _S931 = 1.0f - _S921;
        bool _S932 = _S924 == 0U;
        float _S933 = _slang_select(_S932, _S931,_S930);
        float3  _S934 = mul_0(make_float3 (_S933, uv_1.x, uv_1.y), _S919);
        float3  _S935 = cross_0(_S919.rows[int(1)] - _S919.rows[int(0)], _S919.rows[int(2)] - _S919.rows[int(0)]);
        if(_S896)
        {
            _S889 = !((dot_0(_S935, _S934 - origin_4)) > 0.0f);
        }
        else
        {
            _S889 = false;
        }
        if(_S889)
        {
            return sample_0;
        }
        if(sided_0)
        {
            float _S936 = sign_0(dot_0(geometry_n_1, _S934 - origin_4));
            float3  lift_n_2 = smooth_n_2 * make_float3 (_S936);
            float3  _S937 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            start_4 = _S937;
            lift_n_0 = lift_n_2;
        }
        else
        {
            bool _S938 = !((dot_0(smooth_n_2, _S934 - origin_4)) > 0.0f);
            if(_S938)
            {
                return sample_0;
            }
            start_4 = _S878;
            lift_n_0 = smooth_n_2;
        }
        FKHit _S939 = Hit_x24init_0(uv_1, _S918, triangle_index_2, _S895 / 2U, 0.0f);
        float3  _S940 = _S934 - start_4;
        float3  _S941 = ((((_S940)) * make_float3(rnorm3df(((_S940)).x, ((_S940)).y, ((_S940)).z))));
        (&sample_0)->dir = _S941;
        float _S942 = probability_4;
        float _S943 = _slang_select(_S925, 8.0f,1.0f);
        bool _S944 = _S924 == 2U;
        float _S945 = _slang_select(_S944, 6.28318548202514648f,_S943);
        float _S946 = solidAngle(_S942, _S935 * make_float3 (_S945), _S940);
        (&sample_0)->density = _S946;
        shadow_1 = _S940;
        emitter_0 = _S939;
        emitter_point_0 = _S934;
    }
    FKHit _S947 = emitter_0;
    float3  _S948 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, init_random_state_1, &_S947);
    bool _S949 = (emitter_0.instance_index) != 4294967295U;
    if(_S949)
    {
        bool _S950 = (fcptShadowFirst());
        bool _S951 = !_S950;
        if(_S951)
        {
            _S889 = true;
        }
        else
        {
            _S889 = !all_1(_S948 == _S875);
        }
    }
    else
    {
        _S889 = false;
    }
    if(_S889)
    {
        FKSurface _S952 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (init_random_state_1), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S952.random_state;
        float3  _S953 = emitted_0(_S952.material.emissive, (&sample_0)->dir, _S952.smooth_n);
        float3  _S954 = _slang_select(_S952.skip, _S875,_S953);
        float3  _S955 = _S954 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S955;
    }
    float3  _S956 = (&sample_0)->radiance * _S948;
    bool _S957 = all_1(_S948 == _S875);
    float3  _S958 = _slang_select(_S957, _S875,_S956);
    (&sample_0)->radiance = _S958;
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
    float _S959 = 1.0f / (1.0f + b_2 / a_6 * (b_2 / a_6));
    bool _S960 = b_2 > 0.0f;
    float _S961 = _slang_select(_S960, _S959,1.0f);
    return _S961;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_1, float3  light_point_1)
{
    bool _S962 = vertex_0->none;
    if(_S962)
    {
        return 1.0f;
    }
    uint _S963 = (fcptLightSlot((*hit_1)));
    float _S964 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S963, light_point_1);
    float _S965 = powerHeuristic(vertex_0->pdf, _S964);
    return _S965;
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
    bool _S966 = wavelength_4 > 0.0f;
    if(_S966)
    {
        float _S967 = upsample(f_4, wavelength_4);
        return weight_0 * make_float3 (_S967);
    }
    return f_4;
}

static __device__ uint extractBits_0(uint e_1, uint offset_0, uint count_1)
{
    return (e_1 >> offset_0) & ((1U << count_1) - 1U);
}

__device__ float3  safeDivide(float3  a_7, float3  b_3)
{
    float3  _S968 = a_7 / b_3;
    float3  _S969 = make_float3 (0.0f);
    bool3  _S970 = b_3 == _S969;
    float3  _S971 = _slang_select(_S970, _S969,_S968);
    return _S971;
}

static __device__ uint insertBits_0(uint e_2, uint newbits_0, uint offset_1, uint count_2)
{
    uint _S972 = (1U << count_2) - 1U;
    return (e_2 & (~(_S972 << offset_1))) | ((newbits_0 & _S972) << offset_1);
}

__device__ Reservoir withEnd(Reservoir r_2, uint end_type_0, uint end_0, float3  f_5)
{
    Reservoir candidate_0 = r_2;
    uint _S973 = insertBits_0(r_2.path, end_0, 0U, 5U);
    uint _S974 = insertBits_0(_S973, end_type_0, 12U, 3U);
    (&candidate_0)->path = _S974;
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
    float _S975 = rgb_to_greyscale(abs_0(f_6));
    return _S975;
}

__device__ void offer(Selection * sel_2, Reservoir candidate_1, float3  weight_1)
{
    float _S976 = resamplingTarget(weight_1);
    bool _S977 = _S976 > 0.0f;
    bool _S978;
    if(_S977)
    {
        _S978 = _S976 < 3.00000000549775576e+38f;
    }
    else
    {
        _S978 = false;
    }
    bool _S979 = !_S978;
    if(_S979)
    {
        return;
    }
    bool _S980 = sel_2->sums;
    if(_S980)
    {
        float3  _S981 = sel_2->color + weight_1;
        sel_2->color = _S981;
        return;
    }
    float _S982 = sel_2->w_sum + _S976;
    sel_2->w_sum = _S982;
    float3  _S983 = sel_2->color + weight_1;
    sel_2->color = _S983;
    Random _S984 = pcg(sel_2->random_state);
    sel_2->random_state = _S984.state;
    bool _S985 = (_S984.value * sel_2->w_sum) <= _S976;
    if(_S985)
    {
        sel_2->r = candidate_1;
    }
    return;
}

static __device__ Shift escape_0(Reservoir * r_3, bool replay_1, uint stop_0, uint rc_0, uint end_1, uint end_type_1, float scale_3, uint strata_0, Reservoir * chain_0, float3  chain_throughput_0, uint b_4, FKRay * ray_2, float3  throughput_0, float density_1, Vertex * prev_0, NEEVertex * nee_vertex_0, float sky_pdf_0, float3  spectral_weight_0, float wavelength_5, Selection * sel_3)
{
    Shift _S986 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
    bool _S987 = !nee_vertex_0->none;
    float _S988 = _slang_select(_S987, sky_pdf_0,0.0f);
    float3  _S989 = ray_2->unit_direction;
    float _S990 = escapeWeight_0(_S988, ray_2->unit_direction);
    uint _S991 = prev_0->lobe;
    float3  _S992 = environment_0(_S989, b_4, prev_0->lobe);
    float3  _S993 = pathColor(throughput_0 * _S992, spectral_weight_0, wavelength_5);
    if(replay_1)
    {
        bool _S994 = b_4 == stop_0;
        bool _S995;
        if(_S994)
        {
            _S995 = rc_0 == 3U;
        }
        else
        {
            _S995 = false;
        }
        if(_S995)
        {
            return Shift_x24init_0(_S993 * make_float3 (_S990) / make_float3 (r_3->jac), density_1 / r_3->jac);
        }
        bool _S996 = rc_0 == 0U;
        if(_S996)
        {
            _S995 = end_type_1 == 3U;
        }
        else
        {
            _S995 = false;
        }
        if(_S995)
        {
            _S995 = b_4 == end_1;
        }
        else
        {
            _S995 = false;
        }
        if(_S995)
        {
            _S995 = !prev_0->rough;
        }
        else
        {
            _S995 = false;
        }
        if(_S995)
        {
            return Shift_x24init_0(_S993 * make_float3 (_S990), 1.0f);
        }
        return _S986;
    }
    Reservoir candidate_2 = *chain_0;
    uint _S997 = chain_0->path;
    uint _S998 = extractBits_0(chain_0->path, 10U, 2U);
    bool _S999 = _S998 == 1U;
    if(_S999)
    {
        uint _S1000 = extractBits_0(_S997, 5U, 5U);
        bool _S1001 = _S1000 == b_4;
        float _S1002 = _slang_select(_S1001, 1.0f,_S990);
        float3  _S1003 = safeDivide(_S993 * make_float3 (_S1002), chain_throughput_0);
        (&candidate_2)->radiance = _S1003;
    }
    else
    {
        bool _S1004 = prev_0->rough;
        if(_S1004)
        {
            uint _S1005 = insertBits_0(strata_0, b_4 + 1U, 5U, 5U);
            uint _S1006 = insertBits_0(_S1005, 3U, 10U, 2U);
            uint _S1007 = insertBits_0(_S1006, _S991, 15U, 3U);
            bool _S1008 = prev_0->inside;
            uint _S1009 = _slang_select(_S1008, 1U,0U);
            uint _S1010 = insertBits_0(_S1007, _S1009, 22U, 1U);
            (&candidate_2)->path = _S1010;
            (&candidate_2)->jac = prev_0->pdf;
            (&candidate_2)->dir = _S989;
        }
    }
    float3  _S1011 = _S993 * make_float3 (_S990);
    Reservoir _S1012 = withEnd(candidate_2, 3U, b_4, _S1011);
    offer(sel_3, _S1012, _S1011 * make_float3 (scale_3) / make_float3 (density_1));
    return _S986;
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
    float3  _S1013 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_3)->f = _S1013;
    float _S1014 = r_4.jac * shifted_0.jac;
    (&candidate_3)->jac = _S1014;
    offer(sel_4, candidate_3, make_float3 (mis_0) * shifted_0.f * make_float3 (r_4.w));
    return;
}

__device__ Reservoir finalize(Selection sel_5, float c_1)
{
    Reservoir r_5 = sel_5.r;
    float _S1015 = resamplingTarget((&r_5)->f);
    float _S1016 = sel_5.w_sum / _S1015;
    bool _S1017 = _S1015 > 0.0f;
    float _S1018 = _slang_select(_S1017, _S1016,0.0f);
    (&r_5)->w = _S1018;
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
    uint2  _S1019 = uint2 {global_invocation_id_0.x, global_invocation_id_0.y};
    int2  _S1020 = make_int2 ((int)_S1019.x, (int)_S1019.y);
    float3  _S1021 = make_float3 (0.0f);
    FKHit _S1022 = Hit_x24init_0(make_float2 (0.0f), 0U, 0U, 0U, 0.0f);
    Domain _S1023 = Domain_x24init_0(_S1021, _S1021, &_S1022, 0.0f, 0.0f);
    Domain dom_5 = _S1023;
    bool _S1024 = (fcptCurrentDomain((_S1020), (&dom_5)));
    bool _S1025 = !_S1024;
    if(_S1025)
    {
        Reservoir _S1026 = (Reservoir{});
        fcptStoreReservoirPrevious((_S1020), (_S1026), ((&dom_5)->hit));
        return;
    }
    Reservoir _S1027 = (fcptLoadReservoirTemporal((_S1020)));
    FixedArray<int2 , 3>  partners_0;
    uint t_7 = 0U;
    uint domains_0 = 0U;
    float count_3 = 0.0f;
    float c_sum_0 = _S1027.c;
    for(;;)
    {
        uint _S1028 = (fcptRestirNeighbours());
        if(t_7 < _S1028)
        {
        }
        else
        {
            break;
        }
        int2  _S1029 = partner_0(_S1020, t_7);
        partners_0[t_7] = _S1029;
        Domain neighbor_0 = _S1023;
        bool _S1030 = (fcptCurrentDomain((_S1029), (&neighbor_0)));
        if(_S1030)
        {
            uint domains_1 = domains_0 | (1U << t_7);
            float count_4 = count_3 + 1.0f;
            uint4  _S1031 = (fcptReservoirTemporal((_S1029), (0U)));
            float c_sum_1 = c_sum_0 + (U32_asfloat((_S1031.w)));
            domains_0 = domains_1;
            count_3 = count_4;
            c_sum_0 = c_sum_1;
        }
        uint t_8 = t_7 + 1U;
        t_7 = t_8;
    }
    float _S1032 = _S1027.c / (F32_max((count_3), (1.0f)));
    float _S1033 = resamplingTarget(_S1027.f);
    bool _S1034 = count_3 == 0.0f;
    float _S1035 = _slang_select(_S1034, 1.0f,0.0f);
    Selection _S1036 = (Selection{});
    Selection sel_6 = _S1036;
    uint _S1037 = (fcptFrame());
    uint _S1038 = hash(_S1037);
    uint _S1039 = global_invocation_id_0.x;
    uint2  _S1040 = (fcptRenderSize());
    uint _S1041 = stream(_S1038, _S1039 + _S1040.x * global_invocation_id_0.y);
    uint _S1042 = stream(_S1041, 195U);
    (&sel_6)->random_state = _S1042;
    t_7 = 0U;
    float canonical_mis_0 = _S1035;
    for(;;)
    {
        uint _S1043 = (fcptRestirNeighbours());
        if(t_7 < _S1043)
        {
        }
        else
        {
            break;
        }
        int2  _S1044 = partners_0[t_7];
        bool _S1045 = ((domains_0 >> t_7) & 1U) != 0U;
        if(_S1045)
        {
            Reservoir _S1046 = (fcptLoadReservoirTemporal((_S1044)));
            uint4  _S1047 = (fcptShiftData((_S1044), (t_7)));
            float4  _S1048 = asfloat_0(_S1047);
            uint4  _S1049 = (fcptShiftData((_S1020), (t_7)));
            float4  _S1050 = asfloat_0(_S1049);
            float _S1051 = (_S1046.c + _S1032) / c_sum_0;
            bool _S1052 = _S1033 > 0.0f;
            float canonical_mis_1;
            if(_S1052)
            {
                float _S1053 = _S1051 * _S1032 * _S1033;
                float _S1054 = _S1032 * _S1033;
                float _S1055 = resamplingTarget(float3 {_S1050.x, _S1050.y, _S1050.z});
                float canonical_mis_2 = canonical_mis_0 + _S1053 / (_S1054 + _S1046.c * _S1055);
                canonical_mis_1 = canonical_mis_2;
            }
            else
            {
                canonical_mis_1 = canonical_mis_0;
            }
            float _S1056 = resamplingTarget(_S1046.f);
            float3  _S1057 = float3 {_S1048.x, _S1048.y, _S1048.z};
            Shift _S1058 = Shift_x24init_0(_S1057, _S1048.w);
            float _S1059 = _S1051 * _S1046.c * _S1056;
            float _S1060 = _S1046.c * _S1056;
            float _S1061 = resamplingTarget(_S1057);
            offerShifted(&sel_6, _S1046, _S1058, _S1059 / (_S1060 + _S1032 * _S1061));
            canonical_mis_0 = canonical_mis_1;
        }
        uint t_9 = t_7 + 1U;
        t_7 = t_9;
    }
    offerShifted(&sel_6, _S1027, Shift_x24init_0(_S1027.f, 1.0f), canonical_mis_0);
    Reservoir _S1062 = finalize(sel_6, c_sum_0);
    fcptStoreReservoirPrevious((_S1020), (_S1062), ((&dom_5)->hit));
    fcptStorePreviousLayer((_S1020), (5U), (make_uint4 (asuint_0((&(&dom_5)->hit)->uv).x, asuint_0((&(&dom_5)->hit)->uv).y, 0U, 0U)));
    fcptAddColor((_S1020), (make_float4 ((&sel_6)->color.x, (&sel_6)->color.y, (&sel_6)->color.z, 0.0f)));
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
    uint _S1063 = queuedShift_0(workgroup_id_1, local_invocation_index_1);
    bool _S1064 = _S1063 != 4294967295U;
    if(_S1064)
    {
        uint2  _S1065 = make_uint2 (_S1063, _S1063 >> 14U) & make_uint2 (16383U);
        int2  _S1066 = make_int2 ((int)_S1065.x, (int)_S1065.y);
        ShiftJob _S1067 = (ShiftJob{});
        ShiftJob shift_job_0 = _S1067;
        Shift _S1068 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
        uint _S1069 = _S1063 >> 28U;
        bool _S1070 = spatialJob_0(_S1066, _S1069, &shift_job_0, true);
        Shift shifted_1;
        if(_S1070)
        {
            Domain _S1071 = (&shift_job_0)->dom;
            Reservoir _S1072 = (&shift_job_0)->r;
            Shift _S1073 = passShift_0(&_S1071, &_S1072);
            shifted_1 = _S1073;
        }
        else
        {
            shifted_1 = _S1068;
        }
        fcptStoreShiftData((_S1066), (_S1069), (make_uint4 (asuint_1(shifted_1.f).x, asuint_1(shifted_1.f).y, asuint_1(shifted_1.f).z, (F32_asuint((shifted_1.jac))))));
    }
    return;
}

static __device__ void restir_temporal_shift_0(uint3  workgroup_id_2, uint local_invocation_index_2)
{
    uint _S1074 = queuedShift_0(workgroup_id_2, local_invocation_index_2);
    bool _S1075 = _S1074 != 4294967295U;
    if(_S1075)
    {
        uint2  _S1076 = make_uint2 (_S1074, _S1074 >> 14U) & make_uint2 (16383U);
        int2  _S1077 = make_int2 ((int)_S1076.x, (int)_S1076.y);
        int2  _S1078 = storedNeighbor_0(_S1077);
        uint _S1079 = _S1074 >> 28U;
        Shift _S1080 = temporalShiftAt_0(_S1077, _S1078, _S1079);
        fcptStoreTemporalShift((_S1077), (_S1079), (make_uint4 (asuint_1(_S1080.f).x, asuint_1(_S1080.f).y, asuint_1(_S1080.f).z, (F32_asuint((_S1080.jac))))));
    }
    return;
}

static __device__ float interpolate_0(float a_8, float b_5, float t_10)
{
    return a_8 + (b_5 - a_8) * t_10;
}

static __device__ void restir_temporal_0(uint3  global_invocation_id_1)
{
    uint2  _S1081 = uint2 {global_invocation_id_1.x, global_invocation_id_1.y};
    int2  _S1082 = make_int2 ((int)_S1081.x, (int)_S1081.y);
    float3  _S1083 = make_float3 (0.0f);
    FKHit _S1084 = Hit_x24init_0(make_float2 (0.0f), 0U, 0U, 0U, 0.0f);
    Domain _S1085 = Domain_x24init_0(_S1083, _S1083, &_S1084, 0.0f, 0.0f);
    Domain dom_6 = _S1085;
    bool _S1086 = (fcptCurrentDomain((_S1082), (&dom_6)));
    bool _S1087 = !_S1086;
    if(_S1087)
    {
        Reservoir _S1088 = (Reservoir{});
        fcptStoreReservoirTemporal((_S1082), (_S1088), ((&dom_6)->hit));
        return;
    }
    Reservoir _S1089 = (fcptLoadReservoirInitial((_S1082)));
    bool _S1090 = (fcptTemporalQueued());
    bool _S1091 = (fcptSceneUnchanged());
    bool _S1092;
    if(_S1091)
    {
        _S1092 = true;
    }
    else
    {
        _S1092 = !_S1090;
    }
    int2  _S1093;
    if(_S1092)
    {
        int2  _S1094 = sampleNeighbor_0(_S1082, _S1089.seed);
        _S1093 = _S1094;
    }
    else
    {
        int2  _S1095 = storedNeighbor_0(_S1082);
        _S1093 = _S1095;
    }
    bool _S1096 = (_S1093.x) >= int(0);
    Reservoir r_6;
    if(_S1096)
    {
        Reservoir _S1097 = (fcptLoadReservoirPrevious((_S1093)));
        float _S1098 = (F32_min((_S1097.c), (20.0f)));
        uint _S1099 = (fcptRestirDecorrelation());
        bool _S1100 = _S1099 == 1U;
        float c_t_0;
        if(_S1100)
        {
            uint4  _S1101 = (fcptDuplication((_S1093)));
            float _S1102 = (U32_asfloat((_S1101.x)));
            float _S1103 = interpolate_0(20.0f, 1.0f, (F32_pow((_S1102), (0.10000000149011612f))));
            float _S1104 = (F32_min((_S1097.c), (_S1103)));
            c_t_0 = _S1104;
        }
        else
        {
            c_t_0 = _S1098;
        }
        bool _S1105 = (fcptSceneUnchanged());
        float4  _S1106 = make_float4 (_S1097.f.x, _S1097.f.y, _S1097.f.z, 1.0f);
        bool _S1107 = !_S1105;
        if(_S1107)
        {
            _S1092 = _S1090;
        }
        else
        {
            _S1092 = false;
        }
        float4  to_current_0;
        if(_S1092)
        {
            uint4  _S1108 = (fcptTemporalShift((_S1082), (0U)));
            float4  _S1109 = asfloat_0(_S1108);
            to_current_0 = _S1109;
        }
        else
        {
            if(_S1107)
            {
                _S1092 = !_S1090;
            }
            else
            {
                _S1092 = false;
            }
            if(_S1092)
            {
                Shift _S1110 = temporalShiftAt_0(_S1082, _S1093, 0U);
                float4  _S1111 = make_float4 (_S1110.f.x, _S1110.f.y, _S1110.f.z, _S1110.jac);
                to_current_0 = _S1111;
            }
            else
            {
                to_current_0 = _S1106;
            }
        }
        Domain own_1 = _S1085;
        if(_S1105)
        {
            _S1092 = true;
        }
        else
        {
            bool _S1112 = (fcptPreviousScenes());
            bool _S1113 = !_S1112;
            if(_S1113)
            {
                _S1092 = (_S1089.w) > 0.0f;
            }
            else
            {
                _S1092 = false;
            }
            if(_S1092)
            {
                bool _S1114 = (fcptStoredDomainInitial((_S1082), (_S1089.seed), (&own_1)));
                _S1092 = _S1114;
            }
            else
            {
                _S1092 = false;
            }
            if(_S1092)
            {
                Domain _S1115 = (fcptPreviousDomain((_S1093), (_S1089.seed)));
                Domain _S1116 = _S1115;
                Domain _S1117 = own_1;
                bool _S1118 = sameDomain_0(&_S1116, &_S1117);
                _S1092 = _S1118;
            }
            else
            {
                _S1092 = false;
            }
        }
        float4  _S1119 = make_float4 (_S1089.f.x, _S1089.f.y, _S1089.f.z, 1.0f);
        bool _S1120 = !_S1092;
        if(_S1120)
        {
            _S1092 = _S1090;
        }
        else
        {
            _S1092 = false;
        }
        float4  to_previous_0;
        if(_S1092)
        {
            uint4  _S1121 = (fcptTemporalShift((_S1082), (1U)));
            float4  _S1122 = asfloat_0(_S1121);
            to_previous_0 = _S1122;
        }
        else
        {
            if(_S1120)
            {
                _S1092 = !_S1090;
            }
            else
            {
                _S1092 = false;
            }
            if(_S1092)
            {
                Shift _S1123 = temporalShiftAt_0(_S1082, _S1093, 1U);
                float4  _S1124 = make_float4 (_S1123.f.x, _S1123.f.y, _S1123.f.z, _S1123.jac);
                to_previous_0 = _S1124;
            }
            else
            {
                to_previous_0 = _S1119;
            }
        }
        float _S1125 = resamplingTarget(_S1089.f);
        float _S1126 = resamplingTarget(_S1097.f);
        Selection _S1127 = (Selection{});
        Selection sel_7 = _S1127;
        uint _S1128 = (fcptFrame());
        uint _S1129 = hash(_S1128);
        uint _S1130 = global_invocation_id_1.x;
        uint2  _S1131 = (fcptRenderSize());
        uint _S1132 = stream(_S1129, _S1130 + _S1131.x * global_invocation_id_1.y);
        uint _S1133 = stream(_S1132, 194U);
        (&sel_7)->random_state = _S1133;
        float _S1134 = _S1089.c * _S1125;
        float4  _S1135 = to_previous_0;
        float _S1136 = resamplingTarget(float3 {_S1135.x, _S1135.y, _S1135.z});
        float _S1137 = _S1134 / (_S1134 + c_t_0 * _S1136);
        float _S1138 = c_t_0 * _S1126;
        float4  _S1139 = to_current_0;
        float3  _S1140 = float3 {_S1139.x, _S1139.y, _S1139.z};
        float _S1141 = resamplingTarget(_S1140);
        float _S1142 = _S1138 / (_S1138 + _S1089.c * _S1141);
        float2  _S1143 = make_float2 (_S1137, _S1142);
        offerShifted(&sel_7, _S1089, Shift_x24init_0(_S1089.f, 1.0f), _S1137);
        offerShifted(&sel_7, _S1097, Shift_x24init_0(_S1140, to_current_0.w), _S1142);
        Reservoir _S1144 = finalize(sel_7, _S1089.c + c_t_0);
        r_6 = _S1144;
    }
    else
    {
        r_6 = _S1089;
    }
    fcptStoreReservoirTemporal((_S1082), (r_6), ((&dom_6)->hit));
    return;
}

__device__ uint noiseOrigin(uint2  p_13, uint k_1)
{
    uint _S1145 = ((p_13.x) >> 11U) | (((p_13.y) >> 11U) << 4U);
    uint _S1146 = 8192U + (k_1 >> 10U) + (_S1145 << 20U);
    uint _S1147 = (fkBlueNoiseSize());
    uint2  _S1148 = noiseOffset(_S1146, _S1147);
    uint2  _S1149 = (p_13 + _S1148) & make_uint2 (2047U);
    return ((_S1149.x) | ((_S1149.y) << 11U)) | ((k_1 & 1023U) << 22U);
}

__device__ uint wavelengthStratum(uint pixel_0, uint n_9)
{
    uint _S1150 = stream(pixel_0, 512U);
    return (_S1150 + n_9 * 2654435769U) >> 25U;
}

static __device__ void restir_initial_0(uint3  global_invocation_id_2)
{
    uint2  _S1151 = uint2 {global_invocation_id_2.x, global_invocation_id_2.y};
    int2  _S1152 = make_int2 ((int)_S1151.x, (int)_S1151.y);
    float3  _S1153 = make_float3 (0.0f);
    FKHit _S1154 = Hit_x24init_0(make_float2 (0.0f), 0U, 0U, 0U, 0.0f);
    Domain _S1155 = Domain_x24init_0(_S1153, _S1153, &_S1154, 0.0f, 0.0f);
    Domain dom_7 = _S1155;
    bool _S1156 = (fcptCurrentDomain((_S1152), (&dom_7)));
    bool _S1157 = !_S1156;
    if(_S1157)
    {
        Reservoir _S1158 = (Reservoir{});
        fcptStoreReservoirInitial((_S1152), (_S1158), ((&dom_7)->hit));
        return;
    }
    uint _S1159 = global_invocation_id_2.x;
    uint2  _S1160 = (fcptRenderSize());
    uint _S1161 = _S1159 + _S1160.x * global_invocation_id_2.y;
    uint _S1162 = (fcptFrame());
    uint _S1163 = hash(_S1162);
    uint _S1164 = stream(_S1163, _S1161);
    Selection _S1165 = (Selection{});
    Selection initial_0 = _S1165;
    uint _S1166 = stream(_S1164, 193U);
    (&initial_0)->random_state = _S1166;
    bool _S1167 = (fcptRestirUsed());
    bool _S1168 = !_S1167;
    (&initial_0)->sums = _S1168;
    uint _S1169 = stream(_S1164, 0U);
    (&(&initial_0)->r)->seed = _S1169;
    FKHit _S1170 = (&dom_7)->hit;
    uint _S1171 = (fcptSamples());
    float _S1172 = 1.0f / float(_S1171);
    FKHit hit_2 = _S1170;
    uint i_19 = 0U;
    float3  seen_1 = _S1153;
    for(;;)
    {
        uint _S1173 = (fcptSamples());
        if(i_19 < _S1173)
        {
        }
        else
        {
            break;
        }
        Reservoir _S1174 = (Reservoir{});
        Reservoir r_7 = _S1174;
        uint _S1175 = (fcptFrame());
        uint _S1176 = (fcptSamples());
        uint _S1177 = _S1175 * _S1176 + i_19;
        uint _S1178 = noiseOrigin(_S1151, _S1177);
        (&r_7)->seed = _S1178;
        uint _S1179 = insertBits_0(0U, 1U, 24U, 1U);
        uint _S1180 = wavelengthStratum(_S1161, _S1177);
        uint _S1181 = insertBits_0(_S1179, _S1180, 25U, 7U);
        (&r_7)->path = _S1181;
        Domain path_0 = dom_7;
        bool _S1182 = seedDomain_0(_S1152, (&r_7)->seed, &path_0);
        bool _S1183 = !_S1182;
        if(_S1183)
        {
            float3  _S1184 = (fcptMissed((_S1152), (path_0), (_S1172)));
            float3  seen_2 = seen_1 + _S1184;
            seen_1 = seen_2;
            uint i_20 = i_19 + 1U;
            i_19 = i_20;
            continue;
        }
        Domain _S1185 = path_0;
        Reservoir _S1186 = r_7;
        Shift _S1187 = passWalk_0(&_S1185, &_S1186, false, _S1172, &initial_0);
        bool _S1188 = ((&(&initial_0)->r)->seed) == ((&r_7)->seed);
        FKHit hit_3;
        if(_S1188)
        {
            FKHit _S1189 = (&path_0)->hit;
            hit_3 = _S1189;
        }
        else
        {
            hit_3 = hit_2;
        }
        hit_2 = hit_3;
        uint i_20 = i_19 + 1U;
        i_19 = i_20;
    }
    uint _S1190 = (fcptSamples());
    float3  seen_3 = seen_1 + (&initial_0)->glow / make_float3 (float(_S1190));
    float3  _S1191 = seen_3 + (&initial_0)->color;
    bool _S1192 = (&initial_0)->sums;
    float3  _S1193 = _slang_select(_S1192, _S1191,seen_3);
    fcptAddColor((_S1152), (make_float4 (_S1193.x, _S1193.y, _S1193.z, 1.0f)));
    Reservoir _S1194 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S1152), (_S1194), (hit_2));
    return;
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_2, float3  origin_5, float3  smooth_n_3, float3  start_5)
{
    NEEVertex _S1195;
    (&_S1195)->none = none_0;
    (&_S1195)->pdf = pdf_2;
    (&_S1195)->origin = origin_5;
    (&_S1195)->smooth_n = smooth_n_3;
    (&_S1195)->start = start_5;
    return _S1195;
}

static __device__ Vertex Vertex_x24init_0(bool rough_0, uint lobe_1, float pdf_3, float cos_0, bool inside_0)
{
    Vertex _S1196;
    (&_S1196)->rough = rough_0;
    (&_S1196)->lobe = lobe_1;
    (&_S1196)->pdf = pdf_3;
    (&_S1196)->cos = cos_0;
    (&_S1196)->inside = inside_0;
    return _S1196;
}

__device__ uint noiseAddress(uint origin_6, uint bounce_0)
{
    uint2  _S1197 = make_uint2 (origin_6 & 2047U, (origin_6 >> 11U) & 2047U);
    uint _S1198 = 64U + bounce_0 * 17U;
    uint _S1199 = (fkBlueNoiseSize());
    uint2  _S1200 = noiseOffset(_S1198, _S1199);
    uint2  _S1201 = (_S1197 + _S1200) & make_uint2 (2047U);
    return ((_S1201.x) | ((_S1201.y) << 11U)) | ((origin_6 >> 22U) << 22U);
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
    float3  _S1202 = exp_0(- scatter_0 * make_float3 (distance_2));
    float3  _S1203 = make_float3 (3.0f) * exp_0(- extinction_0 * make_float3 (distance_2));
    float3  _S1204 = _S1203 / make_float3 (_S1202.x + _S1202.y + _S1202.z);
    float3  _S1205 = scatter_0 * _S1203 / make_float3 (dot_0(scatter_0, _S1202));
    float3  _S1206 = _slang_select(scatters_0, _S1205,_S1204);
    return _S1206;
}

static __device__ uint arrivalLobe_0(uint b_6, uint prev_lobe_0)
{
    bool _S1207 = b_6 > 0U;
    uint _S1208 = _slang_select(_S1207, prev_lobe_0,3U);
    return _S1208;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_1, uint depth_2, uint lobe_2, bool surface_4, float length_2, float width_1, FKHit * own_2, bool fiber_0)
{
    ShadowContext _S1209;
    (&_S1209)->extinction_behind = extinction_behind_0;
    (&_S1209)->extinction_front = extinction_front_0;
    (&_S1209)->fillings = fillings_0;
    (&_S1209)->side = side_1;
    (&_S1209)->depth = depth_2;
    (&_S1209)->lobe = lobe_2;
    (&_S1209)->surface = surface_4;
    (&_S1209)->length = length_2;
    (&_S1209)->width = width_1;
    (&_S1209)->own = *own_2;
    (&_S1209)->fiber = fiber_0;
    return _S1209;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1210 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1210)
    {
        return 0.07957746833562851f;
    }
    float _S1211 = g_0 * g_0;
    float _S1212 = 1.0f + _S1211 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1211) * 0.25f * 0.31830987334251404f / (_S1212 * (F32_sqrt((_S1212))));
}

__device__ float survivalProbability(float3  throughput_1, float density_2)
{
    return (F32_min(((F32_max(((F32_max((throughput_1.x), ((F32_max((throughput_1.y), (throughput_1.z)))))) / density_2), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_4)
{
    float2  _S1213 = drawPair(random_state_4, 11U);
    float _S1214 = 1.0f - 2.0f * _S1213.x;
    float _S1215 = (F32_sqrt(((F32_max((1.0f - _S1214 * _S1214), (0.0f))))));
    float _S1216 = 6.28318548202514648f * _S1213.y;
    return make_float3 (_S1215 * (F32_cos((_S1216))), _S1215 * (F32_sin((_S1216))), _S1214);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_11, uint random_state_5, float * pdf_4)
{
    bool _S1217 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1217)
    {
        *pdf_4 = 0.07957746833562851f;
        float3  _S1218 = isotropic_0(random_state_5);
        return _S1218;
    }
    float2  _S1219 = drawPair(random_state_5, 11U);
    float _S1220 = g_1 * g_1;
    float _S1221 = 2.0f * g_1;
    float _S1222 = (1.0f - _S1220) / (1.0f - g_1 + _S1221 * _S1219.x);
    float _S1223 = clamp_0((1.0f + _S1220 - _S1222 * _S1222) / _S1221, -1.0f, 1.0f);
    float _S1224 = (F32_sqrt(((F32_max((1.0f - _S1223 * _S1223), (0.0f))))));
    float _S1225 = 6.28318548202514648f * _S1219.y;
    float _S1226 = phaseHG_0(g_1, _S1223);
    *pdf_4 = _S1226;
    float3  _S1227 = tangentToWorld(make_float3 (_S1224 * (F32_cos((_S1225))), _S1223, _S1224 * (F32_sin((_S1225)))), dir_11);
    float3  _S1228 = ((((_S1227)) * make_float3(rnorm3df(((_S1227)).x, ((_S1227)).y, ((_S1227)).z))));
    return _S1228;
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_1, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_1, float velvet_0, float3  toon_2, float dispersion_0, float coat_3, float coat_roughness_0, float coat_ior_0, float3  coat_tint_0, float3  coat_normal_0)
{
    BSDFMaterial _S1229;
    (&_S1229)->albedo = albedo_1;
    (&_S1229)->emissive = emissive_1;
    (&_S1229)->roughness = roughness_0;
    (&_S1229)->metallic = metallic_0;
    (&_S1229)->transmission = transmission_0;
    (&_S1229)->ior = ior_1;
    (&_S1229)->absorption = absorption_0;
    (&_S1229)->specular_tint = specular_tint_0;
    (&_S1229)->specular_level = specular_level_0;
    (&_S1229)->translucent = translucent_0;
    (&_S1229)->sheen = sheen_2;
    (&_S1229)->sheen_roughness = sheen_roughness_0;
    (&_S1229)->anisotropy = anisotropy_0;
    (&_S1229)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1229)->tangent = tangent_1;
    (&_S1229)->velvet = velvet_0;
    (&_S1229)->toon = toon_2;
    (&_S1229)->dispersion = dispersion_0;
    (&_S1229)->coat = coat_3;
    (&_S1229)->coat_roughness = coat_roughness_0;
    (&_S1229)->coat_ior = coat_ior_0;
    (&_S1229)->coat_tint = coat_tint_0;
    (&_S1229)->coat_normal = coat_normal_0;
    return _S1229;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1230;
    (&_S1230)->scatter = scatter_1;
    (&_S1230)->extinction = extinction_1;
    (&_S1230)->g = g_2;
    return _S1230;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_4, float3  geometry_n_2, float geometry_offset_2, BSDFMaterial * material_15, bool skip_0, uint random_state_6, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0)
{
    FKSurface _S1231;
    (&_S1231)->smooth_n = smooth_n_4;
    (&_S1231)->geometry_n = geometry_n_2;
    (&_S1231)->geometry_offset = geometry_offset_2;
    (&_S1231)->material = *material_15;
    (&_S1231)->skip = skip_0;
    (&_S1231)->random_state = random_state_6;
    (&_S1231)->coverage = coverage_0;
    (&_S1231)->encloses = encloses_0;
    (&_S1231)->volume = *volume_0;
    (&_S1231)->fills = fills_0;
    (&_S1231)->hair = hair_0;
    return _S1231;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_5, float u_1)
{
    float _S1232 = surface_5->coverage;
    bool _S1233 = u_1 < _S1232;
    if(_S1233)
    {
        return *surface_5;
    }
    float3  _S1234 = make_float3 (0.0f);
    float3  _S1235 = make_float3 (1.0f);
    BSDFMaterial _S1236 = Material_x24init_0(_S1234, _S1234, 0.0f, 0.0f, 0.0f, 0.0f, _S1234, _S1235, 1.0f, _S1234, _S1234, 0.5f, 0.0f, 0.0f, _S1234, 0.0f, _S1234, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1235, _S1234);
    BSDFMaterial material_16 = _S1236;
    (&material_16)->albedo = _S1235;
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
    bool _S1237 = transmission_1 > 0.0f;
    bool _S1238;
    if(_S1237)
    {
        _S1238 = true;
    }
    else
    {
        _S1238 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1239 = _slang_select(_S1238, 1.0f,-1.0f);
    return _S1239;
}

static __device__ bool arrivesBehind_0(float3  dir_12, float3  n_10)
{
    return (dot_0(dir_12, n_10)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_6, float3  dir_13)
{
    float3  _S1240 = surface_6->geometry_n;
    float _S1241 = facingSign((&surface_6->material)->transmission, surface_6->geometry_n, dir_13);
    FKSurface faced_0 = *surface_6;
    float3  _S1242 = surface_6->smooth_n * make_float3 (_S1241);
    (&faced_0)->smooth_n = _S1242;
    float3  _S1243 = _S1240 * make_float3 (_S1241);
    (&faced_0)->geometry_n = _S1243;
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
    float3  _S1244 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_3) * log_0(_S1244));
}

__device__ bool dispersive(BSDFMaterial material_17)
{
    bool _S1245 = (material_17.dispersion) > 0.0f;
    bool _S1246;
    if(_S1245)
    {
        _S1246 = (material_17.ior) != 1.0f;
    }
    else
    {
        _S1246 = false;
    }
    return _S1246;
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
        uint _S1247 = (low_1 + high_1 + 1U) / 2U;
        bool _S1248 = (WAVELENGTH_CDF_0[_S1247]) <= u_2;
        if(_S1248)
        {
            low_1 = _S1247;
        }
        else
        {
            uint _S1249 = _S1247 - 1U;
            high_1 = _S1249;
        }
    }
    uint _S1250 = low_1;
    float _S1251 = WAVELENGTH_CDF_0[low_1 + 1U] - WAVELENGTH_CDF_0[low_1];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_1) + (u_2 - WAVELENGTH_CDF_0[_S1250]) / _S1251), _S1251 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_6)
{
    float _S1252 = clamp_0((wavelength_6 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1253 = (U32_min((uint(_S1252)), (79U)));
    uint _S1254 = 3U * _S1253;
    float3  _S1255 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1254], WAVELENGTH_WEIGHTS_0[_S1254 + 1U], WAVELENGTH_WEIGHTS_0[_S1254 + 2U]);
    float3  _S1256 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1254 + 3U], WAVELENGTH_WEIGHTS_0[_S1254 + 4U], WAVELENGTH_WEIGHTS_0[_S1254 + 5U]);
    return _S1255 + (_S1256 - _S1255) * make_float3 (_S1252 - float(_S1253));
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_18)
{
    float _S1257 = rgb_to_greyscale(material_18->translucent);
    return _S1257 > 0.0f;
}

__device__ float dispersedIor(float ior_2, float dispersion_1, float wavelength_7)
{
    bool _S1258 = !(dispersion_1 > 0.0f);
    if(_S1258)
    {
        return ior_2;
    }
    float _S1259 = (ior_2 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    return ior_2 + _S1259 * (1.0f / (wavelength_7 * wavelength_7) - 2.89662933349609375f);
}

__device__ float2  vertexEta(BSDFMaterial material_19, float n_dot_v_0)
{
    bool _S1260 = n_dot_v_0 < 0.0f;
    float _S1261 = _slang_select(_S1260, material_19.ior,1.0f);
    float _S1262 = _slang_select(_S1260, 1.0f,material_19.ior);
    return make_float2 (_S1261, _S1262);
}

__device__ float2  wavelengthEta(BSDFMaterial material_20, float n_dot_v_1, float wavelength_8)
{
    BSDFMaterial refractive_0 = material_20;
    bool _S1263 = wavelength_8 > 0.0f;
    if(_S1263)
    {
        float _S1264 = dispersedIor(material_20.ior, material_20.dispersion, wavelength_8);
        (&refractive_0)->ior = _S1264;
    }
    float2  _S1265 = vertexEta(refractive_0, n_dot_v_1);
    return _S1265;
}

static __device__ Facets Facets_x24init_0(float3  h_4, float3  coat_h_3)
{
    Facets _S1266;
    (&_S1266)->h = h_4;
    (&_S1266)->coat_h = coat_h_3;
    return _S1266;
}

static __device__ float unshared_0(float x_23)
{
    return x_23;
}

__device__ float3  sampleGGXVNDF(float3  Ve_0, float alpha_5, float U1_0, float U2_0)
{
    float3  _S1267 = make_float3 (alpha_5 * Ve_0.x, alpha_5 * Ve_0.y, Ve_0.z);
    float3  _S1268 = ((((_S1267)) * make_float3(rnorm3df(((_S1267)).x, ((_S1267)).y, ((_S1267)).z))));
    float _S1269 = _S1268.x;
    float _S1270 = _S1268.y;
    float _S1271 = _S1269 * _S1269 + _S1270 * _S1270;
    float3  _S1272 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S1273 = make_float3 (- _S1270, _S1269, 0.0f);
    float _S1274 = (rsqrtf((_S1271)));
    float3  _S1275 = _S1273 * make_float3 (_S1274);
    bool _S1276 = _S1271 > 0.0f;
    float3  _S1277 = _slang_select(_S1276, _S1275,_S1272);
    float3  _S1278 = cross_0(_S1268, _S1277);
    float _S1279 = (F32_sqrt((U1_0)));
    float _S1280 = 6.28318548202514648f * U2_0;
    float _S1281 = _S1279 * (F32_cos((_S1280)));
    float t2_0 = _S1279 * (F32_sin((_S1280)));
    float _S1282 = 0.5f * (1.0f + _S1268.z);
    float t2_1 = (1.0f - _S1282) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S1281 * _S1281)))))) + _S1282 * t2_0;
    float3  _S1283 = make_float3 (_S1281) * _S1277 + make_float3 (t2_1) * _S1278;
    float _S1284 = unshared_0(_S1281);
    float _S1285 = unshared_0(_S1281);
    float3  _S1286 = _S1283 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S1284 * _S1285 - t2_1 * t2_1))))))) * _S1268;
    float3  _S1287 = make_float3 (alpha_5 * _S1286.x, alpha_5 * _S1286.y, (F32_max((0.0f), (_S1286.z))));
    float3  _S1288 = ((((_S1287)) * make_float3(rnorm3df(((_S1287)).x, ((_S1287)).y, ((_S1287)).z))));
    return _S1288;
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_8, float3  n_i_10, float alpha_6, AnisotropicFrame frame_4, uint * random_state_7, uint first_2)
{
    float2  _S1289 = drawPair(*random_state_7, first_2);
    bool _S1290 = !((frame_4.alphas.x) > 0.0f);
    float3  tangent_2;
    float2  alphas_3;
    if(_S1290)
    {
        float3  a_9 = make_float3 (0.0f, 1.0f, 0.0f);
        bool _S1291 = (F32_abs((dot_0(n_i_10, a_9)))) > 0.9999847412109375f;
        if(_S1291)
        {
            float3  _S1292 = make_float3 (1.0f, 0.0f, 0.0f);
            tangent_2 = _S1292;
        }
        else
        {
            tangent_2 = a_9;
        }
        float3  _S1293 = cross_0(n_i_10, tangent_2);
        float3  _S1294 = ((((_S1293)) * make_float3(rnorm3df(((_S1293)).x, ((_S1293)).y, ((_S1293)).z))));
        float2  _S1295 = make_float2 (alpha_6);
        tangent_2 = _S1294;
        alphas_3 = _S1295;
    }
    else
    {
        tangent_2 = frame_4.tangent;
        alphas_3 = frame_4.alphas;
    }
    float3  _S1296 = anisotropicLocal(v_8, tangent_2, n_i_10);
    float _S1297 = alphas_3.x;
    float _S1298 = alphas_3.y;
    float3  _S1299 = sampleGGXVNDF(make_float3 (_S1297 * _S1296.x, _S1298 * _S1296.y, _S1296.z), 1.0f, _S1289.x, _S1289.y);
    float3  _S1300 = make_float3 (_S1297 * _S1299.x, _S1298 * _S1299.y, _S1299.z);
    float3  _S1301 = ((((_S1300)) * make_float3(rnorm3df(((_S1300)).x, ((_S1300)).y, ((_S1300)).z))));
    return make_float3 (_S1301.x) * tangent_2 + make_float3 (_S1301.y) * cross_0(n_i_10, tangent_2) + make_float3 (_S1301.z) * n_i_10;
}

__device__ __forceinline__ float3  coatHalf(float3  v_9, CoatFrame coat_frame_4, uint random_state_8)
{
    bool _S1302 = !((dot_0(coat_frame_4.normal, v_9)) > 0.0f);
    if(_S1302)
    {
        return make_float3 (0.0f);
    }
    uint state_2 = random_state_8;
    float3  _S1303 = sampleHalfVector(v_9, coat_frame_4.normal, coat_frame_4.alpha, AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f)), &state_2, 1U);
    return _S1303;
}

__device__ __forceinline__ Facets drawFacets(float3  in_dir_6, float3  n_11, BSDFMaterial material_21, uint random_state_9)
{
    float3  _S1304 = negate_0(in_dir_6);
    float _S1305 = sign_0(dot_0(n_11, _S1304));
    float3  _S1306 = n_11 * make_float3 (_S1305);
    uint state_3 = random_state_9;
    float _S1307 = material_21.roughness;
    float _S1308 = _S1307 * _S1307;
    AnisotropicFrame _S1309 = anisotropicFrame(material_21, _S1306);
    float3  _S1310 = sampleHalfVector(_S1304, _S1306, _S1308, _S1309, &state_3, 0U);
    CoatFrame _S1311 = coatFrame(material_21, _S1306);
    float3  _S1312 = coatHalf(_S1304, _S1311, random_state_9);
    return Facets_x24init_0(_S1310, _S1312);
}

__device__ bool neeDecision(BSDFMaterial material_22, float n_dot_v_2, float eta_i_5, float eta_o_4)
{
    float _S1313 = fresnel((F32_abs((n_dot_v_2))), eta_i_5, eta_o_4);
    float3  _S1314 = mix_0(make_float3 (_S1313), material_22.albedo, material_22.metallic);
    float _S1315 = rgb_to_greyscale(_S1314);
    float _S1316 = (F32_max(((1.0f - _S1315) * (1.0f - material_22.metallic) * (1.0f - material_22.transmission)), (0.0f)));
    bool _S1317 = _S1316 > 0.03999999910593033f;
    bool _S1318;
    if(_S1317)
    {
        _S1318 = true;
    }
    else
    {
        _S1318 = (material_22.roughness) > 0.10000000149011612f;
    }
    return _S1318;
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
    MediumSides _S1319;
    (&_S1319)->behind = *behind_1;
    (&_S1319)->front = *front_0;
    (&_S1319)->fillings = fillings_1;
    (&_S1319)->face = face_1;
    return _S1319;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_7, FKMedium * medium_0, uint filling_0, float3  dir_14, FKMedium * outside_0)
{
    float3  _S1320 = surface_7->geometry_n;
    MediumSides _S1321 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_7->geometry_n);
    MediumSides sides_0 = _S1321;
    bool _S1322 = surface_7->encloses;
    if(_S1322)
    {
        (&sides_0)->behind = surface_7->volume;
        *&((&(&sides_0)->fillings)->x) = surface_7->fills;
        bool _S1323 = (dot_0(dir_14, _S1320)) > 0.0f;
        if(_S1323)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_8, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_15, uint depth_3, uint lobe_3, float length_3, float width_2, FKHit * own_3, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1324 = surface_8->geometry_n;
    ShadowContext _S1325 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_8->geometry_n, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
    bool _S1326 = surface_8->encloses;
    ShadowContext context_4;
    if(_S1326)
    {
        FKSurface faced_1 = *surface_8;
        float3  _S1327 = - _S1324;
        float3  _S1328 = _slang_select(turned_0, _S1327,_S1324);
        (&faced_1)->geometry_n = _S1328;
        FKMedium _S1329 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1330 = faced_1;
        FKMedium _S1331 = _S1329;
        MediumSides _S1332 = mediumSides_0(&_S1330, &_S1331, filling_1, dir_15, outside_1);
        ShadowContext _S1333 = ShadowContext_x24init_0(_S1332.behind.extinction, _S1332.front.extinction, _S1332.fillings, _S1324, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
        if(turned_0)
        {
            uint2  _S1334 = _S1332.fillings;
            ShadowContext _S1335 = ShadowContext_x24init_0(_S1332.front.extinction, _S1332.behind.extinction, uint2 {_S1334.y, _S1334.x}, _S1324, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
            context_4 = _S1335;
        }
        else
        {
            context_4 = _S1333;
        }
    }
    else
    {
        context_4 = _S1325;
    }
    return context_4;
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_7, TreeSample * light_2, float3  smooth_n_5, float3  geometry_n_3, BSDFMaterial * material_23, float eta_i_6, float eta_o_5, bool competing_1, Facets * facets_3)
{
    float3  _S1336 = light_2->dir;
    bool _S1337 = (dot_0(geometry_n_3, - in_dir_7) * dot_0(geometry_n_3, light_2->dir)) <= 0.0f;
    FixedArray<float3 , 6>  throughputs_1;
    FixedArray<float, 6>  pdfs_4;
    BSDF(in_dir_7, _S1336, smooth_n_5, *material_23, eta_i_6, eta_o_5, _S1337, *facets_3, &throughputs_1, &pdfs_4);
    bool _S1338;
    if(competing_1)
    {
        _S1338 = (light_2->density) != 0.0f;
    }
    else
    {
        _S1338 = false;
    }
    float3  _S1339 = make_float3 (0.0f);
    uint i_24 = 0U;
    float3  f_7 = _S1339;
    for(;;)
    {
        if(i_24 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1340 = (pdfs_4[i_24]) > 0.0f;
        if(_S1340)
        {
            float3  f_8;
            if(_S1338)
            {
                float _S1341 = light_2->density;
                float _S1342 = pdfs_4[i_24] / light_2->density;
                float3  f_9 = f_7 + throughputs_1[i_24] * make_float3 (pdfs_4[i_24]) / make_float3 (_S1341 * (1.0f + _S1342 * _S1342));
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
    float3  _S1343 = f_7 * light_2->radiance;
    float3  _S1344 = _S1343 * make_float3 (light_2->density);
    float3  _S1345 = _slang_select(_S1338, _S1344,_S1343);
    return _S1345;
}

__device__ float3  skyBSDF(float3  in_dir_8, float3  dir_16, FKSurface surface_9, BSDFMaterial material_24, float2  eta_3, bool is_inside_4, Facets facets_4, float pdf_5)
{
    FKSurface _S1346 = surface_9;
    BSDFMaterial _S1347 = material_24;
    Facets _S1348 = facets_4;
    FixedArray<float3 , 6>  terms_3;
    FixedArray<float, 6>  pdfs_5;
    float3  _S1349 = skyLobes_0(in_dir_8, dir_16, &_S1346, &_S1347, eta_3, is_inside_4, &_S1348, pdf_5, &terms_3, &pdfs_5);
    return _S1349;
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_2, uint random_state_10, bool refracted_6, uint lobe_4, float pdf_6)
{
    SampleBSDF _S1350;
    (&_S1350)->unit_direction = unit_direction_1;
    (&_S1350)->throughput = throughput_2;
    (&_S1350)->random_state = random_state_10;
    (&_S1350)->refracted = refracted_6;
    (&_S1350)->lobe = lobe_4;
    (&_S1350)->pdf = pdf_6;
    return _S1350;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_10, float3  n_i_11, float n_i_dot_v_3, BSDFMaterial material_25, Weights w_14, uint random_state_11)
{
    float2  _S1351 = drawPair(random_state_11, 3U);
    float _S1352 = _S1351.x;
    float _S1353 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1352 * _S1352))))));
    float _S1354 = 6.28318548202514648f * _S1351.y;
    float3  _S1355 = tangentToWorld(make_float3 (_S1353 * (F32_cos((_S1354))), _S1352, _S1353 * (F32_sin((_S1354)))), n_i_11);
    float3  _S1356 = _S1355 + v_10;
    float3  _S1357 = ((((_S1356)) * make_float3(rnorm3df(((_S1356)).x, ((_S1356)).y, ((_S1356)).z))));
    float3  _S1358 = sheenVelvetBSDF(_S1355, v_10, _S1357, n_i_11, material_25, w_14);
    float _S1359 = sheenVelvetPDF(_S1352, n_i_dot_v_3, w_14);
    return SampleBSDF_x24init_0(_S1355, _S1358, random_state_11, false, 4U, _S1359);
}

__device__ __forceinline__ SampleBSDF coatSample(float3  in_dir_9, float3  v_11, float3  coat_h_4, CoatFrame coat_frame_5, Weights w_15, uint random_state_12)
{
    float3  _S1360 = reflect_0(in_dir_9, coat_h_4);
    float3  _S1361 = ((((_S1360)) * make_float3(rnorm3df(((_S1360)).x, ((_S1360)).y, ((_S1360)).z))));
    float3  _S1362 = coatBSDF(w_15);
    float _S1363 = coatPDF(v_11, coat_h_4, coat_frame_5, w_15);
    return SampleBSDF_x24init_0(_S1361, _S1362, random_state_12, false, 5U, _S1363);
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1364 = (F32_sqrt((random_1_0)));
    float _S1365 = 6.28318548202514648f * random_2_0;
    float _S1366 = _S1364 * (F32_cos((_S1365)));
    float _S1367 = _S1364 * (F32_sin((_S1365)));
    float _S1368 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1366 * _S1366 - _S1367 * _S1367))))));
    return make_float3 (_S1366, _S1368, _S1367);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_3, float3  n_i_12, float n_i_dot_v_4, BSDFMaterial material_26, Weights w_16, uint random_state_13)
{
    float2  _S1369 = drawPair(random_state_13, 3U);
    float3  _S1370 = sampleCosWeightedHemisphere(_S1369.x, _S1369.y);
    bool _S1371 = u_3 < (w_16.p_diffuse * w_16.translucent_share);
    float _S1372 = _S1370.y;
    float _S1373 = - _S1372;
    float _S1374 = _slang_select(_S1371, _S1373,_S1372);
    float3  _S1375 = tangentToWorld(make_float3 (_S1370.x, _S1374, _S1370.z), n_i_12);
    float3  _S1376 = diffuseBSDF(_S1375, n_i_12, material_26, w_16);
    float _S1377 = diffusePDF(_S1374, n_i_dot_v_4, material_26, w_16);
    return SampleBSDF_x24init_0(_S1375, _S1376, random_state_13, _S1371, 0U, _S1377);
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_13, ToonProfile profile_3, Weights w_17, uint random_state_14)
{
    float2  _S1378 = drawPair(random_state_14, 3U);
    float _S1379 = _S1378.x * profile_3.norm / 6.28318548202514648f;
    float core_0;
    if(profile_3.glossy)
    {
        float _S1380 = (F32_acos((clamp_0(1.0f - _S1379, -1.0f, 1.0f))));
        core_0 = _S1380;
    }
    else
    {
        float _S1381 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1379)))), (1.0f))))));
        core_0 = _S1381;
    }
    float _S1382 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1383 = core_0 < (profile_3.a);
    float _S1384 = _slang_select(_S1383, core_0,_S1382);
    float t_11 = _S1384;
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
        float _S1385 = toonP(t_11, profile_3.a, profile_3.s);
        float _S1386 = _S1385 * (F32_sin((t_11)));
        float _S1387 = (F32_cos((t_11)));
        float _S1388 = _slang_select(profile_3.glossy, 1.0f,_S1387);
        float _S1389 = _S1386 * _S1388;
        float _S1390 = toonIntegral(t_11, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1391 = (_S1390 - _S1379) / _S1389;
        bool _S1392 = _S1389 > 0.0f;
        float _S1393 = _slang_select(_S1392, _S1391,0.0f);
        float _S1394 = clamp_0(t_11 - _S1393, 0.0f, profile_3.b);
        int k_3 = k_2 + int(1);
        t_11 = _S1394;
        k_2 = k_3;
    }
    float _S1395 = 6.28318548202514648f * _S1378.y;
    float _S1396 = (F32_sin((t_11)));
    float3  _S1397 = tangentToWorld(make_float3 (_S1396 * (F32_cos((_S1395))), (F32_cos((t_11))), _S1396 * (F32_sin((_S1395)))), profile_3.axis);
    float3  _S1398 = toonBSDF(_S1397, n_i_13, profile_3, w_17);
    bool _S1399 = (dot_0(n_i_13, _S1397)) < 0.0f;
    float _S1400 = toonPDF(_S1397, n_i_13, profile_3, w_17);
    return SampleBSDF_x24init_0(_S1397, _S1398, random_state_14, _S1399, 6U, _S1400);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_2, float3  n_i_14, float alpha_7, AnisotropicFrame frame_5, BSDFMaterial material_27, Weights w_18, float pdf_h_2, float eta_i_7, float eta_o_6, uint random_state_15)
{
    float _S1401 = maskingG1(w_18.refracted, n_i_14, -1.0f, alpha_7, frame_5);
    float3  _S1402 = refractBSDF(_S1401, material_27, w_18);
    float _S1403 = refractPDF(dot_0(w_18.refracted, ggx_n_2), pdf_h_2, w_18, eta_i_7, eta_o_6);
    return SampleBSDF_x24init_0(w_18.refracted, _S1402, random_state_15, true, 1U, _S1403);
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_10, float3  ggx_n_3, float3  n_i_15, float alpha_8, AnisotropicFrame frame_6, Weights w_19, float pdf_h_3, uint random_state_16)
{
    float3  _S1404 = reflect_0(in_dir_10, ggx_n_3);
    float3  _S1405 = ((((_S1404)) * make_float3(rnorm3df(((_S1404)).x, ((_S1404)).y, ((_S1404)).z))));
    float _S1406 = maskingG1(_S1405, n_i_15, 1.0f, alpha_8, frame_6);
    float3  _S1407 = reflectBSDF(_S1406, w_19);
    float _S1408 = reflectPDF(pdf_h_3, w_19);
    return SampleBSDF_x24init_0(_S1405, _S1407, random_state_16, false, 2U, _S1408);
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_11, float3  n_12, BSDFMaterial material_28, float eta_i_8, float eta_o_7, Facets facets_5, uint random_init_0, float2  screen_space_0)
{
    float3  _S1409 = negate_0(in_dir_11);
    float _S1410 = dot_0(n_12, _S1409);
    float _S1411 = sign_0(_S1410);
    float3  n_i_16 = n_12 * make_float3 (_S1411);
    float _S1412 = (F32_abs((_S1410)));
    float _S1413 = material_28.roughness;
    float _S1414 = _S1413 * _S1413;
    AnisotropicFrame _S1415 = anisotropicFrame(material_28, n_i_16);
    SheenProfile _S1416 = sheenProfile(_S1409, n_i_16, material_28);
    CoatFrame _S1417 = coatFrame(material_28, n_i_16);
    float3  _S1418 = coatSeries(_S1417, material_28);
    Weights _S1419 = lobeWeights(in_dir_11, _S1409, n_i_16, facets_5.h, facets_5.coat_h, facets_5.h, facets_5.coat_h, _S1415, _S1416, _S1417, _S1418, material_28, eta_i_8, eta_o_7);
    Random _S1420 = draw(random_init_0, 2U);
    bool _S1421 = (_S1420.value) < (_S1419.p_sheen_velvet);
    if(_S1421)
    {
        SampleBSDF _S1422 = sheenVelvetSample(_S1409, n_i_16, _S1412, material_28, _S1419, _S1420.state);
        return _S1422;
    }
    float _S1423 = _S1420.value - _S1419.p_sheen_velvet;
    bool _S1424 = _S1423 < (_S1419.p_coat);
    if(_S1424)
    {
        SampleBSDF _S1425 = coatSample(in_dir_11, _S1409, facets_5.coat_h, _S1417, _S1419, _S1420.state);
        return _S1425;
    }
    float _S1426 = _S1423 - _S1419.p_coat;
    bool _S1427 = _S1426 < (_S1419.p_diffuse);
    if(_S1427)
    {
        SampleBSDF _S1428 = diffuseSample(_S1426, n_i_16, _S1412, material_28, _S1419, _S1420.state);
        return _S1428;
    }
    bool _S1429 = _S1426 < (_S1419.p_diffuse + _S1419.p_toon);
    if(_S1429)
    {
        ToonProfile _S1430 = toonProfile(_S1409, n_i_16, material_28);
        SampleBSDF _S1431 = toonSample(n_i_16, _S1430, _S1419, _S1420.state);
        return _S1431;
    }
    float _S1432 = vndfPDF(_S1409, facets_5.h, n_i_16, _S1412, _S1414, _S1415, _S1419.v_dot_h);
    bool _S1433 = (_S1426 - _S1419.p_toon) < (_S1419.p_diffuse + _S1419.p_refract);
    if(_S1433)
    {
        SampleBSDF _S1434 = refractSample(facets_5.h, n_i_16, _S1414, _S1415, material_28, _S1419, _S1432, eta_i_8, eta_o_7, _S1420.state);
        return _S1434;
    }
    SampleBSDF _S1435 = reflectSample(in_dir_11, facets_5.h, n_i_16, _S1414, _S1415, _S1419, _S1432, _S1420.state);
    return _S1435;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_12, float3  out_dir_2, float3  n_13, float eta_i_9, float eta_o_8)
{
    float3  _S1436 = negate_0(in_dir_12);
    float3  _S1437 = negate_0(make_float3 (eta_i_9) * _S1436 + make_float3 (eta_o_8) * out_dir_2);
    float3  _S1438 = ((((_S1437)) * make_float3(rnorm3df(((_S1437)).x, ((_S1437)).y, ((_S1437)).z))));
    float _S1439 = sign_0(dot_0(n_13, _S1436));
    float _S1440 = sign_0(dot_0(_S1437, n_13 * make_float3 (_S1439)));
    return _S1438 * make_float3 (_S1440);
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
    bool _S1441;
    bool _S1442;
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
    int _S1443;
    Shift ended_0;
    float density_4;
    float spread_2;
    float width_4;
    float sky_pdf_2;
    uint b_8;
    float spread_3;
    float width_5;
    float3  _S1444 = make_float3 (0.0f);
    Shift _S1445 = Shift_x24init_0(_S1444, 0.0f);
    uint _S1446 = r_8->path;
    uint _S1447 = extractBits_0(r_8->path, 0U, 5U);
    uint _S1448 = extractBits_0(_S1446, 5U, 5U);
    uint _S1449 = extractBits_0(_S1446, 10U, 2U);
    uint _S1450 = extractBits_0(_S1446, 12U, 3U);
    bool passes_0;
    if(replay_2)
    {
        bool _S1451 = _S1450 >= 3U;
        uint _S1452 = _slang_select(_S1451, 1U,0U);
        uint _S1453 = _S1447 + _S1452;
        uint _S1454 = (fcptMaxBounces());
        passes_0 = _S1453 > _S1454;
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        return _S1445;
    }
    uint _S1455 = _S1448 - 1U;
    bool _S1456 = _S1450 == 3U;
    uint _S1457 = _slang_select(_S1456, 1U,0U);
    uint _S1458 = _S1447 + _S1457;
    bool _S1459 = _S1449 == 0U;
    uint _S1460 = _slang_select(_S1459, _S1458,_S1455);
    FKHit _S1461 = (fcptReservoirHit((*r_8)));
    float3  _S1462 = dom_8->x0;
    float3  _S1463 = dom_8->x1 - dom_8->x0;
    float3  _S1464 = ((((_S1463)) * make_float3(rnorm3df(((_S1463)).x, ((_S1463)).y, ((_S1463)).z))));
    FKRay _S1465 = Ray_x24init_0(dom_8->x1, _S1464);
    FKRay ray_3 = _S1465;
    FKHit hit_4 = dom_8->hit;
    float3  scatter_in_0 = _S1444;
    float3  throughput_4 = make_float3 (1.0f);
    float3  weight_2 = throughput_4;
    float3  glowed_0 = _S1444;
    float3  extinction_in_0 = _S1444;
    float g_in_0 = 0.0f;
    uint filling_2 = 4294967295U;
    float _S1466 = dom_8->spread;
    float _S1467 = dom_8->width;
    float _S1468 = length_0(_S1463);
    NEEVertex _S1469 = NEEVertex_x24init_0(true, 0.0f, _S1444, _S1444, _S1444);
    NEEVertex nee_vertex_1 = _S1469;
    Vertex _S1470 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    Vertex prev_1 = _S1470;
    Reservoir _S1471 = (Reservoir{});
    Reservoir chain_1 = _S1471;
    uint _S1472 = r_8->seed;
    (&chain_1)->seed = r_8->seed;
    uint _S1473 = extractBits_0(_S1446, 24U, 8U);
    uint _S1474 = insertBits_0(0U, _S1473, 24U, 8U);
    (&chain_1)->path = _S1474;
    (&ray_3)->origin = _S1462;
    (&hit_4)->distance = _S1468;
    FKMedium _S1475 = (fcptCameraMedium(((&ray_3)->unit_direction), ((&hit_4)->distance), (&filling_2)));
    uint _S1476 = filling_2;
    bool _S1477 = (fcptVaryingUsed());
    uint _S1478 = _slang_select(_S1477, _S1476,4294967295U);
    filling_2 = _S1478;
    scatter_in_0 = _S1475.scatter;
    extinction_in_0 = _S1475.extinction;
    g_in_0 = _S1475.g;
    Reservoir _S1479 = chain_1;
    uint _S1480 = filling_2;
    for(;;)
    {
        bool _S1481 = (fcptVaryingUsed());
        if(_S1481)
        {
            passes_0 = _S1480 != 4294967295U;
        }
        else
        {
            passes_0 = false;
        }
        if(passes_0)
        {
            float _S1482 = (fcptMajorant((_S1480)));
            turned_1 = _S1482 > 0.0f;
        }
        else
        {
            turned_1 = any_1(scatter_in_0 > make_float3 (0.0f));
        }
        if(replay_2)
        {
            is_inside_5 = 4294967295U == _S1460;
        }
        else
        {
            is_inside_5 = false;
        }
        if(is_inside_5)
        {
            is_inside_5 = _S1449 == 1U;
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
            ended_0 = _S1445;
            sky_pdf_1 = 0.0f;
            spread_1 = _S1466;
            width_3 = _S1467;
            density_3 = 1.0f;
            throughput_3 = throughput_4;
            b_7 = 4294967295U;
            passes_0 = true;
            break;
        }
        bool _S1483 = (&prev_1)->rough;
        if(_S1483)
        {
            is_inside_5 = !turned_1;
        }
        else
        {
            is_inside_5 = false;
        }
        (&prev_1)->rough = is_inside_5;
        uint _S1484 = stream(_S1472, 384U);
        uint tracking_0 = _S1484;
        weight_2 = throughput_4;
        glowed_0 = _S1444;
        b_7 = 4294967295U;
        spectral_weight_1 = throughput_4;
        density_3 = 1.0f;
        spread_1 = _S1466;
        width_3 = _S1467;
        sky_pdf_1 = 0.0f;
        for(;;)
        {
            if(((&hit_4)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S1443 = int(1);
                break;
            }
            float _S1485 = (&hit_4)->distance;
            if(passes_0)
            {
                float3  _S1486 = (&ray_3)->origin;
                float3  _S1487 = (&ray_3)->unit_direction;
                float _S1488 = (&hit_4)->distance;
                bool _S1489 = b_7 == 4294967295U;
                uint _S1490 = _slang_select(_S1489, 0U,b_7);
                uint _S1491 = (&prev_1)->lobe;
                uint _S1492 = _slang_select(_S1489, 3U,_S1491);
                float _S1493 = (fcptTrackMedium((_S1480), (_S1486), (_S1487), (_S1488), (&tracking_0), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1490), (_S1492), (_S1489)));
                wavelength_9 = _S1493;
            }
            else
            {
                if(turned_1)
                {
                    uint _S1494 = noiseAddress(_S1472, b_7);
                    Random _S1495 = draw(_S1494, 10U);
                    float _S1496 = 3.0f * _S1495.value;
                    uint _S1497 = (U32_min((uint(_S1496)), (2U)));
                    float _S1498 = - (F32_log((1.0f - (_S1496 - float(_S1497))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S1497);
                    wavelength_9 = _S1498;
                }
                else
                {
                    wavelength_9 = _S1485;
                }
            }
            bool _S1499 = !(wavelength_9 < ((&hit_4)->distance));
            if(_S1499)
            {
                _S1443 = int(1);
                break;
            }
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
                float3  _S1500 = pathColor(spectral_weight_1 * glowed_0, throughput_4, 0.0f);
                float3  _S1501 = _S1500 / make_float3 (density_3);
                float3  _S1502 = sel_8->glow + _S1501;
                sel_8->glow = _S1502;
            }
            else
            {
            }
            glowed_0 = _S1444;
            uint b_9 = b_7 + 1U;
            float3  _S1503 = (&ray_3)->origin + make_float3 (wavelength_9) * (&ray_3)->unit_direction;
            (&ray_3)->origin = _S1503;
            bool _S1504 = !passes_0;
            if(_S1504)
            {
                float3  _S1505 = flightWeight_0(scatter_in_0, extinction_in_0, wavelength_9, true);
                float3  _S1506 = spectral_weight_1 * _S1505;
                throughput_3 = _S1506;
            }
            else
            {
                float3  _S1507 = spectral_weight_1 * weight_2;
                throughput_3 = _S1507;
            }
            uint _S1508 = stream(_S1472, b_9 + 320U);
            tracking_0 = _S1508;
            weight_2 = throughput_4;
            float width_6 = width_3 + spread_1 * wavelength_9;
            float _S1509 = spread_1 + 3.14159274101257324f;
            bool _S1510 = !replay_2;
            if(_S1510)
            {
                viewed_0 = true;
            }
            else
            {
                bool _S1511 = b_9 == _S1460;
                if(_S1511)
                {
                    viewed_0 = _S1504;
                }
                else
                {
                    viewed_0 = false;
                }
            }
            if(viewed_0)
            {
                float3  _S1512 = (&ray_3)->origin;
                float3  _S1513 = (&ray_3)->unit_direction;
                float3  _S1514 = (&ray_3)->unit_direction;
                uint _S1515 = noiseAddress(_S1472, b_9);
                float3  _S1516 = extinction_in_0;
                float3  _S1517 = extinction_in_0;
                uint2  _S1518 = make_uint2 (_S1480);
                float3  _S1519 = (&ray_3)->unit_direction;
                uint _S1520 = arrivalLobe_0(b_9, (&prev_1)->lobe);
                FKHit _S1521 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1522 = _S1521;
                ShadowContext _S1523 = ShadowContext_x24init_0(_S1516, _S1517, _S1518, _S1519, b_9, _S1520, false, wavelength_9, width_6, &_S1522, false);
                ShadowContext _S1524 = _S1523;
                TreeSample _S1525 = sampleLightTree_0(_S1512, _S1513, _S1514, 0.0f, true, _S1515, &_S1524);
                float _S1526 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S1525.dir));
                uint _S1527 = (fcptMaxBounces());
                bool _S1528 = b_9 < _S1527;
                if(_S1528)
                {
                    _S1441 = (_S1525.density) > 0.0f;
                }
                else
                {
                    _S1441 = false;
                }
                float _S1529 = _slang_select(_S1441, _S1526,0.0f);
                float3  _S1530 = throughput_3 * _S1525.radiance;
                float _S1531 = powerHeuristic(_S1525.density, _S1529);
                float3  _S1532 = pathColor(_S1530 * make_float3 (_S1526 * _S1531), throughput_4, 0.0f);
                chain_throughput_1 = _S1532;
            }
            else
            {
                chain_throughput_1 = _S1444;
            }
            if(replay_2)
            {
                _S1441 = b_9 == _S1460;
            }
            else
            {
                _S1441 = false;
            }
            if(_S1441)
            {
                bool _S1533 = _S1449 == 2U;
                if(_S1533)
                {
                    float _S1534 = resamplingTarget(chain_throughput_1);
                    passes_0 = _S1534 > 0.0f;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    Shift _S1535 = Shift_x24init_0(chain_throughput_1, 1.0f);
                    _S1443 = int(0);
                    ended_0 = _S1535;
                    wavelength_9 = _S1509;
                    threshold_0 = width_6;
                    layer_1 = b_9;
                    break;
                }
                _S1443 = int(0);
                ended_0 = _S1445;
                wavelength_9 = _S1509;
                threshold_0 = width_6;
                layer_1 = b_9;
                break;
            }
            if(_S1510)
            {
                Reservoir candidate_4 = _S1479;
                uint _S1536 = extractBits_0(_S1479.path, 24U, 8U);
                uint _S1537 = insertBits_0(0U, _S1536, 24U, 8U);
                uint _S1538 = extractBits_0(_S1479.path, 10U, 2U);
                bool _S1539 = _S1538 == 1U;
                if(_S1539)
                {
                    float3  _S1540 = safeDivide(chain_throughput_1, _S1444);
                    (&candidate_4)->radiance = _S1540;
                }
                else
                {
                    uint _S1541 = insertBits_0(_S1537, b_9 + 1U, 5U, 5U);
                    uint _S1542 = insertBits_0(_S1541, 2U, 10U, 2U);
                    (&candidate_4)->path = _S1542;
                }
                Reservoir _S1543 = withEnd(candidate_4, 0U, b_9, chain_throughput_1);
                offer(sel_8, _S1543, chain_throughput_1 * make_float3 (scale_4) / make_float3 (density_3));
                float _S1544 = survivalProbability(abs_0(throughput_3), density_3);
                uint _S1545 = (fcptMaxBounces());
                bool _S1546 = b_9 >= _S1545;
                if(_S1546)
                {
                    _S1442 = true;
                }
                else
                {
                    bool _S1547 = _S1544 < 1.0f;
                    if(_S1547)
                    {
                        uint _S1548 = noiseAddress(_S1472, b_9);
                        Random _S1549 = draw(_S1548, 8U);
                        _S1442 = _S1544 < (_S1549.value);
                    }
                    else
                    {
                        _S1442 = false;
                    }
                }
                if(_S1442)
                {
                    _S1443 = int(0);
                    ended_0 = _S1445;
                    wavelength_9 = _S1509;
                    threshold_0 = width_6;
                    layer_1 = b_9;
                    break;
                }
                float _S1550 = density_3 * _S1544;
                density_3 = _S1550;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S1551 = noiseAddress(_S1472, b_9);
            float3  _S1552 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S1551, &phase_pdf_0);
            (&ray_3)->unit_direction = _S1552;
            NEEVertex _S1553 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_3)->origin, _S1444, (&ray_3)->origin);
            nee_vertex_1 = _S1553;
            Vertex _S1554 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_1 = _S1554;
            float _S1555 = (&prev_1)->pdf;
            FKRay _S1556 = ray_3;
            FKHit _S1557 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S1558 = (fcptTraverseInstanceBVH((_S1556), (true), (4.294967296e+09f), (false), (_S1557), (false)));
            hit_4 = _S1558;
            b_7 = b_9;
            spectral_weight_1 = throughput_3;
            spread_1 = _S1509;
            width_3 = width_6;
            sky_pdf_1 = _S1555;
        }
        if(_S1443 != int(1))
        {
            spread_1 = wavelength_9;
            width_3 = threshold_0;
            b_7 = layer_1;
            passes_0 = true;
            break;
        }
        ended_0 = _S1445;
        throughput_3 = spectral_weight_1;
        passes_0 = false;
        break;
    }
    if(passes_0)
    {
        return ended_0;
    }
    bool _S1559 = b_7 == 4294967295U;
    bool _S1560 = ((&hit_4)->instance_index) == 4294967295U;
    if(_S1560)
    {
        Reservoir _S1561 = chain_1;
        FKRay _S1562 = ray_3;
        Vertex _S1563 = prev_1;
        NEEVertex _S1564 = nee_vertex_1;
        Shift _S1565 = escape_0(r_8, replay_2, _S1460, _S1449, _S1447, _S1450, scale_4, _S1474, &_S1561, _S1444, b_7, &_S1562, throughput_3, density_3, &_S1563, &_S1564, sky_pdf_1, throughput_4, 0.0f, sel_8);
        return _S1565;
    }
    FKHit _S1566 = hit_4;
    uint _S1567 = filling_2;
    float3  _S1568 = scatter_in_0;
    float3  _S1569 = extinction_in_0;
    float3  _S1570 = weight_2;
    float3  _S1571 = glowed_0;
    float3  _S1572 = (&ray_3)->origin + make_float3 (_S1566.distance) * (&ray_3)->unit_direction;
    (&ray_3)->origin = _S1572;
    bool _S1573 = (fcptVaryingUsed());
    if(_S1573)
    {
        passes_0 = _S1567 != 4294967295U;
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        bool _S1574 = !replay_2;
        if(_S1574)
        {
            float3  _S1575 = pathColor(throughput_3 * _S1571, throughput_4, 0.0f);
            float3  _S1576 = _S1575 / make_float3 (density_3);
            float3  _S1577 = sel_8->glow + _S1576;
            sel_8->glow = _S1577;
        }
        else
        {
        }
        float3  _S1578 = throughput_3 * _S1570;
        throughput_3 = _S1578;
    }
    else
    {
        bool _S1579 = any_1(_S1569 > _S1444);
        if(_S1579)
        {
            float3  _S1580 = flightWeight_0(_S1568, _S1569, _S1566.distance, false);
            float3  _S1581 = throughput_3 * _S1580;
            throughput_3 = _S1581;
        }
        else
        {
        }
    }
    float width_7 = width_3 + spread_1 * _S1566.distance;
    uint _S1582 = b_7 + 1U;
    b_7 = _S1582;
    layer_1 = 0U;
    width_3 = width_7;
    passes_0 = false;
    wavelength_9 = 0.0f;
    threshold_0 = 0.0f;
    turned_1 = false;
    is_inside_5 = false;
    spectral_weight_1 = throughput_4;
    chain_throughput_1 = _S1444;
    float3  reconnection_0 = _S1444;
    viewed_0 = _S1559;
    for(;;)
    {
        bool _S1583 = ((&hit_4)->is_point_light) == 1U;
        if(replay_2)
        {
            _S1441 = _S1449 == 1U;
        }
        else
        {
            _S1441 = false;
        }
        if(_S1441)
        {
            _S1442 = b_7 == _S1448;
        }
        else
        {
            _S1442 = false;
        }
        bool _S1584;
        if(_S1442)
        {
            bool _S1585 = ((&hit_4)->instance_index) != (_S1461.instance_index);
            if(_S1585)
            {
                _S1584 = true;
            }
            else
            {
                _S1584 = ((&hit_4)->triangle_index) != (_S1461.triangle_index);
            }
        }
        else
        {
            _S1584 = false;
        }
        if(_S1584)
        {
            return _S1445;
        }
        FKMedium _S1586 = Medium_x24init_0(_S1444, _S1444, 0.0f);
        BSDFMaterial _S1587 = Material_x24init_0(_S1444, _S1444, 0.0f, 0.0f, 0.0f, 0.0f, _S1444, throughput_4, 1.0f, _S1444, _S1444, 0.5f, 0.0f, 0.0f, _S1444, 0.0f, _S1444, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, throughput_4, _S1444);
        FKMedium _S1588 = _S1586;
        FKSurface _S1589 = Surface_x24init_0(_S1444, _S1444, 0.0f, &_S1587, false, 0U, 1.0f, false, &_S1588, 4294967295U, _S1444);
        FKSurface surface_11 = _S1589;
        bool _S1590 = !_S1583;
        bool scatter_2;
        bool is_inside_6;
        float3  throughput_5;
        float3  front_n_0;
        float geometry_density_0;
        if(_S1590)
        {
            uint _S1591 = noiseAddress(_S1472, b_7);
            uint _S1592 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            FKSurface _S1593 = (fcptSurfaceAtPath((hit_4), ((&ray_3)->origin), (_S1591), (width_3), (layer_1), (b_7), (_S1592), ((&ray_3)->unit_direction)));
            surface_11 = _S1593;
            float3  _S1594 = (&(&surface_11)->material)->emissive;
            float3  _S1595 = _slang_select(passes_0, _S1444,_S1594);
            (&(&surface_11)->material)->emissive = _S1595;
            uint _S1596 = noiseAddress(_S1472, b_7);
            Random _S1597 = draw(_S1596, 9U);
            FKSurface _S1598 = surface_11;
            FKSurface _S1599 = uncovered_0(&_S1598, _S1597.value);
            surface_11 = _S1599;
            float3  _S1600 = (&surface_11)->smooth_n;
            float _S1601 = facingSign((&(&surface_11)->material)->transmission, (&surface_11)->geometry_n, (&ray_3)->unit_direction);
            bool _S1602 = _S1601 < 0.0f;
            bool _S1603 = ((&(&surface_11)->material)->transmission) > 0.0f;
            if(_S1603)
            {
                bool _S1604 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                scatter_2 = _S1604;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1605 = surface_11;
            FKSurface _S1606 = facingRay_0(&_S1605, (&ray_3)->unit_direction);
            surface_11 = _S1606;
            if(passes_0)
            {
                bool _S1607 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                is_inside_6 = _S1607;
            }
            else
            {
                is_inside_6 = scatter_2;
            }
            if(is_inside_6)
            {
                float _S1608 = (&hit_4)->distance;
                float3  _S1609 = (&(&surface_11)->material)->absorption;
                float _S1610 = upsample((&(&surface_11)->material)->absorption, wavelength_9);
                float3  _S1611 = make_float3 (_S1610);
                bool _S1612 = wavelength_9 > 0.0f;
                float3  _S1613 = _slang_select(_S1612, _S1611,_S1609);
                float3  _S1614 = beerLambert(_S1608, _S1613);
                float3  _S1615 = throughput_3 * _S1614;
                throughput_5 = _S1615;
            }
            else
            {
                throughput_5 = throughput_3;
            }
            bool _S1616 = !(&surface_11)->skip;
            float geometry_density_1 = (F32_abs((dot_0((&surface_11)->geometry_n, (&ray_3)->unit_direction)))) / ((&hit_4)->distance * (&hit_4)->distance);
            bool _S1617 = b_7 == _S1582;
            if(_S1617)
            {
                float _S1618 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1618;
            }
            else
            {
                geometry_density_0 = threshold_0;
            }
            float _S1619 = geometry_density_0;
            scatter_2 = _S1616;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S1619;
            front_n_0 = _S1600;
            turned_1 = _S1602;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            throughput_5 = throughput_3;
            front_n_0 = _S1444;
            is_inside_6 = is_inside_5;
        }
        bool _S1620;
        if(scatter_2)
        {
            _S1620 = (&prev_1)->rough;
        }
        else
        {
            _S1620 = false;
        }
        bool _S1621;
        if(_S1620)
        {
            _S1621 = ((&prev_1)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S1621 = false;
        }
        float _S1622 = dot_0((&surface_11)->smooth_n, - (&ray_3)->unit_direction);
        bool _S1623 = (fcptDispersionUsed());
        bool _S1624;
        if(_S1623)
        {
            _S1624 = wavelength_9 == 0.0f;
        }
        else
        {
            _S1624 = false;
        }
        bool _S1625;
        if(_S1624)
        {
            _S1625 = scatter_2;
        }
        else
        {
            _S1625 = false;
        }
        bool _S1626;
        if(_S1625)
        {
            bool _S1627 = dispersive((&surface_11)->material);
            _S1626 = _S1627;
        }
        else
        {
            _S1626 = false;
        }
        float3  throughput_6;
        if(_S1626)
        {
            uint _S1628 = stream(_S1472, 512U);
            Random _S1629 = pcg(_S1628);
            uint _S1630 = extractBits_0(_S1446, 25U, 7U);
            float _S1631 = (float(_S1630) + _S1629.value) / 128.0f;
            uint _S1632 = extractBits_0(_S1446, 24U, 1U);
            bool _S1633 = _S1632 == 1U;
            float _S1634 = _slang_select(_S1633, _S1631,_S1629.value);
            float2  _S1635 = sampleWavelength(_S1634);
            float wavelength_10 = _S1635.x;
            float3  _S1636 = wavelengthWeights(wavelength_10);
            float3  _S1637 = _S1636 / make_float3 (_S1635.y);
            float _S1638 = upsample(throughput_5, wavelength_10);
            float3  _S1639 = make_float3 (_S1638);
            float _S1640 = upsample(scatter_in_0, wavelength_10);
            float3  _S1641 = make_float3 (_S1640);
            scatter_in_0 = _S1641;
            float _S1642 = upsample(extinction_in_0, wavelength_10);
            float3  _S1643 = make_float3 (_S1642);
            extinction_in_0 = _S1643;
            wavelength_9 = wavelength_10;
            throughput_6 = _S1639;
            spectral_weight_1 = _S1637;
        }
        else
        {
            throughput_6 = throughput_5;
        }
        BSDFMaterial _S1644 = pathMaterial((&surface_11)->material, wavelength_9);
        bool _S1645 = (fcptHairUsed());
        bool _S1646;
        if(_S1645)
        {
            _S1646 = (dot_0((&surface_11)->hair, (&surface_11)->hair)) > 0.0f;
        }
        else
        {
            _S1646 = false;
        }
        bool _S1647;
        if(_S1646)
        {
            _S1647 = true;
        }
        else
        {
            BSDFMaterial _S1648 = _S1644;
            bool _S1649 = isTranslucent_0(&_S1648);
            _S1647 = _S1649;
        }
        bool _S1650;
        if(_S1647)
        {
            _S1650 = true;
        }
        else
        {
            bool _S1651 = (_S1644.transmission) > 0.0f;
            if(_S1651)
            {
                uint _S1652 = (fcptLayers((hit_4)));
                _S1650 = _S1652 == 1U;
            }
            else
            {
                _S1650 = false;
            }
        }
        float2  _S1653 = wavelengthEta(_S1644, _S1622, wavelength_9);
        Facets facets_6;
        if(_S1646)
        {
            facets_6 = Facets_x24init_0(_S1444, _S1444);
        }
        else
        {
            Facets _S1654 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, _S1644, (&surface_11)->random_state);
            facets_6 = _S1654;
        }
        bool _S1655;
        if(scatter_2)
        {
            uint _S1656 = (fcptMaxBounces());
            bool _S1657 = b_7 >= _S1656;
            if(_S1657)
            {
                _S1655 = true;
            }
            else
            {
                bool _S1658 = neeDecision(_S1644, _S1622, _S1653.x, _S1653.y);
                _S1655 = _S1658;
            }
        }
        else
        {
            _S1655 = false;
        }
        bool _S1659;
        if(passes_0)
        {
            _S1659 = true;
        }
        else
        {
            _S1659 = layer_1 != 0U;
        }
        bool nee_0;
        if(_S1659)
        {
            nee_0 = false;
        }
        else
        {
            nee_0 = _S1655;
        }
        float3  _S1660 = emitted_0(_S1644.emissive, (&ray_3)->unit_direction, front_n_0);
        float3  emission_0;
        if(_S1583)
        {
            uint _S1661 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            float3  _S1662 = (fcptCalculatePointLightContrib(((&hit_4)->instance_index), ((&ray_3)->unit_direction), (b_7), (_S1661), ((&hit_4)->distance)));
            emission_0 = _S1662;
        }
        else
        {
            emission_0 = _S1660;
        }
        bool _S1663 = !replay_2;
        bool _S1664;
        if(_S1663)
        {
            _S1664 = true;
        }
        else
        {
            _S1664 = b_7 >= _S1460;
        }
        bool _S1665;
        if(_S1664)
        {
            float _S1666 = rgb_to_greyscale(emission_0);
            _S1665 = _S1666 > 0.0f;
        }
        else
        {
            _S1665 = false;
        }
        float3  emission_1;
        if(_S1665)
        {
            NEEVertex _S1667 = nee_vertex_1;
            FKHit _S1668 = hit_4;
            float _S1669 = emissionWeight_0(&_S1667, &_S1668, (&ray_3)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1669);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1670;
        if(replay_2)
        {
            _S1670 = _S1449 == 1U;
        }
        else
        {
            _S1670 = false;
        }
        bool _S1671;
        if(_S1670)
        {
            _S1671 = b_7 > _S1448;
        }
        else
        {
            _S1671 = false;
        }
        bool _S1672;
        if(_S1671)
        {
            _S1672 = b_7 == _S1447;
        }
        else
        {
            _S1672 = false;
        }
        bool _S1673;
        if(_S1672)
        {
            bool _S1674 = _S1450 == 1U;
            if(_S1674)
            {
                _S1673 = true;
            }
            else
            {
                _S1673 = _S1450 == 2U;
            }
        }
        else
        {
            _S1673 = false;
        }
        if(_S1673)
        {
            bool _S1675 = _S1583 != (_S1450 == 2U);
            if(_S1675)
            {
                return _S1445;
            }
            float3  _S1676 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_9);
            return Shift_x24init_0(_S1676 / make_float3 (r_8->jac), density_3 / r_8->jac);
        }
        uint _S1677 = extractBits_0((&chain_1)->path, 10U, 2U);
        bool _S1678 = _S1677 == 1U;
        Reservoir here_0 = chain_1;
        uint _S1679 = insertBits_0(_S1474, b_7, 5U, 5U);
        uint _S1680 = insertBits_0(_S1679, 1U, 10U, 2U);
        uint _S1681 = insertBits_0(_S1680, (&prev_1)->lobe, 15U, 3U);
        bool _S1682 = (&prev_1)->inside;
        uint _S1683 = _slang_select(_S1682, 1U,0U);
        uint _S1684 = insertBits_0(_S1681, _S1683, 22U, 1U);
        (&here_0)->path = _S1684;
        uint _S1685 = (&here_0)->path;
        bool _S1686 = wavelength_9 > 0.0f;
        uint _S1687 = _slang_select(_S1686, 1U,0U);
        uint _S1688 = insertBits_0(_S1685, _S1687, 23U, 1U);
        (&here_0)->path = _S1688;
        float _S1689 = (&prev_1)->pdf * geometry_density_0;
        (&here_0)->jac = _S1689;
        fcptWithReservoirHit((&here_0), (&hit_4));
        bool _S1690;
        if(replay_2)
        {
            _S1690 = _S1449 == 1U;
        }
        else
        {
            _S1690 = false;
        }
        bool _S1691;
        if(_S1690)
        {
            _S1691 = b_7 == _S1448;
        }
        else
        {
            _S1691 = false;
        }
        bool _S1692 = b_7 == _S1460;
        bool _S1693;
        if(_S1692)
        {
            bool _S1694 = !scatter_2;
            if(_S1694)
            {
                _S1693 = true;
            }
            else
            {
                bool _S1695 = _S1449 != 1U;
                if(_S1695)
                {
                    _S1693 = _S1449 != 3U;
                }
                else
                {
                    _S1693 = false;
                }
            }
        }
        else
        {
            _S1693 = false;
        }
        bool _S1696;
        if(_S1693)
        {
            _S1696 = _S1449 == 2U;
        }
        else
        {
            _S1696 = false;
        }
        bool _S1697;
        if(_S1696)
        {
            _S1697 = !_S1621;
        }
        else
        {
            _S1697 = false;
        }
        bool _S1698;
        if(_S1697)
        {
            _S1698 = _S1450 != 4U;
        }
        else
        {
            _S1698 = false;
        }
        bool _S1699 = _S1448 == _S1447;
        bool _S1700;
        if(_S1699)
        {
            _S1700 = _S1450 == 0U;
        }
        else
        {
            _S1700 = false;
        }
        bool _S1701;
        if(_S1700)
        {
            _S1701 = ((&hit_4)->instance_index) == (_S1461.instance_index);
        }
        else
        {
            _S1701 = false;
        }
        bool _S1702;
        if(_S1701)
        {
            _S1702 = ((&hit_4)->triangle_index) == (_S1461.triangle_index);
        }
        else
        {
            _S1702 = false;
        }
        bool _S1703;
        if(_S1702)
        {
            _S1703 = _S1621;
        }
        else
        {
            _S1703 = false;
        }
        bool _S1704 = _slang_select(_S1691, _S1703,_S1698);
        bool _S1705;
        if(nee_0)
        {
            _S1705 = _slang_select(replay_2, _S1704,scatter_2);
        }
        else
        {
            _S1705 = false;
        }
        TreeSample _S1706 = TreeSample_x24init_0(_S1444, _S1444, 0.0f, 0U);
        uint2  _S1707 = make_uint2 (0U);
        float2  _S1708 = make_float2 (0.0f);
        FKHit _S1709 = Hit_x24init_0(_S1708, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1710 = _S1709;
        ShadowContext _S1711 = ShadowContext_x24init_0(_S1444, _S1444, _S1707, _S1444, 0U, 0U, false, 0.0f, 0.0f, &_S1710, false);
        bool _S1712;
        if(nee_0)
        {
            _S1712 = _S1664;
        }
        else
        {
            _S1712 = false;
        }
        ShadowContext context_5;
        if(_S1712)
        {
            uint _S1713 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            FKMedium _S1714 = (fcptOutsideMedium((hit_4)));
            FKSurface _S1715 = surface_11;
            FKHit _S1716 = hit_4;
            FKMedium _S1717 = _S1714;
            ShadowContext _S1718 = shadowContext_0(&_S1715, turned_1, extinction_in_0, filling_2, (&ray_3)->unit_direction, b_7, _S1713, (&hit_4)->distance, width_3, &_S1716, _S1646, &_S1717);
            context_5 = _S1718;
        }
        else
        {
            context_5 = _S1711;
        }
        float3  throughput_7;
        float3  lit_0;
        TreeSample light_3;
        if(_S1705)
        {
            float3  _S1719 = (&ray_3)->origin;
            if(_S1646)
            {
                throughput_7 = _S1444;
            }
            else
            {
                throughput_7 = (&surface_11)->smooth_n;
            }
            uint _S1720 = noiseAddress(_S1472, b_7);
            ShadowContext _S1721 = context_5;
            TreeSample _S1722 = sampleLightTree_0(_S1719, throughput_7, (&surface_11)->geometry_n, (&surface_11)->geometry_offset, _S1650, _S1720, &_S1721);
            bool _S1723 = any_1((_S1722.radiance) != _S1444);
            if(_S1723)
            {
                if(_S1646)
                {
                    uint _S1724 = (fcptMaxBounces());
                    bool _S1725 = b_7 < _S1724;
                    FKSurface _S1726 = surface_11;
                    TreeSample _S1727 = _S1722;
                    float3  _S1728 = hairLight_0(&_S1726, (&ray_3)->unit_direction, &_S1727, _S1725);
                    lit_0 = _S1728;
                }
                else
                {
                    float _S1729 = _S1653.x;
                    float _S1730 = _S1653.y;
                    uint _S1731 = (fcptMaxBounces());
                    bool _S1732 = b_7 < _S1731;
                    TreeSample _S1733 = _S1722;
                    BSDFMaterial _S1734 = _S1644;
                    Facets _S1735 = facets_6;
                    float3  _S1736 = lightBSDF_0((&ray_3)->unit_direction, &_S1733, (&surface_11)->smooth_n, (&surface_11)->geometry_n, &_S1734, _S1729, _S1730, _S1732, &_S1735);
                    lit_0 = _S1736;
                }
            }
            else
            {
                lit_0 = _S1444;
            }
            light_3 = _S1722;
        }
        else
        {
            light_3 = _S1706;
            lit_0 = _S1444;
        }
        bool viewed_1;
        bool refracted_7;
        bool wrong_side_0;
        bool _S1737;
        bool _S1738;
        float density_5;
        if(_S1691)
        {
            bool _S1739 = !_S1621;
            if(_S1739)
            {
                return _S1445;
            }
            uint _S1740 = extractBits_0(_S1446, 23U, 1U);
            bool _S1741 = _S1686 != (_S1740 == 1U);
            if(_S1741)
            {
                return _S1445;
            }
            float3  throughput_8 = throughput_6 * make_float3 (geometry_density_0);
            float density_6 = density_3 * geometry_density_0;
            if(_S1699)
            {
                viewed_1 = _S1450 == 1U;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                float3  _S1742 = pathColor(throughput_8 * emission_1, spectral_weight_1, wavelength_9);
                return Shift_x24init_0(_S1742 / make_float3 (r_8->jac), density_6 / r_8->jac);
            }
            if(_S1699)
            {
                refracted_7 = _S1450 == 0U;
            }
            else
            {
                refracted_7 = false;
            }
            if(refracted_7)
            {
                bool _S1743 = !nee_0;
                if(_S1743)
                {
                    passes_0 = true;
                }
                else
                {
                    float _S1744 = rgb_to_greyscale(light_3.radiance);
                    passes_0 = !(_S1744 > 0.0f);
                }
                if(passes_0)
                {
                    return _S1445;
                }
                float3  _S1745 = pathColor(throughput_8 * lit_0, spectral_weight_1, wavelength_9);
                return Shift_x24init_0(_S1745 / make_float3 (r_8->jac), density_6 / r_8->jac);
            }
            if(_S1699)
            {
                wrong_side_0 = _S1450 == 4U;
            }
            else
            {
                wrong_side_0 = false;
            }
            if(wrong_side_0)
            {
                bool _S1746 = !nee_0;
                if(_S1746)
                {
                    return _S1445;
                }
                if(_S1646)
                {
                    Facets _S1747 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, _S1644, (&surface_11)->random_state);
                    facets_6 = _S1747;
                }
                bool _S1748 = (fcptWorldReadsPath());
                if(_S1748)
                {
                    float3  _S1749 = r_8->dir;
                    float _S1750 = environmentPdf_0(r_8->dir);
                    FKSurface _S1751 = surface_11;
                    BSDFMaterial _S1752 = _S1644;
                    Facets _S1753 = facets_6;
                    FixedArray<float3 , 6>  terms_4;
                    FixedArray<float, 6>  pdfs_6;
                    float3  _S1754 = skyLobes_0((&ray_3)->unit_direction, _S1749, &_S1751, &_S1752, _S1653, is_inside_6, &_S1753, _S1750, &terms_4, &pdfs_6);
                    uint _S1755 = b_7 + 1U;
                    FixedArray<float3 , 6>  _S1756 = terms_4;
                    FixedArray<float, 6>  _S1757 = pdfs_6;
                    float3  _S1758 = skyColor_0(_S1749, &_S1756, &_S1757, _S1755);
                    float3  _S1759 = pathColor(throughput_8 * (_S1758 * r_8->radiance), spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1759 / make_float3 (r_8->jac), density_6 / r_8->jac);
                }
                float _S1760 = environmentPdf_0(r_8->dir);
                float3  _S1761 = skyBSDF((&ray_3)->unit_direction, r_8->dir, surface_11, _S1644, _S1653, is_inside_6, facets_6, _S1760);
                float3  _S1762 = pathColor(throughput_8 * _S1761 * r_8->radiance, spectral_weight_1, wavelength_9);
                return Shift_x24init_0(_S1762 / make_float3 (r_8->jac), density_6 / r_8->jac);
            }
            uint _S1763 = extractBits_0(_S1446, 21U, 1U);
            bool _S1764 = nee_0 != (_S1763 == 1U);
            if(_S1764)
            {
                return _S1445;
            }
            throughput_7 = throughput_8;
            density_5 = density_6;
        }
        else
        {
            if(replay_2)
            {
                viewed_1 = _S1692;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                bool _S1765 = !scatter_2;
                if(_S1765)
                {
                    refracted_7 = true;
                }
                else
                {
                    bool _S1766 = _S1449 != 1U;
                    if(_S1766)
                    {
                        refracted_7 = _S1449 != 3U;
                    }
                    else
                    {
                        refracted_7 = false;
                    }
                }
            }
            else
            {
                refracted_7 = false;
            }
            if(refracted_7)
            {
                bool _S1767 = _S1449 == 2U;
                if(_S1767)
                {
                    passes_0 = nee_0;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1621;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1450 == 4U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    if(_S1646)
                    {
                        return _S1445;
                    }
                    uint _S1768 = noiseAddress(_S1472, b_7);
                    FKRay _S1769 = ray_3;
                    FKSurface _S1770 = surface_11;
                    Facets _S1771 = facets_6;
                    ShadowContext _S1772 = context_5;
                    SkySample _S1773 = sampleSky_0(&_S1769, &_S1770, wavelength_9, _S1653, is_inside_6, _S1768, &_S1771, &_S1772);
                    float3  _S1774 = pathColor(throughput_6 * _S1773.color, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1774, 1.0f);
                }
                if(_S1767)
                {
                    passes_0 = nee_0;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1621;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float _S1775 = rgb_to_greyscale(light_3.radiance);
                    bool _S1776 = !(_S1775 > 0.0f);
                    if(_S1776)
                    {
                        return _S1445;
                    }
                    float3  _S1777 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1777, 1.0f);
                }
                if(_S1459)
                {
                    passes_0 = _S1450 == 2U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1583;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float3  _S1778 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1778, 1.0f);
                }
                if(_S1459)
                {
                    passes_0 = _S1450 == 1U;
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
                    passes_0 = !_S1621;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float3  _S1779 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1779, 1.0f);
                }
                return _S1445;
            }
            else
            {
                if(_S1663)
                {
                    wrong_side_0 = scatter_2;
                }
                else
                {
                    wrong_side_0 = false;
                }
                if(wrong_side_0)
                {
                    bool _S1780 = b_7 > 0U;
                    if(_S1780)
                    {
                        Reservoir candidate_5 = chain_1;
                        if(_S1678)
                        {
                            float3  _S1781 = safeDivide(throughput_6 * emission_1, chain_throughput_1);
                            (&candidate_5)->radiance = _S1781;
                        }
                        else
                        {
                            if(_S1621)
                            {
                                candidate_5 = here_0;
                            }
                        }
                        float3  _S1782 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_9);
                        Reservoir _S1783 = withEnd(candidate_5, 1U, b_7, _S1782);
                        offer(sel_8, _S1783, _S1782 * make_float3 (scale_4) / make_float3 (density_3));
                    }
                    else
                    {
                        float3  _S1784 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_9);
                        float3  _S1785 = sel_8->glow + _S1784;
                        sel_8->glow = _S1785;
                    }
                    if(nee_0)
                    {
                        float3  _S1786 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_9);
                        Reservoir candidate_6 = chain_1;
                        if(_S1678)
                        {
                            float3  _S1787 = safeDivide(_S1786, chain_throughput_1);
                            (&candidate_6)->radiance = _S1787;
                        }
                        else
                        {
                            if(_S1621)
                            {
                                candidate_6 = here_0;
                                uint _S1788 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S1788;
                                (&candidate_6)->dir = light_3.dir;
                                (&candidate_6)->radiance = light_3.radiance;
                            }
                            else
                            {
                                uint _S1789 = insertBits_0(_S1474, b_7 + 1U, 5U, 5U);
                                uint _S1790 = insertBits_0(_S1789, 2U, 10U, 2U);
                                (&candidate_6)->path = _S1790;
                            }
                        }
                        Reservoir _S1791 = withEnd(candidate_6, 0U, b_7, _S1786);
                        offer(sel_8, _S1791, _S1786 * make_float3 (scale_4) / make_float3 (density_3));
                    }
                    if(nee_0)
                    {
                        if(_S1646)
                        {
                            _S1737 = false;
                        }
                        else
                        {
                            bool _S1792 = environmentMapped_0();
                            _S1737 = _S1792;
                        }
                    }
                    else
                    {
                        _S1737 = false;
                    }
                    if(_S1737)
                    {
                        uint _S1793 = (fcptMaxBounces());
                        _S1738 = b_7 < _S1793;
                    }
                    else
                    {
                        _S1738 = false;
                    }
                    if(_S1738)
                    {
                        uint _S1794 = noiseAddress(_S1472, b_7);
                        FKRay _S1795 = ray_3;
                        FKSurface _S1796 = surface_11;
                        Facets _S1797 = facets_6;
                        ShadowContext _S1798 = context_5;
                        SkySample _S1799 = sampleSky_0(&_S1795, &_S1796, wavelength_9, _S1653, is_inside_6, _S1794, &_S1797, &_S1798);
                        float3  _S1800 = pathColor(throughput_6 * _S1799.color, spectral_weight_1, wavelength_9);
                        Reservoir candidate_7 = chain_1;
                        if(_S1678)
                        {
                            float3  _S1801 = safeDivide(_S1800, chain_throughput_1);
                            (&candidate_7)->radiance = _S1801;
                        }
                        else
                        {
                            if(_S1621)
                            {
                                candidate_7 = here_0;
                                uint _S1802 = insertBits_0((&candidate_7)->path, 1U, 21U, 1U);
                                (&candidate_7)->path = _S1802;
                                (&candidate_7)->dir = _S1799.dir;
                                (&candidate_7)->radiance = _S1799.radiance;
                            }
                            else
                            {
                                uint _S1803 = insertBits_0(_S1474, b_7 + 1U, 5U, 5U);
                                uint _S1804 = insertBits_0(_S1803, 2U, 10U, 2U);
                                (&candidate_7)->path = _S1804;
                            }
                        }
                        Reservoir _S1805 = withEnd(candidate_7, 4U, b_7, _S1800);
                        offer(sel_8, _S1805, _S1800 * make_float3 (scale_4) / make_float3 (density_3));
                    }
                }
            }
            throughput_7 = throughput_6;
            density_5 = density_3;
        }
        bool _S1806;
        bool _S1807;
        bool _S1808;
        bool straight_0;
        bool _S1809;
        bool _S1810;
        bool _S1811;
        bool _S1812;
        bool _S1813;
        bool _S1814;
        bool _S1815;
        bool _S1816;
        bool _S1817;
        bool _S1818;
        bool _S1819;
        bool _S1820;
        bool _S1821;
        bool _S1822;
        uint b_10;
        float3  throughput_9;
        float3  f_11;
        float3  throughput_10;
        float3  throughput_11;
        float density_7;
        float sky_pdf_3;
        float spread_4;
        if(scatter_2)
        {
            if(replay_2)
            {
                viewed_1 = _S1692;
            }
            else
            {
                viewed_1 = false;
            }
            uint _S1823 = extractBits_0(_S1446, 15U, 3U);
            uint _S1824 = extractBits_0(_S1446, 18U, 3U);
            uint _S1825 = _slang_select(_S1691, _S1824,_S1823);
            float3  _S1826 = r_8->dir;
            bool refracted_8 = _S1825 == 1U;
            SampleBSDF _S1827 = SampleBSDF_x24init_0(_S1444, _S1444, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_5 = _S1827;
            if(viewed_1)
            {
                uint _S1828 = extractBits_0(_S1446, 22U, 1U);
                bool _S1829 = is_inside_6 != (_S1828 == 1U);
                if(_S1829)
                {
                    return _S1445;
                }
                bool _S1830 = _S1449 == 1U;
                if(_S1830)
                {
                    float3  _S1831 = (fcptHitPosition((_S1461)));
                    throughput_9 = _S1831;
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
                    BSDFMaterial _S1832 = _S1644;
                    bool _S1833 = isTranslucent_0(&_S1832);
                    if(_S1833)
                    {
                        refracted_7 = _S1825 == 0U;
                    }
                    else
                    {
                        refracted_7 = false;
                    }
                    if(refracted_7)
                    {
                        float3  _S1834 = (&surface_11)->smooth_n;
                        float3  _S1835 = throughput_9 - (&ray_3)->origin;
                        float3  _S1836 = _slang_select(_S1830, _S1835,_S1826);
                        wrong_side_0 = (dot_0(_S1834, _S1836) * _S1622) < 0.0f;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    refracted_7 = wrong_side_0;
                }
                if(_S1830)
                {
                    float3  _S1837 = (&ray_3)->origin;
                    float _S1838 = (&surface_11)->geometry_offset;
                    float3  _S1839 = (&surface_11)->smooth_n;
                    float3  _S1840 = - (&surface_11)->smooth_n;
                    bool _S1841 = is_inside_6 != refracted_7;
                    float3  _S1842 = _slang_select(_S1841, _S1840,_S1839);
                    float3  _S1843 = throughput_9 - (_S1837 + make_float3 (_S1838) * _S1842);
                    float3  _S1844 = ((((_S1843)) * make_float3(rnorm3df(((_S1843)).x, ((_S1843)).y, ((_S1843)).z))));
                    f_11 = _S1844;
                }
                else
                {
                    f_11 = _S1826;
                }
                if(_S1646)
                {
                    wrong_side_0 = false;
                }
                else
                {
                    bool _S1845 = wrongSide_0(is_inside_6, refracted_7, f_11, (&surface_11)->geometry_n);
                    wrong_side_0 = _S1845;
                }
                if(wrong_side_0)
                {
                    return _S1445;
                }
                float3  _S1846 = throughput_9;
                throughput_9 = f_11;
                b_10 = _S1825;
                wrong_side_0 = false;
                f_11 = _S1846;
            }
            else
            {
                bool _S1847 = !_S1691;
                if(_S1847)
                {
                    SampleBSDF bsdf_sampled_0;
                    SampleBSDF _S1848;
                    if(_S1646)
                    {
                        SampleBSDF _S1849 = (fcptSampleHair(((&surface_11)->hair), (_S1644.albedo), (_S1644.specular_tint), ((&ray_3)->unit_direction), ((&surface_11)->random_state)));
                        _S1848 = _S1849;
                    }
                    else
                    {
                        SampleBSDF _S1850 = sampleBSDF((&ray_3)->unit_direction, (&surface_11)->smooth_n, _S1644, _S1653.x, _S1653.y, facets_6, (&surface_11)->random_state, _S1708);
                        _S1848 = _S1850;
                    }
                    bsdf_sampled_0 = _S1848;
                    if(_S1646)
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
                            return _S1445;
                        }
                        break;
                    }
                    if(_S1646)
                    {
                        wrong_side_0 = false;
                    }
                    else
                    {
                        bool _S1851 = wrongSide_0(is_inside_6, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n);
                        wrong_side_0 = _S1851;
                    }
                    if(wrong_side_0)
                    {
                        _S1737 = (_S1644.transmission) > 0.0f;
                    }
                    else
                    {
                        _S1737 = false;
                    }
                    if(_S1737)
                    {
                        float _S1852 = _S1653.x;
                        float _S1853 = _S1653.y;
                        Facets _S1854 = drawFacets((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, _S1644, (&bsdf_sampled_0)->random_state);
                        SampleBSDF _S1855 = sampleBSDF((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, _S1644, _S1852, _S1853, _S1854, (&bsdf_sampled_0)->random_state, _S1708);
                        (&bsdf_sampled_0)->unit_direction = _S1855.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S1855.refracted;
                        (&bsdf_sampled_0)->throughput = _S1855.throughput;
                        (&bsdf_sampled_0)->lobe = _S1855.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S1856 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n)) * (&surface_11)->geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S1856;
                        }
                    }
                    uint _S1857 = (&bsdf_sampled_0)->lobe;
                    float3  _S1858 = (&bsdf_sampled_0)->unit_direction;
                    bool _S1859 = (&bsdf_sampled_0)->refracted;
                    lobe_5 = bsdf_sampled_0;
                    float _S1860 = (&bsdf_sampled_0)->pdf;
                    float _S1861 = _slang_select(wrong_side_0, 0.0f,_S1860);
                    (&lobe_5)->pdf = _S1861;
                    throughput_9 = _S1858;
                    b_10 = _S1857;
                    refracted_7 = _S1859;
                }
                else
                {
                    throughput_9 = _S1826;
                    b_10 = _S1825;
                    wrong_side_0 = false;
                    refracted_7 = refracted_8;
                }
                f_11 = reconnection_0;
            }
            if(viewed_1)
            {
                _S1737 = true;
            }
            else
            {
                _S1737 = _S1691;
            }
            if(_S1737)
            {
                if(_S1646)
                {
                    SampleBSDF _S1862 = (fcptConnectHair(((&surface_11)->hair), (_S1644.albedo), (_S1644.specular_tint), ((&ray_3)->unit_direction), (throughput_9)));
                    lobe_5 = _S1862;
                }
                else
                {
                    float3  _S1863 = (&ray_3)->unit_direction;
                    float3  _S1864 = negate_0(_S1863);
                    float _S1865 = sign_0(_S1622);
                    float3  _S1866 = (&surface_11)->smooth_n * make_float3 (_S1865);
                    float _S1867 = dot_0(_S1866, throughput_9);
                    float _S1868 = _S1644.roughness;
                    float _S1869 = _S1868 * _S1868;
                    AnisotropicFrame _S1870 = anisotropicFrame(_S1644, _S1866);
                    SheenProfile _S1871 = sheenProfile(_S1864, _S1866, _S1644);
                    CoatFrame _S1872 = coatFrame(_S1644, _S1866);
                    float3  _S1873 = coatSeries(_S1872, _S1644);
                    float3  _S1874 = reflectedHalf(_S1863, throughput_9);
                    bool _S1875 = b_10 == 1U;
                    if(_S1875)
                    {
                        float3  _S1876 = refractedHalf(_S1863, throughput_9, (&surface_11)->smooth_n, _S1653.x, _S1653.y);
                        throughput_10 = _S1876;
                    }
                    else
                    {
                        throughput_10 = _S1874;
                    }
                    Facets _S1877 = facets_6;
                    float3  _S1878 = facets_6.coat_h;
                    bool _S1879 = (dot_0(_S1878, _S1878)) > 0.0f;
                    float3  _S1880 = _slang_select(_S1879, _S1874,_S1444);
                    float _S1881 = _S1653.x;
                    float _S1882 = _S1653.y;
                    Weights _S1883 = lobeWeights(_S1863, _S1864, _S1866, facets_6.h, _S1877.coat_h, throughput_10, _S1880, _S1870, _S1871, _S1872, _S1873, _S1644, _S1881, _S1882);
                    switch(b_10)
                    {
                    case 0U:
                        {
                            float _S1884 = diffusePDF(_S1867, (F32_abs((_S1622))), _S1644, _S1883);
                            float3  _S1885 = diffuseBSDF(throughput_9, _S1866, _S1644, _S1883);
                            density_7 = _S1884;
                            throughput_11 = _S1885;
                            break;
                        }
                    case 1U:
                        {
                            float _S1886 = dot_0(throughput_9, throughput_10);
                            float _S1887 = vndfPDF(_S1864, throughput_10, _S1866, (F32_abs((_S1622))), _S1869, _S1870, _S1883.v_dot_h);
                            float _S1888 = refractPDF(_S1886, _S1887, _S1883, _S1881, _S1882);
                            float _S1889 = maskingG1(throughput_9, _S1866, -1.0f, _S1869, _S1870);
                            float3  _S1890 = refractBSDF(_S1889, _S1644, _S1883);
                            density_7 = _S1888;
                            throughput_11 = _S1890;
                            break;
                        }
                    case 4U:
                        {
                            float _S1891 = sheenVelvetPDF(_S1867, (F32_abs((_S1622))), _S1883);
                            float3  _S1892 = sheenVelvetBSDF(throughput_9, _S1864, _S1874, _S1866, _S1644, _S1883);
                            density_7 = _S1891;
                            throughput_11 = _S1892;
                            break;
                        }
                    case 5U:
                        {
                            float _S1893 = coatPDF(_S1864, _S1880, _S1872, _S1883);
                            float3  _S1894 = coatBSDF(_S1883);
                            density_7 = _S1893;
                            throughput_11 = _S1894;
                            break;
                        }
                    case 6U:
                        {
                            ToonProfile _S1895 = toonProfile(_S1864, _S1866, _S1644);
                            float _S1896 = toonPDF(throughput_9, _S1866, _S1895, _S1883);
                            float3  _S1897 = toonBSDF(throughput_9, _S1866, _S1895, _S1883);
                            density_7 = _S1896;
                            throughput_11 = _S1897;
                            break;
                        }
                    default:
                        {
                            float _S1898 = vndfPDF(_S1864, throughput_10, _S1866, (F32_abs((_S1622))), _S1869, _S1870, _S1883.v_dot_h);
                            float _S1899 = reflectPDF(_S1898, _S1883);
                            float _S1900 = maskingG1(throughput_9, _S1866, 1.0f, _S1869, _S1870);
                            float3  _S1901 = reflectBSDF(_S1900, _S1883);
                            density_7 = _S1899;
                            throughput_11 = _S1901;
                            break;
                        }
                    }
                    bool _S1902 = density_7 > 0.0f;
                    if(_S1902)
                    {
                        SampleBSDF _S1903 = SampleBSDF_x24init_0(throughput_9, throughput_11, (&surface_11)->random_state, _S1875, b_10, density_7);
                        lobe_5 = _S1903;
                    }
                }
            }
            bool _S1904 = b_10 == 0U;
            if(_S1904)
            {
                _S1738 = true;
            }
            else
            {
                _S1738 = b_10 == 4U;
            }
            if(_S1738)
            {
                _S1806 = true;
            }
            else
            {
                _S1806 = b_10 == 6U;
            }
            bool _S1905 = b_10 == 5U;
            float _S1906 = _slang_select(_S1905, _S1644.coat_roughness,_S1644.roughness);
            if(_S1646)
            {
                _S1807 = false;
            }
            else
            {
                bool _S1907 = !_S1806;
                if(_S1907)
                {
                    bool _S1908 = _S1906 == 0.0f;
                    if(_S1908)
                    {
                        _S1807 = true;
                    }
                    else
                    {
                        bool _S1909 = b_10 == 1U;
                        if(_S1909)
                        {
                            _S1807 = (_S1653.x) == (_S1653.y);
                        }
                        else
                        {
                            _S1807 = false;
                        }
                    }
                }
                else
                {
                    _S1807 = false;
                }
            }
            bool _S1910 = !_S1646;
            if(_S1910)
            {
                _S1808 = b_10 == 1U;
            }
            else
            {
                _S1808 = false;
            }
            if(_S1808)
            {
                straight_0 = (_S1644.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_0)
            {
                _S1809 = _S1910;
            }
            else
            {
                _S1809 = false;
            }
            if(_S1809)
            {
                _S1810 = b_10 == 1U;
            }
            else
            {
                _S1810 = false;
            }
            if(_S1810)
            {
                _S1811 = (_S1653.x) == (_S1653.y);
            }
            else
            {
                _S1811 = false;
            }
            BSDFMaterial _S1911 = _S1644;
            bool _S1912 = isTranslucent_0(&_S1911);
            if(_S1912)
            {
                _S1812 = _S1904;
            }
            else
            {
                _S1812 = false;
            }
            if(_S1812)
            {
                _S1813 = (dot_0(throughput_9, (&surface_11)->geometry_n)) < 0.0f;
            }
            else
            {
                _S1813 = false;
            }
            if(nee_0)
            {
                _S1814 = !_S1807;
            }
            else
            {
                _S1814 = false;
            }
            if(_S1814)
            {
                _S1815 = !wrong_side_0;
            }
            else
            {
                _S1815 = false;
            }
            if(_S1815)
            {
                float _S1913 = (&lobe_5)->pdf;
                float3  _S1914 = (&ray_3)->origin;
                float3  _S1915 = (&surface_11)->smooth_n;
                float3  _S1916 = _slang_select(_S1650, _S1444,_S1915);
                float3  _S1917 = (&ray_3)->origin;
                float _S1918 = (&surface_11)->geometry_offset;
                float3  _S1919 = (&surface_11)->smooth_n;
                float3  _S1920 = - (&surface_11)->smooth_n;
                float3  _S1921 = _slang_select(_S1813, _S1920,_S1919);
                NEEVertex _S1922 = NEEVertex_x24init_0(false, _S1913, _S1914, _S1916, _S1917 + make_float3 (_S1918) * _S1921);
                nee_vertex_1 = _S1922;
            }
            else
            {
                if(_S1646)
                {
                    _S1816 = true;
                }
                else
                {
                    bool _S1923 = b_10 != 1U;
                    if(_S1923)
                    {
                        _S1816 = true;
                    }
                    else
                    {
                        _S1816 = (_S1653.x) != (_S1653.y);
                    }
                }
                if(_S1816)
                {
                    (&nee_vertex_1)->none = true;
                }
            }
            bool _S1924 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1924)
            {
                if(_S1806)
                {
                    _S1816 = true;
                }
                else
                {
                    _S1816 = ((&lobe_5)->pdf * (&prev_1)->cos / ((&hit_4)->distance * (&hit_4)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S1816 = false;
            }
            bool _S1925 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1925)
            {
                if(_S1806)
                {
                    _S1817 = true;
                }
                else
                {
                    _S1817 = _S1906 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1817 = false;
            }
            if(_S1691)
            {
                bool _S1926 = !_S1816;
                if(_S1926)
                {
                    return _S1445;
                }
                bool _S1927 = _S1450 != 1U;
                if(_S1927)
                {
                    _S1818 = _S1450 != 2U;
                }
                else
                {
                    _S1818 = false;
                }
                if(_S1818)
                {
                    if(_S1699)
                    {
                        passes_0 = _S1456;
                    }
                    else
                    {
                        passes_0 = false;
                    }
                    if(passes_0)
                    {
                        float _S1928 = (&lobe_5)->pdf;
                        float _S1929 = _slang_select(nee_0, _S1928,0.0f);
                        float _S1930 = escapeWeight_0(_S1929, _S1826);
                        density_7 = _S1930;
                    }
                    else
                    {
                        density_7 = 1.0f;
                    }
                    return Shift_x24init_0(throughput_7 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf)) * r_8->radiance * make_float3 (density_7) / make_float3 (r_8->jac), density_5 * (&lobe_5)->pdf / r_8->jac);
                }
                float3  _S1931 = throughput_7 * make_float3 ((&lobe_5)->pdf);
                float _S1932 = density_5 * (&lobe_5)->pdf;
                throughput_10 = _S1931;
                density_7 = _S1932;
            }
            else
            {
                throughput_10 = throughput_7;
                density_7 = density_5;
            }
            uint _S1933 = (fcptLayers((hit_4)));
            bool _S1934 = _S1933 > 1U;
            if(_S1934)
            {
                _S1818 = (b_10 == 1U) != passes_0;
            }
            else
            {
                _S1818 = false;
            }
            if(viewed_1)
            {
                _S1819 = _S1818;
            }
            else
            {
                _S1819 = false;
            }
            if(_S1819)
            {
                return _S1445;
            }
            if(replay_2)
            {
                _S1820 = b_7 <= _S1460;
            }
            else
            {
                _S1820 = false;
            }
            if(_S1820)
            {
                _S1821 = _S1621;
            }
            else
            {
                _S1821 = false;
            }
            if(_S1821)
            {
                _S1822 = _S1816;
            }
            else
            {
                _S1822 = false;
            }
            bool _S1935;
            if(_S1822)
            {
                _S1935 = true;
            }
            else
            {
                if(viewed_1)
                {
                    _S1935 = !_S1817;
                }
                else
                {
                    _S1935 = false;
                }
            }
            if(_S1935)
            {
                return _S1445;
            }
            if(viewed_1)
            {
                float3  _S1936 = throughput_10 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf));
                float _S1937 = (&lobe_5)->pdf;
                throughput_11 = _S1936;
                sky_pdf_3 = _S1937;
            }
            else
            {
                float3  _S1938 = throughput_10 * max_0((&lobe_5)->throughput, _S1444);
                throughput_11 = _S1938;
                sky_pdf_3 = density_7;
            }
            bool _S1939;
            if(_S1663)
            {
                _S1939 = !_S1678;
            }
            else
            {
                _S1939 = false;
            }
            bool _S1940;
            if(_S1939)
            {
                _S1940 = _S1621;
            }
            else
            {
                _S1940 = false;
            }
            bool _S1941;
            if(_S1940)
            {
                _S1941 = _S1816;
            }
            else
            {
                _S1941 = false;
            }
            float3  chain_throughput_2;
            if(_S1941)
            {
                chain_1 = here_0;
                uint _S1942 = insertBits_0((&chain_1)->path, b_10, 18U, 3U);
                uint _S1943 = _slang_select(nee_0, 1U,0U);
                uint _S1944 = insertBits_0(_S1942, _S1943, 21U, 1U);
                (&chain_1)->path = _S1944;
                float _S1945 = (&chain_1)->jac * (&lobe_5)->pdf;
                (&chain_1)->jac = _S1945;
                (&chain_1)->dir = throughput_9;
                chain_throughput_2 = throughput_11;
            }
            else
            {
                chain_throughput_2 = chain_throughput_1;
            }
            Vertex _S1946 = Vertex_x24init_0(_S1817, b_10, (&lobe_5)->pdf, (F32_abs((dot_0((&surface_11)->geometry_n, throughput_9)))), is_inside_6);
            prev_1 = _S1946;
            float _S1947 = (&lobe_5)->pdf;
            bool _S1948 = b_10 == 1U;
            bool _S1949;
            if(_S1948)
            {
                _S1949 = (_S1653.x) == (_S1653.y);
            }
            else
            {
                _S1949 = false;
            }
            float sky_pdf_4 = _slang_select(_S1949, sky_pdf_1,_S1947);
            float _S1950 = _slang_select(_S1646, 0.0f,sky_pdf_4);
            float _S1951 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_5)->pdf))))), (3.14159274101257324f)));
            bool _S1952 = !_S1807;
            float _S1953 = _slang_select(_S1952, _S1951,0.0f);
            float _S1954 = spread_1 + _S1953;
            bool _S1955;
            if(refracted_7)
            {
                _S1955 = !_S1813;
            }
            else
            {
                _S1955 = false;
            }
            bool is_inside_7;
            if(_S1955)
            {
                bool _S1956 = !is_inside_6;
                is_inside_7 = _S1956;
            }
            else
            {
                is_inside_7 = is_inside_6;
            }
            FKSurface _S1957 = surface_11;
            bool _S1958 = boundsVolume_0(&_S1957);
            bool _S1959;
            if(_S1958)
            {
                _S1959 = !_S1818;
            }
            else
            {
                _S1959 = false;
            }
            if(_S1959)
            {
                FKSurface faced_2 = surface_11;
                float3  _S1960 = (&surface_11)->geometry_n;
                float3  _S1961 = - (&surface_11)->geometry_n;
                float3  _S1962 = _slang_select(turned_1, _S1961,_S1960);
                (&faced_2)->geometry_n = _S1962;
                FKMedium _S1963 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S1964 = (fcptOutsideMedium((hit_4)));
                FKSurface _S1965 = faced_2;
                FKMedium _S1966 = _S1963;
                FKMedium _S1967 = _S1964;
                MediumSides _S1968 = mediumSides_0(&_S1965, &_S1966, filling_2, (&ray_3)->unit_direction, &_S1967);
                bool _S1969 = ((dot_0(throughput_9, (&surface_11)->geometry_n)) > 0.0f) == ((dot_0((&surface_11)->geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S1970 = _slang_select(_S1969, _S1968.front.scatter,_S1968.behind.scatter);
                scatter_in_0 = _S1970;
                float3  _S1971 = scatter_in_0;
                float _S1972 = upsample(scatter_in_0, wavelength_9);
                float3  _S1973 = make_float3 (_S1972);
                float3  _S1974 = _slang_select(_S1686, _S1973,_S1971);
                scatter_in_0 = _S1974;
                float3  _S1975 = _slang_select(_S1969, _S1968.front.extinction,_S1968.behind.extinction);
                extinction_in_0 = _S1975;
                float3  _S1976 = extinction_in_0;
                float _S1977 = upsample(extinction_in_0, wavelength_9);
                float3  _S1978 = make_float3 (_S1977);
                float3  _S1979 = _slang_select(_S1686, _S1978,_S1976);
                extinction_in_0 = _S1979;
                float _S1980 = _slang_select(_S1969, _S1968.front.g,_S1968.behind.g);
                g_in_0 = _S1980;
                uint _S1981 = _S1968.fillings.x;
                uint _S1982 = _S1968.fillings.y;
                uint _S1983 = _slang_select(_S1969, _S1982,_S1981);
                bool _S1984 = (fcptVaryingUsed());
                uint _S1985 = _slang_select(_S1984, _S1983,4294967295U);
                filling_2 = _S1985;
            }
            (&ray_3)->unit_direction = throughput_9;
            bool _S1986 = !_S1818;
            if(_S1986)
            {
                float _S1987 = (&surface_11)->geometry_offset;
                float _S1988 = _slang_select(straight_0, 0.0f,_S1987);
                float3  _S1989 = (&surface_11)->smooth_n;
                float3  _S1990 = - (&surface_11)->smooth_n;
                bool _S1991 = is_inside_7 != _S1813;
                float3  _S1992 = _slang_select(_S1991, _S1990,_S1989);
                float3  _S1993 = (&ray_3)->origin + make_float3 (_S1988) * _S1992;
                (&ray_3)->origin = _S1993;
            }
            throughput_10 = throughput_11;
            chain_throughput_1 = chain_throughput_2;
            density_7 = sky_pdf_3;
            passes_0 = _S1818;
            viewed_1 = _S1811;
            sky_pdf_3 = _S1950;
            spread_4 = _S1954;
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
        float density_8;
        if(_S1663)
        {
            if(_S1583)
            {
                float3  _S1994 = pathColor(throughput_10 * emission_1, spectral_weight_1, wavelength_9);
                Reservoir candidate_8 = chain_1;
                uint _S1995 = extractBits_0((&chain_1)->path, 10U, 2U);
                bool _S1996 = _S1995 == 1U;
                if(_S1996)
                {
                    float3  _S1997 = safeDivide(_S1994, chain_throughput_1);
                    (&candidate_8)->radiance = _S1997;
                }
                Reservoir _S1998 = withEnd(candidate_8, 2U, b_7, _S1994);
                offer(sel_8, _S1998, _S1994 * make_float3 (scale_4) / make_float3 (density_7));
            }
            if(_S1583)
            {
                refracted_7 = true;
            }
            else
            {
                refracted_7 = scatter_2;
            }
            if(refracted_7)
            {
                float _S1999 = survivalProbability(abs_0(throughput_10), density_7);
                density_8 = _S1999;
            }
            else
            {
                density_8 = 1.0f;
            }
            uint _S2000 = (fcptMaxBounces());
            bool _S2001 = b_7 >= _S2000;
            if(_S2001)
            {
                wrong_side_0 = true;
            }
            else
            {
                bool _S2002 = density_8 < 1.0f;
                if(_S2002)
                {
                    uint _S2003 = noiseAddress(_S1472, b_7);
                    Random _S2004 = draw(_S2003, 8U);
                    wrong_side_0 = density_8 < (_S2004.value);
                }
                else
                {
                    wrong_side_0 = false;
                }
            }
            if(wrong_side_0)
            {
                break;
            }
            float _S2005 = density_7 * density_8;
            density_8 = _S2005;
        }
        else
        {
            density_8 = density_7;
        }
        uint _S2006 = layer_1 ^ 1U;
        uint _S2007 = _slang_select(passes_0, _S2006,0U);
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
            uint _S2008 = b_10 + 1U;
            b_7 = _S2008;
            layer_1 = _S2007;
            continue;
        }
        FKRay _S2009 = ray_3;
        float _S2010 = distance_1(reconnection_0, (&ray_3)->origin) * 1.0010000467300415f;
        if(replay_2)
        {
            refracted_7 = _S1692;
        }
        else
        {
            refracted_7 = false;
        }
        if(refracted_7)
        {
            wrong_side_0 = _S1449 == 1U;
        }
        else
        {
            wrong_side_0 = false;
        }
        float _S2011 = _slang_select(wrong_side_0, _S2010,4.294967296e+09f);
        bool _S2012 = !_S1646;
        if(straight_0)
        {
            _S1737 = true;
        }
        else
        {
            _S1737 = _S1646;
        }
        if(_S1737)
        {
            _S1738 = true;
        }
        else
        {
            _S1738 = _S1583;
        }
        FKHit _S2013;
        if(_S1738)
        {
            _S2013 = hit_4;
        }
        else
        {
            _S2013 = _S1709;
        }
        FKHit _S2014 = (fcptTraverseInstanceBVH((_S2009), (_S1590), (_S2011), (_S2012), (_S2013), (viewed_1)));
        hit_4 = _S2014;
        if(replay_2)
        {
            _S1806 = _S1692;
        }
        else
        {
            _S1806 = false;
        }
        if(_S1806)
        {
            _S1807 = _S1449 == 1U;
        }
        else
        {
            _S1807 = false;
        }
        if(_S1807)
        {
            _S1808 = ((&hit_4)->instance_index) == (_S1461.instance_index);
        }
        else
        {
            _S1808 = false;
        }
        if(_S1808)
        {
            _S1809 = ((&hit_4)->triangle_index) == (_S1461.triangle_index);
        }
        else
        {
            _S1809 = false;
        }
        if(_S1809)
        {
            (&hit_4)->uv = _S1461.uv;
            float _S2015 = distance_1(reconnection_0, (&ray_3)->origin);
            (&hit_4)->distance = _S2015;
        }
        if(replay_2)
        {
            _S1810 = _S1692;
        }
        else
        {
            _S1810 = false;
        }
        if(_S1810)
        {
            _S1811 = _S1449 == 3U;
        }
        else
        {
            _S1811 = false;
        }
        if(_S1811)
        {
            _S1812 = ((&hit_4)->instance_index) != 4294967295U;
        }
        else
        {
            _S1812 = false;
        }
        if(_S1812)
        {
            return _S1445;
        }
        Reservoir _S2016 = chain_1;
        uint _S2017 = filling_2;
        for(;;)
        {
            bool _S2018 = (fcptVaryingUsed());
            if(_S2018)
            {
                _S1813 = _S2017 != 4294967295U;
            }
            else
            {
                _S1813 = false;
            }
            if(_S1813)
            {
                float _S2019 = (fcptMajorant((_S2017)));
                _S1814 = _S2019 > 0.0f;
            }
            else
            {
                _S1814 = any_1(scatter_in_0 > make_float3 (0.0f));
            }
            if(replay_2)
            {
                _S1815 = _S1692;
            }
            else
            {
                _S1815 = false;
            }
            if(_S1815)
            {
                _S1816 = _S1449 == 1U;
            }
            else
            {
                _S1816 = false;
            }
            if(_S1816)
            {
                _S1817 = _S1814;
            }
            else
            {
                _S1817 = false;
            }
            if(_S1817)
            {
                ended_0 = _S1445;
                sky_pdf_2 = sky_pdf_3;
                spread_2 = spread_4;
                width_4 = width_3;
                density_4 = density_8;
                throughput_9 = throughput_10;
                b_10 = b_7;
                _S1818 = true;
                break;
            }
            bool _S2020 = (&prev_1)->rough;
            if(_S2020)
            {
                _S1818 = !_S1814;
            }
            else
            {
                _S1818 = false;
            }
            (&prev_1)->rough = _S1818;
            uint _S2021 = b_7 + 320U;
            bool _S2022 = b_7 == 4294967295U;
            uint _S2023 = _slang_select(_S2022, 384U,_S2021);
            uint _S2024 = stream(_S1472, _S2023);
            uint tracking_1 = _S2024;
            weight_2 = throughput_4;
            glowed_0 = _S1444;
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
                    _S1443 = int(2);
                    break;
                }
                float _S2025 = (&hit_4)->distance;
                if(_S1813)
                {
                    float3  _S2026 = (&ray_3)->origin;
                    float3  _S2027 = (&ray_3)->unit_direction;
                    float _S2028 = (&hit_4)->distance;
                    bool _S2029 = b_10 == 4294967295U;
                    uint _S2030 = _slang_select(_S2029, 0U,b_10);
                    uint _S2031 = (&prev_1)->lobe;
                    uint _S2032 = _slang_select(_S2029, 3U,_S2031);
                    float _S2033 = (fcptTrackMedium((_S2017), (_S2026), (_S2027), (_S2028), (&tracking_1), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S2030), (_S2032), (_S2029)));
                    spread_3 = _S2033;
                }
                else
                {
                    if(_S1814)
                    {
                        uint _S2034 = noiseAddress(_S1472, b_10);
                        Random _S2035 = draw(_S2034, 10U);
                        float _S2036 = 3.0f * _S2035.value;
                        uint _S2037 = (U32_min((uint(_S2036)), (2U)));
                        float _S2038 = - (F32_log((1.0f - (_S2036 - float(_S2037))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S2037);
                        spread_3 = _S2038;
                    }
                    else
                    {
                        spread_3 = _S2025;
                    }
                }
                bool _S2039 = !(spread_3 < ((&hit_4)->distance));
                if(_S2039)
                {
                    _S1443 = int(2);
                    break;
                }
                if(_S1813)
                {
                    _S1819 = _S1663;
                }
                else
                {
                    _S1819 = false;
                }
                if(_S1819)
                {
                    float3  _S2040 = pathColor(throughput_11 * glowed_0, spectral_weight_1, wavelength_9);
                    float3  _S2041 = _S2040 / make_float3 (density_4);
                    float3  _S2042 = sel_8->glow + _S2041;
                    sel_8->glow = _S2042;
                }
                else
                {
                }
                glowed_0 = _S1444;
                uint b_11 = b_10 + 1U;
                float3  _S2043 = (&ray_3)->origin + make_float3 (spread_3) * (&ray_3)->unit_direction;
                (&ray_3)->origin = _S2043;
                bool _S2044 = !_S1813;
                if(_S2044)
                {
                    float3  _S2045 = flightWeight_0(scatter_in_0, extinction_in_0, spread_3, true);
                    float3  _S2046 = throughput_11 * _S2045;
                    throughput_9 = _S2046;
                }
                else
                {
                    if(_S1686)
                    {
                        float _S2047 = upsample(weight_2, wavelength_9);
                        float3  _S2048 = throughput_11 * make_float3 (_S2047);
                        throughput_9 = _S2048;
                    }
                    else
                    {
                        float3  _S2049 = throughput_11 * weight_2;
                        throughput_9 = _S2049;
                    }
                }
                uint _S2050 = stream(_S1472, b_11 + 320U);
                tracking_1 = _S2050;
                weight_2 = throughput_4;
                float width_8 = width_4 + spread_2 * spread_3;
                float _S2051 = spread_2 + 3.14159274101257324f;
                if(_S1663)
                {
                    _S1820 = true;
                }
                else
                {
                    bool _S2052 = b_11 == _S1460;
                    if(_S2052)
                    {
                        _S1820 = _S2044;
                    }
                    else
                    {
                        _S1820 = false;
                    }
                }
                if(_S1820)
                {
                    float3  _S2053 = (&ray_3)->origin;
                    float3  _S2054 = (&ray_3)->unit_direction;
                    float3  _S2055 = (&ray_3)->unit_direction;
                    uint _S2056 = noiseAddress(_S1472, b_11);
                    float3  _S2057 = extinction_in_0;
                    float3  _S2058 = extinction_in_0;
                    uint2  _S2059 = make_uint2 (_S2017);
                    float3  _S2060 = (&ray_3)->unit_direction;
                    uint _S2061 = arrivalLobe_0(b_11, (&prev_1)->lobe);
                    FKHit _S2062 = _S1709;
                    ShadowContext _S2063 = ShadowContext_x24init_0(_S2057, _S2058, _S2059, _S2060, b_11, _S2061, false, spread_3, width_8, &_S2062, false);
                    ShadowContext _S2064 = _S2063;
                    TreeSample _S2065 = sampleLightTree_0(_S2053, _S2054, _S2055, 0.0f, true, _S2056, &_S2064);
                    float _S2066 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S2065.dir));
                    uint _S2067 = (fcptMaxBounces());
                    bool _S2068 = b_11 < _S2067;
                    if(_S2068)
                    {
                        _S1821 = (_S2065.density) > 0.0f;
                    }
                    else
                    {
                        _S1821 = false;
                    }
                    float _S2069 = _slang_select(_S1821, _S2066,0.0f);
                    float3  _S2070 = throughput_9 * _S2065.radiance;
                    float _S2071 = powerHeuristic(_S2065.density, _S2069);
                    float3  _S2072 = pathColor(_S2070 * make_float3 (_S2066 * _S2071), spectral_weight_1, wavelength_9);
                    f_11 = _S2072;
                }
                else
                {
                    f_11 = _S1444;
                }
                if(replay_2)
                {
                    _S1821 = b_11 == _S1460;
                }
                else
                {
                    _S1821 = false;
                }
                if(_S1821)
                {
                    bool _S2073 = _S1449 == 2U;
                    if(_S2073)
                    {
                        float _S2074 = resamplingTarget(f_11);
                        _S1822 = _S2074 > 0.0f;
                    }
                    else
                    {
                        _S1822 = false;
                    }
                    if(_S1822)
                    {
                        Shift _S2075 = Shift_x24init_0(f_11, 1.0f);
                        _S1443 = int(1);
                        ended_0 = _S2075;
                        spread_3 = _S2051;
                        width_5 = width_8;
                        b_8 = b_11;
                        break;
                    }
                    _S1443 = int(1);
                    ended_0 = _S1445;
                    spread_3 = _S2051;
                    width_5 = width_8;
                    b_8 = b_11;
                    break;
                }
                if(_S1663)
                {
                    Reservoir candidate_9 = _S2016;
                    uint _S2076 = extractBits_0(_S2016.path, 24U, 8U);
                    uint _S2077 = insertBits_0(0U, _S2076, 24U, 8U);
                    uint _S2078 = extractBits_0(_S2016.path, 10U, 2U);
                    bool _S2079 = _S2078 == 1U;
                    if(_S2079)
                    {
                        float3  _S2080 = safeDivide(f_11, chain_throughput_1);
                        (&candidate_9)->radiance = _S2080;
                    }
                    else
                    {
                        uint _S2081 = insertBits_0(_S2077, b_11 + 1U, 5U, 5U);
                        uint _S2082 = insertBits_0(_S2081, 2U, 10U, 2U);
                        (&candidate_9)->path = _S2082;
                    }
                    Reservoir _S2083 = withEnd(candidate_9, 0U, b_11, f_11);
                    offer(sel_8, _S2083, f_11 * make_float3 (scale_4) / make_float3 (density_4));
                    float _S2084 = survivalProbability(abs_0(throughput_9), density_4);
                    uint _S2085 = (fcptMaxBounces());
                    bool _S2086 = b_11 >= _S2085;
                    if(_S2086)
                    {
                        _S1822 = true;
                    }
                    else
                    {
                        bool _S2087 = _S2084 < 1.0f;
                        if(_S2087)
                        {
                            uint _S2088 = noiseAddress(_S1472, b_11);
                            Random _S2089 = draw(_S2088, 8U);
                            _S1822 = _S2084 < (_S2089.value);
                        }
                        else
                        {
                            _S1822 = false;
                        }
                    }
                    if(_S1822)
                    {
                        _S1443 = int(1);
                        ended_0 = _S1445;
                        spread_3 = _S2051;
                        width_5 = width_8;
                        b_8 = b_11;
                        break;
                    }
                    float _S2090 = density_4 * _S2084;
                    density_4 = _S2090;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S2091 = noiseAddress(_S1472, b_11);
                float3  _S2092 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S2091, &phase_pdf_1);
                (&ray_3)->unit_direction = _S2092;
                NEEVertex _S2093 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_3)->origin, _S1444, (&ray_3)->origin);
                nee_vertex_1 = _S2093;
                Vertex _S2094 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_5);
                prev_1 = _S2094;
                float _S2095 = (&prev_1)->pdf;
                FKRay _S2096 = ray_3;
                FKHit _S2097 = (fcptTraverseInstanceBVH((_S2096), (true), (4.294967296e+09f), (false), (_S1709), (false)));
                hit_4 = _S2097;
                b_10 = b_11;
                throughput_11 = throughput_9;
                spread_2 = _S2051;
                width_4 = width_8;
                sky_pdf_2 = _S2095;
            }
            if(_S1443 != int(2))
            {
                spread_2 = spread_3;
                width_4 = width_5;
                b_10 = b_8;
                _S1818 = true;
                break;
            }
            ended_0 = _S1445;
            throughput_9 = throughput_11;
            _S1818 = false;
            break;
        }
        if(_S1818)
        {
            return ended_0;
        }
        if(viewed_1)
        {
            _S1819 = b_10 == b_7;
        }
        else
        {
            _S1819 = false;
        }
        bool _S2098 = ((&hit_4)->instance_index) == 4294967295U;
        if(_S2098)
        {
            Reservoir _S2099 = chain_1;
            FKRay _S2100 = ray_3;
            Vertex _S2101 = prev_1;
            NEEVertex _S2102 = nee_vertex_1;
            Shift _S2103 = escape_0(r_8, replay_2, _S1460, _S1449, _S1447, _S1450, scale_4, _S1474, &_S2099, chain_throughput_1, b_10, &_S2100, throughput_9, density_4, &_S2101, &_S2102, sky_pdf_2, spectral_weight_1, wavelength_9, sel_8);
            return _S2103;
        }
        FKHit _S2104 = hit_4;
        uint _S2105 = filling_2;
        float3  _S2106 = scatter_in_0;
        float3  _S2107 = extinction_in_0;
        float3  _S2108 = weight_2;
        float3  _S2109 = glowed_0;
        float3  _S2110 = (&ray_3)->origin + make_float3 (_S2104.distance) * (&ray_3)->unit_direction;
        (&ray_3)->origin = _S2110;
        bool _S2111 = (fcptVaryingUsed());
        if(_S2111)
        {
            _S1820 = _S2105 != 4294967295U;
        }
        else
        {
            _S1820 = false;
        }
        if(_S1820)
        {
            if(_S1663)
            {
                float3  _S2112 = pathColor(throughput_9 * _S2109, spectral_weight_1, wavelength_9);
                float3  _S2113 = _S2112 / make_float3 (density_4);
                float3  _S2114 = sel_8->glow + _S2113;
                sel_8->glow = _S2114;
            }
            else
            {
            }
            float3  _S2115 = throughput_9 * _S2108;
            throughput_11 = _S2115;
        }
        else
        {
            bool _S2116 = any_1(_S2107 > _S1444);
            if(_S2116)
            {
                float3  _S2117 = flightWeight_0(_S2106, _S2107, _S2104.distance, false);
                float3  _S2118 = throughput_9 * _S2117;
                throughput_11 = _S2118;
            }
            else
            {
                throughput_11 = throughput_9;
            }
        }
        float width_9 = width_4 + spread_2 * _S2104.distance;
        viewed_0 = _S1819;
        width_3 = width_9;
        throughput_3 = throughput_11;
        density_3 = density_4;
        sky_pdf_1 = sky_pdf_2;
        spread_1 = spread_2;
        uint _S2008 = b_10 + 1U;
        b_7 = _S2008;
        layer_1 = _S2007;
    }
    return _S1445;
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

__device__ float stratifiedWavelengthU(uint pixel_1, uint n_16, float u_4)
{
    uint _S2165 = wavelengthStratum(pixel_1, n_16);
    return (float(_S2165) + u_4) / 128.0f;
}

__device__ float3  straightThrough(BSDFMaterial material_29)
{
    return make_float3 (material_29.transmission * (1.0f - material_29.metallic)) * sqrt_0(material_29.albedo);
}

__device__ float hairRow(float3  in_dir_13, float3  t_14, float3  out_dir_3, uint p_14, float w_20, float alpha_9, uint nt_0)
{
    uint _S2166 = p_14 % 4U;
    float _S2167 = w_20 * HAIR_WIDTHS_0[_S2166];
    float _S2168 = (F32_asin((clamp_0(dot_0(out_dir_3, t_14), -1.0f, 1.0f)))) - (F32_asin((clamp_0(dot_0(in_dir_13, t_14), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S2166] * alpha_9;
    return ((F32_asinh((_S2168 / _S2167))) / (F32_asinh((3.14159274101257324f / _S2167))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_14, float3  t_15, float3  out_dir_4, uint np_0)
{
    float3  _S2169 = worldToTangent(out_dir_4, t_15);
    float3  _S2170 = worldToTangent(in_dir_14, t_15);
    return (F32_frac((((F32_atan2((_S2169.z), (_S2169.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S2170.z), (1.17549435082228751e-38f - _S2170.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_15, float3  t_16, uint p_15, float row_0, float column_0, float w_21, float alpha_10, uint nt_1, uint np_1)
{
    float3  _S2171 = worldToTangent(in_dir_15, t_16);
    uint _S2172 = p_15 % 4U;
    float _S2173 = w_21 * HAIR_WIDTHS_0[_S2172];
    float _S2174 = (F32_asin((clamp_0(dot_0(in_dir_15, t_16), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S2172] * alpha_10 + _S2173 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S2173))))));
    float _S2175 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S2171.z), (1.17549435082228751e-38f - _S2171.x)));
    float _S2176 = (F32_cos((_S2174)));
    float3  _S2177 = tangentToWorld(make_float3 (_S2176 * (F32_cos((_S2175))), (F32_sin((_S2174))), _S2176 * (F32_sin((_S2175)))), t_16);
    return _S2177;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_17, BSDFMaterial material_30, float coverage_1)
{
    float3  through_3;
    if((material_30.ior) == 1.0f)
    {
        float3  _S2178 = straightThrough(material_30);
        through_3 = _S2178;
    }
    else
    {
        through_3 = make_float3 (0.0f);
    }
    CoatFrame _S2179 = coatFrame(material_30, n_17);
    bool _S2180 = (_S2179.ior) > 0.0f;
    if(_S2180)
    {
        float _S2181 = fresnel((F32_abs((dot_0(_S2179.normal, toward_1)))), 1.0f, _S2179.ior);
        float3  _S2182 = mix_0(make_float3 (1.0f), make_float3 (1.0f - _S2181) * material_30.coat_tint, material_30.coat);
        float3  through_4 = through_3 * _S2182;
        through_3 = through_4;
    }
    return through_3 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ float rayLight(FKLight light_4, float4  a_12, float4  b_12, FKRay ray_4, float max_len_1)
{
    float3  _S2183 = float3 {a_12.x, a_12.y, a_12.z};
    float _S2184 = dot_0(_S2183, _S2183);
    bool _S2185 = !(_S2184 > 0.0f);
    if(_S2185)
    {
        FKRay _S2186 = ray_4;
        float _S2187 = raySphere_0(light_4.position, light_4.variance, &_S2186, max_len_1);
        return _S2187;
    }
    float3  _S2188 = float3 {b_12.x, b_12.y, b_12.z};
    float3  _S2189 = cross_0(_S2183, _S2188);
    float _S2190 = dot_0(ray_4.unit_direction, _S2189);
    bool _S2191 = !(_S2190 > 0.0f);
    if(_S2191)
    {
        return 4.294967296e+09f;
    }
    float _S2192 = dot_0(light_4.position - ray_4.origin, _S2189) / _S2190;
    bool _S2193 = _S2192 > 0.0000152587890625f;
    bool _S2194;
    if(_S2193)
    {
        _S2194 = _S2192 < max_len_1;
    }
    else
    {
        _S2194 = false;
    }
    bool _S2195 = !_S2194;
    if(_S2195)
    {
        return 4.294967296e+09f;
    }
    float3  _S2196 = ray_4.origin + make_float3 (_S2192) * ray_4.unit_direction - light_4.position;
    float _S2197 = dot_0(_S2196, _S2183) / _S2184;
    float _S2198 = dot_0(_S2196, _S2188) / dot_0(_S2188, _S2188);
    float2  _S2199 = make_float2 (_S2197, _S2198);
    float _S2200 = (F32_max((_S2197 * _S2197), (_S2198 * _S2198)));
    float _S2201 = dot_1(_S2199, _S2199);
    bool _S2202 = (a_12.w) > 0.0f;
    float _S2203 = _slang_select(_S2202, _S2201,_S2200);
    bool _S2204 = _S2203 <= 1.0f;
    float _S2205 = _slang_select(_S2204, _S2192,4.294967296e+09f);
    return _S2205;
}

__device__ Shift walk_hook(Domain dom_9, Reservoir r_9, bool replay_3, float scale_5, Selection * sel_9)
{
    Domain _S2206 = dom_9;
    Reservoir _S2207 = r_9;
    Shift _S2208 = walk_0(&_S2206, &_S2207, replay_3, scale_5, sel_9);
    return _S2208;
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
        uint _S2209 = size_1 - 1U;
        uint _S2210 = (x_27 + size_1 / 2U) & _S2209;
        bool _S2211 = i_28 < 2U;
        uint _S2212 = _slang_select(_S2211, x_27,_S2210);
        uint l_5 = _S2212;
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
            uint _S2213 = hash(((r_10 ^ (t_17 << 16U)) ^ (k_4 << 28U)) ^ ((i_28 & 1U) << 31U));
            uint _S2214 = l_5 ^ (_S2213 & _S2209);
            uint k_5 = k_4 + 1U;
            l_5 = r_10;
            r_10 = _S2214;
            k_4 = k_5;
        }
        uint _S2215 = l_5 + r_10 * size_1;
        uint _S2216 = size_1 * size_1;
        uint _S2217;
        if(_S2216 >= 65536U)
        {
            uint _S2218 = _S2215 / (_S2216 / 65536U);
            _S2217 = _S2218;
        }
        else
        {
            uint _S2219 = 65536U / _S2216;
            _S2217 = _S2215 * _S2219;
        }
        ranks_0[i_28] = _S2217;
        uint i_29 = i_28 + 1U;
        i_28 = i_29;
    }
    bool _S2220 = (ranks_0[int(0)]) == 65535U;
    bool _S2221;
    if(_S2220)
    {
        _S2221 = (ranks_0[int(1)]) == 65535U;
    }
    else
    {
        _S2221 = false;
    }
    bool _S2222 = (ranks_0[int(2)]) == 65535U;
    bool _S2223;
    if(_S2222)
    {
        _S2223 = (ranks_0[int(3)]) == 65535U;
    }
    else
    {
        _S2223 = false;
    }
    if(_S2221)
    {
        _S2221 = (ranks_0[int(3)]) != 65535U;
    }
    else
    {
        _S2221 = false;
    }
    if(_S2221)
    {
        _S2221 = true;
    }
    else
    {
        if(_S2223)
        {
            _S2221 = (ranks_0[int(1)]) != 65535U;
        }
        else
        {
            _S2221 = false;
        }
    }
    uint _S2224 = ranks_0[int(0)];
    uint _S2225 = ranks_0[int(1)];
    uint _S2226 = ranks_0[int(3)];
    uint _S2227 = _slang_select(_S2221, _S2226,_S2225);
    return _S2224 | (_S2227 << 16U);
}

__device__ uint3  noiseBlock(uint sweep_0, uint colour_0, uint block_0, uint size_2)
{
    uint _S2228 = hash(sweep_0 * 7919U + 1U);
    uint _S2229 = size_2 / 16U;
    uint _S2230 = block_0 % _S2229;
    uint _S2231 = block_0 / _S2229;
    uint _S2232 = _S2231 % _S2229;
    uint _S2233 = block_0 / (_S2229 * _S2229);
    uint3  _S2234 = make_uint3 (_S2230, _S2232, _S2233);
    uint3  _S2235 = make_uint3 (colour_0 & 1U, (colour_0 >> 1U) & 1U, colour_0 >> 2U);
    return _S2234 * make_uint3 (16U) + _S2235 * make_uint3 (8U) + make_uint3 (_S2228 & 7U, (_S2228 >> 3U) & 7U, (_S2228 >> 6U) & 7U);
}

#undef Matrix
