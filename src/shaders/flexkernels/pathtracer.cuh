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
    float _S210 = node_0.phi * _S207 / (F32_max((_S193), (length_0(_S190) / 2.0f)));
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
    bool _S253 = (_S252.x) == 2U;
    if(_S253)
    {
        FKLight _S254 = (fcptLight((_S252.y)));
        float _S255 = sphereDensity(_S254.position, _S254.variance, start_3);
        return probability_1 * _S255;
    }
    uint _S256 = _S252.y;
    uint _S257 = (fcptTriangleOffset((_S256)));
    Matrix<float, 3, 3>  _S258 = (fcptWorldTriangle((_S256), (_S257 + _S252.z)));
    float _S259 = solidAngle(probability_1, cross_0(_S258.rows[int(1)] - _S258.rows[int(0)], _S258.rows[int(2)] - _S258.rows[int(0)]), light_point_0 - start_3);
    return _S259;
}

static __device__ float3  environment_0(float3  dir_3, uint depth_0, uint lobe_0)
{
    uint2  _S260 = (fcptEnvironmentMapSize());
    bool _S261 = all_0(_S260 > make_uint2 (1U));
    if(_S261)
    {
        float3  _S262 = (fcptEnvMapSample((dir_3), (depth_0), (lobe_0)));
        return _S262;
    }
    float3  _S263 = (fcptAmbient());
    return _S263;
}

static __device__ bool environmentMapped_0()
{
    uint2  _S264 = (fcptEnvironmentCdfSize());
    bool _S265 = !all_0(_S264 > make_uint2 (1U));
    if(_S265)
    {
        return false;
    }
    uint2  _S266 = (fcptEnvironmentMapSize());
    return all_0(_S266 > make_uint2 (1U));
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
    uint2  _S267 = (fcptEnvironmentCdfSize());
    uint2  _S268 = _S267 - make_uint2 (1U, 0U);
    float3  _S269 = skyFrame_0(dir_4);
    float2  _S270 = make_float2 ((F32_atan2((- _S269.z), (- _S269.x))) / 6.28318548202514648f + 0.5f, (F32_acos((clamp_0(_S269.y, -1.0f, 1.0f)))) / 3.14159274101257324f);
    float2  _S271 = make_float2 ((float)_S268.x, (float)_S268.y);
    float2  _S272 = _S270 * _S271;
    uint2  _S273 = make_uint2 ((uint)_S272.x, (uint)_S272.y);
    uint2  _S274 = min_0(_S273, _S268 - make_uint2 (1U));
    float4  _S275 = (fcptEnvironmentCdf((_S274)));
    float _S276 = _S275.y;
    uint _S277 = _S268.x;
    float4  _S278 = (fcptEnvironmentCdf((make_uint2 (_S277, _S274.y))));
    float _S279 = _S276 * _S278.y;
    return _S279 * float(_S277 * _S268.y) / (19.73921012878417969f * length_1(float2 {_S269.x, _S269.z}));
}

static __device__ float escapeWeight_0(float pdf_0, float3  dir_5)
{
    bool _S280 = pdf_0 <= 0.0f;
    bool _S281;
    if(_S280)
    {
        _S281 = true;
    }
    else
    {
        bool _S282 = environmentMapped_0();
        _S281 = !_S282;
    }
    if(_S281)
    {
        return 1.0f;
    }
    float _S283 = environmentPdf_0(dir_5);
    return pdf_0 / (pdf_0 + _S283);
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
    uint _S284 = hash(index_0);
    uint _S285 = hash(seed_3 ^ _S284);
    return _S285;
}

__device__ uint2  noiseOffset(uint k_0, uint size_0)
{
    return ((make_uint2 (k_0 * 3242174889U, k_0 * 2447445414U) >> make_uint2 (16U)) * make_uint2 (size_0)) >> make_uint2 (16U);
}

static __device__ uint noiseTexel_0(uint address_0, uint variable_0)
{
    uint _S286 = address_0 >> 22U;
    uint _S287 = _S286 / 32U;
    uint _S288 = (fkBlueNoiseSize());
    uint _S289 = variable_0 & 2147483647U;
    uint _S290 = stream(_S287, _S289);
    uint2  _S291 = make_uint2 (address_0 & 2047U, (address_0 >> 11U) & 2047U);
    uint2  _S292 = noiseOffset(_S289, _S288);
    uint2  _S293 = _S291 + _S292;
    uint2  _S294 = noiseOffset(4096U + _S287, _S288);
    uint2  _S295 = (_S293 + _S294 + make_uint2 (_S290, _S290 >> 16U)) & make_uint2 (_S288 - 1U);
    uint _S296 = (fkBlueNoise((_S295.x), (_S295.y), ((_S286 + ((_S287 * 2654435769U) >> 27U)) % 32U)));
    return _S296;
}

struct Random
{
    uint state;
    float value;
};

static __device__ Random Random_x24init_0(uint state_0, float value_0)
{
    Random _S297;
    (&_S297)->state = state_0;
    (&_S297)->value = value_0;
    return _S297;
}

__device__ Random pcg(uint state_1)
{
    uint _S298 = hash(state_1);
    float value_1 = float(_S298 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S298, value_1);
}

static __device__ float noiseValue_0(uint rank_0)
{
    return (float(rank_0 & 65535U) + 0.5f) / 6.5536e+04f;
}

__device__ __noinline__ float2  drawPair(uint address_1, uint variable_1)
{
    uint _S299 = noiseTexel_0(address_1, variable_1);
    bool _S300 = _S299 == 4294967295U;
    if(_S300)
    {
        uint _S301 = stream(address_1, variable_1);
        Random _S302 = pcg(_S301);
        Random _S303 = pcg(_S302.state);
        return make_float2 (_S302.value, _S303.value);
    }
    float _S304 = noiseValue_0(_S299);
    float _S305 = noiseValue_0(_S299 >> 16U);
    return make_float2 (_S304, _S305);
}

static __device__ SkySample SkySample_x24init_0(float3  dir_6, float3  radiance_0, float3  color_0, uint random_state_2)
{
    SkySample _S306;
    (&_S306)->dir = dir_6;
    (&_S306)->radiance = radiance_0;
    (&_S306)->color = color_0;
    (&_S306)->random_state = random_state_2;
    return _S306;
}

