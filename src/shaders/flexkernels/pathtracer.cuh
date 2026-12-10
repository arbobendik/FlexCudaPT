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

static __device__ uint2  sobolSeed_0(uint address_0, uint variable_0)
{
    uint _S318 = variable_0 & 2147483647U;
    bool _S319 = _S318 == 4U;
    bool _S320;
    if(_S319)
    {
        _S320 = true;
    }
    else
    {
        _S320 = _S318 == 8U;
    }
    uint _S321 = address_0 & 4194303U;
    uint _S322 = _slang_select(_S319, 5U,3U);
    uint _S323 = _slang_select(_S320, _S322,_S318);
    uint _S324 = stream(_S321, _S323);
    bool _S325 = (variable_0 & 2147483648U) != 0U;
    uint _S326 = _slang_select(_S325, 1U,0U);
    uint _S327 = _slang_select(_S320, 2U,_S326);
    return make_uint2 (_S324, _S327);
}

static __device__ uint reversed_0(uint x_12)
{
    return (U32_reversebits((x_12)));
}

static __device__ uint owen_0(uint x_13, uint seed_4)
{
    uint _S328 = reversed_0(x_13);
    uint v_1 = _S328 + seed_4;
    uint v_2 = v_1 ^ (v_1 * 1817228412U);
    uint v_3 = v_2 ^ (v_2 * 3090095698U);
    uint v_4 = v_3 ^ (v_3 * 3350193720U);
    uint v_5 = v_4 ^ (v_4 * 2367878886U);
    uint _S329 = reversed_0(v_5);
    return _S329;
}

__device__ static const FixedArray<uint, 9>  SOBOL_1_0 = { {
    2147483648U, 3221225472U, 2684354560U, 4026531840U, 2281701376U, 3422552064U, 2852126720U, 4278190080U, 2155872256U
} };
__device__ static const FixedArray<uint, 9>  SOBOL_2_0 = { {
    2147483648U, 3221225472U, 1610612736U, 2415919104U, 3892314112U, 1543503872U, 2382364672U, 3305111552U, 1753219072U
} };
static __device__ uint sobol_0(uint i_5, uint d_0)
{
    bool _S330 = d_0 == 0U;
    if(_S330)
    {
        uint _S331 = reversed_0(i_5);
        return _S331;
    }
    uint j_1 = 0U;
    uint r_3 = 0U;
    for(;;)
    {
        if(j_1 < 9U)
        {
        }
        else
        {
            break;
        }
        uint _S332 = j_1;
        uint _S333 = j_1;
        bool _S334 = d_0 == 2U;
        uint _S335 = _slang_select(_S334, SOBOL_2_0[_S333],SOBOL_1_0[_S332]);
        bool _S336 = ((i_5 >> j_1) & 1U) != 0U;
        uint _S337 = _slang_select(_S336, _S335,0U);
        uint r_4 = r_3 ^ _S337;
        uint j_2 = j_1 + 1U;
        j_1 = j_2;
        r_3 = r_4;
    }
    return r_3;
}

static __device__ float sobolValue_0(uint seed_5, uint i_6, uint d_1)
{
    uint _S338 = sobol_0(i_6, d_1);
    uint _S339 = hash(seed_5 + d_1);
    uint _S340 = owen_0(_S338, _S339);
    return (float(_S340 >> 8U) + 0.5f) / 1.6777216e+07f;
}

__device__ uint2  noiseOffset(uint k_0, uint size_0)
{
    return ((make_uint2 (k_0 * 3242174889U, k_0 * 2447445414U) >> make_uint2 (16U)) * make_uint2 (size_0)) >> make_uint2 (16U);
}

static __device__ uint noiseTexel_0(uint address_1, uint variable_1)
{
    uint _S341 = address_1 >> 23U;
    uint _S342 = _S341 / 32U;
    uint _S343 = (fkBlueNoiseSize());
    uint _S344 = variable_1 & 2147483647U;
    uint _S345 = stream(_S342, _S344);
    uint2  _S346 = make_uint2 (address_1 & 2047U, (address_1 >> 11U) & 2047U);
    uint2  _S347 = noiseOffset(_S344, _S343);
    uint2  _S348 = _S346 + _S347;
    uint2  _S349 = noiseOffset(4096U + _S342, _S343);
    uint2  _S350 = (_S348 + _S349 + make_uint2 (_S345, _S345 >> 16U)) & make_uint2 (_S343 - 1U);
    uint _S351 = (fkBlueNoise((_S350.x), (_S350.y), ((_S341 + ((_S342 * 2654435769U) >> 27U)) % 32U)));
    return _S351;
}

struct Random
{
    uint state;
    float value;
};

static __device__ Random Random_x24init_0(uint state_0, float value_0)
{
    Random _S352;
    (&_S352)->state = state_0;
    (&_S352)->value = value_0;
    return _S352;
}

__device__ Random pcg(uint state_1)
{
    uint _S353 = hash(state_1);
    float value_1 = float(_S353 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S353, value_1);
}

static __device__ float noiseValue_0(uint rank_0)
{
    return (float(rank_0 & 65535U) + 0.5f) / 6.5536e+04f;
}

__device__ __noinline__ float2  drawPair(uint address_2, uint variable_2)
{
    bool _S354 = (address_2 & 4194304U) != 0U;
    if(_S354)
    {
        uint2  _S355 = sobolSeed_0(address_2, variable_2);
        uint _S356 = _S355.x;
        uint _S357 = owen_0(address_2 >> 23U, _S356);
        uint _S358 = _S357 & 511U;
        float _S359 = sobolValue_0(_S356, _S358, 0U);
        float _S360 = sobolValue_0(_S356, _S358, 1U);
        return make_float2 (_S359, _S360);
    }
    uint _S361 = noiseTexel_0(address_2, variable_2);
    bool _S362 = _S361 == 4294967295U;
    if(_S362)
    {
        uint _S363 = stream(address_2, variable_2);
        Random _S364 = pcg(_S363);
        Random _S365 = pcg(_S364.state);
        return make_float2 (_S364.value, _S365.value);
    }
    float _S366 = noiseValue_0(_S361);
    float _S367 = noiseValue_0(_S361 >> 16U);
    return make_float2 (_S366, _S367);
}

static __device__ SkySample SkySample_x24init_0(float3  dir_6, float3  radiance_0, float3  color_0, uint random_state_2)
{
    SkySample _S368;
    (&_S368)->dir = dir_6;
    (&_S368)->radiance = radiance_0;
    (&_S368)->color = color_0;
    (&_S368)->random_state = random_state_2;
    return _S368;
}

__device__ static const FixedArray<float, 243>  SPECTRAL_PRIMARIES_0 = { {
    0.028201999142766f, 9.99999997475242708e-07f, 0.97179698944091797f, 0.02820000052452087f, 0.0f, 0.97180002927780151f, 0.02819300070405006f, 0.0f, 0.97180700302124023f, 0.0281750001013279f, 0.0f, 0.9718250036239624f, 0.02813299931585789f, 0.0f, 0.97186702489852905f, 0.02804199978709221f, 0.0f, 0.9719579815864563f, 0.02786399982869625f, 0.0f, 0.97213602066040039f, 0.0275299996137619f, 0.0f, 0.9724699854850769f, 0.02692800015211105f, 0.0f, 0.97307199239730835f, 0.02592499926686287f, 0.0f, 0.97407501935958862f, 0.02444599941372871f, 0.0f, 0.97555398941040039f, 0.02258899994194508f, 0.0f, 0.97741097211837769f, 0.02068600058555603f, 0.0f, 0.97931402921676636f, 0.01939599961042404f, 0.0f, 0.98060399293899536f, 0.01972600072622299f, 0.0f, 0.9802740216255188f, 0.02305700071156025f, 0.0f, 0.97694301605224609f, 0.0282990001142025f, 0.00548999989405274f, 0.96621102094650269f, 0.02276800014078617f, 0.04560500010848045f, 0.93162697553634644f, 0.0118180001154542f, 0.11352799832820892f, 0.87465399503707886f, 0.00192399998195469f, 0.20037899911403656f, 0.79769700765609741f, 0.0f, 0.29692500829696655f, 0.70307499170303345f, 0.0f, 0.40064999461174011f, 0.5993499755859375f, 0.0f, 0.50742298364639282f, 0.49257698655128479f, 0.0f, 0.61289197206497192f, 0.38710799813270569f, 0.0f, 0.71311402320861816f, 0.28688600659370422f, 0.0f, 0.8042140007019043f, 0.1957859992980957f, 0.0f, 0.88220900297164917f, 0.11779099702835083f, 0.0f, 0.94313102960586548f, 0.05686900019645691f, 0.0f, 0.98336499929428101f, 0.01663500070571899f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99855601787567139f, 0.00144400005228817f, 0.0f, 0.97892600297927856f, 0.02107400074601173f, 0.03028500080108643f, 0.92923498153686523f, 0.04047999903559685f, 0.10447199642658234f, 0.84615302085876465f, 0.04937500134110451f, 0.21104000508785248f, 0.73897498846054077f, 0.04998499900102615f, 0.33820000290870667f, 0.61719298362731934f, 0.04460699856281281f, 0.47420701384544373f, 0.49019300937652588f, 0.03559999912977219f, 0.60847699642181396f, 0.3664110004901886f, 0.02511199936270714f, 0.73185497522354126f, 0.25317299365997314f, 0.01497200038284063f, 0.83687901496887207f, 0.15642799437046051f, 0.00669299997389317f, 0.91802400350570679f, 0.08053100109100342f, 0.00144499994348735f, 0.97194302082061768f, 0.02805699966847897f, 0.0f, 0.99879997968673706f, 0.00120000005699694f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999701976776123f, 9.99999997475242708e-07f, 1.99999999495048542e-06f, 0.99999499320983887f, 1.99999999495048542e-06f, 3.00000010611256585e-06f, 0.99999302625656128f, 1.99999999495048542e-06f, 4.99999987368937582e-06f, 0.99998897314071655f, 3.99999998990097083e-06f, 7.00000009601353668e-06f, 0.9999840259552002f, 6.00000021222513169e-06f, 0.00000999999974738f, 0.99997901916503906f, 0.0000079999999798f, 0.00001299999985349f, 0.99997401237487793f, 0.00000999999974738f, 0.0000159999999596f, 0.99997299909591675f, 0.00001200000042445f, 0.00001499999962107f, 0.99996697902679443f, 0.00001499999962107f, 0.00001800000063668f, 0.9999690055847168f, 0.00001499999962107f, 0.0000159999999596f, 0.9999619722366333f, 0.00001700000029814f, 0.00002099999983329f
} };
__device__ float upsample(float3  rgb_0, float wavelength_0)
{
    float _S369 = clamp_0((wavelength_0 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S370 = (U32_min((uint(_S369)), (79U)));
    uint _S371 = 3U * _S370;
    float3  _S372 = make_float3 (SPECTRAL_PRIMARIES_0[_S371], SPECTRAL_PRIMARIES_0[_S371 + 1U], SPECTRAL_PRIMARIES_0[_S371 + 2U]);
    float3  _S373 = make_float3 (SPECTRAL_PRIMARIES_0[_S371 + 3U], SPECTRAL_PRIMARIES_0[_S371 + 4U], SPECTRAL_PRIMARIES_0[_S371 + 5U]);
    return dot_0(rgb_0, _S372 + (_S373 - _S372) * make_float3 (_S369 - float(_S370)));
}

__device__ BSDFMaterial atWavelength(BSDFMaterial material_0, float wavelength_1)
{
    BSDFMaterial at_0 = material_0;
    float _S374 = upsample(material_0.albedo, wavelength_1);
    float3  _S375 = make_float3 (_S374);
    (&at_0)->albedo = _S375;
    float _S376 = upsample(material_0.emissive, wavelength_1);
    float3  _S377 = make_float3 (_S376);
    (&at_0)->emissive = _S377;
    float _S378 = upsample(material_0.absorption, wavelength_1);
    float3  _S379 = make_float3 (_S378);
    (&at_0)->absorption = _S379;
    float _S380 = upsample(material_0.specular_tint, wavelength_1);
    float3  _S381 = make_float3 (_S380);
    (&at_0)->specular_tint = _S381;
    float _S382 = upsample(material_0.translucent, wavelength_1);
    float3  _S383 = make_float3 (_S382);
    (&at_0)->translucent = _S383;
    float _S384 = upsample(material_0.sheen, wavelength_1);
    float3  _S385 = make_float3 (_S384);
    (&at_0)->sheen = _S385;
    float _S386 = upsample(material_0.coat_tint, wavelength_1);
    float3  _S387 = make_float3 (_S386);
    (&at_0)->coat_tint = _S387;
    return at_0;
}

__device__ BSDFMaterial pathMaterial(BSDFMaterial material_1, float wavelength_2)
{
    bool _S388 = wavelength_2 > 0.0f;
    BSDFMaterial at_1;
    if(_S388)
    {
        BSDFMaterial _S389 = atWavelength(material_1, wavelength_2);
        at_1 = _S389;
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
    float _S390 = (F32_max((material_2.roughness), (blur_0)));
    (&rough_0)->roughness = _S390;
    float _S391 = (F32_max((material_2.coat_roughness), (blur_0)));
    (&rough_0)->coat_roughness = _S391;
    return rough_0;
}

static __device__ float3  negate_0(float3  x_14)
{
    return - x_14;
}

static __device__ float sign_0(float e_0)
{
    bool _S392 = e_0 < 0.0f;
    float _S393 = _slang_select(_S392, -1.0f,0.0f);
    bool _S394 = e_0 > 0.0f;
    float _S395 = _slang_select(_S394, 1.0f,_S393);
    return _S395;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S396;
    (&_S396)->tangent = tangent_0;
    (&_S396)->alphas = alphas_0;
    return _S396;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_3, float3  n_i_0)
{
    float3  _S397;
    float _S398 = material_3.roughness;
    float _S399 = _S398 * _S398;
    bool _S400 = (material_3.anisotropy) == 0.0f;
    bool _S401;
    if(_S400)
    {
        _S401 = true;
    }
    else
    {
        _S401 = !(_S399 > 0.0f);
    }
    if(_S401)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    for(;;)
    {
        float3  _S402 = material_3.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_3.tangent));
        bool _S403 = (dot_0(_S402, _S402)) > 0.0f;
        if(_S403)
        {
            float3  _S404 = ((((_S402)) * make_float3(rnorm3df(((_S402)).x, ((_S402)).y, ((_S402)).z))));
            _S397 = _S404;
            break;
        }
        float3  _S405 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
        float3  _S406 = ((((_S405)) * make_float3(rnorm3df(((_S405)).x, ((_S405)).y, ((_S405)).z))));
        _S397 = _S406;
        break;
    }
    float _S407 = 6.28318548202514648f * material_3.anisotropic_rotation;
    float _S408 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_3.anisotropy))))));
    float _S409 = 1.0f / _S408;
    bool _S410 = (material_3.anisotropy) < 0.0f;
    float _S411 = _slang_select(_S410, _S409,_S408);
    return AnisotropicFrame_x24init_0(_S397 * make_float3 ((F32_cos((_S407)))) + cross_0(n_i_0, _S397) * make_float3 ((F32_sin((_S407)))), make_float2 (_S399 / _S411, _S399 * _S411));
}

__device__ float3  anisotropicLocal(float3  w_0, float3  t_4, float3  n_2)
{
    return make_float3 (dot_0(w_0, t_4), dot_0(w_0, cross_0(n_2, t_4)), dot_0(w_0, n_2));
}

static __device__ float unshared_0(float x_15)
{
    return x_15;
}

__device__ float3  sampleGGXVNDF(float3  Ve_0, float alpha_0, float U1_0, float U2_0)
{
    float3  _S412 = make_float3 (alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z);
    float3  _S413 = ((((_S412)) * make_float3(rnorm3df(((_S412)).x, ((_S412)).y, ((_S412)).z))));
    float _S414 = _S413.x;
    float _S415 = _S413.y;
    float _S416 = _S414 * _S414 + _S415 * _S415;
    float3  _S417 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S418 = make_float3 (- _S415, _S414, 0.0f);
    float _S419 = (rsqrtf((_S416)));
    float3  _S420 = _S418 * make_float3 (_S419);
    bool _S421 = _S416 > 0.0f;
    float3  _S422 = _slang_select(_S421, _S420,_S417);
    float3  _S423 = cross_0(_S413, _S422);
    float _S424 = (F32_sqrt((U1_0)));
    float _S425 = 6.28318548202514648f * U2_0;
    float _S426 = _S424 * (F32_cos((_S425)));
    float t2_0 = _S424 * (F32_sin((_S425)));
    float _S427 = 0.5f * (1.0f + _S413.z);
    float t2_1 = (1.0f - _S427) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S426 * _S426)))))) + _S427 * t2_0;
    float3  _S428 = make_float3 (_S426) * _S422 + make_float3 (t2_1) * _S423;
    float _S429 = unshared_0(_S426);
    float _S430 = unshared_0(_S426);
    float3  _S431 = _S428 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S429 * _S430 - t2_1 * t2_1))))))) * _S413;
    float3  _S432 = make_float3 (alpha_0 * _S431.x, alpha_0 * _S431.y, (F32_max((0.0f), (_S431.z))));
    float3  _S433 = ((((_S432)) * make_float3(rnorm3df(((_S432)).x, ((_S432)).y, ((_S432)).z))));
    return _S433;
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_6, float3  n_i_1, float alpha_1, AnisotropicFrame frame_0, uint * random_state_3, uint first_1)
{
    float2  _S434 = drawPair(*random_state_3, first_1);
    bool _S435 = !((frame_0.alphas.x) > 0.0f);
    float3  tangent_1;
    float2  alphas_1;
    if(_S435)
    {
        float3  a_3 = make_float3 (0.0f, 1.0f, 0.0f);
        bool _S436 = (F32_abs((dot_0(n_i_1, a_3)))) > 0.9999847412109375f;
        if(_S436)
        {
            float3  _S437 = make_float3 (1.0f, 0.0f, 0.0f);
            tangent_1 = _S437;
        }
        else
        {
            tangent_1 = a_3;
        }
        float3  _S438 = cross_0(n_i_1, tangent_1);
        float3  _S439 = ((((_S438)) * make_float3(rnorm3df(((_S438)).x, ((_S438)).y, ((_S438)).z))));
        float2  _S440 = make_float2 (alpha_1);
        tangent_1 = _S439;
        alphas_1 = _S440;
    }
    else
    {
        tangent_1 = frame_0.tangent;
        alphas_1 = frame_0.alphas;
    }
    float3  _S441 = anisotropicLocal(v_6, tangent_1, n_i_1);
    float _S442 = alphas_1.x;
    float _S443 = alphas_1.y;
    float3  _S444 = sampleGGXVNDF(make_float3 (_S442 * _S441.x, _S443 * _S441.y, _S441.z), 1.0f, _S434.x, _S434.y);
    float3  _S445 = make_float3 (_S442 * _S444.x, _S443 * _S444.y, _S444.z);
    float3  _S446 = ((((_S445)) * make_float3(rnorm3df(((_S445)).x, ((_S445)).y, ((_S445)).z))));
    return make_float3 (_S446.x) * tangent_1 + make_float3 (_S446.y) * cross_0(n_i_1, tangent_1) + make_float3 (_S446.z) * n_i_1;
}

struct CoatFrame
{
    float3  normal;
    float alpha;
    float ior;
};

static __device__ CoatFrame CoatFrame_x24init_0(float3  normal_3, float alpha_2, float ior_0)
{
    CoatFrame _S447;
    (&_S447)->normal = normal_3;
    (&_S447)->alpha = alpha_2;
    (&_S447)->ior = ior_0;
    return _S447;
}

__device__ __forceinline__ CoatFrame coatFrame(BSDFMaterial material_4, float3  n_3)
{
    CoatFrame _S448 = CoatFrame_x24init_0(make_float3 (0.0f), 0.0f, 0.0f);
    bool _S449 = (material_4.coat) > 0.0f;
    CoatFrame frame_1;
    if(_S449)
    {
        float3  _S450 = material_4.coat_normal;
        bool _S451 = (dot_0(_S450, _S450)) > 0.0f;
        float3  n_c_0;
        if(_S451)
        {
            float3  _S452 = material_4.coat_normal;
            float3  _S453 = ((((_S452)) * make_float3(rnorm3df(((_S452)).x, ((_S452)).y, ((_S452)).z))));
            n_c_0 = _S453;
        }
        else
        {
            n_c_0 = n_3;
        }
        float _S454 = sign_0(dot_0(n_c_0, n_3));
        float _S455 = material_4.coat_roughness;
        CoatFrame _S456 = CoatFrame_x24init_0(n_c_0 * make_float3 (_S454), _S455 * _S455, (F32_max((material_4.coat_ior), (1.00999999046325684f))));
        frame_1 = _S456;
    }
    else
    {
        frame_1 = _S448;
    }
    return frame_1;
}

__device__ __forceinline__ float3  coatHalf(float3  v_7, CoatFrame coat_frame_0, uint random_state_4)
{
    bool _S457 = !((dot_0(coat_frame_0.normal, v_7)) > 0.0f);
    if(_S457)
    {
        return make_float3 (0.0f);
    }
    uint state_2 = random_state_4;
    float3  _S458 = sampleHalfVector(v_7, coat_frame_0.normal, coat_frame_0.alpha, AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f)), &state_2, 1U);
    return _S458;
}

static __device__ Facets Facets_x24init_0(float3  h_0, float3  coat_h_0)
{
    Facets _S459;
    (&_S459)->h = h_0;
    (&_S459)->coat_h = coat_h_0;
    return _S459;
}

__device__ __forceinline__ Facets drawFacets(float3  in_dir_0, float3  n_4, BSDFMaterial material_5, uint random_state_5)
{
    float3  _S460 = negate_0(in_dir_0);
    float _S461 = sign_0(dot_0(n_4, _S460));
    float3  _S462 = n_4 * make_float3 (_S461);
    uint state_3 = random_state_5;
    float _S463 = material_5.roughness;
    float _S464 = _S463 * _S463;
    AnisotropicFrame _S465 = anisotropicFrame(material_5, _S462);
    float3  _S466 = sampleHalfVector(_S460, _S462, _S464, _S465, &state_3, 0U);
    CoatFrame _S467 = coatFrame(material_5, _S462);
    float3  _S468 = coatHalf(_S460, _S467, random_state_5);
    return Facets_x24init_0(_S466, _S468);
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S469;
    (&_S469)->on = on_0;
    (&_S469)->albedo = albedo_0;
    return _S469;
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
__device__ __forceinline__ SheenProfile sheenProfile(float3  v_8, float3  n_i_2, BSDFMaterial material_6)
{
    SheenProfile _S470 = SheenProfile_x24init_0(false, 0.0f);
    float _S471 = rgb_to_greyscale(material_6.sheen);
    bool _S472 = _S471 > 0.0f;
    SheenProfile profile_0;
    if(_S472)
    {
        float _S473 = clamp_0((F32_sqrt(((F32_max((dot_0(n_i_2, v_8)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S474 = (U32_min((uint(_S473)), (22U)));
        float _S475 = (F32_sqrt((0.05000000074505806f)));
        float _S476 = (F32_sqrt((0.00999999977648258f)));
        bool _S477 = (material_6.velvet) > 0.0f;
        float _S478 = _slang_select(_S477, _S476,_S475);
        float _S479 = (clamp_0((F32_sqrt(((F32_max((material_6.sheen_roughness), (0.0f)))))), _S478, 1.0f) - _S478) / (1.0f - _S478) * 23.0f;
        uint _S480 = (U32_min((uint(_S479)), (22U)));
        uint _S481 = _S474 * 24U + _S480;
        float _S482 = _S473 - float(_S474);
        float _S483 = _S479 - float(_S480);
        if(_S477)
        {
            uint _S484 = _S481 + 24U;
            float _S485 = VELVET_ALBEDO_0[_S481] + (VELVET_ALBEDO_0[_S484] - VELVET_ALBEDO_0[_S481]) * _S482;
            uint _S486 = _S481 + 1U;
            float _S487 = VELVET_ALBEDO_0[_S486] + (VELVET_ALBEDO_0[_S484 + 1U] - VELVET_ALBEDO_0[_S486]) * _S482;
            SheenProfile _S488 = SheenProfile_x24init_0(true, _S485 + (_S487 - _S485) * _S483);
            profile_0 = _S488;
        }
        else
        {
            uint _S489 = _S481 + 24U;
            float _S490 = SHEEN_ALBEDO_0[_S481] + (SHEEN_ALBEDO_0[_S489] - SHEEN_ALBEDO_0[_S481]) * _S482;
            uint _S491 = _S481 + 1U;
            float _S492 = SHEEN_ALBEDO_0[_S491] + (SHEEN_ALBEDO_0[_S489 + 1U] - SHEEN_ALBEDO_0[_S491]) * _S482;
            SheenProfile _S493 = SheenProfile_x24init_0(true, (F32_exp((_S490 + (_S492 - _S490) * _S483))));
            profile_0 = _S493;
        }
    }
    else
    {
        profile_0 = _S470;
    }
    return profile_0;
}

static __device__ float3  max_0(float3  x_16, float3  y_4)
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
        *_slang_vector_get_element_ptr(&result_5, i_7) = (F32_max((_slang_vector_get_element(x_16, i_7)), (_slang_vector_get_element(y_4, i_7))));
        i_7 = i_7 + int(1);
    }
    return result_5;
}

static __device__ float3  min_1(float3  x_17, float3  y_5)
{
    float3  result_6;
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
        *_slang_vector_get_element_ptr(&result_6, i_8) = (F32_min((_slang_vector_get_element(x_17, i_8)), (_slang_vector_get_element(y_5, i_8))));
        i_8 = i_8 + int(1);
    }
    return result_6;
}

static __device__ float3  clamp_1(float3  x_18, float3  minBound_1, float3  maxBound_1)
{
    return min_1(max_0(x_18, minBound_1), maxBound_1);
}

static __device__ float3  mix_0(float3  e1_0, float3  e2_0, float e3_0)
{
    return e1_0 * make_float3 (1.0f - e3_0) + e2_0 * make_float3 (e3_0);
}

__device__ __forceinline__ float3  coatSeries(CoatFrame coat_frame_1, BSDFMaterial material_7)
{
    float3  _S494 = make_float3 (0.0f);
    bool _S495 = (coat_frame_1.ior) > 0.0f;
    float3  series_0;
    if(_S495)
    {
        float _S496 = coat_frame_1.ior * coat_frame_1.ior;
        float _S497 = _S496 * _S496;
        float _S498 = coat_frame_1.ior - 1.0f;
        float _S499 = coat_frame_1.ior + 1.0f;
        float _S500 = _S496 - 1.0f;
        float _S501 = _S496 + 1.0f;
        float _S502 = _S497 - 1.0f;
        float _S503 = _S501 * _S502;
        float _S504 = 0.5f + _S498 * (3.0f * coat_frame_1.ior + 1.0f) / (6.0f * _S499 * _S499) + _S496 * _S500 * _S500 / (_S501 * _S501 * _S501) * (F32_log((_S498 / _S499))) - 2.0f * _S496 * coat_frame_1.ior * (_S496 + 2.0f * coat_frame_1.ior - 1.0f) / _S503 + 8.0f * _S497 * (_S497 + 1.0f) / (_S503 * _S502) * (F32_log((coat_frame_1.ior)));
        float _S505 = 1.0f - (1.0f - _S504) / _S496;
        float3  _S506 = make_float3 (1.0f) - material_7.albedo;
        float3  _S507 = clamp_1(material_7.albedo + _S506 / make_float3 (21.0f) - (make_float3 (1.0f) - material_7.specular_tint) * (material_7.albedo + _S506 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S494, make_float3 (1.0f));
        float3  _S508 = mix_0(material_7.albedo, _S507, material_7.metallic);
        float3  _S509 = material_7.coat_tint;
        float3  _S510 = _S509 * _S509 * make_float3 (1.0f - _S505) / (make_float3 (1.0f) - _S508 * make_float3 (_S505));
        series_0 = _S510;
    }
    else
    {
        series_0 = _S494;
    }
    return series_0;
}

__device__ __forceinline__ float3  reflectedHalf(float3  in_dir_1, float3  out_dir_0)
{
    float3  _S511 = negate_0(in_dir_1);
    float3  _S512 = _S511 + out_dir_0;
    float3  _S513 = ((((_S512)) * make_float3(rnorm3df(((_S512)).x, ((_S512)).y, ((_S512)).z))));
    return _S513;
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
    float _S514 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S515 = eta_i_0 / eta_o_0 * _S514;
    bool _S516 = _S515 < 1.0f;
    float kr_0;
    if(_S516)
    {
        float _S517 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S515 * _S515))))));
        bool _S518 = eta_i_0 == eta_o_0;
        float _S519 = _slang_select(_S518, cos_theta_0,_S517);
        float _S520 = eta_o_0 * cos_theta_0;
        float _S521 = eta_i_0 * _S519;
        float _S522 = (_S520 - _S521) / (_S520 + _S521);
        float _S523 = eta_i_0 * cos_theta_0;
        float _S524 = eta_o_0 * _S519;
        float _S525 = (_S523 - _S524) / (_S523 + _S524);
        float _S526 = (_S522 * _S522 + _S525 * _S525) / 2.0f;
        kr_0 = _S526;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

static __device__ float3  refract_0(float3  i_9, float3  n_5, float eta_0)
{
    float _S527 = dot_0(n_5, i_9);
    float _S528 = 1.0f - eta_0 * eta_0 * (1.0f - _S527 * _S527);
    if(_S528 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_9 - make_float3 (eta_0 * _S527 + (F32_sqrt((_S528)))) * n_5;
}

static __device__ float3  reflect_0(float3  i_10, float3  n_6)
{
    return i_10 - make_float3 (2.0f * dot_0(n_6, i_10)) * n_6;
}

__device__ float anisotropicG1(float3  w_1, float2  alphas_2)
{
    float _S529 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S529 / (_S529 + length_0(make_float3 (alphas_2.x * w_1.x, alphas_2.y * w_1.y, _S529)));
}

__device__ float smithG1(float alpha_3, float n_dot_x_0)
{
    bool _S530 = !(alpha_3 > 0.0f);
    if(_S530)
    {
        return 1.0f;
    }
    float _S531 = alpha_3 * alpha_3;
    return 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S531 + (1.0f - _S531) * n_dot_x_0 * n_dot_x_0))));
}

__device__ float maskingG1(float3  l_0, float3  n_i_3, float side_0, float alpha_4, AnisotropicFrame frame_2)
{
    bool _S532 = (frame_2.alphas.x) > 0.0f;
    if(_S532)
    {
        float3  _S533 = anisotropicLocal(l_0, frame_2.tangent, n_i_3 * make_float3 (side_0));
        float _S534 = anisotropicG1(_S533, frame_2.alphas);
        return _S534;
    }
    float _S535 = smithG1(alpha_4, (F32_max((side_0 * dot_0(n_i_3, l_0)), (0.0f))));
    return _S535;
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
    HalfTerms_0 _S536;
    (&_S536)->v_dot_h_0 = v_dot_h_1;
    (&_S536)->refracted_1 = refracted_2;
    (&_S536)->F_dielectric_0 = F_dielectric_1;
    (&_S536)->G1_l_0 = G1_l_1;
    return _S536;
}

struct CoatLayer_0
{
    float3  coat_0;
    float3  up_0;
    float3  through_0;
};

static __device__ CoatLayer_0 CoatLayer_x24init_0(float3  coat_1, float3  up_1, float3  through_1)
{
    CoatLayer_0 _S537;
    (&_S537)->coat_0 = coat_1;
    (&_S537)->up_0 = up_1;
    (&_S537)->through_0 = through_1;
    return _S537;
}

__device__ __forceinline__ float coatFresnel(float3  in_dir_2, float3  v_9, float3  coat_h_1, CoatFrame coat_frame_2, float eta_i_1, bool behind_0)
{
    float _S538 = dot_0(coat_frame_2.normal, reflect_0(in_dir_2, coat_h_1));
    float _S539 = (F32_abs((dot_0(v_9, coat_h_1))));
    float _S540 = eta_i_1 / coat_frame_2.ior * (F32_sqrt(((F32_max((1.0f - _S539 * _S539), (0.0f))))));
    float _S541 = (F32_sqrt(((F32_max((1.0f - _S540 * _S540), (0.0f))))));
    float _S542 = _slang_select(behind_0, _S541,_S539);
    float _S543 = _slang_select(behind_0, coat_frame_2.ior,1.0f);
    float _S544 = _slang_select(behind_0, 1.0f,coat_frame_2.ior);
    float _S545 = fresnel(_S542, _S543, _S544);
    float _S546 = smithG1(coat_frame_2.alpha, _S538);
    float _S547 = _S545 * _S546;
    bool _S548 = _S538 > 0.0f;
    float _S549 = _slang_select(_S548, _S547,0.0f);
    return _S549;
}

static __device__ Weights Weights_x24init_0(float v_dot_h_2, float3  refracted_3, float3  F_0, float reflect_weight_0, float3  diffuse_weight_0, float3  refract_weight_0, float p_diffuse_0, float p_reflect_0, float p_refract_0, float p_sheen_velvet_0, float p_toon_0, float3  sheen_0, float3  toon_0, float3  coat_2, float p_coat_0, float translucent_share_0)
{
    Weights _S550;
    (&_S550)->v_dot_h = v_dot_h_2;
    (&_S550)->refracted = refracted_3;
    (&_S550)->F = F_0;
    (&_S550)->reflect_weight = reflect_weight_0;
    (&_S550)->diffuse_weight = diffuse_weight_0;
    (&_S550)->refract_weight = refract_weight_0;
    (&_S550)->p_diffuse = p_diffuse_0;
    (&_S550)->p_reflect = p_reflect_0;
    (&_S550)->p_refract = p_refract_0;
    (&_S550)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S550)->p_toon = p_toon_0;
    (&_S550)->sheen = sheen_0;
    (&_S550)->toon = toon_0;
    (&_S550)->coat = coat_2;
    (&_S550)->p_coat = p_coat_0;
    (&_S550)->translucent_share = translucent_share_0;
    return _S550;
}

static __device__ bool any_1(bool3  x_19)
{
    bool result_7 = false;
    int i_11 = int(0);
    for(;;)
    {
        if(i_11 < int(3))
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
            result_7 = (bool((_slang_vector_get_element(x_19, i_11))));
        }
        i_11 = i_11 + int(1);
    }
    return result_7;
}

