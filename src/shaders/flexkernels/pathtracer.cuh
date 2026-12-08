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
    uint4  _S26 = (fcptReservoirTemporal((p_1), (0U)));
    int2  _S27 = partner_0(p_1, t_1);
    bool _S28 = !target_0;
    if(_S28)
    {
        uint _S29 = _S26.y;
        (&job_0->r)->path = _S29;
        float _S30 = (U32_asfloat((_S26.z)));
        (&job_0->r)->w = _S30;
        bool _S31 = ((&job_0->r)->w) > 0.0f;
        if(_S31)
        {
            _S23 = all_0(_S27 >= make_int2 (int(0)));
        }
        else
        {
            _S23 = false;
        }
        if(_S23)
        {
            uint2  _S32 = (fcptRenderSize());
            int2  _S33 = make_int2 ((int)_S32.x, (int)_S32.y);
            _S23 = all_0(_S27 < _S33);
        }
        else
        {
            _S23 = false;
        }
        return _S23;
    }
    bool _S34 = !((U32_asfloat((_S26.z))) > 0.0f);
    if(_S34)
    {
        _S23 = true;
    }
    else
    {
        bool _S35 = (fcptStoredDomainTemporal((_S27), (_S26.x), (&job_0->dom)));
        _S23 = !_S35;
    }
    if(_S23)
    {
        return false;
    }
    Reservoir _S36 = (fcptLoadReservoirTemporal((p_1)));
    job_0->r = _S36;
    return true;
}

static __device__ uint queuedShift_0(uint3  workgroup_id_0, uint local_invocation_index_0)
{
    uint _S37 = workgroup_id_0.y * 65535U + workgroup_id_0.x;
    uint bin_0 = 0U;
    uint group_0 = _S37;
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
        uint _S38 = (fcptQueuedShifts((3U + bin_0)));
        uint _S39 = (_S38 + 63U) / 64U;
        bool _S40 = group_0 < _S39;
        if(_S40)
        {
            uint _S41 = group_0 * 64U + local_invocation_index_0;
            bool _S42 = _S41 < _S38;
            if(_S42)
            {
                uint _S43 = (fcptQueuedShifts((83U + start_0 + _S41)));
                return _S43;
            }
            return 4294967295U;
        }
        uint group_1 = group_0 - _S39;
        uint start_1 = start_0 + _S38;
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
    Shift _S44;
    (&_S44)->f = f_0;
    (&_S44)->jac = jac_0;
    return _S44;
}

static __device__ Shift passWalk_0(Domain * dom_0, Reservoir * r_0, bool replay_0, float scale_0, Selection * sel_0)
{
    Shift _S45 = (fcptWalk((*dom_0), (*r_0), (replay_0), (scale_0), (sel_0)));
    return _S45;
}

static __device__ Shift passShift_0(Domain * dom_1, Reservoir * r_1)
{
    Selection _S46 = (Selection{});
    Selection sel_1 = _S46;
    bool _S47 = (r_1->w) <= 0.0f;
    if(_S47)
    {
        return Shift_x24init_0(make_float3 (0.0f), 0.0f);
    }
    Shift _S48 = passWalk_0(dom_1, r_1, true, 0.0f, &sel_1);
    return _S48;
}

static __device__ FKHit Hit_x24init_0(float2  uv_0, uint instance_index_0, uint triangle_index_0, uint is_point_light_0, float distance_0)
{
    FKHit _S49;
    (&_S49)->uv = uv_0;
    (&_S49)->instance_index = instance_index_0;
    (&_S49)->triangle_index = triangle_index_0;
    (&_S49)->is_point_light = is_point_light_0;
    (&_S49)->distance = distance_0;
    return _S49;
}

static __device__ Domain Domain_x24init_0(float3  x0_0, float3  x1_0, FKHit * hit_0, float width_0, float spread_0, float2  raster_0)
{
    Domain _S50;
    (&_S50)->x0 = x0_0;
    (&_S50)->x1 = x1_0;
    (&_S50)->hit = *hit_0;
    (&_S50)->width = width_0;
    (&_S50)->spread = spread_0;
    (&_S50)->raster = raster_0;
    return _S50;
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
    bool _S51 = all_1((a_0->x0) == (b_0->x0));
    bool _S52;
    if(_S51)
    {
        _S52 = ((&a_0->hit)->instance_index) == ((&b_0->hit)->instance_index);
    }
    else
    {
        _S52 = false;
    }
    if(_S52)
    {
        _S52 = ((&a_0->hit)->triangle_index) == ((&b_0->hit)->triangle_index);
    }
    else
    {
        _S52 = false;
    }
    if(_S52)
    {
        _S52 = all_0(((&a_0->hit)->uv) == ((&b_0->hit)->uv));
    }
    else
    {
        _S52 = false;
    }
    return _S52;
}

static __device__ bool temporalJob_0(int2  p_2, int2  q_0, uint t_2, ShiftJob * job_1, bool target_1)
{
    bool _S53 = t_2 > 1U;
    bool _S54;
    if(_S53)
    {
        _S54 = true;
    }
    else
    {
        uint2  _S55 = (fcptRenderSize());
        int2  _S56 = make_int2 ((int)_S55.x, (int)_S55.y);
        _S54 = any_0(p_2 >= _S56);
    }
    if(_S54)
    {
        _S54 = true;
    }
    else
    {
        bool _S57 = (fcptSceneUnchanged());
        _S54 = _S57;
    }
    if(_S54)
    {
        _S54 = true;
    }
    else
    {
        _S54 = (q_0.x) < int(0);
    }
    if(_S54)
    {
        return false;
    }
    bool _S58 = t_2 == 0U;
    if(_S58)
    {
        bool _S59 = !target_1;
        if(_S59)
        {
            uint4  _S60 = (fcptReservoirPrevious((q_0), (0U)));
            uint _S61 = _S60.y;
            (&job_1->r)->path = _S61;
            float _S62 = (U32_asfloat((_S60.z)));
            (&job_1->r)->w = _S62;
            return ((&job_1->r)->w) > 0.0f;
        }
        Reservoir _S63 = (fcptLoadReservoirPrevious((q_0)));
        job_1->r = _S63;
        bool _S64 = ((&job_1->r)->w) > 0.0f;
        if(_S64)
        {
            bool _S65 = (fcptStoredDomainInitial((p_2), ((&job_1->r)->seed), (&job_1->dom)));
            _S54 = _S65;
        }
        else
        {
            _S54 = false;
        }
        return _S54;
    }
    Reservoir _S66 = (fcptLoadReservoirInitial((p_2)));
    job_1->r = _S66;
    bool _S67 = !target_1;
    if(_S67)
    {
        bool _S68 = (fcptPreviousScenes());
        _S54 = _S68;
    }
    else
    {
        _S54 = false;
    }
    if(_S54)
    {
        return ((&job_1->r)->w) > 0.0f;
    }
    Domain _S69 = (fcptPreviousDomain((q_0), ((&job_1->r)->seed)));
    job_1->dom = _S69;
    float3  _S70 = make_float3 (0.0f);
    float2  _S71 = make_float2 (0.0f);
    FKHit _S72 = Hit_x24init_0(_S71, 0U, 0U, 0U, 0.0f);
    Domain _S73 = Domain_x24init_0(_S70, _S70, &_S72, 0.0f, 0.0f, _S71);
    Domain own_0 = _S73;
    bool _S74 = ((&job_1->r)->w) > 0.0f;
    if(_S74)
    {
        bool _S75 = (fcptPreviousScenes());
        if(_S75)
        {
            _S54 = true;
        }
        else
        {
            bool _S76 = (fcptStoredDomainInitial((p_2), ((&job_1->r)->seed), (&own_0)));
            if(_S76)
            {
                Domain _S77 = job_1->dom;
                Domain _S78 = own_0;
                bool _S79 = sameDomain_0(&_S77, &_S78);
                _S54 = _S79;
            }
            else
            {
                _S54 = false;
            }
            _S54 = !_S54;
        }
    }
    else
    {
        _S54 = false;
    }
    return _S54;
}

static __device__ float2  pixelOf_0(float3  position_0, bool previous_0)
{
    float2  _S80 = (fcptPixelOf((position_0), (previous_0)));
    return _S80;
}

static __device__ bool previousValid_0(int2  q_1)
{
    bool _S81 = all_0(q_1 >= make_int2 (int(0)));
    bool _S82;
    if(_S81)
    {
        uint2  _S83 = (fcptRenderSize());
        int2  _S84 = make_int2 ((int)_S83.x, (int)_S83.y);
        _S82 = all_0(q_1 < _S84);
    }
    else
    {
        _S82 = false;
    }
    if(_S82)
    {
        uint4  _S85 = (fcptReservoirPrevious((q_1), (0U)));
        _S82 = (U32_asfloat((_S85.w))) > 0.0f;
    }
    else
    {
        _S82 = false;
    }
    return _S82;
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
    bool _S86 = previousValid_0(p_3);
    bool _S87;
    if(_S86)
    {
        Domain _S88 = (fcptPreviousDomain((p_3), (seed_0)));
        Domain _S89 = _S88;
        bool _S90 = sameDomain_0(&_S89, dom_2);
        _S87 = _S90;
    }
    else
    {
        _S87 = false;
    }
    if(_S87)
    {
        return p_3;
    }
    uint _S91 = (&dom_2->hit)->instance_index;
    bool _S92 = ((&dom_2->hit)->instance_index) == 4294967295U;
    if(_S92)
    {
        return make_int2 (int(-1));
    }
    float3  _S93 = dom_2->x1;
    float2  _S94 = pixelOf_0(dom_2->x1, true);
    float2  _S95 = floor_0(_S94);
    int2  _S96 = make_int2 ((int)_S95.x, (int)_S95.y);
    bool _S97 = previousValid_0(_S96);
    bool _S98 = !_S97;
    if(_S98)
    {
        return make_int2 (int(-1));
    }
    uint4  _S99 = (fcptReservoirPrevious((_S96), (0U)));
    Domain _S100 = (fcptPreviousDomain((_S96), (_S99.x)));
    bool _S101 = (_S100.hit.instance_index) == _S91;
    if(_S101)
    {
        float _S102 = distance_1(_S100.x1, _S93);
        float _S103 = (&dom_2->hit)->distance * 8.0f;
        uint2  _S104 = (fcptRenderSize());
        _S87 = _S102 <= (_S103 / float(_S104.x));
    }
    else
    {
        _S87 = false;
    }
    if(_S87)
    {
        return _S96;
    }
    int2  _S105 = p_3 + _S96;
    float2  _S106 = make_float2 ((float)_S105.x, (float)_S105.y);
    float2  _S107 = _S106 + make_float2 (1.0f);
    float2  _S108 = pixelOf_0(_S100.x1, false);
    float2  _S109 = floor_0(_S107 - _S108);
    int2  _S110 = make_int2 ((int)_S109.x, (int)_S109.y);
    int2  _S111 = make_int2 (int(-1));
    bool _S112 = previousValid_0(_S110);
    int2  _S113 = _slang_select(_S112, _S110,_S111);
    return _S113;
}

static __device__ Shift temporalShiftAt_0(int2  p_4, int2  q_2, uint t_3)
{
    ShiftJob _S114 = (ShiftJob{});
    ShiftJob job_2 = _S114;
    bool _S115 = temporalJob_0(p_4, q_2, t_3, &job_2, true);
    bool _S116 = !_S115;
    if(_S116)
    {
        return Shift_x24init_0(make_float3 (0.0f), 0.0f);
    }
    bool _S117 = t_3 == 1U;
    if(_S117)
    {
        Shift _S118 = (fcptShiftPrevious(((&job_2)->dom), ((&job_2)->r)));
        return _S118;
    }
    Domain _S119 = (&job_2)->dom;
    Reservoir _S120 = (&job_2)->r;
    Shift _S121 = passShift_0(&_S119, &_S120);
    return _S121;
}

static __device__ int2  storedNeighbor_0(int2  p_5)
{
    int2  _S122 = (fcptLoadTemporalNeighbor((p_5)));
    return _S122;
}

static __device__ int2  sampleNeighbor_0(int2  p_6, uint seed_1)
{
    bool _S123 = (fcptSceneUnchanged());
    if(_S123)
    {
        int2  _S124 = make_int2 (int(-1));
        bool _S125 = previousValid_0(p_6);
        int2  _S126 = _slang_select(_S125, p_6,_S124);
        return _S126;
    }
    float3  _S127 = make_float3 (0.0f);
    float2  _S128 = make_float2 (0.0f);
    FKHit _S129 = Hit_x24init_0(_S128, 0U, 0U, 0U, 0.0f);
    Domain _S130 = Domain_x24init_0(_S127, _S127, &_S129, 0.0f, 0.0f, _S128);
    Domain dom_3 = _S130;
    uint2  _S131 = (fcptRenderSize());
    int2  _S132 = make_int2 ((int)_S131.x, (int)_S131.y);
    bool _S133 = any_0(p_6 >= _S132);
    bool _S134;
    if(_S133)
    {
        _S134 = true;
    }
    else
    {
        bool _S135 = (fcptStoredDomainInitial((p_6), (seed_1), (&dom_3)));
        _S134 = !_S135;
    }
    if(_S134)
    {
        return make_int2 (int(-1));
    }
    Domain _S136 = dom_3;
    int2  _S137 = temporalNeighbor_0(p_6, &_S136, seed_1);
    return _S137;
}

static __device__ bool seedDomain_0(int2  p_7, uint seed_2, Domain * dom_4)
{
    bool _S138 = (fcptStoredDomainInitial((p_7), (seed_2), (dom_4)));
    return _S138;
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
    FKRay _S139;
    (&_S139)->origin = origin_0;
    (&_S139)->unit_direction = unit_direction_0;
    return _S139;
}

static __device__ float3  skyRadiance_0(float3  origin_1, FKSurface * surface_0, bool is_inside_1, float3  dir_1, ShadowContext * context_0, uint random_state_0)
{
    bool _S140 = wrongSide_0(is_inside_1, false, dir_1, surface_0->geometry_n);
    bool _S141 = is_inside_1 != _S140;
    float _S142 = surface_0->geometry_offset;
    float3  _S143 = surface_0->smooth_n;
    float3  _S144 = - surface_0->smooth_n;
    float3  _S145 = _slang_select(_S141, _S144,_S143);
    FKRay _S146 = Ray_x24init_0(origin_1 + make_float3 (_S142) * _S145, dir_1);
    bool _S147 = (dot_0(context_0->side, dir_1)) > 0.0f;
    bool _S148 = (fcptWorldReadsPath());
    float3  world_0;
    if(_S148)
    {
        float3  _S149 = make_float3 (1.0f);
        world_0 = _S149;
    }
    else
    {
        float3  _S150 = (fcptEnvMapSample((dir_1), (0U), (3U)));
        world_0 = _S150;
    }
    float3  _S151 = context_0->extinction_behind;
    float3  _S152 = context_0->extinction_front;
    float3  _S153 = _slang_select(_S147, _S152,_S151);
    uint _S154 = context_0->fillings.x;
    uint _S155 = context_0->fillings.y;
    uint _S156 = _slang_select(_S147, _S155,_S154);
    uint _S157 = context_0->depth;
    uint _S158 = context_0->lobe;
    bool _S159 = context_0->surface;
    bool _S160;
    if(_S159)
    {
        _S160 = !context_0->fiber;
    }
    else
    {
        _S160 = false;
    }
    float _S161 = context_0->length;
    float _S162 = context_0->width;
    FKHit _S163 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
    float3  _S164 = (fcptShadowTransmittanceIn((_S146), (4.294967296e+09f), (_S153), (_S156), (random_state_0), (_S157), (_S158), (_S160), (_S161), (_S162), (_S163), (_S163)));
    return world_0 * _S164;
}

static __device__ uint searchCDF_0(uint2  start_2, uint2  step_0, uint count_0, float u_0)
{
    uint _S165 = count_0 - 1U;
    uint low_0 = 0U;
    uint high_0 = _S165;
    for(;;)
    {
        if(low_0 < high_0)
        {
        }
        else
        {
            break;
        }
        uint _S166 = (low_0 + high_0) / 2U;
        float4  _S167 = (fcptEnvironmentCdf((start_2 + step_0 * make_uint2 (_S166))));
        bool _S168 = (_S167.x) > u_0;
        if(_S168)
        {
            high_0 = _S166;
        }
        else
        {
            uint _S169 = _S166 + 1U;
            low_0 = _S169;
        }
    }
    return low_0;
}

static __device__ float3  skyFrame_0(float3  dir_2)
{
    float3  _S170 = make_float3 (- dir_2.x, dir_2.z, dir_2.y);
    bool _S171 = ((true));
    float3  _S172 = _slang_select(_S171, _S170,dir_2);
    return _S172;
}

__device__ float shadowLength(float3  shadow_0)
{
    return length_0(shadow_0) * 0.99989998340606689f;
}

static __device__ float3  lightTransmittance_0(float3  origin_2, float3  smooth_n_0, float geometry_offset_0, float3  light_dir_0, ShadowContext * context_1, uint random_state_1, FKHit * light_0)
{
    float3  _S173 = ((((light_dir_0)) * make_float3(rnorm3df(((light_dir_0)).x, ((light_dir_0)).y, ((light_dir_0)).z))));
    bool _S174 = (dot_0(smooth_n_0, _S173)) < 0.0f;
    if(_S174)
    {
        return make_float3 (0.0f);
    }
    float3  _S175 = make_float3 (geometry_offset_0) * smooth_n_0;
    float3  _S176 = origin_2 + _S175;
    FKRay _S177 = Ray_x24init_0(_S176, _S173);
    bool _S178 = (dot_0(context_1->side, light_dir_0 + _S175)) > 0.0f;
    bool _S179 = context_1->fiber;
    FKHit left_0;
    if(_S179)
    {
        FKHit _S180 = context_1->own;
        left_0 = _S180;
    }
    else
    {
        FKHit _S181 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
        left_0 = _S181;
    }
    float _S182 = shadowLength(light_dir_0);
    float3  _S183 = context_1->extinction_behind;
    float3  _S184 = context_1->extinction_front;
    float3  _S185 = _slang_select(_S178, _S184,_S183);
    uint _S186 = context_1->fillings.x;
    uint _S187 = context_1->fillings.y;
    uint _S188 = _slang_select(_S178, _S187,_S186);
    uint _S189 = context_1->depth;
    uint _S190 = context_1->lobe;
    bool _S191 = context_1->surface;
    bool _S192;
    if(_S191)
    {
        _S192 = !_S179;
    }
    else
    {
        _S192 = false;
    }
    float3  _S193 = (fcptShadowTransmittanceIn((_S177), (_S182), (_S185), (_S188), (random_state_1), (_S189), (_S190), (_S192), (context_1->length), (context_1->width), (left_0), (*light_0)));
    return _S193;
}

static __device__ float3  cross_0(float3  left_1, float3  right_0)
{
    float _S194 = left_1.y;
    float _S195 = right_0.z;
    float _S196 = left_1.z;
    float _S197 = right_0.y;
    float _S198 = right_0.x;
    float _S199 = left_1.x;
    return make_float3 (_S194 * _S195 - _S196 * _S197, _S196 * _S198 - _S199 * _S195, _S199 * _S197 - _S194 * _S198);
}

__device__ float3  tangentToWorld(float3  v_0, float3  n_0)
{
    float3  a_1 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S200 = (F32_abs((dot_0(n_0, a_1)))) > 0.9999847412109375f;
    float3  a_2;
    if(_S200)
    {
        float3  _S201 = make_float3 (1.0f, 0.0f, 0.0f);
        a_2 = _S201;
    }
    else
    {
        a_2 = a_1;
    }
    float3  _S202 = cross_0(n_0, a_2);
    float3  _S203 = ((((_S202)) * make_float3(rnorm3df(((_S202)).x, ((_S202)).y, ((_S202)).z))));
    float3  _S204 = cross_0(n_0, _S203);
    return make_float3 (v_0.x) * _S203 + make_float3 (v_0.y) * n_0 + make_float3 (v_0.z) * _S204;
}

__device__ Matrix<float, 3, 3>  softDisk(float3  c_0, float r_2, float3  p_8)
{
    float3  _S205 = c_0 - p_8;
    float3  _S206 = ((((_S205)) * make_float3(rnorm3df(((_S205)).x, ((_S205)).y, ((_S205)).z))));
    float3  _S207 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), _S206);
    float3  _S208 = c_0 + make_float3 (r_2) * _S207;
    float3  _S209 = tangentToWorld(make_float3 (0.0f, 0.0f, 1.0f), _S206);
    return makeMatrix<float, 3, 3> (c_0, _S208, c_0 + make_float3 (r_2) * _S209);
}

static __device__ Matrix<float, 3, 3>  lightShape_0(uint4  leaf_0, uint triangle_index_1, uint shape_0, float3  p_9)
{
    bool _S210 = shape_0 == 3U;
    if(_S210)
    {
        FKLight _S211 = (fcptLight((leaf_0.y)));
        Matrix<float, 3, 3>  _S212 = softDisk(_S211.position, _S211.variance, p_9);
        return _S212;
    }
    Matrix<float, 3, 3>  _S213 = (fcptWorldTriangle((leaf_0.y), (triangle_index_1)));
    return _S213;
}

__device__ float sine(float c_1)
{
    return (F32_sqrt(((F32_max((1.0f - c_1 * c_1), (0.0f))))));
}

__device__ float cosSubClamped(float sin_a_0, float cos_a_0, float sin_b_0, float cos_b_0)
{
    float _S214 = cos_a_0 * cos_b_0 + sin_a_0 * sin_b_0;
    bool _S215 = cos_a_0 > cos_b_0;
    float _S216 = _slang_select(_S215, 1.0f,_S214);
    return _S216;
}

__device__ float importance(LightNode node_0, float3  p_10, float3  normal_0)
{
    float3  _S217 = (node_0.low + node_0.high) * make_float3 (0.5f);
    float3  _S218 = node_0.high - node_0.low;
    float3  _S219 = p_10 - _S217;
    float3  _S220 = ((((_S219)) * make_float3(rnorm3df(((_S219)).x, ((_S219)).y, ((_S219)).z))));
    float _S221 = dot_0(_S219, _S219);
    float _S222 = dot_0(_S218, _S218) / 4.0f;
    float _S223 = (F32_abs((dot_0(node_0.w, _S220))));
    float _S224 = sine(node_0.cos_theta_o);
    float _S225 = (F32_sqrt(((F32_max((1.0f - _S222 / _S221), (0.0f))))));
    bool _S226 = _S221 < _S222;
    float _S227 = _slang_select(_S226, -1.0f,_S225);
    float _S228 = sine(_S227);
    float _S229 = sine(_S223);
    float _S230 = cosSubClamped(_S229, _S223, _S224, node_0.cos_theta_o);
    float _S231 = sine(_S223);
    float _S232 = _S231 * node_0.cos_theta_o - _S223 * _S224;
    bool _S233 = _S223 > (node_0.cos_theta_o);
    float _S234 = _slang_select(_S233, 0.0f,_S232);
    float _S235 = cosSubClamped(_S234, _S230, _S228, _S227);
    bool _S236 = _S235 <= 0.0f;
    if(_S236)
    {
        return 0.0f;
    }
    float _S237 = - dot_0(_S220, normal_0);
    float _S238 = node_0.phi * _S235 / (F32_max((_S221), (_S222)));
    float _S239 = sine(_S237);
    float _S240 = cosSubClamped(_S239, _S237, _S228, _S227);
    bool _S241 = (dot_0(normal_0, normal_0)) == 0.0f;
    float _S242 = _slang_select(_S241, 1.0f,_S240);
    return (F32_max((_S238 * _S242), (0.0f)));
}

__device__ __forceinline__ float childShare(LightNode first_0, LightNode second_0, float3  p_11, float3  normal_1, uint child_0)
{
    float _S243 = importance(first_0, p_11, normal_1);
    float _S244 = importance(second_0, p_11, normal_1);
    float2  _S245 = make_float2 (_S243, _S244);
    float _S246 = _slang_vector_get_element(_S245, child_0) / (_S243 + _S244);
    bool _S247 = _slang_vector_get_element(_S245, child_0) > 0.0f;
    float _S248 = _slang_select(_S247, _S246,0.0f);
    return _S248;
}

__device__ float sphereDensity(float3  center_0, float radius_0, float3  p_12)
{
    float3  _S249 = center_0 - p_12;
    float _S250 = radius_0 * radius_0 / dot_0(_S249, _S249);
    bool _S251 = _S250 >= 1.0f;
    if(_S251)
    {
        return 0.07957746833562851f;
    }
    return (1.0f + (F32_sqrt((1.0f - _S250)))) / (6.28318548202514648f * _S250);
}

__device__ float solidAngle(float probability_0, float3  normal_2, float3  toward_0)
{
    float _S252 = dot_0(toward_0, toward_0);
    return 2.0f * probability_0 * _S252 * (F32_sqrt((_S252))) / (F32_abs((dot_0(normal_2, toward_0))));
}

static __device__ float lightPdf_0(float3  origin_3, float3  smooth_n_1, float3  start_3, uint j_0, float3  light_point_0)
{
    bool _S253 = j_0 == 4294967295U;
    if(_S253)
    {
        return 0.0f;
    }
    uint4  _S254 = (fcptLightTrail((j_0)));
    uint2  _S255 = uint2 {_S254.x, _S254.y};
    uint n_1 = 0U;
    uint2  trail_0 = _S255;
    float probability_1 = 1.0f;
    for(;;)
    {
        uint4  _S256 = (fcptLightNode((n_1)));
        if((_S256.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S257 = (fcptLightSecond((n_1)));
        uint _S258 = n_1 + 1U;
        LightNode _S259 = (fcptLightBounds((_S258)));
        LightNode _S260 = (fcptLightBounds((_S257)));
        uint _S261 = trail_0.x;
        uint _S262 = _S261 & 1U;
        float _S263 = childShare(_S259, _S260, origin_3, smooth_n_1, _S262);
        float probability_2 = probability_1 * _S263;
        bool _S264 = _S262 == 1U;
        uint _S265 = _slang_select(_S264, _S257,_S258);
        uint _S266 = trail_0.y;
        uint2  _S267 = make_uint2 ((_S261 >> 1U) | (_S266 << 31U), _S266 >> 1U);
        n_1 = _S265;
        trail_0 = _S267;
        probability_1 = probability_2;
    }
    bool _S268 = (fcptSlotLeaf((n_1), (j_0)));
    bool _S269 = !_S268;
    bool _S270;
    if(_S269)
    {
        _S270 = true;
    }
    else
    {
        LightNode _S271 = (fcptLightBounds((n_1)));
        float _S272 = importance(_S271, origin_3, smooth_n_1);
        _S270 = !(_S272 > 0.0f);
    }
    if(_S270)
    {
        _S270 = true;
    }
    else
    {
        bool _S273 = (dot_0(smooth_n_1, smooth_n_1)) > 0.0f;
        if(_S273)
        {
            _S270 = !((dot_0(smooth_n_1, light_point_0 - origin_3)) > 0.0f);
        }
        else
        {
            _S270 = false;
        }
    }
    if(_S270)
    {
        return 0.0f;
    }
    uint4  _S274 = (fcptLightNode((n_1)));
    bool _S275 = (fcptLampsUsed());
    if(_S275)
    {
        _S270 = (_S274.x) == 2U;
    }
    else
    {
        _S270 = false;
    }
    uint _S276 = _S274.w;
    bool _S277 = (fcptLampsUsed());
    uint _S278 = _slang_select(_S277, _S276,0U);
    bool _S279;
    if(_S270)
    {
        _S279 = _S278 == 0U;
    }
    else
    {
        _S279 = false;
    }
    if(_S279)
    {
        FKLight _S280 = (fcptLight((_S274.y)));
        float _S281 = sphereDensity(_S280.position, _S280.variance, start_3);
        return probability_1 * _S281;
    }
    bool _S282 = !_S270;
    uint triangle_index_2;
    if(_S282)
    {
        uint _S283 = (fcptTriangleOffset((_S274.y)));
        uint _S284 = _S283 + _S274.z;
        triangle_index_2 = _S284;
    }
    else
    {
        triangle_index_2 = 4294967295U;
    }
    Matrix<float, 3, 3>  _S285 = lightShape_0(_S274, triangle_index_2, _S278, start_3);
    float3  _S286 = cross_0(_S285.rows[int(1)] - _S285.rows[int(0)], _S285.rows[int(2)] - _S285.rows[int(0)]);
    bool _S287 = _S278 == 1U;
    float _S288 = _slang_select(_S287, 8.0f,1.0f);
    bool _S289 = _S278 >= 2U;
    float _S290 = _slang_select(_S289, 6.28318548202514648f,_S288);
    float _S291 = solidAngle(probability_1, _S286 * make_float3 (_S290), light_point_0 - start_3);
    return _S291;
}

static __device__ float3  environment_0(float3  dir_3, uint depth_0, uint lobe_0)
{
    uint2  _S292 = (fcptEnvironmentMapSize());
    bool _S293 = all_0(_S292 > make_uint2 (1U));
    if(_S293)
    {
        float3  _S294 = (fcptEnvMapSample((dir_3), (depth_0), (lobe_0)));
        return _S294;
    }
    float3  _S295 = (fcptAmbient());
    return _S295;
}

static __device__ bool environmentMapped_0()
{
    uint2  _S296 = (fcptEnvironmentCdfSize());
    bool _S297 = !all_0(_S296 > make_uint2 (1U));
    if(_S297)
    {
        return false;
    }
    uint2  _S298 = (fcptEnvironmentMapSize());
    return all_0(_S298 > make_uint2 (1U));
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
    uint2  _S299 = (fcptEnvironmentCdfSize());
    uint2  _S300 = _S299 - make_uint2 (1U, 0U);
    float3  _S301 = skyFrame_0(dir_4);
    float2  _S302 = make_float2 ((F32_atan2((- _S301.z), (- _S301.x))) / 6.28318548202514648f + 0.5f, (F32_acos((clamp_0(_S301.y, -1.0f, 1.0f)))) / 3.14159274101257324f);
    float2  _S303 = make_float2 ((float)_S300.x, (float)_S300.y);
    float2  _S304 = _S302 * _S303;
    uint2  _S305 = make_uint2 ((uint)_S304.x, (uint)_S304.y);
    uint2  _S306 = min_0(_S305, _S300 - make_uint2 (1U));
    float4  _S307 = (fcptEnvironmentCdf((_S306)));
    float _S308 = _S307.y;
    uint _S309 = _S300.x;
    float4  _S310 = (fcptEnvironmentCdf((make_uint2 (_S309, _S306.y))));
    float _S311 = _S308 * _S310.y;
    return _S311 * float(_S309 * _S300.y) / (19.73921012878417969f * length_1(float2 {_S301.x, _S301.z}));
}

static __device__ float escapeWeight_0(float pdf_0, float3  dir_5)
{
    bool _S312 = pdf_0 <= 0.0f;
    bool _S313;
    if(_S312)
    {
        _S313 = true;
    }
    else
    {
        bool _S314 = environmentMapped_0();
        _S313 = !_S314;
    }
    if(_S313)
    {
        return 1.0f;
    }
    float _S315 = environmentPdf_0(dir_5);
    return pdf_0 / (pdf_0 + _S315);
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
    uint _S316 = hash(index_0);
    uint _S317 = hash(seed_3 ^ _S316);
    return _S317;
}

__device__ uint2  noiseOffset(uint k_0, uint size_0)
{
    return ((make_uint2 (k_0 * 3242174889U, k_0 * 2447445414U) >> make_uint2 (16U)) * make_uint2 (size_0)) >> make_uint2 (16U);
}

static __device__ uint noiseTexel_0(uint address_0, uint variable_0)
{
    uint _S318 = address_0 >> 22U;
    uint _S319 = _S318 / 32U;
    uint _S320 = (fkBlueNoiseSize());
    uint _S321 = variable_0 & 2147483647U;
    uint _S322 = stream(_S319, _S321);
    uint2  _S323 = make_uint2 (address_0 & 2047U, (address_0 >> 11U) & 2047U);
    uint2  _S324 = noiseOffset(_S321, _S320);
    uint2  _S325 = _S323 + _S324;
    uint2  _S326 = noiseOffset(4096U + _S319, _S320);
    uint2  _S327 = (_S325 + _S326 + make_uint2 (_S322, _S322 >> 16U)) & make_uint2 (_S320 - 1U);
    uint _S328 = (fkBlueNoise((_S327.x), (_S327.y), ((_S318 + ((_S319 * 2654435769U) >> 27U)) % 32U)));
    return _S328;
}

struct Random
{
    uint state;
    float value;
};

static __device__ Random Random_x24init_0(uint state_0, float value_0)
{
    Random _S329;
    (&_S329)->state = state_0;
    (&_S329)->value = value_0;
    return _S329;
}

__device__ Random pcg(uint state_1)
{
    uint _S330 = hash(state_1);
    float value_1 = float(_S330 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S330, value_1);
}

static __device__ float noiseValue_0(uint rank_0)
{
    return (float(rank_0 & 65535U) + 0.5f) / 6.5536e+04f;
}

__device__ __noinline__ float2  drawPair(uint address_1, uint variable_1)
{
    uint _S331 = noiseTexel_0(address_1, variable_1);
    bool _S332 = _S331 == 4294967295U;
    if(_S332)
    {
        uint _S333 = stream(address_1, variable_1);
        Random _S334 = pcg(_S333);
        Random _S335 = pcg(_S334.state);
        return make_float2 (_S334.value, _S335.value);
    }
    float _S336 = noiseValue_0(_S331);
    float _S337 = noiseValue_0(_S331 >> 16U);
    return make_float2 (_S336, _S337);
}

static __device__ SkySample SkySample_x24init_0(float3  dir_6, float3  radiance_0, float3  color_0, uint random_state_2)
{
    SkySample _S338;
    (&_S338)->dir = dir_6;
    (&_S338)->radiance = radiance_0;
    (&_S338)->color = color_0;
    (&_S338)->random_state = random_state_2;
    return _S338;
}

__device__ static const FixedArray<float, 243>  SPECTRAL_PRIMARIES_0 = { {
    0.028201999142766f, 9.99999997475242708e-07f, 0.97179698944091797f, 0.02820000052452087f, 0.0f, 0.97180002927780151f, 0.02819300070405006f, 0.0f, 0.97180700302124023f, 0.0281750001013279f, 0.0f, 0.9718250036239624f, 0.02813299931585789f, 0.0f, 0.97186702489852905f, 0.02804199978709221f, 0.0f, 0.9719579815864563f, 0.02786399982869625f, 0.0f, 0.97213602066040039f, 0.0275299996137619f, 0.0f, 0.9724699854850769f, 0.02692800015211105f, 0.0f, 0.97307199239730835f, 0.02592499926686287f, 0.0f, 0.97407501935958862f, 0.02444599941372871f, 0.0f, 0.97555398941040039f, 0.02258899994194508f, 0.0f, 0.97741097211837769f, 0.02068600058555603f, 0.0f, 0.97931402921676636f, 0.01939599961042404f, 0.0f, 0.98060399293899536f, 0.01972600072622299f, 0.0f, 0.9802740216255188f, 0.02305700071156025f, 0.0f, 0.97694301605224609f, 0.0282990001142025f, 0.00548999989405274f, 0.96621102094650269f, 0.02276800014078617f, 0.04560500010848045f, 0.93162697553634644f, 0.0118180001154542f, 0.11352799832820892f, 0.87465399503707886f, 0.00192399998195469f, 0.20037899911403656f, 0.79769700765609741f, 0.0f, 0.29692500829696655f, 0.70307499170303345f, 0.0f, 0.40064999461174011f, 0.5993499755859375f, 0.0f, 0.50742298364639282f, 0.49257698655128479f, 0.0f, 0.61289197206497192f, 0.38710799813270569f, 0.0f, 0.71311402320861816f, 0.28688600659370422f, 0.0f, 0.8042140007019043f, 0.1957859992980957f, 0.0f, 0.88220900297164917f, 0.11779099702835083f, 0.0f, 0.94313102960586548f, 0.05686900019645691f, 0.0f, 0.98336499929428101f, 0.01663500070571899f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99855601787567139f, 0.00144400005228817f, 0.0f, 0.97892600297927856f, 0.02107400074601173f, 0.03028500080108643f, 0.92923498153686523f, 0.04047999903559685f, 0.10447199642658234f, 0.84615302085876465f, 0.04937500134110451f, 0.21104000508785248f, 0.73897498846054077f, 0.04998499900102615f, 0.33820000290870667f, 0.61719298362731934f, 0.04460699856281281f, 0.47420701384544373f, 0.49019300937652588f, 0.03559999912977219f, 0.60847699642181396f, 0.3664110004901886f, 0.02511199936270714f, 0.73185497522354126f, 0.25317299365997314f, 0.01497200038284063f, 0.83687901496887207f, 0.15642799437046051f, 0.00669299997389317f, 0.91802400350570679f, 0.08053100109100342f, 0.00144499994348735f, 0.97194302082061768f, 0.02805699966847897f, 0.0f, 0.99879997968673706f, 0.00120000005699694f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999701976776123f, 9.99999997475242708e-07f, 1.99999999495048542e-06f, 0.99999499320983887f, 1.99999999495048542e-06f, 3.00000010611256585e-06f, 0.99999302625656128f, 1.99999999495048542e-06f, 4.99999987368937582e-06f, 0.99998897314071655f, 3.99999998990097083e-06f, 7.00000009601353668e-06f, 0.9999840259552002f, 6.00000021222513169e-06f, 0.00000999999974738f, 0.99997901916503906f, 0.0000079999999798f, 0.00001299999985349f, 0.99997401237487793f, 0.00000999999974738f, 0.0000159999999596f, 0.99997299909591675f, 0.00001200000042445f, 0.00001499999962107f, 0.99996697902679443f, 0.00001499999962107f, 0.00001800000063668f, 0.9999690055847168f, 0.00001499999962107f, 0.0000159999999596f, 0.9999619722366333f, 0.00001700000029814f, 0.00002099999983329f
} };
__device__ float upsample(float3  rgb_0, float wavelength_0)
{
    float _S339 = clamp_0((wavelength_0 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S340 = (U32_min((uint(_S339)), (79U)));
    uint _S341 = 3U * _S340;
    float3  _S342 = make_float3 (SPECTRAL_PRIMARIES_0[_S341], SPECTRAL_PRIMARIES_0[_S341 + 1U], SPECTRAL_PRIMARIES_0[_S341 + 2U]);
    float3  _S343 = make_float3 (SPECTRAL_PRIMARIES_0[_S341 + 3U], SPECTRAL_PRIMARIES_0[_S341 + 4U], SPECTRAL_PRIMARIES_0[_S341 + 5U]);
    return dot_0(rgb_0, _S342 + (_S343 - _S342) * make_float3 (_S339 - float(_S340)));
}

__device__ BSDFMaterial atWavelength(BSDFMaterial material_0, float wavelength_1)
{
    BSDFMaterial at_0 = material_0;
    float _S344 = upsample(material_0.albedo, wavelength_1);
    float3  _S345 = make_float3 (_S344);
    (&at_0)->albedo = _S345;
    float _S346 = upsample(material_0.emissive, wavelength_1);
    float3  _S347 = make_float3 (_S346);
    (&at_0)->emissive = _S347;
    float _S348 = upsample(material_0.absorption, wavelength_1);
    float3  _S349 = make_float3 (_S348);
    (&at_0)->absorption = _S349;
    float _S350 = upsample(material_0.specular_tint, wavelength_1);
    float3  _S351 = make_float3 (_S350);
    (&at_0)->specular_tint = _S351;
    float _S352 = upsample(material_0.translucent, wavelength_1);
    float3  _S353 = make_float3 (_S352);
    (&at_0)->translucent = _S353;
    float _S354 = upsample(material_0.sheen, wavelength_1);
    float3  _S355 = make_float3 (_S354);
    (&at_0)->sheen = _S355;
    float _S356 = upsample(material_0.coat_tint, wavelength_1);
    float3  _S357 = make_float3 (_S356);
    (&at_0)->coat_tint = _S357;
    return at_0;
}

__device__ BSDFMaterial pathMaterial(BSDFMaterial material_1, float wavelength_2)
{
    bool _S358 = wavelength_2 > 0.0f;
    BSDFMaterial at_1;
    if(_S358)
    {
        BSDFMaterial _S359 = atWavelength(material_1, wavelength_2);
        at_1 = _S359;
    }
    else
    {
        at_1 = material_1;
    }
    return at_1;
}

static __device__ float3  negate_0(float3  x_12)
{
    return - x_12;
}

static __device__ float sign_0(float e_0)
{
    bool _S360 = e_0 < 0.0f;
    float _S361 = _slang_select(_S360, -1.0f,0.0f);
    bool _S362 = e_0 > 0.0f;
    float _S363 = _slang_select(_S362, 1.0f,_S361);
    return _S363;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S364;
    (&_S364)->tangent = tangent_0;
    (&_S364)->alphas = alphas_0;
    return _S364;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_2, float3  n_i_0)
{
    float3  _S365;
    float _S366 = material_2.roughness;
    float _S367 = _S366 * _S366;
    bool _S368 = (material_2.anisotropy) == 0.0f;
    bool _S369;
    if(_S368)
    {
        _S369 = true;
    }
    else
    {
        _S369 = !(_S367 > 0.0f);
    }
    if(_S369)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    for(;;)
    {
        float3  _S370 = material_2.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_2.tangent));
        bool _S371 = (dot_0(_S370, _S370)) > 0.0f;
        if(_S371)
        {
            float3  _S372 = ((((_S370)) * make_float3(rnorm3df(((_S370)).x, ((_S370)).y, ((_S370)).z))));
            _S365 = _S372;
            break;
        }
        float3  _S373 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
        float3  _S374 = ((((_S373)) * make_float3(rnorm3df(((_S373)).x, ((_S373)).y, ((_S373)).z))));
        _S365 = _S374;
        break;
    }
    float _S375 = 6.28318548202514648f * material_2.anisotropic_rotation;
    float _S376 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_2.anisotropy))))));
    float _S377 = 1.0f / _S376;
    bool _S378 = (material_2.anisotropy) < 0.0f;
    float _S379 = _slang_select(_S378, _S377,_S376);
    return AnisotropicFrame_x24init_0(_S365 * make_float3 ((F32_cos((_S375)))) + cross_0(n_i_0, _S365) * make_float3 ((F32_sin((_S375)))), make_float2 (_S367 / _S379, _S367 * _S379));
}