__device__ static const FixedArray<float, 243>  SPECTRAL_PRIMARIES_0 = { {
    0.028201999142766f, 9.99999997475242708e-07f, 0.97179698944091797f, 0.02820000052452087f, 0.0f, 0.97180002927780151f, 0.02819300070405006f, 0.0f, 0.97180700302124023f, 0.0281750001013279f, 0.0f, 0.9718250036239624f, 0.02813299931585789f, 0.0f, 0.97186702489852905f, 0.02804199978709221f, 0.0f, 0.9719579815864563f, 0.02786399982869625f, 0.0f, 0.97213602066040039f, 0.0275299996137619f, 0.0f, 0.9724699854850769f, 0.02692800015211105f, 0.0f, 0.97307199239730835f, 0.02592499926686287f, 0.0f, 0.97407501935958862f, 0.02444599941372871f, 0.0f, 0.97555398941040039f, 0.02258899994194508f, 0.0f, 0.97741097211837769f, 0.02068600058555603f, 0.0f, 0.97931402921676636f, 0.01939599961042404f, 0.0f, 0.98060399293899536f, 0.01972600072622299f, 0.0f, 0.9802740216255188f, 0.02305700071156025f, 0.0f, 0.97694301605224609f, 0.0282990001142025f, 0.00548999989405274f, 0.96621102094650269f, 0.02276800014078617f, 0.04560500010848045f, 0.93162697553634644f, 0.0118180001154542f, 0.11352799832820892f, 0.87465399503707886f, 0.00192399998195469f, 0.20037899911403656f, 0.79769700765609741f, 0.0f, 0.29692500829696655f, 0.70307499170303345f, 0.0f, 0.40064999461174011f, 0.5993499755859375f, 0.0f, 0.50742298364639282f, 0.49257698655128479f, 0.0f, 0.61289197206497192f, 0.38710799813270569f, 0.0f, 0.71311402320861816f, 0.28688600659370422f, 0.0f, 0.8042140007019043f, 0.1957859992980957f, 0.0f, 0.88220900297164917f, 0.11779099702835083f, 0.0f, 0.94313102960586548f, 0.05686900019645691f, 0.0f, 0.98336499929428101f, 0.01663500070571899f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99855601787567139f, 0.00144400005228817f, 0.0f, 0.97892600297927856f, 0.02107400074601173f, 0.03028500080108643f, 0.92923498153686523f, 0.04047999903559685f, 0.10447199642658234f, 0.84615302085876465f, 0.04937500134110451f, 0.21104000508785248f, 0.73897498846054077f, 0.04998499900102615f, 0.33820000290870667f, 0.61719298362731934f, 0.04460699856281281f, 0.47420701384544373f, 0.49019300937652588f, 0.03559999912977219f, 0.60847699642181396f, 0.3664110004901886f, 0.02511199936270714f, 0.73185497522354126f, 0.25317299365997314f, 0.01497200038284063f, 0.83687901496887207f, 0.15642799437046051f, 0.00669299997389317f, 0.91802400350570679f, 0.08053100109100342f, 0.00144499994348735f, 0.97194302082061768f, 0.02805699966847897f, 0.0f, 0.99879997968673706f, 0.00120000005699694f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999701976776123f, 9.99999997475242708e-07f, 1.99999999495048542e-06f, 0.99999499320983887f, 1.99999999495048542e-06f, 3.00000010611256585e-06f, 0.99999302625656128f, 1.99999999495048542e-06f, 4.99999987368937582e-06f, 0.99998897314071655f, 3.99999998990097083e-06f, 7.00000009601353668e-06f, 0.9999840259552002f, 6.00000021222513169e-06f, 0.00000999999974738f, 0.99997901916503906f, 0.0000079999999798f, 0.00001299999985349f, 0.99997401237487793f, 0.00000999999974738f, 0.0000159999999596f, 0.99997299909591675f, 0.00001200000042445f, 0.00001499999962107f, 0.99996697902679443f, 0.00001499999962107f, 0.00001800000063668f, 0.9999690055847168f, 0.00001499999962107f, 0.0000159999999596f, 0.9999619722366333f, 0.00001700000029814f, 0.00002099999983329f
} };
__device__ float upsample(float3  rgb_0, float wavelength_0)
{
    float _S307 = clamp_0((wavelength_0 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S308 = (U32_min((uint(_S307)), (79U)));
    uint _S309 = 3U * _S308;
    float3  _S310 = make_float3 (SPECTRAL_PRIMARIES_0[_S309], SPECTRAL_PRIMARIES_0[_S309 + 1U], SPECTRAL_PRIMARIES_0[_S309 + 2U]);
    float3  _S311 = make_float3 (SPECTRAL_PRIMARIES_0[_S309 + 3U], SPECTRAL_PRIMARIES_0[_S309 + 4U], SPECTRAL_PRIMARIES_0[_S309 + 5U]);
    return dot_0(rgb_0, _S310 + (_S311 - _S310) * make_float3 (_S307 - float(_S308)));
}

__device__ BSDFMaterial atWavelength(BSDFMaterial material_0, float wavelength_1)
{
    BSDFMaterial at_0 = material_0;
    float _S312 = upsample(material_0.albedo, wavelength_1);
    float3  _S313 = make_float3 (_S312);
    (&at_0)->albedo = _S313;
    float _S314 = upsample(material_0.emissive, wavelength_1);
    float3  _S315 = make_float3 (_S314);
    (&at_0)->emissive = _S315;
    float _S316 = upsample(material_0.absorption, wavelength_1);
    float3  _S317 = make_float3 (_S316);
    (&at_0)->absorption = _S317;
    float _S318 = upsample(material_0.specular_tint, wavelength_1);
    float3  _S319 = make_float3 (_S318);
    (&at_0)->specular_tint = _S319;
    float _S320 = upsample(material_0.translucent, wavelength_1);
    float3  _S321 = make_float3 (_S320);
    (&at_0)->translucent = _S321;
    float _S322 = upsample(material_0.sheen, wavelength_1);
    float3  _S323 = make_float3 (_S322);
    (&at_0)->sheen = _S323;
    float _S324 = upsample(material_0.coat_tint, wavelength_1);
    float3  _S325 = make_float3 (_S324);
    (&at_0)->coat_tint = _S325;
    return at_0;
}

__device__ BSDFMaterial pathMaterial(BSDFMaterial material_1, float wavelength_2)
{
    BSDFMaterial _S326;
    if(wavelength_2 > 0.0f)
    {
        BSDFMaterial _S327 = atWavelength(material_1, wavelength_2);
        _S326 = _S327;
    }
    else
    {
        _S326 = material_1;
    }
    return _S326;
}

static __device__ float3  negate_0(float3  x_12)
{
    return - x_12;
}

static __device__ float sign_0(float e_0)
{
    bool _S328 = e_0 < 0.0f;
    float _S329 = _slang_select(_S328, -1.0f,0.0f);
    bool _S330 = e_0 > 0.0f;
    float _S331 = _slang_select(_S330, 1.0f,_S329);
    return _S331;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S332;
    (&_S332)->tangent = tangent_0;
    (&_S332)->alphas = alphas_0;
    return _S332;
}

__device__ float3  tangentToWorld(float3  v_0, float3  n_1)
{
    float3  a_1 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S333 = (F32_abs((dot_0(n_1, a_1)))) > 0.9999847412109375f;
    float3  a_2;
    if(_S333)
    {
        float3  _S334 = make_float3 (1.0f, 0.0f, 0.0f);
        a_2 = _S334;
    }
    else
    {
        a_2 = a_1;
    }
    float3  _S335 = cross_0(n_1, a_2);
    float3  _S336 = ((((_S335)) * make_float3(rnorm3df(((_S335)).x, ((_S335)).y, ((_S335)).z))));
    float3  _S337 = cross_0(n_1, _S336);
    return make_float3 (v_0.x) * _S336 + make_float3 (v_0.y) * n_1 + make_float3 (v_0.z) * _S337;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_2, float3  n_i_0)
{
    float3  _S338;
    float _S339 = material_2.roughness;
    float _S340 = _S339 * _S339;
    bool _S341 = (material_2.anisotropy) == 0.0f;
    bool _S342;
    if(_S341)
    {
        _S342 = true;
    }
    else
    {
        _S342 = !(_S340 > 0.0f);
    }
    if(_S342)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    for(;;)
    {
        float3  _S343 = material_2.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_2.tangent));
        bool _S344 = (dot_0(_S343, _S343)) > 0.0f;
        if(_S344)
        {
            float3  _S345 = ((((_S343)) * make_float3(rnorm3df(((_S343)).x, ((_S343)).y, ((_S343)).z))));
            _S338 = _S345;
            break;
        }
        float3  _S346 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
        float3  _S347 = ((((_S346)) * make_float3(rnorm3df(((_S346)).x, ((_S346)).y, ((_S346)).z))));
        _S338 = _S347;
        break;
    }
    float _S348 = 6.28318548202514648f * material_2.anisotropic_rotation;
    float _S349 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_2.anisotropy))))));
    float _S350 = 1.0f / _S349;
    bool _S351 = (material_2.anisotropy) < 0.0f;
    float _S352 = _slang_select(_S351, _S350,_S349);
    return AnisotropicFrame_x24init_0(_S338 * make_float3 ((F32_cos((_S348)))) + cross_0(n_i_0, _S338) * make_float3 ((F32_sin((_S348)))), make_float2 (_S340 / _S352, _S340 * _S352));
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S353;
    (&_S353)->on = on_0;
    (&_S353)->albedo = albedo_0;
    return _S353;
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
    SheenProfile _S354 = SheenProfile_x24init_0(false, 0.0f);
    float _S355 = rgb_to_greyscale(material_3.sheen);
    bool _S356 = _S355 > 0.0f;
    SheenProfile profile_0;
    if(_S356)
    {
        float _S357 = clamp_0((F32_sqrt(((F32_max((dot_0(n_i_1, v_1)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S358 = (U32_min((uint(_S357)), (22U)));
        float _S359 = (F32_sqrt((0.05000000074505806f)));
        float _S360 = (F32_sqrt((0.00999999977648258f)));
        bool _S361 = (material_3.velvet) > 0.0f;
        float _S362 = _slang_select(_S361, _S360,_S359);
        float _S363 = (clamp_0((F32_sqrt(((F32_max((material_3.sheen_roughness), (0.0f)))))), _S362, 1.0f) - _S362) / (1.0f - _S362) * 23.0f;
        uint _S364 = (U32_min((uint(_S363)), (22U)));
        uint _S365 = _S358 * 24U + _S364;
        float _S366 = _S357 - float(_S358);
        float _S367 = _S363 - float(_S364);
        if(_S361)
        {
            uint _S368 = _S365 + 24U;
            float _S369 = VELVET_ALBEDO_0[_S365] + (VELVET_ALBEDO_0[_S368] - VELVET_ALBEDO_0[_S365]) * _S366;
            uint _S370 = _S365 + 1U;
            float _S371 = VELVET_ALBEDO_0[_S370] + (VELVET_ALBEDO_0[_S368 + 1U] - VELVET_ALBEDO_0[_S370]) * _S366;
            SheenProfile _S372 = SheenProfile_x24init_0(true, _S369 + (_S371 - _S369) * _S367);
            profile_0 = _S372;
        }
        else
        {
            uint _S373 = _S365 + 24U;
            float _S374 = SHEEN_ALBEDO_0[_S365] + (SHEEN_ALBEDO_0[_S373] - SHEEN_ALBEDO_0[_S365]) * _S366;
            uint _S375 = _S365 + 1U;
            float _S376 = SHEEN_ALBEDO_0[_S375] + (SHEEN_ALBEDO_0[_S373 + 1U] - SHEEN_ALBEDO_0[_S375]) * _S366;
            SheenProfile _S377 = SheenProfile_x24init_0(true, (F32_exp((_S374 + (_S376 - _S374) * _S367))));
            profile_0 = _S377;
        }
    }
    else
    {
        profile_0 = _S354;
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
    CoatFrame _S378;
    (&_S378)->normal = normal_3;
    (&_S378)->alpha = alpha_0;
    (&_S378)->ior = ior_0;
    return _S378;
}

__device__ __forceinline__ CoatFrame coatFrame(BSDFMaterial material_4, float3  n_2)
{
    CoatFrame _S379 = CoatFrame_x24init_0(make_float3 (0.0f), 0.0f, 0.0f);
    bool _S380 = (material_4.coat) > 0.0f;
    CoatFrame frame_0;
    if(_S380)
    {
        float3  _S381 = material_4.coat_normal;
        bool _S382 = (dot_0(_S381, _S381)) > 0.0f;
        float3  n_c_0;
        if(_S382)
        {
            float3  _S383 = material_4.coat_normal;
            float3  _S384 = ((((_S383)) * make_float3(rnorm3df(((_S383)).x, ((_S383)).y, ((_S383)).z))));
            n_c_0 = _S384;
        }
        else
        {
            n_c_0 = n_2;
        }
        float _S385 = sign_0(dot_0(n_c_0, n_2));
        float _S386 = material_4.coat_roughness;
        CoatFrame _S387 = CoatFrame_x24init_0(n_c_0 * make_float3 (_S385), _S386 * _S386, (F32_max((material_4.coat_ior), (1.00999999046325684f))));
        frame_0 = _S387;
    }
    else
    {
        frame_0 = _S379;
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
    float3  _S388 = make_float3 (0.0f);
    bool _S389 = (coat_frame_0.ior) > 0.0f;
    float3  series_0;
    if(_S389)
    {
        float _S390 = coat_frame_0.ior * coat_frame_0.ior;
        float _S391 = _S390 * _S390;
        float _S392 = coat_frame_0.ior - 1.0f;
        float _S393 = coat_frame_0.ior + 1.0f;
        float _S394 = _S390 - 1.0f;
        float _S395 = _S390 + 1.0f;
        float _S396 = _S391 - 1.0f;
        float _S397 = _S395 * _S396;
        float _S398 = 0.5f + _S392 * (3.0f * coat_frame_0.ior + 1.0f) / (6.0f * _S393 * _S393) + _S390 * _S394 * _S394 / (_S395 * _S395 * _S395) * (F32_log((_S392 / _S393))) - 2.0f * _S390 * coat_frame_0.ior * (_S390 + 2.0f * coat_frame_0.ior - 1.0f) / _S397 + 8.0f * _S391 * (_S391 + 1.0f) / (_S397 * _S396) * (F32_log((coat_frame_0.ior)));
        float _S399 = 1.0f - (1.0f - _S398) / _S390;
        float3  _S400 = make_float3 (1.0f) - material_5.albedo;
        float3  _S401 = clamp_1(material_5.albedo + _S400 / make_float3 (21.0f) - (make_float3 (1.0f) - material_5.specular_tint) * (material_5.albedo + _S400 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S388, make_float3 (1.0f));
        float3  _S402 = mix_0(material_5.albedo, _S401, material_5.metallic);
        float3  _S403 = material_5.coat_tint;
        float3  _S404 = _S403 * _S403 * make_float3 (1.0f - _S399) / (make_float3 (1.0f) - _S402 * make_float3 (_S399));
        series_0 = _S404;
    }
    else
    {
        series_0 = _S388;
    }
    return series_0;
}

__device__ __forceinline__ float3  reflectedHalf(float3  in_dir_0, float3  out_dir_0)
{
    float3  _S405 = negate_0(in_dir_0);
    float3  _S406 = _S405 + out_dir_0;
    float3  _S407 = ((((_S406)) * make_float3(rnorm3df(((_S406)).x, ((_S406)).y, ((_S406)).z))));
    return _S407;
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
    float _S408 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S409 = eta_i_0 / eta_o_0 * _S408;
    bool _S410 = _S409 < 1.0f;
    float kr_0;
    if(_S410)
    {
        float _S411 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S409 * _S409))))));
        bool _S412 = eta_i_0 == eta_o_0;
        float _S413 = _slang_select(_S412, cos_theta_0,_S411);
        float _S414 = eta_o_0 * cos_theta_0;
        float _S415 = eta_i_0 * _S413;
        float _S416 = (_S414 - _S415) / (_S414 + _S415);
        float _S417 = eta_i_0 * cos_theta_0;
        float _S418 = eta_o_0 * _S413;
        float _S419 = (_S417 - _S418) / (_S417 + _S418);
        float _S420 = (_S416 * _S416 + _S419 * _S419) / 2.0f;
        kr_0 = _S420;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

static __device__ float3  refract_0(float3  i_7, float3  n_3, float eta_0)
{
    float _S421 = dot_0(n_3, i_7);
    float _S422 = 1.0f - eta_0 * eta_0 * (1.0f - _S421 * _S421);
    if(_S422 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_7 - make_float3 (eta_0 * _S421 + (F32_sqrt((_S422)))) * n_3;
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
    float _S423 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S423 / (_S423 + length_0(make_float3 (alphas_1.x * w_1.x, alphas_1.y * w_1.y, _S423)));
}

__device__ float smithG1(float alpha_1, float n_dot_x_0)
{
    bool _S424 = !(alpha_1 > 0.0f);
    if(_S424)
    {
        return 1.0f;
    }
    float _S425 = alpha_1 * alpha_1;
    return 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S425 + (1.0f - _S425) * n_dot_x_0 * n_dot_x_0))));
}

__device__ float maskingG1(float3  l_0, float3  n_i_2, float side_0, float alpha_2, AnisotropicFrame frame_1)
{
    bool _S426 = (frame_1.alphas.x) > 0.0f;
    if(_S426)
    {
        float3  _S427 = anisotropicLocal(l_0, frame_1.tangent, n_i_2 * make_float3 (side_0));
        float _S428 = anisotropicG1(_S427, frame_1.alphas);
        return _S428;
    }
    float _S429 = smithG1(alpha_2, (F32_max((side_0 * dot_0(n_i_2, l_0)), (0.0f))));
    return _S429;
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
    HalfTerms_0 _S430;
    (&_S430)->v_dot_h_0 = v_dot_h_1;
    (&_S430)->refracted_1 = refracted_2;
    (&_S430)->F_dielectric_0 = F_dielectric_1;
    (&_S430)->G1_l_0 = G1_l_1;
    return _S430;
}

struct CoatLayer_0
{
    float3  coat_0;
    float3  up_0;
    float3  through_0;
};

static __device__ CoatLayer_0 CoatLayer_x24init_0(float3  coat_1, float3  up_1, float3  through_1)
{
    CoatLayer_0 _S431;
    (&_S431)->coat_0 = coat_1;
    (&_S431)->up_0 = up_1;
    (&_S431)->through_0 = through_1;
    return _S431;
}

__device__ __forceinline__ float coatFresnel(float3  in_dir_1, float3  v_2, float3  coat_h_0, CoatFrame coat_frame_1, float eta_i_1, bool behind_0)
{
    float _S432 = dot_0(coat_frame_1.normal, reflect_0(in_dir_1, coat_h_0));
    float _S433 = (F32_abs((dot_0(v_2, coat_h_0))));
    float _S434 = eta_i_1 / coat_frame_1.ior * (F32_sqrt(((F32_max((1.0f - _S433 * _S433), (0.0f))))));
    float _S435 = (F32_sqrt(((F32_max((1.0f - _S434 * _S434), (0.0f))))));
    float _S436 = _slang_select(behind_0, _S435,_S433);
    float _S437 = _slang_select(behind_0, coat_frame_1.ior,1.0f);
    float _S438 = _slang_select(behind_0, 1.0f,coat_frame_1.ior);
    float _S439 = fresnel(_S436, _S437, _S438);
    float _S440 = smithG1(coat_frame_1.alpha, _S432);
    float _S441 = _S439 * _S440;
    bool _S442 = _S432 > 0.0f;
    float _S443 = _slang_select(_S442, _S441,0.0f);
    return _S443;
}

static __device__ Weights Weights_x24init_0(float v_dot_h_2, float3  refracted_3, float3  F_0, float reflect_weight_0, float3  diffuse_weight_0, float3  refract_weight_0, float p_diffuse_0, float p_reflect_0, float p_refract_0, float p_sheen_velvet_0, float p_toon_0, float3  sheen_0, float3  toon_0, float3  coat_2, float p_coat_0, float translucent_share_0)
{
    Weights _S444;
    (&_S444)->v_dot_h = v_dot_h_2;
    (&_S444)->refracted = refracted_3;
    (&_S444)->F = F_0;
    (&_S444)->reflect_weight = reflect_weight_0;
    (&_S444)->diffuse_weight = diffuse_weight_0;
    (&_S444)->refract_weight = refract_weight_0;
    (&_S444)->p_diffuse = p_diffuse_0;
    (&_S444)->p_reflect = p_reflect_0;
    (&_S444)->p_refract = p_refract_0;
    (&_S444)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S444)->p_toon = p_toon_0;
    (&_S444)->sheen = sheen_0;
    (&_S444)->toon = toon_0;
    (&_S444)->coat = coat_2;
    (&_S444)->p_coat = p_coat_0;
    (&_S444)->translucent_share = translucent_share_0;
    return _S444;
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
    float _S445 = rgb_to_greyscale(material_6.translucent);
    float _S446 = rgb_to_greyscale(material_6.albedo);
    float _S447 = _S445 / (_S446 + _S445);
    bool _S448 = _S445 > 0.0f;
    float _S449 = _slang_select(_S448, _S447,0.0f);
    return _S449;
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_2, float3  v_3, float3  n_i_3, float3  h_0, float3  coat_h_1, float3  ggx_n_0, float3  coat_n_0, AnisotropicFrame frame_2, SheenProfile sheen_profile_0, CoatFrame coat_frame_2, float3  coat_series_0, BSDFMaterial material_7, float eta_i_2, float eta_o_1)
{
    float _S450 = (F32_min(((F32_sqrt((material_7.specular_level))) * (F32_abs((eta_i_2 - eta_o_1))) / (eta_i_2 + eta_o_1)), (0.9999847412109375f)));
    float _S451 = _S450 * _S450;
    float _S452 = (1.0f + _S450) / (1.0f - _S450);
    float3  _S453 = make_float3 (1.0f);
    float3  _S454 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  scale_1;
    if(sheen_profile_0.on)
    {
        float _S455 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S456 = make_float3 (1.0f) - material_7.sheen * make_float3 (_S455);
        float _S457 = rgb_to_greyscale(material_7.sheen);
        float _S458 = _S457 * _S455;
        float3  _S459 = material_7.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S458;
        sheen_1 = _S459;
        scale_1 = _S456;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S454;
        scale_1 = _S453;
    }
    float _S460 = (F32_abs((material_7.toon.x)));
    bool _S461 = _S460 > 0.0f;
    float toon_component_0;
    float3  toon_1;
    if(_S461)
    {
        float _S462 = (F32_min((_S460), (1.0f)));
        float3  scale_2 = scale_1 * make_float3 (1.0f - _S462);
        float _S463 = rgb_to_greyscale(material_7.albedo);
        float _S464 = _S462 * _S463;
        float3  _S465 = make_float3 (_S462) * material_7.albedo;
        toon_component_0 = _S464;
        toon_1 = _S465;
        scale_1 = scale_2;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S454;
    }
    bool _S466 = (material_7.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S466)
    {
        float _S467 = frame_2.alphas.x;
        float _S468 = (F32_sqrt(((F32_min((_S467), (frame_2.alphas.y))))));
        bool _S469 = _S467 > 0.0f;
        float _S470 = _slang_select(_S469, _S468,material_7.roughness);
        float _S471 = _S470 * _S470;
        float _S472 = (F32_pow((_S471), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S471) / (1.0f + 1.28094995021820068f * _S471);
        bool _S473 = _S471 > 0.0f;
        float _S474 = _slang_select(_S473, _S472,0.0f);
        float _S475 = clamp_0(dot_0(n_i_3, v_3), 0.0f, 1.0f);
        float _S476 = _S471 * _S470;
        float _S477 = (F32_min((1.00064504146575928f - _S470 * (0.00375499995425344f + _S475 * (-0.04133399948477745f + _S475 * (-0.90938502550125122f + _S475 * 0.35275399684906006f))) - _S471 * (0.27602800726890564f + _S475 * (1.27023398876190186f + _S475 * 0.04740000143647194f)) - _S476 * (0.31452900171279907f - _S475 * 0.34830701351165771f) + _S476 * _S470 * 0.27229699492454529f), (1.0f)));
        float3  _S478 = make_float3 (1.0f) - material_7.albedo;
        float3  _S479 = clamp_1(material_7.albedo + _S478 / make_float3 (21.0f) - (make_float3 (1.0f) - material_7.specular_tint) * (material_7.albedo + _S478 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S454, _S453);
        float3  _S480 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - _S479 * make_float3 (_S474)), make_float3 (1.0f / (F32_max((_S477), (0.0000152587890625f)))));
        rebounce_0 = _S480;
    }
    else
    {
        rebounce_0 = _S453;
    }
    float _S481 = dot_0(h_0, v_3);
    float _S482 = (F32_abs((_S481)));
    bool _S483 = eta_i_2 > eta_o_1;
    float _S484 = _slang_select(_S483, _S452,1.0f);
    float _S485 = _slang_select(_S483, 1.0f,_S452);
    float _S486 = fresnel(_S482, _S484, _S485);
    float _S487 = eta_i_2 * eta_i_2;
    float _S488 = eta_o_1 * eta_o_1;
    bool _S489 = (_S487 * (1.0f - _S481 * _S481)) >= _S488;
    float3  _S490 = material_7.specular_tint * make_float3 (_S451);
    float3  _S491 = make_float3 (1.0f) - _S490;
    float _S492 = 1.0f - _S451;
    float3  _S493 = _S490 + _S491 * make_float3 (_S486 - _S451) / make_float3 (_S492);
    float3  _S494 = _slang_select(_S489, _S453,_S493);
    bool _S495 = (material_7.transmission) > 0.0f;
    bool _S496;
    if(_S495)
    {
        _S496 = !_S489;
    }
    else
    {
        _S496 = false;
    }
    float3  refracted_4;
    if(_S496)
    {
        float _S497 = eta_i_2 / eta_o_1;
        float3  _S498 = refract_0(in_dir_2, h_0, _S497);
        float3  _S499 = ((((_S498)) * make_float3(rnorm3df(((_S498)).x, ((_S498)).y, ((_S498)).z))));
        refracted_4 = _S499;
    }
    else
    {
        refracted_4 = _S454;
    }
    float _S500 = 1.0f - material_7.metallic;
    float _S501 = (1.0f - material_7.transmission) * _S500;
    bool _S502 = _S501 > 0.0f;
    float G1_l_2;
    if(_S502)
    {
        float _S503 = material_7.roughness;
        float _S504 = maskingG1(reflect_0(in_dir_2, h_0), n_i_3, 1.0f, _S503 * _S503, frame_2);
        G1_l_2 = _S504;
    }
    else
    {
        G1_l_2 = 0.0f;
    }
    HalfTerms_0 _S505 = HalfTerms_x24init_0(_S481, refracted_4, _S494, G1_l_2);
    CoatLayer_0 _S506 = CoatLayer_x24init_0(_S454, _S453, _S453);
    bool _S507 = (dot_0(coat_h_1, coat_h_1)) > 0.0f;
    CoatLayer_0 layer_0;
    if(_S507)
    {
        float _S508 = coatFresnel(in_dir_2, v_3, coat_h_1, coat_frame_2, eta_i_2, _S483);
        float _S509 = material_7.coat * _S508;
        float3  _S510 = material_7.coat_tint;
        float3  _S511 = _S510 * _S510;
        float3  _S512 = _slang_select(_S483, _S511,_S453);
        float3  _S513 = make_float3 (_S509) * _S512;
        float _S514 = 1.0f - _S508;
        bool _S515 = !_S483;
        float3  _S516 = _slang_select(_S515, coat_series_0,_S453);
        float3  _S517 = mix_0(_S453, make_float3 (_S514) * _S516, material_7.coat);
        float3  _S518 = mix_0(_S453, make_float3 (_S514) * material_7.coat_tint, material_7.coat);
        CoatLayer_0 _S519 = CoatLayer_x24init_0(_S513, _S517, _S518);
        layer_0 = _S519;
    }
    else
    {
        layer_0 = _S506;
    }
    float3  _S520 = scale_1 * layer_0.coat_0;
    float _S521 = rgb_to_greyscale(_S520);
    float _S522 = (F32_min(((F32_abs((_S505.v_dot_h_0)))), (1.0f)));
    float _S523 = 1.0f - _S522;
    float _S524 = _S523 * _S523;
    float3  _S525 = make_float3 (1.0f) - material_7.albedo;
    float3  _S526 = material_7.albedo + _S525 * make_float3 (0.46266436576843262f);
    float3  _S527 = (make_float3 (1.0f) - material_7.specular_tint) * _S526;
    float3  _S528 = clamp_1(material_7.albedo + _S525 * make_float3 (_S524) * make_float3 (_S524) * make_float3 (_S523) - _S527 * make_float3 (_S522) * make_float3 (_S524) * make_float3 (_S524) * make_float3 (_S524) * make_float3 (17.65138435363769531f), _S454, _S453);
    float3  _S529 = _S528 * rebounce_0;
    float3  _S530 = mix_0(_S505.F_dielectric_0, _S529, material_7.metallic);
    CoatLayer_0 _S531 = layer_0;
    float3  F_1 = _S530 * scale_1 * layer_0.up_0;
    float _S532 = rgb_to_greyscale(F_1);
    float3  _S533 = make_float3 (_S501) * (make_float3 (1.0f) - _S505.F_dielectric_0 * make_float3 (_S505.G1_l_0)) * scale_1;
    float3  _S534 = _S533 * _S531.up_0;
    float _S535 = material_7.transmission * _S500;
    float3  _S536 = make_float3 (_S535) * (make_float3 (1.0f) - _S505.F_dielectric_0) * scale_1;
    CoatLayer_0 _S537 = layer_0;
    float3  _S538 = _S536 * layer_0.through_0;
    float _S539 = (F32_max((_S532), (0.0f)));
    float _S540 = rgb_to_greyscale(_S534);
    float _S541 = (F32_max((_S540), (0.0f)));
    float _S542 = rgb_to_greyscale(_S538);
    float _S543 = length_0(_S505.refracted_1);
    float _S544 = sign_0(_S543);
    float _S545 = (F32_max((_S542 * _S544), (0.0f)));
    float _S546 = _S539 + _S541 + _S545 + toon_component_0 + _S521;
    float _S547 = (F32_min((sheen_component_0), (1.0f)));
    bool _S548 = sheen_component_0 > 0.0f;
    if(_S548)
    {
        _S496 = !(_S546 > 0.0f);
    }
    else
    {
        _S496 = false;
    }
    float _S549 = _slang_select(_S496, 1.0f,_S547);
    float _S550 = (1.0f - _S549) / (F32_max((_S546), (0.0000152587890625f)));
    float _S551 = _S541 * _S550;
    float _S552 = _S539 * _S550;
    float _S553 = _S545 * _S550;
    Weights _S554 = Weights_x24init_0(_S505.v_dot_h_0, _S505.refracted_1, F_1, 1.0f, _S534, _S538, _S551, _S552, _S553, _S549, toon_component_0 * _S550, sheen_1, toon_1, _S520, _S521 * _S550, 0.0f);
    bool _S555 = any_1(ggx_n_0 != h_0);
    Weights leaving_0;
    if(_S555)
    {
        float _S556 = dot_0(ggx_n_0, v_3);
        float _S557 = (F32_abs((_S556)));
        float _S558 = _slang_select(_S483, _S452,1.0f);
        float _S559 = _slang_select(_S483, 1.0f,_S452);
        float _S560 = fresnel(_S557, _S558, _S559);
        bool _S561 = (_S487 * (1.0f - _S556 * _S556)) >= _S488;
        float3  _S562 = _S490 + _S491 * make_float3 (_S560 - _S451) / make_float3 (_S492);
        float3  _S563 = _slang_select(_S561, _S453,_S562);
        if(_S495)
        {
            _S496 = !_S561;
        }
        else
        {
            _S496 = false;
        }
        if(_S496)
        {
            float _S564 = eta_i_2 / eta_o_1;
            float3  _S565 = refract_0(in_dir_2, ggx_n_0, _S564);
            float3  _S566 = ((((_S565)) * make_float3(rnorm3df(((_S565)).x, ((_S565)).y, ((_S565)).z))));
            refracted_4 = _S566;
        }
        else
        {
            refracted_4 = _S454;
        }
        if(_S502)
        {
            float _S567 = material_7.roughness;
            float _S568 = maskingG1(reflect_0(in_dir_2, ggx_n_0), n_i_3, 1.0f, _S567 * _S567, frame_2);
            G1_l_2 = _S568;
        }
        else
        {
            G1_l_2 = 0.0f;
        }
        HalfTerms_0 _S569 = HalfTerms_x24init_0(_S556, refracted_4, _S563, G1_l_2);
        float _S570 = rgb_to_greyscale(_S520);
        float _S571 = (F32_min(((F32_abs((_S569.v_dot_h_0)))), (1.0f)));
        float _S572 = 1.0f - _S571;
        float _S573 = _S572 * _S572;
        float3  _S574 = clamp_1(material_7.albedo + _S525 * make_float3 (_S573) * make_float3 (_S573) * make_float3 (_S572) - _S527 * make_float3 (_S571) * make_float3 (_S573) * make_float3 (_S573) * make_float3 (_S573) * make_float3 (17.65138435363769531f), _S454, _S453);
        float3  _S575 = mix_0(_S569.F_dielectric_0, _S574 * rebounce_0, material_7.metallic);
        float3  F_2 = _S575 * scale_1 * _S531.up_0;
        float _S576 = rgb_to_greyscale(F_2);
        float3  _S577 = make_float3 (_S501) * (make_float3 (1.0f) - _S569.F_dielectric_0 * make_float3 (_S569.G1_l_0)) * scale_1 * _S531.up_0;
        float3  _S578 = make_float3 (_S535) * (make_float3 (1.0f) - _S569.F_dielectric_0) * scale_1 * _S537.through_0;
        float _S579 = (F32_max((_S576), (0.0f)));
        float _S580 = rgb_to_greyscale(_S577);
        float _S581 = (F32_max((_S580), (0.0f)));
        float _S582 = rgb_to_greyscale(_S578);
        float _S583 = sign_0(length_0(_S569.refracted_1));
        float _S584 = (F32_max((_S582 * _S583), (0.0f)));
        float _S585 = _S579 + _S581 + _S584 + toon_component_0 + _S570;
        if(_S548)
        {
            _S496 = !(_S585 > 0.0f);
        }
        else
        {
            _S496 = false;
        }
        float _S586 = _slang_select(_S496, 1.0f,_S547);
        float _S587 = (1.0f - _S586) / (F32_max((_S585), (0.0000152587890625f)));
        float _S588 = _S581 * _S587;
        float _S589 = _S579 * _S587;
        float _S590 = _S584 * _S587;
        Weights _S591 = Weights_x24init_0(_S569.v_dot_h_0, _S569.refracted_1, F_2, 1.0f, _S577, _S578, _S588, _S589, _S590, _S586, toon_component_0 * _S587, sheen_1, toon_1, _S520, _S570 * _S587, 0.0f);
        leaving_0 = _S591;
    }
    else
    {
        leaving_0 = _S554;
    }
    bool _S592 = any_1(coat_n_0 != coat_h_1);
    if(_S592)
    {
        _S496 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
    }
    else
    {
        _S496 = false;
    }
    Weights coated_0;
    if(_S496)
    {
        bool _S593 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
        if(_S593)
        {
            float _S594 = coatFresnel(in_dir_2, v_3, coat_n_0, coat_frame_2, eta_i_2, _S483);
            float _S595 = material_7.coat * _S594;
            float3  _S596 = material_7.coat_tint;
            float3  _S597 = _S596 * _S596;
            float3  _S598 = _slang_select(_S483, _S597,_S453);
            float3  _S599 = make_float3 (_S595) * _S598;
            float _S600 = 1.0f - _S594;
            bool _S601 = !_S483;
            float3  _S602 = _slang_select(_S601, coat_series_0,_S453);
            float3  _S603 = mix_0(_S453, make_float3 (_S600) * _S602, material_7.coat);
            float3  _S604 = mix_0(_S453, make_float3 (_S600) * material_7.coat_tint, material_7.coat);
            CoatLayer_0 _S605 = CoatLayer_x24init_0(_S599, _S603, _S604);
            layer_0 = _S605;
        }
        else
        {
            layer_0 = _S506;
        }
        float3  _S606 = scale_1 * layer_0.coat_0;
        float _S607 = rgb_to_greyscale(_S606);
        float3  _S608 = mix_0(_S505.F_dielectric_0, _S529, material_7.metallic);
        CoatLayer_0 _S609 = layer_0;
        float3  F_3 = _S608 * scale_1 * layer_0.up_0;
        float _S610 = rgb_to_greyscale(F_3);
        float3  _S611 = _S533 * _S609.up_0;
        float3  _S612 = _S536 * layer_0.through_0;
        float _S613 = (F32_max((_S610), (0.0f)));
        float _S614 = rgb_to_greyscale(_S611);
        float _S615 = (F32_max((_S614), (0.0f)));
        float _S616 = rgb_to_greyscale(_S612);
        float _S617 = sign_0(_S543);
        float _S618 = (F32_max((_S616 * _S617), (0.0f)));
        float _S619 = _S613 + _S615 + _S618 + toon_component_0 + _S607;
        if(_S548)
        {
            _S496 = !(_S619 > 0.0f);
        }
        else
        {
            _S496 = false;
        }
        float _S620 = _slang_select(_S496, 1.0f,_S547);
        float _S621 = (1.0f - _S620) / (F32_max((_S619), (0.0000152587890625f)));
        float _S622 = _S615 * _S621;
        float _S623 = _S613 * _S621;
        float _S624 = _S618 * _S621;
        Weights _S625 = Weights_x24init_0(_S505.v_dot_h_0, _S505.refracted_1, F_3, 1.0f, _S611, _S612, _S622, _S623, _S624, _S620, toon_component_0 * _S621, sheen_1, toon_1, _S606, _S607 * _S621, 0.0f);
        coated_0 = _S625;
    }
    else
    {
        coated_0 = _S554;
    }
    float _S626 = translucentShare(material_7);
    return Weights_x24init_0(leaving_0.v_dot_h, leaving_0.refracted, leaving_0.F, leaving_0.reflect_weight, _S554.diffuse_weight, leaving_0.refract_weight, _S554.p_diffuse, leaving_0.p_reflect, leaving_0.p_refract, _S554.p_sheen_velvet, _S554.p_toon, sheen_1, toon_1, coated_0.coat, coated_0.p_coat, _S626);
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_8, Weights w_2)
{
    float _S627 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S628 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S629 = 1.0f - w_2.translucent_share;
    bool _S630 = n_i_dot_l_0 < 0.0f;
    float _S631 = _slang_select(_S630, w_2.translucent_share,_S629);
    float _S632 = _S628 * _S631;
    bool _S633 = (w_2.translucent_share) > 0.0f;
    float _S634 = _slang_select(_S633, _S632,_S627);
    bool _S635 = n_i_dot_v_0 > 0.0f;
    float _S636 = _slang_select(_S635, _S634,0.0f);
    return _S636;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_1, float3  n_i_4, BSDFMaterial material_9, Weights w_3)
{
    bool _S637 = (dot_0(n_i_4, l_1)) < 0.0f;
    float3  _S638 = _slang_select(_S637, material_9.translucent,material_9.albedo);
    float _S639 = 1.0f - w_3.translucent_share;
    float _S640 = _slang_select(_S637, w_3.translucent_share,_S639);
    float3  _S641 = _S638 / make_float3 (_S640);
    bool _S642 = (w_3.translucent_share) > 0.0f;
    float3  _S643 = _slang_select(_S642, _S641,material_9.albedo);
    return w_3.diffuse_weight * _S643 / make_float3 (w_3.p_diffuse);
}

__device__ float anisotropicD(float3  h_1, float2  alphas_2)
{
    float _S644 = alphas_2.x;
    float _S645 = h_1.x / _S644;
    float _S646 = alphas_2.y;
    float _S647 = h_1.y / _S646;
    float _S648 = h_1.z;
    float _S649 = _S645 * _S645 + _S647 * _S647 + _S648 * _S648;
    return 1.0f / (F32_max((3.14159274101257324f * _S644 * _S646 * _S649 * _S649), (1.17549435082228751e-38f)));
}

__device__ float trowbridgeReitz(float alpha_3, float n_dot_h_0)
{
    float _S650 = alpha_3 * alpha_3;
    float _S651 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S650 * n_dot_h_0 * n_dot_h_0;
    return _S650 / (F32_max((3.14159274101257324f * _S651 * _S651), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_4, float3  h_2, float3  n_i_5, float n_i_dot_v_1, float alpha_4, AnisotropicFrame frame_3, float v_dot_h_3)
{
    float _S652 = dot_0(n_i_5, h_2);
    bool _S653 = (frame_3.alphas.x) > 0.0f;
    bool _S654;
    if(_S653)
    {
        float3  _S655 = anisotropicLocal(v_4, frame_3.tangent, n_i_5);
        float _S656 = anisotropicG1(_S655, frame_3.alphas);
        float3  _S657 = anisotropicLocal(h_2, frame_3.tangent, n_i_5);
        float _S658 = anisotropicD(_S657, frame_3.alphas);
        float _S659 = _S656 * _S658;
        float _S660 = _S659 * v_dot_h_3 / n_i_dot_v_1;
        bool _S661 = v_dot_h_3 > 0.0f;
        if(_S661)
        {
            _S654 = _S652 > 0.0f;
        }
        else
        {
            _S654 = false;
        }
        if(_S654)
        {
            _S654 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S654 = false;
        }
        float _S662 = _slang_select(_S654, _S660,0.0f);
        return _S662;
    }
    float _S663 = smithG1(alpha_4, n_i_dot_v_1);
    float _S664 = _S663 * v_dot_h_3;
    float _S665 = trowbridgeReitz(alpha_4, _S652);
    float _S666 = _S664 * _S665 / n_i_dot_v_1;
    bool _S667 = alpha_4 > 0.0f;
    if(_S667)
    {
        _S654 = v_dot_h_3 > 0.0f;
    }
    else
    {
        _S654 = false;
    }
    if(_S654)
    {
        _S654 = _S652 > 0.0f;
    }
    else
    {
        _S654 = false;
    }
    if(_S654)
    {
        _S654 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S654 = false;
    }
    float _S668 = _slang_select(_S654, _S666,0.0f);
    return _S668;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_0, Weights w_4, float eta_i_3, float eta_o_2)
{
    float _S669 = eta_i_3 * w_4.v_dot_h + eta_o_2 * l_dot_h_0;
    float _S670 = w_4.p_refract * pdf_h_0 * eta_o_2 * eta_o_2 * (F32_abs((l_dot_h_0))) / (_S669 * _S669);
    bool _S671 = eta_i_3 != eta_o_2;
    bool _S672;
    if(_S671)
    {
        _S672 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S672 = false;
    }
    float _S673 = _slang_select(_S672, _S670,0.0f);
    return _S673;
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
    bool _S674 = (material_10.ior) == 1.0f;
    float _S675 = _slang_select(_S674, 1.0f,G1_l_3);
    return w_5.refract_weight * make_float3 (_S675) * sqrt_0(material_10.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_1, Weights w_6)
{
    float _S676 = w_6.p_reflect * pdf_h_1 / (4.0f * w_6.v_dot_h);
    bool _S677 = pdf_h_1 > 0.0f;
    float _S678 = _slang_select(_S677, _S676,0.0f);
    return _S678;
}

__device__ __forceinline__ float3  reflectBSDF(float G1_l_4, Weights w_7)
{
    float3  _S679 = make_float3 (0.0f);
    float3  _S680 = make_float3 (w_7.reflect_weight * G1_l_4) * w_7.F / make_float3 (w_7.p_reflect);
    bool _S681 = (w_7.p_reflect) > 0.0f;
    float3  _S682 = _slang_select(_S681, _S680,_S679);
    return _S682;
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_8)
{
    float _S683 = w_8.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S684 = n_i_dot_l_1 > 0.0f;
    bool _S685;
    if(_S684)
    {
        _S685 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S685 = false;
    }
    float _S686 = _slang_select(_S685, _S683,0.0f);
    return _S686;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_5, float3  h_3, float3  n_i_6, BSDFMaterial material_11, Weights w_9)
{
    float _S687 = dot_0(n_i_6, h_3);
    float _S688 = (F32_max((dot_0(n_i_6, l_2)), (0.0f)));
    float _S689 = (F32_max((dot_0(n_i_6, v_5)), (0.0f)));
    bool _S690 = (material_11.velvet) > 0.0f;
    float f_1;
    if(_S690)
    {
        float _S691 = (F32_max((material_11.sheen_roughness), (0.00999999977648258f)));
        float _S692 = _S691 * _S691;
        float _S693 = (F32_max((1.0f - _S687 * _S687), (0.0000152587890625f)));
        float _S694 = (F32_exp((- _S687 * _S687 / (_S693 * _S692)))) / (3.14159274101257324f * _S692 * _S693 * _S693) * (F32_min((1.0f), (2.0f * _S687 * (F32_min((_S688), (_S689))) / (F32_max(((F32_abs((dot_0(h_3, v_5))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S688 * _S689), (0.0000152587890625f)));
        f_1 = _S694;
    }
    else
    {
        float _S695 = 1.0f / (F32_max((material_11.sheen_roughness), (0.05000000074505806f)));
        float _S696 = (2.0f + _S695) * (F32_pow(((F32_max((1.0f - _S687 * _S687), (0.0f)))), (0.5f * _S695))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S688 + _S689 - _S688 * _S689)), (0.0000152587890625f)));
        f_1 = _S696;
    }
    return w_9.sheen * make_float3 (f_1 * _S688 * 2.0f * 3.14159274101257324f / w_9.p_sheen_velvet);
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
    float _S697 = (F32_max((1.0f - (t_5 - a_3) / (F32_max((s_0), (0.0000152587890625f)))), (0.0f)));
    bool _S698 = t_5 < a_3;
    float _S699 = _slang_select(_S698, 1.0f,_S697);
    return _S699;
}

__device__ __forceinline__ float toonIntegral(float t_6, float a_4, float s_1, bool glossy_0)
{
    float _S700 = (F32_min((t_6), (a_4)));
    float _S701 = (F32_sin((_S700)));
    float _S702 = _S701 * _S701 / 2.0f;
    float _S703 = 1.0f - (F32_cos((_S700)));
    float _S704 = _slang_select(glossy_0, _S703,_S702);
    bool _S705 = t_6 > a_4;
    bool _S706;
    if(_S705)
    {
        _S706 = s_1 > 0.0f;
    }
    else
    {
        _S706 = false;
    }
    float integral_0;
    if(_S706)
    {
        if(glossy_0)
        {
            float _S707 = (F32_cos((a_4)));
            float _S708 = (F32_cos((t_6)));
            integral_0 = (1.0f + a_4 / s_1) * (_S707 - _S708) - ((F32_sin((t_6))) - t_6 * _S708 - ((F32_sin((a_4))) - a_4 * _S707)) / s_1;
        }
        else
        {
            float _S709 = 2.0f * a_4;
            float _S710 = (F32_cos((_S709)));
            float _S711 = 2.0f * t_6;
            float _S712 = (F32_cos((_S711)));
            integral_0 = (1.0f + a_4 / s_1) * (_S710 - _S712) / 4.0f - ((F32_sin((_S711))) / 8.0f - t_6 * _S712 / 4.0f - ((F32_sin((_S709))) / 8.0f - a_4 * _S710 / 4.0f)) / s_1;
        }
        float integral_1 = _S704 + integral_0;
        integral_0 = integral_1;
    }
    else
    {
        integral_0 = _S704;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_5, float s_2, float b_1, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S713;
    (&_S713)->glossy = glossy_1;
    (&_S713)->a = a_5;
    (&_S713)->s = s_2;
    (&_S713)->b = b_1;
    (&_S713)->norm = norm_0;
    (&_S713)->view = view_0;
    (&_S713)->axis = axis_0;
    return _S713;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_6, float3  n_i_7, BSDFMaterial material_12)
{
    float _S714 = material_12.toon.x;
    bool _S715 = _S714 < 0.0f;
    float _S716 = clamp_0(material_12.toon.y / _S714, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S717 = clamp_0(material_12.toon.z / _S714, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S718 = (F32_min((_S716 + _S717), (1.57079637050628662f)));
    float _S719 = dot_0(n_i_7, v_6);
    float _S720 = toonP((F32_acos(((F32_min((_S719), (1.0f)))))), _S716, _S717);
    float3  axis_1;
    if(_S715)
    {
        float3  _S721 = make_float3 (2.0f * _S719) * n_i_7 - v_6;
        float3  _S722 = ((((_S721)) * make_float3(rnorm3df(((_S721)).x, ((_S721)).y, ((_S721)).z))));
        axis_1 = _S722;
    }
    else
    {
        axis_1 = n_i_7;
    }
    float _S723 = toonIntegral(_S718, _S716, _S717, _S715);
    return ToonProfile_x24init_0(_S715, _S716, _S717, _S718, 6.28318548202514648f * _S723, _S720, axis_1);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_8, ToonProfile profile_1, Weights w_10)
{
    float _S724 = dot_0(n_i_8, l_3);
    float _S725 = dot_0(l_3, profile_1.axis);
    float _S726 = _slang_select(profile_1.glossy, _S725,_S724);
    float _S727 = (F32_acos((clamp_0(_S726, -1.0f, 1.0f))));
    float _S728 = toonP(_S727, profile_1.a, profile_1.s);
    float _S729 = w_10.p_toon * _S728;
    float _S730 = _slang_select(profile_1.glossy, 1.0f,_S724);
    float _S731 = _S729 * _S730 / profile_1.norm;
    bool _S732;
    if(profile_1.glossy)
    {
        _S732 = true;
    }
    else
    {
        _S732 = _S724 > 0.0f;
    }
    float _S733 = _slang_select(_S732, _S731,0.0f);
    return _S733;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_9, ToonProfile profile_2, Weights w_11)
{
    float _S734 = (F32_max((dot_0(n_i_9, l_4)), (0.0f)));
    float _S735 = _slang_select(profile_2.glossy, _S734,profile_2.view);
    return w_11.toon * make_float3 (_S735) / make_float3 (w_11.p_toon);
}

__device__ __forceinline__ float coatPDF(float3  v_7, float3  coat_h_2, CoatFrame coat_frame_3, Weights w_12)
{
    bool _S736 = !((coat_frame_3.alpha) > 0.0f);
    if(_S736)
    {
        return 0.0f;
    }
    float _S737 = dot_0(coat_frame_3.normal, v_7);
    float _S738 = smithG1(coat_frame_3.alpha, _S737);
    float _S739 = trowbridgeReitz(coat_frame_3.alpha, dot_0(coat_frame_3.normal, coat_h_2));
    return w_12.p_coat * (_S738 * _S739 / (4.0f * _S737));
}

__device__ __forceinline__ float3  coatBSDF(Weights w_13)
{
    return w_13.coat / make_float3 (w_13.p_coat);
}

__device__ __forceinline__ void BSDF(float3  in_dir_3, float3  out_dir_1, float3  n_6, BSDFMaterial material_13, float eta_i_4, float eta_o_3, bool refracted_5, Facets facets_0, FixedArray<float3 , 6>  * throughputs_0, FixedArray<float, 6>  * pdfs_0)
{
    float3  _S740 = negate_0(in_dir_3);
    float _S741 = dot_0(n_6, _S740);
    float _S742 = sign_0(_S741);
    float3  _S743 = n_6 * make_float3 (_S742);
    float _S744 = dot_0(_S743, out_dir_1);
    float _S745 = material_13.roughness;
    float _S746 = _S745 * _S745;
    AnisotropicFrame _S747 = anisotropicFrame(material_13, _S743);
    SheenProfile _S748 = sheenProfile(_S740, _S743, material_13);
    CoatFrame _S749 = coatFrame(material_13, _S743);
    float3  _S750 = coatSeries(_S749, material_13);
    float _S751 = rgb_to_greyscale(material_13.translucent);
    bool _S752 = _S751 > 0.0f;
    bool _S753 = (dot_0(n_6, out_dir_1) * _S741) < 0.0f;
    bool _S754 = (F32_abs((material_13.toon.x))) > 0.0f;
    float3  _S755 = facets_0.coat_h;
    bool _S756 = (dot_0(_S755, _S755)) > 0.0f;
    bool _S757;
    if(_S752)
    {
        _S757 = _S753;
    }
    else
    {
        _S757 = false;
    }
    bool _S758 = _S757 == refracted_5;
    bool _S759 = !refracted_5;
    if(_S759)
    {
        _S757 = _S754;
    }
    else
    {
        _S757 = false;
    }
    bool _S760;
    if(_S759)
    {
        _S760 = _S756;
    }
    else
    {
        _S760 = false;
    }
    float3  _S761 = make_float3 (0.0f);
    float3  ggx_n_1;
    if(refracted_5)
    {
        float3  _S762 = negate_0(make_float3 (eta_i_4) * _S740 + make_float3 (eta_o_3) * out_dir_1);
        float3  _S763 = ((((_S762)) * make_float3(rnorm3df(((_S762)).x, ((_S762)).y, ((_S762)).z))));
        float _S764 = sign_0(dot_0(_S763, _S743));
        float3  _S765 = _S763 * make_float3 (_S764);
        ggx_n_1 = _S765;
    }
    else
    {
        float3  _S766 = reflectedHalf(in_dir_3, out_dir_1);
        ggx_n_1 = _S766;
    }
    float3  _S767 = _slang_select(_S760, ggx_n_1,_S761);
    Weights _S768 = lobeWeights(in_dir_3, _S740, _S743, facets_0.h, facets_0.coat_h, ggx_n_1, _S767, _S747, _S748, _S749, _S750, material_13, eta_i_4, eta_o_3);
    FixedArray<float3 , 6>  _S769 = { { _S761, _S761, _S761, _S761, _S761, _S761 } };
    (*throughputs_0)[int(0)] = _S761;
    (*throughputs_0)[int(1)] = _S761;
    (*throughputs_0)[int(2)] = _S761;
    (*throughputs_0)[int(3)] = _S761;
    (*throughputs_0)[int(4)] = _S761;
    (*throughputs_0)[int(5)] = _S761;
    FixedArray<float, 6>  _S770 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
    (*pdfs_0)[int(0)] = 0.0f;
    (*pdfs_0)[int(1)] = 0.0f;
    (*pdfs_0)[int(2)] = 0.0f;
    (*pdfs_0)[int(3)] = 0.0f;
    (*pdfs_0)[int(4)] = 0.0f;
    (*pdfs_0)[int(5)] = 0.0f;
    bool _S771;
    if(_S758)
    {
        _S771 = (_S768.p_diffuse) > 0.0f;
    }
    else
    {
        _S771 = false;
    }
    if(_S771)
    {
        float _S772 = diffusePDF(_S744, (F32_abs((_S741))), material_13, _S768);
        (*pdfs_0)[int(0)] = _S772;
        float3  _S773 = diffuseBSDF(out_dir_1, _S743, material_13, _S768);
        (*throughputs_0)[int(0)] = _S773;
    }
    float _S774 = _slang_select(refracted_5, _S768.p_refract,_S768.p_reflect);
    bool _S775 = _S774 > 0.0f;
    if(_S775)
    {
        float _S776 = vndfPDF(_S740, ggx_n_1, _S743, (F32_abs((_S741))), _S746, _S747, _S768.v_dot_h);
        if(refracted_5)
        {
            float _S777 = refractPDF(dot_0(out_dir_1, ggx_n_1), _S776, _S768, eta_i_4, eta_o_3);
            (*pdfs_0)[int(1)] = _S777;
            float _S778 = maskingG1(out_dir_1, _S743, -1.0f, _S746, _S747);
            float3  _S779 = refractBSDF(_S778, material_13, _S768);
            (*throughputs_0)[int(1)] = _S779;
        }
        else
        {
            float _S780 = reflectPDF(_S776, _S768);
            (*pdfs_0)[int(2)] = _S780;
            float _S781 = maskingG1(out_dir_1, _S743, 1.0f, _S746, _S747);
            float3  _S782 = reflectBSDF(_S781, _S768);
            (*throughputs_0)[int(2)] = _S782;
        }
    }
    if(_S759)
    {
        _S771 = (_S768.p_sheen_velvet) > 0.0f;
    }
    else
    {
        _S771 = false;
    }
    if(_S771)
    {
        float _S783 = sheenVelvetPDF(_S744, (F32_abs((_S741))), _S768);
        (*pdfs_0)[int(3)] = _S783;
        float3  _S784 = sheenVelvetBSDF(out_dir_1, _S740, ggx_n_1, _S743, material_13, _S768);
        (*throughputs_0)[int(3)] = _S784;
    }
    if(_S757)
    {
        _S757 = (_S768.p_toon) > 0.0f;
    }
    else
    {
        _S757 = false;
    }
    if(_S757)
    {
        ToonProfile _S785 = toonProfile(_S740, _S743, material_13);
        float _S786 = toonPDF(out_dir_1, _S743, _S785, _S768);
        (*pdfs_0)[int(4)] = _S786;
        float3  _S787 = toonBSDF(out_dir_1, _S743, _S785, _S768);
        (*throughputs_0)[int(4)] = _S787;
    }
    if(_S760)
    {
        _S757 = (_S768.p_coat) > 0.0f;
    }
    else
    {
        _S757 = false;
    }
    if(_S757)
    {
        float _S788 = coatPDF(_S740, _S767, _S749, _S768);
        (*pdfs_0)[int(5)] = _S788;
        float3  _S789 = coatBSDF(_S768);
        (*throughputs_0)[int(5)] = _S789;
    }
    return;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_4, float3  dir_7, FKSurface * surface_1, BSDFMaterial * material_14, float2  eta_1, bool is_inside_2, Facets * facets_1, float pdf_1, FixedArray<float3 , 6>  * terms_0, FixedArray<float, 6>  * pdfs_1)
{
    bool _S790 = wrongSide_0(is_inside_2, false, dir_7, surface_1->geometry_n);
    BSDF(in_dir_4, dir_7, surface_1->smooth_n, *material_14, eta_1.x, eta_1.y, _S790, *facets_1, terms_0, pdfs_1);
    float3  _S791 = make_float3 (0.0f);
    uint i_11 = 0U;
    float3  f_2 = _S791;
    for(;;)
    {
        if(i_11 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S792 = ((*pdfs_1)[i_11]) > 0.0f;
        if(_S792)
        {
            float3  _S793 = (*terms_0)[i_11] * make_float3 ((*pdfs_1)[i_11]) / make_float3 ((*pdfs_1)[i_11] + pdf_1);
            (*terms_0)[i_11] = _S793;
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
    float3  _S794 = make_float3 (0.0f);
    bool shaded_0 = false;
    float3  world_0 = _S794;
    uint i_13 = 0U;
    float3  color_1 = _S794;
    for(;;)
    {
        if(i_13 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S795 = ((*pdfs_2)[i_13]) > 0.0f;
        if(_S795)
        {
            bool _S796 = (fcptWorldReadsPath());
            bool _S797;
            if(_S796)
            {
                _S797 = true;
            }
            else
            {
                _S797 = !shaded_0;
            }
            bool shaded_1;
            float3  world_1;
            if(_S797)
            {
                bool _S798 = i_13 == 5U;
                uint _S799 = _slang_select(_S798, 5U,i_13);
                bool _S800 = i_13 == 4U;
                uint _S801 = _slang_select(_S800, 6U,_S799);
                bool _S802 = i_13 == 3U;
                uint _S803 = _slang_select(_S802, 4U,_S801);
                float3  _S804 = (fcptEnvMapSample((dir_8), (depth_1), (_S803)));
                world_1 = _S804;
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
    uint2  _S805 = (fcptEnvironmentCdfSize());
    uint2  _S806 = make_uint2 (1U, 0U);
    uint2  _S807 = _S805 - _S806;
    float2  _S808 = drawPair(init_random_state_0, 6U);
    float2  _S809 = drawPair(init_random_state_0, 7U);
    uint _S810 = _S807.x;
    uint _S811 = searchCDF_0(make_uint2 (_S810, 0U), make_uint2 (0U, 1U), _S807.y, _S808.x);
    uint _S812 = searchCDF_0(make_uint2 (0U, _S811), _S806, _S810, _S808.y);
    float2  _S813 = make_float2 ((float)_S807.x, (float)_S807.y);
    float2  _S814 = (make_float2 (float(_S812), float(_S811)) + _S809) / _S813 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S815 = _S814.y;
    float _S816 = (F32_sin((_S815)));
    float _S817 = _S814.x;
    float3  _S818 = skyFrame_0(make_float3 (_S816 * (F32_cos((_S817))), (F32_cos((_S815))), _S816 * (F32_sin((_S817)))));
    float _S819 = environmentPdf_0(_S818);
    bool _S820 = !(_S819 > 0.0f);
    if(_S820)
    {
        float3  _S821 = make_float3 (0.0f);
        return SkySample_x24init_0(_S818, _S821, _S821, init_random_state_0);
    }
    BSDFMaterial _S822 = pathMaterial(surface_2->material, wavelength_3);
    BSDFMaterial _S823 = _S822;
    FixedArray<float3 , 6>  terms_2;
    FixedArray<float, 6>  pdfs_3;
    float3  _S824 = skyLobes_0(ray_0->unit_direction, _S818, surface_2, &_S823, eta_2, is_inside_3, facets_2, _S819, &terms_2, &pdfs_3);
    float3  _S825 = make_float3 (0.0f);
    bool _S826 = all_1(_S824 == _S825);
    if(_S826)
    {
        return SkySample_x24init_0(_S818, _S825, _S825, init_random_state_0);
    }
    bool _S827 = (fcptWorldReadsPath());
    float3  seen_0;
    if(_S827)
    {
        uint _S828 = context_2->depth + 1U;
        FixedArray<float3 , 6>  _S829 = terms_2;
        FixedArray<float, 6>  _S830 = pdfs_3;
        float3  _S831 = skyColor_0(_S818, &_S829, &_S830, _S828);
        seen_0 = _S831;
    }
    else
    {
        seen_0 = _S824;
    }
    float3  _S832 = skyRadiance_0(ray_0->origin, surface_2, is_inside_3, _S818, context_2, init_random_state_0);
    return SkySample_x24init_0(_S818, _S832, seen_0 * _S832, init_random_state_0);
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
    SampleBSDF _S833 = (fcptConnectHair((surface_3->hair), ((&surface_3->material)->albedo), ((&surface_3->material)->specular_tint), (in_dir_5), (light_1->dir)));
    float3  _S834 = _S833.throughput * make_float3 (_S833.pdf);
    float _S835 = light_1->density;
    float _S836 = 1.0f + _S833.pdf * _S833.pdf / (light_1->density * light_1->density);
    bool _S837;
    if(competing_0)
    {
        _S837 = _S835 > 0.0f;
    }
    else
    {
        _S837 = false;
    }
    float _S838 = _slang_select(_S837, _S836,1.0f);
    return _S834 / make_float3 (_S838) * light_1->radiance;
}

__device__ __noinline__ Random draw(uint address_2, uint variable_2)
{
    uint _S839 = noiseTexel_0(address_2, variable_2);
    bool _S840 = (variable_2 & 2147483648U) != 0U;
    bool _S841 = _S839 == 4294967295U;
    if(_S841)
    {
        uint _S842 = stream(address_2, variable_2 & 2147483647U);
        Random _S843 = pcg(_S842);
        if(_S840)
        {
            Random _S844 = pcg(_S843.state);
            return Random_x24init_0(address_2, _S844.value);
        }
        return Random_x24init_0(address_2, _S843.value);
    }
    uint _S845 = _slang_select(_S840, 16U,0U);
    float _S846 = noiseValue_0(_S839 >> _S845);
    return Random_x24init_0(address_2, _S846);
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_9, float3  radiance_1, float density_0, uint random_state_3)
{
    TreeSample _S847;
    (&_S847)->dir = dir_9;
    (&_S847)->radiance = radiance_1;
    (&_S847)->density = density_0;
    (&_S847)->random_state = random_state_3;
    return _S847;
}

__device__ uint pickChild(LightNode first_1, LightNode second_1, float3  p_11, float3  normal_4, float * pick_0, float * probability_3)
{
    float _S848 = importance(first_1, p_11, normal_4);
    float _S849 = importance(second_1, p_11, normal_4);
    float2  _S850 = make_float2 (_S848, _S849);
    bool _S851 = _S848 == 0.0f;
    bool _S852;
    if(_S851)
    {
        _S852 = _S849 == 0.0f;
    }
    else
    {
        _S852 = false;
    }
    if(_S852)
    {
        return 2U;
    }
    float _S853 = _S848 + _S849;
    bool _S854 = _S849 > 0.0f;
    if(_S854)
    {
        _S852 = (*pick_0 * _S853) >= _S848;
    }
    else
    {
        _S852 = false;
    }
    uint _S855 = uint(_S852);
    float _S856 = (F32_min(((*pick_0 * _S853 - float(_S855) * _S848) / _slang_vector_get_element(_S850, _S855)), (0.99999994039535522f)));
    *pick_0 = _S856;
    float _S857 = *probability_3 * (_slang_vector_get_element(_S850, _S855) / _S853);
    *probability_3 = _S857;
    return _S855;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_12, float u1_0, float u2_0)
{
    float3  _S858 = center_1 - p_12;
    float _S859 = radius_1 * radius_1 / dot_0(_S858, _S858);
    float _S860 = u1_0 * _S859 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S859), (0.0f)))))));
    float _S861 = 2.0f * u1_0;
    bool _S862 = _S859 >= 1.0f;
    float _S863 = _slang_select(_S862, _S861,_S860);
    float _S864 = (F32_sqrt(((F32_max((_S863 * (2.0f - _S863)), (0.0f))))));
    float _S865 = 6.28318548202514648f * u2_0;
    float3  _S866 = make_float3 (_S864 * (F32_cos((_S865))), 1.0f - _S863, _S864 * (F32_sin((_S865))));
    float3  _S867 = ((((_S858)) * make_float3(rnorm3df(((_S858)).x, ((_S858)).y, ((_S858)).z))));
    float3  _S868 = tangentToWorld(_S866, _S867);
    return _S868;
}

__device__ float3  pointLightRadiance(float3  color_3, float intensity_0, float radius_2)
{
    return color_3 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S869 = center_2 - ray_1->origin;
    float _S870 = dot_0(_S869, ray_1->unit_direction);
    float _S871 = dot_0(_S869, _S869) - _S870 * _S870;
    float _S872 = radius_3 * radius_3;
    bool _S873 = _S871 > _S872;
    if(_S873)
    {
        return 4.294967296e+09f;
    }
    float _S874 = (F32_sqrt((_S872 - _S871)));
    float _S875 = _S870 - _S874;
    float _S876 = _S870 + _S874;
    bool _S877 = _S875 > 0.0000152587890625f;
    bool _S878;
    if(_S877)
    {
        _S878 = _S875 < max_len_0;
    }
    else
    {
        _S878 = false;
    }
    if(_S878)
    {
        return _S875;
    }
    bool _S879 = _S876 > 0.0000152587890625f;
    if(_S879)
    {
        _S878 = _S876 < max_len_0;
    }
    else
    {
        _S878 = false;
    }
    if(_S878)
    {
        return _S876;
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
    float _S880 = sign_0(dot_0(- dir_10, n_7));
    float3  _S881 = emissive_0 * make_float3 ((F32_max((_S880), (0.0f))));
    bool _S882 = ((true));
    float3  _S883 = _slang_select(_S882, emissive_0,_S881);
    return _S883;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_2, float3  geometry_n_1, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S884 = draw(init_random_state_1, 4U);
    float3  _S885 = make_float3 (0.0f);
    TreeSample _S886 = TreeSample_x24init_0(_S885, _S885, 0.0f, init_random_state_1);
    TreeSample sample_0 = _S886;
    float3  _S887 = _slang_select(sided_0, _S885,smooth_n_2);
    float3  _S888 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_2;
    float pick_1 = _S884.value;
    float probability_4 = 1.0f;
    uint n_8 = 0U;
    for(;;)
    {
        uint4  _S889 = (fcptLightNode((n_8)));
        if((_S889.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S890 = (fcptLightSecond((n_8)));
        uint _S891 = n_8 + 1U;
        LightNode _S892 = (fcptLightBounds((_S891)));
        LightNode _S893 = (fcptLightBounds((_S890)));
        uint _S894 = pickChild(_S892, _S893, origin_4, _S887, &pick_1, &probability_4);
        bool _S895 = _S894 > 1U;
        if(_S895)
        {
            return sample_0;
        }
        bool _S896 = _S894 == 1U;
        uint _S897 = _slang_select(_S896, _S890,_S891);
        n_8 = _S897;
    }
    bool _S898 = n_8 == 0U;
    bool _S899;
    if(_S898)
    {
        LightNode _S900 = (fcptLightBounds((0U)));
        float _S901 = importance(_S900, origin_4, _S887);
        _S899 = !(_S901 > 0.0f);
    }
    else
    {
        _S899 = false;
    }
    if(_S899)
    {
        return sample_0;
    }
    uint4  _S902 = (fcptLightNode((n_8)));
    FKHit _S903 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    bool _S904 = (_S902.x) == 2U;
    float3  emitter_point_0;
    float3  lift_n_0;
    float3  shadow_1;
    FKHit emitter_0;
    if(_S904)
    {
        FKLight _S905 = (fcptLight((_S902.y)));
        if(sided_0)
        {
            float _S906 = sign_0(dot_0(geometry_n_1, _S905.position - origin_4));
            float3  lift_n_1 = smooth_n_2 * make_float3 (_S906);
            float3  _S907 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            emitter_point_0 = _S907;
            lift_n_0 = lift_n_1;
        }
        else
        {
            emitter_point_0 = _S888;
            lift_n_0 = smooth_n_2;
        }
        bool _S908 = (_S905.variance) == 0.0f;
        if(_S908)
        {
            float3  _S909 = _S905.position - emitter_point_0;
            float3  _S910 = ((((_S909)) * make_float3(rnorm3df(((_S909)).x, ((_S909)).y, ((_S909)).z))));
            (&sample_0)->dir = _S910;
            float3  _S911 = _S905.color * make_float3 (_S905.intensity) / make_float3 (dot_0(_S909, _S909) * probability_4);
            (&sample_0)->radiance = _S911;
            shadow_1 = _S909;
        }
        else
        {
            float2  _S912 = drawPair(init_random_state_1, 5U);
            float3  _S913 = sampleSphere(_S905.position, _S905.variance, emitter_point_0, _S912.x, _S912.y);
            (&sample_0)->dir = _S913;
            float _S914 = sphereDensity(_S905.position, _S905.variance, emitter_point_0);
            float _S915 = probability_4 * _S914;
            (&sample_0)->density = _S915;
            float3  _S916 = pointLightRadiance(_S905.color, _S905.intensity, _S905.variance);
            float3  _S917 = _S916 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S917;
            FKRay _S918 = Ray_x24init_0(emitter_point_0, (&sample_0)->dir);
            float _S919 = raySphere_0(_S905.position, _S905.variance, &_S918, 4.294967296e+09f);
            float3  _S920 = (&sample_0)->dir * make_float3 (_S919);
            shadow_1 = _S920;
        }
        emitter_0 = _S903;
        emitter_point_0 = _S885;
    }
    else
    {
        uint _S921 = _S902.y;
        uint _S922 = (fcptTriangleOffset((_S921)));
        uint _S923 = _S922 + _S902.z;
        Matrix<float, 3, 3>  _S924 = (fcptWorldTriangle((_S921), (_S923)));
        float2  _S925 = drawPair(init_random_state_1, 5U);
        float _S926 = (F32_sqrt((_S925.x)));
        float _S927 = _S925.y;
        float2  _S928 = make_float2 (_S926 * (1.0f - _S927), _S926 * _S927);
        float3  _S929 = mul_0(make_float3 (1.0f - _S926, _S928.x, _S928.y), _S924);
        if(sided_0)
        {
            float _S930 = sign_0(dot_0(geometry_n_1, _S929 - origin_4));
            float3  lift_n_2 = smooth_n_2 * make_float3 (_S930);
            float3  _S931 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            emitter_point_0 = _S931;
            lift_n_0 = lift_n_2;
        }
        else
        {
            bool _S932 = !((dot_0(smooth_n_2, _S929 - origin_4)) > 0.0f);
            if(_S932)
            {
                return sample_0;
            }
            emitter_point_0 = _S888;
            lift_n_0 = smooth_n_2;
        }
        FKHit emitter_1 = Hit_x24init_0(_S928, _S921, _S923, 0U, 0.0f);
        float3  _S933 = _S929 - emitter_point_0;
        float3  _S934 = ((((_S933)) * make_float3(rnorm3df(((_S933)).x, ((_S933)).y, ((_S933)).z))));
        (&sample_0)->dir = _S934;
        float _S935 = solidAngle(probability_4, cross_0(_S924.rows[int(1)] - _S924.rows[int(0)], _S924.rows[int(2)] - _S924.rows[int(0)]), _S933);
        (&sample_0)->density = _S935;
        bool _S936 = (fcptShadowFirst());
        bool _S937 = !_S936;
        if(_S937)
        {
            FKSurface _S938 = (fcptLightSurfaceAt((emitter_1), (_S929), (init_random_state_1), ((&sample_0)->dir), (context_3->depth), (length_0(_S929 - origin_4))));
            (&sample_0)->random_state = _S938.random_state;
            float3  _S939 = emitted_0(_S938.material.emissive, (&sample_0)->dir, _S938.smooth_n);
            float3  _S940 = _slang_select(_S938.skip, _S885,_S939);
            float3  _S941 = _S940 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S941;
        }
        shadow_1 = _S933;
        emitter_0 = emitter_1;
        emitter_point_0 = _S929;
    }
    FKHit _S942 = emitter_0;
    float3  _S943 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, init_random_state_1, &_S942);
    bool _S944 = (fcptShadowFirst());
    if(_S944)
    {
        _S899 = (emitter_0.instance_index) != 4294967295U;
    }
    else
    {
        _S899 = false;
    }
    if(_S899)
    {
        _S899 = !all_1(_S943 == _S885);
    }
    else
    {
        _S899 = false;
    }
    if(_S899)
    {
        FKSurface _S945 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (init_random_state_1), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S945.random_state;
        float3  _S946 = emitted_0(_S945.material.emissive, (&sample_0)->dir, _S945.smooth_n);
        float3  _S947 = _slang_select(_S945.skip, _S885,_S946);
        float3  _S948 = _S947 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S948;
    }
    float3  _S949 = (&sample_0)->radiance * _S943;
    bool _S950 = all_1(_S943 == _S885);
    float3  _S951 = _slang_select(_S950, _S885,_S949);
    (&sample_0)->radiance = _S951;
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
    float _S952 = 1.0f / (1.0f + b_2 / a_6 * (b_2 / a_6));
    bool _S953 = b_2 > 0.0f;
    float _S954 = _slang_select(_S953, _S952,1.0f);
    return _S954;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_1, float3  light_point_1)
{
    bool _S955 = vertex_0->none;
    if(_S955)
    {
        return 1.0f;
    }
    uint _S956 = (fcptLightSlot((*hit_1)));
    float _S957 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S956, light_point_1);
    float _S958 = powerHeuristic(vertex_0->pdf, _S957);
    return _S958;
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
    bool _S959 = wavelength_4 > 0.0f;
    if(_S959)
    {
        float _S960 = upsample(f_4, wavelength_4);
        return weight_0 * make_float3 (_S960);
    }
    return f_4;
}

static __device__ uint extractBits_0(uint e_1, uint offset_0, uint count_1)
{
    return (e_1 >> offset_0) & ((1U << count_1) - 1U);
}

__device__ float3  safeDivide(float3  a_7, float3  b_3)
{
    float3  _S961 = a_7 / b_3;
    float3  _S962 = make_float3 (0.0f);
    bool3  _S963 = b_3 == _S962;
    float3  _S964 = _slang_select(_S963, _S962,_S961);
    return _S964;
}

static __device__ uint insertBits_0(uint e_2, uint newbits_0, uint offset_1, uint count_2)
{
    uint _S965 = (1U << count_2) - 1U;
    return (e_2 & (~(_S965 << offset_1))) | ((newbits_0 & _S965) << offset_1);
}

__device__ Reservoir withEnd(Reservoir r_2, uint end_type_0, uint end_0, float3  f_5)
{
    Reservoir candidate_0 = r_2;
    uint _S966 = insertBits_0(r_2.path, end_0, 0U, 5U);
    uint _S967 = insertBits_0(_S966, end_type_0, 12U, 3U);
    (&candidate_0)->path = _S967;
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
    float _S968 = rgb_to_greyscale(abs_0(f_6));
    return _S968;
}

__device__ void offer(Selection * sel_2, Reservoir candidate_1, float3  weight_1)
{
    float _S969 = resamplingTarget(weight_1);
    bool _S970 = _S969 > 0.0f;
    bool _S971;
    if(_S970)
    {
        _S971 = _S969 < 3.00000000549775576e+38f;
    }
    else
    {
        _S971 = false;
    }
    bool _S972 = !_S971;
    if(_S972)
    {
        return;
    }
    bool _S973 = sel_2->sums;
    if(_S973)
    {
        float3  _S974 = sel_2->color + weight_1;
        sel_2->color = _S974;
        return;
    }
    float _S975 = sel_2->w_sum + _S969;
    sel_2->w_sum = _S975;
    float3  _S976 = sel_2->color + weight_1;
    sel_2->color = _S976;
    Random _S977 = pcg(sel_2->random_state);
    sel_2->random_state = _S977.state;
    bool _S978 = (_S977.value * sel_2->w_sum) <= _S969;
    if(_S978)
    {
        sel_2->r = candidate_1;
    }
    return;
}

static __device__ Shift escape_0(Reservoir * r_3, bool replay_1, uint stop_0, uint rc_0, uint end_1, uint end_type_1, float scale_3, uint strata_0, Reservoir * chain_0, float3  chain_throughput_0, uint b_4, FKRay * ray_2, float3  throughput_0, float density_1, Vertex * prev_0, NEEVertex * nee_vertex_0, float sky_pdf_0, float3  spectral_weight_0, float wavelength_5, Selection * sel_3)
{
    Shift _S979 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
    bool _S980 = !nee_vertex_0->none;
    float _S981 = _slang_select(_S980, sky_pdf_0,0.0f);
    float3  _S982 = ray_2->unit_direction;
    float _S983 = escapeWeight_0(_S981, ray_2->unit_direction);
    uint _S984 = prev_0->lobe;
    float3  _S985 = environment_0(_S982, b_4, prev_0->lobe);
    float3  _S986 = pathColor(throughput_0 * _S985, spectral_weight_0, wavelength_5);
    if(replay_1)
    {
        bool _S987 = b_4 == stop_0;
        bool _S988;
        if(_S987)
        {
            _S988 = rc_0 == 3U;
        }
        else
        {
            _S988 = false;
        }
        if(_S988)
        {
            return Shift_x24init_0(_S986 * make_float3 (_S983) / make_float3 (r_3->jac), density_1 / r_3->jac);
        }
        bool _S989 = rc_0 == 0U;
        if(_S989)
        {
            _S988 = end_type_1 == 3U;
        }
        else
        {
            _S988 = false;
        }
        if(_S988)
        {
            _S988 = b_4 == end_1;
        }
        else
        {
            _S988 = false;
        }
        if(_S988)
        {
            _S988 = !prev_0->rough;
        }
        else
        {
            _S988 = false;
        }
        if(_S988)
        {
            return Shift_x24init_0(_S986 * make_float3 (_S983), 1.0f);
        }
        return _S979;
    }
    Reservoir candidate_2 = *chain_0;
    uint _S990 = chain_0->path;
    uint _S991 = extractBits_0(chain_0->path, 10U, 2U);
    bool _S992 = _S991 == 1U;
    if(_S992)
    {
        uint _S993 = extractBits_0(_S990, 5U, 5U);
        bool _S994 = _S993 == b_4;
        float _S995 = _slang_select(_S994, 1.0f,_S983);
        float3  _S996 = safeDivide(_S986 * make_float3 (_S995), chain_throughput_0);
        (&candidate_2)->radiance = _S996;
    }
    else
    {
        bool _S997 = prev_0->rough;
        if(_S997)
        {
            uint _S998 = insertBits_0(strata_0, b_4 + 1U, 5U, 5U);
            uint _S999 = insertBits_0(_S998, 3U, 10U, 2U);
            uint _S1000 = insertBits_0(_S999, _S984, 15U, 3U);
            bool _S1001 = prev_0->inside;
            uint _S1002 = _slang_select(_S1001, 1U,0U);
            uint _S1003 = insertBits_0(_S1000, _S1002, 22U, 1U);
            (&candidate_2)->path = _S1003;
            (&candidate_2)->jac = prev_0->pdf;
            (&candidate_2)->dir = _S982;
        }
    }
    float3  _S1004 = _S986 * make_float3 (_S983);
    Reservoir _S1005 = withEnd(candidate_2, 3U, b_4, _S1004);
    offer(sel_3, _S1005, _S1004 * make_float3 (scale_3) / make_float3 (density_1));
    return _S979;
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
    float3  _S1006 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_3)->f = _S1006;
    float _S1007 = r_4.jac * shifted_0.jac;
    (&candidate_3)->jac = _S1007;
    offer(sel_4, candidate_3, make_float3 (mis_0) * shifted_0.f * make_float3 (r_4.w));
    return;
}

__device__ Reservoir finalize(Selection sel_5, float c_1)
{
    Reservoir r_5 = sel_5.r;
    float _S1008 = resamplingTarget((&r_5)->f);
    float _S1009 = sel_5.w_sum / _S1008;
    bool _S1010 = _S1008 > 0.0f;
    float _S1011 = _slang_select(_S1010, _S1009,0.0f);
    (&r_5)->w = _S1011;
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
    uint2  _S1012 = uint2 {global_invocation_id_0.x, global_invocation_id_0.y};
    int2  _S1013 = make_int2 ((int)_S1012.x, (int)_S1012.y);
    float3  _S1014 = make_float3 (0.0f);
    FKHit _S1015 = Hit_x24init_0(make_float2 (0.0f), 0U, 0U, 0U, 0.0f);
    Domain _S1016 = Domain_x24init_0(_S1014, _S1014, &_S1015, 0.0f, 0.0f);
    Domain dom_5 = _S1016;
    bool _S1017 = (fcptCurrentDomain((_S1013), (&dom_5)));
    bool _S1018 = !_S1017;
    if(_S1018)
    {
        Reservoir _S1019 = (Reservoir{});
        fcptStoreReservoirPrevious((_S1013), (_S1019), ((&dom_5)->hit));
        return;
    }
    Reservoir _S1020 = (fcptLoadReservoirTemporal((_S1013)));
    FixedArray<int2 , 3>  partners_0;
    uint t_7 = 0U;
    uint domains_0 = 0U;
    float count_3 = 0.0f;
    float c_sum_0 = _S1020.c;
    for(;;)
    {
        uint _S1021 = (fcptRestirNeighbours());
        if(t_7 < _S1021)
        {
        }
        else
        {
            break;
        }
        int2  _S1022 = partner_0(_S1013, t_7);
        partners_0[t_7] = _S1022;
        Domain neighbor_0 = _S1016;
        bool _S1023 = (fcptCurrentDomain((_S1022), (&neighbor_0)));
        if(_S1023)
        {
            uint domains_1 = domains_0 | (1U << t_7);
            float count_4 = count_3 + 1.0f;
            uint4  _S1024 = (fcptReservoirTemporal((_S1022), (0U)));
            float c_sum_1 = c_sum_0 + (U32_asfloat((_S1024.w)));
            domains_0 = domains_1;
            count_3 = count_4;
            c_sum_0 = c_sum_1;
        }
        uint t_8 = t_7 + 1U;
        t_7 = t_8;
    }
    float _S1025 = _S1020.c / (F32_max((count_3), (1.0f)));
    float _S1026 = resamplingTarget(_S1020.f);
    bool _S1027 = count_3 == 0.0f;
    float _S1028 = _slang_select(_S1027, 1.0f,0.0f);
    Selection _S1029 = (Selection{});
    Selection sel_6 = _S1029;
    uint _S1030 = (fcptFrame());
    uint _S1031 = hash(_S1030);
    uint _S1032 = global_invocation_id_0.x;
    uint2  _S1033 = (fcptRenderSize());
    uint _S1034 = stream(_S1031, _S1032 + _S1033.x * global_invocation_id_0.y);
    uint _S1035 = stream(_S1034, 195U);
    (&sel_6)->random_state = _S1035;
    t_7 = 0U;
    float canonical_mis_0 = _S1028;
    for(;;)
    {
        uint _S1036 = (fcptRestirNeighbours());
        if(t_7 < _S1036)
        {
        }
        else
        {
            break;
        }
        int2  _S1037 = partners_0[t_7];
        bool _S1038 = ((domains_0 >> t_7) & 1U) != 0U;
        if(_S1038)
        {
            Reservoir _S1039 = (fcptLoadReservoirTemporal((_S1037)));
            uint4  _S1040 = (fcptShiftData((_S1037), (t_7)));
            float4  _S1041 = asfloat_0(_S1040);
            uint4  _S1042 = (fcptShiftData((_S1013), (t_7)));
            float4  _S1043 = asfloat_0(_S1042);
            float _S1044 = (_S1039.c + _S1025) / c_sum_0;
            bool _S1045 = _S1026 > 0.0f;
            float canonical_mis_1;
            if(_S1045)
            {
                float _S1046 = _S1044 * _S1025 * _S1026;
                float _S1047 = _S1025 * _S1026;
                float _S1048 = resamplingTarget(float3 {_S1043.x, _S1043.y, _S1043.z});
                float canonical_mis_2 = canonical_mis_0 + _S1046 / (_S1047 + _S1039.c * _S1048);
                canonical_mis_1 = canonical_mis_2;
            }
            else
            {
                canonical_mis_1 = canonical_mis_0;
            }
            float _S1049 = resamplingTarget(_S1039.f);
            float3  _S1050 = float3 {_S1041.x, _S1041.y, _S1041.z};
            Shift _S1051 = Shift_x24init_0(_S1050, _S1041.w);
            float _S1052 = _S1044 * _S1039.c * _S1049;
            float _S1053 = _S1039.c * _S1049;
            float _S1054 = resamplingTarget(_S1050);
            offerShifted(&sel_6, _S1039, _S1051, _S1052 / (_S1053 + _S1025 * _S1054));
            canonical_mis_0 = canonical_mis_1;
        }
        uint t_9 = t_7 + 1U;
        t_7 = t_9;
    }
    offerShifted(&sel_6, _S1020, Shift_x24init_0(_S1020.f, 1.0f), canonical_mis_0);
    Reservoir _S1055 = finalize(sel_6, c_sum_0);
    fcptStoreReservoirPrevious((_S1013), (_S1055), ((&dom_5)->hit));
    fcptStorePreviousLayer((_S1013), (5U), (make_uint4 (asuint_0((&(&dom_5)->hit)->uv).x, asuint_0((&(&dom_5)->hit)->uv).y, 0U, 0U)));
    fcptAddColor((_S1013), (make_float4 ((&sel_6)->color.x, (&sel_6)->color.y, (&sel_6)->color.z, 0.0f)));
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
    uint _S1056 = queuedShift_0(workgroup_id_1, local_invocation_index_1);
    bool _S1057 = _S1056 != 4294967295U;
    if(_S1057)
    {
        uint2  _S1058 = make_uint2 (_S1056, _S1056 >> 14U) & make_uint2 (16383U);
        int2  _S1059 = make_int2 ((int)_S1058.x, (int)_S1058.y);
        ShiftJob _S1060 = (ShiftJob{});
        ShiftJob shift_job_0 = _S1060;
        Shift _S1061 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
        uint _S1062 = _S1056 >> 28U;
        bool _S1063 = spatialJob_0(_S1059, _S1062, &shift_job_0, true);
        Shift shifted_1;
        if(_S1063)
        {
            Domain _S1064 = (&shift_job_0)->dom;
            Reservoir _S1065 = (&shift_job_0)->r;
            Shift _S1066 = passShift_0(&_S1064, &_S1065);
            shifted_1 = _S1066;
        }
        else
        {
            shifted_1 = _S1061;
        }
        fcptStoreShiftData((_S1059), (_S1062), (make_uint4 (asuint_1(shifted_1.f).x, asuint_1(shifted_1.f).y, asuint_1(shifted_1.f).z, (F32_asuint((shifted_1.jac))))));
    }
    return;
}

static __device__ void restir_temporal_shift_0(uint3  workgroup_id_2, uint local_invocation_index_2)
{
    uint _S1067 = queuedShift_0(workgroup_id_2, local_invocation_index_2);
    bool _S1068 = _S1067 != 4294967295U;
    if(_S1068)
    {
        uint2  _S1069 = make_uint2 (_S1067, _S1067 >> 14U) & make_uint2 (16383U);
        int2  _S1070 = make_int2 ((int)_S1069.x, (int)_S1069.y);
        int2  _S1071 = storedNeighbor_0(_S1070);
        uint _S1072 = _S1067 >> 28U;
        Shift _S1073 = temporalShiftAt_0(_S1070, _S1071, _S1072);
        fcptStoreTemporalShift((_S1070), (_S1072), (make_uint4 (asuint_1(_S1073.f).x, asuint_1(_S1073.f).y, asuint_1(_S1073.f).z, (F32_asuint((_S1073.jac))))));
    }
    return;
}

static __device__ float interpolate_0(float a_8, float b_5, float t_10)
{
    return a_8 + (b_5 - a_8) * t_10;
}

static __device__ void restir_temporal_0(uint3  global_invocation_id_1)
{
    uint2  _S1074 = uint2 {global_invocation_id_1.x, global_invocation_id_1.y};
    int2  _S1075 = make_int2 ((int)_S1074.x, (int)_S1074.y);
    float3  _S1076 = make_float3 (0.0f);
    FKHit _S1077 = Hit_x24init_0(make_float2 (0.0f), 0U, 0U, 0U, 0.0f);
    Domain _S1078 = Domain_x24init_0(_S1076, _S1076, &_S1077, 0.0f, 0.0f);
    Domain dom_6 = _S1078;
    bool _S1079 = (fcptCurrentDomain((_S1075), (&dom_6)));
    bool _S1080 = !_S1079;
    if(_S1080)
    {
        Reservoir _S1081 = (Reservoir{});
        fcptStoreReservoirTemporal((_S1075), (_S1081), ((&dom_6)->hit));
        return;
    }
    Reservoir _S1082 = (fcptLoadReservoirInitial((_S1075)));
    bool _S1083 = (fcptTemporalQueued());
    bool _S1084 = (fcptSceneUnchanged());
    bool _S1085;
    if(_S1084)
    {
        _S1085 = true;
    }
    else
    {
        _S1085 = !_S1083;
    }
    int2  _S1086;
    if(_S1085)
    {
        int2  _S1087 = sampleNeighbor_0(_S1075, _S1082.seed);
        _S1086 = _S1087;
    }
    else
    {
        int2  _S1088 = storedNeighbor_0(_S1075);
        _S1086 = _S1088;
    }
    bool _S1089 = (_S1086.x) >= int(0);
    Reservoir r_6;
    if(_S1089)
    {
        Reservoir _S1090 = (fcptLoadReservoirPrevious((_S1086)));
        float _S1091 = (F32_min((_S1090.c), (20.0f)));
        uint _S1092 = (fcptRestirDecorrelation());
        bool _S1093 = _S1092 == 1U;
        float c_t_0;
        if(_S1093)
        {
            uint4  _S1094 = (fcptDuplication((_S1086)));
            float _S1095 = (U32_asfloat((_S1094.x)));
            float _S1096 = interpolate_0(20.0f, 1.0f, (F32_pow((_S1095), (0.10000000149011612f))));
            float _S1097 = (F32_min((_S1090.c), (_S1096)));
            c_t_0 = _S1097;
        }
        else
        {
            c_t_0 = _S1091;
        }
        bool _S1098 = (fcptSceneUnchanged());
        float4  _S1099 = make_float4 (_S1090.f.x, _S1090.f.y, _S1090.f.z, 1.0f);
        bool _S1100 = !_S1098;
        if(_S1100)
        {
            _S1085 = _S1083;
        }
        else
        {
            _S1085 = false;
        }
        float4  to_current_0;
        if(_S1085)
        {
            uint4  _S1101 = (fcptTemporalShift((_S1075), (0U)));
            float4  _S1102 = asfloat_0(_S1101);
            to_current_0 = _S1102;
        }
        else
        {
            if(_S1100)
            {
                _S1085 = !_S1083;
            }
            else
            {
                _S1085 = false;
            }
            if(_S1085)
            {
                Shift _S1103 = temporalShiftAt_0(_S1075, _S1086, 0U);
                float4  _S1104 = make_float4 (_S1103.f.x, _S1103.f.y, _S1103.f.z, _S1103.jac);
                to_current_0 = _S1104;
            }
            else
            {
                to_current_0 = _S1099;
            }
        }
        Domain own_1 = _S1078;
        if(_S1098)
        {
            _S1085 = true;
        }
        else
        {
            bool _S1105 = (fcptPreviousScenes());
            bool _S1106 = !_S1105;
            if(_S1106)
            {
                _S1085 = (_S1082.w) > 0.0f;
            }
            else
            {
                _S1085 = false;
            }
            if(_S1085)
            {
                bool _S1107 = (fcptStoredDomainInitial((_S1075), (_S1082.seed), (&own_1)));
                _S1085 = _S1107;
            }
            else
            {
                _S1085 = false;
            }
            if(_S1085)
            {
                Domain _S1108 = (fcptPreviousDomain((_S1086), (_S1082.seed)));
                Domain _S1109 = _S1108;
                Domain _S1110 = own_1;
                bool _S1111 = sameDomain_0(&_S1109, &_S1110);
                _S1085 = _S1111;
            }
            else
            {
                _S1085 = false;
            }
        }
        float4  _S1112 = make_float4 (_S1082.f.x, _S1082.f.y, _S1082.f.z, 1.0f);
        bool _S1113 = !_S1085;
        if(_S1113)
        {
            _S1085 = _S1083;
        }
        else
        {
            _S1085 = false;
        }
        float4  to_previous_0;
        if(_S1085)
        {
            uint4  _S1114 = (fcptTemporalShift((_S1075), (1U)));
            float4  _S1115 = asfloat_0(_S1114);
            to_previous_0 = _S1115;
        }
        else
        {
            if(_S1113)
            {
                _S1085 = !_S1083;
            }
            else
            {
                _S1085 = false;
            }
            if(_S1085)
            {
                Shift _S1116 = temporalShiftAt_0(_S1075, _S1086, 1U);
                float4  _S1117 = make_float4 (_S1116.f.x, _S1116.f.y, _S1116.f.z, _S1116.jac);
                to_previous_0 = _S1117;
            }
            else
            {
                to_previous_0 = _S1112;
            }
        }
        float _S1118 = resamplingTarget(_S1082.f);
        float _S1119 = resamplingTarget(_S1090.f);
        Selection _S1120 = (Selection{});
        Selection sel_7 = _S1120;
        uint _S1121 = (fcptFrame());
        uint _S1122 = hash(_S1121);
        uint _S1123 = global_invocation_id_1.x;
        uint2  _S1124 = (fcptRenderSize());
        uint _S1125 = stream(_S1122, _S1123 + _S1124.x * global_invocation_id_1.y);
        uint _S1126 = stream(_S1125, 194U);
        (&sel_7)->random_state = _S1126;
        float _S1127 = _S1082.c * _S1118;
        float4  _S1128 = to_previous_0;
        float _S1129 = resamplingTarget(float3 {_S1128.x, _S1128.y, _S1128.z});
        float _S1130 = _S1127 / (_S1127 + c_t_0 * _S1129);
        float _S1131 = c_t_0 * _S1119;
        float4  _S1132 = to_current_0;
        float3  _S1133 = float3 {_S1132.x, _S1132.y, _S1132.z};
        float _S1134 = resamplingTarget(_S1133);
        float _S1135 = _S1131 / (_S1131 + _S1082.c * _S1134);
        float2  _S1136 = make_float2 (_S1130, _S1135);
        offerShifted(&sel_7, _S1082, Shift_x24init_0(_S1082.f, 1.0f), _S1130);
        offerShifted(&sel_7, _S1090, Shift_x24init_0(_S1133, to_current_0.w), _S1135);
        Reservoir _S1137 = finalize(sel_7, _S1082.c + c_t_0);
        r_6 = _S1137;
    }
    else
    {
        r_6 = _S1082;
    }
    fcptStoreReservoirTemporal((_S1075), (r_6), ((&dom_6)->hit));
    return;
}

__device__ uint noiseOrigin(uint2  p_13, uint k_1)
{
    uint _S1138 = ((p_13.x) >> 11U) | (((p_13.y) >> 11U) << 4U);
    uint _S1139 = 8192U + (k_1 >> 10U) + (_S1138 << 20U);
    uint _S1140 = (fkBlueNoiseSize());
    uint2  _S1141 = noiseOffset(_S1139, _S1140);
    uint2  _S1142 = (p_13 + _S1141) & make_uint2 (2047U);
    return ((_S1142.x) | ((_S1142.y) << 11U)) | ((k_1 & 1023U) << 22U);
}

__device__ uint wavelengthStratum(uint pixel_0, uint n_9)
{
    uint _S1143 = stream(pixel_0, 512U);
    return (_S1143 + n_9 * 2654435769U) >> 25U;
}

static __device__ void restir_initial_0(uint3  global_invocation_id_2)
{
    uint2  _S1144 = uint2 {global_invocation_id_2.x, global_invocation_id_2.y};
    int2  _S1145 = make_int2 ((int)_S1144.x, (int)_S1144.y);
    float3  _S1146 = make_float3 (0.0f);
    FKHit _S1147 = Hit_x24init_0(make_float2 (0.0f), 0U, 0U, 0U, 0.0f);
    Domain _S1148 = Domain_x24init_0(_S1146, _S1146, &_S1147, 0.0f, 0.0f);
    Domain dom_7 = _S1148;
    bool _S1149 = (fcptCurrentDomain((_S1145), (&dom_7)));
    bool _S1150 = !_S1149;
    if(_S1150)
    {
        Reservoir _S1151 = (Reservoir{});
        fcptStoreReservoirInitial((_S1145), (_S1151), ((&dom_7)->hit));
        return;
    }
    uint _S1152 = global_invocation_id_2.x;
    uint2  _S1153 = (fcptRenderSize());
    uint _S1154 = _S1152 + _S1153.x * global_invocation_id_2.y;
    uint _S1155 = (fcptFrame());
    uint _S1156 = hash(_S1155);
    uint _S1157 = stream(_S1156, _S1154);
    Selection _S1158 = (Selection{});
    Selection initial_0 = _S1158;
    uint _S1159 = stream(_S1157, 193U);
    (&initial_0)->random_state = _S1159;
    bool _S1160 = (fcptRestirUsed());
    bool _S1161 = !_S1160;
    (&initial_0)->sums = _S1161;
    uint _S1162 = stream(_S1157, 0U);
    (&(&initial_0)->r)->seed = _S1162;
    FKHit _S1163 = (&dom_7)->hit;
    uint _S1164 = (fcptSamples());
    float _S1165 = 1.0f / float(_S1164);
    FKHit hit_2 = _S1163;
    uint i_20 = 0U;
    float3  seen_1 = _S1146;
    for(;;)
    {
        uint _S1166 = (fcptSamples());
        if(i_20 < _S1166)
        {
        }
        else
        {
            break;
        }
        Reservoir _S1167 = (Reservoir{});
        Reservoir r_7 = _S1167;
        uint _S1168 = (fcptFrame());
        uint _S1169 = (fcptSamples());
        uint _S1170 = _S1168 * _S1169 + i_20;
        uint _S1171 = noiseOrigin(_S1144, _S1170);
        (&r_7)->seed = _S1171;
        uint _S1172 = insertBits_0(0U, 1U, 24U, 1U);
        uint _S1173 = wavelengthStratum(_S1154, _S1170);
        uint _S1174 = insertBits_0(_S1172, _S1173, 25U, 7U);
        (&r_7)->path = _S1174;
        Domain path_0 = dom_7;
        bool _S1175 = seedDomain_0(_S1145, (&r_7)->seed, &path_0);
        bool _S1176 = !_S1175;
        if(_S1176)
        {
            float3  _S1177 = (fcptMissed((_S1145), (path_0), (_S1165)));
            float3  seen_2 = seen_1 + _S1177;
            seen_1 = seen_2;
            uint i_21 = i_20 + 1U;
            i_20 = i_21;
            continue;
        }
        Domain _S1178 = path_0;
        Reservoir _S1179 = r_7;
        Shift _S1180 = passWalk_0(&_S1178, &_S1179, false, _S1165, &initial_0);
        bool _S1181 = ((&(&initial_0)->r)->seed) == ((&r_7)->seed);
        FKHit hit_3;
        if(_S1181)
        {
            FKHit _S1182 = (&path_0)->hit;
            hit_3 = _S1182;
        }
        else
        {
            hit_3 = hit_2;
        }
        hit_2 = hit_3;
        uint i_21 = i_20 + 1U;
        i_20 = i_21;
    }
    uint _S1183 = (fcptSamples());
    float3  seen_3 = seen_1 + (&initial_0)->glow / make_float3 (float(_S1183));
    float3  _S1184 = seen_3 + (&initial_0)->color;
    bool _S1185 = (&initial_0)->sums;
    float3  _S1186 = _slang_select(_S1185, _S1184,seen_3);
    fcptAddColor((_S1145), (make_float4 (_S1186.x, _S1186.y, _S1186.z, 1.0f)));
    Reservoir _S1187 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S1145), (_S1187), (hit_2));
    return;
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_2, float3  origin_5, float3  smooth_n_3, float3  start_4)
{
    NEEVertex _S1188;
    (&_S1188)->none = none_0;
    (&_S1188)->pdf = pdf_2;
    (&_S1188)->origin = origin_5;
    (&_S1188)->smooth_n = smooth_n_3;
    (&_S1188)->start = start_4;
    return _S1188;
}

static __device__ Vertex Vertex_x24init_0(bool rough_0, uint lobe_1, float pdf_3, float cos_0, bool inside_0)
{
    Vertex _S1189;
    (&_S1189)->rough = rough_0;
    (&_S1189)->lobe = lobe_1;
    (&_S1189)->pdf = pdf_3;
    (&_S1189)->cos = cos_0;
    (&_S1189)->inside = inside_0;
    return _S1189;
}

__device__ uint noiseAddress(uint origin_6, uint bounce_0)
{
    uint2  _S1190 = make_uint2 (origin_6 & 2047U, (origin_6 >> 11U) & 2047U);
    uint _S1191 = 64U + bounce_0 * 17U;
    uint _S1192 = (fkBlueNoiseSize());
    uint2  _S1193 = noiseOffset(_S1191, _S1192);
    uint2  _S1194 = (_S1190 + _S1193) & make_uint2 (2047U);
    return ((_S1194.x) | ((_S1194.y) << 11U)) | ((origin_6 >> 22U) << 22U);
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
    float3  _S1195 = exp_0(- scatter_0 * make_float3 (distance_2));
    float3  _S1196 = make_float3 (3.0f) * exp_0(- extinction_0 * make_float3 (distance_2));
    float3  _S1197 = _S1196 / make_float3 (_S1195.x + _S1195.y + _S1195.z);
    float3  _S1198 = scatter_0 * _S1196 / make_float3 (dot_0(scatter_0, _S1195));
    float3  _S1199 = _slang_select(scatters_0, _S1198,_S1197);
    return _S1199;
}

static __device__ uint arrivalLobe_0(uint b_6, uint prev_lobe_0)
{
    bool _S1200 = b_6 > 0U;
    uint _S1201 = _slang_select(_S1200, prev_lobe_0,3U);
    return _S1201;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_1, uint depth_2, uint lobe_2, bool surface_4, float length_2, float width_1, FKHit * own_2, bool fiber_0)
{
    ShadowContext _S1202;
    (&_S1202)->extinction_behind = extinction_behind_0;
    (&_S1202)->extinction_front = extinction_front_0;
    (&_S1202)->fillings = fillings_0;
    (&_S1202)->side = side_1;
    (&_S1202)->depth = depth_2;
    (&_S1202)->lobe = lobe_2;
    (&_S1202)->surface = surface_4;
    (&_S1202)->length = length_2;
    (&_S1202)->width = width_1;
    (&_S1202)->own = *own_2;
    (&_S1202)->fiber = fiber_0;
    return _S1202;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1203 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1203)
    {
        return 0.07957746833562851f;
    }
    float _S1204 = g_0 * g_0;
    float _S1205 = 1.0f + _S1204 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1204) * 0.25f * 0.31830987334251404f / (_S1205 * (F32_sqrt((_S1205))));
}

__device__ float survivalProbability(float3  throughput_1, float density_2)
{
    return (F32_min(((F32_max(((F32_max((throughput_1.x), ((F32_max((throughput_1.y), (throughput_1.z)))))) / density_2), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_4)
{
    float2  _S1206 = drawPair(random_state_4, 11U);
    float _S1207 = 1.0f - 2.0f * _S1206.x;
    float _S1208 = (F32_sqrt(((F32_max((1.0f - _S1207 * _S1207), (0.0f))))));
    float _S1209 = 6.28318548202514648f * _S1206.y;
    return make_float3 (_S1208 * (F32_cos((_S1209))), _S1208 * (F32_sin((_S1209))), _S1207);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_11, uint random_state_5, float * pdf_4)
{
    bool _S1210 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1210)
    {
        *pdf_4 = 0.07957746833562851f;
        float3  _S1211 = isotropic_0(random_state_5);
        return _S1211;
    }
    float2  _S1212 = drawPair(random_state_5, 11U);
    float _S1213 = g_1 * g_1;
    float _S1214 = 2.0f * g_1;
    float _S1215 = (1.0f - _S1213) / (1.0f - g_1 + _S1214 * _S1212.x);
    float _S1216 = clamp_0((1.0f + _S1213 - _S1215 * _S1215) / _S1214, -1.0f, 1.0f);
    float _S1217 = (F32_sqrt(((F32_max((1.0f - _S1216 * _S1216), (0.0f))))));
    float _S1218 = 6.28318548202514648f * _S1212.y;
    float _S1219 = phaseHG_0(g_1, _S1216);
    *pdf_4 = _S1219;
    float3  _S1220 = tangentToWorld(make_float3 (_S1217 * (F32_cos((_S1218))), _S1216, _S1217 * (F32_sin((_S1218)))), dir_11);
    float3  _S1221 = ((((_S1220)) * make_float3(rnorm3df(((_S1220)).x, ((_S1220)).y, ((_S1220)).z))));
    return _S1221;
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_1, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_1, float velvet_0, float3  toon_2, float dispersion_0, float coat_3, float coat_roughness_0, float coat_ior_0, float3  coat_tint_0, float3  coat_normal_0)
{
    BSDFMaterial _S1222;
    (&_S1222)->albedo = albedo_1;
    (&_S1222)->emissive = emissive_1;
    (&_S1222)->roughness = roughness_0;
    (&_S1222)->metallic = metallic_0;
    (&_S1222)->transmission = transmission_0;
    (&_S1222)->ior = ior_1;
    (&_S1222)->absorption = absorption_0;
    (&_S1222)->specular_tint = specular_tint_0;
    (&_S1222)->specular_level = specular_level_0;
    (&_S1222)->translucent = translucent_0;
    (&_S1222)->sheen = sheen_2;
    (&_S1222)->sheen_roughness = sheen_roughness_0;
    (&_S1222)->anisotropy = anisotropy_0;
    (&_S1222)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1222)->tangent = tangent_1;
    (&_S1222)->velvet = velvet_0;
    (&_S1222)->toon = toon_2;
    (&_S1222)->dispersion = dispersion_0;
    (&_S1222)->coat = coat_3;
    (&_S1222)->coat_roughness = coat_roughness_0;
    (&_S1222)->coat_ior = coat_ior_0;
    (&_S1222)->coat_tint = coat_tint_0;
    (&_S1222)->coat_normal = coat_normal_0;
    return _S1222;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1223;
    (&_S1223)->scatter = scatter_1;
    (&_S1223)->extinction = extinction_1;
    (&_S1223)->g = g_2;
    return _S1223;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_4, float3  geometry_n_2, float geometry_offset_2, BSDFMaterial * material_15, bool skip_0, uint random_state_6, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0)
{
    FKSurface _S1224;
    (&_S1224)->smooth_n = smooth_n_4;
    (&_S1224)->geometry_n = geometry_n_2;
    (&_S1224)->geometry_offset = geometry_offset_2;
    (&_S1224)->material = *material_15;
    (&_S1224)->skip = skip_0;
    (&_S1224)->random_state = random_state_6;
    (&_S1224)->coverage = coverage_0;
    (&_S1224)->encloses = encloses_0;
    (&_S1224)->volume = *volume_0;
    (&_S1224)->fills = fills_0;
    (&_S1224)->hair = hair_0;
    return _S1224;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_5, float u_1)
{
    float _S1225 = surface_5->coverage;
    bool _S1226 = u_1 < _S1225;
    if(_S1226)
    {
        return *surface_5;
    }
    float3  _S1227 = make_float3 (0.0f);
    float3  _S1228 = make_float3 (1.0f);
    BSDFMaterial _S1229 = Material_x24init_0(_S1227, _S1227, 0.0f, 0.0f, 0.0f, 0.0f, _S1227, _S1228, 1.0f, _S1227, _S1227, 0.5f, 0.0f, 0.0f, _S1227, 0.0f, _S1227, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1228, _S1227);
    BSDFMaterial material_16 = _S1229;
    (&material_16)->albedo = _S1228;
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
    bool _S1230 = transmission_1 > 0.0f;
    bool _S1231;
    if(_S1230)
    {
        _S1231 = true;
    }
    else
    {
        _S1231 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1232 = _slang_select(_S1231, 1.0f,-1.0f);
    return _S1232;
}

static __device__ bool arrivesBehind_0(float3  dir_12, float3  n_10)
{
    return (dot_0(dir_12, n_10)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_6, float3  dir_13)
{
    float3  _S1233 = surface_6->geometry_n;
    float _S1234 = facingSign((&surface_6->material)->transmission, surface_6->geometry_n, dir_13);
    FKSurface faced_0 = *surface_6;
    float3  _S1235 = surface_6->smooth_n * make_float3 (_S1234);
    (&faced_0)->smooth_n = _S1235;
    float3  _S1236 = _S1233 * make_float3 (_S1234);
    (&faced_0)->geometry_n = _S1236;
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
    float3  _S1237 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_3) * log_0(_S1237));
}

__device__ bool dispersive(BSDFMaterial material_17)
{
    bool _S1238 = (material_17.dispersion) > 0.0f;
    bool _S1239;
    if(_S1238)
    {
        _S1239 = (material_17.ior) != 1.0f;
    }
    else
    {
        _S1239 = false;
    }
    return _S1239;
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
        uint _S1240 = (low_1 + high_1 + 1U) / 2U;
        bool _S1241 = (WAVELENGTH_CDF_0[_S1240]) <= u_2;
        if(_S1241)
        {
            low_1 = _S1240;
        }
        else
        {
            uint _S1242 = _S1240 - 1U;
            high_1 = _S1242;
        }
    }
    uint _S1243 = low_1;
    float _S1244 = WAVELENGTH_CDF_0[low_1 + 1U] - WAVELENGTH_CDF_0[low_1];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_1) + (u_2 - WAVELENGTH_CDF_0[_S1243]) / _S1244), _S1244 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_6)
{
    float _S1245 = clamp_0((wavelength_6 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1246 = (U32_min((uint(_S1245)), (79U)));
    uint _S1247 = 3U * _S1246;
    float3  _S1248 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1247], WAVELENGTH_WEIGHTS_0[_S1247 + 1U], WAVELENGTH_WEIGHTS_0[_S1247 + 2U]);
    float3  _S1249 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1247 + 3U], WAVELENGTH_WEIGHTS_0[_S1247 + 4U], WAVELENGTH_WEIGHTS_0[_S1247 + 5U]);
    return _S1248 + (_S1249 - _S1248) * make_float3 (_S1245 - float(_S1246));
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_18)
{
    float _S1250 = rgb_to_greyscale(material_18->translucent);
    return _S1250 > 0.0f;
}

__device__ float dispersedIor(float ior_2, float dispersion_1, float wavelength_7)
{
    bool _S1251 = !(dispersion_1 > 0.0f);
    if(_S1251)
    {
        return ior_2;
    }
    float _S1252 = (ior_2 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    return ior_2 + _S1252 * (1.0f / (wavelength_7 * wavelength_7) - 2.89662933349609375f);
}

__device__ float2  vertexEta(BSDFMaterial material_19, float n_dot_v_0)
{
    bool _S1253 = n_dot_v_0 < 0.0f;
    float _S1254 = _slang_select(_S1253, material_19.ior,1.0f);
    float _S1255 = _slang_select(_S1253, 1.0f,material_19.ior);
    return make_float2 (_S1254, _S1255);
}

__device__ float2  wavelengthEta(BSDFMaterial material_20, float n_dot_v_1, float wavelength_8)
{
    BSDFMaterial refractive_0 = material_20;
    bool _S1256 = wavelength_8 > 0.0f;
    if(_S1256)
    {
        float _S1257 = dispersedIor(material_20.ior, material_20.dispersion, wavelength_8);
        (&refractive_0)->ior = _S1257;
    }
    float2  _S1258 = vertexEta(refractive_0, n_dot_v_1);
    return _S1258;
}

static __device__ Facets Facets_x24init_0(float3  h_4, float3  coat_h_3)
{
    Facets _S1259;
    (&_S1259)->h = h_4;
    (&_S1259)->coat_h = coat_h_3;
    return _S1259;
}

static __device__ float unshared_0(float x_24)
{
    return x_24;
}

__device__ float3  sampleGGXVNDF(float3  Ve_0, float alpha_5, float U1_0, float U2_0)
{
    float3  _S1260 = make_float3 (alpha_5 * Ve_0.x, alpha_5 * Ve_0.y, Ve_0.z);
    float3  _S1261 = ((((_S1260)) * make_float3(rnorm3df(((_S1260)).x, ((_S1260)).y, ((_S1260)).z))));
    float _S1262 = _S1261.x;
    float _S1263 = _S1261.y;
    float _S1264 = _S1262 * _S1262 + _S1263 * _S1263;
    float3  _S1265 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S1266 = make_float3 (- _S1263, _S1262, 0.0f);
    float _S1267 = (rsqrtf((_S1264)));
    float3  _S1268 = _S1266 * make_float3 (_S1267);
    bool _S1269 = _S1264 > 0.0f;
    float3  _S1270 = _slang_select(_S1269, _S1268,_S1265);
    float3  _S1271 = cross_0(_S1261, _S1270);
    float _S1272 = (F32_sqrt((U1_0)));
    float _S1273 = 6.28318548202514648f * U2_0;
    float _S1274 = _S1272 * (F32_cos((_S1273)));
    float t2_0 = _S1272 * (F32_sin((_S1273)));
    float _S1275 = 0.5f * (1.0f + _S1261.z);
    float t2_1 = (1.0f - _S1275) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S1274 * _S1274)))))) + _S1275 * t2_0;
    float3  _S1276 = make_float3 (_S1274) * _S1270 + make_float3 (t2_1) * _S1271;
    float _S1277 = unshared_0(_S1274);
    float _S1278 = unshared_0(_S1274);
    float3  _S1279 = _S1276 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S1277 * _S1278 - t2_1 * t2_1))))))) * _S1261;
    float3  _S1280 = make_float3 (alpha_5 * _S1279.x, alpha_5 * _S1279.y, (F32_max((0.0f), (_S1279.z))));
    float3  _S1281 = ((((_S1280)) * make_float3(rnorm3df(((_S1280)).x, ((_S1280)).y, ((_S1280)).z))));
    return _S1281;
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_8, float3  n_i_10, float alpha_6, AnisotropicFrame frame_4, uint * random_state_7, uint first_2)
{
    float2  _S1282 = drawPair(*random_state_7, first_2);
    bool _S1283 = !((frame_4.alphas.x) > 0.0f);
    float3  tangent_2;
    float2  alphas_3;
    if(_S1283)
    {
        float3  a_9 = make_float3 (0.0f, 1.0f, 0.0f);
        bool _S1284 = (F32_abs((dot_0(n_i_10, a_9)))) > 0.9999847412109375f;
        if(_S1284)
        {
            float3  _S1285 = make_float3 (1.0f, 0.0f, 0.0f);
            tangent_2 = _S1285;
        }
        else
        {
            tangent_2 = a_9;
        }
        float3  _S1286 = cross_0(n_i_10, tangent_2);
        float3  _S1287 = ((((_S1286)) * make_float3(rnorm3df(((_S1286)).x, ((_S1286)).y, ((_S1286)).z))));
        float2  _S1288 = make_float2 (alpha_6);
        tangent_2 = _S1287;
        alphas_3 = _S1288;
    }
    else
    {
        tangent_2 = frame_4.tangent;
        alphas_3 = frame_4.alphas;
    }
    float3  _S1289 = anisotropicLocal(v_8, tangent_2, n_i_10);
    float _S1290 = alphas_3.x;
    float _S1291 = alphas_3.y;
    float3  _S1292 = sampleGGXVNDF(make_float3 (_S1290 * _S1289.x, _S1291 * _S1289.y, _S1289.z), 1.0f, _S1282.x, _S1282.y);
    float3  _S1293 = make_float3 (_S1290 * _S1292.x, _S1291 * _S1292.y, _S1292.z);
    float3  _S1294 = ((((_S1293)) * make_float3(rnorm3df(((_S1293)).x, ((_S1293)).y, ((_S1293)).z))));
    return make_float3 (_S1294.x) * tangent_2 + make_float3 (_S1294.y) * cross_0(n_i_10, tangent_2) + make_float3 (_S1294.z) * n_i_10;
}

