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
    float2  clamps;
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

__device__ BSDFMaterial blurred(BSDFMaterial material_2, float blur_0)
{
    BSDFMaterial rough_0 = material_2;
    float _S360 = (F32_max((material_2.roughness), (blur_0)));
    (&rough_0)->roughness = _S360;
    float _S361 = (F32_max((material_2.coat_roughness), (blur_0)));
    (&rough_0)->coat_roughness = _S361;
    return rough_0;
}

static __device__ float3  negate_0(float3  x_12)
{
    return - x_12;
}

static __device__ float sign_0(float e_0)
{
    bool _S362 = e_0 < 0.0f;
    float _S363 = _slang_select(_S362, -1.0f,0.0f);
    bool _S364 = e_0 > 0.0f;
    float _S365 = _slang_select(_S364, 1.0f,_S363);
    return _S365;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S366;
    (&_S366)->tangent = tangent_0;
    (&_S366)->alphas = alphas_0;
    return _S366;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_3, float3  n_i_0)
{
    float3  _S367;
    float _S368 = material_3.roughness;
    float _S369 = _S368 * _S368;
    bool _S370 = (material_3.anisotropy) == 0.0f;
    bool _S371;
    if(_S370)
    {
        _S371 = true;
    }
    else
    {
        _S371 = !(_S369 > 0.0f);
    }
    if(_S371)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    for(;;)
    {
        float3  _S372 = material_3.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_3.tangent));
        bool _S373 = (dot_0(_S372, _S372)) > 0.0f;
        if(_S373)
        {
            float3  _S374 = ((((_S372)) * make_float3(rnorm3df(((_S372)).x, ((_S372)).y, ((_S372)).z))));
            _S367 = _S374;
            break;
        }
        float3  _S375 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
        float3  _S376 = ((((_S375)) * make_float3(rnorm3df(((_S375)).x, ((_S375)).y, ((_S375)).z))));
        _S367 = _S376;
        break;
    }
    float _S377 = 6.28318548202514648f * material_3.anisotropic_rotation;
    float _S378 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_3.anisotropy))))));
    float _S379 = 1.0f / _S378;
    bool _S380 = (material_3.anisotropy) < 0.0f;
    float _S381 = _slang_select(_S380, _S379,_S378);
    return AnisotropicFrame_x24init_0(_S367 * make_float3 ((F32_cos((_S377)))) + cross_0(n_i_0, _S367) * make_float3 ((F32_sin((_S377)))), make_float2 (_S369 / _S381, _S369 * _S381));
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
    float3  _S382 = make_float3 (alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z);
    float3  _S383 = ((((_S382)) * make_float3(rnorm3df(((_S382)).x, ((_S382)).y, ((_S382)).z))));
    float _S384 = _S383.x;
    float _S385 = _S383.y;
    float _S386 = _S384 * _S384 + _S385 * _S385;
    float3  _S387 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S388 = make_float3 (- _S385, _S384, 0.0f);
    float _S389 = (rsqrtf((_S386)));
    float3  _S390 = _S388 * make_float3 (_S389);
    bool _S391 = _S386 > 0.0f;
    float3  _S392 = _slang_select(_S391, _S390,_S387);
    float3  _S393 = cross_0(_S383, _S392);
    float _S394 = (F32_sqrt((U1_0)));
    float _S395 = 6.28318548202514648f * U2_0;
    float _S396 = _S394 * (F32_cos((_S395)));
    float t2_0 = _S394 * (F32_sin((_S395)));
    float _S397 = 0.5f * (1.0f + _S383.z);
    float t2_1 = (1.0f - _S397) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S396 * _S396)))))) + _S397 * t2_0;
    float3  _S398 = make_float3 (_S396) * _S392 + make_float3 (t2_1) * _S393;
    float _S399 = unshared_0(_S396);
    float _S400 = unshared_0(_S396);
    float3  _S401 = _S398 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S399 * _S400 - t2_1 * t2_1))))))) * _S383;
    float3  _S402 = make_float3 (alpha_0 * _S401.x, alpha_0 * _S401.y, (F32_max((0.0f), (_S401.z))));
    float3  _S403 = ((((_S402)) * make_float3(rnorm3df(((_S402)).x, ((_S402)).y, ((_S402)).z))));
    return _S403;
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_1, float3  n_i_1, float alpha_1, AnisotropicFrame frame_0, uint * random_state_3, uint first_1)
{
    float2  _S404 = drawPair(*random_state_3, first_1);
    bool _S405 = !((frame_0.alphas.x) > 0.0f);
    float3  tangent_1;
    float2  alphas_1;
    if(_S405)
    {
        float3  a_3 = make_float3 (0.0f, 1.0f, 0.0f);
        bool _S406 = (F32_abs((dot_0(n_i_1, a_3)))) > 0.9999847412109375f;
        if(_S406)
        {
            float3  _S407 = make_float3 (1.0f, 0.0f, 0.0f);
            tangent_1 = _S407;
        }
        else
        {
            tangent_1 = a_3;
        }
        float3  _S408 = cross_0(n_i_1, tangent_1);
        float3  _S409 = ((((_S408)) * make_float3(rnorm3df(((_S408)).x, ((_S408)).y, ((_S408)).z))));
        float2  _S410 = make_float2 (alpha_1);
        tangent_1 = _S409;
        alphas_1 = _S410;
    }
    else
    {
        tangent_1 = frame_0.tangent;
        alphas_1 = frame_0.alphas;
    }
    float3  _S411 = anisotropicLocal(v_1, tangent_1, n_i_1);
    float _S412 = alphas_1.x;
    float _S413 = alphas_1.y;
    float3  _S414 = sampleGGXVNDF(make_float3 (_S412 * _S411.x, _S413 * _S411.y, _S411.z), 1.0f, _S404.x, _S404.y);
    float3  _S415 = make_float3 (_S412 * _S414.x, _S413 * _S414.y, _S414.z);
    float3  _S416 = ((((_S415)) * make_float3(rnorm3df(((_S415)).x, ((_S415)).y, ((_S415)).z))));
    return make_float3 (_S416.x) * tangent_1 + make_float3 (_S416.y) * cross_0(n_i_1, tangent_1) + make_float3 (_S416.z) * n_i_1;
}

struct CoatFrame
{
    float3  normal;
    float alpha;
    float ior;
};

static __device__ CoatFrame CoatFrame_x24init_0(float3  normal_3, float alpha_2, float ior_0)
{
    CoatFrame _S417;
    (&_S417)->normal = normal_3;
    (&_S417)->alpha = alpha_2;
    (&_S417)->ior = ior_0;
    return _S417;
}

__device__ __forceinline__ CoatFrame coatFrame(BSDFMaterial material_4, float3  n_3)
{
    CoatFrame _S418 = CoatFrame_x24init_0(make_float3 (0.0f), 0.0f, 0.0f);
    bool _S419 = (material_4.coat) > 0.0f;
    CoatFrame frame_1;
    if(_S419)
    {
        float3  _S420 = material_4.coat_normal;
        bool _S421 = (dot_0(_S420, _S420)) > 0.0f;
        float3  n_c_0;
        if(_S421)
        {
            float3  _S422 = material_4.coat_normal;
            float3  _S423 = ((((_S422)) * make_float3(rnorm3df(((_S422)).x, ((_S422)).y, ((_S422)).z))));
            n_c_0 = _S423;
        }
        else
        {
            n_c_0 = n_3;
        }
        float _S424 = sign_0(dot_0(n_c_0, n_3));
        float _S425 = material_4.coat_roughness;
        CoatFrame _S426 = CoatFrame_x24init_0(n_c_0 * make_float3 (_S424), _S425 * _S425, (F32_max((material_4.coat_ior), (1.00999999046325684f))));
        frame_1 = _S426;
    }
    else
    {
        frame_1 = _S418;
    }
    return frame_1;
}

__device__ __forceinline__ float3  coatHalf(float3  v_2, CoatFrame coat_frame_0, uint random_state_4)
{
    bool _S427 = !((dot_0(coat_frame_0.normal, v_2)) > 0.0f);
    if(_S427)
    {
        return make_float3 (0.0f);
    }
    uint state_2 = random_state_4;
    float3  _S428 = sampleHalfVector(v_2, coat_frame_0.normal, coat_frame_0.alpha, AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f)), &state_2, 1U);
    return _S428;
}

static __device__ Facets Facets_x24init_0(float3  h_0, float3  coat_h_0)
{
    Facets _S429;
    (&_S429)->h = h_0;
    (&_S429)->coat_h = coat_h_0;
    return _S429;
}