__device__ float3  anisotropicLocal(float3  w_0, float3  t_4, float3  n_2)
{
    return make_float3 (dot_0(w_0, t_4), dot_0(w_0, cross_0(n_2, t_4)), dot_0(w_0, n_2));
}

static __device__ float unshared_0(float x_13)
{
    return x_13;
}

__device__ float3  sampleGGXVNDF(float3  Ve_0, float alpha_0, float U1_0, float U2_0)
{
    float3  _S380 = make_float3 (alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z);
    float3  _S381 = ((((_S380)) * make_float3(rnorm3df(((_S380)).x, ((_S380)).y, ((_S380)).z))));
    float _S382 = _S381.x;
    float _S383 = _S381.y;
    float _S384 = _S382 * _S382 + _S383 * _S383;
    float3  _S385 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S386 = make_float3 (- _S383, _S382, 0.0f);
    float _S387 = (rsqrtf((_S384)));
    float3  _S388 = _S386 * make_float3 (_S387);
    bool _S389 = _S384 > 0.0f;
    float3  _S390 = _slang_select(_S389, _S388,_S385);
    float3  _S391 = cross_0(_S381, _S390);
    float _S392 = (F32_sqrt((U1_0)));
    float _S393 = 6.28318548202514648f * U2_0;
    float _S394 = _S392 * (F32_cos((_S393)));
    float t2_0 = _S392 * (F32_sin((_S393)));
    float _S395 = 0.5f * (1.0f + _S381.z);
    float t2_1 = (1.0f - _S395) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S394 * _S394)))))) + _S395 * t2_0;
    float3  _S396 = make_float3 (_S394) * _S390 + make_float3 (t2_1) * _S391;
    float _S397 = unshared_0(_S394);
    float _S398 = unshared_0(_S394);
    float3  _S399 = _S396 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S397 * _S398 - t2_1 * t2_1))))))) * _S381;
    float3  _S400 = make_float3 (alpha_0 * _S399.x, alpha_0 * _S399.y, (F32_max((0.0f), (_S399.z))));
    float3  _S401 = ((((_S400)) * make_float3(rnorm3df(((_S400)).x, ((_S400)).y, ((_S400)).z))));
    return _S401;
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_1, float3  n_i_1, float alpha_1, AnisotropicFrame frame_0, uint * random_state_3, uint first_1)
{
    float2  _S402 = drawPair(*random_state_3, first_1);
    bool _S403 = !((frame_0.alphas.x) > 0.0f);
    float3  tangent_1;
    float2  alphas_1;
    if(_S403)
    {
        float3  a_3 = make_float3 (0.0f, 1.0f, 0.0f);
        bool _S404 = (F32_abs((dot_0(n_i_1, a_3)))) > 0.9999847412109375f;
        if(_S404)
        {
            float3  _S405 = make_float3 (1.0f, 0.0f, 0.0f);
            tangent_1 = _S405;
        }
        else
        {
            tangent_1 = a_3;
        }
        float3  _S406 = cross_0(n_i_1, tangent_1);
        float3  _S407 = ((((_S406)) * make_float3(rnorm3df(((_S406)).x, ((_S406)).y, ((_S406)).z))));
        float2  _S408 = make_float2 (alpha_1);
        tangent_1 = _S407;
        alphas_1 = _S408;
    }
    else
    {
        tangent_1 = frame_0.tangent;
        alphas_1 = frame_0.alphas;
    }
    float3  _S409 = anisotropicLocal(v_1, tangent_1, n_i_1);
    float _S410 = alphas_1.x;
    float _S411 = alphas_1.y;
    float3  _S412 = sampleGGXVNDF(make_float3 (_S410 * _S409.x, _S411 * _S409.y, _S409.z), 1.0f, _S402.x, _S402.y);
    float3  _S413 = make_float3 (_S410 * _S412.x, _S411 * _S412.y, _S412.z);
    float3  _S414 = ((((_S413)) * make_float3(rnorm3df(((_S413)).x, ((_S413)).y, ((_S413)).z))));
    return make_float3 (_S414.x) * tangent_1 + make_float3 (_S414.y) * cross_0(n_i_1, tangent_1) + make_float3 (_S414.z) * n_i_1;
}

struct CoatFrame
{
    float3  normal;
    float alpha;
    float ior;
};

static __device__ CoatFrame CoatFrame_x24init_0(float3  normal_3, float alpha_2, float ior_0)
{
    CoatFrame _S415;
    (&_S415)->normal = normal_3;
    (&_S415)->alpha = alpha_2;
    (&_S415)->ior = ior_0;
    return _S415;
}

__device__ __forceinline__ CoatFrame coatFrame(BSDFMaterial material_3, float3  n_3)
{
    CoatFrame _S416 = CoatFrame_x24init_0(make_float3 (0.0f), 0.0f, 0.0f);
    bool _S417 = (material_3.coat) > 0.0f;
    CoatFrame frame_1;
    if(_S417)
    {
        float3  _S418 = material_3.coat_normal;
        bool _S419 = (dot_0(_S418, _S418)) > 0.0f;
        float3  n_c_0;
        if(_S419)
        {
            float3  _S420 = material_3.coat_normal;
            float3  _S421 = ((((_S420)) * make_float3(rnorm3df(((_S420)).x, ((_S420)).y, ((_S420)).z))));
            n_c_0 = _S421;
        }
        else
        {
            n_c_0 = n_3;
        }
        float _S422 = sign_0(dot_0(n_c_0, n_3));
        float _S423 = material_3.coat_roughness;
        CoatFrame _S424 = CoatFrame_x24init_0(n_c_0 * make_float3 (_S422), _S423 * _S423, (F32_max((material_3.coat_ior), (1.00999999046325684f))));
        frame_1 = _S424;
    }
    else
    {
        frame_1 = _S416;
    }
    return frame_1;
}

__device__ __forceinline__ float3  coatHalf(float3  v_2, CoatFrame coat_frame_0, uint random_state_4)
{
    bool _S425 = !((dot_0(coat_frame_0.normal, v_2)) > 0.0f);
    if(_S425)
    {
        return make_float3 (0.0f);
    }
    uint state_2 = random_state_4;
    float3  _S426 = sampleHalfVector(v_2, coat_frame_0.normal, coat_frame_0.alpha, AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f)), &state_2, 1U);
    return _S426;
}

static __device__ Facets Facets_x24init_0(float3  h_0, float3  coat_h_0)
{
    Facets _S427;
    (&_S427)->h = h_0;
    (&_S427)->coat_h = coat_h_0;
    return _S427;
}

__device__ __forceinline__ Facets drawFacets(float3  in_dir_0, float3  n_4, BSDFMaterial material_4, uint random_state_5)
{
    float3  _S428 = negate_0(in_dir_0);
    float _S429 = sign_0(dot_0(n_4, _S428));
    float3  _S430 = n_4 * make_float3 (_S429);
    uint state_3 = random_state_5;
    float _S431 = material_4.roughness;
    float _S432 = _S431 * _S431;
    AnisotropicFrame _S433 = anisotropicFrame(material_4, _S430);
    float3  _S434 = sampleHalfVector(_S428, _S430, _S432, _S433, &state_3, 0U);
    CoatFrame _S435 = coatFrame(material_4, _S430);
    float3  _S436 = coatHalf(_S428, _S435, random_state_5);
    return Facets_x24init_0(_S434, _S436);
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S437;
    (&_S437)->on = on_0;
    (&_S437)->albedo = albedo_0;
    return _S437;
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
__device__ __forceinline__ SheenProfile sheenProfile(float3  v_3, float3  n_i_2, BSDFMaterial material_5)
{
    SheenProfile _S438 = SheenProfile_x24init_0(false, 0.0f);
    float _S439 = rgb_to_greyscale(material_5.sheen);
    bool _S440 = _S439 > 0.0f;
    SheenProfile profile_0;
    if(_S440)
    {
        float _S441 = clamp_0((F32_sqrt(((F32_max((dot_0(n_i_2, v_3)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S442 = (U32_min((uint(_S441)), (22U)));
        float _S443 = (F32_sqrt((0.05000000074505806f)));
        float _S444 = (F32_sqrt((0.00999999977648258f)));
        bool _S445 = (material_5.velvet) > 0.0f;
        float _S446 = _slang_select(_S445, _S444,_S443);
        float _S447 = (clamp_0((F32_sqrt(((F32_max((material_5.sheen_roughness), (0.0f)))))), _S446, 1.0f) - _S446) / (1.0f - _S446) * 23.0f;
        uint _S448 = (U32_min((uint(_S447)), (22U)));
        uint _S449 = _S442 * 24U + _S448;
        float _S450 = _S441 - float(_S442);
        float _S451 = _S447 - float(_S448);
        if(_S445)
        {
            uint _S452 = _S449 + 24U;
            float _S453 = VELVET_ALBEDO_0[_S449] + (VELVET_ALBEDO_0[_S452] - VELVET_ALBEDO_0[_S449]) * _S450;
            uint _S454 = _S449 + 1U;
            float _S455 = VELVET_ALBEDO_0[_S454] + (VELVET_ALBEDO_0[_S452 + 1U] - VELVET_ALBEDO_0[_S454]) * _S450;
            SheenProfile _S456 = SheenProfile_x24init_0(true, _S453 + (_S455 - _S453) * _S451);
            profile_0 = _S456;
        }
        else
        {
            uint _S457 = _S449 + 24U;
            float _S458 = SHEEN_ALBEDO_0[_S449] + (SHEEN_ALBEDO_0[_S457] - SHEEN_ALBEDO_0[_S449]) * _S450;
            uint _S459 = _S449 + 1U;
            float _S460 = SHEEN_ALBEDO_0[_S459] + (SHEEN_ALBEDO_0[_S457 + 1U] - SHEEN_ALBEDO_0[_S459]) * _S450;
            SheenProfile _S461 = SheenProfile_x24init_0(true, (F32_exp((_S458 + (_S460 - _S458) * _S451))));
            profile_0 = _S461;
        }
    }
    else
    {
        profile_0 = _S438;
    }
    return profile_0;
}

static __device__ float3  max_0(float3  x_14, float3  y_4)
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
        *_slang_vector_get_element_ptr(&result_5, i_5) = (F32_max((_slang_vector_get_element(x_14, i_5)), (_slang_vector_get_element(y_4, i_5))));
        i_5 = i_5 + int(1);
    }
    return result_5;
}

static __device__ float3  min_1(float3  x_15, float3  y_5)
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
        *_slang_vector_get_element_ptr(&result_6, i_6) = (F32_min((_slang_vector_get_element(x_15, i_6)), (_slang_vector_get_element(y_5, i_6))));
        i_6 = i_6 + int(1);
    }
    return result_6;
}

static __device__ float3  clamp_1(float3  x_16, float3  minBound_1, float3  maxBound_1)
{
    return min_1(max_0(x_16, minBound_1), maxBound_1);
}

static __device__ float3  mix_0(float3  e1_0, float3  e2_0, float e3_0)
{
    return e1_0 * make_float3 (1.0f - e3_0) + e2_0 * make_float3 (e3_0);
}

__device__ __forceinline__ float3  coatSeries(CoatFrame coat_frame_1, BSDFMaterial material_6)
{
    float3  _S462 = make_float3 (0.0f);
    bool _S463 = (coat_frame_1.ior) > 0.0f;
    float3  series_0;
    if(_S463)
    {
        float _S464 = coat_frame_1.ior * coat_frame_1.ior;
        float _S465 = _S464 * _S464;
        float _S466 = coat_frame_1.ior - 1.0f;
        float _S467 = coat_frame_1.ior + 1.0f;
        float _S468 = _S464 - 1.0f;
        float _S469 = _S464 + 1.0f;
        float _S470 = _S465 - 1.0f;
        float _S471 = _S469 * _S470;
        float _S472 = 0.5f + _S466 * (3.0f * coat_frame_1.ior + 1.0f) / (6.0f * _S467 * _S467) + _S464 * _S468 * _S468 / (_S469 * _S469 * _S469) * (F32_log((_S466 / _S467))) - 2.0f * _S464 * coat_frame_1.ior * (_S464 + 2.0f * coat_frame_1.ior - 1.0f) / _S471 + 8.0f * _S465 * (_S465 + 1.0f) / (_S471 * _S470) * (F32_log((coat_frame_1.ior)));
        float _S473 = 1.0f - (1.0f - _S472) / _S464;
        float3  _S474 = make_float3 (1.0f) - material_6.albedo;
        float3  _S475 = clamp_1(material_6.albedo + _S474 / make_float3 (21.0f) - (make_float3 (1.0f) - material_6.specular_tint) * (material_6.albedo + _S474 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S462, make_float3 (1.0f));
        float3  _S476 = mix_0(material_6.albedo, _S475, material_6.metallic);
        float3  _S477 = material_6.coat_tint;
        float3  _S478 = _S477 * _S477 * make_float3 (1.0f - _S473) / (make_float3 (1.0f) - _S476 * make_float3 (_S473));
        series_0 = _S478;
    }
    else
    {
        series_0 = _S462;
    }
    return series_0;
}

__device__ __forceinline__ float3  reflectedHalf(float3  in_dir_1, float3  out_dir_0)
{
    float3  _S479 = negate_0(in_dir_1);
    float3  _S480 = _S479 + out_dir_0;
    float3  _S481 = ((((_S480)) * make_float3(rnorm3df(((_S480)).x, ((_S480)).y, ((_S480)).z))));
    return _S481;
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
    float _S482 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S483 = eta_i_0 / eta_o_0 * _S482;
    bool _S484 = _S483 < 1.0f;
    float kr_0;
    if(_S484)
    {
        float _S485 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S483 * _S483))))));
        bool _S486 = eta_i_0 == eta_o_0;
        float _S487 = _slang_select(_S486, cos_theta_0,_S485);
        float _S488 = eta_o_0 * cos_theta_0;
        float _S489 = eta_i_0 * _S487;
        float _S490 = (_S488 - _S489) / (_S488 + _S489);
        float _S491 = eta_i_0 * cos_theta_0;
        float _S492 = eta_o_0 * _S487;
        float _S493 = (_S491 - _S492) / (_S491 + _S492);
        float _S494 = (_S490 * _S490 + _S493 * _S493) / 2.0f;
        kr_0 = _S494;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

static __device__ float3  refract_0(float3  i_7, float3  n_5, float eta_0)
{
    float _S495 = dot_0(n_5, i_7);
    float _S496 = 1.0f - eta_0 * eta_0 * (1.0f - _S495 * _S495);
    if(_S496 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_7 - make_float3 (eta_0 * _S495 + (F32_sqrt((_S496)))) * n_5;
}

static __device__ float3  reflect_0(float3  i_8, float3  n_6)
{
    return i_8 - make_float3 (2.0f * dot_0(n_6, i_8)) * n_6;
}

__device__ float anisotropicG1(float3  w_1, float2  alphas_2)
{
    float _S497 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S497 / (_S497 + length_0(make_float3 (alphas_2.x * w_1.x, alphas_2.y * w_1.y, _S497)));
}

__device__ float smithG1(float alpha_3, float n_dot_x_0)
{
    bool _S498 = !(alpha_3 > 0.0f);
    if(_S498)
    {
        return 1.0f;
    }
    float _S499 = alpha_3 * alpha_3;
    return 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S499 + (1.0f - _S499) * n_dot_x_0 * n_dot_x_0))));
}

__device__ float maskingG1(float3  l_0, float3  n_i_3, float side_0, float alpha_4, AnisotropicFrame frame_2)
{
    bool _S500 = (frame_2.alphas.x) > 0.0f;
    if(_S500)
    {
        float3  _S501 = anisotropicLocal(l_0, frame_2.tangent, n_i_3 * make_float3 (side_0));
        float _S502 = anisotropicG1(_S501, frame_2.alphas);
        return _S502;
    }
    float _S503 = smithG1(alpha_4, (F32_max((side_0 * dot_0(n_i_3, l_0)), (0.0f))));
    return _S503;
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
    HalfTerms_0 _S504;
    (&_S504)->v_dot_h_0 = v_dot_h_1;
    (&_S504)->refracted_1 = refracted_2;
    (&_S504)->F_dielectric_0 = F_dielectric_1;
    (&_S504)->G1_l_0 = G1_l_1;
    return _S504;
}

struct CoatLayer_0
{
    float3  coat_0;
    float3  up_0;
    float3  through_0;
};

static __device__ CoatLayer_0 CoatLayer_x24init_0(float3  coat_1, float3  up_1, float3  through_1)
{
    CoatLayer_0 _S505;
    (&_S505)->coat_0 = coat_1;
    (&_S505)->up_0 = up_1;
    (&_S505)->through_0 = through_1;
    return _S505;
}

__device__ __forceinline__ float coatFresnel(float3  in_dir_2, float3  v_4, float3  coat_h_1, CoatFrame coat_frame_2, float eta_i_1, bool behind_0)
{
    float _S506 = dot_0(coat_frame_2.normal, reflect_0(in_dir_2, coat_h_1));
    float _S507 = (F32_abs((dot_0(v_4, coat_h_1))));
    float _S508 = eta_i_1 / coat_frame_2.ior * (F32_sqrt(((F32_max((1.0f - _S507 * _S507), (0.0f))))));
    float _S509 = (F32_sqrt(((F32_max((1.0f - _S508 * _S508), (0.0f))))));
    float _S510 = _slang_select(behind_0, _S509,_S507);
    float _S511 = _slang_select(behind_0, coat_frame_2.ior,1.0f);
    float _S512 = _slang_select(behind_0, 1.0f,coat_frame_2.ior);
    float _S513 = fresnel(_S510, _S511, _S512);
    float _S514 = smithG1(coat_frame_2.alpha, _S506);
    float _S515 = _S513 * _S514;
    bool _S516 = _S506 > 0.0f;
    float _S517 = _slang_select(_S516, _S515,0.0f);
    return _S517;
}

static __device__ Weights Weights_x24init_0(float v_dot_h_2, float3  refracted_3, float3  F_0, float reflect_weight_0, float3  diffuse_weight_0, float3  refract_weight_0, float p_diffuse_0, float p_reflect_0, float p_refract_0, float p_sheen_velvet_0, float p_toon_0, float3  sheen_0, float3  toon_0, float3  coat_2, float p_coat_0, float translucent_share_0)
{
    Weights _S518;
    (&_S518)->v_dot_h = v_dot_h_2;
    (&_S518)->refracted = refracted_3;
    (&_S518)->F = F_0;
    (&_S518)->reflect_weight = reflect_weight_0;
    (&_S518)->diffuse_weight = diffuse_weight_0;
    (&_S518)->refract_weight = refract_weight_0;
    (&_S518)->p_diffuse = p_diffuse_0;
    (&_S518)->p_reflect = p_reflect_0;
    (&_S518)->p_refract = p_refract_0;
    (&_S518)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S518)->p_toon = p_toon_0;
    (&_S518)->sheen = sheen_0;
    (&_S518)->toon = toon_0;
    (&_S518)->coat = coat_2;
    (&_S518)->p_coat = p_coat_0;
    (&_S518)->translucent_share = translucent_share_0;
    return _S518;
}

static __device__ bool any_1(bool3  x_17)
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
            result_7 = (bool((_slang_vector_get_element(x_17, i_9))));
        }
        i_9 = i_9 + int(1);
    }
    return result_7;
}

__device__ float translucentShare(BSDFMaterial material_7)
{
    float _S519 = rgb_to_greyscale(material_7.translucent);
    float _S520 = rgb_to_greyscale(material_7.albedo);
    float _S521 = _S519 / (_S520 + _S519);
    bool _S522 = _S519 > 0.0f;
    float _S523 = _slang_select(_S522, _S521,0.0f);
    return _S523;
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_3, float3  v_5, float3  n_i_4, float3  h_1, float3  coat_h_2, float3  ggx_n_0, float3  coat_n_0, AnisotropicFrame frame_3, SheenProfile sheen_profile_0, CoatFrame coat_frame_3, float3  coat_series_0, BSDFMaterial material_8, float eta_i_2, float eta_o_1)
{
    float _S524 = (F32_min(((F32_sqrt((material_8.specular_level))) * (F32_abs((eta_i_2 - eta_o_1))) / (eta_i_2 + eta_o_1)), (0.9999847412109375f)));
    float _S525 = _S524 * _S524;
    float _S526 = (1.0f + _S524) / (1.0f - _S524);
    float3  _S527 = make_float3 (1.0f);
    float3  _S528 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  scale_1;
    if(sheen_profile_0.on)
    {
        float _S529 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S530 = make_float3 (1.0f) - material_8.sheen * make_float3 (_S529);
        float _S531 = rgb_to_greyscale(material_8.sheen);
        float _S532 = _S531 * _S529;
        float3  _S533 = material_8.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S532;
        sheen_1 = _S533;
        scale_1 = _S530;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S528;
        scale_1 = _S527;
    }
    float _S534 = (F32_abs((material_8.toon.x)));
    bool _S535 = _S534 > 0.0f;
    float toon_component_0;
    float3  toon_1;
    if(_S535)
    {
        float _S536 = (F32_min((_S534), (1.0f)));
        float3  scale_2 = scale_1 * make_float3 (1.0f - _S536);
        float _S537 = rgb_to_greyscale(material_8.albedo);
        float _S538 = _S536 * _S537;
        float3  _S539 = make_float3 (_S536) * material_8.albedo;
        toon_component_0 = _S538;
        toon_1 = _S539;
        scale_1 = scale_2;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S528;
    }
    bool _S540 = (material_8.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S540)
    {
        float _S541 = frame_3.alphas.x;
        float _S542 = (F32_sqrt(((F32_min((_S541), (frame_3.alphas.y))))));
        bool _S543 = _S541 > 0.0f;
        float _S544 = _slang_select(_S543, _S542,material_8.roughness);
        float _S545 = _S544 * _S544;
        float _S546 = (F32_pow((_S545), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S545) / (1.0f + 1.28094995021820068f * _S545);
        bool _S547 = _S545 > 0.0f;
        float _S548 = _slang_select(_S547, _S546,0.0f);
        float _S549 = clamp_0(dot_0(n_i_4, v_5), 0.0f, 1.0f);
        float _S550 = _S545 * _S544;
        float _S551 = (F32_min((1.00064504146575928f - _S544 * (0.00375499995425344f + _S549 * (-0.04133399948477745f + _S549 * (-0.90938502550125122f + _S549 * 0.35275399684906006f))) - _S545 * (0.27602800726890564f + _S549 * (1.27023398876190186f + _S549 * 0.04740000143647194f)) - _S550 * (0.31452900171279907f - _S549 * 0.34830701351165771f) + _S550 * _S544 * 0.27229699492454529f), (1.0f)));
        float3  _S552 = make_float3 (1.0f) - material_8.albedo;
        float3  _S553 = clamp_1(material_8.albedo + _S552 / make_float3 (21.0f) - (make_float3 (1.0f) - material_8.specular_tint) * (material_8.albedo + _S552 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S528, _S527);
        float3  _S554 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - _S553 * make_float3 (_S548)), make_float3 (1.0f / (F32_max((_S551), (0.0000152587890625f)))));
        rebounce_0 = _S554;
    }
    else
    {
        rebounce_0 = _S527;
    }
    float _S555 = dot_0(h_1, v_5);
    float _S556 = (F32_abs((_S555)));
    bool _S557 = eta_i_2 > eta_o_1;
    float _S558 = _slang_select(_S557, _S526,1.0f);
    float _S559 = _slang_select(_S557, 1.0f,_S526);
    float _S560 = fresnel(_S556, _S558, _S559);
    float _S561 = eta_i_2 * eta_i_2;
    float _S562 = eta_o_1 * eta_o_1;
    bool _S563 = (_S561 * (1.0f - _S555 * _S555)) >= _S562;
    float3  _S564 = material_8.specular_tint * make_float3 (_S525);
    float3  _S565 = make_float3 (1.0f) - _S564;
    float _S566 = 1.0f - _S525;
    float3  _S567 = _S564 + _S565 * make_float3 (_S560 - _S525) / make_float3 (_S566);
    float3  _S568 = _slang_select(_S563, _S527,_S567);
    bool _S569 = (material_8.transmission) > 0.0f;
    bool _S570;
    if(_S569)
    {
        _S570 = !_S563;
    }
    else
    {
        _S570 = false;
    }
    float3  refracted_4;
    if(_S570)
    {
        float _S571 = eta_i_2 / eta_o_1;
        float3  _S572 = refract_0(in_dir_3, h_1, _S571);
        float3  _S573 = ((((_S572)) * make_float3(rnorm3df(((_S572)).x, ((_S572)).y, ((_S572)).z))));
        refracted_4 = _S573;
    }
    else
    {
        refracted_4 = _S528;
    }
    float _S574 = 1.0f - material_8.metallic;
    float _S575 = (1.0f - material_8.transmission) * _S574;
    bool _S576 = _S575 > 0.0f;
    float G1_l_2;
    if(_S576)
    {
        float _S577 = material_8.roughness;
        float _S578 = maskingG1(reflect_0(in_dir_3, h_1), n_i_4, 1.0f, _S577 * _S577, frame_3);
        G1_l_2 = _S578;
    }
    else
    {
        G1_l_2 = 0.0f;
    }
    HalfTerms_0 _S579 = HalfTerms_x24init_0(_S555, refracted_4, _S568, G1_l_2);
    CoatLayer_0 _S580 = CoatLayer_x24init_0(_S528, _S527, _S527);
    bool _S581 = (dot_0(coat_h_2, coat_h_2)) > 0.0f;
    CoatLayer_0 layer_0;
    if(_S581)
    {
        float _S582 = coatFresnel(in_dir_3, v_5, coat_h_2, coat_frame_3, eta_i_2, _S557);
        float _S583 = material_8.coat * _S582;
        float3  _S584 = material_8.coat_tint;
        float3  _S585 = _S584 * _S584;
        float3  _S586 = _slang_select(_S557, _S585,_S527);
        float3  _S587 = make_float3 (_S583) * _S586;
        float _S588 = 1.0f - _S582;
        bool _S589 = !_S557;
        float3  _S590 = _slang_select(_S589, coat_series_0,_S527);
        float3  _S591 = mix_0(_S527, make_float3 (_S588) * _S590, material_8.coat);
        float3  _S592 = mix_0(_S527, make_float3 (_S588) * material_8.coat_tint, material_8.coat);
        CoatLayer_0 _S593 = CoatLayer_x24init_0(_S587, _S591, _S592);
        layer_0 = _S593;
    }
    else
    {
        layer_0 = _S580;
    }
    float3  _S594 = scale_1 * layer_0.coat_0;
    float _S595 = rgb_to_greyscale(_S594);
    float3  F_metal_0;
    if(_S540)
    {
        float _S596 = (F32_min(((F32_abs((_S579.v_dot_h_0)))), (1.0f)));
        float _S597 = 1.0f - _S596;
        float _S598 = _S597 * _S597;
        float3  _S599 = make_float3 (1.0f) - material_8.albedo;
        float3  _S600 = material_8.albedo + _S599 * make_float3 (0.46266436576843262f);
        float3  _S601 = clamp_1(material_8.albedo + _S599 * make_float3 (_S598) * make_float3 (_S598) * make_float3 (_S597) - (make_float3 (1.0f) - material_8.specular_tint) * _S600 * make_float3 (_S596) * make_float3 (_S598) * make_float3 (_S598) * make_float3 (_S598) * make_float3 (17.65138435363769531f), _S528, _S527);
        F_metal_0 = _S601;
    }
    else
    {
        F_metal_0 = _S528;
    }
    float3  _S602 = mix_0(_S579.F_dielectric_0, F_metal_0 * rebounce_0, material_8.metallic);
    CoatLayer_0 _S603 = layer_0;
    float3  F_1 = _S602 * scale_1 * layer_0.up_0;
    float _S604 = rgb_to_greyscale(F_1);
    float3  _S605 = make_float3 (_S575) * (make_float3 (1.0f) - _S579.F_dielectric_0 * make_float3 (_S579.G1_l_0)) * scale_1;
    float3  _S606 = _S605 * _S603.up_0;
    float _S607 = material_8.transmission * _S574;
    float3  _S608 = make_float3 (_S607) * (make_float3 (1.0f) - _S579.F_dielectric_0) * scale_1;
    CoatLayer_0 _S609 = layer_0;
    float3  _S610 = _S608 * layer_0.through_0;
    float _S611 = (F32_max((_S604), (0.0f)));
    float _S612 = rgb_to_greyscale(_S606);
    float _S613 = (F32_max((_S612), (0.0f)));
    float _S614 = rgb_to_greyscale(_S610);
    float _S615 = length_0(_S579.refracted_1);
    float _S616 = sign_0(_S615);
    float _S617 = (F32_max((_S614 * _S616), (0.0f)));
    float _S618 = _S611 + _S613 + _S617 + toon_component_0 + _S595;
    float _S619 = (F32_min((sheen_component_0), (1.0f)));
    bool _S620 = sheen_component_0 > 0.0f;
    if(_S620)
    {
        _S570 = !(_S618 > 0.0f);
    }
    else
    {
        _S570 = false;
    }
    float _S621 = _slang_select(_S570, 1.0f,_S619);
    float _S622 = (1.0f - _S621) / (F32_max((_S618), (0.0000152587890625f)));
    float _S623 = _S613 * _S622;
    float _S624 = _S611 * _S622;
    float _S625 = _S617 * _S622;
    Weights _S626 = Weights_x24init_0(_S579.v_dot_h_0, _S579.refracted_1, F_1, 1.0f, _S606, _S610, _S623, _S624, _S625, _S621, toon_component_0 * _S622, sheen_1, toon_1, _S594, _S595 * _S622, 0.0f);
    bool _S627 = any_1(ggx_n_0 != h_1);
    Weights leaving_0;
    if(_S627)
    {
        float _S628 = dot_0(ggx_n_0, v_5);
        float _S629 = (F32_abs((_S628)));
        float _S630 = _slang_select(_S557, _S526,1.0f);
        float _S631 = _slang_select(_S557, 1.0f,_S526);
        float _S632 = fresnel(_S629, _S630, _S631);
        bool _S633 = (_S561 * (1.0f - _S628 * _S628)) >= _S562;
        float3  _S634 = _S564 + _S565 * make_float3 (_S632 - _S525) / make_float3 (_S566);
        float3  _S635 = _slang_select(_S633, _S527,_S634);
        if(_S569)
        {
            _S570 = !_S633;
        }
        else
        {
            _S570 = false;
        }
        if(_S570)
        {
            float _S636 = eta_i_2 / eta_o_1;
            float3  _S637 = refract_0(in_dir_3, ggx_n_0, _S636);
            float3  _S638 = ((((_S637)) * make_float3(rnorm3df(((_S637)).x, ((_S637)).y, ((_S637)).z))));
            refracted_4 = _S638;
        }
        else
        {
            refracted_4 = _S528;
        }
        if(_S576)
        {
            float _S639 = material_8.roughness;
            float _S640 = maskingG1(reflect_0(in_dir_3, ggx_n_0), n_i_4, 1.0f, _S639 * _S639, frame_3);
            G1_l_2 = _S640;
        }
        else
        {
            G1_l_2 = 0.0f;
        }
        HalfTerms_0 _S641 = HalfTerms_x24init_0(_S628, refracted_4, _S635, G1_l_2);
        float _S642 = rgb_to_greyscale(_S594);
        if(_S540)
        {
            float _S643 = (F32_min(((F32_abs((_S641.v_dot_h_0)))), (1.0f)));
            float _S644 = 1.0f - _S643;
            float _S645 = _S644 * _S644;
            float3  _S646 = make_float3 (1.0f) - material_8.albedo;
            float3  _S647 = material_8.albedo + _S646 * make_float3 (0.46266436576843262f);
            float3  _S648 = clamp_1(material_8.albedo + _S646 * make_float3 (_S645) * make_float3 (_S645) * make_float3 (_S644) - (make_float3 (1.0f) - material_8.specular_tint) * _S647 * make_float3 (_S643) * make_float3 (_S645) * make_float3 (_S645) * make_float3 (_S645) * make_float3 (17.65138435363769531f), _S528, _S527);
            F_metal_0 = _S648;
        }
        else
        {
            F_metal_0 = _S528;
        }
        float3  _S649 = mix_0(_S641.F_dielectric_0, F_metal_0 * rebounce_0, material_8.metallic);
        float3  F_2 = _S649 * scale_1 * _S603.up_0;
        float _S650 = rgb_to_greyscale(F_2);
        float3  _S651 = make_float3 (_S575) * (make_float3 (1.0f) - _S641.F_dielectric_0 * make_float3 (_S641.G1_l_0)) * scale_1 * _S603.up_0;
        float3  _S652 = make_float3 (_S607) * (make_float3 (1.0f) - _S641.F_dielectric_0) * scale_1 * _S609.through_0;
        float _S653 = (F32_max((_S650), (0.0f)));
        float _S654 = rgb_to_greyscale(_S651);
        float _S655 = (F32_max((_S654), (0.0f)));
        float _S656 = rgb_to_greyscale(_S652);
        float _S657 = sign_0(length_0(_S641.refracted_1));
        float _S658 = (F32_max((_S656 * _S657), (0.0f)));
        float _S659 = _S653 + _S655 + _S658 + toon_component_0 + _S642;
        if(_S620)
        {
            _S570 = !(_S659 > 0.0f);
        }
        else
        {
            _S570 = false;
        }
        float _S660 = _slang_select(_S570, 1.0f,_S619);
        float _S661 = (1.0f - _S660) / (F32_max((_S659), (0.0000152587890625f)));
        float _S662 = _S655 * _S661;
        float _S663 = _S653 * _S661;
        float _S664 = _S658 * _S661;
        Weights _S665 = Weights_x24init_0(_S641.v_dot_h_0, _S641.refracted_1, F_2, 1.0f, _S651, _S652, _S662, _S663, _S664, _S660, toon_component_0 * _S661, sheen_1, toon_1, _S594, _S642 * _S661, 0.0f);
        leaving_0 = _S665;
    }
    else
    {
        leaving_0 = _S626;
    }
    bool _S666 = any_1(coat_n_0 != coat_h_2);
    if(_S666)
    {
        _S570 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
    }
    else
    {
        _S570 = false;
    }
    Weights coated_0;
    if(_S570)
    {
        bool _S667 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
        if(_S667)
        {
            float _S668 = coatFresnel(in_dir_3, v_5, coat_n_0, coat_frame_3, eta_i_2, _S557);
            float _S669 = material_8.coat * _S668;
            float3  _S670 = material_8.coat_tint;
            float3  _S671 = _S670 * _S670;
            float3  _S672 = _slang_select(_S557, _S671,_S527);
            float3  _S673 = make_float3 (_S669) * _S672;
            float _S674 = 1.0f - _S668;
            bool _S675 = !_S557;
            float3  _S676 = _slang_select(_S675, coat_series_0,_S527);
            float3  _S677 = mix_0(_S527, make_float3 (_S674) * _S676, material_8.coat);
            float3  _S678 = mix_0(_S527, make_float3 (_S674) * material_8.coat_tint, material_8.coat);
            CoatLayer_0 _S679 = CoatLayer_x24init_0(_S673, _S677, _S678);
            layer_0 = _S679;
        }
        else
        {
            layer_0 = _S580;
        }
        float3  _S680 = scale_1 * layer_0.coat_0;
        float _S681 = rgb_to_greyscale(_S680);
        if(_S540)
        {
            float _S682 = (F32_min(((F32_abs((_S579.v_dot_h_0)))), (1.0f)));
            float _S683 = 1.0f - _S682;
            float _S684 = _S683 * _S683;
            float3  _S685 = make_float3 (1.0f) - material_8.albedo;
            float3  _S686 = material_8.albedo + _S685 * make_float3 (0.46266436576843262f);
            float3  _S687 = clamp_1(material_8.albedo + _S685 * make_float3 (_S684) * make_float3 (_S684) * make_float3 (_S683) - (make_float3 (1.0f) - material_8.specular_tint) * _S686 * make_float3 (_S682) * make_float3 (_S684) * make_float3 (_S684) * make_float3 (_S684) * make_float3 (17.65138435363769531f), _S528, _S527);
            F_metal_0 = _S687;
        }
        else
        {
            F_metal_0 = _S528;
        }
        float3  _S688 = mix_0(_S579.F_dielectric_0, F_metal_0 * rebounce_0, material_8.metallic);
        CoatLayer_0 _S689 = layer_0;
        float3  F_3 = _S688 * scale_1 * layer_0.up_0;
        float _S690 = rgb_to_greyscale(F_3);
        float3  _S691 = _S605 * _S689.up_0;
        float3  _S692 = _S608 * layer_0.through_0;
        float _S693 = (F32_max((_S690), (0.0f)));
        float _S694 = rgb_to_greyscale(_S691);
        float _S695 = (F32_max((_S694), (0.0f)));
        float _S696 = rgb_to_greyscale(_S692);
        float _S697 = sign_0(_S615);
        float _S698 = (F32_max((_S696 * _S697), (0.0f)));
        float _S699 = _S693 + _S695 + _S698 + toon_component_0 + _S681;
        if(_S620)
        {
            _S570 = !(_S699 > 0.0f);
        }
        else
        {
            _S570 = false;
        }
        float _S700 = _slang_select(_S570, 1.0f,_S619);
        float _S701 = (1.0f - _S700) / (F32_max((_S699), (0.0000152587890625f)));
        float _S702 = _S695 * _S701;
        float _S703 = _S693 * _S701;
        float _S704 = _S698 * _S701;
        Weights _S705 = Weights_x24init_0(_S579.v_dot_h_0, _S579.refracted_1, F_3, 1.0f, _S691, _S692, _S702, _S703, _S704, _S700, toon_component_0 * _S701, sheen_1, toon_1, _S680, _S681 * _S701, 0.0f);
        coated_0 = _S705;
    }
    else
    {
        coated_0 = _S626;
    }
    float _S706 = translucentShare(material_8);
    return Weights_x24init_0(leaving_0.v_dot_h, leaving_0.refracted, leaving_0.F, leaving_0.reflect_weight, _S626.diffuse_weight, leaving_0.refract_weight, _S626.p_diffuse, leaving_0.p_reflect, leaving_0.p_refract, _S626.p_sheen_velvet, _S626.p_toon, sheen_1, toon_1, coated_0.coat, coated_0.p_coat, _S706);
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_9, Weights w_2)
{
    float _S707 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S708 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S709 = 1.0f - w_2.translucent_share;
    bool _S710 = n_i_dot_l_0 < 0.0f;
    float _S711 = _slang_select(_S710, w_2.translucent_share,_S709);
    float _S712 = _S708 * _S711;
    bool _S713 = (w_2.translucent_share) > 0.0f;
    float _S714 = _slang_select(_S713, _S712,_S707);
    bool _S715 = n_i_dot_v_0 > 0.0f;
    float _S716 = _slang_select(_S715, _S714,0.0f);
    return _S716;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_1, float3  n_i_5, BSDFMaterial material_10, Weights w_3)
{
    bool _S717 = (dot_0(n_i_5, l_1)) < 0.0f;
    float3  _S718 = _slang_select(_S717, material_10.translucent,material_10.albedo);
    float _S719 = 1.0f - w_3.translucent_share;
    float _S720 = _slang_select(_S717, w_3.translucent_share,_S719);
    float3  _S721 = _S718 / make_float3 (_S720);
    bool _S722 = (w_3.translucent_share) > 0.0f;
    float3  _S723 = _slang_select(_S722, _S721,material_10.albedo);
    return w_3.diffuse_weight * _S723 / make_float3 (w_3.p_diffuse);
}