__device__ float translucentShare(BSDFMaterial material_8)
{
    float _S551 = rgb_to_greyscale(material_8.translucent);
    float _S552 = rgb_to_greyscale(material_8.albedo);
    float _S553 = _S551 / (_S552 + _S551);
    bool _S554 = _S551 > 0.0f;
    float _S555 = _slang_select(_S554, _S553,0.0f);
    return _S555;
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_3, float3  v_10, float3  n_i_4, float3  h_1, float3  coat_h_2, float3  ggx_n_0, float3  coat_n_0, AnisotropicFrame frame_3, SheenProfile sheen_profile_0, CoatFrame coat_frame_3, float3  coat_series_0, BSDFMaterial material_9, float eta_i_2, float eta_o_1)
{
    float _S556 = (F32_min(((F32_sqrt((material_9.specular_level))) * (F32_abs((eta_i_2 - eta_o_1))) / (eta_i_2 + eta_o_1)), (0.9999847412109375f)));
    float _S557 = _S556 * _S556;
    float _S558 = (1.0f + _S556) / (1.0f - _S556);
    float3  _S559 = make_float3 (1.0f);
    float3  _S560 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  scale_1;
    if(sheen_profile_0.on)
    {
        float _S561 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S562 = make_float3 (1.0f) - material_9.sheen * make_float3 (_S561);
        float _S563 = rgb_to_greyscale(material_9.sheen);
        float _S564 = _S563 * _S561;
        float3  _S565 = material_9.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S564;
        sheen_1 = _S565;
        scale_1 = _S562;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S560;
        scale_1 = _S559;
    }
    float _S566 = (F32_abs((material_9.toon.x)));
    bool _S567 = _S566 > 0.0f;
    float toon_component_0;
    float3  toon_1;
    if(_S567)
    {
        float _S568 = (F32_min((_S566), (1.0f)));
        float3  scale_2 = scale_1 * make_float3 (1.0f - _S568);
        float _S569 = rgb_to_greyscale(material_9.albedo);
        float _S570 = _S568 * _S569;
        float3  _S571 = make_float3 (_S568) * material_9.albedo;
        toon_component_0 = _S570;
        toon_1 = _S571;
        scale_1 = scale_2;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S560;
    }
    bool _S572 = (material_9.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S572)
    {
        float _S573 = frame_3.alphas.x;
        float _S574 = (F32_sqrt(((F32_min((_S573), (frame_3.alphas.y))))));
        bool _S575 = _S573 > 0.0f;
        float _S576 = _slang_select(_S575, _S574,material_9.roughness);
        float _S577 = _S576 * _S576;
        float _S578 = (F32_pow((_S577), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S577) / (1.0f + 1.28094995021820068f * _S577);
        bool _S579 = _S577 > 0.0f;
        float _S580 = _slang_select(_S579, _S578,0.0f);
        float _S581 = clamp_0(dot_0(n_i_4, v_10), 0.0f, 1.0f);
        float _S582 = _S577 * _S576;
        float _S583 = (F32_min((1.00064504146575928f - _S576 * (0.00375499995425344f + _S581 * (-0.04133399948477745f + _S581 * (-0.90938502550125122f + _S581 * 0.35275399684906006f))) - _S577 * (0.27602800726890564f + _S581 * (1.27023398876190186f + _S581 * 0.04740000143647194f)) - _S582 * (0.31452900171279907f - _S581 * 0.34830701351165771f) + _S582 * _S576 * 0.27229699492454529f), (1.0f)));
        float3  _S584 = make_float3 (1.0f) - material_9.albedo;
        float3  _S585 = clamp_1(material_9.albedo + _S584 / make_float3 (21.0f) - (make_float3 (1.0f) - material_9.specular_tint) * (material_9.albedo + _S584 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S560, _S559);
        float3  _S586 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - _S585 * make_float3 (_S580)), make_float3 (1.0f / (F32_max((_S583), (0.0000152587890625f)))));
        rebounce_0 = _S586;
    }
    else
    {
        rebounce_0 = _S559;
    }
    float _S587 = dot_0(h_1, v_10);
    float _S588 = (F32_abs((_S587)));
    bool _S589 = eta_i_2 > eta_o_1;
    float _S590 = _slang_select(_S589, _S558,1.0f);
    float _S591 = _slang_select(_S589, 1.0f,_S558);
    float _S592 = fresnel(_S588, _S590, _S591);
    float _S593 = eta_i_2 * eta_i_2;
    float _S594 = eta_o_1 * eta_o_1;
    bool _S595 = (_S593 * (1.0f - _S587 * _S587)) >= _S594;
    float3  _S596 = material_9.specular_tint * make_float3 (_S557);
    float3  _S597 = make_float3 (1.0f) - _S596;
    float _S598 = 1.0f - _S557;
    float3  _S599 = _S596 + _S597 * make_float3 (_S592 - _S557) / make_float3 (_S598);
    float3  _S600 = _slang_select(_S595, _S559,_S599);
    bool _S601 = (material_9.transmission) > 0.0f;
    bool _S602;
    if(_S601)
    {
        _S602 = !_S595;
    }
    else
    {
        _S602 = false;
    }
    float3  refracted_4;
    if(_S602)
    {
        float _S603 = eta_i_2 / eta_o_1;
        float3  _S604 = refract_0(in_dir_3, h_1, _S603);
        float3  _S605 = ((((_S604)) * make_float3(rnorm3df(((_S604)).x, ((_S604)).y, ((_S604)).z))));
        refracted_4 = _S605;
    }
    else
    {
        refracted_4 = _S560;
    }
    float _S606 = 1.0f - material_9.metallic;
    float _S607 = (1.0f - material_9.transmission) * _S606;
    bool _S608 = _S607 > 0.0f;
    float G1_l_2;
    if(_S608)
    {
        float _S609 = material_9.roughness;
        float _S610 = maskingG1(reflect_0(in_dir_3, h_1), n_i_4, 1.0f, _S609 * _S609, frame_3);
        G1_l_2 = _S610;
    }
    else
    {
        G1_l_2 = 0.0f;
    }
    HalfTerms_0 _S611 = HalfTerms_x24init_0(_S587, refracted_4, _S600, G1_l_2);
    CoatLayer_0 _S612 = CoatLayer_x24init_0(_S560, _S559, _S559);
    bool _S613 = (dot_0(coat_h_2, coat_h_2)) > 0.0f;
    CoatLayer_0 layer_0;
    if(_S613)
    {
        float _S614 = coatFresnel(in_dir_3, v_10, coat_h_2, coat_frame_3, eta_i_2, _S589);
        float _S615 = material_9.coat * _S614;
        float3  _S616 = material_9.coat_tint;
        float3  _S617 = _S616 * _S616;
        float3  _S618 = _slang_select(_S589, _S617,_S559);
        float3  _S619 = make_float3 (_S615) * _S618;
        float _S620 = 1.0f - _S614;
        bool _S621 = !_S589;
        float3  _S622 = _slang_select(_S621, coat_series_0,_S559);
        float3  _S623 = mix_0(_S559, make_float3 (_S620) * _S622, material_9.coat);
        float3  _S624 = mix_0(_S559, make_float3 (_S620) * material_9.coat_tint, material_9.coat);
        CoatLayer_0 _S625 = CoatLayer_x24init_0(_S619, _S623, _S624);
        layer_0 = _S625;
    }
    else
    {
        layer_0 = _S612;
    }
    float3  _S626 = scale_1 * layer_0.coat_0;
    float _S627 = rgb_to_greyscale(_S626);
    float3  F_metal_0;
    if(_S572)
    {
        float _S628 = (F32_min(((F32_abs((_S611.v_dot_h_0)))), (1.0f)));
        float _S629 = 1.0f - _S628;
        float _S630 = _S629 * _S629;
        float3  _S631 = make_float3 (1.0f) - material_9.albedo;
        float3  _S632 = material_9.albedo + _S631 * make_float3 (0.46266436576843262f);
        float3  _S633 = clamp_1(material_9.albedo + _S631 * make_float3 (_S630) * make_float3 (_S630) * make_float3 (_S629) - (make_float3 (1.0f) - material_9.specular_tint) * _S632 * make_float3 (_S628) * make_float3 (_S630) * make_float3 (_S630) * make_float3 (_S630) * make_float3 (17.65138435363769531f), _S560, _S559);
        F_metal_0 = _S633;
    }
    else
    {
        F_metal_0 = _S560;
    }
    float3  _S634 = mix_0(_S611.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
    CoatLayer_0 _S635 = layer_0;
    float3  F_1 = _S634 * scale_1 * layer_0.up_0;
    float _S636 = rgb_to_greyscale(F_1);
    float3  _S637 = make_float3 (_S607) * (make_float3 (1.0f) - _S611.F_dielectric_0 * make_float3 (_S611.G1_l_0)) * scale_1;
    float3  _S638 = _S637 * _S635.up_0;
    float _S639 = material_9.transmission * _S606;
    float3  _S640 = make_float3 (_S639) * (make_float3 (1.0f) - _S611.F_dielectric_0) * scale_1;
    CoatLayer_0 _S641 = layer_0;
    float3  _S642 = _S640 * layer_0.through_0;
    float _S643 = (F32_max((_S636), (0.0f)));
    float _S644 = rgb_to_greyscale(_S638);
    float _S645 = (F32_max((_S644), (0.0f)));
    float _S646 = rgb_to_greyscale(_S642);
    float _S647 = length_0(_S611.refracted_1);
    float _S648 = sign_0(_S647);
    float _S649 = (F32_max((_S646 * _S648), (0.0f)));
    float _S650 = _S643 + _S645 + _S649 + toon_component_0 + _S627;
    float _S651 = (F32_min((sheen_component_0), (1.0f)));
    bool _S652 = sheen_component_0 > 0.0f;
    if(_S652)
    {
        _S602 = !(_S650 > 0.0f);
    }
    else
    {
        _S602 = false;
    }
    float _S653 = _slang_select(_S602, 1.0f,_S651);
    float _S654 = (1.0f - _S653) / (F32_max((_S650), (0.0000152587890625f)));
    float _S655 = _S645 * _S654;
    float _S656 = _S643 * _S654;
    float _S657 = _S649 * _S654;
    Weights _S658 = Weights_x24init_0(_S611.v_dot_h_0, _S611.refracted_1, F_1, 1.0f, _S638, _S642, _S655, _S656, _S657, _S653, toon_component_0 * _S654, sheen_1, toon_1, _S626, _S627 * _S654, 0.0f);
    bool _S659 = any_1(ggx_n_0 != h_1);
    Weights leaving_0;
    if(_S659)
    {
        float _S660 = dot_0(ggx_n_0, v_10);
        float _S661 = (F32_abs((_S660)));
        float _S662 = _slang_select(_S589, _S558,1.0f);
        float _S663 = _slang_select(_S589, 1.0f,_S558);
        float _S664 = fresnel(_S661, _S662, _S663);
        bool _S665 = (_S593 * (1.0f - _S660 * _S660)) >= _S594;
        float3  _S666 = _S596 + _S597 * make_float3 (_S664 - _S557) / make_float3 (_S598);
        float3  _S667 = _slang_select(_S665, _S559,_S666);
        if(_S601)
        {
            _S602 = !_S665;
        }
        else
        {
            _S602 = false;
        }
        if(_S602)
        {
            float _S668 = eta_i_2 / eta_o_1;
            float3  _S669 = refract_0(in_dir_3, ggx_n_0, _S668);
            float3  _S670 = ((((_S669)) * make_float3(rnorm3df(((_S669)).x, ((_S669)).y, ((_S669)).z))));
            refracted_4 = _S670;
        }
        else
        {
            refracted_4 = _S560;
        }
        if(_S608)
        {
            float _S671 = material_9.roughness;
            float _S672 = maskingG1(reflect_0(in_dir_3, ggx_n_0), n_i_4, 1.0f, _S671 * _S671, frame_3);
            G1_l_2 = _S672;
        }
        else
        {
            G1_l_2 = 0.0f;
        }
        HalfTerms_0 _S673 = HalfTerms_x24init_0(_S660, refracted_4, _S667, G1_l_2);
        float _S674 = rgb_to_greyscale(_S626);
        if(_S572)
        {
            float _S675 = (F32_min(((F32_abs((_S673.v_dot_h_0)))), (1.0f)));
            float _S676 = 1.0f - _S675;
            float _S677 = _S676 * _S676;
            float3  _S678 = make_float3 (1.0f) - material_9.albedo;
            float3  _S679 = material_9.albedo + _S678 * make_float3 (0.46266436576843262f);
            float3  _S680 = clamp_1(material_9.albedo + _S678 * make_float3 (_S677) * make_float3 (_S677) * make_float3 (_S676) - (make_float3 (1.0f) - material_9.specular_tint) * _S679 * make_float3 (_S675) * make_float3 (_S677) * make_float3 (_S677) * make_float3 (_S677) * make_float3 (17.65138435363769531f), _S560, _S559);
            F_metal_0 = _S680;
        }
        else
        {
            F_metal_0 = _S560;
        }
        float3  _S681 = mix_0(_S673.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
        float3  F_2 = _S681 * scale_1 * _S635.up_0;
        float _S682 = rgb_to_greyscale(F_2);
        float3  _S683 = make_float3 (_S607) * (make_float3 (1.0f) - _S673.F_dielectric_0 * make_float3 (_S673.G1_l_0)) * scale_1 * _S635.up_0;
        float3  _S684 = make_float3 (_S639) * (make_float3 (1.0f) - _S673.F_dielectric_0) * scale_1 * _S641.through_0;
        float _S685 = (F32_max((_S682), (0.0f)));
        float _S686 = rgb_to_greyscale(_S683);
        float _S687 = (F32_max((_S686), (0.0f)));
        float _S688 = rgb_to_greyscale(_S684);
        float _S689 = sign_0(length_0(_S673.refracted_1));
        float _S690 = (F32_max((_S688 * _S689), (0.0f)));
        float _S691 = _S685 + _S687 + _S690 + toon_component_0 + _S674;
        if(_S652)
        {
            _S602 = !(_S691 > 0.0f);
        }
        else
        {
            _S602 = false;
        }
        float _S692 = _slang_select(_S602, 1.0f,_S651);
        float _S693 = (1.0f - _S692) / (F32_max((_S691), (0.0000152587890625f)));
        float _S694 = _S687 * _S693;
        float _S695 = _S685 * _S693;
        float _S696 = _S690 * _S693;
        Weights _S697 = Weights_x24init_0(_S673.v_dot_h_0, _S673.refracted_1, F_2, 1.0f, _S683, _S684, _S694, _S695, _S696, _S692, toon_component_0 * _S693, sheen_1, toon_1, _S626, _S674 * _S693, 0.0f);
        leaving_0 = _S697;
    }
    else
    {
        leaving_0 = _S658;
    }
    bool _S698 = any_1(coat_n_0 != coat_h_2);
    if(_S698)
    {
        _S602 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
    }
    else
    {
        _S602 = false;
    }
    Weights coated_0;
    if(_S602)
    {
        bool _S699 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
        if(_S699)
        {
            float _S700 = coatFresnel(in_dir_3, v_10, coat_n_0, coat_frame_3, eta_i_2, _S589);
            float _S701 = material_9.coat * _S700;
            float3  _S702 = material_9.coat_tint;
            float3  _S703 = _S702 * _S702;
            float3  _S704 = _slang_select(_S589, _S703,_S559);
            float3  _S705 = make_float3 (_S701) * _S704;
            float _S706 = 1.0f - _S700;
            bool _S707 = !_S589;
            float3  _S708 = _slang_select(_S707, coat_series_0,_S559);
            float3  _S709 = mix_0(_S559, make_float3 (_S706) * _S708, material_9.coat);
            float3  _S710 = mix_0(_S559, make_float3 (_S706) * material_9.coat_tint, material_9.coat);
            CoatLayer_0 _S711 = CoatLayer_x24init_0(_S705, _S709, _S710);
            layer_0 = _S711;
        }
        else
        {
            layer_0 = _S612;
        }
        float3  _S712 = scale_1 * layer_0.coat_0;
        float _S713 = rgb_to_greyscale(_S712);
        if(_S572)
        {
            float _S714 = (F32_min(((F32_abs((_S611.v_dot_h_0)))), (1.0f)));
            float _S715 = 1.0f - _S714;
            float _S716 = _S715 * _S715;
            float3  _S717 = make_float3 (1.0f) - material_9.albedo;
            float3  _S718 = material_9.albedo + _S717 * make_float3 (0.46266436576843262f);
            float3  _S719 = clamp_1(material_9.albedo + _S717 * make_float3 (_S716) * make_float3 (_S716) * make_float3 (_S715) - (make_float3 (1.0f) - material_9.specular_tint) * _S718 * make_float3 (_S714) * make_float3 (_S716) * make_float3 (_S716) * make_float3 (_S716) * make_float3 (17.65138435363769531f), _S560, _S559);
            F_metal_0 = _S719;
        }
        else
        {
            F_metal_0 = _S560;
        }
        float3  _S720 = mix_0(_S611.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
        CoatLayer_0 _S721 = layer_0;
        float3  F_3 = _S720 * scale_1 * layer_0.up_0;
        float _S722 = rgb_to_greyscale(F_3);
        float3  _S723 = _S637 * _S721.up_0;
        float3  _S724 = _S640 * layer_0.through_0;
        float _S725 = (F32_max((_S722), (0.0f)));
        float _S726 = rgb_to_greyscale(_S723);
        float _S727 = (F32_max((_S726), (0.0f)));
        float _S728 = rgb_to_greyscale(_S724);
        float _S729 = sign_0(_S647);
        float _S730 = (F32_max((_S728 * _S729), (0.0f)));
        float _S731 = _S725 + _S727 + _S730 + toon_component_0 + _S713;
        if(_S652)
        {
            _S602 = !(_S731 > 0.0f);
        }
        else
        {
            _S602 = false;
        }
        float _S732 = _slang_select(_S602, 1.0f,_S651);
        float _S733 = (1.0f - _S732) / (F32_max((_S731), (0.0000152587890625f)));
        float _S734 = _S727 * _S733;
        float _S735 = _S725 * _S733;
        float _S736 = _S730 * _S733;
        Weights _S737 = Weights_x24init_0(_S611.v_dot_h_0, _S611.refracted_1, F_3, 1.0f, _S723, _S724, _S734, _S735, _S736, _S732, toon_component_0 * _S733, sheen_1, toon_1, _S712, _S713 * _S733, 0.0f);
        coated_0 = _S737;
    }
    else
    {
        coated_0 = _S658;
    }
    float _S738 = translucentShare(material_9);
    return Weights_x24init_0(leaving_0.v_dot_h, leaving_0.refracted, leaving_0.F, leaving_0.reflect_weight, _S658.diffuse_weight, leaving_0.refract_weight, _S658.p_diffuse, leaving_0.p_reflect, leaving_0.p_refract, _S658.p_sheen_velvet, _S658.p_toon, sheen_1, toon_1, coated_0.coat, coated_0.p_coat, _S738);
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_10, Weights w_2)
{
    float _S739 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S740 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S741 = 1.0f - w_2.translucent_share;
    bool _S742 = n_i_dot_l_0 < 0.0f;
    float _S743 = _slang_select(_S742, w_2.translucent_share,_S741);
    float _S744 = _S740 * _S743;
    bool _S745 = (w_2.translucent_share) > 0.0f;
    float _S746 = _slang_select(_S745, _S744,_S739);
    bool _S747 = n_i_dot_v_0 > 0.0f;
    float _S748 = _slang_select(_S747, _S746,0.0f);
    return _S748;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_1, float3  n_i_5, BSDFMaterial material_11, Weights w_3)
{
    bool _S749 = (dot_0(n_i_5, l_1)) < 0.0f;
    float3  _S750 = _slang_select(_S749, material_11.translucent,material_11.albedo);
    float _S751 = 1.0f - w_3.translucent_share;
    float _S752 = _slang_select(_S749, w_3.translucent_share,_S751);
    float3  _S753 = _S750 / make_float3 (_S752);
    bool _S754 = (w_3.translucent_share) > 0.0f;
    float3  _S755 = _slang_select(_S754, _S753,material_11.albedo);
    return w_3.diffuse_weight * _S755 / make_float3 (w_3.p_diffuse);
}

__device__ float anisotropicD(float3  h_2, float2  alphas_3)
{
    float _S756 = alphas_3.x;
    float _S757 = h_2.x / _S756;
    float _S758 = alphas_3.y;
    float _S759 = h_2.y / _S758;
    float _S760 = h_2.z;
    float _S761 = _S757 * _S757 + _S759 * _S759 + _S760 * _S760;
    return 1.0f / (F32_max((3.14159274101257324f * _S756 * _S758 * _S761 * _S761), (1.17549435082228751e-38f)));
}

__device__ float trowbridgeReitz(float alpha_5, float n_dot_h_0)
{
    float _S762 = alpha_5 * alpha_5;
    float _S763 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S762 * n_dot_h_0 * n_dot_h_0;
    return _S762 / (F32_max((3.14159274101257324f * _S763 * _S763), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_11, float3  h_3, float3  n_i_6, float n_i_dot_v_1, float alpha_6, AnisotropicFrame frame_4, float v_dot_h_3)
{
    float _S764 = dot_0(n_i_6, h_3);
    bool _S765 = (frame_4.alphas.x) > 0.0f;
    bool _S766;
    if(_S765)
    {
        float3  _S767 = anisotropicLocal(v_11, frame_4.tangent, n_i_6);
        float _S768 = anisotropicG1(_S767, frame_4.alphas);
        float3  _S769 = anisotropicLocal(h_3, frame_4.tangent, n_i_6);
        float _S770 = anisotropicD(_S769, frame_4.alphas);
        float _S771 = _S768 * _S770;
        float _S772 = _S771 * v_dot_h_3 / n_i_dot_v_1;
        bool _S773 = v_dot_h_3 > 0.0f;
        if(_S773)
        {
            _S766 = _S764 > 0.0f;
        }
        else
        {
            _S766 = false;
        }
        if(_S766)
        {
            _S766 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S766 = false;
        }
        float _S774 = _slang_select(_S766, _S772,0.0f);
        return _S774;
    }
    float _S775 = smithG1(alpha_6, n_i_dot_v_1);
    float _S776 = _S775 * v_dot_h_3;
    float _S777 = trowbridgeReitz(alpha_6, _S764);
    float _S778 = _S776 * _S777 / n_i_dot_v_1;
    bool _S779 = alpha_6 > 0.0f;
    if(_S779)
    {
        _S766 = v_dot_h_3 > 0.0f;
    }
    else
    {
        _S766 = false;
    }
    if(_S766)
    {
        _S766 = _S764 > 0.0f;
    }
    else
    {
        _S766 = false;
    }
    if(_S766)
    {
        _S766 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S766 = false;
    }
    float _S780 = _slang_select(_S766, _S778,0.0f);
    return _S780;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_0, Weights w_4, float eta_i_3, float eta_o_2)
{
    float _S781 = eta_i_3 * w_4.v_dot_h + eta_o_2 * l_dot_h_0;
    float _S782 = w_4.p_refract * pdf_h_0 * eta_o_2 * eta_o_2 * (F32_abs((l_dot_h_0))) / (_S781 * _S781);
    bool _S783 = eta_i_3 != eta_o_2;
    bool _S784;
    if(_S783)
    {
        _S784 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S784 = false;
    }
    float _S785 = _slang_select(_S784, _S782,0.0f);
    return _S785;
}

static __device__ float3  sqrt_0(float3  x_20)
{
    float3  result_8;
    int i_12 = int(0);
    for(;;)
    {
        if(i_12 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_8, i_12) = (F32_sqrt((_slang_vector_get_element(x_20, i_12))));
        i_12 = i_12 + int(1);
    }
    return result_8;
}

__device__ __forceinline__ float3  refractBSDF(float G1_l_3, BSDFMaterial material_12, Weights w_5)
{
    bool _S786 = (material_12.ior) == 1.0f;
    float _S787 = _slang_select(_S786, 1.0f,G1_l_3);
    return w_5.refract_weight * make_float3 (_S787) * sqrt_0(material_12.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_1, Weights w_6)
{
    float _S788 = w_6.p_reflect * pdf_h_1 / (4.0f * w_6.v_dot_h);
    bool _S789 = pdf_h_1 > 0.0f;
    float _S790 = _slang_select(_S789, _S788,0.0f);
    return _S790;
}

__device__ __forceinline__ float3  reflectBSDF(float G1_l_4, Weights w_7)
{
    float3  _S791 = make_float3 (0.0f);
    float3  _S792 = make_float3 (w_7.reflect_weight * G1_l_4) * w_7.F / make_float3 (w_7.p_reflect);
    bool _S793 = (w_7.p_reflect) > 0.0f;
    float3  _S794 = _slang_select(_S793, _S792,_S791);
    return _S794;
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_8)
{
    float _S795 = w_8.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S796 = n_i_dot_l_1 > 0.0f;
    bool _S797;
    if(_S796)
    {
        _S797 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S797 = false;
    }
    float _S798 = _slang_select(_S797, _S795,0.0f);
    return _S798;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_12, float3  h_4, float3  n_i_7, BSDFMaterial material_13, Weights w_9)
{
    float _S799 = dot_0(n_i_7, h_4);
    float _S800 = (F32_max((dot_0(n_i_7, l_2)), (0.0f)));
    float _S801 = (F32_max((dot_0(n_i_7, v_12)), (0.0f)));
    bool _S802 = (material_13.velvet) > 0.0f;
    float f_1;
    if(_S802)
    {
        float _S803 = (F32_max((material_13.sheen_roughness), (0.00999999977648258f)));
        float _S804 = _S803 * _S803;
        float _S805 = (F32_max((1.0f - _S799 * _S799), (0.0000152587890625f)));
        float _S806 = (F32_exp((- _S799 * _S799 / (_S805 * _S804)))) / (3.14159274101257324f * _S804 * _S805 * _S805) * (F32_min((1.0f), (2.0f * _S799 * (F32_min((_S800), (_S801))) / (F32_max(((F32_abs((dot_0(h_4, v_12))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S800 * _S801), (0.0000152587890625f)));
        f_1 = _S806;
    }
    else
    {
        float _S807 = 1.0f / (F32_max((material_13.sheen_roughness), (0.05000000074505806f)));
        float _S808 = (2.0f + _S807) * (F32_pow(((F32_max((1.0f - _S799 * _S799), (0.0f)))), (0.5f * _S807))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S800 + _S801 - _S800 * _S801)), (0.0000152587890625f)));
        f_1 = _S808;
    }
    return w_9.sheen * make_float3 (f_1 * _S800 * 2.0f * 3.14159274101257324f / w_9.p_sheen_velvet);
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
    float _S809 = (F32_max((1.0f - (t_5 - a_4) / (F32_max((s_0), (0.0000152587890625f)))), (0.0f)));
    bool _S810 = t_5 < a_4;
    float _S811 = _slang_select(_S810, 1.0f,_S809);
    return _S811;
}

__device__ __forceinline__ float toonIntegral(float t_6, float a_5, float s_1, bool glossy_0)
{
    float _S812 = (F32_min((t_6), (a_5)));
    float _S813 = (F32_sin((_S812)));
    float _S814 = _S813 * _S813 / 2.0f;
    float _S815 = 1.0f - (F32_cos((_S812)));
    float _S816 = _slang_select(glossy_0, _S815,_S814);
    bool _S817 = t_6 > a_5;
    bool _S818;
    if(_S817)
    {
        _S818 = s_1 > 0.0f;
    }
    else
    {
        _S818 = false;
    }
    float integral_0;
    if(_S818)
    {
        if(glossy_0)
        {
            float _S819 = (F32_cos((a_5)));
            float _S820 = (F32_cos((t_6)));
            float integral_1 = _S816 + ((1.0f + a_5 / s_1) * (_S819 - _S820) - ((F32_sin((t_6))) - t_6 * _S820 - ((F32_sin((a_5))) - a_5 * _S819)) / s_1);
            integral_0 = integral_1;
        }
        else
        {
            float _S821 = 2.0f * a_5;
            float _S822 = (F32_cos((_S821)));
            float _S823 = 2.0f * t_6;
            float _S824 = (F32_cos((_S823)));
            float integral_2 = _S816 + ((1.0f + a_5 / s_1) * (_S822 - _S824) / 4.0f - ((F32_sin((_S823))) / 8.0f - t_6 * _S824 / 4.0f - ((F32_sin((_S821))) / 8.0f - a_5 * _S822 / 4.0f)) / s_1);
            integral_0 = integral_2;
        }
    }
    else
    {
        integral_0 = _S816;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_6, float s_2, float b_1, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S825;
    (&_S825)->glossy = glossy_1;
    (&_S825)->a = a_6;
    (&_S825)->s = s_2;
    (&_S825)->b = b_1;
    (&_S825)->norm = norm_0;
    (&_S825)->view = view_0;
    (&_S825)->axis = axis_0;
    return _S825;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_13, float3  n_i_8, BSDFMaterial material_14)
{
    float _S826 = material_14.toon.x;
    bool _S827 = _S826 < 0.0f;
    float _S828 = clamp_0(material_14.toon.y / _S826, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S829 = clamp_0(material_14.toon.z / _S826, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S830 = (F32_min((_S828 + _S829), (1.57079637050628662f)));
    float _S831 = dot_0(n_i_8, v_13);
    float _S832 = toonP((F32_acos(((F32_min((_S831), (1.0f)))))), _S828, _S829);
    float3  axis_1;
    if(_S827)
    {
        float3  _S833 = make_float3 (2.0f * _S831) * n_i_8 - v_13;
        float3  _S834 = ((((_S833)) * make_float3(rnorm3df(((_S833)).x, ((_S833)).y, ((_S833)).z))));
        axis_1 = _S834;
    }
    else
    {
        axis_1 = n_i_8;
    }
    float _S835 = toonIntegral(_S830, _S828, _S829, _S827);
    return ToonProfile_x24init_0(_S827, _S828, _S829, _S830, 6.28318548202514648f * _S835, _S832, axis_1);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_9, ToonProfile profile_1, Weights w_10)
{
    float _S836 = dot_0(n_i_9, l_3);
    float _S837 = dot_0(l_3, profile_1.axis);
    float _S838 = _slang_select(profile_1.glossy, _S837,_S836);
    float _S839 = (F32_acos((clamp_0(_S838, -1.0f, 1.0f))));
    float _S840 = toonP(_S839, profile_1.a, profile_1.s);
    float _S841 = w_10.p_toon * _S840;
    float _S842 = _slang_select(profile_1.glossy, 1.0f,_S836);
    float _S843 = _S841 * _S842 / profile_1.norm;
    bool _S844;
    if(profile_1.glossy)
    {
        _S844 = true;
    }
    else
    {
        _S844 = _S836 > 0.0f;
    }
    float _S845 = _slang_select(_S844, _S843,0.0f);
    return _S845;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_10, ToonProfile profile_2, Weights w_11)
{
    float _S846 = (F32_max((dot_0(n_i_10, l_4)), (0.0f)));
    float _S847 = _slang_select(profile_2.glossy, _S846,profile_2.view);
    return w_11.toon * make_float3 (_S847) / make_float3 (w_11.p_toon);
}

__device__ __forceinline__ float coatPDF(float3  v_14, float3  coat_h_3, CoatFrame coat_frame_4, Weights w_12)
{
    bool _S848 = !((coat_frame_4.alpha) > 0.0f);
    if(_S848)
    {
        return 0.0f;
    }
    float _S849 = dot_0(coat_frame_4.normal, v_14);
    float _S850 = smithG1(coat_frame_4.alpha, _S849);
    float _S851 = trowbridgeReitz(coat_frame_4.alpha, dot_0(coat_frame_4.normal, coat_h_3));
    return w_12.p_coat * (_S850 * _S851 / (4.0f * _S849));
}

__device__ __forceinline__ float3  coatBSDF(Weights w_13)
{
    return w_13.coat / make_float3 (w_13.p_coat);
}

__device__ __forceinline__ void BSDF(float3  in_dir_4, float3  out_dir_1, float3  n_7, BSDFMaterial material_15, float eta_i_4, float eta_o_3, bool refracted_5, Facets facets_0, FixedArray<float3 , 6>  * throughputs_0, FixedArray<float, 6>  * pdfs_0)
{
    float3  _S852 = negate_0(in_dir_4);
    float _S853 = dot_0(n_7, _S852);
    float _S854 = sign_0(_S853);
    float3  _S855 = n_7 * make_float3 (_S854);
    float _S856 = dot_0(_S855, out_dir_1);
    float _S857 = material_15.roughness;
    float _S858 = _S857 * _S857;
    AnisotropicFrame _S859 = anisotropicFrame(material_15, _S855);
    SheenProfile _S860 = sheenProfile(_S852, _S855, material_15);
    CoatFrame _S861 = coatFrame(material_15, _S855);
    float3  _S862 = coatSeries(_S861, material_15);
    float _S863 = rgb_to_greyscale(material_15.translucent);
    bool _S864 = _S863 > 0.0f;
    bool _S865 = (dot_0(n_7, out_dir_1) * _S853) < 0.0f;
    bool _S866 = (F32_abs((material_15.toon.x))) > 0.0f;
    float3  _S867 = facets_0.coat_h;
    bool _S868 = (dot_0(_S867, _S867)) > 0.0f;
    bool _S869;
    if(_S864)
    {
        _S869 = _S865;
    }
    else
    {
        _S869 = false;
    }
    bool _S870 = _S869 == refracted_5;
    bool _S871 = !refracted_5;
    if(_S871)
    {
        _S869 = _S866;
    }
    else
    {
        _S869 = false;
    }
    bool _S872;
    if(_S871)
    {
        _S872 = _S868;
    }
    else
    {
        _S872 = false;
    }
    float3  _S873 = make_float3 (0.0f);
    float3  ggx_n_1;
    if(refracted_5)
    {
        float3  _S874 = negate_0(make_float3 (eta_i_4) * _S852 + make_float3 (eta_o_3) * out_dir_1);
        float3  _S875 = ((((_S874)) * make_float3(rnorm3df(((_S874)).x, ((_S874)).y, ((_S874)).z))));
        float _S876 = sign_0(dot_0(_S875, _S855));
        float3  _S877 = _S875 * make_float3 (_S876);
        ggx_n_1 = _S877;
    }
    else
    {
        float3  _S878 = reflectedHalf(in_dir_4, out_dir_1);
        ggx_n_1 = _S878;
    }
    float3  _S879 = _slang_select(_S872, ggx_n_1,_S873);
    Weights _S880 = lobeWeights(in_dir_4, _S852, _S855, facets_0.h, facets_0.coat_h, ggx_n_1, _S879, _S859, _S860, _S861, _S862, material_15, eta_i_4, eta_o_3);
    FixedArray<float3 , 6>  _S881 = { { _S873, _S873, _S873, _S873, _S873, _S873 } };
    (*throughputs_0)[int(0)] = _S873;
    (*throughputs_0)[int(1)] = _S873;
    (*throughputs_0)[int(2)] = _S873;
    (*throughputs_0)[int(3)] = _S873;
    (*throughputs_0)[int(4)] = _S873;
    (*throughputs_0)[int(5)] = _S873;
    FixedArray<float, 6>  _S882 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
    (*pdfs_0)[int(0)] = 0.0f;
    (*pdfs_0)[int(1)] = 0.0f;
    (*pdfs_0)[int(2)] = 0.0f;
    (*pdfs_0)[int(3)] = 0.0f;
    (*pdfs_0)[int(4)] = 0.0f;
    (*pdfs_0)[int(5)] = 0.0f;
    bool _S883;
    if(_S870)
    {
        _S883 = (_S880.p_diffuse) > 0.0f;
    }
    else
    {
        _S883 = false;
    }
    if(_S883)
    {
        float _S884 = diffusePDF(_S856, (F32_abs((_S853))), material_15, _S880);
        (*pdfs_0)[int(0)] = _S884;
        float3  _S885 = diffuseBSDF(out_dir_1, _S855, material_15, _S880);
        (*throughputs_0)[int(0)] = _S885;
    }
    float _S886 = _slang_select(refracted_5, _S880.p_refract,_S880.p_reflect);
    bool _S887 = _S886 > 0.0f;
    if(_S887)
    {
        float _S888 = vndfPDF(_S852, ggx_n_1, _S855, (F32_abs((_S853))), _S858, _S859, _S880.v_dot_h);
        if(refracted_5)
        {
            float _S889 = refractPDF(dot_0(out_dir_1, ggx_n_1), _S888, _S880, eta_i_4, eta_o_3);
            (*pdfs_0)[int(1)] = _S889;
            float _S890 = maskingG1(out_dir_1, _S855, -1.0f, _S858, _S859);
            float3  _S891 = refractBSDF(_S890, material_15, _S880);
            (*throughputs_0)[int(1)] = _S891;
        }
        else
        {
            float _S892 = reflectPDF(_S888, _S880);
            (*pdfs_0)[int(2)] = _S892;
            float _S893 = maskingG1(out_dir_1, _S855, 1.0f, _S858, _S859);
            float3  _S894 = reflectBSDF(_S893, _S880);
            (*throughputs_0)[int(2)] = _S894;
        }
    }
    if(_S871)
    {
        _S883 = (_S880.p_sheen_velvet) > 0.0f;
    }
    else
    {
        _S883 = false;
    }
    if(_S883)
    {
        float _S895 = sheenVelvetPDF(_S856, (F32_abs((_S853))), _S880);
        (*pdfs_0)[int(3)] = _S895;
        float3  _S896 = sheenVelvetBSDF(out_dir_1, _S852, ggx_n_1, _S855, material_15, _S880);
        (*throughputs_0)[int(3)] = _S896;
    }
    if(_S869)
    {
        _S869 = (_S880.p_toon) > 0.0f;
    }
    else
    {
        _S869 = false;
    }
    if(_S869)
    {
        ToonProfile _S897 = toonProfile(_S852, _S855, material_15);
        float _S898 = toonPDF(out_dir_1, _S855, _S897, _S880);
        (*pdfs_0)[int(4)] = _S898;
        float3  _S899 = toonBSDF(out_dir_1, _S855, _S897, _S880);
        (*throughputs_0)[int(4)] = _S899;
    }
    if(_S872)
    {
        _S869 = (_S880.p_coat) > 0.0f;
    }
    else
    {
        _S869 = false;
    }
    if(_S869)
    {
        float _S900 = coatPDF(_S852, _S879, _S861, _S880);
        (*pdfs_0)[int(5)] = _S900;
        float3  _S901 = coatBSDF(_S880);
        (*throughputs_0)[int(5)] = _S901;
    }
    return;
}

__device__ uint droppedLobes(uint mask_0, BSDFMaterial material_16)
{
    uint _S902 = mask_0 & 4294967293U;
    bool _S903 = (material_16.ior) == 1.0f;
    uint _S904 = _slang_select(_S903, _S902,mask_0);
    return _S904;
}

static __device__ __noinline__ float3  skyColor_0(float3  dir_7, FixedArray<float3 , 6>  * terms_0, FixedArray<float, 6>  * pdfs_1, uint depth_1)
{
    float3  _S905 = make_float3 (0.0f);
    bool shaded_0 = false;
    float3  world_1 = _S905;
    uint i_13 = 0U;
    float3  color_1 = _S905;
    for(;;)
    {
        if(i_13 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S906 = ((*pdfs_1)[i_13]) > 0.0f;
        if(_S906)
        {
            bool _S907 = (fcptWorldReadsPath());
            bool _S908;
            if(_S907)
            {
                _S908 = true;
            }
            else
            {
                _S908 = !shaded_0;
            }
            bool shaded_1;
            float3  world_2;
            if(_S908)
            {
                bool _S909 = i_13 == 5U;
                uint _S910 = _slang_select(_S909, 5U,i_13);
                bool _S911 = i_13 == 4U;
                uint _S912 = _slang_select(_S911, 6U,_S910);
                bool _S913 = i_13 == 3U;
                uint _S914 = _slang_select(_S913, 4U,_S912);
                float3  _S915 = (fcptEnvMapSample((dir_7), (depth_1), (_S914)));
                world_2 = _S915;
                shaded_1 = true;
            }
            else
            {
                world_2 = world_1;
                shaded_1 = shaded_0;
            }
            float3  color_2 = color_1 + (*terms_0)[i_13] * world_2;
            shaded_0 = shaded_1;
            world_1 = world_2;
            color_1 = color_2;
        }
        uint i_14 = i_13 + 1U;
        i_13 = i_14;
    }
    return color_1;
}

static __device__ __noinline__ float3  closuresSky_0(float3  in_dir_5, float3  dir_8, float3  smooth_n_2, float3  geometry_n_1, uint offset_0, uint count_1, float wavelength_3, float blur_1, uint mask_1, float eta_i_5, float eta_o_4, bool is_inside_2, uint random_state_6, float pdf_1, bool competing_0, uint depth_2)
{
    float3  _S916;
    uint i_15;
    float density_0;
    FixedArray<float3 , 6>  terms_1;
    FixedArray<float, 6>  pdfs_2;
    bool _S917 = wrongSide_0(is_inside_2, false, dir_8, geometry_n_1);
    for(;;)
    {
        float3  _S918 = make_float3 (0.0f);
        _S916 = _S918;
        FixedArray<float3 , 6>  _S919 = { { _S918, _S918, _S918, _S918, _S918, _S918 } };
        terms_1[int(0)] = _S918;
        terms_1[int(1)] = _S918;
        terms_1[int(2)] = _S918;
        terms_1[int(3)] = _S918;
        terms_1[int(4)] = _S918;
        terms_1[int(5)] = _S918;
        FixedArray<float, 6>  _S920 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S921 = (fkClosureWeight((offset_0), (k_1)));
            float total_1 = total_0 + _S921;
            uint k_2 = k_1 + 1U;
            k_1 = k_2;
            total_0 = total_1;
        }
        bool _S922 = !(total_0 > 0.0f);
        if(_S922)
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
            BSDFMaterial _S923 = (fkClosureMaterial((offset_0), (k_1)));
            BSDFMaterial _S924 = pathMaterial(_S923, wavelength_3);
            BSDFMaterial _S925 = blurred(_S924, blur_1);
            Facets _S926 = drawFacets(in_dir_5, smooth_n_2, _S925, random_state_6);
            FixedArray<float3 , 6>  throughputs_1;
            FixedArray<float, 6>  lp_0;
            BSDF(in_dir_5, dir_8, smooth_n_2, _S925, eta_i_5, eta_o_4, _S917, _S926, &throughputs_1, &lp_0);
            float _S927 = (fkClosureWeight((offset_0), (k_1)));
            uint _S928 = droppedLobes(mask_1, _S925);
            i_15 = 0U;
            density_0 = density_1;
            for(;;)
            {
                if(i_15 < 6U)
                {
                }
                else
                {
                    break;
                }
                bool _S929 = (lp_0[i_15]) > 0.0f;
                if(_S929)
                {
                    float3  _S930 = make_float3 (_S927) * throughputs_1[i_15] * make_float3 (lp_0[i_15]);
                    bool _S931 = ((_S928 >> i_15) & 1U) == 1U;
                    float3  _S932 = _slang_select(_S931, _S918,_S930);
                    float3  _S933 = terms_1[i_15] + _S932;
                    terms_1[i_15] = _S933;
                    float _S934 = _S927 / total_0 * lp_0[i_15];
                    float _S935 = pdfs_2[i_15] + _S934;
                    pdfs_2[i_15] = _S935;
                    float density_2 = density_0 + _S934;
                    density_0 = density_2;
                }
                else
                {
                }
                uint i_16 = i_15 + 1U;
                i_15 = i_16;
            }
            uint k_3 = k_1 + 1U;
            k_1 = k_3;
            density_1 = density_0;
        }
        density_0 = density_1;
        break;
    }
    i_15 = 0U;
    float3  f_2 = _S916;
    for(;;)
    {
        if(i_15 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S936 = (pdfs_2[i_15]) > 0.0f;
        if(_S936)
        {
            float _S937 = _slang_select(competing_0, density_0,0.0f);
            float3  _S938 = terms_1[i_15] / make_float3 (_S937 + pdf_1);
            terms_1[i_15] = _S938;
            float3  f_3 = f_2 + terms_1[i_15];
            f_2 = f_3;
        }
        uint i_17 = i_15 + 1U;
        i_15 = i_17;
    }
    bool _S939 = (fcptWorldReadsPath());
    bool _S940;
    if(_S939)
    {
        _S940 = !all_1(f_2 == _S916);
    }
    else
    {
        _S940 = false;
    }
    if(_S940)
    {
        FixedArray<float3 , 6>  _S941 = terms_1;
        FixedArray<float, 6>  _S942 = pdfs_2;
        float3  _S943 = skyColor_0(dir_8, &_S941, &_S942, depth_2);
        return _S943;
    }
    return f_2;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_6, float3  dir_9, FKSurface * surface_1, BSDFMaterial * material_17, float2  eta_1, bool is_inside_3, Facets * facets_1, float pdf_2, uint mask_2, bool competing_1, FixedArray<float3 , 6>  * terms_2, FixedArray<float, 6>  * pdfs_3)
{
    bool _S944 = wrongSide_0(is_inside_3, false, dir_9, surface_1->geometry_n);
    BSDF(in_dir_6, dir_9, surface_1->smooth_n, *material_17, eta_1.x, eta_1.y, _S944, *facets_1, terms_2, pdfs_3);
    float3  _S945 = make_float3 (0.0f);
    uint _S946 = droppedLobes(mask_2, *material_17);
    uint i_18 = 0U;
    float3  f_4 = _S945;
    for(;;)
    {
        if(i_18 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S947 = ((*pdfs_3)[i_18]) > 0.0f;
        if(_S947)
        {
            float3  _S948 = (*terms_2)[i_18] * make_float3 ((*pdfs_3)[i_18]);
            float _S949 = (*pdfs_3)[i_18];
            float _S950 = _slang_select(competing_1, _S949,0.0f);
            float3  _S951 = _S948 / make_float3 (_S950 + pdf_2);
            bool _S952 = ((_S946 >> i_18) & 1U) == 1U;
            float3  _S953 = _slang_select(_S952, _S945,_S951);
            (*terms_2)[i_18] = _S953;
            float3  f_5 = f_4 + (*terms_2)[i_18];
            f_4 = f_5;
        }
        uint i_19 = i_18 + 1U;
        i_18 = i_19;
    }
    return f_4;
}

static __device__ __forceinline__ SkySample sampleSky_0(FKRay * ray_0, FKSurface * surface_2, float wavelength_4, float blur_2, uint mask_3, float2  eta_2, bool is_inside_4, uint init_random_state_0, Facets * facets_2, bool competing_2, ShadowContext * context_2)
{
    uint2  _S954 = (fcptEnvironmentCdfSize());
    uint2  _S955 = make_uint2 (1U, 0U);
    uint2  _S956 = _S954 - _S955;
    float2  _S957 = drawPair(init_random_state_0, 6U);
    float2  _S958 = drawPair(init_random_state_0, 7U);
    uint _S959 = _S956.x;
    uint _S960 = searchCDF_0(make_uint2 (_S959, 0U), make_uint2 (0U, 1U), _S956.y, _S957.x);
    uint _S961 = searchCDF_0(make_uint2 (0U, _S960), _S955, _S959, _S957.y);
    float2  _S962 = make_float2 ((float)_S956.x, (float)_S956.y);
    float2  _S963 = (make_float2 (float(_S961), float(_S960)) + _S958) / _S962 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S964 = _S963.y;
    float _S965 = (F32_sin((_S964)));
    float _S966 = _S963.x;
    float3  _S967 = skyFrame_0(make_float3 (_S965 * (F32_cos((_S966))), (F32_cos((_S964))), _S965 * (F32_sin((_S966)))));
    float _S968 = environmentPdf_0(_S967);
    bool _S969 = !(_S968 > 0.0f);
    if(_S969)
    {
        float3  _S970 = make_float3 (0.0f);
        return SkySample_x24init_0(_S967, _S970, _S970, init_random_state_0);
    }
    uint _S971 = surface_2->closure_count;
    bool _S972 = (surface_2->closure_count) >= 2U;
    float3  seen_0;
    if(_S972)
    {
        float3  _S973 = closuresSky_0(ray_0->unit_direction, _S967, surface_2->smooth_n, surface_2->geometry_n, surface_2->closure_offset, _S971, wavelength_4, blur_2, mask_3, eta_2.x, eta_2.y, is_inside_4, surface_2->random_state, _S968, competing_2, context_2->depth + 1U);
        seen_0 = _S973;
    }
    else
    {
        BSDFMaterial _S974 = pathMaterial(surface_2->material, wavelength_4);
        BSDFMaterial _S975 = _S974;
        FixedArray<float3 , 6>  terms_3;
        FixedArray<float, 6>  pdfs_4;
        float3  _S976 = skyLobes_0(ray_0->unit_direction, _S967, surface_2, &_S975, eta_2, is_inside_4, facets_2, _S968, mask_3, competing_2, &terms_3, &pdfs_4);
        bool _S977 = (fcptWorldReadsPath());
        bool _S978;
        if(_S977)
        {
            _S978 = !all_1(_S976 == make_float3 (0.0f));
        }
        else
        {
            _S978 = false;
        }
        if(_S978)
        {
            uint _S979 = context_2->depth + 1U;
            FixedArray<float3 , 6>  _S980 = terms_3;
            FixedArray<float, 6>  _S981 = pdfs_4;
            float3  _S982 = skyColor_0(_S967, &_S980, &_S981, _S979);
            seen_0 = _S982;
        }
        else
        {
            seen_0 = _S976;
        }
    }
    float3  _S983 = make_float3 (0.0f);
    bool _S984 = all_1(seen_0 == _S983);
    if(_S984)
    {
        return SkySample_x24init_0(_S967, _S983, _S983, init_random_state_0);
    }
    float3  _S985 = skyRadiance_0(ray_0->origin, surface_2, is_inside_4, _S967, context_2, init_random_state_0);
    return SkySample_x24init_0(_S967, _S985, seen_0 * _S985, init_random_state_0);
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
    SampleBSDF _S986 = (fcptConnectHair((surface_3->hair), ((&surface_3->material)->albedo), ((&surface_3->material)->specular_tint), (in_dir_7), (light_1->dir)));
    float3  _S987 = _S986.throughput * make_float3 (_S986.pdf);
    float _S988 = light_1->density;
    float _S989 = 1.0f + _S986.pdf * _S986.pdf / (light_1->density * light_1->density);
    bool _S990;
    if(competing_3)
    {
        _S990 = _S988 > 0.0f;
    }
    else
    {
        _S990 = false;
    }
    float _S991 = _slang_select(_S990, _S989,1.0f);
    return _S987 / make_float3 (_S991) * light_1->radiance;
}

static __device__ float sobolDraw_0(uint address_3, uint variable_3)
{
    uint2  _S992 = sobolSeed_0(address_3, variable_3);
    uint _S993 = _S992.x;
    uint _S994 = owen_0(address_3 >> 23U, _S993);
    float _S995 = sobolValue_0(_S993, _S994 & 511U, _S992.y);
    return _S995;
}

__device__ __noinline__ Random draw(uint address_4, uint variable_4)
{
    bool _S996 = (address_4 & 4194304U) != 0U;
    if(_S996)
    {
        float _S997 = sobolDraw_0(address_4, variable_4);
        return Random_x24init_0(address_4, _S997);
    }
    uint _S998 = noiseTexel_0(address_4, variable_4);
    bool _S999 = (variable_4 & 2147483648U) != 0U;
    bool _S1000 = _S998 == 4294967295U;
    if(_S1000)
    {
        uint _S1001 = stream(address_4, variable_4 & 2147483647U);
        Random _S1002 = pcg(_S1001);
        if(_S999)
        {
            Random _S1003 = pcg(_S1002.state);
            return Random_x24init_0(address_4, _S1003.value);
        }
        return Random_x24init_0(address_4, _S1002.value);
    }
    uint _S1004 = _slang_select(_S999, 16U,0U);
    float _S1005 = noiseValue_0(_S998 >> _S1004);
    return Random_x24init_0(address_4, _S1005);
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_10, float3  radiance_1, float density_3, uint random_state_7)
{
    TreeSample _S1006;
    (&_S1006)->dir = dir_10;
    (&_S1006)->radiance = radiance_1;
    (&_S1006)->density = density_3;
    (&_S1006)->random_state = random_state_7;
    return _S1006;
}

__device__ uint pickChild(LightNode first_2, LightNode second_1, float3  p_13, float3  normal_4, float * pick_0, float * probability_3)
{
    float _S1007 = importance(first_2, p_13, normal_4);
    float _S1008 = importance(second_1, p_13, normal_4);
    float2  _S1009 = make_float2 (_S1007, _S1008);
    bool _S1010 = _S1007 == 0.0f;
    bool _S1011;
    if(_S1010)
    {
        _S1011 = _S1008 == 0.0f;
    }
    else
    {
        _S1011 = false;
    }
    if(_S1011)
    {
        return 2U;
    }
    float _S1012 = _S1007 + _S1008;
    bool _S1013 = _S1008 > 0.0f;
    if(_S1013)
    {
        _S1011 = (*pick_0 * _S1012) >= _S1007;
    }
    else
    {
        _S1011 = false;
    }
    uint _S1014 = uint(_S1011);
    float _S1015 = (F32_min(((*pick_0 * _S1012 - float(_S1014) * _S1007) / _slang_vector_get_element(_S1009, _S1014)), (0.99999994039535522f)));
    *pick_0 = _S1015;
    float _S1016 = *probability_3 * (_slang_vector_get_element(_S1009, _S1014) / _S1012);
    *probability_3 = _S1016;
    return _S1014;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_14, float u1_0, float u2_0)
{
    float3  _S1017 = center_1 - p_14;
    float _S1018 = radius_1 * radius_1 / dot_0(_S1017, _S1017);
    float _S1019 = u1_0 * _S1018 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S1018), (0.0f)))))));
    float _S1020 = 2.0f * u1_0;
    bool _S1021 = _S1018 >= 1.0f;
    float _S1022 = _slang_select(_S1021, _S1020,_S1019);
    float _S1023 = (F32_sqrt(((F32_max((_S1022 * (2.0f - _S1022)), (0.0f))))));
    float _S1024 = 6.28318548202514648f * u2_0;
    float3  _S1025 = make_float3 (_S1023 * (F32_cos((_S1024))), 1.0f - _S1022, _S1023 * (F32_sin((_S1024))));
    float3  _S1026 = ((((_S1017)) * make_float3(rnorm3df(((_S1017)).x, ((_S1017)).y, ((_S1017)).z))));
    float3  _S1027 = tangentToWorld(_S1025, _S1026);
    return _S1027;
}

__device__ float3  pointLightRadiance(float3  color_3, float intensity_0, float radius_2)
{
    return color_3 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S1028 = center_2 - ray_1->origin;
    float3  _S1029 = ray_1->unit_direction;
    float _S1030 = dot_0(_S1028, ray_1->unit_direction);
    float3  _S1031 = _S1028 - make_float3 (_S1030) * _S1029;
    float _S1032 = dot_0(_S1031, _S1031);
    float _S1033 = radius_3 * radius_3;
    bool _S1034 = _S1032 > _S1033;
    if(_S1034)
    {
        return 4.294967296e+09f;
    }
    float _S1035 = (F32_sqrt((_S1033 - _S1032)));
    float _S1036 = _S1030 - _S1035;
    float _S1037 = _S1030 + _S1035;
    bool _S1038 = _S1036 > 0.0000152587890625f;
    bool _S1039;
    if(_S1038)
    {
        _S1039 = _S1036 < max_len_0;
    }
    else
    {
        _S1039 = false;
    }
    if(_S1039)
    {
        return _S1036;
    }
    bool _S1040 = _S1037 > 0.0000152587890625f;
    if(_S1040)
    {
        _S1039 = _S1037 < max_len_0;
    }
    else
    {
        _S1039 = false;
    }
    if(_S1039)
    {
        return _S1037;
    }
    return 4.294967296e+09f;
}

static __device__ float3  mul_0(float3  left_2, Matrix<float, 3, 3>  right_1)
{
    float3  result_9;
    int j_3 = int(0);
    for(;;)
    {
        if(j_3 < int(3))
        {
        }
        else
        {
            break;
        }
        int i_20 = int(0);
        float sum_0 = 0.0f;
        for(;;)
        {
            if(i_20 < int(3))
            {
            }
            else
            {
                break;
            }
            float sum_1 = sum_0 + _slang_vector_get_element(left_2, i_20) * _slang_vector_get_element(right_1.rows[i_20], j_3);
            i_20 = i_20 + int(1);
            sum_0 = sum_1;
        }
        *_slang_vector_get_element_ptr(&result_9, j_3) = sum_0;
        j_3 = j_3 + int(1);
    }
    return result_9;
}

static __device__ float3  emitted_0(float3  emissive_0, float3  dir_11, float3  n_8)
{
    float _S1041 = sign_0(dot_0(- dir_11, n_8));
    float3  _S1042 = emissive_0 * make_float3 ((F32_max((_S1041), (0.0f))));
    bool _S1043 = ((true));
    float3  _S1044 = _slang_select(_S1043, emissive_0,_S1042);
    return _S1044;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_3, float3  geometry_n_2, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S1045 = draw(init_random_state_1, 4U);
    float3  _S1046 = make_float3 (0.0f);
    TreeSample _S1047 = TreeSample_x24init_0(_S1046, _S1046, 0.0f, init_random_state_1);
    TreeSample sample_0 = _S1047;
    float3  _S1048 = _slang_select(sided_0, _S1046,smooth_n_3);
    float3  _S1049 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_3;
    float pick_1 = _S1045.value;
    float probability_4 = 1.0f;
    uint n_9 = 0U;
    for(;;)
    {
        uint4  _S1050 = (fcptLightNode((n_9)));
        if((_S1050.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S1051 = (fcptLightSecond((n_9)));
        uint _S1052 = n_9 + 1U;
        LightNode _S1053 = (fcptLightBounds((_S1052)));
        LightNode _S1054 = (fcptLightBounds((_S1051)));
        uint _S1055 = pickChild(_S1053, _S1054, origin_4, _S1048, &pick_1, &probability_4);
        bool _S1056 = _S1055 > 1U;
        if(_S1056)
        {
            return sample_0;
        }
        bool _S1057 = _S1055 == 1U;
        uint _S1058 = _slang_select(_S1057, _S1051,_S1052);
        n_9 = _S1058;
    }
    bool _S1059 = n_9 == 0U;
    bool _S1060;
    if(_S1059)
    {
        LightNode _S1061 = (fcptLightBounds((0U)));
        float _S1062 = importance(_S1061, origin_4, _S1048);
        _S1060 = !(_S1062 > 0.0f);
    }
    else
    {
        _S1060 = false;
    }
    if(_S1060)
    {
        return sample_0;
    }
    uint4  _S1063 = (fcptLightNode((n_9)));
    bool _S1064 = (fcptLampsUsed());
    if(_S1064)
    {
        _S1060 = (_S1063.x) == 2U;
    }
    else
    {
        _S1060 = false;
    }
    uint _S1065 = _S1063.w;
    bool _S1066 = (fcptLampsUsed());
    uint _S1067 = _slang_select(_S1066, _S1065,0U);
    float2  _S1068 = make_float2 (0.0f);
    FKHit _S1069 = Hit_x24init_0(_S1068, 4294967295U, 0U, 0U, 0.0f);
    bool _S1070;
    if(_S1060)
    {
        _S1070 = _S1067 == 0U;
    }
    else
    {
        _S1070 = false;
    }
    float3  start_4;
    float3  lift_n_0;
    float3  shadow_1;
    float3  emitter_point_0;
    FKHit emitter_0;
    if(_S1070)
    {
        uint _S1071 = _S1063.y;
        FKLight _S1072 = (fcptLight((_S1071)));
        if(sided_0)
        {
            float _S1073 = sign_0(dot_0(geometry_n_2, _S1072.position - origin_4));
            float3  lift_n_1 = smooth_n_3 * make_float3 (_S1073);
            float3  _S1074 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            start_4 = _S1074;
            lift_n_0 = lift_n_1;
        }
        else
        {
            start_4 = _S1049;
            lift_n_0 = smooth_n_3;
        }
        bool _S1075 = (_S1072.variance) == 0.0f;
        if(_S1075)
        {
            float3  _S1076 = _S1072.position - start_4;
            float3  _S1077 = ((((_S1076)) * make_float3(rnorm3df(((_S1076)).x, ((_S1076)).y, ((_S1076)).z))));
            (&sample_0)->dir = _S1077;
            float3  _S1078 = _S1072.color * make_float3 (_S1072.intensity) / make_float3 (dot_0(_S1076, _S1076) * probability_4);
            (&sample_0)->radiance = _S1078;
            shadow_1 = _S1076;
            emitter_0 = _S1069;
            emitter_point_0 = _S1046;
        }
        else
        {
            float2  _S1079 = drawPair(init_random_state_1, 5U);
            float3  _S1080 = sampleSphere(_S1072.position, _S1072.variance, start_4, _S1079.x, _S1079.y);
            (&sample_0)->dir = _S1080;
            float _S1081 = sphereDensity(_S1072.position, _S1072.variance, start_4);
            float _S1082 = probability_4 * _S1081;
            (&sample_0)->density = _S1082;
            float3  _S1083 = pointLightRadiance(_S1072.color, _S1072.intensity, _S1072.variance);
            float3  _S1084 = _S1083 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S1084;
            FKRay _S1085 = Ray_x24init_0(start_4, (&sample_0)->dir);
            float _S1086 = raySphere_0(_S1072.position, _S1072.variance, &_S1085, 4.294967296e+09f);
            float3  shadow_2 = (&sample_0)->dir * make_float3 (_S1086);
            FKHit _S1087 = Hit_x24init_0(_S1068, _S1071, 0U, 1U, 0.0f);
            float3  _S1088 = start_4 + shadow_2;
            shadow_1 = shadow_2;
            emitter_0 = _S1087;
            emitter_point_0 = _S1088;
        }
    }
    else
    {
        bool _S1089 = !_S1060;
        uint triangle_index_3;
        if(_S1089)
        {
            uint _S1090 = (fcptTriangleOffset((_S1063.y)));
            uint _S1091 = _S1090 + _S1063.z;
            triangle_index_3 = _S1091;
        }
        else
        {
            triangle_index_3 = 4294967295U;
        }
        bool _S1092 = _S1067 == 3U;
        if(_S1092)
        {
            _S1070 = sided_0;
        }
        else
        {
            _S1070 = false;
        }
        if(_S1070)
        {
            FKLight _S1093 = (fcptLight((_S1063.y)));
            float _S1094 = sign_0(dot_0(geometry_n_2, _S1093.position - origin_4));
            float3  lift_n_2 = smooth_n_3 * make_float3 (_S1094);
            float3  _S1095 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            start_4 = _S1095;
            lift_n_0 = lift_n_2;
        }
        else
        {
            start_4 = _S1049;
            lift_n_0 = smooth_n_3;
        }
        Matrix<float, 3, 3>  _S1096 = lightShape_0(_S1063, triangle_index_3, _S1067, start_4);
        float2  _S1097 = drawPair(init_random_state_1, 5U);
        float _S1098 = (F32_sqrt((_S1097.x)));
        float _S1099 = _S1097.y;
        float2  _S1100 = make_float2 (_S1098 * (1.0f - _S1099), _S1098 * _S1099);
        bool _S1101 = _S1067 == 1U;
        float2  uv_1;
        if(_S1101)
        {
            float2  _S1102 = make_float2 (2.0f) * _S1097 - make_float2 (1.0f);
            uv_1 = _S1102;
        }
        else
        {
            bool _S1103 = _S1067 >= 2U;
            if(_S1103)
            {
                float _S1104 = 6.28318548202514648f * _S1099;
                float2  _S1105 = make_float2 (_S1098) * make_float2 ((F32_cos((_S1104))), (F32_sin((_S1104))));
                uv_1 = _S1105;
            }
            else
            {
                uv_1 = _S1100;
            }
        }
        float _S1106 = 1.0f - uv_1.x - uv_1.y;
        float _S1107 = 1.0f - _S1098;
        bool _S1108 = _S1067 == 0U;
        float _S1109 = _slang_select(_S1108, _S1107,_S1106);
        float3  _S1110 = mul_0(make_float3 (_S1109, uv_1.x, uv_1.y), _S1096);
        float3  _S1111 = cross_0(_S1096.rows[int(1)] - _S1096.rows[int(0)], _S1096.rows[int(2)] - _S1096.rows[int(0)]);
        if(_S1060)
        {
            _S1070 = !((dot_0(_S1111, _S1110 - origin_4)) > 0.0f);
        }
        else
        {
            _S1070 = false;
        }
        if(_S1070)
        {
            return sample_0;
        }
        if(sided_0)
        {
            float _S1112 = sign_0(dot_0(geometry_n_2, _S1110 - origin_4));
            float3  _S1113 = smooth_n_3 * make_float3 (_S1112);
            float3  _S1114 = _slang_select(_S1092, lift_n_0,_S1113);
            float3  _S1115 = origin_4 + make_float3 (geometry_offset_1) * _S1114;
            start_4 = _S1115;
            lift_n_0 = _S1114;
        }
        else
        {
            bool _S1116 = !((dot_0(smooth_n_3, _S1110 - origin_4)) > 0.0f);
            if(_S1116)
            {
                return sample_0;
            }
        }
        FKHit _S1117 = Hit_x24init_0(uv_1, _S1063.y, triangle_index_3, uint(_S1060), 0.0f);
        float3  _S1118 = _S1110 - start_4;
        float3  _S1119 = ((((_S1118)) * make_float3(rnorm3df(((_S1118)).x, ((_S1118)).y, ((_S1118)).z))));
        (&sample_0)->dir = _S1119;
        float _S1120 = probability_4;
        float _S1121 = _slang_select(_S1101, 8.0f,1.0f);
        bool _S1122 = _S1067 >= 2U;
        float _S1123 = _slang_select(_S1122, 6.28318548202514648f,_S1121);
        float _S1124 = solidAngle(_S1120, _S1111 * make_float3 (_S1123), _S1118);
        (&sample_0)->density = _S1124;
        shadow_1 = _S1118;
        emitter_0 = _S1117;
        emitter_point_0 = _S1110;
    }
    FKHit _S1125 = emitter_0;
    float3  _S1126 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, init_random_state_1, &_S1125);
    bool _S1127 = (emitter_0.instance_index) != 4294967295U;
    if(_S1127)
    {
        bool _S1128 = (fcptShadowFirst());
        bool _S1129 = !_S1128;
        if(_S1129)
        {
            _S1060 = true;
        }
        else
        {
            _S1060 = !all_1(_S1126 == _S1046);
        }
    }
    else
    {
        _S1060 = false;
    }
    if(_S1060)
    {
        FKSurface _S1130 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (init_random_state_1), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S1130.random_state;
        float3  _S1131 = emitted_0(_S1130.material.emissive, (&sample_0)->dir, _S1130.smooth_n);
        float3  _S1132 = _slang_select(_S1130.skip, _S1046,_S1131);
        float3  _S1133 = _S1132 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S1133;
    }
    float3  _S1134 = (&sample_0)->radiance * _S1126;
    bool _S1135 = all_1(_S1126 == _S1046);
    float3  _S1136 = _slang_select(_S1135, _S1046,_S1134);
    (&sample_0)->radiance = _S1136;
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
    float _S1137 = 1.0f / (1.0f + b_2 / a_7 * (b_2 / a_7));
    bool _S1138 = b_2 > 0.0f;
    float _S1139 = _slang_select(_S1138, _S1137,1.0f);
    return _S1139;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_1, float3  light_point_1)
{
    bool _S1140 = vertex_0->none;
    if(_S1140)
    {
        return 1.0f;
    }
    uint _S1141 = (fcptLightSlot((*hit_1)));
    float _S1142 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S1141, light_point_1);
    float _S1143 = powerHeuristic(vertex_0->pdf, _S1142);
    return _S1143;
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
    bool _S1144 = wavelength_5 > 0.0f;
    if(_S1144)
    {
        float _S1145 = upsample(f_6, wavelength_5);
        return weight_0 * make_float3 (_S1145);
    }
    return f_6;
}

static __device__ uint extractBits_0(uint e_1, uint offset_1, uint count_2)
{
    return (e_1 >> offset_1) & ((1U << count_2) - 1U);
}

__device__ float3  safeDivide(float3  a_8, float3  b_3)
{
    float3  _S1146 = a_8 / b_3;
    float3  _S1147 = make_float3 (0.0f);
    bool3  _S1148 = b_3 == _S1147;
    float3  _S1149 = _slang_select(_S1148, _S1147,_S1146);
    return _S1149;
}

static __device__ uint insertBits_0(uint e_2, uint newbits_0, uint offset_2, uint count_3)
{
    uint _S1150 = (1U << count_3) - 1U;
    return (e_2 & (~(_S1150 << offset_2))) | ((newbits_0 & _S1150) << offset_2);
}

__device__ uint suffixBounces(uint counts_0, uint before_0, bool escaped_0, bool blurs_0)
{
    uint _S1151 = (counts_0 & 545392672U) >> 5U;
    uint _S1152 = _slang_select(escaped_0, _S1151,0U);
    uint _S1153 = (counts_0 & 3749574623U) - _S1152 - before_0;
    uint _S1154 = extractBits_0(before_0, 24U, 5U);
    uint _S1155 = insertBits_0(_S1153, _S1154, 24U, 5U);
    uint _S1156 = _slang_select(blurs_0, 1U,0U);
    uint _S1157 = insertBits_0(_S1155, _S1156, 31U, 1U);
    return _S1157;
}

__device__ Reservoir withEnd(Reservoir r_5, uint end_type_0, uint end_0, float3  f_7, uint counts_1)
{
    Reservoir candidate_0 = r_5;
    uint _S1158 = insertBits_0(r_5.path, end_0, 0U, 5U);
    uint _S1159 = insertBits_0(_S1158, end_type_0, 12U, 3U);
    (&candidate_0)->path = _S1159;
    (&candidate_0)->f = f_7;
    uint _S1160 = counts_1 & 8255455U;
    bool _S1161 = end_type_0 == 1U;
    bool _S1162;
    if(_S1161)
    {
        _S1162 = true;
    }
    else
    {
        _S1162 = end_type_0 == 2U;
    }
    if(_S1162)
    {
        _S1162 = true;
    }
    else
    {
        _S1162 = end_type_0 == 3U;
    }
    bool _S1163 = _S1160 == 0U;
    if(_S1163)
    {
        _S1162 = true;
    }
    else
    {
        if(_S1162)
        {
            _S1162 = (_S1160 & 4294700990U) == 0U;
        }
        else
        {
            _S1162 = false;
        }
        if(_S1162)
        {
            _S1162 = (_S1160 & (_S1160 - 1U)) == 0U;
        }
        else
        {
            _S1162 = false;
        }
    }
    uint _S1164 = _slang_select(_S1162, 1U,0U);
    uint _S1165 = insertBits_0(r_5.bounces, _S1164, 30U, 1U);
    (&candidate_0)->bounces = _S1165;
    return candidate_0;
}

static __device__ float3  abs_0(float3  x_21)
{
    float3  result_10;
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
        *_slang_vector_get_element_ptr(&result_10, i_21) = (F32_abs((_slang_vector_get_element(x_21, i_21))));
        i_21 = i_21 + int(1);
    }
    return result_10;
}

__device__ float resamplingTarget(float3  f_8)
{
    float _S1166 = rgb_to_greyscale(abs_0(f_8));
    return _S1166;
}

static __device__ bool3  isfinite_0(float3  x_22)
{
    bool3  result_11;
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
        *_slang_vector_get_element_ptr(&result_11, i_22) = (F32_isfinite((_slang_vector_get_element(x_22, i_22))));
        i_22 = i_22 + int(1);
    }
    return result_11;
}

__device__ float3  clampContribution(float3  color_4, float clamp_2)
{
    float3  _S1167 = make_float3 (0.0f);
    bool3  _S1168 = isfinite_0(color_4);
    float3  _S1169 = _slang_select(_S1168, color_4,_S1167);
    float _S1170 = (F32_abs((_S1169.x))) + (F32_abs((_S1169.y))) + (F32_abs((_S1169.z)));
    float _S1171 = 3.0f * clamp_2;
    float _S1172 = _S1171 / _S1170;
    bool _S1173 = clamp_2 > 0.0f;
    bool _S1174;
    if(_S1173)
    {
        _S1174 = _S1170 > _S1171;
    }
    else
    {
        _S1174 = false;
    }
    float _S1175 = _slang_select(_S1174, _S1172,1.0f);
    return _S1169 * make_float3 (_S1175);
}

__device__ void offer(Selection * sel_2, Reservoir candidate_1, float3  weight_1)
{
    float _S1176 = resamplingTarget(weight_1);
    bool _S1177 = _S1176 > 0.0f;
    bool _S1178;
    if(_S1177)
    {
        _S1178 = _S1176 < 3.00000000549775576e+38f;
    }
    else
    {
        _S1178 = false;
    }
    bool _S1179 = !_S1178;
    if(_S1179)
    {
        return;
    }
    uint _S1180 = extractBits_0(candidate_1.bounces, 30U, 1U);
    bool _S1181 = _S1180 == 1U;
    float _S1182 = sel_2->clamps.y;
    float _S1183 = sel_2->clamps.x;
    float _S1184 = _slang_select(_S1181, _S1183,_S1182);
    float3  clamped_0 = clampContribution(weight_1, _S1184);
    bool _S1185 = sel_2->sums;
    if(_S1185)
    {
        float3  _S1186 = sel_2->color + clamped_0;
        sel_2->color = _S1186;
        return;
    }
    float _S1187 = sel_2->w_sum + _S1176;
    sel_2->w_sum = _S1187;
    float3  _S1188 = sel_2->color + clamped_0;
    sel_2->color = _S1188;
    Random _S1189 = pcg(sel_2->random_state);
    sel_2->random_state = _S1189.state;
    bool _S1190 = (_S1189.value * sel_2->w_sum) <= _S1176;
    if(_S1190)
    {
        sel_2->r = candidate_1;
    }
    return;
}

static __device__ Shift escape_0(Reservoir * r_6, bool replay_1, uint stop_0, uint rc_0, uint end_1, uint end_type_1, float scale_3, uint strata_0, Reservoir * chain_0, float3  chain_throughput_0, uint b_4, FKRay * ray_2, float3  throughput_0, float density_4, Vertex * prev_0, NEEVertex * nee_vertex_0, float sky_pdf_0, float3  spectral_weight_0, float wavelength_6, uint counts_2, bool blurs_1, Selection * sel_3)
{
    Shift _S1191 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
    bool _S1192 = !nee_vertex_0->none;
    float _S1193 = _slang_select(_S1192, sky_pdf_0,0.0f);
    float3  _S1194 = ray_2->unit_direction;
    float _S1195 = escapeWeight_0(_S1193, ray_2->unit_direction);
    uint _S1196 = prev_0->lobe;
    bool _S1197 = (fcptFlagsEscapes());
    float3  _S1198 = environment_0(_S1194, b_4, (prev_0->lobe) | _slang_select(_S1197, 8U,0U));
    float3  _S1199 = pathColor(throughput_0 * _S1198, spectral_weight_0, wavelength_6);
    if(replay_1)
    {
        bool _S1200 = b_4 == stop_0;
        bool _S1201;
        if(_S1200)
        {
            _S1201 = rc_0 == 3U;
        }
        else
        {
            _S1201 = false;
        }
        if(_S1201)
        {
            return Shift_x24init_0(_S1199 * make_float3 (_S1195) / make_float3 (r_6->jac), density_4 / r_6->jac);
        }
        bool _S1202 = rc_0 == 0U;
        if(_S1202)
        {
            _S1201 = end_type_1 == 3U;
        }
        else
        {
            _S1201 = false;
        }
        if(_S1201)
        {
            _S1201 = b_4 == end_1;
        }
        else
        {
            _S1201 = false;
        }
        if(_S1201)
        {
            _S1201 = !prev_0->rough;
        }
        else
        {
            _S1201 = false;
        }
        if(_S1201)
        {
            return Shift_x24init_0(_S1199 * make_float3 (_S1195), 1.0f);
        }
        return _S1191;
    }
    Reservoir candidate_2 = *chain_0;
    uint _S1203 = chain_0->path;
    uint _S1204 = extractBits_0(chain_0->path, 10U, 2U);
    bool _S1205 = _S1204 == 1U;
    if(_S1205)
    {
        uint _S1206 = extractBits_0(_S1203, 5U, 5U);
        bool _S1207 = _S1206 == b_4;
        float _S1208 = _slang_select(_S1207, 1.0f,_S1195);
        float3  _S1209 = safeDivide(_S1199 * make_float3 (_S1208), chain_throughput_0);
        (&candidate_2)->radiance = _S1209;
        uint _S1210 = suffixBounces(counts_2, chain_0->bounces, true, blurs_1);
        (&candidate_2)->bounces = _S1210;
    }
    else
    {
        bool _S1211 = prev_0->rough;
        if(_S1211)
        {
            uint _S1212 = insertBits_0(strata_0, b_4 + 1U, 5U, 5U);
            uint _S1213 = insertBits_0(_S1212, 3U, 10U, 2U);
            uint _S1214 = insertBits_0(_S1213, _S1196, 15U, 3U);
            bool _S1215 = prev_0->inside;
            uint _S1216 = _slang_select(_S1215, 1U,0U);
            uint _S1217 = insertBits_0(_S1214, _S1216, 22U, 1U);
            (&candidate_2)->path = _S1217;
            (&candidate_2)->jac = prev_0->pdf;
            (&candidate_2)->dir = _S1194;
        }
    }
    float3  _S1218 = _S1199 * make_float3 (_S1195);
    Reservoir _S1219 = withEnd(candidate_2, 3U, b_4, _S1218, counts_2);
    offer(sel_3, _S1219, _S1218 * make_float3 (scale_3) / make_float3 (density_4));
    return _S1191;
}

static __device__ float4  asfloat_0(uint4  x_23)
{
    float4  result_12;
    int i_23 = int(0);
    for(;;)
    {
        if(i_23 < int(4))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_12, i_23) = (U32_asfloat((_slang_vector_get_element(x_23, i_23))));
        i_23 = i_23 + int(1);
    }
    return result_12;
}

__device__ void offerShifted(Selection * sel_4, Reservoir r_7, Shift shifted_0, float mis_0)
{
    Reservoir candidate_3 = r_7;
    float3  _S1220 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_3)->f = _S1220;
    float _S1221 = r_7.jac * shifted_0.jac;
    (&candidate_3)->jac = _S1221;
    float2  _S1222 = sel_4->clamps;
    float2  _S1223 = _S1222 * make_float2 (mis_0);
    sel_4->clamps = _S1223;
    offer(sel_4, candidate_3, make_float3 (mis_0) * shifted_0.f * make_float3 (r_7.w));
    sel_4->clamps = _S1222;
    return;
}

__device__ Reservoir finalize(Selection sel_5, float c_2)
{
    Reservoir r_8 = sel_5.r;
    float _S1224 = resamplingTarget((&r_8)->f);
    float _S1225 = sel_5.w_sum / _S1224;
    bool _S1226 = _S1224 > 0.0f;
    float _S1227 = _slang_select(_S1226, _S1225,0.0f);
    (&r_8)->w = _S1227;
    (&r_8)->c = c_2;
    return r_8;
}

static __device__ uint2  asuint_0(float2  x_24)
{
    uint2  result_13;
    int i_24 = int(0);
    for(;;)
    {
        if(i_24 < int(2))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_13, i_24) = (F32_asuint((_slang_vector_get_element(x_24, i_24))));
        i_24 = i_24 + int(1);
    }
    return result_13;
}