__device__ __forceinline__ float3  coatHalf(float3  v_9, CoatFrame coat_frame_4, uint random_state_8)
{
    bool _S1295 = !((dot_0(coat_frame_4.normal, v_9)) > 0.0f);
    if(_S1295)
    {
        return make_float3 (0.0f);
    }
    uint state_2 = random_state_8;
    float3  _S1296 = sampleHalfVector(v_9, coat_frame_4.normal, coat_frame_4.alpha, AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f)), &state_2, 1U);
    return _S1296;
}

__device__ __forceinline__ Facets drawFacets(float3  in_dir_6, float3  n_11, BSDFMaterial material_21, uint random_state_9)
{
    float3  _S1297 = negate_0(in_dir_6);
    float _S1298 = sign_0(dot_0(n_11, _S1297));
    float3  _S1299 = n_11 * make_float3 (_S1298);
    uint state_3 = random_state_9;
    float _S1300 = material_21.roughness;
    float _S1301 = _S1300 * _S1300;
    AnisotropicFrame _S1302 = anisotropicFrame(material_21, _S1299);
    float3  _S1303 = sampleHalfVector(_S1297, _S1299, _S1301, _S1302, &state_3, 0U);
    CoatFrame _S1304 = coatFrame(material_21, _S1299);
    float3  _S1305 = coatHalf(_S1297, _S1304, random_state_9);
    return Facets_x24init_0(_S1303, _S1305);
}