__device__ float anisotropicD(float3  h_2, float2  alphas_3)
{
    float _S724 = alphas_3.x;
    float _S725 = h_2.x / _S724;
    float _S726 = alphas_3.y;
    float _S727 = h_2.y / _S726;
    float _S728 = h_2.z;
    float _S729 = _S725 * _S725 + _S727 * _S727 + _S728 * _S728;
    return 1.0f / (F32_max((3.14159274101257324f * _S724 * _S726 * _S729 * _S729), (1.17549435082228751e-38f)));
}

__device__ float trowbridgeReitz(float alpha_5, float n_dot_h_0)
{
    float _S730 = alpha_5 * alpha_5;
    float _S731 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S730 * n_dot_h_0 * n_dot_h_0;
    return _S730 / (F32_max((3.14159274101257324f * _S731 * _S731), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_6, float3  h_3, float3  n_i_6, float n_i_dot_v_1, float alpha_6, AnisotropicFrame frame_4, float v_dot_h_3)
{
    float _S732 = dot_0(n_i_6, h_3);
    bool _S733 = (frame_4.alphas.x) > 0.0f;
    bool _S734;
    if(_S733)
    {
        float3  _S735 = anisotropicLocal(v_6, frame_4.tangent, n_i_6);
        float _S736 = anisotropicG1(_S735, frame_4.alphas);
        float3  _S737 = anisotropicLocal(h_3, frame_4.tangent, n_i_6);
        float _S738 = anisotropicD(_S737, frame_4.alphas);
        float _S739 = _S736 * _S738;
        float _S740 = _S739 * v_dot_h_3 / n_i_dot_v_1;
        bool _S741 = v_dot_h_3 > 0.0f;
        if(_S741)
        {
            _S734 = _S732 > 0.0f;
        }
        else
        {
            _S734 = false;
        }
        if(_S734)
        {
            _S734 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S734 = false;
        }
        float _S742 = _slang_select(_S734, _S740,0.0f);
        return _S742;
    }
    float _S743 = smithG1(alpha_6, n_i_dot_v_1);
    float _S744 = _S743 * v_dot_h_3;
    float _S745 = trowbridgeReitz(alpha_6, _S732);
    float _S746 = _S744 * _S745 / n_i_dot_v_1;
    bool _S747 = alpha_6 > 0.0f;
    if(_S747)
    {
        _S734 = v_dot_h_3 > 0.0f;
    }
    else
    {
        _S734 = false;
    }
    if(_S734)
    {
        _S734 = _S732 > 0.0f;
    }
    else
    {
        _S734 = false;
    }
    if(_S734)
    {
        _S734 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S734 = false;
    }
    float _S748 = _slang_select(_S734, _S746,0.0f);
    return _S748;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_0, Weights w_4, float eta_i_3, float eta_o_2)
{
    float _S749 = eta_i_3 * w_4.v_dot_h + eta_o_2 * l_dot_h_0;
    float _S750 = w_4.p_refract * pdf_h_0 * eta_o_2 * eta_o_2 * (F32_abs((l_dot_h_0))) / (_S749 * _S749);
    bool _S751 = eta_i_3 != eta_o_2;
    bool _S752;
    if(_S751)
    {
        _S752 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S752 = false;
    }
    float _S753 = _slang_select(_S752, _S750,0.0f);
    return _S753;
}

static __device__ float3  sqrt_0(float3  x_18)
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
        *_slang_vector_get_element_ptr(&result_8, i_10) = (F32_sqrt((_slang_vector_get_element(x_18, i_10))));
        i_10 = i_10 + int(1);
    }
    return result_8;
}

__device__ __forceinline__ float3  refractBSDF(float G1_l_3, BSDFMaterial material_11, Weights w_5)
{
    bool _S754 = (material_11.ior) == 1.0f;
    float _S755 = _slang_select(_S754, 1.0f,G1_l_3);
    return w_5.refract_weight * make_float3 (_S755) * sqrt_0(material_11.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_1, Weights w_6)
{
    float _S756 = w_6.p_reflect * pdf_h_1 / (4.0f * w_6.v_dot_h);
    bool _S757 = pdf_h_1 > 0.0f;
    float _S758 = _slang_select(_S757, _S756,0.0f);
    return _S758;
}

__device__ __forceinline__ float3  reflectBSDF(float G1_l_4, Weights w_7)
{
    float3  _S759 = make_float3 (0.0f);
    float3  _S760 = make_float3 (w_7.reflect_weight * G1_l_4) * w_7.F / make_float3 (w_7.p_reflect);
    bool _S761 = (w_7.p_reflect) > 0.0f;
    float3  _S762 = _slang_select(_S761, _S760,_S759);
    return _S762;
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_8)
{
    float _S763 = w_8.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S764 = n_i_dot_l_1 > 0.0f;
    bool _S765;
    if(_S764)
    {
        _S765 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S765 = false;
    }
    float _S766 = _slang_select(_S765, _S763,0.0f);
    return _S766;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_7, float3  h_4, float3  n_i_7, BSDFMaterial material_12, Weights w_9)
{
    float _S767 = dot_0(n_i_7, h_4);
    float _S768 = (F32_max((dot_0(n_i_7, l_2)), (0.0f)));
    float _S769 = (F32_max((dot_0(n_i_7, v_7)), (0.0f)));
    bool _S770 = (material_12.velvet) > 0.0f;
    float f_1;
    if(_S770)
    {
        float _S771 = (F32_max((material_12.sheen_roughness), (0.00999999977648258f)));
        float _S772 = _S771 * _S771;
        float _S773 = (F32_max((1.0f - _S767 * _S767), (0.0000152587890625f)));
        float _S774 = (F32_exp((- _S767 * _S767 / (_S773 * _S772)))) / (3.14159274101257324f * _S772 * _S773 * _S773) * (F32_min((1.0f), (2.0f * _S767 * (F32_min((_S768), (_S769))) / (F32_max(((F32_abs((dot_0(h_4, v_7))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S768 * _S769), (0.0000152587890625f)));
        f_1 = _S774;
    }
    else
    {
        float _S775 = 1.0f / (F32_max((material_12.sheen_roughness), (0.05000000074505806f)));
        float _S776 = (2.0f + _S775) * (F32_pow(((F32_max((1.0f - _S767 * _S767), (0.0f)))), (0.5f * _S775))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S768 + _S769 - _S768 * _S769)), (0.0000152587890625f)));
        f_1 = _S776;
    }
    return w_9.sheen * make_float3 (f_1 * _S768 * 2.0f * 3.14159274101257324f / w_9.p_sheen_velvet);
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

__device__ __forceinline__ float toonP(float t_5, float a_4, float s_0)
{
    float _S777 = (F32_max((1.0f - (t_5 - a_4) / (F32_max((s_0), (0.0000152587890625f)))), (0.0f)));
    bool _S778 = t_5 < a_4;
    float _S779 = _slang_select(_S778, 1.0f,_S777);
    return _S779;
}

__device__ __forceinline__ float toonIntegral(float t_6, float a_5, float s_1, bool glossy_0)
{
    float _S780 = (F32_min((t_6), (a_5)));
    float _S781 = (F32_sin((_S780)));
    float _S782 = _S781 * _S781 / 2.0f;
    float _S783 = 1.0f - (F32_cos((_S780)));
    float _S784 = _slang_select(glossy_0, _S783,_S782);
    bool _S785 = t_6 > a_5;
    bool _S786;
    if(_S785)
    {
        _S786 = s_1 > 0.0f;
    }
    else
    {
        _S786 = false;
    }
    float integral_0;
    if(_S786)
    {
        if(glossy_0)
        {
            float _S787 = (F32_cos((a_5)));
            float _S788 = (F32_cos((t_6)));
            float integral_1 = _S784 + ((1.0f + a_5 / s_1) * (_S787 - _S788) - ((F32_sin((t_6))) - t_6 * _S788 - ((F32_sin((a_5))) - a_5 * _S787)) / s_1);
            integral_0 = integral_1;
        }
        else
        {
            float _S789 = 2.0f * a_5;
            float _S790 = (F32_cos((_S789)));
            float _S791 = 2.0f * t_6;
            float _S792 = (F32_cos((_S791)));
            float integral_2 = _S784 + ((1.0f + a_5 / s_1) * (_S790 - _S792) / 4.0f - ((F32_sin((_S791))) / 8.0f - t_6 * _S792 / 4.0f - ((F32_sin((_S789))) / 8.0f - a_5 * _S790 / 4.0f)) / s_1);
            integral_0 = integral_2;
        }
    }
    else
    {
        integral_0 = _S784;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_6, float s_2, float b_1, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S793;
    (&_S793)->glossy = glossy_1;
    (&_S793)->a = a_6;
    (&_S793)->s = s_2;
    (&_S793)->b = b_1;
    (&_S793)->norm = norm_0;
    (&_S793)->view = view_0;
    (&_S793)->axis = axis_0;
    return _S793;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_8, float3  n_i_8, BSDFMaterial material_13)
{
    float _S794 = material_13.toon.x;
    bool _S795 = _S794 < 0.0f;
    float _S796 = clamp_0(material_13.toon.y / _S794, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S797 = clamp_0(material_13.toon.z / _S794, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S798 = (F32_min((_S796 + _S797), (1.57079637050628662f)));
    float _S799 = dot_0(n_i_8, v_8);
    float _S800 = toonP((F32_acos(((F32_min((_S799), (1.0f)))))), _S796, _S797);
    float3  axis_1;
    if(_S795)
    {
        float3  _S801 = make_float3 (2.0f * _S799) * n_i_8 - v_8;
        float3  _S802 = ((((_S801)) * make_float3(rnorm3df(((_S801)).x, ((_S801)).y, ((_S801)).z))));
        axis_1 = _S802;
    }
    else
    {
        axis_1 = n_i_8;
    }
    float _S803 = toonIntegral(_S798, _S796, _S797, _S795);
    return ToonProfile_x24init_0(_S795, _S796, _S797, _S798, 6.28318548202514648f * _S803, _S800, axis_1);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_9, ToonProfile profile_1, Weights w_10)
{
    float _S804 = dot_0(n_i_9, l_3);
    float _S805 = dot_0(l_3, profile_1.axis);
    float _S806 = _slang_select(profile_1.glossy, _S805,_S804);
    float _S807 = (F32_acos((clamp_0(_S806, -1.0f, 1.0f))));
    float _S808 = toonP(_S807, profile_1.a, profile_1.s);
    float _S809 = w_10.p_toon * _S808;
    float _S810 = _slang_select(profile_1.glossy, 1.0f,_S804);
    float _S811 = _S809 * _S810 / profile_1.norm;
    bool _S812;
    if(profile_1.glossy)
    {
        _S812 = true;
    }
    else
    {
        _S812 = _S804 > 0.0f;
    }
    float _S813 = _slang_select(_S812, _S811,0.0f);
    return _S813;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_10, ToonProfile profile_2, Weights w_11)
{
    float _S814 = (F32_max((dot_0(n_i_10, l_4)), (0.0f)));
    float _S815 = _slang_select(profile_2.glossy, _S814,profile_2.view);
    return w_11.toon * make_float3 (_S815) / make_float3 (w_11.p_toon);
}

__device__ __forceinline__ float coatPDF(float3  v_9, float3  coat_h_3, CoatFrame coat_frame_4, Weights w_12)
{
    bool _S816 = !((coat_frame_4.alpha) > 0.0f);
    if(_S816)
    {
        return 0.0f;
    }
    float _S817 = dot_0(coat_frame_4.normal, v_9);
    float _S818 = smithG1(coat_frame_4.alpha, _S817);
    float _S819 = trowbridgeReitz(coat_frame_4.alpha, dot_0(coat_frame_4.normal, coat_h_3));
    return w_12.p_coat * (_S818 * _S819 / (4.0f * _S817));
}

__device__ __forceinline__ float3  coatBSDF(Weights w_13)
{
    return w_13.coat / make_float3 (w_13.p_coat);
}

__device__ __forceinline__ void BSDF(float3  in_dir_4, float3  out_dir_1, float3  n_7, BSDFMaterial material_14, float eta_i_4, float eta_o_3, bool refracted_5, Facets facets_0, FixedArray<float3 , 6>  * throughputs_0, FixedArray<float, 6>  * pdfs_0)
{
    float3  _S820 = negate_0(in_dir_4);
    float _S821 = dot_0(n_7, _S820);
    float _S822 = sign_0(_S821);
    float3  _S823 = n_7 * make_float3 (_S822);
    float _S824 = dot_0(_S823, out_dir_1);
    float _S825 = material_14.roughness;
    float _S826 = _S825 * _S825;
    AnisotropicFrame _S827 = anisotropicFrame(material_14, _S823);
    SheenProfile _S828 = sheenProfile(_S820, _S823, material_14);
    CoatFrame _S829 = coatFrame(material_14, _S823);
    float3  _S830 = coatSeries(_S829, material_14);
    float _S831 = rgb_to_greyscale(material_14.translucent);
    bool _S832 = _S831 > 0.0f;
    bool _S833 = (dot_0(n_7, out_dir_1) * _S821) < 0.0f;
    bool _S834 = (F32_abs((material_14.toon.x))) > 0.0f;
    float3  _S835 = facets_0.coat_h;
    bool _S836 = (dot_0(_S835, _S835)) > 0.0f;
    bool _S837;
    if(_S832)
    {
        _S837 = _S833;
    }
    else
    {
        _S837 = false;
    }
    bool _S838 = _S837 == refracted_5;
    bool _S839 = !refracted_5;
    if(_S839)
    {
        _S837 = _S834;
    }
    else
    {
        _S837 = false;
    }
    bool _S840;
    if(_S839)
    {
        _S840 = _S836;
    }
    else
    {
        _S840 = false;
    }
    float3  _S841 = make_float3 (0.0f);
    float3  ggx_n_1;
    if(refracted_5)
    {
        float3  _S842 = negate_0(make_float3 (eta_i_4) * _S820 + make_float3 (eta_o_3) * out_dir_1);
        float3  _S843 = ((((_S842)) * make_float3(rnorm3df(((_S842)).x, ((_S842)).y, ((_S842)).z))));
        float _S844 = sign_0(dot_0(_S843, _S823));
        float3  _S845 = _S843 * make_float3 (_S844);
        ggx_n_1 = _S845;
    }
    else
    {
        float3  _S846 = reflectedHalf(in_dir_4, out_dir_1);
        ggx_n_1 = _S846;
    }
    float3  _S847 = _slang_select(_S840, ggx_n_1,_S841);
    Weights _S848 = lobeWeights(in_dir_4, _S820, _S823, facets_0.h, facets_0.coat_h, ggx_n_1, _S847, _S827, _S828, _S829, _S830, material_14, eta_i_4, eta_o_3);
    FixedArray<float3 , 6>  _S849 = { { _S841, _S841, _S841, _S841, _S841, _S841 } };
    (*throughputs_0)[int(0)] = _S841;
    (*throughputs_0)[int(1)] = _S841;
    (*throughputs_0)[int(2)] = _S841;
    (*throughputs_0)[int(3)] = _S841;
    (*throughputs_0)[int(4)] = _S841;
    (*throughputs_0)[int(5)] = _S841;
    FixedArray<float, 6>  _S850 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
    (*pdfs_0)[int(0)] = 0.0f;
    (*pdfs_0)[int(1)] = 0.0f;
    (*pdfs_0)[int(2)] = 0.0f;
    (*pdfs_0)[int(3)] = 0.0f;
    (*pdfs_0)[int(4)] = 0.0f;
    (*pdfs_0)[int(5)] = 0.0f;
    bool _S851;
    if(_S838)
    {
        _S851 = (_S848.p_diffuse) > 0.0f;
    }
    else
    {
        _S851 = false;
    }
    if(_S851)
    {
        float _S852 = diffusePDF(_S824, (F32_abs((_S821))), material_14, _S848);
        (*pdfs_0)[int(0)] = _S852;
        float3  _S853 = diffuseBSDF(out_dir_1, _S823, material_14, _S848);
        (*throughputs_0)[int(0)] = _S853;
    }
    float _S854 = _slang_select(refracted_5, _S848.p_refract,_S848.p_reflect);
    bool _S855 = _S854 > 0.0f;
    if(_S855)
    {
        float _S856 = vndfPDF(_S820, ggx_n_1, _S823, (F32_abs((_S821))), _S826, _S827, _S848.v_dot_h);
        if(refracted_5)
        {
            float _S857 = refractPDF(dot_0(out_dir_1, ggx_n_1), _S856, _S848, eta_i_4, eta_o_3);
            (*pdfs_0)[int(1)] = _S857;
            float _S858 = maskingG1(out_dir_1, _S823, -1.0f, _S826, _S827);
            float3  _S859 = refractBSDF(_S858, material_14, _S848);
            (*throughputs_0)[int(1)] = _S859;
        }
        else
        {
            float _S860 = reflectPDF(_S856, _S848);
            (*pdfs_0)[int(2)] = _S860;
            float _S861 = maskingG1(out_dir_1, _S823, 1.0f, _S826, _S827);
            float3  _S862 = reflectBSDF(_S861, _S848);
            (*throughputs_0)[int(2)] = _S862;
        }
    }
    if(_S839)
    {
        _S851 = (_S848.p_sheen_velvet) > 0.0f;
    }
    else
    {
        _S851 = false;
    }
    if(_S851)
    {
        float _S863 = sheenVelvetPDF(_S824, (F32_abs((_S821))), _S848);
        (*pdfs_0)[int(3)] = _S863;
        float3  _S864 = sheenVelvetBSDF(out_dir_1, _S820, ggx_n_1, _S823, material_14, _S848);
        (*throughputs_0)[int(3)] = _S864;
    }
    if(_S837)
    {
        _S837 = (_S848.p_toon) > 0.0f;
    }
    else
    {
        _S837 = false;
    }
    if(_S837)
    {
        ToonProfile _S865 = toonProfile(_S820, _S823, material_14);
        float _S866 = toonPDF(out_dir_1, _S823, _S865, _S848);
        (*pdfs_0)[int(4)] = _S866;
        float3  _S867 = toonBSDF(out_dir_1, _S823, _S865, _S848);
        (*throughputs_0)[int(4)] = _S867;
    }
    if(_S840)
    {
        _S837 = (_S848.p_coat) > 0.0f;
    }
    else
    {
        _S837 = false;
    }
    if(_S837)
    {
        float _S868 = coatPDF(_S820, _S847, _S829, _S848);
        (*pdfs_0)[int(5)] = _S868;
        float3  _S869 = coatBSDF(_S848);
        (*throughputs_0)[int(5)] = _S869;
    }
    return;
}

static __device__ __noinline__ float3  skyColor_0(float3  dir_7, FixedArray<float3 , 6>  * terms_0, FixedArray<float, 6>  * pdfs_1, uint depth_1)
{
    float3  _S870 = make_float3 (0.0f);
    bool shaded_0 = false;
    float3  world_1 = _S870;
    uint i_11 = 0U;
    float3  color_1 = _S870;
    for(;;)
    {
        if(i_11 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S871 = ((*pdfs_1)[i_11]) > 0.0f;
        if(_S871)
        {
            bool _S872 = (fcptWorldReadsPath());
            bool _S873;
            if(_S872)
            {
                _S873 = true;
            }
            else
            {
                _S873 = !shaded_0;
            }
            bool shaded_1;
            float3  world_2;
            if(_S873)
            {
                bool _S874 = i_11 == 5U;
                uint _S875 = _slang_select(_S874, 5U,i_11);
                bool _S876 = i_11 == 4U;
                uint _S877 = _slang_select(_S876, 6U,_S875);
                bool _S878 = i_11 == 3U;
                uint _S879 = _slang_select(_S878, 4U,_S877);
                float3  _S880 = (fcptEnvMapSample((dir_7), (depth_1), (_S879)));
                world_2 = _S880;
                shaded_1 = true;
            }
            else
            {
                world_2 = world_1;
                shaded_1 = shaded_0;
            }
            float3  color_2 = color_1 + (*terms_0)[i_11] * world_2;
            shaded_0 = shaded_1;
            world_1 = world_2;
            color_1 = color_2;
        }
        uint i_12 = i_11 + 1U;
        i_11 = i_12;
    }
    return color_1;
}

static __device__ __noinline__ float3  closuresSky_0(float3  in_dir_5, float3  dir_8, float3  smooth_n_2, float3  geometry_n_1, uint offset_0, uint count_1, float wavelength_3, float eta_i_5, float eta_o_4, bool is_inside_2, uint random_state_6, float pdf_1, bool competing_0, uint depth_2)
{
    float3  _S881;
    uint i_13;
    float density_0;
    FixedArray<float3 , 6>  terms_1;
    FixedArray<float, 6>  pdfs_2;
    bool _S882 = wrongSide_0(is_inside_2, false, dir_8, geometry_n_1);
    for(;;)
    {
        float3  _S883 = make_float3 (0.0f);
        _S881 = _S883;
        FixedArray<float3 , 6>  _S884 = { { _S883, _S883, _S883, _S883, _S883, _S883 } };
        terms_1[int(0)] = _S883;
        terms_1[int(1)] = _S883;
        terms_1[int(2)] = _S883;
        terms_1[int(3)] = _S883;
        terms_1[int(4)] = _S883;
        terms_1[int(5)] = _S883;
        FixedArray<float, 6>  _S885 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
        pdfs_2[int(0)] = 0.0f;
        pdfs_2[int(1)] = 0.0f;
        pdfs_2[int(2)] = 0.0f;
        pdfs_2[int(3)] = 0.0f;
        pdfs_2[int(4)] = 0.0f;
        pdfs_2[int(5)] = 0.0f;
        uint k_1 = 0U;
        float total_0 = 0.0f;
        for(;;)
        {
            if(k_1 < count_1)
            {
            }
            else
            {
                break;
            }
            float _S886 = (fkClosureWeight((offset_0), (k_1)));
            float total_1 = total_0 + _S886;
            uint k_2 = k_1 + 1U;
            k_1 = k_2;
            total_0 = total_1;
        }
        bool _S887 = !(total_0 > 0.0f);
        if(_S887)
        {
            density_0 = 0.0f;
            break;
        }
        k_1 = 0U;
        float density_1 = 0.0f;
        for(;;)
        {
            if(k_1 < count_1)
            {
            }
            else
            {
                break;
            }
            BSDFMaterial _S888 = (fkClosureMaterial((offset_0), (k_1)));
            BSDFMaterial _S889 = pathMaterial(_S888, wavelength_3);
            Facets _S890 = drawFacets(in_dir_5, smooth_n_2, _S889, random_state_6);
            FixedArray<float3 , 6>  throughputs_1;
            FixedArray<float, 6>  lp_0;
            BSDF(in_dir_5, dir_8, smooth_n_2, _S889, eta_i_5, eta_o_4, _S882, _S890, &throughputs_1, &lp_0);
            float _S891 = (fkClosureWeight((offset_0), (k_1)));
            i_13 = 0U;
            density_0 = density_1;
            for(;;)
            {
                if(i_13 < 6U)
                {
                }
                else
                {
                    break;
                }
                bool _S892 = (lp_0[i_13]) > 0.0f;
                if(_S892)
                {
                    float3  _S893 = terms_1[i_13] + make_float3 (_S891) * throughputs_1[i_13] * make_float3 (lp_0[i_13]);
                    terms_1[i_13] = _S893;
                    float _S894 = _S891 / total_0 * lp_0[i_13];
                    float _S895 = pdfs_2[i_13] + _S894;
                    pdfs_2[i_13] = _S895;
                    float density_2 = density_0 + _S894;
                    density_0 = density_2;
                }
                else
                {
                }
                uint i_14 = i_13 + 1U;
                i_13 = i_14;
            }
            uint k_3 = k_1 + 1U;
            k_1 = k_3;
            density_1 = density_0;
        }
        density_0 = density_1;
        break;
    }
    i_13 = 0U;
    float3  f_2 = _S881;
    for(;;)
    {
        if(i_13 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S896 = (pdfs_2[i_13]) > 0.0f;
        if(_S896)
        {
            float _S897 = _slang_select(competing_0, density_0,0.0f);
            float3  _S898 = terms_1[i_13] / make_float3 (_S897 + pdf_1);
            terms_1[i_13] = _S898;
            float3  f_3 = f_2 + terms_1[i_13];
            f_2 = f_3;
        }
        uint i_15 = i_13 + 1U;
        i_13 = i_15;
    }
    bool _S899 = (fcptWorldReadsPath());
    bool _S900;
    if(_S899)
    {
        _S900 = !all_1(f_2 == _S881);
    }
    else
    {
        _S900 = false;
    }
    if(_S900)
    {
        FixedArray<float3 , 6>  _S901 = terms_1;
        FixedArray<float, 6>  _S902 = pdfs_2;
        float3  _S903 = skyColor_0(dir_8, &_S901, &_S902, depth_2);
        return _S903;
    }
    return f_2;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_6, float3  dir_9, FKSurface * surface_1, BSDFMaterial * material_15, float2  eta_1, bool is_inside_3, Facets * facets_1, float pdf_2, bool competing_1, FixedArray<float3 , 6>  * terms_2, FixedArray<float, 6>  * pdfs_3)
{
    bool _S904 = wrongSide_0(is_inside_3, false, dir_9, surface_1->geometry_n);
    BSDF(in_dir_6, dir_9, surface_1->smooth_n, *material_15, eta_1.x, eta_1.y, _S904, *facets_1, terms_2, pdfs_3);
    float3  _S905 = make_float3 (0.0f);
    uint i_16 = 0U;
    float3  f_4 = _S905;
    for(;;)
    {
        if(i_16 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S906 = ((*pdfs_3)[i_16]) > 0.0f;
        if(_S906)
        {
            float3  _S907 = (*terms_2)[i_16] * make_float3 ((*pdfs_3)[i_16]);
            float _S908 = (*pdfs_3)[i_16];
            float _S909 = _slang_select(competing_1, _S908,0.0f);
            float3  _S910 = _S907 / make_float3 (_S909 + pdf_2);
            (*terms_2)[i_16] = _S910;
            float3  f_5 = f_4 + (*terms_2)[i_16];
            f_4 = f_5;
        }
        uint i_17 = i_16 + 1U;
        i_16 = i_17;
    }
    return f_4;
}

static __device__ __forceinline__ SkySample sampleSky_0(FKRay * ray_0, FKSurface * surface_2, float wavelength_4, float2  eta_2, bool is_inside_4, uint init_random_state_0, Facets * facets_2, bool competing_2, ShadowContext * context_2)
{
    uint2  _S911 = (fcptEnvironmentCdfSize());
    uint2  _S912 = make_uint2 (1U, 0U);
    uint2  _S913 = _S911 - _S912;
    float2  _S914 = drawPair(init_random_state_0, 6U);
    float2  _S915 = drawPair(init_random_state_0, 7U);
    uint _S916 = _S913.x;
    uint _S917 = searchCDF_0(make_uint2 (_S916, 0U), make_uint2 (0U, 1U), _S913.y, _S914.x);
    uint _S918 = searchCDF_0(make_uint2 (0U, _S917), _S912, _S916, _S914.y);
    float2  _S919 = make_float2 ((float)_S913.x, (float)_S913.y);
    float2  _S920 = (make_float2 (float(_S918), float(_S917)) + _S915) / _S919 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S921 = _S920.y;
    float _S922 = (F32_sin((_S921)));
    float _S923 = _S920.x;
    float3  _S924 = skyFrame_0(make_float3 (_S922 * (F32_cos((_S923))), (F32_cos((_S921))), _S922 * (F32_sin((_S923)))));
    float _S925 = environmentPdf_0(_S924);
    bool _S926 = !(_S925 > 0.0f);
    if(_S926)
    {
        float3  _S927 = make_float3 (0.0f);
        return SkySample_x24init_0(_S924, _S927, _S927, init_random_state_0);
    }
    uint _S928 = surface_2->closure_count;
    bool _S929 = (surface_2->closure_count) >= 2U;
    float3  seen_0;
    if(_S929)
    {
        float3  _S930 = closuresSky_0(ray_0->unit_direction, _S924, surface_2->smooth_n, surface_2->geometry_n, surface_2->closure_offset, _S928, wavelength_4, eta_2.x, eta_2.y, is_inside_4, surface_2->random_state, _S925, competing_2, context_2->depth + 1U);
        seen_0 = _S930;
    }
    else
    {
        BSDFMaterial _S931 = pathMaterial(surface_2->material, wavelength_4);
        BSDFMaterial _S932 = _S931;
        FixedArray<float3 , 6>  terms_3;
        FixedArray<float, 6>  pdfs_4;
        float3  _S933 = skyLobes_0(ray_0->unit_direction, _S924, surface_2, &_S932, eta_2, is_inside_4, facets_2, _S925, competing_2, &terms_3, &pdfs_4);
        bool _S934 = (fcptWorldReadsPath());
        bool _S935;
        if(_S934)
        {
            _S935 = !all_1(_S933 == make_float3 (0.0f));
        }
        else
        {
            _S935 = false;
        }
        if(_S935)
        {
            uint _S936 = context_2->depth + 1U;
            FixedArray<float3 , 6>  _S937 = terms_3;
            FixedArray<float, 6>  _S938 = pdfs_4;
            float3  _S939 = skyColor_0(_S924, &_S937, &_S938, _S936);
            seen_0 = _S939;
        }
        else
        {
            seen_0 = _S933;
        }
    }
    float3  _S940 = make_float3 (0.0f);
    bool _S941 = all_1(seen_0 == _S940);
    if(_S941)
    {
        return SkySample_x24init_0(_S924, _S940, _S940, init_random_state_0);
    }
    float3  _S942 = skyRadiance_0(ray_0->origin, surface_2, is_inside_4, _S924, context_2, init_random_state_0);
    return SkySample_x24init_0(_S924, _S942, seen_0 * _S942, init_random_state_0);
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

static __device__ float3  hairLight_0(FKSurface * surface_3, float3  in_dir_7, TreeSample * light_1, bool competing_3)
{
    SampleBSDF _S943 = (fcptConnectHair((surface_3->hair), ((&surface_3->material)->albedo), ((&surface_3->material)->specular_tint), (in_dir_7), (light_1->dir)));
    float3  _S944 = _S943.throughput * make_float3 (_S943.pdf);
    float _S945 = light_1->density;
    float _S946 = 1.0f + _S943.pdf * _S943.pdf / (light_1->density * light_1->density);
    bool _S947;
    if(competing_3)
    {
        _S947 = _S945 > 0.0f;
    }
    else
    {
        _S947 = false;
    }
    float _S948 = _slang_select(_S947, _S946,1.0f);
    return _S944 / make_float3 (_S948) * light_1->radiance;
}

__device__ __noinline__ Random draw(uint address_2, uint variable_2)
{
    uint _S949 = noiseTexel_0(address_2, variable_2);
    bool _S950 = (variable_2 & 2147483648U) != 0U;
    bool _S951 = _S949 == 4294967295U;
    if(_S951)
    {
        uint _S952 = stream(address_2, variable_2 & 2147483647U);
        Random _S953 = pcg(_S952);
        if(_S950)
        {
            Random _S954 = pcg(_S953.state);
            return Random_x24init_0(address_2, _S954.value);
        }
        return Random_x24init_0(address_2, _S953.value);
    }
    uint _S955 = _slang_select(_S950, 16U,0U);
    float _S956 = noiseValue_0(_S949 >> _S955);
    return Random_x24init_0(address_2, _S956);
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_10, float3  radiance_1, float density_3, uint random_state_7)
{
    TreeSample _S957;
    (&_S957)->dir = dir_10;
    (&_S957)->radiance = radiance_1;
    (&_S957)->density = density_3;
    (&_S957)->random_state = random_state_7;
    return _S957;
}

__device__ uint pickChild(LightNode first_2, LightNode second_1, float3  p_13, float3  normal_4, float * pick_0, float * probability_3)
{
    float _S958 = importance(first_2, p_13, normal_4);
    float _S959 = importance(second_1, p_13, normal_4);
    float2  _S960 = make_float2 (_S958, _S959);
    bool _S961 = _S958 == 0.0f;
    bool _S962;
    if(_S961)
    {
        _S962 = _S959 == 0.0f;
    }
    else
    {
        _S962 = false;
    }
    if(_S962)
    {
        return 2U;
    }
    float _S963 = _S958 + _S959;
    bool _S964 = _S959 > 0.0f;
    if(_S964)
    {
        _S962 = (*pick_0 * _S963) >= _S958;
    }
    else
    {
        _S962 = false;
    }
    uint _S965 = uint(_S962);
    float _S966 = (F32_min(((*pick_0 * _S963 - float(_S965) * _S958) / _slang_vector_get_element(_S960, _S965)), (0.99999994039535522f)));
    *pick_0 = _S966;
    float _S967 = *probability_3 * (_slang_vector_get_element(_S960, _S965) / _S963);
    *probability_3 = _S967;
    return _S965;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_14, float u1_0, float u2_0)
{
    float3  _S968 = center_1 - p_14;
    float _S969 = radius_1 * radius_1 / dot_0(_S968, _S968);
    float _S970 = u1_0 * _S969 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S969), (0.0f)))))));
    float _S971 = 2.0f * u1_0;
    bool _S972 = _S969 >= 1.0f;
    float _S973 = _slang_select(_S972, _S971,_S970);
    float _S974 = (F32_sqrt(((F32_max((_S973 * (2.0f - _S973)), (0.0f))))));
    float _S975 = 6.28318548202514648f * u2_0;
    float3  _S976 = make_float3 (_S974 * (F32_cos((_S975))), 1.0f - _S973, _S974 * (F32_sin((_S975))));
    float3  _S977 = ((((_S968)) * make_float3(rnorm3df(((_S968)).x, ((_S968)).y, ((_S968)).z))));
    float3  _S978 = tangentToWorld(_S976, _S977);
    return _S978;
}

__device__ float3  pointLightRadiance(float3  color_3, float intensity_0, float radius_2)
{
    return color_3 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S979 = center_2 - ray_1->origin;
    float3  _S980 = ray_1->unit_direction;
    float _S981 = dot_0(_S979, ray_1->unit_direction);
    float3  _S982 = _S979 - make_float3 (_S981) * _S980;
    float _S983 = dot_0(_S982, _S982);
    float _S984 = radius_3 * radius_3;
    bool _S985 = _S983 > _S984;
    if(_S985)
    {
        return 4.294967296e+09f;
    }
    float _S986 = (F32_sqrt((_S984 - _S983)));
    float _S987 = _S981 - _S986;
    float _S988 = _S981 + _S986;
    bool _S989 = _S987 > 0.0000152587890625f;
    bool _S990;
    if(_S989)
    {
        _S990 = _S987 < max_len_0;
    }
    else
    {
        _S990 = false;
    }
    if(_S990)
    {
        return _S987;
    }
    bool _S991 = _S988 > 0.0000152587890625f;
    if(_S991)
    {
        _S990 = _S988 < max_len_0;
    }
    else
    {
        _S990 = false;
    }
    if(_S990)
    {
        return _S988;
    }
    return 4.294967296e+09f;
}

static __device__ float3  mul_0(float3  left_2, Matrix<float, 3, 3>  right_1)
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
        int i_18 = int(0);
        float sum_0 = 0.0f;
        for(;;)
        {
            if(i_18 < int(3))
            {
            }
            else
            {
                break;
            }
            float sum_1 = sum_0 + _slang_vector_get_element(left_2, i_18) * _slang_vector_get_element(right_1.rows[i_18], j_1);
            i_18 = i_18 + int(1);
            sum_0 = sum_1;
        }
        *_slang_vector_get_element_ptr(&result_9, j_1) = sum_0;
        j_1 = j_1 + int(1);
    }
    return result_9;
}

static __device__ float3  emitted_0(float3  emissive_0, float3  dir_11, float3  n_8)
{
    float _S992 = sign_0(dot_0(- dir_11, n_8));
    float3  _S993 = emissive_0 * make_float3 ((F32_max((_S992), (0.0f))));
    bool _S994 = ((true));
    float3  _S995 = _slang_select(_S994, emissive_0,_S993);
    return _S995;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_3, float3  geometry_n_2, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S996 = draw(init_random_state_1, 4U);
    float3  _S997 = make_float3 (0.0f);
    TreeSample _S998 = TreeSample_x24init_0(_S997, _S997, 0.0f, init_random_state_1);
    TreeSample sample_0 = _S998;
    float3  _S999 = _slang_select(sided_0, _S997,smooth_n_3);
    float3  _S1000 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_3;
    float pick_1 = _S996.value;
    float probability_4 = 1.0f;
    uint n_9 = 0U;
    for(;;)
    {
        uint4  _S1001 = (fcptLightNode((n_9)));
        if((_S1001.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S1002 = (fcptLightSecond((n_9)));
        uint _S1003 = n_9 + 1U;
        LightNode _S1004 = (fcptLightBounds((_S1003)));
        LightNode _S1005 = (fcptLightBounds((_S1002)));
        uint _S1006 = pickChild(_S1004, _S1005, origin_4, _S999, &pick_1, &probability_4);
        bool _S1007 = _S1006 > 1U;
        if(_S1007)
        {
            return sample_0;
        }
        bool _S1008 = _S1006 == 1U;
        uint _S1009 = _slang_select(_S1008, _S1002,_S1003);
        n_9 = _S1009;
    }
    bool _S1010 = n_9 == 0U;
    bool _S1011;
    if(_S1010)
    {
        LightNode _S1012 = (fcptLightBounds((0U)));
        float _S1013 = importance(_S1012, origin_4, _S999);
        _S1011 = !(_S1013 > 0.0f);
    }
    else
    {
        _S1011 = false;
    }
    if(_S1011)
    {
        return sample_0;
    }
    uint4  _S1014 = (fcptLightNode((n_9)));
    bool _S1015 = (fcptLampsUsed());
    if(_S1015)
    {
        _S1011 = (_S1014.x) == 2U;
    }
    else
    {
        _S1011 = false;
    }
    uint _S1016 = _S1014.w;
    bool _S1017 = (fcptLampsUsed());
    uint _S1018 = _slang_select(_S1017, _S1016,0U);
    float2  _S1019 = make_float2 (0.0f);
    FKHit _S1020 = Hit_x24init_0(_S1019, 4294967295U, 0U, 0U, 0.0f);
    bool _S1021;
    if(_S1011)
    {
        _S1021 = _S1018 == 0U;
    }
    else
    {
        _S1021 = false;
    }
    float3  start_4;
    float3  lift_n_0;
    float3  shadow_1;
    float3  emitter_point_0;
    FKHit emitter_0;
    if(_S1021)
    {
        uint _S1022 = _S1014.y;
        FKLight _S1023 = (fcptLight((_S1022)));
        if(sided_0)
        {
            float _S1024 = sign_0(dot_0(geometry_n_2, _S1023.position - origin_4));
            float3  lift_n_1 = smooth_n_3 * make_float3 (_S1024);
            float3  _S1025 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            start_4 = _S1025;
            lift_n_0 = lift_n_1;
        }
        else
        {
            start_4 = _S1000;
            lift_n_0 = smooth_n_3;
        }
        bool _S1026 = (_S1023.variance) == 0.0f;
        if(_S1026)
        {
            float3  _S1027 = _S1023.position - start_4;
            float3  _S1028 = ((((_S1027)) * make_float3(rnorm3df(((_S1027)).x, ((_S1027)).y, ((_S1027)).z))));
            (&sample_0)->dir = _S1028;
            float3  _S1029 = _S1023.color * make_float3 (_S1023.intensity) / make_float3 (dot_0(_S1027, _S1027) * probability_4);
            (&sample_0)->radiance = _S1029;
            shadow_1 = _S1027;
            emitter_0 = _S1020;
            emitter_point_0 = _S997;
        }
        else
        {
            float2  _S1030 = drawPair(init_random_state_1, 5U);
            float3  _S1031 = sampleSphere(_S1023.position, _S1023.variance, start_4, _S1030.x, _S1030.y);
            (&sample_0)->dir = _S1031;
            float _S1032 = sphereDensity(_S1023.position, _S1023.variance, start_4);
            float _S1033 = probability_4 * _S1032;
            (&sample_0)->density = _S1033;
            float3  _S1034 = pointLightRadiance(_S1023.color, _S1023.intensity, _S1023.variance);
            float3  _S1035 = _S1034 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S1035;
            FKRay _S1036 = Ray_x24init_0(start_4, (&sample_0)->dir);
            float _S1037 = raySphere_0(_S1023.position, _S1023.variance, &_S1036, 4.294967296e+09f);
            float3  shadow_2 = (&sample_0)->dir * make_float3 (_S1037);
            FKHit _S1038 = Hit_x24init_0(_S1019, _S1022, 0U, 1U, 0.0f);
            float3  _S1039 = start_4 + shadow_2;
            shadow_1 = shadow_2;
            emitter_0 = _S1038;
            emitter_point_0 = _S1039;
        }
    }
    else
    {
        bool _S1040 = !_S1011;
        uint triangle_index_3;
        if(_S1040)
        {
            uint _S1041 = (fcptTriangleOffset((_S1014.y)));
            uint _S1042 = _S1041 + _S1014.z;
            triangle_index_3 = _S1042;
        }
        else
        {
            triangle_index_3 = 4294967295U;
        }
        bool _S1043 = _S1018 == 3U;
        if(_S1043)
        {
            _S1021 = sided_0;
        }
        else
        {
            _S1021 = false;
        }
        if(_S1021)
        {
            FKLight _S1044 = (fcptLight((_S1014.y)));
            float _S1045 = sign_0(dot_0(geometry_n_2, _S1044.position - origin_4));
            float3  lift_n_2 = smooth_n_3 * make_float3 (_S1045);
            float3  _S1046 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            start_4 = _S1046;
            lift_n_0 = lift_n_2;
        }
        else
        {
            start_4 = _S1000;
            lift_n_0 = smooth_n_3;
        }
        Matrix<float, 3, 3>  _S1047 = lightShape_0(_S1014, triangle_index_3, _S1018, start_4);
        float2  _S1048 = drawPair(init_random_state_1, 5U);
        float _S1049 = (F32_sqrt((_S1048.x)));
        float _S1050 = _S1048.y;
        float2  _S1051 = make_float2 (_S1049 * (1.0f - _S1050), _S1049 * _S1050);
        bool _S1052 = _S1018 == 1U;
        float2  uv_1;
        if(_S1052)
        {
            float2  _S1053 = make_float2 (2.0f) * _S1048 - make_float2 (1.0f);
            uv_1 = _S1053;
        }
        else
        {
            bool _S1054 = _S1018 >= 2U;
            if(_S1054)
            {
                float _S1055 = 6.28318548202514648f * _S1050;
                float2  _S1056 = make_float2 (_S1049) * make_float2 ((F32_cos((_S1055))), (F32_sin((_S1055))));
                uv_1 = _S1056;
            }
            else
            {
                uv_1 = _S1051;
            }
        }
        float _S1057 = 1.0f - uv_1.x - uv_1.y;
        float _S1058 = 1.0f - _S1049;
        bool _S1059 = _S1018 == 0U;
        float _S1060 = _slang_select(_S1059, _S1058,_S1057);
        float3  _S1061 = mul_0(make_float3 (_S1060, uv_1.x, uv_1.y), _S1047);
        float3  _S1062 = cross_0(_S1047.rows[int(1)] - _S1047.rows[int(0)], _S1047.rows[int(2)] - _S1047.rows[int(0)]);
        if(_S1011)
        {
            _S1021 = !((dot_0(_S1062, _S1061 - origin_4)) > 0.0f);
        }
        else
        {
            _S1021 = false;
        }
        if(_S1021)
        {
            return sample_0;
        }
        if(sided_0)
        {
            float _S1063 = sign_0(dot_0(geometry_n_2, _S1061 - origin_4));
            float3  _S1064 = smooth_n_3 * make_float3 (_S1063);
            float3  _S1065 = _slang_select(_S1043, lift_n_0,_S1064);
            float3  _S1066 = origin_4 + make_float3 (geometry_offset_1) * _S1065;
            start_4 = _S1066;
            lift_n_0 = _S1065;
        }
        else
        {
            bool _S1067 = !((dot_0(smooth_n_3, _S1061 - origin_4)) > 0.0f);
            if(_S1067)
            {
                return sample_0;
            }
        }
        FKHit _S1068 = Hit_x24init_0(uv_1, _S1014.y, triangle_index_3, uint(_S1011), 0.0f);
        float3  _S1069 = _S1061 - start_4;
        float3  _S1070 = ((((_S1069)) * make_float3(rnorm3df(((_S1069)).x, ((_S1069)).y, ((_S1069)).z))));
        (&sample_0)->dir = _S1070;
        float _S1071 = probability_4;
        float _S1072 = _slang_select(_S1052, 8.0f,1.0f);
        bool _S1073 = _S1018 >= 2U;
        float _S1074 = _slang_select(_S1073, 6.28318548202514648f,_S1072);
        float _S1075 = solidAngle(_S1071, _S1062 * make_float3 (_S1074), _S1069);
        (&sample_0)->density = _S1075;
        shadow_1 = _S1069;
        emitter_0 = _S1068;
        emitter_point_0 = _S1061;
    }
    FKHit _S1076 = emitter_0;
    float3  _S1077 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, init_random_state_1, &_S1076);
    bool _S1078 = (emitter_0.instance_index) != 4294967295U;
    if(_S1078)
    {
        bool _S1079 = (fcptShadowFirst());
        bool _S1080 = !_S1079;
        if(_S1080)
        {
            _S1011 = true;
        }
        else
        {
            _S1011 = !all_1(_S1077 == _S997);
        }
    }
    else
    {
        _S1011 = false;
    }
    if(_S1011)
    {
        FKSurface _S1081 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (init_random_state_1), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S1081.random_state;
        float3  _S1082 = emitted_0(_S1081.material.emissive, (&sample_0)->dir, _S1081.smooth_n);
        float3  _S1083 = _slang_select(_S1081.skip, _S997,_S1082);
        float3  _S1084 = _S1083 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S1084;
    }
    float3  _S1085 = (&sample_0)->radiance * _S1077;
    bool _S1086 = all_1(_S1077 == _S997);
    float3  _S1087 = _slang_select(_S1086, _S997,_S1085);
    (&sample_0)->radiance = _S1087;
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

__device__ float powerHeuristic(float a_7, float b_2)
{
    float _S1088 = 1.0f / (1.0f + b_2 / a_7 * (b_2 / a_7));
    bool _S1089 = b_2 > 0.0f;
    float _S1090 = _slang_select(_S1089, _S1088,1.0f);
    return _S1090;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_1, float3  light_point_1)
{
    bool _S1091 = vertex_0->none;
    if(_S1091)
    {
        return 1.0f;
    }
    uint _S1092 = (fcptLightSlot((*hit_1)));
    float _S1093 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S1092, light_point_1);
    float _S1094 = powerHeuristic(vertex_0->pdf, _S1093);
    return _S1094;
}

struct Vertex
{
    bool rough;
    uint lobe;
    float pdf;
    float cos;
    bool inside;
};

__device__ float3  pathColor(float3  f_6, float3  weight_0, float wavelength_5)
{
    bool _S1095 = wavelength_5 > 0.0f;
    if(_S1095)
    {
        float _S1096 = upsample(f_6, wavelength_5);
        return weight_0 * make_float3 (_S1096);
    }
    return f_6;
}

static __device__ uint extractBits_0(uint e_1, uint offset_1, uint count_2)
{
    return (e_1 >> offset_1) & ((1U << count_2) - 1U);
}

__device__ float3  safeDivide(float3  a_8, float3  b_3)
{
    float3  _S1097 = a_8 / b_3;
    float3  _S1098 = make_float3 (0.0f);
    bool3  _S1099 = b_3 == _S1098;
    float3  _S1100 = _slang_select(_S1099, _S1098,_S1097);
    return _S1100;
}

static __device__ uint insertBits_0(uint e_2, uint newbits_0, uint offset_2, uint count_3)
{
    uint _S1101 = (1U << count_3) - 1U;
    return (e_2 & (~(_S1101 << offset_2))) | ((newbits_0 & _S1101) << offset_2);
}

__device__ Reservoir withEnd(Reservoir r_3, uint end_type_0, uint end_0, float3  f_7)
{
    Reservoir candidate_0 = r_3;
    uint _S1102 = insertBits_0(r_3.path, end_0, 0U, 5U);
    uint _S1103 = insertBits_0(_S1102, end_type_0, 12U, 3U);
    (&candidate_0)->path = _S1103;
    (&candidate_0)->f = f_7;
    return candidate_0;
}

static __device__ float3  abs_0(float3  x_19)
{
    float3  result_10;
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
        *_slang_vector_get_element_ptr(&result_10, i_19) = (F32_abs((_slang_vector_get_element(x_19, i_19))));
        i_19 = i_19 + int(1);
    }
    return result_10;
}

__device__ float resamplingTarget(float3  f_8)
{
    float _S1104 = rgb_to_greyscale(abs_0(f_8));
    return _S1104;
}

__device__ void offer(Selection * sel_2, Reservoir candidate_1, float3  weight_1)
{
    float _S1105 = resamplingTarget(weight_1);
    bool _S1106 = _S1105 > 0.0f;
    bool _S1107;
    if(_S1106)
    {
        _S1107 = _S1105 < 3.00000000549775576e+38f;
    }
    else
    {
        _S1107 = false;
    }
    bool _S1108 = !_S1107;
    if(_S1108)
    {
        return;
    }
    bool _S1109 = sel_2->sums;
    if(_S1109)
    {
        float3  _S1110 = sel_2->color + weight_1;
        sel_2->color = _S1110;
        return;
    }
    float _S1111 = sel_2->w_sum + _S1105;
    sel_2->w_sum = _S1111;
    float3  _S1112 = sel_2->color + weight_1;
    sel_2->color = _S1112;
    Random _S1113 = pcg(sel_2->random_state);
    sel_2->random_state = _S1113.state;
    bool _S1114 = (_S1113.value * sel_2->w_sum) <= _S1105;
    if(_S1114)
    {
        sel_2->r = candidate_1;
    }
    return;
}

static __device__ Shift escape_0(Reservoir * r_4, bool replay_1, uint stop_0, uint rc_0, uint end_1, uint end_type_1, float scale_3, uint strata_0, Reservoir * chain_0, float3  chain_throughput_0, uint b_4, FKRay * ray_2, float3  throughput_0, float density_4, Vertex * prev_0, NEEVertex * nee_vertex_0, float sky_pdf_0, float3  spectral_weight_0, float wavelength_6, Selection * sel_3)
{
    Shift _S1115 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
    bool _S1116 = !nee_vertex_0->none;
    float _S1117 = _slang_select(_S1116, sky_pdf_0,0.0f);
    float3  _S1118 = ray_2->unit_direction;
    float _S1119 = escapeWeight_0(_S1117, ray_2->unit_direction);
    uint _S1120 = prev_0->lobe;
    bool _S1121 = (fcptFlagsEscapes());
    float3  _S1122 = environment_0(_S1118, b_4, (prev_0->lobe) | _slang_select(_S1121, 8U,0U));
    float3  _S1123 = pathColor(throughput_0 * _S1122, spectral_weight_0, wavelength_6);
    if(replay_1)
    {
        bool _S1124 = b_4 == stop_0;
        bool _S1125;
        if(_S1124)
        {
            _S1125 = rc_0 == 3U;
        }
        else
        {
            _S1125 = false;
        }
        if(_S1125)
        {
            return Shift_x24init_0(_S1123 * make_float3 (_S1119) / make_float3 (r_4->jac), density_4 / r_4->jac);
        }
        bool _S1126 = rc_0 == 0U;
        if(_S1126)
        {
            _S1125 = end_type_1 == 3U;
        }
        else
        {
            _S1125 = false;
        }
        if(_S1125)
        {
            _S1125 = b_4 == end_1;
        }
        else
        {
            _S1125 = false;
        }
        if(_S1125)
        {
            _S1125 = !prev_0->rough;
        }
        else
        {
            _S1125 = false;
        }
        if(_S1125)
        {
            return Shift_x24init_0(_S1123 * make_float3 (_S1119), 1.0f);
        }
        return _S1115;
    }
    Reservoir candidate_2 = *chain_0;
    uint _S1127 = chain_0->path;
    uint _S1128 = extractBits_0(chain_0->path, 10U, 2U);
    bool _S1129 = _S1128 == 1U;
    if(_S1129)
    {
        uint _S1130 = extractBits_0(_S1127, 5U, 5U);
        bool _S1131 = _S1130 == b_4;
        float _S1132 = _slang_select(_S1131, 1.0f,_S1119);
        float3  _S1133 = safeDivide(_S1123 * make_float3 (_S1132), chain_throughput_0);
        (&candidate_2)->radiance = _S1133;
    }
    else
    {
        bool _S1134 = prev_0->rough;
        if(_S1134)
        {
            uint _S1135 = insertBits_0(strata_0, b_4 + 1U, 5U, 5U);
            uint _S1136 = insertBits_0(_S1135, 3U, 10U, 2U);
            uint _S1137 = insertBits_0(_S1136, _S1120, 15U, 3U);
            bool _S1138 = prev_0->inside;
            uint _S1139 = _slang_select(_S1138, 1U,0U);
            uint _S1140 = insertBits_0(_S1137, _S1139, 22U, 1U);
            (&candidate_2)->path = _S1140;
            (&candidate_2)->jac = prev_0->pdf;
            (&candidate_2)->dir = _S1118;
        }
    }
    float3  _S1141 = _S1123 * make_float3 (_S1119);
    Reservoir _S1142 = withEnd(candidate_2, 3U, b_4, _S1141);
    offer(sel_3, _S1142, _S1141 * make_float3 (scale_3) / make_float3 (density_4));
    return _S1115;
}

static __device__ float4  asfloat_0(uint4  x_20)
{
    float4  result_11;
    int i_20 = int(0);
    for(;;)
    {
        if(i_20 < int(4))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_11, i_20) = (U32_asfloat((_slang_vector_get_element(x_20, i_20))));
        i_20 = i_20 + int(1);
    }
    return result_11;
}

__device__ void offerShifted(Selection * sel_4, Reservoir r_5, Shift shifted_0, float mis_0)
{
    Reservoir candidate_3 = r_5;
    float3  _S1143 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_3)->f = _S1143;
    float _S1144 = r_5.jac * shifted_0.jac;
    (&candidate_3)->jac = _S1144;
    offer(sel_4, candidate_3, make_float3 (mis_0) * shifted_0.f * make_float3 (r_5.w));
    return;
}