static __device__ void restir_spatial_0(uint3  global_invocation_id_0)
{
    uint2  _S1228 = uint2 {global_invocation_id_0.x, global_invocation_id_0.y};
    int2  _S1229 = make_int2 ((int)_S1228.x, (int)_S1228.y);
    float3  _S1230 = make_float3 (0.0f);
    float2  _S1231 = make_float2 (0.0f);
    FKHit _S1232 = Hit_x24init_0(_S1231, 0U, 0U, 0U, 0.0f);
    Domain _S1233 = Domain_x24init_0(_S1230, _S1230, &_S1232, 0.0f, 0.0f, _S1231);
    Domain dom_5 = _S1233;
    bool _S1234 = (fcptCurrentDomain((_S1229), (&dom_5)));
    bool _S1235 = !_S1234;
    if(_S1235)
    {
        Reservoir _S1236 = (Reservoir{});
        fcptStoreReservoirPrevious((_S1229), (_S1236), ((&dom_5)->hit));
        return;
    }
    Reservoir _S1237 = (fcptLoadReservoirTemporal((_S1229)));
    FixedArray<int2 , 3>  partners_0;
    FixedArray<float, 3>  c_n_0;
    uint t_7 = 0U;
    uint domains_0 = 0U;
    float count_4 = 0.0f;
    float c_sum_0 = _S1237.c;
    for(;;)
    {
        uint _S1238 = (fcptRestirNeighbours());
        if(t_7 < _S1238)
        {
        }
        else
        {
            break;
        }
        int2  _S1239 = partner_0(_S1229, t_7);
        partners_0[t_7] = _S1239;
        Domain neighbor_0 = _S1233;
        bool _S1240 = (fcptCurrentDomain((_S1239), (&neighbor_0)));
        if(_S1240)
        {
            uint domains_1 = domains_0 | (1U << t_7);
            float count_5 = count_4 + 1.0f;
            uint4  _S1241 = (fcptReservoirTemporal((_S1239), (0U)));
            float _S1242 = (U32_asfloat((_S1241.w)));
            c_n_0[t_7] = _S1242;
            float c_sum_1 = c_sum_0 + c_n_0[t_7];
            domains_0 = domains_1;
            count_4 = count_5;
            c_sum_0 = c_sum_1;
        }
        uint t_8 = t_7 + 1U;
        t_7 = t_8;
    }
    float _S1243 = _S1237.c / (F32_max((count_4), (1.0f)));
    float _S1244 = resamplingTarget(_S1237.f);
    bool _S1245 = count_4 == 0.0f;
    float _S1246 = _slang_select(_S1245, 1.0f,0.0f);
    Selection _S1247 = (Selection{});
    Selection sel_6 = _S1247;
    uint _S1248 = (fcptFrame());
    uint _S1249 = hash(_S1248);
    uint _S1250 = global_invocation_id_0.x;
    uint2  _S1251 = (fcptRenderSize());
    uint _S1252 = stream(_S1249, _S1250 + _S1251.x * global_invocation_id_0.y);
    uint _S1253 = stream(_S1252, 195U);
    (&sel_6)->random_state = _S1253;
    float _S1254 = (fcptClampDirect());
    float _S1255 = (fcptClampIndirect());
    float2  _S1256 = make_float2 (_S1254, _S1255);
    (&sel_6)->clamps = _S1256;
    t_7 = 0U;
    float canonical_mis_0 = _S1246;
    for(;;)
    {
        uint _S1257 = (fcptRestirNeighbours());
        if(t_7 < _S1257)
        {
        }
        else
        {
            break;
        }
        int2  _S1258 = partners_0[t_7];
        bool _S1259 = ((domains_0 >> t_7) & 1U) != 0U;
        if(_S1259)
        {
            float _S1260 = (c_n_0[t_7] + _S1243) / c_sum_0;
            bool _S1261 = _S1244 > 0.0f;
            float canonical_mis_1;
            if(_S1261)
            {
                uint4  _S1262 = (fcptShiftData((_S1229), (t_7)));
                float4  _S1263 = asfloat_0(_S1262);
                float _S1264 = _S1260 * _S1243 * _S1244;
                float _S1265 = _S1243 * _S1244;
                float _S1266 = resamplingTarget(float3 {_S1263.x, _S1263.y, _S1263.z});
                float canonical_mis_2 = canonical_mis_0 + _S1264 / (_S1265 + c_n_0[t_7] * _S1266);
                canonical_mis_1 = canonical_mis_2;
            }
            else
            {
                canonical_mis_1 = canonical_mis_0;
            }
            uint4  _S1267 = (fcptShiftData((_S1258), (t_7)));
            float4  _S1268 = asfloat_0(_S1267);
            float3  _S1269 = float3 {_S1268.x, _S1268.y, _S1268.z};
            bool _S1270 = any_1(_S1269 != _S1230);
            bool _S1271;
            if(_S1270)
            {
                _S1271 = (c_n_0[t_7]) > 0.0f;
            }
            else
            {
                _S1271 = false;
            }
            if(_S1271)
            {
                Reservoir _S1272 = (fcptLoadReservoirTemporal((_S1258)));
                float _S1273 = resamplingTarget(_S1272.f);
                Shift _S1274 = Shift_x24init_0(_S1269, _S1268.w);
                float _S1275 = _S1260 * c_n_0[t_7] * _S1273;
                float _S1276 = c_n_0[t_7] * _S1273;
                float _S1277 = resamplingTarget(_S1269);
                offerShifted(&sel_6, _S1272, _S1274, _S1275 / (_S1276 + _S1243 * _S1277));
            }
            canonical_mis_0 = canonical_mis_1;
        }
        uint t_9 = t_7 + 1U;
        t_7 = t_9;
    }
    offerShifted(&sel_6, _S1237, Shift_x24init_0(_S1237.f, 1.0f), canonical_mis_0);
    Reservoir _S1278 = finalize(sel_6, c_sum_0);
    fcptStoreReservoirPrevious((_S1229), (_S1278), ((&dom_5)->hit));
    fcptStorePreviousLayer((_S1229), (5U), (make_uint4 (asuint_0((&(&dom_5)->hit)->uv).x, asuint_0((&(&dom_5)->hit)->uv).y, 0U, 0U)));
    fcptAddColor((_S1229), (make_float4 ((&sel_6)->color.x, (&sel_6)->color.y, (&sel_6)->color.z, 0.0f)));
    return;
}