__device__ __forceinline__ Facets drawFacets(float3  in_dir_0, float3  n_4, BSDFMaterial material_5, uint random_state_5)
{
    float3  _S430 = negate_0(in_dir_0);
    float _S431 = sign_0(dot_0(n_4, _S430));
    float3  _S432 = n_4 * make_float3 (_S431);
    uint state_3 = random_state_5;
    float _S433 = material_5.roughness;
    float _S434 = _S433 * _S433;
    AnisotropicFrame _S435 = anisotropicFrame(material_5, _S432);
    float3  _S436 = sampleHalfVector(_S430, _S432, _S434, _S435, &state_3, 0U);
    CoatFrame _S437 = coatFrame(material_5, _S432);
    float3  _S438 = coatHalf(_S430, _S437, random_state_5);
    return Facets_x24init_0(_S436, _S438);
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S439;
    (&_S439)->on = on_0;
    (&_S439)->albedo = albedo_0;
    return _S439;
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
__device__ __forceinline__ SheenProfile sheenProfile(float3  v_3, float3  n_i_2, BSDFMaterial material_6)
{
    SheenProfile _S440 = SheenProfile_x24init_0(false, 0.0f);
    float _S441 = rgb_to_greyscale(material_6.sheen);
    bool _S442 = _S441 > 0.0f;
    SheenProfile profile_0;
    if(_S442)
    {
        float _S443 = clamp_0((F32_sqrt(((F32_max((dot_0(n_i_2, v_3)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S444 = (U32_min((uint(_S443)), (22U)));
        float _S445 = (F32_sqrt((0.05000000074505806f)));
        float _S446 = (F32_sqrt((0.00999999977648258f)));
        bool _S447 = (material_6.velvet) > 0.0f;
        float _S448 = _slang_select(_S447, _S446,_S445);
        float _S449 = (clamp_0((F32_sqrt(((F32_max((material_6.sheen_roughness), (0.0f)))))), _S448, 1.0f) - _S448) / (1.0f - _S448) * 23.0f;
        uint _S450 = (U32_min((uint(_S449)), (22U)));
        uint _S451 = _S444 * 24U + _S450;
        float _S452 = _S443 - float(_S444);
        float _S453 = _S449 - float(_S450);
        if(_S447)
        {
            uint _S454 = _S451 + 24U;
            float _S455 = VELVET_ALBEDO_0[_S451] + (VELVET_ALBEDO_0[_S454] - VELVET_ALBEDO_0[_S451]) * _S452;
            uint _S456 = _S451 + 1U;
            float _S457 = VELVET_ALBEDO_0[_S456] + (VELVET_ALBEDO_0[_S454 + 1U] - VELVET_ALBEDO_0[_S456]) * _S452;
            SheenProfile _S458 = SheenProfile_x24init_0(true, _S455 + (_S457 - _S455) * _S453);
            profile_0 = _S458;
        }
        else
        {
            uint _S459 = _S451 + 24U;
            float _S460 = SHEEN_ALBEDO_0[_S451] + (SHEEN_ALBEDO_0[_S459] - SHEEN_ALBEDO_0[_S451]) * _S452;
            uint _S461 = _S451 + 1U;
            float _S462 = SHEEN_ALBEDO_0[_S461] + (SHEEN_ALBEDO_0[_S459 + 1U] - SHEEN_ALBEDO_0[_S461]) * _S452;
            SheenProfile _S463 = SheenProfile_x24init_0(true, (F32_exp((_S460 + (_S462 - _S460) * _S453))));
            profile_0 = _S463;
        }
    }
    else
    {
        profile_0 = _S440;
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

__device__ __forceinline__ float3  coatSeries(CoatFrame coat_frame_1, BSDFMaterial material_7)
{
    float3  _S464 = make_float3 (0.0f);
    bool _S465 = (coat_frame_1.ior) > 0.0f;
    float3  series_0;
    if(_S465)
    {
        float _S466 = coat_frame_1.ior * coat_frame_1.ior;
        float _S467 = _S466 * _S466;
        float _S468 = coat_frame_1.ior - 1.0f;
        float _S469 = coat_frame_1.ior + 1.0f;
        float _S470 = _S466 - 1.0f;
        float _S471 = _S466 + 1.0f;
        float _S472 = _S467 - 1.0f;
        float _S473 = _S471 * _S472;
        float _S474 = 0.5f + _S468 * (3.0f * coat_frame_1.ior + 1.0f) / (6.0f * _S469 * _S469) + _S466 * _S470 * _S470 / (_S471 * _S471 * _S471) * (F32_log((_S468 / _S469))) - 2.0f * _S466 * coat_frame_1.ior * (_S466 + 2.0f * coat_frame_1.ior - 1.0f) / _S473 + 8.0f * _S467 * (_S467 + 1.0f) / (_S473 * _S472) * (F32_log((coat_frame_1.ior)));
        float _S475 = 1.0f - (1.0f - _S474) / _S466;
        float3  _S476 = make_float3 (1.0f) - material_7.albedo;
        float3  _S477 = clamp_1(material_7.albedo + _S476 / make_float3 (21.0f) - (make_float3 (1.0f) - material_7.specular_tint) * (material_7.albedo + _S476 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S464, make_float3 (1.0f));
        float3  _S478 = mix_0(material_7.albedo, _S477, material_7.metallic);
        float3  _S479 = material_7.coat_tint;
        float3  _S480 = _S479 * _S479 * make_float3 (1.0f - _S475) / (make_float3 (1.0f) - _S478 * make_float3 (_S475));
        series_0 = _S480;
    }
    else
    {
        series_0 = _S464;
    }
    return series_0;
}

__device__ __forceinline__ float3  reflectedHalf(float3  in_dir_1, float3  out_dir_0)
{
    float3  _S481 = negate_0(in_dir_1);
    float3  _S482 = _S481 + out_dir_0;
    float3  _S483 = ((((_S482)) * make_float3(rnorm3df(((_S482)).x, ((_S482)).y, ((_S482)).z))));
    return _S483;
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
    float _S484 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S485 = eta_i_0 / eta_o_0 * _S484;
    bool _S486 = _S485 < 1.0f;
    float kr_0;
    if(_S486)
    {
        float _S487 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S485 * _S485))))));
        bool _S488 = eta_i_0 == eta_o_0;
        float _S489 = _slang_select(_S488, cos_theta_0,_S487);
        float _S490 = eta_o_0 * cos_theta_0;
        float _S491 = eta_i_0 * _S489;
        float _S492 = (_S490 - _S491) / (_S490 + _S491);
        float _S493 = eta_i_0 * cos_theta_0;
        float _S494 = eta_o_0 * _S489;
        float _S495 = (_S493 - _S494) / (_S493 + _S494);
        float _S496 = (_S492 * _S492 + _S495 * _S495) / 2.0f;
        kr_0 = _S496;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

static __device__ float3  refract_0(float3  i_7, float3  n_5, float eta_0)
{
    float _S497 = dot_0(n_5, i_7);
    float _S498 = 1.0f - eta_0 * eta_0 * (1.0f - _S497 * _S497);
    if(_S498 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_7 - make_float3 (eta_0 * _S497 + (F32_sqrt((_S498)))) * n_5;
}

static __device__ float3  reflect_0(float3  i_8, float3  n_6)
{
    return i_8 - make_float3 (2.0f * dot_0(n_6, i_8)) * n_6;
}

__device__ float anisotropicG1(float3  w_1, float2  alphas_2)
{
    float _S499 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S499 / (_S499 + length_0(make_float3 (alphas_2.x * w_1.x, alphas_2.y * w_1.y, _S499)));
}

__device__ float smithG1(float alpha_3, float n_dot_x_0)
{
    bool _S500 = !(alpha_3 > 0.0f);
    if(_S500)
    {
        return 1.0f;
    }
    float _S501 = alpha_3 * alpha_3;
    return 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S501 + (1.0f - _S501) * n_dot_x_0 * n_dot_x_0))));
}

__device__ float maskingG1(float3  l_0, float3  n_i_3, float side_0, float alpha_4, AnisotropicFrame frame_2)
{
    bool _S502 = (frame_2.alphas.x) > 0.0f;
    if(_S502)
    {
        float3  _S503 = anisotropicLocal(l_0, frame_2.tangent, n_i_3 * make_float3 (side_0));
        float _S504 = anisotropicG1(_S503, frame_2.alphas);
        return _S504;
    }
    float _S505 = smithG1(alpha_4, (F32_max((side_0 * dot_0(n_i_3, l_0)), (0.0f))));
    return _S505;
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
    HalfTerms_0 _S506;
    (&_S506)->v_dot_h_0 = v_dot_h_1;
    (&_S506)->refracted_1 = refracted_2;
    (&_S506)->F_dielectric_0 = F_dielectric_1;
    (&_S506)->G1_l_0 = G1_l_1;
    return _S506;
}

struct CoatLayer_0
{
    float3  coat_0;
    float3  up_0;
    float3  through_0;
};

static __device__ CoatLayer_0 CoatLayer_x24init_0(float3  coat_1, float3  up_1, float3  through_1)
{
    CoatLayer_0 _S507;
    (&_S507)->coat_0 = coat_1;
    (&_S507)->up_0 = up_1;
    (&_S507)->through_0 = through_1;
    return _S507;
}

__device__ __forceinline__ float coatFresnel(float3  in_dir_2, float3  v_4, float3  coat_h_1, CoatFrame coat_frame_2, float eta_i_1, bool behind_0)
{
    float _S508 = dot_0(coat_frame_2.normal, reflect_0(in_dir_2, coat_h_1));
    float _S509 = (F32_abs((dot_0(v_4, coat_h_1))));
    float _S510 = eta_i_1 / coat_frame_2.ior * (F32_sqrt(((F32_max((1.0f - _S509 * _S509), (0.0f))))));
    float _S511 = (F32_sqrt(((F32_max((1.0f - _S510 * _S510), (0.0f))))));
    float _S512 = _slang_select(behind_0, _S511,_S509);
    float _S513 = _slang_select(behind_0, coat_frame_2.ior,1.0f);
    float _S514 = _slang_select(behind_0, 1.0f,coat_frame_2.ior);
    float _S515 = fresnel(_S512, _S513, _S514);
    float _S516 = smithG1(coat_frame_2.alpha, _S508);
    float _S517 = _S515 * _S516;
    bool _S518 = _S508 > 0.0f;
    float _S519 = _slang_select(_S518, _S517,0.0f);
    return _S519;
}

static __device__ Weights Weights_x24init_0(float v_dot_h_2, float3  refracted_3, float3  F_0, float reflect_weight_0, float3  diffuse_weight_0, float3  refract_weight_0, float p_diffuse_0, float p_reflect_0, float p_refract_0, float p_sheen_velvet_0, float p_toon_0, float3  sheen_0, float3  toon_0, float3  coat_2, float p_coat_0, float translucent_share_0)
{
    Weights _S520;
    (&_S520)->v_dot_h = v_dot_h_2;
    (&_S520)->refracted = refracted_3;
    (&_S520)->F = F_0;
    (&_S520)->reflect_weight = reflect_weight_0;
    (&_S520)->diffuse_weight = diffuse_weight_0;
    (&_S520)->refract_weight = refract_weight_0;
    (&_S520)->p_diffuse = p_diffuse_0;
    (&_S520)->p_reflect = p_reflect_0;
    (&_S520)->p_refract = p_refract_0;
    (&_S520)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S520)->p_toon = p_toon_0;
    (&_S520)->sheen = sheen_0;
    (&_S520)->toon = toon_0;
    (&_S520)->coat = coat_2;
    (&_S520)->p_coat = p_coat_0;
    (&_S520)->translucent_share = translucent_share_0;
    return _S520;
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

__device__ float translucentShare(BSDFMaterial material_8)
{
    float _S521 = rgb_to_greyscale(material_8.translucent);
    float _S522 = rgb_to_greyscale(material_8.albedo);
    float _S523 = _S521 / (_S522 + _S521);
    bool _S524 = _S521 > 0.0f;
    float _S525 = _slang_select(_S524, _S523,0.0f);
    return _S525;
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_3, float3  v_5, float3  n_i_4, float3  h_1, float3  coat_h_2, float3  ggx_n_0, float3  coat_n_0, AnisotropicFrame frame_3, SheenProfile sheen_profile_0, CoatFrame coat_frame_3, float3  coat_series_0, BSDFMaterial material_9, float eta_i_2, float eta_o_1)
{
    float _S526 = (F32_min(((F32_sqrt((material_9.specular_level))) * (F32_abs((eta_i_2 - eta_o_1))) / (eta_i_2 + eta_o_1)), (0.9999847412109375f)));
    float _S527 = _S526 * _S526;
    float _S528 = (1.0f + _S526) / (1.0f - _S526);
    float3  _S529 = make_float3 (1.0f);
    float3  _S530 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  scale_1;
    if(sheen_profile_0.on)
    {
        float _S531 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S532 = make_float3 (1.0f) - material_9.sheen * make_float3 (_S531);
        float _S533 = rgb_to_greyscale(material_9.sheen);
        float _S534 = _S533 * _S531;
        float3  _S535 = material_9.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S534;
        sheen_1 = _S535;
        scale_1 = _S532;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S530;
        scale_1 = _S529;
    }
    float _S536 = (F32_abs((material_9.toon.x)));
    bool _S537 = _S536 > 0.0f;
    float toon_component_0;
    float3  toon_1;
    if(_S537)
    {
        float _S538 = (F32_min((_S536), (1.0f)));
        float3  scale_2 = scale_1 * make_float3 (1.0f - _S538);
        float _S539 = rgb_to_greyscale(material_9.albedo);
        float _S540 = _S538 * _S539;
        float3  _S541 = make_float3 (_S538) * material_9.albedo;
        toon_component_0 = _S540;
        toon_1 = _S541;
        scale_1 = scale_2;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S530;
    }
    bool _S542 = (material_9.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S542)
    {
        float _S543 = frame_3.alphas.x;
        float _S544 = (F32_sqrt(((F32_min((_S543), (frame_3.alphas.y))))));
        bool _S545 = _S543 > 0.0f;
        float _S546 = _slang_select(_S545, _S544,material_9.roughness);
        float _S547 = _S546 * _S546;
        float _S548 = (F32_pow((_S547), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S547) / (1.0f + 1.28094995021820068f * _S547);
        bool _S549 = _S547 > 0.0f;
        float _S550 = _slang_select(_S549, _S548,0.0f);
        float _S551 = clamp_0(dot_0(n_i_4, v_5), 0.0f, 1.0f);
        float _S552 = _S547 * _S546;
        float _S553 = (F32_min((1.00064504146575928f - _S546 * (0.00375499995425344f + _S551 * (-0.04133399948477745f + _S551 * (-0.90938502550125122f + _S551 * 0.35275399684906006f))) - _S547 * (0.27602800726890564f + _S551 * (1.27023398876190186f + _S551 * 0.04740000143647194f)) - _S552 * (0.31452900171279907f - _S551 * 0.34830701351165771f) + _S552 * _S546 * 0.27229699492454529f), (1.0f)));
        float3  _S554 = make_float3 (1.0f) - material_9.albedo;
        float3  _S555 = clamp_1(material_9.albedo + _S554 / make_float3 (21.0f) - (make_float3 (1.0f) - material_9.specular_tint) * (material_9.albedo + _S554 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S530, _S529);
        float3  _S556 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - _S555 * make_float3 (_S550)), make_float3 (1.0f / (F32_max((_S553), (0.0000152587890625f)))));
        rebounce_0 = _S556;
    }
    else
    {
        rebounce_0 = _S529;
    }
    float _S557 = dot_0(h_1, v_5);
    float _S558 = (F32_abs((_S557)));
    bool _S559 = eta_i_2 > eta_o_1;
    float _S560 = _slang_select(_S559, _S528,1.0f);
    float _S561 = _slang_select(_S559, 1.0f,_S528);
    float _S562 = fresnel(_S558, _S560, _S561);
    float _S563 = eta_i_2 * eta_i_2;
    float _S564 = eta_o_1 * eta_o_1;
    bool _S565 = (_S563 * (1.0f - _S557 * _S557)) >= _S564;
    float3  _S566 = material_9.specular_tint * make_float3 (_S527);
    float3  _S567 = make_float3 (1.0f) - _S566;
    float _S568 = 1.0f - _S527;
    float3  _S569 = _S566 + _S567 * make_float3 (_S562 - _S527) / make_float3 (_S568);
    float3  _S570 = _slang_select(_S565, _S529,_S569);
    bool _S571 = (material_9.transmission) > 0.0f;
    bool _S572;
    if(_S571)
    {
        _S572 = !_S565;
    }
    else
    {
        _S572 = false;
    }
    float3  refracted_4;
    if(_S572)
    {
        float _S573 = eta_i_2 / eta_o_1;
        float3  _S574 = refract_0(in_dir_3, h_1, _S573);
        float3  _S575 = ((((_S574)) * make_float3(rnorm3df(((_S574)).x, ((_S574)).y, ((_S574)).z))));
        refracted_4 = _S575;
    }
    else
    {
        refracted_4 = _S530;
    }
    float _S576 = 1.0f - material_9.metallic;
    float _S577 = (1.0f - material_9.transmission) * _S576;
    bool _S578 = _S577 > 0.0f;
    float G1_l_2;
    if(_S578)
    {
        float _S579 = material_9.roughness;
        float _S580 = maskingG1(reflect_0(in_dir_3, h_1), n_i_4, 1.0f, _S579 * _S579, frame_3);
        G1_l_2 = _S580;
    }
    else
    {
        G1_l_2 = 0.0f;
    }
    HalfTerms_0 _S581 = HalfTerms_x24init_0(_S557, refracted_4, _S570, G1_l_2);
    CoatLayer_0 _S582 = CoatLayer_x24init_0(_S530, _S529, _S529);
    bool _S583 = (dot_0(coat_h_2, coat_h_2)) > 0.0f;
    CoatLayer_0 layer_0;
    if(_S583)
    {
        float _S584 = coatFresnel(in_dir_3, v_5, coat_h_2, coat_frame_3, eta_i_2, _S559);
        float _S585 = material_9.coat * _S584;
        float3  _S586 = material_9.coat_tint;
        float3  _S587 = _S586 * _S586;
        float3  _S588 = _slang_select(_S559, _S587,_S529);
        float3  _S589 = make_float3 (_S585) * _S588;
        float _S590 = 1.0f - _S584;
        bool _S591 = !_S559;
        float3  _S592 = _slang_select(_S591, coat_series_0,_S529);
        float3  _S593 = mix_0(_S529, make_float3 (_S590) * _S592, material_9.coat);
        float3  _S594 = mix_0(_S529, make_float3 (_S590) * material_9.coat_tint, material_9.coat);
        CoatLayer_0 _S595 = CoatLayer_x24init_0(_S589, _S593, _S594);
        layer_0 = _S595;
    }
    else
    {
        layer_0 = _S582;
    }
    float3  _S596 = scale_1 * layer_0.coat_0;
    float _S597 = rgb_to_greyscale(_S596);
    float3  F_metal_0;
    if(_S542)
    {
        float _S598 = (F32_min(((F32_abs((_S581.v_dot_h_0)))), (1.0f)));
        float _S599 = 1.0f - _S598;
        float _S600 = _S599 * _S599;
        float3  _S601 = make_float3 (1.0f) - material_9.albedo;
        float3  _S602 = material_9.albedo + _S601 * make_float3 (0.46266436576843262f);
        float3  _S603 = clamp_1(material_9.albedo + _S601 * make_float3 (_S600) * make_float3 (_S600) * make_float3 (_S599) - (make_float3 (1.0f) - material_9.specular_tint) * _S602 * make_float3 (_S598) * make_float3 (_S600) * make_float3 (_S600) * make_float3 (_S600) * make_float3 (17.65138435363769531f), _S530, _S529);
        F_metal_0 = _S603;
    }
    else
    {
        F_metal_0 = _S530;
    }
    float3  _S604 = mix_0(_S581.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
    CoatLayer_0 _S605 = layer_0;
    float3  F_1 = _S604 * scale_1 * layer_0.up_0;
    float _S606 = rgb_to_greyscale(F_1);
    float3  _S607 = make_float3 (_S577) * (make_float3 (1.0f) - _S581.F_dielectric_0 * make_float3 (_S581.G1_l_0)) * scale_1;
    float3  _S608 = _S607 * _S605.up_0;
    float _S609 = material_9.transmission * _S576;
    float3  _S610 = make_float3 (_S609) * (make_float3 (1.0f) - _S581.F_dielectric_0) * scale_1;
    CoatLayer_0 _S611 = layer_0;
    float3  _S612 = _S610 * layer_0.through_0;
    float _S613 = (F32_max((_S606), (0.0f)));
    float _S614 = rgb_to_greyscale(_S608);
    float _S615 = (F32_max((_S614), (0.0f)));
    float _S616 = rgb_to_greyscale(_S612);
    float _S617 = length_0(_S581.refracted_1);
    float _S618 = sign_0(_S617);
    float _S619 = (F32_max((_S616 * _S618), (0.0f)));
    float _S620 = _S613 + _S615 + _S619 + toon_component_0 + _S597;
    float _S621 = (F32_min((sheen_component_0), (1.0f)));
    bool _S622 = sheen_component_0 > 0.0f;
    if(_S622)
    {
        _S572 = !(_S620 > 0.0f);
    }
    else
    {
        _S572 = false;
    }
    float _S623 = _slang_select(_S572, 1.0f,_S621);
    float _S624 = (1.0f - _S623) / (F32_max((_S620), (0.0000152587890625f)));
    float _S625 = _S615 * _S624;
    float _S626 = _S613 * _S624;
    float _S627 = _S619 * _S624;
    Weights _S628 = Weights_x24init_0(_S581.v_dot_h_0, _S581.refracted_1, F_1, 1.0f, _S608, _S612, _S625, _S626, _S627, _S623, toon_component_0 * _S624, sheen_1, toon_1, _S596, _S597 * _S624, 0.0f);
    bool _S629 = any_1(ggx_n_0 != h_1);
    Weights leaving_0;
    if(_S629)
    {
        float _S630 = dot_0(ggx_n_0, v_5);
        float _S631 = (F32_abs((_S630)));
        float _S632 = _slang_select(_S559, _S528,1.0f);
        float _S633 = _slang_select(_S559, 1.0f,_S528);
        float _S634 = fresnel(_S631, _S632, _S633);
        bool _S635 = (_S563 * (1.0f - _S630 * _S630)) >= _S564;
        float3  _S636 = _S566 + _S567 * make_float3 (_S634 - _S527) / make_float3 (_S568);
        float3  _S637 = _slang_select(_S635, _S529,_S636);
        if(_S571)
        {
            _S572 = !_S635;
        }
        else
        {
            _S572 = false;
        }
        if(_S572)
        {
            float _S638 = eta_i_2 / eta_o_1;
            float3  _S639 = refract_0(in_dir_3, ggx_n_0, _S638);
            float3  _S640 = ((((_S639)) * make_float3(rnorm3df(((_S639)).x, ((_S639)).y, ((_S639)).z))));
            refracted_4 = _S640;
        }
        else
        {
            refracted_4 = _S530;
        }
        if(_S578)
        {
            float _S641 = material_9.roughness;
            float _S642 = maskingG1(reflect_0(in_dir_3, ggx_n_0), n_i_4, 1.0f, _S641 * _S641, frame_3);
            G1_l_2 = _S642;
        }
        else
        {
            G1_l_2 = 0.0f;
        }
        HalfTerms_0 _S643 = HalfTerms_x24init_0(_S630, refracted_4, _S637, G1_l_2);
        float _S644 = rgb_to_greyscale(_S596);
        if(_S542)
        {
            float _S645 = (F32_min(((F32_abs((_S643.v_dot_h_0)))), (1.0f)));
            float _S646 = 1.0f - _S645;
            float _S647 = _S646 * _S646;
            float3  _S648 = make_float3 (1.0f) - material_9.albedo;
            float3  _S649 = material_9.albedo + _S648 * make_float3 (0.46266436576843262f);
            float3  _S650 = clamp_1(material_9.albedo + _S648 * make_float3 (_S647) * make_float3 (_S647) * make_float3 (_S646) - (make_float3 (1.0f) - material_9.specular_tint) * _S649 * make_float3 (_S645) * make_float3 (_S647) * make_float3 (_S647) * make_float3 (_S647) * make_float3 (17.65138435363769531f), _S530, _S529);
            F_metal_0 = _S650;
        }
        else
        {
            F_metal_0 = _S530;
        }
        float3  _S651 = mix_0(_S643.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
        float3  F_2 = _S651 * scale_1 * _S605.up_0;
        float _S652 = rgb_to_greyscale(F_2);
        float3  _S653 = make_float3 (_S577) * (make_float3 (1.0f) - _S643.F_dielectric_0 * make_float3 (_S643.G1_l_0)) * scale_1 * _S605.up_0;
        float3  _S654 = make_float3 (_S609) * (make_float3 (1.0f) - _S643.F_dielectric_0) * scale_1 * _S611.through_0;
        float _S655 = (F32_max((_S652), (0.0f)));
        float _S656 = rgb_to_greyscale(_S653);
        float _S657 = (F32_max((_S656), (0.0f)));
        float _S658 = rgb_to_greyscale(_S654);
        float _S659 = sign_0(length_0(_S643.refracted_1));
        float _S660 = (F32_max((_S658 * _S659), (0.0f)));
        float _S661 = _S655 + _S657 + _S660 + toon_component_0 + _S644;
        if(_S622)
        {
            _S572 = !(_S661 > 0.0f);
        }
        else
        {
            _S572 = false;
        }
        float _S662 = _slang_select(_S572, 1.0f,_S621);
        float _S663 = (1.0f - _S662) / (F32_max((_S661), (0.0000152587890625f)));
        float _S664 = _S657 * _S663;
        float _S665 = _S655 * _S663;
        float _S666 = _S660 * _S663;
        Weights _S667 = Weights_x24init_0(_S643.v_dot_h_0, _S643.refracted_1, F_2, 1.0f, _S653, _S654, _S664, _S665, _S666, _S662, toon_component_0 * _S663, sheen_1, toon_1, _S596, _S644 * _S663, 0.0f);
        leaving_0 = _S667;
    }
    else
    {
        leaving_0 = _S628;
    }
    bool _S668 = any_1(coat_n_0 != coat_h_2);
    if(_S668)
    {
        _S572 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
    }
    else
    {
        _S572 = false;
    }
    Weights coated_0;
    if(_S572)
    {
        bool _S669 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
        if(_S669)
        {
            float _S670 = coatFresnel(in_dir_3, v_5, coat_n_0, coat_frame_3, eta_i_2, _S559);
            float _S671 = material_9.coat * _S670;
            float3  _S672 = material_9.coat_tint;
            float3  _S673 = _S672 * _S672;
            float3  _S674 = _slang_select(_S559, _S673,_S529);
            float3  _S675 = make_float3 (_S671) * _S674;
            float _S676 = 1.0f - _S670;
            bool _S677 = !_S559;
            float3  _S678 = _slang_select(_S677, coat_series_0,_S529);
            float3  _S679 = mix_0(_S529, make_float3 (_S676) * _S678, material_9.coat);
            float3  _S680 = mix_0(_S529, make_float3 (_S676) * material_9.coat_tint, material_9.coat);
            CoatLayer_0 _S681 = CoatLayer_x24init_0(_S675, _S679, _S680);
            layer_0 = _S681;
        }
        else
        {
            layer_0 = _S582;
        }
        float3  _S682 = scale_1 * layer_0.coat_0;
        float _S683 = rgb_to_greyscale(_S682);
        if(_S542)
        {
            float _S684 = (F32_min(((F32_abs((_S581.v_dot_h_0)))), (1.0f)));
            float _S685 = 1.0f - _S684;
            float _S686 = _S685 * _S685;
            float3  _S687 = make_float3 (1.0f) - material_9.albedo;
            float3  _S688 = material_9.albedo + _S687 * make_float3 (0.46266436576843262f);
            float3  _S689 = clamp_1(material_9.albedo + _S687 * make_float3 (_S686) * make_float3 (_S686) * make_float3 (_S685) - (make_float3 (1.0f) - material_9.specular_tint) * _S688 * make_float3 (_S684) * make_float3 (_S686) * make_float3 (_S686) * make_float3 (_S686) * make_float3 (17.65138435363769531f), _S530, _S529);
            F_metal_0 = _S689;
        }
        else
        {
            F_metal_0 = _S530;
        }
        float3  _S690 = mix_0(_S581.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
        CoatLayer_0 _S691 = layer_0;
        float3  F_3 = _S690 * scale_1 * layer_0.up_0;
        float _S692 = rgb_to_greyscale(F_3);
        float3  _S693 = _S607 * _S691.up_0;
        float3  _S694 = _S610 * layer_0.through_0;
        float _S695 = (F32_max((_S692), (0.0f)));
        float _S696 = rgb_to_greyscale(_S693);
        float _S697 = (F32_max((_S696), (0.0f)));
        float _S698 = rgb_to_greyscale(_S694);
        float _S699 = sign_0(_S617);
        float _S700 = (F32_max((_S698 * _S699), (0.0f)));
        float _S701 = _S695 + _S697 + _S700 + toon_component_0 + _S683;
        if(_S622)
        {
            _S572 = !(_S701 > 0.0f);
        }
        else
        {
            _S572 = false;
        }
        float _S702 = _slang_select(_S572, 1.0f,_S621);
        float _S703 = (1.0f - _S702) / (F32_max((_S701), (0.0000152587890625f)));
        float _S704 = _S697 * _S703;
        float _S705 = _S695 * _S703;
        float _S706 = _S700 * _S703;
        Weights _S707 = Weights_x24init_0(_S581.v_dot_h_0, _S581.refracted_1, F_3, 1.0f, _S693, _S694, _S704, _S705, _S706, _S702, toon_component_0 * _S703, sheen_1, toon_1, _S682, _S683 * _S703, 0.0f);
        coated_0 = _S707;
    }
    else
    {
        coated_0 = _S628;
    }
    float _S708 = translucentShare(material_9);
    return Weights_x24init_0(leaving_0.v_dot_h, leaving_0.refracted, leaving_0.F, leaving_0.reflect_weight, _S628.diffuse_weight, leaving_0.refract_weight, _S628.p_diffuse, leaving_0.p_reflect, leaving_0.p_refract, _S628.p_sheen_velvet, _S628.p_toon, sheen_1, toon_1, coated_0.coat, coated_0.p_coat, _S708);
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_10, Weights w_2)
{
    float _S709 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S710 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S711 = 1.0f - w_2.translucent_share;
    bool _S712 = n_i_dot_l_0 < 0.0f;
    float _S713 = _slang_select(_S712, w_2.translucent_share,_S711);
    float _S714 = _S710 * _S713;
    bool _S715 = (w_2.translucent_share) > 0.0f;
    float _S716 = _slang_select(_S715, _S714,_S709);
    bool _S717 = n_i_dot_v_0 > 0.0f;
    float _S718 = _slang_select(_S717, _S716,0.0f);
    return _S718;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_1, float3  n_i_5, BSDFMaterial material_11, Weights w_3)
{
    bool _S719 = (dot_0(n_i_5, l_1)) < 0.0f;
    float3  _S720 = _slang_select(_S719, material_11.translucent,material_11.albedo);
    float _S721 = 1.0f - w_3.translucent_share;
    float _S722 = _slang_select(_S719, w_3.translucent_share,_S721);
    float3  _S723 = _S720 / make_float3 (_S722);
    bool _S724 = (w_3.translucent_share) > 0.0f;
    float3  _S725 = _slang_select(_S724, _S723,material_11.albedo);
    return w_3.diffuse_weight * _S725 / make_float3 (w_3.p_diffuse);
}

__device__ float anisotropicD(float3  h_2, float2  alphas_3)
{
    float _S726 = alphas_3.x;
    float _S727 = h_2.x / _S726;
    float _S728 = alphas_3.y;
    float _S729 = h_2.y / _S728;
    float _S730 = h_2.z;
    float _S731 = _S727 * _S727 + _S729 * _S729 + _S730 * _S730;
    return 1.0f / (F32_max((3.14159274101257324f * _S726 * _S728 * _S731 * _S731), (1.17549435082228751e-38f)));
}

__device__ float trowbridgeReitz(float alpha_5, float n_dot_h_0)
{
    float _S732 = alpha_5 * alpha_5;
    float _S733 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S732 * n_dot_h_0 * n_dot_h_0;
    return _S732 / (F32_max((3.14159274101257324f * _S733 * _S733), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_6, float3  h_3, float3  n_i_6, float n_i_dot_v_1, float alpha_6, AnisotropicFrame frame_4, float v_dot_h_3)
{
    float _S734 = dot_0(n_i_6, h_3);
    bool _S735 = (frame_4.alphas.x) > 0.0f;
    bool _S736;
    if(_S735)
    {
        float3  _S737 = anisotropicLocal(v_6, frame_4.tangent, n_i_6);
        float _S738 = anisotropicG1(_S737, frame_4.alphas);
        float3  _S739 = anisotropicLocal(h_3, frame_4.tangent, n_i_6);
        float _S740 = anisotropicD(_S739, frame_4.alphas);
        float _S741 = _S738 * _S740;
        float _S742 = _S741 * v_dot_h_3 / n_i_dot_v_1;
        bool _S743 = v_dot_h_3 > 0.0f;
        if(_S743)
        {
            _S736 = _S734 > 0.0f;
        }
        else
        {
            _S736 = false;
        }
        if(_S736)
        {
            _S736 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S736 = false;
        }
        float _S744 = _slang_select(_S736, _S742,0.0f);
        return _S744;
    }
    float _S745 = smithG1(alpha_6, n_i_dot_v_1);
    float _S746 = _S745 * v_dot_h_3;
    float _S747 = trowbridgeReitz(alpha_6, _S734);
    float _S748 = _S746 * _S747 / n_i_dot_v_1;
    bool _S749 = alpha_6 > 0.0f;
    if(_S749)
    {
        _S736 = v_dot_h_3 > 0.0f;
    }
    else
    {
        _S736 = false;
    }
    if(_S736)
    {
        _S736 = _S734 > 0.0f;
    }
    else
    {
        _S736 = false;
    }
    if(_S736)
    {
        _S736 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S736 = false;
    }
    float _S750 = _slang_select(_S736, _S748,0.0f);
    return _S750;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_0, Weights w_4, float eta_i_3, float eta_o_2)
{
    float _S751 = eta_i_3 * w_4.v_dot_h + eta_o_2 * l_dot_h_0;
    float _S752 = w_4.p_refract * pdf_h_0 * eta_o_2 * eta_o_2 * (F32_abs((l_dot_h_0))) / (_S751 * _S751);
    bool _S753 = eta_i_3 != eta_o_2;
    bool _S754;
    if(_S753)
    {
        _S754 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S754 = false;
    }
    float _S755 = _slang_select(_S754, _S752,0.0f);
    return _S755;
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

__device__ __forceinline__ float3  refractBSDF(float G1_l_3, BSDFMaterial material_12, Weights w_5)
{
    bool _S756 = (material_12.ior) == 1.0f;
    float _S757 = _slang_select(_S756, 1.0f,G1_l_3);
    return w_5.refract_weight * make_float3 (_S757) * sqrt_0(material_12.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_1, Weights w_6)
{
    float _S758 = w_6.p_reflect * pdf_h_1 / (4.0f * w_6.v_dot_h);
    bool _S759 = pdf_h_1 > 0.0f;
    float _S760 = _slang_select(_S759, _S758,0.0f);
    return _S760;
}

__device__ __forceinline__ float3  reflectBSDF(float G1_l_4, Weights w_7)
{
    float3  _S761 = make_float3 (0.0f);
    float3  _S762 = make_float3 (w_7.reflect_weight * G1_l_4) * w_7.F / make_float3 (w_7.p_reflect);
    bool _S763 = (w_7.p_reflect) > 0.0f;
    float3  _S764 = _slang_select(_S763, _S762,_S761);
    return _S764;
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_8)
{
    float _S765 = w_8.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S766 = n_i_dot_l_1 > 0.0f;
    bool _S767;
    if(_S766)
    {
        _S767 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S767 = false;
    }
    float _S768 = _slang_select(_S767, _S765,0.0f);
    return _S768;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_7, float3  h_4, float3  n_i_7, BSDFMaterial material_13, Weights w_9)
{
    float _S769 = dot_0(n_i_7, h_4);
    float _S770 = (F32_max((dot_0(n_i_7, l_2)), (0.0f)));
    float _S771 = (F32_max((dot_0(n_i_7, v_7)), (0.0f)));
    bool _S772 = (material_13.velvet) > 0.0f;
    float f_1;
    if(_S772)
    {
        float _S773 = (F32_max((material_13.sheen_roughness), (0.00999999977648258f)));
        float _S774 = _S773 * _S773;
        float _S775 = (F32_max((1.0f - _S769 * _S769), (0.0000152587890625f)));
        float _S776 = (F32_exp((- _S769 * _S769 / (_S775 * _S774)))) / (3.14159274101257324f * _S774 * _S775 * _S775) * (F32_min((1.0f), (2.0f * _S769 * (F32_min((_S770), (_S771))) / (F32_max(((F32_abs((dot_0(h_4, v_7))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S770 * _S771), (0.0000152587890625f)));
        f_1 = _S776;
    }
    else
    {
        float _S777 = 1.0f / (F32_max((material_13.sheen_roughness), (0.05000000074505806f)));
        float _S778 = (2.0f + _S777) * (F32_pow(((F32_max((1.0f - _S769 * _S769), (0.0f)))), (0.5f * _S777))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S770 + _S771 - _S770 * _S771)), (0.0000152587890625f)));
        f_1 = _S778;
    }
    return w_9.sheen * make_float3 (f_1 * _S770 * 2.0f * 3.14159274101257324f / w_9.p_sheen_velvet);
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
    float _S779 = (F32_max((1.0f - (t_5 - a_4) / (F32_max((s_0), (0.0000152587890625f)))), (0.0f)));
    bool _S780 = t_5 < a_4;
    float _S781 = _slang_select(_S780, 1.0f,_S779);
    return _S781;
}

__device__ __forceinline__ float toonIntegral(float t_6, float a_5, float s_1, bool glossy_0)
{
    float _S782 = (F32_min((t_6), (a_5)));
    float _S783 = (F32_sin((_S782)));
    float _S784 = _S783 * _S783 / 2.0f;
    float _S785 = 1.0f - (F32_cos((_S782)));
    float _S786 = _slang_select(glossy_0, _S785,_S784);
    bool _S787 = t_6 > a_5;
    bool _S788;
    if(_S787)
    {
        _S788 = s_1 > 0.0f;
    }
    else
    {
        _S788 = false;
    }
    float integral_0;
    if(_S788)
    {
        if(glossy_0)
        {
            float _S789 = (F32_cos((a_5)));
            float _S790 = (F32_cos((t_6)));
            float integral_1 = _S786 + ((1.0f + a_5 / s_1) * (_S789 - _S790) - ((F32_sin((t_6))) - t_6 * _S790 - ((F32_sin((a_5))) - a_5 * _S789)) / s_1);
            integral_0 = integral_1;
        }
        else
        {
            float _S791 = 2.0f * a_5;
            float _S792 = (F32_cos((_S791)));
            float _S793 = 2.0f * t_6;
            float _S794 = (F32_cos((_S793)));
            float integral_2 = _S786 + ((1.0f + a_5 / s_1) * (_S792 - _S794) / 4.0f - ((F32_sin((_S793))) / 8.0f - t_6 * _S794 / 4.0f - ((F32_sin((_S791))) / 8.0f - a_5 * _S792 / 4.0f)) / s_1);
            integral_0 = integral_2;
        }
    }
    else
    {
        integral_0 = _S786;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_6, float s_2, float b_1, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S795;
    (&_S795)->glossy = glossy_1;
    (&_S795)->a = a_6;
    (&_S795)->s = s_2;
    (&_S795)->b = b_1;
    (&_S795)->norm = norm_0;
    (&_S795)->view = view_0;
    (&_S795)->axis = axis_0;
    return _S795;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_8, float3  n_i_8, BSDFMaterial material_14)
{
    float _S796 = material_14.toon.x;
    bool _S797 = _S796 < 0.0f;
    float _S798 = clamp_0(material_14.toon.y / _S796, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S799 = clamp_0(material_14.toon.z / _S796, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S800 = (F32_min((_S798 + _S799), (1.57079637050628662f)));
    float _S801 = dot_0(n_i_8, v_8);
    float _S802 = toonP((F32_acos(((F32_min((_S801), (1.0f)))))), _S798, _S799);
    float3  axis_1;
    if(_S797)
    {
        float3  _S803 = make_float3 (2.0f * _S801) * n_i_8 - v_8;
        float3  _S804 = ((((_S803)) * make_float3(rnorm3df(((_S803)).x, ((_S803)).y, ((_S803)).z))));
        axis_1 = _S804;
    }
    else
    {
        axis_1 = n_i_8;
    }
    float _S805 = toonIntegral(_S800, _S798, _S799, _S797);
    return ToonProfile_x24init_0(_S797, _S798, _S799, _S800, 6.28318548202514648f * _S805, _S802, axis_1);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_9, ToonProfile profile_1, Weights w_10)
{
    float _S806 = dot_0(n_i_9, l_3);
    float _S807 = dot_0(l_3, profile_1.axis);
    float _S808 = _slang_select(profile_1.glossy, _S807,_S806);
    float _S809 = (F32_acos((clamp_0(_S808, -1.0f, 1.0f))));
    float _S810 = toonP(_S809, profile_1.a, profile_1.s);
    float _S811 = w_10.p_toon * _S810;
    float _S812 = _slang_select(profile_1.glossy, 1.0f,_S806);
    float _S813 = _S811 * _S812 / profile_1.norm;
    bool _S814;
    if(profile_1.glossy)
    {
        _S814 = true;
    }
    else
    {
        _S814 = _S806 > 0.0f;
    }
    float _S815 = _slang_select(_S814, _S813,0.0f);
    return _S815;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_10, ToonProfile profile_2, Weights w_11)
{
    float _S816 = (F32_max((dot_0(n_i_10, l_4)), (0.0f)));
    float _S817 = _slang_select(profile_2.glossy, _S816,profile_2.view);
    return w_11.toon * make_float3 (_S817) / make_float3 (w_11.p_toon);
}

__device__ __forceinline__ float coatPDF(float3  v_9, float3  coat_h_3, CoatFrame coat_frame_4, Weights w_12)
{
    bool _S818 = !((coat_frame_4.alpha) > 0.0f);
    if(_S818)
    {
        return 0.0f;
    }
    float _S819 = dot_0(coat_frame_4.normal, v_9);
    float _S820 = smithG1(coat_frame_4.alpha, _S819);
    float _S821 = trowbridgeReitz(coat_frame_4.alpha, dot_0(coat_frame_4.normal, coat_h_3));
    return w_12.p_coat * (_S820 * _S821 / (4.0f * _S819));
}

__device__ __forceinline__ float3  coatBSDF(Weights w_13)
{
    return w_13.coat / make_float3 (w_13.p_coat);
}

__device__ __forceinline__ void BSDF(float3  in_dir_4, float3  out_dir_1, float3  n_7, BSDFMaterial material_15, float eta_i_4, float eta_o_3, bool refracted_5, Facets facets_0, FixedArray<float3 , 6>  * throughputs_0, FixedArray<float, 6>  * pdfs_0)
{
    float3  _S822 = negate_0(in_dir_4);
    float _S823 = dot_0(n_7, _S822);
    float _S824 = sign_0(_S823);
    float3  _S825 = n_7 * make_float3 (_S824);
    float _S826 = dot_0(_S825, out_dir_1);
    float _S827 = material_15.roughness;
    float _S828 = _S827 * _S827;
    AnisotropicFrame _S829 = anisotropicFrame(material_15, _S825);
    SheenProfile _S830 = sheenProfile(_S822, _S825, material_15);
    CoatFrame _S831 = coatFrame(material_15, _S825);
    float3  _S832 = coatSeries(_S831, material_15);
    float _S833 = rgb_to_greyscale(material_15.translucent);
    bool _S834 = _S833 > 0.0f;
    bool _S835 = (dot_0(n_7, out_dir_1) * _S823) < 0.0f;
    bool _S836 = (F32_abs((material_15.toon.x))) > 0.0f;
    float3  _S837 = facets_0.coat_h;
    bool _S838 = (dot_0(_S837, _S837)) > 0.0f;
    bool _S839;
    if(_S834)
    {
        _S839 = _S835;
    }
    else
    {
        _S839 = false;
    }
    bool _S840 = _S839 == refracted_5;
    bool _S841 = !refracted_5;
    if(_S841)
    {
        _S839 = _S836;
    }
    else
    {
        _S839 = false;
    }
    bool _S842;
    if(_S841)
    {
        _S842 = _S838;
    }
    else
    {
        _S842 = false;
    }
    float3  _S843 = make_float3 (0.0f);
    float3  ggx_n_1;
    if(refracted_5)
    {
        float3  _S844 = negate_0(make_float3 (eta_i_4) * _S822 + make_float3 (eta_o_3) * out_dir_1);
        float3  _S845 = ((((_S844)) * make_float3(rnorm3df(((_S844)).x, ((_S844)).y, ((_S844)).z))));
        float _S846 = sign_0(dot_0(_S845, _S825));
        float3  _S847 = _S845 * make_float3 (_S846);
        ggx_n_1 = _S847;
    }
    else
    {
        float3  _S848 = reflectedHalf(in_dir_4, out_dir_1);
        ggx_n_1 = _S848;
    }
    float3  _S849 = _slang_select(_S842, ggx_n_1,_S843);
    Weights _S850 = lobeWeights(in_dir_4, _S822, _S825, facets_0.h, facets_0.coat_h, ggx_n_1, _S849, _S829, _S830, _S831, _S832, material_15, eta_i_4, eta_o_3);
    FixedArray<float3 , 6>  _S851 = { { _S843, _S843, _S843, _S843, _S843, _S843 } };
    (*throughputs_0)[int(0)] = _S843;
    (*throughputs_0)[int(1)] = _S843;
    (*throughputs_0)[int(2)] = _S843;
    (*throughputs_0)[int(3)] = _S843;
    (*throughputs_0)[int(4)] = _S843;
    (*throughputs_0)[int(5)] = _S843;
    FixedArray<float, 6>  _S852 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
    (*pdfs_0)[int(0)] = 0.0f;
    (*pdfs_0)[int(1)] = 0.0f;
    (*pdfs_0)[int(2)] = 0.0f;
    (*pdfs_0)[int(3)] = 0.0f;
    (*pdfs_0)[int(4)] = 0.0f;
    (*pdfs_0)[int(5)] = 0.0f;
    bool _S853;
    if(_S840)
    {
        _S853 = (_S850.p_diffuse) > 0.0f;
    }
    else
    {
        _S853 = false;
    }
    if(_S853)
    {
        float _S854 = diffusePDF(_S826, (F32_abs((_S823))), material_15, _S850);
        (*pdfs_0)[int(0)] = _S854;
        float3  _S855 = diffuseBSDF(out_dir_1, _S825, material_15, _S850);
        (*throughputs_0)[int(0)] = _S855;
    }
    float _S856 = _slang_select(refracted_5, _S850.p_refract,_S850.p_reflect);
    bool _S857 = _S856 > 0.0f;
    if(_S857)
    {
        float _S858 = vndfPDF(_S822, ggx_n_1, _S825, (F32_abs((_S823))), _S828, _S829, _S850.v_dot_h);
        if(refracted_5)
        {
            float _S859 = refractPDF(dot_0(out_dir_1, ggx_n_1), _S858, _S850, eta_i_4, eta_o_3);
            (*pdfs_0)[int(1)] = _S859;
            float _S860 = maskingG1(out_dir_1, _S825, -1.0f, _S828, _S829);
            float3  _S861 = refractBSDF(_S860, material_15, _S850);
            (*throughputs_0)[int(1)] = _S861;
        }
        else
        {
            float _S862 = reflectPDF(_S858, _S850);
            (*pdfs_0)[int(2)] = _S862;
            float _S863 = maskingG1(out_dir_1, _S825, 1.0f, _S828, _S829);
            float3  _S864 = reflectBSDF(_S863, _S850);
            (*throughputs_0)[int(2)] = _S864;
        }
    }
    if(_S841)
    {
        _S853 = (_S850.p_sheen_velvet) > 0.0f;
    }
    else
    {
        _S853 = false;
    }
    if(_S853)
    {
        float _S865 = sheenVelvetPDF(_S826, (F32_abs((_S823))), _S850);
        (*pdfs_0)[int(3)] = _S865;
        float3  _S866 = sheenVelvetBSDF(out_dir_1, _S822, ggx_n_1, _S825, material_15, _S850);
        (*throughputs_0)[int(3)] = _S866;
    }
    if(_S839)
    {
        _S839 = (_S850.p_toon) > 0.0f;
    }
    else
    {
        _S839 = false;
    }
    if(_S839)
    {
        ToonProfile _S867 = toonProfile(_S822, _S825, material_15);
        float _S868 = toonPDF(out_dir_1, _S825, _S867, _S850);
        (*pdfs_0)[int(4)] = _S868;
        float3  _S869 = toonBSDF(out_dir_1, _S825, _S867, _S850);
        (*throughputs_0)[int(4)] = _S869;
    }
    if(_S842)
    {
        _S839 = (_S850.p_coat) > 0.0f;
    }
    else
    {
        _S839 = false;
    }
    if(_S839)
    {
        float _S870 = coatPDF(_S822, _S849, _S831, _S850);
        (*pdfs_0)[int(5)] = _S870;
        float3  _S871 = coatBSDF(_S850);
        (*throughputs_0)[int(5)] = _S871;
    }
    return;
}

__device__ uint droppedLobes(uint mask_0, BSDFMaterial material_16)
{
    uint _S872 = mask_0 & 4294967293U;
    bool _S873 = (material_16.ior) == 1.0f;
    uint _S874 = _slang_select(_S873, _S872,mask_0);
    return _S874;
}

static __device__ __noinline__ float3  skyColor_0(float3  dir_7, FixedArray<float3 , 6>  * terms_0, FixedArray<float, 6>  * pdfs_1, uint depth_1)
{
    float3  _S875 = make_float3 (0.0f);
    bool shaded_0 = false;
    float3  world_1 = _S875;
    uint i_11 = 0U;
    float3  color_1 = _S875;
    for(;;)
    {
        if(i_11 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S876 = ((*pdfs_1)[i_11]) > 0.0f;
        if(_S876)
        {
            bool _S877 = (fcptWorldReadsPath());
            bool _S878;
            if(_S877)
            {
                _S878 = true;
            }
            else
            {
                _S878 = !shaded_0;
            }
            bool shaded_1;
            float3  world_2;
            if(_S878)
            {
                bool _S879 = i_11 == 5U;
                uint _S880 = _slang_select(_S879, 5U,i_11);
                bool _S881 = i_11 == 4U;
                uint _S882 = _slang_select(_S881, 6U,_S880);
                bool _S883 = i_11 == 3U;
                uint _S884 = _slang_select(_S883, 4U,_S882);
                float3  _S885 = (fcptEnvMapSample((dir_7), (depth_1), (_S884)));
                world_2 = _S885;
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

static __device__ __noinline__ float3  closuresSky_0(float3  in_dir_5, float3  dir_8, float3  smooth_n_2, float3  geometry_n_1, uint offset_0, uint count_1, float wavelength_3, float blur_1, uint mask_1, float eta_i_5, float eta_o_4, bool is_inside_2, uint random_state_6, float pdf_1, uint depth_2)
{
    float3  _S886;
    uint i_13;
    float density_0;
    FixedArray<float3 , 6>  terms_1;
    FixedArray<float, 6>  pdfs_2;
    bool _S887 = wrongSide_0(is_inside_2, false, dir_8, geometry_n_1);
    for(;;)
    {
        float3  _S888 = make_float3 (0.0f);
        _S886 = _S888;
        FixedArray<float3 , 6>  _S889 = { { _S888, _S888, _S888, _S888, _S888, _S888 } };
        terms_1[int(0)] = _S888;
        terms_1[int(1)] = _S888;
        terms_1[int(2)] = _S888;
        terms_1[int(3)] = _S888;
        terms_1[int(4)] = _S888;
        terms_1[int(5)] = _S888;
        FixedArray<float, 6>  _S890 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S891 = (fkClosureWeight((offset_0), (k_1)));
            float total_1 = total_0 + _S891;
            uint k_2 = k_1 + 1U;
            k_1 = k_2;
            total_0 = total_1;
        }
        bool _S892 = !(total_0 > 0.0f);
        if(_S892)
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
            BSDFMaterial _S893 = (fkClosureMaterial((offset_0), (k_1)));
            BSDFMaterial _S894 = pathMaterial(_S893, wavelength_3);
            BSDFMaterial _S895 = blurred(_S894, blur_1);
            Facets _S896 = drawFacets(in_dir_5, smooth_n_2, _S895, random_state_6);
            FixedArray<float3 , 6>  throughputs_1;
            FixedArray<float, 6>  lp_0;
            BSDF(in_dir_5, dir_8, smooth_n_2, _S895, eta_i_5, eta_o_4, _S887, _S896, &throughputs_1, &lp_0);
            float _S897 = (fkClosureWeight((offset_0), (k_1)));
            uint _S898 = droppedLobes(mask_1, _S895);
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
                bool _S899 = (lp_0[i_13]) > 0.0f;
                if(_S899)
                {
                    float3  _S900 = make_float3 (_S897) * throughputs_1[i_13] * make_float3 (lp_0[i_13]);
                    bool _S901 = ((_S898 >> i_13) & 1U) == 1U;
                    float3  _S902 = _slang_select(_S901, _S888,_S900);
                    float3  _S903 = terms_1[i_13] + _S902;
                    terms_1[i_13] = _S903;
                    float _S904 = _S897 / total_0 * lp_0[i_13];
                    float _S905 = pdfs_2[i_13] + _S904;
                    pdfs_2[i_13] = _S905;
                    float density_2 = density_0 + _S904;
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
    float3  f_2 = _S886;
    for(;;)
    {
        if(i_13 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S906 = (pdfs_2[i_13]) > 0.0f;
        if(_S906)
        {
            float3  _S907 = terms_1[i_13] / make_float3 (density_0 + pdf_1);
            terms_1[i_13] = _S907;
            float3  f_3 = f_2 + terms_1[i_13];
            f_2 = f_3;
        }
        uint i_15 = i_13 + 1U;
        i_13 = i_15;
    }
    bool _S908 = (fcptWorldReadsPath());
    bool _S909;
    if(_S908)
    {
        _S909 = !all_1(f_2 == _S886);
    }
    else
    {
        _S909 = false;
    }
    if(_S909)
    {
        FixedArray<float3 , 6>  _S910 = terms_1;
        FixedArray<float, 6>  _S911 = pdfs_2;
        float3  _S912 = skyColor_0(dir_8, &_S910, &_S911, depth_2);
        return _S912;
    }
    return f_2;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_6, float3  dir_9, FKSurface * surface_1, BSDFMaterial * material_17, float2  eta_1, bool is_inside_3, Facets * facets_1, float pdf_2, uint mask_2, FixedArray<float3 , 6>  * terms_2, FixedArray<float, 6>  * pdfs_3)
{
    bool _S913 = wrongSide_0(is_inside_3, false, dir_9, surface_1->geometry_n);
    BSDF(in_dir_6, dir_9, surface_1->smooth_n, *material_17, eta_1.x, eta_1.y, _S913, *facets_1, terms_2, pdfs_3);
    float3  _S914 = make_float3 (0.0f);
    uint _S915 = droppedLobes(mask_2, *material_17);
    uint i_16 = 0U;
    float3  f_4 = _S914;
    for(;;)
    {
        if(i_16 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S916 = ((*pdfs_3)[i_16]) > 0.0f;
        if(_S916)
        {
            float3  _S917 = (*terms_2)[i_16] * make_float3 ((*pdfs_3)[i_16]) / make_float3 ((*pdfs_3)[i_16] + pdf_2);
            bool _S918 = ((_S915 >> i_16) & 1U) == 1U;
            float3  _S919 = _slang_select(_S918, _S914,_S917);
            (*terms_2)[i_16] = _S919;
            float3  f_5 = f_4 + (*terms_2)[i_16];
            f_4 = f_5;
        }
        uint i_17 = i_16 + 1U;
        i_16 = i_17;
    }
    return f_4;
}

static __device__ __forceinline__ SkySample sampleSky_0(FKRay * ray_0, FKSurface * surface_2, float wavelength_4, float blur_2, uint mask_3, float2  eta_2, bool is_inside_4, uint init_random_state_0, Facets * facets_2, ShadowContext * context_2)
{
    uint2  _S920 = (fcptEnvironmentCdfSize());
    uint2  _S921 = make_uint2 (1U, 0U);
    uint2  _S922 = _S920 - _S921;
    float2  _S923 = drawPair(init_random_state_0, 6U);
    float2  _S924 = drawPair(init_random_state_0, 7U);
    uint _S925 = _S922.x;
    uint _S926 = searchCDF_0(make_uint2 (_S925, 0U), make_uint2 (0U, 1U), _S922.y, _S923.x);
    uint _S927 = searchCDF_0(make_uint2 (0U, _S926), _S921, _S925, _S923.y);
    float2  _S928 = make_float2 ((float)_S922.x, (float)_S922.y);
    float2  _S929 = (make_float2 (float(_S927), float(_S926)) + _S924) / _S928 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S930 = _S929.y;
    float _S931 = (F32_sin((_S930)));
    float _S932 = _S929.x;
    float3  _S933 = skyFrame_0(make_float3 (_S931 * (F32_cos((_S932))), (F32_cos((_S930))), _S931 * (F32_sin((_S932)))));
    float _S934 = environmentPdf_0(_S933);
    bool _S935 = !(_S934 > 0.0f);
    if(_S935)
    {
        float3  _S936 = make_float3 (0.0f);
        return SkySample_x24init_0(_S933, _S936, _S936, init_random_state_0);
    }
    uint _S937 = surface_2->closure_count;
    bool _S938 = (surface_2->closure_count) >= 2U;
    float3  seen_0;
    if(_S938)
    {
        float3  _S939 = closuresSky_0(ray_0->unit_direction, _S933, surface_2->smooth_n, surface_2->geometry_n, surface_2->closure_offset, _S937, wavelength_4, blur_2, mask_3, eta_2.x, eta_2.y, is_inside_4, surface_2->random_state, _S934, context_2->depth + 1U);
        seen_0 = _S939;
    }
    else
    {
        BSDFMaterial _S940 = pathMaterial(surface_2->material, wavelength_4);
        BSDFMaterial _S941 = _S940;
        FixedArray<float3 , 6>  terms_3;
        FixedArray<float, 6>  pdfs_4;
        float3  _S942 = skyLobes_0(ray_0->unit_direction, _S933, surface_2, &_S941, eta_2, is_inside_4, facets_2, _S934, mask_3, &terms_3, &pdfs_4);
        bool _S943 = (fcptWorldReadsPath());
        bool _S944;
        if(_S943)
        {
            _S944 = !all_1(_S942 == make_float3 (0.0f));
        }
        else
        {
            _S944 = false;
        }
        if(_S944)
        {
            uint _S945 = context_2->depth + 1U;
            FixedArray<float3 , 6>  _S946 = terms_3;
            FixedArray<float, 6>  _S947 = pdfs_4;
            float3  _S948 = skyColor_0(_S933, &_S946, &_S947, _S945);
            seen_0 = _S948;
        }
        else
        {
            seen_0 = _S942;
        }
    }
    float3  _S949 = make_float3 (0.0f);
    bool _S950 = all_1(seen_0 == _S949);
    if(_S950)
    {
        return SkySample_x24init_0(_S933, _S949, _S949, init_random_state_0);
    }
    float3  _S951 = skyRadiance_0(ray_0->origin, surface_2, is_inside_4, _S933, context_2, init_random_state_0);
    return SkySample_x24init_0(_S933, _S951, seen_0 * _S951, init_random_state_0);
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

static __device__ float3  hairLight_0(FKSurface * surface_3, float3  in_dir_7, TreeSample * light_1, bool competing_0)
{
    SampleBSDF _S952 = (fcptConnectHair((surface_3->hair), ((&surface_3->material)->albedo), ((&surface_3->material)->specular_tint), (in_dir_7), (light_1->dir)));
    float3  _S953 = _S952.throughput * make_float3 (_S952.pdf);
    float _S954 = light_1->density;
    float _S955 = 1.0f + _S952.pdf * _S952.pdf / (light_1->density * light_1->density);
    bool _S956;
    if(competing_0)
    {
        _S956 = _S954 > 0.0f;
    }
    else
    {
        _S956 = false;
    }
    float _S957 = _slang_select(_S956, _S955,1.0f);
    return _S953 / make_float3 (_S957) * light_1->radiance;
}

__device__ __noinline__ Random draw(uint address_2, uint variable_2)
{
    uint _S958 = noiseTexel_0(address_2, variable_2);
    bool _S959 = (variable_2 & 2147483648U) != 0U;
    bool _S960 = _S958 == 4294967295U;
    if(_S960)
    {
        uint _S961 = stream(address_2, variable_2 & 2147483647U);
        Random _S962 = pcg(_S961);
        if(_S959)
        {
            Random _S963 = pcg(_S962.state);
            return Random_x24init_0(address_2, _S963.value);
        }
        return Random_x24init_0(address_2, _S962.value);
    }
    uint _S964 = _slang_select(_S959, 16U,0U);
    float _S965 = noiseValue_0(_S958 >> _S964);
    return Random_x24init_0(address_2, _S965);
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_10, float3  radiance_1, float density_3, uint random_state_7)
{
    TreeSample _S966;
    (&_S966)->dir = dir_10;
    (&_S966)->radiance = radiance_1;
    (&_S966)->density = density_3;
    (&_S966)->random_state = random_state_7;
    return _S966;
}

__device__ uint pickChild(LightNode first_2, LightNode second_1, float3  p_13, float3  normal_4, float * pick_0, float * probability_3)
{
    float _S967 = importance(first_2, p_13, normal_4);
    float _S968 = importance(second_1, p_13, normal_4);
    float2  _S969 = make_float2 (_S967, _S968);
    bool _S970 = _S967 == 0.0f;
    bool _S971;
    if(_S970)
    {
        _S971 = _S968 == 0.0f;
    }
    else
    {
        _S971 = false;
    }
    if(_S971)
    {
        return 2U;
    }
    float _S972 = _S967 + _S968;
    bool _S973 = _S968 > 0.0f;
    if(_S973)
    {
        _S971 = (*pick_0 * _S972) >= _S967;
    }
    else
    {
        _S971 = false;
    }
    uint _S974 = uint(_S971);
    float _S975 = (F32_min(((*pick_0 * _S972 - float(_S974) * _S967) / _slang_vector_get_element(_S969, _S974)), (0.99999994039535522f)));
    *pick_0 = _S975;
    float _S976 = *probability_3 * (_slang_vector_get_element(_S969, _S974) / _S972);
    *probability_3 = _S976;
    return _S974;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_14, float u1_0, float u2_0)
{
    float3  _S977 = center_1 - p_14;
    float _S978 = radius_1 * radius_1 / dot_0(_S977, _S977);
    float _S979 = u1_0 * _S978 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S978), (0.0f)))))));
    float _S980 = 2.0f * u1_0;
    bool _S981 = _S978 >= 1.0f;
    float _S982 = _slang_select(_S981, _S980,_S979);
    float _S983 = (F32_sqrt(((F32_max((_S982 * (2.0f - _S982)), (0.0f))))));
    float _S984 = 6.28318548202514648f * u2_0;
    float3  _S985 = make_float3 (_S983 * (F32_cos((_S984))), 1.0f - _S982, _S983 * (F32_sin((_S984))));
    float3  _S986 = ((((_S977)) * make_float3(rnorm3df(((_S977)).x, ((_S977)).y, ((_S977)).z))));
    float3  _S987 = tangentToWorld(_S985, _S986);
    return _S987;
}

__device__ float3  pointLightRadiance(float3  color_3, float intensity_0, float radius_2)
{
    return color_3 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S988 = center_2 - ray_1->origin;
    float3  _S989 = ray_1->unit_direction;
    float _S990 = dot_0(_S988, ray_1->unit_direction);
    float3  _S991 = _S988 - make_float3 (_S990) * _S989;
    float _S992 = dot_0(_S991, _S991);
    float _S993 = radius_3 * radius_3;
    bool _S994 = _S992 > _S993;
    if(_S994)
    {
        return 4.294967296e+09f;
    }
    float _S995 = (F32_sqrt((_S993 - _S992)));
    float _S996 = _S990 - _S995;
    float _S997 = _S990 + _S995;
    bool _S998 = _S996 > 0.0000152587890625f;
    bool _S999;
    if(_S998)
    {
        _S999 = _S996 < max_len_0;
    }
    else
    {
        _S999 = false;
    }
    if(_S999)
    {
        return _S996;
    }
    bool _S1000 = _S997 > 0.0000152587890625f;
    if(_S1000)
    {
        _S999 = _S997 < max_len_0;
    }
    else
    {
        _S999 = false;
    }
    if(_S999)
    {
        return _S997;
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
    float _S1001 = sign_0(dot_0(- dir_11, n_8));
    float3  _S1002 = emissive_0 * make_float3 ((F32_max((_S1001), (0.0f))));
    bool _S1003 = ((true));
    float3  _S1004 = _slang_select(_S1003, emissive_0,_S1002);
    return _S1004;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_3, float3  geometry_n_2, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3, uint bounce_0)
{
    Random _S1005 = draw(init_random_state_1, 4U);
    float3  _S1006 = make_float3 (0.0f);
    TreeSample _S1007 = TreeSample_x24init_0(_S1006, _S1006, 0.0f, init_random_state_1);
    TreeSample sample_0 = _S1007;
    float3  _S1008 = _slang_select(sided_0, _S1006,smooth_n_3);
    float3  _S1009 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_3;
    float pick_1 = _S1005.value;
    float probability_4 = 1.0f;
    uint n_9 = 0U;
    for(;;)
    {
        uint4  _S1010 = (fcptLightNode((n_9)));
        if((_S1010.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S1011 = (fcptLightSecond((n_9)));
        uint _S1012 = n_9 + 1U;
        LightNode _S1013 = (fcptLightBounds((_S1012)));
        LightNode _S1014 = (fcptLightBounds((_S1011)));
        uint _S1015 = pickChild(_S1013, _S1014, origin_4, _S1008, &pick_1, &probability_4);
        bool _S1016 = _S1015 > 1U;
        if(_S1016)
        {
            return sample_0;
        }
        bool _S1017 = _S1015 == 1U;
        uint _S1018 = _slang_select(_S1017, _S1011,_S1012);
        n_9 = _S1018;
    }
    bool _S1019 = n_9 == 0U;
    bool _S1020;
    if(_S1019)
    {
        LightNode _S1021 = (fcptLightBounds((0U)));
        float _S1022 = importance(_S1021, origin_4, _S1008);
        _S1020 = !(_S1022 > 0.0f);
    }
    else
    {
        _S1020 = false;
    }
    if(_S1020)
    {
        return sample_0;
    }
    uint4  _S1023 = (fcptLightNode((n_9)));
    bool _S1024 = (fcptLampsUsed());
    if(_S1024)
    {
        _S1020 = (_S1023.x) == 2U;
    }
    else
    {
        _S1020 = false;
    }
    uint _S1025 = _S1023.w;
    bool _S1026 = (fcptLampsUsed());
    uint _S1027 = _slang_select(_S1026, _S1025,0U);
    bool _S1028;
    if(_S1020)
    {
        uint _S1029 = (fcptLightBounces((Hit_x24init_0(make_float2 (0.0f), _S1023.y, 0U, 1U, 0.0f))));
        _S1028 = bounce_0 > _S1029;
    }
    else
    {
        _S1028 = false;
    }
    if(_S1028)
    {
        return sample_0;
    }
    float2  _S1030 = make_float2 (0.0f);
    FKHit _S1031 = Hit_x24init_0(_S1030, 4294967295U, 0U, 0U, 0.0f);
    if(_S1020)
    {
        _S1028 = _S1027 == 0U;
    }
    else
    {
        _S1028 = false;
    }
    float3  start_4;
    float3  lift_n_0;
    float3  shadow_1;
    float3  emitter_point_0;
    FKHit emitter_0;
    if(_S1028)
    {
        uint _S1032 = _S1023.y;
        FKLight _S1033 = (fcptLight((_S1032)));
        if(sided_0)
        {
            float _S1034 = sign_0(dot_0(geometry_n_2, _S1033.position - origin_4));
            float3  lift_n_1 = smooth_n_3 * make_float3 (_S1034);
            float3  _S1035 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            start_4 = _S1035;
            lift_n_0 = lift_n_1;
        }
        else
        {
            start_4 = _S1009;
            lift_n_0 = smooth_n_3;
        }
        bool _S1036 = (_S1033.variance) == 0.0f;
        if(_S1036)
        {
            float3  _S1037 = _S1033.position - start_4;
            float3  _S1038 = ((((_S1037)) * make_float3(rnorm3df(((_S1037)).x, ((_S1037)).y, ((_S1037)).z))));
            (&sample_0)->dir = _S1038;
            float3  _S1039 = _S1033.color * make_float3 (_S1033.intensity) / make_float3 (dot_0(_S1037, _S1037) * probability_4);
            (&sample_0)->radiance = _S1039;
            shadow_1 = _S1037;
            emitter_0 = _S1031;
            emitter_point_0 = _S1006;
        }
        else
        {
            float2  _S1040 = drawPair(init_random_state_1, 5U);
            float3  _S1041 = sampleSphere(_S1033.position, _S1033.variance, start_4, _S1040.x, _S1040.y);
            (&sample_0)->dir = _S1041;
            float _S1042 = sphereDensity(_S1033.position, _S1033.variance, start_4);
            float _S1043 = probability_4 * _S1042;
            (&sample_0)->density = _S1043;
            float3  _S1044 = pointLightRadiance(_S1033.color, _S1033.intensity, _S1033.variance);
            float3  _S1045 = _S1044 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S1045;
            FKRay _S1046 = Ray_x24init_0(start_4, (&sample_0)->dir);
            float _S1047 = raySphere_0(_S1033.position, _S1033.variance, &_S1046, 4.294967296e+09f);
            float3  shadow_2 = (&sample_0)->dir * make_float3 (_S1047);
            FKHit _S1048 = Hit_x24init_0(_S1030, _S1032, 0U, 1U, 0.0f);
            float3  _S1049 = start_4 + shadow_2;
            shadow_1 = shadow_2;
            emitter_0 = _S1048;
            emitter_point_0 = _S1049;
        }
    }
    else
    {
        bool _S1050 = !_S1020;
        uint triangle_index_3;
        if(_S1050)
        {
            uint _S1051 = (fcptTriangleOffset((_S1023.y)));
            uint _S1052 = _S1051 + _S1023.z;
            triangle_index_3 = _S1052;
        }
        else
        {
            triangle_index_3 = 4294967295U;
        }
        bool _S1053 = _S1027 == 3U;
        if(_S1053)
        {
            _S1028 = sided_0;
        }
        else
        {
            _S1028 = false;
        }
        if(_S1028)
        {
            FKLight _S1054 = (fcptLight((_S1023.y)));
            float _S1055 = sign_0(dot_0(geometry_n_2, _S1054.position - origin_4));
            float3  lift_n_2 = smooth_n_3 * make_float3 (_S1055);
            float3  _S1056 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            start_4 = _S1056;
            lift_n_0 = lift_n_2;
        }
        else
        {
            start_4 = _S1009;
            lift_n_0 = smooth_n_3;
        }
        Matrix<float, 3, 3>  _S1057 = lightShape_0(_S1023, triangle_index_3, _S1027, start_4);
        float2  _S1058 = drawPair(init_random_state_1, 5U);
        float _S1059 = (F32_sqrt((_S1058.x)));
        float _S1060 = _S1058.y;
        float2  _S1061 = make_float2 (_S1059 * (1.0f - _S1060), _S1059 * _S1060);
        bool _S1062 = _S1027 == 1U;
        float2  uv_1;
        if(_S1062)
        {
            float2  _S1063 = make_float2 (2.0f) * _S1058 - make_float2 (1.0f);
            uv_1 = _S1063;
        }
        else
        {
            bool _S1064 = _S1027 >= 2U;
            if(_S1064)
            {
                float _S1065 = 6.28318548202514648f * _S1060;
                float2  _S1066 = make_float2 (_S1059) * make_float2 ((F32_cos((_S1065))), (F32_sin((_S1065))));
                uv_1 = _S1066;
            }
            else
            {
                uv_1 = _S1061;
            }
        }
        float _S1067 = 1.0f - uv_1.x - uv_1.y;
        float _S1068 = 1.0f - _S1059;
        bool _S1069 = _S1027 == 0U;
        float _S1070 = _slang_select(_S1069, _S1068,_S1067);
        float3  _S1071 = mul_0(make_float3 (_S1070, uv_1.x, uv_1.y), _S1057);
        float3  _S1072 = cross_0(_S1057.rows[int(1)] - _S1057.rows[int(0)], _S1057.rows[int(2)] - _S1057.rows[int(0)]);
        if(_S1020)
        {
            _S1028 = !((dot_0(_S1072, _S1071 - origin_4)) > 0.0f);
        }
        else
        {
            _S1028 = false;
        }
        if(_S1028)
        {
            return sample_0;
        }
        if(sided_0)
        {
            float _S1073 = sign_0(dot_0(geometry_n_2, _S1071 - origin_4));
            float3  _S1074 = smooth_n_3 * make_float3 (_S1073);
            float3  _S1075 = _slang_select(_S1053, lift_n_0,_S1074);
            float3  _S1076 = origin_4 + make_float3 (geometry_offset_1) * _S1075;
            start_4 = _S1076;
            lift_n_0 = _S1075;
        }
        else
        {
            bool _S1077 = !((dot_0(smooth_n_3, _S1071 - origin_4)) > 0.0f);
            if(_S1077)
            {
                return sample_0;
            }
        }
        FKHit _S1078 = Hit_x24init_0(uv_1, _S1023.y, triangle_index_3, uint(_S1020), 0.0f);
        float3  _S1079 = _S1071 - start_4;
        float3  _S1080 = ((((_S1079)) * make_float3(rnorm3df(((_S1079)).x, ((_S1079)).y, ((_S1079)).z))));
        (&sample_0)->dir = _S1080;
        float _S1081 = probability_4;
        float _S1082 = _slang_select(_S1062, 8.0f,1.0f);
        bool _S1083 = _S1027 >= 2U;
        float _S1084 = _slang_select(_S1083, 6.28318548202514648f,_S1082);
        float _S1085 = solidAngle(_S1081, _S1072 * make_float3 (_S1084), _S1079);
        (&sample_0)->density = _S1085;
        shadow_1 = _S1079;
        emitter_0 = _S1078;
        emitter_point_0 = _S1071;
    }
    FKHit _S1086 = emitter_0;
    float3  _S1087 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, init_random_state_1, &_S1086);
    bool _S1088 = (emitter_0.instance_index) != 4294967295U;
    if(_S1088)
    {
        bool _S1089 = (fcptShadowFirst());
        bool _S1090 = !_S1089;
        if(_S1090)
        {
            _S1020 = true;
        }
        else
        {
            _S1020 = !all_1(_S1087 == _S1006);
        }
    }
    else
    {
        _S1020 = false;
    }
    if(_S1020)
    {
        FKSurface _S1091 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (init_random_state_1), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S1091.random_state;
        float3  _S1092 = emitted_0(_S1091.material.emissive, (&sample_0)->dir, _S1091.smooth_n);
        float3  _S1093 = _slang_select(_S1091.skip, _S1006,_S1092);
        float3  _S1094 = _S1093 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S1094;
    }
    float3  _S1095 = (&sample_0)->radiance * _S1087;
    bool _S1096 = all_1(_S1087 == _S1006);
    float3  _S1097 = _slang_select(_S1096, _S1006,_S1095);
    (&sample_0)->radiance = _S1097;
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
    float _S1098 = 1.0f / (1.0f + b_2 / a_7 * (b_2 / a_7));
    bool _S1099 = b_2 > 0.0f;
    float _S1100 = _slang_select(_S1099, _S1098,1.0f);
    return _S1100;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_1, float3  light_point_1)
{
    bool _S1101 = vertex_0->none;
    if(_S1101)
    {
        return 1.0f;
    }
    uint _S1102 = (fcptLightSlot((*hit_1)));
    float _S1103 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S1102, light_point_1);
    float _S1104 = powerHeuristic(vertex_0->pdf, _S1103);
    return _S1104;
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
    bool _S1105 = wavelength_5 > 0.0f;
    if(_S1105)
    {
        float _S1106 = upsample(f_6, wavelength_5);
        return weight_0 * make_float3 (_S1106);
    }
    return f_6;
}

static __device__ uint extractBits_0(uint e_1, uint offset_1, uint count_2)
{
    return (e_1 >> offset_1) & ((1U << count_2) - 1U);
}

__device__ float3  safeDivide(float3  a_8, float3  b_3)
{
    float3  _S1107 = a_8 / b_3;
    float3  _S1108 = make_float3 (0.0f);
    bool3  _S1109 = b_3 == _S1108;
    float3  _S1110 = _slang_select(_S1109, _S1108,_S1107);
    return _S1110;
}

static __device__ uint insertBits_0(uint e_2, uint newbits_0, uint offset_2, uint count_3)
{
    uint _S1111 = (1U << count_3) - 1U;
    return (e_2 & (~(_S1111 << offset_2))) | ((newbits_0 & _S1111) << offset_2);
}

__device__ uint suffixBounces(uint counts_0, uint before_0, bool escaped_0, bool blurs_0)
{
    uint _S1112 = (counts_0 & 545392672U) >> 5U;
    uint _S1113 = _slang_select(escaped_0, _S1112,0U);
    uint _S1114 = (counts_0 & 3749574623U) - _S1113 - before_0;
    uint _S1115 = extractBits_0(before_0, 24U, 5U);
    uint _S1116 = insertBits_0(_S1114, _S1115, 24U, 5U);
    uint _S1117 = _slang_select(blurs_0, 1U,0U);
    uint _S1118 = insertBits_0(_S1116, _S1117, 31U, 1U);
    return _S1118;
}

__device__ Reservoir withEnd(Reservoir r_3, uint end_type_0, uint end_0, float3  f_7, uint counts_1)
{
    Reservoir candidate_0 = r_3;
    uint _S1119 = insertBits_0(r_3.path, end_0, 0U, 5U);
    uint _S1120 = insertBits_0(_S1119, end_type_0, 12U, 3U);
    (&candidate_0)->path = _S1120;
    (&candidate_0)->f = f_7;
    uint _S1121 = counts_1 & 8255455U;
    bool _S1122 = end_type_0 == 1U;
    bool _S1123;
    if(_S1122)
    {
        _S1123 = true;
    }
    else
    {
        _S1123 = end_type_0 == 2U;
    }
    if(_S1123)
    {
        _S1123 = true;
    }
    else
    {
        _S1123 = end_type_0 == 3U;
    }
    bool _S1124 = _S1121 == 0U;
    if(_S1124)
    {
        _S1123 = true;
    }
    else
    {
        if(_S1123)
        {
            _S1123 = (_S1121 & 4294700990U) == 0U;
        }
        else
        {
            _S1123 = false;
        }
        if(_S1123)
        {
            _S1123 = (_S1121 & (_S1121 - 1U)) == 0U;
        }
        else
        {
            _S1123 = false;
        }
    }
    uint _S1125 = _slang_select(_S1123, 1U,0U);
    uint _S1126 = insertBits_0(r_3.bounces, _S1125, 30U, 1U);
    (&candidate_0)->bounces = _S1126;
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
    float _S1127 = rgb_to_greyscale(abs_0(f_8));
    return _S1127;
}

static __device__ bool3  isfinite_0(float3  x_20)
{
    bool3  result_11;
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
        *_slang_vector_get_element_ptr(&result_11, i_20) = (F32_isfinite((_slang_vector_get_element(x_20, i_20))));
        i_20 = i_20 + int(1);
    }
    return result_11;
}

__device__ float3  clampContribution(float3  color_4, float clamp_2)
{
    float3  _S1128 = make_float3 (0.0f);
    bool3  _S1129 = isfinite_0(color_4);
    float3  _S1130 = _slang_select(_S1129, color_4,_S1128);
    float _S1131 = (F32_abs((_S1130.x))) + (F32_abs((_S1130.y))) + (F32_abs((_S1130.z)));
    float _S1132 = 3.0f * clamp_2;
    float _S1133 = _S1132 / _S1131;
    bool _S1134 = clamp_2 > 0.0f;
    bool _S1135;
    if(_S1134)
    {
        _S1135 = _S1131 > _S1132;
    }
    else
    {
        _S1135 = false;
    }
    float _S1136 = _slang_select(_S1135, _S1133,1.0f);
    return _S1130 * make_float3 (_S1136);
}

__device__ void offer(Selection * sel_2, Reservoir candidate_1, float3  weight_1)
{
    float _S1137 = resamplingTarget(weight_1);
    bool _S1138 = _S1137 > 0.0f;
    bool _S1139;
    if(_S1138)
    {
        _S1139 = _S1137 < 3.00000000549775576e+38f;
    }
    else
    {
        _S1139 = false;
    }
    bool _S1140 = !_S1139;
    if(_S1140)
    {
        return;
    }
    uint _S1141 = extractBits_0(candidate_1.bounces, 30U, 1U);
    bool _S1142 = _S1141 == 1U;
    float _S1143 = sel_2->clamps.y;
    float _S1144 = sel_2->clamps.x;
    float _S1145 = _slang_select(_S1142, _S1144,_S1143);
    float3  clamped_0 = clampContribution(weight_1, _S1145);
    bool _S1146 = sel_2->sums;
    if(_S1146)
    {
        float3  _S1147 = sel_2->color + clamped_0;
        sel_2->color = _S1147;
        return;
    }
    float _S1148 = sel_2->w_sum + _S1137;
    sel_2->w_sum = _S1148;
    float3  _S1149 = sel_2->color + clamped_0;
    sel_2->color = _S1149;
    Random _S1150 = pcg(sel_2->random_state);
    sel_2->random_state = _S1150.state;
    bool _S1151 = (_S1150.value * sel_2->w_sum) <= _S1137;
    if(_S1151)
    {
        sel_2->r = candidate_1;
    }
    return;
}

static __device__ Shift escape_0(Reservoir * r_4, bool replay_1, uint stop_0, uint rc_0, uint end_1, uint end_type_1, float scale_3, uint strata_0, Reservoir * chain_0, float3  chain_throughput_0, uint b_4, FKRay * ray_2, float3  throughput_0, float density_4, Vertex * prev_0, NEEVertex * nee_vertex_0, float sky_pdf_0, float3  spectral_weight_0, float wavelength_6, uint counts_2, bool blurs_1, Selection * sel_3)
{
    Shift _S1152 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
    bool _S1153 = !nee_vertex_0->none;
    float _S1154 = _slang_select(_S1153, sky_pdf_0,0.0f);
    float3  _S1155 = ray_2->unit_direction;
    float _S1156 = escapeWeight_0(_S1154, ray_2->unit_direction);
    uint _S1157 = prev_0->lobe;
    bool _S1158 = (fcptFlagsEscapes());
    float3  _S1159 = environment_0(_S1155, b_4, (prev_0->lobe) | _slang_select(_S1158, 8U,0U));
    float3  _S1160 = pathColor(throughput_0 * _S1159, spectral_weight_0, wavelength_6);
    if(replay_1)
    {
        bool _S1161 = b_4 == stop_0;
        bool _S1162;
        if(_S1161)
        {
            _S1162 = rc_0 == 3U;
        }
        else
        {
            _S1162 = false;
        }
        if(_S1162)
        {
            return Shift_x24init_0(_S1160 * make_float3 (_S1156) / make_float3 (r_4->jac), density_4 / r_4->jac);
        }
        bool _S1163 = rc_0 == 0U;
        if(_S1163)
        {
            _S1162 = end_type_1 == 3U;
        }
        else
        {
            _S1162 = false;
        }
        if(_S1162)
        {
            _S1162 = b_4 == end_1;
        }
        else
        {
            _S1162 = false;
        }
        if(_S1162)
        {
            _S1162 = !prev_0->rough;
        }
        else
        {
            _S1162 = false;
        }
        if(_S1162)
        {
            return Shift_x24init_0(_S1160 * make_float3 (_S1156), 1.0f);
        }
        return _S1152;
    }
    Reservoir candidate_2 = *chain_0;
    uint _S1164 = chain_0->path;
    uint _S1165 = extractBits_0(chain_0->path, 10U, 2U);
    bool _S1166 = _S1165 == 1U;
    if(_S1166)
    {
        uint _S1167 = extractBits_0(_S1164, 5U, 5U);
        bool _S1168 = _S1167 == b_4;
        float _S1169 = _slang_select(_S1168, 1.0f,_S1156);
        float3  _S1170 = safeDivide(_S1160 * make_float3 (_S1169), chain_throughput_0);
        (&candidate_2)->radiance = _S1170;
        uint _S1171 = suffixBounces(counts_2, chain_0->bounces, true, blurs_1);
        (&candidate_2)->bounces = _S1171;
    }
    else
    {
        bool _S1172 = prev_0->rough;
        if(_S1172)
        {
            uint _S1173 = insertBits_0(strata_0, b_4 + 1U, 5U, 5U);
            uint _S1174 = insertBits_0(_S1173, 3U, 10U, 2U);
            uint _S1175 = insertBits_0(_S1174, _S1157, 15U, 3U);
            bool _S1176 = prev_0->inside;
            uint _S1177 = _slang_select(_S1176, 1U,0U);
            uint _S1178 = insertBits_0(_S1175, _S1177, 22U, 1U);
            (&candidate_2)->path = _S1178;
            (&candidate_2)->jac = prev_0->pdf;
            (&candidate_2)->dir = _S1155;
        }
    }
    float3  _S1179 = _S1160 * make_float3 (_S1156);
    Reservoir _S1180 = withEnd(candidate_2, 3U, b_4, _S1179, counts_2);
    offer(sel_3, _S1180, _S1179 * make_float3 (scale_3) / make_float3 (density_4));
    return _S1152;
}

static __device__ float4  asfloat_0(uint4  x_21)
{
    float4  result_12;
    int i_21 = int(0);
    for(;;)
    {
        if(i_21 < int(4))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_12, i_21) = (U32_asfloat((_slang_vector_get_element(x_21, i_21))));
        i_21 = i_21 + int(1);
    }
    return result_12;
}

__device__ void offerShifted(Selection * sel_4, Reservoir r_5, Shift shifted_0, float mis_0)
{
    Reservoir candidate_3 = r_5;
    float3  _S1181 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_3)->f = _S1181;
    float _S1182 = r_5.jac * shifted_0.jac;
    (&candidate_3)->jac = _S1182;
    float2  _S1183 = sel_4->clamps;
    float2  _S1184 = _S1183 * make_float2 (mis_0);
    sel_4->clamps = _S1184;
    offer(sel_4, candidate_3, make_float3 (mis_0) * shifted_0.f * make_float3 (r_5.w));
    sel_4->clamps = _S1183;
    return;
}

__device__ Reservoir finalize(Selection sel_5, float c_2)
{
    Reservoir r_6 = sel_5.r;
    float _S1185 = resamplingTarget((&r_6)->f);
    float _S1186 = sel_5.w_sum / _S1185;
    bool _S1187 = _S1185 > 0.0f;
    float _S1188 = _slang_select(_S1187, _S1186,0.0f);
    (&r_6)->w = _S1188;
    (&r_6)->c = c_2;
    return r_6;
}

static __device__ uint2  asuint_0(float2  x_22)
{
    uint2  result_13;
    int i_22 = int(0);
    for(;;)
    {
        if(i_22 < int(2))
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

static __device__ void restir_spatial_0(uint3  global_invocation_id_0)
{
    uint2  _S1189 = uint2 {global_invocation_id_0.x, global_invocation_id_0.y};
    int2  _S1190 = make_int2 ((int)_S1189.x, (int)_S1189.y);
    float3  _S1191 = make_float3 (0.0f);
    float2  _S1192 = make_float2 (0.0f);
    FKHit _S1193 = Hit_x24init_0(_S1192, 0U, 0U, 0U, 0.0f);
    Domain _S1194 = Domain_x24init_0(_S1191, _S1191, &_S1193, 0.0f, 0.0f, _S1192);
    Domain dom_5 = _S1194;
    bool _S1195 = (fcptCurrentDomain((_S1190), (&dom_5)));
    bool _S1196 = !_S1195;
    if(_S1196)
    {
        Reservoir _S1197 = (Reservoir{});
        fcptStoreReservoirPrevious((_S1190), (_S1197), ((&dom_5)->hit));
        return;
    }
    Reservoir _S1198 = (fcptLoadReservoirTemporal((_S1190)));
    FixedArray<int2 , 3>  partners_0;
    FixedArray<float, 3>  c_n_0;
    uint t_7 = 0U;
    uint domains_0 = 0U;
    float count_4 = 0.0f;
    float c_sum_0 = _S1198.c;
    for(;;)
    {
        uint _S1199 = (fcptRestirNeighbours());
        if(t_7 < _S1199)
        {
        }
        else
        {
            break;
        }
        int2  _S1200 = partner_0(_S1190, t_7);
        partners_0[t_7] = _S1200;
        Domain neighbor_0 = _S1194;
        bool _S1201 = (fcptCurrentDomain((_S1200), (&neighbor_0)));
        if(_S1201)
        {
            uint domains_1 = domains_0 | (1U << t_7);
            float count_5 = count_4 + 1.0f;
            uint4  _S1202 = (fcptReservoirTemporal((_S1200), (0U)));
            float _S1203 = (U32_asfloat((_S1202.w)));
            c_n_0[t_7] = _S1203;
            float c_sum_1 = c_sum_0 + c_n_0[t_7];
            domains_0 = domains_1;
            count_4 = count_5;
            c_sum_0 = c_sum_1;
        }
        uint t_8 = t_7 + 1U;
        t_7 = t_8;
    }
    float _S1204 = _S1198.c / (F32_max((count_4), (1.0f)));
    float _S1205 = resamplingTarget(_S1198.f);
    bool _S1206 = count_4 == 0.0f;
    float _S1207 = _slang_select(_S1206, 1.0f,0.0f);
    Selection _S1208 = (Selection{});
    Selection sel_6 = _S1208;
    uint _S1209 = (fcptFrame());
    uint _S1210 = hash(_S1209);
    uint _S1211 = global_invocation_id_0.x;
    uint2  _S1212 = (fcptRenderSize());
    uint _S1213 = stream(_S1210, _S1211 + _S1212.x * global_invocation_id_0.y);
    uint _S1214 = stream(_S1213, 195U);
    (&sel_6)->random_state = _S1214;
    float _S1215 = (fcptClampDirect());
    float _S1216 = (fcptClampIndirect());
    float2  _S1217 = make_float2 (_S1215, _S1216);
    (&sel_6)->clamps = _S1217;
    t_7 = 0U;
    float canonical_mis_0 = _S1207;
    for(;;)
    {
        uint _S1218 = (fcptRestirNeighbours());
        if(t_7 < _S1218)
        {
        }
        else
        {
            break;
        }
        int2  _S1219 = partners_0[t_7];
        bool _S1220 = ((domains_0 >> t_7) & 1U) != 0U;
        if(_S1220)
        {
            float _S1221 = (c_n_0[t_7] + _S1204) / c_sum_0;
            bool _S1222 = _S1205 > 0.0f;
            float canonical_mis_1;
            if(_S1222)
            {
                uint4  _S1223 = (fcptShiftData((_S1190), (t_7)));
                float4  _S1224 = asfloat_0(_S1223);
                float _S1225 = _S1221 * _S1204 * _S1205;
                float _S1226 = _S1204 * _S1205;
                float _S1227 = resamplingTarget(float3 {_S1224.x, _S1224.y, _S1224.z});
                float canonical_mis_2 = canonical_mis_0 + _S1225 / (_S1226 + c_n_0[t_7] * _S1227);
                canonical_mis_1 = canonical_mis_2;
            }
            else
            {
                canonical_mis_1 = canonical_mis_0;
            }
            uint4  _S1228 = (fcptShiftData((_S1219), (t_7)));
            float4  _S1229 = asfloat_0(_S1228);
            float3  _S1230 = float3 {_S1229.x, _S1229.y, _S1229.z};
            bool _S1231 = any_1(_S1230 != _S1191);
            bool _S1232;
            if(_S1231)
            {
                _S1232 = (c_n_0[t_7]) > 0.0f;
            }
            else
            {
                _S1232 = false;
            }
            if(_S1232)
            {
                Reservoir _S1233 = (fcptLoadReservoirTemporal((_S1219)));
                float _S1234 = resamplingTarget(_S1233.f);
                Shift _S1235 = Shift_x24init_0(_S1230, _S1229.w);
                float _S1236 = _S1221 * c_n_0[t_7] * _S1234;
                float _S1237 = c_n_0[t_7] * _S1234;
                float _S1238 = resamplingTarget(_S1230);
                offerShifted(&sel_6, _S1233, _S1235, _S1236 / (_S1237 + _S1204 * _S1238));
            }
            canonical_mis_0 = canonical_mis_1;
        }
        uint t_9 = t_7 + 1U;
        t_7 = t_9;
    }
    offerShifted(&sel_6, _S1198, Shift_x24init_0(_S1198.f, 1.0f), canonical_mis_0);
    Reservoir _S1239 = finalize(sel_6, c_sum_0);
    fcptStoreReservoirPrevious((_S1190), (_S1239), ((&dom_5)->hit));
    fcptStorePreviousLayer((_S1190), (5U), (make_uint4 (asuint_0((&(&dom_5)->hit)->uv).x, asuint_0((&(&dom_5)->hit)->uv).y, 0U, 0U)));
    fcptAddColor((_S1190), (make_float4 ((&sel_6)->color.x, (&sel_6)->color.y, (&sel_6)->color.z, 0.0f)));
    return;
}

static __device__ uint3  asuint_1(float3  x_23)
{
    uint3  result_14;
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
        *_slang_vector_get_element_ptr(&result_14, i_23) = (F32_asuint((_slang_vector_get_element(x_23, i_23))));
        i_23 = i_23 + int(1);
    }
    return result_14;
}

static __device__ void restir_shift_0(uint3  workgroup_id_1, uint local_invocation_index_1)
{
    uint _S1240 = queuedShift_0(workgroup_id_1, local_invocation_index_1);
    bool _S1241 = _S1240 != 4294967295U;
    if(_S1241)
    {
        uint2  _S1242 = make_uint2 (_S1240, _S1240 >> 14U) & make_uint2 (16383U);
        int2  _S1243 = make_int2 ((int)_S1242.x, (int)_S1242.y);
        ShiftJob _S1244 = (ShiftJob{});
        ShiftJob shift_job_0 = _S1244;
        Shift _S1245 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
        uint _S1246 = _S1240 >> 28U;
        bool _S1247 = spatialJob_0(_S1243, _S1246, &shift_job_0, true);
        Shift shifted_1;
        if(_S1247)
        {
            Domain _S1248 = (&shift_job_0)->dom;
            Reservoir _S1249 = (&shift_job_0)->r;
            Shift _S1250 = passShift_0(&_S1248, &_S1249);
            shifted_1 = _S1250;
        }
        else
        {
            shifted_1 = _S1245;
        }
        fcptStoreShiftData((_S1243), (_S1246), (make_uint4 (asuint_1(shifted_1.f).x, asuint_1(shifted_1.f).y, asuint_1(shifted_1.f).z, (F32_asuint((shifted_1.jac))))));
    }
    return;
}

static __device__ void restir_temporal_shift_0(uint3  workgroup_id_2, uint local_invocation_index_2)
{
    uint _S1251 = queuedShift_0(workgroup_id_2, local_invocation_index_2);
    bool _S1252 = _S1251 != 4294967295U;
    if(_S1252)
    {
        uint2  _S1253 = make_uint2 (_S1251, _S1251 >> 14U) & make_uint2 (16383U);
        int2  _S1254 = make_int2 ((int)_S1253.x, (int)_S1253.y);
        int2  _S1255 = storedNeighbor_0(_S1254);
        uint _S1256 = _S1251 >> 28U;
        Shift _S1257 = temporalShiftAt_0(_S1254, _S1255, _S1256);
        fcptStoreTemporalShift((_S1254), (_S1256), (make_uint4 (asuint_1(_S1257.f).x, asuint_1(_S1257.f).y, asuint_1(_S1257.f).z, (F32_asuint((_S1257.jac))))));
    }
    return;
}

static __device__ float interpolate_0(float a_9, float b_5, float t_10)
{
    return a_9 + (b_5 - a_9) * t_10;
}

static __device__ void restir_temporal_0(uint3  global_invocation_id_1)
{
    uint2  _S1258 = uint2 {global_invocation_id_1.x, global_invocation_id_1.y};
    int2  _S1259 = make_int2 ((int)_S1258.x, (int)_S1258.y);
    float3  _S1260 = make_float3 (0.0f);
    float2  _S1261 = make_float2 (0.0f);
    FKHit _S1262 = Hit_x24init_0(_S1261, 0U, 0U, 0U, 0.0f);
    Domain _S1263 = Domain_x24init_0(_S1260, _S1260, &_S1262, 0.0f, 0.0f, _S1261);
    Domain dom_6 = _S1263;
    bool _S1264 = (fcptCurrentDomain((_S1259), (&dom_6)));
    bool _S1265 = !_S1264;
    if(_S1265)
    {
        Reservoir _S1266 = (Reservoir{});
        fcptStoreReservoirTemporal((_S1259), (_S1266), ((&dom_6)->hit));
        return;
    }
    Reservoir _S1267 = (fcptLoadReservoirInitial((_S1259)));
    bool _S1268 = (fcptTemporalQueued());
    bool _S1269 = (fcptSceneUnchanged());
    bool _S1270;
    if(_S1269)
    {
        _S1270 = true;
    }
    else
    {
        _S1270 = !_S1268;
    }
    int2  q_3;
    if(_S1270)
    {
        int2  _S1271 = sampleNeighbor_0(_S1259, _S1267.seed);
        q_3 = _S1271;
    }
    else
    {
        int2  _S1272 = storedNeighbor_0(_S1259);
        q_3 = _S1272;
    }
    bool _S1273 = (q_3.x) >= int(0);
    Reservoir r_7;
    if(_S1273)
    {
        Reservoir _S1274 = (fcptLoadReservoirPrevious((q_3)));
        float _S1275 = (F32_min((_S1274.c), (20.0f)));
        uint _S1276 = (fcptRestirDecorrelation());
        bool _S1277 = _S1276 == 1U;
        float c_t_0;
        if(_S1277)
        {
            uint4  _S1278 = (fcptDuplication((q_3)));
            float _S1279 = (U32_asfloat((_S1278.x)));
            float _S1280 = interpolate_0(20.0f, 1.0f, (F32_pow((_S1279), (0.10000000149011612f))));
            float _S1281 = (F32_min((_S1274.c), (_S1280)));
            c_t_0 = _S1281;
        }
        else
        {
            c_t_0 = _S1275;
        }
        bool _S1282 = (fcptSceneUnchanged());
        float4  _S1283 = make_float4 (_S1274.f.x, _S1274.f.y, _S1274.f.z, 1.0f);
        bool _S1284 = !_S1282;
        if(_S1284)
        {
            _S1270 = _S1268;
        }
        else
        {
            _S1270 = false;
        }
        float4  to_current_0;
        if(_S1270)
        {
            uint4  _S1285 = (fcptTemporalShift((_S1259), (0U)));
            float4  _S1286 = asfloat_0(_S1285);
            to_current_0 = _S1286;
        }
        else
        {
            if(_S1284)
            {
                _S1270 = !_S1268;
            }
            else
            {
                _S1270 = false;
            }
            if(_S1270)
            {
                Shift _S1287 = temporalShiftAt_0(_S1259, q_3, 0U);
                float4  _S1288 = make_float4 (_S1287.f.x, _S1287.f.y, _S1287.f.z, _S1287.jac);
                to_current_0 = _S1288;
            }
            else
            {
                to_current_0 = _S1283;
            }
        }
        Domain own_1 = _S1263;
        if(_S1282)
        {
            _S1270 = true;
        }
        else
        {
            bool _S1289 = (fcptPreviousScenes());
            bool _S1290 = !_S1289;
            if(_S1290)
            {
                _S1270 = (_S1267.w) > 0.0f;
            }
            else
            {
                _S1270 = false;
            }
            if(_S1270)
            {
                bool _S1291 = (fcptStoredDomainInitial((_S1259), (_S1267.seed), (&own_1)));
                _S1270 = _S1291;
            }
            else
            {
                _S1270 = false;
            }
            if(_S1270)
            {
                Domain _S1292 = (fcptPreviousDomain((q_3), (_S1267.seed)));
                Domain _S1293 = _S1292;
                Domain _S1294 = own_1;
                bool _S1295 = sameDomain_0(&_S1293, &_S1294);
                _S1270 = _S1295;
            }
            else
            {
                _S1270 = false;
            }
        }
        float4  _S1296 = make_float4 (_S1267.f.x, _S1267.f.y, _S1267.f.z, 1.0f);
        bool _S1297 = !_S1270;
        if(_S1297)
        {
            _S1270 = _S1268;
        }
        else
        {
            _S1270 = false;
        }
        float4  to_previous_0;
        if(_S1270)
        {
            uint4  _S1298 = (fcptTemporalShift((_S1259), (1U)));
            float4  _S1299 = asfloat_0(_S1298);
            to_previous_0 = _S1299;
        }
        else
        {
            if(_S1297)
            {
                _S1270 = !_S1268;
            }
            else
            {
                _S1270 = false;
            }
            if(_S1270)
            {
                Shift _S1300 = temporalShiftAt_0(_S1259, q_3, 1U);
                float4  _S1301 = make_float4 (_S1300.f.x, _S1300.f.y, _S1300.f.z, _S1300.jac);
                to_previous_0 = _S1301;
            }
            else
            {
                to_previous_0 = _S1296;
            }
        }
        float _S1302 = resamplingTarget(_S1267.f);
        float _S1303 = resamplingTarget(_S1274.f);
        Selection _S1304 = (Selection{});
        Selection sel_7 = _S1304;
        uint _S1305 = (fcptFrame());
        uint _S1306 = hash(_S1305);
        uint _S1307 = global_invocation_id_1.x;
        uint2  _S1308 = (fcptRenderSize());
        uint _S1309 = stream(_S1306, _S1307 + _S1308.x * global_invocation_id_1.y);
        uint _S1310 = stream(_S1309, 194U);
        (&sel_7)->random_state = _S1310;
        float _S1311 = _S1267.c * _S1302;
        float4  _S1312 = to_previous_0;
        float _S1313 = resamplingTarget(float3 {_S1312.x, _S1312.y, _S1312.z});
        float _S1314 = _S1311 / (_S1311 + c_t_0 * _S1313);
        float _S1315 = c_t_0 * _S1303;
        float4  _S1316 = to_current_0;
        float3  _S1317 = float3 {_S1316.x, _S1316.y, _S1316.z};
        float _S1318 = resamplingTarget(_S1317);
        float _S1319 = _S1315 / (_S1315 + _S1267.c * _S1318);
        float2  _S1320 = make_float2 (_S1314, _S1319);
        offerShifted(&sel_7, _S1267, Shift_x24init_0(_S1267.f, 1.0f), _S1314);
        offerShifted(&sel_7, _S1274, Shift_x24init_0(_S1317, to_current_0.w), _S1319);
        Reservoir _S1321 = finalize(sel_7, _S1267.c + c_t_0);
        r_7 = _S1321;
    }
    else
    {
        r_7 = _S1267;
    }
    fcptStoreReservoirTemporal((_S1259), (r_7), ((&dom_6)->hit));
    return;
}

__device__ uint noiseOrigin(uint2  p_15, uint k_4)
{
    uint _S1322 = ((p_15.x) >> 11U) | (((p_15.y) >> 11U) << 4U);
    uint _S1323 = 8192U + (k_4 >> 10U) + (_S1322 << 20U);
    uint _S1324 = (fkBlueNoiseSize());
    uint2  _S1325 = noiseOffset(_S1323, _S1324);
    uint2  _S1326 = (p_15 + _S1325) & make_uint2 (2047U);
    return ((_S1326.x) | ((_S1326.y) << 11U)) | ((k_4 & 1023U) << 22U);
}

__device__ uint wavelengthStratum(uint pixel_0, uint n_10)
{
    uint _S1327 = stream(pixel_0, 512U);
    return (_S1327 + n_10 * 2654435769U) >> 25U;
}

static __device__ void restir_initial_0(uint3  global_invocation_id_2)
{
    uint2  _S1328 = uint2 {global_invocation_id_2.x, global_invocation_id_2.y};
    int2  _S1329 = make_int2 ((int)_S1328.x, (int)_S1328.y);
    float3  _S1330 = make_float3 (0.0f);
    float2  _S1331 = make_float2 (0.0f);
    FKHit _S1332 = Hit_x24init_0(_S1331, 0U, 0U, 0U, 0.0f);
    Domain _S1333 = Domain_x24init_0(_S1330, _S1330, &_S1332, 0.0f, 0.0f, _S1331);
    Domain dom_7 = _S1333;
    bool _S1334 = (fcptCurrentDomain((_S1329), (&dom_7)));
    bool _S1335 = !_S1334;
    if(_S1335)
    {
        Reservoir _S1336 = (Reservoir{});
        fcptStoreReservoirInitial((_S1329), (_S1336), ((&dom_7)->hit));
        return;
    }
    uint _S1337 = global_invocation_id_2.x;
    uint2  _S1338 = (fcptRenderSize());
    uint _S1339 = _S1337 + _S1338.x * global_invocation_id_2.y;
    uint _S1340 = (fcptFrame());
    uint _S1341 = hash(_S1340);
    uint _S1342 = stream(_S1341, _S1339);
    Selection _S1343 = (Selection{});
    Selection initial_0 = _S1343;
    uint _S1344 = stream(_S1342, 193U);
    (&initial_0)->random_state = _S1344;
    bool _S1345 = (fcptRestirUsed());
    bool _S1346 = !_S1345;
    (&initial_0)->sums = _S1346;
    float _S1347 = (fcptClampDirect());
    float _S1348 = (fcptClampIndirect());
    float2  _S1349 = make_float2 (_S1347, _S1348);
    uint _S1350 = (fcptSamples());
    float2  _S1351 = _S1349 / make_float2 (float(_S1350));
    (&initial_0)->clamps = _S1351;
    uint _S1352 = stream(_S1342, 0U);
    (&(&initial_0)->r)->seed = _S1352;
    FKHit _S1353 = (&dom_7)->hit;
    uint _S1354 = (fcptSamples());
    float _S1355 = 1.0f / float(_S1354);
    FKHit hit_2 = _S1353;
    uint i_24 = 0U;
    float3  seen_1 = _S1330;
    for(;;)
    {
        uint _S1356 = (fcptSamples());
        if(i_24 < _S1356)
        {
        }
        else
        {
            break;
        }
        Reservoir _S1357 = (Reservoir{});
        Reservoir r_8 = _S1357;
        uint _S1358 = (fcptFrame());
        uint _S1359 = (fcptSamples());
        uint _S1360 = _S1358 * _S1359 + i_24;
        uint _S1361 = noiseOrigin(_S1328, _S1360);
        (&r_8)->seed = _S1361;
        uint _S1362 = insertBits_0(0U, 1U, 24U, 1U);
        uint _S1363 = wavelengthStratum(_S1339, _S1360);
        uint _S1364 = insertBits_0(_S1362, _S1363, 25U, 7U);
        (&r_8)->path = _S1364;
        Domain path_0 = dom_7;
        bool _S1365 = seedDomain_0(_S1329, (&r_8)->seed, &path_0);
        bool _S1366 = !_S1365;
        if(_S1366)
        {
            float3  _S1367 = (fcptMissed((_S1329), (path_0), (_S1355)));
            float3  seen_2 = seen_1 + _S1367;
            seen_1 = seen_2;
            uint i_25 = i_24 + 1U;
            i_24 = i_25;
            continue;
        }
        Domain _S1368 = path_0;
        Reservoir _S1369 = r_8;
        Shift _S1370 = passWalk_0(&_S1368, &_S1369, false, _S1355, &initial_0);
        bool _S1371 = ((&(&initial_0)->r)->seed) == ((&r_8)->seed);
        FKHit hit_3;
        if(_S1371)
        {
            FKHit _S1372 = (&path_0)->hit;
            hit_3 = _S1372;
        }
        else
        {
            hit_3 = hit_2;
        }
        hit_2 = hit_3;
        uint i_25 = i_24 + 1U;
        i_24 = i_25;
    }
    uint _S1373 = (fcptSamples());
    float3  seen_3 = seen_1 + (&initial_0)->glow / make_float3 (float(_S1373));
    float3  _S1374 = seen_3 + (&initial_0)->color;
    bool _S1375 = (&initial_0)->sums;
    float3  _S1376 = _slang_select(_S1375, _S1374,seen_3);
    fcptAddColor((_S1329), (make_float4 (_S1376.x, _S1376.y, _S1376.z, 1.0f)));
    Reservoir _S1377 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S1329), (_S1377), (hit_2));
    return;
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_3, float3  origin_5, float3  smooth_n_4, float3  start_5)
{
    NEEVertex _S1378;
    (&_S1378)->none = none_0;
    (&_S1378)->pdf = pdf_3;
    (&_S1378)->origin = origin_5;
    (&_S1378)->smooth_n = smooth_n_4;
    (&_S1378)->start = start_5;
    return _S1378;
}

static __device__ Vertex Vertex_x24init_0(bool rough_1, uint lobe_1, float pdf_4, float cos_0, bool inside_0)
{
    Vertex _S1379;
    (&_S1379)->rough = rough_1;
    (&_S1379)->lobe = lobe_1;
    (&_S1379)->pdf = pdf_4;
    (&_S1379)->cos = cos_0;
    (&_S1379)->inside = inside_0;
    return _S1379;
}

__device__ uint noiseAddress(uint origin_6, uint bounce_1)
{
    uint2  _S1380 = make_uint2 (origin_6 & 2047U, (origin_6 >> 11U) & 2047U);
    uint _S1381 = 64U + bounce_1 * 17U;
    uint _S1382 = (fkBlueNoiseSize());
    uint2  _S1383 = noiseOffset(_S1381, _S1382);
    uint2  _S1384 = (_S1380 + _S1383) & make_uint2 (2047U);
    return ((_S1384.x) | ((_S1384.y) << 11U)) | ((origin_6 >> 22U) << 22U);
}

__device__ bool withinLimits(uint counts_3, uint limits_0)
{
    return (((limits_0 | 545392672U) - (counts_3 & 3749574623U)) & 545392672U) == 545392672U;
}

static __device__ float3  exp_0(float3  x_24)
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
        *_slang_vector_get_element_ptr(&result_15, i_26) = (F32_exp((_slang_vector_get_element(x_24, i_26))));
        i_26 = i_26 + int(1);
    }
    return result_15;
}

static __device__ float3  flightWeight_0(float3  scatter_0, float3  extinction_0, float distance_2, bool scatters_0)
{
    float3  _S1385 = exp_0(- scatter_0 * make_float3 (distance_2));
    float3  _S1386 = make_float3 (3.0f) * exp_0(- extinction_0 * make_float3 (distance_2));
    float3  _S1387 = _S1386 / make_float3 (_S1385.x + _S1385.y + _S1385.z);
    float3  _S1388 = scatter_0 * _S1386 / make_float3 (dot_0(scatter_0, _S1385));
    float3  _S1389 = _slang_select(scatters_0, _S1388,_S1387);
    return _S1389;
}

static __device__ uint arrivalLobe_0(uint b_6, uint prev_lobe_0)
{
    bool _S1390 = b_6 > 0U;
    uint _S1391 = _slang_select(_S1390, prev_lobe_0,3U);
    return _S1391;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_1, uint depth_3, uint lobe_2, bool surface_4, float length_2, float width_1, FKHit * own_2, bool fiber_0)
{
    ShadowContext _S1392;
    (&_S1392)->extinction_behind = extinction_behind_0;
    (&_S1392)->extinction_front = extinction_front_0;
    (&_S1392)->fillings = fillings_0;
    (&_S1392)->side = side_1;
    (&_S1392)->depth = depth_3;
    (&_S1392)->lobe = lobe_2;
    (&_S1392)->surface = surface_4;
    (&_S1392)->length = length_2;
    (&_S1392)->width = width_1;
    (&_S1392)->own = *own_2;
    (&_S1392)->fiber = fiber_0;
    return _S1392;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1393 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1393)
    {
        return 0.07957746833562851f;
    }
    float _S1394 = g_0 * g_0;
    float _S1395 = 1.0f + _S1394 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1394) * 0.25f * 0.31830987334251404f / (_S1395 * (F32_sqrt((_S1395))));
}

__device__ bool blurs(float filter_0, float min_pdf_0)
{
    bool _S1396 = filter_0 < 4.294967296e+09f;
    bool _S1397;
    if(_S1396)
    {
        _S1397 = (filter_0 * min_pdf_0) < 1.0f;
    }
    else
    {
        _S1397 = false;
    }
    return _S1397;
}

__device__ float survivalProbability(float3  throughput_1, float density_5)
{
    return (F32_min(((F32_max(((F32_max((throughput_1.x), ((F32_max((throughput_1.y), (throughput_1.z)))))) / density_5), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_8)
{
    float2  _S1398 = drawPair(random_state_8, 11U);
    float _S1399 = 1.0f - 2.0f * _S1398.x;
    float _S1400 = (F32_sqrt(((F32_max((1.0f - _S1399 * _S1399), (0.0f))))));
    float _S1401 = 6.28318548202514648f * _S1398.y;
    return make_float3 (_S1400 * (F32_cos((_S1401))), _S1400 * (F32_sin((_S1401))), _S1399);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_12, uint random_state_9, float * pdf_5)
{
    bool _S1402 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1402)
    {
        *pdf_5 = 0.07957746833562851f;
        float3  _S1403 = isotropic_0(random_state_9);
        return _S1403;
    }
    float2  _S1404 = drawPair(random_state_9, 11U);
    float _S1405 = g_1 * g_1;
    float _S1406 = 2.0f * g_1;
    float _S1407 = (1.0f - _S1405) / (1.0f - g_1 + _S1406 * _S1404.x);
    float _S1408 = clamp_0((1.0f + _S1405 - _S1407 * _S1407) / _S1406, -1.0f, 1.0f);
    float _S1409 = (F32_sqrt(((F32_max((1.0f - _S1408 * _S1408), (0.0f))))));
    float _S1410 = 6.28318548202514648f * _S1404.y;
    float _S1411 = phaseHG_0(g_1, _S1408);
    *pdf_5 = _S1411;
    float3  _S1412 = tangentToWorld(make_float3 (_S1409 * (F32_cos((_S1410))), _S1408, _S1409 * (F32_sin((_S1410)))), dir_12);
    float3  _S1413 = ((((_S1412)) * make_float3(rnorm3df(((_S1412)).x, ((_S1412)).y, ((_S1412)).z))));
    return _S1413;
}

__device__ uint counted(uint counts_4, uint kind_0)
{
    uint _S1414 = 1U << kind_0;
    uint _S1415 = extractBits_0(counts_4, kind_0, 5U);
    bool _S1416 = _S1415 < 31U;
    uint _S1417 = _slang_select(_S1416, _S1414,0U);
    return counts_4 + _S1417;
}

__device__ uint taken(uint counts_5, uint kind_1)
{
    uint _S1418 = counted(counts_5 & 3749574623U, kind_1);
    return _S1418 | (32U << kind_1);
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_1, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_2, float velvet_0, float3  toon_2, float dispersion_0, float coat_3, float coat_roughness_0, float coat_ior_0, float3  coat_tint_0, float3  coat_normal_0)
{
    BSDFMaterial _S1419;
    (&_S1419)->albedo = albedo_1;
    (&_S1419)->emissive = emissive_1;
    (&_S1419)->roughness = roughness_0;
    (&_S1419)->metallic = metallic_0;
    (&_S1419)->transmission = transmission_0;
    (&_S1419)->ior = ior_1;
    (&_S1419)->absorption = absorption_0;
    (&_S1419)->specular_tint = specular_tint_0;
    (&_S1419)->specular_level = specular_level_0;
    (&_S1419)->translucent = translucent_0;
    (&_S1419)->sheen = sheen_2;
    (&_S1419)->sheen_roughness = sheen_roughness_0;
    (&_S1419)->anisotropy = anisotropy_0;
    (&_S1419)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1419)->tangent = tangent_2;
    (&_S1419)->velvet = velvet_0;
    (&_S1419)->toon = toon_2;
    (&_S1419)->dispersion = dispersion_0;
    (&_S1419)->coat = coat_3;
    (&_S1419)->coat_roughness = coat_roughness_0;
    (&_S1419)->coat_ior = coat_ior_0;
    (&_S1419)->coat_tint = coat_tint_0;
    (&_S1419)->coat_normal = coat_normal_0;
    return _S1419;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1420;
    (&_S1420)->scatter = scatter_1;
    (&_S1420)->extinction = extinction_1;
    (&_S1420)->g = g_2;
    return _S1420;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_5, float3  geometry_n_3, float geometry_offset_2, BSDFMaterial * material_18, bool skip_0, uint random_state_10, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0, uint closure_offset_0, uint closure_count_0)
{
    FKSurface _S1421;
    (&_S1421)->smooth_n = smooth_n_5;
    (&_S1421)->geometry_n = geometry_n_3;
    (&_S1421)->geometry_offset = geometry_offset_2;
    (&_S1421)->material = *material_18;
    (&_S1421)->skip = skip_0;
    (&_S1421)->random_state = random_state_10;
    (&_S1421)->coverage = coverage_0;
    (&_S1421)->encloses = encloses_0;
    (&_S1421)->volume = *volume_0;
    (&_S1421)->fills = fills_0;
    (&_S1421)->hair = hair_0;
    (&_S1421)->closure_offset = closure_offset_0;
    (&_S1421)->closure_count = closure_count_0;
    return _S1421;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_5, float u_1)
{
    float _S1422 = surface_5->coverage;
    bool _S1423 = u_1 < _S1422;
    if(_S1423)
    {
        return *surface_5;
    }
    float3  _S1424 = make_float3 (0.0f);
    float3  _S1425 = make_float3 (1.0f);
    BSDFMaterial _S1426 = Material_x24init_0(_S1424, _S1424, 0.0f, 0.0f, 0.0f, 0.0f, _S1424, _S1425, 1.0f, _S1424, _S1424, 0.5f, 0.0f, 0.0f, _S1424, 0.0f, _S1424, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1425, _S1424);
    BSDFMaterial material_19 = _S1426;
    (&material_19)->albedo = _S1425;
    (&material_19)->emissive = (&surface_5->material)->emissive;
    (&material_19)->transmission = 1.0f;
    (&material_19)->ior = 1.0f;
    (&material_19)->absorption = (&surface_5->material)->absorption;
    FKSurface through_2 = *surface_5;
    (&through_2)->material = material_19;
    return through_2;
}

__device__ float facingSign(float transmission_1, float3  face_0, float3  direction_0)
{
    bool _S1427 = transmission_1 > 0.0f;
    bool _S1428;
    if(_S1427)
    {
        _S1428 = true;
    }
    else
    {
        _S1428 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1429 = _slang_select(_S1428, 1.0f,-1.0f);
    return _S1429;
}

static __device__ bool arrivesBehind_0(float3  dir_13, float3  n_11)
{
    return (dot_0(dir_13, n_11)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_6, float3  dir_14)
{
    float3  _S1430 = surface_6->geometry_n;
    float _S1431 = facingSign((&surface_6->material)->transmission, surface_6->geometry_n, dir_14);
    FKSurface faced_0 = *surface_6;
    float3  _S1432 = surface_6->smooth_n * make_float3 (_S1431);
    (&faced_0)->smooth_n = _S1432;
    float3  _S1433 = _S1430 * make_float3 (_S1431);
    (&faced_0)->geometry_n = _S1433;
    return faced_0;
}

static __device__ float3  log_0(float3  x_25)
{
    float3  result_16;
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
        *_slang_vector_get_element_ptr(&result_16, i_27) = (F32_log((_slang_vector_get_element(x_25, i_27))));
        i_27 = i_27 + int(1);
    }
    return result_16;
}

__device__ float3  beerLambert(float distance_3, float3  absorption_1)
{
    float3  _S1434 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_3) * log_0(_S1434));
}

__device__ bool dispersive(BSDFMaterial material_20)
{
    bool _S1435 = (material_20.dispersion) > 0.0f;
    bool _S1436;
    if(_S1435)
    {
        _S1436 = (material_20.ior) != 1.0f;
    }
    else
    {
        _S1436 = false;
    }
    return _S1436;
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
        uint _S1437 = (low_1 + high_1 + 1U) / 2U;
        bool _S1438 = (WAVELENGTH_CDF_0[_S1437]) <= u_2;
        if(_S1438)
        {
            low_1 = _S1437;
        }
        else
        {
            uint _S1439 = _S1437 - 1U;
            high_1 = _S1439;
        }
    }
    uint _S1440 = low_1;
    float _S1441 = WAVELENGTH_CDF_0[low_1 + 1U] - WAVELENGTH_CDF_0[low_1];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_1) + (u_2 - WAVELENGTH_CDF_0[_S1440]) / _S1441), _S1441 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_7)
{
    float _S1442 = clamp_0((wavelength_7 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1443 = (U32_min((uint(_S1442)), (79U)));
    uint _S1444 = 3U * _S1443;
    float3  _S1445 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1444], WAVELENGTH_WEIGHTS_0[_S1444 + 1U], WAVELENGTH_WEIGHTS_0[_S1444 + 2U]);
    float3  _S1446 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1444 + 3U], WAVELENGTH_WEIGHTS_0[_S1444 + 4U], WAVELENGTH_WEIGHTS_0[_S1444 + 5U]);
    return _S1445 + (_S1446 - _S1445) * make_float3 (_S1442 - float(_S1443));
}

__device__ float blurOf(float filter_1, float min_pdf_1)
{
    float _S1447 = (F32_sqrt(((F32_sqrt((1.0f - filter_1 * min_pdf_1))) * 0.5f)));
    bool _S1448 = blurs(filter_1, min_pdf_1);
    float _S1449 = _slang_select(_S1448, _S1447,0.0f);
    return _S1449;
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_21)
{
    float _S1450 = rgb_to_greyscale(material_21->translucent);
    return _S1450 > 0.0f;
}

__device__ float dispersedIor(float ior_2, float dispersion_1, float wavelength_8)
{
    bool _S1451 = !(dispersion_1 > 0.0f);
    if(_S1451)
    {
        return ior_2;
    }
    float _S1452 = (ior_2 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    return ior_2 + _S1452 * (1.0f / (wavelength_8 * wavelength_8) - 2.89662933349609375f);
}

__device__ float2  vertexEta(BSDFMaterial material_22, float n_dot_v_0)
{
    bool _S1453 = n_dot_v_0 < 0.0f;
    float _S1454 = _slang_select(_S1453, material_22.ior,1.0f);
    float _S1455 = _slang_select(_S1453, 1.0f,material_22.ior);
    return make_float2 (_S1454, _S1455);
}

__device__ float2  wavelengthEta(BSDFMaterial material_23, float n_dot_v_1, float wavelength_9)
{
    BSDFMaterial refractive_0 = material_23;
    bool _S1456 = wavelength_9 > 0.0f;
    if(_S1456)
    {
        float _S1457 = dispersedIor(material_23.ior, material_23.dispersion, wavelength_9);
        (&refractive_0)->ior = _S1457;
    }
    float2  _S1458 = vertexEta(refractive_0, n_dot_v_1);
    return _S1458;
}

__device__ bool neeDecision(BSDFMaterial material_24, float n_dot_v_2, float eta_i_6, float eta_o_5)
{
    float _S1459 = fresnel((F32_abs((n_dot_v_2))), eta_i_6, eta_o_5);
    float3  _S1460 = mix_0(make_float3 (_S1459), material_24.albedo, material_24.metallic);
    float _S1461 = rgb_to_greyscale(_S1460);
    float _S1462 = (F32_max(((1.0f - _S1461) * (1.0f - material_24.metallic) * (1.0f - material_24.transmission)), (0.0f)));
    bool _S1463 = _S1462 > 0.03999999910593033f;
    bool _S1464;
    if(_S1463)
    {
        _S1464 = true;
    }
    else
    {
        _S1464 = (material_24.roughness) > 0.10000000149011612f;
    }
    return _S1464;
}

__device__ bool closuresNEE(uint offset_3, uint count_6, float wavelength_10, float blur_3, float n_dot_v_3, float eta_i_7, float eta_o_6)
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
            BSDFMaterial _S1465 = (fkClosureMaterial((offset_3), (k_5)));
            BSDFMaterial _S1466 = pathMaterial(_S1465, wavelength_10);
            BSDFMaterial _S1467 = blurred(_S1466, blur_3);
            bool _S1468 = neeDecision(_S1467, n_dot_v_3, eta_i_7, eta_o_6);
            nee_0 = _S1468;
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
    MediumSides _S1469;
    (&_S1469)->behind = *behind_1;
    (&_S1469)->front = *front_0;
    (&_S1469)->fillings = fillings_1;
    (&_S1469)->face = face_1;
    return _S1469;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_7, FKMedium * medium_0, uint filling_0, float3  dir_15, FKMedium * outside_0)
{
    float3  _S1470 = surface_7->geometry_n;
    MediumSides _S1471 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_7->geometry_n);
    MediumSides sides_0 = _S1471;
    bool _S1472 = surface_7->encloses;
    if(_S1472)
    {
        (&sides_0)->behind = surface_7->volume;
        *&((&(&sides_0)->fillings)->x) = surface_7->fills;
        bool _S1473 = (dot_0(dir_15, _S1470)) > 0.0f;
        if(_S1473)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_8, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_16, uint depth_4, uint lobe_3, float length_3, float width_2, FKHit * own_3, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1474 = surface_8->geometry_n;
    ShadowContext _S1475 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_8->geometry_n, depth_4, lobe_3, true, length_3, width_2, own_3, fiber_1);
    bool _S1476 = surface_8->encloses;
    ShadowContext context_4;
    if(_S1476)
    {
        FKSurface faced_1 = *surface_8;
        float3  _S1477 = - _S1474;
        float3  _S1478 = _slang_select(turned_0, _S1477,_S1474);
        (&faced_1)->geometry_n = _S1478;
        FKMedium _S1479 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1480 = faced_1;
        FKMedium _S1481 = _S1479;
        MediumSides _S1482 = mediumSides_0(&_S1480, &_S1481, filling_1, dir_16, outside_1);
        ShadowContext _S1483 = ShadowContext_x24init_0(_S1482.behind.extinction, _S1482.front.extinction, _S1482.fillings, _S1474, depth_4, lobe_3, true, length_3, width_2, own_3, fiber_1);
        if(turned_0)
        {
            uint2  _S1484 = _S1482.fillings;
            ShadowContext _S1485 = ShadowContext_x24init_0(_S1482.front.extinction, _S1482.behind.extinction, uint2 {_S1484.y, _S1484.x}, _S1474, depth_4, lobe_3, true, length_3, width_2, own_3, fiber_1);
            context_4 = _S1485;
        }
        else
        {
            context_4 = _S1483;
        }
    }
    else
    {
        context_4 = _S1475;
    }
    return context_4;
}

__device__ __noinline__ float3  closuresBSDF(float3  in_dir_8, float3  out_dir_2, float3  n_12, uint offset_4, uint count_7, float wavelength_11, float blur_4, uint mask_4, float eta_i_8, float eta_o_7, bool refracted_6, uint random_state_11, float * density_6)
{
    float3  _S1486;
    uint i_28;
    FixedArray<float3 , 6>  terms_4;
    FixedArray<float, 6>  pdfs_5;
    for(;;)
    {
        float3  _S1487 = make_float3 (0.0f);
        _S1486 = _S1487;
        FixedArray<float3 , 6>  _S1488 = { { _S1487, _S1487, _S1487, _S1487, _S1487, _S1487 } };
        terms_4[int(0)] = _S1487;
        terms_4[int(1)] = _S1487;
        terms_4[int(2)] = _S1487;
        terms_4[int(3)] = _S1487;
        terms_4[int(4)] = _S1487;
        terms_4[int(5)] = _S1487;
        FixedArray<float, 6>  _S1489 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S1490 = (fkClosureWeight((offset_4), (k_7)));
            float total_3 = total_2 + _S1490;
            uint k_8 = k_7 + 1U;
            k_7 = k_8;
            total_2 = total_3;
        }
        bool _S1491 = !(total_2 > 0.0f);
        if(_S1491)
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
            BSDFMaterial _S1492 = (fkClosureMaterial((offset_4), (k_7)));
            BSDFMaterial _S1493 = pathMaterial(_S1492, wavelength_11);
            BSDFMaterial _S1494 = blurred(_S1493, blur_4);
            Facets _S1495 = drawFacets(in_dir_8, n_12, _S1494, random_state_11);
            FixedArray<float3 , 6>  throughputs_2;
            FixedArray<float, 6>  lp_1;
            BSDF(in_dir_8, out_dir_2, n_12, _S1494, eta_i_8, eta_o_7, refracted_6, _S1495, &throughputs_2, &lp_1);
            float _S1496 = (fkClosureWeight((offset_4), (k_7)));
            uint _S1497 = droppedLobes(mask_4, _S1494);
            i_28 = 0U;
            for(;;)
            {
                if(i_28 < 6U)
                {
                }
                else
                {
                    break;
                }
                bool _S1498 = (lp_1[i_28]) > 0.0f;
                if(_S1498)
                {
                    float3  _S1499 = make_float3 (_S1496) * throughputs_2[i_28] * make_float3 (lp_1[i_28]);
                    bool _S1500 = ((_S1497 >> i_28) & 1U) == 1U;
                    float3  _S1501 = _slang_select(_S1500, _S1487,_S1499);
                    float3  _S1502 = terms_4[i_28] + _S1501;
                    terms_4[i_28] = _S1502;
                    float _S1503 = _S1496 / total_2 * lp_1[i_28];
                    float _S1504 = pdfs_5[i_28] + _S1503;
                    pdfs_5[i_28] = _S1504;
                    float _S1505 = *density_6 + _S1503;
                    *density_6 = _S1505;
                }
                else
                {
                }
                uint i_29 = i_28 + 1U;
                i_28 = i_29;
            }
            uint k_9 = k_7 + 1U;
            k_7 = k_9;
        }
        break;
    }
    i_28 = 0U;
    float3  f_9 = _S1486;
    for(;;)
    {
        if(i_28 < 6U)
        {
        }
        else
        {
            break;
        }
        float3  f_10 = f_9 + terms_4[i_28];
        uint i_30 = i_28 + 1U;
        i_28 = i_30;
        f_9 = f_10;
    }
    return f_9;
}

static __device__ float3  closuresLight_0(float3  in_dir_9, TreeSample * light_2, FKSurface * surface_9, float wavelength_12, float blur_5, uint mask_5, float2  eta_3, bool competing_1)
{
    float3  _S1506 = light_2->dir;
    bool _S1507 = (dot_0(surface_9->geometry_n, - in_dir_9) * dot_0(surface_9->geometry_n, light_2->dir)) <= 0.0f;
    float density_7;
    float3  _S1508 = closuresBSDF(in_dir_9, _S1506, surface_9->smooth_n, surface_9->closure_offset, surface_9->closure_count, wavelength_12, blur_5, mask_5, eta_3.x, eta_3.y, _S1507, surface_9->random_state, &density_7);
    bool _S1509;
    if(competing_1)
    {
        _S1509 = (light_2->density) != 0.0f;
    }
    else
    {
        _S1509 = false;
    }
    float3  _S1510 = _S1508 * light_2->radiance;
    float _S1511 = light_2->density * light_2->density;
    float _S1512 = _S1511 / (_S1511 + density_7 * density_7);
    float _S1513 = _slang_select(_S1509, _S1512,1.0f);
    return _S1510 * make_float3 (_S1513);
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_10, TreeSample * light_3, float3  smooth_n_6, float3  geometry_n_4, BSDFMaterial * material_25, float eta_i_9, float eta_o_8, bool competing_2, Facets * facets_3, uint mask_6)
{
    float3  _S1514 = light_3->dir;
    bool _S1515 = (dot_0(geometry_n_4, - in_dir_10) * dot_0(geometry_n_4, light_3->dir)) <= 0.0f;
    FixedArray<float3 , 6>  throughputs_3;
    FixedArray<float, 6>  pdfs_6;
    BSDF(in_dir_10, _S1514, smooth_n_6, *material_25, eta_i_9, eta_o_8, _S1515, *facets_3, &throughputs_3, &pdfs_6);
    bool _S1516;
    if(competing_2)
    {
        _S1516 = (light_3->density) != 0.0f;
    }
    else
    {
        _S1516 = false;
    }
    float3  _S1517 = make_float3 (0.0f);
    uint _S1518 = droppedLobes(mask_6, *material_25);
    uint i_31 = 0U;
    float3  f_11 = _S1517;
    for(;;)
    {
        if(i_31 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1519 = (pdfs_6[i_31]) > 0.0f;
        bool _S1520;
        if(_S1519)
        {
            _S1520 = ((_S1518 >> i_31) & 1U) == 0U;
        }
        else
        {
            _S1520 = false;
        }
        if(_S1520)
        {
            float3  f_12;
            if(_S1516)
            {
                float _S1521 = light_3->density;
                float _S1522 = pdfs_6[i_31] / light_3->density;
                float3  f_13 = f_11 + throughputs_3[i_31] * make_float3 (pdfs_6[i_31]) / make_float3 (_S1521 * (1.0f + _S1522 * _S1522));
                f_12 = f_13;
            }
            else
            {
                float3  f_14 = f_11 + throughputs_3[i_31] * make_float3 (pdfs_6[i_31]);
                f_12 = f_14;
            }
            f_11 = f_12;
        }
        uint i_32 = i_31 + 1U;
        i_31 = i_32;
    }
    float3  _S1523 = f_11 * light_3->radiance;
    float3  _S1524 = _S1523 * make_float3 (light_3->density);
    float3  _S1525 = _slang_select(_S1516, _S1524,_S1523);
    return _S1525;
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_2, uint random_state_12, bool refracted_7, uint lobe_4, float pdf_6)
{
    SampleBSDF _S1526;
    (&_S1526)->unit_direction = unit_direction_1;
    (&_S1526)->throughput = throughput_2;
    (&_S1526)->random_state = random_state_12;
    (&_S1526)->refracted = refracted_7;
    (&_S1526)->lobe = lobe_4;
    (&_S1526)->pdf = pdf_6;
    return _S1526;
}

struct ClosurePick_0
{
    BSDFMaterial material_26;
    Facets facets_4;
    float total_4;
};

static __device__ ClosurePick_0 ClosurePick_x24init_0(BSDFMaterial * material_27, Facets * facets_5, float total_5)
{
    ClosurePick_0 _S1527;
    (&_S1527)->material_26 = *material_27;
    (&_S1527)->facets_4 = *facets_5;
    (&_S1527)->total_4 = total_5;
    return _S1527;
}

static __device__ __noinline__ ClosurePick_0 closuresPick_0(float3  in_dir_11, float3  smooth_n_7, uint offset_5, uint count_8, float wavelength_13, float blur_6, uint random_state_13)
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
        float _S1528 = (fkClosureWeight((offset_5), (k_10)));
        float total_7 = total_6 + _S1528;
        uint k_11 = k_10 + 1U;
        k_10 = k_11;
        total_6 = total_7;
    }
    float3  _S1529 = make_float3 (0.0f);
    float3  _S1530 = make_float3 (1.0f);
    Facets _S1531 = Facets_x24init_0(_S1529, _S1529);
    BSDFMaterial _S1532 = Material_x24init_0(_S1529, _S1529, 0.0f, 0.0f, 0.0f, 0.0f, _S1529, _S1530, 1.0f, _S1529, _S1529, 0.5f, 0.0f, 0.0f, _S1529, 0.0f, _S1529, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1530, _S1529);
    Facets _S1533 = _S1531;
    ClosurePick_0 _S1534 = ClosurePick_x24init_0(&_S1532, &_S1533, 0.0f);
    ClosurePick_0 picked_0 = _S1534;
    (&picked_0)->total_4 = total_6;
    bool _S1535 = !(total_6 > 0.0f);
    if(_S1535)
    {
        return picked_0;
    }
    Random _S1536 = draw(random_state_13, 2147483650U);
    float _S1537 = _S1536.value * total_6;
    uint pick_2 = 0U;
    float u_3 = _S1537;
    for(;;)
    {
        uint _S1538 = pick_2 + 1U;
        if(_S1538 < count_8)
        {
        }
        else
        {
            break;
        }
        float _S1539 = (fkClosureWeight((offset_5), (pick_2)));
        bool _S1540 = !(u_3 >= _S1539);
        if(_S1540)
        {
            break;
        }
        float u_4 = u_3 - _S1539;
        pick_2 = _S1538;
        u_3 = u_4;
    }
    BSDFMaterial _S1541 = (fkClosureMaterial((offset_5), (pick_2)));
    BSDFMaterial _S1542 = pathMaterial(_S1541, wavelength_13);
    BSDFMaterial _S1543 = blurred(_S1542, blur_6);
    (&picked_0)->material_26 = _S1543;
    Facets _S1544 = drawFacets(in_dir_11, smooth_n_7, (&picked_0)->material_26, random_state_13);
    (&picked_0)->facets_4 = _S1544;
    return picked_0;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_10, float3  n_i_11, float n_i_dot_v_3, BSDFMaterial material_28, Weights w_14, uint random_state_14)
{
    float2  _S1545 = drawPair(random_state_14, 3U);
    float _S1546 = _S1545.x;
    float _S1547 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1546 * _S1546))))));
    float _S1548 = 6.28318548202514648f * _S1545.y;
    float3  _S1549 = tangentToWorld(make_float3 (_S1547 * (F32_cos((_S1548))), _S1546, _S1547 * (F32_sin((_S1548)))), n_i_11);
    float3  _S1550 = _S1549 + v_10;
    float3  _S1551 = ((((_S1550)) * make_float3(rnorm3df(((_S1550)).x, ((_S1550)).y, ((_S1550)).z))));
    float3  _S1552 = sheenVelvetBSDF(_S1549, v_10, _S1551, n_i_11, material_28, w_14);
    float _S1553 = sheenVelvetPDF(_S1546, n_i_dot_v_3, w_14);
    return SampleBSDF_x24init_0(_S1549, _S1552, random_state_14, false, 4U, _S1553);
}