__device__ Reservoir finalize(Selection sel_5, float c_2)
{
    Reservoir r_6 = sel_5.r;
    float _S1145 = resamplingTarget((&r_6)->f);
    float _S1146 = sel_5.w_sum / _S1145;
    bool _S1147 = _S1145 > 0.0f;
    float _S1148 = _slang_select(_S1147, _S1146,0.0f);
    (&r_6)->w = _S1148;
    (&r_6)->c = c_2;
    return r_6;
}

static __device__ uint2  asuint_0(float2  x_21)
{
    uint2  result_12;
    int i_21 = int(0);
    for(;;)
    {
        if(i_21 < int(2))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_12, i_21) = (F32_asuint((_slang_vector_get_element(x_21, i_21))));
        i_21 = i_21 + int(1);
    }
    return result_12;
}

static __device__ void restir_spatial_0(uint3  global_invocation_id_0)
{
    uint2  _S1149 = uint2 {global_invocation_id_0.x, global_invocation_id_0.y};
    int2  _S1150 = make_int2 ((int)_S1149.x, (int)_S1149.y);
    float3  _S1151 = make_float3 (0.0f);
    float2  _S1152 = make_float2 (0.0f);
    FKHit _S1153 = Hit_x24init_0(_S1152, 0U, 0U, 0U, 0.0f);
    Domain _S1154 = Domain_x24init_0(_S1151, _S1151, &_S1153, 0.0f, 0.0f, _S1152);
    Domain dom_5 = _S1154;
    bool _S1155 = (fcptCurrentDomain((_S1150), (&dom_5)));
    bool _S1156 = !_S1155;
    if(_S1156)
    {
        Reservoir _S1157 = (Reservoir{});
        fcptStoreReservoirPrevious((_S1150), (_S1157), ((&dom_5)->hit));
        return;
    }
    Reservoir _S1158 = (fcptLoadReservoirTemporal((_S1150)));
    FixedArray<int2 , 3>  partners_0;
    FixedArray<float, 3>  c_n_0;
    uint t_7 = 0U;
    uint domains_0 = 0U;
    float count_4 = 0.0f;
    float c_sum_0 = _S1158.c;
    for(;;)
    {
        uint _S1159 = (fcptRestirNeighbours());
        if(t_7 < _S1159)
        {
        }
        else
        {
            break;
        }
        int2  _S1160 = partner_0(_S1150, t_7);
        partners_0[t_7] = _S1160;
        Domain neighbor_0 = _S1154;
        bool _S1161 = (fcptCurrentDomain((_S1160), (&neighbor_0)));
        if(_S1161)
        {
            uint domains_1 = domains_0 | (1U << t_7);
            float count_5 = count_4 + 1.0f;
            uint4  _S1162 = (fcptReservoirTemporal((_S1160), (0U)));
            float _S1163 = (U32_asfloat((_S1162.w)));
            c_n_0[t_7] = _S1163;
            float c_sum_1 = c_sum_0 + c_n_0[t_7];
            domains_0 = domains_1;
            count_4 = count_5;
            c_sum_0 = c_sum_1;
        }
        uint t_8 = t_7 + 1U;
        t_7 = t_8;
    }
    float _S1164 = _S1158.c / (F32_max((count_4), (1.0f)));
    float _S1165 = resamplingTarget(_S1158.f);
    bool _S1166 = count_4 == 0.0f;
    float _S1167 = _slang_select(_S1166, 1.0f,0.0f);
    Selection _S1168 = (Selection{});
    Selection sel_6 = _S1168;
    uint _S1169 = (fcptFrame());
    uint _S1170 = hash(_S1169);
    uint _S1171 = global_invocation_id_0.x;
    uint2  _S1172 = (fcptRenderSize());
    uint _S1173 = stream(_S1170, _S1171 + _S1172.x * global_invocation_id_0.y);
    uint _S1174 = stream(_S1173, 195U);
    (&sel_6)->random_state = _S1174;
    t_7 = 0U;
    float canonical_mis_0 = _S1167;
    for(;;)
    {
        uint _S1175 = (fcptRestirNeighbours());
        if(t_7 < _S1175)
        {
        }
        else
        {
            break;
        }
        int2  _S1176 = partners_0[t_7];
        bool _S1177 = ((domains_0 >> t_7) & 1U) != 0U;
        if(_S1177)
        {
            float _S1178 = (c_n_0[t_7] + _S1164) / c_sum_0;
            bool _S1179 = _S1165 > 0.0f;
            float canonical_mis_1;
            if(_S1179)
            {
                uint4  _S1180 = (fcptShiftData((_S1150), (t_7)));
                float4  _S1181 = asfloat_0(_S1180);
                float _S1182 = _S1178 * _S1164 * _S1165;
                float _S1183 = _S1164 * _S1165;
                float _S1184 = resamplingTarget(float3 {_S1181.x, _S1181.y, _S1181.z});
                float canonical_mis_2 = canonical_mis_0 + _S1182 / (_S1183 + c_n_0[t_7] * _S1184);
                canonical_mis_1 = canonical_mis_2;
            }
            else
            {
                canonical_mis_1 = canonical_mis_0;
            }
            uint4  _S1185 = (fcptShiftData((_S1176), (t_7)));
            float4  _S1186 = asfloat_0(_S1185);
            float3  _S1187 = float3 {_S1186.x, _S1186.y, _S1186.z};
            bool _S1188 = any_1(_S1187 != _S1151);
            bool _S1189;
            if(_S1188)
            {
                _S1189 = (c_n_0[t_7]) > 0.0f;
            }
            else
            {
                _S1189 = false;
            }
            if(_S1189)
            {
                Reservoir _S1190 = (fcptLoadReservoirTemporal((_S1176)));
                float _S1191 = resamplingTarget(_S1190.f);
                Shift _S1192 = Shift_x24init_0(_S1187, _S1186.w);
                float _S1193 = _S1178 * c_n_0[t_7] * _S1191;
                float _S1194 = c_n_0[t_7] * _S1191;
                float _S1195 = resamplingTarget(_S1187);
                offerShifted(&sel_6, _S1190, _S1192, _S1193 / (_S1194 + _S1164 * _S1195));
            }
            canonical_mis_0 = canonical_mis_1;
        }
        uint t_9 = t_7 + 1U;
        t_7 = t_9;
    }
    offerShifted(&sel_6, _S1158, Shift_x24init_0(_S1158.f, 1.0f), canonical_mis_0);
    Reservoir _S1196 = finalize(sel_6, c_sum_0);
    fcptStoreReservoirPrevious((_S1150), (_S1196), ((&dom_5)->hit));
    fcptStorePreviousLayer((_S1150), (5U), (make_uint4 (asuint_0((&(&dom_5)->hit)->uv).x, asuint_0((&(&dom_5)->hit)->uv).y, 0U, 0U)));
    fcptAddColor((_S1150), (make_float4 ((&sel_6)->color.x, (&sel_6)->color.y, (&sel_6)->color.z, 0.0f)));
    return;
}

static __device__ uint3  asuint_1(float3  x_22)
{
    uint3  result_13;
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
        *_slang_vector_get_element_ptr(&result_13, i_22) = (F32_asuint((_slang_vector_get_element(x_22, i_22))));
        i_22 = i_22 + int(1);
    }
    return result_13;
}

static __device__ void restir_shift_0(uint3  workgroup_id_1, uint local_invocation_index_1)
{
    uint _S1197 = queuedShift_0(workgroup_id_1, local_invocation_index_1);
    bool _S1198 = _S1197 != 4294967295U;
    if(_S1198)
    {
        uint2  _S1199 = make_uint2 (_S1197, _S1197 >> 14U) & make_uint2 (16383U);
        int2  _S1200 = make_int2 ((int)_S1199.x, (int)_S1199.y);
        ShiftJob _S1201 = (ShiftJob{});
        ShiftJob shift_job_0 = _S1201;
        Shift _S1202 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
        uint _S1203 = _S1197 >> 28U;
        bool _S1204 = spatialJob_0(_S1200, _S1203, &shift_job_0, true);
        Shift shifted_1;
        if(_S1204)
        {
            Domain _S1205 = (&shift_job_0)->dom;
            Reservoir _S1206 = (&shift_job_0)->r;
            Shift _S1207 = passShift_0(&_S1205, &_S1206);
            shifted_1 = _S1207;
        }
        else
        {
            shifted_1 = _S1202;
        }
        fcptStoreShiftData((_S1200), (_S1203), (make_uint4 (asuint_1(shifted_1.f).x, asuint_1(shifted_1.f).y, asuint_1(shifted_1.f).z, (F32_asuint((shifted_1.jac))))));
    }
    return;
}

static __device__ void restir_temporal_shift_0(uint3  workgroup_id_2, uint local_invocation_index_2)
{
    uint _S1208 = queuedShift_0(workgroup_id_2, local_invocation_index_2);
    bool _S1209 = _S1208 != 4294967295U;
    if(_S1209)
    {
        uint2  _S1210 = make_uint2 (_S1208, _S1208 >> 14U) & make_uint2 (16383U);
        int2  _S1211 = make_int2 ((int)_S1210.x, (int)_S1210.y);
        int2  _S1212 = storedNeighbor_0(_S1211);
        uint _S1213 = _S1208 >> 28U;
        Shift _S1214 = temporalShiftAt_0(_S1211, _S1212, _S1213);
        fcptStoreTemporalShift((_S1211), (_S1213), (make_uint4 (asuint_1(_S1214.f).x, asuint_1(_S1214.f).y, asuint_1(_S1214.f).z, (F32_asuint((_S1214.jac))))));
    }
    return;
}

static __device__ float interpolate_0(float a_9, float b_5, float t_10)
{
    return a_9 + (b_5 - a_9) * t_10;
}

static __device__ void restir_temporal_0(uint3  global_invocation_id_1)
{
    uint2  _S1215 = uint2 {global_invocation_id_1.x, global_invocation_id_1.y};
    int2  _S1216 = make_int2 ((int)_S1215.x, (int)_S1215.y);
    float3  _S1217 = make_float3 (0.0f);
    float2  _S1218 = make_float2 (0.0f);
    FKHit _S1219 = Hit_x24init_0(_S1218, 0U, 0U, 0U, 0.0f);
    Domain _S1220 = Domain_x24init_0(_S1217, _S1217, &_S1219, 0.0f, 0.0f, _S1218);
    Domain dom_6 = _S1220;
    bool _S1221 = (fcptCurrentDomain((_S1216), (&dom_6)));
    bool _S1222 = !_S1221;
    if(_S1222)
    {
        Reservoir _S1223 = (Reservoir{});
        fcptStoreReservoirTemporal((_S1216), (_S1223), ((&dom_6)->hit));
        return;
    }
    Reservoir _S1224 = (fcptLoadReservoirInitial((_S1216)));
    bool _S1225 = (fcptTemporalQueued());
    bool _S1226 = (fcptSceneUnchanged());
    bool _S1227;
    if(_S1226)
    {
        _S1227 = true;
    }
    else
    {
        _S1227 = !_S1225;
    }
    int2  q_3;
    if(_S1227)
    {
        int2  _S1228 = sampleNeighbor_0(_S1216, _S1224.seed);
        q_3 = _S1228;
    }
    else
    {
        int2  _S1229 = storedNeighbor_0(_S1216);
        q_3 = _S1229;
    }
    bool _S1230 = (q_3.x) >= int(0);
    Reservoir r_7;
    if(_S1230)
    {
        Reservoir _S1231 = (fcptLoadReservoirPrevious((q_3)));
        float _S1232 = (F32_min((_S1231.c), (20.0f)));
        uint _S1233 = (fcptRestirDecorrelation());
        bool _S1234 = _S1233 == 1U;
        float c_t_0;
        if(_S1234)
        {
            uint4  _S1235 = (fcptDuplication((q_3)));
            float _S1236 = (U32_asfloat((_S1235.x)));
            float _S1237 = interpolate_0(20.0f, 1.0f, (F32_pow((_S1236), (0.10000000149011612f))));
            float _S1238 = (F32_min((_S1231.c), (_S1237)));
            c_t_0 = _S1238;
        }
        else
        {
            c_t_0 = _S1232;
        }
        bool _S1239 = (fcptSceneUnchanged());
        float4  _S1240 = make_float4 (_S1231.f.x, _S1231.f.y, _S1231.f.z, 1.0f);
        bool _S1241 = !_S1239;
        if(_S1241)
        {
            _S1227 = _S1225;
        }
        else
        {
            _S1227 = false;
        }
        float4  to_current_0;
        if(_S1227)
        {
            uint4  _S1242 = (fcptTemporalShift((_S1216), (0U)));
            float4  _S1243 = asfloat_0(_S1242);
            to_current_0 = _S1243;
        }
        else
        {
            if(_S1241)
            {
                _S1227 = !_S1225;
            }
            else
            {
                _S1227 = false;
            }
            if(_S1227)
            {
                Shift _S1244 = temporalShiftAt_0(_S1216, q_3, 0U);
                float4  _S1245 = make_float4 (_S1244.f.x, _S1244.f.y, _S1244.f.z, _S1244.jac);
                to_current_0 = _S1245;
            }
            else
            {
                to_current_0 = _S1240;
            }
        }
        Domain own_1 = _S1220;
        if(_S1239)
        {
            _S1227 = true;
        }
        else
        {
            bool _S1246 = (fcptPreviousScenes());
            bool _S1247 = !_S1246;
            if(_S1247)
            {
                _S1227 = (_S1224.w) > 0.0f;
            }
            else
            {
                _S1227 = false;
            }
            if(_S1227)
            {
                bool _S1248 = (fcptStoredDomainInitial((_S1216), (_S1224.seed), (&own_1)));
                _S1227 = _S1248;
            }
            else
            {
                _S1227 = false;
            }
            if(_S1227)
            {
                Domain _S1249 = (fcptPreviousDomain((q_3), (_S1224.seed)));
                Domain _S1250 = _S1249;
                Domain _S1251 = own_1;
                bool _S1252 = sameDomain_0(&_S1250, &_S1251);
                _S1227 = _S1252;
            }
            else
            {
                _S1227 = false;
            }
        }
        float4  _S1253 = make_float4 (_S1224.f.x, _S1224.f.y, _S1224.f.z, 1.0f);
        bool _S1254 = !_S1227;
        if(_S1254)
        {
            _S1227 = _S1225;
        }
        else
        {
            _S1227 = false;
        }
        float4  to_previous_0;
        if(_S1227)
        {
            uint4  _S1255 = (fcptTemporalShift((_S1216), (1U)));
            float4  _S1256 = asfloat_0(_S1255);
            to_previous_0 = _S1256;
        }
        else
        {
            if(_S1254)
            {
                _S1227 = !_S1225;
            }
            else
            {
                _S1227 = false;
            }
            if(_S1227)
            {
                Shift _S1257 = temporalShiftAt_0(_S1216, q_3, 1U);
                float4  _S1258 = make_float4 (_S1257.f.x, _S1257.f.y, _S1257.f.z, _S1257.jac);
                to_previous_0 = _S1258;
            }
            else
            {
                to_previous_0 = _S1253;
            }
        }
        float _S1259 = resamplingTarget(_S1224.f);
        float _S1260 = resamplingTarget(_S1231.f);
        Selection _S1261 = (Selection{});
        Selection sel_7 = _S1261;
        uint _S1262 = (fcptFrame());
        uint _S1263 = hash(_S1262);
        uint _S1264 = global_invocation_id_1.x;
        uint2  _S1265 = (fcptRenderSize());
        uint _S1266 = stream(_S1263, _S1264 + _S1265.x * global_invocation_id_1.y);
        uint _S1267 = stream(_S1266, 194U);
        (&sel_7)->random_state = _S1267;
        float _S1268 = _S1224.c * _S1259;
        float4  _S1269 = to_previous_0;
        float _S1270 = resamplingTarget(float3 {_S1269.x, _S1269.y, _S1269.z});
        float _S1271 = _S1268 / (_S1268 + c_t_0 * _S1270);
        float _S1272 = c_t_0 * _S1260;
        float4  _S1273 = to_current_0;
        float3  _S1274 = float3 {_S1273.x, _S1273.y, _S1273.z};
        float _S1275 = resamplingTarget(_S1274);
        float _S1276 = _S1272 / (_S1272 + _S1224.c * _S1275);
        float2  _S1277 = make_float2 (_S1271, _S1276);
        offerShifted(&sel_7, _S1224, Shift_x24init_0(_S1224.f, 1.0f), _S1271);
        offerShifted(&sel_7, _S1231, Shift_x24init_0(_S1274, to_current_0.w), _S1276);
        Reservoir _S1278 = finalize(sel_7, _S1224.c + c_t_0);
        r_7 = _S1278;
    }
    else
    {
        r_7 = _S1224;
    }
    fcptStoreReservoirTemporal((_S1216), (r_7), ((&dom_6)->hit));
    return;
}

__device__ uint noiseOrigin(uint2  p_15, uint k_4)
{
    uint _S1279 = ((p_15.x) >> 11U) | (((p_15.y) >> 11U) << 4U);
    uint _S1280 = 8192U + (k_4 >> 10U) + (_S1279 << 20U);
    uint _S1281 = (fkBlueNoiseSize());
    uint2  _S1282 = noiseOffset(_S1280, _S1281);
    uint2  _S1283 = (p_15 + _S1282) & make_uint2 (2047U);
    return ((_S1283.x) | ((_S1283.y) << 11U)) | ((k_4 & 1023U) << 22U);
}

__device__ uint wavelengthStratum(uint pixel_0, uint n_10)
{
    uint _S1284 = stream(pixel_0, 512U);
    return (_S1284 + n_10 * 2654435769U) >> 25U;
}

static __device__ void restir_initial_0(uint3  global_invocation_id_2)
{
    uint2  _S1285 = uint2 {global_invocation_id_2.x, global_invocation_id_2.y};
    int2  _S1286 = make_int2 ((int)_S1285.x, (int)_S1285.y);
    float3  _S1287 = make_float3 (0.0f);
    float2  _S1288 = make_float2 (0.0f);
    FKHit _S1289 = Hit_x24init_0(_S1288, 0U, 0U, 0U, 0.0f);
    Domain _S1290 = Domain_x24init_0(_S1287, _S1287, &_S1289, 0.0f, 0.0f, _S1288);
    Domain dom_7 = _S1290;
    bool _S1291 = (fcptCurrentDomain((_S1286), (&dom_7)));
    bool _S1292 = !_S1291;
    if(_S1292)
    {
        Reservoir _S1293 = (Reservoir{});
        fcptStoreReservoirInitial((_S1286), (_S1293), ((&dom_7)->hit));
        return;
    }
    uint _S1294 = global_invocation_id_2.x;
    uint2  _S1295 = (fcptRenderSize());
    uint _S1296 = _S1294 + _S1295.x * global_invocation_id_2.y;
    uint _S1297 = (fcptFrame());
    uint _S1298 = hash(_S1297);
    uint _S1299 = stream(_S1298, _S1296);
    Selection _S1300 = (Selection{});
    Selection initial_0 = _S1300;
    uint _S1301 = stream(_S1299, 193U);
    (&initial_0)->random_state = _S1301;
    bool _S1302 = (fcptRestirUsed());
    bool _S1303 = !_S1302;
    (&initial_0)->sums = _S1303;
    uint _S1304 = stream(_S1299, 0U);
    (&(&initial_0)->r)->seed = _S1304;
    FKHit _S1305 = (&dom_7)->hit;
    uint _S1306 = (fcptSamples());
    float _S1307 = 1.0f / float(_S1306);
    FKHit hit_2 = _S1305;
    uint i_23 = 0U;
    float3  seen_1 = _S1287;
    for(;;)
    {
        uint _S1308 = (fcptSamples());
        if(i_23 < _S1308)
        {
        }
        else
        {
            break;
        }
        Reservoir _S1309 = (Reservoir{});
        Reservoir r_8 = _S1309;
        uint _S1310 = (fcptFrame());
        uint _S1311 = (fcptSamples());
        uint _S1312 = _S1310 * _S1311 + i_23;
        uint _S1313 = noiseOrigin(_S1285, _S1312);
        (&r_8)->seed = _S1313;
        uint _S1314 = insertBits_0(0U, 1U, 24U, 1U);
        uint _S1315 = wavelengthStratum(_S1296, _S1312);
        uint _S1316 = insertBits_0(_S1314, _S1315, 25U, 7U);
        (&r_8)->path = _S1316;
        Domain path_0 = dom_7;
        bool _S1317 = seedDomain_0(_S1286, (&r_8)->seed, &path_0);
        bool _S1318 = !_S1317;
        if(_S1318)
        {
            float3  _S1319 = (fcptMissed((_S1286), (path_0), (_S1307)));
            float3  seen_2 = seen_1 + _S1319;
            seen_1 = seen_2;
            uint i_24 = i_23 + 1U;
            i_23 = i_24;
            continue;
        }
        Domain _S1320 = path_0;
        Reservoir _S1321 = r_8;
        Shift _S1322 = passWalk_0(&_S1320, &_S1321, false, _S1307, &initial_0);
        bool _S1323 = ((&(&initial_0)->r)->seed) == ((&r_8)->seed);
        FKHit hit_3;
        if(_S1323)
        {
            FKHit _S1324 = (&path_0)->hit;
            hit_3 = _S1324;
        }
        else
        {
            hit_3 = hit_2;
        }
        hit_2 = hit_3;
        uint i_24 = i_23 + 1U;
        i_23 = i_24;
    }
    uint _S1325 = (fcptSamples());
    float3  seen_3 = seen_1 + (&initial_0)->glow / make_float3 (float(_S1325));
    float3  _S1326 = seen_3 + (&initial_0)->color;
    bool _S1327 = (&initial_0)->sums;
    float3  _S1328 = _slang_select(_S1327, _S1326,seen_3);
    fcptAddColor((_S1286), (make_float4 (_S1328.x, _S1328.y, _S1328.z, 1.0f)));
    Reservoir _S1329 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S1286), (_S1329), (hit_2));
    return;
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_3, float3  origin_5, float3  smooth_n_4, float3  start_5)
{
    NEEVertex _S1330;
    (&_S1330)->none = none_0;
    (&_S1330)->pdf = pdf_3;
    (&_S1330)->origin = origin_5;
    (&_S1330)->smooth_n = smooth_n_4;
    (&_S1330)->start = start_5;
    return _S1330;
}