static __device__ uint3  asuint_1(float3  x_25)
{
    uint3  result_14;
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
        *_slang_vector_get_element_ptr(&result_14, i_25) = (F32_asuint((_slang_vector_get_element(x_25, i_25))));
        i_25 = i_25 + int(1);
    }
    return result_14;
}

static __device__ void restir_shift_0(uint3  workgroup_id_1, uint local_invocation_index_1)
{
    uint _S1279 = queuedShift_0(workgroup_id_1, local_invocation_index_1);
    bool _S1280 = _S1279 != 4294967295U;
    if(_S1280)
    {
        uint2  _S1281 = make_uint2 (_S1279, _S1279 >> 14U) & make_uint2 (16383U);
        int2  _S1282 = make_int2 ((int)_S1281.x, (int)_S1281.y);
        ShiftJob _S1283 = (ShiftJob{});
        ShiftJob shift_job_0 = _S1283;
        Shift _S1284 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
        uint _S1285 = _S1279 >> 28U;
        bool _S1286 = spatialJob_0(_S1282, _S1285, &shift_job_0, true);
        Shift shifted_1;
        if(_S1286)
        {
            Domain _S1287 = (&shift_job_0)->dom;
            Reservoir _S1288 = (&shift_job_0)->r;
            Shift _S1289 = passShift_0(&_S1287, &_S1288);
            shifted_1 = _S1289;
        }
        else
        {
            shifted_1 = _S1284;
        }
        fcptStoreShiftData((_S1282), (_S1285), (make_uint4 (asuint_1(shifted_1.f).x, asuint_1(shifted_1.f).y, asuint_1(shifted_1.f).z, (F32_asuint((shifted_1.jac))))));
    }
    return;
}

static __device__ void restir_temporal_shift_0(uint3  workgroup_id_2, uint local_invocation_index_2)
{
    uint _S1290 = queuedShift_0(workgroup_id_2, local_invocation_index_2);
    bool _S1291 = _S1290 != 4294967295U;
    if(_S1291)
    {
        uint2  _S1292 = make_uint2 (_S1290, _S1290 >> 14U) & make_uint2 (16383U);
        int2  _S1293 = make_int2 ((int)_S1292.x, (int)_S1292.y);
        int2  _S1294 = storedNeighbor_0(_S1293);
        uint _S1295 = _S1290 >> 28U;
        Shift _S1296 = temporalShiftAt_0(_S1293, _S1294, _S1295);
        fcptStoreTemporalShift((_S1293), (_S1295), (make_uint4 (asuint_1(_S1296.f).x, asuint_1(_S1296.f).y, asuint_1(_S1296.f).z, (F32_asuint((_S1296.jac))))));
    }
    return;
}

static __device__ float interpolate_0(float a_9, float b_5, float t_10)
{
    return a_9 + (b_5 - a_9) * t_10;
}

static __device__ void restir_temporal_0(uint3  global_invocation_id_1)
{
    uint2  _S1297 = uint2 {global_invocation_id_1.x, global_invocation_id_1.y};
    int2  _S1298 = make_int2 ((int)_S1297.x, (int)_S1297.y);
    float3  _S1299 = make_float3 (0.0f);
    float2  _S1300 = make_float2 (0.0f);
    FKHit _S1301 = Hit_x24init_0(_S1300, 0U, 0U, 0U, 0.0f);
    Domain _S1302 = Domain_x24init_0(_S1299, _S1299, &_S1301, 0.0f, 0.0f, _S1300);
    Domain dom_6 = _S1302;
    bool _S1303 = (fcptCurrentDomain((_S1298), (&dom_6)));
    bool _S1304 = !_S1303;
    if(_S1304)
    {
        Reservoir _S1305 = (Reservoir{});
        fcptStoreReservoirTemporal((_S1298), (_S1305), ((&dom_6)->hit));
        return;
    }
    Reservoir _S1306 = (fcptLoadReservoirInitial((_S1298)));
    bool _S1307 = (fcptTemporalQueued());
    bool _S1308 = (fcptSceneUnchanged());
    bool _S1309;
    if(_S1308)
    {
        _S1309 = true;
    }
    else
    {
        _S1309 = !_S1307;
    }
    int2  q_3;
    if(_S1309)
    {
        int2  _S1310 = sampleNeighbor_0(_S1298, _S1306.seed);
        q_3 = _S1310;
    }
    else
    {
        int2  _S1311 = storedNeighbor_0(_S1298);
        q_3 = _S1311;
    }
    bool _S1312 = (q_3.x) >= int(0);
    Reservoir r_9;
    if(_S1312)
    {
        Reservoir _S1313 = (fcptLoadReservoirPrevious((q_3)));
        float _S1314 = (F32_min((_S1313.c), (20.0f)));
        uint _S1315 = (fcptRestirDecorrelation());
        bool _S1316 = _S1315 == 1U;
        float c_t_0;
        if(_S1316)
        {
            uint4  _S1317 = (fcptDuplication((q_3)));
            float _S1318 = (U32_asfloat((_S1317.x)));
            float _S1319 = interpolate_0(20.0f, 1.0f, (F32_pow((_S1318), (0.10000000149011612f))));
            float _S1320 = (F32_min((_S1313.c), (_S1319)));
            c_t_0 = _S1320;
        }
        else
        {
            c_t_0 = _S1314;
        }
        bool _S1321 = (fcptSceneUnchanged());
        float4  _S1322 = make_float4 (_S1313.f.x, _S1313.f.y, _S1313.f.z, 1.0f);
        bool _S1323 = !_S1321;
        if(_S1323)
        {
            _S1309 = _S1307;
        }
        else
        {
            _S1309 = false;
        }
        float4  to_current_0;
        if(_S1309)
        {
            uint4  _S1324 = (fcptTemporalShift((_S1298), (0U)));
            float4  _S1325 = asfloat_0(_S1324);
            to_current_0 = _S1325;
        }
        else
        {
            if(_S1323)
            {
                _S1309 = !_S1307;
            }
            else
            {
                _S1309 = false;
            }
            if(_S1309)
            {
                Shift _S1326 = temporalShiftAt_0(_S1298, q_3, 0U);
                float4  _S1327 = make_float4 (_S1326.f.x, _S1326.f.y, _S1326.f.z, _S1326.jac);
                to_current_0 = _S1327;
            }
            else
            {
                to_current_0 = _S1322;
            }
        }
        Domain own_1 = _S1302;
        if(_S1321)
        {
            _S1309 = true;
        }
        else
        {
            bool _S1328 = (fcptPreviousScenes());
            bool _S1329 = !_S1328;
            if(_S1329)
            {
                _S1309 = (_S1306.w) > 0.0f;
            }
            else
            {
                _S1309 = false;
            }
            if(_S1309)
            {
                bool _S1330 = (fcptStoredDomainInitial((_S1298), (_S1306.seed), (&own_1)));
                _S1309 = _S1330;
            }
            else
            {
                _S1309 = false;
            }
            if(_S1309)
            {
                Domain _S1331 = (fcptPreviousDomain((q_3), (_S1306.seed)));
                Domain _S1332 = _S1331;
                Domain _S1333 = own_1;
                bool _S1334 = sameDomain_0(&_S1332, &_S1333);
                _S1309 = _S1334;
            }
            else
            {
                _S1309 = false;
            }
        }
        float4  _S1335 = make_float4 (_S1306.f.x, _S1306.f.y, _S1306.f.z, 1.0f);
        bool _S1336 = !_S1309;
        if(_S1336)
        {
            _S1309 = _S1307;
        }
        else
        {
            _S1309 = false;
        }
        float4  to_previous_0;
        if(_S1309)
        {
            uint4  _S1337 = (fcptTemporalShift((_S1298), (1U)));
            float4  _S1338 = asfloat_0(_S1337);
            to_previous_0 = _S1338;
        }
        else
        {
            if(_S1336)
            {
                _S1309 = !_S1307;
            }
            else
            {
                _S1309 = false;
            }
            if(_S1309)
            {
                Shift _S1339 = temporalShiftAt_0(_S1298, q_3, 1U);
                float4  _S1340 = make_float4 (_S1339.f.x, _S1339.f.y, _S1339.f.z, _S1339.jac);
                to_previous_0 = _S1340;
            }
            else
            {
                to_previous_0 = _S1335;
            }
        }
        float _S1341 = resamplingTarget(_S1306.f);
        float _S1342 = resamplingTarget(_S1313.f);
        Selection _S1343 = (Selection{});
        Selection sel_7 = _S1343;
        uint _S1344 = (fcptFrame());
        uint _S1345 = hash(_S1344);
        uint _S1346 = global_invocation_id_1.x;
        uint2  _S1347 = (fcptRenderSize());
        uint _S1348 = stream(_S1345, _S1346 + _S1347.x * global_invocation_id_1.y);
        uint _S1349 = stream(_S1348, 194U);
        (&sel_7)->random_state = _S1349;
        float _S1350 = _S1306.c * _S1341;
        float4  _S1351 = to_previous_0;
        float _S1352 = resamplingTarget(float3 {_S1351.x, _S1351.y, _S1351.z});
        float _S1353 = _S1350 / (_S1350 + c_t_0 * _S1352);
        float _S1354 = c_t_0 * _S1342;
        float4  _S1355 = to_current_0;
        float3  _S1356 = float3 {_S1355.x, _S1355.y, _S1355.z};
        float _S1357 = resamplingTarget(_S1356);
        float _S1358 = _S1354 / (_S1354 + _S1306.c * _S1357);
        float2  _S1359 = make_float2 (_S1353, _S1358);
        offerShifted(&sel_7, _S1306, Shift_x24init_0(_S1306.f, 1.0f), _S1353);
        offerShifted(&sel_7, _S1313, Shift_x24init_0(_S1356, to_current_0.w), _S1358);
        Reservoir _S1360 = finalize(sel_7, _S1306.c + c_t_0);
        r_9 = _S1360;
    }
    else
    {
        r_9 = _S1306;
    }
    fcptStoreReservoirTemporal((_S1298), (r_9), ((&dom_6)->hit));
    return;
}

__device__ uint noiseOrigin(uint2  p_15, uint k_4)
{
    uint _S1361 = ((p_15.x) >> 11U) | (((p_15.y) >> 11U) << 4U);
    uint _S1362 = 8192U + (k_4 >> 9U) + (_S1361 << 20U);
    uint _S1363 = (fkBlueNoiseSize());
    uint2  _S1364 = noiseOffset(_S1362, _S1363);
    uint2  _S1365 = (p_15 + _S1364) & make_uint2 (2047U);
    return ((_S1365.x) | ((_S1365.y) << 11U)) | ((k_4 & 511U) << 23U);
}

__device__ uint wavelengthStratum(uint pixel_0, uint n_10)
{
    uint _S1366 = stream(pixel_0, 512U);
    return (_S1366 + n_10 * 2654435769U) >> 25U;
}

static __device__ void restir_initial_0(uint3  global_invocation_id_2)
{
    uint2  _S1367 = uint2 {global_invocation_id_2.x, global_invocation_id_2.y};
    int2  _S1368 = make_int2 ((int)_S1367.x, (int)_S1367.y);
    float3  _S1369 = make_float3 (0.0f);
    float2  _S1370 = make_float2 (0.0f);
    FKHit _S1371 = Hit_x24init_0(_S1370, 0U, 0U, 0U, 0.0f);
    Domain _S1372 = Domain_x24init_0(_S1369, _S1369, &_S1371, 0.0f, 0.0f, _S1370);
    Domain dom_7 = _S1372;
    bool _S1373 = (fcptCurrentDomain((_S1368), (&dom_7)));
    bool _S1374 = !_S1373;
    if(_S1374)
    {
        Reservoir _S1375 = (Reservoir{});
        fcptStoreReservoirInitial((_S1368), (_S1375), ((&dom_7)->hit));
        return;
    }
    uint _S1376 = global_invocation_id_2.x;
    uint2  _S1377 = (fcptRenderSize());
    uint _S1378 = _S1376 + _S1377.x * global_invocation_id_2.y;
    uint _S1379 = (fcptFrame());
    uint _S1380 = hash(_S1379);
    uint _S1381 = stream(_S1380, _S1378);
    Selection _S1382 = (Selection{});
    Selection initial_0 = _S1382;
    uint _S1383 = stream(_S1381, 193U);
    (&initial_0)->random_state = _S1383;
    bool _S1384 = (fcptRestirUsed());
    bool _S1385 = !_S1384;
    (&initial_0)->sums = _S1385;
    float _S1386 = (fcptClampDirect());
    float _S1387 = (fcptClampIndirect());
    float2  _S1388 = make_float2 (_S1386, _S1387);
    uint _S1389 = (fcptSamples());
    float2  _S1390 = _S1388 / make_float2 (float(_S1389));
    (&initial_0)->clamps = _S1390;
    uint _S1391 = stream(_S1381, 0U);
    (&(&initial_0)->r)->seed = _S1391;
    FKHit _S1392 = (&dom_7)->hit;
    uint _S1393 = (fcptSamples());
    float _S1394 = 1.0f / float(_S1393);
    FKHit hit_2 = _S1392;
    uint i_26 = 0U;
    float3  seen_1 = _S1369;
    for(;;)
    {
        uint _S1395 = (fcptSamples());
        if(i_26 < _S1395)
        {
        }
        else
        {
            break;
        }
        Reservoir _S1396 = (Reservoir{});
        Reservoir r_10 = _S1396;
        uint _S1397 = (fcptFrame());
        uint _S1398 = (fcptSamples());
        uint _S1399 = _S1397 * _S1398 + i_26;
        uint _S1400 = noiseOrigin(_S1367, _S1399);
        (&r_10)->seed = _S1400;
        uint _S1401 = insertBits_0(0U, 1U, 24U, 1U);
        uint _S1402 = wavelengthStratum(_S1378, _S1399);
        uint _S1403 = insertBits_0(_S1401, _S1402, 25U, 7U);
        (&r_10)->path = _S1403;
        Domain path_0 = dom_7;
        bool _S1404 = seedDomain_0(_S1368, (&r_10)->seed, &path_0);
        bool _S1405 = !_S1404;
        if(_S1405)
        {
            float3  _S1406 = (fcptMissed((_S1368), (path_0), (_S1394)));
            float3  seen_2 = seen_1 + _S1406;
            seen_1 = seen_2;
            uint i_27 = i_26 + 1U;
            i_26 = i_27;
            continue;
        }
        Domain _S1407 = path_0;
        Reservoir _S1408 = r_10;
        Shift _S1409 = passWalk_0(&_S1407, &_S1408, false, _S1394, &initial_0);
        bool _S1410 = ((&(&initial_0)->r)->seed) == ((&r_10)->seed);
        FKHit hit_3;
        if(_S1410)
        {
            FKHit _S1411 = (&path_0)->hit;
            hit_3 = _S1411;
        }
        else
        {
            hit_3 = hit_2;
        }
        hit_2 = hit_3;
        uint i_27 = i_26 + 1U;
        i_26 = i_27;
    }
    uint _S1412 = (fcptSamples());
    float3  seen_3 = seen_1 + (&initial_0)->glow / make_float3 (float(_S1412));
    float3  _S1413 = seen_3 + (&initial_0)->color;
    bool _S1414 = (&initial_0)->sums;
    float3  _S1415 = _slang_select(_S1414, _S1413,seen_3);
    fcptAddColor((_S1368), (make_float4 (_S1415.x, _S1415.y, _S1415.z, 1.0f)));
    Reservoir _S1416 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S1368), (_S1416), (hit_2));
    return;
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_3, float3  origin_5, float3  smooth_n_4, float3  start_5)
{
    NEEVertex _S1417;
    (&_S1417)->none = none_0;
    (&_S1417)->pdf = pdf_3;
    (&_S1417)->origin = origin_5;
    (&_S1417)->smooth_n = smooth_n_4;
    (&_S1417)->start = start_5;
    return _S1417;
}

static __device__ Vertex Vertex_x24init_0(bool rough_1, uint lobe_1, float pdf_4, float cos_0, bool inside_0)
{
    Vertex _S1418;
    (&_S1418)->rough = rough_1;
    (&_S1418)->lobe = lobe_1;
    (&_S1418)->pdf = pdf_4;
    (&_S1418)->cos = cos_0;
    (&_S1418)->inside = inside_0;
    return _S1418;
}

__device__ uint noiseAddress(uint origin_6, uint bounce_0)
{
    uint2  _S1419 = make_uint2 (origin_6 & 2047U, (origin_6 >> 11U) & 2047U);
    uint _S1420 = 64U + bounce_0 * 17U;
    uint _S1421 = (fkBlueNoiseSize());
    uint2  _S1422 = noiseOffset(_S1420, _S1421);
    uint2  _S1423 = (_S1419 + _S1422) & make_uint2 (2047U);
    uint _S1424 = ((_S1423.x) | ((_S1423.y) << 11U)) | ((origin_6 >> 23U) << 23U);
    bool _S1425 = bounce_0 == 0U;
    uint _S1426 = _slang_select(_S1425, 4194304U,0U);
    return _S1424 | _S1426;
}

__device__ bool withinLimits(uint counts_3, uint limits_0)
{
    return (((limits_0 | 545392672U) - (counts_3 & 3749574623U)) & 545392672U) == 545392672U;
}

static __device__ float3  exp_0(float3  x_26)
{
    float3  result_15;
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
        *_slang_vector_get_element_ptr(&result_15, i_28) = (F32_exp((_slang_vector_get_element(x_26, i_28))));
        i_28 = i_28 + int(1);
    }
    return result_15;
}

static __device__ float3  flightWeight_0(float3  scatter_0, float3  extinction_0, float distance_2, bool scatters_0)
{
    float3  _S1427 = exp_0(- scatter_0 * make_float3 (distance_2));
    float3  _S1428 = make_float3 (3.0f) * exp_0(- extinction_0 * make_float3 (distance_2));
    float3  _S1429 = _S1428 / make_float3 (_S1427.x + _S1427.y + _S1427.z);
    float3  _S1430 = scatter_0 * _S1428 / make_float3 (dot_0(scatter_0, _S1427));
    float3  _S1431 = _slang_select(scatters_0, _S1430,_S1429);
    return _S1431;
}

static __device__ uint arrivalLobe_0(uint b_6, uint prev_lobe_0)
{
    bool _S1432 = b_6 > 0U;
    uint _S1433 = _slang_select(_S1432, prev_lobe_0,3U);
    return _S1433;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_1, uint depth_3, uint lobe_2, bool surface_4, float length_2, float width_1, FKHit * own_2, bool fiber_0)
{
    ShadowContext _S1434;
    (&_S1434)->extinction_behind = extinction_behind_0;
    (&_S1434)->extinction_front = extinction_front_0;
    (&_S1434)->fillings = fillings_0;
    (&_S1434)->side = side_1;
    (&_S1434)->depth = depth_3;
    (&_S1434)->lobe = lobe_2;
    (&_S1434)->surface = surface_4;
    (&_S1434)->length = length_2;
    (&_S1434)->width = width_1;
    (&_S1434)->own = *own_2;
    (&_S1434)->fiber = fiber_0;
    return _S1434;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1435 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1435)
    {
        return 0.07957746833562851f;
    }
    float _S1436 = g_0 * g_0;
    float _S1437 = 1.0f + _S1436 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1436) * 0.25f * 0.31830987334251404f / (_S1437 * (F32_sqrt((_S1437))));
}

__device__ bool blurs(float filter_0, float min_pdf_0)
{
    bool _S1438 = filter_0 < 4.294967296e+09f;
    bool _S1439;
    if(_S1438)
    {
        _S1439 = (filter_0 * min_pdf_0) < 1.0f;
    }
    else
    {
        _S1439 = false;
    }
    return _S1439;
}

__device__ float survivalProbability(float3  throughput_1, float density_5)
{
    return (F32_min(((F32_max(((F32_max((throughput_1.x), ((F32_max((throughput_1.y), (throughput_1.z)))))) / density_5), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_8)
{
    float2  _S1440 = drawPair(random_state_8, 11U);
    float _S1441 = 1.0f - 2.0f * _S1440.x;
    float _S1442 = (F32_sqrt(((F32_max((1.0f - _S1441 * _S1441), (0.0f))))));
    float _S1443 = 6.28318548202514648f * _S1440.y;
    return make_float3 (_S1442 * (F32_cos((_S1443))), _S1442 * (F32_sin((_S1443))), _S1441);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_12, uint random_state_9, float * pdf_5)
{
    bool _S1444 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1444)
    {
        *pdf_5 = 0.07957746833562851f;
        float3  _S1445 = isotropic_0(random_state_9);
        return _S1445;
    }
    float2  _S1446 = drawPair(random_state_9, 11U);
    float _S1447 = g_1 * g_1;
    float _S1448 = 2.0f * g_1;
    float _S1449 = (1.0f - _S1447) / (1.0f - g_1 + _S1448 * _S1446.x);
    float _S1450 = clamp_0((1.0f + _S1447 - _S1449 * _S1449) / _S1448, -1.0f, 1.0f);
    float _S1451 = (F32_sqrt(((F32_max((1.0f - _S1450 * _S1450), (0.0f))))));
    float _S1452 = 6.28318548202514648f * _S1446.y;
    float _S1453 = phaseHG_0(g_1, _S1450);
    *pdf_5 = _S1453;
    float3  _S1454 = tangentToWorld(make_float3 (_S1451 * (F32_cos((_S1452))), _S1450, _S1451 * (F32_sin((_S1452)))), dir_12);
    float3  _S1455 = ((((_S1454)) * make_float3(rnorm3df(((_S1454)).x, ((_S1454)).y, ((_S1454)).z))));
    return _S1455;
}

__device__ uint counted(uint counts_4, uint kind_0)
{
    uint _S1456 = 1U << kind_0;
    uint _S1457 = extractBits_0(counts_4, kind_0, 5U);
    bool _S1458 = _S1457 < 31U;
    uint _S1459 = _slang_select(_S1458, _S1456,0U);
    return counts_4 + _S1459;
}

__device__ uint taken(uint counts_5, uint kind_1)
{
    uint _S1460 = counted(counts_5 & 3749574623U, kind_1);
    return _S1460 | (32U << kind_1);
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_1, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_2, float velvet_0, float3  toon_2, float dispersion_0, float coat_3, float coat_roughness_0, float coat_ior_0, float3  coat_tint_0, float3  coat_normal_0)
{
    BSDFMaterial _S1461;
    (&_S1461)->albedo = albedo_1;
    (&_S1461)->emissive = emissive_1;
    (&_S1461)->roughness = roughness_0;
    (&_S1461)->metallic = metallic_0;
    (&_S1461)->transmission = transmission_0;
    (&_S1461)->ior = ior_1;
    (&_S1461)->absorption = absorption_0;
    (&_S1461)->specular_tint = specular_tint_0;
    (&_S1461)->specular_level = specular_level_0;
    (&_S1461)->translucent = translucent_0;
    (&_S1461)->sheen = sheen_2;
    (&_S1461)->sheen_roughness = sheen_roughness_0;
    (&_S1461)->anisotropy = anisotropy_0;
    (&_S1461)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1461)->tangent = tangent_2;
    (&_S1461)->velvet = velvet_0;
    (&_S1461)->toon = toon_2;
    (&_S1461)->dispersion = dispersion_0;
    (&_S1461)->coat = coat_3;
    (&_S1461)->coat_roughness = coat_roughness_0;
    (&_S1461)->coat_ior = coat_ior_0;
    (&_S1461)->coat_tint = coat_tint_0;
    (&_S1461)->coat_normal = coat_normal_0;
    return _S1461;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1462;
    (&_S1462)->scatter = scatter_1;
    (&_S1462)->extinction = extinction_1;
    (&_S1462)->g = g_2;
    return _S1462;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_5, float3  geometry_n_3, float geometry_offset_2, BSDFMaterial * material_18, bool skip_0, uint random_state_10, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0, uint closure_offset_0, uint closure_count_0)
{
    FKSurface _S1463;
    (&_S1463)->smooth_n = smooth_n_5;
    (&_S1463)->geometry_n = geometry_n_3;
    (&_S1463)->geometry_offset = geometry_offset_2;
    (&_S1463)->material = *material_18;
    (&_S1463)->skip = skip_0;
    (&_S1463)->random_state = random_state_10;
    (&_S1463)->coverage = coverage_0;
    (&_S1463)->encloses = encloses_0;
    (&_S1463)->volume = *volume_0;
    (&_S1463)->fills = fills_0;
    (&_S1463)->hair = hair_0;
    (&_S1463)->closure_offset = closure_offset_0;
    (&_S1463)->closure_count = closure_count_0;
    return _S1463;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_5, float u_1)
{
    float _S1464 = surface_5->coverage;
    bool _S1465 = u_1 < _S1464;
    if(_S1465)
    {
        return *surface_5;
    }
    float3  _S1466 = make_float3 (0.0f);
    float3  _S1467 = make_float3 (1.0f);
    BSDFMaterial _S1468 = Material_x24init_0(_S1466, _S1466, 0.0f, 0.0f, 0.0f, 0.0f, _S1466, _S1467, 1.0f, _S1466, _S1466, 0.5f, 0.0f, 0.0f, _S1466, 0.0f, _S1466, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1467, _S1466);
    BSDFMaterial material_19 = _S1468;
    (&material_19)->albedo = _S1467;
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
    bool _S1469 = transmission_1 > 0.0f;
    bool _S1470;
    if(_S1469)
    {
        _S1470 = true;
    }
    else
    {
        _S1470 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1471 = _slang_select(_S1470, 1.0f,-1.0f);
    return _S1471;
}

static __device__ bool arrivesBehind_0(float3  dir_13, float3  n_11)
{
    return (dot_0(dir_13, n_11)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_6, float3  dir_14)
{
    float3  _S1472 = surface_6->geometry_n;
    float _S1473 = facingSign((&surface_6->material)->transmission, surface_6->geometry_n, dir_14);
    FKSurface faced_0 = *surface_6;
    float3  _S1474 = surface_6->smooth_n * make_float3 (_S1473);
    (&faced_0)->smooth_n = _S1474;
    float3  _S1475 = _S1472 * make_float3 (_S1473);
    (&faced_0)->geometry_n = _S1475;
    return faced_0;
}

static __device__ float3  log_0(float3  x_27)
{
    float3  result_16;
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
        *_slang_vector_get_element_ptr(&result_16, i_29) = (F32_log((_slang_vector_get_element(x_27, i_29))));
        i_29 = i_29 + int(1);
    }
    return result_16;
}

__device__ float3  beerLambert(float distance_3, float3  absorption_1)
{
    float3  _S1476 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_3) * log_0(_S1476));
}

__device__ bool dispersive(BSDFMaterial material_20)
{
    bool _S1477 = (material_20.dispersion) > 0.0f;
    bool _S1478;
    if(_S1477)
    {
        _S1478 = (material_20.ior) != 1.0f;
    }
    else
    {
        _S1478 = false;
    }
    return _S1478;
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
        uint _S1479 = (low_1 + high_1 + 1U) / 2U;
        bool _S1480 = (WAVELENGTH_CDF_0[_S1479]) <= u_2;
        if(_S1480)
        {
            low_1 = _S1479;
        }
        else
        {
            uint _S1481 = _S1479 - 1U;
            high_1 = _S1481;
        }
    }
    uint _S1482 = low_1;
    float _S1483 = WAVELENGTH_CDF_0[low_1 + 1U] - WAVELENGTH_CDF_0[low_1];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_1) + (u_2 - WAVELENGTH_CDF_0[_S1482]) / _S1483), _S1483 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_7)
{
    float _S1484 = clamp_0((wavelength_7 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1485 = (U32_min((uint(_S1484)), (79U)));
    uint _S1486 = 3U * _S1485;
    float3  _S1487 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1486], WAVELENGTH_WEIGHTS_0[_S1486 + 1U], WAVELENGTH_WEIGHTS_0[_S1486 + 2U]);
    float3  _S1488 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1486 + 3U], WAVELENGTH_WEIGHTS_0[_S1486 + 4U], WAVELENGTH_WEIGHTS_0[_S1486 + 5U]);
    return _S1487 + (_S1488 - _S1487) * make_float3 (_S1484 - float(_S1485));
}

__device__ float blurOf(float filter_1, float min_pdf_1)
{
    float _S1489 = (F32_sqrt(((F32_sqrt((1.0f - filter_1 * min_pdf_1))) * 0.5f)));
    bool _S1490 = blurs(filter_1, min_pdf_1);
    float _S1491 = _slang_select(_S1490, _S1489,0.0f);
    return _S1491;
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_21)
{
    float _S1492 = rgb_to_greyscale(material_21->translucent);
    return _S1492 > 0.0f;
}