__device__ __forceinline__ SampleBSDF coatSample(float3  in_dir_12, float3  v_11, float3  coat_h_4, CoatFrame coat_frame_5, Weights w_15, uint random_state_15)
{
    float3  _S1554 = reflect_0(in_dir_12, coat_h_4);
    float3  _S1555 = ((((_S1554)) * make_float3(rnorm3df(((_S1554)).x, ((_S1554)).y, ((_S1554)).z))));
    float3  _S1556 = coatBSDF(w_15);
    float _S1557 = coatPDF(v_11, coat_h_4, coat_frame_5, w_15);
    return SampleBSDF_x24init_0(_S1555, _S1556, random_state_15, false, 5U, _S1557);
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1558 = (F32_sqrt((random_1_0)));
    float _S1559 = 6.28318548202514648f * random_2_0;
    float _S1560 = _S1558 * (F32_cos((_S1559)));
    float _S1561 = _S1558 * (F32_sin((_S1559)));
    float _S1562 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1560 * _S1560 - _S1561 * _S1561))))));
    return make_float3 (_S1560, _S1562, _S1561);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_5, float3  n_i_12, float n_i_dot_v_4, BSDFMaterial material_29, Weights w_16, uint random_state_16)
{
    float2  _S1563 = drawPair(random_state_16, 3U);
    float3  _S1564 = sampleCosWeightedHemisphere(_S1563.x, _S1563.y);
    bool _S1565 = u_5 < (w_16.p_diffuse * w_16.translucent_share);
    float _S1566 = _S1564.y;
    float _S1567 = - _S1566;
    float _S1568 = _slang_select(_S1565, _S1567,_S1566);
    float3  _S1569 = tangentToWorld(make_float3 (_S1564.x, _S1568, _S1564.z), n_i_12);
    float3  _S1570 = diffuseBSDF(_S1569, n_i_12, material_29, w_16);
    float _S1571 = diffusePDF(_S1568, n_i_dot_v_4, material_29, w_16);
    return SampleBSDF_x24init_0(_S1569, _S1570, random_state_16, _S1565, 0U, _S1571);
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_13, ToonProfile profile_3, Weights w_17, uint random_state_17)
{
    float2  _S1572 = drawPair(random_state_17, 3U);
    float _S1573 = _S1572.x * profile_3.norm / 6.28318548202514648f;
    float core_0;
    if(profile_3.glossy)
    {
        float _S1574 = (F32_acos((clamp_0(1.0f - _S1573, -1.0f, 1.0f))));
        core_0 = _S1574;
    }
    else
    {
        float _S1575 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1573)))), (1.0f))))));
        core_0 = _S1575;
    }
    float _S1576 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1577 = core_0 < (profile_3.a);
    float _S1578 = _slang_select(_S1577, core_0,_S1576);
    float t_11 = _S1578;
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
        float _S1579 = toonP(t_11, profile_3.a, profile_3.s);
        float _S1580 = _S1579 * (F32_sin((t_11)));
        float _S1581 = (F32_cos((t_11)));
        float _S1582 = _slang_select(profile_3.glossy, 1.0f,_S1581);
        float _S1583 = _S1580 * _S1582;
        float _S1584 = toonIntegral(t_11, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1585 = (_S1584 - _S1573) / _S1583;
        bool _S1586 = _S1583 > 0.0f;
        float _S1587 = _slang_select(_S1586, _S1585,0.0f);
        float _S1588 = clamp_0(t_11 - _S1587, 0.0f, profile_3.b);
        int k_13 = k_12 + int(1);
        t_11 = _S1588;
        k_12 = k_13;
    }
    float _S1589 = 6.28318548202514648f * _S1572.y;
    float _S1590 = (F32_sin((t_11)));
    float3  _S1591 = tangentToWorld(make_float3 (_S1590 * (F32_cos((_S1589))), (F32_cos((t_11))), _S1590 * (F32_sin((_S1589)))), profile_3.axis);
    float3  _S1592 = toonBSDF(_S1591, n_i_13, profile_3, w_17);
    bool _S1593 = (dot_0(n_i_13, _S1591)) < 0.0f;
    float _S1594 = toonPDF(_S1591, n_i_13, profile_3, w_17);
    return SampleBSDF_x24init_0(_S1591, _S1592, random_state_17, _S1593, 6U, _S1594);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_2, float3  n_i_14, float alpha_7, AnisotropicFrame frame_5, BSDFMaterial material_30, Weights w_18, float pdf_h_2, float eta_i_10, float eta_o_9, uint random_state_18)
{
    float _S1595 = maskingG1(w_18.refracted, n_i_14, -1.0f, alpha_7, frame_5);
    float3  _S1596 = refractBSDF(_S1595, material_30, w_18);
    float _S1597 = refractPDF(dot_0(w_18.refracted, ggx_n_2), pdf_h_2, w_18, eta_i_10, eta_o_9);
    return SampleBSDF_x24init_0(w_18.refracted, _S1596, random_state_18, true, 1U, _S1597);
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_13, float3  ggx_n_3, float3  n_i_15, float alpha_8, AnisotropicFrame frame_6, Weights w_19, float pdf_h_3, uint random_state_19)
{
    float3  _S1598 = reflect_0(in_dir_13, ggx_n_3);
    float3  _S1599 = ((((_S1598)) * make_float3(rnorm3df(((_S1598)).x, ((_S1598)).y, ((_S1598)).z))));
    float _S1600 = maskingG1(_S1599, n_i_15, 1.0f, alpha_8, frame_6);
    float3  _S1601 = reflectBSDF(_S1600, w_19);
    float _S1602 = reflectPDF(pdf_h_3, w_19);
    return SampleBSDF_x24init_0(_S1599, _S1601, random_state_19, false, 2U, _S1602);
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_14, float3  n_13, BSDFMaterial material_31, float eta_i_11, float eta_o_10, Facets facets_6, uint random_init_0, float2  screen_space_0)
{
    float3  _S1603 = negate_0(in_dir_14);
    float _S1604 = dot_0(n_13, _S1603);
    float _S1605 = sign_0(_S1604);
    float3  n_i_16 = n_13 * make_float3 (_S1605);
    float _S1606 = (F32_abs((_S1604)));
    float _S1607 = material_31.roughness;
    float _S1608 = _S1607 * _S1607;
    AnisotropicFrame _S1609 = anisotropicFrame(material_31, n_i_16);
    SheenProfile _S1610 = sheenProfile(_S1603, n_i_16, material_31);
    CoatFrame _S1611 = coatFrame(material_31, n_i_16);
    float3  _S1612 = coatSeries(_S1611, material_31);
    Weights _S1613 = lobeWeights(in_dir_14, _S1603, n_i_16, facets_6.h, facets_6.coat_h, facets_6.h, facets_6.coat_h, _S1609, _S1610, _S1611, _S1612, material_31, eta_i_11, eta_o_10);
    Random _S1614 = draw(random_init_0, 2U);
    bool _S1615 = (_S1614.value) < (_S1613.p_sheen_velvet);
    if(_S1615)
    {
        SampleBSDF _S1616 = sheenVelvetSample(_S1603, n_i_16, _S1606, material_31, _S1613, _S1614.state);
        return _S1616;
    }
    float _S1617 = _S1614.value - _S1613.p_sheen_velvet;
    bool _S1618 = _S1617 < (_S1613.p_coat);
    if(_S1618)
    {
        SampleBSDF _S1619 = coatSample(in_dir_14, _S1603, facets_6.coat_h, _S1611, _S1613, _S1614.state);
        return _S1619;
    }
    float _S1620 = _S1617 - _S1613.p_coat;
    bool _S1621 = _S1620 < (_S1613.p_diffuse);
    if(_S1621)
    {
        SampleBSDF _S1622 = diffuseSample(_S1620, n_i_16, _S1606, material_31, _S1613, _S1614.state);
        return _S1622;
    }
    bool _S1623 = _S1620 < (_S1613.p_diffuse + _S1613.p_toon);
    if(_S1623)
    {
        ToonProfile _S1624 = toonProfile(_S1603, n_i_16, material_31);
        SampleBSDF _S1625 = toonSample(n_i_16, _S1624, _S1613, _S1614.state);
        return _S1625;
    }
    float _S1626 = vndfPDF(_S1603, facets_6.h, n_i_16, _S1606, _S1608, _S1609, _S1613.v_dot_h);
    bool _S1627 = (_S1620 - _S1613.p_toon) < (_S1613.p_diffuse + _S1613.p_refract);
    if(_S1627)
    {
        SampleBSDF _S1628 = refractSample(facets_6.h, n_i_16, _S1608, _S1609, material_31, _S1613, _S1626, eta_i_11, eta_o_10, _S1614.state);
        return _S1628;
    }
    SampleBSDF _S1629 = reflectSample(in_dir_14, facets_6.h, n_i_16, _S1608, _S1609, _S1613, _S1626, _S1614.state);
    return _S1629;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_15, float3  out_dir_3, float3  n_14, float eta_i_12, float eta_o_11)
{
    float3  _S1630 = negate_0(in_dir_15);
    float3  _S1631 = negate_0(make_float3 (eta_i_12) * _S1630 + make_float3 (eta_o_11) * out_dir_3);
    float3  _S1632 = ((((_S1631)) * make_float3(rnorm3df(((_S1631)).x, ((_S1631)).y, ((_S1631)).z))));
    float _S1633 = sign_0(dot_0(n_14, _S1630));
    float _S1634 = sign_0(dot_0(_S1631, n_14 * make_float3 (_S1633)));
    return _S1632 * make_float3 (_S1634);
}