static __device__ Vertex Vertex_x24init_0(bool rough_0, uint lobe_1, float pdf_4, float cos_0, bool inside_0)
{
    Vertex _S1331;
    (&_S1331)->rough = rough_0;
    (&_S1331)->lobe = lobe_1;
    (&_S1331)->pdf = pdf_4;
    (&_S1331)->cos = cos_0;
    (&_S1331)->inside = inside_0;
    return _S1331;
}

__device__ uint noiseAddress(uint origin_6, uint bounce_0)
{
    uint2  _S1332 = make_uint2 (origin_6 & 2047U, (origin_6 >> 11U) & 2047U);
    uint _S1333 = 64U + bounce_0 * 17U;
    uint _S1334 = (fkBlueNoiseSize());
    uint2  _S1335 = noiseOffset(_S1333, _S1334);
    uint2  _S1336 = (_S1332 + _S1335) & make_uint2 (2047U);
    return ((_S1336.x) | ((_S1336.y) << 11U)) | ((origin_6 >> 22U) << 22U);
}

static __device__ float3  exp_0(float3  x_23)
{
    float3  result_14;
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
        *_slang_vector_get_element_ptr(&result_14, i_25) = (F32_exp((_slang_vector_get_element(x_23, i_25))));
        i_25 = i_25 + int(1);
    }
    return result_14;
}

static __device__ float3  flightWeight_0(float3  scatter_0, float3  extinction_0, float distance_2, bool scatters_0)
{
    float3  _S1337 = exp_0(- scatter_0 * make_float3 (distance_2));
    float3  _S1338 = make_float3 (3.0f) * exp_0(- extinction_0 * make_float3 (distance_2));
    float3  _S1339 = _S1338 / make_float3 (_S1337.x + _S1337.y + _S1337.z);
    float3  _S1340 = scatter_0 * _S1338 / make_float3 (dot_0(scatter_0, _S1337));
    float3  _S1341 = _slang_select(scatters_0, _S1340,_S1339);
    return _S1341;
}

static __device__ uint arrivalLobe_0(uint b_6, uint prev_lobe_0)
{
    bool _S1342 = b_6 > 0U;
    uint _S1343 = _slang_select(_S1342, prev_lobe_0,3U);
    return _S1343;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_1, uint depth_3, uint lobe_2, bool surface_4, float length_2, float width_1, FKHit * own_2, bool fiber_0)
{
    ShadowContext _S1344;
    (&_S1344)->extinction_behind = extinction_behind_0;
    (&_S1344)->extinction_front = extinction_front_0;
    (&_S1344)->fillings = fillings_0;
    (&_S1344)->side = side_1;
    (&_S1344)->depth = depth_3;
    (&_S1344)->lobe = lobe_2;
    (&_S1344)->surface = surface_4;
    (&_S1344)->length = length_2;
    (&_S1344)->width = width_1;
    (&_S1344)->own = *own_2;
    (&_S1344)->fiber = fiber_0;
    return _S1344;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1345 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1345)
    {
        return 0.07957746833562851f;
    }
    float _S1346 = g_0 * g_0;
    float _S1347 = 1.0f + _S1346 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1346) * 0.25f * 0.31830987334251404f / (_S1347 * (F32_sqrt((_S1347))));
}

__device__ float survivalProbability(float3  throughput_1, float density_5)
{
    return (F32_min(((F32_max(((F32_max((throughput_1.x), ((F32_max((throughput_1.y), (throughput_1.z)))))) / density_5), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_8)
{
    float2  _S1348 = drawPair(random_state_8, 11U);
    float _S1349 = 1.0f - 2.0f * _S1348.x;
    float _S1350 = (F32_sqrt(((F32_max((1.0f - _S1349 * _S1349), (0.0f))))));
    float _S1351 = 6.28318548202514648f * _S1348.y;
    return make_float3 (_S1350 * (F32_cos((_S1351))), _S1350 * (F32_sin((_S1351))), _S1349);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_12, uint random_state_9, float * pdf_5)
{
    bool _S1352 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1352)
    {
        *pdf_5 = 0.07957746833562851f;
        float3  _S1353 = isotropic_0(random_state_9);
        return _S1353;
    }
    float2  _S1354 = drawPair(random_state_9, 11U);
    float _S1355 = g_1 * g_1;
    float _S1356 = 2.0f * g_1;
    float _S1357 = (1.0f - _S1355) / (1.0f - g_1 + _S1356 * _S1354.x);
    float _S1358 = clamp_0((1.0f + _S1355 - _S1357 * _S1357) / _S1356, -1.0f, 1.0f);
    float _S1359 = (F32_sqrt(((F32_max((1.0f - _S1358 * _S1358), (0.0f))))));
    float _S1360 = 6.28318548202514648f * _S1354.y;
    float _S1361 = phaseHG_0(g_1, _S1358);
    *pdf_5 = _S1361;
    float3  _S1362 = tangentToWorld(make_float3 (_S1359 * (F32_cos((_S1360))), _S1358, _S1359 * (F32_sin((_S1360)))), dir_12);
    float3  _S1363 = ((((_S1362)) * make_float3(rnorm3df(((_S1362)).x, ((_S1362)).y, ((_S1362)).z))));
    return _S1363;
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_1, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_2, float velvet_0, float3  toon_2, float dispersion_0, float coat_3, float coat_roughness_0, float coat_ior_0, float3  coat_tint_0, float3  coat_normal_0)
{
    BSDFMaterial _S1364;
    (&_S1364)->albedo = albedo_1;
    (&_S1364)->emissive = emissive_1;
    (&_S1364)->roughness = roughness_0;
    (&_S1364)->metallic = metallic_0;
    (&_S1364)->transmission = transmission_0;
    (&_S1364)->ior = ior_1;
    (&_S1364)->absorption = absorption_0;
    (&_S1364)->specular_tint = specular_tint_0;
    (&_S1364)->specular_level = specular_level_0;
    (&_S1364)->translucent = translucent_0;
    (&_S1364)->sheen = sheen_2;
    (&_S1364)->sheen_roughness = sheen_roughness_0;
    (&_S1364)->anisotropy = anisotropy_0;
    (&_S1364)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1364)->tangent = tangent_2;
    (&_S1364)->velvet = velvet_0;
    (&_S1364)->toon = toon_2;
    (&_S1364)->dispersion = dispersion_0;
    (&_S1364)->coat = coat_3;
    (&_S1364)->coat_roughness = coat_roughness_0;
    (&_S1364)->coat_ior = coat_ior_0;
    (&_S1364)->coat_tint = coat_tint_0;
    (&_S1364)->coat_normal = coat_normal_0;
    return _S1364;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1365;
    (&_S1365)->scatter = scatter_1;
    (&_S1365)->extinction = extinction_1;
    (&_S1365)->g = g_2;
    return _S1365;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_5, float3  geometry_n_3, float geometry_offset_2, BSDFMaterial * material_16, bool skip_0, uint random_state_10, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0, uint closure_offset_0, uint closure_count_0)
{
    FKSurface _S1366;
    (&_S1366)->smooth_n = smooth_n_5;
    (&_S1366)->geometry_n = geometry_n_3;
    (&_S1366)->geometry_offset = geometry_offset_2;
    (&_S1366)->material = *material_16;
    (&_S1366)->skip = skip_0;
    (&_S1366)->random_state = random_state_10;
    (&_S1366)->coverage = coverage_0;
    (&_S1366)->encloses = encloses_0;
    (&_S1366)->volume = *volume_0;
    (&_S1366)->fills = fills_0;
    (&_S1366)->hair = hair_0;
    (&_S1366)->closure_offset = closure_offset_0;
    (&_S1366)->closure_count = closure_count_0;
    return _S1366;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_5, float u_1)
{
    float _S1367 = surface_5->coverage;
    bool _S1368 = u_1 < _S1367;
    if(_S1368)
    {
        return *surface_5;
    }
    float3  _S1369 = make_float3 (0.0f);
    float3  _S1370 = make_float3 (1.0f);
    BSDFMaterial _S1371 = Material_x24init_0(_S1369, _S1369, 0.0f, 0.0f, 0.0f, 0.0f, _S1369, _S1370, 1.0f, _S1369, _S1369, 0.5f, 0.0f, 0.0f, _S1369, 0.0f, _S1369, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1370, _S1369);
    BSDFMaterial material_17 = _S1371;
    (&material_17)->albedo = _S1370;
    (&material_17)->emissive = (&surface_5->material)->emissive;
    (&material_17)->transmission = 1.0f;
    (&material_17)->ior = 1.0f;
    (&material_17)->absorption = (&surface_5->material)->absorption;
    FKSurface through_2 = *surface_5;
    (&through_2)->material = material_17;
    return through_2;
}

__device__ float facingSign(float transmission_1, float3  face_0, float3  direction_0)
{
    bool _S1372 = transmission_1 > 0.0f;
    bool _S1373;
    if(_S1372)
    {
        _S1373 = true;
    }
    else
    {
        _S1373 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1374 = _slang_select(_S1373, 1.0f,-1.0f);
    return _S1374;
}

static __device__ bool arrivesBehind_0(float3  dir_13, float3  n_11)
{
    return (dot_0(dir_13, n_11)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_6, float3  dir_14)
{
    float3  _S1375 = surface_6->geometry_n;
    float _S1376 = facingSign((&surface_6->material)->transmission, surface_6->geometry_n, dir_14);
    FKSurface faced_0 = *surface_6;
    float3  _S1377 = surface_6->smooth_n * make_float3 (_S1376);
    (&faced_0)->smooth_n = _S1377;
    float3  _S1378 = _S1375 * make_float3 (_S1376);
    (&faced_0)->geometry_n = _S1378;
    return faced_0;
}

static __device__ float3  log_0(float3  x_24)
{
    float3  result_15;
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
        *_slang_vector_get_element_ptr(&result_15, i_26) = (F32_log((_slang_vector_get_element(x_24, i_26))));
        i_26 = i_26 + int(1);
    }
    return result_15;
}

__device__ float3  beerLambert(float distance_3, float3  absorption_1)
{
    float3  _S1379 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_3) * log_0(_S1379));
}

__device__ bool dispersive(BSDFMaterial material_18)
{
    bool _S1380 = (material_18.dispersion) > 0.0f;
    bool _S1381;
    if(_S1380)
    {
        _S1381 = (material_18.ior) != 1.0f;
    }
    else
    {
        _S1381 = false;
    }
    return _S1381;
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
        uint _S1382 = (low_1 + high_1 + 1U) / 2U;
        bool _S1383 = (WAVELENGTH_CDF_0[_S1382]) <= u_2;
        if(_S1383)
        {
            low_1 = _S1382;
        }
        else
        {
            uint _S1384 = _S1382 - 1U;
            high_1 = _S1384;
        }
    }
    uint _S1385 = low_1;
    float _S1386 = WAVELENGTH_CDF_0[low_1 + 1U] - WAVELENGTH_CDF_0[low_1];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_1) + (u_2 - WAVELENGTH_CDF_0[_S1385]) / _S1386), _S1386 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_7)
{
    float _S1387 = clamp_0((wavelength_7 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1388 = (U32_min((uint(_S1387)), (79U)));
    uint _S1389 = 3U * _S1388;
    float3  _S1390 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1389], WAVELENGTH_WEIGHTS_0[_S1389 + 1U], WAVELENGTH_WEIGHTS_0[_S1389 + 2U]);
    float3  _S1391 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1389 + 3U], WAVELENGTH_WEIGHTS_0[_S1389 + 4U], WAVELENGTH_WEIGHTS_0[_S1389 + 5U]);
    return _S1390 + (_S1391 - _S1390) * make_float3 (_S1387 - float(_S1388));
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_19)
{
    float _S1392 = rgb_to_greyscale(material_19->translucent);
    return _S1392 > 0.0f;
}

__device__ float dispersedIor(float ior_2, float dispersion_1, float wavelength_8)
{
    bool _S1393 = !(dispersion_1 > 0.0f);
    if(_S1393)
    {
        return ior_2;
    }
    float _S1394 = (ior_2 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    return ior_2 + _S1394 * (1.0f / (wavelength_8 * wavelength_8) - 2.89662933349609375f);
}

__device__ float2  vertexEta(BSDFMaterial material_20, float n_dot_v_0)
{
    bool _S1395 = n_dot_v_0 < 0.0f;
    float _S1396 = _slang_select(_S1395, material_20.ior,1.0f);
    float _S1397 = _slang_select(_S1395, 1.0f,material_20.ior);
    return make_float2 (_S1396, _S1397);
}

__device__ float2  wavelengthEta(BSDFMaterial material_21, float n_dot_v_1, float wavelength_9)
{
    BSDFMaterial refractive_0 = material_21;
    bool _S1398 = wavelength_9 > 0.0f;
    if(_S1398)
    {
        float _S1399 = dispersedIor(material_21.ior, material_21.dispersion, wavelength_9);
        (&refractive_0)->ior = _S1399;
    }
    float2  _S1400 = vertexEta(refractive_0, n_dot_v_1);
    return _S1400;
}

__device__ bool neeDecision(BSDFMaterial material_22, float n_dot_v_2, float eta_i_6, float eta_o_5)
{
    float _S1401 = fresnel((F32_abs((n_dot_v_2))), eta_i_6, eta_o_5);
    float3  _S1402 = mix_0(make_float3 (_S1401), material_22.albedo, material_22.metallic);
    float _S1403 = rgb_to_greyscale(_S1402);
    float _S1404 = (F32_max(((1.0f - _S1403) * (1.0f - material_22.metallic) * (1.0f - material_22.transmission)), (0.0f)));
    bool _S1405 = _S1404 > 0.03999999910593033f;
    bool _S1406;
    if(_S1405)
    {
        _S1406 = true;
    }
    else
    {
        _S1406 = (material_22.roughness) > 0.10000000149011612f;
    }
    return _S1406;
}

__device__ bool closuresNEE(uint offset_3, uint count_6, float wavelength_10, float n_dot_v_3, float eta_i_7, float eta_o_6)
{
    bool nee_0 = false;
    uint k_5 = 0U;
    for(;;)
    {
        if(k_5 < count_6)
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
            BSDFMaterial _S1407 = (fkClosureMaterial((offset_3), (k_5)));
            BSDFMaterial _S1408 = pathMaterial(_S1407, wavelength_10);
            bool _S1409 = neeDecision(_S1408, n_dot_v_3, eta_i_7, eta_o_6);
            nee_0 = _S1409;
        }
        uint k_6 = k_5 + 1U;
        k_5 = k_6;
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
    MediumSides _S1410;
    (&_S1410)->behind = *behind_1;
    (&_S1410)->front = *front_0;
    (&_S1410)->fillings = fillings_1;
    (&_S1410)->face = face_1;
    return _S1410;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_7, FKMedium * medium_0, uint filling_0, float3  dir_15, FKMedium * outside_0)
{
    float3  _S1411 = surface_7->geometry_n;
    MediumSides _S1412 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_7->geometry_n);
    MediumSides sides_0 = _S1412;
    bool _S1413 = surface_7->encloses;
    if(_S1413)
    {
        (&sides_0)->behind = surface_7->volume;
        *&((&(&sides_0)->fillings)->x) = surface_7->fills;
        bool _S1414 = (dot_0(dir_15, _S1411)) > 0.0f;
        if(_S1414)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_8, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_16, uint depth_4, uint lobe_3, float length_3, float width_2, FKHit * own_3, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1415 = surface_8->geometry_n;
    ShadowContext _S1416 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_8->geometry_n, depth_4, lobe_3, true, length_3, width_2, own_3, fiber_1);
    bool _S1417 = surface_8->encloses;
    ShadowContext context_4;
    if(_S1417)
    {
        FKSurface faced_1 = *surface_8;
        float3  _S1418 = - _S1415;
        float3  _S1419 = _slang_select(turned_0, _S1418,_S1415);
        (&faced_1)->geometry_n = _S1419;
        FKMedium _S1420 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1421 = faced_1;
        FKMedium _S1422 = _S1420;
        MediumSides _S1423 = mediumSides_0(&_S1421, &_S1422, filling_1, dir_16, outside_1);
        ShadowContext _S1424 = ShadowContext_x24init_0(_S1423.behind.extinction, _S1423.front.extinction, _S1423.fillings, _S1415, depth_4, lobe_3, true, length_3, width_2, own_3, fiber_1);
        if(turned_0)
        {
            uint2  _S1425 = _S1423.fillings;
            ShadowContext _S1426 = ShadowContext_x24init_0(_S1423.front.extinction, _S1423.behind.extinction, uint2 {_S1425.y, _S1425.x}, _S1415, depth_4, lobe_3, true, length_3, width_2, own_3, fiber_1);
            context_4 = _S1426;
        }
        else
        {
            context_4 = _S1424;
        }
    }
    else
    {
        context_4 = _S1416;
    }
    return context_4;
}

__device__ __noinline__ float3  closuresBSDF(float3  in_dir_8, float3  out_dir_2, float3  n_12, uint offset_4, uint count_7, float wavelength_11, float eta_i_8, float eta_o_7, bool refracted_6, uint random_state_11, float * density_6)
{
    float3  _S1427;
    uint i_27;
    FixedArray<float3 , 6>  terms_4;
    FixedArray<float, 6>  pdfs_5;
    for(;;)
    {
        float3  _S1428 = make_float3 (0.0f);
        _S1427 = _S1428;
        FixedArray<float3 , 6>  _S1429 = { { _S1428, _S1428, _S1428, _S1428, _S1428, _S1428 } };
        terms_4[int(0)] = _S1428;
        terms_4[int(1)] = _S1428;
        terms_4[int(2)] = _S1428;
        terms_4[int(3)] = _S1428;
        terms_4[int(4)] = _S1428;
        terms_4[int(5)] = _S1428;
        FixedArray<float, 6>  _S1430 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
        pdfs_5[int(0)] = 0.0f;
        pdfs_5[int(1)] = 0.0f;
        pdfs_5[int(2)] = 0.0f;
        pdfs_5[int(3)] = 0.0f;
        pdfs_5[int(4)] = 0.0f;
        pdfs_5[int(5)] = 0.0f;
        *density_6 = 0.0f;
        uint k_7 = 0U;
        float total_2 = 0.0f;
        for(;;)
        {
            if(k_7 < count_7)
            {
            }
            else
            {
                break;
            }
            float _S1431 = (fkClosureWeight((offset_4), (k_7)));
            float total_3 = total_2 + _S1431;
            uint k_8 = k_7 + 1U;
            k_7 = k_8;
            total_2 = total_3;
        }
        bool _S1432 = !(total_2 > 0.0f);
        if(_S1432)
        {
            break;
        }
        k_7 = 0U;
        for(;;)
        {
            if(k_7 < count_7)
            {
            }
            else
            {
                break;
            }
            BSDFMaterial _S1433 = (fkClosureMaterial((offset_4), (k_7)));
            BSDFMaterial _S1434 = pathMaterial(_S1433, wavelength_11);
            Facets _S1435 = drawFacets(in_dir_8, n_12, _S1434, random_state_11);
            FixedArray<float3 , 6>  throughputs_2;
            FixedArray<float, 6>  lp_1;
            BSDF(in_dir_8, out_dir_2, n_12, _S1434, eta_i_8, eta_o_7, refracted_6, _S1435, &throughputs_2, &lp_1);
            float _S1436 = (fkClosureWeight((offset_4), (k_7)));
            i_27 = 0U;
            for(;;)
            {
                if(i_27 < 6U)
                {
                }
                else
                {
                    break;
                }
                bool _S1437 = (lp_1[i_27]) > 0.0f;
                if(_S1437)
                {
                    float3  _S1438 = terms_4[i_27] + make_float3 (_S1436) * throughputs_2[i_27] * make_float3 (lp_1[i_27]);
                    terms_4[i_27] = _S1438;
                    float _S1439 = _S1436 / total_2 * lp_1[i_27];
                    float _S1440 = pdfs_5[i_27] + _S1439;
                    pdfs_5[i_27] = _S1440;
                    float _S1441 = *density_6 + _S1439;
                    *density_6 = _S1441;
                }
                else
                {
                }
                uint i_28 = i_27 + 1U;
                i_27 = i_28;
            }
            uint k_9 = k_7 + 1U;
            k_7 = k_9;
        }
        break;
    }
    i_27 = 0U;
    float3  f_9 = _S1427;
    for(;;)
    {
        if(i_27 < 6U)
        {
        }
        else
        {
            break;
        }
        float3  f_10 = f_9 + terms_4[i_27];
        uint i_29 = i_27 + 1U;
        i_27 = i_29;
        f_9 = f_10;
    }
    return f_9;
}

static __device__ float3  closuresLight_0(float3  in_dir_9, TreeSample * light_2, FKSurface * surface_9, float wavelength_12, float2  eta_3, bool competing_4)
{
    float3  _S1442 = light_2->dir;
    bool _S1443 = (dot_0(surface_9->geometry_n, - in_dir_9) * dot_0(surface_9->geometry_n, light_2->dir)) <= 0.0f;
    float density_7;
    float3  _S1444 = closuresBSDF(in_dir_9, _S1442, surface_9->smooth_n, surface_9->closure_offset, surface_9->closure_count, wavelength_12, eta_3.x, eta_3.y, _S1443, surface_9->random_state, &density_7);
    bool _S1445;
    if(competing_4)
    {
        _S1445 = (light_2->density) != 0.0f;
    }
    else
    {
        _S1445 = false;
    }
    float3  _S1446 = _S1444 * light_2->radiance;
    float _S1447 = light_2->density * light_2->density;
    float _S1448 = _S1447 / (_S1447 + density_7 * density_7);
    float _S1449 = _slang_select(_S1445, _S1448,1.0f);
    return _S1446 * make_float3 (_S1449);
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_10, TreeSample * light_3, float3  smooth_n_6, float3  geometry_n_4, BSDFMaterial * material_23, float eta_i_9, float eta_o_8, bool competing_5, Facets * facets_3)
{
    float3  _S1450 = light_3->dir;
    bool _S1451 = (dot_0(geometry_n_4, - in_dir_10) * dot_0(geometry_n_4, light_3->dir)) <= 0.0f;
    FixedArray<float3 , 6>  throughputs_3;
    FixedArray<float, 6>  pdfs_6;
    BSDF(in_dir_10, _S1450, smooth_n_6, *material_23, eta_i_9, eta_o_8, _S1451, *facets_3, &throughputs_3, &pdfs_6);
    bool _S1452;
    if(competing_5)
    {
        _S1452 = (light_3->density) != 0.0f;
    }
    else
    {
        _S1452 = false;
    }
    float3  _S1453 = make_float3 (0.0f);
    uint i_30 = 0U;
    float3  f_11 = _S1453;
    for(;;)
    {
        if(i_30 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1454 = (pdfs_6[i_30]) > 0.0f;
        if(_S1454)
        {
            float3  f_12;
            if(_S1452)
            {
                float _S1455 = light_3->density;
                float _S1456 = pdfs_6[i_30] / light_3->density;
                float3  f_13 = f_11 + throughputs_3[i_30] * make_float3 (pdfs_6[i_30]) / make_float3 (_S1455 * (1.0f + _S1456 * _S1456));
                f_12 = f_13;
            }
            else
            {
                float3  f_14 = f_11 + throughputs_3[i_30] * make_float3 (pdfs_6[i_30]);
                f_12 = f_14;
            }
            f_11 = f_12;
        }
        uint i_31 = i_30 + 1U;
        i_30 = i_31;
    }
    float3  _S1457 = f_11 * light_3->radiance;
    float3  _S1458 = _S1457 * make_float3 (light_3->density);
    float3  _S1459 = _slang_select(_S1452, _S1458,_S1457);
    return _S1459;
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_2, uint random_state_12, bool refracted_7, uint lobe_4, float pdf_6)
{
    SampleBSDF _S1460;
    (&_S1460)->unit_direction = unit_direction_1;
    (&_S1460)->throughput = throughput_2;
    (&_S1460)->random_state = random_state_12;
    (&_S1460)->refracted = refracted_7;
    (&_S1460)->lobe = lobe_4;
    (&_S1460)->pdf = pdf_6;
    return _S1460;
}

struct ClosurePick_0
{
    BSDFMaterial material_24;
    Facets facets_4;
    float total_4;
};

static __device__ ClosurePick_0 ClosurePick_x24init_0(BSDFMaterial * material_25, Facets * facets_5, float total_5)
{
    ClosurePick_0 _S1461;
    (&_S1461)->material_24 = *material_25;
    (&_S1461)->facets_4 = *facets_5;
    (&_S1461)->total_4 = total_5;
    return _S1461;
}

static __device__ __noinline__ ClosurePick_0 closuresPick_0(float3  in_dir_11, float3  smooth_n_7, uint offset_5, uint count_8, float wavelength_13, uint random_state_13)
{
    uint k_10 = 0U;
    float total_6 = 0.0f;
    for(;;)
    {
        if(k_10 < count_8)
        {
        }
        else
        {
            break;
        }
        float _S1462 = (fkClosureWeight((offset_5), (k_10)));
        float total_7 = total_6 + _S1462;
        uint k_11 = k_10 + 1U;
        k_10 = k_11;
        total_6 = total_7;
    }
    float3  _S1463 = make_float3 (0.0f);
    float3  _S1464 = make_float3 (1.0f);
    Facets _S1465 = Facets_x24init_0(_S1463, _S1463);
    BSDFMaterial _S1466 = Material_x24init_0(_S1463, _S1463, 0.0f, 0.0f, 0.0f, 0.0f, _S1463, _S1464, 1.0f, _S1463, _S1463, 0.5f, 0.0f, 0.0f, _S1463, 0.0f, _S1463, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1464, _S1463);
    Facets _S1467 = _S1465;
    ClosurePick_0 _S1468 = ClosurePick_x24init_0(&_S1466, &_S1467, 0.0f);
    ClosurePick_0 picked_0 = _S1468;
    (&picked_0)->total_4 = total_6;
    bool _S1469 = !(total_6 > 0.0f);
    if(_S1469)
    {
        return picked_0;
    }
    Random _S1470 = draw(random_state_13, 2147483650U);
    float _S1471 = _S1470.value * total_6;
    uint pick_2 = 0U;
    float u_3 = _S1471;
    for(;;)
    {
        uint _S1472 = pick_2 + 1U;
        if(_S1472 < count_8)
        {
        }
        else
        {
            break;
        }
        float _S1473 = (fkClosureWeight((offset_5), (pick_2)));
        bool _S1474 = !(u_3 >= _S1473);
        if(_S1474)
        {
            break;
        }
        float u_4 = u_3 - _S1473;
        pick_2 = _S1472;
        u_3 = u_4;
    }
    BSDFMaterial _S1475 = (fkClosureMaterial((offset_5), (pick_2)));
    BSDFMaterial _S1476 = pathMaterial(_S1475, wavelength_13);
    (&picked_0)->material_24 = _S1476;
    Facets _S1477 = drawFacets(in_dir_11, smooth_n_7, (&picked_0)->material_24, random_state_13);
    (&picked_0)->facets_4 = _S1477;
    return picked_0;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_10, float3  n_i_11, float n_i_dot_v_3, BSDFMaterial material_26, Weights w_14, uint random_state_14)
{
    float2  _S1478 = drawPair(random_state_14, 3U);
    float _S1479 = _S1478.x;
    float _S1480 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1479 * _S1479))))));
    float _S1481 = 6.28318548202514648f * _S1478.y;
    float3  _S1482 = tangentToWorld(make_float3 (_S1480 * (F32_cos((_S1481))), _S1479, _S1480 * (F32_sin((_S1481)))), n_i_11);
    float3  _S1483 = _S1482 + v_10;
    float3  _S1484 = ((((_S1483)) * make_float3(rnorm3df(((_S1483)).x, ((_S1483)).y, ((_S1483)).z))));
    float3  _S1485 = sheenVelvetBSDF(_S1482, v_10, _S1484, n_i_11, material_26, w_14);
    float _S1486 = sheenVelvetPDF(_S1479, n_i_dot_v_3, w_14);
    return SampleBSDF_x24init_0(_S1482, _S1485, random_state_14, false, 4U, _S1486);
}

__device__ __forceinline__ SampleBSDF coatSample(float3  in_dir_12, float3  v_11, float3  coat_h_4, CoatFrame coat_frame_5, Weights w_15, uint random_state_15)
{
    float3  _S1487 = reflect_0(in_dir_12, coat_h_4);
    float3  _S1488 = ((((_S1487)) * make_float3(rnorm3df(((_S1487)).x, ((_S1487)).y, ((_S1487)).z))));
    float3  _S1489 = coatBSDF(w_15);
    float _S1490 = coatPDF(v_11, coat_h_4, coat_frame_5, w_15);
    return SampleBSDF_x24init_0(_S1488, _S1489, random_state_15, false, 5U, _S1490);
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1491 = (F32_sqrt((random_1_0)));
    float _S1492 = 6.28318548202514648f * random_2_0;
    float _S1493 = _S1491 * (F32_cos((_S1492)));
    float _S1494 = _S1491 * (F32_sin((_S1492)));
    float _S1495 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1493 * _S1493 - _S1494 * _S1494))))));
    return make_float3 (_S1493, _S1495, _S1494);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_5, float3  n_i_12, float n_i_dot_v_4, BSDFMaterial material_27, Weights w_16, uint random_state_16)
{
    float2  _S1496 = drawPair(random_state_16, 3U);
    float3  _S1497 = sampleCosWeightedHemisphere(_S1496.x, _S1496.y);
    bool _S1498 = u_5 < (w_16.p_diffuse * w_16.translucent_share);
    float _S1499 = _S1497.y;
    float _S1500 = - _S1499;
    float _S1501 = _slang_select(_S1498, _S1500,_S1499);
    float3  _S1502 = tangentToWorld(make_float3 (_S1497.x, _S1501, _S1497.z), n_i_12);
    float3  _S1503 = diffuseBSDF(_S1502, n_i_12, material_27, w_16);
    float _S1504 = diffusePDF(_S1501, n_i_dot_v_4, material_27, w_16);
    return SampleBSDF_x24init_0(_S1502, _S1503, random_state_16, _S1498, 0U, _S1504);
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_13, ToonProfile profile_3, Weights w_17, uint random_state_17)
{
    float2  _S1505 = drawPair(random_state_17, 3U);
    float _S1506 = _S1505.x * profile_3.norm / 6.28318548202514648f;
    float core_0;
    if(profile_3.glossy)
    {
        float _S1507 = (F32_acos((clamp_0(1.0f - _S1506, -1.0f, 1.0f))));
        core_0 = _S1507;
    }
    else
    {
        float _S1508 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1506)))), (1.0f))))));
        core_0 = _S1508;
    }
    float _S1509 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1510 = core_0 < (profile_3.a);
    float _S1511 = _slang_select(_S1510, core_0,_S1509);
    float t_11 = _S1511;
    int k_12 = int(0);
    for(;;)
    {
        if(k_12 < int(8))
        {
        }
        else
        {
            break;
        }
        float _S1512 = toonP(t_11, profile_3.a, profile_3.s);
        float _S1513 = _S1512 * (F32_sin((t_11)));
        float _S1514 = (F32_cos((t_11)));
        float _S1515 = _slang_select(profile_3.glossy, 1.0f,_S1514);
        float _S1516 = _S1513 * _S1515;
        float _S1517 = toonIntegral(t_11, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1518 = (_S1517 - _S1506) / _S1516;
        bool _S1519 = _S1516 > 0.0f;
        float _S1520 = _slang_select(_S1519, _S1518,0.0f);
        float _S1521 = clamp_0(t_11 - _S1520, 0.0f, profile_3.b);
        int k_13 = k_12 + int(1);
        t_11 = _S1521;
        k_12 = k_13;
    }
    float _S1522 = 6.28318548202514648f * _S1505.y;
    float _S1523 = (F32_sin((t_11)));
    float3  _S1524 = tangentToWorld(make_float3 (_S1523 * (F32_cos((_S1522))), (F32_cos((t_11))), _S1523 * (F32_sin((_S1522)))), profile_3.axis);
    float3  _S1525 = toonBSDF(_S1524, n_i_13, profile_3, w_17);
    bool _S1526 = (dot_0(n_i_13, _S1524)) < 0.0f;
    float _S1527 = toonPDF(_S1524, n_i_13, profile_3, w_17);
    return SampleBSDF_x24init_0(_S1524, _S1525, random_state_17, _S1526, 6U, _S1527);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_2, float3  n_i_14, float alpha_7, AnisotropicFrame frame_5, BSDFMaterial material_28, Weights w_18, float pdf_h_2, float eta_i_10, float eta_o_9, uint random_state_18)
{
    float _S1528 = maskingG1(w_18.refracted, n_i_14, -1.0f, alpha_7, frame_5);
    float3  _S1529 = refractBSDF(_S1528, material_28, w_18);
    float _S1530 = refractPDF(dot_0(w_18.refracted, ggx_n_2), pdf_h_2, w_18, eta_i_10, eta_o_9);
    return SampleBSDF_x24init_0(w_18.refracted, _S1529, random_state_18, true, 1U, _S1530);
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_13, float3  ggx_n_3, float3  n_i_15, float alpha_8, AnisotropicFrame frame_6, Weights w_19, float pdf_h_3, uint random_state_19)
{
    float3  _S1531 = reflect_0(in_dir_13, ggx_n_3);
    float3  _S1532 = ((((_S1531)) * make_float3(rnorm3df(((_S1531)).x, ((_S1531)).y, ((_S1531)).z))));
    float _S1533 = maskingG1(_S1532, n_i_15, 1.0f, alpha_8, frame_6);
    float3  _S1534 = reflectBSDF(_S1533, w_19);
    float _S1535 = reflectPDF(pdf_h_3, w_19);
    return SampleBSDF_x24init_0(_S1532, _S1534, random_state_19, false, 2U, _S1535);
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_14, float3  n_13, BSDFMaterial material_29, float eta_i_11, float eta_o_10, Facets facets_6, uint random_init_0, float2  screen_space_0)
{
    float3  _S1536 = negate_0(in_dir_14);
    float _S1537 = dot_0(n_13, _S1536);
    float _S1538 = sign_0(_S1537);
    float3  n_i_16 = n_13 * make_float3 (_S1538);
    float _S1539 = (F32_abs((_S1537)));
    float _S1540 = material_29.roughness;
    float _S1541 = _S1540 * _S1540;
    AnisotropicFrame _S1542 = anisotropicFrame(material_29, n_i_16);
    SheenProfile _S1543 = sheenProfile(_S1536, n_i_16, material_29);
    CoatFrame _S1544 = coatFrame(material_29, n_i_16);
    float3  _S1545 = coatSeries(_S1544, material_29);
    Weights _S1546 = lobeWeights(in_dir_14, _S1536, n_i_16, facets_6.h, facets_6.coat_h, facets_6.h, facets_6.coat_h, _S1542, _S1543, _S1544, _S1545, material_29, eta_i_11, eta_o_10);
    Random _S1547 = draw(random_init_0, 2U);
    bool _S1548 = (_S1547.value) < (_S1546.p_sheen_velvet);
    if(_S1548)
    {
        SampleBSDF _S1549 = sheenVelvetSample(_S1536, n_i_16, _S1539, material_29, _S1546, _S1547.state);
        return _S1549;
    }
    float _S1550 = _S1547.value - _S1546.p_sheen_velvet;
    bool _S1551 = _S1550 < (_S1546.p_coat);
    if(_S1551)
    {
        SampleBSDF _S1552 = coatSample(in_dir_14, _S1536, facets_6.coat_h, _S1544, _S1546, _S1547.state);
        return _S1552;
    }
    float _S1553 = _S1550 - _S1546.p_coat;
    bool _S1554 = _S1553 < (_S1546.p_diffuse);
    if(_S1554)
    {
        SampleBSDF _S1555 = diffuseSample(_S1553, n_i_16, _S1539, material_29, _S1546, _S1547.state);
        return _S1555;
    }
    bool _S1556 = _S1553 < (_S1546.p_diffuse + _S1546.p_toon);
    if(_S1556)
    {
        ToonProfile _S1557 = toonProfile(_S1536, n_i_16, material_29);
        SampleBSDF _S1558 = toonSample(n_i_16, _S1557, _S1546, _S1547.state);
        return _S1558;
    }
    float _S1559 = vndfPDF(_S1536, facets_6.h, n_i_16, _S1539, _S1541, _S1542, _S1546.v_dot_h);
    bool _S1560 = (_S1553 - _S1546.p_toon) < (_S1546.p_diffuse + _S1546.p_refract);
    if(_S1560)
    {
        SampleBSDF _S1561 = refractSample(facets_6.h, n_i_16, _S1541, _S1542, material_29, _S1546, _S1559, eta_i_11, eta_o_10, _S1547.state);
        return _S1561;
    }
    SampleBSDF _S1562 = reflectSample(in_dir_14, facets_6.h, n_i_16, _S1541, _S1542, _S1546, _S1559, _S1547.state);
    return _S1562;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_15, float3  out_dir_3, float3  n_14, float eta_i_12, float eta_o_11)
{
    float3  _S1563 = negate_0(in_dir_15);
    float3  _S1564 = negate_0(make_float3 (eta_i_12) * _S1563 + make_float3 (eta_o_11) * out_dir_3);
    float3  _S1565 = ((((_S1564)) * make_float3(rnorm3df(((_S1564)).x, ((_S1564)).y, ((_S1564)).z))));
    float _S1566 = sign_0(dot_0(n_14, _S1563));
    float _S1567 = sign_0(dot_0(_S1564, n_14 * make_float3 (_S1566)));
    return _S1565 * make_float3 (_S1567);
}