__device__ float dispersedIor(float ior_2, float dispersion_1, float wavelength_8)
{
    bool _S1493 = !(dispersion_1 > 0.0f);
    if(_S1493)
    {
        return ior_2;
    }
    float _S1494 = (ior_2 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    return ior_2 + _S1494 * (1.0f / (wavelength_8 * wavelength_8) - 2.89662933349609375f);
}

__device__ float2  vertexEta(BSDFMaterial material_22, float n_dot_v_0)
{
    bool _S1495 = n_dot_v_0 < 0.0f;
    float _S1496 = _slang_select(_S1495, material_22.ior,1.0f);
    float _S1497 = _slang_select(_S1495, 1.0f,material_22.ior);
    return make_float2 (_S1496, _S1497);
}

__device__ float2  wavelengthEta(BSDFMaterial material_23, float n_dot_v_1, float wavelength_9)
{
    BSDFMaterial refractive_0 = material_23;
    bool _S1498 = wavelength_9 > 0.0f;
    if(_S1498)
    {
        float _S1499 = dispersedIor(material_23.ior, material_23.dispersion, wavelength_9);
        (&refractive_0)->ior = _S1499;
    }
    float2  _S1500 = vertexEta(refractive_0, n_dot_v_1);
    return _S1500;
}

__device__ bool neeDecision(BSDFMaterial material_24, float n_dot_v_2, float eta_i_6, float eta_o_5)
{
    float _S1501 = fresnel((F32_abs((n_dot_v_2))), eta_i_6, eta_o_5);
    float3  _S1502 = mix_0(make_float3 (_S1501), material_24.albedo, material_24.metallic);
    float _S1503 = rgb_to_greyscale(_S1502);
    float _S1504 = (F32_max(((1.0f - _S1503) * (1.0f - material_24.metallic) * (1.0f - material_24.transmission)), (0.0f)));
    bool _S1505 = _S1504 > 0.03999999910593033f;
    bool _S1506;
    if(_S1505)
    {
        _S1506 = true;
    }
    else
    {
        _S1506 = (material_24.roughness) > 0.10000000149011612f;
    }
    return _S1506;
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
            BSDFMaterial _S1507 = (fkClosureMaterial((offset_3), (k_5)));
            BSDFMaterial _S1508 = pathMaterial(_S1507, wavelength_10);
            BSDFMaterial _S1509 = blurred(_S1508, blur_3);
            bool _S1510 = neeDecision(_S1509, n_dot_v_3, eta_i_7, eta_o_6);
            nee_0 = _S1510;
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
    MediumSides _S1511;
    (&_S1511)->behind = *behind_1;
    (&_S1511)->front = *front_0;
    (&_S1511)->fillings = fillings_1;
    (&_S1511)->face = face_1;
    return _S1511;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_7, FKMedium * medium_0, uint filling_0, float3  dir_15, FKMedium * outside_0)
{
    float3  _S1512 = surface_7->geometry_n;
    MediumSides _S1513 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_7->geometry_n);
    MediumSides sides_0 = _S1513;
    bool _S1514 = surface_7->encloses;
    if(_S1514)
    {
        (&sides_0)->behind = surface_7->volume;
        *&((&(&sides_0)->fillings)->x) = surface_7->fills;
        bool _S1515 = (dot_0(dir_15, _S1512)) > 0.0f;
        if(_S1515)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_8, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_16, uint depth_4, uint lobe_3, float length_3, float width_2, FKHit * own_3, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1516 = surface_8->geometry_n;
    ShadowContext _S1517 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_8->geometry_n, depth_4, lobe_3, true, length_3, width_2, own_3, fiber_1);
    bool _S1518 = surface_8->encloses;
    ShadowContext context_4;
    if(_S1518)
    {
        FKSurface faced_1 = *surface_8;
        float3  _S1519 = - _S1516;
        float3  _S1520 = _slang_select(turned_0, _S1519,_S1516);
        (&faced_1)->geometry_n = _S1520;
        FKMedium _S1521 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1522 = faced_1;
        FKMedium _S1523 = _S1521;
        MediumSides _S1524 = mediumSides_0(&_S1522, &_S1523, filling_1, dir_16, outside_1);
        ShadowContext _S1525 = ShadowContext_x24init_0(_S1524.behind.extinction, _S1524.front.extinction, _S1524.fillings, _S1516, depth_4, lobe_3, true, length_3, width_2, own_3, fiber_1);
        if(turned_0)
        {
            uint2  _S1526 = _S1524.fillings;
            ShadowContext _S1527 = ShadowContext_x24init_0(_S1524.front.extinction, _S1524.behind.extinction, uint2 {_S1526.y, _S1526.x}, _S1516, depth_4, lobe_3, true, length_3, width_2, own_3, fiber_1);
            context_4 = _S1527;
        }
        else
        {
            context_4 = _S1525;
        }
    }
    else
    {
        context_4 = _S1517;
    }
    return context_4;
}

__device__ __noinline__ float3  closuresBSDF(float3  in_dir_8, float3  out_dir_2, float3  n_12, uint offset_4, uint count_7, float wavelength_11, float blur_4, uint mask_4, float eta_i_8, float eta_o_7, bool refracted_6, uint random_state_11, float * density_6)
{
    float3  _S1528;
    uint i_30;
    FixedArray<float3 , 6>  terms_4;
    FixedArray<float, 6>  pdfs_5;
    for(;;)
    {
        float3  _S1529 = make_float3 (0.0f);
        _S1528 = _S1529;
        FixedArray<float3 , 6>  _S1530 = { { _S1529, _S1529, _S1529, _S1529, _S1529, _S1529 } };
        terms_4[int(0)] = _S1529;
        terms_4[int(1)] = _S1529;
        terms_4[int(2)] = _S1529;
        terms_4[int(3)] = _S1529;
        terms_4[int(4)] = _S1529;
        terms_4[int(5)] = _S1529;
        FixedArray<float, 6>  _S1531 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S1532 = (fkClosureWeight((offset_4), (k_7)));
            float total_3 = total_2 + _S1532;
            uint k_8 = k_7 + 1U;
            k_7 = k_8;
            total_2 = total_3;
        }
        bool _S1533 = !(total_2 > 0.0f);
        if(_S1533)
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
            BSDFMaterial _S1534 = (fkClosureMaterial((offset_4), (k_7)));
            BSDFMaterial _S1535 = pathMaterial(_S1534, wavelength_11);
            BSDFMaterial _S1536 = blurred(_S1535, blur_4);
            Facets _S1537 = drawFacets(in_dir_8, n_12, _S1536, random_state_11);
            FixedArray<float3 , 6>  throughputs_2;
            FixedArray<float, 6>  lp_1;
            BSDF(in_dir_8, out_dir_2, n_12, _S1536, eta_i_8, eta_o_7, refracted_6, _S1537, &throughputs_2, &lp_1);
            float _S1538 = (fkClosureWeight((offset_4), (k_7)));
            uint _S1539 = droppedLobes(mask_4, _S1536);
            i_30 = 0U;
            for(;;)
            {
                if(i_30 < 6U)
                {
                }
                else
                {
                    break;
                }
                bool _S1540 = (lp_1[i_30]) > 0.0f;
                if(_S1540)
                {
                    float3  _S1541 = make_float3 (_S1538) * throughputs_2[i_30] * make_float3 (lp_1[i_30]);
                    bool _S1542 = ((_S1539 >> i_30) & 1U) == 1U;
                    float3  _S1543 = _slang_select(_S1542, _S1529,_S1541);
                    float3  _S1544 = terms_4[i_30] + _S1543;
                    terms_4[i_30] = _S1544;
                    float _S1545 = _S1538 / total_2 * lp_1[i_30];
                    float _S1546 = pdfs_5[i_30] + _S1545;
                    pdfs_5[i_30] = _S1546;
                    float _S1547 = *density_6 + _S1545;
                    *density_6 = _S1547;
                }
                else
                {
                }
                uint i_31 = i_30 + 1U;
                i_30 = i_31;
            }
            uint k_9 = k_7 + 1U;
            k_7 = k_9;
        }
        break;
    }
    i_30 = 0U;
    float3  f_9 = _S1528;
    for(;;)
    {
        if(i_30 < 6U)
        {
        }
        else
        {
            break;
        }
        float3  f_10 = f_9 + terms_4[i_30];
        uint i_32 = i_30 + 1U;
        i_30 = i_32;
        f_9 = f_10;
    }
    return f_9;
}

static __device__ float3  closuresLight_0(float3  in_dir_9, TreeSample * light_2, FKSurface * surface_9, float wavelength_12, float blur_5, uint mask_5, float2  eta_3, bool competing_4)
{
    float3  _S1548 = light_2->dir;
    bool _S1549 = (dot_0(surface_9->geometry_n, - in_dir_9) * dot_0(surface_9->geometry_n, light_2->dir)) <= 0.0f;
    float density_7;
    float3  _S1550 = closuresBSDF(in_dir_9, _S1548, surface_9->smooth_n, surface_9->closure_offset, surface_9->closure_count, wavelength_12, blur_5, mask_5, eta_3.x, eta_3.y, _S1549, surface_9->random_state, &density_7);
    bool _S1551;
    if(competing_4)
    {
        _S1551 = (light_2->density) != 0.0f;
    }
    else
    {
        _S1551 = false;
    }
    float3  _S1552 = _S1550 * light_2->radiance;
    float _S1553 = light_2->density * light_2->density;
    float _S1554 = _S1553 / (_S1553 + density_7 * density_7);
    float _S1555 = _slang_select(_S1551, _S1554,1.0f);
    return _S1552 * make_float3 (_S1555);
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_10, TreeSample * light_3, float3  smooth_n_6, float3  geometry_n_4, BSDFMaterial * material_25, float eta_i_9, float eta_o_8, bool competing_5, Facets * facets_3, uint mask_6)
{
    float3  _S1556 = light_3->dir;
    bool _S1557 = (dot_0(geometry_n_4, - in_dir_10) * dot_0(geometry_n_4, light_3->dir)) <= 0.0f;
    FixedArray<float3 , 6>  throughputs_3;
    FixedArray<float, 6>  pdfs_6;
    BSDF(in_dir_10, _S1556, smooth_n_6, *material_25, eta_i_9, eta_o_8, _S1557, *facets_3, &throughputs_3, &pdfs_6);
    bool _S1558;
    if(competing_5)
    {
        _S1558 = (light_3->density) != 0.0f;
    }
    else
    {
        _S1558 = false;
    }
    float3  _S1559 = make_float3 (0.0f);
    uint _S1560 = droppedLobes(mask_6, *material_25);
    uint i_33 = 0U;
    float3  f_11 = _S1559;
    for(;;)
    {
        if(i_33 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1561 = (pdfs_6[i_33]) > 0.0f;
        bool _S1562;
        if(_S1561)
        {
            _S1562 = ((_S1560 >> i_33) & 1U) == 0U;
        }
        else
        {
            _S1562 = false;
        }
        if(_S1562)
        {
            float3  f_12;
            if(_S1558)
            {
                float _S1563 = light_3->density;
                float _S1564 = pdfs_6[i_33] / light_3->density;
                float3  f_13 = f_11 + throughputs_3[i_33] * make_float3 (pdfs_6[i_33]) / make_float3 (_S1563 * (1.0f + _S1564 * _S1564));
                f_12 = f_13;
            }
            else
            {
                float3  f_14 = f_11 + throughputs_3[i_33] * make_float3 (pdfs_6[i_33]);
                f_12 = f_14;
            }
            f_11 = f_12;
        }
        uint i_34 = i_33 + 1U;
        i_33 = i_34;
    }
    float3  _S1565 = f_11 * light_3->radiance;
    float3  _S1566 = _S1565 * make_float3 (light_3->density);
    float3  _S1567 = _slang_select(_S1558, _S1566,_S1565);
    return _S1567;
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_2, uint random_state_12, bool refracted_7, uint lobe_4, float pdf_6)
{
    SampleBSDF _S1568;
    (&_S1568)->unit_direction = unit_direction_1;
    (&_S1568)->throughput = throughput_2;
    (&_S1568)->random_state = random_state_12;
    (&_S1568)->refracted = refracted_7;
    (&_S1568)->lobe = lobe_4;
    (&_S1568)->pdf = pdf_6;
    return _S1568;
}

struct ClosurePick_0
{
    BSDFMaterial material_26;
    Facets facets_4;
    float total_4;
};

static __device__ ClosurePick_0 ClosurePick_x24init_0(BSDFMaterial * material_27, Facets * facets_5, float total_5)
{
    ClosurePick_0 _S1569;
    (&_S1569)->material_26 = *material_27;
    (&_S1569)->facets_4 = *facets_5;
    (&_S1569)->total_4 = total_5;
    return _S1569;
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
        float _S1570 = (fkClosureWeight((offset_5), (k_10)));
        float total_7 = total_6 + _S1570;
        uint k_11 = k_10 + 1U;
        k_10 = k_11;
        total_6 = total_7;
    }
    float3  _S1571 = make_float3 (0.0f);
    float3  _S1572 = make_float3 (1.0f);
    Facets _S1573 = Facets_x24init_0(_S1571, _S1571);
    BSDFMaterial _S1574 = Material_x24init_0(_S1571, _S1571, 0.0f, 0.0f, 0.0f, 0.0f, _S1571, _S1572, 1.0f, _S1571, _S1571, 0.5f, 0.0f, 0.0f, _S1571, 0.0f, _S1571, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1572, _S1571);
    Facets _S1575 = _S1573;
    ClosurePick_0 _S1576 = ClosurePick_x24init_0(&_S1574, &_S1575, 0.0f);
    ClosurePick_0 picked_0 = _S1576;
    (&picked_0)->total_4 = total_6;
    bool _S1577 = !(total_6 > 0.0f);
    if(_S1577)
    {
        return picked_0;
    }
    Random _S1578 = draw(random_state_13, 2147483650U);
    float _S1579 = _S1578.value * total_6;
    uint pick_2 = 0U;
    float u_3 = _S1579;
    for(;;)
    {
        uint _S1580 = pick_2 + 1U;
        if(_S1580 < count_8)
        {
        }
        else
        {
            break;
        }
        float _S1581 = (fkClosureWeight((offset_5), (pick_2)));
        bool _S1582 = !(u_3 >= _S1581);
        if(_S1582)
        {
            break;
        }
        float u_4 = u_3 - _S1581;
        pick_2 = _S1580;
        u_3 = u_4;
    }
    BSDFMaterial _S1583 = (fkClosureMaterial((offset_5), (pick_2)));
    BSDFMaterial _S1584 = pathMaterial(_S1583, wavelength_13);
    BSDFMaterial _S1585 = blurred(_S1584, blur_6);
    (&picked_0)->material_26 = _S1585;
    Facets _S1586 = drawFacets(in_dir_11, smooth_n_7, (&picked_0)->material_26, random_state_13);
    (&picked_0)->facets_4 = _S1586;
    return picked_0;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_15, float3  n_i_11, float n_i_dot_v_3, BSDFMaterial material_28, Weights w_14, uint random_state_14)
{
    float2  _S1587 = drawPair(random_state_14, 3U);
    float _S1588 = _S1587.x;
    float _S1589 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1588 * _S1588))))));
    float _S1590 = 6.28318548202514648f * _S1587.y;
    float3  _S1591 = tangentToWorld(make_float3 (_S1589 * (F32_cos((_S1590))), _S1588, _S1589 * (F32_sin((_S1590)))), n_i_11);
    float3  _S1592 = _S1591 + v_15;
    float3  _S1593 = ((((_S1592)) * make_float3(rnorm3df(((_S1592)).x, ((_S1592)).y, ((_S1592)).z))));
    float3  _S1594 = sheenVelvetBSDF(_S1591, v_15, _S1593, n_i_11, material_28, w_14);
    float _S1595 = sheenVelvetPDF(_S1588, n_i_dot_v_3, w_14);
    return SampleBSDF_x24init_0(_S1591, _S1594, random_state_14, false, 4U, _S1595);
}

__device__ __forceinline__ SampleBSDF coatSample(float3  in_dir_12, float3  v_16, float3  coat_h_4, CoatFrame coat_frame_5, Weights w_15, uint random_state_15)
{
    float3  _S1596 = reflect_0(in_dir_12, coat_h_4);
    float3  _S1597 = ((((_S1596)) * make_float3(rnorm3df(((_S1596)).x, ((_S1596)).y, ((_S1596)).z))));
    float3  _S1598 = coatBSDF(w_15);
    float _S1599 = coatPDF(v_16, coat_h_4, coat_frame_5, w_15);
    return SampleBSDF_x24init_0(_S1597, _S1598, random_state_15, false, 5U, _S1599);
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1600 = (F32_sqrt((random_1_0)));
    float _S1601 = 6.28318548202514648f * random_2_0;
    float _S1602 = _S1600 * (F32_cos((_S1601)));
    float _S1603 = _S1600 * (F32_sin((_S1601)));
    float _S1604 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1602 * _S1602 - _S1603 * _S1603))))));
    return make_float3 (_S1602, _S1604, _S1603);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_5, float3  n_i_12, float n_i_dot_v_4, BSDFMaterial material_29, Weights w_16, uint random_state_16)
{
    float2  _S1605 = drawPair(random_state_16, 3U);
    float3  _S1606 = sampleCosWeightedHemisphere(_S1605.x, _S1605.y);
    bool _S1607 = u_5 < (w_16.p_diffuse * w_16.translucent_share);
    float _S1608 = _S1606.y;
    float _S1609 = - _S1608;
    float _S1610 = _slang_select(_S1607, _S1609,_S1608);
    float3  _S1611 = tangentToWorld(make_float3 (_S1606.x, _S1610, _S1606.z), n_i_12);
    float3  _S1612 = diffuseBSDF(_S1611, n_i_12, material_29, w_16);
    float _S1613 = diffusePDF(_S1610, n_i_dot_v_4, material_29, w_16);
    return SampleBSDF_x24init_0(_S1611, _S1612, random_state_16, _S1607, 0U, _S1613);
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_13, ToonProfile profile_3, Weights w_17, uint random_state_17)
{
    float2  _S1614 = drawPair(random_state_17, 3U);
    float _S1615 = _S1614.x * profile_3.norm / 6.28318548202514648f;
    float core_0;
    if(profile_3.glossy)
    {
        float _S1616 = (F32_acos((clamp_0(1.0f - _S1615, -1.0f, 1.0f))));
        core_0 = _S1616;
    }
    else
    {
        float _S1617 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1615)))), (1.0f))))));
        core_0 = _S1617;
    }
    float _S1618 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1619 = core_0 < (profile_3.a);
    float _S1620 = _slang_select(_S1619, core_0,_S1618);
    float t_11 = _S1620;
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
        float _S1621 = toonP(t_11, profile_3.a, profile_3.s);
        float _S1622 = _S1621 * (F32_sin((t_11)));
        float _S1623 = (F32_cos((t_11)));
        float _S1624 = _slang_select(profile_3.glossy, 1.0f,_S1623);
        float _S1625 = _S1622 * _S1624;
        float _S1626 = toonIntegral(t_11, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1627 = (_S1626 - _S1615) / _S1625;
        bool _S1628 = _S1625 > 0.0f;
        float _S1629 = _slang_select(_S1628, _S1627,0.0f);
        float _S1630 = clamp_0(t_11 - _S1629, 0.0f, profile_3.b);
        int k_13 = k_12 + int(1);
        t_11 = _S1630;
        k_12 = k_13;
    }
    float _S1631 = 6.28318548202514648f * _S1614.y;
    float _S1632 = (F32_sin((t_11)));
    float3  _S1633 = tangentToWorld(make_float3 (_S1632 * (F32_cos((_S1631))), (F32_cos((t_11))), _S1632 * (F32_sin((_S1631)))), profile_3.axis);
    float3  _S1634 = toonBSDF(_S1633, n_i_13, profile_3, w_17);
    bool _S1635 = (dot_0(n_i_13, _S1633)) < 0.0f;
    float _S1636 = toonPDF(_S1633, n_i_13, profile_3, w_17);
    return SampleBSDF_x24init_0(_S1633, _S1634, random_state_17, _S1635, 6U, _S1636);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_2, float3  n_i_14, float alpha_7, AnisotropicFrame frame_5, BSDFMaterial material_30, Weights w_18, float pdf_h_2, float eta_i_10, float eta_o_9, uint random_state_18)
{
    float _S1637 = maskingG1(w_18.refracted, n_i_14, -1.0f, alpha_7, frame_5);
    float3  _S1638 = refractBSDF(_S1637, material_30, w_18);
    float _S1639 = refractPDF(dot_0(w_18.refracted, ggx_n_2), pdf_h_2, w_18, eta_i_10, eta_o_9);
    return SampleBSDF_x24init_0(w_18.refracted, _S1638, random_state_18, true, 1U, _S1639);
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_13, float3  ggx_n_3, float3  n_i_15, float alpha_8, AnisotropicFrame frame_6, Weights w_19, float pdf_h_3, uint random_state_19)
{
    float3  _S1640 = reflect_0(in_dir_13, ggx_n_3);
    float3  _S1641 = ((((_S1640)) * make_float3(rnorm3df(((_S1640)).x, ((_S1640)).y, ((_S1640)).z))));
    float _S1642 = maskingG1(_S1641, n_i_15, 1.0f, alpha_8, frame_6);
    float3  _S1643 = reflectBSDF(_S1642, w_19);
    float _S1644 = reflectPDF(pdf_h_3, w_19);
    return SampleBSDF_x24init_0(_S1641, _S1643, random_state_19, false, 2U, _S1644);
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_14, float3  n_13, BSDFMaterial material_31, float eta_i_11, float eta_o_10, Facets facets_6, uint random_init_0, float2  screen_space_0)
{
    float3  _S1645 = negate_0(in_dir_14);
    float _S1646 = dot_0(n_13, _S1645);
    float _S1647 = sign_0(_S1646);
    float3  n_i_16 = n_13 * make_float3 (_S1647);
    float _S1648 = (F32_abs((_S1646)));
    float _S1649 = material_31.roughness;
    float _S1650 = _S1649 * _S1649;
    AnisotropicFrame _S1651 = anisotropicFrame(material_31, n_i_16);
    SheenProfile _S1652 = sheenProfile(_S1645, n_i_16, material_31);
    CoatFrame _S1653 = coatFrame(material_31, n_i_16);
    float3  _S1654 = coatSeries(_S1653, material_31);
    Weights _S1655 = lobeWeights(in_dir_14, _S1645, n_i_16, facets_6.h, facets_6.coat_h, facets_6.h, facets_6.coat_h, _S1651, _S1652, _S1653, _S1654, material_31, eta_i_11, eta_o_10);
    Random _S1656 = draw(random_init_0, 2U);
    bool _S1657 = (_S1656.value) < (_S1655.p_sheen_velvet);
    if(_S1657)
    {
        SampleBSDF _S1658 = sheenVelvetSample(_S1645, n_i_16, _S1648, material_31, _S1655, _S1656.state);
        return _S1658;
    }
    float _S1659 = _S1656.value - _S1655.p_sheen_velvet;
    bool _S1660 = _S1659 < (_S1655.p_coat);
    if(_S1660)
    {
        SampleBSDF _S1661 = coatSample(in_dir_14, _S1645, facets_6.coat_h, _S1653, _S1655, _S1656.state);
        return _S1661;
    }
    float _S1662 = _S1659 - _S1655.p_coat;
    bool _S1663 = _S1662 < (_S1655.p_diffuse);
    if(_S1663)
    {
        SampleBSDF _S1664 = diffuseSample(_S1662, n_i_16, _S1648, material_31, _S1655, _S1656.state);
        return _S1664;
    }
    bool _S1665 = _S1662 < (_S1655.p_diffuse + _S1655.p_toon);
    if(_S1665)
    {
        ToonProfile _S1666 = toonProfile(_S1645, n_i_16, material_31);
        SampleBSDF _S1667 = toonSample(n_i_16, _S1666, _S1655, _S1656.state);
        return _S1667;
    }
    float _S1668 = vndfPDF(_S1645, facets_6.h, n_i_16, _S1648, _S1650, _S1651, _S1655.v_dot_h);
    bool _S1669 = (_S1662 - _S1655.p_toon) < (_S1655.p_diffuse + _S1655.p_refract);
    if(_S1669)
    {
        SampleBSDF _S1670 = refractSample(facets_6.h, n_i_16, _S1650, _S1651, material_31, _S1655, _S1668, eta_i_11, eta_o_10, _S1656.state);
        return _S1670;
    }
    SampleBSDF _S1671 = reflectSample(in_dir_14, facets_6.h, n_i_16, _S1650, _S1651, _S1655, _S1668, _S1656.state);
    return _S1671;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_15, float3  out_dir_3, float3  n_14, float eta_i_12, float eta_o_11)
{
    float3  _S1672 = negate_0(in_dir_15);
    float3  _S1673 = negate_0(make_float3 (eta_i_12) * _S1672 + make_float3 (eta_o_11) * out_dir_3);
    float3  _S1674 = ((((_S1673)) * make_float3(rnorm3df(((_S1673)).x, ((_S1673)).y, ((_S1673)).z))));
    float _S1675 = sign_0(dot_0(n_14, _S1672));
    float _S1676 = sign_0(dot_0(_S1673, n_14 * make_float3 (_S1675)));
    return _S1674 * make_float3 (_S1676);
}