static __device__ __noinline__ float closuresDensity_0(float3  in_dir_16, float3  out_dir_4, float3  n_15, uint offset_6, uint count_9, float wavelength_14, float blur_7, float eta_i_13, float eta_o_12, bool refracted_8, uint random_state_20)
{
    float density_8;
    FixedArray<float3 , 6>  terms_5;
    FixedArray<float, 6>  pdfs_7;
    for(;;)
    {
        float3  _S1635 = make_float3 (0.0f);
        FixedArray<float3 , 6>  _S1636 = { { _S1635, _S1635, _S1635, _S1635, _S1635, _S1635 } };
        terms_5[int(0)] = _S1635;
        terms_5[int(1)] = _S1635;
        terms_5[int(2)] = _S1635;
        terms_5[int(3)] = _S1635;
        terms_5[int(4)] = _S1635;
        terms_5[int(5)] = _S1635;
        FixedArray<float, 6>  _S1637 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S1638 = (fkClosureWeight((offset_6), (k_14)));
            float total_9 = total_8 + _S1638;
            uint k_15 = k_14 + 1U;
            k_14 = k_15;
            total_8 = total_9;
        }
        bool _S1639 = !(total_8 > 0.0f);
        if(_S1639)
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
            BSDFMaterial _S1640 = (fkClosureMaterial((offset_6), (k_14)));
            BSDFMaterial _S1641 = pathMaterial(_S1640, wavelength_14);
            BSDFMaterial _S1642 = blurred(_S1641, blur_7);
            Facets _S1643 = drawFacets(in_dir_16, n_15, _S1642, random_state_20);
            FixedArray<float3 , 6>  throughputs_4;
            FixedArray<float, 6>  lp_2;
            BSDF(in_dir_16, out_dir_4, n_15, _S1642, eta_i_13, eta_o_12, refracted_8, _S1643, &throughputs_4, &lp_2);
            float _S1644 = (fkClosureWeight((offset_6), (k_14)));
            uint _S1645 = droppedLobes(0U, _S1642);
            uint i_33 = 0U;
            density_8 = density_9;
            for(;;)
            {
                if(i_33 < 6U)
                {
                }
                else
                {
                    break;
                }
                bool _S1646 = (lp_2[i_33]) > 0.0f;
                if(_S1646)
                {
                    float3  _S1647 = make_float3 (_S1644) * throughputs_4[i_33] * make_float3 (lp_2[i_33]);
                    bool _S1648 = ((_S1645 >> i_33) & 1U) == 1U;
                    float3  _S1649 = _slang_select(_S1648, _S1635,_S1647);
                    float3  _S1650 = terms_5[i_33] + _S1649;
                    terms_5[i_33] = _S1650;
                    float _S1651 = _S1644 / total_8 * lp_2[i_33];
                    float _S1652 = pdfs_7[i_33] + _S1651;
                    pdfs_7[i_33] = _S1652;
                    float density_10 = density_8 + _S1651;
                    density_8 = density_10;
                }
                else
                {
                }
                uint i_34 = i_33 + 1U;
                i_33 = i_34;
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

__device__ bool suffixWithin(uint counts_6, uint suffix_0, uint limits_1)
{
    uint _S1653 = insertBits_0(suffix_0, 0U, 24U, 5U);
    uint _S1654 = (limits_1 | 545392672U) - (counts_6 & 3749574623U) - _S1653;
    uint _S1655 = extractBits_0(counts_6, 24U, 5U);
    uint _S1656 = extractBits_0(suffix_0, 24U, 5U);
    bool _S1657 = _S1655 == _S1656;
    bool _S1658;
    if(_S1657)
    {
        _S1658 = (_S1654 & 545392672U) == 545392672U;
    }
    else
    {
        _S1658 = false;
    }
    return _S1658;
}

__device__ uint bounceKind(uint lobe_5, bool through_3)
{
    bool _S1659 = lobe_5 == 0U;
    bool _S1660;
    if(_S1659)
    {
        _S1660 = true;
    }
    else
    {
        _S1660 = lobe_5 == 4U;
    }
    if(_S1660)
    {
        _S1660 = true;
    }
    else
    {
        _S1660 = lobe_5 == 6U;
    }
    uint _S1661 = _slang_select(_S1660, 0U,6U);
    bool _S1662 = lobe_5 == 1U;
    if(_S1662)
    {
        _S1660 = true;
    }
    else
    {
        _S1660 = through_3;
    }
    uint _S1663 = _slang_select(_S1660, 12U,_S1661);
    return _S1663;
}

static __device__ bool boundsVolume_0(FKSurface * surface_10)
{
    return surface_10->encloses;
}

static __device__ Shift walk_0(Domain * dom_8, Reservoir * r_9, bool replay_2, float scale_4, Selection * sel_8)
{
    bool passed_0;
    bool collides_0;
    bool turned_1;
    uint b_7;
    uint counts_7;
    uint layer_1;
    bool is_inside_5;
    bool layered_0;
    bool diffused_0;
    bool viewed_0;
    bool _S1664;
    bool _S1665;
    float3  spectral_weight_1;
    float3  throughput_3;
    float3  chain_throughput_1;
    float density_11;
    float spread_1;
    float width_3;
    float min_pdf_2;
    float sky_pdf_1;
    float wavelength_15;
    float threshold_0;
    int _S1666;
    Shift ended_0;
    uint counts_8;
    float density_12;
    float spread_2;
    float width_4;
    float min_pdf_3;
    float sky_pdf_2;
    uint b_8;
    float spread_3;
    float width_5;
    float3  _S1667 = make_float3 (0.0f);
    Shift _S1668 = Shift_x24init_0(_S1667, 0.0f);
    uint _S1669 = r_9->path;
    uint _S1670 = extractBits_0(r_9->path, 0U, 5U);
    uint _S1671 = extractBits_0(_S1669, 5U, 5U);
    uint _S1672 = extractBits_0(_S1669, 10U, 2U);
    uint _S1673 = extractBits_0(_S1669, 12U, 3U);
    uint _S1674 = _S1671 - 1U;
    bool _S1675 = _S1673 == 3U;
    uint _S1676 = _slang_select(_S1675, 1U,0U);
    uint _S1677 = _S1670 + _S1676;
    bool _S1678 = _S1672 == 0U;
    uint _S1679 = _slang_select(_S1678, _S1677,_S1674);
    FKHit _S1680 = (fcptReservoirHit((*r_9)));
    float3  _S1681 = dom_8->x0;
    float3  _S1682 = dom_8->x1 - dom_8->x0;
    float3  _S1683 = ((((_S1682)) * make_float3(rnorm3df(((_S1682)).x, ((_S1682)).y, ((_S1682)).z))));
    FKRay _S1684 = Ray_x24init_0(dom_8->x1, _S1683);
    FKRay ray_3 = _S1684;
    FKHit hit_4 = dom_8->hit;
    float3  scatter_in_0 = _S1667;
    float3  throughput_4 = make_float3 (1.0f);
    float3  weight_2 = throughput_4;
    float3  glowed_0 = _S1667;
    float3  extinction_in_0 = _S1667;
    float g_in_0 = 0.0f;
    uint filling_2 = 4294967295U;
    float _S1685 = dom_8->spread;
    float _S1686 = dom_8->width;
    float _S1687 = length_0(_S1682);
    NEEVertex _S1688 = NEEVertex_x24init_0(true, 0.0f, _S1667, _S1667, _S1667);
    NEEVertex nee_vertex_1 = _S1688;
    Vertex _S1689 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    Vertex prev_1 = _S1689;
    Reservoir _S1690 = (Reservoir{});
    Reservoir chain_1 = _S1690;
    uint _S1691 = r_9->seed;
    (&chain_1)->seed = r_9->seed;
    uint _S1692 = extractBits_0(_S1669, 24U, 8U);
    uint _S1693 = insertBits_0(0U, _S1692, 24U, 8U);
    (&chain_1)->path = _S1693;
    uint _S1694 = (fcptMaxBounces());
    bool _S1695 = !sel_8->sums;
    uint last_b_0;
    if(_S1695)
    {
        uint _S1696 = (U32_min((_S1694), (30U)));
        last_b_0 = _S1696;
    }
    else
    {
        last_b_0 = _S1694;
    }
    float _S1697 = (fcptFilterGlossy());
    float _S1698 = 1.0f / _S1697;
    float _S1699 = (fcptFilterGlossy());
    bool _S1700 = _S1699 > 0.0f;
    float _S1701 = _slang_select(_S1700, _S1698,4.294967296e+09f);
    uint _S1702 = (fcptCaustics());
    bool _S1703 = (_S1702 & 1U) != 0U;
    uint _S1704 = _slang_select(_S1703, 0U,36U);
    bool _S1705 = (_S1702 & 2U) != 0U;
    uint _S1706 = _slang_select(_S1705, 0U,2U);
    uint _S1707 = _S1704 | _S1706;
    uint _S1708 = (fcptBounceLimits());
    uint _S1709 = extractBits_0(_S1708, 24U, 5U);
    bool _S1710 = _S1709 > 0U;
    uint limits_2;
    if(_S1710)
    {
        uint limits_3 = _S1708 - 16777216U;
        limits_2 = limits_3;
    }
    else
    {
        limits_2 = _S1708;
    }
    (&ray_3)->origin = _S1681;
    (&hit_4)->distance = _S1687;
    FKMedium _S1711 = (fcptCameraMedium(((&ray_3)->unit_direction), ((&hit_4)->distance), (&filling_2)));
    uint _S1712 = filling_2;
    bool _S1713 = (fcptVaryingUsed());
    uint _S1714 = _slang_select(_S1713, _S1712,4294967295U);
    filling_2 = _S1714;
    scatter_in_0 = _S1711.scatter;
    extinction_in_0 = _S1711.extinction;
    g_in_0 = _S1711.g;
    Reservoir _S1715 = chain_1;
    uint _S1716 = filling_2;
    for(;;)
    {
        bool _S1717 = (fcptVaryingUsed());
        if(_S1717)
        {
            passed_0 = _S1716 != 4294967295U;
        }
        else
        {
            passed_0 = false;
        }
        if(passed_0)
        {
            float _S1718 = (fcptMajorant((_S1716)));
            bool _S1719 = _S1718 > 0.0f;
            collides_0 = _S1719;
        }
        else
        {
            bool _S1720 = any_1(scatter_in_0 > make_float3 (0.0f));
            collides_0 = _S1720;
        }
        if(replay_2)
        {
            turned_1 = 4294967295U == _S1679;
        }
        else
        {
            turned_1 = false;
        }
        if(turned_1)
        {
            turned_1 = _S1672 == 1U;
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
            ended_0 = _S1668;
            min_pdf_2 = 4.294967296e+09f;
            counts_7 = 0U;
            sky_pdf_1 = 0.0f;
            spread_1 = _S1685;
            width_3 = _S1686;
            density_11 = 1.0f;
            throughput_3 = throughput_4;
            b_7 = 4294967295U;
            passed_0 = true;
            break;
        }
        bool _S1721 = (&prev_1)->rough;
        if(_S1721)
        {
            turned_1 = !collides_0;
        }
        else
        {
            turned_1 = false;
        }
        (&prev_1)->rough = turned_1;
        uint _S1722 = stream(_S1691, 384U);
        uint tracking_0 = _S1722;
        weight_2 = throughput_4;
        glowed_0 = _S1667;
        b_7 = 4294967295U;
        spectral_weight_1 = throughput_4;
        density_11 = 1.0f;
        counts_7 = 0U;
        spread_1 = _S1685;
        width_3 = _S1686;
        min_pdf_2 = 4.294967296e+09f;
        sky_pdf_1 = 0.0f;
        for(;;)
        {
            if(((&hit_4)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S1666 = int(1);
                break;
            }
            float _S1723 = (&hit_4)->distance;
            if(passed_0)
            {
                float3  _S1724 = (&ray_3)->origin;
                float3  _S1725 = (&ray_3)->unit_direction;
                float _S1726 = (&hit_4)->distance;
                bool _S1727 = b_7 == 4294967295U;
                uint _S1728 = _slang_select(_S1727, 0U,b_7);
                uint _S1729 = (&prev_1)->lobe;
                uint _S1730 = _slang_select(_S1727, 3U,_S1729);
                float _S1731 = (fcptTrackMedium((_S1716), (_S1724), (_S1725), (_S1726), (&tracking_0), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1728), (_S1730), (_S1727)));
                wavelength_15 = _S1731;
            }
            else
            {
                if(collides_0)
                {
                    uint _S1732 = noiseAddress(_S1691, b_7);
                    Random _S1733 = draw(_S1732, 10U);
                    float _S1734 = 3.0f * _S1733.value;
                    uint _S1735 = (U32_min((uint(_S1734)), (2U)));
                    float _S1736 = - (F32_log((1.0f - (_S1734 - float(_S1735))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S1735);
                    wavelength_15 = _S1736;
                }
                else
                {
                    wavelength_15 = _S1723;
                }
            }
            bool _S1737 = !(wavelength_15 < ((&hit_4)->distance));
            if(_S1737)
            {
                _S1666 = int(1);
                break;
            }
            fcptScattered((scatter_in_0), (extinction_in_0));
            if(passed_0)
            {
                turned_1 = !replay_2;
            }
            else
            {
                turned_1 = false;
            }
            if(turned_1)
            {
                is_inside_5 = (b_7 + 1U) <= last_b_0;
            }
            else
            {
                is_inside_5 = false;
            }
            if(is_inside_5)
            {
                float3  _S1738 = pathColor(spectral_weight_1 * glowed_0, throughput_4, 0.0f);
                float3  _S1739 = _S1738 / make_float3 (density_11);
                float3  _S1740 = sel_8->glow + _S1739;
                sel_8->glow = _S1740;
            }
            else
            {
            }
            glowed_0 = _S1667;
            uint b_9 = b_7 + 1U;
            bool _S1741 = b_9 > last_b_0;
            if(_S1741)
            {
                layered_0 = true;
            }
            else
            {
                bool _S1742 = withinLimits(counts_7, limits_2);
                layered_0 = !_S1742;
            }
            if(layered_0)
            {
                _S1666 = int(0);
                ended_0 = _S1668;
                wavelength_15 = spread_1;
                threshold_0 = width_3;
                throughput_3 = spectral_weight_1;
                layer_1 = b_9;
                break;
            }
            float3  _S1743 = (&ray_3)->origin + make_float3 (wavelength_15) * (&ray_3)->unit_direction;
            (&ray_3)->origin = _S1743;
            bool _S1744 = !passed_0;
            if(_S1744)
            {
                float3  _S1745 = flightWeight_0(scatter_in_0, extinction_in_0, wavelength_15, true);
                float3  _S1746 = spectral_weight_1 * _S1745;
                throughput_3 = _S1746;
            }
            else
            {
                float3  _S1747 = spectral_weight_1 * weight_2;
                throughput_3 = _S1747;
            }
            uint _S1748 = stream(_S1691, b_9 + 320U);
            tracking_0 = _S1748;
            weight_2 = throughput_4;
            float width_6 = width_3 + spread_1 * wavelength_15;
            float _S1749 = spread_1 + 3.14159274101257324f;
            bool _S1750 = !replay_2;
            if(_S1750)
            {
                diffused_0 = true;
            }
            else
            {
                bool _S1751 = b_9 == _S1679;
                if(_S1751)
                {
                    diffused_0 = _S1744;
                }
                else
                {
                    diffused_0 = false;
                }
            }
            if(diffused_0)
            {
                float3  _S1752 = (&ray_3)->origin;
                float3  _S1753 = (&ray_3)->unit_direction;
                float3  _S1754 = (&ray_3)->unit_direction;
                uint _S1755 = noiseAddress(_S1691, b_9);
                float3  _S1756 = extinction_in_0;
                float3  _S1757 = extinction_in_0;
                uint2  _S1758 = make_uint2 (_S1716);
                float3  _S1759 = (&ray_3)->unit_direction;
                uint _S1760 = arrivalLobe_0(b_9, (&prev_1)->lobe);
                FKHit _S1761 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1762 = _S1761;
                ShadowContext _S1763 = ShadowContext_x24init_0(_S1756, _S1757, _S1758, _S1759, b_9, _S1760, false, wavelength_15, width_6, &_S1762, false);
                ShadowContext _S1764 = _S1763;
                TreeSample _S1765 = sampleLightTree_0(_S1752, _S1753, _S1754, 0.0f, true, _S1755, &_S1764, b_9);
                float _S1766 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S1765.dir));
                bool _S1767 = b_9 < last_b_0;
                if(_S1767)
                {
                    viewed_0 = (_S1765.density) > 0.0f;
                }
                else
                {
                    viewed_0 = false;
                }
                float _S1768 = _slang_select(viewed_0, _S1766,0.0f);
                float3  _S1769 = throughput_3 * _S1765.radiance;
                float _S1770 = powerHeuristic(_S1765.density, _S1768);
                float3  _S1771 = pathColor(_S1769 * make_float3 (_S1766 * _S1770), throughput_4, 0.0f);
                chain_throughput_1 = _S1771;
            }
            else
            {
                chain_throughput_1 = _S1667;
            }
            if(replay_2)
            {
                viewed_0 = b_9 == _S1679;
            }
            else
            {
                viewed_0 = false;
            }
            if(viewed_0)
            {
                bool _S1772 = _S1672 == 2U;
                if(_S1772)
                {
                    float _S1773 = resamplingTarget(chain_throughput_1);
                    passed_0 = _S1773 > 0.0f;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    Shift _S1774 = Shift_x24init_0(chain_throughput_1, 1.0f);
                    _S1666 = int(0);
                    ended_0 = _S1774;
                    wavelength_15 = _S1749;
                    threshold_0 = width_6;
                    layer_1 = b_9;
                    break;
                }
                _S1666 = int(0);
                ended_0 = _S1668;
                wavelength_15 = _S1749;
                threshold_0 = width_6;
                layer_1 = b_9;
                break;
            }
            if(replay_2)
            {
                _S1664 = b_9 >= last_b_0;
            }
            else
            {
                _S1664 = false;
            }
            if(_S1664)
            {
                _S1666 = int(0);
                ended_0 = _S1668;
                wavelength_15 = _S1749;
                threshold_0 = width_6;
                layer_1 = b_9;
                break;
            }
            if(_S1750)
            {
                Reservoir candidate_4 = _S1715;
                uint _S1775 = extractBits_0(_S1715.path, 24U, 8U);
                uint _S1776 = insertBits_0(0U, _S1775, 24U, 8U);
                uint _S1777 = extractBits_0(_S1715.path, 10U, 2U);
                bool _S1778 = _S1777 == 1U;
                if(_S1778)
                {
                    float3  _S1779 = safeDivide(chain_throughput_1, _S1667);
                    (&candidate_4)->radiance = _S1779;
                    bool _S1780 = blurs(_S1701, min_pdf_2);
                    uint _S1781 = suffixBounces(counts_7, _S1715.bounces, false, _S1780);
                    (&candidate_4)->bounces = _S1781;
                }
                else
                {
                    uint _S1782 = insertBits_0(_S1776, b_9 + 1U, 5U, 5U);
                    uint _S1783 = insertBits_0(_S1782, 2U, 10U, 2U);
                    (&candidate_4)->path = _S1783;
                }
                Reservoir _S1784 = withEnd(candidate_4, 0U, b_9, chain_throughput_1, counts_7);
                offer(sel_8, _S1784, chain_throughput_1 * make_float3 (scale_4) / make_float3 (density_11));
                float _S1785 = survivalProbability(abs_0(throughput_3), density_11);
                bool _S1786 = b_9 >= last_b_0;
                if(_S1786)
                {
                    _S1665 = true;
                }
                else
                {
                    bool _S1787 = _S1785 < 1.0f;
                    if(_S1787)
                    {
                        uint _S1788 = noiseAddress(_S1691, b_9);
                        Random _S1789 = draw(_S1788, 8U);
                        _S1665 = _S1785 < (_S1789.value);
                    }
                    else
                    {
                        _S1665 = false;
                    }
                }
                if(_S1665)
                {
                    _S1666 = int(0);
                    ended_0 = _S1668;
                    wavelength_15 = _S1749;
                    threshold_0 = width_6;
                    layer_1 = b_9;
                    break;
                }
                float _S1790 = density_11 * _S1785;
                density_11 = _S1790;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S1791 = noiseAddress(_S1691, b_9);
            float3  _S1792 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S1791, &phase_pdf_0);
            (&ray_3)->unit_direction = _S1792;
            uint _S1793 = taken(counts_7, 18U);
            float _S1794 = (F32_min((min_pdf_2), (phase_pdf_0)));
            NEEVertex _S1795 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_3)->origin, _S1667, (&ray_3)->origin);
            nee_vertex_1 = _S1795;
            Vertex _S1796 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_1 = _S1796;
            float _S1797 = (&prev_1)->pdf;
            FKRay _S1798 = ray_3;
            FKHit _S1799 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S1800 = (fcptTraverseInstanceBVH((_S1798), (true), (4.294967296e+09f), (false), (_S1799), (false)));
            hit_4 = _S1800;
            b_7 = b_9;
            spectral_weight_1 = throughput_3;
            counts_7 = _S1793;
            spread_1 = _S1749;
            width_3 = width_6;
            min_pdf_2 = _S1794;
            sky_pdf_1 = _S1797;
        }
        if(_S1666 != int(1))
        {
            spread_1 = wavelength_15;
            width_3 = threshold_0;
            b_7 = layer_1;
            passed_0 = true;
            break;
        }
        ended_0 = _S1668;
        throughput_3 = spectral_weight_1;
        passed_0 = false;
        break;
    }
    if(passed_0)
    {
        return ended_0;
    }
    bool _S1801 = b_7 == 4294967295U;
    bool _S1802 = ((&hit_4)->instance_index) == 4294967295U;
    if(_S1802)
    {
        bool _S1803 = blurs(_S1701, min_pdf_2);
        Reservoir _S1804 = chain_1;
        FKRay _S1805 = ray_3;
        Vertex _S1806 = prev_1;
        NEEVertex _S1807 = nee_vertex_1;
        Shift _S1808 = escape_0(r_9, replay_2, _S1679, _S1672, _S1670, _S1673, scale_4, _S1693, &_S1804, _S1667, b_7, &_S1805, throughput_3, density_11, &_S1806, &_S1807, sky_pdf_1, throughput_4, 0.0f, counts_7, _S1803, sel_8);
        return _S1808;
    }
    FKHit _S1809 = hit_4;
    uint _S1810 = filling_2;
    float3  _S1811 = scatter_in_0;
    float3  _S1812 = extinction_in_0;
    float3  _S1813 = weight_2;
    float3  _S1814 = glowed_0;
    float3  _S1815 = (&ray_3)->origin + make_float3 (_S1809.distance) * (&ray_3)->unit_direction;
    (&ray_3)->origin = _S1815;
    bool _S1816 = (fcptVaryingUsed());
    if(_S1816)
    {
        passed_0 = _S1810 != 4294967295U;
    }
    else
    {
        passed_0 = false;
    }
    if(passed_0)
    {
        bool _S1817 = !replay_2;
        if(_S1817)
        {
            float3  _S1818 = pathColor(throughput_3 * _S1814, throughput_4, 0.0f);
            float3  _S1819 = _S1818 / make_float3 (density_11);
            float3  _S1820 = sel_8->glow + _S1819;
            sel_8->glow = _S1820;
        }
        else
        {
        }
        float3  _S1821 = throughput_3 * _S1813;
        throughput_3 = _S1821;
    }
    else
    {
        bool _S1822 = any_1(_S1812 > _S1667);
        if(_S1822)
        {
            float3  _S1823 = flightWeight_0(_S1811, _S1812, _S1809.distance, false);
            float3  _S1824 = throughput_3 * _S1823;
            throughput_3 = _S1824;
        }
        else
        {
        }
    }
    float width_7 = width_3 + spread_1 * _S1809.distance;
    float2  _S1825 = dom_8->raster;
    uint _S1826 = b_7 + 1U;
    float2  raster_1 = _S1825;
    b_7 = _S1826;
    layer_1 = 0U;
    width_3 = width_7;
    passed_0 = false;
    wavelength_15 = 0.0f;
    threshold_0 = 0.0f;
    turned_1 = false;
    is_inside_5 = false;
    layered_0 = false;
    spectral_weight_1 = throughput_4;
    diffused_0 = false;
    uint passed_through_0 = 0U;
    chain_throughput_1 = _S1667;
    float3  reconnection_0 = _S1667;
    viewed_0 = _S1801;
    for(;;)
    {
        float2  _S1827 = make_float2 (-1.0f);
        bool _S1828 = (fcptLampsUsed());
        if(_S1828)
        {
            collides_0 = ((&hit_4)->is_point_light) == 1U;
        }
        else
        {
            collides_0 = false;
        }
        if(replay_2)
        {
            _S1664 = b_7 == _S1670;
        }
        else
        {
            _S1664 = false;
        }
        if(_S1664)
        {
            bool _S1829 = _S1673 == 4U;
            uint _S1830 = _slang_select(_S1829, 1U,0U);
            uint _S1831 = _S1670 + _S1830;
            bool _S1832 = _S1673 == 1U;
            if(_S1832)
            {
                _S1665 = true;
            }
            else
            {
                _S1665 = _S1673 == 2U;
            }
            uint _S1833 = _slang_select(_S1665, 1U,0U);
            _S1665 = _S1831 > (last_b_0 + _S1833);
        }
        else
        {
            _S1665 = false;
        }
        if(_S1665)
        {
            return _S1668;
        }
        bool _S1834;
        if(replay_2)
        {
            _S1834 = _S1672 == 1U;
        }
        else
        {
            _S1834 = false;
        }
        bool _S1835;
        if(_S1834)
        {
            _S1835 = b_7 == _S1671;
        }
        else
        {
            _S1835 = false;
        }
        bool _S1836;
        if(_S1835)
        {
            bool _S1837 = ((&hit_4)->instance_index) != (_S1680.instance_index);
            if(_S1837)
            {
                _S1836 = true;
            }
            else
            {
                _S1836 = ((&hit_4)->triangle_index) != (_S1680.triangle_index);
            }
        }
        else
        {
            _S1836 = false;
        }
        if(_S1836)
        {
            return _S1668;
        }
        FKMedium _S1838 = Medium_x24init_0(_S1667, _S1667, 0.0f);
        BSDFMaterial _S1839 = Material_x24init_0(_S1667, _S1667, 0.0f, 0.0f, 0.0f, 0.0f, _S1667, throughput_4, 1.0f, _S1667, _S1667, 0.5f, 0.0f, 0.0f, _S1667, 0.0f, _S1667, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, throughput_4, _S1667);
        FKMedium _S1840 = _S1838;
        FKSurface _S1841 = Surface_x24init_0(_S1667, _S1667, 0.0f, &_S1839, false, 0U, 1.0f, false, &_S1840, 4294967295U, _S1667, 0U, 0U);
        FKSurface surface_11 = _S1841;
        bool _S1842 = !collides_0;
        bool scatter_2;
        bool is_inside_6;
        float3  throughput_5;
        float3  front_n_0;
        float geometry_density_0;
        if(_S1842)
        {
            uint _S1843 = noiseAddress(_S1691, b_7);
            uint _S1844 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            FKSurface _S1845 = (fcptSurfaceAtPath((hit_4), ((&ray_3)->origin), (_S1843), (width_3), (layer_1), (b_7), (_S1844), ((&ray_3)->unit_direction), (raster_1)));
            surface_11 = _S1845;
            float3  _S1846 = (&(&surface_11)->material)->emissive;
            float3  _S1847 = _slang_select(passed_0, _S1667,_S1846);
            (&(&surface_11)->material)->emissive = _S1847;
            uint _S1848 = noiseAddress(_S1691, b_7);
            Random _S1849 = draw(_S1848, 9U);
            FKSurface _S1850 = surface_11;
            FKSurface _S1851 = uncovered_0(&_S1850, _S1849.value);
            surface_11 = _S1851;
            float3  _S1852 = (&surface_11)->smooth_n;
            float _S1853 = facingSign((&(&surface_11)->material)->transmission, (&surface_11)->geometry_n, (&ray_3)->unit_direction);
            bool _S1854 = _S1853 < 0.0f;
            bool _S1855 = ((&(&surface_11)->material)->transmission) > 0.0f;
            if(_S1855)
            {
                bool _S1856 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                scatter_2 = _S1856;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1857 = surface_11;
            FKSurface _S1858 = facingRay_0(&_S1857, (&ray_3)->unit_direction);
            surface_11 = _S1858;
            if(passed_0)
            {
                bool _S1859 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                is_inside_6 = _S1859;
            }
            else
            {
                is_inside_6 = scatter_2;
            }
            if(is_inside_6)
            {
                float _S1860 = (&hit_4)->distance;
                float3  _S1861 = (&(&surface_11)->material)->absorption;
                float _S1862 = upsample((&(&surface_11)->material)->absorption, wavelength_15);
                float3  _S1863 = make_float3 (_S1862);
                bool _S1864 = wavelength_15 > 0.0f;
                float3  _S1865 = _slang_select(_S1864, _S1863,_S1861);
                float3  _S1866 = beerLambert(_S1860, _S1865);
                float3  _S1867 = throughput_3 * _S1866;
                throughput_5 = _S1867;
            }
            else
            {
                throughput_5 = throughput_3;
            }
            bool _S1868 = !(&surface_11)->skip;
            float geometry_density_1 = (F32_abs((dot_0((&surface_11)->geometry_n, (&ray_3)->unit_direction)))) / ((&hit_4)->distance * (&hit_4)->distance);
            bool _S1869 = b_7 == _S1826;
            if(_S1869)
            {
                float _S1870 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1870;
            }
            else
            {
                geometry_density_0 = threshold_0;
            }
            float _S1871 = geometry_density_0;
            scatter_2 = _S1868;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S1871;
            front_n_0 = _S1852;
            turned_1 = _S1854;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            throughput_5 = throughput_3;
            front_n_0 = _S1667;
            is_inside_6 = is_inside_5;
        }
        bool _S1872;
        if(scatter_2)
        {
            _S1872 = (&prev_1)->rough;
        }
        else
        {
            _S1872 = false;
        }
        bool _S1873;
        if(_S1872)
        {
            _S1873 = ((&prev_1)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S1873 = false;
        }
        bool _S1874;
        if(_S1873)
        {
            _S1874 = !layered_0;
        }
        else
        {
            _S1874 = false;
        }
        float _S1875 = dot_0((&surface_11)->smooth_n, - (&ray_3)->unit_direction);
        bool _S1876 = (fcptDispersionUsed());
        bool _S1877;
        if(_S1876)
        {
            _S1877 = wavelength_15 == 0.0f;
        }
        else
        {
            _S1877 = false;
        }
        bool _S1878;
        if(_S1877)
        {
            _S1878 = scatter_2;
        }
        else
        {
            _S1878 = false;
        }
        bool _S1879;
        if(_S1878)
        {
            bool _S1880 = dispersive((&surface_11)->material);
            _S1879 = _S1880;
        }
        else
        {
            _S1879 = false;
        }
        float3  throughput_6;
        if(_S1879)
        {
            uint _S1881 = stream(_S1691, 512U);
            Random _S1882 = pcg(_S1881);
            uint _S1883 = extractBits_0(_S1669, 25U, 7U);
            float _S1884 = (float(_S1883) + _S1882.value) / 128.0f;
            uint _S1885 = extractBits_0(_S1669, 24U, 1U);
            bool _S1886 = _S1885 == 1U;
            float _S1887 = _slang_select(_S1886, _S1884,_S1882.value);
            float2  _S1888 = sampleWavelength(_S1887);
            float wavelength_16 = _S1888.x;
            float3  _S1889 = wavelengthWeights(wavelength_16);
            float3  _S1890 = _S1889 / make_float3 (_S1888.y);
            float _S1891 = upsample(throughput_5, wavelength_16);
            float3  _S1892 = make_float3 (_S1891);
            float _S1893 = upsample(scatter_in_0, wavelength_16);
            float3  _S1894 = make_float3 (_S1893);
            scatter_in_0 = _S1894;
            float _S1895 = upsample(extinction_in_0, wavelength_16);
            float3  _S1896 = make_float3 (_S1895);
            extinction_in_0 = _S1896;
            wavelength_15 = wavelength_16;
            throughput_6 = _S1892;
            spectral_weight_1 = _S1890;
        }
        else
        {
            throughput_6 = throughput_5;
        }
        float _S1897 = blurOf(_S1701, min_pdf_2);
        BSDFMaterial _S1898 = blurred((&surface_11)->material, _S1897);
        (&surface_11)->material = _S1898;
        uint _S1899 = _slang_select(diffused_0, _S1707,0U);
        BSDFMaterial material_32 = pathMaterial((&surface_11)->material, wavelength_15);
        bool _S1900 = (fcptHairUsed());
        bool _S1901;
        if(_S1900)
        {
            _S1901 = (dot_0((&surface_11)->hair, (&surface_11)->hair)) > 0.0f;
        }
        else
        {
            _S1901 = false;
        }
        bool _S1902;
        if(_S1901)
        {
            _S1902 = true;
        }
        else
        {
            BSDFMaterial _S1903 = material_32;
            bool _S1904 = isTranslucent_0(&_S1903);
            _S1902 = _S1904;
        }
        bool _S1905;
        if(_S1902)
        {
            _S1905 = true;
        }
        else
        {
            bool _S1906 = (material_32.transmission) > 0.0f;
            if(_S1906)
            {
                uint _S1907 = (fcptLayers((hit_4)));
                _S1905 = _S1907 == 1U;
            }
            else
            {
                _S1905 = false;
            }
        }
        float2  _S1908 = wavelengthEta(material_32, _S1875, wavelength_15);
        Facets facets_7;
        if(_S1901)
        {
            Facets _S1909 = Facets_x24init_0(_S1667, _S1667);
            facets_7 = _S1909;
        }
        else
        {
            Facets _S1910 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_32, (&surface_11)->random_state);
            facets_7 = _S1910;
        }
        bool _S1911 = ((&surface_11)->closure_count) >= 2U;
        bool _S1912 = b_7 <= last_b_0;
        bool _S1913;
        if(_S1912)
        {
            bool _S1914 = withinLimits(counts_7, limits_2);
            _S1913 = _S1914;
        }
        else
        {
            _S1913 = false;
        }
        bool _S1915 = !_S1913;
        bool _S1916;
        if(_S1915)
        {
            _S1916 = b_7 < 30U;
        }
        else
        {
            _S1916 = false;
        }
        bool _S1917;
        if(_S1916)
        {
            uint _S1918 = extractBits_0(counts_7, 24U, 5U);
            uint _S1919 = extractBits_0(limits_2, 24U, 5U);
            _S1917 = _S1918 <= _S1919;
        }
        else
        {
            _S1917 = false;
        }
        bool nee_1;
        if(scatter_2)
        {
            nee_1 = _S1913;
        }
        else
        {
            nee_1 = false;
        }
        bool _S1920;
        if(nee_1)
        {
            _S1920 = _S1911;
        }
        else
        {
            _S1920 = false;
        }
        bool nee_2;
        if(_S1920)
        {
            bool _S1921 = closuresNEE((&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1897, _S1875, _S1908.x, _S1908.y);
            nee_2 = _S1921;
        }
        else
        {
            if(nee_1)
            {
                bool _S1922 = neeDecision(material_32, _S1875, _S1908.x, _S1908.y);
                nee_2 = _S1922;
            }
            else
            {
                nee_2 = nee_1;
            }
        }
        bool _S1923;
        if(passed_0)
        {
            _S1923 = true;
        }
        else
        {
            _S1923 = layer_1 != 0U;
        }
        bool nee_3;
        if(_S1923)
        {
            nee_3 = false;
        }
        else
        {
            nee_3 = nee_2;
        }
        float3  _S1924 = emitted_0(material_32.emissive, (&ray_3)->unit_direction, front_n_0);
        float3  emission_0;
        if(collides_0)
        {
            uint _S1925 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            float3  _S1926 = (fcptCalculatePointLightContrib(((&hit_4)->instance_index), ((&ray_3)->unit_direction), (b_7), (_S1925), ((&hit_4)->distance)));
            emission_0 = _S1926;
        }
        else
        {
            emission_0 = _S1924;
        }
        bool _S1927 = !replay_2;
        bool _S1928;
        if(_S1927)
        {
            _S1928 = true;
        }
        else
        {
            _S1928 = b_7 >= _S1679;
        }
        bool _S1929;
        if(_S1928)
        {
            float _S1930 = rgb_to_greyscale(emission_0);
            _S1929 = _S1930 > 0.0f;
        }
        else
        {
            _S1929 = false;
        }
        float3  emission_1;
        if(_S1929)
        {
            NEEVertex _S1931 = nee_vertex_1;
            FKHit _S1932 = hit_4;
            float _S1933 = emissionWeight_0(&_S1931, &_S1932, (&ray_3)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1933);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1934;
        if(replay_2)
        {
            _S1934 = _S1672 == 1U;
        }
        else
        {
            _S1934 = false;
        }
        bool _S1935;
        if(_S1934)
        {
            _S1935 = b_7 > _S1671;
        }
        else
        {
            _S1935 = false;
        }
        bool _S1936;
        if(_S1935)
        {
            _S1936 = b_7 == _S1670;
        }
        else
        {
            _S1936 = false;
        }
        bool _S1937;
        if(_S1936)
        {
            bool _S1938 = _S1673 == 1U;
            if(_S1938)
            {
                _S1937 = true;
            }
            else
            {
                _S1937 = _S1673 == 2U;
            }
        }
        else
        {
            _S1937 = false;
        }
        if(_S1937)
        {
            bool _S1939 = collides_0 != (_S1673 == 2U);
            if(_S1939)
            {
                return _S1668;
            }
            float3  _S1940 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
            return Shift_x24init_0(_S1940 / make_float3 (r_9->jac), density_11 / r_9->jac);
        }
        uint _S1941 = extractBits_0((&chain_1)->path, 10U, 2U);
        bool _S1942 = _S1941 == 1U;
        Reservoir here_0 = chain_1;
        uint _S1943 = insertBits_0(_S1693, b_7, 5U, 5U);
        uint _S1944 = insertBits_0(_S1943, 1U, 10U, 2U);
        uint _S1945 = insertBits_0(_S1944, (&prev_1)->lobe, 15U, 3U);
        bool _S1946 = (&prev_1)->inside;
        uint _S1947 = _slang_select(_S1946, 1U,0U);
        uint _S1948 = insertBits_0(_S1945, _S1947, 22U, 1U);
        (&here_0)->path = _S1948;
        uint _S1949 = (&here_0)->path;
        bool _S1950 = wavelength_15 > 0.0f;
        uint _S1951 = _slang_select(_S1950, 1U,0U);
        uint _S1952 = insertBits_0(_S1949, _S1951, 23U, 1U);
        (&here_0)->path = _S1952;
        float _S1953 = (&prev_1)->pdf * geometry_density_0;
        (&here_0)->jac = _S1953;
        fcptWithReservoirHit((&here_0), (&hit_4));
        bool _S1954;
        if(replay_2)
        {
            _S1954 = _S1672 == 1U;
        }
        else
        {
            _S1954 = false;
        }
        bool _S1955;
        if(_S1954)
        {
            _S1955 = b_7 == _S1671;
        }
        else
        {
            _S1955 = false;
        }
        bool _S1956 = b_7 == _S1679;
        bool _S1957;
        if(_S1956)
        {
            bool _S1958 = !scatter_2;
            if(_S1958)
            {
                _S1957 = true;
            }
            else
            {
                bool _S1959 = _S1672 != 1U;
                if(_S1959)
                {
                    _S1957 = _S1672 != 3U;
                }
                else
                {
                    _S1957 = false;
                }
            }
        }
        else
        {
            _S1957 = false;
        }
        bool _S1960;
        if(_S1957)
        {
            _S1960 = _S1672 == 2U;
        }
        else
        {
            _S1960 = false;
        }
        bool _S1961;
        if(_S1960)
        {
            _S1961 = !_S1874;
        }
        else
        {
            _S1961 = false;
        }
        bool _S1962;
        if(_S1961)
        {
            _S1962 = _S1673 != 4U;
        }
        else
        {
            _S1962 = false;
        }
        bool _S1963 = _S1671 == _S1670;
        bool _S1964;
        if(_S1963)
        {
            _S1964 = _S1673 == 0U;
        }
        else
        {
            _S1964 = false;
        }
        bool _S1965;
        if(_S1964)
        {
            _S1965 = ((&hit_4)->instance_index) == (_S1680.instance_index);
        }
        else
        {
            _S1965 = false;
        }
        bool _S1966;
        if(_S1965)
        {
            _S1966 = ((&hit_4)->triangle_index) == (_S1680.triangle_index);
        }
        else
        {
            _S1966 = false;
        }
        bool _S1967;
        if(_S1966)
        {
            _S1967 = _S1874;
        }
        else
        {
            _S1967 = false;
        }
        bool _S1968 = _slang_select(_S1955, _S1967,_S1962);
        bool _S1969;
        if(nee_3)
        {
            _S1969 = _slang_select(replay_2, _S1968,scatter_2);
        }
        else
        {
            _S1969 = false;
        }
        TreeSample _S1970 = TreeSample_x24init_0(_S1667, _S1667, 0.0f, 0U);
        uint2  _S1971 = make_uint2 (0U);
        float2  _S1972 = make_float2 (0.0f);
        FKHit _S1973 = Hit_x24init_0(_S1972, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S1974 = _S1973;
        ShadowContext _S1975 = ShadowContext_x24init_0(_S1667, _S1667, _S1971, _S1667, 0U, 0U, false, 0.0f, 0.0f, &_S1974, false);
        bool _S1976;
        if(nee_3)
        {
            _S1976 = _S1928;
        }
        else
        {
            _S1976 = false;
        }
        ShadowContext context_5;
        if(_S1976)
        {
            uint _S1977 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            FKMedium _S1978 = (fcptOutsideMedium((hit_4)));
            FKSurface _S1979 = surface_11;
            FKHit _S1980 = hit_4;
            FKMedium _S1981 = _S1978;
            ShadowContext _S1982 = shadowContext_0(&_S1979, turned_1, extinction_in_0, filling_2, (&ray_3)->unit_direction, b_7, _S1977, (&hit_4)->distance, width_3, &_S1980, _S1901, &_S1981);
            context_5 = _S1982;
        }
        else
        {
            context_5 = _S1975;
        }
        float3  lit_0;
        TreeSample light_4;
        if(_S1969)
        {
            float3  light_n_0 = (&surface_11)->smooth_n;
            float3  _S1983 = _slang_select(_S1901, _S1667,light_n_0);
            uint _S1984 = noiseAddress(_S1691, b_7);
            uint _S1985 = b_7 - passed_through_0;
            ShadowContext _S1986 = context_5;
            TreeSample _S1987 = sampleLightTree_0((&ray_3)->origin, _S1983, (&surface_11)->geometry_n, (&surface_11)->geometry_offset, _S1905, _S1984, &_S1986, _S1985);
            bool _S1988 = any_1((_S1987.radiance) != _S1667);
            if(_S1988)
            {
                bool _S1989 = b_7 < last_b_0;
                if(_S1901)
                {
                    FKSurface _S1990 = surface_11;
                    TreeSample _S1991 = _S1987;
                    float3  _S1992 = hairLight_0(&_S1990, (&ray_3)->unit_direction, &_S1991, _S1989);
                    lit_0 = _S1992;
                }
                else
                {
                    if(_S1911)
                    {
                        TreeSample _S1993 = _S1987;
                        FKSurface _S1994 = surface_11;
                        float3  _S1995 = closuresLight_0((&ray_3)->unit_direction, &_S1993, &_S1994, wavelength_15, _S1897, _S1899, _S1908, _S1989);
                        lit_0 = _S1995;
                    }
                    else
                    {
                        float _S1996 = _S1908.x;
                        float _S1997 = _S1908.y;
                        TreeSample _S1998 = _S1987;
                        BSDFMaterial _S1999 = material_32;
                        Facets _S2000 = facets_7;
                        float3  _S2001 = lightBSDF_0((&ray_3)->unit_direction, &_S1998, (&surface_11)->smooth_n, (&surface_11)->geometry_n, &_S1999, _S1996, _S1997, _S1989, &_S2000, _S1899);
                        lit_0 = _S2001;
                    }
                }
            }
            else
            {
                lit_0 = _S1667;
            }
            light_4 = _S1987;
        }
        else
        {
            light_4 = _S1970;
            lit_0 = _S1667;
        }
        bool _S2002;
        bool passes_0;
        bool viewed_1;
        bool refracted_9;
        bool _S2003;
        bool _S2004;
        float3  throughput_7;
        float density_13;
        if(_S1955)
        {
            bool _S2005 = !_S1874;
            if(_S2005)
            {
                return _S1668;
            }
            uint _S2006 = extractBits_0(_S1669, 23U, 1U);
            bool _S2007 = _S1950 != (_S2006 == 1U);
            if(_S2007)
            {
                return _S1668;
            }
            float3  throughput_8 = throughput_6 * make_float3 (geometry_density_0);
            float density_14 = density_11 * geometry_density_0;
            if(_S1963)
            {
                _S2002 = _S1673 == 1U;
            }
            else
            {
                _S2002 = false;
            }
            if(_S2002)
            {
                float3  _S2008 = pathColor(throughput_8 * emission_1, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S2008 / make_float3 (r_9->jac), density_14 / r_9->jac);
            }
            if(_S1963)
            {
                passes_0 = _S1673 == 0U;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                bool _S2009 = !nee_3;
                if(_S2009)
                {
                    passed_0 = true;
                }
                else
                {
                    float _S2010 = rgb_to_greyscale(light_4.radiance);
                    passed_0 = !(_S2010 > 0.0f);
                }
                if(passed_0)
                {
                    return _S1668;
                }
                float3  _S2011 = pathColor(throughput_8 * lit_0, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S2011 / make_float3 (r_9->jac), density_14 / r_9->jac);
            }
            if(_S1963)
            {
                viewed_1 = _S1673 == 4U;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                bool _S2012 = !nee_3;
                if(_S2012)
                {
                    return _S1668;
                }
                if(_S1901)
                {
                    Facets _S2013 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_32, (&surface_11)->random_state);
                    facets_7 = _S2013;
                }
                if(_S1911)
                {
                    float _S2014 = _S1908.x;
                    float _S2015 = _S1908.y;
                    float _S2016 = environmentPdf_0(r_9->dir);
                    float3  _S2017 = closuresSky_0((&ray_3)->unit_direction, r_9->dir, (&surface_11)->smooth_n, (&surface_11)->geometry_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1897, _S1899, _S2014, _S2015, is_inside_6, (&surface_11)->random_state, _S2016, b_7 + 1U);
                    float3  _S2018 = pathColor(throughput_8 * (_S2017 * r_9->radiance), spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2018 / make_float3 (r_9->jac), density_14 / r_9->jac);
                }
                bool _S2019 = (fcptWorldReadsPath());
                if(_S2019)
                {
                    float3  _S2020 = r_9->dir;
                    float _S2021 = environmentPdf_0(r_9->dir);
                    FKSurface _S2022 = surface_11;
                    BSDFMaterial _S2023 = material_32;
                    Facets _S2024 = facets_7;
                    FixedArray<float3 , 6>  terms_6;
                    FixedArray<float, 6>  pdfs_8;
                    float3  _S2025 = skyLobes_0((&ray_3)->unit_direction, _S2020, &_S2022, &_S2023, _S1908, is_inside_6, &_S2024, _S2021, _S1899, &terms_6, &pdfs_8);
                    uint _S2026 = b_7 + 1U;
                    FixedArray<float3 , 6>  _S2027 = terms_6;
                    FixedArray<float, 6>  _S2028 = pdfs_8;
                    float3  _S2029 = skyColor_0(_S2020, &_S2027, &_S2028, _S2026);
                    float3  _S2030 = pathColor(throughput_8 * (_S2029 * r_9->radiance), spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2030 / make_float3 (r_9->jac), density_14 / r_9->jac);
                }
                float _S2031 = environmentPdf_0(r_9->dir);
                FKSurface _S2032 = surface_11;
                BSDFMaterial _S2033 = material_32;
                Facets _S2034 = facets_7;
                FixedArray<float3 , 6>  terms_7;
                FixedArray<float, 6>  pdfs_9;
                float3  _S2035 = skyLobes_0((&ray_3)->unit_direction, r_9->dir, &_S2032, &_S2033, _S1908, is_inside_6, &_S2034, _S2031, _S1899, &terms_7, &pdfs_9);
                float3  _S2036 = pathColor(throughput_8 * _S2035 * r_9->radiance, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S2036 / make_float3 (r_9->jac), density_14 / r_9->jac);
            }
            uint _S2037 = extractBits_0(_S1669, 21U, 1U);
            bool _S2038 = nee_3 != (_S2037 == 1U);
            if(_S2038)
            {
                return _S1668;
            }
            throughput_7 = throughput_8;
            density_13 = density_14;
        }
        else
        {
            if(replay_2)
            {
                _S2002 = _S1956;
            }
            else
            {
                _S2002 = false;
            }
            if(_S2002)
            {
                bool _S2039 = !scatter_2;
                if(_S2039)
                {
                    passes_0 = true;
                }
                else
                {
                    bool _S2040 = _S1672 != 1U;
                    if(_S2040)
                    {
                        passes_0 = _S1672 != 3U;
                    }
                    else
                    {
                        passes_0 = false;
                    }
                }
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                bool _S2041 = _S1672 == 2U;
                if(_S2041)
                {
                    passed_0 = nee_3;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    passed_0 = !_S1874;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    passed_0 = _S1673 == 4U;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    if(_S1901)
                    {
                        return _S1668;
                    }
                    uint _S2042 = noiseAddress(_S1691, b_7);
                    FKRay _S2043 = ray_3;
                    FKSurface _S2044 = surface_11;
                    Facets _S2045 = facets_7;
                    ShadowContext _S2046 = context_5;
                    SkySample _S2047 = sampleSky_0(&_S2043, &_S2044, wavelength_15, _S1897, _S1899, _S1908, is_inside_6, _S2042, &_S2045, &_S2046);
                    float3  _S2048 = pathColor(throughput_6 * _S2047.color, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2048, 1.0f);
                }
                if(_S2041)
                {
                    passed_0 = nee_3;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    passed_0 = !_S1874;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    float _S2049 = rgb_to_greyscale(light_4.radiance);
                    bool _S2050 = !(_S2049 > 0.0f);
                    if(_S2050)
                    {
                        return _S1668;
                    }
                    float3  _S2051 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2051, 1.0f);
                }
                if(_S1678)
                {
                    passed_0 = _S1673 == 2U;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    passed_0 = collides_0;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    float3  _S2052 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2052, 1.0f);
                }
                if(_S1678)
                {
                    passed_0 = _S1673 == 1U;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    passed_0 = scatter_2;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    passed_0 = !_S1874;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    float3  _S2053 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2053, 1.0f);
                }
                return _S1668;
            }
            else
            {
                if(_S1927)
                {
                    viewed_1 = scatter_2;
                }
                else
                {
                    viewed_1 = false;
                }
                if(viewed_1)
                {
                    bool _S2054 = b_7 > 0U;
                    if(_S2054)
                    {
                        Reservoir candidate_5 = chain_1;
                        if(_S1942)
                        {
                            float3  _S2055 = safeDivide(throughput_6 * emission_1, chain_throughput_1);
                            (&candidate_5)->radiance = _S2055;
                        }
                        else
                        {
                            if(_S1874)
                            {
                                candidate_5 = here_0;
                            }
                        }
                        float3  _S2056 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                        Reservoir _S2057 = withEnd(candidate_5, 1U, b_7, _S2056, counts_7);
                        offer(sel_8, _S2057, _S2056 * make_float3 (scale_4) / make_float3 (density_11));
                    }
                    else
                    {
                        float3  _S2058 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                        float3  _S2059 = clampContribution(_S2058, sel_8->clamps.x / scale_4);
                        float3  _S2060 = sel_8->glow + _S2059;
                        sel_8->glow = _S2060;
                    }
                    if(nee_3)
                    {
                        float3  _S2061 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_15);
                        Reservoir candidate_6 = chain_1;
                        if(_S1942)
                        {
                            float3  _S2062 = safeDivide(_S2061, chain_throughput_1);
                            (&candidate_6)->radiance = _S2062;
                            bool _S2063 = blurs(_S1701, min_pdf_2);
                            uint _S2064 = suffixBounces(counts_7, (&chain_1)->bounces, false, _S2063);
                            (&candidate_6)->bounces = _S2064;
                        }
                        else
                        {
                            if(_S1874)
                            {
                                candidate_6 = here_0;
                                uint _S2065 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S2065;
                                (&candidate_6)->dir = light_4.dir;
                                (&candidate_6)->radiance = light_4.radiance;
                            }
                            else
                            {
                                uint _S2066 = insertBits_0(_S1693, b_7 + 1U, 5U, 5U);
                                uint _S2067 = insertBits_0(_S2066, 2U, 10U, 2U);
                                (&candidate_6)->path = _S2067;
                            }
                        }
                        Reservoir _S2068 = withEnd(candidate_6, 0U, b_7, _S2061, counts_7);
                        offer(sel_8, _S2068, _S2061 * make_float3 (scale_4) / make_float3 (density_11));
                    }
                    if(nee_3)
                    {
                        refracted_9 = !_S1901;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        bool _S2069 = environmentMapped_0();
                        _S2003 = _S2069;
                    }
                    else
                    {
                        _S2003 = false;
                    }
                    if(_S2003)
                    {
                        _S2004 = b_7 < last_b_0;
                    }
                    else
                    {
                        _S2004 = false;
                    }
                    if(_S2004)
                    {
                        uint _S2070 = noiseAddress(_S1691, b_7);
                        FKRay _S2071 = ray_3;
                        FKSurface _S2072 = surface_11;
                        Facets _S2073 = facets_7;
                        ShadowContext _S2074 = context_5;
                        SkySample _S2075 = sampleSky_0(&_S2071, &_S2072, wavelength_15, _S1897, _S1899, _S1908, is_inside_6, _S2070, &_S2073, &_S2074);
                        float3  _S2076 = pathColor(throughput_6 * _S2075.color, spectral_weight_1, wavelength_15);
                        Reservoir candidate_7 = chain_1;
                        if(_S1942)
                        {
                            float3  _S2077 = safeDivide(_S2076, chain_throughput_1);
                            (&candidate_7)->radiance = _S2077;
                            bool _S2078 = blurs(_S1701, min_pdf_2);
                            uint _S2079 = suffixBounces(counts_7, (&chain_1)->bounces, false, _S2078);
                            (&candidate_7)->bounces = _S2079;
                        }
                        else
                        {
                            if(_S1874)
                            {
                                candidate_7 = here_0;
                                uint _S2080 = insertBits_0((&candidate_7)->path, 1U, 21U, 1U);
                                (&candidate_7)->path = _S2080;
                                (&candidate_7)->dir = _S2075.dir;
                                (&candidate_7)->radiance = _S2075.radiance;
                            }
                            else
                            {
                                uint _S2081 = insertBits_0(_S1693, b_7 + 1U, 5U, 5U);
                                uint _S2082 = insertBits_0(_S2081, 2U, 10U, 2U);
                                (&candidate_7)->path = _S2082;
                            }
                        }
                        Reservoir _S2083 = withEnd(candidate_7, 4U, b_7, _S2076, counts_7);
                        offer(sel_8, _S2083, _S2076 * make_float3 (scale_4) / make_float3 (density_11));
                    }
                }
            }
            throughput_7 = throughput_6;
            density_13 = density_11;
        }
        if(scatter_2)
        {
            if(_S1913)
            {
                _S2002 = true;
            }
            else
            {
                _S2002 = _S1917;
            }
        }
        else
        {
            _S2002 = false;
        }
        uint counts_9;
        uint counts_10;
        bool wrong_side_0;
        bool _S2084;
        bool _S2085;
        bool _S2086;
        bool last_0;
        bool straight_0;
        bool _S2087;
        bool _S2088;
        bool _S2089;
        bool _S2090;
        bool _S2091;
        bool _S2092;
        bool _S2093;
        bool _S2094;
        bool _S2095;
        bool _S2096;
        bool _S2097;
        bool _S2098;
        bool _S2099;
        bool collides_1;
        bool _S2100;
        bool _S2101;
        bool _S2102;
        bool _S2103;
        bool diffused_1;
        bool _S2104;
        bool _S2105;
        bool _S2106;
        bool _S2107;
        bool _S2108;
        bool _S2109;
        bool _S2110;
        bool diffused_2;
        float3  throughput_9;
        float3  f_15;
        float3  throughput_10;
        float3  throughput_11;
        float sky_pdf_3;
        float spread_4;
        float density_15;
        float density_16;
        float min_pdf_4;
        if(_S2002)
        {
            if(replay_2)
            {
                passes_0 = _S1956;
            }
            else
            {
                passes_0 = false;
            }
            uint _S2111 = extractBits_0(_S1669, 15U, 3U);
            uint _S2112 = extractBits_0(_S1669, 18U, 3U);
            uint _S2113 = _slang_select(_S1955, _S2112,_S2111);
            float3  _S2114 = r_9->dir;
            bool refracted_10 = _S2113 == 1U;
            SampleBSDF _S2115 = SampleBSDF_x24init_0(_S1667, _S1667, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_6 = _S2115;
            if(_S1911)
            {
                viewed_1 = !_S1901;
            }
            else
            {
                viewed_1 = false;
            }
            Facets facets_8;
            BSDFMaterial material_33;
            if(viewed_1)
            {
                ClosurePick_0 _S2116 = closuresPick_0((&ray_3)->unit_direction, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1897, (&surface_11)->random_state);
                bool _S2117 = (_S2116.total_4) > 0.0f;
                if(_S2117)
                {
                    material_33 = _S2116.material_26;
                    facets_8 = _S2116.facets_4;
                }
                else
                {
                    material_33 = material_32;
                    facets_8 = facets_7;
                }
                sky_pdf_3 = _S2116.total_4;
            }
            else
            {
                material_33 = material_32;
                sky_pdf_3 = 1.0f;
                facets_8 = facets_7;
            }
            if(passes_0)
            {
                uint _S2118 = extractBits_0(_S1669, 22U, 1U);
                bool _S2119 = is_inside_6 != (_S2118 == 1U);
                if(_S2119)
                {
                    return _S1668;
                }
                bool _S2120 = _S1672 == 1U;
                if(_S2120)
                {
                    float3  _S2121 = (fcptHitPosition((_S1680)));
                    throughput_9 = _S2121;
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
                    BSDFMaterial _S2122 = material_33;
                    bool _S2123 = isTranslucent_0(&_S2122);
                    if(_S2123)
                    {
                        refracted_9 = _S2113 == 0U;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        float3  _S2124 = (&surface_11)->smooth_n;
                        float3  _S2125 = throughput_9 - (&ray_3)->origin;
                        float3  _S2126 = _slang_select(_S2120, _S2125,_S2114);
                        _S2003 = (dot_0(_S2124, _S2126) * _S1875) < 0.0f;
                    }
                    else
                    {
                        _S2003 = false;
                    }
                    refracted_9 = _S2003;
                }
                if(_S2120)
                {
                    float3  _S2127 = (&ray_3)->origin;
                    float _S2128 = (&surface_11)->geometry_offset;
                    float3  _S2129 = (&surface_11)->smooth_n;
                    float3  _S2130 = - (&surface_11)->smooth_n;
                    bool _S2131 = is_inside_6 != refracted_9;
                    float3  _S2132 = _slang_select(_S2131, _S2130,_S2129);
                    float3  _S2133 = throughput_9 - (_S2127 + make_float3 (_S2128) * _S2132);
                    float3  _S2134 = ((((_S2133)) * make_float3(rnorm3df(((_S2133)).x, ((_S2133)).y, ((_S2133)).z))));
                    f_15 = _S2134;
                }
                else
                {
                    f_15 = _S2114;
                }
                bool _S2135 = !_S1901;
                if(_S2135)
                {
                    bool _S2136 = wrongSide_0(is_inside_6, refracted_9, f_15, (&surface_11)->geometry_n);
                    _S2003 = _S2136;
                }
                else
                {
                    _S2003 = false;
                }
                if(_S2003)
                {
                    return _S1668;
                }
                float3  _S2137 = throughput_9;
                throughput_9 = f_15;
                counts_9 = _S2113;
                wrong_side_0 = false;
                f_15 = _S2137;
            }
            else
            {
                bool _S2138 = !_S1955;
                if(_S2138)
                {
                    if(_S1911)
                    {
                        refracted_9 = !_S1901;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        _S2003 = !(sky_pdf_3 > 0.0f);
                    }
                    else
                    {
                        _S2003 = false;
                    }
                    if(_S2003)
                    {
                        if(replay_2)
                        {
                            return _S1668;
                        }
                        break;
                    }
                    SampleBSDF bsdf_sampled_0;
                    if(_S1901)
                    {
                        SampleBSDF _S2139 = (fcptSampleHair(((&surface_11)->hair), (material_33.albedo), (material_33.specular_tint), ((&ray_3)->unit_direction), ((&surface_11)->random_state)));
                        bsdf_sampled_0 = _S2139;
                    }
                    else
                    {
                        SampleBSDF _S2140 = sampleBSDF((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_33, _S1908.x, _S1908.y, facets_8, (&surface_11)->random_state, _S1972);
                        bsdf_sampled_0 = _S2140;
                    }
                    if(_S1901)
                    {
                        _S2004 = !(((&bsdf_sampled_0)->pdf) > 0.0f);
                    }
                    else
                    {
                        _S2004 = false;
                    }
                    if(_S2004)
                    {
                        if(replay_2)
                        {
                            return _S1668;
                        }
                        break;
                    }
                    bool _S2141 = !_S1901;
                    if(_S2141)
                    {
                        bool _S2142 = wrongSide_0(is_inside_6, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n);
                        wrong_side_0 = _S2142;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        _S2084 = (material_33.transmission) > 0.0f;
                    }
                    else
                    {
                        _S2084 = false;
                    }
                    if(_S2084)
                    {
                        _S2085 = (material_33.roughness) > 0.0f;
                    }
                    else
                    {
                        _S2085 = false;
                    }
                    if(_S2085)
                    {
                        float _S2143 = _S1908.x;
                        float _S2144 = _S1908.y;
                        Facets _S2145 = drawFacets((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_33, (&bsdf_sampled_0)->random_state);
                        SampleBSDF _S2146 = sampleBSDF((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_33, _S2143, _S2144, _S2145, (&bsdf_sampled_0)->random_state, _S1972);
                        (&bsdf_sampled_0)->unit_direction = _S2146.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S2146.refracted;
                        (&bsdf_sampled_0)->throughput = _S2146.throughput;
                        (&bsdf_sampled_0)->lobe = _S2146.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S2147 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n)) * (&surface_11)->geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S2147;
                        }
                    }
                    if(_S1911)
                    {
                        _S2086 = _S2141;
                    }
                    else
                    {
                        _S2086 = false;
                    }
                    if(_S2086)
                    {
                        float3  _S2148 = (&bsdf_sampled_0)->throughput * make_float3 (sky_pdf_3);
                        (&bsdf_sampled_0)->throughput = _S2148;
                    }
                    uint _S2149 = (&bsdf_sampled_0)->lobe;
                    float3  _S2150 = (&bsdf_sampled_0)->unit_direction;
                    bool _S2151 = (&bsdf_sampled_0)->refracted;
                    lobe_6 = bsdf_sampled_0;
                    float _S2152 = (&bsdf_sampled_0)->pdf;
                    float _S2153 = _slang_select(wrong_side_0, 0.0f,_S2152);
                    (&lobe_6)->pdf = _S2153;
                    throughput_9 = _S2150;
                    counts_9 = _S2149;
                    refracted_9 = _S2151;
                }
                else
                {
                    throughput_9 = _S2114;
                    counts_9 = _S2113;
                    wrong_side_0 = false;
                    refracted_9 = refracted_10;
                }
                f_15 = reconnection_0;
            }
            if(passes_0)
            {
                _S2003 = true;
            }
            else
            {
                _S2003 = _S1955;
            }
            float3  chain_throughput_2;
            if(_S2003)
            {
                if(_S1901)
                {
                    SampleBSDF _S2154 = (fcptConnectHair(((&surface_11)->hair), (material_33.albedo), (material_33.specular_tint), ((&ray_3)->unit_direction), (throughput_9)));
                    lobe_6 = _S2154;
                }
                else
                {
                    bool _S2155 = !_S1911;
                    if(_S2155)
                    {
                        _S2004 = true;
                    }
                    else
                    {
                        _S2004 = sky_pdf_3 > 0.0f;
                    }
                    if(_S2004)
                    {
                        float3  _S2156 = (&ray_3)->unit_direction;
                        float3  _S2157 = negate_0(_S2156);
                        float _S2158 = sign_0(_S1875);
                        float3  _S2159 = (&surface_11)->smooth_n * make_float3 (_S2158);
                        float _S2160 = dot_0(_S2159, throughput_9);
                        float _S2161 = material_33.roughness;
                        float _S2162 = _S2161 * _S2161;
                        AnisotropicFrame _S2163 = anisotropicFrame(material_33, _S2159);
                        SheenProfile _S2164 = sheenProfile(_S2157, _S2159, material_33);
                        CoatFrame _S2165 = coatFrame(material_33, _S2159);
                        float3  _S2166 = coatSeries(_S2165, material_33);
                        float3  _S2167 = reflectedHalf(_S2156, throughput_9);
                        bool _S2168 = counts_9 == 1U;
                        if(_S2168)
                        {
                            float3  _S2169 = refractedHalf(_S2156, throughput_9, (&surface_11)->smooth_n, _S1908.x, _S1908.y);
                            throughput_10 = _S2169;
                        }
                        else
                        {
                            throughput_10 = _S2167;
                        }
                        Facets _S2170 = facets_8;
                        float3  _S2171 = facets_8.coat_h;
                        bool _S2172 = (dot_0(_S2171, _S2171)) > 0.0f;
                        float3  _S2173 = _slang_select(_S2172, _S2167,_S1667);
                        float _S2174 = _S1908.x;
                        float _S2175 = _S1908.y;
                        Weights _S2176 = lobeWeights(_S2156, _S2157, _S2159, facets_8.h, _S2170.coat_h, throughput_10, _S2173, _S2163, _S2164, _S2165, _S2166, material_33, _S2174, _S2175);
                        switch(counts_9)
                        {
                        case 0U:
                            {
                                float _S2177 = diffusePDF(_S2160, (F32_abs((_S1875))), material_33, _S2176);
                                float3  _S2178 = diffuseBSDF(throughput_9, _S2159, material_33, _S2176);
                                spread_4 = _S2177;
                                throughput_11 = _S2178;
                                break;
                            }
                        case 1U:
                            {
                                float _S2179 = dot_0(throughput_9, throughput_10);
                                float _S2180 = vndfPDF(_S2157, throughput_10, _S2159, (F32_abs((_S1875))), _S2162, _S2163, _S2176.v_dot_h);
                                float _S2181 = refractPDF(_S2179, _S2180, _S2176, _S2174, _S2175);
                                float _S2182 = maskingG1(throughput_9, _S2159, -1.0f, _S2162, _S2163);
                                float3  _S2183 = refractBSDF(_S2182, material_33, _S2176);
                                spread_4 = _S2181;
                                throughput_11 = _S2183;
                                break;
                            }
                        case 4U:
                            {
                                float _S2184 = sheenVelvetPDF(_S2160, (F32_abs((_S1875))), _S2176);
                                float3  _S2185 = sheenVelvetBSDF(throughput_9, _S2157, _S2167, _S2159, material_33, _S2176);
                                spread_4 = _S2184;
                                throughput_11 = _S2185;
                                break;
                            }
                        case 5U:
                            {
                                float _S2186 = coatPDF(_S2157, _S2173, _S2165, _S2176);
                                float3  _S2187 = coatBSDF(_S2176);
                                spread_4 = _S2186;
                                throughput_11 = _S2187;
                                break;
                            }
                        case 6U:
                            {
                                ToonProfile _S2188 = toonProfile(_S2157, _S2159, material_33);
                                float _S2189 = toonPDF(throughput_9, _S2159, _S2188, _S2176);
                                float3  _S2190 = toonBSDF(throughput_9, _S2159, _S2188, _S2176);
                                spread_4 = _S2189;
                                throughput_11 = _S2190;
                                break;
                            }
                        default:
                            {
                                float _S2191 = vndfPDF(_S2157, throughput_10, _S2159, (F32_abs((_S1875))), _S2162, _S2163, _S2176.v_dot_h);
                                float _S2192 = reflectPDF(_S2191, _S2176);
                                float _S2193 = maskingG1(throughput_9, _S2159, 1.0f, _S2162, _S2163);
                                float3  _S2194 = reflectBSDF(_S2193, _S2176);
                                spread_4 = _S2192;
                                throughput_11 = _S2194;
                                break;
                            }
                        }
                        bool _S2195 = spread_4 > 0.0f;
                        if(_S2195)
                        {
                            if(_S1911)
                            {
                                float3  lobe_throughput_0 = throughput_11 * make_float3 (sky_pdf_3);
                                chain_throughput_2 = lobe_throughput_0;
                            }
                            else
                            {
                                chain_throughput_2 = throughput_11;
                            }
                            SampleBSDF _S2196 = SampleBSDF_x24init_0(throughput_9, chain_throughput_2, (&surface_11)->random_state, _S2168, counts_9, spread_4);
                            lobe_6 = _S2196;
                        }
                    }
                }
            }
            bool _S2197 = counts_9 == 0U;
            if(_S2197)
            {
                _S2004 = true;
            }
            else
            {
                _S2004 = counts_9 == 4U;
            }
            if(_S2004)
            {
                _S2084 = true;
            }
            else
            {
                _S2084 = counts_9 == 6U;
            }
            BSDFMaterial _S2198 = material_33;
            BSDFMaterial _S2199 = material_33;
            bool _S2200 = counts_9 == 5U;
            float _S2201 = _slang_select(_S2200, _S2199.coat_roughness,_S2198.roughness);
            bool _S2202 = !_S1901;
            if(_S2202)
            {
                _S2085 = !_S2084;
            }
            else
            {
                _S2085 = false;
            }
            if(_S2085)
            {
                bool _S2203 = _S2201 == 0.0f;
                if(_S2203)
                {
                    _S2086 = true;
                }
                else
                {
                    bool _S2204 = counts_9 == 1U;
                    if(_S2204)
                    {
                        _S2086 = (_S1908.x) == (_S1908.y);
                    }
                    else
                    {
                        _S2086 = false;
                    }
                }
            }
            else
            {
                _S2086 = false;
            }
            if(_S2202)
            {
                last_0 = counts_9 == 1U;
            }
            else
            {
                last_0 = false;
            }
            if(last_0)
            {
                straight_0 = (material_33.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_0)
            {
                _S2087 = _S2202;
            }
            else
            {
                _S2087 = false;
            }
            if(_S2087)
            {
                _S2088 = counts_9 == 1U;
            }
            else
            {
                _S2088 = false;
            }
            if(_S2088)
            {
                _S2089 = (_S1908.x) == (_S1908.y);
            }
            else
            {
                _S2089 = false;
            }
            if(_S1915)
            {
                _S2090 = !straight_0;
            }
            else
            {
                _S2090 = false;
            }
            if(_S2090)
            {
                _S2091 = true;
            }
            else
            {
                if(_S2202)
                {
                    uint _S2205 = droppedLobes(_S1899, material_33);
                    _S2091 = ((_S2205 >> counts_9) & 1U) == 1U;
                }
                else
                {
                    _S2091 = false;
                }
            }
            if(_S2091)
            {
                if(replay_2)
                {
                    return _S1668;
                }
                break;
            }
            BSDFMaterial _S2206 = material_33;
            bool _S2207 = isTranslucent_0(&_S2206);
            if(_S2207)
            {
                _S2092 = _S2197;
            }
            else
            {
                _S2092 = false;
            }
            if(_S2092)
            {
                _S2093 = (dot_0(throughput_9, (&surface_11)->geometry_n)) < 0.0f;
            }
            else
            {
                _S2093 = false;
            }
            bool _S2208 = ((&lobe_6)->pdf) > 0.0f;
            if(_S2208)
            {
                if(_S2084)
                {
                    _S2094 = true;
                }
                else
                {
                    _S2094 = ((&lobe_6)->pdf * (&prev_1)->cos / ((&hit_4)->distance * (&hit_4)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S2094 = false;
            }
            bool _S2209 = ((&lobe_6)->pdf) > 0.0f;
            if(_S2209)
            {
                if(_S2084)
                {
                    _S2095 = true;
                }
                else
                {
                    _S2095 = _S2201 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S2095 = false;
            }
            bool _S2210 = _S1673 == 1U;
            if(_S2210)
            {
                _S2096 = true;
            }
            else
            {
                _S2096 = _S1673 == 2U;
            }
            bool _S2211 = environmentMapped_0();
            if(nee_3)
            {
                _S2097 = !_S2086;
            }
            else
            {
                _S2097 = false;
            }
            if(_S2097)
            {
                _S2098 = !wrong_side_0;
            }
            else
            {
                _S2098 = false;
            }
            if(_S2098)
            {
                _S2099 = ((&lobe_6)->pdf) > 0.0f;
            }
            else
            {
                _S2099 = false;
            }
            if(_S2099)
            {
                if(_S1955)
                {
                    collides_1 = _S2094;
                }
                else
                {
                    collides_1 = false;
                }
                if(collides_1)
                {
                    if(_S2096)
                    {
                        _S2100 = true;
                    }
                    else
                    {
                        if(_S1963)
                        {
                            _S2100 = _S1675;
                        }
                        else
                        {
                            _S2100 = false;
                        }
                        if(_S2100)
                        {
                            _S2101 = _S2211;
                        }
                        else
                        {
                            _S2101 = false;
                        }
                        _S2100 = _S2101;
                    }
                }
                else
                {
                    _S2100 = false;
                }
                if(_S2100)
                {
                    _S2101 = true;
                }
                else
                {
                    bool _S2212 = !_S1955;
                    if(_S2212)
                    {
                        _S2101 = b_7 < last_b_0;
                    }
                    else
                    {
                        _S2101 = false;
                    }
                    if(_S2101)
                    {
                        bool _S2213 = !passes_0;
                        if(_S2213)
                        {
                            _S2102 = true;
                        }
                        else
                        {
                            if(_S2095)
                            {
                                if(_S2096)
                                {
                                    _S2102 = true;
                                }
                                else
                                {
                                    bool _S2214 = _S1672 == 3U;
                                    if(_S2214)
                                    {
                                        _S2102 = _S2211;
                                    }
                                    else
                                    {
                                        _S2102 = false;
                                    }
                                }
                            }
                            else
                            {
                                _S2102 = false;
                            }
                        }
                    }
                    else
                    {
                        _S2102 = false;
                    }
                    _S2101 = _S2102;
                }
                collides_1 = _S2101;
            }
            else
            {
                collides_1 = false;
            }
            float _S2215 = (&lobe_6)->pdf;
            if(_S1911)
            {
                _S2100 = _S2202;
            }
            else
            {
                _S2100 = false;
            }
            if(_S2100)
            {
                if(collides_1)
                {
                    _S2101 = true;
                }
                else
                {
                    _S2101 = _S1701 < 4.294967296e+09f;
                }
            }
            else
            {
                _S2101 = false;
            }
            if(_S2101)
            {
                if(refracted_9)
                {
                    _S2102 = true;
                }
                else
                {
                    BSDFMaterial _S2216 = material_33;
                    bool _S2217 = isTranslucent_0(&_S2216);
                    if(_S2217)
                    {
                        _S2102 = _S2197;
                    }
                    else
                    {
                        _S2102 = false;
                    }
                    if(_S2102)
                    {
                        _S2103 = (dot_0((&surface_11)->smooth_n, throughput_9) * _S1875) < 0.0f;
                    }
                    else
                    {
                        _S2103 = false;
                    }
                    _S2102 = _S2103;
                }
                float _S2218 = closuresDensity_0((&ray_3)->unit_direction, throughput_9, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1897, _S1908.x, _S1908.y, _S2102, (&surface_11)->random_state);
                spread_4 = _S2218;
            }
            else
            {
                spread_4 = _S2215;
            }
            if(nee_3)
            {
                _S2102 = !_S2086;
            }
            else
            {
                _S2102 = false;
            }
            if(_S2102)
            {
                _S2103 = !wrong_side_0;
            }
            else
            {
                _S2103 = false;
            }
            if(_S2103)
            {
                float3  _S2219 = (&surface_11)->smooth_n;
                float3  _S2220 = - (&surface_11)->smooth_n;
                float3  _S2221 = _slang_select(_S2093, _S2220,_S2219);
                float3  _S2222 = (&ray_3)->origin;
                float3  _S2223 = (&surface_11)->smooth_n;
                float3  _S2224 = _slang_select(_S1905, _S1667,_S2223);
                NEEVertex _S2225 = NEEVertex_x24init_0(false, spread_4, _S2222, _S2224, (&ray_3)->origin + make_float3 ((&surface_11)->geometry_offset) * _S2221);
                nee_vertex_1 = _S2225;
            }
            else
            {
                if(_S1901)
                {
                    diffused_1 = true;
                }
                else
                {
                    diffused_1 = counts_9 != 1U;
                }
                if(diffused_1)
                {
                    _S2104 = true;
                }
                else
                {
                    _S2104 = (_S1908.x) != (_S1908.y);
                }
                if(_S2104)
                {
                    (&nee_vertex_1)->none = true;
                }
            }
            if(_S1955)
            {
                bool _S2226 = !_S2094;
                if(_S2226)
                {
                    return _S1668;
                }
                bool _S2227 = _S1673 != 1U;
                if(_S2227)
                {
                    diffused_1 = _S1673 != 2U;
                }
                else
                {
                    diffused_1 = false;
                }
                if(diffused_1)
                {
                    if(_S1963)
                    {
                        passed_0 = _S1675;
                    }
                    else
                    {
                        passed_0 = false;
                    }
                    if(passed_0)
                    {
                        float _S2228 = _slang_select(nee_3, spread_4,0.0f);
                        float _S2229 = escapeWeight_0(_S2228, _S2114);
                        density_15 = _S2229;
                    }
                    else
                    {
                        density_15 = 1.0f;
                    }
                    bool _S2230 = _S1671 < _S1670;
                    if(_S2230)
                    {
                        bool _S2231 = suffixWithin(counts_7, r_9->bounces, limits_2);
                        passed_0 = !_S2231;
                    }
                    else
                    {
                        passed_0 = false;
                    }
                    if(passed_0)
                    {
                        return _S1668;
                    }
                    bool _S2232 = blurs(_S1701, (F32_min((min_pdf_2), (spread_4))));
                    if(_S2230)
                    {
                        if(_S2232)
                        {
                            passed_0 = true;
                        }
                        else
                        {
                            uint _S2233 = extractBits_0(r_9->bounces, 31U, 1U);
                            passed_0 = _S2233 == 1U;
                        }
                    }
                    else
                    {
                        passed_0 = false;
                    }
                    if(passed_0)
                    {
                        return _S1668;
                    }
                    return Shift_x24init_0(throughput_7 * ((&lobe_6)->throughput * make_float3 ((&lobe_6)->pdf)) * r_9->radiance * make_float3 (density_15) / make_float3 (r_9->jac), density_13 * (&lobe_6)->pdf / r_9->jac);
                }
                float3  _S2234 = throughput_7 * make_float3 ((&lobe_6)->pdf);
                float _S2235 = density_13 * (&lobe_6)->pdf;
                throughput_10 = _S2234;
                density_15 = _S2235;
            }
            else
            {
                throughput_10 = throughput_7;
                density_15 = density_13;
            }
            uint _S2236 = (fcptLayers((hit_4)));
            bool _S2237 = _S2236 > 1U;
            if(_S2237)
            {
                diffused_1 = (counts_9 == 1U) != passed_0;
            }
            else
            {
                diffused_1 = false;
            }
            if(passes_0)
            {
                _S2104 = diffused_1;
            }
            else
            {
                _S2104 = false;
            }
            if(_S2104)
            {
                return _S1668;
            }
            if(replay_2)
            {
                _S2105 = b_7 <= _S1679;
            }
            else
            {
                _S2105 = false;
            }
            if(_S2105)
            {
                _S2106 = _S1874;
            }
            else
            {
                _S2106 = false;
            }
            if(_S2106)
            {
                _S2107 = _S2094;
            }
            else
            {
                _S2107 = false;
            }
            if(_S2107)
            {
                _S2108 = true;
            }
            else
            {
                if(passes_0)
                {
                    _S2108 = !_S2095;
                }
                else
                {
                    _S2108 = false;
                }
            }
            if(_S2108)
            {
                return _S1668;
            }
            if(passes_0)
            {
                float3  _S2238 = throughput_10 * ((&lobe_6)->throughput * make_float3 ((&lobe_6)->pdf));
                float _S2239 = (&lobe_6)->pdf;
                throughput_11 = _S2238;
                density_16 = _S2239;
            }
            else
            {
                float3  _S2240 = throughput_10 * max_0((&lobe_6)->throughput, _S1667);
                throughput_11 = _S2240;
                density_16 = density_15;
            }
            if(_S1927)
            {
                _S2109 = !_S1942;
            }
            else
            {
                _S2109 = false;
            }
            if(_S2109)
            {
                _S2110 = _S1874;
            }
            else
            {
                _S2110 = false;
            }
            bool _S2241;
            if(_S2110)
            {
                _S2241 = _S2094;
            }
            else
            {
                _S2241 = false;
            }
            if(_S2241)
            {
                chain_1 = here_0;
                uint _S2242 = insertBits_0((&chain_1)->path, counts_9, 18U, 3U);
                uint _S2243 = _slang_select(nee_3, 1U,0U);
                uint _S2244 = insertBits_0(_S2242, _S2243, 21U, 1U);
                (&chain_1)->path = _S2244;
                float _S2245 = (&chain_1)->jac * (&lobe_6)->pdf;
                (&chain_1)->jac = _S2245;
                (&chain_1)->dir = throughput_9;
                uint _S2246 = counts_7 & 3749574623U;
                (&chain_1)->bounces = _S2246;
                chain_throughput_2 = throughput_11;
            }
            else
            {
                chain_throughput_2 = chain_throughput_1;
            }
            Vertex _S2247 = Vertex_x24init_0(_S2095, counts_9, (&lobe_6)->pdf, (F32_abs((dot_0((&surface_11)->geometry_n, throughput_9)))), is_inside_6);
            prev_1 = _S2247;
            bool _S2248 = !_S2086;
            bool _S2249;
            if(_S2248)
            {
                _S2249 = !straight_0;
            }
            else
            {
                _S2249 = false;
            }
            bool _S2250;
            if(_S2249)
            {
                _S2250 = !diffused_1;
            }
            else
            {
                _S2250 = false;
            }
            if(_S2250)
            {
                float _S2251 = (F32_min((min_pdf_2), (spread_4)));
                min_pdf_4 = _S2251;
            }
            else
            {
                min_pdf_4 = min_pdf_2;
            }
            bool _S2252 = !straight_0;
            bool _S2253;
            if(_S2252)
            {
                _S2253 = !diffused_1;
            }
            else
            {
                _S2253 = false;
            }
            if(_S2253)
            {
                uint _S2254 = bounceKind(counts_9, _S2093);
                uint _S2255 = taken(counts_7, _S2254);
                counts_10 = _S2255;
                diffused_2 = _S2084;
            }
            else
            {
                counts_10 = counts_7;
                diffused_2 = diffused_0;
            }
            bool _S2256 = counts_9 == 1U;
            bool _S2257;
            if(_S2256)
            {
                _S2257 = (_S1908.x) == (_S1908.y);
            }
            else
            {
                _S2257 = false;
            }
            float sky_pdf_4 = _slang_select(_S2257, sky_pdf_1,spread_4);
            float _S2258 = _slang_select(_S1901, 0.0f,sky_pdf_4);
            float _S2259 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_6)->pdf))))), (3.14159274101257324f)));
            float _S2260 = _slang_select(_S2248, _S2259,0.0f);
            float _S2261 = spread_1 + _S2260;
            bool _S2262;
            if(refracted_9)
            {
                _S2262 = !_S2093;
            }
            else
            {
                _S2262 = false;
            }
            bool is_inside_7;
            if(_S2262)
            {
                bool _S2263 = !is_inside_6;
                is_inside_7 = _S2263;
            }
            else
            {
                is_inside_7 = is_inside_6;
            }
            FKSurface _S2264 = surface_11;
            bool _S2265 = boundsVolume_0(&_S2264);
            bool _S2266;
            if(_S2265)
            {
                _S2266 = !diffused_1;
            }
            else
            {
                _S2266 = false;
            }
            if(_S2266)
            {
                FKSurface faced_2 = surface_11;
                float3  _S2267 = (&surface_11)->geometry_n;
                float3  _S2268 = - (&surface_11)->geometry_n;
                float3  _S2269 = _slang_select(turned_1, _S2268,_S2267);
                (&faced_2)->geometry_n = _S2269;
                FKMedium _S2270 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S2271 = (fcptOutsideMedium((hit_4)));
                FKSurface _S2272 = faced_2;
                FKMedium _S2273 = _S2270;
                FKMedium _S2274 = _S2271;
                MediumSides _S2275 = mediumSides_0(&_S2272, &_S2273, filling_2, (&ray_3)->unit_direction, &_S2274);
                bool _S2276 = ((dot_0(throughput_9, (&surface_11)->geometry_n)) > 0.0f) == ((dot_0((&surface_11)->geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S2277 = _slang_select(_S2276, _S2275.front.scatter,_S2275.behind.scatter);
                scatter_in_0 = _S2277;
                float3  _S2278 = scatter_in_0;
                float _S2279 = upsample(scatter_in_0, wavelength_15);
                float3  _S2280 = make_float3 (_S2279);
                float3  _S2281 = _slang_select(_S1950, _S2280,_S2278);
                scatter_in_0 = _S2281;
                float3  _S2282 = _slang_select(_S2276, _S2275.front.extinction,_S2275.behind.extinction);
                extinction_in_0 = _S2282;
                float3  _S2283 = extinction_in_0;
                float _S2284 = upsample(extinction_in_0, wavelength_15);
                float3  _S2285 = make_float3 (_S2284);
                float3  _S2286 = _slang_select(_S1950, _S2285,_S2283);
                extinction_in_0 = _S2286;
                float _S2287 = _slang_select(_S2276, _S2275.front.g,_S2275.behind.g);
                g_in_0 = _S2287;
                uint _S2288 = _S2275.fillings.x;
                uint _S2289 = _S2275.fillings.y;
                uint _S2290 = _slang_select(_S2276, _S2289,_S2288);
                bool _S2291 = (fcptVaryingUsed());
                uint _S2292 = _slang_select(_S2291, _S2290,4294967295U);
                filling_2 = _S2292;
            }
            (&ray_3)->unit_direction = throughput_9;
            bool _S2293 = !diffused_1;
            if(_S2293)
            {
                float _S2294 = (&surface_11)->geometry_offset;
                float _S2295 = _slang_select(straight_0, 0.0f,_S2294);
                float3  _S2296 = (&surface_11)->smooth_n;
                float3  _S2297 = - (&surface_11)->smooth_n;
                bool _S2298 = is_inside_7 != _S2093;
                float3  _S2299 = _slang_select(_S2298, _S2297,_S2296);
                float3  _S2300 = (&ray_3)->origin + make_float3 (_S2295) * _S2299;
                (&ray_3)->origin = _S2300;
            }
            passes_0 = diffused_1;
            throughput_10 = throughput_11;
            chain_throughput_1 = chain_throughput_2;
            density_15 = density_16;
            viewed_1 = _S2089;
            sky_pdf_3 = _S2258;
            spread_4 = _S2261;
            reconnection_0 = f_15;
            is_inside_5 = is_inside_7;
        }
        else
        {
            (&prev_1)->rough = false;
            (&prev_1)->pdf = 0.0f;
            straight_0 = false;
            passes_0 = false;
            counts_10 = counts_7;
            throughput_10 = throughput_7;
            density_15 = density_13;
            viewed_1 = viewed_0;
            diffused_2 = diffused_0;
            min_pdf_4 = min_pdf_2;
            sky_pdf_3 = 0.0f;
            spread_4 = spread_1;
            is_inside_5 = is_inside_6;
        }
        bool _S2301 = !scatter_2;
        if(_S2301)
        {
            refracted_9 = true;
        }
        else
        {
            refracted_9 = straight_0;
        }
        if(refracted_9)
        {
            _S2003 = true;
        }
        else
        {
            _S2003 = passes_0;
        }
        if(_S2003)
        {
            _S2004 = last_b_0 < 30U;
        }
        else
        {
            _S2004 = false;
        }
        if(_S2004)
        {
            uint last_b_1 = last_b_0 + 1U;
            last_b_0 = last_b_1;
        }
        if(_S2301)
        {
            wrong_side_0 = true;
        }
        else
        {
            wrong_side_0 = straight_0;
        }
        if(wrong_side_0)
        {
            _S2084 = true;
        }
        else
        {
            _S2084 = passes_0;
        }
        if(_S2084)
        {
            uint passed_through_1 = passed_through_0 + 1U;
            passed_through_0 = passed_through_1;
        }
        if(_S2301)
        {
            _S2085 = true;
        }
        else
        {
            _S2085 = straight_0;
        }
        if(_S2085)
        {
            uint _S2302 = counted(counts_10, 24U);
            counts_9 = _S2302;
        }
        else
        {
            counts_9 = counts_10;
        }
        if(layered_0)
        {
            layered_0 = true;
        }
        else
        {
            layered_0 = passes_0;
        }
        bool _S2303 = b_7 >= last_b_0;
        if(_S2303)
        {
            if(nee_3)
            {
                _S2086 = true;
            }
            else
            {
                _S2086 = _S2301;
            }
        }
        else
        {
            _S2086 = false;
        }
        if(_S1915)
        {
            bool _S2304 = !_S1917;
            last_0 = _S2304;
        }
        else
        {
            last_0 = _S2086;
        }
        if(replay_2)
        {
            _S2087 = last_0;
        }
        else
        {
            _S2087 = false;
        }
        if(_S2087)
        {
            return _S1668;
        }
        if(_S1927)
        {
            if(collides_0)
            {
                float3  _S2305 = pathColor(throughput_10 * emission_1, spectral_weight_1, wavelength_15);
                Reservoir candidate_8 = chain_1;
                uint _S2306 = extractBits_0((&chain_1)->path, 10U, 2U);
                bool _S2307 = _S2306 == 1U;
                if(_S2307)
                {
                    float3  _S2308 = safeDivide(_S2305, chain_throughput_1);
                    (&candidate_8)->radiance = _S2308;
                }
                Reservoir _S2309 = withEnd(candidate_8, 2U, b_7, _S2305, counts_9);
                offer(sel_8, _S2309, _S2305 * make_float3 (scale_4) / make_float3 (density_15));
            }
            if(collides_0)
            {
                _S2088 = true;
            }
            else
            {
                _S2088 = scatter_2;
            }
            if(_S2088)
            {
                float _S2310 = survivalProbability(abs_0(throughput_10), density_15);
                density_16 = _S2310;
            }
            else
            {
                density_16 = 1.0f;
            }
            if(last_0)
            {
                _S2089 = true;
            }
            else
            {
                bool _S2311 = density_16 < 1.0f;
                if(_S2311)
                {
                    uint _S2312 = noiseAddress(_S1691, b_7);
                    Random _S2313 = draw(_S2312, 8U);
                    _S2089 = density_16 < (_S2313.value);
                }
                else
                {
                    _S2089 = false;
                }
            }
            if(_S2089)
            {
                break;
            }
            float _S2314 = density_15 * density_16;
            density_16 = _S2314;
        }
        else
        {
            density_16 = density_15;
        }
        uint _S2315 = layer_1 ^ 1U;
        uint _S2316 = _slang_select(passes_0, _S2315,0U);
        uint b_10;
        if(passes_0)
        {
            (&prev_1)->rough = false;
            (&hit_4)->distance = 0.0f;
            b_10 = b_7;
            viewed_0 = viewed_1;
            throughput_3 = throughput_10;
            min_pdf_2 = min_pdf_4;
            diffused_1 = diffused_2;
            counts_7 = counts_9;
            density_11 = density_16;
            sky_pdf_1 = sky_pdf_3;
            spread_1 = spread_4;
            uint _S2317 = b_10 + 1U;
            raster_1 = _S1827;
            b_7 = _S2317;
            layer_1 = _S2316;
            passed_0 = passes_0;
            diffused_0 = diffused_1;
            continue;
        }
        if(straight_0)
        {
            _S2088 = true;
        }
        else
        {
            _S2088 = _S1901;
        }
        if(_S2088)
        {
            _S2089 = true;
        }
        else
        {
            _S2089 = collides_0;
        }
        bool _S2318 = !_S2089;
        if(_S2318)
        {
            hit_4 = _S1973;
        }
        FKRay _S2319 = ray_3;
        float _S2320 = distance_1(reconnection_0, (&ray_3)->origin) * 1.0010000467300415f;
        if(replay_2)
        {
            _S2090 = _S1956;
        }
        else
        {
            _S2090 = false;
        }
        if(_S2090)
        {
            _S2091 = _S1672 == 1U;
        }
        else
        {
            _S2091 = false;
        }
        float _S2321 = _slang_select(_S2091, _S2320,4.294967296e+09f);
        FKHit _S2322 = (fcptTraverseInstanceBVH((_S2319), (_S1842), (_S2321), (!_S1901), (hit_4), (viewed_1)));
        hit_4 = _S2322;
        if(replay_2)
        {
            _S2092 = _S1956;
        }
        else
        {
            _S2092 = false;
        }
        if(_S2092)
        {
            _S2093 = _S1672 == 1U;
        }
        else
        {
            _S2093 = false;
        }
        if(_S2093)
        {
            _S2094 = ((&hit_4)->instance_index) == (_S1680.instance_index);
        }
        else
        {
            _S2094 = false;
        }
        if(_S2094)
        {
            _S2095 = ((&hit_4)->triangle_index) == (_S1680.triangle_index);
        }
        else
        {
            _S2095 = false;
        }
        if(_S2095)
        {
            (&hit_4)->uv = _S1680.uv;
            float _S2323 = distance_1(reconnection_0, (&ray_3)->origin);
            (&hit_4)->distance = _S2323;
        }
        if(replay_2)
        {
            _S2096 = _S1956;
        }
        else
        {
            _S2096 = false;
        }
        if(_S2096)
        {
            _S2097 = _S1672 == 3U;
        }
        else
        {
            _S2097 = false;
        }
        if(_S2097)
        {
            _S2098 = ((&hit_4)->instance_index) != 4294967295U;
        }
        else
        {
            _S2098 = false;
        }
        if(_S2098)
        {
            return _S1668;
        }
        Reservoir _S2324 = chain_1;
        uint _S2325 = filling_2;
        for(;;)
        {
            bool _S2326 = (fcptVaryingUsed());
            if(_S2326)
            {
                _S2099 = _S2325 != 4294967295U;
            }
            else
            {
                _S2099 = false;
            }
            if(_S2099)
            {
                float _S2327 = (fcptMajorant((_S2325)));
                bool _S2328 = _S2327 > 0.0f;
                collides_1 = _S2328;
            }
            else
            {
                bool _S2329 = any_1(scatter_in_0 > make_float3 (0.0f));
                collides_1 = _S2329;
            }
            if(replay_2)
            {
                _S2100 = _S1956;
            }
            else
            {
                _S2100 = false;
            }
            if(_S2100)
            {
                _S2101 = _S1672 == 1U;
            }
            else
            {
                _S2101 = false;
            }
            if(_S2101)
            {
                _S2102 = collides_1;
            }
            else
            {
                _S2102 = false;
            }
            if(_S2102)
            {
                ended_0 = _S1668;
                diffused_1 = diffused_2;
                min_pdf_3 = min_pdf_4;
                counts_8 = counts_9;
                sky_pdf_2 = sky_pdf_3;
                spread_2 = spread_4;
                width_4 = width_3;
                density_12 = density_16;
                throughput_9 = throughput_10;
                b_10 = b_7;
                _S2103 = true;
                break;
            }
            bool _S2330 = (&prev_1)->rough;
            if(_S2330)
            {
                _S2103 = !collides_1;
            }
            else
            {
                _S2103 = false;
            }
            (&prev_1)->rough = _S2103;
            uint _S2331 = b_7 + 320U;
            bool _S2332 = b_7 == 4294967295U;
            uint _S2333 = _slang_select(_S2332, 384U,_S2331);
            uint _S2334 = stream(_S1691, _S2333);
            uint tracking_1 = _S2334;
            weight_2 = throughput_4;
            glowed_0 = _S1667;
            b_10 = b_7;
            throughput_11 = throughput_10;
            density_12 = density_16;
            counts_8 = counts_9;
            spread_2 = spread_4;
            width_4 = width_3;
            min_pdf_3 = min_pdf_4;
            diffused_1 = diffused_2;
            sky_pdf_2 = sky_pdf_3;
            for(;;)
            {
                if(((&hit_4)->instance_index) != 4294967295U)
                {
                }
                else
                {
                    _S1666 = int(2);
                    break;
                }
                float _S2335 = (&hit_4)->distance;
                if(_S2099)
                {
                    float3  _S2336 = (&ray_3)->origin;
                    float3  _S2337 = (&ray_3)->unit_direction;
                    float _S2338 = (&hit_4)->distance;
                    bool _S2339 = b_10 == 4294967295U;
                    uint _S2340 = _slang_select(_S2339, 0U,b_10);
                    uint _S2341 = (&prev_1)->lobe;
                    uint _S2342 = _slang_select(_S2339, 3U,_S2341);
                    float _S2343 = (fcptTrackMedium((_S2325), (_S2336), (_S2337), (_S2338), (&tracking_1), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S2340), (_S2342), (_S2339)));
                    spread_3 = _S2343;
                }
                else
                {
                    if(collides_1)
                    {
                        uint _S2344 = noiseAddress(_S1691, b_10);
                        Random _S2345 = draw(_S2344, 10U);
                        float _S2346 = 3.0f * _S2345.value;
                        uint _S2347 = (U32_min((uint(_S2346)), (2U)));
                        float _S2348 = - (F32_log((1.0f - (_S2346 - float(_S2347))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S2347);
                        spread_3 = _S2348;
                    }
                    else
                    {
                        spread_3 = _S2335;
                    }
                }
                bool _S2349 = !(spread_3 < ((&hit_4)->distance));
                if(_S2349)
                {
                    _S1666 = int(2);
                    break;
                }
                fcptScattered((scatter_in_0), (extinction_in_0));
                if(_S2099)
                {
                    _S2104 = _S1927;
                }
                else
                {
                    _S2104 = false;
                }
                if(_S2104)
                {
                    _S2105 = (b_10 + 1U) <= last_b_0;
                }
                else
                {
                    _S2105 = false;
                }
                if(_S2105)
                {
                    float3  _S2350 = pathColor(throughput_11 * glowed_0, spectral_weight_1, wavelength_15);
                    float3  _S2351 = _S2350 / make_float3 (density_12);
                    float3  _S2352 = sel_8->glow + _S2351;
                    sel_8->glow = _S2352;
                }
                else
                {
                }
                glowed_0 = _S1667;
                uint b_11 = b_10 + 1U;
                bool _S2353 = b_11 > last_b_0;
                if(_S2353)
                {
                    _S2106 = true;
                }
                else
                {
                    bool _S2354 = withinLimits(counts_8, limits_2);
                    _S2106 = !_S2354;
                }
                if(_S2106)
                {
                    _S1666 = int(1);
                    ended_0 = _S1668;
                    spread_3 = spread_2;
                    width_5 = width_4;
                    throughput_9 = throughput_11;
                    b_8 = b_11;
                    break;
                }
                float3  _S2355 = (&ray_3)->origin + make_float3 (spread_3) * (&ray_3)->unit_direction;
                (&ray_3)->origin = _S2355;
                bool _S2356 = !_S2099;
                if(_S2356)
                {
                    float3  _S2357 = flightWeight_0(scatter_in_0, extinction_in_0, spread_3, true);
                    float3  _S2358 = throughput_11 * _S2357;
                    throughput_9 = _S2358;
                }
                else
                {
                    if(_S1950)
                    {
                        float _S2359 = upsample(weight_2, wavelength_15);
                        float3  _S2360 = throughput_11 * make_float3 (_S2359);
                        throughput_9 = _S2360;
                    }
                    else
                    {
                        float3  _S2361 = throughput_11 * weight_2;
                        throughput_9 = _S2361;
                    }
                }
                uint _S2362 = stream(_S1691, b_11 + 320U);
                tracking_1 = _S2362;
                weight_2 = throughput_4;
                float width_8 = width_4 + spread_2 * spread_3;
                float _S2363 = spread_2 + 3.14159274101257324f;
                if(_S1927)
                {
                    _S2107 = true;
                }
                else
                {
                    bool _S2364 = b_11 == _S1679;
                    if(_S2364)
                    {
                        _S2107 = _S2356;
                    }
                    else
                    {
                        _S2107 = false;
                    }
                }
                if(_S2107)
                {
                    float3  _S2365 = (&ray_3)->origin;
                    float3  _S2366 = (&ray_3)->unit_direction;
                    float3  _S2367 = (&ray_3)->unit_direction;
                    uint _S2368 = noiseAddress(_S1691, b_11);
                    float3  _S2369 = extinction_in_0;
                    float3  _S2370 = extinction_in_0;
                    uint2  _S2371 = make_uint2 (_S2325);
                    float3  _S2372 = (&ray_3)->unit_direction;
                    uint _S2373 = arrivalLobe_0(b_11, (&prev_1)->lobe);
                    FKHit _S2374 = _S1973;
                    ShadowContext _S2375 = ShadowContext_x24init_0(_S2369, _S2370, _S2371, _S2372, b_11, _S2373, false, spread_3, width_8, &_S2374, false);
                    uint _S2376 = b_11 - passed_through_0;
                    ShadowContext _S2377 = _S2375;
                    TreeSample _S2378 = sampleLightTree_0(_S2365, _S2366, _S2367, 0.0f, true, _S2368, &_S2377, _S2376);
                    float _S2379 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S2378.dir));
                    bool _S2380 = b_11 < last_b_0;
                    if(_S2380)
                    {
                        _S2108 = (_S2378.density) > 0.0f;
                    }
                    else
                    {
                        _S2108 = false;
                    }
                    float _S2381 = _slang_select(_S2108, _S2379,0.0f);
                    float3  _S2382 = throughput_9 * _S2378.radiance;
                    float _S2383 = powerHeuristic(_S2378.density, _S2381);
                    float3  _S2384 = pathColor(_S2382 * make_float3 (_S2379 * _S2383), spectral_weight_1, wavelength_15);
                    f_15 = _S2384;
                }
                else
                {
                    f_15 = _S1667;
                }
                if(replay_2)
                {
                    _S2108 = b_11 == _S1679;
                }
                else
                {
                    _S2108 = false;
                }
                if(_S2108)
                {
                    bool _S2385 = _S1672 == 2U;
                    if(_S2385)
                    {
                        float _S2386 = resamplingTarget(f_15);
                        _S2109 = _S2386 > 0.0f;
                    }
                    else
                    {
                        _S2109 = false;
                    }
                    if(_S2109)
                    {
                        Shift _S2387 = Shift_x24init_0(f_15, 1.0f);
                        _S1666 = int(1);
                        ended_0 = _S2387;
                        spread_3 = _S2363;
                        width_5 = width_8;
                        b_8 = b_11;
                        break;
                    }
                    _S1666 = int(1);
                    ended_0 = _S1668;
                    spread_3 = _S2363;
                    width_5 = width_8;
                    b_8 = b_11;
                    break;
                }
                if(replay_2)
                {
                    _S2109 = b_11 >= last_b_0;
                }
                else
                {
                    _S2109 = false;
                }
                if(_S2109)
                {
                    _S1666 = int(1);
                    ended_0 = _S1668;
                    spread_3 = _S2363;
                    width_5 = width_8;
                    b_8 = b_11;
                    break;
                }
                if(_S1927)
                {
                    Reservoir candidate_9 = _S2324;
                    uint _S2388 = extractBits_0(_S2324.path, 24U, 8U);
                    uint _S2389 = insertBits_0(0U, _S2388, 24U, 8U);
                    uint _S2390 = extractBits_0(_S2324.path, 10U, 2U);
                    bool _S2391 = _S2390 == 1U;
                    if(_S2391)
                    {
                        float3  _S2392 = safeDivide(f_15, chain_throughput_1);
                        (&candidate_9)->radiance = _S2392;
                        bool _S2393 = blurs(_S1701, min_pdf_3);
                        uint _S2394 = suffixBounces(counts_8, _S2324.bounces, false, _S2393);
                        (&candidate_9)->bounces = _S2394;
                    }
                    else
                    {
                        uint _S2395 = insertBits_0(_S2389, b_11 + 1U, 5U, 5U);
                        uint _S2396 = insertBits_0(_S2395, 2U, 10U, 2U);
                        (&candidate_9)->path = _S2396;
                    }
                    Reservoir _S2397 = withEnd(candidate_9, 0U, b_11, f_15, counts_8);
                    offer(sel_8, _S2397, f_15 * make_float3 (scale_4) / make_float3 (density_12));
                    float _S2398 = survivalProbability(abs_0(throughput_9), density_12);
                    bool _S2399 = b_11 >= last_b_0;
                    if(_S2399)
                    {
                        _S2110 = true;
                    }
                    else
                    {
                        bool _S2400 = _S2398 < 1.0f;
                        if(_S2400)
                        {
                            uint _S2401 = noiseAddress(_S1691, b_11);
                            Random _S2402 = draw(_S2401, 8U);
                            _S2110 = _S2398 < (_S2402.value);
                        }
                        else
                        {
                            _S2110 = false;
                        }
                    }
                    if(_S2110)
                    {
                        _S1666 = int(1);
                        ended_0 = _S1668;
                        spread_3 = _S2363;
                        width_5 = width_8;
                        b_8 = b_11;
                        break;
                    }
                    float _S2403 = density_12 * _S2398;
                    density_12 = _S2403;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S2404 = noiseAddress(_S1691, b_11);
                float3  _S2405 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S2404, &phase_pdf_1);
                (&ray_3)->unit_direction = _S2405;
                uint _S2406 = taken(counts_8, 18U);
                float _S2407 = (F32_min((min_pdf_3), (phase_pdf_1)));
                NEEVertex _S2408 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_3)->origin, _S1667, (&ray_3)->origin);
                nee_vertex_1 = _S2408;
                Vertex _S2409 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_5);
                prev_1 = _S2409;
                float _S2410 = (&prev_1)->pdf;
                FKRay _S2411 = ray_3;
                FKHit _S2412 = (fcptTraverseInstanceBVH((_S2411), (true), (4.294967296e+09f), (false), (_S1973), (false)));
                hit_4 = _S2412;
                b_10 = b_11;
                throughput_11 = throughput_9;
                counts_8 = _S2406;
                spread_2 = _S2363;
                width_4 = width_8;
                min_pdf_3 = _S2407;
                diffused_1 = false;
                sky_pdf_2 = _S2410;
            }
            if(_S1666 != int(2))
            {
                spread_2 = spread_3;
                width_4 = width_5;
                b_10 = b_8;
                _S2103 = true;
                break;
            }
            ended_0 = _S1668;
            throughput_9 = throughput_11;
            _S2103 = false;
            break;
        }
        if(_S2103)
        {
            return ended_0;
        }
        if(viewed_1)
        {
            _S2104 = b_10 == b_7;
        }
        else
        {
            _S2104 = false;
        }
        bool _S2413 = ((&hit_4)->instance_index) == 4294967295U;
        if(_S2413)
        {
            bool _S2414 = b_10 >= last_b_0;
            if(_S2414)
            {
                passed_0 = !straight_0;
            }
            else
            {
                passed_0 = false;
            }
            if(passed_0)
            {
                return _S1668;
            }
            bool _S2415 = blurs(_S1701, min_pdf_3);
            Reservoir _S2416 = chain_1;
            FKRay _S2417 = ray_3;
            Vertex _S2418 = prev_1;
            NEEVertex _S2419 = nee_vertex_1;
            Shift _S2420 = escape_0(r_9, replay_2, _S1679, _S1672, _S1670, _S1673, scale_4, _S1693, &_S2416, chain_throughput_1, b_10, &_S2417, throughput_9, density_12, &_S2418, &_S2419, sky_pdf_2, spectral_weight_1, wavelength_15, counts_8, _S2415, sel_8);
            return _S2420;
        }
        FKHit _S2421 = hit_4;
        uint _S2422 = filling_2;
        float3  _S2423 = scatter_in_0;
        float3  _S2424 = extinction_in_0;
        float3  _S2425 = weight_2;
        float3  _S2426 = glowed_0;
        bool _S2427 = b_10 >= last_b_0;
        float3  _S2428 = _slang_select(_S2427, _S1667,_S2426);
        float3  _S2429 = (&ray_3)->origin + make_float3 (_S2421.distance) * (&ray_3)->unit_direction;
        (&ray_3)->origin = _S2429;
        bool _S2430 = (fcptVaryingUsed());
        if(_S2430)
        {
            _S2105 = _S2422 != 4294967295U;
        }
        else
        {
            _S2105 = false;
        }
        if(_S2105)
        {
            if(_S1927)
            {
                float3  _S2431 = pathColor(throughput_9 * _S2428, spectral_weight_1, wavelength_15);
                float3  _S2432 = _S2431 / make_float3 (density_12);
                float3  _S2433 = sel_8->glow + _S2432;
                sel_8->glow = _S2433;
            }
            else
            {
            }
            float3  _S2434 = throughput_9 * _S2425;
            throughput_11 = _S2434;
        }
        else
        {
            bool _S2435 = any_1(_S2424 > _S1667);
            if(_S2435)
            {
                float3  _S2436 = flightWeight_0(_S2423, _S2424, _S2421.distance, false);
                float3  _S2437 = throughput_9 * _S2436;
                throughput_11 = _S2437;
            }
            else
            {
                throughput_11 = throughput_9;
            }
        }
        float width_9 = width_4 + spread_2 * _S2421.distance;
        viewed_0 = _S2104;
        width_3 = width_9;
        throughput_3 = throughput_11;
        min_pdf_2 = min_pdf_3;
        counts_7 = counts_8;
        density_11 = density_12;
        sky_pdf_1 = sky_pdf_2;
        spread_1 = spread_2;
        uint _S2317 = b_10 + 1U;
        raster_1 = _S1827;
        b_7 = _S2317;
        layer_1 = _S2316;
        passed_0 = passes_0;
        diffused_0 = diffused_1;
    }
    return _S1668;
}