static __device__ __noinline__ float closuresDensity_0(float3  in_dir_16, float3  out_dir_4, float3  n_15, uint offset_6, uint count_9, float wavelength_14, float eta_i_13, float eta_o_12, bool refracted_8, uint random_state_20)
{
    float density_8;
    FixedArray<float3 , 6>  terms_5;
    FixedArray<float, 6>  pdfs_7;
    for(;;)
    {
        float3  _S1568 = make_float3 (0.0f);
        FixedArray<float3 , 6>  _S1569 = { { _S1568, _S1568, _S1568, _S1568, _S1568, _S1568 } };
        terms_5[int(0)] = _S1568;
        terms_5[int(1)] = _S1568;
        terms_5[int(2)] = _S1568;
        terms_5[int(3)] = _S1568;
        terms_5[int(4)] = _S1568;
        terms_5[int(5)] = _S1568;
        FixedArray<float, 6>  _S1570 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
        pdfs_7[int(0)] = 0.0f;
        pdfs_7[int(1)] = 0.0f;
        pdfs_7[int(2)] = 0.0f;
        pdfs_7[int(3)] = 0.0f;
        pdfs_7[int(4)] = 0.0f;
        pdfs_7[int(5)] = 0.0f;
        uint k_14 = 0U;
        float total_8 = 0.0f;
        for(;;)
        {
            if(k_14 < count_9)
            {
            }
            else
            {
                break;
            }
            float _S1571 = (fkClosureWeight((offset_6), (k_14)));
            float total_9 = total_8 + _S1571;
            uint k_15 = k_14 + 1U;
            k_14 = k_15;
            total_8 = total_9;
        }
        bool _S1572 = !(total_8 > 0.0f);
        if(_S1572)
        {
            density_8 = 0.0f;
            break;
        }
        k_14 = 0U;
        float density_9 = 0.0f;
        for(;;)
        {
            if(k_14 < count_9)
            {
            }
            else
            {
                break;
            }
            BSDFMaterial _S1573 = (fkClosureMaterial((offset_6), (k_14)));
            BSDFMaterial _S1574 = pathMaterial(_S1573, wavelength_14);
            Facets _S1575 = drawFacets(in_dir_16, n_15, _S1574, random_state_20);
            FixedArray<float3 , 6>  throughputs_4;
            FixedArray<float, 6>  lp_2;
            BSDF(in_dir_16, out_dir_4, n_15, _S1574, eta_i_13, eta_o_12, refracted_8, _S1575, &throughputs_4, &lp_2);
            float _S1576 = (fkClosureWeight((offset_6), (k_14)));
            uint i_32 = 0U;
            density_8 = density_9;
            for(;;)
            {
                if(i_32 < 6U)
                {
                }
                else
                {
                    break;
                }
                bool _S1577 = (lp_2[i_32]) > 0.0f;
                if(_S1577)
                {
                    float3  _S1578 = terms_5[i_32] + make_float3 (_S1576) * throughputs_4[i_32] * make_float3 (lp_2[i_32]);
                    terms_5[i_32] = _S1578;
                    float _S1579 = _S1576 / total_8 * lp_2[i_32];
                    float _S1580 = pdfs_7[i_32] + _S1579;
                    pdfs_7[i_32] = _S1580;
                    float density_10 = density_8 + _S1579;
                    density_8 = density_10;
                }
                else
                {
                }
                uint i_33 = i_32 + 1U;
                i_32 = i_33;
            }
            uint k_16 = k_14 + 1U;
            k_14 = k_16;
            density_9 = density_8;
        }
        density_8 = density_9;
        break;
    }
    return density_8;
}

static __device__ bool boundsVolume_0(FKSurface * surface_10)
{
    return surface_10->encloses;
}