static __device__ __noinline__ float closuresDensity_0(float3  in_dir_16, float3  out_dir_4, float3  n_15, uint offset_6, uint count_9, float wavelength_14, float blur_7, float eta_i_13, float eta_o_12, bool refracted_8, uint random_state_20)
{
    float density_8;
    FixedArray<float3 , 6>  terms_5;
    FixedArray<float, 6>  pdfs_7;
    for(;;)
    {
        float3  _S1677 = make_float3 (0.0f);
        FixedArray<float3 , 6>  _S1678 = { { _S1677, _S1677, _S1677, _S1677, _S1677, _S1677 } };
        terms_5[int(0)] = _S1677;
        terms_5[int(1)] = _S1677;
        terms_5[int(2)] = _S1677;
        terms_5[int(3)] = _S1677;
        terms_5[int(4)] = _S1677;
        terms_5[int(5)] = _S1677;
        FixedArray<float, 6>  _S1679 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S1680 = (fkClosureWeight((offset_6), (k_14)));
            float total_9 = total_8 + _S1680;
            uint k_15 = k_14 + 1U;
            k_14 = k_15;
            total_8 = total_9;
        }
        bool _S1681 = !(total_8 > 0.0f);
        if(_S1681)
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
            BSDFMaterial _S1682 = (fkClosureMaterial((offset_6), (k_14)));
            BSDFMaterial _S1683 = pathMaterial(_S1682, wavelength_14);
            BSDFMaterial _S1684 = blurred(_S1683, blur_7);
            Facets _S1685 = drawFacets(in_dir_16, n_15, _S1684, random_state_20);
            FixedArray<float3 , 6>  throughputs_4;
            FixedArray<float, 6>  lp_2;
            BSDF(in_dir_16, out_dir_4, n_15, _S1684, eta_i_13, eta_o_12, refracted_8, _S1685, &throughputs_4, &lp_2);
            float _S1686 = (fkClosureWeight((offset_6), (k_14)));
            uint _S1687 = droppedLobes(0U, _S1684);
            uint i_35 = 0U;
            density_8 = density_9;
            for(;;)
            {
                if(i_35 < 6U)
                {
                }
                else
                {
                    break;
                }
                bool _S1688 = (lp_2[i_35]) > 0.0f;
                if(_S1688)
                {
                    float3  _S1689 = make_float3 (_S1686) * throughputs_4[i_35] * make_float3 (lp_2[i_35]);
                    bool _S1690 = ((_S1687 >> i_35) & 1U) == 1U;
                    float3  _S1691 = _slang_select(_S1690, _S1677,_S1689);
                    float3  _S1692 = terms_5[i_35] + _S1691;
                    terms_5[i_35] = _S1692;
                    float _S1693 = _S1686 / total_8 * lp_2[i_35];
                    float _S1694 = pdfs_7[i_35] + _S1693;
                    pdfs_7[i_35] = _S1694;
                    float density_10 = density_8 + _S1693;
                    density_8 = density_10;
                }
                else
                {
                }
                uint i_36 = i_35 + 1U;
                i_35 = i_36;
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
    uint _S1695 = insertBits_0(suffix_0, 0U, 24U, 5U);
    uint _S1696 = (limits_1 | 545392672U) - (counts_6 & 3749574623U) - _S1695;
    uint _S1697 = extractBits_0(counts_6, 24U, 5U);
    uint _S1698 = extractBits_0(suffix_0, 24U, 5U);
    bool _S1699 = _S1697 == _S1698;
    bool _S1700;
    if(_S1699)
    {
        _S1700 = (_S1696 & 545392672U) == 545392672U;
    }
    else
    {
        _S1700 = false;
    }
    return _S1700;
}

__device__ uint bounceKind(uint lobe_5, bool through_3)
{
    bool _S1701 = lobe_5 == 0U;
    bool _S1702;
    if(_S1701)
    {
        _S1702 = true;
    }
    else
    {
        _S1702 = lobe_5 == 4U;
    }
    if(_S1702)
    {
        _S1702 = true;
    }
    else
    {
        _S1702 = lobe_5 == 6U;
    }
    uint _S1703 = _slang_select(_S1702, 0U,6U);
    bool _S1704 = lobe_5 == 1U;
    if(_S1704)
    {
        _S1702 = true;
    }
    else
    {
        _S1702 = through_3;
    }
    uint _S1705 = _slang_select(_S1702, 12U,_S1703);
    return _S1705;
}

static __device__ bool boundsVolume_0(FKSurface * surface_10)
{
    return surface_10->encloses;
}

static __device__ Shift walk_0(Domain * dom_8, Reservoir * r_11, bool replay_2, float scale_4, Selection * sel_8)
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
    bool _S1706;
    bool _S1707;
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
    int _S1708;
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
    float3  _S1709 = make_float3 (0.0f);
    Shift _S1710 = Shift_x24init_0(_S1709, 0.0f);
    uint _S1711 = r_11->path;
    uint _S1712 = extractBits_0(r_11->path, 0U, 5U);
    uint _S1713 = extractBits_0(_S1711, 5U, 5U);
    uint _S1714 = extractBits_0(_S1711, 10U, 2U);
    uint _S1715 = extractBits_0(_S1711, 12U, 3U);
    uint _S1716 = _S1713 - 1U;
    bool _S1717 = _S1715 == 3U;
    uint _S1718 = _slang_select(_S1717, 1U,0U);
    uint _S1719 = _S1712 + _S1718;
    bool _S1720 = _S1714 == 0U;
    uint _S1721 = _slang_select(_S1720, _S1719,_S1716);
    FKHit _S1722 = (fcptReservoirHit((*r_11)));
    float3  _S1723 = dom_8->x0;
    float3  _S1724 = dom_8->x1 - dom_8->x0;
    float3  _S1725 = ((((_S1724)) * make_float3(rnorm3df(((_S1724)).x, ((_S1724)).y, ((_S1724)).z))));
    FKRay _S1726 = Ray_x24init_0(dom_8->x1, _S1725);
    FKRay ray_3 = _S1726;
    FKHit hit_4 = dom_8->hit;
    float3  scatter_in_0 = _S1709;
    float3  throughput_4 = make_float3 (1.0f);
    float3  weight_2 = throughput_4;
    float3  glowed_0 = _S1709;
    float3  extinction_in_0 = _S1709;
    float g_in_0 = 0.0f;
    uint filling_2 = 4294967295U;
    float _S1727 = dom_8->spread;
    float _S1728 = dom_8->width;
    float _S1729 = length_0(_S1724);
    NEEVertex _S1730 = NEEVertex_x24init_0(true, 0.0f, _S1709, _S1709, _S1709);
    NEEVertex nee_vertex_1 = _S1730;
    Vertex _S1731 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    Vertex prev_1 = _S1731;
    Reservoir _S1732 = (Reservoir{});
    Reservoir chain_1 = _S1732;
    uint _S1733 = r_11->seed;
    (&chain_1)->seed = r_11->seed;
    uint _S1734 = extractBits_0(_S1711, 24U, 8U);
    uint _S1735 = insertBits_0(0U, _S1734, 24U, 8U);
    (&chain_1)->path = _S1735;
    uint _S1736 = (fcptMaxBounces());
    bool _S1737 = !sel_8->sums;
    uint last_b_0;
    if(_S1737)
    {
        uint _S1738 = (U32_min((_S1736), (30U)));
        last_b_0 = _S1738;
    }
    else
    {
        last_b_0 = _S1736;
    }
    float _S1739 = (fcptFilterGlossy());
    float _S1740 = 1.0f / _S1739;
    float _S1741 = (fcptFilterGlossy());
    bool _S1742 = _S1741 > 0.0f;
    float _S1743 = _slang_select(_S1742, _S1740,4.294967296e+09f);
    uint _S1744 = (fcptCaustics());
    bool _S1745 = (_S1744 & 1U) != 0U;
    uint _S1746 = _slang_select(_S1745, 0U,36U);
    bool _S1747 = (_S1744 & 2U) != 0U;
    uint _S1748 = _slang_select(_S1747, 0U,2U);
    uint _S1749 = _S1746 | _S1748;
    uint _S1750 = (fcptBounceLimits());
    uint _S1751 = extractBits_0(_S1750, 24U, 5U);
    bool _S1752 = _S1751 > 0U;
    uint limits_2;
    if(_S1752)
    {
        uint limits_3 = _S1750 - 16777216U;
        limits_2 = limits_3;
    }
    else
    {
        limits_2 = _S1750;
    }
    (&ray_3)->origin = _S1723;
    (&hit_4)->distance = _S1729;
    FKMedium _S1753 = (fcptCameraMedium(((&ray_3)->unit_direction), ((&hit_4)->distance), (&filling_2)));
    uint _S1754 = filling_2;
    bool _S1755 = (fcptVaryingUsed());
    uint _S1756 = _slang_select(_S1755, _S1754,4294967295U);
    filling_2 = _S1756;
    scatter_in_0 = _S1753.scatter;
    extinction_in_0 = _S1753.extinction;
    g_in_0 = _S1753.g;
    Reservoir _S1757 = chain_1;
    uint _S1758 = filling_2;
    for(;;)
    {
        bool _S1759 = (fcptVaryingUsed());
        if(_S1759)
        {
            passed_0 = _S1758 != 4294967295U;
        }
        else
        {
            passed_0 = false;
        }
        if(passed_0)
        {
            float _S1760 = (fcptMajorant((_S1758)));
            bool _S1761 = _S1760 > 0.0f;
            collides_0 = _S1761;
        }
        else
        {
            bool _S1762 = any_1(scatter_in_0 > make_float3 (0.0f));
            collides_0 = _S1762;
        }
        if(replay_2)
        {
            turned_1 = 4294967295U == _S1721;
        }
        else
        {
            turned_1 = false;
        }
        if(turned_1)
        {
            turned_1 = _S1714 == 1U;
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
            ended_0 = _S1710;
            min_pdf_2 = 4.294967296e+09f;
            counts_7 = 0U;
            sky_pdf_1 = 0.0f;
            spread_1 = _S1727;
            width_3 = _S1728;
            density_11 = 1.0f;
            throughput_3 = throughput_4;
            b_7 = 4294967295U;
            passed_0 = true;
            break;
        }
        bool _S1763 = (&prev_1)->rough;
        if(_S1763)
        {
            turned_1 = !collides_0;
        }
        else
        {
            turned_1 = false;
        }
        (&prev_1)->rough = turned_1;
        uint _S1764 = stream(_S1733, 384U);
        uint tracking_0 = _S1764;
        weight_2 = throughput_4;
        glowed_0 = _S1709;
        b_7 = 4294967295U;
        spectral_weight_1 = throughput_4;
        density_11 = 1.0f;
        counts_7 = 0U;
        spread_1 = _S1727;
        width_3 = _S1728;
        min_pdf_2 = 4.294967296e+09f;
        sky_pdf_1 = 0.0f;
        for(;;)
        {
            if(((&hit_4)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S1708 = int(1);
                break;
            }
            float _S1765 = (&hit_4)->distance;
            if(passed_0)
            {
                float3  _S1766 = (&ray_3)->origin;
                float3  _S1767 = (&ray_3)->unit_direction;
                float _S1768 = (&hit_4)->distance;
                bool _S1769 = b_7 == 4294967295U;
                uint _S1770 = _slang_select(_S1769, 0U,b_7);
                uint _S1771 = (&prev_1)->lobe;
                uint _S1772 = _slang_select(_S1769, 3U,_S1771);
                float _S1773 = (fcptTrackMedium((_S1758), (_S1766), (_S1767), (_S1768), (&tracking_0), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1770), (_S1772), (_S1769)));
                wavelength_15 = _S1773;
            }
            else
            {
                if(collides_0)
                {
                    uint _S1774 = noiseAddress(_S1733, b_7);
                    Random _S1775 = draw(_S1774, 10U);
                    float _S1776 = 3.0f * _S1775.value;
                    uint _S1777 = (U32_min((uint(_S1776)), (2U)));
                    float _S1778 = - (F32_log((1.0f - (_S1776 - float(_S1777))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S1777);
                    wavelength_15 = _S1778;
                }
                else
                {
                    wavelength_15 = _S1765;
                }
            }
            bool _S1779 = !(wavelength_15 < ((&hit_4)->distance));
            if(_S1779)
            {
                _S1708 = int(1);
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
                float3  _S1780 = pathColor(spectral_weight_1 * glowed_0, throughput_4, 0.0f);
                float3  _S1781 = _S1780 / make_float3 (density_11);
                float3  _S1782 = sel_8->glow + _S1781;
                sel_8->glow = _S1782;
            }
            else
            {
            }
            glowed_0 = _S1709;
            uint b_9 = b_7 + 1U;
            bool _S1783 = b_9 > last_b_0;
            if(_S1783)
            {
                layered_0 = true;
            }
            else
            {
                bool _S1784 = withinLimits(counts_7, limits_2);
                layered_0 = !_S1784;
            }
            if(layered_0)
            {
                _S1708 = int(0);
                ended_0 = _S1710;
                wavelength_15 = spread_1;
                threshold_0 = width_3;
                throughput_3 = spectral_weight_1;
                layer_1 = b_9;
                break;
            }
            float3  _S1785 = (&ray_3)->origin + make_float3 (wavelength_15) * (&ray_3)->unit_direction;
            (&ray_3)->origin = _S1785;
            bool _S1786 = !passed_0;
            if(_S1786)
            {
                float3  _S1787 = flightWeight_0(scatter_in_0, extinction_in_0, wavelength_15, true);
                float3  _S1788 = spectral_weight_1 * _S1787;
                throughput_3 = _S1788;
            }
            else
            {
                float3  _S1789 = spectral_weight_1 * weight_2;
                throughput_3 = _S1789;
            }
            uint _S1790 = stream(_S1733, b_9 + 320U);
            tracking_0 = _S1790;
            weight_2 = throughput_4;
            float width_6 = width_3 + spread_1 * wavelength_15;
            float _S1791 = spread_1 + 3.14159274101257324f;
            bool _S1792 = !replay_2;
            if(_S1792)
            {
                diffused_0 = true;
            }
            else
            {
                bool _S1793 = b_9 == _S1721;
                if(_S1793)
                {
                    diffused_0 = _S1786;
                }
                else
                {
                    diffused_0 = false;
                }
            }
            if(diffused_0)
            {
                float3  _S1794 = (&ray_3)->origin;
                float3  _S1795 = (&ray_3)->unit_direction;
                float3  _S1796 = (&ray_3)->unit_direction;
                uint _S1797 = noiseAddress(_S1733, b_9);
                float3  _S1798 = extinction_in_0;
                float3  _S1799 = extinction_in_0;
                uint2  _S1800 = make_uint2 (_S1758);
                float3  _S1801 = (&ray_3)->unit_direction;
                uint _S1802 = arrivalLobe_0(b_9, (&prev_1)->lobe);
                FKHit _S1803 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1804 = _S1803;
                ShadowContext _S1805 = ShadowContext_x24init_0(_S1798, _S1799, _S1800, _S1801, b_9, _S1802, false, wavelength_15, width_6, &_S1804, false);
                ShadowContext _S1806 = _S1805;
                TreeSample _S1807 = sampleLightTree_0(_S1794, _S1795, _S1796, 0.0f, true, _S1797, &_S1806);
                float _S1808 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S1807.dir));
                bool _S1809 = b_9 < last_b_0;
                if(_S1809)
                {
                    viewed_0 = (_S1807.density) > 0.0f;
                }
                else
                {
                    viewed_0 = false;
                }
                float _S1810 = _slang_select(viewed_0, _S1808,0.0f);
                float3  _S1811 = throughput_3 * _S1807.radiance;
                float _S1812 = powerHeuristic(_S1807.density, _S1810);
                float3  _S1813 = pathColor(_S1811 * make_float3 (_S1808 * _S1812), throughput_4, 0.0f);
                chain_throughput_1 = _S1813;
            }
            else
            {
                chain_throughput_1 = _S1709;
            }
            if(replay_2)
            {
                viewed_0 = b_9 == _S1721;
            }
            else
            {
                viewed_0 = false;
            }
            if(viewed_0)
            {
                bool _S1814 = _S1714 == 2U;
                if(_S1814)
                {
                    float _S1815 = resamplingTarget(chain_throughput_1);
                    passed_0 = _S1815 > 0.0f;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    Shift _S1816 = Shift_x24init_0(chain_throughput_1, 1.0f);
                    _S1708 = int(0);
                    ended_0 = _S1816;
                    wavelength_15 = _S1791;
                    threshold_0 = width_6;
                    layer_1 = b_9;
                    break;
                }
                _S1708 = int(0);
                ended_0 = _S1710;
                wavelength_15 = _S1791;
                threshold_0 = width_6;
                layer_1 = b_9;
                break;
            }
            if(replay_2)
            {
                _S1706 = b_9 >= last_b_0;
            }
            else
            {
                _S1706 = false;
            }
            if(_S1706)
            {
                _S1708 = int(0);
                ended_0 = _S1710;
                wavelength_15 = _S1791;
                threshold_0 = width_6;
                layer_1 = b_9;
                break;
            }
            if(_S1792)
            {
                Reservoir candidate_4 = _S1757;
                uint _S1817 = extractBits_0(_S1757.path, 24U, 8U);
                uint _S1818 = insertBits_0(0U, _S1817, 24U, 8U);
                uint _S1819 = extractBits_0(_S1757.path, 10U, 2U);
                bool _S1820 = _S1819 == 1U;
                if(_S1820)
                {
                    float3  _S1821 = safeDivide(chain_throughput_1, _S1709);
                    (&candidate_4)->radiance = _S1821;
                    bool _S1822 = blurs(_S1743, min_pdf_2);
                    uint _S1823 = suffixBounces(counts_7, _S1757.bounces, false, _S1822);
                    (&candidate_4)->bounces = _S1823;
                }
                else
                {
                    uint _S1824 = insertBits_0(_S1818, b_9 + 1U, 5U, 5U);
                    uint _S1825 = insertBits_0(_S1824, 2U, 10U, 2U);
                    (&candidate_4)->path = _S1825;
                }
                Reservoir _S1826 = withEnd(candidate_4, 0U, b_9, chain_throughput_1, counts_7);
                offer(sel_8, _S1826, chain_throughput_1 * make_float3 (scale_4) / make_float3 (density_11));
                float _S1827 = survivalProbability(abs_0(throughput_3), density_11);
                bool _S1828 = b_9 >= last_b_0;
                if(_S1828)
                {
                    _S1707 = true;
                }
                else
                {
                    bool _S1829 = _S1827 < 1.0f;
                    if(_S1829)
                    {
                        uint _S1830 = noiseAddress(_S1733, b_9);
                        Random _S1831 = draw(_S1830, 8U);
                        _S1707 = _S1827 < (_S1831.value);
                    }
                    else
                    {
                        _S1707 = false;
                    }
                }
                if(_S1707)
                {
                    _S1708 = int(0);
                    ended_0 = _S1710;
                    wavelength_15 = _S1791;
                    threshold_0 = width_6;
                    layer_1 = b_9;
                    break;
                }
                float _S1832 = density_11 * _S1827;
                density_11 = _S1832;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S1833 = noiseAddress(_S1733, b_9);
            float3  _S1834 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S1833, &phase_pdf_0);
            (&ray_3)->unit_direction = _S1834;
            uint _S1835 = taken(counts_7, 18U);
            float _S1836 = (F32_min((min_pdf_2), (phase_pdf_0)));
            NEEVertex _S1837 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_3)->origin, _S1709, (&ray_3)->origin);
            nee_vertex_1 = _S1837;
            Vertex _S1838 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_1 = _S1838;
            float _S1839 = (&prev_1)->pdf;
            FKRay _S1840 = ray_3;
            FKHit _S1841 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S1842 = (fcptTraverseInstanceBVH((_S1840), (true), (4.294967296e+09f), (false), (_S1841), (false)));
            hit_4 = _S1842;
            b_7 = b_9;
            spectral_weight_1 = throughput_3;
            counts_7 = _S1835;
            spread_1 = _S1791;
            width_3 = width_6;
            min_pdf_2 = _S1836;
            sky_pdf_1 = _S1839;
        }
        if(_S1708 != int(1))
        {
            spread_1 = wavelength_15;
            width_3 = threshold_0;
            b_7 = layer_1;
            passed_0 = true;
            break;
        }
        ended_0 = _S1710;
        throughput_3 = spectral_weight_1;
        passed_0 = false;
        break;
    }
    if(passed_0)
    {
        return ended_0;
    }
    bool _S1843 = b_7 == 4294967295U;
    bool _S1844 = ((&hit_4)->instance_index) == 4294967295U;
    if(_S1844)
    {
        bool _S1845 = blurs(_S1743, min_pdf_2);
        Reservoir _S1846 = chain_1;
        FKRay _S1847 = ray_3;
        Vertex _S1848 = prev_1;
        NEEVertex _S1849 = nee_vertex_1;
        Shift _S1850 = escape_0(r_11, replay_2, _S1721, _S1714, _S1712, _S1715, scale_4, _S1735, &_S1846, _S1709, b_7, &_S1847, throughput_3, density_11, &_S1848, &_S1849, sky_pdf_1, throughput_4, 0.0f, counts_7, _S1845, sel_8);
        return _S1850;
    }
    FKHit _S1851 = hit_4;
    uint _S1852 = filling_2;
    float3  _S1853 = scatter_in_0;
    float3  _S1854 = extinction_in_0;
    float3  _S1855 = weight_2;
    float3  _S1856 = glowed_0;
    float3  _S1857 = (&ray_3)->origin + make_float3 (_S1851.distance) * (&ray_3)->unit_direction;
    (&ray_3)->origin = _S1857;
    bool _S1858 = (fcptVaryingUsed());
    if(_S1858)
    {
        passed_0 = _S1852 != 4294967295U;
    }
    else
    {
        passed_0 = false;
    }
    if(passed_0)
    {
        bool _S1859 = !replay_2;
        if(_S1859)
        {
            float3  _S1860 = pathColor(throughput_3 * _S1856, throughput_4, 0.0f);
            float3  _S1861 = _S1860 / make_float3 (density_11);
            float3  _S1862 = sel_8->glow + _S1861;
            sel_8->glow = _S1862;
        }
        else
        {
        }
        float3  _S1863 = throughput_3 * _S1855;
        throughput_3 = _S1863;
    }
    else
    {
        bool _S1864 = any_1(_S1854 > _S1709);
        if(_S1864)
        {
            float3  _S1865 = flightWeight_0(_S1853, _S1854, _S1851.distance, false);
            float3  _S1866 = throughput_3 * _S1865;
            throughput_3 = _S1866;
        }
        else
        {
        }
    }
    float width_7 = width_3 + spread_1 * _S1851.distance;
    float2  _S1867 = dom_8->raster;
    uint _S1868 = b_7 + 1U;
    float2  raster_1 = _S1867;
    b_7 = _S1868;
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
    chain_throughput_1 = _S1709;
    float3  reconnection_0 = _S1709;
    viewed_0 = _S1843;
    for(;;)
    {
        float2  _S1869 = make_float2 (-1.0f);
        bool _S1870 = (fcptLampsUsed());
        if(_S1870)
        {
            collides_0 = ((&hit_4)->is_point_light) == 1U;
        }
        else
        {
            collides_0 = false;
        }
        if(replay_2)
        {
            _S1706 = b_7 == _S1712;
        }
        else
        {
            _S1706 = false;
        }
        if(_S1706)
        {
            bool _S1871 = _S1715 == 1U;
            if(_S1871)
            {
                _S1707 = true;
            }
            else
            {
                _S1707 = _S1715 == 2U;
            }
            uint _S1872 = _slang_select(_S1707, 1U,0U);
            _S1707 = _S1712 > (last_b_0 + _S1872);
        }
        else
        {
            _S1707 = false;
        }
        if(_S1707)
        {
            return _S1710;
        }
        bool _S1873;
        if(replay_2)
        {
            _S1873 = _S1714 == 1U;
        }
        else
        {
            _S1873 = false;
        }
        bool _S1874;
        if(_S1873)
        {
            _S1874 = b_7 == _S1713;
        }
        else
        {
            _S1874 = false;
        }
        bool _S1875;
        if(_S1874)
        {
            bool _S1876 = ((&hit_4)->instance_index) != (_S1722.instance_index);
            if(_S1876)
            {
                _S1875 = true;
            }
            else
            {
                _S1875 = ((&hit_4)->triangle_index) != (_S1722.triangle_index);
            }
        }
        else
        {
            _S1875 = false;
        }
        if(_S1875)
        {
            return _S1710;
        }
        FKMedium _S1877 = Medium_x24init_0(_S1709, _S1709, 0.0f);
        BSDFMaterial _S1878 = Material_x24init_0(_S1709, _S1709, 0.0f, 0.0f, 0.0f, 0.0f, _S1709, throughput_4, 1.0f, _S1709, _S1709, 0.5f, 0.0f, 0.0f, _S1709, 0.0f, _S1709, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, throughput_4, _S1709);
        FKMedium _S1879 = _S1877;
        FKSurface _S1880 = Surface_x24init_0(_S1709, _S1709, 0.0f, &_S1878, false, 0U, 1.0f, false, &_S1879, 4294967295U, _S1709, 0U, 0U);
        FKSurface surface_11 = _S1880;
        bool _S1881 = !collides_0;
        bool scatter_2;
        bool is_inside_6;
        float3  throughput_5;
        float3  front_n_0;
        float geometry_density_0;
        if(_S1881)
        {
            uint _S1882 = noiseAddress(_S1733, b_7);
            uint _S1883 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            FKSurface _S1884 = (fcptSurfaceAtPath((hit_4), ((&ray_3)->origin), (_S1882), (width_3), (layer_1), (b_7), (_S1883), ((&ray_3)->unit_direction), (raster_1)));
            surface_11 = _S1884;
            float3  _S1885 = (&(&surface_11)->material)->emissive;
            float3  _S1886 = _slang_select(passed_0, _S1709,_S1885);
            (&(&surface_11)->material)->emissive = _S1886;
            uint _S1887 = noiseAddress(_S1733, b_7);
            Random _S1888 = draw(_S1887, 9U);
            FKSurface _S1889 = surface_11;
            FKSurface _S1890 = uncovered_0(&_S1889, _S1888.value);
            surface_11 = _S1890;
            float3  _S1891 = (&surface_11)->smooth_n;
            float _S1892 = facingSign((&(&surface_11)->material)->transmission, (&surface_11)->geometry_n, (&ray_3)->unit_direction);
            bool _S1893 = _S1892 < 0.0f;
            bool _S1894 = ((&(&surface_11)->material)->transmission) > 0.0f;
            if(_S1894)
            {
                bool _S1895 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                scatter_2 = _S1895;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S1896 = surface_11;
            FKSurface _S1897 = facingRay_0(&_S1896, (&ray_3)->unit_direction);
            surface_11 = _S1897;
            if(passed_0)
            {
                bool _S1898 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                is_inside_6 = _S1898;
            }
            else
            {
                is_inside_6 = scatter_2;
            }
            if(is_inside_6)
            {
                float _S1899 = (&hit_4)->distance;
                float3  _S1900 = (&(&surface_11)->material)->absorption;
                float _S1901 = upsample((&(&surface_11)->material)->absorption, wavelength_15);
                float3  _S1902 = make_float3 (_S1901);
                bool _S1903 = wavelength_15 > 0.0f;
                float3  _S1904 = _slang_select(_S1903, _S1902,_S1900);
                float3  _S1905 = beerLambert(_S1899, _S1904);
                float3  _S1906 = throughput_3 * _S1905;
                throughput_5 = _S1906;
            }
            else
            {
                throughput_5 = throughput_3;
            }
            bool _S1907 = !(&surface_11)->skip;
            float geometry_density_1 = (F32_abs((dot_0((&surface_11)->geometry_n, (&ray_3)->unit_direction)))) / ((&hit_4)->distance * (&hit_4)->distance);
            bool _S1908 = b_7 == _S1868;
            if(_S1908)
            {
                float _S1909 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S1909;
            }
            else
            {
                geometry_density_0 = threshold_0;
            }
            float _S1910 = geometry_density_0;
            scatter_2 = _S1907;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S1910;
            front_n_0 = _S1891;
            turned_1 = _S1893;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            throughput_5 = throughput_3;
            front_n_0 = _S1709;
            is_inside_6 = is_inside_5;
        }
        bool _S1911;
        if(scatter_2)
        {
            _S1911 = (&prev_1)->rough;
        }
        else
        {
            _S1911 = false;
        }
        bool _S1912;
        if(_S1911)
        {
            _S1912 = ((&prev_1)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S1912 = false;
        }
        bool _S1913;
        if(_S1912)
        {
            _S1913 = !layered_0;
        }
        else
        {
            _S1913 = false;
        }
        float _S1914 = dot_0((&surface_11)->smooth_n, - (&ray_3)->unit_direction);
        bool _S1915 = (fcptDispersionUsed());
        bool _S1916;
        if(_S1915)
        {
            _S1916 = wavelength_15 == 0.0f;
        }
        else
        {
            _S1916 = false;
        }
        bool _S1917;
        if(_S1916)
        {
            _S1917 = scatter_2;
        }
        else
        {
            _S1917 = false;
        }
        bool _S1918;
        if(_S1917)
        {
            bool _S1919 = dispersive((&surface_11)->material);
            _S1918 = _S1919;
        }
        else
        {
            _S1918 = false;
        }
        float3  throughput_6;
        if(_S1918)
        {
            uint _S1920 = stream(_S1733, 512U);
            Random _S1921 = pcg(_S1920);
            uint _S1922 = extractBits_0(_S1711, 25U, 7U);
            float _S1923 = (float(_S1922) + _S1921.value) / 128.0f;
            uint _S1924 = extractBits_0(_S1711, 24U, 1U);
            bool _S1925 = _S1924 == 1U;
            float _S1926 = _slang_select(_S1925, _S1923,_S1921.value);
            float2  _S1927 = sampleWavelength(_S1926);
            float wavelength_16 = _S1927.x;
            float3  _S1928 = wavelengthWeights(wavelength_16);
            float3  _S1929 = _S1928 / make_float3 (_S1927.y);
            float _S1930 = upsample(throughput_5, wavelength_16);
            float3  _S1931 = make_float3 (_S1930);
            float _S1932 = upsample(scatter_in_0, wavelength_16);
            float3  _S1933 = make_float3 (_S1932);
            scatter_in_0 = _S1933;
            float _S1934 = upsample(extinction_in_0, wavelength_16);
            float3  _S1935 = make_float3 (_S1934);
            extinction_in_0 = _S1935;
            wavelength_15 = wavelength_16;
            throughput_6 = _S1931;
            spectral_weight_1 = _S1929;
        }
        else
        {
            throughput_6 = throughput_5;
        }
        float _S1936 = blurOf(_S1743, min_pdf_2);
        BSDFMaterial _S1937 = blurred((&surface_11)->material, _S1936);
        (&surface_11)->material = _S1937;
        uint _S1938 = _slang_select(diffused_0, _S1749,0U);
        BSDFMaterial material_32 = pathMaterial((&surface_11)->material, wavelength_15);
        bool _S1939 = (fcptHairUsed());
        bool _S1940;
        if(_S1939)
        {
            _S1940 = (dot_0((&surface_11)->hair, (&surface_11)->hair)) > 0.0f;
        }
        else
        {
            _S1940 = false;
        }
        bool _S1941;
        if(_S1940)
        {
            _S1941 = true;
        }
        else
        {
            BSDFMaterial _S1942 = material_32;
            bool _S1943 = isTranslucent_0(&_S1942);
            _S1941 = _S1943;
        }
        bool _S1944;
        if(_S1941)
        {
            _S1944 = true;
        }
        else
        {
            bool _S1945 = (material_32.transmission) > 0.0f;
            if(_S1945)
            {
                uint _S1946 = (fcptLayers((hit_4)));
                _S1944 = _S1946 == 1U;
            }
            else
            {
                _S1944 = false;
            }
        }
        float2  _S1947 = wavelengthEta(material_32, _S1914, wavelength_15);
        Facets facets_7;
        if(_S1940)
        {
            Facets _S1948 = Facets_x24init_0(_S1709, _S1709);
            facets_7 = _S1948;
        }
        else
        {
            Facets _S1949 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_32, (&surface_11)->random_state);
            facets_7 = _S1949;
        }
        bool _S1950 = ((&surface_11)->closure_count) >= 2U;
        bool _S1951 = b_7 <= last_b_0;
        bool _S1952;
        if(_S1951)
        {
            bool _S1953 = withinLimits(counts_7, limits_2);
            _S1952 = _S1953;
        }
        else
        {
            _S1952 = false;
        }
        bool _S1954 = !_S1952;
        bool _S1955;
        if(_S1954)
        {
            _S1955 = b_7 < 30U;
        }
        else
        {
            _S1955 = false;
        }
        bool _S1956;
        if(_S1955)
        {
            uint _S1957 = extractBits_0(counts_7, 24U, 5U);
            uint _S1958 = extractBits_0(limits_2, 24U, 5U);
            _S1956 = _S1957 <= _S1958;
        }
        else
        {
            _S1956 = false;
        }
        bool nee_1;
        if(scatter_2)
        {
            nee_1 = _S1952;
        }
        else
        {
            nee_1 = false;
        }
        bool _S1959;
        if(nee_1)
        {
            _S1959 = _S1950;
        }
        else
        {
            _S1959 = false;
        }
        bool nee_2;
        if(_S1959)
        {
            bool _S1960 = closuresNEE((&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1936, _S1914, _S1947.x, _S1947.y);
            nee_2 = _S1960;
        }
        else
        {
            if(nee_1)
            {
                bool _S1961 = neeDecision(material_32, _S1914, _S1947.x, _S1947.y);
                nee_2 = _S1961;
            }
            else
            {
                nee_2 = nee_1;
            }
        }
        bool _S1962;
        if(passed_0)
        {
            _S1962 = true;
        }
        else
        {
            _S1962 = layer_1 != 0U;
        }
        bool nee_3;
        if(_S1962)
        {
            nee_3 = false;
        }
        else
        {
            nee_3 = nee_2;
        }
        float3  _S1963 = emitted_0(material_32.emissive, (&ray_3)->unit_direction, front_n_0);
        float3  emission_0;
        if(collides_0)
        {
            uint _S1964 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            float3  _S1965 = (fcptCalculatePointLightContrib(((&hit_4)->instance_index), ((&ray_3)->unit_direction), (b_7), (_S1964), ((&hit_4)->distance)));
            emission_0 = _S1965;
        }
        else
        {
            emission_0 = _S1963;
        }
        bool _S1966 = !replay_2;
        bool _S1967;
        if(_S1966)
        {
            _S1967 = true;
        }
        else
        {
            _S1967 = b_7 >= _S1721;
        }
        bool _S1968;
        if(_S1967)
        {
            float _S1969 = rgb_to_greyscale(emission_0);
            _S1968 = _S1969 > 0.0f;
        }
        else
        {
            _S1968 = false;
        }
        float3  emission_1;
        if(_S1968)
        {
            NEEVertex _S1970 = nee_vertex_1;
            FKHit _S1971 = hit_4;
            float _S1972 = emissionWeight_0(&_S1970, &_S1971, (&ray_3)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S1972);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S1973;
        if(replay_2)
        {
            _S1973 = _S1714 == 1U;
        }
        else
        {
            _S1973 = false;
        }
        bool _S1974;
        if(_S1973)
        {
            _S1974 = b_7 > _S1713;
        }
        else
        {
            _S1974 = false;
        }
        bool _S1975;
        if(_S1974)
        {
            _S1975 = b_7 == _S1712;
        }
        else
        {
            _S1975 = false;
        }
        bool _S1976;
        if(_S1975)
        {
            bool _S1977 = _S1715 == 1U;
            if(_S1977)
            {
                _S1976 = true;
            }
            else
            {
                _S1976 = _S1715 == 2U;
            }
        }
        else
        {
            _S1976 = false;
        }
        if(_S1976)
        {
            bool _S1978 = collides_0 != (_S1715 == 2U);
            if(_S1978)
            {
                return _S1710;
            }
            float3  _S1979 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
            return Shift_x24init_0(_S1979 / make_float3 (r_11->jac), density_11 / r_11->jac);
        }
        uint _S1980 = extractBits_0((&chain_1)->path, 10U, 2U);
        bool _S1981 = _S1980 == 1U;
        Reservoir here_0 = chain_1;
        uint _S1982 = insertBits_0(_S1735, b_7, 5U, 5U);
        uint _S1983 = insertBits_0(_S1982, 1U, 10U, 2U);
        uint _S1984 = insertBits_0(_S1983, (&prev_1)->lobe, 15U, 3U);
        bool _S1985 = (&prev_1)->inside;
        uint _S1986 = _slang_select(_S1985, 1U,0U);
        uint _S1987 = insertBits_0(_S1984, _S1986, 22U, 1U);
        (&here_0)->path = _S1987;
        uint _S1988 = (&here_0)->path;
        bool _S1989 = wavelength_15 > 0.0f;
        uint _S1990 = _slang_select(_S1989, 1U,0U);
        uint _S1991 = insertBits_0(_S1988, _S1990, 23U, 1U);
        (&here_0)->path = _S1991;
        float _S1992 = (&prev_1)->pdf * geometry_density_0;
        (&here_0)->jac = _S1992;
        fcptWithReservoirHit((&here_0), (&hit_4));
        bool _S1993;
        if(replay_2)
        {
            _S1993 = _S1714 == 1U;
        }
        else
        {
            _S1993 = false;
        }
        bool _S1994;
        if(_S1993)
        {
            _S1994 = b_7 == _S1713;
        }
        else
        {
            _S1994 = false;
        }
        bool _S1995 = b_7 == _S1721;
        bool _S1996;
        if(_S1995)
        {
            bool _S1997 = !scatter_2;
            if(_S1997)
            {
                _S1996 = true;
            }
            else
            {
                bool _S1998 = _S1714 != 1U;
                if(_S1998)
                {
                    _S1996 = _S1714 != 3U;
                }
                else
                {
                    _S1996 = false;
                }
            }
        }
        else
        {
            _S1996 = false;
        }
        bool _S1999;
        if(_S1996)
        {
            _S1999 = _S1714 == 2U;
        }
        else
        {
            _S1999 = false;
        }
        bool _S2000;
        if(_S1999)
        {
            _S2000 = !_S1913;
        }
        else
        {
            _S2000 = false;
        }
        bool _S2001;
        if(_S2000)
        {
            _S2001 = _S1715 != 4U;
        }
        else
        {
            _S2001 = false;
        }
        bool _S2002 = _S1713 == _S1712;
        bool _S2003;
        if(_S2002)
        {
            _S2003 = _S1715 == 0U;
        }
        else
        {
            _S2003 = false;
        }
        bool _S2004;
        if(_S2003)
        {
            _S2004 = ((&hit_4)->instance_index) == (_S1722.instance_index);
        }
        else
        {
            _S2004 = false;
        }
        bool _S2005;
        if(_S2004)
        {
            _S2005 = ((&hit_4)->triangle_index) == (_S1722.triangle_index);
        }
        else
        {
            _S2005 = false;
        }
        bool _S2006;
        if(_S2005)
        {
            _S2006 = _S1913;
        }
        else
        {
            _S2006 = false;
        }
        bool _S2007 = _slang_select(_S1994, _S2006,_S2001);
        bool _S2008;
        if(nee_3)
        {
            _S2008 = _slang_select(replay_2, _S2007,scatter_2);
        }
        else
        {
            _S2008 = false;
        }
        TreeSample _S2009 = TreeSample_x24init_0(_S1709, _S1709, 0.0f, 0U);
        uint2  _S2010 = make_uint2 (0U);
        float2  _S2011 = make_float2 (0.0f);
        FKHit _S2012 = Hit_x24init_0(_S2011, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S2013 = _S2012;
        ShadowContext _S2014 = ShadowContext_x24init_0(_S1709, _S1709, _S2010, _S1709, 0U, 0U, false, 0.0f, 0.0f, &_S2013, false);
        bool _S2015;
        if(nee_3)
        {
            _S2015 = _S1967;
        }
        else
        {
            _S2015 = false;
        }
        ShadowContext context_5;
        if(_S2015)
        {
            uint _S2016 = arrivalLobe_0(b_7, (&prev_1)->lobe);
            FKMedium _S2017 = (fcptOutsideMedium((hit_4)));
            FKSurface _S2018 = surface_11;
            FKHit _S2019 = hit_4;
            FKMedium _S2020 = _S2017;
            ShadowContext _S2021 = shadowContext_0(&_S2018, turned_1, extinction_in_0, filling_2, (&ray_3)->unit_direction, b_7, _S2016, (&hit_4)->distance, width_3, &_S2019, _S1940, &_S2020);
            context_5 = _S2021;
        }
        else
        {
            context_5 = _S2014;
        }
        float3  lit_0;
        TreeSample light_4;
        if(_S2008)
        {
            float3  light_n_0 = (&surface_11)->smooth_n;
            float3  _S2022 = _slang_select(_S1940, _S1709,light_n_0);
            uint _S2023 = noiseAddress(_S1733, b_7);
            ShadowContext _S2024 = context_5;
            TreeSample _S2025 = sampleLightTree_0((&ray_3)->origin, _S2022, (&surface_11)->geometry_n, (&surface_11)->geometry_offset, _S1944, _S2023, &_S2024);
            bool _S2026 = any_1((_S2025.radiance) != _S1709);
            if(_S2026)
            {
                bool _S2027 = b_7 < last_b_0;
                if(_S1940)
                {
                    FKSurface _S2028 = surface_11;
                    TreeSample _S2029 = _S2025;
                    float3  _S2030 = hairLight_0(&_S2028, (&ray_3)->unit_direction, &_S2029, _S2027);
                    lit_0 = _S2030;
                }
                else
                {
                    if(_S1950)
                    {
                        TreeSample _S2031 = _S2025;
                        FKSurface _S2032 = surface_11;
                        float3  _S2033 = closuresLight_0((&ray_3)->unit_direction, &_S2031, &_S2032, wavelength_15, _S1936, _S1938, _S1947, _S2027);
                        lit_0 = _S2033;
                    }
                    else
                    {
                        float _S2034 = _S1947.x;
                        float _S2035 = _S1947.y;
                        TreeSample _S2036 = _S2025;
                        BSDFMaterial _S2037 = material_32;
                        Facets _S2038 = facets_7;
                        float3  _S2039 = lightBSDF_0((&ray_3)->unit_direction, &_S2036, (&surface_11)->smooth_n, (&surface_11)->geometry_n, &_S2037, _S2034, _S2035, _S2027, &_S2038, _S1938);
                        lit_0 = _S2039;
                    }
                }
            }
            else
            {
                lit_0 = _S1709;
            }
            light_4 = _S2025;
        }
        else
        {
            light_4 = _S2009;
            lit_0 = _S1709;
        }
        bool _S2040;
        bool passes_0;
        bool viewed_1;
        bool refracted_9;
        bool _S2041;
        float3  throughput_7;
        float density_13;
        if(_S1994)
        {
            bool _S2042 = !_S1913;
            if(_S2042)
            {
                return _S1710;
            }
            uint _S2043 = extractBits_0(_S1711, 23U, 1U);
            bool _S2044 = _S1989 != (_S2043 == 1U);
            if(_S2044)
            {
                return _S1710;
            }
            float3  throughput_8 = throughput_6 * make_float3 (geometry_density_0);
            float density_14 = density_11 * geometry_density_0;
            if(_S2002)
            {
                _S2040 = _S1715 == 1U;
            }
            else
            {
                _S2040 = false;
            }
            if(_S2040)
            {
                float3  _S2045 = pathColor(throughput_8 * emission_1, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S2045 / make_float3 (r_11->jac), density_14 / r_11->jac);
            }
            if(_S2002)
            {
                passes_0 = _S1715 == 0U;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                bool _S2046 = !nee_3;
                if(_S2046)
                {
                    passed_0 = true;
                }
                else
                {
                    float _S2047 = rgb_to_greyscale(light_4.radiance);
                    passed_0 = !(_S2047 > 0.0f);
                }
                if(passed_0)
                {
                    return _S1710;
                }
                float3  _S2048 = pathColor(throughput_8 * lit_0, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S2048 / make_float3 (r_11->jac), density_14 / r_11->jac);
            }
            if(_S2002)
            {
                viewed_1 = _S1715 == 4U;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                bool _S2049 = !nee_3;
                if(_S2049)
                {
                    return _S1710;
                }
                if(_S1940)
                {
                    Facets _S2050 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_32, (&surface_11)->random_state);
                    facets_7 = _S2050;
                }
                if(_S1950)
                {
                    float _S2051 = _S1947.x;
                    float _S2052 = _S1947.y;
                    float _S2053 = environmentPdf_0(r_11->dir);
                    float3  _S2054 = closuresSky_0((&ray_3)->unit_direction, r_11->dir, (&surface_11)->smooth_n, (&surface_11)->geometry_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1936, _S1938, _S2051, _S2052, is_inside_6, (&surface_11)->random_state, _S2053, b_7 < last_b_0, b_7 + 1U);
                    float3  _S2055 = pathColor(throughput_8 * (_S2054 * r_11->radiance), spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2055 / make_float3 (r_11->jac), density_14 / r_11->jac);
                }
                bool _S2056 = (fcptWorldReadsPath());
                if(_S2056)
                {
                    float3  _S2057 = r_11->dir;
                    float _S2058 = environmentPdf_0(r_11->dir);
                    bool _S2059 = b_7 < last_b_0;
                    FKSurface _S2060 = surface_11;
                    BSDFMaterial _S2061 = material_32;
                    Facets _S2062 = facets_7;
                    FixedArray<float3 , 6>  terms_6;
                    FixedArray<float, 6>  pdfs_8;
                    float3  _S2063 = skyLobes_0((&ray_3)->unit_direction, _S2057, &_S2060, &_S2061, _S1947, is_inside_6, &_S2062, _S2058, _S1938, _S2059, &terms_6, &pdfs_8);
                    uint _S2064 = b_7 + 1U;
                    FixedArray<float3 , 6>  _S2065 = terms_6;
                    FixedArray<float, 6>  _S2066 = pdfs_8;
                    float3  _S2067 = skyColor_0(_S2057, &_S2065, &_S2066, _S2064);
                    float3  _S2068 = pathColor(throughput_8 * (_S2067 * r_11->radiance), spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2068 / make_float3 (r_11->jac), density_14 / r_11->jac);
                }
                float _S2069 = environmentPdf_0(r_11->dir);
                bool _S2070 = b_7 < last_b_0;
                FKSurface _S2071 = surface_11;
                BSDFMaterial _S2072 = material_32;
                Facets _S2073 = facets_7;
                FixedArray<float3 , 6>  terms_7;
                FixedArray<float, 6>  pdfs_9;
                float3  _S2074 = skyLobes_0((&ray_3)->unit_direction, r_11->dir, &_S2071, &_S2072, _S1947, is_inside_6, &_S2073, _S2069, _S1938, _S2070, &terms_7, &pdfs_9);
                float3  _S2075 = pathColor(throughput_8 * _S2074 * r_11->radiance, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S2075 / make_float3 (r_11->jac), density_14 / r_11->jac);
            }
            uint _S2076 = extractBits_0(_S1711, 21U, 1U);
            bool _S2077 = nee_3 != (_S2076 == 1U);
            if(_S2077)
            {
                return _S1710;
            }
            throughput_7 = throughput_8;
            density_13 = density_14;
        }
        else
        {
            if(replay_2)
            {
                _S2040 = _S1995;
            }
            else
            {
                _S2040 = false;
            }
            if(_S2040)
            {
                bool _S2078 = !scatter_2;
                if(_S2078)
                {
                    passes_0 = true;
                }
                else
                {
                    bool _S2079 = _S1714 != 1U;
                    if(_S2079)
                    {
                        passes_0 = _S1714 != 3U;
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
                bool _S2080 = _S1714 == 2U;
                if(_S2080)
                {
                    passed_0 = nee_3;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    passed_0 = !_S1913;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    passed_0 = _S1715 == 4U;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    if(_S1940)
                    {
                        return _S1710;
                    }
                    uint _S2081 = noiseAddress(_S1733, b_7);
                    bool _S2082 = b_7 < last_b_0;
                    FKRay _S2083 = ray_3;
                    FKSurface _S2084 = surface_11;
                    Facets _S2085 = facets_7;
                    ShadowContext _S2086 = context_5;
                    SkySample _S2087 = sampleSky_0(&_S2083, &_S2084, wavelength_15, _S1936, _S1938, _S1947, is_inside_6, _S2081, &_S2085, _S2082, &_S2086);
                    float3  _S2088 = pathColor(throughput_6 * _S2087.color, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2088, 1.0f);
                }
                if(_S2080)
                {
                    passed_0 = nee_3;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    passed_0 = !_S1913;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    float _S2089 = rgb_to_greyscale(light_4.radiance);
                    bool _S2090 = !(_S2089 > 0.0f);
                    if(_S2090)
                    {
                        return _S1710;
                    }
                    float3  _S2091 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2091, 1.0f);
                }
                if(_S1720)
                {
                    passed_0 = _S1715 == 2U;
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
                    float3  _S2092 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2092, 1.0f);
                }
                if(_S1720)
                {
                    passed_0 = _S1715 == 1U;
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
                    passed_0 = !_S1913;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    float3  _S2093 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2093, 1.0f);
                }
                return _S1710;
            }
            else
            {
                if(_S1966)
                {
                    viewed_1 = scatter_2;
                }
                else
                {
                    viewed_1 = false;
                }
                if(viewed_1)
                {
                    bool _S2094 = b_7 > 0U;
                    if(_S2094)
                    {
                        Reservoir candidate_5 = chain_1;
                        if(_S1981)
                        {
                            float3  _S2095 = safeDivide(throughput_6 * emission_1, chain_throughput_1);
                            (&candidate_5)->radiance = _S2095;
                        }
                        else
                        {
                            if(_S1913)
                            {
                                candidate_5 = here_0;
                            }
                        }
                        float3  _S2096 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                        Reservoir _S2097 = withEnd(candidate_5, 1U, b_7, _S2096, counts_7);
                        offer(sel_8, _S2097, _S2096 * make_float3 (scale_4) / make_float3 (density_11));
                    }
                    else
                    {
                        float3  _S2098 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                        float3  _S2099 = clampContribution(_S2098, sel_8->clamps.x / scale_4);
                        float3  _S2100 = sel_8->glow + _S2099;
                        sel_8->glow = _S2100;
                    }
                    if(nee_3)
                    {
                        float3  _S2101 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_15);
                        Reservoir candidate_6 = chain_1;
                        if(_S1981)
                        {
                            float3  _S2102 = safeDivide(_S2101, chain_throughput_1);
                            (&candidate_6)->radiance = _S2102;
                            bool _S2103 = blurs(_S1743, min_pdf_2);
                            uint _S2104 = suffixBounces(counts_7, (&chain_1)->bounces, false, _S2103);
                            (&candidate_6)->bounces = _S2104;
                        }
                        else
                        {
                            if(_S1913)
                            {
                                candidate_6 = here_0;
                                uint _S2105 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S2105;
                                (&candidate_6)->dir = light_4.dir;
                                (&candidate_6)->radiance = light_4.radiance;
                            }
                            else
                            {
                                uint _S2106 = insertBits_0(_S1735, b_7 + 1U, 5U, 5U);
                                uint _S2107 = insertBits_0(_S2106, 2U, 10U, 2U);
                                (&candidate_6)->path = _S2107;
                            }
                        }
                        Reservoir _S2108 = withEnd(candidate_6, 0U, b_7, _S2101, counts_7);
                        offer(sel_8, _S2108, _S2101 * make_float3 (scale_4) / make_float3 (density_11));
                    }
                    if(nee_3)
                    {
                        refracted_9 = !_S1940;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        bool _S2109 = environmentMapped_0();
                        _S2041 = _S2109;
                    }
                    else
                    {
                        _S2041 = false;
                    }
                    if(_S2041)
                    {
                        uint _S2110 = noiseAddress(_S1733, b_7);
                        bool _S2111 = b_7 < last_b_0;
                        FKRay _S2112 = ray_3;
                        FKSurface _S2113 = surface_11;
                        Facets _S2114 = facets_7;
                        ShadowContext _S2115 = context_5;
                        SkySample _S2116 = sampleSky_0(&_S2112, &_S2113, wavelength_15, _S1936, _S1938, _S1947, is_inside_6, _S2110, &_S2114, _S2111, &_S2115);
                        float3  _S2117 = pathColor(throughput_6 * _S2116.color, spectral_weight_1, wavelength_15);
                        Reservoir candidate_7 = chain_1;
                        if(_S1981)
                        {
                            float3  _S2118 = safeDivide(_S2117, chain_throughput_1);
                            (&candidate_7)->radiance = _S2118;
                            bool _S2119 = blurs(_S1743, min_pdf_2);
                            uint _S2120 = suffixBounces(counts_7, (&chain_1)->bounces, false, _S2119);
                            (&candidate_7)->bounces = _S2120;
                        }
                        else
                        {
                            if(_S1913)
                            {
                                candidate_7 = here_0;
                                uint _S2121 = insertBits_0((&candidate_7)->path, 1U, 21U, 1U);
                                (&candidate_7)->path = _S2121;
                                (&candidate_7)->dir = _S2116.dir;
                                (&candidate_7)->radiance = _S2116.radiance;
                            }
                            else
                            {
                                uint _S2122 = insertBits_0(_S1735, b_7 + 1U, 5U, 5U);
                                uint _S2123 = insertBits_0(_S2122, 2U, 10U, 2U);
                                (&candidate_7)->path = _S2123;
                            }
                        }
                        Reservoir _S2124 = withEnd(candidate_7, 4U, b_7, _S2117, counts_7);
                        offer(sel_8, _S2124, _S2117 * make_float3 (scale_4) / make_float3 (density_11));
                    }
                }
            }
            throughput_7 = throughput_6;
            density_13 = density_11;
        }
        if(scatter_2)
        {
            if(_S1952)
            {
                _S2040 = true;
            }
            else
            {
                _S2040 = _S1956;
            }
        }
        else
        {
            _S2040 = false;
        }
        uint counts_9;
        uint counts_10;
        bool _S2125;
        bool wrong_side_0;
        bool _S2126;
        bool last_0;
        bool _S2127;
        bool _S2128;
        bool straight_0;
        bool _S2129;
        bool _S2130;
        bool _S2131;
        bool _S2132;
        bool _S2133;
        bool _S2134;
        bool _S2135;
        bool _S2136;
        bool _S2137;
        bool _S2138;
        bool _S2139;
        bool collides_1;
        bool _S2140;
        bool _S2141;
        bool _S2142;
        bool _S2143;
        bool diffused_1;
        bool _S2144;
        bool _S2145;
        bool _S2146;
        bool _S2147;
        bool _S2148;
        bool _S2149;
        bool _S2150;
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
        if(_S2040)
        {
            if(replay_2)
            {
                passes_0 = _S1995;
            }
            else
            {
                passes_0 = false;
            }
            uint _S2151 = extractBits_0(_S1711, 15U, 3U);
            uint _S2152 = extractBits_0(_S1711, 18U, 3U);
            uint _S2153 = _slang_select(_S1994, _S2152,_S2151);
            float3  _S2154 = r_11->dir;
            bool refracted_10 = _S2153 == 1U;
            SampleBSDF _S2155 = SampleBSDF_x24init_0(_S1709, _S1709, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_6 = _S2155;
            if(_S1950)
            {
                viewed_1 = !_S1940;
            }
            else
            {
                viewed_1 = false;
            }
            Facets facets_8;
            BSDFMaterial material_33;
            if(viewed_1)
            {
                ClosurePick_0 _S2156 = closuresPick_0((&ray_3)->unit_direction, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1936, (&surface_11)->random_state);
                bool _S2157 = (_S2156.total_4) > 0.0f;
                if(_S2157)
                {
                    material_33 = _S2156.material_26;
                    facets_8 = _S2156.facets_4;
                }
                else
                {
                    material_33 = material_32;
                    facets_8 = facets_7;
                }
                sky_pdf_3 = _S2156.total_4;
            }
            else
            {
                material_33 = material_32;
                sky_pdf_3 = 1.0f;
                facets_8 = facets_7;
            }
            if(passes_0)
            {
                uint _S2158 = extractBits_0(_S1711, 22U, 1U);
                bool _S2159 = is_inside_6 != (_S2158 == 1U);
                if(_S2159)
                {
                    return _S1710;
                }
                bool _S2160 = _S1714 == 1U;
                if(_S2160)
                {
                    float3  _S2161 = (fcptHitPosition((_S1722)));
                    throughput_9 = _S2161;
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
                    BSDFMaterial _S2162 = material_33;
                    bool _S2163 = isTranslucent_0(&_S2162);
                    if(_S2163)
                    {
                        refracted_9 = _S2153 == 0U;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        float3  _S2164 = (&surface_11)->smooth_n;
                        float3  _S2165 = throughput_9 - (&ray_3)->origin;
                        float3  _S2166 = _slang_select(_S2160, _S2165,_S2154);
                        _S2041 = (dot_0(_S2164, _S2166) * _S1914) < 0.0f;
                    }
                    else
                    {
                        _S2041 = false;
                    }
                    refracted_9 = _S2041;
                }
                if(_S2160)
                {
                    float3  _S2167 = (&ray_3)->origin;
                    float _S2168 = (&surface_11)->geometry_offset;
                    float3  _S2169 = (&surface_11)->smooth_n;
                    float3  _S2170 = - (&surface_11)->smooth_n;
                    bool _S2171 = is_inside_6 != refracted_9;
                    float3  _S2172 = _slang_select(_S2171, _S2170,_S2169);
                    float3  _S2173 = throughput_9 - (_S2167 + make_float3 (_S2168) * _S2172);
                    float3  _S2174 = ((((_S2173)) * make_float3(rnorm3df(((_S2173)).x, ((_S2173)).y, ((_S2173)).z))));
                    f_15 = _S2174;
                }
                else
                {
                    f_15 = _S2154;
                }
                bool _S2175 = !_S1940;
                if(_S2175)
                {
                    bool _S2176 = wrongSide_0(is_inside_6, refracted_9, f_15, (&surface_11)->geometry_n);
                    _S2041 = _S2176;
                }
                else
                {
                    _S2041 = false;
                }
                if(_S2041)
                {
                    return _S1710;
                }
                float3  _S2177 = throughput_9;
                throughput_9 = f_15;
                counts_9 = _S2153;
                wrong_side_0 = false;
                f_15 = _S2177;
            }
            else
            {
                bool _S2178 = !_S1994;
                if(_S2178)
                {
                    if(_S1950)
                    {
                        refracted_9 = !_S1940;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        _S2041 = !(sky_pdf_3 > 0.0f);
                    }
                    else
                    {
                        _S2041 = false;
                    }
                    if(_S2041)
                    {
                        if(replay_2)
                        {
                            return _S1710;
                        }
                        break;
                    }
                    SampleBSDF bsdf_sampled_0;
                    if(_S1940)
                    {
                        SampleBSDF _S2179 = (fcptSampleHair(((&surface_11)->hair), (material_33.albedo), (material_33.specular_tint), ((&ray_3)->unit_direction), ((&surface_11)->random_state)));
                        bsdf_sampled_0 = _S2179;
                    }
                    else
                    {
                        SampleBSDF _S2180 = sampleBSDF((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_33, _S1947.x, _S1947.y, facets_8, (&surface_11)->random_state, _S2011);
                        bsdf_sampled_0 = _S2180;
                    }
                    if(_S1940)
                    {
                        _S2125 = !(((&bsdf_sampled_0)->pdf) > 0.0f);
                    }
                    else
                    {
                        _S2125 = false;
                    }
                    if(_S2125)
                    {
                        if(replay_2)
                        {
                            return _S1710;
                        }
                        break;
                    }
                    bool _S2181 = !_S1940;
                    if(_S2181)
                    {
                        bool _S2182 = wrongSide_0(is_inside_6, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n);
                        wrong_side_0 = _S2182;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        _S2126 = (material_33.transmission) > 0.0f;
                    }
                    else
                    {
                        _S2126 = false;
                    }
                    if(_S2126)
                    {
                        last_0 = (material_33.roughness) > 0.0f;
                    }
                    else
                    {
                        last_0 = false;
                    }
                    if(last_0)
                    {
                        float _S2183 = _S1947.x;
                        float _S2184 = _S1947.y;
                        Facets _S2185 = drawFacets((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_33, (&bsdf_sampled_0)->random_state);
                        SampleBSDF _S2186 = sampleBSDF((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_33, _S2183, _S2184, _S2185, (&bsdf_sampled_0)->random_state, _S2011);
                        (&bsdf_sampled_0)->unit_direction = _S2186.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S2186.refracted;
                        (&bsdf_sampled_0)->throughput = _S2186.throughput;
                        (&bsdf_sampled_0)->lobe = _S2186.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S2187 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n)) * (&surface_11)->geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S2187;
                        }
                    }
                    if(_S1950)
                    {
                        _S2127 = _S2181;
                    }
                    else
                    {
                        _S2127 = false;
                    }
                    if(_S2127)
                    {
                        float3  _S2188 = (&bsdf_sampled_0)->throughput * make_float3 (sky_pdf_3);
                        (&bsdf_sampled_0)->throughput = _S2188;
                    }
                    uint _S2189 = (&bsdf_sampled_0)->lobe;
                    float3  _S2190 = (&bsdf_sampled_0)->unit_direction;
                    bool _S2191 = (&bsdf_sampled_0)->refracted;
                    lobe_6 = bsdf_sampled_0;
                    float _S2192 = (&bsdf_sampled_0)->pdf;
                    float _S2193 = _slang_select(wrong_side_0, 0.0f,_S2192);
                    (&lobe_6)->pdf = _S2193;
                    throughput_9 = _S2190;
                    counts_9 = _S2189;
                    refracted_9 = _S2191;
                }
                else
                {
                    throughput_9 = _S2154;
                    counts_9 = _S2153;
                    wrong_side_0 = false;
                    refracted_9 = refracted_10;
                }
                f_15 = reconnection_0;
            }
            if(passes_0)
            {
                _S2041 = true;
            }
            else
            {
                _S2041 = _S1994;
            }
            float3  chain_throughput_2;
            if(_S2041)
            {
                if(_S1940)
                {
                    SampleBSDF _S2194 = (fcptConnectHair(((&surface_11)->hair), (material_33.albedo), (material_33.specular_tint), ((&ray_3)->unit_direction), (throughput_9)));
                    lobe_6 = _S2194;
                }
                else
                {
                    bool _S2195 = !_S1950;
                    if(_S2195)
                    {
                        _S2125 = true;
                    }
                    else
                    {
                        _S2125 = sky_pdf_3 > 0.0f;
                    }
                    if(_S2125)
                    {
                        float3  _S2196 = (&ray_3)->unit_direction;
                        float3  _S2197 = negate_0(_S2196);
                        float _S2198 = sign_0(_S1914);
                        float3  _S2199 = (&surface_11)->smooth_n * make_float3 (_S2198);
                        float _S2200 = dot_0(_S2199, throughput_9);
                        float _S2201 = material_33.roughness;
                        float _S2202 = _S2201 * _S2201;
                        AnisotropicFrame _S2203 = anisotropicFrame(material_33, _S2199);
                        SheenProfile _S2204 = sheenProfile(_S2197, _S2199, material_33);
                        CoatFrame _S2205 = coatFrame(material_33, _S2199);
                        float3  _S2206 = coatSeries(_S2205, material_33);
                        float3  _S2207 = reflectedHalf(_S2196, throughput_9);
                        bool _S2208 = counts_9 == 1U;
                        if(_S2208)
                        {
                            float3  _S2209 = refractedHalf(_S2196, throughput_9, (&surface_11)->smooth_n, _S1947.x, _S1947.y);
                            throughput_10 = _S2209;
                        }
                        else
                        {
                            throughput_10 = _S2207;
                        }
                        Facets _S2210 = facets_8;
                        float3  _S2211 = facets_8.coat_h;
                        bool _S2212 = (dot_0(_S2211, _S2211)) > 0.0f;
                        float3  _S2213 = _slang_select(_S2212, _S2207,_S1709);
                        float _S2214 = _S1947.x;
                        float _S2215 = _S1947.y;
                        Weights _S2216 = lobeWeights(_S2196, _S2197, _S2199, facets_8.h, _S2210.coat_h, throughput_10, _S2213, _S2203, _S2204, _S2205, _S2206, material_33, _S2214, _S2215);
                        switch(counts_9)
                        {
                        case 0U:
                            {
                                float _S2217 = diffusePDF(_S2200, (F32_abs((_S1914))), material_33, _S2216);
                                float3  _S2218 = diffuseBSDF(throughput_9, _S2199, material_33, _S2216);
                                spread_4 = _S2217;
                                throughput_11 = _S2218;
                                break;
                            }
                        case 1U:
                            {
                                float _S2219 = dot_0(throughput_9, throughput_10);
                                float _S2220 = vndfPDF(_S2197, throughput_10, _S2199, (F32_abs((_S1914))), _S2202, _S2203, _S2216.v_dot_h);
                                float _S2221 = refractPDF(_S2219, _S2220, _S2216, _S2214, _S2215);
                                float _S2222 = maskingG1(throughput_9, _S2199, -1.0f, _S2202, _S2203);
                                float3  _S2223 = refractBSDF(_S2222, material_33, _S2216);
                                spread_4 = _S2221;
                                throughput_11 = _S2223;
                                break;
                            }
                        case 4U:
                            {
                                float _S2224 = sheenVelvetPDF(_S2200, (F32_abs((_S1914))), _S2216);
                                float3  _S2225 = sheenVelvetBSDF(throughput_9, _S2197, _S2207, _S2199, material_33, _S2216);
                                spread_4 = _S2224;
                                throughput_11 = _S2225;
                                break;
                            }
                        case 5U:
                            {
                                float _S2226 = coatPDF(_S2197, _S2213, _S2205, _S2216);
                                float3  _S2227 = coatBSDF(_S2216);
                                spread_4 = _S2226;
                                throughput_11 = _S2227;
                                break;
                            }
                        case 6U:
                            {
                                ToonProfile _S2228 = toonProfile(_S2197, _S2199, material_33);
                                float _S2229 = toonPDF(throughput_9, _S2199, _S2228, _S2216);
                                float3  _S2230 = toonBSDF(throughput_9, _S2199, _S2228, _S2216);
                                spread_4 = _S2229;
                                throughput_11 = _S2230;
                                break;
                            }
                        default:
                            {
                                float _S2231 = vndfPDF(_S2197, throughput_10, _S2199, (F32_abs((_S1914))), _S2202, _S2203, _S2216.v_dot_h);
                                float _S2232 = reflectPDF(_S2231, _S2216);
                                float _S2233 = maskingG1(throughput_9, _S2199, 1.0f, _S2202, _S2203);
                                float3  _S2234 = reflectBSDF(_S2233, _S2216);
                                spread_4 = _S2232;
                                throughput_11 = _S2234;
                                break;
                            }
                        }
                        bool _S2235 = spread_4 > 0.0f;
                        if(_S2235)
                        {
                            if(_S1950)
                            {
                                float3  lobe_throughput_0 = throughput_11 * make_float3 (sky_pdf_3);
                                chain_throughput_2 = lobe_throughput_0;
                            }
                            else
                            {
                                chain_throughput_2 = throughput_11;
                            }
                            SampleBSDF _S2236 = SampleBSDF_x24init_0(throughput_9, chain_throughput_2, (&surface_11)->random_state, _S2208, counts_9, spread_4);
                            lobe_6 = _S2236;
                        }
                    }
                }
            }
            bool _S2237 = counts_9 == 0U;
            if(_S2237)
            {
                _S2125 = true;
            }
            else
            {
                _S2125 = counts_9 == 4U;
            }
            if(_S2125)
            {
                _S2126 = true;
            }
            else
            {
                _S2126 = counts_9 == 6U;
            }
            BSDFMaterial _S2238 = material_33;
            BSDFMaterial _S2239 = material_33;
            bool _S2240 = counts_9 == 5U;
            float _S2241 = _slang_select(_S2240, _S2239.coat_roughness,_S2238.roughness);
            bool _S2242 = !_S1940;
            if(_S2242)
            {
                last_0 = !_S2126;
            }
            else
            {
                last_0 = false;
            }
            if(last_0)
            {
                bool _S2243 = _S2241 == 0.0f;
                if(_S2243)
                {
                    _S2127 = true;
                }
                else
                {
                    bool _S2244 = counts_9 == 1U;
                    if(_S2244)
                    {
                        _S2127 = (_S1947.x) == (_S1947.y);
                    }
                    else
                    {
                        _S2127 = false;
                    }
                }
            }
            else
            {
                _S2127 = false;
            }
            if(_S2242)
            {
                _S2128 = counts_9 == 1U;
            }
            else
            {
                _S2128 = false;
            }
            if(_S2128)
            {
                straight_0 = (material_33.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_0)
            {
                _S2129 = _S2242;
            }
            else
            {
                _S2129 = false;
            }
            if(_S2129)
            {
                _S2130 = counts_9 == 1U;
            }
            else
            {
                _S2130 = false;
            }
            if(_S2130)
            {
                _S2131 = (_S1947.x) == (_S1947.y);
            }
            else
            {
                _S2131 = false;
            }
            if(_S1954)
            {
                _S2132 = !straight_0;
            }
            else
            {
                _S2132 = false;
            }
            if(_S2132)
            {
                _S2133 = true;
            }
            else
            {
                if(_S2242)
                {
                    uint _S2245 = droppedLobes(_S1938, material_33);
                    _S2133 = ((_S2245 >> counts_9) & 1U) == 1U;
                }
                else
                {
                    _S2133 = false;
                }
            }
            if(_S2133)
            {
                if(replay_2)
                {
                    return _S1710;
                }
                break;
            }
            BSDFMaterial _S2246 = material_33;
            bool _S2247 = isTranslucent_0(&_S2246);
            if(_S2247)
            {
                _S2134 = _S2237;
            }
            else
            {
                _S2134 = false;
            }
            if(_S2134)
            {
                _S2135 = (dot_0(throughput_9, (&surface_11)->geometry_n)) < 0.0f;
            }
            else
            {
                _S2135 = false;
            }
            bool _S2248 = ((&lobe_6)->pdf) > 0.0f;
            if(_S2248)
            {
                if(_S2126)
                {
                    _S2136 = true;
                }
                else
                {
                    _S2136 = ((&lobe_6)->pdf * (&prev_1)->cos / ((&hit_4)->distance * (&hit_4)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S2136 = false;
            }
            bool _S2249 = ((&lobe_6)->pdf) > 0.0f;
            if(_S2249)
            {
                if(_S2126)
                {
                    _S2137 = true;
                }
                else
                {
                    _S2137 = _S2241 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S2137 = false;
            }
            bool _S2250 = _S1715 == 1U;
            if(_S2250)
            {
                _S2138 = true;
            }
            else
            {
                _S2138 = _S1715 == 2U;
            }
            bool _S2251 = environmentMapped_0();
            if(nee_3)
            {
                _S2139 = !_S2127;
            }
            else
            {
                _S2139 = false;
            }
            if(_S2139)
            {
                collides_1 = !wrong_side_0;
            }
            else
            {
                collides_1 = false;
            }
            if(collides_1)
            {
                _S2140 = ((&lobe_6)->pdf) > 0.0f;
            }
            else
            {
                _S2140 = false;
            }
            if(_S2140)
            {
                if(_S1994)
                {
                    _S2141 = _S2136;
                }
                else
                {
                    _S2141 = false;
                }
                if(_S2141)
                {
                    if(_S2138)
                    {
                        _S2142 = true;
                    }
                    else
                    {
                        if(_S2002)
                        {
                            _S2142 = _S1717;
                        }
                        else
                        {
                            _S2142 = false;
                        }
                        if(_S2142)
                        {
                            _S2143 = _S2251;
                        }
                        else
                        {
                            _S2143 = false;
                        }
                        _S2142 = _S2143;
                    }
                }
                else
                {
                    _S2142 = false;
                }
                if(_S2142)
                {
                    _S2143 = true;
                }
                else
                {
                    bool _S2252 = !_S1994;
                    if(_S2252)
                    {
                        _S2143 = b_7 < last_b_0;
                    }
                    else
                    {
                        _S2143 = false;
                    }
                    if(_S2143)
                    {
                        bool _S2253 = !passes_0;
                        if(_S2253)
                        {
                            diffused_1 = true;
                        }
                        else
                        {
                            if(_S2137)
                            {
                                if(_S2138)
                                {
                                    diffused_1 = true;
                                }
                                else
                                {
                                    bool _S2254 = _S1714 == 3U;
                                    if(_S2254)
                                    {
                                        diffused_1 = _S2251;
                                    }
                                    else
                                    {
                                        diffused_1 = false;
                                    }
                                }
                            }
                            else
                            {
                                diffused_1 = false;
                            }
                        }
                    }
                    else
                    {
                        diffused_1 = false;
                    }
                    _S2143 = diffused_1;
                }
                _S2141 = _S2143;
            }
            else
            {
                _S2141 = false;
            }
            float _S2255 = (&lobe_6)->pdf;
            if(_S1950)
            {
                _S2142 = _S2242;
            }
            else
            {
                _S2142 = false;
            }
            if(_S2142)
            {
                if(_S2141)
                {
                    _S2143 = true;
                }
                else
                {
                    _S2143 = _S1743 < 4.294967296e+09f;
                }
            }
            else
            {
                _S2143 = false;
            }
            if(_S2143)
            {
                if(refracted_9)
                {
                    diffused_1 = true;
                }
                else
                {
                    BSDFMaterial _S2256 = material_33;
                    bool _S2257 = isTranslucent_0(&_S2256);
                    if(_S2257)
                    {
                        diffused_1 = _S2237;
                    }
                    else
                    {
                        diffused_1 = false;
                    }
                    if(diffused_1)
                    {
                        _S2144 = (dot_0((&surface_11)->smooth_n, throughput_9) * _S1914) < 0.0f;
                    }
                    else
                    {
                        _S2144 = false;
                    }
                    diffused_1 = _S2144;
                }
                float _S2258 = closuresDensity_0((&ray_3)->unit_direction, throughput_9, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S1936, _S1947.x, _S1947.y, diffused_1, (&surface_11)->random_state);
                spread_4 = _S2258;
            }
            else
            {
                spread_4 = _S2255;
            }
            if(nee_3)
            {
                diffused_1 = !_S2127;
            }
            else
            {
                diffused_1 = false;
            }
            if(diffused_1)
            {
                _S2144 = !wrong_side_0;
            }
            else
            {
                _S2144 = false;
            }
            if(_S2144)
            {
                float3  _S2259 = (&surface_11)->smooth_n;
                float3  _S2260 = - (&surface_11)->smooth_n;
                float3  _S2261 = _slang_select(_S2135, _S2260,_S2259);
                float3  _S2262 = (&ray_3)->origin;
                float3  _S2263 = (&surface_11)->smooth_n;
                float3  _S2264 = _slang_select(_S1944, _S1709,_S2263);
                NEEVertex _S2265 = NEEVertex_x24init_0(false, spread_4, _S2262, _S2264, (&ray_3)->origin + make_float3 ((&surface_11)->geometry_offset) * _S2261);
                nee_vertex_1 = _S2265;
            }
            else
            {
                if(_S1940)
                {
                    _S2145 = true;
                }
                else
                {
                    _S2145 = counts_9 != 1U;
                }
                if(_S2145)
                {
                    _S2146 = true;
                }
                else
                {
                    _S2146 = (_S1947.x) != (_S1947.y);
                }
                if(_S2146)
                {
                    (&nee_vertex_1)->none = true;
                }
            }
            if(_S1994)
            {
                bool _S2266 = !_S2136;
                if(_S2266)
                {
                    return _S1710;
                }
                bool _S2267 = _S1715 != 1U;
                if(_S2267)
                {
                    _S2145 = _S1715 != 2U;
                }
                else
                {
                    _S2145 = false;
                }
                if(_S2145)
                {
                    if(_S2002)
                    {
                        passed_0 = _S1717;
                    }
                    else
                    {
                        passed_0 = false;
                    }
                    if(passed_0)
                    {
                        float _S2268 = _slang_select(nee_3, spread_4,0.0f);
                        float _S2269 = escapeWeight_0(_S2268, _S2154);
                        density_15 = _S2269;
                    }
                    else
                    {
                        density_15 = 1.0f;
                    }
                    bool _S2270 = _S1713 < _S1712;
                    if(_S2270)
                    {
                        bool _S2271 = suffixWithin(counts_7, r_11->bounces, limits_2);
                        passed_0 = !_S2271;
                    }
                    else
                    {
                        passed_0 = false;
                    }
                    if(passed_0)
                    {
                        return _S1710;
                    }
                    bool _S2272 = blurs(_S1743, (F32_min((min_pdf_2), (spread_4))));
                    if(_S2270)
                    {
                        if(_S2272)
                        {
                            passed_0 = true;
                        }
                        else
                        {
                            uint _S2273 = extractBits_0(r_11->bounces, 31U, 1U);
                            passed_0 = _S2273 == 1U;
                        }
                    }
                    else
                    {
                        passed_0 = false;
                    }
                    if(passed_0)
                    {
                        return _S1710;
                    }
                    return Shift_x24init_0(throughput_7 * ((&lobe_6)->throughput * make_float3 ((&lobe_6)->pdf)) * r_11->radiance * make_float3 (density_15) / make_float3 (r_11->jac), density_13 * (&lobe_6)->pdf / r_11->jac);
                }
                float3  _S2274 = throughput_7 * make_float3 ((&lobe_6)->pdf);
                float _S2275 = density_13 * (&lobe_6)->pdf;
                throughput_10 = _S2274;
                density_15 = _S2275;
            }
            else
            {
                throughput_10 = throughput_7;
                density_15 = density_13;
            }
            uint _S2276 = (fcptLayers((hit_4)));
            bool _S2277 = _S2276 > 1U;
            if(_S2277)
            {
                _S2145 = (counts_9 == 1U) != passed_0;
            }
            else
            {
                _S2145 = false;
            }
            if(passes_0)
            {
                _S2146 = _S2145;
            }
            else
            {
                _S2146 = false;
            }
            if(_S2146)
            {
                return _S1710;
            }
            if(replay_2)
            {
                _S2147 = b_7 <= _S1721;
            }
            else
            {
                _S2147 = false;
            }
            if(_S2147)
            {
                _S2148 = _S1913;
            }
            else
            {
                _S2148 = false;
            }
            if(_S2148)
            {
                _S2149 = _S2136;
            }
            else
            {
                _S2149 = false;
            }
            if(_S2149)
            {
                _S2150 = true;
            }
            else
            {
                if(passes_0)
                {
                    _S2150 = !_S2137;
                }
                else
                {
                    _S2150 = false;
                }
            }
            if(_S2150)
            {
                return _S1710;
            }
            if(passes_0)
            {
                float3  _S2278 = throughput_10 * ((&lobe_6)->throughput * make_float3 ((&lobe_6)->pdf));
                float _S2279 = (&lobe_6)->pdf;
                throughput_11 = _S2278;
                density_16 = _S2279;
            }
            else
            {
                float3  _S2280 = throughput_10 * max_0((&lobe_6)->throughput, _S1709);
                throughput_11 = _S2280;
                density_16 = density_15;
            }
            bool _S2281;
            if(_S1966)
            {
                _S2281 = !_S1981;
            }
            else
            {
                _S2281 = false;
            }
            bool _S2282;
            if(_S2281)
            {
                _S2282 = _S1913;
            }
            else
            {
                _S2282 = false;
            }
            bool _S2283;
            if(_S2282)
            {
                _S2283 = _S2136;
            }
            else
            {
                _S2283 = false;
            }
            if(_S2283)
            {
                chain_1 = here_0;
                uint _S2284 = insertBits_0((&chain_1)->path, counts_9, 18U, 3U);
                uint _S2285 = _slang_select(nee_3, 1U,0U);
                uint _S2286 = insertBits_0(_S2284, _S2285, 21U, 1U);
                (&chain_1)->path = _S2286;
                float _S2287 = (&chain_1)->jac * (&lobe_6)->pdf;
                (&chain_1)->jac = _S2287;
                (&chain_1)->dir = throughput_9;
                uint _S2288 = counts_7 & 3749574623U;
                (&chain_1)->bounces = _S2288;
                chain_throughput_2 = throughput_11;
            }
            else
            {
                chain_throughput_2 = chain_throughput_1;
            }
            Vertex _S2289 = Vertex_x24init_0(_S2137, counts_9, (&lobe_6)->pdf, (F32_abs((dot_0((&surface_11)->geometry_n, throughput_9)))), is_inside_6);
            prev_1 = _S2289;
            bool _S2290 = !_S2127;
            bool _S2291;
            if(_S2290)
            {
                _S2291 = !straight_0;
            }
            else
            {
                _S2291 = false;
            }
            bool _S2292;
            if(_S2291)
            {
                _S2292 = !_S2145;
            }
            else
            {
                _S2292 = false;
            }
            if(_S2292)
            {
                float _S2293 = (F32_min((min_pdf_2), (spread_4)));
                min_pdf_4 = _S2293;
            }
            else
            {
                min_pdf_4 = min_pdf_2;
            }
            bool _S2294 = !straight_0;
            bool _S2295;
            if(_S2294)
            {
                _S2295 = !_S2145;
            }
            else
            {
                _S2295 = false;
            }
            if(_S2295)
            {
                uint _S2296 = bounceKind(counts_9, _S2135);
                uint _S2297 = taken(counts_7, _S2296);
                counts_10 = _S2297;
                diffused_2 = _S2126;
            }
            else
            {
                counts_10 = counts_7;
                diffused_2 = diffused_0;
            }
            bool _S2298 = counts_9 == 1U;
            bool _S2299;
            if(_S2298)
            {
                _S2299 = (_S1947.x) == (_S1947.y);
            }
            else
            {
                _S2299 = false;
            }
            float sky_pdf_4 = _slang_select(_S2299, sky_pdf_1,spread_4);
            float _S2300 = _slang_select(_S1940, 0.0f,sky_pdf_4);
            float _S2301 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_6)->pdf))))), (3.14159274101257324f)));
            float _S2302 = _slang_select(_S2290, _S2301,0.0f);
            float _S2303 = spread_1 + _S2302;
            bool _S2304;
            if(refracted_9)
            {
                _S2304 = !_S2135;
            }
            else
            {
                _S2304 = false;
            }
            bool is_inside_7;
            if(_S2304)
            {
                bool _S2305 = !is_inside_6;
                is_inside_7 = _S2305;
            }
            else
            {
                is_inside_7 = is_inside_6;
            }
            FKSurface _S2306 = surface_11;
            bool _S2307 = boundsVolume_0(&_S2306);
            bool _S2308;
            if(_S2307)
            {
                _S2308 = !_S2145;
            }
            else
            {
                _S2308 = false;
            }
            if(_S2308)
            {
                FKSurface faced_2 = surface_11;
                float3  _S2309 = (&surface_11)->geometry_n;
                float3  _S2310 = - (&surface_11)->geometry_n;
                float3  _S2311 = _slang_select(turned_1, _S2310,_S2309);
                (&faced_2)->geometry_n = _S2311;
                FKMedium _S2312 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S2313 = (fcptOutsideMedium((hit_4)));
                FKSurface _S2314 = faced_2;
                FKMedium _S2315 = _S2312;
                FKMedium _S2316 = _S2313;
                MediumSides _S2317 = mediumSides_0(&_S2314, &_S2315, filling_2, (&ray_3)->unit_direction, &_S2316);
                bool _S2318 = ((dot_0(throughput_9, (&surface_11)->geometry_n)) > 0.0f) == ((dot_0((&surface_11)->geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S2319 = _slang_select(_S2318, _S2317.front.scatter,_S2317.behind.scatter);
                scatter_in_0 = _S2319;
                float3  _S2320 = scatter_in_0;
                float _S2321 = upsample(scatter_in_0, wavelength_15);
                float3  _S2322 = make_float3 (_S2321);
                float3  _S2323 = _slang_select(_S1989, _S2322,_S2320);
                scatter_in_0 = _S2323;
                float3  _S2324 = _slang_select(_S2318, _S2317.front.extinction,_S2317.behind.extinction);
                extinction_in_0 = _S2324;
                float3  _S2325 = extinction_in_0;
                float _S2326 = upsample(extinction_in_0, wavelength_15);
                float3  _S2327 = make_float3 (_S2326);
                float3  _S2328 = _slang_select(_S1989, _S2327,_S2325);
                extinction_in_0 = _S2328;
                float _S2329 = _slang_select(_S2318, _S2317.front.g,_S2317.behind.g);
                g_in_0 = _S2329;
                uint _S2330 = _S2317.fillings.x;
                uint _S2331 = _S2317.fillings.y;
                uint _S2332 = _slang_select(_S2318, _S2331,_S2330);
                bool _S2333 = (fcptVaryingUsed());
                uint _S2334 = _slang_select(_S2333, _S2332,4294967295U);
                filling_2 = _S2334;
            }
            (&ray_3)->unit_direction = throughput_9;
            bool _S2335 = !_S2145;
            if(_S2335)
            {
                float _S2336 = (&surface_11)->geometry_offset;
                float _S2337 = _slang_select(straight_0, 0.0f,_S2336);
                float3  _S2338 = (&surface_11)->smooth_n;
                float3  _S2339 = - (&surface_11)->smooth_n;
                bool _S2340 = is_inside_7 != _S2135;
                float3  _S2341 = _slang_select(_S2340, _S2339,_S2338);
                float3  _S2342 = (&ray_3)->origin + make_float3 (_S2337) * _S2341;
                (&ray_3)->origin = _S2342;
            }
            passes_0 = _S2145;
            throughput_10 = throughput_11;
            chain_throughput_1 = chain_throughput_2;
            density_15 = density_16;
            viewed_1 = _S2131;
            sky_pdf_3 = _S2300;
            spread_4 = _S2303;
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
        bool _S2343 = !scatter_2;
        if(_S2343)
        {
            refracted_9 = true;
        }
        else
        {
            refracted_9 = straight_0;
        }
        if(refracted_9)
        {
            _S2041 = true;
        }
        else
        {
            _S2041 = passes_0;
        }
        if(_S2041)
        {
            _S2125 = last_b_0 < 30U;
        }
        else
        {
            _S2125 = false;
        }
        if(_S2125)
        {
            uint last_b_1 = last_b_0 + 1U;
            last_b_0 = last_b_1;
        }
        if(_S2343)
        {
            wrong_side_0 = true;
        }
        else
        {
            wrong_side_0 = straight_0;
        }
        if(wrong_side_0)
        {
            uint _S2344 = counted(counts_10, 24U);
            counts_9 = _S2344;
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
        bool _S2345 = b_7 >= last_b_0;
        if(_S2345)
        {
            if(nee_3)
            {
                _S2126 = true;
            }
            else
            {
                _S2126 = _S2343;
            }
        }
        else
        {
            _S2126 = false;
        }
        if(_S1954)
        {
            bool _S2346 = !_S1956;
            last_0 = _S2346;
        }
        else
        {
            last_0 = _S2126;
        }
        if(replay_2)
        {
            _S2127 = last_0;
        }
        else
        {
            _S2127 = false;
        }
        if(_S2127)
        {
            return _S1710;
        }
        if(_S1966)
        {
            if(collides_0)
            {
                float3  _S2347 = pathColor(throughput_10 * emission_1, spectral_weight_1, wavelength_15);
                Reservoir candidate_8 = chain_1;
                uint _S2348 = extractBits_0((&chain_1)->path, 10U, 2U);
                bool _S2349 = _S2348 == 1U;
                if(_S2349)
                {
                    float3  _S2350 = safeDivide(_S2347, chain_throughput_1);
                    (&candidate_8)->radiance = _S2350;
                }
                Reservoir _S2351 = withEnd(candidate_8, 2U, b_7, _S2347, counts_9);
                offer(sel_8, _S2351, _S2347 * make_float3 (scale_4) / make_float3 (density_15));
            }
            if(collides_0)
            {
                _S2128 = true;
            }
            else
            {
                _S2128 = scatter_2;
            }
            if(_S2128)
            {
                float _S2352 = survivalProbability(abs_0(throughput_10), density_15);
                density_16 = _S2352;
            }
            else
            {
                density_16 = 1.0f;
            }
            if(last_0)
            {
                _S2129 = true;
            }
            else
            {
                bool _S2353 = density_16 < 1.0f;
                if(_S2353)
                {
                    uint _S2354 = noiseAddress(_S1733, b_7);
                    Random _S2355 = draw(_S2354, 8U);
                    _S2129 = density_16 < (_S2355.value);
                }
                else
                {
                    _S2129 = false;
                }
            }
            if(_S2129)
            {
                break;
            }
            float _S2356 = density_15 * density_16;
            density_16 = _S2356;
        }
        else
        {
            density_16 = density_15;
        }
        uint _S2357 = layer_1 ^ 1U;
        uint _S2358 = _slang_select(passes_0, _S2357,0U);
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
            uint _S2359 = b_10 + 1U;
            raster_1 = _S1869;
            b_7 = _S2359;
            layer_1 = _S2358;
            passed_0 = passes_0;
            diffused_0 = diffused_1;
            continue;
        }
        if(straight_0)
        {
            _S2128 = true;
        }
        else
        {
            _S2128 = _S1940;
        }
        if(_S2128)
        {
            _S2129 = true;
        }
        else
        {
            _S2129 = collides_0;
        }
        bool _S2360 = !_S2129;
        if(_S2360)
        {
            hit_4 = _S2012;
        }
        FKRay _S2361 = ray_3;
        float _S2362 = distance_1(reconnection_0, (&ray_3)->origin) * 1.0010000467300415f;
        if(replay_2)
        {
            _S2130 = _S1995;
        }
        else
        {
            _S2130 = false;
        }
        if(_S2130)
        {
            _S2131 = _S1714 == 1U;
        }
        else
        {
            _S2131 = false;
        }
        float _S2363 = _slang_select(_S2131, _S2362,4.294967296e+09f);
        FKHit _S2364 = (fcptTraverseInstanceBVH((_S2361), (_S1881), (_S2363), (!_S1940), (hit_4), (viewed_1)));
        hit_4 = _S2364;
        if(replay_2)
        {
            _S2132 = _S1995;
        }
        else
        {
            _S2132 = false;
        }
        if(_S2132)
        {
            _S2133 = _S1714 == 1U;
        }
        else
        {
            _S2133 = false;
        }
        if(_S2133)
        {
            _S2134 = ((&hit_4)->instance_index) == (_S1722.instance_index);
        }
        else
        {
            _S2134 = false;
        }
        if(_S2134)
        {
            _S2135 = ((&hit_4)->triangle_index) == (_S1722.triangle_index);
        }
        else
        {
            _S2135 = false;
        }
        if(_S2135)
        {
            (&hit_4)->uv = _S1722.uv;
            float _S2365 = distance_1(reconnection_0, (&ray_3)->origin);
            (&hit_4)->distance = _S2365;
        }
        if(replay_2)
        {
            _S2136 = _S1995;
        }
        else
        {
            _S2136 = false;
        }
        if(_S2136)
        {
            _S2137 = _S1714 == 3U;
        }
        else
        {
            _S2137 = false;
        }
        if(_S2137)
        {
            _S2138 = ((&hit_4)->instance_index) != 4294967295U;
        }
        else
        {
            _S2138 = false;
        }
        if(_S2138)
        {
            return _S1710;
        }
        Reservoir _S2366 = chain_1;
        uint _S2367 = filling_2;
        for(;;)
        {
            bool _S2368 = (fcptVaryingUsed());
            if(_S2368)
            {
                _S2139 = _S2367 != 4294967295U;
            }
            else
            {
                _S2139 = false;
            }
            if(_S2139)
            {
                float _S2369 = (fcptMajorant((_S2367)));
                bool _S2370 = _S2369 > 0.0f;
                collides_1 = _S2370;
            }
            else
            {
                bool _S2371 = any_1(scatter_in_0 > make_float3 (0.0f));
                collides_1 = _S2371;
            }
            if(replay_2)
            {
                _S2140 = _S1995;
            }
            else
            {
                _S2140 = false;
            }
            if(_S2140)
            {
                _S2141 = _S1714 == 1U;
            }
            else
            {
                _S2141 = false;
            }
            if(_S2141)
            {
                _S2142 = collides_1;
            }
            else
            {
                _S2142 = false;
            }
            if(_S2142)
            {
                ended_0 = _S1710;
                diffused_1 = diffused_2;
                min_pdf_3 = min_pdf_4;
                counts_8 = counts_9;
                sky_pdf_2 = sky_pdf_3;
                spread_2 = spread_4;
                width_4 = width_3;
                density_12 = density_16;
                throughput_9 = throughput_10;
                b_10 = b_7;
                _S2143 = true;
                break;
            }
            bool _S2372 = (&prev_1)->rough;
            if(_S2372)
            {
                _S2143 = !collides_1;
            }
            else
            {
                _S2143 = false;
            }
            (&prev_1)->rough = _S2143;
            uint _S2373 = b_7 + 320U;
            bool _S2374 = b_7 == 4294967295U;
            uint _S2375 = _slang_select(_S2374, 384U,_S2373);
            uint _S2376 = stream(_S1733, _S2375);
            uint tracking_1 = _S2376;
            weight_2 = throughput_4;
            glowed_0 = _S1709;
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
                    _S1708 = int(2);
                    break;
                }
                float _S2377 = (&hit_4)->distance;
                if(_S2139)
                {
                    float3  _S2378 = (&ray_3)->origin;
                    float3  _S2379 = (&ray_3)->unit_direction;
                    float _S2380 = (&hit_4)->distance;
                    bool _S2381 = b_10 == 4294967295U;
                    uint _S2382 = _slang_select(_S2381, 0U,b_10);
                    uint _S2383 = (&prev_1)->lobe;
                    uint _S2384 = _slang_select(_S2381, 3U,_S2383);
                    float _S2385 = (fcptTrackMedium((_S2367), (_S2378), (_S2379), (_S2380), (&tracking_1), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S2382), (_S2384), (_S2381)));
                    spread_3 = _S2385;
                }
                else
                {
                    if(collides_1)
                    {
                        uint _S2386 = noiseAddress(_S1733, b_10);
                        Random _S2387 = draw(_S2386, 10U);
                        float _S2388 = 3.0f * _S2387.value;
                        uint _S2389 = (U32_min((uint(_S2388)), (2U)));
                        float _S2390 = - (F32_log((1.0f - (_S2388 - float(_S2389))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S2389);
                        spread_3 = _S2390;
                    }
                    else
                    {
                        spread_3 = _S2377;
                    }
                }
                bool _S2391 = !(spread_3 < ((&hit_4)->distance));
                if(_S2391)
                {
                    _S1708 = int(2);
                    break;
                }
                fcptScattered((scatter_in_0), (extinction_in_0));
                if(_S2139)
                {
                    _S2144 = _S1966;
                }
                else
                {
                    _S2144 = false;
                }
                if(_S2144)
                {
                    _S2145 = (b_10 + 1U) <= last_b_0;
                }
                else
                {
                    _S2145 = false;
                }
                if(_S2145)
                {
                    float3  _S2392 = pathColor(throughput_11 * glowed_0, spectral_weight_1, wavelength_15);
                    float3  _S2393 = _S2392 / make_float3 (density_12);
                    float3  _S2394 = sel_8->glow + _S2393;
                    sel_8->glow = _S2394;
                }
                else
                {
                }
                glowed_0 = _S1709;
                uint b_11 = b_10 + 1U;
                bool _S2395 = b_11 > last_b_0;
                if(_S2395)
                {
                    _S2146 = true;
                }
                else
                {
                    bool _S2396 = withinLimits(counts_8, limits_2);
                    _S2146 = !_S2396;
                }
                if(_S2146)
                {
                    _S1708 = int(1);
                    ended_0 = _S1710;
                    spread_3 = spread_2;
                    width_5 = width_4;
                    throughput_9 = throughput_11;
                    b_8 = b_11;
                    break;
                }
                float3  _S2397 = (&ray_3)->origin + make_float3 (spread_3) * (&ray_3)->unit_direction;
                (&ray_3)->origin = _S2397;
                bool _S2398 = !_S2139;
                if(_S2398)
                {
                    float3  _S2399 = flightWeight_0(scatter_in_0, extinction_in_0, spread_3, true);
                    float3  _S2400 = throughput_11 * _S2399;
                    throughput_9 = _S2400;
                }
                else
                {
                    if(_S1989)
                    {
                        float _S2401 = upsample(weight_2, wavelength_15);
                        float3  _S2402 = throughput_11 * make_float3 (_S2401);
                        throughput_9 = _S2402;
                    }
                    else
                    {
                        float3  _S2403 = throughput_11 * weight_2;
                        throughput_9 = _S2403;
                    }
                }
                uint _S2404 = stream(_S1733, b_11 + 320U);
                tracking_1 = _S2404;
                weight_2 = throughput_4;
                float width_8 = width_4 + spread_2 * spread_3;
                float _S2405 = spread_2 + 3.14159274101257324f;
                if(_S1966)
                {
                    _S2147 = true;
                }
                else
                {
                    bool _S2406 = b_11 == _S1721;
                    if(_S2406)
                    {
                        _S2147 = _S2398;
                    }
                    else
                    {
                        _S2147 = false;
                    }
                }
                if(_S2147)
                {
                    float3  _S2407 = (&ray_3)->origin;
                    float3  _S2408 = (&ray_3)->unit_direction;
                    float3  _S2409 = (&ray_3)->unit_direction;
                    uint _S2410 = noiseAddress(_S1733, b_11);
                    float3  _S2411 = extinction_in_0;
                    float3  _S2412 = extinction_in_0;
                    uint2  _S2413 = make_uint2 (_S2367);
                    float3  _S2414 = (&ray_3)->unit_direction;
                    uint _S2415 = arrivalLobe_0(b_11, (&prev_1)->lobe);
                    FKHit _S2416 = _S2012;
                    ShadowContext _S2417 = ShadowContext_x24init_0(_S2411, _S2412, _S2413, _S2414, b_11, _S2415, false, spread_3, width_8, &_S2416, false);
                    ShadowContext _S2418 = _S2417;
                    TreeSample _S2419 = sampleLightTree_0(_S2407, _S2408, _S2409, 0.0f, true, _S2410, &_S2418);
                    float _S2420 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S2419.dir));
                    bool _S2421 = b_11 < last_b_0;
                    if(_S2421)
                    {
                        _S2148 = (_S2419.density) > 0.0f;
                    }
                    else
                    {
                        _S2148 = false;
                    }
                    float _S2422 = _slang_select(_S2148, _S2420,0.0f);
                    float3  _S2423 = throughput_9 * _S2419.radiance;
                    float _S2424 = powerHeuristic(_S2419.density, _S2422);
                    float3  _S2425 = pathColor(_S2423 * make_float3 (_S2420 * _S2424), spectral_weight_1, wavelength_15);
                    f_15 = _S2425;
                }
                else
                {
                    f_15 = _S1709;
                }
                if(replay_2)
                {
                    _S2148 = b_11 == _S1721;
                }
                else
                {
                    _S2148 = false;
                }
                if(_S2148)
                {
                    bool _S2426 = _S1714 == 2U;
                    if(_S2426)
                    {
                        float _S2427 = resamplingTarget(f_15);
                        _S2149 = _S2427 > 0.0f;
                    }
                    else
                    {
                        _S2149 = false;
                    }
                    if(_S2149)
                    {
                        Shift _S2428 = Shift_x24init_0(f_15, 1.0f);
                        _S1708 = int(1);
                        ended_0 = _S2428;
                        spread_3 = _S2405;
                        width_5 = width_8;
                        b_8 = b_11;
                        break;
                    }
                    _S1708 = int(1);
                    ended_0 = _S1710;
                    spread_3 = _S2405;
                    width_5 = width_8;
                    b_8 = b_11;
                    break;
                }
                if(replay_2)
                {
                    _S2149 = b_11 >= last_b_0;
                }
                else
                {
                    _S2149 = false;
                }
                if(_S2149)
                {
                    _S1708 = int(1);
                    ended_0 = _S1710;
                    spread_3 = _S2405;
                    width_5 = width_8;
                    b_8 = b_11;
                    break;
                }
                if(_S1966)
                {
                    Reservoir candidate_9 = _S2366;
                    uint _S2429 = extractBits_0(_S2366.path, 24U, 8U);
                    uint _S2430 = insertBits_0(0U, _S2429, 24U, 8U);
                    uint _S2431 = extractBits_0(_S2366.path, 10U, 2U);
                    bool _S2432 = _S2431 == 1U;
                    if(_S2432)
                    {
                        float3  _S2433 = safeDivide(f_15, chain_throughput_1);
                        (&candidate_9)->radiance = _S2433;
                        bool _S2434 = blurs(_S1743, min_pdf_3);
                        uint _S2435 = suffixBounces(counts_8, _S2366.bounces, false, _S2434);
                        (&candidate_9)->bounces = _S2435;
                    }
                    else
                    {
                        uint _S2436 = insertBits_0(_S2430, b_11 + 1U, 5U, 5U);
                        uint _S2437 = insertBits_0(_S2436, 2U, 10U, 2U);
                        (&candidate_9)->path = _S2437;
                    }
                    Reservoir _S2438 = withEnd(candidate_9, 0U, b_11, f_15, counts_8);
                    offer(sel_8, _S2438, f_15 * make_float3 (scale_4) / make_float3 (density_12));
                    float _S2439 = survivalProbability(abs_0(throughput_9), density_12);
                    bool _S2440 = b_11 >= last_b_0;
                    if(_S2440)
                    {
                        _S2150 = true;
                    }
                    else
                    {
                        bool _S2441 = _S2439 < 1.0f;
                        if(_S2441)
                        {
                            uint _S2442 = noiseAddress(_S1733, b_11);
                            Random _S2443 = draw(_S2442, 8U);
                            _S2150 = _S2439 < (_S2443.value);
                        }
                        else
                        {
                            _S2150 = false;
                        }
                    }
                    if(_S2150)
                    {
                        _S1708 = int(1);
                        ended_0 = _S1710;
                        spread_3 = _S2405;
                        width_5 = width_8;
                        b_8 = b_11;
                        break;
                    }
                    float _S2444 = density_12 * _S2439;
                    density_12 = _S2444;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S2445 = noiseAddress(_S1733, b_11);
                float3  _S2446 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S2445, &phase_pdf_1);
                (&ray_3)->unit_direction = _S2446;
                uint _S2447 = taken(counts_8, 18U);
                float _S2448 = (F32_min((min_pdf_3), (phase_pdf_1)));
                NEEVertex _S2449 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_3)->origin, _S1709, (&ray_3)->origin);
                nee_vertex_1 = _S2449;
                Vertex _S2450 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_5);
                prev_1 = _S2450;
                float _S2451 = (&prev_1)->pdf;
                FKRay _S2452 = ray_3;
                FKHit _S2453 = (fcptTraverseInstanceBVH((_S2452), (true), (4.294967296e+09f), (false), (_S2012), (false)));
                hit_4 = _S2453;
                b_10 = b_11;
                throughput_11 = throughput_9;
                counts_8 = _S2447;
                spread_2 = _S2405;
                width_4 = width_8;
                min_pdf_3 = _S2448;
                diffused_1 = false;
                sky_pdf_2 = _S2451;
            }
            if(_S1708 != int(2))
            {
                spread_2 = spread_3;
                width_4 = width_5;
                b_10 = b_8;
                _S2143 = true;
                break;
            }
            ended_0 = _S1710;
            throughput_9 = throughput_11;
            _S2143 = false;
            break;
        }
        if(_S2143)
        {
            return ended_0;
        }
        if(viewed_1)
        {
            _S2144 = b_10 == b_7;
        }
        else
        {
            _S2144 = false;
        }
        bool _S2454 = ((&hit_4)->instance_index) == 4294967295U;
        if(_S2454)
        {
            bool _S2455 = b_10 > last_b_0;
            if(_S2455)
            {
                passed_0 = !straight_0;
            }
            else
            {
                passed_0 = false;
            }
            if(passed_0)
            {
                return _S1710;
            }
            bool _S2456 = blurs(_S1743, min_pdf_3);
            Reservoir _S2457 = chain_1;
            FKRay _S2458 = ray_3;
            Vertex _S2459 = prev_1;
            NEEVertex _S2460 = nee_vertex_1;
            Shift _S2461 = escape_0(r_11, replay_2, _S1721, _S1714, _S1712, _S1715, scale_4, _S1735, &_S2457, chain_throughput_1, b_10, &_S2458, throughput_9, density_12, &_S2459, &_S2460, sky_pdf_2, spectral_weight_1, wavelength_15, counts_8, _S2456, sel_8);
            return _S2461;
        }
        FKHit _S2462 = hit_4;
        uint _S2463 = filling_2;
        float3  _S2464 = scatter_in_0;
        float3  _S2465 = extinction_in_0;
        float3  _S2466 = weight_2;
        float3  _S2467 = glowed_0;
        bool _S2468 = b_10 >= last_b_0;
        float3  _S2469 = _slang_select(_S2468, _S1709,_S2467);
        float3  _S2470 = (&ray_3)->origin + make_float3 (_S2462.distance) * (&ray_3)->unit_direction;
        (&ray_3)->origin = _S2470;
        bool _S2471 = (fcptVaryingUsed());
        if(_S2471)
        {
            _S2145 = _S2463 != 4294967295U;
        }
        else
        {
            _S2145 = false;
        }
        if(_S2145)
        {
            if(_S1966)
            {
                float3  _S2472 = pathColor(throughput_9 * _S2469, spectral_weight_1, wavelength_15);
                float3  _S2473 = _S2472 / make_float3 (density_12);
                float3  _S2474 = sel_8->glow + _S2473;
                sel_8->glow = _S2474;
            }
            else
            {
            }
            float3  _S2475 = throughput_9 * _S2466;
            throughput_11 = _S2475;
        }
        else
        {
            bool _S2476 = any_1(_S2465 > _S1709);
            if(_S2476)
            {
                float3  _S2477 = flightWeight_0(_S2464, _S2465, _S2462.distance, false);
                float3  _S2478 = throughput_9 * _S2477;
                throughput_11 = _S2478;
            }
            else
            {
                throughput_11 = throughput_9;
            }
        }
        float width_9 = width_4 + spread_2 * _S2462.distance;
        viewed_0 = _S2144;
        width_3 = width_9;
        throughput_3 = throughput_11;
        min_pdf_2 = min_pdf_3;
        counts_7 = counts_8;
        density_11 = density_12;
        sky_pdf_1 = sky_pdf_2;
        spread_1 = spread_2;
        uint _S2359 = b_10 + 1U;
        raster_1 = _S1869;
        b_7 = _S2359;
        layer_1 = _S2358;
        passed_0 = passes_0;
        diffused_0 = diffused_1;
    }
    return _S1710;
}

