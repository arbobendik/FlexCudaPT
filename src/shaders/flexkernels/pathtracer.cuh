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

static __device__ uint distributionSearch_0(float u_1)
{
    uint _S194 = (fcptDistributionCount());
    uint _S195 = _S194 - 1U;
    uint low_1 = 0U;
    uint high_1 = _S195;
    for(;;)
    {
        if(low_1 < high_1)
        {
        }
        else
        {
            break;
        }
        uint _S196 = (low_1 + high_1) / 2U;
        float _S197 = (fcptDistributionCdf((_S196)));
        bool _S198 = _S197 > u_1;
        if(_S198)
        {
            high_1 = _S196;
        }
        else
        {
            uint _S199 = _S196 + 1U;
            low_1 = _S199;
        }
    }
    return low_1;
}

static __device__ float3  cross_0(float3  left_1, float3  right_0)
{
    float _S200 = left_1.y;
    float _S201 = right_0.z;
    float _S202 = left_1.z;
    float _S203 = right_0.y;
    float _S204 = right_0.x;
    float _S205 = left_1.x;
    return make_float3 (_S200 * _S201 - _S202 * _S203, _S202 * _S204 - _S205 * _S201, _S205 * _S203 - _S200 * _S204);
}

__device__ float3  tangentToWorld(float3  v_0, float3  n_0)
{
    float3  a_1 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S206 = (F32_abs((dot_0(n_0, a_1)))) > 0.9999847412109375f;
    float3  a_2;
    if(_S206)
    {
        float3  _S207 = make_float3 (1.0f, 0.0f, 0.0f);
        a_2 = _S207;
    }
    else
    {
        a_2 = a_1;
    }
    float3  _S208 = cross_0(n_0, a_2);
    float3  _S209 = ((((_S208)) * make_float3(rnorm3df(((_S208)).x, ((_S208)).y, ((_S208)).z))));
    float3  _S210 = cross_0(n_0, _S209);
    return make_float3 (v_0.x) * _S209 + make_float3 (v_0.y) * n_0 + make_float3 (v_0.z) * _S210;
}

__device__ Matrix<float, 3, 3>  softDisk(float3  c_0, float r_2, float3  p_8)
{
    float3  _S211 = c_0 - p_8;
    float3  _S212 = ((((_S211)) * make_float3(rnorm3df(((_S211)).x, ((_S211)).y, ((_S211)).z))));
    float3  _S213 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), _S212);
    float3  _S214 = c_0 + make_float3 (r_2) * _S213;
    float3  _S215 = tangentToWorld(make_float3 (0.0f, 0.0f, 1.0f), _S212);
    return makeMatrix<float, 3, 3> (c_0, _S214, c_0 + make_float3 (r_2) * _S215);
}

static __device__ Matrix<float, 3, 3>  lightShape_0(uint4  leaf_0, uint triangle_index_1, uint shape_0, float3  p_9)
{
    bool _S216 = shape_0 == 3U;
    if(_S216)
    {
        FKLight _S217 = (fcptLight((leaf_0.y)));
        Matrix<float, 3, 3>  _S218 = softDisk(_S217.position, _S217.variance, p_9);
        return _S218;
    }
    Matrix<float, 3, 3>  _S219 = (fcptWorldTriangle((leaf_0.y), (triangle_index_1)));
    return _S219;
}

static __device__ uint trailLeaf_0(uint j_0)
{
    uint4  _S220 = (fcptLightTrail((j_0)));
    uint2  _S221 = uint2 {_S220.x, _S220.y};
    uint n_1 = 0U;
    uint2  trail_0 = _S221;
    for(;;)
    {
        uint4  _S222 = (fcptLightNode((n_1)));
        if((_S222.x) == 0U)
        {
        }
        else
        {
            break;
        }
        uint _S223 = n_1 + 1U;
        uint _S224 = (fcptLightSecond((n_1)));
        uint _S225 = trail_0.x;
        bool _S226 = (_S225 & 1U) == 1U;
        uint _S227 = _slang_select(_S226, _S224,_S223);
        uint _S228 = trail_0.y;
        uint2  _S229 = make_uint2 ((_S225 >> 1U) | (_S228 << 31U), _S228 >> 1U);
        n_1 = _S227;
        trail_0 = _S229;
    }
    return n_1;
}

static __device__ bool distributed_0()
{
    bool _S230 = (fcptLightTreeOff());
    bool _S231;
    if(_S230)
    {
        uint _S232 = (fcptDistributionCount());
        _S231 = _S232 > 0U;
    }
    else
    {
        _S231 = false;
    }
    return _S231;
}

__device__ float sine(float c_1)
{
    return (F32_sqrt(((F32_max((1.0f - c_1 * c_1), (0.0f))))));
}

__device__ float cosSubClamped(float sin_a_0, float cos_a_0, float sin_b_0, float cos_b_0)
{
    float _S233 = cos_a_0 * cos_b_0 + sin_a_0 * sin_b_0;
    bool _S234 = cos_a_0 > cos_b_0;
    float _S235 = _slang_select(_S234, 1.0f,_S233);
    return _S235;
}

__device__ float importance(LightNode node_0, float3  p_10, float3  normal_0)
{
    float3  _S236 = (node_0.low + node_0.high) * make_float3 (0.5f);
    float3  _S237 = node_0.high - node_0.low;
    float3  _S238 = p_10 - _S236;
    float3  _S239 = ((((_S238)) * make_float3(rnorm3df(((_S238)).x, ((_S238)).y, ((_S238)).z))));
    float _S240 = dot_0(_S238, _S238);
    float _S241 = dot_0(_S237, _S237) / 4.0f;
    uint _S242 = uint(node_0.facing);
    bool _S243 = _S242 == 2U;
    bool _S244;
    if(_S243)
    {
        _S244 = !((dot_0(node_0.w, _S238)) > 0.0f);
    }
    else
    {
        _S244 = false;
    }
    if(_S244)
    {
        return 0.0f;
    }
    float _S245 = dot_0(node_0.w, _S239);
    float _S246 = (F32_abs((_S245)));
    bool _S247 = _S242 != 0U;
    float _S248 = _slang_select(_S247, _S245,_S246);
    float _S249 = sine(node_0.cos_theta_o);
    float _S250 = (F32_sqrt(((F32_max((1.0f - _S241 / _S240), (0.0f))))));
    bool _S251 = _S240 < _S241;
    float _S252 = _slang_select(_S251, -1.0f,_S250);
    float _S253 = sine(_S252);
    float _S254 = sine(_S248);
    float _S255 = cosSubClamped(_S254, _S248, _S249, node_0.cos_theta_o);
    float _S256 = sine(_S248);
    float _S257 = _S256 * node_0.cos_theta_o - _S248 * _S249;
    bool _S258 = _S248 > (node_0.cos_theta_o);
    float _S259 = _slang_select(_S258, 0.0f,_S257);
    float _S260 = cosSubClamped(_S259, _S255, _S253, _S252);
    bool _S261 = _S260 <= 0.0f;
    if(_S261)
    {
        return 0.0f;
    }
    float _S262 = - dot_0(_S239, normal_0);
    float _S263 = node_0.phi * _S260 / (F32_max((_S240), (_S241)));
    float _S264 = sine(_S262);
    float _S265 = cosSubClamped(_S264, _S262, _S253, _S252);
    bool _S266 = (dot_0(normal_0, normal_0)) == 0.0f;
    float _S267 = _slang_select(_S266, 1.0f,_S265);
    return (F32_max((_S263 * _S267), (0.0f)));
}

__device__ __forceinline__ float childShare(LightNode first_0, LightNode second_0, float3  p_11, float3  normal_1, uint child_0)
{
    float _S268 = importance(first_0, p_11, normal_1);
    float _S269 = importance(second_0, p_11, normal_1);
    float2  _S270 = make_float2 (_S268, _S269);
    float _S271 = _slang_vector_get_element(_S270, child_0) / (_S268 + _S269);
    bool _S272 = _slang_vector_get_element(_S270, child_0) > 0.0f;
    float _S273 = _slang_select(_S272, _S271,0.0f);
    return _S273;
}

__device__ float sphereDensity(float3  center_0, float radius_0, float3  p_12)
{
    float3  _S274 = center_0 - p_12;
    float _S275 = radius_0 * radius_0 / dot_0(_S274, _S274);
    bool _S276 = _S275 >= 1.0f;
    if(_S276)
    {
        return 0.07957746833562851f;
    }
    return (1.0f + (F32_sqrt((1.0f - _S275)))) / (6.28318548202514648f * _S275);
}

static __device__ bool all_2(bool4  x_8)
{
    bool result_4 = true;
    int i_4 = int(0);
    for(;;)
    {
        if(i_4 < int(4))
        {
        }
        else
        {
            break;
        }
        if(result_4)
        {
            result_4 = (bool((_slang_vector_get_element(x_8, i_4))));
        }
        else
        {
            result_4 = false;
        }
        i_4 = i_4 + int(1);
    }
    return result_4;
}

static __device__ bool oneSide_0(float3  p_13, float3  n_2, Matrix<float, 3, 3>  t_4, bool rect_0)
{
    float _S277 = dot_0(n_2, t_4.rows[int(0)] - p_13);
    float _S278 = dot_0(n_2, t_4.rows[int(1)] - t_4.rows[int(0)]);
    float _S279 = dot_0(n_2, t_4.rows[int(2)] - t_4.rows[int(0)]);
    float3  _S280 = make_float3 (_S277, _S278, _S279);
    float _S281 = _S277 + _S278;
    float4  _S282 = make_float4 (_S277, _S281, _S277 + _S279, _S277);
    float4  s_0;
    if(rect_0)
    {
        float _S283 = _S277 - _S278;
        float4  _S284 = make_float4 (_S281 + _S279, _S281 - _S279, _S283 + _S279, _S283 - _S279);
        s_0 = _S284;
    }
    else
    {
        s_0 = _S282;
    }
    bool _S285 = all_2(s_0 > make_float4 (0.0f));
    bool _S286;
    if(_S285)
    {
        _S286 = true;
    }
    else
    {
        _S286 = all_2(s_0 < make_float4 (0.0f));
    }
    return _S286;
}

static __device__ float4  sqrt_0(float4  x_9)
{
    float4  result_5;
    int i_5 = int(0);
    for(;;)
    {
        if(i_5 < int(4))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_5, i_5) = (F32_sqrt((_slang_vector_get_element(x_9, i_5))));
        i_5 = i_5 + int(1);
    }
    return result_5;
}

static __device__ float clamp_0(float x_10, float minBound_0, float maxBound_0)
{
    return (F32_min(((F32_max((x_10), (minBound_0)))), (maxBound_0)));
}

static __device__ float4  rectSolidAngle_0(float3  p_14, float3  c_2, float3  a_3, float3  b_1, float2  rand_0, bool sample_point_0)
{
    float _S287 = 2.0f * length_0(a_3);
    float _S288 = 2.0f * length_0(b_1);
    float _S289 = 0.5f * _S287;
    float3  _S290 = a_3 / make_float3 (_S289);
    float _S291 = 0.5f * _S288;
    float3  _S292 = b_1 / make_float3 (_S291);
    float3  z_0 = cross_0(_S290, _S292);
    float3  _S293 = c_2 - p_14;
    float z0_0 = dot_0(_S293, z_0);
    bool _S294 = z0_0 > 0.0f;
    float z0_1;
    float3  z_1;
    if(_S294)
    {
        float3  _S295 = - z_0;
        float _S296 = - z0_0;
        z0_1 = _S296;
        z_1 = _S295;
    }
    else
    {
        z0_1 = z0_0;
        z_1 = z_0;
    }
    float _S297 = dot_0(_S293, _S290);
    float _S298 = dot_0(_S293, _S292);
    float _S299 = _S297 - _S289;
    float _S300 = _S297 + _S289;
    float _S301 = _S298 - _S291;
    float _S302 = _S298 + _S291;
    float4  nz_0 = make_float4 (- _S301, _S300, _S302, - _S299);
    float _S303 = z0_1 * z0_1;
    float4  nz_1 = nz_0 / sqrt_0(nz_0 * nz_0 + make_float4 (_S303));
    float _S304 = nz_1.x;
    float _S305 = nz_1.y;
    float _S306 = (F32_asin((clamp_0(- _S304 * _S305, -1.0f, 1.0f))));
    float _S307 = nz_1.z;
    float _S308 = (F32_asin((clamp_0(- _S305 * _S307, -1.0f, 1.0f))));
    float _S309 = nz_1.w;
    float _S310 = (F32_asin((clamp_0(- _S307 * _S309, -1.0f, 1.0f))));
    float _S311 = (F32_asin((clamp_0(- _S309 * _S304, -1.0f, 1.0f))));
    float _S312 = - (_S306 + _S308 + _S310 + _S311);
    float3  point_0;
    if(sample_point_0)
    {
        float _S313 = rand_0.x * _S312 + _S310 + _S311;
        float _S314 = (F32_sin((_S313)));
        float _S315 = ((F32_cos((_S313))) * _S304 + _S307) / _S314;
        bool _S316 = _S314 == 0.0f;
        float _S317 = _slang_select(_S316, 0.0f,_S315);
        bool _S318 = _S317 >= 0.0f;
        float _S319 = _slang_select(_S318, 1.0f,-1.0f);
        float cu_0 = _S319 / (F32_sqrt((_S317 * _S317 + _S304 * _S304)));
        float cu_1 = clamp_0(cu_0, -1.0f, 1.0f);
        float xu_0 = - (cu_1 * z0_1) / (F32_max(((F32_sqrt((1.0f - cu_1 * cu_1)))), (1.00000001168609742e-07f)));
        float xu_1 = clamp_0(xu_0, _S299, _S300);
        float _S320 = xu_1 * xu_1 + _S303;
        float _S321 = _S301 / (F32_sqrt((_S320 + _S301 * _S301)));
        float _S322 = _S302 / (F32_sqrt((_S320 + _S302 * _S302)));
        float _S323 = _S321 + rand_0.y * (_S322 - _S321);
        float _S324 = _S323 * _S323;
        float _S325 = _S323 * (F32_sqrt((_S320 / (1.0f - _S324))));
        bool _S326 = _S324 < 0.99999898672103882f;
        float _S327 = _slang_select(_S326, _S325,_S302);
        float3  _S328 = p_14 + make_float3 (xu_1) * _S290 + make_float3 (_S327) * _S292 + make_float3 (z0_1) * z_1;
        point_0 = _S328;
    }
    else
    {
        point_0 = c_2;
    }
    float4  _S329 = nz_1 * nz_1;
    bool _S330 = _S312 < 0.00000999999974738f;
    bool _S331;
    if(_S330)
    {
        _S331 = true;
    }
    else
    {
        _S331 = (F32_min(((F32_min((_S329.x), (_S329.y)))), ((F32_min((_S329.z), (_S329.w)))))) > 0.99998998641967773f;
    }
    if(_S331)
    {
        float _S332 = length_0(_S293);
        float _S333 = - _S332 * _S332 * _S332 / (z0_1 * _S287 * _S288);
        bool _S334 = !(_S333 > 0.0f);
        if(_S334)
        {
            _S331 = true;
        }
        else
        {
            _S331 = (F32_isinf((_S333)));
        }
        float _S335 = _slang_select(_S331, 0.0f,_S333);
        return make_float4 (point_0.x, point_0.y, point_0.z, _S335);
    }
    return make_float4 (point_0.x, point_0.y, point_0.z, 1.0f / _S312);
}

static __device__ bool triangleSpherical_0(float3  p_15, Matrix<float, 3, 3>  t_5)
{
    float3  _S336 = t_5.rows[int(1)] - t_5.rows[int(0)];
    float3  _S337 = t_5.rows[int(2)] - t_5.rows[int(0)];
    float3  _S338 = cross_0(_S336, _S337);
    float _S339 = dot_0(_S336, _S336);
    float _S340 = dot_0(_S337, _S337);
    float3  _S341 = t_5.rows[int(2)] - t_5.rows[int(1)];
    float _S342 = dot_0(_S341, _S341);
    float3  _S343 = make_float3 (_S339, _S340, _S342);
    float _S344 = dot_0(_S338, t_5.rows[int(0)] - p_15) / dot_0(_S338, _S338);
    return (F32_max((_S339), ((F32_max((_S340), (_S342)))))) > (_S344 * _S344);
}

static __device__ float3  safeNormalize_0(float3  v_1)
{
    float _S345 = length_0(v_1);
    float3  _S346 = v_1 / make_float3 (_S345);
    bool _S347 = _S345 != 0.0f;
    float3  _S348 = _slang_select(_S347, _S346,v_1);
    return _S348;
}

static __device__ float4  sphericalTriangle_0(float3  p_16, Matrix<float, 3, 3>  t_6, float2  rand_1)
{
    float3  _S349 = t_6.rows[int(0)] - p_16;
    float3  _S350 = ((((_S349)) * make_float3(rnorm3df(((_S349)).x, ((_S349)).y, ((_S349)).z))));
    float3  _S351 = t_6.rows[int(1)] - p_16;
    float3  _S352 = ((((_S351)) * make_float3(rnorm3df(((_S351)).x, ((_S351)).y, ((_S351)).z))));
    float3  _S353 = t_6.rows[int(2)] - p_16;
    float3  _S354 = ((((_S353)) * make_float3(rnorm3df(((_S353)).x, ((_S353)).y, ((_S353)).z))));
    float _S355 = dot_0(_S352, _S354);
    float _S356 = dot_0(_S350, _S354);
    float _S357 = dot_0(_S350, _S352);
    float _S358 = 2.0f * (F32_atan2(((F32_abs((dot_0(_S350, cross_0(_S352, _S354)))))), (1.0f + _S355 + _S356 + _S357)));
    float3  _S359 = safeNormalize_0(cross_0(_S350, _S352));
    float3  _S360 = safeNormalize_0(cross_0(_S350, _S354));
    float _S361 = clamp_0(dot_0(_S359, _S360), -1.0f, 1.0f);
    float _S362 = (F32_sqrt(((F32_max((1.0f - _S361 * _S361), (0.0f))))));
    float _S363 = (F32_acos((_S361)));
    float _S364 = rand_1.x * _S358;
    float _S365 = _S364 - _S363;
    float _S366 = (F32_sin((_S365)));
    float _S367 = (F32_cos((_S365)));
    float _S368 = _S367 - _S361;
    float _S369 = _S366 + _S362 * _S357;
    float _S370 = (_S369 * _S367 - _S368 * _S366) * _S361 - _S369;
    float _S371 = (_S369 * _S366 + _S368 * _S367) * _S362;
    float _S372 = _S370 / _S371;
    bool _S373 = _S371 == 0.0f;
    float _S374 = _slang_select(_S373, 1.0f,_S372);
    float3  _S375 = safeNormalize_0(_S354 - make_float3 (_S356) * _S350);
    float3  _S376 = safeNormalize_0(make_float3 (_S374) * _S350 + make_float3 ((F32_sqrt(((F32_max((1.0f - _S374 * _S374), (0.0f))))))) * _S375);
    float _S377 = dot_0(_S376, _S352);
    float _S378 = 1.0f - rand_1.y * (1.0f - _S377);
    float3  _S379 = make_float3 (_S378) * _S352;
    float _S380 = (F32_sqrt(((F32_max((1.0f - _S378 * _S378), (0.0f))))));
    float3  _S381 = safeNormalize_0(_S376 - make_float3 (_S377) * _S352);
    float3  _S382 = _S379 + make_float3 (_S380) * _S381;
    return make_float4 (_S382.x, _S382.y, _S382.z, _S358);
}

__device__ float solidAngle(float probability_0, float3  normal_2, float3  toward_0)
{
    float _S383 = dot_0(toward_0, toward_0);
    return 2.0f * probability_0 * _S383 * (F32_sqrt((_S383))) / (F32_abs((dot_0(normal_2, toward_0))));
}

static __device__ float lightPdf_0(float3  origin_3, float3  smooth_n_1, float3  start_3, uint j_1, float3  light_point_0)
{
    bool _S384 = j_1 == 4294967295U;
    if(_S384)
    {
        return 0.0f;
    }
    uint4  _S385 = (fcptLightTrail((j_1)));
    uint2  _S386 = uint2 {_S385.x, _S385.y};
    bool _S387 = distributed_0();
    uint n_3;
    float probability_1;
    bool _S388;
    if(_S387)
    {
        uint _S389 = trailLeaf_0(j_1);
        float _S390 = (fcptDistributionShare((j_1)));
        bool _S391 = (fcptSlotLeaf((_S389), (j_1)));
        bool _S392 = !_S391;
        if(_S392)
        {
            _S388 = true;
        }
        else
        {
            _S388 = !(_S390 > 0.0f);
        }
        if(_S388)
        {
            _S388 = true;
        }
        else
        {
            bool _S393 = (dot_0(smooth_n_1, smooth_n_1)) > 0.0f;
            if(_S393)
            {
                _S388 = !((dot_0(smooth_n_1, light_point_0 - origin_3)) > 0.0f);
            }
            else
            {
                _S388 = false;
            }
        }
        if(_S388)
        {
            return 0.0f;
        }
        n_3 = _S389;
        probability_1 = _S390;
    }
    else
    {
        n_3 = 0U;
        uint2  trail_1 = _S386;
        probability_1 = 1.0f;
        for(;;)
        {
            uint4  _S394 = (fcptLightNode((n_3)));
            if((_S394.x) == 0U)
            {
            }
            else
            {
                break;
            }
            uint _S395 = (fcptLightSecond((n_3)));
            uint _S396 = n_3 + 1U;
            LightNode _S397 = (fcptLightBounds((_S396)));
            LightNode _S398 = (fcptLightBounds((_S395)));
            uint _S399 = trail_1.x;
            uint _S400 = _S399 & 1U;
            float _S401 = childShare(_S397, _S398, origin_3, smooth_n_1, _S400);
            float probability_2 = probability_1 * _S401;
            bool _S402 = _S400 == 1U;
            uint _S403 = _slang_select(_S402, _S395,_S396);
            uint _S404 = trail_1.y;
            uint2  _S405 = make_uint2 ((_S399 >> 1U) | (_S404 << 31U), _S404 >> 1U);
            n_3 = _S403;
            trail_1 = _S405;
            probability_1 = probability_2;
        }
        bool _S406 = (fcptSlotLeaf((n_3), (j_1)));
        bool _S407 = !_S406;
        if(_S407)
        {
            _S388 = true;
        }
        else
        {
            LightNode _S408 = (fcptLightBounds((n_3)));
            float _S409 = importance(_S408, origin_3, smooth_n_1);
            _S388 = !(_S409 > 0.0f);
        }
        if(_S388)
        {
            _S388 = true;
        }
        else
        {
            bool _S410 = (dot_0(smooth_n_1, smooth_n_1)) > 0.0f;
            if(_S410)
            {
                _S388 = !((dot_0(smooth_n_1, light_point_0 - origin_3)) > 0.0f);
            }
            else
            {
                _S388 = false;
            }
        }
        if(_S388)
        {
            return 0.0f;
        }
    }
    uint4  _S411 = (fcptLightNode((n_3)));
    bool _S412 = (fcptLampsUsed());
    if(_S412)
    {
        _S388 = (_S411.x) == 2U;
    }
    else
    {
        _S388 = false;
    }
    uint _S413 = _S411.w;
    bool _S414 = (fcptLampsUsed());
    uint _S415 = _slang_select(_S414, _S413,0U);
    bool _S416;
    if(_S388)
    {
        _S416 = _S415 == 0U;
    }
    else
    {
        _S416 = false;
    }
    if(_S416)
    {
        FKLight _S417 = (fcptLight((_S411.y)));
        float _S418 = sphereDensity(_S417.position, _S417.variance, start_3);
        return probability_1 * _S418;
    }
    bool _S419 = !_S388;
    uint triangle_index_2;
    if(_S419)
    {
        uint _S420 = (fcptTriangleOffset((_S411.y)));
        uint _S421 = _S420 + _S411.z;
        triangle_index_2 = _S421;
    }
    else
    {
        triangle_index_2 = 4294967295U;
    }
    Matrix<float, 3, 3>  _S422 = lightShape_0(_S411, triangle_index_2, _S415, start_3);
    bool _S423 = (dot_0(smooth_n_1, smooth_n_1)) > 0.0f;
    if(_S423)
    {
        _S416 = true;
    }
    else
    {
        _S416 = all_1(start_3 == origin_3);
    }
    if(_S416)
    {
        _S416 = true;
    }
    else
    {
        bool _S424 = oneSide_0(origin_3, start_3 - origin_3, _S422, _S388);
        _S416 = _S424;
    }
    if(_S388)
    {
        _S388 = _S415 == 1U;
    }
    else
    {
        _S388 = false;
    }
    if(_S388)
    {
        _S388 = _S416;
    }
    else
    {
        _S388 = false;
    }
    if(_S388)
    {
        float4  _S425 = rectSolidAngle_0(start_3, _S422.rows[int(0)], _S422.rows[int(1)] - _S422.rows[int(0)], _S422.rows[int(2)] - _S422.rows[int(0)], make_float2 (0.0f), false);
        return probability_1 * _S425.w;
    }
    if(_S419)
    {
        _S388 = _S415 == 0U;
    }
    else
    {
        _S388 = false;
    }
    if(_S388)
    {
        _S388 = _S416;
    }
    else
    {
        _S388 = false;
    }
    if(_S388)
    {
        bool _S426 = triangleSpherical_0(start_3, _S422);
        _S388 = _S426;
    }
    else
    {
        _S388 = false;
    }
    if(_S388)
    {
        float4  _S427 = sphericalTriangle_0(start_3, _S422, make_float2 (0.0f));
        float _S428 = _S427.w;
        float _S429 = probability_1 / _S428;
        bool _S430 = !(_S428 > 0.0f);
        float _S431 = _slang_select(_S430, 0.0f,_S429);
        return _S431;
    }
    float3  _S432 = cross_0(_S422.rows[int(1)] - _S422.rows[int(0)], _S422.rows[int(2)] - _S422.rows[int(0)]);
    bool _S433 = _S415 == 1U;
    float _S434 = _slang_select(_S433, 8.0f,1.0f);
    bool _S435 = _S415 >= 2U;
    float _S436 = _slang_select(_S435, 6.28318548202514648f,_S434);
    float _S437 = solidAngle(probability_1, _S432 * make_float3 (_S436), light_point_0 - start_3);
    return _S437;
}

static __device__ float3  environment_0(float3  dir_3, uint depth_0, uint lobe_0)
{
    uint2  _S438 = (fcptEnvironmentMapSize());
    bool _S439 = all_0(_S438 > make_uint2 (1U));
    if(_S439)
    {
        float3  _S440 = (fcptEnvMapSample((dir_3), (depth_0), (lobe_0)));
        return _S440;
    }
    float3  _S441 = (fcptAmbient());
    return _S441;
}

static __device__ bool environmentMapped_0()
{
    uint2  _S442 = (fcptEnvironmentCdfSize());
    bool _S443 = !all_0(_S442 > make_uint2 (1U));
    if(_S443)
    {
        return false;
    }
    uint2  _S444 = (fcptEnvironmentMapSize());
    return all_0(_S444 > make_uint2 (1U));
}

static __device__ uint2  min_0(uint2  x_11, uint2  y_2)
{
    uint2  result_6;
    int i_6 = int(0);
    for(;;)
    {
        if(i_6 < int(2))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_6, i_6) = (U32_min((_slang_vector_get_element(x_11, i_6)), (_slang_vector_get_element(y_2, i_6))));
        i_6 = i_6 + int(1);
    }
    return result_6;
}

static __device__ float dot_1(float2  x_12, float2  y_3)
{
    return x_12.x * y_3.x + x_12.y * y_3.y;
}

static __device__ float length_1(float2  x_13)
{
    return (F32_sqrt((dot_1(x_13, x_13))));
}

static __device__ float environmentPdf_0(float3  dir_4)
{
    uint2  _S445 = (fcptEnvironmentCdfSize());
    uint2  _S446 = _S445 - make_uint2 (1U, 0U);
    float3  _S447 = skyFrame_0(dir_4);
    float2  _S448 = make_float2 ((F32_atan2((- _S447.z), (- _S447.x))) / 6.28318548202514648f + 0.5f, (F32_acos((clamp_0(_S447.y, -1.0f, 1.0f)))) / 3.14159274101257324f);
    float2  _S449 = make_float2 ((float)_S446.x, (float)_S446.y);
    float2  _S450 = _S448 * _S449;
    uint2  _S451 = make_uint2 ((uint)_S450.x, (uint)_S450.y);
    uint2  _S452 = min_0(_S451, _S446 - make_uint2 (1U));
    float4  _S453 = (fcptEnvironmentCdf((_S452)));
    float _S454 = _S453.y;
    uint _S455 = _S446.x;
    float4  _S456 = (fcptEnvironmentCdf((make_uint2 (_S455, _S452.y))));
    float _S457 = _S454 * _S456.y;
    return _S457 * float(_S455 * _S446.y) / (19.73921012878417969f * length_1(float2 {_S447.x, _S447.z}));
}

static __device__ float escapeWeight_0(float pdf_0, float3  dir_5)
{
    bool _S458 = pdf_0 <= 0.0f;
    bool _S459;
    if(_S458)
    {
        _S459 = true;
    }
    else
    {
        bool _S460 = environmentMapped_0();
        _S459 = !_S460;
    }
    if(_S459)
    {
        return 1.0f;
    }
    float _S461 = environmentPdf_0(dir_5);
    return pdf_0 / (pdf_0 + _S461);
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
    uint _S462 = hash(index_0);
    uint _S463 = hash(seed_3 ^ _S462);
    return _S463;
}

__device__ uint2  noiseOffset(uint k_0, uint size_0)
{
    return ((make_uint2 (k_0 * 3242174889U, k_0 * 2447445414U) >> make_uint2 (16U)) * make_uint2 (size_0)) >> make_uint2 (16U);
}

static __device__ uint noiseTexel_0(uint address_0, uint variable_0)
{
    uint _S464 = address_0 >> 22U;
    uint _S465 = _S464 / 32U;
    uint _S466 = (fkBlueNoiseSize());
    uint _S467 = variable_0 & 2147483647U;
    uint _S468 = stream(_S465, _S467);
    uint2  _S469 = make_uint2 (address_0 & 2047U, (address_0 >> 11U) & 2047U);
    uint2  _S470 = noiseOffset(_S467, _S466);
    uint2  _S471 = _S469 + _S470;
    uint2  _S472 = noiseOffset(4096U + _S465, _S466);
    uint2  _S473 = (_S471 + _S472 + make_uint2 (_S468, _S468 >> 16U)) & make_uint2 (_S466 - 1U);
    uint _S474 = (fkBlueNoise((_S473.x), (_S473.y), ((_S464 + ((_S465 * 2654435769U) >> 27U)) % 32U)));
    return _S474;
}

struct Random
{
    uint state;
    float value;
};

static __device__ Random Random_x24init_0(uint state_0, float value_0)
{
    Random _S475;
    (&_S475)->state = state_0;
    (&_S475)->value = value_0;
    return _S475;
}

__device__ Random pcg(uint state_1)
{
    uint _S476 = hash(state_1);
    float value_1 = float(_S476 >> int(8)) * 5.9604644775390625e-08f;
    return Random_x24init_0(_S476, value_1);
}

static __device__ float noiseValue_0(uint rank_0)
{
    return (float(rank_0 & 65535U) + 0.5f) / 6.5536e+04f;
}

__device__ __noinline__ float2  drawPair(uint address_1, uint variable_1)
{
    uint _S477 = noiseTexel_0(address_1, variable_1);
    bool _S478 = _S477 == 4294967295U;
    if(_S478)
    {
        uint _S479 = stream(address_1, variable_1);
        Random _S480 = pcg(_S479);
        Random _S481 = pcg(_S480.state);
        return make_float2 (_S480.value, _S481.value);
    }
    float _S482 = noiseValue_0(_S477);
    float _S483 = noiseValue_0(_S477 >> 16U);
    return make_float2 (_S482, _S483);
}

static __device__ SkySample SkySample_x24init_0(float3  dir_6, float3  radiance_0, float3  color_0, uint random_state_2)
{
    SkySample _S484;
    (&_S484)->dir = dir_6;
    (&_S484)->radiance = radiance_0;
    (&_S484)->color = color_0;
    (&_S484)->random_state = random_state_2;
    return _S484;
}

__device__ static const FixedArray<float, 243>  SPECTRAL_PRIMARIES_0 = { {
    0.028201999142766f, 9.99999997475242708e-07f, 0.97179698944091797f, 0.02820000052452087f, 0.0f, 0.97180002927780151f, 0.02819300070405006f, 0.0f, 0.97180700302124023f, 0.0281750001013279f, 0.0f, 0.9718250036239624f, 0.02813299931585789f, 0.0f, 0.97186702489852905f, 0.02804199978709221f, 0.0f, 0.9719579815864563f, 0.02786399982869625f, 0.0f, 0.97213602066040039f, 0.0275299996137619f, 0.0f, 0.9724699854850769f, 0.02692800015211105f, 0.0f, 0.97307199239730835f, 0.02592499926686287f, 0.0f, 0.97407501935958862f, 0.02444599941372871f, 0.0f, 0.97555398941040039f, 0.02258899994194508f, 0.0f, 0.97741097211837769f, 0.02068600058555603f, 0.0f, 0.97931402921676636f, 0.01939599961042404f, 0.0f, 0.98060399293899536f, 0.01972600072622299f, 0.0f, 0.9802740216255188f, 0.02305700071156025f, 0.0f, 0.97694301605224609f, 0.0282990001142025f, 0.00548999989405274f, 0.96621102094650269f, 0.02276800014078617f, 0.04560500010848045f, 0.93162697553634644f, 0.0118180001154542f, 0.11352799832820892f, 0.87465399503707886f, 0.00192399998195469f, 0.20037899911403656f, 0.79769700765609741f, 0.0f, 0.29692500829696655f, 0.70307499170303345f, 0.0f, 0.40064999461174011f, 0.5993499755859375f, 0.0f, 0.50742298364639282f, 0.49257698655128479f, 0.0f, 0.61289197206497192f, 0.38710799813270569f, 0.0f, 0.71311402320861816f, 0.28688600659370422f, 0.0f, 0.8042140007019043f, 0.1957859992980957f, 0.0f, 0.88220900297164917f, 0.11779099702835083f, 0.0f, 0.94313102960586548f, 0.05686900019645691f, 0.0f, 0.98336499929428101f, 0.01663500070571899f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99855601787567139f, 0.00144400005228817f, 0.0f, 0.97892600297927856f, 0.02107400074601173f, 0.03028500080108643f, 0.92923498153686523f, 0.04047999903559685f, 0.10447199642658234f, 0.84615302085876465f, 0.04937500134110451f, 0.21104000508785248f, 0.73897498846054077f, 0.04998499900102615f, 0.33820000290870667f, 0.61719298362731934f, 0.04460699856281281f, 0.47420701384544373f, 0.49019300937652588f, 0.03559999912977219f, 0.60847699642181396f, 0.3664110004901886f, 0.02511199936270714f, 0.73185497522354126f, 0.25317299365997314f, 0.01497200038284063f, 0.83687901496887207f, 0.15642799437046051f, 0.00669299997389317f, 0.91802400350570679f, 0.08053100109100342f, 0.00144499994348735f, 0.97194302082061768f, 0.02805699966847897f, 0.0f, 0.99879997968673706f, 0.00120000005699694f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999898672103882f, 0.0f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999797344207764f, 9.99999997475242708e-07f, 9.99999997475242708e-07f, 0.99999701976776123f, 9.99999997475242708e-07f, 1.99999999495048542e-06f, 0.99999499320983887f, 1.99999999495048542e-06f, 3.00000010611256585e-06f, 0.99999302625656128f, 1.99999999495048542e-06f, 4.99999987368937582e-06f, 0.99998897314071655f, 3.99999998990097083e-06f, 7.00000009601353668e-06f, 0.9999840259552002f, 6.00000021222513169e-06f, 0.00000999999974738f, 0.99997901916503906f, 0.0000079999999798f, 0.00001299999985349f, 0.99997401237487793f, 0.00000999999974738f, 0.0000159999999596f, 0.99997299909591675f, 0.00001200000042445f, 0.00001499999962107f, 0.99996697902679443f, 0.00001499999962107f, 0.00001800000063668f, 0.9999690055847168f, 0.00001499999962107f, 0.0000159999999596f, 0.9999619722366333f, 0.00001700000029814f, 0.00002099999983329f
} };
__device__ float upsample(float3  rgb_0, float wavelength_0)
{
    float _S485 = clamp_0((wavelength_0 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S486 = (U32_min((uint(_S485)), (79U)));
    uint _S487 = 3U * _S486;
    float3  _S488 = make_float3 (SPECTRAL_PRIMARIES_0[_S487], SPECTRAL_PRIMARIES_0[_S487 + 1U], SPECTRAL_PRIMARIES_0[_S487 + 2U]);
    float3  _S489 = make_float3 (SPECTRAL_PRIMARIES_0[_S487 + 3U], SPECTRAL_PRIMARIES_0[_S487 + 4U], SPECTRAL_PRIMARIES_0[_S487 + 5U]);
    return dot_0(rgb_0, _S488 + (_S489 - _S488) * make_float3 (_S485 - float(_S486)));
}

__device__ BSDFMaterial atWavelength(BSDFMaterial material_0, float wavelength_1)
{
    BSDFMaterial at_0 = material_0;
    float _S490 = upsample(material_0.albedo, wavelength_1);
    float3  _S491 = make_float3 (_S490);
    (&at_0)->albedo = _S491;
    float _S492 = upsample(material_0.emissive, wavelength_1);
    float3  _S493 = make_float3 (_S492);
    (&at_0)->emissive = _S493;
    float _S494 = upsample(material_0.absorption, wavelength_1);
    float3  _S495 = make_float3 (_S494);
    (&at_0)->absorption = _S495;
    float _S496 = upsample(material_0.specular_tint, wavelength_1);
    float3  _S497 = make_float3 (_S496);
    (&at_0)->specular_tint = _S497;
    float _S498 = upsample(material_0.translucent, wavelength_1);
    float3  _S499 = make_float3 (_S498);
    (&at_0)->translucent = _S499;
    float _S500 = upsample(material_0.sheen, wavelength_1);
    float3  _S501 = make_float3 (_S500);
    (&at_0)->sheen = _S501;
    float _S502 = upsample(material_0.coat_tint, wavelength_1);
    float3  _S503 = make_float3 (_S502);
    (&at_0)->coat_tint = _S503;
    return at_0;
}

__device__ BSDFMaterial pathMaterial(BSDFMaterial material_1, float wavelength_2)
{
    bool _S504 = wavelength_2 > 0.0f;
    BSDFMaterial at_1;
    if(_S504)
    {
        BSDFMaterial _S505 = atWavelength(material_1, wavelength_2);
        at_1 = _S505;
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
    float _S506 = (F32_max((material_2.roughness), (blur_0)));
    (&rough_0)->roughness = _S506;
    float _S507 = (F32_max((material_2.coat_roughness), (blur_0)));
    (&rough_0)->coat_roughness = _S507;
    return rough_0;
}

static __device__ float3  negate_0(float3  x_14)
{
    return - x_14;
}

static __device__ float sign_0(float e_0)
{
    bool _S508 = e_0 < 0.0f;
    float _S509 = _slang_select(_S508, -1.0f,0.0f);
    bool _S510 = e_0 > 0.0f;
    float _S511 = _slang_select(_S510, 1.0f,_S509);
    return _S511;
}

struct AnisotropicFrame
{
    float3  tangent;
    float2  alphas;
};

static __device__ AnisotropicFrame AnisotropicFrame_x24init_0(float3  tangent_0, float2  alphas_0)
{
    AnisotropicFrame _S512;
    (&_S512)->tangent = tangent_0;
    (&_S512)->alphas = alphas_0;
    return _S512;
}

__device__ AnisotropicFrame anisotropicFrame(BSDFMaterial material_3, float3  n_i_0)
{
    float3  _S513;
    float _S514 = material_3.roughness;
    float _S515 = _S514 * _S514;
    bool _S516 = (material_3.anisotropy) == 0.0f;
    bool _S517;
    if(_S516)
    {
        _S517 = true;
    }
    else
    {
        _S517 = !(_S515 > 0.0f);
    }
    if(_S517)
    {
        return AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f));
    }
    for(;;)
    {
        float3  _S518 = material_3.tangent - n_i_0 * make_float3 (dot_0(n_i_0, material_3.tangent));
        bool _S519 = (dot_0(_S518, _S518)) > 0.0f;
        if(_S519)
        {
            float3  _S520 = ((((_S518)) * make_float3(rnorm3df(((_S518)).x, ((_S518)).y, ((_S518)).z))));
            _S513 = _S520;
            break;
        }
        float3  _S521 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_i_0);
        float3  _S522 = ((((_S521)) * make_float3(rnorm3df(((_S521)).x, ((_S521)).y, ((_S521)).z))));
        _S513 = _S522;
        break;
    }
    float _S523 = 6.28318548202514648f * material_3.anisotropic_rotation;
    float _S524 = (F32_sqrt((1.0f - 0.89999997615814209f * (F32_abs((material_3.anisotropy))))));
    float _S525 = 1.0f / _S524;
    bool _S526 = (material_3.anisotropy) < 0.0f;
    float _S527 = _slang_select(_S526, _S525,_S524);
    return AnisotropicFrame_x24init_0(_S513 * make_float3 ((F32_cos((_S523)))) + cross_0(n_i_0, _S513) * make_float3 ((F32_sin((_S523)))), make_float2 (_S515 / _S527, _S515 * _S527));
}

__device__ float3  anisotropicLocal(float3  w_0, float3  t_7, float3  n_4)
{
    return make_float3 (dot_0(w_0, t_7), dot_0(w_0, cross_0(n_4, t_7)), dot_0(w_0, n_4));
}

static __device__ float unshared_0(float x_15)
{
    return x_15;
}

__device__ float3  sampleGGXVNDF(float3  Ve_0, float alpha_0, float U1_0, float U2_0)
{
    float3  _S528 = make_float3 (alpha_0 * Ve_0.x, alpha_0 * Ve_0.y, Ve_0.z);
    float3  _S529 = ((((_S528)) * make_float3(rnorm3df(((_S528)).x, ((_S528)).y, ((_S528)).z))));
    float _S530 = _S529.x;
    float _S531 = _S529.y;
    float _S532 = _S530 * _S530 + _S531 * _S531;
    float3  _S533 = make_float3 (1.0f, 0.0f, 0.0f);
    float3  _S534 = make_float3 (- _S531, _S530, 0.0f);
    float _S535 = (rsqrtf((_S532)));
    float3  _S536 = _S534 * make_float3 (_S535);
    bool _S537 = _S532 > 0.0f;
    float3  _S538 = _slang_select(_S537, _S536,_S533);
    float3  _S539 = cross_0(_S529, _S538);
    float _S540 = (F32_sqrt((U1_0)));
    float _S541 = 6.28318548202514648f * U2_0;
    float _S542 = _S540 * (F32_cos((_S541)));
    float t2_0 = _S540 * (F32_sin((_S541)));
    float _S543 = 0.5f * (1.0f + _S529.z);
    float t2_1 = (1.0f - _S543) * (F32_sqrt(((F32_max((0.0f), (1.0f - _S542 * _S542)))))) + _S543 * t2_0;
    float3  _S544 = make_float3 (_S542) * _S538 + make_float3 (t2_1) * _S539;
    float _S545 = unshared_0(_S542);
    float _S546 = unshared_0(_S542);
    float3  _S547 = _S544 + make_float3 ((F32_sqrt(((F32_max((0.0f), (1.0f - _S545 * _S546 - t2_1 * t2_1))))))) * _S529;
    float3  _S548 = make_float3 (alpha_0 * _S547.x, alpha_0 * _S547.y, (F32_max((0.0f), (_S547.z))));
    float3  _S549 = ((((_S548)) * make_float3(rnorm3df(((_S548)).x, ((_S548)).y, ((_S548)).z))));
    return _S549;
}

__device__ __forceinline__ float3  sampleHalfVector(float3  v_2, float3  n_i_1, float alpha_1, AnisotropicFrame frame_0, uint * random_state_3, uint first_1)
{
    float2  _S550 = drawPair(*random_state_3, first_1);
    bool _S551 = !((frame_0.alphas.x) > 0.0f);
    float3  tangent_1;
    float2  alphas_1;
    if(_S551)
    {
        float3  a_4 = make_float3 (0.0f, 1.0f, 0.0f);
        bool _S552 = (F32_abs((dot_0(n_i_1, a_4)))) > 0.9999847412109375f;
        if(_S552)
        {
            float3  _S553 = make_float3 (1.0f, 0.0f, 0.0f);
            tangent_1 = _S553;
        }
        else
        {
            tangent_1 = a_4;
        }
        float3  _S554 = cross_0(n_i_1, tangent_1);
        float3  _S555 = ((((_S554)) * make_float3(rnorm3df(((_S554)).x, ((_S554)).y, ((_S554)).z))));
        float2  _S556 = make_float2 (alpha_1);
        tangent_1 = _S555;
        alphas_1 = _S556;
    }
    else
    {
        tangent_1 = frame_0.tangent;
        alphas_1 = frame_0.alphas;
    }
    float3  _S557 = anisotropicLocal(v_2, tangent_1, n_i_1);
    float _S558 = alphas_1.x;
    float _S559 = alphas_1.y;
    float3  _S560 = sampleGGXVNDF(make_float3 (_S558 * _S557.x, _S559 * _S557.y, _S557.z), 1.0f, _S550.x, _S550.y);
    float3  _S561 = make_float3 (_S558 * _S560.x, _S559 * _S560.y, _S560.z);
    float3  _S562 = ((((_S561)) * make_float3(rnorm3df(((_S561)).x, ((_S561)).y, ((_S561)).z))));
    return make_float3 (_S562.x) * tangent_1 + make_float3 (_S562.y) * cross_0(n_i_1, tangent_1) + make_float3 (_S562.z) * n_i_1;
}

struct CoatFrame
{
    float3  normal;
    float alpha;
    float ior;
};

static __device__ CoatFrame CoatFrame_x24init_0(float3  normal_3, float alpha_2, float ior_0)
{
    CoatFrame _S563;
    (&_S563)->normal = normal_3;
    (&_S563)->alpha = alpha_2;
    (&_S563)->ior = ior_0;
    return _S563;
}

__device__ __forceinline__ CoatFrame coatFrame(BSDFMaterial material_4, float3  n_5)
{
    CoatFrame _S564 = CoatFrame_x24init_0(make_float3 (0.0f), 0.0f, 0.0f);
    bool _S565 = (material_4.coat) > 0.0f;
    CoatFrame frame_1;
    if(_S565)
    {
        float3  _S566 = material_4.coat_normal;
        bool _S567 = (dot_0(_S566, _S566)) > 0.0f;
        float3  n_c_0;
        if(_S567)
        {
            float3  _S568 = material_4.coat_normal;
            float3  _S569 = ((((_S568)) * make_float3(rnorm3df(((_S568)).x, ((_S568)).y, ((_S568)).z))));
            n_c_0 = _S569;
        }
        else
        {
            n_c_0 = n_5;
        }
        float _S570 = sign_0(dot_0(n_c_0, n_5));
        float _S571 = material_4.coat_roughness;
        CoatFrame _S572 = CoatFrame_x24init_0(n_c_0 * make_float3 (_S570), _S571 * _S571, (F32_max((material_4.coat_ior), (1.00999999046325684f))));
        frame_1 = _S572;
    }
    else
    {
        frame_1 = _S564;
    }
    return frame_1;
}

__device__ __forceinline__ float3  coatHalf(float3  v_3, CoatFrame coat_frame_0, uint random_state_4)
{
    bool _S573 = !((dot_0(coat_frame_0.normal, v_3)) > 0.0f);
    if(_S573)
    {
        return make_float3 (0.0f);
    }
    uint state_2 = random_state_4;
    float3  _S574 = sampleHalfVector(v_3, coat_frame_0.normal, coat_frame_0.alpha, AnisotropicFrame_x24init_0(make_float3 (0.0f), make_float2 (0.0f)), &state_2, 1U);
    return _S574;
}

static __device__ Facets Facets_x24init_0(float3  h_0, float3  coat_h_0)
{
    Facets _S575;
    (&_S575)->h = h_0;
    (&_S575)->coat_h = coat_h_0;
    return _S575;
}

__device__ __forceinline__ Facets drawFacets(float3  in_dir_0, float3  n_6, BSDFMaterial material_5, uint random_state_5)
{
    float3  _S576 = negate_0(in_dir_0);
    float _S577 = sign_0(dot_0(n_6, _S576));
    float3  _S578 = n_6 * make_float3 (_S577);
    uint state_3 = random_state_5;
    float _S579 = material_5.roughness;
    float _S580 = _S579 * _S579;
    AnisotropicFrame _S581 = anisotropicFrame(material_5, _S578);
    float3  _S582 = sampleHalfVector(_S576, _S578, _S580, _S581, &state_3, 0U);
    CoatFrame _S583 = coatFrame(material_5, _S578);
    float3  _S584 = coatHalf(_S576, _S583, random_state_5);
    return Facets_x24init_0(_S582, _S584);
}

struct SheenProfile
{
    bool on;
    float albedo;
};

static __device__ SheenProfile SheenProfile_x24init_0(bool on_0, float albedo_0)
{
    SheenProfile _S585;
    (&_S585)->on = on_0;
    (&_S585)->albedo = albedo_0;
    return _S585;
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
__device__ __forceinline__ SheenProfile sheenProfile(float3  v_4, float3  n_i_2, BSDFMaterial material_6)
{
    SheenProfile _S586 = SheenProfile_x24init_0(false, 0.0f);
    float _S587 = rgb_to_greyscale(material_6.sheen);
    bool _S588 = _S587 > 0.0f;
    SheenProfile profile_0;
    if(_S588)
    {
        float _S589 = clamp_0((F32_sqrt(((F32_max((dot_0(n_i_2, v_4)), (0.0f)))))), 0.0f, 1.0f) * 23.0f;
        uint _S590 = (U32_min((uint(_S589)), (22U)));
        float _S591 = (F32_sqrt((0.05000000074505806f)));
        float _S592 = (F32_sqrt((0.00999999977648258f)));
        bool _S593 = (material_6.velvet) > 0.0f;
        float _S594 = _slang_select(_S593, _S592,_S591);
        float _S595 = (clamp_0((F32_sqrt(((F32_max((material_6.sheen_roughness), (0.0f)))))), _S594, 1.0f) - _S594) / (1.0f - _S594) * 23.0f;
        uint _S596 = (U32_min((uint(_S595)), (22U)));
        uint _S597 = _S590 * 24U + _S596;
        float _S598 = _S589 - float(_S590);
        float _S599 = _S595 - float(_S596);
        if(_S593)
        {
            uint _S600 = _S597 + 24U;
            float _S601 = VELVET_ALBEDO_0[_S597] + (VELVET_ALBEDO_0[_S600] - VELVET_ALBEDO_0[_S597]) * _S598;
            uint _S602 = _S597 + 1U;
            float _S603 = VELVET_ALBEDO_0[_S602] + (VELVET_ALBEDO_0[_S600 + 1U] - VELVET_ALBEDO_0[_S602]) * _S598;
            SheenProfile _S604 = SheenProfile_x24init_0(true, _S601 + (_S603 - _S601) * _S599);
            profile_0 = _S604;
        }
        else
        {
            uint _S605 = _S597 + 24U;
            float _S606 = SHEEN_ALBEDO_0[_S597] + (SHEEN_ALBEDO_0[_S605] - SHEEN_ALBEDO_0[_S597]) * _S598;
            uint _S607 = _S597 + 1U;
            float _S608 = SHEEN_ALBEDO_0[_S607] + (SHEEN_ALBEDO_0[_S605 + 1U] - SHEEN_ALBEDO_0[_S607]) * _S598;
            SheenProfile _S609 = SheenProfile_x24init_0(true, (F32_exp((_S606 + (_S608 - _S606) * _S599))));
            profile_0 = _S609;
        }
    }
    else
    {
        profile_0 = _S586;
    }
    return profile_0;
}

static __device__ float3  max_0(float3  x_16, float3  y_4)
{
    float3  result_7;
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
        *_slang_vector_get_element_ptr(&result_7, i_7) = (F32_max((_slang_vector_get_element(x_16, i_7)), (_slang_vector_get_element(y_4, i_7))));
        i_7 = i_7 + int(1);
    }
    return result_7;
}

static __device__ float3  min_1(float3  x_17, float3  y_5)
{
    float3  result_8;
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
        *_slang_vector_get_element_ptr(&result_8, i_8) = (F32_min((_slang_vector_get_element(x_17, i_8)), (_slang_vector_get_element(y_5, i_8))));
        i_8 = i_8 + int(1);
    }
    return result_8;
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
    float3  _S610 = make_float3 (0.0f);
    bool _S611 = (coat_frame_1.ior) > 0.0f;
    float3  series_0;
    if(_S611)
    {
        float _S612 = coat_frame_1.ior * coat_frame_1.ior;
        float _S613 = _S612 * _S612;
        float _S614 = coat_frame_1.ior - 1.0f;
        float _S615 = coat_frame_1.ior + 1.0f;
        float _S616 = _S612 - 1.0f;
        float _S617 = _S612 + 1.0f;
        float _S618 = _S613 - 1.0f;
        float _S619 = _S617 * _S618;
        float _S620 = 0.5f + _S614 * (3.0f * coat_frame_1.ior + 1.0f) / (6.0f * _S615 * _S615) + _S612 * _S616 * _S616 / (_S617 * _S617 * _S617) * (F32_log((_S614 / _S615))) - 2.0f * _S612 * coat_frame_1.ior * (_S612 + 2.0f * coat_frame_1.ior - 1.0f) / _S619 + 8.0f * _S613 * (_S613 + 1.0f) / (_S619 * _S618) * (F32_log((coat_frame_1.ior)));
        float _S621 = 1.0f - (1.0f - _S620) / _S612;
        float3  _S622 = make_float3 (1.0f) - material_7.albedo;
        float3  _S623 = clamp_1(material_7.albedo + _S622 / make_float3 (21.0f) - (make_float3 (1.0f) - material_7.specular_tint) * (material_7.albedo + _S622 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S610, make_float3 (1.0f));
        float3  _S624 = mix_0(material_7.albedo, _S623, material_7.metallic);
        float3  _S625 = material_7.coat_tint;
        float3  _S626 = _S625 * _S625 * make_float3 (1.0f - _S621) / (make_float3 (1.0f) - _S624 * make_float3 (_S621));
        series_0 = _S626;
    }
    else
    {
        series_0 = _S610;
    }
    return series_0;
}

__device__ __forceinline__ float3  reflectedHalf(float3  in_dir_1, float3  out_dir_0)
{
    float3  _S627 = negate_0(in_dir_1);
    float3  _S628 = _S627 + out_dir_0;
    float3  _S629 = ((((_S628)) * make_float3(rnorm3df(((_S628)).x, ((_S628)).y, ((_S628)).z))));
    return _S629;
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
    float _S630 = (F32_sqrt(((F32_max((0.0f), (1.0f - cos_theta_0 * cos_theta_0))))));
    float _S631 = eta_i_0 / eta_o_0 * _S630;
    bool _S632 = _S631 < 1.0f;
    float kr_0;
    if(_S632)
    {
        float _S633 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S631 * _S631))))));
        bool _S634 = eta_i_0 == eta_o_0;
        float _S635 = _slang_select(_S634, cos_theta_0,_S633);
        float _S636 = eta_o_0 * cos_theta_0;
        float _S637 = eta_i_0 * _S635;
        float _S638 = (_S636 - _S637) / (_S636 + _S637);
        float _S639 = eta_i_0 * cos_theta_0;
        float _S640 = eta_o_0 * _S635;
        float _S641 = (_S639 - _S640) / (_S639 + _S640);
        float _S642 = (_S638 * _S638 + _S641 * _S641) / 2.0f;
        kr_0 = _S642;
    }
    else
    {
        kr_0 = 1.0f;
    }
    return kr_0;
}

static __device__ float3  refract_0(float3  i_9, float3  n_7, float eta_0)
{
    float _S643 = dot_0(n_7, i_9);
    float _S644 = 1.0f - eta_0 * eta_0 * (1.0f - _S643 * _S643);
    if(_S644 < 0.0f)
    {
        return make_float3 (0.0f);
    }
    return make_float3 (eta_0) * i_9 - make_float3 (eta_0 * _S643 + (F32_sqrt((_S644)))) * n_7;
}

static __device__ float3  reflect_0(float3  i_10, float3  n_8)
{
    return i_10 - make_float3 (2.0f * dot_0(n_8, i_10)) * n_8;
}

__device__ float anisotropicG1(float3  w_1, float2  alphas_2)
{
    float _S645 = (F32_max((w_1.z), (0.0f)));
    return 2.0f * _S645 / (_S645 + length_0(make_float3 (alphas_2.x * w_1.x, alphas_2.y * w_1.y, _S645)));
}

__device__ float smithG1(float alpha_3, float n_dot_x_0)
{
    bool _S646 = !(alpha_3 > 0.0f);
    if(_S646)
    {
        return 1.0f;
    }
    float _S647 = alpha_3 * alpha_3;
    return 2.0f * n_dot_x_0 / (n_dot_x_0 + (F32_sqrt((_S647 + (1.0f - _S647) * n_dot_x_0 * n_dot_x_0))));
}

__device__ float maskingG1(float3  l_0, float3  n_i_3, float side_0, float alpha_4, AnisotropicFrame frame_2)
{
    bool _S648 = (frame_2.alphas.x) > 0.0f;
    if(_S648)
    {
        float3  _S649 = anisotropicLocal(l_0, frame_2.tangent, n_i_3 * make_float3 (side_0));
        float _S650 = anisotropicG1(_S649, frame_2.alphas);
        return _S650;
    }
    float _S651 = smithG1(alpha_4, (F32_max((side_0 * dot_0(n_i_3, l_0)), (0.0f))));
    return _S651;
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
    HalfTerms_0 _S652;
    (&_S652)->v_dot_h_0 = v_dot_h_1;
    (&_S652)->refracted_1 = refracted_2;
    (&_S652)->F_dielectric_0 = F_dielectric_1;
    (&_S652)->G1_l_0 = G1_l_1;
    return _S652;
}

struct CoatLayer_0
{
    float3  coat_0;
    float3  up_0;
    float3  through_0;
};

static __device__ CoatLayer_0 CoatLayer_x24init_0(float3  coat_1, float3  up_1, float3  through_1)
{
    CoatLayer_0 _S653;
    (&_S653)->coat_0 = coat_1;
    (&_S653)->up_0 = up_1;
    (&_S653)->through_0 = through_1;
    return _S653;
}

__device__ __forceinline__ float coatFresnel(float3  in_dir_2, float3  v_5, float3  coat_h_1, CoatFrame coat_frame_2, float eta_i_1, bool behind_0)
{
    float _S654 = dot_0(coat_frame_2.normal, reflect_0(in_dir_2, coat_h_1));
    float _S655 = (F32_abs((dot_0(v_5, coat_h_1))));
    float _S656 = eta_i_1 / coat_frame_2.ior * (F32_sqrt(((F32_max((1.0f - _S655 * _S655), (0.0f))))));
    float _S657 = (F32_sqrt(((F32_max((1.0f - _S656 * _S656), (0.0f))))));
    float _S658 = _slang_select(behind_0, _S657,_S655);
    float _S659 = _slang_select(behind_0, coat_frame_2.ior,1.0f);
    float _S660 = _slang_select(behind_0, 1.0f,coat_frame_2.ior);
    float _S661 = fresnel(_S658, _S659, _S660);
    float _S662 = smithG1(coat_frame_2.alpha, _S654);
    float _S663 = _S661 * _S662;
    bool _S664 = _S654 > 0.0f;
    float _S665 = _slang_select(_S664, _S663,0.0f);
    return _S665;
}

static __device__ Weights Weights_x24init_0(float v_dot_h_2, float3  refracted_3, float3  F_0, float reflect_weight_0, float3  diffuse_weight_0, float3  refract_weight_0, float p_diffuse_0, float p_reflect_0, float p_refract_0, float p_sheen_velvet_0, float p_toon_0, float3  sheen_0, float3  toon_0, float3  coat_2, float p_coat_0, float translucent_share_0)
{
    Weights _S666;
    (&_S666)->v_dot_h = v_dot_h_2;
    (&_S666)->refracted = refracted_3;
    (&_S666)->F = F_0;
    (&_S666)->reflect_weight = reflect_weight_0;
    (&_S666)->diffuse_weight = diffuse_weight_0;
    (&_S666)->refract_weight = refract_weight_0;
    (&_S666)->p_diffuse = p_diffuse_0;
    (&_S666)->p_reflect = p_reflect_0;
    (&_S666)->p_refract = p_refract_0;
    (&_S666)->p_sheen_velvet = p_sheen_velvet_0;
    (&_S666)->p_toon = p_toon_0;
    (&_S666)->sheen = sheen_0;
    (&_S666)->toon = toon_0;
    (&_S666)->coat = coat_2;
    (&_S666)->p_coat = p_coat_0;
    (&_S666)->translucent_share = translucent_share_0;
    return _S666;
}

static __device__ bool any_1(bool3  x_19)
{
    bool result_9 = false;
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
        if(result_9)
        {
            result_9 = true;
        }
        else
        {
            result_9 = (bool((_slang_vector_get_element(x_19, i_11))));
        }
        i_11 = i_11 + int(1);
    }
    return result_9;
}

__device__ float translucentShare(BSDFMaterial material_8)
{
    float _S667 = rgb_to_greyscale(material_8.translucent);
    float _S668 = rgb_to_greyscale(material_8.albedo);
    float _S669 = _S667 / (_S668 + _S667);
    bool _S670 = _S667 > 0.0f;
    float _S671 = _slang_select(_S670, _S669,0.0f);
    return _S671;
}

__device__ __forceinline__ Weights lobeWeights(float3  in_dir_3, float3  v_6, float3  n_i_4, float3  h_1, float3  coat_h_2, float3  ggx_n_0, float3  coat_n_0, AnisotropicFrame frame_3, SheenProfile sheen_profile_0, CoatFrame coat_frame_3, float3  coat_series_0, BSDFMaterial material_9, float eta_i_2, float eta_o_1)
{
    float _S672 = (F32_min(((F32_sqrt((material_9.specular_level))) * (F32_abs((eta_i_2 - eta_o_1))) / (eta_i_2 + eta_o_1)), (0.9999847412109375f)));
    float _S673 = _S672 * _S672;
    float _S674 = (1.0f + _S672) / (1.0f - _S672);
    float3  _S675 = make_float3 (1.0f);
    float3  _S676 = make_float3 (0.0f);
    float sheen_component_0;
    float3  sheen_1;
    float3  scale_1;
    if(sheen_profile_0.on)
    {
        float _S677 = (F32_min((sheen_profile_0.albedo), (1.0f)));
        float3  _S678 = make_float3 (1.0f) - material_9.sheen * make_float3 (_S677);
        float _S679 = rgb_to_greyscale(material_9.sheen);
        float _S680 = _S679 * _S677;
        float3  _S681 = material_9.sheen / make_float3 ((F32_max((sheen_profile_0.albedo), (1.0f))));
        sheen_component_0 = _S680;
        sheen_1 = _S681;
        scale_1 = _S678;
    }
    else
    {
        sheen_component_0 = 0.0f;
        sheen_1 = _S676;
        scale_1 = _S675;
    }
    float _S682 = (F32_abs((material_9.toon.x)));
    bool _S683 = _S682 > 0.0f;
    float toon_component_0;
    float3  toon_1;
    if(_S683)
    {
        float _S684 = (F32_min((_S682), (1.0f)));
        float3  scale_2 = scale_1 * make_float3 (1.0f - _S684);
        float _S685 = rgb_to_greyscale(material_9.albedo);
        float _S686 = _S684 * _S685;
        float3  _S687 = make_float3 (_S684) * material_9.albedo;
        toon_component_0 = _S686;
        toon_1 = _S687;
        scale_1 = scale_2;
    }
    else
    {
        toon_component_0 = 0.0f;
        toon_1 = _S676;
    }
    bool _S688 = (material_9.metallic) > 0.0f;
    float3  rebounce_0;
    if(_S688)
    {
        float _S689 = frame_3.alphas.x;
        float _S690 = (F32_sqrt(((F32_min((_S689), (frame_3.alphas.y))))));
        bool _S691 = _S689 > 0.0f;
        float _S692 = _slang_select(_S691, _S690,material_9.roughness);
        float _S693 = _S692 * _S692;
        float _S694 = (F32_pow((_S693), (1.81585001945495605f))) * (2.15371990203857422f - 0.73285001516342163f * _S693) / (1.0f + 1.28094995021820068f * _S693);
        bool _S695 = _S693 > 0.0f;
        float _S696 = _slang_select(_S695, _S694,0.0f);
        float _S697 = clamp_0(dot_0(n_i_4, v_6), 0.0f, 1.0f);
        float _S698 = _S693 * _S692;
        float _S699 = (F32_min((1.00064504146575928f - _S692 * (0.00375499995425344f + _S697 * (-0.04133399948477745f + _S697 * (-0.90938502550125122f + _S697 * 0.35275399684906006f))) - _S693 * (0.27602800726890564f + _S697 * (1.27023398876190186f + _S697 * 0.04740000143647194f)) - _S698 * (0.31452900171279907f - _S697 * 0.34830701351165771f) + _S698 * _S692 * 0.27229699492454529f), (1.0f)));
        float3  _S700 = make_float3 (1.0f) - material_9.albedo;
        float3  _S701 = clamp_1(material_9.albedo + _S700 / make_float3 (21.0f) - (make_float3 (1.0f) - material_9.specular_tint) * (material_9.albedo + _S700 * make_float3 (0.46266436576843262f)) * make_float3 (0.14009036123752594f), _S676, _S675);
        float3  _S702 = min_1(make_float3 (1.0f) / (make_float3 (1.0f) - _S701 * make_float3 (_S696)), make_float3 (1.0f / (F32_max((_S699), (0.0000152587890625f)))));
        rebounce_0 = _S702;
    }
    else
    {
        rebounce_0 = _S675;
    }
    float _S703 = dot_0(h_1, v_6);
    float _S704 = (F32_abs((_S703)));
    bool _S705 = eta_i_2 > eta_o_1;
    float _S706 = _slang_select(_S705, _S674,1.0f);
    float _S707 = _slang_select(_S705, 1.0f,_S674);
    float _S708 = fresnel(_S704, _S706, _S707);
    float _S709 = eta_i_2 * eta_i_2;
    float _S710 = eta_o_1 * eta_o_1;
    bool _S711 = (_S709 * (1.0f - _S703 * _S703)) >= _S710;
    float3  _S712 = material_9.specular_tint * make_float3 (_S673);
    float3  _S713 = make_float3 (1.0f) - _S712;
    float _S714 = 1.0f - _S673;
    float3  _S715 = _S712 + _S713 * make_float3 (_S708 - _S673) / make_float3 (_S714);
    float3  _S716 = _slang_select(_S711, _S675,_S715);
    bool _S717 = (material_9.transmission) > 0.0f;
    bool _S718;
    if(_S717)
    {
        _S718 = !_S711;
    }
    else
    {
        _S718 = false;
    }
    float3  refracted_4;
    if(_S718)
    {
        float _S719 = eta_i_2 / eta_o_1;
        float3  _S720 = refract_0(in_dir_3, h_1, _S719);
        float3  _S721 = ((((_S720)) * make_float3(rnorm3df(((_S720)).x, ((_S720)).y, ((_S720)).z))));
        refracted_4 = _S721;
    }
    else
    {
        refracted_4 = _S676;
    }
    float _S722 = 1.0f - material_9.metallic;
    float _S723 = (1.0f - material_9.transmission) * _S722;
    bool _S724 = _S723 > 0.0f;
    float G1_l_2;
    if(_S724)
    {
        float _S725 = material_9.roughness;
        float _S726 = maskingG1(reflect_0(in_dir_3, h_1), n_i_4, 1.0f, _S725 * _S725, frame_3);
        G1_l_2 = _S726;
    }
    else
    {
        G1_l_2 = 0.0f;
    }
    HalfTerms_0 _S727 = HalfTerms_x24init_0(_S703, refracted_4, _S716, G1_l_2);
    CoatLayer_0 _S728 = CoatLayer_x24init_0(_S676, _S675, _S675);
    bool _S729 = (dot_0(coat_h_2, coat_h_2)) > 0.0f;
    CoatLayer_0 layer_0;
    if(_S729)
    {
        float _S730 = coatFresnel(in_dir_3, v_6, coat_h_2, coat_frame_3, eta_i_2, _S705);
        float _S731 = material_9.coat * _S730;
        float3  _S732 = material_9.coat_tint;
        float3  _S733 = _S732 * _S732;
        float3  _S734 = _slang_select(_S705, _S733,_S675);
        float3  _S735 = make_float3 (_S731) * _S734;
        float _S736 = 1.0f - _S730;
        bool _S737 = !_S705;
        float3  _S738 = _slang_select(_S737, coat_series_0,_S675);
        float3  _S739 = mix_0(_S675, make_float3 (_S736) * _S738, material_9.coat);
        float3  _S740 = mix_0(_S675, make_float3 (_S736) * material_9.coat_tint, material_9.coat);
        CoatLayer_0 _S741 = CoatLayer_x24init_0(_S735, _S739, _S740);
        layer_0 = _S741;
    }
    else
    {
        layer_0 = _S728;
    }
    float3  _S742 = scale_1 * layer_0.coat_0;
    float _S743 = rgb_to_greyscale(_S742);
    float3  F_metal_0;
    if(_S688)
    {
        float _S744 = (F32_min(((F32_abs((_S727.v_dot_h_0)))), (1.0f)));
        float _S745 = 1.0f - _S744;
        float _S746 = _S745 * _S745;
        float3  _S747 = make_float3 (1.0f) - material_9.albedo;
        float3  _S748 = material_9.albedo + _S747 * make_float3 (0.46266436576843262f);
        float3  _S749 = clamp_1(material_9.albedo + _S747 * make_float3 (_S746) * make_float3 (_S746) * make_float3 (_S745) - (make_float3 (1.0f) - material_9.specular_tint) * _S748 * make_float3 (_S744) * make_float3 (_S746) * make_float3 (_S746) * make_float3 (_S746) * make_float3 (17.65138435363769531f), _S676, _S675);
        F_metal_0 = _S749;
    }
    else
    {
        F_metal_0 = _S676;
    }
    float3  _S750 = mix_0(_S727.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
    CoatLayer_0 _S751 = layer_0;
    float3  F_1 = _S750 * scale_1 * layer_0.up_0;
    float _S752 = rgb_to_greyscale(F_1);
    float3  _S753 = make_float3 (_S723) * (make_float3 (1.0f) - _S727.F_dielectric_0 * make_float3 (_S727.G1_l_0)) * scale_1;
    float3  _S754 = _S753 * _S751.up_0;
    float _S755 = material_9.transmission * _S722;
    float3  _S756 = make_float3 (_S755) * (make_float3 (1.0f) - _S727.F_dielectric_0) * scale_1;
    CoatLayer_0 _S757 = layer_0;
    float3  _S758 = _S756 * layer_0.through_0;
    float _S759 = (F32_max((_S752), (0.0f)));
    float _S760 = rgb_to_greyscale(_S754);
    float _S761 = (F32_max((_S760), (0.0f)));
    float _S762 = rgb_to_greyscale(_S758);
    float _S763 = length_0(_S727.refracted_1);
    float _S764 = sign_0(_S763);
    float _S765 = (F32_max((_S762 * _S764), (0.0f)));
    float _S766 = _S759 + _S761 + _S765 + toon_component_0 + _S743;
    float _S767 = (F32_min((sheen_component_0), (1.0f)));
    bool _S768 = sheen_component_0 > 0.0f;
    if(_S768)
    {
        _S718 = !(_S766 > 0.0f);
    }
    else
    {
        _S718 = false;
    }
    float _S769 = _slang_select(_S718, 1.0f,_S767);
    float _S770 = (1.0f - _S769) / (F32_max((_S766), (0.0000152587890625f)));
    float _S771 = _S761 * _S770;
    float _S772 = _S759 * _S770;
    float _S773 = _S765 * _S770;
    Weights _S774 = Weights_x24init_0(_S727.v_dot_h_0, _S727.refracted_1, F_1, 1.0f, _S754, _S758, _S771, _S772, _S773, _S769, toon_component_0 * _S770, sheen_1, toon_1, _S742, _S743 * _S770, 0.0f);
    bool _S775 = any_1(ggx_n_0 != h_1);
    Weights leaving_0;
    if(_S775)
    {
        float _S776 = dot_0(ggx_n_0, v_6);
        float _S777 = (F32_abs((_S776)));
        float _S778 = _slang_select(_S705, _S674,1.0f);
        float _S779 = _slang_select(_S705, 1.0f,_S674);
        float _S780 = fresnel(_S777, _S778, _S779);
        bool _S781 = (_S709 * (1.0f - _S776 * _S776)) >= _S710;
        float3  _S782 = _S712 + _S713 * make_float3 (_S780 - _S673) / make_float3 (_S714);
        float3  _S783 = _slang_select(_S781, _S675,_S782);
        if(_S717)
        {
            _S718 = !_S781;
        }
        else
        {
            _S718 = false;
        }
        if(_S718)
        {
            float _S784 = eta_i_2 / eta_o_1;
            float3  _S785 = refract_0(in_dir_3, ggx_n_0, _S784);
            float3  _S786 = ((((_S785)) * make_float3(rnorm3df(((_S785)).x, ((_S785)).y, ((_S785)).z))));
            refracted_4 = _S786;
        }
        else
        {
            refracted_4 = _S676;
        }
        if(_S724)
        {
            float _S787 = material_9.roughness;
            float _S788 = maskingG1(reflect_0(in_dir_3, ggx_n_0), n_i_4, 1.0f, _S787 * _S787, frame_3);
            G1_l_2 = _S788;
        }
        else
        {
            G1_l_2 = 0.0f;
        }
        HalfTerms_0 _S789 = HalfTerms_x24init_0(_S776, refracted_4, _S783, G1_l_2);
        float _S790 = rgb_to_greyscale(_S742);
        if(_S688)
        {
            float _S791 = (F32_min(((F32_abs((_S789.v_dot_h_0)))), (1.0f)));
            float _S792 = 1.0f - _S791;
            float _S793 = _S792 * _S792;
            float3  _S794 = make_float3 (1.0f) - material_9.albedo;
            float3  _S795 = material_9.albedo + _S794 * make_float3 (0.46266436576843262f);
            float3  _S796 = clamp_1(material_9.albedo + _S794 * make_float3 (_S793) * make_float3 (_S793) * make_float3 (_S792) - (make_float3 (1.0f) - material_9.specular_tint) * _S795 * make_float3 (_S791) * make_float3 (_S793) * make_float3 (_S793) * make_float3 (_S793) * make_float3 (17.65138435363769531f), _S676, _S675);
            F_metal_0 = _S796;
        }
        else
        {
            F_metal_0 = _S676;
        }
        float3  _S797 = mix_0(_S789.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
        float3  F_2 = _S797 * scale_1 * _S751.up_0;
        float _S798 = rgb_to_greyscale(F_2);
        float3  _S799 = make_float3 (_S723) * (make_float3 (1.0f) - _S789.F_dielectric_0 * make_float3 (_S789.G1_l_0)) * scale_1 * _S751.up_0;
        float3  _S800 = make_float3 (_S755) * (make_float3 (1.0f) - _S789.F_dielectric_0) * scale_1 * _S757.through_0;
        float _S801 = (F32_max((_S798), (0.0f)));
        float _S802 = rgb_to_greyscale(_S799);
        float _S803 = (F32_max((_S802), (0.0f)));
        float _S804 = rgb_to_greyscale(_S800);
        float _S805 = sign_0(length_0(_S789.refracted_1));
        float _S806 = (F32_max((_S804 * _S805), (0.0f)));
        float _S807 = _S801 + _S803 + _S806 + toon_component_0 + _S790;
        if(_S768)
        {
            _S718 = !(_S807 > 0.0f);
        }
        else
        {
            _S718 = false;
        }
        float _S808 = _slang_select(_S718, 1.0f,_S767);
        float _S809 = (1.0f - _S808) / (F32_max((_S807), (0.0000152587890625f)));
        float _S810 = _S803 * _S809;
        float _S811 = _S801 * _S809;
        float _S812 = _S806 * _S809;
        Weights _S813 = Weights_x24init_0(_S789.v_dot_h_0, _S789.refracted_1, F_2, 1.0f, _S799, _S800, _S810, _S811, _S812, _S808, toon_component_0 * _S809, sheen_1, toon_1, _S742, _S790 * _S809, 0.0f);
        leaving_0 = _S813;
    }
    else
    {
        leaving_0 = _S774;
    }
    bool _S814 = any_1(coat_n_0 != coat_h_2);
    if(_S814)
    {
        _S718 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
    }
    else
    {
        _S718 = false;
    }
    Weights coated_0;
    if(_S718)
    {
        bool _S815 = (dot_0(coat_n_0, coat_n_0)) > 0.0f;
        if(_S815)
        {
            float _S816 = coatFresnel(in_dir_3, v_6, coat_n_0, coat_frame_3, eta_i_2, _S705);
            float _S817 = material_9.coat * _S816;
            float3  _S818 = material_9.coat_tint;
            float3  _S819 = _S818 * _S818;
            float3  _S820 = _slang_select(_S705, _S819,_S675);
            float3  _S821 = make_float3 (_S817) * _S820;
            float _S822 = 1.0f - _S816;
            bool _S823 = !_S705;
            float3  _S824 = _slang_select(_S823, coat_series_0,_S675);
            float3  _S825 = mix_0(_S675, make_float3 (_S822) * _S824, material_9.coat);
            float3  _S826 = mix_0(_S675, make_float3 (_S822) * material_9.coat_tint, material_9.coat);
            CoatLayer_0 _S827 = CoatLayer_x24init_0(_S821, _S825, _S826);
            layer_0 = _S827;
        }
        else
        {
            layer_0 = _S728;
        }
        float3  _S828 = scale_1 * layer_0.coat_0;
        float _S829 = rgb_to_greyscale(_S828);
        if(_S688)
        {
            float _S830 = (F32_min(((F32_abs((_S727.v_dot_h_0)))), (1.0f)));
            float _S831 = 1.0f - _S830;
            float _S832 = _S831 * _S831;
            float3  _S833 = make_float3 (1.0f) - material_9.albedo;
            float3  _S834 = material_9.albedo + _S833 * make_float3 (0.46266436576843262f);
            float3  _S835 = clamp_1(material_9.albedo + _S833 * make_float3 (_S832) * make_float3 (_S832) * make_float3 (_S831) - (make_float3 (1.0f) - material_9.specular_tint) * _S834 * make_float3 (_S830) * make_float3 (_S832) * make_float3 (_S832) * make_float3 (_S832) * make_float3 (17.65138435363769531f), _S676, _S675);
            F_metal_0 = _S835;
        }
        else
        {
            F_metal_0 = _S676;
        }
        float3  _S836 = mix_0(_S727.F_dielectric_0, F_metal_0 * rebounce_0, material_9.metallic);
        CoatLayer_0 _S837 = layer_0;
        float3  F_3 = _S836 * scale_1 * layer_0.up_0;
        float _S838 = rgb_to_greyscale(F_3);
        float3  _S839 = _S753 * _S837.up_0;
        float3  _S840 = _S756 * layer_0.through_0;
        float _S841 = (F32_max((_S838), (0.0f)));
        float _S842 = rgb_to_greyscale(_S839);
        float _S843 = (F32_max((_S842), (0.0f)));
        float _S844 = rgb_to_greyscale(_S840);
        float _S845 = sign_0(_S763);
        float _S846 = (F32_max((_S844 * _S845), (0.0f)));
        float _S847 = _S841 + _S843 + _S846 + toon_component_0 + _S829;
        if(_S768)
        {
            _S718 = !(_S847 > 0.0f);
        }
        else
        {
            _S718 = false;
        }
        float _S848 = _slang_select(_S718, 1.0f,_S767);
        float _S849 = (1.0f - _S848) / (F32_max((_S847), (0.0000152587890625f)));
        float _S850 = _S843 * _S849;
        float _S851 = _S841 * _S849;
        float _S852 = _S846 * _S849;
        Weights _S853 = Weights_x24init_0(_S727.v_dot_h_0, _S727.refracted_1, F_3, 1.0f, _S839, _S840, _S850, _S851, _S852, _S848, toon_component_0 * _S849, sheen_1, toon_1, _S828, _S829 * _S849, 0.0f);
        coated_0 = _S853;
    }
    else
    {
        coated_0 = _S774;
    }
    float _S854 = translucentShare(material_9);
    return Weights_x24init_0(leaving_0.v_dot_h, leaving_0.refracted, leaving_0.F, leaving_0.reflect_weight, _S774.diffuse_weight, leaving_0.refract_weight, _S774.p_diffuse, leaving_0.p_reflect, leaving_0.p_refract, _S774.p_sheen_velvet, _S774.p_toon, sheen_1, toon_1, coated_0.coat, coated_0.p_coat, _S854);
}

__device__ __forceinline__ float diffusePDF(float n_i_dot_l_0, float n_i_dot_v_0, BSDFMaterial material_10, Weights w_2)
{
    float _S855 = w_2.p_diffuse * n_i_dot_l_0 * 0.31830987334251404f;
    float _S856 = w_2.p_diffuse * (F32_abs((n_i_dot_l_0))) * 0.31830987334251404f;
    float _S857 = 1.0f - w_2.translucent_share;
    bool _S858 = n_i_dot_l_0 < 0.0f;
    float _S859 = _slang_select(_S858, w_2.translucent_share,_S857);
    float _S860 = _S856 * _S859;
    bool _S861 = (w_2.translucent_share) > 0.0f;
    float _S862 = _slang_select(_S861, _S860,_S855);
    bool _S863 = n_i_dot_v_0 > 0.0f;
    float _S864 = _slang_select(_S863, _S862,0.0f);
    return _S864;
}

__device__ __forceinline__ float3  diffuseBSDF(float3  l_1, float3  n_i_5, BSDFMaterial material_11, Weights w_3)
{
    bool _S865 = (dot_0(n_i_5, l_1)) < 0.0f;
    float3  _S866 = _slang_select(_S865, material_11.translucent,material_11.albedo);
    float _S867 = 1.0f - w_3.translucent_share;
    float _S868 = _slang_select(_S865, w_3.translucent_share,_S867);
    float3  _S869 = _S866 / make_float3 (_S868);
    bool _S870 = (w_3.translucent_share) > 0.0f;
    float3  _S871 = _slang_select(_S870, _S869,material_11.albedo);
    return w_3.diffuse_weight * _S871 / make_float3 (w_3.p_diffuse);
}

__device__ float anisotropicD(float3  h_2, float2  alphas_3)
{
    float _S872 = alphas_3.x;
    float _S873 = h_2.x / _S872;
    float _S874 = alphas_3.y;
    float _S875 = h_2.y / _S874;
    float _S876 = h_2.z;
    float _S877 = _S873 * _S873 + _S875 * _S875 + _S876 * _S876;
    return 1.0f / (F32_max((3.14159274101257324f * _S872 * _S874 * _S877 * _S877), (1.17549435082228751e-38f)));
}

__device__ float trowbridgeReitz(float alpha_5, float n_dot_h_0)
{
    float _S878 = alpha_5 * alpha_5;
    float _S879 = (1.0f - n_dot_h_0) * (1.0f + n_dot_h_0) + _S878 * n_dot_h_0 * n_dot_h_0;
    return _S878 / (F32_max((3.14159274101257324f * _S879 * _S879), (1.17549435082228751e-38f)));
}

__device__ __forceinline__ float vndfPDF(float3  v_7, float3  h_3, float3  n_i_6, float n_i_dot_v_1, float alpha_6, AnisotropicFrame frame_4, float v_dot_h_3)
{
    float _S880 = dot_0(n_i_6, h_3);
    bool _S881 = (frame_4.alphas.x) > 0.0f;
    bool _S882;
    if(_S881)
    {
        float3  _S883 = anisotropicLocal(v_7, frame_4.tangent, n_i_6);
        float _S884 = anisotropicG1(_S883, frame_4.alphas);
        float3  _S885 = anisotropicLocal(h_3, frame_4.tangent, n_i_6);
        float _S886 = anisotropicD(_S885, frame_4.alphas);
        float _S887 = _S884 * _S886;
        float _S888 = _S887 * v_dot_h_3 / n_i_dot_v_1;
        bool _S889 = v_dot_h_3 > 0.0f;
        if(_S889)
        {
            _S882 = _S880 > 0.0f;
        }
        else
        {
            _S882 = false;
        }
        if(_S882)
        {
            _S882 = n_i_dot_v_1 > 0.0f;
        }
        else
        {
            _S882 = false;
        }
        float _S890 = _slang_select(_S882, _S888,0.0f);
        return _S890;
    }
    float _S891 = smithG1(alpha_6, n_i_dot_v_1);
    float _S892 = _S891 * v_dot_h_3;
    float _S893 = trowbridgeReitz(alpha_6, _S880);
    float _S894 = _S892 * _S893 / n_i_dot_v_1;
    bool _S895 = alpha_6 > 0.0f;
    if(_S895)
    {
        _S882 = v_dot_h_3 > 0.0f;
    }
    else
    {
        _S882 = false;
    }
    if(_S882)
    {
        _S882 = _S880 > 0.0f;
    }
    else
    {
        _S882 = false;
    }
    if(_S882)
    {
        _S882 = n_i_dot_v_1 > 0.0f;
    }
    else
    {
        _S882 = false;
    }
    float _S896 = _slang_select(_S882, _S894,0.0f);
    return _S896;
}

__device__ __forceinline__ float refractPDF(float l_dot_h_0, float pdf_h_0, Weights w_4, float eta_i_3, float eta_o_2)
{
    float _S897 = eta_i_3 * w_4.v_dot_h + eta_o_2 * l_dot_h_0;
    float _S898 = w_4.p_refract * pdf_h_0 * eta_o_2 * eta_o_2 * (F32_abs((l_dot_h_0))) / (_S897 * _S897);
    bool _S899 = eta_i_3 != eta_o_2;
    bool _S900;
    if(_S899)
    {
        _S900 = l_dot_h_0 < 0.0f;
    }
    else
    {
        _S900 = false;
    }
    float _S901 = _slang_select(_S900, _S898,0.0f);
    return _S901;
}

static __device__ float3  sqrt_1(float3  x_20)
{
    float3  result_10;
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
        *_slang_vector_get_element_ptr(&result_10, i_12) = (F32_sqrt((_slang_vector_get_element(x_20, i_12))));
        i_12 = i_12 + int(1);
    }
    return result_10;
}

__device__ __forceinline__ float3  refractBSDF(float G1_l_3, BSDFMaterial material_12, Weights w_5)
{
    bool _S902 = (material_12.ior) == 1.0f;
    float _S903 = _slang_select(_S902, 1.0f,G1_l_3);
    return w_5.refract_weight * make_float3 (_S903) * sqrt_1(material_12.albedo) / make_float3 (w_5.p_refract);
}

__device__ __forceinline__ float reflectPDF(float pdf_h_1, Weights w_6)
{
    float _S904 = w_6.p_reflect * pdf_h_1 / (4.0f * w_6.v_dot_h);
    bool _S905 = pdf_h_1 > 0.0f;
    float _S906 = _slang_select(_S905, _S904,0.0f);
    return _S906;
}

__device__ __forceinline__ float3  reflectBSDF(float G1_l_4, Weights w_7)
{
    float3  _S907 = make_float3 (0.0f);
    float3  _S908 = make_float3 (w_7.reflect_weight * G1_l_4) * w_7.F / make_float3 (w_7.p_reflect);
    bool _S909 = (w_7.p_reflect) > 0.0f;
    float3  _S910 = _slang_select(_S909, _S908,_S907);
    return _S910;
}

__device__ __forceinline__ float sheenVelvetPDF(float n_i_dot_l_1, float n_i_dot_v_2, Weights w_8)
{
    float _S911 = w_8.p_sheen_velvet * 0.5f * 0.31830987334251404f;
    bool _S912 = n_i_dot_l_1 > 0.0f;
    bool _S913;
    if(_S912)
    {
        _S913 = n_i_dot_v_2 > 0.0f;
    }
    else
    {
        _S913 = false;
    }
    float _S914 = _slang_select(_S913, _S911,0.0f);
    return _S914;
}

__device__ __forceinline__ float3  sheenVelvetBSDF(float3  l_2, float3  v_8, float3  h_4, float3  n_i_7, BSDFMaterial material_13, Weights w_9)
{
    float _S915 = dot_0(n_i_7, h_4);
    float _S916 = (F32_max((dot_0(n_i_7, l_2)), (0.0f)));
    float _S917 = (F32_max((dot_0(n_i_7, v_8)), (0.0f)));
    bool _S918 = (material_13.velvet) > 0.0f;
    float f_1;
    if(_S918)
    {
        float _S919 = (F32_max((material_13.sheen_roughness), (0.00999999977648258f)));
        float _S920 = _S919 * _S919;
        float _S921 = (F32_max((1.0f - _S915 * _S915), (0.0000152587890625f)));
        float _S922 = (F32_exp((- _S915 * _S915 / (_S921 * _S920)))) / (3.14159274101257324f * _S920 * _S921 * _S921) * (F32_min((1.0f), (2.0f * _S915 * (F32_min((_S916), (_S917))) / (F32_max(((F32_abs((dot_0(h_4, v_8))))), (0.0000152587890625f)))))) / (F32_max((4.0f * _S916 * _S917), (0.0000152587890625f)));
        f_1 = _S922;
    }
    else
    {
        float _S923 = 1.0f / (F32_max((material_13.sheen_roughness), (0.05000000074505806f)));
        float _S924 = (2.0f + _S923) * (F32_pow(((F32_max((1.0f - _S915 * _S915), (0.0f)))), (0.5f * _S923))) * 0.5f * 0.31830987334251404f / (F32_max((4.0f * (_S916 + _S917 - _S916 * _S917)), (0.0000152587890625f)));
        f_1 = _S924;
    }
    return w_9.sheen * make_float3 (f_1 * _S916 * 2.0f * 3.14159274101257324f / w_9.p_sheen_velvet);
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

__device__ __forceinline__ float toonP(float t_8, float a_5, float s_1)
{
    float _S925 = (F32_max((1.0f - (t_8 - a_5) / (F32_max((s_1), (0.0000152587890625f)))), (0.0f)));
    bool _S926 = t_8 < a_5;
    float _S927 = _slang_select(_S926, 1.0f,_S925);
    return _S927;
}

__device__ __forceinline__ float toonIntegral(float t_9, float a_6, float s_2, bool glossy_0)
{
    float _S928 = (F32_min((t_9), (a_6)));
    float _S929 = (F32_sin((_S928)));
    float _S930 = _S929 * _S929 / 2.0f;
    float _S931 = 1.0f - (F32_cos((_S928)));
    float _S932 = _slang_select(glossy_0, _S931,_S930);
    bool _S933 = t_9 > a_6;
    bool _S934;
    if(_S933)
    {
        _S934 = s_2 > 0.0f;
    }
    else
    {
        _S934 = false;
    }
    float integral_0;
    if(_S934)
    {
        if(glossy_0)
        {
            float _S935 = (F32_cos((a_6)));
            float _S936 = (F32_cos((t_9)));
            float integral_1 = _S932 + ((1.0f + a_6 / s_2) * (_S935 - _S936) - ((F32_sin((t_9))) - t_9 * _S936 - ((F32_sin((a_6))) - a_6 * _S935)) / s_2);
            integral_0 = integral_1;
        }
        else
        {
            float _S937 = 2.0f * a_6;
            float _S938 = (F32_cos((_S937)));
            float _S939 = 2.0f * t_9;
            float _S940 = (F32_cos((_S939)));
            float integral_2 = _S932 + ((1.0f + a_6 / s_2) * (_S938 - _S940) / 4.0f - ((F32_sin((_S939))) / 8.0f - t_9 * _S940 / 4.0f - ((F32_sin((_S937))) / 8.0f - a_6 * _S938 / 4.0f)) / s_2);
            integral_0 = integral_2;
        }
    }
    else
    {
        integral_0 = _S932;
    }
    return integral_0;
}

static __device__ ToonProfile ToonProfile_x24init_0(bool glossy_1, float a_7, float s_3, float b_2, float norm_0, float view_0, float3  axis_0)
{
    ToonProfile _S941;
    (&_S941)->glossy = glossy_1;
    (&_S941)->a = a_7;
    (&_S941)->s = s_3;
    (&_S941)->b = b_2;
    (&_S941)->norm = norm_0;
    (&_S941)->view = view_0;
    (&_S941)->axis = axis_0;
    return _S941;
}

__device__ __forceinline__ ToonProfile toonProfile(float3  v_9, float3  n_i_8, BSDFMaterial material_14)
{
    float _S942 = material_14.toon.x;
    bool _S943 = _S942 < 0.0f;
    float _S944 = clamp_0(material_14.toon.y / _S942, 0.00000999999974738f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S945 = clamp_0(material_14.toon.z / _S942, 0.0f, 1.0f) * 3.14159274101257324f / 2.0f;
    float _S946 = (F32_min((_S944 + _S945), (1.57079637050628662f)));
    float _S947 = dot_0(n_i_8, v_9);
    float _S948 = toonP((F32_acos(((F32_min((_S947), (1.0f)))))), _S944, _S945);
    float3  axis_1;
    if(_S943)
    {
        float3  _S949 = make_float3 (2.0f * _S947) * n_i_8 - v_9;
        float3  _S950 = ((((_S949)) * make_float3(rnorm3df(((_S949)).x, ((_S949)).y, ((_S949)).z))));
        axis_1 = _S950;
    }
    else
    {
        axis_1 = n_i_8;
    }
    float _S951 = toonIntegral(_S946, _S944, _S945, _S943);
    return ToonProfile_x24init_0(_S943, _S944, _S945, _S946, 6.28318548202514648f * _S951, _S948, axis_1);
}

__device__ __forceinline__ float toonPDF(float3  l_3, float3  n_i_9, ToonProfile profile_1, Weights w_10)
{
    float _S952 = dot_0(n_i_9, l_3);
    float _S953 = dot_0(l_3, profile_1.axis);
    float _S954 = _slang_select(profile_1.glossy, _S953,_S952);
    float _S955 = (F32_acos((clamp_0(_S954, -1.0f, 1.0f))));
    float _S956 = toonP(_S955, profile_1.a, profile_1.s);
    float _S957 = w_10.p_toon * _S956;
    float _S958 = _slang_select(profile_1.glossy, 1.0f,_S952);
    float _S959 = _S957 * _S958 / profile_1.norm;
    bool _S960;
    if(profile_1.glossy)
    {
        _S960 = true;
    }
    else
    {
        _S960 = _S952 > 0.0f;
    }
    float _S961 = _slang_select(_S960, _S959,0.0f);
    return _S961;
}

__device__ __forceinline__ float3  toonBSDF(float3  l_4, float3  n_i_10, ToonProfile profile_2, Weights w_11)
{
    float _S962 = (F32_max((dot_0(n_i_10, l_4)), (0.0f)));
    float _S963 = _slang_select(profile_2.glossy, _S962,profile_2.view);
    return w_11.toon * make_float3 (_S963) / make_float3 (w_11.p_toon);
}

__device__ __forceinline__ float coatPDF(float3  v_10, float3  coat_h_3, CoatFrame coat_frame_4, Weights w_12)
{
    bool _S964 = !((coat_frame_4.alpha) > 0.0f);
    if(_S964)
    {
        return 0.0f;
    }
    float _S965 = dot_0(coat_frame_4.normal, v_10);
    float _S966 = smithG1(coat_frame_4.alpha, _S965);
    float _S967 = trowbridgeReitz(coat_frame_4.alpha, dot_0(coat_frame_4.normal, coat_h_3));
    return w_12.p_coat * (_S966 * _S967 / (4.0f * _S965));
}

__device__ __forceinline__ float3  coatBSDF(Weights w_13)
{
    return w_13.coat / make_float3 (w_13.p_coat);
}

__device__ __forceinline__ void BSDF(float3  in_dir_4, float3  out_dir_1, float3  n_9, BSDFMaterial material_15, float eta_i_4, float eta_o_3, bool refracted_5, Facets facets_0, FixedArray<float3 , 6>  * throughputs_0, FixedArray<float, 6>  * pdfs_0)
{
    float3  _S968 = negate_0(in_dir_4);
    float _S969 = dot_0(n_9, _S968);
    float _S970 = sign_0(_S969);
    float3  _S971 = n_9 * make_float3 (_S970);
    float _S972 = dot_0(_S971, out_dir_1);
    float _S973 = material_15.roughness;
    float _S974 = _S973 * _S973;
    AnisotropicFrame _S975 = anisotropicFrame(material_15, _S971);
    SheenProfile _S976 = sheenProfile(_S968, _S971, material_15);
    CoatFrame _S977 = coatFrame(material_15, _S971);
    float3  _S978 = coatSeries(_S977, material_15);
    float _S979 = rgb_to_greyscale(material_15.translucent);
    bool _S980 = _S979 > 0.0f;
    bool _S981 = (dot_0(n_9, out_dir_1) * _S969) < 0.0f;
    bool _S982 = (F32_abs((material_15.toon.x))) > 0.0f;
    float3  _S983 = facets_0.coat_h;
    bool _S984 = (dot_0(_S983, _S983)) > 0.0f;
    bool _S985;
    if(_S980)
    {
        _S985 = _S981;
    }
    else
    {
        _S985 = false;
    }
    bool _S986 = _S985 == refracted_5;
    bool _S987 = !refracted_5;
    if(_S987)
    {
        _S985 = _S982;
    }
    else
    {
        _S985 = false;
    }
    bool _S988;
    if(_S987)
    {
        _S988 = _S984;
    }
    else
    {
        _S988 = false;
    }
    float3  _S989 = make_float3 (0.0f);
    float3  ggx_n_1;
    if(refracted_5)
    {
        float3  _S990 = negate_0(make_float3 (eta_i_4) * _S968 + make_float3 (eta_o_3) * out_dir_1);
        float3  _S991 = ((((_S990)) * make_float3(rnorm3df(((_S990)).x, ((_S990)).y, ((_S990)).z))));
        float _S992 = sign_0(dot_0(_S991, _S971));
        float3  _S993 = _S991 * make_float3 (_S992);
        ggx_n_1 = _S993;
    }
    else
    {
        float3  _S994 = reflectedHalf(in_dir_4, out_dir_1);
        ggx_n_1 = _S994;
    }
    float3  _S995 = _slang_select(_S988, ggx_n_1,_S989);
    Weights _S996 = lobeWeights(in_dir_4, _S968, _S971, facets_0.h, facets_0.coat_h, ggx_n_1, _S995, _S975, _S976, _S977, _S978, material_15, eta_i_4, eta_o_3);
    FixedArray<float3 , 6>  _S997 = { { _S989, _S989, _S989, _S989, _S989, _S989 } };
    (*throughputs_0)[int(0)] = _S989;
    (*throughputs_0)[int(1)] = _S989;
    (*throughputs_0)[int(2)] = _S989;
    (*throughputs_0)[int(3)] = _S989;
    (*throughputs_0)[int(4)] = _S989;
    (*throughputs_0)[int(5)] = _S989;
    FixedArray<float, 6>  _S998 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
    (*pdfs_0)[int(0)] = 0.0f;
    (*pdfs_0)[int(1)] = 0.0f;
    (*pdfs_0)[int(2)] = 0.0f;
    (*pdfs_0)[int(3)] = 0.0f;
    (*pdfs_0)[int(4)] = 0.0f;
    (*pdfs_0)[int(5)] = 0.0f;
    bool _S999;
    if(_S986)
    {
        _S999 = (_S996.p_diffuse) > 0.0f;
    }
    else
    {
        _S999 = false;
    }
    if(_S999)
    {
        float _S1000 = diffusePDF(_S972, (F32_abs((_S969))), material_15, _S996);
        (*pdfs_0)[int(0)] = _S1000;
        float3  _S1001 = diffuseBSDF(out_dir_1, _S971, material_15, _S996);
        (*throughputs_0)[int(0)] = _S1001;
    }
    float _S1002 = _slang_select(refracted_5, _S996.p_refract,_S996.p_reflect);
    bool _S1003 = _S1002 > 0.0f;
    if(_S1003)
    {
        float _S1004 = vndfPDF(_S968, ggx_n_1, _S971, (F32_abs((_S969))), _S974, _S975, _S996.v_dot_h);
        if(refracted_5)
        {
            float _S1005 = refractPDF(dot_0(out_dir_1, ggx_n_1), _S1004, _S996, eta_i_4, eta_o_3);
            (*pdfs_0)[int(1)] = _S1005;
            float _S1006 = maskingG1(out_dir_1, _S971, -1.0f, _S974, _S975);
            float3  _S1007 = refractBSDF(_S1006, material_15, _S996);
            (*throughputs_0)[int(1)] = _S1007;
        }
        else
        {
            float _S1008 = reflectPDF(_S1004, _S996);
            (*pdfs_0)[int(2)] = _S1008;
            float _S1009 = maskingG1(out_dir_1, _S971, 1.0f, _S974, _S975);
            float3  _S1010 = reflectBSDF(_S1009, _S996);
            (*throughputs_0)[int(2)] = _S1010;
        }
    }
    if(_S987)
    {
        _S999 = (_S996.p_sheen_velvet) > 0.0f;
    }
    else
    {
        _S999 = false;
    }
    if(_S999)
    {
        float _S1011 = sheenVelvetPDF(_S972, (F32_abs((_S969))), _S996);
        (*pdfs_0)[int(3)] = _S1011;
        float3  _S1012 = sheenVelvetBSDF(out_dir_1, _S968, ggx_n_1, _S971, material_15, _S996);
        (*throughputs_0)[int(3)] = _S1012;
    }
    if(_S985)
    {
        _S985 = (_S996.p_toon) > 0.0f;
    }
    else
    {
        _S985 = false;
    }
    if(_S985)
    {
        ToonProfile _S1013 = toonProfile(_S968, _S971, material_15);
        float _S1014 = toonPDF(out_dir_1, _S971, _S1013, _S996);
        (*pdfs_0)[int(4)] = _S1014;
        float3  _S1015 = toonBSDF(out_dir_1, _S971, _S1013, _S996);
        (*throughputs_0)[int(4)] = _S1015;
    }
    if(_S988)
    {
        _S985 = (_S996.p_coat) > 0.0f;
    }
    else
    {
        _S985 = false;
    }
    if(_S985)
    {
        float _S1016 = coatPDF(_S968, _S995, _S977, _S996);
        (*pdfs_0)[int(5)] = _S1016;
        float3  _S1017 = coatBSDF(_S996);
        (*throughputs_0)[int(5)] = _S1017;
    }
    return;
}

__device__ uint droppedLobes(uint mask_0, BSDFMaterial material_16)
{
    uint _S1018 = mask_0 & 4294967293U;
    bool _S1019 = (material_16.ior) == 1.0f;
    uint _S1020 = _slang_select(_S1019, _S1018,mask_0);
    return _S1020;
}

static __device__ __noinline__ float3  skyColor_0(float3  dir_7, FixedArray<float3 , 6>  * terms_0, FixedArray<float, 6>  * pdfs_1, uint depth_1)
{
    float3  _S1021 = make_float3 (0.0f);
    bool shaded_0 = false;
    float3  world_1 = _S1021;
    uint i_13 = 0U;
    float3  color_1 = _S1021;
    for(;;)
    {
        if(i_13 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1022 = ((*pdfs_1)[i_13]) > 0.0f;
        if(_S1022)
        {
            bool _S1023 = (fcptWorldReadsPath());
            bool _S1024;
            if(_S1023)
            {
                _S1024 = true;
            }
            else
            {
                _S1024 = !shaded_0;
            }
            bool shaded_1;
            float3  world_2;
            if(_S1024)
            {
                bool _S1025 = i_13 == 5U;
                uint _S1026 = _slang_select(_S1025, 5U,i_13);
                bool _S1027 = i_13 == 4U;
                uint _S1028 = _slang_select(_S1027, 6U,_S1026);
                bool _S1029 = i_13 == 3U;
                uint _S1030 = _slang_select(_S1029, 4U,_S1028);
                float3  _S1031 = (fcptEnvMapSample((dir_7), (depth_1), (_S1030)));
                world_2 = _S1031;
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

static __device__ __noinline__ float3  closuresSky_0(float3  in_dir_5, float3  dir_8, float3  smooth_n_2, float3  geometry_n_1, uint offset_0, uint count_1, float wavelength_3, float blur_1, uint mask_1, float eta_i_5, float eta_o_4, bool is_inside_2, uint random_state_6, float pdf_1, uint depth_2)
{
    float3  _S1032;
    uint i_15;
    float density_0;
    FixedArray<float3 , 6>  terms_1;
    FixedArray<float, 6>  pdfs_2;
    bool _S1033 = wrongSide_0(is_inside_2, false, dir_8, geometry_n_1);
    for(;;)
    {
        float3  _S1034 = make_float3 (0.0f);
        _S1032 = _S1034;
        FixedArray<float3 , 6>  _S1035 = { { _S1034, _S1034, _S1034, _S1034, _S1034, _S1034 } };
        terms_1[int(0)] = _S1034;
        terms_1[int(1)] = _S1034;
        terms_1[int(2)] = _S1034;
        terms_1[int(3)] = _S1034;
        terms_1[int(4)] = _S1034;
        terms_1[int(5)] = _S1034;
        FixedArray<float, 6>  _S1036 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S1037 = (fkClosureWeight((offset_0), (k_1)));
            float total_1 = total_0 + _S1037;
            uint k_2 = k_1 + 1U;
            k_1 = k_2;
            total_0 = total_1;
        }
        bool _S1038 = !(total_0 > 0.0f);
        if(_S1038)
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
            BSDFMaterial _S1039 = (fkClosureMaterial((offset_0), (k_1)));
            BSDFMaterial _S1040 = pathMaterial(_S1039, wavelength_3);
            BSDFMaterial _S1041 = blurred(_S1040, blur_1);
            Facets _S1042 = drawFacets(in_dir_5, smooth_n_2, _S1041, random_state_6);
            FixedArray<float3 , 6>  throughputs_1;
            FixedArray<float, 6>  lp_0;
            BSDF(in_dir_5, dir_8, smooth_n_2, _S1041, eta_i_5, eta_o_4, _S1033, _S1042, &throughputs_1, &lp_0);
            float _S1043 = (fkClosureWeight((offset_0), (k_1)));
            uint _S1044 = droppedLobes(mask_1, _S1041);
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
                bool _S1045 = (lp_0[i_15]) > 0.0f;
                if(_S1045)
                {
                    float3  _S1046 = make_float3 (_S1043) * throughputs_1[i_15] * make_float3 (lp_0[i_15]);
                    bool _S1047 = ((_S1044 >> i_15) & 1U) == 1U;
                    float3  _S1048 = _slang_select(_S1047, _S1034,_S1046);
                    float3  _S1049 = terms_1[i_15] + _S1048;
                    terms_1[i_15] = _S1049;
                    float _S1050 = _S1043 / total_0 * lp_0[i_15];
                    float _S1051 = pdfs_2[i_15] + _S1050;
                    pdfs_2[i_15] = _S1051;
                    float density_2 = density_0 + _S1050;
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
    float3  f_2 = _S1032;
    for(;;)
    {
        if(i_15 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1052 = (pdfs_2[i_15]) > 0.0f;
        if(_S1052)
        {
            float3  _S1053 = terms_1[i_15] / make_float3 (density_0 + pdf_1);
            terms_1[i_15] = _S1053;
            float3  f_3 = f_2 + terms_1[i_15];
            f_2 = f_3;
        }
        uint i_17 = i_15 + 1U;
        i_15 = i_17;
    }
    bool _S1054 = (fcptWorldReadsPath());
    bool _S1055;
    if(_S1054)
    {
        _S1055 = !all_1(f_2 == _S1032);
    }
    else
    {
        _S1055 = false;
    }
    if(_S1055)
    {
        FixedArray<float3 , 6>  _S1056 = terms_1;
        FixedArray<float, 6>  _S1057 = pdfs_2;
        float3  _S1058 = skyColor_0(dir_8, &_S1056, &_S1057, depth_2);
        return _S1058;
    }
    return f_2;
}

static __device__ __forceinline__ float3  skyLobes_0(float3  in_dir_6, float3  dir_9, FKSurface * surface_1, BSDFMaterial * material_17, float2  eta_1, bool is_inside_3, Facets * facets_1, float pdf_2, uint mask_2, FixedArray<float3 , 6>  * terms_2, FixedArray<float, 6>  * pdfs_3)
{
    bool _S1059 = wrongSide_0(is_inside_3, false, dir_9, surface_1->geometry_n);
    BSDF(in_dir_6, dir_9, surface_1->smooth_n, *material_17, eta_1.x, eta_1.y, _S1059, *facets_1, terms_2, pdfs_3);
    float3  _S1060 = make_float3 (0.0f);
    uint _S1061 = droppedLobes(mask_2, *material_17);
    uint i_18 = 0U;
    float3  f_4 = _S1060;
    for(;;)
    {
        if(i_18 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1062 = ((*pdfs_3)[i_18]) > 0.0f;
        if(_S1062)
        {
            float3  _S1063 = (*terms_2)[i_18] * make_float3 ((*pdfs_3)[i_18]) / make_float3 ((*pdfs_3)[i_18] + pdf_2);
            bool _S1064 = ((_S1061 >> i_18) & 1U) == 1U;
            float3  _S1065 = _slang_select(_S1064, _S1060,_S1063);
            (*terms_2)[i_18] = _S1065;
            float3  f_5 = f_4 + (*terms_2)[i_18];
            f_4 = f_5;
        }
        uint i_19 = i_18 + 1U;
        i_18 = i_19;
    }
    return f_4;
}

static __device__ __forceinline__ SkySample sampleSky_0(FKRay * ray_0, FKSurface * surface_2, float wavelength_4, float blur_2, uint mask_3, float2  eta_2, bool is_inside_4, uint init_random_state_0, Facets * facets_2, ShadowContext * context_2)
{
    uint2  _S1066 = (fcptEnvironmentCdfSize());
    uint2  _S1067 = make_uint2 (1U, 0U);
    uint2  _S1068 = _S1066 - _S1067;
    float2  _S1069 = drawPair(init_random_state_0, 6U);
    float2  _S1070 = drawPair(init_random_state_0, 7U);
    uint _S1071 = _S1068.x;
    uint _S1072 = searchCDF_0(make_uint2 (_S1071, 0U), make_uint2 (0U, 1U), _S1068.y, _S1069.x);
    uint _S1073 = searchCDF_0(make_uint2 (0U, _S1072), _S1067, _S1071, _S1069.y);
    float2  _S1074 = make_float2 ((float)_S1068.x, (float)_S1068.y);
    float2  _S1075 = (make_float2 (float(_S1073), float(_S1072)) + _S1070) / _S1074 * make_float2 (6.28318548202514648f, 3.14159274101257324f);
    float _S1076 = _S1075.y;
    float _S1077 = (F32_sin((_S1076)));
    float _S1078 = _S1075.x;
    float3  _S1079 = skyFrame_0(make_float3 (_S1077 * (F32_cos((_S1078))), (F32_cos((_S1076))), _S1077 * (F32_sin((_S1078)))));
    float _S1080 = environmentPdf_0(_S1079);
    bool _S1081 = !(_S1080 > 0.0f);
    if(_S1081)
    {
        float3  _S1082 = make_float3 (0.0f);
        return SkySample_x24init_0(_S1079, _S1082, _S1082, init_random_state_0);
    }
    uint _S1083 = surface_2->closure_count;
    bool _S1084 = (surface_2->closure_count) >= 2U;
    float3  seen_0;
    if(_S1084)
    {
        float3  _S1085 = closuresSky_0(ray_0->unit_direction, _S1079, surface_2->smooth_n, surface_2->geometry_n, surface_2->closure_offset, _S1083, wavelength_4, blur_2, mask_3, eta_2.x, eta_2.y, is_inside_4, surface_2->random_state, _S1080, context_2->depth + 1U);
        seen_0 = _S1085;
    }
    else
    {
        BSDFMaterial _S1086 = pathMaterial(surface_2->material, wavelength_4);
        BSDFMaterial _S1087 = _S1086;
        FixedArray<float3 , 6>  terms_3;
        FixedArray<float, 6>  pdfs_4;
        float3  _S1088 = skyLobes_0(ray_0->unit_direction, _S1079, surface_2, &_S1087, eta_2, is_inside_4, facets_2, _S1080, mask_3, &terms_3, &pdfs_4);
        bool _S1089 = (fcptWorldReadsPath());
        bool _S1090;
        if(_S1089)
        {
            _S1090 = !all_1(_S1088 == make_float3 (0.0f));
        }
        else
        {
            _S1090 = false;
        }
        if(_S1090)
        {
            uint _S1091 = context_2->depth + 1U;
            FixedArray<float3 , 6>  _S1092 = terms_3;
            FixedArray<float, 6>  _S1093 = pdfs_4;
            float3  _S1094 = skyColor_0(_S1079, &_S1092, &_S1093, _S1091);
            seen_0 = _S1094;
        }
        else
        {
            seen_0 = _S1088;
        }
    }
    float3  _S1095 = make_float3 (0.0f);
    bool _S1096 = all_1(seen_0 == _S1095);
    if(_S1096)
    {
        return SkySample_x24init_0(_S1079, _S1095, _S1095, init_random_state_0);
    }
    float3  _S1097 = skyRadiance_0(ray_0->origin, surface_2, is_inside_4, _S1079, context_2, init_random_state_0);
    return SkySample_x24init_0(_S1079, _S1097, seen_0 * _S1097, init_random_state_0);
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
    SampleBSDF _S1098 = (fcptConnectHair((surface_3->hair), ((&surface_3->material)->albedo), ((&surface_3->material)->specular_tint), (in_dir_7), (light_1->dir)));
    float3  _S1099 = _S1098.throughput * make_float3 (_S1098.pdf);
    float _S1100 = light_1->density;
    float _S1101 = 1.0f + _S1098.pdf * _S1098.pdf / (light_1->density * light_1->density);
    bool _S1102;
    if(competing_0)
    {
        _S1102 = _S1100 > 0.0f;
    }
    else
    {
        _S1102 = false;
    }
    float _S1103 = _slang_select(_S1102, _S1101,1.0f);
    return _S1099 / make_float3 (_S1103) * light_1->radiance;
}

__device__ __noinline__ Random draw(uint address_2, uint variable_2)
{
    uint _S1104 = noiseTexel_0(address_2, variable_2);
    bool _S1105 = (variable_2 & 2147483648U) != 0U;
    bool _S1106 = _S1104 == 4294967295U;
    if(_S1106)
    {
        uint _S1107 = stream(address_2, variable_2 & 2147483647U);
        Random _S1108 = pcg(_S1107);
        if(_S1105)
        {
            Random _S1109 = pcg(_S1108.state);
            return Random_x24init_0(address_2, _S1109.value);
        }
        return Random_x24init_0(address_2, _S1108.value);
    }
    uint _S1110 = _slang_select(_S1105, 16U,0U);
    float _S1111 = noiseValue_0(_S1104 >> _S1110);
    return Random_x24init_0(address_2, _S1111);
}

static __device__ TreeSample TreeSample_x24init_0(float3  dir_10, float3  radiance_1, float density_3, uint random_state_7)
{
    TreeSample _S1112;
    (&_S1112)->dir = dir_10;
    (&_S1112)->radiance = radiance_1;
    (&_S1112)->density = density_3;
    (&_S1112)->random_state = random_state_7;
    return _S1112;
}

__device__ uint pickChild(LightNode first_2, LightNode second_1, float3  p_17, float3  normal_4, float * pick_0, float * probability_3)
{
    float _S1113 = importance(first_2, p_17, normal_4);
    float _S1114 = importance(second_1, p_17, normal_4);
    float2  _S1115 = make_float2 (_S1113, _S1114);
    bool _S1116 = _S1113 == 0.0f;
    bool _S1117;
    if(_S1116)
    {
        _S1117 = _S1114 == 0.0f;
    }
    else
    {
        _S1117 = false;
    }
    if(_S1117)
    {
        return 2U;
    }
    float _S1118 = _S1113 + _S1114;
    bool _S1119 = _S1114 > 0.0f;
    if(_S1119)
    {
        _S1117 = (*pick_0 * _S1118) >= _S1113;
    }
    else
    {
        _S1117 = false;
    }
    uint _S1120 = uint(_S1117);
    float _S1121 = (F32_min(((*pick_0 * _S1118 - float(_S1120) * _S1113) / _slang_vector_get_element(_S1115, _S1120)), (0.99999994039535522f)));
    *pick_0 = _S1121;
    float _S1122 = *probability_3 * (_slang_vector_get_element(_S1115, _S1120) / _S1118);
    *probability_3 = _S1122;
    return _S1120;
}

__device__ float3  sampleSphere(float3  center_1, float radius_1, float3  p_18, float u1_0, float u2_0)
{
    float3  _S1123 = center_1 - p_18;
    float _S1124 = radius_1 * radius_1 / dot_0(_S1123, _S1123);
    float _S1125 = u1_0 * _S1124 / (1.0f + (F32_sqrt(((F32_max((1.0f - _S1124), (0.0f)))))));
    float _S1126 = 2.0f * u1_0;
    bool _S1127 = _S1124 >= 1.0f;
    float _S1128 = _slang_select(_S1127, _S1126,_S1125);
    float _S1129 = (F32_sqrt(((F32_max((_S1128 * (2.0f - _S1128)), (0.0f))))));
    float _S1130 = 6.28318548202514648f * u2_0;
    float3  _S1131 = make_float3 (_S1129 * (F32_cos((_S1130))), 1.0f - _S1128, _S1129 * (F32_sin((_S1130))));
    float3  _S1132 = ((((_S1123)) * make_float3(rnorm3df(((_S1123)).x, ((_S1123)).y, ((_S1123)).z))));
    float3  _S1133 = tangentToWorld(_S1131, _S1132);
    return _S1133;
}

__device__ float3  pointLightRadiance(float3  color_3, float intensity_0, float radius_2)
{
    return color_3 * make_float3 (intensity_0) / make_float3 (3.14159274101257324f * radius_2 * radius_2);
}

static __device__ float raySphere_0(float3  center_2, float radius_3, FKRay * ray_1, float max_len_0)
{
    float3  _S1134 = center_2 - ray_1->origin;
    float3  _S1135 = ray_1->unit_direction;
    float _S1136 = dot_0(_S1134, ray_1->unit_direction);
    float3  _S1137 = _S1134 - make_float3 (_S1136) * _S1135;
    float _S1138 = dot_0(_S1137, _S1137);
    float _S1139 = radius_3 * radius_3;
    bool _S1140 = _S1138 > _S1139;
    if(_S1140)
    {
        return 4.294967296e+09f;
    }
    float _S1141 = (F32_sqrt((_S1139 - _S1138)));
    float _S1142 = _S1136 - _S1141;
    float _S1143 = _S1136 + _S1141;
    bool _S1144 = _S1142 > 0.0000152587890625f;
    bool _S1145;
    if(_S1144)
    {
        _S1145 = _S1142 < max_len_0;
    }
    else
    {
        _S1145 = false;
    }
    if(_S1145)
    {
        return _S1142;
    }
    bool _S1146 = _S1143 > 0.0000152587890625f;
    if(_S1146)
    {
        _S1145 = _S1143 < max_len_0;
    }
    else
    {
        _S1145 = false;
    }
    if(_S1145)
    {
        return _S1143;
    }
    return 4.294967296e+09f;
}

static __device__ float3  mul_0(float3  left_2, Matrix<float, 3, 3>  right_1)
{
    float3  result_11;
    int j_2 = int(0);
    for(;;)
    {
        if(j_2 < int(3))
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
            float sum_1 = sum_0 + _slang_vector_get_element(left_2, i_20) * _slang_vector_get_element(right_1.rows[i_20], j_2);
            i_20 = i_20 + int(1);
            sum_0 = sum_1;
        }
        *_slang_vector_get_element_ptr(&result_11, j_2) = sum_0;
        j_2 = j_2 + int(1);
    }
    return result_11;
}

static __device__ float3  emitted_0(float3  emissive_0, float3  dir_11, float3  n_10)
{
    float _S1147 = sign_0(dot_0(- dir_11, n_10));
    float3  _S1148 = emissive_0 * make_float3 ((F32_max((_S1147), (0.0f))));
    bool _S1149 = ((true));
    float3  _S1150 = _slang_select(_S1149, emissive_0,_S1148);
    return _S1150;
}

static __device__ __forceinline__ TreeSample sampleLightTree_0(float3  origin_4, float3  smooth_n_3, float3  geometry_n_2, float geometry_offset_1, bool sided_0, uint init_random_state_1, ShadowContext * context_3)
{
    Random _S1151 = draw(init_random_state_1, 4U);
    float3  _S1152 = make_float3 (0.0f);
    TreeSample _S1153 = TreeSample_x24init_0(_S1152, _S1152, 0.0f, init_random_state_1);
    TreeSample sample_0 = _S1153;
    float3  _S1154 = _slang_select(sided_0, _S1152,smooth_n_3);
    float3  _S1155 = origin_4 + make_float3 (geometry_offset_1) * smooth_n_3;
    float pick_1 = _S1151.value;
    float probability_4 = 1.0f;
    bool _S1156 = distributed_0();
    uint n_11;
    bool _S1157;
    if(_S1156)
    {
        uint _S1158 = distributionSearch_0(pick_1);
        uint _S1159 = (fcptDistributionSlot((_S1158)));
        uint _S1160 = trailLeaf_0(_S1159);
        float _S1161 = (fcptDistributionShare((_S1159)));
        probability_4 = _S1161;
        n_11 = _S1160;
    }
    else
    {
        n_11 = 0U;
        for(;;)
        {
            uint4  _S1162 = (fcptLightNode((n_11)));
            if((_S1162.x) == 0U)
            {
            }
            else
            {
                break;
            }
            uint _S1163 = (fcptLightSecond((n_11)));
            uint _S1164 = n_11 + 1U;
            LightNode _S1165 = (fcptLightBounds((_S1164)));
            LightNode _S1166 = (fcptLightBounds((_S1163)));
            uint _S1167 = pickChild(_S1165, _S1166, origin_4, _S1154, &pick_1, &probability_4);
            bool _S1168 = _S1167 > 1U;
            if(_S1168)
            {
                return sample_0;
            }
            bool _S1169 = _S1167 == 1U;
            uint _S1170 = _slang_select(_S1169, _S1163,_S1164);
            n_11 = _S1170;
        }
        bool _S1171 = n_11 == 0U;
        if(_S1171)
        {
            LightNode _S1172 = (fcptLightBounds((0U)));
            float _S1173 = importance(_S1172, origin_4, _S1154);
            _S1157 = !(_S1173 > 0.0f);
        }
        else
        {
            _S1157 = false;
        }
        if(_S1157)
        {
            return sample_0;
        }
    }
    uint4  _S1174 = (fcptLightNode((n_11)));
    bool _S1175 = (fcptLampsUsed());
    if(_S1175)
    {
        _S1157 = (_S1174.x) == 2U;
    }
    else
    {
        _S1157 = false;
    }
    uint _S1176 = _S1174.w;
    bool _S1177 = (fcptLampsUsed());
    uint _S1178 = _slang_select(_S1177, _S1176,0U);
    float2  _S1179 = make_float2 (0.0f);
    FKHit _S1180 = Hit_x24init_0(_S1179, 4294967295U, 0U, 0U, 0.0f);
    bool _S1181;
    if(_S1157)
    {
        _S1181 = _S1178 == 0U;
    }
    else
    {
        _S1181 = false;
    }
    float3  start_4;
    float3  lift_n_0;
    float3  shadow_1;
    float3  emitter_point_0;
    FKHit emitter_0;
    if(_S1181)
    {
        uint _S1182 = _S1174.y;
        FKLight _S1183 = (fcptLight((_S1182)));
        if(sided_0)
        {
            float _S1184 = sign_0(dot_0(geometry_n_2, _S1183.position - origin_4));
            float3  lift_n_1 = smooth_n_3 * make_float3 (_S1184);
            float3  _S1185 = origin_4 + make_float3 (geometry_offset_1) * lift_n_1;
            start_4 = _S1185;
            lift_n_0 = lift_n_1;
        }
        else
        {
            start_4 = _S1155;
            lift_n_0 = smooth_n_3;
        }
        bool _S1186 = (_S1183.variance) == 0.0f;
        if(_S1186)
        {
            float3  _S1187 = _S1183.position - start_4;
            float3  _S1188 = ((((_S1187)) * make_float3(rnorm3df(((_S1187)).x, ((_S1187)).y, ((_S1187)).z))));
            (&sample_0)->dir = _S1188;
            float3  _S1189 = _S1183.color * make_float3 (_S1183.intensity) / make_float3 (dot_0(_S1187, _S1187) * probability_4);
            (&sample_0)->radiance = _S1189;
            shadow_1 = _S1187;
            emitter_0 = _S1180;
            emitter_point_0 = _S1152;
        }
        else
        {
            float2  _S1190 = drawPair(init_random_state_1, 5U);
            float3  _S1191 = sampleSphere(_S1183.position, _S1183.variance, start_4, _S1190.x, _S1190.y);
            (&sample_0)->dir = _S1191;
            float _S1192 = sphereDensity(_S1183.position, _S1183.variance, start_4);
            float _S1193 = probability_4 * _S1192;
            (&sample_0)->density = _S1193;
            float3  _S1194 = pointLightRadiance(_S1183.color, _S1183.intensity, _S1183.variance);
            float3  _S1195 = _S1194 / make_float3 ((&sample_0)->density);
            (&sample_0)->radiance = _S1195;
            FKRay _S1196 = Ray_x24init_0(start_4, (&sample_0)->dir);
            float _S1197 = raySphere_0(_S1183.position, _S1183.variance, &_S1196, 4.294967296e+09f);
            float3  shadow_2 = (&sample_0)->dir * make_float3 (_S1197);
            FKHit _S1198 = Hit_x24init_0(_S1179, _S1182, 0U, 1U, 0.0f);
            float3  _S1199 = start_4 + shadow_2;
            shadow_1 = shadow_2;
            emitter_0 = _S1198;
            emitter_point_0 = _S1199;
        }
    }
    else
    {
        bool _S1200 = !_S1157;
        uint triangle_index_3;
        if(_S1200)
        {
            uint _S1201 = (fcptTriangleOffset((_S1174.y)));
            uint _S1202 = _S1201 + _S1174.z;
            triangle_index_3 = _S1202;
        }
        else
        {
            triangle_index_3 = 4294967295U;
        }
        bool _S1203 = _S1178 == 3U;
        if(_S1203)
        {
            _S1181 = sided_0;
        }
        else
        {
            _S1181 = false;
        }
        if(_S1181)
        {
            FKLight _S1204 = (fcptLight((_S1174.y)));
            float _S1205 = sign_0(dot_0(geometry_n_2, _S1204.position - origin_4));
            float3  lift_n_2 = smooth_n_3 * make_float3 (_S1205);
            float3  _S1206 = origin_4 + make_float3 (geometry_offset_1) * lift_n_2;
            start_4 = _S1206;
            lift_n_0 = lift_n_2;
        }
        else
        {
            start_4 = _S1155;
            lift_n_0 = smooth_n_3;
        }
        Matrix<float, 3, 3>  _S1207 = lightShape_0(_S1174, triangle_index_3, _S1178, start_4);
        float2  _S1208 = drawPair(init_random_state_1, 5U);
        float _S1209 = (F32_sqrt((_S1208.x)));
        float _S1210 = _S1208.y;
        float2  _S1211 = make_float2 (_S1209 * (1.0f - _S1210), _S1209 * _S1210);
        bool _S1212 = _S1178 == 1U;
        float2  uv_1;
        if(_S1212)
        {
            float2  _S1213 = make_float2 (2.0f) * _S1208 - make_float2 (1.0f);
            uv_1 = _S1213;
        }
        else
        {
            bool _S1214 = _S1178 >= 2U;
            if(_S1214)
            {
                float _S1215 = 6.28318548202514648f * _S1210;
                float2  _S1216 = make_float2 (_S1209) * make_float2 ((F32_cos((_S1215))), (F32_sin((_S1215))));
                uv_1 = _S1216;
            }
            else
            {
                uv_1 = _S1211;
            }
        }
        float _S1217 = 1.0f - uv_1.x - uv_1.y;
        float _S1218 = 1.0f - _S1209;
        bool _S1219 = _S1178 == 0U;
        float _S1220 = _slang_select(_S1219, _S1218,_S1217);
        float3  _S1221 = mul_0(make_float3 (_S1220, uv_1.x, uv_1.y), _S1207);
        bool _S1222 = !sided_0;
        if(_S1222)
        {
            _S1181 = true;
        }
        else
        {
            _S1181 = geometry_offset_1 == 0.0f;
        }
        if(_S1181)
        {
            _S1181 = true;
        }
        else
        {
            bool _S1223 = oneSide_0(origin_4, smooth_n_3, _S1207, _S1157);
            _S1181 = _S1223;
        }
        bool _S1224;
        if(_S1157)
        {
            _S1224 = _S1212;
        }
        else
        {
            _S1224 = false;
        }
        if(_S1224)
        {
            _S1224 = _S1181;
        }
        else
        {
            _S1224 = false;
        }
        bool _S1225;
        if(sided_0)
        {
            _S1225 = _S1181;
        }
        else
        {
            _S1225 = false;
        }
        if(_S1225)
        {
            if(_S1224)
            {
                _S1225 = true;
            }
            else
            {
                if(_S1200)
                {
                    _S1225 = _S1219;
                }
                else
                {
                    _S1225 = false;
                }
            }
        }
        else
        {
            _S1225 = false;
        }
        if(_S1225)
        {
            float3  _S1226 = (_S1207.rows[int(0)] + _S1207.rows[int(1)] + _S1207.rows[int(2)]) / make_float3 (3.0f);
            float3  _S1227 = _slang_select(_S1200, _S1226,_S1207.rows[int(0)]);
            float _S1228 = sign_0(dot_0(geometry_n_2, _S1227 - origin_4));
            float3  lift_n_3 = smooth_n_3 * make_float3 (_S1228);
            float3  _S1229 = origin_4 + make_float3 (geometry_offset_1) * lift_n_3;
            start_4 = _S1229;
            lift_n_0 = lift_n_3;
        }
        if(_S1200)
        {
            _S1225 = _S1219;
        }
        else
        {
            _S1225 = false;
        }
        if(_S1225)
        {
        }
        else
        {
            _S1181 = false;
        }
        if(_S1181)
        {
            bool _S1230 = triangleSpherical_0(start_4, _S1207);
            _S1181 = _S1230;
        }
        else
        {
            _S1181 = false;
        }
        float4  _S1231 = make_float4 (0.0f);
        float4  angle_0 = _S1231;
        if(_S1224)
        {
            float3  _S1232 = _S1207.rows[int(1)] - _S1207.rows[int(0)];
            float3  _S1233 = _S1207.rows[int(2)] - _S1207.rows[int(0)];
            float4  _S1234 = rectSolidAngle_0(start_4, _S1207.rows[int(0)], _S1232, _S1233, _S1208, true);
            angle_0 = _S1234;
            float4  _S1235 = angle_0;
            float3  point_1 = float3 {_S1235.x, _S1235.y, _S1235.z};
            float3  _S1236 = point_1 - _S1207.rows[int(0)];
            float2  _S1237 = make_float2 (dot_0(_S1236, _S1232) / dot_0(_S1232, _S1232), dot_0(_S1236, _S1233) / dot_0(_S1233, _S1233));
            shadow_1 = point_1;
            uv_1 = _S1237;
        }
        else
        {
            if(_S1181)
            {
                float4  _S1238 = sphericalTriangle_0(start_4, _S1207, _S1208);
                float3  _S1239 = _S1207.rows[int(1)] - _S1207.rows[int(0)];
                float3  _S1240 = _S1207.rows[int(2)] - _S1207.rows[int(0)];
                float3  _S1241 = cross_0(_S1239, _S1240);
                float3  _S1242 = float3 {_S1238.x, _S1238.y, _S1238.z};
                float _S1243 = dot_0(_S1241, _S1207.rows[int(0)] - start_4);
                float _S1244 = dot_0(_S1241, _S1242);
                float3  point_2 = start_4 + _S1242 * make_float3 (_S1243 / _S1244);
                float _S1245 = _S1238.w;
                float _S1246 = 1.0f / _S1245;
                *&((&angle_0)->w) = _S1246;
                float3  _S1247 = point_2 - _S1207.rows[int(0)];
                float _S1248 = dot_0(_S1239, _S1239);
                float _S1249 = dot_0(_S1240, _S1240);
                float _S1250 = dot_0(_S1239, _S1240);
                float _S1251 = _S1248 * _S1249 - _S1250 * _S1250;
                float _S1252 = dot_0(_S1247, _S1239);
                float _S1253 = dot_0(_S1247, _S1240);
                float2  _S1254 = make_float2 (_S1249 * _S1252 - _S1250 * _S1253, _S1248 * _S1253 - _S1250 * _S1252) / make_float2 (_S1251);
                bool _S1255 = !(_S1245 > 0.0f);
                if(_S1255)
                {
                    _S1225 = true;
                }
                else
                {
                    _S1225 = !((_S1243 / _S1244) > 0.0f);
                }
                if(_S1225)
                {
                    return sample_0;
                }
                shadow_1 = point_2;
                uv_1 = _S1254;
            }
            else
            {
                shadow_1 = _S1221;
            }
        }
        float3  _S1256 = cross_0(_S1207.rows[int(1)] - _S1207.rows[int(0)], _S1207.rows[int(2)] - _S1207.rows[int(0)]);
        if(_S1157)
        {
            _S1225 = !((dot_0(_S1256, shadow_1 - origin_4)) > 0.0f);
        }
        else
        {
            _S1225 = false;
        }
        if(_S1225)
        {
            return sample_0;
        }
        if(sided_0)
        {
            float _S1257 = sign_0(dot_0(geometry_n_2, shadow_1 - origin_4));
            float3  _S1258 = smooth_n_3 * make_float3 (_S1257);
            if(_S1203)
            {
                _S1225 = true;
            }
            else
            {
                if(_S1224)
                {
                    _S1225 = true;
                }
                else
                {
                    _S1225 = _S1181;
                }
                if(_S1225)
                {
                    _S1225 = geometry_offset_1 > 0.0f;
                }
                else
                {
                    _S1225 = false;
                }
            }
            float3  _S1259 = _slang_select(_S1225, lift_n_0,_S1258);
            float3  _S1260 = origin_4 + make_float3 (geometry_offset_1) * _S1259;
            start_4 = _S1260;
            lift_n_0 = _S1259;
        }
        else
        {
            bool _S1261 = !((dot_0(smooth_n_3, shadow_1 - origin_4)) > 0.0f);
            if(_S1261)
            {
                return sample_0;
            }
        }
        FKHit _S1262 = Hit_x24init_0(uv_1, _S1174.y, triangle_index_3, uint(_S1157), 0.0f);
        float3  _S1263 = shadow_1 - start_4;
        float3  _S1264 = ((((_S1263)) * make_float3(rnorm3df(((_S1263)).x, ((_S1263)).y, ((_S1263)).z))));
        (&sample_0)->dir = _S1264;
        float _S1265 = probability_4;
        float _S1266 = _slang_select(_S1212, 8.0f,1.0f);
        bool _S1267 = _S1178 >= 2U;
        float _S1268 = _slang_select(_S1267, 6.28318548202514648f,_S1266);
        float _S1269 = solidAngle(_S1265, _S1256 * make_float3 (_S1268), _S1263);
        float _S1270 = probability_4 * angle_0.w;
        if(_S1224)
        {
            _S1157 = true;
        }
        else
        {
            _S1157 = _S1181;
        }
        float _S1271 = _slang_select(_S1157, _S1270,_S1269);
        (&sample_0)->density = _S1271;
        float3  _S1272 = shadow_1;
        shadow_1 = _S1263;
        emitter_0 = _S1262;
        emitter_point_0 = _S1272;
    }
    FKHit _S1273 = emitter_0;
    float3  _S1274 = lightTransmittance_0(origin_4, lift_n_0, geometry_offset_1, shadow_1, context_3, init_random_state_1, &_S1273);
    bool _S1275 = (emitter_0.instance_index) != 4294967295U;
    if(_S1275)
    {
        bool _S1276 = (fcptShadowFirst());
        bool _S1277 = !_S1276;
        if(_S1277)
        {
            _S1157 = true;
        }
        else
        {
            _S1157 = !all_1(_S1274 == _S1152);
        }
    }
    else
    {
        _S1157 = false;
    }
    if(_S1157)
    {
        FKSurface _S1278 = (fcptLightSurfaceAt((emitter_0), (emitter_point_0), (init_random_state_1), ((&sample_0)->dir), (context_3->depth), (length_0(emitter_point_0 - origin_4))));
        (&sample_0)->random_state = _S1278.random_state;
        float3  _S1279 = emitted_0(_S1278.material.emissive, (&sample_0)->dir, _S1278.smooth_n);
        float3  _S1280 = _slang_select(_S1278.skip, _S1152,_S1279);
        float3  _S1281 = _S1280 / make_float3 ((&sample_0)->density);
        (&sample_0)->radiance = _S1281;
    }
    if(_S1275)
    {
        bool _S1282 = (fcptLightShadowless((emitter_0)));
        _S1157 = _S1282;
    }
    else
    {
        _S1157 = false;
    }
    if(_S1157)
    {
        (&sample_0)->density = 0.0f;
    }
    float3  _S1283 = (&sample_0)->radiance * _S1274;
    bool _S1284 = all_1(_S1274 == _S1152);
    float3  _S1285 = _slang_select(_S1284, _S1152,_S1283);
    (&sample_0)->radiance = _S1285;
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

__device__ float powerHeuristic(float a_8, float b_3)
{
    float _S1286 = 1.0f / (1.0f + b_3 / a_8 * (b_3 / a_8));
    bool _S1287 = b_3 > 0.0f;
    float _S1288 = _slang_select(_S1287, _S1286,1.0f);
    return _S1288;
}

static __device__ float emissionWeight_0(NEEVertex * vertex_0, FKHit * hit_1, float3  light_point_1)
{
    bool _S1289 = vertex_0->none;
    if(_S1289)
    {
        return 1.0f;
    }
    bool _S1290 = (fcptLightShadowless((*hit_1)));
    if(_S1290)
    {
        return 0.0f;
    }
    uint _S1291 = (fcptLightSlot((*hit_1)));
    float _S1292 = lightPdf_0(vertex_0->origin, vertex_0->smooth_n, vertex_0->start, _S1291, light_point_1);
    float _S1293 = powerHeuristic(vertex_0->pdf, _S1292);
    return _S1293;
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
    bool _S1294 = wavelength_5 > 0.0f;
    if(_S1294)
    {
        float _S1295 = upsample(f_6, wavelength_5);
        return weight_0 * make_float3 (_S1295);
    }
    return f_6;
}

static __device__ uint extractBits_0(uint e_1, uint offset_1, uint count_2)
{
    return (e_1 >> offset_1) & ((1U << count_2) - 1U);
}

__device__ float3  safeDivide(float3  a_9, float3  b_4)
{
    float3  _S1296 = a_9 / b_4;
    float3  _S1297 = make_float3 (0.0f);
    bool3  _S1298 = b_4 == _S1297;
    float3  _S1299 = _slang_select(_S1298, _S1297,_S1296);
    return _S1299;
}

static __device__ uint insertBits_0(uint e_2, uint newbits_0, uint offset_2, uint count_3)
{
    uint _S1300 = (1U << count_3) - 1U;
    return (e_2 & (~(_S1300 << offset_2))) | ((newbits_0 & _S1300) << offset_2);
}

__device__ uint suffixBounces(uint counts_0, uint before_0, bool escaped_0, bool blurs_0)
{
    uint _S1301 = (counts_0 & 545392672U) >> 5U;
    uint _S1302 = _slang_select(escaped_0, _S1301,0U);
    uint _S1303 = (counts_0 & 3749574623U) - _S1302 - before_0;
    uint _S1304 = extractBits_0(before_0, 24U, 5U);
    uint _S1305 = insertBits_0(_S1303, _S1304, 24U, 5U);
    uint _S1306 = _slang_select(blurs_0, 1U,0U);
    uint _S1307 = insertBits_0(_S1305, _S1306, 31U, 1U);
    return _S1307;
}

__device__ Reservoir withEnd(Reservoir r_3, uint end_type_0, uint end_0, float3  f_7, uint counts_1)
{
    Reservoir candidate_0 = r_3;
    uint _S1308 = insertBits_0(r_3.path, end_0, 0U, 5U);
    uint _S1309 = insertBits_0(_S1308, end_type_0, 12U, 3U);
    (&candidate_0)->path = _S1309;
    (&candidate_0)->f = f_7;
    uint _S1310 = counts_1 & 8255455U;
    bool _S1311 = end_type_0 == 1U;
    bool _S1312;
    if(_S1311)
    {
        _S1312 = true;
    }
    else
    {
        _S1312 = end_type_0 == 2U;
    }
    if(_S1312)
    {
        _S1312 = true;
    }
    else
    {
        _S1312 = end_type_0 == 3U;
    }
    bool _S1313 = _S1310 == 0U;
    if(_S1313)
    {
        _S1312 = true;
    }
    else
    {
        if(_S1312)
        {
            _S1312 = (_S1310 & 4294700990U) == 0U;
        }
        else
        {
            _S1312 = false;
        }
        if(_S1312)
        {
            _S1312 = (_S1310 & (_S1310 - 1U)) == 0U;
        }
        else
        {
            _S1312 = false;
        }
    }
    uint _S1314 = _slang_select(_S1312, 1U,0U);
    uint _S1315 = insertBits_0(r_3.bounces, _S1314, 30U, 1U);
    (&candidate_0)->bounces = _S1315;
    return candidate_0;
}

static __device__ float3  abs_0(float3  x_21)
{
    float3  result_12;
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
        *_slang_vector_get_element_ptr(&result_12, i_21) = (F32_abs((_slang_vector_get_element(x_21, i_21))));
        i_21 = i_21 + int(1);
    }
    return result_12;
}

__device__ float resamplingTarget(float3  f_8)
{
    float _S1316 = rgb_to_greyscale(abs_0(f_8));
    return _S1316;
}

static __device__ bool3  isfinite_0(float3  x_22)
{
    bool3  result_13;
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
        *_slang_vector_get_element_ptr(&result_13, i_22) = (F32_isfinite((_slang_vector_get_element(x_22, i_22))));
        i_22 = i_22 + int(1);
    }
    return result_13;
}

__device__ float3  clampContribution(float3  color_4, float clamp_2)
{
    float3  _S1317 = make_float3 (0.0f);
    bool3  _S1318 = isfinite_0(color_4);
    float3  _S1319 = _slang_select(_S1318, color_4,_S1317);
    float _S1320 = (F32_abs((_S1319.x))) + (F32_abs((_S1319.y))) + (F32_abs((_S1319.z)));
    float _S1321 = 3.0f * clamp_2;
    float _S1322 = _S1321 / _S1320;
    bool _S1323 = clamp_2 > 0.0f;
    bool _S1324;
    if(_S1323)
    {
        _S1324 = _S1320 > _S1321;
    }
    else
    {
        _S1324 = false;
    }
    float _S1325 = _slang_select(_S1324, _S1322,1.0f);
    return _S1319 * make_float3 (_S1325);
}

__device__ void offer(Selection * sel_2, Reservoir candidate_1, float3  weight_1)
{
    float _S1326 = resamplingTarget(weight_1);
    bool _S1327 = _S1326 > 0.0f;
    bool _S1328;
    if(_S1327)
    {
        _S1328 = _S1326 < 3.00000000549775576e+38f;
    }
    else
    {
        _S1328 = false;
    }
    bool _S1329 = !_S1328;
    if(_S1329)
    {
        return;
    }
    uint _S1330 = extractBits_0(candidate_1.bounces, 30U, 1U);
    bool _S1331 = _S1330 == 1U;
    float _S1332 = sel_2->clamps.y;
    float _S1333 = sel_2->clamps.x;
    float _S1334 = _slang_select(_S1331, _S1333,_S1332);
    float3  clamped_0 = clampContribution(weight_1, _S1334);
    bool _S1335 = sel_2->sums;
    if(_S1335)
    {
        float3  _S1336 = sel_2->color + clamped_0;
        sel_2->color = _S1336;
        return;
    }
    float _S1337 = sel_2->w_sum + _S1326;
    sel_2->w_sum = _S1337;
    float3  _S1338 = sel_2->color + clamped_0;
    sel_2->color = _S1338;
    Random _S1339 = pcg(sel_2->random_state);
    sel_2->random_state = _S1339.state;
    bool _S1340 = (_S1339.value * sel_2->w_sum) <= _S1326;
    if(_S1340)
    {
        sel_2->r = candidate_1;
    }
    return;
}

static __device__ Shift escape_0(Reservoir * r_4, bool replay_1, uint stop_0, uint rc_0, uint end_1, uint end_type_1, float scale_3, uint strata_0, Reservoir * chain_0, float3  chain_throughput_0, uint b_5, FKRay * ray_2, float3  throughput_0, float density_4, Vertex * prev_0, NEEVertex * nee_vertex_0, float sky_pdf_0, float3  spectral_weight_0, float wavelength_6, uint counts_2, bool blurs_1, Selection * sel_3)
{
    Shift _S1341 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
    bool _S1342 = !nee_vertex_0->none;
    float _S1343 = _slang_select(_S1342, sky_pdf_0,0.0f);
    float3  _S1344 = ray_2->unit_direction;
    float _S1345 = escapeWeight_0(_S1343, ray_2->unit_direction);
    uint _S1346 = prev_0->lobe;
    bool _S1347 = (fcptFlagsEscapes());
    float3  _S1348 = environment_0(_S1344, b_5, (prev_0->lobe) | _slang_select(_S1347, 8U,0U));
    float3  _S1349 = pathColor(throughput_0 * _S1348, spectral_weight_0, wavelength_6);
    if(replay_1)
    {
        bool _S1350 = b_5 == stop_0;
        bool _S1351;
        if(_S1350)
        {
            _S1351 = rc_0 == 3U;
        }
        else
        {
            _S1351 = false;
        }
        if(_S1351)
        {
            return Shift_x24init_0(_S1349 * make_float3 (_S1345) / make_float3 (r_4->jac), density_4 / r_4->jac);
        }
        bool _S1352 = rc_0 == 0U;
        if(_S1352)
        {
            _S1351 = end_type_1 == 3U;
        }
        else
        {
            _S1351 = false;
        }
        if(_S1351)
        {
            _S1351 = b_5 == end_1;
        }
        else
        {
            _S1351 = false;
        }
        if(_S1351)
        {
            _S1351 = !prev_0->rough;
        }
        else
        {
            _S1351 = false;
        }
        if(_S1351)
        {
            return Shift_x24init_0(_S1349 * make_float3 (_S1345), 1.0f);
        }
        return _S1341;
    }
    Reservoir candidate_2 = *chain_0;
    uint _S1353 = chain_0->path;
    uint _S1354 = extractBits_0(chain_0->path, 10U, 2U);
    bool _S1355 = _S1354 == 1U;
    if(_S1355)
    {
        uint _S1356 = extractBits_0(_S1353, 5U, 5U);
        bool _S1357 = _S1356 == b_5;
        float _S1358 = _slang_select(_S1357, 1.0f,_S1345);
        float3  _S1359 = safeDivide(_S1349 * make_float3 (_S1358), chain_throughput_0);
        (&candidate_2)->radiance = _S1359;
        uint _S1360 = suffixBounces(counts_2, chain_0->bounces, true, blurs_1);
        (&candidate_2)->bounces = _S1360;
    }
    else
    {
        bool _S1361 = prev_0->rough;
        if(_S1361)
        {
            uint _S1362 = insertBits_0(strata_0, b_5 + 1U, 5U, 5U);
            uint _S1363 = insertBits_0(_S1362, 3U, 10U, 2U);
            uint _S1364 = insertBits_0(_S1363, _S1346, 15U, 3U);
            bool _S1365 = prev_0->inside;
            uint _S1366 = _slang_select(_S1365, 1U,0U);
            uint _S1367 = insertBits_0(_S1364, _S1366, 22U, 1U);
            (&candidate_2)->path = _S1367;
            (&candidate_2)->jac = prev_0->pdf;
            (&candidate_2)->dir = _S1344;
        }
    }
    float3  _S1368 = _S1349 * make_float3 (_S1345);
    Reservoir _S1369 = withEnd(candidate_2, 3U, b_5, _S1368, counts_2);
    offer(sel_3, _S1369, _S1368 * make_float3 (scale_3) / make_float3 (density_4));
    return _S1341;
}

static __device__ float4  asfloat_0(uint4  x_23)
{
    float4  result_14;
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
        *_slang_vector_get_element_ptr(&result_14, i_23) = (U32_asfloat((_slang_vector_get_element(x_23, i_23))));
        i_23 = i_23 + int(1);
    }
    return result_14;
}

__device__ void offerShifted(Selection * sel_4, Reservoir r_5, Shift shifted_0, float mis_0)
{
    Reservoir candidate_3 = r_5;
    float3  _S1370 = shifted_0.f / make_float3 (shifted_0.jac);
    (&candidate_3)->f = _S1370;
    float _S1371 = r_5.jac * shifted_0.jac;
    (&candidate_3)->jac = _S1371;
    float2  _S1372 = sel_4->clamps;
    float2  _S1373 = _S1372 * make_float2 (mis_0);
    sel_4->clamps = _S1373;
    offer(sel_4, candidate_3, make_float3 (mis_0) * shifted_0.f * make_float3 (r_5.w));
    sel_4->clamps = _S1372;
    return;
}

__device__ Reservoir finalize(Selection sel_5, float c_3)
{
    Reservoir r_6 = sel_5.r;
    float _S1374 = resamplingTarget((&r_6)->f);
    float _S1375 = sel_5.w_sum / _S1374;
    bool _S1376 = _S1374 > 0.0f;
    float _S1377 = _slang_select(_S1376, _S1375,0.0f);
    (&r_6)->w = _S1377;
    (&r_6)->c = c_3;
    return r_6;
}

static __device__ uint2  asuint_0(float2  x_24)
{
    uint2  result_15;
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
        *_slang_vector_get_element_ptr(&result_15, i_24) = (F32_asuint((_slang_vector_get_element(x_24, i_24))));
        i_24 = i_24 + int(1);
    }
    return result_15;
}

static __device__ void restir_spatial_0(uint3  global_invocation_id_0)
{
    uint2  _S1378 = uint2 {global_invocation_id_0.x, global_invocation_id_0.y};
    int2  _S1379 = make_int2 ((int)_S1378.x, (int)_S1378.y);
    float3  _S1380 = make_float3 (0.0f);
    float2  _S1381 = make_float2 (0.0f);
    FKHit _S1382 = Hit_x24init_0(_S1381, 0U, 0U, 0U, 0.0f);
    Domain _S1383 = Domain_x24init_0(_S1380, _S1380, &_S1382, 0.0f, 0.0f, _S1381);
    Domain dom_5 = _S1383;
    bool _S1384 = (fcptCurrentDomain((_S1379), (&dom_5)));
    bool _S1385 = !_S1384;
    if(_S1385)
    {
        Reservoir _S1386 = (Reservoir{});
        fcptStoreReservoirPrevious((_S1379), (_S1386), ((&dom_5)->hit));
        return;
    }
    Reservoir _S1387 = (fcptLoadReservoirTemporal((_S1379)));
    FixedArray<int2 , 3>  partners_0;
    FixedArray<float, 3>  c_n_0;
    uint t_10 = 0U;
    uint domains_0 = 0U;
    float count_4 = 0.0f;
    float c_sum_0 = _S1387.c;
    for(;;)
    {
        uint _S1388 = (fcptRestirNeighbours());
        if(t_10 < _S1388)
        {
        }
        else
        {
            break;
        }
        int2  _S1389 = partner_0(_S1379, t_10);
        partners_0[t_10] = _S1389;
        Domain neighbor_0 = _S1383;
        bool _S1390 = (fcptCurrentDomain((_S1389), (&neighbor_0)));
        if(_S1390)
        {
            uint domains_1 = domains_0 | (1U << t_10);
            float count_5 = count_4 + 1.0f;
            uint4  _S1391 = (fcptReservoirTemporal((_S1389), (0U)));
            float _S1392 = (U32_asfloat((_S1391.w)));
            c_n_0[t_10] = _S1392;
            float c_sum_1 = c_sum_0 + c_n_0[t_10];
            domains_0 = domains_1;
            count_4 = count_5;
            c_sum_0 = c_sum_1;
        }
        uint t_11 = t_10 + 1U;
        t_10 = t_11;
    }
    float _S1393 = _S1387.c / (F32_max((count_4), (1.0f)));
    float _S1394 = resamplingTarget(_S1387.f);
    bool _S1395 = count_4 == 0.0f;
    float _S1396 = _slang_select(_S1395, 1.0f,0.0f);
    Selection _S1397 = (Selection{});
    Selection sel_6 = _S1397;
    uint _S1398 = (fcptFrame());
    uint _S1399 = hash(_S1398);
    uint _S1400 = global_invocation_id_0.x;
    uint2  _S1401 = (fcptRenderSize());
    uint _S1402 = stream(_S1399, _S1400 + _S1401.x * global_invocation_id_0.y);
    uint _S1403 = stream(_S1402, 195U);
    (&sel_6)->random_state = _S1403;
    float _S1404 = (fcptClampDirect());
    float _S1405 = (fcptClampIndirect());
    float2  _S1406 = make_float2 (_S1404, _S1405);
    (&sel_6)->clamps = _S1406;
    t_10 = 0U;
    float canonical_mis_0 = _S1396;
    for(;;)
    {
        uint _S1407 = (fcptRestirNeighbours());
        if(t_10 < _S1407)
        {
        }
        else
        {
            break;
        }
        int2  _S1408 = partners_0[t_10];
        bool _S1409 = ((domains_0 >> t_10) & 1U) != 0U;
        if(_S1409)
        {
            float _S1410 = (c_n_0[t_10] + _S1393) / c_sum_0;
            bool _S1411 = _S1394 > 0.0f;
            float canonical_mis_1;
            if(_S1411)
            {
                uint4  _S1412 = (fcptShiftData((_S1379), (t_10)));
                float4  _S1413 = asfloat_0(_S1412);
                float _S1414 = _S1410 * _S1393 * _S1394;
                float _S1415 = _S1393 * _S1394;
                float _S1416 = resamplingTarget(float3 {_S1413.x, _S1413.y, _S1413.z});
                float canonical_mis_2 = canonical_mis_0 + _S1414 / (_S1415 + c_n_0[t_10] * _S1416);
                canonical_mis_1 = canonical_mis_2;
            }
            else
            {
                canonical_mis_1 = canonical_mis_0;
            }
            uint4  _S1417 = (fcptShiftData((_S1408), (t_10)));
            float4  _S1418 = asfloat_0(_S1417);
            float3  _S1419 = float3 {_S1418.x, _S1418.y, _S1418.z};
            bool _S1420 = any_1(_S1419 != _S1380);
            bool _S1421;
            if(_S1420)
            {
                _S1421 = (c_n_0[t_10]) > 0.0f;
            }
            else
            {
                _S1421 = false;
            }
            if(_S1421)
            {
                Reservoir _S1422 = (fcptLoadReservoirTemporal((_S1408)));
                float _S1423 = resamplingTarget(_S1422.f);
                Shift _S1424 = Shift_x24init_0(_S1419, _S1418.w);
                float _S1425 = _S1410 * c_n_0[t_10] * _S1423;
                float _S1426 = c_n_0[t_10] * _S1423;
                float _S1427 = resamplingTarget(_S1419);
                offerShifted(&sel_6, _S1422, _S1424, _S1425 / (_S1426 + _S1393 * _S1427));
            }
            canonical_mis_0 = canonical_mis_1;
        }
        uint t_12 = t_10 + 1U;
        t_10 = t_12;
    }
    offerShifted(&sel_6, _S1387, Shift_x24init_0(_S1387.f, 1.0f), canonical_mis_0);
    Reservoir _S1428 = finalize(sel_6, c_sum_0);
    fcptStoreReservoirPrevious((_S1379), (_S1428), ((&dom_5)->hit));
    fcptStorePreviousLayer((_S1379), (5U), (make_uint4 (asuint_0((&(&dom_5)->hit)->uv).x, asuint_0((&(&dom_5)->hit)->uv).y, 0U, 0U)));
    fcptAddColor((_S1379), (make_float4 ((&sel_6)->color.x, (&sel_6)->color.y, (&sel_6)->color.z, 0.0f)));
    return;
}

static __device__ uint3  asuint_1(float3  x_25)
{
    uint3  result_16;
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
        *_slang_vector_get_element_ptr(&result_16, i_25) = (F32_asuint((_slang_vector_get_element(x_25, i_25))));
        i_25 = i_25 + int(1);
    }
    return result_16;
}

static __device__ void restir_shift_0(uint3  workgroup_id_1, uint local_invocation_index_1)
{
    uint _S1429 = queuedShift_0(workgroup_id_1, local_invocation_index_1);
    bool _S1430 = _S1429 != 4294967295U;
    if(_S1430)
    {
        uint2  _S1431 = make_uint2 (_S1429, _S1429 >> 14U) & make_uint2 (16383U);
        int2  _S1432 = make_int2 ((int)_S1431.x, (int)_S1431.y);
        ShiftJob _S1433 = (ShiftJob{});
        ShiftJob shift_job_0 = _S1433;
        Shift _S1434 = Shift_x24init_0(make_float3 (0.0f), 0.0f);
        uint _S1435 = _S1429 >> 28U;
        bool _S1436 = spatialJob_0(_S1432, _S1435, &shift_job_0, true);
        Shift shifted_1;
        if(_S1436)
        {
            Domain _S1437 = (&shift_job_0)->dom;
            Reservoir _S1438 = (&shift_job_0)->r;
            Shift _S1439 = passShift_0(&_S1437, &_S1438);
            shifted_1 = _S1439;
        }
        else
        {
            shifted_1 = _S1434;
        }
        fcptStoreShiftData((_S1432), (_S1435), (make_uint4 (asuint_1(shifted_1.f).x, asuint_1(shifted_1.f).y, asuint_1(shifted_1.f).z, (F32_asuint((shifted_1.jac))))));
    }
    return;
}

static __device__ void restir_temporal_shift_0(uint3  workgroup_id_2, uint local_invocation_index_2)
{
    uint _S1440 = queuedShift_0(workgroup_id_2, local_invocation_index_2);
    bool _S1441 = _S1440 != 4294967295U;
    if(_S1441)
    {
        uint2  _S1442 = make_uint2 (_S1440, _S1440 >> 14U) & make_uint2 (16383U);
        int2  _S1443 = make_int2 ((int)_S1442.x, (int)_S1442.y);
        int2  _S1444 = storedNeighbor_0(_S1443);
        uint _S1445 = _S1440 >> 28U;
        Shift _S1446 = temporalShiftAt_0(_S1443, _S1444, _S1445);
        fcptStoreTemporalShift((_S1443), (_S1445), (make_uint4 (asuint_1(_S1446.f).x, asuint_1(_S1446.f).y, asuint_1(_S1446.f).z, (F32_asuint((_S1446.jac))))));
    }
    return;
}

static __device__ float interpolate_0(float a_10, float b_6, float t_13)
{
    return a_10 + (b_6 - a_10) * t_13;
}

static __device__ void restir_temporal_0(uint3  global_invocation_id_1)
{
    uint2  _S1447 = uint2 {global_invocation_id_1.x, global_invocation_id_1.y};
    int2  _S1448 = make_int2 ((int)_S1447.x, (int)_S1447.y);
    float3  _S1449 = make_float3 (0.0f);
    float2  _S1450 = make_float2 (0.0f);
    FKHit _S1451 = Hit_x24init_0(_S1450, 0U, 0U, 0U, 0.0f);
    Domain _S1452 = Domain_x24init_0(_S1449, _S1449, &_S1451, 0.0f, 0.0f, _S1450);
    Domain dom_6 = _S1452;
    bool _S1453 = (fcptCurrentDomain((_S1448), (&dom_6)));
    bool _S1454 = !_S1453;
    if(_S1454)
    {
        Reservoir _S1455 = (Reservoir{});
        fcptStoreReservoirTemporal((_S1448), (_S1455), ((&dom_6)->hit));
        return;
    }
    Reservoir _S1456 = (fcptLoadReservoirInitial((_S1448)));
    bool _S1457 = (fcptTemporalQueued());
    bool _S1458 = (fcptSceneUnchanged());
    bool _S1459;
    if(_S1458)
    {
        _S1459 = true;
    }
    else
    {
        _S1459 = !_S1457;
    }
    int2  q_3;
    if(_S1459)
    {
        int2  _S1460 = sampleNeighbor_0(_S1448, _S1456.seed);
        q_3 = _S1460;
    }
    else
    {
        int2  _S1461 = storedNeighbor_0(_S1448);
        q_3 = _S1461;
    }
    bool _S1462 = (q_3.x) >= int(0);
    Reservoir r_7;
    if(_S1462)
    {
        Reservoir _S1463 = (fcptLoadReservoirPrevious((q_3)));
        float _S1464 = (F32_min((_S1463.c), (20.0f)));
        uint _S1465 = (fcptRestirDecorrelation());
        bool _S1466 = _S1465 == 1U;
        float c_t_0;
        if(_S1466)
        {
            uint4  _S1467 = (fcptDuplication((q_3)));
            float _S1468 = (U32_asfloat((_S1467.x)));
            float _S1469 = interpolate_0(20.0f, 1.0f, (F32_pow((_S1468), (0.10000000149011612f))));
            float _S1470 = (F32_min((_S1463.c), (_S1469)));
            c_t_0 = _S1470;
        }
        else
        {
            c_t_0 = _S1464;
        }
        bool _S1471 = (fcptSceneUnchanged());
        float4  _S1472 = make_float4 (_S1463.f.x, _S1463.f.y, _S1463.f.z, 1.0f);
        bool _S1473 = !_S1471;
        if(_S1473)
        {
            _S1459 = _S1457;
        }
        else
        {
            _S1459 = false;
        }
        float4  to_current_0;
        if(_S1459)
        {
            uint4  _S1474 = (fcptTemporalShift((_S1448), (0U)));
            float4  _S1475 = asfloat_0(_S1474);
            to_current_0 = _S1475;
        }
        else
        {
            if(_S1473)
            {
                _S1459 = !_S1457;
            }
            else
            {
                _S1459 = false;
            }
            if(_S1459)
            {
                Shift _S1476 = temporalShiftAt_0(_S1448, q_3, 0U);
                float4  _S1477 = make_float4 (_S1476.f.x, _S1476.f.y, _S1476.f.z, _S1476.jac);
                to_current_0 = _S1477;
            }
            else
            {
                to_current_0 = _S1472;
            }
        }
        Domain own_1 = _S1452;
        if(_S1471)
        {
            _S1459 = true;
        }
        else
        {
            bool _S1478 = (fcptPreviousScenes());
            bool _S1479 = !_S1478;
            if(_S1479)
            {
                _S1459 = (_S1456.w) > 0.0f;
            }
            else
            {
                _S1459 = false;
            }
            if(_S1459)
            {
                bool _S1480 = (fcptStoredDomainInitial((_S1448), (_S1456.seed), (&own_1)));
                _S1459 = _S1480;
            }
            else
            {
                _S1459 = false;
            }
            if(_S1459)
            {
                Domain _S1481 = (fcptPreviousDomain((q_3), (_S1456.seed)));
                Domain _S1482 = _S1481;
                Domain _S1483 = own_1;
                bool _S1484 = sameDomain_0(&_S1482, &_S1483);
                _S1459 = _S1484;
            }
            else
            {
                _S1459 = false;
            }
        }
        float4  _S1485 = make_float4 (_S1456.f.x, _S1456.f.y, _S1456.f.z, 1.0f);
        bool _S1486 = !_S1459;
        if(_S1486)
        {
            _S1459 = _S1457;
        }
        else
        {
            _S1459 = false;
        }
        float4  to_previous_0;
        if(_S1459)
        {
            uint4  _S1487 = (fcptTemporalShift((_S1448), (1U)));
            float4  _S1488 = asfloat_0(_S1487);
            to_previous_0 = _S1488;
        }
        else
        {
            if(_S1486)
            {
                _S1459 = !_S1457;
            }
            else
            {
                _S1459 = false;
            }
            if(_S1459)
            {
                Shift _S1489 = temporalShiftAt_0(_S1448, q_3, 1U);
                float4  _S1490 = make_float4 (_S1489.f.x, _S1489.f.y, _S1489.f.z, _S1489.jac);
                to_previous_0 = _S1490;
            }
            else
            {
                to_previous_0 = _S1485;
            }
        }
        float _S1491 = resamplingTarget(_S1456.f);
        float _S1492 = resamplingTarget(_S1463.f);
        Selection _S1493 = (Selection{});
        Selection sel_7 = _S1493;
        uint _S1494 = (fcptFrame());
        uint _S1495 = hash(_S1494);
        uint _S1496 = global_invocation_id_1.x;
        uint2  _S1497 = (fcptRenderSize());
        uint _S1498 = stream(_S1495, _S1496 + _S1497.x * global_invocation_id_1.y);
        uint _S1499 = stream(_S1498, 194U);
        (&sel_7)->random_state = _S1499;
        float _S1500 = _S1456.c * _S1491;
        float4  _S1501 = to_previous_0;
        float _S1502 = resamplingTarget(float3 {_S1501.x, _S1501.y, _S1501.z});
        float _S1503 = _S1500 / (_S1500 + c_t_0 * _S1502);
        float _S1504 = c_t_0 * _S1492;
        float4  _S1505 = to_current_0;
        float3  _S1506 = float3 {_S1505.x, _S1505.y, _S1505.z};
        float _S1507 = resamplingTarget(_S1506);
        float _S1508 = _S1504 / (_S1504 + _S1456.c * _S1507);
        float2  _S1509 = make_float2 (_S1503, _S1508);
        offerShifted(&sel_7, _S1456, Shift_x24init_0(_S1456.f, 1.0f), _S1503);
        offerShifted(&sel_7, _S1463, Shift_x24init_0(_S1506, to_current_0.w), _S1508);
        Reservoir _S1510 = finalize(sel_7, _S1456.c + c_t_0);
        r_7 = _S1510;
    }
    else
    {
        r_7 = _S1456;
    }
    fcptStoreReservoirTemporal((_S1448), (r_7), ((&dom_6)->hit));
    return;
}

__device__ uint noiseOrigin(uint2  p_19, uint k_4)
{
    uint _S1511 = ((p_19.x) >> 11U) | (((p_19.y) >> 11U) << 4U);
    uint _S1512 = 8192U + (k_4 >> 10U) + (_S1511 << 20U);
    uint _S1513 = (fkBlueNoiseSize());
    uint2  _S1514 = noiseOffset(_S1512, _S1513);
    uint2  _S1515 = (p_19 + _S1514) & make_uint2 (2047U);
    return ((_S1515.x) | ((_S1515.y) << 11U)) | ((k_4 & 1023U) << 22U);
}

__device__ uint wavelengthStratum(uint pixel_0, uint n_12)
{
    uint _S1516 = stream(pixel_0, 512U);
    return (_S1516 + n_12 * 2654435769U) >> 25U;
}

static __device__ void restir_initial_0(uint3  global_invocation_id_2)
{
    uint2  _S1517 = uint2 {global_invocation_id_2.x, global_invocation_id_2.y};
    int2  _S1518 = make_int2 ((int)_S1517.x, (int)_S1517.y);
    float3  _S1519 = make_float3 (0.0f);
    float2  _S1520 = make_float2 (0.0f);
    FKHit _S1521 = Hit_x24init_0(_S1520, 0U, 0U, 0U, 0.0f);
    Domain _S1522 = Domain_x24init_0(_S1519, _S1519, &_S1521, 0.0f, 0.0f, _S1520);
    Domain dom_7 = _S1522;
    bool _S1523 = (fcptCurrentDomain((_S1518), (&dom_7)));
    bool _S1524 = !_S1523;
    if(_S1524)
    {
        Reservoir _S1525 = (Reservoir{});
        fcptStoreReservoirInitial((_S1518), (_S1525), ((&dom_7)->hit));
        return;
    }
    uint _S1526 = global_invocation_id_2.x;
    uint2  _S1527 = (fcptRenderSize());
    uint _S1528 = _S1526 + _S1527.x * global_invocation_id_2.y;
    uint _S1529 = (fcptFrame());
    uint _S1530 = hash(_S1529);
    uint _S1531 = stream(_S1530, _S1528);
    Selection _S1532 = (Selection{});
    Selection initial_0 = _S1532;
    uint _S1533 = stream(_S1531, 193U);
    (&initial_0)->random_state = _S1533;
    bool _S1534 = (fcptRestirUsed());
    bool _S1535 = !_S1534;
    (&initial_0)->sums = _S1535;
    float _S1536 = (fcptClampDirect());
    float _S1537 = (fcptClampIndirect());
    float2  _S1538 = make_float2 (_S1536, _S1537);
    uint _S1539 = (fcptSamples());
    float2  _S1540 = _S1538 / make_float2 (float(_S1539));
    (&initial_0)->clamps = _S1540;
    uint _S1541 = stream(_S1531, 0U);
    (&(&initial_0)->r)->seed = _S1541;
    FKHit _S1542 = (&dom_7)->hit;
    uint _S1543 = (fcptSamples());
    float _S1544 = 1.0f / float(_S1543);
    FKHit hit_2 = _S1542;
    uint i_26 = 0U;
    float3  seen_1 = _S1519;
    for(;;)
    {
        uint _S1545 = (fcptSamples());
        if(i_26 < _S1545)
        {
        }
        else
        {
            break;
        }
        Reservoir _S1546 = (Reservoir{});
        Reservoir r_8 = _S1546;
        uint _S1547 = (fcptFrame());
        uint _S1548 = (fcptSamples());
        uint _S1549 = _S1547 * _S1548 + i_26;
        uint _S1550 = noiseOrigin(_S1517, _S1549);
        (&r_8)->seed = _S1550;
        uint _S1551 = insertBits_0(0U, 1U, 24U, 1U);
        uint _S1552 = wavelengthStratum(_S1528, _S1549);
        uint _S1553 = insertBits_0(_S1551, _S1552, 25U, 7U);
        (&r_8)->path = _S1553;
        Domain path_0 = dom_7;
        bool _S1554 = seedDomain_0(_S1518, (&r_8)->seed, &path_0);
        bool _S1555 = !_S1554;
        if(_S1555)
        {
            float3  _S1556 = (fcptMissed((_S1518), (path_0), (_S1544)));
            float3  seen_2 = seen_1 + _S1556;
            seen_1 = seen_2;
            uint i_27 = i_26 + 1U;
            i_26 = i_27;
            continue;
        }
        Domain _S1557 = path_0;
        Reservoir _S1558 = r_8;
        Shift _S1559 = passWalk_0(&_S1557, &_S1558, false, _S1544, &initial_0);
        bool _S1560 = ((&(&initial_0)->r)->seed) == ((&r_8)->seed);
        FKHit hit_3;
        if(_S1560)
        {
            FKHit _S1561 = (&path_0)->hit;
            hit_3 = _S1561;
        }
        else
        {
            hit_3 = hit_2;
        }
        hit_2 = hit_3;
        uint i_27 = i_26 + 1U;
        i_26 = i_27;
    }
    uint _S1562 = (fcptSamples());
    float3  seen_3 = seen_1 + (&initial_0)->glow / make_float3 (float(_S1562));
    float3  _S1563 = seen_3 + (&initial_0)->color;
    bool _S1564 = (&initial_0)->sums;
    float3  _S1565 = _slang_select(_S1564, _S1563,seen_3);
    fcptAddColor((_S1518), (make_float4 (_S1565.x, _S1565.y, _S1565.z, 1.0f)));
    Reservoir _S1566 = finalize(initial_0, 1.0f);
    fcptStoreReservoirInitial((_S1518), (_S1566), (hit_2));
    return;
}

static __device__ NEEVertex NEEVertex_x24init_0(bool none_0, float pdf_3, float3  origin_5, float3  smooth_n_4, float3  start_5)
{
    NEEVertex _S1567;
    (&_S1567)->none = none_0;
    (&_S1567)->pdf = pdf_3;
    (&_S1567)->origin = origin_5;
    (&_S1567)->smooth_n = smooth_n_4;
    (&_S1567)->start = start_5;
    return _S1567;
}

static __device__ Vertex Vertex_x24init_0(bool rough_1, uint lobe_1, float pdf_4, float cos_0, bool inside_0)
{
    Vertex _S1568;
    (&_S1568)->rough = rough_1;
    (&_S1568)->lobe = lobe_1;
    (&_S1568)->pdf = pdf_4;
    (&_S1568)->cos = cos_0;
    (&_S1568)->inside = inside_0;
    return _S1568;
}

__device__ uint noiseAddress(uint origin_6, uint bounce_0)
{
    uint2  _S1569 = make_uint2 (origin_6 & 2047U, (origin_6 >> 11U) & 2047U);
    uint _S1570 = 64U + bounce_0 * 17U;
    uint _S1571 = (fkBlueNoiseSize());
    uint2  _S1572 = noiseOffset(_S1570, _S1571);
    uint2  _S1573 = (_S1569 + _S1572) & make_uint2 (2047U);
    return ((_S1573.x) | ((_S1573.y) << 11U)) | ((origin_6 >> 22U) << 22U);
}

__device__ bool withinLimits(uint counts_3, uint limits_0)
{
    return (((limits_0 | 545392672U) - (counts_3 & 3749574623U)) & 545392672U) == 545392672U;
}

static __device__ float3  exp_0(float3  x_26)
{
    float3  result_17;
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
        *_slang_vector_get_element_ptr(&result_17, i_28) = (F32_exp((_slang_vector_get_element(x_26, i_28))));
        i_28 = i_28 + int(1);
    }
    return result_17;
}

static __device__ float3  flightWeight_0(float3  scatter_0, float3  extinction_0, float distance_2, bool scatters_0)
{
    float3  _S1574 = exp_0(- scatter_0 * make_float3 (distance_2));
    float3  _S1575 = make_float3 (3.0f) * exp_0(- extinction_0 * make_float3 (distance_2));
    float3  _S1576 = _S1575 / make_float3 (_S1574.x + _S1574.y + _S1574.z);
    float3  _S1577 = scatter_0 * _S1575 / make_float3 (dot_0(scatter_0, _S1574));
    float3  _S1578 = _slang_select(scatters_0, _S1577,_S1576);
    return _S1578;
}

static __device__ uint arrivalLobe_0(uint b_7, uint prev_lobe_0)
{
    bool _S1579 = b_7 > 0U;
    uint _S1580 = _slang_select(_S1579, prev_lobe_0,3U);
    return _S1580;
}

static __device__ ShadowContext ShadowContext_x24init_0(float3  extinction_behind_0, float3  extinction_front_0, uint2  fillings_0, float3  side_1, uint depth_3, uint lobe_2, bool surface_4, float length_2, float width_1, FKHit * own_2, bool fiber_0)
{
    ShadowContext _S1581;
    (&_S1581)->extinction_behind = extinction_behind_0;
    (&_S1581)->extinction_front = extinction_front_0;
    (&_S1581)->fillings = fillings_0;
    (&_S1581)->side = side_1;
    (&_S1581)->depth = depth_3;
    (&_S1581)->lobe = lobe_2;
    (&_S1581)->surface = surface_4;
    (&_S1581)->length = length_2;
    (&_S1581)->width = width_1;
    (&_S1581)->own = *own_2;
    (&_S1581)->fiber = fiber_0;
    return _S1581;
}

static __device__ float phaseHG_0(float g_0, float mu_0)
{
    bool _S1582 = (F32_abs((g_0))) < 0.00100000004749745f;
    if(_S1582)
    {
        return 0.07957746833562851f;
    }
    float _S1583 = g_0 * g_0;
    float _S1584 = 1.0f + _S1583 - 2.0f * g_0 * mu_0;
    return (1.0f - _S1583) * 0.25f * 0.31830987334251404f / (_S1584 * (F32_sqrt((_S1584))));
}

__device__ bool blurs(float filter_0, float min_pdf_0)
{
    bool _S1585 = filter_0 < 4.294967296e+09f;
    bool _S1586;
    if(_S1585)
    {
        _S1586 = (filter_0 * min_pdf_0) < 1.0f;
    }
    else
    {
        _S1586 = false;
    }
    return _S1586;
}

__device__ float survivalProbability(float3  throughput_1, float density_5)
{
    return (F32_min(((F32_max(((F32_max((throughput_1.x), ((F32_max((throughput_1.y), (throughput_1.z)))))) / density_5), (0.0f)))), (1.0f)));
}

static __device__ float3  isotropic_0(uint random_state_8)
{
    float2  _S1587 = drawPair(random_state_8, 11U);
    float _S1588 = 1.0f - 2.0f * _S1587.x;
    float _S1589 = (F32_sqrt(((F32_max((1.0f - _S1588 * _S1588), (0.0f))))));
    float _S1590 = 6.28318548202514648f * _S1587.y;
    return make_float3 (_S1589 * (F32_cos((_S1590))), _S1589 * (F32_sin((_S1590))), _S1588);
}

static __device__ float3  samplePhase_0(float g_1, float3  dir_12, uint random_state_9, float * pdf_5)
{
    bool _S1591 = (F32_abs((g_1))) < 0.00100000004749745f;
    if(_S1591)
    {
        *pdf_5 = 0.07957746833562851f;
        float3  _S1592 = isotropic_0(random_state_9);
        return _S1592;
    }
    float2  _S1593 = drawPair(random_state_9, 11U);
    float _S1594 = g_1 * g_1;
    float _S1595 = 2.0f * g_1;
    float _S1596 = (1.0f - _S1594) / (1.0f - g_1 + _S1595 * _S1593.x);
    float _S1597 = clamp_0((1.0f + _S1594 - _S1596 * _S1596) / _S1595, -1.0f, 1.0f);
    float _S1598 = (F32_sqrt(((F32_max((1.0f - _S1597 * _S1597), (0.0f))))));
    float _S1599 = 6.28318548202514648f * _S1593.y;
    float _S1600 = phaseHG_0(g_1, _S1597);
    *pdf_5 = _S1600;
    float3  _S1601 = tangentToWorld(make_float3 (_S1598 * (F32_cos((_S1599))), _S1597, _S1598 * (F32_sin((_S1599)))), dir_12);
    float3  _S1602 = ((((_S1601)) * make_float3(rnorm3df(((_S1601)).x, ((_S1601)).y, ((_S1601)).z))));
    return _S1602;
}

__device__ uint counted(uint counts_4, uint kind_0)
{
    uint _S1603 = 1U << kind_0;
    uint _S1604 = extractBits_0(counts_4, kind_0, 5U);
    bool _S1605 = _S1604 < 31U;
    uint _S1606 = _slang_select(_S1605, _S1603,0U);
    return counts_4 + _S1606;
}

__device__ uint taken(uint counts_5, uint kind_1)
{
    uint _S1607 = counted(counts_5 & 3749574623U, kind_1);
    return _S1607 | (32U << kind_1);
}

static __device__ BSDFMaterial Material_x24init_0(float3  albedo_1, float3  emissive_1, float roughness_0, float metallic_0, float transmission_0, float ior_1, float3  absorption_0, float3  specular_tint_0, float specular_level_0, float3  translucent_0, float3  sheen_2, float sheen_roughness_0, float anisotropy_0, float anisotropic_rotation_0, float3  tangent_2, float velvet_0, float3  toon_2, float dispersion_0, float coat_3, float coat_roughness_0, float coat_ior_0, float3  coat_tint_0, float3  coat_normal_0)
{
    BSDFMaterial _S1608;
    (&_S1608)->albedo = albedo_1;
    (&_S1608)->emissive = emissive_1;
    (&_S1608)->roughness = roughness_0;
    (&_S1608)->metallic = metallic_0;
    (&_S1608)->transmission = transmission_0;
    (&_S1608)->ior = ior_1;
    (&_S1608)->absorption = absorption_0;
    (&_S1608)->specular_tint = specular_tint_0;
    (&_S1608)->specular_level = specular_level_0;
    (&_S1608)->translucent = translucent_0;
    (&_S1608)->sheen = sheen_2;
    (&_S1608)->sheen_roughness = sheen_roughness_0;
    (&_S1608)->anisotropy = anisotropy_0;
    (&_S1608)->anisotropic_rotation = anisotropic_rotation_0;
    (&_S1608)->tangent = tangent_2;
    (&_S1608)->velvet = velvet_0;
    (&_S1608)->toon = toon_2;
    (&_S1608)->dispersion = dispersion_0;
    (&_S1608)->coat = coat_3;
    (&_S1608)->coat_roughness = coat_roughness_0;
    (&_S1608)->coat_ior = coat_ior_0;
    (&_S1608)->coat_tint = coat_tint_0;
    (&_S1608)->coat_normal = coat_normal_0;
    return _S1608;
}

static __device__ FKMedium Medium_x24init_0(float3  scatter_1, float3  extinction_1, float g_2)
{
    FKMedium _S1609;
    (&_S1609)->scatter = scatter_1;
    (&_S1609)->extinction = extinction_1;
    (&_S1609)->g = g_2;
    return _S1609;
}

static __device__ FKSurface Surface_x24init_0(float3  smooth_n_5, float3  geometry_n_3, float geometry_offset_2, BSDFMaterial * material_18, bool skip_0, uint random_state_10, float coverage_0, bool encloses_0, FKMedium * volume_0, uint fills_0, float3  hair_0, uint closure_offset_0, uint closure_count_0)
{
    FKSurface _S1610;
    (&_S1610)->smooth_n = smooth_n_5;
    (&_S1610)->geometry_n = geometry_n_3;
    (&_S1610)->geometry_offset = geometry_offset_2;
    (&_S1610)->material = *material_18;
    (&_S1610)->skip = skip_0;
    (&_S1610)->random_state = random_state_10;
    (&_S1610)->coverage = coverage_0;
    (&_S1610)->encloses = encloses_0;
    (&_S1610)->volume = *volume_0;
    (&_S1610)->fills = fills_0;
    (&_S1610)->hair = hair_0;
    (&_S1610)->closure_offset = closure_offset_0;
    (&_S1610)->closure_count = closure_count_0;
    return _S1610;
}

static __device__ FKSurface uncovered_0(FKSurface * surface_5, float u_2)
{
    float _S1611 = surface_5->coverage;
    bool _S1612 = u_2 < _S1611;
    if(_S1612)
    {
        return *surface_5;
    }
    float3  _S1613 = make_float3 (0.0f);
    float3  _S1614 = make_float3 (1.0f);
    BSDFMaterial _S1615 = Material_x24init_0(_S1613, _S1613, 0.0f, 0.0f, 0.0f, 0.0f, _S1613, _S1614, 1.0f, _S1613, _S1613, 0.5f, 0.0f, 0.0f, _S1613, 0.0f, _S1613, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1614, _S1613);
    BSDFMaterial material_19 = _S1615;
    (&material_19)->albedo = _S1614;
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
    bool _S1616 = transmission_1 > 0.0f;
    bool _S1617;
    if(_S1616)
    {
        _S1617 = true;
    }
    else
    {
        _S1617 = (dot_0(face_0, direction_0)) < 0.0f;
    }
    float _S1618 = _slang_select(_S1617, 1.0f,-1.0f);
    return _S1618;
}

static __device__ bool arrivesBehind_0(float3  dir_13, float3  n_13)
{
    return (dot_0(dir_13, n_13)) > 0.0f;
}

static __device__ FKSurface facingRay_0(FKSurface * surface_6, float3  dir_14)
{
    float3  _S1619 = surface_6->geometry_n;
    float _S1620 = facingSign((&surface_6->material)->transmission, surface_6->geometry_n, dir_14);
    FKSurface faced_0 = *surface_6;
    float3  _S1621 = surface_6->smooth_n * make_float3 (_S1620);
    (&faced_0)->smooth_n = _S1621;
    float3  _S1622 = _S1619 * make_float3 (_S1620);
    (&faced_0)->geometry_n = _S1622;
    return faced_0;
}

static __device__ float3  log_0(float3  x_27)
{
    float3  result_18;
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
        *_slang_vector_get_element_ptr(&result_18, i_29) = (F32_log((_slang_vector_get_element(x_27, i_29))));
        i_29 = i_29 + int(1);
    }
    return result_18;
}

__device__ float3  beerLambert(float distance_3, float3  absorption_1)
{
    float3  _S1623 = max_0(absorption_1, make_float3 (0.0000152587890625f));
    return exp_0(make_float3 (distance_3) * log_0(_S1623));
}

__device__ bool dispersive(BSDFMaterial material_20)
{
    bool _S1624 = (material_20.dispersion) > 0.0f;
    bool _S1625;
    if(_S1624)
    {
        _S1625 = (material_20.ior) != 1.0f;
    }
    else
    {
        _S1625 = false;
    }
    return _S1625;
}

__device__ static const FixedArray<float, 81>  WAVELENGTH_CDF_0 = { {
    0.0f, 0.00006510900129797f, 0.00018772999465f, 0.00045414001215249f, 0.00105610000900924f, 0.00218509999103844f, 0.00430169980973005f, 0.00824129953980446f, 0.01521500013768673f, 0.02649199962615967f, 0.04202799871563911f, 0.06183499842882156f, 0.08581099659204483f, 0.11225000023841858f, 0.1395999938249588f, 0.16642999649047852f, 0.19130000472068787f, 0.21376000344753265f, 0.23378999531269073f, 0.25200000405311584f, 0.26912999153137207f, 0.28512999415397644f, 0.3002299964427948f, 0.31536000967025757f, 0.33153998851776123f, 0.34944000840187073f, 0.36937999725341797f, 0.39127999544143677f, 0.41528999805450439f, 0.4412899911403656f, 0.46840000152587891f, 0.49524000287055969f, 0.52063000202178955f, 0.54398000240325928f, 0.56476002931594849f, 0.58348000049591064f, 0.60238999128341675f, 0.62285000085830688f, 0.64474999904632568f, 0.66809999942779541f, 0.69291001558303833f, 0.71846002340316772f, 0.74393999576568604f, 0.76951998472213745f, 0.79534000158309937f, 0.82078999280929565f, 0.8454899787902832f, 0.86935001611709595f, 0.89191997051239014f, 0.91228997707366943f, 0.92987000942230225f, 0.94483000040054321f, 0.95753002166748047f, 0.96790999174118042f, 0.97605997323989868f, 0.98237001895904541f, 0.98721998929977417f, 0.9908599853515625f, 0.99356001615524292f, 0.99550998210906982f, 0.9969099760055542f, 0.99787998199462891f, 0.99852001667022705f, 0.99895000457763672f, 0.99924999475479126f, 0.99948000907897949f, 0.99963998794555664f, 0.99975001811981201f, 0.99983000755310059f, 0.99988001585006714f, 0.99990999698638916f, 0.99993997812271118f, 0.99996238946914673f, 0.99997591972351074f, 0.9999845027923584f, 0.99998998641967773f, 0.99999326467514038f, 0.99999552965164185f, 0.99999749660491943f, 0.99999898672103882f, 1.0f
} };
__device__ float2  sampleWavelength(float u_3)
{
    uint low_2 = 0U;
    uint high_2 = 79U;
    for(;;)
    {
        if(low_2 < high_2)
        {
        }
        else
        {
            break;
        }
        uint _S1626 = (low_2 + high_2 + 1U) / 2U;
        bool _S1627 = (WAVELENGTH_CDF_0[_S1626]) <= u_3;
        if(_S1627)
        {
            low_2 = _S1626;
        }
        else
        {
            uint _S1628 = _S1626 - 1U;
            high_2 = _S1628;
        }
    }
    uint _S1629 = low_2;
    float _S1630 = WAVELENGTH_CDF_0[low_2 + 1U] - WAVELENGTH_CDF_0[low_2];
    return make_float2 (0.37999999523162842f + 0.00499999988824129f * (float(low_2) + (u_3 - WAVELENGTH_CDF_0[_S1629]) / _S1630), _S1630 / 0.00499999988824129f);
}

__device__ static const FixedArray<float, 243>  WAVELENGTH_WEIGHTS_0 = { {
    0.00547470012679696f, -0.00465690018609166f, 0.03257500007748604f, 0.00934640038758516f, -0.00796370021998882f, 0.05577300116419792f, 0.01846100017428398f, -0.01579399965703487f, 0.11072999984025955f, 0.0416410006582737f, -0.03577499836683273f, 0.2513900101184845f, 0.09349299967288971f, -0.08071800321340561f, 0.56742000579833984f, 0.1585099995136261f, -0.13764999806880951f, 0.97018998861312866f, 0.30943000316619873f, -0.27083000540733337f, 1.91740000247955322f, 0.55217999219894409f, -0.48754000663757324f, 3.46889996528625488f, 0.95016998052597046f, -0.84802001714706421f, 6.09439992904663086f, 1.42110002040863037f, -1.28929996490478516f, 9.45199966430664062f, 1.73409998416900635f, -1.6062999963760376f, 12.12800025939941406f, 2.08030009269714355f, -1.98810005187988281f, 15.68700027465820312f, 2.20600008964538574f, -2.20120000839233398f, 18.47699928283691406f, 2.03040003776550293f, -2.17700004577636719f, 19.92700004577636719f, 1.63429999351501465f, -2.00340008735656738f, 20.86899948120117188f, 0.99410998821258545f, -1.62629997730255127f, 20.57799911499023438f, 0.20011000335216522f, -1.11409997940063477f, 19.72100067138671875f, -0.67960000038146973f, -0.45403000712394714f, 17.77599906921386719f, -1.61679995059967041f, 0.37860000133514404f, 14.71500015258789062f, -2.53410005569458008f, 1.27540004253387451f, 11.86499977111816406f, -3.39079999923706055f, 2.2146000862121582f, 9.17669963836669922f, -4.03749990463256836f, 3.0522000789642334f, 6.59509992599487305f, -4.61299991607666016f, 3.89779996871948242f, 4.64589977264404297f, -5.43039989471435547f, 5.0121002197265625f, 3.3199000358581543f, -6.37769985198974609f, 6.33809995651245117f, 2.29699993133544922f, -7.44140005111694336f, 7.91739988327026367f, 1.45389997959136963f, -8.38580036163330078f, 9.60109996795654297f, 0.66465997695922852f, -9.0167999267578125f, 11.23999977111816406f, -0.04403600096702576f, -9.17749977111816406f, 12.63199996948242188f, -0.58126997947692871f, -8.97550010681152344f, 13.91499996185302734f, -0.95730000734329224f, -8.25290012359619141f, 14.86200046539306641f, -1.24430000782012939f, -6.92129993438720703f, 15.03899955749511719f, -1.43069994449615479f, -5.29169988632202148f, 14.90900039672851562f, -1.55149996280670166f, -3.43219995498657227f, 14.70499992370605469f, -1.63569998741149902f, -1.27190005779266357f, 14.24400043487548828f, -1.67030000686645508f, 1.15170001983642578f, 13.32199954986572266f, -1.636199951171875f, 3.73889994621276855f, 12.21199989318847656f, -1.56920003890991211f, 6.43590021133422852f, 10.94699954986572266f, -1.47730004787445068f, 9.16440010070800781f, 9.54769992828369141f, -1.36399996280670166f, 12.02000045776367188f, 8.18799972534179688f, -1.25450003147125244f, 14.78699970245361328f, 6.74429988861083984f, -1.13110005855560303f, 16.72299957275390625f, 5.08780002593994141f, -0.96561002731323242f, 18.14299964904785156f, 3.57019996643066406f, -0.80725997686386108f, 19.91900062561035156f, 2.36269998550415039f, -0.69273000955581665f, 21.05500030517578125f, 1.31369996070861816f, -0.58597999811172485f, 21.3899993896484375f, 0.42390000820159912f, -0.48298001289367676f, 20.99300003051757812f, -0.23857000470161438f, -0.39412000775337219f, 19.82200050354003906f, -0.6866300106048584f, -0.31501999497413635f, 18.12000083923339844f, -0.9412500262260437f, -0.24890999495983124f, 15.7089996337890625f, -1.02020001411437988f, -0.19076000154018402f, 13.19799995422363281f, -0.98919999599456787f, -0.14401000738143921f, 11.23999977111816406f, -0.93347001075744629f, -0.11133000254631042f, 9.36649990081787109f, -0.83820998668670654f, -0.08524099737405777f, 7.41249990463256836f, -0.70064002275466919f, -0.06283199787139893f, 5.71229982376098633f, -0.56079000234603882f, -0.04586699977517128f, 4.42280006408691406f, -0.44653001427650452f, -0.03396600112318993f, 3.34489989280700684f, -0.34457001090049744f, -0.02482499927282333f, 2.49309992790222168f, -0.26017999649047852f, -0.01808100007474422f, 1.82239997386932373f, -0.1921599954366684f, -0.01296999957412481f, 1.29499995708465576f, -0.13766999542713165f, -0.00907570030540228f, 0.92928999662399292f, -0.09956400096416473f, -0.00641620019450784f, 0.61835998296737671f, -0.06671299785375595f, -0.00421149982139468f, 0.40211999416351318f, -0.04354599863290787f, -0.00271830009296536f, 0.2844499945640564f, -0.03087200038135052f, -0.00191440002527088f, 0.20672999322414398f, -0.02246100082993507f, -0.00138829997740686f, 0.15044000744819641f, -0.01634499989449978f, -0.00101030000951141f, 0.10942000150680542f, -0.01188699994236231f, -0.0007347899954766f, 0.07099699974060059f, -0.00771349994465709f, -0.00047679000999779f, 0.04539500176906586f, -0.00493190018460155f, -0.00030484999297187f, 0.03424099832773209f, -0.00372010003775358f, -0.00022995000472292f, 0.02557599917054176f, -0.00277870008721948f, -0.00017175999528263f, 0.01842200011014938f, -0.00200140010565519f, -0.0001237099932041f, 0.01316899992525578f, -0.00143079995177686f, -0.00008843900286593f, 0.00838890019804239f, -0.00091141002485529f, -0.00005633700129692f, 0.00537079991772771f, -0.00058350997278467f, -0.00003606799873523f, 0.00328280008397996f, -0.00035665999166667f, -0.00002204600059486f, 0.00196009990759194f, -0.00021296000340953f, -0.00001316300040344f, 0.00168939994182438f, -0.00018354000349063f, -0.00001134499962063f, 0.00141050003003329f, -0.00015325000276789f, -0.00000947250009631f, 0.00097123999148607f, -0.00010551999730524f, -6.52239987175562419e-06f, 0.00066868000430986f, -0.00007264900341397f, -4.49060007667867467e-06f
} };
__device__ float3  wavelengthWeights(float wavelength_7)
{
    float _S1631 = clamp_0((wavelength_7 - 0.37999999523162842f) / 0.00499999988824129f, 0.0f, 80.0f);
    uint _S1632 = (U32_min((uint(_S1631)), (79U)));
    uint _S1633 = 3U * _S1632;
    float3  _S1634 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1633], WAVELENGTH_WEIGHTS_0[_S1633 + 1U], WAVELENGTH_WEIGHTS_0[_S1633 + 2U]);
    float3  _S1635 = make_float3 (WAVELENGTH_WEIGHTS_0[_S1633 + 3U], WAVELENGTH_WEIGHTS_0[_S1633 + 4U], WAVELENGTH_WEIGHTS_0[_S1633 + 5U]);
    return _S1634 + (_S1635 - _S1634) * make_float3 (_S1631 - float(_S1632));
}

__device__ float blurOf(float filter_1, float min_pdf_1)
{
    float _S1636 = (F32_sqrt(((F32_sqrt((1.0f - filter_1 * min_pdf_1))) * 0.5f)));
    bool _S1637 = blurs(filter_1, min_pdf_1);
    float _S1638 = _slang_select(_S1637, _S1636,0.0f);
    return _S1638;
}

static __device__ bool isTranslucent_0(BSDFMaterial * material_21)
{
    float _S1639 = rgb_to_greyscale(material_21->translucent);
    return _S1639 > 0.0f;
}

__device__ float dispersedIor(float ior_2, float dispersion_1, float wavelength_8)
{
    bool _S1640 = !(dispersion_1 > 0.0f);
    if(_S1640)
    {
        return ior_2;
    }
    float _S1641 = (ior_2 - 1.0f) * dispersion_1 / 1.90962409973144531f;
    return ior_2 + _S1641 * (1.0f / (wavelength_8 * wavelength_8) - 2.89662933349609375f);
}

__device__ float2  vertexEta(BSDFMaterial material_22, float n_dot_v_0)
{
    bool _S1642 = n_dot_v_0 < 0.0f;
    float _S1643 = _slang_select(_S1642, material_22.ior,1.0f);
    float _S1644 = _slang_select(_S1642, 1.0f,material_22.ior);
    return make_float2 (_S1643, _S1644);
}

__device__ float2  wavelengthEta(BSDFMaterial material_23, float n_dot_v_1, float wavelength_9)
{
    BSDFMaterial refractive_0 = material_23;
    bool _S1645 = wavelength_9 > 0.0f;
    if(_S1645)
    {
        float _S1646 = dispersedIor(material_23.ior, material_23.dispersion, wavelength_9);
        (&refractive_0)->ior = _S1646;
    }
    float2  _S1647 = vertexEta(refractive_0, n_dot_v_1);
    return _S1647;
}

__device__ bool neeDecision(BSDFMaterial material_24, float n_dot_v_2, float eta_i_6, float eta_o_5)
{
    float _S1648 = fresnel((F32_abs((n_dot_v_2))), eta_i_6, eta_o_5);
    float3  _S1649 = mix_0(make_float3 (_S1648), material_24.albedo, material_24.metallic);
    float _S1650 = rgb_to_greyscale(_S1649);
    float _S1651 = (F32_max(((1.0f - _S1650) * (1.0f - material_24.metallic) * (1.0f - material_24.transmission)), (0.0f)));
    bool _S1652 = _S1651 > 0.03999999910593033f;
    bool _S1653;
    if(_S1652)
    {
        _S1653 = true;
    }
    else
    {
        _S1653 = (material_24.roughness) > 0.0f;
    }
    return _S1653;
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
            BSDFMaterial _S1654 = (fkClosureMaterial((offset_3), (k_5)));
            BSDFMaterial _S1655 = pathMaterial(_S1654, wavelength_10);
            BSDFMaterial _S1656 = blurred(_S1655, blur_3);
            bool _S1657 = neeDecision(_S1656, n_dot_v_3, eta_i_7, eta_o_6);
            nee_0 = _S1657;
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
    MediumSides _S1658;
    (&_S1658)->behind = *behind_1;
    (&_S1658)->front = *front_0;
    (&_S1658)->fillings = fillings_1;
    (&_S1658)->face = face_1;
    return _S1658;
}

static __device__ MediumSides mediumSides_0(FKSurface * surface_7, FKMedium * medium_0, uint filling_0, float3  dir_15, FKMedium * outside_0)
{
    float3  _S1659 = surface_7->geometry_n;
    MediumSides _S1660 = MediumSides_x24init_0(medium_0, medium_0, make_uint2 (filling_0), surface_7->geometry_n);
    MediumSides sides_0 = _S1660;
    bool _S1661 = surface_7->encloses;
    if(_S1661)
    {
        (&sides_0)->behind = surface_7->volume;
        *&((&(&sides_0)->fillings)->x) = surface_7->fills;
        bool _S1662 = (dot_0(dir_15, _S1659)) > 0.0f;
        if(_S1662)
        {
            (&sides_0)->front = *outside_0;
            *&((&(&sides_0)->fillings)->y) = 4294967295U;
        }
    }
    return sides_0;
}

static __device__ ShadowContext shadowContext_0(FKSurface * surface_8, bool turned_0, float3  extinction_2, uint filling_1, float3  dir_16, uint depth_4, uint lobe_3, float length_3, float width_2, FKHit * own_3, bool fiber_1, FKMedium * outside_1)
{
    float3  _S1663 = surface_8->geometry_n;
    ShadowContext _S1664 = ShadowContext_x24init_0(extinction_2, extinction_2, make_uint2 (filling_1), surface_8->geometry_n, depth_4, lobe_3, true, length_3, width_2, own_3, fiber_1);
    bool _S1665 = surface_8->encloses;
    ShadowContext context_4;
    if(_S1665)
    {
        FKSurface faced_1 = *surface_8;
        float3  _S1666 = - _S1663;
        float3  _S1667 = _slang_select(turned_0, _S1666,_S1663);
        (&faced_1)->geometry_n = _S1667;
        FKMedium _S1668 = Medium_x24init_0(make_float3 (0.0f), extinction_2, 0.0f);
        FKSurface _S1669 = faced_1;
        FKMedium _S1670 = _S1668;
        MediumSides _S1671 = mediumSides_0(&_S1669, &_S1670, filling_1, dir_16, outside_1);
        ShadowContext _S1672 = ShadowContext_x24init_0(_S1671.behind.extinction, _S1671.front.extinction, _S1671.fillings, _S1663, depth_4, lobe_3, true, length_3, width_2, own_3, fiber_1);
        if(turned_0)
        {
            uint2  _S1673 = _S1671.fillings;
            ShadowContext _S1674 = ShadowContext_x24init_0(_S1671.front.extinction, _S1671.behind.extinction, uint2 {_S1673.y, _S1673.x}, _S1663, depth_4, lobe_3, true, length_3, width_2, own_3, fiber_1);
            context_4 = _S1674;
        }
        else
        {
            context_4 = _S1672;
        }
    }
    else
    {
        context_4 = _S1664;
    }
    return context_4;
}

__device__ __noinline__ float3  closuresBSDF(float3  in_dir_8, float3  out_dir_2, float3  n_14, uint offset_4, uint count_7, float wavelength_11, float blur_4, uint mask_4, float eta_i_8, float eta_o_7, bool refracted_6, uint random_state_11, float * density_6)
{
    float3  _S1675;
    uint i_30;
    FixedArray<float3 , 6>  terms_4;
    FixedArray<float, 6>  pdfs_5;
    for(;;)
    {
        float3  _S1676 = make_float3 (0.0f);
        _S1675 = _S1676;
        FixedArray<float3 , 6>  _S1677 = { { _S1676, _S1676, _S1676, _S1676, _S1676, _S1676 } };
        terms_4[int(0)] = _S1676;
        terms_4[int(1)] = _S1676;
        terms_4[int(2)] = _S1676;
        terms_4[int(3)] = _S1676;
        terms_4[int(4)] = _S1676;
        terms_4[int(5)] = _S1676;
        FixedArray<float, 6>  _S1678 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S1679 = (fkClosureWeight((offset_4), (k_7)));
            float total_3 = total_2 + _S1679;
            uint k_8 = k_7 + 1U;
            k_7 = k_8;
            total_2 = total_3;
        }
        bool _S1680 = !(total_2 > 0.0f);
        if(_S1680)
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
            BSDFMaterial _S1681 = (fkClosureMaterial((offset_4), (k_7)));
            BSDFMaterial _S1682 = pathMaterial(_S1681, wavelength_11);
            BSDFMaterial _S1683 = blurred(_S1682, blur_4);
            Facets _S1684 = drawFacets(in_dir_8, n_14, _S1683, random_state_11);
            FixedArray<float3 , 6>  throughputs_2;
            FixedArray<float, 6>  lp_1;
            BSDF(in_dir_8, out_dir_2, n_14, _S1683, eta_i_8, eta_o_7, refracted_6, _S1684, &throughputs_2, &lp_1);
            float _S1685 = (fkClosureWeight((offset_4), (k_7)));
            uint _S1686 = droppedLobes(mask_4, _S1683);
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
                bool _S1687 = (lp_1[i_30]) > 0.0f;
                if(_S1687)
                {
                    float3  _S1688 = make_float3 (_S1685) * throughputs_2[i_30] * make_float3 (lp_1[i_30]);
                    bool _S1689 = ((_S1686 >> i_30) & 1U) == 1U;
                    float3  _S1690 = _slang_select(_S1689, _S1676,_S1688);
                    float3  _S1691 = terms_4[i_30] + _S1690;
                    terms_4[i_30] = _S1691;
                    float _S1692 = _S1685 / total_2 * lp_1[i_30];
                    float _S1693 = pdfs_5[i_30] + _S1692;
                    pdfs_5[i_30] = _S1693;
                    float _S1694 = *density_6 + _S1692;
                    *density_6 = _S1694;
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
    float3  f_9 = _S1675;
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

static __device__ float3  closuresLight_0(float3  in_dir_9, TreeSample * light_2, FKSurface * surface_9, float wavelength_12, float blur_5, uint mask_5, float2  eta_3, bool competing_1)
{
    float3  _S1695 = light_2->dir;
    bool _S1696 = (dot_0(surface_9->geometry_n, - in_dir_9) * dot_0(surface_9->geometry_n, light_2->dir)) <= 0.0f;
    float density_7;
    float3  _S1697 = closuresBSDF(in_dir_9, _S1695, surface_9->smooth_n, surface_9->closure_offset, surface_9->closure_count, wavelength_12, blur_5, mask_5, eta_3.x, eta_3.y, _S1696, surface_9->random_state, &density_7);
    bool _S1698;
    if(competing_1)
    {
        _S1698 = (light_2->density) != 0.0f;
    }
    else
    {
        _S1698 = false;
    }
    float3  _S1699 = _S1697 * light_2->radiance;
    float _S1700 = light_2->density * light_2->density;
    float _S1701 = _S1700 / (_S1700 + density_7 * density_7);
    float _S1702 = _slang_select(_S1698, _S1701,1.0f);
    return _S1699 * make_float3 (_S1702);
}

static __device__ __forceinline__ float3  lightBSDF_0(float3  in_dir_10, TreeSample * light_3, float3  smooth_n_6, float3  geometry_n_4, BSDFMaterial * material_25, float eta_i_9, float eta_o_8, bool competing_2, Facets * facets_3, uint mask_6)
{
    float3  _S1703 = light_3->dir;
    bool _S1704 = (dot_0(geometry_n_4, - in_dir_10) * dot_0(geometry_n_4, light_3->dir)) <= 0.0f;
    FixedArray<float3 , 6>  throughputs_3;
    FixedArray<float, 6>  pdfs_6;
    BSDF(in_dir_10, _S1703, smooth_n_6, *material_25, eta_i_9, eta_o_8, _S1704, *facets_3, &throughputs_3, &pdfs_6);
    bool _S1705;
    if(competing_2)
    {
        _S1705 = (light_3->density) != 0.0f;
    }
    else
    {
        _S1705 = false;
    }
    float3  _S1706 = make_float3 (0.0f);
    uint _S1707 = droppedLobes(mask_6, *material_25);
    uint i_33 = 0U;
    float3  f_11 = _S1706;
    for(;;)
    {
        if(i_33 < 6U)
        {
        }
        else
        {
            break;
        }
        bool _S1708 = (pdfs_6[i_33]) > 0.0f;
        bool _S1709;
        if(_S1708)
        {
            _S1709 = ((_S1707 >> i_33) & 1U) == 0U;
        }
        else
        {
            _S1709 = false;
        }
        if(_S1709)
        {
            float3  f_12;
            if(_S1705)
            {
                float _S1710 = light_3->density;
                float _S1711 = pdfs_6[i_33] / light_3->density;
                float3  f_13 = f_11 + throughputs_3[i_33] * make_float3 (pdfs_6[i_33]) / make_float3 (_S1710 * (1.0f + _S1711 * _S1711));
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
    float3  _S1712 = f_11 * light_3->radiance;
    float3  _S1713 = _S1712 * make_float3 (light_3->density);
    float3  _S1714 = _slang_select(_S1705, _S1713,_S1712);
    return _S1714;
}

static __device__ SampleBSDF SampleBSDF_x24init_0(float3  unit_direction_1, float3  throughput_2, uint random_state_12, bool refracted_7, uint lobe_4, float pdf_6)
{
    SampleBSDF _S1715;
    (&_S1715)->unit_direction = unit_direction_1;
    (&_S1715)->throughput = throughput_2;
    (&_S1715)->random_state = random_state_12;
    (&_S1715)->refracted = refracted_7;
    (&_S1715)->lobe = lobe_4;
    (&_S1715)->pdf = pdf_6;
    return _S1715;
}

struct ClosurePick_0
{
    BSDFMaterial material_26;
    Facets facets_4;
    float total_4;
};

static __device__ ClosurePick_0 ClosurePick_x24init_0(BSDFMaterial * material_27, Facets * facets_5, float total_5)
{
    ClosurePick_0 _S1716;
    (&_S1716)->material_26 = *material_27;
    (&_S1716)->facets_4 = *facets_5;
    (&_S1716)->total_4 = total_5;
    return _S1716;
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
        float _S1717 = (fkClosureWeight((offset_5), (k_10)));
        float total_7 = total_6 + _S1717;
        uint k_11 = k_10 + 1U;
        k_10 = k_11;
        total_6 = total_7;
    }
    float3  _S1718 = make_float3 (0.0f);
    float3  _S1719 = make_float3 (1.0f);
    Facets _S1720 = Facets_x24init_0(_S1718, _S1718);
    BSDFMaterial _S1721 = Material_x24init_0(_S1718, _S1718, 0.0f, 0.0f, 0.0f, 0.0f, _S1718, _S1719, 1.0f, _S1718, _S1718, 0.5f, 0.0f, 0.0f, _S1718, 0.0f, _S1718, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, _S1719, _S1718);
    Facets _S1722 = _S1720;
    ClosurePick_0 _S1723 = ClosurePick_x24init_0(&_S1721, &_S1722, 0.0f);
    ClosurePick_0 picked_0 = _S1723;
    (&picked_0)->total_4 = total_6;
    bool _S1724 = !(total_6 > 0.0f);
    if(_S1724)
    {
        return picked_0;
    }
    Random _S1725 = draw(random_state_13, 2147483650U);
    float _S1726 = _S1725.value * total_6;
    uint pick_2 = 0U;
    float u_4 = _S1726;
    for(;;)
    {
        uint _S1727 = pick_2 + 1U;
        if(_S1727 < count_8)
        {
        }
        else
        {
            break;
        }
        float _S1728 = (fkClosureWeight((offset_5), (pick_2)));
        bool _S1729 = !(u_4 >= _S1728);
        if(_S1729)
        {
            break;
        }
        float u_5 = u_4 - _S1728;
        pick_2 = _S1727;
        u_4 = u_5;
    }
    BSDFMaterial _S1730 = (fkClosureMaterial((offset_5), (pick_2)));
    BSDFMaterial _S1731 = pathMaterial(_S1730, wavelength_13);
    BSDFMaterial _S1732 = blurred(_S1731, blur_6);
    (&picked_0)->material_26 = _S1732;
    Facets _S1733 = drawFacets(in_dir_11, smooth_n_7, (&picked_0)->material_26, random_state_13);
    (&picked_0)->facets_4 = _S1733;
    return picked_0;
}

__device__ __forceinline__ SampleBSDF sheenVelvetSample(float3  v_11, float3  n_i_11, float n_i_dot_v_3, BSDFMaterial material_28, Weights w_14, uint random_state_14)
{
    float2  _S1734 = drawPair(random_state_14, 3U);
    float _S1735 = _S1734.x;
    float _S1736 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1735 * _S1735))))));
    float _S1737 = 6.28318548202514648f * _S1734.y;
    float3  _S1738 = tangentToWorld(make_float3 (_S1736 * (F32_cos((_S1737))), _S1735, _S1736 * (F32_sin((_S1737)))), n_i_11);
    float3  _S1739 = _S1738 + v_11;
    float3  _S1740 = ((((_S1739)) * make_float3(rnorm3df(((_S1739)).x, ((_S1739)).y, ((_S1739)).z))));
    float3  _S1741 = sheenVelvetBSDF(_S1738, v_11, _S1740, n_i_11, material_28, w_14);
    float _S1742 = sheenVelvetPDF(_S1735, n_i_dot_v_3, w_14);
    return SampleBSDF_x24init_0(_S1738, _S1741, random_state_14, false, 4U, _S1742);
}

__device__ __forceinline__ SampleBSDF coatSample(float3  in_dir_12, float3  v_12, float3  coat_h_4, CoatFrame coat_frame_5, Weights w_15, uint random_state_15)
{
    float3  _S1743 = reflect_0(in_dir_12, coat_h_4);
    float3  _S1744 = ((((_S1743)) * make_float3(rnorm3df(((_S1743)).x, ((_S1743)).y, ((_S1743)).z))));
    float3  _S1745 = coatBSDF(w_15);
    float _S1746 = coatPDF(v_12, coat_h_4, coat_frame_5, w_15);
    return SampleBSDF_x24init_0(_S1744, _S1745, random_state_15, false, 5U, _S1746);
}

__device__ float3  sampleCosWeightedHemisphere(float random_1_0, float random_2_0)
{
    float _S1747 = (F32_sqrt((random_1_0)));
    float _S1748 = 6.28318548202514648f * random_2_0;
    float _S1749 = _S1747 * (F32_cos((_S1748)));
    float _S1750 = _S1747 * (F32_sin((_S1748)));
    float _S1751 = (F32_sqrt(((F32_max((0.0f), (1.0f - _S1749 * _S1749 - _S1750 * _S1750))))));
    return make_float3 (_S1749, _S1751, _S1750);
}

__device__ __forceinline__ SampleBSDF diffuseSample(float u_6, float3  n_i_12, float n_i_dot_v_4, BSDFMaterial material_29, Weights w_16, uint random_state_16)
{
    float2  _S1752 = drawPair(random_state_16, 3U);
    float3  _S1753 = sampleCosWeightedHemisphere(_S1752.x, _S1752.y);
    bool _S1754 = u_6 < (w_16.p_diffuse * w_16.translucent_share);
    float _S1755 = _S1753.y;
    float _S1756 = - _S1755;
    float _S1757 = _slang_select(_S1754, _S1756,_S1755);
    float3  _S1758 = tangentToWorld(make_float3 (_S1753.x, _S1757, _S1753.z), n_i_12);
    float3  _S1759 = diffuseBSDF(_S1758, n_i_12, material_29, w_16);
    float _S1760 = diffusePDF(_S1757, n_i_dot_v_4, material_29, w_16);
    return SampleBSDF_x24init_0(_S1758, _S1759, random_state_16, _S1754, 0U, _S1760);
}

__device__ __forceinline__ SampleBSDF toonSample(float3  n_i_13, ToonProfile profile_3, Weights w_17, uint random_state_17)
{
    float2  _S1761 = drawPair(random_state_17, 3U);
    float _S1762 = _S1761.x * profile_3.norm / 6.28318548202514648f;
    float core_0;
    if(profile_3.glossy)
    {
        float _S1763 = (F32_acos((clamp_0(1.0f - _S1762, -1.0f, 1.0f))));
        core_0 = _S1763;
    }
    else
    {
        float _S1764 = (F32_asin(((F32_min(((F32_sqrt((2.0f * _S1762)))), (1.0f))))));
        core_0 = _S1764;
    }
    float _S1765 = (profile_3.a + profile_3.b) / 2.0f;
    bool _S1766 = core_0 < (profile_3.a);
    float _S1767 = _slang_select(_S1766, core_0,_S1765);
    float t_14 = _S1767;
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
        float _S1768 = toonP(t_14, profile_3.a, profile_3.s);
        float _S1769 = _S1768 * (F32_sin((t_14)));
        float _S1770 = (F32_cos((t_14)));
        float _S1771 = _slang_select(profile_3.glossy, 1.0f,_S1770);
        float _S1772 = _S1769 * _S1771;
        float _S1773 = toonIntegral(t_14, profile_3.a, profile_3.s, profile_3.glossy);
        float _S1774 = (_S1773 - _S1762) / _S1772;
        bool _S1775 = _S1772 > 0.0f;
        float _S1776 = _slang_select(_S1775, _S1774,0.0f);
        float _S1777 = clamp_0(t_14 - _S1776, 0.0f, profile_3.b);
        int k_13 = k_12 + int(1);
        t_14 = _S1777;
        k_12 = k_13;
    }
    float _S1778 = 6.28318548202514648f * _S1761.y;
    float _S1779 = (F32_sin((t_14)));
    float3  _S1780 = tangentToWorld(make_float3 (_S1779 * (F32_cos((_S1778))), (F32_cos((t_14))), _S1779 * (F32_sin((_S1778)))), profile_3.axis);
    float3  _S1781 = toonBSDF(_S1780, n_i_13, profile_3, w_17);
    bool _S1782 = (dot_0(n_i_13, _S1780)) < 0.0f;
    float _S1783 = toonPDF(_S1780, n_i_13, profile_3, w_17);
    return SampleBSDF_x24init_0(_S1780, _S1781, random_state_17, _S1782, 6U, _S1783);
}

__device__ __forceinline__ SampleBSDF refractSample(float3  ggx_n_2, float3  n_i_14, float alpha_7, AnisotropicFrame frame_5, BSDFMaterial material_30, Weights w_18, float pdf_h_2, float eta_i_10, float eta_o_9, uint random_state_18)
{
    float _S1784 = maskingG1(w_18.refracted, n_i_14, -1.0f, alpha_7, frame_5);
    float3  _S1785 = refractBSDF(_S1784, material_30, w_18);
    float _S1786 = refractPDF(dot_0(w_18.refracted, ggx_n_2), pdf_h_2, w_18, eta_i_10, eta_o_9);
    return SampleBSDF_x24init_0(w_18.refracted, _S1785, random_state_18, true, 1U, _S1786);
}

__device__ __forceinline__ SampleBSDF reflectSample(float3  in_dir_13, float3  ggx_n_3, float3  n_i_15, float alpha_8, AnisotropicFrame frame_6, Weights w_19, float pdf_h_3, uint random_state_19)
{
    float3  _S1787 = reflect_0(in_dir_13, ggx_n_3);
    float3  _S1788 = ((((_S1787)) * make_float3(rnorm3df(((_S1787)).x, ((_S1787)).y, ((_S1787)).z))));
    float _S1789 = maskingG1(_S1788, n_i_15, 1.0f, alpha_8, frame_6);
    float3  _S1790 = reflectBSDF(_S1789, w_19);
    float _S1791 = reflectPDF(pdf_h_3, w_19);
    return SampleBSDF_x24init_0(_S1788, _S1790, random_state_19, false, 2U, _S1791);
}

__device__ __forceinline__ SampleBSDF sampleBSDF(float3  in_dir_14, float3  n_15, BSDFMaterial material_31, float eta_i_11, float eta_o_10, Facets facets_6, uint random_init_0, float2  screen_space_0)
{
    float3  _S1792 = negate_0(in_dir_14);
    float _S1793 = dot_0(n_15, _S1792);
    float _S1794 = sign_0(_S1793);
    float3  n_i_16 = n_15 * make_float3 (_S1794);
    float _S1795 = (F32_abs((_S1793)));
    float _S1796 = material_31.roughness;
    float _S1797 = _S1796 * _S1796;
    AnisotropicFrame _S1798 = anisotropicFrame(material_31, n_i_16);
    SheenProfile _S1799 = sheenProfile(_S1792, n_i_16, material_31);
    CoatFrame _S1800 = coatFrame(material_31, n_i_16);
    float3  _S1801 = coatSeries(_S1800, material_31);
    Weights _S1802 = lobeWeights(in_dir_14, _S1792, n_i_16, facets_6.h, facets_6.coat_h, facets_6.h, facets_6.coat_h, _S1798, _S1799, _S1800, _S1801, material_31, eta_i_11, eta_o_10);
    Random _S1803 = draw(random_init_0, 2U);
    bool _S1804 = (_S1803.value) < (_S1802.p_sheen_velvet);
    if(_S1804)
    {
        SampleBSDF _S1805 = sheenVelvetSample(_S1792, n_i_16, _S1795, material_31, _S1802, _S1803.state);
        return _S1805;
    }
    float _S1806 = _S1803.value - _S1802.p_sheen_velvet;
    bool _S1807 = _S1806 < (_S1802.p_coat);
    if(_S1807)
    {
        SampleBSDF _S1808 = coatSample(in_dir_14, _S1792, facets_6.coat_h, _S1800, _S1802, _S1803.state);
        return _S1808;
    }
    float _S1809 = _S1806 - _S1802.p_coat;
    bool _S1810 = _S1809 < (_S1802.p_diffuse);
    if(_S1810)
    {
        SampleBSDF _S1811 = diffuseSample(_S1809, n_i_16, _S1795, material_31, _S1802, _S1803.state);
        return _S1811;
    }
    bool _S1812 = _S1809 < (_S1802.p_diffuse + _S1802.p_toon);
    if(_S1812)
    {
        ToonProfile _S1813 = toonProfile(_S1792, n_i_16, material_31);
        SampleBSDF _S1814 = toonSample(n_i_16, _S1813, _S1802, _S1803.state);
        return _S1814;
    }
    float _S1815 = vndfPDF(_S1792, facets_6.h, n_i_16, _S1795, _S1797, _S1798, _S1802.v_dot_h);
    bool _S1816 = (_S1809 - _S1802.p_toon) < (_S1802.p_diffuse + _S1802.p_refract);
    if(_S1816)
    {
        SampleBSDF _S1817 = refractSample(facets_6.h, n_i_16, _S1797, _S1798, material_31, _S1802, _S1815, eta_i_11, eta_o_10, _S1803.state);
        return _S1817;
    }
    SampleBSDF _S1818 = reflectSample(in_dir_14, facets_6.h, n_i_16, _S1797, _S1798, _S1802, _S1815, _S1803.state);
    return _S1818;
}

__device__ __forceinline__ float3  refractedHalf(float3  in_dir_15, float3  out_dir_3, float3  n_16, float eta_i_12, float eta_o_11)
{
    float3  _S1819 = negate_0(in_dir_15);
    float3  _S1820 = negate_0(make_float3 (eta_i_12) * _S1819 + make_float3 (eta_o_11) * out_dir_3);
    float3  _S1821 = ((((_S1820)) * make_float3(rnorm3df(((_S1820)).x, ((_S1820)).y, ((_S1820)).z))));
    float _S1822 = sign_0(dot_0(n_16, _S1819));
    float _S1823 = sign_0(dot_0(_S1820, n_16 * make_float3 (_S1822)));
    return _S1821 * make_float3 (_S1823);
}

static __device__ __noinline__ float closuresDensity_0(float3  in_dir_16, float3  out_dir_4, float3  n_17, uint offset_6, uint count_9, float wavelength_14, float blur_7, float eta_i_13, float eta_o_12, bool refracted_8, uint random_state_20)
{
    float density_8;
    FixedArray<float3 , 6>  terms_5;
    FixedArray<float, 6>  pdfs_7;
    for(;;)
    {
        float3  _S1824 = make_float3 (0.0f);
        FixedArray<float3 , 6>  _S1825 = { { _S1824, _S1824, _S1824, _S1824, _S1824, _S1824 } };
        terms_5[int(0)] = _S1824;
        terms_5[int(1)] = _S1824;
        terms_5[int(2)] = _S1824;
        terms_5[int(3)] = _S1824;
        terms_5[int(4)] = _S1824;
        terms_5[int(5)] = _S1824;
        FixedArray<float, 6>  _S1826 = { { 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f } };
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
            float _S1827 = (fkClosureWeight((offset_6), (k_14)));
            float total_9 = total_8 + _S1827;
            uint k_15 = k_14 + 1U;
            k_14 = k_15;
            total_8 = total_9;
        }
        bool _S1828 = !(total_8 > 0.0f);
        if(_S1828)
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
            BSDFMaterial _S1829 = (fkClosureMaterial((offset_6), (k_14)));
            BSDFMaterial _S1830 = pathMaterial(_S1829, wavelength_14);
            BSDFMaterial _S1831 = blurred(_S1830, blur_7);
            Facets _S1832 = drawFacets(in_dir_16, n_17, _S1831, random_state_20);
            FixedArray<float3 , 6>  throughputs_4;
            FixedArray<float, 6>  lp_2;
            BSDF(in_dir_16, out_dir_4, n_17, _S1831, eta_i_13, eta_o_12, refracted_8, _S1832, &throughputs_4, &lp_2);
            float _S1833 = (fkClosureWeight((offset_6), (k_14)));
            uint _S1834 = droppedLobes(0U, _S1831);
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
                bool _S1835 = (lp_2[i_35]) > 0.0f;
                if(_S1835)
                {
                    float3  _S1836 = make_float3 (_S1833) * throughputs_4[i_35] * make_float3 (lp_2[i_35]);
                    bool _S1837 = ((_S1834 >> i_35) & 1U) == 1U;
                    float3  _S1838 = _slang_select(_S1837, _S1824,_S1836);
                    float3  _S1839 = terms_5[i_35] + _S1838;
                    terms_5[i_35] = _S1839;
                    float _S1840 = _S1833 / total_8 * lp_2[i_35];
                    float _S1841 = pdfs_7[i_35] + _S1840;
                    pdfs_7[i_35] = _S1841;
                    float density_10 = density_8 + _S1840;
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
    uint _S1842 = insertBits_0(suffix_0, 0U, 24U, 5U);
    uint _S1843 = (limits_1 | 545392672U) - (counts_6 & 3749574623U) - _S1842;
    uint _S1844 = extractBits_0(counts_6, 24U, 5U);
    uint _S1845 = extractBits_0(suffix_0, 24U, 5U);
    bool _S1846 = _S1844 == _S1845;
    bool _S1847;
    if(_S1846)
    {
        _S1847 = (_S1843 & 545392672U) == 545392672U;
    }
    else
    {
        _S1847 = false;
    }
    return _S1847;
}

__device__ uint bounceKind(uint lobe_5, bool through_3)
{
    bool _S1848 = lobe_5 == 0U;
    bool _S1849;
    if(_S1848)
    {
        _S1849 = true;
    }
    else
    {
        _S1849 = lobe_5 == 4U;
    }
    if(_S1849)
    {
        _S1849 = true;
    }
    else
    {
        _S1849 = lobe_5 == 6U;
    }
    uint _S1850 = _slang_select(_S1849, 0U,6U);
    bool _S1851 = lobe_5 == 1U;
    if(_S1851)
    {
        _S1849 = true;
    }
    else
    {
        _S1849 = through_3;
    }
    uint _S1852 = _slang_select(_S1849, 12U,_S1850);
    return _S1852;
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
    uint b_8;
    uint counts_7;
    uint layer_1;
    bool is_inside_5;
    bool layered_0;
    bool diffused_0;
    bool viewed_0;
    bool _S1853;
    bool _S1854;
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
    int _S1855;
    Shift ended_0;
    uint counts_8;
    float density_12;
    float spread_2;
    float width_4;
    float min_pdf_3;
    float sky_pdf_2;
    uint b_9;
    float spread_3;
    float width_5;
    float3  _S1856 = make_float3 (0.0f);
    Shift _S1857 = Shift_x24init_0(_S1856, 0.0f);
    uint _S1858 = r_9->path;
    uint _S1859 = extractBits_0(r_9->path, 0U, 5U);
    uint _S1860 = extractBits_0(_S1858, 5U, 5U);
    uint _S1861 = extractBits_0(_S1858, 10U, 2U);
    uint _S1862 = extractBits_0(_S1858, 12U, 3U);
    uint _S1863 = _S1860 - 1U;
    bool _S1864 = _S1862 == 3U;
    uint _S1865 = _slang_select(_S1864, 1U,0U);
    uint _S1866 = _S1859 + _S1865;
    bool _S1867 = _S1861 == 0U;
    uint _S1868 = _slang_select(_S1867, _S1866,_S1863);
    FKHit _S1869 = (fcptReservoirHit((*r_9)));
    float3  _S1870 = dom_8->x0;
    float3  _S1871 = dom_8->x1 - dom_8->x0;
    float3  _S1872 = ((((_S1871)) * make_float3(rnorm3df(((_S1871)).x, ((_S1871)).y, ((_S1871)).z))));
    FKRay _S1873 = Ray_x24init_0(dom_8->x1, _S1872);
    FKRay ray_3 = _S1873;
    FKHit hit_4 = dom_8->hit;
    float3  scatter_in_0 = _S1856;
    float3  throughput_4 = make_float3 (1.0f);
    float3  weight_2 = throughput_4;
    float3  glowed_0 = _S1856;
    float3  extinction_in_0 = _S1856;
    float g_in_0 = 0.0f;
    uint filling_2 = 4294967295U;
    float _S1874 = dom_8->spread;
    float _S1875 = dom_8->width;
    float _S1876 = length_0(_S1871);
    NEEVertex _S1877 = NEEVertex_x24init_0(true, 0.0f, _S1856, _S1856, _S1856);
    NEEVertex nee_vertex_1 = _S1877;
    Vertex _S1878 = Vertex_x24init_0(false, 0U, 0.0f, 0.0f, false);
    Vertex prev_1 = _S1878;
    Reservoir _S1879 = (Reservoir{});
    Reservoir chain_1 = _S1879;
    uint _S1880 = r_9->seed;
    (&chain_1)->seed = r_9->seed;
    uint _S1881 = extractBits_0(_S1858, 24U, 8U);
    uint _S1882 = insertBits_0(0U, _S1881, 24U, 8U);
    (&chain_1)->path = _S1882;
    uint _S1883 = (fcptMaxBounces());
    bool _S1884 = !sel_8->sums;
    uint last_b_0;
    if(_S1884)
    {
        uint _S1885 = (U32_min((_S1883), (30U)));
        last_b_0 = _S1885;
    }
    else
    {
        last_b_0 = _S1883;
    }
    float _S1886 = (fcptFilterGlossy());
    float _S1887 = 1.0f / _S1886;
    float _S1888 = (fcptFilterGlossy());
    bool _S1889 = _S1888 > 0.0f;
    float _S1890 = _slang_select(_S1889, _S1887,4.294967296e+09f);
    uint _S1891 = (fcptCaustics());
    bool _S1892 = (_S1891 & 1U) != 0U;
    uint _S1893 = _slang_select(_S1892, 0U,36U);
    bool _S1894 = (_S1891 & 2U) != 0U;
    uint _S1895 = _slang_select(_S1894, 0U,2U);
    uint _S1896 = _S1893 | _S1895;
    uint _S1897 = (fcptBounceLimits());
    uint _S1898 = extractBits_0(_S1897, 24U, 5U);
    bool _S1899 = _S1898 > 0U;
    uint limits_2;
    if(_S1899)
    {
        uint limits_3 = _S1897 - 16777216U;
        limits_2 = limits_3;
    }
    else
    {
        limits_2 = _S1897;
    }
    (&ray_3)->origin = _S1870;
    (&hit_4)->distance = _S1876;
    FKMedium _S1900 = (fcptCameraMedium(((&ray_3)->unit_direction), ((&hit_4)->distance), (&filling_2)));
    uint _S1901 = filling_2;
    bool _S1902 = (fcptVaryingUsed());
    uint _S1903 = _slang_select(_S1902, _S1901,4294967295U);
    filling_2 = _S1903;
    scatter_in_0 = _S1900.scatter;
    extinction_in_0 = _S1900.extinction;
    g_in_0 = _S1900.g;
    Reservoir _S1904 = chain_1;
    uint _S1905 = filling_2;
    for(;;)
    {
        bool _S1906 = (fcptVaryingUsed());
        if(_S1906)
        {
            passed_0 = _S1905 != 4294967295U;
        }
        else
        {
            passed_0 = false;
        }
        if(passed_0)
        {
            float _S1907 = (fcptMajorant((_S1905)));
            bool _S1908 = _S1907 > 0.0f;
            collides_0 = _S1908;
        }
        else
        {
            bool _S1909 = any_1(scatter_in_0 > make_float3 (0.0f));
            collides_0 = _S1909;
        }
        if(replay_2)
        {
            turned_1 = 4294967295U == _S1868;
        }
        else
        {
            turned_1 = false;
        }
        if(turned_1)
        {
            turned_1 = _S1861 == 1U;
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
            ended_0 = _S1857;
            min_pdf_2 = 4.294967296e+09f;
            counts_7 = 0U;
            sky_pdf_1 = 0.0f;
            spread_1 = _S1874;
            width_3 = _S1875;
            density_11 = 1.0f;
            throughput_3 = throughput_4;
            b_8 = 4294967295U;
            passed_0 = true;
            break;
        }
        bool _S1910 = (&prev_1)->rough;
        if(_S1910)
        {
            turned_1 = !collides_0;
        }
        else
        {
            turned_1 = false;
        }
        (&prev_1)->rough = turned_1;
        uint _S1911 = stream(_S1880, 384U);
        uint tracking_0 = _S1911;
        weight_2 = throughput_4;
        glowed_0 = _S1856;
        b_8 = 4294967295U;
        spectral_weight_1 = throughput_4;
        density_11 = 1.0f;
        counts_7 = 0U;
        spread_1 = _S1874;
        width_3 = _S1875;
        min_pdf_2 = 4.294967296e+09f;
        sky_pdf_1 = 0.0f;
        for(;;)
        {
            if(((&hit_4)->instance_index) != 4294967295U)
            {
            }
            else
            {
                _S1855 = int(1);
                break;
            }
            float _S1912 = (&hit_4)->distance;
            if(passed_0)
            {
                float3  _S1913 = (&ray_3)->origin;
                float3  _S1914 = (&ray_3)->unit_direction;
                float _S1915 = (&hit_4)->distance;
                bool _S1916 = b_8 == 4294967295U;
                uint _S1917 = _slang_select(_S1916, 0U,b_8);
                uint _S1918 = (&prev_1)->lobe;
                uint _S1919 = _slang_select(_S1916, 3U,_S1918);
                float _S1920 = (fcptTrackMedium((_S1905), (_S1913), (_S1914), (_S1915), (&tracking_0), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S1917), (_S1919), (_S1916)));
                wavelength_15 = _S1920;
            }
            else
            {
                if(collides_0)
                {
                    uint _S1921 = noiseAddress(_S1880, b_8);
                    Random _S1922 = draw(_S1921, 10U);
                    float _S1923 = 3.0f * _S1922.value;
                    uint _S1924 = (U32_min((uint(_S1923)), (2U)));
                    float _S1925 = - (F32_log((1.0f - (_S1923 - float(_S1924))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S1924);
                    wavelength_15 = _S1925;
                }
                else
                {
                    wavelength_15 = _S1912;
                }
            }
            bool _S1926 = !(wavelength_15 < ((&hit_4)->distance));
            if(_S1926)
            {
                _S1855 = int(1);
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
                is_inside_5 = (b_8 + 1U) <= last_b_0;
            }
            else
            {
                is_inside_5 = false;
            }
            if(is_inside_5)
            {
                float3  _S1927 = pathColor(spectral_weight_1 * glowed_0, throughput_4, 0.0f);
                float3  _S1928 = _S1927 / make_float3 (density_11);
                float3  _S1929 = sel_8->glow + _S1928;
                sel_8->glow = _S1929;
            }
            else
            {
            }
            glowed_0 = _S1856;
            uint b_10 = b_8 + 1U;
            bool _S1930 = b_10 > last_b_0;
            if(_S1930)
            {
                layered_0 = true;
            }
            else
            {
                bool _S1931 = withinLimits(counts_7, limits_2);
                layered_0 = !_S1931;
            }
            if(layered_0)
            {
                _S1855 = int(0);
                ended_0 = _S1857;
                wavelength_15 = spread_1;
                threshold_0 = width_3;
                throughput_3 = spectral_weight_1;
                layer_1 = b_10;
                break;
            }
            float3  _S1932 = (&ray_3)->origin + make_float3 (wavelength_15) * (&ray_3)->unit_direction;
            (&ray_3)->origin = _S1932;
            bool _S1933 = !passed_0;
            if(_S1933)
            {
                float3  _S1934 = flightWeight_0(scatter_in_0, extinction_in_0, wavelength_15, true);
                float3  _S1935 = spectral_weight_1 * _S1934;
                throughput_3 = _S1935;
            }
            else
            {
                float3  _S1936 = spectral_weight_1 * weight_2;
                throughput_3 = _S1936;
            }
            uint _S1937 = stream(_S1880, b_10 + 320U);
            tracking_0 = _S1937;
            weight_2 = throughput_4;
            float width_6 = width_3 + spread_1 * wavelength_15;
            float _S1938 = spread_1 + 3.14159274101257324f;
            bool _S1939 = !replay_2;
            if(_S1939)
            {
                diffused_0 = true;
            }
            else
            {
                bool _S1940 = b_10 == _S1868;
                if(_S1940)
                {
                    diffused_0 = _S1933;
                }
                else
                {
                    diffused_0 = false;
                }
            }
            if(diffused_0)
            {
                float3  _S1941 = (&ray_3)->origin;
                float3  _S1942 = (&ray_3)->unit_direction;
                float3  _S1943 = (&ray_3)->unit_direction;
                uint _S1944 = noiseAddress(_S1880, b_10);
                float3  _S1945 = extinction_in_0;
                float3  _S1946 = extinction_in_0;
                uint2  _S1947 = make_uint2 (_S1905);
                float3  _S1948 = (&ray_3)->unit_direction;
                uint _S1949 = arrivalLobe_0(b_10, (&prev_1)->lobe);
                FKHit _S1950 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
                FKHit _S1951 = _S1950;
                ShadowContext _S1952 = ShadowContext_x24init_0(_S1945, _S1946, _S1947, _S1948, b_10, _S1949, false, wavelength_15, width_6, &_S1951, false);
                ShadowContext _S1953 = _S1952;
                TreeSample _S1954 = sampleLightTree_0(_S1941, _S1942, _S1943, 0.0f, true, _S1944, &_S1953);
                float _S1955 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S1954.dir));
                bool _S1956 = b_10 < last_b_0;
                if(_S1956)
                {
                    viewed_0 = (_S1954.density) > 0.0f;
                }
                else
                {
                    viewed_0 = false;
                }
                float _S1957 = _slang_select(viewed_0, _S1955,0.0f);
                float3  _S1958 = throughput_3 * _S1954.radiance;
                float _S1959 = powerHeuristic(_S1954.density, _S1957);
                float3  _S1960 = pathColor(_S1958 * make_float3 (_S1955 * _S1959), throughput_4, 0.0f);
                chain_throughput_1 = _S1960;
            }
            else
            {
                chain_throughput_1 = _S1856;
            }
            if(replay_2)
            {
                viewed_0 = b_10 == _S1868;
            }
            else
            {
                viewed_0 = false;
            }
            if(viewed_0)
            {
                bool _S1961 = _S1861 == 2U;
                if(_S1961)
                {
                    float _S1962 = resamplingTarget(chain_throughput_1);
                    passed_0 = _S1962 > 0.0f;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    Shift _S1963 = Shift_x24init_0(chain_throughput_1, 1.0f);
                    _S1855 = int(0);
                    ended_0 = _S1963;
                    wavelength_15 = _S1938;
                    threshold_0 = width_6;
                    layer_1 = b_10;
                    break;
                }
                _S1855 = int(0);
                ended_0 = _S1857;
                wavelength_15 = _S1938;
                threshold_0 = width_6;
                layer_1 = b_10;
                break;
            }
            if(replay_2)
            {
                _S1853 = b_10 >= last_b_0;
            }
            else
            {
                _S1853 = false;
            }
            if(_S1853)
            {
                _S1855 = int(0);
                ended_0 = _S1857;
                wavelength_15 = _S1938;
                threshold_0 = width_6;
                layer_1 = b_10;
                break;
            }
            if(_S1939)
            {
                Reservoir candidate_4 = _S1904;
                uint _S1964 = extractBits_0(_S1904.path, 24U, 8U);
                uint _S1965 = insertBits_0(0U, _S1964, 24U, 8U);
                uint _S1966 = extractBits_0(_S1904.path, 10U, 2U);
                bool _S1967 = _S1966 == 1U;
                if(_S1967)
                {
                    float3  _S1968 = safeDivide(chain_throughput_1, _S1856);
                    (&candidate_4)->radiance = _S1968;
                    bool _S1969 = blurs(_S1890, min_pdf_2);
                    uint _S1970 = suffixBounces(counts_7, _S1904.bounces, false, _S1969);
                    (&candidate_4)->bounces = _S1970;
                }
                else
                {
                    uint _S1971 = insertBits_0(_S1965, b_10 + 1U, 5U, 5U);
                    uint _S1972 = insertBits_0(_S1971, 2U, 10U, 2U);
                    (&candidate_4)->path = _S1972;
                }
                Reservoir _S1973 = withEnd(candidate_4, 0U, b_10, chain_throughput_1, counts_7);
                offer(sel_8, _S1973, chain_throughput_1 * make_float3 (scale_4) / make_float3 (density_11));
                float _S1974 = survivalProbability(abs_0(throughput_3), density_11);
                bool _S1975 = b_10 >= last_b_0;
                if(_S1975)
                {
                    _S1854 = true;
                }
                else
                {
                    bool _S1976 = _S1974 < 1.0f;
                    if(_S1976)
                    {
                        uint _S1977 = noiseAddress(_S1880, b_10);
                        Random _S1978 = draw(_S1977, 8U);
                        _S1854 = _S1974 < (_S1978.value);
                    }
                    else
                    {
                        _S1854 = false;
                    }
                }
                if(_S1854)
                {
                    _S1855 = int(0);
                    ended_0 = _S1857;
                    wavelength_15 = _S1938;
                    threshold_0 = width_6;
                    layer_1 = b_10;
                    break;
                }
                float _S1979 = density_11 * _S1974;
                density_11 = _S1979;
            }
            else
            {
            }
            float phase_pdf_0 = 0.0f;
            uint _S1980 = noiseAddress(_S1880, b_10);
            float3  _S1981 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S1980, &phase_pdf_0);
            (&ray_3)->unit_direction = _S1981;
            uint _S1982 = taken(counts_7, 18U);
            float _S1983 = (F32_min((min_pdf_2), (phase_pdf_0)));
            NEEVertex _S1984 = NEEVertex_x24init_0(false, phase_pdf_0, (&ray_3)->origin, _S1856, (&ray_3)->origin);
            nee_vertex_1 = _S1984;
            Vertex _S1985 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, false);
            prev_1 = _S1985;
            float _S1986 = (&prev_1)->pdf;
            FKRay _S1987 = ray_3;
            FKHit _S1988 = Hit_x24init_0(make_float2 (0.0f), 4294967295U, 0U, 0U, 0.0f);
            FKHit _S1989 = (fcptTraverseInstanceBVH((_S1987), (true), (4.294967296e+09f), (false), (_S1988), (false)));
            hit_4 = _S1989;
            b_8 = b_10;
            spectral_weight_1 = throughput_3;
            counts_7 = _S1982;
            spread_1 = _S1938;
            width_3 = width_6;
            min_pdf_2 = _S1983;
            sky_pdf_1 = _S1986;
        }
        if(_S1855 != int(1))
        {
            spread_1 = wavelength_15;
            width_3 = threshold_0;
            b_8 = layer_1;
            passed_0 = true;
            break;
        }
        ended_0 = _S1857;
        throughput_3 = spectral_weight_1;
        passed_0 = false;
        break;
    }
    if(passed_0)
    {
        return ended_0;
    }
    bool _S1990 = b_8 == 4294967295U;
    bool _S1991 = ((&hit_4)->instance_index) == 4294967295U;
    if(_S1991)
    {
        bool _S1992 = blurs(_S1890, min_pdf_2);
        Reservoir _S1993 = chain_1;
        FKRay _S1994 = ray_3;
        Vertex _S1995 = prev_1;
        NEEVertex _S1996 = nee_vertex_1;
        Shift _S1997 = escape_0(r_9, replay_2, _S1868, _S1861, _S1859, _S1862, scale_4, _S1882, &_S1993, _S1856, b_8, &_S1994, throughput_3, density_11, &_S1995, &_S1996, sky_pdf_1, throughput_4, 0.0f, counts_7, _S1992, sel_8);
        return _S1997;
    }
    FKHit _S1998 = hit_4;
    uint _S1999 = filling_2;
    float3  _S2000 = scatter_in_0;
    float3  _S2001 = extinction_in_0;
    float3  _S2002 = weight_2;
    float3  _S2003 = glowed_0;
    float3  _S2004 = (&ray_3)->origin + make_float3 (_S1998.distance) * (&ray_3)->unit_direction;
    (&ray_3)->origin = _S2004;
    bool _S2005 = (fcptVaryingUsed());
    if(_S2005)
    {
        passed_0 = _S1999 != 4294967295U;
    }
    else
    {
        passed_0 = false;
    }
    if(passed_0)
    {
        bool _S2006 = !replay_2;
        if(_S2006)
        {
            float3  _S2007 = pathColor(throughput_3 * _S2003, throughput_4, 0.0f);
            float3  _S2008 = _S2007 / make_float3 (density_11);
            float3  _S2009 = sel_8->glow + _S2008;
            sel_8->glow = _S2009;
        }
        else
        {
        }
        float3  _S2010 = throughput_3 * _S2002;
        throughput_3 = _S2010;
    }
    else
    {
        bool _S2011 = any_1(_S2001 > _S1856);
        if(_S2011)
        {
            float3  _S2012 = flightWeight_0(_S2000, _S2001, _S1998.distance, false);
            float3  _S2013 = throughput_3 * _S2012;
            throughput_3 = _S2013;
        }
        else
        {
        }
    }
    float width_7 = width_3 + spread_1 * _S1998.distance;
    float2  _S2014 = dom_8->raster;
    uint _S2015 = b_8 + 1U;
    float2  raster_1 = _S2014;
    b_8 = _S2015;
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
    chain_throughput_1 = _S1856;
    float3  reconnection_0 = _S1856;
    viewed_0 = _S1990;
    for(;;)
    {
        float2  _S2016 = make_float2 (-1.0f);
        bool _S2017 = (fcptLampsUsed());
        if(_S2017)
        {
            collides_0 = ((&hit_4)->is_point_light) == 1U;
        }
        else
        {
            collides_0 = false;
        }
        if(replay_2)
        {
            _S1853 = b_8 == _S1859;
        }
        else
        {
            _S1853 = false;
        }
        if(_S1853)
        {
            bool _S2018 = _S1862 == 4U;
            uint _S2019 = _slang_select(_S2018, 1U,0U);
            uint _S2020 = _S1859 + _S2019;
            bool _S2021 = _S1862 == 1U;
            if(_S2021)
            {
                _S1854 = true;
            }
            else
            {
                _S1854 = _S1862 == 2U;
            }
            uint _S2022 = _slang_select(_S1854, 1U,0U);
            _S1854 = _S2020 > (last_b_0 + _S2022);
        }
        else
        {
            _S1854 = false;
        }
        if(_S1854)
        {
            return _S1857;
        }
        bool _S2023;
        if(replay_2)
        {
            _S2023 = _S1861 == 1U;
        }
        else
        {
            _S2023 = false;
        }
        bool _S2024;
        if(_S2023)
        {
            _S2024 = b_8 == _S1860;
        }
        else
        {
            _S2024 = false;
        }
        bool _S2025;
        if(_S2024)
        {
            bool _S2026 = ((&hit_4)->instance_index) != (_S1869.instance_index);
            if(_S2026)
            {
                _S2025 = true;
            }
            else
            {
                _S2025 = ((&hit_4)->triangle_index) != (_S1869.triangle_index);
            }
        }
        else
        {
            _S2025 = false;
        }
        if(_S2025)
        {
            return _S1857;
        }
        FKMedium _S2027 = Medium_x24init_0(_S1856, _S1856, 0.0f);
        BSDFMaterial _S2028 = Material_x24init_0(_S1856, _S1856, 0.0f, 0.0f, 0.0f, 0.0f, _S1856, throughput_4, 1.0f, _S1856, _S1856, 0.5f, 0.0f, 0.0f, _S1856, 0.0f, _S1856, 0.0f, 0.0f, 0.02999999932944775f, 1.5f, throughput_4, _S1856);
        FKMedium _S2029 = _S2027;
        FKSurface _S2030 = Surface_x24init_0(_S1856, _S1856, 0.0f, &_S2028, false, 0U, 1.0f, false, &_S2029, 4294967295U, _S1856, 0U, 0U);
        FKSurface surface_11 = _S2030;
        bool _S2031 = !collides_0;
        bool scatter_2;
        bool is_inside_6;
        float3  throughput_5;
        float3  front_n_0;
        float geometry_density_0;
        if(_S2031)
        {
            uint _S2032 = noiseAddress(_S1880, b_8);
            uint _S2033 = arrivalLobe_0(b_8, (&prev_1)->lobe);
            FKSurface _S2034 = (fcptSurfaceAtPath((hit_4), ((&ray_3)->origin), (_S2032), (width_3), (layer_1), (b_8), (_S2033), ((&ray_3)->unit_direction), (raster_1)));
            surface_11 = _S2034;
            float3  _S2035 = (&(&surface_11)->material)->emissive;
            float3  _S2036 = _slang_select(passed_0, _S1856,_S2035);
            (&(&surface_11)->material)->emissive = _S2036;
            uint _S2037 = noiseAddress(_S1880, b_8);
            Random _S2038 = draw(_S2037, 9U);
            FKSurface _S2039 = surface_11;
            FKSurface _S2040 = uncovered_0(&_S2039, _S2038.value);
            surface_11 = _S2040;
            float3  _S2041 = (&surface_11)->smooth_n;
            float _S2042 = facingSign((&(&surface_11)->material)->transmission, (&surface_11)->geometry_n, (&ray_3)->unit_direction);
            bool _S2043 = _S2042 < 0.0f;
            bool _S2044 = ((&(&surface_11)->material)->transmission) > 0.0f;
            if(_S2044)
            {
                bool _S2045 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                scatter_2 = _S2045;
            }
            else
            {
                scatter_2 = false;
            }
            FKSurface _S2046 = surface_11;
            FKSurface _S2047 = facingRay_0(&_S2046, (&ray_3)->unit_direction);
            surface_11 = _S2047;
            if(passed_0)
            {
                bool _S2048 = arrivesBehind_0((&ray_3)->unit_direction, (&surface_11)->geometry_n);
                is_inside_6 = _S2048;
            }
            else
            {
                is_inside_6 = scatter_2;
            }
            if(is_inside_6)
            {
                float _S2049 = (&hit_4)->distance;
                float3  _S2050 = (&(&surface_11)->material)->absorption;
                float _S2051 = upsample((&(&surface_11)->material)->absorption, wavelength_15);
                float3  _S2052 = make_float3 (_S2051);
                bool _S2053 = wavelength_15 > 0.0f;
                float3  _S2054 = _slang_select(_S2053, _S2052,_S2050);
                float3  _S2055 = beerLambert(_S2049, _S2054);
                float3  _S2056 = throughput_3 * _S2055;
                throughput_5 = _S2056;
            }
            else
            {
                throughput_5 = throughput_3;
            }
            bool _S2057 = !(&surface_11)->skip;
            float geometry_density_1 = (F32_abs((dot_0((&surface_11)->geometry_n, (&ray_3)->unit_direction)))) / ((&hit_4)->distance * (&hit_4)->distance);
            bool _S2058 = b_8 == _S2015;
            if(_S2058)
            {
                float _S2059 = 0.00251327408477664f / geometry_density_1;
                geometry_density_0 = _S2059;
            }
            else
            {
                geometry_density_0 = threshold_0;
            }
            float _S2060 = geometry_density_0;
            scatter_2 = _S2057;
            geometry_density_0 = geometry_density_1;
            threshold_0 = _S2060;
            front_n_0 = _S2041;
            turned_1 = _S2043;
        }
        else
        {
            scatter_2 = false;
            geometry_density_0 = 0.0f;
            throughput_5 = throughput_3;
            front_n_0 = _S1856;
            is_inside_6 = is_inside_5;
        }
        bool _S2061;
        if(scatter_2)
        {
            _S2061 = (&prev_1)->rough;
        }
        else
        {
            _S2061 = false;
        }
        bool _S2062;
        if(_S2061)
        {
            _S2062 = ((&prev_1)->pdf * geometry_density_0 * threshold_0) <= 1.0f;
        }
        else
        {
            _S2062 = false;
        }
        bool _S2063;
        if(_S2062)
        {
            _S2063 = !layered_0;
        }
        else
        {
            _S2063 = false;
        }
        float _S2064 = dot_0((&surface_11)->smooth_n, - (&ray_3)->unit_direction);
        bool _S2065 = (fcptDispersionUsed());
        bool _S2066;
        if(_S2065)
        {
            _S2066 = wavelength_15 == 0.0f;
        }
        else
        {
            _S2066 = false;
        }
        bool _S2067;
        if(_S2066)
        {
            _S2067 = scatter_2;
        }
        else
        {
            _S2067 = false;
        }
        bool _S2068;
        if(_S2067)
        {
            bool _S2069 = dispersive((&surface_11)->material);
            _S2068 = _S2069;
        }
        else
        {
            _S2068 = false;
        }
        float3  throughput_6;
        if(_S2068)
        {
            uint _S2070 = stream(_S1880, 512U);
            Random _S2071 = pcg(_S2070);
            uint _S2072 = extractBits_0(_S1858, 25U, 7U);
            float _S2073 = (float(_S2072) + _S2071.value) / 128.0f;
            uint _S2074 = extractBits_0(_S1858, 24U, 1U);
            bool _S2075 = _S2074 == 1U;
            float _S2076 = _slang_select(_S2075, _S2073,_S2071.value);
            float2  _S2077 = sampleWavelength(_S2076);
            float wavelength_16 = _S2077.x;
            float3  _S2078 = wavelengthWeights(wavelength_16);
            float3  _S2079 = _S2078 / make_float3 (_S2077.y);
            float _S2080 = upsample(throughput_5, wavelength_16);
            float3  _S2081 = make_float3 (_S2080);
            float _S2082 = upsample(scatter_in_0, wavelength_16);
            float3  _S2083 = make_float3 (_S2082);
            scatter_in_0 = _S2083;
            float _S2084 = upsample(extinction_in_0, wavelength_16);
            float3  _S2085 = make_float3 (_S2084);
            extinction_in_0 = _S2085;
            wavelength_15 = wavelength_16;
            throughput_6 = _S2081;
            spectral_weight_1 = _S2079;
        }
        else
        {
            throughput_6 = throughput_5;
        }
        float _S2086 = blurOf(_S1890, min_pdf_2);
        BSDFMaterial _S2087 = blurred((&surface_11)->material, _S2086);
        (&surface_11)->material = _S2087;
        uint _S2088 = _slang_select(diffused_0, _S1896,0U);
        BSDFMaterial material_32 = pathMaterial((&surface_11)->material, wavelength_15);
        bool _S2089 = (fcptHairUsed());
        bool _S2090;
        if(_S2089)
        {
            _S2090 = (dot_0((&surface_11)->hair, (&surface_11)->hair)) > 0.0f;
        }
        else
        {
            _S2090 = false;
        }
        bool _S2091;
        if(_S2090)
        {
            _S2091 = true;
        }
        else
        {
            BSDFMaterial _S2092 = material_32;
            bool _S2093 = isTranslucent_0(&_S2092);
            _S2091 = _S2093;
        }
        bool _S2094;
        if(_S2091)
        {
            _S2094 = true;
        }
        else
        {
            bool _S2095 = (material_32.transmission) > 0.0f;
            if(_S2095)
            {
                uint _S2096 = (fcptLayers((hit_4)));
                _S2094 = _S2096 == 1U;
            }
            else
            {
                _S2094 = false;
            }
        }
        float2  _S2097 = wavelengthEta(material_32, _S2064, wavelength_15);
        Facets facets_7;
        if(_S2090)
        {
            Facets _S2098 = Facets_x24init_0(_S1856, _S1856);
            facets_7 = _S2098;
        }
        else
        {
            Facets _S2099 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_32, (&surface_11)->random_state);
            facets_7 = _S2099;
        }
        bool _S2100 = ((&surface_11)->closure_count) >= 2U;
        bool _S2101 = b_8 <= last_b_0;
        bool _S2102;
        if(_S2101)
        {
            bool _S2103 = withinLimits(counts_7, limits_2);
            _S2102 = _S2103;
        }
        else
        {
            _S2102 = false;
        }
        bool _S2104 = !_S2102;
        bool _S2105;
        if(_S2104)
        {
            _S2105 = b_8 < 30U;
        }
        else
        {
            _S2105 = false;
        }
        bool _S2106;
        if(_S2105)
        {
            uint _S2107 = extractBits_0(counts_7, 24U, 5U);
            uint _S2108 = extractBits_0(limits_2, 24U, 5U);
            _S2106 = _S2107 <= _S2108;
        }
        else
        {
            _S2106 = false;
        }
        bool nee_1;
        if(scatter_2)
        {
            nee_1 = _S2102;
        }
        else
        {
            nee_1 = false;
        }
        bool _S2109;
        if(nee_1)
        {
            _S2109 = _S2100;
        }
        else
        {
            _S2109 = false;
        }
        bool nee_2;
        if(_S2109)
        {
            bool _S2110 = closuresNEE((&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S2086, _S2064, _S2097.x, _S2097.y);
            nee_2 = _S2110;
        }
        else
        {
            if(nee_1)
            {
                bool _S2111 = neeDecision(material_32, _S2064, _S2097.x, _S2097.y);
                nee_2 = _S2111;
            }
            else
            {
                nee_2 = nee_1;
            }
        }
        bool _S2112;
        if(passed_0)
        {
            _S2112 = true;
        }
        else
        {
            _S2112 = layer_1 != 0U;
        }
        bool nee_3;
        if(_S2112)
        {
            nee_3 = false;
        }
        else
        {
            nee_3 = nee_2;
        }
        float3  _S2113 = emitted_0(material_32.emissive, (&ray_3)->unit_direction, front_n_0);
        float3  emission_0;
        if(collides_0)
        {
            uint _S2114 = arrivalLobe_0(b_8, (&prev_1)->lobe);
            float3  _S2115 = (fcptCalculatePointLightContrib(((&hit_4)->instance_index), ((&ray_3)->unit_direction), (b_8), (_S2114), ((&hit_4)->distance)));
            emission_0 = _S2115;
        }
        else
        {
            emission_0 = _S2113;
        }
        bool _S2116 = !replay_2;
        bool _S2117;
        if(_S2116)
        {
            _S2117 = true;
        }
        else
        {
            _S2117 = b_8 >= _S1868;
        }
        bool _S2118;
        if(_S2117)
        {
            float _S2119 = rgb_to_greyscale(emission_0);
            _S2118 = _S2119 > 0.0f;
        }
        else
        {
            _S2118 = false;
        }
        float3  emission_1;
        if(_S2118)
        {
            NEEVertex _S2120 = nee_vertex_1;
            FKHit _S2121 = hit_4;
            float _S2122 = emissionWeight_0(&_S2120, &_S2121, (&ray_3)->origin);
            float3  emission_2 = emission_0 * make_float3 (_S2122);
            emission_1 = emission_2;
        }
        else
        {
            emission_1 = emission_0;
        }
        bool _S2123;
        if(replay_2)
        {
            _S2123 = _S1861 == 1U;
        }
        else
        {
            _S2123 = false;
        }
        bool _S2124;
        if(_S2123)
        {
            _S2124 = b_8 > _S1860;
        }
        else
        {
            _S2124 = false;
        }
        bool _S2125;
        if(_S2124)
        {
            _S2125 = b_8 == _S1859;
        }
        else
        {
            _S2125 = false;
        }
        bool _S2126;
        if(_S2125)
        {
            bool _S2127 = _S1862 == 1U;
            if(_S2127)
            {
                _S2126 = true;
            }
            else
            {
                _S2126 = _S1862 == 2U;
            }
        }
        else
        {
            _S2126 = false;
        }
        if(_S2126)
        {
            bool _S2128 = collides_0 != (_S1862 == 2U);
            if(_S2128)
            {
                return _S1857;
            }
            float3  _S2129 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
            return Shift_x24init_0(_S2129 / make_float3 (r_9->jac), density_11 / r_9->jac);
        }
        uint _S2130 = extractBits_0((&chain_1)->path, 10U, 2U);
        bool _S2131 = _S2130 == 1U;
        Reservoir here_0 = chain_1;
        uint _S2132 = insertBits_0(_S1882, b_8, 5U, 5U);
        uint _S2133 = insertBits_0(_S2132, 1U, 10U, 2U);
        uint _S2134 = insertBits_0(_S2133, (&prev_1)->lobe, 15U, 3U);
        bool _S2135 = (&prev_1)->inside;
        uint _S2136 = _slang_select(_S2135, 1U,0U);
        uint _S2137 = insertBits_0(_S2134, _S2136, 22U, 1U);
        (&here_0)->path = _S2137;
        uint _S2138 = (&here_0)->path;
        bool _S2139 = wavelength_15 > 0.0f;
        uint _S2140 = _slang_select(_S2139, 1U,0U);
        uint _S2141 = insertBits_0(_S2138, _S2140, 23U, 1U);
        (&here_0)->path = _S2141;
        float _S2142 = (&prev_1)->pdf * geometry_density_0;
        (&here_0)->jac = _S2142;
        fcptWithReservoirHit((&here_0), (&hit_4));
        bool _S2143;
        if(replay_2)
        {
            _S2143 = _S1861 == 1U;
        }
        else
        {
            _S2143 = false;
        }
        bool _S2144;
        if(_S2143)
        {
            _S2144 = b_8 == _S1860;
        }
        else
        {
            _S2144 = false;
        }
        bool _S2145 = b_8 == _S1868;
        bool _S2146;
        if(_S2145)
        {
            bool _S2147 = !scatter_2;
            if(_S2147)
            {
                _S2146 = true;
            }
            else
            {
                bool _S2148 = _S1861 != 1U;
                if(_S2148)
                {
                    _S2146 = _S1861 != 3U;
                }
                else
                {
                    _S2146 = false;
                }
            }
        }
        else
        {
            _S2146 = false;
        }
        bool _S2149;
        if(_S2146)
        {
            _S2149 = _S1861 == 2U;
        }
        else
        {
            _S2149 = false;
        }
        bool _S2150;
        if(_S2149)
        {
            _S2150 = !_S2063;
        }
        else
        {
            _S2150 = false;
        }
        bool _S2151;
        if(_S2150)
        {
            _S2151 = _S1862 != 4U;
        }
        else
        {
            _S2151 = false;
        }
        bool _S2152 = _S1860 == _S1859;
        bool _S2153;
        if(_S2152)
        {
            _S2153 = _S1862 == 0U;
        }
        else
        {
            _S2153 = false;
        }
        bool _S2154;
        if(_S2153)
        {
            _S2154 = ((&hit_4)->instance_index) == (_S1869.instance_index);
        }
        else
        {
            _S2154 = false;
        }
        bool _S2155;
        if(_S2154)
        {
            _S2155 = ((&hit_4)->triangle_index) == (_S1869.triangle_index);
        }
        else
        {
            _S2155 = false;
        }
        bool _S2156;
        if(_S2155)
        {
            _S2156 = _S2063;
        }
        else
        {
            _S2156 = false;
        }
        bool _S2157 = _slang_select(_S2144, _S2156,_S2151);
        bool _S2158;
        if(nee_3)
        {
            _S2158 = _slang_select(replay_2, _S2157,scatter_2);
        }
        else
        {
            _S2158 = false;
        }
        TreeSample _S2159 = TreeSample_x24init_0(_S1856, _S1856, 0.0f, 0U);
        uint2  _S2160 = make_uint2 (0U);
        float2  _S2161 = make_float2 (0.0f);
        FKHit _S2162 = Hit_x24init_0(_S2161, 4294967295U, 0U, 0U, 0.0f);
        FKHit _S2163 = _S2162;
        ShadowContext _S2164 = ShadowContext_x24init_0(_S1856, _S1856, _S2160, _S1856, 0U, 0U, false, 0.0f, 0.0f, &_S2163, false);
        bool _S2165;
        if(nee_3)
        {
            _S2165 = _S2117;
        }
        else
        {
            _S2165 = false;
        }
        ShadowContext context_5;
        if(_S2165)
        {
            uint _S2166 = arrivalLobe_0(b_8, (&prev_1)->lobe);
            FKMedium _S2167 = (fcptOutsideMedium((hit_4)));
            FKSurface _S2168 = surface_11;
            FKHit _S2169 = hit_4;
            FKMedium _S2170 = _S2167;
            ShadowContext _S2171 = shadowContext_0(&_S2168, turned_1, extinction_in_0, filling_2, (&ray_3)->unit_direction, b_8, _S2166, (&hit_4)->distance, width_3, &_S2169, _S2090, &_S2170);
            context_5 = _S2171;
        }
        else
        {
            context_5 = _S2164;
        }
        float3  lit_0;
        TreeSample light_4;
        if(_S2158)
        {
            float3  light_n_0 = (&surface_11)->smooth_n;
            float3  _S2172 = _slang_select(_S2090, _S1856,light_n_0);
            uint _S2173 = noiseAddress(_S1880, b_8);
            ShadowContext _S2174 = context_5;
            TreeSample _S2175 = sampleLightTree_0((&ray_3)->origin, _S2172, (&surface_11)->geometry_n, (&surface_11)->geometry_offset, _S2094, _S2173, &_S2174);
            bool _S2176 = any_1((_S2175.radiance) != _S1856);
            if(_S2176)
            {
                bool _S2177 = b_8 < last_b_0;
                if(_S2090)
                {
                    FKSurface _S2178 = surface_11;
                    TreeSample _S2179 = _S2175;
                    float3  _S2180 = hairLight_0(&_S2178, (&ray_3)->unit_direction, &_S2179, _S2177);
                    lit_0 = _S2180;
                }
                else
                {
                    if(_S2100)
                    {
                        TreeSample _S2181 = _S2175;
                        FKSurface _S2182 = surface_11;
                        float3  _S2183 = closuresLight_0((&ray_3)->unit_direction, &_S2181, &_S2182, wavelength_15, _S2086, _S2088, _S2097, _S2177);
                        lit_0 = _S2183;
                    }
                    else
                    {
                        float _S2184 = _S2097.x;
                        float _S2185 = _S2097.y;
                        TreeSample _S2186 = _S2175;
                        BSDFMaterial _S2187 = material_32;
                        Facets _S2188 = facets_7;
                        float3  _S2189 = lightBSDF_0((&ray_3)->unit_direction, &_S2186, (&surface_11)->smooth_n, (&surface_11)->geometry_n, &_S2187, _S2184, _S2185, _S2177, &_S2188, _S2088);
                        lit_0 = _S2189;
                    }
                }
            }
            else
            {
                lit_0 = _S1856;
            }
            light_4 = _S2175;
        }
        else
        {
            light_4 = _S2159;
            lit_0 = _S1856;
        }
        bool _S2190;
        bool passes_0;
        bool viewed_1;
        bool refracted_9;
        bool _S2191;
        bool _S2192;
        float3  throughput_7;
        float density_13;
        if(_S2144)
        {
            bool _S2193 = !_S2063;
            if(_S2193)
            {
                return _S1857;
            }
            uint _S2194 = extractBits_0(_S1858, 23U, 1U);
            bool _S2195 = _S2139 != (_S2194 == 1U);
            if(_S2195)
            {
                return _S1857;
            }
            float3  throughput_8 = throughput_6 * make_float3 (geometry_density_0);
            float density_14 = density_11 * geometry_density_0;
            if(_S2152)
            {
                _S2190 = _S1862 == 1U;
            }
            else
            {
                _S2190 = false;
            }
            if(_S2190)
            {
                float3  _S2196 = pathColor(throughput_8 * emission_1, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S2196 / make_float3 (r_9->jac), density_14 / r_9->jac);
            }
            if(_S2152)
            {
                passes_0 = _S1862 == 0U;
            }
            else
            {
                passes_0 = false;
            }
            if(passes_0)
            {
                bool _S2197 = !nee_3;
                if(_S2197)
                {
                    passed_0 = true;
                }
                else
                {
                    float _S2198 = rgb_to_greyscale(light_4.radiance);
                    passed_0 = !(_S2198 > 0.0f);
                }
                if(passed_0)
                {
                    return _S1857;
                }
                float3  _S2199 = pathColor(throughput_8 * lit_0, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S2199 / make_float3 (r_9->jac), density_14 / r_9->jac);
            }
            if(_S2152)
            {
                viewed_1 = _S1862 == 4U;
            }
            else
            {
                viewed_1 = false;
            }
            if(viewed_1)
            {
                bool _S2200 = !nee_3;
                if(_S2200)
                {
                    return _S1857;
                }
                if(_S2090)
                {
                    Facets _S2201 = drawFacets((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_32, (&surface_11)->random_state);
                    facets_7 = _S2201;
                }
                if(_S2100)
                {
                    float _S2202 = _S2097.x;
                    float _S2203 = _S2097.y;
                    float _S2204 = environmentPdf_0(r_9->dir);
                    float3  _S2205 = closuresSky_0((&ray_3)->unit_direction, r_9->dir, (&surface_11)->smooth_n, (&surface_11)->geometry_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S2086, _S2088, _S2202, _S2203, is_inside_6, (&surface_11)->random_state, _S2204, b_8 + 1U);
                    float3  _S2206 = pathColor(throughput_8 * (_S2205 * r_9->radiance), spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2206 / make_float3 (r_9->jac), density_14 / r_9->jac);
                }
                bool _S2207 = (fcptWorldReadsPath());
                if(_S2207)
                {
                    float3  _S2208 = r_9->dir;
                    float _S2209 = environmentPdf_0(r_9->dir);
                    FKSurface _S2210 = surface_11;
                    BSDFMaterial _S2211 = material_32;
                    Facets _S2212 = facets_7;
                    FixedArray<float3 , 6>  terms_6;
                    FixedArray<float, 6>  pdfs_8;
                    float3  _S2213 = skyLobes_0((&ray_3)->unit_direction, _S2208, &_S2210, &_S2211, _S2097, is_inside_6, &_S2212, _S2209, _S2088, &terms_6, &pdfs_8);
                    uint _S2214 = b_8 + 1U;
                    FixedArray<float3 , 6>  _S2215 = terms_6;
                    FixedArray<float, 6>  _S2216 = pdfs_8;
                    float3  _S2217 = skyColor_0(_S2208, &_S2215, &_S2216, _S2214);
                    float3  _S2218 = pathColor(throughput_8 * (_S2217 * r_9->radiance), spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2218 / make_float3 (r_9->jac), density_14 / r_9->jac);
                }
                float _S2219 = environmentPdf_0(r_9->dir);
                FKSurface _S2220 = surface_11;
                BSDFMaterial _S2221 = material_32;
                Facets _S2222 = facets_7;
                FixedArray<float3 , 6>  terms_7;
                FixedArray<float, 6>  pdfs_9;
                float3  _S2223 = skyLobes_0((&ray_3)->unit_direction, r_9->dir, &_S2220, &_S2221, _S2097, is_inside_6, &_S2222, _S2219, _S2088, &terms_7, &pdfs_9);
                float3  _S2224 = pathColor(throughput_8 * _S2223 * r_9->radiance, spectral_weight_1, wavelength_15);
                return Shift_x24init_0(_S2224 / make_float3 (r_9->jac), density_14 / r_9->jac);
            }
            uint _S2225 = extractBits_0(_S1858, 21U, 1U);
            bool _S2226 = nee_3 != (_S2225 == 1U);
            if(_S2226)
            {
                return _S1857;
            }
            throughput_7 = throughput_8;
            density_13 = density_14;
        }
        else
        {
            if(replay_2)
            {
                _S2190 = _S2145;
            }
            else
            {
                _S2190 = false;
            }
            if(_S2190)
            {
                bool _S2227 = !scatter_2;
                if(_S2227)
                {
                    passes_0 = true;
                }
                else
                {
                    bool _S2228 = _S1861 != 1U;
                    if(_S2228)
                    {
                        passes_0 = _S1861 != 3U;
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
                bool _S2229 = _S1861 == 2U;
                if(_S2229)
                {
                    passed_0 = nee_3;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    passed_0 = !_S2063;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    passed_0 = _S1862 == 4U;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    if(_S2090)
                    {
                        return _S1857;
                    }
                    uint _S2230 = noiseAddress(_S1880, b_8);
                    FKRay _S2231 = ray_3;
                    FKSurface _S2232 = surface_11;
                    Facets _S2233 = facets_7;
                    ShadowContext _S2234 = context_5;
                    SkySample _S2235 = sampleSky_0(&_S2231, &_S2232, wavelength_15, _S2086, _S2088, _S2097, is_inside_6, _S2230, &_S2233, &_S2234);
                    float3  _S2236 = pathColor(throughput_6 * _S2235.color, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2236, 1.0f);
                }
                if(_S2229)
                {
                    passed_0 = nee_3;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    passed_0 = !_S2063;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    float _S2237 = rgb_to_greyscale(light_4.radiance);
                    bool _S2238 = !(_S2237 > 0.0f);
                    if(_S2238)
                    {
                        return _S1857;
                    }
                    float3  _S2239 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2239, 1.0f);
                }
                if(_S1867)
                {
                    passed_0 = _S1862 == 2U;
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
                    float3  _S2240 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2240, 1.0f);
                }
                if(_S1867)
                {
                    passed_0 = _S1862 == 1U;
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
                    passed_0 = !_S2063;
                }
                else
                {
                    passed_0 = false;
                }
                if(passed_0)
                {
                    float3  _S2241 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                    return Shift_x24init_0(_S2241, 1.0f);
                }
                return _S1857;
            }
            else
            {
                if(_S2116)
                {
                    viewed_1 = scatter_2;
                }
                else
                {
                    viewed_1 = false;
                }
                if(viewed_1)
                {
                    bool _S2242 = b_8 > 0U;
                    if(_S2242)
                    {
                        Reservoir candidate_5 = chain_1;
                        if(_S2131)
                        {
                            float3  _S2243 = safeDivide(throughput_6 * emission_1, chain_throughput_1);
                            (&candidate_5)->radiance = _S2243;
                        }
                        else
                        {
                            if(_S2063)
                            {
                                candidate_5 = here_0;
                            }
                        }
                        float3  _S2244 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                        Reservoir _S2245 = withEnd(candidate_5, 1U, b_8, _S2244, counts_7);
                        offer(sel_8, _S2245, _S2244 * make_float3 (scale_4) / make_float3 (density_11));
                    }
                    else
                    {
                        float3  _S2246 = pathColor(throughput_6 * emission_1, spectral_weight_1, wavelength_15);
                        float3  _S2247 = clampContribution(_S2246, sel_8->clamps.x / scale_4);
                        float3  _S2248 = sel_8->glow + _S2247;
                        sel_8->glow = _S2248;
                    }
                    if(nee_3)
                    {
                        float3  _S2249 = pathColor(throughput_6 * lit_0, spectral_weight_1, wavelength_15);
                        Reservoir candidate_6 = chain_1;
                        if(_S2131)
                        {
                            float3  _S2250 = safeDivide(_S2249, chain_throughput_1);
                            (&candidate_6)->radiance = _S2250;
                            bool _S2251 = blurs(_S1890, min_pdf_2);
                            uint _S2252 = suffixBounces(counts_7, (&chain_1)->bounces, false, _S2251);
                            (&candidate_6)->bounces = _S2252;
                        }
                        else
                        {
                            if(_S2063)
                            {
                                candidate_6 = here_0;
                                uint _S2253 = insertBits_0((&candidate_6)->path, 1U, 21U, 1U);
                                (&candidate_6)->path = _S2253;
                                (&candidate_6)->dir = light_4.dir;
                                (&candidate_6)->radiance = light_4.radiance;
                            }
                            else
                            {
                                uint _S2254 = insertBits_0(_S1882, b_8 + 1U, 5U, 5U);
                                uint _S2255 = insertBits_0(_S2254, 2U, 10U, 2U);
                                (&candidate_6)->path = _S2255;
                            }
                        }
                        Reservoir _S2256 = withEnd(candidate_6, 0U, b_8, _S2249, counts_7);
                        offer(sel_8, _S2256, _S2249 * make_float3 (scale_4) / make_float3 (density_11));
                    }
                    if(nee_3)
                    {
                        refracted_9 = !_S2090;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        bool _S2257 = environmentMapped_0();
                        _S2191 = _S2257;
                    }
                    else
                    {
                        _S2191 = false;
                    }
                    if(_S2191)
                    {
                        _S2192 = b_8 < last_b_0;
                    }
                    else
                    {
                        _S2192 = false;
                    }
                    if(_S2192)
                    {
                        uint _S2258 = noiseAddress(_S1880, b_8);
                        FKRay _S2259 = ray_3;
                        FKSurface _S2260 = surface_11;
                        Facets _S2261 = facets_7;
                        ShadowContext _S2262 = context_5;
                        SkySample _S2263 = sampleSky_0(&_S2259, &_S2260, wavelength_15, _S2086, _S2088, _S2097, is_inside_6, _S2258, &_S2261, &_S2262);
                        float3  _S2264 = pathColor(throughput_6 * _S2263.color, spectral_weight_1, wavelength_15);
                        Reservoir candidate_7 = chain_1;
                        if(_S2131)
                        {
                            float3  _S2265 = safeDivide(_S2264, chain_throughput_1);
                            (&candidate_7)->radiance = _S2265;
                            bool _S2266 = blurs(_S1890, min_pdf_2);
                            uint _S2267 = suffixBounces(counts_7, (&chain_1)->bounces, false, _S2266);
                            (&candidate_7)->bounces = _S2267;
                        }
                        else
                        {
                            if(_S2063)
                            {
                                candidate_7 = here_0;
                                uint _S2268 = insertBits_0((&candidate_7)->path, 1U, 21U, 1U);
                                (&candidate_7)->path = _S2268;
                                (&candidate_7)->dir = _S2263.dir;
                                (&candidate_7)->radiance = _S2263.radiance;
                            }
                            else
                            {
                                uint _S2269 = insertBits_0(_S1882, b_8 + 1U, 5U, 5U);
                                uint _S2270 = insertBits_0(_S2269, 2U, 10U, 2U);
                                (&candidate_7)->path = _S2270;
                            }
                        }
                        Reservoir _S2271 = withEnd(candidate_7, 4U, b_8, _S2264, counts_7);
                        offer(sel_8, _S2271, _S2264 * make_float3 (scale_4) / make_float3 (density_11));
                    }
                }
            }
            throughput_7 = throughput_6;
            density_13 = density_11;
        }
        if(scatter_2)
        {
            if(_S2102)
            {
                _S2190 = true;
            }
            else
            {
                _S2190 = _S2106;
            }
        }
        else
        {
            _S2190 = false;
        }
        uint counts_9;
        uint counts_10;
        bool wrong_side_0;
        bool _S2272;
        bool last_0;
        bool _S2273;
        bool _S2274;
        bool straight_0;
        bool _S2275;
        bool _S2276;
        bool _S2277;
        bool _S2278;
        bool _S2279;
        bool _S2280;
        bool _S2281;
        bool _S2282;
        bool _S2283;
        bool _S2284;
        bool _S2285;
        bool collides_1;
        bool _S2286;
        bool _S2287;
        bool _S2288;
        bool _S2289;
        bool diffused_1;
        bool _S2290;
        bool _S2291;
        bool _S2292;
        bool _S2293;
        bool _S2294;
        bool _S2295;
        bool _S2296;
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
        if(_S2190)
        {
            if(replay_2)
            {
                passes_0 = _S2145;
            }
            else
            {
                passes_0 = false;
            }
            uint _S2297 = extractBits_0(_S1858, 15U, 3U);
            uint _S2298 = extractBits_0(_S1858, 18U, 3U);
            uint _S2299 = _slang_select(_S2144, _S2298,_S2297);
            float3  _S2300 = r_9->dir;
            bool refracted_10 = _S2299 == 1U;
            SampleBSDF _S2301 = SampleBSDF_x24init_0(_S1856, _S1856, 0U, false, 0U, 0.0f);
            SampleBSDF lobe_6 = _S2301;
            if(_S2100)
            {
                viewed_1 = !_S2090;
            }
            else
            {
                viewed_1 = false;
            }
            Facets facets_8;
            BSDFMaterial material_33;
            if(viewed_1)
            {
                ClosurePick_0 _S2302 = closuresPick_0((&ray_3)->unit_direction, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S2086, (&surface_11)->random_state);
                bool _S2303 = (_S2302.total_4) > 0.0f;
                if(_S2303)
                {
                    material_33 = _S2302.material_26;
                    facets_8 = _S2302.facets_4;
                }
                else
                {
                    material_33 = material_32;
                    facets_8 = facets_7;
                }
                sky_pdf_3 = _S2302.total_4;
            }
            else
            {
                material_33 = material_32;
                sky_pdf_3 = 1.0f;
                facets_8 = facets_7;
            }
            if(passes_0)
            {
                uint _S2304 = extractBits_0(_S1858, 22U, 1U);
                bool _S2305 = is_inside_6 != (_S2304 == 1U);
                if(_S2305)
                {
                    return _S1857;
                }
                bool _S2306 = _S1861 == 1U;
                if(_S2306)
                {
                    float3  _S2307 = (fcptHitPosition((_S1869)));
                    throughput_9 = _S2307;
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
                    BSDFMaterial _S2308 = material_33;
                    bool _S2309 = isTranslucent_0(&_S2308);
                    if(_S2309)
                    {
                        refracted_9 = _S2299 == 0U;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        float3  _S2310 = (&surface_11)->smooth_n;
                        float3  _S2311 = throughput_9 - (&ray_3)->origin;
                        float3  _S2312 = _slang_select(_S2306, _S2311,_S2300);
                        _S2191 = (dot_0(_S2310, _S2312) * _S2064) < 0.0f;
                    }
                    else
                    {
                        _S2191 = false;
                    }
                    refracted_9 = _S2191;
                }
                if(_S2306)
                {
                    float3  _S2313 = (&ray_3)->origin;
                    float _S2314 = (&surface_11)->geometry_offset;
                    float3  _S2315 = (&surface_11)->smooth_n;
                    float3  _S2316 = - (&surface_11)->smooth_n;
                    bool _S2317 = is_inside_6 != refracted_9;
                    float3  _S2318 = _slang_select(_S2317, _S2316,_S2315);
                    float3  _S2319 = throughput_9 - (_S2313 + make_float3 (_S2314) * _S2318);
                    float3  _S2320 = ((((_S2319)) * make_float3(rnorm3df(((_S2319)).x, ((_S2319)).y, ((_S2319)).z))));
                    f_15 = _S2320;
                }
                else
                {
                    f_15 = _S2300;
                }
                bool _S2321 = !_S2090;
                if(_S2321)
                {
                    bool _S2322 = wrongSide_0(is_inside_6, refracted_9, f_15, (&surface_11)->geometry_n);
                    _S2191 = _S2322;
                }
                else
                {
                    _S2191 = false;
                }
                if(_S2191)
                {
                    return _S1857;
                }
                float3  _S2323 = throughput_9;
                throughput_9 = f_15;
                counts_9 = _S2299;
                wrong_side_0 = false;
                f_15 = _S2323;
            }
            else
            {
                bool _S2324 = !_S2144;
                if(_S2324)
                {
                    if(_S2100)
                    {
                        refracted_9 = !_S2090;
                    }
                    else
                    {
                        refracted_9 = false;
                    }
                    if(refracted_9)
                    {
                        _S2191 = !(sky_pdf_3 > 0.0f);
                    }
                    else
                    {
                        _S2191 = false;
                    }
                    if(_S2191)
                    {
                        if(replay_2)
                        {
                            return _S1857;
                        }
                        break;
                    }
                    SampleBSDF bsdf_sampled_0;
                    if(_S2090)
                    {
                        SampleBSDF _S2325 = (fcptSampleHair(((&surface_11)->hair), (material_33.albedo), (material_33.specular_tint), ((&ray_3)->unit_direction), ((&surface_11)->random_state)));
                        bsdf_sampled_0 = _S2325;
                    }
                    else
                    {
                        SampleBSDF _S2326 = sampleBSDF((&ray_3)->unit_direction, (&surface_11)->smooth_n, material_33, _S2097.x, _S2097.y, facets_8, (&surface_11)->random_state, _S2161);
                        bsdf_sampled_0 = _S2326;
                    }
                    if(_S2090)
                    {
                        _S2192 = !(((&bsdf_sampled_0)->pdf) > 0.0f);
                    }
                    else
                    {
                        _S2192 = false;
                    }
                    if(_S2192)
                    {
                        if(replay_2)
                        {
                            return _S1857;
                        }
                        break;
                    }
                    bool _S2327 = !_S2090;
                    if(_S2327)
                    {
                        bool _S2328 = wrongSide_0(is_inside_6, (&bsdf_sampled_0)->refracted, (&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n);
                        wrong_side_0 = _S2328;
                    }
                    else
                    {
                        wrong_side_0 = false;
                    }
                    if(wrong_side_0)
                    {
                        _S2272 = (material_33.transmission) > 0.0f;
                    }
                    else
                    {
                        _S2272 = false;
                    }
                    if(_S2272)
                    {
                        last_0 = (material_33.roughness) > 0.0f;
                    }
                    else
                    {
                        last_0 = false;
                    }
                    if(last_0)
                    {
                        float _S2329 = _S2097.x;
                        float _S2330 = _S2097.y;
                        Facets _S2331 = drawFacets((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_33, (&bsdf_sampled_0)->random_state);
                        SampleBSDF _S2332 = sampleBSDF((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n, material_33, _S2329, _S2330, _S2331, (&bsdf_sampled_0)->random_state, _S2161);
                        (&bsdf_sampled_0)->unit_direction = _S2332.unit_direction;
                        (&bsdf_sampled_0)->refracted = _S2332.refracted;
                        (&bsdf_sampled_0)->throughput = _S2332.throughput;
                        (&bsdf_sampled_0)->lobe = _S2332.lobe;
                    }
                    else
                    {
                        if(wrong_side_0)
                        {
                            float3  _S2333 = (&bsdf_sampled_0)->unit_direction - make_float3 (2.0f * dot_0((&bsdf_sampled_0)->unit_direction, (&surface_11)->geometry_n)) * (&surface_11)->geometry_n;
                            (&bsdf_sampled_0)->unit_direction = _S2333;
                        }
                    }
                    if(_S2100)
                    {
                        _S2273 = _S2327;
                    }
                    else
                    {
                        _S2273 = false;
                    }
                    if(_S2273)
                    {
                        float3  _S2334 = (&bsdf_sampled_0)->throughput * make_float3 (sky_pdf_3);
                        (&bsdf_sampled_0)->throughput = _S2334;
                    }
                    uint _S2335 = (&bsdf_sampled_0)->lobe;
                    float3  _S2336 = (&bsdf_sampled_0)->unit_direction;
                    bool _S2337 = (&bsdf_sampled_0)->refracted;
                    lobe_6 = bsdf_sampled_0;
                    float _S2338 = (&bsdf_sampled_0)->pdf;
                    float _S2339 = _slang_select(wrong_side_0, 0.0f,_S2338);
                    (&lobe_6)->pdf = _S2339;
                    throughput_9 = _S2336;
                    counts_9 = _S2335;
                    refracted_9 = _S2337;
                }
                else
                {
                    throughput_9 = _S2300;
                    counts_9 = _S2299;
                    wrong_side_0 = false;
                    refracted_9 = refracted_10;
                }
                f_15 = reconnection_0;
            }
            if(passes_0)
            {
                _S2191 = true;
            }
            else
            {
                _S2191 = _S2144;
            }
            float3  chain_throughput_2;
            if(_S2191)
            {
                if(_S2090)
                {
                    SampleBSDF _S2340 = (fcptConnectHair(((&surface_11)->hair), (material_33.albedo), (material_33.specular_tint), ((&ray_3)->unit_direction), (throughput_9)));
                    lobe_6 = _S2340;
                }
                else
                {
                    bool _S2341 = !_S2100;
                    if(_S2341)
                    {
                        _S2192 = true;
                    }
                    else
                    {
                        _S2192 = sky_pdf_3 > 0.0f;
                    }
                    if(_S2192)
                    {
                        float3  _S2342 = (&ray_3)->unit_direction;
                        float3  _S2343 = negate_0(_S2342);
                        float _S2344 = sign_0(_S2064);
                        float3  _S2345 = (&surface_11)->smooth_n * make_float3 (_S2344);
                        float _S2346 = dot_0(_S2345, throughput_9);
                        float _S2347 = material_33.roughness;
                        float _S2348 = _S2347 * _S2347;
                        AnisotropicFrame _S2349 = anisotropicFrame(material_33, _S2345);
                        SheenProfile _S2350 = sheenProfile(_S2343, _S2345, material_33);
                        CoatFrame _S2351 = coatFrame(material_33, _S2345);
                        float3  _S2352 = coatSeries(_S2351, material_33);
                        float3  _S2353 = reflectedHalf(_S2342, throughput_9);
                        bool _S2354 = counts_9 == 1U;
                        if(_S2354)
                        {
                            float3  _S2355 = refractedHalf(_S2342, throughput_9, (&surface_11)->smooth_n, _S2097.x, _S2097.y);
                            throughput_10 = _S2355;
                        }
                        else
                        {
                            throughput_10 = _S2353;
                        }
                        Facets _S2356 = facets_8;
                        float3  _S2357 = facets_8.coat_h;
                        bool _S2358 = (dot_0(_S2357, _S2357)) > 0.0f;
                        float3  _S2359 = _slang_select(_S2358, _S2353,_S1856);
                        float _S2360 = _S2097.x;
                        float _S2361 = _S2097.y;
                        Weights _S2362 = lobeWeights(_S2342, _S2343, _S2345, facets_8.h, _S2356.coat_h, throughput_10, _S2359, _S2349, _S2350, _S2351, _S2352, material_33, _S2360, _S2361);
                        switch(counts_9)
                        {
                        case 0U:
                            {
                                float _S2363 = diffusePDF(_S2346, (F32_abs((_S2064))), material_33, _S2362);
                                float3  _S2364 = diffuseBSDF(throughput_9, _S2345, material_33, _S2362);
                                spread_4 = _S2363;
                                throughput_11 = _S2364;
                                break;
                            }
                        case 1U:
                            {
                                float _S2365 = dot_0(throughput_9, throughput_10);
                                float _S2366 = vndfPDF(_S2343, throughput_10, _S2345, (F32_abs((_S2064))), _S2348, _S2349, _S2362.v_dot_h);
                                float _S2367 = refractPDF(_S2365, _S2366, _S2362, _S2360, _S2361);
                                float _S2368 = maskingG1(throughput_9, _S2345, -1.0f, _S2348, _S2349);
                                float3  _S2369 = refractBSDF(_S2368, material_33, _S2362);
                                spread_4 = _S2367;
                                throughput_11 = _S2369;
                                break;
                            }
                        case 4U:
                            {
                                float _S2370 = sheenVelvetPDF(_S2346, (F32_abs((_S2064))), _S2362);
                                float3  _S2371 = sheenVelvetBSDF(throughput_9, _S2343, _S2353, _S2345, material_33, _S2362);
                                spread_4 = _S2370;
                                throughput_11 = _S2371;
                                break;
                            }
                        case 5U:
                            {
                                float _S2372 = coatPDF(_S2343, _S2359, _S2351, _S2362);
                                float3  _S2373 = coatBSDF(_S2362);
                                spread_4 = _S2372;
                                throughput_11 = _S2373;
                                break;
                            }
                        case 6U:
                            {
                                ToonProfile _S2374 = toonProfile(_S2343, _S2345, material_33);
                                float _S2375 = toonPDF(throughput_9, _S2345, _S2374, _S2362);
                                float3  _S2376 = toonBSDF(throughput_9, _S2345, _S2374, _S2362);
                                spread_4 = _S2375;
                                throughput_11 = _S2376;
                                break;
                            }
                        default:
                            {
                                float _S2377 = vndfPDF(_S2343, throughput_10, _S2345, (F32_abs((_S2064))), _S2348, _S2349, _S2362.v_dot_h);
                                float _S2378 = reflectPDF(_S2377, _S2362);
                                float _S2379 = maskingG1(throughput_9, _S2345, 1.0f, _S2348, _S2349);
                                float3  _S2380 = reflectBSDF(_S2379, _S2362);
                                spread_4 = _S2378;
                                throughput_11 = _S2380;
                                break;
                            }
                        }
                        bool _S2381 = spread_4 > 0.0f;
                        if(_S2381)
                        {
                            if(_S2100)
                            {
                                float3  lobe_throughput_0 = throughput_11 * make_float3 (sky_pdf_3);
                                chain_throughput_2 = lobe_throughput_0;
                            }
                            else
                            {
                                chain_throughput_2 = throughput_11;
                            }
                            SampleBSDF _S2382 = SampleBSDF_x24init_0(throughput_9, chain_throughput_2, (&surface_11)->random_state, _S2354, counts_9, spread_4);
                            lobe_6 = _S2382;
                        }
                    }
                }
            }
            bool _S2383 = counts_9 == 0U;
            if(_S2383)
            {
                _S2192 = true;
            }
            else
            {
                _S2192 = counts_9 == 4U;
            }
            if(_S2192)
            {
                _S2272 = true;
            }
            else
            {
                _S2272 = counts_9 == 6U;
            }
            BSDFMaterial _S2384 = material_33;
            BSDFMaterial _S2385 = material_33;
            bool _S2386 = counts_9 == 5U;
            float _S2387 = _slang_select(_S2386, _S2385.coat_roughness,_S2384.roughness);
            bool _S2388 = !_S2090;
            if(_S2388)
            {
                last_0 = !_S2272;
            }
            else
            {
                last_0 = false;
            }
            if(last_0)
            {
                bool _S2389 = _S2387 == 0.0f;
                if(_S2389)
                {
                    _S2273 = true;
                }
                else
                {
                    bool _S2390 = counts_9 == 1U;
                    if(_S2390)
                    {
                        _S2273 = (_S2097.x) == (_S2097.y);
                    }
                    else
                    {
                        _S2273 = false;
                    }
                }
            }
            else
            {
                _S2273 = false;
            }
            if(_S2388)
            {
                _S2274 = counts_9 == 1U;
            }
            else
            {
                _S2274 = false;
            }
            if(_S2274)
            {
                straight_0 = (material_33.ior) == 1.0f;
            }
            else
            {
                straight_0 = false;
            }
            if(viewed_0)
            {
                _S2275 = _S2388;
            }
            else
            {
                _S2275 = false;
            }
            if(_S2275)
            {
                _S2276 = counts_9 == 1U;
            }
            else
            {
                _S2276 = false;
            }
            if(_S2276)
            {
                _S2277 = (_S2097.x) == (_S2097.y);
            }
            else
            {
                _S2277 = false;
            }
            if(_S2104)
            {
                _S2278 = !straight_0;
            }
            else
            {
                _S2278 = false;
            }
            if(_S2278)
            {
                _S2279 = true;
            }
            else
            {
                if(_S2388)
                {
                    uint _S2391 = droppedLobes(_S2088, material_33);
                    _S2279 = ((_S2391 >> counts_9) & 1U) == 1U;
                }
                else
                {
                    _S2279 = false;
                }
            }
            if(_S2279)
            {
                if(replay_2)
                {
                    return _S1857;
                }
                break;
            }
            BSDFMaterial _S2392 = material_33;
            bool _S2393 = isTranslucent_0(&_S2392);
            if(_S2393)
            {
                _S2280 = _S2383;
            }
            else
            {
                _S2280 = false;
            }
            if(_S2280)
            {
                _S2281 = (dot_0(throughput_9, (&surface_11)->geometry_n)) < 0.0f;
            }
            else
            {
                _S2281 = false;
            }
            bool _S2394 = ((&lobe_6)->pdf) > 0.0f;
            if(_S2394)
            {
                if(_S2272)
                {
                    _S2282 = true;
                }
                else
                {
                    _S2282 = ((&lobe_6)->pdf * (&prev_1)->cos / ((&hit_4)->distance * (&hit_4)->distance) * threshold_0) <= 1.0f;
                }
            }
            else
            {
                _S2282 = false;
            }
            bool _S2395 = ((&lobe_6)->pdf) > 0.0f;
            if(_S2395)
            {
                if(_S2272)
                {
                    _S2283 = true;
                }
                else
                {
                    _S2283 = _S2387 >= 0.20000000298023224f;
                }
            }
            else
            {
                _S2283 = false;
            }
            bool _S2396 = _S1862 == 1U;
            if(_S2396)
            {
                _S2284 = true;
            }
            else
            {
                _S2284 = _S1862 == 2U;
            }
            bool _S2397 = environmentMapped_0();
            if(nee_3)
            {
                _S2285 = !_S2273;
            }
            else
            {
                _S2285 = false;
            }
            if(_S2285)
            {
                collides_1 = !wrong_side_0;
            }
            else
            {
                collides_1 = false;
            }
            if(collides_1)
            {
                _S2286 = ((&lobe_6)->pdf) > 0.0f;
            }
            else
            {
                _S2286 = false;
            }
            if(_S2286)
            {
                if(_S2144)
                {
                    _S2287 = _S2282;
                }
                else
                {
                    _S2287 = false;
                }
                if(_S2287)
                {
                    if(_S2284)
                    {
                        _S2288 = true;
                    }
                    else
                    {
                        if(_S2152)
                        {
                            _S2288 = _S1864;
                        }
                        else
                        {
                            _S2288 = false;
                        }
                        if(_S2288)
                        {
                            _S2289 = _S2397;
                        }
                        else
                        {
                            _S2289 = false;
                        }
                        _S2288 = _S2289;
                    }
                }
                else
                {
                    _S2288 = false;
                }
                if(_S2288)
                {
                    _S2289 = true;
                }
                else
                {
                    bool _S2398 = !_S2144;
                    if(_S2398)
                    {
                        _S2289 = b_8 < last_b_0;
                    }
                    else
                    {
                        _S2289 = false;
                    }
                    if(_S2289)
                    {
                        bool _S2399 = !passes_0;
                        if(_S2399)
                        {
                            diffused_1 = true;
                        }
                        else
                        {
                            if(_S2283)
                            {
                                if(_S2284)
                                {
                                    diffused_1 = true;
                                }
                                else
                                {
                                    bool _S2400 = _S1861 == 3U;
                                    if(_S2400)
                                    {
                                        diffused_1 = _S2397;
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
                    _S2289 = diffused_1;
                }
                _S2287 = _S2289;
            }
            else
            {
                _S2287 = false;
            }
            float _S2401 = (&lobe_6)->pdf;
            if(_S2100)
            {
                _S2288 = _S2388;
            }
            else
            {
                _S2288 = false;
            }
            if(_S2288)
            {
                if(_S2287)
                {
                    _S2289 = true;
                }
                else
                {
                    _S2289 = _S1890 < 4.294967296e+09f;
                }
            }
            else
            {
                _S2289 = false;
            }
            if(_S2289)
            {
                if(refracted_9)
                {
                    diffused_1 = true;
                }
                else
                {
                    BSDFMaterial _S2402 = material_33;
                    bool _S2403 = isTranslucent_0(&_S2402);
                    if(_S2403)
                    {
                        diffused_1 = _S2383;
                    }
                    else
                    {
                        diffused_1 = false;
                    }
                    if(diffused_1)
                    {
                        _S2290 = (dot_0((&surface_11)->smooth_n, throughput_9) * _S2064) < 0.0f;
                    }
                    else
                    {
                        _S2290 = false;
                    }
                    diffused_1 = _S2290;
                }
                float _S2404 = closuresDensity_0((&ray_3)->unit_direction, throughput_9, (&surface_11)->smooth_n, (&surface_11)->closure_offset, (&surface_11)->closure_count, wavelength_15, _S2086, _S2097.x, _S2097.y, diffused_1, (&surface_11)->random_state);
                spread_4 = _S2404;
            }
            else
            {
                spread_4 = _S2401;
            }
            if(nee_3)
            {
                diffused_1 = !_S2273;
            }
            else
            {
                diffused_1 = false;
            }
            if(diffused_1)
            {
                _S2290 = !wrong_side_0;
            }
            else
            {
                _S2290 = false;
            }
            if(_S2290)
            {
                float3  _S2405 = (&surface_11)->smooth_n;
                float3  _S2406 = - (&surface_11)->smooth_n;
                float3  _S2407 = _slang_select(_S2281, _S2406,_S2405);
                float3  _S2408 = (&ray_3)->origin;
                float3  _S2409 = (&surface_11)->smooth_n;
                float3  _S2410 = _slang_select(_S2094, _S1856,_S2409);
                NEEVertex _S2411 = NEEVertex_x24init_0(false, spread_4, _S2408, _S2410, (&ray_3)->origin + make_float3 ((&surface_11)->geometry_offset) * _S2407);
                nee_vertex_1 = _S2411;
            }
            else
            {
                if(_S2090)
                {
                    _S2291 = true;
                }
                else
                {
                    _S2291 = counts_9 != 1U;
                }
                if(_S2291)
                {
                    _S2292 = true;
                }
                else
                {
                    _S2292 = (_S2097.x) != (_S2097.y);
                }
                if(_S2292)
                {
                    (&nee_vertex_1)->none = true;
                }
            }
            if(_S2144)
            {
                bool _S2412 = !_S2282;
                if(_S2412)
                {
                    return _S1857;
                }
                bool _S2413 = _S1862 != 1U;
                if(_S2413)
                {
                    _S2291 = _S1862 != 2U;
                }
                else
                {
                    _S2291 = false;
                }
                if(_S2291)
                {
                    if(_S2152)
                    {
                        passed_0 = _S1864;
                    }
                    else
                    {
                        passed_0 = false;
                    }
                    if(passed_0)
                    {
                        float _S2414 = _slang_select(nee_3, spread_4,0.0f);
                        float _S2415 = escapeWeight_0(_S2414, _S2300);
                        density_15 = _S2415;
                    }
                    else
                    {
                        density_15 = 1.0f;
                    }
                    bool _S2416 = _S1860 < _S1859;
                    if(_S2416)
                    {
                        bool _S2417 = suffixWithin(counts_7, r_9->bounces, limits_2);
                        passed_0 = !_S2417;
                    }
                    else
                    {
                        passed_0 = false;
                    }
                    if(passed_0)
                    {
                        return _S1857;
                    }
                    bool _S2418 = blurs(_S1890, (F32_min((min_pdf_2), (spread_4))));
                    if(_S2416)
                    {
                        if(_S2418)
                        {
                            passed_0 = true;
                        }
                        else
                        {
                            uint _S2419 = extractBits_0(r_9->bounces, 31U, 1U);
                            passed_0 = _S2419 == 1U;
                        }
                    }
                    else
                    {
                        passed_0 = false;
                    }
                    if(passed_0)
                    {
                        return _S1857;
                    }
                    return Shift_x24init_0(throughput_7 * ((&lobe_6)->throughput * make_float3 ((&lobe_6)->pdf)) * r_9->radiance * make_float3 (density_15) / make_float3 (r_9->jac), density_13 * (&lobe_6)->pdf / r_9->jac);
                }
                float3  _S2420 = throughput_7 * make_float3 ((&lobe_6)->pdf);
                float _S2421 = density_13 * (&lobe_6)->pdf;
                throughput_10 = _S2420;
                density_15 = _S2421;
            }
            else
            {
                throughput_10 = throughput_7;
                density_15 = density_13;
            }
            uint _S2422 = (fcptLayers((hit_4)));
            bool _S2423 = _S2422 > 1U;
            if(_S2423)
            {
                _S2291 = (counts_9 == 1U) != passed_0;
            }
            else
            {
                _S2291 = false;
            }
            if(passes_0)
            {
                _S2292 = _S2291;
            }
            else
            {
                _S2292 = false;
            }
            if(_S2292)
            {
                return _S1857;
            }
            if(replay_2)
            {
                _S2293 = b_8 <= _S1868;
            }
            else
            {
                _S2293 = false;
            }
            if(_S2293)
            {
                _S2294 = _S2063;
            }
            else
            {
                _S2294 = false;
            }
            if(_S2294)
            {
                _S2295 = _S2282;
            }
            else
            {
                _S2295 = false;
            }
            if(_S2295)
            {
                _S2296 = true;
            }
            else
            {
                if(passes_0)
                {
                    _S2296 = !_S2283;
                }
                else
                {
                    _S2296 = false;
                }
            }
            if(_S2296)
            {
                return _S1857;
            }
            if(passes_0)
            {
                float3  _S2424 = throughput_10 * ((&lobe_6)->throughput * make_float3 ((&lobe_6)->pdf));
                float _S2425 = (&lobe_6)->pdf;
                throughput_11 = _S2424;
                density_16 = _S2425;
            }
            else
            {
                float3  _S2426 = throughput_10 * max_0((&lobe_6)->throughput, _S1856);
                throughput_11 = _S2426;
                density_16 = density_15;
            }
            bool _S2427;
            if(_S2116)
            {
                _S2427 = !_S2131;
            }
            else
            {
                _S2427 = false;
            }
            bool _S2428;
            if(_S2427)
            {
                _S2428 = _S2063;
            }
            else
            {
                _S2428 = false;
            }
            bool _S2429;
            if(_S2428)
            {
                _S2429 = _S2282;
            }
            else
            {
                _S2429 = false;
            }
            if(_S2429)
            {
                chain_1 = here_0;
                uint _S2430 = insertBits_0((&chain_1)->path, counts_9, 18U, 3U);
                uint _S2431 = _slang_select(nee_3, 1U,0U);
                uint _S2432 = insertBits_0(_S2430, _S2431, 21U, 1U);
                (&chain_1)->path = _S2432;
                float _S2433 = (&chain_1)->jac * (&lobe_6)->pdf;
                (&chain_1)->jac = _S2433;
                (&chain_1)->dir = throughput_9;
                uint _S2434 = counts_7 & 3749574623U;
                (&chain_1)->bounces = _S2434;
                chain_throughput_2 = throughput_11;
            }
            else
            {
                chain_throughput_2 = chain_throughput_1;
            }
            Vertex _S2435 = Vertex_x24init_0(_S2283, counts_9, (&lobe_6)->pdf, (F32_abs((dot_0((&surface_11)->geometry_n, throughput_9)))), is_inside_6);
            prev_1 = _S2435;
            bool _S2436 = !_S2273;
            bool _S2437;
            if(_S2436)
            {
                _S2437 = !straight_0;
            }
            else
            {
                _S2437 = false;
            }
            bool _S2438;
            if(_S2437)
            {
                _S2438 = !_S2291;
            }
            else
            {
                _S2438 = false;
            }
            if(_S2438)
            {
                float _S2439 = (F32_min((min_pdf_2), (spread_4)));
                min_pdf_4 = _S2439;
            }
            else
            {
                min_pdf_4 = min_pdf_2;
            }
            bool _S2440 = !straight_0;
            bool _S2441;
            if(_S2440)
            {
                _S2441 = !_S2291;
            }
            else
            {
                _S2441 = false;
            }
            if(_S2441)
            {
                uint _S2442 = bounceKind(counts_9, _S2281);
                uint _S2443 = taken(counts_7, _S2442);
                counts_10 = _S2443;
                diffused_2 = _S2272;
            }
            else
            {
                counts_10 = counts_7;
                diffused_2 = diffused_0;
            }
            bool _S2444 = counts_9 == 1U;
            bool _S2445;
            if(_S2444)
            {
                _S2445 = (_S2097.x) == (_S2097.y);
            }
            else
            {
                _S2445 = false;
            }
            float sky_pdf_4 = _slang_select(_S2445, sky_pdf_1,spread_4);
            float _S2446 = _slang_select(_S2090, 0.0f,sky_pdf_4);
            float _S2447 = (F32_min((2.0f * (F32_sqrt((1.0f / (3.14159274101257324f * (&lobe_6)->pdf))))), (3.14159274101257324f)));
            float _S2448 = _slang_select(_S2436, _S2447,0.0f);
            float _S2449 = spread_1 + _S2448;
            bool _S2450;
            if(refracted_9)
            {
                _S2450 = !_S2281;
            }
            else
            {
                _S2450 = false;
            }
            bool is_inside_7;
            if(_S2450)
            {
                bool _S2451 = !is_inside_6;
                is_inside_7 = _S2451;
            }
            else
            {
                is_inside_7 = is_inside_6;
            }
            FKSurface _S2452 = surface_11;
            bool _S2453 = boundsVolume_0(&_S2452);
            bool _S2454;
            if(_S2453)
            {
                _S2454 = !_S2291;
            }
            else
            {
                _S2454 = false;
            }
            if(_S2454)
            {
                FKSurface faced_2 = surface_11;
                float3  _S2455 = (&surface_11)->geometry_n;
                float3  _S2456 = - (&surface_11)->geometry_n;
                float3  _S2457 = _slang_select(turned_1, _S2456,_S2455);
                (&faced_2)->geometry_n = _S2457;
                FKMedium _S2458 = Medium_x24init_0(scatter_in_0, extinction_in_0, g_in_0);
                FKMedium _S2459 = (fcptOutsideMedium((hit_4)));
                FKSurface _S2460 = faced_2;
                FKMedium _S2461 = _S2458;
                FKMedium _S2462 = _S2459;
                MediumSides _S2463 = mediumSides_0(&_S2460, &_S2461, filling_2, (&ray_3)->unit_direction, &_S2462);
                bool _S2464 = ((dot_0(throughput_9, (&surface_11)->geometry_n)) > 0.0f) == ((dot_0((&surface_11)->geometry_n, (&faced_2)->geometry_n)) > 0.0f);
                float3  _S2465 = _slang_select(_S2464, _S2463.front.scatter,_S2463.behind.scatter);
                scatter_in_0 = _S2465;
                float3  _S2466 = scatter_in_0;
                float _S2467 = upsample(scatter_in_0, wavelength_15);
                float3  _S2468 = make_float3 (_S2467);
                float3  _S2469 = _slang_select(_S2139, _S2468,_S2466);
                scatter_in_0 = _S2469;
                float3  _S2470 = _slang_select(_S2464, _S2463.front.extinction,_S2463.behind.extinction);
                extinction_in_0 = _S2470;
                float3  _S2471 = extinction_in_0;
                float _S2472 = upsample(extinction_in_0, wavelength_15);
                float3  _S2473 = make_float3 (_S2472);
                float3  _S2474 = _slang_select(_S2139, _S2473,_S2471);
                extinction_in_0 = _S2474;
                float _S2475 = _slang_select(_S2464, _S2463.front.g,_S2463.behind.g);
                g_in_0 = _S2475;
                uint _S2476 = _S2463.fillings.x;
                uint _S2477 = _S2463.fillings.y;
                uint _S2478 = _slang_select(_S2464, _S2477,_S2476);
                bool _S2479 = (fcptVaryingUsed());
                uint _S2480 = _slang_select(_S2479, _S2478,4294967295U);
                filling_2 = _S2480;
            }
            (&ray_3)->unit_direction = throughput_9;
            bool _S2481 = !_S2291;
            if(_S2481)
            {
                float _S2482 = (&surface_11)->geometry_offset;
                float _S2483 = _slang_select(straight_0, 0.0f,_S2482);
                float3  _S2484 = (&surface_11)->smooth_n;
                float3  _S2485 = - (&surface_11)->smooth_n;
                bool _S2486 = is_inside_7 != _S2281;
                float3  _S2487 = _slang_select(_S2486, _S2485,_S2484);
                float3  _S2488 = (&ray_3)->origin + make_float3 (_S2483) * _S2487;
                (&ray_3)->origin = _S2488;
            }
            passes_0 = _S2291;
            throughput_10 = throughput_11;
            chain_throughput_1 = chain_throughput_2;
            density_15 = density_16;
            viewed_1 = _S2277;
            sky_pdf_3 = _S2446;
            spread_4 = _S2449;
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
        bool _S2489 = !scatter_2;
        if(_S2489)
        {
            refracted_9 = true;
        }
        else
        {
            refracted_9 = straight_0;
        }
        if(refracted_9)
        {
            _S2191 = true;
        }
        else
        {
            _S2191 = passes_0;
        }
        if(_S2191)
        {
            _S2192 = last_b_0 < 30U;
        }
        else
        {
            _S2192 = false;
        }
        if(_S2192)
        {
            uint last_b_1 = last_b_0 + 1U;
            last_b_0 = last_b_1;
        }
        if(_S2489)
        {
            wrong_side_0 = true;
        }
        else
        {
            wrong_side_0 = straight_0;
        }
        if(wrong_side_0)
        {
            uint _S2490 = counted(counts_10, 24U);
            counts_9 = _S2490;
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
        bool _S2491 = b_8 >= last_b_0;
        if(_S2491)
        {
            if(nee_3)
            {
                _S2272 = true;
            }
            else
            {
                _S2272 = _S2489;
            }
        }
        else
        {
            _S2272 = false;
        }
        if(_S2104)
        {
            bool _S2492 = !_S2106;
            last_0 = _S2492;
        }
        else
        {
            last_0 = _S2272;
        }
        if(replay_2)
        {
            _S2273 = last_0;
        }
        else
        {
            _S2273 = false;
        }
        if(_S2273)
        {
            return _S1857;
        }
        if(_S2116)
        {
            if(collides_0)
            {
                float3  _S2493 = pathColor(throughput_10 * emission_1, spectral_weight_1, wavelength_15);
                Reservoir candidate_8 = chain_1;
                uint _S2494 = extractBits_0((&chain_1)->path, 10U, 2U);
                bool _S2495 = _S2494 == 1U;
                if(_S2495)
                {
                    float3  _S2496 = safeDivide(_S2493, chain_throughput_1);
                    (&candidate_8)->radiance = _S2496;
                }
                Reservoir _S2497 = withEnd(candidate_8, 2U, b_8, _S2493, counts_9);
                offer(sel_8, _S2497, _S2493 * make_float3 (scale_4) / make_float3 (density_15));
            }
            if(collides_0)
            {
                _S2274 = true;
            }
            else
            {
                _S2274 = scatter_2;
            }
            if(_S2274)
            {
                float _S2498 = survivalProbability(abs_0(throughput_10), density_15);
                density_16 = _S2498;
            }
            else
            {
                density_16 = 1.0f;
            }
            if(last_0)
            {
                _S2275 = true;
            }
            else
            {
                bool _S2499 = density_16 < 1.0f;
                if(_S2499)
                {
                    uint _S2500 = noiseAddress(_S1880, b_8);
                    Random _S2501 = draw(_S2500, 8U);
                    _S2275 = density_16 < (_S2501.value);
                }
                else
                {
                    _S2275 = false;
                }
            }
            if(_S2275)
            {
                break;
            }
            float _S2502 = density_15 * density_16;
            density_16 = _S2502;
        }
        else
        {
            density_16 = density_15;
        }
        uint _S2503 = layer_1 ^ 1U;
        uint _S2504 = _slang_select(passes_0, _S2503,0U);
        uint b_11;
        if(passes_0)
        {
            (&prev_1)->rough = false;
            (&hit_4)->distance = 0.0f;
            b_11 = b_8;
            viewed_0 = viewed_1;
            throughput_3 = throughput_10;
            min_pdf_2 = min_pdf_4;
            diffused_1 = diffused_2;
            counts_7 = counts_9;
            density_11 = density_16;
            sky_pdf_1 = sky_pdf_3;
            spread_1 = spread_4;
            uint _S2505 = b_11 + 1U;
            raster_1 = _S2016;
            b_8 = _S2505;
            layer_1 = _S2504;
            passed_0 = passes_0;
            diffused_0 = diffused_1;
            continue;
        }
        if(straight_0)
        {
            _S2274 = true;
        }
        else
        {
            _S2274 = _S2090;
        }
        if(_S2274)
        {
            _S2275 = true;
        }
        else
        {
            _S2275 = collides_0;
        }
        bool _S2506 = !_S2275;
        if(_S2506)
        {
            hit_4 = _S2162;
        }
        FKRay _S2507 = ray_3;
        float _S2508 = distance_1(reconnection_0, (&ray_3)->origin) * 1.0010000467300415f;
        if(replay_2)
        {
            _S2276 = _S2145;
        }
        else
        {
            _S2276 = false;
        }
        if(_S2276)
        {
            _S2277 = _S1861 == 1U;
        }
        else
        {
            _S2277 = false;
        }
        float _S2509 = _slang_select(_S2277, _S2508,4.294967296e+09f);
        FKHit _S2510 = (fcptTraverseInstanceBVH((_S2507), (_S2031), (_S2509), (!_S2090), (hit_4), (viewed_1)));
        hit_4 = _S2510;
        if(replay_2)
        {
            _S2278 = _S2145;
        }
        else
        {
            _S2278 = false;
        }
        if(_S2278)
        {
            _S2279 = _S1861 == 1U;
        }
        else
        {
            _S2279 = false;
        }
        if(_S2279)
        {
            _S2280 = ((&hit_4)->instance_index) == (_S1869.instance_index);
        }
        else
        {
            _S2280 = false;
        }
        if(_S2280)
        {
            _S2281 = ((&hit_4)->triangle_index) == (_S1869.triangle_index);
        }
        else
        {
            _S2281 = false;
        }
        if(_S2281)
        {
            (&hit_4)->uv = _S1869.uv;
            float _S2511 = distance_1(reconnection_0, (&ray_3)->origin);
            (&hit_4)->distance = _S2511;
        }
        if(replay_2)
        {
            _S2282 = _S2145;
        }
        else
        {
            _S2282 = false;
        }
        if(_S2282)
        {
            _S2283 = _S1861 == 3U;
        }
        else
        {
            _S2283 = false;
        }
        if(_S2283)
        {
            _S2284 = ((&hit_4)->instance_index) != 4294967295U;
        }
        else
        {
            _S2284 = false;
        }
        if(_S2284)
        {
            return _S1857;
        }
        Reservoir _S2512 = chain_1;
        uint _S2513 = filling_2;
        for(;;)
        {
            bool _S2514 = (fcptVaryingUsed());
            if(_S2514)
            {
                _S2285 = _S2513 != 4294967295U;
            }
            else
            {
                _S2285 = false;
            }
            if(_S2285)
            {
                float _S2515 = (fcptMajorant((_S2513)));
                bool _S2516 = _S2515 > 0.0f;
                collides_1 = _S2516;
            }
            else
            {
                bool _S2517 = any_1(scatter_in_0 > make_float3 (0.0f));
                collides_1 = _S2517;
            }
            if(replay_2)
            {
                _S2286 = _S2145;
            }
            else
            {
                _S2286 = false;
            }
            if(_S2286)
            {
                _S2287 = _S1861 == 1U;
            }
            else
            {
                _S2287 = false;
            }
            if(_S2287)
            {
                _S2288 = collides_1;
            }
            else
            {
                _S2288 = false;
            }
            if(_S2288)
            {
                ended_0 = _S1857;
                diffused_1 = diffused_2;
                min_pdf_3 = min_pdf_4;
                counts_8 = counts_9;
                sky_pdf_2 = sky_pdf_3;
                spread_2 = spread_4;
                width_4 = width_3;
                density_12 = density_16;
                throughput_9 = throughput_10;
                b_11 = b_8;
                _S2289 = true;
                break;
            }
            bool _S2518 = (&prev_1)->rough;
            if(_S2518)
            {
                _S2289 = !collides_1;
            }
            else
            {
                _S2289 = false;
            }
            (&prev_1)->rough = _S2289;
            uint _S2519 = b_8 + 320U;
            bool _S2520 = b_8 == 4294967295U;
            uint _S2521 = _slang_select(_S2520, 384U,_S2519);
            uint _S2522 = stream(_S1880, _S2521);
            uint tracking_1 = _S2522;
            weight_2 = throughput_4;
            glowed_0 = _S1856;
            b_11 = b_8;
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
                    _S1855 = int(2);
                    break;
                }
                float _S2523 = (&hit_4)->distance;
                if(_S2285)
                {
                    float3  _S2524 = (&ray_3)->origin;
                    float3  _S2525 = (&ray_3)->unit_direction;
                    float _S2526 = (&hit_4)->distance;
                    bool _S2527 = b_11 == 4294967295U;
                    uint _S2528 = _slang_select(_S2527, 0U,b_11);
                    uint _S2529 = (&prev_1)->lobe;
                    uint _S2530 = _slang_select(_S2527, 3U,_S2529);
                    float _S2531 = (fcptTrackMedium((_S2513), (_S2524), (_S2525), (_S2526), (&tracking_1), (&weight_2), (&glowed_0), (&scatter_in_0), (&extinction_in_0), (&g_in_0), (_S2528), (_S2530), (_S2527)));
                    spread_3 = _S2531;
                }
                else
                {
                    if(collides_1)
                    {
                        uint _S2532 = noiseAddress(_S1880, b_11);
                        Random _S2533 = draw(_S2532, 10U);
                        float _S2534 = 3.0f * _S2533.value;
                        uint _S2535 = (U32_min((uint(_S2534)), (2U)));
                        float _S2536 = - (F32_log((1.0f - (_S2534 - float(_S2535))))) / *_slang_vector_get_element_ptr(&scatter_in_0, _S2535);
                        spread_3 = _S2536;
                    }
                    else
                    {
                        spread_3 = _S2523;
                    }
                }
                bool _S2537 = !(spread_3 < ((&hit_4)->distance));
                if(_S2537)
                {
                    _S1855 = int(2);
                    break;
                }
                fcptScattered((scatter_in_0), (extinction_in_0));
                if(_S2285)
                {
                    _S2290 = _S2116;
                }
                else
                {
                    _S2290 = false;
                }
                if(_S2290)
                {
                    _S2291 = (b_11 + 1U) <= last_b_0;
                }
                else
                {
                    _S2291 = false;
                }
                if(_S2291)
                {
                    float3  _S2538 = pathColor(throughput_11 * glowed_0, spectral_weight_1, wavelength_15);
                    float3  _S2539 = _S2538 / make_float3 (density_12);
                    float3  _S2540 = sel_8->glow + _S2539;
                    sel_8->glow = _S2540;
                }
                else
                {
                }
                glowed_0 = _S1856;
                uint b_12 = b_11 + 1U;
                bool _S2541 = b_12 > last_b_0;
                if(_S2541)
                {
                    _S2292 = true;
                }
                else
                {
                    bool _S2542 = withinLimits(counts_8, limits_2);
                    _S2292 = !_S2542;
                }
                if(_S2292)
                {
                    _S1855 = int(1);
                    ended_0 = _S1857;
                    spread_3 = spread_2;
                    width_5 = width_4;
                    throughput_9 = throughput_11;
                    b_9 = b_12;
                    break;
                }
                float3  _S2543 = (&ray_3)->origin + make_float3 (spread_3) * (&ray_3)->unit_direction;
                (&ray_3)->origin = _S2543;
                bool _S2544 = !_S2285;
                if(_S2544)
                {
                    float3  _S2545 = flightWeight_0(scatter_in_0, extinction_in_0, spread_3, true);
                    float3  _S2546 = throughput_11 * _S2545;
                    throughput_9 = _S2546;
                }
                else
                {
                    if(_S2139)
                    {
                        float _S2547 = upsample(weight_2, wavelength_15);
                        float3  _S2548 = throughput_11 * make_float3 (_S2547);
                        throughput_9 = _S2548;
                    }
                    else
                    {
                        float3  _S2549 = throughput_11 * weight_2;
                        throughput_9 = _S2549;
                    }
                }
                uint _S2550 = stream(_S1880, b_12 + 320U);
                tracking_1 = _S2550;
                weight_2 = throughput_4;
                float width_8 = width_4 + spread_2 * spread_3;
                float _S2551 = spread_2 + 3.14159274101257324f;
                if(_S2116)
                {
                    _S2293 = true;
                }
                else
                {
                    bool _S2552 = b_12 == _S1868;
                    if(_S2552)
                    {
                        _S2293 = _S2544;
                    }
                    else
                    {
                        _S2293 = false;
                    }
                }
                if(_S2293)
                {
                    float3  _S2553 = (&ray_3)->origin;
                    float3  _S2554 = (&ray_3)->unit_direction;
                    float3  _S2555 = (&ray_3)->unit_direction;
                    uint _S2556 = noiseAddress(_S1880, b_12);
                    float3  _S2557 = extinction_in_0;
                    float3  _S2558 = extinction_in_0;
                    uint2  _S2559 = make_uint2 (_S2513);
                    float3  _S2560 = (&ray_3)->unit_direction;
                    uint _S2561 = arrivalLobe_0(b_12, (&prev_1)->lobe);
                    FKHit _S2562 = _S2162;
                    ShadowContext _S2563 = ShadowContext_x24init_0(_S2557, _S2558, _S2559, _S2560, b_12, _S2561, false, spread_3, width_8, &_S2562, false);
                    ShadowContext _S2564 = _S2563;
                    TreeSample _S2565 = sampleLightTree_0(_S2553, _S2554, _S2555, 0.0f, true, _S2556, &_S2564);
                    float _S2566 = phaseHG_0(g_in_0, dot_0((&ray_3)->unit_direction, _S2565.dir));
                    bool _S2567 = b_12 < last_b_0;
                    if(_S2567)
                    {
                        _S2294 = (_S2565.density) > 0.0f;
                    }
                    else
                    {
                        _S2294 = false;
                    }
                    float _S2568 = _slang_select(_S2294, _S2566,0.0f);
                    float3  _S2569 = throughput_9 * _S2565.radiance;
                    float _S2570 = powerHeuristic(_S2565.density, _S2568);
                    float3  _S2571 = pathColor(_S2569 * make_float3 (_S2566 * _S2570), spectral_weight_1, wavelength_15);
                    f_15 = _S2571;
                }
                else
                {
                    f_15 = _S1856;
                }
                if(replay_2)
                {
                    _S2294 = b_12 == _S1868;
                }
                else
                {
                    _S2294 = false;
                }
                if(_S2294)
                {
                    bool _S2572 = _S1861 == 2U;
                    if(_S2572)
                    {
                        float _S2573 = resamplingTarget(f_15);
                        _S2295 = _S2573 > 0.0f;
                    }
                    else
                    {
                        _S2295 = false;
                    }
                    if(_S2295)
                    {
                        Shift _S2574 = Shift_x24init_0(f_15, 1.0f);
                        _S1855 = int(1);
                        ended_0 = _S2574;
                        spread_3 = _S2551;
                        width_5 = width_8;
                        b_9 = b_12;
                        break;
                    }
                    _S1855 = int(1);
                    ended_0 = _S1857;
                    spread_3 = _S2551;
                    width_5 = width_8;
                    b_9 = b_12;
                    break;
                }
                if(replay_2)
                {
                    _S2295 = b_12 >= last_b_0;
                }
                else
                {
                    _S2295 = false;
                }
                if(_S2295)
                {
                    _S1855 = int(1);
                    ended_0 = _S1857;
                    spread_3 = _S2551;
                    width_5 = width_8;
                    b_9 = b_12;
                    break;
                }
                if(_S2116)
                {
                    Reservoir candidate_9 = _S2512;
                    uint _S2575 = extractBits_0(_S2512.path, 24U, 8U);
                    uint _S2576 = insertBits_0(0U, _S2575, 24U, 8U);
                    uint _S2577 = extractBits_0(_S2512.path, 10U, 2U);
                    bool _S2578 = _S2577 == 1U;
                    if(_S2578)
                    {
                        float3  _S2579 = safeDivide(f_15, chain_throughput_1);
                        (&candidate_9)->radiance = _S2579;
                        bool _S2580 = blurs(_S1890, min_pdf_3);
                        uint _S2581 = suffixBounces(counts_8, _S2512.bounces, false, _S2580);
                        (&candidate_9)->bounces = _S2581;
                    }
                    else
                    {
                        uint _S2582 = insertBits_0(_S2576, b_12 + 1U, 5U, 5U);
                        uint _S2583 = insertBits_0(_S2582, 2U, 10U, 2U);
                        (&candidate_9)->path = _S2583;
                    }
                    Reservoir _S2584 = withEnd(candidate_9, 0U, b_12, f_15, counts_8);
                    offer(sel_8, _S2584, f_15 * make_float3 (scale_4) / make_float3 (density_12));
                    float _S2585 = survivalProbability(abs_0(throughput_9), density_12);
                    bool _S2586 = b_12 >= last_b_0;
                    if(_S2586)
                    {
                        _S2296 = true;
                    }
                    else
                    {
                        bool _S2587 = _S2585 < 1.0f;
                        if(_S2587)
                        {
                            uint _S2588 = noiseAddress(_S1880, b_12);
                            Random _S2589 = draw(_S2588, 8U);
                            _S2296 = _S2585 < (_S2589.value);
                        }
                        else
                        {
                            _S2296 = false;
                        }
                    }
                    if(_S2296)
                    {
                        _S1855 = int(1);
                        ended_0 = _S1857;
                        spread_3 = _S2551;
                        width_5 = width_8;
                        b_9 = b_12;
                        break;
                    }
                    float _S2590 = density_12 * _S2585;
                    density_12 = _S2590;
                }
                else
                {
                }
                float phase_pdf_1 = 0.0f;
                uint _S2591 = noiseAddress(_S1880, b_12);
                float3  _S2592 = samplePhase_0(g_in_0, (&ray_3)->unit_direction, _S2591, &phase_pdf_1);
                (&ray_3)->unit_direction = _S2592;
                uint _S2593 = taken(counts_8, 18U);
                float _S2594 = (F32_min((min_pdf_3), (phase_pdf_1)));
                NEEVertex _S2595 = NEEVertex_x24init_0(false, phase_pdf_1, (&ray_3)->origin, _S1856, (&ray_3)->origin);
                nee_vertex_1 = _S2595;
                Vertex _S2596 = Vertex_x24init_0(false, 0U, 0.0f, 1.0f, is_inside_5);
                prev_1 = _S2596;
                float _S2597 = (&prev_1)->pdf;
                FKRay _S2598 = ray_3;
                FKHit _S2599 = (fcptTraverseInstanceBVH((_S2598), (true), (4.294967296e+09f), (false), (_S2162), (false)));
                hit_4 = _S2599;
                b_11 = b_12;
                throughput_11 = throughput_9;
                counts_8 = _S2593;
                spread_2 = _S2551;
                width_4 = width_8;
                min_pdf_3 = _S2594;
                diffused_1 = false;
                sky_pdf_2 = _S2597;
            }
            if(_S1855 != int(2))
            {
                spread_2 = spread_3;
                width_4 = width_5;
                b_11 = b_9;
                _S2289 = true;
                break;
            }
            ended_0 = _S1857;
            throughput_9 = throughput_11;
            _S2289 = false;
            break;
        }
        if(_S2289)
        {
            return ended_0;
        }
        if(viewed_1)
        {
            _S2290 = b_11 == b_8;
        }
        else
        {
            _S2290 = false;
        }
        bool _S2600 = ((&hit_4)->instance_index) == 4294967295U;
        if(_S2600)
        {
            bool _S2601 = b_11 >= last_b_0;
            if(_S2601)
            {
                passed_0 = !straight_0;
            }
            else
            {
                passed_0 = false;
            }
            if(passed_0)
            {
                return _S1857;
            }
            bool _S2602 = blurs(_S1890, min_pdf_3);
            Reservoir _S2603 = chain_1;
            FKRay _S2604 = ray_3;
            Vertex _S2605 = prev_1;
            NEEVertex _S2606 = nee_vertex_1;
            Shift _S2607 = escape_0(r_9, replay_2, _S1868, _S1861, _S1859, _S1862, scale_4, _S1882, &_S2603, chain_throughput_1, b_11, &_S2604, throughput_9, density_12, &_S2605, &_S2606, sky_pdf_2, spectral_weight_1, wavelength_15, counts_8, _S2602, sel_8);
            return _S2607;
        }
        FKHit _S2608 = hit_4;
        uint _S2609 = filling_2;
        float3  _S2610 = scatter_in_0;
        float3  _S2611 = extinction_in_0;
        float3  _S2612 = weight_2;
        float3  _S2613 = glowed_0;
        bool _S2614 = b_11 >= last_b_0;
        float3  _S2615 = _slang_select(_S2614, _S1856,_S2613);
        float3  _S2616 = (&ray_3)->origin + make_float3 (_S2608.distance) * (&ray_3)->unit_direction;
        (&ray_3)->origin = _S2616;
        bool _S2617 = (fcptVaryingUsed());
        if(_S2617)
        {
            _S2291 = _S2609 != 4294967295U;
        }
        else
        {
            _S2291 = false;
        }
        if(_S2291)
        {
            if(_S2116)
            {
                float3  _S2618 = pathColor(throughput_9 * _S2615, spectral_weight_1, wavelength_15);
                float3  _S2619 = _S2618 / make_float3 (density_12);
                float3  _S2620 = sel_8->glow + _S2619;
                sel_8->glow = _S2620;
            }
            else
            {
            }
            float3  _S2621 = throughput_9 * _S2612;
            throughput_11 = _S2621;
        }
        else
        {
            bool _S2622 = any_1(_S2611 > _S1856);
            if(_S2622)
            {
                float3  _S2623 = flightWeight_0(_S2610, _S2611, _S2608.distance, false);
                float3  _S2624 = throughput_9 * _S2623;
                throughput_11 = _S2624;
            }
            else
            {
                throughput_11 = throughput_9;
            }
        }
        float width_9 = width_4 + spread_2 * _S2608.distance;
        viewed_0 = _S2290;
        width_3 = width_9;
        throughput_3 = throughput_11;
        min_pdf_2 = min_pdf_3;
        counts_7 = counts_8;
        density_11 = density_12;
        sky_pdf_1 = sky_pdf_2;
        spread_1 = spread_2;
        uint _S2505 = b_11 + 1U;
        raster_1 = _S2016;
        b_8 = _S2505;
        layer_1 = _S2504;
        passed_0 = passes_0;
        diffused_0 = diffused_1;
    }
    return _S1857;
}

__device__ static const FixedArray<float, 4>  HAIR_TILTS_0 = { {
    -2.0f, 1.0f, 4.0f, 0.0f
} };
__device__ static const FixedArray<float, 4>  HAIR_WIDTHS_0 = { {
    1.0f, 0.5f, 2.0f, 2.0f
} };
static __device__ float3  tan_0(float3  x_28)
{
    float3  result_19;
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
        *_slang_vector_get_element_ptr(&result_19, i_37) = (F32_tan((_slang_vector_get_element(x_28, i_37))));
        i_37 = i_37 + int(1);
    }
    return result_19;
}

static __device__ float3  acos_0(float3  x_29)
{
    float3  result_20;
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
        *_slang_vector_get_element_ptr(&result_20, i_38) = (F32_acos((_slang_vector_get_element(x_29, i_38))));
        i_38 = i_38 + int(1);
    }
    return result_20;
}

__device__ Random normal_distribution(uint state_4)
{
    Random _S2625 = pcg(state_4);
    Random _S2626 = pcg(_S2625.state);
    float _S2627 = 6.28318548202514648f * _S2625.value;
    float _S2628 = (F32_sqrt((-2.0f * clamp_0((F32_log((_S2626.value))), -8.388607e+06f, 0.0f))));
    return Random_x24init_0(_S2626.state, _S2628 * (F32_cos((_S2627))));
}

struct RandomSphere
{
    uint state;
    float3  value;
};

static __device__ RandomSphere RandomSphere_x24init_0(uint state_5, float3  value_2)
{
    RandomSphere _S2629;
    (&_S2629)->state = state_5;
    (&_S2629)->value = value_2;
    return _S2629;
}

__device__ RandomSphere random_sphere(uint state_6)
{
    Random _S2630 = normal_distribution(state_6);
    Random _S2631 = normal_distribution(_S2630.state);
    Random _S2632 = normal_distribution(_S2631.state);
    float3  _S2633 = make_float3 (_S2630.value, _S2631.value, _S2632.value);
    float3  _S2634 = ((((_S2633)) * make_float3(rnorm3df(((_S2633)).x, ((_S2633)).y, ((_S2633)).z))));
    return RandomSphere_x24init_0(_S2632.state, _S2634);
}

__device__ float3  worldToTangent(float3  v_13, float3  n_18)
{
    float3  a_11 = make_float3 (0.0f, 1.0f, 0.0f);
    bool _S2635 = (F32_abs((dot_0(n_18, a_11)))) > 0.9999847412109375f;
    float3  a_12;
    if(_S2635)
    {
        float3  _S2636 = make_float3 (1.0f, 0.0f, 0.0f);
        a_12 = _S2636;
    }
    else
    {
        a_12 = a_11;
    }
    float3  _S2637 = cross_0(n_18, a_12);
    float3  _S2638 = ((((_S2637)) * make_float3(rnorm3df(((_S2637)).x, ((_S2637)).y, ((_S2637)).z))));
    float3  _S2639 = cross_0(n_18, _S2638);
    return make_float3 (dot_0(v_13, _S2638), dot_0(v_13, n_18), dot_0(v_13, _S2639));
}

__device__ Matrix<float, 3, 3>  normalMapTBN(float3  p0_0, float3  p1_0, float3  p2_0, float2  uv0_0, float2  uv1_0, float2  uv2_0, float3  n_19)
{
    float3  t_15;
    float3  _S2640 = p1_0 - p0_0;
    float3  _S2641 = p2_0 - p0_0;
    float2  _S2642 = uv1_0 - uv0_0;
    float2  _S2643 = uv2_0 - uv0_0;
    float _S2644 = _S2642.x;
    float _S2645 = _S2643.y;
    float _S2646 = _S2642.y;
    float _S2647 = _S2643.x;
    float _S2648 = _S2644 * _S2645 - _S2646 * _S2647;
    float _S2649 = 1.0f / _S2648;
    float3  t_16 = (_S2640 * make_float3 (_S2645) - _S2641 * make_float3 (_S2646)) * make_float3 (_S2649);
    float3  _S2650 = (_S2641 * make_float3 (_S2644) - _S2640 * make_float3 (_S2647)) * make_float3 (_S2649);
    for(;;)
    {
        float3  _S2651 = t_16 - n_19 * make_float3 (dot_0(n_19, t_16));
        bool _S2652 = (dot_0(_S2651, _S2651)) > 0.0f;
        if(_S2652)
        {
            float3  _S2653 = ((((_S2651)) * make_float3(rnorm3df(((_S2651)).x, ((_S2651)).y, ((_S2651)).z))));
            t_15 = _S2653;
            break;
        }
        float3  _S2654 = tangentToWorld(make_float3 (1.0f, 0.0f, 0.0f), n_19);
        float3  _S2655 = ((((_S2654)) * make_float3(rnorm3df(((_S2654)).x, ((_S2654)).y, ((_S2654)).z))));
        t_15 = _S2655;
        break;
    }
    bool _S2656 = (dot_0(cross_0(n_19, t_15), _S2650)) > 0.0f;
    if(_S2656)
    {
        float3  _S2657 = negate_0(t_15);
        t_15 = _S2657;
    }
    float3  _S2658 = cross_0(n_19, t_15);
    return makeMatrix<float, 3, 3> (t_15, _S2658, n_19);
}

__device__ float3  tangentToWorldNormalMap(float3  v_14, Matrix<float, 3, 3>  tbn_0)
{
    return mul_0(v_14, tbn_0);
}

__device__ float geometryOffset(float3  t0_0, float3  t1_0, float3  t2_2, float3  n0_0, float3  n1_0, float3  n2_0, float3  geometry_n_5, float3  uvw_0, float3  position_1)
{
    float3  _S2659 = t1_0 - t0_0;
    float3  _S2660 = t2_2 - t0_0;
    float3  _S2661 = t2_2 - t1_0;
    float _S2662 = (F32_min((length_0(_S2659)), ((F32_min((length_0(_S2660)), (length_0(_S2661)))))));
    float3  _S2663 = make_float3 (distance_1(position_1, t0_0), distance_1(position_1, t1_0), distance_1(position_1, t2_2));
    float3  _S2664 = ((((n0_0)) * make_float3(rnorm3df(((n0_0)).x, ((n0_0)).y, ((n0_0)).z))));
    float _S2665 = dot_0(geometry_n_5, _S2664);
    float3  _S2666 = ((((n1_0)) * make_float3(rnorm3df(((n1_0)).x, ((n1_0)).y, ((n1_0)).z))));
    float _S2667 = dot_0(geometry_n_5, _S2666);
    float3  _S2668 = ((((n2_0)) * make_float3(rnorm3df(((n2_0)).x, ((n2_0)).y, ((n2_0)).z))));
    float3  _S2669 = acos_0(min_1(abs_0(make_float3 (_S2665, _S2667, dot_0(geometry_n_5, _S2668))), make_float3 (1.0f)));
    float3  _S2670 = clamp_1(tan_0(_S2669), make_float3 (0.0f), make_float3 (0.78539818525314331f));
    return clamp_0(dot_0(_S2663 * _S2670, uvw_0), 0.0f, _S2662 * 0.125f);
}

__device__ bool passesLight(float transmission_2, float3  translucent_1)
{
    bool _S2671 = transmission_2 > 0.0f;
    bool _S2672;
    if(_S2671)
    {
        _S2672 = true;
    }
    else
    {
        float _S2673 = rgb_to_greyscale(translucent_1);
        _S2672 = _S2673 > 0.0f;
    }
    return _S2672;
}

__device__ Weights normalWeights(float3  in_dir_17, float3  n_20, BSDFMaterial material_34, float eta_i_14, float eta_o_13)
{
    float3  _S2674 = negate_0(in_dir_17);
    float _S2675 = sign_0(dot_0(n_20, _S2674));
    float3  _S2676 = n_20 * make_float3 (_S2675);
    CoatFrame _S2677 = coatFrame(material_34, _S2676);
    float3  _S2678 = make_float3 (0.0f);
    bool _S2679 = (material_34.coat) > 0.0f;
    float3  _S2680 = _slang_select(_S2679, _S2677.normal,_S2678);
    AnisotropicFrame _S2681 = anisotropicFrame(material_34, _S2676);
    SheenProfile _S2682 = sheenProfile(_S2674, _S2676, material_34);
    float3  _S2683 = coatSeries(_S2677, material_34);
    Weights _S2684 = lobeWeights(in_dir_17, _S2674, _S2676, _S2676, _S2680, _S2676, _S2680, _S2681, _S2682, _S2677, _S2683, material_34, eta_i_14, eta_o_13);
    return _S2684;
}

__device__ float stratifiedWavelengthU(uint pixel_1, uint n_21, float u_7)
{
    uint _S2685 = wavelengthStratum(pixel_1, n_21);
    return (float(_S2685) + u_7) / 128.0f;
}

__device__ float3  straightThrough(BSDFMaterial material_35)
{
    return make_float3 (material_35.transmission * (1.0f - material_35.metallic)) * sqrt_1(material_35.albedo);
}

__device__ float hairRow(float3  in_dir_18, float3  t_17, float3  out_dir_5, uint p_20, float w_20, float alpha_9, uint nt_0)
{
    uint _S2686 = p_20 % 4U;
    float _S2687 = w_20 * HAIR_WIDTHS_0[_S2686];
    float _S2688 = (F32_asin((clamp_0(dot_0(out_dir_5, t_17), -1.0f, 1.0f)))) - (F32_asin((clamp_0(dot_0(in_dir_18, t_17), -1.0f, 1.0f)))) - HAIR_TILTS_0[_S2686] * alpha_9;
    return ((F32_asinh((_S2688 / _S2687))) / (F32_asinh((3.14159274101257324f / _S2687))) + 1.0f) * 0.5f * float(nt_0);
}

__device__ float hairColumn(float3  in_dir_19, float3  t_18, float3  out_dir_6, uint np_0)
{
    float3  _S2689 = worldToTangent(out_dir_6, t_18);
    float3  _S2690 = worldToTangent(in_dir_19, t_18);
    return (F32_frac((((F32_atan2((_S2689.z), (_S2689.x + 1.17549435082228751e-38f))) - (F32_atan2((- _S2690.z), (1.17549435082228751e-38f - _S2690.x)))) / 6.28318548202514648f + 0.5f))) * float(np_0);
}

__device__ float3  hairDirection(float3  in_dir_20, float3  t_19, uint p_21, float row_0, float column_0, float w_21, float alpha_10, uint nt_1, uint np_1)
{
    float3  _S2691 = worldToTangent(in_dir_20, t_19);
    uint _S2692 = p_21 % 4U;
    float _S2693 = w_21 * HAIR_WIDTHS_0[_S2692];
    float _S2694 = (F32_asin((clamp_0(dot_0(in_dir_20, t_19), -1.0f, 1.0f)))) + HAIR_TILTS_0[_S2692] * alpha_10 + _S2693 * (F32_sinh(((row_0 * 2.0f / float(nt_1) - 1.0f) * (F32_asinh((3.14159274101257324f / _S2693))))));
    float _S2695 = column_0 * 2.0f * 3.14159274101257324f / float(np_1) - 3.14159274101257324f + (F32_atan2((- _S2691.z), (1.17549435082228751e-38f - _S2691.x)));
    float _S2696 = (F32_cos((_S2694)));
    float3  _S2697 = tangentToWorld(make_float3 (_S2696 * (F32_cos((_S2695))), (F32_sin((_S2694))), _S2696 * (F32_sin((_S2695)))), t_19);
    return _S2697;
}

__device__ float3  occluderTransmittance(float3  toward_1, float3  n_22, BSDFMaterial material_36, float coverage_1)
{
    float3  _S2698 = make_float3 (0.0f);
    bool _S2699 = (material_36.ior) == 1.0f;
    float3  through_4;
    if(_S2699)
    {
        float3  _S2700 = straightThrough(material_36);
        through_4 = _S2700;
    }
    else
    {
        through_4 = _S2698;
    }
    CoatFrame _S2701 = coatFrame(material_36, n_22);
    bool _S2702 = (_S2701.ior) > 0.0f;
    if(_S2702)
    {
        float _S2703 = fresnel((F32_abs((dot_0(_S2701.normal, toward_1)))), 1.0f, _S2701.ior);
        float3  _S2704 = mix_0(make_float3 (1.0f), make_float3 (1.0f - _S2703) * material_36.coat_tint, material_36.coat);
        float3  through_5 = through_4 * _S2704;
        through_4 = through_5;
    }
    return through_4 * make_float3 (coverage_1) + make_float3 (1.0f - coverage_1);
}

__device__ SampleBSDF sampleClosures(float3  in_dir_21, float3  n_23, uint offset_7, uint count_10, float wavelength_17, float eta_i_15, float eta_o_14, uint random_init_1)
{
    ClosurePick_0 _S2705 = closuresPick_0(in_dir_21, n_23, offset_7, count_10, wavelength_17, 0.0f, random_init_1);
    float3  _S2706 = make_float3 (0.0f);
    SampleBSDF _S2707 = SampleBSDF_x24init_0(_S2706, _S2706, 0U, false, 0U, 0.0f);
    SampleBSDF sample_1 = _S2707;
    bool _S2708 = !((_S2705.total_4) > 0.0f);
    if(_S2708)
    {
        return sample_1;
    }
    SampleBSDF _S2709 = sampleBSDF(in_dir_21, n_23, _S2705.material_26, eta_i_15, eta_o_14, _S2705.facets_4, random_init_1, make_float2 (0.0f));
    sample_1 = _S2709;
    float3  _S2710 = (&sample_1)->throughput * make_float3 (_S2705.total_4);
    (&sample_1)->throughput = _S2710;
    bool _S2711 = count_10 > 1U;
    bool _S2712;
    if(_S2711)
    {
        _S2712 = ((&sample_1)->pdf) > 0.0f;
    }
    else
    {
        _S2712 = false;
    }
    if(_S2712)
    {
        float density_17;
        float3  _S2713 = closuresBSDF(in_dir_21, (&sample_1)->unit_direction, n_23, offset_7, count_10, wavelength_17, 0.0f, 0U, eta_i_15, eta_o_14, (&sample_1)->refracted, random_init_1, &density_17);
        (&sample_1)->pdf = density_17;
    }
    return sample_1;
}

__device__ float rayLight(FKLight light_5, float4  a_row_0, float4  b_row_0, FKRay ray_4, float max_len_1)
{
    float3  a_13 = float3 {a_row_0.x, a_row_0.y, a_row_0.z};
    float3  _S2714 = float3 {b_row_0.x, b_row_0.y, b_row_0.z};
    bool _S2715 = !((dot_0(a_13, a_13)) > 0.0f);
    bool _S2716;
    if(_S2715)
    {
        _S2716 = (a_row_0.w) > 0.0f;
    }
    else
    {
        _S2716 = false;
    }
    float3  a_14;
    float3  b_13;
    if(_S2716)
    {
        Matrix<float, 3, 3>  _S2717 = softDisk(light_5.position, light_5.variance, ray_4.origin);
        float3  _S2718 = _S2717.rows[int(1)] - _S2717.rows[int(0)];
        float3  _S2719 = _S2717.rows[int(2)] - _S2717.rows[int(0)];
        a_14 = _S2718;
        b_13 = _S2719;
    }
    else
    {
        a_14 = a_13;
        b_13 = _S2714;
    }
    float _S2720 = dot_0(a_14, a_14);
    bool _S2721 = !(_S2720 > 0.0f);
    if(_S2721)
    {
        FKRay _S2722 = ray_4;
        float _S2723 = raySphere_0(light_5.position, light_5.variance, &_S2722, max_len_1);
        return _S2723;
    }
    float3  _S2724 = cross_0(a_14, b_13);
    float _S2725 = dot_0(ray_4.unit_direction, _S2724);
    bool _S2726 = !(_S2725 > 0.0f);
    if(_S2726)
    {
        return 4.294967296e+09f;
    }
    float _S2727 = dot_0(light_5.position - ray_4.origin, _S2724) / _S2725;
    bool _S2728 = _S2727 > 0.0000152587890625f;
    if(_S2728)
    {
        _S2716 = _S2727 < max_len_1;
    }
    else
    {
        _S2716 = false;
    }
    bool _S2729 = !_S2716;
    if(_S2729)
    {
        return 4.294967296e+09f;
    }
    float3  _S2730 = ray_4.origin + make_float3 (_S2727) * ray_4.unit_direction - light_5.position;
    float _S2731 = dot_0(_S2730, a_14) / _S2720;
    float _S2732 = dot_0(_S2730, b_13) / dot_0(b_13, b_13);
    float2  _S2733 = make_float2 (_S2731, _S2732);
    float _S2734 = (F32_max((_S2731 * _S2731), (_S2732 * _S2732)));
    float _S2735 = dot_1(_S2733, _S2733);
    bool _S2736 = (a_row_0.w) > 0.0f;
    float _S2737 = _slang_select(_S2736, _S2735,_S2734);
    bool _S2738 = _S2737 <= 1.0f;
    float _S2739 = _slang_select(_S2738, _S2727,4.294967296e+09f);
    return _S2739;
}

__device__ float3  skyBSDF(float3  in_dir_22, float3  dir_17, FKSurface surface_12, BSDFMaterial material_37, float2  eta_4, bool is_inside_8, Facets facets_9, float pdf_7)
{
    FKSurface _S2740 = surface_12;
    BSDFMaterial _S2741 = material_37;
    Facets _S2742 = facets_9;
    FixedArray<float3 , 6>  terms_8;
    FixedArray<float, 6>  pdfs_10;
    float3  _S2743 = skyLobes_0(in_dir_22, dir_17, &_S2740, &_S2741, eta_4, is_inside_8, &_S2742, pdf_7, 0U, &terms_8, &pdfs_10);
    return _S2743;
}

__device__ Shift walk_hook(Domain dom_9, Reservoir r_10, bool replay_3, float scale_5, Selection * sel_9)
{
    Domain _S2744 = dom_9;
    Reservoir _S2745 = r_10;
    Shift _S2746 = walk_0(&_S2744, &_S2745, replay_3, scale_5, sel_9);
    return _S2746;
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

__device__ uint noiseWhite(uint x_30, uint y_6, uint t_20, uint size_1)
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
        uint _S2747 = size_1 - 1U;
        uint _S2748 = (x_30 + size_1 / 2U) & _S2747;
        bool _S2749 = i_39 < 2U;
        uint _S2750 = _slang_select(_S2749, x_30,_S2748);
        uint l_5 = _S2750;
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
            uint _S2751 = hash(((r_11 ^ (t_20 << 16U)) ^ (k_17 << 28U)) ^ ((i_39 & 1U) << 31U));
            uint _S2752 = l_5 ^ (_S2751 & _S2747);
            uint k_18 = k_17 + 1U;
            l_5 = r_11;
            r_11 = _S2752;
            k_17 = k_18;
        }
        uint _S2753 = l_5 + r_11 * size_1;
        uint _S2754 = size_1 * size_1;
        bool _S2755 = _S2754 >= 65536U;
        if(_S2755)
        {
            uint _S2756 = _S2753 / (_S2754 / 65536U);
            ranks_0[i_39] = _S2756;
        }
        else
        {
            uint _S2757 = 65536U / _S2754;
            uint _S2758 = _S2753 * _S2757;
            ranks_0[i_39] = _S2758;
        }
        uint i_40 = i_39 + 1U;
        i_39 = i_40;
    }
    bool _S2759 = (ranks_0[int(0)]) == 65535U;
    bool _S2760;
    if(_S2759)
    {
        _S2760 = (ranks_0[int(1)]) == 65535U;
    }
    else
    {
        _S2760 = false;
    }
    bool _S2761 = (ranks_0[int(2)]) == 65535U;
    bool _S2762;
    if(_S2761)
    {
        _S2762 = (ranks_0[int(3)]) == 65535U;
    }
    else
    {
        _S2762 = false;
    }
    if(_S2760)
    {
        _S2760 = (ranks_0[int(3)]) != 65535U;
    }
    else
    {
        _S2760 = false;
    }
    if(_S2760)
    {
        _S2760 = true;
    }
    else
    {
        if(_S2762)
        {
            _S2760 = (ranks_0[int(1)]) != 65535U;
        }
        else
        {
            _S2760 = false;
        }
    }
    uint _S2763 = ranks_0[int(0)];
    uint _S2764 = ranks_0[int(1)];
    uint _S2765 = ranks_0[int(3)];
    uint _S2766 = _slang_select(_S2760, _S2765,_S2764);
    return _S2763 | (_S2766 << 16U);
}

__device__ uint3  noiseBlock(uint sweep_0, uint colour_0, uint block_0, uint size_2)
{
    uint _S2767 = hash(sweep_0 * 7919U + 1U);
    uint _S2768 = size_2 / 16U;
    uint _S2769 = block_0 % _S2768;
    uint _S2770 = block_0 / _S2768;
    uint _S2771 = _S2770 % _S2768;
    uint _S2772 = block_0 / (_S2768 * _S2768);
    uint3  _S2773 = make_uint3 (_S2769, _S2771, _S2772);
    uint3  _S2774 = make_uint3 (colour_0 & 1U, (colour_0 >> 1U) & 1U, colour_0 >> 2U);
    return _S2773 * make_uint3 (16U) + _S2774 * make_uint3 (8U) + make_uint3 (_S2767 & 7U, (_S2767 >> 3U) & 7U, (_S2767 >> 6U) & 7U);
}

#undef Matrix