static __device__ Shift walk_0(Domain * dom_8, Reservoir * r_9, bool replay_2, float scale_4, Selection * sel_8)
{
    bool collides_0;
    bool turned_1;
    bool is_inside_5;
    bool viewed_0;
    bool _S1581;
    bool _S1582;
    bool _S1583;
    uint b_7;
    uint layer_1;
    float3  spectral_weight_1;
    float3  throughput_3;
    float3  chain_throughput_1;
    float density_11;
    float spread_1;
    float width_3;
    float sky_pdf_1;
    float wavelength_15;
    float threshold_0;
    int _S1584;
    Shift ended_0;
    float density_12;
    float spread_2;
    float width_4;
    float sky_pdf_2;
    uint b_8;
    float spread_3;
    float width_5;
    float3  _S1585 = make_float3 (0.0f);
    Shift _S1586 = Shift_x24init_0(_S1585, 0.0f);
    uint _S1587 = r_9->path;
    uint _S1588 = extractBits_0(r_9->path, 0U, 5U);
    uint _S1589 = extractBits_0(_S1587, 5U, 5U);
    uint _S1590 = extractBits_0(_S1587, 10U, 2U);
    uint _S1591 = extractBits_0(_S1587, 12U, 3U);
    bool passes_0;
    if(replay_2)
    {
        uint _S1592 = (fcptMaxBounces());
        bool _S1593 = _S1591 == 1U;
        if(_S1593)
        {
            passes_0 = true;
        }
        else
        {
            passes_0 = _S1591 == 2U;
        }
        uint _S1594 = _slang_select(passes_0, 1U,0U);
        passes_0 = _S1588 > (_S1592 + _S1594);
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        return _S1586;
    }
    uint _S1595 = _S1589 - 1U;
    bool _S1596 = _S1591 == 3U;
    uint _S1597 = _slang_select(_S1596, 1U,0U);
    uint _S1598 = _S1588 + _S1597;
    bool _S1599 = _S1590 == 0U;
    uint _S1600 = _slang_select(_S1599, _S1598,_S1595);
    FKHit _S1601 = (fcptReservoirHit((*r_9)));
    float3  _S1602 = dom_8->x0;
    float3  _S1603 = dom_8->x1 - dom_8->x0;
    float3  _S1604 = ((((_S1603)) * make_float3(rnorm3df(((_S1603)).x, ((_S1603)).y, ((_S1603)).z))));
    FKRay _S1605 = Ray_x24init_0(dom_8->x1, _S1604);
    FKRay ray_3 = _S1605;
    FKHit hit_4 = dom_8->hit;
    float3  scatter_in_0 = _S1585;
    float3  throughput_4 = make_float3 (1.0f);
    float3  weight_2 = throughput_4;
    float3  glowed_0 = _S1585;
    float3  extinction_in_0 = _S1585;
    float g_in_0 = 0.0f;
    uint filling_2 = 4294967295U;
    float _S1606 = dom_8->spread;
    float _S1607 = dom_8->width;
    float _S1608 = length_0(_S1603);
    NEEVertex _S1609 = NEEVertex_x24init_0(true, 0.0f, _S1585, _S1585, _S1585);
    NEEVertex nee_vertex_1 = _S1609;
    Vertex _S1610 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    Vertex prev_1 = _S1610;
    Reservoir _S1611 = (Reservoir{});
    Reservoir chain_1 = _S1611;
    uint _S1612 = r_9->seed;
    (&chain_1)->seed = r_9->seed;
    uint _S1613 = extractBits_0(_S1587, 24U, 8U);
    uint _S1614 = insertBits_0(0U, _S1613, 24U, 8U);
    (&chain_1)->path = _S1614;
    (&ray_3)->origin = _S1602;
    (&hit_4)->distance = _S1608;
    FKMedium _S1615 = (fcptCameraMedium(((&ray_3)->unit_direction), ((&hit_4)->distance), (&filling_2)));
    uint _S1616 = filling_2;
    bool _S1617 = (fcptVaryingUsed());
    uint _S1618 = _slang_select(_S1617, _S1616,4294967295U);
    filling_2 = _S1618;
    scatter_in_0 = _S1615.scatter;
    extinction_in_0 = _S1615.extinction;
    g_in_0 = _S1615.g;
    Reservoir _S1619 = chain_1;
    uint _S1620 = filling_2;
    for(;;)
    {
        bool _S1621 = (fcptVaryingUsed());
        if(_S1621)
        {
            passes_0 = _S1620 != 4294967295U;
        }
        else
        {
            passes_0 = false;
        }
        if(passes_0)
        {
            float _S1622 = (fcptMajorant((_S1620)));
            bool _S1623 = _S1622 > 0.0f;
            collides_0 = _S1623;
        }
        else
        {
            bool _S1624 = any_1(scatter_in_0 > make_float3 (0.0f));
            collides_0 = _S1624;
        }
        if(replay_2)
        {
            turned_1 = 4294967295U == _S1600;
        }
        else
        {
            turned_1 = false;
        }
        if(turned_1)
        {
            turned_1 = _S1590 == 1U;
        }
        else
        {
            turned_1 = false;
        }
        if(turned_1)
        {
            turned_1 = collides_0;
        }
        else
        {
            turned_1 = false;
        }
        if(turned_1)
        {
            ended_0 = _S1586;
            sky_pdf_1 = 0.0f;
            spread_1 = _S1606;
            width_3 = _S1607;
            density_11 = 1.0f;
            throughput_3 = throughput_4;
            b_7 = 4294967295U;
            passes_0 = true;
            break;
        }
        bool _S1625 = (&prev_1)->rough;
        if(_S1625)
        {
            turned_1 = !collides_0;
        }
        else
        {
            turned_1 = false;
        }
        (&prev_1)->rough = turned_1;
        uint _S1626 = stream(_S1612, 384U);
        uint tracking_0 = _S1626;
        weight_2 = throughput_4;
        glowed_0 = _S1585;
        b_7 = 4294967295U;
        spectral_weight_1 = throughput_4;
        density_11 = 1.0f;
        spread_1 = _S1606;
        width_3 = _S1607;
        sky_pdf_1 = 0.0f;
        for(;;)
        {
            if(((&hit_4)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S1584 = int(1);
                break;
            }
            float _S1627 = (&hit_4)->distance;
            if(passes_0)
            {
                float3  _S1628 = (&ray_3)->origin;
                float3  _S1629 = (&ray_3)->unit_direction;
                float _S1630 = (&hit_4)->distance;
                bool _S1631 = b_7 == 4294967295U;
                uint _S1632 = _slang_select(_S1631, 0U,b_7);
                uint _S1633 = (&prev_1)->lobe;
                uint _S1634 = _slang_select(_S1631, 3U,_S1633);
                float _S1635 = (fcptTrackMedium((_S1620), (_S1628), (_S1629), (_S1630), (&tracking_0), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1632), (_S1634), (_S1631)));
                wavelength_15 = _S1635;
            }
            else
            {
                if(collides_0)
                {
                    uint _S1636 = noiseAddress(_S1612, b_7);
                    Random _S1637 = draw(_S1636, 10U);
                    float _S1638 = 3.0f * _S1637.value;
                    uint _S1639 = (U32_min((uint(_S1638)), (2U)));
                    float _S1640 = - (F32_log((1.0f - (_S1638 - float(_S1639))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S1639);
                    wavelength_15 = _S1640;
                }
                else
                {
                    wavelength_15 = _S1627;
                }
            }
            bool _S1641 = !(wavelength_15 < ((&hit_4)->distance));
            if(_S1641)
            {
                _S1584 = int(1);
                break;
            }
            fcptScattered((scatter_in_0), (extinction_in_0));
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
                uint _S1642 = b_7 + 1U;
                uint _S1643 = (fcptMaxBounces());
                is_inside_5 = _S1642 <= _S1643;
            }
            else
            {
                is_inside_5 = false;
            }
            if(is_inside_5)
            {
                float3  _S1644 = pathColor(spectral_weight_1 * glowed_0, throughput_4, 0.0f);
                float3  _S1645 = _S1644 / make_float3 (density_11);
                float3  _S1646 = sel_8->glow + _S1645;
                sel_8->glow = _S1646;
            }
            else
            {
            }
            glowed_0 = _S1585;
            uint b_9 = b_7 + 1U;
            uint _S1647 = (fcptMaxBounces());
            bool _S1648 = b_9 > _S1647;
            if(_S1648)
            {
                _S1584 = int(0);
                ended_0 = _S1586;
                wavelength_15 = spread_1;
                threshold_0 = width_3;
                throughput_3 = spectral_weight_1;
                layer_1 = b_9;
                break;
            }
            float3  _S1649 = (&ray_3)->origin + make_float3 (wavelength_15) * (&ray_3)->unit_direction;
            (&ray_3)->origin = _S1649;
            bool _S1650 = !passes_0;
            if(_S1650)
            {
                float3  _S1651 = flightWeight_0(scatter_in_0, extinction_in_0, wavelength_15, true);
                float3  _S1652 = spectral_weight_1 * _S1651;
                throughput_3 = _S1652;
            }
            else
            {
                float3  _S1653 = spectral_weight_1 * weight_2;
                throughput_3 = _S1653;
            }
            uint _S1654 = stream(_S1612, b_9 + 320U);
            tracking_0 = _S1654;
            weight_2 = throughput_4;
            float width_6 = width_3 + spread_1 * wavelength_15;
            float _S1655 = spread_1 + 3.14159274101257324f;
            bool _S1656 = !replay_2;
            if(_S1656)
            {
                viewed_0 = true;
            }
            else
            {
                bool _S1657 = b_9 == _S1600;
                if(_S1657)
                {
                    viewed_0 = _S1650;
                }
                else
                {
                    viewed_0 = false;
                }
            }
            if(viewed_0)
            {
                float3  _S1658 = (&ray_3)->origin;
                float3  _S1659 = (&ray_3)->unit_direction;
                float3  _S1660 = (&ray_3)->unit_direction;
                uint _S1661 = noiseAddress(_S1612, b_9);
                float3  _S1662 = extinction_in_0;
                float3  _S1663 = extinction_in_0;
                uint2  _S1664 = make_uint2 (_S1620);
                float3  _S1665 = (&ray_3)->unit_direction;
                uint _S1666 = arrivalLobe_0(b_9, (&prev_1)->lobe);
                FKHit _S1667 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1668 = _S1667;
                ShadowContext _S1669 = ShadowContext_x24init_0(_S1662, _S1663, _S1664, _S1665, b_9, _S1666, false, wavelength_15, width_6, &_S1668, false);
                ShadowContext _S1670 = _S1669;
                TreeSample _S1671 = sampleLightTree_0(_S1658, _S1659, _S1660, 0.0f, true, _S1661, &_S1670);
                float _S1672 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S1671.dir));
                uint _S1673 = (fcptMaxBounces());
                bool _S1674 = b_9 < _S1673;
                if(_S1674)
                {
                    _S1581 = (_S1671.density) > 0.0f;
                }
                else
                {
                    _S1581 = false;
                }
                float _S1675 = _slang_select(_S1581, _S1672,0.0f);
                float3  _S1676 = throughput_3 * _S1671.radiance;
                float _S1677 = powerHeuristic(_S1671.density, _S1675);
                float3  _S1678 = pathColor(_S1676 * make_float3 (_S1672 * _S1677), throughput_4, 0.0f);
                chain_throughput_1 = _S1678;
            }
            else
            {
                chain_throughput_1 = _S1585;
            }
            if(replay_2)
            {
                _S1581 = b_9 == _S1600;
            }
            else
            {
                _S1581 = false;
            }
            if(_S1581)
            {
                bool _S1679 = _S1590 == 2U;
                if(_S1679)
                {
                    float _S1680 = resamplingTarget(chain_throughput_1);
                    passes_0 = _S1680 > 0.0f;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    Shift _S1681 = Shift_x24init_0(chain_throughput_1, 1.0f);
                    _S1584 = int(0);
                    ended_0 = _S1681;
                    wavelength_15 = _S1655;
                    threshold_0 = width_6;
                    layer_1 = b_9;
                    break;
                }
                _S1584 = int(0);
                ended_0 = _S1586;
                wavelength_15 = _S1655;
                threshold_0 = width_6;
                layer_1 = b_9;
                break;
            }
            if(replay_2)
            {
                uint _S1682 = (fcptMaxBounces());
                _S1582 = b_9 >= _S1682;
            }
            else
            {
                _S1582 = false;
            }
            if(_S1582)
            {
                _S1584 = int(0);
                ended_0 = _S1586;
                wavelength_15 = _S1655;
                threshold_0 = width_6;
                layer_1 = b_9;
                break;
            }
            if(_S1656)
            {
                Reservoir candidate_4 = _S1619;
                uint _S1683 = extractBits_0(_S1619.path, 24U, 8U);
                uint _S1684 = insertBits_0(0U, _S1683, 24U, 8U);
                uint _S1685 = extractBits_0(_S1619.path, 10U, 2U);
                bool _S1686 = _S1685 == 1U;
                if(_S1686)
                {
                    float3  _S1687 = safeDivide(chain_throughput_1, _S1585);
                    (&candidate_4)->radiance = _S1687;
                }
                else
                {
                    uint _S1688 = insertBits_0(_S1684, b_9 + 1U, 5U, 5U);
                    uint _S1689 = insertBits_0(_S1688, 2U, 10U, 2U);
                    (&candidate_4)->path = _S1689;
                }
                Reservoir _S1690 = withEnd(candidate_4, 0U, b_9, chain_throughput_1);
                offer(sel_8, _S1690, chain_throughput_1 * make_float3 (scale_4) / make_float3 (density_11));
                float _S1691 = survivalProbability(abs_0(throughput_3), density_11);
                uint _S1692 = (fcptMaxBounces());
                bool _S1693 = b_9 >= _S1692;
                if(_S1693)
                {
                    _S1583 = true;
                }
                else
                {
                    bool _S1694 = _S1691 < 1.0f;
                    if(_S1694)
                    {
                        uint _S1695 = noiseAddress(_S1612, b_9);
                        Random _S1696 = draw(_S1695, 8U);
                        _S1583 = _S1691 < (_S1696.value);
                    }
                    else
                    {
                        _S1583 = false;
                    }
                }
                if(_S1583)
                {
                    _S1584 = int(0);
                    ended_0 = _S1586;
                    wavelength_15 = _S1655;
                    threshold_0 = width_6;
                    layer_1 = b_9;
                    break;
                }
                float _S1697 = density_11 * _S1691;
                density_11 = _S1697;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S1698 = noiseAddress(_S1612, b_9);
            float3  _S1699 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S1698, &phase_pdf_0);
            (&ray_3)->unit_direction = _S1699;
            NEEVertex _S1700 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_3)->origin, _S1585, (&ray_3)->origin);
            nee_vertex_1 = _S1700;
            Vertex _S1701 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_1 = _S1701;
            float _S1702 = (&prev_1)->pdf;
            FKRay _S1703 = ray_3;
            FKHit _S1704 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S1705 = (fcptTraverseInstanceBVH((_S1703), (true), (4.294967296e+09f), (false), (_S1704), (false)));
            hit_4 = _S1705;
            b_7 = b_9;
            spectral_weight_1 = throughput_3;
            spread_1 = _S1655;
            width_3 = width_6;
            sky_pdf_1 = _S1702;
        }
        if(_S1584 != int(1))
        {
            spread_1 = wavelength_15;
            width_3 = threshold_0;
            b_7 = layer_1;
            passes_0 = true;
            break;
        }
        ended_0 = _S1586;
        throughput_3 = spectral_weight_1;
        passes_0 = false;
        break;
    }
    if(passes_0)
    {
        return ended_0;
    }
    bool _S1706 = b_7 == 4294967295U;
    bool _S1707 = ((&hit_4)->instance_index) == 4294967295U;
    if(_S1707)
    {
        Reservoir _S1708 = chain_1;
        FKRay _S1709 = ray_3;
        Vertex _S1710 = prev_1;
        NEEVertex _S1711 = nee_vertex_1;
        Shift _S1712 = escape_0(r_9, replay_2, _S1600, _S1590, _S1588, _S1591, scale_4, _S1614, &_S1708, _S1585, b_7, &_S1709, throughput_3, density_11, &_S1710, &_S1711, sky_pdf_1, throughput_4, 0.0f, sel_8);
        return _S1712;
    }
    FKHit _S1713 = hit_4;
    uint _S1714 = filling_2;
    float3  _S1715 = scatter_in_0;
    float3  _S1716 = extinction_in_0;
    float3  _S1717 = weight_2;
    float3  _S1718 = glowed_0;
    float3  _S1719 = (&ray_3)->origin + make_float3 (_S1713.distance) * (&ray_3)->unit_direction;
    (&ray_3)->origin = _S1719;
    bool _S1720 = (fcptVaryingUsed());
    if(_S1720)
    {
        passes_0 = _S1714 != 4294967295U;
    }
    else
    {
        passes_0 = false;
    }
    if(passes_0)
    {
        bool _S1721 = !replay_2;
        if(_S1721)
        {
            float3  _S1722 = pathColor(throughput_3 * _S1718, throughput_4, 0.0f);
            float3  _S1723 = _S1722 / make_float3 (density_11);
            float3  _S1724 = sel_8->glow + _S1723;
            sel_8->glow = _S1724;
        }
        else
        {
        }
        float3  _S1725 = throughput_3 * _S1717;
        throughput_3 = _S1725;
    }
    else
    {
        bool _S1726 = any_1(_S1716 > _S1585);
        if(_S1726)
        {
            float3  _S1727 = flightWeight_0(_S1715, _S1716, _S1713.distance, false);
            float3  _S1728 = throughput_3 * _S1727;
            throughput_3 = _S1728;
        }
        else
        {
        }
    }
    float width_7 = width_3 + spread_1 * _S1713.distance;
    float2  _S1729 = dom_8->raster;
    uint _S1730 = b_7 + 1U;
    float2  raster_1 = _S1729;
    b_7 = _S1730;
    layer_1 = 0U;
    width_3 = width_7;
    passes_0 = false;
    wavelength_15 = 0.0f;
    threshold_0 = 0.0f;
    turned_1 = false;
    is_inside_5 = false;
    spectral_weight_1 = throughput_4;
    chain_throughput_1 = _S1585;
    float3  reconnection_0 = _S1585;
    viewed_0 = _S1706;
    for(;;)
    {
        float2  _S1731 = make_float2 (-1.0f);
        bool _S1732 = (fcptLampsUsed());
        if(_S1732)
        {
            collides_0 = ((&hit_4)->is_point_light) == 1U;
        }
        else
        {
            collides_0 = false;
        }
        if(replay_2)
        {
            _S1581 = _S1590 == 1U;
        }
        else
        {
            _S1581 = false;
        }
        if(_S1581)
        {
            _S1582 = b_7 == _S1589;
        }
        else
        {
            _S1582 = false;
        }
        if(_S1582)
        {
            bool _S1733 = ((&hit_4)->instance_index) != (_S1601.instance_index);
            if(_S1733)
            {
                _S1583 = true;
            }
            else
            {
                _S1583 = ((&hit_4)->triangle_index) != (_S1601.triangle_index);
            }
        }
        else
        {
            _S1583 = false;
        }
        if(_S1583)
        {
            return _S1586;
        }
        FKMedium _S1734 = Medium_x24init_0(_S1585, _S1585, 0.0f);
        BSDFMaterial _S1735 = Material_x24init_0(_S1585, _S1585, 0.0f, 0.0f, 0.0f, 0.0f, _S1585, throughput_4, 1.0f, _S1585, _S1585, 0.5f, 0.0f, 0.0f, _S1585, 0.0f, _S1585, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, throughput_4, _S1585);
        FKMedium _S1736 = _S1734;
        FKSurface _S1737 = Surface_x24init_0(_S1585, _S1585, 0.0f, &_S1735, false, 0U, 1.0f, false, &_S1736, 4294967295U, _S1585, 0U, 0U);
        FKSurface surface_11 = _S1737;
        bool _S1738 = !collides_0;
        bool scatter_2;
        bool is_inside_6;
        float3  throughput_5;
        float3  front_n_0;
        float geometry_density_0;
        if(_S1738)
        {
            uint _S1739 = noiseAddress(_S1612, b_7);
            uint _S1740 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            FKSurface _S1741 = (fcptSurfaceAtPath((hit_4), ((&ray_3)->origin), (_S1739), (width_3), (layer_1), (b_7), (_S1740), ((&ray_3)->unit_direction), (raster_1)));
            surface_11 = _S1741;
            float3  _S1742 = (&(&surface_11)->material)->emissive;
            float3  _S1743 = _slang_select(passes_0, _S1585,_S1742);
            (&(&surface_11)->material)->emissive = _S1743;
            uint _S1744 = noiseAddress(_S1612, b_7);
            Random _S1745 = draw(_S1744, 9U);
            FKSurface _S1746 = surface_11;
            FKSurface _S1747 = uncovered_0(&_S1746, _S1745.value);
            surface_11 = _S1747;
            float3  _S1748 = (&surface_11)->smooth_n;
            float _S1749 = facingSign((&(&surface_11)->material)->transmission, (&surface_11)->geometry_n, (&ray_3)->unit_direction);
            bool _S1750 = _S1749 < 0.0f;
            bool _S1751 = ((&(&surface_11)->material)->transmission) > 0.0f;
            if(_S1751)
            {
                bool _S1752 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                scatter_2 = _S1752;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1753 = surface_11;
            FKSurface _S1754 = facingRay_0(&_S1753, (&ray_3)->unit_direction);
            surface_11 = _S1754;
            if(passes_0)
            {
                bool _S1755 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                is_inside_6 = _S1755;
            }
            else
            {
                is_inside_6 = scatter_2;
            }
            if(is_inside_6)
            {
                float _S1756 = (&hit_4)->distance;
                float3  _S1757 = (&(&surface_11)->material)->absorption;
                float _S1758 = upsample((&(&surface_11)->material)->absorption, wavelength_15);
                float3  _S1759 = make_float3 (_S1758);
                bool _S1760 = wavelength_15 > 0.0f;
                float3  _S1761 = _slang_select(_S1760, _S1759,_S1757);
                float3  _S1762 = beerLambert(_S1756, _S1761);
                float3  _S1763 = throughput_3 * _S1762;
                throughput_5 = _S1763;
            }
            else
            {
                throughput_5 = throughput_3;
            }
            bool _S1764 = !(&surface_11)->skip;
            float geometry_density_1 = (F32_abs((dot_0((&surface_11)->geometry_n, (&ray_3)->unit_direction)))) / ((&hit_4)->distance * (&hit_4)->distance);
            bool _S1765 = b_7 == _S1730;
            if(_S1765)
            {
                float _S1766 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1766;
            }
            else
            {
                geometry_density_0 = threshold_0;
            }
            float _S1767 = geometry_density_0;
            scatter_2 = _S1764;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S1767;
            front_n_0 = _S1748;
            turned_1 = _S1750;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            throughput_5 = throughput_3;
            front_n_0 = _S1585;
            is_inside_6 = is_inside_5;
        }
        bool _S1768;
        if(scatter_2)
        {
            _S1768 = (&prev_1)->rough;
        }
        else
        {
            _S1768 = false;
        }
        bool _S1769;
        if(_S1768)
        {
            _S1769 = ((&prev_1)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S1769 = false;
        }
        float _S1770 = dot_0((&surface_11)->smooth_n, - (&ray_3)->unit_direction);
        bool _S1771 = (fcptDispersionUsed());
        bool _S1772;
        if(_S1771)
        {
            _S1772 = wavelength_15 == 0.0f;
        }
        else
        {
            _S1772 = false;
        }
        bool _S1773;
        if(_S1772)
        {
            _S1773 = scatter_2;
        }
        else
        {
            _S1773 = false;
        }
        bool _S1774;
        if(_S1773)
        {
            bool _S1775 = dispersive((&surface_11)->material);
            _S1774 = _S1775;
        }
        else
        {
            _S1774 = false;
        }
        float3  throughput_6;
        if(_S1774)
        {
            uint _S1776 = stream(_S1612, 512U);
            Random _S1777 = pcg(_S1776);
            uint _S1778 = extractBits_0(_S1587, 25U, 7U);
            float _S1779 = (float(_S1778) + _S1777.value) / 128.0f;
            uint _S1780 = extractBits_0(_S1587, 24U, 1U);
            bool _S1781 = _S1780 == 1U;
            float _S1782 = _slang_select(_S1781, _S1779,_S1777.value);
            float2  _S1783 = sampleWavelength(_S1782);
            float wavelength_16 = _S1783.x;
            float3  _S1784 = wavelengthWeights(wavelength_16);
            float3  _S1785 = _S1784 / make_float3 (_S1783.y);
            float _S1786 = upsample(throughput_5, wavelength_16);
            float3  _S1787 = make_float3 (_S1786);
            float _S1788 = upsample(scatter_in_0, wavelength_16);
            float3  _S1789 = make_float3 (_S1788);
            scatter_in_0 = _S1789;
            float _S1790 = upsample(extinction_in_0, wavelength_16);
            float3  _S1791 = make_float3 (_S1790);
            extinction_in_0 = _S1791;
            wavelength_15 = wavelength_16;
            throughput_6 = _S1787;
            spectral_weight_1 = _S1785;
        }
        else
        {
            throughput_6 = throughput_5;
        }
        BSDFMaterial material_30 = pathMaterial((&surface_11)->material, wavelength_15);
        bool _S1792 = (fcptHairUsed());
        bool _S1793;
        if(_S1792)
        {
            _S1793 = (dot_0((&surface_11)->hair, (&surface_11)->hair)) > 0.0f;
        }
        else
        {
            _S1793 = false;
        }
        bool _S1794;
        if(_S1793)
        {
            _S1794 = true;
        }
        else
        {
            BSDFMaterial _S1795 = material_30;
            bool _S1796 = isTranslucent_0(&_S1795);
            _S1794 = _S1796;
        }
        bool _S1797;
        if(_S1794)
        {
            _S1797 = true;
        }
        else
        {
            bool _S1798 = (material_30.transmission) > 0.0f;
            if(_S1798)
            {
                uint _S1799 = (fcptLayers((hit_4)));
                _S1797 = _S1799 == 1U;
            }
            else
            {
                _S1797 = false;
            }
        }
        float2  _S1800 = wavelengthEta(material_30, _S1770, wavelength_15);
        Facets facets_7;
        if(_S1793)
        {
            Facets _S1801 = Facets_x24init_0(_S1585, _S1585);
            facets_7 = _S1801;
        }
        else
        {
            Facets _S1802 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_30, (&surface_11)->random_state);
            facets_7 = _S1802;
        }
        bool _S1803 = ((&surface_11)->closure_count) >= 2U;
        bool nee_1;
        if(scatter_2)
        {
            uint _S1804 = (fcptMaxBounces());
            nee_1 = b_7 <= _S1804;
        }
        else
        {
            nee_1 = false;
        }
        bool _S1805;
        if(nee_1)
        {
            _S1805 = _S1803;
        }
        else
        {
            _S1805 = false;
        }
        bool nee_2;
        if(_S1805)
        {
            bool _S1806 = closuresNEE((&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1770, _S1800.x, _S1800.y);
            nee_2 = _S1806;
        }
        else
        {
            if(nee_1)
            {
                bool _S1807 = neeDecision(material_30, _S1770, _S1800.x, _S1800.y);
                nee_2 = _S1807;
            }
            else
            {
                nee_2 = nee_1;
            }
        }
        bool _S1808;
        if(passes_0)
        {
            _S1808 = true;
        }
        else
        {
            _S1808 = layer_1 != 0U;
        }
        bool nee_3;
        if(_S1808)
        {
            nee_3 = false;
        }
        else
        {
            nee_3 = nee_2;
        }
        float3  _S1809 = emitted_0(material_30.emissive, (&ray_3)->unit_direction, front_n_0);
        float3  emission_0;
        if(collides_0)
        {
            uint _S1810 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            float3  _S1811 = (fcptCalculatePointLightContrib(((&hit_4)->instance_index), ((&ray_3)->unit_direction), (b_7), (_S1810), ((&hit_4)->distance)));
            emission_0 = _S1811;
        }
        else
        {
            emission_0 = _S1809;
        }
        bool _S1812 = !replay_2;
        bool _S1813;
        if(_S1812)
        {
            _S1813 = true;
        }
        else
        {
            _S1813 = b_7 >= _S1600;
        }
        bool _S1814;
        if(_S1813)
        {
            float _S1815 = rgb_to_greyscale(emission_0);
            _S1814 = _S1815 > 0.0f;
        }
        else
        {
            _S1814 = false;
        }
        float3  emission_1;
        if(_S1814)
        {
            NEEVertex _S1816 = nee_vertex_1;
            FKHit _S1817 = hit_4;
            float _S1818 = emissionWeight_0(&_S1816, &_S1817, (&ray_3)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1818);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1819;
        if(replay_2)
        {
            _S1819 = _S1590 == 1U;
        }
        else
        {
            _S1819 = false;
        }
        bool _S1820;
        if(_S1819)
        {
            _S1820 = b_7 > _S1589;
        }
        else
        {
            _S1820 = false;
        }
        bool _S1821;
        if(_S1820)
        {
            _S1821 = b_7 == _S1588;
        }
        else
        {
            _S1821 = false;
        }
        bool _S1822;
        if(_S1821)
        {
            bool _S1823 = _S1591 == 1U;
            if(_S1823)
            {
                _S1822 = true;
            }
            else
            {
                _S1822 = _S1591 == 2U;
            }
        }
        else
        {
            _S1822 = false;
        }
        if(_S1822)
        {
            bool _S1824 = collides_0 != (_S1591 == 2U);
            if(_S1824)
            {
                return _S1586;
            }
            float3  _S1825 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
            return Shift_x24init_0(_S1825 / make_float3 (r_9->jac), density_11 / r_9->jac);
        }
        uint _S1826 = extractBits_0((&chain_1)->path, 10U, 2U);
        bool _S1827 = _S1826 == 1U;
        Reservoir here_0 = chain_1;
        uint _S1828 = insertBits_0(_S1614, b_7, 5U, 5U);
        uint _S1829 = insertBits_0(_S1828, 1U, 10U, 2U);
        uint _S1830 = insertBits_0(_S1829, (&prev_1)->lobe, 15U, 3U);
        bool _S1831 = (&prev_1)->inside;
        uint _S1832 = _slang_select(_S1831, 1U,0U);
        uint _S1833 = insertBits_0(_S1830, _S1832, 22U, 1U);
        (&here_0)->path = _S1833;
        uint _S1834 = (&here_0)->path;
        bool _S1835 = wavelength_15 > 0.0f;
        uint _S1836 = _slang_select(_S1835, 1U,0U);
        uint _S1837 = insertBits_0(_S1834, _S1836, 23U, 1U);
        (&here_0)->path = _S1837;
        float _S1838 = (&prev_1)->pdf * geometry_density_0;
        (&here_0)->jac = _S1838;
        fcptWithReservoirHit((&here_0), (&hit_4));
        bool _S1839;
        if(replay_2)
        {
            _S1839 = _S1590 == 1U;
        }
        else
        {
            _S1839 = false;
        }
        bool _S1840;
        if(_S1839)
        {
            _S1840 = b_7 == _S1589;
        }
        else
        {
            _S1840 = false;
        }
        bool _S1841 = b_7 == _S1600;
        bool _S1842;
        if(_S1841)
        {
            bool _S1843 = !scatter_2;
            if(_S1843)
            {
                _S1842 = true;
            }
            else
            {
                bool _S1844 = _S1590 != 1U;
                if(_S1844)
                {
                    _S1842 = _S1590 != 3U;
                }
                else
                {
                    _S1842 = false;
                }
            }
        }
        else
        {
            _S1842 = false;
        }
        bool _S1845;
        if(_S1842)
        {
            _S1845 = _S1590 == 2U;
        }
        else
        {
            _S1845 = false;
        }
        bool _S1846;
        if(_S1845)
        {
            _S1846 = !_S1769;
        }
        else
        {
            _S1846 = false;
        }
        bool _S1847;
        if(_S1846)
        {
            _S1847 = _S1591 != 4U;
        }
        else
        {
            _S1847 = false;
        }
        bool _S1848 = _S1589 == _S1588;
        bool _S1849;
        if(_S1848)
        {
            _S1849 = _S1591 == 0U;
        }
        else
        {
            _S1849 = false;
        }
        bool _S1850;
        if(_S1849)
        {
            _S1850 = ((&hit_4)->instance_index) == (_S1601.instance_index);
        }
        else
        {
            _S1850 = false;
        }
        bool _S1851;
        if(_S1850)
        {
            _S1851 = ((&hit_4)->triangle_index) == (_S1601.triangle_index);
        }
        else
        {
            _S1851 = false;
        }
        bool _S1852;
        if(_S1851)
        {
            _S1852 = _S1769;
        }
        else
        {
            _S1852 = false;
        }
        bool _S1853 = _slang_select(_S1840, _S1852,_S1847);
        bool _S1854;
        if(nee_3)
        {
            _S1854 = _slang_select(replay_2, _S1853,scatter_2);
        }
        else
        {
            _S1854 = false;
        }
        TreeSample _S1855 = TreeSample_x24init_0(_S1585, _S1585, 0.0f, 0U);
        uint2  _S1856 = make_uint2 (0U);
        float2  _S1857 = make_float2 (0.0f);
        FKHit _S1858 = Hit_x24init_0(_S1857, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1859 = _S1858;
        ShadowContext _S1860 = ShadowContext_x24init_0(_S1585, _S1585, _S1856, _S1585, 0U, 0U, false, 0.0f, 0.0f, &_S1859, false);
        bool _S1861;
        if(nee_3)
        {
            _S1861 = _S1813;
        }
        else
        {
            _S1861 = false;
        }
        ShadowContext context_5;
        if(_S1861)
        {
            uint _S1862 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            FKMedium _S1863 = (fcptOutsideMedium((hit_4)));
            FKSurface _S1864 = surface_11;
            FKHit _S1865 = hit_4;
            FKMedium _S1866 = _S1863;
            ShadowContext _S1867 = shadowContext_0(&_S1864, turned_1, extinction_in_0, filling_2, (&ray_3)->unit_direction, b_7, _S1862, (&hit_4)->distance, width_3, &_S1865, _S1793, &_S1866);
            context_5 = _S1867;
        }
        else
        {
            context_5 = _S1860;
        }
        float3  lit_0;
        TreeSample light_4;
        if(_S1854)
        {
            float3  light_n_0 = (&surface_11)->smooth_n;
            float3  _S1868 = _slang_select(_S1793, _S1585,light_n_0);
            uint _S1869 = noiseAddress(_S1612, b_7);
            ShadowContext _S1870 = context_5;
            TreeSample _S1871 = sampleLightTree_0((&ray_3)->origin, _S1868, (&surface_11)->geometry_n, (&surface_11)->geometry_offset, _S1797, _S1869, &_S1870);
            bool _S1872 = any_1((_S1871.radiance) != _S1585);
            if(_S1872)
            {
                uint _S1873 = (fcptMaxBounces());
                bool _S1874 = b_7 < _S1873;
                if(_S1793)
                {
                    FKSurface _S1875 = surface_11;
                    TreeSample _S1876 = _S1871;
                    float3  _S1877 = hairLight_0(&_S1875, (&ray_3)->unit_direction, &_S1876, _S1874);
                    lit_0 = _S1877;
                }
                else
                {
                    if(_S1803)
                    {
                        TreeSample _S1878 = _S1871;
                        FKSurface _S1879 = surface_11;
                        float3  _S1880 = closuresLight_0((&ray_3)->unit_direction, &_S1878, &_S1879, wavelength_15, _S1800, _S1874);
                        lit_0 = _S1880;
                    }
                    else
                    {
                        float _S1881 = _S1800.x;
                        float _S1882 = _S1800.y;
                        TreeSample _S1883 = _S1871;
                        BSDFMaterial _S1884 = material_30;
                        Facets _S1885 = facets_7;
                        float3  _S1886 = lightBSDF_0((&ray_3)->unit_direction, &_S1883, (&surface_11)->smooth_n, (&surface_11)->geometry_n, &_S1884, _S1881, _S1882, _S1874, &_S1885);
                        lit_0 = _S1886;
                    }
                }
            }
            else
            {
                lit_0 = _S1585;
            }
            light_4 = _S1871;
        }
        else
        {
            light_4 = _S1855;
            lit_0 = _S1585;
        }
        bool _S1887;
        bool viewed_1;
        bool _S1888;
        bool refracted_9;
        bool _S1889;
        float3  throughput_7;
        float density_13;
        if(_S1840)
        {
            bool _S1890 = !_S1769;
            if(_S1890)
            {
                return _S1586;
            }
            uint _S1891 = extractBits_0(_S1587, 23U, 1U);
            bool _S1892 = _S1835 != (_S1891 == 1U);
            if(_S1892)
            {
                return _S1586;
            }
            float3  throughput_8 = throughput_6 * make_float3 (geometry_density_0);
            float density_14 = density_11 * geometry_density_0;
            if(_S1848)
            {
                _S1887 = _S1591 == 1U;
            }
            else
            {
                _S1887 = false;
            }
            if(_S1887)
            {
                float3  _S1893 = pathColor(throughput_8 * emission_1, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S1893 / make_float3 (r_9->jac), density_14 / r_9->jac);
            }
            if(_S1848)
            {
                viewed_1 = _S1591 == 0U;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                bool _S1894 = !nee_3;
                if(_S1894)
                {
                    passes_0 = true;
                }
                else
                {
                    float _S1895 = rgb_to_greyscale(light_4.radiance);
                    passes_0 = !(_S1895 > 0.0f);
                }
                if(passes_0)
                {
                    return _S1586;
                }
                float3  _S1896 = pathColor(throughput_8 * lit_0, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S1896 / make_float3 (r_9->jac), density_14 / r_9->jac);
            }
            if(_S1848)
            {
                _S1888 = _S1591 == 4U;
            }
            else
            {
                _S1888 = false;
            }
            if(_S1888)
            {
                bool _S1897 = !nee_3;
                if(_S1897)
                {
                    return _S1586;
                }
                if(_S1793)
                {
                    Facets _S1898 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_30, (&surface_11)->random_state);
                    facets_7 = _S1898;
                }
                if(_S1803)
                {
                    float _S1899 = _S1800.x;
                    float _S1900 = _S1800.y;
                    float _S1901 = environmentPdf_0(r_9->dir);
                    uint _S1902 = (fcptMaxBounces());
                    float3  _S1903 = closuresSky_0((&ray_3)->unit_direction, r_9->dir, (&surface_11)->smooth_n, (&surface_11)->geometry_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1899, _S1900, is_inside_6, (&surface_11)->random_state, _S1901, b_7 < _S1902, b_7 + 1U);
                    float3  _S1904 = pathColor(throughput_8 * (_S1903 * r_9->radiance), spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1904 / make_float3 (r_9->jac), density_14 / r_9->jac);
                }
                bool _S1905 = (fcptWorldReadsPath());
                if(_S1905)
                {
                    float3  _S1906 = r_9->dir;
                    float _S1907 = environmentPdf_0(r_9->dir);
                    uint _S1908 = (fcptMaxBounces());
                    bool _S1909 = b_7 < _S1908;
                    FKSurface _S1910 = surface_11;
                    BSDFMaterial _S1911 = material_30;
                    Facets _S1912 = facets_7;
                    FixedArray<float3 , 6>  terms_6;
                    FixedArray<float, 6>  pdfs_8;
                    float3  _S1913 = skyLobes_0((&ray_3)->unit_direction, _S1906, &_S1910, &_S1911, _S1800, is_inside_6, &_S1912, _S1907, _S1909, &terms_6, &pdfs_8);
                    uint _S1914 = b_7 + 1U;
                    FixedArray<float3 , 6>  _S1915 = terms_6;
                    FixedArray<float, 6>  _S1916 = pdfs_8;
                    float3  _S1917 = skyColor_0(_S1906, &_S1915, &_S1916, _S1914);
                    float3  _S1918 = pathColor(throughput_8 * (_S1917 * r_9->radiance), spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1918 / make_float3 (r_9->jac), density_14 / r_9->jac);
                }
                float _S1919 = environmentPdf_0(r_9->dir);
                uint _S1920 = (fcptMaxBounces());
                bool _S1921 = b_7 < _S1920;
                FKSurface _S1922 = surface_11;
                BSDFMaterial _S1923 = material_30;
                Facets _S1924 = facets_7;
                FixedArray<float3 , 6>  terms_7;
                FixedArray<float, 6>  pdfs_9;
                float3  _S1925 = skyLobes_0((&ray_3)->unit_direction, r_9->dir, &_S1922, &_S1923, _S1800, is_inside_6, &_S1924, _S1919, _S1921, &terms_7, &pdfs_9);
                float3  _S1926 = pathColor(throughput_8 * _S1925 * r_9->radiance, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S1926 / make_float3 (r_9->jac), density_14 / r_9->jac);
            }
            uint _S1927 = extractBits_0(_S1587, 21U, 1U);
            bool _S1928 = nee_3 != (_S1927 == 1U);
            if(_S1928)
            {
                return _S1586;
            }
            throughput_7 = throughput_8;
            density_13 = density_14;
        }
        else
        {
            if(replay_2)
            {
                _S1887 = _S1841;
            }
            else
            {
                _S1887 = false;
            }
            if(_S1887)
            {
                bool _S1929 = !scatter_2;
                if(_S1929)
                {
                    viewed_1 = true;
                }
                else
                {
                    bool _S1930 = _S1590 != 1U;
                    if(_S1930)
                    {
                        viewed_1 = _S1590 != 3U;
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
                bool _S1931 = _S1590 == 2U;
                if(_S1931)
                {
                    passes_0 = nee_3;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1769;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = _S1591 == 4U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    if(_S1793)
                    {
                        return _S1586;
                    }
                    uint _S1932 = noiseAddress(_S1612, b_7);
                    uint _S1933 = (fcptMaxBounces());
                    bool _S1934 = b_7 < _S1933;
                    FKRay _S1935 = ray_3;
                    FKSurface _S1936 = surface_11;
                    Facets _S1937 = facets_7;
                    ShadowContext _S1938 = context_5;
                    SkySample _S1939 = sampleSky_0(&_S1935, &_S1936, wavelength_15, _S1800, is_inside_6, _S1932, &_S1937, _S1934, &_S1938);
                    float3  _S1940 = pathColor(throughput_6 * _S1939.color, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1940, 1.0f);
                }
                if(_S1931)
                {
                    passes_0 = nee_3;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = !_S1769;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float _S1941 = rgb_to_greyscale(light_4.radiance);
                    bool _S1942 = !(_S1941 > 0.0f);
                    if(_S1942)
                    {
                        return _S1586;
                    }
                    float3  _S1943 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1943, 1.0f);
                }
                if(_S1599)
                {
                    passes_0 = _S1591 == 2U;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    passes_0 = collides_0;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float3  _S1944 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1944, 1.0f);
                }
                if(_S1599)
                {
                    passes_0 = _S1591 == 1U;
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
                    passes_0 = !_S1769;
                }
                else
                {
                    passes_0 = false;
                }
                if(passes_0)
                {
                    float3  _S1945 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S1945, 1.0f);
                }
                return _S1586;
            }
            else
            {
                if(_S1812)
                {
                    _S1888 = scatter_2;
                }
                else
                {
                    _S1888 = false;
                }
                if(_S1888)
                {
                    bool _S1946 = b_7 > 0U;
                    if(_S1946)
                    {
                        Reservoir candidate_5 = chain_1;
                        if(_S1827)
                        {
                            float3  _S1947 = safeDivide(throughput_6 * emission_1, chain_throughput_1);
                            (&candidate_5)->radiance = _S1947;
                        }
                        else
                        {
                            if(_S1769)
                            {
                                candidate_5 = here_0;
                            }
                        }
                        float3  _S1948 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                        Reservoir _S1949 = withEnd(candidate_5, 1U, b_7, _S1948);
                        offer(sel_8, _S1949, _S1948 * make_float3 (scale_4) / make_float3 (density_11));
                    }
                    else
                    {
                        float3  _S1950 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                        float3  _S1951 = sel_8->glow + _S1950;
                        sel_8->glow = _S1951;
                    }
                    if(nee_3)
                    {
                        float3  _S1952 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_15);
                        Reservoir candidate_6 = chain_1;
                        if(_S1827)
                        {
                            float3  _S1953 = safeDivide(_S1952, chain_throughput_1);
                            (&candidate_6)->radiance = _S1953;
                        }
                        else
                        {
                            if(_S1769)
                            {
                                candidate_6 = here_0;
                                uint _S1954 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S1954;
                                (&candidate_6)->dir = light_4.dir;
                                (&candidate_6)->radiance = light_4.radiance;
                            }
                            else
                            {
                                uint _S1955 = insertBits_0(_S1614, b_7 + 1U, 5U, 5U);
                                uint _S1956 = insertBits_0(_S1955, 2U, 10U, 2U);
                                (&candidate_6)->path = _S1956;
                            }
                        }
                        Reservoir _S1957 = withEnd(candidate_6, 0U, b_7, _S1952);
                        offer(sel_8, _S1957, _S1952 * make_float3 (scale_4) / make_float3 (density_11));
                    }
                    if(nee_3)
                    {
                        refracted_9 = !_S1793;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        bool _S1958 = environmentMapped_0();
                        _S1889 = _S1958;
                    }
                    else
                    {
                        _S1889 = false;
                    }
                    if(_S1889)
                    {
                        uint _S1959 = noiseAddress(_S1612, b_7);
                        uint _S1960 = (fcptMaxBounces());
                        bool _S1961 = b_7 < _S1960;
                        FKRay _S1962 = ray_3;
                        FKSurface _S1963 = surface_11;
                        Facets _S1964 = facets_7;
                        ShadowContext _S1965 = context_5;
                        SkySample _S1966 = sampleSky_0(&_S1962, &_S1963, wavelength_15, _S1800, is_inside_6, _S1959, &_S1964, _S1961, &_S1965);
                        float3  _S1967 = pathColor(throughput_6 * _S1966.color, spectral_weight_1, wavelength_15);
                        Reservoir candidate_7 = chain_1;
                        if(_S1827)
                        {
                            float3  _S1968 = safeDivide(_S1967, chain_throughput_1);
                            (&candidate_7)->radiance = _S1968;
                        }
                        else
                        {
                            if(_S1769)
                            {
                                candidate_7 = here_0;
                                uint _S1969 = insertBits_0((&candidate_7)->path, 1U, 21U, 1U);
                                (&candidate_7)->path = _S1969;
                                (&candidate_7)->dir = _S1966.dir;
                                (&candidate_7)->radiance = _S1966.radiance;
                            }
                            else
                            {
                                uint _S1970 = insertBits_0(_S1614, b_7 + 1U, 5U, 5U);
                                uint _S1971 = insertBits_0(_S1970, 2U, 10U, 2U);
                                (&candidate_7)->path = _S1971;
                            }
                        }
                        Reservoir _S1972 = withEnd(candidate_7, 4U, b_7, _S1967);
                        offer(sel_8, _S1972, _S1967 * make_float3 (scale_4) / make_float3 (density_11));
                    }
                }
            }
            throughput_7 = throughput_6;
            density_13 = density_11;
        }
        if(scatter_2)
        {
            uint _S1973 = (fcptMaxBounces());
            _S1887 = b_7 <= _S1973;
        }
        else
        {
            _S1887 = false;
        }
        bool _S1974;
        bool wrong_side_0;
        bool _S1975;
        bool _S1976;
        bool _S1977;
        bool _S1978;
        bool straight_0;
        bool _S1979;
        bool _S1980;
        bool _S1981;
        bool _S1982;
        bool _S1983;
        bool collides_1;
        bool _S1984;
        bool _S1985;
        bool _S1986;
        bool _S1987;
        bool _S1988;
        bool _S1989;
        bool _S1990;
        bool _S1991;
        bool _S1992;
        bool _S1993;
        uint b_10;
        float3  throughput_9;
        float3  f_15;
        float3  throughput_10;
        float3  throughput_11;
        float sky_pdf_3;
        float spread_4;
        float density_15;
        float density_16;
        if(_S1887)
        {
            if(replay_2)
            {
                viewed_1 = _S1841;
            }
            else
            {
                viewed_1 = false;
            }
            uint _S1994 = extractBits_0(_S1587, 15U, 3U);
            uint _S1995 = extractBits_0(_S1587, 18U, 3U);
            uint _S1996 = _slang_select(_S1840, _S1995,_S1994);
            float3  _S1997 = r_9->dir;
            bool refracted_10 = _S1996 == 1U;
            SampleBSDF _S1998 = SampleBSDF_x24init_0(_S1585, _S1585, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_5 = _S1998;
            if(_S1803)
            {
                _S1888 = !_S1793;
            }
            else
            {
                _S1888 = false;
            }
            Facets facets_8;
            BSDFMaterial material_31;
            if(_S1888)
            {
                ClosurePick_0 _S1999 = closuresPick_0((&ray_3)->unit_direction, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, (&surface_11)->random_state);
                bool _S2000 = (_S1999.total_4) > 0.0f;
                if(_S2000)
                {
                    material_31 = _S1999.material_24;
                    facets_8 = _S1999.facets_4;
                }
                else
                {
                    material_31 = material_30;
                    facets_8 = facets_7;
                }
                sky_pdf_3 = _S1999.total_4;
            }
            else
            {
                material_31 = material_30;
                sky_pdf_3 = 1.0f;
                facets_8 = facets_7;
            }
            if(viewed_1)
            {
                uint _S2001 = extractBits_0(_S1587, 22U, 1U);
                bool _S2002 = is_inside_6 != (_S2001 == 1U);
                if(_S2002)
                {
                    return _S1586;
                }
                bool _S2003 = _S1590 == 1U;
                if(_S2003)
                {
                    float3  _S2004 = (fcptHitPosition((_S1601)));
                    throughput_9 = _S2004;
                }
                else
                {
                    throughput_9 = reconnection_0;
                }
                if(refracted_10)
                {
                    refracted_9 = true;
                }
                else
                {
                    BSDFMaterial _S2005 = material_31;
                    bool _S2006 = isTranslucent_0(&_S2005);
                    if(_S2006)
                    {
                        refracted_9 = _S1996 == 0U;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        float3  _S2007 = (&surface_11)->smooth_n;
                        float3  _S2008 = throughput_9 - (&ray_3)->origin;
                        float3  _S2009 = _slang_select(_S2003, _S2008,_S1997);
                        _S1889 = (dot_0(_S2007, _S2009) * _S1770) < 0.0f;
                    }
                    else
                    {
                        _S1889 = false;
                    }
                    refracted_9 = _S1889;
                }
                if(_S2003)
                {
                    float3  _S2010 = (&ray_3)->origin;
                    float _S2011 = (&surface_11)->geometry_offset;
                    float3  _S2012 = (&surface_11)->smooth_n;
                    float3  _S2013 = - (&surface_11)->smooth_n;
                    bool _S2014 = is_inside_6 != refracted_9;
                    float3  _S2015 = _slang_select(_S2014, _S2013,_S2012);
                    float3  _S2016 = throughput_9 - (_S2010 + make_float3 (_S2011) * _S2015);
                    float3  _S2017 = ((((_S2016)) * make_float3(rnorm3df(((_S2016)).x, ((_S2016)).y, ((_S2016)).z))));
                    f_15 = _S2017;
                }
                else
                {
                    f_15 = _S1997;
                }
                bool _S2018 = !_S1793;
                if(_S2018)
                {
                    bool _S2019 = wrongSide_0(is_inside_6, refracted_9, f_15, (&surface_11)->geometry_n);
                    _S1889 = _S2019;
                }
                else
                {
                    _S1889 = false;
                }
                if(_S1889)
                {
                    return _S1586;
                }
                float3  _S2020 = throughput_9;
                throughput_9 = f_15;
                b_10 = _S1996;
                wrong_side_0 = false;
                f_15 = _S2020;
            }
            else
            {
                bool _S2021 = !_S1840;
                if(_S2021)
                {
                    if(_S1803)
                    {
                        refracted_9 = !_S1793;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        _S1889 = !(sky_pdf_3 > 0.0f);
                    }
                    else
                    {
                        _S1889 = false;
                    }
                    if(_S1889)
                    {
                        if(replay_2)
                        {
                            return _S1586;
                        }
                        break;
                    }
                    SampleBSDF bsdf_sampled_0;
                    if(_S1793)
                    {
                        SampleBSDF _S2022 = (fcptSampleHair(((&surface_11)->hair), (material_31.albedo), (material_31.specular_tint), ((&ray_3)->unit_direction), ((&surface_11)->random_state)));
                        bsdf_sampled_0 = _S2022;
                    }
                    else
                    {
                        SampleBSDF _S2023 = sampleBSDF((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_31, _S1800.x, _S1800.y, facets_8, (&surface_11)->random_state, _S1857);
                        bsdf_sampled_0 = _S2023;
                    }
                    if(_S1793)
                    {
                        _S1974 = !(((&bsdf_sampled_0)->pdf) > 0.0f);
                    }
                    else
                    {
                        _S1974 = false;
                    }
                    if(_S1974)
                    {
                        if(replay_2)
                        {
                            return _S1586;
                        }
                        break;
                    }
                    bool _S2024 = !_S1793;
                    if(_S2024)
                    {
                        bool _S2025 = wrongSide_0(is_inside_6, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n);
                        wrong_side_0 = _S2025;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        _S1975 = (material_31.transmission) > 0.0f;
                    }
                    else
                    {
                        _S1975 = false;
                    }
                    if(_S1975)
                    {
                        _S1976 = (material_31.roughness) > 0.0f;
                    }
                    else
                    {
                        _S1976 = false;
                    }
                    if(_S1976)
                    {
                        float _S2026 = _S1800.x;
                        float _S2027 = _S1800.y;
                        Facets _S2028 = drawFacets((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_31, (&bsdf_sampled_0)->random_state);
                        SampleBSDF _S2029 = sampleBSDF((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_31, _S2026, _S2027, _S2028, (&bsdf_sampled_0)->random_state, _S1857);
                        (&bsdf_sampled_0)->unit_direction = _S2029.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S2029.refracted;
                        (&bsdf_sampled_0)->throughput = _S2029.throughput;
                        (&bsdf_sampled_0)->lobe = _S2029.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S2030 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n)) * (&surface_11)->geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S2030;
                        }
                    }
                    if(_S1803)
                    {
                        _S1977 = _S2024;
                    }
                    else
                    {
                        _S1977 = false;
                    }
                    if(_S1977)
                    {
                        float3  _S2031 = (&bsdf_sampled_0)->throughput * make_float3 (sky_pdf_3);
                        (&bsdf_sampled_0)->throughput = _S2031;
                    }
                    uint _S2032 = (&bsdf_sampled_0)->lobe;
                    float3  _S2033 = (&bsdf_sampled_0)->unit_direction;
                    bool _S2034 = (&bsdf_sampled_0)->refracted;
                    lobe_5 = bsdf_sampled_0;
                    float _S2035 = (&bsdf_sampled_0)->pdf;
                    float _S2036 = _slang_select(wrong_side_0, 0.0f,_S2035);
                    (&lobe_5)->pdf = _S2036;
                    throughput_9 = _S2033;
                    b_10 = _S2032;
                    refracted_9 = _S2034;
                }
                else
                {
                    throughput_9 = _S1997;
                    b_10 = _S1996;
                    wrong_side_0 = false;
                    refracted_9 = refracted_10;
                }
                f_15 = reconnection_0;
            }
            if(viewed_1)
            {
                _S1889 = true;
            }
            else
            {
                _S1889 = _S1840;
            }
            float3  chain_throughput_2;
            if(_S1889)
            {
                if(_S1793)
                {
                    SampleBSDF _S2037 = (fcptConnectHair(((&surface_11)->hair), (material_31.albedo), (material_31.specular_tint), ((&ray_3)->unit_direction), (throughput_9)));
                    lobe_5 = _S2037;
                }
                else
                {
                    bool _S2038 = !_S1803;
                    if(_S2038)
                    {
                        _S1974 = true;
                    }
                    else
                    {
                        _S1974 = sky_pdf_3 > 0.0f;
                    }
                    if(_S1974)
                    {
                        float3  _S2039 = (&ray_3)->unit_direction;
                        float3  _S2040 = negate_0(_S2039);
                        float _S2041 = sign_0(_S1770);
                        float3  _S2042 = (&surface_11)->smooth_n * make_float3 (_S2041);
                        float _S2043 = dot_0(_S2042, throughput_9);
                        float _S2044 = material_31.roughness;
                        float _S2045 = _S2044 * _S2044;
                        AnisotropicFrame _S2046 = anisotropicFrame(material_31, _S2042);
                        SheenProfile _S2047 = sheenProfile(_S2040, _S2042, material_31);
                        CoatFrame _S2048 = coatFrame(material_31, _S2042);
                        float3  _S2049 = coatSeries(_S2048, material_31);
                        float3  _S2050 = reflectedHalf(_S2039, throughput_9);
                        bool _S2051 = b_10 == 1U;
                        if(_S2051)
                        {
                            float3  _S2052 = refractedHalf(_S2039, throughput_9, (&surface_11)->smooth_n, _S1800.x, _S1800.y);
                            throughput_10 = _S2052;
                        }
                        else
                        {
                            throughput_10 = _S2050;
                        }
                        Facets _S2053 = facets_8;
                        float3  _S2054 = facets_8.coat_h;
                        bool _S2055 = (dot_0(_S2054, _S2054)) > 0.0f;
                        float3  _S2056 = _slang_select(_S2055, _S2050,_S1585);
                        float _S2057 = _S1800.x;
                        float _S2058 = _S1800.y;
                        Weights _S2059 = lobeWeights(_S2039, _S2040, _S2042, facets_8.h, _S2053.coat_h, throughput_10, _S2056, _S2046, _S2047, _S2048, _S2049, material_31, _S2057, _S2058);
                        switch(b_10)
                        {
                        case 0U:
                            {
                                float _S2060 = diffusePDF(_S2043, (F32_abs((_S1770))), material_31, _S2059);
                                float3  _S2061 = diffuseBSDF(throughput_9, _S2042, material_31, _S2059);
                                spread_4 = _S2060;
                                throughput_11 = _S2061;
                                break;
                            }
                        case 1U:
                            {
                                float _S2062 = dot_0(throughput_9, throughput_10);
                                float _S2063 = vndfPDF(_S2040, throughput_10, _S2042, (F32_abs((_S1770))), _S2045, _S2046, _S2059.v_dot_h);
                                float _S2064 = refractPDF(_S2062, _S2063, _S2059, _S2057, _S2058);
                                float _S2065 = maskingG1(throughput_9, _S2042, -1.0f, _S2045, _S2046);
                                float3  _S2066 = refractBSDF(_S2065, material_31, _S2059);
                                spread_4 = _S2064;
                                throughput_11 = _S2066;
                                break;
                            }
                        case 4U:
                            {
                                float _S2067 = sheenVelvetPDF(_S2043, (F32_abs((_S1770))), _S2059);
                                float3  _S2068 = sheenVelvetBSDF(throughput_9, _S2040, _S2050, _S2042, material_31, _S2059);
                                spread_4 = _S2067;
                                throughput_11 = _S2068;
                                break;
                            }
                        case 5U:
                            {
                                float _S2069 = coatPDF(_S2040, _S2056, _S2048, _S2059);
                                float3  _S2070 = coatBSDF(_S2059);
                                spread_4 = _S2069;
                                throughput_11 = _S2070;
                                break;
                            }
                        case 6U:
                            {
                                ToonProfile _S2071 = toonProfile(_S2040, _S2042, material_31);
                                float _S2072 = toonPDF(throughput_9, _S2042, _S2071, _S2059);
                                float3  _S2073 = toonBSDF(throughput_9, _S2042, _S2071, _S2059);
                                spread_4 = _S2072;
                                throughput_11 = _S2073;
                                break;
                            }
                        default:
                            {
                                float _S2074 = vndfPDF(_S2040, throughput_10, _S2042, (F32_abs((_S1770))), _S2045, _S2046, _S2059.v_dot_h);
                                float _S2075 = reflectPDF(_S2074, _S2059);
                                float _S2076 = maskingG1(throughput_9, _S2042, 1.0f, _S2045, _S2046);
                                float3  _S2077 = reflectBSDF(_S2076, _S2059);
                                spread_4 = _S2075;
                                throughput_11 = _S2077;
                                break;
                            }
                        }
                        bool _S2078 = spread_4 > 0.0f;
                        if(_S2078)
                        {
                            if(_S1803)
                            {
                                float3  lobe_throughput_0 = throughput_11 * make_float3 (sky_pdf_3);
                                chain_throughput_2 = lobe_throughput_0;
                            }
                            else
                            {
                                chain_throughput_2 = throughput_11;
                            }
                            SampleBSDF _S2079 = SampleBSDF_x24init_0(throughput_9, chain_throughput_2, (&surface_11)->random_state, _S2051, b_10, spread_4);
                            lobe_5 = _S2079;
                        }
                    }
                }
            }
            bool _S2080 = b_10 == 0U;
            if(_S2080)
            {
                _S1974 = true;
            }
            else
            {
                _S1974 = b_10 == 4U;
            }
            if(_S1974)
            {
                _S1975 = true;
            }
            else
            {
                _S1975 = b_10 == 6U;
            }
            BSDFMaterial _S2081 = material_31;
            BSDFMaterial _S2082 = material_31;
            bool _S2083 = b_10 == 5U;
            float _S2084 = _slang_select(_S2083, _S2082.coat_roughness,_S2081.roughness);
            bool _S2085 = !_S1793;
            if(_S2085)
            {
                _S1976 = !_S1975;
            }
            else
            {
                _S1976 = false;
            }
            if(_S1976)
            {
                bool _S2086 = _S2084 == 0.0f;
                if(_S2086)
                {
                    _S1977 = true;
                }
                else
                {
                    bool _S2087 = b_10 == 1U;
                    if(_S2087)
                    {
                        _S1977 = (_S1800.x) == (_S1800.y);
                    }
                    else
                    {
                        _S1977 = false;
                    }
                }
            }
            else
            {
                _S1977 = false;
            }
            if(_S2085)
            {
                _S1978 = b_10 == 1U;
            }
            else
            {
                _S1978 = false;
            }
            if(_S1978)
            {
                straight_0 = (material_31.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_0)
            {
                _S1979 = _S2085;
            }
            else
            {
                _S1979 = false;
            }
            if(_S1979)
            {
                _S1980 = b_10 == 1U;
            }
            else
            {
                _S1980 = false;
            }
            if(_S1980)
            {
                _S1981 = (_S1800.x) == (_S1800.y);
            }
            else
            {
                _S1981 = false;
            }
            BSDFMaterial _S2088 = material_31;
            bool _S2089 = isTranslucent_0(&_S2088);
            if(_S2089)
            {
                _S1982 = _S2080;
            }
            else
            {
                _S1982 = false;
            }
            if(_S1982)
            {
                _S1983 = (dot_0(throughput_9, (&surface_11)->geometry_n)) < 0.0f;
            }
            else
            {
                _S1983 = false;
            }
            bool _S2090 = ((&lobe_5)->pdf) > 0.0f;
            if(_S2090)
            {
                if(_S1975)
                {
                    collides_1 = true;
                }
                else
                {
                    collides_1 = ((&lobe_5)->pdf * (&prev_1)->cos / ((&hit_4)->distance * (&hit_4)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                collides_1 = false;
            }
            bool _S2091 = ((&lobe_5)->pdf) > 0.0f;
            if(_S2091)
            {
                if(_S1975)
                {
                    _S1984 = true;
                }
                else
                {
                    _S1984 = _S2084 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S1984 = false;
            }
            bool _S2092 = _S1591 == 1U;
            if(_S2092)
            {
                _S1985 = true;
            }
            else
            {
                _S1985 = _S1591 == 2U;
            }
            bool _S2093 = environmentMapped_0();
            if(nee_3)
            {
                _S1986 = !_S1977;
            }
            else
            {
                _S1986 = false;
            }
            if(_S1986)
            {
                _S1987 = !wrong_side_0;
            }
            else
            {
                _S1987 = false;
            }
            if(_S1987)
            {
                _S1988 = ((&lobe_5)->pdf) > 0.0f;
            }
            else
            {
                _S1988 = false;
            }
            if(_S1988)
            {
                if(_S1840)
                {
                    _S1989 = collides_1;
                }
                else
                {
                    _S1989 = false;
                }
                if(_S1989)
                {
                    if(_S1985)
                    {
                        _S1990 = true;
                    }
                    else
                    {
                        if(_S1848)
                        {
                            _S1990 = _S1596;
                        }
                        else
                        {
                            _S1990 = false;
                        }
                        if(_S1990)
                        {
                            _S1991 = _S2093;
                        }
                        else
                        {
                            _S1991 = false;
                        }
                        _S1990 = _S1991;
                    }
                }
                else
                {
                    _S1990 = false;
                }
                if(_S1990)
                {
                    _S1991 = true;
                }
                else
                {
                    bool _S2094 = !_S1840;
                    if(_S2094)
                    {
                        uint _S2095 = (fcptMaxBounces());
                        _S1991 = b_7 < _S2095;
                    }
                    else
                    {
                        _S1991 = false;
                    }
                    if(_S1991)
                    {
                        bool _S2096 = !viewed_1;
                        if(_S2096)
                        {
                            _S1992 = true;
                        }
                        else
                        {
                            if(_S1984)
                            {
                                if(_S1985)
                                {
                                    _S1992 = true;
                                }
                                else
                                {
                                    bool _S2097 = _S1590 == 3U;
                                    if(_S2097)
                                    {
                                        _S1992 = _S2093;
                                    }
                                    else
                                    {
                                        _S1992 = false;
                                    }
                                }
                            }
                            else
                            {
                                _S1992 = false;
                            }
                        }
                    }
                    else
                    {
                        _S1992 = false;
                    }
                    _S1991 = _S1992;
                }
                _S1989 = _S1991;
            }
            else
            {
                _S1989 = false;
            }
            float _S2098 = (&lobe_5)->pdf;
            if(_S1803)
            {
                _S1990 = _S2085;
            }
            else
            {
                _S1990 = false;
            }
            if(_S1990)
            {
                _S1991 = _S1989;
            }
            else
            {
                _S1991 = false;
            }
            if(_S1991)
            {
                if(refracted_9)
                {
                    _S1992 = true;
                }
                else
                {
                    BSDFMaterial _S2099 = material_31;
                    bool _S2100 = isTranslucent_0(&_S2099);
                    if(_S2100)
                    {
                        _S1992 = _S2080;
                    }
                    else
                    {
                        _S1992 = false;
                    }
                    if(_S1992)
                    {
                        _S1993 = (dot_0((&surface_11)->smooth_n, throughput_9) * _S1770) < 0.0f;
                    }
                    else
                    {
                        _S1993 = false;
                    }
                    _S1992 = _S1993;
                }
                float _S2101 = closuresDensity_0((&ray_3)->unit_direction, throughput_9, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1800.x, _S1800.y, _S1992, (&surface_11)->random_state);
                spread_4 = _S2101;
            }
            else
            {
                spread_4 = _S2098;
            }
            if(nee_3)
            {
                _S1992 = !_S1977;
            }
            else
            {
                _S1992 = false;
            }
            if(_S1992)
            {
                _S1993 = !wrong_side_0;
            }
            else
            {
                _S1993 = false;
            }
            bool _S2102;
            bool _S2103;
            if(_S1993)
            {
                float3  _S2104 = (&surface_11)->smooth_n;
                float3  _S2105 = - (&surface_11)->smooth_n;
                float3  _S2106 = _slang_select(_S1983, _S2105,_S2104);
                float3  _S2107 = (&ray_3)->origin;
                float3  _S2108 = (&surface_11)->smooth_n;
                float3  _S2109 = _slang_select(_S1797, _S1585,_S2108);
                NEEVertex _S2110 = NEEVertex_x24init_0(false, spread_4, _S2107, _S2109, (&ray_3)->origin + make_float3 ((&surface_11)->geometry_offset) * _S2106);
                nee_vertex_1 = _S2110;
            }
            else
            {
                if(_S1793)
                {
                    _S2102 = true;
                }
                else
                {
                    _S2102 = b_10 != 1U;
                }
                if(_S2102)
                {
                    _S2103 = true;
                }
                else
                {
                    _S2103 = (_S1800.x) != (_S1800.y);
                }
                if(_S2103)
                {
                    (&nee_vertex_1)->none = true;
                }
            }
            if(_S1840)
            {
                bool _S2111 = !collides_1;
                if(_S2111)
                {
                    return _S1586;
                }
                bool _S2112 = _S1591 != 1U;
                if(_S2112)
                {
                    _S2102 = _S1591 != 2U;
                }
                else
                {
                    _S2102 = false;
                }
                if(_S2102)
                {
                    if(_S1848)
                    {
                        passes_0 = _S1596;
                    }
                    else
                    {
                        passes_0 = false;
                    }
                    if(passes_0)
                    {
                        float _S2113 = _slang_select(nee_3, spread_4,0.0f);
                        float _S2114 = escapeWeight_0(_S2113, _S1997);
                        density_15 = _S2114;
                    }
                    else
                    {
                        density_15 = 1.0f;
                    }
                    return Shift_x24init_0(throughput_7 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf)) * r_9->radiance * make_float3 (density_15) / make_float3 (r_9->jac), density_13 * (&lobe_5)->pdf / r_9->jac);
                }
                float3  _S2115 = throughput_7 * make_float3 ((&lobe_5)->pdf);
                float _S2116 = density_13 * (&lobe_5)->pdf;
                throughput_10 = _S2115;
                density_15 = _S2116;
            }
            else
            {
                throughput_10 = throughput_7;
                density_15 = density_13;
            }
            uint _S2117 = (fcptLayers((hit_4)));
            bool _S2118 = _S2117 > 1U;
            if(_S2118)
            {
                _S2102 = (b_10 == 1U) != passes_0;
            }
            else
            {
                _S2102 = false;
            }
            if(viewed_1)
            {
                _S2103 = _S2102;
            }
            else
            {
                _S2103 = false;
            }
            if(_S2103)
            {
                return _S1586;
            }
            bool _S2119;
            if(replay_2)
            {
                _S2119 = b_7 <= _S1600;
            }
            else
            {
                _S2119 = false;
            }
            bool _S2120;
            if(_S2119)
            {
                _S2120 = _S1769;
            }
            else
            {
                _S2120 = false;
            }
            bool _S2121;
            if(_S2120)
            {
                _S2121 = collides_1;
            }
            else
            {
                _S2121 = false;
            }
            bool _S2122;
            if(_S2121)
            {
                _S2122 = true;
            }
            else
            {
                if(viewed_1)
                {
                    _S2122 = !_S1984;
                }
                else
                {
                    _S2122 = false;
                }
            }
            if(_S2122)
            {
                return _S1586;
            }
            if(viewed_1)
            {
                float3  _S2123 = throughput_10 * ((&lobe_5)->throughput * make_float3 ((&lobe_5)->pdf));
                float _S2124 = (&lobe_5)->pdf;
                throughput_11 = _S2123;
                density_16 = _S2124;
            }
            else
            {
                float3  _S2125 = throughput_10 * max_0((&lobe_5)->throughput, _S1585);
                throughput_11 = _S2125;
                density_16 = density_15;
            }
            bool _S2126;
            if(_S1812)
            {
                _S2126 = !_S1827;
            }
            else
            {
                _S2126 = false;
            }
            bool _S2127;
            if(_S2126)
            {
                _S2127 = _S1769;
            }
            else
            {
                _S2127 = false;
            }
            bool _S2128;
            if(_S2127)
            {
                _S2128 = collides_1;
            }
            else
            {
                _S2128 = false;
            }
            if(_S2128)
            {
                chain_1 = here_0;
                uint _S2129 = insertBits_0((&chain_1)->path, b_10, 18U, 3U);
                uint _S2130 = _slang_select(nee_3, 1U,0U);
                uint _S2131 = insertBits_0(_S2129, _S2130, 21U, 1U);
                (&chain_1)->path = _S2131;
                float _S2132 = (&chain_1)->jac * (&lobe_5)->pdf;
                (&chain_1)->jac = _S2132;
                (&chain_1)->dir = throughput_9;
                chain_throughput_2 = throughput_11;
            }
            else
            {
                chain_throughput_2 = chain_throughput_1;
            }
            Vertex _S2133 = Vertex_x24init_0(_S1984, b_10, (&lobe_5)->pdf, (F32_abs((dot_0((&surface_11)->geometry_n, throughput_9)))), is_inside_6);
            prev_1 = _S2133;
            bool _S2134 = b_10 == 1U;
            bool _S2135;
            if(_S2134)
            {
                _S2135 = (_S1800.x) == (_S1800.y);
            }
            else
            {
                _S2135 = false;
            }
            float sky_pdf_4 = _slang_select(_S2135, sky_pdf_1,spread_4);
            float _S2136 = _slang_select(_S1793, 0.0f,sky_pdf_4);
            float _S2137 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_5)->pdf))))), (3.14159274101257324f)));
            bool _S2138 = !_S1977;
            float _S2139 = _slang_select(_S2138, _S2137,0.0f);
            float _S2140 = spread_1 + _S2139;
            bool _S2141;
            if(refracted_9)
            {
                _S2141 = !_S1983;
            }
            else
            {
                _S2141 = false;
            }
            bool is_inside_7;
            if(_S2141)
            {
                bool _S2142 = !is_inside_6;
                is_inside_7 = _S2142;
            }
            else
            {
                is_inside_7 = is_inside_6;
            }
            FKSurface _S2143 = surface_11;
            bool _S2144 = boundsVolume_0(&_S2143);
            bool _S2145;
            if(_S2144)
            {
                _S2145 = !_S2102;
            }
            else
            {
                _S2145 = false;
            }
            if(_S2145)
            {
                FKSurface faced_2 = surface_11;
                float3  _S2146 = (&surface_11)->geometry_n;
                float3  _S2147 = - (&surface_11)->geometry_n;
                float3  _S2148 = _slang_select(turned_1, _S2147,_S2146);
                (&faced_2)->geometry_n = _S2148;
                FKMedium _S2149 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S2150 = (fcptOutsideMedium((hit_4)));
                FKSurface _S2151 = faced_2;
                FKMedium _S2152 = _S2149;
                FKMedium _S2153 = _S2150;
                MediumSides _S2154 = mediumSides_0(&_S2151, &_S2152, filling_2, (&ray_3)->unit_direction, &_S2153);
                bool _S2155 = ((dot_0(throughput_9, (&surface_11)->geometry_n)) > 0.0f) == ((dot_0((&surface_11)->geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S2156 = _slang_select(_S2155, _S2154.front.scatter,_S2154.behind.scatter);
                scatter_in_0 = _S2156;
                float3  _S2157 = scatter_in_0;
                float _S2158 = upsample(scatter_in_0, wavelength_15);
                float3  _S2159 = make_float3 (_S2158);
                float3  _S2160 = _slang_select(_S1835, _S2159,_S2157);
                scatter_in_0 = _S2160;
                float3  _S2161 = _slang_select(_S2155, _S2154.front.extinction,_S2154.behind.extinction);
                extinction_in_0 = _S2161;
                float3  _S2162 = extinction_in_0;
                float _S2163 = upsample(extinction_in_0, wavelength_15);
                float3  _S2164 = make_float3 (_S2163);
                float3  _S2165 = _slang_select(_S1835, _S2164,_S2162);
                extinction_in_0 = _S2165;
                float _S2166 = _slang_select(_S2155, _S2154.front.g,_S2154.behind.g);
                g_in_0 = _S2166;
                uint _S2167 = _S2154.fillings.x;
                uint _S2168 = _S2154.fillings.y;
                uint _S2169 = _slang_select(_S2155, _S2168,_S2167);
                bool _S2170 = (fcptVaryingUsed());
                uint _S2171 = _slang_select(_S2170, _S2169,4294967295U);
                filling_2 = _S2171;
            }
            (&ray_3)->unit_direction = throughput_9;
            bool _S2172 = !_S2102;
            if(_S2172)
            {
                float _S2173 = (&surface_11)->geometry_offset;
                float _S2174 = _slang_select(straight_0, 0.0f,_S2173);
                float3  _S2175 = (&surface_11)->smooth_n;
                float3  _S2176 = - (&surface_11)->smooth_n;
                bool _S2177 = is_inside_7 != _S1983;
                float3  _S2178 = _slang_select(_S2177, _S2176,_S2175);
                float3  _S2179 = (&ray_3)->origin + make_float3 (_S2174) * _S2178;
                (&ray_3)->origin = _S2179;
            }
            throughput_10 = throughput_11;
            chain_throughput_1 = chain_throughput_2;
            density_15 = density_16;
            passes_0 = _S2102;
            viewed_1 = _S1981;
            sky_pdf_3 = _S2136;
            spread_4 = _S2140;
            reconnection_0 = f_15;
            is_inside_5 = is_inside_7;
        }
        else
        {
            (&prev_1)->rough = false;
            (&prev_1)->pdf = 0.0f;
            throughput_10 = throughput_7;
            density_15 = density_13;
            passes_0 = false;
            viewed_1 = viewed_0;
            sky_pdf_3 = 0.0f;
            spread_4 = spread_1;
            straight_0 = false;
            is_inside_5 = is_inside_6;
        }
        uint _S2180 = (fcptMaxBounces());
        bool _S2181 = b_7 >= _S2180;
        if(_S2181)
        {
            if(nee_3)
            {
                _S1888 = true;
            }
            else
            {
                _S1888 = !scatter_2;
            }
            if(_S1888)
            {
                refracted_9 = true;
            }
            else
            {
                uint _S2182 = (fcptMaxBounces());
                refracted_9 = b_7 > _S2182;
            }
            _S1888 = refracted_9;
        }
        else
        {
            _S1888 = false;
        }
        if(replay_2)
        {
            refracted_9 = _S1888;
        }
        else
        {
            refracted_9 = false;
        }
        if(refracted_9)
        {
            return _S1586;
        }
        if(_S1812)
        {
            if(collides_0)
            {
                float3  _S2183 = pathColor(throughput_10 * emission_1, spectral_weight_1, wavelength_15);
                Reservoir candidate_8 = chain_1;
                uint _S2184 = extractBits_0((&chain_1)->path, 10U, 2U);
                bool _S2185 = _S2184 == 1U;
                if(_S2185)
                {
                    float3  _S2186 = safeDivide(_S2183, chain_throughput_1);
                    (&candidate_8)->radiance = _S2186;
                }
                Reservoir _S2187 = withEnd(candidate_8, 2U, b_7, _S2183);
                offer(sel_8, _S2187, _S2183 * make_float3 (scale_4) / make_float3 (density_15));
            }
            if(collides_0)
            {
                _S1889 = true;
            }
            else
            {
                _S1889 = scatter_2;
            }
            if(_S1889)
            {
                float _S2188 = survivalProbability(abs_0(throughput_10), density_15);
                density_16 = _S2188;
            }
            else
            {
                density_16 = 1.0f;
            }
            if(_S1888)
            {
                _S1974 = true;
            }
            else
            {
                bool _S2189 = density_16 < 1.0f;
                if(_S2189)
                {
                    uint _S2190 = noiseAddress(_S1612, b_7);
                    Random _S2191 = draw(_S2190, 8U);
                    _S1974 = density_16 < (_S2191.value);
                }
                else
                {
                    _S1974 = false;
                }
            }
            if(_S1974)
            {
                break;
            }
            float _S2192 = density_15 * density_16;
            density_16 = _S2192;
        }
        else
        {
            density_16 = density_15;
        }
        uint _S2193 = layer_1 ^ 1U;
        uint _S2194 = _slang_select(passes_0, _S2193,0U);
        if(passes_0)
        {
            (&prev_1)->rough = false;
            (&hit_4)->distance = 0.0f;
            b_10 = b_7;
            viewed_0 = viewed_1;
            throughput_3 = throughput_10;
            density_11 = density_16;
            sky_pdf_1 = sky_pdf_3;
            spread_1 = spread_4;
            uint _S2195 = b_10 + 1U;
            raster_1 = _S1731;
            b_7 = _S2195;
            layer_1 = _S2194;
            continue;
        }
        if(straight_0)
        {
            _S1889 = true;
        }
        else
        {
            _S1889 = _S1793;
        }
        if(_S1889)
        {
            _S1974 = true;
        }
        else
        {
            _S1974 = collides_0;
        }
        bool _S2196 = !_S1974;
        if(_S2196)
        {
            hit_4 = _S1858;
        }
        FKRay _S2197 = ray_3;
        float _S2198 = distance_1(reconnection_0, (&ray_3)->origin) * 1.0010000467300415f;
        if(replay_2)
        {
            wrong_side_0 = _S1841;
        }
        else
        {
            wrong_side_0 = false;
        }
        if(wrong_side_0)
        {
            _S1975 = _S1590 == 1U;
        }
        else
        {
            _S1975 = false;
        }
        float _S2199 = _slang_select(_S1975, _S2198,4.294967296e+09f);
        FKHit _S2200 = (fcptTraverseInstanceBVH((_S2197), (_S1738), (_S2199), (!_S1793), (hit_4), (viewed_1)));
        hit_4 = _S2200;
        if(replay_2)
        {
            _S1976 = _S1841;
        }
        else
        {
            _S1976 = false;
        }
        if(_S1976)
        {
            _S1977 = _S1590 == 1U;
        }
        else
        {
            _S1977 = false;
        }
        if(_S1977)
        {
            _S1978 = ((&hit_4)->instance_index) == (_S1601.instance_index);
        }
        else
        {
            _S1978 = false;
        }
        if(_S1978)
        {
            _S1979 = ((&hit_4)->triangle_index) == (_S1601.triangle_index);
        }
        else
        {
            _S1979 = false;
        }
        if(_S1979)
        {
            (&hit_4)->uv = _S1601.uv;
            float _S2201 = distance_1(reconnection_0, (&ray_3)->origin);
            (&hit_4)->distance = _S2201;
        }
        if(replay_2)
        {
            _S1980 = _S1841;
        }
        else
        {
            _S1980 = false;
        }
        if(_S1980)
        {
            _S1981 = _S1590 == 3U;
        }
        else
        {
            _S1981 = false;
        }
        if(_S1981)
        {
            _S1982 = ((&hit_4)->instance_index) != 4294967295U;
        }
        else
        {
            _S1982 = false;
        }
        if(_S1982)
        {
            return _S1586;
        }
        Reservoir _S2202 = chain_1;
        uint _S2203 = filling_2;
        for(;;)
        {
            bool _S2204 = (fcptVaryingUsed());
            if(_S2204)
            {
                _S1983 = _S2203 != 4294967295U;
            }
            else
            {
                _S1983 = false;
            }
            if(_S1983)
            {
                float _S2205 = (fcptMajorant((_S2203)));
                bool _S2206 = _S2205 > 0.0f;
                collides_1 = _S2206;
            }
            else
            {
                bool _S2207 = any_1(scatter_in_0 > make_float3 (0.0f));
                collides_1 = _S2207;
            }
            if(replay_2)
            {
                _S1984 = _S1841;
            }
            else
            {
                _S1984 = false;
            }
            if(_S1984)
            {
                _S1985 = _S1590 == 1U;
            }
            else
            {
                _S1985 = false;
            }
            if(_S1985)
            {
                _S1986 = collides_1;
            }
            else
            {
                _S1986 = false;
            }
            if(_S1986)
            {
                ended_0 = _S1586;
                sky_pdf_2 = sky_pdf_3;
                spread_2 = spread_4;
                width_4 = width_3;
                density_12 = density_16;
                throughput_9 = throughput_10;
                b_10 = b_7;
                _S1987 = true;
                break;
            }
            bool _S2208 = (&prev_1)->rough;
            if(_S2208)
            {
                _S1987 = !collides_1;
            }
            else
            {
                _S1987 = false;
            }
            (&prev_1)->rough = _S1987;
            uint _S2209 = b_7 + 320U;
            bool _S2210 = b_7 == 4294967295U;
            uint _S2211 = _slang_select(_S2210, 384U,_S2209);
            uint _S2212 = stream(_S1612, _S2211);
            uint tracking_1 = _S2212;
            weight_2 = throughput_4;
            glowed_0 = _S1585;
            b_10 = b_7;
            throughput_11 = throughput_10;
            density_12 = density_16;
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
                    _S1584 = int(2);
                    break;
                }
                float _S2213 = (&hit_4)->distance;
                if(_S1983)
                {
                    float3  _S2214 = (&ray_3)->origin;
                    float3  _S2215 = (&ray_3)->unit_direction;
                    float _S2216 = (&hit_4)->distance;
                    bool _S2217 = b_10 == 4294967295U;
                    uint _S2218 = _slang_select(_S2217, 0U,b_10);
                    uint _S2219 = (&prev_1)->lobe;
                    uint _S2220 = _slang_select(_S2217, 3U,_S2219);
                    float _S2221 = (fcptTrackMedium((_S2203), (_S2214), (_S2215), (_S2216), (&tracking_1), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S2218), (_S2220), (_S2217)));
                    spread_3 = _S2221;
                }
                else
                {
                    if(collides_1)
                    {
                        uint _S2222 = noiseAddress(_S1612, b_10);
                        Random _S2223 = draw(_S2222, 10U);
                        float _S2224 = 3.0f * _S2223.value;
                        uint _S2225 = (U32_min((uint(_S2224)), (2U)));
                        float _S2226 = - (F32_log((1.0f - (_S2224 - float(_S2225))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S2225);
                        spread_3 = _S2226;
                    }
                    else
                    {
                        spread_3 = _S2213;
                    }
                }
                bool _S2227 = !(spread_3 < ((&hit_4)->distance));
                if(_S2227)
                {
                    _S1584 = int(2);
                    break;
                }
                fcptScattered((scatter_in_0), (extinction_in_0));
                if(_S1983)
                {
                    _S1988 = _S1812;
                }
                else
                {
                    _S1988 = false;
                }
                if(_S1988)
                {
                    uint _S2228 = b_10 + 1U;
                    uint _S2229 = (fcptMaxBounces());
                    _S1989 = _S2228 <= _S2229;
                }
                else
                {
                    _S1989 = false;
                }
                if(_S1989)
                {
                    float3  _S2230 = pathColor(throughput_11 * glowed_0, spectral_weight_1, wavelength_15);
                    float3  _S2231 = _S2230 / make_float3 (density_12);
                    float3  _S2232 = sel_8->glow + _S2231;
                    sel_8->glow = _S2232;
                }
                else
                {
                }
                glowed_0 = _S1585;
                uint b_11 = b_10 + 1U;
                uint _S2233 = (fcptMaxBounces());
                bool _S2234 = b_11 > _S2233;
                if(_S2234)
                {
                    _S1584 = int(1);
                    ended_0 = _S1586;
                    spread_3 = spread_2;
                    width_5 = width_4;
                    throughput_9 = throughput_11;
                    b_8 = b_11;
                    break;
                }
                float3  _S2235 = (&ray_3)->origin + make_float3 (spread_3) * (&ray_3)->unit_direction;
                (&ray_3)->origin = _S2235;
                bool _S2236 = !_S1983;
                if(_S2236)
                {
                    float3  _S2237 = flightWeight_0(scatter_in_0, extinction_in_0, spread_3, true);
                    float3  _S2238 = throughput_11 * _S2237;
                    throughput_9 = _S2238;
                }
                else
                {
                    if(_S1835)
                    {
                        float _S2239 = upsample(weight_2, wavelength_15);
                        float3  _S2240 = throughput_11 * make_float3 (_S2239);
                        throughput_9 = _S2240;
                    }
                    else
                    {
                        float3  _S2241 = throughput_11 * weight_2;
                        throughput_9 = _S2241;
                    }
                }
                uint _S2242 = stream(_S1612, b_11 + 320U);
                tracking_1 = _S2242;
                weight_2 = throughput_4;
                float width_8 = width_4 + spread_2 * spread_3;
                float _S2243 = spread_2 + 3.14159274101257324f;
                if(_S1812)
                {
                    _S1990 = true;
                }
                else
                {
                    bool _S2244 = b_11 == _S1600;
                    if(_S2244)
                    {
                        _S1990 = _S2236;
                    }
                    else
                    {
                        _S1990 = false;
                    }
                }
                if(_S1990)
                {
                    float3  _S2245 = (&ray_3)->origin;
                    float3  _S2246 = (&ray_3)->unit_direction;
                    float3  _S2247 = (&ray_3)->unit_direction;
                    uint _S2248 = noiseAddress(_S1612, b_11);
                    float3  _S2249 = extinction_in_0;
                    float3  _S2250 = extinction_in_0;
                    uint2  _S2251 = make_uint2 (_S2203);
                    float3  _S2252 = (&ray_3)->unit_direction;
                    uint _S2253 = arrivalLobe_0(b_11, (&prev_1)->lobe);
                    FKHit _S2254 = _S1858;
                    ShadowContext _S2255 = ShadowContext_x24init_0(_S2249, _S2250, _S2251, _S2252, b_11, _S2253, false, spread_3, width_8, &_S2254, false);
                    ShadowContext _S2256 = _S2255;
                    TreeSample _S2257 = sampleLightTree_0(_S2245, _S2246, _S2247, 0.0f, true, _S2248, &_S2256);
                    float _S2258 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S2257.dir));
                    uint _S2259 = (fcptMaxBounces());
                    bool _S2260 = b_11 < _S2259;
                    if(_S2260)
                    {
                        _S1991 = (_S2257.density) > 0.0f;
                    }
                    else
                    {
                        _S1991 = false;
                    }
                    float _S2261 = _slang_select(_S1991, _S2258,0.0f);
                    float3  _S2262 = throughput_9 * _S2257.radiance;
                    float _S2263 = powerHeuristic(_S2257.density, _S2261);
                    float3  _S2264 = pathColor(_S2262 * make_float3 (_S2258 * _S2263), spectral_weight_1, wavelength_15);
                    f_15 = _S2264;
                }
                else
                {
                    f_15 = _S1585;
                }
                if(replay_2)
                {
                    _S1991 = b_11 == _S1600;
                }
                else
                {
                    _S1991 = false;
                }
                if(_S1991)
                {
                    bool _S2265 = _S1590 == 2U;
                    if(_S2265)
                    {
                        float _S2266 = resamplingTarget(f_15);
                        _S1992 = _S2266 > 0.0f;
                    }
                    else
                    {
                        _S1992 = false;
                    }
                    if(_S1992)
                    {
                        Shift _S2267 = Shift_x24init_0(f_15, 1.0f);
                        _S1584 = int(1);
                        ended_0 = _S2267;
                        spread_3 = _S2243;
                        width_5 = width_8;
                        b_8 = b_11;
                        break;
                    }
                    _S1584 = int(1);
                    ended_0 = _S1586;
                    spread_3 = _S2243;
                    width_5 = width_8;
                    b_8 = b_11;
                    break;
                }
                if(replay_2)
                {
                    uint _S2268 = (fcptMaxBounces());
                    _S1992 = b_11 >= _S2268;
                }
                else
                {
                    _S1992 = false;
                }
                if(_S1992)
                {
                    _S1584 = int(1);
                    ended_0 = _S1586;
                    spread_3 = _S2243;
                    width_5 = width_8;
                    b_8 = b_11;
                    break;
                }
                if(_S1812)
                {
                    Reservoir candidate_9 = _S2202;
                    uint _S2269 = extractBits_0(_S2202.path, 24U, 8U);
                    uint _S2270 = insertBits_0(0U, _S2269, 24U, 8U);
                    uint _S2271 = extractBits_0(_S2202.path, 10U, 2U);
                    bool _S2272 = _S2271 == 1U;
                    if(_S2272)
                    {
                        float3  _S2273 = safeDivide(f_15, chain_throughput_1);
                        (&candidate_9)->radiance = _S2273;
                    }
                    else
                    {
                        uint _S2274 = insertBits_0(_S2270, b_11 + 1U, 5U, 5U);
                        uint _S2275 = insertBits_0(_S2274, 2U, 10U, 2U);
                        (&candidate_9)->path = _S2275;
                    }
                    Reservoir _S2276 = withEnd(candidate_9, 0U, b_11, f_15);
                    offer(sel_8, _S2276, f_15 * make_float3 (scale_4) / make_float3 (density_12));
                    float _S2277 = survivalProbability(abs_0(throughput_9), density_12);
                    uint _S2278 = (fcptMaxBounces());
                    bool _S2279 = b_11 >= _S2278;
                    if(_S2279)
                    {
                        _S1993 = true;
                    }
                    else
                    {
                        bool _S2280 = _S2277 < 1.0f;
                        if(_S2280)
                        {
                            uint _S2281 = noiseAddress(_S1612, b_11);
                            Random _S2282 = draw(_S2281, 8U);
                            _S1993 = _S2277 < (_S2282.value);
                        }
                        else
                        {
                            _S1993 = false;
                        }
                    }
                    if(_S1993)
                    {
                        _S1584 = int(1);
                        ended_0 = _S1586;
                        spread_3 = _S2243;
                        width_5 = width_8;
                        b_8 = b_11;
                        break;
                    }
                    float _S2283 = density_12 * _S2277;
                    density_12 = _S2283;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S2284 = noiseAddress(_S1612, b_11);
                float3  _S2285 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S2284, &phase_pdf_1);
                (&ray_3)->unit_direction = _S2285;
                NEEVertex _S2286 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_3)->origin, _S1585, (&ray_3)->origin);
                nee_vertex_1 = _S2286;
                Vertex _S2287 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_5);
                prev_1 = _S2287;
                float _S2288 = (&prev_1)->pdf;
                FKRay _S2289 = ray_3;
                FKHit _S2290 = (fcptTraverseInstanceBVH((_S2289), (true), (4.294967296e+09f), (false), (_S1858), (false)));
                hit_4 = _S2290;
                b_10 = b_11;
                throughput_11 = throughput_9;
                spread_2 = _S2243;
                width_4 = width_8;
                sky_pdf_2 = _S2288;
            }
            if(_S1584 != int(2))
            {
                spread_2 = spread_3;
                width_4 = width_5;
                b_10 = b_8;
                _S1987 = true;
                break;
            }
            ended_0 = _S1586;
            throughput_9 = throughput_11;
            _S1987 = false;
            break;
        }
        if(_S1987)
        {
            return ended_0;
        }
        if(viewed_1)
        {
            _S1988 = b_10 == b_7;
        }
        else
        {
            _S1988 = false;
        }
        bool _S2291 = ((&hit_4)->instance_index) == 4294967295U;
        if(_S2291)
        {
            uint _S2292 = (fcptMaxBounces());
            bool _S2293 = b_10 > _S2292;
            if(_S2293)
            {
                passes_0 = !straight_0;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                return _S1586;
            }
            Reservoir _S2294 = chain_1;
            FKRay _S2295 = ray_3;
            Vertex _S2296 = prev_1;
            NEEVertex _S2297 = nee_vertex_1;
            Shift _S2298 = escape_0(r_9, replay_2, _S1600, _S1590, _S1588, _S1591, scale_4, _S1614, &_S2294, chain_throughput_1, b_10, &_S2295, throughput_9, density_12, &_S2296, &_S2297, sky_pdf_2, spectral_weight_1, wavelength_15, sel_8);
            return _S2298;
        }
        FKHit _S2299 = hit_4;
        uint _S2300 = filling_2;
        float3  _S2301 = scatter_in_0;
        float3  _S2302 = extinction_in_0;
        float3  _S2303 = weight_2;
        float3  _S2304 = glowed_0;
        uint _S2305 = (fcptMaxBounces());
        bool _S2306 = b_10 >= _S2305;
        float3  _S2307 = _slang_select(_S2306, _S1585,_S2304);
        float3  _S2308 = (&ray_3)->origin + make_float3 (_S2299.distance) * (&ray_3)->unit_direction;
        (&ray_3)->origin = _S2308;
        bool _S2309 = (fcptVaryingUsed());
        if(_S2309)
        {
            _S1989 = _S2300 != 4294967295U;
        }
        else
        {
            _S1989 = false;
        }
        if(_S1989)
        {
            if(_S1812)
            {
                float3  _S2310 = pathColor(throughput_9 * _S2307, spectral_weight_1, wavelength_15);
                float3  _S2311 = _S2310 / make_float3 (density_12);
                float3  _S2312 = sel_8->glow + _S2311;
                sel_8->glow = _S2312;
            }
            else
            {
            }
            float3  _S2313 = throughput_9 * _S2303;
            throughput_11 = _S2313;
        }
        else
        {
            bool _S2314 = any_1(_S2302 > _S1585);
            if(_S2314)
            {
                float3  _S2315 = flightWeight_0(_S2301, _S2302, _S2299.distance, false);
                float3  _S2316 = throughput_9 * _S2315;
                throughput_11 = _S2316;
            }
            else
            {
                throughput_11 = throughput_9;
            }
        }
        float width_9 = width_4 + spread_2 * _S2299.distance;
        viewed_0 = _S1988;
        width_3 = width_9;
        throughput_3 = throughput_11;
        density_11 = density_12;
        sky_pdf_1 = sky_pdf_2;
        spread_1 = spread_2;
        uint _S2195 = b_10 + 1U;
        raster_1 = _S1731;
        b_7 = _S2195;
        layer_1 = _S2194;
    }
    return _S1586;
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
        *_slang_vector_get_element_ptr(&result_16, i_34) = (F32_tan((_slang_vector_get_element(x_25, i_34))));
        i_34 = i_34 + int(1);
    }
    return result_16;
}