__device__ bool neeDecision(BSDFMaterial material_22, float n_dot_v_2, float eta_i_5, float eta_o_4)
{
    float _S1306 = fresnel((F32_abs((n_dot_v_2))), eta_i_5, eta_o_4);
    float3  _S1307 = mix_0(make_float3 (_S1306), material_22.albedo, material_22.metallic);
    float _S1308 = rgb_to_greyscale(_S1307);
    float _S1309 = (F32_max(((1.0f - _S1308) * (1.0f - material_22.metallic) * (1.0f - material_22.transmission)), (0.0f)));
    bool _S1310 = _S1309 > 0.03999999910593033f;
    bool _S1311;
    if(_S1310)
    {
        _S1311 = true;
    }
    else
    {
        _S1311 = (material_22.roughness) > 0.10000000149011612f;
    }
    return _S1311;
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
    MediumSides _S1312;
    (&_S1312)->behind = *behind_1;
    (&_S1312)->front = *front_0;
    (&_S1312)->fillings = fillings_1;
    (&_S1312)->face = face_1;
    return _S1312;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_7, FKMedium * medium_0, uint filling_0, float3  dir_14, FKMedium * outside_0)
{
    float3  _S1313 = surface_7->geometry_n;
    MediumSides _S1314 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_7->geometry_n);
    MediumSides sides_0 = _S1314;
    bool _S1315 = surface_7->encloses;
    if(_S1315)
    {
        (&sides_0)->behind = surface_7->volume;
        *&((&(&sides_0)->fillings)->x) = surface_7->fills;
        bool _S1316 = (dot_0(dir_14, _S1313)) > 0.0f;
        if(_S1316)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_8, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_15, uint depth_3, uint lobe_3, float length_3, float width_2, FKHit * own_3, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1317 = surface_8->geometry_n;
    ShadowContext _S1318 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_8->geometry_n, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
    bool _S1319 = surface_8->encloses;
    ShadowContext context_4;
    if(_S1319)
    {
        FKSurface faced_1 = *surface_8;
        float3  _S1320 = - _S1317;
        float3  _S1321 = _slang_select(turned_0, _S1320,_S1317);
        (&faced_1)->geometry_n = _S1321;
        FKMedium _S1322 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1323 = faced_1;
        FKMedium _S1324 = _S1322;
        MediumSides _S1325 = mediumSides_0(&_S1323, &_S1324, filling_1, dir_15, outside_1);
        ShadowContext _S1326 = ShadowContext_x24init_0(_S1325.behind.extinction, _S1325.front.extinction, _S1325.fillings, _S1317, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
        if(turned_0)
        {
            uint2  _S1327 = _S1325.fillings;
            ShadowContext _S1328 = ShadowContext_x24init_0(_S1325.front.extinction, _S1325.behind.extinction, uint2 {_S1327.y, _S1327.x}, _S1317, depth_3, lobe_3, true, length_3, width_2, own_3, fiber_1);
            context_4 = _S1328;
        }
        else
        {
            context_4 = _S1326;
        }
    }
    else
    {
        context_4 = _S1318;
    }
    return context_4;
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_7, TreeSample * light_2, float3  smooth_n_5, float3  geometry_n_3, BSDFMaterial * material_23, float eta_i_6, float eta_o_5, bool competing_1, Facets * facets_3)
{
    float3  _S1329 = light_2->dir;
    bool _S1330 = (dot_0(geometry_n_3, - in_dir_7) * dot_0(geometry_n_3, light_2->dir)) <= 0.0f;
    FixedArray<float3 , 6>  throughputs_1;
    FixedArray<float, 6>  pdfs_4;
    BSDF(in_dir_7, _S1329, smooth_n_5, *material_23, eta_i_6, eta_o_5, _S1330, *facets_3, &throughputs_1, &pdfs_4);
    bool _S1331;
    if(competing_1)
    {
        _S1331 = (light_2->density) != 0.0f;
    }
    else
    {
        _S1331 = false;
    }
    float3  _S1332 = make_float3 (0.0f);
    uint i_24 = 0U;
    float3  f_7 = _S1332;
    for(;;)
    {
        if(i_24 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1333 = (pdfs_4[i_24]) > 0.0f;
        if(_S1333)
        {
            float3  f_8;
            if(_S1331)
            {
                float _S1334 = light_2->density;
                float _S1335 = pdfs_4[i_24] / light_2->density;
                float3  f_9 = f_7 + throughputs_1[i_24] * make_float3 (pdfs_4[i_24]) / make_float3 (_S1334 * (1.0f + _S1335 * _S1335));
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
    float3  _S1336 = f_7 * light_2->radiance;
    float3  _S1337 = _S1336 * make_float3 (light_2->density);
    float3  _S1338 = _slang_select(_S1331, _S1337,_S1336);
    return _S1338;
}

__device__ float3  skyBSDF(float3  in_dir_8, float3  dir_16, FKSurface surface_9, BSDFMaterial material_24, float2  eta_3, bool is_inside_4, Facets facets_4, float pdf_5)
{
    FKSurface _S1339 = surface_9;
    BSDFMaterial _S1340 = material_24;
    Facets _S1341 = facets_4;
    FixedArray<float3 , 6>  terms_3;
    FixedArray<float, 6>  pdfs_5;
    float3  _S1342 = skyLobes_0(in_dir_8, dir_16, &_S1339, &_S1340, eta_3, is_inside_4, &_S1341, pdf_5, &terms_3, &pdfs_5);
    return _S1342;
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_2, uint random_state_10, bool refracted_6, uint lobe_4, float pdf_6)
{
    SampleBSDF _S1343;
    (&_S1343)->unit_direction = unit_direction_1;
    (&_S1343)->throughput = throughput_2;
    (&_S1343)->random_state = random_state_10;
    (&_S1343)->refracted = refracted_6;
    (&_S1343)->lobe = lobe_4;
    (&_S1343)->pdf = pdf_6;
    return _S1343;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_10, float3  n_i_11, float n_i_dot_v_3, BSDFMaterial material_25, Weights w_14, uint random_state_11)
{
    float2  _S1344 = drawPair(random_state_11, 3U);
    float _S1345 = _S1344.x;
    float _S1346 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1345 * _S1345))))));
    float _S1347 = 6.28318548202514648f * _S1344.y;
    float3  _S1348 = tangentToWorld(make_float3 (_S1346 * (F32_cos((_S1347))), _S1345, _S1346 * (F32_sin((_S1347)))), n_i_11);
    float3  _S1349 = _S1348 + v_10;
    float3  _S1350 = ((((_S1349)) * make_float3(rnorm3df(((_S1349)).x, ((_S1349)).y, ((_S1349)).z))));
    float3  _S1351 = sheenVelvetBSDF(_S1348, v_10, _S1350, n_i_11, material_25, w_14);
    float _S1352 = sheenVelvetPDF(_S1345, n_i_dot_v_3, w_14);
    return SampleBSDF_x24init_0(_S1348, _S1351, random_state_11, false, 4U, _S1352);
}