__device__ static const FixedArray<float, 4>  HAIR_TILTS_0 = { {
    -2.0f, 1.0f, 4.0f, 0.0f
} };
__device__ static const FixedArray<float, 4>  HAIR_WIDTHS_0 = { {
    1.0f, 0.5f, 2.0f, 2.0f
} };
static __device__ float3  tan_0(float3  x_28)
{
    float3  result_17;
    int i_37 = int(0);
    for(;;)
    {
        if(i_37 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_17, i_37) = (F32_tan((_slang_vector_get_element(x_28, i_37))));
        i_37 = i_37 + int(1);
    }
    return result_17;
}

static __device__ float3  acos_0(float3  x_29)
{
    float3  result_18;
    int i_38 = int(0);
    for(;;)
    {
        if(i_38 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_18, i_38) = (F32_acos((_slang_vector_get_element(x_29, i_38))));
        i_38 = i_38 + int(1);
    }
    return result_18;
}

__device__ Random normal_distribution(uint state_4)
{
    Random _S2479 = pcg(state_4);
    Random _S2480 = pcg(_S2479.state);
    float _S2481 = 6.28318548202514648f * _S2479.value;
    float _S2482 = (F32_sqrt((-2.0f * clamp_0((F32_log((_S2480.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S2480.state, _S2482 * (F32_cos((_S2481))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_5, float3  value_2)
{
    RandomSphere _S2483;
    (&_S2483)->state = state_5;
    (&_S2483)->value = value_2;
    return _S2483;
}

__device__ RandomSphere random_sphere(uint state_6)
{
    Random _S2484 = normal_distribution(state_6);
    Random _S2485 = normal_distribution(_S2484.state);
    Random _S2486 = normal_distribution(_S2485.state);
    float3  _S2487 = make_float3 (_S2484.value, _S2485.value, _S2486.value);
    float3  _S2488 = ((((_S2487)) * make_float3(rnorm3df(((_S2487)).x, ((_S2487)).y, ((_S2487)).z))));
    return RandomSphere_x24init_0(_S2486.state, _S2488);
}

__device__ float3  worldToTangent(float3  v_17, float3  n_16)
{
    float3  a_10 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S2489 = (F32_abs((dot_0(n_16, a_10)))) > 0.9999847412109375f;
    float3  a_11;
    if(_S2489)
    {
        float3  _S2490 = make_float3 (1.0f, 0.0f, 0.0f);
        a_11 = _S2490;
    }
    else
    {
        a_11 = a_10;
    }
    float3  _S2491 = cross_0(n_16, a_11);
    float3  _S2492 = ((((_S2491)) * make_float3(rnorm3df(((_S2491)).x, ((_S2491)).y, ((_S2491)).z))));
    float3  _S2493 = cross_0(n_16, _S2492);
    return make_float3 (dot_0(v_17, _S2492), dot_0(v_17, n_16), dot_0(v_17, _S2493));
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_17)
{
    float3  t_12;
    float3  _S2494 = p1_0 - p0_0;
    float3  _S2495 = p2_0 - p0_0;
    float2  _S2496 = uv1_0 - uv0_0;
    float2  _S2497 = uv2_0 - uv0_0;
    float _S2498 = _S2496.x;
    float _S2499 = _S2497.y;
    float _S2500 = _S2496.y;
    float _S2501 = _S2497.x;
    float _S2502 = _S2498 * _S2499 - _S2500 * _S2501;
    float _S2503 = 1.0f / _S2502;
    float3  t_13 = (_S2494 * make_float3 (_S2499) - _S2495 * make_float3 (_S2500)) * make_float3 (_S2503);
    float3  _S2504 = (_S2495 * make_float3 (_S2498) - _S2494 * make_float3 (_S2501)) * make_float3 (_S2503);
    for(;;)
    {
        float3  _S2505 = t_13 - n_17 * make_float3 (dot_0(n_17, t_13));
        bool _S2506 = (dot_0(_S2505, _S2505)) > 0.0f;
        if(_S2506)
        {
            float3  _S2507 = ((((_S2505)) * make_float3(rnorm3df(((_S2505)).x, ((_S2505)).y, ((_S2505)).z))));
            t_12 = _S2507;
            break;
        }
        float3  _S2508 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_17);
        float3  _S2509 = ((((_S2508)) * make_float3(rnorm3df(((_S2508)).x, ((_S2508)).y, ((_S2508)).z))));
        t_12 = _S2509;
        break;
    }
    bool _S2510 = (dot_0(cross_0(n_17, t_12), _S2504)) > 0.0f;
    if(_S2510)
    {
        float3  _S2511 = negate_0(t_12);
        t_12 = _S2511;
    }
    float3  _S2512 = cross_0(n_17, t_12);
    return makeMatrix<float, 3, 3> (t_12, _S2512, n_17);
}

__device__ float3  tangentToWorldNormalMap(float3  v_18, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_18, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_5, float3  uvw_0, float3  position_1)
{
    float3  _S2513 = t1_0 - t0_0;
    float3  _S2514 = t2_2 - t0_0;
    float3  _S2515 = t2_2 - t1_0;
    float _S2516 = (F32_min((length_0(_S2513)), ((F32_min((length_0(_S2514)), (length_0(_S2515)))))));
    float3  _S2517 = make_float3 (distance_1(position_1, t0_0), distance_1(position_1, t1_0), distance_1(position_1, t2_2));
    float3  _S2518 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S2519 = dot_0(geometry_n_5, _S2518);
    float3  _S2520 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S2521 = dot_0(geometry_n_5, _S2520);
    float3  _S2522 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S2523 = acos_0(min_1(abs_0(make_float3 (_S2519, _S2521, dot_0(geometry_n_5, _S2522))), make_float3 (1.0f)));
    float3  _S2524 = clamp_1(tan_0(_S2523), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_0(dot_0(_S2517 * _S2524, uvw_0), 0.0f, _S2516 * 0.125f);
}

__device__ bool passesLight(float transmission_2, float3  translucent_1)
{
    bool _S2525 = transmission_2 > 0.0f;
    bool _S2526;
    if(_S2525)
    {
        _S2526 = true;
    }
    else
    {
        float _S2527 = rgb_to_greyscale(translucent_1);
        _S2526 = _S2527 > 0.0f;
    }
    return _S2526;
}

__device__ Weights normalWeights(float3  in_dir_17, float3  n_18, BSDFMaterial material_34, float eta_i_14, float eta_o_13)
{
    float3  _S2528 = negate_0(in_dir_17);
    float _S2529 = sign_0(dot_0(n_18, _S2528));
    float3  _S2530 = n_18 * make_float3 (_S2529);
    CoatFrame _S2531 = coatFrame(material_34, _S2530);
    float3  _S2532 = make_float3 (0.0f);
    bool _S2533 = (material_34.coat) > 0.0f;
    float3  _S2534 = _slang_select(_S2533, _S2531.normal,_S2532);
    AnisotropicFrame _S2535 = anisotropicFrame(material_34, _S2530);
    SheenProfile _S2536 = sheenProfile(_S2528, _S2530, material_34);
    float3  _S2537 = coatSeries(_S2531, material_34);
    Weights _S2538 = lobeWeights(in_dir_17, _S2528, _S2530, _S2530, _S2534, _S2530, _S2534, _S2535, _S2536, _S2531, _S2537, material_34, eta_i_14, eta_o_13);
    return _S2538;
}

__device__ float stratifiedWavelengthU(uint pixel_1, uint n_19, float u_6)
{
    uint _S2539 = wavelengthStratum(pixel_1, n_19);
    return (float(_S2539) + u_6) / 128.0f;
}

__device__ float3  straightThrough(BSDFMaterial material_35)
{
    return make_float3 (material_35.transmission * (1.0f - material_35.metallic)) * sqrt_0(material_35.albedo);
}

__device__ float hairRow(float3  in_dir_18, float3  t_14, float3  out_dir_5, uint p_16, float w_20, float alpha_9, uint nt_0)
{
    uint _S2540 = p_16 % 4U;
    float _S2541 = w_20 * HAIR_WIDTHS_0[_S2540];
    float _S2542 = (F32_asin((clamp_0(dot_0(out_dir_5, t_14), -1.0f, 1.0f)))) - (F32_asin((clamp_0(dot_0(in_dir_18, t_14), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S2540] * alpha_9;
    return ((F32_asinh((_S2542 / _S2541))) / (F32_asinh((3.14159274101257324f / _S2541))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_19, float3  t_15, float3  out_dir_6, uint np_0)
{
    float3  _S2543 = worldToTangent(out_dir_6, t_15);
    float3  _S2544 = worldToTangent(in_dir_19, t_15);
    return (F32_frac((((F32_atan2((_S2543.z), (_S2543.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S2544.z), (1.17549435082228751e-38f - _S2544.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_20, float3  t_16, uint p_17, float row_0, float column_0, float w_21, float alpha_10, uint nt_1, uint np_1)
{
    float3  _S2545 = worldToTangent(in_dir_20, t_16);
    uint _S2546 = p_17 % 4U;
    float _S2547 = w_21 * HAIR_WIDTHS_0[_S2546];
    float _S2548 = (F32_asin((clamp_0(dot_0(in_dir_20, t_16), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S2546] * alpha_10 + _S2547 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S2547))))));
    float _S2549 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S2545.z), (1.17549435082228751e-38f - _S2545.x)));
    float _S2550 = (F32_cos((_S2548)));
    float3  _S2551 = tangentToWorld(make_float3 (_S2550 * (F32_cos((_S2549))), (F32_sin((_S2548))), _S2550 * (F32_sin((_S2549)))), t_16);
    return _S2551;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_20, BSDFMaterial material_36, float coverage_1)
{
    float3  _S2552 = make_float3 (0.0f);
    bool _S2553 = (material_36.ior) == 1.0f;
    float3  through_4;
    if(_S2553)
    {
        float3  _S2554 = straightThrough(material_36);
        through_4 = _S2554;
    }
    else
    {
        through_4 = _S2552;
    }
    CoatFrame _S2555 = coatFrame(material_36, n_20);
    bool _S2556 = (_S2555.ior) > 0.0f;
    if(_S2556)
    {
        float _S2557 = fresnel((F32_abs((dot_0(_S2555.normal, toward_1)))), 1.0f, _S2555.ior);
        float3  _S2558 = mix_0(make_float3 (1.0f), make_float3 (1.0f - _S2557) * material_36.coat_tint, material_36.coat);
        float3  through_5 = through_4 * _S2558;
        through_4 = through_5;
    }
    return through_4 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ SampleBSDF sampleClosures(float3  in_dir_21, float3  n_21, uint offset_7, uint count_10, float wavelength_17, float eta_i_15, float eta_o_14, uint random_init_1)
{
    ClosurePick_0 _S2559 = closuresPick_0(in_dir_21, n_21, offset_7, count_10, wavelength_17, 0.0f, random_init_1);
    float3  _S2560 = make_float3 (0.0f);
    SampleBSDF _S2561 = SampleBSDF_x24init_0(_S2560, _S2560, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S2561;
    bool _S2562 = !((_S2559.total_4) > 0.0f);
    if(_S2562)
    {
        return sample_1;
    }
    SampleBSDF _S2563 = sampleBSDF(in_dir_21, n_21, _S2559.material_26, eta_i_15, eta_o_14, _S2559.facets_4, random_init_1, make_float2 (0.0f));
    sample_1 = _S2563;
    float3  _S2564 = (&sample_1)->throughput * make_float3 (_S2559.total_4);
    (&sample_1)->throughput = _S2564;
    bool _S2565 = count_10 > 1U;
    bool _S2566;
    if(_S2565)
    {
        _S2566 = ((&sample_1)->pdf) > 0.0f;
    }
    else
    {
        _S2566 = false;
    }
    if(_S2566)
    {
        float density_17;
        float3  _S2567 = closuresBSDF(in_dir_21, (&sample_1)->unit_direction, n_21, offset_7, count_10, wavelength_17, 0.0f, 0U, eta_i_15, eta_o_14, (&sample_1)->refracted, random_init_1, &density_17);
        (&sample_1)->pdf = density_17;
    }
    return sample_1;
}

__device__ float rayLight(FKLight light_5, float4  a_row_0, float4  b_row_0, FKRay ray_4, float max_len_1)
{
    float3  a_12 = float3 {a_row_0.x, a_row_0.y, a_row_0.z};
    float3  _S2568 = float3 {b_row_0.x, b_row_0.y, b_row_0.z};
    bool _S2569 = !((dot_0(a_12, a_12)) > 0.0f);
    bool _S2570;
    if(_S2569)
    {
        _S2570 = (a_row_0.w) > 0.0f;
    }
    else
    {
        _S2570 = false;
    }
    float3  a_13;
    float3  b_12;
    if(_S2570)
    {
        Matrix<float, 3, 3>  _S2571 = softDisk(light_5.position, light_5.variance, ray_4.origin);
        float3  _S2572 = _S2571.rows[int(1)] - _S2571.rows[int(0)];
        float3  _S2573 = _S2571.rows[int(2)] - _S2571.rows[int(0)];
        a_13 = _S2572;
        b_12 = _S2573;
    }
    else
    {
        a_13 = a_12;
        b_12 = _S2568;
    }
    float _S2574 = dot_0(a_13, a_13);
    bool _S2575 = !(_S2574 > 0.0f);
    if(_S2575)
    {
        FKRay _S2576 = ray_4;
        float _S2577 = raySphere_0(light_5.position, light_5.variance, &_S2576, max_len_1);
        return _S2577;
    }
    float3  _S2578 = cross_0(a_13, b_12);
    float _S2579 = dot_0(ray_4.unit_direction, _S2578);
    bool _S2580 = !(_S2579 > 0.0f);
    if(_S2580)
    {
        return 4.294967296e+09f;
    }
    float _S2581 = dot_0(light_5.position - ray_4.origin, _S2578) / _S2579;
    bool _S2582 = _S2581 > 0.0000152587890625f;
    if(_S2582)
    {
        _S2570 = _S2581 < max_len_1;
    }
    else
    {
        _S2570 = false;
    }
    bool _S2583 = !_S2570;
    if(_S2583)
    {
        return 4.294967296e+09f;
    }
    float3  _S2584 = ray_4.origin + make_float3 (_S2581) * ray_4.unit_direction - light_5.position;
    float _S2585 = dot_0(_S2584, a_13) / _S2574;
    float _S2586 = dot_0(_S2584, b_12) / dot_0(b_12, b_12);
    float2  _S2587 = make_float2 (_S2585, _S2586);
    float _S2588 = (F32_max((_S2585 * _S2585), (_S2586 * _S2586)));
    float _S2589 = dot_1(_S2587, _S2587);
    bool _S2590 = (a_row_0.w) > 0.0f;
    float _S2591 = _slang_select(_S2590, _S2589,_S2588);
    bool _S2592 = _S2591 <= 1.0f;
    float _S2593 = _slang_select(_S2592, _S2581,4.294967296e+09f);
    return _S2593;
}

__device__ float3  skyBSDF(float3  in_dir_22, float3  dir_17, FKSurface surface_12, BSDFMaterial material_37, float2  eta_4, bool is_inside_8, Facets facets_9, float pdf_7)
{
    FKSurface _S2594 = surface_12;
    BSDFMaterial _S2595 = material_37;
    Facets _S2596 = facets_9;
    FixedArray<float3 , 6>  terms_8;
    FixedArray<float, 6>  pdfs_10;
    float3  _S2597 = skyLobes_0(in_dir_22, dir_17, &_S2594, &_S2595, eta_4, is_inside_8, &_S2596, pdf_7, 0U, true, &terms_8, &pdfs_10);
    return _S2597;
}

__device__ Shift walk_hook(Domain dom_9, Reservoir r_12, bool replay_3, float scale_5, Selection * sel_9)
{
    Domain _S2598 = dom_9;
    Reservoir _S2599 = r_12;
    Shift _S2600 = walk_0(&_S2598, &_S2599, replay_3, scale_5, sel_9);
    return _S2600;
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

__device__ uint noiseWhite(uint x_30, uint y_6, uint t_17, uint size_1)
{
    FixedArray<uint, 4>  ranks_0;
    uint i_39 = 0U;
    for(;;)
    {
        if(i_39 < 4U)
        {
        }
        else
        {
            break;
        }
        uint _S2601 = size_1 - 1U;
        uint _S2602 = (x_30 + size_1 / 2U) & _S2601;
        bool _S2603 = i_39 < 2U;
        uint _S2604 = _slang_select(_S2603, x_30,_S2602);
        uint l_5 = _S2604;
        uint r_13 = y_6;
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
            uint _S2605 = hash(((r_13 ^ (t_17 << 16U)) ^ (k_17 << 28U)) ^ ((i_39 & 1U) << 31U));
            uint _S2606 = l_5 ^ (_S2605 & _S2601);
            uint k_18 = k_17 + 1U;
            l_5 = r_13;
            r_13 = _S2606;
            k_17 = k_18;
        }
        uint _S2607 = l_5 + r_13 * size_1;
        uint _S2608 = size_1 * size_1;
        bool _S2609 = _S2608 >= 65536U;
        if(_S2609)
        {
            uint _S2610 = _S2607 / (_S2608 / 65536U);
            ranks_0[i_39] = _S2610;
        }
        else
        {
            uint _S2611 = 65536U / _S2608;
            uint _S2612 = _S2607 * _S2611;
            ranks_0[i_39] = _S2612;
        }
        uint i_40 = i_39 + 1U;
        i_39 = i_40;
    }
    bool _S2613 = (ranks_0[int(0)]) == 65535U;
    bool _S2614;
    if(_S2613)
    {
        _S2614 = (ranks_0[int(1)]) == 65535U;
    }
    else
    {
        _S2614 = false;
    }
    bool _S2615 = (ranks_0[int(2)]) == 65535U;
    bool _S2616;
    if(_S2615)
    {
        _S2616 = (ranks_0[int(3)]) == 65535U;
    }
    else
    {
        _S2616 = false;
    }
    if(_S2614)
    {
        _S2614 = (ranks_0[int(3)]) != 65535U;
    }
    else
    {
        _S2614 = false;
    }
    if(_S2614)
    {
        _S2614 = true;
    }
    else
    {
        if(_S2616)
        {
            _S2614 = (ranks_0[int(1)]) != 65535U;
        }
        else
        {
            _S2614 = false;
        }
    }
    uint _S2617 = ranks_0[int(0)];
    uint _S2618 = ranks_0[int(1)];
    uint _S2619 = ranks_0[int(3)];
    uint _S2620 = _slang_select(_S2614, _S2619,_S2618);
    return _S2617 | (_S2620 << 16U);
}

__device__ uint3  noiseBlock(uint sweep_0, uint colour_0, uint block_0, uint size_2)
{
    uint _S2621 = hash(sweep_0 * 7919U + 1U);
    uint _S2622 = size_2 / 16U;
    uint _S2623 = block_0 % _S2622;
    uint _S2624 = block_0 / _S2622;
    uint _S2625 = _S2624 % _S2622;
    uint _S2626 = block_0 / (_S2622 * _S2622);
    uint3  _S2627 = make_uint3 (_S2623, _S2625, _S2626);
    uint3  _S2628 = make_uint3 (colour_0 & 1U, (colour_0 >> 1U) & 1U, colour_0 >> 2U);
    return _S2627 * make_uint3 (16U) + _S2628 * make_uint3 (8U) + make_uint3 (_S2621 & 7U, (_S2621 >> 3U) & 7U, (_S2621 >> 6U) & 7U);
}

#undef Matrix