static __device__ float3  acos_0(float3  x_26)
{
    float3  result_17;
    int i_35 = int(0);
    for(;;)
    {
        if(i_35 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_17, i_35) = (F32_acos((_slang_vector_get_element(x_26, i_35))));
        i_35 = i_35 + int(1);
    }
    return result_17;
}

__device__ Random normal_distribution(uint state_4)
{
    Random _S2317 = pcg(state_4);
    Random _S2318 = pcg(_S2317.state);
    float _S2319 = 6.28318548202514648f * _S2317.value;
    float _S2320 = (F32_sqrt((-2.0f * clamp_0((F32_log((_S2318.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S2318.state, _S2320 * (F32_cos((_S2319))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_5, float3  value_2)
{
    RandomSphere _S2321;
    (&_S2321)->state = state_5;
    (&_S2321)->value = value_2;
    return _S2321;
}

__device__ RandomSphere random_sphere(uint state_6)
{
    Random _S2322 = normal_distribution(state_6);
    Random _S2323 = normal_distribution(_S2322.state);
    Random _S2324 = normal_distribution(_S2323.state);
    float3  _S2325 = make_float3 (_S2322.value, _S2323.value, _S2324.value);
    float3  _S2326 = ((((_S2325)) * make_float3(rnorm3df(((_S2325)).x, ((_S2325)).y, ((_S2325)).z))));
    return RandomSphere_x24init_0(_S2324.state, _S2326);
}

__device__ float3  worldToTangent(float3  v_12, float3  n_16)
{
    float3  a_10 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S2327 = (F32_abs((dot_0(n_16, a_10)))) > 0.9999847412109375f;
    float3  a_11;
    if(_S2327)
    {
        float3  _S2328 = make_float3 (1.0f, 0.0f, 0.0f);
        a_11 = _S2328;
    }
    else
    {
        a_11 = a_10;
    }
    float3  _S2329 = cross_0(n_16, a_11);
    float3  _S2330 = ((((_S2329)) * make_float3(rnorm3df(((_S2329)).x, ((_S2329)).y, ((_S2329)).z))));
    float3  _S2331 = cross_0(n_16, _S2330);
    return make_float3 (dot_0(v_12, _S2330), dot_0(v_12, n_16), dot_0(v_12, _S2331));
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_17)
{
    float3  t_12;
    float3  _S2332 = p1_0 - p0_0;
    float3  _S2333 = p2_0 - p0_0;
    float2  _S2334 = uv1_0 - uv0_0;
    float2  _S2335 = uv2_0 - uv0_0;
    float _S2336 = _S2334.x;
    float _S2337 = _S2335.y;
    float _S2338 = _S2334.y;
    float _S2339 = _S2335.x;
    float _S2340 = _S2336 * _S2337 - _S2338 * _S2339;
    float _S2341 = 1.0f / _S2340;
    float3  t_13 = (_S2332 * make_float3 (_S2337) - _S2333 * make_float3 (_S2338)) * make_float3 (_S2341);
    float3  _S2342 = (_S2333 * make_float3 (_S2336) - _S2332 * make_float3 (_S2339)) * make_float3 (_S2341);
    for(;;)
    {
        float3  _S2343 = t_13 - n_17 * make_float3 (dot_0(n_17, t_13));
        bool _S2344 = (dot_0(_S2343, _S2343)) > 0.0f;
        if(_S2344)
        {
            float3  _S2345 = ((((_S2343)) * make_float3(rnorm3df(((_S2343)).x, ((_S2343)).y, ((_S2343)).z))));
            t_12 = _S2345;
            break;
        }
        float3  _S2346 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_17);
        float3  _S2347 = ((((_S2346)) * make_float3(rnorm3df(((_S2346)).x, ((_S2346)).y, ((_S2346)).z))));
        t_12 = _S2347;
        break;
    }
    bool _S2348 = (dot_0(cross_0(n_17, t_12), _S2342)) > 0.0f;
    if(_S2348)
    {
        float3  _S2349 = negate_0(t_12);
        t_12 = _S2349;
    }
    float3  _S2350 = cross_0(n_17, t_12);
    return makeMatrix<float, 3, 3> (t_12, _S2350, n_17);
}

__device__ float3  tangentToWorldNormalMap(float3  v_13, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_13, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_5, float3  uvw_0, float3  position_1)
{
    float3  _S2351 = t1_0 - t0_0;
    float3  _S2352 = t2_2 - t0_0;
    float3  _S2353 = t2_2 - t1_0;
    float _S2354 = (F32_min((length_0(_S2351)), ((F32_min((length_0(_S2352)), (length_0(_S2353)))))));
    float3  _S2355 = make_float3 (distance_1(position_1, t0_0), distance_1(position_1, t1_0), distance_1(position_1, t2_2));
    float3  _S2356 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S2357 = dot_0(geometry_n_5, _S2356);
    float3  _S2358 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S2359 = dot_0(geometry_n_5, _S2358);
    float3  _S2360 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S2361 = acos_0(min_1(abs_0(make_float3 (_S2357, _S2359, dot_0(geometry_n_5, _S2360))), make_float3 (1.0f)));
    float3  _S2362 = clamp_1(tan_0(_S2361), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_0(dot_0(_S2355 * _S2362, uvw_0), 0.0f, _S2354 * 0.125f);
}

__device__ bool passesLight(float transmission_2, float3  translucent_1)
{
    bool _S2363 = transmission_2 > 0.0f;
    bool _S2364;
    if(_S2363)
    {
        _S2364 = true;
    }
    else
    {
        float _S2365 = rgb_to_greyscale(translucent_1);
        _S2364 = _S2365 > 0.0f;
    }
    return _S2364;
}

__device__ Weights normalWeights(float3  in_dir_17, float3  n_18, BSDFMaterial material_32, float eta_i_14, float eta_o_13)
{
    float3  _S2366 = negate_0(in_dir_17);
    float _S2367 = sign_0(dot_0(n_18, _S2366));
    float3  _S2368 = n_18 * make_float3 (_S2367);
    CoatFrame _S2369 = coatFrame(material_32, _S2368);
    float3  _S2370 = make_float3 (0.0f);
    bool _S2371 = (material_32.coat) > 0.0f;
    float3  _S2372 = _slang_select(_S2371, _S2369.normal,_S2370);
    AnisotropicFrame _S2373 = anisotropicFrame(material_32, _S2368);
    SheenProfile _S2374 = sheenProfile(_S2366, _S2368, material_32);
    float3  _S2375 = coatSeries(_S2369, material_32);
    Weights _S2376 = lobeWeights(in_dir_17, _S2366, _S2368, _S2368, _S2372, _S2368, _S2372, _S2373, _S2374, _S2369, _S2375, material_32, eta_i_14, eta_o_13);
    return _S2376;
}

__device__ float stratifiedWavelengthU(uint pixel_1, uint n_19, float u_6)
{
    uint _S2377 = wavelengthStratum(pixel_1, n_19);
    return (float(_S2377) + u_6) / 128.0f;
}

__device__ float3  straightThrough(BSDFMaterial material_33)
{
    return make_float3 (material_33.transmission * (1.0f - material_33.metallic)) * sqrt_0(material_33.albedo);
}

__device__ float hairRow(float3  in_dir_18, float3  t_14, float3  out_dir_5, uint p_16, float w_20, float alpha_9, uint nt_0)
{
    uint _S2378 = p_16 % 4U;
    float _S2379 = w_20 * HAIR_WIDTHS_0[_S2378];
    float _S2380 = (F32_asin((clamp_0(dot_0(out_dir_5, t_14), -1.0f, 1.0f)))) - (F32_asin((clamp_0(dot_0(in_dir_18, t_14), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S2378] * alpha_9;
    return ((F32_asinh((_S2380 / _S2379))) / (F32_asinh((3.14159274101257324f / _S2379))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_19, float3  t_15, float3  out_dir_6, uint np_0)
{
    float3  _S2381 = worldToTangent(out_dir_6, t_15);
    float3  _S2382 = worldToTangent(in_dir_19, t_15);
    return (F32_frac((((F32_atan2((_S2381.z), (_S2381.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S2382.z), (1.17549435082228751e-38f - _S2382.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_20, float3  t_16, uint p_17, float row_0, float column_0, float w_21, float alpha_10, uint nt_1, uint np_1)
{
    float3  _S2383 = worldToTangent(in_dir_20, t_16);
    uint _S2384 = p_17 % 4U;
    float _S2385 = w_21 * HAIR_WIDTHS_0[_S2384];
    float _S2386 = (F32_asin((clamp_0(dot_0(in_dir_20, t_16), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S2384] * alpha_10 + _S2385 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S2385))))));
    float _S2387 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S2383.z), (1.17549435082228751e-38f - _S2383.x)));
    float _S2388 = (F32_cos((_S2386)));
    float3  _S2389 = tangentToWorld(make_float3 (_S2388 * (F32_cos((_S2387))), (F32_sin((_S2386))), _S2388 * (F32_sin((_S2387)))), t_16);
    return _S2389;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_20, BSDFMaterial material_34, float coverage_1)
{
    float3  _S2390 = make_float3 (0.0f);
    bool _S2391 = (material_34.ior) == 1.0f;
    float3  through_3;
    if(_S2391)
    {
        float3  _S2392 = straightThrough(material_34);
        through_3 = _S2392;
    }
    else
    {
        through_3 = _S2390;
    }
    CoatFrame _S2393 = coatFrame(material_34, n_20);
    bool _S2394 = (_S2393.ior) > 0.0f;
    if(_S2394)
    {
        float _S2395 = fresnel((F32_abs((dot_0(_S2393.normal, toward_1)))), 1.0f, _S2393.ior);
        float3  _S2396 = mix_0(make_float3 (1.0f), make_float3 (1.0f - _S2395) * material_34.coat_tint, material_34.coat);
        float3  through_4 = through_3 * _S2396;
        through_3 = through_4;
    }
    return through_3 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ SampleBSDF sampleClosures(float3  in_dir_21, float3  n_21, uint offset_7, uint count_10, float wavelength_17, float eta_i_15, float eta_o_14, uint random_init_1)
{
    ClosurePick_0 _S2397 = closuresPick_0(in_dir_21, n_21, offset_7, count_10, wavelength_17, random_init_1);
    float3  _S2398 = make_float3 (0.0f);
    SampleBSDF _S2399 = SampleBSDF_x24init_0(_S2398, _S2398, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S2399;
    bool _S2400 = !((_S2397.total_4) > 0.0f);
    if(_S2400)
    {
        return sample_1;
    }
    SampleBSDF _S2401 = sampleBSDF(in_dir_21, n_21, _S2397.material_24, eta_i_15, eta_o_14, _S2397.facets_4, random_init_1, make_float2 (0.0f));
    sample_1 = _S2401;
    float3  _S2402 = (&sample_1)->throughput * make_float3 (_S2397.total_4);
    (&sample_1)->throughput = _S2402;
    bool _S2403 = count_10 > 1U;
    bool _S2404;
    if(_S2403)
    {
        _S2404 = ((&sample_1)->pdf) > 0.0f;
    }
    else
    {
        _S2404 = false;
    }
    if(_S2404)
    {
        float density_17;
        float3  _S2405 = closuresBSDF(in_dir_21, (&sample_1)->unit_direction, n_21, offset_7, count_10, wavelength_17, eta_i_15, eta_o_14, (&sample_1)->refracted, random_init_1, &density_17);
        (&sample_1)->pdf = density_17;
    }
    return sample_1;
}

__device__ float rayLight(FKLight light_5, float4  a_row_0, float4  b_row_0, FKRay ray_4, float max_len_1)
{
    float3  a_12 = float3 {a_row_0.x, a_row_0.y, a_row_0.z};
    float3  _S2406 = float3 {b_row_0.x, b_row_0.y, b_row_0.z};
    bool _S2407 = !((dot_0(a_12, a_12)) > 0.0f);
    bool _S2408;
    if(_S2407)
    {
        _S2408 = (a_row_0.w) > 0.0f;
    }
    else
    {
        _S2408 = false;
    }
    float3  a_13;
    float3  b_12;
    if(_S2408)
    {
        Matrix<float, 3, 3>  _S2409 = softDisk(light_5.position, light_5.variance, ray_4.origin);
        float3  _S2410 = _S2409.rows[int(1)] - _S2409.rows[int(0)];
        float3  _S2411 = _S2409.rows[int(2)] - _S2409.rows[int(0)];
        a_13 = _S2410;
        b_12 = _S2411;
    }
    else
    {
        a_13 = a_12;
        b_12 = _S2406;
    }
    float _S2412 = dot_0(a_13, a_13);
    bool _S2413 = !(_S2412 > 0.0f);
    if(_S2413)
    {
        FKRay _S2414 = ray_4;
        float _S2415 = raySphere_0(light_5.position, light_5.variance, &_S2414, max_len_1);
        return _S2415;
    }
    float3  _S2416 = cross_0(a_13, b_12);
    float _S2417 = dot_0(ray_4.unit_direction, _S2416);
    bool _S2418 = !(_S2417 > 0.0f);
    if(_S2418)
    {
        return 4.294967296e+09f;
    }
    float _S2419 = dot_0(light_5.position - ray_4.origin, _S2416) / _S2417;
    bool _S2420 = _S2419 > 0.0000152587890625f;
    if(_S2420)
    {
        _S2408 = _S2419 < max_len_1;
    }
    else
    {
        _S2408 = false;
    }
    bool _S2421 = !_S2408;
    if(_S2421)
    {
        return 4.294967296e+09f;
    }
    float3  _S2422 = ray_4.origin + make_float3 (_S2419) * ray_4.unit_direction - light_5.position;
    float _S2423 = dot_0(_S2422, a_13) / _S2412;
    float _S2424 = dot_0(_S2422, b_12) / dot_0(b_12, b_12);
    float2  _S2425 = make_float2 (_S2423, _S2424);
    float _S2426 = (F32_max((_S2423 * _S2423), (_S2424 * _S2424)));
    float _S2427 = dot_1(_S2425, _S2425);
    bool _S2428 = (a_row_0.w) > 0.0f;
    float _S2429 = _slang_select(_S2428, _S2427,_S2426);
    bool _S2430 = _S2429 <= 1.0f;
    float _S2431 = _slang_select(_S2430, _S2419,4.294967296e+09f);
    return _S2431;
}

__device__ float3  skyBSDF(float3  in_dir_22, float3  dir_17, FKSurface surface_12, BSDFMaterial material_35, float2  eta_4, bool is_inside_8, Facets facets_9, float pdf_7)
{
    FKSurface _S2432 = surface_12;
    BSDFMaterial _S2433 = material_35;
    Facets _S2434 = facets_9;
    FixedArray<float3 , 6>  terms_8;
    FixedArray<float, 6>  pdfs_10;
    float3  _S2435 = skyLobes_0(in_dir_22, dir_17, &_S2432, &_S2433, eta_4, is_inside_8, &_S2434, pdf_7, true, &terms_8, &pdfs_10);
    return _S2435;
}

__device__ Shift walk_hook(Domain dom_9, Reservoir r_10, bool replay_3, float scale_5, Selection * sel_9)
{
    Domain _S2436 = dom_9;
    Reservoir _S2437 = r_10;
    Shift _S2438 = walk_0(&_S2436, &_S2437, replay_3, scale_5, sel_9);
    return _S2438;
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
    uint i_36 = 0U;
    for(;;)
    {
        if(i_36 < 4U)
        {
        }
        else
        {
            break;
        }
        uint _S2439 = size_1 - 1U;
        uint _S2440 = (x_27 + size_1 / 2U) & _S2439;
        bool _S2441 = i_36 < 2U;
        uint _S2442 = _slang_select(_S2441, x_27,_S2440);
        uint l_5 = _S2442;
        uint r_11 = y_6;
        uint k_17 = 0U;
        for(;;)
        {
            if(k_17 < 4U)
            {
            }
            else
            {
                break;
            }
            uint _S2443 = hash(((r_11 ^ (t_17 << 16U)) ^ (k_17 << 28U)) ^ ((i_36 & 1U) << 31U));
            uint _S2444 = l_5 ^ (_S2443 & _S2439);
            uint k_18 = k_17 + 1U;
            l_5 = r_11;
            r_11 = _S2444;
            k_17 = k_18;
        }
        uint _S2445 = l_5 + r_11 * size_1;
        uint _S2446 = size_1 * size_1;
        bool _S2447 = _S2446 >= 65536U;
        if(_S2447)
        {
            uint _S2448 = _S2445 / (_S2446 / 65536U);
            ranks_0[i_36] = _S2448;
        }
        else
        {
            uint _S2449 = 65536U / _S2446;
            uint _S2450 = _S2445 * _S2449;
            ranks_0[i_36] = _S2450;
        }
        uint i_37 = i_36 + 1U;
        i_36 = i_37;
    }
    bool _S2451 = (ranks_0[int(0)]) == 65535U;
    bool _S2452;
    if(_S2451)
    {
        _S2452 = (ranks_0[int(1)]) == 65535U;
    }
    else
    {
        _S2452 = false;
    }
    bool _S2453 = (ranks_0[int(2)]) == 65535U;
    bool _S2454;
    if(_S2453)
    {
        _S2454 = (ranks_0[int(3)]) == 65535U;
    }
    else
    {
        _S2454 = false;
    }
    if(_S2452)
    {
        _S2452 = (ranks_0[int(3)]) != 65535U;
    }
    else
    {
        _S2452 = false;
    }
    if(_S2452)
    {
        _S2452 = true;
    }
    else
    {
        if(_S2454)
        {
            _S2452 = (ranks_0[int(1)]) != 65535U;
        }
        else
        {
            _S2452 = false;
        }
    }
    uint _S2455 = ranks_0[int(0)];
    uint _S2456 = ranks_0[int(1)];
    uint _S2457 = ranks_0[int(3)];
    uint _S2458 = _slang_select(_S2452, _S2457,_S2456);
    return _S2455 | (_S2458 << 16U);
}

__device__ uint3  noiseBlock(uint sweep_0, uint colour_0, uint block_0, uint size_2)
{
    uint _S2459 = hash(sweep_0 * 7919U + 1U);
    uint _S2460 = size_2 / 16U;
    uint _S2461 = block_0 % _S2460;
    uint _S2462 = block_0 / _S2460;
    uint _S2463 = _S2462 % _S2460;
    uint _S2464 = block_0 / (_S2460 * _S2460);
    uint3  _S2465 = make_uint3 (_S2461, _S2463, _S2464);
    uint3  _S2466 = make_uint3 (colour_0 & 1U, (colour_0 >> 1U) & 1U, colour_0 >> 2U);
    return _S2465 * make_uint3 (16U) + _S2466 * make_uint3 (8U) + make_uint3 (_S2459 & 7U, (_S2459 >> 3U) & 7U, (_S2459 >> 6U) & 7U);
}

#undef Matrix