__device__ __forceinline__ SampleBSDF coatSample(float3  in_dir_9, float3  v_11, float3  coat_h_4, CoatFrame coat_frame_5, Weights w_15, uint random_state_12)
{
    float3  _S1353 = reflect_0(in_dir_9, coat_h_4);
    float3  _S1354 = ((((_S1353)) * make_float3(rnorm3df(((_S1353)).x, ((_S1353)).y, ((_S1353)).z))));
    float3  _S1355 = coatBSDF(w_15);
    float _S1356 = coatPDF(v_11, coat_h_4, coat_frame_5, w_15);
    return SampleBSDF_x24init_0(_S1354, _S1355, random_state_12, false, 5U, _S1356);
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1357 = (F32_sqrt((random_1_0)));
    float _S1358 = 6.28318548202514648f * random_2_0;
    float _S1359 = _S1357 * (F32_cos((_S1358)));
    float _S1360 = _S1357 * (F32_sin((_S1358)));
    float _S1361 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1359 * _S1359 - _S1360 * _S1360))))));
    return make_float3 (_S1359, _S1361, _S1360);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_3, float3  n_i_12, float n_i_dot_v_4, BSDFMaterial material_26, Weights w_16, uint random_state_13)
{
    float2  _S1362 = drawPair(random_state_13, 3U);
    float3  _S1363 = sampleCosWeightedHemisphere(_S1362.x, _S1362.y);
    bool _S1364 = u_3 < (w_16.p_diffuse * w_16.translucent_share);
    float _S1365 = _S1363.y;
    float _S1366 = - _S1365;
    float _S1367 = _slang_select(_S1364, _S1366,_S1365);
    float3  _S1368 = tangentToWorld(make_float3 (_S1363.x, _S1367, _S1363.z), n_i_12);
    float3  _S1369 = diffuseBSDF(_S1368, n_i_12, material_26, w_16);
    float _S1370 = diffusePDF(_S1367, n_i_dot_v_4, material_26, w_16);
    return SampleBSDF_x24init_0(_S1368, _S1369, random_state_13, _S1364, 0U, _S1370);
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_13, ToonProfile profile_3, Weights w_17, uint random_state_14)
{
    float2  _S1371 = drawPair(random_state_14, 3U);
    float _S1372 = _S1371.x * profile_3.norm / 6.28318548202514648f;
    float core_0;
    if(profile_3.glossy)
    {
        float _S1373 = (F32_acos((clamp_0(1.0f - _S1372, -1.0f, 1.0f))));
        core_0 = _S1373;
    }
    else
    {
        float _S1374 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1372)))), (1.0f))))));
        core_0 = _S1374;
    }
    float _S1375 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1376 = core_0 < (profile_3.a);
    float _S1377 = _slang_select(_S1376, core_0,_S1375);
    float t_11 = _S1377;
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
        float _S1378 = toonP(t_11, profile_3.a, profile_3.s);
        float _S1379 = _S1378 * (F32_sin((t_11)));
        float _S1380 = (F32_cos((t_11)));
        float _S1381 = _slang_select(profile_3.glossy, 1.0f,_S1380);
        float _S1382 = _S1379 * _S1381;
        float _S1383 = toonIntegral(t_11, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1384 = (_S1383 - _S1372) / _S1382;
        bool _S1385 = _S1382 > 0.0f;
        float _S1386 = _slang_select(_S1385, _S1384,0.0f);
        float _S1387 = clamp_0(t_11 - _S1386, 0.0f, profile_3.b);
        int k_3 = k_2 + int(1);
        t_11 = _S1387;
        k_2 = k_3;
    }
    float _S1388 = 6.28318548202514648f * _S1371.y;
    float _S1389 = (F32_sin((t_11)));
    float3  _S1390 = tangentToWorld(make_float3 (_S1389 * (F32_cos((_S1388))), (F32_cos((t_11))), _S1389 * (F32_sin((_S1388)))), profile_3.axis);
    float3  _S1391 = toonBSDF(_S1390, n_i_13, profile_3, w_17);
    bool _S1392 = (dot_0(n_i_13, _S1390)) < 0.0f;
    float _S1393 = toonPDF(_S1390, n_i_13, profile_3, w_17);
    return SampleBSDF_x24init_0(_S1390, _S1391, random_state_14, _S1392, 6U, _S1393);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_2, float3  n_i_14, float alpha_7, AnisotropicFrame frame_5, BSDFMaterial material_27, Weights w_18, float pdf_h_2, float eta_i_7, float eta_o_6, uint random_state_15)
{
    float _S1394 = maskingG1(w_18.refracted, n_i_14, -1.0f, alpha_7, frame_5);
    float3  _S1395 = refractBSDF(_S1394, material_27, w_18);
    float _S1396 = refractPDF(dot_0(w_18.refracted, ggx_n_2), pdf_h_2, w_18, eta_i_7, eta_o_6);
    return SampleBSDF_x24init_0(w_18.refracted, _S1395, random_state_15, true, 1U, _S1396);
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_10, float3  ggx_n_3, float3  n_i_15, float alpha_8, AnisotropicFrame frame_6, Weights w_19, float pdf_h_3, uint random_state_16)
{
    float3  _S1397 = reflect_0(in_dir_10, ggx_n_3);
    float3  _S1398 = ((((_S1397)) * make_float3(rnorm3df(((_S1397)).x, ((_S1397)).y, ((_S1397)).z))));
    float _S1399 = maskingG1(_S1398, n_i_15, 1.0f, alpha_8, frame_6);
    float3  _S1400 = reflectBSDF(_S1399, w_19);
    float _S1401 = reflectPDF(pdf_h_3, w_19);
    return SampleBSDF_x24init_0(_S1398, _S1400, random_state_16, false, 2U, _S1401);
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_11, float3  n_12, BSDFMaterial material_28, float eta_i_8, float eta_o_7, Facets facets_5, uint random_init_0, float2  screen_space_0)
{
    float3  _S1402 = negate_0(in_dir_11);
    float _S1403 = dot_0(n_12, _S1402);
    float _S1404 = sign_0(_S1403);
    float3  n_i_16 = n_12 * make_float3 (_S1404);
    float _S1405 = (F32_abs((_S1403)));
    float _S1406 = material_28.roughness;
    float _S1407 = _S1406 * _S1406;
    AnisotropicFrame _S1408 = anisotropicFrame(material_28, n_i_16);
    SheenProfile _S1409 = sheenProfile(_S1402, n_i_16, material_28);
    CoatFrame _S1410 = coatFrame(material_28, n_i_16);
    float3  _S1411 = coatSeries(_S1410, material_28);
    Weights _S1412 = lobeWeights(in_dir_11, _S1402, n_i_16, facets_5.h, facets_5.coat_h, facets_5.h, facets_5.coat_h, _S1408, _S1409, _S1410, _S1411, material_28, eta_i_8, eta_o_7);
    Random _S1413 = draw(random_init_0, 2U);
    bool _S1414 = (_S1413.value) < (_S1412.p_sheen_velvet);
    if(_S1414)
    {
        SampleBSDF _S1415 = sheenVelvetSample(_S1402, n_i_16, _S1405, material_28, _S1412, _S1413.state);
        return _S1415;
    }
    float _S1416 = _S1413.value - _S1412.p_sheen_velvet;
    bool _S1417 = _S1416 < (_S1412.p_coat);
    if(_S1417)
    {
        SampleBSDF _S1418 = coatSample(in_dir_11, _S1402, facets_5.coat_h, _S1410, _S1412, _S1413.state);
        return _S1418;
    }
    float _S1419 = _S1416 - _S1412.p_coat;
    bool _S1420 = _S1419 < (_S1412.p_diffuse);
    if(_S1420)
    {
        SampleBSDF _S1421 = diffuseSample(_S1419, n_i_16, _S1405, material_28, _S1412, _S1413.state);
        return _S1421;
    }
    bool _S1422 = _S1419 < (_S1412.p_diffuse + _S1412.p_toon);
    if(_S1422)
    {
        ToonProfile _S1423 = toonProfile(_S1402, n_i_16, material_28);
        SampleBSDF _S1424 = toonSample(n_i_16, _S1423, _S1412, _S1413.state);
        return _S1424;
    }
    float _S1425 = vndfPDF(_S1402, facets_5.h, n_i_16, _S1405, _S1407, _S1408, _S1412.v_dot_h);
    bool _S1426 = (_S1419 - _S1412.p_toon) < (_S1412.p_diffuse + _S1412.p_refract);
    if(_S1426)
    {
        SampleBSDF _S1427 = refractSample(facets_5.h, n_i_16, _S1407, _S1408, material_28, _S1412, _S1425, eta_i_8, eta_o_7, _S1413.state);
        return _S1427;
    }
    SampleBSDF _S1428 = reflectSample(in_dir_11, facets_5.h, n_i_16, _S1407, _S1408, _S1412, _S1425, _S1413.state);
    return _S1428;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_12, float3  out_dir_2, float3  n_13, float eta_i_9, float eta_o_8)
{
    float3  _S1429 = negate_0(in_dir_12);
    float3  _S1430 = negate_0(make_float3 (eta_i_9) * _S1429 + make_float3 (eta_o_8) * out_dir_2);
    float3  _S1431 = ((((_S1430)) * make_float3(rnorm3df(((_S1430)).x, ((_S1430)).y, ((_S1430)).z))));
    float _S1432 = sign_0(dot_0(n_13, _S1429));
    float _S1433 = sign_0(dot_0(_S1430, n_13 * make_float3 (_S1432)));
    return _S1431 * make_float3 (_S1433);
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
    bool _S1434;
    bool _S1435;
    bool _S1436;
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
    int _S1437;
    Shift ended_0;
    float density_4;
    float spread_2;
    float width_4;
    float sky_pdf_2;
    uint b_8;
    float spread_3;
    float width_5;
    float3  _S1438 = make_float3 (0.0f);
    Shift _S1439 = Shift_x24init_0(_S1438, 0.0f);
    uint _S1440 = r_8->path;
    uint _S1441 = extractBits_0(r_8->path, 0U, 5U);
    uint _S1442 = extractBits_0(_S1440, 5U, 5U);
    uint _S1443 = extractBits_0(_S1440, 10U, 2U);
    uint _S1444 = extractBits_0(_S1440, 12U, 3U);
    bool passes_0;
    if(replay_2)
    {
        bool _S1445 = _S1444 == 4U;
        uint _S1446 = _slang_select(_S1445, 1U,0U);
        uint _S1447 = _S1441 + _S1446;
        uint _S1448 = (fcptMaxBounces());
        bool _S1449 = _S1444 == 1U;
        if(_S1449)
        {
            passes_0 = true;
        }
        else
        {
            passes_0 = _S1444 == 2U;
        }
        uint _S1450 = _slang_select(passes_0, 1U,0U);
        passes_0 = _S1447 > (_S1448 + _S1450);
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        return _S1439;
    }
    uint _S1451 = _S1442 - 1U;
    bool _S1452 = _S1444 == 3U;
    uint _S1453 = _slang_select(_S1452, 1U,0U);
    uint _S1454 = _S1441 + _S1453;
    bool _S1455 = _S1443 == 0U;
    uint _S1456 = _slang_select(_S1455, _S1454,_S1451);
    FKHit _S1457 = (fcptReservoirHit((*r_8)));
    float3  _S1458 = dom_8->x0;
    float3  _S1459 = dom_8->x1 - dom_8->x0;
    float3  _S1460 = ((((_S1459)) * make_float3(rnorm3df(((_S1459)).x, ((_S1459)).y, ((_S1459)).z))));
    FKRay _S1461 = Ray_x24init_0(dom_8->x1, _S1460);
    FKRay ray_3 = _S1461;
    FKHit hit_4 = dom_8->hit;
    float3  scatter_in_0 = _S1438;
    float3  throughput_4 = make_float3 (1.0f);
    float3  weight_2 = throughput_4;
    float3  glowed_0 = _S1438;
    float3  extinction_in_0 = _S1438;
    float g_in_0 = 0.0f;
    uint filling_2 = 4294967295U;
    float _S1462 = dom_8->spread;
    float _S1463 = dom_8->width;
    float _S1464 = length_0(_S1459);
    NEEVertex _S1465 = NEEVertex_x24init_0(true, 0.0f, _S1438, _S1438, _S1438);
    NEEVertex nee_vertex_1 = _S1465;
    Vertex _S1466 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    Vertex prev_1 = _S1466;
    Reservoir _S1467 = (Reservoir{});
    Reservoir chain_1 = _S1467;
    uint _S1468 = r_8->seed;
    (&chain_1)->seed = r_8->seed;
    uint _S1469 = extractBits_0(_S1440, 24U, 8U);
    uint _S1470 = insertBits_0(0U, _S1469, 24U, 8U);
    (&chain_1)->path = _S1470;
    (&ray_3)->origin = _S1458;
    (&hit_4)->distance = _S1464;
    FKMedium _S1471 = (fcptCameraMedium(((&ray_3)->unit_direction), ((&hit_4)->distance), (&filling_2)));
    uint _S1472 = filling_2;
    bool _S1473 = (fcptVaryingUsed());
    uint _S1474 = _slang_select(_S1473, _S1472,4294967295U);
    filling_2 = _S1474;
    scatter_in_0 = _S1471.scatter;
    extinction_in_0 = _S1471.extinction;
    g_in_0 = _S1471.g;
    Reservoir _S1475 = chain_1;
    uint _S1476 = filling_2;
    for(;;)
    {
        bool _S1477 = (fcptVaryingUsed());
        if(_S1477)
        {
            passes_0 = _S1476 != 4294967295U;
        }
        else
        {
            passes_0 = false;
        }
        if(passes_0)
        {
            float _S1478 = (fcptMajorant((_S1476)));
            turned_1 = _S1478 > 0.0f;
        }
        else
        {
            turned_1 = any_1(scatter_in_0 > make_float3 (0.0f));
        }
        if(replay_2)
        {
            is_inside_5 = 4294967295U == _S1456;
        }
        else
        {
            is_inside_5 = false;
        }
        if(is_inside_5)
        {
            is_inside_5 = _S1443 == 1U;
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
            ended_0 = _S1439;
            sky_pdf_1 = 0.0f;
            spread_1 = _S1462;
            width_3 = _S1463;
            density_3 = 1.0f;
            throughput_3 = throughput_4;
            b_7 = 4294967295U;
            passes_0 = true;
            break;
        }
        bool _S1479 = (&prev_1)->rough;
        if(_S1479)
        {
            is_inside_5 = !turned_1;
        }
        else
        {
            is_inside_5 = false;
        }
        (&prev_1)->rough = is_inside_5;
        uint _S1480 = stream(_S1468, 384U);
        uint tracking_0 = _S1480;
        weight_2 = throughput_4;
        glowed_0 = _S1438;
        b_7 = 4294967295U;
        spectral_weight_1 = throughput_4;
        density_3 = 1.0f;
        spread_1 = _S1462;
        width_3 = _S1463;
        sky_pdf_1 = 0.0f;
        for(;;)
        {
            if(((&hit_4)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S1437 = int(1);
                break;
            }
            float _S1481 = (&hit_4)->distance;
            if(passes_0)
            {
                float3  _S1482 = (&ray_3)->origin;
                float3  _S1483 = (&ray_3)->unit_direction;
                float _S1484 = (&hit_4)->distance;
                bool _S1485 = b_7 == 4294967295U;
                uint _S1486 = _slang_select(_S1485, 0U,b_7);
                uint _S1487 = (&prev_1)->lobe;
                uint _S1488 = _slang_select(_S1485, 3U,_S1487);
                float _S1489 = (fcptTrackMedium((_S1476), (_S1482), (_S1483), (_S1484), (&tracking_0), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1486), (_S1488), (_S1485)));
                wavelength_9 = _S1489;
            }
            else
            {
                if(turned_1)
                {
                    uint _S1490 = noiseAddress(_S1468, b_7);
                    Random _S1491 = draw(_S1490, 10U);
                    float _S1492 = 3.0f * _S1491.value;
                    uint _S1493 = (U32_min((uint(_S1492)), (2U)));
                    float _S1494 = - (F32_log((1.0f - (_S1492 - float(_S1493))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S1493);
                    wavelength_9 = _S1494;
                }
                else
                {
                    wavelength_9 = _S1481;
                }
            }
            bool _S1495 = !(wavelength_9 < ((&hit_4)->distance));
            if(_S1495)
            {
                _S1437 = int(1);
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
                uint _S1496 = b_7 + 1U;
                uint _S1497 = (fcptMaxBounces());
                viewed_0 = _S1496 <= _S1497;
            }
            else
            {
                viewed_0 = false;
            }
            if(viewed_0)
            {
                float3  _S1498 = pathColor(spectral_weight_1 * glowed_0, throughput_4, 0.0f);
                float3  _S1499 = _S1498 / make_float3 (density_3);
                float3  _S1500 = sel_8->glow + _S1499;
                sel_8->glow = _S1500;
            }
            else
            {
            }
            glowed_0 = _S1438;
            uint b_9 = b_7 + 1U;
            uint _S1501 = (fcptMaxBounces());
            bool _S1502 = b_9 > _S1501;
            if(_S1502)
            {
                _S1437 = int(0);
                ended_0 = _S1439;
                wavelength_9 = spread_1;
                threshold_0 = width_3;
                throughput_3 = spectral_weight_1;
                layer_1 = b_9;
                break;
            }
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
            uint _S1508 = stream(_S1468, b_9 + 320U);
            tracking_0 = _S1508;
            weight_2 = throughput_4;
            float width_6 = width_3 + spread_1 * wavelength_9;
            float _S1509 = spread_1 + 3.14159274101257324f;
            bool _S1510 = !replay_2;
            if(_S1510)
            {
                _S1434 = true;
            }
            else
            {
                bool _S1511 = b_9 == _S1456;
                if(_S1511)
                {
                    _S1434 = _S1504;
                }
                else
                {
                    _S1434 = false;
                }
            }
            if(_S1434)
            {
                float3  _S1512 = (&ray_3)->origin;
                float3  _S1513 = (&ray_3)->unit_direction;
                float3  _S1514 = (&ray_3)->unit_direction;
                uint _S1515 = noiseAddress(_S1468, b_9);
                float3  _S1516 = extinction_in_0;
                float3  _S1517 = extinction_in_0;
                uint2  _S1518 = make_uint2 (_S1476);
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
                    _S1435 = (_S1525.density) > 0.0f;
                }
                else
                {
                    _S1435 = false;
                }
                float _S1529 = _slang_select(_S1435, _S1526,0.0f);
                float3  _S1530 = throughput_3 * _S1525.radiance;
                float _S1531 = powerHeuristic(_S1525.density, _S1529);
                float3  _S1532 = pathColor(_S1530 * make_float3 (_S1526 * _S1531), throughput_4, 0.0f);
                chain_throughput_1 = _S1532;
            }
            else
            {
                chain_throughput_1 = _S1438;
            }
            if(replay_2)
            {
                _S1435 = b_9 == _S1456;
            }
            else
            {
                _S1435 = false;
            }
            if(_S1435)
            {
                bool _S1533 = _S1443 == 2U;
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
                    _S1437 = int(0);
                    ended_0 = _S1535;
                    wavelength_9 = _S1509;
                    threshold_0 = width_6;
                    layer_1 = b_9;
                    break;
                }
                _S1437 = int(0);
                ended_0 = _S1439;
                wavelength_9 = _S1509;
                threshold_0 = width_6;
                layer_1 = b_9;
                break;
            }
            if(replay_2)
            {
                uint _S1536 = (fcptMaxBounces());
                _S1436 = b_9 >= _S1536;
            }
            else
            {
                _S1436 = false;
            }
            if(_S1436)
            {
                _S1437 = int(0);
                ended_0 = _S1439;
                wavelength_9 = _S1509;
                threshold_0 = width_6;
                layer_1 = b_9;
                break;
            }
            if(_S1510)
            {
                Reservoir candidate_4 = _S1475;
                uint _S1537 = extractBits_0(_S1475.path, 24U, 8U);
                uint _S1538 = insertBits_0(0U, _S1537, 24U, 8U);
                uint _S1539 = extractBits_0(_S1475.path, 10U, 2U);
                bool _S1540 = _S1539 == 1U;
                if(_S1540)
                {
                    float3  _S1541 = safeDivide(chain_throughput_1, _S1438);
                    (&candidate_4)->radiance = _S1541;
                }
                else
                {
                    uint _S1542 = insertBits_0(_S1538, b_9 + 1U, 5U, 5U);
                    uint _S1543 = insertBits_0(_S1542, 2U, 10U, 2U);
                    (&candidate_4)->path = _S1543;
                }
                Reservoir _S1544 = withEnd(candidate_4, 0U, b_9, chain_throughput_1);
                offer(sel_8, _S1544, chain_throughput_1 * make_float3 (scale_4) / make_float3 (density_3));
                float _S1545 = survivalProbability(abs_0(throughput_3), density_3);
                uint _S1546 = (fcptMaxBounces());
                bool _S1547 = b_9 >= _S1546;
                if(_S1547)
                {
                    scatter_2 = true;
                }
                else
                {
                    bool _S1548 = _S1545 < 1.0f;
                    if(_S1548)
                    {
                        uint _S1549 = noiseAddress(_S1468, b_9);
                        Random _S1550 = draw(_S1549, 8U);
                        scatter_2 = _S1545 < (_S1550.value);
                    }
                    else
                    {
                        scatter_2 = false;
                    }
                }
                if(scatter_2)
                {
                    _S1437 = int(0);
                    ended_0 = _S1439;
                    wavelength_9 = _S1509;
                    threshold_0 = width_6;
                    layer_1 = b_9;
                    break;
                }
                float _S1551 = density_3 * _S1545;
                density_3 = _S1551;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S1552 = noiseAddress(_S1468, b_9);
            float3  _S1553 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S1552, &phase_pdf_0);
            (&ray_3)->unit_direction = _S1553;
            NEEVertex _S1554 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_3)->origin, _S1438, (&ray_3)->origin);
            nee_vertex_1 = _S1554;
            Vertex _S1555 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_1 = _S1555;
            float _S1556 = (&prev_1)->pdf;
            FKRay _S1557 = ray_3;
            FKHit _S1558 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S1559 = (fcptTraverseInstanceBVH((_S1557), (true), (4.294967296e+09f), (false), (_S1558), (false)));
            hit_4 = _S1559;
            b_7 = b_9;
            spectral_weight_1 = throughput_3;
            spread_1 = _S1509;
            width_3 = width_6;
            sky_pdf_1 = _S1556;
        }
        if(_S1437 != int(1))
        {
            spread_1 = wavelength_9;
            width_3 = threshold_0;
            b_7 = layer_1;
            passes_0 = true;
            break;
        }
        ended_0 = _S1439;
        throughput_3 = spectral_weight_1;
        passes_0 = false;
        break;
    }
    if(passes_0)
    {
        return ended_0;
    }
    bool _S1560 = b_7 == 4294967295U;
    bool _S1561 = ((&hit_4)->instance_index) == 4294967295U;
    if(_S1561)
    {
        Reservoir _S1562 = chain_1;
        FKRay _S1563 = ray_3;
        Vertex _S1564 = prev_1;
        NEEVertex _S1565 = nee_vertex_1;
        Shift _S1566 = escape_0(r_8, replay_2, _S1456, _S1443, _S1441, _S1444, scale_4, _S1470, &_S1562, _S1438, b_7, &_S1563, throughput_3, density_3, &_S1564, &_S1565, sky_pdf_1, throughput_4, 0.0f, sel_8);
        return _S1566;
    }
    FKHit _S1567 = hit_4;
    uint _S1568 = filling_2;
    float3  _S1569 = scatter_in_0;
    float3  _S1570 = extinction_in_0;
    float3  _S1571 = weight_2;
    float3  _S1572 = glowed_0;
    float3  _S1573 = (&ray_3)->origin + make_float3 (_S1567.distance) * (&ray_3)->unit_direction;
    (&ray_3)->origin = _S1573;
    bool _S1574 = (fcptVaryingUsed());
    if(_S1574)
    {
        passes_0 = _S1568 != 4294967295U;
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        bool _S1575 = !replay_2;
        if(_S1575)
        {
            float3  _S1576 = pathColor(throughput_3 * _S1572, throughput_4, 0.0f);
            float3  _S1577 = _S1576 / make_float3 (density_3);
            float3  _S1578 = sel_8->glow + _S1577;
            sel_8->glow = _S1578;
        }
        else
        {
        }
        float3  _S1579 = throughput_3 * _S1571;
        throughput_3 = _S1579;
    }
    else
    {
        bool _S1580 = any_1(_S1570 > _S1438);
        if(_S1580)
        {
            float3  _S1581 = flightWeight_0(_S1569, _S1570, _S1567.distance, false);
            float3  _S1582 = throughput_3 * _S1581;
            throughput_3 = _S1582;
        }
        else
        {
        }
    }
    float width_7 = width_3 + spread_1 * _S1567.distance;
    uint _S1583 = b_7 + 1U;
    b_7 = _S1583;
    layer_1 = 0U;
    width_3 = width_7;
    passes_0 = false;
    wavelength_9 = 0.0f;
    threshold_0 = 0.0f;
    turned_1 = false;
    is_inside_5 = false;
    spectral_weight_1 = throughput_4;
    chain_throughput_1 = _S1438;
    float3  reconnection_0 = _S1438;
    viewed_0 = _S1560;
    for(;;)
    {
        bool _S1584 = ((&hit_4)->is_point_light) == 1U;
        if(replay_2)
        {
            _S1434 = _S1443 == 1U;
        }
        else
        {
            _S1434 = false;
        }
        if(_S1434)
        {
            _S1435 = b_7 == _S1442;
        }
        else
        {
            _S1435 = false;
        }
        if(_S1435)
        {
            bool _S1585 = ((&hit_4)->instance_index) != (_S1457.instance_index);
            if(_S1585)
            {
                _S1436 = true;
            }
            else
            {
                _S1436 = ((&hit_4)->triangle_index) != (_S1457.triangle_index);
            }
        }
        else
        {
            _S1436 = false;
        }
        if(_S1436)
        {
            return _S1439;
        }
        FKMedium _S1586 = Medium_x24init_0(_S1438, _S1438, 0.0f);
        BSDFMaterial _S1587 = Material_x24init_0(_S1438, _S1438, 0.0f, 0.0f, 0.0f, 0.0f, _S1438, throughput_4, 1.0f, _S1438, _S1438, 0.5f, 0.0f, 0.0f, _S1438, 0.0f, _S1438, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, throughput_4, _S1438);
        FKMedium _S1588 = _S1586;
        FKSurface _S1589 = Surface_x24init_0(_S1438, _S1438, 0.0f, &_S1587, false, 0U, 1.0f, false, &_S1588, 4294967295U, _S1438);
        FKSurface surface_11 = _S1589;
        bool _S1590 = !_S1584;
        bool is_inside_6;
        float3  throughput_5;
        float3  front_n_0;
        float geometry_density_0;
        if(_S1590)
        {
            uint _S1591 = noiseAddress(_S1468, b_7);
            uint _S1592 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            FKSurface _S1593 = (fcptSurfaceAtPath((hit_4), ((&ray_3)->origin), (_S1591), (width_3), (layer_1), (b_7), (_S1592), ((&ray_3)->unit_direction)));
            surface_11 = _S1593;
            float3  _S1594 = (&(&surface_11)->material)->emissive;
            float3  _S1595 = _slang_select(passes_0, _S1438,_S1594);
            (&(&surface_11)->material)->emissive = _S1595;
            uint _S1596 = noiseAddress(_S1468, b_7);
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
            bool _S1617 = b_7 == _S1583;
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
            front_n_0 = _S1438;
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
            uint _S1628 = stream(_S1468, 512U);
            Random _S1629 = pcg(_S1628);
            uint _S1630 = extractBits_0(_S1440, 25U, 7U);
            float _S1631 = (float(_S1630) + _S1629.value) / 128.0f;
            uint _S1632 = extractBits_0(_S1440, 24U, 1U);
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
            facets_6 = Facets_x24init_0(_S1438, _S1438);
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
            _S1655 = b_7 <= _S1656;
        }
        else
        {
            _S1655 = false;
        }
        bool _S1657;
        if(_S1655)
        {
            bool _S1658 = neeDecision(_S1644, _S1622, _S1653.x, _S1653.y);
            _S1657 = _S1658;
        }
        else
        {
            _S1657 = false;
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
            nee_0 = _S1657;
        }
        float3  _S1660 = emitted_0(_S1644.emissive, (&ray_3)->unit_direction, front_n_0);
        float3  emission_0;
        if(_S1584)
        {
            float3  _S1661 = (fcptCalculatePointLightContrib(((&hit_4)->instance_index)));
            emission_0 = _S1661;
        }
        else
        {
            emission_0 = _S1660;
        }
        bool _S1662 = !replay_2;
        bool _S1663;
        if(_S1662)
        {
            _S1663 = true;
        }
        else
        {
            _S1663 = b_7 >= _S1456;
        }
        bool _S1664;
        if(_S1663)
        {
            float _S1665 = rgb_to_greyscale(emission_0);
            _S1664 = _S1665 > 0.0f;
        }
        else
        {
            _S1664 = false;
        }
        float3  emission_1;
        if(_S1664)
        {
            NEEVertex _S1666 = nee_vertex_1;
            FKHit _S1667 = hit_4;
            float _S1668 = emissionWeight_0(&_S1666, &_S1667, (&ray_3)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1668);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1669;
        if(replay_2)
        {
            _S1669 = _S1443 == 1U;
        }
        else
        {
            _S1669 = false;
        }
        bool _S1670;
        if(_S1669)
        {
            _S1670 = b_7 > _S1442;
        }
        else
        {
            _S1670 = false;
        }
        bool _S1671;
        if(_S1670)
        {
            _S1671 = b_7 == _S1441;
        }
        else
        {
            _S1671 = false;
        }
        bool _S1672;
        if(_S1671)
        {
            bool _S1673 = _S1444 == 1U;
            if(_S1673)
            {
                _S1672 = true;
            }
            else
            {
                _S1672 = _S1444 == 2U;
            }
        }
        else
        {
            _S1672 = false;
        }
        if(_S1672)
        {
            bool _S1674 = _S1584 != (_S1444 == 2U);
            if(_S1674)
            {
                return _S1439;
            }
            float3  _S1675 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_9);
            return Shift_x24init_0(_S1675 / make_float3 (r_8->jac), density_3 / r_8->jac);
        }
        uint _S1676 = extractBits_0((&chain_1)->path, 10U, 2U);
        bool _S1677 = _S1676 == 1U;
        Reservoir here_0 = chain_1;
        uint _S1678 = insertBits_0(_S1470, b_7, 5U, 5U);
        uint _S1679 = insertBits_0(_S1678, 1U, 10U, 2U);
        uint _S1680 = insertBits_0(_S1679, (&prev_1)->lobe, 15U, 3U);
        bool _S1681 = (&prev_1)->inside;
        uint _S1682 = _slang_select(_S1681, 1U,0U);
        uint _S1683 = insertBits_0(_S1680, _S1682, 22U, 1U);
        (&here_0)->path = _S1683;
        uint _S1684 = (&here_0)->path;
        bool _S1685 = wavelength_9 > 0.0f;
        uint _S1686 = _slang_select(_S1685, 1U,0U);
        uint _S1687 = insertBits_0(_S1684, _S1686, 23U, 1U);
        (&here_0)->path = _S1687;
        float _S1688 = (&prev_1)->pdf * geometry_density_0;
        (&here_0)->jac = _S1688;
        fcptWithReservoirHit((&here_0), (&hit_4));
        bool _S1689;
        if(replay_2)
        {
            _S1689 = _S1443 == 1U;
        }
        else
        {
            _S1689 = false;
        }
        bool _S1690;
        if(_S1689)
        {
            _S1690 = b_7 == _S1442;
        }
        else
        {
            _S1690 = false;
        }
        bool _S1691 = b_7 == _S1456;
        bool _S1692;
        if(_S1691)
        {
            bool _S1693 = !scatter_2;
            if(_S1693)
            {
                _S1692 = true;
            }
            else
            {
                bool _S1694 = _S1443 != 1U;
                if(_S1694)
                {
                    _S1692 = _S1443 != 3U;
                }
                else
                {
                    _S1692 = false;
                }
            }
        }
        else
        {
            _S1692 = false;
        }
        bool _S1695;
        if(_S1692)
        {
            _S1695 = _S1443 == 2U;
        }
        else
        {
            _S1695 = false;
        }
        bool _S1696;
        if(_S1695)
        {
            _S1696 = !_S1621;
        }
        else
        {
            _S1696 = false;
        }
        bool _S1697;
        if(_S1696)
        {
            _S1697 = _S1444 != 4U;
        }
        else
        {
            _S1697 = false;
        }
        bool _S1698 = _S1442 == _S1441;
        bool _S1699;
        if(_S1698)
        {
            _S1699 = _S1444 == 0U;
        }
        else
        {
            _S1699 = false;
        }
        bool _S1700;
        if(_S1699)
        {
            _S1700 = ((&hit_4)->instance_index) == (_S1457.instance_index);
        }
        else
        {
            _S1700 = false;
        }
        bool _S1701;
        if(_S1700)
        {
            _S1701 = ((&hit_4)->triangle_index) == (_S1457.triangle_index);
        }
        else
        {
            _S1701 = false;
        }
        bool _S1702;
        if(_S1701)
        {
            _S1702 = _S1621;
        }
        else
        {
            _S1702 = false;
        }
        bool _S1703 = _slang_select(_S1690, _S1702,_S1697);
        bool _S1704;
        if(nee_0)
        {
            _S1704 = _slang_select(replay_2, _S1703,scatter_2);
        }
        else
        {
            _S1704 = false;
        }
        TreeSample _S1705 = TreeSample_x24init_0(_S1438, _S1438, 0.0f, 0U);
        uint2  _S1706 = make_uint2 (0U);
        float2  _S1707 = make_float2 (0.0f);
        FKHit _S1708 = Hit_x24init_0(_S1707, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1709 = _S1708;
        ShadowContext _S1710 = ShadowContext_x24init_0(_S1438, _S1438, _S1706, _S1438, 0U, 0U, false, 0.0f, 0.0f, &_S1709, false);
        bool _S1711;
        if(nee_0)
        {
            _S1711 = _S1663;
        }
        else
        {
            _S1711 = false;
        }
        ShadowContext context_5;
        if(_S1711)
        {
            uint _S1712 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            FKMedium _S1713 = (fcptOutsideMedium((hit_4)));
            FKSurface _S1714 = surface_11;
            FKHit _S1715 = hit_4;
            FKMedium _S1716 = _S1713;
            ShadowContext _S1717 = shadowContext_0(&_S1714, turned_1, extinction_in_0, filling_2, (&ray_3)->unit_direction, b_7, _S1712, (&hit_4)->distance, width_3, &_S1715, _S1646, &_S1716);
            context_5 = _S1717;
        }
        else
        {
            context_5 = _S1710;
        }
        float3  throughput_7;
        float3  lit_0;
        TreeSample light_3;
        if(_S1704)
        {
            float3  _S1718 = (&ray_3)->origin;
            if(_S1646)
            {
                throughput_7 = _S1438;
            }
            else
            {
                throughput_7 = (&surface_11)->smooth_n;
            }
            uint _S1719 = noiseAddress(_S1468, b_7);
            ShadowContext _S1720 = context_5;
            TreeSample _S1721 = sampleLightTree_0(_S1718, throughput_7, (&surface_11)->geometry_n, (&surface_11)->geometry_offset, _S1650, _S1719, &_S1720);
            bool _S1722 = any_1((_S1721.radiance) != _S1438);
            if(_S1722)
            {
                if(_S1646)
                {
                    uint _S1723 = (fcptMaxBounces());
                    bool _S1724 = b_7 < _S1723;
                    FKSurface _S1725 = surface_11;
                    TreeSample _S1726 = _S1721;
                    float3  _S1727 = hairLight_0(&_S1725, (&ray_3)->unit_direction, &_S1726, _S1724);
                    lit_0 = _S1727;
                }
                else
                {
                    float _S1728 = _S1653.x;
                    float _S1729 = _S1653.y;
                    uint _S1730 = (fcptMaxBounces());
                    bool _S1731 = b_7 < _S1730;
                    TreeSample _S1732 = _S1721;
                    BSDFMaterial _S1733 = _S1644;
                    Facets _S1734 = facets_6;
                    float3  _S1735 = lightBSDF_0((&ray_3)->unit_direction, &_S1732, (&surface_11)->smooth_n, (&surface_11)->geometry_n, &_S1733, _S1728, _S1729, _S1731, &_S1734);
                    lit_0 = _S1735;
                }
            }
            else
            {
                lit_0 = _S1438;
            }
            light_3 = _S1721;
        }
        else
        {
            light_3 = _S1705;
            lit_0 = _S1438;
        }
        bool _S1736;
        bool viewed_1;
        bool refracted_7;
        bool wrong_side_0;
        bool _S1737;
        float density_5;
        if(_S1690)
        {
            bool _S1738 = !_S1621;
            if(_S1738)
            {
                return _S1439;
            }
            uint _S1739 = extractBits_0(_S1440, 23U, 1U);
            bool _S1740 = _S1685 != (_S1739 == 1U);
            if(_S1740)
            {
                return _S1439;
            }
            float3  throughput_8 = throughput_6 * make_float3 (geometry_density_0);
            float density_6 = density_3 * geometry_density_0;
            if(_S1698)
            {
                _S1736 = _S1444 == 1U;
            }
            else
            {
                _S1736 = false;
            }
            if(_S1736)
            {
                float3  _S1741 = pathColor(throughput_8 * emission_1, spectral_weight_1, wavelength_9);
                return Shift_x24init_0(_S1741 / make_float3 (r_8->jac), density_6 / r_8->jac);
            }
            if(_S1698)
            {
                viewed_1 = _S1444 == 0U;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                bool _S1742 = !nee_0;
                if(_S1742)
                {
                    passes_0 = true;
                }
                else
                {
                    float _S1743 = rgb_to_greyscale(light_3.radiance);
                    passes_0 = !(_S1743 > 0.0f);
                }
                if(passes_0)
                {
                    return _S1439;
                }
                float3  _S1744 = pathColor(throughput_8 * lit_0, spectral_weight_1, wavelength_9);
                return Shift_x24init_0(_S1744 / make_float3 (r_8->jac), density_6 / r_8->jac);
            }
            if(_S1698)
            {
                refracted_7 = _S1444 == 4U;
            }
            else
            {
                refracted_7 = false;
            }
            if(refracted_7)
            {
                bool _S1745 = !nee_0;
                if(_S1745)
                {
                    return _S1439;
                }
                if(_S1646)
                {
                    Facets _S1746 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, _S1644, (&surface_11)->random_state);
                    facets_6 = _S1746;
                }
                bool _S1747 = (fcptWorldReadsPath());
                if(_S1747)
                {
                    float3  _S1748 = r_8->dir;
                    float _S1749 = environmentPdf_0(r_8->dir);
                    FKSurface _S1750 = surface_11;
                    BSDFMaterial _S1751 = _S1644;
                    Facets _S1752 = facets_6;
                    FixedArray<float3 , 6>  terms_4;
                    FixedArray<float, 6>  pdfs_6;
                    float3  _S1753 = skyLobes_0((&ray_3)->unit_direction, _S1748, &_S1750, &_S1751, _S1653, is_inside_6, &_S1752, _S1749, &terms_4, &pdfs_6);
                    uint _S1754 = b_7 + 1U;
                    FixedArray<float3 , 6>  _S1755 = terms_4;
                    FixedArray<float, 6>  _S1756 = pdfs_6;
                    float3  _S1757 = skyColor_0(_S1748, &_S1755, &_S1756, _S1754);
                    float3  _S1758 = pathColor(throughput_8 * (_S1757 * r_8->radiance), spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1758 / make_float3 (r_8->jac), density_6 / r_8->jac);
                }
                float _S1759 = environmentPdf_0(r_8->dir);
                float3  _S1760 = skyBSDF((&ray_3)->unit_direction, r_8->dir, surface_11, _S1644, _S1653, is_inside_6, facets_6, _S1759);
                float3  _S1761 = pathColor(throughput_8 * _S1760 * r_8->radiance, spectral_weight_1, wavelength_9);
                return Shift_x24init_0(_S1761 / make_float3 (r_8->jac), density_6 / r_8->jac);
            }
            uint _S1762 = extractBits_0(_S1440, 21U, 1U);
            bool _S1763 = nee_0 != (_S1762 == 1U);
            if(_S1763)
            {
                return _S1439;
            }
            throughput_7 = throughput_8;
            density_5 = density_6;
        }
        else
        {
            if(replay_2)
            {
                _S1736 = _S1691;
            }
            else
            {
                _S1736 = false;
            }
            if(_S1736)
            {
                bool _S1764 = !scatter_2;
                if(_S1764)
                {
                    viewed_1 = true;
                }
                else
                {
                    bool _S1765 = _S1443 != 1U;
                    if(_S1765)
                    {
                        viewed_1 = _S1443 != 3U;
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
                bool _S1766 = _S1443 == 2U;
                if(_S1766)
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
                    passes_0 = _S1444 == 4U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    if(_S1646)
                    {
                        return _S1439;
                    }
                    uint _S1767 = noiseAddress(_S1468, b_7);
                    FKRay _S1768 = ray_3;
                    FKSurface _S1769 = surface_11;
                    Facets _S1770 = facets_6;
                    ShadowContext _S1771 = context_5;
                    SkySample _S1772 = sampleSky_0(&_S1768, &_S1769, wavelength_9, _S1653, is_inside_6, _S1767, &_S1770, &_S1771);
                    float3  _S1773 = pathColor(throughput_6 * _S1772.color, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1773, 1.0f);
                }
                if(_S1766)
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
                    float _S1774 = rgb_to_greyscale(light_3.radiance);
                    bool _S1775 = !(_S1774 > 0.0f);
                    if(_S1775)
                    {
                        return _S1439;
                    }
                    float3  _S1776 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1776, 1.0f);
                }
                if(_S1455)
                {
                    passes_0 = _S1444 == 2U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1584;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float3  _S1777 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1777, 1.0f);
                }
                if(_S1455)
                {
                    passes_0 = _S1444 == 1U;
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
                    float3  _S1778 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_9);
                    return Shift_x24init_0(_S1778, 1.0f);
                }
                return _S1439;
            }
            else
            {
                if(_S1662)
                {
                    refracted_7 = scatter_2;
                }
                else
                {
                    refracted_7 = false;
                }
                if(refracted_7)
                {
                    bool _S1779 = b_7 > 0U;
                    if(_S1779)
                    {
                        Reservoir candidate_5 = chain_1;
                        if(_S1677)
                        {
                            float3  _S1780 = safeDivide(throughput_6 * emission_1, chain_throughput_1);
                            (&candidate_5)->radiance = _S1780;
                        }
                        else
                        {
                            if(_S1621)
                            {
                                candidate_5 = here_0;
                            }
                        }
                        float3  _S1781 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_9);
                        Reservoir _S1782 = withEnd(candidate_5, 1U, b_7, _S1781);
                        offer(sel_8, _S1782, _S1781 * make_float3 (scale_4) / make_float3 (density_3));
                    }
                    else
                    {
                        float3  _S1783 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_9);
                        float3  _S1784 = sel_8->glow + _S1783;
                        sel_8->glow = _S1784;
                    }
                    if(nee_0)
                    {
                        float3  _S1785 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_9);
                        Reservoir candidate_6 = chain_1;
                        if(_S1677)
                        {
                            float3  _S1786 = safeDivide(_S1785, chain_throughput_1);
                            (&candidate_6)->radiance = _S1786;
                        }
                        else
                        {
                            if(_S1621)
                            {
                                candidate_6 = here_0;
                                uint _S1787 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S1787;
                                (&candidate_6)->dir = light_3.dir;
                                (&candidate_6)->radiance = light_3.radiance;
                            }
                            else
                            {
                                uint _S1788 = insertBits_0(_S1470, b_7 + 1U, 5U, 5U);
                                uint _S1789 = insertBits_0(_S1788, 2U, 10U, 2U);
                                (&candidate_6)->path = _S1789;
                            }
                        }
                        Reservoir _S1790 = withEnd(candidate_6, 0U, b_7, _S1785);
                        offer(sel_8, _S1790, _S1785 * make_float3 (scale_4) / make_float3 (density_3));
                    }
                    if(nee_0)
                    {
                        if(_S1646)
                        {
                            wrong_side_0 = false;
                        }
                        else
                        {
                            bool _S1791 = environmentMapped_0();
                            wrong_side_0 = _S1791;
                        }
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        uint _S1792 = (fcptMaxBounces());
                        _S1737 = b_7 < _S1792;
                    }
                    else
                    {
                        _S1737 = false;
                    }
                    if(_S1737)
                    {
                        uint _S1793 = noiseAddress(_S1468, b_7);
                        FKRay _S1794 = ray_3;
                        FKSurface _S1795 = surface_11;
                        Facets _S1796 = facets_6;
                        ShadowContext _S1797 = context_5;
                        SkySample _S1798 = sampleSky_0(&_S1794, &_S1795, wavelength_9, _S1653, is_inside_6, _S1793, &_S1796, &_S1797);
                        float3  _S1799 = pathColor(throughput_6 * _S1798.color, spectral_weight_1, wavelength_9);
                        Reservoir candidate_7 = chain_1;
                        if(_S1677)
                        {
                            float3  _S1800 = safeDivide(_S1799, chain_throughput_1);
                            (&candidate_7)->radiance = _S1800;
                        }
                        else
                        {
                            if(_S1621)
                            {
                                candidate_7 = here_0;
                                uint _S1801 = insertBits_0((&candidate_7)->path, 1U, 21U, 1U);
                                (&candidate_7)->path = _S1801;
                                (&candidate_7)->dir = _S1798.dir;
                                (&candidate_7)->radiance = _S1798.radiance;
                            }
                            else
                            {
                                uint _S1802 = insertBits_0(_S1470, b_7 + 1U, 5U, 5U);
                                uint _S1803 = insertBits_0(_S1802, 2U, 10U, 2U);
                                (&candidate_7)->path = _S1803;
                            }
                        }
                        Reservoir _S1804 = withEnd(candidate_7, 4U, b_7, _S1799);
                        offer(sel_8, _S1804, _S1799 * make_float3 (scale_4) / make_float3 (density_3));
                    }
                }
            }
            throughput_7 = throughput_6;
            density_5 = density_3;
        }
        if(scatter_2)
        {
            uint _S1805 = (fcptMaxBounces());
            _S1736 = b_7 <= _S1805;
        }
        else
        {
            _S1736 = false;
        }
        bool _S1806;
        bool _S1807;
        bool _S1808;
        bool _S1809;
        bool straight_0;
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
        bool _S1823;
        bool _S1824;
        bool _S1825;
        bool _S1826;
        uint b_10;
        float3  throughput_9;
        float3  f_11;
        float3  throughput_10;
        float3  throughput_11;
        float density_7;
        float sky_pdf_3;
        float spread_4;
        if(_S1736)
        {
            if(replay_2)
            {
                viewed_1 = _S1691;
            }
            else
            {
                viewed_1 = false;
            }
            uint _S1827 = extractBits_0(_S1440, 15U, 3U);
            uint _S1828 = extractBits_0(_S1440, 18U, 3U);
            uint _S1829 = _slang_select(_S1690, _S1828,_S1827);
            float3  _S1830 = r_8->dir;
            bool refracted_8 = _S1829 == 1U;
            SampleBSDF _S1831 = SampleBSDF_x24init_0(_S1438, _S1438, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_5 = _S1831;
            if(viewed_1)
            {
                uint _S1832 = extractBits_0(_S1440, 22U, 1U);
                bool _S1833 = is_inside_6 != (_S1832 == 1U);
                if(_S1833)
                {
                    return _S1439;
                }
                bool _S1834 = _S1443 == 1U;
                if(_S1834)
                {
                    float3  _S1835 = (fcptHitPosition((_S1457)));
                    throughput_9 = _S1835;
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
                    BSDFMaterial _S1836 = _S1644;
                    bool _S1837 = isTranslucent_0(&_S1836);
                    if(_S1837)
                    {
                        refracted_7 = _S1829 == 0U;
                    }
                    else
                    {
                        refracted_7 = false;
                    }
                    if(refracted_7)
                    {
                        float3  _S1838 = (&surface_11)->smooth_n;
                        float3  _S1839 = throughput_9 - (&ray_3)->origin;
                        float3  _S1840 = _slang_select(_S1834, _S1839,_S1830);
                        wrong_side_0 = (dot_0(_S1838, _S1840) * _S1622) < 0.0f;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    refracted_7 = wrong_side_0;
                }
                if(_S1834)
                {
                    float3  _S1841 = (&ray_3)->origin;
                    float _S1842 = (&surface_11)->geometry_offset;
                    float3  _S1843 = (&surface_11)->smooth_n;
                    float3  _S1844 = - (&surface_11)->smooth_n;
                    bool _S1845 = is_inside_6 != refracted_7;
                    float3  _S1846 = _slang_select(_S1845, _S1844,_S1843);
                    float3  _S1847 = throughput_9 - (_S1841 + make_float3 (_S1842) * _S1846);
                    float3  _S1848 = ((((_S1847)) * make_float3(rnorm3df(((_S1847)).x, ((_S1847)).y, ((_S1847)).z))));
                    f_11 = _S1848;
                }
                else
                {
                    f_11 = _S1830;
                }
                if(_S1646)
                {
                    wrong_side_0 = false;
                }
                else
                {
                    bool _S1849 = wrongSide_0(is_inside_6, refracted_7, f_11, (&surface_11)->geometry_n);
                    wrong_side_0 = _S1849;
                }
                if(wrong_side_0)
                {
                    return _S1439;
                }
                float3  _S1850 = throughput_9;
                throughput_9 = f_11;
                b_10 = _S1829;
                wrong_side_0 = false;
                f_11 = _S1850;
            }
            else
            {
                bool _S1851 = !_S1690;
                if(_S1851)
                {
                    SampleBSDF bsdf_sampled_0;
                    SampleBSDF _S1852;
                    if(_S1646)
                    {
                        SampleBSDF _S1853 = (fcptSampleHair(((&surface_11)->hair), (_S1644.albedo), (_S1644.specular_tint), ((&ray_3)->unit_direction), ((&surface_11)->random_state)));
                        _S1852 = _S1853;
                    }
                    else
                    {
                        SampleBSDF _S1854 = sampleBSDF((&ray_3)->unit_direction, (&surface_11)->smooth_n, _S1644, _S1653.x, _S1653.y, facets_6, (&surface_11)->random_state, _S1707);
                        _S1852 = _S1854;
                    }
                    bsdf_sampled_0 = _S1852;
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
                            return _S1439;
                        }
                        break;
                    }
                    if(_S1646)
                    {
                        wrong_side_0 = false;
                    }
                    else
                    {
                        bool _S1855 = wrongSide_0(is_inside_6, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n);
                        wrong_side_0 = _S1855;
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
                        float _S1856 = _S1653.x;
                        float _S1857 = _S1653.y;
                        Facets _S1858 = drawFacets((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, _S1644, (&bsdf_sampled_0)->random_state);
                        SampleBSDF _S1859 = sampleBSDF((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, _S1644, _S1856, _S1857, _S1858, (&bsdf_sampled_0)->random_state, _S1707);
                        (&bsdf_sampled_0)->unit_direction = _S1859.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S1859.refracted;
                        (&bsdf_sampled_0)->throughput = _S1859.throughput;
                        (&bsdf_sampled_0)->lobe = _S1859.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S1860 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n)) * (&surface_11)->geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S1860;
                        }
                    }
                    uint _S1861 = (&bsdf_sampled_0)->lobe;
                    float3  _S1862 = (&bsdf_sampled_0)->unit_direction;
                    bool _S1863 = (&bsdf_sampled_0)->refracted;
                    lobe_5 = bsdf_sampled_0;
                    float _S1864 = (&bsdf_sampled_0)->pdf;
                    float _S1865 = _slang_select(wrong_side_0, 0.0f,_S1864);
                    (&lobe_5)->pdf = _S1865;
                    throughput_9 = _S1862;
                    b_10 = _S1861;
                    refracted_7 = _S1863;
                }
                else
                {
                    throughput_9 = _S1830;
                    b_10 = _S1829;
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
                _S1737 = _S1690;
            }
            if(_S1737)
            {
                if(_S1646)
                {
                    SampleBSDF _S1866 = (fcptConnectHair(((&surface_11)->hair), (_S1644.albedo), (_S1644.specular_tint), ((&ray_3)->unit_direction), (throughput_9)));
                    lobe_5 = _S1866;
                }
                else
                {
                    float3  _S1867 = (&ray_3)->unit_direction;
                    float3  _S1868 = negate_0(_S1867);
                    float _S1869 = sign_0(_S1622);
                    float3  _S1870 = (&surface_11)->smooth_n * make_float3 (_S1869);
                    float _S1871 = dot_0(_S1870, throughput_9);
                    float _S1872 = _S1644.roughness;
                    float _S1873 = _S1872 * _S1872;
                    AnisotropicFrame _S1874 = anisotropicFrame(_S1644, _S1870);
                    SheenProfile _S1875 = sheenProfile(_S1868, _S1870, _S1644);
                    CoatFrame _S1876 = coatFrame(_S1644, _S1870);
                    float3  _S1877 = coatSeries(_S1876, _S1644);
                    float3  _S1878 = reflectedHalf(_S1867, throughput_9);
                    bool _S1879 = b_10 == 1U;
                    if(_S1879)
                    {
                        float3  _S1880 = refractedHalf(_S1867, throughput_9, (&surface_11)->smooth_n, _S1653.x, _S1653.y);
                        throughput_10 = _S1880;
                    }
                    else
                    {
                        throughput_10 = _S1878;
                    }
                    Facets _S1881 = facets_6;
                    float3  _S1882 = facets_6.coat_h;
                    bool _S1883 = (dot_0(_S1882, _S1882)) > 0.0f;
                    float3  _S1884 = _slang_select(_S1883, _S1878,_S1438);
                    float _S1885 = _S1653.x;
                    float _S1886 = _S1653.y;
                    Weights _S1887 = lobeWeights(_S1867, _S1868, _S1870, facets_6.h, _S1881.coat_h, throughput_10, _S1884, _S1874, _S1875, _S1876, _S1877, _S1644, _S1885, _S1886);
                    switch(b_10)
                    {
                    case 0U:
                        {
                            float _S1888 = diffusePDF(_S1871, (F32_abs((_S1622))), _S1644, _S1887);
                            float3  _S1889 = diffuseBSDF(throughput_9, _S1870, _S1644, _S1887);
                            density_7 = _S1888;
                            throughput_11 = _S1889;
                            break;
                        }
                    case 1U:
                        {
                            float _S1890 = dot_0(throughput_9, throughput_10);
                            float _S1891 = vndfPDF(_S1868, throughput_10, _S1870, (F32_abs((_S1622))), _S1873, _S1874, _S1887.v_dot_h);
                            float _S1892 = refractPDF(_S1890, _S1891, _S1887, _S1885, _S1886);
                            float _S1893 = maskingG1(throughput_9, _S1870, -1.0f, _S1873, _S1874);
                            float3  _S1894 = refractBSDF(_S1893, _S1644, _S1887);
                            density_7 = _S1892;
                            throughput_11 = _S1894;
                            break;
                        }
                    case 4U:
                        {
                            float _S1895 = sheenVelvetPDF(_S1871, (F32_abs((_S1622))), _S1887);
                            float3  _S1896 = sheenVelvetBSDF(throughput_9, _S1868, _S1878, _S1870, _S1644, _S1887);
                            density_7 = _S1895;
                            throughput_11 = _S1896;
                            break;
                        }
                    case 5U:
                        {
                            float _S1897 = coatPDF(_S1868, _S1884, _S1876, _S1887);
                            float3  _S1898 = coatBSDF(_S1887);
                            density_7 = _S1897;
                            throughput_11 = _S1898;
                            break;
                        }
                    case 6U:
                        {
                            ToonProfile _S1899 = toonProfile(_S1868, _S1870, _S1644);
                            float _S1900 = toonPDF(throughput_9, _S1870, _S1899, _S1887);
                            float3  _S1901 = toonBSDF(throughput_9, _S1870, _S1899, _S1887);
                            density_7 = _S1900;
                            throughput_11 = _S1901;
                            break;
                        }
                    default:
                        {
                            float _S1902 = vndfPDF(_S1868, throughput_10, _S1870, (F32_abs((_S1622))), _S1873, _S1874, _S1887.v_dot_h);
                            float _S1903 = reflectPDF(_S1902, _S1887);
                            float _S1904 = maskingG1(throughput_9, _S1870, 1.0f, _S1873, _S1874);
                            float3  _S1905 = reflectBSDF(_S1904, _S1887);
                            density_7 = _S1903;
                            throughput_11 = _S1905;
                            break;
                        }
                    }
                    bool _S1906 = density_7 > 0.0f;
                    if(_S1906)
                    {
                        SampleBSDF _S1907 = SampleBSDF_x24init_0(throughput_9, throughput_11, (&surface_11)->random_state, _S1879, b_10, density_7);
                        lobe_5 = _S1907;
                    }
                }
            }
            bool _S1908 = b_10 == 0U;
            if(_S1908)
            {
                _S1806 = true;
            }
            else
            {
                _S1806 = b_10 == 4U;
            }
            if(_S1806)
            {
                _S1807 = true;
            }
            else
            {
                _S1807 = b_10 == 6U;
            }
            bool _S1909 = b_10 == 5U;
            float _S1910 = _slang_select(_S1909, _S1644.coat_roughness,_S1644.roughness);
            if(_S1646)
            {
                _S1808 = false;
            }
            else
            {
                bool _S1911 = !_S1807;
                if(_S1911)
                {
                    bool _S1912 = _S1910 == 0.0f;
                    if(_S1912)
                    {
                        _S1808 = true;
                    }
                    else
                    {
                        bool _S1913 = b_10 == 1U;
                        if(_S1913)
                        {
                            _S1808 = (_S1653.x) == (_S1653.y);
                        }
                        else
                        {
                            _S1808 = false;
                        }
                    }
                }
                else
                {
                    _S1808 = false;
                }
            }
            bool _S1914 = !_S1646;
            if(_S1914)
            {
                _S1809 = b_10 == 1U;
            }
            else
            {
                _S1809 = false;
            }
            if(_S1809)
            {
                straight_0 = (_S1644.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_0)
            {
                _S1810 = _S1914;
            }
            else
            {
                _S1810 = false;
            }
            if(_S1810)
            {
                _S1811 = b_10 == 1U;
            }
            else
            {
                _S1811 = false;
            }
            if(_S1811)
            {
                _S1812 = (_S1653.x) == (_S1653.y);
            }
            else
            {
                _S1812 = false;
            }
            BSDFMaterial _S1915 = _S1644;
            bool _S1916 = isTranslucent_0(&_S1915);
            if(_S1916)
            {
                _S1813 = _S1908;
            }
            else
            {
                _S1813 = false;
            }
            if(_S1813)
            {
                _S1814 = (dot_0(throughput_9, (&surface_11)->geometry_n)) < 0.0f;
            }
            else
            {
                _S1814 = false;
            }
            if(nee_0)
            {
                _S1815 = !_S1808;
            }
            else
            {
                _S1815 = false;
            }
            if(_S1815)
            {
                _S1816 = !wrong_side_0;
            }
            else
            {
                _S1816 = false;
            }
            if(_S1816)
            {
                float _S1917 = (&lobe_5)->pdf;
                float3  _S1918 = (&ray_3)->origin;
                float3  _S1919 = (&surface_11)->smooth_n;
                float3  _S1920 = _slang_select(_S1650, _S1438,_S1919);
                float3  _S1921 = (&ray_3)->origin;
                float _S1922 = (&surface_11)->geometry_offset;
                float3  _S1923 = (&surface_11)->smooth_n;
                float3  _S1924 = - (&surface_11)->smooth_n;
                float3  _S1925 = _slang_select(_S1814, _S1924,_S1923);
                NEEVertex _S1926 = NEEVertex_x24init_0(false, _S1917, _S1918, _S1920, _S1921 + make_float3 (_S1922) * _S1925);
                nee_vertex_1 = _S1926;
            }
            else
            {
                if(_S1646)
                {
                    _S1817 = true;
                }
                else
                {
                    bool _S1927 = b_10 != 1U;
                    if(_S1927)
                    {
                        _S1817 = true;
                    }
                    else
                    {
                        _S1817 = (_S1653.x) != (_S1653.y);
                    }
                }
                if(_S1817)
                {
                    (&nee_vertex_1)->none = true;
                }
            }
            bool _S1928 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1928)
            {
                if(_S1807)
                {
                    _S1817 = true;
                }
                else
                {
                    _S1817 = ((&lobe_5)->pdf * (&prev_1)->cos / ((&hit_4)->distance * (&hit_4)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S1817 = false;
            }
            bool _S1929 = ((&lobe_5)->pdf) > 0.0f;
            if(_S1929)
            {
                if(_S1807)
                {
                    _S1818 = true;
                }
                else
                {
                    _S1818 = _S1910 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1818 = false;
            }
            if(_S1690)
            {
                bool _S1930 = !_S1817;
                if(_S1930)
                {
                    return _S1439;
                }
                bool _S1931 = _S1444 != 1U;
                if(_S1931)
                {
                    _S1819 = _S1444 != 2U;
                }
                else
                {
                    _S1819 = false;
                }
                if(_S1819)
                {
                    if(_S1698)
                    {
                        passes_0 = _S1452;
                    }
                    else
                    {
                        passes_0 = false;
                    }
                    if(passes_0)
                    {
                        float _S1932 = (&lobe_5)->pdf;
                        float _S1933 = _slang_select(nee_0, _S1932,0.0f);
                        float _S1934 = escapeWeight_0(_S1933, _S1830);
                        density_7 = _S1934;
                    }
                    else
                    {
                        density_7 = 1.0f;
                    }
                    return Shift_x24init_0(throughput_7 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf)) * r_8->radiance * make_float3 (density_7) / make_float3 (r_8->jac), density_5 * (&lobe_5)->pdf / r_8->jac);
                }
                float3  _S1935 = throughput_7 * make_float3 ((&lobe_5)->pdf);
                float _S1936 = density_5 * (&lobe_5)->pdf;
                throughput_10 = _S1935;
                density_7 = _S1936;
            }
            else
            {
                throughput_10 = throughput_7;
                density_7 = density_5;
            }
            uint _S1937 = (fcptLayers((hit_4)));
            bool _S1938 = _S1937 > 1U;
            if(_S1938)
            {
                _S1819 = (b_10 == 1U) != passes_0;
            }
            else
            {
                _S1819 = false;
            }
            if(viewed_1)
            {
                _S1820 = _S1819;
            }
            else
            {
                _S1820 = false;
            }
            if(_S1820)
            {
                return _S1439;
            }
            if(replay_2)
            {
                _S1821 = b_7 <= _S1456;
            }
            else
            {
                _S1821 = false;
            }
            if(_S1821)
            {
                _S1822 = _S1621;
            }
            else
            {
                _S1822 = false;
            }
            if(_S1822)
            {
                _S1823 = _S1817;
            }
            else
            {
                _S1823 = false;
            }
            if(_S1823)
            {
                _S1824 = true;
            }
            else
            {
                if(viewed_1)
                {
                    _S1824 = !_S1818;
                }
                else
                {
                    _S1824 = false;
                }
            }
            if(_S1824)
            {
                return _S1439;
            }
            if(viewed_1)
            {
                float3  _S1939 = throughput_10 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf));
                float _S1940 = (&lobe_5)->pdf;
                throughput_11 = _S1939;
                sky_pdf_3 = _S1940;
            }
            else
            {
                float3  _S1941 = throughput_10 * max_0((&lobe_5)->throughput, _S1438);
                throughput_11 = _S1941;
                sky_pdf_3 = density_7;
            }
            if(_S1662)
            {
                _S1825 = !_S1677;
            }
            else
            {
                _S1825 = false;
            }
            if(_S1825)
            {
                _S1826 = _S1621;
            }
            else
            {
                _S1826 = false;
            }
            bool _S1942;
            if(_S1826)
            {
                _S1942 = _S1817;
            }
            else
            {
                _S1942 = false;
            }
            float3  chain_throughput_2;
            if(_S1942)
            {
                chain_1 = here_0;
                uint _S1943 = insertBits_0((&chain_1)->path, b_10, 18U, 3U);
                uint _S1944 = _slang_select(nee_0, 1U,0U);
                uint _S1945 = insertBits_0(_S1943, _S1944, 21U, 1U);
                (&chain_1)->path = _S1945;
                float _S1946 = (&chain_1)->jac * (&lobe_5)->pdf;
                (&chain_1)->jac = _S1946;
                (&chain_1)->dir = throughput_9;
                chain_throughput_2 = throughput_11;
            }
            else
            {
                chain_throughput_2 = chain_throughput_1;
            }
            Vertex _S1947 = Vertex_x24init_0(_S1818, b_10, (&lobe_5)->pdf, (F32_abs((dot_0((&surface_11)->geometry_n, throughput_9)))), is_inside_6);
            prev_1 = _S1947;
            float _S1948 = (&lobe_5)->pdf;
            bool _S1949 = b_10 == 1U;
            bool _S1950;
            if(_S1949)
            {
                _S1950 = (_S1653.x) == (_S1653.y);
            }
            else
            {
                _S1950 = false;
            }
            float sky_pdf_4 = _slang_select(_S1950, sky_pdf_1,_S1948);
            float _S1951 = _slang_select(_S1646, 0.0f,sky_pdf_4);
            float _S1952 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_5)->pdf))))), (3.14159274101257324f)));
            bool _S1953 = !_S1808;
            float _S1954 = _slang_select(_S1953, _S1952,0.0f);
            float _S1955 = spread_1 + _S1954;
            bool _S1956;
            if(refracted_7)
            {
                _S1956 = !_S1814;
            }
            else
            {
                _S1956 = false;
            }
            bool is_inside_7;
            if(_S1956)
            {
                bool _S1957 = !is_inside_6;
                is_inside_7 = _S1957;
            }
            else
            {
                is_inside_7 = is_inside_6;
            }
            FKSurface _S1958 = surface_11;
            bool _S1959 = boundsVolume_0(&_S1958);
            bool _S1960;
            if(_S1959)
            {
                _S1960 = !_S1819;
            }
            else
            {
                _S1960 = false;
            }
            if(_S1960)
            {
                FKSurface faced_2 = surface_11;
                float3  _S1961 = (&surface_11)->geometry_n;
                float3  _S1962 = - (&surface_11)->geometry_n;
                float3  _S1963 = _slang_select(turned_1, _S1962,_S1961);
                (&faced_2)->geometry_n = _S1963;
                FKMedium _S1964 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S1965 = (fcptOutsideMedium((hit_4)));
                FKSurface _S1966 = faced_2;
                FKMedium _S1967 = _S1964;
                FKMedium _S1968 = _S1965;
                MediumSides _S1969 = mediumSides_0(&_S1966, &_S1967, filling_2, (&ray_3)->unit_direction, &_S1968);
                bool _S1970 = ((dot_0(throughput_9, (&surface_11)->geometry_n)) > 0.0f) == ((dot_0((&surface_11)->geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S1971 = _slang_select(_S1970, _S1969.front.scatter,_S1969.behind.scatter);
                scatter_in_0 = _S1971;
                float3  _S1972 = scatter_in_0;
                float _S1973 = upsample(scatter_in_0, wavelength_9);
                float3  _S1974 = make_float3 (_S1973);
                float3  _S1975 = _slang_select(_S1685, _S1974,_S1972);
                scatter_in_0 = _S1975;
                float3  _S1976 = _slang_select(_S1970, _S1969.front.extinction,_S1969.behind.extinction);
                extinction_in_0 = _S1976;
                float3  _S1977 = extinction_in_0;
                float _S1978 = upsample(extinction_in_0, wavelength_9);
                float3  _S1979 = make_float3 (_S1978);
                float3  _S1980 = _slang_select(_S1685, _S1979,_S1977);
                extinction_in_0 = _S1980;
                float _S1981 = _slang_select(_S1970, _S1969.front.g,_S1969.behind.g);
                g_in_0 = _S1981;
                uint _S1982 = _S1969.fillings.x;
                uint _S1983 = _S1969.fillings.y;
                uint _S1984 = _slang_select(_S1970, _S1983,_S1982);
                bool _S1985 = (fcptVaryingUsed());
                uint _S1986 = _slang_select(_S1985, _S1984,4294967295U);
                filling_2 = _S1986;
            }
            (&ray_3)->unit_direction = throughput_9;
            bool _S1987 = !_S1819;
            if(_S1987)
            {
                float _S1988 = (&surface_11)->geometry_offset;
                float _S1989 = _slang_select(straight_0, 0.0f,_S1988);
                float3  _S1990 = (&surface_11)->smooth_n;
                float3  _S1991 = - (&surface_11)->smooth_n;
                bool _S1992 = is_inside_7 != _S1814;
                float3  _S1993 = _slang_select(_S1992, _S1991,_S1990);
                float3  _S1994 = (&ray_3)->origin + make_float3 (_S1989) * _S1993;
                (&ray_3)->origin = _S1994;
            }
            throughput_10 = throughput_11;
            chain_throughput_1 = chain_throughput_2;
            density_7 = sky_pdf_3;
            passes_0 = _S1819;
            viewed_1 = _S1812;
            sky_pdf_3 = _S1951;
            spread_4 = _S1955;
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
        uint _S1995 = (fcptMaxBounces());
        bool _S1996 = b_7 >= _S1995;
        if(_S1996)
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
                uint _S1997 = (fcptMaxBounces());
                wrong_side_0 = b_7 > _S1997;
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
            return _S1439;
        }
        float density_8;
        if(_S1662)
        {
            if(_S1584)
            {
                float3  _S1998 = pathColor(throughput_10 * emission_1, spectral_weight_1, wavelength_9);
                Reservoir candidate_8 = chain_1;
                uint _S1999 = extractBits_0((&chain_1)->path, 10U, 2U);
                bool _S2000 = _S1999 == 1U;
                if(_S2000)
                {
                    float3  _S2001 = safeDivide(_S1998, chain_throughput_1);
                    (&candidate_8)->radiance = _S2001;
                }
                Reservoir _S2002 = withEnd(candidate_8, 2U, b_7, _S1998);
                offer(sel_8, _S2002, _S1998 * make_float3 (scale_4) / make_float3 (density_7));
            }
            if(_S1584)
            {
                _S1737 = true;
            }
            else
            {
                _S1737 = scatter_2;
            }
            if(_S1737)
            {
                float _S2003 = survivalProbability(abs_0(throughput_10), density_7);
                density_8 = _S2003;
            }
            else
            {
                density_8 = 1.0f;
            }
            if(refracted_7)
            {
                _S1806 = true;
            }
            else
            {
                bool _S2004 = density_8 < 1.0f;
                if(_S2004)
                {
                    uint _S2005 = noiseAddress(_S1468, b_7);
                    Random _S2006 = draw(_S2005, 8U);
                    _S1806 = density_8 < (_S2006.value);
                }
                else
                {
                    _S1806 = false;
                }
            }
            if(_S1806)
            {
                break;
            }
            float _S2007 = density_7 * density_8;
            density_8 = _S2007;
        }
        else
        {
            density_8 = density_7;
        }
        uint _S2008 = layer_1 ^ 1U;
        uint _S2009 = _slang_select(passes_0, _S2008,0U);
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
            uint _S2010 = b_10 + 1U;
            b_7 = _S2010;
            layer_1 = _S2009;
            continue;
        }
        FKRay _S2011 = ray_3;
        float _S2012 = distance_1(reconnection_0, (&ray_3)->origin) * 1.0010000467300415f;
        if(replay_2)
        {
            _S1737 = _S1691;
        }
        else
        {
            _S1737 = false;
        }
        if(_S1737)
        {
            _S1806 = _S1443 == 1U;
        }
        else
        {
            _S1806 = false;
        }
        float _S2013 = _slang_select(_S1806, _S2012,4.294967296e+09f);
        bool _S2014 = !_S1646;
        if(straight_0)
        {
            _S1807 = true;
        }
        else
        {
            _S1807 = _S1646;
        }
        FKHit _S2015;
        if(_S1807)
        {
            _S2015 = hit_4;
        }
        else
        {
            _S2015 = _S1708;
        }
        FKHit _S2016 = (fcptTraverseInstanceBVH((_S2011), (_S1590), (_S2013), (_S2014), (_S2015), (viewed_1)));
        hit_4 = _S2016;
        if(replay_2)
        {
            _S1808 = _S1691;
        }
        else
        {
            _S1808 = false;
        }
        if(_S1808)
        {
            _S1809 = _S1443 == 1U;
        }
        else
        {
            _S1809 = false;
        }
        if(_S1809)
        {
            _S1810 = ((&hit_4)->instance_index) == (_S1457.instance_index);
        }
        else
        {
            _S1810 = false;
        }
        if(_S1810)
        {
            _S1811 = ((&hit_4)->triangle_index) == (_S1457.triangle_index);
        }
        else
        {
            _S1811 = false;
        }
        if(_S1811)
        {
            (&hit_4)->uv = _S1457.uv;
            float _S2017 = distance_1(reconnection_0, (&ray_3)->origin);
            (&hit_4)->distance = _S2017;
        }
        if(replay_2)
        {
            _S1812 = _S1691;
        }
        else
        {
            _S1812 = false;
        }
        if(_S1812)
        {
            _S1813 = _S1443 == 3U;
        }
        else
        {
            _S1813 = false;
        }
        if(_S1813)
        {
            _S1814 = ((&hit_4)->instance_index) != 4294967295U;
        }
        else
        {
            _S1814 = false;
        }
        if(_S1814)
        {
            return _S1439;
        }
        Reservoir _S2018 = chain_1;
        uint _S2019 = filling_2;
        for(;;)
        {
            bool _S2020 = (fcptVaryingUsed());
            if(_S2020)
            {
                _S1815 = _S2019 != 4294967295U;
            }
            else
            {
                _S1815 = false;
            }
            if(_S1815)
            {
                float _S2021 = (fcptMajorant((_S2019)));
                _S1816 = _S2021 > 0.0f;
            }
            else
            {
                _S1816 = any_1(scatter_in_0 > make_float3 (0.0f));
            }
            if(replay_2)
            {
                _S1817 = _S1691;
            }
            else
            {
                _S1817 = false;
            }
            if(_S1817)
            {
                _S1818 = _S1443 == 1U;
            }
            else
            {
                _S1818 = false;
            }
            if(_S1818)
            {
                _S1819 = _S1816;
            }
            else
            {
                _S1819 = false;
            }
            if(_S1819)
            {
                ended_0 = _S1439;
                sky_pdf_2 = sky_pdf_3;
                spread_2 = spread_4;
                width_4 = width_3;
                density_4 = density_8;
                throughput_9 = throughput_10;
                b_10 = b_7;
                _S1820 = true;
                break;
            }
            bool _S2022 = (&prev_1)->rough;
            if(_S2022)
            {
                _S1820 = !_S1816;
            }
            else
            {
                _S1820 = false;
            }
            (&prev_1)->rough = _S1820;
            uint _S2023 = b_7 + 320U;
            bool _S2024 = b_7 == 4294967295U;
            uint _S2025 = _slang_select(_S2024, 384U,_S2023);
            uint _S2026 = stream(_S1468, _S2025);
            uint tracking_1 = _S2026;
            weight_2 = throughput_4;
            glowed_0 = _S1438;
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
                    _S1437 = int(2);
                    break;
                }
                float _S2027 = (&hit_4)->distance;
                if(_S1815)
                {
                    float3  _S2028 = (&ray_3)->origin;
                    float3  _S2029 = (&ray_3)->unit_direction;
                    float _S2030 = (&hit_4)->distance;
                    bool _S2031 = b_10 == 4294967295U;
                    uint _S2032 = _slang_select(_S2031, 0U,b_10);
                    uint _S2033 = (&prev_1)->lobe;
                    uint _S2034 = _slang_select(_S2031, 3U,_S2033);
                    float _S2035 = (fcptTrackMedium((_S2019), (_S2028), (_S2029), (_S2030), (&tracking_1), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S2032), (_S2034), (_S2031)));
                    spread_3 = _S2035;
                }
                else
                {
                    if(_S1816)
                    {
                        uint _S2036 = noiseAddress(_S1468, b_10);
                        Random _S2037 = draw(_S2036, 10U);
                        float _S2038 = 3.0f * _S2037.value;
                        uint _S2039 = (U32_min((uint(_S2038)), (2U)));
                        float _S2040 = - (F32_log((1.0f - (_S2038 - float(_S2039))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S2039);
                        spread_3 = _S2040;
                    }
                    else
                    {
                        spread_3 = _S2027;
                    }
                }
                bool _S2041 = !(spread_3 < ((&hit_4)->distance));
                if(_S2041)
                {
                    _S1437 = int(2);
                    break;
                }
                if(_S1815)
                {
                    _S1821 = _S1662;
                }
                else
                {
                    _S1821 = false;
                }
                if(_S1821)
                {
                    uint _S2042 = b_10 + 1U;
                    uint _S2043 = (fcptMaxBounces());
                    _S1822 = _S2042 <= _S2043;
                }
                else
                {
                    _S1822 = false;
                }
                if(_S1822)
                {
                    float3  _S2044 = pathColor(throughput_11 * glowed_0, spectral_weight_1, wavelength_9);
                    float3  _S2045 = _S2044 / make_float3 (density_4);
                    float3  _S2046 = sel_8->glow + _S2045;
                    sel_8->glow = _S2046;
                }
                else
                {
                }
                glowed_0 = _S1438;
                uint b_11 = b_10 + 1U;
                uint _S2047 = (fcptMaxBounces());
                bool _S2048 = b_11 > _S2047;
                if(_S2048)
                {
                    _S1437 = int(1);
                    ended_0 = _S1439;
                    spread_3 = spread_2;
                    width_5 = width_4;
                    throughput_9 = throughput_11;
                    b_8 = b_11;
                    break;
                }
                float3  _S2049 = (&ray_3)->origin + make_float3 (spread_3) * (&ray_3)->unit_direction;
                (&ray_3)->origin = _S2049;
                bool _S2050 = !_S1815;
                if(_S2050)
                {
                    float3  _S2051 = flightWeight_0(scatter_in_0, extinction_in_0, spread_3, true);
                    float3  _S2052 = throughput_11 * _S2051;
                    throughput_9 = _S2052;
                }
                else
                {
                    if(_S1685)
                    {
                        float _S2053 = upsample(weight_2, wavelength_9);
                        float3  _S2054 = throughput_11 * make_float3 (_S2053);
                        throughput_9 = _S2054;
                    }
                    else
                    {
                        float3  _S2055 = throughput_11 * weight_2;
                        throughput_9 = _S2055;
                    }
                }
                uint _S2056 = stream(_S1468, b_11 + 320U);
                tracking_1 = _S2056;
                weight_2 = throughput_4;
                float width_8 = width_4 + spread_2 * spread_3;
                float _S2057 = spread_2 + 3.14159274101257324f;
                if(_S1662)
                {
                    _S1823 = true;
                }
                else
                {
                    bool _S2058 = b_11 == _S1456;
                    if(_S2058)
                    {
                        _S1823 = _S2050;
                    }
                    else
                    {
                        _S1823 = false;
                    }
                }
                if(_S1823)
                {
                    float3  _S2059 = (&ray_3)->origin;
                    float3  _S2060 = (&ray_3)->unit_direction;
                    float3  _S2061 = (&ray_3)->unit_direction;
                    uint _S2062 = noiseAddress(_S1468, b_11);
                    float3  _S2063 = extinction_in_0;
                    float3  _S2064 = extinction_in_0;
                    uint2  _S2065 = make_uint2 (_S2019);
                    float3  _S2066 = (&ray_3)->unit_direction;
                    uint _S2067 = arrivalLobe_0(b_11, (&prev_1)->lobe);
                    FKHit _S2068 = _S1708;
                    ShadowContext _S2069 = ShadowContext_x24init_0(_S2063, _S2064, _S2065, _S2066, b_11, _S2067, false, spread_3, width_8, &_S2068, false);
                    ShadowContext _S2070 = _S2069;
                    TreeSample _S2071 = sampleLightTree_0(_S2059, _S2060, _S2061, 0.0f, true, _S2062, &_S2070);
                    float _S2072 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S2071.dir));
                    uint _S2073 = (fcptMaxBounces());
                    bool _S2074 = b_11 < _S2073;
                    if(_S2074)
                    {
                        _S1824 = (_S2071.density) > 0.0f;
                    }
                    else
                    {
                        _S1824 = false;
                    }
                    float _S2075 = _slang_select(_S1824, _S2072,0.0f);
                    float3  _S2076 = throughput_9 * _S2071.radiance;
                    float _S2077 = powerHeuristic(_S2071.density, _S2075);
                    float3  _S2078 = pathColor(_S2076 * make_float3 (_S2072 * _S2077), spectral_weight_1, wavelength_9);
                    f_11 = _S2078;
                }
                else
                {
                    f_11 = _S1438;
                }
                if(replay_2)
                {
                    _S1824 = b_11 == _S1456;
                }
                else
                {
                    _S1824 = false;
                }
                if(_S1824)
                {
                    bool _S2079 = _S1443 == 2U;
                    if(_S2079)
                    {
                        float _S2080 = resamplingTarget(f_11);
                        _S1825 = _S2080 > 0.0f;
                    }
                    else
                    {
                        _S1825 = false;
                    }
                    if(_S1825)
                    {
                        Shift _S2081 = Shift_x24init_0(f_11, 1.0f);
                        _S1437 = int(1);
                        ended_0 = _S2081;
                        spread_3 = _S2057;
                        width_5 = width_8;
                        b_8 = b_11;
                        break;
                    }
                    _S1437 = int(1);
                    ended_0 = _S1439;
                    spread_3 = _S2057;
                    width_5 = width_8;
                    b_8 = b_11;
                    break;
                }
                if(replay_2)
                {
                    uint _S2082 = (fcptMaxBounces());
                    _S1825 = b_11 >= _S2082;
                }
                else
                {
                    _S1825 = false;
                }
                if(_S1825)
                {
                    _S1437 = int(1);
                    ended_0 = _S1439;
                    spread_3 = _S2057;
                    width_5 = width_8;
                    b_8 = b_11;
                    break;
                }
                if(_S1662)
                {
                    Reservoir candidate_9 = _S2018;
                    uint _S2083 = extractBits_0(_S2018.path, 24U, 8U);
                    uint _S2084 = insertBits_0(0U, _S2083, 24U, 8U);
                    uint _S2085 = extractBits_0(_S2018.path, 10U, 2U);
                    bool _S2086 = _S2085 == 1U;
                    if(_S2086)
                    {
                        float3  _S2087 = safeDivide(f_11, chain_throughput_1);
                        (&candidate_9)->radiance = _S2087;
                    }
                    else
                    {
                        uint _S2088 = insertBits_0(_S2084, b_11 + 1U, 5U, 5U);
                        uint _S2089 = insertBits_0(_S2088, 2U, 10U, 2U);
                        (&candidate_9)->path = _S2089;
                    }
                    Reservoir _S2090 = withEnd(candidate_9, 0U, b_11, f_11);
                    offer(sel_8, _S2090, f_11 * make_float3 (scale_4) / make_float3 (density_4));
                    float _S2091 = survivalProbability(abs_0(throughput_9), density_4);
                    uint _S2092 = (fcptMaxBounces());
                    bool _S2093 = b_11 >= _S2092;
                    if(_S2093)
                    {
                        _S1826 = true;
                    }
                    else
                    {
                        bool _S2094 = _S2091 < 1.0f;
                        if(_S2094)
                        {
                            uint _S2095 = noiseAddress(_S1468, b_11);
                            Random _S2096 = draw(_S2095, 8U);
                            _S1826 = _S2091 < (_S2096.value);
                        }
                        else
                        {
                            _S1826 = false;
                        }
                    }
                    if(_S1826)
                    {
                        _S1437 = int(1);
                        ended_0 = _S1439;
                        spread_3 = _S2057;
                        width_5 = width_8;
                        b_8 = b_11;
                        break;
                    }
                    float _S2097 = density_4 * _S2091;
                    density_4 = _S2097;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S2098 = noiseAddress(_S1468, b_11);
                float3  _S2099 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S2098, &phase_pdf_1);
                (&ray_3)->unit_direction = _S2099;
                NEEVertex _S2100 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_3)->origin, _S1438, (&ray_3)->origin);
                nee_vertex_1 = _S2100;
                Vertex _S2101 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_5);
                prev_1 = _S2101;
                float _S2102 = (&prev_1)->pdf;
                FKRay _S2103 = ray_3;
                FKHit _S2104 = (fcptTraverseInstanceBVH((_S2103), (true), (4.294967296e+09f), (false), (_S1708), (false)));
                hit_4 = _S2104;
                b_10 = b_11;
                throughput_11 = throughput_9;
                spread_2 = _S2057;
                width_4 = width_8;
                sky_pdf_2 = _S2102;
            }
            if(_S1437 != int(2))
            {
                spread_2 = spread_3;
                width_4 = width_5;
                b_10 = b_8;
                _S1820 = true;
                break;
            }
            ended_0 = _S1439;
            throughput_9 = throughput_11;
            _S1820 = false;
            break;
        }
        if(_S1820)
        {
            return ended_0;
        }
        if(viewed_1)
        {
            _S1821 = b_10 == b_7;
        }
        else
        {
            _S1821 = false;
        }
        bool _S2105 = ((&hit_4)->instance_index) == 4294967295U;
        if(_S2105)
        {
            uint _S2106 = (fcptMaxBounces());
            bool _S2107 = b_10 >= _S2106;
            if(_S2107)
            {
                passes_0 = !straight_0;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                return _S1439;
            }
            Reservoir _S2108 = chain_1;
            FKRay _S2109 = ray_3;
            Vertex _S2110 = prev_1;
            NEEVertex _S2111 = nee_vertex_1;
            Shift _S2112 = escape_0(r_8, replay_2, _S1456, _S1443, _S1441, _S1444, scale_4, _S1470, &_S2108, chain_throughput_1, b_10, &_S2109, throughput_9, density_4, &_S2110, &_S2111, sky_pdf_2, spectral_weight_1, wavelength_9, sel_8);
            return _S2112;
        }
        FKHit _S2113 = hit_4;
        uint _S2114 = filling_2;
        float3  _S2115 = scatter_in_0;
        float3  _S2116 = extinction_in_0;
        float3  _S2117 = weight_2;
        float3  _S2118 = glowed_0;
        uint _S2119 = (fcptMaxBounces());
        bool _S2120 = b_10 >= _S2119;
        float3  _S2121 = _slang_select(_S2120, _S1438,_S2118);
        float3  _S2122 = (&ray_3)->origin + make_float3 (_S2113.distance) * (&ray_3)->unit_direction;
        (&ray_3)->origin = _S2122;
        bool _S2123 = (fcptVaryingUsed());
        if(_S2123)
        {
            _S1822 = _S2114 != 4294967295U;
        }
        else
        {
            _S1822 = false;
        }
        if(_S1822)
        {
            if(_S1662)
            {
                float3  _S2124 = pathColor(throughput_9 * _S2121, spectral_weight_1, wavelength_9);
                float3  _S2125 = _S2124 / make_float3 (density_4);
                float3  _S2126 = sel_8->glow + _S2125;
                sel_8->glow = _S2126;
            }
            else
            {
            }
            float3  _S2127 = throughput_9 * _S2117;
            throughput_11 = _S2127;
        }
        else
        {
            bool _S2128 = any_1(_S2116 > _S1438);
            if(_S2128)
            {
                float3  _S2129 = flightWeight_0(_S2115, _S2116, _S2113.distance, false);
                float3  _S2130 = throughput_9 * _S2129;
                throughput_11 = _S2130;
            }
            else
            {
                throughput_11 = throughput_9;
            }
        }
        float width_9 = width_4 + spread_2 * _S2113.distance;
        viewed_0 = _S1821;
        width_3 = width_9;
        throughput_3 = throughput_11;
        density_3 = density_4;
        sky_pdf_1 = sky_pdf_2;
        spread_1 = spread_2;
        uint _S2010 = b_10 + 1U;
        b_7 = _S2010;
        layer_1 = _S2009;
    }
    return _S1439;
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
    Random _S2131 = pcg(state_4);
    Random _S2132 = pcg(_S2131.state);
    float _S2133 = 6.28318548202514648f * _S2131.value;
    float _S2134 = (F32_sqrt((-2.0f * clamp_0((F32_log((_S2132.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S2132.state, _S2134 * (F32_cos((_S2133))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_5, float3  value_2)
{
    RandomSphere _S2135;
    (&_S2135)->state = state_5;
    (&_S2135)->value = value_2;
    return _S2135;
}

__device__ RandomSphere random_sphere(uint state_6)
{
    Random _S2136 = normal_distribution(state_6);
    Random _S2137 = normal_distribution(_S2136.state);
    Random _S2138 = normal_distribution(_S2137.state);
    float3  _S2139 = make_float3 (_S2136.value, _S2137.value, _S2138.value);
    float3  _S2140 = ((((_S2139)) * make_float3(rnorm3df(((_S2139)).x, ((_S2139)).y, ((_S2139)).z))));
    return RandomSphere_x24init_0(_S2138.state, _S2140);
}

__device__ float3  worldToTangent(float3  v_12, float3  n_14)
{
    float3  a_10 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S2141 = (F32_abs((dot_0(n_14, a_10)))) > 0.9999847412109375f;
    float3  a_11;
    if(_S2141)
    {
        float3  _S2142 = make_float3 (1.0f, 0.0f, 0.0f);
        a_11 = _S2142;
    }
    else
    {
        a_11 = a_10;
    }
    float3  _S2143 = cross_0(n_14, a_11);
    float3  _S2144 = ((((_S2143)) * make_float3(rnorm3df(((_S2143)).x, ((_S2143)).y, ((_S2143)).z))));
    float3  _S2145 = cross_0(n_14, _S2144);
    return make_float3 (dot_0(v_12, _S2144), dot_0(v_12, n_14), dot_0(v_12, _S2145));
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_15)
{
    float3  t_12;
    float3  _S2146 = p1_0 - p0_0;
    float3  _S2147 = p2_0 - p0_0;
    float2  _S2148 = uv1_0 - uv0_0;
    float2  _S2149 = uv2_0 - uv0_0;
    float _S2150 = _S2148.x;
    float _S2151 = _S2149.y;
    float _S2152 = _S2148.y;
    float _S2153 = _S2149.x;
    float _S2154 = _S2150 * _S2151 - _S2152 * _S2153;
    float _S2155 = 1.0f / _S2154;
    float3  t_13 = (_S2146 * make_float3 (_S2151) - _S2147 * make_float3 (_S2152)) * make_float3 (_S2155);
    float3  _S2156 = (_S2147 * make_float3 (_S2150) - _S2146 * make_float3 (_S2153)) * make_float3 (_S2155);
    for(;;)
    {
        float3  _S2157 = t_13 - n_15 * make_float3 (dot_0(n_15, t_13));
        bool _S2158 = (dot_0(_S2157, _S2157)) > 0.0f;
        if(_S2158)
        {
            float3  _S2159 = ((((_S2157)) * make_float3(rnorm3df(((_S2157)).x, ((_S2157)).y, ((_S2157)).z))));
            t_12 = _S2159;
            break;
        }
        float3  _S2160 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_15);
        float3  _S2161 = ((((_S2160)) * make_float3(rnorm3df(((_S2160)).x, ((_S2160)).y, ((_S2160)).z))));
        t_12 = _S2161;
        break;
    }
    bool _S2162 = (dot_0(cross_0(n_15, t_12), _S2156)) > 0.0f;
    if(_S2162)
    {
        float3  _S2163 = negate_0(t_12);
        t_12 = _S2163;
    }
    float3  _S2164 = cross_0(n_15, t_12);
    return makeMatrix<float, 3, 3> (t_12, _S2164, n_15);
}

__device__ float3  tangentToWorldNormalMap(float3  v_13, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_13, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_4, float3  uvw_0, float3  position_1)
{
    float3  _S2165 = t1_0 - t0_0;
    float3  _S2166 = t2_2 - t0_0;
    float3  _S2167 = t2_2 - t1_0;
    float _S2168 = (F32_min((length_0(_S2165)), ((F32_min((length_0(_S2166)), (length_0(_S2167)))))));
    float3  _S2169 = make_float3 (distance_1(position_1, t0_0), distance_1(position_1, t1_0), distance_1(position_1, t2_2));
    float3  _S2170 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S2171 = dot_0(geometry_n_4, _S2170);
    float3  _S2172 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S2173 = dot_0(geometry_n_4, _S2172);
    float3  _S2174 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S2175 = acos_0(min_1(abs_0(make_float3 (_S2171, _S2173, dot_0(geometry_n_4, _S2174))), make_float3 (1.0f)));
    float3  _S2176 = clamp_1(tan_0(_S2175), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_0(dot_0(_S2169 * _S2176, uvw_0), 0.0f, _S2168 * 0.125f);
}

__device__ float stratifiedWavelengthU(uint pixel_1, uint n_16, float u_4)
{
    uint _S2177 = wavelengthStratum(pixel_1, n_16);
    return (float(_S2177) + u_4) / 128.0f;
}

__device__ float3  straightThrough(BSDFMaterial material_29)
{
    return make_float3 (material_29.transmission * (1.0f - material_29.metallic)) * sqrt_0(material_29.albedo);
}

__device__ float hairRow(float3  in_dir_13, float3  t_14, float3  out_dir_3, uint p_14, float w_20, float alpha_9, uint nt_0)
{
    uint _S2178 = p_14 % 4U;
    float _S2179 = w_20 * HAIR_WIDTHS_0[_S2178];
    float _S2180 = (F32_asin((clamp_0(dot_0(out_dir_3, t_14), -1.0f, 1.0f)))) - (F32_asin((clamp_0(dot_0(in_dir_13, t_14), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S2178] * alpha_9;
    return ((F32_asinh((_S2180 / _S2179))) / (F32_asinh((3.14159274101257324f / _S2179))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_14, float3  t_15, float3  out_dir_4, uint np_0)
{
    float3  _S2181 = worldToTangent(out_dir_4, t_15);
    float3  _S2182 = worldToTangent(in_dir_14, t_15);
    return (F32_frac((((F32_atan2((_S2181.z), (_S2181.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S2182.z), (1.17549435082228751e-38f - _S2182.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_15, float3  t_16, uint p_15, float row_0, float column_0, float w_21, float alpha_10, uint nt_1, uint np_1)
{
    float3  _S2183 = worldToTangent(in_dir_15, t_16);
    uint _S2184 = p_15 % 4U;
    float _S2185 = w_21 * HAIR_WIDTHS_0[_S2184];
    float _S2186 = (F32_asin((clamp_0(dot_0(in_dir_15, t_16), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S2184] * alpha_10 + _S2185 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S2185))))));
    float _S2187 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S2183.z), (1.17549435082228751e-38f - _S2183.x)));
    float _S2188 = (F32_cos((_S2186)));
    float3  _S2189 = tangentToWorld(make_float3 (_S2188 * (F32_cos((_S2187))), (F32_sin((_S2186))), _S2188 * (F32_sin((_S2187)))), t_16);
    return _S2189;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_17, BSDFMaterial material_30, float coverage_1)
{
    float3  through_3;
    if((material_30.ior) == 1.0f)
    {
        float3  _S2190 = straightThrough(material_30);
        through_3 = _S2190;
    }
    else
    {
        through_3 = make_float3 (0.0f);
    }
    CoatFrame _S2191 = coatFrame(material_30, n_17);
    bool _S2192 = (_S2191.ior) > 0.0f;
    if(_S2192)
    {
        float _S2193 = fresnel((F32_abs((dot_0(_S2191.normal, toward_1)))), 1.0f, _S2191.ior);
        float3  _S2194 = mix_0(make_float3 (1.0f), make_float3 (1.0f - _S2193) * material_30.coat_tint, material_30.coat);
        float3  through_4 = through_3 * _S2194;
        through_3 = through_4;
    }
    return through_3 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ Shift walk_hook(Domain dom_9, Reservoir r_9, bool replay_3, float scale_5, Selection * sel_9)
{
    Domain _S2195 = dom_9;
    Reservoir _S2196 = r_9;
    Shift _S2197 = walk_0(&_S2195, &_S2196, replay_3, scale_5, sel_9);
    return _S2197;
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
        uint _S2198 = size_1 - 1U;
        uint _S2199 = (x_27 + size_1 / 2U) & _S2198;
        bool _S2200 = i_28 < 2U;
        uint _S2201 = _slang_select(_S2200, x_27,_S2199);
        uint l_5 = _S2201;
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
            uint _S2202 = hash(((r_10 ^ (t_17 << 16U)) ^ (k_4 << 28U)) ^ ((i_28 & 1U) << 31U));
            uint _S2203 = l_5 ^ (_S2202 & _S2198);
            uint k_5 = k_4 + 1U;
            l_5 = r_10;
            r_10 = _S2203;
            k_4 = k_5;
        }
        uint _S2204 = l_5 + r_10 * size_1;
        uint _S2205 = size_1 * size_1;
        uint _S2206;
        if(_S2205 >= 65536U)
        {
            uint _S2207 = _S2204 / (_S2205 / 65536U);
            _S2206 = _S2207;
        }
        else
        {
            uint _S2208 = 65536U / _S2205;
            _S2206 = _S2204 * _S2208;
        }
        ranks_0[i_28] = _S2206;
        uint i_29 = i_28 + 1U;
        i_28 = i_29;
    }
    bool _S2209 = (ranks_0[int(0)]) == 65535U;
    bool _S2210;
    if(_S2209)
    {
        _S2210 = (ranks_0[int(1)]) == 65535U;
    }
    else
    {
        _S2210 = false;
    }
    bool _S2211 = (ranks_0[int(2)]) == 65535U;
    bool _S2212;
    if(_S2211)
    {
        _S2212 = (ranks_0[int(3)]) == 65535U;
    }
    else
    {
        _S2212 = false;
    }
    if(_S2210)
    {
        _S2210 = (ranks_0[int(3)]) != 65535U;
    }
    else
    {
        _S2210 = false;
    }
    if(_S2210)
    {
        _S2210 = true;
    }
    else
    {
        if(_S2212)
        {
            _S2210 = (ranks_0[int(1)]) != 65535U;
        }
        else
        {
            _S2210 = false;
        }
    }
    uint _S2213 = ranks_0[int(0)];
    uint _S2214 = ranks_0[int(1)];
    uint _S2215 = ranks_0[int(3)];
    uint _S2216 = _slang_select(_S2210, _S2215,_S2214);
    return _S2213 | (_S2216 << 16U);
}

__device__ uint3  noiseBlock(uint sweep_0, uint colour_0, uint block_0, uint size_2)
{
    uint _S2217 = hash(sweep_0 * 7919U + 1U);
    uint _S2218 = size_2 / 16U;
    uint _S2219 = block_0 % _S2218;
    uint _S2220 = block_0 / _S2218;
    uint _S2221 = _S2220 % _S2218;
    uint _S2222 = block_0 / (_S2218 * _S2218);
    uint3  _S2223 = make_uint3 (_S2219, _S2221, _S2222);
    uint3  _S2224 = make_uint3 (colour_0 & 1U, (colour_0 >> 1U) & 1U, colour_0 >> 2U);
    return _S2223 * make_uint3 (16U) + _S2224 * make_uint3 (8U) + make_uint3 (_S2217 & 7U, (_S2217 >> 3U) & 7U, (_S2217 >> 6U) & 7U);
}

#undef Matrix