__device__ static const FixedArray<float, 4>  HAIR_TILTS_0 = { {
    -2.0f, 1.0f, 4.0f, 0.0f
} };
__device__ static const FixedArray<float, 4>  HAIR_WIDTHS_0 = { {
    1.0f, 0.5f, 2.0f, 2.0f
} };
static __device__ float3  tan_0(float3  x_26)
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
        *_slang_vector_get_element_ptr(&result_17, i_35) = (F32_tan((_slang_vector_get_element(x_26, i_35))));
        i_35 = i_35 + int(1);
    }
    return result_17;
}

static __device__ float3  acos_0(float3  x_27)
{
    float3  result_18;
    int i_36 = int(0);
    for(;;)
    {
        if(i_36 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_18, i_36) = (F32_acos((_slang_vector_get_element(x_27, i_36))));
        i_36 = i_36 + int(1);
    }
    return result_18;
}

__device__ Random normal_distribution(uint state_4)
{
    Random _S2438 = pcg(state_4);
    Random _S2439 = pcg(_S2438.state);
    float _S2440 = 6.28318548202514648f * _S2438.value;
    float _S2441 = (F32_sqrt((-2.0f * clamp_0((F32_log((_S2439.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S2439.state, _S2441 * (F32_cos((_S2440))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_5, float3  value_2)
{
    RandomSphere _S2442;
    (&_S2442)->state = state_5;
    (&_S2442)->value = value_2;
    return _S2442;
}

__device__ RandomSphere random_sphere(uint state_6)
{
    Random _S2443 = normal_distribution(state_6);
    Random _S2444 = normal_distribution(_S2443.state);
    Random _S2445 = normal_distribution(_S2444.state);
    float3  _S2446 = make_float3 (_S2443.value, _S2444.value, _S2445.value);
    float3  _S2447 = ((((_S2446)) * make_float3(rnorm3df(((_S2446)).x, ((_S2446)).y, ((_S2446)).z))));
    return RandomSphere_x24init_0(_S2445.state, _S2447);
}

__device__ float3  worldToTangent(float3  v_12, float3  n_16)
{
    float3  a_10 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S2448 = (F32_abs((dot_0(n_16, a_10)))) > 0.9999847412109375f;
    float3  a_11;
    if(_S2448)
    {
        float3  _S2449 = make_float3 (1.0f, 0.0f, 0.0f);
        a_11 = _S2449;
    }
    else
    {
        a_11 = a_10;
    }
    float3  _S2450 = cross_0(n_16, a_11);
    float3  _S2451 = ((((_S2450)) * make_float3(rnorm3df(((_S2450)).x, ((_S2450)).y, ((_S2450)).z))));
    float3  _S2452 = cross_0(n_16, _S2451);
    return make_float3 (dot_0(v_12, _S2451), dot_0(v_12, n_16), dot_0(v_12, _S2452));
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_17)
{
    float3  t_12;
    float3  _S2453 = p1_0 - p0_0;
    float3  _S2454 = p2_0 - p0_0;
    float2  _S2455 = uv1_0 - uv0_0;
    float2  _S2456 = uv2_0 - uv0_0;
    float _S2457 = _S2455.x;
    float _S2458 = _S2456.y;
    float _S2459 = _S2455.y;
    float _S2460 = _S2456.x;
    float _S2461 = _S2457 * _S2458 - _S2459 * _S2460;
    float _S2462 = 1.0f / _S2461;
    float3  t_13 = (_S2453 * make_float3 (_S2458) - _S2454 * make_float3 (_S2459)) * make_float3 (_S2462);
    float3  _S2463 = (_S2454 * make_float3 (_S2457) - _S2453 * make_float3 (_S2460)) * make_float3 (_S2462);
    for(;;)
    {
        float3  _S2464 = t_13 - n_17 * make_float3 (dot_0(n_17, t_13));
        bool _S2465 = (dot_0(_S2464, _S2464)) > 0.0f;
        if(_S2465)
        {
            float3  _S2466 = ((((_S2464)) * make_float3(rnorm3df(((_S2464)).x, ((_S2464)).y, ((_S2464)).z))));
            t_12 = _S2466;
            break;
        }
        float3  _S2467 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_17);
        float3  _S2468 = ((((_S2467)) * make_float3(rnorm3df(((_S2467)).x, ((_S2467)).y, ((_S2467)).z))));
        t_12 = _S2468;
        break;
    }
    bool _S2469 = (dot_0(cross_0(n_17, t_12), _S2463)) > 0.0f;
    if(_S2469)
    {
        float3  _S2470 = negate_0(t_12);
        t_12 = _S2470;
    }
    float3  _S2471 = cross_0(n_17, t_12);
    return makeMatrix<float, 3, 3> (t_12, _S2471, n_17);
}

__device__ float3  tangentToWorldNormalMap(float3  v_13, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_13, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_5, float3  uvw_0, float3  position_1)
{
    float3  _S2472 = t1_0 - t0_0;
    float3  _S2473 = t2_2 - t0_0;
    float3  _S2474 = t2_2 - t1_0;
    float _S2475 = (F32_min((length_0(_S2472)), ((F32_min((length_0(_S2473)), (length_0(_S2474)))))));
    float3  _S2476 = make_float3 (distance_1(position_1, t0_0), distance_1(position_1, t1_0), distance_1(position_1, t2_2));
    float3  _S2477 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S2478 = dot_0(geometry_n_5, _S2477);
    float3  _S2479 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S2480 = dot_0(geometry_n_5, _S2479);
    float3  _S2481 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S2482 = acos_0(min_1(abs_0(make_float3 (_S2478, _S2480, dot_0(geometry_n_5, _S2481))), make_float3 (1.0f)));
    float3  _S2483 = clamp_1(tan_0(_S2482), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_0(dot_0(_S2476 * _S2483, uvw_0), 0.0f, _S2475 * 0.125f);
}

__device__ bool passesLight(float transmission_2, float3  translucent_1)
{
    bool _S2484 = transmission_2 > 0.0f;
    bool _S2485;
    if(_S2484)
    {
        _S2485 = true;
    }
    else
    {
        float _S2486 = rgb_to_greyscale(translucent_1);
        _S2485 = _S2486 > 0.0f;
    }
    return _S2485;
}

__device__ Weights normalWeights(float3  in_dir_17, float3  n_18, BSDFMaterial material_34, float eta_i_14, float eta_o_13)
{
    float3  _S2487 = negate_0(in_dir_17);
    float _S2488 = sign_0(dot_0(n_18, _S2487));
    float3  _S2489 = n_18 * make_float3 (_S2488);
    CoatFrame _S2490 = coatFrame(material_34, _S2489);
    float3  _S2491 = make_float3 (0.0f);
    bool _S2492 = (material_34.coat) > 0.0f;
    float3  _S2493 = _slang_select(_S2492, _S2490.normal,_S2491);
    AnisotropicFrame _S2494 = anisotropicFrame(material_34, _S2489);
    SheenProfile _S2495 = sheenProfile(_S2487, _S2489, material_34);
    float3  _S2496 = coatSeries(_S2490, material_34);
    Weights _S2497 = lobeWeights(in_dir_17, _S2487, _S2489, _S2489, _S2493, _S2489, _S2493, _S2494, _S2495, _S2490, _S2496, material_34, eta_i_14, eta_o_13);
    return _S2497;
}

__device__ float stratifiedWavelengthU(uint pixel_1, uint n_19, float u_6)
{
    uint _S2498 = wavelengthStratum(pixel_1, n_19);
    return (float(_S2498) + u_6) / 128.0f;
}

__device__ float3  straightThrough(BSDFMaterial material_35)
{
    return make_float3 (material_35.transmission * (1.0f - material_35.metallic)) * sqrt_0(material_35.albedo);
}

__device__ float hairRow(float3  in_dir_18, float3  t_14, float3  out_dir_5, uint p_16, float w_20, float alpha_9, uint nt_0)
{
    uint _S2499 = p_16 % 4U;
    float _S2500 = w_20 * HAIR_WIDTHS_0[_S2499];
    float _S2501 = (F32_asin((clamp_0(dot_0(out_dir_5, t_14), -1.0f, 1.0f)))) - (F32_asin((clamp_0(dot_0(in_dir_18, t_14), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S2499] * alpha_9;
    return ((F32_asinh((_S2501 / _S2500))) / (F32_asinh((3.14159274101257324f / _S2500))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_19, float3  t_15, float3  out_dir_6, uint np_0)
{
    float3  _S2502 = worldToTangent(out_dir_6, t_15);
    float3  _S2503 = worldToTangent(in_dir_19, t_15);
    return (F32_frac((((F32_atan2((_S2502.z), (_S2502.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S2503.z), (1.17549435082228751e-38f - _S2503.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_20, float3  t_16, uint p_17, float row_0, float column_0, float w_21, float alpha_10, uint nt_1, uint np_1)
{
    float3  _S2504 = worldToTangent(in_dir_20, t_16);
    uint _S2505 = p_17 % 4U;
    float _S2506 = w_21 * HAIR_WIDTHS_0[_S2505];
    float _S2507 = (F32_asin((clamp_0(dot_0(in_dir_20, t_16), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S2505] * alpha_10 + _S2506 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S2506))))));
    float _S2508 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S2504.z), (1.17549435082228751e-38f - _S2504.x)));
    float _S2509 = (F32_cos((_S2507)));
    float3  _S2510 = tangentToWorld(make_float3 (_S2509 * (F32_cos((_S2508))), (F32_sin((_S2507))), _S2509 * (F32_sin((_S2508)))), t_16);
    return _S2510;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_20, BSDFMaterial material_36, float coverage_1)
{
    float3  _S2511 = make_float3 (0.0f);
    bool _S2512 = (material_36.ior) == 1.0f;
    float3  through_4;
    if(_S2512)
    {
        float3  _S2513 = straightThrough(material_36);
        through_4 = _S2513;
    }
    else
    {
        through_4 = _S2511;
    }
    CoatFrame _S2514 = coatFrame(material_36, n_20);
    bool _S2515 = (_S2514.ior) > 0.0f;
    if(_S2515)
    {
        float _S2516 = fresnel((F32_abs((dot_0(_S2514.normal, toward_1)))), 1.0f, _S2514.ior);
        float3  _S2517 = mix_0(make_float3 (1.0f), make_float3 (1.0f - _S2516) * material_36.coat_tint, material_36.coat);
        float3  through_5 = through_4 * _S2517;
        through_4 = through_5;
    }
    return through_4 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ SampleBSDF sampleClosures(float3  in_dir_21, float3  n_21, uint offset_7, uint count_10, float wavelength_17, float eta_i_15, float eta_o_14, uint random_init_1)
{
    ClosurePick_0 _S2518 = closuresPick_0(in_dir_21, n_21, offset_7, count_10, wavelength_17, 0.0f, random_init_1);
    float3  _S2519 = make_float3 (0.0f);
    SampleBSDF _S2520 = SampleBSDF_x24init_0(_S2519, _S2519, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S2520;
    bool _S2521 = !((_S2518.total_4) > 0.0f);
    if(_S2521)
    {
        return sample_1;
    }
    SampleBSDF _S2522 = sampleBSDF(in_dir_21, n_21, _S2518.material_26, eta_i_15, eta_o_14, _S2518.facets_4, random_init_1, make_float2 (0.0f));
    sample_1 = _S2522;
    float3  _S2523 = (&sample_1)->throughput * make_float3 (_S2518.total_4);
    (&sample_1)->throughput = _S2523;
    bool _S2524 = count_10 > 1U;
    bool _S2525;
    if(_S2524)
    {
        _S2525 = ((&sample_1)->pdf) > 0.0f;
    }
    else
    {
        _S2525 = false;
    }
    if(_S2525)
    {
        float density_17;
        float3  _S2526 = closuresBSDF(in_dir_21, (&sample_1)->unit_direction, n_21, offset_7, count_10, wavelength_17, 0.0f, 0U, eta_i_15, eta_o_14, (&sample_1)->refracted, random_init_1, &density_17);
        (&sample_1)->pdf = density_17;
    }
    return sample_1;
}

__device__ float rayLight(FKLight light_5, float4  a_row_0, float4  b_row_0, FKRay ray_4, float max_len_1)
{
    float3  a_12 = float3 {a_row_0.x, a_row_0.y, a_row_0.z};
    float3  _S2527 = float3 {b_row_0.x, b_row_0.y, b_row_0.z};
    bool _S2528 = !((dot_0(a_12, a_12)) > 0.0f);
    bool _S2529;
    if(_S2528)
    {
        _S2529 = (a_row_0.w) > 0.0f;
    }
    else
    {
        _S2529 = false;
    }
    float3  a_13;
    float3  b_12;
    if(_S2529)
    {
        Matrix<float, 3, 3>  _S2530 = softDisk(light_5.position, light_5.variance, ray_4.origin);
        float3  _S2531 = _S2530.rows[int(1)] - _S2530.rows[int(0)];
        float3  _S2532 = _S2530.rows[int(2)] - _S2530.rows[int(0)];
        a_13 = _S2531;
        b_12 = _S2532;
    }
    else
    {
        a_13 = a_12;
        b_12 = _S2527;
    }
    float _S2533 = dot_0(a_13, a_13);
    bool _S2534 = !(_S2533 > 0.0f);
    if(_S2534)
    {
        FKRay _S2535 = ray_4;
        float _S2536 = raySphere_0(light_5.position, light_5.variance, &_S2535, max_len_1);
        return _S2536;
    }
    float3  _S2537 = cross_0(a_13, b_12);
    float _S2538 = dot_0(ray_4.unit_direction, _S2537);
    bool _S2539 = !(_S2538 > 0.0f);
    if(_S2539)
    {
        return 4.294967296e+09f;
    }
    float _S2540 = dot_0(light_5.position - ray_4.origin, _S2537) / _S2538;
    bool _S2541 = _S2540 > 0.0000152587890625f;
    if(_S2541)
    {
        _S2529 = _S2540 < max_len_1;
    }
    else
    {
        _S2529 = false;
    }
    bool _S2542 = !_S2529;
    if(_S2542)
    {
        return 4.294967296e+09f;
    }
    float3  _S2543 = ray_4.origin + make_float3 (_S2540) * ray_4.unit_direction - light_5.position;
    float _S2544 = dot_0(_S2543, a_13) / _S2533;
    float _S2545 = dot_0(_S2543, b_12) / dot_0(b_12, b_12);
    float2  _S2546 = make_float2 (_S2544, _S2545);
    float _S2547 = (F32_max((_S2544 * _S2544), (_S2545 * _S2545)));
    float _S2548 = dot_1(_S2546, _S2546);
    bool _S2549 = (a_row_0.w) > 0.0f;
    float _S2550 = _slang_select(_S2549, _S2548,_S2547);
    bool _S2551 = _S2550 <= 1.0f;
    float _S2552 = _slang_select(_S2551, _S2540,4.294967296e+09f);
    return _S2552;
}

__device__ float3  skyBSDF(float3  in_dir_22, float3  dir_17, FKSurface surface_12, BSDFMaterial material_37, float2  eta_4, bool is_inside_8, Facets facets_9, float pdf_7)
{
    FKSurface _S2553 = surface_12;
    BSDFMaterial _S2554 = material_37;
    Facets _S2555 = facets_9;
    FixedArray<float3 , 6>  terms_8;
    FixedArray<float, 6>  pdfs_10;
    float3  _S2556 = skyLobes_0(in_dir_22, dir_17, &_S2553, &_S2554, eta_4, is_inside_8, &_S2555, pdf_7, 0U, &terms_8, &pdfs_10);
    return _S2556;
}

__device__ Shift walk_hook(Domain dom_9, Reservoir r_10, bool replay_3, float scale_5, Selection * sel_9)
{
    Domain _S2557 = dom_9;
    Reservoir _S2558 = r_10;
    Shift _S2559 = walk_0(&_S2557, &_S2558, replay_3, scale_5, sel_9);
    return _S2559;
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

__device__ uint noiseWhite(uint x_28, uint y_6, uint t_17, uint size_1)
{
    FixedArray<uint, 4>  ranks_0;
    uint i_37 = 0U;
    for(;;)
    {
        if(i_37 < 4U)
        {
        }
        else
        {
            break;
        }
        uint _S2560 = size_1 - 1U;
        uint _S2561 = (x_28 + size_1 / 2U) & _S2560;
        bool _S2562 = i_37 < 2U;
        uint _S2563 = _slang_select(_S2562, x_28,_S2561);
        uint l_5 = _S2563;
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
            uint _S2564 = hash(((r_11 ^ (t_17 << 16U)) ^ (k_17 << 28U)) ^ ((i_37 & 1U) << 31U));
            uint _S2565 = l_5 ^ (_S2564 & _S2560);
            uint k_18 = k_17 + 1U;
            l_5 = r_11;
            r_11 = _S2565;
            k_17 = k_18;
        }
        uint _S2566 = l_5 + r_11 * size_1;
        uint _S2567 = size_1 * size_1;
        bool _S2568 = _S2567 >= 65536U;
        if(_S2568)
        {
            uint _S2569 = _S2566 / (_S2567 / 65536U);
            ranks_0[i_37] = _S2569;
        }
        else
        {
            uint _S2570 = 65536U / _S2567;
            uint _S2571 = _S2566 * _S2570;
            ranks_0[i_37] = _S2571;
        }
        uint i_38 = i_37 + 1U;
        i_37 = i_38;
    }
    bool _S2572 = (ranks_0[int(0)]) == 65535U;
    bool _S2573;
    if(_S2572)
    {
        _S2573 = (ranks_0[int(1)]) == 65535U;
    }
    else
    {
        _S2573 = false;
    }
    bool _S2574 = (ranks_0[int(2)]) == 65535U;
    bool _S2575;
    if(_S2574)
    {
        _S2575 = (ranks_0[int(3)]) == 65535U;
    }
    else
    {
        _S2575 = false;
    }
    if(_S2573)
    {
        _S2573 = (ranks_0[int(3)]) != 65535U;
    }
    else
    {
        _S2573 = false;
    }
    if(_S2573)
    {
        _S2573 = true;
    }
    else
    {
        if(_S2575)
        {
            _S2573 = (ranks_0[int(1)]) != 65535U;
        }
        else
        {
            _S2573 = false;
        }
    }
    uint _S2576 = ranks_0[int(0)];
    uint _S2577 = ranks_0[int(1)];
    uint _S2578 = ranks_0[int(3)];
    uint _S2579 = _slang_select(_S2573, _S2578,_S2577);
    return _S2576 | (_S2579 << 16U);
}

__device__ uint3  noiseBlock(uint sweep_0, uint colour_0, uint block_0, uint size_2)
{
    uint _S2580 = hash(sweep_0 * 7919U + 1U);
    uint _S2581 = size_2 / 16U;
    uint _S2582 = block_0 % _S2581;
    uint _S2583 = block_0 / _S2581;
    uint _S2584 = _S2583 % _S2581;
    uint _S2585 = block_0 / (_S2581 * _S2581);
    uint3  _S2586 = make_uint3 (_S2582, _S2584, _S2585);
    uint3  _S2587 = make_uint3 (colour_0 & 1U, (colour_0 >> 1U) & 1U, colour_0 >> 2U);
    return _S2586 * make_uint3 (16U) + _S2587 * make_uint3 (8U) + make_uint3 (_S2580 & 7U, (_S2580 >> 3U) & 7U, (_S2580 >> 6U) & 7U);
}

#undef Matrix
